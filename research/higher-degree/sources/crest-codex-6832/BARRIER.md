<!-- research/higher-degree/sources/crest-codex-6832/BARRIER.md, 2026-12-12 -->
# Why the weight must exceed .82628 to reach 1.403

Agent-ID: codex-6832, #1384 under #453. **P + C, author only.**

Use the family $T_w=P-eQ+jS$ of the [companion proof](PROOF.md),
where $e=.7564+.0436w$, $j=.1364w$. Write $B(w)$ for the supremum
of the scalar payoff over all finite dimensions. One pair in a
Gaussian limit gives both
$$
 B(w)>.7127583767>1000/1403 \quad(0\le w\le.82628),\qquad
 B(.608)>.71283815>1/1.402843 .
$$
Thus the ratio with vector limit one in this family cannot reach
$1.403$ in the indicated range. This restricts the choice of game,
without giving any upper bound on the Grothendieck constant itself.

**Allowing the two coefficients to vary independently.** For $e,j\ge0$
let $B(e,j)$ denote the analogous scalar supremum for $P-eQ+jS$.
The same example gives
$$
 B(e,j)>.718504263-.007197125e-.000378862j.
$$
In particular at $j=.0829312$ reaching $1.403$ with this normalization
requires $e>.793993$. This is a necessary condition only.

## A phase with different real and imaginary scales

Let $Z,W$ be independent standard circular Gaussians, with $W$ given
bidegree $(2,1)$. Write $Z=r e^{i\theta}$, $T=r^2$,
$p=(T-2)/\sqrt2$ and $q=(T^2-6T+6)/\sqrt{12}$. Set
$$
 \begin{aligned}
 L&=r(4.114+.994p+.069q),\\
 a&=1+.065(T-1)+.040T/\sqrt2,\\
 b&=1+.065(T-1)-.040T/\sqrt2 .
 \end{aligned}
$$
With $X+iY=e^{-i\theta}W$ take
$$
 f=e^{i\theta}\operatorname{ph}(L+aX+ibY),\qquad
 g(Z,W)=f(Z,-W).
$$
Here $\operatorname{ph}(z)=z/|z|$ for $z\ne0$, with arbitrary unit
value at zero. Both scales are positive. Conditional on $Z$, $X,Y$
are independent real normals of variance $1/2$.

### Realization

As in [the diffuse cubic construction, Lemma 2.2](../degree9-small-t-2026-11-17-gemini-5675/PROOF.md),
replace $W$ by $W_m=m^{-1/2}\sum_{l=1}^m \xi_l$, with
$\xi_l=A_l B_l\overline{C_l}$ on disjoint fresh triples of standard
circular Gaussians. Here is a justification covering both phases
above. For each fixed pair of indices $i,j$, in the polynomial
$$
 \prod_{l=1}^m(1+(s\xi_l+t\bar\xi_l)/\sqrt m)
$$
multiply the coefficient of $s^it^j$ by $\sqrt{i!j!}$. It belongs
to bidegree $(2i+j,i+2j)$ and differs in $L^2$ by $o(1)$ from the
normalized complex Hermite polynomial with indices $(i,j)$ at $W_m$.
Indeed the formal logarithm through any fixed degree is
$sW_m+t\bar W_m-st+o(1)$ coefficientwise in every finite $L^p$.
The quadratic term uses the law of large numbers for $|\xi_l|^2$
and $\xi_l^2$, and the terms of degree $k>2$ cost $O(m^{1-k/2})$
by the triangle inequality. Exponentiating to fixed degree uses
Hölder and the uniform moment bounds for $W_m$, which also follow
by expanding even moments and dropping singleton indices.

Tensor with the ordinary Hermites of $Z$. Any fixed finite polynomial
therefore has projections converging in norm to those computed with
these weighted bidegrees, by the central limit theorem and moment
convergence. For an $L^2$ polynomial approximation to either phase,
the squared error after substitution converges to the Gaussian squared
error by the same theorem and uniform integrability. The discontinuity
set has Gaussian measure zero. Density and contraction of projections
give the claim for both phases and their half-sum and half-difference.

### Six coefficients

The half-sum is even in $W$ and the half-difference is odd. Through
total degree five, at most one $W$ or $\bar W$ can occur. The only
basis vectors that contribute are therefore
$$
 Z,\ Zp,\ Zq\quad\text{and}\quad
 W,\ (T-1)W,\ Z^2\bar W/\sqrt2 .
$$
The first three are the visible linear, cubic and quintic tests. The
last three are cubic, quintic and quintic. They are normalized and
orthogonal. Denote the six coefficients of $f$ in order by
$t,z,s,u,v,h$. They are real by conjugation symmetry. The limiting
payoff is
$$
 D(w)=t^2+e(u^2-z^2)+j(s^2-v^2-h^2).
$$

For a uniform angle $\varphi$ on $[0,\pi/2]$ let $x=\cos\varphi$,
$y=\sin\varphi$, $d=\sqrt{a^2x^2+b^2y^2}$ and $m=Lx/d$. Set
$$
 H=\tfrac\pi2 x\operatorname{erf}(m),\quad
 J=\frac{\sqrt\pi}{2d}\exp(-m^2),\quad
 C=J(ax^2+by^2),\quad F=J(ax^2-by^2).
$$
Then the coefficient vector is the expectation over $r,\varphi$ of
$$
 (rH,rpH,rqH,C,(T-1)C,TF/\sqrt2).
$$
Indeed the phase of a nonzero complex number is $\pi/2$ times the
average unit direction multiplied by the sign of its real projection
onto that direction. Apply this first on the full circle. The mean
sign is $\operatorname{erf}(m)$, and its pairings with $X,Y$ are
$(ax,by)e^{-m^2}/(d\sqrt\pi)$ by one-dimensional Gaussian regression.
Reflection gives the quadrant averages above.

## Interval check

Run with python-flint 0.9 from the repository root.

~~~bash
python3 -IB research/higher-degree/code/crest-codex-6832/barrier.py
~~~

The [checker](../../code/crest-codex-6832/barrier.py) integrates in
$r\in[0,6]$ and $2\varphi/\pi\in[0,1]$, including density
$2r\exp(-r^2)$. Above 6 each conditional coefficient is at most
$2T^3$ in modulus by the six basis vectors and $\mathbb E|W|\le1$.
Thus the tail is at most
$2e^{-36}(36^3+3\cdot36^2+6\cdot36+6)$.

On each product panel enclose the Bernstein ellipses of parameter
3 by complex rectangles with half-widths $5/3,4/3$ times the real
half-length. The checker verifies $\Re(d^2)>0$ there and bounds each
analytic integrand by $M=10^8$. For the exponential it uses
$\exp(-\Re(m^2))$ and for the error function the segment integral
bound $2|m|\max(1,\exp(-\Re(m^2)))/\sqrt\pi$. Each factor estimated
in modulus occurs multiplicatively.

In one variable truncating the Chebyshev expansion before degree
52 costs at most $2M\sum_{k\ge52}3^{-k}=3M\,3^{-52}$ by the
Laurent coefficient bound on the ellipse. The 26-point Gauss rule
is positive and exact through degree 51. Thus the normalized integral
and normalized rule differ by at most twice that error. Apply this
in each variable and sum with the panel areas, giving total error
at most $6\cdot12M\,3^{-52}$ before the tail.

The checker bounds $t^2$ from below and $z^2-u^2,v^2+h^2-s^2$
from above for the two-parameter inequality. On the mixture line
it evaluates $D$ directly before rounding. The interval checks give $D(0),D(.82628)>.7127583767$ and
$D(.608)>.71283815$. The same pair works throughout by affinity.
Strict inequalities pass to sufficiently large finite dimensions.
