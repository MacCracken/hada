# Contributing to hada

## Setup

```sh
git clone https://github.com/MacCracken/hada.git
cd hada
# The toolchain, at the version that cyrius.cyml pins
curl -sSf https://raw.githubusercontent.com/MacCracken/cyrius/main/scripts/install.sh | CYRIUS_VERSION=6.7.24 sh
cyrius deps
cyrius test
```

## Pull requests

1. Fork, and branch from `main`.
2. One logical change per commit.
3. New functions come with tests, and repairs with a test that failed before.
4. Run `cyrius test`, `cyrius fmt --check` and `cyrius lint` on what you changed.
5. Say in the CHANGELOG what changed for users. A change to a texture's bytes is one.

## Rules of the code

- Public names start with `hada_`, `Hada` or `HADA_`, internal ones with `_`.
- The same input gives the same bytes on every target: [ADR 0005](docs/adr/0005-same-bytes-on-every-target.md).
- An expected value in a test comes from a formula or a cited source, never from a run of hada.
- An operation that can't be done returns an error and writes no file.

## License

By contributing, you agree that your contributions are licensed under GPL-3.0-only (see [LICENSE](LICENSE)).
