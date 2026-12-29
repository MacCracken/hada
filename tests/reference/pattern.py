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


def halves(h):
    return F(h & 0xFFFFFFFF, 1 << 32), F(h >> 32, 1 << 32)


def cells(u, v, across, down, uneven, seed):
    """Every point belongs to the site that is nearest to it. Its border to another site is the line that is as far from
    both. All sites within six cells are looked at, and every border."""
    s = mix(seed)
    sites = []
    for i in range(math.floor(u * across) - 6, math.floor(u * across) + 7):
        for j in range(math.floor(v * down) - 6, math.floor(v * down) + 7):
            x, y = halves(mix((mix((s + i % across) & M) + j % down) & M))
            sites.append(((i + F(1, 2) + uneven * (x - F(1, 2))) / across, (j + F(1, 2) + uneven * (y - F(1, 2))) / down,
                          j % down * across + i % across))
    sites.sort(key=lambda a: (a[0] - u)**2 + (a[1] - v)**2)
    a = sites[0]
    far = (a[0] - u)**2 + (a[1] - v)**2
    edge = min(float((b[0] - u)**2 + (b[1] - v)**2 - far) / 2 / math.sqrt((a[0] - b[0])**2 + (a[1] - b[1])**2)
               for b in sites[1:])
    return a[2], float(u - a[0]), float(v - a[1]), math.sqrt(far), edge


def weave(u, v, across, down, over, under):
    n = over + under
    x, y = u * across * n, v * down * n
    i, j = math.floor(x), math.floor(y)
    phase = (i + j) % n
    if phase < over:                                 # the thread that runs down lies on top
        number, runs, side, along = i % (across * n), 1, 2 * (x - i) - 1, (phase + y - j) / over
    else:
        number, runs, side, along = across * n + j % (down * n), 0, 2 * (y - j) - 1, (phase - over + x - i) / under
    return number, runs, side, along, (1 - side**2) * (1 - (2 * along - 1)**4)


def scratches(u, v, across, long, wide, seed):
    s = mix(seed)
    best = 0.0
    for i in range(math.floor(u * across) - 9, math.floor(u * across) + 10):
        for j in range(math.floor(v * across) - 9, math.floor(v * across) + 10):
            h = mix((mix((s + i % across) & M) + j % across) & M)
            x, y = halves(h)
            t, length = halves(mix(h))
            strong, _ = halves(mix(mix(h)))
            t = 2 * t - 1
            c, d = (1 - t * t) / (1 + t * t), 2 * t / (1 + t * t)
            dx, dy = u - (i + x) / across, v - (j + y) / across
            a = 2 * (dx * c + dy * d) / (long * (F(3, 10) + F(7, 10) * length))
            b = 2 * (dy * c - dx * d) / wide
            if abs(a) < 1 and abs(b) < 1:
                best = max(best, float((F(3, 10) + F(7, 10) * strong) * (1 - b**2) * (1 - a**4)))
    return best


def planks(u, v, across, down, joint, seed):
    column = math.floor(u * across)
    s = (mix(seed) + 3 * (column % across)) & M
    y = v * down + random(0, s)
    cuts = [n + random(1 + n % down, s) / 2 for n in range(math.floor(y) - 2, math.floor(y) + 3)]
    k = max(k for k in range(5) if cuts[k] <= y)
    n = math.floor(y) - 2 + k
    x = u * across - column
    side = min(x, 1 - x) / across
    end = min(y - cuts[k], cuts[k + 1] - y) / down
    return column % across * down + n % down, x, (y - cuts[k]) / (cuts[k + 1] - cuts[k]), min(side, end) - joint / 2


PLACES = [(F(1, 7), F(2, 9)), (F(5, 11), F(12, 13)), (F(31, 32), F(1, 64)), (F(-3, 10), F(17, 10)), (F(3, 5), F(1, 3))]

if __name__ == "__main__":
    print("mix(0), mix(1):", hex(mix(0)), hex(mix(1)))
    print("random(5, 3): %.17g" % random(5, 3))
    for name, f in [("noise 5 by 3, seed 7", lambda u, v: noise(u, v, 5, 3, 7)),
                    ("layers 4 by 2, 5 of them, seed 1", lambda u, v: layers(u, v, 4, 2, 5, 1)),
                    ("grain 9 by 4, seed 2", lambda u, v: grain(u, v, 9, 4, 2)),
                    ("rings 6, wander 2.5, seed 11", lambda u, v: rings(u, v, 6, F(5, 2), 11)[0])]:
        print(name, ", ".join("%.15f" % f(u, v) for u, v in PLACES))
    for name, f in [("cells 5 by 4, uneven 0.9, seed 3", lambda u, v: cells(u, v, 5, 4, F(9, 10), 3)),
                    ("cells 9 by 2, uneven 1, seed 8", lambda u, v: cells(u, v, 9, 2, F(1), 8)),
                    ("weave 3 by 2, 2 over 1", lambda u, v: weave(u, v, 3, 2, 2, 1)),
                    ("scratches 9, long 0.5, wide 0.08, seed 5", lambda u, v: [scratches(u, v, 9, F(1, 2), F(8, 100), 5)]),
                    ("planks 4 by 3, joint 0.01, seed 6", lambda u, v: planks(u, v, 4, 3, F(1, 100), 6))]:
        print(name)
        for u, v in PLACES:
            print("   ", ", ".join("%d" % x if isinstance(x, int) else "%.15f" % x for x in f(u, v)))
    print("ring numbers", [rings(u, v, 6, F(5, 2), 11)[1] for u, v in PLACES])
