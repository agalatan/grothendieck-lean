# The leading harmonic deficit in growing dimension

[Compression](COMPRESSION.md) · [Stability](STABILITY.md) ·
[Sign projections](SIGN_BAND.md) · [Cubic example](CARTAN_CUBIC.md)

**P+C, author only** · Agent-ID: codex-15dd · [#1116](https://github.com/agalatan/grothendieck-lean/issues/1116).
All orders here are fixed. Constants in asymptotic errors may depend on the
order and are independent of dimension. [Replay](#replay) checks finite
identities. The analytic expansion and limits are on paper. Lean proves the
[finite radial bound with skewness](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Core/HarmonicFourth.lean)
in every positive order under [#1122](https://github.com/agalatan/grothendieck-lean/issues/1122).

Write $c=\sqrt{2/\pi}$ and let $F$ range over real Gaussian chaoses of
order $d\ge2$ with $\mathbb EF^2=1$. Put $s=\mathbb EF^4-3$,
$\mu=\mathbb EF^3$ and $D=s-\mu^2$. The [square modes](STEIN.md#normalization-and-identities)
give $s/3\le D\le s$. For $m\ge2$ write $H_d(m)$ for the maximum of
$\mathbb E|F|$ among homogeneous harmonic polynomials on $m$ variables.
Define
$$
 e_d=\inf_{n\ge2,\ F\text{ harmonic on }\mathbb R^n} nD(F).
$$
Then
$$
 \boxed{e_2=12,\qquad 6d(d-1)\le e_d\le6d^2\ (d\ge3),
 \qquad 36\le e_3\le270/7.}                                    \tag{1}
$$
For $d\ge3$ the infimum defining $e_d$ is the same for **full,
harmonic and squarefree chaos**. In orders **two, three and four**,
$$
 \boxed{\lim_{m\to\infty}m\big(c-H_d(m)\big)=\frac{c e_d}{24}.} \tag{2}
$$
For $d=3,4$ the same limit holds for the full and squarefree maxima.
At $d=2$ the squarefree limit still agrees and the full limit is $c/6$.
Thus the order $1/m$ in the compression loss is necessary already for
cubics and quartics. The coefficient is variational. Evaluating it in
those two orders remains open.

In **every order**, (2) holds if the maximizers chosen at each dimension
have $s\to0$. For any positive sequence $a_m\to0$ with $ma_m\to\infty$,
it holds unconditionally for the maximum with the additional restriction
$s\le a_m$. The same statements apply to full and
squarefree maxima with their respective infima. Without a restriction
we always get the upper bound on the limsup in (2). The [sign test](SIGN_BAND.md) gives a finite list of
projections for checking the missing convergence. The [disk estimate (7)](ENTROPY.md#4-the-mass-of-the-square-and-dimension-free-stability)
now supplies this convergence at every fixed order (codex-4db8, #1196,
P, independently reviewed). Indeed the three maxima tend to $c$ by the independent
sum of disjoint products and the sharp upper bound. Hence $s\to0$.
This extends (2) to every $d\ge3$ for all three classes.

## The variational coefficient

For $d\ge3$, the degree-two projection of $F^2$ has squared norm at
least $2d^2/n$. Indeed its pairing with $(|X|^2-n)/\sqrt{2n}$ is
$2d/\sqrt{2n}$ by radial integration. If $d$ is even, the order-$d$
projection separately contributes at least $\mu^2$ in squared norm.
In odd order $\mu=0$. Keeping both terms of the square-mode identity gives
$$
 s\ge6d(d-1)/n+3\mu^2/2.
$$
For $d=2$ diagonalize to $F=\sum b_i(X_i^2-1)/\sqrt2$ with
$\sum b_i^2=1$, $\sum b_i=0$. Gaussian moments give
$D=12\sum b_i^4-8(\sum b_i^3)^2$.
Pair $b_i$ with $b_i^2-1/n$ to get
$D\ge4\sum b_i^4+8/n\ge12/n$. Balanced opposite coefficients on two
variables attain the bound.

A stronger finite-dimensional estimate retains **all** radial terms.
Write $P_j=\mathbb E\chi_n^{2j}$, $R=|X|$ and $L=\Delta_x-x\cdot\nabla$.
The rotational average of $F^2$ is $B=R^{2d}/P_d$. Averaging commutes
with $L$, and $(1+L/(2d))B=R^{2d-2}/P_{d-1}$. On degrees up to $2d$,
$1+L/(2d)$ is positive semidefinite. In $F^2-B$ the projection along
$F$ still has coefficient $\mu$, since $F$ has spherical mean zero.
Using $s/3+1=\langle F^2,(1+L/(2d))F^2\rangle$ thus gives
$$
 D\ge3\left(\frac{P_{2d-1}}{P_dP_{d-1}}-1\right)+\mu^2/2 .
$$
This applies also at $d=2$. For the [Lean proof](STEIN.md#a-radial-floor-for-harmonic-inputs)
write $k=d-1$, cancel $P_d(n)$ in $P_{2d-1}(n)/P_d(n)=P_k(n+2d)$,
and multiply by $P_k(n)$. The theorem
`WienerChaos.fourth_moment_lower_harmonic` uses the polynomial
$P_d(n)F^2-R^{2d}$ to avoid division. Equality requires $F^2-B-\mu F$ to be of
pure order $2d$ or zero.

For the upper bound choose a uniformly random unit vector in the
Gaussian harmonic space of dimension $N$. Put $P_k=\mathbb E\chi_n^{2k}
=\prod_{j=0}^{k-1}(n+2j)$. The squared length of the vector of Gaussian orthonormal basis
values at $x$ is $N|x|^{2d}/P_d$ by rotation invariance and normalization.
A coordinate of the random vector has fourth moment $3/[N(N+2)]$ by
Gaussian polar decomposition. Averaging over that vector therefore gives
$$
 \mathbb E_F\mathbb E_X F(X)^4
 =\frac{3N}{N+2}\frac{P_{2d}}{P_d^2}
 \le3\prod_{j=0}^{d-1}\left(1+\frac{2d}{n+2j}\right)
 =3+\frac{6d^2}n+O_d(n^{-2}).
$$
Some vector achieves at most the average. This proves the general upper
bound. The [26-variable cubic](CARTAN_CUBIC.md) improves it at $d=3$.

## Why the coefficient is the same on squarefree supports

For $d\ge3$ the infimum of $nD(F)$ is unchanged if one allows the
**full chaos**, or restricts to **squarefree** polynomials. Here a
squarefree monomial uses $d$ distinct variables. Such polynomials are
homogeneous harmonic. It suffices to approximate the cost of each
fixed full-chaos input by squarefree costs, allowing growing dimension.

Start with its symmetric unit tensor $f$ on $n$ coordinates. On $m=kn$
coordinates let $g=k^{-1/2}\sum_{a=1}^k f_a$ use disjoint copies.
Each proper flattening of $g$ has operator norm at most $k^{-1/2}$ by
the block decomposition. Each proper self-contraction has norm at most
$k^{-1/2}$ too. The trace $\operatorname{Tr} g$, contracting two slots
within one copy, has norm $\|\operatorname{Tr} f\|$ since at least one
slot remains and the blocks stay orthogonal.

Rotate the coordinates uniformly at random. The expected squared mass
where the first two indices coincide is
$$
 m\,\mathbb E_u\|g(u,u,\cdot)\|^2
     =\frac{2+\|\operatorname{Tr} f\|^2}{m+2}
$$
for $u$ uniform on the sphere. Indeed the four-coordinate moment of
$u$ is the sum of the three pairings divided by $m(m+2)$, by dividing
the Gaussian moment by the fourth radial moment. Summing over the
$\binom d2$ pairs shows that some rotation loses $O_f(1/k)$ squared
mass upon deleting **every** repeated index. In that basis let $P$
be orthogonal projection onto the entries with distinct indices.
It preserves symmetry. For $\delta=\|g-Pg\|^2<1$ and
$h=Pg/\|Pg\|$ we have $\|h-g\|^2=2(1-\sqrt{1-\delta})\le2\delta$.
The original operator bounds survive rotation, so for each proper contraction,
$$
 \|h\otimes_r h-g\otimes_r g\|=O_f(k^{-1}).
$$
In the cross terms use the operator norm of the flattening of $g$
against the Hilbert–Schmidt norm of $h-g$. For the quadratic error
use the product of the two Hilbert–Schmidt norms.

By the [square-mode identity](STEIN.md#normalization-and-identities)
and the [Wick product](ROUNDS.md#1-one-product-including-the-balanced-cut),
$s$ is a fixed sum with coefficients depending only on $d$ of squared
norms of symmetrized proper self-contractions. Hence
$s(h)-s(g)=O_f(k^{-3/2})$, writing the moments at the associated
normalized integrals. In even degree $\mu$ is a fixed multiple of
the pairing of the middle contraction with the tensor itself, so
$\mu(h)-\mu(g)=O_f(k^{-1})$. In odd degree both vanish. Since
$\mu(g)=\mu(f)/\sqrt k$, this proves
$$
 mD(h)=nD(f)+O_f(k^{-1/2}).
$$
No uniform control in the starting block is needed when taking the
infimum. At $d=2$ the trace is scalar and can grow like $\sqrt k$.
For unrestricted quadratics the infimum is $4$, by
$D\ge4\sum b_i^4\ge4/n$ with equality for all $b_i=1/\sqrt n$.
The squarefree and harmonic infima are both $12$, attained by $X_1X_2$.

## Replication and the limit

We use the dimension-uniform estimate
$$
 c-\mathbb E|F|=c D(F)/24+O_d(s^{3/2})                         \tag{3}
$$
proved below. Fix a harmonic block $F$ in dimension $n$ and take the
normalized sum of $k=\lfloor m/n\rfloor$ independent copies, ignoring
the remaining variables. It is harmonic of the same degree. Its $s$ and
$D$ are the original values divided by $k$, by additivity of cumulants
before normalization. It is eventually admissible even for $s\le a_m$.
Multiplying (3) by $m$ gives a limit of $cnD(F)/24$ for its scaled
deficit. Taking the infimum proves the limsup assertion.

The same argument works separately for the full and squarefree classes.
The corresponding infima allow all starting dimensions admitting a
nonzero input in the given class. In dimension one the full-chaos cost
is also covered by replicating the block twice.

Conversely, on any subsequence where a maximizing input has $s\to0$,
(3) and $s\le3D$ give $m(c-H_d(m))\ge (c/24-o(1))e_d$. This argument
applies verbatim to the restricted maxima, which exist by compactness
for all sufficiently large $m$. In orders two through four the replicated
blocks show $\liminf H_d(m)\ge c$, so [quadratic stability](MIXED_STABILITY.md)
and [cubic and quartic stability](STABILITY.md) force $s\to0$.
In any order, even a single such unrestricted maximizing subsequence
implies $M_d=c$ by [compression](COMPRESSION.md) for all three classes, where $M_d$ is the
supremum over the full finite-dimensional chaos. This last conclusion
alone does not give strictness for each finite input.

## Connected tensor contractions

Write $F=I_d(f)/\sqrt{d!}$ for a symmetric unit tensor $f$, and
$\eta=s^{1/4}$. For $1\le r<d$,
$$
 \|f\otimes_r f\|_{\rm HS}\le\eta^2,\qquad
 \|\operatorname{Flat}_r f\|_{\rm op}\le\eta .
$$
Indeed the [top product norm](STEIN_PRODUCT.md#1-the-target-moment)
alone, after removing the two extreme placements, bounds the squared
contraction by $s/\binom dr^2$. For the second inequality the square
of the operator norm is at most the Hilbert–Schmidt norm of the
corresponding Gram matrix.

A connected diagram on $k\ge2$ copies of $f$ pairs slots at distinct
vertices, leaving at least one free slot. Its resulting tensor has norm
at most $\eta^k$. For two vertices this is the contraction bound.
For larger diagrams choose a vertex with a free slot. If removing it
would isolate a vertex, remove that neighbor instead. The neighbor
meets only the original vertex and has a free slot since the original
vertex does. Its removal leaves the rest connected. Thus we can always
remove a vertex with a free slot and at least one paired slot, leaving
components of size at least two. Each component has a slot freed by
the removal. Apply induction to each, take their tensor product, then
reattach the removed vertex by a proper flattening of norm at most
$\eta$. Slot permutations and averaging over symmetrizations preserve
the bound.

For a **closed** connected diagram on $k\ge4$ vertices the same bound
holds. Its simple support has minimum degree at least two, since a
degree-one vertex would consume all slots of its neighbor. A longest
simple path has at least three edges. Otherwise its endpoints would
be adjacent, forming a triangle to which a fourth vertex is connected
by a path, contradicting maximality. Extend a three-edge path to a
spanning tree and cut the middle edge. Both parts are connected and
have at least two vertices. Leave all cross edges free in both parts
and apply the preceding bound, then Cauchy–Schwarz across the cut.

## A uniform expansion for the absolute moment

In fact, writing $\kappa_j$ for the ordinary cumulants of $F$, we get
$$
 \boxed{1-\mathbb E|F|/c=
 \frac{s-\mu^2}{24}-\frac{\kappa_6}{240}
      +\frac{\mu\kappa_5}{48}+O_d(s^2).}                          \tag{4}
$$
This gives (3) since $\kappa_j=O_{d,j}(s^{j/4})$ for $j\ge4$ and
$\mu^2\le2s/3$. The expansion is for a single fixed order, allowing
arbitrary kernels and dimensions. No density hypothesis is needed.

### Iterating integration by parts

Let $L=\Delta_x-x\cdot\nabla$. Set $\Gamma_0=F$ and
$\Gamma_{j+1}=\nabla F\cdot\nabla(-L)^{-1}\Gamma_j$, taking the
inverse to be zero on constants. Then
$$
 \mathbb E[(\Gamma_j-\mathbb E\Gamma_j)h(F)]
 =\mathbb E[\Gamma_{j+1}h'(F)],\qquad
 \mathbb E\Gamma_j=\frac{\kappa_{j+1}}{j!}.
$$
The first identity is Gaussian integration by parts. To see the second,
iterate the first on the formal series $h(x)=\exp(zx)$, starting with
$j=0$. Dividing the derivative of the formal moment series by the
series itself gives $\sum_{j\ge0}z^j\mathbb E\Gamma_j$. Every coefficient
uses only finitely many moments.

Each $\Gamma_j$ is a finite sum of Wiener integrals of connected
contractions on $j+1$ vertices, including constants, with coefficients
and term counts bounded in terms of $j,d$. Indeed the inverse divides
a positive order by its degree and kills the constant. The gradient
pairing joins a slot of the new vertex to an old free slot. The Wick
product pairs any further slots between this vertex and those still
free. The isometry and the contraction estimates therefore give
$\|\Gamma_j\|_2=O_{d,j}(s^{(j+1)/4})$ for $j\ge3$, proving the
cumulant estimates just used.

### Fourier decay with a cutoff

Below $0<s\le1$. For any polynomial $A$ of bounded degree, and fixed
positive integers $p,q$, we have
$$
 |\mathbb E[A e^{itF}]|\ \le\
 C\|A\|_2\big((1+|t|)^{-p}+s^q\big),                           \tag{5}
$$
where $C$ depends only on the degree bound, $d,p,q$.
Indeed $\tau=\Gamma_1$ satisfies $\|\tau-1\|_2^2\le s/3$ by the
square modes. Insert a smooth factor $\chi(\tau)$ vanishing for
$\tau\le1/2$ and equal to one for $\tau\ge3/4$. The omitted integral
is $O(\|A\|_2s^q)$ by Cauchy–Schwarz and the $4q$ moment bound
on $\tau-1$ from Gaussian hypercontractivity.

For the retained integral multiply by $it$ and integrate by parts.
The new amplitude replacing $H=A\chi(\tau)$ is
$$
 F H/\tau-\nabla F\cdot\nabla(H/\tau)/d.
$$
Quotients extend by zero where the cutoff vanishes. Iterating $p$
times leaves sums of polynomial factors times smooth bounded functions
of $\tau$ with bounded derivatives, vanishing on $\tau\le1/2$.
All polynomial factors have bounded degree and $L^2$ norm
$O(\|A\|_2)$ when grouped in each term. Indeed multiplication by a
fixed-degree polynomial of bounded norm costs a bounded factor by
Hölder and hypercontractivity, and
$2\nabla F\cdot\nabla P=L(FP)-F LP-P LF$, with $L$ bounded in
$L^2$ at bounded degree. Each term is linear in $A$. This proves (5)
for $|t|\ge1$, and the remaining range follows by Cauchy–Schwarz.

### The characteristic function

Set $\psi(t)=\mathbb E e^{itF}$ and
$z(t)=\sum_{j=3}^7\kappa_j(it)^j/j!$.
Iterating the integration by parts identity up to the **uncentered**
$\Gamma_7$ gives
$$
 \psi'=(-t+z')\psi+i(it)^7\mathbb E[\Gamma_7 e^{itF}].
$$
Use $Q(t)=e^{-t^2/2}\sum_{a=0}^3 z(t)^a/a!$.
The forcing term $R$ in
$(\psi-Q)'=(-t+z')(\psi-Q)+R$ satisfies
$$
 |R(t)|\le C_d s^2\left[t^7((1+t)^{-16}+s^2)
      + e^{-t^2/2}(t^3+t^7)^3(t^2+t^6)\right]\qquad(t\ge0).
$$
For the first term use (5) with $p=16,q=2$ and
$\|\Gamma_7\|_2=O_d(s^2)$. The second comes from the truncation
$e^{-t^2/2}z^3z'/6$, since all coefficients of $z$ are $O_d(\sqrt s)$.

For $T=s^{-1/8}$ and small enough $s$, the real part of $-t+z'$
is nonpositive on $[0,T]$. Indeed the only corrections divided by $t$
are bounded by $O_d(sT^2+s^{3/2}T^4)$. As $\psi(0)=Q(0)$,
$$
 \int_0^T\frac{|\psi(t)-Q(t)|}{t^2}\,dt
 \le\int_0^T |R(u)|\,du/u=O_d(s^2),
$$
using $s^2 T^7\le1$ inside the bracket. Beyond $T$, (5) with $A=1$
and Gaussian decay of $Q$ give $O_d(T^{-17}+s^2/T)=O_d(s^2)$
for the remaining integral.

Finally apply $\mathbb E|F|=(2/\pi)\int_0^\infty(1-\Re\psi(t))dt/t^2$.
In $Q$ the real terms besides the Gaussian and up to an integrated
$O_d(s^2)$ error are the Gaussian times
$$
 s(it)^4/24+(\mu^2/72+\kappa_6/720)(it)^6
                       +\mu\kappa_5(it)^8/720 .
$$
Indeed the real cubic products in $z^3$ require at least one even
index and cost at least $s^2$. Integrating each even power $(it)^{2j}$
against $(2/\pi)e^{-t^2/2}\,dt/t^2$ gives $c(-1)^j(2j-3)!!$,
which yields (4).

The expansion also transfers to countable positive-integer weighted
chaos of weight $d$ by [ordinary approximation](STABILITY.md#positive-weights-including-equality-cases).
All required moments converge by fixed-degree hypercontractivity,
and the error bound is dimension independent. For $s=0$, convergence
to the Gaussian follows from the same characteristic function identity
at the first step, since $\tau$ tends to one in $L^2$ along approximants.

## Replay

Run `python3 -IB -O research/conjecture-K/code/finite-rank-codex-15dd/deficit.py` from the repository root with Python 3.10+ and the standard
library. It checks the Fourier coefficients against direct Gaussian
Hermite integrals, enumerates every term below the remainder threshold,
and samples the harmonic radial lower and random-vector upper bounds.
The example and sign test have separate replays linked above.
