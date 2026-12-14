# M1 / 01: Project scaffold, map and camera — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Pressing Play in Godot 4.8 shows the mirror-symmetric M1 skirmish map with a baked navigation mesh, seen through a clamped, pan/zoom RTS camera. One headless command runs the GDScript unit tests.

**Architecture:** A top-level game scene instances a map scene and a camera rig scene, then wires the map's bounds and Blue base position into the camera. A headless generator script produces the map scene and bakes its navigation mesh. The generator is the source of truth for the layout: it guarantees mirror symmetry by placing every obstacle as a mirrored pair. Obstacles carve the navigation mesh through `NavigationObstacle3D` nodes, which is the same mechanism ticket 04 will reuse for placed buildings. Unit/building stats are a plain `Resource` class with no scene-tree dependency.

**Tech Stack:** Godot 4.8 (`~/.local/bin/godot`, `4.8.stable.official`), GDScript only, GUT (vendored in `addons/gut/`; fall back to gdUnit4 only if GUT fails on 4.8).

**Spec:** `.scratch/m1-scaffold-map-camera/spec.md` (parent: `.scratch/m1-playable-skirmish/spec.md`)

## Global Constraints

- Godot 4.8, GDScript only. No C#, no GDExtension.
- Project name in project settings: `Project Fieldline`.
- Placeholder primitive meshes only, with flat colors: ground muted green, rocks grey, river blue, crossings sand/brown. One directional light plus a world environment.
- Camera: fixed tilt (55–60° pitch), never rotates; pan with edge scroll + WASD/arrows; mouse-wheel zoom between min and max; focus point clamped to map bounds.
- Map: mirror-symmetric, Blue base south-west, Red base north-east, river along the mirror diagonal with exactly 3 crossings (centre + two flanks), base areas clear of obstacles, about 256 × 256 world units.
- Stats Resource fields: display name, Supply cost, max HP, armor type, move speed, attack range, damage, damage type, attack cooldown (s), build time (s), footprint (grid cells, `Vector2i`), prerequisites (list of other definitions). Damage types: NONE, GUN, ROCKET, CANNON. Armor types: INFANTRY, VEHICLE, STRUCTURE.
- Tests check behaviour through public interfaces only. They never assert node names, child order or private fields.
- The test command must be documented in `CLAUDE.md` and must exit non-zero on failure.
- Originality: no names, layouts or assets from any existing game.

## Coordinate conventions (all tasks)

- Ground plane is XZ, with `y = 0`. North = −Z, east = +X. The map is centred on the origin.
- Bounds: `Rect2(-128, -128, 256, 256)`, where `Rect2.position.x`/`.y` are world X/Z.
- Mirror: reflection across the line `x == z`, mapping `(x, z) → (z, x)`. Blue base `(-96, 0, 96)`, Red base `(96, 0, -96)`.
- River runs along `x == z` from corner to corner, 16 units wide. Crossing centres are `(-64, 0, -64)`, `(0, 0, 0)` and `(64, 0, 64)`, each with a 12-unit gap in the river.

## Review Focus

1. **Fresh clone:** with no `.godot/` cache, the documented test command must still work, because the class cache doesn't exist yet. Pinned in Task 1, Step 6.
2. **Failing test → exit code:** a red test must make the command exit non-zero, otherwise agents treat failures as passes. Pinned in Task 1, Step 6.
3. **Frame spikes:** a huge `delta` (a 1-second hitch) or a long series of wheel steps must still leave the camera inside its bounds and zoom limits. Pinned in Task 2 tests (`test_huge_pan_stays_in_bounds`, `test_zoom_clamps`).
4. **River at crossing edges:** units must not slip across the river beside a crossing. Every place a base-to-base path crosses the river axis must lie within a crossing's half-width. Pinned in Task 3 (`test_paths_cross_river_only_at_crossings`), checked on paths through all three crossings.
5. **Re-running the generator:** regenerating the map must give the same layout and still pass the map tests, so the generated scene never drifts from its source. Pinned in Task 3, Step 6.

---

### Task 1: Project scaffold, GUT harness and stats Resource

**Files:**
- Create: `project.godot`, `.gutconfig.json`, `addons/gut/**` (vendored)
- Create: `scripts/data/entity_definition.gd`
- Test: `test/unit/test_entity_definition.gd`
- Modify: `CLAUDE.md` (add a `## Running tests` section)

**Interfaces:**
- Produces: `class_name EntityDefinition extends Resource` with:
  - `enum DamageType { NONE, GUN, ROCKET, CANNON }`
  - `enum ArmorType { INFANTRY, VEHICLE, STRUCTURE }`
  - `@export` fields: `display_name: String`, `cost: int`, `max_hp: int`, `armor_type: ArmorType`, `move_speed: float`, `attack_range: float`, `damage: int`, `damage_type: DamageType` (default `NONE`), `attack_cooldown: float`, `build_time: float`, `footprint: Vector2i`, `prerequisites: Array[EntityDefinition]`
- Produces: the test command (used by every later task), referred to below as **TEST_CMD**:
  `godot --headless --import && godot --headless -s addons/gut/gut_cmdln.gd -gexit`

- [ ] **Step 1: Create `project.godot`.** Set `config/name="Project Fieldline"`, Godot 4.8 features, and enable the GUT plugin. Leave the main scene unset for now (Task 4 sets it). Run `godot --headless --import` and expect exit 0.
- [ ] **Step 2: Vendor GUT.** Download GUT release `v9.7.1` from `https://github.com/bitwes/Gut/releases` and copy only its `addons/gut/` folder into the repo. Add `.gutconfig.json` with `"dirs": ["res://test/"]`, `"include_subdirs": true`, `"prefix": "test_"`, `"should_exit": true`. If GUT 9.7.1 fails to load or run on 4.8, try GUT's `main` branch. If that also fails, switch to gdUnit4: use its latest release, update TEST_CMD to its headless runner, and say so in the report.
- [ ] **Step 3: Write the failing test `test/unit/test_entity_definition.gd`** (`extends GutTest`):
  - `test_defaults`: `EntityDefinition.new()` has `damage_type == EntityDefinition.DamageType.NONE`, `footprint == Vector2i.ZERO` and empty `prerequisites`.
  - `test_round_trip_through_tres`:
    - Build `barracks` (display_name `"Barracks"`, cost 300, max_hp 800, armor `STRUCTURE`, build_time 20.0, footprint `Vector2i(3, 3)`).
    - Build `tower` with every field set to a distinct non-default value: display_name `"Guard Tower"`, cost 250, max_hp 600, armor `STRUCTURE`, move_speed 0.0, attack_range 12.0, damage 15, damage_type `GUN`, attack_cooldown 1.0, build_time 15.0, footprint `Vector2i(2, 2)`, `prerequisites = [barracks]`.
    - Save it with `ResourceSaver.save(tower, "user://test_tower.tres")`, then load it back with `ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)`.
    - Assert that every field equals the value set, and that `loaded.prerequisites[0].display_name == "Barracks"`.
    - Remove the file in `after_each`.
- [ ] **Step 4: Run TEST_CMD.** Expect FAIL, because `EntityDefinition` doesn't exist yet.
- [ ] **Step 5: Implement `scripts/data/entity_definition.gd`** following the Interfaces block. Add a doc comment saying that fields which don't apply stay zero (buildings: `move_speed`; units: `footprint`).
- [ ] **Step 6: Verify the harness end to end:**
  - (a) Run TEST_CMD. Expect both tests to pass and exit code 0.
  - (b) Temporarily add a failing assert, run, expect a non-zero exit code, then revert it.
  - (c) Run `rm -rf .godot` and then TEST_CMD again. Expect a pass, which proves a fresh clone works.
- [ ] **Step 7: Add `## Running tests` to `CLAUDE.md`.** Include: TEST_CMD verbatim; that it exits non-zero on failure; that tests live in `test/` with files named `test_*.gd`; and the addon name and version chosen, with a one-line note on how you confirmed Godot 4.8 compatibility.
- [ ] **Step 8: Commit.** `git add project.godot .gutconfig.json addons/ scripts/ test/ CLAUDE.md`, then `git commit -m "feat: Godot project scaffold, GUT harness, EntityDefinition resource"`

### Task 2: Camera rig

**Files:**
- Create: `scripts/camera/camera_rig.gd`, `scenes/camera/camera_rig.tscn`
- Modify: `project.godot` (input actions)
- Test: `test/unit/test_camera_rig.gd`

**Interfaces:**
- Consumes: TEST_CMD (Task 1).
- Produces: `class_name CameraRig extends Node3D`. The rig's origin is the focus point on the ground. It has a child `Camera3D` at fixed pitch and yaw 0, looking north, placed at `zoom_distance` back along its view axis.
  - `@export var pitch_degrees := 57.0`
  - `@export var min_zoom := 20.0`, `@export var max_zoom := 90.0`, `@export var zoom_step := 5.0`, `@export var start_zoom := 50.0`
  - `@export var pan_speed_per_zoom := 1.0` (world units per second = `pan_speed_per_zoom * zoom_distance`)
  - `@export var edge_margin_px := 8`
  - `func set_bounds(bounds: Rect2) -> void` (immediately re-clamps the focus point)
  - `func pan(direction: Vector2, delta: float) -> void`: `direction.x` +right = +X (east), `direction.y` +down = +Z (south); a direction longer than 1 is normalised
  - `func zoom(steps: float) -> void`: positive steps zoom out (distance `+= steps * zoom_step`), clamped to `[min_zoom, max_zoom]`
  - `func jump_to(world_position: Vector3) -> void`: moves the focus to the position's XZ, clamped
  - `func get_focus_point() -> Vector3` (with `y == 0`), `func get_zoom_distance() -> float`
- Produces: input actions `camera_pan_left` (A, Left), `camera_pan_right` (D, Right), `camera_pan_up` (W, Up), `camera_pan_down` (S, Down).

- [ ] **Step 1: Write the failing tests `test/unit/test_camera_rig.gd`.** Instantiate `camera_rig.tscn`, add it with `add_child_autofree`, and call `set_bounds(Rect2(-128, -128, 256, 256))`.
  - `test_starts_at_start_zoom`: `get_zoom_distance() == 50.0`.
  - `test_huge_pan_stays_in_bounds`: for each of the 8 directions `Vector2(±1/0, ±1/0)`, call `jump_to(Vector3.ZERO)` then `pan(dir, 1000.0)`. Assert the focus X and Z are both within `[-128, 128]`, and that a pan of `Vector2(1, 0)` ends at X exactly 128.
  - `test_diagonal_same_speed_as_straight`: from the origin, `pan(Vector2(1, 0), 0.1)` moves a distance `d1`; from the origin, `pan(Vector2(1, 1), 0.1)` moves `d2`. Assert `d1 ≈ d2` (eps 0.001) and `d1 ≈ 0.1 * 50.0`.
  - `test_pan_speed_grows_with_zoom`: the distance moved at max zoom is greater than at min zoom for the same `pan(Vector2(1, 0), 0.1)`.
  - `test_zoom_clamps`: `zoom(100)` gives `90.0`; `zoom(-100)` gives `20.0`.
  - `test_jump_to_clamps`: `jump_to(Vector3(500, 7, -500))` gives focus `Vector3(128, 0, -128)`.
  - `test_never_rotates`: after pans, zooms and jumps, the camera's global basis equals its initial basis (`is_equal_approx`).
- [ ] **Step 2: Run TEST_CMD.** Expect the camera tests to FAIL.
- [ ] **Step 3: Implement `CameraRig` and `camera_rig.tscn`.**
  - **Camera placement:** set the camera's local transform from `pitch_degrees` and the zoom distance, offset back and up along its view direction, so the screen centre lands on the rig origin.
  - **Input handling:** `_unhandled_input` turns wheel up/down into `zoom(-1)`/`zoom(1)`. `_process` builds the direction from the four actions plus edge scroll and calls `pan(dir, delta)`.
  - **Edge scroll:** active only while `get_window().has_focus()` is true and the mouse is inside the visible rect. Mouse-exit (`NOTIFICATION_WM_MOUSE_EXIT`) also disables it.
  - **Input actions:** add the four actions to `project.godot`.
- [ ] **Step 4: Run TEST_CMD.** Expect everything to pass.
- [ ] **Step 5: Commit.** `git commit -m "feat: fixed-angle RTS camera rig with clamped pan and zoom"`

### Task 3: Skirmish map with baked navigation

**Files:**
- Create: `scripts/core/side.gd`, `scripts/map/skirmish_map.gd`, `tools/generate_skirmish_map.gd`, `scenes/map/skirmish_map.tscn` (generated output, committed)
  - Note: the `Side` class (`scripts/core/side.gd`, `class_name Side`) was renamed to `PlayerSide` (`player_side.gd`, ruling R6) because `Side` shadows a Godot global enum.
- Test: `test/integration/test_skirmish_map.gd`
- Modify: `CLAUDE.md` (add a one-line "Regenerating the map" command)

**Interfaces:**
- Consumes: TEST_CMD (Task 1).
- Produces: `class_name PlayerSide`, containing `enum Id { BLUE, RED }`.
- Produces: `class_name SkirmishMap extends Node3D`:
  - `func get_bounds() -> Rect2` returns `Rect2(-128, -128, 256, 256)`
  - `func get_base_position(side: PlayerSide.Id) -> Vector3` reads `Marker3D` nodes
  - `func get_crossing_positions() -> Array[Vector3]` reads the 3 crossing `Marker3D` nodes
  - `func get_navigation_map() -> RID` returns the region's navigation map
  - group `map_obstacle`: every obstacle's `NavigationObstacle3D` is in this group
- Produces: the regenerate command, `godot --headless -s tools/generate_skirmish_map.gd`.

**Layout (generator input, Blue half only; each entry is mirrored `(x, z) → (z, x)` to make the Red half):**
- Rock cluster centres (square obstacle footprint 14 × 14, height 6; visuals are 2–3 grey box/cylinder primitives inside the footprint): `(-100, 30)`, `(-30, 100)`, `(-50, 20)`, `(-20, 50)`, `(-80, -40)`, `(40, 80)`. This gives 12 clusters in total.
- River: 4 segments along `x == z`, 16 wide, filling the diagonal between the corners and the 3 crossing gaps (each gap 12 long, centred on a crossing). Visual: blue flat boxes. Crossings: sand-coloured flat boxes across the river at each gap.

- [ ] **Step 1: Write the failing tests `test/integration/test_skirmish_map.gd`.** In `before_each`, instance `skirmish_map.tscn` with `add_child_autofree`, then `await wait_physics_frames(3)` so the navigation map syncs. Use `NavigationServer3D.map_get_path(map.get_navigation_map(), from, to, true)`. A path "reaches" its target when its last point is within 1.0 of it.
  - `test_reports_layout`:
    - bounds equal `Rect2(-128, -128, 256, 256)`
    - Blue base `(-96, 0, 96)`; Red base equals Blue's position mirrored `(z, x)`
    - exactly 3 crossing positions, each satisfying `x == z`
  - `test_bases_connected`: the path Blue base → Red base reaches its target.
  - `test_obstacles_not_walkable`:
    - the `map_obstacle` group has at least 16 members (12 rocks + 4 river segments)
    - for each member, `p = global_position` with `y = 0`, and `map_get_closest_point(map, p).distance_to(p) > 1.0`
  - `test_paths_cross_river_only_at_crossings`:
    - For each crossing `c`, take paths Blue base → `c` → Red base.
    - Where a segment's `x - z` changes sign, compute the crossing point.
    - Assert every such point lies within 6.0 (half the crossing gap) of some crossing position.
  - `test_mirror_symmetric`: `|path_length(blue→origin) − path_length(red→origin)| < 1.0`.
  - `test_base_areas_clear`: points at distance 20 from each base, in 8 directions, are on the nav mesh (closest-point distance < 0.5).
- [ ] **Step 2: Run TEST_CMD.** Expect FAIL, because the scene doesn't exist yet.
- [ ] **Step 3: Implement `PlayerSide`, `SkirmishMap` and the generator `tools/generate_skirmish_map.gd`** (`extends SceneTree`, quits when done).
  - **Scene structure:** the generator builds a `SkirmishMap` root holding:
    - a `NavigationRegion3D` with ground (a 256 × 256 `PlaneMesh`)
    - obstacles, each a `NavigationObstacle3D` with `affect_navigation_mesh = true` and `carve_navigation_mesh = true`
    - Superseded during execution by ruling R4: carve_navigation_mesh = false so agent_radius erosion applies; see the code and CLAUDE.md.
    - visuals, base and crossing markers, a `DirectionalLight3D` and a `WorldEnvironment`
  - **`NavigationMesh` settings:**
    - `geometry_parsed_geometry_type = MESH_INSTANCES`
    - `geometry_source_geometry_mode = SOURCE_GEOMETRY_GROUPS_EXPLICIT` with group `nav_source`. Put only the ground mesh and the obstacle nodes in `nav_source`, so rock and river visuals aren't parsed as walkable tops.
    - `agent_radius = 1.5`, `agent_height = 2.0` (sized for the Battle Tank)
  - **Obstacle vertices:** `NavigationObstacle3D` ignores node rotation. Compute each river segment's rotated rectangle directly as local `vertices`.
  - **Bake and save:** add the root to the tree, set each node's `owner` to the root, call `bake_navigation_mesh(false)` (synchronous), then save a `PackedScene` to `res://scenes/map/skirmish_map.tscn`.
- [ ] **Step 4: Generate the map, then run TEST_CMD.** Run the regenerate command, then TEST_CMD. Expect everything to pass.
- [ ] **Step 5: Add the regenerate command to `CLAUDE.md`.** State that the generator is the source of truth for the layout, so hand edits to the scene are overwritten.
- [ ] **Step 6: Check that regeneration is deterministic.** Regenerate again and run `git diff --stat scenes/map/skirmish_map.tscn`. Expect no layout changes; resource-ID churn alone is acceptable, so note it if seen. Then run TEST_CMD and expect a pass.
- [ ] **Step 7: Commit.** `git commit -m "feat: mirror-symmetric skirmish map with baked navigation"`

### Task 4: Game scene wiring and launch

**Files:**
- Create: `scripts/game.gd`, `scenes/game.tscn`
- Modify: `project.godot` (`run/main_scene="res://scenes/game.tscn"`)
- Test: `test/integration/test_game_scene.gd`

**Interfaces:**
- Consumes: `SkirmishMap.get_bounds()`, `SkirmishMap.get_base_position(PlayerSide.Id.BLUE)` (Task 3); `CameraRig.set_bounds()`, `CameraRig.jump_to()`, `CameraRig.get_focus_point()` (Task 2).
- Produces: `game.tscn` (root `Node3D` with script `game.gd`, children `SkirmishMap` and `CameraRig` instances). Later tickets add HUD, selection and units here.

- [ ] **Step 1: Write the failing test `test/integration/test_game_scene.gd`.**
  - `test_camera_starts_over_blue_base`: instance `game.tscn`, `add_child_autofree`, `await wait_frames(1)`. Find the camera rig among the children by type, not by name, and assert `get_focus_point() == Vector3(-96, 0, 96)`.
  - `test_main_scene_is_game`: `ProjectSettings.get_setting("application/run/main_scene") == "res://scenes/game.tscn"`.
- [ ] **Step 2: Run TEST_CMD.** Expect FAIL.
- [ ] **Step 3: Implement `game.gd` and `game.tscn`.** In `_ready`, call `camera.set_bounds(map.get_bounds())`, then `camera.jump_to(map.get_base_position(PlayerSide.Id.BLUE))`. Set the main scene in `project.godot`.
- [ ] **Step 4: Run TEST_CMD.** Expect everything to pass.
- [ ] **Step 5: Smoke-launch the game.** Run `godot --headless --quit-after 120 2>&1 | tee /tmp/launch.log`. Expect exit 0 and no `ERROR`/`SCRIPT ERROR` lines in the log.
- [ ] **Step 6: Commit.** `git commit -m "feat: game scene loads skirmish map with camera over Blue base"`

## Known conflicts carried forward (not fixed here)

- Ticket 02 binds **S** to "stop", but this plan binds S to camera pan down; the parent spec asks for both. This ticket ships WASD panning as its spec requires. Ticket 02 must resolve the clash (for example, by making stop win while units are selected). Recorded so ticket 02 doesn't find it by surprise.
- No export presets exist yet, so "tests excluded from exports" can't be configured. Whoever adds the first export preset must add `test/*` and `addons/gut/*` to its exclude filter.
