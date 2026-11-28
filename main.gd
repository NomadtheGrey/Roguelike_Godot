extends Node3D
## Roguelike Godot — wiring only.
##
## This scene composes the three translated pieces side by side so
## each can be seen on its own terms, the way the original's
## TestScene1 / TestScene2 held them: the Perlin texture display,
## the cave field, and the rooms-and-halls generator. All logic
## lives in the modules; this file only places nodes and aims the
## camera. Separation of concerns is house law, not a preference.

@onready var _camera: Camera3D = $Camera3D
@onready var _cave: Node3D = $CaveGenerator
@onready var _cubes_button: Button = $HUD/ModeBar/CubesButton
@onready var _tiles_button: Button = $HUD/ModeBar/TilesButton
@onready var _overview_button: Button = $HUD/ModeBar/OverviewButton
@onready var _first_person_button: Button = $HUD/ModeBar/FirstPersonButton


func _ready() -> void:
	# Aim once at the composed demos; the generators own everything else.
	_camera.look_at(Vector3(6.0, 0.0, 4.0), Vector3.UP)
	# The selector only forwards the choice; the cave generator owns
	# what each mode draws. The active mode's button disables itself.
	_cubes_button.pressed.connect(_on_cubes_pressed)
	_tiles_button.pressed.connect(_on_tiles_pressed)
	_overview_button.pressed.connect(_on_overview_pressed)
	_first_person_button.pressed.connect(_on_first_person_pressed)
	# The aimed opening view becomes the rig's home pose.
	_camera.mark_home()


func _on_cubes_pressed() -> void:
	_cave.set_render_mode(_cave.RenderMode.CUBES)
	_cubes_button.disabled = true
	_tiles_button.disabled = false


func _on_tiles_pressed() -> void:
	_cave.set_render_mode(_cave.RenderMode.TILES)
	_tiles_button.disabled = true
	_cubes_button.disabled = false


func _on_overview_pressed() -> void:
	_camera.set_overview()
	_overview_button.disabled = true
	_first_person_button.disabled = false


func _on_first_person_pressed() -> void:
	_camera.set_first_person(_cave.entry_point())
	_first_person_button.disabled = true
	_overview_button.disabled = false
