class_name DungeonTiles
extends RefCounted
## The numbered 3DTiles set from the original project, keyed by the
## same numbers.
##
## Tiles 1, 3, 5 and 7 were real FBX models in the original. Their
## geometry now lives in tiles/models/ as GLB conversions (true 3m
## size baked in, textures embedded), instanced by the tile scenes
## at tiles/tile_N.tscn. The FBX sources are preserved in
## tiles/source_fbx/.
##
## Tiles 2, 4, 6, 8, 9 and 12 were Unity prefabs wrapping the same
## Mesh1/Mesh2 geometry (Adam's recollection: likely rotations of
## the FBX tiles). Until those variants are dissected, those numbers
## — and 10 and 11, which had no separate original asset — point at
## the preserved placeholder block scenes in tiles/placeholders/.

const TILE_SCENES: Dictionary = {
	1: "res://tiles/tile_1.tscn",
	2: "res://tiles/placeholders/tile_2.tscn",
	3: "res://tiles/tile_3.tscn",
	4: "res://tiles/placeholders/tile_4.tscn",
	5: "res://tiles/tile_5.tscn",
	6: "res://tiles/placeholders/tile_6.tscn",
	7: "res://tiles/tile_7.tscn",
	8: "res://tiles/placeholders/tile_8.tscn",
	9: "res://tiles/placeholders/tile_9.tscn",
	10: "res://tiles/placeholders/tile_10.tscn",
	11: "res://tiles/placeholders/tile_11.tscn",
	12: "res://tiles/placeholders/tile_12.tscn",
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
