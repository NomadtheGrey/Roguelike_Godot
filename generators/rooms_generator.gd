extends Node3D
## Translation of Generator2.cs (Unity 4, RoguelikeTest).
##
## Rooms and halls built from the numbered 3DTiles set (see
## tiles/dungeon_tiles.gd). MakeRoom works in the original and works
## here. MakeHalls was an empty stub in the original and is an empty
## stub here BY DESIGN for this pass: finishing it is a later phase
## on Adam's explicit word, not a repair to slip into a translation.

@export var max_room_count: int = 6
@export var max_room_size: int = 6
@export var basic_room: PackedScene = preload("res://tiles/basic_room.tscn")
@export var basic_hall: PackedScene = preload("res://tiles/basic_hall.tscn")

var created_rooms: Array[Node3D] = []


func _ready() -> void:
	# Make a starting room
		# determine random number of exits
			# for each exit, let hallways extend forth
				# for each hallway, let the hallway extend for a random
				# distance, then allow:
					# branches for more hallways
					# for each hallway, repeat the hallway process
					# doors for more rooms
						# for each room, repeat the room process
				# continue making halls and rooms until an arbitrary,
				# preset number of rooms is made
	#
	# The block above is the original Start's comment blueprint,
	# carried over in spirit and wording. Start itself called nothing
	# in the original, so _ready calls nothing here either.
	pass


func _process(_delta: float) -> void:
	# Update was empty in the original; it stays empty here.
	pass


func make_room(x: int, y: int, _w: int, _h: int) -> void:
	# The original's MakeRoom took w and h and did not use them: the
	# room's size came from the basicRoom prefab alone. That shape is
	# preserved; the parameters stay because the signature is the API.
	var cur_room: Node3D = basic_room.instantiate()
	cur_room.position = Vector3(float(x), 0.0, float(y))
	add_child(cur_room)
	created_rooms.append(cur_room)


func make_halls(_room: Node3D) -> void:
	# STUB, as in the original. The algorithm it will one day hold is
	# the blueprint in _ready above. Do not fill this in during a
	# translation pass.
	pass
