# 0010 — The depth of a height map is a part of its width

**Status**: Accepted
**Date**: 2026-12-28

## Context

A height map says which places lie higher, and not by how much. A normal map needs that. Most tools ask for a "strength", a number without a unit, and the same
number gives a flatter surface when the image has twice the resolution.

## Decision

`depth` says how far white lies above black, as a part of the image's width. A wall of one metre with joints of two centimetres has 0.02, at any resolution. That is
also the default. Below 0 white lies deeper, for maps that were drawn the other way round.

The slope at a texel comes from its eight neighbours with Scharr's weights 3, 10, 3. An image is taken to repeat, so its first texel lies beside its last. With
`--once` the surface goes on beyond the edge as it was going.

## Consequences

- **Positive** — The number can be measured on the real thing.
- **Positive** — A plane gives its exact slope, at the edges too with `--once`. That can be tested without a tolerance.
- **Negative** — An image that doesn't repeat gets a false edge when `--once` is forgotten. Most textures repeat.
- **Neutral** — Images are read with 8 bits a channel, so a very gentle slope comes in steps. Since 0.5.0 a PNG with 16 bits has none. Computed textures have no such steps, as their heights are never
  rounded to bytes (phase 3.2).

## Alternatives considered

- **Sobel's weights 1, 2, 1.** Better known, and less even in all directions.
- **Only the two neighbours on either side.** Sharper, and it shows the steps of 8 bits more.
- **Depth in texels.** The number changes with the resolution.
