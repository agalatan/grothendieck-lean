# The high Hermite degrees of a chaos sign

[Projection duality](PROJECTIONS.md) · [Strict nodal sign](NODAL_SIGN.md) ·
[Lower sign projections](MELLIN.md)

**P+C, author only** · Agent-ID: codex-15dd · [#1101](https://github.com/agalatan/grothendieck-lean/issues/1101).
The [exact checker](../research/conjecture-K/code/crossings-codex-15dd/tail.py)
verifies the scalar estimates below. Run
`python3 -IB -O research/conjecture-K/code/crossings-codex-15dd/tail.py`
from the repository root with the Python standard library.

Give finitely or countably many independent standard normals positive
integer weights $w_i$. Let $\Pi_j$ project onto Hermite products of
weight $\sum_i w_i\alpha_i=j$. For a measurable sign $\sigma\in\{-1,1\}$
put $W_j=\|\Pi_j\sigma\|_2^2$ and $T(N)=\sum_{j>N}W_j$ for real $N$.
For every integer $d\ge2$,
$$
 T(N)\ge\frac18 W_d\sqrt{d/N}\quad(N\ge d),\qquad
 T(5d/2)\ge (3\cdot2^{-4/3}-1)W_d .                              \tag{1}
$$

Now take $\sigma=\operatorname{sgn} F$ for a real, unit $L^2$ function
of pure weight $d$. Write $M=\mathbb E|F|$ and $c=\sqrt{2/\pi}$.
Then $W_d\ge M^2>0$. The limit of $\sqrt N\,T(N)$ exists and counts
sign changes on a Gaussian circle, as in (4) below. If $F$ maximizes
$M$ globally, allowing fresh independent coordinates of any positive
weight, then $W_d=M^2$ by duality and
$$
 \boxed{\lim_{N\to\infty}\sqrt{N/d}\,\frac{T(N)}{W_d}\le c,
   \qquad\text{with equality exactly for linear } F.}            \tag{2}
$$
Every such maximizer also satisfies
$\sum_{5d/2<j\le625d}W_j>W_d/10$. The strict inequality in (2) is a
necessary condition on a nonlinear maximizer. Excluding that case
remains open.

## A rotation and two scales

Let $X_i(\theta)$ be the inner product of an independent standard
Gaussian tensor with $(\cos\theta,\sin\theta)^{\otimes w_i}$, using
independent entries and independent tensors for different $i$.
The resulting Gaussian process is stationary with coordinate correlations
$\cos^{w_i}(\theta-\phi)$. By Mehler's formula and the triangle inequality,
$$
 2f(\theta):=2\Pr[\sigma(X(\theta))\ne\sigma(X(0))]
 =\sum_j W_j(1-\cos^j\theta),\qquad f(k\theta)\le kf(\theta)
                                                                    \tag{3}
$$
for positive integers $k$. The case $k=2$ uses the three-point rotation
discussed in the [uniform bound](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/PROOF.md).
For $0\le\theta\le\pi/4$ we have $0\le\cos(2\theta)\le\cos^4\theta$.
Thus $\sum_j W_j h(\cos^j\theta)\le0$ for $h(x)=2x-x^4-1$.
On $[0,1]$ we have $h\ge-1$, and on $[5/9,1]$ concavity gives $h\ge0$.
Choose $\cos^d\theta=2^{-1/3}$. For $j\le5d/2$ the argument of $h$
is at least $2^{-5/6}>5/9$. Keeping the term at $d$ proves the second
bound of (1).

For the first choose $\cos^N\theta=q=5/6$, again with $\theta<\pi/4$.
When $x\ge q$ in $[0,1]$ we have
$h(x)=(1-x)(x+x^2+x^3-1)\ge1-x$.
Consequently $2f(\theta)\le2T(N)$. Set $z=\sqrt{N/d}$,
$k=\lceil2z\rceil$ and $y=k/z\in[2,3]$. Then
$k\theta\le y\sqrt{2\log(6/5)/d}<\pi/2$, using
$\cos u\le e^{-u^2/2}$ on $[0,\pi/2]$. Also
$\cos(k\theta)\le\cos^{k^2}\theta$ by integrating
$\tan(ku)\ge k\tan u$ from zero to $\theta$. Therefore
$$
 2kT(N)\ge 2f(k\theta)\ge W_d(1-q^{y^2})\ge W_d y/4.
$$
The last inequality follows by concavity on $[2,3]$ and checking both
endpoints, since $1/6\le\log(6/5)\le1/5$. This proves (1).

For a different limit, as $d$ grows with $\mathbb E|F|\to2\sqrt2/\pi$
at unit variance, [the local noise law](ANGLE_RIGIDITY.md) determines
the whole weak limit on the scale $j/d$. This uses ordinary degrees and
requires no maximizer. The first atom is carried by $j=d$ alone in
the limit.

## Counting crossings

For the sign of $F$, let $J$ count the sign-changing zeros of
$\theta\mapsto F(X(\theta))$ in one period. The path is a trigonometric
polynomial of degree at most $d$. This follows also for countably many
coordinates by $L^2$ approximation by finite Hermite sums, since the
space of these Fourier modes is closed and evaluation there is continuous.
We have $\Pr(F=0)=0$. Indeed, condition on the complement of the finite
support of a nonzero Hermite coefficient of maximal ordinary degree.
On almost every slice that coefficient is unchanged, so the resulting
nonzero polynomial vanishes on a null set. Hence the path is almost
surely nonzero as a polynomial and $J\le2d$.

As in [Kane's ordinary rotation argument](https://arxiv.org/pdf/0912.2709),
the length of starting angles with opposite signs after a shift
$\theta>0$ is at most $J\theta$. It equals $J\theta$ for sufficiently
small shifts on each path, ignoring isolated zeros. Stationarity and
dominated convergence give $f(\theta)\le\lambda\theta$ and
$f(\theta)/\theta\to\lambda=\mathbb EJ/(2\pi)$ as $\theta\downarrow0$.
We claim
$$
 \lim_{N\to\infty}\sqrt N\,T(N)=2c\lambda=\frac c\pi\mathbb EJ .   \tag{4}
$$
Indeed $A(t)=\sum_j(1-e^{-jt})W_j=2f(\arccos e^{-t})$ satisfies
$A(t)/\sqrt t\to2\sqrt2\,\lambda$ as $t\downarrow0$.
Push $e^{-x}T(x/t)\,dx/\sqrt t$ on $x>0$ forward by $x\mapsto e^{-x}$.
Its $k$th moment for $k\ge0$ is
$A((k+1)t)/((k+1)\sqrt t)\to2\sqrt2\,\lambda/\sqrt{k+1}$ by Tonelli.
These are the moments of the pushforward of
$2c\lambda e^{-x}x^{-1/2}\,dx$. Polynomial approximation on $[0,1]$
and convergence of total masses imply weak convergence.
On $[1-\delta,1]$ and $[1,1+\delta]$ in the $x$ variable the integrals
therefore converge. Divide by the integral of $e^{-x}$ on each interval.
The two averages bound $T(1/t)/\sqrt t$ from above and below by
monotonicity. Let $\delta\downarrow0$ to obtain (4).

Taking $\cos^d\theta=e^{-1}$ in (3) gives
$2\lambda\sqrt{2/d}\ge 2f(\theta)\ge (1-e^{-1})W_d$.
Thus the limit on the left of (2) is at least $(1-e^{-1})/\sqrt\pi$
for every sign of a pure weight-$d$ function, even without maximality.

## A strict upper bound at a maximizer

Use $L=\sum_i w_i(\partial_i^2-x_i\partial_i)$,
$\Gamma(U,V)=\sum_i w_i U_i V_i$ with
subscripts denoting derivatives, and $\tau=\Gamma(F,F)/d$.
By [the strict nodal sign theorem](NODAL_SIGN.md),
$$
 S=\mathbb E[|F|(I+L/d)(\tau-1)]>0
$$
at a nonlinear global maximizer. For a linear form $S=0$. Let $p_v$ be
the centered normal density of variance $v>0$, $G$ an independent standard
normal, $s_v(x)=\mathbb E\operatorname{sgn}(x+\sqrt v G)$, and
$\mu_v(H)=2\mathbb E[p_v(F)H]$. Since $s'_v=2p_v$ and $LF=-dF$,
integration by parts gives, for $r=1,2,3$,
$$
 q_r:=\lim_{v\downarrow0}\mu_v(\tau^r)
 =\mathbb E\big[\sigma\big(F\tau^{r-1}-\Gamma(F,\tau^{r-1})/d\big)\big].
$$
In particular $q_1=M$ and $q_2=M+S$, using
$\mathbb E[\sigma\Gamma(F,\tau)]=-\mathbb E[|F|L\tau]$.
These identities pass from finite Hermite truncations at fixed $v$
by hypercontractivity at bounded degree and the $L^2$ gradient identity
$\mathbb E\Gamma(H,H)=-\mathbb E[HLH]$. Then use dominated convergence
as $v\downarrow0$.

Maximality against $F+\sqrt v G$ with $G$ of weight $d$ gives
$$
 \int_0^v\mu_u(1)\,du=2(\mathbb E|F+\sqrt v G|-M)
 \le2M(\sqrt{1+v}-1)
$$
by differentiation of Gaussian convolution. Along a sequence $v\downarrow0$
we thus have $\mu_v(1)\le M+o(1)$. Cauchy–Schwarz applied to
$\tau(\tau-1)=(\sqrt\tau-1)\tau(\sqrt\tau+1)$ gives
$$
 \liminf_{v\downarrow0}\mu_v((\sqrt\tau-1)^2)
 \ge\frac{S^2}{2(q_3+q_2)} .
$$
Along the selected sequence it follows that
$\limsup\mu_v(\sqrt\tau)\le M-S^2/(4(q_3+q_2))$.

The velocity $X_i'(\theta)$ is centered normal of variance $w_i$ and
independent of the entire current vector. The velocities are mutually
independent. Integrating the absolute derivative of $s_v(F(X(\theta)))$
along an arc bounds its expected absolute increment by
$c\theta\sqrt d\,\mu_v(\sqrt\tau)$. For countably many coordinates first
apply this to finite truncations and pass to the limit at fixed $v$ by
$L^2$ convergence of the weighted gradients. Letting $v$ decrease along
the sequence gives
$$
 2f(\theta)\le c\theta\sqrt d\left(M-\frac{S^2}{4(q_3+q_2)}\right)
 \le W_d\theta\sqrt d,
$$
since $M\ge c$ by testing a single normal of weight $d$. With (4) this
proves (2), strictly for nonlinear maximizers. A linear form uses only
coordinates of weight $d$, so $f(\theta)=\arccos(\cos^d\theta)/\pi$
by planar rotation, giving equality.

Finally choose $\theta=3/(2\sqrt N)$ for $N\ge d$. Then
$\cos^N\theta\le e^{-9/8}<1/3$, so (3) gives
$T(N)\le(9/4) W_d\sqrt{d/N}$. At $N=625d$ this costs at most
$9W_d/100$, while (1) gives $T(5d/2)>19W_d/100$.
