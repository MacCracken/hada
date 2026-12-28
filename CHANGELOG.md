# Changelog

Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [0.1.0] - Unreleased

### Added
- **image** — PNG, JPEG, BMP and GIF from a file or from memory, within limits on the file, the sides and the memory. A small file that claims to be a huge
  picture is refused before anything is unpacked, and a refused one leaves nothing behind.
- **light** — between sRGB bytes and light, exact both ways.
- **mipmap** — every level down to one texel: the exact average of the area, as light, weighted by opacity, for odd sizes too
  ([ADR 0009](docs/adr/0009-a-mipmap-is-an-exact-average.md)).
- `scripts/gates.sh`: suites and bytes on three targets, and a fuzzer.
- The repository, from `cyrius init`, on cyrius 6.7.24.
- The [plan](docs/development/plan.md), the [roadmap](docs/development/roadmap.md) to 1.0.0, nine [decisions](docs/adr/README.md) and three
  [notes](docs/architecture/README.md) on what the code has to respect.
- `scripts/probes`: the program that answered the four questions of M0. It is no part of the library.
