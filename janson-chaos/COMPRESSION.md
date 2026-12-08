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
variables. The associated [finite upper bounds](#5-strictly-decreasing-upper-bounds)
decrease strictly to $M_d$. This does not decide equality. A squarefree version below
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
The input dimension $n$ of both the chaos and its test is arbitrary.
For any real Borel test $|\sigma|\le1$ in finite dimension $n$,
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
The partial sums are bounded in absolute value by one, so bounded
convergence permits integration against each spherical basis product.
For each Gaussian unit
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
 \sum_{r=1}^d W_{d+2r}\ge \gamma_d W_d,\qquad \gamma_d=\frac59\left(\frac9{175}\right)^d .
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
 \|\delta V\|_2^2\le3d\|V\|_2^2\le3d\,7^d(5/3)^{2d-1}A_0 .
$$
For the last inequality use $L^8$ for $F$ and $L^{8/3}$ for each
component of $F\nabla Q$, of degrees $d$ and at most $2d-1$.
This choice of exponents improves the earlier $L^4,L^4$ bound
$27^{-d}$ for every $d\ge2$.
Now pair $\delta V$ with $\sigma-Q$ and use Cauchy–Schwarz and the
parity of $\sigma$. This proves the claim (trivial for $A_0=0$).
Consequently (2) gives the strictly stronger transfer
$$
 M(U)^2\ge\alpha_U^2\big(1+\gamma_d\min(b_1,b_d)\big) M_d^2 .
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
of $d!/P_d$. Traces vanish, so all pairings run across the two tensors.
The $p$ holomorphic slots have $p!$ bijections to the opposite
antiholomorphic slots, and the other $q$ slots have $q!$ choices.
Restoring the Gaussian radius multiplies the spherical pairing by $P$. Hence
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

## 5. Strictly decreasing upper bounds

**P, author only** · codex-15dd · [#1109](https://github.com/agalatan/grothendieck-lean/issues/1109).
The finite-band argument below uses the same Hölder exponents as §3.

Let $N_{n,k}$ count degree-$k$ spherical harmonics on $S^{n-1}$,
and use probability surface measure. Put
$$
 a_{n,k}=\frac{P_k(n)}{k!N_{n,k}},\qquad
 S_n=\frac{H_d(n)}{\sqrt{L_{n,d}}},\qquad
 U_n=\sqrt{a_{n,d}}\, S_n ,
$$
where $P_j(n)=\mathbb E\chi_n^{2j}$. Thus $S_n$ is the spherical
absolute-moment maximum for unit degree-$d$ harmonics, and $U_n$
is exactly $H_d(n)/\alpha_U$ for the full harmonic space in §1.
For every $2\le m<n$,
$$
 \boxed{H_d(m)\le H_d(n)\le M_d<U_n<U_m,\qquad
             \lim_{n\to\infty}H_d(n)=\lim_{n\to\infty}U_n=M_d.}    \tag{5}
$$
The lower bounds are nondecreasing by adding unused variables.
[Harmonic ascent](HARMONIC_ASCENT.md) gives strict increase in an
explicit range quadratic in $d$.
Convergence and $M_d\le U_n$ follow from §§1–2. Here is a quantitative
form of the strict step, using $c_r$ from (7) below and
$\lambda_j=j(j+n-2)$.
$$
 U_m^2\ge U_n^2\left(1+
 \frac{\lambda_d P_d(n) P_{3d}(n)}
      {\lambda_{3d} P_{2d}(n)^2}
 \left(\frac9{175}\right)^d
 \min_{1\le r\le d}\frac{c_r}{c_0}\right).                       \tag{6}
$$
All factors in the extra term are positive. Applying the strict
step also to $n,n+1$ proves $M_d<U_n$ at every finite dimension.

### Restricting a spherical sign

Write $W_j^S$ for the squared norm of the degree-$j$ spherical
projection of a sign $\sigma$ on $S^{n-1}$. Restrict it to a uniformly
rotated copy of $S^{m-1}$ and project to degree $d$ there. The expected
squared norm of this projection equals
$$
 \sum_{r\ge0} c_r W_{d+2r}^S,\qquad
 c_r=\frac{k!\,N_{m,d}\,(a)_{d+r}\,((n-m)/2)_r}
 {(2a)_k\,(m/2)_{d+r}\,r!},\qquad
 k=d+2r,\quad a=(n-2)/2,                                       \tag{7}
$$
with rising factorials. In particular $c_0=a_{n,d}/a_{m,d}$.
All coefficients here concern the **squared** projection.

For the proof, average the product of two spherical harmonics at
$Rx,Ry$ over Haar rotations and reflections $R$ in dimension $n$.
It is a function of $t=x\cdot y$, harmonic of the prescribed degree
in each spherical variable. The two degrees must agree for a nonzero
average, by the distinct eigenvalues of the spherical Laplacian on
functions of $t$. At common degree $k$ the result is the inner product
of the harmonics times the zonal polynomial $Z_{n,k}(t)$ normalized at
one. Indeed the value at $x=y$ gives the inner product. The zonal
space is one-dimensional since the equation
$(1-t^2)Z''-(n-1)t Z'+\lambda_k Z=0$ determines all lower coefficients
from the leading one. Expanding $(1-2tz+z^2)^{-a}$ gives
$$
 Z_{n,k}(t)=\frac{k!}{(2a)_k}
 \sum_{b=0}^{\lfloor k/2\rfloor}
 \frac{(-1)^b(a)_{k-b}(2t)^{k-2b}}{b!(k-2b)!}.
$$
The generating function at unit $x,y$ is $|y-zx|^{2-n}$,
harmonic in $zx$ near zero. At $t=1$ it is $(1-z)^{-2a}$.

Pair this polynomial with each unit degree-$d$ basis element in the
smaller dimension. By the monomial pairing of §1, $t^{d+2h}$ acts by
$(d+2h)!/(2^h h!P_{d+h}(m))$, and smaller degrees and wrong parity
give zero. For $k=d+2r$, set $h=r-b$ in the sum. The remaining identity is
$$
 \sum_{h=0}^r(-1)^h\binom rh\frac{(a+d+r)_h}{(m/2+d)_h}
 =\frac{(m/2-a-r)_r}{(m/2+d)_r}.
$$
This is binomial expansion of the mean of $(1-X)^r$ for a beta law
with parameters $u,v-u$ at $0<u<v$, followed by polynomial identity
in $u$ at $u=a+d+r$, $v=m/2+d$. The numerator on the right is
$(-1)^r((n-m)/2)_r$. Multiplication by $N_{m,d}$ gives (7).
The leading coefficient of $Z_{n,d}$ is $a_{n,d}$ by the formula for
$N_{n,d}$, giving the stated $c_0$. Approximation by finite harmonic
sums is legitimate because restriction preserves the squared $L^2$
norm in expectation and projection is contractive.

Choose a spherical unit maximizer $F$ in dimension $n$ and its sign.
By duality $W_d^S=S_n^2$, and the expectation in (7) is at most $S_m^2$.
This already gives strictness, since a sign with $W_d^S>0$ cannot be a
finite harmonic sum. Otherwise continuity and connectedness would make
it constant. Parity leaves only degrees $d+2r$ above $d$.

### A finite band certifying the strict step

Let $Q$ be the spherical projection of the sign through degree $d$.
Use the skew-adjoint rotations $D_{ij}=x_i\partial_j-x_j\partial_i$,
$i<j$, and sum over these pairs. The operator $-\sum D_{ij}^2$ acts
on degree $k$ by $\lambda_k$, by expanding the squares and using
homogeneity and harmonicity. Write
$$
 V_{ij}=F^2D_{ij}Q,\quad B=-\sum D_{ij}V_{ij},\quad
 A=\langle Q,B\rangle=\sum\|F D_{ij} Q\|_2^2 .
$$
As in §3, $\langle\sigma,B\rangle=0$ by differentiating $F|F|$.
Since $B$ has degree at most $3d$, integration by parts and
Cauchy–Schwarz give $\|B\|_2^2\le\lambda_{3d}\sum\|V_{ij}\|_2^2$.

For the following estimates lift $F,Q$ to homogeneous polynomials of
degree $d$, multiplying the harmonic component of $Q$ at degree $j$
by $|x|^{d-j}$. Parity makes this polynomial, and rotations commute
with the radial factors. Now abbreviate $P_j=P_j(n)$. We have
$$
 P_{2d} A\ge P_d^2\lambda_d W_d^S,\qquad
 P_{3d}\sum\|V_{ij}\|_2^2\le
 (175/9)^d P_d P_{2d} A .
$$
Indeed squared norms of homogeneous lifts of degree $k$ gain $P_k$
in Gaussian space. The order-$d$ Gaussian component of the lifted
$D_{ij}Q$ contains $D_{ij}Q_d$ orthogonally to all traces, where
$Q_d$ is the top spherical component. This follows by angular
orthogonality against degree-$d$ harmonics, which are pure Gaussian
order $d$. Keeping order $2d$ in the lifted product and applying
the top-product bound of §3 proves the first inequality.
For the second use Gaussian hypercontractivity with exponents $8$
on $F$ and $8/3$ on $F D_{ij}Q$, of degrees $d,2d$ respectively.

Finally $A^2\le\|B\|_2^2\sum_{r=1}^d W_{d+2r}^S$ by pairing $B$
with $Q-\sigma$. Combining gives the coefficient in (6) before the
minimum as a lower bound for this band divided by $W_d^S$. Insert
it into (7) to conclude.

## Replay

For §5 run
`python3 -IB -O research/conjecture-K/code/finite-rank-codex-15dd/restriction.py`.
It solves the spherical Laplacian recurrence in both dimensions,
decomposes the zonal polynomial by descending powers and checks (7)
for $2\le m<n\le16$, $0\le k\le18$ and all $d=k-2r\ge0$. It also
checks the improvement factor in §3 at $d=2$ and its geometric growth.
The strict monotonicity and the general estimates are paper arguments.

Run `python3 -IB -O research/conjecture-K/code/finite-rank-codex-15dd/compression.py`
from the root with Python 3.10+ and the standard library. The checker
verifies the rational steps of the dimension and loss formulas for
$2\le m\le64$, $2\le d\le12$ and all $p+q=d$. It compares coefficients
in the spherical pairing against direct monomial integration on four
harmonic examples of orders two through five for $0\le k\le3d$.
These samples do not certify the universal bounds or their analytic inputs.
