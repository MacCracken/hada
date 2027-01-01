# Architecture Decision Records

Decisions about hada — what we chose, the context, and the consequences we accept. Use these when a future reader would reasonably ask *"why did we do it this way?"*

## Conventions

- **Filename**: `NNNN-kebab-case-title.md`, zero-padded to four digits. Never renumber.
- **One decision per ADR.** If a decision supersedes a prior one, add a new ADR and set the old one's status to `Superseded by NNNN`.
- **Status lifecycle**: `Proposed` → `Accepted` → (optionally) `Superseded` or `Deprecated`.
- Use [`template.md`](template.md) as the starting point.

## ADR vs. architecture note vs. guide

| Kind | Lives in | Answers |
|---|---|---|
| ADR | `docs/adr/` | *Why did we choose X over Y?* |
| Architecture note | `docs/architecture/` | *What non-obvious constraint is true about the code?* |
| Guide | `docs/guides/` | *How do I do X?* |

## Index

| # | Decision | Plan |
|---|---|---|
| [0001](0001-a-library-and-a-command.md) | A library and a command of its own, called hada | D1, D3, D9 |
| [0002](0002-computed-textures-are-programs.md) | A computed texture is a program with parameters | D4 |
| [0003](0003-ktx2-and-png.md) | KTX2 for the graphics card, PNG for glTF | D5 |
| [0004](0004-bc-formats-and-three-efforts.md) | BC formats, at three levels of effort | D6 |
| [0005](0005-same-bytes-on-every-target.md) | The same input gives the same bytes on every target | D7 |
| [0006](0006-new-pixel-code-starts-here.md) | New pixel code starts here and moves to ranga when a second project needs it | D8 |
| [0007](0007-katachi-first.md) | katachi is the first user | D2 |
| [0008](0008-the-kind-decides.md) | The kind of an image decides how it is treated | — |
| [0009](0009-a-mipmap-is-an-exact-average.md) | A mipmap is the exact average of the one before it | — |
| [0010](0010-depth-is-a-part-of-the-width.md) | The depth of a height map is a part of its width | — |
| [0011](0011-check-says-what-was-measured.md) | `check` warns by limits that were measured | — |
| [0012](0012-rules-one-over-the-other.md) | A folder is made by rules that lie one over the other | — |
| [0013](0013-told-by-checksum.md) | What has changed is told by checksum | — |
| [0014](0014-an-atlas-has-no-seams.md) | An atlas has only as many levels as its borders last | — |
| [0015](0015-texels-as-a-table-of-words.md) | A source file holds texels as a table of words | — |
| [0016](0016-a-surface-is-packed-whole.md) | A surface is packed whole or not at all | — |
| [0017](0017-a-cut-out-keeps-its-size.md) | A cut-out keeps its size when it is known where it is cut | — |
| [0018](0018-programs-start-only-when-allowed.md) | Rules start a program only when whoever builds allows it | — |
| [0019](0019-heights-first.md) | What needs its neighbours gets the heights first | — |
| [0020](0020-a-texture-inside-another-program.md) | A texture is built into the program that shows it | — |
| [0021](0021-small-first-in-threads.md) | Maps follow a slider: small first, made by threads | — |
| [0022](0022-the-build-is-one-call.md) | The build is one call, in place or in the background | — |
| [0023](0023-programs-and-lists.md) | A texture is written as a program, or made in the window as a list | — |
| [0024](0024-times-say-when-to-look.md) | A build follows its folder: times say when to look, checksums what to make | — |
| [0025](0025-an-engine-asks-in-its-own-words.md) | An engine asks in its own words, and its format is a wish | — |
| [0026](0026-solid-colors-say-so.md) | A file of solid colors says so | — |
| [0027](0027-files-stay-in-the-folder-of-the-rules.md) | Files stay in the folder of the rules unless whoever builds allows more | — |
