# Bivariate smoothed-cell, phase, and reflected-tiger upper certificate

This directory holds the exact rational input data (`certificate.json`) used by
`tools/gen_upper_bivar.py` to generate the `Grothe/Upper/Bivariate/` Lean modules byte
for byte (`AGENTS.md §13`).

## Mathematical summary

The certificate proves the unconditional upper bound

```text
K_G^C <= 10^30 / 712007723234358754079090906603 = 1.40447914730111434045... <= 1.4044791474
```

(`Grothe.Upper.bound`, `Grothe.Upper.constant_le`, and the upper half of
`Grothe.Statement.main_bounds`).

It combines rational polynomial preprocessors (`10^15` tap scale, `10^15` mixture-weight scale) on
the analytic rounding families in `Grothe/Upper/Rounding/`:

1. **Wide dyadic 32-bit reflected-tiger vortex (`wideTigMuList`):** two odd antisymmetric
   preprocessors `(-r(t), r(t))` (degree up to `52` in `X = t^2`) through cutoff index `250` on the `112 × 144 × 64`
   (`mCenter = 31`, `aMax = 33`, `SH = 32`) non-uniform dyadic cell map
   (`Grothe/Upper/Rounding/Data/WideTigerData.lean` and
   `Grothe/Upper/Bivariate/WideTigerOverlap.lean`).
2. **Closed-form rational-Chebyshev algebraic unit-disk Cayley cell (`cayleyTCellRows`):**
   generated through cutoff index `340` (`341` head terms) from `7 × 72 × 72 = 36,288` integer harmonic coefficients on a `160 × 160` dyadic mesh
   (`Grothe/Upper/Rounding/Data/CayleyTCellData.lean`, zero base-64, zero SOS witness
   via `|(1 + i Θ)² (1 - Θ²)| = 1 - Θ⁴ ≤ 1`, with Gaussian-weighted Chebyshev LSB floor-bias
   compensation) at co-optimized Pythagorean smoothing parameters
   `(7857400/8230721, 2450721/8230721)` and `(2872884/3144325, 1278013/3144325)`, paired with two odd
   preprocessors `(p(t), q(t))` satisfying `q(t) = t Q(t^2)` (`Q(0) = 0`, degree up to `57` in `X = t^2`, `p` up to degree `78` in `X = t^2`),
   together with the base phase and reflected-tiger channels.

Exact endpoint budget (`/ 10^30`):
- `headBudget = 287992275294490 / 10^15`
- weighted tail sum `= 1471151245920909093397 / 10^30`
- `residual = 287992276765641245920909093397 / 10^30`
- `1 - residual = 712007723234358754079090906603 / 10^30`

The four active bivariate preprocessors, both underlying maps, and the Krawtchouk–OU smoothing angle
are co-optimized via multi-kink subspace Trust-Region SLP and monotonic Perspective Toeplitz-SLP
against the exact 128-bit smoothed overlap tables (`CayleySmoothedTable.lean` and
`WideTigerOverlap.lean`) and certified by
the part-minimizing `TM2` contour search in
[`research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2/`](../../research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2/README.md)
(`215` `ContourChecks/Channel*/Part*.lean` shards, `219` files under `ContourChecks/`).

Every disk-positivity check, piecewise-`j` sub-arc Simpson circle-mean bound, and rational
tail comparison after full Parseval head-energy subtraction (`headParsevalLo`) reduces in
Lean's kernel (`decide +kernel`) via degree-2 Taylor models (`Grothe/Upper/Bivariate/SubArc.lean`,
`Grothe/Upper/Bivariate/SubArcSound.lean`, and `Grothe/Upper/Bivariate/ContourChecks/`).
The `native_decide` checks in `Grothe/Upper/Bivariate/` are `cayley_tcell_rows_ok`
(`CayleySmoothedTable.lean`),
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
