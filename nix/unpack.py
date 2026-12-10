"""Verify and install only the exact regular files named in the release manifest."""
import hashlib
import json
import re
import stat
import sys
import zipfile
from pathlib import Path, PurePosixPath

archive, manifest, pins, output = map(Path, sys.argv[1:])
expected = json.loads(manifest.read_text())
pin = json.loads(pins.read_text())
assert len(expected) == pin["files"] and all(re.fullmatch("[0-9a-f]{64}", s) for s in expected.values())
root = "directing-stickman-videos"
with zipfile.ZipFile(archive) as z:
    entries = {}
    seen = set()
    for entry in z.infolist():
        name = entry.filename.rstrip("/")
        p = PurePosixPath(name)
        mode = stat.S_IFMT(entry.external_attr >> 16)
        assert not entry.flag_bits & 1 and mode in (0, stat.S_IFDIR, stat.S_IFREG), name
        assert p.parts and p.parts[0] == root and p.as_posix() == name
        assert re.search(r"[\\\\\x00-\x1f\x7f]", name) is None and ".." not in p.parts
        assert name not in seen, name
        seen.add(name)
        if entry.is_dir():
            continue
        rel = p.relative_to(root).as_posix()
        assert rel in expected and rel not in entries, rel
        entries[rel] = entry
    assert entries.keys() == expected.keys()
    assert sum(entry.file_size for entry in entries.values()) == pin["expandedBytes"]
    for rel, entry in sorted(entries.items()):
        dest = output / rel
        dest.parent.mkdir(parents=True, exist_ok=True)
        digest = hashlib.sha256()
        with z.open(entry) as src, dest.open("xb") as dst:
            while block := src.read(1024 * 1024):
                digest.update(block)
                dst.write(block)
        assert digest.hexdigest() == expected[rel], rel
print(f"Verified {len(entries)} pinned release files and all per-entry SHA-256 digests")
