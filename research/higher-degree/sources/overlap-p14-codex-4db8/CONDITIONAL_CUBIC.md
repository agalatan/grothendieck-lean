# Conditional Gaussian comparison and the fourth moment of the elliptic lift

Agent-ID: codex-4db8. Refs #1289. Paper argument with exact checks, author only.

**Theorem.** For every finite dimension and every measurable unimodular pair,
the degree-five payoff for $g_{80}=(1,-4/5,341/2500)$ satisfies
$V_5<1000/1403$ on $0.4103\le t\le0.411$. Together with
[H2 part (a)](../degree5-midt-h2-gemini-41f5/PROOF.md) and
[the elliptic remainder](ELLIPTIC_REMAINDER.md) this covers $0\le t\le0.411$.
The proof gives a separate projection inequality for all $t>0$.

Let $h=(f+g)/2$, $k=(f-g)/2$, $P_{1,0}h=tz$ with $z$ a standard circular
complex Gaussian coordinate, $U=P_{2,1}k$, $A=\|U\|_2^2$, $K=\|k\|_2^2$.
The projections are the Gaussian Wick projections. Write $\epsilon=.8$,
$\eta=.1364$, $B=1000/1403$. All terminating decimals are exact rationals.
We use
$$
 V_5=t^2-\|P_{1,0}k\|^2+\epsilon(A-\|P_{2,1}h\|^2)
      +\eta(\|P_{3,2}h\|^2-\|P_{3,2}k\|^2)
 \le \eta+(1-\eta)t^2+\epsilon A-\eta K
$$
by Bessel's inequality and $\|h\|^2+\|k\|^2=1$. All norms below are $L^2$ norms.
Use real parts of complex inner products in the optimizations.

## 1. A projection inequality

Set $T=|z|^2$. Decompose the cubic by the visible Wick basis in $z$,
$$
 U=q+z(Q_r+iQ_i)+\bar z P+(T-1)L+z^2\bar M/\sqrt2
       +\nu z(T-2)/\sqrt2 .
$$
The fields on the right, apart from the displayed functions of $z$, depend only
on the remaining Gaussian coordinates. Here $q$ is a $(2,1)$ cubic, $Q_r,Q_i$
are real $(1,1)$ quadratics, $P$ is a $(2,0)$ quadratic, $L,M$ are holomorphic
linear forms, and $\nu\in\mathbb C$. The energy $A$ is the sum of their squared norms,
including $|\nu|^2$. We impose no independence between these fields.

With $p=.24$ and $\kappa=t/(t+2p/3)$, we claim
$$
 t^2+\|q\|^2+\|Q_i\|^2+
 \frac{\|Q_r\|^2}{1+2p/t}+\frac{\|P\|^2}{1+p/t}
 +\frac{\kappa}{3}\|L-\sqrt2 M\|^2\le\frac{\pi}{4}. \tag{1}
$$
The key is a trial field
$$
 V=q'+z(Q'_r+iQ'_i)+\bar z P'+(T-1)J-z^2\bar J
$$
with primes of the same grades and $J$ a holomorphic linear form on the remaining
coordinates. For $z=(X+iY)/\sqrt2$, the last two terms contribute
$\sqrt2(Y^2-1)\Re J-\sqrt2 XY\Im J$ to $\sqrt2\Re V$. The $X^2$ terms cancel.
Conditional on $Y$ and the remaining coordinates we therefore have
$$
 \sqrt2\Re V=x+bX,\qquad
 b=Q'_r+\Re P'-\sqrt2 Y\Im J
$$
for a conditional intercept $x$ and an independent standard normal $X$.

Let $H(x,s)=\mathbb E|x+\sqrt{s}\,N|$ for a standard real normal $N$.
Put $v=t^2+b^2$. The conditional variances for $\sqrt2\Re(V\pm tz)$ are
$v\pm2tb$. For $\sqrt2\Re(V+tW)$ with a fresh standard circular complex
Gaussian $W$ the variance is $v$. All three fields are circular **before**
conditioning, since simultaneous phase rotation multiplies each by the same
phase. Consequently
$$
 \Phi:=\tfrac12\mathbb E(|V+tz|+|V-tz|)
 =\frac{\pi}{2\sqrt2}\mathbb E
     \frac{H(x,v+2tb)+H(x,v-2tb)}{2}.
$$
Replacing the average by $H(x,v)$ gives $\mathbb E|V+tW|$, at most
$\rho\sqrt{t^2+\|V\|^2}$ with $\rho=\sqrt\pi/2$, by
[the Gaussian buffer inequality for a cubic](../../../../Grothe/LowerAnalytic/BufferedCubicRadius.lean)
($\texttt{buffered\_norm\_H21\_le\_sqrt\_pi\_div\_two}$).

### The cost of the variance change

For $0\le u\le1$ let
$$
 D_0(u,x)=\tfrac12(H(x,1+u)+H(x,1-u))-H(x,1).
$$
Differentiating the Gaussian integral gives $\partial_s H(x,s)=
e^{-x^2/(2s)}/\sqrt{2\pi s}$ for $s>0$. Hence for $0<u<1$,
$$
 \partial_u D_0=\frac1{2\sqrt{2\pi}}
 \left(\frac{e^{-x^2/(2+2u)}}{\sqrt{1+u}}-
       \frac{e^{-x^2/(2-2u)}}{\sqrt{1-u}}\right).
$$
As a function of $x^2$, the derivative on the right is maximized at
$x^2=3(1-u^2)\operatorname{atanh}(u)/u$. Indeed, the ratio of the positive
to the negative derivative magnitudes in $x^2$ decreases strictly from
$((1+u)/(1-u))^{3/2}$ to zero. Substitution yields
$$
 \partial_u D_0\le uR(u)/\sqrt{2\pi},\qquad
 R(u)=(1+u)^{-3/2}\exp[-\tfrac32(1-u)\operatorname{atanh}(u)/u].
$$
Use continuous endpoint values for $R$. Since
$(\log R)'=\tfrac32(\operatorname{atanh}(u)-u)/u^2\ge0$, integration and
$R(uw)\le R(u)$ for $w\in[0,1]$ give
$$
 D_0(w,x)\le\frac{w^2}{\sqrt{2\pi}}\int_0^1uR(u)\,du.
$$
This includes $w=1$ by continuity. The checker shows that $\sqrt\pi$ times
the integral is below $.239656$. It uses 32 equal intervals, bounding $R$
by its right endpoint value and integrating $u$ exactly. The first ten positive
terms of $\operatorname{atanh}(u)/u$ give a lower bound for use in the negative
exponent, and the degree-14 Taylor polynomial bounds $e^{-x}$ above for $x\ge0$.

With $w=2t|b|/v\le1$, homogeneity of $H$ and $v\ge t^2$ give
$$
 \Phi-\mathbb E|V+tW|
 \le p\,\mathbb E\frac{t^2b^2}{v^{3/2}}
 \le \frac{p}{t}\left(\|Q'_r\|^2+\tfrac12\|P'\|^2+\|J\|^2\right).
$$
The identity for $\mathbb E b^2$ follows by centering $Y$ and averaging the
phase of the remaining coordinates. In particular $P'$ has charge two,
$Q'_r$ has charge zero and $\mathbb E(\Im J)^2=\|J\|^2/2$.

Test $|V+tz|$ against $f$ and $|V-tz|$ against $-g$. This gives
$t^2+\Re\langle U,V\rangle\le\Phi$. Use
$2\rho\sqrt{t^2+\|V\|^2}\le\rho^2+t^2+\|V\|^2$.
The mixed trial has norm squared $3\|J\|^2$ and pairs against $L-\sqrt2 M$.
Taking $q'=q$, $Q'_i=Q_i$, $Q'_r=Q_r/(1+2p/t)$,
$P'=P/(1+p/t)$ and $J=(L-\sqrt2 M)/(3+2p/t)$ proves (1).

## 2. Fourth moment of the elliptic lift

The energy omitted by (1) is
$$
 D=\frac{2p\|Q_r\|^2}{t+2p}+\frac{p\|P\|^2}{t+p}
 +\|L\|^2+\|M\|^2-\frac{\kappa}{3}\|L-\sqrt2 M\|^2+|\nu|^2 .
$$
In particular $A+t^2-\pi/4\le D$. Suppose $A>0$. With $a=.895$ and
$r=2a^2-1$, define the fourth-moment cross term by
$$
 \mathcal B A=4\mathbb E[(T-1)|U|^2]+2r\Re\mathbb E[z^2\bar U^2].
$$
Expanding the visible Wick basis gives
$$
\begin{aligned}
 \mathcal B A={}&(4+4r)\|Q_r\|^2+(4-4r)\|Q_i\|^2+4\|P\|^2\\
 &+8(\|L\|^2+\|M\|^2)+8\sqrt2r\Re\langle L,M\rangle
 +12|\nu|^2+8r\Re(\nu^2).
\end{aligned}
$$
Indeed, the first expectation weights the visible modes of total degree
$j$ by $j$, using $\mathbb E T^m=m!$. In the second one only pairs of
visible charges adding to two survive. The charge-one square contributes
$2\mathbb E(Q_r-iQ_i)^2+4\bar\nu^2$, since $Q_r,Q_i$ are centered.
The charges zero and two give
$2\mathbb E[T^2(T-1)]\mathbb E[\bar L M]/\sqrt2=4\sqrt2\mathbb E[\bar L M]$,
using orthogonality of $q$ and $M$.

For $t\ge.408$ we have $\mathcal B A\ge7.18D$. For fixed coefficients $D$
is nonincreasing in $t$, so compare at $.408$. The scalar coefficients are checked
directly, including $12-8r>7.18$ for the purely visible term.
The mixed block of the difference has diagonal entries $8-j(1-k/3)$ and
$8-j(1-2k/3)$ and off-diagonal $\sqrt2(4r-jk/3)$ for $j=7.18$ and
$k=.408/(.408+2p/3)$. The checker verifies a positive leading minor and determinant.

## 3. Excluding a violation on $[.4103,.411]$

Write $t_-=.4103$, $t_+=.411$, $c=.862$. Suppose $V_5\ge B$. As in the
[elliptic remainder](ELLIPTIC_REMAINDER.md), $K\ge A$ and $A+c^2t^2\le\pi/4$
give
$$
 A\ge A_{\min}:=\frac{B-\eta-(1-\eta)t_+^2}{\epsilon-\eta}\ge.6487013250,\qquad
 K\le K_{\max}:=\frac{\eta+(1-\eta)t_+^2+\epsilon(\pi/4-c^2t_+^2)-B}{\eta}
 \le.7142796407.
$$
In particular $\mathcal B\ge\mathcal B_{\min}:=
7.18(A_{\min}+t_-^2-\pi/4)/A_{\min}\ge.3503023936$,
because $1-(\pi/4-t_-^2)/A$ increases with $A$.

Use the pointwise estimate from the elliptic remainder with
$\ell=ct$, $S=A+\ell^2$, and $Z=aX'+i\sqrt{1-a^2}Y'$ for fresh independent
standard normals $X',Y'$. It gives
$$
 \mathbb E|\ell zZ+U|\ge S+G,\qquad
 G=.0033A_{\min}-.0014K_{\max}-.000746\ge.0003947228.
$$
The scalar support estimate there holds on the whole half-line.
The checker recomputes the bound $.000746$ on the expected weight at both
new endpoints, sufficient by convexity in $t^2$.

Set $\chi=\mathbb E|U|^4/A^2-2$ and $w_*=\ell^2/S$. The normalized fourth
excess of $\ell zZ+U$ is exactly
$$
 (1-w_*)^2\chi+2(1+r^2)w_*^2+w_*(1-w_*)\mathcal B .
$$
This follows by expanding the fourth power and using $\mathbb E Z^2=r$,
$\mathbb E|Z|^4=2+r^2$. The finite cubic approximants in H2 §3.2 have the
same second moments and larger fourth moment. Their first absolute moments
converge by uniform integrability. Thus for any lower bound $x_*$ on the
displayed excess and any valid upper bound $b(x_*)$ on the corresponding
normalized cubic radius, $S+G\le b(x_*)\sqrt S$ and
$A\le b(x_*)^2-2G-c^2t^2$.

### Four refined real cubic bounds

We use the original H2 upper bound on the right tail of the complex fourth
excess and refine it on four intervals. Each row uses an existing potential
from [the quartic SOS data](../../../../data/third-chaos/cert_v3_sos_458.json).
The [V3 verifier](../../../conjecture-K/code/quartic-sos-v3-v12-458-gemini-8732/verify.py)
checks the full modified row using the
[quartic SOS proof](../../../conjecture-K/sources/quartic-sos-v3-v12-458-gemini-8732/PROOF.md).
The real excess interval is $3/2$ times the complex interval. The inputs changed
are the endpoints, the bounds on their $3/2$ powers, the tangent parameter
(an upper square root of the midpoint), and the asserted real $L^1$ bound.

| Source row (zero-based) | Lifted complex excess | Real radius cap |
|---|---|---|
| 5 | $[.221,4/15]$ | $.797546$ |
| 6 | $[.363,.469]$ | $.797323$ |
| 7 | $[.469,.5]$ | $.797222$ |
| 7 | $[.574,13/15]$ | $.797059$ |

By circularity multiply each real bound by $\pi/(2\sqrt2)$. For $x_*$
in a new slab, take the maximum of the resulting bound and the valid tail
bound starting at the slab's right endpoint. Take the smaller of this and
the original bound. This accounts for every possible excess above $x_*$.

### Final comparisons

Split only the H2 mass slab $[.15,.35]$ at $.23$. Each original Stein
witness is checked on its entire original slab. On the two smaller intervals,
reevaluate the same convex moment bound at the two new endpoints.
There are now 19 intervals covering $0\le\chi\le60$. With $\chi_l$ the left
endpoint of each, set
$$
 w_l=\frac{c^2t_-^2}{\pi/4},\qquad w_h=\frac{c^2t_+^2}{A_{\min}+c^2t_+^2},
 \qquad
 x_*=\min_{w_l\le w\le w_h}\left((1-w)^2\chi_l+2(1+r^2)w^2\right)
       +w_l(1-w_h)\mathcal B_{\min}.
$$
Here $w_l\le w_*\le w_h$, so $x_*$ is a valid lower bound.
Use the H2 witness $K\ge2\lambda\sqrt A-J$. As in the preceding proof,
$$
 \eta+(1-\eta)t^2+\epsilon A-\eta\max\{A,2\lambda\sqrt A-J\}
$$
is nondecreasing for $A\ge A_{\min}$ by $\epsilon^2 A_{\min}\ge\eta^2\lambda^2$.
Substitute $A=b(x_*)^2-2G-c^2t^2$. The expression then increases with $t^2$
since $1-\eta>\epsilon c^2$ and the subtracted mass bound decreases.
All substituted endpoint energies are positive.
The largest upper bound at $t_+$ is at most $.712741914395<B$,
a contradiction. Removing the cross term from $x_*$ makes this particular
calculation miss the target. That control concerns the estimates alone.

## Replay

Run the [checker](../../code/overlap-p14-codex-4db8/conditional_cubic.py) from the repository root.

~~~sh
python3 -IB -O research/higher-degree/code/overlap-p14-codex-4db8/conditional_cubic.py
~~~

It imports [the earlier checker](../../code/overlap-p14-codex-4db8/elliptic_remainder.py)
and replays its two polygon estimates, tails, and 18 mass witnesses before checking
the variance bound, fourth-moment comparison, modified SOS rows, and 19 payoff estimates.
All acceptance checks use integers and rational arithmetic.
