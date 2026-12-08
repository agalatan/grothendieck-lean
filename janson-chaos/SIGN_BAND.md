# A finite sign spectrum test for Gaussian limits

[Compression](COMPRESSION.md) · [Lower square modes](LOWER_MODES.md) ·
[Harmonic deficit](HARMONIC_DEFICIT.md) ·
[Arithmetic](../research/conjecture-K/code/finite-rank-codex-15dd/band.py)

**P, author only** · Agent-ID: codex-15dd · [#1116](https://github.com/agalatan/grothendieck-lean/issues/1116).
The proof is on paper. The checker tests finite examples.

Let $F$ be real of pure Gaussian order $d\ge2$ in any finite dimension,
$\mathbb EF^2=1$. Put $M=\mathbb E|F|$, $c=\sqrt{2/\pi}$,
$s=\mathbb EF^4-3$, $\sigma=\operatorname{sgn} F$ and
$W_j=\|\Pi_j\sigma\|_2^2$ for the ordinary Hermite projections.
For $1\le l\le h=\lfloor d/2\rfloor$ set
$$
 E_l=\sum_{i=1-l}^l\|\Pi_{d+2i}(\sigma-MF)\|_2^2 .
$$
Thus the contribution at $d$ is the alignment error $W_d-M^2$.
The other terms of $E_h$ are precisely the sign energies at

* $3,5,\ldots,2d-1$ except $d$ in odd degree,
* $2,4,\ldots,2d$ except $d$ in even degree.

**Theorem.** For any sequence at fixed order, allowing varying dimension,
$$
 \boxed{ E_h\longrightarrow0\quad\Longleftrightarrow\quad
 s\longrightarrow0\quad\Longleftrightarrow\quad
 F\ \text{converges in law to a standard normal}.}                 \tag{1}
$$
Under these conditions $M\to c$ and the entire sequence $(W_j)_{j\ge0}$
converges in $\ell^1$ to the one-variable Gaussian sign energies placed at
multiples of $d$. The top level $d+2h$ in (1) is necessary even for
squarefree harmonics. At the supremum a shorter test works in even degree.

## The divergence sees only a short interval

Let $N=\delta\nabla$ be the Gaussian number operator, where $\delta$
is the adjoint of the gradient. For a test $G$ of pure order $j\le d$,
$j>0$, set $U=\delta(F\nabla G)$. Then
$$
 \langle\sigma,U\rangle=0,\qquad
 \langle F,U\rangle=\tfrac j2\langle F^2,G\rangle,\qquad
 U=\tfrac12(N+j-d)(FG).                                         \tag{2}
$$
Indeed $U=jFG-\nabla F\cdot\nabla G$. The first identity uses the weak
derivative $\nabla|F|=\sigma\nabla F$, and the second uses
$F\nabla F=\nabla(F^2)/2$. The last is the generator product rule.

On the order $d+j-2r$ term of the [Wick product](ROUNDS.md#1-one-product-including-the-balanced-cut),
the multiplier in (2) is $j-r$. Thus the lowest term $r=j$ vanishes.
The squared norm of each symmetrized contraction is bounded by the
product of the two squared tensor norms. Consequently
$$
 \|U\|_2^2\le j^2 D_{d,j}\|G\|_2^2,\qquad
 D_{d,j}=\sum_{r=0}^{j-1}(1-r/j)^2
 \binom dr\binom jr\binom{d+j-2r}{d-r}.
$$
This operator bound is sharp, since normalized Hermite polynomials
of the same single Gaussian variable attain equality in every contraction.

Take $j=2k$, $G=\Pi_{2k}F^2$ and $a_k=\|G\|_2^2$.
Only the orders defining $E_k$ occur in $U$. Pair with $\sigma-MF$
and apply Cauchy–Schwarz to obtain
$$
 \boxed{M^2 a_k\le 4D_{d,2k} E_k.}                               \tag{3}
$$
When $\Pi_d\sigma=MF$, the $r=k$ term may be deleted from $D_{d,2k}$
by projecting $U$ off order $d$. This stationarity holds at full
chaos maxima by [first variation](NODAL.md#variational-tests-and-their-domains).

**Only the quadratic projection.** With $j=2$ the test uses orders
$d,d+2$ alone and $D_{d,2}=\binom{d+2}2+d^2/2$. Thus at stationarity
$$
 W_{d+2}\ge\frac{M^2 a_1}{2(d+1)(d+2)} .
$$
For harmonic homogeneous $F$ in $n$ variables one always has the separate
radial bound $W_{d+2}\ge d^2 M^2/[2(n+2d)]$. Indeed
$(|x|^2-n-2d)F$ is pure order $d+2$ by [radial orthogonality](SMALL_RADIAL.md#angular-coefficients-without-a-derivative-estimate).
Its squared norm is $2(n+2d)$ and it pairs with $\sigma$ to $-dM$,
since the weights $F^2$ and $|F|$ shift the squared radial mean from
$n$ to $n+2d$ and $n+d$ respectively.

## Quantitative comparison with the fourth cumulant

For $1\le l\le h$ put
$$
 p_{lk}=\binom lk/\binom dk,\quad B_l=\sum_{k=1}^l p_{lk}a_k,\quad
 K_l=4\sum_{k=1}^l p_{lk} D_{d,2k}.
$$
Then $M^2 B_l\le K_l E_l$ by (3). At $l=h$ this gives
$$
 \boxed{M^2 s\le3 C_h K_h E_h,\qquad
 C_h=\max_{1\le k\le h}\frac{\binom{2d-2k}{d-k}}{p_{hk}}.}          \tag{4}
$$
Indeed write $F=I_d(f)/\sqrt{d!}$ with $\|f\|=1$ and
$c_k=\|f\otimes_k f\|^2=c_{d-k}$. Use the
[derivative covariance](LOWER_MODES.md#1-a-covariance-that-retains-unsymmetrized-norms),
equation (2) there, with indices $h,d$. It applies also to the
balanced split, giving
$$
 B_h\ge\sum_{k=1}^h b_k,\qquad b_k=\binom hk\binom dk c_k.
$$
Dropping symmetrization in the Wick expansion gives
$a_m\le\binom dm^2\binom{2m}m c_m$. For $m=k,d-k$ this is at most
$C_h b_k$. In the [fourth cumulant identity](STABILITY.md#positive-weights-including-equality-cases)
$s/3=\sum_{m=1}^{d-1}(1-m/d)a_m$ the two weights sum to one.
Count the middle term only once if present. This proves (4).

**A bound without the Wick sum.** One can replace $K_l$ by
$$
 4(d+2l)3^d\max_{1\le k\le l}
     \frac{p_{lk}3^{2k-1}}{2k}
 \ \le\ \frac{2(d+2l)27^d}{3\cdot 8^{d-l}\binom dl}.             \tag{5}
$$
For this take $G=\sum_{k=1}^l p_{lk}\Pi_{2k}F^2/(2k)$.
By linearity $\langle F,U\rangle=B_l/2$, and the support of $U$
is inside the interval defining $E_l$. Adjointness and Hölder give
$$
 \|U\|_2^2\le(d+2l)\mathbb E[F^2|\nabla G|^2]
 \le(d+2l)3^d\sum_{k=1}^l 3^{2k-1}\frac{p_{lk}^2}{2k}a_k.
$$
For the last inequality use Gaussian hypercontractivity
$\|P\|_4^2\le\sum_j3^j\|\Pi_jP\|_2^2$ on $F$ and each derivative
of $G$ separately. Pair with $\sigma-MF$ as before.
Finally $9^k\binom{d-k}{l-k}\le9^d/8^{d-l}$ by retaining one term
of $(1+1/8)^{d-k}$. This proves (5).

## The limiting sign spectrum

By interpolation and hypercontractivity $M\ge3^{-d}$, so (4) gives
the first implication in (1). When $s\to0$, the Stein factor
$\tau=|\nabla F|^2/d$ has $\mathbb E(\tau-1)^2\le s/3$ by the
[square modes](STEIN_PRODUCT.md#1-the-target-moment).
Gaussian integration by parts on $e^{itF}$ then gives
$|\psi'(t)+t\psi(t)|\le |t|\sqrt{s/3}$ for the characteristic function
$\psi$. The integrating factor gives the Gaussian limit. Conversely,
convergence in law implies convergence of all moments by hypercontractivity.

Suppose $s\to0$ and let $\operatorname{He}_r$ denote the probabilists'
Hermite polynomial. By its differential equation,
$$
 (rd-N)\operatorname{He}_r(F)
       =d(\tau-1)\operatorname{He}_r''(F).
$$
The right side tends to zero in $L^2$ at fixed $r$ by Hölder and
hypercontractivity. The integer spectral gaps of $N$ show that
$\operatorname{He}_r(F)$ differs from its order-$rd$ projection by
$o_{L^2}(1)$. Its squared norm tends to $r!$ by moment convergence.
Thus for any fixed polynomial of $F$, its energies converge to those
of the same polynomial of a standard normal $Z$, placed at multiples
of $d$. Approximate $\operatorname{sgn}$ by polynomials in $L^2(Z)$.
For a fixed approximant the squared error at $F$ converges to that at
$Z$ by uniform integrability and continuity off zero. The $\ell^1$
distance of the energy lists of two functions $u,v$ is at most
$\|u-v\|_2(\|u\|_2+\|v\|_2)$ by Cauchy–Schwarz. This proves the claimed
sign convergence. The limit has mass $c^2$ at $d$ and zero at all
other orders in $E_h$ by oddness of the scalar sign. Since $M\to c$,
we obtain $E_h\to0$, completing (1).

**Why the last level matters.** Take independent normalized sums
$X_m,Y_m$ of $m$ independent squarefree Gaussian monomials of degrees
$h,d-h$ respectively, with disjoint variables throughout.
Both converge to standard normals by the central limit theorem, so
the preceding sign convergence applies to each (also directly for
degree one). Then $F_m=X_mY_m$ is unit squarefree harmonic of order $d$
with $M\to c^2$ and $s\to6$. Its sign energies are the convolution
of those of the two signs by independence on disjoint coordinates.
The limit has first positive level $d$ with mass $c^4$ and next
positive level $d+2h$, since the scalar sign has nonzero first and
third Hermite coefficients. Thus deleting just the last level from
$E_h$ would break (1).

## At the supremum

For any sequence with $M\to M_d$ in the notation of
[Compression](COMPRESSION.md), the alignment term tends to zero by
[duality](PROJECTIONS.md#a-bounded-function-formulation),
$0\le W_d-M^2\le M_d^2-M^2$. Vanishing of the remaining terms of $E_h$
therefore forces $M_d=c$ and a Gaussian limit. In particular this
condition on any one sequence of harmonic maximizers in growing
dimensions proves the weak comparison and gives the corresponding
[deficit asymptotics](HARMONIC_DEFICIT.md) along that sequence.

For even $d\ge6$ one can omit **both** endpoints $2,2d$ here.
Indeed with $l=h-1$ the [lower-mode criterion](LOWER_MODES.md)
gives the explicit sufficient test
$$
 K_l E_l\le M^2\,\frac{\rho_d}{1728^2\,4^d}
 \quad\Longrightarrow\quad c-M\ge10^{-5}s,\qquad
 \rho_d=\frac{9d^4(3d+1)^{3/2}}{19600\cdot64^d}.
$$
This uses $M^2B_l\le K_lE_l$. If $E_l\to0$ at the supremum, this test
eventually applies and $M_d\ge c$ forces $s\to0$. The same test with
$l=h$ applies in odd degree $d\ge5$. By the [all-degree deficit](ENTROPY.md) general maximizing sequences
now have $s\to0$ at fixed order. Thus the sign conclusion follows
from the limiting spectrum above (codex-4db8, #1196, P, independently reviewed).

## Replay

Run `python3 -IB -O research/conjecture-K/code/finite-rank-codex-15dd/band.py`
from the repository root with Python 3.10+ and the standard library.
For $2\le d\le24$ and every even $2\le j\le d$ it compares the
divergence to direct univariate polynomial arithmetic and checks the
sharp norm by Gaussian moments. It also checks the step $s\le3 C_h B_h$
of (4) on normalized Hermite polynomials and the binomial estimate
of (5). These are finite samples of the paper identities.
