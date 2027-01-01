# 0027 — Files stay in the folder of the rules unless whoever builds allows more

**Status**: Accepted
**Date**: 2026-12-31, decided by the maintainer

## Context

A `hada.cyml` may come from a stranger, and [ADR 0018](0018-programs-start-only-when-allowed.md) says that building it does no harm as long as nobody allows its programs: images are
read within limits, and files stay in their folder. The [audit](../audit/2026-12-31-audit.md) for 0.8.0 tried that, and the second half wasn't true. The names of atlases, packs and
textures can't lead out of the folder for the files. That folder itself could lie anywhere:

- `to = "../home/project"` with an atlas called `package` and an image called `main` replaced the `package.json` and the `main.cyr` of another project, without a word;
- a link in the repository did the same: `made/sub` that leads to somebody's documents has every image of `art/sub` replace the document of that name;
- `--prune` followed such a link too, and took a file away when the repository's `hada.state` had its right checksum.

On the other side there are projects that want it: one that keeps its images in one repository and its textures in another, or has its `build` folder on another disk by a link.

## Decision

**`hada build` writes only to the folder of the rules and below it, and through no link. With `--outside` it writes wherever the rules say.** Without that word it stops before it writes
anything, and names the folder or the link:

```
hada: ../home/project: the files would leave the folder of the rules, or go through a link: --outside allows it
```

The library is the one that refuses: `outside` in the plan and in a `HadaBuild` has to be set by whoever builds, as `programs` has to be.

- **Every link counts**, also one that leads to a folder further in. Where it leads can change between the look and the writing, and a rule with one case fewer is easier to explain.
- The folder of the rules itself may be reached by a link: whoever types its path has chosen it.
- `--prune` leaves a file alone that lies behind a link.
- **Images may come from anywhere**, `from = "../art"` or a link to a picture. They are only read, and what comes of them stays in the folder.
- `hada check` writes nothing, so it asks for nothing.

## Consequences

- **Positive** — What ADR 0018 promised is true: a stranger's folder can be built as always, and nothing outside of it changes. A fuzzer with such folders holds that in the gate.
- **Negative** — A project whose files go to `../somewhere`, or whose folder for them is a link, has to add one word once. It is told which.
- **Negative** — In a script the word is written once and then holds for whatever the rules will say. That is the same as with `--programs`.
- **Neutral** — A link to one folder further in needs the word as well.

## Alternatives considered

- **Any folder, but no file is replaced that hada hasn't made.** New files could still appear anywhere, such as a `.cyr` that a program includes. And after `hada.state` is lost, every old file
  would have to be deleted by hand first.
- **Nothing but a line in the guide**, that rules are to be trusted as a Makefile is. ADR 0018 went the other way for programs, and half of a promise is none.
- **One word for both**, `--trust`. Programs and folders are two questions, and most who need the one don't need the other.
