# 0008 — The kind of an image decides how it is treated

**Status**: Accepted
**Date**: 2026-12-27

## Context

The same steps are right for one image and wrong for another. A chessboard of black and white texels has to become a grey of 188 in its next mipmap; averaging
the bytes gives 128, visibly too dark. For roughness the bytes are right. A mipmap of normals is no longer of unit length.

## Decision

Every image has a kind: color, normal, roughness and metalness packed as glTF has them, height, or one plain channel. The kind sets the average, the format and
whether the file says sRGB. It is named by the user and never guessed; `check` warns when an image looks like another kind.

## Consequences

- **Positive** — The usual mistakes with textures can't be made by leaving something out.
- **Negative** — One more word to type for each image, until rules by name or folder come with M4.

## Alternatives considered

- **Guessing from the name or the pixels.** Right most of the time, and wrong without a word.
- **Settings for each step.** Everyone would have to know what the kinds know.
