"""Exercise the release privacy gate with synthetic values in an isolated checkout."""
import os
from pathlib import Path
import shutil
import struct
import subprocess
import tempfile
import unittest
import zlib

ROOT = Path(__file__).resolve().parents[1]


class PrivacyTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        for name in ("scripts", "Sources", "Tests", "Resources"):
            shutil.copytree(ROOT / name, self.root / name)
        self.env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
        self.env.update(GIT_CONFIG_NOSYSTEM="1", GIT_CONFIG_GLOBAL=os.devnull)
        self.git("init", "-q")
        self.git("config", "user.name", "Test")
        self.git("config", "user.email", "test@users.noreply.github.com")
        self.git("add", ".")
        self.git("commit", "-qm", "Baseline")

    def git(self, *args):
        subprocess.run(["git", *args], cwd=self.root, env=self.env, check=True)

    def scan(self, *args):
        return subprocess.run(["/bin/sh", "scripts/check-privacy.sh", *args],
                              cwd=self.root, env=self.env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)

    def test_github_committer_does_not_exempt_other_addresses(self):
        self.env.update(GIT_COMMITTER_NAME="GitHub", GIT_COMMITTER_EMAIL="noreply" + "@github.com")
        self.git("commit", "--allow-empty", "-qm", "Web merge")
        self.assertEqual(self.scan("--history").returncode, 0)
        private = "synthetic" + "@invalid.test"
        self.env["GIT_AUTHOR_EMAIL"] = private
        self.git("commit", "--allow-empty", "-qm", "Private fixture")
        result = self.scan("--history")
        self.assertNotEqual(result.returncode, 0)
        self.assertNotIn(private.encode(), result.stdout)

    def test_signature_manifest(self):
        import plistlib
        disk = self.root / "disk"
        disk.mkdir()
        (disk / "Applications").symlink_to("/Applications")
        for name in ("Install.txt", "LICENSE.txt"):
            (disk / name).touch()
        app = disk / "iPadDesk.app" / "Contents"
        for name in ("Info.plist", "MacOS/iPadDesk", "Resources/en.lproj/Localizable.strings",
                     "Resources/zh-Hans.lproj/Localizable.strings", "_CodeSignature/CodeResources"):
            file = app / name
            file.parent.mkdir(parents=True, exist_ok=True)
            file.touch()
        file.write_bytes(plistlib.dumps({"files": {}, "files2": {}, "extra": "test"}))
        result = subprocess.run(["python3", "-B", "scripts/check-package.py", str(disk)],
                                cwd=self.root, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        self.assertNotEqual(result.returncode, 0)

    def test_readme_and_history(self):
        self.assertEqual(self.scan("--history").returncode, 0)
        token = "gh" + "p_" + "x" * 36
        doc = self.root / "README.md"
        doc.write_text(token)
        result = self.scan()
        self.assertNotEqual(result.returncode, 0)
        self.assertNotIn(token.encode(), result.stdout)
        self.git("add", ".")
        self.git("commit", "-qm", "Synthetic fixture")
        self.git("rm", "-q", "README.md")
        self.git("commit", "-qm", "Remove fixture")
        self.assertEqual(self.scan().returncode, 0)
        self.assertNotEqual(self.scan("--history").returncode, 0)

    def test_png_metadata_and_trailing_data(self):
        raw = (ROOT / "docs/images/pair.en.png").read_bytes()
        pic = self.root / "example.png"
        pic.write_bytes(raw)
        self.assertEqual(self.scan().returncode, 0)
        chunk = b"tEXtAuthor\0Test"
        pic.write_bytes(raw[:-12] + struct.pack(">I", len(chunk)-4) + chunk +
                        struct.pack(">I", zlib.crc32(chunk)) + raw[-12:])
        self.assertNotEqual(self.scan().returncode, 0)
        pic.write_bytes(raw + b"extra")
        self.assertNotEqual(self.scan().returncode, 0)

    def test_private_paths_and_unsafe_files(self):
        doc = self.root / "Guide.md"
        doc.write_bytes(("/Us" + "ers/synthetic/Desktop/").encode("utf-16-le"))
        self.assertNotEqual(self.scan().returncode, 0)
        doc.unlink()
        (self.root / "settings.p12").touch()
        self.assertNotEqual(self.scan().returncode, 0)


if __name__ == "__main__":
    unittest.main()
