# 0019 — What needs its neighbours gets the heights first

**Status**: Accepted
**Date**: 2026-12-29

## Context

A function describes one texel and knows only its place ([ADR 0002](0002-computed-textures-are-programs.md)). That makes textures simple, and lets several processes share
the work. But much of what makes a surface believable depends on what lies around it: paint is worn off at edges, dirt gathers in corners, and less light reaches a joint.

## Decision

A texture may have a second function, which gives only the height of a texel. `hada_shape` goes through all of them first. When `hada_fill` then asks for each texel, it
already has its `height`, and two numbers that say how it lies among the others:

- `open`, how much of the light of an even sky reaches it. In 16 directions the steepest way up says where the sky begins (Max 1988), and 1 / (1 + s²) of its light comes
  over a slope of s.
- `bend`, the average slope down from it in all directions, brought to −1 up to 1: edges are above 0, corners below, and every plane is exactly 0.

It looks at 14 texels in each direction, nearer together the nearer they are, up to `reach`. That is a part of the texture's width, so a small preview shows the same as the
full size.

**The texel still says everything itself.** hada darkens and wears nothing by itself.

## Consequences

- **Positive** — One rule for edges and corners serves every texture, and nothing is rounded in between: both passes work with the same exact heights.
- **Positive** — It can be checked by formulas. At the foot of a long wall it comes within 0.05 of the exact value, and a slope bends by exactly 0.
- **Positive** — Textures without the second function are what they were, to the byte.
- **Negative** — A pattern that both functions need is computed twice.
- **Negative** — It takes longer than most textures by themselves: 4.2 s for 1024 × 1024 texels on one core of a busy machine, 0.6 s with eight processes (Ryzen 7 5800H,
  2026-12-29).
- **Negative** — It sees only what `shape` gave. A scratch that the texel adds to its height later has bumps, but no worn edge of its own.

## Alternatives considered

- **A second pass over the finished maps.** The colors would be rounded to bytes twice, and every such effect would be a function of hada with settings of its own.
- **Letting a texel ask for the height of any other.** Simple to use, and slow in a way that nobody sees coming.
- **Occlusion that is always worked out from the heights.** A texture without joints would pay for it, and an artist may want another.
