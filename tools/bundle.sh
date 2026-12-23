#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
out=build/IndianCop-unsigned.aab
if test -d android/build; then
  echo "Use a clean checkout. Existing Android project left intact." >&2
  exit 1
fi
rm -f "$out"
godot --headless --install-android-build-template --export-release 'Android Bundle' "$out"
python3 tools/check_bundle.py "$out"
