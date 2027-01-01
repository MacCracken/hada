# hada

**hada** (肌, Japanese: skin, the surface of a thing) is a [Cyrius](https://github.com/MacCracken/cyrius) library and command that turn painted or
computed images into the textures a game loads: with mipmaps, compressed for the graphics card, and checked.

> **Status: 0.8.0.** Colors, normal maps, roughness with metalness, heights and masks work, from the command and as a library, and normal maps
> from heights. Images are checked and textures computed, and one build makes a whole folder by rules: images, packed maps, atlases and computed textures.
> A window can follow all of it: textures change while a slider moves, and a build says how far it is
> ([roadmap](docs/development/roadmap.md)). Names may still change before 1.0.

## The command

```sh
cyrius build                                      # build/hada
build/hada convert oak.png oak.ktx2 --kind color  # every mipmap, BC7, one file
build/hada convert bumps.png bumps.ktx2 --kind normal
build/hada convert stones.png stones.ktx2 --kind normal --from height --depth 0.03
build/hada pack steel.ktx2 --roughness scratches.png --metalness 1
```

A name that ends in `.png` gives a PNG file instead, for glTF. One that ends in `.cyr` gives a Cyrius source file with the texels as a table, for programs that
can't load a file.

| `--kind` | The image holds | Becomes |
|---|---|---|
| `color` | colors in sRGB, perhaps with opacity | BC7 in sRGB; a draft BC1 or BC3 |
| `normal` | a normal map, y pointing up as in glTF | BC5: x and y, and the game works out z |
| `orm` | occlusion, roughness and metalness in red, green and blue, as in glTF | BC7; a draft BC1 |
| `height` | a height, in red | BC4 |
| `mask` | any other single number, in red | BC4 |

The kind is never guessed, and has to be given. It decides how the mipmaps are averaged: colors as light, normals as directions that are made unit length
again, all others as plain numbers. Only colors keep an opacity.

**A normal map from heights**: `--from height`. White lies `--depth` above black, as a part of the image's width, 0.02 unless told otherwise. Below 0 it lies deeper.
For a gentle slope save the heights as a PNG with 16 bits: with 8 it comes in steps.
The image is taken to repeat; `--once` says that it doesn't.

**Several maps in one**: `hada pack` makes an image of kind `orm`. `--roughness`, `--occlusion` and `--metalness` each take an image, whose red channel counts, or
a number from 0 to 1. Without them nothing is hidden and nothing is metal; roughness has to be given.

**Cut-outs that keep their size**: a leaf or a fence gets thinner in every smaller copy, as thin parts fade below the opacity from which on the game shows them. Say which
that is, and each copy shows as much as the image does: `--cutoff 0.5`, the same as glTF's `alphaCutoff`.

**What looks wrong**: `hada check`, for images or whole folders. The exit code is 1 when it finds something.

```sh
build/hada check bricks.png --kind color --repeats
build/hada check textures/normals --kind normal
build/hada check hada.cyml                        # every image as the kind that the rules give it
```

It names sides that are no multiples of 4, an image that looks like another kind, a normal map whose y points down, and with `--repeats` edges that don't
meet. Without `--kind` it looks at sizes and edges only.

**Many small images in one**: `hada atlas icons.ktx2 icons/ --kind color`. Beside it, `icons.json` says where each lies. No texel mixes two of them, at any level.

**A whole folder**: `hada build` makes all textures of a game, as the rules in `hada.cyml` or `hada.toml` say: what kind an image is by its name or folder, how large it may be,
with how much effort, and which images are packed into one. Computed textures go along with `--programs`, and files that go to another folder than that of the rules with `--outside`. A second build makes only what has changed. [A whole folder](docs/guides/a-whole-folder.md) shows how.

| Option, for `.ktx2` | Does |
|---|---|
| `--effort draft`, `normal` or `best` | how much work to put in; normal unless told otherwise |
| `--format bc7` | another format than the one that suits the kind and the effort: `bc1`, `bc3`, `bc4`, `bc5` or `bc7`, if it can hold the kind |
| `--size 512` | halves the image until no side has more texels. For `.png` too |
| `--jobs 4` | how many processes, or threads for a computed texture, share the work: up to 8 by itself. The file is the same with any number |

It reads PNG, JPEG, BMP and GIF up to 8192 texels a side. Width and height have to be multiples of 4, or no program that draws through WebGPU could load the
file. The exit code is 0, 1 when the image or the file failed or `check` found something, and 2 when the command line is wrong.

## A computed texture

It is a small program with parameters, which gives the color, the bumps and the roughness of a surface together and repeats without a seam:

```sh
cyrius build examples/oak.cyr build/oak
build/oak params
build/oak build out/ --set rings=20               # oak-color.ktx2, oak-normal.ktx2, oak-orm.ktx2
```

| ![Oak](docs/images/oak.png) | ![Stone](docs/images/stone.png) | ![Steel](docs/images/steel.png) | ![Cloth](docs/images/cloth.png) |
|---|---|---|---|
| [oak](examples/oak.cyr) | [stone](examples/stone.cyr) | [steel](examples/steel.cyr) | [cloth](examples/cloth.cyr) |

[Writing a texture](docs/guides/writing-a-texture.md) shows how, and [Patterns](docs/guides/patterns.md) what there is to compute with. Another program, such as a window
with sliders, can [include it](docs/guides/in-another-program.md) and get the maps in memory. These textures sit beside
the models of [katachi](https://github.com/MacCracken/katachi) (形, form), whose stool is made of this oak, with a cushion of this cloth.

## As a library

In the `cyrius.cyml` of your project:

```cyml
[deps.hada]
git = "https://github.com/MacCracken/hada.git"
tag = "0.8.0"
modules = ["dist/hada.cyr"]
```

```cyrius
var im: HadaImage;
var m: HadaMipmaps;
var file: HadaBytes;
hada_image_init(&im);
hada_mipmaps_init(&m);
hada_bytes_init(&file);
var bad = hada_read(&im, "oak.png", 0);                         # 0: the usual limits on size and memory
if (bad == HADA_ERR_NONE) { bad = hada_mipmaps(&im, HADA_COLOR, &m); }
if (bad == HADA_ERR_NONE) {
    var o: HadaOptions;
    hada_options(&o, &m, HADA_NORMAL);
    bad = hada_ktx2(&m, &o, &file);
}
if (bad == HADA_ERR_NONE) { bad = hada_save(&file, "oak.ktx2"); }
if (bad != HADA_ERR_NONE) { println(hada_error_text(bad)); }
hada_bytes_drop(&file);
hada_mipmaps_drop(&m);
hada_image_drop(&im);
```

[The library from a program](docs/guides/from-a-program.md) goes on from here: several maps in one image, atlases, checks and rules. Every call is in the [reference](docs/reference.md).

A game with [kiran](https://github.com/MacCracken/kiran) can prepare its images with `hada_convert`, from bytes to bytes, as kiran's list of steps says, and build again while it runs:
[Textures in kiran](docs/guides/in-an-engine.md).

## Who does what

| Work | Project |
|---|---|
| Reading PNG, JPEG, BMP and GIF | [chitra](https://github.com/MacCracken/chitra) |
| Writing PNG | [selah](https://github.com/MacCracken/selah) |
| Checksums | [sigil](https://github.com/MacCracken/sigil) |
| Compressing, and loading KTX2 on the graphics card | [mabda](https://github.com/MacCracken/mabda) |
| **Mipmaps, maps, KTX2 files, checks, computed textures** | **hada** |
| Drawing | [soorat](https://github.com/MacCracken/soorat) |

## Documents

- [Plan](docs/development/plan.md): scope, design and measurements
- [Reference](docs/reference.md): every call, record and constant
- [Roadmap](docs/development/roadmap.md): the phases up to 1.0.0
- [Decisions](docs/adr/README.md) and [notes](docs/architecture/README.md)

## Build

```sh
cyrius deps
cyrius test                 # the suites
bash scripts/gates.sh       # everything CI runs, on three targets
```

## License

GPL-3.0-only, see [LICENSE](LICENSE).
