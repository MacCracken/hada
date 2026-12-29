# 0012 — A folder is made by rules that lie one over the other

**Status**: Accepted
**Date**: 2026-12-28

## Context

A game has hundreds of images, and each needs a kind ([ADR 0008](0008-the-kind-decides.md)). Most follow from the name or the folder: `*-normal.png`, `ui/`. A few
are exceptions.

## Decision

A file in CYML or TOML, `hada.cyml` unless told otherwise, names the folder of the images, the folder for the files, and a list of rules. Up to 0.5.0 it was TOML
alone. A rule says which images it is for and what holds for them. **Every rule that matches counts, from the first to the last, and a later one replaces only what
it names.** So a general rule comes first, and an exception says only what is different.

A pattern without `/` looks at the name alone, wherever the image lies. One with `/` looks at the whole path, and one that ends in `/` means a folder and all
below it.

A key that doesn't exist is an error. So is an image that no rule gives a kind. Everything of that sort is found before the first file is written, and then none
is.

`size` halves an image until no side is longer. The smaller levels are there anyway, and they are exact.

## Consequences

- **Positive** — One command makes all textures of a game, and one file says how.
- **Positive** — A slip of the pen, such as `kidn`, can't turn a normal map into a color.
- **Negative** — A new image with an unusual name stops the build until a rule covers it. `match = "*"` with `kind = "color"` as the first rule avoids that, and is
  then a decision that stands in the file.
- **Neutral** — An image becomes one file. Maps that are to be packed need `hada pack`, or a program. Since 0.3.0 a `[[pack]]` does it
  ([ADR 0016](0016-a-surface-is-packed-whole.md)).

## Alternatives considered

- **Only the first rule that matches.** Then every exception repeats all of the general rule.
- **A small file beside each image.** Hundreds of files that say the same.
- **Sizes that are no halves.** They need a second way of making an image smaller, and most would not be multiples of 4.
