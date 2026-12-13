# 03: Gathering and economy

**What to build:** Each side starts with a Command Center, 2 Workers, and 1000 Supply. Finite supply caches sit on the map (safe ones near each base, contested ones in the middle). Right-clicking a cache with Workers selected sends them on a gather loop: pick up a load, carry it to the nearest Command Center or Supply Depot, deposit it, and repeat. Caches visibly shrink and disappear when empty, and Workers move on to the nearest cache that still has supply. The HUD shows the player's current Supply.

**Blocked by:** 02 (Selection and movement)

**Status:** ready-for-agent

- [ ] Match starts with Command Center + 2 Workers + 1000 Supply for both Blue and Red
- [ ] Supply caches placed symmetrically: safe caches near each base, contested caches in the middle; amounts come from data
- [ ] Right-click on a cache with Workers selected starts the gather loop; Workers return to the nearest drop-off (Command Center; Supply Depot once it exists)
- [ ] Caches deplete, shrink visually, and are removed when empty; Workers move on to the next nearest non-empty cache, or idle if none is left
- [ ] Economy rules class (balance, add, spend, can-afford, refund) lives outside scenes and is unit-tested
- [ ] HUD Supply counter updates live
