# 0025 — An engine asks in its own words, and its format is a wish

**Status**: Accepted
**Date**: 2026-12-31

## Context

kiran has a list of steps by which a game prepares its files. Two of them are for textures, `CompressTexture` with a format and a quality from 0 to 100, and `GenerateMipmaps`,
and both only write a line into a log (phase 8.1). hada has to do them. Its own words are others: three efforts, five kinds, and a format that is refused when it doesn't suit
([ADR 0008](0008-the-kind-decides.md)).

One list holds for all textures of a game. It doesn't say what each picture is.

## Decision

**`hada_convert` turns the bytes of an image into those of a KTX2 file, and `hada_how_asked` turns an engine's words into hada's.** The maintainer chose the first three on
2026-12-31.

- **A quality below 50 is a draft, from 50 on normal, and from 95 on best.** 80 and 90, which kiran's own examples have, are normal.
- **A format that can't hold a picture gives way to the one that suits it.** A leaf gets BC3 in place of BC1, a normal map BC5, a single number BC4. What came of it is said. The
  command and the rules refuse as before: they name each picture, and there a wrong format is a slip.
- **Without `CompressTexture` the file is compressed all the same**, with normal effort. Without `GenerateMipmaps` it holds the picture alone.
- **The caller says what a picture is.** ADR 0008 holds here too: nothing is guessed from a name.

## Consequences

- **Positive** — A game can do both steps today, with kiran 2.0.0 as it is. The gate tries the program of the [guide](../guides/in-an-engine.md) on three targets.
- **Positive** — One list with `bc1` or `bc7` works for a game with normal maps and leaves.
- **Negative** — 94 and 95 differ by about ten times the work. Nobody sees that in a list.
- **Negative** — The same format word is a wish in one place and an order in another.
- **Neutral** — kiran needs a way to say what each picture is, before it can do the steps by itself. That is its own decision, see the
  [request](../development/requests/kiran-2.0.0.md).

## Alternatives considered

- **Equal thirds of the quality.** 80 would be best effort: 100 pictures of 1024 × 1024 take 14 minutes in place of 1.5, for a difference that is hard to see.
- **Best only at 100.** Nobody gets it by accident, but nobody would think of it either.
- **A quality that sets how long BC7 tries**, without steps. hada's efforts are measured and have limits in the gate ([ADR 0004](0004-bc-formats-and-three-efforts.md)); a hundred of
  them couldn't be.
- **Refusing a format that doesn't fit.** A list with `bc1` would be of no use for any game with normal maps.
- **An uncompressed file when nobody asked for compression.** It has the exact pixels, and four times the size on the graphics card: 5.6 MB in place of 1.4 for 1024 × 1024. It would
  be one more format for a list that hardly anyone writes.
