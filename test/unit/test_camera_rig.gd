extends GutTest

const RIG_SCENE := preload("res://scenes/camera/camera_rig.tscn")

var rig: CameraRig


func before_each() -> void:
	rig = RIG_SCENE.instantiate()
	add_child_autofree(rig)
	rig.set_bounds(Rect2(-128, -128, 256, 256))


func _first_camera(node: Node) -> Camera3D:
	for child in node.get_children():
		if child is Camera3D:
			return child
		var found := _first_camera(child)
		if found:
			return found
	return null


func _distance_moved(dir: Vector2) -> float:
	rig.jump_to(Vector3.ZERO)
	rig.pan(dir, 0.1)
	return rig.get_focus_point().length()


func test_starts_at_start_zoom() -> void:
	assert_eq(rig.get_zoom_distance(), 50.0)


func test_huge_pan_stays_in_bounds() -> void:
	for x in [-1, 0, 1]:
		for z in [-1, 0, 1]:
			if x == 0 and z == 0:
				continue
			rig.jump_to(Vector3.ZERO)
			rig.pan(Vector2(x, z), 1000.0)
			var f := rig.get_focus_point()
			assert_between(f.x, -128.0, 128.0)
			assert_between(f.z, -128.0, 128.0)
	rig.jump_to(Vector3.ZERO)
	rig.pan(Vector2(1, 0), 1000.0)
	assert_eq(rig.get_focus_point().x, 128.0)


func test_diagonal_same_speed_as_straight() -> void:
	var d1 := _distance_moved(Vector2(1, 0))
	var d2 := _distance_moved(Vector2(1, 1))
	assert_almost_eq(d1, d2, 0.001)
	assert_almost_eq(d1, 0.1 * 50.0, 0.001)


func test_pan_speed_grows_with_zoom() -> void:
	rig.zoom(100)
	var far := _distance_moved(Vector2(1, 0))
	rig.zoom(-100)
	var near := _distance_moved(Vector2(1, 0))
	assert_gt(far, near)


func test_zoom_clamps() -> void:
	rig.zoom(100)
	assert_eq(rig.get_zoom_distance(), 90.0)
	rig.zoom(-100)
	assert_eq(rig.get_zoom_distance(), 20.0)


func test_jump_to_clamps() -> void:
	rig.jump_to(Vector3(500, 7, -500))
	assert_eq(rig.get_focus_point(), Vector3(128, 0, -128))


func test_never_rotates() -> void:
	var cam := _first_camera(rig)
	assert_not_null(cam)
	var initial := cam.global_basis
	rig.pan(Vector2(1, 1), 0.5)
	rig.zoom(3)
	rig.jump_to(Vector3(40, 0, -30))
	rig.zoom(-2)
	rig.pan(Vector2(-1, 0), 0.3)
	assert_true(cam.global_basis.is_equal_approx(initial))
