# 0003 — KTX2 for the graphics card, PNG for glTF

**Status**: Accepted
**Date**: 2026-12-27

## Context

A compressed texture with its mipmaps needs a container. mabda loads KTX2 and DDS. glTF 2.0 takes only PNG and JPEG, and soorat's loader keeps to that.

## Decision

hada writes KTX2 (Khronos, version 2.0) and PNG. A KTX2 file stands beside a `.glb`, not in it.

## Consequences

- **Positive** — An open, specified format, and Khronos's own `ktx validate` checks every file.
- **Positive** — PNG lets a `.glb` carry its images today.
- **Negative** — A game that wants compressed textures loads them next to the model, until soorat reads an extension for it.

## Alternatives considered

- **DDS.** mabda loads both; one is enough to write, and DDS has no validator.
- **Basis Universal in glTF** (`KHR_texture_basisu`). It would work on phones as well. Nothing in AGNOS writes or reads it.
