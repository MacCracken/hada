# 0005 — The same input gives the same bytes on every target

**Status**: Accepted
**Date**: 2026-12-27

## Context

Files are compared by checksum, in tests and in caches. A cache that compresses again because another machine rounded differently is worth little.

## Decision

Everything is computed in f64 or in whole numbers and rounded once. For powers and the like only ganita's correctly rounded functions (`_cr`) are used. One
digest per sample must agree on x86_64, aarch64 and Windows.

## Consequences

- **Positive** — A whole file can be tested by one number.
- **Positive** — The probe already holds it: a computed image, its mipmaps and its BC7 file were the same bytes on all three.
- **Negative** — No shortcuts in f32, and no compressing on the graphics card.

## Alternatives considered

- **Close enough.** Then every test needs a tolerance, and a cache can't trust a file from elsewhere.
