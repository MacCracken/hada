# hada — Roadmap

> The order of work up to 1.0.0. Each phase is one step: it ends with its tests, documents and a CHANGELOG entry, and the gate passes. The
> [plan](plan.md) has the reasons and the measurements; [`state.md`](state.md) says where it stands.

The kiran port keeps priority over all of this.

| Release | Theme | Milestone | State |
|---|---|---|---|
| — | Preparation | M0 | done 2026-12-27 |
| **0.1.0** | From an image to a texture | M1 to M3 | released 2026-12-28 |
| **0.2.0** | A whole folder | M4 | all phases done 2026-12-28, not released |
| **0.3.0** | In the engine | M5 | after kiran's port |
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

## 0.2.0 — A whole folder

*Done when* a game builds all its textures with one command, and a second run without changes does nothing.

- [x] **4.1 Rules** (2026-12-28) by name or folder: kind, size, effort.
- [x] **4.2 Only what has changed** (2026-12-28), told by checksum; a report as text and JSON.
- [x] **4.3 Atlases** (2026-12-28): many small images in one, with a table of their places.
- [x] **4.4 Pixels as a Cyrius source file** (2026-12-28), for games without a loader, as katachi's tables are for models.
- [ ] **Release 0.2.0**

## 0.3.0 — In the engine

*Done when* a scene in kiran loads a KTX2 file made here.

- [ ] **5.1 kiran's steps** `CompressTexture` and `GenerateMipmaps` call hada.
- [ ] **5.2 New files while the game runs**: a changed image is made again and loaded.
- [ ] **Release 0.3.0**

## 0.9.0 — Hardening

- [ ] **9.1 Names and shapes of the calls are settled**
- [ ] **9.2 The hardening pass** (P(-1)): cleanliness, tests, benchmarks before and after, dead code
- [ ] **9.3 Security audit** in `docs/audit/`: every reader of a file from outside
- [ ] **9.4 Documents**: every public function, and the guides read against the code
- [ ] **Release 0.9.0**, then only repairs

## 1.0.0 — Stable

- [ ] Every public function documented and tested, 80 % coverage or more
- [ ] The same bytes for every sample on three targets, in CI
- [ ] Every file accepted by Khronos's validator, in CI
- [ ] A limit in dB for every format and effort, held by the gate
- [ ] Hostile images fuzzed
- [ ] Benchmarks recorded
- [ ] Two users: katachi, and kiran or the frontend

## Out of scope for 1.0

- Painting textures: rasa, or the frontend
- ASTC, ETC2, Basis Universal, and HDR in BC6H
- Loading only the parts in view: soorat's roadmap
- Video
