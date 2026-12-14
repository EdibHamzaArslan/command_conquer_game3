# 04: Worker construction and placement

**What to build:** With a Worker selected, the command card offers the five buildings (Command Center, Supply Depot, Barracks, Vehicle Factory, Guard Tower), each with its cost and with unmet prerequisites shown as unavailable. Picking one shows a grid-snapped ghost that is green on clear ground and red where the footprint overlaps obstacles, units or buildings. Confirming placement pays the cost; the Worker walks to the site and builds it over time with visible progress. If the Worker dies or is given another order, the half-built structure stays, and any Worker can resume it by right-clicking it. Finished and in-progress buildings block movement, and units path around them. A finished Supply Depot works as a drop-off.

**Blocked by:** 03 (Gathering and economy)

**Status:** ready-for-agent

- [ ] Worker command card lists all 5 buildings with cost; Vehicle Factory and Guard Tower are unavailable until the player owns a completed Barracks
- [ ] Grid-snapped ghost preview, green/red by placement validity; Esc or right-click cancels placement
- [ ] Placement is valid anywhere on clear ground: no obstacles, units, or buildings in the footprint, and no distance-from-base limit
- [ ] Cost is paid on confirm; placement is refused if the player can't afford it
- [ ] Worker walks to the site and constructs over the building's build time, with a visible progress indicator
- [ ] A half-built structure stays if its Worker dies or is reassigned; right-click with any Worker resumes it
- [ ] Navigation updates when a building is placed, so units path around it
- [ ] Placement validation and tech-tree prerequisites are rules classes outside scenes, with unit tests
- [ ] All 5 building definitions exist as `.tres` data

## Notes from M1/01

- Building obstacles must be `NavigationObstacle3D` nodes with `affect_navigation_mesh = true` and `carve_navigation_mesh = false` (as the map's obstacles are), placed under the map's `NavigationRegion3D` and added to group `nav_source`. The region uses `SOURCE_GEOMETRY_GROUPS_EXPLICIT`, so a re-bake ignores anything outside that group.
- Add `SkirmishMap` methods for this (for example `add_navigation_obstacle(node)` and an async `rebake_navigation()`) rather than reaching into `NavigationRegion3D/Obstacles`, so nothing outside the map knows its layout.
- The bake parses RenderingServer meshes at runtime and logs a warning (seen in the generator log). Consider colliders or cached source geometry, and bake asynchronously (256 x 256 map).
- Rock obstacle footprints (14 x 14, plus 1.5 agent-radius erosion) are larger than the rock visuals, so units stop short of visible rock.
