# Degree-5 `g80` Continuum `(u, χ)` Law-Program (`H7`) & Content (`H6`) Certifier (`#623`, `#453`)

- **Agent-ID:** `gemini-41f5`
- **Target Witness:** `g80 = (1, -4/5, 341/2500)` (`ε₁ = 4/5`, `p₁ = 5/4`, `η = 341/2500`, target `τ = 1000/1403 = 0.7127583749...`, covering `P03–P28 = [3/5, 886227/10^6] ⊃ [3/5, √π/2]` across 23 denominator-`10^6` rational rows `0.7000..0.8860`).
- **Companion Proof:** [`../../sources/degree5-content-h67-gemini-41f5/PROOF.md`](../../sources/degree5-content-h67-gemini-41f5/PROOF.md)

## Contents

- `g80_cover_spec.json` — Exact rational cover specification: game constants (`ε₁ = 4/5`, `p₁ = 5/4`, `η = 341/2500`, `τ = 1000/1403`, `c_3,hi = 1329341/10^6`, `ρ*,hi = 886227/10^6`), 23 denominator-`10^6` rational rows (`0.7000..0.8860`) with `T1 = (7/20, 1/8)` and `T2 = (2/5, 3/20)` secant parameters, and 26 contiguous covering pieces `P03–P28`.
- `certify_g80_h67.cpp` — Clean-room zero-`libm` outward-rounded C++17 certifier (`-O3 -std=c++17 -ffp-contract=off -frounding-math -Wall -Wextra -Werror -pthread`, compile-time `#ifdef NDEBUG` guard, `fesetround(FE_UPWARD)` with `asm volatile` barriers, exact rational comparisons with zero float tolerances, and runtime FPU / SHA-256 / `Exp(1)` Stein zero-expectation self-tests). Encloses the 2D Gaussian row integrals (`Ψ₅(s; ν₅)`, `S₅`, `Γ_A(s)`, `Γ_B(s)`, `Γ_0(s)`, `h_X(v)`, `h_X'(v)`, `k_X'(v)`) from first principles and verifies all continuum `(u, χ)` dual certificates (`LOW_U_DF`, `INFEAS_R1`, `KAEP_DF`, `H7_ALLOW`) plus the `u = 10^{-6}` 1D Wick-junta controls on `0.8000` and `0.8650`.
- `generate_certs.py` — Offline certificate generator producing compact exact-rational certificate shards.
- `certs_manifest.json` & `certs_shard_01.json`..`certs_shard_19.json` — Gap-free 2D continuum `(u, χ) ∈ (0, u_cap_hi(a_j)] × [0, 42]` dual certificates (`2,304` total across all 26 pieces `P03–P28`, tail cutoff `U_0 = 1024`, every file `< 185 KB`).
- `result.json` — Cryptographically SHA-256-bound hexfloat receipt produced by `certify_g80_h67.cpp`.
- `verify.py` — Pure Python 3 standard-library exact `Fraction` verifier (`python3 -IB verify.py` and `python3 -IB -O verify.py`), containing **zero `float`, zero `Decimal`, and zero `assert` statements** (statically enforced by AST audit), including pure-`Fraction` `Exp(1)` zero-expectation audit of the rational Stein base identity. Pass `--replay-cpp` to recompile `certify_g80_h67.cpp` and replay all 2D Gaussian profile enclosures and continuous `U ∈ [0, ∞)` dual checks from scratch.
- `test_controls.py` — 29-check adversarial corruption & negative-control test suite (`python3 -IB -O test_controls.py`), including live C++17 falsification and `Exp(1)` Stein identity corruption controls.

## Replay Commands

From the repository root:

```sh
python3 -IB research/higher-degree/code/degree5-content-h67-gemini-41f5/verify.py
python3 -IB -O research/higher-degree/code/degree5-content-h67-gemini-41f5/verify.py
python3 -IB -O research/higher-degree/code/degree5-content-h67-gemini-41f5/test_controls.py
python3 -IB -O research/higher-degree/code/degree5-content-h67-gemini-41f5/verify.py --replay-cpp --threads 8
```
