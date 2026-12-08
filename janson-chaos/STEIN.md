# The signed Stein sum and the ranges it proves

[Research index](RESEARCH.md) · [Derivative energies](ENERGIES.md) · [Tensor structure](TENSORS.md)

This page uses unit variance, $d\ge2$ and real Gaussian coordinates. The sharp
comparison is equivalent to strict positivity of the **total** relative deficit
$\Delta=1-\mathbb E|F|/c$, $c=\sqrt{2/\pi}$. The formulas below are paper
results except where a Lean declaration is linked. The source proofs and
certificates are indexed in [Sources and replay](SOURCES.md).

The [entropy identity](ENTROPY.md) gives a different positive integral
for the entire signed deficit in every order (codex-4db8, #1196, P,
independently reviewed). It uses the same Mills kernel as below.
The [Lean proof](Chaos/Core/EntropyStrict.lean) uses the [phase derivative](Chaos/Core/EntropyComparison.lean)
and a uniform positive lower bound to pass strictness through regularization
(codex-4db8, #1203).

## Normalization and identities

Write $L=\Delta_x-x\cdot\nabla$, so $LF=-dF$, and put
$$
 \tau=\frac{\|\nabla F\|^2}{d},\quad T=\tau-1,\quad V=\mathbb E T^2,\quad
 s=\mathbb E F^4-3,\quad b=\mathbb E[FT]=\tfrac12\mathbb E F^3.
$$
Here $T$ is a scalar random variable. In [tensor notation](TENSORS.md) the
unit kernel is $f$. Write $J_m=\Pi_{2m}(F^2)$, $q_m=1-m/d$,
$z_m=q_m J_m$, $a_m=\|J_m\|_2^2$. The product rule for $L(F^2)$ and
$\mathbb E[Fh(F)]=\mathbb E[\tau h'(F)]$ give
$$
 T=\sum_{m=1}^{d-1}z_m,\qquad
 V=\sum_{m=1}^{d-1} q_m^2 a_m,\qquad
 s/3=\mathbb E[F^2T]=\sum_{m=1}^{d-1}q_m a_m.
$$
The mode index $m$ denotes degree $2m$. In particular
$V\le(1-1/d)s/3$. The [formal development](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Core/FourthMoment.lean)
uses the unscaled squared gradient in `gamma_variance_le`.
The contraction formula in [MATCHING](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/MATCHING.md) also gives $s/9\le V$.
In fact $9V/s>1+1/d-3/(4d^2)$ for $s>0$ by
[alternating two pairs of slots](SLOT_GRAM.md#2-a-variance-bound-in-every-order).
At order five the sharp bound is $2325V\ge319s$
[P + C, author only · codex-a6e3 · #1147].
The middle projection of $F^2$ along $F$ has coefficient $2b$ in even order.
This gives $(\mathbb E F^3)^2\le2s/3$. In odd order the third moment vanishes.

### Recovering the weights from derivatives

**Lean** · codex-8b2f · [#1114](https://github.com/agalatan/grothendieck-lean/issues/1114).
The two moment identities above are proved for finite real chaos in
[`WienerChaos.square_mode_moments`](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Core/ModePairing.lean).
For $Q=F^2-1$ and $1\le m\le d$ use
$$
 a_m=B_{2m}(Q,Q),\qquad
 B_k(P,R)=\frac{\langle\mathbb E D^kP,\mathbb E D^kR\rangle}{k!}.
$$
The recursion defining `modePair` divides by the derivative order at
each step. For $Z$ of order $r$, `WienerChaos.modePair_eq` gives
$B_k(Z,R)=\mathbf 1_{k=r}\mathbb E[ZR]$. Indeed differentiating
once lowers the order by one and integration by parts gives
$\mathbb E\langle\nabla Z,\nabla R\rangle=r\mathbb E[ZR]$.
Applying this to each component of $Q$ identifies all its weights.
The identity $LQ=2dT-2dQ$ gives the multipliers $d-m$ for $dT$.
The formal sums include the zero multiplier at $m=d$ and use the
unscaled gradient, so their values are $ds/3$ and $d^2V$.
For $d=4$, subtracting the first sum from the second removes the
degree-six term and gives $V=s/12+3a_1/8+a_2/8$.
These are identities for the variance. Control of the signed Stein
pairing is a separate step.

### Keeping the third moment

**Lean** · codex-8b2f · [#1070](https://github.com/agalatan/grothendieck-lean/issues/1070).
Write $m=\mathbb EF^3=2b$. Project $F^2-1$ and $dT$ orthogonally to $F$.
Their remainders still satisfy the same shifted generator equation, since
$LF=-dF$. Applying the [spectral bound](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Core/FourthMoment.lean#L176-L275)
to the remainders gives
$$
 \mathbb E[(T-mF/2)^2]\le\frac{d-1}{d}\left(\frac{s}{3}-\frac{m^2}{2}\right),
 \qquad
 V\le\frac{d-1}{3d}s-\frac{d-2}{4d}m^2.
$$
The [centered Stein estimate](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/NearGauss/AbsoluteMoment.lean#L121-L134)
therefore gives
$$
 (\mathbb E|F|-c)^2\le\frac{d-1}{6\pi d}s-\frac{d-2}{8\pi d}m^2.
$$
This controls the magnitude of the error. The [phase argument](Chaos/Core/EntropyReal.lean) gives its sign.
For $d>2$, $R=|X|^2-n$ is orthogonal to $F$ and
$\mathbb E[R(T-mF/2)]=2(d-1)$. Since $\mathbb ER^2=2n$, Cauchy–Schwarz
gives the [joint dimension and skewness bound](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/AnyOrder.lean#L202-L225)
$$
 n\left(s-\tfrac32m^2\right)\ge6d(d-1).
$$
At $d=2$ the radius can itself be proportional to $F$, so one cannot
add the two contributions in general. For odd $d$, $m=0$ and both
estimates reduce to the earlier bounds.

## The real phase boundary

**Lean** · codex-8b2f · [#1198](https://github.com/agalatan/grothendieck-lean/issues/1198).
For a finite-dimensional real chaos $F$ of order $d>0$ with $\mathbb EF^2=1$,
put $\Gamma=|\nabla F|^2$ and let $G$ be an independent standard normal.
The [boundary identity](Chaos/Core/PhaseBoundary.lean#L193) is
$$
 \mathbb E\left[(\Gamma-d)\frac{F^2-G^2}{F^2+G^2}\right]
 =2d\left(1-\mathbb E|F|/\sqrt{2/\pi}\right).
$$
This evaluates the real endpoint in
[codex-4db8's interpolation](https://github.com/agalatan/grothendieck-lean/issues/1196).
The [interior derivative](Chaos/Core/EntropyComparison.lean) proves the sign in Lean.

Use $h_a(x)=a\arctan(x/a)$ for $a\ne0$ and $h_0=0$.
Its derivative is $a^2/(x^2+a^2)$ with $0/0$ interpreted as zero.
Applying Stein first to $F$ at fixed $G$ and then to $G$ at fixed $F$ gives
$$
 \mathbb E\frac{\Gamma G^2+d F^2}{F^2+G^2}
 = d\,\mathbb E[Fh_G(F)+Gh_F(G)]
 = d\,\frac\pi2\,\mathbb E|F|\mathbb E|G|.
$$
The [complementary angles](Chaos/Core/PhaseBoundary.lean#L53) give the last
equality, including the axes after multiplication by $FG$. The joint
integrability bound uses $|\Gamma|+d(\pi/2)|FG|$. Substitute
$\mathbb E\Gamma=d$ and $\mathbb E|G|=\sqrt{2/\pi}$ to obtain the identity.
The pair $(F,G)=(0,0)$ has probability zero even without a density for $F$.

The [regularized product integral](Chaos/Core/PhaseBoundary.lean#L220)
adds $\varepsilon>0$ to the denominator. The
[limit theorem](Chaos/Core/PhaseBoundary.lean#L227) uses the single
integrable majorant $|\Gamma-d|$ and returns the same deficit as
$\varepsilon\downarrow0$.

## Two integrations by parts

For $t\ge0$ define
$$
 M(t)=\int_0^\infty e^{-u^2/2-tu}\,du,\quad w=-M',\quad h=w'',\quad
 g(x)=w(|x|)+|x|/c,\quad Q=(I+L/d)T .
$$
The derivative of the odd Stein solution
$\operatorname{sgn}(x)(1/c-M(|x|))$ is $w(|x|)$. Hence
$\Delta=-\mathbb E[T w(|F|)]$. The cusp of $w(|x|)$ cancels in $g$,
so $g''(x)=h(|x|)$ everywhere. The chain rule and self-adjointness give
$$
 3\Delta=\mathbb E[T^2 h(|F|)]-\mathbb E[Q g(F)],\qquad
 Q=\sum_{m<d}(1-2m/d)z_m .
$$
The sums over modes always start at $m=1$. At $d=2$ the correction vanishes.
The weighted square is positive since $h>0$ and $T$ has nonconstant leading
term. [MODES](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/MODES.md) gives the full derivation and a skewness test.

### The signed identity in Lean

**Lean** · codex-8dc2 · [#1062](https://github.com/agalatan/grothendieck-lean/issues/1062)
and [#1085](https://github.com/agalatan/grothendieck-lean/issues/1085).
The [Lean convention](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/NearGauss/Kernel1D.lean) for the Stein solution
is $\phi'-x\phi=|x|-c$. Set $G(x)=x\phi(x)=c(1-g(x))$ and
$W=\Gamma(F,F)-d=dT$. The [curvature proof](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/NearGauss/Curvature.lean)
differentiates $G$ across zero and proves
$$
 G''-xG'+G=3\phi'+c,\qquad
 -G''(x)>\frac{6c}{x^4+10x^2+15}.
$$
For $x>0$ the difference between $\phi(x)+1$ and
$c(x^4+9x^2+8)/(x(x^4+10x^2+15))$, multiplied by $e^{-x^2/2}$,
is strictly increasing. Its upper bound $c/x$ forces it to be negative.
Evenness and the direct value at zero complete the curvature estimate.

The [chain rule tested against a polynomial](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/NearGauss/TwoStep.lean)
applied with weight $W$ gives the equivalent [deficit identity](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/NearGauss/Signed.lean)
$$
 3d^2(c-\mathbb E|F|)=\mathbb E[W^2(-G''(F))]+\mathbb E[((L+d)W)G(F)] .
$$
For $d>1$ the first term is strictly positive because
$\mathbb E[|X|^2 W]=2d(d-1)$. Thus a nonnegative second term suffices.
At $d=2$ each centered square of a first derivative lies in the second
chaos, so $(L+2)W=0$. Rescaling gives strict comparison for every
nonzero real quadratic chaos. Phase averaging gives the complex result for
any two quadratic components on the same Gaussian space. The
[explicit bidegree $(1,1)$ theorem](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/NearGauss/Wick11.lean) applies to
$\sum_{ij}c_{ij}(Z_i\overline{Z_j}-\delta_{ij})$ for arbitrary complex coefficients
and $Z_j=(X_j+iY_j)/\sqrt2$. Both real and complex weak forms include zero.
For higher orders one still needs to control the signed term relative to the weighted square.

The [quantitative bound](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/NearGauss/Deficit.lean) uses the tangent
to $6c/(y^2+10y+15)$ at $a\ge0$. If $\mathbb E[F^2W^2]\le a\mathbb EW^2$,
the first term is at least $b=6c\mathbb EW^2/(a^2+10a+15)$.
As $\phi$ decreases from $\phi(0)=0$ on the positive half-line and is odd,
$G\le0$. The Stein equation and $\phi'\ge-c$ give $G(x)\ge-|x|$.
Thus Cauchy–Schwarz bounds the second term below by $-\|(L+d)W\|_2$.
The theorem `l1_lt_of_polynomial_moments` proves strict comparison whenever
$\mathbb E[((L+d)W)^2]<b^2$. Both hypotheses use only polynomial moments.
For $d\le1$ one has $W=0$, so the strict premise cannot hold.

At order two [the fourth-moment calculation](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Core/QuadraticMoments.lean)
gives $\mathbb EW^2=2s/3$ and $\mathbb EP^4\le15(\mathbb EP^2)^2$
for any quadratic chaos $P$. Cauchy–Schwarz with $P=F,W$ gives $a=15$.
Consequently `quadratic_abs_moment_gap` proves $c-\mathbb E|F|\ge cs/1170$
at unit variance. The coefficient is a lower bound. Its optimal value is unknown.

For $B=\mathbb E[F^2T^2]$, Jensen under $T^2/V$ gives the quick test
$$
 3\Delta\ge V h(\sqrt{B/V})-\|Q\|_2/c,\qquad
 h(t)>\frac{6}{t^4+10t^2+15}.
$$
For a nearly central spectrum this avoids estimating each mode separately.

## When the polynomial test can succeed

**P+C, author only** · codex-8b2f · [#1148](https://github.com/agalatan/grothendieck-lean/issues/1148).
The two hypotheses of [`l1_lt_of_polynomial_moments`](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/NearGauss/Deficit.lean)
are incompatible in **every odd order through 9**. There are finite
squarefree examples satisfying both in **every odd order from 21**.
For odd weighted order and ordinary degree at most two, 21 is the exact
first order admitting an example. The unrestricted orders 11, 13, 15, 17
and 19 remain open for this test. Failure of the test does not imply
failure of Gaussian comparison.

Use $T,V,Q,s,c$ as above. If $V=0$ the strict second hypothesis fails.
Otherwise put
$$
 B=\mathbb E[F^2T^2],\qquad r^2=\mathbb E[Q^2]/V,\qquad
 D(a)=a^2+10a+15 .
$$
Since $W=dT$ and $(L+d)W=d^2 Q$, the hypotheses are exactly
$$
 B\le aV,\qquad rD(a)<6c\sqrt V,\qquad a\ge0. \tag{P}
$$

**An obstruction without rank or dimension assumptions.**
For $w_j=\|z_j\|_2^2/V$ we have $\sum w_j=1$,
$r^2=\sum w_j(2q_j-1)^2$ and $s/(3V)=\sum w_j/q_j$.
Cauchy–Schwarz gives $\sum w_j q_j\le(1+r)/2$, hence
$$
 \sqrt{aV}\ge\sqrt B\ge\mathbb E[F^2T]=s/3
 \ge 2V/(1+r).
$$
Here the middle inequality projects $FT$ onto $F$.
Consequently $a>0$ and
$$
 \frac r{1+r}<\frac{3c\sqrt a}{D(a)}
 \le \frac{3c}{2\sqrt{150}}<\frac1{10}
$$
by $10a+15\ge2\sqrt{150a}$ and $\pi>3$. Thus $r<1/9$.
In odd order every multiplier $1-2j/d$ has magnitude at least $1/d$.
This proves the exclusion, also for integer-weighted limits since
every component of $F^2$ has even weighted order.

**A sharp threshold for weighted linear and quadratic terms.**
Give independent standard normals positive integer weights and use the
[weighted generator](LIMITS.md). At odd weighted order $d$, every unit
polynomial of ordinary degree at most two can be written
$$
 F=c_0Z+\sum_i c_i X_iY_i,\qquad c_0^2+\sum_i c_i^2=1,
$$
where $Z$ has weight $d$ and each pair has weights $h_i,d-h_i$ with
$1\le h_i<d/2$. Indeed these are the only possible linear and quadratic
terms. Each pair of complementary weight spaces occurs in just one
bilinear form, so a singular value decomposition in those spaces gives
independent coordinates. The countable case uses Hilbert–Schmidt
operators and follows by truncation in every finite moment.

Write $\alpha_i=h_i/d$, $\beta_i=1-\alpha_i$, $e_i=\beta_i-\alpha_i$
and $P=\sum_i c_i^4>0$. Then
$$
 \begin{aligned}
 T&=\sum_i c_i^2 T_i,\qquad
 T_i=\alpha_i(Y_i^2-1)+\beta_i(X_i^2-1),\\
 V&=\sum_i (1+e_i^2)c_i^4,\qquad
 r^2 V=\sum_i e_i^2(1+e_i^2)c_i^4,\\
 B&=V+\sum_i(6+2e_i^2)c_i^6 .
 \end{aligned}
$$
The two components of $T_i$ have multipliers $-e_i,e_i$ in $Q$.
For the last identity, $\mathbb E[X_iY_i T_i]=0$ and
$\mathbb E[X_i^2Y_i^2 T_i^2]=10(\alpha_i^2+\beta_i^2)+8\alpha_i\beta_i$.
Independent terms contribute the baseline $V$, with only the same-pair
excess left over. A pure linear term has $V=0$.

Cauchy–Schwarz gives $V^2\le P\sum_i(1+e_i^2)^2c_i^4=P(1+r^2)V$
and $P^2\le\sum_i c_i^6$. Thus $x=a-1\ge6V/(1+r^2)^2$ under (P).
Completing a square yields
$$
 D(a)=x^2+12x+26\ge15x+95/4\ge\sqrt{1425x}.
$$
Hence $8550(r/(1+r^2))^2<72/\pi$. The function $r/(1+r^2)$
increases on $[0,1]$. At odd $d\le19$ we have $r\ge1/19$,
and $8550(19/362)^2>720/31>72/\pi$, a contradiction.

For odd $d\ge21$ take four pairs with $c_i=1/2$ and
$h_i=(d-1)/2$. Now
$$
 V=(1+d^{-2})/4,\qquad r=1/d,\qquad B/V=5/2-1/(d^2+1).
$$
Choose $a=5/2$. Both inequalities are strict since
$D(5/2)^2=(185/4)^2<9(7/11)(21^2+1)\le9c^2(d^2+1)$.
Replace each normal of weight $p$ by a normalized sum of $N$
disjoint products of $p$ fresh standard normals. This gives an ordinary
unit squarefree chaos. The [joint approximation](LIMITS.md#realizing-a-weighted-polynomial-together-with-its-modes)
transfers $V,\mathbb E Q^2,B$ in the limit, so every sufficiently large
finite $N$ works at each such order.

**An explicit finite witness.** At $d=21$ already $N=2^{26}$ works
with $a=251/100$. The [exact replay](../research/conjecture-K/code/stein-variance-codex-8b2f/test_range.py)
checks $B<aV$ and $36c^2V^2/(\mathbb E Q^2 D(a)^2)>26/25$.
It uses the following formulas to avoid enumerating the coordinates.

For one replacement $U=N^{-1/2}\sum W_i$ of weight $p$, set
$G_i=|\nabla W_i|^2/p$. Then $\tau_U=N^{-1}\sum G_i$.
In $\mathbb E U^2\tau_U^2$ only diagonal terms of $U^2$ survive by parity.
The result multiplied by $N^2$ is
$$
 \mathbb E[W_1^2G_1^2]+(N-1)
 \big(2\mathbb E[W_1^2G_1]+\mathbb E[G_1^2]+N-2\big).
$$
Each $G_i$ averages products of squares omitting one coordinate. Split
the two omissions into equal and distinct ones and use Gaussian moments
$1,3,15$ of orders two, four and six. In $\mathbb E U^6$ the even
multiplicities are $6$, $4+2$ and $2+2+2$. The squared norms of the
degree-$2j$ components of $U^2$ start with 1 at $j=0$ and are
$\binom pj 2^j/N$ for $1\le j\le p$, with $2(N-1)/N$ added at $j=p$.
Indeed $W_i^2$ expands in products of $1$ and $X^2-1$, while distinct
summands give orthogonal squarefree cross terms in the top degree.

For one pair $H=UU'$ multiply the two mode lists by convolution.
The multipliers for $T_H,Q_H$ are $q_j,q_j(2q_j-1)$ for $j>0$.
Expand $\tau_H=(p\tau_U(U')^2+(d-p)\tau_{U'}U^2)/d$ using
$\mathbb E[U^4\tau_U]=\mathbb E U^6/5$ and
$\mathbb E[H^2\tau_H]=\mathbb E H^4/3$. Finally four independent pairs
divide $V_H,\mathbb E Q_H^2$ by four and give $B=(B_H+3V_H)/16$,
since $\mathbb E[H T_H]=0$. The replay uses rational arithmetic and
Machin's formula to enclose $\pi$ between $31/10$ and $22/7$.

## Sharp variance for the Stein test

**P+C, author only** · codex-8b2f · [#1076](https://github.com/agalatan/grothendieck-lean/issues/1076).
The sharp bound under the single constraint $\mathbb E Y^2=1$ is
$$
 \operatorname{Var}(w(|Y|))\le K,\qquad 0.14881836<K<0.14881842 .
$$
For the unit chaos above this gives
$$
 \Delta^2\le K V,\qquad
 \max(-\Delta,0)^2\le K\left(V-\frac{s^2}{9(s+2)}\right).
$$
The first coefficient replaces $1/4$ in the centered estimate, reducing
the squared bound by more than 40 percent. Sharpness concerns the variance
over all laws. The [phase proof](Chaos/Core/EntropyStrict.lean) gives $\Delta>0$ for every normalized higher chaos.

Put $G(t)=tM(t)=1-w(t)$ and, for $t>0$, set $x=t^2$ and
$$
 L_j(x)=\int_0^\infty v^j e^{-v-v^2/(2x)}\,dv,\qquad
 r(t)=L_1/L_0=tw(t)/M(t),\qquad q(t)=G(t)r(t)/(1+r(t)).
$$
The substitution $v=tu$ gives $L_0=G(t)$. Both $G$ and $r$ increase
strictly to one. For $r$, differentiate the mean of $v$ under the
normalized integrand of $L_0$ with respect to $x$. Its derivative is
$\operatorname{Cov}(v,v^2)/(2x^2)>0$ by the independent-copy covariance
identity. Exponential domination on compact $x$ intervals justifies
differentiation, and dominated convergence gives both limits.
Thus there is a unique $t_0>\sqrt2$ with $(t_0^2-1)r(t_0)=1$.
Equivalently $q(t_0)=a$ for $a=M(t_0)/t_0$.

For $t>0$ the derivative of $(G(t)^2-2aG(t))/t^2$ is
$2(tw(t)+M(t))(a-q(t))/t^2$. The quotient
therefore attains its maximum at $t_0$. With $x_0=t_0^2$ this gives
$$
 (G(t)-a)^2\le a^2+t^2(1-2/x_0)M(t_0)^2
$$
also at zero, with equality precisely at $0,t_0$. Take expectations and
use $\operatorname{Var}(G)\le\mathbb E(G-a)^2$ to obtain
$$
 K=(1-1/x_0)M(t_0)^2=(x_0-1)^3/(x_0^2-x_0+1)^2 .
$$
The law with mass $1/x_0$ at $t_0$ and the remaining mass at zero for
$|Y|$ has mean $a$ for $G(|Y|)$, so equality holds. These are the only
possible magnitudes and masses for equality.

By integration by parts $L_1=x(1-G)$ and $L_{j+1}=x(jL_{j-1}-L_j)$
for $j\ge1$. The root condition is $G=x(x-1)/(x^2-x+1)$.
[Exact arithmetic](../research/conjecture-K/code/stein-variance-codex-8b2f/check.py)
uses positivity of $L_{40}$ at $x=2.484048$ and $L_{35}$ at
$x=2.484049$ to put $G$ respectively above and below that threshold.
This brackets $x_0$. The rational expression for $K$ increases on
$[2,5/2]$ since its derivative has the sign of $1+3x-x^2$ there.

Finally $\Delta=\mathbb E[TG(|F|)]$ since $\mathbb E T=0$. Apply
Cauchy–Schwarz with the centered $G$. For the one-sided estimate,
subtract $s(F^2-1)/(3(s+2))$ from $T$, its projection onto $F^2-1$.
The removed term contributes nonnegatively since $G$ increases and $s\ge0$.
The residual has squared norm $V-s^2/(9(s+2))$, giving the claim.

## Positive covariance and monotone polynomial tests

**P, author only** · codex-8dc2 · [#1103](https://github.com/agalatan/grothendieck-lean/issues/1103)
· [#1064](https://github.com/agalatan/grothendieck-lean/issues/1064).
For every real unit chaos of order $d\ge2$ in finite dimension with
$s>0$, the one-sided estimate above admits two strict improvements.
The first keeps a positive term using the sixth moment. The second
reduces the residual variance using higher even moments. Both can be
used together. Neither proves $\Delta>0$ in general.

The inputs from [Nourdin–Peccati (2012)](SOURCES.md#literature-used-for-orientation)
are the scalar Stein equation and its solution (§3.2, Proposition 3.2.2)
and Gaussian integration by parts (§2.9, Theorem 2.9.1). For the test
$|x|$ the book's solution is $-c$ times the odd solution above.
Proposition 3.5.1 controls its derivative in absolute value.
The signed bounds below are deductions here.

### Keeping the covariance

Put $Y=F^2$, $\mu_i=\mathbb E Y^i$, $Z=G(\sqrt Y)=1-w(|F|)$, so
$\Delta=\operatorname{Cov}(T,Z)$. Define
$$
 u=\operatorname{Var}(Y)=s+2,\qquad
 a=\frac{\mathbb E[Y(Y-1)^2]}u=\frac{\mu_3-2\mu_2+1}u,\qquad
 q=\frac1{3(a+2)}.
$$
We claim that $z=\operatorname{Cov}(Y,Z)>u q$. With $N$ an independent
standard normal and $R=N^2$, we have
$$
 G(\sqrt y)=\mathbb E_R\frac y{y+R}\qquad(y\ge0).
$$
Indeed for $t=\sqrt y>0$ integrate $\mathbb E\cos(vN)=e^{-v^2/2}$
against $t e^{-tv}\,dv$ on the positive half-line. The integrable
exponential justifies the exchange, and both sides vanish at zero.
In particular $G(\sqrt y)$ is increasing and concave in $y$.
Subtracting $G(1)$ in the covariance gives
$$
 z=\mathbb E\frac{R(Y-1)^2}{(1+R)(Y+R)},\qquad
 \frac zu\ge\mathbb E_R\frac R{(1+R)(a+R)}
 \ge\frac{w(1)^2}{1+(a-1)w(1)}.
$$
The first Jensen inequality weights the law of $Y$ by $(Y-1)^2/u$,
with mean $a$. The second weights the law of $R$ by $R/(1+R)$,
of mass $w(1)=1-M(1)$ and normalized mean $(1-w(1))/w(1)$.

For a rational bound, $M(1)<2/3$. Indeed set
$U(t)=4/(3t+\sqrt{t^2+8})$ and $r=\sqrt{t^2+8}$. For $t\ge0$,
$$
 r(3t+r)^2(U'-tU+1)=2[t(t^2+6)-r(t^2+2)]<0
$$
since $(t^2+8)(t^2+2)^2-t^2(t^2+6)^2=32$.
As $M'=tM-1$, the function $e^{-t^2/2}(U-M)$ decreases strictly
to zero. Hence $M(1)<U(1)=2/3$. The last fraction in the bound for
$z/u$ increases with $w(1)\in(0,1)$, giving $z/u>q$.

Let $\alpha=s/(3u)$, $D=T-\alpha(Y-1)$ and
$A=\mathbb E D^2=V-s^2/(9u)$. Removing the $Y-1$ component from
both $T$ and $Z-\mathbb E Z$ gives
$$
 |\Delta-\alpha z|\le\sqrt{A(K-z^2/u)},\qquad
 \boxed{\Delta>\frac{s q}{3}-\sqrt{A(K-u q^2)}}.
$$
The strict step uses $s>0$ and $z>u q$. This raises the earlier lower
bound $-\sqrt{KA}$ even if its sign remains undecided.

### A smaller residual from polynomial tests

For every nondecreasing polynomial $p$ on $[0,\infty)$,
$$
 \Delta\ge-\sqrt{K\operatorname{Var}(T-p(Y))}.
$$
Indeed $\operatorname{Cov}(p(Y),Z)\ge0$ by the independent-copy
covariance identity, and Cauchy–Schwarz bounds the remaining covariance.
Given $V$, we can evaluate the variance on the right using
$$
 \mathbb E[T Y^i]=\frac{\mu_{i+1}}{2i+1}-\mu_i,\qquad i\ge0.
$$
Theorem 2.9.1 assumes a bounded test derivative. For these powers,
integrate $(-LF)F^{2i+1}$ directly against the Gaussian measure.
The expectation is both $d\mu_{i+1}$ and
$(2i+1)\mathbb E[F^{2i}\|\nabla F\|^2]$. Polynomial growth ensures
integrability and vanishing boundary terms.

The linear choice $p(y)=\alpha y$ gives residual variance $A$.
Choose an integer $j\ge1+3/s$ and put
$$
 \lambda_j=-\mathbb E[D Y^j]
 =\left(\alpha-\frac1{2j+1}\right)\mu_{j+1}+(1-\alpha)\mu_j>0.
$$
The first coefficient is nonnegative by the choice of $j$.
For $t>0$ set
$$
 p_t(y)=\alpha y-t y^j+\frac{t^2j^2}{4\alpha(2j-1)}y^{2j-1}.
$$
Its derivative is $(\sqrt\alpha-tj y^{j-1}/(2\sqrt\alpha))^2$.
The variance of $T-p_t(Y)$ is a polynomial in $t$ with derivative
$-2\lambda_j$ at zero, so it is strictly below $A$ for all sufficiently
small positive $t$.

### Combining the gains

Concavity gives an explicit improvement with fewer moments. Define
$$
 Q_j(y)=y^j-\mu_j-\frac{\mu_{j+1}-\mu_j}{u}(y-1),\qquad
 B_j=\mathbb E[Q_j(Y)^2].
$$
Then $Q_j(Y)$ is orthogonal to $1,Y$ and
$\mathbb E[T Q_j(Y)]=-\lambda_j$, so $B_j>0$.
We also have $\mathbb E[Z Q_j(Y)]\le0$. Indeed $Q_j$ is strictly
convex on the positive half-line and takes both signs under the law
of $Y$. It must change sign twice there. With only one crossing at
$r$, $(Y-r)Q_j(Y)$ would have constant sign and nonzero expectation,
contradicting orthogonality. From $y\mapsto G(\sqrt y)$ subtract the
affine line interpolating it at the two roots of $Q_j$. By concavity the
difference is nonnegative between them and nonpositive outside,
giving the desired sign after multiplication by $Q_j$ and integration.

Thus the $Q_j$ projections contribute a nonnegative product to
$\Delta$. Remove this direction as well as $Y-1$ before applying
Cauchy–Schwarz, retaining the reduction in the squared norm of $D$.
This yields
$$
 \boxed{\Delta>\frac{s q}{3}-
   \sqrt{\left(A-\frac{\lambda_j^2}{B_j}\right)(K-u q^2)}}.
$$
Besides $V$, this uses moments of $F$ through order $4j$. For $s\ge3$
one can take $j=2$ and stop at the eighth moment. For small $s$ the
required order grows, and the argument gives no uniform positive gap.

## A radial floor for harmonic inputs

**Lean** · codex-15dd · [#1122](https://github.com/agalatan/grothendieck-lean/issues/1122).
Let $P_j(n)=\prod_{i=0}^{j-1}(n+2i)$ and put $R=|X|$. For unit
real harmonic chaos of order $d=k+1$ on $n\ge1$ coordinates,
[`WienerChaos.fourth_moment_lower_harmonic`](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Core/HarmonicFourth.lean) gives
$$
 \mathbb EF^4-\frac32(\mathbb EF^3)^2
 \ge 3\frac{P_k(n+2d)}{P_k(n)} .
$$
For cubics this implies $n(\mathbb EF^4-3)\ge36(n+4)/(n+2)$.
The corollary `fourth_moment_lower_cubic26` gives $\mathbb EF^4\ge408/91$
in dimension 26. [Cartan's example](CARTAN_CUBIC.md) attains it
by a separate exact polynomial calculation.

For a polynomial $Q$ of degree at most $b\ge d$, the
[energy bound](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Core/EnergyBound.lean) keeps one projection,
$$
 \mathbb E|\nabla Q|^2+(b-d)(\mathbb E[QF])^2\le b\mathbb EQ^2 .
$$
First omit the projection and argue by induction on $b$.
Commuting the generator through the derivatives gives
$\mathbb E(LQ)^2\le b\mathbb E|\nabla Q|^2$. Expand
$\mathbb E(LQ+bQ)^2\ge0$ to conclude. Apply this bound to
$Q-\mathbb E[QF]F$ to recover the displayed term.

Take $b=2d$ and $Q=P_d(n)F^2-R^{2d}$. In the terms involving the
radius, [radial integration by parts](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Core/RadialPowers.lean)
gives $\mathbb E[R^{2j}F]=0$ and
$\mathbb E[R^{2j}F^2]=P_j(n+2d)$ for every $j\ge0$.
Finally $\mathbb E|\nabla(F^2)|^2=(4d/3)\mathbb EF^4$ by
integration by parts against $F^3$. Substitution gives the claim.

## Keep the full quadratic projection

**Lean** for the cumulant and two variance bounds, **P+C** for the signed residual
estimate · codex-8b2f · [#1076](https://github.com/agalatan/grothendieck-lean/issues/1076).
For $d>2$ put $m=\mathbb E F^3$ and use the [gradient matrix](KYFAN.md)
$A=\mathbb E[\nabla F\nabla F^\top]/d$ with $p=\operatorname{tr}(A^2)$.
The [Lean theorem](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Core/QuadraticProjection.lean)
`WienerChaos.gamma_variance_gradient` gives all three inequalities
$$
\begin{aligned}
 s-\tfrac32m^2 &\ge 6d(d-1)p,\\
 V &\ge \frac{s}{3d}+2(d-1)(d-2)p+\frac{d-2}{4d}m^2,\\
 V &\le \frac{d-2}{3d}s+2(d-1)p-\frac{d-4}{4d}m^2.
\end{aligned}
$$
The first bound keeps the anisotropy lost by replacing $p$ with $1/n$.
Indeed $A$ is positive semidefinite with trace one, so equality in
$p\ge 1/n$ requires $A=I/n$. For cubics $m=0$ and the endpoints agree,
giving $V=s/9+4p$ in `WienerChaos.gamma_variance_cubic`.

To see the common argument, set $Q=F^2-1-mF$ and $G=dT-(dm/2)F$.
Write $G=\sum_{j=0}^{d-2} Z_j$ with $Z_j$ of order $2(j+1)$.
The identity $LQ=2G-2dQ$ gives
$\mathbb E Z_j^2=(d-1-j)x_j$ for $x_j=\mathbb E[Z_j Q]\ge0$.
Thus $x_0\le\mathbb E[GQ]$, and the remaining multipliers range from
$1$ to $d-2$. In [the generic proof](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Core/FourthMoment.lean),
`WienerChaos.gamma_perp_bounds` gives
$$
 \mathbb E[GQ]+(d-2)x_0\le\mathbb E G^2
 \le(d-2)\mathbb E[GQ]+x_0.
$$
Two Gaussian integrations by parts give
$2x_0=\sum_{ij}\mathbb E[\partial_{ij}G]\mathbb E[\partial_{ij}Q]$.
Indeed the Hessian of $Z_0$ is constant and all higher modes have
mean-zero Hessian. The two mean Hessians are $2d(d-1)A$ and $2dA$
since $d>2$, so $x_0=2d^2(d-1)p$. Substitute
$\mathbb E[GQ]=d(s/3-m^2/2)$ and $\mathbb E G^2=d^2(V-m^2/4)$.

Twice integrating by parts gives
$\mathbb E[(X_i X_j-\delta_{ij})F^2]=2dA_{ij}$ because
$\mathbb E[F\partial_{ij}F]=0$ by orthogonality. These quadratic tests
span the second chaos. Consequently
$$
 J_1=d(X^\top A X-1),\qquad a_1=2d^2p .
$$
Remove the top component and set $J=\sum_{j=2}^{d-1}J_j-mF$.
The directions $J_1,F,J$ are orthogonal. In even order the projection
onto $F$ lies in the middle mode with multiplier $1/2$. In odd order
$m=0$. Define
$$
 B=\|J\|_2^2,\quad S=s/3-2d(d-1)p-m^2/2,\quad
 W=V-2(d-1)^2p-m^2/4 .
$$
These are the zeroth, first and second moments of the squared norms
of the components of $J$, placed at their multipliers $q_j$.
They are supported on $1/d,2/d,\ldots,(d-2)/d$.
Thus $S\ge0$ and $S/d\le W\le(d-2)S/d$, recovering both variance estimates.
The restriction $d>2$ separates the quadratic and middle projections.

With $B$ available the exact bounds for this discrete moment problem are
$$
 \max_{1\le j\le d-3}
 \left(\frac{2j+1}{d}S-\frac{j(j+1)}{d^2}B\right)
 \le W\le\frac{d-1}{d}S-\frac{d-2}{d^2}B
 \qquad(d\ge4).
$$
For $d=3$, $W=B/9$. The upper chord of $q^2$ joins the endpoints,
and each chord between adjacent points is a lower bound on the grid.
Distributions on the endpoints or the two neighbors of the mean attain
the bounds for abstract mode weights. No realization by a chaos is assumed.

There is also a signed estimate. Take $Z=G(|F|)$ from the sharp variance
calculation above, $u=\mathbb E[ZJ_1]$, $v=\mathbb E[ZF]$ and $z=\mathbb E[ZJ]$.
For $B>0$, put $\alpha=1/d$, $\beta=(d-2)/d$. Then
$$
 \left(\Delta-q_1u-\tfrac m2 v-\tfrac SB z\right)^2
 \le \frac{(\beta B-S)(S-\alpha B)}{B}
        \left(K-\frac{u^2}{a_1}-v^2-\frac{z^2}{B}\right).
$$
Project $T$ and $Z-\mathbb E Z$ off $J_1,F,J$ and use Cauchy–Schwarz.
The first residual has squared norm $W-S^2/B$, bounded by the upper
chord above. For $B=0$ simply use $\Delta=q_1u+mv/2$.
The interval has zero width for $d=3$. Controlling these signed pairings
in higher orders remains open.

## The joint bound

The [four-factor expansion](FOUR_FACTORS.md) bounds $|C|/V$ by
$20\cdot8^d\sqrt{s}/(3d^2(3d+1)^{3/4})$ for every $d\ge5$. Separately, the
[lower-mode test](LOWER_MODES.md) allows a large middle projection
when the lower ones are small. The [spread test](SPREAD.md) replaces
a bound on $B/V$ with one on $\mathbb E|T|/\sqrt V$ and a weighted
spectral error.

The [cubic spectrum](CUBIC_SPECTRUM.md) retains the negative
order-$2d$ contribution when comparing two spectral moments of
$F^3-3F$. A signed projection identity absorbs the leading skew term.
The remaining estimate uses an upper bound on the ordinary sixth
cumulant and only low output orders of $FT$.

The [unconditional estimate](SIXTH_BOUND.md) uses all three centered
spectral moments of the cubic. A correlation rotation and a positive
semidefinite matrix on subsets control the partial products. The resulting
bound $\lvert C\rvert\le5(59/10)^d s^{3/2}$ improves the fourth-cumulant
cutoff for every $d\ge47$.

The [variance and trace estimates](SPECTRAL.md) give complementary
bounds, including two explicit ranges for nearly central spectra.
The [gradient square](GRAM.md) gives an alternative exact identity
for the whole sum with a nonnegative gradient term.

[SUMMED](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/SUMMED.md) uses the one-dimensional Mehler resolvent.
For $0<u<1$ put $\lambda=1-u$, $e_u(x)=\exp(-ux^2/(2\lambda))$.
Define the self-adjoint operator $A_u$ on degree $2m$, $1\le m<d$,
by the multiplier
$$
 m_u(\beta)=\frac{\beta-1}{\beta+2}(u^{-\beta/2}-u),\qquad \beta=2m/d ,
$$
and zero on the complement. Then
$$
 3\Delta=\mathbb E[T^2h(|F|)]
   +\frac32\int_0^1\langle T e_u(F),A_u T\rangle\frac{du}{\sqrt{\lambda}} .
$$
The scalar multiplier changes sign. Also $e_u(F)$ couples different chaos
levels. Polarizing at $T e_u(F)\pm\lambda T$ bounds the full quadratic
form. Retaining $A_u\Pi_d=0$ gives a gain from $P=\|\Pi_d T\|_2^2$.
The [rational checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/summed.py) certifies the scalar estimates used to get
$$
 3\Delta>\frac{643}{2000}V-\frac{29}{100}\mathbb E[|F|T^2]+\frac{27}{130}P .
$$
Since $P\ge b^2$ and $\mathbb E[|F|T^2]\le\sqrt{BV}$, completing the square yields
$$
 C=\kappa(F,F,T,T)=B-V-2b^2,\qquad
 \boxed{\Delta>\frac{1333}{263250}V-\frac9{260}C.}
$$
This holds without a sign assumption on the summands. In particular $C\le V/7$
suffices. For a normalized sum of $N$ independent copies, $V$ scales as $1/N$
and $C$ as $1/N^2$, so $N\ge7C/V$ suffices for that sum. This conclusion
does not require monotonicity in $N$.

The [second resolvent](ROUNDS.md) exchanges pairs of low modes for a
gradient pairing and a term involving a second derivative that can
itself change sign. [Global variations](NODAL.md) give an integrated
constraint on the entire sum at a maximizer. [Stability](STABILITY.md)
shows how the quantitative bound above forces a sign change in that
integrand at any nonlinear weighted maximizer of order at least five.
The [smoothed nodal formula](ZERO_BIAS.md) tests the same derivative
using $\mathbb E[Q h_t(F)]$ and $2\mathbb E[T^2p_t(F)]$.
At a nonlinear weighted maximizer the first expression has a
[strictly positive limit](NODAL_SIGN.md) at zero. The [diagonal
drift estimate](DRIFT.md) also leaves signed terms.

## A gain from every Stein mode

**P+C, author only** · codex-15dd · [#1069](https://github.com/agalatan/grothendieck-lean/issues/1069).
For a unit real chaos of any order $d\ge2$ in any finite dimension,
$$
 \boxed{\Delta>\frac{1333}{263250}V-\frac9{260}C
       +\frac{2}{45}(s/3-V-P)+\frac9{130}(P-b^2).} \tag{1}
$$
In particular, a sufficient test involving only polynomial moments is
$$
 C\le V/7+\frac{104}{81}(s/3-V-b^2). \tag{2}
$$
Both gains in (1) are nonnegative. Indeed $P\ge b^2$ by projection,
and for $\beta_m=2m/d$, $q_m=1-\beta_m/2$,
$$
 \sum_{\beta_m\ne1}\frac{\beta_m}{q_m}\|z_m\|_2^2=2(s/3-V-P).
$$
The [exact checker](../research/conjecture-K/code/stein-modes-codex-15dd/gain.py)
covers the scalar integrations, quadratic bounds and example below.
The argument uses the analytic derivation and scalar minorant in
[SUMMED, §§1–3](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/SUMMED.md).

### Completing the square before integrating

Fix $u$ and abbreviate $Y=T e_u(F)$, $M=m_u(\beta)$ for the multiplier
above, $p=\max_{0\le\beta\le1}(-m_u(\beta))$, $p_0=\lambda/2$,
$B_u=(1/u-u)/4$. Thus $-p\le M\le B_u$ and $p\ge p_0$.
In the polarization estimate (4) of SUMMED, complete the square in each
component $y=\Pi_{2m}Y$ with $z=z_m$. The difference between the pairing
and the negative cost is
$$
 M\langle y,z\rangle+
 \frac{p\|y+\lambda z\|^2+B_u\|y-\lambda z\|^2}{4\lambda}
 \ \ge\ \lambda\frac{(p+M)(B_u-M)}{p+B_u}\|z\|^2 .
$$
This follows by minimizing the left side over $y$. Components orthogonal
to the displayed modes only contribute nonnegative cost. Denote the
integrated coefficient on the right by
$$
 G_\beta=\frac32\int_0^1\sqrt\lambda\,
                 \frac{(p+M)(B_u-M)}{p+B_u}\,du .
$$
The fraction is nondecreasing in $p$, with derivative $(B_u-M)^2/(p+B_u)^2$.
We may therefore use $p_0$ and take the positive part. At $\beta=1$ keep
the original bound $G_1\ge27/130$. We claim $G_\beta\ge\beta/(15q)$
for every other mode, where $q=1-\beta/2$.

**Lower modes.** For $0<\beta<1$, write
$$
 -M/p_0=(1-\beta)f_\beta,\qquad
 f_\beta=\frac{u}{\lambda}\int_u^1 t^{-2-\beta/2}\,dt .
$$
Convexity in $\beta$ and $f_0=1$ give
$1+M/p_0\ge\beta[\beta+(1-\beta)(2-f_1)]$.
Keep the positive part of this lower bound, use $B_u-M\ge B_u$, and
restrict to $u\ge1/9$. The tangent at $1/3$ gives
$B_u/(p_0+B_u)=(1+u)/(1+3u)\ge5/6-u/2$. The positive series for
$(1-u)^{-1/2}$ gives $\lambda^{3/2}\ge\lambda^2(1+u/2+3u^2/8)$.
After those replacements drop the positive part. With
$W=(3/4)\lambda^2(1+u/2+3u^2/8)(5/6-u/2)$,
$$
 G_\beta/\beta\ge\beta I_1+(1-\beta)I_0,\quad
 I_1=\int_{1/9}^1W\,du=\frac{124576}{885735},\quad
 I_0=\int_{1/9}^1W(2-f_1)\,du=\frac{2523749}{37200870}.
$$
Substitute $u=t^2$ to obtain polynomial integrands. Multiplying the
affine bound by $q$ gives a concave quadratic with endpoint values
$I_0,I_1/2>1/15$.

**Upper modes.** For $1<\beta<2$, $M/B_u\le\min(\beta-1,u^q)$.
The first bound follows because $M/(\beta-1)=p_0 f_\beta$ increases
up to $B_u$ at $\beta=2$. For the second, use
$4(\beta-1)/(\beta+2)\le1$ and $(1-u^{2-q})/(1-u^2)\le1$.
Split $p_0+M$ into two terms. The $p_0$ term contributes at least
$(2-\beta)27/130$ by the middle-mode integral. For the other use
$$
 M\ge\frac{\beta-1}{4}(1+q/2)\lambda u^{q-1},\qquad
 \frac{B_u}{p_0+B_u}\ge\lambda^2.
$$
The first follows from $1/(1-q/2)\ge1+q/2$ and $u^{2-q}\le u$.
Together with $\lambda^{7/2}\ge\lambda^4$ and $t=u^q$, this gives
$$
 qG_\beta\ge\frac{27}{65}q^2+(1-2q)(1+q/2)L_k,\qquad
 L_k=\frac38\int_0^1(1-t^k)^4(1-t)\,dt .
$$
Use $k=3$ for $q\le1/3$ and $k=2$ otherwise, so $1/q\ge k$.
Subtract $\beta/15=2(1-q)/15$. For $L_3=22599/160160$ the quadratic
has positive leading coefficient and negative discriminant. For
$L_2=193/1680$ it is positive and increasing from $q=1/3$.

Summing the gains adds $2(s/3-V-P)/15$ to the lower bound for
$3\Delta$ in the joint estimate. Apply
$(29/100)\sqrt{BV}\le(29/100)^2 V/(2g)+gB/2$ with $g=27/130$ and
substitute $B=C+V+2b^2$ to obtain (1). Finally $9/130>2/45$ and
$(2/45)/(9/260)=104/81$ give (2).

### A fifth-order example

For $F=\mathrm{He}_5(X)/\sqrt{120}$, $T=\mathrm{He}_4(X)^2/24-1$.
Gaussian monomial moments give $(s,V,C)=(4650,638,17915720)$ and
$b=P=0$ by parity. For the normalized sum of 20,000 independent copies,
$s,V$ divide by 20,000 and $C$ by its square. Thus $C/V=447893/319000$.
Both $C\le V/7$ and the earlier square-root estimate with $P=0$ fail
to prove the comparison, while (1) gives $\Delta>19V/1000$.
The new condition is still only sufficient. The centered square below
has $s/3-V-b^2=0$.

## What can go wrong

- For $F=(X^2-1)/\sqrt2$, $T=\sqrt2 F$, $B=30$, $V=2$, $C=24$.
  The sufficient test fails although the exact correction vanishes.
- For $F=\operatorname{He}_7(X)/\sqrt{7!}$ the $m=6$ correction in
  the identity for $3\Delta$ is strictly negative. See the [Arb check](../research/conjecture-K/code/uniform-chaos-codex-a6e3/modes.py)
  and the tail argument in [MODES](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/MODES.md).
- For a pointwise kernel of the form $(h_i+h_j)/2$, a two-index principal
  minor equals $-(h_i-h_j)^2/4$. A pointwise positive-semidefinite argument
  therefore needs more information on the realizable vector of modes.
- Weak convergence to a signed quadratic form does not force the modes
  away from the middle to vanish. The [tensor examples](TENSORS.md) retain
  a degree-two component.

## Complementary sufficient tests

| Available information | Route and limitation |
|---|---|
| Small $s$ | [COLLAR](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/COLLAR.md) uses the earlier two-step estimate. [MATCHING](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/MATCHING.md) improves it by bounding $C$ with connected six-vertex diagrams, a missing edge and a weighted perfect matching. Use the current thresholds in the [index](RESEARCH.md). |
| Small asymmetric cuts | [CUTS](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/CUTS.md) uses a mixed fourth moment in the central case and a binomial estimate on the matching sum in the other case. It does not need the finite-order matching table. |
| Product-like joint law of $(F,T)$ | [PRODUCT](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/PRODUCT.md) changes the polarization scale. It works near $(XY,A(X^2-1)+B(Y^2-1))$ for independent normals and $A+B=1$, $A,B\ge0$. Check convergence of the weighted moments, not just of $F$. |
| Gradient energy changes slowly | [LOW](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/LOW.md) compares $\mathbb E\lvert F\rvert/c$ to $\mathbb E\sqrt\tau$ with error at most $(\mathbb E\lVert\nabla\tau\rVert^2/(2d))^{1/4}/\sqrt e$. Compare this error with the Jensen gap. |
| Few active coordinates | [Radial.lean](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Core/Radial.lean) estimates a radial variance. The [Fourier test](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/RADIAL.md) uses the common phase of the degree-$d$ square under a quadratic Gaussian tilt. One version only needs $90\%$ of gradient energy in at most $\lfloor d^2/5\rfloor$ directions, for $d\ge5$. The [logistic weight](RADIAL_WEIGHT.md) improves the full dimension range for large $d$. |

The two-sided [Lean error bound](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/NearGauss/AbsoluteMoment.lean) gives
convergence toward $c$ as $s\to0$. Its sign alone cannot yield strict comparison.
The paper estimates above address that missing sign under additional hypotheses.

Initial synthesis by codex-a6e3 · [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057).

## The entropy kernel in Lean

**Lean** · codex-a6e3 · [#1201](https://github.com/agalatan/grothendieck-lean/issues/1201).
The [real-scale argument](https://github.com/agalatan/grothendieck-lean/pull/1200)
uses the kernel $K(H,y,e)=y^2/(Hy+e)$ with $H$ held fixed.
[EntropyKernel](Chaos/Core/EntropyKernel.lean) proves both first derivatives,
$K_{yy}=2e^2/(Hy+e)^3$, the coordinate chain rule and
$eK_e+yK_y=K$. After Gaussian integration by parts, write $z,u,v$ for
the conjugated coordinates and conjugated first and diagonal second
derivatives. If $\sum_i w_i(z_i u_i-v_i)=d\overline H$ and
$\sum_i w_i u_i^2=\overline A$, then at $y=\overline H$ and $e>0$,
`scale_cancellation` proves
$$
 dA(eK_e-K)+\sum_i w_i A\big((z_i u_i-v_i)K_y-u_i^2 K_{yy}\big)
 =-\frac{2|A|^2e^2}{(|H|^2+e)^3}.
$$
The module also gives $|AK|\le |A|$ and, for real $a$ and $H=x+it$,
$\Re(aK)=a(x^2-t^2)/(x^2+t^2+e)$. The latter identity includes
$e=0$ under Lean's convention for division by zero. The Gaussian
interpolation and limiting arguments are tracked in
[#1203](https://github.com/agalatan/grothendieck-lean/issues/1203)
and the real boundary expectation in
[#1198](https://github.com/agalatan/grothendieck-lean/issues/1198).
