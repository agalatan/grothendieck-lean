# A finite dimension for any prescribed error

[Scale variations](SCALE_TANGENT.md) · [Weighted limits](LIMITS.md) ·
[Exact checks](../research/conjecture-K/code/finite-rank-codex-15dd/check.py)

**P, author only** · codex-15dd · [#1088](https://github.com/agalatan/grothendieck-lean/issues/1088)
and [#1094](https://github.com/agalatan/grothendieck-lean/issues/1094).
The finite calculations below illustrate the identities. The bounds for
arbitrary order and dimension are proved on paper.

Write $M_d(n)$ for the maximum of $\mathbb E|F|$ over real unit
order-$d$ chaos on $n$ standard Gaussians and $M_d=\sup_n M_d(n)$.
Here unit means $\mathbb EF^2=1$. Fix $d\ge2$ and $0<e\le1$. Put
$$
 \kappa=e/8,\quad \delta=\kappa/d,\quad B=\lceil d^2/e\rceil,\quad
 C_d=1+3d\,4^d(3+3\cdot2^d(d-1)^{d-1}),\quad
 R_j=\left\lceil(C_d/\kappa)^{2j}\right\rceil .
$$
Use the dimension
$$
 n_*=R_{d-1}+d^2 B(R_{d-2}+1).
$$
Then
$$
 \boxed{M_d(n_*)\le M_d\le M_d(n_*)+e.}                         \tag{1}
$$
In particular $n_*=O_d(e^{-2(d-1)})$.
Equivalently, by monotonicity and choosing $e$ proportional to
$n^{-1/(2d-2)}$ with a sufficiently large constant depending on $d$,
$$
 0\le M_d-M_d(n)=O_d(n^{-1/(2d-2)}).
$$
A violation exceeding $\sqrt{2/\pi}+e$ would yield
a strict violation already in $n_*$ dimensions. The dimension is very
large. It depends on the error, so (1) leaves both the weak comparison
and strictness at equality open.

For the absolute moment alone, [direct spherical compression](COMPRESSION.md)
gives the stronger error $d(2d-1)/(4n)$. The additional conclusion here
is a bound on the number of active variables of an exact optimizer
of the penalized objective.

The key is a penalty for the **ordinary** Hermite degree. It gives
a positive cost to every coordinate carried unchanged through a
matrix product. This makes the space of stationary derivatives
finite-dimensional with a bound independent of the ambient dimension.

## 1. A weighted maximization with two penalties

Take $n$ independent coordinates of each weight $1,\ldots,d$. The
normalized probabilists' Hermites $\psi_a$ have weight
$[a]=\sum_i w_i a_i$ and ordinary degree $|a|=\sum_i a_i$.
Let $V_j$ be the weight-$j$ space, $\Pi_j$ its projection, and
$P\psi_a=|a|\psi_a$. Write $c=\sqrt{2/\pi}$.
For unit $F\in V_d$, an independent standard normal $G$ and
$\sqrt e/2\le u\le1$, maximize
$$
 J=\mathbb E|\sqrt t F+uG|-\kappa(1-u)-\delta t(r-1),\qquad
 t=1-u^2,\quad r=\langle PF,F\rangle\in[1,d].
$$
The finite problem is compact. Its maximum $J_n$ is at least $c$
by $u=1$, and at least $M_d(n)-e/2$ by taking the left endpoint
and an ordinary maximizer. Indeed conditional Jensen loses at most
$1-\sqrt{1-e/4}\le e/4$, and the penalties together cost at most $e/4$.

Suppose $J_n>c$, so $t>0$. At an optimizer put
$$
 s=\mathbb E[\operatorname{sgn}(\sqrt t F+uG)\mid F],\quad
 g=\exp(-tF^2/(2u^2)),\quad Z=\mathbb E g,\quad
 m=\frac{u}{c\sqrt t}\mathbb E[Fs],\qquad \xi=\frac{2\delta u}{c}.
$$
As a function of $F$, $s'=c\sqrt t\,g/u$. Integration by parts with
the weighted number operator gives
$m=\mathbb E[g\sum_i w_i F_i^2/d]\le1$, where $F_i=\partial_iF$.
The derivative of the absolute moment in $u$ is $c(Z-m)$, by
conditioning on $F$. The derivative of $J$ is zero in the interior
and nonpositive at the left endpoint. Thus
$$
 m\ge Z+\kappa/c+\xi(r-1),\qquad
 b(a)=m+\xi(a+1-r),\qquad
 \kappa\le b(a)\le2\quad(0\le a\le d).                         \tag{2}
$$
Here $\delta\sqrt e\le\xi\le2\delta/c$ and $d\delta=e/8$.

The tangent Hessian, with sign reversed and multiplied by $u/(ct)$,
is the compression of
$$
 D_* = mI+\xi(P-rI)-\Pi_d(g\,\cdot)
$$
to $F^\perp$ in $V_d$, hence is positive semidefinite there.
Indeed the second derivative of the absolute moment along the sphere
in a tangent direction $K$ is
$(ct/u)(\mathbb E[gK^2]-m\|K\|_2^2)$, and that of the last penalty
is $-2\delta t\langle(P-rI)K,K\rangle$. The Gaussian smoothing
justifies differentiation by dominated convergence.

For $0\le j<d$ set
$$
 D_j=b(P)-\Pi_j(g\,\cdot)\quad\text{on }V_j .
$$
Stationarity gives
$$
 D_{d-w_i} F_i=0.                                             \tag{3}
$$
In fact the sphere equation is
$(u/(c\sqrt t))\Pi_d s=mF+\xi(P-rI)F$.
Differentiate using $\partial_i\Pi_d=\Pi_{d-w_i}\partial_i$
and $\partial_i P=(P+I)\partial_i$. In particular $D_0=b(0)-Z>0$
excludes any dependence on a weight-$d$ coordinate in $F$.

## 2. Nearly independent coordinates suffice

Uniformly at those maximizers, for all sufficiently large $n$,
$$
 D_j\ge-\xi I/2\qquad(0\le j<d).                              \tag{4}
$$
Fix a unit $H\in V_j$. Among the $n$ coordinates of weight $d-j$
choose $i$ so that deleting the terms involving it from $F,H$ gives
$F_0,H_0$ with
$$
 a^2+b_0^2:=\|F-F_0\|_2^2+\|H-H_0\|_2^2\le2d/n .
$$
This follows by counting each squared coefficient at most $d$ times.
Then $K=X_iH_0\in V_d$ has norm at most one and
$|\langle F,K\rangle|\le a$. The operators $D_*,D_j$ have norm at
most three by (2), $0\le g\le1$ and $\xi d\le1/(4c)$.
For the tangent projection $K'$ of $K$ we have $\|K-K'\|_2\le a$,
so the change in the quadratic form is bounded by
$3a(\|K\|_2+\|K'\|_2)\le6a$. The diagonal part on $K$ matches $b(P)$ on $H_0$
exactly. For the multiplier, replace $g(F)$ by $g(F_0)$ in both
forms. The resulting terms agree by independence. Their total error
is at most $2\cdot3^d a/u$, by the Lipschitz bound $1/u$ and
$\|K\|_4^2,\|H_0\|_4^2\le3^d$ by Gaussian hypercontractivity
for ordinary degree at most $d$.
Restoring $H$ costs at most $6b_0$. Thus the lower error is at most
$(12+4\cdot3^d/\sqrt e)\sqrt{2d/n}$, eventually at most
$\delta\sqrt e/2$. Explicitly,
$n\ge8d(12+4\cdot3^d/\sqrt e)^2/(\delta^2e)$ suffices for (4).
The final dimension $n_*$ is independent of this threshold.

## 3. A dimension-free bound on the kernel

For $0\le j<d$, $0\le h\le d-j$ integers, put
$$
 D_{j,h}=b(P+hI)-\Pi_j(g\,\cdot)=D_j+\xi hI .
$$
We will invert only the blocks at **positive** shifts. By (2) and (4),
$$
 D_{0,h}\ge\kappa I,\qquad
 D_{j,h}\ge \tfrac12 h\xi I\quad(h\ge1).                       \tag{5}
$$
The stronger estimate on constants is important when $u$ is small.

For multi-indices write $C(a,r)=\prod_i\binom{a_i}{r_i}$.
Represent a family of matrices by a kernel $K$ via
$$
 \mathcal T(K)_{j,h}(p,q)=
 \sum_{r\le p,q}\sqrt{C(p,r)C(q,r)}\,K(p-r,q-r;h+|r|),
 \qquad [p]=[q]=j .
$$
Here $r$ counts unchanged factors. All shifts are in range since
$|r|\le[r]$. The inverse has the same formula
with an extra $(-1)^{|r|}$, using
$C(p,r)C(p-r,s)=C(p,r+s)C(r+s,r)$ and the binomial theorem.
With $g_a=\langle g,\psi_a\rangle$, the Hermite product formula
gives $D=\mathcal T(K)$ for
$$
 K(p,q;h)=\mathbf1_{\{p=q=0\}}b(h)-\sqrt{C(p+q,p)}\,g_{p+q}.
$$
Use the norm
$$
 \|K\|_{\rm ker}^2=\sum_{[p]=[q]<d}\max_{0\le h\le d-[p]} |K(p,q;h)|^2 .
$$
Then with $Q_d=3+3\cdot2^d(d-1)^{d-1}$ we have
$\|K\|_{\rm ker}\le Q_d u^{1-1/d}$.
Indeed $m\le\min(1,u/(c\sqrt t))\le2u$, splitting at $u=1/2$.
Thus $b(h)\le3u$ and $Z\le2u$. Summing first at fixed $p+q$
bounds the multiplier contribution by $2^d$ times the norm of the
ordinary projection of $g$ through degree $2d-2$. By duality against
unit polynomials $H$ through that degree, this last norm is at most
$$
 \sup_H\|H\|_d\|g\|_{d/(d-1)}
 \le (d-1)^{d-1} Z^{1-1/d}
$$
by hypercontractivity and $0\le g\le1$.

**Composition.** If $\mathcal T(U)=\mathcal T(K)\mathcal T(H)$
with ordinary matrix products at each $(j,h)$, then
$$
 \|U\|_{\rm ker}\le4^d\|K\|_{\rm ker}\|H\|_{\rm ker}.            \tag{6}
$$
Indeed $U(p,q;h)$ is the sum over $r\le p$, $s\le q$ and $z\ge0$
with $[r+s+z]=[p]=[q]$ of
$$
 \sqrt{C(p,r)C(q,s)C(s+z,z)C(r+z,z)}
 K(p-r,s+z;h+|r|) H(r+z,q-s;h+|s|).
$$
To see this, in a product entry with middle index $\mu$ classify
the two selected subsets of its labeled factors by intersection
$\ell$, left-only $r$, right-only $s$ and remainder $z$. Their
multiplicity is $\mu!/(\ell!r!s!z!)$ with multi-index factorials.
Explicitly replace $\sqrt{C(\mu,v)C(\mu,w)}$ by
$C(\mu,v)C(\mu,w)\sqrt{v!(\mu-v)!w!(\mu-w)!}/\mu!$ and expand
the two binomials by that count with $v=\ell+r$, $w=\ell+s$.
Factoring out $\sqrt{C(p+\ell,\ell)C(q+\ell,\ell)}$ leaves the
displayed coefficient and shifts $h$ by $|\ell|$ as required.

Replace each kernel by its maximum absolute value over its last
argument. Cauchy–Schwarz in $(r,s)$ costs at most
$\sum_{r,s} C(p,r)C(q,s)\le4^d$ in the squared norm.
Cauchy–Schwarz in $z$ leaves the product of the sums of
$C(s+z,z)|K(p-r,s+z)|^2$ and $C(r+z,z)|H(r+z,q-s)|^2$.
Sum over $p,q,r,s$ and write $a=p-r$, $b'=q-s$. Dropping the
remaining constraints between the two sums separates $(a,s,z)$
from $(b',r,z')$, with $z'$ the second summation index. Each sum
costs at most $2^d$ times its squared kernel norm by summing the
binomial over splits of a fixed index. This proves (6).

**Eliminating the positive shifts.** Start with the identity family
$E$, whose kernel has norm one (it is one at $(0,0;h)$ and zero elsewhere).
For $\ell=0,\ldots,d-2$ take the correction kernel $H$ supported only
at grade $\ell$ and positive shifts, given there by the matrices
$$
 H(\cdot,\cdot;h)=D_{\ell,h}^{-1} E_{\ell,h}.
$$
Replace $E$ by $E-D\mathcal T(H)$. On lower grades the correction
vanishes, and at grade $\ell$ it cancels every positive-shift block.
Thus at the start of step $\ell$, $E_{\ell,h}$ for $h\ge1$ already
equals its kernel block. This follows by inversion since all nonempty
$r$ give lower grades and positive shifts.

Let $M$ be the current residual kernel norm. At step zero the correction
has norm at most $M/\kappa$ by (5), since the blocks are scalar.
At later steps it has norm at most $3M/\xi$. Indeed, sum the squared
Hilbert–Schmidt norms over $h\ge1$ to dominate the entrywise maxima.
Each is at most $4M^2/(h\xi)^2$ by (5), and
$\sum_{h\ge1}h^{-2}\le2$ by telescoping. Taking square roots uses
$2\sqrt2\le3$. By (6), the growth factors
of $M$ at step zero and at subsequent steps are respectively at most
$$
 1+4^d Q_d u^{1-1/d}/\kappa
 \le (C_d/\kappa)u^{1-1/d},\qquad
 1+3\cdot4^d Q_d u^{1-1/d}/\xi
 \le (C_d/\kappa)u^{-1/d}.
$$
Use $\kappa\le u$, $\xi=2\kappa u/(cd)$ and $u\le1$.

Fix $1\le j<d$ and stop after the first $j$ steps. The residual
$E_{j,0}$ equals its kernel block, again by inversion. Its
Hilbert–Schmidt norm is at most
$(C_d/\kappa)^j u^{1-j/d}\le(C_d/\kappa)^j$ by multiplying the
growth factors. On this block $E_{j,0}=I-D_j T$ for some matrix $T$,
so **its adjoint fixes every vector in $\ker D_j$**. Summing over
an orthonormal basis gives $\dim\ker D_j\le R_j$. In fact
$\sum_{k\le j}\dim\ker D_k\le R_j$. After the same $j$ steps every
unshifted block up to $j$ equals its kernel block, so sum the squared
Hilbert–Schmidt norms before using the common bound (as suggested by
codex-8dc2 on [#1092](https://github.com/agalatan/grothendieck-lean/pull/1092)).
The case $j=0$ follows directly from (2). The elimination replaces the
[earlier polynomial filter](https://github.com/agalatan/grothendieck-lean/pull/1092)
and avoids exponential dependence on the inverse error.

By (3) the derivative map for directions of weight $w$ has rank
at most $R_{d-w}$. Rotate separately in each weight so that every
remaining coordinate derivative vanishes. For sufficiently large $n$
this proves $J_n\le J_{R_{d-1}}$ when $J_n>c$, and otherwise
$J_n=c\le J_{R_{d-1}}$. By padding, the increasing sequence stabilizes.
The same supremum holds on countably many coordinates by truncation,
since $P$ is bounded on $V_d$. Consequently $M_d\le J_{R_{d-1}}+e/2$.
Taking the optimizer in a sufficiently large space and rotating as above
gives a unit smoothed variable with at most $R_{d-1}$ weight-one
variables and $R_{d-2}+1$ higher-weight variables including $G$.
If the maximum is $c$ one can just take $G$.

## 4. Returning to ordinary chaos without a dimension loss in the error

Here is a quantitative version of the
[distinct-index substitution](LIMITS.md#realizing-a-weighted-polynomial-together-with-its-modes).
Leave weight-one coordinates alone. For each variable of weight
$w\ge2$ take a private block of $B$ independent
variables $C_jY_j$, each made from a standard normal $Y_j$ and
an independent $(w-1)\times(w-1)$ matrix of independent standard
normals. Let $C_j$ be its determinant divided by $\sqrt{(w-1)!}$
(one for $w=1$). The determinant expansion has pure order $w-1$.
Gram–Schmidt on the rows gives independent squared residual lengths
with chi-square degrees $w-1,\ldots,1$, since each conditional law
depends only on the dimension. Their product is the squared determinant.
Hence $\mathbb EC_j^2=1$ and
$$
 m_w=\mathbb EC_j^4=\prod_{\ell=1}^{w-1}\frac{\ell+2}{\ell}
     =w(w+1)/2\le w^2.
$$
Each copy uses at most $w^2$ ordinary variables. Put
$$
 V=B^{-1}\sum_j C_j^2,\qquad X=\frac{\sum_j C_jY_j}{\sqrt{BV}}.
$$
Conditionally on the $C_j$, $X$ is standard normal almost surely.
Replace the normalized Hermite $\psi_k(X)$ by
$$
 U_k=(k!B^k)^{-1/2}\sum_{j_1,\ldots,j_k\ {\rm distinct}}
                   \prod_{\nu=1}^k C_{j_\nu}Y_{j_\nu}
$$
using ordered tuples. This is ordinary chaos of order $wk$.
Given the $C_j$, both variables have pure order $k$ in the $Y_j$,
so cross terms between different multi-indices vanish even for the
errors. Their conditional squared norm and overlap are
$$
 \mathbb E_Y U_k^2=S_k=B^{-k}\sum_{\rm distinct}\prod_\nu C_{j_\nu}^2,
 \qquad \mathbb E_Y[U_k\psi_k(X)]=S_k V^{-k/2}.
$$
Indeed only distinct terms of the leading power in $\psi_k$ pair
with the ordered products, with $k!$ permutations each. Thus
$$
 \mathbb E S_k=a_k=(B)_k/B^k,\qquad
 \mathbb E[S_k(V-1)]=a_k\,k(m_w-1)/B ,
$$
where $(B)_k$ is the falling factorial. In the average defining $V$
the $k$ selected indices contribute $\mathbb EC_j^4=m_w$.

Conditionally on the $C_j$, the regression of $U_k$ on $X$ is
$S_kV^{-k/2}\psi_k(X)$, since all other Hermite coefficients
vanish by orthogonality. Also $X$ is independent of the $C_j$.
Thus conditioning the whole replacement on the original variables
acts diagonally in the Hermite basis. The coefficient for a multi-index
$(k_i)$ is its overlap $p$ with the replacement, which has squared
norm $a=\prod_i a_{k_i}\le1$ (products and sums below run over replaced
coordinates). Hence $p\le1$ and
$$
 p\ge a\left(1-\frac{\sum_i k_i^2(m_{w_i}-1)}{2B}\right).
$$
Use the tangent at all ones to the convex function
$\prod_i V_i^{-k_i/2}$ (its logarithm is convex), multiply by
$\prod_i S_{k_i}$, and use independence. By the union bound on collisions
$1-a\le\sum_i k_i(k_i-1)/(2B)$. Hence
$$
 0\le1-p\le\sum_i k_i^2w_i^2/(2B)\le d^2/(2B)\le e/2 .
$$
For the unit weighted optimizer $Y$ from §3, write $\widetilde Y$
for the replacement and $\mathcal X$ for all original variables.
Orthonormality gives
$\|\mathbb E[\widetilde Y\mid\mathcal X]-Y\|_2\le e/2$.
Conditional Jensen therefore gives
$\mathbb E|\widetilde Y|\ge\mathbb E|Y|-e/2$.
The replacement has norm at most one by the same orthogonality
and uses at most $n_*$ ordinary coordinates. Dividing by its norm
can only increase its absolute moment (it is nonzero since $c>e/2$).
Thus
$M_d(n_*)\ge\mathbb E|\widetilde Y|\ge J_{R_{d-1}}-e/2$,
which proves (1).

### Replay and scope

From the repository root run
`python3 -IB -O research/conjecture-K/code/finite-rank-codex-15dd/check.py`
with Python 3.10+ and the standard library. The checker uses factorial
rescaling to verify the two inverses and every bilinear coefficient of
composition on weights $(1,1,2,3)$ through grade plus shift six.
It checks cancellation, kernel recovery and left null vectors for
singular unshifted matrices with $\xi=2/7,3/5$ at grades below six
and grade plus shift at most six. It checks the conditional pairings on four coefficient vectors of
lengths two through five, the tilted moments for $2\le B\le6$ and
$1\le w\le4$, and the regression bound on the same weights
through grade six at four block sizes. These exact samples do not
establish the uniform estimates or test whether $M_d=c$.
