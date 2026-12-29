# 0018 — Rules start a program only when whoever builds allows it

**Status**: Accepted
**Date**: 2026-12-28, decided by the maintainer

## Context

A computed texture is a program ([ADR 0002](0002-computed-textures-are-programs.md)), and one `hada build` is to make everything. So the rules have to name programs. But a
`hada.cyml` may come from a stranger, with a repository or a pack of textures. Until now building such a folder could do no harm: images are read within limits, and files
stay in their folder. A program can do whatever its user can.

## Decision

`[[texture]]` names a program, its parameters and its files. **`hada build` starts it only with `--programs`.** Without that word a file that names a program is not built at
all: the build stops before it writes anything, and says which program it would have started. `hada check` never starts one.

The library is the one that refuses, and not only the command: `starts` in the plan has to be set by whoever plans. What isn't set starts nothing.

A program is started

- by a path that means one file. A mere name would be looked for among the system's programs, and Windows looks even for `bin/oak.exe` beside `hada.exe` first, so it
  becomes `./bin/oak`;
- without a shell, with words of its own: `build FOLDER --effort E --jobs N --set NAME=NUMBER`. Names are letters, digits, `_` and `-`, and values are numbers, so the rules
  can't put any other word there;
- into a new, empty folder. What it makes is looked at before it goes where the rules say, and has to be one color, one normal and one orm file.

Its three files are one thing: when one is missing, all are made again. Into their checksum ([ADR 0013](0013-told-by-checksum.md)) go the bytes of the program and its
parameters.

## Consequences

- **Positive** — One build makes painted, packed and computed textures, and another number of rings makes only the oak again.
- **Positive** — A stranger's file still does no harm when it is built as always.
- **Negative** — One more word for whoever has such textures. In a script it is written once, and then it holds for every program that the file will ever name.
- **Negative** — A program is another file on each target, so the three maps of a texture are made again when the state goes from Linux to Windows, although they come out the
  same. For images it can still be handed on.
- **Neutral** — hada doesn't compile the program. Who builds a game does that before.
- **Neutral** — What a program reads besides its parameters is not known, and doesn't count as a change.

## Alternatives considered

- **Always starting them**, as `make` does. Nobody expects that of a tool for images, least of all one that is careful with them.
- **Never.** Then a game with a computed texture needs a second command, and something that tells when to run it.
- **Asking once, and remembering the answer.** It needs a place outside of the folder, and a build on a server has nobody to ask.
- **Checksums of the programs in the rules.** Whoever writes the rules writes the checksum too.
