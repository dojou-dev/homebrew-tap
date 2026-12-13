"""Pin the Yanagi Cask to a verified stable release."""
import hashlib
from pathlib import Path
import re
import sys

tag, directory = sys.argv[1:]
if not re.fullmatch(r"v(?:0|[1-9][0-9]*)(?:\.(?:0|[1-9][0-9]*)){2}", tag):
    raise ValueError(f"Unexpected release tag: {tag}")

assets = Path(directory)
version = tag[1:]
name = "Yanagi.zip"
digest = hashlib.sha256((assets / name).read_bytes()).hexdigest()
if (assets / "SHA256SUMS").read_text().split() != [digest, name]:
    raise ValueError(f"Checksum mismatch for {name}")

cask = Path("Casks/yanagi.rb")
recipe = cask.read_text()
match = re.match(
    r'cask "yanagi" do\n  version "([0-9]+\.[0-9]+\.[0-9]+)"\n'
    r'  sha256 "([0-9a-f]{64})"\n',
    recipe,
)
if not match:
    raise ValueError("Unexpected Yanagi Cask format")
previous, checksum = match.groups()
if tuple(map(int, version.split("."))) < tuple(map(int, previous.split("."))):
    raise ValueError(f"Refusing downgrade from {previous} to {version}")
if version == previous:
    if checksum != digest:
        raise ValueError(f"Published release {tag} changed")
else:
    header = f'cask "yanagi" do\n  version "{version}"\n  sha256 "{digest}"\n'
    cask.write_text(header + recipe[match.end():])
