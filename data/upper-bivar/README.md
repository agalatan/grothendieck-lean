# Bivariate smoothed-cell, phase, and reflected-tiger upper certificate

This directory holds the exact rational input data (`certificate.json`) used by
`tools/gen_upper_bivar.py` to generate the `Grothe/Upper/Bivariate/` Lean modules byte
for byte (`AGENTS.md §13`).

## Mathematical summary

The certificate proves the unconditional upper bound

```text
K_G^C <= 10^30 / 712001378723155619425487648057 = 1.40449166235227983215... <= 1.4044916624
```

(`Grothe.Upper.bound`, `Grothe.Upper.constant_le`, and the upper half of
`Grothe.Statement.main_bounds`).

It combines rational polynomial preprocessors (`10^15` tap scale, `10^15` mixture-weight scale) on
three analytic rounding families in `Grothe/Upper/Rounding/`:

1. **Wide dyadic 32-bit reflected-tiger vortex (`wideTigMuList`):** three odd antisymmetric
   preprocessors `(-r(t), r(t))` through cutoff index `250` on the `112 × 144 × 64`
   (`mCenter = 31`, `aMax = 33`, `SH = 32`) non-uniform dyadic cell map
   (`Grothe/Upper/Rounding/Data/WideTigerData.lean` and
   `Grothe/Upper/Bivariate/WideTigerOverlap.lean`).
2. **Multi-term phase (`phaseMuList 881`):** odd polynomial preprocessor `(p(t), 0)` evaluated
   through index `880` (`n <= 1763`).
3. **Closed-form rational-Chebyshev algebraic unit-disk Cayley cell (`cayleyTCellRows` and
   `cayleyTCellRows2`):** generated from `2,800` integer harmonic coefficients on a `160 × 160`
   dyadic mesh (`Grothe/Upper/Rounding/Data/CayleyTCellData.lean`, zero base-64, zero SOS witness
   via `|(1 + i Θ)² (1 - Θ²)| = 1 - Θ⁴ ≤ 1`) at Pythagorean smoothing parameters
   `(924825/968633, 288008/968633)`, `(145435/165037, 78012/165037)` and
   `(23187/24245, 7084/24245)`, `(87841/98209, 43920/98209)`, paired with odd preprocessors
   `(p(t), q(t))` satisfying `q(t) = t Q(t^2)` (`Q(0) = 0`, degree up to `40` in `X = t^2`).

Exact endpoint budget (`/ 10^30`):
- `headBudget = 287998562460740 / 10^15`
- weighted tail sum `= 58816104380574512351943 / 10^30`
- `residual = 287998621276844380574512351943 / 10^30`
- `1 - residual = 712001378723155619425487648057 / 10^30`

The nine active bivariate preprocessors are co-optimized via monotonic Perspective Toeplitz-SLP
against the exact 128-bit smoothed overlap tables (`CayleySmoothedTable.lean`,
`CayleySmoothedTable2.lean`, `WideTigerOverlap.lean`, unchanged from PR #1000) and certified by
the part-minimizing `TM2` contour search in
[`research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2/`](../../research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2/README.md)
(`213` `ContourChecks/Channel*/Part*.lean` shards, down from `226`).

Every disk-positivity check, piecewise-`j` sub-arc Simpson circle-mean bound, and rational
tail comparison after full Parseval head-energy subtraction (`headParsevalLo`) reduces in
Lean's kernel (`decide +kernel`) via degree-2 Taylor models (`Grothe/Upper/Bivariate/SubArc.lean`,
`Grothe/Upper/Bivariate/SubArcSound.lean`, and `Grothe/Upper/Bivariate/ContourChecks/`).
The `native_decide` checks in `Grothe/Upper/Bivariate/` are `cayley_tcell_rows_ok`
(`CayleySmoothedTable.lean`), `cayley_tcell_rows2_ok` (`CayleySmoothedTable2.lean`),
`wide_tig_mu_ok` (`WideTigerOverlap.lean`), and `budgets_ok` (`Head.lean`).

## Provenance & Reproduction

The continuous-to-discrete optimiser and exact certificate emitter that produced
`CayleyTCellData.lean`, `WideTigerData.lean`, and `certificate.json` live in
[`research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2/`](../../research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2/README.md).

From the repository root:

```sh
python3 tools/gen_upper_bivar.py --check
lake build Grothe.Upper.Result
```
