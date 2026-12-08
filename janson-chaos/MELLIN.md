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

For **each fixed** $0<p<1$ the first line of (7) holds strictly for
the unit one-variable Hermites $F_n=\operatorname{He}_n(G)/\sqrt{n!}$
of all sufficiently large odd orders, even though
$M_n=\mathbb E|F_n|\to0$. Thus those two signed inequalities by
themselves cannot characterize maximizers.

Indeed all signed moments involved vanish by oddness. By
[Larsson-Cohn, Theorems 2.1(a), 4.3 and Remark 4.4](https://archive.ymsc.tsinghua.edu.cn/pacm_download/116/7787-11512_2006_Article_BF02384506.pdf#page=8),
$n^{1/4}F_n$ converges in law with absolute moments of each fixed
order $0<s<2$ to $(2/\pi)^{1/4}e^{G^2/4}\sin\Theta$, for independent
uniform $\Theta$ on the circle. Discarding the common scale, Gaussian
integration and the beta integral give
$$
 R(s)=\frac{\mathbb E|e^{G^2/4}\sin\Theta|^s}{\mu_s}
     =\frac{2^{-s/2}}{\Gamma(1+s/2)\sqrt{1-s/2}}.
$$
It suffices to show $R(p)R(1-p)>R(1)$.
Set $D(p)=\log R(p)+\log R(1-p)-\log R(1)$. It vanishes at both
endpoints, and with $\psi_1=(\log\Gamma)''$ one has
$$
 -4 D''(p)=\psi_1(1+p/2)+\psi_1(1+(1-p)/2)
           -2/(2-p)^2-2/(1+p)^2 .
$$
For $x>0$, the series $\psi_1(x)=\sum_{k\ge0}(x+k)^{-2}$ and the
trapezoid bound for the convex last summand as a function of $k$ give
$\psi_1(x)>x^{-2}+(x+1)^{-1}+1/[2(x+1)^2]$.
Writing $u=p(1-p)\in[0,1/4]$ yields the lower bound
$$
 \frac{4(13-2u)}{(6+u)^2}+\frac{18}{20+u}
 +\frac{2(41-2u)}{(20+u)^2}-\frac{2(5-2u)}{(2+u)^2}.
$$
At zero this is $89/1800$. It increases since the first three terms
have total absolute derivative at most
$152/216+18/400+244/8000<1$, while the last derivative is
$4(7-u)/(2+u)^3>2$. Thus $D$ is strictly concave, proving the claim.
The threshold in $n$ here may depend on $p$. No uniform assertion
near $p=0,1$ follows.
