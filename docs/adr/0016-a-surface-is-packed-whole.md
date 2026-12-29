# 0016 — A surface is packed whole or not at all

**Status**: Accepted
**Date**: 2026-12-28

## Context

Roughness, metalness and occlusion come as an image each, and go into one file. `hada pack` does it for one surface. A game has many, and their images are told by
their names: `steel-rough.png`, `steel-metal.png`. Not every surface has all of them, and sometimes one is missing by mistake.

## Decision

A `[[pack]]` in the rules names its file and its images by patterns with one `*`, which stands for the surface. A pattern without `/` looks at the name alone, and the
folder goes along with the surface, as in `match`. Without a `*` the folder alone is the surface.

**A pack takes a surface when all images that it names are there.** Packs are tried from the first to the last, and an image goes into one of them. What is left and
still has a name of a pack is an error, which names the image that is missing. It is found before anything is written.

So a surface with fewer maps needs a pack of its own that says so.

A pack that fits no image at all is an error too. One that only finds nothing to do, as an earlier one took everything, is none.

## Consequences

- **Positive** — A lost image can't turn steel into plastic without a word, unless a later pack says that such a surface is right.
- **Positive** — One pack serves every surface, and a new one needs no change.
- **Negative** — A second pack without metalness also takes steel whose metalness is missing. Its `metal` image would then be missed by nobody. Whoever needs to be
  sure gives such surfaces other names.
- **Neutral** — Atlases come first, as they always did, and take their images away from packs.

## Alternatives considered

- **A missing map takes its usual number.** The most likely mistake would go unnoticed.
- **A number for the case that an image is missing**, beside its name. It says the same as a second pack, in a form that only this key would have.
- **A list of surfaces.** Every new one would have to be added by hand.
