# 02: Selection and movement

**What to build:** A few pre-placed Blue units (and one Red unit) appear on the map. The player can left-click a unit or building to select it, drag a box to select multiple Blue units, and Shift+click / Shift+drag to add to the selection. Right-clicking ground moves the selected units there along navigation paths around obstacles; a group spreads out near the target instead of stacking on one point, and units avoid each other on the way. Pressing S stops them.

**Blocked by:** 01 (Project scaffold, test harness, map and camera)

**Status:** ready-for-agent

- [ ] Click-select a single unit or building; clicking empty ground clears the selection
- [ ] Drag-box selects Blue units only; Shift adds to the existing selection
- [ ] Selected units show a clear selection indicator
- [ ] Right-click on ground issues a move; units path around obstacles and cross the river only at crossings
- [ ] A group move ends with units spread around the target point, not stacked; local avoidance prevents overlapping while moving
- [ ] S stops all selected units
- [ ] Each side (Blue/Red) is tracked as an owner on units and buildings, and Red units can't be commanded

## Notes from M1/01

- `S` is bound to `camera_pan_down` (the camera input actions are `camera_pan_*`). Resolve it against "S stops", for example stop wins while units are selected.
- The nav map needs about 5 physics frames after the map enters the tree before `map_get_path` returns anything; see `_wait_for_nav_sync` in `test/integration/test_skirmish_map.gd`.
- Baked nav-mesh points sit at y = 0.5 while the ground is at y = 0, so don't snap units to path Y, and compare distances on XZ.
- The map has no physics colliders, so pick the ground with `Plane(Vector3.UP, 0)` against the camera ray, not a physics raycast.
- Map obstacles are `NavigationObstacle3D` nodes with `avoidance_enabled` left at its default (true). If units use RVO avoidance, check the vertex winding pushes agents out.
