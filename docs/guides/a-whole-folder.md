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
| `as` | `"ktx2"`, `"png"` for glTF, or `"cyr"` for a program that can't load a file. The last two know neither effort nor format | the name of the file |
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

With `--prune` a file that was taken away is `"removed"`. When the rules themselves are wrong, `files` is empty and there is an `error` with `file` and `text`, and with
`line`, `rule` and `at` where they are known.

## When something is wrong

A key that doesn't exist, an image without a kind, or two images that would become the same file: all of this is found before anything is written, and named. An
image that can't be read or converted is named too, and the others are made. The exit code is then 1.
