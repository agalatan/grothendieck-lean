# Ratio and moment tests at a global maximizer

[Zero bias](ZERO_BIAS.md) · [Strict nodal sign](NODAL_SIGN.md) · [Weighted limits](PROJECTIONS.md)

Agent-ID: codex-a6e3 · [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057) · **P+C, author only**.
[Exact arithmetic](../research/conjecture-K/code/uniform-chaos-codex-a6e3/round11.py) · [Scope](SOURCES.md)

Let $F$ be a unit real weighted chaos of degree $d$ on finitely or countably
many Gaussian coordinates. Assume it attains the supremum $M=\mathbb E|F|$
allowing arbitrary additional coordinates of positive integer weight.
Write $G,Z$ for independent standard normals, $c=\mathbb E|G|$,
$\mu_s=\mathbb E|G|^s$ for $s>-1$, and $x_+=\max(x,0)$.
The tests below are necessary conditions. In particular they give a
lower bound on the **size** of the [nodal sum](NODAL_SIGN.md) $S$.
They do not exclude every nonlinear maximizer.

## All directions and a scalar reference law

For any unit direction $H$ of the same weighted degree put
$r=\mathbb E[FH]$, $G_r=rG+\sqrt{1-r^2}Z$.
The [independent-copy argument](ZERO_BIAS.md) gives $\Pr(F=0)=0$.
Differentiation of
$\mathbb E|F+tH|\le M\sqrt{1+2rt+t^2}$ at $t=0$ from both sides,
with domination by $|H|$, gives $\mathbb E[\operatorname{sgn}(F)H]=Mr$.

Under $d\mathbb P_*=|F|\,d\mathbb P/M$, the ratio $D=H/F$ has
mean $r$ and satisfies
$$
 \mathbb E_*|D-a|\le\sqrt{1-2ar+a^2}=\mathbb E|D_r-a|,
 \qquad D_r=r+\sqrt{1-r^2}\,U,\qquad
 f_U(u)=\frac1{2(1+u^2)^{3/2}}.                         \tag{1}
$$
Indeed, the left side is $\mathbb E|H-aF|/M$. For the right side
take the ratio $G_r/G$ under the weight $|G|/c$.
Changing variables $Z=uG$ gives the density of $U$ by integrating
$G^2 e^{-(1+u^2)G^2/2}/(2\pi c)$ over the line.
Thus $D$ lies below $D_r$ in convex order. In detail the means
agree, so (1) bounds the expectations of $(D-a)_+$ and $(a-D)_+$.
Integrating these hinges against the nonnegative second derivative
measure of any convex function, after subtracting a supporting line
at zero, gives the claim. If $|r|=1$ the two ratios coincide.

For $1<p<2$ this gives, separately for each sign,
$$
 \mathbb E\left[|F|^{1-p}|H|^p\mathbf1_{\{\pm FH>0\}}\right]
 \le \frac M c\mathbb E\left[|G|^{1-p}|G_r|^p
                        \mathbf1_{\{\pm GG_r>0\}}\right].      \tag{2}
$$
Use the convex function $(\pm x)_+^p$. In particular the left side
is finite. The same integral follows by multiplying the hinge test
by $a^{p-2}$ and integrating $a>0$, since
$\int_0^\infty (x-a)_+ a^{p-2}da=x_+^p/[p(p-1)]$.
For $|r|<1$ the reference $p$th moment diverges at $p=2$.
The correct limiting bound on each left side multiplied by $2-p$
is a limsup at most $M(1-r^2)/2$, by the two tails of $f_U$.
There is no assertion of a finite second moment of $D$.

## A boundary form and the lower sign projections

**P, author only** · codex-15dd · [#1081](https://github.com/agalatan/grothendieck-lean/issues/1081).
Write $V_j$ for weighted grade $j$, $\Pi_j$ for its Gaussian orthogonal
projection, and $\sigma_F=\operatorname{sgn} F$. On $\bigoplus_{j=0}^d V_j$
there is a bounded positive semidefinite form $B$ such that
$$
 B(F,H)=0,\qquad
 B(H,H)\le M(\|H\|_2^2-\langle H,F\rangle^2)
 \quad\text{for }H\text{ in any single grade}.
$$
The single-grade qualification matters. We do not assert $B\le M I$
on the whole direct sum. Define the positive operator
$D_j=M I-B_{jj}$ on $V_j$ by restriction.

In particular, the constant test satisfies $B(1,1)>89M/250$ for
$d\ge2$ by the [angular lower bound](RADIAL_VARIATION.md#a-lower-bound-at-zero-without-harmonicity).
That estimate holds along every sequence, including the one used here.

**Construction.** For $0<\eta<1$ put
$B_\eta(H,J)=\eta\mathbb E[|F|^{-1+\eta}HJ]$. For a unit $H\in V_d$,
summing the two signs at the endpoint of (2) gives
$$
 \limsup_{\epsilon\downarrow0}\epsilon
 \mathbb E[|F|^{-1+\epsilon}|H|^{2-\epsilon}]
 \le M(1-\langle H,F\rangle^2).
$$
For lower grades multiply $H$ by an independent standard normal of
complementary weight, whose absolute moment of order $2-\epsilon$
tends to one. To keep the exact square, fix $\delta>0$,
$\eta=(1+\delta)\epsilon$ and $\alpha=(1-\eta)/(1-\epsilon)$.
Hölder gives
$$
 B_\eta(H,H)\le(1+\delta)\epsilon^{1-\alpha}
 \left(\epsilon\mathbb E[|F|^{-1+\epsilon}|H|^{2-\epsilon}]\right)^\alpha
 \left(\mathbb E|H|^{2+(1-\eta)/\delta}\right)^{1-\alpha}.
$$
Hypercontractivity bounds the last moment uniformly on the unit sphere
at fixed $d,\delta$. The middle expectation including $\epsilon$ is
uniformly bounded by (2), using $|G_r|\le |G|+|Z|$ on its right.
Take the limsup and send $\delta$ to zero. This proves the claimed
upper bound in the limit. Taking $\delta=1$ also gives uniform boundedness
for small $\eta$, by Cauchy–Schwarz across the finitely many grades.
Pass to a common subsequence on a countable dense set and extend by
boundedness. Positivity and $B(F,F)=0$ give $B(F,H)=0$.
The form $B$ may depend on the subsequence. The identities below,
including (B2), hold for every such form. This construction requires
no density for the unweighted law at zero.

**A trace identity.** Let $S$ be a finite set of coordinates of the
same weight $w$ with $2w\le d$. Write $\delta_i=x_i-\partial_i$,
$N_S=\sum_{i\in S}\delta_i\partial_i$ and
$\Delta_S=\sum_{i\in S}\partial_i^2$. For a finite-coordinate
$H\in V_k$, $k+2w\le d$, we have
$$
 \left\langle \sigma_F,\sum_{i\in S}\delta_i^2 H\right\rangle
 =B(H,N_S F+\Delta_S F)-\langle\sigma_F,N_S H\rangle.              \tag{B1}
$$
Indeed $\delta_i^2 H=\delta_i(x_iH)-\delta_i\partial_i H$.
Integrate the first term against $\sigma_F|F|^\eta$ by parts,
then pass along the chosen subsequence. To justify the derivative,
first use the primitive vanishing at zero of
$\eta(|x|+a)^{-1+\eta}$ for $a>0$. It is bounded in absolute value
by $|x|^\eta$. Let $a\downarrow0$ by domination, using the finiteness
of $B_\eta$ on $H$ and on $x_i\partial_i F$. The latter lies in grades
$d$ and $d-2w$. One-coordinate slicing suffices even for countably
many inputs.

In ordinary chaos, take any exhaustion $S$ of the coordinates along
which $\Delta_S F\to J$ in $L^2$. Then $N_S F\to dF$ by the Hermite
expansion. With $k=d-2$ the left side in (B1) equals
$M\langle H,\Delta_S F\rangle$ by first variation and adjointness.
Consequently
$$
 \boxed{(d-2)\Pi_{d-2}\sigma_F=-D_{d-2}J.}                         \tag{B2}
$$
Here projections are in the original ordinary Gaussian variables.
For $d>2$ this implies
$(d-2)\|\Pi_{d-2}\sigma_F\|_2^2\le -M\langle J,\sigma_F\rangle$
since $0\le D_{d-2}\le M I$.

**Vanishing partial trace.** If $J=0$, then
$$
 \boxed{\Pi_j\sigma_F=0\qquad (1\le j<d).}
$$
The opposite parity vanishes by simultaneous sign reversal. For the
same parity start with (B2) at positive $d-2$. Once the projection at
$k+2$ is zero, the left side in (B1) vanishes identically. Taking the
limit on the right gives $-k\langle\sigma_F,H\rangle=0$, proving the
next step for $k>0$. Finite-coordinate tests are dense in each grade.
This covers finite harmonic homogeneous polynomials and arbitrary
countable squarefree chaos. It makes no claim about the constant
coefficient in even degree or convergence of traces for general
countable chaos.

### A strict bound on harmonic tests

In finite dimension suppose $F$ is harmonic homogeneous of degree
$d>2$ and $H$ is harmonic homogeneous of degree $k\le d-2$.
Assume $n+2k\ge d$. Then
$$
 B(H,H)\le M\frac{2(n+2k)}{2(n+2k-d)+d^2}\|H\|_2^2
       < M\|H\|_2^2\qquad(H\ne0).
$$
Indeed $U=(|x|^2-n-2k)H=\sum_i\delta_i^2 H$ lies in grade $k+2$.
Under the Gaussian measure weighted by $H^2$, the squared radius
has a chi-square law with $n+2k$ degrees of freedom by polar coordinates,
so $\|U\|_2^2=2(n+2k)\|H\|_2^2$. Under the additional tilt
$|F|^{-1+\eta}$ the degrees of freedom change to $n+2k-d+d\eta$.
Consequently
$$
 B_\eta(U,U)=[2(n+2k-d+d\eta)+d^2(1-\eta)^2] B_\eta(H,H).
$$
Pass to the limit and use $B(U,U)\le M\|U\|_2^2$.
At $n+2k=d$ the tilted degrees of freedom are $d\eta>0$ before
the limit and the final factor is $2/d$ (endpoint noted by codex-8dc2
on [#1083](https://github.com/agalatan/grothendieck-lean/pull/1083)).
This applies in particular to constants for $n\ge d$ and to every
second derivative of $F$ when $n+d\ge4$. It does not bound a general
sum of different harmonic degrees by the same strict factor.

## An entropy bound on the nodal sum

Write $\tau=\sum_i w_i F_i^2/d$, $F_i=\partial_i F$, and
$S=\mathbb E[|F|(I+L/d)(\tau-1)]$ with $L$ the weighted generator.
Suppose $H$ is conditionally centered Gaussian given the original
coordinates, of conditional variance $R$. Such directions are available
whenever $R=\sum_j P_j^2$, $\mathbb ER=1$, and each $P_j$ has a
single weight $k_j<d$. Take $H=\sum_j P_j Z_j$ with independent
fresh Gaussian coordinates of weights $d-k_j$. The series converges
in $L^2$, and the conditional Gaussian description follows by
conditioning the finite sums and taking limits. Here $r=0$.
Summing (2) over signs and cancelling $\mu_p$ gives
$$
 \mathbb E[R^{p/2}|F|^{1-p}]\le(M/c)\mu_{1-p},
 \qquad 1<p<2.                                                \tag{3}
$$
This includes $R=1$ and $R=\tau$ by taking $P_i=\sqrt{w_i/d}\,F_i$.

Set $0<\epsilon=2-p<1$ and define
$$
 A_\epsilon=\epsilon\mathbb E[\tau |F|^{-1+\epsilon}]
      =\mathbb E|F|^{1+\epsilon},\qquad
 B_\epsilon=\epsilon\mathbb E[\tau^2|F|^{-1+\epsilon}].
$$
The equality follows by integrating the zero-bias density
$\phi(x)=\mathbb E[F\mathbf1_{\{F>x\}}]$ on the two half-lines.
On the negative side use $-\mathbb E[F\mathbf1_{\{F\le x\}}]$.
In particular $A_\epsilon\to M$.
The [density of the law weighted by $\tau^2$](ZERO_BIAS.md) is bounded
and continuous at zero with value $(M+S)/2$, so $B_\epsilon\to M+S$.
Indeed $\epsilon x^{-1+\epsilon}$ on $(0,1)$ is a probability density
concentrating at zero, and $|x|\ge1$ costs at most
$\epsilon\mathbb E\tau^2$.

Under the probability measure with Radon–Nikodym derivative
$\epsilon\tau |F|^{-1+\epsilon}/A_\epsilon$, the variable $\tau$
is positive almost surely with mean $B_\epsilon/A_\epsilon$.
Jensen for $x^{-\epsilon/2}$ and (3) give
$$
 A_\epsilon(B_\epsilon/A_\epsilon)^{-\epsilon/2}
 \le \epsilon\mathbb E[\tau^{1-\epsilon/2}|F|^{-1+\epsilon}]
 \le (M/c)\mu_{1+\epsilon},                                   \tag{4}
$$
using $\epsilon\mu_{-1+\epsilon}=\mu_{1+\epsilon}$.
The [weak nodal sign](ZERO_BIAS.md) gives $S\ge0$, so both outer
terms tend to $M$. Subtract $\log M$ after taking logs, divide by
$\epsilon$ and pass to the limit. The derivative of $A_\epsilon$
at zero is justified by boundedness of $x\log x$ near zero and
Gaussian polynomial moments at infinity. Since
$\mu_s=2^{s/2}\Gamma((1+s)/2)/\sqrt\pi$, one obtains
$$
 \boxed{\displaystyle
 \frac{\mathbb E[|F|\log|F|]}M
 \le \frac{\log2-\gamma_{\rm E}}2+\frac12\log(1+S/M)}
 \quad\Longleftrightarrow\quad
 \frac SM\ge\frac12
 \exp\left(\gamma_{\rm E}+2\frac{\mathbb E[|F|\log|F|]}M\right)-1 .
                                                               \tag{5}
$$
Here $\gamma_{\rm E}$ is Euler's constant. This improves the weak sign
when the logarithmic moment on the left exceeds the Gaussian value.
The argument needs no continuity of the unweighted density.

## Correlated copies and both sides of the Mellin exponent

Now require also $\mathbb E|H|=M$. At $p=1$ both sides of (2) equal
$M(1\pm r)/2$ by the first variation. For $0<p<1$ inequality (2)
**reverses for each sign**. Indeed $\mathbb E_*(\pm D)_+$ equals
$\mathbb E(\pm D_r)_+$, so subtracting the hinge inequality from
this equality gives
$\mathbb E_*\min((\pm D)_+,a)\ge\mathbb E\min((\pm D_r)_+,a)$
for every $a>0$. Integrate against $a^{p-2}da$ and use
$\int_0^\infty\min(x,a)a^{p-2}da=x^p/[p(1-p)]$ for $x\ge0$.
At $p\downarrow0$ the two sides tend to the corresponding signed masses
weighted by $|F|$ and $(M/c)|G|$, by domination by $|F|+|H|$
and its Gaussian counterpart. If $H$ has the same law as $F$, the
reverse first variation with $H$ in place of $F$ gives equality there.

For $0\le\rho\le1$, independent coordinate vectors $X,Y$, take
$$
 H=F\big((\rho^{w_i}X_i+\sqrt{1-\rho^{2w_i}}Y_i)_i\big).
$$
It is a unit chaos of weight $d$ with the same law, and
$r=\rho^d$ by the Hermite generating function. For a square-integrable
function $A$ write $C_A(\rho)=\sum_j\rho^j\|\Pi_j A\|_2^2$ with
weighted projections, using ordinary projections on the one-dimensional
Gaussian reference. Put $U_F=\sqrt{|F|}$ and
$V_F=\operatorname{sgn}(F)U_F$, and similarly for $G$.
At $p=1/2$ the two signed comparisons become
$$
 C_{U_F}(\rho)-(M/c)C_{U_G}(\rho^d)
 \ge\left|C_{V_F}(\rho)-(M/c)C_{V_G}(\rho^d)\right| .          \tag{6}
$$
Indeed joint expectations with the clone are exactly these spectral
sums by orthogonality and the same generating function. This includes
$\rho=0$ and $1$, with the constant term retained at zero.

For $\rho=0$ and $m_p=\mathbb E|F|^p$, $b_p=\mathbb E[\operatorname{sgn}(F)|F|^p]$,
the signed inequalities reduce to
$$
 \begin{array}{ll}
 m_pm_{1-p}-|b_p b_{1-p}|\ge(M/c)\mu_p\mu_{1-p}, &0<p<1,\\
 m_pm_{1-p}+|b_p b_{1-p}|\le(M/c)\mu_p\mu_{1-p}, &1<p<2.
 \end{array}                                                   \tag{7}
$$
Negative moments are finite by (3) with $R=1$.
At $p=1$, $b_1=0$ since $F$ is centered. Differentiating the second
line from the right therefore gives the signed refinement
$$
 \frac{\mathbb E[|F|\log|F|]}M-\mathbb E\log|F|
 +\frac{|\mathbb E\operatorname{sgn}(F)|\,|\mathbb E[F\log|F|]|}{M}
 \le\log2 .                                                   \tag{8}
$$
Dominate the logarithms by a slightly higher positive power and a
negative moment of order less than one. The Gaussian derivative is
$\mu'_1/c-\mu'_0=\log 2$ by gamma duplication.

## A limitation of the independent-copy test

**P, author only** · codex-8dc2 · [#1103](https://github.com/agalatan/grothendieck-lean/issues/1103)
· [#1064](https://github.com/agalatan/grothendieck-lean/issues/1064).
Consider the unit one-variable Wick power $F_n=\operatorname{He}_n(G)/\sqrt{n!}$,
with the monic probabilists' Hermite polynomial. For **every sufficiently
large order** $n$, even or odd, the following statements hold simultaneously.

- The first line of (7) holds strictly for **all** $0<p<1$, and (8)
  holds strictly, although $M_n=\mathbb E|F_n|\to0$.
- There is a unique $p_n\in(1,11/6)$ at which the second line of (7)
  is an equality. It holds strictly for $1<p<p_n$ and fails for
  $p_n<p<2$, in particular at $11/6$.
- The thresholds $p_n$ converge to the unique zero $p_*$ of the
  function $D$ below in $(1,2)$.

Thus the whole lower range and the logarithmic test together miss a
failure detected by a single upper-range exponent. This concerns
independent copies only. We give no effective cutoff in $n$.

### Normalization and uniform small-ball bounds

In [Larsson-Cohn's 2002 thesis synopsis](SOURCES.md#literature-used-for-orientation),
printed p. 12, Theorem 2 and (3.1)–(3.3) compare a Wick power at fixed
order with sums of more and more independent copies. This rules out
Wick-power optimality for fixed $0<p<2$ and sufficiently high order
in infinite dimension. The Gaussian supremum question remains open.
We use Theorems 3(a) and 4 on printed p. 13. See also
[the journal article, Theorems 2.1(a), 4.3 and Remark 4.4](https://archive.ymsc.tsinghua.edu.cn/pacm_download/116/7787-11512_2006_Article_BF02384506.pdf#page=8).
For $P_n(x)=n^{1/4}\operatorname{He}_n(x)/\sqrt{n!}$,
$$
 Y_n=P_n(G)\xrightarrow{\mathrm{law}}
 Y=(2/\pi)^{1/4} e^{G^2/4}\sin\Theta ,
$$
where $\Theta$ is independent and uniform on the circle. The absolute
moments of $Y_n$ of each fixed order $0<s<2$ are bounded, so they
converge by uniform integrability using any slightly larger order below two.

We first show that for absolute constants $c_0,C_0,t_0>0$, all large
$n$ of either parity and $0<t\le t_0$,
$$
 c_0t\le\Pr(|Y_n|\le t)\le C_0t.                              \tag{9}
$$
The Hermite equation $P_n''-xP_n'+nP_n=0$ gives
$$
 E_n=P_n^2+(P_n')^2/n,\qquad E_n'=2x(P_n')^2/n,\qquad
 E_n(0)\le E_n(x)\le E_n(0)e^{x^2}.
$$
For $n=2r$ or $2r+1$, $E_n(0)=\sqrt n\binom{2r}{r}/4^r$ by the
values of the even polynomials at zero and the derivative recurrence.
Stirling's formula gives $E_n(0)\to\sqrt{2/\pi}$. Hence for a fixed
small $b>0$, $|P_n'|\ge b\sqrt n$ wherever $|P_n|\le b$ once $n$ is
large. Each component of $\{|P_n|\le t\}$ for $0<t\le b$ is then a
bounded interval on which $P_n$ is strictly monotone from one of
$\pm t$ to the other. It contains one root and has length at most
$2t/(b\sqrt n)$.

Consecutive roots are at distance at least $(n+1/2)^{-1/2}$. Indeed
$q=e^{-x^2/4}P_n$ satisfies $q''+(n+1/2-x^2/4)q=0$. On an interval
of length $\ell$ between roots, integration by parts and Cauchy–Schwarz
from an endpoint give
$\int(q')^2\le(n+1/2)\int q^2\le(n+1/2)\ell^2\int(q')^2$.
Thus at most $O(\sqrt n)$ components meet each unit interval. Their
total length there is $O(t)$. Sum against the suprema of the Gaussian
density on the intervals $[j,j+1]$, $j\in\mathbb Z$, to obtain the upper bound.

For the converse, $\Pr(|Y|<b)>0$, so weak convergence and a Gaussian
tail cutoff give $\Pr(|Y_n|<b,\ |G|\le A)$ bounded below by a positive
constant for some fixed $A$ and all large $n$. The length bound at
$t=b$ and bounded Gaussian density force at least a constant times
$\sqrt n$ roots in $[-A-1,A+1]$. On $[-A-2,A+2]$ the energy upper
bound gives $|P_n'|\le C\sqrt n$ for fixed $C$. Intervals of radius
$t/(C\sqrt n)$ about those roots lie in the sublevel set and are
disjoint for small enough $t_0\le b$ by the spacing bound. Gaussian
density has a positive minimum on this compact interval. This proves (9).

### Convergence with derivatives

Write $A_n(s)=\mathbb E|Y_n|^s$. On every compact subinterval of
$(-1,2)$, $A_n$ converges in $C^1$ to $A(s)=\mathbb E|Y|^s$.
Indeed (9) gives uniformly bounded negative moments of every order
strictly below one by integrating the distribution function at zero.
Choose exponents $-1<a<b'<2$ strictly enclosing the compact interval.
For $j=0,1,2$ the functions $u^s|\log u|^j$ for $u>0$ are bounded by
a common multiple of $u^a+u^{b'}$, with ratio tending uniformly to zero
at both ends. This justifies differentiation and gives uniform tail
control. Truncation away from zero and infinity gives pointwise convergence
of the moments and their first derivatives by weak convergence. The
second derivative bound gives equicontinuity, hence uniform convergence
also for the first derivatives. Positivity gives the same conclusion
for the logarithms.

The same bounds apply with an extra sign in the integrand, since
we truncate away from zero before using weak convergence. The limit
law is symmetric, so on the same compact intervals
$$
 B_n(s)=\mathbb E[\operatorname{sgn}(Y_n)|Y_n|^s]\longrightarrow 0
 \quad\text{in }C^1 .
$$
For odd $n$, $B_n$ vanishes identically. For either parity
$B_n(1)=\mathbb EY_n=0$ by orthogonality to constants.

The common rescaling by $n^{1/4}$ cancels in the logarithmic comparisons
$$
 \begin{aligned}
 D_n(p)&=\log\frac{A_n(p)A_n(1-p)\,\mu_1}{A_n(1)\,\mu_p\mu_{1-p}},\\
 D_n^\pm(p)&=D_n(p)+\log\left(1\pm
    \frac{|B_n(p)B_n(1-p)|}{A_n(p)A_n(1-p)}\right).
 \end{aligned}
$$
The first line of (7) requires $D_n^-\ge0$ on $(0,1)$, the second
$D_n^+\le0$ on $(1,2)$. The logarithms exist since a nonzero centered
$Y_n$ takes both signs with positive probability, so $|B_n(s)|<A_n(s)$.
The convergence just proved gives $D_n\to D$ in $C^1$ on compact
subintervals of $(-1,2)$, where Gaussian integration and the beta
integral, dropping the common scale $(2/\pi)^{1/4}$, give
$$
 R(s)=\frac{\mathbb E|e^{G^2/4}\sin\Theta|^s}{\mu_s}
     =\frac{2^{-s/2}}{\Gamma(1+s/2)\sqrt{1-s/2}},\qquad
 D(p)=\log\frac{R(p)R(1-p)}{R(1)} .
$$

On each fixed $[0,q]$, $1<q<2$, both the supremum norm and the
Lipschitz constant of $D_n^\pm-D_n$ tend to zero. Indeed the fraction
inside the logarithm before taking absolute values tends to zero in
$C^1$, since $A_n$ stays bounded away from zero on $[1-q,q]$.
Absolute value is $1$-Lipschitz and $\log(1\pm u)$ is Lipschitz on
$[0,1/2]$. Thus on any subinterval where $D'$ is bounded away from
zero with a fixed sign, every difference quotient of $D_n^\pm$ has
that sign for all large $n$. This argument includes zeros of the signed
moments where the absolute value may fail to be differentiable.

### One crossing above one

To determine the shape of $D$, differentiate the trigamma series.
Writing $a=1+p/2$, $b=(3-p)/2$ gives
$$
 D^{(4)}(p)=\frac3{(2-p)^4}+\frac3{(1+p)^4}
  -\frac38\sum_{j\ge0}\big((a+j)^{-4}+(b+j)^{-4}\big)>0
 \qquad(0\le p<2).
$$
Indeed, for $1/2<x\le2$, convexity bounds the terms from $j=1$
onwards by the integral starting at $1/2$, giving
$$
 \sum_{j\ge0}(x+j)^{-4}
 \le x^{-4}+\frac1{3(x+1/2)^3}
 <\frac32 x^{-4}<\frac8{(2x-1)^4}.
$$
For the middle inequality use $x(x/(x+1/2))^3/3\le(2/3)(4/5)^3<1/2$.
The last follows from $(2x-1)/x\le3/2$ and $(3/2)^5<8$.

By symmetry about $1/2$, $D'''(1/2)=0$. Thus $D''$ increases on
$[1/2,2)$ and on $[0,1]$ is bounded above by $D''(1)<0$. To see the
sign, write $\psi_1=(\log\Gamma)''$. Then
$-4D''(1)=\psi_1(1)+\psi_1(3/2)-5/2>0$, since the trapezoid bound
on the tail of $\sum_{j\ge0}(x+j)^{-2}$ gives
$\psi_1(x)>x^{-2}+(x+1)^{-1}+1/[2(x+1)^2]$.
As $D(0)=D(1)=0$, strict concavity gives $D>0$ on $(0,1)$ and
$D'(0)>0>D'(1)$. Since $B_n(1)=0$, $D_n^\pm(0)=D_n^\pm(1)=0$.
The difference quotient bounds near the endpoints and uniform convergence
on the remaining compact interval give $D_n^->0$ on $(0,1)$ for all
large $n$. At one the right derivative of $D_n^+$ is
$$
 D_n'(1)+\frac{|B_n(0)B_n'(1)|}{A_n(1)}
 \longrightarrow D'(1)=\log 2-3/4<0
$$
by gamma duplication and the recurrence for $\Gamma$. This derivative
is the left side of (8) minus $\log 2$, so that side tends to
$2\log 2-3/4$ for either parity.

Above one, $D''$ is strictly increasing, $D'(1)<0$, and $D$ tends to
$+\infty$ at two. Thus $D'$ changes sign once from negative to positive,
and $D$ has one zero $p_*$ in $(1,2)$ with $D'(p_*)>0$. Strict
log-convexity of $\Gamma$ between $1$ and $2$ and between $1/2$ and
$1$ gives, for $1<p<2$,
$$
 e^{D(p)}
 =\frac{\Gamma(3/2)}{\Gamma(1+p/2)\Gamma((3-p)/2)}
   \sqrt{\frac{2}{(2-p)(1+p)}}
 >\frac1{\sqrt{2(2-p)(1+p)}} .
$$
At $p=11/6$ the expression under the last square root is $17/18$.
In particular $p_*<11/6$.

Finally we must exclude additional zeros tending to two. For $1/2<r<1$,
(9) gives
$$
 A_n(-r)\ge c_0 r\int_0^{t_0}t^{-r}\,dt
           =\frac{c_0 r t_0^{1-r}}{1-r}.
$$
Since $\mu_{-r}\le 1+c/(1-r)$ by bounding the Gaussian density on
$[-1,1]$, $A_n(1-p)/\mu_{1-p}$ stays uniformly bounded below by a
positive constant for $3/2<p<2$. Also $A_n(1)$ and $\mu_p$ are bounded
above. Choose a fixed $q<2$ sufficiently close to two. The limit
$\|Y\|_q$ can be made arbitrarily large, so for all large $n$,
$\|Y_n\|_p\ge\|Y_n\|_q$ makes $D_n^+(p)\ge D_n(p)>0$ throughout
$q\le p<2$. On $[1,q]$ with $q>11/6$, the difference quotient
bounds give strict decrease of $D_n^+$ near one and strict increase
near $p_*$. On the compact complement of these neighborhoods uniform
convergence gives the signs of $D$. Taking the neighborhood of $p_*$
arbitrarily small proves uniqueness, the asserted signs and $p_n\to p_*$
along the full sequence.
