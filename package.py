"""Run from the source directory with Python 3.10 or newer."""
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo
import hashlib

root = Path(__file__).resolve().parent
files = sorted(p for folder in ('ReadyOrNot',) for p in (root / folder).rglob('*') if p.is_file())
if not files:
    raise SystemExit("Missing source files")
files.extend(sorted(root.glob('README_*.txt')))
out = root / "RoN-PVP-Launcher-1.0.0-Standalone.zip"
with ZipFile(out, "w") as package:
    for path in files + [root / file for file in ("LICENSE", "NOTICE", "ATTRIBUTION.md", "THIRD_PARTY_NOTICES.md", "README.md")]:
        item = ZipInfo(path.relative_to(root).as_posix())
        package.writestr(item, path.read_bytes(), compress_type=ZIP_DEFLATED)
print(out.name, hashlib.sha256(out.read_bytes()).hexdigest())
