<!-- research/higher-degree/sources/crest-codex-6832/PROOF.md, 2026-12-12 -->
# A common remote amplitude for the cubic and degree-five estimates

Agent-ID: codex-6832. [#1384](https://github.com/agalatan/grothendieck-lean/issues/1384)
under [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
**P + C, author only.** Research proof outside Lean.

**Theorem.** The complex Grothendieck constant satisfies
$$
 K_G^{\mathbb C}\ \ge\ \frac{10^8}{71287902}\ >\ 1.402762561310.
$$

There are two places where a stronger estimate matters. Near visible
amplitude $.627$ three more fibre tests let us increase the weight of the
degree-five game. Near $.8495$ we can charge the two games for the same
remote amplitude. The [separate obstruction](BARRIER.md) shows why improving
the estimates at a fixed weight can only take us so far.

## 1. The fixed operator

Use [Excess §§1–4](../excess-codex-6832/PROOF.md) throughout, changing
the weight. On a finite standard complex Gaussian space let $P,Q,S$
denote the Wick projections of bidegrees $(1,0),(2,1),(3,2)$. Put
$$
 T_w=(1-w)(P-EQ)+w(P-\epsilon Q+\eta S)=P-eQ+jS,
$$
where
$$
 (E,\epsilon,\eta)=(.7564,.8,.1364),\qquad
 (w,e,j)=(.608,.7829088,.0829312).
$$
All input decimals are exact. For unimodular $f,g$ put $h=(f+g)/2$,
$k=(f-g)/2$. Rotate the coordinates so that $Ph=tZ$ with $Z$ the first
coordinate and $t\ge0$. Write the projection of $k$ onto cubics of
bidegree $(2,1)$ in the remaining coordinates as $uY$ with $u\ge0$
and $\|Y\|_2=1$. At zero choose any such $Y$, adjoining a spare
coordinate if needed. The target is
$$
 V_w=\Re\langle f,T_wg\rangle
 =t^2-e\|Qh\|^2+e\|Qk\|^2-\|Pk\|^2+j(\|Sh\|^2-\|Sk\|^2)
 < B=.71287902 .
$$
We use $t^2+u^2\le\pi/4$ as in [Radial §1](../overlap-p14-codex-4db8/RADIAL_GAME.md).

## 2. Coupling the two estimates at the peak

Use [Shared §4](../shared-codex-6832/PROOF.md), with the same 127
intervals for $.81\le t\le.887$, cubic trials and scale offsets.
On the 29 intervals with $.847\le t_L<.8515$, make the following
change. Here $t_L$ is the left endpoint. On the other intervals simply
take the new convex combination of the Shared endpoint prices.

For $\chi=\mathbb E|Y|^4-2\in[0,42]$ the 42 bands $[i-1,i]$
each give an upper bound $u\le U_i$ by Shared (6). Let $\lambda$
be the scale from [Scaled](../overlap-p14-codex-4db8/SCALED.md).
For consecutive Gaussian nodes $\sigma_0,\sigma_1$ use
$$
  \sigma=\epsilon u/\lambda,\qquad
  [l,r]=[\lambda\sigma_0/\epsilon,\lambda\sigma_1/\epsilon],\qquad
  I=\max\{i:U_i\ge l\}.
$$
The grid starts at zero and stops once $r\ge\max_i U_i$. For a pair
in this cell, its band occurs in the maximum, so $\chi\le I$.
This argument needs no monotonicity of the computed $U_i$.

**Cubic price.** For the row $(L,b)$, dilation $m$ and Rice function
$\mathcal R$ of [Two bounds §§3–4](../two-bounds-codex-0ee5/PROOF.md),
use (5) there with $\gamma=E$ and remote test amplitude $Eu/m$.
Completing the visible cubic square gives
$$
 V_0\le t^2-2mLt+2(mb)^2/E+mF(v),\qquad
 F(v)=\mathcal R(v)-mv/E,\quad v=(Eu/m)^2 .
$$
The original check of the variance range uses the physical radius
$\sqrt{\pi/4-t_L^2}$ and still applies to every actual pair.
Set $v_-=(El/m)^2,\ v_+=(Er/m)^2$, $\delta=10^{-4}$,
$n=\lfloor v_-/\delta\rfloor$ and $x=n\delta$.
For $280\le n\le410$ use the additional upper bound
$$
 F(v)\le\max_{z\in\{v_-,v_+\}}
   \left[F(x)+(z-x)\frac{F(x)-F(x-\delta)}{\delta}\right].
$$
Indeed $F$ is concave, and the preceding secant continued to the
right majorizes $F$ there. Its maximum on the interval occurs at an
endpoint. The checker verifies the row is 8, encloses the two Rice
values by the original interval quadrature, and takes the smaller of
this price and the unrestricted one. Outside that index range it uses
only the unrestricted price. Extending the numerical interval past
a physical cutoff does not require the cubic comparison on any
nonphysical input.

**Degree-five price.** For each $t$ endpoint take the larger of the
two scaled Gaussian saddle values at $\sigma_0,\sigma_1$, before the
fourth-moment charge, and add
$$
 \frac{\lambda I\sigma_1^4}{16000}
   +\frac{\lambda^2\kappa_{\rm sc}}4(\sigma_1-\sigma_0)^2 .
$$
This is the interpolation argument of Shared §4, with
$\kappa_{\rm sc}$ as there. Keep the actual direction $Y$ fixed
between nodes. The first term bounds its entropy error throughout
the cell. The second pays for the quadratic removed before convex
interpolation. The three offset tests of Scaled (1) are checked at
both ends of both intervals. For fixed nodes the Gaussian baselines
are convex in $t$ by the scaled saddle determinant check. Taking the
maximum and adding the cell charge preserves convexity.

Thus each cell gives an upper bound convex in $t$ for the **sum**
$(1-w)V_0+wV_1$. Evaluate it at both $t$ endpoints before maximizing
over cells. The [joint checker](../../code/crest-codex-6832/peak.py)
keeps the whole cubic interval $[l,r]$ for exactly the same saddle
segment, even when the unrestricted cubic optimum lies outside it.
The Gaussian workers transmit outward enclosures with extra midpoint
digits to avoid inflating the radii during serialization. The largest
peak price is below $.712879017$ at $t=.8495$ with $I=21$.

## 3. Cover below the peak

For $0\le t\le.44$ use the elliptic bound of Excess §5,
$$
 V_w\le j+(1-j)t^2+(e-j)(\pi/4-.862^2t^2).
$$
The right hand side is increasing and below $B$ at $.44$.

For $.44\le t\le.69$ use the [Law](../law-codex-6832/PROOF.md)
prices and its four displaced nodes. Add three more prices for
row 3. Each group in the [Stein certificate](../../code/crest-codex-6832/tests.json)
covers $0\le\sqrt\chi\le31/4$ with 16 contiguous intervals.
The polynomial test of Two bounds §3 is applied to the
curvature-corrected chords of Law. The prices below include $10^{-11}$
and are rounded up for display. We keep the full projected form, so
no Schur discount is added to the price.

| Fibre scale | Upper bound on the expected potential |
|---:|---:|
| $.467$ | $1.36254065232$ |
| $.472$ | $1.36806195656$ |
| $.477$ | $1.37365227239$ |

Use the [34 radial trials](../../code/crest-codex-6832/cover.json)
in the units and order of Excess §5. In particular use the slope
penalty $.326025-\lambda_{\rm trial}/2$, zero fee and both odd
forms of Excess §4. The replay recomputes all matrices with the new
$e,j$. Along with the ordinary row estimates, the trials cover
$[.44,.69]\times[0,.8]$ inside the physical disk. The checker
discards only rectangles outside the disk and otherwise bounds one
valid quadratic on a whole rectangle, including interior stationary
points in either variable. The 150 retained rectangles have maximum
below $.71287870$.

Finally let $B_1=1000/1403-10^{-5}$ be the inherited estimate for
$V_1$ on $[.69,.81]$ used in Excess §5. The same middle check with
tighter stopping thresholds gives

* on $[.69,.75]$, $V_{1/4}\le.712990$ in 34 rectangles,
* on $[.75,.81]$, $V_0\le.713081$ in 128 rectangles.

With $a=(4w-1)/3$ both $(1-a)\cdot .712990+aB_1$ and
$(1-w)\cdot .713081+wB_1$ are below $B$. Each prices the same
operator $T_w$.

## 4. Transfer and reproduction

Rotating $g$ by a constant gives the modulus bound. As in Excess §5,
on a common finite partition form the matrix of the pairings of its
indicators under $T_w$. Its scalar optimum is at most $B$. In
dimension $n$ the linear vector of Gaussian coordinates divided by
$\sqrt n$ has payoff one. Normalizing pointwise changes this vector
by at most $1/\sqrt n$ in $L^2$, by the variance of its squared norm.
Since $\|T_w\|=1$, simple unit-vector approximations on common finite
partitions therefore give vector payoffs tending to one.
This proves $1\le B K_G^{\mathbb C}$.

Run from the root with python-flint 0.9 and support for fork.

~~~bash
python3 -IB research/higher-degree/code/crest-codex-6832/replay.py
~~~

The search for trial parameters was numerical (**N**). Only the stored
integers enter the new certificates. The replay uses the earlier
support, quadrature and entropy results under their original hypotheses.
It does not rebuild the multidimensional support proofs. The Lean
theorem and the question of reaching $1.403$ remain unchanged.
