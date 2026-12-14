#!/usr/bin/env bash
# Runs the GUT suite headless. Exits non-zero if any test fails, if godot fails,
# if a test script fails to load/parse, or if no tests ran.
# Extra arguments go to GUT, e.g. tools/run_tests.sh -gselect=test_camera_rig.gd
# Set GODOT to use a specific binary (default: godot on PATH).
# (GUT itself exits 0 in the last two cases, hence the output check.)
set -o pipefail
GODOT=${GODOT:-godot}
cd "$(dirname "$0")/.."

out=$(mktemp)
trap 'rm -f "$out"' EXIT

"$GODOT" --headless --import 2>&1 | tee "$out"
[ "${PIPESTATUS[0]}" -eq 0 ] || { echo "run_tests: godot --import failed" >&2; exit 1; }

"$GODOT" --headless -s addons/gut/gut_cmdln.gd -gexit "$@" 2>&1 | tee -a "$out"
status=${PIPESTATUS[0]}
[ "$status" -eq 0 ] || { echo "run_tests: GUT exited with $status" >&2; exit "$status"; }

if grep -qE 'Parse Error|Failed to load script|Nothing was run|does not extend GutTest' "$out"; then
	echo "run_tests: a test script failed to load/parse, or no tests ran" >&2
	exit 1
fi
