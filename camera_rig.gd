extends Camera3D
## The camera's two ways of looking at the dungeon, behind the
## VIEW selector (Adam's ask, 2026-11-28). The rig owns movement;
## main.gd only forwards button presses.
##
## OVERVIEW is the composed view the scene opens with, made movable
## for sanity checks: WASD slides along the view, Q/E sink and rise,
## and holding the right mouse button drags the look around.
## FIRST PERSON drops the camera to eye height inside the field:
## the mouse is captured for looking and WASD walks, projected flat
## so looking down never sinks the camera. There is no collision in
## this pass on purpose — it is for eyeballing the maze, and walls
## are walked through. Esc hands the mouse back; clicking the view
## captures it again.
##
## Speeds and the eye height are first cuts, Adam's to tune.

enum ViewMode { OVERVIEW, FIRST_PERSON }

const EYE_HEIGHT := 1.7
const OVERVIEW_SPEED := 14.0
const WALK_SPEED := 4.5
const BOOST := 3.0
const LOOK_SENSITIVITY := 0.0025
const PITCH_LIMIT := 1.45

var view_mode: ViewMode = ViewMode.OVERVIEW

var _home: Transform3D
var _has_home: bool = false
var _yaw: float = 0.0
var _pitch: float = 0.0
var _dragging: bool = false
# The rig tracks capture itself rather than reading Input back:
# headless runs never actually capture, and the look gate must mean
# the same thing everywhere.
var _captured: bool = false


const HOME_DIRECTION := Vector3(0.0, 16.0, 26.0)
const HOME_DISTANCE_PER_EXTENT := 1.25


func set_home(center: Vector3, extent: float) -> void:
	# The overview pose is computed from the field being shown
	# (Adam's reframe ask, 2026-11-28): the original composed
	# view's angle, pulled back far enough to fit the field's
	# larger side. Called whenever the field changes; if the
	# camera is in OVERVIEW it moves at once, otherwise the new
	# home waits for the next switch back.
	var direction: Vector3 = HOME_DIRECTION.normalized()
	var pos: Vector3 = center + direction * (extent * HOME_DISTANCE_PER_EXTENT)
	var basis: Basis = Basis.looking_at((center - pos).normalized(), Vector3.UP)
	_home = Transform3D(basis, pos)
	_has_home = true
	if view_mode == ViewMode.OVERVIEW:
		global_transform = _home
		_sync_angles()


func set_overview() -> void:
	view_mode = ViewMode.OVERVIEW
	_captured = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_dragging = false
	if _has_home:
		global_transform = _home
	_sync_angles()


func set_first_person(ground_position: Vector3) -> void:
	view_mode = ViewMode.FIRST_PERSON
	global_position = ground_position + Vector3(0.0, EYE_HEIGHT, 0.0)
	# Start level, facing north across the field.
	_yaw = 0.0
	_pitch = 0.0
	_apply_angles()
	_captured = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _sync_angles() -> void:
	var e: Vector3 = global_transform.basis.get_euler()
	_yaw = e.y
	_pitch = e.x


func _apply_angles() -> void:
	global_transform.basis = Basis.from_euler(Vector3(_pitch, _yaw, 0.0))


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		_handle_mouse_button(event)
	if event is InputEventMouseMotion:
		_handle_mouse_motion(event)
	if event.is_action_pressed("ui_cancel"):
		# Esc hands the mouse back without leaving first person;
		# clicking the view captures it again.
		_captured = false
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _handle_mouse_button(event: InputEventMouseButton) -> void:
	if event.button_index == MOUSE_BUTTON_RIGHT:
		_dragging = event.pressed
	if event.button_index == MOUSE_BUTTON_LEFT and event.pressed and view_mode == ViewMode.FIRST_PERSON:
		_captured = true
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _handle_mouse_motion(event: InputEventMouseMotion) -> void:
	if view_mode == ViewMode.FIRST_PERSON and _captured:
		_look(event.relative)
		return
	if view_mode == ViewMode.OVERVIEW and _dragging:
		_look(event.relative)


func _look(relative: Vector2) -> void:
	_yaw -= relative.x * LOOK_SENSITIVITY
	_pitch = clampf(_pitch - relative.y * LOOK_SENSITIVITY, -PITCH_LIMIT, PITCH_LIMIT)
	_apply_angles()


func _process(delta: float) -> void:
	var speed: float = WALK_SPEED
	if view_mode == ViewMode.OVERVIEW:
		speed = OVERVIEW_SPEED
	if Input.is_physical_key_pressed(KEY_SHIFT):
		speed *= BOOST
	var wish: Vector3 = _wish_direction()
	if wish == Vector3.ZERO:
		return
	global_position += wish * speed * delta


func _wish_direction() -> Vector3:
	# Keys are read physically so no input-map actions have to be
	# declared for a viewer. Forward follows the look in OVERVIEW
	# (a fly camera) and stays flat in FIRST_PERSON (a walk).
	var basis_now: Basis = global_transform.basis
	var forward: Vector3 = -basis_now.z
	if view_mode == ViewMode.FIRST_PERSON:
		forward = Vector3(forward.x, 0.0, forward.z).normalized()
	var right: Vector3 = basis_now.x
	if view_mode == ViewMode.FIRST_PERSON:
		right = Vector3(right.x, 0.0, right.z).normalized()
	var wish: Vector3 = Vector3.ZERO
	if Input.is_physical_key_pressed(KEY_W):
		wish += forward
	if Input.is_physical_key_pressed(KEY_S):
		wish -= forward
	if Input.is_physical_key_pressed(KEY_D):
		wish += right
	if Input.is_physical_key_pressed(KEY_A):
		wish -= right
	if view_mode == ViewMode.OVERVIEW and Input.is_physical_key_pressed(KEY_E):
		wish += Vector3.UP
	if view_mode == ViewMode.OVERVIEW and Input.is_physical_key_pressed(KEY_Q):
		wish -= Vector3.UP
	return wish.normalized()
