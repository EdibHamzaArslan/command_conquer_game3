# 10: Balance and performance pass

**What to build:** M1 meets its definition of done. Unit and building stats, damage multipliers, and cache sizes are tuned so a typical match against the AI lasts about 15 minutes, the safe caches run dry around minute 8–10, and the counters (Rifleman > infantry, Rocket Trooper > vehicles, Battle Tank > infantry and structures) are noticeable in play. Performance is profiled and fixed so 60 vs 60 units holds a steady 60 FPS on the development machine.

**Blocked by:** 08 (HUD polish and minimap), 09 (AI opponent)

**Status:** ready-for-agent

- [ ] Stats tuned via `.tres` data only (no hard-coded numbers in scripts)
- [ ] Typical match length vs the AI is about 15 minutes; safe caches run dry around minute 8–10
- [ ] Counters are clearly felt in playtests
- [ ] 60 vs 60 units fighting holds a steady 60 FPS (profiled; hotspots in targeting/pathfinding addressed)
- [ ] M1 definition of done verified: full match to Victory/Defeat with no blocking bugs; AI doesn't get stuck; AI beats a passive player; a deliberate player can beat the AI

## Notes from M1/01

- Whichever ticket adds the first export preset: exclude `test/*` and `addons/gut/*` from exports.
- Map size lives in two places: `SkirmishMap.BOUNDS` (`scripts/map/skirmish_map.gd`) and `MAP_SIZE` in `tools/generate_skirmish_map.gd`. Drift would be silent, since `test_reports_layout` asserts the literal value. Cheap fix: derive the generator's size from `SkirmishMap.BOUNDS`.
