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
    1 / ((cCertQ : ℝ) - (deltaCertQ : ℝ)) = 10 ^ 24 / 711967553274152967940951

theorem isBound : Statement.IsBound (140456 / 100000 : ℝ)

theorem constant_le : Statement.complexGrothendieckConstant ≤ 140456 / 100000

theorem inv_gammaDagger_gt : (140456 / 100000 : ℝ) < 1 / Statement.gammaDagger

theorem constant_lt_inv_gammaDagger :
    Statement.complexGrothendieckConstant < 1 / Statement.gammaDagger
```

In words: the six-channel certificate proves the bound `1/(c − δ)`, where `c = cCertQ` and `δ = deltaCertQ` are the
rational numbers of `Haagerup/Parameters.lean`; this number is `10²⁴/711967553274152967940951 = 1.4045583894…`;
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

The most expensive part of a first build is checking the numerical certificates. Lake can build the
different Fourier modes and degrees in parallel. On a machine with limited memory, set
`LEAN_NUM_THREADS=2` before building. The article's CI job treats warnings as errors.

## What Lean checks

[`Axioms.lean`](Axioms.lean) lists the six public theorems and their key intermediate checks.
[`check_axioms.py`](check_axioms.py) rejects missing reports, any axiom outside
`propext`, `Classical.choice` and `Quot.sound`, and any entry in [`native.txt`](native.txt).
Lean computes candidate integers during elaboration. The kernel checks their defining relations with
`decide +kernel`. A mistake in a candidate can cause the build to fail, but cannot certify a false inequality.

### Bounds on the cell maps

For each cell, Lean computes the autocorrelations of the map and its witness by multiplying integers
in base 2⁶⁴. The kernel checks all 64 rows of each map with `decide +kernel`.
[`CellPacking.total_eq`](Haagerup/CellPacking.lean) identifies the result with the original integer
sum in the article. The resulting theorems are [`tig_sos_ok`](Haagerup/Data/TigerData.lean) for
`f_tig` and [`tcell_sos_ok`](Haagerup/Data/TCellData.lean) for `T_cell`.
[`norm_cellFn_le`](Haagerup/CellMap.lean) then shows that each map takes values in the unit disk.

### Overlaps of the reflected pair

Both cell maps use the same integrals of Laguerre polynomials. [`Lag.hw`](Haagerup/LagWords.lean)
certifies the two resolutions of this table in one pass. Each angular mode then contributes a row
of 251 intervals. [`TigerBatch.sufficient`](Haagerup/TigerBatch.lean) proves that adding the signed
rows yields exactly the intervals of the original overlap algorithm.

### Energies of the smoothed map

At total degree `2k+1`, rotation preserves the binomially weighted sum of squared amplitudes.
Smoothing multiplies the coefficients by known powers. Consequently we can compute the total energy
before the change of basis. The proof is [`smoothed_energy_total`](Haagerup/ChiIsometry.lean).

We compute the individual energies only for `d₂ ≤ 14 + ⌊k/3⌋` within the head. Subtract their lower
bounds from an upper bound on the total. Since every energy is nonnegative, the difference bounds
every omitted term, even when some terms of that degree lie outside the head.
[`residual_mem`](Haagerup/ChiResidual.lean) justifies the subtraction and
[`table_sound`](Haagerup/ChiTable.lean) puts the intervals in the order used by the head calculation.

Of the 21,168 entries, 10,508 receive individual enclosures. The other 10,660 share the interval
`[0, 2⁻³⁸]`. The wider intervals increase the head allowance to `6657850/10¹²`. This changes the
unrounded certificate but preserves the bound `1.40456`.

[`VerifiedOverlaps.lean`](Haagerup/VerifiedOverlaps.lean) combines the two table proofs.
[`CertCheck.lean`](Haagerup/CertCheck.lean) then combines the head, disk positivity, circle means
and tail bounds to prove `isBound_cert`.

## Layout

`Haagerup/` holds the mathematics, the certificate and the theorems; `HaagerupKernel/` holds the executable checkers,
which do not import Mathlib.

| step of the article | files |
|---|---|
| the statement: `C(A)`, `V(A)`, bounds, the constant, `γ†` | `Haagerup/Statement.lean` |
| the transfer lemma: from a dominated radial kernel with centre `c` and `ℓ¹` error `δ` to the bound `1/(c − δ)`; the Hardy tail lemma; composition of channels | `Haagerup/Transfer.lean` |
| complex Gaussian measure, complex Hermite polynomials, Mehler's formula; Gaussian realisation of a two-coordinate channel; rotated Ornstein–Uhlenbeck smoothing; Haagerup's phase channel | `Haagerup/GaussianCore.lean`, `Haagerup/ChaosRealise.lean` |
| the `64 × 64 × 36` Fourier cell maps and their sum-of-squares certificates | `Haagerup/CellMap.lean`, `Haagerup/CellPacking.lean`, `Haagerup/PackedDot.lean`, `HaagerupKernel/CellKernel.lean` |
| Hermite energies of the cell maps (reflected pair and smoothed channels) and their interval enclosures | `Haagerup/CellHermite.lean`, `Haagerup/CellOverlapCore.lean`, `Haagerup/Tiger*.lean`, `Haagerup/SmoothedEnergy.lean`, `Haagerup/Chi*.lean`, `Haagerup/VerifiedOverlaps.lean` |
| the head: the first 251 coefficients of the mixture | `Haagerup/FastHeadSound.lean`, `Haagerup/HeadCheck.lean`, `HaagerupKernel/FastHead.lean` |
| the tails: holomorphic continuation, the Gaussian Schur bound, disk positivity and circle means | `Haagerup/SchurGaussian.lean`, `Haagerup/SchurHardy.lean`, `Haagerup/TaylorHardySound.lean`, `Haagerup/ContourChecks/`, `HaagerupKernel/TaylorHardy.lean` |
| the certificate: parameters, data, and the assembly of the six channels (`isBound_cert`) | `Haagerup/Parameters.lean`, `Haagerup/Data/`, `Haagerup/CertCheck.lean` |
| the rational enclosure `0.711958633 < γ† < 0.711958683` | `Haagerup/GammaDagger.lean` |
| the theorems | `Haagerup.lean` |
| the interval type shared by the checkers | `HaagerupKernel/Basic.lean` |
| the arithmetic operations of `ℝ` kept irreducible for the elaborator (no mathematical content) | `Haagerup/RealOpaque.lean` |

Appendix B connects the statements in the article to their Lean proofs.
`Haagerup/Data/` contains the cell maps with their witnesses, the two tables of intervals and
the checks on these data. The original cell tables in `data/` are inputs to the optional
[`pack_cells.py`](scripts/pack_cells.py) generator. Lean reads the committed literals directly.

Other files: `lakefile.toml`, `lean-toolchain`, `lake-manifest.json` (the package and its pinned versions);
`Axioms.lean`, `native.txt`, `check_axioms.py` (the axiom report); `LICENSE`.

## `scripts/`

See [the reproduction guide](scripts/README.md) for independent numerical checks.
To verify that the generated modules match their sources, run these commands from this directory.

```sh
for generator in pack_cells lag_words tiger_modes gamma_modes gamma_checks chi_steps chi_aggregate
do
  python3 "scripts/$generator.py" --check || exit 1
done
```

The Python scripts are optional. The Lean build reads the committed files directly and checks every certificate.

## License

The Lean code of this package and the scripts in `scripts/` are released under the Apache License, Version 2.0; see
[`LICENSE`](LICENSE). Copyright 2026 Alin Galatan. The text of the article is not part of this package and is
licensed separately, through arXiv.
