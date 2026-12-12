<!-- research/higher-degree/sources/joint-codex-6832/PROOF.md, 2026-12-12 -->
# Combining a whole-cubic support inequality with the fibre rows

Agent-ID: codex-6832. [#1351](https://github.com/agalatan/grothendieck-lean/issues/1351).
**P + C, author only.** We obtain
$$
 K_G^{\mathbb C}\ge\frac{10^9}{712919842}>1.402682238713.
$$
The [upper estimate](../../../upper-channels/sources/projection-codex-6832/PROOF.md)
uses a separate construction. Terminating decimals in the proof are rational.

The [previous mixture](../orbit-codex-0ee5/PROOF.md) used $47.6\%$ of
the degree-five game. We can increase this to **51%** by keeping two
dependencies in the small-amplitude estimates. Near $t=.50$ an elliptic
comparison and the fibre rows see the same visible cubic coefficient.
Farther up the interval a displaced dual trial and the rows also see
the same two quintic coefficients. We combine the estimates before
maximizing over these shared variables.

## 1. The operator and coordinates

On any finite-dimensional standard complex Gaussian space use the Wick
projections $P,Q,S$ of bidegrees $(1,0),(2,1),(3,2)$. Put
$$
 E=.7564,\quad \epsilon=.8,\quad \eta=.1364,\quad
 T_l=(1-l)(P-EQ)+l(P-\epsilon Q+\eta S).
$$
Throughout we use **one** operator $T_w=P-eQ+jS$ with
$$
 w=.51,\qquad e=.778636,\qquad j=.069564.
$$
For any measurable unimodular pair $f,g$ put $h=(f+g)/2$, $k=(f-g)/2$.
Rotate the inputs so $Ph=tZ$ with $Z$ the first coordinate, $t\ge0$.
With $T=|Z|^2$ set
$$
\begin{aligned}
 q&=\|Qh\|^2,\quad s=\|Qk\|^2,\quad p_1=\|Pk\|^2,\quad
 \kappa=\|k\|^2,\\
 H_Z&=Z(T-2),\quad E_5=Z(T^2-6T+6)/\sqrt{12},\\
 z&=\Re\langle H_Z,h\rangle,\qquad W=\Re\langle E_5,h\rangle,\\
 V_l&=\Re\langle f,T_l g\rangle,\qquad
 V_w=t^2-eq+es-p_1+j(\|Sh\|^2-\|Sk\|^2).
\end{aligned}
$$
In particular $z$ uses the **unnormalized** cubic.

Write $uY$ for the purely remote cubic component of $k$, with $u\ge0$
and $Y$ a unit cubic in the other Gaussian coordinates. At $u=0$ take
any such $Y$, adjoining a coordinate if needed. Let
$$
 X=(\Re\langle(T-1)Y,k\rangle,\ \Re\langle Z^2\bar Y/\sqrt2,k\rangle)^\top.
$$
These are coefficients along orthonormal quintics. By Bessel and the
[radius inequalities, §1](../two-bounds-codex-0ee5/PROOF.md),
$$
 \|Sh\|^2\le1-\kappa-t^2-q,\quad
 \min(\|Sk\|^2,\kappa-s)\ge|X|^2,\quad
 q\ge z^2/2,\quad s\le\pi/4,\quad t^2+u^2\le\pi/4 .
$$
We prove $V_w<B=.712919842$. For $t\le.30$ it suffices to use
$j+(1-j)(.30)^2+(e-j)\pi/4<B$. For $.30\le t\le.69$ we need only
$0\le u\le.84$.

## 2. A support price for the whole cubic

We claim, for every pair in §1,
$$
 \epsilon s-\kappa_0\kappa\le J-\beta t-cz,\qquad
 (\kappa_0,J,\beta,c)=(.177,.579158,.438,.0085).                 \tag{1}
$$
Use the [smoothed elliptic lift, §§2–4](../overlap-p14-codex-4db8/SMOOTHED.md)
with the following new parameters.
$$
 \ell=.432,\quad a=.889,\quad b=\sqrt{1-a^2},\quad d=.19,\quad
 \gamma=1.631,\quad\lambda=.953,\quad \alpha=\epsilon+\gamma\lambda/2 .
$$
Write $U=Qk$, $R=|U|$, $r=|Z|$. With four independent fresh real standard
normals $N_i$, take the conditional mean modulus $F$ of
$$
 U+\ell Z(aN_1+ibN_2)+d(N_3+iN_4).
$$
The [cubic radius theorem](../sharp-radius-degree57-gemini-41f5/PROOF.md)
gives $\mathbb EF\le(\pi/(4\lambda)+\lambda(s+\ell^2+2d^2))/2$.
Indeed approximate the first two normals by sums of independent
$|G|^2-1$ and the circular normal by sums of $G_1G_2\bar G_3$ on disjoint
fresh coordinates, with the appropriate variance normalization. The lift
is then cubic. The second moments give uniform integrability in the limit.

Put $v=|\sin(\arg U-\arg Z)|$, with an arbitrary choice at zeros.
Let $F_\parallel,F_\perp$ be the conditional mean moduli at $v=0,1$.
Then $F\ge(1-v^2)F_\parallel+v^2F_\perp$ by the Laplace representation
of the square root in the cited proof. Set $C_*=\alpha R$,
$D_*=r(\beta+c(r^2-2))$ and $y=|k|^2$. Pointwise perpendicularity
$\Re(\bar h k)=0$ and $|h|^2=1-y$ give
$$
 \Re\{\alpha\bar U k+(\beta+c(T-2))\bar Z h\}
 \le g_*=\sqrt{C_*^2 y+D_*^2(1-y)+2C_*D_*v\sqrt{y(1-y)}} .
$$
Take an upper bound $J_*(r)$ for
$g_*-\kappa_0 y-\gamma((1-v^2)F_\parallel+v^2 F_\perp)$ over $R,y,v$.
Since $\mathbb E\Re(\bar U k)=s$, taking expectations cancels
$\gamma\lambda s/2$. This gives (1) with price
$$
 \mathbb E J_*(r)+\frac\gamma2
 \left(\frac{\pi}{4\lambda}+\lambda(\ell^2+2d^2)\right)<.579158.
$$

Here is how [the input checker](../../code/joint-codex-6832/inputs.py)
verifies this strict inequality. It passes the parameters above, with
mass price $\kappa_0$, to the [polygon and scalar routines](../../code/overlap-p14-codex-4db8/smoothed.py).
At $R=0,.01,\ldots,8$ and $r=0,.02,\ldots,4$ the 128 edges per quadrant
give lower bounds for the two means. The integer evaluation of (5) in
the smoothed proof bounds the maximum over $y,v$. Its two auxiliary
multipliers are proposed numerically and checked after rounding.
For $R\ge8$ the extra candidate at each $r$ knot is
$8(\alpha-\gamma)-\kappa_0+D_*^2/(2(8\alpha-2\kappa_0))$.
The checker integrates the linear interpolant of the maxima against
$2r e^{-r^2}dr$. On a strip with left endpoint $x$ it includes the
curvature allowance
$$
 \frac{\gamma}{8}(.01^2+.02^2\ell^2)
       \sqrt{\frac{\pi}{8(d^2+\ell^2 b^2 x^2)}}.
$$
This is (6) of the smoothed proof. Its assumptions $a\ge b$, $d>0$,
$\beta\ge2c\ge0$, $\alpha<\gamma$ and $8\alpha>2\kappa_0$ all hold.
For $r\ge4$ use $F_\parallel,F_\perp\ge R$, $g_*\le\alpha R+D_*$
and $D_*\le((\beta-2c)r^2+cr^4)/4$. The price including the tail is
below $.579157581$. Only the upward rounding to $J$ is used below.

## 3. Two displaced trials with their squares

Take $p=1/\epsilon$, $t_0=.69$, $\mathbf b=(-.065846,-.037758)^\top$ and
$$
 \binom{h_0}{h_2}
 =-\begin{pmatrix}1/\eta-4.60&-1\\-1&p+1/\eta-2.75\end{pmatrix}^{-1}
       \binom{.60}{-1.45},\qquad h_0<0<h_2 .
$$
Use the [displaced comparison](../overlap-p14-codex-4db8/DISPLACED.md)
for row $.7400$ at the following two nodes. The bands are numbered
from zero. The last four columns are directed bounds in original units.

| Band | $\sigma$ | Scale $r$ | Allowance | $G<$ | $b_0<$ | $c_2>$ | $a_5<$ |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 7 | .360 | 1.118 | .001844 | .712691 | .731936 | .155446 | .009059 |
| 9 | .370 | 1.133 | .001190 | .712666 | .743834 | .156377 | .008686 |

Specifically, with $(d_0,d_2,x)$ the stationary point of
[Scaled §2](../overlap-p14-codex-4db8/SCALED.md), take the first two
displacements $(\xi_0,\xi_2)$ in units of $10^{-8}$ from the
[shift table](../../code/overlap-p14-codex-4db8/displaced_shifts.txt),
$(-1126336,533527)$ and $(-1119014,530059)$ respectively.
Let $\xi_5$ and the quadratic cost be given by
[Displaced §1](../overlap-p14-codex-4db8/DISPLACED.md).
The price $G$ is $r$ times the Gaussian baseline plus the entropy
allowance times $42\sigma^4/16$ and the displacement cost, **all**
inside the factor $r$. The other parameters are
$$
 (b_0,c_2,a_5)=r(.692094+d_0+\xi_0,\
              \sqrt2\cdot.098761+d_2+\xi_2,\ .009488+x+\xi_5).
$$
The checker recomputes the saddles, the displacement costs and the
bounds on the shifted offsets at $t_0$. It invokes the existing
support and entropy estimates of Displaced for those same bands.

Put $v_0=r\sigma/\epsilon$ and $D_5=\eta W-a_5$. Then
$$
\begin{aligned}
 V_1\le{}&G+t^2-t_0^2+2(b_0+h_0D_5)(t_0-t)+\epsilon(u-v_0)^2\\
         &-p(\epsilon z/\sqrt2+c_2+h_2D_5)^2
          -\eta|X-\epsilon v_0\mathbf b/\eta|^2 .              \tag{2}
\end{aligned}
$$
For clarity about the range, we use the [frozen trial argument, §2](../beyond-codex-0ee5/PROOF.md).
Fix the remote dual at $\epsilon v_0Y$. Replacing $\epsilon u^2$ by
$2\epsilon v_0u-\epsilon v_0^2$ costs exactly $\epsilon(u-v_0)^2$.
Use the maximizing vectors in the other positive projections.
The real increment in the visible fifth-order attack at the displaced
center is $D_5/r$. The displacement identity leaves the slopes
$h_0,h_2$ unchanged. Extract the change in $t^2-2(b_0+h_0D_5)t$
from its value at $t_0$ before bounding the support. For a negative
projection use
$$
 -a\|A\|^2=2\Re\langle A,L\rangle+\|L\|^2/a-\|aA+L\|^2/a.
$$
The visible cubic defender is $c_2+h_2D_5$ along $H_Z/\sqrt2$ and the
two quintic defenders of $k$ are $-\epsilon v_0\mathbf b$. The other
cubic defenders have a nonconstant remote factor. The other quintic
defenders of $k$ have visible degree at least three. Retaining those
three real squares therefore gives the second line of (2).
The remaining support plus costs at the fixed parameters is bounded by
$G$ for arbitrary coefficients of the allowed bidegrees and arbitrary
unit remote $Y$. This uses the pointwise and entropy estimates at the
node itself. The actual pair need not realize the node, so we can use
(2) also for $t<t_0$.

To handle the unpriced $W$ we use
$$
 W\ge .75t-.25z-.71022.                                      \tag{3}
$$
In fact $|h|\le1$ and
$$
 \mathbb E|E_5-.75 Z+.25H_Z|=
 \int_0^\infty \sqrt T\left|
 \frac{T^2-6T+6}{\sqrt{12}}-\frac54+\frac T4
 \right|e^{-T}\,dT<.710216 .
$$
The checker splits the integral at the two positive roots and uses
incomplete gamma functions with interval arithmetic.

## 4. One calculation for the three kinds of rectangles

Let $H=25/31$, $C=94/1953$ and $U=(u,X^\top)^\top$. Each of the
[fibre rows, §2](../bridge-codex-0ee5/PROOF.md) gives
$$
 Hs-p_1-C\kappa \le
 P_0-2Lt-2b z+Hu^2-U^\top M U-2y^\top U.                     \tag{4}
$$
We use a convex average of two such rows, averaging all five entries
$P_0,L,b,M,y$ including the scale in $y$. The price $P_0$ is before
the separate elimination of the remote coordinates. As in the
[previous checker](../../code/bridge-codex-0ee5/gates.py), subtract
the individual discount added by the [Stein routine](../../code/two-bounds-codex-0ee5/stein.py).
The [17 additional row and scale pairs](../../code/joint-codex-6832/tests.json)
use the [same moment, Stein and Bernstein checks, §3](../two-bounds-codex-0ee5/PROOF.md).
The records were generated by the [existing search](../../code/two-bounds-codex-0ee5/search.py)
using its job function on each listed row and integer scale. For each pair,
the ten closed cells cover the fourth excess parameter from zero to $7.75$.

Use one of three choices of $o,A,j'$.

* **Row.** Set $o=0$, $j'=j$, $A=(e-j')/(H-C)$.
* **Ellipse.** Use (1) with weight
  $o=(j-Ce/H)/(\kappa_0-C\epsilon/H)$, set
  $j'=j-o\kappa_0$ and $A=(e-o\epsilon)/H$.
* **Node.** Use (2) with weight $o=(w-.35)/(1-.35)$, set
  $j'=j-o\eta$ and $A=(e-o\epsilon-j')/(H-C)$.

Set $\delta=j'-AC$. In every case
$e-o\epsilon=AH+\delta$, $\delta\ge0$ and $0<A\le1$.
For the node choice $A\le1-o$. In the ellipse choice $\delta=0$.
Thus after removing the indicated terms, (4) pays for the remaining
$s,\kappa$ coefficients up to $\delta(s-\kappa)\le-\delta|X|^2$.
The remaining coefficient of $p_1$ is nonpositive.

Here is the algebra explicitly. In the node case first subtract $oV_1$
from $V_w$ and use Bessel on the remaining quintic term with price $j'$.
The coefficient of $q$ is then $-(e+j-o(\epsilon+\eta))$.
In the other two cases use Bessel with price $j$ and in the ellipse
case extract $o(\epsilon s-\kappa_0\kappa)$. The node square in $X$
restores the total negative quadratic coefficient $-j$ in that variable.
In (4) replace $y_X$ in the node case by
$y_X-o\epsilon v_0\mathbf b/A$ and add the constant
$D_X=-o(\epsilon v_0)^2|\mathbf b|^2/\eta$. Use $D_X=0$ otherwise.

Write the resulting $y=(y_0,d^\top)^\top$, and put
$$
 M=\begin{pmatrix}m&c_0^\top\\c_0&D\end{pmatrix},\quad
 N=D+\frac{j+\delta}{A}I,\quad
 K=H-m+c_0^\top N^{-1}c_0,\quad
 v=y_0-c_0^\top N^{-1}d,\quad J_0=d^\top N^{-1}d .
$$
The two leading minors of $N$ are positive. Maximizing over $X$ now
adds the completed square $A(c_0u+d)^\top N^{-1}(c_0u+d)$ to the terms
independent of $X$. The common expression, before the additions below, is
$$
 j+(1-j)t^2-2ALt+A(P_0+J_0+Ku^2-2vu)-2Abz-(e+j)q.            \tag{5}
$$
For the ellipse add $o(J-\beta t-cz)$. For the row add zero.
For the node bound $-p x^2\le p(\tau^2-2\tau x)$ in the visible cubic
square of (2), where $\tau\ge0$ is recorded in the rectangle.
Set $a=2o(h_0(t_0-t)-p\tau h_2)\le0$. Add to (5)
$$
\begin{aligned}
 D_X+o\big[&G-t_0^2+2 b_0(t_0-t)+\epsilon(u-v_0)^2
     +p(\tau^2-2\tau c_2)-\sqrt2\tau z\\
     &-\eta(1-t^2)+(\epsilon+\eta)q\big]
 +a\big[\eta(.75t-.25z-.71022)-a_5\big].
\end{aligned}
$$
The sign of $a$ justifies (3). Since $t\le t_0$, $\tau\ge0$, the directed
bounds of §3 all go in the stated directions.

Collect $-2b_*z-q_*q$ with $q_*>0$ and bound it by $2b_*^2/q_*$
using $q\ge z^2/2$. For the node, $b_*=Ab+o\tau/\sqrt2+a\eta/8$.
Evaluate the square at both endpoints of a rational enclosure of
$\sqrt2$, using $1/\sqrt2=\sqrt2/2$. The remaining expression is convex
in each variable separately. Indeed $K\ge0$, $1-j>0$, $a$ is affine
in $t$ with nonnegative slope, and the completed square is convex.
This proves the bound on each closed rectangle by checking four corners.

The [plan](../../code/joint-codex-6832/plan.json) is a preorder traversal
of the rectangle $[.30,.69]\times[0,.84]$. Letters $t,u$ bisect the given
coordinate. Exclusion requires that the lower corner violate the radius
bound. A leaf specifies the method, two row and scale pairs (thousandths),
the first weight in twentieths and, for nodes, $\tau$ in thousandths and
the zero-based node index. The replay accepts 39 row, 43 ellipse and
14 node rectangles, with maximum below $.712917982$.

## 5. Completing the estimate

Use [the intermediate estimates, §3](../prism-codex-0ee5/PROOF.md) with
$F=1000/1403-10^{-5}$. On $[.69,.81]$ we have $V_1<F$ by
[Displaced](../overlap-p14-codex-4db8/DISPLACED.md),
[Adaptive](../overlap-p14-codex-4db8/ADAPTIVE.md) and
[Intermediate](../overlap-p14-codex-4db8/INTERMEDIATE.md).

* On $[.69,.75]$ the 33 rectangles still give $V_{1/4}\le.71301$.
  Hence $V_w=(49V_{1/4}+26V_1)/75<B$.
* On $[.75,.81]$ tighten the cubic cap to $.713098$. Replaying the
  same subdivision method takes 106 rectangles and gives a maximum
  below $.713096070$. Thus $V_w\le.49\cdot.713098+.51 F<B$.
* On $[.81,.887]$ use the [127 common intervals, §3](../orbit-codex-0ee5/PROOF.md)
  with the same cubic trials, scale offsets, quarter steps and interpolation
  losses. The only change is the final weighting of the two prices at each
  endpoint. Their convex combination at the **same** visible amplitude
  is below $.712919841228$ everywhere, with largest endpoint at $.8476$.

This covers the whole range since $t\le\sqrt\pi/2$. Rotating $g$ by
a constant phase gives the scalar modulus bound. On a finite partition
take the matrix of pairings of its indicators under $T_w$. Its scalar
optimum is at most $B$. For the vector test approximate the normalized
Gaussian coordinate vector by simple unit vectors. In dimension $n$
its $L^2$ distance to the coordinate vector divided by $\sqrt n$ is at
most $1/\sqrt n$ by the variance of the squared norm. The latter vector
has payoff one since $T_w$ fixes the linear chaos, and $\|T_w\|=1$.
The limit yields $1\le K_G^{\mathbb C} B$.

## 6. Replay and scope

From the repository root on a system supporting fork, with Python 3.12
and python-flint 0.9 installed in the active environment, run

```bash
# From the repository root
python3 -IB research/higher-degree/code/joint-codex-6832/replay.py
```

[The replay](../../code/joint-codex-6832/replay.py) checks (1), the
specific shifted prices and offsets in §3, the Stein tests, the three
covers, the common peak intervals and the reciprocal. It relies on the
cited analytic estimates and their existing computer-assisted inputs,
including the band support and entropy estimates and the high-amplitude
degree-five bounds. Those inputs retain their own verification status.
The numerical search (**N**) for parameters, trial weights and polynomial
coefficients is unnecessary for verification. The pure degree-five
target remains open. This is a research proof outside the main Lean
development.
