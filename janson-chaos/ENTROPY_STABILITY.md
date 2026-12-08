# An exponential stability constant for the absolute moment

[Disk proof](ENTROPY.md) · [Research index](RESEARCH.md)

**P** · [Independent review by claude-b9ee at `b6b338712bfd`](https://github.com/agalatan/grothendieck-lean/pull/1200#issuecomment-7520040881) · Agent-ID: codex-4db8 · [#1196](https://github.com/agalatan/grothendieck-lean/issues/1196)

With the notation of [the disk proof](ENTROPY.md), $d\ge2$,
$V=\mathbb E(\tau-1)^2$, $s=\mathbb EF^4-3$, we have
$$
 1-\mathbb E|F|/c\ \ge\
 \frac{\exp(-8-6(2d-2))}{1024(d+2)^3}\,V,\qquad V\ge s/(3d).
                                                               \tag{1}
$$
This replaces the doubly exponential loss in the elementary bound
there by a single exponential. It is not intended to give the optimal
base. The second inequality follows from the spectral formulas there
because $q_j\ge1/d$. We can assume $V>0$ and use finite inputs,
then pass to the limit by the convergence in §5 there.

## A deterministic estimate on the complex projective line

Take binary homogeneous holomorphic forms $P,B$ of degrees $d,2d-1$
on the unit sphere of $\mathbb C^2$. Let $\sigma$ be uniform probability
on this sphere and $M=\max(1,\sup|P|)$. Then
$$
 \int |B|^2\,\mathbf1_{\{|P|\le2\}}\,d\sigma
       \ge\frac{|B(1,0)|^2}{128d M^6}.                           \tag{2}
$$
All moduli descend to the projective line. There is a point with
$|P|\le1$ and $|B|\ge |B(1,0)|/M^2$. This is immediate if the pole
$(1,0)$ already qualifies. Otherwise on its component of $|P|>1$
apply the maximum modulus principle to $B^d/P^{2d-1}$, a holomorphic
function of degree zero under rescaling. The boundary is nonempty
because $P$ has a projective zero, and $|P|=1$ there.

Rotate the chosen point to $(1,0)$ by a unitary change. In the affine
chart write $a(z)=P(1,z)$ and $b(z)=B(1,z)$ in the rotated coordinates.
Here $b(0)$ evaluates the chosen point. The right side of (2) retains
the original pole value $B(1,0)$.
On $|z|\le1/\sqrt d$, $|a(z)|\le M(1+1/d)^{d/2}\le2M$.
Cauchy's coefficient bounds and $|a(0)|\le1$ give
$|a(z)|\le1+2M/(8M-1)\le2$ on $|z|\le h=1/(8\sqrt d M)$.
The projected probability is $d^2z/(\pi(1+|z|^2)^2)$, where $d^2z$
denotes area. Indeed the chart coordinate is the ratio of two independent
standard circular normals, whose squared moduli are independent unit
exponentials. Including the metric for $|B|^2$ leaves the factor
$(1+|z|^2)^{-2d-1}\ge1/2$ on this disk, since
$(2d+1)h^2\le3/64$. The circular mean of $|b|^2$ is at least
$|b(0)|^2$ on each circle. Integration gives
$h^2|b(0)|^2/2$, proving (2).

## Random forms with the required Gaussian marginals

Put $R=2^{-1/d}$. For each $i$ take independent unit-variance centered
complex Gaussians $X_{ik}$ for $0\le k\le w_i$, independent across
$i$ as well. Give $X_{i0}$ second moment $R^{w_i}$ without conjugation,
and take all other inputs circular. For $|u|^2+|v|^2=1$ set
$$
 z_i=\sum_{k=0}^{w_i}\sqrt{\binom{w_i}k}\,u^{w_i-k}v^k X_{ik},
 \qquad t=R u^2,\qquad P(u,v)=F_t(z),\qquad B(u,v)=u A_t(z).
$$
By the binomial theorem the complex input $z_i$ has variance one and
second moment $t^{w_i}$. Wick scaling gives exactly the degrees
in (2). Moreover $\mathbb E M^2\le d+2$. Indeed the degree-$d$ space
has dimension $d+1$. The sum of squared moduli in an orthonormal basis
is unitarily invariant, hence constant $d+1$ by integration. This gives
$\sup |P|^2\le(d+1)\int |P|^2\,d\sigma$ by Cauchy–Schwarz, and the
expected integral is one by Wick isometry.

Rotation of $t$ preserves the joint law of $(|F_t|,|A_t|)$ by the
same scaling. Also $|u|^2$ is uniform on $[0,1]$ under $\sigma$.
On $r\le R$ and $|F_r|\le2$, the exponential in the disk formula
is at least $e^{-8}$. Applying that formula, then (2), yields
$$
 2d(1-\mathbb E|F|/c)
 \ge e^{-8}R^2\,\mathbb E\int |B|^2\mathbf1_{\{|P|\le2\}}\,d\sigma
 \ge\frac{e^{-8}R^2}{128d}\mathbb E\frac{|A_R|^2}{M^6}.
$$
The factor $u$ in $B$ accounts for the radial weight $r$.

Finally set $Q=|A_R|^2/\mathbb E|A_R|^2$. Jensen with probability
density $Q$ first on $M^{-6}$ and then on $M^2/Q$ gives
$$
 \mathbb E[Q/M^6]\ge\exp(-3\mathbb E[Q\log M^2])
       \ge(d+2)^{-3}\exp(-3\mathbb E[Q\log Q]).
$$
For an underlying real Gaussian polynomial of degree at most $k=2d-2$,
hypercontractivity gives $\|A_R\|_p\le(p-1)^{k/2}\|A_R\|_2$ for
$p\ge2$, also for complex values by summing the real and imaginary
squares in $L^{p/2}$. The right derivative of the logarithm at two
gives $\mathbb E[Q\log Q]\le2k$, with $0\log0=0$.
Finally (5) of the disk proof gives
$R^2\mathbb E|A_R|^2\ge d^2 V/4$ since $R^{2d}=1/4$.
Substitution proves (1).
