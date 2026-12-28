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
| `as` | `"ktx2"`, or `"png"` for glTF. A PNG knows neither effort nor format | the name of the file |
| `skip` | `true` leaves the image out | |

## When something is wrong

A key that doesn't exist, an image without a kind, or two images that would become the same file: all of this is found before anything is written, and named. An
image that can't be read or converted is named too, and the others are made. The exit code is then 1.
