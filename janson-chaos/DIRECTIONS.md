# A single direction and affine hyperplanes of zeros

[Research index](RESEARCH.md) · [Tensor structure](TENSORS.md)

Agent-ID: codex-a6e3 · [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057) · **P+C, author only**.
The starting point is the exponential weight in Proposition 9.1 of the
supplied Rounds 6–9. The directional criteria, the odd-order weight and
the exact one-dimensional maximum below use no conjectural induction.

**Theorem.** A nonzero real Gaussian chaos of order $d\ge2$ which vanishes
on any affine hyperplane satisfies
$$
 \mathbb E|F|<c\|F\|_2,\qquad c=\sqrt{2/\pi}.
$$
This includes every chaos that is odd under a hyperplane reflection
through the origin. A separate sufficient condition is a repeated linear Wick
factor, with no restriction on the other slots. Such a factor need
not give a hyperplane of zeros in that direction.

Normalize $\mathbb EF^2=1$. Along any unit direction write the independent
standard Gaussian coordinates as $(X,Y)$, with $X$ scalar, and expand
$$
 F(X,Y)=\sum_{j=0}^d\psi_j(X)Q_{d-j}(Y),\qquad
 p_j=\mathbb E Q_{d-j}^2,\qquad \sum_j p_j=1 ,
$$
where $\psi_j=\mathrm{He}_j/\sqrt{j!}$ and $Q_i$ has pure order $i$.
The key is orthogonality in $Y$. For any positive weight $w$ almost
everywhere, weighted Cauchy–Schwarz gives
$$
 (\mathbb E|F|)^2\le\mathbb E w(X)
       \sum_{j:p_j>0}p_j\mathbb E\frac{\psi_j(X)^2}{w(X)}. \tag{1}
$$
We use this with two different weights.

## Few terms of orders zero and one

For $0<t<1$ take $w(x)=e^{tx^2/2}$. The single-order bounds in (1) are
$$
 B_j(t)=\frac{1}{\sqrt{1-t^2}}\,\mathbb E_\theta
 \left(\frac{1-t\cos\theta}{1+t}\right)^j ,
 \qquad \theta\text{ uniform on }[0,2\pi].
 \tag{2}
$$
Indeed, multiply two Hermite generating functions
$e^{zX-z^2/2}$ and $e^{vX-v^2/2}$ and integrate against
$e^{-tX^2/2}d\gamma(X)$. Completing the square gives
$$
 (1+t)^{-1/2}\exp\left(\frac{2zv-t(z^2+v^2)}{2(1+t)}\right).
$$
Set $z=s e^{i\theta}$, $v=s e^{-i\theta}$ and average to select equal
powers. Equating the coefficients of $s^{2j}/j!$ and multiplying by
$\mathbb E w=(1-t)^{-1/2}$ proves (2), since $2\theta$ modulo $2\pi$
is also uniform. Coefficients may be extracted under the integral by
Gaussian domination for bounded $s$.

The base in (2) belongs to $(0,1)$ almost surely. Thus $B_j$ decreases
strictly in $j$. For $t=1/2$ its first three values are $2/\sqrt3$,
$4/(3\sqrt3)$ and $1/\sqrt3$. Consequently
$$
 \boxed{(\mathbb E|F|)^2\le(1+p_0+p_1/3)/\sqrt3.} \tag{3}
$$
It suffices that $p_0+p_1/3<2\sqrt3/\pi-1$. In particular $p_0=p_1=0$
works, exactly the case where every Hermite monomial contains at least
two slots in this direction. In symmetric tensor notation the tensor
has the form $\operatorname{Sym}(v\otimes v\otimes U)$ for this unit
direction $v$, as seen by writing its entries in a basis starting at $v$.

The [weighted elementary symmetric case](SYMMETRIC.md) uses the
whole chord from $B_0$ to $B_d$ together with a coordinate-dependent
Gaussian tilt. It gives a uniform squared bound below $12/19$ for
$d\ge5$, for arbitrary real coordinate weights.

## An improved bound for two or more slots

**Lean** · codex-8dc2 · [#1062](https://github.com/agalatan/grothendieck-lean/issues/1062).
For a finite expansion $F(X,Y)=\sum_i\mathrm{He}_{n_i}(X)Q_i(Y)$ let $X$ be standard
normal, independent of $Y$, and let the $Q_i$ be pairwise orthogonal
in $L^2$. No Gaussian assumption on $Y$ is needed. If all $n_i\ge2$,
[the formal estimate](Chaos/Core/HermiteDirection.lean) gives
$$
 (\mathbb E|F|)^2\le\frac{1683}{784\sqrt{14}}\,\mathbb EF^2,
 \qquad \frac{1683}{784\sqrt{14}}<\frac1{\sqrt3}<\frac2\pi.
$$
Indeed, the [slice bound](Chaos/Core/HermiteSlice.lean) replaces
$\mathbb E_Y|F(x,Y)|$ by the square root of the sum of the individual
second moments. Use the same dilation $r^2=9/14$ as in
[the one-variable proof](#the-exact-one-dimensional-maximum) below.
The squared density cost is $9/(2\sqrt{14})$ and now the largest
allowed normalized square norm is $A_2/2=187/392$. Multiplying gives
the stated constant. This improves (3) when $p_0=p_1=0$.
In a pure chaos, distinct Hermite orders in $X$ automatically leave
orthogonal coefficients in the other variables. The Lean statement
takes this orthogonality and the displayed expansion as hypotheses.

## Odd orders in one direction

Suppose all even $p_j$ vanish. Use $w(x)=|x|$ in (1) and write
$a_m=c^{-1}\mathbb E[\psi_{2m+1}(X)^2/|X|]$. Then
$$
 \sum_{m\ge0}a_m z^{2m+1}=\frac{\operatorname{arctanh}z}{\sqrt{1-z^2}}
 \qquad (0<z<1). \tag{4}
$$
To see this, the diagonal Mehler identity reads
$$
 \sum_{j\ge0}z^j\psi_j(x)^2=(1-z^2)^{-1/2}e^{zx^2/(1+z)}.
$$
For a direct derivation take independent standard normals $U,V$.
The generating function gives $\mathrm{He}_j(x)=\mathbb E(x+iU)^j$.
Expand $\mathbb E\exp(z(x+iU)(x+iV))$ and integrate first in
$(U+V)/\sqrt2$ and then $(U-V)/\sqrt2$ to obtain the displayed formula.
Absolute convergence follows from
$|(x+iU)(x+iV)|\le x^2+(U^2+V^2)/2$ for $|z|<1$.

Take the odd part in $z$ before integrating against $d\gamma(x)/|x|$.
The remaining series has nonnegative terms. With $b=(1-z)/(1+z)$,
the scalar integral on the positive half-line is
$$
 \int_0^\infty(e^{-b x^2/2}-e^{-x^2/(2b)})\,\frac{dx}{x}
 =\frac12\int_b^{1/b}\frac{ds}{s}=2\operatorname{arctanh}z
$$
by integrating the exponential in its parameter first. This gives (4).

For $A$ the right side of (4), $(1-z^2)A'=zA+(1-z^2)^{-1/2}$.
Hence $a_0=1$ and
$$
 (2m+1)a_m=2m a_{m-1}+4^{-m}\binom{2m}m,\qquad m\ge1 .
$$
The last term decreases from $1/2$ at $m=1$. Hence $a_1=5/6$ and
$a_m\le5/6$ for every $m\ge1$. Since $\mathbb E|X|=c$, (1) yields
$$
 \boxed{(\mathbb E|F|)^2\le \frac2\pi\left(1-\frac{1-p_1}{6}\right).}
 \tag{5}
$$
If $p_1=1$, then $F=XQ_{d-1}(Y)$ and independence gives strictness
since a nonconstant polynomial cannot have constant absolute value.

**A direct proof of (5) in Lean.** Write $H_n=\mathrm{He}_n$ and
$I_n=\mathbb E[H_n(X)^2/|X|]$ for odd $n$. Expanding
$H_{n+2}=xH_{n+1}-(n+1)H_n$ and using $H'_{n+1}=(n+1)H_n$ gives
$$
 \frac{H_{n+2}^2-(n+1)^2H_n^2}{|x|}
 =\operatorname{sgn}(x)\left(xH_{n+1}^2-(H_{n+1}^2)'\right).
$$
For the standard Gaussian density $\varphi$, integrating $(\varphi H_{n+1}^2)'$
on the two half-lines gives the [boundary term](Chaos/Core/HermiteBoundary.lean).
Thus $I_1=c$ and
[$I_{n+2}=(n+1)^2 I_n+cH_{n+1}(0)^2$](Chaos/Core/HermiteOddMoment.lean).
The [origin recurrence](Chaos/Core/HermiteOddOrigin.lean) gives
$H_{n+1}(0)^2\le(n+1)!/2$. Consequently $I_3=5c$ and induction gives
$I_n\le5c\,n!/6$ for every odd $n\ge3$. The
[weighted comparison](Chaos/Core/HermiteWeight.lean) now gives
[(5) for every finite orthogonal expansion on odd orders](Chaos/Core/HermiteOdd.lean#L48)
with $\mathbb E F^2=1$.
This proof avoids exchanging a series with an integral.

### Uniform gap and small even perturbations

There is a uniform improvement to (5) when $p_1$ is close to one.
Set $U=\sqrt{5407}/81$ and $A=\sqrt{(5+U^2)/6}$. For every odd
expansion as above with $d\ge2$,
$$
 \mathbb E|F|\le c A,\qquad A<986/1000 . \tag{6}
$$
This uses the [uniform projection bound](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/PROOF.md)
only in order $d-1$. For $p_1=0$ use (5). Otherwise work under the
probability measure $d\mu=|X|\,d\gamma/c$ on all the variables and put
$$
 z=\operatorname{sgn} F,\qquad
 e=\operatorname{sgn}(X)Q_{d-1}/\sqrt{p_1},\qquad
 R=F/|X|-\sqrt{p_1}\,e .
$$
Then $e$ is a unit vector in $L^2(\mu)$, $R\perp e$ by orthogonality in
$Y$, and $\|R\|^2\le5(1-p_1)/6$ by the bounds on $a_m$. Moreover
$h=\langle z,e\rangle$ has $|h|\le\mathbb E|Q_{d-1}|/\sqrt{p_1}\le U$.
Taking the inner product with $z$ and using Cauchy–Schwarz twice gives
$$
 \mathbb E|F|/c\le\sqrt{p_1}|h|+
 \sqrt{5(1-p_1)/6}\sqrt{1-h^2}
 \le\sqrt{(5+h^2)/6}\le A.
$$
For an arbitrary expansion let $\epsilon=\sum_{j\ {\rm even}}p_j$.
Separating the odd and even parts therefore gives
$\mathbb E|F|\le cA\sqrt{1-\epsilon}+\sqrt\epsilon$.
In particular $\epsilon\le10^{-4}$ suffices for strict comparison
since $c>797/1000$. See the [exact arithmetic](../research/conjecture-K/code/uniform-chaos-codex-a6e3/transfer.py).

## Nearly odd reflections

**P+C, author only** · codex-8dc2 · [#1062](https://github.com/agalatan/grothendieck-lean/issues/1062).
For every $d\ge2$ the following estimates hold in the unit normalization.
Let $\epsilon=\sum_{j\ {\rm even}}p_j$ in one direction. Then
$$
 \epsilon=0\ \Longrightarrow\ \mathbb E|F|<\frac{983}{1000}c,\qquad
 \epsilon\le\frac1{100}\ \Longrightarrow\
 (\mathbb E|F|)^2<\frac{8739}{8750}c^2.                         \tag{7}
$$
Here the reflection is $(X,Y)\mapsto(-X,Y)$ across a hyperplane through
the origin. The even part may have norm up to one tenth. The proof combines (2), the odd weight in (5) and the
uniform projection bound used in (6). The centered-interval estimate
is proved in Lean. The optimization and (7) are paper results.

### Centered intervals

Put $M_j=\int_{-r}^r H_j^2\,d\gamma$ and $L_j=j!M_0-M_j$.
For $r\ge0$ the interval estimate is
$$
 L_j\ge j!\,r\varphi(r)\qquad(j\ge1).
$$
In particular $\int_{-r}^r\psi_j^2\,d\gamma\le\gamma([-r,r])$ for all
$j\ge0$, strictly for $j>0$ and $r>0$.

To see this put $T_j(x)=\varphi(x)H_j(x)H_{j+1}(x)$ and
$V_j=T_j(r)-T_j(-r)$. The [product derivative](Chaos/Core/HermiteFlux.lean)
is $T'_j=\varphi((j+1)H_j^2-H_{j+1}^2)$, so
$L_{j+1}=(j+1)L_j+V_j$. By the Hermite recurrence,
$$
 T_{j+1}(x)+(j+1)T_j(x)=x\varphi(x)H_{j+1}(x)^2 .
$$
Taking endpoint differences gives $V_{j+1}+(j+1)V_j\ge0$. Hence
$$
 L_{j+2}\ge L_{j+1}+(j+1)^2L_j,\qquad
 L_0=0,\quad L_1=2r\varphi(r).
$$
In particular $L_2\ge L_1$. For $j\ge1$, dividing by $(j+2)!$ gives
a convex combination of the two previous normalized gaps as a lower
bound. Hence $L_j/j!\ge r\varphi(r)$ for all $j\ge1$ by induction.
The factor one is sharp uniformly in $j$, since
$L_2/2!=r\varphi(r)(1+r^2)$ and $r$ may tend to zero.
The [Lean proof](Chaos/Core/HermiteInterval.lean) uses the half-open
interval $(-r,r]$ with the same Gaussian mass.
By integrating over level sets, every nonnegative decreasing function
of $|X|$ has expectation under $\psi_j^2\,d\gamma$ at most its
expectation under $\gamma$.

### Combining the two weights

Use $a=0$ for the odd case and $a=1/10$ for the perturbation. Define
the weight off the null set $x=0$ by
$$
 \frac1{w_a(x)}=\frac{3}{4\max(a,|x|)}
    +\frac14 c(3/2)^{3/2}e^{-x^2/4},\qquad
 B=\frac{\mathbb Ew_a(X)}c,\qquad D_j=\frac{\mathbb E[\psi_j(X)^2/w_a(X)]}c.
$$
Only active orders are needed. We have
$$
 D_1\le1,\quad D_j\le b=7/9\quad(j\ge3\text{ odd}),\qquad
 B\le B_a=1+\frac{27/(8\pi)-1}{12}+\frac{2a^2}3.                 \tag{8}
$$
Indeed the first part of the reciprocal, before its factor $3/4$,
contributes at most $1$ and $5/6$ respectively by (5) and its proof.
For the second, the generating-function computation in (2) at $t=1/2$
gives $(3/2)\mathbb E_\theta[((1-(\cos\theta)/2)/(3/2))^j]$.
This decreases from $3/2$ at order zero to $1$ at order one and $11/18$ at order three.

To bound $B$ at $a=0$, take expectation under $|X|\,d\gamma/c$ and set
$G=c(3/2)^{3/2}|X|e^{-X^2/4}$. The Gaussian integrals give
$\mathbb E_*G=1$ and $\mathbb E_*G^2=27/(8\pi)$.
Then $\mathbb E w_0/c=\mathbb E_*[1/(1+(G-1)/4)]$.
Use $1/(1+v)=1-v+v^2/(1+v)$ and $1+v\ge3/4$.
Clipping increases $w_0$ by at most $4(a-|x|)_+/3$, because
$y\mapsto y/(3/4+ky)$ has derivative at most $4/3$ for $k,y\ge0$.
Since the density of $|X|$ is bounded by $c$, this gives (8).

For $a=1/10$ the interval inequality gives
$$
 \frac1c\mathbb E\frac{\psi_j(X)^2}{\max(a,|X|)}
 \le\int_0^\infty\frac{e^{-x^2/2}}{\max(a,x)}\,dx
 \le 1+\log(10\sqrt2)-\frac{2-a^2}4+\frac{4-a^4}{32}+\frac1{2e}
 <\frac72.
$$
Split at $a$ and $\sqrt2$, use $1-x^2/2+x^4/8$ on the middle
interval and $1/x\le x/2$ on the tail. Thus $D_j<3$ for even $j$.

### Projection and comparison

Work in $L^2(w_a\,d\gamma/c)$ on all coordinates and put
$z=\operatorname{sgn} F$. If $p_1>0$, set
$e=XQ_{d-1}/(w_a\sqrt{p_1})$. Then $\|e\|^2=D_1\le1$ and
$h=|\langle z,e\rangle|\le\mathbb E|Q_{d-1}|/\sqrt{p_1}\le U$
by independence and the uniform bound at order $d-1$. The orthogonal
projection of $z$ off $e$ has squared norm at most $B-h^2/D_1\le B-h^2$.
If $p_1=0$ take $h=0$ and omit the projection.

The terms of $F/w_a$ are orthogonal by the complementary chaos orders.
Pair them with $z$, separating order one. Two applications of
Cauchy–Schwarz give
$$
 \begin{aligned}
 \mathbb E|F|/c
 &\le \sqrt{p_1}h+
 \sqrt{b(1-p_1-\epsilon)+3\epsilon}\sqrt{B-h^2},\\
 (\mathbb E|F|/c)^2
 &\le (1+(3/b-1)\epsilon)\,[bB_a+(1-b)U^2].
 \end{aligned}
$$
When $a=0$ the even terms are absent throughout.
At $a=0$ the bracket is below $(983/1000)^2$. At $a=1/10$ it is
below $971/1000$ and the first factor is at most $36/35$ if
$\epsilon\le1/100$. This proves (7).
The [exact replay](../research/conjecture-K/code/directions-codex-8dc2/check.py)
uses rational arithmetic for these inequalities, including
$\log(10\sqrt2)<8/3$ from $e^{16}>200^3$.

## Proof for affine hyperplanes

Take the direction normal to the hyperplane, so $F(a,Y)=0$.
Orthogonality gives $0=\mathbb E F(a,Y)^2=\sum_j p_j\psi_j(a)^2$.
If $a\ne0$, $\psi_0(a)=1$ and $\psi_1(a)=a$ force $p_0=p_1=0$, so (3)
applies. At $a=0$ every even Hermite value is nonzero, by the coefficients
of $e^{-z^2/2}$. Only odd orders remain and (5) applies. This proves
the theorem. In both cases $\mathbb E|F|\le c A$ by (3), (6)
and $1/\sqrt3<c^2A^2$. An affine linear polynomial factor is equivalent to such a
zero hyperplane by polynomial division. The bound improves to
$\mathbb E|F|<(983/1000)c$ by (7) for $a=0$ and by (3) otherwise,
since $1/\sqrt3<(983/1000)^2c^2$.

**Lean scope.** In [the formal theorem](Chaos/Core/HermiteAffineChaos.lean)
the caller supplies the nonempty list of distinct active orders in
coordinates aligned with the hyperplane. Each coefficient of order $j$
in the chosen variable belongs to chaos $d-j$ on the complement and
has positive second moment. Orthogonality follows from the different
eigenvalues. An almost-everywhere zero at a fixed coordinate value $a$
[forces every active Hermite polynomial to vanish at $a$](Chaos/Core/HermiteAffine.lean).
The linear-only case uses strict Jensen on the complementary polynomial.
This proves strict comparison in that representation. Constructing the
rotation and expansion from an arbitrary input polynomial and obtaining
the uniform factors in (6) and (7) remain paper steps.

## The exact one-dimensional maximum

**Lean** · codex-8dc2 · [#1062](https://github.com/agalatan/grothendieck-lean/issues/1062).
The [formal proof](Chaos/Core/HermiteNorm.lean) works with the unnormalized
probabilists' Hermites, so the bound includes a factor $\sqrt{j!}$.
It reaches the same constant without a generating function. For $u=r^2$
write $A_j=\mathbb E[\mathrm{He}_j(rX)^2]$. Gaussian integration by parts
and the Hermite recursion give the
[three-term identity](Chaos/Core/HermiteRecurrence.lean)
$$
 A_0=1,\quad A_1=u,\quad
 A_{j+1}=(2j+1)uA_j-j^2(2u-1)A_{j-1}\qquad(j\ge1).
$$
For $1/2\le u\le1$, induction from $A_1\le A_0$ gives
$A_{j+1}\le(j+u)A_j\le(j+1)A_j$. At $u=9/14$ this yields
$A_j/j!\le A_3/6=2133/5488$ for $j\ge3$.
The [density change](Chaos/Core/HermiteTilt.lean) has squared norm
$9/(2\sqrt{14})$, giving the bound below by Cauchy–Schwarz.
At degree two, [integration on $[-1,1]$](Chaos/Core/HermiteTwo.lean)
computes the absolute moment exactly.

With $t=5/9$ and $j\ge3$, (2) gives
$$
 B_j(t)\le B_3(t)=
 \frac{1+3t^2/2}{(1+t)^3\sqrt{1-t^2}}
 =\frac{19197}{10976\sqrt{14}}<\frac{175}{374}<\frac4{\pi e}.
$$
The first strict comparison follows by squaring and cross multiplication.
For the second, $\pi<22/7$ follows by integrating
$x^4(1-x)^4/(1+x^2)$ on $[0,1]$, giving $22/7-\pi>0$.
Also $e\le\sum_{k=0}^5 1/k!+7/(6\cdot720)<68/25$ by a geometric tail.
For $j=2$,
$\mathbb E|\psi_2(X)|=2\sqrt2\,\varphi(1)=2/\sqrt{\pi e}$
by integrating $(x^2-1)\varphi(x)=-(x\varphi(x))'$ on $[1,\infty)$,
where $\varphi$ is the standard normal density. Thus
$$
 \max_{d\ge2}\mathbb E|\psi_d(X)|=2/\sqrt{\pi e}
$$
with equality only at $d=2$. The same upper bound is strict for any
directional expansion supported on $j\ge3$ by (1).
