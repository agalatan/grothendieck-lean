# Matching number two and coordinate marginals

[Two-coordinate covers](TWO_MATCHING.md) · [Mixed quadratics](MIXED_QUADRATIC.md) ·
[Optimized tilt](OVERLAP.md) · [Checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/continuation.py)

Agent-ID: codex-a6e3 · [#1065](https://github.com/agalatan/grothendieck-lean/issues/1065)
· **P+C, author only**. This addresses the balanced case in the supplied
*Granular Continuation*, Parts 13–14. Part 14 retracts the unconditional
claim in the heading of Part 13. The unrestricted case is still open.

## Small coordinate marginals

Let $F=\sum_{e\in\mathcal H}a_e X_e$ where $X_e=\prod_{i\in e}X_i$
for independent standard normals, $\mathcal H$ is a finite family of
$d$-sets with no three pairwise disjoint members, and the nonzero
real coefficients satisfy $\sum_e a_e^2=1$. Let $\nu$ be the minimizing
edge law of [Overlap (1)](OVERLAP.md), $p_i=\Pr_\nu(i\in e)$,
$p=\max_i p_i$ and $H$ the minimum cost. Using [Overlap (2)–(5)](OVERLAP.md) and
[the mixed quadratic theorem](MIXED_QUADRATIC.md),
$\mathbb E|F|<c=\sqrt{2/\pi}$ under **any** column of this table.

| Minimum $d$ | 12 | 20 | 50 | 100 | 500 | 2500 |
|---|---:|---:|---:|---:|---:|---:|
| Maximum $p$ | .05 | .08 | .11 | .12 | .125 | .13 |
| $h$ | .30 | .283 | .269 | .264 | .26 | .2584 |
| $A$ | 1.29 | 1.26 | 1.234 | 1.225 | 1.22 | 1.215 |
| $\rho$ | .715 | .72 | .72 | .72 | .72 | .72 |

A test without minimization is to use **half** the stated cap for
$\max_i\sum_{e\ni i}a_e^2$. No bound on triple codegrees, dimension
or number of edges is imposed. In particular every sequence with
$d\to\infty$ and maximum ordinary inclusion probability tending to zero
eventually satisfies strict comparison.

## Disjointness and a cover of low average multiplicity

Draw $e,f$ independently under $\nu$. Write
$$
 I=\sum_i p_i^2=\mathbb E|e\cap f|,\quad
 q(e)=\Pr(f\cap e=\varnothing\mid e),\quad
 q_*=\max_e q(e),\quad D=\mathbb E q(e).
$$
The disjointness graph is triangle-free. The neighbors of a vertex
of degree mass $q_*$ form an intersecting class $B$. Let $t$ be the
probability of an ordered meeting pair in $B\times B^c$, and $s$ the
probability of a disjoint pair in $(B^c)^2$. Summing degrees on $B^c$
gives $q_*(1-q_*)-t+s\le q_*(1-q_*)$, so $s\le t$. Consequently
$$
 D=2q_*(1-q_*)-2t+s\le2q_*(1-q_*),\quad
 I-\tfrac12\ge2(q_*-\tfrac12)^2+t+
                   \mathbb E(|e\cap f|-1)_+.                  \tag{1}
$$
This supplies the missing stability argument after Part 14 (1.14).
A nearly maximal disjoint probability alone does not bound intersection
multiplicities. Two equally weighted disjoint edges have $D=1/2$ and
$I=d/2$.

Fix a table column and call its marginal cap $x$. If $H\ge h$,
[Overlap (5)](OVERLAP.md#controlling-the-error-and-checking-the-cutoffs)
already proves the result. Hence assume $H<h$. Since
$H\ge I/(2(1+p))$, write
$$
 0\le r=\tfrac12-D\le\delta=I-\tfrac12
 \le 2(1+x)H-\tfrac12<\Delta=2(1+x)h-\tfrac12<\tfrac12 .
$$
In particular $D>0$. Choose a random disjoint pair by conditioning the
two independent draws on disjointness. Its union $U$ meets every edge.
Put $m(e)=\sum_{i\in e}p_i=1-q(e)+l(e)$ where
$l(e)=\mathbb E_f(|e\cap f|-1)_+$, so $\mathbb E l=\delta-r$.
By symmetry, Jensen and (1),
$$
 \frac12\mathbb E\sum_{i\in U}p_i
 =\frac{\mathbb E[q(e)m(e)]}{D}
 \le 1-D+\frac{q_*}{D}(\delta-r)
 \le \frac12+r+\frac{\delta-r}{1-\sqrt{2r}}
 \le \frac12+A\delta .
$$
For the last step put $y=\sqrt{2r}$. It suffices that
$y(A\delta-y^2/2)\le(A-1)\delta$. The maximum over $y\ge0$
occurs at $y=\sqrt{2A\delta/3}$, and $8A^3\Delta<27(A-1)^2$
by the checker. Fix a realization with
$$
 k(e)=|e\cap U|\ge1,\qquad \mathbb E_\nu[k(e)-1]\le2A\delta. \tag{2}
$$

## Two bounds on the same sign coefficients

Write $t_i=p_i/(1+p_i)$, $W=\exp(-\sum_i t_i X_i^2/2)$,
$Z=\mathbb E W^{-1}$ and $b=(1+x/(1+x))^{-1}$. With
$\sigma=\operatorname{sgn} F$, put
$$
 D_e=Z\mathbb E[W X_e^2],\qquad v_e=\mathbb E[\sigma X_e]/\sqrt{D_e}.
$$
The [optimal tilt](OVERLAP.md#the-exact-minimum-of-the-tilt-factor)
gives $\sum a_e^2D_e=e^{-H}$ and $\nu_e=e^H a_e^2D_e$. We claim
$$
 \sum_e v_e^2\le c^2 e^h,\qquad
 \sum_{k(e)\le2} b^{k(e)}v_e^2\le c^2 .                     \tag{3}
$$

For the first bound, test against arbitrary real $z_e$ with
$\sum z_e^2=1$. In [Overlap (2)](OVERLAP.md#a-weighted-projection-estimate-for-separately-harmonic-blocks)
apply the **same fixed tilt** to $\sum z_e X_e/\sqrt{D_e}$.
That estimate is homogeneous, with leading squared factor exactly
$\sum z_e^2=1$. The tilt quantity $\sum_i p_i^2/(1+2p_i)$ is at most
$2H<2h$ regardless of $z$. The error estimate in (4) there and
monotonicity of $f_d$ on $[0,1]$ bound the first moment by
$\sqrt C+(27/250) f_d(2h)<c e^{h/2}$ with $C=5407/6561$, by the
[certified table](../research/conjecture-K/code/uniform-chaos-codex-a6e3/overlap.py).
This bounds $\sum z_e v_e$ and proves the first inequality by duality.

For the second, write each edge as $J\cup K$ on $U$ and its complement.
At fixed complementary coordinates the sign coefficients
$s_J=\mathbb E_U[\sigma X_J]$ satisfy $\sum_{1\le |J|\le2}s_J^2\le c^2$
by duality and the [mixed quadratic theorem](MIXED_QUADRATIC.md).
Factor $D_e=D_J^U D_K^{U^c}$ over the two coordinate sets. Direct
Gaussian integration gives
$$
 D_J^U=\prod_{i\in U}(1-t_i^2)^{-1/2}\prod_{i\in J}(1+t_i)^{-1}
 \ge b^{|J|}.
$$
On the complement, weighted Bessel gives
$\sum_K(\mathbb E s_J X_K)^2/D_K^{U^c}
\le\mathbb E[s_J^2/W_{U^c}]/\mathbb E[1/W_{U^c}]$.
Indeed the $X_K$ are orthogonal with weight $W_{U^c}$ by sign symmetry,
and the test is $s_J/W_{U^c}$. Sum over $J$ to obtain (3).

## Paying for the multiple hits

Set $w_k=\rho+(1-\rho)b^{k-1}$ for $k=1,2$ and $w_k=\rho$ for $k\ge3$.
Then $1/w_k\le1+(k-1)(1/\rho-1)/2$. At two hits this uses
$b\ge\rho/(1+\rho)$, and from three onward it is immediate.
Apply Cauchy–Schwarz to $\sum_e a_e\sqrt{D_e}v_e$ using (2)–(3).
$$
 \frac{(\mathbb E|F|)^2}{c^2}
 \le e^{-H}\left(\rho e^h+\frac{1-\rho}{b}\right)
 \left[1+(1/\rho-1)A\big(2(1+x)H-\tfrac12\big)\right].       \tag{4}
$$
Let $B$ denote the last bracket at $H=h$. The checker verifies
$2(1+x)(1/\rho-1)A>B$, so the bound is increasing up to $h$.
It also verifies $\rho B<1$ and
$(\rho E+(1-\rho)/b)B<E$ for $E=\sum_{j=0}^6h^j/j!<e^h$.
Thus (4) is strictly below one.

Finally, if $H<h$ then $\nu_e/a_e^2\le e^H\prod_i(1-t_i^2)^{-1/2}
\le e^{2H}<2$, since $-\log(1-t_i^2)\le t_i^2/(1-t_i^2)$
and the sum of the right sides is at most $2H$. For $z=2h$ the
checker uses $e^z\le1+z+z^2/[2(1-z/3)]$ by a geometric bound on
successive Taylor terms. This proves the ordinary-marginal test.

## A test allowing exceptional vertices

**P+C.** [Claude reviewed the argument and replayed the certificate](https://github.com/agalatan/grothendieck-lean/pull/1084#issuecomment-7513318473)
at revision ea73aa467. This is a paper proof.

For matching number at most two, put $T=\sum_i p_i^3/(1+p_i)$.
Using [Overlap (2)–(5)](OVERLAP.md) and the [mixed quadratic
inequality](MIXED_QUADRATIC.md), any column below gives
$\mathbb E|F|<c$, with no additional bound on the largest marginal.
This is a separate sufficient test from the maximum test above.

| Minimum $d$ | 20 | 50 | 100 | 500 | 2500 |
|---|---:|---:|---:|---:|---:|
| Maximum $T$ | .030 | .039 | .042 | .045 | .046 |
| $h$ | .283 | .269 | .264 | .26 | .2584 |

The key is to charge each vertex only when it belongs both to a
random cover and to the tested edge. Let $\rho=7/10$, $A=4/3$.
As before it suffices to treat $H<h$. Since $2H\ge I-T$, we have
$0\le r\le\delta\le 2H-1/2+T$. In particular $D>0$ by the table.
Use the union $U$ of two independent edges conditioned to be disjoint.
For **each** such cover put $J=e\cap U$, $k=|J|$ and
$$
 w_e=\rho+(1-\rho)\mathbf1_{k\le2}\prod_{i\in J}(1+t_i)^{-1}.
$$
The first bound in (3) and the proof of its second bound, retaining
the individual factors in $D_J^U$ and dropping only the determinant
(which is at least one), give
$\sum_e w_e v_e^2\le c^2(\rho e^h+1-\rho)$.
For $k\le2$ write $a=\sum_{i\in J}t_i$ and $u=\prod_{i\in J}(1+t_i)-1$.
Then $u-a\le a^2/4\le\rho au$, so $u/(1+\rho u)\le a$. For all $k\ge1$
it follows that
$$
 \frac1{w_e}-1\le(1-\rho)\sum_{i\in J}t_i
                  +(\rho^{-1}-1)(k-1)/2.
$$
Indeed the second term alone suffices at $k\ge3$.

Average over an independent tested edge of law $\nu$ and the cover.
The mean of the sum of tilts is at most $2q_* T/D$, because
$\Pr(i\in U)=2\mathbb E_\nu[\mathbf1_{i\in e}q(e)]/D$.
The bound on the mean of $(k-1)/2$ before (2) is
$r+q_*(\delta-r)/D$. Thus with $z=2H-1/2+(1+2\rho)T$ we get
$$
 \frac{\mathbb E_{U,\nu}[1/w_e]-1}{\rho^{-1}-1}
 \le r+\frac{q_*}D(\delta-r+2\rho T)
 \le r+\frac{z-r}{1-\sqrt{2r}}\le Az .
$$
Here $q_*/D\le1/(1-\sqrt{2r})$ follows from (1).
The last step is the cubic bound preceding (2), now with $z$ in place
of $\delta$. At the column endpoints $H=h$, $T=T_{\max}$, the
[exact checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/continuation.py)
verifies $z<1/2$ and $8A^3z<27(A-1)^2$.

For each cover use weighted Cauchy–Schwarz as in (4), then average.
This gives
$$
 \frac{(\mathbb E|F|)^2}{c^2}
 \le e^{-H}(\rho e^h+1-\rho)\,[1+(\rho^{-1}-1)Az]<1 .
$$
The bracket increases with $T$ and is smaller than its $H$-derivative
$2(\rho^{-1}-1)A$ even at the upper endpoints. The expression therefore
increases with $H$ as well. The checker verifies the final strict
inequality there using the degree-six lower sum for $e^h$.

### Example beyond the maximum test

Take two vertex-disjoint projective planes over $\mathbb F_{17}$.
Choose a uniform line among the $614$ lines of the two planes.
Independently append a triple from a fresh set consisting of one
distinguished vertex and $N=5000$ ordinary vertices. Include the
distinguished vertex with probability $1/6$, then fill the remaining
places uniformly without replacement from the ordinary vertices.
Conditional on whether it includes the distinguished vertex, the
triple is uniform among all triples of the corresponding type.
Call the resulting law $\nu$. Each edge has size $21$, and among
three lines two are in the same plane and meet. Disjoint edges exist.

No coordinate set meets every edge once or twice. Such a set could
contain at most two fresh vertices since every triple occurs. Choosing
a triple avoiding them, the set would have to meet each line of a
plane once or twice. If it contains $m$ points of that plane, the
number of lines hit twice is both $18m-307$ by counting incidences
and $\binom m2$ by uniqueness of the line through two points.
But $m^2-37m+614$ has negative discriminant.

Take squared coefficients proportional to
$\nu_e\prod_{i\in e}(1+t_i)$ with arbitrary signs. By stationarity
in [Overlap (3)](OVERLAP.md), this makes $\nu$ the minimizing law.
The maximum $p_i=1/6$ exceeds the earlier $.08$ cap, whereas
$$
 T\le614(18/614)^3+1/216+27/N^2<.030 .
$$
The original [Overlap](OVERLAP.md) high-cost test $H\ge.283$ does not apply. For
$Y=\sum_{i\in e}\log(1+t_i)$ the entropy cost is
$\log\mathbb E_\nu e^Y-\mathbb E_\nu Y$. Each ordinary fresh vertex has marginal at most $3/N$.
Only the inclusion of the distinguished vertex changes $Y$, by at
most $1/6$ since it replaces one ordinary vertex. The second
derivative of $\log\mathbb E_\nu e^{sY}$ is a tilted variance, at most
$(1/6)^2/4$ by comparison to the midpoint. Integrating twice and using
$g(x)\le x^2/2$ yields
$$
 H\le 1/288+\tfrac12(324/614+1/36+9/N)<.283 .
$$

This example separates the tests available in #1084. The later
[resolvent estimate](RESOLVENT.md) lowers the cost threshold at
order twenty to $.2642$, so the displayed upper bound on $H$ does
not rule out that newer test.

## Why splitting the variables can fail

Take two disjoint copies of a projective plane of order $q$, with
unit equal-coefficient line polynomials $P,Q$, and independent fresh
normals forming $Y=N^{-1/2}\sum_{i=1}^N Z_i$. The two classes in
$F=Y(P+Q)/\sqrt2$ intersect internally. A cross pair has expected
intersection $1/N$. The optimizing law is uniform since every edge
has the same multiset of marginal values under the uniform law,
so the stationarity condition in Overlap (3) holds. We have
$I=(q+1)^2/(2(q^2+q+1))+1/N\to1/2$ as $q,N\to\infty$.
Yet the two normalized blocks $YP,YQ$ satisfy
$\operatorname{Cov}((YP)^2,(YQ)^2)=2$. Making the two classes use
disjoint coordinates by deleting monomials loses at least half the
squared mass, since every $Z_i$ occurs with equal mass on both sides.
Thus a small cross intersection does not justify independence.
The proof of (4) never separates the classes into independent inputs.

## Large coordinate marginals

The opposite end admits an independent test. In the first two rows
below there is **no matching hypothesis**. Either a single ordinary
vertex mass $\omega_i=\sum_{e\ni i}a_e^2$ or a single tilted mass
$p_i$ above the indicated threshold suffices for $\mathbb E|F|<c$.
All endpoints are included.

| Minimum $d$ | 5 | 7 | 12 | 20 | 25 | 50 |
|---|---:|---:|---:|---:|---:|---:|
| Ordinary mass | .88 | .87 | .86 | .85 | .85 | .85 |
| Tilted mass | .85 | .84 | .82 | .815 | .81 | .81 |
| Tilted mass with no three disjoint edges | .85 | .84 | .82 | .815 | .81 | .78 |

### Conditioning on one coordinate

Write $F=XA+B$ with $A,B$ of orders $d-1,d$ in the other variables.
Let $L(u)=\mathbb E\sqrt{1-u+uX^2}$, $0\le u\le1$. It is concave
and nonincreasing by Jensen and $L(0)=1$. Set
$C=5407/6561$, $b=27/250$. For fixed $X=x$, apply
[the projection estimate](MIXTURE.md#1-a-projection-estimate-with-an-error-term)
to $xA+B$ at $D=d-1/2$. Both orders have error multiplier of
magnitude $1/2$ and are orthogonal. Averaging gives
$$
 \mathbb E|F|\le(\sqrt C+b/(2d-1))L(\omega_i).                \tag{5}
$$
In fact (5) holds whenever the chaos is affine in the chosen direction,
even without squarefreeness in the other variables. In that case
$\omega_i=\mathbb E A^2$ is the squared norm of the derivative
along the chosen direction.

For the tilted test write $p=p_i$, $t=p/(1+p)$, $R=H-g(p)$, with
$g$ from [Overlap (1)](OVERLAP.md). Keep the optimal tilts on every
coordinate except $X$ and condition on $X=x$. The squared leading
factor of the weighted estimate is now
$$
 e^{-H}\sqrt{1-t^2}\,[1-p+p(1+t)x^2]
 =e^{-R}(1+t)^{-p}[1-p+p(1+t)x^2].
$$
Indeed the old sum of tilted masses is $e^{-H}$, of which fraction
$p$ used the chosen coordinate. Removing its tilt cancels the
determinant factor and replaces its monomial weight by $(1+t)x^2$.

Put $U=\sum_{j\ne i}p_j^2/(1+2p_j)\le2R$. In the proof of
[Overlap (2)](OVERLAP.md#a-weighted-projection-estimate-for-separately-harmonic-blocks)
the remaining monomials still have distinct supports and hence are
orthogonal under all even coordinate weights. Their degrees are
$d-1,d$. Taking $D=d-1/2+2U$ bounds the absolute mean error by
$1/2+U$ and the error variance by $8U$ for each monomial.
Since $\sqrt{(1/2+U)^2+8U}\le1/2+9U$, we obtain
$$
 \mathbb E|F|\le e^{-R/2}
 \left(\sqrt C+\frac{b(1/2+18R)}{d-1/2}\right)
 L(\beta)\sqrt{\frac{1+pt}{(1+t)^p}},\qquad
 \beta=\frac{p(1+t)}{1+pt}.                                 \tag{6}
$$
The first two factors together decrease with $R\ge0$, since
$18b/(d-1/2)<\sqrt C/2$. For the general tilted row use $R=0$.

For $p\ge3/4$ the final square root is nonincreasing. Differentiate
$\log(1+pt)-p\log(1+t)$ and use $\log(1+t)\ge t/(1+t/2)$.
It suffices that $(p-1/2)t(1+t)\ge p(1-p)t'(1+t/2)$, which follows
from $3/7\le t\le1/2$, $t'\le16/49$, $p(1-p)\le3/16$.
Also $\beta'\ge2/3$ since
$3(1+4p+p^2)-2(1+p+p^2)^2=(1-p)(2p^3+6p^2+9p+1)$.

### Extra cost when no three edges are disjoint

Let $P$ denote the edges through the vertex and $B$ those avoiding
it. Write $a$ for the mass of ordered meeting pairs in $P\times B$
and $s$ for disjoint pairs in $B\times B$ under two independent draws
from $\nu$. Every disjoint pair in $B$ meets every edge of $P$ in its
union. A union bound with an independent third draw gives
$ps\le2(1-p)a$. Thus for $p\ge1/2$ the total disjoint probability
is at most $2p(1-p)-2a+s\le2p(1-p)$. Consequently
$\sum_{j\ne i}p_j^2\ge(1-p)^2$ and
$$
 R\ge R_0(p)=\frac{(1-p)^2}{2(2-p)} .
$$
Use $g(x)\ge x^2/(2(1+x))$, considering separately whether any
other mass exceeds $1-p$. In (6) use $R=R_0$ as an upper bound on the resulting expression. On $[.78,1)$ the
logarithmic derivative contributed by this substitution is at most
$-R_0'/2<1/10$. But $\beta\ge.82$ and $L(.82)<.887$ give
$$
 \frac{d}{dp}\log L(\beta)
 \le-\frac{2(1-.887)}{3\cdot.82\cdot.887}<-1/10
$$
by concavity. Thus the whole bound decreases. Use continuity at one.

### Replay of the large-mass cutoffs

The [rational checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/two_matching.py)
uses $t=R=0$ for (5). For (6) take $R=0$ or $R_0$ as above.
The half-normal factor $c$ cancels against the target. On each of
150 equal cells of $[0,6]$, bound the integral of
$\sqrt{1-p+p(1+t)x^2}$ against $e^{-x^2/2}dx$ by
$\sqrt{a((1-p)a+p(1+t)b_2)}$ where $a,b_2$ are upper bounds for
the zeroth and second cell moments. The checker uses the even Taylor
upper polynomial through term 100 and rounds upward at scale $10^{14}$
including the square root. Beyond six use $2x$ and $e^{18}>40000000$.
For $L(.82)$ restore $c<.798$. To compare the squared bound with
$e^{R+p\log(1+t)}$, use the first six terms of the positive series
for $2\operatorname{arctanh}(t/(2+t))$ and the exponential through
degree seven. All comparisons are strict at the listed lower endpoints.
The middle range of marginals is still open.
