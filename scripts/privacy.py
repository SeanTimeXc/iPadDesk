"""Conservative, dependency-free gates for this project's source and release files."""
import argparse
import os
from pathlib import Path
import re
import struct
import subprocess
import sys
import zlib

ROOT = Path(__file__).resolve().parents[1]
PNG = b"\x89PNG\r\n\x1a\n"
LIMIT = 8 * 1024 * 1024
MARKERS = re.compile(
    rb"/(?:Users|home|Volumes|private/var/folders)/(?=[^|\s])|[A-Z]:\\Users\\"
    rb"|-----BEGIN [A-Z ]*PRIVATE KEY-----|github_pat_[\w]{30,}|gh[pousr]_[a-z0-9]{30,}"
    rb"|(?:AKIA|ASIA)[A-Z0-9]{16}|AIza[\w-]{35}|(?:xox[baprs]|sk)-(?:proj-)?[\w-]{24,}"
    rb"|https?://[^/\s:@]+:[^/\s@]+@|(?:bearer|basic)\s+[A-Z0-9+/=._-]{20,}"
    rb"|(?:password|api[_-]?key|access[_-]?token|client[_-]?secret)[\"']?\s*[:=]\s*[\"']?[\w+/.=-]{12,}"
    rb"|\b[0-9a-f]{8}-(?:[0-9a-f]{16}|(?:[0-9a-f]{4}-){3}[0-9a-f]{12})\b"
    rb"|\b(?:[0-9a-f]{2}:){5}[0-9a-f]{2}\b|[a-z0-9+/]{43}="
    rb"|[\w.+-]+@(?!(?:users\.noreply\.github\.com|example\.(?:com|org))\b)[\w.-]+\.[a-z]{2,}"
    rb"|<key>(?:USBKey|TargetName|DisplayDigest|Pair|Paused)</key>", re.I)
BLOCKED = re.compile(r"(^|/)(?:\.env(?:\..*)?|\.DS_Store|id_(?:rsa|ed25519)|.*\.(?:p12|pem|key|"
                     r"mobileprovision|log|dmg|zip|pkg|app|dSYM|xcuserdata|pyc))(?:/|$)", re.I)


def require(condition, reason):
    if not condition:
        raise ValueError(reason)


def check_bytes(data):
    require(not MARKERS.search(data), "possible private data")
    if b"\0" in data:
        require(not MARKERS.search(data.replace(b"\0", b"")), "possible encoded private data")


def check_png(data):
    pos, tags, compressed = 8, [], bytearray()
    while pos < len(data):
        n, tag = struct.unpack_from(">I4s", data, pos)
        require(tag in (b"IHDR", b"IDAT", b"IEND"), "PNG metadata")
        end = pos + n + 8
        require(end + 4 <= len(data) and
                zlib.crc32(data[pos+4:end]) == struct.unpack_from(">I", data, end)[0], "PNG CRC")
        body = data[pos+8:end]
        if tag == b"IHDR":
            w, h, depth, kind, method, filters, interlace = struct.unpack(">IIBBBBB", body)
            require(w and h and depth == 8 and kind in (2, 6) and not (method or filters or interlace),
                    "unsupported PNG")
            size = h * (1 + w * (3 if kind == 2 else 4))
            require(size <= 32 * 1024 * 1024, "oversize PNG")
        elif tag == b"IDAT":
            compressed.extend(body)
        else:
            require(n == 0 and end + 4 == len(data), "trailing PNG data")
        tags.append(tag)
        pos = end + 4
    require(tags[:1] == [b"IHDR"] and tags[-1:] == [b"IEND"] and
            set(tags[1:-1]) == {b"IDAT"}, "PNG structure")
    stream = zlib.decompressobj()
    raw = stream.decompress(compressed, size + 1)
    require(len(raw) == size and stream.eof and not stream.unused_data, "PNG payload")


def inspect(name, data):
    require(not BLOCKED.search(name), "private or generated file")
    check_bytes(os.fsencode(name))
    require(len(data) <= LIMIT, "large file requires manual review")
    if name.lower().endswith(".png") or data.startswith(PNG):
        require(data.startswith(PNG), "invalid PNG")
        check_png(data)
        return
    check_bytes(data)
    require(b"\0" not in data, "unexpected binary")
    data.decode("utf-8")
    if name.lower().endswith(".svg"):
        require(not re.search(rb"<(?:script|metadata|foreignObject)|(?:href|onload)\s*=", data, re.I),
                "SVG metadata or active content")


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT, stderr=subprocess.DEVNULL)


def working_files():
    if (ROOT / ".git").exists():
        paths = git("ls-files", "--cached", "--others", "--exclude-standard", "-z").split(b"\0")
        return [ROOT / os.fsdecode(p) for p in paths if p]
    return [Path(base) / name for base, dirs, files in os.walk(ROOT)
            if Path(base).relative_to(ROOT).parts[:1] != ("build",) for name in files]


def scan(history):
    for path in working_files():
        require(not path.is_symlink() and path.is_file(), "missing or linked file")
        require(path.stat().st_size <= LIMIT, "file too large")
        inspect(path.relative_to(ROOT).as_posix(), path.read_bytes())
    if not history:
        return
    require(git("rev-parse", "--is-shallow-repository").strip() == b"false", "full checkout required")
    seen = set()
    commits = git("rev-list", "--all", "HEAD").splitlines()
    for sha in commits:
        try:
            # Only GitHub's fixed web committer header is a service address.
            # Authors and the entire message must still pass the privacy gate.
            header, _, message = git("cat-file", "commit", sha).partition(b"\n\n")
            header = re.sub(rb"(?m)^committer GitHub <noreply@github\.com> ",
                            b"committer GitHub ", header)
            check_bytes(header + b"\n\n" + message)
            for entry in git("ls-tree", "-rz", sha).split(b"\0"):
                if not entry:
                    continue
                info, path = entry.split(b"\t", 1)
                mode, kind, obj = info.split()
                require(mode in (b"100644", b"100755") and kind == b"blob", "link or submodule")
                if (obj, path) not in seen:
                    require(int(git("cat-file", "-s", obj)) <= LIMIT, "file too large")
                    inspect(os.fsdecode(path), git("cat-file", "blob", obj))
                    seen.add((obj, path))
        except (ValueError, struct.error, zlib.error):
            raise ValueError("inspect commit " + sha[:10].decode()) from None
    print("History checked:", len(commits), "commits,", len(seen), "file revisions")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--history", action="store_true")
    try:
        scan(parser.parse_args().history)
    except (UnicodeError, OSError, struct.error, zlib.error, subprocess.CalledProcessError):
        sys.exit("Privacy check could not read a file or Git object")
    except ValueError as problem:
        sys.exit("Privacy check failed: " + str(problem))
