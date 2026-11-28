class_name DungeonTiles
extends RefCounted
## The numbered 3DTiles set from the original project, keyed by the
## same numbers. The original set was Unity prefabs (2, 4, 6, 8, 9, 12)
## and FBX models (1, 3, 5, 7, and the 1-meter block); forensic
## replication of that geometry is out of scope for the translation
## pass, so each number is a simple block scene here, tinted per
## number so the set stays distinguishable in-scene. Tile 10 and 11
## had no separate asset in the original folder either; they are
## included so the numbering runs unbroken, as simple blocks like
## the rest.

const TILE_SCENES: Dictionary = {
	1: "res://tiles/tile_1.tscn",
	2: "res://tiles/tile_2.tscn",
	3: "res://tiles/tile_3.tscn",
	4: "res://tiles/tile_4.tscn",
	5: "res://tiles/tile_5.tscn",
	6: "res://tiles/tile_6.tscn",
	7: "res://tiles/tile_7.tscn",
	8: "res://tiles/tile_8.tscn",
	9: "res://tiles/tile_9.tscn",
	10: "res://tiles/tile_10.tscn",
	11: "res://tiles/tile_11.tscn",
	12: "res://tiles/tile_12.tscn",
}


static func scene_for(tile_number: int) -> PackedScene:
	# An unknown number is a caller bug, not a case to paper over:
	# assert loudly, per the house shelf's habit with absence.
	assert(TILE_SCENES.has(tile_number), "No 3DTile numbered %d" % tile_number)
	var path: String = TILE_SCENES[tile_number]
	var scene: PackedScene = load(path)
	return scene


static func tile_numbers() -> Array:
	var numbers: Array = TILE_SCENES.keys()
	numbers.sort()
	return numbers
