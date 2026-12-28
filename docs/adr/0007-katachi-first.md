# 0007 — katachi is the first user

**Status**: Accepted
**Date**: 2026-12-27

## Context

AGNOS starts no library without a user. kiran's port has to come first, and the frontend has not begun.

## Decision

The first release is done when the stool of katachi is made of oak that hada computed, and `katachi-view` shows it. That is phase 5.3 of
[katachi's roadmap](https://github.com/MacCracken/katachi/blob/main/docs/development/roadmap.md).

## Consequences

- **Positive** — The result is a picture, and an existing gate judges it.
- **Negative** — It proves the way over PNG. The KTX2 file is proven by Khronos's validator and mabda's loader, not by a game.
- **Negative** — soorat takes only a color map on models that don't move, so bumps and roughness wait for it.

**Done on 2026-12-28.** The stool's `.glb` holds the color, the normals, and occlusion with roughness and metalness, and Khronos's validator accepts it. Drawing it
brought up a mistake in `katachi-view`, which stretched a texture's edge instead of repeating it. No test of hada could have shown that.

## Alternatives considered

- **kiran.** The natural user, after its port.
- **cyrius-mine-cart.** Its texture is painted by its own code and has to fit rules of the AGNOS kernel. A later release can write such a table.
