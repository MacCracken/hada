# 0020 — A texture is built into the program that shows it

**Status**: Accepted
**Date**: 2026-12-29

## Context

A computed texture is a program ([ADR 0002](0002-computed-textures-are-programs.md)). The frontend wants a slider for each of its parameters and the surface on the model,
without files and without a command line. Two textures couldn't be in one program: both have functions called `declare` and `build`, and each ends by running its
commands.

## Decision

**A texture's file can be included by another program.** It is `private`, has one public function that is named after it, such as `oak_texture`, and leaves out its commands
when the program defines `HADA_NO_COMMANDS`. It stays one file and a program of its own.

**`HadaTexture` holds what such a program needs**: the parameters, to be read and changed one by one, and the three maps as they were last made. `hada_texture_make` replaces
them all, or none when something fails. The texture's own commands go through the same calls, so there is only one way to make one.

A parameter that is read without having been declared is an error of that one time, not of the texture: with other values it may not be read at all.

## Consequences

- **Positive** — The same bytes in memory as in the file. katachi's stool with maps from memory is the same `.glb` as with the files (tried with katachi 0.1.2, 2026-12-29).
- **Positive** — What was written for the command line works in a window, with three more lines.
- **Positive** — A wrong value never leaves the window without a picture.
- **Negative** — While a texture is made, its old maps take memory too.
- **Negative** — A new texture needs a new build of the program that shows it. Whether a window can do without is part of the decision in phase 7.4.
- **Negative** — Cyrius knows no private records, so their names have to differ.
- **Neutral** — Files from before work as they are. Only to be included by others do they need the three lines.

## Alternatives considered

- **The window starts the texture's program** and gets the maps through a file or a pipe. It would serve textures that were built later, and needs a protocol, a start for
  every step of a slider, and permission to start programs ([ADR 0018](0018-programs-start-only-when-allowed.md)). 7.4 may still come to it.
- **Two files for each texture**, its functions and its program. Twice the files, and nobody would split their own.
- **Only the parts**: a list of parameters, a material, and the call that fills it. They were there already. Every window would have had to add `size` and `seed`, find
  out which error counts, and keep the last good maps.
