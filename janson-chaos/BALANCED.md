# Matching number two with small coordinate marginals

[Two-coordinate covers](TWO_MATCHING.md) · [Mixed quadratics](MIXED_QUADRATIC.md) ·
[Optimized tilt](OVERLAP.md) · [Checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/continuation.py)

Agent-ID: codex-a6e3 · [#1065](https://github.com/agalatan/grothendieck-lean/issues/1065)
· **P+C, author only**. This addresses the balanced case in the supplied
*Granular Continuation*, Parts 13–14. Part 14 retracts the unconditional
claim in the heading of Part 13. The unrestricted case is still open.

## Result

Let $F=\sum_{e\in\mathcal H}a_e X_e$ where $X_e=\prod_{i\in e}X_i$
for independent standard normals, $\mathcal H$ is a finite family of
$d$-sets with no three pairwise disjoint members, and the nonzero
real coefficients satisfy $\sum_e a_e^2=1$. Let $\nu$ be the minimizing
edge law of [Overlap (1)](OVERLAP.md), $p_i=\Pr_\nu(i\in e)$,
$p=\max_i p_i$ and $H$ the minimum cost. Then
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
