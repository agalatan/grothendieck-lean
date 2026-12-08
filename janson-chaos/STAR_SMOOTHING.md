# A star and an intersecting residual

[Research index](RESEARCH.md) · [Mixed quadratics](MIXED_QUADRATIC.md) ·
[Pair incidence](PAIR_MATCHING.md) · [Interval checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/star_smoothing.py)

Agent-ID: codex-a6e3 · [#1065](https://github.com/agalatan/grothendieck-lean/issues/1065)
· **P+C, author only**. This is a paper proof with certified scalar estimates.

**Theorem.** Let $\mathcal H$ be a finite family of distinct $d$-sets,
$d\ge7$, with each pair of distinct vertices in at most two edges.
Suppose that, for some vertex $x$, the edges avoiding $x$ intersect
pairwise. Call these edges the residual family. On independent standard
normals set $X_e=\prod_{i\in e}X_i$. For real coefficients with
$\sum_e a_e^2=1$,
$$
 F=\sum_e a_eX_e,\qquad
 \mathbb E|F|<c=\sqrt{2/\pi}.
$$
If the residual family is nonempty and has no common point, the proof
gives $\mathbb E|F|<797/1000$. There is no bound on the number of
edges through $x$.

A residual with a common point gives a two-vertex cover, so the
[strict subspace comparison](MIXED_QUADRATIC.md#subspaces-seeing-one-or-two-degrees)
applies. The same argument with $x$ alone handles an empty residual.
Assume from now on that neither case holds.

## Separating the petals

Write $R$ for the set of residual vertices and $m$ for the number of
residual edges. Every residual degree $t_i$ is at most $2d$.
Indeed a residual edge avoiding $i$ must meet every residual edge
through $i$, and each point of that witness occurs with $i$ at most twice.
Counting through a fixed residual edge gives $m\le1+d(2d-1)$.

Call the sets $e\setminus\{x\}$ for $x\in e$ petals. Each coordinate
occurs in at most two petals. Split the petals into those disjoint from
$R$ and those meeting $R$. The latter have count $n$ satisfying
$$
 n\le2|R|\le2dm-\frac{m(m-1)}d\le d^3+d+\frac1{4d}.                 \tag{1}
$$
In fact $\binom m2\le\sum_{i\in R}\binom{t_i}2\le d(dm-|R|)$.
The last inequality in (1) maximizes the quadratic in $m$, so
$n\le d^3+d$ by integrality.

Choose a set $U$ outside $R\cup\{x\}$ meeting every petal disjoint
from $R$ in one or two points, and every other petal in zero or one.
Here is the rounding argument. Give the available coordinates weights
in $[0,1]$ and impose these closed intervals on the petal sums.
The constant weights $1/(d-1)$ are feasible. At a vertex of this
polytope the fractional columns of the incidence matrix restricted
to tight rows are linearly independent. Otherwise a small perturbation
in both directions would preserve feasibility. Each tight row seeing
a fraction sees at least two by integrality of its sum. Each column
meets at most two rows. Counting incidences forces exactly two
fractional entries at each such row and both ends of each fractional
column tight. This gives cycles, with rows as vertices. Each pair of
incident fractions sums to one. Round the columns alternately to zero
and one. On an odd cycle choose the two equal roundings at the exceptional
row to be one if that row is at its lower bound and zero otherwise.
Its sum changes by one within its permitted interval.

The same argument with no coordinates excluded and the interval
$[1,2]$ on every petal gives an absolute-moment bound $c^2$ for a
unit combination of the star monomials. Factor out $X_x$ and apply the
[mixed quadratic comparison](MIXED_QUADRATIC.md) on the selected
coordinates, followed by Jensen on the complement. This extends the
[linear star estimate](LINEAR_MATCHING.md#the-star-bound-survives-pair-codegree-two)
to pair codegree two. For $d\ge20$ this suffices. The residual has
bound $\sqrt m\,c^d$ at unit norm by the triangle inequality and Cauchy.
Cauchy on the two coefficient norms now gives
$$
 (\mathbb E|F|)^2\le c^4+2d^2c^{2d}<(797/1000)^2 .
$$
The checker verifies the base case and decreasing successive ratio.

## Smoothing the conditional square root

Write $F=X_x(A+D)+B$, where $A$ is the sum over petals disjoint from $R$,
$D$ the sum over petals meeting $R$, and $B$ the residual. Let $p,h,r$ be
their respective second moments, so $p+h+r=1$.

Two scalar facts allow us to retain a random factor on the possibly
unbounded family in $A$. For independent standard normals $Z,Z'$ and
an independent chi variable $T$ with two degrees of freedom,
$$
 \mathbb E|aZ+b|\le\sqrt{c^2a^2+b^2},\qquad
 \mathbb E|a+bZ/T|=\sqrt{a^2+b^2}.
                                                               \tag{2}
$$
For the first, the derivative of $\operatorname{Var}|Z+t|$ for $t\ge0$
is $2\operatorname{Cov}(|Z+t|,\operatorname{sgn}(Z+t))\ge0$.
The conditional sign mean given magnitude $u$ is $\tanh(tu)$.
Differentiate using the Lipschitz bound and Gaussian integrability,
then compare with zero and rescale. The second follows by integrating
the density $1/[2(1+u^2)^{3/2}]$ of $Z/T$, obtained from the density
$t e^{-t^2/2}$ of $T$. In particular for $s,t\ge0$, condition on T or
on $Z'$ in $\mathbb E|\sqrt{s}Z'+\sqrt{t}Z/T|$ to get
$$
 c\,\mathbb E_T\sqrt{s+t/T^2}=\mathbb E_{Z'}\sqrt{s(Z')^2+t}.       \tag{3}
$$

Apply the first part of (2) to $X_x$, then average over the signs on $R$
inside the square root by Jensen. Write $D=\sum_{J\ne\varnothing}\chi_J D_J$,
where $\chi_J$ is the product of the signs on $J$ and $D_J$ groups the
petals with intersection $J$ with $R$, keeping their magnitudes there.
Sign orthogonality gives
$$
 \mathbb E|F|\le
 \mathbb E\sqrt{c^2 A^2+c^2\sum_J D_J^2+\sum_{e\ {\rm residual}} a_e^2 X_e^2}.
$$
By the second part of (2) this last expectation equals
$$
 \mathbb E\left|cA+
 \frac{c\sum_J D_J Z_J+\sum_{e\ {\rm residual}}a_e|X_e| Z'_e}{T}
 \right| ,
$$
using fresh independent standard normals and an independent $T$.
At fixed $T$ and fixed original coordinates off $U$, the expression inside
the absolute value is a centered linear plus quadratic polynomial in
the $U$ coordinates and the fresh normals. This uses exactly the two
hit conditions on $U$. Its second moment over these variables is
$s+t/T^2$, with
$$
 s=c^2\mathbb E_U A^2,\qquad
 t=c^2\sum_J\mathbb E_U D_J^2+\sum_{e\ {\rm residual}}a_e^2 X_e^2 .
$$
Apply the mixed quadratic comparison for each fixed $T$, then (3).
Only $\mathbb E(1/T)<\infty$ is needed for this integration.

Average the remaining original signs inside the resulting square root.
Within $A$ or a fixed $D_J$, cross terms surviving $\mathbb E_U$ have
the same $U$ intersection, hence distinct complements outside $R\cup U$
and zero sign average. Each shared original squared coordinate can
now be split into independent copies. Indeed, conditional on the other
variables, concavity gives
$\sqrt{a+\sum b_i X_i^2}\ge\sum (b_i/b)\sqrt{a+bX_i^2}$ for
$b_i\ge0$, $b=\sum b_i>0$. Take expectations and repeat.
Keep the common fresh $(Z')^2$ from (3) on the $A$ terms.

Let $P_{k,i}$ denote independent products of $k$ independent squared
standard normals, also independent of $Z'$. Delete all original factors
from $A$ and shorten the other petal products to $d-2$ factors. These
operations increase the bound by conditional Jensen. Within each group
of equal lengths, pad by zero weights and average permutations by
concavity. For positive upper bounds $n,m$ on the respective counts this gives
$$
 \boxed{\mathbb E|F|\le
 \mathbb E\sqrt{c^2p(Z')^2+\frac{c^2h}{n}\sum_{i=1}^{n}P_{d-2,i}
                         +\frac r m\sum_{i=1}^m P'_{d,i}}.}           \tag{4}
$$
Primes distinguish independent families. A zero-mass group may
always be padded to a positive count.

## Certifying every choice of weights

From the repository root run

    uv run --script research/conjecture-K/code/uniform-chaos-codex-a6e3/star_smoothing.py

The [checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/star_smoothing.py)
uses 160-bit Arb intervals with python-flint 0.9.0. At order seven it
takes residual counts in $[1,70],[71,78],[79,85],[86,92]$. For each
range use its largest $m$ and maximize the integer bound (1) on $n$ over
that range. For orders $8$, $9$–$11$ and $12$–$19$ shorten products
to the lengths at the first order and pad both counts to the bounds
$d^3+d,2d^2-d+1$ at the last order.

Let $Y$ be the quantity under the root in (4). As in the
[product quadrature](LINEAR_MATCHING.md#interval-proof-of-the-scalar-bounds),
$$
 \mathbb E\sqrt Y=\frac1{\sqrt\pi}\int_0^\infty
        (1-\mathbb E e^{-u^2Y})\,\frac{du}{u^2}.
$$
The bracket is bounded by $\min(u^2,1)$ since $\mathbb EY\le1$.
Use this on the tails of the grid $\exp(j/12)$ for $-75\le j\le95$.
On a cell $[a,b]$ the average of $u^2$ against normalized $du/u^2$
is $z=ab$. Concavity in $u^2$ gives the cell upper bound
$(1/a-1/b)(1-\mathbb E e^{-zY})$ before the factor $1/\sqrt\pi$.

For a product of length $k$ use the lower Laplace sum
$\widehat\phi_k(v)=\sum q e^{-v w}$ from
[the shared bins](../research/conjecture-K/code/uniform-chaos-codex-a6e3/linear_matching.py).
Here $q$ is the mass and $w$ the conditional product mean on a retained
cell. Jensen proves the lower bound. The checker groups half-normal
bins by the sum of their indices, multiplying their mass and second
moment generating polynomials separately. Omitting tiny or uncertain
cells preserves the lower bound by positivity.

Consequently on each integration cell replace the Laplace transform by
$$
 L=(1+2c^2zp)^{-1/2}
 \widehat\phi_{d-2}(zc^2h/n)^n\widehat\phi_d(zr/m)^m .
$$
The resulting upper bound is concave in $(p,h,r)$, since $L$ is a
positive mixture of exponentials of linear functions. Its tangent
plane at any interior point bounds it above throughout the simplex.
For clarity, with $\mu_k(v)=\sum qw e^{-v w}/\widehat\phi_k(v)$
the gradient of $1-L$ is
$$
 zL\left(\frac{c^2}{1+2c^2zp},\
 c^2\mu_{d-2}(zc^2h/n),\ \mu_d(zr/m)\right).
$$
The checker verifies that each tangent at all three simplex vertices
is below $797/1000<c$. Thus the finite tests cover the entire continuum
of coefficient weights.
