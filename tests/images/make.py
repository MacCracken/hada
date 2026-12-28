#!/usr/bin/env python3
"""Writes the images that tests/image.tcyr reads. Run it in this folder; it needs only Python, and ffmpeg for the JPEG.

ramp.png   16 x 8, texel (x, y) is red 16x, green 32y, blue 255 - 16x, alpha 255 - 8x - y
ramp.bmp   the same without alpha, 24 bits
huge.png   says that it is 60000 x 60000, with a few bytes of data
plain.jpg  16 x 16 in one color, 200, 100, 50
two.gif    4 x 2, left half red and right half blue
"""
import struct
import subprocess
import zlib


def chunk(kind, data):
    return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))


def png(width, height, rows):
    head = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    return b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", head) + chunk(b"IDAT", zlib.compress(rows, 9)) + chunk(b"IEND", b"")


texel = lambda x, y: (16 * x, 32 * y, 255 - 16 * x, 255 - 8 * x - y)
open("ramp.png", "wb").write(png(16, 8, b"".join(b"\0" + b"".join(bytes(texel(x, y)) for x in range(16)) for y in range(8))))
open("huge.png", "wb").write(png(60000, 60000, bytes(1000)))
body = b"".join(b"".join(bytes(texel(x, y)[2::-1]) for x in range(16)) for y in reversed(range(8)))
open("ramp.bmp", "wb").write(b"BM" + struct.pack("<IHHI", 54 + len(body), 0, 0, 54)
                             + struct.pack("<IiiHHIIiiII", 40, 16, 8, 1, 24, 0, len(body), 0, 0, 0, 0) + body)
open("/tmp/hada-plain.ppm", "wb").write(b"P6 16 16 255\n" + bytes((200, 100, 50)) * 256)
subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", "/tmp/hada-plain.ppm", "-q:v", "1", "plain.jpg"], check=True)

# A GIF by hand: codes of 3 bits, with a "clear" (4) before every two texels so that they never grow; 5 is the end.
codes = [code for i in range(0, 8, 2) for code in (4, *([0, 0, 1, 1] * 2)[i:i + 2])] + [5]
bits = sum(code << (3 * i) for i, code in enumerate(codes))
data = bits.to_bytes((3 * len(codes) + 7) // 8, "little")
colors = bytes((255, 0, 0, 0, 0, 255, 0, 0, 0, 0, 0, 0))
open("two.gif", "wb").write(b"GIF89a" + struct.pack("<HHBBB", 4, 2, 0x91, 0, 0) + colors
                            + b"\x2c" + struct.pack("<HHHHB", 0, 0, 4, 2, 0)
                            + b"\x02" + bytes((len(data),)) + data + b"\0\x3b")
