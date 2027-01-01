# 003 — What a KTX2 file has to have

**Affects**: the KTX2 writer.

Khronos's `ktx validate` (KTX-Software 4.4.2) accepted BC1, BC5 and BC7 files with all their mipmaps from the probe. Taking one thing away at a time shows
what it insists on:

- **A data format descriptor.** Without it the file is refused, although mabda loads it. mabda's own tests write none.
- **Its transfer function agrees with the format**: sRGB in both or in neither.
- **`typeSize` is 1** for compressed formats.
- **The mipmaps lie smallest first, each at the next multiple of the block's size** (8 or 16 bytes), right behind the descriptor and the keys. A gap is an error.

The keys are optional, but have to stand in the order of their names. hada writes `KTXwriter`, without a version, so that a new release doesn't change every file, and for
solid colors `KTXswizzle` before it ([ADR 0026](../adr/0026-solid-colors-say-so.md)).
