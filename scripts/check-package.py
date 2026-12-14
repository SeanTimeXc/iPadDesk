"""Check the staged and mounted public payload, without printing any file contents."""
import os
import hashlib
import plistlib
from privacy import check_bytes
import sys
from pathlib import Path

root = Path(sys.argv[1])
app = root / "iPadDesk.app"
expected = {
    "Contents/Info.plist",
    "Contents/MacOS/iPadDesk",
    "Contents/Resources/en.lproj/Localizable.strings",
    "Contents/Resources/zh-Hans.lproj/Localizable.strings",
    "Contents/_CodeSignature/CodeResources",
}
system = {".fseventsd", ".Trashes", ".Spotlight-V100", ".metadata_never_index",
          ".HFS+ Private Directory Data\r", ".DocumentRevisions-V100"}
if {entry.name for entry in root.iterdir()} - system != {
    "Applications", "iPadDesk.app", "Install.txt", "LICENSE.txt"
}:
    sys.exit("Unexpected disk image entries")
if os.readlink(root / "Applications") != "/Applications":
    sys.exit("Unexpected destination")
if app.is_symlink() or not app.is_dir():
    sys.exit("Application must be a directory")
entries = list(app.rglob("*"))
if any(p.is_symlink() for p in entries):
    sys.exit("Unexpected link inside application")
if {p.relative_to(app).as_posix() for p in entries if not p.is_dir()} != expected:
    sys.exit("Unexpected application contents")
# Recompute the resource hashes instead of exempting the entire manifest.
contents = app / "Contents"
resources = {"Resources/" + lang + ".lproj/Localizable.strings" for lang in ("en", "zh-Hans")}
for item in [root / "Install.txt", root / "LICENSE.txt"] + [app / f for f in expected]:
    if item.is_symlink() or not item.is_file():
        sys.exit("Unexpected file type")
    if item.name == "CodeResources":
        manifest = plistlib.loads(item.read_bytes())
        if set(manifest) != {"files", "files2", "rules", "rules2"}:
            sys.exit("Unexpected signing manifest")
        for section in ("files", "files2"):
            if set(manifest[section]) != resources:
                sys.exit("Unexpected signed resource")
            for path, entry in manifest[section].items():
                data = (contents / path).read_bytes()
                record = entry if isinstance(entry, dict) else {"hash": entry}
                required = "hash" if section == "files" else "hash2"
                if required not in record or set(record) - {"hash", "hash2", "optional"}:
                    sys.exit("Unexpected resource record")
                for key, digest in (("hash", hashlib.sha1), ("hash2", hashlib.sha256)):
                    if key in record and record[key] != digest(data).digest():
                        sys.exit("Resource digest mismatch")
                if "optional" in record and not isinstance(record["optional"], bool):
                    sys.exit("Invalid resource flag")
        check_bytes(plistlib.dumps({k: manifest[k] for k in ("rules", "rules2")}))
    else:
        check_bytes(item.read_bytes())
print("Payload verified: application, resource digests, Applications link, license and instructions")
