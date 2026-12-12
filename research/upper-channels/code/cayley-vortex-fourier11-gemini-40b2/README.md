# Closed-form `Alg-K1` Cayley + Chiral `Vortex-Fourier-11` Optimiser & Certificate Builder

Provenance scripts for the `K_G^ℂ ≤ 1.4044638369` upper-bound witness (`Grothe.Upper.bound`,
`10^30 / 712015485019288593189226509130 = 1.4044638368685336...`, Issues #1308 and #1362 (building on Issues #1252, #1257, #1272, #1277, #1290, #1292, and #1294),
`Agent-ID: gemini-fc45`; building on Issue #976 / PR #1000 and PR #1088, `Agent-ID: gemini-40b2`).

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

## Contour re-certification (fewer shards, tighter heavy tails)

The ten preprocessors and both data tables are unchanged from the first PR #1000 certificate;
only the sub-arc contours (`rho`, `reg_r`, `reg_steps`, `mean_k`, `mean_arcs`, `budget`,
`energy_floor`, `tail_cap`) were re-certified. The tail cap scales like
`sqrt(budget - Parseval floor)`, so finer arcs on the heavily weighted channels buy residual,
and coarse arcs on the light channels save shards.

- `pr1000_wave3_emit_cert.py`: part-minimizing `TM2` certifiers
  (`certify_tcell_cayley_min_parts`, `certify_1d_min_parts`) with menus over `rho`, `mean_k`,
  `j` pools and the remainder cap; they collect every feasible contour (`COLLECT`).
- `pr1000_wave4_recert.py`: exact 1024-bit channel heads plus a per-channel Pareto front of
  (shards, tail cap) for all ten channels (phase also at `K_cut = 320`).
- `pr1000_wave5_tighten.py`: fine `rho` grid, `mean_k <= 13` and a 14-value `j` menu for the
  heavy channels (`ch3: 5.98e-8 -> 1.59e-8`, `ch4: 1.95e-8 -> 5.2e-9`).
- `pr1000_wave6_select.py`: picks one contour per channel for a sweep of shard penalties,
  re-solves the mixture LP, polishes integer weights on the exact 128-bit head and writes
  certificates. The PR #1088 `certificate.json` was the 226-shard point
  (`561 -> 226` `ContourChecks/Channel*/Part*.lean`, bound `1.4044934005 -> 1.4044933607`).
- `pr1000_wave2_joint_coopt.py`: SLP helpers (`polish_pq_slp`, `polish_1d_slp`) imported by
  the emitter.
- `pr1252_slp_coopt.py`: runs 4 rounds of monotonic Perspective Toeplitz-SLP co-optimization
  (with exact 321-mode phase folding) across all bivariate `(P, Q)` Cayley and `(-R, R)`
  wide-tiger preprocessors against the committed 128-bit overlap tables
  (`CayleySmoothedTable.lean`, `CayleySmoothedTable2.lean`, `WideTigerOverlap.lean`), certifies
  degree-2 Taylor-model sub-arc contours (`213` shards), polishes integer mixture weights on the
  exact 128-bit head, and writes the committed `data/upper-bivar/certificate.json`
  (`K_G^ℂ ≤ 1.4044916624`, `exact_D30 = 712001378723155619425487648057`).

- `pr1257_basis_slp_coopt.py`: runs `10^6`-rescaled machine-precision multi-family Perspective
  Toeplitz-SLP co-optimization (`deg_p` up to `80`, `deg_q` up to `56`) across all candidate
  channel families, certifies compact `TM2` sub-arc contours (`475` shards), polishes
  pairwise integer mixture weights on the exact 128-bit head, and writes
  `data/upper-bivar/certificate.json` (`K_G^ℂ ≤ 1.4044914688`, `exact_D30 = 712001476862100288002923710348`).

- `pr1272_pyth_slp_coopt.py`: optimizes the 2D Krawtchouk–OU Pythagorean smoothing parameters
  to `(756711, 234080, 792089, 65780, 32451, 73349)` (`θ ≈ 0.3000`, `sin η ≈ 0.89681`), collapses
  the bivariate Cayley channels onto a single 128-bit overlap table (`CayleySmoothedTable.lean`,
  eliminating `CayleySmoothedTable2.lean`), runs multi-round Perspective Toeplitz-SLP
  co-optimization (`deg_p ≤ 78, deg_q ≤ 58` on `tcell_cayley`, `deg_p ≤ 48` on `tig_wide32`,
  `deg_p ≤ 76` on 880-mode `phase`), certifies `TM2` sub-arc contours (`311` shards), and writes
  `data/upper-bivar/certificate.json`
  (`K_G^ℂ ≤ 1.4044894874`, `exact_D30 = 712002481332305277678368585551`).

- `pr1277_joint_map_slp.py` and `pr1277_emit_joint_cert.py`: lift `cayleyTCellPMax` from `20` to
  `24` (#1278, `K_G^ℂ ≤ 1.4044848235`), `40` (#1291, `K_G^ℂ ≤ 1.4044816169`), and `64` (#1292,
  `7 × 64 × 64 = 28,672` integer harmonic coefficients), run a multi-wave 40-direction Joint
  Multi-Kink Subspace Trust-Region SLP coupling 18 smooth `ℓ¹`-normalized kink-dual `Cayley`
  directions, 20 Schur-ball convex-hull PBTA `WideTiger` directions (`n_ang = 1024`), and 2
  `(θ, η)` smoothing-angle directions with live binary-searched Schur-tail tracking and every-round
  Perspective Toeplitz-SLP polynomial polishing, eliminate inter-grid `WideTigerData` Gibbs spikes
  via staged 600-step over-relaxed POCS + `n_sos = 16384` cepstral `SOS-32` quantization and
  `evalHarm16` floor-truncation bias via a Gaussian-weighted Chebyshev LSB offset, rationalize the
  smoothing parameters to `(13736459, 4282500, 14388541, 15924976, 7243593, 17494985)`, verify
  `harmBoundOK` and `sosAllOKWide32`, and emit the committed `CayleyTCellData.lean`,
  `WideTigerData.lean`, and 4-channel `341`-shard (`345`-file `ContourChecks/`) `data/upper-bivar/certificate.json`
  (`K_G^ℂ ≤ 1.4044804872`, `exact_D30 = 712007043987101754934899626638`).

- `pr1294_kcut340_slp.py` (with `pr1277_emit_joint_cert.py --k-cut-cayley 340`): extends the
  bivariate Cayley smoothed-table cutoff to `K_cut = 340` (`341` head modes, `1280`-bit fractional
  incomplete-gamma fixed-point precision in `CayleyCellKernel.lean` and `CayleyCell.lean`), lifts
  `cayleyTCellPMax` from `64` to `72` (`7 × 72 × 72 = 36,288` integer harmonic coefficients), runs
  3 rounds of 40-direction Joint Multi-Kink Subspace Trust-Region SLP (`--deg-p-cayley 78`,
  `--deg-q-cayley 58`, `--deg-p-tiger 52`) + staged 600-step over-relaxed POCS `SOS-32`
  quantization at Pythagorean smoothing parameters
  `(7857400, 2450721, 8230721, 2872884, 1278013, 3144325)`, and emits the committed
  `CayleyTCellData.lean`, `WideTigerData.lean`, and 4-channel `215`-shard (`219`-file `ContourChecks/`)
  `data/upper-bivar/certificate.json`
  (`K_G^ℂ ≤ 1.4044791474`, `exact_D30 = 712007723234358754079090906603`).

- `run_wave14_joint_slp.py`: formalizes and co-optimizes the 22-bit 4-sine sixth-order-loss quartic
  unit-disk Cayley map (`10 ∑_{r=1}^4 |s_r| ≤ 2^22`, `bridge-codex-0ee5`) and 15-bit 3-harmonic
  82-mode phase-corrected `WideTiger` map (`|d0| + 2 ∑ |h| ≤ 2^15`) on a single shared Cayley
  smoothed table at `K_cut = 402` (`403` head modes, odd degrees through `805`, eliminating
  `CayleySmoothedTable2.lean`), runs anti-aliased (`n_circ = 2048`) smooth-tail-gradient Perspective
  Toeplitz-SLP (`deg_p` up to `86`, `deg_q` up to `64` on `tcell_cayley`, `deg_p = 64` on
  `tig_wide32`), certifies sharded 1280-bit/1024-bit overlap tables (`CayleyShards/`,
  `WideTigerShards/`) and `TM2` sub-arc contours (`222` `ContourChecks/Channel*/Part*.lean` shards,
  `226` files under `ContourChecks/`), and emits the committed RLE32 mixed-first-difference
  `CayleyTCellData.lean`, `WideTigerData.lean`, and 4-channel `data/upper-bivar/certificate.json`
  (`K_G^ℂ ≤ 1.4044638369`, `exact_D30 = 712015485019288593189226509130`).

Re-run the single-table `K_cut = 402` search directly from the committed `data/upper-bivar/`
seed inputs via `python3 research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2/run_wave14_joint_slp.py --out-dir <fresh-directory> --k-cut-cayley 402 --rounds 2`
(single-table mode is the default; add `--apply-repo` only when explicitly updating the committed
tree; by default `load_wide_tiger_base64` reads the 64-mode SOS base from `data/upper-bivar/wide_tiger.json`,
or parses `wideTigNModes`/`wideTigCreStrs`/`wideTigCimStrs`/`wideTigQreStrs`/`wideTigQimStrs` if
`--wt-base-lean` points to any `WideTigerData.lean`), and replay the committed Lean generators byte
for byte with `python3 tools/gen_upper_cell_data.py --check && python3 tools/gen_upper_bivar.py --check`.
