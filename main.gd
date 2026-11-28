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
@onready var _cubes_button: Button = %CubesButton
@onready var _tiles_button: Button = %TilesButton
@onready var _omni_tunnel_button: Button = %OmniTunnelButton
@onready var _perlin_button: Button = %PerlinButton
@onready var _book1_button: Button = %Book1Button
@onready var _overview_button: Button = %OverviewButton
@onready var _first_person_button: Button = %FirstPersonButton


func _ready() -> void:
	# The selector only forwards the choice; the cave generator owns
	# what each mode draws. The active mode's button disables itself.
	_cubes_button.pressed.connect(_on_cubes_pressed)
	_tiles_button.pressed.connect(_on_tiles_pressed)
	_omni_tunnel_button.pressed.connect(_on_omni_tunnel_pressed)
	_perlin_button.pressed.connect(_on_perlin_pressed)
	_book1_button.pressed.connect(_on_book1_pressed)
	_overview_button.pressed.connect(_on_overview_pressed)
	_first_person_button.pressed.connect(_on_first_person_pressed)
	_reframe()


func _reframe() -> void:
	# The overview home follows the field actually being shown:
	# its centre, fitted to its extent.
	_camera.set_home(_cave.field_center(), _cave.field_extent())


func _field_buttons() -> Array[Button]:
	return [_cubes_button, _tiles_button, _omni_tunnel_button]


func _on_cubes_pressed() -> void:
	_cave.set_render_mode(_cave.RenderMode.CUBES)
	for b in _field_buttons():
		b.disabled = b == _cubes_button
	_reframe()


func _on_tiles_pressed() -> void:
	_cave.set_render_mode(_cave.RenderMode.TILES)
	for b in _field_buttons():
		b.disabled = b == _tiles_button
	_reframe()


func _on_omni_tunnel_pressed() -> void:
	_cave.set_render_mode(_cave.RenderMode.OMNI_TUNNEL)
	for b in _field_buttons():
		b.disabled = b == _omni_tunnel_button
	_reframe()


func _on_overview_pressed() -> void:
	_camera.set_overview()
	_overview_button.disabled = true
	_first_person_button.disabled = false


func _on_first_person_pressed() -> void:
	_camera.set_first_person(_cave.entry_point())
	_first_person_button.disabled = true
	_overview_button.disabled = false


func _on_perlin_pressed() -> void:
	_cave.set_map_source(_cave.MapSource.PERLIN)
	_perlin_button.disabled = true
	_book1_button.disabled = false
	_reframe()


func _on_book1_pressed() -> void:
	_cave.set_map_source(_cave.MapSource.BOOK1)
	_book1_button.disabled = true
	_perlin_button.disabled = false
	_reframe()
