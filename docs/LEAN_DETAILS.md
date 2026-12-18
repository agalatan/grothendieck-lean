# Lean development: detailed inventory

This file lists, module by module, what the Lean development proves and which inputs enter as data. The short version is in [README.md](../README.md); the mathematics is explained in [OVERVIEW.pdf](../OVERVIEW.pdf).

`Grothe.Statement.main_bounds` (`Grothe/MainResult.lean`) proves `1.402258124 < K_G^ℂ ≤ 1.4043225837` (in Lean `14022581240/10000000000` and `14043225837/10000000000`), without hypotheses. The lower half is the exact endpoint `half_tilt_endpoint` rounded strictly downward; the upper half is `Grothe.Upper.constant_le`. The upper-only module `Grothe/Upper/Result.lean` has two theorems: `Grothe.Upper.bound` ($V(A)\le[10^{24}/712087102812007067291547]\,C(A)$ for every finite complex matrix $A$; the factor is $1.4043225836432\ldots$) and `constant_le` (the same, rounded up to ten decimals, for the constant). The comparison $K_G^{\mathbb C}<1/\gamma^\dagger$ is proved in the article's own package (`haagerup-article/anc`, `Haagerup.constant_lt_inv_gammaDagger`). The scalar and vector suprema of the channels' library are definitionally equal to those in `Grothe.Statement`. [Upper entrypoint](../Grothe/Upper/Result.lean) · [Combined statement](../Grothe/MainResult.lean).

The weighted-$L^2$ Wick-projected upper proof is in `Grothe/Upper/Weighted/`, with sharded certificate modules in `Grothe/Upper/Weighted/Cert/` generated from `data/upper-weighted/` by `tools/gen_upper_weighted.py`. `OneCoord.lean`, `Anisotropic.lean` and `Rectangular.lean` prove the one-coordinate, anisotropic $2\times2$ and rectangular weighted-$L^2$ Gaussian Schur bounds; `PhaseSplit.lean`, `ContourKernel.lean` and `ProjectionTail.lean` prove the phase-split decomposition, depth-10 Estrin Taylor-model contour soundness and 2D weighted-Wick projection tail; `SymmetricPower.lean` and `DyadicWick.lean` prove the symmetric-power Frobenius and dyadic cell-map Wick projection bounds; `LaguerreKernel.lean`, `LaguerreSound.lean`, `FastTransformKernel.lean` and `FastTransformSound.lean` prove the soundness of the fast scaled-Laguerre, Chebyshev-Horner and same-parity reflected transforms; `QuarticChannel.lean` and `ReflChannel.lean` assemble the refitted quartic Cayley channel (head cutoff `1920`) and the two direct 82-mode SOS-32 reflected wide-dyadic channels (head cutoff `10000`, projection degree `19600`); `ShardKernel.lean`, `ShardChecks.lean`, `WeightedBound.lean` and `FastBudget.lean` connect the sharded fixed-point checks and integer-cleared budget lemmas to `Grothe.Upper.Weighted.Cert.weighted_isBound_exact` in `Cert/Final.lean`.

The earlier bivariate mixture (`Grothe.Upper.Bivariate.isBound`, the bound `1.4044791474`) is in `Grothe/Upper/Bivariate/`, generated from `data/upper-bivar/certificate.json` by `tools/gen_upper_bivar.py` (except `SubArc.lean` and `SubArcSound.lean`, the piecewise-`j` sub-arc Simpson and Parseval head-energy soundness modules): `Parameters.lean` holds the rational preprocessors (including bivariate second-coordinate polynomials `Q(X)` of degree up to `57` in `X = t^2` with `Q(0) = 0`), `CayleySmoothedTable.lean` checks the smoothed overlap table (`Grothe.Upper.Bivariate.cayley_tcell_rows_ok`, through cutoff index `340`) of the closed-form rational-Chebyshev algebraic unit-disk Cayley cell map (`Grothe/Upper/Kernel/CayleyCellKernel.lean`, `Grothe/Upper/Rounding/CayleyCell.lean`, and `Grothe/Upper/Rounding/Data/CayleyTCellData.lean`), `WideTigerOverlap.lean` checks the reflected-moment overlap table (`Grothe.Upper.Bivariate.wide_tig_mu_ok`) of the wide non-uniform dyadic 32-bit map (`Grothe/Upper/Kernel/WideCellKernel.lean`, `Grothe/Upper/Rounding/WideCell.lean`, and `Grothe/Upper/Rounding/Data/WideTigerData.lean`), `ContourChecks.lean` kernel-checks disk positivity, sub-arc Hardy circle means, and rational tail bounds (`decide +kernel`), `Head.lean` checks the mixed 128-bit interval head and Parseval energy floors (`Grothe.Upper.Bivariate.budgets_ok`), and `Bound.lean` proves `Grothe.Upper.Bivariate.isBound`. The earlier angular-selector mixture (`Grothe.Upper.Selector.isBound`, the bound `1.404556392`) is archived in `abandonware/Grothe/Upper/Selector/`.


The smoothed cell, phase and reflected tiger channels share the analytic transfer in `Grothe/Upper/Rounding/Transfer.lean`. The finite data are checked against the evaluators in `Grothe/Upper/Kernel/`. The certificate for these six channels is `Grothe/Upper/Certificate/`. `Parameters.lean` holds the polynomial of the first channel, the target slope and the caps. `Head.lean` checks the weighted head together with six lower bounds on the linear coefficients: the phase channel contributes 321 coefficients, from exact Haagerup moments, and each of the five cell channels 251. `Contour.lean` checks disk positivity and the circle mean for the first channel. `Bound.lean` subtracts the squared contributions of the linear coefficients from the Hardy estimates, which gives the tail caps, and proves `Grothe.Upper.Channels.isBound`.

The article `haagerup-article/` is frozen and has its own Lean package under `haagerup-article/anc`, which proves the article's statement; they do not quote the bounds of this repository. [Article's Lean package](../haagerup-article/anc/README.md).

A second upper proof, of `K_G^ℂ < 1.404599395362` by a single Gaussian rounding channel (`upper_below_tight`), was removed from the libraries because the main theorem does not use it; it last existed at commit `460c76731`.

**Phase correlations.** The modules in [Grothe/Phase](../Grothe/Phase) are independent of the two
bounds on the unrestricted constant. [Result.lean](../Grothe/Phase/Result.lean) proves
`Grothe.Phase.phase_relaxation_gap`, the least uniform conversion factor from a commuting
phase bound to the vector optimum for two rows. `Unitary` and `Quantum` use finite Fourier
sums on unitary orbits to prove that every scalar bound holds for cross-commuting
unitaries. `Columns`, `Circle` and `Rounding` bound the vector optimum by rounding the two
row vectors to conjugate scalar functions with equal pointwise moduli. `Sharp` computes
the Fourier examples in the original `Grothe.Statement` optima and takes their limit.
[TwoSettings.tex](TwoSettings.tex) also contains the written finite-column upper bound,
equality cases and robust binary self-test.

[MatrixCertificate.lean](../Grothe/Phase/MatrixCertificate.lean) proves the uniform
two-multiplier inequality `matrix_envelope` with kernel reduction. From the repository root,
`node tools/gen_matrix_phase.mjs --check` checks the Lean table against
[data/matrix-phase.json](../data/matrix-phase.json), and `node tools/check_matrix_phase.mjs`
independently replays the polynomial bounds with integers.
[MatrixMoments.lean](../Grothe/Phase/MatrixMoments.lean) proves the divided-difference
inequality, its weighted sum, the objective bound under spectral moment and averaged Stein
hypotheses, and the bilinear bound from the objective on rotated midpoints.
[MatrixPhase.tex](MatrixPhase.tex) supplies the matrix Gaussian integration by parts,
the moment identities at the optimizer and the finite-matrix transfer. These analytic
steps and the resulting theorem for the tracial constant are outside the Lean proof.

**Reading this inventory.** Most paragraphs describe one module or one result.
Where a paragraph says that a result takes an estimate as a hypothesis, or that
it gives no numerical bound, this describes that result; it is not an open
input of the main theorem, which has no hypotheses. `Grothe/MainResult.lean` imports the proofs of both bounds. A module called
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
[`HalfTilt.lower_unconditional`](../Grothe/LowerAnalytic/HalfTiltResult.lean). The
[pair estimate](../Grothe/LowerAnalytic/RadialTail/PairCap.lean) uses the same node,
sector, variation and Rice certificates as the pure cubic proof. The
[normalized witness](../Grothe/LowerAnalytic/RadialTail/Transfer.lean)
$(P_{1,0}-(756372/1000000)P_{2,1}+\nu I)/(1+\nu)$ with $\nu=975/10000000000$
gives $100000000000/71313546549\le K$ for every admissible matrix bound. The set of bounds is
nonempty by `Grothe.Upper.bound`, so its infimum has the same lower bound.
[`Grothe.Lower.HalfTilt.rounded_lt`](../Grothe/Lower/Cert/HalfTilt.lean) proves the strict decimal rounding.

**The auxiliary rows.** For the low-amplitude calculation,
[`tight_scalar_rows`](../Grothe/LowerAnalytic/LowerBoundTight.lean) gives each row
with its negative square intact. In [`HalfTiltRetune`](../Grothe/LowerAnalytic/HalfTiltRetune.lean),
the inequality $\|k\|^2\le 1-t^2-\|P_{2,1}h\|^2$ pays for removing the identity tail.
On $[0.72,0.726]$, both squares use the same cubic direction $v$ with $\|v\|^2=2$.
Averaging rows 3 and 4 with weights $1/4$ and $3/4$ therefore subtracts
$3(\beta_3-\beta_4)^2/(8\hat\varepsilon)$ from the weighted intercept, where $\hat\varepsilon=25/31$.
Completing the square in $P_{2,1}h$ leaves a quadratic in $t$ on each of five intervals.
The kernel checks their maxima and that the intervals cover $[0,0.726]$.
The same [node caps](CAPS.md) also bound the row 4 potential used up to $t=0.8012$.

**Sharp cubic radius and antiholomorphic Stein calculus.** The main proof bounds the first moment of a normalized
circular cubic by the sharp $\mathbb{E}|q| < (\sqrt\pi/2)\|q\|_2$ (`first_moment_lt_sqrt_pi_div_two_unit`), from
Janson's sharp comparison in [`Grothe/Janson/`](../Grothe/Janson/): $\mathbb{E}|F| \le \sqrt{2/\pi}\,\|F\|_2$
on the real Wiener chaos of every positive order, strict in every order at least two for $F\ne0$, and the
two-component form $\mathbb{E}\sqrt{F^2+G^2} \le (\sqrt\pi/2)\|(F,G)\|_2$ obtained by averaging over the phase, strict
in every order at least two when the pair has positive total energy. These modules are
copied from the separate package [`janson-chaos/`](../janson-chaos/) (which stays the reference for its article),
with no `native_decide`; their Gaussian measure, expectation and generator are definitionally those of
`Grothe.LowerAnalytic`. [`ThirdChaosBridge.lean`](../Grothe/LowerAnalytic/ThirdChaosBridge.lean) states the bounds in the forms the
main proof uses, and [`WitnessCap.lean`](../Grothe/LowerAnalytic/WitnessCap.lean) lifts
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
The older bound $\mathbb{E}|q| \le (93/100)\|q\|_2$ by 23 kernel-checked integer-Bernstein rows (`first_moment_lt_93`
in `SharpRadius.lean`, with `RadiusRows/Row00.lean`–`Row22.lean`) is no longer in the repository: the main proof uses
$\sqrt\pi/2$ instead. Its last version is in master commit `eb029b0f4`, and its certificate and proof are recorded in
`research/conjecture-K/` (ledger row 3.7, `code/radius-relaxation/`).
`Grothe/LowerAnalytic/AntiSteinRowCheck.lean`, `AntiSteinChunk.lean`, `AntiSteinRowSound.lean` and `NodeListParse.lean`
check and prove the soundness (`checkAntiCells_sound`) of the two tightened rows `0.835` and `0.845` generated by
`tools/gen_antistein_rows.py` from `data/antistein-rows/`, with zero new `native_decide` axioms.

The [half-tilt comparison](../Grothe/LowerAnalytic/HalfTilt.lean) controls both responses
using one integral. [HalfTiltBudget](../Grothe/LowerAnalytic/HalfTiltBudget.lean) proves
the two scalar moment estimates. [HalfTiltPhysical](../Grothe/LowerAnalytic/HalfTiltPhysical.lean)
identifies the integral kernels for the actual Gaussian pairings. The
[research derivation](../research/conjecture-K/sources/half-tilt-codex-4db8/PROOF.txt)
explains the choice of the joint estimate.

[PairCap](../Grothe/LowerAnalytic/RadialTail/PairCap.lean) splits the perturbed real pairing
at $0.726$ and $0.8012$. The cubic coefficient before normalization is $756372/1000000$.

- For $t\le0.726$, [HalfTiltRetune](../Grothe/LowerAnalytic/HalfTiltRetune.lean)
  keeps the projected square when removing the identity tail. It uses the existing node caps.
- On $[0.726,0.8012]$, [HalfTiltReprice](../Grothe/LowerAnalytic/HalfTiltReprice.lean)
  and [HalfTiltFourth](../Grothe/LowerAnalytic/HalfTiltFourth.lean) give fourteen estimates
  for positive remote norm $\tau$ and a uniform row 4 bound that includes $\tau=0$.
  At each scale $\sigma$, [`TiltPrice.nodes_checked`](../Grothe/Lower/HalfTiltNode.lean)
  checks a cover of $[0,31/4]$ in the fourth-moment parameter. It checks the Stein
  majorants and charges their nonnegative linear terms at $0.886226926$ using the sharp
  first moment bound. The price includes $0.12678\sigma^2$ for the Schur complement.
  Taking the trial parallel to the remote cubic gives the term
  $-2\sigma\tau+(25/31)\tau^2$ in addition to this price.
  A zero trial uses the first node directly, even when $\tau=0$.
  For the radial tests let $Z$ be the aligned complex Gaussian coordinate,
  $H=Z(|Z|^2-2)$, $W=aZ-bH/2$ and $V$ a unit remote cubic in the direction
  of the remote projection of $k$. Pointwise, $|h|^2+|k|^2=1$ and
  $\Re(\bar h k)=0$. [Phase](../Grothe/LowerAnalytic/RadialGame/Phase.lean)
  uses these identities twice, at $Z$ and at $iZ$. The visible direction rotates
  by a right angle and $V$ stays fixed. For any $d>0$ and $0\le s\le |W|^2$, the
  average of $c\Re(\bar V k)-|h-W|^2$ over these two frames is at most

  $$d-\frac{ds}{1+d}+\frac{c^2}{8}\left(\frac1d+\frac{1+d}{d(1+d)+s}\right)|V|^2.$$

  This gives one price since $\mathbb E|V|^2=1$. If $0<s\le1$, decompose $V$
  and $k$ into real components $(v,w)$ and $(a',b')$ in the orthonormal frame
  $U=W/|W|$, $iU$. For any $x\ge0$, the phase constraint gives

  $$c\Re(\bar V k)-|h-W|^2\le x-\frac{x|W|^2}{1+x}
    +c(va'+wb')-\left(x+\frac{|W|^2}{1+x}\right)(a')^2-x(b')^2.$$

  Take $x=d|w|$. The coefficient of $(a')^2$ in the penalty is at least $s$.
  Completing squares bounds the two component contributions by
  $c^2v^2/(4s)$ and $c^2|w|/(4d)$, including $w=0$.
  The first two terms are at most $(1-s)x+sx^2$. A quarter turn exchanges
  the two axes up to sign. Each real projection has variance $1/2$ and belongs
  to the real third chaos, so Janson gives $\mathbb E|v|,\mathbb E|w|\le1/\sqrt\pi$.
  [Fubini](../Grothe/LowerAnalytic/RadialGame/Fubini.lean) thus gives the second price

  $$\left((1-s)d+\frac{c^2}{4d}\right)\frac{56419}{100000}
    +\frac12\left(sd^2+\frac{c^2}{4s}\right).$$

  [Checker](../Grothe/LowerAnalytic/RadialGame/Checker.lean) takes the smaller
  available price on each annulus and integrates with signed enclosures.
  Expanding the square gives
  $\|k\|_2^2\le D-2at+bz-c\tau$, where $z=\Re\langle H,h\rangle$ and
  $D$ is the [certified price](CONSTANTS.md#behind-the-lower-bound).
  [`SphereComparison`](../Grothe/LowerAnalytic/HalfTiltAligned.lean) supplies tests at
  26 remote radii priced at $0.752$. With test weight $y\le0.918$, the row weight
  $A=(0.756372-0.752y)/(25/31)$ satisfies $0\le A\le1-y$. This matches the target
  cubic energy coefficient and leaves a nonpositive first-chaos term.
  [`grid_bound`](../Grothe/Lower/HalfTiltGrid.lean) checks 22 strips and the quadratic
  maxima on 60 rectangles in the Lean kernel. The bound
  $t^2+\tau^2\le\pi/4$ shortens the required amplitude interval on each strip.
- [HalfTiltTrial](../Grothe/LowerAnalytic/HalfTiltTrial.lean) proves the variational
  inequality and the exact distance for trials at a prescribed remote radius.
  For $0.8012<t\le\sqrt\pi/2$, [HalfTiltProfiles](../Grothe/LowerAnalytic/HalfTiltProfiles.lean)
  gives the permitted radius for the trial $G=(756372/1000000)P_{2,1}k$. The squared norm of its remote component is at most
  $(756372/1000000)^2(\pi/4-t^2)$. The bounds on the squared radius before dilation
  are $0.098$ for row 6 and $0.064$ for rows 7 and 8.
  Let $R$ be the remote projection and $S=\|G\|^2-\|RG\|^2\ge0$. At scale $m>0$ the
  linear correction for $G/m$ has squared norm at most $0.315 S/m^2$.
  The expected moduli scale by $m$ and the cost of the correction scales by $m^2$.
  Thus [scale_trial](../Grothe/LowerAnalytic/HalfTiltScale.lean) retains the term
  $\delta S$, where $\delta=(p_0+0.315\max(m-1,0))/m-1/\varepsilon$
  and $p_0$ is the profile's original price.
  On each of eight outer intervals, the proof uses one or two dilations of the same $G$.
  With bars denoting the weighted averages, the final quadratic is
  $t^2-2\bar\ell t+\overline{mJ}+2\bar\beta^2/\varepsilon$, where $J$ is the certified
  Rice price before dilation and $\ell,\beta$ are the scaled visible coefficients.
  On seven central intervals the proof combines a signed trial with a phase estimate
  at the same variance. In both cases the averaged coefficient of $S$ is nonpositive.
  The [interval proof](../Grothe/LowerAnalytic/RadialTail/Cover.lean) checks the maxima
  and coverage through $0.887$.

[HalfTiltBridge](../Grothe/LowerAnalytic/HalfTiltBridge.lean) derives
`SphereComparison` and `ProfileComparison` from the three undilated comparisons
and the Rice prices. Both give a linear correction for each cubic trial.
The [central estimate](../Grothe/LowerAnalytic/RadialTail/Retained.lean) also uses
the undilated comparison directly so the price can still depend on the variance.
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
translation. The normalized estimate below treats the even and odd
coefficients together.

For the second estimate, [the extended Row 6 proof](../Grothe/LowerAnalytic/HalfTiltProduct.lean)
compares both probes with one weighted integral for energies from $0.064$ to $0.098$.
It keeps the auxiliary normal out of the numerator. The
[Gaussian identity](../Grothe/LowerAnalytic/HalfTiltSpline.lean) conditions on
the other variables, splits the line at finitely many knots, and uses continuity
to cancel all boundary terms. The [mesh check](../Grothe/LowerAnalytic/HalfTiltMesh.lean)
constructs five continuous affine interpolants on 861 intervals each.
It checks the joins, terminal value and both scalar estimates by exact rational
arithmetic, given the signed enclosures at the two endpoint energies.
The [numerical replay](../research/conjecture-K/code/half-tilt-codex-4db8/radial_data.py)
rounds those enclosures outwards. The [generator](../tools/gen_half_tilt.py)
renders the stored integers as Lean data.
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
is zero.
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
for the same weight as the directional tests. The [sector comparison](../Grothe/LowerAnalytic/HalfTiltSectorCertified.lean)
provides the other input to `base_of_sectors`.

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

The [Rice certificate](../Grothe/LowerAnalytic/HalfTiltCertified.lean) checks 26 fixed radii and
three samples for each of 15 dilations of the profiles. Each sample is an integral
over one complex Gaussian. Lean proves concavity in the noise variance, including
at zero, using a [small-ball inequality](../Grothe/LowerAnalytic/HalfTiltSmallBall.lean)
and [angular averaging](../Grothe/LowerAnalytic/HalfTiltAngular.lean). A
[three-point check](../Grothe/LowerAnalytic/HalfTiltThree.lean) then bounds each
peak without differentiating the integral. For the priced integral $J$, both
neighbours $J(x-h)$ and $J(x+h)$ are at most $J(x)$. By concavity,
$2J(x)-\min\{J(x-h),J(x+h)\}$ bounds the whole peak. The
[profile prices](../Grothe/LowerAnalytic/HalfTiltPrices.lean) use this bound directly.
For each of the two pairs, the residual cost of one dilation is positive.
The bound uses the weighted cost of both dilations as described above.

The [positive integral formula](../Grothe/LowerAnalytic/HalfTiltFormula.lean)
removes the second Gaussian by integration by parts. For each of the two axes,
the [15-node rule](../Grothe/LowerAnalytic/HalfTiltMoments.lean) has weighted
moment error at most $17/10^{18}$. The integrand on the two complex circles
has norm at most $780$, using $e<11/4$. Thus each axis costs at most
$133/10^{16}$. The [two-dimensional bound](../Grothe/LowerAnalytic/HalfTiltApprox.lean)
multiplies their sum by $144/\sqrt\pi\le82$. For $u=|z|^2\ge36$ the
[rescaled integrand](../Grothe/LowerAnalytic/HalfTiltRescale.lean) is bounded by
$2(1/10+(3/4+3u/20)(3/5+27u/100))\le u^2/8$.
The [tail outside the square](../Grothe/LowerAnalytic/HalfTiltTail.lean)
therefore costs at most $\sqrt\pi\,1370e^{-36}/8\le10^{-13}$.
Together these errors are at most $23/10^{13}$.
The [fixed-point exponential](../Grothe/LowerAnalytic/HalfTiltExp.lean)
starts at scale $2^{-68}$ and rounds each of 68 squarings on a $2^{-128}$ grid.
Its error is at most $10^{-17}$, including the cutoff at 40. The
[integer evaluator](../Grothe/LowerAnalytic/HalfTiltInteger.lean) contributes
at most $82\cdot3/10^{15}$ more. Thus the
[rational enclosures](../Grothe/LowerAnalytic/HalfTiltEnclosure.lean)
use an additive allowance of $26/10^{13}$ on either side of the normalized estimate.

The [current replay](../research/conjecture-K/code/cubic-support-codex-c71e/radial.py)
checks the moment error and the finite arithmetic from the Lean data.
The [earlier proof](../research/conjecture-K/sources/cubic-support-codex-c71e/PROOF.md)
and [its replay](../research/conjecture-K/code/cubic-support-codex-c71e/verify.py)
use the archived tables at $0.7543$.

The [phase comparison](../Grothe/LowerAnalytic/RadialTail/Fibre.lean)
compares the mean separation of two phases with an angular average of a rational function.
The [finite check](../Grothe/LowerAnalytic/RadialTail/Verified.lean) covers the nodes.
[Concavity](../Grothe/LowerAnalytic/RadialTail/Radius.lean) and a bound on the error of
[chord interpolation](../Grothe/LowerAnalytic/RadialTail/Interpolation.lean) extend the comparison
to every shift. The [cubic comparison](../Grothe/LowerAnalytic/RadialTail/Marginal.lean)
puts the rational test and the absolute-value test on one Gaussian flow.
The resulting [support inequality](../Grothe/LowerAnalytic/RadialTail/Comparison.lean)
holds for every measurable unimodular pair on the product space when the independent
circular shift has a normalized real third-chaos representation at positive scale.
[Pairing](../Grothe/LowerAnalytic/RadialTail/Pairing.lean) pulls the original phases back
through the Gaussian splitting and identifies the absolute deficit with the difference
between the Rice value and the two expected moduli. [Retained](../Grothe/LowerAnalytic/RadialTail/Retained.lean)
keeps the squared norm $v$ of this same shift in the signed estimate.
[Together](../Grothe/LowerAnalytic/RadialTail/Together.lean) combines the two bounds.
At zero variance the unpenalized estimate suffices. For the seven central intervals
[Assembly](../Grothe/LowerAnalytic/RadialTail/Assembly.lean) uses the separation benchmark
at large $v$ and a second affine price at small $v$. The eight outer intervals use
the earlier profile tests. Below $t=0.8012$, [Grid](../Grothe/LowerAnalytic/RadialTail/Grid.lean)
reuses the old low and middle estimates. [PairCap](../Grothe/LowerAnalytic/RadialTail/PairCap.lean)
joins the ranges. `RadialTail.pair_cap_cert` in [HalfTiltResult](../Grothe/LowerAnalytic/HalfTiltResult.lean)
supplies all certificates to the [finite-matrix transfer](../Grothe/LowerAnalytic/RadialTail/Transfer.lean).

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
`Grothe.Upper.Bivariate.cayley_tcell_rows_ok` for the
resmoothed Cayley overlap table, `Grothe.Upper.Data.wide_tig_sos_ok` and `Grothe.Upper.Bivariate.wide_tig_mu_ok`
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
