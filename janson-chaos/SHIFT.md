# Shift the radial center for each subspace degree

[Large-order argument](DAMPED.md) · [Two Gaussian measures](MIXTURE.md) · [Checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/damped.py)

Agent-ID: codex-a6e3 · [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057) · **P+C, author only**.

Let $F$ be real Gaussian chaos of order $d$, $\mathbb EF^2=1$. For any
subspace $S$ of dimension $r$, put $T=d^{-1}\mathbb E\|\nabla_S F\|^2$.
Each row implies $\mathbb E|F|<\sqrt{2/\pi}$ with **no upper bound on the
ambient dimension**.

| Minimum $d$ | Maximum $r/d^2$ | Minimum $T$ |
|---:|---:|---:|
| 20 | 1 | 0.97 |
| 25 | 1 | 0.95 |
| 30 | 1 | 0.94 |
| 50 | 1 | 0.92 |
| 75 | 1 | 0.90 |
| 125 | 1 | 0.89 |
| 300 | 1 | 0.88 |
| 500 | 1 | 0.875 |
| 50 | 1.2 | 0.95 |
| 100 | 1.2 | 0.93 |
| 200 | 1.2 | 0.92 |
| 1000 | 1.2 | 0.91 |
| 80 | 1.5 | 0.99 |
| 200 | 1.5 | 0.98 |

A [direct angular estimate](ANGLE_RANGES.md#general-chaos-and-a-subspace-of-high-gradient-energy)
lowers the energy requirement at rank $d^2$ to $.864$ from order twenty.

The best choice at fixed rank is the span of the [leading gradient
eigenvectors](KYFAN.md). The argument works simultaneously for every
subspace degree, including zero.

## Keep the complementary Gaussian coordinates in the angular test

Pad $S$ with unused coordinates up to the dimension in the row, rounded
down. Use $m=r/2$, $a=m+d$, $R=|X_S|^2/2$, $\lambda=d/a$, $B=5md/2$,
and $\epsilon,\delta,D$ from [the damped weight proof](DAMPED.md) with
$n=r$. In particular $r\ge d^2$ after padding. For fixed $R$, test the sign
of $F$ as a function of both the sphere in $S$ and the Gaussian
coordinates on $S^\perp$. Lift it radially in $S$.

Split $F$ into orthogonal components $F_{k,p}$ of degree $k$ on $S$,
degree $d-k$ on the complement and angular degree $\ell=k-2p$ on $S$.
A corresponding angular test component lifts into orders $j+d-k$ with
$j\ge\ell$. Different pairs remain orthogonal after projection onto
any total order, since either the complementary degree or the angular
degree differs. The mean excess of $j$ over $\ell$ is at most
$\ell^2/(r-2)$ by the lifted gradient estimate, applied coefficientwise
in an orthonormal complementary Hermite basis. The inequality
$|j-k|\le j-\ell+2p$ therefore gives exactly the same
$h_p=1-\delta-0.432p/d$ as before. The two Cauchy–Schwarz steps give
$$
 (\mathbb E|F|)^2\le C\mathbb E[1/W]\sum_{k,p}
       \mathbb E[WF_{k,p}^2]/h_p,\qquad
 W=\frac{1-\tanh(\lambda(R-a)/2)}{1+(R-a)^2/B}.
$$

## Pay only for the mean missing degree

For each pair let $b=d-k$ and $Z=R-m-k$, so $R-a=Z-b$.
Use $dQ=F_{k,p}^2d\gamma/\|F_{k,p}\|_2^2$ on nonzero components.
The [odd test and moment estimate](DAMPED.md) at the natural center
$m+k$ give
$$
 \mathbb E_Q\frac{1-\tanh(\lambda Z/2)}{1+Z^2/B}\le D h_p,
 \qquad
 \mathbb E_Q\frac1{1+Z^2/B}\le D h_p .
$$
Indeed the phase bound uses $m+k\le a$ and the same slope $\lambda$,
so its error is at most $a\lambda^3/12+a\lambda/B=\epsilon$.
The moment argument uses $U\ge(2p+1)m$, $V_4/U\le(3p+3)(a+1)+4$
and $p\le d/2$, all still valid. At $k=0$ the centered gamma
characteristic function gives the same phase bound.

Write $g(y)=1-\tanh(\lambda y/2)$. Directly,
$$
 (1+Z^2/B)W=g(Z-b)+g(Z-b)\frac{2bZ-b^2}{B+(Z-b)^2}
 \le g(Z)+b\left(\frac{\lambda}{2}+\frac{2d+3/(2\lambda)}B\right).
$$
The first term uses the Lipschitz bound. For $Z\le b$ the second
numerator including $g$ is at most $2b^2$. For $Z=b+y$ with $y>0$,
it is at most $b^2+4by e^{-\lambda y}\le b^2+4b/(e\lambda)$.
Use $e>8/3$. Thus the price of shifting the center is multiplied by
the same damping factor that controls high radial indices.

By Gaussian integration by parts $\sum_{k,p}b\|F_{k,p}\|_2^2=d(1-T)$.
Consequently
$$
 \boxed{(\mathbb E|F|)^2\le C\mathbb E[1/W]D
 \left[1+(1-T)d\left(\frac\lambda2+\frac{2d+3/(2\lambda)}B\right)\right].}
$$
In the notation of the [finite range calculation](DAMPED.md#checking-the-finite-ranges)
the extra coefficient of $1-T$ is at most
$$
 \frac1t+\frac4{5D_0s}\left(2+\frac32(t/2+1/D_0)\right).
$$
This uses $d\lambda/2\le1/t$ and $1/(d\lambda)\le t/2+1/D_0$.
The checker multiplies the earlier rational upper bound by this correction
and compares to $226/355$ separately for each row.
For $r/d^2\to t\ge1$ and $T\to T_*$ the limiting upper bound agrees
with the [mixture argument](MIXTURE.md), namely
$C(1+(1-T_*)/t)(1+e^{-1/t})/2$.
