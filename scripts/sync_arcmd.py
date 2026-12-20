"""Update only ArcMD versions and hashes using the latest public stable release."""

import hashlib
import json
from pathlib import Path
import re
import subprocess

ROOT = Path(__file__).resolve().parents[1]
REPO = "Ciao1019/ArcMD"
MANIFEST = "SHA256SUMS.txt"
CASK = Path("Casks/arcmd.rb")
FORMULA = Path("Formula/arcmd-cli.rb")
VERSION = r"[0-9]+\.[0-9]+\.[0-9]+"
SHA = r"[0-9a-f]{64}"
TARGETS = ("darwin-arm64", "darwin-amd64", "linux-arm64", "linux-amd64")


def stable_version(release):
    tag = release["tag_name"]
    if release["draft"] or release["prerelease"] or not re.fullmatch("v" + VERSION, tag):
        raise ValueError("expected a published stable vX.Y.Z release")
    return tag[1:]


def checked_sums(release, manifest, version):
    assets = {}
    for asset in release["assets"]:
        name = asset["name"]
        if name in assets:
            raise ValueError("duplicate release asset")
        assets[name] = asset

    def verify(name, digest):
        asset = assets.get(name, {})
        if asset.get("state") != "uploaded" or asset.get("digest") != "sha256:" + digest:
            raise ValueError(f"missing or mismatched GitHub release asset {name}")

    verify(MANIFEST, hashlib.sha256(manifest).hexdigest())
    sums = {}
    for line in manifest.decode().splitlines():
        if not line.strip():
            continue
        digest, _, name = line.strip().partition("  ")
        if not re.fullmatch(SHA, digest) or not name or name in sums:
            raise ValueError("invalid or duplicate release checksum")
        sums[name] = digest

    names = [f"arcmd-{version}-{arch}.dmg" for arch in ("arm64", "amd64")]
    names += [f"arcmd-cli-{version}-{target}.tar.gz" for target in TARGETS]
    for name in names:
        if name not in sums:
            raise ValueError(f"missing checksum for {name}")
        verify(name, sums[name])
    return sums


def replace_one(text, pattern, replacement):
    result, count = re.subn(pattern, replacement, text, flags=re.MULTILINE)
    if count != 1:
        raise ValueError("unexpected Homebrew definition layout")
    return result


def cli_url(version, target):
    return (f"https://github.com/{REPO}/releases/download/v{version}/"
            f"arcmd-cli-{version}-{target}.tar.gz")


def update(root, release, manifest):
    version = stable_version(release)
    desktop = (root / CASK).read_text()
    cli = (root / FORMULA).read_text()
    old, = re.findall(rf'^  version "({VERSION})"$', desktop, re.MULTILINE)
    if tuple(map(int, version.split("."))) < tuple(map(int, old.split("."))):
        raise ValueError(f"refusing to downgrade {old} to {version}")

    # Keep Ruby under this repository's control. Only numeric versions and
    # validated SHA-256 values from the release can enter the definitions.
    sums = checked_sums(release, manifest, version)
    cask = desktop.replace(f'  version "{old}"', f'  version "{version}"')
    for label, arch in (("sha256 arm:", "arm64"), ("intel:", "amd64")):
        digest = sums[f"arcmd-{version}-{arch}.dmg"]
        cask = replace_one(cask, rf'^( +{label} +)"{SHA}"', rf'\g<1>"{digest}"')

    formula = cli
    for target in TARGETS:
        digest = sums[f"arcmd-cli-{version}-{target}.tar.gz"]
        formula = replace_one(
            formula,
            rf'^      url "{re.escape(cli_url(old, target))}"\n      sha256 "{SHA}"$',
            f'      url "{cli_url(version, target)}"\n      sha256 "{digest}"',
        )

    if old == version:
        if (cask, formula) != (desktop, cli):
            raise ValueError(f"checksums changed for published version {version}")
        return False

    # Finish validating both files before changing either one.
    (root / CASK).write_text(cask)
    (root / FORMULA).write_text(formula)
    return True


if __name__ == "__main__":
    latest = json.loads(subprocess.check_output(["gh", "api", f"repos/{REPO}/releases/latest"]))
    current = stable_version(latest)
    data = subprocess.check_output([
        "gh", "release", "download", f"v{current}", "--repo", REPO,
        "--pattern", MANIFEST, "--output", "-",
    ])
    changed = update(ROOT, latest, data)
    print(f"ArcMD {current} " + ("updated" if changed else "already current"))
