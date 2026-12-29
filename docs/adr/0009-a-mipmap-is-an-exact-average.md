# 0009 — A mipmap is the exact average of the one before it

**Status**: Accepted
**Date**: 2026-12-27

## Context

There are many ways to make an image smaller. They differ in sharpness, in what happens at the edges, and in how they treat odd sizes and transparency.
Small differences add up over ten levels: rounding each level to bytes before the next one shifts dark colors, and dropping the last column of an odd image
moves the picture.

## Decision

A texel of a level is the average of the area it covers in the level before. With an odd side it covers two texels and a part of a third, and each counts by
its part. Colors are averaged as light and weighted by opacity; where all of the area is transparent, all colors count alike. Directions are averaged as vectors and
made unit length again as they are written, or point straight up where they cancel each other out. All other kinds are averaged as the numbers they are
([ADR 0008](0008-the-kind-decides.md)). Each level is made from the exact
numbers of the one before, and rounded once, to the nearest byte.

The image goes through row by row. Each level keeps two rows of its own, so that even 8192 × 8192 texels need little memory besides the result.

## Consequences

- **Positive** — The result has a definition, so it can be checked: 507,852 bytes of 912 random images agreed with a calculation in exact fractions. Two of
  them were exact ties, which it rounds the other way.
- **Positive** — Cut-out textures get no dark edges, and brightness stays the same on every level.
- **Negative** — An average is softer than sharpening filters such as Kaiser's or Lanczos's. Textures seen from far away look a little calmer.
- **Neutral** — A cut-out leaf still gets thinner from level to level, as its opacity is averaged. Keeping its area takes the threshold at
  which the game cuts it (glTF's `alphaCutoff`), and the kind doesn't know that. It can become an option when a texture needs it. Since 0.3.0 it is one
  ([ADR 0017](0017-a-cut-out-keeps-its-size.md)).

## Alternatives considered

- **A sharpening filter.** It makes halos around hard edges, needs a rule for the borders, and differs from what graphics cards do themselves. It can be added
  as a choice.
- **Each level from the image itself.** The same for sizes that are powers of two, and much slower.
- **Refusing odd sizes.** They are allowed in every format hada writes.
