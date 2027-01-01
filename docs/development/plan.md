# hada: plan

> **ACCEPTED, 2026-12-27**: the maintainer gave it a repository of its own, chose the name hada (D1) and took D2 to D9 as proposed. **M0 is done**: the
> repository exists, the decisions are [ADRs](../adr/README.md), and the four [probes](#probes) are answered. The [roadmap](roadmap.md) has the phases
> up to 1.0.0.

**In one sentence:** a Cyrius library and a command that turn painted or computed images into the textures a game loads, with mipmaps, compressed for
the graphics card and checked.

---

## 1. What it is

### 1.1 How it is used

```sh
hada convert oak.png oak.ktx2 --kind color        # mipmaps, BC7, one file
hada convert bumps.png bumps.ktx2 --kind normal --from height
hada check textures/                              # wrong sizes, wrong kinds, seams
```

A texture can also be computed. It is then a small program with parameters, as a katachi model is:

```sh
./oak params
./oak build out/ --set rings=14 --set size=1024   # color, normal and roughness together
```

The kind decides the rest. Colors are averaged in linear light, normals are made unit length again on each mipmap, and roughness is never treated as
a color. Doing this by hand is where textures go wrong.

### 1.2 What is there and what is missing

Checked in the sources of all repositories on 2026-12-27.

| Step | There today | Missing |
|---|---|---|
| Read PNG, JPEG, BMP, GIF | chitra 1.5.0 | — |
| Write PNG, JPEG | selah 1.1.0 (`selah_encode_rgba`) | — |
| Colors, resizing, filters | ranga 2.5.0 | averaging for mipmaps: its resizing drops pixels ([note 001](../architecture/001-resizing-is-no-average.md)) |
| Mipmaps | soorat, for the square faces of an environment only | any image, by kind |
| Compress for the graphics card | mabda 4.5.4: BC1, BC3, BC4, BC5, BC7, on the CPU | speed for BC7 (§1.3) |
| Load KTX2 and DDS | mabda | — |
| Write KTX2 | mabda's tests build some by hand | the writer |
| Normal maps from heights, several maps in one image, atlases | — | all |
| Noise | hisab | patterns: rings, grain, bricks |
| Something that runs the steps by kind | — | all. kiran's `PreprocessPipeline` only writes a log line, and its port kept it so |

### 1.3 What the compressors cost

Tried with a throwaway program on 2026-12-27: mabda's bundle builds into a plain Cyrius program in 2.2 s, and its compressors run without a graphics
card. One 512 × 512 image with noise, one core of a Ryzen 7 5800H that had other work:

| Format | Time | For |
|---|---|---|
| BC1 | 0.02 s | drafts, colors without alpha |
| BC5 | 0.6 s | normals |
| BC7 | **11.5 s** | colors in the finished game |

BC7 at that speed takes minutes for a texture of 2048 × 2048. Three things help: fewer of its modes, which is four times faster for half a decibel on a
screenshot ([ADR 0004](../adr/0004-bc-formats-and-three-efforts.md)); several processes, four to five times faster with eight; and not compressing again what
has not changed.

---

## 2. Decisions

| # | Question | Proposed | Not chosen |
|---|---|---|---|
| — | Home | **A repository of its own.** Decided 2026-12-27 | kiran: a game should load finished files. katachi: it makes shapes. ranga: it knows no GPU formats |
| **D1** | Name | **hada** (肌, Japanese: skin, the surface of a thing; smiths call the grain of a blade's steel so). Beside katachi, form. No repository of ours, nothing in the AUR or on PyPI; a small npm package has it | kime (肌理, texture, the closest in meaning): the name of a Korean input method. tvacha (त्वचा, Sanskrit: skin): free as well. mokume (木目, wood grain): used on PyPI |
| **D2** | First user | **katachi 0.3.0**, phase 5.3: the stool in oak, shown by `katachi-view` | kiran: its port comes first. The frontend: not begun |
| **D3** | Form | A library and a command, both plain Cyrius: no graphics card, no gcc | Only a library: a game's build wants a command |
| **D4** | Computed textures | Programs with parameters, as katachi's models | A graph of nodes: needs a window, and can come from the frontend later |
| **D5** | Files | KTX2 for the graphics card, PNG for glTF | DDS: mabda loads both, one is enough to write |
| **D6** | Compression | BC7 for colors, BC5 for normals, BC4 for one channel, BC1 for drafts. Three efforts: draft, normal, best | ASTC and ETC2, for phones: nothing in AGNOS writes them |
| **D7** | Accuracy | The same input gives the same bytes on every target, as in katachi | Best effort: no test could compare files |
| **D8** | New pixel code | Starts here, and moves to ranga when a second project needs it (katachi's rule for geometry, for pixels) | ranga from the start |
| **D9** | License, toolchain | GPL-3.0-only; cyrius 6.7.24 and mabda 4.5.4, as soorat | — |

---

## 3. Start gate

| # | Condition | Today |
|---|---|---|
| G1 | The maintainer accepts §2 | done, 2026-12-27 |
| G2 | One user agrees to use one real texture (D2) | done, 2026-12-27: katachi's stool |
| G3 | chitra, ranga, selah and mabda are released in Cyrius | done |

The gate is open. The kiran port keeps priority. Phase 5.3 of katachi needs no unwrapping: the stool can take a texture with `katachi_uv_box` today, so hada doesn't have
to wait for katachi 0.2.0.

---

## 4. Milestones

Each ends with its tests on x86_64, aarch64 and Windows, `cyrius audit`, benchmarks and the CHANGELOG. **M1 to M3 are the first release, 0.1.0.** The
[roadmap](roadmap.md) cuts them into phases. M5 to M8 were laid out on 2026-12-28; until then "in the engine" was M5, and everything would have waited for kiran's port.

| | Work | Done when |
|---|---|---|
| **M0** ✅ | Repository from `cyrius init`, the decisions as ADRs, the probes below | done, 2026-12-27 |
| **M1 One image** ✅ | read, mipmaps in linear light, BC1 and BC7, write KTX2; `convert` | Khronos's `ktx validate` accepts the file, mabda loads it, and its picture is the PNG's within a set limit |
| **M2 Kinds** ✅ | color, normal, packed roughness and metalness, height; normal maps from heights; BC4 and BC5; `check` | each kind has an image that is treated wrongly without its kind, and right with it |
| **M3 Computed textures** ✅ | patterns that repeat without a seam, parameters, all maps of a material at once | katachi's stool is made of oak, and `katachi-view` shows it |
| **M4 A whole folder** ✅ | rules by name or folder, only what has changed, several processes, a report as JSON; atlases; pixels as a Cyrius source file for games without a loader | a game builds its textures with one command |
| **M5 Everything in one build** ✅ | packed maps, computed textures and checks by the same rules; cut-outs that keep their size | one build makes painted, packed and computed textures, and only what has changed |
| **M6 More surfaces** ✅ | more patterns; what a texel can't know alone | stone, steel and cloth beside the oak, and a model of katachi wears one |
| **M7 Ready for the frontend** ✅, hada's half | a texture in memory, small previews, the build as one call | a slider changes the oak on the model while it is moved |
| **M8 In the engine** ✅, hada's half | kiran's two steps done by hada, and what kiran and soorat have to change, tried in copies of their releases | a scene in kiran shows a KTX2 file made here with its bumps |

### Probes

Run on 2026-12-27 with cyrius 6.7.24, chitra 1.4.2, ranga 2.5.0, selah 1.1.0 and mabda 4.5.4, on a Ryzen 7 5800H that had other work. The program is in
`scripts/probes/`.

| # | Question | Answer |
|---|---|---|
| P1 | How much faster is BC7 on eight cores, and with fewer of its modes? How much worse does that look? | **4.6 times with eight processes**, the same bytes. **About 4 times with the few best modes**, 0.6 dB worse on a screenshot and 0.8 on oak, 1.4 on noise. Mode 6 alone is about 15 to 20 times faster and nearly as good on oak, but 5.6 dB worse on the screenshot. No photo was tried ([ADR 0004](../adr/0004-bc-formats-and-three-efforts.md)) |
| P2 | Does ranga's resizing average well enough for mipmaps? | **No.** It drops three of four pixels when it halves ([note 001](../architecture/001-resizing-is-no-average.md)). The average is written here |
| P3 | What does `ktx validate` insist on for a mipmapped BC7 file in sRGB? | A data format descriptor that agrees with the format, and mipmaps packed smallest first without a gap ([note 003](../architecture/003-what-ktx2-insists-on.md)). The probe's files pass for BC1, BC5 and BC7 |
| P4 | How large does a tool become that uses all four libraries, and how long does it compile? | **390 KB**, with unused code left out. **2.6 to 2.9 s** |

Beyond the questions: a computed image as PNG, and its BC7 file with every mipmap, were the same bytes on x86_64, aarch64 (qemu) and Windows (wine).

---

## 5. Requests to other projects

Each is checked against the target's issues first. T4 is filed in soorat, with its code and files to test against; what kiran has to do is a
[request](requests/kiran-2.0.0.md) with patches. Those to mabda are filed, as issues there, for a later release of it. Those to cyrius are
collected until its pin moves, and go there in one sweep ([roadmap](roadmap.md#when-the-pin-of-cyrius-moves)).

| # | Where | Request | Needed by |
|---|---|---|---|
| T1 | mabda | **An effort for BC7**: `mabda_bc7_encode` with the few modes that matter most (6, 5, 4, and mode 1 or 7 with the two best partitions where a block is still off). Filed on 2026-12-31 with a patch against 4.5.8 that gives the same bytes, `docs/development/issues/2026-12-31-bc7-with-an-effort-and-in-threads.md` there. Measured in [ADR 0004](../adr/0004-bc-formats-and-three-efforts.md) | worked around: `src/bc7.cyr` calls internal functions of the pinned version, until phase 11.2 |
| T1b | mabda | **BC7 without state in globals**, so that threads can share the work. In the same issue and patch as T1. In 4.5.8 four threads spoil about 3,000 of 4,096 blocks; with the patch none | nothing yet, processes do |
| T2 | mabda | **The compressors as a bundle of their own.** They need no graphics card, and the whole bundle has 2.7 MB, the small one would have 163 KB. Filed on 2026-12-31, `2026-12-31-the-block-compressors-as-a-bundle.md`. A game that has soorat too would have them twice, which the issue leaves open | M1, worked around |
| T3 | soorat | **More maps on a static mesh.** It took a color map only (L5 in [katachi's plan](https://github.com/MacCracken/katachi/blob/main/docs/development/plan.md)) | **done in soorat 2.1.2**: `SrModelPipeline`'s materials take five pictures, and kiran 2.0.0 draws with them |
| T4 | soorat | **KTX2 as a material's texture**, and the third part of a normal, which BC5 leaves out. Filed on 2026-12-31 as `docs/development/issues/2026-12-31-ktx2-pictures-for-a-material.md` there, open in 2.4.1. Tried as [soorat-2.4.1-ktx2.patch](requests/soorat-2.4.1-ktx2.patch) | M8 on the screen |
| T5 | chitra | **PNG with 16 bits a channel kept**, as a choice | done in chitra 1.5.0 and used since 6.4 |
| T6 | cyrius | **Ending a program that `exec_feed` has started**, when another thread says so. Still open in 6.8.7 (read on 2026-12-31): it gives no number of the program, and ends one only when its time is up | stopping a build in the middle of a computed texture; it is waited for |
| K1 | kiran | **A picture is read again** when its file has changed. Needs nothing else ([request](requests/kiran-2.0.0.md)) | M8 on the screen |
| K2 | kiran | **A KTX2 file is a picture** on the shelf and on the card. After T4 | M8 on the screen |
| K3 | kiran | **Its two steps done by hada**, if kiran is to do them itself. A game can today | nothing |
| K4 | kiran | **Normals and packed roughness in a level's `material`**, whose names the maintainer chooses | bumps without a model's file or code |
| T7 | cyrius | **A file's time on Windows.** `xstat` always answers -1 there, as `GetFileAttributesExW` isn't wired. Still so in 6.8.7 (read on 2026-12-31), which gives "no consumer" as the reason: hada is one | worked around: W8 |
| T8 | cyrius | **Two `cyrius deps` at once.** When both clone the same release into `~/.cyrius/deps`, one of them finds half of it and fails | **done in cyrius 6.8.0** (2026-12-21), which kana had asked for. With 6.7.24 it is worked around: W10 |

### Worked around, to be repaired later

All of it works today. A repair that needs another version of a library waits until the maintainer moves the pins.

| # | What | Where | Repaired when |
|---|---|---|---|
| W1 | **sigil stays at 3.14.9**, the version that cyrius 6.7.24 ships; 0.2.0 was released with 3.16.2, which belongs to cyrius 6.8. On Windows, 3.14.9's SHA-256 changes registers (rdi, rsi, xmm6, xmm7) that a caller written in C expects back. The command never meets that. A Windows program that calls hada from a callback, such as a window's, may | `cyrius.cyml` | the pin of cyrius moves to 6.8.0 or later, which comes with sigil 3.14.10. Until then it stays (the maintainer, 2026-12-31) |
| W2 | **Four functions from the inside of mabda** make BC7 fast: `_bc7_init`, `_bc7_cand`, `_bc7_part_errs`, `_bc7_top_parts` | `src/bc7.cyr`, `src/blocks.cyr` | T1, phase 11.2 |
| W3 | **Processes in place of threads** for compressing, as mabda's BC7 keeps its state in globals. Windows has no such processes, so one does all of that there. Computed textures have threads since 7.2 | `src/share.cyr` | T1b |
| W4 | **All of mabda is built in** for its compressors. The gate leaves out its warnings about graphics calls that Windows doesn't have | `cyrius.cyml`, `scripts/gates.sh` | T2 |
| W5 | **The gate leaves out one more warning**: the libraries' tables take 144 KB, more than cyrius advises | `scripts/gates.sh` | T2, for the most part |
| W7 | **Listing a folder leaves memory behind**: `dir_walk_checked` and the like take it where nothing is freed, about 0.2 kB for each image and build. Only a program that builds again and again notices | `src/folder.cyr` | phase 10.4, here: `dir_list_into`, which cyrius 6.7.24 has and `src/watch.cyr` uses, leaves nothing behind |
| W8 | **`FindFirstFileW` by its number**, for the time and size of a file on Windows, as cyrius' own `lib/fs_win.cyr` calls it. The number belongs to the toolchain and could change with it; the tests under Wine would show that | `src/watch.cyr` | T7, once the pin of cyrius moves |
| W9 | **The gate changes kiran and soorat**: its parts `shelf` and `scene` take their releases and put the code in that hada asks for | `scripts/engine.sh`, `docs/development/requests/` | both are released with K1, K2 and T4 |
| W10 | **The gate's parts take releases one after the other**, with `flock` around `cyrius deps` | `scripts/gates.sh`, `scripts/engine.sh` | the pin of cyrius moves to 6.8.0 or later (T8) |

---

## 6. Testing

- **Exact answers.** Mipmaps of images whose averages are known; a slope's normal from its formula.
- **Independent readers.** Khronos's `ktx validate` and mabda's loader read every file.
- **Same bytes.** One digest for each sample, equal on three targets.
- **Quality.** Each compressed image is unpacked again and compared, with a limit for each format in dB.
- **Hostile input.** Images come from strangers: a limit on size and memory, and a fuzzer.
- **In the engine.** A game with kiran's released bundles prepares its images, and a scene on the graphics card shows KTX2 files as it shows PNG files, also after one has changed.

---

## 7. Not planned

- Painting textures: that is rasa's work, or the frontend's.
- ASTC, ETC2 and Basis Universal; HDR textures in BC6H, which mabda doesn't write.
- Loading only the parts in view (streaming, virtual textures): that is on soorat's roadmap.
- Video.

---

## 8. Risks

| Risk | Handling |
|---|---|
| BC7 is too slow for daily work | three efforts, several processes, nothing done twice; T1 |
| It grows into an image editor | §7; it changes images only on the way to the graphics card |
| Its first user can show only colors | the stool's file has all maps; `katachi-view` draws the color and the average roughness. soorat takes the others since 2.1.2 (T3) |
| It takes time from the kiran port | the port has priority; nothing here blocks it |
| kiran takes hada's files late, and 1.0 needs a second user | the code for it is tried and ready, and the frontend counts as well |
