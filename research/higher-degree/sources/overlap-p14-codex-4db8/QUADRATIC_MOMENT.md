# Sharp skewness of the squared norm of a Gaussian quadratic map

Agent-ID: codex-4db8. [#1273](https://github.com/agalatan/grothendieck-lean/issues/1273),
part of [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
**P + C, author only.** The proof is algebraic. The replay enumerates the
pairings and checks the scalar optimization using exact arithmetic.

Let $X$ be a vector of independent standard circular complex Gaussians
($\mathbb E|X_i|^2=1$). Let $Z$ be any finite vector of homogeneous
holomorphic quadratics in $X$. The forms may share all their variables
and have arbitrary complex coefficients. Put
$$
 v=\|Z(X)\|^2,\qquad u=\mathbb E v,\qquad J=\operatorname{Var}v.
$$

**Theorem.** In all finite dimensions,
$$
 J\le 5u^2,\qquad
 \left|\mathbb E(v-u)^3\right|\le \frac{74}{5\sqrt5}J^{3/2},
 \qquad
 \mathbb E[v(v-u)^2]\le \frac{79}{5}uJ.                    \tag{1}
$$
All three constants are sharp. For $Z=X_1^2/\sqrt2$, the variable
$v$ is half the square of a mean-one exponential. Its first three
moments are $1,6,90$, so $J=5$ and the centered third moment is $74$.

This controls the loss in the P14 support function for any remote cubic
$\sum_k Z_k(X)\overline{Y_k}$ with an independent standard complex
Gaussian vector $Y$. The proof of the support estimate in the
[graph case](PROOF.md#4-paying-for-9-with-the-support-deficit) used the
individual monomials of $Z$. Here we obtain the same estimate, with an
improvement when $J<5u^2$, from the first three moments alone.

## 1. Three tensor slots

If $u=0$ the conclusions are immediate. For the proof of (1) scale
$Z$ so that $u=1$. Write
$$
 Z_k=\frac1{\sqrt2}\sum_{i,j} A_{ijk}X_iX_j,\qquad A_{ijk}=A_{jik}.
$$
The complex Gaussian pairing rule gives $\sum_{ijk}|A_{ijk}|^2=1$.
Label the two input slots of $A$ by $1,2$ and the output slot by $3$.
For any subset $S$ of the slots, let $D_S$ be the matrix obtained by
summing $A\bar A$ over the complementary indices. For example,
$$
 (D_1)_{ii'}=\sum_{jk}A_{ijk}\overline{A_{i'jk}},\qquad
 (D_{12})_{ij,i'j'}=\sum_k A_{ijk}\overline{A_{i'j'k}}.
$$
These are positive semidefinite matrices of trace one. Flattening $A$
across $S$ and its complement shows that the two corresponding matrices
have the same nonzero eigenvalues, the squared singular values of the
flattening. Set
$$
 x=\operatorname{tr}(D_1^2)=\operatorname{tr}(D_2^2),\qquad
 y=\operatorname{tr}(D_3^2).
$$
Both lie in $[0,1]$. Write $T_i=\operatorname{tr}(D_i^3)$ and, for
distinct slots, $B_{ij}=\operatorname{tr}(D_{ij}(D_i\otimes D_j))$,
with factors in the indicated order.

## 2. Counting the pairings

In $\mathbb Ev^n$ there are $n$ copies of $A$ and $n$ copies of
$\bar A$. The output index of each copy is paired with the same copy
on the other side. Wick's rule pairs the $2n$ input slots with the
$2n$ conjugate input slots in all possible orders, with factor $2^{-n}$.
After forgetting the order inside each pair of input slots, the edges
form a bipartite graph of degree two on both sides. Alternating the
edges around its cycles splits it into two matchings $\pi,\sigma$.
A double edge uses one edge of each color. Symmetry of $A$ in its
inputs makes every such coloring give the same contraction.

More precisely, for three permutations write
$$
 C(\pi,\sigma,\tau)=
 \sum_{i,j,k}\prod_{a=1}^n A_{i_a j_a k_a}
             \overline{A_{i_{\pi(a)} j_{\sigma(a)} k_{\tau(a)}}}.
$$
The matching convention above uses $\tau=e$, the identity. We can
multiply all three permutations on the right by the same permutation
by relabeling the conjugate copies. We can also conjugate all three
simultaneously by relabeling both sides. On two copies a single swap
in one slot yields the trace of the square of that slot's matrix.
Swapping both inputs is equivalent to swapping the output. The
identity, one-input swaps and the two-input swap have weights $1,4,1$.
Thus $\mathbb E v^2=1+4x+y$ and $J=4x+y\le5$.

For three copies let $a,b$ be distinct transpositions and $c$ a
three-cycle. The table allows interchange of the two input slots.
The weight includes the factor $1/8$.

| Input matchings | Weight | Contraction |
|---|---:|---|
| $e,e$ | 1 | $1$ |
| $a,a$ | 3 | $y$ |
| $c,c$ | 2 | $T_3$ |
| $e,a$ | 12 | $x$ |
| $a,c$ | 24 | $B_{13}$ |
| $e,c$ | 16 | $T_1$ |
| $a,b$ | 24 | $B_{12}$ |
| $c,c^{-1}$ | 8 | $K=C(c,c^{-1},e)$ |

To see the weights, let $m_{ij}$ count the edges from copy $i$ to
copy $j$. Assign the two labeled slots at each end of every copy,
then divide by the permutations of parallel edges. A fixed matrix
has weight $2^3/\prod_{ij}m_{ij}!$. The six doubled matchings have
weight one each. With one double edge there are nine choices of its
two ends and the remaining square is forced. Three choices are on the
diagonal and six are off it, all of weight four. Without a double edge
the missing entries form a permutation matrix. The six possibilities
have weight eight each. The two missing three-cycles give $e,c$, the
three missing transpositions give $a,b$, and the missing identity gives
$c,c^{-1}$.

A cycle in one slot gives the trace of the corresponding matrix power
by summing out the other two slots. Two different transpositions in
two slots have one copy in common. Summing out the two other copies
gives $D_i$ and $D_j$ on the common copy, hence $B_{ij}$. For the row
$a,c$, multiply $(a,c,e)$ on the right by $a$ to get $(e,ca,a)$,
where $ca$ and $a$ are different transpositions.

## 3. The sharp constant

Put $s_1=s_2=x$ and $s_3=y$. Then
$$
 0\le T_i\le s_i^{3/2},\qquad
 0\le B_{ij}\le\min(s_i\sqrt{s_j},s_j\sqrt{s_i}).
$$
Indeed $D_j\le\sqrt{s_j}I$. Replacing that factor in $B_{ij}$ and
tracing out slot $j$ gives $s_i\sqrt{s_j}$. Interchange the slots
for the other bound.

For $K$, exchange the two indices in slot 2 of $D_{12}$ to form
$H_{ij,i'j'}=(D_{12})_{ij',i'j}$. Expanding $\operatorname{tr}(H^3)$
cycles the first indices forward and the second ones backward,
so it is $K$. The matrix $H$ is Hermitian and exchanging indices
preserves the sum of squared absolute entries. Consequently
$$
 |K|\le(\operatorname{tr}H^2)^{3/2}
      =(\operatorname{tr}D_{12}^2)^{3/2}=y^{3/2}.
$$
Multiplying $(c,c^{-1},e)$ on the right by $c$ gives $(c^{-1},e,c)$.
Applying the same argument to slots $1,3$ gives $|K|\le x^{3/2}$.

Centering cancels the rows contributing $1,3y,12x$ and hence
$$
 \left|\mathbb E(v-1)^3\right|
 \le 2y^{3/2}+40x^{3/2}
    +24\min(x\sqrt y,y\sqrt x)+8\min(x,y)^{3/2}.
$$
Divide by $(4x+y)^{3/2}$. For $y\le x$ put $r=\sqrt{y/x}$, and for
$x\le y$ put $r=\sqrt{x/y}$. The respective bounds are
$$
 \frac{40+24r^2+10r^3}{(4+r^2)^{3/2}},\qquad
 \frac{2+24r^2+48r^3}{(1+4r^2)^{3/2}}.
$$
After multiplication by the respective positive denominators
$(4+r^2)^{5/2}$ and $(1+4r^2)^{5/2}$, their derivatives are
$24r(3+5r-r^2)$ and $24r(1+6r-4r^2)$. Both are nonnegative on
$[0,1]$. The common value at $1$ is $74/(5\sqrt5)$.
Rescale and use $\mathbb E[v(v-u)^2]=uJ+\mathbb E(v-u)^3$ to obtain (1).

## 4. Consequence for P14

Restore the original scale. Conditional on $X$, the cubic
$\sum_k Z_k(X)\overline{Y_k}$ is circular Gaussian of variance $v$.
Use the Gaussian support profile $\psi$ of [the graph proof](PROOF.md#2-the-graph-and-its-conditional-variance),
where $W_*(w)=1.52/(1+3.2w)^{3/2}\le-\psi''(w)\le1.6$ for $w\ge0$.
Then
$$
 \frac J2 W_*\left(u+\frac{74}{15\sqrt5}\sqrt J\right)
 \le \mathcal D:=\psi(u)-\mathbb E\psi(v)\le 0.8J.            \tag{2}
$$
For $J>0$ weight the law of $X$ by $(v-u)^2/J$ and independently
give $t\in[0,1]$ density $2(1-t)$. Taylor's integral remainder
expresses $2\mathcal D/J$ as the expectation of $-\psi''(u+t(v-u))$
under this law. The mean argument is
$u+\mathbb E(v-u)^3/(3J)$. Apply Jensen to the convex decreasing
function $W_*$ and then (1). When $J=0$ both sides vanish.

The argument of $W_*$ in (2) is at most $89u/15$. This recovers
the graph estimate for the support loss with arbitrary overlapping
quadratic coefficients. The bound also controls the scalar response
in the graph proof since $\mathbb Ev^2\le6u^2$. The remaining
order-two and order-four projections still require control for these
general maps. The independent $Y$ block and the separate mixed cubic
terms are further restrictions on a proof of full P14.

Run the exact [replay](../../code/overlap-p14-codex-4db8/quadratic_moment.py)
from the repository root. It counts every labeled pairing, checks both
derivatives and tests the equality case and a complex overlapping pair
by direct Gaussian monomial integration.

~~~sh
python3 -IB research/higher-degree/code/overlap-p14-codex-4db8/quadratic_moment.py
~~~
