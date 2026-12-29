# 002 — mabda's BC7 keeps its state in globals

**Affects**: compressing on several cores.

`mabda_bc7_encode` (4.5.4) is not thread-safe: the search for a block's best mode lives in module globals, as its comment says. Two threads would spoil
each other's blocks without an error.

Blocks don't depend on each other, so an image can be cut into strips whose height is a multiple of 4, each compressed in a **process** of its own. Tried on
2026-12-27 with 512 × 512 texels on a busy machine with 16 threads: 10.1 s in one process, 2.2 s in eight, and the strips put together are the same bytes.

`src/share.cyr` does this with rows of blocks: each child takes every n-th row and writes it into shared memory. Rows of a child that was stopped are made again
by the parent. On Windows there is no such child, and one process does all of it.

Texels of a computed texture never come near mabda, so threads compute them, on Windows too ([ADR 0021](../adr/0021-small-first-in-threads.md)). A program can have such a thread at
work while it compresses. The children are therefore begun with `fork_safe`, which holds the allocator's locks in the meantime: a child that begins while another thread has one
would wait for it forever.
