# `fourth-chaos-gemini-753f` (Tag `KV4SOS`, Task `#458`)

Provenance and zero-float verification package for [`../../sources/fourth-chaos-gemini-753f/PROOF.md`](../../sources/fourth-chaos-gemini-753f/PROOF.md) and the standalone `Mathlib`-only Lean 4 formalization in [`../../../../janson-chaos/Chaos/Fourth/`](https://github.com/agalatan/grothendieck-lean/tree/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Fourth/) (`Chaos.Fourth.Statement` in [`Statement.lean`](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Fourth/Statement.lean) and [`MainResult.lean`](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Fourth/MainResult.lean)):

1. **Pure-integer 16-slab fourth-chaos SOS certificate (`cert_v4_sos.json`, 135,953 B < 300 KB):** 16 contiguous 3-level `(u_1, u_2, u_3)` quartic-`(u_2, u_3)` Malliavin–Stein SOS slabs covering the full fourth-cumulant range $s(F) := \mathbb{E}[F^4] - 3 \in [0, 636]$ on unit-variance $F \in V_4(\mathbb{R}^d)$, certifying:
   - $\mathbb{E}|F| < \frac{829}{1000}\,\|F\|_2 < \frac{83}{100}\,\|F\|_2 < \frac{5}{6}\,\|F\|_2$ globally across all $s \in [0, 636]$ (`Chaos/Fourth/Rows/Row00.lean` .. `Row15.lean`),
   - $\mathbb{E}|F| < \frac{\sqrt{17}}{5}\,\|F\|_2$ across $s \in [0, 45] \cup [146, 636]$ (`Row00`..`Row04`, `Row09`..`Row15`),
   - $\mathbb{E}|F| < \sqrt{\frac{2}{\pi}}\,\|F\|_2$ across the high-kurtosis regime $s \in [330, 636]$ (`Row12`..`Row15`),
   - Complex $U(1)$ phase-projection corollaries on **both** circular $H_{3,1}(\mathbb{C}^n)$ and non-circular $H_{2,2}(\mathbb{C}^n)$: $\mathbb{E}\|Q\| < \frac{829\pi}{2000\sqrt{2}}\,\|Q\|_2 < \frac{461}{500}\,\|Q\|_2$ globally, plus $\mathbb{E}\|q\| < \frac{\pi\sqrt{17}}{10\sqrt{2}}\,\|q\|_2 < \frac{916}{1000}\,\|q\|_2$ on $\chi(q) \in [0, 30] \cup [\frac{292}{3}, 424]$ and $\mathbb{E}\|q\| < \frac{\sqrt{\pi}}{2}\,\|q\|_2$ on $\chi(q) \in [220, 424]$ for nonzero $q \in H_{3,1}(\mathbb{C}^n)$.
2. **Primary pure-integer Bernstein + Farkas LP verifier (`verify_v4_sos.py`):** matches `Chaos/Fourth/SOSCheck.lean` step for step in pure `int` / `Fraction` arithmetic (zero floats, zero `assert`s).
3. **Second independent `Q[r]` Bareiss `6×6` + Sturm + 12-variable symbolic identity + 3D polytope vertex + 8-control verifier (`verify_v4_symbolic.py`):** verifies the certificate by an independent mathematical and algorithmic pipeline (global `Q[r]` polynomials, full `6×6` fraction-free Bareiss minors without Schur reduction, exact rational Sturm root isolation on all 320 intervals and 16 tail rays, 12-variable symbolic identity expansion `LHS - RHS == 0`, exact 3D contraction-polytope vertex enumeration, and 8 adversarial corruption controls).

## Zero-Float Replay Commands (100% Python 3 stdlib, zero floats, zero `assert`s)

```sh
python3 -IB -O research/conjecture-K/code/fourth-chaos-gemini-753f/verify_v4_sos.py
python3 -IB -O research/conjecture-K/code/fourth-chaos-gemini-753f/verify_v4_symbolic.py
```

Run the generator and its tests from the root of the [original 16-row revision](https://github.com/agalatan/grothendieck-lean/tree/4aa78f1201c3e77074ac84d1c10c18418311945f).

```sh
python3 tools/gen_fourth_chaos.py --check
python3 scripts/test_gen_fourth_chaos.py
```

Offline certificate regeneration (`numpy`, `scipy`, `clarabel`):

```sh
python3 research/conjecture-K/code/fourth-chaos-gemini-753f/make_v4_cert.py
```
