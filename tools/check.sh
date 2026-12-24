#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
python3 tools/casepack.py data/shift.json
# A runtime script error can leave the engine exit code at zero.
run_engine_check() {
  local label="$1" expected="$2" log="build/$1.log"
  shift 2
  godot --headless "$@" 2>&1 | tee "$log"
  if grep -Eq 'SCRIPT ERROR:|^ERROR:|ObjectDB instances were leaked' "$log"; then
    echo "Godot errors in $label" >&2
    return 1
  fi
  if [[ -n "$expected" ]]; then
    grep -Eq "^$expected [0-9]+ FAILED 0$" "$log"
  fi
}
run_engine_check import "" --import
run_engine_check regression TOTAL --script tests/regression.gd
run_engine_check movement MOTION --fixed-fps 60 --script tests/movement.gd
run_engine_check playthrough PLAYTHROUGH --fixed-fps 60 --script tests/playthrough.gd
run_engine_check season STORY --fixed-fps 60 --script tests/season.gd
run_engine_check relief RELIEF --fixed-fps 60 --script tests/relief.gd
run_engine_check patrol PATROL --fixed-fps 60 --script tests/patrol.gd
run_engine_check operations OPERATIONS --fixed-fps 60 --script tests/operations.gd
run_engine_check career CAREER --fixed-fps 60 --script tests/career.gd
run_engine_check pack "" --export-pack Android build/IndianCop.pck
run_engine_check boot "" --main-pack build/IndianCop.pck --quit-after 8
