# Design / Translation Record — Roguelike Godot

## Provenance

- Source: RoguelikeTest, Adam's Unity 4-era project (Unity 4.3.3f1),
  archived at NomadtheGrey/RoguelikeTest; local staging in the
  Box -> GitHub archive (`old/` is the as-found reference).
- Target: NomadtheGrey/Roguelike_Godot, Godot 4.7, GL Compatibility,
  scaffold shape mirrored from Hull Down.
- Adam's brief, 2026-11-28: TRANSLATION ONLY. "We'll worry about
  repairs and finishing stuff in a bit."

## Pinned for this pass

- Faithful translation, stub and all. No finishing, fixing, or
  improving.
- `MakeHalls` stays unimplemented; its comment blueprint travels
  into rooms_generator.gd.
- Tiles are simple block meshes/scenes keyed by the same numbers;
  no forensic prefab replication.
- All work lands on WIP in one batched push; main changes only by
  a merge on Adam's explicit word.

## Translation map

| Unity (Assets/) | Godot |
| --- | --- |
| PerlinTest.cs | noise/perlin_test.gd |
| Generator.cs | generators/cave_generator.gd |
| Generator2.cs | generators/rooms_generator.gd |
| 3DTiles/ (prefabs 2,4,6,8,9,12; FBX 1,3,5,7) | tiles/tile_1.tscn ... tile_12.tscn, tiles/dungeon_tiles.gd |
| BasicCube (inspector prefab) | tiles/basic_cube.tscn |
| basicRoom / basicHall (inspector prefabs) | tiles/basic_room.tscn / tiles/basic_hall.tscn |
| TestScene1 / TestScene2 | main.tscn (all three pieces composed) |

## Known faithful quirks (not bugs to fix in this pass)

- Generator.cs's room/hall counters and Tiles/Rooms lists were
  assigned but unused by its cave generation; carried over unused.
- Generator2.MakeRoom took w/h and ignored them (room size came
  from the prefab); make_room keeps the signature and the behavior.
- Generator2.Start called nothing — the blueprint lived only in
  its comments; _ready likewise calls nothing.
- PerlinTest recalculated its 512x512 texture every Update;
  perlin_test.gd recalculates every _process.

## Verification

- Headless Godot 4.7: `--headless --import` pass, then a headless
  boot of the main scene with zero errors, plus a throwaway
  SceneTree drive (deleted before the push, per Tenet 5) asserting:
  the cave generator instantiated BasicCubes, make_room added a
  room to created_rooms, make_halls remained a no-op, and every
  numbered tile scene loads through DungeonTiles.

## Addendum 2026-11-28 — real tile geometry (Adam's word)

- The placeholder tile scenes are preserved, moved to
  tiles/placeholders/ (tile_1..12.tscn, unchanged).
- The original FBX sources live in tiles/source_fbx/ (1, 3, 5, 7,
  1-meter-block, plus the stone/Circles textures, identical across
  the four numbered folders, one copy set kept).
- Blender cannot read these ASCII FBX files, so the conversion ran
  through Godot itself: FBX imported by Godot (textures resolve
  when they sit beside the FBX), instanced under a x100 wrapper —
  the correction for Godot's FBX importer reading the units as
  centimetres; Adam's Unity setup applied the same x100 globally —
  and exported with GLTFDocument to tiles/models/*.glb. Each tile
  GLB carries 2 meshes, 6 materials, 4 embedded images, and a root
  scale of 100, landing at the true 3m x ~3.02m x 3m in Godot.
- tiles/tile_1/3/5/7.tscn now instance the GLB models;
  tiles/basic_cube.tscn instances basic_block.glb (the original
  BasicCube was the 1-meter block). The remaining numbers still
  resolve to the preserved placeholders (see dungeon_tiles.gd).
- This landing rides the Git Data API route (gharchive push-dir),
  not push-files: push-files is text-only and GLB/FBX are binary.

## The render selector (2026-11-28, Adam's ask)

The HUD carries a CUBES / 3D TILES selector over the cave field.
CUBES is the original behaviour. TILES draws each filled cell as a
3DTile picked by its filled neighbours: each direction with a filled
neighbour ORs its flag into a mask — NORTH 1, EAST 2, SOUTH 4,
WEST 8 — and the mask picks the tile. That scheme is Adam's own,
recalled in chat and then confirmed against the converted geometry
by raycast: tile 1 is open only at N, tile 3 at N+E (1+2), tile 5
at N+S (1+4), tile 7 at N+E+S (1+2+4). Masks Adam never saved as
assets (10, 11, 13, 14) are the saved tiles rotated; the full table
is DungeonTiles.TILE_FOR_MASK, every entry raycast-verified against
the real geometry in a driven test (all 14 pass).

Two draft calls, Adam's to pin: mask 0 (a filled cell with no filled
neighbours) has no tile — it draws as a cube in both modes; mask 15
(a cell with all four neighbours filled) draws nothing in TILES
mode — interior floor, no wall faces it. Tiles are 3m, so TILES
mode lays the same 24x24 grid out at 3m spacing.

## The view selector (2026-11-28, Adam's ask)

A second HUD selector: OVERVIEW / FIRST PERSON, served by
camera_rig.gd. OVERVIEW is the opening composed view made movable —
WASD slides along the view, Q/E sink and rise, right-mouse drag
looks — for sanity checks. FIRST PERSON drops the camera to 1.7m
inside the field at the cave generator's entry point (the tiled
cell nearest the centre; the raw centre can land inside a wall),
captures the mouse for looking, and walks with WASD. Esc releases
the mouse; clicking the view captures it again. No collision in
this pass, deliberately — it is for eyeballing the maze, and walls
are walked through. Speeds (overview 14 m/s, walk 4.5 m/s, Shift
triples) and the eye height are first cuts.

## The Omni set (2026-11-28, from Adam's Box)

A second, component-style kit Adam built (SketchUp era, from his
Box Models/OmniTunnel and Models/OmniRoom folders; no surviving
Unity project references it). Where a 3DTile is a whole room shell,
an Omni room is assembled from pieces that all share the room
centre as their origin — include the pieces a room needs:

- omni_floor / omni_ceiling: 4x4m planes.
- omni_north / omni_south: 4 wide x 4 high x 2 deep wall pieces;
  omni_east / omni_west are the same turned (2 x 4 x 4).
- omni_junction: 4x4 footprint, 2m high. sw_junc: a 2m cube piece.
- room_hall_junction: a single 4m cube piece.
- omni_room: a pre-assembled room, 14 meshes, 4 x 8 x 4m (two
  levels). omni_east_room is a near-room variant of the same
  bounds from the OmniRoom folder's own OmniEast.fbx (kept under
  its own name — it is NOT the tunnel folder's OmniEast).
- omni_tunnel: a pre-assembled tunnel segment, 5 meshes, 4m cube.

Sources preserved in omni/source_fbx/ (binary FBXs, unlike the
tiles' ASCII ones) with their textures — eight texture files that
are three distinct images under alias names (tumbled brick, rough
dark brick, stone pavers). Conversions in omni/models/ used the
same Godot route and x100 wrap as the tiles. The 4m module and 8m
room height are as measured; nothing places these yet.

## Omni Tunnel mode (2026-11-28)

Third FIELD entry. The OmniTunnel set was always a kit (Adam:
"OmniTunnel was supposed to be a kit. N,E,S,W.") — this mode is
the assembler that never got built. Per filled cell, at 4m
spacing: floor and ceiling always, plus the wall piece for every
side the neighbour mask leaves closed (bit clear = no filled
neighbour = wall). The pieces share the room centre as origin,
so assembly is pure inclusion — no offsets, no rotations. An
283 cells assemble to 1,076 pieces (driven-test counted).

Vault stitching (same day, Adam's "let's see if it's fixable"
pass): the flat ceiling is now only the fallback for straights,
dead ends and isolated cells, whose wall shoulders already meet.
A crossing (mask 15) and the T-junctions take the kit's own
OmniJunction cap — the 4-way vault piece, arch openings on all
four faces — and an L-bend takes SWJunc rotated onto the
quadrant the two walls' shoulders leave bare (the corner
between the open sides; rotation table measured off the piece,
0 = SW and +90 steps clockwise from above). Piece count is
unchanged (the caps swap one-for-one with ceilings); what
changed is that the vault is now continuous kit geometry
instead of kit fragments under a flat slab. Whether it LOOKS
fixed on the Perlin field is Adam's call on playtest — the
remaining oddity, neighbours' shoulder cross-sections framed
in openings, is inherent to the pieces. The pre-built OmniRoom is deliberately
NOT a selector entry: probed on every axis it is sealed (the
arch is decoration, not a door), so on the grid it would only
ever be a box — the models stay in omni/ for the finishing
phase's data-driven builder instead.

## Map sources (2026-11-28)

The FIELD panel carries a second row, SOURCE: PERLIN (the
original's noise field, 24x24, 283 filled cells) or BOOK1 —
Adam's hand-drawn test map, read live from maps/Book1.csv at
switch time. Any non-blank CSV cell is filled; row = grid y,
column = grid x. Book1 is 9x10 with 41 filled cells: three 3x3
blocks (value "1") joined by a path (value "0"). Each cell's CSV
text is carried on the generator (cell_value) — the 1-vs-0
distinction is recorded but not yet acted on; rooms-vs-halls is
its obvious future. All three render modes draw either source,
and the camera's entry point follows the active grid. The
overview home also reframes per field (same session, Adam's
ask): the rig keeps the original composed view's angle and
pulls back 1.25x the field's larger world side from its centre,
recomputed on every mode or source switch — switching while in
first person just stores the new home for the next switch back.
The caps and corners are also double-sided at assembly time:
they are single shells with back-face culling, so from inside
the vault their near faces vanished and the far shell showed
through as floating shards — Adam's playtest word was
"stalactites". The walls were authored double-skinned and
never showed it. The models are untouched; the generator
applies cull-disabled material copies to junction and corner
pieces only.

## Stack heights (2026-11-28)

The CSV value is a stack count (Adam's encoding, pinned): the
number of blocks UNDER the block. It raises the ceiling, never
the floor — 0 is a regular one-module hall, 1 is two modules of
headroom, and additional dungeon floors are separate sheets,
not taller stacks. In OMNI TUNNEL mode a stacked cell builds
its kit one module up per extra block: plain wall bands (the
ceiling piece stood on edge, transforms measured) fill the
lower modules on any side that needs wall, and the usual
walls/caps sit at the top module. A side facing a filled
neighbour of equal or greater stack stays a doorway at every
level; a side facing a shorter neighbour gets its wall at this
cell's top, so a tall room's wall rises past a hall's roof.
Book1's three blocks now stand 8m over their halls. CUBES and
TILES ignore the values (they are Omni-kit semantics), and the
Perlin field carries none.
