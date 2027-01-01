# Getting started with hada

```sh
cyrius deps                          # resolve the dependencies
cyrius test                          # the suites on this machine
bash scripts/gates.sh                # everything, on three targets
bash scripts/gates.sh elf fuzz       # some parts of it
TARGETS=pe bash scripts/gates.sh pe bytes command   # some parts, for one platform: elf, aarch64 or pe (Windows)
cyrius bench tests                   # how long things take
python3 scripts/bench.py             # the same beside the last release, from docs/development/benchmarks.csv
```

The gate runs the suites on x86_64, aarch64 (qemu-aarch64) and Windows (wine), checks the files with Khronos's `ktx` ($KTX or on the PATH), and draws them
with a checkout of mabda beside this repository. At home a missing target is skipped by name; in CI it is a failure.
There each platform has a machine of its own ([ci.yml](../../.github/workflows/ci.yml)): Linux on x86_64, on aarch64, and Windows. Programs for Windows are made on Linux there, as cyrius's own command doesn't run on it.

## Layout

- `programs/hada.cyr` — the command
- `examples/` — programs that use the library
- `src/` — the library. `src/lib.cyr` includes its modules in the order of `[lib]` in `cyrius.cyml`
- `tests/*.tcyr` — the suites, `tests/common.cyr` what they share. Begin a suite with `begin()` and end it with `done()`
- `tests/images/` — the images they read, and the script that wrote them
- `tests/reference/` — calculations in Python that gave the suites their expected values
- `tests/chain.cyr`, `tests/files.cyr` — write mipmaps and files whose bytes have to be the same on every target; `tests/golden/` has their digests
- `tests/gpu/load.cyr` — draws the files on a graphics card; `scripts/build-load.sh` builds it
- `tests/engine/` — a scene and the shelf of kiran; `scripts/engine.sh` builds them
- `docs/reference.md` — every call, made by `scripts/reference.py` from the comments in the code
- `scripts/probes/` — the program that answered M0's questions. It has a manifest of its own and is no part of the library
- `dist/hada.cyr` — the library in one file, made by `cyrius distlib`

## A change

1. Write the test first. Its expected value comes from a formula, a source or another reader, never from a run of hada.
2. Change `src/`, then run `python3 scripts/reference.py` and `cyrius distlib`.
3. When bytes were meant to change, run `bash scripts/gates.sh golden` and say so in the CHANGELOG.
4. Run `bash scripts/gates.sh`.
