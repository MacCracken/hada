# hada — Current State

> Refreshed every release. CLAUDE.md is preferences/process/procedures
> (durable); this file is **state** (volatile).

**Last updated**: 2026-12-31

## Version

**0.8.0**, of 2026-12-31, as 0.6.0 and 0.7.0 are. 0.3.0 to 0.5.1 are from 2026-12-29, 0.1.0 and 0.2.0 from the day before that.

## Where it stands

- **M0 is done**: the repository, the decisions, and the probes' answers.
- **M1 is done** (phases 1.1 to 1.3): `hada convert` turns a color image into a KTX2 file with every mipmap, in three efforts, over several processes.
- **Phase 2.1 is done**: normal maps, packed roughness and metalness, heights and single channels, each averaged and compressed as its kind needs.
- **Phase 2.2 is done**: normal maps from heights, occlusion, roughness and metalness packed into one image, and PNG files for glTF.
- **M2 is done** with phase 2.3: `hada check` says what looks wrong about an image, or about all in a folder.
- **Phase 3.1 is done**: noise, grain, rings and bricks that repeat without a seam ([guide](../guides/patterns.md)).
- **Phase 3.2 is done**: a texture is a program that gives all maps of a surface at once ([guide](../guides/writing-a-texture.md)). `examples/oak.cyr` is the
  first.
- **M3 is done** with phase 3.3: katachi's stool is made of this oak, and `katachi-view` shows it.
- **Phase 4.1 is done**: `hada build` makes a whole folder by rules ([guide](../guides/a-whole-folder.md)).
- **Phase 4.2 is done**: a second build makes only what has changed, and reports as text or JSON.
- **Phase 4.3 is done**: many small images in one, by `hada atlas` or by rules.
- **M4 is done** with phase 4.4: an image as a source file, for programs that can't load one.
- **Phase 5.1 is done**: roughness, metalness and occlusion of every surface are packed by rules, and one that lacks an image is an error.
- **Phase 5.2 is done**: computed textures are made by rules, and their programs started only with `--programs`.
- **Phase 5.3 is done**: `hada check hada.cyml` looks at every image as the kind that its rule gives it.
- **Phase 5.4 is done**: with `cutoff` a leaf keeps its size in every level.
- **Phase 5.5 is done**: small images are made side by side.
- **M5 is done** with that: one build makes painted, packed and computed textures.
- **Phases 6.1 to 6.3 are done**: cells, cloth, scratches, planks and tiles; what a texel knows of its neighbours; stone, steel and cloth.
- **M6 is done** with that: the stool of katachi 0.1.2 has a cushion of the cloth.
- **Phase 7.1 is done**: another program includes a texture and gets its maps in memory ([guide](../guides/in-another-program.md)).
- **Phase 7.2 is done**: the maps follow a slider, small ones first, made by threads while the window goes on drawing.
- **Phase 7.3 is done**: a whole build is one call, which a window can follow and stop ([guide](../guides/a-whole-folder.md#from-another-program)).
- **7.4 is decided**: what is made in the window is saved as a list of steps, beside the programs ([ADR 0023](../adr/0023-programs-and-lists.md)).
- **Phase 6.4 is done**: a normal map from a PNG with 16 bits a channel uses them all.
- **M7 is done**, hada's half of it. That the surface follows on the model is for the frontend to show.
- **The rules are CYML or TOML** since 0.5.1: `hada.cyml`, or `hada.toml` when there is none.
- **Phase 8.1 is done**: a game with kiran 2.0.0 prepares its images by kiran's list of steps, done by `hada_convert` ([guide](../guides/in-an-engine.md)).
- **Phase 8.2 is done as far as hada goes**: that soorat takes a KTX2 file is an issue there (T4), with its code and nine files to test against.
- **Phase 8.3 is done as far as hada goes**: `hada_build_follow` makes a changed image again while a program runs ([guide](../guides/a-whole-folder.md#while-the-program-runs)). What kiran
  has to do to show it is a [request](requests/kiran-2.0.0.md) with patches.
- **M8 is done**, hada's half of it. Released kiran and soorat show no KTX2 file yet; with the changes in copies of them a scene shows a wall with its bumps, and an image that changes.
- **Phases 9.1 to 9.4 are done**: the requests to mabda, `hada version`, [a reference](../reference.md) of every call, and [a guide](../guides/from-a-program.md) to the library from a program.
- **Phases 10.1 to 10.5 are done**: a fuzzer for rules, states and folders, real machines in CI, recorded benchmarks, and [an audit](../audit/2026-12-31-audit.md) without an open finding. Files
  leave the folder of the rules only with `--outside`.
- **Next: 0.9.0, the freeze**, once kiran and soorat show hada's files ([roadmap](roadmap.md)). 7.5, a texture as a list of steps, comes with the window.

## Toolchain

- **Cyrius pin**: `6.7.24` (in `cyrius.cyml [package].cyrius`)

## Tests

- 21 suites with 1389 checks on x86_64, 1364 on Windows and 1354 on aarch64, at home by wine and qemu. In CI both are real machines since 0.8.0. Under qemu 35 are left out: one program can't start another
  there
- a game with kiran's released bundle and its list of steps, as the guide shows it, on the same three
- kiran's shelf and a scene of kiran's on the graphics card, with what hada asks kiran and soorat to change. Tried on 2026-12-31 on a Radeon and with Mesa's software driver
- the mipmaps of 64 images, 29 KTX2 files, a PNG and a source file, the same bytes on all three. Khronos's `ktx validate` 4.4.2 accepts the files without a warning
- the same files drawn on a graphics card, or by Mesa's software driver, and compared with the images. Both were tried on 2026-12-28. In the meantime threads
  make a texture, as in a window (2026-12-29)
- limits in dB for each effort, on six computed images, and for each other kind
- the command: what it writes on Linux and Windows, and what it refuses
- computed textures: oak, stone, steel and cloth, the walls in the guide, the oak inside another program, and one that is wrong on purpose
- two fuzzers under poisoned memory. One has 20,000 damaged or invented images a run, and 1,500 handed over as an engine does it. The other has 120,000 files of rules, 120,000 states, 30,000 plans and 400
  builds, and looks whether anything outside of the folder has changed
- folders as strangers could send them, on Linux and Windows: files for another folder, links, pipes, and names that give orders to a terminal
- `bash scripts/gates.sh` runs all of it. In CI each platform has a machine of its own, and a missing one is a failure, not a skipped part
- the command for each platform, as a release has it, writes the same file and says its version
- the code in the guides and the README, and every name that they use

## Speed

Since 0.7.0 each release has its numbers in [benchmarks.csv](benchmarks.csv), from `python3 scripts/bench.py --record`. 0.8.0 is as fast as 0.7.0 was: it changed nothing about texels, and the measured
differences, mostly within 8 %, are those of a machine with other work. A second build of 10,000 unchanged images takes 0.40 s, where it was 0.35.

From before that:

`cyrius bench tests` on a Ryzen 7 5800H with other work (a load of 13 on 16 threads), 2026-12-27. Every mipmap of an opaque image: 5 ms for 256 × 256, 84 ms for
1024 × 1024, 1.3 s for 4096 × 4096. Transparency and odd sizes take about twice as long.

On 2026-12-28 at a load of 4, for 1024 × 1024 and in turns with phase 1.3: opaque colors 37.8 ms (36.3 in 1.3), with transparency 62 ms (66), 1023 × 1023 78 ms
(78). Normals take 39 ms, three plain numbers 30 ms.

`hada convert` with a photo of 768 × 512 and eight processes: 0.3 s as a draft, 0.7 s normal, 4.9 s best.

Keeping the size of a cut-out adds 7 ms to 139 ms for the mipmaps of 1024 × 1024 texels with transparency, at a load of 19 (2026-12-28).

A pattern at 256 × 256 places on one core: noise 6 ms, five layers of it 32 ms, grain 5 ms, rings 21 ms, bricks 2 ms.

Since 0.4.0, on 2026-12-29 at a load of about 20: cells 68 ms, scratches 57 ms, planks 8 ms, cloth 3 ms. A texture that knows its neighbours takes 4.2 s more for
1024 × 1024 on one core, 0.6 s with eight processes. As PNG with eight processes stone took 4.8 s, steel 3.0 s, cloth 3.3 s and the oak 1.9 s, at a load of 26.

One step of a slider in another program, on 2026-12-29 at a load of about 25: the oak at 256 × 256 takes 28 ms with eight processes, and packing its three maps into PNG
60 ms more. After 160 steps the program takes no more memory than after 40.

A window that calls `hada_texture_follow` every 16 ms gets new small maps in every second picture while a slider moves (cloth: every third or fourth), and those at full size 0.2 to
0.4 s after it rests (cloth: 0.6 to 0.9 s). A call takes 0.03 to 0.25 ms on average and 1 to 3 ms at most, on 2026-12-29 at a load of 4 to 8. Under Wine it is much the same.

From an image in memory to BC7 with every mipmap, eight processes, oak and stone of 1024 × 1024 at a load of 4 to 6 (2026-12-31): 0.5 to 0.7 s as a draft, 0.7 to 1.0 s normal, 8.4 to
8.5 s best. Reading the PNG isn't in that.

Oak with all its maps at 1024 × 1024, at a load of 14: 1.4 s as PNG, 4.4 s as KTX2 with eight processes; 3.2 s and 27 s with one. A draft takes 2.5 s and 15 s,
nearly all of it for the normal map, as BC5 knows no efforts.

`hada build` with 306 images, 300 of them 64 × 64 and 6 of 1024 × 1024: 11.5 s the first time, 0.04 s when nothing has changed. A small image takes 16 ms. That was
0.2.0. Since 5.5 small images are made side by side: 100 of 64 × 64 take 2.8 s instead of 5.1 s, the middle one of seven runs each, in turns, at a load of 22.

## Dependencies

- stdlib — see `cyrius.cyml`
- chitra 1.5.0 — reading PNG, JPEG, BMP and GIF, and PNG with 16 bits a channel
- mabda 4.5.4 — compressing. The gate also loads the files through it
- selah 1.1.0 — writing PNG. It brings ranga 2.5.0 with it
- sigil 3.14.9 — SHA-256, in its bundle `sigil-sha`

## Users

- kiran: none yet. Its 2.0.0 has hada named for two steps and does nothing in them; a game can use both together (since 0.6.0)
- katachi: the oak and the cloth of its stool, as six PNG files in its `examples/textures/` ([ADR 0007](../adr/0007-katachi-first.md)). It holds the files and doesn't
  depend on hada. The gate keeps their digests, so a change to them shows here
