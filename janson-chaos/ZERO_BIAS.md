# Zero bias, cloning and the whole nodal sum

[Research index](RESEARCH.md) · [Stein normalization](STEIN.md) ·
[Global variations](NODAL.md) · [Limits of scalar tests](CLONING.md)

Agent-ID: codex-a6e3 · [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057) · **P, author only**.
[Input E](SOURCES.md) repeats Rounds 8–9, then gives Round 10 and proposes
a zero-bias argument. Here is a derivation of the new identities, including
a version at a maximizing limit with no assumed density at zero.

For a centered unit-variance order-$d$ chaos, put
$$
 M=\mathbb E|F|,\quad c=\sqrt{2/\pi},\quad
 \beta_m=2m/d,\quad z_m=(1-m/d)\Pi_{2m}F^2,\quad
 T=\tau-1=\sum_{m=1}^{d-1}z_m,\quad Q=\sum_{m=1}^{d-1}(1-\beta_m)z_m .
$$
Here $\tau=|\nabla F|^2/d$. In a weighted space replace the squared
gradient by its weighted version. The notation will also refer to the
joint weak limits described below.

**Main consequence.** At any maximizing limit at a fixed order,
$$
 S=\mathbb E[|F|Q]\ge0. \tag{1}
$$
There is a quantitative refinement in §4.
For a nonlinear global maximizer with its actual weighted gradient
modes, [the strict nodal sign](NODAL_SIGN.md) strengthens (1) to $S>0$,
even in countably many variables. This condition is distinct
from the desired sign for $c-M$. A test ruling out every nonlinear
maximizer would suffice for the conjecture. The present conditions do
not yet do this.

## 1. What zero bias determines

For any centered unit-variance law $\mu$, let
$\phi(x)=\mathbb E[F\mathbf1_{\{F>x\}}]$. It is a nonnegative density,
increasing weakly up to zero and decreasing weakly afterwards, with
$$
 d\phi(x)=-x\,\mu(dx),\qquad \phi(0)=M/2,\qquad
 \int h'(x)\phi(x)\,dx=\mathbb E[Fh(F)] .
$$
Indeed use $h(F)-h(0)=\int_0^F h'(x)\,dx$ and Fubini, first for
bounded $h'$. Taking $h(x)=x$ gives integral one. For a chaos the
Stein identity identifies $\phi(x)\,dx$ with the law weighted by $\tau$.

Strict uniqueness of the mode needs mass in each one-sided neighborhood
of zero. A two-point symmetric law gives a flat interval. For the chaos
and joint limits here, $\phi$ is continuous at zero by domination
and $\phi(0)>0$. Thus $\phi(x)\,dx=\mathbb E[\tau\mathbf1_{\{F\in dx\}}]$
forces positive mass in every such neighborhood. This proves uniqueness
even for the limits without dividing by $x$ at zero. In particular with $W(x)=w(|x|)$ from
[the scalar Stein test](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/MODES.md),
$$
 c-M=c\left[\int W\,d\mu-\int W(x)\phi(x)\,dx\right]. \tag{2}
$$
When $\mu$ has density $p$, the first integral can use
$p=-\phi'/x$ almost everywhere. The target becomes
$\phi(0)\le1/\sqrt{2\pi}$. Unimodality alone gives no such ceiling.
See [finite moment matching and cloning](CLONING.md) for a stronger
obstruction outside the chaos class.
[Crossing](CROSSING.md) corrects the integration by parts in Round 11
and gives a sufficient Laplace comparison for strictness.

## 2. A smoothed form of Theorem 10.1

Let $Y$ have eigenvalue $-\beta d$ under $L$, $0<\beta<2$. For standard
Gaussian $G$ independent of the input, define
$$
 h_t(x)=\mathbb E_G|x+\sqrt t G|,\qquad
 p_t(x)=\frac{e^{-x^2/(2t)}}{\sqrt{2\pi t}},\qquad
 R_Y(t)=\mathbb E[Y h_t(F)],\qquad A_Y(t)=\mathbb E[TY p_t(F)] .
$$
For $t>0$, $\partial_t h_t=h_t''/2=p_t$ and
$xh_t'=h_t-2t p_t$. Pairing the Gaussian chain rule with $Y$ gives
$$
 2(1+t)R_Y'(t)=(1-\beta)R_Y(t)-2A_Y(t).
$$
Indeed the generator on $h_t(F)$ divided by $d$ is
$2(\tau+t)p_t(F)-h_t(F)$. Set $\lambda=(1-\beta)/2$. Integration gives
$$
 R_Y(t)=(1+t)^\lambda
       \int_t^\infty \frac{A_Y(v)}{(1+v)^{1+\lambda}}\,dv. \tag{3}
$$
Since $\mathbb EY=0$, subtract $h_t(0)$ and use
$|h_t(x)-h_t(0)|\le x^2/\sqrt{2\pi t}$ to remove the boundary at
infinity. Also $A_Y(v)=O(v^{-1/2})$, and $\lambda>-1/2$.
Thus (3) extends to $t=0$. Substituting $u=1/(1+v)$ yields
$$
 \mathbb E[|F|Y]=\mathbb E\left[TY\,\frac1{\sqrt{2\pi}}
 \int_0^1\frac{u^{-\beta/2}}{\sqrt{1-u}}\,
 e^{-u F^2/(2(1-u))}\,du\right].
$$
In particular this includes $\beta=1$. Summing with $Y=z_m$ gives
$\mathbb E[|F|T]=\mathbb E|F|^3/2-M$ by testing Stein with $x|x|/2$.

### A criterion using the entire sum at every scale

Write $R(t)=\mathbb E[Q h_t(F)]$, $A(t)=\mathbb E[T^2p_t(F)]$ and
$B(t)=\mathbb E h_t(F)/\sqrt{1+t}$. Summing the differential equations
and using $B'(t)=-\mathbb E[Tp_t(F)]/(1+t)^{3/2}$ gives
$$
 B'(t)=\frac{2A(t)-R(t)}{2(1+t)^{5/2}},\qquad
 c-M=\int_0^\infty\frac{2A(t)-R(t)}{2(1+t)^{5/2}}\,dt . \tag{4}
$$
The endpoints use $B(0)=M$, $B(\infty)=c$. Thus $R(t)\le 2A(t)$
at all scales suffices for weak comparison, with strictness if the
inequality is strict on an interval. Equation (3) expresses $R(t)$
as one integral with signed mode coefficients. The weight $\lambda$
depends on the mode, so positivity of $A$ does not determine the sign
of (4). A hypothetical violating maximizer has $R(t)>2A(t)$ somewhere
and $R(t)<2A(t)$ somewhere else by [the overshoot test](STABILITY.md).

## 3. What passes to a maximizing sequence

At fixed $d$ the vector $(F,z_1,\ldots,z_{d-1})$ has uniformly bounded
moments of every finite order. Use hypercontractivity on $F$, projection
contraction on $F^2$ in $L^2$, then hypercontractivity on each mode.
A maximizing sequence therefore has a jointly weakly convergent
subsequence with convergence of all continuous tests of polynomial
growth. Write the same symbols for the limit. It has $\tau\ge0$,
$\mathbb EF=0$, $\mathbb EF^2=1$ and $M=M_d$, the supremum.
Equations (2)–(4) for the modes persist by these bounds. There is no
need to identify the limiting coordinates as projections in a new
Gaussian space. The [weighted representation](PROJECTIONS.md)
is useful separately when constructing new variations.
To strengthen (1) to strict inequality at **every** maximizing joint
limit with positive fourth cumulant, we use the [external joint
compactness theorem](LIMITS.md#keeping-the-derivatives-in-the-limit)
to identify its modes on a single weighted space. The preceding
non-strict limit identities do not require this identification. [Ratio tests](MELLIN.md)
extend (5)–(6) to dependent directions and correlated copies.

For an independent copy $F'$ and every $u>0$ the two inequalities
$\mathbb E|F\pm uF'|\le M\sqrt{1+u^2}$ pass from the approximants on
disjoint coordinates. Averaging gives
$$
 \mathbb E[(u|F'|-|F|)_+]\le M(\sqrt{1+u^2}-1). \tag{5}
$$
The left side is at least $uM\Pr(F=0)$, so there is no atom at zero.
Subtract the linear term $\pm u\operatorname{sgn}(F)F'$ before
averaging to recover the two separate bounds. For the plus sign the
left side becomes $2\mathbb E[(u|F'|-|F|)_+\mathbf1_{\{FF'<0\}}]$,
as in (10.4). The minus sign tests pairs of the same sign.
The lower-mode comparison (10.5) is precisely the rearrangement of
[the summed formula](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/SUMMED.md) under $M>c$. It cannot establish
that any particular mode contribution has a fixed sign.

**A continuum of moment constraints.** For $1<p<2$, multiply (5)
by $u^{-p-1}$ and integrate. Tonelli and the scalar integral
$\int_0^\infty (uy-x)_+u^{-p-1}du=y^p x^{1-p}/[p(p-1)]$ give
$$
 \mathbb E|F|^p\,\mathbb E|F|^{1-p}
 \le (M/c)\,\mathbb E|G|^p\,\mathbb E|G|^{1-p}. \tag{6}
$$
For the right side apply the same calculation to two independent
standard normals, where (5) is an equality. In particular every
negative moment of order less than one is finite. Differentiating
at $p=1$ from the right gives
$$
 \frac{\mathbb E[|F|\log|F|]}M-\mathbb E\log|F|\le\log 2 .
$$
One can use (6) at an interior $p$ and a positive moment for domination.
The Gaussian value follows by differentiating
$\mathbb E|G|^r=2^{r/2}\Gamma((1+r)/2)/\sqrt\pi$ and using duplication.

## 4. A weighted density exists even at a singular level

The following argument repairs the evaluation of (10.3) at a null
event. For a mode $Y=z_m$ set $\beta=\beta_m$. The signed measure
$\mathbb E[\tau Y\mathbf1_{\{F\in dx\}}]$ has density
$$
 q_Y(x)=\mathbb E\big[Y\{F\mathbf1_{\{F>x\}}-\beta(F-x)_+\}\big]. \tag{7}
$$
Indeed take a smooth compactly supported test $f$, a primitive $h$
and a second primitive $H$, choosing both primitives from $-\infty$.
Pair $LH(F)/d=\tau f(F)-Fh(F)$ with $Y$ and apply Fubini.
The same proof with $Y=1,\beta=0$ gives $q_1=\phi$.
These identities pass to the joint limit before the use of Fubini,
since the primitive tests are continuous with at most linear growth.
All $q_Y$ are continuous at zero by dominated convergence, even if $F$
has an atom there. The two formulas obtained by integrating from either
end agree by orthogonality or by the same generator identity on $H(x)=x$.
In particular they are bounded.

Consequently the law weighted by $\tau^2$ has a density
$q_\tau=q_1+\sum_m q_{z_m}$ with
$$
 q_1(0)=M/2,\qquad q_\tau(0)=(M+S)/2 .
$$
Here $(1-\beta_m)\mathbb E[Fz_m]=0$ by orthogonality.
The measure weighted by $T^2$ is exactly
$\mu+(q_\tau-2q_1)\,dx$. If $\mu$ has density $p$ continuous at zero,
the corresponding $T^2$ density at zero is $p(0)+(S-M)/2$.
This proves (10.3) when its conditional term is interpreted using this
density. If $p(0)>0$, dividing by $p(0)$ gives a canonical limiting
conditional second moment. Only the continuity of the unweighted
density is needed here.

**At a maximizing limit no such continuity assumption is needed.**
For $u>0$ use the nonnegative unit-mass kernel
$$
 k_u(x)=\frac{h_{u^2}(x)-|x|}{u^2}=\frac1{u^2}\int_0^{u^2} p_v(x)\,dv .
$$
Adding an independent Gaussian of weight $d$ gives
$\mathbb E k_u(F)\le M/(\sqrt{1+u^2}+1)$.
Equivalently, approximate that Gaussian by normalized independent
copies of an order-$d$ polynomial via the central limit theorem, so
this step also works for the sequential formulation.
The kernels approximate the identity. Thus
$\mathbb E[\tau k_u(F)]\to M/2$ and
$\mathbb E[\tau^2 k_u(F)]\to(M+S)/2$ by (7).
Cauchy–Schwarz gives the two-sided constraint
$$
 \boxed{
 \frac{M^2}{2(M+S)}\le \liminf_{u\downarrow0}\mathbb E k_u(F)
 \le \limsup_{u\downarrow0}\mathbb E k_u(F)\le M/2.} \tag{8}
$$
In particular $M+S>0$ by the same Cauchy inequality before division.
This proves (1), and
$\limsup_{u\downarrow0}\mathbb E[T^2 k_u(F)]\le S/2$.
If $S=0$, the local average density converges to $M/2$ and the
averaged $T^2$ term tends to zero. This also gives both one-sided
density ratios $\Pr(0<\pm F\le u)/u\to M/2$. Indeed $k_u$ is bounded
below by a positive constant times $1/u$ on $[-u,u]$ by scaling.
Cauchy–Schwarz thus makes the contribution of $T$ to either ratio
vanish, and the $\tau$-weighted ratio tends to $\phi(0)$. A strict negative $S$ excludes a
maximizer without having to classify the limiting law.

## From averaged heat bounds to the Laplace test

Here is a short proof of the limiting inequalities in Part 7 of
[input K](SOURCES.md), including a bound at every finite scale.
With $P(t)=\mathbb E p_t(F)$, the perturbation inequality before (8)
gives $\int_0^v P(t)\,dt\le M(\sqrt{1+v}-1)$. For $\lambda>0$ put
$a=\lambda^2/2$. Integrate against $a^2 e^{-av}dv$ and use Tonelli.
The Gaussian mixture $\int_0^\infty ae^{-at}p_t(x)\,dt$ is
$\lambda e^{-\lambda|x|}/2$, as both densities have characteristic
function $\lambda^2/(\lambda^2+\xi^2)$. Consequently
$$
 \lambda\mathbb E e^{-\lambda|F|}
 \le M\int_0^\infty \frac{a e^{-av}}{\sqrt{1+v}}\,dv<M .
$$
It follows that
$$
 \liminf_{t\downarrow0}2P(t)
 \le\liminf_{\lambda\to\infty}\lambda\mathbb E e^{-\lambda|F|}
 \le\limsup_{\lambda\to\infty}\lambda\mathbb E e^{-\lambda|F|}\le M .
$$
The first step uses Fatou after $u=at$. Since $q_\tau-2q_1$
is bounded and continuous at zero by (7), this gives
$\liminf_{t\downarrow0}2\mathbb E[T^2p_t(F)]\le S$.
It does not imply a globally Lipschitz distribution function. The
centering at zero matters.

For the third-moment audit in Part 8, the exact elementary constraints are
$1/M\le\mathbb E|F|^3\le M+\sqrt{(1-M^2)(2+s)}$. Apply Cauchy–Schwarz
first to $|F|^{1/2},|F|^{3/2}$ and then to $|F|-M,F^2-1$.
The plus root is an upper bound. The [lower-mode argument](LOWER_MODES.md)
uses derivative covariances instead of trying to sign individual upper
terms in the smoothed sum.

Paper argument by codex-a6e3, [#1059](https://github.com/agalatan/grothendieck-lean/issues/1059).
