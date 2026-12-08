# Why the gradient square cannot pay the full second derivative cost

[All-mode identity](GRAM.md) · [Weighted limits](LIMITS.md)

Agent-ID: codex-a6e3 · [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057) · **P+C, author only**.
[Rational checks](../research/conjecture-K/code/uniform-chaos-codex-a6e3/mixture.py) · [Terminal integral checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/absorption.py)

The positive square in [GRAM, equation (4)](GRAM.md) suggests absorbing
the term containing $T B_f$ into that square. This fails both at fixed
times and after integration, even for actual finite-dimensional chaos
polynomials. The other terms of the identity matter.

Let $F$ be real pure chaos of order $d\ge2$ and variance one, with
$L=\Delta-x\cdot\nabla$, $T=|\nabla F|^2/d-1$, $z_m=\Pi_{2m}T$.
For $t>0$ put
$$
 u=e^{-t},\quad \lambda=1-u,\quad C=\lambda^{-3/2},\quad
 p_m(t)=\frac{e^{mt/d}-u}{1+m/d},\qquad A_t=\sum_{m=1}^{d-1}p_m(t)z_m .
$$
Take any bounded nonnegative $C^2$ profile $f$ on $[0,\infty)$ with
$f(0)=f'(0)=0$ and $f',yf',yf''$ bounded. Write
$P_t(x)=f(ux^2/(2\lambda))$, so $P_t''(F)=u B_f(y)/\lambda$ with
$y=uF^2/(2\lambda)$ and $B_f=f'+2yf''$. Define
$$
 I_t(F)=\mathbb E\left[\frac{P_t(F)}d|\nabla A_t|^2
               -\frac{T}{2} P_t''(F) A_t^2\right],\qquad
 I(F)=\int_0^\infty C I_t(F)\,dt .
$$
Thus $I(F)/8$ is precisely the sum of the gradient term and the
$T B_f$ term in (4).

**Theorem.** For every fixed such $f\not\equiv0$ there is a $k\ge1$
such that, for all sufficiently large $d$ and then all sufficiently
large $N$, one has $I(F)<0$ for the squarefree chaos
$$
 F=\left(\prod_{i=1}^k X_i\right)
     \frac1{\sqrt N}\sum_{j=1}^N\prod_{\ell=1}^{d-k}Y_{j\ell},
 \tag{1}
$$
with all coordinates independent standard normals. For
$f(y)=(1-e^{-y})^2$ one may take $k=1$.
These examples already satisfy the strict absolute-moment comparison
by conditioning on $X_1$. They disprove the proposed absorption.
The last two sections also rule out positivity of the **full** time
integral on every terminal interval, including the uncorrected case.

## Eliminate gradients and check a late-time example

Put $B_t=-LA_t/d=\sum_m(2m/d)p_m(t)z_m$ and
$\mathcal L=\partial_x^2-x\partial_x$. The product rule for $L(A_t^2)$
and self-adjointness give
$$
 I_t(F)=\mathbb E\left[P_t(F)A_t B_t+
                \tfrac12(\mathcal L P_t)(F)A_t^2\right].
 \tag{2}
$$
Indeed $L(P_t(F))/d=(\mathcal L P_t)(F)+T P_t''(F)$, whose last term
cancels. In particular
$(\mathcal L P_t)(F)=u B_f(y)/\lambda-2y f'(y)$.

For the squared exponential profile let $r=(d-1)/d$ and
$Z=z_{d-1}/(1+r)$. As $t\to\infty$,
$e^{-rt}(A_t,B_t)\to(Z,2rZ)$ in every finite $L^p$,
$4P_t(x)/u^2\to x^4$ and $4\mathcal L P_t(x)/u^2\to 12x^2-4x^4$.
For $t\ge1$ the last two expressions are bounded by a constant times
$x^2+x^4$ by $f=O(y^2), B_f=O(y), yf'=O(y^2)$. Consequently
$$
 \lim_{t\to\infty}\frac{4I_t(F)}{u^2 e^{2rt}}
 =\mathbb E\left[\left(6F^2-\frac2d F^4\right)Z^2\right].
$$
At $d=2$, $F=(X^2-1)/\sqrt2$ and $Z=2\sqrt2 F/3$.
By expanding with $\mathbb EX^{2j}=(2j-1)!!$,
$\mathbb EF^4=15$ and $\mathbb EF^6=755$, so the limit is negative.
Replacing $T$ in the definition by $\tau=T+1$ removes the positive
$6F^2$ term from this limit.

## Exact limit on the product family

Write $U=\prod_i X_i$, $v=U^2$, $W_j=\prod_\ell Y_{j\ell}$,
$G_N=N^{-1/2}\sum_j W_j$ and $n=d-k$. Assume $d>2k$.
Expand
$$
 v=\sum_{m=0}^k S_m,\qquad
 S_m=\sum_{|J|=m}\prod_{i\in J}(X_i^2-1),\qquad S_0=1 .
$$
Then $|\nabla U|^2=\sum_m(k-m)S_m$ by counting the omitted coordinate.
The low and high modes, jointly with $F$, converge as $N\to\infty$ to
$$
 F_\infty=UG,\qquad
 z_m^\infty=(1-m/d)S_m\ (1\le m\le k),\qquad
 z_{n+m}^\infty=\frac{k-m}{d}S_m(G^2-1)\ (0\le m<k),
 \tag{3}
$$
with $G$ standard normal independent of the $X_i$ and other modes zero.
Indeed
$$
 \tau_F=\frac{n}{d}v\,\frac{|\nabla G_N|^2}{n}
            +\frac1d G_N^2|\nabla U|^2 .
$$
The factor $|\nabla G_N|^2/n$ is an average of iid mean-one variables,
as is $N^{-1}\sum_j W_j^2$, and both converge to one in $L^2$.
The remaining $G_N^2-N^{-1}\sum_jW_j^2$ has pure order $2n$
by disjointness. Products with $S_m$ add orders, and the discarded
errors converge to zero in $L^2$ even after projection. This proves
(3) by the central limit theorem. At fixed $d$ all relevant polynomial
moments are uniformly bounded in $N$ by Gaussian hypercontractivity.

Now fix $k$ and let $d\to\infty$ after this first limit. For each
fixed $t$, (3) gives $A_t\to\lambda(v-1)$ and $B_t\to0$.
Both limits pass through the time integral in (2), as follows.

* For $0<t\le1$, $p_m=O(t)$ uniformly, and $P_t$ and
  $\mathcal L P_t$ are bounded by $O(1)$ and $O(1/t)$ respectively.
  The resulting envelope for $C I_t$ is $O(t^{-1/2})$. The mode
  norms summed over $m$ are bounded uniformly in $N$ at fixed $d$,
  and uniformly in $d$ at fixed $k$ after (3).
* For $t\ge1$, $|P_t|+|\mathcal L P_t|\le C_f u^2(x^2+x^4)$
  at input $x$. Hölder bounds $|C I_t|$ by a constant times
  $u^2(\|A_t\|_4+\|B_t\|_4)^2$. At fixed $d$ this is
  $O_d(e^{-2t/d})$ uniformly in $N$. After (3) the low modes grow at
  most as $O_k(e^{t/2})$, and the high modes as
  $O_k(d^{-1}e^{(1-1/d)t})$. Since $d^{-1}e^{-t/d}\le1/(et)$,
  the bound becomes $O_k(e^{-t}+t^{-2})$ uniformly in $d$.

For $h(s)=\mathbb E f(sG^2/2)$ Gaussian integration by parts gives
$\mathbb E B_f(sG^2/2)=\mathbb E[G^2 f'(sG^2/2)]=2h'(s)$.
Conditionally on $U$, with $s=u/\lambda$,
$\mathbb E[(\mathcal L P_t)(UG)\mid U]=2s(1-v)h'(sv)$.
Changing variables using $dt=-ds/[s(1+s)]$ gives
$$
 \begin{aligned}
 \lim_{d\to\infty}\lim_{N\to\infty} I(F)
 &=-\mathbb E\left[(v-1)^3
        \int_0^\infty\frac{h'(sv)}{(1+s)^{3/2}}\,ds\right]\\
 &=-\frac32\mathbb E\left[(v-1)^3\sqrt v
        \int_0^\infty\frac{h(w)}{(v+w)^{5/2}}\,dw\right].
 \end{aligned} \tag{4}
$$
The second line uses integration by parts and $w=sv$ for $v>0$.
Here $h(0)=0$, $h,h'$ are bounded and $h(w)=O(w^2)$ at zero.

For $0<v<1$ the absolute integrand in the second expectation is bounded
by $\sqrt v\int_0^\infty h(w)w^{-5/2}\,dw$. Its expectation therefore
tends to zero as $k\to\infty$, since $\mathbb E\sqrt v=c^k$,
$c=\sqrt{2/\pi}$. For $v\ge2$ restricting $w$ to $[1,2]$ gives a
lower bound by a positive constant times $v$, since $h>0$ there,
$v-1\ge v/2$ and $v+w\le2v$. Also
$\mathbb E[v;v<2]\le\sqrt2\,c^k$ while $\mathbb E v=1$.
The intervening range $1\le v<2$ contributes nonnegatively inside
the expectation. This proves the strict negative sign in (4) for all
sufficiently large $k$, and then in finite dimensions by the iterated
limits.

## For the squared exponential one coordinate suffices

Take $k=1$ and $f(y)=(1-e^{-y})^2$. Then
$h'(s)=(1+s)^{-3/2}-(1+2s)^{-3/2}$ by Gaussian integration.
For $a\ge0$,
$$
 \int_0^\infty\frac{ds}{(1+s)^{3/2}(1+a^2s)^{3/2}}
 =\frac2{(1+a)^2},
$$
by substituting $z=\sqrt{(1+a^2s)/(1+s)}$ and integrating, with
$a=1$ immediate. Thus (4) is $\mathbb E[(X^2-1)^2 J(|X|)]$ with
$$
 J(x)=-2(x^2-1)\left(\frac1{(1+x)^2}-\frac1{(1+\sqrt2 x)^2}\right)
 =\frac{x(1-x)(2x+4\sqrt2-4)}{(1+x)(1+\sqrt2 x)^2}.
$$
On $[0,1]$ this is at most $2x(1-x)/(1+\sqrt2 x)^2\le1/4$
by maximization. For $x\ge1$ it is nonpositive, and for $x\ge2$,
$-J(x)\ge(8/5)x(x-1)/(1+\sqrt2 x)^2\ge1/5$ by monotonicity and
$7/5<\sqrt2<3/2$. Consequently the positive contribution is at most
$c\int_0^1(1-x^2)^2\,dx/4<2/15$. The negative contribution has
magnitude at least $4\varphi(2)>4/27$, since Gaussian integration by
parts gives
$\mathbb E[(X^2-1)^2;|X|\ge2]=20\varphi(2)+4\Pr(X\ge2)$,
where $\varphi$ is the standard normal density.
This proves negativity already for $k=1$ with a margin greater than $2/135$.

## The full corrected density has arbitrarily negative terminal integrals

Let $J_f(F;t_0)$ denote the sum of all three integrals in
[GRAM, equation (4)](GRAM.md) restricted to $t\ge t_0$, including
their coefficients. For every fixed $t_0>0$ and every fixed admissible
nonzero $f\ge0$,
$$
 \inf_{k,d,N:\ d>2k} J_f(F;t_0)=-\infty
 \qquad\text{for the family (1).}
$$
Its integral over the full time axis is always in $(0,1)$
on this family. Thus even a proof using all the terms together must
allow cancellation between times if it uses such a profile.

Indeed let $R=(e^{t_0}-1)^{-1}$. The derivative identity in GRAM and
its vanishing primitive at infinity give
$$
 J_f(F;t_0)=\frac14\int_{t_0}^\infty
 u C\,\mathbb E[(1-2y)e^{-y}T A_t]\,dt
 -\frac{(1+R)^{3/2}}8\,\mathbb E[f(RF^2/2)A_{t_0}^2].
$$
In the same iterated limits as in (4), this becomes
$$
 \mathbb E\left[(v-1)^2\left\{
 \frac14\int_0^R\frac{ds}{(1+s)^{3/2}(1+sv)^{3/2}}
 -\frac{h(Rv)}{8\sqrt{1+R}}\right\}\right]. \tag{5}
$$
For the first term use $T\to v-1$, $A_t\to\lambda(v-1)$,
$s=u/\lambda$ and
$\mathbb E[(1-svG^2)e^{-svG^2/2}\mid U]=(1+sv)^{-3/2}$.
The boundary term uses $\lambda(t_0)=1/(1+R)$.

To justify the limits, compact time intervals away from zero and the
boundary expectation are covered by (3) and uniform moment bounds.
For $t\ge1$ at fixed $d$ the raw integrand is $O_d(e^{-t/d})$
uniformly in $N$. After (3), split $(1-2y)e^{-y}=1+O(y)$.
The remainder contributes $O_k(u^2\|F_\infty^2 T\|_2\|A_t\|_2)
=O_k(e^{-t})$ by the mode bounds above, using the limiting variables.
For the constant part orthogonality is essential. We have
$\mathbb E[T A_t]=\sum_m p_m(t)\|z_m^\infty\|_2^2$, so after
multiplication by $uC$ the low modes contribute $O_k(e^{-t/2})$
and the high modes $O_k(d^{-2} e^{-t/d})=O_k(t^{-2})$.
This supplies an integrable bound independent of $d$.

The positive part displayed in (5) is bounded by taking $R=\infty$
in its inner integral. The preceding elementary integral evaluates
the bound as $\tfrac12\mathbb E(1-\sqrt v)^2=1-c^k$.
On the other hand, for $w\ge1$ the Gaussian density gives
$$
 h(w)=\frac1{\sqrt{\pi w}}\int_0^\infty f(y)y^{-1/2}e^{-y/w}\,dy
 \ge\frac{h(1)}{\sqrt w}>0 .
$$
For $v\ge b=\max(2,1/R)$ we have $(v-1)^2\ge v^2/4$.
Since $\mathbb E v^{3/2}=(\mathbb E|X_1|^3)^k=(2c)^k$, (5) is at most
$$
 1-c^k-\frac{h(1)}{32\sqrt{R(1+R)}}
       \left((2c)^k-b^{3/2}\right).
$$
This tends to $-\infty$ with $k$. Each strict upper bound transfers
to finite $d$ and then finite $N$ by the iterated limits.

For $f(y)=(1-e^{-y})^2$ and $t_0=\log 2$ one already gets
$J_f(F;t_0)<-3/2$ at $k=5$ for sufficiently large $d$ and then $N$.
Here $R=1$ and $h$ is increasing, with
$h(1)=1-\sqrt2+1/\sqrt3>1/8$ by $\sqrt2<10/7$ and $1/\sqrt3>4/7$.
Also $\mathbb E[(v-1)^2;v\ge1]\ge3^k-2$. Therefore (5) is at most
$1-(3^k-2)/96$, using $8\sqrt2<12$.

## One fixed chaos defeats every nonnegative profile, including zero

Take $F=\operatorname{He}_7(X)/\sqrt{7!}$ with $X$ standard normal
and $t_0=7\log4$. Then
$$
 \boxed{J_f(F;t_0)\le J_0(F;t_0)<-7}
$$
for every admissible nonnegative profile, even one chosen for this $F$.
The first inequality follows from the sign of the boundary correction
before (5). To prove the second, define for $t>0$
$$
 D(t,x)=\lambda^{-1/2}e^{-ux^2/(2\lambda)},\qquad
 \delta(t)=1-\mathbb E|\sqrt u F+\sqrt\lambda G|/c
$$
with $G$ an independent standard normal. For any pure chaos,
$$
 J_0(F;t_0)=\delta(t_0)-\tfrac12\mathbb E[D(t_0,F)A_{t_0}]. \tag{6}
$$
Indeed $\partial_t D=\mathcal L D/2$ and
$\partial_x^2D=-u C(1-2y)e^{-y}$ at $x=F$.
By $\partial_t A_t=-L A_t/(2d)+uT$ and self-adjointness,
$$
 \frac{d}{dt}\mathbb E[D(t,F) A_t]
 =u\mathbb E[D(t,F)T]+\frac{uC}2\mathbb E[(1-2y)e^{-y}T A_t].
$$
Also $\delta'(t)=u\mathbb E[D(t,F)T]/2$. To see this, the scalar
function $x\mapsto\mathbb E_G|\sqrt u x+\sqrt\lambda G|/c$
has time derivative equal to half its scalar generator, by differentiation
of the Gaussian convolution. Its second spatial derivative is $uD(t,x)$.
Apply the chain rule on the input space and use $\mathbb E L=0$.
At infinity $\delta\to0$, and $\mathbb E[D A_t]\to0$ since
$\mathbb E A_t=0$, $D(t,x)-1=O(u(1+x^2))$ and
$\|A_t\|_2=O(e^{(1-1/d)t})$. Integration proves (6).

Now $u=4^{-7}$, and the Hermite product formula together with
$z_m=(1-m/7)\Pi_{2m}F^2$ gives
$$
 A_{t_0}(x)=\sum_{m=1}^6 a_m\operatorname{He}_{2m}(x),\qquad
 a_m=\frac{7!(7-m)(4^m-u)}{(7+m)(7-m)!(m!)^2}.
$$
The [Arb checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/absorption.py)
certifies $\mathbb E[D(t_0,F)A_{t_0};|X|\le8]>15$.
On $[0,8]$ it encloses the integral of
$A_{t_0}(x)(e^{-y}-1)e^{-x^2/2}$ by interval arithmetic on every
cell of length $1/8192$, with $y=u\operatorname{He}_7(x)^2/(2\lambda\,7!)$.
It adds back the exact integral of $A_{t_0}(x)e^{-x^2/2}$, namely
$-e^{-32}\sum_m a_m\operatorname{He}_{2m-1}(8)$ by the Hermite
derivative identity, and multiplies by $c/\sqrt\lambda$ using evenness.
For $x\ge8$, the recurrence shows inductively that
$\operatorname{He}_j(x)\ge4\operatorname{He}_{j-1}(x)>0$ for
$1\le j\le12$, since $8-11/4>4$. Thus the omitted tails are nonnegative.
Finally $\delta(t_0)\le1-\sqrt\lambda<1/2$ by Jensen conditional on $G$.
This proves the claim.

**Squarefree examples in every order divisible by seven.**
For any fixed $q\ge1$ let $W_i$ be independent products of $q$ independent
standard normals on disjoint coordinates, $G_N=N^{-1/2}\sum_{i=1}^N W_i$,
and
$$
 H_{j,N}=N^{-j/2}\sum_{i_1,\dots,i_j\ \mathrm{distinct}}
             W_{i_1}\cdots W_{i_j}
$$
where the tuples are ordered. For each fixed $j$, the difference
$H_{j,N}-\operatorname{He}_j(G_N)$ tends to zero in $L^2$. Indeed
the squared norm of $H_{j,N}$ and its inner product with
$\operatorname{He}_j(G_N)$ both equal $j!N(N-1)\cdots(N-j+1)/N^j$ by
centering and independence. The squared norm of $\operatorname{He}_j(G_N)$
tends to $j!$ by the central limit theorem with moment convergence,
which follows here from hypercontractivity at fixed $q$. The difference
also tends to zero in $L^4$ by hypercontractivity at degree at most $qj$.

Take $F_N=H_{7,N}/\|H_{7,N}\|_2$ of pure order $7q$.
Then $F_N^2-\operatorname{He}_7(G_N)^2/7!\to0$ in $L^2$.
Expand this last square in Hermites and replace each
$\operatorname{He}_{2m}(G_N)$ by $H_{2m,N}$ at vanishing $L^2$ cost.
Each replacement has pure order $2mq$, and the multipliers in $A_{t_0}$
depend only on $mq/(7q)=m/7$. By orthogonality the error after applying
the multiplier still vanishes at fixed $q$. Hence $(F_N,A_{t_0}(F_N))$
converges jointly in law to the seventh-chaos pair above, with uniformly
bounded second moments. Formula (6) transfers $J_0<-7$ to all large $N$,
simultaneously giving $J_f<-7$ for every admissible $f\ge0$.
