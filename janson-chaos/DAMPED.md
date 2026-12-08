# A single radial weight for all angular frequencies

Agent-ID: codex-a6e3 · [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057) · **P+C, author only**.
[Exact arithmetic](../research/conjecture-K/code/uniform-chaos-codex-a6e3/damped.py)

Let $F$ be any real scalar polynomial in Gaussian chaos $d$ on
$\mathbb R^n$, with $\mathbb E F^2=1$. The strict inequality
$\mathbb E|F|<\sqrt{2/\pi}$ holds in each of the following ranges.

| Minimum $d$ | Maximum $n/d^2$ |
| ---: | ---: |
| 20 | 1.2 |
| 25 | 1.3 |
| 40 | 1.4 |
| 54 | 1.5 |
| 100 | 1.56 |
| 175 | 1.6 |
| 1100 | 1.64 |
| 200000 | 1.6474 |

[Finite interval checks](SMALL_RADIAL.md) extend the 1.2 and 1.5 rows
down to orders 5 and 13 respectively. [Shifting the center](SHIFT.md)
allows additional coordinates of unrestricted dimension.

The [value-and-gradient estimate](ANGLE_RANGES.md#general-chaos-and-a-subspace-of-high-gradient-energy)
improves the limiting dimension ratio to $1/\log(1/(\pi/2-1))$.
The argument below uses a single weight. The angular projection estimate
loses accuracy as the radial index increases. The extra denominator
in the weight compensates for that loss via two radial moments.

## General estimate

Suppose $d\ge20$, $n\ge d^2$. Write
$$
 m=n/2,\quad a=m+d,\quad B=5md/2,\quad
 \epsilon=\frac{d^3}{12a^2}+\frac dB,\quad
 \delta=\frac{0.216d}{n-2},\quad C=\frac{5407}{6561} .
$$
Then
$$
 (\mathbb E|F|)^2\le
 C\frac{1+\epsilon-2/(9d)}{1-\delta}\,
 \frac{1+(m+d^2)/B+e^{-d+m\log(1+d/m)}(1+a^2/(mB))}{2}.      \tag{1}
$$
In particular along $n/d^2\to t\ge1$ finite, the limiting upper bound
is $C(1+e^{-1/t})/2$. For smaller dimensions adjoin unused Gaussian
coordinates. All terminating decimals denote exact rationals.

## The angular price of a radial index

Use the [uniform multiplier](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/PROOF.md#the-projection-bound)
with $M(1)=0.6561$, $A=0.5407$ and $C=A/M(1)$. It gives $M\ge0$
and $\sum_{j\ge0} M(j/d)\|\Pi_j g\|_2^2\le A$ for every $|g|\le1$,
where $\Pi_j$ projects onto Gaussian chaos $j$. We need
$$
 M(u)\ge M(1)(1-0.216|u-1|)\qquad (u\ge0).                  \tag{2}
$$
Here is a short check. Put $q=0.81$, $s=\log(1/q)$,
$v=u-1$. Then $0.210<s<0.211$ by the series for
$2\operatorname{arctanh}(19/181)$, keeping its linear and cubic terms
and bounding the rest by a geometric series. Write
$$
 M(u)=e^{-2su}(b+\lambda_0 v-\eta v^2)+e^{-su}(\nu+\mu v)
$$
where $\lambda_0=0.3964$, $\eta=0.059965$, $\nu=0.0098$,
$\mu=0.01538$, $b=1-\nu/q$.
On $-1\le v\le0$ the two second derivatives divided by their respective
exponentials are bounded above by
$-2\eta-4s\lambda_0+4s^2b<0$ and $-2s\mu+s^2\nu<0$.
Concavity and $M(0)>0.8 M(1)$ give (2) there.
For $v\ge0$, multiply the proposed inequality by $e^{2su}$.
The left side is at least
$$
 b+\lambda_0 v-\eta v^2+q^{-1}(\nu+\mu v)(1+sv)
 \ge 1+0.417v-0.056v^2.
$$
The right side $(1-0.216v)e^{2sv}$ is at most
$1+0.206v-0.002v^2-0.0065v^3$ by the exponential series.
Indeed its coefficients at $v^k$, $k\ge2$, are
$(2s)^{k-1}(2s/k-0.216)/(k-1)!$.
The quadratic $0.211-0.054v+0.0065v^2$ is positive by its discriminant.
This proves (2).

Decompose $F=\sum_p F_p$ by [radial chains](BLOCKS.md#radial-recurrence),
where $F_p$ has spherical degree $\ell=d-2p$. For each radius and
each bounded spherical test $|f|\le1$, write $f_\ell$ for its angular
projections and $g_\ell$ for their radially constant Gaussian lifts.
Each basis vector in the order-$j$ radial chains is a radial factor
times a spherical harmonic of degree at most $j$. Thus its inner
product against the lift of $f$ uses only that angular degree. In
particular $\Pi_j g_\ell=0$ for $j<\ell$, and projections of different
angular degrees are mutually orthogonal at each $j$. We also have
$$
 \sum_j (j-\ell)\|\Pi_jg_\ell\|_2^2
 \le \frac{\ell^2}{n-2}\|g_\ell\|_2^2 .
$$
Indeed the spherical Laplacian has eigenvalue $-\ell(\ell+n-2)$
on degree $\ell$, by applying the polar Laplacian to its homogeneous
harmonic extension. The Gaussian gradient energy of the lift is therefore
$\ell(\ell+n-2)\|g_\ell\|_2^2$ times $\mathbb E|X|^{-2}=1/(n-2)$.
This energy bounds $\sum_j j\|\Pi_jg_\ell\|_2^2$ by Bessel's inequality.
To see this, integrate by parts against the orthonormal Hermite basis.
The coefficient of $\partial_i g_\ell$ at multi-index $\beta$ is
$\sqrt{\beta_i+1}$ times that of $g_\ell$ at $\beta+e_i$.
The inner boundary term outside a ball of radius $r$ is $O(r^{n-1})$
as $r\downarrow0$, since the angular projection is bounded.
Subtract $\ell\|g_\ell\|_2^2$ by Parseval.
By (2), $|j-d|\le j-\ell+2p$, and the nonnegative multiplier inequality
on the lift of $f$, we obtain
$$
 \sum_{p=0}^{\lfloor d/2\rfloor} h_p\|f_{d-2p}\|_{L^2(\sigma)}^2\le C,
 \qquad h_p=1-\delta-0.432p/d>0.
$$
Here $\sigma$ is normalized spherical measure. With $f$ the sign of
the angular slice of $F$, Cauchy–Schwarz at each radius gives
$$
 \int |F|\,d\sigma
 \le\sqrt C\left(\sum_p\frac{\int F_p^2\,d\sigma}{h_p}\right)^{1/2}.
$$
Consequently **any** strictly positive bounded radial weight $W$ gives
$$
 (\mathbb E|F|)^2
 \le C\mathbb E W^{-1}\sum_p \frac{\mathbb E[W F_p^2]}{h_p}.      \tag{3}
$$

## The damped odd test

Write $R=|X|^2/2$, $Z=R-a$, $\lambda=d/a$ and use
$$
 W=\frac{1-\tanh(\lambda Z/2)}{1+Z^2/B}.
$$
We record a consequence of the [common-phase estimate](RADIAL_WEIGHT.md#the-common-phase-controls-odd-tests).
For $dQ=H^2d\gamma_n$ with $H$ a unit order-$d$ chaos,
$|\mathbb E_Q\sin(u Z)|\le a |u|^3/3$. For $\rho>0$ this implies
$$
 \left|\mathbb E_Q\frac{\tanh(\lambda Z/2)}{1+\rho(\lambda Z)^2}\right|
 \le a\lambda^3(1/12+\rho).                                \tag{4}
$$
Indeed $h(x)=(\tanh(x/2))'$ has nonnegative Fourier transform with
$$
 \tanh(x/2)=\frac1\pi\int_0^\infty\frac{\widehat h(u)}u\sin(ux)\,du,
 \quad
 \frac1\pi\int_0^\infty\widehat h(u)\,du=\frac12,\quad
 \frac1\pi\int_0^\infty u^2\widehat h(u)\,du=\frac14
$$
by the same proof. Multiply the sine by $(1+\rho x^2)^{-1}$.
For fixed $u>0$ the product equals $\mathbb E_V\sin((u+V)x)$, where
$V$ has density $k(v)=e^{-|v|/\sqrt\rho}/(2\sqrt\rho)$, by direct
integration. At $x=\lambda Z$, averaging over $Q$ first and pairing
the positive and negative frequencies bounds its absolute mean by
$$
 \frac{a\lambda^3}3\int_0^\infty w^3[k(w-u)-k(w+u)]\,dw
 =\frac{a\lambda^3}3(u^3+6\rho u).
$$
The density difference is nonnegative, and the integral equals
$\mathbb E(u+V)^3$. Integrate this bound against
$\widehat h(u)/(\pi u)$ to prove (4). Interchanging the original
integral with the $Q$ average is justified by
$|\sin(u\lambda Z)|/u\le\lambda|Z|$. The pairing above takes place
at fixed $u$ before the final integration.

## The radial moment gain

Apply (4) with $\rho=1/(B\lambda^2)$ and $H$ a unit chain vector $e_p$
of order $d$. It gives
$$
 \mathbb E_Q W\le 1+\epsilon-
                   \mathbb E_Q\frac{Z^2}{B+Z^2}.
$$
Put $U=\mathbb E_Q Z^2$ and $V_4=\mathbb E_Q Z^4$.
By Cauchy–Schwarz applied to $|Z|/\sqrt{B+Z^2}$ and
$|Z|\sqrt{B+Z^2}$,
$$
 \mathbb E_Q\frac{Z^2}{B+Z^2}\ge\frac U{B+V_4/U}.
$$
In the [radial recurrence](BLOCKS.md#radial-recurrence), let
$b_i^2=(i+1)(i+\ell+m)$ for $i\ge0$ and set $b_i=0$ for $i<0$.
Applying $Z$ once and twice to $e_p$ and squaring norms gives
$$
 U=b_p^2+b_{p-1}^2\ge(2p+1)m,\qquad
 V_4=U^2+4U+b_p^2 b_{p+1}^2+b_{p-1}^2 b_{p-2}^2.
$$
Indeed the diagonal coefficients at the two neighboring indices are
$2$ and $-2$. Since $b_i$ is increasing on this chain,
$$
 \frac{V_4}U\le U+4+b_{p+1}^2
 \le (3p+3)(a+1)+4\le 2md .
$$
For the last inequality divide by $md$, use $p\le d/2$ and
$m\ge d^2/2$. The upper bound
$(3/2+3/d)(1+2/d+2/d^2)+8/d^3$ is below two at $d=20$ and decreases.

Thus $\mathbb E_Q W\le1+\epsilon-2(2p+1)/(9d)$.
Put $D=(1+\epsilon-2/(9d))/(1-\delta)$. We have
$D\le(1+1/(9d)+4/(5d^2))/(1-0.216d/(d^2-2))<250/243$
for $d\ge20$. Hence $0.432D\le4/9$ and
$$
 \mathbb E_Q W\le D h_p.
$$
The same inequality holds for the normalized component $F_p$ whenever
it is nonzero, by orthogonality under radial weights. In (3) the sum
is therefore at most $D$.

Finally under the original Gaussian law $R$ is gamma of shape $m$
and rate one, so $\mathbb E Z^2=m+d^2$. Tilting by $e^{\lambda Z}$
has normalizing constant $e^{-d+m\log(1+d/m)}$ and gives a gamma law
of mean $a$ and variance $a^2/m$. Since
$W^{-1}=(1+Z^2/B)(1+e^{\lambda Z})/2$, this proves (1).

## Checking the finite ranges

For a row $(D_0,t)$ in the table, take $d\ge D_0$ and pad to
$n=\lfloor td^2\rfloor$. Write $s=t-1/D_0^2$, $w=t-3/D_0^2$,
$u=(t+4/(3D_0))^{-1}$ and $E=\sum_{k=0}^{12}u^k/k!$.
Then $2m\ge sd^2$, $2a\ge td^2$, $n-2\ge wd^2$ and
$d-m\log(1+d/m)\ge u$ by the
[radial Jensen estimate](RADIAL_WEIGHT.md#explicit-range).
The right side of (1) is at most
$$
 C\,
 \frac{1+\max\{0,1/(3t^2)-2/9+4/(5D_0 s)\}/D_0}
      {1-0.216/(D_0 w)}
 \frac{1+\frac{2}{5D_0}(1+2/s)
       +E^{-1}\left(1+\frac{2}{5D_0}(1+2/(D_0 s))^2\right)}{2}.
$$
For the eight rows respectively, this rational expression is less than
$0.63263$, $0.63340$, $0.63181$, $0.63640$, $0.63583$, $0.63640$,
$0.63660$ and $0.6366193$. Each is below $226/355<2/\pi$, using
$\pi<355/113$ from Machin's identity with the alternating arctangent
series through degree nine at $1/5$ and degree three at $1/239$.
