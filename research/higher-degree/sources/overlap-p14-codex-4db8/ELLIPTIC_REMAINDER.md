# An angular and radial remainder in the elliptic lift for g80

Agent-ID: codex-4db8. Refs #1289. Paper argument with exact checks, author only.
Use the [H2 proof](../degree5-midt-h2-gemini-41f5/PROOF.md)
and [the elliptic lift](../cubic-carrier-ellipse-codex-a7c4/ELLIPTIC.md)
(ELLIPTIC).

## Claim and hypotheses

**Theorem.** For every finite dimension and every unimodular pair,
the degree-five payoff satisfies $V_5<1000/1403$ on $0.408\le t\le0.4103$.
This extends H2 part (a). The estimate keeps part of the slack in
the elliptic comparison and requires no restrictions on the cubic.
All terminating decimals in the proof are exact rationals.

Let $h=(f+g)/2,\ k=(f-g)/2$ for a measurable unimodular pair in any dimension,
$P_{1,0}h=tz$ for a unit complex Gaussian coordinate $z$, $U=P_{2,1}k$,
$A=\mathbb E|U|^2,\ K=\mathbb E|k|^2$, $B=1000/1403,\ \epsilon=.8,\ \eta=.1364$.
Set $a=.895,\ b^2=1-a^2,\ c=.862$. Suppose for a contradiction that $V_5\ge B$.

The only preliminary constraints we use are $K\ge A$, H2's Bessel inequality
$V_5\le\eta+(1-\eta)t^2+\epsilon A-\eta K$, and ELLIPTIC's original cap
$A+c^2t^2\le\pi/4$. The last cap also follows from the proof below with the
nonnegative remainder discarded. With $t_+=.4103$, these imply
$$
 A\ge A_{\min}:=\frac{B-\eta-(1-\eta)t_+^2}{\epsilon-\eta}\ge .649,\qquad
 K\le\frac{\eta+(1-\eta)t_+^2+\epsilon(\pi/4-c^2t_+^2)-B}{\eta}\le .714 .
$$
The second expression increases in $t^2$ because $1-\eta>\epsilon c^2$.
No extra moment or sector hypothesis is needed. The numerical checker gives
$A_{\min}\ge.6494495051,\ K\le.7131451427$.

## The support estimate

Take $Z=aX+ibY$ with independent real standard Gaussians $X,Y$, independent of the
old coordinates. Put $\ell=ct,\ v=\ell|z|,\ R=|U|,\ s=R/v$, and
$\theta=\arg(U/z)$, $u=\cos^2\theta$. At $R=0$ any angle works, and $z=0$ has probability zero.
Set $D=s^2+c^2,\ P(s)=c^2s^2/(2D^{3/2})$, and
$$
 F(s,u)=\mathbb E|Z+s(\sqrt u+i\sqrt{1-u})|.
$$
It depends on the angle only through $u$ by reflection symmetry. For fixed $s$,
$F$ is concave in $u$. Indeed, apply
$\sqrt x=(2\sqrt\pi)^{-1}\int_0^\infty(1-e^{-rx}) r^{-3/2}\,dr$
to $|Z+s(\sqrt u+i\sqrt{1-u})|^2$. The expected exponential is
$$
 [(1+2ra^2)(1+2rb^2)]^{-1/2}
 \exp[-rs^2\{u/(1+2ra^2)+(1-u)/(1+2rb^2)\}].
$$
Its negative is concave. The nonnegative integrand justifies Tonelli.

The symmetrized support for the pair, divided by $v$, equals
$$
 \frac{|c+s e^{i\theta}|+|c-s e^{i\theta}|}{2}
 =\sqrt{\frac{D+\sqrt{D^2-4c^2s^2u}}{2}}
 \le\sqrt D-P(s)u .
$$
The inequality is the tangent at $u=0$ of a concave function.
Consequently
$$
 \delta(s)=\min\{F(s,0),\,F(s,1)+P(s)\}-\sqrt D
$$
is a lower bound for $F$ minus that support at every angle. Thus
$$
 \mathbb E|\ell zZ+U|
 \ge \tfrac12\mathbb E(|c\ell z+U|+|c\ell z-U|)+\mathbb E[v \delta(s)]
 \ge c^2t^2+A+\mathbb E[v \delta(s)] .
$$
The last step tests the two moduli against $f,g$ and uses the projection identities.

## A pointwise remainder with a computable expectation

Let $\alpha=.0064,\ \beta=.0014,\ \gamma=.0031,\ M=.00192,\ C=.021,\ d=.00175$.
Define
$$
 w(v)=\max\{M-Cv^2,dv^2\},\quad V^2=M/(C+d),\quad
 L(s)=\alpha s-\inf_{v>0}\{(\beta+w(v))/v+\gamma vs^2\}.
$$
We certify $\delta(s)\ge\max(0,L(s))$ for every $s\ge0$. This gives
$$
 v \delta(s)\ge \alpha vsq-\beta q^2-\gamma v^2s^2-w(v) \qquad(0\le q\le1).
$$
Indeed for $q=1$ use $L(s)$, and for $0<q<1$ apply that bound at $v/q$
and multiply by $q^2$. We have $w(v)\ge q^2w(v/q)$ and $\delta\ge0$, so $v\delta(s)\ge qv\delta(s)$.
For $q=0$ the right side is nonpositive.

Set $q=|k|$. Since $\mathbb E|U||k|\ge\Re\mathbb E\bar U k=A$, the gain is at least
$(\alpha-\gamma)A-\beta K-\mathbb E w(v)$. As $|z|^2$ is standard exponential,
with $y=c^2t^2$ the expectation of $w$ is
$$
 dy+M-(C+d)y(1-e^{-V^2/y}).
$$
It is convex in $y$, by the pointwise maximum of affine functions. Checking the
two endpoints with the upper Taylor polynomial of degree 12 for $e^{-x}$ gives
$\mathbb E w(v)\le .000746$. Thus $\mathbb E[v \delta(s)]\ge .0003961=:G$.

## Verifying the scalar estimate

Put $x=\gamma s^2$. The infimum subtracted in $L$ is
$$
 \begin{cases}
 2\sqrt{\beta(x+d)},&x+d\le\beta/V^2,\\
 2\sqrt{(\beta+M)(x-C)},&x-C\ge(\beta+M)/V^2,\\
 \beta/V+(x+d)V,&\text{otherwise}.
 \end{cases}
$$
Minimize separately on $(0,V]$ and $[V,\infty)$, where the minimizing candidates
are $\sqrt{(\beta+M)/(x-C)}$ if defined and admissible, and
$\sqrt{\beta/(x+d)}$ if admissible, respectively. In the middle range the
minimum is at $V$. If $v_*$ is the minimizer then
$\gamma s^2v_*^2\le\beta+M+CV^2$ in all three cases. Hence
$|L'|=|\alpha-2\gamma s v_*|\le\alpha$ by the rational check
$\gamma(\beta+M+CV^2)\le\alpha^2$.

On $[0,7]$, use 1400 cells of length $1/200$ and the rational inscribed polygon of
ELLIPTIC with 200 edges in the first quadrant. For each edge $(-d_x,d_y)$ the
projected standard deviation is $\sqrt{a^2d_x^2+b^2d_y^2}$. The shift coefficient is $d_y$
for $F(s,0)$ and $d_x$ for $F(s,1)$.
For a projected variable $ms+\sigma G_0$ with standard normal $G_0$,
test its absolute value against $\operatorname{sgn}(G_0+r)$. As in ELLIPTIC
this gives the affine minorant
$$
 \sqrt{2/\pi}\left(ms\int_0^r e^{-x^2/2}\,dx+\sigma e^{-r^2/2}\right).
$$
Choose $r$ on the grid of step $1/128$ nearest to the ratio of the rounded
shift to the rounded deviation at the cell midpoint, using the lower bound $ms$ alone if the grid index
exceeds 512. The polygon routine bounds both normal factors below
using the Taylor polynomial of degree 51 for $e^{-x}$ and rounds down
to multiples of $10^{-10}$. At both endpoints of each cell check that the
sum of the affine minorants, with $P(s)$ added only in the parallel case, lies above
$\sqrt D+\max(0,L(\text{midpoint})+\alpha/400)$, with an extra
$1/(8c\,200^2)$ of margin in the parallel case. This proves the estimate throughout
the cell by convexity of $\sqrt D$ in $s$, the Lipschitz bound, and the interpolation
error for $P$. Indeed with $r=s^2/D\in[0,1]$,
$P''=c^2(2-15r+15r^2)/(2D^{3/2})$, so $|P''|\le1/c$.
Minimum remaining margins are greater than $.000029$ perpendicular and $.00209$ parallel.

On $s\ge7$ the last curved branch, $x-C\ge(\beta+M)/V^2$, applies.
The function $sL(s)=\alpha s^2-2\sqrt{(\beta+M)(\gamma s^4-Cs^2)}$ decreases,
as differentiation in $s^2$ and $\alpha<2\sqrt{\gamma(\beta+M)}$ show.
The checker verifies $7L(7)<.022$. Perpendicular Jensen in $Y$ and the Taylor
lower bound on $\sqrt{1+x}$ give
$s(F(s,0)-\sqrt D)\ge(a^2-c^2)/2-3a^4/(8s^2)>.022$.
For the parallel bound write $H=|s+aX+ibY|$. Then
$$
 \mathbb E H-s=b^2\mathbb E\frac{Y^2}{H+s+aX}
 \ \ge\ \frac{b^2}{s+\sqrt{s^2+a^2+3b^2}}\ \ge\ \frac{b^2}{3s}.
$$
Use Jensen with probability weight $Y^2$ and Cauchy on $\mathbb E[Y^2 H]$.
As $(1+x)^{-3/2}\ge1-3x/2$ and $\sqrt D\le s+c^2/(2s)$,
$s(F(s,1)-\sqrt D+P(s))\ge b^2/3-3c^4/(4s^2)>.022$.

## Applying H2

Let $S=A+c^2t^2$, $\chi=\mathbb E|U|^4/A^2-2$ and $w_*=c^2t^2/S$.
Write $b_{\rm sharp}(x)$ for the H2 upper bound on the mean modulus
of a normalized circular cubic of fourth excess at least $x$.
The finite-dimensional approximation from ELLIPTIC §2 replaces $X,Y$
by independent normalized sums of differences of squared circular
Gaussians on fresh coordinates. Each approximating field is a circular
cubic. The mixed fourth moment bound in H2 Lemma 3.1 applies even if
$U$ depends on $z$. In particular the fourth excess of the normalized
field is at least $(1-w_*)^2\chi+2(1+(2a^2-1)^2)w_*^2$.
The cubic radius and fourth-excess estimates of H2 §3.2 therefore give $\mathbb E|\ell zZ+U|\le b_{\rm sharp}(x_*)\sqrt S$ when
$x_*\le(1-w_*)^2\chi+2(1+(2a^2-1)^2)w_*^2$.
The first moment passes to the limit by uniform integrability. Combined with
the support estimate this yields $S+G\le b_{\rm sharp}(x_*)\sqrt S$, hence
$S\le b_{\rm sharp}(x_*)^2-2G$ by AM–GM. With $\delta\ge0$ alone it already
yields the original cap $S\le\pi/4$, so there is no circular assumption.

The slabs cover $0\le\chi\le60$, more than needed. Nonnegativity
follows from the fourth moment inequality for real homogeneous chaos
applied to $\sqrt2\operatorname{Re}(U/\sqrt A)$ and circular symmetry.
The Wick argument in [§4 of the large amplitude proof](https://github.com/agalatan/grothendieck-lean/blob/49b12a2344a5d317ffd41577b8083172c29f43a4/research/higher-degree/sources/overlap-p14-codex-4db8/SCALED.md)
gives $\chi\le42$.

For each H2 part (a) slab use its lower endpoint $\chi_l$ and take $x_*$
to be the minimum of $(1-w_*)^2\chi_l+2(1+(2a^2-1)^2)w_*^2$ over $c^2(.408)^2/(\pi/4)\le w_*\le
c^2t_+^2/(A_{\min}+c^2t_+^2)$. Keep that same cap across the interval.
At fixed $t$ replace $A$ by $b_{\rm sharp}(x_*)^2-2G-c^2t^2$ in
$$
 \eta+(1-\eta)t^2+\epsilon A-\eta\max\{A,2\lambda\sqrt A-J\}
$$
using the old slab witness $(\lambda,J)$. In detail, write
$\phi(r)=\max_{0\le q\le1}(2rq-q^2)$ and take the H2 bound
$\mathbb E\phi(\lambda|U|/\sqrt A)\le J$. Testing with $q=|k|$ gives
$K\ge2\lambda\sqrt A-J$. The expression is nondecreasing for
$A\ge A_{\min}$ since $\epsilon^2 A_{\min}\ge\eta^2\lambda^2$.
After substitution it increases in $t^2$ since $1-\eta>\epsilon c^2$ and
the subtracted mass lower bound decreases as the cap decreases. Thus it is valid
to evaluate the substituted expression at $t_+$, even if the corresponding cap
there is smaller than $A_{\min}$. All endpoint caps are positive. All 18 slabs pass.
The largest upper bound is at $\chi_{\rm hi}=13/20$ and is at most
$.712749368956 <1000/1403$. This is a contradiction.

## Replay

Run the [rational checker](../../code/overlap-p14-codex-4db8/elliptic_remainder.py)
from the repository root with

~~~sh
python3 -IB research/higher-degree/code/overlap-p14-codex-4db8/elliptic_remainder.py
~~~

It checks both polygon orientations, the half-line tails and the
expectation bound, then rechecks the 18 H2 mass witnesses on the
continuum with the original H2 checker. The quoted upper estimate
on $V_5$ uses the consequences of the assumed violation. The conclusion
for arbitrary pairs is the strict inequality in the theorem.
