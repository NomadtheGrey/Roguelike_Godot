# Roguelike Godot

Unity 3D -> Godot translation

A faithful Godot 4.7 / GDScript translation of Adam's Unity 4-era
RoguelikeTest (C#). This pass is translation only: nothing was
finished, fixed, or improved. Repairs and finishing come later, on
Adam's word.

## What was translated

- **PerlinTest.cs -> noise/perlin_test.gd** — fills a 512x512 texture
  with Perlin noise (greyscale) and displays it on a quad renderer.
  Recalculates every frame, as the original's Update did.
- **Generator.cs -> generators/cave_generator.gd** — samples Perlin
  noise over a 24x24 grid (scale 10, threshold 0.5) and instantiates
  a BasicCube wherever the sample is under threshold: a cave field.
  Its unused room/hall fields were carried over as-is.
- **Generator2.cs -> generators/rooms_generator.gd** — rooms and
  halls using the numbered 3DTiles set. `make_room` works, as
  `MakeRoom` did. `make_halls` is an **empty stub, by design** —
  exactly as `MakeHalls` was. The algorithm blueprint from the
  original Start comment (exits -> halls extend a random distance ->
  branches / doors -> more rooms, until a room cap) is carried in
  the script's `_ready` comments. Finishing it is a later phase.
- **3DTiles -> tiles/** — scenes keyed by the same tile numbers
  (1-12), plus BasicCube, BasicRoom, and BasicHall.
  `tiles/dungeon_tiles.gd` is the registry. The first pass used
  placeholder block scenes; those are preserved in
  tiles/placeholders/. Tiles 1, 3, 5 and 7 now instance the
  original FBX geometry, converted to GLB in tiles/models/ (FBX
  sources in tiles/source_fbx/); BasicCube instances the converted
  1-meter block. The prefab-only numbers (2, 4, 6, 8, 9, 12) still
  resolve to placeholders until their variants are dissected.

`main.tscn` composes all three pieces side by side, the way
TestScene1 / TestScene2 held them in the original. `main.gd` is
wiring only; each module owns its own concern.

Engine note: Unity's `Mathf.PerlinNoise` returns 0..1; Godot's
FastNoiseLite (Perlin type) returns -1..1, so samples are remapped
to 0..1 at the sample sites. Same kind of noise, different exact
values — expected in a translation.

## The loop

- Marlowe builds on the **WIP** branch.
- Adam pulls **main** only — nothing merges WIP -> main without
  Adam's word.
- Open in Godot 4.7, run the main scene.

See CODE_MANIFESTO.md for the house law this code was written under,
and DESIGN.md for the translation record.
