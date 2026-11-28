extends Node3D
## Translation of Generator.cs (Unity 4, RoguelikeTest), plus the
## render-mode selector Adam asked for on 2026-11-28.
##
## The generation is the original's: Perlin noise sampled over a
## 24x24 grid (scale 10, threshold 0.5); a cell is filled wherever
## the sample is under the threshold. What changed is only how the
## filled cells are DRAWN, chosen from the HUD selector:
##
## - CUBES: the original's behaviour — one BasicCube per filled cell.
## - TILES: one 3DTile per filled cell, chosen by its neighbours.
## - OMNI_TUNNEL: Adam's Omni kit assembled per filled cell — floor
##   and ceiling always, plus the wall piece for every side the
##   mask leaves closed (no filled neighbour there). The kit was
##   always meant to work this way (Adam, 2026-11-28: "OmniTunnel
##   was supposed to be a kit. N,E,S,W."); the pieces share the
##   room centre as origin, so assembly is inclusion, not offsets.
##   The vault is stitched from the kit's own pieces (Adam's
##   fix-it pass, 2026-11-28): a crossing (mask 15) and the
##   T-junctions take the OmniJunction cap instead of the flat
##   ceiling; an L-bend takes SWJunc rotated onto the quadrant
##   the two walls' shoulders leave bare — the corner between
##   the open sides (rotation table measured off the piece's
##   bounds, not guessed). Straights, dead ends and isolated
##   cells keep the flat ceiling: their shoulders already meet.
##   Each direction whose neighbouring cell is also filled ORs its
##   flag into a mask (NORTH 1, EAST 2, SOUTH 4, WEST 8 — Adam's own
##   scheme, recalled 2026-11-28 and confirmed against the original
##   geometry: tile 3 really is open at N and E, tile 5 at N and S,
##   tile 7 at N, E and S). The tile number IS the mask for the
##   tiles Adam saved; the remaining masks are the same tiles
##   rotated (see DungeonTiles.TILE_FOR_MASK).
##
## Draft calls, Adam's to pin: a filled cell with no filled
## neighbours (mask 0) has no tile — it draws as a cube in both
## modes. A cell with all four neighbours filled (mask 15) draws
## nothing in TILES mode: it is interior floor, no wall faces it.
## Tiles are 3m, so TILES mode lays the same grid out at 3m spacing.
##
## The grid itself comes from a switchable SOURCE (Adam, 2026-11-28):
## PERLIN is the original's noise field; BOOK1 reads Adam's hand-drawn
## test map from maps/Book1.csv — any non-blank cell is filled, and
## the cell's own text is carried in _values (his 1s are blocks, his
## 0s a path; the distinction is recorded, not yet acted on).

enum RenderMode { CUBES, TILES, OMNI_TUNNEL }
enum MapSource { PERLIN, BOOK1 }

const BOOK1_PATH := "res://maps/Book1.csv"
enum Side { NORTH = 1, EAST = 2, SOUTH = 4, WEST = 8 }

const TILE_SPACING := 3.0
const OMNI_SPACING := 4.0

const OMNI_FLOOR: PackedScene = preload("res://omni/omni_floor.tscn")
const OMNI_CEILING: PackedScene = preload("res://omni/ceiling.tscn")
const OMNI_JUNCTION: PackedScene = preload("res://omni/omni_junction.tscn")
const OMNI_CORNER: PackedScene = preload("res://omni/sw_junc.tscn")
# L-bend mask -> SWJunc rotation (degrees Y) that lands it on the
# quadrant between the bend's two open sides. Measured: at 0 the
# piece sits SW; each +90 steps it one quadrant clockwise seen
# from above (SW -> SE -> NE -> NW).
const OMNI_CORNER_ROTATIONS: Dictionary = {3: 180.0, 6: 90.0, 9: 270.0, 12: 0.0}
const OMNI_T_MASKS: Array[int] = [7, 11, 13, 14]
const SIDE_OFFSETS: Dictionary = {
	Side.NORTH: Vector2i(0, -1),
	Side.EAST: Vector2i(1, 0),
	Side.SOUTH: Vector2i(0, 1),
	Side.WEST: Vector2i(-1, 0),
}
# A module of plain wall band: the ceiling piece stood on edge.
# Per side, the measured rotation and the offset that lands its
# plane on the cell's edge (y filled in per level at build time).
const OMNI_BANDS: Dictionary = {
	Side.NORTH: [Vector3(-90, 0, 0), Vector3(0, 2, 2)],
	Side.SOUTH: [Vector3(90, 0, 0), Vector3(0, 2, -2)],
	Side.EAST: [Vector3(0, 0, -90), Vector3(-2, 2, 0)],
	Side.WEST: [Vector3(0, 0, 90), Vector3(2, 2, 0)],
}

const OMNI_WALLS: Dictionary = {
	Side.NORTH: preload("res://omni/omni_north.tscn"),
	Side.EAST: preload("res://omni/omni_east.tscn"),
	Side.SOUTH: preload("res://omni/omni_south.tscn"),
	Side.WEST: preload("res://omni/omni_west.tscn"),
}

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

var render_mode: RenderMode = RenderMode.CUBES
var map_source: MapSource = MapSource.PERLIN
# The current grid's extents, set by whichever sampler ran: the
# Perlin field is dungeon_dimensions; a CSV map is its own size.
var _field_size: Vector2 = Vector2(24, 24)
# CSV cell text by grid position (BOOK1 source only).
var _values: Dictionary = {}
# Filled cells, keyed by grid position. The grid is the fact; the
# child nodes are only its current drawing.
var _filled: Dictionary = {}

var _noise := FastNoiseLite.new()


func _ready() -> void:
	_noise.noise_type = FastNoiseLite.TYPE_PERLIN
	# Unity's PerlinNoise samples the coordinates it is given directly;
	# FastNoiseLite scales inputs by its frequency (0.01 by default),
	# so frequency 1.0 is what makes the same coordinates mean the same thing.
	_noise.frequency = 1.0
	# For now use the tiles as rooms, exactly as the original did.
	rooms = tiles
	_sample_grid()
	_rebuild()


func _process(_delta: float) -> void:
	# Update was empty in the original; it stays empty here.
	pass


func set_render_mode(mode: RenderMode) -> void:
	if mode == render_mode:
		return
	render_mode = mode
	_rebuild()


func set_map_source(source: MapSource) -> void:
	if source == map_source:
		return
	map_source = source
	_sample_grid()
	_rebuild()


func cell_value(cell: Vector2i) -> String:
	# The CSV text of a cell ("" for the Perlin source, or a cell
	# outside the map).
	return _values.get(cell, "")


func spacing() -> float:
	# The grid pitch of the current render mode: cubes are 1m,
	# 3DTiles 3m, Omni pieces 4m.
	if render_mode == RenderMode.TILES:
		return TILE_SPACING
	if render_mode == RenderMode.OMNI_TUNNEL:
		return OMNI_SPACING
	return 1.0


func field_center() -> Vector3:
	# World-space centre of the grid at ground level, in whichever
	# spacing the current render mode lays out. The camera rig uses
	# it as the first-person entry point.
	var spacing: float = spacing()
	var local := Vector3(_field_size.x * spacing * 0.5, 0.0, _field_size.y * spacing * 0.5)
	return to_global(local)


func entry_point() -> Vector3:
	# Where first person enters: the filled cell nearest the field's
	# centre that actually holds a tile (mask 1-14). The raw centre
	# can land inside a wall or an unfilled gap — a real tile's
	# centre is guaranteed standing room with walls at its edges.
	var spacing: float = spacing()
	var centre: Vector3 = field_center()
	var best: Vector3 = centre
	var best_distance: float = INF
	for cell in _filled:
		var mask: int = mask_at(cell)
		if render_mode != RenderMode.OMNI_TUNNEL and (mask == 0 or mask == 15):
			continue
		var pos := to_global(Vector3(float(cell.x) * spacing, 0.0, float(cell.y) * spacing))
		var d: float = pos.distance_squared_to(centre)
		if d < best_distance:
			best_distance = d
			best = pos
	return best


func field_extent() -> float:
	# The field's larger side in world units at the current
	# spacing — how much overview has to fit.
	return maxf(_field_size.x, _field_size.y) * spacing()


func filled_count() -> int:
	return _filled.size()


func mask_at(cell: Vector2i) -> int:
	# The OR'ed-enum heart of it: a side is open when the neighbour
	# on that side is filled too, so the two cells connect.
	var mask: int = 0
	if _filled.has(cell + Vector2i(0, -1)):
		mask |= Side.NORTH
	if _filled.has(cell + Vector2i(1, 0)):
		mask |= Side.EAST
	if _filled.has(cell + Vector2i(0, 1)):
		mask |= Side.SOUTH
	if _filled.has(cell + Vector2i(-1, 0)):
		mask |= Side.WEST
	return mask


func _sample_grid() -> void:
	_filled.clear()
	_values.clear()
	if map_source == MapSource.BOOK1:
		_sample_book1()
		return
	_field_size = dungeon_dimensions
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
			if sample < threshold:
				_filled[Vector2i(int(x), int(y))] = true
			x += 1.0
		y += 1.0



func _sample_book1() -> void:
	# Adam's spreadsheet map: row = grid y (his top row is the far
	# side from the overview camera, as drawn), column = grid x.
	# Any non-blank cell is filled; its text rides along in _values.
	var file := FileAccess.open(BOOK1_PATH, FileAccess.READ)
	if file == null:
		push_error("BOOK1 map not readable: " + BOOK1_PATH)
		_field_size = Vector2.ZERO
		return
	var lines: PackedStringArray = file.get_as_text().split("\n")
	# A trailing newline leaves one empty final element that is
	# not a row of the map.
	if not lines.is_empty() and lines[lines.size() - 1] == "":
		lines.remove_at(lines.size() - 1)
	var row: int = 0
	var cols: int = 0
	for line in lines:
		var cells: PackedStringArray = line.split(",")
		cols = maxi(cols, cells.size())
		for col in cells.size():
			var value: String = cells[col].strip_edges()
			if value == "":
				continue
			var cell := Vector2i(col, row)
			_filled[cell] = true
			_values[cell] = value
		row += 1
	_field_size = Vector2(float(cols), float(row))

func _rebuild() -> void:
	for child in get_children():
		child.queue_free()
	if render_mode == RenderMode.TILES:
		_build_tiles()
		return
	if render_mode == RenderMode.OMNI_TUNNEL:
		_build_omni_tunnel()
		return
	_build_cubes()


func _build_cubes() -> void:
	# Unity placed at (x, 0, y); Godot is Y-up the same way,
	# with the grid's y becoming world z.
	for cell in _filled:
		var cube: Node3D = basic_cube.instantiate()
		cube.position = Vector3(float(cell.x), 0.0, float(cell.y))
		add_child(cube)


func _build_tiles() -> void:
	for cell in _filled:
		var mask: int = mask_at(cell)
		if mask == 15:
			# Interior floor: no tile, per the draft call above.
			continue
		var pos := Vector3(float(cell.x) * TILE_SPACING, 0.0, float(cell.y) * TILE_SPACING)
		if mask == 0:
			# No tile is sealed on all four sides; a lone cell
			# draws as a cube, per the draft call above.
			var cube: Node3D = basic_cube.instantiate()
			cube.position = pos
			add_child(cube)
			continue
		var pick: Dictionary = DungeonTiles.TILE_FOR_MASK[mask]
		var tile_number: int = pick["tile"]
		var scene: PackedScene = DungeonTiles.scene_for(tile_number)
		var inst: Node3D = scene.instantiate()
		inst.position = pos
		inst.rotation_degrees.y = float(pick["rot"])
		add_child(inst)




func _stack_at(cell: Vector2i) -> int:
	# The CSV stack count: extra modules of headroom over the
	# regular hall module (Adam's encoding, pinned 2026-11-28:
	# the number is blocks UNDER the block; it raises the
	# ceiling, never the floor). The Perlin field carries no
	# values, so it builds one module everywhere.
	var value: String = cell_value(cell)
	if value.is_valid_int():
		return maxi(0, value.to_int())
	return 0


func _build_omni_tunnel() -> void:
	# The mask reads inverted here: a set bit means the neighbour
	# cell is filled, so that side stays OPEN; a wall piece goes
	# on every side whose bit is clear. Floor always; the top is
	# whichever kit piece the mask's shape calls for. A stacked
	# cell (see _stack_at) repeats the pattern one module up per
	# extra block: plain bands fill the lower modules on any side
	# that needs wall there, and the kit proper sits at the top.
	for cell in _filled:
		var mask: int = mask_at(cell)
		var stack: int = _stack_at(cell)
		var top: float = float(stack) * OMNI_SPACING
		var origin_cell := Node3D.new()
		origin_cell.position = Vector3(float(cell.x) * OMNI_SPACING, 0.0, float(cell.y) * OMNI_SPACING)
		add_child(origin_cell)
		origin_cell.add_child(OMNI_FLOOR.instantiate())
		for side in OMNI_WALLS:
			_build_omni_side(origin_cell, cell, side, mask, stack, top)
		if mask == 15 or mask in OMNI_T_MASKS:
			var cap: Node3D = OMNI_JUNCTION.instantiate()
			cap.position.y = top
			_make_double_sided(cap)
			origin_cell.add_child(cap)
			continue
		if OMNI_CORNER_ROTATIONS.has(mask):
			var corner: Node3D = OMNI_CORNER.instantiate()
			corner.rotation_degrees.y = OMNI_CORNER_ROTATIONS[mask]
			corner.position.y = top
			_make_double_sided(corner)
			origin_cell.add_child(corner)
			continue
		var ceiling_piece: Node3D = OMNI_CEILING.instantiate()
		ceiling_piece.position.y = top
		origin_cell.add_child(ceiling_piece)


func _build_omni_side(origin_cell: Node3D, cell: Vector2i, side: Side, mask: int, stack: int, top: float) -> void:
	# One side of one cell, over the cell's whole stack. A side
	# facing a filled neighbour of equal or greater stack is a
	# doorway at every level: nothing to build. Any other side
	# is wall from the neighbour's top (or the ground) up: plain
	# bands for the lower modules, the wall piece at the top.
	var neighbour: Vector2i = cell + SIDE_OFFSETS[side]
	var neighbour_filled: bool = _filled.has(neighbour)
	if neighbour_filled and _stack_at(neighbour) >= stack:
		return
	var first_band: int = 0
	if neighbour_filled:
		first_band = _stack_at(neighbour) + 1
	for level in range(first_band, stack):
		origin_cell.add_child(_band(side, level))
	var wall: Node3D = OMNI_WALLS[side].instantiate()
	wall.position.y = top
	origin_cell.add_child(wall)


func _band(side: Side, level: int) -> Node3D:
	var spec: Array = OMNI_BANDS[side]
	var band: Node3D = OMNI_CEILING.instantiate()
	band.rotation_degrees = spec[0]
	var offset: Vector3 = spec[1]
	band.position = Vector3(offset.x, offset.y + float(level) * OMNI_SPACING, offset.z)
	_make_double_sided(band)
	return band


var _double_sided: Dictionary = {}


func _make_double_sided(piece: Node3D) -> void:
	# The junction and corner pieces are single shells with
	# back-face culling: from inside the vault their near faces
	# cull away and the far shell shows through as floating
	# shards — the "stalactites" of Adam's 2026-11-28 playtest.
	# The wall pieces never show this; they were authored
	# double-skinned (brick + BackColor). Double-side the caps
	# at assembly time rather than touching the models.
	for mi in piece.find_children("*", "MeshInstance3D", true, false):
		for s in mi.mesh.get_surface_count():
			var mat: Material = mi.mesh.surface_get_material(s)
			if mat is BaseMaterial3D:
				mi.set_surface_override_material(s, _double_sided_copy(mat))


func _double_sided_copy(mat: Material) -> Material:
	if _double_sided.has(mat):
		return _double_sided[mat]
	var copy: BaseMaterial3D = mat.duplicate()
	copy.cull_mode = BaseMaterial3D.CULL_DISABLED
	_double_sided[mat] = copy
	return copy
