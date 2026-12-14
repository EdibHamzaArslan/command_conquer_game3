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

Test addon: GUT 9.7.1, vendored in `addons/gut/`. Its release notes only mention Godot 4.7 compatibility (no explicit 4.8 statement), so 4.8 support was confirmed by running the suite headless on Godot 4.8.stable, including after `rm -rf .godot`.
