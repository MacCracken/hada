# Writing a texture

A computed texture is a Cyrius program with three functions. `declare` names its parameters, `build` reads them, and `texel` says what is at one place. `hada_main`
does the rest. [examples/oak.cyr](../../examples/oak.cyr) is a complete one.

```sh
cyrius build examples/oak.cyr build/oak
build/oak params                                  # the parameters, or as JSON with --json
build/oak check                                   # do all its maps repeat without a seam?
build/oak build out/ --set rings=20               # oak-color.ktx2, oak-normal.ktx2, oak-orm.ktx2
build/oak build out/ --png --set size=512         # the same as PNG, for glTF
```

![Oak](../images/oak.png)

## The three functions

```cyrius
include "src/lib.cyr"

struct Wall { rows; joint: f64; seed; }

fn declare(p: *HadaParams) {
    hada_whole(p, "rows", 8, 2, 40, "how many rows of bricks");
    hada_number(p, "joint", 0.02, 0.0, 0.1, "how wide the joints are, as a part of the width");
    return 0;
}

fn texel(t: *HadaTexel, w: *Wall) {
    var b: HadaBrick;
    hada_bricks(t.u, t.v, 3, w.rows, w.joint, &b);
    var dirt: f64 = hada_layers(t.u, t.v, 6, 6, 5, w.seed);
    var brick: f64 = hada_smooth(b.edge / 0.008);                # 0 in the joint, 1 on the brick
    hada_paint(t, 0xB9B2A6);
    hada_blend(t, 0x9A4A32, brick);
    hada_shade(t, 1.0 + 0.3 * dirt + 0.4 * brick * (hada_random(b.number, w.seed) - 0.5));
    t.height = 0.8 * brick + 0.2 * dirt;
    t.roughness = 0.9 - 0.15 * brick;
    t.occlusion = 0.6 + 0.4 * brick;
    return 0;
}

fn build(m: *HadaMaterial, p: *HadaParams) {
    var w: Wall;
    w.rows = hada_param_whole(p, "rows");
    w.joint = hada_param(p, "joint");
    w.seed = m.seed;
    m.depth = 0.01;
    return hada_fill(m, &texel, &w);
}

var r = hada_main("wall", &declare, &build);
sys_exit_group(r);
```

Two parameters are always there: `size`, the width and height in texels, 1024 unless told otherwise, and `seed`, which `build` finds in `m.seed`.

## A texel

It gets the place, `t.u` across and `t.v` down, from 0 to 1. What it doesn't set stays grey, flat, rough, open, and no metal.

| Field | Is |
|---|---|
| `t.red`, `t.green`, `t.blue` | the color as light, from 0 to 1. The three calls below spare you thinking about that |
| `t.height` | how high it lies: 1 is `m.depth` above 0, as a part of the texture's width |
| `t.roughness`, `t.metalness` | as in glTF, from 0 to 1 |
| `t.occlusion` | how open it is to the light around: 1 for a surface, less in a joint or a pore |

| Call | Does |
|---|---|
| `hada_paint(t, 0xRRGGBB)` | gives it that color, in sRGB as everywhere |
| `hada_blend(t, 0xRRGGBB, part)` | moves it towards that color: 0 not at all, 1 all the way |
| `hada_shade(t, times)` | makes it lighter or darker |

What there is to compute with is in [Patterns](patterns.md).

## To keep in mind

- **A texel knows only its own place.** They are computed in any order and by several processes, so nothing can be remembered from one to the next. What all of
  them need goes into the record that `build` passes on.
- **Give the bumps through `t.height`.** The normal map comes from the numbers themselves, never rounded to bytes, so gentle slopes have no steps.
- **Let the maps belong together.** A pore is dark, deep, rough and less open to the light. That is what makes a surface believable, and why all maps come from
  one function.
- **Darker is not only less light.** `hada_shade` keeps the hue, and beside warm colors that looks grey. Blend towards a darker, warmer color.
- **`check` it** after every change to a pattern. It finds a seam in any of the three maps.
- **Let the build make it.** With a [`[[texture]]`](a-whole-folder.md#computed-textures) in `hada.toml` it is made together with the painted ones, whenever it has
  changed.
- **Look at drafts.** `--png --set size=512` takes a third of a second for the oak. In `.ktx2` a draft is fast for colors, and no faster for the normal map: BC5
  knows no efforts.
