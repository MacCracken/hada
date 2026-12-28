# Getting started with hada

```sh
cyrius deps                          # resolve the dependencies
cyrius test                          # the suites on this machine
bash scripts/gates.sh                # everything, on three targets
bash scripts/gates.sh elf fuzz       # some parts of it
cyrius bench tests                   # how long things take
```

The gate runs the suites on x86_64, aarch64 (qemu-aarch64) and Windows (wine). At home a missing target is skipped by name; in CI it is a failure.

## Layout

- `src/` — the library. `src/lib.cyr` includes its modules in the order of `[lib]` in `cyrius.cyml`
- `tests/*.tcyr` — the suites, `tests/common.cyr` what they share. Begin a suite with `begin()` and end it with `done()`
- `tests/images/` — the images they read, and the script that wrote them
- `tests/chain.cyr` — writes mipmaps whose bytes have to be the same on every target; `tests/golden/` has their digest
- `scripts/probes/` — the program that answered M0's questions. It has a manifest of its own and is no part of the library
- `dist/hada.cyr` — the library in one file, made by `cyrius distlib`

## A change

1. Write the test first. Its expected value comes from a formula, a source or another reader, never from a run of hada.
2. Change `src/`, then run `cyrius distlib`.
3. When bytes were meant to change, run `bash scripts/gates.sh golden` and say so in the CHANGELOG.
4. Run `bash scripts/gates.sh`.
