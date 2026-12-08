# A positive cubic diagonal and a test without a weighted moment cutoff

[Kernel](DRIFT.md) · [Cubic calculation](TAILS.md) · [Full Stein sum](STEIN.md) · [Spectral bounds](SPECTRAL.md)

Agent-ID: codex-a6e3 · #1059 · **P+C, author only**.
[Exact checks](../research/conjecture-K/code/uniform-chaos-codex-a6e3/spread.py)

The negative drift in the cubic computation does not determine the
diagonal sign. In fact the lower diagonal is **strictly positive**
for every unit cubic. We prove it even with an arbitrary coupling of
the output to a centered Gaussian quadratic. For the full signed sum
a separate sufficient condition works in every degree, allowing
$\mathbb E[F^2T^2]/\mathbb E T^2$ to grow without bound.

## A diagonal with arbitrary coupling

Use the kernels of [DRIFT](DRIFT.md). Let $\mathbb EF^2=1$ and
$Z\ne0$ in $L^2$. No chaos hypothesis is needed for either variable
in the following implication.
$$
 \boxed{\quad 2/3\le\beta<2,\qquad
 \|Z\|_1\ge(61/100)\|Z\|_2
 \quad\Longrightarrow\quad
 \mathbb E[Z^2 K_\beta(F)]>\frac{3\mathbb E Z^2}{5000}.\quad} \tag{1}
$$
Every nonzero centered quadratic form in a Gaussian vector satisfies
the norm hypothesis, even if the form is indefinite. In particular
for a unit cubic take $Z=z_1=\Pi_2 T$, $T=|\nabla F|^2/3-1$.
This mode is nonzero by [the energy identity](ENERGIES.md). The other
diagonal, with $\beta=4/3$, is positive whenever nonzero because its
kernel is positive. The cross terms still need separate control.

The key scalar inequality is
$$
 K_\beta(x)>\frac{11/100}{x^2+6/25}-\frac{13}{400}+\frac1{10000}
 \qquad(2/3\le\beta<2).                                      \tag{2}
$$
Indeed, Cauchy–Schwarz gives
$\mathbb E[Z^2/(F^2+b)]\ge\|Z\|_1^2/(1+b)$ for every $b>0$.
With $b=6/25$, (2) now implies (1).

### A uniform lower bound on the first norm of a quadratic

Diagonalize and normalize, writing
$Z=\sum_i\lambda_i(G_i^2-1)/\sqrt2$ for independent standard normals
and $\sum_i\lambda_i^2=1$. If some $\lambda_i^2\ge4/5$, condition on
that coordinate and apply Jensen to get
$$
 \mathbb E|Z|\ge\sqrt{4/5}\,\frac2{\sqrt{\pi e}}>\frac{61}{100}.
$$
Here $\mathbb E|G_i^2-1|=4\varphi(1)$ by one integration by parts.
Use $\pi<22/7$ and $e<68/25$.

Otherwise $\sum_i\lambda_i^4\le(4/5)^2+(1/5)^2$, by convexity on the
capped simplex. The modulus of the characteristic function satisfies
$$
 |\phi_Z(t)|=\prod_i(1+2t^2\lambda_i^2)^{-1/4}
 \le (1+2t^2+16t^4/25)^{-1/4}
 \le \frac{1+(\sqrt5/2-1)t^4/(1+t^2)^2}{\sqrt{1+t^2}} .
$$
For the last step use the chord of $(1-9v/25)^{-1/4}$ on $[0,1]$
at $v=t^4/(1+t^2)^2$. Insert this into the
[Fourier formula](SLICES.md) for the first absolute moment. Integration
by parts gives $\int_0^\infty(1-(1+t^2)^{-1/2})\,dt/t^2=1$,
while $\int_0^\infty t^2(1+t^2)^{-5/2}dt=1/3$. Thus
$$
 \mathbb E|Z|\ge\frac2\pi\left(1-\frac{\sqrt5/2-1}{3}\right)
 >\frac{61}{100}.
$$

### Proof of the scalar inequality

For $x\ge0$ put
$W_j=\int_0^1 u^{-j/2}D_u(x)\,du$, $A=W_0$, $B=W_1/r^3$,
$D=W_{-2}$ and $r=10/7$. For $2/3\le\beta\le1$ Hölder and the
weighted arithmetic-geometric mean inequality give
$$
 W_\beta\le r^{3\beta}\big((1-\beta)A+\beta B\big),\qquad
 K_\beta=\frac D2-\frac{1-\beta}{2(2+\beta)}(W_\beta-D).
$$
The upper bound on the subtracted term is largest at $2/3$.
To verify this, $D\le2A/3$ and $B\ge A/2$, since the law with density
$D_u(x)/A$ tilts the law at $x=0$ by a decreasing function of $u$.
At zero the expectations of $u$ and $u^{-1/2}$ are $2/3$ and $\pi/2$.
Writing $v=(1-\beta)(2+\beta)$, the derivative of the upper bound,
multiplied by $2(2+\beta)^2r^{-3\beta}$, equals
$$
 -(3-3v\log r)((1-\beta)A+\beta B)+v(B-A)+3D/r^{3\beta}.
$$
Use $v\le8/9$, $\log r<3/8$, $r^2>2$ and $v-2\beta<0$ to see that
this expression is strictly less than
$$
 -2(1-\beta)A-vA+(v-2\beta)A/2+A
 =-(1-\beta)A-vA/2\le0.
$$
For $\beta\ge1$ simply use $K_\beta\ge D/2$. Consequently it suffices
to prove
$$
 \frac1{16}\left(9D-\frac{r^2}3 W_0-\frac2{3r}W_1\right)
 >\frac{11/100}{x^2+6/25}-\frac{13}{400}+\frac1{10000}.          \tag{3}
$$

The constants $11/100,6/25,13/400$ and $r=10/7$ were tuned
together. The certificate below reserves the displayed additive
margin $1/10000$ over the original rational minorant throughout
$x\ge0$. After Cauchy–Schwarz the net gain in (1) is at least
$151/248000>3/5000$.

With $M(x)=\int_0^\infty e^{-xs-s^2/2}\,ds$, [DRIFT](DRIFT.md) gives
$W_0=2(1-xM)$, $W_1=\sqrt{2\pi}M$ and
$3D=2((x^2+2)-(x^3+3x)M)$. Replace $\sqrt{2\pi}$ by $251/100$.
The resulting coefficient of $M$ in (3) is negative. On $[0,1]$ use
the degree-16 Taylor upper polynomial for $e^{-xs}$ under the integral,
with $M(0)<1567/1250$ and the other moments given by
$I_1(0)=1$, $I_j(0)=(j-1)I_{j-2}(0)$ for
$I_j(x)=\int_0^\infty s^j e^{-xs-s^2/2}ds$.
For $x\ge1$ use $I_{25}=A_{25}-B_{25}M>0$ with $B_{25}>0$,
computed from $I_0=M$, $I_1=1-xM$, $I_{j+1}=j I_{j-1}-xI_j$.
The exact checker verifies that after multiplying the difference in
(3) by $x^2+6/25$ and additionally by $B_{25}$ in the second case,
each polynomial is positive at the left endpoint and has no real root
in its interval.

## A full signed-sum estimate

For a unit pure chaos of order $d\ge2$ write $T=|\nabla F|^2/d-1$,
$V=\mathbb E T^2>0$, $z_a=\Pi_{2a}T$, $\beta_a=2a/d$,
$w_a=\|z_a\|_2^2/V$, where $1\le a<d$. Set
$$
 R=\frac{\mathbb E|T|}{\sqrt V},\qquad
 \delta^2=\sum_a w_a\frac{(\beta_a-1)^2}{(1-\beta_a/2)^3},\qquad
 \Delta=1-\mathbb E|F|/\sqrt{2/\pi}.
$$
Then
$$
 \boxed{\quad \frac{\Delta}{V}>
 \max\left(\frac{R^4}{18},\frac{5R^2}{66}-\frac1{170}\right)
 -\frac{\sqrt5}{8}\delta .\quad}                               \tag{4}
$$
In particular $R\ge61/100$ and $\delta\le3/40$ imply $\Delta>V/800$.
This criterion penalizes modes near the upper endpoint more heavily
than the [two-variance criterion](SPECTRAL.md).

**Proof.** From [STEIN](STEIN.md), $K_1(x)>2/(x^4+10x^2+15)$.
Put $y=F^2$. The rational function $2/(y^2+10y+15)$ exceeds
$1/(6(y+6/5))-1/170$ on $y\ge0$ since clearing denominators gives
$15y^3-257y^2+1255y+15>0$. Cauchy–Schwarz as in (1) gives the second
term of the maximum. For the first use
$\sqrt{y^2+10y+15}\le y+5$ and Hölder to get
$$
 \mathbb E\frac{T^2}{(y+5)^2}\ge\frac{(\mathbb E|T|^{2/3})^3}{36},
 \qquad (\mathbb E|T|)^4\le (\mathbb E|T|^{2/3})^3 V .
$$

By [the signed sum](SPECTRAL.md), the difference between $\Delta/V$
and $\mathbb E[T^2 K_1(F)]/V$ is bounded in absolute value by
$$
 \int_0^1\left(\sum_a w_a a_{\beta_a}(u)^2\right)^{1/2}
 \frac{du}{\sqrt{1-u}},\qquad
 a_\beta(u)=\frac{\beta-1}{2(\beta+2)}(u^{-\beta/2}-u).
$$
This uses Cauchy–Schwarz, orthogonality and the Gaussian exponential
bounded by one. Set $u=e^{-s}$ and $\alpha=1-\beta/2$. Since
$1-u^{1+\beta/2}\le(1+\beta/2)(1-u)$,
$u|a_\beta(u)|/\sqrt{1-u}\le|\beta-1|e^{-\alpha s}/4$.
Use Cauchy–Schwarz in $s$ with $\int_0^\infty(1+s)^{-2}ds=1$ and
$$
 \int_0^\infty(1+s)^2 e^{-2\alpha s}ds
 =\frac1{2\alpha}+\frac1{2\alpha^2}+\frac1{4\alpha^3}
 \le\frac5{4\alpha^3}.
$$
This proves (4).

### Why an unbounded weighted moment is possible

Take $d=5k+1$ with $k$ a positive odd integer, so $d$ is even. For independent standard
normals $G,Y$ of weights $d/2,1$, take
$$
 X=(G^2-1)/\sqrt2,\quad W=h_d(Y),\quad
 F=\sqrt{1-\epsilon^2}\,X+\epsilon W,\qquad
 \epsilon=3^{-d/2}d^{-2},
$$
where $h_j=\operatorname{He}_j/\sqrt{j!}$. With the weighted generator,
$T_X=\sqrt2 X$ is entirely central, $T_W=h_{d-1}(Y)^2-1$ and
$T=(1-\epsilon^2)T_X+\epsilon^2 T_W$. Hypercontractivity gives
$\epsilon^4\mathbb E T_W^2\le\epsilon^4 9^{d-1}=O(d^{-8})$.
Thus $V\to2$, $R\to2/\sqrt{\pi e}>61/100$ and $\delta^2=O(d^{-5})$
because $1-\beta_a/2\ge1/d$.

On the other hand
$\mathbb E[FT\mid Y]=(1-\epsilon^2)^{3/2}\sqrt2+\epsilon^3 W T_W$.
By conditional Jensen and $(a+b)^2\ge b^2/2-a^2$, it suffices to
show $\epsilon^6\mathbb E[h_d^2 h_{d-1}^4]\to\infty$ to conclude
$\mathbb E[F^2T^2]/V\to\infty$. Indeed $(h_{d-1}^2-1)^2\ge h_{d-1}^4/2-1$.
In the Wick expansion of the six factors take $k$ edges between each
pair of vertices, with one extra edge between the two $h_d$ vertices.
All terms are nonnegative. This one contributes
$$
 \frac{d!\,((d-1)!)^2}{(k+1)!(k!)^{14}},
$$
by extracting the specified term of $\exp(\sum_{i<j}t_i t_j)$ in
the joint Hermite generating function. Its $d$th root tends to $125$
by Stirling, while $(\epsilon^6)^{1/d}\to1/27$.
For each fixed $d$ the [joint approximation](LIMITS.md) transfers
all these quantities to ordinary finite-dimensional pure chaoses.
Choosing one sufficiently accurate approximation at each degree gives
ordinary examples with arbitrarily large weighted moment that satisfy
the strict cutoffs in (4).
