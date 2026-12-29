# A whole folder

`hada build` makes all textures of a game. A file says how, `hada.toml` unless told otherwise:

```toml
from = "textures"          # where the images are, seen from this file
to = "build/textures"      # where the files go

[[rule]]
match = "*"
kind = "color"

[[rule]]
match = "*-normal.png"
kind = "normal"

[[rule]]
match = "*-bumps.png"      # a height map that a normal map is made of
kind = "normal"
from = "height"
depth = 0.03

[[rule]]
match = "ui/"
size = 512
effort = "best"

[[rule]]
match = "sources/"
skip = true
```

```sh
build/hada build                                  # hada.toml, in this folder
build/hada build game/hada.toml --effort draft    # another one, and everything as a draft
```

`textures/ui/button.png` becomes `build/textures/ui/button.ktx2`.

## Which images

| `match` | Means |
|---|---|
| `"*"` | every image |
| `"*-normal.png"` | by the name, wherever it lies |
| `"ui/"` | all in that folder and below |
| `"walls/*.png"` | in that folder, and not below |
| `"**/old/*"` | in every folder `old` |

`*` stands for any characters but `/`, `**` for any at all, and `?` for one. Small and capital letters differ.

**All rules that match count, from the first to the last, and a later one replaces only what it names.** So begin with what holds for most, and let the exceptions
follow.

## What a rule can say

| Key | Is | As the option |
|---|---|---|
| `kind` | `"color"`, `"normal"`, `"orm"`, `"height"` or `"mask"`. Every image needs one | `--kind` |
| `effort` | `"draft"`, `"normal"` or `"best"` | `--effort` |
| `size` | the most texels that a side may have. The image is halved until it keeps to that | `--size` |
| `format` | `"bc1"`, `"bc3"`, `"bc4"`, `"bc5"` or `"bc7"` | `--format` |
| `from` | `"height"`: a normal map is made from heights. `"image"` takes that back | `--from` |
| `depth`, `once` | how deep, and whether it doesn't repeat (`true`) | `--depth`, `--once` |
| `cutoff` | for a cut-out such as a leaf: the opacity from which on the game shows it, from 0 to 1, glTF's `alphaCutoff`. Every level then shows as much of it as the image, instead of thinner and thinner twigs. Only for colors; 0 takes it back | `--cutoff` |
| `as` | `"ktx2"`, `"png"` for glTF, or `"cyr"` for a program that can't load a file. The last two know neither effort nor format | the name of the file |
| `repeats` | `true`: its edges have to meet, and [`hada check`](#what-looks-wrong) looks at them. `false` is the same as `once = true` | `--repeats` |
| `skip` | `true` leaves the image out | |

## Many small images in one

```toml
[[atlas]]
file = "icons"             # becomes icons.ktx2 and icons.json
match = "icons/"
kind = "color"
```

All images that match go into one, and become no files of their own. An image goes into the first atlas that it matches. `skip = true` in a rule keeps it out of all.

| Key | Is |
|---|---|
| `file`, `match`, `kind` | what it is called, for which images, and what they are. All three are needed |
| `gap` | how wide the border around each image is: 0, 1, 2, 4, 8, 16, 32 or 64 texels, 4 unless told otherwise |
| `size` | the most texels that a side of the atlas may have, 4096 unless told otherwise |
| `effort`, `format`, `as` | as in a rule |

`icons.json` says where each image lies, in texels and without its border:

```json
{"width":512,"height":256,"places":[
{"name":"icons/heart","x":4,"y":4,"width":32,"height":32},
{"name":"icons/key","x":44,"y":4,"width":32,"height":24}
]}
```

The names are the paths of the images without their endings, and stand in their order. The border repeats the edge of the image, so that neighbours don't show when the
atlas is drawn smaller. It has as many levels as the border lasts: three with a `gap` of 4.

Without rules it goes as well: `hada atlas icons.ktx2 art/icons --kind color`.

## Several maps in one

Roughness, metalness and occlusion often come as an image each, and the graphics card wants them in one:

```toml
[[pack]]
file = "*-orm"             # walls/steel-orm.ktx2
roughness = "*-rough.png"  # walls/steel-rough.png
metalness = "*-metal.png"  # walls/steel-metal.png
```

The `*` is what the surface is called. Every surface that has all these images gets a file, in the same folder, and the images become no files of their own.

| Key | Is |
|---|---|
| `file` | what the files are called, without an ending |
| `roughness` | the names of its images, whose red counts, or a number from 0 to 1. It has to be said |
| `occlusion`, `metalness` | the same. Without them nothing is hidden, and nothing is metal |
| `size`, `effort`, `format`, `as` | as in a rule. The kind is always `orm` |

**One that lacks an image is an error**, and the image is named. Otherwise steel without its metalness would turn into something else, and nobody would be told. When
some surfaces have fewer maps, say so with a second pack: the first one whose images are all there takes the surface.

```toml
[[pack]]                   # stone and wood: no metal
file = "*-orm"
roughness = "*-rough.png"
```

Names work as in `match`. When each surface has a folder, no `*` is needed, as the folder is the surface:

| Images | `file` | `roughness` | Becomes |
|---|---|---|---|
| `walls/steel-rough.png` | `"*-orm"` | `"*-rough.png"` | `walls/steel-orm.ktx2` |
| `walls/steel-rough.png` | `"packed/*"` | `"*-rough.png"` | `packed/walls/steel.ktx2` |
| `rough/steel.png` | `"orm/*"` | `"rough/*.png"` | `orm/steel.ktx2` |
| `walls/steel/rough.png` | `"orm"` | `"rough.png"` | `walls/steel/orm.ktx2` |

An image that a rule skips, or that an atlas has taken, isn't there for a pack.

## Computed textures

A texture that is [a program](writing-a-texture.md) is made with all the others:

```toml
[[texture]]
file = "wood/oak"          # wood/oak-color.ktx2, wood/oak-normal.ktx2 and wood/oak-orm.ktx2
program = "build/oak"      # seen from this file
set = { rings = 14, size = 1024 }
```

```sh
cyrius build examples/oak.cyr build/oak
build/hada build --programs
```

| Key | Is |
|---|---|
| `file` | what the three files are called, without an ending |
| `program` | the path of the program. It has to be built already: hada starts it, and doesn't compile it. On Windows `.exe` may be left out |
| `set` | its parameters, a table of numbers. `build/oak params` lists them |
| `effort`, `as` | as in a rule. `as` can't be `"cyr"` |

**No program is started without `--programs`.** Whoever wrote the file could have written the program too, and it can do whatever you can. So a build without that word
stops before it writes anything, and names the program. Say it for your own files, and for others once you have looked at them.

The three maps are made again when a parameter or the program itself has changed, and only they. What else the program reads is not known: after such a change use
`--again`. The program gets a folder of its own to write into, `hada.part-0` in the folder for the files, which is gone afterwards. When a build was stopped it stays,
and `--prune` takes it away.

A file that has only textures needs no `from`.

## For programs that can't load a file

With `as = "cyr"`, or a name that ends in `.cyr`, an image becomes a source file:

```cyrius
include "build/textures/oak.cyr"

fn texel(x, y): i64 { return load32(&oak_texels + 4 * (y * OAK_WIDTH + x)); }          # 0xAARRGGBB
```

An atlas also has its places, four numbers for each image, and a constant that says which are its own:

```cyrius
include "build/textures/icons.cyr"

var heart = &icons_places + 16 * ICONS_PLACE_HEART;                                    # x, y, width, height: four i32
```

A height or a mask is a table of bytes. Only the first level is written, and at most 1024 × 1024 texels. What draws on the AGNOS kernel needs sides that are powers of
two: an atlas has them, and of a single image you have to see to it yourself.

## Only what has changed

A second build does nothing when nothing has changed:

```
0 files made, 306 unchanged
```

An image, a rule that matters for it, or a new version of hada makes its file again. So does a file that is damaged or gone. `hada.state`, beside the files, holds
what is needed for that; without it everything is made again, and so it is with `--again`.

A file that no image becomes any more is left over, because the image was renamed, or a rule skips it. It is named, and `--prune` takes it away. A file that was
changed since hada made it stays.

Every file of rules needs a folder of its own for its files.

## What looks wrong

```sh
build/hada check hada.toml
```

looks at every image that the rules build, and makes no file. Each is taken for what the rules make of it: heights for heights, although a normal map comes out, and
what is packed for a single number. So a normal map that a rule takes for colors is noticed:

```
art/walls/brick-nrm.png: looks-normal: it looks like a normal map
306 images, 1 problem
```

Where a rule says `repeats = true`, the edges have to meet:

```toml
[[rule]]
match = "walls/"
repeats = true
```

Sides have to be multiples of 4 only in a `.ktx2` file, and there after the image was halved to its `size`. The exit code is 1 when something looks wrong.

## A report for programs

`--json` prints one object in place of the lines:

```json
{"files":[
{"file":"made/a.ktx2","image":"art/a.png","state":"made","width":512,"height":512,"levels":10,"format":"BC7","bytes":349712},
{"file":"made/b.ktx2","image":"art/b.png","state":"unchanged","bytes":349712},
{"file":"made/c.ktx2","image":"art/c.png","state":"failed","error":"the image is cut off or damaged"},
{"file":"made/d.ktx2","state":"left_over"}
],"made":1,"unchanged":1,"failed":1,"left_over":1,"removed":0}
```

An atlas or a pack has `images` in place of `image`, and when it failed, `at` says which of them it was. A file of a computed texture has `program`, and `said`, the
first line that its program wrote to its error output, when that failed.

With `--prune` a file that was taken away is `"removed"`. When the rules themselves are wrong, `files` is empty and there is an `error` with `file` and `text`, and with
`line`, `rule`, `atlas`, `pack` or `texture`, and `at` where they are known.

## When something is wrong

A key that doesn't exist, an image without a kind, or two images that would become the same file: all of this is found before anything is written, and named. An
image that can't be read or converted is named too, and the others are made. The exit code is then 1.
