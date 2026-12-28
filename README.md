# hada

**hada** (肌, Japanese: skin, the surface of a thing) is a [Cyrius](https://github.com/MacCracken/cyrius) library and command that turn painted or
computed images into the textures a game loads: with mipmaps, compressed for the graphics card, and checked.

> **Status: nothing to use yet.** The decisions are made and the questions of M0 are answered with measurements. The first code comes with M1.

## What it will do

```sh
hada convert oak.png oak.ktx2 --kind color        # mipmaps, BC7, one file
hada convert bumps.png bumps.ktx2 --kind normal --from height
hada check textures/                              # wrong sizes, wrong kinds, seams
```

The kind of an image decides how it is treated. Colors are averaged in linear light, normals are made unit length again on each mipmap, and roughness is
never treated as a color.

Textures can also be computed, by small programs with parameters. They sit beside the models of [katachi](https://github.com/MacCracken/katachi) (形,
form), whose stool is to be the first thing made of oak.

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
cyrius build programs/smoke.cyr build/hada-smoke
cyrius test
```

## License

GPL-3.0-only, see [LICENSE](LICENSE).
