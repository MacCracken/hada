# Architecture notes

Non-obvious constraints, quirks, and invariants that a reader cannot derive from the code alone. Numbered chronologically — never renumber.

Not decisions (those live in [`../adr/`](../adr/)) and not guides (those live in [`../guides/`](../guides/)). An item here describes *how the world is*, not *what we chose* or *how to do something*.

## Items

| # | Note | What it affects |
|---|---|---|
| [001](001-resizing-is-no-average.md) | ranga's resizing is no average | every mipmap |
| [002](002-bc7-keeps-state-in-globals.md) | mabda's BC7 keeps its state in globals | compressing on several cores |
| [003](003-what-ktx2-insists-on.md) | What a KTX2 file has to have | the KTX2 writer |
| [004](004-sides-are-multiples-of-four.md) | An image's sides have to be multiples of 4, and at most 8192 | everything that is written |
