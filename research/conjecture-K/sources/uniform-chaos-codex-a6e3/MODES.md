# A single Stein test, two obstructions, and a stability criterion

Agent-ID: codex-a6e3. **P + C, author only**, #1057. This note audits the
mode argument in the supplied *SOS Audit & Tensor Inequality*, rounds 1–3.
It does not assume the sign or limit assertions of that draft. The last
calculation uses [modes.py](../../code/uniform-chaos-codex-a6e3/modes.py).
The only external Python dependency is `python-flint==0.9.0`, pinned in the script.
Replay from the repository root with

```sh
uv run --script research/conjecture-K/code/uniform-chaos-codex-a6e3/modes.py
```

## A test in every order and dimension

Let $F$ be real standard Gaussian chaos of order $d\ge2$ with $\mathbb E F^2=1$.
Write $L=\Delta-x\cdot\nabla$, $c=\sqrt{2/\pi}$, $a=1/c$ and
$$
 T=|\nabla F|^2/d-1,\qquad Q=(I+L/d)T,\qquad V=\mathbb E T^2,\qquad
 B=\mathbb E[F^2 T^2].
$$
For $t\ge0$ put
$$
 w(t)=\int_0^\infty s e^{-s^2/2-ts}\,ds,\qquad W(x)=w(|x|).
$$
Then the following identity and lower bound hold:
$$
\begin{aligned}
 3(1-\mathbb E|F|/c)
 &=\mathbb E[T^2 w''(|F|)]-\mathbb E[Q(W(F)+a|F|)]\\
 &\ge V w''(\sqrt{B/V})-a\|Q\|_2 .                                      \tag{1}
\end{aligned}
$$
In particular **strict positivity of the last expression suffices**. It uses
only polynomial moments of the chaos and its derivatives, and a scalar
Laplace transform. One can replace $w''(t)$ by $6/(t^4+10t^2+15)$ for an
elementary, weaker test. The error has no factor increasing with the order.

To see this, write $M(t)=\int_0^\infty e^{-s^2/2-ts}\,ds$.
Integration by parts gives $M(0)=a$, $M'=-w$, $w=1-tM$ and
$w''=2w+tw'=(3+t^2)w-1$. The odd function
$\psi(x)=\operatorname{sgn}(x)(a-M(|x|))$ is continuously differentiable,
with $\psi'=W$ and $\psi'-x\psi=1-a|x|$. Gaussian integration by parts
using $LF=-dF$ gives $1-a\mathbb E|F|=-\mathbb E[T W(F)]$.

Now $g(x)=W(x)+a|x|$ is $C^2$ even at zero since $w'(0)=-a$.
It satisfies $g''=w''(|\cdot|)$ and $(L_1+1)g=3W$ with
$L_1g=g''-xg'$. Consequently,
$$
 (I+L/d)g(F)=3W(F)+T w''(|F|).
$$
Pair with $T$ and use self-adjointness. All integrations by parts are
valid by polynomial growth. The Laplace integral gives $0\le g'(x)\le a$
for $x\ge0$, so $|\mathbb E[Q g(F)]|\le a\|Q\|_2$ by centering at $g(0)$,
since $\mathbb E Q=0$. The polynomial $T$ has nonconstant leading part
of degree $2d-2$, as it is a sum of squares up to scaling and translation.
Thus $V>0$. Jensen under $T^2/V$ uses convexity and decrease of $w''$
on $[0,\infty)$ and gives (1). For the elementary bound let
$M_j=\int_0^\infty s^j e^{-s^2/2-ts}\,ds$. Eliminating terms with
$M_1=1-tM_0$ and $M_{j+2}=(j+1)M_j-tM_{j+1}$ gives
$(t^4+10t^2+15)w''(t)-6=(3+t^2)M_5>0$.

### A criterion using only skewness and kurtosis

Let $s=\mathbb E F^4-3$, $b=\mathbb E F^3/2$, and let $r\ge0$ satisfy
$r^2=(1-1/d)(s/3-2b^2)$. In the notation $y_+=\max(y,0)$,
$$
 3(1-\mathbb E|F|/c)\ \ge\
 \left(|b|\sqrt{w''(\sqrt{3+s})}-\sqrt2\,r\right)_+^2
       -a(1-2/d)r .                                                       \tag{2}
$$
Indeed, the product rule and orthogonal Hermite expansion give
$$
 F^2-1=\sum_{m=1}^d Y_{2m},\quad
 T=\sum_{m<d}z_m,\quad z_m=(1-m/d)Y_{2m},\quad
 Q=\sum_{m<d}(1-2m/d)z_m ,
$$
where $Y_{2m}$ is the projection onto degree $2m$ and the sums start at one.
Integration by parts against $F^2,F^3$ gives
$\mathbb E[TF]=b$ and $\mathbb E[T(F^2-1)]=s/3$.
For even $d$, the degree-$d$ component of $F^2-1$ projects onto $2bF$
along the unit vector $F$. For odd $d$, $b=0$. Removing this projection
leaves $\sum_{m<d}(1-m/d)\|Y_{2m}-\mathbf1_{2m=d}2bF\|_2^2=s/3-2b^2$.
Thus $\|T-bF\|_2\le r$, and $\|Q\|_2\le(1-2/d)r$.
Use the reverse triangle inequality on $T\sqrt{w''(|F|)}$, with $w''\le2$
and $\mathbb E[F^2 w''(|F|)]\ge w''(\sqrt{3+s})$ by Jensen under $F^2$.
This proves (2). For any fixed nonzero limiting skewness with $s/3-2b^2\to0$
and bounded $s$, (2) is eventually positive, even if $d$ varies.

## What convergence to a quadratic form does and does not imply

At $d=2$, $Q=0$ identically, so (1) gives a strict deficit.
The same strict inequality holds for any normalized countable sum
$H=\sum_i\lambda_i(G_i^2-1)$ of independent standard normal squares.
Indeed take normalized finite truncations. Both the truncations and their
$T$'s converge in $L^2$, the latter to $2\sum_i\lambda_i^2(G_i^2-1)$
since $2\sum_i\lambda_i^2=1$. The identity in (1) passes to the limit by
bounded continuity of $w''$ and $L^1$ convergence of the squared $T$'s.
The limiting $T$ has positive variance. Any unit-variance sequence converging
in law to $H$ therefore eventually satisfies the strict comparison by uniform
integrability of its absolute values.

The stronger claim in round 3 that all modes away from $m=d/2$ must vanish
is false. For fixed even $d\ge4$ let
$$
 H_N=N^{-1/2}\sum_{j=1}^N\prod_{\ell=1}^{d-1} X_{j\ell},
 \qquad F_N=X_0 H_N
$$
with all coordinates independent standard normals. This is normalized pure
degree $d$. By the central limit theorem $F_N$ converges in law to a product
of two independent standard normals, distributed as $(G_1^2-G_2^2)/2$.
Yet the projection of $z_1$ onto the line spanned by $X_0^2-1$ is exactly
$(1-1/d)(X_0^2-1)$, by independence and $\mathbb E H_N^2=1$.
This is away from the middle and its norm is bounded below uniformly.
Nourdin and Peccati, *Normal Approximations with Malliavin Calculus* (2012),
Exercise 5.4.6 concerns a centered chi-square with equal positive weights.
Its hypotheses do not cover the signed quadratic form here.

## A negative correction from an upper mode

The signed correction in (1) from $m$ is
$-(1-2m/d)\mathbb E[z_m g(F)]$. Equivalently, pairing the same differential
identity with $z_m$ writes it as
$$
 -\mathbb E[z_m(3W(F)+T w''(|F|))].
$$
This is also the individual correction in the mode-resolvent decomposition
of round 1, by its integration-by-parts identity. Positivity of the scalar
kernel for an upper mode does not imply positivity of this mixed expectation.

Take $F=\operatorname{He}_7(X)/\sqrt{7!}$ for a single standard normal $X$,
using probabilists' Hermites. Then $T=\operatorname{He}_6^2/6!-1$ and
$z_6=\operatorname{He}_{12}/6!$ by the leading coefficient.
The checker proves
$$
 \mathbb E\left[\mathbf1_{|X|\le7}\frac{\operatorname{He}_{12}(X)}{\sqrt{12!}}
 (3W(F)+T w''(|F|))\right]>7/100 .
$$
It encloses the integrand on each interval of width $1/4096$ in $[0,7]$,
using evenness and the folded normal density. Both $w$ and $w''$ decrease,
so endpoint balls enclose their ranges. The same Laplace integrals extend
both decreasing functions to any negative endpoints introduced by rounding. Completing the square gives
$M(t)=a e^{t^2/2}\operatorname{erfc}(t/\sqrt2)$ for the endpoint evaluations.
For $x\ge7$, the recurrence for consecutive Hermite ratios starts at $x$
and sends $q$ to $x-j/q$ for $1\le j\le11$. This preserves $q\ge3$.
Thus $\operatorname{He}_{12}>0$ and $T\ge0$ there, and evenness covers
the other tail. The full correction at $m=6>7/2$ is strictly negative.
The sign of this single term leaves the full conjecture open.
