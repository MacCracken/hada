# 0021 — Maps follow a slider: small first, made by threads

**Status**: Accepted
**Date**: 2026-12-29

## Context

The surface on a model has to follow while a slider moves ([ADR 0020](0020-a-texture-inside-another-program.md)). At 256 × 256 texels the oak takes 14 to 30 ms, at 1024 × 1024
it takes 0.2 to 0.4 s, and a window draws every 16 ms. If it waited for the maps, it would stand still.

Until now several processes shared the work, because mabda's BC7 allows no threads ([note 002](../architecture/002-bc7-keeps-state-in-globals.md)). Windows has no such processes, so
one core did everything there. But computing texels doesn't touch mabda.

## Decision

**A window calls `hada_texture_follow` for each picture.** It never waits for maps. It says whether there is something new, and decides what is made next:

- After a change, maps of at most `small` texels across, 256 unless told otherwise.
- Once those are there and nothing has changed since, maps at full size.
- **A change stops large maps, and never small ones.** If every step of the slider stopped them, nothing would be seen until it rests.

There is no time to set: "it rests" means that the parameters are still those of the maps that are shown.

**Threads compute the texels**, here and in the texture's own commands. Making a texture has its own copy of the parameters, so the slider can move on. To stop it, a number
is set that every thread looks at after 64 texels. Files are still compressed by processes.

## Consequences

- **Positive** — While the oak's slider moves, there are new maps in every second picture. A call takes 0.03 to 0.25 ms on average, and at most 1 to 3 ms, when it stops large ones
  (Ryzen 7 5800H with other work, 2026-12-29). Under Wine it is much the same.
- **Positive** — On Windows textures are made on several cores, about six times as fast: the texels of the oak at 1024 × 1024 take 0.28 s instead of 1.83 s, under Wine. On Linux it takes as long as before.
- **Positive** — The same bytes, whoever made them.
- **Negative** — The functions of a texture must not write to global variables. The guide said before that they must not remember anything. In a process of its own that did no
  harm, now it may.
- **Negative** — The large maps are begun in every short pause, and thrown away when the slider moves on. That costs work, but no time that anyone waits.
- **Neutral** — The names still say `processes`. What they are to be called is decided in phase 11.3.

## Alternatives considered

- **A process in the background.** The program would need shared memory for the maps, Windows would be left out, and starting one costs more the more memory the window has.
- **Making a few rows in each picture.** It needs no threads, and then one core has to do it all, in the time that the window needs for drawing.
- **A pause of a fifth of a second before the large maps.** They would come later for nobody's good, as they can be stopped at any time.
- **Only the parts**: begin, ask, stop. Every window would have to find out by itself that small maps must not be stopped.
