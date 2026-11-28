extends Node3D
## Translation of Generator.cs (Unity 4, RoguelikeTest).
##
## Samples Perlin noise over a 24x24 grid (scale 10, threshold 0.5)
## and instantiates a BasicCube wherever the sample is under the
## threshold: a cave field, displayed in-scene.
##
## The original also carried room/hall counters, a Tiles list and a
## Rooms list it assigned but never used for this generation (its own
## comment: "for now use the tiles as rooms. Change them to a robust
## set of rooms later."). Those fields are carried over as-is because
## this pass is translation, not repair; rooms and halls live for real
## in rooms_generator.gd, translated from Generator2.cs.

var room_count: int = 0
var room_count_max: int = 3
var max_room_distance: int = 12
var hall_count: int = 0
var hall_count_max: int = 12

var tiles: Array[PackedScene] = []
var rooms: Array[PackedScene] = []
var basic_tiles: Array[PackedScene] = []

@export var basic_cube: PackedScene = preload("res://tiles/basic_cube.tscn")

@export var dungeon_dimensions: Vector2 = Vector2(24, 24)
@export var origin: Vector2 = Vector2(0, 0)
# Named noise_scale because Node3D already owns `scale` (its transform).
@export var noise_scale: float = 10.0
@export var threshold: float = 0.5

var _noise := FastNoiseLite.new()


func _ready() -> void:
	_noise.noise_type = FastNoiseLite.TYPE_PERLIN
	# Unity's PerlinNoise samples the coordinates it is given directly;
	# FastNoiseLite scales inputs by its frequency (0.01 by default),
	# so frequency 1.0 is what makes the same coordinates mean the same thing.
	_noise.frequency = 1.0
	# For now use the tiles as rooms, exactly as the original did.
	rooms = tiles
	var y: float = 0.0
	while y < dungeon_dimensions.y:
		var x: float = 0.0
		while x < dungeon_dimensions.x:
			# Get a sample from the corresponding position in the
			# noise plane, as the original did for its texture.
			var x_coord: float = origin.x + x / dungeon_dimensions.x * noise_scale
			var y_coord: float = origin.y + y / dungeon_dimensions.y * noise_scale
			var raw: float = _noise.get_noise_2d(x_coord, y_coord)
			var sample: float = clampf((raw + 1.0) * 0.5, 0.0, 1.0)
			# Unity placed at (x, 0, y); Godot is Y-up the same way,
			# with the grid's y becoming world z.
			if sample < threshold:
				var cube: Node3D = basic_cube.instantiate()
				cube.position = Vector3(x, 0.0, y)
				add_child(cube)
			x += 1.0
		y += 1.0


func _process(_delta: float) -> void:
	# Update was empty in the original; it stays empty here.
	pass
