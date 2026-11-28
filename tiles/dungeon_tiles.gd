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
## Mesh1/Mesh2 geometry. They turned out not to need dissecting:
## the number is a bitmask of open sides (below), and every one of
## those masks is a rotation of tiles 1, 3, 5 or 7 — which is why
## they had no FBX of their own. Their registry entries still point
## at the preserved placeholder scenes in tiles/placeholders/;
## TILE_FOR_MASK is how tiles actually get placed.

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

# Adam's tile scheme, recalled and geometry-verified 2026-11-28:
# the tile number is a bitmask of its OPEN sides — NORTH 1, EAST 2,
# SOUTH 4, WEST 8, OR'ed together (1 + 2 = 3, open at N and E).
# The tiles Adam saved cover masks 1, 2, 3, 4, 5, 6, 7, 8, 9, 12.
# The rest are those same tiles rotated: rotating a tile 90 degrees
# about Y cycles its openings N -> W -> S -> E (verified by raycast
# against the converted geometry, not assumed). TILE_FOR_MASK maps
# every mask 1-14 to {tile, rot} where rot is rotation_degrees.y.
# Masks 0 (sealed) and 15 (fully open) have no tile at all.
const TILE_FOR_MASK: Dictionary = {
	1: {"tile": 1, "rot": 0},
	2: {"tile": 1, "rot": 270},
	3: {"tile": 3, "rot": 0},
	4: {"tile": 1, "rot": 180},
	5: {"tile": 5, "rot": 0},
	6: {"tile": 3, "rot": 270},
	7: {"tile": 7, "rot": 0},
	8: {"tile": 1, "rot": 90},
	9: {"tile": 3, "rot": 90},
	10: {"tile": 5, "rot": 90},
	11: {"tile": 7, "rot": 90},
	12: {"tile": 3, "rot": 180},
	13: {"tile": 7, "rot": 180},
	14: {"tile": 7, "rot": 270},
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
