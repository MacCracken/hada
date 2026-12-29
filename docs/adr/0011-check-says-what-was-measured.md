# 0011 — `check` warns by limits that were measured

**Status**: Accepted
**Date**: 2026-12-28

## Context

[ADR 0008](0008-the-kind-decides.md) promises that `hada check` warns when an image looks like another kind. That is a judgement, and so is a seam. A check that warns
too often is soon ignored.

## Decision

A warning needs a measure that keeps the right images far away from the wrong ones. Measured on 2026-12-28 with four photos and cuts of the Kodak suite, a
screenshot of a game, normal maps made from them, and computed images:

| Problem | Measure | Images that have it | Those that don't | Limit |
|---|---|---|---|---|
| `not-normal`, `looks-normal` | texels of unit length, taken as directions | 100 % in normal maps | 0 to 16 % | 90 % |
| `y-down` | how well the slopes across and upwards fit one surface, from −1 to 1 | −0.92 to −0.97 | 0.92 to 0.97 | −0.5 |
| `seam-sides`, `seam-ends` | lines on which the image breaks off at its edge | 45 to 100 % | 0 to 14 %, or as many as inside | 20 %, and 1.5 times as many as anywhere inside |

`looks-normal` also asks that most directions look up. A clear blue sky has the length of a direction, and is none.

The kind is still named by the user. Without one only sizes and edges are checked. Whether an image has to repeat is said with `--repeats`. Since 0.3.0 the rules can
say both, for a whole folder: `hada check hada.toml`.

## Consequences

- **Positive** — A normal map with y pointing down, as many programs write it, is noticed. By eye it is easily missed: bumps only look like dents.
- **Positive** — The limits hold after JPEG compression too. The suite checks every sort of image both ways.
- **Negative** — A seam that is no stronger than an edge inside the image is not found. The other way round, a hard edge that belongs to the texture is called
  a seam when it lies exactly at the border and nowhere else. A flat normal map can't tell where its y points.
- **Neutral** — Packed maps can't be told from colors, so `check` says nothing there, unless they are grey.

## Alternatives considered

- **Naming the likely kind of every image.** For colors and packed maps it would be a guess.
- **Comparing only the two edges.** A tile with its joint at the border would be a false alarm.
