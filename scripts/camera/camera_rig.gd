class_name CameraRig
extends Node3D
## Fixed-angle RTS camera. The rig's origin is the focus point on the ground
## (y = 0); a child Camera3D sits back along its view axis at the zoom distance.
## North is -Z, east is +X.

@export var pitch_degrees := 57.0
@export var min_zoom := 20.0
@export var max_zoom := 90.0
@export var zoom_step := 5.0
@export var start_zoom := 50.0
@export var pan_speed_per_zoom := 1.0
@export var edge_margin_px := 8

var _bounds := Rect2(-1e9, -1e9, 2e9, 2e9)
var _zoom_distance := 50.0
var _mouse_inside := true

@onready var _camera: Camera3D = $Camera3D


func _ready() -> void:
	_zoom_distance = clampf(start_zoom, min_zoom, max_zoom)
	_update_camera()


func set_bounds(bounds: Rect2) -> void:
	_bounds = bounds
	position = _clamp_focus(position)


func pan(direction: Vector2, delta: float) -> void:
	if direction.length() > 1.0:
		direction = direction.normalized()
	var step := direction * pan_speed_per_zoom * _zoom_distance * delta
	position = _clamp_focus(Vector3(position.x + step.x, 0.0, position.z + step.y))


func zoom(steps: float) -> void:
	_zoom_distance = clampf(_zoom_distance + steps * zoom_step, min_zoom, max_zoom)
	_update_camera()


func jump_to(world_position: Vector3) -> void:
	position = _clamp_focus(world_position)


func get_focus_point() -> Vector3:
	return Vector3(position.x, 0.0, position.z)


func get_zoom_distance() -> float:
	return _zoom_distance


func _clamp_focus(p: Vector3) -> Vector3:
	var lo := _bounds.position
	var hi := _bounds.end
	return Vector3(clampf(p.x, lo.x, hi.x), 0.0, clampf(p.z, lo.y, hi.y))


func _update_camera() -> void:
	var pitch := deg_to_rad(pitch_degrees)
	_camera.transform = Transform3D(
		Basis(Vector3.RIGHT, -pitch),
		Vector3(0.0, sin(pitch), cos(pitch)) * _zoom_distance
	)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom(-1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom(1)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_MOUSE_EXIT:
		_mouse_inside = false
	elif what == NOTIFICATION_WM_MOUSE_ENTER:
		_mouse_inside = true


func _process(delta: float) -> void:
	var dir := Input.get_vector(
		"camera_pan_left", "camera_pan_right", "camera_pan_up", "camera_pan_down"
	)
	dir += _edge_scroll_direction()
	if dir != Vector2.ZERO:
		pan(dir, delta)


func _edge_scroll_direction() -> Vector2:
	var window := get_window()
	if window == null or not window.has_focus() or not _mouse_inside:
		return Vector2.ZERO
	var viewport := get_viewport()
	var rect := viewport.get_visible_rect()
	var mouse := viewport.get_mouse_position()
	if not rect.has_point(mouse):
		return Vector2.ZERO
	var dir := Vector2.ZERO
	if mouse.x < rect.position.x + edge_margin_px:
		dir.x -= 1.0
	elif mouse.x > rect.end.x - edge_margin_px:
		dir.x += 1.0
	if mouse.y < rect.position.y + edge_margin_px:
		dir.y -= 1.0
	elif mouse.y > rect.end.y - edge_margin_px:
		dir.y += 1.0
	return dir
