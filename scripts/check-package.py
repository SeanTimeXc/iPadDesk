"""Check the staged and mounted public payload, without printing any file contents."""
import os
import re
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
# The signature manifest contains base64 resource hashes, not user data.
markers = re.compile(
    rb"/Users/|/private/var/folders/|/home/|/Volumes/|BEGIN [A-Z ]*PRIVATE KEY"
    rb"|github_pat_|gh[pousr]_[a-z0-9]{30,}|[a-z0-9+/]{43}="
    rb"|[0-9a-f]{8}-[0-9a-f]{16}|[0-9a-f]{8}-(?:[0-9a-f]{4}-){3}[0-9a-f]{12}"
    rb"|<key>(?:USBKey|TargetName|DisplayDigest|Pair|Paused)</key>", re.I)
for item in [root / "Install.txt", root / "LICENSE.txt"] + [app / f for f in expected]:
    if item.is_symlink() or not item.is_file():
        sys.exit("Unexpected file type")
    if item.name != "CodeResources" and markers.search(item.read_bytes()):
        sys.exit("Potential identifier, path or credential detected in " + item.name)
print("Payload verified: application, Applications link, license and installation instructions")
