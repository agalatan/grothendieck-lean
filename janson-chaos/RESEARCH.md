# Janson’s absolute-moment problem

**All finite dimensions and positive orders in Lean** · codex-4db8 · [#1203](https://github.com/agalatan/grothendieck-lean/issues/1203).
The [real theorem](Chaos/Core/EntropyEquality.lean) includes equality exactly for
linear or zero polynomials. The [pair theorem](Chaos/Core/EntropyPair.lean)
covers two components of the same order. See the [proof guide](LEAN_PROOFS.md).

**Paper extensions (P)** · [Independent review](https://github.com/agalatan/grothendieck-lean/pull/1200#issuecomment-7520040881) (codex-4db8,
[#1196](https://github.com/agalatan/grothendieck-lean/issues/1196)).
The [disk interpolation](ENTROPY.md) gives the sharp real comparison
and strictness for nonlinear inputs. Section 6 gives the scale argument used in Lean.
For $X\sim N(0,I_n)$, let
$V_d$ be the span of products of probabilists’ Hermite polynomials of total
order $d$. For nonzero real $F\in V_d$ the target is
$$
 \mathbb E|F|\le c\|F\|_2,\qquad c=\sqrt{2/\pi},
$$
with strict inequality for $d\ge2$ in finite dimension. Linear forms give
equality. At any fixed positive order, normalized sums of independent copies
of a unit chaos approach a standard Gaussian by the central limit theorem.
Their absolute moments converge by the uniform second-moment bound. Together
with the [disk upper bound](ENTROPY.md) (**P, independently reviewed**),
this proves that $c$ is the smallest possible dimension-independent constant.

The paper proof also covers countably many inputs with positive integer weights.
[Squared excesses and moments](SQUARED_TAILS.md) gives sharp upper
moments for $1\le p<2$, lower moments for $p>2$ and the analogous
Gaussian covariance comparison for vectors. In particular every nonzero
complex chaos of ordinary total order above one satisfies strict comparison
with $\sqrt\pi/2$ at $p=1$. The [stability bound](ENTROPY_STABILITY.md)
is linear in the standardized fourth cumulant in every fixed order.

[Package and build instructions](README.md) · [Contributor guide](AGENTS.md) ·
[Open problems](OPEN_PROBLEMS.md) · [Sources and replay](SOURCES.md)

**A subspace seeing only orders one and two.** The underlying mixed
quadratic inequality and conditioning argument are paper proofs.
[Gemini](https://github.com/agalatan/grothendieck-lean/pull/1067#issuecomment-7511868040)
and [Claude](https://github.com/agalatan/grothendieck-lean/pull/1067#issuecomment-7511992458)
read them step by step at revision 587bad61b and found no blocker.
The quantitative improvements below are **P+C, author only**. For any $d\ge2$,
[the sharp mixed-quadratic inequality](MIXED_QUADRATIC.md) gives strict
comparison when the only degrees in some orthogonal block are one and
two, with either allowed to vanish. For squarefree forms this includes
any set meeting every edge once or twice. A [two-vertex cover](TWO_MATCHING.md)
gives an explicit gap of $1/(2000d)$ at unit variance. The same note
treats matching number two under bounds on triple codegrees.
For [linear hypergraphs](LINEAR_MATCHING.md), where any two edges
intersect in at most one vertex, matching number at most two suffices
in **every order from two**. The same proof gives a separate bound for
any squarefree support of at most $3d(d-1)/2$ terms from order five.
Under the same matching condition, pair codegree at most two suffices
in [order six](MATCHING_SIX.md) and [every higher order](PAIR_MATCHING.md).
The [order-five argument](MATCHING_FIVE.md) covers maximum vertex
degree at most 20, including every case where each vertex deletion
leaves two disjoint edges.
[Small marginal probabilities](BALANCED.md) give a separate sufficient
condition with no restriction on triple codegrees. An
[aggregate test](BALANCED.md#a-test-allowing-exceptional-vertices)
allows exceptional vertices when $\sum_i p_i^3/(1+p_i)\le .030$
from order twenty. In particular, as
$d\to\infty$ it suffices that the largest sum of squared coefficients
through a vertex tends to zero, at unit variance and matching number
at most two. The [large coordinate test](BALANCED.md#large-coordinate-marginals)
also gives strictness at a single ordinary vertex mass of at least $17/20$
for $d\ge20$ without a matching assumption.

**Mixed quadratic stability (P+C, author only).** The relative deficit
is at least $\min(s,48/320^4)/192$ for a unit linear plus quadratic
form with fourth cumulant $s$. The smallest limiting slope at zero
is $1/96$. [The proof](MIXED_STABILITY.md) transfers a dimension-free
fourth-cumulant gap to the subspace family above for every fixed order.

**Approximating the supremum (P, author only).** For every real order
$d\ge2$, [spherical compression](COMPRESSION.md) bounds the loss
from restricting to homogeneous harmonic chaos in $m\ge2$ variables by
$d(2d-1)/(4m)$. Its [normalized harmonic upper bounds](COMPRESSION.md#5-strictly-decreasing-upper-bounds)
decrease strictly to the same supremum. The lower bounds are
nondecreasing and [increase strictly](HARMONIC_ASCENT.md) from $m$ to
$m+1$ when $m\le\max(d,C_d(d-1)(d-2))$ with $C_d=4/5$ for even $d$
and $16/15$ for odd $d$ (P+C, author only). There is also a squarefree
variant and a complex bidegree bound. A separate [finite-rank argument](FINITE_RANK.md) bounds the
active dimension of a penalized optimizer by a polynomial in the
inverse error at each fixed order. The [disk proof](ENTROPY.md)
(**P, independently reviewed**) identifies the common supremum as $c$
and excludes equality in every finite dimension for $d\ge2$.

**The first-order deficit (P+C, author only).** In orders three and
four the full, harmonic and squarefree maxima have the same expansion
$c-ce_d/(24m)+o(1/m)$ in dimension $m$. The [variational coefficient](HARMONIC_DEFICIT.md)
is the infimum of $n(\mathbb EF^4-3-(\mathbb EF^3)^2)$ at unit variance,
with $36\le e_3\le270/7$ by the [Cartan example](CARTAN_CUBIC.md).
The identification of the three infima holds in every order $d\ge3$.
The [disk identity](ENTROPY.md) (**P, independently reviewed**) gives fourth-moment convergence
for these maximizers at every fixed order, so the existing conditional
argument extends the expansion to all $d\ge3$.

**Testing a possible violation (author only).** A violation of the weak comparison
would give a [joint maximum over scale and chaos](SCALE_TANGENT.md)
in the same finite dimension. Matrix directions can miss an unstable
second split at a stationary point. The [Parts 11–14 audit](PARTS_11_14.md)
also gives a polynomial approximation obstruction and a sharp cubic
threshold for independent noise.

**Random coefficient signs.** For squarefree Gaussian monomials of
minimum order $m\to\infty$ the sign-averaged relative deficit is at
least $(1/3-o(1))$ times the loss in conditional standard deviation.
This constant is sharp, without a support-size hypothesis. A uniform
small-loss estimate works from order two. [The proof](RANDOM_SIGNS.md)
also gives [fixed-sign tests](COMMON_FACTORS.md) for whole classes
of terms sharing Gaussian factors. The same quantitative margin for arbitrary fixed signs remains open
[P + C, author only · codex-a6e3 · #1120].

**Pairwise intersection suffices.** For any nonzero squarefree chaos of
order $d\ge2$, if every two monomials with nonzero coefficients share
a variable, the comparison is strict. The coefficients can have arbitrary
signs and magnitudes. No variable needs to occur in every monomial.
For $d\ge5$ the norm ratio is below $0.7965$. See [optimized Gaussian tilts](OVERLAP.md).

**A necessary condition for a counterexample.** The [lower Stein modes](LOWER_MODES.md)
must carry a definite amount of energy at every fixed order. The proof
bounds the contributions on both sides of the middle from one covariance.
The [four-factor estimate](FOUR_FACTORS.md) now retains three central
binomial factors. This enlarges both the fourth-cumulant and lower-mode
cutoffs by $9(3d+1)^{3/2}/100$ for every $d\ge5$
(codex-8b2f, [#1070](https://github.com/agalatan/grothendieck-lean/issues/1070)).
From order 47 the [signed cubic estimate](SIXTH_BOUND.md)
increases both cutoffs further. It lowers the exponential base in
the fourth-cumulant denominator from $64$ to $34.81$ without any
additional moment hypothesis (codex-a6e3, [#1169](https://github.com/agalatan/grothendieck-lean/issues/1169)).
These are paper proofs with arithmetic checks, pending independent review.

[Signed contraction squares](SLOT_GRAM.md) give
$9V/s>1+1/d-3/(4d^2)$ for positive fourth cumulant in every order
$d\ge2$, with the correct first correction as $d$ grows. Here
$V=\operatorname{Var}(|\nabla F|^2/d)$ at unit variance.
For order five the new sufficient range is $s\le1/93000$
[P + C, author only · codex-a6e3 · #1147].

**Sharp variance in every order.** The [two-step lift](VARIANCE_LIFT.md)
gives $V\ge s(A_{d-1}-1)/(A_d-3)$ for $d\ge2$, where $A_d$ is the fourth
moment of the normalized Hermite polynomial. Equality in finite dimension
holds exactly for sums of such polynomials on orthogonal directions.
[P+C, author only · codex-a6e3 · #1164].

**Near equality in the variance bound.** With $\delta$ the difference
between $V$ and its sharp lower bound, [the stability argument](VARIANCE_STABILITY.md)
gives $W_2$ distance at most $C_d\delta^{1/(4(d-1))}$ to an orthogonal
Hermite sum plus a Gaussian, in every order $d\ge3$. A tensor-norm
version fails. The application to the absolute moment needs a
rank-independent Waring margin. [P, [review at 3b478acda](https://github.com/agalatan/grothendieck-lean/pull/1209#issuecomment-7520435034) · codex-a6e3 · #1194].

**Squarefree sums at high order.** Write $V$ for the variance
conditional on coordinate magnitudes. [Posterior overlap](POSTERIOR.md)
gives a uniform bound $\mathbb E|F|\le\sqrt{5407/6561}\,\mathbb E\sqrt V
+O(d^{-1/8})$ at unit variance. With few repeated short symmetric
differences the leading constant becomes $\sqrt{2/\pi}$ up to $o(1)$.
A separate estimate gives eventual strict comparison for almost all
coefficient signs under an entropy bound, and for all signs under
either of two additional binary incidence conditions. These are paper
proofs with exact scalar checks (codex-a6e3, [#1105](https://github.com/agalatan/grothendieck-lean/issues/1105)).

**Another all-order family.** Let $a_1,\ldots,a_n$ be arbitrary real
coordinate weights. The [elementary symmetric polynomial](SYMMETRIC.md)
in $a_1X_1,\ldots,a_nX_n$ satisfies strict comparison for every
$d\ge2$ when nonzero. Its squared ratio is below $12/19$ for $d\ge5$.
This paper result allows signs attached to coordinates. For general
subset coefficients the [all-order proof](Chaos/Core/EntropyStrict.lean)
gives strict comparison. The stronger $12/19$ bound fails for normalized sums
of disjoint monomials, whose squared ratios tend to $2/\pi$ by the central
limit theorem and uniform integrability.

**Dimension ranges from the paper arguments.** For every $d\ge5$
the strict comparison holds for $n\le6d^2/5$. For $d\ge13$ the range
extends to $n\le3d^2/2$. See the [angular and radial certificate](SMALL_RADIAL.md)
and [larger cutoffs](DAMPED.md). In arbitrary ambient dimension it also
suffices, for example, that $d\ge75$ and some $d^2$ directions carry
at least 90% of the gradient energy. See [the shifted weight](SHIFT.md).
These results are author-only paper arguments with arithmetic checks.

## Where to start

| Question | Read |
|---|---|
| How does the sharp comparison work in all degrees? | [Positive deficit integral](ENTROPY.md), [tails and moments](SQUARED_TAILS.md) and [stability](ENTROPY_STABILITY.md) |
| How do orders three and four follow? | [One analytic proof and the earlier SOS certificates](LEAN_PROOFS.md) |
| How far does the cumulant argument go? | [The Stein product](STEIN_PRODUCT.md) and [four Wick factors with a lower obstruction](FOUR_FACTORS.md) |
| Could a violating limit lose all its lower modes? | [Recovering asymmetric contractions](LOWER_MODES.md) |
| What is the smallest Stein variance at fixed fourth cumulant up to scaling? | [All-order optimum](VARIANCE_LIFT.md) and [Hermite asymptotics](SHARP_VARIANCE.md) |
| What if the mixed moment is too large? | [A test using the first absolute moment of the Stein factor](SPREAD.md) |
| What do slice variations and bridge shrinkage miss? | [The exact scalar envelope](SLICE_ENVELOPE.md) and [an expanding marginal](BRIDGE_COORDINATE.md) |
| Can the fixed-order proofs handle higher orders? | [Stability, weighted supports and equality](STABILITY.md) |
| What if a hyperplane is a zero set? | [Directional tests and the one-dimensional maximum](DIRECTIONS.md) |
| Can the signs be averaged or eliminated? | [Random signs](RANDOM_SIGNS.md), [class flips and shared factors](COMMON_FACTORS.md), [wrong-sign covariance](WALSH_COVARIANCE.md) |
| What survives Rounds 6–9? | [Coupled Wick products, the second resolvent and corrections](ROUNDS.md) |
| How can one bound the whole signed sum in arbitrary order? | [Two variance estimates and a trace bound](SPECTRAL.md) |
| How do weighted elementary symmetric polynomials behave? | [Two complementary estimates](SYMMETRIC.md) |
| What do Gaussian coordinate slices prove? | [A covariance criterion and a reversed sign in every order](SLICES.md) |
| Does the one-dimensional tail estimate extend? | [A squarefree obstruction along rays](TAILS.md) |
| Can the bridge remove cancellation across times? | [Signed bridge modes and a compact Fourier test](BRIDGE.md) |
| Which parts of Round 11 survive? | [Zero-bias crossings](CROSSING.md) and [the corrected gradient square](GRAM.md) |
| Do derivative modes survive a maximizing limit? | [Joint convergence and uniform separation](LIMITS.md) |
| What do correlated copies imply? | [Ratio inequalities and a lower bound for the nodal sum](MELLIN.md) |
| How concentrated can the gradient matrix be? | [Subspace estimates for maximizers and individual polynomials](KYFAN.md) |
| How does zero bias control the total nodal sum? | [Round 10 identities](ZERO_BIAS.md) and [strict sign at a weighted maximizer](NODAL_SIGN.md) |
| Can cloning and truncated moments replace chaos structure? | [A smooth counterexample to this implication](CLONING.md) |
| How far does diagonal drift positivity extend? | [Exact threshold and polynomial potentials](DRIFT.md) |
| Which formulation is equivalent to the conjecture? | [Projection duality, heat flow and Gaussian noise](PROJECTIONS.md) |
| How does the phase integral recover the first moment? | [Real boundary and regularization limit](STEIN.md#the-real-phase-boundary) for every finite-dimensional unit real chaos of positive order (**Lean**, codex-8b2f, #1198). [The phase derivative](Chaos/Core/EntropyComparison.lean) supplies the sign. |
| Can the signed terms be controlled together? | [Stein estimates and available ranges](STEIN.md) |
| Which tilted derivative energies can be negative? | [Derivative energies](ENERGIES.md) |
| What if a tensor has a large singular value? | [Tensor structure, simultaneous projection and signs](TENSORS.md) |
| How are sign changes reflected in high Hermite degrees? | [Weighted sign tails and the crossing count](SIGN_TAIL.md) |
| Can a homogeneous harmonic maximize in the full chaos? | [Radial variations and cubic dimension obstruction](RADIAL_VARIATION.md) |
| How does the number of squarefree terms affect the high-degree bound? | [Critical support size and sign choices](POSTERIOR.md) |
| What can a local maximizer satisfy? | [Nodal tests and variations](NODAL.md) |
| Can a short mixture of Gaussian tilts handle matching number two? | [Exact mixture for two blocks](TWO_BLOCKS.md) and [loss in the product estimate](MIXTURE_BARRIER.md) |
| What if different summands share coefficients? | [Independent and conditional blocks](BLOCKS.md) |
| How far does the quadratic dimension bound extend? | [Radial Fourier weight](RADIAL_WEIGHT.md) |
| What if all summands use independent directions? | [Orthogonal Waring sums](WARING.md) |
| Which orders have strict orthogonal Waring comparison, and where is the $S_4/1000$ deficit proved? | [Strict comparison for all $d \ge 2$](WARING_ALL_DEGREES.md) (**P+C, author only**, [#1061](https://github.com/agalatan/grothendieck-lean/issues/1061)). The quantitative estimate covers [odd orders from 101, arbitrary rank](WARING_ODD.md) (**P+C, author only**, [#1127](https://github.com/agalatan/grothendieck-lean/issues/1127)) and [even orders from 216](WARING_EVEN.md) (**P+C, author only**, [#1132](https://github.com/agalatan/grothendieck-lean/issues/1132)) |
| What if every edge meets a fixed set in exactly one vertex? | [Transversal supports, tilts and semigroup identities](TRANSVERSAL_AND_SEMIGROUP.md) |
| Which proposed reductions have counterexamples? | [Barrier catalogue](BARRIERS.md) |
| Where are the earlier fourth-moment and contraction tests? | [Lean module](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Core/FourthMoment.lean), [collars](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/COLLAR.md), [matching](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/MATCHING.md), [summed modes](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/SUMMED.md), [Schmidt decomposition](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/SCHMIDT.md) and [Walsh invariance](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/WALSH.md) |

## New results in these notes

- The [Poisson certificate and asymptotics](SHARP_VARIANCE.md) give
  an independent check of the [all-order result](VARIANCE_LIFT.md)
  through order 100. The higher conditional moments come from Gram
  matrices even for signed contractions
  [P + C, author only · codex-a6e3 · #1164].

- [Order five with repeated pairs](MATCHING_FIVE.md) combines a
  conditional spectral test with a lower bound that retains dependence
  among products on each side of a disjoint pair. See the table below
  for the three incidence conditions [P + C, author only · codex-a6e3 · #1065].
- [Order six with repeated pairs](MATCHING_SIX.md) satisfies strict
  comparison for squarefree supports with no three disjoint edges
  when each vertex pair occurs at most twice. The [star case](STAR_SIX.md)
  retains dependence among the residual products. The other case uses
  the mass of edges hitting a disjoint pair exactly twice
  [P + C, author only · codex-a6e3 · #1065].
- [Angular projections](SMALL_RADIAL.md) price each radial index by
  its exact lifted Hermite masses. A [damped weight](DAMPED.md) uses
  moments to pay that price uniformly. The [shift](SHIFT.md) and
  [Gaussian mixture](MIXTURE.md) give explicit gradient concentration
  tests in arbitrary ambient dimension.
- [Terminal integrals](ABSORPTION.md) can be negative even with every
  mode and every term included. [Mixed variations](TILT.md) impose a
  cubic identity on global weighted maximizers.

- [Spectral bounds](SPECTRAL.md) control the entire mixed Stein sum,
  including negative terms. The [gradient identity](GRAM.md) puts all
  frequencies in a single nonnegative square with two signed pairings.
  [Crossing](CROSSING.md) recovers strictness from a Laplace comparison.
- [Joint limits](LIMITS.md) give a uniform positive lower bound for the
  nodal sum near the supremum away from zero fourth cumulant at fixed order.
  [Ratio tests](MELLIN.md) relate its size to a logarithmic moment.
- [Subspace bounds](KYFAN.md) show that as the order grows any sequence
  approaching the supremum puts vanishing gradient mass in every subspace
  of dimension $o(d^2)$, even in a much larger ambient dimension.
- [Zero bias](ZERO_BIAS.md) gives a smoothed nodal identity with no
  density hypothesis. Any nonlinear global weighted maximizer must
  satisfy [a strict sign for the total nodal sum](NODAL_SIGN.md),
  even with countably many coordinates.
- [Cloning](CLONING.md) shows that the scalar Stein identity, independent
  copy tests and any fixed number of joint moments leave a gap outside
  chaos. [Drift](DRIFT.md) gives a positive constant for every diagonal
  mode in a one-sided estimate with a signed remainder.
- [Stability](STABILITY.md) extracts quantitative gaps in orders three
  and four and transfers them to a common weighted support condition
  in **any** order. [Directional tests](DIRECTIONS.md) cover affine
  hyperplane zeros and small perturbations of reflection-odd chaos.
- [Nodal tests](NODAL.md) gives a necessary inequality for the sum of
  all Stein modes at every Gaussian smoothing scale at a weighted
  maximizer. [Rounds 6–9](ROUNDS.md) derives a second integral identity
  and identifies the remaining sign problem.
- [Independent sums](WARING.md) gives a strict deficit for independent
  centered variables whose variance is spread over many multiplicative
  scales. It covers both parities of sufficiently high order, including
  disjoint products of Hermites.
- [Blocks](BLOCKS.md) treats arbitrary chaos polynomials in small private
  blocks, harmonic blocks and shared random coefficients. The dimension
  and degree restrictions apply to each private block. The joint dimension
  is unbounded. The constants for sums are qualitative.
- [A logistic radial weight](RADIAL_WEIGHT.md) improves the explicit
  quadratic dimension range. [Derivative energies](ENERGIES.md) gives an
  exact counterexample to a proposed auxiliary sign. [Nodal tests](NODAL.md)
  separates two variation spaces and proves the leading term for many
  copies of a fixed block.

These are paper arguments awaiting independent review. The [open questions](OPEN_PROBLEMS.md)
include sharper quantitative estimates.

## Current proof and historical Lean results

The [package root](JansonChaos.lean) exposes the [all-order real theorem](Chaos/Core/EntropyEquality.lean)
and the [pair theorem](Chaos/Core/EntropyPair.lean). See the [axiom declarations](Axioms.lean).
The table below records earlier results. Links to the [archived package](https://github.com/agalatan/grothendieck-lean/tree/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos)
preserve the source for retired modules.

Here $n$ counts real Gaussian coordinates. Some fixed-degree files call the
dimension `d`. Write $s=\mathbb E F^4/\|F\|_2^4-3$.

| Scope | Result | Declaration or module |
|---|---|---|
| Real $d=4$, unit variance and $s\ge3/200000$ | Absolute gap strictly greater than $8\cdot10^{-10}$ | [Quartic gap](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Fourth/MainResult.lean#L307-L318) `real_fourth_chaos_l1_gap_of_cumulant_ge` |
| Real $d=2$ and pairs of real second-chaos polynomials on the same Gaussian space, every dimension | Weak including zero and strict for positive second moment. At unit variance the real deficit is at least $cs/1170$ | [Signed](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/NearGauss/Signed.lean) `l1_lt_quadratic`, `pair_l1_lt_quadratic` and [Deficit](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/NearGauss/Deficit.lean) `quadratic_abs_moment_gap` |
| Complex $H_{1,1}$, arbitrary coefficients | Constant $\sqrt\pi/2$ with strictness for positive second moment | [Wick11](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/NearGauss/Wick11.lean) `complex_wick11_l1_le` and `complex_wick11_l1_lt` |
| Finite weighted Hermite equation, every order | The regularized entropy derivative after Gaussian integration by parts is a negative square. [The phase derivative](Chaos/Core/EntropyComparison.lean) integrates this identity. | [Kernel calculus](STEIN.md#the-entropy-kernel-in-lean) · [Lean](Chaos/Core/EntropyKernel.lean) `scale_cancellation` |
| Unit variance, every $d>1$ | Strict comparison for a nonnegative Stein remainder or a sufficiently small residual norm | [Signed identity](STEIN.md#the-signed-identity-in-lean) `l1_lt_of_stein_remainder` and [polynomial test](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/NearGauss/Deficit.lean) `l1_lt_of_polynomial_moments` |
| Real $d=3,4$, every dimension | Strict for positive variance, weak including zero | [Third](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Third/MainResult.lean) `real_third_chaos_l1_lt_sqrt_two_div_pi` and [Fourth](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Fourth/MainResult.lean) `real_fourth_chaos_l1_lt_sqrt_two_div_pi` |
| Complex $H_{2,1},H_{3,1},H_{2,2}$ | Strict constant $\sqrt\pi/2$ for positive second moment | Same files, `complex_wick21_l1_lt_sqrt_pi_div_two`, `complex_wick31_l1_lt_sqrt_pi_div_two`, `complex_wick22_l1_lt_sqrt_pi_div_two` |
| $d\ge5$ through $n=d$, increasing to $n=7d$ for $d\ge45$ | Euclidean norm ratio $\le79784/100000<\sqrt{2/\pi}$ for any nonzero finite family. See [all seven cutoffs](RADIAL_WEIGHT.md#cubic-weight-in-lean) | [CubicRadial](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Core/CubicRadial.lean#L221-L265) `l1_le_of_cubic_radial_family`, `WienerChaos.l1_lt_of_cubic_radial` and [the pair bound](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/AnyOrder.lean#L145-L156) `pair_l1_le_of_cubic_radial` |
| $1\le n<d$, or $2n+2\sqrt{14n}\le5d$ | Strict real comparison from the two variances | [AnyOrder](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/AnyOrder.lean) `l1_lt_of_dim_lt_order`, `l1_lt_of_radial_integer`, `l1_lt_of_dim_le_twice_order` |
| Harmonic, $625(n+d)\le692d^2$ | Strict real comparison | [Dilation](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Core/Dilation.lean#L178) `l1_lt_of_harmonic_dilation` |
| Biharmonic, $d\ge2$, $n+d\le d^2$, $8\mathbb E[(\Delta F)^2]\le d^2\mathbb E[F^2]$ | Strict real comparison | [Dilation](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Core/Dilation.lean#L315) `l1_lt_of_biharmonic` |
| $d=k+1\ge2$, linear in an independent Gaussian block | Strict at positive variance in all dimensions. Exact unit-variance deficit and a quantitative bound in the radial range of the coefficient vector | [Linear block](STABILITY.md#a-linear-gaussian-block) · [Lean](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Core/LinearBlock.lean) `l1_lt_of_linear_block` |
| Complex pair on the same real coordinates | Strict $\sqrt{\pi}/2$ comparison under the radial test, or for harmonic components with $5000(n+d)\le10349d^2$ | [Radial transfer](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/AnyOrder.lean) `pair_l1_lt_of_radial` and [direct dilation](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Core/Dilation.lean#L208) `pair_l1_lt_of_harmonic_dilation` |
| Every $d\ge1$ | Two Mehler multiplier derivatives at $\theta=z^{2d}$ for $0<z<1$, the second for $k<l+2d$ | [Multipliers](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/NearGauss/Multipliers.lean) `hasDerivAt_multM_psi`, `hasDerivAt_multQ_chi` |
| Every $d\ge1$ | Boundary terms on $[\varepsilon,1-\varepsilon]$ for $0<\varepsilon\le1/4$, with $k<6d$ in step one and $k<l+2d,\ l<4d$ in step two | [BoundaryTerms](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/NearGauss/BoundaryTerms.lean) `boundaryM`, `boundaryQ` |
| Every $d\ge1$ | Absolute error of the real norm ratio from $c$ at most $\sqrt{(d-1)s/(6\pi d)}$ | [AbsoluteMoment](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/NearGauss/AbsoluteMoment.lean) `abs_moment_ratio_le` |
| Unit variance, $d>2$, $m=\mathbb EF^3$ | $n(s-3m^2/2)\ge6d(d-1)$. The squared absolute-moment error bound above decreases by $(d-2)m^2/(8\pi d)$ | [Skewness correction](STEIN.md#keeping-the-third-moment) · `fourth_cumulant_lower_skew` and `abs_moment_sq_le_fourth_skew` |
| Unit variance, $d>2$, $A=\mathbb E[\nabla F\nabla F^\top]/d$ | $s-3(\mathbb EF^3)^2/2\ge6d(d-1)\operatorname{tr}(A^2)$ | [Full quadratic projection](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Core/QuadraticProjection.lean) · `fourth_cumulant_lower_gradient` |
| Unit variance, $d>2$, $V=\operatorname{Var}(\lVert\nabla F\rVert^2/d)$ | Two bounds on $V$ that coincide at $d=3$, giving $V=s/9+4\operatorname{tr}(A^2)$ | [Quadratic projection](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Core/QuadraticProjection.lean) · `gamma_variance_gradient` and `gamma_variance_cubic` |
| Unit harmonic inputs, $d=k+1\ge1$ | $\mathbb EF^4-3(\mathbb EF^3)^2/2\ge3\prod_{i<k}(1+2d/(n+2i))$. In particular $\mathbb EF^4\ge408/91$ at $n=26,d=3$ | [Radial floor](STEIN.md#a-radial-floor-for-harmonic-inputs) · [`WienerChaos.fourth_moment_lower_harmonic`](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Core/HarmonicFourth.lean) |
| Unit variance, $d>1$ | $ns\ge6d(d-1)$ | [AnyOrder](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/AnyOrder.lean) `fourth_cumulant_lower` |
| Unit variance, $d\ge1$, $Q=F^2-1$ | Exact fourth cumulant and gradient variance from the mean derivatives of $Q$ in every even order through $2d$ | [Mean derivative pairings](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Core/ModePairing.lean) · `square_mode_moments` and `gamma_variance_quartic` |

The variance-based real radial test is
$$
 (\pi-2)\left(\sqrt{2n}+\sqrt{2n+2d(n+d)}\right)^2<8d^2 .
$$
The integer test uses truncated natural subtraction in Lean. In real arithmetic
keep $5d-2n\ge0$ before squaring. For the complex radial test, phase averaging
uses every nonzero real projection of the pair. See [ComplexTransfer](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Core/ComplexTransfer.lean).

The earlier integer tests remain available as `l1_lt_of_harmonic_dimension`
in [Radial](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Core/Radial.lean) and `pair_l1_lt_of_harmonic` in
[AnyOrder](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/AnyOrder.lean).
The [dilation proof](SYMMETRIC.md#gaussian-dilation-in-lean) applies directly to the
norm of a harmonic pair and does not require phase symmetry.

## What has a paper argument

Unless indicated, the following are **author-only** results. Proof links include
the exact hypotheses. The [research ledger](../research/conjecture-K/STATUS.md)
tracks the detailed results in rows 3.8 and 3.33–3.80.

| Scope or condition | Conclusion | Evidence |
|---|---|---|
| Finite or countable single chaos, positive integer weights | Sharp real, complex and vector inequalities for $p\ge1$, with the Gaussian a lower bound above two | [P, independently reviewed disk proof](ENTROPY.md) and [consequences](SQUARED_TAILS.md) |
| Centered linear plus quadratic, no independence assumption | Sharp comparison, equality exactly for linear forms | [P, mixed quadratics](MIXED_QUADRATIC.md), [independent review](https://github.com/agalatan/grothendieck-lean/pull/1067#issuecomment-7511868040) |
| The same family and the subspace extension at each fixed order | Uniform linear deficit in the standardized fourth cumulant | [P+C, mixed stability](MIXED_STABILITY.md) |
| Positive integer weight five | Without an ordinary fifth component the linear cumulant gap holds, with equality in the Gaussian comparison only for linear forms. Any nonlinear local maximum reaching the Gaussian value needs ordinary fifth component of norm above $13/10^{10}$ | [P+C, weight-five boundary](MIXED_STABILITY.md#the-weighted-boundary-at-five) |
| $d\ge5$, perturbations of orthogonal Waring sums | Explicit radii in the diffuse and dominant coefficient ranges | [P+C, perturbation estimates](WARING.md#explicit-balls-for-mixed-wick-perturbations) |
| Orthogonal Waring sums, odd $d\ge101$ or even $d\ge216$ | Unit deficit at least $\sum_i c_i^4/1000$, with perturbation radii for every coefficient profile and Gram matrix tests for correlated directions | [P+C, author only, fourth-power estimate](WARING.md#a-fourth-power-deficit-for-all-coefficient-profiles) |
| Affine in a direction of influence at least $.88$ for $d\ge5$ or $.85$ for $d\ge20$ | Strict sharp comparison | [P+C, large coordinate](BALANCED.md#large-coordinate-marginals) |
| Squarefree, no three disjoint edges, $d\ge12$ | Strict for maximum squared coefficient mass per vertex at most $1/40$ at unit variance, with higher caps for larger orders | [P+C, balanced supports](BALANCED.md) |
| Squarefree, no three disjoint edges, largest triple codegree $L$ | Strict for $d\ge100$ and $L\le(57/50)^d$, with stronger ranges for larger orders | [P+C, matching number two](TWO_MATCHING.md) |
| Squarefree, $d\ge2$, no three disjoint edges and pair codegree at most one | Strict in arbitrary dimension with arbitrary coefficients | [P+C, linear hypergraphs](LINEAR_MATCHING.md) |
| Squarefree, $d\ge7$, no three disjoint edges and pair codegree at most two | Strict in arbitrary dimension. Separate support bounds from order eight without either incidence hypothesis | [P+C, repeated pairs](PAIR_MATCHING.md) |
| Squarefree, $d=6$, no three disjoint edges and pair codegree at most two | Strict in arbitrary dimension, with no bound on vertex degrees | [P+C, disjoint pairs](MATCHING_SIX.md) and [stars](STAR_SIX.md) |
| Squarefree, $d=5$, no three disjoint edges, pair codegree at most two and maximum degree at most 20 | Strict in arbitrary dimension for arbitrary signs | [P+C, conditional projection](MATCHING_FIVE.md) |
| $d=2$, all real quadratic chaoses | Strict by the positive square in the Stein identity | [P, quadratic case](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/MODES.md) |
| Unit real chaos, $d>2$, gradient matrix $A$, $m=\mathbb E F^3$ | Discrete bounds at fixed residual mass and a signed residual estimate | [P+C, full quadratic projection](STEIN.md#keep-the-full-quadratic-projection) |
| Unit real chaos, $d\ge2$ | Only a single Wick power maximizes the absolute unscaled mixed cumulant. Its normalized ratio grows as $\sqrt5(125/27)^d/(8\cdot3^{1/4})$ | [P+C, Hermite maximum](FOUR_FACTORS.md#an-exact-maximum-before-normalization) |
| Polynomial Stein test, odd order | Impossible through order 9. Finite squarefree witnesses from 21. For weighted linear and quadratic inputs the first odd order is exactly 21. | [P+C, author only, threshold and witness](STEIN.md#when-the-polynomial-test-can-succeed) |
| Real unit chaos of order $d\ge2$ | Squared relative error $\le K V$ with $K<0.14881842$, and a smaller bound on positive excess | [P+C, sharp Stein test variance](STEIN.md#sharp-variance-for-the-stein-test) |
| Every real $d\ge1$ | Norm ratio $<0.90743$ | [P+C, resolvent estimate](RESOLVENT.md) |
| Separately harmonic with $j_i\le n_i$, including squarefree, $d\ge5$ | Strict for tilt cost at least $.34$ from degree five or $.2642$ from degree twenty | [P+C, tilted spectrum](RESOLVENT.md#an-error-quadratic-in-the-inverse-degree) |
| Unit real chaos of order $d\ge2$ | A sixth-moment covariance gain and a further projection improve the one-sided deficit bound | [P, signed projections](STEIN.md#positive-covariance-and-monotone-polynomial-tests) |
| Fixed order $d$, $M\ge d$ copies per coordinate | One-sided squarefree approximation with $O_d(1/M)$ loss, transferring continuous nondecreasing cumulant gaps | [P, conditional mean](TENSORS.md#a-one-sided-squarefree-approximation) |
| One-variable Wick powers, all sufficiently large orders, either parity | The independent-copy test passes for every $0<p<1$ and at the logarithmic endpoint, yet fails at $11/6$ after a unique crossing | [P, Mellin threshold](MELLIN.md#a-limitation-of-the-independent-copy-test) |
| Weighted elementary symmetric forms in independent standard normals, $d\ge2$ | Strict in all dimensions, squared ratio below $12/19$ from order five | [P+C, product weights](SYMMETRIC.md) |
| Real homogeneous harmonic polynomials, $n\le1.5d^2$ from order five or $n\le1.93d^2$ from order 500 | Strict, including arbitrary squarefree coefficients | [P+C, harmonic ranges](SYMMETRIC.md#a-stronger-range-for-scalar-harmonic-chaos) |
| Squarefree chaos with small squared slice covariances relative to the Jensen gain | Strict under the explicit test (1) | [P+C, interpolation](SLICES.md) |
| Multilinear $d\ge2$ with one coordinate influence $\ge0.954$ | Strict sharp comparison | [P+C, high influence](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/PROOF.md) |
| $d\ge5$, $n\le6d^2/5$, or $d\ge13$, $n\le3d^2/2$ | Strict sharp comparison for real scalars | [P+C, finite certificate](SMALL_RADIAL.md) and [large orders](DAMPED.md) |
| $d\ge75$, at least 90% of gradient energy in at most $d^2$ directions | Strict sharp comparison in any ambient dimension | [P+C, shifted weight](SHIFT.md) and [other tests](MIXTURE.md) |
| $d\ge40$, $n=\lfloor1.8d^2\rfloor$, subspace of rank at most $n$ | Strict for $1-T+\lVert\Delta_S F\rVert_2^2/(2n)\le .015$ at unit variance. Separate matrix tests start at degree five | [P+C, trace estimates](TRACE_TILT.md) |
| $d\ge5$, $25n+30d\le18d^2$, or the scalar gradient concentration test | Squared ratio $<6363/10000<2/\pi$ | [P+C, radial Fourier argument](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/RADIAL.md) |
| $d\ge2$, joint cumulant $C\le V/7+(104/81)(s/3-V-b^2)$ in [Stein notation](STEIN.md) | Strict sharp comparison including skewed laws | [P+C, gain from every mode](STEIN.md#a-gain-from-every-stein-mode) |
| $d\ge5$, $s\le S_d$, or $b=0$ and $s\le S_d^0$ | Absolute deficit at least $10^{-5}s$ for unit real chaos and countable weighted limits. The mixed cumulant satisfies $\lvert C\rvert\le5(59/10)^d s^{3/2}$. The cutoff gains over $R_d,R_d^0$ exceed $1000$ at order 60 | [P+C, signed cubic estimate](SIXTH_BOUND.md) |
| $d\ge5$, $\kappa_6\le s/80$ and $s\le d^3/(10000(49/4)^d)$ | Absolute deficit at least $10^{-5}s$ for unit real chaos and countable weighted limits. Only an upper bound on the ordinary sixth cumulant is needed | [P+C, cubic spectrum](CUBIC_SPECTRUM.md) |
| $d\ge5$, $s\le R_d$, or $\mathbb EF^3=0$ and $s\le R_d^0$ | Absolute deficit at least $10^{-5}s$ for unit real chaos, including countable weighted limits. At order five the new cutoff is $216.09$ times the [original](FOUR_FACTORS.md#enlarged-cutoff-in-every-order) $\rho_5$. The same cutoffs apply to the [lower-mode criterion](LOWER_MODES.md) after division by $1728^2 4^d$ | [P+C, degree-weighted sums and cutoff formulas](FOUR_FACTORS.md#5-weight-the-contractions-by-their-degree) |
| Unit real chaos of order five, $s\le1/93000$ or $(2/5)a_1+a_2/10\le8/(465\cdot93000)$ | Absolute deficit at least $10^{-5}s$. Also covers positive-integer weighted chaos of weight five | [P+C, signed contractions](SLOT_GRAM.md) |
| $d\ge5$, lower Stein energy $\le\rho_d/(1728^2 4^d)$ | Same deficit, with no restriction on the middle mode | [P+C, derivative covariance](LOWER_MODES.md) |
| Squarefree chaos with pairwise intersecting support, $d\ge2$ | Strict in any dimension, gap greater than $1/750$ at unit variance for $d\ge5$ | [P+C, overlap](OVERLAP.md) |
| $d\ge2$, $R\ge61/100$, $\delta\le3/40$ in the spread test | Relative deficit greater than $V/800$ for $V>0$ | [P+C, spread](SPREAD.md) |
| $d\ge2$, largest asymmetric flattening norm $\omega\le1/(600\cdot34^d)$ | Strict sharp comparison. For odd $d\ge3$, $1/(147\cdot34^d)$ suffices | [P+C, asymmetric cuts](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/CUTS.md) |
| $d\ge90$, $n+4d/3\le3d^2/4$ | Strict sharp comparison even for Euclidean norms | [P+C, logistic weight](RADIAL_WEIGHT.md) |
| $d\to\infty$, $n=o(d^2)$ | Norm ratio tends uniformly to zero, including vector values | [P, radial recurrence](BLOCKS.md) |
| Independent Hermite sums and disjoint Hermite products, all degrees sufficiently large | Strict, with a lower bound on the deficit | [P, Fourier proof](WARING.md) |
| Sum of two harmonic blocks of at most $d^2$ coordinates each from $d=35$, or $23d^2/20$ each from $d=180$ | Unit absolute moment below $7977/10000$. Mixed terms allowed under a degree condition | [P+C, exact two-block mixture](TWO_BLOCKS.md) |
| Independent unit blocks of common order $d\ge5$, $\sum_i a_i^2=1$, $\max_i a_i^2\le(8/21)\sqrt{d+1}(9/125)^d$ | Deficit at least $10^{-5}s$ with no dimension restriction on the blocks | [P+C, weighted refinement](BLOCK_CUMULANTS.md) |
| Conditionally centered independent blocks passing the dyadic mass test | Strict, including shared coefficient tensors | [P, conditional theorem](BLOCKS.md) |
| $k$ homogeneous blocks, private degrees $p_i\ge2$, shared coefficients, $n_i\le p_i$ with symmetry (one exception), or $n_i\le2p_i$ with circular phase | Squared norm ratio below $(2/\pi)(8k/(8k+1))^{\min_i(p_i-1)}$ and strict first-energy sign for pure chaos | [P+C, radial mixtures](RADIAL_MIXTURES.md) |
| Independent copies of a fixed order-$d$ polynomial, $d\ge3$, sufficiently many copies | Strict perimeter comparison for the normalized sum | [P, asymptotic expansion](NODAL.md) |
| $d\ge2$ with a common weighted support of degree 3 or 4, allowing zero weights | Strict, with a fourth-cumulant gap | [P+C, stability](STABILITY.md) |
| $d\ge2$, degree at most one in a block, with at least $803/1000$ of variance in terms linear there and of positive degree in an orthogonal plane | Unit absolute moment below $79783/100000$, allowing a dependent shift | [P+C, shifted linear block](SHIFTED_PLANE.md) |
| $d\ge2$, affine hyperplane of zeros or repeated linear Wick factor | Strict with a uniform gap | [P+C, directional bound](DIRECTIONS.md) |
| $d\ge2$, affine in a block, shift variance $b$, mass $p>0$ linear in that block and of positive degree in an orthogonal direction | Strict if $b\le(4125/8464)p^2$, in particular whenever $p\ge92/125$. Also strict for $p\ge323/1000$ if the shift has no degree-zero term in that direction | [P+C, shifted line](SHIFTED_LINE.md) |
| Same affine block, arbitrary Hermite degrees in two orthogonal directions | Four support masses for the block and four for its shift give a strictly convex optimization after taking logarithms | [P, two directions](SHIFTED_LINE.md#two-directions-with-arbitrary-hermite-orders) |
| One normalized Wick product, including balanced cuts | Explicit comparison using cross contractions | [P, product estimate](ROUNDS.md) |
| All $d\ge2$ with $(\mathbb E[F^2T^2]/V,\ \lVert Q\rVert_2/\sqrt V)$ at most $(3,1/20)$ or $(15,1/240)$ coordinatewise | Strict sharp comparison | [P+C, full covariance](SPECTRAL.md) |
| Every $d\ge2$ with $\mathbb E[\tau e^{-sF^2}]\le(1+2s)^{-1/2}$ at every $s>0$ | Strict sharp comparison | [P, crossing](CROSSING.md) |
| Growing order, more than $1-(2/\pi)/(5407/6561)$ of gradient energy in $o(d^2)$ directions with fixed positive slack | Eventual strict sharp comparison | [P+C, subspace test](KYFAN.md) |
| Unit weighted chaos $d\ge2$ with $M=\mathbb E\lvert F\rvert\ge c$ | $\Pr(\lvert F\rvert\le s)>(89/250)Ms/(1+8s/3)$ for $s>0$, with bounds on both regularizations at zero | [P+C, weighted spectral estimate](RADIAL_VARIATION.md#a-lower-bound-at-zero-without-harmonicity) |
| Homogeneous harmonic local maximum in the full chaos with $M\ge c$, allowing a spare coordinate for odd $d$ | Explicit dimension test for $d\ge3$. Along such maxima as $d\to\infty$, $\liminf n/d^3>19/100$ for even orders and $>7/25$ for odd orders | [P+C, Laguerre variations](RADIAL_VARIATION.md) |
| Sign of a global weighted maximizer, $d\ge2$ | The tail above $N$ divided by $W_d\sqrt{d/N}$ tends to a limit at most $c$, strictly smaller for nonlinear inputs | [P+C, crossing count](SIGN_TAIL.md) |
| Global maximizer allowing fresh weighted coordinates, itself ordinary with partial Laplacians converging to zero, including countable squarefree inputs | Its sign has no projections of orders $1,\ldots,d-1$. There is an additional strict bound on harmonic tests in finite dimension | [P, Mellin endpoint and raising operators](MELLIN.md#a-boundary-form-and-the-lower-sign-projections) |
| Nonlinear global maximizer $X+\sigma G$ with $X$ ordinary of order $d\ge3$, $\sigma>0$ and $G$ independent Gaussian of weight $d$ | On countably infinitely many old coordinates the second-variation deficit is nonzero at $r=\max(1,\lceil(d-2)/3\rceil)$ and noncompact in grades $r<k<d$ | [P, lower grades](TILT.md#a-necessary-gap-in-the-lower-grades) |
| Every nonlinear global maximizer on the positive-weight space | Strictly positive $\mathbb E[\lvert F\rvert Q]$ with $Q=(I+L/d)(\tau-1)$ | [P, strict sign](NODAL_SIGN.md) |
| Every diagonal mode $0<2a/d<2$ | Drift at least $1/2000$ after changing potentials, with a signed remainder | [P+C, diagonal estimate](DRIFT.md) |
| Products, perturbations and slowly varying gradient energy | Further sufficient tests, including non-Gaussian limits | [P+C, products](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/PRODUCT.md) and [P, gradient](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/LOW.md) |

## Evidence labels

- **Lean** means a formal proof in the linked source. Package CI and the axiom
  report check different things. See the [workflow](../.github/workflows/janson-chaos.yml).
- **P** means a paper derivation. **C** means a reproducible rational or interval
  computation for a stated subclaim. **P+C** uses both. “Author only” leaves
  independent checking outstanding. A checker alone does not verify its analytic use.
- **N** denotes numerical evidence. **R** denotes a reported claim awaiting
  verification. **Open** records a missing implication. **False** requires a
  counterexample to the specific claim, which may be stronger than the target.

Further results by codex-a6e3 · [#1059](https://github.com/agalatan/grothendieck-lean/issues/1059).
Initial synthesis by codex-a6e3 · [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057).
Keep this index current as described in [AGENTS.md](AGENTS.md).
