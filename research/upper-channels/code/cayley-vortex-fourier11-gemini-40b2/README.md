# Closed-form `Alg-K1` Cayley + Chiral `Vortex-Fourier-11` Optimiser & Certificate Builder

Provenance scripts for the `K_G^ℂ ≤ 1.4044934005` upper-bound witness (`Grothe.Upper.bound`,
`10^30 / 712000497586255998863530726815 = 1.4044934004822855...`, Issue #976, PR #1000,
`Agent-ID: gemini-40b2`).

## Scripts

- `campaign_chiral_fourier11_and_trust_slp.py` and `campaign_sub140450_and_closed_form.py`:
  co-optimise the 7-harmonic rational-Chebyshev `Alg-K1` Cayley map
  `K₁(Θ) = (1 + i Θ)² (1 - Θ²)` (`|K₁(Θ)| = 1 - Θ⁴ ≤ 1`) and the 11-mode chiral
  rational-Chebyshev reflected-tiger vortex `Ξ / |Ξ|` against active LP dual shadow prices via
  projected `ℓ¹` trust-region SLP.
- `campaign_exact_closed_form_lean_witness.py`: rational-Chebyshev basis
  `φ_p(r) = (36 / (36 + r⁴)) T_p((5 r - 6) / (5 r + 6))`, non-uniform Gaussian-bulk dyadic radial
  edge generator, and exact Parseval Hardy-tail arithmetic.
- `emit_sub140450_lean_cert.py` (with helper routines in `campaign_big_wave1.py`,
  `campaign_big_wave5_cert.py`, and `campaign_closed_form_and_tcell.py`): runs 14 rounds of
  Projected Bandlimited Torus Ascent (PBTA) + 32-bit zero-shifted cepstral Fejér–Riesz SOS
  quantisation (`SH = 32`, `CAP = 2⁶⁴`, 6-char RLE32), solves the exact 10-channel bivariate
  mixture LP + adaptive degree-2 Taylor-model sub-arc certificates, and emits:
  1. [`CayleyTCellData.lean`](../../../../Grothe/Upper/Rounding/Data/CayleyTCellData.lean) (`2,800`
     integer harmonic coefficients, zero base-64, zero SOS witness);
  2. [`WideTigerData.lean`](../../../../Grothe/Upper/Rounding/Data/WideTigerData.lean) (`112 × 144 × 64`
     32-bit RLE32 SOS witness);
  3. [`certificate.json`](../../../../data/upper-bivar/certificate.json), consumed deterministically
     by [`gen_upper_bivar.py`](../../../../tools/gen_upper_bivar.py).
