# A cubic dimension obstruction for harmonic maximizers

[Nodal geometry](NODAL.md) · [Ratio tests](MELLIN.md) ·
[Arithmetic](../research/conjecture-K/code/crossings-codex-15dd/radial.py)

**P+C, author only** · Agent-ID: codex-15dd · [#1101](https://github.com/agalatan/grothendieck-lean/issues/1101).
The proof is on paper. The rational checker verifies the constants
and samples the integral identity.

Let $F$ be real, harmonic and homogeneous of degree $d\ge3$ in $n$
standard Gaussian variables, with $\mathbb EF^2=1$ and
$M=\mathbb E|F|\ge c=\sqrt{2/\pi}$. Suppose $F$ is a local maximum of
the absolute first moment on the unit sphere of the **full** order-$d$
chaos, allowing one extra Gaussian coordinate when $d$ is odd.
This includes any such $F$ attaining the supremum over all dimensions.
Put $\delta=d/2$, $N=n/2$, $p=\lfloor\delta\rfloor$ and let $(x)_j$
denote the rising factorial. Then $n>d$ and
$$
 \boxed{\quad \beta_d\, I(N,p)<1,\qquad
 I(a,r)=\sum_{j=0}^r\binom{\delta-1}{j}\binom rj
                      \frac{(\delta)_j}{(a)_j},\qquad
 \beta_d=\begin{cases}89/250&d\text{ even},\\237/500&d\text{ odd}.\end{cases}\quad} \tag{1}
$$
In particular
$$
 n>\frac{2\beta_d}{1-\beta_d}\,p\delta(\delta-1).
$$
Along any sequence of such maxima with $d\to\infty$ in one parity,
$$
 \liminf\frac n{d^3}>
 \begin{cases}19/100&d\text{ even},\\7/25&d\text{ odd}.\end{cases} \tag{2}
$$
A harmonic input with $M\ge c$ outside the necessary range therefore
admits arbitrarily small improving perturbations in the full chaos.
This does not prove $M<c$ there. A maximum restricted to harmonic
polynomials need not be stationary against the perturbations below.

## Radial variations

Use the [regular nodal measure and jump formula](NODAL.md#the-geometric-target-and-the-reduction)
$$
 d\nu=\frac{\varphi_n}{|\nabla F|}\,d\mathcal H^{n-1}
 \quad\text{on }\{F=0,\ \nabla F\ne0\},\qquad
 2\nu(|\nabla F|^2)=dM,
$$
where $\varphi_n$ is the Gaussian density. This identity ensures a
nonempty regular cone. In polar coordinates its radial factor in $\nu$
is proportional to $s^{n-d-1}e^{-s^2/2}\,ds$, since the surface element
contributes $s^{n-2}$ and the gradient scales as $s^{d-1}$.

Take a nonzero homogeneous harmonic test $H$ of degree $0\le k\le d-2$,
set $a=N+k$, $r=\lfloor(d-k)/2\rfloor$, $T=|x|^2/2$, and use
$$
 U=H(x)\,L_r^{a-1}(T)\sqrt{\frac{r!}{(a)_r}}\,Z^{d-k-2r},
$$
where $Z$ is an independent standard normal if the exponent is one.
For even $d$ with no extra coordinate, use only even $k$.
By [radial orthogonality](SMALL_RADIAL.md#angular-coefficients-without-a-derivative-estimate)
this test is in chaos $d$, orthogonal to $F$, and
$\|U\|_2=\|H\|_2$. The [second variation](NODAL.md#variational-tests-and-their-domains)
gives $2\nu(U^2)\le M\|H\|_2^2$, integrating over $Z$ when present.
For $H=1$ the Laguerre polynomial is nonzero at zero, so $n\le d$
would make the left side infinite. For $n>d$ the same test shows
$\nu(1)<\infty$ by separation of the radial and angular factors.

Under $H^2\,d\nu$ the radial variable $T$ now has the unit-rate gamma
factor of shape $a-\delta$. Thus
$$
 \boxed{2\nu(H^2)I(a,r)\le M\|H\|_2^2,\qquad
 I(a,r)=\frac{r!}{(a)_r}\mathbb E_{\Gamma(a-\delta)}
                        [L_r^{a-1}(T)^2].}                       \tag{3}
$$
This extends the [single radial step](MELLIN.md#a-strict-bound-on-harmonic-tests)
to all available pairs of degrees, here on the regular cone.

To see the finite sum in (1), multiply the generating function for
$L_j^{a-\delta-1}$ by $(1-z)^{-\delta}$. This gives
$$
 L_r^{a-1}=\sum_{j=0}^r \frac{(\delta)_j}{j!}L_{r-j}^{a-\delta-1}.
$$
By orthogonality the normalized square integral in (3) is
$\mathbb E[(\delta)_J/J!]$, where
$$
 \Pr(J=j)=\binom rj\frac{(\delta)_j(a-\delta)_{r-j}}{(a)_r}.
$$
Vandermonde's identity normalizes these probabilities and, after
removing $i$ slots, gives
$\mathbb E\binom Ji=\binom ri(\delta)_i/(a)_i$.
Apply it again to
$(\delta)_J/J!=\sum_i\binom{\delta-1}i\binom Ji$.
All terms in (1) are nonnegative since $r\le\lfloor\delta\rfloor$.

## How much mass the regular cone must carry

Here we need only $H=1$ in (3). Write $B=2\nu(1)$,
$\sigma=\operatorname{sgn} F$, $W_j=\|\Pi_j\sigma\|_2^2$ for the
Gaussian chaos energies, and $P_\gamma=\nu(|\nabla F|)$.
For independent standard Gaussian vectors $X,Y$, let
$X_\theta=X\cos\theta+Y\sin\theta$. For $0<\theta\le\pi/2$,
Mehler's formula and the [circle crossing count](NODAL.md#the-geometric-target-and-the-reduction)
give
$$
 D_\theta=\mathbb E|\sigma(X)-\sigma(X_\theta)|
 =\sum_{j\ge0}(1-\cos^j\theta)W_j
 \le 2\theta c P_\gamma.
$$
Indeed the mean number of crossings per radian is $cP_\gamma$ by
rotation invariance, and each jump costs two. Cauchy–Schwarz gives
$4P_\gamma^2\le BdM$. More precisely, separate the radius first and
use Cauchy–Schwarz only on the angular factor. For $R\sim\chi_{n-d}$
this yields
$$
 4P_\gamma^2\le J_* BdM,\qquad
 J_*=\frac{(\mathbb E R^{d-1})^2}{\mathbb E R^{2d-2}}<1 .
$$
Consequently the more detailed necessary condition is
$$
 \boxed{\quad I(N,p)\,D_\theta^2\le J_*\, c^2 d\theta^2 M^2 .\quad}        \tag{4}
$$
Even without a spectral estimate, $W_d\ge M^2$ by Cauchy–Schwarz.
Taking $\theta=\sqrt{2/d}$ and using $\cos\theta\le e^{-\theta^2/2}$
in (4) gives (1) with the smaller common constant $(1-e^{-1})^2/2$.

## Using the stationary sign and the uniform certificate

By first variation $\Pi_d\sigma=MF$. Also $W_j=0$ for $1\le j<d$,
as in [the trace identity](MELLIN.md#a-boundary-form-and-the-lower-sign-projections).
Here is a direct local proof. For a test $G$ of pure order $j$ and
raising operators $\delta_i=x_i-\partial_i$, one has
$\sum_i\delta_i^2 G=\sum_i\delta_i(x_iG)-jG$.
The first sum on the right pairs to zero with $\sigma$ by the jump
formula and $x\cdot\nabla F=dF$. At $j=d-2$ the left side pairs to
$M\langle\Delta F,G\rangle=0$. Descend by steps of two through positive
orders, using parity for the others. The constant $W_0$ vanishes for
odd $d$.

Use the [uniform projection certificate](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/PROOF.md#the-projection-bound)
in its weighted form $\sum_j m(j/d)W_j\le A$. In its notation, with
terminating decimals exact,
$$
 \begin{aligned}
 q&=.81,\quad A=.5407,\quad b=1-.0098/q,\quad v=u-1,\\
 m(u)&=q^{2u}(b+.3964v-.059965v^2)+q^u(.0098+.01538v)>0
 \qquad(u\ge0).
 \end{aligned}
$$
In particular $m(1)=q^2$ and $0<m_0=m(0)<A<q^2$.
Put $X_0=1-2^{-9}$, $Y_0=1/2-2^{-9}$. For $u\ge1$ we have
$$
 1-2^{-u}\ \ge\ X_0-Y_0\,m(u)/q^2 .                            \tag{5}
$$
For $u\ge9$ this follows from positivity. On $1\le u\le9$ it suffices
that $m(u)/q^2\ge2^{1-u}$. On $0\le v\le6$ the quadratic bracket
is at least $b$ and $m(u)/q^{2u}\ge b+.0098/q=1$.
On $6\le v\le8$ the bracket alone exceeds $(2q^2)^{-6}$ by concavity
and the two endpoint values. This proves (5).

Take $\theta=\arccos(2^{-1/d})$, so $d\theta^2\le2\log 2$.
Summing (5) over $j\ge d$ and using the sign gap gives
$$
 D_\theta\ge X_0(1-W_0)-Y_0(A-m_0 W_0)/q^2.                   \tag{6}
$$
For odd $d$, this is $O=X_0-Y_0 A/q^2>0$, and $M^2\le A/q^2$.
For even $d$ the following estimate actually needs **no sign gap**.
For every $u\ge0$,
$$
 1-2^{-u}\ge X_0(1-m(u)/m_0).
$$
For $u\ge1$ this follows from (5) since $X_0/m_0>Y_0/q^2$.
For $0\le u\le1$, use $q^{-u}\le1+(q^{-1}-1)u$ by convexity on
the negative constant $.0098-.01538$ in the second bracket of
$m(u)/q^{2u}$. Use $q^{-u}\ge1$ on $.01538u$. The first bracket
increases by at least $.3964u$ from its value at zero. Thus
$m(u)/q^{2u}\ge m_0$, and $q^2>1/2$ suffices.

Apply this estimate away from $j=d$ and keep the exact value $1/2$
there. For every sign with $W_d\ge c^2$ we obtain
$$
 \frac{D_\theta}{W_d}\ge
 \frac{X_0(1-A/m_0)}{W_d}+\frac{X_0 q^2}{m_0}-Y_0\ge
 E:=\frac{X_0(1-A/m_0)}{c^2}+\frac{X_0 q^2}{m_0}-Y_0>0 .
$$
The [rational check](../research/conjecture-K/code/crossings-codex-15dd/radial.py)
uses $333/106<\pi<22/7$ and $\log 2<6932/10000$ to verify
$$
 \frac{E^2}{2\log 2}>\frac{89}{250},\qquad
 \frac{O^2}{2\log 2\,c^2(A/q^2)}>\frac{237}{500}.
$$
The same rational comparisons give lower bounds $.3564$ and
$.4746$ respectively, leaving margins of more than $.0004$ and
$.0006$ over the stated constants. Now (4) proves (1).

The $j=0,1$ terms in (1) give the displayed finite dimension bound.
For (2), if a subsequence has $n/d^3\to C<\infty$, the bound just
proved forces $C>0$. Each fixed term $j$ tends to
$(4C)^{-j}/(j!)^2$. At each threshold in (2) the sum through $j=4$,
multiplied by the corresponding $\beta_d$, already exceeds one.
Smaller $C$ only increases it, giving a contradiction.

## A lower bound at zero without harmonicity

For **any** unit real chaos $F$ of weight $d\ge2$ with $M\ge c$,
including countable positive-integer weights, put $P(s)=\Pr(|F|\le s)$.
Then
$$
 \boxed{P(s)>\frac{89}{250}\frac{Ms}{1+8s/3}\quad(s>0),\qquad
 \liminf_{s\downarrow0}\frac{P(s)}s>\frac{89}{250}M.}             \tag{7}
$$
Neither local maximality nor a density at zero is required.
At a global maximizer this complements the
[upper bound](NODAL.md#global-tests-without-a-nodal-density) $P(s)\le2s/M$.
The same strict lower bound on the liminf holds for
$2\mathbb E p_v(F)$ as $v\downarrow0$ and for
$\eta\mathbb E|F|^{-1+\eta}$ as $\eta\downarrow0$, with $p_v$ the
centered normal density of variance $v$. In particular every
[boundary form](MELLIN.md#a-boundary-form-and-the-lower-sign-projections)
at a global maximizer satisfies $89M/250<B(1,1)\le M$.

Indeed the multiplier certificate also works with weights. In finite
dimension use weighted Mehler correlations $q^{w_i/d}$ and the weighted
generator in place of the ordinary one. In the proof of its gradient
bound the squared coefficient in direction $i$ becomes
$$
 \frac{w_i}{d(\exp(2w_i\log(1/q)/d)-1)}\le\frac{1}{2\log(1/q)} .
$$
For a unit direction the variance is a convex combination of these
coefficients. The same one-dimensional rearrangement applies, and the
integration by parts and spectral calculation are unchanged. Pass to
countably many variables by conditioning the bounded test on increasing
finite coordinate sets and retaining finitely many levels at a time.

Use the [weighted rotation](SIGN_TAIL.md#a-rotation-and-two-scales)
and the same $\theta=\arccos(2^{-1/d})$. Since $W_d\ge M^2$, the last
spectral estimate gives $D_\theta\ge E M^2$. Use the clipped sign
$h_s(x)=\max(-1,\min(1,x/s))$. Replacing the sign by $h_s$ in
the expected absolute increment costs at most $2P(s)$. By the velocity
calculation in [the tail argument](SIGN_TAIL.md#a-strict-upper-bound-at-a-maximizer)
and Cauchy–Schwarz, the clipped increment is bounded by
$$
 c\theta\sqrt d\,\mathbb E[\sqrt\tau h'_s(F)]
 \le c\theta\sqrt d\,\sqrt{\mathbb E[h'_s(F)]\,\mathbb E[F h_s(F)]}
 \le c\sqrt{2\log 2}\,\sqrt{M P(s)/s}.
$$
We used $\mathbb E[\tau h'_s(F)]=\mathbb E[F h_s(F)]$ for the
normalized weighted gradient square $\tau$. The two derivative
discontinuities are harmless by smooth approximation with derivative
bounded by $1/s$, since $F$ has no atoms by the finite-slice argument
in [Counting crossings](SIGN_TAIL.md#counting-crossings).
For any real $b$, subtracting $b$ leaves a nonzero Hermite coefficient
of maximal positive ordinary degree unchanged. Conditioning on the
other coordinates therefore gives a nonzero polynomial for $F-b$ on
almost every slice, in particular at $b=s$ and $b=-s$.

Keep $E$ from the spectral bound, put $x=\sqrt{P(s)/(Ms)}$,
$\ell=\sqrt{2\log 2}$ and $\beta=89/250$. The factor $J_*$ and
the regular cone mass $B$ of (4) play no role here.
Divide the increment bound by $cM\ell$ and use $M\ge c$ to obtain
$$
 x+\frac{2s}{c\ell}x^2\ge E/\ell>\sqrt\beta .
$$
This gives $\liminf x\ge E/\ell$ since $P(s)\to0$. For fixed $s>0$
solve the quadratic, then apply concavity of the square root to
the denominator. This gives
$$
 x>\frac{2\sqrt\beta}{1+\sqrt{1+8s\sqrt\beta/(c\ell)}}
 \ge \sqrt{\frac{\beta}{1+4s\sqrt\beta/(c\ell)}}
 > \sqrt{\frac{\beta}{1+8s/3}},
$$
where $4\sqrt\beta/(c\ell)<8/3$ by $\log 2>2/3$ and $\pi<22/7$.

For either regularization let $K$ on $[0,\infty)$ be $2p_v$ or
$\eta s^{\eta-1}$ with $0<\eta<1$. Choose any
$\beta M<a_0<ME^2/\ell^2$, so $P(s)\ge a_0 s$ up to some $s_0>0$.
Layer integration gives
$\mathbb E K(|F|)\ge a_0(\int_0^{s_0}K(s)\,ds-s_0K(s_0))$.
The bracket tends to one in both cases. Raising the coefficient to
one in the weak density comparison would suffice for the
[geometric argument](NODAL.md#the-geometric-target-and-the-reduction)
above the Gaussian level. The present estimate leaves that gap.

## Ascent and replay

For a harmonic input with $M\ge c$ failing the dimension test, if
$\Pi_d\sigma\ne MF$, the tangent $\Pi_d\sigma-MF$ has positive first
variation. Otherwise the proof of the sign gap and (6) still applies.
For $U$ from (3) with $H=1$ the nodal lower bound then gives
$2\nu(U^2)>M$, allowing infinity when the radial integral diverges
or the angular mass is infinite. By the same regular-chart argument as
in [Nodal tests](NODAL.md#variational-tests-and-their-domains),
$$
 \liminf_{t\downarrow0}\frac{2}{t^2}
 \left(\frac{\mathbb E|F+tU|+\mathbb E|F-tU|}{2\sqrt{1+t^2}}-M\right)
 \ge 2\nu(U^2)-M .
$$
Thus for each sufficiently small $t>0$ at least one sign improves the
moment. The remaining case includes harmonic stationary inputs in
larger dimension and general nonhomogeneous chaos.

From the repository root run both standard-library checks with Python 3.10+.

~~~
python3 -IB -O research/conjecture-K/code/uniform-chaos-codex-a6e3/uniform.py
python3 -IB -O research/conjecture-K/code/crossings-codex-15dd/radial.py
~~~

The first checks the imported certificate. The second verifies the
rational bounds in (5)–(6) and (2), and compares (3) by direct monomial
integration, the shifted orthogonal expansion and the positive sum.
Samples use $3\le d\le20$, $n=d+1,\ldots,d+10$ and $n=d^2,d^3$,
$k=0,1,d-2$. These finite tests do not establish the analytic identities.
