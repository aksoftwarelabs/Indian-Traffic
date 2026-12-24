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
        # Godot's Gradle build places game data in an install-time asset pack.
        modules = {item.split("/")[0] for item in files}
        print("Bundle modules", sorted(modules))
        assets = [name for name in files if name.endswith("/assets/project.binary")]
        if len(assets) != 1:
            raise ValueError(f"Expected one project in bundle, got {assets}")
        module = assets[0].split("/")[0]
        if module != "base" and b"install-time" not in app.read(f"{module}/manifest/AndroidManifest.xml"):
            raise ValueError(f"Unexpected assets module {module}")
        required = {"BundleConfig.pb", "base/manifest/AndroidManifest.xml",
                    f"{module}/manifest/AndroidManifest.xml",
                    f"{module}/assets/src/career.gdc", f"{module}/assets/src/lineup.gdc",
                    f"{module}/assets/src/welfare.gdc", f"{module}/assets/src/transfer.gdc",
                    f"{module}/assets/data/travellers.json", f"{module}/assets/data/careers.json"}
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
