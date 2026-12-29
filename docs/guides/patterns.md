# Patterns

Patterns are what computed textures are made of. Each takes a place (u, v), from 0 to 1 across and down the texture, and repeats after 1 without a seam.

![Noise, layers of noise, grain, rings and bricks; cells, cloth, scratches, planks and tiles](../images/patterns.png)

*From left to right: `hada_noise`, `hada_layers`, `hada_grain`, `hada_rings`, `hada_bricks`, and below them `hada_cells`, `hada_weave`, `hada_scratches`, `hada_planks`,
`hada_tiles`. [examples/patterns.cyr](../../examples/patterns.cyr) draws them.*

| Call | Gives |
|---|---|
| `hada_noise(u, v, across, down, seed)` | soft noise from −1 to 1, with `across` by `down` cells |
| `hada_layers(u, v, across, down, layers, seed)` | `layers` of noise over each other, each with twice the cells and half the strength: clouds, dirt, stone. From −1 to 1 |
| `hada_grain(u, v, lines, down, seed)` | fine fibres or pores running down, `lines` side by side: 0 between them, up to 1 on one |
| `hada_rings(u, v, rings, wander, seed, ring)` | how far the place is through its growth ring, from 0 to 1. They wander by up to `wander` rings. `ring` is the address of a word for the ring's number, or 0 |
| `hada_bricks(u, v, across, rows, joint, &b)` | which brick lies there, in a `HadaBrick`: its `number`, the place on it as `x` and `y`, and `edge`, which is below 0 in the joint |
| `hada_tiles(u, v, across, rows, joint, &b)` | the same without the shift: the joints cross |
| `hada_planks(u, v, across, down, joint, seed, &b)` | a floor of planks that run down, `across` side by side and `down` one behind the other, of different length |
| `hada_cells(u, v, across, down, uneven, seed, &c)` | stones, or the grains of leather: which cell lies there, in a `HadaCell`. `number`, `x` and `y` from its middle, `far` from it, and `edge`, how far the next cell is. `uneven` goes from 0, tiles, to 1 |
| `hada_weave(u, v, across, down, over, under, &t)` | cloth: which thread lies on top, in a `HadaThread`. `number`, `runs` (1 down, 0 across), `side` and `along`, and `height` from 0 at its rim to 1. 1 over 1 is linen, 3 over 1 denim. `across` and `down` count how often the weave repeats, over + under threads each |
| `hada_scratches(u, v, across, long, wide, seed)` | scratches in all directions, `across` by `across` of them: 0 beside them, up to 1 in one. `long` and `wide` are parts of the width |
| `hada_random(n, seed)` | a number from 0 to 1 that is always the same for the same `n`: the shade of brick `n` |
| `hada_smooth(x)` | from 0 to 1 as `x` does, flat at both ends |

## To keep in mind

- **Whole numbers of cells.** That is why nothing breaks off at the border. A place that is moved, turned or stretched before it goes into a pattern has to
  come back to the same place after 1; adding a pattern to `u` or `v` is fine.
- **Another `seed` for each use.** The same seed twice gives the same noise twice, and the eye finds it. `hada_layers` takes `layers` seeds from the given one on.
- **Stretching** is done with the cells: 40 across and 2 down gives long streaks.
- **Lengths are parts of the texture's width**: a joint of 0.01 is a hundredth of it, however many bricks there are.
- **Cost.** A cell of noise takes about 0.1 µs, so five layers over 1024 × 1024 texels take half a second on one core. `hada_cells` takes about seven times as long as one
  noise, and `hada_scratches` with short scratches about as long as `hada_cells`. The others are quick.
