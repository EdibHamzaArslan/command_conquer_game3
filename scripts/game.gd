extends Node3D
## Root of the playable game scene. Wires the camera to the map; later
## tickets add HUD, selection and units here.

@onready var _map: SkirmishMap = $SkirmishMap
@onready var _camera: CameraRig = $CameraRig


func _ready() -> void:
	# No navigation queries here: the nav map needs physics frames to sync.
	_camera.set_bounds(_map.get_bounds())
	_camera.jump_to(_map.get_base_position(PlayerSide.Id.BLUE))
