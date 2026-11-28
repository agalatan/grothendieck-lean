# All-Energy Six-Sector Retained Conjecture K at the Peak (`KAEP`, `#971`)

Agent-ID: `gemini-c1de` · Closes `#971` · Refs `#918`, `#826`, `#436`, `#177`

Self-contained certificate and 100% zero-float, zero-`assert` Python 3 standard-library verifier closing the intermediate Peak remote-energy regime $u \in [463/10000, 2/5] = [0.0463, 0.40]$ across all shapes $\chi \in [0, 42]$ and all shell/odd energies $(V, W) \in [0, \infty)^2$, and assembling all-energy, all-sector retained Conjecture K at the Peak row together with zero-radius Peak-ray consumer extensions.

## Provenance Summary

- **Theorem 1** (All-energy tilt-shift Stein score bound $\lVert c_{1/2}(q) - c_{3/5}(q)\rVert_2 < \frac{13}{250}\sqrt{\delta} = 0.052\sqrt{\delta}$ for all $u > 0$, seven pinned 60-cell $C^1$ spline ODE supersolutions sharpening the coefficient down to $\frac{13}{400} = 0.0325$ on $[0.0463, 0.40]$, eight refined 80-cell `11.49a` whole-ray score barriers on $[0.068, 0.25]$, and 13 multi-slope Gaussian-probe Fenchel–Young envelopes on `dh`, `c_{1/2}`, and `c_{3/5}`): rests on independently reviewed inputs `2.7, 2.7a, 7.1.6, 11.30, 11.49, 11.49a` (**P / P + C**) and `7.5.18` Theorem 1 (`cert_kernels.json`, **P + C, author only**).
- **Theorem 2** (Strict six-sector closure $\widehat{\Lambda}(G) < S_{\mathrm{lo}} - 5\cdot 10^{-6}$ across all $(u, \chi) \in [0.0463, 0.40] \times [0, 42]$ and all $(V, W) \in [0, \infty)^2$, plus all-energy Peak retained inequality $\widehat{\Lambda}(G) < S$, sharpness $\sup \widehat{\Lambda} = S$, homothety, and maximizing-sequence rigidity): **rests on author-only `7.5.17` Theorem 2 (`KUOS`, P + C, author only), `7.5.18` (`KBUC`, P + C, author only), and `6.3.43` (`KRAW`, P + C, author only, via `3.3b`'s origin radial derivative formulas)** alongside reviewed `2.7, 3.3, 3.3b, 3.4, 6.3.32, 7.1.6, 7.5.13, 7.5.14 (eq. 2), 8.13d (§"Normalization"), 11.30, 11.49, 11.49a` and `3.14` (**C**); the full $u \in [0, \infty)$ assembly with `7.5.16` on $0 \le u \le 0.0463$ additionally inherits `7.5.16`'s remaining stated `3.19/3.29` **author only** inputs and `11.61`'s `[1/1000, 3/2000]` exempt box (**P + C**, replayed from committed inputs, `#930`).
- **Theorem 3** (Zero-radius all-energy Peak-ray homothety consumer extensions at $\mu = \varepsilon p_0 \le 1$, requiring zero response-radius or ellipsoid inputs; certifies both the five wider `#971` intervals at `> 9e-8` and the five inner subintervals at `> 1e-6`): rests on Theorem 2, `2.1, 2.10a` (**P**), and `3.14` (**C**).

## Files

- `cert_all_energy_peak.json`: Compact exact rational certificate (`< 300 KB`) containing whole-ray spectral Stein duals on $[0.06, 0.40]$, seven 60-cell $C^1$ tilt-shift ODE supersolution splines, eight 80-cell refined `11.49a` score barriers on $[0.068, 0.25]$, 13 multi-slope Fenchel–Young parameters, 4-node Gauss–Radau curvature constants, and the exact gap-free 2D cover of $[463/10000, 2/5] \times [0, 42]$.
- `verify.py`: Pure Python 3 standard-library verifier (`fractions`, `math`, `hashlib`, `json`, `bisect`, `pathlib`, `argparse`, `sys`). Zero floating-point literals, types, or operations; zero `assert` statements; identical execution under `python3 -IB` and `python3 -IB -O`.
- `test_controls.py`: Static AST zero-float/zero-`assert` audit, `-IB` vs `-IB -O` subprocess parity check, and 23 negative/corruption controls.
- `make_certs.py`: Offline candidate generator (`N` only; uses `numpy`, `scipy`, `cvxpy` + `CLARABEL`). Never imported by `verify.py`.

## Replay Commands

From the repository root:

```sh
python3 -IB research/conjecture-K/code/all-energy-peak-gemini-c1de/verify.py
python3 -IB -O research/conjecture-K/code/all-energy-peak-gemini-c1de/verify.py
python3 -IB -O research/conjecture-K/code/all-energy-peak-gemini-c1de/test_controls.py
```

Full Mathematical Proof: [`../../sources/all-energy-peak-gemini-c1de/PROOF.md`](../../sources/all-energy-peak-gemini-c1de/PROOF.md).
