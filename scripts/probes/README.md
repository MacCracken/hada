# Probes

A throwaway program that answered the questions of M0. It is no part of the library, and M1 replaces it. The answers are in the
[plan](../../docs/development/plan.md#probes).

```sh
cd scripts/probes
cyrius build src/tex.cyr build/tex
build/tex gen oak 256 build/oak.png
```

| Run | Answers | Needs |
|---|---|---|
| `build/tex bc7 build/oak.png V`, V from 0 (every mode) to 4 | P1: time and quality | — |
| `build/tex bc7 build/oak.png 0 I 8 build/part$I.bin`, for I from 0 to 7 at once, then `cat` | P1: several processes | — |
| `build/tex gen check 64 build/check.png && build/tex half build/check.png` | P2: averages | — |
| `build/tex ktx2 build/oak.png build/oak.ktx2 bc7 srgb && ktx validate build/oak.ktx2` | P3: the file | Khronos's [KTX-Software](https://github.com/KhronosGroup/KTX-Software) |

P1 also used a screenshot of a game, which is not in the repository. Any image will do whose width is a multiple of 4.
