# The Haagerup article

This folder holds an article and its Lean proof. The article proves that the complex Grothendieck constant is
strictly below Haagerup's value:

```
K_G^ℂ ≤ 1.40456 < 1/γ† = 1.4045759346…,      γ† = ∫₀^{π/2} cos² t / √(1 + sin² t) dt.
```

**The article and its Lean package are frozen, and independent of the rest of the repository.** Nothing outside this
folder is needed to build either of them, and they do not change when the repository's own results change. The
repository's main theorem ([top-level README](../README.md)) proves a smaller upper bound by a different
certificate, and a lower bound; this folder is the place to read why the constant is below $1/\gamma^\dagger$.

## The article: `main.tex`, `main.pdf`

- Build with `latexmk -pdf main.tex` (pdflatex). The bibliography is inside the file.
- [Zenodo version 1](https://doi.org/10.5281/zenodo.25148968) archives the article and Lean package released on
  13 December 2026. See [all versions](https://doi.org/10.5281/zenodo.25148967) for the release history.

## The Lean package: `anc/`

`anc/` is a self-contained Lean 4 package (the arXiv ancillary files). It depends on Mathlib only, has its own
`lakefile.toml`, `lean-toolchain` and `lake-manifest.json`, and builds from a plain copy of the folder. Its main
theorem, without hypotheses:

```lean
theorem Haagerup.constant_lt_inv_gammaDagger :
    Haagerup.Statement.complexGrothendieckConstant < 1 / Haagerup.Statement.gammaDagger
```

[`anc/README.md`](anc/README.md) states the six public theorems and explains the layout, the build and the axiom
report. The kernel checks every numerical certificate. The main theorem
depends only on Lean's standard axioms `propext`, `Classical.choice` and `Quot.sound`.

The new proof uses a rotation identity to bound whole groups of energies at once.
It computes 10,508 entries individually and bounds the remaining 10,660 by subtraction.
The resulting certificate gives `1.4045583894…`, still below the stated `1.40456`.
The archived version has a slightly sharper unrounded value and relies on compiled evaluation.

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
