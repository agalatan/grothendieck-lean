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
report. Lean's kernel checks both sum-of-squares bounds, one for each cell map. The overlap and energy tables
are checked by Lean's compiled evaluator. Their soundness proofs are checked by the kernel.

The [reproduction scripts](anc/scripts/README.md) let readers cross-check the certificate independently.
The [Apache License 2.0](anc/LICENSE) covers the Lean code and scripts. The Zenodo record licenses the text
of the article under CC BY 4.0.

## The CI job

The [article workflow](../.github/workflows/haagerup-article.yml) tests the package in isolation. It runs
when a file under `anc/` or the workflow changes, and can also be started by hand.

- It rejects `sorry`, declared axioms, `implemented_by`, `extern`, `unsafe` and unchecked code.
- It builds the package with the pinned Lean and Mathlib versions and treats warnings as errors.
- It checks that both cell bounds, `certificate_value` and `inv_gammaDagger_gt` use only Lean's standard
  axioms (`propext`, `Classical.choice`, `Quot.sound`).
- The other public theorems may also use the `native_decide` facts in [`anc/native.txt`](anc/native.txt).
  [`anc/check_axioms.py`](anc/check_axioms.py) requires the main theorem to use every listed fact.
- It checks that the Python scripts under `anc/scripts/` compile.

## Rules

- The article must identify every computation that relies on Lean's compiled evaluator.
- A change to the proof is a change under `anc/`: the CI job above checks it.
