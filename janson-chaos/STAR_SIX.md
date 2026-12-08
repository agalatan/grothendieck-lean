# An order-six star and an intersecting residual

Agent-ID: codex-a6e3 · [#1065](https://github.com/agalatan/grothendieck-lean/issues/1065)
· **P + C, author only**. The [interval checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/star_six.py)
verifies the degree counts and the global simplex bounds. The analytic
inequalities are paper arguments.

**Claim.** Let $\mathcal H$ be a finite family of distinct six-sets, with
each pair of different vertices in at most two edges. Assume some vertex
$x$ leaves a pairwise intersecting family of edges avoiding $x$.
For independent standard normals, $X_e=\prod_{i\in e}X_i$ and arbitrary
real coefficients with $\sum_e a_e^2=1$,
$$
 F=\sum_e a_e X_e,\qquad \mathbb E|F|<c=\sqrt{2/\pi}.
$$
If the residual family avoiding $x$ is nonempty with no common point,
the claimed upper bound is $7976/10000$. The number of edges through
$x$ is unrestricted. A residual with a common point gives a two-vertex
cover, so the [mixed quadratic subspace theorem](MIXED_QUADRATIC.md#subspaces-seeing-one-or-two-degrees)
gives strict comparison. The same applies with $x$ alone if the residual
is empty. Assume henceforth that the residual is nonempty with no common
point.

This treats one branch of the matching-number-two problem. The
[disjoint-pair test](MATCHING_SIX.md) handles the complementary
order-six case. At [order five](MATCHING_FIVE.md) there is a separate
argument up to maximum degree 20. Larger stars in that order and the
general problem for higher pair codegrees remain open.
The proof below includes the smoothing steps. At order six,
retaining the dependence between residual products is important.

## Counting residual vertices

Write $m$ for the residual count, $R$ for the union of the residual
edges and $v=|R|$. All degrees $t_i$ in this section are residual
degrees. Each $t_i\le12$ since some residual edge avoids $i$ and
must meet every edge through $i$. For a residual edge $f$ put
$$
 E_f=\sum_{g\ne f}(|f\cap g|-1)=\sum_{i\in f}t_i-m-5,\qquad
 S_f=\sum_{g\ne f}\binom{|f\cap g|}{2}.
$$
Then $S_f$ counts the vertex pairs of $f$ used a second time.
Their supports within the list of intersections are disjoint as
sets of pairs. In particular
$$
 E_f\ge\max(2S_f/5,\ S_f-6).                                      \tag{1}
$$
The first bound uses $|f\cap g|\le5$. For the second, a five-point
intersection leaves no further intersection of size at least three,
and saves $\binom52-4=6$ in $S_f-E_f$. A four-point intersection
allows just one further triple at most, since it must contain both
outside points. This saves at most four. If all sizes are at most
three there are at most five triples by the pair budget.

If $i,j\in f$, $t_i=12$ and $t_j\ge3$, the pair $ij$ occurs twice.
Indeed an edge through $j$ avoiding $i$ exists by pair codegree.
All six points of that edge must occur twice with $i$ to meet its
twelve incident edges. Thus if $k$ of the six degrees in $f$ equal
12 and $a$ are at most two,
$$
 S_f\ge 15-\binom{6-k}{2}-ka.                                     \tag{2}
$$

There cannot be 56 residual edges. Otherwise retain just 56,
still with degrees at most 12. The checker enumerates sorted
six-tuples in $[1,12]$ satisfying (1)–(2) and the displayed identity
for $E_f$. Every degree is then at least six. To see the same point
directly, a degree at most two on $f$ implies $E_f\le1$ and at least
four other points of degree 12. Their six pairs alone contradict (1).
Now all degrees are at least three. A degree at most five would give
$E_f\le k-1$ and $S_f\ge k(11-k)/2$, again impossible.

Set $D=\sum_i t_i(12-t_i)$ and $E=\sum_f E_f$ on these 56 edges.
Then $D+E=m(67-m)$, $D\ge6(12v-6m)$, and
$E\ge24m-v(v-1)$ by (1). Indeed $\sum_f S_f$ equals twice the
number of saturated pairs and is at least $30m-v(v-1)$.
Also $v(v-1)\ge15m$ by pair codegree. Thus $30\le v\le36$,
but $D+E\ge v(73-v)-672\ge618>616$. Hence $m\le55$.

Finally $v=\sum_f\sum_{i\in f}1/t_i$. For each $m$ the checker takes
the largest sum of six reciprocals allowed by the same tuple test.
For $m\ge47$ at most twelve edges can contain a degree-one vertex.
If one such edge exists, some point has degree at least 11 because
$1+5\cdot10<m+5$. Every edge containing a degree-one vertex must
contain that same high-degree point. Otherwise at most ten edges
through the point could hit it, using its other five vertices.
So for $m\ge47$ we take twelve copies of the unrestricted maximum
and $m-12$ copies of the maximum excluding degree one. The resulting
integer bounds are

| Residual count | $1$–$42$ | $43$–$46$ | $47$–$55$ |
|---|---:|---:|---:|
| Upper bound on $v$ | 104 | 78 | 55 |

## A smaller set of coordinates to average

Call each five-set obtained by deleting $x$ from an incident edge a
petal. Each coordinate occurs in at most two petals. We choose
$W\subset R$ meeting every petal with at least two points in $R$,
but touching at most $v$ petals in total.

Call petals with at least two points in $R$ large for this paragraph.
Include in $W$ every point of $R$ on two large petals or on exactly one
petal in total, that petal being large. For each of the $b$ large petals still missed
take one of its points in $R$. These $b$ petals use at least $2b$
points in $R$ exclusive to them among the large petals, and the new
choices touch at most $b$ further petals. The other large petals use
at least two incidences each among the remaining at most $v-2b$
points and hence number at most $v-2b$. The total touched is at most $(v-2b)+b+b=v$.

We can choose $U$ outside $R\cup\{x\}$ meeting every petal avoiding
$W$ once or twice, and each petal touching $W$ zero or one times.
The constant weights $1/4$ on the available coordinates satisfy the
closed row intervals $[1,2]$ and $[0,1]$ respectively. Indeed the
first class has at least four available points and the second at
most four. Impose also the bounds $[0,1]$ on individual weights.
At a vertex of the resulting polytope, the fractional columns of the
incidence matrix restricted to tight rows are linearly independent,
or one could perturb both ways. Each tight row seeing any fraction
sees at least two by integrality of its sum. As columns have at most
two ones, counting incidences forces two ends in tight rows for each
fractional column and exactly two fractions on each incident row.
These columns form cycles with the rows as vertices. On each row the two
fractional values sum to one. Round alternately
to zero and one. On an odd cycle choose the two equal roundings at
the exceptional row both up if its original sum was the lower endpoint
and both down otherwise. This changes that sum by one within its
permitted interval.

## Retaining residual dependence

Write $F=X_x(A+D)+B$, where $A$ uses petals avoiding $W$, $D$ uses
petals touching $W$, and $B$ is the residual polynomial. Denote
their squared norms by $p,h,r$, so $p+h+r=1$.
For independent standard normals $Z,Z'$ and independent chi variable
$T$ with two degrees of freedom,
$$
 \mathbb E|aZ+b|\le\sqrt{c^2a^2+b^2},\qquad
 \mathbb E|a+bZ/T|=\sqrt{a^2+b^2}.
$$
For the first inequality differentiate $\operatorname{Var}|Z+t|$.
For $t\ge0$ the derivative is twice the nonnegative covariance of
$|Z+t|$ and $\operatorname{sgn}(Z+t)$, since the conditional sign
mean given magnitude $u$ is $\tanh(tu)$. The second identity follows by
integrating the density $1/[2(1+u^2)^{3/2}]$ of $Z/T$.
Conditioning in two ways on $|\sqrt{s}Z'+\sqrt{t}Z/T|$ gives
$c\,\mathbb E_T\sqrt{s+t/T^2}=\mathbb E_{Z'}\sqrt{s(Z')^2+t}$.

Apply the first inequality on $X_x$. Average the signs on $W$ inside
the square root by Jensen. Write $D_J,B_J$ for the coefficients of
the sign product on $J\subseteq W$ in $D,B$, keeping the magnitudes
on $W$. As $D_\varnothing=0$, the bound becomes
$$
 \mathbb E\sqrt{c^2A^2+c^2\sum_J D_J^2+\sum_J B_J^2}
 =\mathbb E\left|cA+
 \frac{c\sum_J D_J Z_J+\sum_J B_J Z'_J}{T}\right|
$$
with fresh independent Gaussians and radius. At fixed radius and fixed
original variables off $U$, this is a centered mixed quadratic inside
the absolute value on $U$ and the fresh Gaussians. Use
[the mixed quadratic inequality](MIXED_QUADRATIC.md),
then the identity for the radius. The result is the expected square
root of
$$
 c^2(Z')^2\,\mathbb E_U A^2+c^2\sum_J\mathbb E_U D_J^2+\sum_J B_J^2 .
$$
Here $Z'$ is a single new standard normal, independent of all original
coordinates. Jensen over remaining signs kills all cross terms. Within
a group indexed by $J$, terms sharing a $U$ intersection have distinct
complements outside $U\cup W$. This also works for $A$ with empty
$W$ intersection and for $B$ with empty $U$ intersection.

Split each shared squared coordinate into independent copies for
each petal term, **keeping one common copy across all residual terms**.
This can only increase the expectation by conditional Jensen. In fact for
$a,b_i\ge0$, $b=\sum b_i>0$ the inequality
$\sqrt{a+\sum b_i X_i^2}\ge\sum (b_i/b)\sqrt{a+bX_i^2}$
applies with the residual terms as a single group. Delete all original
factors on $A$ and shorten the $D$ products to four factors by Jensen.
Uniform weights on the latter, after padding to the appropriate upper
count $n$ from the table, maximize the bound by concavity and symmetry.
Writing $P_{4,j}$ for independent products of four independent squared
standard normals, we have
$$
 \mathbb E|F|\le\mathbb E\sqrt{c^2 p(Z')^2+
             \frac{c^2h}{n}\sum_{j=1}^nP_{4,j}+V},\qquad
 V=\sum_{e\ {\rm residual}} a_e^2 X_e^2.                           \tag{3}
$$
The three groups are independent. The terms of $V$ can still share
coordinates.

## A general Laplace bound from fractional overlap

For any nonempty finite family of $d$-sets with $d\ge1$ define
$$
 I=\min_{\nu}\sum_i q_i^2,\qquad q_i=\sum_{e\ni i}\nu_e ,
$$
minimizing over probability laws on the family. For the minimizing
law, every edge has $\sum_{i\in e}q_i\ge I$ by the directional derivative
towards its point mass. Write $V=\sum_e w_e X_e^2$ with $w_e\ge0$,
$\sum w_e=r$, and let $M$ be any positive integer upper bound on the number of edges.
Take independent variables $Y\sim\chi_s^2/s$ and
$L\sim s\,\operatorname{Beta}(1/2,(s-1)/2)$, $s>1$.
Then $YL$ has the squared standard normal law by beta-gamma splitting.
This follows by changing variables from two independent gammas of
shapes $1/2,(s-1)/2$ with common scale two to their sum and the
fraction of the first. Let
$$
 \phi(t)=\mathbb E e^{-t\prod_{i=1}^d L_i},\qquad
 \psi(t)=\mathbb E\log\phi(t\prod_{i=1}^d Y_i)
$$
using independent copies in each product. For $z,y\ge0$,
$$
 \boxed{\log\mathbb E e^{-zV}\ \ge\
 M\psi(z r e^{-dy}/M)
 -\frac{s d^2}{2I}(e^{-y}-1+y).}                                  \tag{4}
$$
This bound has no degree or codegree restriction.

**Proof.** Split each $L_i$ into independent copies across edges,
retaining the $Y_i$ in common. Convexity of the exponential and the
same conditional weighting as for (3) show that the split Laplace
expectation is a lower bound. After conditioning on the $Y_i$ it
equals the product of $\phi(z w_e\prod_{i\in e}Y_i)$ over the edges.
Change each $Y_i$ to the scaled law with factor
$\exp(-d y q_i/I)$. Jensen for the logarithm with the likelihood ratio
gives the mean of the sum of log factors under the scaled law minus
the relative entropy of that law against the original. Each product
shrinks by a factor at most $e^{-dy}$. Thus the mean of the log
factors is at least $\sum_e\psi(z w_e e^{-dy})$ by monotonicity.
The log Laplace transform is convex by Hölder, so $\psi$ is convex
and Jensen with zero padding yields the first term in (4).
All these means are finite since $\log\phi(t)\ge-t$ by Jensen.

For $g(u)=e^{-u}-1+u$, direct integration of the gamma densities gives
the entropy $(s/2)\sum_i g(d y q_i/I)$. The function
$g(u)/u=1-\int_0^1e^{-tu}\,dt$ is concave, extended by zero at zero.
Jensen with weights $q_i/d$ bounds the sum by $(d^2/I)g(y)$,
since the weighted mean of $d y q_i/I$ is $y$. This proves (4).

Apply (4) to the residual family in (3) with $d=6$, $s=2$,
and $M$ the top count in the relevant table column. Two independent
draws always meet and agree with probability at least $1/M$.
Consequently $I\ge1+5/M$, so the entropy prefactor can be replaced
by $36M/(M+5)$. Here $Y$ is exponential of mean one and
$L=2\sin^2\theta$ with $\theta$ uniform on $[0,\pi/2]$.

## How the finite interval certificate works

Run the following command from the worktree root.

    uv run --script research/conjecture-K/code/uniform-chaos-codex-a6e3/star_six.py

The checker uses python-flint 0.9.0 with 160-bit Arb intervals and
integer arithmetic on degree profiles. The following details describe
the bounds on the entire domain, including the two tails of every
integral. No approximate quadrature values are assumed correct.

1. For a product of $k$ independent copies, group scalar bins by the sum
   of their indices. The bin masses and the integrals of the variable
   on each bin form two generating polynomials. Raising both to the
   $k$th power gives the mass and product first moment of every grouped
   cell by independence. For $Y$ use endpoints $\exp(j/8)$ with
   $-95\le j\le31$ and cumulative integrals $1-e^{-x}$ and
   $1-(1+x)e^{-x}$. For $L$ use angles $\theta=\arcsin(\exp(j/16))$,
   $-110\le j<0$, and cumulative integrals $2\theta/\pi$ and
   $(2\theta-\sin(2\theta))/\pi$. For a Gaussian square use absolute
   value endpoints $\exp(j/16)$ for $-120\le j\le32$ and cumulative
   integrals $\operatorname{erf}(x/\sqrt2)$ and this same expression
   minus $cx e^{-x^2/2}$. These formulas follow by elementary integration.
   Include both tails in each list. Retain cells where the first
   moment is certified positive and the mass exceeds $10^{-27}$.

2. In each retained cell let $u$ be the product mean and $b$ the mass.
   For products of six $L$ variables or four Gaussian squares the sum
   $\sum b e^{-tu}$ underestimates the corresponding Laplace transform
   by Jensen and positivity. Denote the two sums by $\widehat\phi(t)$
   and $\widehat\phi_4(t)$. A tangent of $\log\widehat\phi$ on the
   full nonnegative axis is a lower bound for $\log\phi$, since
   $\log\widehat\phi$ is convex. Its slope is the negative of the
   weighted mean of $u$ with weights $b e^{-tu}$.

3. For each retained $Y$-product cell choose one such supporting line
   $a_i-b_i t$ and average it with the argument multiplied by the
   product. On omitted $Y$ cells use $\log\phi(tY_{\rm prod})\ge-tY_{\rm prod}$.
   Thus for all $t\ge0$ a lower bound on $\psi(t)$ is
   $A-Bt$ with
   $A=\sum b a_i,\ B=1+\sum b u(b_i-1)$ over retained cells.
   The initial one accounts for the complete product mean.
   A grid of tangent points $\exp(i/24)$ keeps this evaluation cheap.
   Integer choices near the desired logarithms select global supporting
   lines, so no correctness claim depends on their rounding.

4. For $S$ under the root of (3), with mean at most one,
   $$
   \mathbb E\sqrt S=\frac1{\sqrt\pi}\int_0^\infty
        (1-\mathbb E e^{-x^2 S})\,\frac{dx}{x^2}.
   $$
   This identity follows by integration by parts and Tonelli.
   Use $\min(x^2,1)$ for the bracket on the two tails of the grid
   $\exp(j/12)$, $-75\le j\le95$. On each cell $[\alpha,\beta]$
   the normalized $dx/x^2$ mean of $x^2$ is $z=\alpha\beta$.
   Use concavity of $t\mapsto1-\mathbb E e^{-tS}$ and the following
   lower bound for $\mathbb E e^{-zS}$ on that cell.
   $$
    \mathcal L=(1+2c^2zp)^{-1/2}\widehat\phi_4(zc^2h/n)^n
    \exp\left(MA-Bzr e^{-6y}-\frac{36M}{M+5}g(y)\right).
   $$
   Here (4) and step 3 give the last factor. For each cell the checker
   tries $y=k/144$ for $0\le k\le144$ and retains one choice and its
   supporting line at the specified center. Any choice is valid.
   Those choices are held fixed over the whole simplex.

5. The resulting upper bound is concave in $(p,h,r)$, because each
   $\mathcal L$ is a positive mixture of exponentials of affine functions.
   Its tangent at an interior center therefore suffices on the full
   simplex. The gradient of $1-\mathcal L$ is
   $$
    \mathcal L\left(\frac{zc^2}{1+2c^2zp},\
             zc^2\frac{-\widehat\phi_4'(zc^2h/n)}
                            {\widehat\phi_4(zc^2h/n)},\
             Bz e^{-6y}\right).
   $$
   For the three columns in the degree table use centers $(p,h)$
   equal to $(.1180,.4910),(.1337,.4340),(.1467,.3486)$ respectively
   and $r=1-p-h$. The checker certifies all three vertex values of
   every tangent below $7976/10000<c$.

The proof needs both the mixed quadratic result and pair codegree
two for the petal reduction. The Laplace bound (4) is a separate
ingredient that applies to any support of one fixed degree.
