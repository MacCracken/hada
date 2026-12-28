#!/usr/bin/env python3
"""Computes the patterns of src/pattern.cyr a second time, from their definitions, and prints the values that
tests/pattern.tcyr expects. Numbers are fractions wherever they can be, so nothing here is rounded like there.

    python3 tests/reference/pattern.py
"""
import math
from fractions import Fraction as F

M = (1 << 64) - 1


def mix(n):
    n = (n + 0x9E3779B97F4A7C15) & M
    n = ((n ^ (n >> 30)) * 0xBF58476D1CE4E5B9) & M
    n = ((n ^ (n >> 27)) * 0x94D049BB133111EB) & M
    return n ^ (n >> 31)


def random(n, seed):
    return F(mix(mix(seed) + n) >> 11, 1 << 53)


def noise(u, v, across, down, seed):
    x, y = u * across, v * down
    i, j = math.floor(x), math.floor(y)
    s = mix(seed)

    def corner(a, b):
        turn = mix((mix((s + a % across) & M) + b % down) & M) & 15
        angle = math.pi * turn / 8
        return F(math.cos(angle)) * (x - a) + F(math.sin(angle)) * (y - b)

    def fade(t):
        return 6 * t**5 - 15 * t**4 + 10 * t**3

    fx, fy = fade(x - i), fade(y - j)
    total = ((1 - fx) * (1 - fy) * corner(i, j) + fx * (1 - fy) * corner(i + 1, j)
             + (1 - fx) * fy * corner(i, j + 1) + fx * fy * corner(i + 1, j + 1))
    return total * F(math.sqrt(2))


def layers(u, v, across, down, n, seed):
    parts = [F(1, 2**k) for k in range(n)]
    return sum(p * noise(u, v, across * 2**k, down * 2**k, seed + k) for k, p in enumerate(parts)) / sum(parts)


def grain(u, v, lines, down, seed):
    line = math.floor(u * lines)
    s = (mix(seed) + 3 * (line % lines)) & M
    y = v * down + random(0, s)
    n = math.floor(y) % down
    y -= math.floor(y)
    long = F(2, 10) + F(7, 10) * random(3 * n + 1, s)
    if y >= long:
        return F(0)
    side = 2 * (u * lines - line) - 1
    along = 2 * y / long - 1
    return (F(3, 10) + F(7, 10) * random(3 * n + 2, s)) * (1 - side**2) * (1 - along**4)


def rings(u, v, count, wander, seed):
    x = u * count + wander * layers(u, v, 3, 1, 3, seed)
    return x - math.floor(x), math.floor(x) % count


PLACES = [(F(1, 7), F(2, 9)), (F(5, 11), F(12, 13)), (F(31, 32), F(1, 64)), (F(-3, 10), F(17, 10)), (F(3, 5), F(1, 3))]

if __name__ == "__main__":
    print("mix(0), mix(1):", hex(mix(0)), hex(mix(1)))
    print("random(5, 3): %.17g" % random(5, 3))
    for name, f in [("noise 5 by 3, seed 7", lambda u, v: noise(u, v, 5, 3, 7)),
                    ("layers 4 by 2, 5 of them, seed 1", lambda u, v: layers(u, v, 4, 2, 5, 1)),
                    ("grain 9 by 4, seed 2", lambda u, v: grain(u, v, 9, 4, 2)),
                    ("rings 6, wander 2.5, seed 11", lambda u, v: rings(u, v, 6, F(5, 2), 11)[0])]:
        print(name, ", ".join("%.15f" % f(u, v) for u, v in PLACES))
    print("ring numbers", [rings(u, v, 6, F(5, 2), 11)[1] for u, v in PLACES])
