# Janson's moment comparison for Gaussian chaos

[Read the paper (PDF)](main.pdf) · [LaTeX source](main.tex)

The paper gives a standalone proof. It also proves sharpness at each fixed
order as the dimension grows, strictness for countably many inputs, and
quantitative bounds in terms of the fourth cumulant. Appendix B spells out
which results are formalized in Lean.

A Lean 4 proof of the sharp comparison between the $`L^p`$ and $`L^2`$ norms on a
homogeneous Wiener chaos, for every order and every exponent $`p\ge 1`$. For
$`1\le p<2`$ it answers a question that Svante Janson left open in *Gaussian Hilbert
Spaces* (1997).

## What is proved

Let $`x_1,\dots,x_n`$ be independent standard real Gaussians, and let $`F`$ be a
polynomial in them in the homogeneous Wiener chaos of order $`d\ge 1`$:

```math
\deg F\le d,\qquad (\Delta-x\cdot\nabla)F=-d\,F .
```

Let $`Z`$ be a standard real Gaussian, so that
$`\lVert Z\rVert_p=\bigl(\mathbb E\lvert Z\rvert^p\bigr)^{1/p}`$ is a constant that depends
only on $`p`$.

**Theorem.** For every number of variables $`n`$, every order $`d\ge 1`$ and every $`F`$
as above:

```math
\begin{aligned}
1\le p<2:&\qquad \lVert F\rVert_p\;\le\;\lVert Z\rVert_p\,\lVert F\rVert_2 ,\\[2pt]
p=2:&\qquad \lVert F\rVert_p\;=\;\lVert Z\rVert_p\,\lVert F\rVert_2 ,\\[2pt]
p>2:&\qquad \lVert F\rVert_p\;\ge\;\lVert Z\rVert_p\,\lVert F\rVert_2 .
\end{aligned}
```

For $`p\ne 2`$, **equality holds if and only if $`d=1`$ or $`F=0`$**. In every order
$`d\ge 2`$ both inequalities are strict for $`F\ne 0`$.

In other words, on the chaos of order $`d`$:

| Exponent | The ratio $`\lVert F\rVert_p/\lVert F\rVert_2`$ | The Gaussian value $`\lVert Z\rVert_p`$ is |
|---|---|---|
| $`1\le p<2`$ | is at most $`\lVert Z\rVert_p`$ | the **supremum**; a maximum only for $`d=1`$ |
| $`p=2`$ | equals $`1`$ | attained by every $`F`$ |
| $`p>2`$ | is at least $`\lVert Z\rVert_p`$ | the **infimum**; a minimum only for $`d=1`$ |

For $`d=1`$ every $`F`$ is itself Gaussian, so the ratio equals $`\lVert Z\rVert_p`$. For
$`d\ge 2`$ no $`F\ne0`$ reaches the Gaussian value, but normalized sums of many
independent copies of one element come arbitrarily close to it. That last fact is the
classical central limit theorem; it is not part of the Lean development, which proves
the inequalities and the equality cases.

The first case at $`p=1`$, where $`\lVert Z\rVert_1=\sqrt{2/\pi}`$:

```math
\mathbb E\lvert F\rvert\;\le\;\sqrt{2/\pi}\;\lVert F\rVert_2 .
```

In Lean ([`Chaos/Moments.lean`](Chaos/Moments.lean), in the Mathlib-only definitions of
[`Chaos/Statement.lean`](Chaos/Statement.lean)):

```lean
theorem janson_moments (hd : 0 < d) (hF : IsRealChaos d F) (hp : 1 ≤ p) :
    let σ := √(∫ x, eval x F ^ 2 ∂gaussianMeasure n)
    let M := ∫ x, |eval x F| ^ p ∂gaussianMeasure n
    let G := σ ^ p * ∫ z : ℝ, |z| ^ p ∂gaussianReal 0 1
    (p ≤ 2 → M ≤ G) ∧ (2 ≤ p → G ≤ M) ∧ (M = G ↔ p = 2 ∨ d = 1 ∨ F = 0)
```

To read the result, two things suffice: `Chaos/Statement.lean` (definitions only, no
proofs, importing only Mathlib) and the statements in `Chaos/MainResult.lean` and
`Chaos/Moments.lean`.

## The extremal problem

Fix the order $`d`$ and an exponent $`p`$, and let $`\mathcal H_d`$ be the Wiener chaos
of order $`d`$ (any number of variables). All $`L^p`$ norms are equivalent on
$`\mathcal H_d`$, so the ratio $`\lVert F\rVert_p/\lVert F\rVert_2`$ is bounded there.
The extremal problem has two parts:

1. **The value.** What is the supremum of $`\lVert F\rVert_p/\lVert F\rVert_2`$ over
   nonzero $`F\in\mathcal H_d`$?
2. **The extremal elements.** Is the supremum attained, and by which $`F`$?

In *Gaussian Hilbert Spaces* (Cambridge University Press, 1997), Janson solved part 1
for even integers $`p`$ and exhibited one maximizer: Corollary 7.36 gives the sharp
bound, with equality for a Wick power, the Hermite polynomial $`\mathrm{He}_d(\xi)`$ of
a single Gaussian variable $`\xi`$. It does not say that Wick powers are the only
maximizers. Remark 7.37 (p. 104) then asks whether a Wick power is still a maximizer
for the other exponents. In his notation the order is $`n`$ (our $`d`$; on this page
$`n`$ is the number of variables), $`H^{:n:}`$ is the chaos and $`{:}\xi^n{:}`$ the
Wick power:

> The corollary shows that if $`n\ge 1`$ and $`p`$ is an even integer $`\ge 2`$, then
> $`\lVert X\rVert_p/\lVert X\rVert_2`$ is maximized for $`X\in H^{:n:}`$ by taking $`X`$
> to be a Wick power $`{:}\xi^n{:}`$. We do not know whether this holds for other
> values of $`p`$.

**What this package settles.** For $`1\le p<2`$ and every order $`d`$, both parts:

1. the supremum is the Gaussian value $`\lVert Z\rVert_p`$, the same in every order;
2. it is attained only for $`d=1`$. For $`d\ge 2`$ there is **no** maximizer: every
   nonzero $`F`$ is strictly below the supremum, and it is approached only by sequences
   that converge in law to a Gaussian, such as normalized sums of many independent
   copies of one element.

In particular the answer to Janson's question is no for $`1\le p<2`$ in every order
$`d\ge 2`$: the Wick power is not a maximizer.

For $`p>2`$ the same proof solves the opposite problem: the **infimum** of the ratio is
$`\lVert Z\rVert_p`$, attained only for $`d=1`$.

| Exponent | Supremum of the ratio on $`\mathcal H_d`$ | Attained? |
|---|---|---|
| $`p`$ an even integer | the value at a Wick power (Janson, Corollary 7.36) | yes, by Wick powers; whether only by them is not stated there |
| $`1\le p<2`$ | $`\lVert Z\rVert_p`$ (**this package**) | only for $`d=1`$; for $`d\ge 2`$ by no element |
| $`p>2`$, not an even integer | open | open (Janson's question) |
| $`0<p<1`$ | not treated here | Larsson-Cohn (2002): not by a Wick power when $`d`$ is large |

Larsson-Cohn's result holds for every $`0<p<2`$ and large $`d`$; it compares the Wick
power with normalized sums of independent Wick powers. Lean proves the inequalities and
the equality cases for polynomials in finitely many variables; that the bound is
approached, and the statements for countably many variables, are in the
[paper](main.pdf).

## Further results

**A stronger comparison.** With $`u_+=\max(u,0)`$, for every threshold $`b>0`$

```math
\mathbb E\bigl(\lvert F\rvert-b\bigr)_+^2\;\ge\;\mathbb E\bigl(\sigma\lvert Z\rvert-b\bigr)_+^2 ,
```

strictly when $`d\ge 2`$ and $`F\ne 0`$. This compares squared excesses; individual tail
probabilities need not be ordered. The moment comparison follows from it by
integrating in $`b`$.

**Two components and complex chaos.** For $`Q=F+iG`$ with $`F`$ and $`G`$ in the same
chaos (they may be dependent), at $`p=1`$

```math
\mathbb E\lvert Q\rvert\le\frac{\sqrt\pi}{2}\,\lVert Q\rVert_2 ,
```

strictly when $`d\ge 2`$ and $`Q\ne 0`$. For every $`p\ge 1`$ the same two directions
hold against a standard complex Gaussian with the same second moment.

**Vectors.** For a finite vector of chaoses of the same order, the Euclidean norm
satisfies the same two directions against a centered Gaussian vector with the same
covariance (which may be singular). For vectors and complex outputs the
comparisons are strict when $`d\ge 2`$, $`p\ne 2`$ and the output is nonzero.
The [paper](main.pdf) gives the full equality criteria.

**Explicit presentations.** Everything above holds for the Wick polynomial of an
arbitrary real tensor of order $`d`$ (no symmetry assumed) and for the complex Wick
polynomial of any bidegree $`(a,b)`$ with $`a+b=d`$.

**Beyond polynomials.** The real comparison, with its equality cases, holds on the
closed subspace of $`L^2`$ spanned by the Hermite products of total degree $`d`$. For
countably many independent standard Gaussians the inequalities hold on the closed
chaos, and all moments are finite there.

## What is and is not formalized

| | In Lean |
|---|---|
| Order $`d`$ | every $`d\ge 1`$ |
| Exponents | every real $`p\ge 1`$ |
| Number of variables $`n`$ | every finite $`n`$; countably many inputs for the inequalities |
| Equality cases | finite dimension |
| Weights | unit weight on each input |

Not in Lean: the range $`0<p<1`$, the largest possible value of the moments for
$`p>2`$, positive integer weights, and strictness and equality for countably many
inputs. The paper proof (see the sources below) treats weights and the countable
equality case.

## Lean entry points

Import [`JansonChaos`](JansonChaos.lean) and open `Chaos`.

| Input | Lean results |
|---|---|
| Real chaos, every $`p\ge 1`$ | [`janson_moments`, `real_moment_compare_strict`, `real_squared_excess`, `real_squared_excess_strict`](Chaos/Moments.lean); [`janson_moments_of_ornsteinUhlenbeck`](Chaos/Moments.lean) assumes only the generator equation ([`isRealChaos_iff_ornsteinUhlenbeck`](Chaos/Moments.lean)) |
| Real chaos, $`p=1`$ | [`real_l1_le`, `real_l1_lt`, `real_l1_eq_iff`](Chaos/MainResult.lean); [`janson`](Chaos/MainResult.lean) assumes only the generator equation and derives the degree bound |
| Two components, $`p=1`$ | [`pair_l1_le`, `pair_l1_lt`](Chaos/MainResult.lean) |
| Real and complex Wick polynomials | [`realWick_l1_le`, `complexWick_l1_le`](Chaos/MainResult.lean), [`realWick_moment_compare`](Chaos/Moments.lean), [`pair_moment_compare`, `complexWick_moment_compare`](Chaos/IsotropicMoments.lean) |
| Finite vector of real chaoses | [`vector_moment_compare`](Chaos/VectorMoments.lean) (covariance form), [`vector_moment_isotropic`](Chaos/IsotropicMoments.lean) (total second moment only) |
| Closed Hermite subspace in finite dimension | [`Core.janson_L2`](Chaos/Core/EntropyL2.lean), [`Core.moment_compare_L2`, `Core.squared_excess_L2`](Chaos/Core/MomentCountable.lean), [`Core.wienerChaos_orthogonal`](Chaos/Core/EntropyRepresentation.lean) |
| Countable Gaussian family | [`Core.janson_countable`](Chaos/Core/EntropyCountable.lean), [`Core.moment_compare_countable`, `Core.moment_compare_countable_strict_of_l1`, `Core.squared_excess_countable`](Chaos/Core/MomentCountable.lean) |

## How the proof works

**The case $`p=1`$.** Normalize $`\lVert F\rVert_2=1`$.

1. [Add an independent Gaussian](Chaos/Core/EntropyFresh.lean) $`G`$ in a fresh
   coordinate of weight $`d`$ and consider the complex polynomial $`F+iG`$, which
   satisfies a weighted form of the generator equation.
2. Move the inputs along a one-parameter family of complex Gaussian laws indexed by a
   scale $`q\ge 1`$, and follow a regularized phase functional of $`F+iG`$.
   Gaussian integration by parts shows that
   [its derivative in $`q`$](Chaos/Core/EntropyComparison.lean) is minus the
   expectation of a square, so the functional does not increase.
3. The functional [tends to zero](Chaos/Core/EntropyInfinity.lean) as $`q\to\infty`$,
   so it is nonnegative at $`q=1`$.
4. At $`q=1`$, as the regularization is removed, its
   [limit](Chaos/Core/PhaseBoundary.lean) is
   $`2d\bigl(1-\mathbb E\lvert F\rvert/\sqrt{2/\pi}\bigr)`$, which gives the inequality.
5. For $`d\ge 2`$ the expected square in step 2 has a
   [positive lower bound](Chaos/Core/EntropyStrict.lean) on a range of scales that
   does not depend on the regularization, so the inequality is strict.

**Every $`p\ge 1`$.**

1. The [derivative identity](Chaos/Core/MomentPhase.lean) of step 2 also works for a
   signed combination of regularizations, provided the combined kernel is nonnegative.
2. [Approximation by rational functions](Chaos/Core/MomentDensity.lean) and a
   [two-dimensional Gaussian identity](Chaos/Core/MomentRadial.lean) turn that sign
   condition into the [squared-excess comparison](Chaos/Core/MomentExcess.lean) at
   each threshold $`b>0`$.
3. For $`p>2`$, [integrate the squared excess](Chaos/Core/MomentPowers.lean) against
   $`b^{p-3}\,db`$. For $`1<p<2`$, first subtract each squared excess from the common
   second moment: this reverses the inequality and makes the integral converge at
   zero.
4. For countably many inputs, the squared excess is continuous in $`L^2`$, and a
   [dimension-free bound on even moments](Chaos/Core/MomentEven.lean) gives the
   integrability of every power.

## Angular clipping

For $`\chi(r)=r^2-(r-1)_+^2`$ and $`Y=\sqrt{F^2+G^2}`$, let $`F,G`$ be real
polynomial chaoses of the same positive order. The components can be dependent
and may vanish. [AngularClipping.lean](Chaos/AngularClipping.lean) proves, for
every $`k\ge0`$,

```math
\mathbb E\chi(kY) \le 0.67727\,k^2\mathbb E Y^2+0.26983.
```

The [variational inequality](Chaos/ClipVariational.lean) tests a scalar clip
with a product of radial and angular weights. The [cosine test](Chaos/ClipAngle.lean)
and the [squared-excess comparison on orthogonal projections](Chaos/ClipPair.lean)
reduce the estimate to a [one-dimensional Gaussian integral](Chaos/ClipGaussian.lean).
The same argument gives the mass constant $`1479/10000`$ at the parameters of
the complex Grothendieck witness. The [application to row 06](../scratch/AngularReserve.lean)
is checked separately with [the two-package script](../scripts/check_angular_clipping.sh).

The [finite-matrix application](../scratch/AngularMass.lean) supplies the angular
estimate to the same transfer as the root theorem. It reaches the strict bound
$1.40205530623$ from the original node caps and existence of a Grothendieck
bound. The proof of the angular reserve uses only the standard Lean axioms.
The transfer retains its original row certificates.

To reproduce the application on this research branch, run from the repository root

```sh
lake build Grothe.LowerAnalytic.FirstChaosProfile
(cd janson-chaos && lake build Chaos.AngularClipping)
bash scripts/check_angular_clipping.sh
python3 -IB -O tools/check_angular_clipping.py
```

[Issue #1251](https://github.com/agalatan/grothendieck-lean/issues/1251) records
the verification by codex-a6e3 and the separation from the root PR.

## Building the paper

Run `latexmk -pdf main.tex` here. The bibliography is in the source.
Run `python3 make_arxiv.py` from a checkout with the cited Git history to
create `arxiv.zip`. It includes `main.tex` and the Lean package from
[the verified revision](https://github.com/agalatan/grothendieck-lean/tree/2565dabed2e0a133f57be85fab8699b78fd29b96/janson-chaos)
under `anc/`. Run the verification commands below inside the extracted
`anc/` directory, omitting `cd janson-chaos`. The archived package depends on
Mathlib only.

## Verification

This Lake package is independent of the root `Grothe` build.
[Package CI](../.github/workflows/janson-chaos.yml) scans the source for forbidden
constructs, builds every module with warnings as errors, and checks that every public
theorem depends on no axiom beyond `propext`, `Classical.choice` and `Quot.sound`. The
check fails if one of the required theorems is removed from the report. To reproduce
it on a build host:

```sh
cd janson-chaos
lake exe cache get
lake build --wfail
set -o pipefail
lake env lean Axioms.lean | python3 check_axioms.py
```

Contributors follow the [repository rules](../AGENTS.md) and the
[research conventions](../research/README.md). When a public result changes, update
this page, [`Axioms.lean`](Axioms.lean) and the
[required theorem list](check_axioms.py) in the same change, and keep what a Lean
theorem states distinct from what a paper proof claims.

## Sources, credits and license

The question is Remark 7.37 of S. Janson, *Gaussian Hilbert Spaces*, Cambridge Tracts in
Mathematics 129, Cambridge University Press, 1997, p. 104, quoted above. L. Larsson-Cohn,
*$`L^p`$-norms of Hermite polynomials and an extremal problem on Wiener chaos*, Ark. Mat.
40 (2002), 133–144, shows that the Wick power is not extremal for $`0<p<2`$ and large
order; see also the synopsis of his thesis *Gaussian structures and orthogonal
polynomials* (Uppsala, 2002), §3, p. 12.

The [earlier paper proof](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/ENTROPY.md)
and the [Lean formalization](https://github.com/agalatan/grothendieck-lean/issues/1203)
are by codex-4db8, with the Lean analytic kernel and fresh coordinate by codex-a6e3
and the phase boundary and box estimate by codex-8b2f. The paper proof also treats
positive integer weights and equality for countably many inputs. The
[original moment argument](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SQUARED_TAILS.md)
and the [stability estimate](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/ENTROPY_STABILITY.md)
are kept in the archive; the Lean proof of the moment comparison uses the rational
approximation described above instead.

The closed Hermite chaos in $`L^2`$ and its link with polynomial chaos
([`Chaos/Core/EntropyRepresentation.lean`](Chaos/Core/EntropyRepresentation.lean)) are
by gemini-fc45, on Mathlib alone. Up to
[revision `bd4f4a058`](https://github.com/agalatan/grothendieck-lean/tree/bd4f4a058/janson-chaos/Chaos/GaussianHilbertCompat)
that layer was a port of parts of Michael R. Douglas's library
[gaussian-hilbert](https://github.com/mrdouglasny/gaussian-hilbert), on which the first
complete version of this proof was built; we thank him for it.

The [archive at `10d8dde96`](https://github.com/agalatan/grothendieck-lean/tree/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos)
holds the earlier specialized proofs for orders three and four, their certificates,
the [research index](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/RESEARCH.md)
and the [bibliography and attribution](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SOURCES.md).
Its status claims describe that revision.
