# Patterns

Patterns are what computed textures are made of. Each takes a place (u, v), from 0 to 1 across and down the texture, and repeats after 1 without a seam.

![Noise, layers of noise, grain, rings and bricks](../images/patterns.png)

*From left to right: `hada_noise`, `hada_layers`, `hada_grain`, `hada_rings`, `hada_bricks`. [examples/patterns.cyr](../../examples/patterns.cyr) draws them.*

| Call | Gives |
|---|---|
| `hada_noise(u, v, across, down, seed)` | soft noise from −1 to 1, with `across` by `down` cells |
| `hada_layers(u, v, across, down, layers, seed)` | `layers` of noise over each other, each with twice the cells and half the strength: clouds, dirt, stone. From −1 to 1 |
| `hada_grain(u, v, lines, down, seed)` | fine fibres or pores running down, `lines` side by side: 0 between them, up to 1 on one |
| `hada_rings(u, v, rings, wander, seed, ring)` | how far the place is through its growth ring, from 0 to 1. They wander by up to `wander` rings. `ring` is the address of a word for the ring's number, or 0 |
| `hada_bricks(u, v, across, rows, joint, &b)` | which brick lies there, in a `HadaBrick`: its `number`, the place on it as `x` and `y`, and `edge`, which is below 0 in the joint |
| `hada_random(n, seed)` | a number from 0 to 1 that is always the same for the same `n`: the shade of brick `n` |
| `hada_smooth(x)` | from 0 to 1 as `x` does, flat at both ends |

## To keep in mind

- **Whole numbers of cells.** That is why nothing breaks off at the border. A place that is moved, turned or stretched before it goes into a pattern has to
  come back to the same place after 1; adding a pattern to `u` or `v` is fine.
- **Another `seed` for each use.** The same seed twice gives the same noise twice, and the eye finds it. `hada_layers` takes `layers` seeds from the given one on.
- **Stretching** is done with the cells: 40 across and 2 down gives long streaks.
- **Cost.** A cell of noise takes about 0.1 µs, so five layers over 1024 × 1024 texels take half a second on one core.
