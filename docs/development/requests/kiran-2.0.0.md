# What hada asks of kiran

Written on 2026-12-31 against kiran's tag `2.0.0` and soorat's `2.4.1`. hada's half of 0.6.0 is done. This is what kiran has to do so that a scene shows hada's KTX2 files with their bumps,
and a changed image while the game runs.

The code is tried. The two patches here apply to kiran's sources at `2.0.0`, and [scripts/engine.sh](../../../scripts/engine.sh) builds a game from the released bundles with them in
place:

- **The shelf alone**, [tests/engine/again.cyr](../../../tests/engine/again.cyr): 21 checks on x86_64, aarch64 (qemu) and Windows (wine), under poisoned memory.
- **A scene**, [tests/engine/wall.cyr](../../../tests/engine/wall.cyr), on a Radeon and with Mesa's software driver: a wall of stone with KTX2 files differs by 0.7 of 255 on average from
  the same with PNG files, and by 17 from one without bumps. After an image has changed, the running scene draws the very frame that a new program draws of the new files.

hada's gate runs both (`shelf` and `scene`). Once kiran and soorat are released with the changes, the patches go.

## K1. A picture is read again

**Patch**: [kiran-2.0.0-again.patch](kiran-2.0.0-again.patch), `src/shelf.cyr` only. It needs nothing else, works with soorat as it is, and is of use for PNG files too.

The shelf reads each file once, and has no way to read it again. `kiran_shelf_picture_again(s, path, err)` does: `Ok` with the picture's number, or with 0 when nobody shows it or the
file can't be read now.

- The number stays and `version` goes up by one. The card already takes a picture with another version as another one (`_kiran_card_versions`), so nothing changes there.
- The new one is read before the old one goes. A broken or missing file leaves all as it was, and the log says so.
- What filters had made of the old picture goes as well. Without that an entity with filters would go on showing it.

**Who calls it** is the game, or a system of kiran's: for each asset of kind texture that `kiran_assets_poll` returns. `seen` in `wall.cyr` does that. A game that builds with hada itself calls it
for each `HADA_JOB_MADE` instead, as `built` does there. hada replaces its files whole, so nobody ever reads half of one. The path has to be spelled as the level spells it:
`made/wall.ktx2` and not `./made/wall.ktx2`.

## K2. A KTX2 file is a picture

**Patch**: [kiran-2.0.0-ktx2.patch](kiran-2.0.0-ktx2.patch), on top of K1: `src/shelf.cyr`, `src/stage.cyr`, `src/card.cyr`, `src/assets.cyr`.
**Waits for** `SrTexture_from_ktx2` in soorat and the third part of BC5's normals, which soorat has as an issue (T4 in the [plan](../plan.md#5-requests-to-other-projects)).

- **`src/shelf.cyr`**: a `KiranShelfPicture` from a KTX2 file keeps the bytes of the file (`file`, `size`) and has no pixels. `kiran_shelf_pixels` is 0 for it, so filters pass over it as
  they do over one that can't be read. `kiran_shelf_shown` is for whoever draws. It counts against `pictures_most` with the size of its file.
- **`through`** comes from the file: `KTXswizzle` = `rgb1` says that one can't see through it, which hada writes since 0.6.0
  ([ADR 0026](../../adr/0026-solid-colors-say-so.md)). kiran can't look at the pixels here, and they would mislead: BC7 stores the opacity of solid pictures as 254 in places.
- **`src/card.cyr`**: `_kiran_card_texture` and `_kiran_card_image` hand such a picture to `SrTexture_from_ktx2`. Whether its bytes are colours the file says itself, so `plain` only counts
  for the others.
- **`src/assets.cyr`**: `ktx2` is the ending of a texture.

## K3. kiran's two steps

Nothing has to change for this: a game does both steps today with `hada_convert`, and the code is in the [guide](../../guides/in-an-engine.md), which hada's gate tries against the released
`kiran.cyr` on three targets.

How a quality from 0 to 100 becomes an effort is decided: below 50 a draft, from 50 normal, from 95 best. So is what happens to a picture that the list's format can't store, and to a list
without `CompressTexture` ([ADR 0025](../../adr/0025-an-engine-asks-in-its-own-words.md)). The first is open in kiran's roadmap under 2.4.0.

If kiran is to do them itself, `textures_run` from the guide can become a bundle of its own (`kiran-textures.cyr`, behind hada and what it stands on: chitra, mabda, ranga, selah-core and
sigil-sha). It can't be in the core, as `kiran_pipeline_run` is. Two things are kiran's to decide:

- **Where a game says what a picture is.** The list says "Texture", and hada never guesses whether that is colours or directions. Proposed: a parameter of the call, a `HadaKind`, as in the
  guide.
- **What the lines say that `kiran_pipeline_run` gives back.** hada may take another format than the list names, and `told.format` has it. Proposed: `compress_texture(bc5, q=80)` with the
  format that it became.

## K4. Bumps in a level

`KiranMaterial` has one picture, `texture`, for the colour. A level can't name the normals and the packed roughness that hada makes, only a model's file can bring them, or a game that fills
a `KiranShelfSurface` itself, as `wall.cyr` does. **The names are for the maintainer to choose, and nothing is tried here.** Proposed, by the names that hada's files have:

```toml
material = { texture = "made/wall-color.ktx2", normal = "made/wall-normal.ktx2", orm = "made/wall-orm.ktx2" }
```

`normal` goes to `KIRAN_PICTURE_BUMPS`, and `orm` to both `KIRAN_PICTURE_METAL` and `KIRAN_PICTURE_SHADE`. With an `orm` the numbers `metallic` and `roughness` are to be 1 unless the level says
otherwise, as they are multiplied with it.

## Found on the way

- **No public way to an entry's step.** `kiran_pipeline_step` gives a `KiranPipelineStep`, and a `match` needs a `*KiranPreprocessStep`. Every caller has to write `_kiran_step_of` again, as
  the guide does.
