# 07: Win/lose and menus

**What to build:** Launching the game opens a main menu with Start and Quit. Start begins a skirmish. During the match, Esc opens a pause menu that freezes the game, with Resume, Restart, and Quit to menu. When every Red structure is destroyed the player sees a Victory screen; when every Blue structure is destroyed, a Defeat screen. Both offer Restart and back-to-menu.

**Blocked by:** 06 (Combat)

**Status:** ready-for-agent

- [ ] Main menu with Start and Quit is the project's entry scene
- [ ] Esc pauses the whole simulation and opens Resume / Restart / Quit to menu
- [ ] Win condition rules class: a side with zero structures (including unfinished ones) loses; unit-tested
- [ ] Victory and Defeat screens appear at match end, with Restart and Main menu
- [ ] Restart produces a clean new match with the starting state (Command Center, 2 Workers, 1000 Supply, full caches)
