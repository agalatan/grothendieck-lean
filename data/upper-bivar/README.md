# Bivariate smoothed-cell, phase, and reflected-tiger upper certificate

This directory holds the exact rational and integer input data (`certificate.json`,
`cayley_tcell.json`, and `wide_tiger.json`) used by `tools/gen_upper_bivar.py` and
`tools/gen_upper_cell_data.py` to generate `Grothe/Upper/Bivariate/`,
`Grothe/Upper/Rounding/Data/CayleyTCellData.lean`, and
`Grothe/Upper/Rounding/Data/WideTigerData.lean` byte for byte (`AGENTS.md §13`).

## Mathematical summary

The certificate proves the unconditional upper bound

```text
K_G^C <= 10^30 / 712015485019288593189226509130 = 1.40446383686853365050... <= 1.4044638369
```

(`Grothe.Upper.bound`, `Grothe.Upper.constant_le`, and the upper half of
`Grothe.Statement.main_bounds`).

It combines rational polynomial preprocessors (`10^15` tap scale, `10^15` mixture-weight scale)
on the analytic rounding families in `Grothe/Upper/Rounding/`:

1. **15-bit 3-harmonic phase-corrected 82-mode wide dyadic reflected-tiger vortex (`wideTigMuList`):**
   two odd antisymmetric preprocessors `(-r(t), r(t))` (degree `64` in `X = t^2`) through cutoff
   index `250` on the `112 × 144 × 82` (`mCenter = 40`, `aMax = 41`, `2^78` scale via the algebraic
   cubic phase factor `(1 + i θ)(1 - θ^2 / 2)` multiplying the SOS-certified 64-mode base map)
   non-uniform dyadic cell map (`Grothe/Upper/Rounding/Data/WideTigerData.lean`,
   `Grothe/Upper/Bivariate/WideTigerShards/`, and `Grothe/Upper/Bivariate/WideTigerOverlap.lean`).
2. **22-bit 4-sine sixth-order-loss quartic unit-disk Cayley cell (`cayleyTCellRows`):**
   a single shared smoothed table generated through cutoff index `402` (`403` head terms, odd degrees
   through `805`) from RLE32 mixed-first-difference 4-sine amplitudes on a `160 × 160` dyadic mesh
   (`Grothe/Upper/Rounding/Data/CayleyTCellData.lean`, zero SOS witness via
   `|(1 - 2 θ^2 + (2/5) θ^4) + i (2 θ - (6/5) θ^3)|^2 = 1 - (4/25) θ^6 (1 - θ^2) ≤ 1` for
   `10 ∑_{r=1}^4 |s_r| ≤ 2^22`) at Pythagorean smoothing parameters
   `(535366290704/563195885746, 174850051470/563195885746)`,
   `(359639971488/404892925970, 186003689234/404892925970)`, decoded from base-64 varints in
   `Grothe/Upper/Bivariate/CayleyShards/RowsData.lean`, verified in four parallel `k`-slice shards,
   and paired with two odd preprocessors `(p(t), q(t))` satisfying `q(t) = t Q(t^2)` (`Q(0) = 0`,
   degree up to `64` in `X = t^2`, `p` up to degree `86` in `X = t^2`).

Exact endpoint budget (`/ 10^30`):
- `headBudget = 287984462258912 / 10^15`
- weighted tail sum `= 52721799406810773490870 / 10^30`
- `residual = 287984514980711406810773490870 / 10^30`
- `1 - residual = 712015485019288593189226509130 / 10^30`

The four active bivariate preprocessors are co-optimized via smooth-tail-gradient Perspective
Toeplitz-SLP (`run_wave14_joint_slp.py`) on the sixth-order quartic disk map (`bridge-codex-0ee5`)
and 82-mode phase-corrected `WideTiger` map against the exact 1280-bit / 1024-bit overlap tables
(`CayleySmoothedTable.lean` and `WideTigerOverlap.lean`) and
certified by the part-minimizing `TM2` contour search in
[`research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2/`](../../research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2/README.md)
(`222` `ContourChecks/Channel*/Part*.lean` shards, `226` files under `ContourChecks/`).

Every disk-positivity check, piecewise-`j` sub-arc Simpson circle-mean bound, and rational
tail comparison after full Parseval head-energy subtraction (`headParsevalLo`) reduces in
Lean's kernel (`decide +kernel`) via degree-2 Taylor models (`Grothe/Upper/Bivariate/SubArc.lean`,
`Grothe/Upper/Bivariate/SubArcSound.lean`, and `Grothe/Upper/Bivariate/ContourChecks/`).
Soundness of the sharded overlap evaluators is proved in the kernel; the table facts in
`Grothe/Upper/Bivariate/` checked by `native_decide` on compiled code are
`cayley_tcell_rows_part0_ok`–`cayley_tcell_rows_part3_ok` (`CayleyShards/Table0Part0.lean`–`Table0Part3.lean`),
`wide_tig_mu_part0_ok`–`wide_tig_mu_part3_ok` (`WideTigerShards/Part0.lean`–`Part3.lean`),
and `budgets_ok` (`Head.lean`).

## Provenance & Reproduction

The continuous-to-discrete optimiser and exact certificate emitter that produced
`CayleyTCellData.lean`, `WideTigerData.lean`, and `certificate.json` live in
[`research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2/`](../../research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2/README.md).

From the repository root:

```sh
python3 tools/gen_upper_cell_data.py --check
python3 tools/gen_upper_bivar.py --check
lake build Grothe.Upper.Result
```
