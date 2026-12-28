# 0004 — BC formats, at three levels of effort

**Status**: Accepted
**Date**: 2026-12-27

## Context

mabda compresses to BC1, BC3, BC4, BC5 and BC7 on the CPU. Its BC7 tries every mode and takes 10 to 12 seconds for 512 × 512 texels, minutes for a large
texture. Measured at 256 × 256 on one core of a busy Ryzen 7 5800H:

| BC7 | Time | Computed oak | Screenshot of a game | Noise |
|---|---|---|---|---|
| every mode | 4.0 to 4.8 s | 53.5 dB | 46.0 dB | 18.1 dB |
| modes 6, 5, 4 and the two best partitions of mode 1 | 1.0 to 1.3 s | 52.8 dB | 45.4 dB | 16.7 dB |
| mode 6 alone | 0.2 to 0.3 s | 52.7 dB | 40.3 dB | 14.0 dB |

## Decision

BC7 for colors, BC5 for normals, BC4 for one channel. Three efforts: **draft** takes BC1 for colors, **normal** the few modes of BC7 that matter most, **best**
all of them. Normal is the default. A large image is shared out over several processes.

## Consequences

- **Positive** — Four times faster than every mode, for half a decibel on the screenshot. Eight processes bring another factor of four to five.
- **Negative** — The few modes are not in mabda's public calls. Until they are ([request T1](../development/plan.md#5-requests-to-other-projects)),
  hada would have to use internal ones or stay with every mode.
- **Neutral** — A texture made as a draft and one made as best are different files. The file says which.

## Alternatives considered

- **ASTC and ETC2**, for phones. Nothing in AGNOS writes them.
- **A compressor of our own.** mabda's is checked against the hardware; the gap is its search, not its output.
- **Compressing on the graphics card.** Fast, but then a build machine needs one, and the bytes differ between cards.
