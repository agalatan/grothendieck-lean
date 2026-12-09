# Lean development: detailed inventory

This file lists, module by module, what the Lean development proves and which inputs enter as data. The short version is in [README.md](../README.md); the mathematics is explained in [OVERVIEW.pdf](../OVERVIEW.pdf).

`Grothe.Statement.main_bounds` (`Grothe/MainResult.lean`) proves `1.4022000518 < K_G^ℂ ≤ 1.4044916624` (in Lean `14022000518/10000000000` and `14044916624/10000000000`), without hypotheses. The lower half is the exact endpoint `half_tilt_endpoint` rounded strictly downward; the upper half is `Grothe.Upper.constant_le`. The upper-only module `Grothe/Upper/Result.lean` has two theorems: `Grothe.Upper.bound` ($V(A)\le[10^{30}/712001378723155619425487648057]\,C(A)$ for every finite complex matrix $A$; the factor is $1.4044916623522\ldots$) and `constant_le` (the same, rounded up to ten decimals, for the constant). The comparison $K_G^{\mathbb C}<1/\gamma^\dagger$ is proved in the article's own package (`haagerup-article/anc`, `Haagerup.constant_lt_inv_gammaDagger`). The scalar and vector suprema of the channels' library are definitionally equal to those in `Grothe.Statement`. [Upper entrypoint](../Grothe/Upper/Result.lean) · [Combined statement](../Grothe/MainResult.lean).

The bivariate channels and the transfer of the mixture are in `Grothe/Upper/Bivariate/`, generated from `data/upper-bivar/certificate.json` by `tools/gen_upper_bivar.py` (except `SubArc.lean` and `SubArcSound.lean`, the piecewise-`j` sub-arc Simpson and Parseval head-energy soundness modules): `Parameters.lean` holds the rational preprocessors (including bivariate second-coordinate polynomials `Q(X)` of degree up to `40` in `X = t^2` with `Q(0) = 0`), `CayleySmoothedTable.lean` and `CayleySmoothedTable2.lean` check the smoothed overlap tables (`Grothe.Upper.Bivariate.cayley_tcell_rows_ok` and `Grothe.Upper.Bivariate.cayley_tcell_rows2_ok`) of the closed-form rational-Chebyshev algebraic unit-disk Cayley cell map (`Grothe/Upper/Kernel/CayleyCellKernel.lean`, `Grothe/Upper/Rounding/CayleyCell.lean`, and `Grothe/Upper/Rounding/Data/CayleyTCellData.lean`), `WideTigerOverlap.lean` checks the reflected-moment overlap table (`Grothe.Upper.Bivariate.wide_tig_mu_ok`) of the wide non-uniform dyadic 32-bit map (`Grothe/Upper/Kernel/WideCellKernel.lean`, `Grothe/Upper/Rounding/WideCell.lean`, and `Grothe/Upper/Rounding/Data/WideTigerData.lean`), `ContourChecks.lean` kernel-checks disk positivity, sub-arc Hardy circle means, and rational tail bounds (`decide +kernel`), `Head.lean` checks the mixed 128-bit interval head and Parseval energy floors (`Grothe.Upper.Bivariate.budgets_ok`), and `Bound.lean` proves `Grothe.Upper.Bivariate.isBound`. The earlier angular-selector mixture (`Grothe.Upper.Selector.isBound`, the bound `1.404556392`) is archived in `abandonware/Grothe/Upper/Selector/`.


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

**Lower bound.** `Grothe.Statement.half_tilt_endpoint` applies
[`HalfTilt.lower_unconditional`](../Grothe/LowerAnalytic/HalfTiltResult.lean), which combines
[`HalfTilt.sector_comparison`](../Grothe/LowerAnalytic/HalfTiltSectorCertified.lean) with `variation_comparison`.
Every admissible matrix bound is at least $200000/142633$. The set of bounds is
nonempty by `Grothe.Upper.bound`, so its infimum has the same lower bound.
[`Grothe.Lower.HalfTilt.rounded_lt`](../Grothe/Lower/Cert/HalfTilt.lean) proves the strict decimal rounding.

**Auxiliary identity-tail certificate.** `Grothe.Statement.first_chaos_endpoint` applies `firstChaosEndpoint_le_of_tailNodeCaps` to the witness node caps and the existence of a Grothendieck bound, `Grothe.Upper.bound`; it proves `1000000000000/713238560401 ≤ K`. Adding the first-chaos projector at weight $2639/10000000$ scales the cubic multiplier and the identity tail of the original witness by $1-w$. Below $t=2043/2560$, `SparseEnvelope.rice_mixed_profile_below_at` covers the amplitude range using the existing scalar and mass segments. On $[2043/2560, 8862269255/10^{10}]$, `Grothe/LowerAnalytic/CoupledRows/` (generated by `tools/gen_coupled_rows.py` from `data/coupled-rows/coupled_07_09_13.json`, with soundness in `CoupledRows/Soundness.lean`) couples `(row06, row07)` on $[2043/2560, 41/50]$, `(row07, row09)` on $[41/50, 27/32]$, and `(row09, row13)` on $[27/32, 8862269255/10^{10}]$ across the nineteen fourth-excess intervals via dilated ordinary `SNode` plans priced at `muHi = 8862269255/10^{10}` (`Plan.pricedAt`), outward integer grid checks, concave Schur gate interpolation, and the sharp remote cubic energy cap $\tau^2 + t^2 \le \pi/4$ (`BufferedCubicRadius.pres_sq_add_tOf_sq_le_pi_div_four`); `t_lt_muHi_of_sharpPhysicalScale` closes the upper endpoint since $t\le\sqrt\pi/2 < 8862269255/10^{10}$. [Exact endpoint](../Grothe/Lower/Cert/FirstChaos.lean) · [Retuned operator and scalar cap](../Grothe/LowerAnalytic/FirstChaosProfile.lean) · [Buffered PVD and sharp Rice cap](../Grothe/LowerAnalytic/BufferedCubicRadius.lean) · [Coupled soundness](../Grothe/LowerAnalytic/CoupledRows/Soundness.lean).

Below $t=2043/2560$, the 11 low-amplitude segments of `riceCells` (cells `0`–`9`) combine mass tangents and tightened scalar rows (`SparseSteinEnvelope.lean`), while `SparseSteinPrices.lean` and `SparseSteinRows.lean` retain the eleven dilated plain polynomials and 55 weight-and-cutoff pairs on `(row08, row09)` used by `SparseStein.actual_deductions_band`. [Dilation identity](../Grothe/Lower/CutDilation.lean) · [Moment bound for a transported node](../Grothe/Lower/SparseNodePricing.lean) · [Witnesses](../Grothe/LowerAnalytic/SparseWitnessData.lean) · [Central prices](../Grothe/LowerAnalytic/SparseSteinPrices.lean) · [Actual row inequalities](../Grothe/LowerAnalytic/SparseSteinRows.lean) · [Outer rows](../Grothe/LowerAnalytic/SparseOuterRows.lean) · [Amplitude envelope](../Grothe/Lower/SparseSteinEnvelope.lean).

On $[2043/2560, 8862269255/10^{10}]$, `CoupledRows` couples `(row06, row07)` across 22 amplitude segments on $[2043/2560, 41/50]$, `(row07, row09)` across 71 amplitude segments on $[41/50, 27/32]$, and `(row09, row13)` across 88 amplitude segments on $[27/32, 8862269255/10^{10}]$. Across the nineteen fourth-excess intervals, 325 ordinary Stein witnesses and 1,330 dilated `SparseStein.Plan`s priced at `muHi` (combined on `row09` with its tightened antiholomorphic Stein knots) build expectation hulls (`RowCovers.lean`), outward integer grid checks verify all stop bands (`Prices0607.lean`, `Prices0709.lean`, `Prices0913.lean`), concave two-row Schur interpolation (`pairGainGen_concave`) prices intermediate endpoint mixtures, and the sharp quadratic Rice cap $\tau^2 \le \pi/4 - t^2$ (`tauSqSharp`, `tau_sq_le_tauSqTangR`) supplies both residual-scale cutoffs and tangent energy pricing (`Envelope.lean`). `FirstChaosProfile.phase_budget` combines the low-amplitude envelope below $t=2043/2560$ with `CoupledRows.coupled_bound_above` from $t=2043/2560$ upward, and `FirstChaosProfile.scalar_cap` applies phase rotation to bound the complex scalar norm. The rows retain their registered native checks. [Amplitude proof](../Grothe/LowerAnalytic/FirstChaosProfile.lean) · [Coupled envelope](../Grothe/LowerAnalytic/CoupledRows/Envelope.lean) · [Discovery and exact replay](../research/identity-tail/code/coupled_07_09_13_search.py).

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

The [half-tilt comparison](../Grothe/LowerAnalytic/HalfTilt.lean) concerns a separate cubic
witness. Given the lifted Gaussian pairings, mass identities, moment bounds and pointwise
kernel estimate, `HalfTilt.joint_bound` controls both responses using one integral.
[HalfTiltBudget](../Grothe/LowerAnalytic/HalfTiltBudget.lean) proves the two scalar moment
estimates. [HalfTiltClip](../Grothe/LowerAnalytic/HalfTiltClip.lean) proves the resulting
amplitude intervals from a radius bound and three trial inequalities. The
[research proof](../research/conjecture-K/sources/half-tilt-codex-4db8/PROOF.txt)
and its Python checks supply the analytic and numerical inputs outside Lean.

For the pure cubic coefficient $7519/10000$, [HalfTiltResult](../Grothe/LowerAnalytic/HalfTiltResult.lean)
splits the real pairing at amplitudes $0.75881$, $0.7963$ and $0.88175$.

- `exterior_bound` uses the existing node caps. At the low end
  [HalfTiltRetune](../Grothe/LowerAnalytic/HalfTiltRetune.lean) keeps the projected square
  when removing the identity tail. At the high end
  [HalfTiltHigh](../Grothe/LowerAnalytic/HalfTiltHigh.lean) clips the first-chaos test and
  [HalfTiltEnd](../Grothe/LowerAnalytic/HalfTiltEnd.lean) applies the existing witness bound.
- On $[0.75881,0.7963]$, [HalfTiltReprice](../Grothe/LowerAnalytic/HalfTiltReprice.lean)
  and [HalfTiltFourth](../Grothe/LowerAnalytic/HalfTiltFourth.lean) derive the two supporting
  planes from the current rows. The native check
  [`row03_covers`](../Grothe/Lower/HalfTiltNode.lean) finds a usable Stein node in every
  moment cell of row 3. [`SphereComparison`](../Grothe/LowerAnalytic/HalfTiltAligned.lean)
  supplies the modulus estimates at 14 prescribed remote radii.
  [`grid_bound`](../Grothe/Lower/HalfTiltGrid.lean) checks both interval covers and
  the quadratic maxima on 32 rectangles in the Lean kernel.
- [HalfTiltTrial](../Grothe/LowerAnalytic/HalfTiltTrial.lean) proves the variational
  inequality and the exact distance after clipping the remote projection.
  For $0.7963<t<0.88175$, [HalfTiltProfiles](../Grothe/LowerAnalytic/HalfTiltProfiles.lean)
  uses [`ProfileComparison`](../Grothe/LowerAnalytic/HalfTiltFixed.lean) on the remote
  balls for the last nine bands, with a clipping cost only on their boundaries.
  [HalfTiltGlobal](../Grothe/LowerAnalytic/HalfTiltGlobal.lean) checks the continuous
  coverage and the rational quadratic maxima.

The intermediate transfer `lower_of_comparisons` derives $200000/142633\le K$ from
`SphereComparison` and `ProfileComparison`. Both ask for a linear correction to each
cubic test. Neither quantifies over the unimodular pair.

The further reduction `lower_of_sectors` uses the same three polynomials throughout.
[HalfTiltCorrection](../Grothe/LowerAnalytic/HalfTiltCorrection.lean) constructs the
linear correction from the six orthogonal pieces and proves its squared norm is
at most $0.315$ times the nonremote energy.
[HalfTiltSections](../Grothe/LowerAnalytic/HalfTiltSections.lean) integrates out
the visible coordinate. [HalfTiltAverage](../Grothe/LowerAnalytic/HalfTiltAverage.lean)
cancels a cross term between a centered quadratic and the constants.
[HalfTiltScale](../Grothe/LowerAnalytic/HalfTiltScale.lean) transports the resulting
trial to the required scale. The two estimates have different roles.

- [`SectorComparison`](../Grothe/LowerAnalytic/HalfTiltSectors.lean) is a one-coordinate
  Gaussian integral inequality for six arbitrary complex coefficients. The sector certificate proves it for all three profiles.
- [`VariationComparison`](../Grothe/LowerAnalytic/HalfTiltSectors.lean) bounds the
  first variation in two linear directions by the deficit of one remote cubic.
  The theorem `variation_comparison` proves it for all three profiles.

For the first estimate, [`sector_exterior`](../Grothe/LowerAnalytic/HalfTiltCore.lean)
covers translations of modulus at least ten, perturbations of squared norm
at least 64, or even coefficient pairs of norm at least seven.
Its [inverse-distance estimate](../Grothe/LowerAnalytic/HalfTiltSingular.lean)
is uniform in the location of the pole. Rotation reduces the rest to a real
translation. The [confocal inequality](../Grothe/LowerAnalytic/HalfTiltEllipse.lean)
gives a sufficient condition with five real parameters. For each translation
and pair of even coefficients, one positive function must bound both a
scalar integral and a quadratic form in the three odd coefficients.
`lower_of_ellipse` uses that condition in place of `SectorComparison`.

For the second estimate, [the extended Row 6 proof](../Grothe/LowerAnalytic/HalfTiltProduct.lean)
compares both probes with one weighted integral for energies from $0.064$ to $0.098$.
It keeps the auxiliary normal out of the numerator. The
[Gaussian identity](../Grothe/LowerAnalytic/HalfTiltSpline.lean) conditions on
the other variables, splits the line at finitely many knots, and uses continuity
to cancel all boundary terms. The [mesh check](../Grothe/LowerAnalytic/HalfTiltMesh.lean)
constructs five continuous affine interpolants on 861 intervals each.
It checks the joins, terminal value and both scalar estimates by exact rational
arithmetic, given the signed enclosures at the two endpoint energies.
The [generator](../research/conjecture-K/code/half-tilt-codex-4db8/radial_data.py) rounds those enclosures outwards.
The [moment calculation](../Grothe/LowerAnalytic/HalfTiltFlow.lean) only uses the
interpolation measure identity with tests $1$ and $s$. Integrating the squared
positive part against these tests gives $x^4/6$ and $x^6/30$. The
[projection formula](../Grothe/LowerAnalytic/HalfTiltProjected.lean) applies the
circular fourth- and sixth-moment theorems to the normalized real projection
of an arbitrary nonzero cubic in $H_{2,1}$.
[`variation_of_flow`](../Grothe/LowerAnalytic/HalfTiltPolarized.lean) combines
the two probes at every positive energy. It uses the common weight up to
$0.064$ for all profiles and the five slabs above that threshold for Row 6.
At zero energy the first variation vanishes by reflection and the deficit
is zero. Thus `lower_of_flow` takes `SectorComparison` and `FlowInputs`.
The [explicit kernels](../Grothe/LowerAnalytic/HalfTiltSliceKernels.lean)
now satisfy both scalar estimates by
[`SliceParam.kernel_estimates`](../Grothe/LowerAnalytic/HalfTiltSliceResult.lean).
The quadrature partitions the squared input radius $t$ at fixed endpoints.
At squared horizontal coordinate $v$, a cut occurs at
$\sqrt{\max(0,t(a+bt)^2-v)}$. Collecting the coefficients of each cut
before rounding gives [signed bounds](../Grothe/LowerAnalytic/HalfTiltSliceSum.lean)
that remain valid when neighboring heights have opposite signs.
The [tail estimate](../Grothe/LowerAnalytic/HalfTiltSliceIntegral.lean)
controls the integral past the last cut.

[`physical_identities`](../Grothe/LowerAnalytic/HalfTiltPhysical.lean) connects these
integrals to the remote cubic. A [vertical integration by parts](../Grothe/LowerAnalytic/HalfTiltSlicePrimitives.lean)
produces two functions whose radial derivatives give the signed projected laws.
Their [pointwise kernels](../Grothe/LowerAnalytic/HalfTiltSlicePhysical.lean) agree with
the two certified columns, including at the origin. A second holomorphic
insertion gives both the [deficit identity](../Grothe/LowerAnalytic/HalfTiltHolomorphicDeficit.lean)
and the [two moment identities](../Grothe/LowerAnalytic/HalfTiltHolomorphicTail.lean)
for the same weight as the directional tests. Thus `lower_of_sector` needs
only `SectorComparison` in addition to the definition of a Grothendieck bound.

[Normalization](../Grothe/LowerAnalytic/HalfTiltSectorRectangle.lean) reduces that
comparison to two real variables and a unit vector in ten dimensions.
For each row, [projection onto a line](../Grothe/LowerAnalytic/HalfTiltSectorAngles.lean)
and [integration by parts](../Grothe/LowerAnalytic/HalfTiltODEProjected.lean)
express the reference and its two signed responses in four scalar integrals.
The [differential residual](../Grothe/LowerAnalytic/HalfTiltResidual.lean)
controls each radial approximation on the entire half-line. Lean integrates the
basis functions first [vertically](../Grothe/LowerAnalytic/HalfTiltODEVertical.lean)
and then [over the angle](../Grothe/LowerAnalytic/HalfTiltODEMoments.lean).
The [resulting fits](../Grothe/LowerAnalytic/HalfTiltODEReference.lean) cover
all translations in $[0,10]$ for each of the three rows.

The [panel cover](../Grothe/LowerAnalytic/HalfTiltSectorPanelFinish.lean) proves the
normalized inequality on $[0,10]\times[0,4.8]$. Slabs cover $s\le0.05$ or $w\ge2.6$.
In the remaining region, [vertex checks](../Grothe/LowerAnalytic/HalfTiltSectorPanelVertexCheck.lean)
integrate polynomial upper bounds over an adaptive polar partition. Exact interval
computations enclose the matrix entries. The [shifted Schur test](../Grothe/LowerAnalytic/HalfTiltSectorPanelSkew.lean)
uses rational tensor corrections whose cubic forms vanish, and a fraction-free
Gram check proves the required matrix inequalities. Convex interpolation with
[polynomial bounds](../Grothe/LowerAnalytic/HalfTiltSectorPanelGuard.lean) extends
the vertex estimates to each closed strip.

The [Rice certificate](../Grothe/LowerAnalytic/HalfTiltCertified.lean) bounds 39 distinct
values of an integral over one complex Gaussian. Lean proves concavity in the
noise variance, including at zero, using a [small-ball inequality](../Grothe/LowerAnalytic/HalfTiltSmallBall.lean)
and [angular averaging](../Grothe/LowerAnalytic/HalfTiltAngular.lean). A
[three-point check](../Grothe/LowerAnalytic/HalfTiltThree.lean) then bounds each
peak without differentiating the integral. The [positive integral formula](../Grothe/LowerAnalytic/HalfTiltFormula.lean)
removes the second Gaussian by integration by parts. The
[quadrature error bound](../Grothe/LowerAnalytic/HalfTiltApprox.lean) and
[integer evaluator](../Grothe/LowerAnalytic/HalfTiltInteger.lean) give
[rational enclosures](../Grothe/LowerAnalytic/HalfTiltEnclosure.lean) for each value.

The [paper calculation](../research/conjecture-K/sources/half-tilt-codex-4db8/GLOBAL.txt)
describes the Lean route in §5 and Appendix A. The
[grid replay](../research/conjecture-K/code/half-tilt-codex-4db8/verify_grid.py)
checks the Rice prices independently. Sections 1–4 give a separate proof using the
archived rows. The proof of `main_bounds` uses the certified sector and variation comparisons.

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
The lower-bound native facts include the finite sector and integral checks, the row checks `Grothe.Lower.certRowSS`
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
