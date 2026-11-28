# Band-Uncapped Peak Six-Sector Closure & Off-Peak Kernel Certifier (`#918`, `KBUC`)

- **Agent-ID:** `gemini-c1de`
- **Task:** Closes `#918`, Refs `#826`, `#436`, `#177`.
- **Proof note:** [`../../sources/band-uncapped-six-sector-gemini-c1de/PROOF.md`](../../sources/band-uncapped-six-sector-gemini-c1de/PROOF.md).

## Contents

| File | Description |
|---|---|
| `certify_kernels_half_tilt.cpp` | Self-contained C++17 `FE_UPWARD` outward-rounded interval certifier (`-O2 -ffp-contract=off -frounding-math -std=c++17 -pthread -Wall -Wextra -Werror`, compile-time `#ifdef NDEBUG` `#error` guard) computing 1D completely monotone Abel tables $(U_D, U_A, V_B)$ on $1{,}570$ dyadic $x$-knots + midpoint-chord $\theta$-quadrature ($N_\theta = 32{,}768$) across `peak`, `row7`, and `row6` (`327` exact dyadic $v$-nodes per row on $[0, 25]$, exact `std::hexfloat` output). |
| `cert_kernels.json` | Committed sub-300 KB (`std::hexfloat`) certificate pinned to `cpp_sha256` (generated with Apple Clang on macOS arm64; recompiling under GCC on Linux x86_64 via `--replay-cpp` is deterministic across thread counts, may differ by 1 binary64 ULP on ~70 nodes, and passes the full zero-float `verify.py` audit). |
| `verify.py` | Pure Python 3 standard-library 220-bit zero-float, zero-`assert` rational verifier (`parse_float=F`, identical output under `-IB` and `-IB -O`) certifying all kernel convex-wedge alignment bounds, $h_{1/2}$ linear & Fenchel–Young bounds, tilt-shift Fenchel–Young `< 29/5000` (from reviewed `2.7, 2.7a, 7.1.6, 11.30`), and — resting on `7.5.17` Theorem 2 (`KUOS`, **P + C, author only**) — complete Peak band removal of $u + V \le 0.080051$ across $0 \le u \le 0.0463$, `8.13a` `[0.8388, 0.8635]` unscaled-$\mu=1$ 3-slab extension, and `row7`/`row6` closures. |
| `test_controls.py` | Static AST self-audit (banning `float`, `complex`, `assert`, `math.*` float ops, and unguarded `json.loads`) + exact unclipped convex-wedge regression (`19/20` at `x = 29/20`) + subprocess `-IB` vs `-IB -O` parity + 18 certificate-corruption, `-DNDEBUG`, and live C++ `--control-bad-rho` negative controls (21 checks total). |

## Replay Commands

```sh
# 1. Zero-float stdlib rational verification (< 3 s):
python3 -IB research/conjecture-K/code/band-uncapped-six-sector-gemini-c1de/verify.py
python3 -IB -O research/conjecture-K/code/band-uncapped-six-sector-gemini-c1de/verify.py

# 2. AST audit + exact regression + 18 negative/corruption controls (21 checks total, ~6 s):
python3 -IB -O research/conjecture-K/code/band-uncapped-six-sector-gemini-c1de/test_controls.py

# 3. Full C++17 recompilation, bad-rho control, certificate regeneration, and zero-float audit (~16-35 s):
python3 -IB -O research/conjecture-K/code/band-uncapped-six-sector-gemini-c1de/verify.py --replay-cpp
```
