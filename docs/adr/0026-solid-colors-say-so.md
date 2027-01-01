# 0026 — A file of solid colors says so

**Status**: Accepted
**Date**: 2026-12-31

## Context

An engine draws glass and leaves in another way than a wall: later, sorted from far to near, and mixed with what is behind. So it has to know of each picture whether one can see
through it. kiran looks for a pixel whose opacity is below 255.

A KTX2 file in BC7 or BC3 doesn't tell. Its format has room for opacity either way. Unpacking doesn't tell either: BC7 stores the opacity of a solid picture as 254 in some blocks.
That was so for 1 to 30 % of the texels in two images that were tried, at every effort.

## Decision

**hada writes `KTXswizzle` with the value `rgb1` into a file of colors whose image is opaque everywhere.** It is a key of the KTX 2.0 specification, and says that opacity is to be
taken as 1. The maintainer chose it on 2026-12-31. A file of colors without the key may have places that one can see through. Files of other kinds don't have it: they have no
opacity ([ADR 0008](0008-the-kind-decides.md)).

## Consequences

- **Positive** — An engine reads one key, and needs no graphics card and no unpacking for it.
- **Positive** — Khronos's validator accepts it without a warning, and mabda loads the files as before.
- **Negative** — The files of opaque colors change, by 20 bytes more before the blocks. Games build them again, as with every new version.
- **Neutral** — A file from 0.5.1 or earlier has no mark. An engine that takes it for one to see through draws it right, and a little slower.

## Alternatives considered

- **Unpacking the file when it is loaded.** 66 ms for 1024 × 1024 at every start, and the answer would often be wrong, as above.
- **Saying it in the level.** Whoever forgets it gets solid glass.
- **Marking the other files**, those that one can see through. There is no key for it in the specification, and one of hada's own means nothing to other programs.
