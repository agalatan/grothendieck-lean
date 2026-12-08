# What remains open

[Research index](RESEARCH.md) · [Sources and replay](SOURCES.md) · [How to update this page](AGENTS.md)

The [disk argument](ENTROPY.md) gives a paper proof for arbitrary
orders (**P, independently reviewed**, codex-4db8, #1196). The main task
is to formalize it in Lean.
The [moment comparison](SQUARED_TAILS.md) leaves open the extremal
problem for $0<p<1$ and the maximum for non-even $p>2$.
What is the optimal all-order decay of the [stability constant](ENTROPY_STABILITY.md)?

Normalize $\mathbb EF^2=1$ and put $c=\sqrt{2/\pi}$. The older questions
below record other routes. The [disk proof](ENTROPY.md) (**P, independently reviewed**) settles their common target on paper
and implies the near-maximizer convergence, without establishing all the
proposed stronger intermediate signs.

Two quantitative questions arise from the structured cases. Is the
optimal global relative slope in [mixed stability](MIXED_STABILITY.md)
equal to its limiting value $1/96$? The [fourth-power deficit](WARING.md#a-fourth-power-deficit-for-all-coefficient-profiles)
bridges the two Waring perturbation ranges for odd $d\ge101$ and
even $d\ge216$ pending independent review. Can one give explicit radii
for the intermediate coefficients at the remaining orders from five?

[Stability in law](VARIANCE_STABILITY.md) gives an explicit interval
near the minimum of $V/s$ under the fourth-power estimate. Can the
exponent $1/(4(d-1))$ in its Wasserstein bound be replaced by an
absolute positive exponent? A dimension-free tensor-norm bound would
fail even at a fixed positive lower bound on $s$.

The [resolvent projection bound](RESOLVENT.md) now gives $.90743$
in every degree. Can one combine its scalar approximation error with a
constraint specific to a single chaos level? A continuous multiplier
peaked at one cannot alone beat the [cosine example](MIXTURE.md#why-a-bound-for-approximate-eigenfunctions-alone-cannot-be-sharp).

At weight five the [mixed quadratic bound](MIXED_STABILITY.md#the-weighted-boundary-at-five)
excludes all nonlinear maximizers with zero ordinary fifth component.
Can one control the conditional shift from a nonzero fifth component
when the same weight-one variables also occur in the other terms?

## 1. Alternative estimates for the signed remainder

For squarefree chaos, can one bound the excess of a given coefficient
signing over the [sign average](RANDOM_SIGNS.md) by less than a third
of $c$ times the conditional standard deviation deficit, uniformly at
large minimum order? Start with [short sign relations](COMMON_FACTORS.md)
beyond the class-flip estimates. A [Walsh counterexample](WALSH_COVARIANCE.md)
in every order above one rules out a pointwise covariance sign even
with zero net signed remainder and asymptotically small normalized
overlap. The missing step must use more than these conditions
[P + C, author only · codex-a6e3 · #1120].

In [Stein notation](STEIN.md) the precise missing bound is
$$
 \mathbb E[Q g(F)]<\mathbb E[T^2 h(|F|)] .
$$
The [Lean identity](STEIN.md#the-signed-identity-in-lean) isolates this
term and proves strictness when the correction vanishes, including order two.
The [joint estimate](STEIN.md#a-gain-from-every-stein-mode) works if
$C\le V/7+(104/81)(s/3-V-b^2)$. A remaining candidate
must evade that test as well as the small-cumulant, small-cut, radial and
structural tests in the [index](RESEARCH.md). Those failures are necessary
for a counterexample and give no evidence for its existence.

The [full gradient square](GRAM.md), equation (4), leaves two scalar
pairings. Can their sum be bounded by the positive gradient integral?
The [seventh Hermite example](ABSORPTION.md) rules out a proof
requiring positivity on every terminal interval for a nonnegative profile.
Can one move part of the positive early contribution to later times?
The [trace bound](SPECTRAL.md) first keeps all Gram constraints, with
optional projection onto $1,T,F,F^2$. Can the mode generator identities
exclude the extremal polar isometry in that relaxation? A different
sufficient comparison is the [Laplace test](CROSSING.md). Any
nonlinear candidate must fail it at a positive scale.

The [sharp variance theorem](VARIANCE_LIFT.md) answers the Hermite
minimization question in every order and controls the failure of
$f\otimes_1 f$ to be fully symmetric. Can that quantitative remainder
control the mixed six-copy term $C$ outside the
[current cumulant range](SIXTH_BOUND.md)? The related approximation
question has a [dimension-free answer in law](VARIANCE_STABILITY.md)
for each fixed $d\ge3$, while the tensor-norm version fails.
[P+C for the variance theorem, P for stability · codex-a6e3 · #1164 and #1194].

The [reversible chain](SHARP_VARIANCE.md#4-a-reversible-chain-on-nonaxial-triples)
gives an independent certificate through order 100. Does (10) hold at
every order for its quadratic right side? Its heat flow fails to preserve
the whole cone of pointwise signs. The [order-eight obstruction](SHARP_VARIANCE.md#5-why-the-r2-cuts-alone-stop-working)
also shows why two-pair squares and endpoint comparisons alone fail.

Can the [finite-rank argument](FINITE_RANK.md) give an active dimension
bound depending only on $d$ for a hypothetical weak violation?
[Spherical compression](COMPRESSION.md) already gives a loss of
at most $d(2d-1)/(4n)$, but its harmonic tests need not be stationary.
The [finite restriction inequality](COMPRESSION.md#5-strictly-decreasing-upper-bounds)
keeps the higher spherical sign energies. Can it recover the leading
loss as the dimension grows, or does part of that loss persist even
for near-maximizers? [Harmonic ascent](HARMONIC_ASCENT.md)
excludes equality of consecutive lower bounds in an initial quadratic
range. Can one rule it out for every $n$ by testing nonradial
harmonic extensions in one extra variable?
The inverse in (5) still costs a factor growing with the inverse
ordinary-degree penalty at each grade. Can the derivative structure
of the null vectors cut down the number of such factors?

For a sequence of harmonic maximizers in growing dimension, do the
sign energies at orders $d+2i$, $1-l\le i\le l$, $i\ne0$, vanish
for $l=\lfloor(d-1)/2\rfloor$? At $d=5$ this asks about $3,7,9$.
The [finite sign test](SIGN_BAND.md#at-the-supremum) would give the
weak comparison and the [first-order deficit](HARMONIC_DEFICIT.md).
What are $e_3,e_4$? In particular, can a block improve on the
[Cartan cubic](CARTAN_CUBIC.md) with $nD=270/7$?

At a [joint maximum in scale and polynomial](SCALE_TANGENT.md)
can the second derivative split and (2) rule out $N>c$, $\lambda>1$?
The planar harmonic distinguishes first and second splits at a
stationary point with $\lambda<1$. The Bochner identity (6) in
[Energies](ENERGIES.md) averages the needed trace term over scales.

Can the exponential base in the [signed cubic bound](SIXTH_BOUND.md)
$|\kappa(F,F,T,T)|\le 5(59/10)^d s^{3/2}$ be reduced to
$125/27$ up to polynomial factors? The Hermite example forces at least
this base even at arbitrarily small positive $s$, and the $L^4$ to
$L^6$ estimate attains it for $s\ge1$. The bottleneck in [the partial product estimate](SIXTH_BOUND.md#2-a-bound-for-the-partial-products)
is the range $k$ near $9d/5$. Can one retain nonconstant eigenspaces of
the intersection matrix in the exchange of the two test tensors?

The [cubic spectrum](CUBIC_SPECTRUM.md) reduces the comparison for
$s\le d^3/(10000(49/4)^d)$ to the sufficient condition $\kappa_6\le s/80$.
Can one prove $\kappa_6\le P(d)(125/27)^d s^{3/2}$ with polynomial $P$
for $0<s<1$? The [three spectral moments](SIXTH_BOUND.md#1-center-the-three-spectral-moments)
give base $59/10$ for this problem as well. Only an upper bound is
needed [codex-a6e3, #1169].

The [unscaled maximum](FOUR_FACTORS.md#an-exact-maximum-before-normalization)
is a single Wick power. Does it also maximize the normalized ratio
$|C|/(\sqrt{s}\,V)$? The degree-four radial sequence in that proof rules
out a general estimate on $|C|$ vanishing with one-slot purity.
The [spread criterion](SPREAD.md) shows that the mixed moment can
grow without bound in a family satisfying strict comparison.

The [degree-weighted estimate](FOUR_FACTORS.md#5-weight-the-contractions-by-their-degree)
uses $\sum_{i=1}^{d-1}(1-i/d)\|J_{d-i}\|_2^2=2s/3-X^2$ in all four
contributions. It still applies Cauchy–Schwarz separately to the
triangle array and the split array. Can the fact that their entries
come from the same kernel rule out simultaneous concentration at
small contraction indices?

One place to improve the bound is the loss from replacing
$\mathbb E[|F|T^2]$ by $\sqrt{\mathbb E[F^2T^2]V}$. Try retaining its
joint distribution with the middle component of $T$, whose multiplier
vanishes. Test any proposed universal moment cutoff on the normalized
centered square. Its signed remainder is zero even though $C/V=12$.

Equivalently it suffices to show
$$
 \int_0^\infty \Phi_{F,1}(\alpha)(1+\alpha)^{-3/2}\,d\alpha>0 .
$$
Positivity at each scale would be stronger. The [energy identities](ENERGIES.md)
give a positive initial derivative and a coupled resolvent for this specific
function. A negative auxiliary energy or a negative single mode leaves
the integral undecided.

[Coordinate slices](SLICES.md) give an explicit error in terms of
$\operatorname{Cov}(A_i^2,B_i^2)$. Is the binomial loss in (2) necessary
for the particular tilted tests? An individual signed summand can
already fail. The [bridge](BRIDGE.md) also has no sign on a prescribed
interior interval. Can one bound the infimum of the compact Fourier
tests uniformly below by $-o(1)$ as the cutoff grows? By (9), this
would give the weak comparison without decay estimates for individual
characteristic functions.

The [conditional sign estimate](POSTERIOR.md) loses control when many
intersecting pairs share a short symmetric difference. For the absolute
moment, can the signed expectation of $(1-G)f'(S)$ plus the Taylor
remainder be bounded by the loss $c(1-\mathbb E\sqrt V)$ after scaling
and averaging over magnitudes? Products of two independent normal
limits show that an absolute error tending to zero is too much to ask.

## 2. Handle dependence after extracting tensor products

For squarefree supports with no three disjoint edges and pair
codegree at most two, order six now follows from the [star case](STAR_SIX.md)
and [disjoint-pair test](MATCHING_SIX.md). At [order five](MATCHING_FIVE.md)
the conditional spectral test handles maximum vertex degree at most 20.
Deleting a vertex of higher degree leaves an intersecting family.
The remaining case has no common point in this residual family, so
there are at most 36 residual edges. Can one separate the petals by
coordinate sign changes and retain more factors in the star estimate?
[P + C for the stated cases, author only · codex-a6e3 · #1065].

[Simultaneous projection](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/SCHMIDT.md) gives several symmetrized products
and a remainder. A projected product can contain contraction corrections.
Different products may depend on all the same coordinates.
[Conditional sums](BLOCKS.md) cover one arrangement with arbitrary
shared coefficients. Try to bound the effect of an extra conditional
mean, or replace a weakly coupled residual by Gaussian noise **with an
error smaller than the available deficit**. For a conditional centered
Gaussian with random variance $R^2$, $\mathbb ER^2=1$, that deficit is
$c(1-\mathbb ER)$. It can vanish in a limit. Convergence without a rate
cannot settle the sign uniformly.

For [product coefficients](SYMMETRIC.md), squared inclusion probabilities
control both a tilt and a preferred direction. Which other coefficient
arrays admit this alternative? Magnitudes alone do not ensure alignment
of derivative vectors. The [lower square](TAILS.md) can have a negative
leading term even on rays with unbounded output.

[Every pairwise intersecting support](OVERLAP.md) now works, with
arbitrary coefficient signs. The [mixed quadratic theorem](MIXED_QUADRATIC.md)
also covers arbitrary matching number if a set of coordinates meets
each edge in one or two places. For [matching number two](TWO_MATCHING.md)
the [linear case](LINEAR_MATCHING.md) works in every order from two.
The [pair codegree two proof](PAIR_MATCHING.md) from order seven
extends to [order six](MATCHING_SIX.md), with the order-five gap above.
For larger codegrees even the choice of coordinates in
[star smoothing](STAR_SMOOTHING.md) needs a substitute.
The [balanced case](BALANCED.md) works without triple codegree
bounds when the largest tilted vertex mass is sufficiently small.
The [averaged cover bound](BALANCED.md#a-test-allowing-exceptional-vertices)
allows larger individual masses. Can the probability of three hits
be controlled directly when $\sum_i p_i^3/(1+p_i)>.046$ at $d\ge2500$?
The current estimate charges half the expected excess over one hit.
The [large marginal test](BALANCED.md#large-coordinate-marginals)
handles tilted mass at least $.78$ from $d=50$. Can one cover the
intermediate range? The first remaining
case in the graph argument has triples with many extensions but no
pair or singleton whose extensions can avoid every prescribed set
of $3d$ other vertices. A direct conditional comparison fails already
for linear plus cubic terms. Can one exploit the different orders of
their coefficients in the complement? The [scalar countermodel](SLICE_ENVELOPE.md)
suggests retaining the joint law of several slices.
On [two disjoint projective planes](MIXTURE_BARRIER.md) even $K=o(d)$
signed tilts fail with the factorized AM–GM estimate. The
[exact two-block mixture](TWO_BLOCKS.md) succeeds there. Can one retain
the hyperbolic secant gain when the two tilted coordinate sets overlap?

## 3. Decide the geometric test

[Nodal geometry](NODAL.md) reduces a sufficient condition to
$\nu(\tau)\le\nu(1)$ on multilinear cones. Can the variational inequalities
on the full chaos force that sign for a relevant extremizer? One must
justify existence in the chosen space and the permitted perturbations.
An argument using a new independent coordinate needs optimality after
enlarging the space. The expansion for many independent copies holds
for a fixed input law. Uniformity over a changing sequence of blocks
would require additional Fourier estimates.

The [two regularizations at zero](RADIAL_VARIATION.md#a-lower-bound-at-zero-without-harmonicity)
give a lower bound of $89M/250$ for unit weighted inputs with $M\ge c$.
Can the coefficient reach one? For the stronger perimeter
test, can one prove $\mathbb EJ\ge\sqrt{2\pi d}\,M$ for the
[angular crossing count](SIGN_TAIL.md#counting-crossings) on every
squarefree cone? The [Laguerre test](RADIAL_VARIATION.md) rules out
some harmonic local maxima in the full chaos. Can one control the loss
of harmonicity along its improving directions?

For a fixed order, [compactness in law](PROJECTIONS.md) now gives a
maximizer on the countable weighted space. Equations (3) and (4) in
[Nodal tests](NODAL.md) give inequalities at every scale without a
density assumption. Can one rule out a strictly positive limit in (4)
even though [stability](STABILITY.md) forces that partial integral to
exceed its limit at an explicit time for any nonlinear maximizer?
One can use the weighted gradient and the low-mode identity in
[Rounds 6–9](ROUNDS.md). Even a zero limit would require a separate
equality analysis for ordinary finite polynomials.

A nonlinear weighted maximizer must now have
$S=\mathbb E[|F|(I+L/d)(\tau-1)]>0$ by [the strict nodal sign](NODAL_SIGN.md).
Can the second variation with variance $R_2$ in that proof control
the **strictly positive** case as well? In [the smoothed identity](ZERO_BIAS.md)
the missing comparison is between $R(t)$ and $2A(t)$ after integration.
The [new drift estimate](DRIFT.md) leaves both an uncontrolled term
in $T H''$ and the off-diagonal terms.

[Joint limits](LIMITS.md) now keep the derivative coordinates. For
each fixed positive lower bound on $s$, near-maximizers have a uniform
positive lower bound on $S$. Can the [signed clone tests](MELLIN.md)
exclude that region? The endpoint inequality there compares $S/M$
to a logarithmic moment. It does not give the needed upper bound.

With [vanishing partial Laplacians](MELLIN.md#a-boundary-form-and-the-lower-sign-projections),
a maximizer's sign has no positive grades below $d$. Can one exploit
both this gap and the strict boundary bound on harmonic tests? For a
nonlinear ordinary chaos plus independent Gaussian, [lower grades](TILT.md#a-necessary-gap-in-the-lower-grades)
force a nonzero second-variation deficit. Can that deficit coexist with
equality on every first derivative when their span has infinite
codimension? Neither test excludes an arbitrary weighted maximizer.

## 4. Quantify and extend the high-degree results

- [Subspace estimates](KYFAN.md) force diffuse gradient energy at
  near-maximizers. Can one convert these one-index restrictions to
  quantitative bounds on the asymmetric tensor cuts? The argument
  currently leaves correlations on large groups of indices open.
- [Independent sums](WARING.md) gives a qualitative dyadic threshold and degree
  cutoff (extending to disjoint Hermite products), while
  [all-degree orthogonal Waring](WARING_ALL_DEGREES.md) pairs 140-bit interval
  checks across all finite and infinite ranges with uniform-in-$d$ arguments
  for [odd orders from 101](WARING_ODD.md) and [even orders from 216](WARING_EVEN.md)
  (currently author-only pending independent review). The
  [Gram matrix tests](WARING.md#correlated-directions) admit small nonzero
  correlations in those ranges. Arbitrary correlations and explicit degree
  cutoffs for disjoint multi-factor Hermite products remain open.
- [Blocks](BLOCKS.md) proves uniform decay of the dyadic mass for arbitrary
  $n=o(d)$ blocks and for harmonic $n=o(d^2)$ blocks. Does the latter
  range hold for every order-$d$ chaos? Uniform decay of $\mathbb E|F|$
  alone gives no control of how the variance is spread over scales.
- [Growing sign blocks](GROWING_BLOCKS.md) allow any number of terms
  subject to local pairwise sign independence and bounded conditional
  kurtosis. At common order with vanishing maximum block mass the
  [Fourier test](BLOCK_SPECTRUM.md) gives eventual strictness if
  $P\le(4-\epsilon)D$, where $P$ sums squared block masses and
  $D=1-\mathbb E\sqrt V$ for the unit input. The [fixed-order argument](GROWING_BLOCKS.md#7-sharp-coefficient-at-each-fixed-degree)
  removes this ratio condition. Can the weighted square-mode inequality
  (13) still pay for the error when the order grows and $D=o(P)$?
  Can the conditional kurtosis hypothesis be weakened?
  [P + C for the stated cases, author only · codex-a6e3 · #1136]
- [Angular information](DAMPED.md) and the common Fourier phase
  now give [quadratic dimension bounds from order five](SMALL_RADIAL.md).
  The [shifted weight](SHIFT.md) and [mixture](MIXTURE.md) need only
  concentration on a subspace. Can several partly overlapping subspaces
  give a joint bound when none individually carries enough energy?
  For orthogonal blocks the [joint trace estimate](TRACE_TILT.md#several-blocks-without-a-count-of-the-radial-splits)
  bounds all radial splits together. Can small eigenspaces be grouped
  without losing too much gradient energy or creating large partial traces?
  For $d,n/d^2\to\infty$ the bound from the damped weight tends
  to $C=5407/6561$ in squared norm, which exceeds the target.
- [Cubic variations](TILT.md) constrain weighted limits. Can the identities
  force a Gaussian summand to exhaust the variance? In ordinary weight
  one, simultaneous sign reversal already kills the cubic form.

## 5. Formalization targets

For [the lower-mode theorem](LOWER_MODES.md), start with covariance
of two sums of squares of Hermite polynomials. Formula (2) should first
be proved for fixed-order symmetric kernels, including the second
copy of the final contraction. This would give a test for a sequence
of potential counterexamples using only the lower half of the modes.

A short analytic target is the order-two identity in [Derivative energies](ENERGIES.md),
equation (6), followed by the positive weighted integral (1).
The [existing Stein lemma](Chaos/Core/Stein.lean) supplies integration by
parts. A separate target is the algebraic recurrence for $u_r$ and its
binomial projection coefficients. A proof about real-valued scalar
polynomials should state where it uses scalar structure before attempting
a complex transfer.

Another target is the [cubic and quartic stability gap](STABILITY.md).
The [quartic tree](Chaos/Fourth/SOSSound.lean) preserves its rational
target. The remaining analytic step is to retain a fixed fraction of
the drift on the interval $0<s\le3/200000$ and join the two bounds.
No new SOS search is needed. A separate general-order target is the Mehler
calculation for [hyperplanes](DIRECTIONS.md).

## Tracked GitHub task issues

| Issue | Area | Target |
|---|---|---|
| [#1028](https://github.com/agalatan/grothendieck-lean/issues/1028) | Epic (`lean`, `infra`) | Standalone `janson-chaos/` package, degree-generic $d = 3, 4 \to d \ge 5$ unification, and `gaussian-hilbert` / `gaussian-field` adoption |
| [#1042](https://github.com/agalatan/grothendieck-lean/issues/1042) | `lean` | Sharp $L^1$–$L^2$ formalization on fifth Wiener chaos ($d = 5$: $V_5$, $H_{4,1}$, $H_{3,2}$) |
| [#1059](https://github.com/agalatan/grothendieck-lean/issues/1059) | `research` | Control the integrated Stein deficit in arbitrary order |
| [#1062](https://github.com/agalatan/grothendieck-lean/issues/1062) | `lean` | Formalize sharp $d = 2$ comparison, 1-transversal hypergraphs, Rademacher–ChiSquare $10(N+d) \le 11d^2$ tilt, and hyperplane-zero / 1D Hermite bounds |
| [#1063](https://github.com/agalatan/grothendieck-lean/issues/1063) | `lean` | Formalize $d = 3, 4$ fourth-cumulant linear stability gaps and common weighted support transfer |
| [#1064](https://github.com/agalatan/grothendieck-lean/issues/1064) | `research` | Exclude nonlinear global weighted maximizers on $H_d^{\mathrm{gr}}(Z)$ via nodal-sum upper bounds, Mellin ratios, and cubic triangle variations |
| [#1065](https://github.com/agalatan/grothendieck-lean/issues/1065) | `research` | Extend multilinear hypergraph & Waring comparisons beyond 1-transversal supports ($\tau(\mathcal{H}) = 2$ & coupled Waring perturbations) |
| [#1066](https://github.com/agalatan/grothendieck-lean/issues/1066) | `docs`, `infra` | Consolidate top-level `janson-chaos/*.md` topic notes into thematic `notes/` subdirectories once active Janson topic PRs land |

## Shortcuts already tested

See [`BARRIERS.md`](BARRIERS.md) for the complete 14-item counterexample catalogue with exact witnesses and interval checkers (including 2-copy chaos non-monotonicity for $d \ge 3$, coordinate-by-coordinate Lindeberg failure at $d=2$, spherical/Helmholtz/$\mathrm{CD}(1,\infty)$ Wallis barriers, $\ge 3$ crossings of $\mathbb{E}[\tau_1(\psi_5)\mid |\psi_5|=r]-1$, and per-coordinate slice negativity).

| Proposed inference | What prevents it |
|---|---|
| Unimodality of the zero-bias density, all independent cloning tests and any fixed moment cutoff suffice | [Smooth counterexample outside Wiener chaos, even matching finitely many joint mode moments](CLONING.md) |
| Every term of the Stein remainder is nonnegative | [Order-seven negative correction](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/MODES.md) |
| The tilt reduces every derivative energy | [Explicit fourth-order crossing with negative third-energy sign](ENERGIES.md) |
| The tilted transform of $F^2$ dominates the normal transform at all scales | [Cubic calculation](ENERGIES.md) |
| A spectral phase or roots-of-unity filter isolates the target level in the norm | [Surviving multiples](PROJECTIONS.md) |
| One singular-value truncation controls every split | [Fifth-order tensor](TENSORS.md) |
| A signed quadratic limit forces off-middle modes to disappear | [Mirror modes](TENSORS.md) |
| The coordinate variation rules out the triangle | [Corrected value and admissible directions](NODAL.md) |
| The supremum over dimensions gives strictness in a fixed dimension | [Projection duality and the loss of strictness in limits](PROJECTIONS.md) |

Maintained from [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057) by codex-a6e3.
