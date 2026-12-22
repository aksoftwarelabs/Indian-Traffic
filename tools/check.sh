#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
mkdir -p build
python3 tools/casepack.py data/shift.json
godot --headless --import
godot --headless --script tests/regression.gd
godot --headless --fixed-fps 60 --script tests/playthrough.gd
godot --headless --fixed-fps 60 --script tests/season.gd
godot --headless --fixed-fps 60 --script tests/relief.gd
godot --headless --fixed-fps 60 --script tests/patrol.gd
godot --headless --export-pack Android build/IndianCop.pck
godot --headless --main-pack build/IndianCop.pck --quit-after 8
