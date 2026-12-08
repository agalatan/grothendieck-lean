# Lean development: detailed inventory

This file lists, module by module, what the Lean development proves and which inputs enter as data. The short version is in [README.md](../README.md); the mathematics is explained in [OVERVIEW.pdf](../OVERVIEW.pdf).

`Grothe.Statement.main_bounds` (`Grothe/MainResult.lean`) proves `1.40205530623 < K_G^ℂ ≤ 1.4044933607` (in Lean `140205530623/100000000000` and `14044933607/10000000000`), without hypotheses. The lower half is the exact endpoint `first_chaos_endpoint` rounded strictly downward; the upper half is `Grothe.Upper.constant_le`. The upper-only module `Grothe/Upper/Result.lean` has two theorems: `Grothe.Upper.bound` ($V(A)\le[10^{30}/712000517754988500304244238354]\,C(A)$ for every finite complex matrix $A$; the factor is $1.4044933606974\ldots$) and `constant_le` (the same, rounded up to ten decimals, for the constant). The comparison $K_G^{\mathbb C}<1/\gamma^\dagger$ is proved in the article's own package (`haagerup-article/anc`, `Haagerup.constant_lt_inv_gammaDagger`). The scalar and vector suprema of the channels' library are definitionally equal to those in `Grothe.Statement`. [Upper entrypoint](../Grothe/Upper/Result.lean) · [Combined statement](../Grothe/MainResult.lean).

The bivariate channels and the transfer of the mixture are in `Grothe/Upper/Bivariate/`, generated from `data/upper-bivar/certificate.json` by `tools/gen_upper_bivar.py` (except `SubArc.lean` and `SubArcSound.lean`, the piecewise-`j` sub-arc Simpson and Parseval head-energy soundness modules): `Parameters.lean` holds the rational preprocessors (including bivariate second-coordinate polynomials `Q(X)` of degree up to `37` in `X = t^2` with `Q(0) = 0`), `CayleySmoothedTable.lean` and `CayleySmoothedTable2.lean` check the smoothed overlap tables (`Grothe.Upper.Bivariate.cayley_tcell_rows_ok` and `Grothe.Upper.Bivariate.cayley_tcell_rows2_ok`) of the closed-form rational-Chebyshev algebraic unit-disk Cayley cell map (`Grothe/Upper/Kernel/CayleyCellKernel.lean`, `Grothe/Upper/Rounding/CayleyCell.lean`, and `Grothe/Upper/Rounding/Data/CayleyTCellData.lean`), `WideTigerOverlap.lean` checks the reflected-moment overlap table (`Grothe.Upper.Bivariate.wide_tig_mu_ok`) of the wide non-uniform dyadic 32-bit map (`Grothe/Upper/Kernel/WideCellKernel.lean`, `Grothe/Upper/Rounding/WideCell.lean`, and `Grothe/Upper/Rounding/Data/WideTigerData.lean`), `ContourChecks.lean` kernel-checks disk positivity, sub-arc Hardy circle means, and rational tail bounds (`decide +kernel`), `Head.lean` checks the mixed 128-bit interval head and Parseval energy floors (`Grothe.Upper.Bivariate.budgets_ok`), and `Bound.lean` proves `Grothe.Upper.Bivariate.isBound`. The earlier angular-selector mixture (`Grothe.Upper.Selector.isBound`, the bound `1.404556392`) is archived in `abandonware/Grothe/Upper/Selector/`.


The smoothed cell, phase and reflected tiger channels share the analytic transfer in `Grothe/Upper/Rounding/Transfer.lean`. The finite data are checked against the evaluators in `Grothe/Upper/Kernel/`. The certificate for these six channels is `Grothe/Upper/Certificate/`. `Parameters.lean` holds the polynomial of the first channel, the target slope and the caps. `Head.lean` checks the weighted head together with six lower bounds on the linear coefficients: the phase channel contributes 321 coefficients, from exact Haagerup moments, and each of the five cell channels 251. `Contour.lean` checks disk positivity and the circle mean for the first channel. `Bound.lean` subtracts the squared contributions of the linear coefficients from the Hardy estimates, which gives the tail caps, and proves `Grothe.Upper.Channels.isBound`.

The article `haagerup-article/` is frozen and has its own Lean package under `haagerup-article/anc`, which proves the article's statement; they do not quote the bounds of this repository. [Article's Lean package](../haagerup-article/anc/README.md).

A second upper proof, of `K_G^ℂ < 1.404599395362` by a single Gaussian rounding channel (`upper_below_tight`), was removed from the libraries because the main theorem does not use it; it last existed at commit `460c76731`.

**Reading this inventory.** Most paragraphs describe one module or one result.
Where a paragraph says that a result takes an estimate as a hypothesis, or that
it gives no numerical bound, this describes that result; it is not an open
input of the main theorem, which has no hypotheses. Every module of the libraries is in the
import closure of `Grothe/MainResult.lean`. A module called
*archived* below has left the libraries and is not built or checked: a few
modules that later work would reuse are kept in `abandonware/`, and the others
are in git history only (`abandonware/README.md` lists both, with the commits).

**Different head lengths in a mixture.** A channel with a list of length $m$ encloses its true coefficients up to index $m-1$. The finite head sum pads that list with zeros. The error between the polynomial and the true kernel costs at most the channel’s absolute tail from $m$, multiplied by its mixture weight. The theorem also covers an empty list. [Lean transfer theorem](../Grothe/Upper/Certificate/VariableCutoff.lean).

**Shared proof foundations.** `LowerAnalytic/ComplexGaussianCore.lean` contains
`gaussC`, its planar presentation, rotation invariance and radial-moment reduction.
`LowerAnalytic/ComplexGaussianSymmetry.lean` has the invariance of `gaussC` under
z ↦ z̄ and z ↦ −z (`gaussC_map_conj`, `gaussC_map_neg`, `integral_gaussC_comp`). It
imports `ComplexGaussianCore` only, and the lower fibre symmetries (`CapSymmetry`) use it.
`LowerAnalytic/IntervalSound.lean` proves the soundness of the fixed-point interval arithmetic of
`GrotheCapsKernel/Basic.lean`, for the cap checker (`CapCheckSound`, `CapTables`). The modules of the
lower bound import nothing of the upper proof (the existence of one admissible bound enters in
`Grothe/MainResult.lean`, as `Grothe.Upper.bound`), and the upper proof imports nothing of the lower bound.

`Lower/Stein.lean` derives `spec_of_inputs` from `gspec_of_vr` with zero shifts.
`Lower/Law.lean` proves `node_fn_of_cut` for any integrable cut with nonnegative
expectation; `TB.of_cut` applies it to Stein, spectral, general spectral and joint
nodes. The joint node retains its kurtosis-range premise.
`Lower/Gram.lean` proves `reserved_gram_budget` once for arbitrary signed reserves;
`gram_budget_of_scalars` and `gram_joint_of_scalars` specialize it through
`zero_reserve` and `joint_reserve_value`. Existing theorem statements and
certificate definitions are preserved.

`LowerAnalytic/CircularFourth.lean` proves the scale-invariant bound
`E |q|⁴ ≤ 44 (E |q|²)²` for circular third chaos, using the existing complex
contraction identities and Hilbert–Schmidt inequalities. It also proves the
sharp fluctuation range `x ≤ √42`. The bound 44 is attained by the normalized
one-coordinate Wick cubic; the analytic extremizer calculation and an
all-even-moment extension are in [CIRCULAR_FOURTH_MOMENT.md](CIRCULAR_FOURTH_MOMENT.md).
Those additional sharpness and higher-moment claims are not Lean theorems.
The law cells of the rows of the lower bound cover the larger range `x ≤ 31/4`.

`LowerAnalytic/JointSixthCore.lean` contains the common Hilbert–Schmidt,
cubic-trace, completed-square and scalar Young estimates, followed by the
circular J2/J3 inequalities. `JointContractions.lean` retains the general
tensor-to-Gram identities and specializes this core for `Circular.joint_sixth`.
`JointSixth.lean`, archived under `abandonware/Grothe/LowerAnalytic/`
and not built, uses the same identities and core for its invariant adapters
and capped/η refinements. No positivity of the symmetrized contraction
operator is assumed.

Weaker upper-bound variants, their data and their historical verification records
are in git history only ([`abandonware/README.md`](../abandonware/README.md) gives the commit).

`IsGrothendieckBound K` (`Grothe/Transfer.lean`) states V(A) ≤ K · C(A) for every finite
complex matrix, with V taken over all finite-dimensional complex Hilbert spaces.

**Lower bound.** `Grothe.Statement.first_chaos_endpoint` applies `firstChaosEndpoint_le_of_tailNodeCaps` to the witness node caps and the existence of a Grothendieck bound, `Grothe.Upper.bound`; it proves `5000000000000/3566193129313 ≤ K`. Adding the first-chaos projector at weight $54097139/200000000000$ scales the cubic multiplier and the identity tail of the original witness by $1-w$. Below $t=2133/2560$, `SparseEnvelope.rice_mixed_profile_below_at_of_price` covers the amplitude range using scalar, mass, and `06/07` segments. [SparseOuterRows](../Grothe/LowerAnalytic/SparseOuterRows.lean) keeps the larger of two deductions at each endpoint. The second uses the law reserve from row `06` alone while retaining the whole Schur gain. Five interior knots refine the interval containing $t=0.811324$. On $[2133/2560, 8862269255/10^{10}]$, `Grothe/LowerAnalytic/CoupledRows/` (generated by `tools/gen_coupled_rows.py` from `data/coupled-rows/coupled_07_09_13.json`, with the switches at $8383416048/10^{10}$ and $8497265471/10^{10}$ set by [the refinement data](../data/coupled-rows/scalar_refinement.json) and soundness in `CoupledRows/Soundness.lean`) couples `(row07, row09)` on $[2133/2560, 27/32]$ and `(row09, row13)` on $[27/32, 8862269255/10^{10}]$ across the nineteen fourth-excess intervals via dilated ordinary `SNode` plans, outward integer grid checks, concave Schur gate interpolation, and the sharp remote cubic energy cap $\tau^2 + t^2 \le \pi/4$ (`BufferedCubicRadius.pres_sq_add_tOf_sq_le_pi_div_four`); `t_lt_muHi_of_sharpPhysicalScale` closes the upper endpoint since $t\le\sqrt\pi/2 < 8862269255/10^{10}$. [Exact endpoint](../Grothe/Lower/Cert/FirstChaos.lean) · [Retuned operator and scalar cap](../Grothe/LowerAnalytic/FirstChaosProfile.lean) · [Buffered PVD and sharp Rice cap](../Grothe/LowerAnalytic/BufferedCubicRadius.lean) · [Coupled soundness](../Grothe/LowerAnalytic/CoupledRows/Soundness.lean).

**Two ways to price row 06.** [`FirstChaosProfile.Reserve`](../Grothe/LowerAnalytic/FirstChaosProfile.lean) asks for a bound $A+B\sigma^2$ on the expected padded row potential and a successful scalar check with that bound. The root proof uses the existing quadratic up to $\sigma=0.225$. Above that point [`row06_reserve`](../Grothe/Lower/Cert/Row06Reserve.lean) reuses the Stein bounds at the original chord endpoints and maximizes each affine interpolant minus $1.0825\sigma^2$ on its intersection with $[0.225,\infty)$. This gives $A=1.308946$. The [rational replay](../tools/check_clipped_reserve.py) includes the chords that cross the cutoff.

The independent Janson package gives a second proof. For $\chi(r)=r^2-(r-1)_+^2$, test the [variational inequality](../janson-chaos/Chaos/ClipVariational.lean) with $\min(1,2|\cos\theta|)$. Applying the real squared-excess comparison to orthogonal projections gives [a radial bound](../janson-chaos/Chaos/AngularClipping.lean) for two real chaoses of the same positive order. The components may be dependent. For $Y=\sigma\sqrt U$ with $\mathbb E U=1$, it gives
$\mathbb E[R^2\chi(Y/R)]\le 0.67727\sigma^2+0.26983R^2$.
The [clipped quadratic](../scratch/ClipRowSix.lean) bounds the padded potential by
$1.306662+1.13162Y^2-0.11843(Y-0.22446)_+^2$.
With $R=0.22446$, the [resulting expectation bound](../scratch/AngularReserve.lean) uses $A=1.30828$ and $B=1.0934$ at every scale. The [cross-package application](../scratch/AngularMass.lean) supplies this reserve to the same finite-matrix transfer. It also proves the mass bound $S=1479/10000$ and the scalar payoff estimate through $t=0.342$ directly. The root theorem keeps its own mass estimate.

To replay the cross-package proof, first build `Grothe.LowerAnalytic.FirstChaosProfile` at the root and `Chaos.AngularClipping` in `janson-chaos/`, then run [`bash scripts/check_angular_clipping.sh`](../scripts/check_angular_clipping.sh) from the root. The packages build independently. [`python3 -IB -O tools/check_angular_clipping.py`](../tools/check_angular_clipping.py) checks the scalar maxima for both choices of reserve.

Below $t=2133/2560$, the 28 segments cover base cells `0`–`18`. The last cell uses the row `08` endpoint of the central band with the extra deduction in `SparseStein.actual_deductions_band`. [Dilation identity](../Grothe/Lower/CutDilation.lean) · [Moment bound for a transported node](../Grothe/Lower/SparseNodePricing.lean) · [Witnesses](../Grothe/LowerAnalytic/SparseWitnessData.lean) · [Central prices](../Grothe/LowerAnalytic/SparseSteinPrices.lean) · [Actual row inequalities](../Grothe/LowerAnalytic/SparseSteinRows.lean) · [Outer rows](../Grothe/LowerAnalytic/SparseOuterRows.lean) · [Amplitude envelope](../Grothe/Lower/SparseSteinEnvelope.lean).

On $[2133/2560, 8862269255/10^{10}]$, `CoupledRows` couples `(row07, row09)` across 47 amplitude segments on $[2133/2560, 27/32]$ and `(row09, row13)` across 77 amplitude segments on $[27/32, 8862269255/10^{10}]$. Across the nineteen fourth-excess intervals, 247 ordinary Stein witnesses and 1,048 dilated `SparseStein.Plan`s (combined on `row09` with its tightened antiholomorphic Stein knots) build expectation hulls (`RowCovers.lean`), outward integer grid checks verify all stop bands (`Prices0709.lean`, `Prices0913.lean`), concave two-row Schur interpolation (`pairGainGen_concave`) prices intermediate endpoint mixtures, and the sharp quadratic Rice cap $\tau^2 \le \pi/4 - t^2$ (`tauSqSharp`, `tau_sq_le_tauSqTangR`) supplies both residual-scale cutoffs and tangent energy pricing (`Envelope.lean`). `FirstChaosProfile.phase_budget` combines the low-amplitude envelope below $t=2133/2560$ with `CoupledRows.coupled_bound_above` from $t=2133/2560$ upward, and `FirstChaosProfile.scalar_cap` applies phase rotation to bound the complex scalar norm. The rows retain their registered native checks. [Amplitude proof](../Grothe/LowerAnalytic/FirstChaosProfile.lean) · [Coupled envelope](../Grothe/LowerAnalytic/CoupledRows/Envelope.lean) · [Discovery and exact replay](../research/identity-tail/code/coupled_07_09_13_search.py).

**Sharp cubic radius and antiholomorphic Stein calculus.** The main proof bounds the first moment of a normalized
circular cubic by the sharp $\mathbb{E}|q| < (\sqrt\pi/2)\|q\|_2$ (`first_moment_lt_sqrt_pi_div_two_unit`), proved in
the standalone [`Grothe/Chaos/Third/`](../Grothe/Chaos/Third/) from the sharp real inequality
$\mathbb{E}|F| \le \sqrt{2/\pi}\,\|F\|_2$ on the real third chaos and averaging over the phase of $q$.
[`ThirdChaosBridge.lean`](../Grothe/LowerAnalytic/ThirdChaosBridge.lean) transfers it to the definitions of
`Grothe.LowerAnalytic` (they agree by `rfl`), and [`WitnessCap.lean`](../Grothe/LowerAnalytic/WitnessCap.lean) lifts
it to the Hilbert-space submodule $H_{2,1}$ (`integral_norm_H21_lt_sqrt_pi_div_two`,
`norm_starProjection_H21_lt_sqrt_pi_div_two`, `norm_QkOf_le_sqrt_pi_div_two`).
[`BufferedCubicRadius.lean`](../Grothe/LowerAnalytic/BufferedCubicRadius.lean) proves all-buffer complex PVD
$\mathbb{E}_{x, z}|\psi(x) + \sigma z| \le (\sqrt\pi/2)\sqrt{\|\psi\|_2^2 + \sigma^2}$ for all $\sigma \in \mathbb{R}$
(`Circular.buffered_first_moment_le_sqrt_pi_div_two`, `buffered_norm_H21_le_sqrt_pi_div_two`) via $N$-block diagonal
$(2, 1)$ Wick cubic lifting and a 3rd-order smoothed Lindeberg swap, deduces the exact all-amplitude remote cubic
energy cap $\|p_{\mathrm{res}}\|_2^2 + t^2 \le \pi/4$ (`pres_sq_add_tOf_sq_le_pi_div_four`) in the aligned frame,
and packages `sharpPhysicalScale` (`circularSharedReduction_frame_sharp`, exposed at the unitary-frame level as
`circularReductionHyp_of_nodeCaps_sharp` in [`Reduction.lean`](../Grothe/LowerAnalytic/Reduction.lean)).
The node-cap rows below are still certified for the radius $93/100$ and the constant
$\rho = 0.973612157$, which $\sqrt\pi/2 = 0.8862$ undercuts (`sqrt_pi_div_two_lt_93`).
`Grothe/LowerAnalytic/AntiStein.lean` proves the two
radial antiholomorphic Stein identities (`antiStein_I`, `antiStein_II`), the Cauchy–Schwarz cone inequality
(`radAB_sq_le_radC1_mul_radC2`) and the exact contraction second-moment identities for circular cubics in $H_{2,1}$.
`Grothe/LowerAnalytic/RadiusRows/Row00.lean`–`Row22.lean` and `SharpRadius.lean` certify the older
$\mathbb{E}|q| \le (93/100)\|q\|_2$ (`first_moment_lt_93`) by 23 kernel-checked integer-Bernstein rows generated by
`tools/gen_radius_data.py` from `data/cubic-radius/cert_N_final/`; the main proof no longer imports them.
`Grothe/LowerAnalytic/AntiSteinRowCheck.lean`, `AntiSteinChunk.lean`, `AntiSteinRowSound.lean` and `NodeListParse.lean`
check and prove the soundness (`checkAntiCells_sound`) of the two tightened rows `0.835` and `0.845` generated by
`tools/gen_antistein_rows.py` from `data/antistein-rows/`, with zero new `native_decide` axioms.

The complete registry of native facts is `data/axioms/native.txt`; the default report
is `scratch/Axioms.lean`, with its required declarations in
`data/axioms/required.txt`. CI checks the report on every pushed branch, and on
the merged tree before a pull request lands.

The repository-wide axiom audit permits `propext`, `Classical.choice`, `Quot.sound`,
and the `native_decide` facts pinned in
`data/axioms/native.txt` (read by `scripts/check_axioms.py`). That file is the
complete list; the facts fall into the following groups. The six-channel upper proof
uses the `Grothe.Upper.Data` cell-witness and overlap-table facts (`Grothe.Upper.Data.tcell_rows_ok`,
`tcell_sos_ok`, `tig_mu_ok`, `tig_sos_ok`) and, from its certificate `Grothe/Upper/Certificate/`, the weighted head with
the linear floors and the contour checks of the first channel (`Grothe.Upper.Channels.head_and_floors_ok`,
`region_ok`, `mean_ok`). The disk and circle checks of the other five channels (`Grothe.Upper.reg1_ok`–`reg5_ok`,
`Grothe.Upper.mean1_ok`–`mean5_ok`) and the rational tail comparisons reduce directly in the kernel. The bivariate
channels add the native checks `Grothe.Upper.Data.cayley_harm_ok` for the closed-form Cayley harmonic bound,
`Grothe.Upper.Bivariate.cayley_tcell_rows_ok` and `Grothe.Upper.Bivariate.cayley_tcell_rows2_ok` for the two
resmoothed Cayley overlap tables, `Grothe.Upper.Data.wide_tig_sos_ok` and `Grothe.Upper.Bivariate.wide_tig_mu_ok`
for the wide 32-bit reflected-tiger SOS and overlap tables, and `Grothe.Upper.Bivariate.budgets_ok` for the mixed
head and Parseval energy floors; their contour checks and tail
bounds reduce in the kernel. The upper audit (`scratch/UpperAxioms.lean`, `check_axioms.py --upper`) checks against
`data/axioms/modes/upper.native.txt`.
The lower-bound native facts are the row checks `Grothe.Lower.certRowSS`,
the restricted chord maxima `Grothe.Lower.Row06Reserve.checked`,
and the node-cap facts in `Grothe.LowerAnalytic`: the range facts `rowKKAnchorRangeJJ`
of the whole-fibre nodes, the coverage facts `pieceCover_KKx<i>` and the piece facts
`pieceRange_KKx<i>_<J>` of the localised nodes, and the chord facts `chordsOKRowKK`.
Every native check is single-threaded (no `Task.spawn`). All
other accepted finite computations (the polynomial norms, the moment covers, the positivity of
the row blocks `psdRowKK`) use proof-producing kernel reduction, including the canonical
continuation-block checks.
The report is `lake env lean scratch/Axioms.lean`, checked in CI;
the node caps are in the same report. The generic response, cubic-ceiling
and quintic-transfer lemmas are archived
and are not part of the build. No `sorry`,
no warnings.
