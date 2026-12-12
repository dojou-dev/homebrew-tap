"""Pin the dojou Formula to a verified stable release, including the first one."""
import hashlib
from pathlib import Path
import re
import sys

tag, directory = sys.argv[1:]
if not re.fullmatch(r"v(?:0|[1-9][0-9]*)(?:\.(?:0|[1-9][0-9]*)){2}", tag):
    raise ValueError(f"Unexpected release tag: {tag}")

assets = Path(directory)
version = tag[1:]
name = f"dojou_{version}_darwin_arm64.tar.gz"
digest = hashlib.sha256((assets / name).read_bytes()).hexdigest()
if (assets / "SHA256SUMS").read_text().split() != [digest, name]:
    raise ValueError(f"Checksum mismatch for {name}")

formula = Path("Formula/dojou.rb")
recipe = formula.read_text()
homepage = "https://github.com/dojou-dev/dojou"
anchor = f'  homepage "{homepage}"\n'
before, current = recipe.split(anchor)
stable, head = current.split("\n  head do\n")
release = (
    f'  url "{homepage}/releases/download/{tag}/{name}"\n'
    f'  version "{version}"\n'
    f'  sha256 "{digest}"\n'
)
if stable:
    match = re.fullmatch(
        rf'  url "{re.escape(homepage)}/releases/download/v([0-9]+\.[0-9]+\.[0-9]+)/'
        r'dojou_\1_darwin_arm64\.tar\.gz"\n  version "\1"\n  sha256 "[0-9a-f]{64}"\n',
        stable,
    )
    if not match:
        raise ValueError("Unexpected stable Formula format")
    previous = match.group(1)
    if tuple(map(int, version.split("."))) < tuple(map(int, previous.split("."))):
        raise ValueError(f"Refusing downgrade from {previous} to {version}")
    if version == previous and stable != release:
        raise ValueError(f"Published release {tag} changed")
if stable != release:
    formula.write_text(before + anchor + release + "\n  head do\n" + head)
