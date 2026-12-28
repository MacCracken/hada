# hada — Current State

> Refreshed every release. CLAUDE.md is preferences/process/procedures
> (durable); this file is **state** (volatile).

**Last updated**: 2026-12-27

## Version

`VERSION` says **0.1.0**, which is not released. It comes after M3 ([roadmap](roadmap.md)).

## Where it stands

- **M0 is done**: the repository, the decisions, and the probes' answers.
- **The library is empty.** Next is phase 1.1, images and mipmaps.

## Toolchain

- **Cyrius pin**: `6.7.24` (in `cyrius.cyml [package].cyrius`)

## Tests

The scaffold's own only: one suite, a benchmark stub and a fuzz stub.

## Dependencies

- stdlib — see `cyrius.cyml`
- From M1: chitra 1.4.2, selah 1.1.0 and mabda 4.5.4. The probes use them already, with ranga 2.5.0

## Users

None yet. katachi is to be the first ([ADR 0007](../adr/0007-katachi-first.md)).
