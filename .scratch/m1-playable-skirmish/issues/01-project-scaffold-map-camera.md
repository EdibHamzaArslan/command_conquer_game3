# 01: Project scaffold, test harness, map and camera

**What to build:** Opening the project in Godot 4.8 and pressing Play shows the M1 skirmish map: a flat, mirror-symmetric ground plane with impassable rock clusters and a river with 2–3 crossings, base areas in opposite corners, and a baked navigation mesh. The player looks at it through a fixed-angle, tilted RTS camera that pans with screen-edge scrolling and WASD/arrows, zooms with the mouse wheel within limits, and stays clamped to the map bounds. A headless test command runs the GDScript unit tests from the command line.

**Blocked by:** None (can start immediately)

**Status:** ready-for-agent

- [ ] Godot 4.8 project created, GDScript only, with a main scene that loads the skirmish map
- [ ] Test addon chosen (GUT or gdUnit4) after confirming Godot 4.8 compatibility; one sample test passes when run headless from the command line, and the run command is documented in CLAUDE.md
- [ ] Map is mirror-symmetric with bases in opposite corners, rock-cluster obstacles, and a river with 2–3 crossings; placeholder primitive meshes
- [ ] Navigation mesh baked so obstacles and the river are impassable except at crossings
- [ ] Camera: fixed tilt, no rotation; edge scroll + WASD/arrow pan; mouse-wheel zoom with min/max; clamped to map bounds
- [ ] Data-driven stats foundation: a Resource type for unit/building definitions (cost, HP, armor type, speed, range, damage, damage type, cooldown, build time, footprint, prerequisites) exists, ready for later tickets to fill in
