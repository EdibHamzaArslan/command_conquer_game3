## Agent skills

### Issue tracker

Issues live as local markdown files under `.scratch/<feature>/`. See `docs/agents/issue-tracker.md`.

### Triage labels

Default five-role vocabulary (`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`), recorded as a `Status:` line in each issue file. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: one `GLOSSARY.md` and `docs/adr/` at the repo root. See `docs/agents/domain.md`.

## Running tests

```
tools/run_tests.sh
```

Wraps `godot --headless --import && godot --headless -s addons/gut/gut_cmdln.gd -gexit`. Exits non-zero on any test failure, on a godot error, on a test script that fails to load/parse, or when no tests ran (GUT alone exits 0 in the last two cases; GUT 9.7.1 has no option to change that, so the wrapper checks the output). Tests live in `test/` in files named `test_*.gd` (config in `.gutconfig.json`).

Extra arguments pass through to GUT, so `tools/run_tests.sh -gselect=test_camera_rig.gd` runs one file and keeps the parse-error guard. The wrapper uses `godot` from PATH; set `GODOT=/path/to/godot` to override (the spec pins Godot 4.8 at `~/.local/bin/godot`).

Test addon: GUT 9.7.1, vendored in `addons/gut/`. Its release notes only mention Godot 4.7 compatibility (no explicit 4.8 statement), so 4.8 support was confirmed by running the suite headless on Godot 4.8.stable, including after `rm -rf .godot`.

## Regenerating the skirmish map

`scenes/map/skirmish_map.tscn` is generated output. Don't hand-edit it: change the layout in `tools/generate_skirmish_map.gd`, then run

```
godot --headless --import && godot --headless -s tools/generate_skirmish_map.gd
```

This rebuilds the scene and re-bakes its navigation mesh. Output is byte-identical for an unchanged layout, so `git diff` shows only real layout changes. The import step is needed on a fresh checkout: it builds the global class cache in `.godot/`, without which `class_name` types (e.g. `PlayerSide`) don't resolve in `-s` scripts and the generator exits 1 without writing.
