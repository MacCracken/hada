# 0023 — A texture is written as a program, or made in the window as a list

**Status**: Accepted
**Date**: 2026-12-29

## Context

A computed texture is a program ([ADR 0002](0002-computed-textures-are-programs.md)), and a window can turn its parameters
([ADR 0021](0021-small-first-in-threads.md)). In a window people will also want to make a surface that nobody has written yet. What they make has to be saved, opened again, changed, and taken
back step by step. katachi has the same question about models (its phase 7.2), and there should be one answer.

A window can't open a program for that: it can hold anything, and changing it in one place while keeping the rest as it was written is a compiler's work.

## Decision

**Both.** What somebody writes is a program, as before. What is made in the window is **a list of steps, saved as data**.

- **A step is one call with its numbers**: a pattern, and what it does to the surface, such as a color blended in, a height raised, or a roughness. It works on what the steps before it
  have made.
- **It is a list and no graph.** The order says what comes over what, as with layers of paint.
- **A list can be written out as a program**, to go on with by hand. There is no way back.
- **hada reads the list and computes it**, with the same patterns and the same bytes as a program that makes the same calls.

katachi's edits fit the same form: each is one call with numbers and changes nothing when it fails.

This is the decision alone. The file's form, reading it, and writing it out as a program are phase 7.5.

## Consequences

- **Positive** — Taking back is leaving out the last step, and the window needs only one way to do it, for shapes and surfaces.
- **Positive** — A list from a stranger runs no code. A program does.
- **Positive** — A list can be compared and reviewed like the rules in `hada.cyml`.
- **Negative** — There is a file format to keep working. From 1.0.0 on, old lists have to open.
- **Negative** — A list comes from strangers and is read, so it has to be checked and fuzzed.
- **Negative** — A list can do less than a program: no loops, and no patterns of its own.

## Alternatives considered

- **Programs only.** Nothing new to maintain. The window could only turn the parameters of textures that exist.
- **A graph of nodes**, as other tools have it. It can do more, and needs a much larger editor, an order that has to be worked out, and something else for models, which are made step by
  step.
- **The window writes programs and reads only its own.** One form for everything, but the first change by hand would shut the window out, and opening one would mean running it.
