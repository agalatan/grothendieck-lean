# A strict upper bound for the complex Grothendieck constant

[Read the paper (PDF)](main.pdf) · [LaTeX source](main.tex) · [Lean proof](anc/README.md) · [Reproduce the calculations](anc/scripts/README.md)

Haagerup suggested $1/\gamma^\dagger$ as a possible value of the complex Grothendieck constant.
We prove the strict inequality

$$
K_G^{\mathbb C} \le 1.40456 < 1/\gamma^\dagger = 1.4045759346\ldots,
\qquad \gamma^\dagger = \int_0^{\pi/2} \frac{\cos^2 t}{\sqrt{1+\sin^2 t}}\,dt.
$$

**The idea.** The proof needs a rounding scheme with a large linear coefficient and small
higher-order terms. Mixing schemes can cancel those terms. The alternating sum of the coefficients
places a ceiling on what cancellation can achieve. For phase rounding with the polynomial
preprocessors in the paper, that ceiling is at most $\gamma^\dagger$.

We get past this obstruction by rounding two Gaussian coordinates and reflecting one coordinate on
one side of the bilinear form. Two schemes built from this reflected pair raise the ceiling.
Four more cancel most of the higher-order terms. Section 1.3 explains how the six fit together.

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

[`anc/README.md`](anc/README.md) states the six public theorems and explains the layout, the build and the axiom
report. The kernel checks every numerical certificate. The main theorem
depends only on Lean's standard axioms `propext`, `Classical.choice` and `Quot.sound`.

For the largest numerical table, the proof uses a rotation identity to bound whole groups of energies at once.
It computes 10,508 entries individually and bounds the remaining 10,660 by subtraction.
The resulting certificate gives `1.4045583894…`, which rounds up to `1.40456`.

For the comparison with Haagerup's value, [`GammaDagger.lean`](anc/Haagerup/GammaDagger.lean)
uses a single recurrence both to construct a polynomial and to integrate it.
Monotonicity then reduces the estimate to two endpoint values.

The [reproduction scripts](anc/scripts/README.md) let readers cross-check the certificate independently.
The [Apache License 2.0](anc/LICENSE) covers the Lean code and scripts. The Zenodo record licenses the text
of the article under CC BY 4.0.

## The CI job

The [article workflow](../.github/workflows/haagerup-article.yml) tests the package in isolation. It runs
when a file under `anc/` or the workflow changes, and can also be started by hand.

- It rejects `sorry`, declared axioms, `implemented_by`, `extern`, `unsafe` and unchecked code.
- It builds the package with the pinned Lean and Mathlib versions and treats warnings as errors.
- It checks the axiom reports of all six public theorems and key intermediate results.
  [`anc/check_axioms.py`](anc/check_axioms.py) accepts only the three standard axioms.
- It checks that the Python scripts under `anc/scripts/` compile.
