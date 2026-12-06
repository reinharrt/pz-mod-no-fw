import argparse
import hashlib
from pathlib import Path
import zipfile

parser = argparse.ArgumentParser(description="Build the runtime-only mod ZIP.")
parser.add_argument("version", help="Release version, for example v0.3.1")
args = parser.parse_args()
if not args.version.startswith("v") or any(char not in "v0123456789.-" for char in args.version):
    parser.error("version must look like v0.3.1")

root = Path(__file__).resolve().parents[1]
output = root / "dist"
output.mkdir(exist_ok=True)
archive = output / ("NoFastForwardSolo-" + args.version + ".zip")
files = {
    "mod.info": "mod.info",
    "42/mod.info": "42/mod.info",
    "42/media/lua/client/NoFastForwardSolo.lua": "42/media/lua/client/NoFastForwardSolo.lua",
    "LICENSE": "LICENSE",
    "NOTICE.md": "NOTICE",
}
with zipfile.ZipFile(archive, "w", zipfile.ZIP_DEFLATED) as package:
    package.writestr("NoFastForwardSolo/common/", "")
    for source, target in files.items():
        package.write(root / source, "NoFastForwardSolo/" + target)

checksum = hashlib.sha256(archive.read_bytes()).hexdigest()
archive.with_suffix(".zip.sha256").write_text(checksum + "  " + archive.name + "\n")
print(archive)
