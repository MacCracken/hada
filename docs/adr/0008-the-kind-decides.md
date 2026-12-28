# 0008 — The kind of an image decides how it is treated

**Status**: Accepted
**Date**: 2026-12-27, the kinds settled on 2026-12-28

## Context

The same steps are right for one image and wrong for another. A chessboard of black and white texels has to become a grey of 188 in its next mipmap; averaging
the bytes gives 128, visibly too dark. For roughness the bytes are right. A mipmap of normals is no longer of unit length.

## Decision

Every image has a kind, named by the user and never guessed. It sets the average, the format, and whether the file says sRGB:

| Kind | Holds | Averaged | Format | Draft | File |
|---|---|---|---|---|---|
| `color` | colors in sRGB, perhaps with opacity | as light, weighted by opacity | BC7 | BC1, or BC3 with transparency | sRGB |
| `normal` | directions, x, y and z in red, green and blue, y pointing up | as directions, made unit length again | BC5 | BC5 | linear |
| `orm` | occlusion, roughness and metalness in red, green and blue | as numbers | BC7 | BC1 | linear |
| `height` | a height, in red | as numbers | BC4 | BC4 | linear |
| `mask` | any other single number, in red | as numbers | BC4 | BC4 | linear |

The channels of `normal` and `orm` are those of glTF 2.0. Another format can be asked for when it can hold the kind; one that can't is refused.

BC5 keeps x and y, and the game works out z. On a computed bumpy surface of 128 × 128 it comes to 50.5 dB over x and y. BC7, which keeps all three, comes to
42.4 dB, or 44.0 dB at best effort.

## Consequences

- **Positive** — The usual mistakes with textures can't be made by leaving something out.
- **Negative** — One more word to type for each image, until rules by name or folder come with M4.
- **Neutral** — Only colors have an opacity. In every other kind it is ignored, and the file is opaque.
- **Neutral** — The first level of a normal map is taken as it is. If its directions are not of unit length, BC5 shows them differently, as z is worked out from
  the other two.

## Alternatives considered

- **Guessing from the name or the pixels.** Right most of the time, and wrong without a word. `hada check` is to warn when an image looks like another kind
  (phase 2.3).
- **Settings for each step.** Everyone would have to know what the kinds know.
- **One kind for `height` and `mask`.** They are treated alike today. Normal maps are to be made from heights (phase 2.2), and not from masks.
