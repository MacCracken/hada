# 0017 — A cut-out keeps its size when it is known where it is cut

**Status**: Accepted
**Date**: 2026-12-28

## Context

A leaf, a fence or a grate is often drawn without real transparency: the game shows a texel when its opacity reaches a threshold, glTF's `alphaCutoff`, and nothing
otherwise. An average of opacities is right ([ADR 0009](0009-a-mipmap-is-an-exact-average.md)), but thin parts fade in it, drop below the threshold and are gone. A
computed picture of twigs, 256 × 256, shows this much at a threshold of one half:

| Level | 256 | 128 | 64 | 32 | 16 | 8 |
|---|---|---|---|---|---|---|
| An average | 21.1 % | 21.0 % | 19.6 % | 13.0 % | 3.9 % | 1.6 % |
| Kept | 21.1 % | 21.0 % | 21.1 % | 21.0 % | 21.1 % | 20.3 % |
| Kept, and unpacked from BC7 | 21.0 % | 21.1 % | 21.4 % | 21.1 % | 19.9 % | 20.3 % |

## Decision

`--cutoff`, or `cutoff` in a rule, names the threshold. The levels are averaged as before. Then each one's opacity is bent, so that as large a part of its texels is
shown as of the image itself, to the nearest texel. It is the idea of Castaño (2010), who multiplies all opacities by one number.

Here they are not multiplied: the opacity from which on enough texels are shown becomes the threshold, and those below and above it are stretched evenly. So 0 stays 0
and 255 stays 255. Of several that show equally much, the one that changes least is taken.

Nothing else changes, neither the colors nor the first level. Without a cutoff everything is as it was, as a color with real transparency must not be bent.

## Consequences

- **Positive** — It has a definition that can be checked: no other cut through the same level would come nearer. The suite tries every one.
- **Positive** — It is worked out in whole numbers from the finished bytes, so it is the same on every target. For 1024 × 1024 it takes 7 ms,
  and the mipmaps 139 ms (Ryzen 7 5800H at a load of 19, 2026-12-28).
- **Negative** — Where many texels are alike it can't be exact: a level that is of one opacity all over is shown whole or not at all.
- **Negative** — The part of the picture is kept, and not its shape. Two twigs that lie close together can become one.
- **Neutral** — An atlas doesn't know the key. Its images would each need a part of their own, and it has only a few levels.

## Alternatives considered

- **Multiplying**, as in the source. Opacities above 255 are cut off, which makes rims hard, and with a factor below 1 what was solid shines through.
- **Always, with one half as the threshold.** Glass and smoke would become wrong without a word.
- **Marking such images by a kind of their own.** They are colors in every other way, and the number would still have to be named.
