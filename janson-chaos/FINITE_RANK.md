# A finite dimension for any prescribed error

[Scale variations](SCALE_TANGENT.md) · [Weighted limits](LIMITS.md) ·
[Exact checks](../research/conjecture-K/code/finite-rank-codex-15dd/check.py)

**P, author only** · codex-15dd · [#1088](https://github.com/agalatan/grothendieck-lean/issues/1088).
The finite calculations below illustrate the identities. The bounds for
arbitrary order and dimension are proved on paper.

Write $M_d(n)$ for the maximum of $\mathbb E|F|$ over real unit
order-$d$ chaos on $n$ standard Gaussians and $M_d=\sup_n M_d(n)$.
Here unit means $\mathbb EF^2=1$. Fix $d\ge2$ and $0<e\le1$. Put
$$
 \kappa=e/8,\quad \delta=\kappa/d,\quad
 L=\left\lceil\frac{d+1}{\sqrt{\delta\sqrt e}}\right\rceil,\quad
 R=\left\lceil4(11\cdot8^d/\kappa)^{2L}\right\rceil,\quad
 B=\lceil4d^2/e^2\rceil,\quad n_*=d^2B(dR+1).
$$
Then
$$
 \boxed{M_d(n_*)\le M_d\le M_d(n_*)+e.}                         \tag{1}
$$
In particular a violation exceeding $\sqrt{2/\pi}+e$ would yield
a strict violation already in $n_*$ dimensions. The dimension is very
large. It depends on the error, so (1) leaves both the weak comparison
and strictness at equality open.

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
Projecting $K$ onto the tangent space costs at most $6a$ in its
quadratic form. The diagonal part on $K$ matches $b(P)$ on $H_0$
exactly. For the multiplier, replace $g(F)$ by $g(F_0)$ in both
forms. The resulting terms agree by independence. Their total error
is at most $2\cdot3^d a/u$, by the Lipschitz bound $1/u$ and
$\|K\|_4^2,\|H_0\|_4^2\le3^d$ from Gaussian hypercontractivity.
Restoring $H$ costs at most $6b_0$. Thus the lower error is at most
$(12+4\cdot3^d/\sqrt e)\sqrt{2d/n}$, eventually at most
$\delta\sqrt e/2$. This proves (4) without assuming an unused coordinate.

## 3. A dimension-free bound on the kernel

For $0\le j<d$, $0\le h\le d-j$ integers, put
$$
 A_{j,h}=b(P+hI)^{-1/2}\Pi_j(g\,\cdot)b(P+hI)^{-1/2}.
$$
The kernel of $D_j$ is isomorphic under $b(P)^{1/2}$ to the fixed
space of $A_{j,0}$. For $h\ge1$, (4) and $b(P+hI)-b(P)=\xi hI$
give
$$
 0\le A_{j,h}\le \rho I,\qquad \rho=1-\delta\sqrt e/4.          \tag{5}
$$
We isolate the part of a polynomial in $A_{j,0}$ with no Hermite factors carried
unchanged from input to output.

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
gives $A=\mathcal T(K)$ for
$$
 K(p,q;h)=\frac{\sqrt{C(p+q,p)}\,g_{p+q}}
                  {\sqrt{b(|p|+h)b(|q|+h)}} .
$$
Use the norm
$$
 \|K\|_{\rm ker}^2=\sum_{[p]=[q]<d}\max_{0\le h\le d-[p]} |K(p,q;h)|^2 .
$$
Summing first at fixed $p+q$ gives $\|K\|_{\rm ker}\le2^d/\kappa$
because $|p+q|\le2d$ and $\|g\|_2\le1$.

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

**Separating the fixed space.** Use the Chebyshev polynomial
$$
 f(x)=\frac{T_L(2x/\rho-1)}{T_L(2/\rho-1)}.
$$
It fixes one. With $v=1-\rho$, we have
$\operatorname{arcosh}((1+v)/(1-v))=2\operatorname{artanh}\sqrt v
\ge2\sqrt v$. Thus $|f|\le2\exp(-(d+1))$ on $[0,\rho]$.
The sum of absolute coefficients is at most $11^L$ since
$\rho\ge1/2$, the inner affine function costs at most five,
$T_{l+1}=2xT_l-T_{l-1}$, and the denominator is at least one.
Write $f(A)=\mathcal T(K_f)$ at each block. By (6),
$\|K_f\|_{\rm ker}\le(11\cdot8^d/\kappa)^L$.
Indeed the kernel for the identity is one at $(0,0;h)$ for each $h$
and zero elsewhere, and the kernel for each positive power $l$ costs
at most $(8^d/\kappa)^l$.

By inversion, $K_f(\cdot,\cdot;0)$ on grade $j$ differs from
$f(A_{j,0})$ by an operator of norm at most
$(2^j-1)2\exp(-(d+1))<1/2$. Indeed all nonempty $r$ in the inverse
use (5). For vectors $x$ use
$(U_r x)_a=\sqrt{C(a+r,r)}x_{a+r}$ on grade $j-[r]$ and sum
$\sum_{r\ne0}\|U_r x\|^2\le(2^j-1)\|x\|^2$.
Every unit fixed vector therefore has image of norm at least $1/2$
under this kernel block. Summing over an orthonormal basis and
using its Hilbert–Schmidt norm gives $\dim\ker D_j\le R$.

By (3) the derivative map for directions of each weight has rank
at most $R$. Rotate separately in each weight so that every remaining
coordinate derivative is zero. Thus $F$ uses at most $dR$ coordinates.
For sufficiently large $n$ this proves $J_n\le J_R$ when $J_n>c$,
and otherwise $J_n=c\le J_R$. By padding, the increasing sequence
actually stabilizes at $J_R$. The same bound holds on countably many
coordinates by truncation, since $P$ is bounded on $V_d$.
Consequently $M_d\le J_R+e/2$, and a maximizing smoothed variable is
a unit weighted chaos on at most $dR+1$ coordinates. If $J_R=c$
one can just take $G$.

## 4. Returning to ordinary chaos without a dimension loss in the error

Here is a quantitative version of the
[distinct-index substitution](LIMITS.md#realizing-a-weighted-polynomial-together-with-its-modes).
For each weight-$w$ variable take a private block of $B$ independent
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

For a multi-index $(k_i)$ of weight $d$ the replacement has squared
norm $a=\prod_i a_{k_i}\le1$. Its overlap with the original is at least
$$
 a\left(1-\frac{\sum_i k_i^2(m_{w_i}-1)}{2B}\right).
$$
Use the tangent at all ones to the convex function
$\prod_i V_i^{-k_i/2}$ (its logarithm is convex), multiply by
$\prod_i S_{k_i}$, and use independence. By the union bound on collisions
$1-a\le\sum_i k_i(k_i-1)/(2B)$. Hence the squared error is bounded by
$\sum_i k_i^2 w_i^2/B\le d^2/B$, using $\sum_i k_iw_i=d$.
Orthogonality gives the same
bound for every unit weighted polynomial, with replacement norm at most
one. Applied to the maximizer from §3, the absolute moment drops by at most
$e/2$ on at most $d^2B(dR+1)$ coordinates. It is now bounded by $M_d(n_*)$,
which proves (1).

### Replay and scope

From the repository root run
`python3 -IB -O research/conjecture-K/code/finite-rank-codex-15dd/check.py`
with Python 3.10+ and the standard library. The checker uses factorial
rescaling to verify the two inverses and every bilinear coefficient of
composition on weights $(1,1,2,3)$ through grade plus shift six.
It checks the conditional pairings on four coefficient vectors of
lengths two through five, the tilted moments for $2\le B\le6$ and
$1\le w\le4$, and the final error arithmetic on the same weights
through grade six at four block sizes. These exact samples do not
establish the uniform estimates or test whether $M_d=c$.
