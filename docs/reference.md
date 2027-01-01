# All calls

Every public call, record, enum and constant of hada, by the module that has it: 148 calls, 28 records, 9 enums and 5 constants. This page is written from the comments in the code by
[`scripts/reference.py`](../scripts/reference.py). To begin with, see [a whole folder](guides/a-whole-folder.md), [textures in kiran](guides/in-an-engine.md), [the library from a
program](guides/from-a-program.md), [a texture in another program](guides/in-another-program.md) and [writing a texture](guides/writing-a-texture.md).

- **"An error code"** is a `HadaErrorCode`: `HADA_ERR_NONE`, which is 0, or what went wrong. `hada_error_text` has the words for it. A call that fails changes nothing.
- **`…_init` before, `…_drop` behind.** A record that has both is a new one only after its `_init`, and its `_drop` frees what it holds. "Which holds nothing yet" means a record fresh from its `_init`.
- **A record without an `_init`** is filled by the call that its comment names, such as `hada_options`. Whoever fills one by hand clears it with `memset` first, as later versions may have more fields.
- **A kind** is a `HadaKind`. It says what an image holds, and is never guessed ([why](adr/0008-the-kind-decides.md)).
- **What begins with `_hada`** belongs to hada alone, and isn't here. It can change in any version.

| Module | What it is for | Calls |
|---|---|---|
| [error](#error) | What can go wrong, as codes and as text | `hada_error_text` |
| [bytes](#bytes) | Bytes in memory that somebody owns, and writing them to a file | `hada_bytes_init`, `hada_bytes_drop`, `hada_save` |
| [text](#text) | Numbers from a command line, and texts that are put together piece by piece | `hada_is_number`, `hada_text_init`, `hada_text_bytes`, `hada_text_put`, `hada_text_int`, `hada_text_quoted`, `hada_text_take` |
| [image](#image) | An image in memory, and reading one from a file within limits | `hada_limits`, `hada_image_init`, `hada_image_drop`, `hada_image_new`, `hada_decode`, `hada_read` |
| [light](#light) | Between the bytes of an image and the light they stand for (IEC 61966-2-1, sRGB) | `hada_light`, `hada_byte` |
| [mipmap](#mipmap) | The smaller copies of an image, each half as wide and high as the one before, down to a single texel | `hada_level`, `hada_mipmaps_init`, `hada_mipmaps_drop`, `hada_level_count`, `hada_mipmaps` |
| [cutout](#cutout) | Cut-outs that keep their size in the smaller copies | `hada_cutoff_ok`, `hada_keep_cut` |
| [normal](#normal) | A normal map from heights | `hada_depth_ok`, `hada_normals`, `hada_to_normals`, `hada_decode_normals`, `hada_read_normals` |
| [blocks](#blocks) | The formats a graphics card reads directly | `hada_block_bytes`, `hada_blocks_size`, `hada_suits`, `hada_options` |
| [share](#share) | Several processes or threads that make one thing |  |
| [ktx2](#ktx2) | Writes a chain of mipmaps as a KTX2 file (Khronos Group, "KTX File Format Specification", version 2.0) | `hada_ktx2` |
| [pack](#pack) | Several maps in one image, a channel for each, and images as PNG files | `hada_make_opaque`, `hada_pack`, `hada_png` |
| [atlas](#atlas) | Many small images in one, so that a game draws them without changing the texture in between | `hada_atlas_image`, `hada_place`, `hada_atlas_init`, `hada_atlas_drop`, `hada_gap_ok`, `hada_atlas`, `hada_atlas_table` |
| [check](#check) | What looks wrong about an image, before it is converted | `hada_problem_name`, `hada_problem_text`, `hada_check` |
| [pattern](#pattern) | Patterns to compute textures from | `hada_random`, `hada_smooth`, `hada_noise`, `hada_layers`, `hada_grain`, `hada_rings`, `hada_bricks`, `hada_tiles`, `hada_planks`, `hada_cells`, `hada_weave`, `hada_scratches` |
| [source](#source) | An image as a Cyrius source file, for a program that can't load one | `hada_source` |
| [command](#command) | What the command `hada` and the programs of computed textures have in common | `hada_usual_processes`, `hada_kind_named`, `hada_format_name`, `hada_make`, `hada_made_name`, `hada_as_named` |
| [convert](#convert) | From the file of an image to the file that a game loads, both in memory | `hada_effort_for`, `hada_format_named`, `hada_how_asked`, `hada_convert` |
| [path](#path) | Paths as texts, what lies in a folder and below it, and whether a path leads out of another folder | `hada_folder_of`, `hada_is_image`, `hada_paths_init`, `hada_paths_at`, `hada_paths_drop`, `hada_images_in` |
| [rules](#rules) | Which image is to be treated how | `hada_rule`, `hada_sheet`, `hada_bundle`, `hada_craft`, `hada_sort_name`, `hada_rules_init`, `hada_rules_drop`, `hada_matches`, `hada_rules_parse`, `hada_rules_read`, `hada_rules_for`, `hada_sheet_for` |
| [state](#state) | What a folder of files was made from, so that only what has changed is made again | `hada_version`, `hada_kept`, `hada_state_init`, `hada_state_drop`, `hada_state_find`, `hada_state_read` |
| [program](#program) | Starting the program of a computed texture (src/run.cyr) and taking over the files that it makes | `hada_program_said`, `hada_prune_parts`, `hada_file_told` |
| [folder](#folder) | All images of a folder at once, as rules say (src/rules.cyr) | `hada_job`, `hada_job_made`, `hada_plan_init`, `hada_plan_drop`, `hada_plan`, `hada_job_images`, `hada_job_image`, `hada_check_job`, `hada_do`, `hada_do_small`, `hada_left_over`, `hada_prune`, `hada_state_write` |
| [build](#build) | A whole folder as one call | `hada_build_rules`, `hada_build_plan`, `hada_build_init`, `hada_build`, `hada_build_start`, `hada_build_busy`, `hada_build_follow`, `hada_build_stop`, `hada_build_drop` |
| [params](#params) | The parameters of a computed texture | `hada_param_about`, `hada_params_init`, `hada_params_drop`, `hada_number`, `hada_whole`, `hada_param`, `hada_param_whole`, `hada_param_set`, `hada_set` |
| [material](#material) | All maps of a surface at once, computed texel by texel | `hada_material_color`, `hada_material_orm`, `hada_material_init`, `hada_material_drop`, `hada_paint`, `hada_blend`, `hada_shade`, `hada_shape`, `hada_fill`, `hada_material_normals` |
| [texture](#texture) | A computed texture inside another program, such as a window with a slider for each parameter | `hada_texture_params`, `hada_texture_map`, `hada_texture_drop`, `hada_texture`, `hada_texture_make`, `hada_texture_busy`, `hada_texture_follow` |
| [run](#run) | The commands that every computed texture has | `hada_main` |

## error

What can go wrong, as codes and as text.

Every function that can fail returns one of these codes, and changes nothing when it isn't HADA_ERR_NONE.

```cyrius
# Codes are append-only and never renumbered.
enum HadaErrorCode {
    HADA_ERR_NONE = 0;
    HADA_ERR_MEMORY = 1;             # an allocation was refused
    HADA_ERR_FILE = 2;               # the file can't be read
    HADA_ERR_FORMAT = 3;             # not a PNG, JPEG, BMP or GIF, or of a sort that is not supported
    HADA_ERR_DAMAGED = 4;            # one of them, but cut off or damaged
    HADA_ERR_TOO_BIG = 5;            # beyond the limits that were set
    HADA_ERR_SIZE = 6;               # a side below 1, or an image without pixels
    HADA_ERR_KIND = 7;               # no such kind of image
    HADA_ERR_NO_FORMAT = 8;          # no such block format, effort or number of processes
    HADA_ERR_ALPHA = 9;              # a transparent image in a format without transparency
    HADA_ERR_WRITE = 10;             # the file can't be written
    HADA_ERR_SIDES = 11;             # a side of the image is no multiple of 4
    HADA_ERR_SUITS = 12;             # a format that can't hold this kind of image
    HADA_ERR_SAME_SIZE = 13;         # maps of different sizes for one image
    HADA_ERR_DEPTH = 14;             # a depth of 0, or beyond -1 or 1
    HADA_ERR_PARAM_NAME = 15;        # a parameter's name that can't be typed, or no line of help
    HADA_ERR_PARAM_TWICE = 16;       # two of one name, or a default outside its range
    HADA_ERR_PARAM_UNKNOWN = 17;     # no parameter of this name
    HADA_ERR_PARAM_VALUE = 18;       # not "name=number", or no whole number where one is needed
    HADA_ERR_PARAM_RANGE = 19;       # a value outside the parameter's range
    HADA_ERR_RULES = 20;             # rules that make no sense; the HadaRules says why
    HADA_ERR_NO_KIND = 21;           # an image that no rule gives a kind
    HADA_ERR_SAME_NAME = 22;         # two images that would become one file
    HADA_ERR_SLOPES = 23;            # heights for an image that is no normal map
    HADA_ERR_FOLDER = 24;            # a folder that can't be read
    HADA_ERR_GAP = 25;               # a gap that is no power of two up to 64
    HADA_ERR_ROOM = 26;              # images that don't fit into one atlas
    HADA_ERR_NAMES = 27;             # images of an atlas whose names become one in a source file
    HADA_ERR_NO_MAP = 28;            # an image that a pack needs and that isn't there
    HADA_ERR_OUTSIDE = 29;           # a surface whose name leads out of the folder for the files
    HADA_ERR_CUTOFF = 30;            # an opacity to cut at that is 0 or less, or above 1
    HADA_ERR_PROGRAM = 31;           # rules that name a program, and nobody has allowed to start it
    HADA_ERR_RAN = 32;               # a program that can't be started, or that failed
    HADA_ERR_MAPS = 33;              # a program that didn't make its three files
    HADA_ERR_REACH = 34;             # a texel that would look around not at all, or farther than half the texture
    HADA_ERR_STOPPED = 35;           # a texture that nobody waited for any more
    HADA_ERR_QUALITY = 36;           # a quality below 0 or above 100
    HADA_ERR_LEAVES = 37;            # files that would leave the folder of the rules, and nobody has allowed it
    HADA_ERR_NAME = 38;              # a file's name with a control character in it
}

# The text for a code, in lower case and without a full stop.
fn hada_error_text(code): cstring
```

## bytes

Bytes in memory that somebody owns, and writing them to a file.

```cyrius
# Bytes in memory, `size` of them at `data`.
struct HadaBytes { data; size; }

# Makes `b` empty. Call it on a new record before anything else.
fn hada_bytes_init(b: *HadaBytes): i64

# Frees what `b` holds and leaves it empty.
fn hada_bytes_drop(b: *HadaBytes): i64

# Writes `b` to the file `path`. The file is replaced whole or not at all. An error code.
fn hada_save(b: *HadaBytes, path: cstring): i64
```

## text

Numbers from a command line, and texts that are put together piece by piece.

```cyrius
# 1 when the text at `s` is one decimal number and nothing else: a sign, digits, a point, an exponent.
fn hada_is_number(s: cstring): i64

# A text that grows: `size` bytes at `data`, with room for `room`. `failed` is 1 once memory was refused; it then stays
# as it is.
struct HadaText { data; size; room; failed; }

# Makes `t` an empty text. Call it on a new record before anything else.
fn hada_text_init(t: *HadaText): i64

# Adds `n` bytes.
fn hada_text_bytes(t: *HadaText, from, n): i64

# Adds a text.
fn hada_text_put(t: *HadaText, s: cstring): i64

# Adds a whole number.
fn hada_text_int(t: *HadaText, n): i64

# Adds a text in quotes, as JSON has it (RFC 8259). JSON is UTF-8: a byte that is none of it becomes U+FFFD, the letter
# that stands for such.
fn hada_text_quoted(t: *HadaText, s: cstring): i64

# Hands the text over to `out`, which holds nothing yet; to be freed with hada_bytes_drop. An error code.
fn hada_text_take(t: *HadaText, out: *HadaBytes): i64
```

## image

An image in memory, and reading one from a file within limits.

An image is rows of RGBA texels from the top, 8 bits a channel, without padding. Alpha is not multiplied into the
colors. Files may come from strangers: a small one can claim to be a huge picture. So the size it claims is looked at
before anything is unpacked, and a refused image leaves no memory behind.

Colors are taken to be sRGB, whatever profile a file names: chitra doesn't apply profiles. 16 bits a channel become 8,
but for heights that a normal map is made of (hada_decode_normals).

```cyrius
# pixels: 4 bytes for each texel. decoded: chitra's own record when it made the pixels, or 0.
struct HadaImage { pixels; width; height; decoded; }

# The largest file in bytes, the largest side in texels, and the most memory in bytes that the pixels may take. While a
# file is unpacked it can take about four times that.
struct HadaLimits { file; side; memory; }

# Fills `l` with the limits that hold when none are given.
fn hada_limits(l: *HadaLimits): i64

# Makes `im` an image without pixels. Call it on a new record before anything else.
fn hada_image_init(im: *HadaImage): i64

# Frees what `im` holds and leaves it without pixels.
fn hada_image_drop(im: *HadaImage): i64

# Makes `im`, which holds nothing yet, an image of width by height texels, all of them transparent black. An error code.
fn hada_image_new(im: *HadaImage, width, height): i64

# Unpacks the PNG, JPEG, BMP or GIF in the `len` bytes at `bytes` into `im`, which holds nothing yet. Of a GIF it takes
# the first picture. `l` are the limits, or 0 for those of hada_limits. An error code.
fn hada_decode(im: *HadaImage, bytes, len, l: *HadaLimits): i64

# The same with the file `path`.
fn hada_read(im: *HadaImage, path: cstring, l: *HadaLimits): i64
```

## light

Between the bytes of an image and the light they stand for (IEC 61966-2-1, sRGB).

A byte is no amount of light: 128 is about a fifth of white, not half of it. So colors are only added and averaged as
light, and turned back into bytes once, at the end. Both ways are exact: a byte's light is the nearest f64, and light
becomes the byte whose value is nearest on the sRGB curve.

```cyrius
# The light of byte `b`, 0 to 1.
fn hada_light(b): f64

# The same for callers outside, who may be the first to need the tables.
fn hada_byte(x: f64): i64
```

## mipmap

The smaller copies of an image, each half as wide and high as the one before, down to a single texel.

A texel of a copy is the average of the area it covers in the copy before it. When a side is odd, that area covers two
texels and a part of a third, and each counts by the part that is covered. Nothing is dropped and nothing shifts.

Colors are averaged as light, and each texel counts by its opacity: what can't be seen has no say in the color. Where
nothing can be seen at all, all colors count alike. Normals are averaged as directions and made unit length again when
they are written. All other kinds are plain numbers. Only colors have an opacity; the others are written opaque.

Each copy is made from the exact numbers of the one before and not from its rounded bytes. The image goes through row
by row, and each copy keeps only two rows of its own, so that this takes little memory even for large images.

```cyrius
# What an image is, which decides how it is averaged and compressed (ADR 0008). HADA_COLOR: colors in sRGB, perhaps with
# opacity. HADA_NORMAL: directions, x, y and z in red, green and blue, y pointing up, as glTF has them. HADA_ORM: three
# numbers, occlusion in red, roughness in green, metalness in blue, as glTF has them. HADA_HEIGHT: a height, in red.
# HADA_MASK: any other single number, in red.
enum HadaKind {
    HADA_COLOR = 1;
    HADA_NORMAL = 2;
    HADA_ORM = 3;
    HADA_HEIGHT = 4;
    HADA_MASK = 5;
}

# One image of a chain: rows of RGBA texels, as in HadaImage.
struct HadaLevel { pixels; width; height; }

# The chain: `list` has `count` levels, the first being the image itself, whose pixels stay with it. `data` holds the
# pixels of the others, and those of the first when it needed a copy without opacity. `kind` is what the image was said
# to be, and `opaque` 1 when nothing in it is transparent.
struct HadaMipmaps { list; count; data; kind; opaque; }

# Level `k`, from 0.
fn hada_level(m: *HadaMipmaps, k): *HadaLevel

# Makes `m` an empty chain. Call it on a new record before anything else.
fn hada_mipmaps_init(m: *HadaMipmaps): i64

# Frees what `m` holds and leaves it empty. The image stays.
fn hada_mipmaps_drop(m: *HadaMipmaps): i64

# How many levels an image of width by height texels has, down to a single texel.
fn hada_level_count(width, height): i64

# Makes every mipmap of the image `im` into `m`, which holds nothing yet; to be freed with hada_mipmaps_drop. `kind`
# says what the image is. The pixels of `im` have to stay as long as `m` is used. An error code.
fn hada_mipmaps(im: *HadaImage, kind, m: *HadaMipmaps): i64
```

## cutout

Cut-outs that keep their size in the smaller copies.

A game shows a cut-out, such as a leaf, wherever its opacity reaches some number, glTF's `alphaCutoff`, and shows
nothing elsewhere. In an average thin parts fade, drop below that number and are gone: the leaf gets thinner with
every copy. Here the opacity of each copy is bent until as large a part of it is shown as of the image itself
(Castaño 2010). Nothing else changes: not the colors, and neither what can't be seen at all nor what hides everything.

```cyrius
# 1 when opacities can be cut at `cutoff`: a part of 1, above 0.
fn hada_cutoff_ok(cutoff: f64): i64

# Bends the opacity of every level of `m` but the first, so that a game that cuts at `cutoff` shows as large a part of
# it as of the first one, to the nearest texel, or as near as can be where many are alike. Only colors have an opacity.
# An error code.
fn hada_keep_cut(m: *HadaMipmaps, cutoff: f64): i64
```

## normal

A normal map from heights: where the surface looks at each texel.

The slope at a texel comes from its eight neighbours, weighted 3, 10, 3 along the edges (Scharr 2000), which treats
all directions nearly alike. A plane gives its exact slope. A texture that repeats has its first texel beside its
last; for one that is shown once, the surface goes on beyond the edge as it was going.

```cyrius
# 1 when `depth` is one that hada_normals takes.
fn hada_depth_ok(depth: f64): i64

# Makes `out`, which holds nothing yet, the normal map of the heights in red in `im`; to be freed with
# hada_image_drop. White lies `depth` above black, as a part of the image's width: with 0.02 a wall of one metre has
# joints of two centimetres. Below 0 white lies deeper. `once` 0 says that the texture repeats, 1 that it is shown
# once. An error code.
fn hada_normals(im: *HadaImage, depth: f64, once, out: *HadaImage): i64

# Turns `im` itself from heights into directions. An error code; on an error it stays as it was.
fn hada_to_normals(im: *HadaImage, depth: f64, once): i64

# Makes `im`, which holds nothing yet, the normal map of the heights in the `len` bytes at `bytes`: a PNG, JPEG, BMP or
# GIF. `l` is as for hada_decode, `depth` and `once` as for hada_normals. The heights of a PNG with 16 bits a channel
# are taken as they are, so a gentle slope has no steps; an image in memory has only 8. An error code.
fn hada_decode_normals(im: *HadaImage, bytes, len, l: *HadaLimits, depth: f64, once): i64

# The same with the file `path`.
fn hada_read_normals(im: *HadaImage, path: cstring, l: *HadaLimits, depth: f64, once): i64
```

## blocks

The formats a graphics card reads directly: blocks of 4 by 4 texels in 8 or 16 bytes each.

mabda compresses them. What a file has to say about each format is in the table here: its number in Vulkan, and the
parts of a block as the Khronos Data Format Specification 1.3 names them (section 5.6 and the tables behind it).

```cyrius
# The formats. HADA_BC1: colors without transparency, 8 bytes. HADA_BC3: colors with it. HADA_BC4: one channel, 8 bytes.
# HADA_BC5: two channels. HADA_BC7: colors with or without transparency, the best of them. The others have 16 bytes.
enum HadaFormat {
    HADA_BC1 = 1;
    HADA_BC3 = 2;
    HADA_BC4 = 3;
    HADA_BC5 = 4;
    HADA_BC7 = 5;
}

# The bytes of one block.
fn hada_block_bytes(format): i64

# The bytes of an image of width by height texels. A block at the edge may be partly outside.
fn hada_blocks_size(format, width, height): i64

# How much work to put in. HADA_DRAFT: seen at once, for trying out. HADA_NORMAL: nearly all of the quality. HADA_BEST:
# every way there is, for the last build. Only BC7 knows the difference; a draft takes another format in its place.
enum HadaEffort {
    HADA_DRAFT = 1;
    HADA_NORMAL = 2;
    HADA_BEST = 3;
}

# How a chain is to be compressed: the format, the effort, and how many processes share the work, 1 being none but this.
# `stop` is 0, or the address of a number that another thread sets to 1 when nobody waits for it any more.
struct HadaOptions { format; effort; processes; stop; }

# 1 when `format` can hold images of `kind`. BC4 has one channel and BC5 two, from which a game works out the third of a
# direction. BC1 and BC3 are too coarse for directions.
fn hada_suits(kind, format): i64

# Fills `o` with what suits the chain `m` at `effort`, in this process alone.
fn hada_options(o: *HadaOptions, m: *HadaMipmaps, effort): i64
```

## share

Several processes or threads that make one thing. The work is cut into parts, and each does every n-th of
them. Who made a part can't be seen in the result.

Threads make the texels of a computed texture (ADR 0021). They are in this process, so the program can go on in the
meantime, and Windows has them too.

Processes compress, and make several files at once. mabda keeps its state in globals, so threads would spoil each
other's blocks (docs/architecture/002). Processes don't share those. On Windows there are none, and this one does all
of it.

```cyrius
# The most processes or threads that can share the work.
const HADA_MAX_PROCESSES = 64;
```

## ktx2

Writes a chain of mipmaps as a KTX2 file (Khronos Group, "KTX File Format Specification", version 2.0).

The file begins with a header and the place of each level. Then it says what its blocks hold, and who wrote it. The
blocks come last, the smallest level first. Nothing in it tells the day or the version of hada: the same image gives
the same bytes.

Colors without any transparency have a mark as well, KTXswizzle with "rgb1": opacity is 1 everywhere. The blocks of
BC7 and BC3 don't tell, and an engine draws what one can see through in another way (ADR 0026).

```cyrius
# Writes the chain `m` as `o` says into `out`, which holds nothing yet; to be freed with hada_bytes_drop. The image's
# sides have to be multiples of 4: no program that draws through WebGPU, as mabda does, can load another. An error code.
fn hada_ktx2(m: *HadaMipmaps, o: *HadaOptions, out: *HadaBytes): i64
```

## pack

Several maps in one image, a channel for each, and images as PNG files.

```cyrius
# Makes every texel of `im` opaque.
fn hada_make_opaque(im: *HadaImage): i64

# Makes `out`, which holds nothing yet, of three maps; to be freed with hada_image_drop. `parts` are three addresses of
# a HadaImage, for red, green and blue, whose red channels are taken; for one that is 0 the byte in `values` is taken
# everywhere. For HADA_ORM they are occlusion, roughness and metalness. All images have to be of one size. An error
# code.
fn hada_pack(parts: *i64, values: *i64, out: *HadaImage): i64

# Writes `im` as a PNG file into `out`, which holds nothing yet; to be freed with hada_bytes_drop. For glTF, which takes
# no KTX2 by itself (ADR 0003). An error code.
fn hada_png(im: *HadaImage, out: *HadaBytes): i64
```

## atlas

Many small images in one, so that a game draws them without changing the texture in between.

In the smaller levels of a texture neighbours run into each other. So each image gets a border on all sides, `gap`
texels of its own edge repeated, and lies at a multiple of `gap`. The atlas has only as many levels as the border
lasts: with 4 texels the full size, a half and a quarter. Then no texel of any level has two images in it.

The images are placed one after the other, the highest first, each where its lower edge comes out highest (the skyline
method; Jylänki 2010, "A Thousand Ways to Pack the Bin"). Every width that is a power of two is tried, and the
smallest atlas wins.

```cyrius
# Where an image lies in the atlas, without its border.
struct HadaPlace { x; y; width; height; }

# The atlas, its `count` places in the order of the images, and how many levels it may have.
struct HadaAtlas { image: HadaImage; places; count; levels; }

# The atlas as an image.
fn hada_atlas_image(a: *HadaAtlas): *HadaImage

# Place `i`, from 0.
fn hada_place(a: *HadaAtlas, i): *HadaPlace

# Makes `a` an empty atlas. Call it on a new record before anything else.
fn hada_atlas_init(a: *HadaAtlas): i64

# Frees what `a` holds and leaves it empty.
fn hada_atlas_drop(a: *HadaAtlas): i64

# 1 when `gap` is one that an atlas can have: a power of two up to 64, or 0 for none.
fn hada_gap_ok(gap): i64

# Puts the `n` images at `images`, HadaImage records one behind the other, into one atlas; to be freed with
# hada_atlas_drop. `gap` is the width of their borders, a power of two up to 64, or 0. No side becomes longer than
# `most`. Its width is a power of two, and with `power` 1 its height as well, which some programs need; otherwise it is
# a multiple of 4. An error code: HADA_ERR_ROOM when they don't fit.
fn hada_atlas(images, n, gap, most, power, a: *HadaAtlas): i64

# Writes the table of the atlas as JSON into `out`, which holds nothing yet; to be freed with hada_bytes_drop: its width
# and height, and for each image its name, from the words at `names`, and where it lies. An error code.
fn hada_atlas_table(a: *HadaAtlas, names: *i64, out: *HadaBytes): i64
```

## check

What looks wrong about an image, before it is converted: its size, another kind than it is said to be, and
edges that don't meet although it repeats.

```cyrius
# What can be found. The numbers are append-only.
enum HadaProblem {
    HADA_ODD_SIDES = 1;              # a side that is no multiple of 4
    HADA_OPACITY = 2;                # an opacity in a kind that has none
    HADA_COLORED = 3;                # colors where one number is meant
    HADA_LOOKS_NORMAL = 4;           # a normal map that is said to be something else
    HADA_LOOKS_HEIGHT = 5;           # a grey image that is said to be a normal map
    HADA_NOT_NORMAL = 6;             # any other image that is said to be one
    HADA_NOT_PACKED = 7;             # a grey image that is said to hold three maps
    HADA_Y_DOWN = 8;                 # a normal map whose y points down
    HADA_SEAM_SIDES = 9;             # the left and the right edge don't meet
    HADA_SEAM_ENDS = 10;             # the upper and the lower edge don't meet
}

# How many of them there are.
const HADA_PROBLEMS = 10;

# A problem's name, for programs, and its text, in lower case and without a full stop.
fn hada_problem_name(k): cstring

# The text of a problem.
fn hada_problem_text(k): cstring

# What looks wrong about `im`, which is said to be of `kind`, or 0 when that isn't known. With `repeats` 1 its edges
# have to meet. A set: for a problem k of HadaProblem it has the bit 1 << k. 0 is an image without a problem.
fn hada_check(im: *HadaImage, kind, repeats): i64
```

## pattern

Patterns to compute textures from. Each takes a place (u, v) on the texture, from 0 to 1 across and
down, and repeats after 1 without a seam: its cells are counted around, so that the first follows the last.

`seed` is any whole number. Another one gives another texture of the same sort. hisab has noise as well, but it
repeats only after 256 cells, and a texture has fewer.

```cyrius
# A number from 0 up to 1 that looks like chance, and is always the same for the same `n` and `seed`: the shade of
# brick n, say.
fn hada_random(n, seed): f64

# From 0 to 1 as `x` goes from 0 to 1, flat at both ends; 0 before and 1 behind.
fn hada_smooth(x: f64): f64

# Soft noise from -1 to 1, with `across` by `down` cells on the texture (Perlin 2002, with 16 directions of one
# length). It is 0 at the corners of the cells.
fn hada_noise(u: f64, v: f64, across, down, seed): f64

# `layers` of noise over each other, each with twice the cells and half the strength of the one before: from -1 to 1.
fn hada_layers(u: f64, v: f64, across, down, layers, seed): f64

# Fine fibres or pores that run down the texture: 0 between them, up to 1 on one. There are `lines` side by side, and in
# each `down` of them, one behind the other, of different length, strength and place.
fn hada_grain(u: f64, v: f64, lines, down, seed): f64

# The rings of a tree in a board that was cut along the trunk: how far the place is through its ring, from 0, where the
# tree began to grow in spring, up to 1. There are `rings` side by side, running down the texture. They wander by up to
# `wander` rings; from about 1 on they close to the arches and eyes of a real board. `ring` is the address of a word for
# the ring's number, from 0, or 0.
fn hada_rings(u: f64, v: f64, rings, wander: f64, seed, ring): f64

# A place on a wall. `number` is the brick's, from 0, row by row. `x` and `y` go from 0 to 1 over the brick and half the
# joint around it. `edge` is how far the place lies inside the brick, as a part of the texture's width; in the joint it
# is below 0.
struct HadaBrick { number; x: f64; y: f64; edge: f64; }

# Which brick of a wall lies at (u, v): `rows` rows of `across` bricks, every other row shifted by half a brick.
# `joint` is the joint's width, as a part of the texture's width; the texture is square. With an odd number of rows the
# first and the last are not shifted against each other.
fn hada_bricks(u: f64, v: f64, across, rows, joint: f64, b: *HadaBrick): i64

# Which tile lies at (u, v): the same without a shift, so that the joints cross.
fn hada_tiles(u: f64, v: f64, across, rows, joint: f64, b: *HadaBrick): i64

# Which plank of a floor lies at (u, v). They run down the texture, `across` side by side and in each of these `down`
# one behind the other, from half to one and a half times as long as they are on average.
fn hada_planks(u: f64, v: f64, across, down, joint: f64, seed, b: *HadaBrick): i64

# A place among cells, such as stones or the grains of leather. `number` is the cell's, from 0. Its middle lies `x` to
# the left of the place and `y` above it, so `far` away. `edge` is how far the border to the next cell is. All of them
# are parts of the texture's width.
struct HadaCell { number; x: f64; y: f64; far: f64; edge: f64; }

# Which cell lies at (u, v). There are `across` by `down` of them, and each place belongs to the nearest middle (Worley
# 1996). `uneven` says how far the middles stand from an even grid: 0 gives tiles, 1 the most different shapes. Cells
# that are nearly as wide as high are the quickest.
fn hada_cells(u: f64, v: f64, across, down, uneven: f64, seed, c: *HadaCell): i64

# A place on cloth. `number` is that of the thread on top, from 0: first those that run down, then those that run
# across. `runs` is 1 when it runs down, and 0 when across. `side` goes from -1 at one side of the thread to 1 at the
# other, and `along` from 0, where it comes up, to 1, where it goes under again. `height` is 1 on top of it and 0 at
# its rim.
struct HadaThread { number; runs; side: f64; along: f64; height: f64; }

# Which thread lies on top at (u, v) in cloth of which a pattern repeats `across` by `down` times. A thread that runs
# down lies over `over` others and then under `under`: 1 and 1 is plain cloth, 2 and 1 or 3 and 1 a twill as in jeans,
# with its slanted ribs. There are over + under threads in the pattern each way.
fn hada_weave(u: f64, v: f64, across, down, over, under, t: *HadaThread): i64

# Scratches in every direction: 0 beside them, up to 1 in the middle of one. There are `across` by `across`, each at a
# place, of a length and as deep as chance has it. None is longer than `long`, and all are `wide`, both as parts of the
# texture's width. Short ones are quicker.
fn hada_scratches(u: f64, v: f64, across, long: f64, wide: f64, seed): f64
```

## source

An image as a Cyrius source file, for a program that can't load one: a game on the bare kernel, say.

The file holds the texels as a table of words, 0xAARRGGBB, which is what a screen of 32 bits takes and what the games
of AGNOS draw from. Heights and masks need only a byte for each. For an atlas there are the places as well, and a
constant for each image that says which of them is its own.

```cyrius
const HADA_SOURCE_MOST = 1048576;                    # the most texels that a source file may have: 1024 by 1024

# Writes `im`, taken for `kind`, as a source file into `out`, which holds nothing yet; to be freed with
# hada_bytes_drop. `title` is what its tables are called. `a` is the atlas that the image is, whose images are called as
# the words at `names` say, or 0. An error code: HADA_ERR_NAMES when two of them would become one constant.
fn hada_source(im: *HadaImage, kind, title: cstring, a: *HadaAtlas, names: *i64, out: *HadaBytes): i64
```

## command

What the command `hada` and the programs of computed textures have in common: how they speak, how a file
is to be written, and writing it.

```cyrius
# How many processes or threads share the work when nobody says: as many as there are processors at work, up to 8, or 1
# where nothing tells how many there are. Linux and Windows do.
fn hada_usual_processes(): i64

# The kind called `word`, or 0.
fn hada_kind_named(word: cstring): i64

# How a file is to be made, as the command line or a rule says; each is 0 when it says nothing. `size` is the most
# texels that a side may have: the image is halved until it keeps to that. `levels` is how many levels the file may
# have. A source file needs a `title`, what its tables are called, and for an atlas its places in `atlas` and `names`.
# `cutoff` is the opacity from which on a game shows a color, for one that keeps its size (src/cutout.cyr), or 0. `stop`
# is 0, or the address of a number that another thread sets to 1 when nobody waits for the file any more.
struct HadaHow { effort; format; jobs; size; levels; title; atlas; names; cutoff: f64; stop; }

# The name of a format.
fn hada_format_name(format): cstring

# What a file holds: the width and height of its first level, how many levels, and its format. Only a KTX2 file has the
# last two. `as` is a HadaAs.
struct HadaMade { width; height; levels; format; bytes; as; }

# Makes a file of `im`, taken for `kind`, in `out`, which holds nothing yet; to be freed with hada_bytes_drop. `as` is a
# HadaAs. What it holds is noted in `told`. An error code.
fn hada_make(im: *HadaImage, kind, as, h: *HadaHow, out: *HadaBytes, told: *HadaMade): i64

# What sort of file it is: its block format, "PNG" or "Cyrius".
fn hada_made_name(told: *HadaMade): cstring

# The HadaAs for a file called `path`, or 0.
fn hada_as_named(path: cstring): i64
```

## convert

From the file of an image to the file that a game loads, both in memory: what `hada convert` does with
files. It is for an engine that prepares its images itself and says how in words of its own, as kiran does (ADR 0025).

```cyrius
var h: HadaHow;
var bad = hada_how_asked(&h, "bc7", 3, 80, 1);               # once, for all images
...
bad = hada_convert(bytes, size, HADA_COLOR, &h, &out, &told);
```

```cyrius
# From which quality on an image is made with HADA_NORMAL, and from which with HADA_BEST.
const HADA_QUALITY_NORMAL = 50;

const HADA_QUALITY_BEST = 95;

# The HadaEffort for a quality from 0 to 100, or 0 for any other number.
fn hada_effort_for(quality): i64

# The HadaFormat that the `n` bytes at `word` name, as "bc7" does, or 0.
fn hada_format_named(word, n): i64

# Fills `h` with what an engine asks for: the format that the `n` bytes at `format` name, or with `n` 0 the one that
# suits each image; a `quality` from 0 to 100; and every smaller copy of an image, or with `mipmaps` 0 none. An error
# code.
fn hada_how_asked(h: *HadaHow, format, n, quality, mipmaps): i64

# Turns the PNG, JPEG, BMP or GIF in the `size` bytes at `bytes`, taken for `kind`, into a KTX2 file in `out`, which
# holds nothing yet; to be freed with hada_bytes_drop. `h` says how, and `told` then has what the file holds. An error
# code.
#
# The format in `h` is meant for many images, so one that can't be stored in it gets the format that suits it, and
# `told` names that: BC3 in the place of BC1 for colors with transparency, and for a kind that the format can't hold the
# one that hada_options takes. hada_make refuses such a wish.
fn hada_convert(bytes, size, kind, h: *HadaHow, out: *HadaBytes, told: *HadaMade): i64
```

## path

Paths as texts, what lies in a folder and below it, and whether a path leads out of another folder.

Nothing here takes memory for good: a build that follows a folder (src/watch.cyr) lists it again and again.

```cyrius
# The folder that the file `path` lies in, as a text of its own: "." for one without a folder. 0 when memory is refused.
fn hada_folder_of(path: cstring): i64

# 1 when `path` has the ending of an image that can be read, in small or capital letters.
fn hada_is_image(path: cstring): i64

# Paths, `count` at `list`, with `room` for more. Each is a text of its own. `lost` is 1 once memory was refused.
struct HadaPaths { list; count; room; lost; }

# Makes `l` an empty list. Call it on a new record before anything else.
fn hada_paths_init(l: *HadaPaths): i64

# Path `i` of `l`, from 0.
fn hada_paths_at(l: *HadaPaths, i): cstring

# Frees `l` and the paths in it, and leaves it empty.
fn hada_paths_drop(l: *HadaPaths): i64

# Finds every image in `folder` and below, in the order of their names: their paths go to `paths` and, of the folders
# that can't be read, to `failed`. Both are to be freed with hada_paths_drop either way. An error code: HADA_ERR_FOLDER
# when some can't be read, and HADA_ERR_MEMORY. A link to a folder is not followed.
fn hada_images_in(folder: cstring, paths: *HadaPaths, failed: *HadaPaths): i64
```

## rules

Which image is to be treated how: a file in CYML or TOML with rules by name or folder.

```cyml
from = "textures"          # where the images are, seen from this file
to = "build/textures"      # where the files go

[[rule]]
match = "*"
kind = "color"

[[rule]]
match = "*-bumps.png"
kind = "normal"
from = "height"

[[atlas]]
file = "icons"             # icons.ktx2, and icons.json with the places
match = "icons/"
kind = "color"

[[pack]]
file = "*-orm"             # steel-orm.ktx2, for every surface that has these images
roughness = "*-rough.png"
metalness = "*-metal.png"

[[rule]]
match = "walls/"
repeats = true             # hada check looks whether its edges meet

[[texture]]
file = "wood/oak"          # wood/oak-color.ktx2, wood/oak-normal.ktx2 and wood/oak-orm.ktx2
program = "build/oak"      # a computed texture (src/run.cyr), seen from this file
set = { rings = 14, size = 1024 }
```

Below a line `---` a CYML file has room for notes in Markdown, which hada doesn't read.

Every rule that matches an image counts, from the first to the last, and a later one replaces only what it names. A
key that doesn't exist is an error, so that a slip of the pen can't go unnoticed. An image that an atlas matches goes
into the first such atlas and becomes no file of its own. So does one that is packed: the first pack whose images are
all there takes them.

```cyrius
# What a file becomes.
enum HadaAs {
    HADA_AS_KTX2 = 1;
    HADA_AS_PNG = 2;
    HADA_AS_SOURCE = 3;              # a source file in Cyrius (src/source.cyr)
}

# What a table of the file is.
enum HadaRuleSort {
    HADA_IS_RULE = 0;
    HADA_IS_ATLAS = 1;
    HADA_IS_PACK = 2;
    HADA_IS_TEXTURE = 3;
}

# One rule: which images it is for, and what it says of them. `size` is the most texels a side may have, or 0. `slopes`
# is 1 when the image holds heights that a normal map is to be made from, `depth` and `once` as hada_normals takes them.
# `repeats` is 1 when the rule says that the image repeats, so that its edges have to meet; it is the opposite of
# `once`, and both are 0 when nothing was said. `cutoff` is the opacity from which on a game shows a color, or 0.
# An atlas is a rule too: `file` is the name of its file without the ending, and `gap` the width of the borders. So is a
# pack: `maps` are the names of its images, occlusion, roughness and metalness, and for one that is 0 the byte in
# `values` holds everywhere. These names and `file` have one * each, for what the surface is called, or none. And so is
# a texture: `program` is the program that computes it, and `sets` are `many` words, texts such as "rings=14".
struct HadaRule { pattern; says; kind; effort; format; size; as; slopes; depth: f64; once; repeats; cutoff: f64; skip;
    file; gap; maps: i64[3]; values: i64[3]; program; sets; many; }

# The rules, `count` at `list`, the `atlases` at `sheets`, the `packs` at `bundles`, the `textures` at `crafts`, and the
# two folders as the file names them. `from` is 0 when there are only textures. When reading failed, `why` says why,
# `word` which key it was, or 0, and `rule` in which table of its `sort` (a HadaRuleSort), from 1, or 0. Or else `line`
# is the line of the file, or 0.
struct HadaRules { list; count; sheets; atlases; bundles; packs; crafts; textures; from; to; why; word; rule; sort;
    line; }

# Rule `i`, from 0.
fn hada_rule(r: *HadaRules, i): *HadaRule

# Atlas `i`, from 0.
fn hada_sheet(r: *HadaRules, i): *HadaRule

# Pack `i`, from 0.
fn hada_bundle(r: *HadaRules, i): *HadaRule

# Texture `i`, from 0.
fn hada_craft(r: *HadaRules, i): *HadaRule

# What a table is called in the file: "rule", "atlas", "pack" or "texture".
fn hada_sort_name(sort): cstring

# Makes `r` an empty set of rules. Call it on a new record before anything else.
fn hada_rules_init(r: *HadaRules): i64

# Frees what `r` holds and leaves it empty.
fn hada_rules_drop(r: *HadaRules): i64

# 1 when an image is one that `pattern` means. `path` is where it lies, seen from the folder of the images, with /
# between folders. A pattern without / looks at the name alone, wherever the image lies; one with / at the whole path;
# and one that ends in / means all that lies in that folder and below.
fn hada_matches(pattern: cstring, path: cstring): i64

# Reads the rules in the `len` bytes at `bytes` into `r`, which holds nothing yet; to be freed with hada_rules_drop
# either way. An error code; for HADA_ERR_RULES `r` says what is wrong and where.
fn hada_rules_parse(r: *HadaRules, bytes, len): i64

# The same with the file `path`.
fn hada_rules_read(r: *HadaRules, path: cstring): i64

# What the rules say together of the image at `path`, seen from the folder of the images: into `out`, whose `says` tells
# what any of them named.
fn hada_rules_for(r: *HadaRules, path: cstring, out: *HadaRule): i64

# The number of the atlas that the image at `path` goes into, from 0, or -1.
fn hada_sheet_for(r: *HadaRules, path: cstring): i64
```

## state

What a folder of files was made from, so that only what has changed is made again.

Beside the files lies one called hada.state, with a line for each: the SHA-256 of all that went into it, that of the
file itself, and its path. Into a file go the image, what the rules say about it, and the version of hada. A file is
left alone when both still hold.

```cyrius
# The version, as VERSION has it: a new one makes every file again. The gate compares them.
fn hada_version(): cstring

# One file as it was made: its path seen from the folder, and the two digests, 32 bytes each. `planned` is 1 when a job
# of today makes it as well, `gone` 1 when it isn't there any more, and `pruned` 1 when hada_prune took it away.
struct HadaKept { file; planned; gone; pruned; key: u8[32]; sum: u8[32]; }

# The files of the last time, in the order of their paths.
struct HadaState { list; count; }

# File `i` of the last time, from 0.
fn hada_kept(s: *HadaState, i): *HadaKept

# Makes `s` an empty state. Call it on a new record before anything else.
fn hada_state_init(s: *HadaState): i64

# Frees what `s` holds and leaves it empty.
fn hada_state_drop(s: *HadaState): i64

# The number of the file `file` among those of the last time, or -1.
fn hada_state_find(s: *HadaState, file: cstring): i64

# Reads the state in the folder `folder` into `s`, which holds nothing yet; to be freed with hada_state_drop. When there
# is none, or it makes no sense, `s` stays empty and every file is made again.
fn hada_state_read(s: *HadaState, folder: cstring): i64
```

## program

Starting the program of a computed texture (src/run.cyr) and taking over the files that it makes.

A file of rules may come from a stranger, so no program is started unless whoever builds has said so: that is what
`allowed` is for (ADR 0018). It is started by its path and without a shell, as

```cyml
PROGRAM build FOLDER --effort normal --jobs 8 --set rings=14
```

into a new, empty folder. There it has to make three files that end in -color, -normal and -orm. They are looked at,
taken into memory, and the folder is gone again.

```cyrius
# A program: its path to open, the folder for the files, and its parameters, `many` words at `sets`. `allowed` is 1 when
# it may be started. `waiting` has a bit for each map that is still to be handed on, `same` is 1 when all of them were
# made before, and `error` is what went wrong. `maps` are its files, color, normals and orm, and `said` is the first
# line of what it said when it failed.
struct HadaProgram { path; folder; sets; many; allowed; waiting; same; error; maps: HadaBytes[3]; said: u8[400]; }

# What it said when it failed, or an empty text.
fn hada_program_said(g: *HadaProgram): cstring

# Takes away what builds that were stopped have left in `folder`: how many. A link is none of them, wherever it leads.
fn hada_prune_parts(folder: cstring): i64

# What the file `file`, written `as` a HadaAs, says of itself, into `told`: 1, or 0 when it is no such file.
fn hada_file_told(file: *HadaBytes, as, told: *HadaMade): i64
```

## folder

All images of a folder at once, as rules say (src/rules.cyr).

First comes a plan: which image becomes which file, and how. It finds what can't work, such as an image that no rule
gives a kind, before anything is written. Then each job of the plan is done.

```cyrius
# How far a job is.
enum HadaJobState {
    HADA_JOB_WAITS = 0;              # not done yet
    HADA_JOB_MADE = 1;               # its file was made
    HADA_JOB_SAME = 2;               # its file was made before, and nothing has changed
    HADA_JOB_FAILED = 3;             # its `error` says why
}

# One image and the file that it becomes. `name` is the image's path seen from the folder of the images, and `file` the
# file's seen from the folder of the files. `from` and `to` are paths to open. `error` is what is wrong with it, and
# `made` what became of it; of a file that is the same only the bytes are known. `key` and `sum` are the digests of
# what went into it and of the file (src/state.cyr).
#
# An atlas is a job of `count` images: their paths to open are the words at `paths`, and their names without the ending
# those at `names`. `gap` is the width of the borders. Its table is the file `table`, a path to open, `places` seen from
# the folder, with the digest `second`. For it `name` is that of the atlas, and `from` the image that is at fault.
#
# So is a pack, without names and a table. Of its three channels `maps` says which image each comes from, from 1, or 0
# for the byte in `values`. An image that isn't there is one of its images too: it is the one at fault.
#
# `repeats` has a bit for each image, from the lowest, that is 1 when the rules say that it repeats. `cutoff` is the
# opacity from which on a game shows a color, or 0.
#
# `stop` is 0, or the address of a number that another thread sets to 1 when nobody waits for the file any more.
#
# A computed texture is three jobs, one behind the other, for color, normals and orm: `map` 0, 1 and 2. They share one
# `program`, whose path is `from`, and the first that isn't as it was before starts it for all.
struct HadaJob { name; file; from; to; kind; effort; format; size; as; slopes; depth: f64; once; state; error;
    made: HadaMade; key: u8[32]; sum: u8[32]; count; paths; names; gap; table; places; second: u8[32];
    maps: i64[3]; values: i64[3]; repeats; cutoff: f64;
    program: *HadaProgram; map; stop; }

# The jobs, `count` at `list`, in the order of their names. `to` is the folder for the files. `skipped` images were left
# out by a rule, and `wrong` jobs have an error. For HADA_ERR_FOLDER and HADA_ERR_LEAVES `where` is the folder at fault.
# The `textures` programs at `programs` make the computed textures. They are started only when `starts` is 1: set it
# before the rules are planned, and only when whoever builds has said so. The same goes for `outside`: with 0 the files
# have to go to the folder of the rules or one below it, and not through a link (ADR 0027).
struct HadaPlan { list; count; to; skipped; wrong; where; programs; textures; starts; outside; }

# Job `i`, from 0.
fn hada_job(p: *HadaPlan, i): *HadaJob

# What became of a job.
fn hada_job_made(j: *HadaJob): *HadaMade

# Makes `p` an empty plan, which starts no program and writes nothing outside. Call it on a new record before anything
# else.
fn hada_plan_init(p: *HadaPlan): i64

# Frees what `p` holds and leaves it empty.
fn hada_plan_drop(p: *HadaPlan): i64

# Plans into `p`, which holds nothing yet, what the rules `r` say of all images. `base` is the folder that the rules'
# own folders are seen from. To be freed with hada_plan_drop either way. An error code: for HADA_ERR_RULES `r` says
# what is wrong. Jobs that can't work have an error of their own, and are counted in p.wrong.
fn hada_plan(p: *HadaPlan, r: *HadaRules, base: cstring): i64

# How many images job `j` has. A computed texture has none.
fn hada_job_images(j: *HadaJob): i64

# The path of its image `i`, from 0.
fn hada_job_image(j: *HadaJob, i): cstring

# What looks wrong about image `i` of job `j`, as hada_check has it, into `found`: it is taken for what the rules make
# of it. An error code when it can't be read.
#
# Heights that a normal map is made from are heights, and what is packed is a single number. The sides have to be
# multiples of 4 only in a KTX2 file, and there after the image was halved to its `size`. In an atlas they never do.
fn hada_check_job(j: *HadaJob, i, found: *i64): i64

# Does job `j` with `processes` at work, unless `before` knows its file and nothing has changed; with `before` 0 it is
# made in any case. An error code, which it notes in the job, as it does its state. With `processes` 0 there is one, and
# it leaves a large job waiting. So does a job that is stopped, whose file stays as it was: HADA_ERR_STOPPED is no error
# of the job.
fn hada_do(j: *HadaJob, before: *HadaState, processes): i64

# Does the small ones among the next jobs of `p`, from number `from` on, several at a time in `processes`: up to which
# number it went. Large ones are left waiting for hada_do, as are all where there is only one process. A small file
# takes less time to make than to be put safely on the disk, and that goes on side by side.
fn hada_do_small(p: *HadaPlan, from, before: *HadaState, processes): i64

# Notes in `before` which of its files a job of `p` makes, and which are gone. The others are left over: their images,
# or the rules for them, are no more. How many those are.
fn hada_left_over(p: *HadaPlan, before: *HadaState): i64

# Takes a file away that is left over, if it is still the one that was made here: 1, or 0 when it is another by now or
# can't be taken away.
fn hada_prune(p: *HadaPlan, k: *HadaKept): i64

# Writes the state of the folder: every file that `p` has made or found the same, and of `before` those that wait for
# their job or are left over. Nothing is written when that is what the file says already. An error code.
fn hada_state_write(p: *HadaPlan, before: *HadaState): i64
```

## build

A whole folder as one call: the rules are read, everything is planned, what has changed is made, and it is
noted for the next time. `hada build` is this call and what it says about it (ADR 0022).

```cyrius
var b: HadaBuild;
hada_build_init(&b);
var bad = hada_build(&b, "hada.cyml");
... b.made, b.same, b.failed ...
hada_build_drop(&b);
```

A window begins it with hada_build_start, asks hada_build_busy for each picture that it draws, and shows `done` of
`count`. hada_build_stop ends it early. What was made until then stays and isn't made again.

hada_build_follow in their place builds again whenever an image or a rule changes, for as long as the window is open.

```cyrius
# How far a build is.
enum HadaBuildStage {
    HADA_BUILD_PLANS = 0;            # it reads the rules and looks at the folder
    HADA_BUILD_MAKES = 1;            # it makes files
    HADA_BUILD_ENDED = 2;            # every job is done, whether its file was made or not
}

# A build. Set the first ones before it begins, or leave them 0. `effort` is one for all files, a HadaEffort, or 0 for
# what the rules say. `processes` share the work, or as many as usual with 0. `again` 1 makes every file, also those
# that haven't changed, `prune` 1 takes away what is left over, and `programs` 1 allows it to start those that the rules
# name: only when whoever builds has said so (ADR 0018). In the same way `outside` 1 allows files outside of the folder
# of the rules, and through links (ADR 0027). tell(it, j, k) is called for each job that is done, a HadaJob at `j`, and
# after them for each file that is left over, a HadaKept at `k`; the other one is 0. `tell` may be 0.
#
# The rest is what came of it. `done` of `count` jobs are done, in the order of the plan. `made` files were made, `same`
# had not changed, and `failed` jobs have an error. Of files that no image becomes any more `left` are still there, and
# `removed` are not. `error` is what hada_build gave back, and `stage` a HadaBuildStage. `watch` is there while somebody
# follows it.
struct HadaBuild { effort; processes; again; prune; programs; outside; tell; it; watch: *HadaWatch; done; count; made;
    same; failed; left; removed; error; stage; rules: HadaRules; plan: HadaPlan; before: HadaState; stop; thread; apart;
    path; reached; planned; ended; told; }

# The rules of `b`. After HADA_ERR_RULES they say what is wrong with them.
fn hada_build_rules(b: *HadaBuild): *HadaRules

# Its plan. The first `done` jobs in it have ended; look at no others while it runs.
fn hada_build_plan(b: *HadaBuild): *HadaPlan

# Makes `b` a build that hasn't begun, with every setting 0. Call it on a new record before anything else.
fn hada_build_init(b: *HadaBuild): i64

# Builds what the rules in the file `path` say, and comes back when that is done. An error code: what kept it from
# building at all, or from noting what it made. Jobs that failed are no such error: `failed` counts them. With a hole in
# the plan, such as an image that no rule gives a kind, nothing is made, and `failed` counts the holes.
fn hada_build(b: *HadaBuild, path: cstring): i64

# Begins to build what the rules in the file `path` say, in a thread of its own, and comes back at once: an error code
# when it can't begin. `tell` is called in that thread. While it runs, leave the settings alone and compress nothing
# else in this program: only one can at a time (docs/architecture/002). Textures may be made.
fn hada_build_start(b: *HadaBuild, path: cstring): i64

# 1 as long as a build that was started is running, with what is `done` by now. When it is 0, `error` says how it ended,
# and all the rest is there.
fn hada_build_busy(b: *HadaBuild): i64

# Builds what the rules in the file `path` say, and again whenever something changes: the rules, an image, a program, or
# which files are there. To be called for each picture that a window draws; it never waits. 1 when a build has ended.
# What came of it is in `b` until the next call: load the files of the jobs that are HADA_JOB_MADE. The first time that
# is also a build in which nothing had to be made.
#
# A change is built once a file has been left alone for a moment, about half a second after it was saved. While it
# builds, the same holds as for hada_build_start. hada_build_drop ends it.
fn hada_build_follow(b: *HadaBuild, path: cstring): i64

# Asks a build to end soon, and doesn't wait for it: `error` will be HADA_ERR_STOPPED, unless it was done by then. For
# another thread than the one that builds, or for `tell`. An image is left as it is in the middle of it; only a program
# that makes a texture is waited for.
fn hada_build_stop(b: *HadaBuild): i64

# Frees what `b` holds. One that is running is ended first.
fn hada_build_drop(b: *HadaBuild): i64
```

## params

The parameters of a computed texture: named numbers with a range, a default and a line of help, as a
model of katachi has them.

A texture declares them first and reads them when it is made. In between, the command line may change them. The first
error is kept.

```cyrius
# One of them: its name and what it does, 1 at `whole` when only whole numbers will do, its value, its default, and the
# smallest and largest it may be.
struct HadaParam { name: cstring; help: cstring; whole; value: f64; initial: f64; low: f64; high: f64; }

# `list` has `count` of them. `missing` is the name that was read without having been declared. `changes` counts how
# often a value became another one.
struct HadaParams { list; count; error; missing; changes; }

# Parameter `i` of `p`, from 0, to be looked at, or 0 when there are not so many. For a window that shows them all, in
# the order in which they were declared.
fn hada_param_about(p: *HadaParams, i): *HadaParam

# Makes `p` an empty list. Call it on a new record before anything else.
fn hada_params_init(p: *HadaParams): i64

# Frees what `p` holds and makes it empty. Names and help are the caller's own texts and stay.
fn hada_params_drop(p: *HadaParams): i64

# Declares a number: its name (letters, digits, _ and -), its default, and the smallest and largest it may be.
fn hada_number(p: *HadaParams, name: cstring, initial: f64, low: f64, high: f64, help: cstring): i64

# Declares a whole number, such as a count of rings.
fn hada_whole(p: *HadaParams, name: cstring, initial, low, high, help: cstring): i64

# The value of parameter `name`. One that was never declared gives 0 and is an error of the list.
fn hada_param(p: *HadaParams, name: cstring): f64

# The same as an integer, for a parameter declared with hada_whole.
fn hada_param_whole(p: *HadaParams, name: cstring): i64

# Gives parameter `name` the value `x`, as a slider does. An error code; on an error the list is as it was, and not in
# error itself.
fn hada_param_set(p: *HadaParams, name: cstring, x: f64): i64

# Sets a parameter from the text "name=value". An error code; on an error the list is as it was, and not in error
# itself: the text came from outside.
fn hada_set(p: *HadaParams, text: cstring): i64
```

## material

All maps of a surface at once, computed texel by texel: its color, its bumps, and occlusion, roughness
and metalness.

A function describes one texel. It gets the place and says what is there. The bumps come from the heights that it
gives, which are never rounded to bytes on the way.

A texel doesn't know its neighbours. What needs them, such as light that doesn't reach into a corner, paint that is
worn off at an edge, or dirt that gathers in a joint, takes a second function: one that gives only the heights, and
goes through all of them first (ADR 0019).

```cyrius
# One texel. The place is (u, v), from 0 to 1 across and down. The color is light, not bytes, each from 0 to 1.
# `height` counts as in a height map: 1 lies the material's depth above 0. The rest is from 0 to 1.
#
# When the heights were made first, `height` is set already. `open` says how much of the light of an even sky reaches
# the place, from 0 to 1, and `bend` how it lies among its surroundings: from -1 deep in a corner over 0 on a plane,
# even a slanted one, to 1 on a sharp edge. Otherwise they are 1 and 0.
struct HadaTexel { u: f64; v: f64; red: f64; green: f64; blue: f64; height: f64; occlusion: f64; roughness: f64;
    metalness: f64; open: f64; bend: f64; }

# The maps, `side` texels wide and high. `depth` is how far a height of 1 lies above 0, as a part of the width (ADR
# 0010); 0 is a flat surface. `seed` and `side` come from the parameters. `heights` are numbers, and so are those at
# `shape`, which were made first, or 0. `reach` is how far a texel looks around in them, as a part of the width. `error`
# is the first thing that went wrong. `processes` is how many threads share the work, from 1 to HADA_MAX_PROCESSES.
# `stop` is 0, or the address of a number that another thread sets to 1 when nobody waits for the maps any more; the
# error is HADA_ERR_STOPPED then.
struct HadaMaterial { side; seed; depth: f64; processes; error; color: HadaImage; orm: HadaImage; heights; shape;
    reach: f64; stop; }

# The images in a material.
fn hada_material_color(m: *HadaMaterial): *HadaImage

# Occlusion, roughness and metalness.
fn hada_material_orm(m: *HadaMaterial): *HadaImage

# Makes `m` a material of `side` by `side` texels without anything on it. Call it on a new record before anything else.
fn hada_material_init(m: *HadaMaterial, side): i64

# Frees what `m` holds and leaves it without anything on it.
fn hada_material_drop(m: *HadaMaterial): i64

# Gives the texel the color `rgb`, written 0xRRGGBB as everywhere, in sRGB.
fn hada_paint(t: *HadaTexel, rgb): i64

# Moves the texel's color towards `rgb`: not at all with `part` 0, all the way with 1. Mixed as light.
fn hada_blend(t: *HadaTexel, rgb, part: f64): i64

# Makes the texel's color `times` as light.
fn hada_shade(t: *HadaTexel, times: f64): i64

# Computes the heights of `m` before anything else: shape(t, it) is called for each texel and gives its `height`, and
# nothing else of it counts. hada_fill then knows for every texel how it lies among the others, as far as m.reach. Set
# that and m.depth before. An error code.
fn hada_shape(m: *HadaMaterial, shape, it): i64

# Computes every texel of `m`: texel(t, it) is called for each with its place in `t`, a HadaTexel, and says what is
# there. `it` is what the caller passes on, such as the address of its parameters. Texels are computed in any order and
# in several threads, so the function must not remember anything from one to the next, nor write to anything but `t`.
# Heights that hada_shape has made are used once. An error code.
fn hada_fill(m: *HadaMaterial, texel, it): i64

# Makes `out`, which holds nothing yet, the normal map of `m`; to be freed with hada_image_drop. An error code.
fn hada_material_normals(m: *HadaMaterial, out: *HadaImage): i64
```

## texture

A computed texture inside another program, such as a window with a slider for each parameter. It asks
which parameters there are, changes them, and gets the maps in memory: no file, no command line, and nothing printed
(ADR 0020).

```cyrius
var t: HadaTexture;
var bad = oak_texture(&t);                         # of the file oak.cyr
if (bad == HADA_ERR_NONE) { bad = hada_param_set(hada_texture_params(&t), "rings", 20.0); }
if (bad == HADA_ERR_NONE) { bad = hada_texture_make(&t); }
... hada_texture_map(&t, HADA_COLOR) ...
hada_texture_drop(&t);
```

A window doesn't wait. It calls hada_texture_follow for each picture that it draws, which gives small maps while a
slider moves and large ones once it rests, made by other threads in the meantime (ADR 0021).

The commands of a texture's own program work in the same way (src/run.cyr), so both get the same bytes.

```cyrius
# A texture called `title`. `processes` is how many threads share the work, from 1 to HADA_MAX_PROCESSES, or 0 for as
# many as usual. Its maps are those of the last time that it was made. `error` says how the last try ended.
#
# For hada_texture_follow: `small` is how many texels wide the maps are at most while parameters change, or 0 to have
# them always at full size. `run` is what is being made, a HadaRun, or 0. `made` tells the parameters of the last try
# from others, and `side` is how wide its maps are.
struct HadaTexture { title: cstring; build; processes; params: HadaParams; color: HadaImage; normal: HadaImage;
    orm: HadaImage; error; small; run; made; side; }

# The parameters of `t`: `count` of them, to be looked at with hada_param_about and changed with hada_param_set.
fn hada_texture_params(t: *HadaTexture): *HadaParams

# One map of `t`: HADA_COLOR, HADA_NORMAL, or HADA_ORM for occlusion, roughness and metalness. It stays with the
# texture, and the next time that this is made there is another one. 0 for another kind, and before the first time.
fn hada_texture_map(t: *HadaTexture, kind): *HadaImage

# Frees what `t` holds, and leaves it without parameters and maps. What is being made is stopped.
fn hada_texture_drop(t: *HadaTexture): i64

# Makes `t`, a new record, the texture of these two functions: declare(p) declares its parameters, and may be 0;
# build(m, p) reads them and fills the material. `title` has to stay. Nothing is computed yet. An error code; on an
# error `t` holds nothing.
fn hada_texture(t: *HadaTexture, title: cstring, declare, build): i64

# Computes the maps of `t` with its parameters as they are now, at full size, and comes back when they are there. An
# error code; on an error the maps of the last time stay. With HADA_ERR_PARAM_UNKNOWN, `missing` of the parameters is
# the name that the texture reads and never declared.
fn hada_texture_make(t: *HadaTexture): i64

# 1 as long as hada_texture_follow has something to do. When it is 0 a window can sleep until its user does something.
fn hada_texture_busy(t: *HadaTexture): i64

# Lets the maps of `t` follow its parameters, without waiting: to be called for each picture that a window draws. 1 when
# there is something new to show, which is other maps, or with an `error` in `t` what is wrong with these parameters.
#
# After a change the maps are at most `small` texels wide, so that they come soon. Once they are there, those at full
# size are begun. Another change stops these, but never small ones: while a slider keeps moving there has to be
# something to see.
fn hada_texture_follow(t: *HadaTexture): i64
```

## run

The commands that every computed texture has. Its program ends with

```cyrius
var r = hada_main("oak", &declare, &build);
sys_exit_group(r);
```

where `declare(p)` declares its parameters, and `build(m, p)` reads them and fills the material:

```cyml
oak params [--json] [--set NAME=VALUE]...    the parameters
oak check [--set NAME=VALUE]...              do all its maps repeat without a seam?
oak build FOLDER [--png] [--effort draft|normal|best] [--jobs N] [--set NAME=VALUE]...
```

build writes oak-color, oak-normal and oak-orm into the folder, as .ktx2 files or, with --png, as PNG for glTF. Two
parameters are always there: `size`, the width and height in texels, and `seed`, for another texture of the same sort.

The exit code is 0, 1 when the texture or a file failed or something is wrong with it, and 2 when the command line is
wrong.

```cyrius
# Runs the texture called `title`, which its files are named after: the exit code. `declare` and `build` are the
# addresses of its two functions; the first may be 0.
fn hada_main(title: cstring, declare, build): i64
```
