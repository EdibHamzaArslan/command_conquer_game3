Status: ready-for-agent

# M1: Playable skirmish vs AI

## Problem Statement

I want to make a lighter, original real-time strategy game in the base-building / supply-economy / unit-counter style of classic modern-warfare RTS games, built in Godot. Right now there is nothing playable. The first milestone must produce a complete, playable match: me versus a computer opponent on a single map, from start to Victory or Defeat.

## Solution

A 3D single-player skirmish built in Godot 4.8 with GDScript. Blue (the player) and Red (the AI) play the same faction on one hand-made, mirror-symmetric map. Workers collect a single resource, Supply, from finite caches and construct buildings on site. Buildings train three combat units with clear counters. A scripted AI builds, gathers, and attacks in growing waves. A match ends when one side has lost all its structures. Art is placeholder primitives in team colors; there is no sound and no lore.

The project codename is **Project Fieldline**. Everything is original: no names, factions, units, art, or maps from any existing game.

## User Stories

### Match flow
1. As a player, I want a main menu with Start and Quit, so that I can begin a match or exit.
2. As a player, I want to press Esc during a match to open a pause menu (Resume / Restart / Quit to menu) that freezes the game, so that I can stop or reset.
3. As a player, I want to see a Victory screen when every Red structure is destroyed, so that I know I won.
4. As a player, I want to see a Defeat screen when every Blue structure is destroyed, so that I know I lost.
5. As a player, I want a Restart button on the Victory/Defeat screen, so that I can quickly play again.
6. As a player, I want each side to start with 1 Command Center, 2 Workers, and 1000 Supply, so that matches open the same way every time.

### Camera
7. As a player, I want a fixed-angle, tilted top-down 3D camera, so that I can read the battlefield clearly.
8. As a player, I want to pan the camera with screen-edge scrolling and WASD/arrow keys, so that I can move around the map.
9. As a player, I want to zoom with the mouse wheel within sensible limits, so that I can switch between overview and detail.
10. As a player, I want the camera clamped to the map bounds, so that I can't lose the map.

### Selection and commands
11. As a player, I want to left-click a unit or building to select it, so that I can give it orders.
12. As a player, I want to drag a box to select multiple units of mine, so that I can command groups.
13. As a player, I want Shift+click and Shift+drag to add to my selection, so that I can build up groups.
14. As a player, I want right-click on ground to move, on an enemy to attack, and on a supply cache (with Workers) to gather, so that one context-sensitive click does the right thing.
15. As a player, I want A + left-click to attack-move, so that my units fight anything they meet on the way.
16. As a player, I want S to stop the selected units, so that I can cancel orders.
17. As a player, I want Ctrl+1–9 to assign control groups and 1–9 to recall them, so that I can manage my army quickly.
18. As a player, I want a group ordered to move to arrive near the target without stacking on one point, so that movement looks and works sensibly.

### Economy
19. As a player, I want Workers to collect Supply from caches and carry it to the nearest Command Center or Supply Depot, so that I earn income.
20. As a player, I want Workers on a gather order to keep making trips until the cache runs out, then move on to the nearest cache that still has supply, so that I don't have to babysit them.
21. As a player, I want supply caches to be finite and visibly shrink as they deplete, so that I can tell which ones are running out.
22. As a player, I want safe caches near my base and contested caches in the middle, so that the economy pushes both sides to fight over the map.
23. As a player, I want my current Supply shown in the HUD, so that I know what I can afford.

### Construction
24. As a player, I want to select a Worker, pick a building from its command card, and see a grid-snapped ghost preview that is green where placement is valid and red where it isn't, so that I can place buildings deliberately.
25. As a player, I want placement to be valid anywhere on clear ground (no obstacles, units, or buildings in the footprint), with no distance-from-base limit, so that I can build forward bases and towers.
26. As a player, I want the cost to be paid when placement is confirmed, so that I can't overspend.
27. As a player, I want the Worker to walk to the site and construct the building over time, with visible progress, so that construction feels physical.
28. As a player, I want a half-built structure to stay if its Worker dies or is reassigned, and any Worker to be able to resume it by right-clicking it, so that I don't lose my investment.
29. As a player, I want placed buildings to block movement, and units to path around them, so that walls and base layout matter.
30. As a player, I want the build menu to show unmet prerequisites (Vehicle Factory and Guard Tower require a Barracks), so that I know what to build next.

### Production
31. As a player, I want to train units from a building's command card, paying the cost when I queue them, so that I can build an army.
32. As a player, I want to queue up to 5 units per building and cancel queued units for a full refund, so that I can plan production.
33. As a player, I want to see the queue and the current item's progress, so that I know when units will be ready.
34. As a player, I want to right-click with a production building selected to set a rally point, so that new units gather where I want.
35. As a player, I want production blocked when I'm at the 60-unit cap, and the cap shown in the HUD, so that I understand why nothing is coming out.

### Combat
36. As a player, I want Riflemen to beat infantry, Rocket Troopers to beat vehicles, and Battle Tanks to beat infantry and structures, so that army composition matters.
37. As a player, I want damage to follow a damage-type × armor-type multiplier table, so that counters are consistent.
38. As a player, I want idle units to automatically attack enemies that come within range, chase briefly, and return to their position, so that my army defends itself.
39. As a player, I want units to always fire back when attacked, so that they don't stand still under fire.
40. As a player, I want Guard Towers to automatically attack enemies in range, so that I can defend my base.
41. As a player, I want health bars over damaged units and buildings, and a simple visual (tracer, muzzle flash, or shell) when something fires, so that I can read the fight.
42. As a player, I want destroyed units and buildings removed from the game, so that the battlefield stays readable.

### HUD
43. As a player, I want a selection panel showing what I've selected (name and health), so that I know what I'm commanding.
44. As a player, I want a command card with build/train buttons showing cost and hotkey, so that I can act fast.
45. As a player, I want a minimap with colored dots for units, buildings, and caches, where clicking jumps the camera, so that I can get around the map.

### AI opponent
46. As a player, I want the AI to follow a build order that adapts to which of its structures are still standing, so that it develops a real base.
47. As a player, I want the AI to keep its Workers gathering and to replace Workers it loses, so that its economy keeps running.
48. As a player, I want the AI to expand to new caches when nearby ones run out, so that it doesn't starve.
49. As a player, I want the AI to build a mixed army and attack in waves that grow over time, so that pressure builds up during the match.
50. As a player, I want the AI to pull units back to defend when its base is attacked, so that raiding it isn't free.
51. As a player, I want the AI never to get permanently stuck (idle Workers, blocked production, units stranded), so that every match plays out to a result.

## Implementation Decisions

- **Engine and language:** Godot 4.8 (installed at `~/.local/bin/godot`), GDScript only. Desktop target (Linux first, Windows export later), mouse and keyboard only.
- **Single-player only:** no lockstep or deterministic simulation. The game uses Godot physics and navigation freely.
- **3D, fixed-angle camera:** pan and zoom only, no rotation.
- **Placeholder art:** colored primitive meshes; Blue for the player, Red for the AI. No audio.
- **Map:** one flat ground plane with impassable obstacles (rock clusters, a river with 2–3 crossings), mirror-symmetric, bases in opposite corners. Built by hand in the editor. Size it for roughly 15-minute matches. Pathfinding uses a baked navigation mesh; building placement updates navigation.
- **Rules logic is separate from scenes.** Pure GDScript classes (no scene-tree dependency) own:
  - **Damage table:** damage types Gun / Rocket / Cannon × armor types Infantry / Vehicle / Structure → multiplier
  - **Economy:** each side's Supply balance, spending, refunds
  - **Production queue:** queue up to 5, progress over time, cancel and refund, unit-cap check
  - **Placement validation:** grid snapping, footprint vs obstacles/units/buildings
  - **Tech tree:** prerequisites per building and unit
  - **Win condition:** a side with zero structures loses
  - **AI decision logic:** what to build or train next, when to attack, when to defend

  Scene nodes (units, buildings, camera, HUD) call into these classes and display their results.
- **Data-driven stats:** every unit and building's cost, HP, armor type, speed, range, damage, damage type, attack cooldown, build time, footprint and prerequisites live in `.tres` Resource files.
- **Buildings:**
  - Command Center: starting building; trains Workers; supply drop-off
  - Supply Depot: requires Command Center; supply drop-off
  - Barracks: requires Command Center; trains Rifleman and Rocket Trooper
  - Vehicle Factory: requires Barracks; trains Battle Tank
  - Guard Tower: requires Barracks; static defense that auto-attacks
- **Units:**
  - Worker: gathers and builds; doesn't attack
  - Rifleman: Gun damage, Infantry armor
  - Rocket Trooper: Rocket damage, Infantry armor
  - Battle Tank: Cannon damage, Vehicle armor
- **Combat:** damage lands instantly when a unit fires (after its attack cooldown). Projectiles are visual only.
- **Economy:** one resource, Supply. No passive income, no power. Caches are finite; the safe caches run dry around minute 8–10.
- **Unit cap:** 60 per side.
- **Unit autonomy:** idle units auto-acquire targets in range, chase a short distance and return. Units always retaliate. No stances or formations. Local avoidance prevents stacking.
- **AI:** one difficulty, rule-based (build order + simple state). No fog, so the AI sees what the player sees: the whole map. It does not adapt its unit mix to the player's in M1.

### Delivery slices (in order; each must be playable before the next starts)
1. **Map, camera, selection, movement.** Map scene, RTS camera, selection (click, box, Shift), right-click move with pathfinding and avoidance, stop.
2. **Gathering and economy.** Supply caches, Worker gather loop, drop-off at Command Center or Supply Depot, Supply counter.
3. **Worker construction and placement.** Build menu, ghost preview, placement validation, paying on placement, construction progress, resuming half-built structures, navigation update.
4. **Production and rally points.** Train queues (max 5, cancel/refund), tech prerequisites, rally points, unit cap.
5. **Combat.** Damage table, attacking, auto-targeting, chase and return, retaliation, Guard Tower, attack-move, death and removal, health bars, fire visuals.
6. **Win/lose and menus.** Win condition, Victory/Defeat screens, main menu, pause menu, restart.
7. **HUD polish and minimap.** Selection panel, command card with hotkeys and costs, queue display, control groups, minimap with click-to-jump.
8. **AI opponent.** Build order, economy upkeep, expansion, attack waves, base defense, recovery from getting stuck.
9. **Balance and performance pass.** Tune the `.tres` stats and cache sizes toward ~15-minute matches, and profile 60 vs 60.

## Testing Decisions

- Good tests check behavior through a rules class's public interface (inputs → resulting state). They don't test private details or scene wiring.
- Unit-test the pure rules classes: damage table, economy, production queue, placement validation, tech tree, win condition, and AI decision logic (given a snapshot of game state, expect a chosen action).
- Test framework: a GDScript test addon compatible with Godot 4.8 (GUT or gdUnit4; check 4.8 support before picking). Tests must run headless from the command line.
- Feel and visuals (camera, movement, selection, UI) are checked by playtesting at the end of each slice.

### Definition of done for M1
1. A match can be launched and played start to Victory or Defeat with no blocking bugs.
2. The AI builds, gathers, expands and attacks without getting stuck.
3. The AI beats a passive player, and a deliberate player can beat it.
4. 60 vs 60 units holds a steady 60 FPS on the development machine.

## Out of Scope

These are deferred to later milestones (see `docs/roadmap.md`):
- Fog of war
- Power economy
- Terrain elevation
- Multiple factions
- Veterancy
- Commander powers and superweapons
- Real art, audio and music
- Lore, final names and theme
- More maps and a skirmish setup screen
- AI difficulty levels
- An AI that adapts its unit mix
- Unit stances and formations
- Save/load, a settings screen and match stats
- Multiplayer of any kind (no plans)
- Camera rotation
- Gamepad support

## Further Notes

- Originality: the genre and mechanics are fair game, but nothing may be copied from an existing title: no names, factions, units, art, maps, or music.
- Starting numbers (costs, HP, damage multipliers, cache sizes) are first guesses. Slice 9 is where they get tuned against the ~15-minute target.
