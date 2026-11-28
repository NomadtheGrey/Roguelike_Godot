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
