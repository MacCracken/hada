# 0001 — A library and a command of its own, called hada

**Status**: Accepted
**Date**: 2026-12-27

## Context

AGNOS reads images (chitra), handles colors (ranga), compresses for the graphics card and loads the result (mabda) and draws (soorat). Nothing joins these
steps. kiran, the planned frontend for modeling and small games all need the same work done, before a game runs.

## Decision

A repository of its own holds a library and a command. Both are plain Cyrius: no graphics card, no gcc. The name is **hada** (肌, Japanese: skin, the surface
of a thing). The license is GPL-3.0-only, the toolchain cyrius 6.7.24 with mabda 4.5.4, as soorat.

## Consequences

- **Positive** — A game loads finished files and carries none of this code.
- **Positive** — One place knows how each kind of image is to be treated.
- **Negative** — One more repository, and a chain of four libraries to keep in step.
- **Neutral** — A small npm package has the same name. No repository of ours, nothing in the AUR or on PyPI (2026-12-27).

## Alternatives considered

- **In kiran.** Its `PreprocessPipeline` names such steps but does nothing, and the port keeps it so. Games without kiran and the frontend would be left out.
- **In katachi.** It makes shapes.
- **In ranga.** It works on pixels and knows no formats of graphics cards.
- **Other names.** kime (肌理) means texture exactly, and is a Korean input method. tvacha (Sanskrit: skin), mokume (木目, wood grain).
