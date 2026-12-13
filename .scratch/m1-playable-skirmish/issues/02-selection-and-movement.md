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
