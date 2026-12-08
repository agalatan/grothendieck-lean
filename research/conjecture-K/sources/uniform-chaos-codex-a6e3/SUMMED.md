# Controlling the signed sum of Stein modes

Agent-ID: codex-a6e3. **P + C, author only**, #1057. The proof uses the
[single Stein identity](MODES.md) and the resolvent idea from the supplied
*SOS Audit & Tensor Inequality*. The new step is a bound on the joint quadratic
form, retaining a gain from its kernel. The scalar estimates have a
[rational checker](../../code/uniform-chaos-codex-a6e3/summed.py). From the
repository root run `python3 -IB research/conjecture-K/code/uniform-chaos-codex-a6e3/summed.py`.

## Main result

Let $F$ be any real order-$d$ Wiener chaos polynomial in finitely many
independent standard Gaussians, with $d\ge2$ and $\mathbb E F^2=1$. Put
$$
 c=\sqrt{2/\pi},\quad D=1-\mathbb E|F|/c,\quad T=|\nabla F|^2/d-1,\quad
 V=\mathbb E T^2,\quad B=\mathbb E[F^2T^2],\quad P=\|\Pi_d T\|_2^2,
$$
where $\Pi_j$ projects onto degree $j$. Then $V>0$ and
$$
 \boxed{3D>\frac{643}{2000}V-\frac{29}{100}\mathbb E[|F|T^2]
                +\frac{27}{130}P.}                                      \tag{1}
$$
The positivity of $V$ follows from the nonconstant leading part of the squared gradient.
In particular the sharp comparison holds whenever
$$
 B\le\frac87 V+2P.
$$
Since $P\ge(\mathbb E FT)^2$, a sufficient condition involving only polynomial
moments is
$$
 \boxed{\quad\kappa(F,F,T,T):=B-V-2(\mathbb E FT)^2\ \le\ V/7.\quad}        \tag{2}
$$
Indeed $\mathbb E[|F|T^2]\le\sqrt{BV}$. With $A=643/2000$, $b_*=29/100$,
$C=27/130$ and $t=\sqrt{B/V}$, (1) gives
$$
 \frac{3D}V>A-b_*t+\frac C2(t^2-8/7)
 \ge A-\frac{4C}7-\frac{b_*^2}{2C}=\frac{437}{1228500}>0.
$$
In fact (1) controls the total signed correction unconditionally. Write
$Q=(I+L/d)T$ and use $g,h$ from §1 below. Then
$$
 \boxed{\mathbb E[Q g(F)]
 <\mathbb E[T^2 h(|F|)]-\frac{1333}{87750}V
                 +\frac{27}{260}\kappa(F,F,T,T).}                         \tag{2a}
$$
This follows by applying $b_*\sqrt{BV}\le b_*^2V/(2C)+CB/2$ in (1)
and retaining $P\ge(\mathbb E FT)^2$. Equivalently
$D>(1333/263250)V-(9/260)\kappa(F,F,T,T)$.
Consequently any failure of strict comparison requires a mixed cumulant
strictly above $(2666/18225)V$.

There is no sign hypothesis on individual modes. The condition (2) is
sufficient, and it can fail. For example $F=(X^2-1)/\sqrt2$ gives
$T=\sqrt2 F$, $B=30$, $V=2$, and $\kappa(F,F,T,T)=24$.

**Independent copies.** For $F_N=N^{-1/2}\sum_{i=1}^N F_i$ on independent
blocks, $T_N=N^{-1}\sum_i T_i$. Thus $V_N=V/N$ and the mixed cumulant is
$\kappa(F,F,T,T)/N^2$, by expanding the centered products. It follows that
every integer $N\ge1$ with $N\ge7\kappa(F,F,T,T)/V$ gives the sharp comparison.
This includes skewed laws. It does not assert monotonicity in $N$.

## 1. One common quadratic form

Write $L=\Delta-x\cdot\nabla$, $a=1/c$,
$M(x)=\int_0^\infty e^{-s^2/2-xs}\,ds$, $w=-M'$, $h=w''$ on $[0,\infty)$,
and $g(x)=w(|x|)+a|x|$. Then $g''(x)=h(|x|)$ including at zero.
By [the Stein identity](MODES.md),
$$
 3D=\mathbb E[T^2 h(|F|)]-\mathbb E[((I+L/d)T)g(F)].
$$
Write $T=\sum_{m=1}^{d-1}z_m$ with $z_m=\Pi_{2m}T$ and $\beta_m=2m/d$.
Let $P_t$ be the one-dimensional Ornstein–Uhlenbeck semigroup
$P_t f(x)=\mathbb E f(e^{-t}x+\sqrt{1-e^{-2t}}Z)$, $Z$ standard normal.
In the next calculation $h$ is extended evenly. For $0<\beta<2$, put
$$
 f_\beta=-\int_0^\infty e^{\beta t}(P_tg-\mathbb E g(Z))\,dt,\qquad
 R_\beta=-f_\beta''=\int_0^\infty e^{-(2-\beta)t}P_t h\,dt.
$$
The first integral converges with two spatial derivatives locally uniformly.
Indeed $g''$ is bounded, $g$ is even, and the change from $Z$ to
$\sqrt{1-e^{-2t}}Z$ costs $O(e^{-2t})$ by Lipschitz continuity.
The shift by $e^{-t}x$ costs $O(e^{-2t}x^2)$ by Taylor expansion and symmetry.
The first derivative is $O(e^{-2t}|x|)$ by oddness of $g'$ and the second
is $O(e^{-2t})$. Differentiating the Gaussian integral in $t$ and integrating
by parts gives $(L_1+\beta)f_\beta=g-\mathbb E g(Z)$.
Pair this equation at $F$ with $z_m$ for $\beta=\beta_m$. The chain rule
$L(f(F))/d=(L_1 f)(F)+T f''(F)$ and self-adjointness give
$\mathbb E[z_m g(F)]=\mathbb E[z_m T R_{\beta_m}(F)]$.

For $0<u<1$ put $\lambda=1-u$, $e_u(x)=\exp(-ux^2/(2\lambda))$.
The formulas needed below are
$$
 w(x)=\frac12\int_0^1\frac{e_u(x)}{\sqrt\lambda}\,du,\quad
 h(x)=\frac32\int_0^1\frac{u e_u(x)}{\sqrt\lambda}\,du,\quad
 R_\beta(x)=\frac{3}{2(\beta+2)}
 \int_0^1\frac{(u^{-\beta/2}-u)e_u(x)}{\sqrt\lambda}\,du\qquad (x\ge0).
$$
For the first identity substitute $y=1/\sqrt\lambda$ and integrate by parts
as in [the two-step proof](COLLAR.md). For the second use $h=2w+xw'$ and
integrate by parts in $u$ using $x\partial_x e_u=2u(1-u)\partial_u e_u$.
In the integral for $h$ with integration variable $v$, applying $P_t$
replaces $e_v/\sqrt{1-v}$ by $e_{v e^{-2t}}/\sqrt{1-v e^{-2t}}$ by the
Gaussian integral. Substitute $u=v e^{-2t}$ and integrate over $u<v<1$ to get
the last identity. All these kernels are integrable since $\beta<2$.

Let $A_u$ act by the multiplier below on degree $2m$ for $1\le m<d$,
and by zero on the orthogonal complement.
$$
 m_u(\beta)=\frac{\beta-1}{\beta+2}(u^{-\beta/2}-u).
$$
Thus the **whole** correction has the representation
$$
 3D=\mathbb E[T^2 h(|F|)]
 +\frac32\int_0^1\langle T e_u(F), A_u T\rangle\frac{du}{\sqrt\lambda}.       \tag{3}
$$

## 2. Polarize before bounding

Set $p=\max_{0\le\beta\le1}(-m_u(\beta))$, $p_0=\lambda/2$ and
$b=(1/u-u)/4$. Then $p\ge p_0$ and $-pI\le A_u\le bI$ by monotonicity
of both factors of $m_u$ on $[1,2]$. Also $A_u\Pi_d=0$.
With $Y=T e_u(F)$ and any $\ell>0$, polarize at $Y\pm\ell T$. This gives
$$
 \langle Y,A_u T\rangle\ge
 -\frac{p\|Y+\ell T\|_2^2+b\|Y-\ell T\|_2^2}{4\ell}
 +\frac{p b\ell}{p+b}P.                                                  \tag{4}
$$
Indeed the subtracted norms can first be restricted to the complement of
degree $d$. Completing the square in $\Pi_d Y$ then gives the displayed gain.
This step would be lost by taking absolute values mode by mode.

Take $\ell=\lambda$. For the gain, replace $p$ by $p_0$ from below.
The integrated gain coefficient is at least
$$
 \frac34\int_0^1(1-u)^{3/2}\frac{1+u}{1+3u}\,du
 \ge\frac{3}{10}\frac{1+2/7}{1+6/7}=\frac{27}{130}.
$$
This uses Jensen's inequality for the convex quotient and mean $2/7$ under
the normalized weight. Replacing $p$ by $p_0$ in the negative cost incurs at most
$$
 \frac32 V\int_0^1(p-p_0)\frac{(1+\lambda)^2}{4\lambda}\frac{du}{\sqrt\lambda}
 <\frac{19}{2000}V.                                                       \tag{5}
$$
We verify this scalar inequality below. The remaining integrand in (3),
with $T^2$ factored out, is
$$
 K(x)=\frac32\int_0^1\left[
 \frac{3u-1}{2} e_u(x)-\frac{1+3u}{16u}(e_u(x)-\lambda)^2
 \right]\frac{du}{\sqrt\lambda}.
$$
It is integrable at zero since $|e_u(x)-\lambda|=O(u(1+x^2))$ there.
We obtain the stronger bound
$$
 3D>\mathbb E[T^2 K(|F|)]-\frac{19}{2000}V+\frac{27}{130}P.
$$
The global scalar minorant $K(x)>331/1000-(29/100)x$ proves (1).

## 3. Exact scalar checks

**Excess in (5).** For $u\ge1/16$, $p=p_0$. Indeed,
$(u^{-\beta/2}-1)/(1-u)$ is decreasing in $u$ by convexity of $u^{-\beta/2}$.
For $0\le\beta\le1$ one has
$(1-\beta)(4^\beta-1)\le\beta\log4$ since the power series on the left has
nonpositive coefficients after the linear term. As $\log4<45/32$, we get
$(1-\beta)(u^{-\beta/2}-1)\le (3/2)\beta(1-u)$, as required.

For $u\le1/16$ the factor $(1+\lambda)^2/(4\lambda)$ is at most $961/960$,
and $1/\sqrt\lambda<31/30$. Substitute $u=v^2$. The remaining quantity
$v(p-p_0)$ is the maximum over $\beta\in[0,1]$ of
$$
 \frac{1-\beta}{2+\beta}(v^{1-\beta}-v^3)-\frac{v-v^3}2.
$$
The script partitions $v\in[0,1/4]$ and $\beta\in[0,1]$ into 256 equal
pieces each. On each rectangle it takes the left endpoint of $\beta$ for
the prefactor, upper endpoints of $v,\beta$ for the fractional power, and
outward bounds on the remaining monomials. The corner at $v=0,\beta=1$
can use 1 as a power bound. A binary search bounds the 256th root above
with denominator $10^{12}$, and repeated multiplication rounds upward.
For each $v$ cell the largest of the bounds over $\beta$ is integrated by
multiplication by its width. This proves (5).

**Minorant for $K$.** The slope and intercept were tuned together to leave
positive slack in both the scalar minorant and the mixed cumulant test.
The checker certifies the chosen values independently of that search.
Define $H(x)=\int_0^x M(t)\,dt$ and
$J(x)=2H(x)-H(\sqrt2 x)$. Substituting $r=\sqrt{1-u}$ gives
$\int_0^1(1-e_u(x))\,dr/u=H(x)$, since differentiation at $x>0$ and
substitution $y=x/r$ give $M(x)$, and the integral tends to zero at zero
by domination (split at $u=1/2$ and use $1-e^{-v}\le v$ near $u=0$). Expanding the square in $K$ therefore gives
$$
 K(x)=\frac3{16}\left[6h(x)-4w(x)-3w(\sqrt2 x)+\frac{11}{15}-J(x)\right].
$$
Since $J''(x)=2(w(\sqrt2x)-w(x))\le0$, the tangent at $11/10$ gives
$J(x)\le 125/1000+(534/1000)x$ for $x\ge0$. The checker bounds the
intercept and slope separately.

For clarity, let $M_j(x)=\int_0^\infty s^j e^{-s^2/2-xs}\,ds$.
The degree-$k$ Taylor truncations of $e^{-xs}$ alternately bound it from
above for even $k$ and below for odd $k$. Termwise integration replaces
$s^i$ by $M_{j+i}(0)$, using $M_0(0)=\sqrt{\pi/2}$, $M_1(0)=1$ and
$M_{j+2}(0)=(j+1)M_j(0)$. The tangent uses orders 47 and 48 for $M=M_0$.
The lower bound for $K$ on $[0,5/2]$ uses order 79 for $h=M_3$ and order 80
for $w=M_1$. Square roots are bounded by integer square roots and $\pi$
by Machin's identity with alternating arctangent sums. The checker converts
the resulting polynomial minus the claimed line to Bernstein coefficients
and bisects by de Casteljau until all coefficients are positive, keeping
a common positive integer scaling. It fails if the depth limit is reached.
For $x\ge5/2$ use $h\ge0$ and $w(x)\le1/x^2$ in the displayed formula.
The lower bound minus the line is increasing there and positive at $5/2$.

The proof leaves the unrestricted sign in (3) open. Other sufficient tests use
[slow variation of the gradient energy](LOW.md), [products and perturbations](PRODUCT.md)
or a [six-vertex diagram bound](MATCHING.md).
