extends GutTest
## Seam 1: the skirmish map scene, checked through its public interface and
## navigation-server queries. Obstacle probe points come from the
## `map_obstacle` group, so no coordinates of rocks or river are hard-coded.

const MAP_SCENE_PATH := "res://scenes/map/skirmish_map.tscn"
const REACH_TOLERANCE := 1.0
## Half of the 12-unit gap each crossing leaves in the river.
const CROSSING_HALF_GAP := 6.0
## Upper bound on physics frames to wait for the navigation map to sync.
const MAX_SYNC_FRAMES := 30

var map: SkirmishMap
var nav_map: RID


func before_each() -> void:
	map = load(MAP_SCENE_PATH).instantiate()
	add_child_autofree(map)
	nav_map = map.get_navigation_map()
	await _wait_for_nav_sync()


## Fixed physics-frame waits are not enough: on Godot 4.8 the region builds
## its polygons asynchronously, so the first map iteration after instancing
## (about 3 physics frames) still has no polygons, and the usable one arrives
## about 2 frames later. Wait until the closest point on the map belongs to a
## region currently registered on it. That rules out both the empty iteration
## and stale polygons from the previous test's freed map. The wait is capped,
## so a broken scene fails the asserts instead of hanging.
func _wait_for_nav_sync() -> void:
	for i in MAX_SYNC_FRAMES:
		await wait_physics_frames(1)
		if NavigationServer3D.map_get_iteration_id(nav_map) == 0:
			continue  # querying before the first sync only logs an error
		var owner_rid := NavigationServer3D.map_get_closest_point_owner(nav_map, Vector3.ZERO)
		if owner_rid.is_valid() and owner_rid in NavigationServer3D.map_get_regions(nav_map):
			return
	fail_test("navigation map did not sync within %d physics frames" % MAX_SYNC_FRAMES)


func _path(from: Vector3, to: Vector3) -> PackedVector3Array:
	return NavigationServer3D.map_get_path(nav_map, from, to, true)


func _reaches(path: PackedVector3Array, target: Vector3) -> bool:
	return not path.is_empty() and path[path.size() - 1].distance_to(target) <= REACH_TOLERANCE


func _path_length(path: PackedVector3Array) -> float:
	var length := 0.0
	for i in range(1, path.size()):
		length += path[i - 1].distance_to(path[i])
	return length


## Horizontal distance from p to the nearest nav-mesh point. The baked mesh
## floats slightly above the y = 0 ground (Recast puts it on top of the voxel
## span), so walkability on this flat map is judged on the XZ plane.
func _off_mesh_distance(p: Vector3) -> float:
	var closest := NavigationServer3D.map_get_closest_point(nav_map, p)
	return Vector2(p.x, p.z).distance_to(Vector2(closest.x, closest.z))


func _mirror(p: Vector3) -> Vector3:
	return Vector3(p.z, p.y, p.x)


## Points where the path crosses the river axis x == z. Segment interiors use a
## strict sign change; path points lying exactly on the axis count as well.
func _river_axis_crossings(path: PackedVector3Array) -> Array[Vector3]:
	var points: Array[Vector3] = []
	for i in path.size():
		var p := path[i]
		if is_zero_approx(p.x - p.z):
			points.append(p)
		if i == 0:
			continue
		var a := path[i - 1]
		var da := a.x - a.z
		var db := p.x - p.z
		if da * db < 0.0:
			points.append(a.lerp(p, da / (da - db)))
	return points


func _distance_to_nearest_crossing(p: Vector3) -> float:
	var best := INF
	for c in map.get_crossing_positions():
		best = minf(best, Vector2(p.x, p.z).distance_to(Vector2(c.x, c.z)))
	return best


func test_reports_layout() -> void:
	assert_eq(map.get_bounds(), Rect2(-128, -128, 256, 256))
	var blue := map.get_base_position(PlayerSide.Id.BLUE)
	var red := map.get_base_position(PlayerSide.Id.RED)
	assert_eq(blue, Vector3(-96, 0, 96))
	assert_eq(red, _mirror(blue))
	var crossings := map.get_crossing_positions()
	assert_eq(crossings.size(), 3)
	for c in crossings:
		assert_almost_eq(c.x, c.z, 0.001, "crossing %s lies on the river axis" % c)


func test_bases_connected() -> void:
	var blue := map.get_base_position(PlayerSide.Id.BLUE)
	var red := map.get_base_position(PlayerSide.Id.RED)
	assert_true(_reaches(_path(blue, red), red), "path from Blue base reaches Red base")


func test_obstacles_not_walkable() -> void:
	var obstacles := get_tree().get_nodes_in_group("map_obstacle")
	assert_gte(obstacles.size(), 16, "12 rock clusters + 4 river segments")
	for obstacle in obstacles:
		var p: Vector3 = (obstacle as Node3D).global_position
		p.y = 0.0
		assert_gt(_off_mesh_distance(p), 1.0, "obstacle at %s is not walkable" % p)


func test_paths_cross_river_only_at_crossings() -> void:
	var blue := map.get_base_position(PlayerSide.Id.BLUE)
	var red := map.get_base_position(PlayerSide.Id.RED)
	var direct := _path(blue, red)
	assert_true(_reaches(direct, red), "Blue base reaches Red base")
	for p in _river_axis_crossings(direct):
		assert_lte(_distance_to_nearest_crossing(p), CROSSING_HALF_GAP,
				"direct route crossed the river at %s, inside a crossing gap" % p)
	for c in map.get_crossing_positions():
		var to_crossing := _path(blue, c)
		var to_red := _path(c, red)
		assert_true(_reaches(to_crossing, c), "Blue base reaches crossing %s" % c)
		assert_true(_reaches(to_red, red), "crossing %s reaches Red base" % c)
		var points := _river_axis_crossings(to_crossing)
		points.append_array(_river_axis_crossings(to_red))
		assert_gt(points.size(), 0, "route via %s crosses the river axis" % c)
		for p in points:
			assert_lte(_distance_to_nearest_crossing(p), CROSSING_HALF_GAP,
					"river crossed at %s, inside a crossing gap" % p)


## Straight-line base routes pass through crossings even on an open map, so
## also route between mirrored points facing each other across the river
## midway between two crossings; the path must detour through a crossing.
func test_river_blocks_between_crossings() -> void:
	var crossings := map.get_crossing_positions()
	crossings.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.x < b.x)
	for i in range(1, crossings.size()):
		var midway := (crossings[i - 1] + crossings[i]) / 2.0
		var from := midway + Vector3(-12, 0, 12)  # Blue side of the river
		var to := _mirror(from)
		var path := _path(from, to)
		assert_true(_reaches(path, to), "%s reaches %s" % [from, to])
		var points := _river_axis_crossings(path)
		assert_gt(points.size(), 0, "route %s -> %s crosses the river axis" % [from, to])
		for p in points:
			assert_lte(_distance_to_nearest_crossing(p), CROSSING_HALF_GAP,
					"river crossed at %s, inside a crossing gap" % p)


func test_mirror_symmetric() -> void:
	var blue := map.get_base_position(PlayerSide.Id.BLUE)
	var red := map.get_base_position(PlayerSide.Id.RED)
	var blue_path := _path(blue, Vector3.ZERO)
	var red_path := _path(red, Vector3.ZERO)
	assert_true(_reaches(blue_path, Vector3.ZERO), "Blue base reaches the map centre")
	assert_true(_reaches(red_path, Vector3.ZERO), "Red base reaches the map centre")
	var blue_len := _path_length(blue_path)
	var red_len := _path_length(red_path)
	assert_lt(absf(blue_len - red_len), 1.0, "path lengths %f vs %f" % [blue_len, red_len])


func test_base_areas_clear() -> void:
	for side in [PlayerSide.Id.BLUE, PlayerSide.Id.RED]:
		var base := map.get_base_position(side)
		for i in 8:
			var angle := i * TAU / 8.0
			var p := base + Vector3(cos(angle), 0.0, sin(angle)) * 20.0
			assert_lt(_off_mesh_distance(p), 0.5, "point %s near base is walkable" % p)
