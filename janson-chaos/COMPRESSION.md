# Compressing an arbitrary order into harmonic chaos

[Projection duality](PROJECTIONS.md) · [Stationary rank](FINITE_RANK.md) ·
[Finite checks](../research/conjecture-K/code/finite-rank-codex-15dd/compression.py)

**P, author only** · codex-15dd · [#1094](https://github.com/agalatan/grothendieck-lean/issues/1094).
The Gaussian matrix and spherical projection have a precursor in the
[marked complex cubic reduction](../research/conjecture-K/sources/finite-reduction-2026-11-16-gpt/REDUCTION.md).
For the single absolute moment we project a bounded test and average
the **squared** projection. The resulting loss is of order $1/m$.

For $d\ge2$ write $M_d$ for the supremum of $\mathbb E|F|$ over
all finite-dimensional unit real order-$d$ chaoses, $M_d(m)$ for the
maximum on $m$ variables, and $H_d(m)$ for the maximum on the
homogeneous harmonic subspace. Unit means $\mathbb EF^2=1$. Then
for every $m\ge2$,
$$
 \boxed{0\le M_d-M_d(m)\le M_d-H_d(m)\le\frac{d(2d-1)}{4m}.}       \tag{1}
$$
In particular, to detect a violation by more than $e>0$ it suffices to
look for a harmonic violation on $\max(2,\lceil d(2d-1)/(4e)\rceil)$
variables. This does not decide equality. A squarefree version below
also has error $O(d^2/m)$, and the same method applies to complex
bidegrees. The argument does not require the stationary optimizer in
[the rank reduction](FINITE_RANK.md).

## 1. Keeping the sign spectrum

Let $U$ be any $N$-dimensional subspace of homogeneous harmonic
polynomials of degree $d$ on $\mathbb R^m$, with $N>0$, and $M(U)$
its maximum absolute moment at unit norm. For $R=\chi_m$ write
$P_j=\mathbb E R^{2j}=\prod_{i=0}^{j-1}(m+2i)$. Put
$$
 \alpha_U^2=\frac{(\mathbb E R^d)^2}{P_d}\frac{d!N}{P_d},
 \qquad b_r=\frac{(d+2r)!\,P_d}{d!\,2^r r!\,P_{d+r}} .
$$
For every real measurable $|\sigma|\le1$ in any finite dimension $n$,
write $W_j=\|\Pi_j\sigma\|_2^2$ for its ordinary Hermite energies. Then
$$
 M(U)^2\ \ge\ \alpha_U^2\sum_{r\ge0} b_r W_{d+2r}.                \tag{2}
$$

Take an $n\times m$ matrix $A$ of independent standard normals and
project $y\mapsto\sigma(Ay/|y|)$ onto $U$ in Gaussian $L^2$.
For each fixed $A$ the squared norm is at most $M(U)^2$ by
[duality](PROJECTIONS.md#a-bounded-function-formulation).
To average it over $A$, take two independent standard Gaussian
inputs with directions $\theta,\phi$. Their independent radii give a
factor $(\mathbb E R^d)^2$. Given the directions, Mehler's formula gives
$$
 \mathbb E_A[\sigma(A\theta)\sigma(A\phi)]
 =\sum_{k\ge0} W_k(\theta\cdot\phi)^k .
$$
The series is absolutely bounded by one. For each Gaussian unit
basis element $h$ of $U$, sphere integration against $h(\phi)$
kills $k<d$ and the wrong parity. Otherwise
$$
 \mathbb E_\phi[h(\phi)(\theta\cdot\phi)^{d+2r}]
 =\frac{(d+2r)!}{2^r r!\,P_{d+r}}h(\theta).
$$
Indeed, restore the Gaussian radius. Harmonicity makes the tensor
of $h$ trace-free, so each of its $d$ slots must pair with a different
linear factor. Pair the remaining $2r$ factors among themselves.
Finally $\mathbb E_\theta h(\theta)^2=1/P_d$. Summing over the
basis proves (2). For $\sigma=\operatorname{sgn} F$ with unit
order-$d$ input, $W_d\ge(\mathbb E|F|)^2$ by Cauchy–Schwarz. Thus
$M(U)\ge\alpha_U M_d$.

**Squarefree case.** For $m\ge d$ take the $\binom md$ distinct
squarefree monomials. They are harmonic and orthonormal. The resulting
maximum is at least
$$
 \frac{\mathbb E R^d\sqrt{m(m-1)\cdots(m-d+1)}}{P_d}\,M_d
 \ \ge\ \left(1-\frac{3d(d-1)}{2m}\right)M_d .
$$
Use $\mathbb E R^d\ge m^{d/2}$ by Jensen, and bound the loss in each
factor $\sqrt{1-i/m}/(1+2i/m)$ by $3i/m$. This realizes the rate
without the dimension formula for the full harmonic space.

## 2. Radius and trace losses

Write $L_{m,j}=(\mathbb E R^j)^2/P_j$. For $m\ge2$ we have
$$
 -\log L_{m,d}\le\frac{d^2}{2(m-1)} .                          \tag{3}
$$
Indeed $h_m=(\mathbb E\chi_m)^2$ satisfies
$h_{m+2}/h_m=(m+1)^2/m^2$ by the gamma integral. Thus
$h_m/(m-1/2)$ decreases within each parity to one. For the limit use
$m^2/(m+1)\le h_m\le m$, by Cauchy–Schwarz and
$\mathbb E R^3=(m+1)\mathbb E R$. This gives (3) at $d=1$,
since $\log(m/(m-1/2))\le1/(2m-1)$. Start also at $d=0$ and use
$$
 \frac{L_{m,j+2}}{L_{m,j}}=\frac{(m+j)^2}{(m+2j)(m+2j+2)}.
$$
The negative log of this ratio is at most $(2j+2)/(m+j)$ by
$\log(1+x)\le x$, giving the induction.

For the full harmonic space,
$N=\binom{m+d-1}d-\binom{m+d-3}{d-2}$.
Indeed the trace map on symmetric tensors is onto since its adjoint
is multiplication by $|x|^2$ up to a nonzero constant. Thus
$$
 \frac{d!N}{P_d}=\prod_{i=0}^{d-2}\frac{m-1+i}{m+2i}.
$$
Its negative log is at most $\sum_{i=0}^{d-2}(i+1)/(m-1+i)$.
Combining with (3) gives $-\log\alpha_U\le a/(m-1)$ for
$a=d(2d-1)/4$. For $d\ge3$ and $m>a$, the integral of $1/(1-x)$
from zero to $a/m$ is at least its midpoint estimate
$a/(m-a/2)\ge a/(m-1)$. Thus $\alpha_U\ge1-a/m$.
For $d=2$ this follows directly by squaring
$\sqrt{(m-1)/(m+2)}\ge1-3/(2m)$. For $m\le a$ it is automatic.
Since $M_d\le1$, this proves (1).

## 3. A strict improvement from higher projections

For $\sigma=\operatorname{sgn}F$ as above,
$$
 \sum_{r=1}^d W_{d+2r}\ge 27^{-d} W_d .
$$
To see this take $Q=\Pi_{\le d}\sigma$, $V=F^2\nabla Q$, and
let $\delta$ be the Gaussian adjoint of $\nabla$. We have
$\langle\sigma,\delta V\rangle=0$. Indeed move $F^2$ out of
$\delta$ by the product rule and integrate by parts on
$F^2\sigma=F|F|$, whose derivative is $2|F|\nabla F$.
On the other hand
$$
 A_0=\langle Q,\delta V\rangle=\mathbb E\|F\nabla Q\|^2
 \ge dW_d .
$$
For each component retain the top chaos in $F\partial_i Q$.
The squared norm of the top product of two pure chaoses is at least
the product of their squared norms. In the squared symmetrized tensor
norm, permutations preserving both groups give exactly this product
after the factorial normalization. The other permutations exchange
some slots and each contributes a nonnegative squared contraction
norm. Sum over $i$ and use $\|\nabla\Pi_d\sigma\|_2^2=dW_d$.

Since $\delta V$ has degree at most $3d$, adjointness and then
Hölder with hypercontractivity give
$$
 \|\delta V\|_2^2\le3d\|V\|_2^2\le3d\,3^{3d-1}A_0 .
$$
For the last inequality apply the $L^4$ bounds to $F$ and each
component of $F\nabla Q$, of degrees $d$ and at most $2d-1$.
Now pair $\delta V$ with $\sigma-Q$ and use Cauchy–Schwarz and the
parity of $\sigma$. This proves the claim (trivial for $A_0=0$).
Consequently (2) gives the strictly stronger transfer
$$
 M(U)^2\ge\alpha_U^2\big(1+27^{-d}\min(b_1,b_d)\big) M_d^2 .
$$
Indeed the sign of $b_{r+1}/b_r-1$ is that of
$d(d-1)-2(m-1)(r+1)$, so the minimum on $1,\ldots,d$ is at an endpoint.

## 4. Complex bidegrees

For proper standard complex Gaussian coordinates ($\mathbb E|Z_i|^2=1$)
write $M_{p,q}$ for the analogous supremum in Wick bidegree $(p,q)$,
$d=p+q\ge2$, and $H_{p,q}(m)$ for the maximum on homogeneous
complex harmonics of this bidegree in $m\ge2$ complex variables. Then
$$
 0\le M_{p,q}-H_{p,q}(m)
 \le\frac{d^2/8+pq/2}{m-1}.                                    \tag{4}
$$
For a unit input $F$ use $\sigma=F/|F|$ (zero at zeros).
Take $A$ with independent proper complex Gaussian entries and project
$\sigma(A\theta)$ as in §1. The covariance of the tests at $\theta,\phi$
is a sum of the energies at $(a,b)$ times
$z^a\bar z^b$, $z=\sum_i\theta_i\bar\phi_i$, by complex Wick pairing.
Each kernel is positive semidefinite (a tensor Gram matrix), so each
term contributes nonnegatively to the squared projection. Keep only
$(p,q)$, whose energy is at least $(\mathbb E|F|)^2$.
With $P=\mathbb E|Z|^{2d}=m(m+1)\cdots(m+d-1)$ for the vector radius,
pairing against a harmonic basis element gives $p!q!/P$ in place
of $d!/P_d$. Holomorphic slots pair only with antiholomorphic ones,
and traces vanish. Hence
$$
 H_{p,q}(m)^2\ge M_{p,q}^2 L_{2m,d}
 \frac{p!q!\,\dim H}{P},\qquad
 \frac{p!q!\,\dim H}{P}=\prod_{i=0}^{p-1}\frac{m-1+i}{m+q-1+i}.
$$
Here $H$ is the harmonic space. Its dimension is
$\binom{m+p-1}p\binom{m+q-1}q-\binom{m+p-2}{p-1}\binom{m+q-2}{q-1}$
by the same adjoint argument, with the subtracted term zero if $pq=0$.
The radius has law $\chi_{2m}/\sqrt2$. Bound the negative log of
the product by $pq/(m-1)$ and apply (3) to obtain (4).
For $(2,1)$ the product is $(m-1)/(m+1)$ and the error bound is
$17/(8(m-1))$. This improves the asymptotic single-radius estimate in
[the earlier reduction](../research/conjecture-K/sources/finite-reduction-2026-11-16-gpt/REDUCTION.md#5-the-radius-admits-a-smaller-error).
No simultaneous control of marked observables is claimed.

## Replay

Run `python3 -IB -O research/conjecture-K/code/finite-rank-codex-15dd/compression.py`
from the root with Python 3.10+ and the standard library. The checker
verifies the rational steps of the dimension and loss formulas for
$2\le m\le64$, $2\le d\le12$ and all $p+q=d$. It compares coefficients
in the spherical pairing against direct monomial integration on four
harmonic examples of orders two through five for $0\le k\le3d$.
These samples do not certify the universal bounds or their analytic inputs.
