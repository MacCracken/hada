# 0015 — A source file holds texels as a table of words

**Status**: Accepted
**Date**: 2026-12-28

## Context

Some games can't load a file: on the bare AGNOS kernel, or because they want to be a single program. cyrius-mine-cart computes its texture in its own code for that
reason. katachi writes models as tables in a Cyrius source file, and textures lacked the same.

## Decision

A file whose name ends in `.cyr` holds the texels as a table: `var oak_texels: u32[16384] = { 0xFFC86432, … }`, with `OAK_WIDTH` and `OAK_HEIGHT` beside it. A
word is `0xAARRGGBB`, which is what a screen of 32 bits takes, and what the kernel's own drawing and the games of AGNOS use. Heights and masks take a byte each.

An atlas brings its places as a second table, and a constant for each image, such as `ICONS_PLACE_HEART`. Both its sides are powers of two, as the kernel needs them.

Only the first level is written, and at most 1024 × 1024 texels.

## Consequences

- **Positive** — `include` is all that a game needs, and the texture is there from the first instruction.
- **Positive** — A misspelled name of an image is an error when the game is compiled.
- **Negative** — A source file has about twelve bytes for each texel, and the program four, uncompressed.
- **Neutral** — hada doesn't insist on powers of two for a single image, as not every program needs them.

## Alternatives considered

Measured with random texels on cyrius 6.7.24:

| | 128 × 128 | 512 × 512 |
|---|---|---|
| A table of words | 0.05 s to compile, 205 KB of source | 0.18 s, 3.3 MB |
| A string of bytes, `"\xFF…"` | 0.06 s, 283 KB | 0.36 s, 4.5 MB, and at most 2 MB for all strings of a program |

- **`[embed]` in `cyrius.cyml`.** It puts a file into every program of a project, up to 2 MB together, and leaves the reading to the game.
- **Fewer colors with a palette.** A quarter of the size. It can be added when a game needs it.
