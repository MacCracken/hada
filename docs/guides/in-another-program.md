# A texture in another program

A window with a slider for each parameter, or a game that makes its surfaces when it starts, needs a texture without a command line and without files. It includes the
texture, asks for its parameters and gets the maps in memory. The bytes are the same that the texture's own program writes.

```cyrius
#define HADA_NO_COMMANDS
include "src/lib.cyr"
include "examples/oak.cyr"

fn main(): i64 {
    alloc_init();
    var t: HadaTexture;
    var bad = oak_texture(&t);
    if (bad != HADA_ERR_NONE) { println(hada_error_text(bad)); return 1; }

    # What there is to turn.
    var p: *HadaParams = hada_texture_params(&t);
    for (var i = 0; i < p.count; i = i + 1) {
        var a: *HadaParam = hada_param_about(p, i);              # also a.low, a.high, a.initial, a.whole and a.help
        println(a.name);
    }

    # Turn it, and make it.
    hada_param_set(p, "size", 512.0);
    hada_param_set(p, "rings", 22.0);
    bad = hada_texture_make(&t);
    if (bad == HADA_ERR_NONE) {
        var color: *HadaImage = hada_texture_map(&t, HADA_COLOR);        # color.pixels: rows of RGBA from the top
        var file: HadaBytes;
        hada_bytes_init(&file);
        bad = hada_png(color, &file);                            # file.size bytes at file.data
        if (bad == HADA_ERR_NONE) { bad = hada_save(&file, "oak-color.png"); }
        hada_bytes_drop(&file);
    }
    if (bad != HADA_ERR_NONE) { println(hada_error_text(bad)); }
    hada_texture_drop(&t);
    return bad != HADA_ERR_NONE;
}

var r = main();
sys_exit_group(r);
```

In a project that has hada from its `cyrius.cyml`, leave out the line with `src/lib.cyr`, here and in the texture.

## While a slider moves

`hada_texture_make` comes back when the maps are there. A window can't wait that long. It calls `hada_texture_follow` for each picture that it draws instead:

```cyrius
fn picture(t: *HadaTexture): i64 {
    if (hada_texture_follow(t) == 0) { return 0; }               # nothing new
    if (t.error != HADA_ERR_NONE) { println(hada_error_text(t.error)); return 0; }
    var color: *HadaImage = hada_texture_map(t, HADA_COLOR);     # give it to the graphics card, with the other two
    return color.width;
}
```

Other threads make the maps in the meantime. After a change with `hada_param_set` there are small ones first, 256 texels wide. Once those are there and the slider hasn't moved
on, those at full size follow. If it does move, the large ones are stopped. For the oak that is a new surface in every second picture, and the full size a third of a second after
the slider rests.

- **`t.small`** is how wide the small ones are. With 0 there are only large ones.
- **`hada_texture_busy(t)`** is 0 when there is nothing more to do. Then the window can sleep until its user does something.
- **The same thread** makes all calls for a texture. Several textures can be made at the same time.

## What the texture's file needs

[examples/oak.cyr](../../examples/oak.cyr) and the other three have it already. Three things, for one of your own:

```cyrius
private                                              # its declare, texel and build are its own

public fn wall_texture(t: *HadaTexture): i64 { return hada_texture(t, "wall", &declare, &build); }

#ifndef HADA_NO_COMMANDS
var r = hada_main("wall", &declare, &build);
sys_exit_group(r);
#endif
```

**`declare`, `build` and `texel` must not write to global variables**: several threads call them at the same time.

It stays a program of its own as well. `private` lets every texture call its functions `declare` and `build`. It doesn't cover records, so give those a name that no other
texture has: `Oak`, not `Wood`.

## The calls

| Call | Does |
|---|---|
| `oak_texture(&t)` | makes `t` the oak, with every parameter at its default. Nothing is computed yet |
| `hada_texture_params(&t)` | its parameters, `size` and `seed` first |
| `hada_param_about(p, i)` | number `i` of them, from 0, or 0 |
| `hada_param_set(p, name, x)` | changes one. A value that can't be is refused, and the old one stays |
| `hada_texture_make(&t)` | computes the maps, and comes back when they are there |
| `hada_texture_follow(&t)` | lets them follow the parameters without waiting: 1 when there is something new |
| `hada_texture_busy(&t)` | 1 as long as it has something to do |
| `hada_texture_map(&t, kind)` | one of them: `HADA_COLOR`, `HADA_NORMAL` or `HADA_ORM`; 0 as long as there is none |
| `hada_texture_drop(&t)` | frees everything |

- **When making fails, the last maps stay.** The window goes on showing them, and says what is wrong with `hada_error_text`.
- **A map is the texture's own.** It stays until the texture is made again, or until `hada_texture_follow` says that there is something new. Ask for it anew then, and copy
  what has to last.
- **`t.processes`** says how many threads share the work: 0 for as many as usual, which is up to 8, and 1 for a single one.
- **A record can't be a global variable** in Cyrius. Keep it in `main`, or in memory: `fl_alloc(sizeof(HadaTexture))`.

## Onto a model

[katachi](https://github.com/MacCracken/katachi) takes the bytes of a PNG, which is what glTF holds:

```cyrius
fn put(m: *KatachiMesh, material, map, im: *HadaImage): i64 {
    var file: HadaBytes;
    hada_bytes_init(&file);
    var bad = hada_png(im, &file);
    if (bad == HADA_ERR_NONE) { katachi_map(m, material, map, file.data, file.size); }           # it copies them
    return hada_bytes_drop(&file);
}
```

with `put(m, oak, KATACHI_COLOR_MAP, hada_texture_map(&t, HADA_COLOR))`, and the same for `KATACHI_NORMAL_MAP` and `KATACHI_ORM_MAP`.

For the graphics card take `color.pixels` as they are, or a KTX2 file in memory from `hada_make`. **While a slider moves, take the pixels**: packing three maps into PNG
takes twice as long as computing them.
