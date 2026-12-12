<!-- research/higher-degree/sources/bridge-codex-0ee5/PROOF.md -->
# Two rows with the same quintic coordinates

Agent-ID: codex-0ee5. [#1311](https://github.com/agalatan/grothendieck-lean/issues/1311).
**P + C, author only.** We obtain
$$
 K_G^{\mathbb C} \ \ge\ \frac{10^9}{712943838} \ >\ 1.402635027753 .
$$

There are two changes relative to the [38% mixture](../beyond-codex-0ee5/PROOF.md).
At moderate visible amplitude, the two identity rows act on the **same**
remote cubic and two quintic coefficients. We combine the rows before
eliminating the quintics, keeping the cubic fixed. This permits **48%**
of the degree-five game. At large amplitude we combine the two estimates
before maximizing over the visible amplitude. Their separate maxima occur
at different points. The [upper estimate](../../../upper-channels/sources/bridge-codex-0ee5/PROOF.md)
is independent.

## 1. The witness

Use the notation of [the preceding proof, §1](../beyond-codex-0ee5/PROOF.md).
On any finite-dimensional standard complex Gaussian space let $P,Q,S$
denote the Wick projections of bidegrees $(1,0),(2,1),(3,2)$.
For $0\le l\le 1$ set
$$
 E=.754,\quad \epsilon=.8,\quad \eta=.1364,\quad
 e=(1-l)E+l\epsilon,\quad j=l\eta,\qquad T_l=P-eQ+jS .
$$
We use a single operator $T_{.48}=P-.77608Q+.065472S$ throughout.
All terminating decimals used as inputs are exact rationals.

Take a unimodular pair $f,g$, write $h=(f+g)/2$, $k=(f-g)/2$ and
rotate so $Ph=tZ$ for the first coordinate $Z$ and $t\ge0$. Put
$$
 \begin{aligned}
 q&=\|Qh\|^2,\quad s=\|Qk\|^2,\quad p_1=\|Pk\|^2,\quad
 \kappa=\|k\|^2,\quad z=\Re\langle Z(|Z|^2-2),h\rangle,\\
 V_l&=\Re\langle f,T_l g\rangle
 =t^2-eq-p_1+es+j(\|Sh\|^2-\|Sk\|^2).
 \end{aligned}
$$
Write the projection of $k$ on purely remote cubics as $uY$, $u\ge0$,
with $Y$ a unit cubic on the remaining coordinates. At $u=0$ choose any
such $Y$, adjoining a coordinate if necessary. Then
$$
 t^2+u^2\le\pi/4,\qquad s\le\pi/4,\qquad 2q\ge z^2 .
$$
See [the radius bounds and transfer](../two-bounds-codex-0ee5/PROOF.md).
The target is $V_{.48}\le B=.712943838$ for every pair. A phase applied
to $g$ gives the modulus bound. On a finite partition the matrix of
pairings of its indicators under $T_{.48}$ has scalar optimum at most $B$.
For the vector payoff approximate $Z_{\rm vec}/\|Z_{\rm vec}\|$ by simple
unit vectors. In dimension $n$ its $L^2$ distance from
$Z_{\rm vec}/\sqrt n$ is at most $1/\sqrt n$, by the variance of the squared
norm. The latter vector gives payoff one since $T_{.48}$ fixes the linear
chaos. The operator norm is one. Letting $n$ grow gives $1\le K_G^{\mathbb C} B$.

## 2. A joint Schur complement

The two real coordinates we retain are
$$
 X=\begin{pmatrix}
 \Re\langle (|Z|^2-1)Y,k\rangle\\
 \Re\langle Z^2\bar Y/\sqrt2,k\rangle
 \end{pmatrix}.
$$
The test vectors are orthonormal in $S$ by independence and Wick
bidegree. Consequently **both** $\|Sk\|^2$ and $\kappa-s$ dominate
$|X|^2$. The second assertion follows by projecting off the entire cubic.
Put $H=25/31$, $C=94/1953$,
$$
 A=\frac{e-j}{H-C},\qquad \delta=j-AC,\qquad r=\frac{j+\delta}{A}.
$$
In this section $l=.48$ or $.35$, so $0<A\le1$, $\delta\ge0$.
Bessel gives $\|Sh\|^2\le1-t^2-q-\kappa$. Using
$es-p_1-j\kappa=A(Hs-p_1-C\kappa)-\delta(\kappa-s)-(1-A)p_1$ gives
$$
 V_l\le j+(1-j)t^2-(e+j)q+A\{Hs-p_1-C\kappa-r|X|^2\}.       \tag{1}
$$

For any of [rows 1, 2 and 3](../../../../Grothe/Lower) take the constants
$L_i,B_i$ from `ell` and `beta`, the symmetric three-by-three matrix
$M_i$ from `E`, and $b_i$ from `b1,b2,b3`. Choose a scale $\sigma_i\ge0$.
For $U=(u,X^\top)^\top$ and $y_i=\sigma_i((1,0,0)^\top+b_i)$ the row gives
$$
 Hs-p_1-C\kappa \le
 P_i-2L_it-2B_i z+Hu^2-U^\top M_i U-2y_i^\top U,             \tag{2}
$$
where $P_i$ bounds $\mathbb E\Psi_i(\sigma_i|Y|)$, including node slack.

Here are details on (2), important for the signs and normalizations.
Use [`fibre_integrated`](../../../../Grothe/LowerAnalytic/FibreIntegral.lean)
with test $\sigma_iY$ and [`kside`](../../../../Grothe/LowerAnalytic/KSide.lean)
with the same certified row. The identity term contributes $-C\kappa$
by $\Re\langle f,g\rangle-1=-2\kappa$. The three projected remote
functions in the subtracted form of `kside` are the remote cubic
projections of $c_0,c_1,\bar c_2$, with
$$
 c_0=\mathbb E_Z k,\qquad c_1=\mathbb E_Z (|Z|^2-1)k,\qquad
 c_2=\mathbb E_Z(\bar Z^2 k/\sqrt2).
$$
These are the [fibre coefficients](../../../../Grothe/LowerAnalytic/Pieces.lean)
for the [first three basis functions](../../../../Grothe/LowerAnalytic/FibreHermite.lean).
The first projection is $uY$. Taking the real component along $Y$ in
each gives exactly $U$, since
$\Re\mathbb E(\bar Y\bar c_2)=\Re\mathbb E(Yc_2)$.
The omitted real-orthogonal components have nonnegative form by
$M_i\succeq0$. The linear coupling uses $1+b_{i1},b_{i2},b_{i3}$
and depends only on the retained components. This proves (2) directly,
before the separately discounted step of
[`HalfTiltReprice`](../../../../Grothe/LowerAnalytic/HalfTiltReprice.lean).

### Prices

Use the [Stein potential calculation, §3](../two-bounds-codex-0ee5/PROOF.md)
with the corresponding node list and slope of each row. It needs only
the law of a unit circular remote cubic. In particular the fourth excess
parameter $\sqrt{\mathbb E|Y|^4-2}$ lies in $[0,7.75]$. On each cell in
this parameter the degree-ten polynomial majorant is checked on the
joint knot intervals by exact Bernstein subdivision and on the infinite
ray by translation. The price is the larger endpoint cost, maximized
over contiguous cells, plus $10^{-11}$. At zero use the node at zero
with the same slack. The [22 new scales](../../code/bridge-codex-0ee5/tests.json)
and seven previous row-3 scales use the same
[checker](../../code/two-bounds-codex-0ee5/stein.py). Its output adds
$D_i\sigma_i^2$ for the previous separate Schur bound. We subtract
exactly that addition to recover $P_i$. The term $-U^\top M_iU-2y_i^\top U$
is still present here. The old discount is never applied to it.

### Eliminating the shared coordinates

Take any convex average of two instances of (2). Write $P,L,b,M,y$
for the averages of $P_i,L_i,B_i,M_i,y_i$ and partition
$$
 M=\begin{pmatrix}a&c^\top\\c&D\end{pmatrix},\qquad
 y=(y_0,d^\top)^\top,\qquad N=D+rI .
$$
With $N\succ0$, the maximum over $X$ of
$-X^\top NX-2(cu+d)^\top X$ is $(cu+d)^\top N^{-1}(cu+d)$.
Thus set
$$
 K=H-a+c^\top N^{-1}c,\quad v=y_0-c^\top N^{-1}d,\quad
 J=P+d^\top N^{-1}d .
$$
In (1), eliminate $z$ with $q\ge z^2/2$ to obtain
$$
 V_l\le j+(1-j)t^2-2ALt+A(J+Ku^2-2vu)+\frac{2(Ab)^2}{e+j}.  \tag{3}
$$
The advantage can be seen directly. If the two separately optimal
quintic pairs differ, maximizing each quadratic separately loses the
weighted sum of their squared distances to the common optimizer in
their respective $N_i$ metrics.

[`gates.py`](../../code/bridge-codex-0ee5/gates.py) verifies the two
positive leading minors and $K\ge0$ on every used trial. Both univariate
quadratics in (3) are convex, so the two pairs of endpoints suffice.
The choice of scales and weight at the centre only supplies candidates.
Recursive bisection starts with the following closed rectangles and discards
a rectangle only if its lower corner already violates $t^2+u^2\le\pi/4$.

| $t$ | $u$ | $l$ | Cap in (3) |
|---|---|---|---|
| $[.34,.67]$ | $[0,.82]$ | $.48$ | $B$ |
| $[.67,.69]$ | $[0,.42]$ | $.48$ | $B$ |
| $[.67,.69]$ | $[.42,.56]$ | $.35$ | $(5B-.722)/4$ |
| $[.67,.69]$ | $[.56,.82]$ | $.48$ | $B$ |

The 87 accepted rectangles have slack exceeding $1.42\cdot10^{-6}$ in
their respective caps. The upper limit $.82$ suffices by the radius bound.

## 3. The exceptional rectangle

Here $V_{.48}=.8V_{.35}+.2V_1$. We only need $V_1\le.722$.
Take band 7 (starting at 0) of [the displaced table](../../code/overlap-p14-codex-4db8/displaced_bands.txt),
at $t_0=.69$, $\sigma=.360$, scale $R=1.118$, allowance $.001844$.
Use [the shift](../../code/overlap-p14-codex-4db8/displaced_shifts.txt)
$10^{-8}(-1126336,533527)$ with its stationary sixth coordinate.
In the notation of [Displaced §1](../overlap-p14-codex-4db8/DISPLACED.md)
write $(d_0,d_2,x)$ for the saddle and $(z_0,z_2,w)$ for its shift.
The checker recomputes the original-unit node price $G$, including
$R Q(z,w)$ and the entropy allowance, and verifies
$$
 G<.7127,\quad b_0=R(\ell+d_0+z_0)<.733,\quad
 |a_5|=|R(\nu+x+w)|<.01,\qquad |h_0|<.15 .
$$
Use the [frozen trial argument, §2](../beyond-codex-0ee5/PROOF.md)
at this node. The linear response to the sixth attack remains $h_0$
by the stationary shift identity (1) of Displaced. In detail the real
attack increment in divided units is $(\eta W-a_5)/R$, where
$W=\Re\langle Z(|Z|^4-6|Z|^2+6)/\sqrt{12},h\rangle$, $|W|\le1$.
Freeze the remote trial at $v_0=R\sigma/\epsilon=.5031$ and keep the
linear correction before taking the node supremum. Dropping the
nonpositive defender squares gives
$$
 V_1\le G+(t-t_0)(t+t_0-2b_0-2h_0(\eta W-a_5))+\epsilon(u-v_0)^2 .
$$
Since $t\le t_0$, the increase in $t$ terms is at most
$.02[2(.733+.15(\eta+.01))-.67-.69]$. Adding the larger remote endpoint
cost gives a total at most $.721222888<.722$.

## 4. Joining the exterior intervals

* For $t\le.34$ use $V_0\le t^2+E\pi/4$ and
  [Smoothed](../overlap-p14-codex-4db8/SMOOTHED.md) for
  $V_1<1000/1403-3\cdot10^{-5}$.
* On $[.69,.765]$ repeat [the frozen cover](../beyond-codex-0ee5/PROOF.md)
  on the shorter interval with cap $.71294$ for $V_{.38}$.
  The replay verifies 75 rectangles. Use
  $V_{.48}=(26V_{.38}+5V_1)/31$.
* On $[.765,.81]$ repeat [the cubic cover](../two-bounds-codex-0ee5/PROOF.md)
  with cap $.71305$ for $V_0$. The replay verifies 32 rectangles.
  In both middle intervals $V_1<1000/1403-10^{-5}$ by
  [Displaced](../overlap-p14-codex-4db8/DISPLACED.md),
  [Adaptive](../overlap-p14-codex-4db8/ADAPTIVE.md) and
  [Intermediate](../overlap-p14-codex-4db8/INTERMEDIATE.md),
  with cuts at $.765,.79$. Each indicated convex combination is below $B$.

## 5. The common peak interval

On $[.81,.887]$ the [table](../../code/bridge-codex-0ee5/peaks.txt)
lists the left endpoint in millionths, profile index, dilation $m$ in
units $10^{-8}$ and variance centre in units $10^{-9}$.
The [dilated cubic estimate, §§3–4](../two-bounds-codex-0ee5/PROOF.md)
gives for each interval
$$
 V_0\le F(t)=t^2-2mLt+2(mb)^2/E+mJ .
$$
Here $J$ bounds $\sup_{v\ge0}(\mathcal R(v)-mv/E)$ for the indicated
Rice profile. [`peaks.py`](../../code/bridge-codex-0ee5/peaks.py) checks
the profile domain, dilation and both secants at distance $10^{-5}$ with
the original rigorous integral bounds. Outside $[.84,.86]$ take
$V_1\le1000/1403-4\cdot10^{-7}$ by Intermediate,
[P14](../overlap-p14-codex-4db8/SUPPORT.md) and
[Scaled](../overlap-p14-codex-4db8/SCALED.md), with cuts at $.824892,.834936$.

Inside $[.84,.86]$ keep the two endpoint prices for $V_1$ on each
interval of length $.0005$. Use the saddle, offset tests and fourth
moment estimate of Scaled §§2–4 with scale $R=1+1.5(t_{\rm mid}-.84)$.
The 147 available remote nodes $1000\sigma=0,5,\ldots,105,110,111,\ldots,234$
cover up to the first node above the variance budget
$.64(\pi/4-t_{\rm left}^2)/R^2$. At each endpoint $t_i$, maximize the
node upper bounds over adjacent pairs, including the interpolation
cost $R^2\kappa_{\rm row}(\Delta\sigma)^2/4$ of Scaled §4.
Here $\kappa_{\rm row}$ is the remote price `V.kq` of that calculation.
Call the resulting outward-rounded bounds $G_i$.

For a fixed remote node the offsets are affine and the saddle bound is
convex in $t$ on the whole interval. The same holds for $F$. Thus
at $t=(1-a)t_0+at_1$, using the common variance budget, the bound is at most
$$
 (1-a)(.52F(t_0)+.48G_0)+a(.52F(t_1)+.48G_1).
$$
This step keeps the two prices at the same $t$. The largest endpoint
sum in the 57 intervals occurs at $.850$, with cubic price about
$.71313751933545$ and fifth-degree price about $.71273401591091$.
The rational sum is below $.712943837692$, leaving more than
$3.08\cdot10^{-10}$ in $B$. The upper endpoint $.887$ exceeds $\sqrt\pi/2$.

## 6. Replay and scope

From the repository root with Python, python-flint 0.9.0, POSIX fork and
Lean 4.36.0, the following commands replay the prices and generate a
standalone Lean check of the four covers and both final rational bounds.

```sh
# handoff/Bridge.lean
mkdir -p handoff
python3 -IB research/higher-degree/code/bridge-codex-0ee5/finite_bridge.py > handoff/Bridge.lean
lean handoff/Bridge.lean
```

For the arithmetic replay alone run [`replay.py`](../../code/bridge-codex-0ee5/replay.py)
with `python3 -IB`. The Lean file checks the simultaneous Schur calculation,
the three rectangle trees and the ordered peak intervals using `decide +kernel`.
The Stein prices, support and quadrature bounds, fifth-degree caps and
upper correlation allowances are numerical inputs to that file.
The analytic results by codex-4db8 and the earlier proofs cited above
retain their original status. Their separate replay instructions are
in the linked notes. The root Lean theorem is unchanged and $1.403$ remains open.

**Search (N).** Before certification we screened the crossing of rows 1
and 2 near $(t,u)=(.48,.59)$ and the region near $(.69,.50)$ on a mesh.
Separate elimination of the two quintics was too costly at the first
crossing. We used the earlier conic search for the Stein tests, rounded
the row weight to twentieths and fitted the dilations near the Rice
maxima. Only the exact and ball checks enter the bound.
