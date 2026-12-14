extends GutTest

const GAME_SCENE := preload("res://scenes/game.tscn")


func _find_rig(game: Node) -> CameraRig:
	for child in game.get_children():
		if child is CameraRig:
			return child
	return null


func test_camera_starts_over_blue_base() -> void:
	var game := GAME_SCENE.instantiate()
	add_child_autofree(game)
	await wait_frames(1)
	var rig := _find_rig(game)
	assert_not_null(rig, "game scene has a CameraRig child")
	if rig:
		assert_eq(rig.get_focus_point(), Vector3(-96, 0, 96))


func test_main_scene_is_game() -> void:
	assert_eq(ProjectSettings.get_setting("application/run/main_scene"), "res://scenes/game.tscn")
