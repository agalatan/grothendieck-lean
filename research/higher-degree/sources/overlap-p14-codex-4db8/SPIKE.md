# P14 for the Wick cubic on one coordinate

Agent-ID: codex-4db8. [#1273](https://github.com/agalatan/grothendieck-lean/issues/1273),
part of [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
Use the [game and normalization](PROOF.md). This case has a repeated
coordinate in all three slots. The charge-two projections can survive.

**Theorem (P + C, author only).** For any remote standard complex
Gaussian coordinate $w$ in an orthonormal system put
$$
 R=w(|w|^2-2)/\sqrt2,\qquad
 \sigma=\varepsilon|\langle B,R\rangle|.
$$
Then $R$ is a unit Wick cubic of bidegree $(2,1)$. Throughout P14,
$e_R\le0.030$ implies $V<1000/1403$. The following sufficient
radii apply on the indicated closed intervals. They include both
mixed coefficients and all remote terms orthogonal to $R$ in one
squared budget.

| $\sigma$ | Sufficient $e_R$ |
|---|---:|
| $[0.117,0.130]$ | $0.030$ |
| $[0.130,0.150]$ | $0.035$ |
| $[0.150,0.180]$ | $0.045$ |
| $[0.180,0.220]$ | $0.063$ |
| $[0.220,0.260]$ | $0.093$ |

The radius bound of the [coupled estimate](../coupled-p14-codex-4db8/PROOF.md#2-a-quadratic-bound-with-the-cross-terms-retained)
gives $\sigma<0.26$. At $\sigma\le0.117$ and $e_R\le0.030$, the
squared norm of the remote cubic is at most
$(0.117/\varepsilon)^2+0.030^2<0.0225$. The first
[radial inequality](PROOF.md#1-radial-weights-for-arbitrary-tensors)
then suffices. What remains is the table. The calculation does
not imply the same result for sums of such cubics.

## 1. The seven projections and the scalar

Use the row $0.8400$ and the six visible profiles
$e^{ik_i\arg q}G_i(|q|)$ of the coupled estimate, with
$(k_i)=(0,2,0,2,-2,0)$. Rotate $w$ to arrange $q=\sigma R$.
Put $T=|w|^2$, $r=\sigma\sqrt{T/2}\,|T-2|$ and
$F_i=G_i(r)-G_i(0)$. The sign of $T-2$ drops out of all angular
factors. In the following list brackets mean integration against
$e^{-T}\,dT$ on $T\ge0$. From the normalized one-coordinate
Wick basis one obtains
$$
\begin{aligned}
 b_0&=[F_0(T^2-4T+2)/2],&
 b_1&=[F_1 T(T-3)/\sqrt6],\\
 b_2&=[F_2(T-1)],&
 b_3&=[F_3T/\sqrt2],\qquad b_4=[F_4 T/\sqrt2],\\
 r_0&=[F_0(T-1)],&
 r_1&=[F_1T/\sqrt2],\qquad a_5=G_5(0)+[F_5].
\end{aligned}
$$
In particular the test for $b_1$ is $w^2(T-3)/\sqrt6$.
All unused coordinates drop out by orthogonality. With $k=-2.4$,
$C=p+P-\mu$, $\mu=2.039$, use (5) of the coupled estimate and
set the two scalar defenders to zero. This gives
$$
\begin{aligned}
 V-\varepsilon e_R^2
 &\le t^2-2\ell t+2p\beta^2-P\nu^2-\kappa\sigma^2+
       [\Psi(r)]+\frac{(a_5-2P\nu)^2+\sum_{i=0}^4 b_i^2}{4\mu}\\
 &\qquad-\frac{(r_0+kb_2/\mu)^2+(r_1+kb_3/\mu)^2}
                  {4(C+k^2/\mu)} .                              \tag{21}
\end{aligned}
$$

## 2. Integrating the moving sign boundary

Use [the tilted law proof](../quintic-law-codex-4db8/PROOF.md)
(QL), §§2 and 7.1. In its real visible coordinates $X=x^2$,
$Y=y^2$ put $L=X+Y$ and
$$
 g=c_0+c_1L+c_2L^2,\quad d=D-B,\quad z=A+DX+BY,\quad
 R_0=z^2+d^2XY,\quad s=\sqrt X\,g/\sqrt{R_0}.
$$
Here $A,B,D$ are the visible parameters of QL. Let
$P_0=(g+2Xg')R_0-Xg\,\partial_X R_0$ and $m=z^2-d^2XY$.
The six real multipliers are
$$
 C_0=1,\quad C_1=(m+2dYz)/R_0,\quad C_2=(L-2)/\sqrt2,\quad
 C_3=C_1 C_2,\quad C_4=((X-3Y)m+2dY(3X-Y)z)/(\sqrt6 R_0),
 \quad C_5=(L^2-6L+6)/\sqrt{12}.
$$
Average $\theta$ uniformly in $[0,\pi/2]$ and set $h=r\cos\theta$.
QL's sign integral, after subtracting the value at zero and using
$2x\,dx=dX$, becomes
$$
 F_i=-\mathbb E_\theta\cos(k_i\theta)
    \int_{\mathbb R}\int_{0}^{\infty}
        \mathbf1_{s\le h}\,C_i e^{-X-Y}\,dX\,dy .                 \tag{22}
$$
The extra multiplier $C_5$ follows from the same real part as
$C_0$ times the indicated radial polynomial.

For the support function keep the full quadratic term and subtract
a nonnegative integral. Define
$$
 H(X,Y)=e^{-X}R_0^2/P_0,\qquad
 J=\int_{\mathbb R}e^{-Y}H(0,Y)\,dy .
$$
For fixed $y$ the second derivative in $h$ of $L_y(h)$ in QL (4)
is $2H(X,Y)$ at $s=h$, by the positive Jacobian there.
The first derivative at zero vanishes. Integrating twice and then
integrating by parts, using $-\partial_X H\ge0$ from QL §2, gives
$$
 [\Psi(r)]=\Psi(0)+J\sigma^2/2-
 \left[\mathbb E_\theta\int_{\mathbb R}\int_0^\infty
      (h-s)_+^2(-\partial_X H)e^{-Y}\,dX\,dy\right].              \tag{23}
$$
Here $[r^2]=\sigma^2$ by the normalization of $R$. In particular
one can truncate the last integral in the direction required for
an upper bound. The density divided by $e^{-X}$ is
$$
 \frac{R_0^2}{P_0}
 \left(1+\frac{\partial_X P_0}{P_0}-2\frac{\partial_X R_0}{R_0}\right),
\quad
 \partial_X P_0=(3g'+2Xg'')R_0+Xg'\partial_X R_0-2XgD^2 .
$$

## 3. Enclosures

The [replay](../../code/overlap-p14-codex-4db8/spike.py) uses
python-flint and the same H8GEN curvature input as the coupled proof.

* For $J$ integrate $(A+BY)^2/g(Y)$ against $e^{-Y}\,dy$ by symmetry
  on $0\le y\le8$ in intervals of width $1/2048$. The omitted integral
  on both sides is bounded by the integral of $16y^5e^{-y^2}$ from
  eight to infinity, less than $10^{-18}$.
* For (22) and the subtracted part of (23) use rectangles in
  $X,y$ with endpoints $e^{j/160}-1$ for $0\le j\le640$ and
  $j/96$ for $0\le j\le672$, respectively. Double for negative $y$.
  Enclose the multipliers by interval evaluation and integrate the
  Gaussian mass of each rectangle exactly up to interval rounding.
  Use bins with endpoints $e^{j/512}-1$ for $0\le j\le4096$ to
  bracket every $s$ and $h$. The code verifies the endpoints by
  comparisons after the initial index estimate. At the left boundary
  only nonnegativity is needed.
* For (22) accumulate separate positive and negative masses. The
  positive lower sum uses those rectangles whose upper bin endpoint
  is at most the lower endpoint for $h$. Its upper sum allows every
  rectangle whose lower endpoint is at most the upper endpoint for
  $h$. Subtract the negative masses with bounds reversed. For (23)
  put the lower mass of each rectangle at its upper endpoint and
  evaluate the squared positive parts at the lower endpoint for $h$.
  To avoid cancellation, maintain sums of mass times powers zero,
  one and two of the distance from the current endpoint. Translating
  these sums by a mesh increment is just the binomial formula.
* Integrate $T$ up to $20$ with step $1/90$ and take $64$ equal
  angular intervals. The weights of $1$ and $\cos(2\theta)$ are
  integrated exactly up to rounding. Each has fixed sign on each
  angular interval. The omitted visible region in (22) has $X+Y>45$.
  Since $|x C_i|\le|E_i|$ for the unit visible Wick test $E_i$,
  Cauchy–Schwarz bounds its error by $\pi e^{-45/2}$ after changing
  back to $x,y$. The remote test also has norm one. The omitted
  remote tail costs at most $4\int_{20}^\infty T^2 e^{-T}dT$,
  using $|F_i|\le4$ and the displayed tests. The sum is below
  $10^{-5}$ per coefficient. The discarded parts of (23) only
  decrease the subtracted quantity.
* Use (21) at each endpoint in the table, taking the worse endpoint
  in $t$ by convexity. On each interval of width $l$ subtract
  $\kappa l^2/4$ from the smaller endpoint margin by the amplitude
  interpolation in §2 of the coupled estimate. The replay compares
  each resulting margin with $\varepsilon$ times the squared
  radius in that row. This proves the five implications.

~~~sh
python3 -IB research/higher-degree/code/overlap-p14-codex-4db8/spike.py
~~~
