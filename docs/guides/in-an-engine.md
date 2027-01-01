# Textures in kiran

[kiran](https://github.com/MacCracken/kiran) is a game engine. It has two places for hada: the list of steps by which a game prepares its files, and files that change while the
game runs.

**For a whole folder of images, take `hada.cyml` and [`hada_build`](a-whole-folder.md).** It makes only what has changed, several images at a time, and its rules say what each
image is. What follows is for a game that has a list of steps already.

## kiran's two steps

`CompressTexture` and `GenerateMipmaps` in a `KiranPipeline` only write a line into a log: kiran 2.0.0 leaves the bytes as they are. With hada a game does both itself. It takes
both from their tags:

```toml
[deps]
stdlib = ["syscalls", "string", "fmt", "alloc", "vec", "str", "io", "args", "fnptr", "result", "math"]

[deps.hisab]                                         # kiran stands on it, so it comes first
git = "https://github.com/MacCracken/hisab.git"
tag = "3.6.2"
modules = ["dist/hisab.cyr"]

[deps.kiran]
git = "https://github.com/MacCracken/kiran.git"
tag = "2.0.0"
modules = ["dist/kiran.cyr"]

[deps.hada]
git = "https://github.com/MacCracken/hada.git"
tag = "0.6.0"
modules = ["dist/hada.cyr"]
```

`textures_run` stands in the place of `kiran_pipeline_run` for textures. Afterwards `bytes` are those of a KTX2 file:

```cyrius
# The step in an entry of the list.
fn step_of(one: *KiranPipelineStep): *KiranPreprocessStep {
    var p = one;
    return p + offsetof(KiranPipelineStep, step);
}

# What the list asks for, as hada says it: how many steps that were, or an error code below 0.
fn asked(p: *KiranPipeline, h: *HadaHow): i64 {
    var format = 0;
    var n = 0;
    var quality = HADA_QUALITY_NORMAL;
    var mipmaps = 0;
    var many = 0;
    for (var i = kiran_pipeline_next(p, KIRAN_ASSET_TEXTURE, -1); i >= 0;
      i = kiran_pipeline_next(p, KIRAN_ASSET_TEXTURE, i)) {
        match step_of(kiran_pipeline_step(p, i)) {
            KiranStepCompressTexture(x) => {
                format = str_data(x.format);
                n = str_len(x.format);
                quality = x.quality;
                many = many + 1;
            }
            KiranStepGenerateMipmaps() => {
                mipmaps = 1;
                many = many + 1;
            }
            _ => { }
        }
    }
    var bad = hada_how_asked(h, format, n, quality, mipmaps);
    if (bad != HADA_ERR_NONE) { return -bad; }
    return many;
}

# Takes a texture through the list: an error code. `kind` is what the picture is, a HadaKind. The new bytes are in the
# memory of `al`, and `told` has what they hold.
fn textures_run(p: *KiranPipeline, kind, bytes: *KiranBytes, al, told: *HadaMade): i64 {
    var h: HadaHow;
    var many = asked(p, &h);
    if (many < 1) { return -many; }                  # no step for textures, or one that makes no sense
    var out: HadaBytes;
    hada_bytes_init(&out);
    var bad = hada_convert(bytes.data, bytes.size, kind, &h, &out, told);
    if (bad != HADA_ERR_NONE) { return bad; }
    var data = alloc_via(al, out.size);
    if (data != 0) {
        memcpy(data, out.data, out.size);
        bytes.data = data;
        bytes.size = out.size;
    } else { bad = HADA_ERR_MEMORY; }
    hada_bytes_drop(&out);
    return bad;
}
```

And a program that uses it:

```cyrius
const STEPS = "{\"steps\":[[\"Texture\",{\"CompressTexture\":{\"format\":\"bc7\",\"quality\":80}}],"
    + "[\"Texture\",\"GenerateMipmaps\"]]}";

# Prepares the image `from`, which is of this kind, and writes it to `to`: an error code.
fn prepare(p: *KiranPipeline, from: cstring, kind, to: cstring): i64 {
    var al = arena_allocator_growable(65536);
    var size = 0;
    var file = file_read_whole_a(al, from, KIRAN_ASSET_MOST, &size);
    if (file == 0) { return HADA_ERR_FILE; }
    var bytes = KiranBytes { file, size };
    var told: HadaMade;
    var bad = textures_run(p, kind, &bytes, al, &told);
    if (bad == HADA_ERR_NONE) {
        if (file_write_atomic(to, bytes.data, bytes.size) != 0) { bad = HADA_ERR_WRITE; }
    }
    if (bad == HADA_ERR_NONE) {
        print(to, strlen(to));
        print(": ", 2);
        println(hada_made_name(&told));
    }
    arena_free(allocator_state(al));
    return bad;
}

# Prepares the three maps of a wall.
fn main(): i64 {
    alloc_init();
    var p: *KiranPipeline = _kiran_as<KiranPipeline>(KiranPipeline_from_json_str(STEPS));
    if (p == 0) { return 1; }
    var bad = prepare(p, "wall.png", HADA_COLOR, "wall.ktx2");
    if (bad == HADA_ERR_NONE) { bad = prepare(p, "wall-normal.png", HADA_NORMAL, "wall-normal.ktx2"); }
    if (bad == HADA_ERR_NONE) { bad = prepare(p, "wall-orm.png", HADA_ORM, "wall-orm.ktx2"); }
    if (bad != HADA_ERR_NONE) { println(hada_error_text(bad)); }
    return bad != HADA_ERR_NONE;
}

var r = main();
sys_exit_group(r);
```

The files are those that `hada convert --format bc7` writes, byte for byte, on every target.

### What the words become

| In the list | In hada |
|---|---|
| `quality` below 50 | draft |
| `quality` from 50 | normal. 80 and 90 are this |
| `quality` from 95 | best: some ten times as long, for a difference that is hard to see |
| `format` | `bc1`, `bc3`, `bc4`, `bc5` or `bc7`. Any other is an error |
| no `CompressTexture` | compressed all the same, normal, in the format that suits the picture. All KTX2 files of hada are |
| no `GenerateMipmaps` | the picture alone, without smaller copies. It flickers in the distance |

1024 × 1024 texels in BC7 take 0.6 s as a draft, 0.9 s normal and 8.4 s at best, with eight processes of a Ryzen 7 5800H at a load of 4 to 6 (2026-12-31).

**The format is a wish.** One list holds for all textures of a game, and no format can store every picture. BC1 has no transparency, so a leaf gets BC3; it is too coarse for
directions, so a normal map gets BC5; and a single number always gets BC4. `told.format` says what it became. This is so for `hada_convert` only: `hada convert` and the rules
refuse a format that doesn't fit. BC7 does fit a normal map, but BC5 [keeps it better](../adr/0008-the-kind-decides.md). Without a format in the list each picture gets what suits
it best.

### What a picture is

kiran's list says "Texture" and no more. hada has to know whether a picture is colors, directions or other numbers, and [never guesses](../adr/0008-the-kind-decides.md): treated as
colors, a normal map comes out wrong without a word. So the game says it, as `prepare` does above.

## Files that change while the game runs

[`hada_build_follow`](a-whole-folder.md#while-the-program-runs) builds again whenever an image changes and says which files are new. It can run in the game, or `hada build` beside it.

**kiran 2.0.0 can't show them yet.** Its shelf reads each file once, and knows no KTX2 files. What it and [soorat](https://github.com/MacCracken/soorat) have to change is written down
with the code for it, and a scene with these changes shows both ([request](../development/requests/kiran-2.0.0.md)). With them a game does this for each file that is new:

```
kiran_shelf_picture_again(shelf, str_from(path), &err)?;     # the next frame has it
```

## The calls

| Call | Does |
|---|---|
| `hada_how_asked(h, format, n, quality, mipmaps)` | fills a `HadaHow` from an engine's words. Once for all pictures |
| `hada_convert(bytes, size, kind, h, out, told)` | from the bytes of a PNG, JPEG, BMP or GIF to those of a KTX2 file |
| `hada_effort_for(quality)`, `hada_format_named(word, n)` | the single words |

`h.stop` ends a conversion early, `h.size` limits the sides, `h.jobs` says how many processes share the work, and `h.cutoff` [keeps a leaf from getting thinner](a-whole-folder.md).
Set them after `hada_how_asked`. Only one picture can be compressed at a time in a program ([note 002](../architecture/002-bc7-keeps-state-in-globals.md)).
