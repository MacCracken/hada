# 0014 — An atlas has only as many levels as its borders last

**Status**: Accepted
**Date**: 2026-12-28

## Context

Many small images in one save a game from changing the texture for each. But each smaller level averages neighbours, and in an atlas those are other images: icons get
colored edges as soon as they are drawn smaller. It is the usual complaint about atlases.

## Decision

Each image gets a border on all sides: `gap` texels of its own edge, repeated, 4 unless told otherwise. It lies at a multiple of `gap`, which is a power of two.
**The file has only as many levels as the border lasts**: with 4 the full size, a half and a quarter. Then no texel of any level has two images in it.

The places stand in a table beside it, as JSON: the name, `x`, `y`, `width` and `height` in texels, without the border.

The images are placed with the skyline method, the highest first. Every width that is a power of two is tried, and the smallest atlas wins.

An atlas comes from `hada atlas`, or from an `[[atlas]]` in the rules. An image that goes into one becomes no file of its own.

## Consequences

- **Positive** — The promise is exact, and the suite holds it: 120 random atlases, every level, no texel that mixes two images.
- **Positive** — The table names what the game calls the image. Where it lies may change with every build.
- **Negative** — Drawn much smaller than a quarter, the images flicker, as there is no smaller level. A wider `gap` gives more.
- **Negative** — Blocks of 4 × 4 texels are compressed together, and in the smaller levels a block can hold two images. Their colors then influence each other a
  little, though no texel mixes them.
- **Neutral** — 91 of 100 texels were used with random images up to 40 × 40, borders included.

## Alternatives considered

- **All levels, and a wide border.** Down to one texel no border is wide enough.
- **An array of textures**, a layer for each image. All have to be of one size, and mabda loads such a file only without mipmaps.
- **A better packing**, such as MaxRects. A little denser, more code, and nobody has run out of room yet.
