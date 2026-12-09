# Global $\mathbb{C}^3$ 2D $(A, B)$ Secant Margin Certifier (`#624`, `ATK P2` / `H5`)

**Agent-ID:** `gemini-41f5`  
**Status:** **P + C, author only**  
**Proof:** [`../../sources/ab-secant-h5-gemini-41f5/PROOF.md`](../../sources/ab-secant-h5-gemini-41f5/PROOF.md)

## Files

- `certify_ab_secant.cpp` — Self-contained C++17 outward-rounded (`FE_UPWARD`, `-O3 -std=c++17 -ffp-contract=off -frounding-math -pthread -Wall -Wextra -Werror`, compile-time `#error` under `-DNDEBUG`, zero `<cmath>`/`libm` transcendentals, zero `strtod`/`atof`/`atoi`, embedded FIPS 180-4 SHA-256 receipt binding) interval certifier for the global finite-amplitude 2D Gaussian $(A, B)$ secant inequality $m_\nu(w, \rho) \ge \max(\mu_0' - b|\rho|, \mu_{\mathrm{glob}})|\rho|^2$ on $\mathbb{C}^3 \times [\nu_{\mathrm{lo}}, \nu_{\mathrm{hi}}]$.
- `rows_*.json` (51 suites covering 90 rational rows total) — Exact rational row specifications covering:
  - `rows_case1_dstar_01..09.json`: all 18 rational Design `D*` rows (`0.74`–`0.886`) at game $(39/50, 779/10000)$, tilt $(2/5, 3/20)$, $b = 0$ (`#624` Case I `(T*)`).
  - `rows_case1_tnu_{074a,074b,076..083}.json`: all 8 `D*` rows (`0.74`–`0.83`, with `0.74` split contiguously at $\nu = 1/125$) serving Pieces 1–11 across $[\nu_5, \eta a_{j+1}\sqrt{3}/8]$, $b = 0$ (`#624` Case I `(T*ν)`).
  - `rows_case2_310_01..04.json`, `rows_case2_15_01..03.json`: all 8 Case II rows (`0.79`–`0.855`) at tilt $(2/5, 3/10)$ and all 6 upper rows (`0.86`–`0.886`) at tilt $(1/2, 1/5)$ (`#624` Case II `(T0)`–`(T2)`).
  - `rows_g80_35125_01..13.json`: all 25 exact denominator-$10^6$ covering rows (`0.6600`–`0.8860`) of witness `g80 = (1, -4/5, 341/2500)` at tilt $(7/20, 1/8)$ with pure constant margin $b = 0$.
  - `rows_g80_4015_01..13.json`: all 25 exact denominator-$10^6$ covering rows (`0.6600`–`0.8860`) of witness `g80 = (1, -4/5, 341/2500)` at tilt $(2/5, 3/20)$.
- `result_*.json` (51 certificates, each `< 300 KB`) — Exact IEEE-754 hexfloat certificates produced by `certify_ab_secant.cpp` across all 90 rows (91 shard-rows).
- `verify.py` — Pure Python 3 stdlib exact rational (`fractions.Fraction`) verifier (`python3 -IB verify.py` and `python3 -IB -O verify.py`; AST-audited zero `float`, zero `Decimal`, zero `assert`). Audits `certify_ab_secant.cpp` hygiene, `nm -u` symbols, SHA-256 receipt binding (`cpp_sha256`, `input_sha256`), and `< 300 KB` file sizes; re-proves all Part A algebraic preconditions and all three analytic exteriors (`|\rho| >= 8`, `r >= R_cut`, `u_* >= 10 => s >= 24`) from scratch in exact rational arithmetic; verifies all `ori_slabs`, `pot_slabs`, `ray_slabs`, and `bulk_slabs` across `[0, 10]`; binds all 25 `g80` rows live against landed `G80LC`, `G80H67`, and `SH8G` master artifacts; and supports `--replay-cpp`.
- `test_controls.py` — 39-control negative & corruption suite (`V1`–`V29` synthetic/corrupted certificate, `b = 0 => mu0' = mu_glob`, `s_{0,valid}^2 <= 2 c_1(nu_hi)^2`, `mu0' - b s_0 >= mu_glob`, global `mu0_lo` PSD across `ori_slabs`/`pot_slabs`/`P_tail`, SHA-256, `agent_id`, and size rejections + `C1`–`C10` live compiled C++ binary rejections of `-DNDEBUG`, false $\mu > \mu_0$ targets, false Case II constant margins/slopes, and non-dyadic singleton-$\nu$ targets), passing under `python3 -IB -O` with zero `assert` statements.

## Replay

```bash
# 1. Exact rational audit of all 51 saved certificates (90 rows, Python 3 stdlib only):
python3 -IB -O research/higher-degree/code/ab-secant-h5-gemini-41f5/verify.py

# 2. Run all 39 negative & adversarial controls (including live C++ binary rejections):
python3 -IB -O research/higher-degree/code/ab-secant-h5-gemini-41f5/test_controls.py

# 3. Recompile C++17 certifier from scratch and replay a suite live:
python3 -IB -O research/higher-degree/code/ab-secant-h5-gemini-41f5/verify.py \
  --cert research/higher-degree/code/ab-secant-h5-gemini-41f5/result_case2_15_01.json \
  --replay-cpp --threads 6
```
