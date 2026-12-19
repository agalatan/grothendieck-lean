# A strict upper bound for the complex Grothendieck constant

[Read the paper (PDF)](main.pdf) · [LaTeX source](main.tex) · [Lean proof](anc/README.md) · [Reproduce the calculations](anc/scripts/README.md)

Haagerup suggested $1/\gamma^\dagger$ as a possible value of the complex Grothendieck constant.
We prove the strict inequality

$$
K_G^{\mathbb C} \le 1.40456 < 1/\gamma^\dagger \approx 1.404576,
\qquad \gamma^\dagger = \int_0^{\pi/2} \frac{\cos^2 t}{\sqrt{1+\sin^2 t}}\,dt.
$$

## Why six rounding schemes?

Section 1.3 introduces the quantity we want to maximize. A rounding scheme with coefficients
$h_0,h_1,\ldots$ gives an upper bound of $1/D$ when its slope $D$ is positive, where

$$
D=h_0-\sum_{k\ge 1}|h_k|.
$$

We want $D>\gamma^\dagger$. Two facts explain the choice of schemes.

- **Phase rounding has a ceiling.** The alternating sum $W=\sum_{k\ge 0}(-1)^k h_k$
  bounds $D$ from above and averages linearly under mixing. Section 3 shows that
  $W\le\gamma^\dagger$ for every phase channel with the polynomial preprocessing allowed here.
- **Reflection raises the ceiling.** We round two Gaussian coordinates and reflect one
  coordinate on one side of the bilinear form. This gives $W>0.7129$ for the reflected pair.
  Proposition 9.1 uses just two coefficients to show why this pair alone still falls short.

Two channels built from the reflected pair supply about 5.65% of the weight. The other four
cancel most of their contribution to the first nonlinear coefficient. Remark 5.2 shows the
cancellation explicitly. Sections 6 and 7 control the first 251 coefficients together and
the tails separately. Section 8 combines the bounds.

This article and its Lean package stand on their own. The [main project](../README.md) proves a
smaller upper bound with a different certificate. Changes to that bound do not change this article.

## Article and releases

- Build with `latexmk -pdf main.tex` (pdflatex). The bibliography is inside the file.
- [Zenodo version 1](https://doi.org/10.5281/zenodo.25148968) archives the article and Lean package released on
  13 December 2026. See [all versions](https://doi.org/10.5281/zenodo.25148967) for the release history.

## Lean verification

`anc/` is a self-contained Lean 4 package (the arXiv ancillary files). It depends on Mathlib only, has its own
`lakefile.toml`, `lean-toolchain` and `lake-manifest.json`, and builds from a plain copy of the folder. Its main
theorem has no hypotheses.

```lean
theorem Haagerup.constant_lt_inv_gammaDagger :
    Haagerup.Statement.complexGrothendieckConstant < 1 / Haagerup.Statement.gammaDagger
```

[`anc/README.md`](anc/README.md) lists the main results and the separate slope bound. It also explains
how to build the package and read the axiom report. The kernel checks every numerical certificate. The main theorem
depends only on Lean's standard axioms `propext`, `Classical.choice` and `Quot.sound`.

For the largest numerical table, the proof uses a rotation identity to bound whole groups of energies at once.
It computes 10,508 entries individually and bounds the remaining 10,660 by subtraction.
The resulting certificate gives `1.4045583894…`, which rounds up to `1.40456`.

For the comparison with Haagerup's value, [`GammaDagger.lean`](anc/Haagerup/GammaDagger.lean)
uses a single recurrence both to construct a polynomial and to integrate it.
Monotonicity then reduces the estimate to two endpoint values.

Appendix B connects each part of the argument to its Lean proof. These are useful entry points.

| Question | Lean result |
|---|---|
| Why can no finite mixture of the phase channels beat $\gamma^\dagger$ in slope? | [`phase_mix_ceiling`](anc/Haagerup/PhaseCeiling.lean) |
| Why does reflection alone fall short even with different preprocessors? | [`reflected_slope_lt`](anc/Haagerup/ReflectedSlope.lean) bounds the slope by two coefficients. |
| Where does cancellation occur? | [`certificate_cancellation`](anc/Haagerup/CertCheck.lean) bounds the two contributions to $H_1$. |
| How close is the certified slope to its ceiling? | [`certificate_ceiling`](anc/Haagerup/CertCheck.lean) puts the gap below $8\times 10^{-6}$. |
| Can we drop either group by changing the weights? | [`both_groups_needed`](anc/Haagerup/Mixture.lean) shows why positive weight on each group is necessary. |
| Can the maps have modulus one? | [`Waves.unimodular_mixture`](anc/Haagerup/Unimodular.lean) proves approximation on two coordinates, and [`unimodular_certificate`](anc/Haagerup/CertCheck.lean) recovers the rounded bound. |

The [reproduction scripts](anc/scripts/README.md) independently check the calculations.
They also report more digits for the numerical illustrations. The paper uses the intervals certified in Lean.

The [Apache License 2.0](anc/LICENSE) covers the Lean code and scripts. The Zenodo record licenses the text
of the article under CC BY 4.0.

## The CI job

The [article workflow](../.github/workflows/haagerup-article.yml) tests the package in isolation. It runs
when a file under `anc/` or the workflow changes, and can also be started by hand.

- It rejects `sorry`, declared axioms, `implemented_by`, `extern`, `unsafe` and unchecked code.
- It builds the package with the pinned Lean and Mathlib versions and treats warnings as errors.
- It checks the axiom reports of the main theorems, the supplementary results and the finite certificates.
  [`anc/check_axioms.py`](anc/check_axioms.py) accepts only the three standard axioms
  and requires [`native.txt`](anc/native.txt) to be empty. The header comment in
  [`anc/lakefile.toml`](anc/lakefile.toml) describes an older version of the proof.
- It checks that the Python scripts under `anc/scripts/` compile.
