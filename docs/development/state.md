# hada — Current State

> Refreshed every release. CLAUDE.md is preferences/process/procedures
> (durable); this file is **state** (volatile).

**Last updated**: 2026-12-27

## Version

`VERSION` says **0.1.0**, which is not released. It comes after M3 ([roadmap](roadmap.md)).

## Where it stands

- **M0 is done**: the repository, the decisions, and the probes' answers.
- **Phase 1.1 is done**: images are read within limits, and get every mipmap, averaged as light.
- **Next is phase 1.2**, KTX2 files. There is no command yet, and only the kind color.

## Toolchain

- **Cyrius pin**: `6.7.24` (in `cyrius.cyml [package].cyrius`)

## Tests

- 3 suites with 100 checks, run on x86_64, aarch64 (qemu) and Windows (wine)
- the mipmaps of 44 images, the same bytes on all three
- a fuzzer under poisoned memory: 20,000 damaged or invented images a run
- `bash scripts/gates.sh` runs all of it. In CI a missing target is a failure, not a skipped part

## Speed

`cyrius bench tests` on a Ryzen 7 5800H with other work (a load of 13 on 16 threads), 2026-12-27. Every mipmap of an opaque image: 5 ms for 256 × 256, 84 ms for
1024 × 1024, 1.3 s for 4096 × 4096. Transparency and odd sizes take about twice as long.

## Dependencies

- stdlib — see `cyrius.cyml`
- chitra 1.4.2 — reading PNG, JPEG, BMP and GIF
- To come: mabda 4.5.4 with phase 1.2, selah 1.1.0 for writing PNG. The probes use them already, with ranga 2.5.0

## Users

None yet. katachi is to be the first ([ADR 0007](../adr/0007-katachi-first.md)).
