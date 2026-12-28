# hada

**hada** (肌, Japanese: skin, the surface of a thing) is a [Cyrius](https://github.com/MacCracken/cyrius) library and command that turn painted or
computed images into the textures a game loads: with mipmaps, compressed for the graphics card, and checked.

> **Status: just begun.** Color images work, from the command and as a library (M1). Normal maps and other kinds come next
> ([roadmap](docs/development/roadmap.md)).

## The command

```sh
cyrius build                                      # build/hada
build/hada convert oak.png oak.ktx2 --kind color  # every mipmap, BC7, one file
```

| Option | Does |
|---|---|
| `--kind color` | says what the image is. It is never guessed. The other kinds are to come |
| `--effort draft`, `normal` or `best` | how much work to put in; normal unless told otherwise |
| `--format bc1`, `bc3` or `bc7` | another format than the one that suits the kind and the effort |
| `--jobs 4` | how many processes share the work: up to 8 by itself. The file is the same with any number |

It reads PNG, JPEG, BMP and GIF up to 8192 texels a side. Width and height have to be multiples of 4, or no program that draws through WebGPU could load the
file. The exit code is 0, 1 when the image or the file failed, and 2 when the command line is wrong.

## What it will do besides

```sh
hada convert bumps.png bumps.ktx2 --kind normal --from height
hada check textures/                              # wrong sizes, wrong kinds, seams
```

The kind of an image decides how it is treated. Colors are averaged in linear light, normals are made unit length again on each mipmap, and roughness is
never treated as a color.

Textures can also be computed, by small programs with parameters. They sit beside the models of [katachi](https://github.com/MacCracken/katachi) (形,
form), whose stool is to be the first thing made of oak.

## As a library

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

## Who does what

| Work | Project |
|---|---|
| Reading PNG, JPEG, BMP and GIF | [chitra](https://github.com/MacCracken/chitra) |
| Writing PNG | [selah](https://github.com/MacCracken/selah) |
| Compressing, and loading KTX2 on the graphics card | [mabda](https://github.com/MacCracken/mabda) |
| **Mipmaps, maps, KTX2 files, checks, computed textures** | **hada** |
| Drawing | [soorat](https://github.com/MacCracken/soorat) |

## Documents

- [Plan](docs/development/plan.md): scope, design and measurements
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
