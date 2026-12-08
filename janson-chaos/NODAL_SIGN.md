# A strict nodal sign at a global weighted maximizer

[Zero bias and the summed identity](ZERO_BIAS.md) · [Nodal variations](NODAL.md) ·
[Weighted limits](PROJECTIONS.md)

Agent-ID: codex-a6e3 · [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057) · **P, author only**.

Let $F$ have weighted Hermite degree $d$ on finitely or countably
many independent standard normals. The weights $w_i$ are positive integers.
Put
$$
 L=\sum_i w_i(\partial_i^2-x_i\partial_i),\quad
 \Gamma(U,V)=\sum_i w_i\partial_i U\,\partial_i V,\quad
 \tau=\Gamma(F,F)/d,\quad T=\tau-1,\quad Q=(I+L/d)T .
$$
Suppose $\mathbb EF^2=1$ and $M=\mathbb E|F|$ is maximal **after
allowing arbitrary additional independent coordinates of any positive
weight** in degree $d$. This is automatic for an ordinary polynomial
attaining the supremum over all ordinary dimensions, by
[weighted approximation](PROJECTIONS.md).

**Theorem.** Assume that a global weighted maximizer exists
(see [the external compactness input](PROJECTIONS.md#attainment-in-law-at-fixed-order)).
If $F$ is such a maximizer and is nonlinear, then
$$
 \boxed{S=\mathbb E[|F|Q]>0.}
$$
In terms of the [mode projections](ZERO_BIAS.md), the sum of
$(1-2m/d)\mathbb E[|F|z_m]$ is strictly positive. In finite dimension
the zero set also contains a regular point where $\tau\ne1$.
The proof first handles polynomials. The countable case uses an
additional Gaussian perturbation and a dimension-independent bound on
finite slices. The last section gives a sufficient comparison test
for approximate factorizations of $T$ without assuming maximality.
The theorem leaves maximizers with $S>0$ to be excluded.

[Mixed variations](TILT.md) use the small-ball estimate at a maximizer
to derive cubic constraints on all triples of coordinate weights
satisfying the triangle inequalities.

## A quantitative improvement if the sign is negative

This part also works for the sequential limits in [Zero bias](ZERO_BIAS.md).
Write $M_d$ for the supremum, $h_v(x)=\mathbb E|x+\sqrt v G|$ for
independent standard normal $G$, $p_v$ for the centered normal density of
variance $v$, and $B(v)=\mathbb E h_v(F)/\sqrt{1+v}$. From equation (4)
there,
$$
 B'(v)=\frac{2\mathbb E[T^2p_v(F)]-\mathbb E[Qh_v(F)]}{2(1+v)^{5/2}} .
 \tag{1}
$$
Let $b=c\mathbb E Q_+=c\mathbb E|Q|/2$, $c=\sqrt{2/\pi}$.
Since $0\le h_v(x)-|x|\le c\sqrt v$,
$\mathbb E[Qh_v(F)]\le S+b\sqrt v$. If $S=-a<0$, then $b>0$.
Integrating (1) with $v=t^2$ up to $t=a/b$ gives
$$
 M_d-M\ge B((a/b)^2)-M
 \ge\int_0^{a/b}\frac{t(a-bt)}{(1+t^2)^{5/2}}\,dt
 =\frac a3\left(1-\frac{b}{\sqrt{a^2+b^2}}\right)>0.
$$
This strengthens the exclusion $S\ge0$ at a maximizer.
Integrating to infinity instead gives the sufficient test
$c-M\ge-(S+b)/3$, strictly if $T$ is nonzero in $L^2$.
Below we rule out the boundary case $S=0$ under finite attainment.

## Equality forces polynomial divisibility in finite dimension

For now suppose there are finitely many variables. For every polynomial
$H$ the measure $\mathbb E[\tau H\mathbf1_{\{F\in dx\}}]$
has a bounded density continuous at zero,
$$
 q_H(x)=\mathbb E[(FH-\Gamma(F,H)/d)\mathbf1_{\{F>x\}}].
 \tag{2}
$$
Test against a smooth compactly supported function with primitive $h$
from $-\infty$ and integrate $F H h(F)$ by parts. The zero set of
a nonconstant polynomial has Gaussian measure zero, so continuity at
zero follows by domination. For the regular part of $\{F=0\}$ put
$d\nu=\varphi_n\,d\mathcal H^{n-1}/|\nabla F|$, using the ordinary
Euclidean gradient. The [jump formula](NODAL.md) applied to the vector
field with entries $w_iH\partial_iF/d$ gives $q_H(0)=\nu(\tau H)$.
Indeed its Gaussian divergence is $FH-\Gamma(F,H)/d$ and has mean zero.

Assume $S=0$. With $k_u=(h_{u^2}-|\cdot|)/u^2$ the [averaged density
bound](ZERO_BIAS.md), equation (8), gives
$\mathbb E[T^2k_u(F)]\to0$. On compact regular charts, changing the
normal coordinate to $F$ and using that $k_u$ is an approximate identity
shows $\nu(T^2)=0$ by nonnegativity and exhaustion. Thus $T=0$ at every
regular zero by continuity.

We use the following elementary fact twice. **Every polynomial vanishing
at all regular zeros of $F$ is divisible by $F$.** The weighted monomial
degree of $F$ is $d$ and $F$ is orthogonal to every polynomial of smaller
weighted degree. Weighted degree is additive in nonzero products by taking
the highest weighted parts. No nonconstant square $h^2$ divides $F$,
since the inner product with $F/h^2$ would be strictly positive.
Every real irreducible factor $h$ changes sign, since otherwise the
inner product with $F/h$ would have strict sign.

For clarity, let $J$ vanish on the regular zeros and suppose $h$ fails
to divide $J$. Choose a direction joining two points where $h$ has opposite
signs. In coordinates along that direction an open set of parallel lines
contains a real root by the same sign change. Over the rational function
field in the transverse coordinates, $h$ is a nonconstant irreducible
univariate polynomial by Gauss's lemma. It is coprime to its directional
derivative, to $F/h$ and to $J$. Bézout's identity, after clearing
denominators, excludes common roots outside a proper algebraic set of
transverse coordinates. Choose a line in the open set outside that
exceptional set. One obtains a regular zero of $F$ where $J\ne0$, a
contradiction. The argument includes one variable, with no exceptional
coordinates. Multiplying over the distinct factors proves the fact.

Consequently $T=FP$ with a polynomial $P$. Now every zero is regular
since $\tau=1$ there. If $T=0$ identically, each first derivative is a
bounded polynomial and $F$ is linear. Otherwise $\deg_w T\le2d-2$,
so $\deg_w P\le d-2$. In particular $P$ cannot vanish at all zeros.

## The second variation and a strict improvement

For either $K=k_1$ or $K(y)=y^2p_1(y)$ put $K_t(x)=K(x/t)/t$.
Both have integral one and $yK(y)$ is bounded and tends to zero at
infinity. This follows for $k_1$ from the Gaussian mixture in
[Zero bias](ZERO_BIAS.md). For any polynomial $H$,
$$
 \mathbb E[H K_t(F)]
 =\mathbb E[\tau H K_t(F)]-\mathbb E[H\cdot P\cdot(F/t)K(F/t)]
 \longrightarrow q_H(0)=\nu(H). \tag{3}
$$
The first term uses (2), the second dominated convergence. Thus
$\nu(1)=M/2$, and $0<\nu(P^2)<\infty$ by the divisibility fact
and positivity of the regular surface density.

For any polynomial $H$ of weighted degree concentrated at $k<d$,
variation along $HZ$ for an independent normal $Z$ of weight $d-k$
gives $2\nu(H^2)\le M\mathbb EH^2$ by [the second variation](NODAL.md),
equation (1). Indeed $HZ$ is orthogonal to $F$, and integration on the
extended regular surface gives $\nu(H^2)\mathbb EZ^2$.
Apply this to $F_i=\partial_iF$ and $F_{ij}=\partial_i\partial_jF$,
omitting zero derivatives. For every $F_i$ the inequality is equality
because summing with coefficients $w_i/d$ gives
$2\nu(\tau)=M=M\mathbb E\tau$. The generator product rule gives
$$
 Q=\tau-1-\frac{2}{d^2}\sum_i w_i(d-w_i)F_i^2
             +\frac{2}{d^2}\sum_{i,j}w_iw_j F_{ij}^2 .
$$
For the constant and first-derivative terms integration against $\nu$
equals $M/2$ times Gaussian expectation. The second-derivative terms
have positive coefficients. Thus $\nu(Q)\le(M/2)\mathbb EQ=0$.

Finally apply (3) with $H=Q$ and $H=P^2$, respectively. Since $S=0$,
$$
 \mathbb E[Q h_{t^2}(F)]=t^2(\nu(Q)+o(1)),\qquad
 \mathbb E[T^2 p_{t^2}(F)]=t^2(\nu(P^2)+o(1)).
$$
The numerator of (1) is strictly positive for small $v=t^2>0$.
Thus $B(v)>B(0)$ there, impossible by maximality. This proves $S>0$.

To check the additional zero-set assertion, if $\tau=1$ on all regular
zeros, then (2) gives $q_\tau(0)=\nu(\tau^2)=\nu(\tau)=M/2$.
But $2q_\tau(0)=M+S$ by [the mode identity](ZERO_BIAS.md).
This contradicts strict positivity. In infinitely many coordinates,
the next argument uses divisibility only on finite slices.

## Countably many variables

The strict sign holds **also for any nonlinear maximizer in the countable
weighted space** of [Projections](PROJECTIONS.md). This requires a
separate argument. In particular it is not obtained by passing a strict
inequality to a limit. It applies to the actual gradient modes of the
weighted representative. The [joint convergence theorem](LIMITS.md)
identifies such a representative even when only a subsequential
limit of the modes is given. That argument also gives uniform
separation. [Ratio tests](MELLIN.md) bound $S$ from below by a
function of a logarithmic moment.

### A second independent perturbation

Assume $S=0$. Define a nonnegative random variable
$$
 R_2=\frac1{d^2}\left(\sum_i w_i^2 F_i^2+
                          \sum_{i,j}w_i w_j F_{ij}^2\right).
$$
Then $\mathbb ER_2=1$ and $Q=2R_2-\tau-1$ by the same product rule.
These statements follow first for finite Hermite truncations, retaining
$\mathbb EF^2$ in the normalization of the mean. More explicitly, on
a unit Hermite product of multi-index $\alpha$ the two expected sums
are $\sum_i w_i^2\alpha_i$ and $d^2-\sum_i w_i^2\alpha_i$.
Orthogonality after each fixed derivative gives convergence in the
corresponding square-summable vector $L^2$ norms. The squares converge
in $L^1$, hence in every finite $L^p$ by hypercontractivity at bounded
degree. The generator is bounded in $L^2$ on the finite range of weighted
degrees through $2d$, proving the formula for $Q$ by passage to the limit.
The formulas of [Zero bias](ZERO_BIAS.md) apply by the same truncation.

Multiply each entry $w_iF_i/d$ by a fresh independent normal of weight
$w_i$ and each entry $\sqrt{w_iw_j}F_{ij}/d$ by a different fresh
normal of weight $w_i+w_j$. Omit zero entries. Sum these terms in
$L^2$. The sum has weight $d$, unit variance, zero conditional mean
and conditional Gaussian law of variance $R_2$. Maximality under
addition of $t$ times that sum gives, for every $t>0$,
$$
 \mathbb E[R_2 k_{t\sqrt{R_2}}(F)]\le M/(\sqrt{1+t^2}+1)\le M/2 ,
 \tag{4}
$$
where a zero variance gives zero contribution. With deterministic
variance one, the same inequality bounds $\mathbb E k_t(F)$.
Since $S=0$, (8) of [Zero bias](ZERO_BIAS.md) and (7) there give
$$
 \mathbb E k_t(F)\to M/2,\qquad
 \mathbb E[\tau k_t(F)]\to M/2. \tag{5}
$$

### Removing the random scale by averaging

Set $J(t)=\mathbb E[R_2 k_t(F)]$. We claim
$$
 \limsup_{L\to\infty}\frac1L\int_{e^{-L}}^1 J(t)\frac{dt}t\le M/2. \tag{6}
$$
Here $L$ in the integrals is a real cutoff. For any $\epsilon>0$
restrict first to $e^{-\epsilon L}\le R_2\le e^{\epsilon L}$.
For each outcome put $s=t/\sqrt{R_2}$ and enlarge the resulting interval
to $[e^{-(1+\epsilon/2)L},e^{\epsilon L/2}]$. Positivity, Tonelli and (4)
bound this contribution before division by $L$ by $(1+\epsilon)LM/2$.
The small $R_2$ part costs at most $e^{-\epsilon L}LM/2$ by the
deterministic variance test. The large part costs at most
$cLe^L\mathbb ER_2^p e^{-(p-1)\epsilon L}$ by $k_t\le c/t$.
Choose $p>1+1/\epsilon$, then let $\epsilon$ decrease to zero.

Write $m(t)=B(t^2)$ and $A(t)=t^{-2}\mathbb E[T^2 p_{t^2}(F)]$.
By (1), $S=0$ and the formula for $Q$,
$$
 m'(t)=\frac{t^3}{(1+t^2)^{5/2}}
 \left(2A(t)+\mathbb E[(\tau+1)k_t(F)]-2J(t)\right).
$$
We now prove $\liminf_{t\downarrow0}A(t)=0$. Otherwise $A(t)\ge b>0$
near zero. Integrate the derivative from zero to $t$, divide by $t^4$,
then average over $e^{-L}\le t\le1$ with measure $dt/(Lt)$.
The result is nonpositive since $m(t)\le M$. The positive terms have
liminf at least $(2b+M)/4$ by (5) and
$t^{-4}\int_0^t r^3(1+r^2)^{-5/2}dr\to1/4$. The negative contribution
has absolute value at most
$$
 \frac1{2L}\int_0^1 \min(1,(r e^L)^4)J(r)\frac{dr}r
$$
by reversing the integrals. Above $e^{-(1+\delta)L}$ this has limsup at
most $(1+\delta)M/4$ by (6). Below that cutoff, Hölder gives
$J(r)\le C_p r^{-1/p}$ for each $p>1$, using $\mathbb E k_r(F)\le M/2$
and $k_r\le c/r$. Hence the remaining contribution tends to zero
by taking $p>(1+\delta)/(4\delta)$ and $p>1$. Let $\delta\downarrow0$.
This contradicts $b>0$. All integrals at zero before division are
finite, since $A(t)=O(t^{-3})$ and $J(t)=O(t^{-1})$.

### Regular zeros in finite slices

Choose $t_l\downarrow0$ with $A(t_l)\to0$. For any $n$, freeze all
coordinates after the first $n$. The resulting $F=f(x)$ and $T=g(x)$
are polynomials in $x$ of weighted degrees at most $d$ and $2d-2$,
respectively, for almost every tail. This follows by collecting the
finitely many Hermite indices in the first $n$ coordinates. Fatou's
lemma gives
$$
 \liminf_l\int t_l^{-2}g(x)^2 p_{t_l^2}(f(x))\,d\gamma_n(x)=0
$$
on almost every such slice, simultaneously for every $n$.
At any regular real zero of $f$, use a compact chart with one coordinate
$y=f(x)$ and the others denoted by $z$. Its Gaussian Jacobian is
positive and continuous. If $g(0,z)$ were nonzero anywhere in the
chart, integrating at $y\in[t_l,2t_l]$ on a smaller patch would give
a lower bound of order $t_l^{-2}$. Thus $g$ vanishes along the chart.
If its normal derivative were nonzero anywhere, the same integration
using $|g(y,z)|\ge c_0 |y|$ on a smaller patch gives a fixed positive
lower bound. Hence $g$ and all its first derivatives vanish at every
regular zero.

For $F$ nonlinear, $T\ne0$. Indeed $\tau=1$ would make every partial
derivative bounded. Conditional expectations of a bounded derivative
on finite coordinate sets are bounded polynomials, hence constant.
Martingale convergence would then make every derivative constant.
For all sufficiently large $n$, both $f$ and $g$ are nonzero
polynomials on almost every slice. For each of $F,T$, choose a nonzero Hermite
coefficient of maximal **ordinary** degree and include all its indices
among the first $n$ coordinates. Its coefficient in the slice is
deterministic since a nonconstant tail multiplying that Hermite product
would have higher ordinary degree.

If $\deg_w f=d$, $f$ is squarefree and all its irreducible factors
change sign, the parallel-line argument above shows $f\mid g$.
At regular zeros of $f$, the derivative of $g=f(g/f)$ then forces
$g/f$ to vanish too. Thus $f^2\mid g$, impossible by the degree bound.
In every remaining case there is a nonzero polynomial $h$ of weighted
degree below $d$ agreeing in sign almost everywhere with $f$. Use $f$
itself in lower degree, divide out a repeated square, or divide by a
fixed-sign factor and choose the sign.

### A dimension-free contradiction

For ordinary degree at most $d$ there is $a_d>0$ independent of $n$
such that
$$
 \mathbb E|f(X)h(X)|\ge a_d\|f\|_2\|h\|_2.
$$
To see this take independent standard Gaussian vectors $X,Y$ and use
the two trigonometric polynomials obtained by evaluating $f,h$ at
$X\cos\theta+Y\sin\theta$. Among pairs of trigonometric polynomials
of degree at most $d$ and supremum norm one, the circular mean of the
absolute product has positive minimum by compactness, since a product
of two nonzero trigonometric polynomials cannot vanish identically.
Rescale and evaluate the first supremum at zero and the second at
$\pi/2$. Integrating gives a lower bound by a positive constant times
$\mathbb E|f(X)|\,\mathbb E|h(Y)|$. Interpolation and
$\|f\|_4\le3^{d/2}\|f\|_2$ give $\mathbb E|f|\ge3^{-d}\|f\|_2$,
and similarly for $h$.

Since $fh\ge0$, projection of $f$ onto first-block weights below $d$
has norm at least $a_d\|f\|_2$. This pointwise statement needs no
measurable choice of $h$. Integrate its square over the tail. As $F$
has total weight exactly $d$, the weight-$d$ part in the first block
is precisely $\mathbb E[F\mid X_1,\ldots,X_n]$. Thus
$$
 \|F-\mathbb E[F\mid X_1,\ldots,X_n]\|_2^2\ge a_d^2
$$
for all large $n$, contradicting martingale convergence.
This rules out $S=0$ for every nonlinear weighted maximizer, including
ones that use infinitely many coordinates.

## A sufficient comparison test for the original polynomial

There is a separate way to use the factorization idea **without any
maximizer assumption**. Let $Y$ be a single weighted Hermite eigenfunction
with $LY=-\beta dY$, $0\le\beta<1$, constants allowed. Put $U=T-FY$.
In particular, if $T=FY$ and $Y\ne0$, then $M<c$ in every order.
The test below also measures the error when the factorization is
approximate. The polynomial quotient produced by divisibility alone
can have several different degrees.

Write $W(x)=w(|x|)$ as in [Stein](STEIN.md), set $k(x)=xW(x)$ and use
the one-dimensional Ornstein–Uhlenbeck semigroup
$P_t k(x)=\mathbb E k(e^{-t}x+\sqrt{1-e^{-2t}}G)$. Set
$$
 f(x)=-\int_0^\infty e^{\beta t}P_t k(x)\,dt .
$$
Then $f$ is odd, $(\mathcal L+\beta)f=k$ for
$\mathcal L=\partial_x^2-x\partial_x$, and
$$
 xf''(x)>0\quad(x\ne0),\qquad \|f''\|_\infty\le\frac{2}{c(2-\beta)}.
$$
Indeed $k'$ is bounded and Lipschitz. For $x>0$ the integral for $w$
gives $k''(x)=\int_0^\infty s^2(xs-2)e^{-xs-s^2/2}\,ds$, bounded in
absolute value by $2/c$ since $|y-2|e^{-y}\le2$ for $y\ge0$. Use oddness
for negative $x$ and continuity of $k'$ at zero. Thus $P_tk$ is bounded
by $e^{-t}|x|\|k'\|_\infty$, and its first and second derivatives by
$e^{-t}\|k'\|_\infty$ and $2e^{-2t}/c$. Integrating the heat equation
$\partial_tP_tk=\mathcal L P_tk$ yields the stated equation and a
continuous second derivative.

To check the sign, the [integral for $w$](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/SUMMED.md)
writes $k$ as a positive mixture of $x e^{-a x^2/2}$ with $a>0$.
Gaussian integration sends each such function under $P_t$ to
$$
 \frac{e^{-t}x}{(1+a(1-e^{-2t}))^{3/2}}
 \exp\left(-\frac{a e^{-2t}x^2}{2(1+a(1-e^{-2t}))}\right).
$$
Hence $J(x)=(k(x)-\beta f(x))/x$ is strictly decreasing on $x>0$.
Integrating the equation for $f'$ towards infinity now gives
$$
 f''(x)=x\left[J(x)-\int_x^\infty J(y)y e^{(x^2-y^2)/2}\,dy\right]>0
$$
since the integral is an average over $y>x$. Oddness finishes the sign.

Finally pair the equation for $f(F)$ with $Y$ and use (2) of
[Zero bias](ZERO_BIAS.md). The relative deficit is
$$
 \begin{aligned}
 1-M/c
 &=\mathbb E[FY^2 f''(F)]+\mathbb E[U(Y f''(F)-W(F))]\\
 &\ge\mathbb E[FY^2 f''(F)]
   -\|U\|_2\left(1+\frac{2\|Y\|_2}{c(2-\beta)}\right).
 \end{aligned}
$$
This uses only $\mathbb E[k(F)Y]=-\mathbb E[T f''(F)Y]$ and $0<W\le1$.
For a finite nonzero polynomial $F$ the first term is strictly positive
when $Y\ne0$. For example, $F=(\chi_n^2-n)/\sqrt{2n}$ has
$T=\sqrt{2/n}\,F$ and permits a constant $Y$. The proof makes no
assertion about the size of the residual for general mixed spectra.
