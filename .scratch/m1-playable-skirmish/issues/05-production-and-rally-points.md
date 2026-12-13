# 05: Production and rally points

**What to build:** Selecting a completed production building shows what it can train: Command Center → Worker, Barracks → Rifleman and Rocket Trooper, Vehicle Factory → Battle Tank. Clicking a train button pays the cost and adds the unit to a queue of up to 5; the panel shows the queue and the current item's progress, and cancelling a queued unit gives a full refund. Finished units appear at the building and walk to its rally point, which the player sets by right-clicking with the building selected. Production pauses while the side is at the 60-unit cap, and the HUD shows the unit count against the cap.

**Blocked by:** 04 (Worker construction and placement)

**Status:** ready-for-agent

- [ ] Command Center trains Worker; Barracks trains Rifleman and Rocket Trooper; Vehicle Factory trains Battle Tank
- [ ] Cost is paid on queueing; the queue holds max 5; cancelling refunds in full
- [ ] Queue contents and current-item progress are visible when the building is selected
- [ ] Right-click with a production building selected sets its rally point; new units move there
- [ ] Production waits while the side is at 60 units; the HUD shows "units / 60"
- [ ] Production queue is a rules class outside scenes, unit-tested (queue limit, progress, cancel/refund, cap blocking)
- [ ] All 4 unit definitions exist as `.tres` data
