# The library from a program

What the command does, a program can do in memory. This guide has the parts that the others don't show: several maps in one image, many images in one, what looks wrong, and what the rules
say. A whole folder is [one call](a-whole-folder.md#from-another-program), [a computed texture](in-another-program.md) has a guide of its own, and so has [kiran](in-an-engine.md).
Every call is in the [reference](../reference.md).

The pieces below are one program. In a project that has hada from its `cyrius.cyml`, leave out the line with `src/lib.cyr`.

## Every call says how it went

```cyrius
include "src/lib.cyr"

# Says what went wrong with `what`: 1, or 0 when nothing did.
fn failed(what: cstring, bad): i64 {
    if (bad == HADA_ERR_NONE) { return 0; }
    print(what, strlen(what));
    print(": ", 2);
    println(hada_error_text(bad));
    return 1;
}
```

A call that fails has changed nothing. What begins with an `_init` ends with a `_drop`, whether it went well or not.

## An image becomes a file

```cyrius
# Writes an image as a KTX2 file, with so many levels, or with all of them for 0: an error code.
fn write(im: *HadaImage, kind, levels, to: cstring): i64 {
    var h: HadaHow;
    var file: HadaBytes;
    var told: HadaMade;
    memset(&h, 0, sizeof(HadaHow));                  # 0 is as usual, in every field
    h.levels = levels;
    hada_bytes_init(&file);
    var bad = hada_make(im, kind, HADA_AS_KTX2, &h, &file, &told);
    if (bad == HADA_ERR_NONE) { bad = hada_save(&file, to); }
    hada_bytes_drop(&file);
    return bad;
}
```

`h.effort`, `h.format`, `h.size` and `h.cutoff` are the options of the command, and `told` then has what the file holds. With `HADA_AS_PNG` in the place of `HADA_AS_KTX2` it is a PNG. The bytes in
`file` can go to the graphics card without a file as well.

## Several maps in one

Occlusion, roughness and metalness go into red, green and blue. Each comes from the red of an image, or is one number everywhere, from 0 to 255:

```cyrius
# Packs a roughness map, for something that is half metal and open to the light everywhere.
fn pack(rough: cstring, to: cstring): i64 {
    var im: HadaImage;
    var out: HadaImage;
    var parts: i64[3];
    var values: i64[3];
    hada_image_init(&im);
    hada_image_init(&out);
    parts[0] = 0;
    parts[1] = &im;
    parts[2] = 0;
    values[0] = 255;
    values[1] = 0;                                   # isn't looked at, as there is an image
    values[2] = 128;
    var bad = hada_read(&im, rough, 0);
    if (bad == HADA_ERR_NONE) { bad = hada_pack(&parts, &values, &out); }
    if (bad == HADA_ERR_NONE) { bad = write(&out, HADA_ORM, 0, to); }
    hada_image_drop(&out);
    hada_image_drop(&im);
    return bad;
}
```

## Many images in one

```cyrius
# Puts two images into one: sheet.ktx2, and sheet.json with the places.
fn sheet(one: cstring, other: cstring): i64 {
    var images: HadaImage[2];
    var names: i64[2];
    var a: HadaAtlas;
    var table: HadaBytes;
    var second: *HadaImage = &images + sizeof(HadaImage);
    hada_image_init(&images);
    hada_image_init(second);
    hada_atlas_init(&a);
    hada_bytes_init(&table);
    names[0] = "a";
    names[1] = "b";
    var bad = hada_read(&images, one, 0);
    if (bad == HADA_ERR_NONE) { bad = hada_read(second, other, 0); }
    # Borders of 4 texels, no side longer than 4096, and its height needn't be a power of two.
    if (bad == HADA_ERR_NONE) { bad = hada_atlas(&images, 2, 4, 4096, 0, &a); }
    if (bad == HADA_ERR_NONE) { bad = write(hada_atlas_image(&a), HADA_COLOR, a.levels, "sheet.ktx2"); }
    if (bad == HADA_ERR_NONE) { bad = hada_atlas_table(&a, &names, &table); }
    if (bad == HADA_ERR_NONE) { bad = hada_save(&table, "sheet.json"); }
    if (bad == HADA_ERR_NONE) {
        var p: *HadaPlace = hada_place(&a, 1);       # also without the table: p.x, p.y, p.width, p.height
        print("b is ", 5);
        fmt_int(p.width);
        println(" texels wide");
    }
    hada_bytes_drop(&table);
    hada_atlas_drop(&a);
    hada_image_drop(second);
    hada_image_drop(&images);
    return bad;
}
```

**Take no more levels than `a.levels`.** In smaller ones the images run into each other.

## What looks wrong

```cyrius
# Says what looks wrong about an image that is said to be of `kind`: an error code.
fn look(path: cstring, kind): i64 {
    var im: HadaImage;
    hada_image_init(&im);
    var bad = hada_read(&im, path, 0);
    if (bad == HADA_ERR_NONE) {
        var found = hada_check(&im, kind, 0);        # 1 in the place of 0: its edges have to meet as well
        for (var k = 1; k <= HADA_PROBLEMS; k = k + 1) {
            if ((found >> k & 1) == 1) { println(hada_problem_text(k)); }
        }
    }
    hada_image_drop(&im);
    return bad;
}
```

`hada_problem_name(k)` is a word for programs, such as `odd-sides`, and stays as it is when the text changes.

## What the rules say

An engine that prepares its images itself can take what each of them is from `hada.cyml`, so that it is written down once:

```cyrius
# The kind that the rules in a file give to the image at `path`, seen from the folder of the images: a HadaKind, or 0.
fn kind_of(rules: cstring, path: cstring): i64 {
    var r: HadaRules;
    var one: HadaRule;
    hada_rules_init(&r);
    var kind = 0;
    var bad = hada_rules_read(&r, rules);
    if (bad == HADA_ERR_NONE) {
        hada_rules_for(&r, path, &one);              # also one.effort, one.size, one.cutoff and the others
        kind = one.kind;
    } elif (bad == HADA_ERR_RULES) {                 # a slip in the rules: what it is, and in which table
        print(hada_sort_name(r.sort), strlen(hada_sort_name(r.sort)));
        print(" ", 1);
        fmt_int(r.rule);
        print(": ", 2);
        println(r.why);
    } else { failed(rules, bad); }
    hada_rules_drop(&r);
    return kind;
}
```

`r.word` is the key that is wrong, or 0, and `r.line` a line of the file, when it can't be read at all.

## All of it

```cyrius
fn main(): i64 {
    alloc_init();
    var wrong = failed("rough.png", pack("rough.png", "orm.ktx2"));
    wrong = wrong + failed("the sheet", sheet("a.png", "b.jpg"));
    wrong = wrong + failed("a.png", look("a.png", HADA_NORMAL));
    if (kind_of("hada.cyml", "walls/a-orm.png") == HADA_ORM) { println("the rules say orm"); }
    kind_of("wrong.cyml", "a.png");
    return wrong;
}

var r = main();
sys_exit_group(r);
```

## To keep in mind

- **One at a time.** Only one image can be compressed at a time in a program, as mabda keeps its state in globals ([note 002](../architecture/002-bc7-keeps-state-in-globals.md)).
  `h.jobs` says how many processes share that one. Textures can be computed meanwhile.
- **Images may come from strangers.** `hada_read` and `hada_decode` take limits for the file, the sides and the memory, a `HadaLimits` in the place of the last 0. `hada_limits` fills one with
  those that hold otherwise.
- **On Windows, build in the background from a window's callback**: with `hada_build_start` or `hada_build_follow`, and not with `hada_build` or `hada_do`. Checksums change registers
  there that Windows expects back from a function that it has called (rdi, rsi, xmm6 and xmm7). In a thread of hada's own that harms nobody. It is a fault of sigil 3.14.9, which comes
  with the cyrius that hada is pinned to. Everything else can be called from anywhere, and the command never meets it.
