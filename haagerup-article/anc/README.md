# The Lean proof

This folder is a Lean 4 package that proves the theorem of the article: the complex Grothendieck constant is strictly
below Haagerup's value `1/γ†`. The package is self-contained. It depends on Mathlib and on nothing else; the
theorems have no hypotheses; the certificate data are Lean literals inside the package, and no external program or
data file takes part in the proof.

## What is proved

The definitions are in [`Haagerup/Statement.lean`](Haagerup/Statement.lean), which imports only Mathlib and can be
read alone:

- `scalarOpt A` (`C(A)`): the supremum of `|∑ᵢⱼ aᵢⱼ conj(εᵢ) δⱼ|` over unimodular complex scalars `εᵢ`, `δⱼ`, for a
  finite complex matrix `A`;
- `vectorOpt A` (`V(A)`): the supremum of `|∑ᵢⱼ aᵢⱼ ⟪xᵢ, yⱼ⟫|` over unit vectors `xᵢ`, `yⱼ` of `ℂ^ι`, for every finite
  type `ι`;
- `IsBound K`: `V(A) ≤ K · C(A)` for every finite complex matrix `A`;
- `complexGrothendieckConstant` (`K_G^ℂ`): the infimum of all `K` with `IsBound K`;
- `gammaDagger` (`γ†`): Haagerup's integral `∫₀^{π/2} cos² t / √(1 + sin² t) dt`; Haagerup's value is `1/γ†`.

These are the quantities `C(A)`, `V(A)`, `K_G^ℂ` and `γ†` of equations (1.1), (1.2) and (1.4) of the article. The
article defines the two optima with `|εᵢ| ≤ 1` and `‖xᵢ‖ ≤ 1` in an arbitrary Hilbert space and notes that the
restrictions to modulus one and to `ℂ^ι` do not change them. All suprema and the infimum are taken over nonempty
bounded sets of real numbers (`scalarValues_bddAbove`, `vectorValues_bddAbove`, `vectorValues_nonempty` in
`Haagerup/Transfer.lean`; `bounds_bddBelow` in `Haagerup/Statement.lean`; `isBound` below), so Lean's `sSup` and
`sInf` have their usual meaning.

The six public theorems (namespace `Haagerup`; the first is in `Haagerup/CertCheck.lean`, the others in
[`Haagerup.lean`](Haagerup.lean)):

```lean
theorem isBound_cert : Statement.IsBound (1 / ((cCertQ : ℝ) - (deltaCertQ : ℝ)))

theorem certificate_value :
    1 / ((cCertQ : ℝ) - (deltaCertQ : ℝ)) = 10 ^ 24 / 711968053274152967940951

theorem isBound : Statement.IsBound (140456 / 100000 : ℝ)

theorem constant_le : Statement.complexGrothendieckConstant ≤ 140456 / 100000

theorem inv_gammaDagger_gt : (140456 / 100000 : ℝ) < 1 / Statement.gammaDagger

theorem constant_lt_inv_gammaDagger :
    Statement.complexGrothendieckConstant < 1 / Statement.gammaDagger
```

In words: the six-channel certificate proves the bound `1/(c − δ)`, where `c = cCertQ` and `δ = deltaCertQ` are the
rational numbers of `Haagerup/Parameters.lean`; this number is `10²⁴/711968053274152967940951 = 1.4045574031…`;
rounded up, `K_G^ℂ ≤ 1.40456`; and `1.40456 < 1/γ† = 1.4045759346…`. The last four theorems are Theorem 1.1 of the
article, and `isBound_cert` is the last assertion of its Theorem 5.1.

## Build

The Lean version is pinned in `lean-toolchain` and Mathlib in `lake-manifest.json` (both `v4.36.0`). With
[elan](https://github.com/leanprover/elan) installed:

```sh
lake exe cache get                                     # download Mathlib's compiled files
lake build                                             # every module of the package
lake env lean Axioms.lean | python3 check_axioms.py    # the axiom report and its check
```

These commands work in a plain copy of this folder; nothing else is needed. `lake exe cache get` downloads
Mathlib's sources and compiled files into `.lake/` (about 8 GB on disk).

The module `Haagerup/Data/OverlapData.lean` evaluates the overlap and energy tables. This step may take
several minutes even when other modules have finished. CI runs `lake build --wfail` so that warnings fail
the build.

## What Lean checks

`Axioms.lean` reports the dependencies of the six public theorems and of both sum-of-squares bounds.
The cell bounds, `certificate_value` and `inv_gammaDagger_gt` use only Lean's three standard axioms
(`propext`, `Classical.choice` and `Quot.sound`).

### Bounds on the cell maps

For each cell, Lean computes the autocorrelations of the map and its witness by multiplying integers
in base 2⁶⁴. The kernel checks all 64 rows of each map with `decide +kernel`.
[`CellPacking.total_eq`](Haagerup/CellPacking.lean) identifies the result with the original integer
sum in the article. The resulting theorems are [`tig_sos_ok`](Haagerup/Data/TigerData.lean) for
`f_tig` and [`tcell_sos_ok`](Haagerup/Data/TCellData.lean) for `T_cell`.
[`norm_cellFn_le`](Haagerup/CellMap.lean) then shows that each map takes values in the unit disk.

### Overlap and energy tables

The four public theorems that use the six-channel certificate also depend on the entries in
[`native.txt`](native.txt). Both facts are in [`OverlapData.lean`](Haagerup/Data/OverlapData.lean).

| Fact | What the compiled evaluator checks |
|---|---|
| `tig_mu_ok` | Exact agreement with the 251 intervals for the radial overlaps of the reflected pair |
| `tcell_rows_ok` | Exact agreement with the 21,168 intervals for the Hermite energies of the smoothed map |

For these checks, `native_decide` asks Lean's compiled evaluator to run a Boolean program on the certificate
data. The kernel accepts the result as an axiom. This adds Lean's compiler and evaluator to the trusted
software. The kernel checks the proofs that the intervals contain the true overlaps and energies whenever
those programs return `true`. It also checks the head sum of the mixture, disk positivity, circle means
and all rational comparisons.

[`check_axioms.py`](check_axioms.py) checks the report against these restrictions and requires every entry
of `native.txt` to occur in the dependencies of `constant_lt_inv_gammaDagger`.

## Layout

`Haagerup/` holds the mathematics, the certificate and the theorems; `HaagerupKernel/` holds the executable checkers,
which do not import Mathlib.

| step of the article | files |
|---|---|
| the statement: `C(A)`, `V(A)`, bounds, the constant, `γ†` | `Haagerup/Statement.lean` |
| the transfer lemma: from a dominated radial kernel with centre `c` and `ℓ¹` error `δ` to the bound `1/(c − δ)`; the Hardy tail lemma; composition of channels | `Haagerup/Transfer.lean` |
| complex Gaussian measure, complex Hermite polynomials, Mehler's formula; Gaussian realisation of a two-coordinate channel; rotated Ornstein–Uhlenbeck smoothing; Haagerup's phase channel | `Haagerup/GaussianCore.lean`, `Haagerup/ChaosRealise.lean` |
| the `64 × 64 × 36` Fourier cell maps and their sum-of-squares certificates | `Haagerup/CellMap.lean`, `Haagerup/CellPacking.lean`, `Haagerup/PackedDot.lean`, `HaagerupKernel/CellKernel.lean` |
| Hermite energies of the cell maps (reflected pair and smoothed channels) and their interval enclosures | `Haagerup/CellHermite.lean`, `Haagerup/CellOverlapCore.lean`, `Haagerup/CellOverlap.lean`, `Haagerup/Smoothed*.lean`, `HaagerupKernel/SmoothedStages.lean` |
| the head: the first 251 coefficients of the mixture | `Haagerup/FastHeadSound.lean`, `Haagerup/HeadCheck.lean`, `HaagerupKernel/FastHead.lean` |
| the tails: holomorphic continuation, the Gaussian Schur bound, disk positivity and circle means | `Haagerup/SchurGaussian.lean`, `Haagerup/SchurHardy.lean`, `Haagerup/TaylorHardySound.lean`, `Haagerup/ContourChecks/`, `HaagerupKernel/TaylorHardy.lean` |
| the certificate: parameters, data, and the assembly of the six channels (`isBound_cert`) | `Haagerup/Parameters.lean`, `Haagerup/Data/`, `Haagerup/CertCheck.lean` |
| the rational enclosure `0.711958633 < γ† < 0.711958683` | `Haagerup/GammaDagger.lean` |
| the theorems | `Haagerup.lean` |
| the interval type shared by the checkers | `HaagerupKernel/Basic.lean` |
| the arithmetic operations of `ℝ` kept irreducible for the elaborator (no mathematical content) | `Haagerup/RealOpaque.lean` |

Appendix B of the article gives the same correspondence by lemma and proposition.
`Haagerup/Data/` contains the cell maps with their witnesses, the two tables of intervals and
the checks on these data. The original cell tables in `data/` are inputs to the optional
[`pack_cells.py`](scripts/pack_cells.py) generator. Lean reads the committed literals directly.

Other files: `lakefile.toml`, `lean-toolchain`, `lake-manifest.json` (the package and its pinned versions);
`Axioms.lean`, `native.txt`, `check_axioms.py` (the axiom report); `LICENSE`.

## `scripts/`

The Python scripts in `scripts/` reproduce some numbers quoted in the article from the data of this
package. They are not part of the proof: Lean does not run them, and no theorem depends on their output.

## License

The Lean code of this package and the scripts in `scripts/` are released under the Apache License, Version 2.0; see
[`LICENSE`](LICENSE). Copyright 2026 Alin Galatan. The text of the article is not part of this package and is
licensed separately, through arXiv.
