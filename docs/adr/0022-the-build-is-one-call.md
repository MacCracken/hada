# 0022 — The build is one call, in place or in the background

**Status**: Accepted
**Date**: 2026-12-29

## Context

The library read rules, planned, and did single jobs. The loop around them was in the command: small images side by side, noting now and then what is done, files that are left
over, and what is counted. A window or an engine that builds a folder would have had to write it again, with the same mistakes to make. It also has to go on drawing, say how far the
build is, and let its user end it.

## Decision

**`HadaBuild` is a build**: its settings, and afterwards what came of it. `hada_build` does all of it and comes back when it is done. The command is this call and what it
prints about it. Whoever wants to know of every file gives it a function, `tell`.

**For a window there is `hada_build_start`**, which does the same in a thread. `hada_build_busy` never waits and brings `done` and `count` up to date, and `hada_build_stop` asks
it to end.

**A build can be stopped between two images and in the middle of one.** A number is set that is looked at before every row of blocks. Processes that help see it in the memory
that they share. Files are written whole or not at all, so the one in the middle stays as it was, and what was made until then is noted and isn't made again.

A job that fails is no error of the build. `failed` counts them, and the plan has the reason for each.

## Consequences

- **Positive** — The command, a window and an engine build in the same way, and the same tests hold for all.
- **Positive** — Stopping takes a quarter of a second to a second on average, and 1.5 s at most, with images from 1024 × 1024 to 4096 × 4096 (Ryzen 7 5800H with a load of 33,
  2026-12-29).
- **Negative** — Only one thing can be compressed at a time in a program, as mabda keeps its state in globals ([note 002](../architecture/002-bc7-keeps-state-in-globals.md)). While
  a build runs, the window must not compress anything itself. It can make textures.
- **Negative** — A program that makes a texture is waited for. Cyrius can't end one that it feeds (T6 in the [plan](../development/plan.md#5-requests-to-other-projects)).
- **Negative** — About 0.2 kB for each image stay behind after every build until the program ends, since listing a folder takes memory that Cyrius never frees (W7 there). With 300
  images that is 6 MB after 100 builds.

## Alternatives considered
  (Since 0.8.0 nothing of hada's does.)
- **A call that does the next job**, to be called again and again. One large image takes seconds, and the window would stand still for them.
- **Only the call that comes back when all is done.** Every window would start its own thread, and find out for itself which numbers it may read in the meantime.
- **Ending the processes that help** by force. One of them may be writing a file, and would leave a part of it behind.
