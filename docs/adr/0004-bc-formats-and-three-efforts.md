# 0004 — BC formats, at three levels of effort

**Status**: Accepted
**Date**: 2026-12-27, the efforts settled on 2026-12-28

## Context

mabda compresses to BC1, BC3, BC4, BC5 and BC7 on the CPU. Its BC7 tries every mode of each block, about 26,000 texels a second on one core: ten seconds for
512 × 512, minutes for a large texture. Where does the quality come from? Measured with 256 × 256 texels of three photos of the Kodak image suite and a
screenshot of a game, on one core of a Ryzen 7 5800H:

| | Time | kodim05 | kodim13 | kodim23 | Screenshot |
|---|---|---|---|---|---|
| BC7, every mode | 2.3 to 2.6 s | 41.3 dB | 41.9 dB | 45.8 dB | 45.9 dB |
| Modes 6, 5 and 4, and mode 1 with its two best partitions **where a block is still off by a mean square of 4** | 0.35 to 0.53 s | 40.6 dB | 41.5 dB | 45.0 dB | 45.1 dB |
| The same for every block | 0.76 to 0.79 s | 40.7 dB | 41.5 dB | 45.3 dB | 45.3 dB |
| Mode 6 alone | 0.17 s | 37.7 dB | 40.6 dB | 42.7 dB | 40.3 dB |
| BC1 | below 0.01 s | 31.5 dB | 32.0 dB | 37.7 dB | 36.7 dB |

## Decision

BC7 for colors, BC5 for normals, BC4 for one channel. Three efforts:

- **draft** takes BC1 for colors, or BC3 with transparency
- **normal**, the default, takes the second row of the table. Blocks with transparency take mode 7 in place of mode 1
- **best** takes every mode

A large image is shared out over several processes, which doesn't change its bytes. The file says which effort made it.

## Consequences

- **Positive** — Normal is five to seven times faster than best, and 0.4 to 0.8 dB behind it.
- **Positive** — Eight processes write a photo of 768 × 512 with all its mipmaps in 0.7 s, or in 4.9 s at best effort.
- **Negative** — The few modes are not in mabda's public calls. `src/bc7.cyr` reaches into mabda 4.5.4 until they are
  ([request T1](../development/plan.md#5-requests-to-other-projects)). The version is pinned, and a suite holds the quality.
- **Neutral** — A texture made as a draft and one made as best are different files.

## Alternatives considered

- **ASTC and ETC2**, for phones. Nothing in AGNOS writes them.
- **A compressor of our own.** mabda's is checked against the hardware; the gap is its search, not its output.
- **Compressing on the graphics card.** Fast, but then a build machine needs one, and the bytes differ between cards.
