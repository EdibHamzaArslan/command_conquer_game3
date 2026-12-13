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
