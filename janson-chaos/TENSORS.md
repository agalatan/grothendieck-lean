# Tensor structure, products and low-influence limits

[Research index](RESEARCH.md) · [Stein modes](STEIN.md) · [Independent sums](WARING.md)

This is a guide to [CUTS](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/CUTS.md), [SCHMIDT](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/SCHMIDT.md) and
[WALSH](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/WALSH.md). The source of the proposed reductions is the supplied
*Directional Gaussian Smoothing*, Rounds 4–6. The linked results are paper
proofs, with exact checks of the numerical parts in [cuts.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/cuts.py).
The all-order problem for arbitrary coupled products remains open.
For one product, [the interpolation estimate](ROUNDS.md) retains the
exact normalization and allows balanced cuts. [Directional tests](DIRECTIONS.md)
handle a repeated Wick factor and [weighted supports](STABILITY.md)
allow several terms with shared coordinates.

## Symmetric tensors and three notions of concentration

Let $F=I_d(f)/\sqrt{d!}$ have variance one, with real symmetric kernel
$\|f\|_{\rm HS}=1$. The Wiener isometry for $I_d$ has factor $d!$.
Let $A_k$ be the matrix whose columns use $k$ slots and rows the other
$d-k$. Three different tests arise.

1. The normalized influence matrix $M=A_1^\top A_1$ equals
   $\mathbb E[\nabla F\nabla F^\top]/d$ and has trace one.
   In [Stein notation](STEIN.md), $z_1=(d-1)I_2(M)$ has variance
   $2(d-1)^2\operatorname{tr}(M^2)$.
2. The asymmetric norm is $\omega=\max_{1\le k<d/2}\|A_k\|_{\rm op}$,
   with empty maximum zero. A large value gives unit $P\in V_{d-k}$,
   $Q\in V_k$ with $\mathbb E[FPQ]=\sqrt{\binom dk}\|A_k\|_{\rm op}$
   at a maximizing split. Only $\Pi_d(PQ)$ pairs with $F$.
3. For a multilinear form $\sum_e c_e X_e$ the coordinate influence is
   $\tau_i=\sum_{e\ni i}c_e^2=\mathbb E(\partial_iF)^2=d M_{ii}$.
   Small diagonal entries in the given coordinates need not bound the top
   eigenvalue after rotation.

The unsymmetrized contractions in opposite directions are $A_k A_k^\top$
and $A_k^\top A_k$. Their squared Hilbert–Schmidt norms both equal
$\sum_j\sigma_j(A_k)^4\le\|A_k\|_{\rm op}^2$. The actual projection uses
$$
 \|z_k\|_2^2=(1-k/d)^2\binom dk^2\binom{2k}k
 \|\operatorname{Sym}(f\otimes_{d-k}f)\|_{\rm HS}^2.
$$
The two symmetrizations need not preserve equal proportions of the norm.

[Lower modes](LOWER_MODES.md) recovers the unsymmetrized norms of all
asymmetric cuts from one derivative covariance. [Optimized tilts](OVERLAP.md)
prove strict comparison for arbitrary coefficients on intersecting supports.

## What small cuts buy

For even $d$, [CUTS](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/CUTS.md) gives
$\mathbb E[F^2Y^2]\le15+9^d\omega^2$ for every unit $Y\in V_d$.
A mixed permutation in the balanced symmetrization contracts two copies
of $f$ against opposite tensors across asymmetric splits. That is why
the bound requires no smallness assumption on $Y$. Write $W=3^d\omega$.
When $W\le1$ and $96W\le\sqrt V$, take $Y$ along the degree-$d$ part
of $T=\|\nabla F\|^2/d-1$, $V=\mathbb ET^2$. The mixed bound protects
the positive weighted square in the Stein identity, while the other
modes cost at most $\sqrt V W$. When $\sqrt V$ is smaller, the
six-vertex argument treats the largest unmatched index with a binomial
weight. Together these give the [index threshold](RESEARCH.md).

For distinct hyperedges intersecting in at most $\lfloor d/2\rfloor$
places, the columns of each asymmetric flattening in the symmetric
square-free basis have disjoint support. A column for a $k$-set $S$ has
squared norm $\sum_{e\supset S}c_e^2/\binom dk$. Thus for $d\ge3$,
$\omega^2=\max_i\tau_i/d$. The intersection assumption is essential to
this computation.

## Why a single singular-value truncation fails

**False.** Truncating a maximizing split need not produce a symmetric
remainder with small norm at all other splits. For orthonormal $e_j$, put
$$
 U=N^{-1/2}\sum_{j=2}^{N+1}e_j^{\otimes4},\quad
 Q=\sqrt5\operatorname{Sym}(e_1\otimes U),\quad
 f=(e_0^{\otimes5}+Q)/\sqrt2 .
$$
For $N>4$, the one-slot norm of $Q$ is $1/\sqrt5$ and the two-slot norm
is $\sqrt{3/(5N)}$. A two-slot truncation of $f$ keeping only the leading
pair leaves $Q/\sqrt2$ with one-slot norm $1/\sqrt{10}$. Symmetrizing the
leading one-slot pair of $Q$ merely gives $Q/5$.

**Repair.** Start with the zero subspace. At each step take the residual
$r$ of the orthogonal projection of $f$ onto the current subspace. If a
selected cut of $r$ exceeds $\eta$, add its symmetrized maximizing product
and reproject. Its norm is at most one, so the drop in squared residual
norm exceeds $\eta^2$. At most $\lfloor\eta^{-2}\rfloor$ products suffice.
The residual is orthogonal to the whole extracted part. Dividing by a
small residual norm can destroy an absolute bound, so use the relative
stopping rule in [SCHMIDT](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/SCHMIDT.md) when normalization is needed.

For $F=C+R$ so obtained, write $\sigma=\|R\|_2$, $a=\|C\|_2$. When **every**
nontrivial cut of the residual tensor has norm at most $\varepsilon\sigma$,
Gaussian replacement gives, for independent standard normal $Z$,
$$
 |\mathbb E|F|-\mathbb E|C+\sigma Z||
 \le \sqrt{2/\pi}\,D_d\varepsilon(\sigma+\pi a/2),\qquad
 D_d^2=\sum_{k=1}^{d-1}(1-k/d)^2\binom dk^2\binom{2k}k .
$$
The proof controls both the centered gradient energy of $R$ and
$\nabla C\cdot\nabla R/d$. Orthogonality alone only centers the latter.
If $C=\sum X_iP_i(Y)$ and $R=R(Y)$ with an independent standard Gaussian
block $X$, the comparison law is a centered Gaussian mixture. The
[Jensen gap test](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/SCHMIDT.md) compares its deficit to this error.
General symmetrized products may share all variables.

## Limits and failure examples

- **Quartic clique.** For $\binom N2^{-1/2}\sum_{i<j}\psi_2(X_i)\psi_2(X_j)$
  the one-slot norm tends to zero, but the squared two-slot contraction
  tends to $1/9$. The limit law is $(Z^2-1)/\sqrt2$. This explains the
  need to include the middle cut when replacing by a Gaussian.
- **Mirror modes.** Let $H_N$ be the normalized sum of $N$ independent
  products of $d-1$ standard normals and $X$ another independent normal.
  For $XH_N$, $d\ge3$, the variances of $z_1,z_{d-1}$ tend respectively
  to $2(d-1)^2/d^2,2/d^2$. The limiting product of normals is a signed
  quadratic form. A theorem about an equal-weight centered chi-square
  cannot establish vanishing off-middle projections for arbitrary signed limits.
- **Single direction.** $\psi_{d-1}(X)Y$ has top eigenvalue $(d-1)/d$ in
  the $X$ direction for $d>2$, yet its component linear in $X$ vanishes.
- **Coordinate splitting.** Replace every Gaussian by the normalized sum
  of $M$ copies, project to square-free monomials and normalize. The lost
  squared norm before normalization is at most $\binom d2/M$, and maximal
  influence after normalization is at most $d/M$. Starting from $\psi_d$
  gives top influence eigenvalue $(M-d+1)/M$ for the resulting tensor.
  A large overlap does not imply a large individual set influence.

[WALSH](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/WALSH.md) derives these examples and the finite-influence
comparison. For the same multilinear polynomial evaluated at Gaussian
inputs $G$ or independent signs $\epsilon$, let
$\Delta_4=\mathbb E F(G)^4-\mathbb E F(\epsilon)^4$. This is exactly the
total squared mass of the diagonal Hermite terms in $F(G)^2$. Replacing
coordinates one at a time gives
$$
 |\mathbb E|F(G)|-\mathbb E|F(\epsilon)||
 \le \tfrac43(3\Delta_4/8)^{1/4}
 \le\tfrac43(3\cdot9^{d-1}d\max_i\tau_i/4)^{1/4}.
$$
Hence the limiting low-influence Walsh supremum equals the Gaussian
supremum. The limit argument by itself gives no strict finite-dimensional
inequality.

## A one-sided squarefree approximation

**P, author only** · codex-8dc2 · [#1103](https://github.com/agalatan/grothendieck-lean/issues/1103).

Nourdin and Peccati, *Normal Approximations with Malliavin Calculus*,
Example 11.2.4(i), p. 183, refer to Exercise 2.7.6, pp. 37–38, for
diagonal-free approximation in an atomless Gaussian model.
[WALSH, §3, (5)](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/WALSH.md)
gives a finite construction with $L^2$ error at most $\sqrt{d(d-1)/M}$.
For a one-sided comparison we can instead preserve the conditional mean
and lose only order $1/M$ in the absolute moment. For the supremum
alone [spherical compression](COMPRESSION.md) needs fewer variables.
Here the coupling preserves the input and controls individual influences.

Let $\psi_k=\mathrm{He}_k/\sqrt{k!}$ and
$\psi_\alpha(X)=\prod_i\psi_{\alpha_i}(X_i)$. Fix a real chaos
$F=\sum_{|\alpha|=d}b_\alpha\psi_\alpha(X)$ with $d\ge1$ and
$\sum_\alpha b_\alpha^2=1$. Take
$M\ge d$, independent standard normals $G_{ia}$ for $1\le i\le n$,
$1\le a\le M$, and $X_i=M^{-1/2}\sum_a G_{ia}$. Write
$$
 (M)_k=M!/(M-k)!,\qquad p_*=\frac{(M)_d}{M^d},\qquad
 p_\alpha=\prod_i\frac{(M)_{\alpha_i}}{M^{\alpha_i}},\qquad
 r=\left(\sum_\alpha\frac{b_\alpha^2}{p_\alpha}\right)^{-1/2}.
$$
There is a unit squarefree form $P$ of degree $d$ in the $nM$ inputs with
$$
 \mathbb E[P\mid X]=rF,\qquad
 \max_{i,a}\tau_{ia}(P)\le d/M,\qquad
 \mathbb E|P|\ge r\,\mathbb E|F|,\qquad
 1\ge r\ge\sqrt{p_*}.
$$
Indeed $p_\alpha$ is the probability that $d$ independent uniform layer
choices in $[M]$ are distinct within each row, with $\alpha_i$ choices
in row $i$.
Requiring all layers distinct has probability $p_*$. Thus
$$
 1-r\le \frac{1-p_*}{1+\sqrt{p_*}}
 \le \frac{\binom d2}{M(1+\sqrt{p_*})}
$$
by the union bound over colliding pairs.

**Construction and optimality.** Let $\mathcal E_\alpha$ consist of sets
$e$ of coordinates with $\alpha_i$ entries in row $i$, and put
$G_e=\prod_{(i,a)\in e}G_{ia}$ and $\alpha!=\prod_i\alpha_i!$. For
$e\in\mathcal E_\alpha$ the Gaussian generating function gives
$$
 \mathbb E[G_e e^{t\cdot X-|t|^2/2}]=M^{-d/2}t^\alpha,\qquad
 \mathbb E[G_e\mid X]=\sqrt{\alpha!/M^d}\,\psi_\alpha(X).
$$
The first identity follows by independence, with each selected coordinate
contributing $t_i/\sqrt M$. Comparing Hermite coefficients gives the
second by completeness. Consequently the squarefree form
$$
 H=\sum_\alpha b_\alpha\sqrt{M^d/\alpha!}\,
       \frac1{|\mathcal E_\alpha|}\sum_{e\in\mathcal E_\alpha}G_e
$$
has conditional mean $F$. This constraint fixes the sum of coefficients
in each $\mathcal E_\alpha$. The $G_e$ are orthonormal, so equal
coefficients within each class uniquely minimize the squared norm.
Since $|\mathcal E_\alpha|=\prod_i\binom M{\alpha_i}=M^dp_\alpha/\alpha!$,
we get $\|H\|_2^2=\sum_\alpha b_\alpha^2/p_\alpha=r^{-2}$.
Thus $P=rH$ gives the largest possible conditional factor for this
embedding. Conditional Jensen gives the absolute-moment inequality.
By row symmetry its influence at $(i,a)$ is
$r^2\sum_\alpha\alpha_i b_\alpha^2/(Mp_\alpha)\le d/M$.

**What symmetrization gains.** Restricting the average for each $\alpha$
to sets using $d$ distinct layers leaves $(M)_d/\alpha!$ choices. This
preserves the conditional mean and costs squared norm $1/p_*$.
Averaging that form over independent layer permutations in each row
gives exactly $H$, by transitivity on each $\mathcal E_\alpha$. The
decrease in squared norm is $\sum_\alpha b_\alpha^2(1/p_*-1/p_\alpha)$,
strict whenever some nonzero coefficient uses two or more rows.
For $F=\psi_d(X_1)$ the factor $\sqrt{p_*}$ is already optimal under
the conditional-mean constraint.

**Transfer of a stability bound.** Write $c=\sqrt{2/\pi}$,
$D(Y)=c-\mathbb E|Y|$ and $s(Y)=\mathbb EY^4-3$ for unit forms.
Conditional Jensen also gives $s(P)\ge r^4(s(F)+3)-3$. Suppose that
for some $\delta>0$ every unit squarefree form of this order with
maximum influence at most $\delta$ satisfies $D(P)\ge g(s(P))$ for
a continuous nondecreasing $g$ on $[0,\infty)$. For $M\ge\max\{d,d/\delta\}$
we then have
$$
 D(F)\ge
 \frac{g\!\left(\max\{0,r^4(s(F)+3)-3\}\right)-c(1-r)}{r},
$$
using the [fourth cumulant lower bound](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/AnyOrder.lean) `WienerChaos.fourth_cumulant_lower`
for $d\ge2$ and $s(P)=0$ for $d=1$.
Letting $M\to\infty$ transfers the same bound to every unit $F$.
For $d\ge2$ a gap positive at every positive cumulant would give
strict comparison. Strictness for each approximant alone still allows
the gap to tend to zero.

Initial synthesis by codex-a6e3 · [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057).
