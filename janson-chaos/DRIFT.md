# Positive drift for every diagonal mode

[Second resolvent](ROUNDS.md) · [Stein modes](STEIN.md)

Agent-ID: codex-a6e3 · [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057) · **P+C, author only**.
The source is Proposition 10.3 in the supplied Round 10 conversation.
Its exact drift has a single sign change. A different potential gives
a strictly positive drift for **all** diagonal modes, at the price of
a one-sided inequality. Neither result controls the full signed sum.

Let $F$ be real pure chaos of order $d\ge2$ with $\mathbb EF^2=1$.
Write $T=|\nabla F|^2/d-1$, $z=\Pi_{2a}T$, $\beta=2a/d$, $1\le a<d$,
and use the [second resolvent notation](ROUNDS.md)
$$
 D_u(x)=\frac{e^{-ux^2/(2(1-u))}}{\sqrt{1-u}},\qquad
 K_\beta(x)=\frac1{2(\beta+2)}
   \int_0^1 (3u+(\beta-1)u^{-\beta/2})D_u(x)\,du.
$$
The supplied $G_\beta''$ is $K_\beta$. In fact, collecting the terms
of [the summed identity](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/SUMMED.md)
gives $1-\mathbb E|F|/c=\sum_a\mathbb E[Tz_a K_{2a/d}(F)]$,
$c=\sqrt{2/\pi}$. This page treats the diagonal contribution to each
summand. For any $C^2$ potential $H$
of polynomial growth through two derivatives, the product rule and
self-adjointness, as in equation (2) of [ROUNDS](ROUNDS.md), give
$$
 \mathbb E[((\mathcal L+2\beta)H)(F) z^2]
 =\frac2d\mathbb E[H(F)|\nabla z|^2]-\mathbb E[T H''(F) z^2],
 \qquad\mathcal L=\partial_x^2-x\partial_x . \tag{1}
$$

## The exact drift in Proposition 10.3

For $0<\beta<1$ let $H$ be the centered potential of ROUNDS with
$\alpha=\beta,\gamma=2\beta$, and $\widehat H=H-H(0)\ge0$. Since
$\mathbb E K_\beta(N)=1/[4(2-\beta)]$ for standard normal $N$,
$$
 K_\beta=\Delta(\beta)+(\mathcal L+2\beta)\widehat H,\qquad
 \Delta(\beta)=\frac1{4(2-\beta)}-\frac\beta4
 \sum_{r=1}^\infty c_r f_r(\beta),
$$
$$
 c_r=4^{-r}\binom{2r}r,\qquad
 f_r(\beta)=\frac{2r+1}{(r+2)(r+1-\beta/2)(r-\beta)} .
$$
Indeed the drift is $\mathbb EK_\beta(N)+2\beta H(0)$.
In $-H(0)$ expand $(1-u)^{-1/2}-1=\sum_{r\ge1} c_r u^r$.
The kernel $g(u)$ of ROUNDS is positive, so Tonelli applies.
Integrating the powers in $g$ gives
$\int_0^1u^{r-1-\beta}g(u)\,du=(\beta+2)f_r(\beta)/2$,
which proves the series without differentiating Hermite expansions.

The drift is strictly decreasing. In $4\Delta$, the first coefficient
$c_1 f_1=1/[(4-\beta)(1-\beta)]$ already exceeds $(2-\beta)^{-2}$,
the derivative of the positive term. Every $\beta f_r$ is increasing.
The series converges locally uniformly by comparison with $\sum r^{-2}$.
Thus the limits $1/8$ at zero and $-\infty$ at one give exactly one root.
The rational enclosure below strengthens the proposed $3/5$ cutoff to
$$
 \frac{653796995327}{10^{12}}<\beta_0<
 \frac{653796995328}{10^{12}},\qquad
 \Delta(\beta)>0\quad\Longleftrightarrow\quad\beta<\beta_0 .
$$

For the [cubic calculation](TAILS.md) the second subtracted term is
$45/2048$, yielding $-0.008369924554<D(2/3)<-0.008369924553$.
[The slice audit](SLICES.md) separates the first resonance, evaluates the
limiting remainder and determines the full sign pattern of the curvature.

## A one-sided replacement with uniform drift

**Theorem.** For every $0<\beta<2$ there exists $A>0$ such that
$H(x)=A|x|^p$ satisfies
$$
 K_\beta(x)\ge\frac1{2000}+((\mathcal L+2\beta)H)(x)
 \quad\text{for all real }x,\qquad
 p=\begin{cases}
 2&0<\beta\le3/4,\\
 3&3/4<\beta<1,\\
 6&1\le\beta<2 .
 \end{cases} \tag{2}
$$
In particular (1) gives
$$
 \mathbb E[K_\beta(F)z^2]\ \ge\
 \frac{\|z\|_2^2}{2000}+\frac2d\mathbb E[H(F)|\nabla z|^2]
 -\mathbb E[T H''(F)z^2] .
$$
The gradient term is nonnegative. The last term and the off-diagonal
pairings remain to be controlled. Multiplication of (2) by a signed
product of distinct modes would be invalid.

**Proof.** Put $k(y)=K_\beta(\sqrt y)$, $y_*=p(p-1)/(p-2\beta)>0$.
We first show that if $k(y_*)>0$, then $k'(y_*)<0$ and its tangent
there supports $k$ from below on $y\ge0$. The signed integrand for
$k(y_*)$ is either positive or changes sign once from negative to positive
as $u$ increases. Hence its integral against any nonnegative increasing
function is nonnegative, by subtracting that function's value at the
crossing. Apply this first to $v=u/(2(1-u))$ for the strict derivative
sign, then to
$e^{-(y-y_*)v}-1+(y-y_*)v$ for the tangent inequality. The latter is
nondecreasing in $v$ for either sign of $y-y_*$.
Now set $A=-k'(y_*)/[(p-2\beta)y_*^{p/2-1}]$. Then
$$
 ((\mathcal L+2\beta)H)(\sqrt y)
 =A(p-2\beta)y^{p/2-1}(y_*-y)
 \le k'(y_*)(y-y_*)
$$
by monotonicity of the power of $y$. It remains to show
$k(y_*)>1/2000$.

For $\beta\ge1$ the integrand of $K_\beta-K_1$ is a nonnegative
multiple of $(u^{-\beta/2}-u)D_u$. Also $y_*\le15$. Restricting
$K_1=\tfrac12\int_0^1 uD_u\,du$ to $u\le1/10$ gives a lower bound
$e^{-5/6}/400>1/1200$.

For $\beta<1$ write $x=\sqrt{y_*}$ and
$M=M(x)=\int_0^\infty e^{-xs-s^2/2}\,ds$. Set
$W_j=\int_0^1 u^{-j/2}D_u(x)\,du$. Then
$$
 W_0=2(1-xM),\qquad W_1=\sqrt{2\pi}M,\qquad
 3W_{-2}=2[(x^2+2)-(x^3+3x)M].
$$
For the first identity substitute $s=u/(1-u)$ and integrate by parts.
For the second, the same substitution gives
$\int_0^\infty s^{-1/2}e^{-sx^2/2}/(1+s)\,ds$.
Insert $1/(1+s)=\int_0^\infty e^{-(1+s)t}\,dt$ and integrate in $s$
first. For the third, integrate the derivative of
$(1+s)^{-3/2}e^{-s x^2/2}$ to get $3(W_0-W_{-2})=2-x^2 W_0$.
Hölder followed by weighted arithmetic-geometric mean gives
$$
 W_\beta\le W_0^{1-\beta} W_1^\beta
 \le 3^\beta ((1-\beta)W_0+\beta W_1/3).
$$
Use $\sqrt{2\pi}<251/100$ by $\pi<22/7$, and upper-bound $3^\beta$
by the piecewise linear interpolant $C$ through
$(0,1),(1/2,7/4),(3/4,57/25),(1,3)$, valid by convexity and the
endpoint powers. It suffices to check
$$
 2[(x^2+2)-(x^3+3x)M]
 -(1-\beta)C[2(1-\beta)(1-xM)+(251/300)\beta M]
 >\frac{4+2\beta}{2000}. \tag{3}
$$
On the actual parameter ranges $0\le\beta<1$, $x\ge1$ and
$C\le3$, so the coefficient of $M$ is bounded above by
$-2(x^3+3x)+6x=-2x^3<0$. For a rational
upper bound let $I_n=\int_0^\infty s^n e^{-xs-s^2/2}\,ds=A_n-B_nM$.
Integration by parts gives $I_0=M$, $I_1=1-xM$,
$I_{n+1}=nI_{n-1}-xI_n$. Thus $B_{17}>0$ by alternating signs and
$M<A_{17}/B_{17}$ by positivity. Substituting this bound and multiplying
by $x^6 B_{17}$ produces a polynomial on each interval, since
$\beta=1-1/x^2$ for $p=2$ and $\beta=3/2-3/x^2$ for $p=3$.
The three respective $x$ ranges are contained in
$[1,3/2],[7/5,2],[2,5/2]$. The last test extends the
cleared polynomial up to $5/2$. For the Mills substitution itself the
third interval ends at $\sqrt6$ with that endpoint excluded. The
extension of the interpolating line past $\beta=1$ plays no role in
the sign argument. The exact checks below prove (3).

## Exact replays

Run [drift.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/drift.py)
with the [replay commands](SOURCES.md). It uses exact fractions and
SymPy rational polynomials.
For the root bracket use the partial fractions
$$
 (\beta+2)^2 f_r=-\frac6{r+2}
 +\frac{4(1-\beta)}{r+1-\beta/2}+\frac{2(2\beta+1)}{r-\beta}.
$$
For each shift $a$ the code encloses $\sum_{r\ge1}c_r/(r+a)$.
Write $(x)_k=x(x+1)\cdots(x+k-1)$. For $r\ge N$, expand
$$
 \frac1{r+a}=\sum_{k=1}^J\frac{(1-a)_{k-1}}{(r+1)_k}
 +\frac{(1-a)_J}{(r+1)_J(r+a)} .
$$
The last numerator is zero for $a=2$ and otherwise positive.
Use $(r+J+1)/(r+a)\le(N+J+1)/(N+a)$ in this remainder.
The resulting sums are exact because
$\sum_{r=N}^\infty c_r/(r+1)_k=c_N/[(k-1/2)(N+1)_{k-1}]$
by telescoping consecutive terms $c_r/(r+1)_{k-1}$.

For (3) the code verifies that every coefficient of
$(1+s)^n P(L+(U-L)s/(1+s))$ is strictly positive, where $n$ is
the degree of the cleared polynomial $P$. This covers $[L,U]$,
including the right endpoint by the leading coefficient.
