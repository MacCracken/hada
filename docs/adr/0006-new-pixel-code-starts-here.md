# 0006 — New pixel code starts here and moves to ranga when a second project needs it

**Status**: Accepted
**Date**: 2026-12-27

## Context

ranga owns pixels and colors. What hada needs is partly missing there: averaging for mipmaps, normals from heights, several maps packed into one, atlases.

## Decision

hada uses what ranga has and doesn't write it again. What is new is written here, and moves to ranga when a second project needs it. katachi keeps the same rule
towards hisab.

## Consequences

- **Positive** — The code can change freely while it is young.
- **Negative** — A later move is work, and changes names.

## Alternatives considered

- **Everything in ranga from the start.** Slower for all its users, and it would fix an interface before anyone has used it.
