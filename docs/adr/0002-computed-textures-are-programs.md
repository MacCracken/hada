# 0002 — A computed texture is a program with parameters

**Status**: Accepted
**Date**: 2026-12-27

## Context

Wood, stone and metal can be computed instead of painted. Such a texture has numbers to turn, repeats without a seam, and gives its color, bumps and roughness
together. Other tools describe it as a graph of nodes, edited in a window.

## Decision

It is a Cyrius program that includes the library and gets its commands from it, as a model of katachi does: `params` and `build`.

Settled with the first one, oak, on 2026-12-28: a function describes **one texel** and gives all maps together, as light and as numbers. Nothing is rounded before
the maps are written, so the normal map comes from exact heights. `size` and `seed` are parameters of every texture. There is a third command, `check`, which looks
for seams.

## Consequences

- **Positive** — One way of working for shapes and surfaces. Text can be compared, reviewed and changed by one number.
- **Negative** — No preview while turning a number, until the frontend has one.
- **Positive** — Texels don't know each other, so several processes share the work and the bytes stay the same.
- **Negative** — A texel can't look at its neighbours. What needs them, such as blur or worn edges, has to come from a pattern. Since 0.4.0 it can know how it lies
  among them ([ADR 0019](0019-heights-first.md)).
- **Neutral** — A graph of nodes can come later as a second way in, and write such a program. Decided on 2026-12-29: it is a list of steps
  ([ADR 0023](0023-programs-and-lists.md)).

## Alternatives considered

- **A graph of nodes from the start.** It needs a window first.
- **Fixed textures with settings.** Quick to begin, and never the one that is needed.
