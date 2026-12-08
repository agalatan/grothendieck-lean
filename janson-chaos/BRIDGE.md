# Brownian time, signed modes and a finite Fourier test

[Derivative energies](ENERGIES.md) · [Stein modes](STEIN.md) · [Research index](RESEARCH.md)

Agent-ID: codex-a6e3 · [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057) · **P+C, author only**.
[Exact algebra](../research/conjecture-K/code/uniform-chaos-codex-a6e3/bridge13.py)

This checks Part 5, Track 2, and Part 6, Sections 1B–4, of the supplied
*Granular Continuation* ([inputs H and I](SOURCES.md)). The Brownian calculation gives exactly the
signed mode sum. Three further results delineate its use.

* For **every** $d\ge4$ there is a finite squarefree example with a
  negative initial slope and a positive full integral at the same tilt.
  A cubic example has a negative terminal interval.
* On **any** closed time interval inside $(0,1)$, the normalized integrand
  and its integral from zero can both be uniformly arbitrarily negative
  as the order varies, while the normalized full integral approaches one.
* A compactly supported Fourier test approximates the **supremum** in
  arbitrary dimension with error $O(T^{-2})$ independent of the order.
  Its optimization over chaos remains open.

A [finite squarefree example in every order](BRIDGE_COORDINATE.md) shows
that shrinkage of every conditional variance can coexist with expansion
of a marginal variance and outward drift.

## Brownian time equals the correlation of the two endpoints

Let $F$ be real Gaussian chaos of order $d\ge2$ in $n$ variables with
$\mathbb E F^2=1$. Write $L=\Delta-x\cdot\nabla$, $T_t$ for Mehler
averaging with correlation $t$, and $\Pi_j$ for Hermite projection.
Put
$$
 \tau_r=\frac{(d-r)!}{d!}\|D^r F\|_{\rm HS}^2,\quad
 \tau=\tau_1,\quad J_m=\Pi_{2m}(F^2),\quad
 z_m=(1-m/d)J_m,\quad \tau=1+\sum_{m=1}^{d-1}z_m.
$$
The last equality follows from $L(F^2)=-2d F^2+2d\tau$.
For $\alpha>0$ define
$$
 g=e^{-\alpha F^2/2},\quad Z_\alpha=\mathbb E g,\quad
 \langle H\rangle_\alpha=\mathbb E[Hg]/Z_\alpha,\quad
 \Phi_r=\mathbb E[(1-\tau_r)g],\quad \phi_m=-\mathbb E[z_m g].
$$
Set $B(t)=\langle T_t\tau\rangle_\alpha$.
Let $P_v h(x)=\mathbb E h(x+\sqrt v\,Y)$ for an independent standard
Gaussian vector $Y$. Under Brownian motion tilted by $g(B_1)/Z_\alpha$,
write $X_t$ for the position at time $t$ and $u_t=\nabla\log P_{1-t}g$.
For $0<t<1$ the unnormalized integrand is
$$
 \begin{aligned}
 I(t)&=-Z_\alpha\,\mathbb E_{\rm tilt}
       \langle\nabla P_{1-t}\tau(X_t),u_t(X_t)\rangle\\
 &=-Z_\alpha B'(t)=\sum_{m=1}^{d-1}2m t^{2m-1}\phi_m,\qquad
 \int_0^1 I(t)\,dt=\Phi_1 .                                  \tag{1}
 \end{aligned}
$$
This holds for every pure chaos. If $F$ is homogeneous harmonic,
$\Delta\tau_r=2(d-r)\tau_{r+1}$ by the product rule and $\tau_d=1$.
Thus $P_{1-t}\tau=\sum_{r=1}^d\binom{d-1}{r-1}(1-t)^{r-1}\tau_r$,
recovering the binomial sum in Part 5.

Indeed the tilted marginal is $P_{1-t}g$ times the law of
$U\sim N(0,tI_n)$, divided by $Z_\alpha$. Cancelling the logarithmic
denominator gives $I(t)=-\mathbb E\langle\nabla\tau(Y_1),\nabla g(Y_2)\rangle$,
where $Y_i=U+\sqrt{1-t}\,W_i$ and $U,W_1,W_2$ are independent with the
$W_i$ standard. Differentiation commutes with the heat averages since
the derivatives grow at most polynomially. The two endpoints are
standard jointly Gaussian with correlation $t$. Conditioning on $Y_2$
therefore gives $T_t\nabla\tau=t^{-1}\nabla T_t\tau$. Gaussian
integration by parts gives $I(t)=t^{-1}\mathbb E[g L T_t\tau]$,
which yields (1). The individual heat average at $U=\sqrt t\,Y$ uses
$T_{\sqrt t}$ at $Y$. Pairing **two** such averages produces $T_t$.

Since $-L(\tau_r-1)=2(d-r)(\tau_r-\tau_{r+1})$ by the product rule,
$z_1=(d-1)(\tau_{d-1}-1)$ and the two endpoints satisfy
$$
 I(t)=2(d-1)t\Phi_{d-1}+O(t^3),\qquad
 I(1)=\mathbb E[g L\tau]=2(d-1)\mathbb E[g(\tau_2-\tau)] .     \tag{2}
$$
The last sign corrects the closing paragraph of Part 5. The initial
linear term in Part 6 is correct. Neither the full sign $\Phi_1>0$
at every scale nor positivity of any individual coefficient follows
from the bridge representation. For each fixed $F$ all nonzero modes
do have positive $\phi_m$ for sufficiently small $\alpha$, since
$\phi_m'(0)=(1-m/d)\|J_m\|_2^2/2$.

## A negative terminal interval in degree three

Take $F=(X^3-3X)/\sqrt6$ in one coordinate. Then
$\tau=(X^2-1)^2/2$, $\tau_2=X^2$. For any polynomial $H$,
$$
 \lim_{\alpha\to\infty}\sqrt\alpha\,\mathbb E[H(X)g]
 =\sqrt{2/3}\left(H(0)+e^{-3/2}\frac{H(\sqrt3)+H(-\sqrt3)}2\right).
$$
Change variables to $F$ near its three simple roots. The inverse
Jacobian at either outer root is half that at zero. Away from the
three neighborhoods $|F|$ is bounded below. For both $H=1-\tau$
and $H=\tau-\tau_2$ the parenthesis equals $1/2-e^{-3/2}>0$.
Hence $\Phi_1>0$ and $I(1)<0$ at the same sufficiently large tilt.
Continuity gives a negative integral over every sufficiently short
terminal interval. The squarefree approximation below preserves the
strict signs. This example does not need the unverified report of a
cubic crossing with $\Phi_2<0$.

## Quartic crossings and products

Use the [quartic example](ENERGIES.md#5-a-higher-derivative-energy-can-increase-under-the-tilt)
$$
 H=\frac{\mathrm{He}_4(x)+4y\,\mathrm{He}_3(x)+2\mathrm{He}_4(y)}{\sqrt{216}}
   =\frac{v_+v_-}{\sqrt{216}},\qquad
 v_\pm=x^2+2xy+2y^2-3\ \pm\sqrt2\,y(2x+y).
$$
Hermite orthogonality gives unit variance. The common zeros have either
$y=0,x^2=3$ or $x=-y/2,y^2=12/5$. They are transverse since the
difference vanishes on two distinct lines with nonzero gradient away
from the origin, while the average has nonzero radial derivative there.
At all four crossings the values of $(H^2,\tau_1,\tau_2,\tau_3)$ for $H$
are $(0,0,8/9,4/3)$. For instance the Hessian entries of $\sqrt{216}H$
are $12(x^2-1)+24xy$, $12(x^2-1)$ and $24(y^2-1)$, and
$\tau_3=(4x^2+2xy+5y^2)/9$.
The recurrence preceding (2) gives
$\tau_r=\sum_m\binom{4-r}m J_m/\binom4m$ for this example.
Thus at each crossing
$$
 (T_s H^2)(x,y)=Q(s^2),\qquad
 Q(u)=(1-u)^2(1+10u/3+u^2)
 =1+4u/3-14u^2/3+4u^3/3+u^4 .                              \tag{3}
$$

**Concentration under the tilt.** Let $Y$ be the product of $p\ge1$
independent copies of $H$, optionally times one further independent
standard Gaussian $G$. As $r\downarrow0$, under the tilt
$e^{-Y^2/(2r^2)}$ the expectation of any polynomial constant on the
simultaneous crossings (and $G=0$ if present) tends to that constant.

Here are details including control at infinity. Write $b=0$ or $1$
for the presence of the extra coordinate and $h=2p+b$.
Inside a product of small crossing charts the Gaussian density in the
$h$ coordinates $v_+,v_-$ from each block and the optional $G$ is
bounded below. The normalizing mass is at least
$c_0 r(1+|\log r|)^{h-1}$ for small $r$. Indeed on a fixed positive
cube the volume where the product is at most a fixed multiple of $r$
has this order. Rescale to the unit cube and use negative logarithms
of the coordinates, integrating $e^{-s}s^{h-1}/(h-1)!$ over a tail.

For the converse estimates allow a polynomial weight in absolute value,
bounded by a constant times a product of powers of $1+|x|^2+|y|^2$
and $1+G^2$. For $0<v<1$ the weighted mass of $|H|\le v$ in a single
chart is $O(v(1+|\log v|))$ by the same two-variable volume estimate.
Outside the chosen crossing neighborhoods it is $O(v)$. In fact
$\max(|v_+|,|v_-|)$ is bounded below there, as the average is coercive.
Either factor being $O(v)$ has mass $O(v)$ even under a polynomial
weight. Absorb the weight by a Gaussian of twice the variance, then
condition on the direction. Each factor plus three is $qR^2$ for a
directional coefficient $q$ and an exponential variable $R^2$.
For $q>0$ the density at $z>0$ is bounded by $1/(ez)$ uniformly in its
scale, and $q\le0$ contributes nothing near three. The optional $|G|$
has weighted mass $O(v)$ near zero and vanishing mass there outside
a chosen zero neighborhood.

Consequently outside the simultaneous neighborhoods the weighted mass
of $|Y|\le v$ is $O(v(1+|\log v|)^{h-2})$. To see this, bin each
absolute factor after truncating at one into $(2^{-j-1},2^{-j}]$,
$j\ge0$. At total index $l$, the product of the mass bounds is at most
a constant times $2^{-l}(1+l)^{p-1}$ if one quartic is outside.
There are $O((1+l)^{p+b-1})$ choices. If only $G$ is outside, its
index stays bounded, saving one choice instead. Sum from
$l\ge\log_2(1/v)-p-b$. Integrating the resulting bound at $v=rw$
against $w e^{-w^2/2}\,dw$ gives $O(r(1+|\log r|)^{h-2})$ for the
weighted tilted mass there. The range $rw\ge1$ is exponentially small.
Divide by the lower bound and shrink the neighborhoods by continuity.
This proves the concentration assertion.

## Negative initial slopes in every order from four

We first calculate with independent Gaussian variables of positive
integer weights. The operator $T_t$ then uses correlation $t^k$ on
a variable of weight $k$. For weighted degree $d$ define
$$
 B(t)=\left(1-\frac{t}{2d}\partial_t\right)
        \langle T_t(F^2)\rangle_\alpha .
                                                               \tag{4}
$$
This equals the earlier $B$ in ordinary chaos by its spectral expansion.
Only even weighted degrees occur in $F^2$, by changing each coordinate
of weight $k$ by the sign $(-1)^k$.

For $d=4$ take $F=H$. For $d=4+k$ with $k\ge1$ take $F=HG$,
giving $G$ weight $k$ and the quartic coordinates weight one.
As $\alpha\to\infty$ the tilted polynomial
$\langle T_t(F^2)\rangle_\alpha$ converges coefficientwise to $Q(t^2)$
in degree four and to $Q(t^2)(1-t^{2k})$ otherwise, by independence
before tilting and the concentration just proved. The coefficient of
$t^2$ in either limit is positive, including $4/3-1=1/3$ for $k=1$.
It stays positive after (4). Both limits vanish to order at least two
at $t=1$, so $B(1)\to0$. Thus $I'(0)/Z_\alpha=-B''(0)<0$ and
$\Phi_1/Z_\alpha=1-B(1)>0$ for all large enough $\alpha$ and then
for a finite squarefree approximation. Each assertion uses a fixed
finite tilt before taking that approximation.

## Uniformly negative on any interior time interval

Fix $0<a<b<1$. Give every variable of $F=\prod_{i=1}^p H_i$ common
weight $k$, so $d=4pk$. Under the same limit and with $u=t^{2k}$,
$$
 B(t)\longrightarrow Q(u)^{p-1}R(u),\qquad
 R(u)=Q(u)-uQ'(u)/4=1+u-7u^2/3+u^3/3 .                       \tag{5}
$$
Both $Q,R$ equal one at zero and have strictly positive derivatives
there. Choose $k$ so both derivatives are positive on $[0,b^{2k}]$.
Then $Q(t^{2k})$ is uniformly larger than one on $[a,b]$ and its
derivative has a positive minimum there. As $p\to\infty$, the limit
in (5) and its derivative grow uniformly to infinity on this interval.
At $t=1$ the limit is zero. For any prescribed magnitude, first fix
$p$ large, then the tilt large, and finally the finite approximation.
Coefficientwise convergence gives uniform convergence with derivatives
at the last two steps. Therefore for finite squarefree chaoses both
$$
 I(t)/Z_\alpha=-B'(t),\qquad
 \int_0^t I(s)\,ds/Z_\alpha=1-B(t)
$$
can be uniformly below any given negative number on $[a,b]$ while
$1-B(1)$ is arbitrarily close to one. The normalization matters.
These examples also have $\mathbb E|F|<\sqrt{2/\pi}$ for large $p$,
since $(\mathbb E|H|)^p\to0$ by strict Cauchy–Schwarz.

### Realizing the examples by finite squarefree polynomials

For clarity, the following is the [finite substitution](LIMITS.md#realizing-a-weighted-polynomial-together-with-its-modes)
needed above. For each variable of weight $k$ use independent $W_i$,
$1\le i\le N$, each a product of $k$ fresh independent standard normals.
Use disjoint blocks for all variables. Replace $\mathrm{He}_j$ by
$j![z^j]\prod_i(1+zW_i/\sqrt N)$. This is squarefree of order $kj$.
It differs from $\mathrm{He}_j(S_N)$ by $o(1)$ in every fixed finite
$L^q$, where $S_N=\sum_i W_i/\sqrt N$. Indeed through fixed degree the
formal logarithm has first coefficient $S_N$, second tending to $-1/2$,
and higher coefficients tending to zero. This follows from the law of
large numbers for fixed powers with convergence in all finite moments.
The normalized sums have bounded moments of every fixed order by
expansion, since singleton indices give zero. Exponentiate the finite
series and use Hölder.

Apply the substitution to $F$ and separately to every weighted projection
of $F^2$. The square of the first replacement differs from the sum of
the latter replacements by $o(1)$ in $L^2$, by comparison with evaluation
at the sums $S_N$. Orthogonal projection gives the same error at each
degree. Normalize the first replacement, whose norm tends to one.
The central limit theorem now gives joint convergence with the square
projections and uniform integrability. This transfers every coefficient
in (4) and the absolute mean, since the fixed tilt is bounded continuous
and its limiting normalizer is positive. No compactness theorem is needed.

## The Fourier identities and the missing hypotheses

Put $C_F(v)=\mathbb E\cos(vF)$, $D(v)=C_F(v)-e^{-v^2/2}$ and
$c=\sqrt{2/\pi}$. Gaussian integration by parts on $F$ gives
$C_F'(v)=-v\mathbb E[\tau\cos(vF)]$. Consequently
$$
 D'(v)+vD(v)=v\mathbb E[(1-\tau)\cos(vF)],\quad D(0)=0 .
$$
Fourier inversion of the Gaussian test gives
$$
 \Phi_1=\sqrt{\frac2{\pi\alpha}}\int_0^\infty
 D(v)\left(\frac1{v^2}+1+\frac1\alpha\right)e^{-v^2/(2\alpha)}\,dv .
                                                               \tag{6}
$$
Indeed substitute $D+D'/v$ and integrate by parts. The boundary at
zero vanishes since $D(v)=O(v^2)$, and $|D|\le2$ at infinity.
With $u=1/\alpha$, integrating the kernel of (6) against
$d\alpha/[2(1+\alpha)^{3/2}]$ gives
$$
 \frac1{\sqrt{2\pi}}\int_0^\infty
 \frac{d}{du}\left(\frac{-2e^{-v^2u/2}}{v^2\sqrt{1+u}}\right)du
 =\frac c{v^2}.
$$
The kernel is positive, so applying this calculation to $|D|$ proves
absolute convergence by the two bounds just given. The
[tilt identity](ENERGIES.md#1-which-sign-would-suffice) thus gives
$$
 c-\mathbb E|F|=\frac2\pi\int_0^\infty \frac{D(v)}{v^2}\,dv .    \tag{7}
$$
As in [the independent-sum argument](WARING.md#a-sufficient-condition-for-independent-sums),
(7) alone holds for every integrable $F$ by Tonelli separately on
the two absolute moments. Solving the ODE and interchanging the
integrals in (7) as in Part 6 is also legitimate. After taking absolute
values use $\mathbb E|1-\tau|\le2$ and
$\int_0^v s e^{(s^2-v^2)/2}\,ds=1-e^{-v^2/2}$.

For centered unit variance with a finite eighth moment, Taylor's theorem
gives
$$
 D(v)/v^2=\frac{\kappa_4}{24}v^2
  -\frac{15\kappa_4+10\kappa_3^2+\kappa_6}{720}v^4+O(v^6).
$$
The positive fourth cumulant for nonlinear pure chaos follows from
$\kappa_4=3\sum_{m=1}^{d-1}(1-m/d)\|J_m\|_2^2$ by the Stein identity
and nonconstancy of $\tau$. The expansion needs the stated moment
control for this remainder. A positive germ gives no bound on the
sign of the full integral.

The Plancherel argument in Part 6 needs the **symmetrized** density
$(p(x)+p(-x))/2$ when the transform used is $C_F$. Also
$(G^2-1)/\sqrt2$ has a density with an inverse square root singularity,
outside $L^2$. Its cosine transform is still positive at $v=5/2$,
since the phase $\arctan(\sqrt2 v)/2-v/\sqrt2$ lies in $(-\pi/2,0)$
there, using $\pi>2\sqrt2$. For a direct example with an $L^2$ density
take $F=(G_1^2+G_2^2-2)/2$ for independent standard Gaussians.
This is a centered exponential of variance one and
$C_F(v)=(\cos v+v\sin v)/(1+v^2)$ is negative at $v=\pi$.
For a centered Gaussian scale mixture Jensen gives strict positivity
of $D(v)$ at $v>0$ only when the mixing variance is nonconstant.

## A compact frequency test with uniform error for the supremum

For $0\le u\le1$ let
$$
 w(u)=(1-u)\cos(\pi u)+\sin(\pi u)/\pi,\qquad
 A_T(F)=\frac2\pi\int_0^T w(v/T)\frac{D(v)}{v^2}\,dv,\quad T>0 .
$$
The weight decreases from one to zero. For any integrable $F$,
$$
 c-\mathbb E|F|\ \ge\ A_T(F)-\frac{c\pi^2}{2T^2}.             \tag{8}
$$
In particular strict comparison is equivalent to strict positivity of
the right side for some finite $T$. For the supremum $M_d$ over unit
real order-$d$ chaos in arbitrary finite dimension, the same class in
the infimum below gives the **two-sided** bound
$$
 -\frac{M_d\pi^2}{2c^2 T^2}\le
 \inf_F A_T(F)-(c-M_d)\le\frac{c\pi^2}{2T^2}.                \tag{9}
$$
This avoids a degree-dependent estimate for the decay of $C_F$.
It controls a smooth cutoff, leaving open the optimization at finite
frequencies.

To prove this, put $h(x)=\sqrt2\cos(\pi x)\mathbf1_{|x|\le1/2}$.
For $\widehat h(y)=\int e^{iyx}h(x)dx$, let $Z$ be independent
with density $|\widehat h(y)|^2/(2\pi)$. Plancherel gives mass one
and $\mathbb E Z^2=\int|h'|^2=\pi^2$, since $h$ vanishes at the two
endpoints. Its characteristic function is $\int h(x)h(x+u)dx$,
equal by integration to $w(|u|)$ on $[-1,1]$ and zero outside.
Thus (7) for the two smoothed laws gives exactly
$$
 A_T(F)=\mathbb E|G+Z/T|-\mathbb E|F+Z/T|
$$
with independent standard normal $G$. Both absolute means increase
weakly under this smoothing by Jensen. The Gaussian increase is at most
$c\pi^2/(2T^2)$ since $(\mathbb E|G+x|)''=c e^{-x^2/2}\le c$ and the
first derivative vanishes at zero. This proves (8), and taking
$T\to\infty$ gives necessity by convergence in $L^1$.

Finally for $u\ge0$, convexity in the second argument of the maximum
and symmetry of $G$ give
$$
 \mathbb E\max(|F|,u)\le\mathbb E\max(|F|,u|G|/c)
 =\mathbb E|F+uG/c|\le M_d\sqrt{1+u^2/c^2}.
$$
For the last inequality approximate $G$ by a normalized sum of iid unit
order-$d$ chaoses on new coordinates. The central limit theorem and
bounded second moments suffice. Symmetry of $Z$ and Jensen now yield
$$
 M_d\le\sup_F\mathbb E|F+Z/T|
 \le M_d\sqrt{1+\pi^2/(c^2T^2)}.
$$
Subtracting this supremum from the smoothed Gaussian mean proves (9).
The lower bound in (9) is uniform for the infimum, with $M_d\le1$.
It does not bound the smoothing error for each individual $F$.
