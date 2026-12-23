"""Inspect the unsigned bundle and each native library before handing it to QA."""
import re
import subprocess
import sys
import tempfile
from pathlib import Path
from zipfile import ZipFile


def verify(path):
    with ZipFile(path) as app, tempfile.TemporaryDirectory() as folder:
        if app.testzip():
            raise ValueError("Bad ZIP payload")
        files = set(app.namelist())
        required = {"BundleConfig.pb", "base/manifest/AndroidManifest.xml",
                    "base/assets/project.binary", "base/assets/src/career.gdc",
                    "base/assets/data/careers.json"}
        for arch in ("arm64-v8a", "x86_64"):
            required.add(f"base/lib/{arch}/libgodot_android.so")
        if required - files:
            raise ValueError(sorted(required - files))
        for name in sorted(files):
            if re.match(r"^META-INF/[^/]+\.(RSA|DSA|EC|SF)$", name, re.I):
                raise ValueError("Unexpected signature")
            if not name.endswith(".so"):
                continue
            library = Path(folder) / "lib.so"
            library.write_bytes(app.read(name))
            info = subprocess.check_output(["readelf", "-lW", library], text=True)
            segments = [int(row.split()[-1], 16) for row in info.splitlines()
                        if row.lstrip().startswith("LOAD ")]
            if not segments or min(segments) < 16384:
                raise ValueError(f"Segment alignment in {name}: {segments}")
            print(name, "minimum LOAD alignment", min(segments))
        print("Unsigned bundle verified")


if __name__ == "__main__":
    verify(sys.argv[1])
