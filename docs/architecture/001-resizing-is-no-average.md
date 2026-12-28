# 001 — ranga's resizing is no average

**Affects**: every mipmap.

ranga 2.5.0 resizes with `SF_NEAREST`, `SF_BILINEAR` and `SF_BICUBIC`. All three look at the source around one point. When an image is halved, that point
lies exactly on a pixel, so three of four pixels are dropped.

Measured on 2026-12-27 with a chessboard of single black and white texels, halved once:

| | First texel |
|---|---|
| Average in linear light, which is right | 188 |
| Average of the sRGB bytes | 128 |
| ranga, bilinear or bicubic | **0** |

So mipmaps are averaged here.
