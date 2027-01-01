# Changelog

Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

## [0.8.0] - 2026-12-31

Hardening: what a stranger's folder could do to whoever builds it. An [audit](docs/audit/2026-12-31-audit.md) found a way out of the folder, and eight smaller things. No texture changes. As with every
new version, the first build after it makes every file again.

### Security
- **Files stay in the folder of the rules.** `to` in somebody's `hada.cyml`, or a link in their repository, could have `hada build` replace any file of yours that had the right name, and `--prune` take one
  away. Now it stops before it writes anything and names the folder. **`--outside`**, or `outside` in a `HadaBuild`, allows it
  ([guide](docs/guides/a-whole-folder.md#where-the-files-go), [ADR 0027](docs/adr/0027-files-stay-in-the-folder-of-the-rules.md)). **Projects whose `to` leads to another folder, or whose folder for the
  files is a link, have to add that word.** 0.7.0 and all before it are open to this.
- A pipe or a device that is called like an image is an error, and not waited for.
- Names are shown without what a terminal takes as an order. An image with a control character in its name, such as a line break, is an error.

### Added
- **A fuzzer for rules, states and folders** in the gate. It invents 240,000 files, plans 30,000 folders and builds 400, and nothing outside of them may change. The one for images tries `hada_convert` as
  well.
- **Real machines in CI**: the suites, the files, the command and kiran's parts run on a real aarch64 and on a real Windows, no longer by qemu and Wine. `PE=build` and `PE=run` are the two halves of the
  gate for Windows.
- **Benchmarks are kept** for each release in [benchmarks.csv](docs/development/benchmarks.csv), with the machine and its load. `scripts/bench.py` writes and compares them.
- `HadaPaths`, a list of paths, with `hada_paths_init`, `hada_paths_at` and `hada_paths_drop`. The errors `HADA_ERR_LEAVES` and `HADA_ERR_NAME`.

### Changed
- `hada_images_in` fills two `HadaPaths` in the place of two vecs, and gives back an error code.
- `HadaPlan` and `HadaBuild` have one more field, `outside`.

### Fixed
- **On Windows `hada build game\hada.cyml` finds its images**: a `\` in the path of the rules counts as well.
- `--json` is JSON also when a name isn't UTF-8, and so is the table of an atlas.
- A build that follows a folder leaves nothing of its lists behind, where it left 0.2 kB for each image. A second build of 10,000 images takes 0.40 s in place of 0.35, as each name is now asked what it is.
- A folder that can't be looked into, or whose path is too long, is an error also below a folder that can be listed.
- `from = ".."` with `to = "../.."` isn't refused any more as if the files went among the images.

## [0.7.0] - 2026-12-31

For those who use it: every call is on one page, and hada says which one it is. No texture changes. As with every new version, the first build after it makes every file again.

### Added
- **`hada version`** — and `hada --version`, for the command on all three platforms.
- **[The reference](docs/reference.md)** — every public call, record, enum and constant, made from the comments in the code by `scripts/reference.py`. The gate says when it is out of date, when something
  public has no comment, and when a guide uses a name that doesn't exist.
- **[The library from a program](docs/guides/from-a-program.md)** — a guide to what no other one showed: several maps in one image, atlases, checks, and rules. It also says what a program for Windows has
  to know that calls hada from a window's callback. The gate runs its code, and that in the README, and compares the files with the command's.
- Requests to mabda, as issues there: an effort for BC7 that several threads can share, with a patch that gives the same bytes, and the compressors as a bundle of their own.

### Changed
- The [roadmap](docs/development/roadmap.md) has three releases up to 1.0.0: this one, 0.8.0 for hardening, and 0.9.0, in which all names are settled. What is found in cyrius is collected there until its pin
  moves.

## [0.6.0] - 2026-12-31

In the engine, hada's half of it: a game with kiran 2.0.0 can prepare its images by kiran's own list of steps, and build again while it runs. kiran and soorat can't show a KTX2 file
yet. What they have to change is written down with its code, and with it a scene in kiran shows hada's files with their bumps.

### Added
- **`hada_convert`** and **`hada_how_asked`** — from the bytes of an image to those of a KTX2 file, as an engine asks for it: a format by its name, a quality from 0 to 100, with or
  without smaller copies. Below 50 it is a draft, from 95 on best. A format that can't hold a picture gives way to one that can ([guide](docs/guides/in-an-engine.md),
  [ADR 0025](docs/adr/0025-an-engine-asks-in-its-own-words.md)).
- `hada_effort_for` and `hada_format_named`, the single words, and the error `HADA_ERR_QUALITY`.
- **Requests with tried code**: for [kiran](docs/development/requests/kiran-2.0.0.md), that a changed picture is read again and a KTX2 file is a picture, and for soorat, that a material takes
  one (an issue there).
- The gate builds a game with kiran's released bundle, and a scene with these changes: a wall with KTX2 files looks as with PNG files, and a changed image is seen while the scene runs.
- **`hada_build_follow`** — an engine or a window builds again whenever an image, a rule or a program changes, and is told which files to load. It never waits, and leaves a file alone
  that is still being written ([guide](docs/guides/a-whole-folder.md#while-the-program-runs), [ADR 0024](docs/adr/0024-times-say-when-to-look.md)).

### Changed
- **Files of solid colors say so**, with `KTXswizzle` = `rgb1`, so that an engine knows what one can see through ([ADR 0026](docs/adr/0026-solid-colors-say-so.md)). The bytes of all KTX2 files of
  colors without transparency change. All others stay as they are, and so does every texel.
- `HadaBuild` has three more fields. `hada_build_init` sets them, as before.
- **A release has the command for each platform**: `hada-0.6.0-x86_64-linux`, `-aarch64-linux` and `-x86_64-windows.exe`. Until now there was one file, `hada`, for Linux on x86_64.
- CI has a machine for each platform, and others for the sources, the fuzzers and the pictures, all at the same time. A release doesn't repeat a CI run that has passed on `main`.
- CI and releases use actions/checkout 7.0.1 (was 4) and softprops/action-gh-release 3.1.1 (was 2), both on Node 24.

## [0.5.1] - 2026-12-29

The rules of a folder can be a CYML file, as everything else in Cyrius is, and that is now the usual form. TOML goes on working: a `hada.toml` needs no change.

### Changed
- `hada build` looks for `hada.cyml` first, and for `hada.toml` when there is none.
- When a file of rules can't be understood, the message is "this is neither CYML nor TOML".

### Added
- **`hada.cyml`** — `hada check` knows a file of rules by `.cyml` as well as by `.toml`.
- Notes in the file of rules: below a line `---` is room for Markdown, which hada doesn't read ([guide](docs/guides/a-whole-folder.md#notes)).

## [0.5.0] - 2026-12-29

Ready for a window: another program can have a texture with a slider for each parameter, and build a folder while it goes on drawing. Heights keep all of their 16 bits.
Whoever writes textures should look at Changed: their functions now run in several threads.

### Added
- **`HadaTexture`** — another program can include a computed texture, ask for its parameters, change them and get the maps in memory, without a file or a command line
  ([guide](docs/guides/in-another-program.md), [ADR 0020](docs/adr/0020-a-texture-inside-another-program.md)). The bytes are those that the texture's own program writes.
  When something fails, the last maps stay. The four examples can be included as they are.
- `hada_param_set` changes a parameter to a number, and `hada_param_about` gives its name, range and help.
- **`hada_texture_follow`** — the maps follow a slider while the window goes on drawing: small ones while it moves, those at full size once it rests. Large ones that nobody
  waits for any more are stopped ([guide](docs/guides/in-another-program.md#while-a-slider-moves), [ADR 0021](docs/adr/0021-small-first-in-threads.md)).
- `stop` in a `HadaMaterial` — another thread can end `hada_shape`, `hada_fill` and `hada_material_normals` early.
- **`hada_build`** — a whole folder as one call, which was in the command until now. A window begins it with `hada_build_start`, shows how far it is, and can stop it in the middle of
  an image without losing what was made ([guide](docs/guides/a-whole-folder.md#from-another-program), [ADR 0022](docs/adr/0022-the-build-is-one-call.md)).
- `stop` in `HadaOptions`, `HadaHow` and `HadaJob` — another thread can end `hada_ktx2`, `hada_make` and `hada_do` early.
- **Heights with 16 bits** — a normal map from a PNG with 16 bits a channel takes the heights as they are, by `--from height` and by rules. They were cut down to 8 bits, and a
  gentle slope came in steps. `hada_decode_normals` and `hada_read_normals` do it in the library.

### Changed
- chitra 1.4.2 → 1.5.0, which gives those 16 bits.
- Threads compute the texels of a texture, where processes did. On Windows that is about six times as fast as before, as there was only one. The bytes are the same.
  **The functions of a texture must not write to global variables.**
- `hada_usual_processes` knows how many processors Windows has. It said 1.
- `HadaOptions`, `HadaHow` and `HadaJob` have one more field, `stop`. `hada_options` sets it, and so does `memset`. Whoever fills such a record by hand has to set it to 0.
- `hada_fill` and `hada_shape` refuse `m.processes` below 1 or above 64. More than 64 wrote past the end of a list. The commands never let such a number through.

## [0.4.0] - 2026-12-29

More surfaces: stone, steel and cloth stand beside the oak, and a texture can know its edges and corners. Whoever uses `hada build --prune` on Windows should update.

### Added
- **pattern** — cells for stone and leather, cloth in any weave, scratches, planks and tiles ([guide](docs/guides/patterns.md)). Each repeats without a seam. All but
  the tiles, which are bricks without a shift, are compared with a second calculation.
- **`hada_shape`** — a computed texture can give its heights first. Every texel then knows how open it is to the light, and whether it lies on an edge or in a corner: for
  occlusion, worn paint and dirt ([guide](docs/guides/writing-a-texture.md), [ADR 0019](docs/adr/0019-heights-first.md)).
- [examples/stone.cyr](examples/stone.cyr), [steel.cyr](examples/steel.cyr) and [cloth.cyr](examples/cloth.cyr), beside the oak. The stool of
  [katachi](https://github.com/MacCracken/katachi) 0.1.2 has a cushion of the cloth.

### Changed
- Heights with 16 bits (6.4) move to 0.5.0: chitra 1.4.2 gives 8 of them.
- The gate fails when `cyrius lint` can't read a file. It said nothing before.

### Security
- On Windows a name with `\` could lead out of the folder for the files: `file` in a `hada.toml`, and a path in a `hada.state`, whose file `hada build --prune` then took
  away if it had the checksum that the state names. Such names are refused now, as those with `..` and `/` always were. 0.2.0 and 0.3.0 are affected, on Windows only.

## [0.3.0] - 2026-12-29

Everything in one build: one file of rules makes painted images, packed maps and computed textures, and only what has changed.

### Added
- **`[[pack]]`** in the rules — roughness, metalness and occlusion of every surface go into one file, told by their names: `steel-rough.png` and `steel-metal.png`
  become `steel-orm.ktx2` ([guide](docs/guides/a-whole-folder.md#several-maps-in-one), [ADR 0016](docs/adr/0016-a-surface-is-packed-whole.md)). A surface that lacks
  one of its images is an error.
- **`[[texture]]`** in the rules, and **`hada build --programs`** — a computed texture is made together with all the others, and again when its program or a parameter has
  changed ([guide](docs/guides/a-whole-folder.md#computed-textures)). Without `--programs` no program is started: the rules may come from a stranger
  ([ADR 0018](docs/adr/0018-programs-start-only-when-allowed.md)).
- **`hada check hada.toml`** — looks at every image that the rules build, as the kind that they give it. With `repeats = true` in a rule also at its edges
  ([guide](docs/guides/a-whole-folder.md#what-looks-wrong)).
- **`--cutoff`**, and `cutoff` in a rule — a leaf, a fence or another cut-out no longer gets thinner in every smaller copy: each shows as much of it as the image
  ([ADR 0017](docs/adr/0017-a-cut-out-keeps-its-size.md)).

### Changed
- `hada build` makes small images side by side, about twice as fast: 100 icons take 2.8 s instead of 5.1 s on a busy machine (the middle one of seven runs each, in
  turns; Ryzen 7 5800H at a load of 22, 2026-12-28).
- In the library `HadaRules.sheet` is `sort` now: a rule, an atlas, a pack or a texture. `hada_do` with 0 processes does only what is small and leaves the rest
  waiting; before, 0 meant as many as usual.
- sigil 3.16.2 → 3.14.9, the version that cyrius 6.7.24 ships. The checksums are the same. What this and other workarounds leave open is in the
  [plan](docs/development/plan.md#worked-around-to-be-repaired-later).
- As with every new version, the first build after it makes every file again.
- The [roadmap](docs/development/roadmap.md) has work phases for every release up to 1.0.0. The engine moves from 0.3.0 to 0.6.0, as it waits for kiran's port.

### Fixed
- When memory was refused for the name of an atlas, the error blamed the name.
- [ADR 0014](docs/adr/0014-an-atlas-has-no-seams.md) said that mabda loads no array of textures. It does, without mipmaps.

## [0.2.0] - 2026-12-28

A whole folder: one command makes all textures of a game, and a second run without changes does nothing.

### Added
- **rules**, **folder**, **hada build** — all images of a folder at once. A file, `hada.toml`, says by name or folder what kind each is, with how much effort it is
  made and how large it may be ([guide](docs/guides/a-whole-folder.md), [ADR 0012](docs/adr/0012-rules-one-over-the-other.md)).
- **state** — `hada build` makes only what has changed, told by checksum: 306 images take 11.5 s the first time and 0.04 s when nothing has changed
  ([ADR 0013](docs/adr/0013-told-by-checksum.md)). `--again` makes all, `--prune` takes away files that no image becomes any more, and `--json` reports to
  programs.
- **atlas**, **hada atlas** — many small images in one, with a table of their places as JSON. Each has a border of its own edge, and the file only as many levels as
  that lasts, so that no texel mixes two images ([ADR 0014](docs/adr/0014-an-atlas-has-no-seams.md)). In the rules it is an `[[atlas]]`.
- **source** — an image as a Cyrius source file with its texels as a table, for programs that can't load one: `convert`, `pack` or `atlas` with a name that ends in
  `.cyr`, or `as = "cyr"` in the rules ([ADR 0015](docs/adr/0015-texels-as-a-table-of-words.md)).
- `--size N` for `convert` and `pack`: the image is halved until no side has more than N texels.

### Fixed
- `sync`, which sankoch includes, is locked with the other modules of the standard library. Before, a build took it from whichever toolchain was there.

## [0.1.0] - 2026-12-28

### Added
- **image** — PNG, JPEG, BMP and GIF from a file or from memory, within limits on the file, the sides and the memory. A small file that claims to be a huge
  picture is refused before anything is unpacked, and a refused one leaves nothing behind.
- **light** — between sRGB bytes and light, exact both ways.
- **mipmap** — every level down to one texel: the exact average of the area, as light, weighted by opacity, for odd sizes too
  ([ADR 0009](docs/adr/0009-a-mipmap-is-an-exact-average.md)).
- **blocks**, **ktx2** — KTX2 files with every mipmap, in BC1, BC3, BC4, BC5 or BC7. An image whose sides are no multiples of 4 is refused, as nothing could
  load it ([note 004](docs/architecture/004-sides-are-multiples-of-four.md)).
- **kinds** — besides colors: `normal` (averaged as directions, BC5), `orm` (occlusion, roughness and metalness as glTF packs them, BC7), `height` and `mask`
  (one number, BC4). A format that can't hold the kind is refused ([ADR 0008](docs/adr/0008-the-kind-decides.md)).
- **normal** — a normal map from heights, `--from height`: white lies `--depth` above black, as a part of the image's width
  ([ADR 0010](docs/adr/0010-depth-is-a-part-of-the-width.md)).
- **pack**, **hada pack** — occlusion, roughness and metalness from images of their own, or from a number, into one image.
- **check**, **hada check** — what looks wrong about an image, or about all in a folder: sides that are no multiples of 4, an image that looks like another
  kind, a normal map whose y points down, and with `--repeats` edges that don't meet
  ([ADR 0011](docs/adr/0011-check-says-what-was-measured.md)).
- **pattern** — noise, layers of it, grain, rings and bricks, which repeat without a seam ([guide](docs/guides/patterns.md)).
- **material**, **params**, **run** — a computed texture is a program: a function says what is at one place, and `hada_main` gives it the commands `params`,
  `check` and `build`, which writes color, normals, and occlusion with roughness and metalness ([guide](docs/guides/writing-a-texture.md)).
  [examples/oak.cyr](examples/oak.cyr) is the first, and the stool of [katachi](https://github.com/MacCracken/katachi) is made of it.
- PNG files, for glTF: when the name to write ends in `.png`. Written by selah 1.1.0.
- **hada convert** — from an image to a KTX2 file, in three efforts: `draft` in BC1 or BC3, `normal` with the few modes of BC7 that matter most, five to seven
  times faster than `best` for 0.4 to 0.8 dB ([ADR 0004](docs/adr/0004-bc-formats-and-three-efforts.md)). Several processes share the work, and the bytes
  don't show how many.
- `scripts/gates.sh`: suites and bytes on three targets, Khronos's validator, limits in dB, the command, the files on a graphics card, and a fuzzer.
- The repository, from `cyrius init`, on cyrius 6.7.24.
- The [plan](docs/development/plan.md), the [roadmap](docs/development/roadmap.md) to 1.0.0, eleven [decisions](docs/adr/README.md) and four
  [notes](docs/architecture/README.md) on what the code has to respect.
- `scripts/probes`: the program that answered the four questions of M0. It is no part of the library.
