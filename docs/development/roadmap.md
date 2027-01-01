# hada — Roadmap

> The order of work up to 1.0.0. Each phase is one step: it ends with its tests, documents and a CHANGELOG entry, and the gate passes. The
> [plan](plan.md) has the reasons and the measurements; [`state.md`](state.md) says where it stands.

**The goal**: every texture of a game, painted or computed, comes out right from one build, and the same library stands under kiran and under the frontend for
modeling that [katachi](https://github.com/MacCracken/katachi) is made for.

| Release | Theme | Milestone | State |
|---|---|---|---|
| — | Preparation | M0 | done 2026-12-27 |
| **0.1.0** | From an image to a texture | M1 to M3 | released 2026-12-28 |
| **0.2.0** | A whole folder | M4 | released 2026-12-28 |
| **0.3.0** | Everything in one build | M5 | released 2026-12-29 |
| **0.4.0** | More surfaces | M6 | released 2026-12-29 |
| **0.5.0** | Ready for the frontend | M7, hada's half | released 2026-12-29 |
| **0.5.1** | Rules in CYML too | | released 2026-12-29 |
| **0.6.0** | In the engine | M8, hada's half | released 2026-12-31 |
| **0.9.0** | Hardening | | |
| **1.0.0** | Stable | | |

## 0.1.0 — From an image to a texture ✅

*Done when* katachi's stool is made of oak that hada computed, and `katachi-view` shows it.

- [x] **M0 Preparation** — repository, decisions, probes
- [x] **1.1 Images and mipmaps** (2026-12-27). Reading through chitra, within a limit on size and memory. Every mipmap, averaged in linear light. The
      gate on three targets came with it.
- [x] **1.2 KTX2** (2026-12-28). The writer, with every BC format that mabda has. Each file accepted by `ktx validate`, and drawn by a graphics
      card as it went in.
- [x] **1.3 `hada convert`** (2026-12-28), the three efforts, several processes, and limits in dB in the gate.
- [x] **2.1 Kinds** (2026-12-28). Color, normal, occlusion with roughness and metalness, height, one channel; BC4 and BC5.
- [x] **2.2 Normal maps from heights** (2026-12-28), and several maps packed into one. PNG files for glTF came with it.
- [x] **2.3 `hada check`** (2026-12-28): wrong sizes, images that look like another kind, normal maps with y pointing down, seams where a texture
      should repeat.
- [x] **3.1 Patterns** (2026-12-28) that repeat without a seam: noise, grain, rings, bricks.
- [x] **3.2 Textures as programs** (2026-12-28), with parameters and all maps of a material at once. Oak is the first.
- [x] **3.3 The stool in oak** (2026-12-28), together with phase 5.3 of katachi. `katachi-view` shows it.
- [x] **Release 0.1.0** (2026-12-28)

## 0.2.0 — A whole folder ✅

*Done when* a game builds all its textures with one command, and a second run without changes does nothing.

- [x] **4.1 Rules** (2026-12-28) by name or folder: kind, size, effort.
- [x] **4.2 Only what has changed** (2026-12-28), told by checksum; a report as text and JSON.
- [x] **4.3 Atlases** (2026-12-28): many small images in one, with a table of their places.
- [x] **4.4 Pixels as a Cyrius source file** (2026-12-28), for games without a loader, as katachi's tables are for models.
- [x] **Release 0.2.0** (2026-12-28)

## 0.3.0 — Everything in one build (M5) ✅

*Done when* one `hada.cyml` names painted images, maps that are packed, and the oak; one `hada build` makes them all; and another number of rings makes only the
oak again.

- [x] **5.1 Packed maps by rules** (2026-12-28). `[[pack]]` puts `steel-rough.png` and `steel-metal.png` into one file, for every surface whose images are named like
      that. One that lacks an image is an error.
- [x] **5.2 Computed textures by rules** (2026-12-28). `[[texture]]` names a program and its parameters, and its maps are made again when either changes. It is started
      only with `--programs`, as a file of rules may come from a stranger ([ADR 0018](../adr/0018-programs-start-only-when-allowed.md)).
- [x] **5.3 Checks by rules** (2026-12-28). `hada check hada.cyml` looks at every image as the kind that its rule gives it, and at the edges of those that are said to repeat.
- [x] **5.4 Cut-outs keep their size** (2026-12-28). A leaf got thinner with every level. With the opacity from which the game shows it, each level keeps as much of the
      leaf as the first one has ([ADR 0017](../adr/0017-a-cut-out-keeps-its-size.md)).
- [x] **5.5 Many small images at once** (2026-12-28). More than half of the time for 300 icons was waiting: each file was put safely on the disk before the next one
      began. Several at a time take about half as long.
- [x] **Release 0.3.0** (2026-12-29)

## 0.4.0 — More surfaces (M6) ✅

*Done when* stone, steel and cloth stand beside the oak, each with all its maps and without a seam, and a model of katachi wears one of them.

- [x] **6.0 Names stay in their folder on Windows too** (2026-12-29). A `\` in a name led out of it, and `--prune` followed a made-up state there.
- [x] **6.1 More patterns** (2026-12-29): cells for stone and leather, threads for cloth, scratches, planks and tiles. Each repeats without a seam and is compared with a second
      calculation, as the first ones are.
- [x] **6.2 What needs its neighbours** (2026-12-29). A texel knows only its own place ([ADR 0002](../adr/0002-computed-textures-are-programs.md)). A pass over the
      heights gives what it can't know: how open a place is to the light, worn edges, dirt in the corners ([ADR 0019](../adr/0019-heights-first.md)).
- [x] **6.3 Stone, steel and cloth** (2026-12-29) as examples with parameters and pictures. The stool of katachi has a cushion of the cloth.
- [x] **Release 0.4.0** (2026-12-29)

## 0.5.0 — Ready for the frontend (M7, hada's half) ✅

The window is the first step of the frontend, in a repository of its own, and katachi has [its own half](https://github.com/MacCracken/katachi/blob/main/docs/development/roadmap.md)
of the same release. This is what the frontend needs from hada.

*Done when* the frontend shows a slider for each parameter of the oak, and the surface on the model follows while it is moved. **hada's half is there; the frontend isn't yet**, so the
window itself is still to show it. Until then a program without a window stands in for it: the maps follow, and katachi's stool takes them from memory.

- [x] **7.1 A texture without a program of its own** (2026-12-29). Another program includes it, asks for its parameters and gets its maps in memory, without a file and
      without a command line ([ADR 0020](../adr/0020-a-texture-inside-another-program.md)). They go straight onto a material of katachi: its stool with maps from memory
      is the same file as with the PNGs.
- [x] **7.2 Small first** (2026-12-29). While a slider moves, the maps are made at 256 × 256, and at full size once it rests. A calculation that nobody waits for any more
      stops. Threads do it while the window goes on drawing ([ADR 0021](../adr/0021-small-first-in-threads.md)), and textures take a sixth of the time on Windows. Packing the maps
      into PNG takes twice as long as computing them, so a window has to take the pixels.
- [x] **7.3 The build as one call** (2026-12-29), which says how far it is and can be stopped, in place or in the background. The loop was in the command, and whoever builds a
      folder would have had to write it again ([ADR 0022](../adr/0022-the-build-is-one-call.md)).
- [x] **7.4 A decision** (2026-12-29): what is written is a program, and what is made in the window is saved as a list of steps. The same goes for katachi's models, its
      phase 7.2 ([ADR 0023](../adr/0023-programs-and-lists.md)).
- [x] **6.4 Heights with 16 bits** (2026-12-29), moved here from 0.4.0. A PNG with 16 bits gives them all to its normal map, so gentle slopes have no steps. chitra 1.5.0 keeps
      them (T5).
- [x] **Release 0.5.0** (2026-12-29)
- [x] **Release 0.5.1** (2026-12-29): the rules of a folder are a CYML file, `hada.cyml`, or a TOML file as before.

Not in a release yet: **7.5 A texture as a list of steps**, which 7.4 decided: its file, reading and computing it, writing it out as a program, and a fuzzer. It comes when the
window does.

## 0.6.0 — In the engine (M8, hada's half) ✅

kiran's port is done: kiran 2.0.0 is out since 2026-12-31.

*Done when* a scene in kiran shows a KTX2 file made here with its bumps, and an image that is changed while the game runs is seen in it. **hada's half is there; kiran and soorat can't do
it yet** in the versions that are released, 2.0.0 and 2.4.1. What they have to change is written and tried: with it in copies of their releases the scene does both, and the gate holds that.

- [x] **8.1 kiran's steps** (2026-12-31). `CompressTexture` and `GenerateMipmaps` only write a line into a log in kiran 2.0.0. `hada_convert` does both, and a game can put it in their place
      today ([guide](../guides/in-an-engine.md)). A quality below 50 is a draft, from 95 on best ([ADR 0025](../adr/0025-an-engine-asks-in-its-own-words.md)). Files of solid colors say so,
      as an engine has to know what one can see through ([ADR 0026](../adr/0026-solid-colors-say-so.md)).
- [x] **8.2 On the screen, hada's part** (2026-12-31). soorat's materials take normals, roughness and metalness since 2.1.2 (T3). That it takes a KTX2 file, and works out the third part of
      a normal, which BC5 leaves out, is an issue there with its code and nine files to test against (T4).
- [x] **8.3 New files while the game runs, hada's part**: `hada_build_follow` builds again when something changes, and says which files are new (2026-12-29,
      [ADR 0024](../adr/0024-times-say-when-to-look.md)). What kiran has to do to show them is a [request](requests/kiran-2.0.0.md) with patches (2026-12-31).
- [x] **Release 0.6.0** (2026-12-31)

**Left for others**, and nothing here waits for it:

- [ ] **soorat**: T4, a KTX2 file as a picture of a material
- [ ] **kiran**: K1, a picture is read again; after T4 K2, a KTX2 file is a picture; and K4, normals and roughness in a level
- [ ] Then here: the patches leave the gate (W9), and the scene is tried with the releases alone

## 0.9.0 — Hardening

- [ ] **9.0 The scene with released versions.** Once kiran and soorat have their halves of 0.6.0, `scripts/engine.sh` runs without patches.
- [ ] **9.1 Names and shapes are settled**: those of the calls, of `hada.cyml`, and of the reports. Whatever is to change changes here, with a guide for projects
      from before.
- [ ] **9.2 Nothing from the inside of another library.** `src/bc7.cyr` calls functions of mabda that are not public, so every new version of mabda can break it. It
      goes when mabda has an effort for BC7 (T1) and the maintainer has moved the pin.
- [ ] **9.3 The hardening pass** (P(-1)): what is [worked around](plan.md#worked-around-to-be-repaired-later) is gone or still has its reason; cleanliness, tests, benchmarks before and after, dead code.
- [ ] **9.4 Security audit** in `docs/audit/`: images, `hada.cyml`, `hada.state`, command lines, and what 5.2 decided about programs. Rules and states get fuzzers of
      their own, as images have one.
- [ ] **9.5 Documents**: every public function, and the guides read against the code.
- [ ] **Release 0.9.0**, then only repairs

## 1.0.0 — Stable

What is marked with ° holds today and has to stay so.

- [ ] Every public function documented and tested. The suites run 80 % of the functions or more, by `cyrius coverage --exec` ° (95 % on 2026-12-28)
- [ ] The same bytes for every sample on three targets, in CI °
- [ ] Every file accepted by Khronos's validator, in CI °
- [ ] A limit in dB for every format and effort, held by the gate °
- [ ] Every texture that is computed here repeats without a seam, held by the gate °
- [ ] Hostile images °, rules and states fuzzed
- [ ] Benchmarks recorded for every release
- [ ] Two users: katachi °, and kiran or the frontend
- [ ] The security audit has no open finding
- [ ] From here on a call, a key in `hada.cyml` or a command doesn't change its meaning without 2.0.0. The bytes of a texture may, as better compressors come, but
      never without a line in the CHANGELOG

## For every release

- **The pins stay**: cyrius and the libraries keep their versions until the maintainer moves them, for all projects together. No phase moves one by itself.
- It is tried from a fresh project through a tag in a clone before it is tagged, and from GitHub afterwards.

## When somebody asks for it

- **A palette in source files**, for a quarter of the size ([ADR 0015](../adr/0015-texels-as-a-table-of-words.md))
- **Sizes that are no halves** of the image ([ADR 0012](../adr/0012-rules-one-over-the-other.md))
- **Layers and cube maps** in one KTX2 file. mabda loads both, but without mipmaps so far
- **A sharper filter** for mipmaps, as a choice ([ADR 0009](../adr/0009-a-mipmap-is-an-exact-average.md))

## Out of scope for 1.0

- Painting textures: rasa, or the frontend
- Making shapes, and laying textures on them: [katachi](https://github.com/MacCracken/katachi)
- ASTC, ETC2, Basis Universal, and HDR in BC6H
- Loading only the parts in view: soorat's roadmap
- Video
