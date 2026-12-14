# M1 / 01: Project scaffold, test harness, map and camera

**Status:** ready-for-agent

**Parent:** `.scratch/m1-playable-skirmish/spec.md` (delivery slice 1, ticket `issues/01-project-scaffold-map-camera.md`)

## Problem Statement

Project Fieldline has a milestone spec and ten tickets but no Godot project. There is nothing to open, press Play on, or run tests against. Every later M1 ticket (selection, economy, construction, combat, AI) assumes a map with navigation, a camera to see it, a place for unit and building stats, and a way to run unit tests headless. Until that groundwork exists, none of them can start.

## Solution

A Godot 4.8 GDScript project that opens on the M1 skirmish map when you press Play. The map is a flat, mirror-symmetric battlefield with Blue's base in one corner and Red's in the opposite corner. Rock clusters and a river with three crossings are impassable, and they are baked into a navigation mesh that later tickets will path on. The player sees the map through a fixed-angle, tilted RTS camera. It pans with screen-edge scrolling and WASD/arrow keys, zooms with the mouse wheel within limits, never rotates, and can't leave the map bounds.

Alongside the map:
- A Resource type for unit and building definitions holds every stat later tickets need.
- A GDScript test addon runs unit tests headless with one documented command.

## User Stories

### Opening and running the project
1. As the developer, I want to open the project folder in Godot 4.8 without import errors or missing-dependency warnings, so that I can start working right away.
2. As the developer, I want pressing Play to load straight into the skirmish map, so that I can see the current state of the game without navigating anything.
3. As the developer, I want the project to be GDScript only, with no C# or GDExtension setup, so that the toolchain stays simple.
4. As the developer, I want the project named Project Fieldline in its settings, so that the window title and project list match the codename.
5. As the developer, I want generated folders (the editor cache, builds) ignored by git, so that commits contain only source.

### Test harness
6. As the developer, I want a GDScript test addon that I've confirmed works with Godot 4.8, so that tests don't break on engine quirks.
7. As the developer, I want to run all unit tests with one headless command from the terminal, so that I and AFK agents can check work without opening the editor.
8. As the developer, I want the test command to exit non-zero when any test fails, so that scripts and agents can tell pass from fail.
9. As the developer, I want the test command documented in CLAUDE.md, so that every agent working on later tickets finds and uses it.
10. As the developer, I want tests kept in their own folder, separate from game code, so that they don't ship in exports.
11. As the developer, I want at least one real test passing from day one, so that I know the harness works before later tickets depend on it.

### Map layout
12. As a player, I want a flat ground plane big enough for roughly 15-minute matches, so that there's room to build, expand and fight.
13. As a player, I want my base area in one corner and the enemy's in the opposite corner, so that the two sides start as far apart as possible.
14. As a player, I want the map mirror-symmetric between the two bases, so that neither side has a terrain advantage.
15. As a player, I want rock clusters scattered across the map, so that the terrain has chokepoints and routes to think about.
16. As a player, I want a river between the two bases with three crossings (one central, two on the flanks), so that attacks funnel through predictable points.
17. As a player, I want the river and rocks to look clearly different from open ground, so that I can see what's impassable at a glance.
18. As a player, I want the crossings to read clearly as crossings, so that I know where my units can get across.
19. As a player, I want Blue and Red base areas to be roomy and free of obstacles, so that I can lay out a base.
20. As a player, I want placeholder primitive meshes with flat, distinct colors, so that the map is readable even without real art.
21. As a player, I want simple lighting that shows the shapes of rocks and the river, so that the 3D scene is easy to read.

### Navigation
22. As a later ticket's implementer, I want a navigation mesh baked and saved with the map, so that units can request paths the moment the map loads.
23. As a player, I want rock clusters to be impassable, so that units route around them.
24. As a player, I want the river to be impassable except at the crossings, so that the crossings matter strategically.
25. As a player, I want a walkable route between the two bases, so that the armies can always reach each other.
26. As a later ticket's implementer, I want the map to expose its bounds, each side's base position, and the crossing positions, so that I can spawn starting units and the AI can plan routes without hard-coding coordinates.
27. As a later ticket's implementer, I want obstacles to carve the navigation mesh the same way buildings will later, so that adding placed buildings to navigation reuses the same approach.

### Camera
28. As a player, I want the camera to look down at a fixed tilt, so that I can read the battlefield clearly.
29. As a player, I want the camera never to rotate, so that north always stays at the same place on screen.
30. As a player, I want the camera to pan when I push the mouse to a screen edge, so that I can scroll without the keyboard.
31. As a player, I want to pan with WASD and the arrow keys, so that I can scroll without the mouse.
32. As a player, I want panning diagonally (two keys, or a screen corner) to move at the same speed as panning straight, so that scrolling feels even.
33. As a player, I want pan speed to stay the same on screen whatever the frame rate, so that scrolling feels consistent.
34. As a player, I want to zoom in and out with the mouse wheel, so that I can switch between overview and detail.
35. As a player, I want zoom limited to a minimum and maximum, so that I can't clip into the ground or zoom out into nothing.
36. As a player, I want pan speed to grow as I zoom out, so that crossing the map at overview zoom isn't slow.
37. As a player, I want the camera to stay within the map bounds, so that I can't lose the map.
38. As a player, I want edge scrolling to stop when the game window loses focus or the mouse leaves the window, so that the camera doesn't drift while I'm in another app.
39. As a player, I want the camera to start over my own base, so that I can act immediately.
40. As a later ticket's implementer, I want a camera method that jumps to a world position (clamped to bounds), so that the minimap's click-to-jump can use it.

### Data-driven stats foundation
41. As a later ticket's implementer, I want one Resource type for unit and building definitions, so that every stat lives in editable `.tres` files instead of code.
42. As a later ticket's implementer, I want each definition to hold display name, cost, HP, armor type, speed, attack range, damage, damage type, attack cooldown, build time, footprint and prerequisites, so that economy, production, combat, construction and the tech tree can all read from it.
43. As a later ticket's implementer, I want damage types (Gun, Rocket, Cannon) and armor types (Infantry, Vehicle, Structure) defined once as shared enums, so that the damage table and definitions use the same values.
44. As a later ticket's implementer, I want prerequisites stored as references to other definitions, so that the tech tree can check them without string matching.
45. As a later ticket's implementer, I want the footprint expressed in grid cells, so that placement validation can snap and test it directly.
46. As a designer tuning balance in slice 9, I want to edit stats in the Godot inspector, so that tuning doesn't need code changes.

## Implementation Decisions

- **Engine and project:** Godot 4.8 at `~/.local/bin/godot` (verified `4.8.stable.official`), GDScript only, project name "Project Fieldline". The main scene is a top-level game scene that instances the map and the camera rig. Later tickets add the HUD, selection and units to this game scene, not to the map.
- **Test addon:** Pick GUT or gdUnit4 only after confirming its current release officially supports Godot 4.8 and runs headless (a release note or compatibility table, plus actually running it). If both qualify, prefer GUT: its command-line runner is simpler. Vendor the addon into the repo so tests run without network access. Document the exact headless command in CLAUDE.md, including that it exits non-zero on failure. Tests live in a top-level test folder that exports exclude.
- **Map module:** One map scene built by hand in the editor, with one script giving it a small read-only interface for other code:
  - the playable bounds, as a rectangle on the ground plane
  - the base position for each side (Blue, Red), as marker nodes in the scene
  - the crossing positions, as marker nodes at the centre of each crossing

  Nothing else outside the map should need to know its internal layout.
- **Map layout:**
  - Bases go in opposite corners (Blue south-west, Red north-east). The mirror axis is the diagonal between the other two corners, and the river runs along that axis.
  - Three crossings: one at the centre and one on each flank, each wide enough for several units abreast. Crossings sit on the mirror axis, so they are self-symmetric.
  - Rock clusters come in mirrored pairs, made from box/cylinder primitives.
  - Starting size is about 256 × 256 world units; this is a first guess, tuned in slice 9. Base areas are kept clear of obstacles.
  - Colors: ground muted green, rocks grey, river blue, crossings sand/brown. One directional light and a world environment.
- **Navigation:**
  - A single navigation region covers the ground and is baked in the editor; the baked mesh is saved with the scene.
  - Rocks and river carve the mesh at bake time as obstacles. The river is flat, so it can't rely on height to block walking; it needs an explicit obstacle or a gap in the walkable source geometry.
  - Agent radius and height for the bake should suit the largest planned unit (the Battle Tank), so infantry and tanks share one mesh in M1.
  - The ticket-03 rule "building placement updates navigation" should reuse this carving approach, so choose a method that can be re-baked at runtime.
- **Camera module:** A camera rig, with a pivot on the ground plane and a child camera at a fixed pitch (about 55–60°) and fixed yaw.
  - **Public interface:** pan by a direction for a time step, zoom by a number of wheel steps, jump to a world position, and set the bounds. It also exposes the current focus point and zoom distance.
  - **Zoom** changes the camera's distance along its view axis, clamped between min and max.
  - **Clamping** applies to the focus point (the ground point at screen centre), so the map edge is reachable at every zoom.
  - **Input:** keyboard input uses named Input Map actions (for example pan left/right/up/down bound to WASD and arrows). Edge-scroll margin is a few pixels and only active while the window has focus and the mouse is inside it. Input handling only translates events into calls on the public interface, so tests drive the same code as players.
  - **Startup:** the game scene gives the rig its bounds from the map and starts it over Blue's base.
- **Stats Resource:** One custom Resource type for unit and building definitions, with fields:
  - display name, Supply cost, max HP, armor type, move speed, attack range, damage, damage type, attack cooldown (seconds), build time (seconds), footprint (grid cells, integer 2D)
  - prerequisites (a list of other definitions)

  Damage-type and armor-type enums are declared once, in this type, for later rules classes to reuse. Damage type includes a "none" value for units and buildings that don't attack, such as the Worker. Fields that don't apply stay at zero (buildings have zero speed, units zero footprint). This ticket ships the type and, at most, a sample definition used by tests. The real M1 definitions come in the tickets that need them.
- **Rules/scene split** (from the parent spec): The stats Resource is plain data with no scene-tree dependency. The map and camera are scene nodes. No rules classes are needed yet.

## Testing Decisions

- **What makes a good test:** It drives a module through its public interface and checks behavior someone could observe. Examples: a path exists, a point isn't walkable, the camera stays in bounds. It doesn't assert node names, internal child order, or private fields. Feel (scroll speed, tilt, colors) is checked by playtesting, not tests.
- **Seam 1: map scene via navigation queries (main seam).** Load the map scene headless and wait for the navigation map to sync (at least one physics frame). Then query the navigation server:
  - a path exists from Blue's base position to Red's
  - points inside each rock cluster and on the river away from crossings are not on the nav mesh (closest-point distance above a small tolerance)
  - every point where a base-to-base path crosses the river axis lies within a crossing's width of some crossing position
  - path lengths from each base to the map centre are equal within a tolerance (checks the mirror symmetry)
  - the map reports bounds, two base positions and three crossing positions

  Rock and river probe points come from the scene's obstacle nodes, found via a group, so the tests don't hard-code coordinates.
- **Seam 2: camera rig via its public interface.** Instantiate the rig with known bounds and call pan/zoom/jump directly. Assert that:
  - large pans in every direction (including diagonals) leave the focus point clamped inside the bounds
  - zooming past either end stops at min/max
  - diagonal pan distance equals straight pan distance for the same time step
  - jump-to clamps out-of-bounds targets

  No synthetic input events; input translation is covered by playtesting.
- **Seam 3: stats Resource.** Create or load a sample definition and read back every field, including a prerequisite reference. This doubles as the harness smoke test.
- **Prior art:** None. This is the first code in the repo, and these tests set the pattern later tickets follow (rules-class tests through public methods, scene tests through a small public interface).

## Out of Scope

- Units, buildings, selection, movement and orders (ticket 02 onward). The map only exposes base positions; it doesn't spawn anything.
- Supply caches and their placement (ticket 03). The base areas and centre are left open for them.
- Runtime navigation updates for placed buildings (ticket 04). This ticket only picks a carving approach that allows it.
- The minimap (ticket 08). This ticket only provides the camera's jump-to.
- Real M1 stat values and `.tres` files for each unit and building.
- Everything in the parent spec's Out of Scope list: camera rotation, terrain elevation, fog of war, gamepad, multiple maps, real art and audio.
- CI setup; the headless command is run locally.

## Further Notes

- Map size, crossing width, camera pitch, zoom limits and pan speeds are first guesses. Slice 9 tunes them against the ~15-minute target and how it feels to play.
- There's no GLOSSARY.md yet. Terms used here (Supply, Blue/Red side, base position, crossing, definition) match the parent spec; record them via `/domain-modeling` once they firm up.
- Originality: the map layout is original. Don't recreate a known map from any existing game.
