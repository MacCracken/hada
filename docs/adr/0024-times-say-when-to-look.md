# 0024 — A build follows its folder: times say when to look, checksums what to make

**Status**: Accepted
**Date**: 2026-12-29

## Context

An image that is changed while a game runs is to be seen in it (phase 8.3). A build makes only what has changed ([ADR 0013](0013-told-by-checksum.md)), and an engine can start one in
the background ([ADR 0022](0022-the-build-is-one-call.md)). What was missing is when. A build reads every image and every file, so it can't be begun again for every picture, and each
one leaves some memory behind (W7 in the [plan](../development/plan.md#worked-around-to-be-repaired-later)).

An engine could watch the images by itself. But only hada knows which files a build was made from: the rules, images in packs and atlases, programs, and folders in which a new image may
turn up.

## Decision

**`hada_build_follow` builds, and builds again when something has changed.** A window calls it for each picture. It never waits, and says when a build has ended.

- **The time and the size of a file say that it is worth looking.** Of a folder it is the names in it. What is made is still told by checksum. ADR 0013 turned times down because they
  are wrong after a checkout or a copy: here a wrong one costs a build in which everything is the same, and no texture.
- **What a build is made from is noted before the build reads it.** So a change in the meantime is always noticed afterwards.
- **It waits until two looks, a quarter of a second apart, have found the same.** Many programs write an image in several pieces, and half of one is no image.
- **The thread that has built looks as well.** It ends when there is something to build. Where there are no threads, the call itself looks.

## Consequences

- **Positive** — A call takes 2 µs on average with 300 images, and 16 µs at most; under Wine 8 and 58 µs (Ryzen 7 5800H with a load of 12, 2026-12-29).
- **Positive** — From a change to its file it takes 0.4 s on average with a small image. As long as nothing changes, no memory is taken.
- **Negative** — Under Wine a look at 300 files takes 46 ms, and a change 1.5 s on average. It is the reason why a thread looks, and never more than a twentieth of the time.
- **Negative** — A second change to a file within the same moment and with the same size is missed where times are kept in whole seconds, as on AGNOS or FAT.
- **Negative** — A file that is written again and again without a pause holds up all others.

## Alternatives considered

- **Being told by the system** (inotify and its like). Nothing has to be looked at, but it is another call on every system, cyrius has it for Linux alone, and it says nothing on many
  network drives.
- **The time of a folder in place of its names.** When it changes is up to each file system. The names are what counts, and reading them is quick.
- **Stopping a build when something changes meanwhile.** With images that take seconds, one that is saved often would keep all others from being made.
- **Only a function that says whether something has changed.** Every engine would have to find out by itself about files that are half written, and about changes in the meantime.
