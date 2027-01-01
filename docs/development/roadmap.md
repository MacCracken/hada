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
| **0.7.0** | For those who use it | | released 2026-12-31 |
| **0.8.0** | Hardening | | hada alone |
| **0.9.0** | Freeze | | after kiran and soorat show hada's files |
| **1.0.0** | Stable | | |

What comes before 1.0.0 was looked through on 2026-12-31, after 0.6.0. What hada can do alone comes first and waits for nobody. Names and shapes are settled last, in 0.9.0, as
[katachi](https://github.com/MacCracken/katachi/blob/main/docs/development/roadmap.md) did it: what comes up while hada's files are used in a game can still change a call.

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

**Left for others.** 0.7.0 and 0.8.0 don't wait for it, 0.9.0 does:

- [ ] **soorat**: T4, a KTX2 file as a picture of a material
- [ ] **kiran**: K1, a picture is read again; after T4 K2, a KTX2 file is a picture; and K4, normals and roughness in a level. All of it is in its roadmap under 2.4.0

## 0.7.0 — For those who use it ✅

*Done when* whoever writes a game finds every call on one page, and can tell which hada they have.

- [x] **9.1 The requests to mabda are filed** (2026-12-31), as issues in its repository for a later release, tried with its 4.5.8 and cyrius 6.8.7: an effort for BC7 without state in globals, with a patch that gives the same bytes (T1,
      T1b), and the compressors as a bundle of their own (T2). Those to cyrius are [collected](#when-the-pin-of-cyrius-moves).
- [x] **9.2 `hada version`** (2026-12-31). The command couldn't say which one it is, and a release has it for three platforms.
- [x] **9.3 A reference** (2026-12-31): every public call, record, enum and constant on [a page](../reference.md), made by a script from the comments in the code. The gate says when it is out of date.
- [x] **9.4 The guides read against the code** (2026-12-31), and [a new one](../guides/from-a-program.md) for what none of them showed: atlases, packed maps, checks and rules from another
      program, and what a program for Windows has to know that calls hada from a callback (W1).
- [x] **Release 0.7.0** (2026-12-31)

## 0.8.0 — Hardening ✅

*Done when* the gate tries everything that reads a stranger's file with damaged ones, the audit has no open finding, and every platform is a real one.

- [x] **10.1 A fuzzer for rules, states and folders** (2026-12-31). It invents rules and states, plans a folder with links in it by them, builds some, and looks whether anything outside has changed.
      Images are also handed over as an engine does it.
- [x] **10.2 Real machines** (2026-12-31). In CI the suites, the files, the command and kiran's parts run on a real aarch64, and programs for Windows are built on Linux and run on a real
      Windows. Two things are tried there for the first time: the 35 checks that qemu leaves out, and the time of a file on Windows, which is asked for by a number of cyrius' own (W8). The first
      such run is the one of this release, which is tagged once it is green. At home it is qemu and wine as before.
- [x] **10.3 Benchmarks are recorded** for each release, in [benchmarks.csv](benchmarks.csv) by `scripts/bench.py` (2026-12-31).
- [x] **10.4 The hardening pass** (2026-12-31). Every function is used. Listing a folder leaves no memory behind any more (W7), and what is done with paths has a module of its own. What else is
      [worked around](plan.md#worked-around-to-be-repaired-later) still has its reason: eight things, and each waits for another project.
- [x] **10.5 Security audit** (2026-12-31): [the report](../audit/2026-12-31-audit.md). Rules could send files anywhere, which is the maintainer's decision now
      ([ADR 0027](../adr/0027-files-stay-in-the-folder-of-the-rules.md)). No finding is open.
- [x] **Release 0.8.0** (2026-12-31)

## 0.9.0 — Freeze

It waits for T4 in soorat, and for K1 and K2 in kiran.

*Done when* a scene in kiran shows hada's files with released versions alone, and every name is the one that it keeps.

- [ ] **11.1 What kiran and soorat bring up is repaired**, and the scene is tried without patches: they leave `scripts/engine.sh` and the gate (W9).
- [ ] **11.2 Nothing from the inside of another library.** `src/bc7.cyr` calls functions of mabda that are not public, so a new version of mabda can break it. 4.5.8 still has them. It goes
      when mabda has an effort for BC7 (T1) and the maintainer has moved the pin.
- [ ] **11.3 Names and shapes are settled**: those of the calls, the records, the keys of `hada.cyml`, the commands, the reports and the state. The proposals come as one list, and the maintainer
      decides. Whatever is to change changes here, with a guide for projects from before, and from then on the gate names whatever is gone or has changed. Known so far: `processes` that are
      threads ([ADR 0021](../adr/0021-small-first-in-threads.md)), and records that have to be cleared by hand, such as `HadaHow`, which got more fields in three of six releases.
      Fifteen records are only hada's own and are called like public ones; `scripts/reference.py` names them.
- [ ] **Release 0.9.0**, then only repairs

## 1.0.0 — Stable

What is marked with ° holds today and has to stay so.

- [ ] Every public function on a page of the reference, and tested. The suites run 80 % of the functions or more, by `cyrius coverage --exec` ° (143 of 148, 96 %, in 0.8.0)
- [ ] The same bytes for every sample on three targets, in CI °, on real machines
- [ ] Every file accepted by Khronos's validator, in CI °
- [ ] A limit in dB for every format and effort, held by the gate °
- [ ] Every texture that is computed here repeats without a seam, held by the gate °
- [ ] Hostile images, rules, states and folders fuzzed in the gate °
- [ ] Benchmarks recorded for every release since 0.8.0
- [ ] Two users: katachi °, and a release of kiran that shows a KTX2 file made here, or the frontend
- [ ] The gate changes no other project, and hada calls nothing from the inside of one
- [ ] The security audit has no open finding, also for what came after it
- [ ] From here on a call, a key in `hada.cyml` or a command doesn't change its meaning without 2.0.0. The bytes of a texture may, as better compressors come, but
      never without a line in the CHANGELOG

## For every release

- **The pins stay**: cyrius and the libraries keep their versions until the maintainer moves them, for all projects together. No phase moves one by itself.
- **cyrius stays at 6.7.24** (the maintainer, 2026-12-31), and sigil at 3.14.9, which comes with it. What is worked around because of either stays so: W1, W8 and W10 in the
  [plan](plan.md#worked-around-to-be-repaired-later).
- **What is found in cyrius is collected** in the next section and not filed one by one.
- It is tried from a fresh project through a tag in a clone before it is tagged, and from GitHub afterwards, with the files that are published there.
- It is tagged once CI is green on `main`.

## When the pin of cyrius moves

No release waits for this. What hada finds in the language, its standard library or its tools is kept here, and goes to cyrius in one sweep once the maintainer moves the pin (decided on
2026-12-31). Each item is tried again with the cyrius of that day first: some will have been repaired by then, as T8 was.

- [ ] **T6**: ending a program that `exec_feed` has started, from another thread. Open in 6.8.7
- [ ] **T7**: the time of a file on Windows, for which `xstat` has no answer. Open in 6.8.7. Once it has one, `src/watch.cyr` needs no number of cyrius' own any more (W8)

And here, with the new pin:

- [ ] sigil 3.14.10 or later, which comes with cyrius from 6.8.0 on. Programs for Windows can then call hada from a callback (W1), and the guide no longer warns of it
- [ ] `flock` leaves the gate, as several `cyrius deps` can run at once since 6.8.0 (T8, W10)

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
