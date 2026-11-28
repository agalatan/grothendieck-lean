# Bivariate smoothed-cell, phase, and reflected-tiger upper certificate

This directory holds the exact rational input data (`certificate.json`) used by
`tools/gen_upper_bivar.py` to generate the `Grothe/Upper/Bivariate/` Lean modules byte
for byte (`AGENTS.md §13`).

## Mathematical summary

The certificate proves the unconditional upper bound

```text
K_G^C <= 10^30 / 711972023533048975195531512839 = 1.40454957069472699031... <= 1.404549571
```

(`Grothe.Upper.bound`, `Grothe.Upper.constant_le`, and the upper half of
`Grothe.Statement.main_bounds`).

It combines the base channel witness (`Grothe/Upper/Certificate/`) with rational polynomial
preprocessors (`10^12` tap scale, `10^15` mixture-weight scale) on the certified maps and
moment/overlap tables of `Grothe/Upper/Rounding/`:

1. **Reflected tiger (`tigMuList`):** odd antisymmetric preprocessor `(-r(t), r(t))` through
   cutoff index `250`, supplementing the reflected-tiger channels of `Grothe/Upper/Certificate/`.
2. **Multi-term phase (`phaseMuList 881`):** odd polynomial preprocessor `(p(t), 0)` evaluated
   through index `880` (`n <= 1763`).
3. **Bivariate resmoothed cell (`customTCellRows`):** Pythagorean smoothing parameters
   `(924825/968633, 288008/968633)` and `(145435/165037, 78012/165037)` (`cell_params` in
   `certificate.json`, deterministically generating `Grothe/Upper/Bivariate/SmoothedTable.lean`
   and verified in Lean via `smoothedRowsCheck`), paired with odd preprocessors `(p(t), q(t))`
   satisfying `q(t) = t Q(t^2)` (`Q(0) = 0`, degree up to `37` in `X = t^2`).

Exact endpoint budget (`/ 10^30`):
- `headBudget = 288027898244473 / 10^15`
- weighted tail sum `= 78222478024804468487161 / 10^30`
- `residual = 288027976466951024804468487161 / 10^30`
- `1 - residual = 711972023533048975195531512839 / 10^30`

Every disk-positivity check, piecewise-`j` sub-arc Simpson circle-mean bound, and rational
tail comparison after full Parseval head-energy subtraction (`headParsevalLo`) reduces in
Lean's kernel (`decide +kernel`) via degree-2 Taylor models (`Grothe/Upper/Bivariate/SubArc.lean`,
`Grothe/Upper/Bivariate/SubArcSound.lean`, and `Grothe/Upper/Bivariate/ContourChecks/`).
The `native_decide` checks in `Grothe/Upper/Bivariate/` are `custom_tcell_rows_ok`
(`SmoothedTable.lean`) and `budgets_ok` (`Head.lean`).

## Reproduction

From the repository root:

```sh
python3 tools/gen_upper_bivar.py --check
lake build Grothe.Upper.Result
```
