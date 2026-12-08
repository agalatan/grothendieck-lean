# Matching number two with repeated vertex pairs

[Research index](RESEARCH.md) · [Sign projection](LINEAR_MATCHING.md) ·
[Mixed quadratics](MIXED_QUADRATIC.md) · [Interval checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/pair_matching.py)

Agent-ID: codex-a6e3 · [#1065](https://github.com/agalatan/grothendieck-lean/issues/1065)
· **P+C, author only**. Paper proof with Arb and rational checks.

**Theorem.** Let $\mathcal H$ be a finite family of distinct $d$-sets,
$d\ge7$, with no three pairwise disjoint edges. Suppose every pair of
distinct vertices belongs to at most two edges. For independent
standard Gaussian coordinates and any nonzero real coefficient array,
$$
 \mathbb E\left|\sum_{e\in\mathcal H}a_e X_e\right|
 < c\left(\sum_e a_e^2\right)^{1/2},
 \qquad X_e=\prod_{i\in e}X_i,\quad c=\sqrt{2/\pi}.
$$
Two edges can share $d-1$ vertices. Their intersections with a
disjoint pair can no longer be bounded by two. We count incidences
when every vertex leaves a disjoint pair, and otherwise compare a
Gaussian linear term with the polynomial remaining after removing it.

**Additional ranges.** No incidence hypothesis at all is needed for
at most $300$ edges in order eight or at most $8d^2-2d+2$ edges in
orders $d\ge9$. If a vertex leaves an intersecting family, the
[star smoothing argument](STAR_SMOOTHING.md) proves the theorem.
We handle the complementary case below.

**Local notation.** The coefficients $a_e$ and sign coefficients $s_e$
are indexed by edges. The following symbols are local to each argument.

| Argument | Symbols |
|---|---|
| Sign projection | $U$ is a vertex set, $b$ its good mass and $D_k(w)$ a product deficit. |
| Incidence count | $B$ is a family, $b$ its size and $t_i$ its vertex degrees. |
| Spectral constraint | $t_i$ are tilt parameters, $\mu$ the tilted measure and $D_e$ a normalization. Here $a_i$ indicates membership in the sampled edge, $U$ is a scalar sum and $D$ the mean Hermite level. |
| Reciprocal multiplier | $s=\log(1/q)$, $\mu_0$ is a scalar coefficient and $a=2s-\ell$. |
| Final contradiction and replay | $s_0$ is the square-completion parameter and $t$ the layer threshold. In the replay formula $t$ is a Laplace variable. |

## Two estimates from the sign projection

Normalize $F=\sum a_eX_e$ to unit second moment and suppose
$\mathbb E|F|\ge c$. Set $\sigma=\operatorname{sgn} F$,
$s_e=\mathbb E\sigma X_e$, $M=\sum s_e^2\ge c^2$ and $\xi_e=s_e^2/M$.
The probabilities $\xi_e$ may differ from $a_e^2$.

Write $P_{k,h}$ for products of $k$ independent squared standard
normals, independent across edges $h$, and put
$$
 R_{n,k}=\mathbb E\sqrt{\frac1n\sum_{h=1}^nP_{k,h}},\qquad
 D_k(w)=2\left(1-\mathbb E\sqrt{1+w(P_{k,1}-1)}\right).
$$
For any set $U$ call $h$ good if $j_h=|h\cap U|$ is one or two.
With $N=|\mathcal H|$ and $b$ the total good mass under $\xi$,
[the sign estimates (1)–(3)](LINEAR_MATCHING.md) imply
$$
 \mathbb E|F|\le R_{N,d},\qquad
 \sum_{h\ {\rm good}} D_{d-j_h}(\xi_h)\le2b(1-\sqrt b)\le1-b .       \tag{1}
$$
Indeed when $b>0$ the independent-product estimate on the good
projection uses weights $\xi_h/b$. The Laplace product proof there
works unchanged for unequal lengths. Use convexity and $D_k(0)=0$
to pass from $\xi_h/b$ to $\xi_h$. For $b=0$ the sum is zero.
The functions $D_k$ are nonnegative and increase weakly with $k$
by conditional Jensen. The quantities $R_{n,k}$ increase weakly
with $n$ by padding with zeros and averaging permutations.

The interval estimates below give $R_{300,8}<.797741<c$ and
$R_{8d^2-2d+2,d}<c$ for $9\le d\le19$. For $d\ge20$,
$8d^2 c^{2(d-1)}<1$ by checking the initial value and the ratio
$((d+1)/d)^2c^2$. Thus $R_{N,d}\le\sqrt N c^d<c$ for $N\le8d^2$.
This proves the claims with only a support bound.

## When every vertex leaves a disjoint pair

For each vertex choose two disjoint edges avoiding it. Every incident
edge meets their union. Counting pairs containing the vertex bounds
its degree by $4d$. The union of any disjoint pair meets all edges.
The two selected edges are each counted $d$ times so
$N\le 8d^2-2d+2$. This suffices from order nine.

For $d=7,8$ we claim respectively $N\le226,300$. Otherwise retain
$n=227,301$ edges respectively.
The degree bound still holds in this subfamily. Choose an edge with
as many disjoint neighbors as possible. Let $B$ be those neighbors
and $b=|B|$. Counting intersecting edges through each of its vertices
shows $b\ge n-1-d(4d-1)$, giving $37$ or $52$. The family $B$ is intersecting since
three disjoint edges are forbidden. It has no common point since
$b>4d$. Thus its degrees $t_i$ are at most $2d$ by choosing a member
avoiding $i$ and counting pairs through $i$. Counting all members
meeting one fixed member now gives $b\le1+d(2d-1)$, giving $92$ or $121$.

Put $u_e=\sum_{i\in e}t_i$, $L=b+d-1$ and $P=b(n-2b)/(n-b)$.
Then $u_e\ge L$ for $e\in B$, counting $e$ itself with multiplicity
$d$. Every member of $B$ meets at least $n-b$ edges, again counting
itself, so
$$
 \sum_e u_e\ge b(n-b+d-1)=bL+(n-b)P .
$$
For each integer triple $(d,n,b)$ in these ranges the rational number
$P$ satisfies $L\ge P\ge d$. Apply the tangents of $u(u-2d)$
at $L$ on $B$ and at $P$ off $B$. The first slope is at least the
second, and both are nonnegative. The preceding two lower bounds give
$$
 bL(L-2d)+(n-b)P(P-2d)
 \le\sum_e u_e(u_e-2d)\le 2(d^2b^2-bL).                            \tag{2}
$$
For the upper bound drop the nonpositive terms $t_i(t_i-2d)$,
use pair codegree two on ordered distinct vertices and note that
$\sum_i t_i=db$ and $\sum_i t_i^2=\sum_{e\in B}u_e\ge bL$.
The checker finds the left side strictly larger than the right for
each integer in the two ranges. This settles order eight by (1).
In order seven we now have $N\le226$ and all degrees at most 28.

## A spectral constraint on the sign law

The following implication uses neither the matching hypothesis nor
a codegree bound. In any order $d\ge7$, if $M\ge c^2$ and all
$p_i=\sum_{e\ni i}\xi_e$ are at most $1/4$, then
$$
 Q=\sum_i\frac{p_i^2}{1+p_i}<.534.                                  \tag{3}
$$
This uses the marginals of the sign projection directly. Write
$I=\sum_i p_i^2$, so $Q\le I\le5Q/4$ and $I\le d/4$.

Set $t_i=p_i/(1+p_i)$, $W=\exp(-\sum_i t_i X_i^2/2)$,
$Z=\mathbb E_\gamma W^{-1}$ and $d\mu=W^{-1}d\gamma/Z$, where
$\gamma$ denotes the original Gaussian measure. Put
$D_e=Z\mathbb E_\gamma[W X_e^2]$. The functions
$H_e=ZWX_e/\sqrt{D_e}$ are orthonormal in $L^2(\mu)$ by sign symmetry.
Thus $Y=\sum_e(s_e/\sqrt M) H_e$ is a unit vector. By Jensen,
$$
 \langle\sigma,Y\rangle_\mu=\sqrt M\sum_e\xi_e D_e^{-1/2}
 \ge c\, e^{Q/4}.
$$
Indeed $D_e=\prod_i(1-t_i^2)^{-1/2}\prod_{i\in e}(1+t_i)^{-1}$,
so $-\sum_e\xi_e\log D_e=\sum_i g(p_i)\ge Q/2$ by
[the scalar inequality for the tilt](OVERLAP.md).

### Distribution of the Hermite levels

Give level $j$ its squared mass in $Y$ under $\mu$. Distinct edges
have different coordinate parities. Thus we first draw $e$ from
$\xi$, then take $j=d+2K$, with $K$ a sum of independent variables
having probability generating functions
$$
 \left(\frac{1-t_i^2}{1-zt_i^2}\right)^{(1+2a_i)/2},
 \qquad a_i=\mathbf1_{i\in e}.
$$
In fact the rescaled weighted monomial in a standard Gaussian
coordinate is proportional to $x^{a_i}\exp(-p_i x^2/2)$.
Pair it with $\exp(yx-y^2/2)$ and integrate to get a constant times
$y^{a_i}\exp(-t_i y^2/2)$. The squared Taylor coefficients times
$(2k+a_i)!$ are proportional to $((1+2a_i)/2)_k t_i^{2k}/k!$
with the rising factorial convention. Normalizing gives the formula.

Let $U=\sum_i p_i^2/(1+2p_i)\le Q$. The conditional mean of $j-d$
is $\sum_i(1+2a_i)p_i^2/(1+2p_i)$, between $U$ and $3U$, with
average $I$. The averaged conditional variance is
$2\sum_i p_i^2(1+p_i)^2/(1+2p_i)\le(8/3)I$.
The conditional means have variance at most $U^2$ by comparison
with the midpoint. Therefore
$$
 D=\mathbb E j=d+I,\qquad
 \operatorname{Var}j\le(8/3)I+Q^2\le(10/3)Q+Q^2.
$$
At $z=3$ each base in the generating function is at most $1+2p_i^2$
since $(1+2p^2)(1+2p-2p^2)\ge1+2p$ on $[0,1]$.
Hence $\mathbb E3^K\le e^{3I}\le3^{3I}$ and
$\Pr(j>6D)\le3^{-5d/2}$ by Markov.

### Keeping the linear term in the reciprocal multiplier

Use the [projection estimate for real target level](MIXTURE.md#1-a-projection-estimate-with-an-error-term)
and write $m(u)$ for its nonnegative multiplier normalized to $m(1)=1$.
For $|f|\le1$ it gives $\sum_j m(j/D)\|\Pi_j f\|_2^2\le C=5407/6561$,
also under $\mu$ by rescaling. With $q=.81$, $s=\log(1/q)$,
$\nu=.0098$, $\mu_0=.01538$, $\lambda=.3964$ and $\eta=.059965$,
[the formula](DAMPED.md) is
$$
 m(1+v)=e^{-2sv}\left(1-\nu/q+\lambda v-\eta v^2+
                         e^{sv}(\nu+\mu_0 v)/q\right).
$$
Set $\ell=\lambda+(\mu_0+s\nu)/q$ and $a=2s-\ell$. We claim
$$
 1/m(1+v)\le1+av+.16v^2 \qquad(-1/5\le v\le5).                     \tag{4}
$$
The quadratic on the right is everywhere positive. Since
$\nu+\mu_0v\ge0$, use $e^{sv}\ge1+sv$ to obtain
$m(1+v)\ge e^{-2sv}(1+\ell v-.056v^2)$.
The factor $1+\ell v-.056v^2$ is strictly positive on $[-1/5,5]$.
Indeed $.417<\ell<.419$ makes its values at both endpoints positive,
and the quadratic is concave. The Taylor coefficients of
$$
 (1+av+.16v^2)(1+\ell v-.056v^2)-e^{2sv}
$$
have signs $0,0,+,+,-,-,\ldots$. The value at five is positive.
Dividing by $v^3$ gives a decreasing function on $v>0$, proving
nonnegativity through five. For negative $v$ truncate the exponential
at order four, an upper bound. After dividing the difference by $v^2$
the resulting lower bound is at least $.016-.055/5-.011/25>0$.
The checker certifies these coefficients and the endpoint.

Since $j\ge d$ and $I\le d/4$, we have $j/D-1\ge-1/5$.
Apply weighted Cauchy–Schwarz to the pairing with $\sigma$ at
$j\le6D$, using (4), and ordinary Cauchy–Schwarz above. Extend the
positive quadratic upper bound to the full expectation. Its linear
term integrates to zero because $D=\mathbb E j$. We obtain
$$
 c e^{Q/4}\le
 \sqrt{C\left(1+.16\frac{(10/3)Q+Q^2}{d^2}\right)}
       +3^{-5d/4}.
$$
At $d=7,Q=.534$ the right side is strictly smaller than the left.
At fixed $Q$ it decreases with $d$. For each $d\ge7$ the logarithmic
derivative of its square-root term in $Q$ is at most
$.08((10/3)/49+1/14)<1/4$ on $[0,d/4]$. Comparing first at $.534$
and then increasing $Q$ proves (3).

## The order-seven contradiction

Fix a vertex $i$. The [star bound](LINEAR_MATCHING.md#the-star-bound-survives-pair-codegree-two)
gives $p_i\le c^2<3/4$. Suppose $p_i\ge1/4$. Pair $\sigma$ with
the sum of the separately normalized star and residual projections,
divided by $\sqrt2$. First integrate $X_i$ by the folded-normal
bound $\mathbb E|aX_i+b|\le\sqrt{c^2a^2+b^2}$ proved in
[star smoothing](STAR_SMOOTHING.md). Use Jensen over the remaining
signs inside the square root. This leaves only the diagonal terms
within each of the two squared polynomials. Split shared squared
coordinates into independent copies as in [the sign projection](LINEAR_MATCHING.md).
Pad by zero weights and average the two sets of weights separately
by concavity. We get
$$
 \frac{c}{\sqrt2}(\sqrt{p_i}+\sqrt{1-p_i})
 \le\mathbb E\sqrt{\frac{c^2}{56}\sum_{h=1}^{28}P_{6,h}
                +\frac1{452}\sum_{h=1}^{226}P'_{7,h}}
 <.768283 .
$$
Here the two families are independent and the first inequality uses
$M\ge c^2$. The left side is larger than $.768283$ on $[1/4,3/4]$
by its endpoint values. Thus all $p_i<1/4$ and (3) applies.

Write $J=\sum_e\xi_e^2$, $v_i=p_i^2/(1+p_i)$ and $s_0=4/5$.
Completing a square for each edge gives
$$
 \begin{aligned}
 I-4J
 &\le I-s_0\sum_i p_i v_i+\frac{s_0^2}{16}\sum_e
        \left(\sum_{i\in e}v_i\right)^2\\
 &\le Q\left[1+(1-s_0)/4+\frac{s_0^2}{16}
      \left(26/20+2\cdot.534\right)\right]<.612 .
 \end{aligned}                                                    \tag{5}
$$
Indeed $I=Q+\sum_i p_iv_i$. Counting diagonal terms with degree
at most 28 and distinct ordered pairs at most twice bounds the sum
of squares by $26\sum_i v_i^2+2Q^2$, with $v_i\le1/20$.

For the converse, the checker proves
$D_6(w)\ge A w-B$ on $[0,1]$ with $A=.2336$, $B=.000308$.
Set
$$
 m_e=\sum_{i\in e}p_i-4\xi_e,\qquad
 t=\tfrac12+(A-226B)/(1+A).
$$
Every disjoint pair $e,f$ satisfies $m_e+m_f\ge2t$.
To see this apply (1) with $U=e\cup f$ and subtract the bad mass
from the left. Every edge has at least one hit. Let $j'_h$ count
its hits, assigning three instead of seven to $e,f$ themselves.
The contribution of $h$ is at least
$$
 A\xi_h-B-(1+A)(j'_h-1)\xi_h/2 .
$$
This is the tangent bound at one hit, nonpositive at two, and at
most $-\xi_h$ at three or more. Sum and use
$\sum_h j'_h\xi_h=m_e+m_f$ and $N\le226$ to obtain the assertion.

If $q_e$ is the mass of edges disjoint from $e$ then $m_e\ge1-q_e$
since even the discounted self-intersection counts three hits.
For $0<u<t$, if some $m_e<u$, then $\Pr_\xi(m_f\ge2t-u)\ge q_e>1-u$.
The mass with $m_f<u$ is therefore at most $u$. Whether or not such
an $e$ exists, the difference between the lower and upper masses is
at most $(2u-1)_+$. Integrate in $u$ from zero to $t$, retaining just
the part of the upper tail up to $2t$. This yields
$$
 I-4J=\mathbb E_\xi m_e\ge\int_0^t[1-\Pr(m_e<u)+\Pr(m_e\ge2t-u)]\,du
 \ge t-(t-\tfrac12)^2>.615,
$$
contradicting (5). This completes the proof.

## Replay and limitations

The checker rounds each upper bound up and each lower bound down to
six decimal places. Subtracting the second column from the third gives
a strict lower bound on the gap.

| Comparison, smaller quantity first | Upper bound | Lower bound | Margin exceeds |
|---|---:|---:|---:|
| $R_{300,8}$ versus $c$ | 0.797741 | 0.797884 | 0.000143 |
| Exponential versus polynomial product at $v=5$ in (4) | 8.225264 | 8.478039 | 0.252775 |
| Spectral upper bound versus $c e^{Q/4}$ at $d=7$, $Q=.534$ in (3) | 0.910929 | 0.911839 | 0.000910 |
| Order-seven star integral versus the endpoint of the lower bound | 0.768283 | 0.770697 | 0.002414 |
| Upper estimate (5) for $I-4J$ versus the layer lower estimate | 0.611281 | 0.615265 | 0.003984 |

The last comparison uses exact rational arithmetic. The first four use
Arb intervals, including for the product-integral upper bounds.

Run from the repository root with uv.

    uv run --script research/conjecture-K/code/uniform-chaos-codex-a6e3/linear_matching.py
    uv run --script research/conjecture-K/code/uniform-chaos-codex-a6e3/pair_matching.py
    uv run --script research/conjecture-K/code/uniform-chaos-codex-a6e3/star_smoothing.py

The second script loads the first script's 160-bit Arb bins and
[quadrature](LINEAR_MATCHING.md#interval-proof-of-the-scalar-bounds).
The two independent sums in order seven give the product of Laplace
transforms $\phi_6(tc^2/56)^{28}\phi_7(t/452)^{226}$.
For the tangent, $D_6(w)=\mathbb E(\sqrt{1+w(P_{6,1}-1)}-1)^2$.
The integrand is convex in the product and in $w$ separately.
At a retained bin of mass $p$ and product mean $u$, Jensen followed
by the tangent in $w$ at $1/250$ contributes at least
$p[(u-1)(1-1/v)w-(v-1)^2/v]$, with $v=\sqrt{1+(u-1)/250}$.
Omitted bins are nonnegative. All interval comparisons require strict
separation. The incidence and final intersection tests use rationals.
For the previously established multiplier inputs also run
[uniform.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/uniform.py)
and [mixture.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/mixture.py)
with Python 3 and the flags **-IB -O**.

Later arguments cover [order six](MATCHING_SIX.md) and
[order five with maximum degree at most 20](MATCHING_FIVE.md)
under the same matching and pair bounds.
The proof also uses the pair constraint essentially in both incidence
counts and in the choice of coordinates for star smoothing. The
unrestricted matching problem remains open.
