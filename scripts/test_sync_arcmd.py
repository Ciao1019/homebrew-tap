import hashlib
from pathlib import Path
import re
import shutil
from tempfile import TemporaryDirectory
import unittest

from sync_arcmd import CASK, FORMULA, MANIFEST, ROOT, update


def asset(name, digest):
    return {"name": name, "state": "uploaded", "digest": "sha256:" + digest}


def fixture(version, *, omit=None, duplicate=False):
    names = [f"arcmd-{version}-{arch}.dmg" for arch in ("arm64", "amd64")]
    names += [f"arcmd-cli-{version}-{os}-{arch}.tar.gz"
              for os in ("darwin", "linux") for arch in ("arm64", "amd64")]
    assets = []
    lines = []
    for name in names:
        digest = hashlib.sha256(name.encode()).hexdigest()
        assets.append(asset(name, digest))
        if name != omit:
            lines.append(f"{digest}  {name}\n")
    if duplicate:
        lines.append(lines[0])
    data = "".join(lines).encode()
    assets.append(asset(MANIFEST, hashlib.sha256(data).hexdigest()))
    return {"tag_name": "v" + version, "draft": False, "prerelease": False, "assets": assets}, data


class SyncTests(unittest.TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        for path in (CASK, FORMULA):
            (self.root / path).parent.mkdir()
            shutil.copyfile(ROOT / path, self.root / path)
        current = re.search(r'^  version "([0-9.]+)"$', self.files()[0], re.M)[1]
        major, minor, patch = current.split(".")
        self.version = f"{major}.{minor}.{int(patch) + 1}"

    def files(self):
        return tuple((self.root / path).read_text() for path in (CASK, FORMULA))

    def reject(self, release, data):
        before = self.files()
        with self.assertRaises(ValueError):
            update(self.root, release, data)
        self.assertEqual(before, self.files())

    def test_update_all_platforms_once(self):
        release, data = fixture(self.version)
        self.assertTrue(update(self.root, release, data))
        desktop, cli = self.files()
        self.assertIn(f'version "{self.version}"', desktop)
        for line in data.decode().splitlines():
            digest, name = line.split("  ")
            if name.endswith(".dmg"):
                label = "arm" if "arm64" in name else "intel"
                self.assertRegex(desktop, rf'{label}: +"{digest}"')
            else:
                self.assertIn(f'v{self.version}/{name}"\n      sha256 "{digest}"', cli)
        self.assertFalse(update(self.root, release, data))
        self.assertEqual((desktop, cli), self.files())

    def test_refuse_republication(self):
        release, data = fixture(self.version)
        update(self.root, release, data)
        target = self.root / FORMULA
        target.write_text(target.read_text().replace(data.decode().splitlines()[2][:64], "a" * 64))
        self.reject(release, data)

    def test_require_stable_forward_version(self):
        self.reject(*fixture("0.0.0"))
        release, data = fixture(self.version)
        for values in ({"prerelease": True}, {"draft": True}, {"tag_name": "v1.0.0-rc.1"}):
            with self.subTest(values=values):
                self.reject({**release, **values}, data)

    def test_require_complete_consistent_checksums(self):
        release, data = fixture(self.version)
        self.reject(release, data + b"\n")
        self.reject(*fixture(self.version, duplicate=True))
        self.reject(*fixture(self.version, omit=f"arcmd-cli-{self.version}-linux-amd64.tar.gz"))
        self.reject({**release, "assets": release["assets"][1:]}, data)
        release["assets"][1]["state"] = "starter"
        self.reject(release, data)
        release["assets"][1]["state"] = "uploaded"
        release["assets"][1]["digest"] = "sha256:" + "0" * 64
        self.reject(release, data)

    def test_unexpected_cli_layout_leaves_cask_untouched(self):
        path = self.root / FORMULA
        path.write_text(path.read_text().replace("linux-amd64", "unknown"))
        self.reject(*fixture(self.version))
