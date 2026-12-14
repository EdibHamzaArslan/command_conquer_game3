extends SceneTree
## Builds scenes/map/skirmish_map.tscn: ground, rock and river obstacles,
## crossing visuals, base and crossing markers, lighting, and a baked
## navigation mesh. This script is the source of truth for the map layout;
## hand edits to the .tscn are overwritten on regeneration.
##
##   godot --headless --import && godot --headless -s tools/generate_skirmish_map.gd
##
## Run the import first on a fresh checkout: `-s` scripts don't build the
## global class cache in .godot/, so class_name types such as PlayerSide are
## unresolved and the map script fails to parse. The generator refuses to
## write the scene then.
##
## Deterministic: no randomness, and every sub-resource gets a fixed scene
## unique ID so regenerating produces the same file.
##
## Coordinates: ground plane XZ at y = 0, north is -Z, east is +X. The map is
## mirror-symmetric across x == z: (x, z) -> (z, x). Blue is south-west, Red
## north-east, and the river runs along the mirror axis.

const OUTPUT_PATH := "res://scenes/map/skirmish_map.tscn"
const MAP_SCRIPT_PATH := "res://scripts/map/skirmish_map.gd"

const MAP_SIZE := 256.0
const BLUE_BASE := Vector2(-96, 96)
## Crossing centres on the river axis, as (x, z).
const CROSSINGS: Array[Vector2] = [Vector2(-64, -64), Vector2(0, 0), Vector2(64, 64)]
const CROSSING_GAP := 12.0
const RIVER_WIDTH := 16.0
const RIVER_OBSTACLE_HEIGHT := 2.0
## The end river segments run this far past the map corners, so no path can
## slip around the river's ends.
const RIVER_OVERHANG := 16.0

## Blue-half rock cluster centres, as (x, z). Each is mirrored for Red.
const BLUE_ROCKS: Array[Vector2] = [
	Vector2(-100, 30), Vector2(-30, 100), Vector2(-50, 20),
	Vector2(-20, 50), Vector2(-80, -40), Vector2(40, 80),
]
const ROCK_FOOTPRINT := 14.0
const ROCK_HEIGHT := 6.0

const NAV_SOURCE_GROUP := &"nav_source"
const OBSTACLE_GROUP := &"map_obstacle"

const GROUND_COLOR := Color(0.36, 0.47, 0.30)
const ROCK_COLOR := Color(0.50, 0.50, 0.50)
const RIVER_COLOR := Color(0.22, 0.42, 0.72)
const CROSSING_COLOR := Color(0.76, 0.66, 0.45)

## Unit vector along the river (x == z, pointing south-east) and across it.
var _along := Vector2(1, 1).normalized()
var _across := Vector2(1, -1).normalized()

var _rock_material: StandardMaterial3D
var _rock_meshes: Array[Mesh] = []
var _river_material: StandardMaterial3D


func _initialize() -> void:
	# The root window only enters the tree once the main loop runs; baking
	# needs the map inside the tree.
	await process_frame
	var map_script: GDScript = load(MAP_SCRIPT_PATH)
	if map_script == null or not map_script.can_instantiate():
		push_error("generate_skirmish_map: %s failed to load; run `godot --headless --import` first" % MAP_SCRIPT_PATH)
		quit(1)
		return
	var map := _build_map(map_script)
	root.add_child(map)
	_set_owner_recursive(map, map)

	var region: NavigationRegion3D = map.get_node("NavigationRegion3D")
	region.bake_navigation_mesh(false)
	var polygons := region.navigation_mesh.get_polygon_count()
	if polygons == 0:
		push_error("generate_skirmish_map: navigation bake produced no polygons")
		quit(1)
		return
	print("generate_skirmish_map: baked %d nav polygons" % polygons)

	var packed := PackedScene.new()
	var err := packed.pack(map)
	if err == OK:
		err = ResourceSaver.save(packed, OUTPUT_PATH)
	if err != OK:
		push_error("generate_skirmish_map: failed to save %s (%s)" % [OUTPUT_PATH, error_string(err)])
		quit(1)
		return
	err = _stabilize_node_unique_ids(OUTPUT_PATH)
	if err != OK:
		push_error("generate_skirmish_map: failed to stabilize node ids (%s)" % error_string(err))
		quit(1)
		return
	print("generate_skirmish_map: wrote %s" % OUTPUT_PATH)
	quit(0)


## Godot 4.8 saves a random `unique_id` per node, and no script API sets it,
## so each regeneration would rewrite every [node] line. Replace each id with
## a SHA-256-derived hash of the node's path, so an unchanged layout
## regenerates to a byte-identical file.
func _stabilize_node_unique_ids(path: String) -> Error:
	var text := FileAccess.get_file_as_string(path)
	if text.is_empty():
		return FileAccess.get_open_error()
	var header := RegEx.create_from_string("^\\[node name=\"([^\"]+)\"(?:.*? parent=\"([^\"]*)\")?.*? unique_id=(\\d+)")
	var seen := {}
	var lines := text.split("\n")
	for i in lines.size():
		var m := header.search(lines[i])
		if m == null:
			continue
		var node_path := m.get_string(1)
		if m.get_start(2) != -1:
			node_path = m.get_string(2) + "/" + node_path
		var id := node_path.sha256_buffer().decode_u32(0) & 0x7FFFFFFF
		if id == 0 or seen.has(id):
			push_error("generate_skirmish_map: unique_id collision for %s" % node_path)
			return ERR_ALREADY_EXISTS
		seen[id] = true
		lines[i] = lines[i].replace("unique_id=" + m.get_string(3), "unique_id=%d" % id)
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string("\n".join(lines))
	return OK


func _build_map(map_script: GDScript) -> Node3D:
	var map := Node3D.new()
	map.name = "SkirmishMap"
	map.set_script(map_script)

	var region := NavigationRegion3D.new()
	region.name = "NavigationRegion3D"
	region.navigation_mesh = _make_navigation_mesh()
	map.add_child(region)
	region.add_child(_make_ground())

	var obstacles := _add_node(region, Node3D.new(), "Obstacles")
	_add_rocks(obstacles)
	_add_river(obstacles)

	_add_crossing_visuals(_add_node(map, Node3D.new(), "Crossings"))
	_add_markers(_add_node(map, Node3D.new(), "Markers"))
	_add_lighting(map)
	return map


func _make_navigation_mesh() -> NavigationMesh:
	var nav_mesh := NavigationMesh.new()
	_name_resource(nav_mesh, "navmesh")
	nav_mesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_MESH_INSTANCES
	nav_mesh.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_GROUPS_EXPLICIT
	nav_mesh.geometry_source_group_name = NAV_SOURCE_GROUP
	# Sized for the Battle Tank, the largest planned unit.
	nav_mesh.agent_radius = 1.5
	nav_mesh.agent_height = 2.0
	return nav_mesh


func _make_ground() -> MeshInstance3D:
	var plane := PlaneMesh.new()
	_name_resource(plane, "mesh_ground")
	plane.size = Vector2(MAP_SIZE, MAP_SIZE)
	plane.material = _make_material("mat_ground", GROUND_COLOR)
	var ground := MeshInstance3D.new()
	ground.name = "Ground"
	ground.mesh = plane
	ground.add_to_group(NAV_SOURCE_GROUP, true)
	return ground


# --- Rocks -----------------------------------------------------------------

func _add_rocks(parent: Node3D) -> void:
	_rock_material = _make_material("mat_rock", ROCK_COLOR)
	_rock_meshes = _make_rock_meshes()
	var half := ROCK_FOOTPRINT / 2.0
	var footprint := PackedVector3Array([
		Vector3(-half, 0, -half), Vector3(half, 0, -half),
		Vector3(half, 0, half), Vector3(-half, 0, half),
	])
	for i in BLUE_ROCKS.size():
		var blue := BLUE_ROCKS[i]
		_add_rock(parent, "RockBlue%d" % (i + 1), blue, i, false, footprint)
		_add_rock(parent, "RockRed%d" % (i + 1), _mirror(blue), i, true, footprint)


func _make_rock_meshes() -> Array[Mesh]:
	var large := BoxMesh.new()
	_name_resource(large, "mesh_rock_large")
	large.size = Vector3(8, 5, 8)
	var pillar := CylinderMesh.new()
	_name_resource(pillar, "mesh_rock_pillar")
	pillar.top_radius = 2.5
	pillar.bottom_radius = 3.0
	pillar.height = ROCK_HEIGHT
	var small := BoxMesh.new()
	_name_resource(small, "mesh_rock_small")
	small.size = Vector3(4, 3, 4)
	for mesh: PrimitiveMesh in [large, pillar, small]:
		mesh.material = _rock_material
	return [large, pillar, small]


## One rock cluster: an obstacle node at the footprint centre with its
## primitives as children. The primitive layout is turned a quarter per
## cluster index for variety, and mirrored for Red so the halves match.
func _add_rock(parent: Node3D, node_name: String, centre: Vector2, index: int,
		mirrored: bool, footprint: PackedVector3Array) -> void:
	var obstacle := _make_obstacle(node_name, centre, footprint, ROCK_HEIGHT)
	parent.add_child(obstacle)
	# Offsets (x, z) stay inside the 14 x 14 footprint under any quarter turn.
	var offsets: Array[Vector2] = [Vector2(-2, -1), Vector2(3, 3), Vector2(2, -4)]
	for j in _rock_meshes.size():
		var offset := offsets[j].rotated(index * PI / 2.0).round()
		if mirrored:
			offset = _mirror(offset)
		var part := MeshInstance3D.new()
		part.name = "Part%d" % (j + 1)
		part.mesh = _rock_meshes[j]
		var mesh_height: float = _rock_meshes[j].get_aabb().size.y
		part.position = Vector3(offset.x, mesh_height / 2.0, offset.y)
		obstacle.add_child(part)


# --- River -----------------------------------------------------------------

## Four river segments along x == z, leaving a CROSSING_GAP-long gap centred
## on each crossing. Distances are measured along the axis from the origin.
func _add_river(parent: Node3D) -> void:
	_river_material = _make_material("mat_river", RIVER_COLOR)
	var corner := MAP_SIZE / 2.0 * sqrt(2.0)
	var half_gap := CROSSING_GAP / 2.0
	var stops: Array[float] = [-corner - RIVER_OVERHANG]
	for c in CROSSINGS:
		var s := c.dot(_along)
		stops.append(s - half_gap)
		stops.append(s + half_gap)
	stops.append(corner + RIVER_OVERHANG)
	for i in range(0, stops.size(), 2):
		_add_river_segment(parent, i / 2 + 1, stops[i], stops[i + 1], corner)


func _add_river_segment(parent: Node3D, number: int, from: float, to: float, corner: float) -> void:
	var length := to - from
	var centre := _along * (from + to) / 2.0
	# NavigationObstacle3D ignores node rotation, so the rotated rectangle is
	# written directly as vertices relative to the node's position.
	var half_along := _along * length / 2.0
	var half_across := _across * RIVER_WIDTH / 2.0
	var outline := PackedVector3Array()
	for corner_2d in [
		-half_along - half_across, half_along - half_across,
		half_along + half_across, -half_along + half_across,
	]:
		outline.append(Vector3(corner_2d.x, 0, corner_2d.y))
	var obstacle := _make_obstacle("River%d" % number, centre, outline, RIVER_OBSTACLE_HEIGHT)
	parent.add_child(obstacle)

	# The visual stops at the map corner; only the obstacle overhangs.
	var visual_from := maxf(from, -corner)
	var visual_to := minf(to, corner)
	var water := BoxMesh.new()
	_name_resource(water, "mesh_river_%d" % number)
	water.size = Vector3(visual_to - visual_from, 0.1, RIVER_WIDTH)
	water.material = _river_material
	var visual := MeshInstance3D.new()
	visual.name = "Water"
	visual.mesh = water
	var visual_centre := _along * (visual_from + visual_to) / 2.0 - centre
	visual.position = Vector3(visual_centre.x, 0.05, visual_centre.y)
	visual.rotation.y = -PI / 4.0  # local X along the river axis
	obstacle.add_child(visual)


func _add_crossing_visuals(parent: Node3D) -> void:
	var ford := BoxMesh.new()
	_name_resource(ford, "mesh_crossing")
	ford.size = Vector3(CROSSING_GAP, 0.12, RIVER_WIDTH + 4.0)
	ford.material = _make_material("mat_crossing", CROSSING_COLOR)
	for i in CROSSINGS.size():
		var c := CROSSINGS[i]
		var visual := MeshInstance3D.new()
		visual.name = "Crossing%d" % (i + 1)
		visual.mesh = ford
		visual.position = Vector3(c.x, 0.06, c.y)
		visual.rotation.y = -PI / 4.0  # local X along the river axis
		parent.add_child(visual)


# --- Markers and lighting --------------------------------------------------

func _add_markers(parent: Node3D) -> void:
	var blue := _add_node(parent, Marker3D.new(), "BlueBase") as Marker3D
	blue.position = Vector3(BLUE_BASE.x, 0, BLUE_BASE.y)
	var red_xz := _mirror(BLUE_BASE)
	var red := _add_node(parent, Marker3D.new(), "RedBase") as Marker3D
	red.position = Vector3(red_xz.x, 0, red_xz.y)
	var crossings := _add_node(parent, Node3D.new(), "Crossings")
	for i in CROSSINGS.size():
		var marker := _add_node(crossings, Marker3D.new(), "Crossing%d" % (i + 1)) as Marker3D
		marker.position = Vector3(CROSSINGS[i].x, 0, CROSSINGS[i].y)


func _add_lighting(map: Node3D) -> void:
	var sun := _add_node(map, DirectionalLight3D.new(), "Sun") as DirectionalLight3D
	sun.rotation_degrees = Vector3(-55, -35, 0)
	sun.shadow_enabled = true

	var env := Environment.new()
	_name_resource(env, "environment")
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.62, 0.72, 0.80)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.75, 0.78, 0.82)
	env.ambient_light_energy = 0.6
	var world_env := _add_node(map, WorldEnvironment.new(), "WorldEnvironment") as WorldEnvironment
	world_env.environment = env


# --- Helpers ---------------------------------------------------------------

## Obstacle node at the footprint centre (y = 0), vertices relative to it.
## It affects the bake but does not carve, so the bake's agent radius also
## erodes around it (tank-sized agents keep clear of rocks and river edges).
func _make_obstacle(node_name: String, centre: Vector2, outline: PackedVector3Array,
		height: float) -> NavigationObstacle3D:
	var obstacle := NavigationObstacle3D.new()
	obstacle.name = node_name
	obstacle.position = Vector3(centre.x, 0, centre.y)
	obstacle.vertices = outline
	obstacle.height = height
	obstacle.affect_navigation_mesh = true
	obstacle.carve_navigation_mesh = false
	obstacle.add_to_group(NAV_SOURCE_GROUP, true)
	obstacle.add_to_group(OBSTACLE_GROUP, true)
	return obstacle


func _make_material(id: String, color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	_name_resource(material, id)
	material.albedo_color = color
	material.roughness = 0.9
	return material


## Fixed sub-resource IDs keep the saved scene stable across regenerations.
func _name_resource(resource: Resource, id: String) -> void:
	resource.resource_scene_unique_id = id


func _add_node(parent: Node, node: Node, node_name: String) -> Node:
	node.name = node_name
	parent.add_child(node)
	return node


func _mirror(p: Vector2) -> Vector2:
	return Vector2(p.y, p.x)


func _set_owner_recursive(node: Node, owner_node: Node) -> void:
	for child in node.get_children():
		child.owner = owner_node
		_set_owner_recursive(child, owner_node)
