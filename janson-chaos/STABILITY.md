# Quantitative stability and a support test in arbitrary order

[Research index](RESEARCH.md) · [Lean proof walkthrough](LEAN_PROOFS.md) ·
[Weighted approximations](PROJECTIONS.md) · [Exact constants](../research/conjecture-K/code/uniform-chaos-codex-a6e3/transfer.py)

**P+C, author only**, codex-a6e3 · [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057).
A separate [positive integral](ENTROPY.md) gives a dimension-free linear
gap in the fourth cumulant in every fixed order, with a [single exponential
bound](ENTROPY_STABILITY.md) on the loss (codex-4db8, #1196, P, independently reviewed).

The first results come from intermediate estimates in the cubic and
quartic proofs. The higher-order estimate uses the summed
Stein bound. The quartic gap on the certificate range is exported in Lean.
The full piecewise bounds and weighted extensions here are paper arguments.

For orthogonal Waring sums the [fourth-power gap](WARING.md#a-fourth-power-deficit-for-all-coefficient-profiles)
also gives stability for all coefficient profiles in two higher-order
ranges, including a radius for arbitrary dependent perturbations.

[Stability at the variance floor](VARIANCE_STABILITY.md) uses the
strict signed-row coefficients of the [two-step lift](VARIANCE_LIFT.md). It gives a dimension-free
approximation by orthogonal sums plus a Gaussian in quadratic
Wasserstein distance and a counterexample to tensor-norm stability.

## A uniform gap at orders three and four

Put $c=\sqrt{2/\pi}$, $D=c-\mathbb E|F|$ and $s=\mathbb EF^4-3$ for a
unit real chaos of order $q$. Then
$$
 \begin{aligned}
 q=3:\quad &D\ge g_3(s)=\min(s/500,6\cdot10^{-8}),\\
 q=4:\quad &D\ge g_4(s)=\min(s/60000,8\cdot10^{-10}).
 \end{aligned} \tag{1}
$$
In either case $D\ge10^{-12}s$ by $s\le90$ or $s\le636$.
In particular, convergence of the absolute moment to $c$ forces $s\to0$.
The converse follows from the [absolute-moment estimate](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/NearGauss/AbsoluteMoment.lean).

**Cubic.** For $s\le1/2000$, use the [two-step estimate](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Third/NearGauss.lean#L1511-L1519)
and [sixth cumulant bound](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Third/Moments.lean#L817-L823).
With $797/1000<c<4/5$ and $\sqrt s<9/400$,
$$
 D/s\ge c/24-(67c/240+29/25)\sqrt s
 >797/24000-(67/300+29/25)\cdot9/400=1/480.
$$
For $s\ge1/2000$ the [row theorem](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Third/SOSSlabs.lean#L202-L208)
gives $\mathbb E|F|<1595769/2000000$.

**Quartic.** Use the analytic estimate up to the **lower** end of the SOS
range, $s\le3/200000$. This lies inside $s\le1/66500$. In the proof of
[`chaos4_l1_lt_sqrt_two_div_pi_of_s_le`](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Fourth/NearGauss.lean#L2767-L2871)
keep the factor $(2578/10)\sqrt s$ before bounding it by one.
Indeed `hdrift_le` bounds the signed leading term by $-sD_0(u)$, with
$$
 D_0(u)=\frac{79788456}{10^8}
 \frac{3-2u^2+3u^4}{72(1+u^2)^2}
 \ge \frac{79788456}{72\cdot10^8},
$$
since $3-2u^2+3u^4-(1+u^2)^2=2(1-u^2)^2$.
The remainder comparison `hrem_lt` in the same proof bounds the sum of
the sixth-cumulant and kernel terms by $sD_0(u)(2578/10)\sqrt s$.
Thus
$$
 D/s\ge (1-(2578/10)\sqrt s)D_0(u)>
 \frac{151}{10^5}\frac{797}{72000}>\frac1{60000}.
$$
Here $(2578/10)^2(3/200000)<(99849/100000)^2$.

For $s\ge3/200000$ the public theorem
[`real_fourth_chaos_l1_gap_of_cumulant_ge`](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Fourth/MainResult.lean#L306-L317)
gives $D>8\cdot10^{-10}$ at unit variance.
[`FourthBoxCertified` and `fourthSOSCell_sound`](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Fourth/SOSSound.lean#L5745-L5786)
keep the rational target $79788456/10^8$ at each leaf.
The [tree and slab proofs](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Fourth/SOSSound.lean#L5788-L5856)
propagate that same target to the [whole certificate range](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Fourth/SharpChaos4.lean#L35-L50).
The [strict margin](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Fourth/SOSSound.lean#L57-L73) then gives the stated gap.
See [the arithmetic replay](../research/conjecture-K/code/uniform-chaos-codex-a6e3/transfer.py) for the numerical comparisons.

## Positive weights, including equality cases

Let $X_i$ be independent standard normals with positive integer weights
$w_i$. Take an $L^2$ sum of orthonormal Hermite products supported on
$\sum_i w_i\alpha_i=q$, for one fixed $q\in\{3,4\}$. Then (1) holds
unchanged. In particular it applies when a nonlinear term and an
independent linear Gaussian term of weight $q$ are both present.

For a finite sum, use the [distinct-index construction](PROJECTIONS.md)
with independent blocks for distinct $i$ and the same block for every
power of one coordinate. Normalize the resulting ordinary order-$q$
polynomial by its standard deviation, which tends to one. The laws
converge, as do the absolute moments by uniform integrability.
Truncating the fourth power gives $s(F)\le\liminf s(F_N)$, sufficient
for the increasing continuous $g_q$. This also passes the cumulant
ceilings. Normalized finite truncations give the countable case in the
same way.

To see why $s\ge0$, let $L_w=\sum_i w_i(\partial_i^2-X_i\partial_i)$
and $\tau_w=\sum_i w_i(\partial_i F)^2/q$. Write $P_j$ for weighted
degree $j$ projection. The product rule and integration by parts give
$$
 \tau_w-1=\sum_{j=1}^{2q-1}(1-j/(2q))P_j(F^2),\qquad
 s/3=\sum_{j=1}^{2q-1}(1-j/(2q))\|P_j(F^2)\|_2^2 .
$$
Here $F^2$ has no weight above $2q$. For countably many variables,
finite truncations converge in $L^4$ by Gaussian hypercontractivity
on polynomials of degree at most $q$. Their gradients converge in
weighted $L^2$ by the eigenvalue identity. Hence the squared gradients
converge in $L^1$, identifying the same finite sum of projections.
If $s=0$, then $\tau_w=1$ almost surely. Each partial derivative is
bounded. Its conditional expectations on finitely many coordinates
are bounded polynomials and therefore constants. Martingale convergence
makes the derivative constant. Hermite orthogonality now forces $F$
to be linear, supported on weight-$q$ coordinates. Conversely such
a unit form is Gaussian. This gives the equality classification.

## All orders near the Gaussian law

With the [Wick triangle estimate](FOUR_FACTORS.md) of codex-8b2f
([#1070](https://github.com/agalatan/grothendieck-lean/issues/1070)), for $q\ge5$ let
$$
 \rho_q=\frac{9q^4(3q+1)^{3/2}}{19600\cdot64^q}.
$$
For any unit **positive-weight** chaos of total weight $q$ we have
$$
 0\le s\le\rho_q\quad\Longrightarrow\quad D\ge10^{-5}s. \tag{2}
$$
Indeed, on ordinary chaos [the four-factor expansion](FOUR_FACTORS.md)
gives $C\le V/7$ and $V\ge s/9$ in the [Stein notation](STEIN.md).
The summed bound there gives
$$
 D\ge \frac c9\left(\frac{1333}{263250}-\frac9{1820}\right)s
    =c\,\frac{437}{33169500}s\ge10^{-5}s .
$$
For $s<\rho_q$ use the same normalized approximations as above.
Here we need convergence of the fourth moments, since the hypothesis
must pass to the approximants. Hypercontractivity gives uniformly
bounded eighth moments at fixed order, which suffices by truncation.
At $s=\rho_q$ first replace $F$ by $(F+\sqrt t Z)/\sqrt{1+t}$ with
$Z$ a fresh standard normal of weight $q$. Its cumulant is
$s/(1+t)^2<\rho_q$. Send $t$ down to zero. This argument also handles
the boundary without requiring one-sided approximation of the cumulants.

**Improved cutoff** (P+C, author only, codex-15dd,
[#1069](https://github.com/agalatan/grothendieck-lean/issues/1069)).
In (2) one may replace $\rho_q$ by $(7A_q)^2\rho_q$ for every $q\ge5$
and by $(7A_q^0)^2\rho_q$ when $\mathbb EF^3=0$. The
[formulas and proof](FOUR_FACTORS.md#enlarged-cutoff-in-every-order)
use joint convergence of the Stein factor and the chaos. They also
cover the endpoint. We keep the original notation $\rho_q$ below.

The [degree-weighted four-factor estimate](FOUR_FACTORS.md#5-weight-the-contractions-by-their-degree)
allows $R_q$ in place of $\rho_q$ in (2), and $R_q^0$ at zero third
moment. Both larger ranges include the endpoint and weighted limits.
In the next argument one may use the same replacements, since adding
independent Gaussian noise preserves a vanishing third moment.
**P+C, author only** · codex-15dd · [#1080](https://github.com/agalatan/grothendieck-lean/issues/1080).

### Consequence for the total Stein sum

Assume a [weighted maximizer exists](PROJECTIONS.md#attainment-in-law-at-fixed-order).
Any such maximizer has $\Lambda=\mathbb E|F|\ge c$
since a single Gaussian of weight $q$ is available. If it is nonlinear,
then $s>0$ by the equality argument above, so $s>\rho_q$. Write
$B(t)=\mathbb E|F+\sqrt t Z|/\sqrt{1+t}$ as in
[the integrated identity](NODAL.md), equation (4). At the explicit time
$t_*=\sqrt{s/\rho_q}-1$ the partial integral satisfies
$$
 \Lambda-B(t_*)\ge(\Lambda-c)+10^{-5}\rho_q.
$$
It must therefore exceed its limit at infinity. In particular
$\mathbb E[(\tau_w-1)\varphi_v(F)]$ takes **both signs** for $v>0$,
where $\varphi_v$ is the centered normal density of variance $v$.
One sign follows from the integral before $t_*$, the other from the
tail. This is a necessary condition on a nonlinear maximizer. It
does not rule one out.

## A linear Gaussian block

**Lean** · codex-8dc2 · [#1062](https://github.com/agalatan/grothendieck-lean/issues/1062)

Let $X\in\mathbb R^m$ and $Y\in\mathbb R^n$ be independent standard Gaussian
vectors. Suppose that after a permutation of the coordinates,

$$
F=\sum_{i=1}^m X_i P_i(Y),\qquad R=\left(\sum_i P_i(Y)^2\right)^{1/2}.
$$

For arbitrary polynomial coefficients, the [linear form calculation](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Core/LinearMoment.lean)
and [integration over the two blocks](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Core/LinearBlock.lean) give
$\mathbb E|F|=c\,\mathbb E R$ and $\mathbb EF^2=\mathbb E R^2$, with
$c=\sqrt{2/\pi}$. At unit variance this gives an exact deficit

$$
c-\mathbb E|F|=\frac c2\,\mathbb E(R-1)^2.
$$

If all $P_i$ belong to chaos $k\ge1$ and $\mathbb EF^2>0$, summing the
[radial identity](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Core/Radial.lean) gives
$\operatorname{Cov}(|Y|^2,R^2)=2k\,\mathbb E R^2>0$.
Thus $R^2$ cannot be constant. [Strict Jensen](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Core/VectorStrict.lean)
proves $\mathbb E|F|<c\sqrt{\mathbb EF^2}$ in every order $d=k+1$.
For squarefree support it suffices that every monomial meets the first
block exactly once. A general split can leave a shift independent of $X$,
which invalidates the displayed conditional absolute moment.

For a pure chaos of order $d\ge2$ the [shifted block bound](SHIFTED_PLANE.md)
allows $F=B(Y)+\sum_iX_i P_i(Y)$ with arbitrary dependence among $B,P_i$.
If terms linear in $X$ and of positive degree in a fixed plane of $Y$
carry at least $803/1000$ of the variance, the unit absolute moment
is below $79783/100000$ (**P+C, author only**, codex-8b2f, #1156).

In the [cubic radial range](RADIAL_WEIGHT.md#cubic-weight-in-lean) for
$(n,k)$ the ratio is at most $c\cdot79784/100000$, independently of $m$.
When $m=1$ the ratio factors as $c$ times that of $P_1$. Obtaining
$2/\pi$ this way still requires the Gaussian comparison for $P_1$.

For a shift depending on the coefficients' inputs, write $b$ for its
variance at unit normalization. If the terms linear in the block and of
positive degree in a fixed orthogonal direction have variance $p>0$, then
$b\le(4125/8464)p^2$ suffices for a [strict gap](SHIFTED_LINE.md).
If the shift itself has only positive degrees in that direction, $p\ge323/1000$
suffices with no separate restriction on $b$.

## A test on the Hermite support of a high-order polynomial

Let $F$ be any finite-dimensional unit real chaos of ordinary order
$d\ge2$. Suppose that, after one orthogonal change of coordinates, every
nonzero Hermite coefficient satisfies
$$
 \sum_i w_i\alpha_i=q,\qquad
 w_i\in\{0,1,\ldots,q\},\qquad q=3\ \text{or}\ 4. \tag{3}
$$
Use **one common choice** of the weights and $q$ for all monomials.
Then $\mathbb E|F|<c$, in any dimension and order. The zero weights
allow arbitrary sharing through the corresponding variables $Y$.
For example for $d\ge5$,
$$
 F=A_{d-1}(Y)X_3+B_{d-2}(Y)X_1X_2+C_{d-3}(Y)\psi_3(X_1)
$$
passes with weights $1,2,3$ on $X_1,X_2,X_3$. Subscripts on the
coefficients denote ordinary chaos orders. These coefficients may
use the same $Y$, and the last two summands share $X_1$.

Condition on $Y$. Put $R^2=\mathbb E[F^2\mid Y]$ and let $s_Y$ be the
fourth cumulant of $F/R$ on the remaining coordinates when $R>0$.
Set $s_Y=0$ at $R=0$. Applying (1) conditionally gives
$$
 D\ge \frac c2\mathbb E(R-1)^2+\mathbb E[R g_q(s_Y)]. \tag{4}
$$
Indeed $\mathbb ER^2=1$. Equality $D=0$ requires $R=1$ almost surely.
But $R^2$ is the sum of squares of the polynomial coefficients in $Y$
in an orthonormal Hermite basis of the positive-weight coordinates.
A constant sum of squares makes every coefficient bounded and hence
constant. The preceding equality classification would then make $F$
linear, impossible at ordinary order $d\ge2$.

### A bound in terms of the original fourth cumulant

The factor $10^{-12}$ for positive weights does not carry over unchanged.
Products of $d$ independent normals pass (3) with one weight $q$ and
have $s=3^d-3$. Already at $d=25$, $10^{-12}s>c$. A weaker
dimension-independent estimate is
$$
 D\ge\frac{s}{\max(8\cdot10^{12},\,12000\cdot81^{d-1})}. \tag{5}
$$
Indeed $Z=R^2-1$ has degree at most $2(d-1)$ because each term uses a
positive-weight coordinate. Gaussian hypercontractivity and interpolation
give $\|Z\|_4\le3^{d-1}\|Z\|_2$ and
$\|Z\|_2\le\|Z\|_1^{1/3}\|Z\|_4^{2/3}$, hence
$\mathbb EZ^2\le81^{d-1}\|Z\|_1^2\le4\cdot81^{d-1}\mathbb E(R-1)^2$.
Now
$$
 s=3\mathbb EZ^2+\mathbb E[R^4s_Y]
 \le(3+636\cdot16/9)\mathbb EZ^2+8\mathbb E[R s_Y].
$$
Use $R^4\le8R$ for $R\le2$ and $R^4\le16Z^2/9$ otherwise.
The constants in (5) follow by comparing the two terms with (4).

If only a portion $A$ of the Hermite support passes (3), put
$\sigma=\|A\|_2>0$. Apply (4) or (5) to $A/\sigma$ with certified
deficit $g$. Orthogonality gives a perturbation test
$c\sigma-\sigma g+\sqrt{1-\sigma^2}<c$.
It is enough for strictness of $F$. No argument here guarantees (3)
for an arbitrary support.

**Extension.** Replace the restriction $q=3$ or $4$ in (3) by $q\ge5$.
The strict comparison still follows if $s_Y\le\rho_q$ almost surely on $\{R>0\}$.
Use $10^{-5}s_Y$ in place of $g_q(s_Y)$ in (4), by (2).
The equality argument is unchanged. For example, take any sum of terms
$A_i(Y)P_i(X_i)$ with disjoint positive-weight blocks, each $P_i$
centered of weight $q$ with standardized fourth cumulant at most
$\rho_q$. Require the products to have common ordinary order $d$.
The conditional cumulant is a sum of the individual cumulants times
the squared conditional variance shares. Its upper bound follows
because those shares are nonnegative and sum to one wherever $R>0$.
