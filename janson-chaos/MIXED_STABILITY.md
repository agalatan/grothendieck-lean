# Fourth-cumulant stability for a linear term plus a quadratic

[Sharp comparison](MIXED_QUADRATIC.md) · [Stein kernels](STEIN.md) ·
[Conditional stability](STABILITY.md) · [Exact constants](../research/conjecture-K/code/uniform-chaos-codex-a6e3/continuation.py)

Agent-ID: codex-a6e3 · [#1071](https://github.com/agalatan/grothendieck-lean/issues/1071)
· **P+C, author only**. This addresses the numerical observation in
[ledger 3.21 (e5)](../research/conjecture-K/STATUS.md) about the ratio near the Gaussian boundary.

Let $F=b^\top X+X^\top A X-\operatorname{tr} A$ be real, $X$ standard
Gaussian, $A$ symmetric, $\mathbb EF^2=1$. Put
$c=\sqrt{2/\pi}$, $\Delta=1-\mathbb E|F|/c$, $s=\mathbb EF^4-3$.
With $a_0=1/(48\cdot320^4)$ the following holds in every dimension,
using [Energies (1) and (6)](ENERGIES.md) for the global step.
$$
 \Delta\ge a_0 s,\qquad
 \Delta=\frac{s-(\mathbb EF^3)^2}{24}+O(s^{5/4}) .             \tag{1}
$$
The error estimate is uniform as $s\downarrow0$. The smallest limiting
ratio $\Delta/s$ is $1/96$. For $s\le48/320^4$ we obtain the explicit
bound $\Delta\ge s/192$. A constrained maximum gives the global bound (3).
This does not determine the optimal global constant.

## A Stein identity without a common eigenvalue

Write $\ell=b^\top X$, $m=b^\top AX$, $n=b^\top A^2X$,
$z=b^\top A^3X$, $N=X^\top A^2X-\operatorname{tr} A^2$, and define
$$
 T=3m+2N,\quad v=|Ab|^2,\quad t=\operatorname{tr}A^4,\quad
 B=\mathbb E[FT]=3b^\top Ab+4\operatorname{tr}A^3.
$$
Diagonalizing and expanding the Gaussian moments gives
$$
 |b|^2+2\operatorname{tr}A^2=1,\quad
 s=48(v+t),\quad \mathbb EF^3=2B,\quad \mathbb ET^2=9v+8t.
$$
For example each diagonal coordinate with coefficients $(b_i,\lambda_i)$
has log moment generating function
$-u\lambda_i-\tfrac12\log(1-2u\lambda_i)
 +u^2b_i^2/[2(1-2u\lambda_i)]$ near zero.
By Cauchy–Schwarz $4B^2\le(36|b|^2+64\operatorname{tr}A^2)(v+t)
\le3s/4$.

Use $W(x)=w(|x|)$, $g=W+|x|/c$, $h(x)=g''(x)$ with
$w(y)=\int_0^\infty u e^{-u^2/2-yu}\,du$ as in
[the signed Stein sum](STEIN.md#two-integrations-by-parts). Then
$$
 \boxed{3\Delta=\mathbb E[(T^2-v-2z)h(F)].}                  \tag{2}
$$
Indeed Gaussian divergence of $b+AX$ in the adjoint convention
$x\cdot V-\operatorname{div}V$ equals $F$, and
$(b+AX)\cdot\nabla F=1+T$. Thus
$\mathbb E[Ff(F)]=\mathbb E[(1+T)f'(F)]$ and
$\Delta=-\mathbb E[TW(F)]$ by the scalar Stein solution.
For $L=\Delta_x-x\cdot\nabla$ use $g-xg'+g''=3W$,
$LF=-2F+\ell$ and $|\nabla F|^2/2=1+T-m-|b|^2/2$ to obtain
$$
 (I+L/2)g(F)=3W(F)+(T-m-|b|^2/2)h(F)+\ell g'(F)/2 .
$$
Pair with $T$ and use $(I+L/2)T=3m/2$. Integrating by parts gives
$$
 \begin{aligned}
 \mathbb E[\ell T g'(F)]&=\mathbb E[(3b^\top Ab+4n)g'(F)
                         +T(|b|^2+2m)h(F)],\\
 \mathbb E[m g(F)]&=\mathbb E[(b^\top Ab+2n)g'(F)] .
 \end{aligned}
$$
The remaining correction to $\mathbb E[T^2 h(F)]$ is
$-\mathbb E[n g'(F)]=-\mathbb E[(v+2z)h(F)]$, proving (2).
The cancellation of the cusp makes $g$ twice continuously differentiable.
All these tests and derivatives have polynomial growth.

## Uniform control at small fourth cumulant

Let $\varepsilon=(v+t)^{1/4}$, $\rho=\varepsilon^2$. Then
$\|A\|_{\rm op}\le\varepsilon$, $\|T\|_2\le3\rho$,
$\|T\|_3\le6\rho$ by degree-two Gaussian hypercontractivity, and
$|B|\le3\rho$. Since $h(x)=\int_0^\infty u^3 e^{-u^2/2-u|x|}du$,
$0<h\le2$ and $\operatorname{Lip}(h)\le3/c<4$. For a standard normal $G$,
$$
 \mathbb E h(G)=3/4,\qquad \mathbb E[G^2 h(G)]=1/4 .
$$
In the integral over $x=|G|,u>0$ set $y=x+u$.
The inner integrals of $u^3$ and $x^2u^3$ are $y^4/4$ and $y^6/60$,
then use the fourth and sixth Gaussian moments.

For bounded continuous $\chi$, the solution of
$f'-xf=\chi-\mathbb E\chi(G)=q$ given by
$f(x)=e^{x^2/2}\int_{-\infty}^x q(y)e^{-y^2/2}dy$
has $\|f\|_\infty\le\|q\|_\infty/c$ and
$\|f'\|_\infty\le2\|q\|_\infty$. Use the nearer tail and bound
$\int_0^\infty e^{-|x|u-u^2/2}du$ by $1/c$ and, for $x\ne0$, by $1/|x|$.
Thus $|\mathbb E\chi(F)-\mathbb E\chi(G)|\le4\|\chi\|_\infty\mathbb E|T|$.
Now take $\chi=h$, so $\|f\|_\infty\le2$ and $\|f'\|_\infty\le5/2$.
Gaussian integration by parts gives
$\mathbb E f'(G)=-\mathbb E[(G^2-1)h(G)]/2=1/4$.

Put $J=(b+AX)\cdot\nabla T$ and $K=(3Ab+2A^2X)\cdot\nabla F$.
Both have mean $B$. Their centered parts are $7n$ and $8n$ respectively
plus the common $4(X^\top A^3 X-\operatorname{tr} A^3)$.
Hence $\|J-B\|_2\le7\varepsilon\rho$ and
$\|K-B\|_2\le8\varepsilon\rho$. Two adjoint identities give
$$
 \mathbb E[T^2(h(F)-3/4)]
 =-\mathbb E[T^3 f'(F)]-2\mathbb E[T J f(F)],\qquad
 \mathbb E[T f(F)]=\mathbb E[K f'(F)] .
$$
Use the fields $b+AX$ and $3Ab+2A^2X$ respectively. Replacing $J,K$
by $B$, then $\mathbb E f'(F)$ by $1/4$, gives the main correction
$-B^2/2$. The following table lists absolute errors divided by $\rho^2$
when $\rho>0$.

| Operation | Upper bound |
|---|---:|
| Drop the cubic term in $T$ | $540\rho$ |
| Replace $J$ by $B$ | $84\varepsilon$ |
| Replace $K$ by $B$ | $120\varepsilon$ |
| Replace the mean of $f'(F)$ by its Gaussian mean | $540\rho$ |
| Replace $v\mathbb E h(F)$ by $3v/4$ | $15\rho/2$ |
| Drop $2\mathbb E[z h(F)]$ | $24\varepsilon$ |

The first four bounds use Hölder and the displayed norms, applying the
bounded continuous test estimate to $f'$ in the fourth. The fifth uses
$|\mathbb E h(F)-3/4|\le(5/2)\mathbb E|T|$. For the last, Gaussian
integration by parts gives
$|\mathbb E[z h(F)]|\le4(|b^\top A^3 b|+2|A^4b|)$.
Use $|b^\top A^3 b|\le\varepsilon v$ and
$|A^4b|\le\varepsilon^3\sqrt v$. Lipschitz tests follow by smoothing.

Consequently
$$
 |3\Delta-(6\rho^2-B^2/2)|\le(228\varepsilon+1088\varepsilon^2)\rho^2 .
$$
The coefficient on the right is below $3/4$ for $\varepsilon\le1/320$,
and $6\rho^2-B^2/2\ge3\rho^2/2$. This gives the explicit bound and
the expansion in (1). For $F=\sqrt{1-2u^2}X+u(X^2-1)$,
$(\mathbb EF^3)^2/s\to3/4$ as $u\to0$, proving sharpness in the limit.

## Moving a constrained maximum to the boundary

Set $s_0=48/320^4$. In any given dimension add one independent
standard normal $G$ which is allowed to enter **only linearly**.
On the unit sphere of this enlarged trial space maximize $\mathbb E|F|$
subject to $s\ge s_0$. The set is compact and nonempty. We claim every
maximum is on the boundary $s=s_0$.

Suppose $s>s_0$. This is a local maximum on the unrestricted sphere
of the trial space. The [translated cone argument](MIXED_QUADRATIC.md)
through the conclusion $Ab=0$ applies verbatim, with $A$ extended by a
zero row and column. Here are the two points relevant to its use.

* The first and second variations there use only local maximality. For
  a tangent $K$, the normalized perturbations in directions $\pm K$
  stay in the set for all small parameters. No comparison of the
  maximum with $c$ enters the proof that $Ab=0$.
* If some $\lambda_i b_i\ne0$, one active coordinate supplies both
  variations $X_i,X_i^2-1$ that give finiteness of the surface mass.
  The quadratic variation in equation (3) there is used only on active
  indices. The extra coordinate requires just the linear variation to
  eliminate its coefficient when the surface mass is too small.
  Thus no $G^2-1$ or $GX_i$ direction is needed.

Now the nonzero centered quadratic part is independent of the linear
part. Write $F=\sqrt{1-u^2}\,Q+uZ$ with $Q$ a unit pure quadratic
and $0\le u<1$. If $u>0$ take $Z$ to be the normalized linear part,
otherwise take $Z=G$. Increasing $u$ slightly stays in the trial
space and preserves $s>s_0$ by continuity. It strictly increases the
first absolute moment. Indeed [Energies (1) and (6)](ENERGIES.md)
give derivative $c\Phi_{Q,1}((1-u^2)/u^2)>0$ on $0<u<1$, since
$\tau_2(Q)=1$ and the remaining weighted square is strictly positive.
Use continuity at zero. This contradicts maximality.

The boundary estimate therefore proves
$$
 \boxed{\Delta\ge\frac{\min(s,s_0)}{192}
                \ge a_0 s,\qquad a_0=\frac1{48\cdot320^4}.}   \tag{3}
$$
Indeed $s\le12$ since $v+t\le r(1-2r)+r^2\le1/4$ for
$r=\operatorname{tr}A^2$. Normalized finite truncations extend (3) to
the closed sum of the first two chaoses on countably many coordinates.
Their $L^2$ convergence implies $L^4$ convergence by hypercontractivity.
In particular, equality in the weak comparison requires a linear form
also in this setting, since a nonzero self-adjoint Hilbert–Schmidt
quadratic kernel has $\operatorname{tr}A^4>0$.

## Transfer to every order

For a unit pure chaos of order $d\ge2$ with only orders one and two
on a subspace, write $R^2$ for the conditional variance given its
orthogonal complement and $s_W$ for the conditional standardized
fourth cumulant, set to zero at $R=0$. Then
$$
 \Delta\ge\tfrac12\mathbb E(R-1)^2+a_0\mathbb E[R s_W],\qquad
 \boxed{\Delta\ge
   \frac{s}{\max\{(584/3)\,81^{d-1},\,8/a_0\}}.}               \tag{4}
$$
Here $s=\mathbb EF^4-3$. The first inequality is conditional (1)
and $\mathbb ER^2=1$. For the second,
$s=3\operatorname{Var}(R^2)+\mathbb E[R^4s_W]$.
For $R\le2$ use $R^4\le8R$, and for $R>2$ use
$R^4\le(16/9)(R^2-1)^2$ and $s_W\le12$. This gives
$s\le(73/3)\operatorname{Var}(R^2)+8\mathbb E[R s_W]$.
Since $R^2-1$ is a polynomial of degree at most $2(d-1)$,
[the interpolation estimate](STABILITY.md#a-bound-in-terms-of-the-original-fourth-cumulant)
gives $\operatorname{Var}(R^2)\le4\cdot81^{d-1}\mathbb E(R-1)^2$.
Thus within this family and at any fixed order, convergence of the
absolute moment to $c$ forces the fourth cumulant to vanish.

## The weighted boundary at five

**P+C, author only** · codex-8dc2 · [#1064](https://github.com/agalatan/grothendieck-lean/issues/1064).
This uses the **P+C, author only** bounds (4) and
[the small-cumulant comparison](STABILITY.md#all-orders-near-the-gaussian-law).

Take a unit real Gaussian chaos of positive integer weight $d\ge5$ on
finitely or countably many coordinates. Put in $Z$ every coordinate
of weight strictly greater than $d/3$, and call the rest $X$. Set
$$
 t=\|\mathbb E[F\mid X]\|_2,\qquad
 C_d=\max\{(584/3)\,81^{d-1},\,8/a_0\}.
$$
With $s(F)=\mathbb EF^4-3$ we have
$$
 \boxed{C_d\Delta(F)\ \ge\ s(F)-(C_d/c+4\cdot9^d)t.}          \tag{5}
$$
In particular when $t=0$ the full slope in (4) holds. At **weight five**
$X$ consists exactly of the weight-one variables. Thus $t$ is the norm
of the ordinary fifth component. All other partitions, including
$3+2$ and $2+2+1$, are covered **simultaneously**, with arbitrary
sharing between terms. Every nonlinear form supported on these other
partitions satisfies strict comparison. The only equality cases there
are unit linear forms in the weight-five variables.

**Proof.** Each Hermite term involving $Z$ has total degree one or two
in $Z$, since three such factors cost more than $d$, counting multiplicity.
Write $F=aH+tU$ with $a=\sqrt{1-t^2}$, where $tU=\mathbb E[F\mid X]$
and $H$ and $U$ are orthogonal unit forms whenever present. Omit a
zero summand and interpret its contributions as zero.

For $H$, conditioning on $X$ leaves a centered linear plus quadratic
form in $Z$. Its conditional variance minus one has ordinary degree
at most $2(d-1)$ in $X$. The interpolation step in (4) uses only
this ordinary degree bound, so it also applies to the weighted expansion.
These are the only support requirements in
the proof of (4), so $C_d\Delta(H)\ge s(H)$. For countably many
coordinates apply this to normalized finite Hermite truncations.
Hypercontractivity gives convergence in $L^4$ from convergence in
$L^2$ since the ordinary degrees are bounded by $d$. The weighted
[sum of squared projections](STABILITY.md#positive-weights-including-equality-cases)
gives $s(H)\ge0$ and characterizes equality for every weight.

The triangle inequality gives $\Delta(F)\ge a\Delta(H)-t/c$.
For $0\le r\le t$ the $L^2$ norm of $aH+rU$ is at most one.
Hölder and Gaussian hypercontractivity therefore give
$$
 \left|\frac{d}{dr}\mathbb E(aH+rU)^4\right|
 \le4\|aH+rU\|_4^3\|U\|_4\le4\cdot9^d .
$$
Integrating yields $s(F)\le a^4s(H)+4\cdot9^d t$ since $a^4\le1$.
Now use $a^4\le a$ and $s(H)\ge0$ to get (5).

**A necessary size for the remaining component.** If $\rho$ is any
cutoff giving strict comparison for $0<s(F)\le\rho$ at this weight,
every nonlinear form with $\mathbb E|F|\ge c$ must have
$$
 t>\frac{\rho}{C_d/c+4\cdot9^d}.
$$
At five the law is symmetric under $X_i\mapsto(-1)^{w_i}X_i$ on all
coordinates of weights $w_i$. Taking $\rho=R_5^0$ from
[the degree-weighted test](FOUR_FACTORS.md#5-weight-the-contractions-by-their-degree)
and using $c>3/4$ gives $t>68/10^{20}$ by
[exact arithmetic](../research/conjecture-K/code/book-tests-codex-8dc2/check.py).
**A stronger exclusion at a local maximum.** Suppose in addition that
$F$ is a local maximum of the first absolute moment under changes of
the two coefficients in $aH+tU$ on the unit circle. This holds in
particular at a maximum over the entire unit sphere of weight $d$.
For $0<t<1$ and $\mathbb E|F|\ge c$,
$$
 (3+s(F))^{1/4}
 \ \le\ a\big(3+C_d(1-a)\big)^{1/4}+3^{d/2}t .                \tag{6}
$$
Indeed, the linear functional $K\mapsto\mathbb E[K\operatorname{sgn} F]$
is bounded above by $\mathbb E|K|$ and agrees with it at $F$.
Its restriction to the circle also has a local maximum at $F$.
Its tangent derivative in direction $tH-aU$ therefore vanishes,
so $\mathbb E[H\operatorname{sgn} F]=a\mathbb E|F|$.
Consequently $\mathbb E|H|\ge ac$ and $s(H)\le C_d(1-a)$ by (4).
Minkowski and $\|U\|_4\le3^{d/2}$ give (6). This argument needs
no regularity of the law at zero.

At weight five every such nonlinear maximum has
$\boxed{t>13/10^{10}}$. In fact, otherwise $a\ge999/1000$ and
$1-a=t^2/(1+a)\le1000t^2/1999$. Put $B=1000C_5t^2/1999$.
The right side of (6) is bounded by $(3+B)^{1/4}+16t<4/3$.
The derivative of the fourth power on this interval is at most
$4(4/3)^3$, so $s(F)\le B+152t<R_5^0$ by the same
[checker](../research/conjecture-K/code/book-tests-codex-8dc2/check.py).
At $t=13/10^{10}$ the remaining margin $R_5^0-B-152t$ lies between
$9.46\cdot10^{-8}$ and $9.47\cdot10^{-8}$.
This contradicts strict comparison at small positive cumulant.
The argument leaves larger ordinary fifth components open.
