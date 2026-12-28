# 0013 — What has changed is told by checksum

**Status**: Accepted
**Date**: 2026-12-28

## Context

BC7 takes seconds for a large texture. A build that makes every file again each time is not run often enough. Something has to say which files are still right.

## Decision

Beside the files lies `hada.state`, with a line for each: a SHA-256 over all that goes into it, and one of the file itself. Into a file go the image's bytes, what
the rules say as far as it matters for this image, and hada's version. A file is left alone when both digests still hold.

What doesn't matter doesn't count: a `depth` for a color, or an `effort` for a PNG, makes nothing again.

A file that no image becomes any more is named as left over. `--prune` takes it away, but only when it is still the very file that hada wrote. A state that makes no
sense, or names a path outside of the folder, counts as none.

The digests come from sigil, in its smallest bundle.

## Consequences

- **Positive** — 306 images take 11.5 s the first time, and 0.04 s when nothing has changed (Ryzen 7 5800H with other work, 2026-12-28).
- **Positive** — It doesn't matter whether a checkout or a copy has changed the times of the files. A damaged or deleted texture is noticed too.
- **Positive** — The state is the same on every target, as the files are ([ADR 0005](0005-same-bytes-on-every-target.md)). It can be handed on together with them.
- **Negative** — Every image and every file is read each time.
- **Negative** — A new version of hada makes everything again, even where nothing would be different.
- **Neutral** — Two files of rules need two folders for their files. Each would take those of the other for left over.

## Alternatives considered

- **Times of files**, as `make` does it. Quicker, and wrong after a checkout, a copy, or a changed rule.
- **A cache of its own for all projects.** It has to be cleaned up, and nobody has asked for it.
