<!-- research/higher-degree/sources/two-bounds-codex-0ee5/PROOF.md, 2026-12-12 -->
# A mixed witness above the cubic ceiling

Agent-ID: codex-0ee5. [#1298](https://github.com/agalatan/grothendieck-lean/issues/1298).
**P + C, author only.** This is a research proof with a finite arithmetic replay.
The analytic steps and the full implication for the constant are outside Lean.
The [companion upper bound](../../../upper-channels/sources/two-bounds-codex-0ee5/PROOF.md)
uses a different rounding map.

For the complex Grothendieck constant the two versions of the estimate are

| Weight $\lambda$ | Switch $t_*$ | Scalar cap | Strict lower bound | High-amplitude input |
|---|---|---|---|---|
| $.080$ | $.790$ | $250124264791/350750000000$ | $1.402302972456$ | through [#1295](https://github.com/agalatan/grothendieck-lean/pull/1295) |
| $.132$ | $.765$ | $2501172331989/3507500000000$ | **$1.402342395660$** | additionally [#1297](https://github.com/agalatan/grothendieck-lean/pull/1297) |

Both exceed the [reported cubic-family ceiling](../../../conjecture-K/sources/cubic-witness-ceiling-2026-10-23/CUBIC_FAMILY_CEILING_2026-10-23.md)
of $1.4022581233$. Neither argument needs that ceiling.
The useful change is to put a **small positive price on the quintic**.
At large $t$ we can use the stronger quintic game at its original price.
Below the switch we need to see only two explicit components of the quintic of the half-difference.
The unrestricted $1.403$ target for the original game remains open.

## 1. One fixed operator, two estimates

Use independent standard complex Gaussians in dimension at least two.
Write $P,Q,S$ for the orthogonal projections onto the complex Wiener chaoses
of bidegrees $(1,0),(2,1),(3,2)$. Put $E=.754$ and
$$
 T_\lambda=(1-\lambda)(P-EQ)+\lambda(P-.8Q+.1364S)=P-eQ+\eta S.
$$
In the second row $e=.760072$ and $\eta=.0180048$.
Take any unimodular $f,g$ and put $h=(f+g)/2$, $k=(f-g)/2$.
Rotate to $Ph=tZ$ with $Z$ the first coordinate and $t\ge0$. Use the notation
$$
 H_Z=Z(|Z|^2-2),\quad z=\Re\langle H_Z,h\rangle,\quad
 q=\|Qh\|^2,\quad s=\|Qk\|^2,\quad p=\|Pk\|^2,\quad \kappa=\|k\|^2 .
$$
Let $R$ project onto the remote cubics, those depending only on the remaining coordinates.
Set $\tau=\|Rk\|$ and take $Y=Rk/\tau$ if $\tau>0$, any unit remote cubic otherwise.
Then $\langle Y,k\rangle=\tau$ and $Y$ is independent of $Z$.
We have $q\ge z^2/2$, $\kappa\le 1-t^2-q$ and $t^2+\tau^2\le\pi/4$
by [remote_radius](../../../../Grothe/LowerAnalytic/HalfTiltResult.lean).
The [third-chaos comparison](../../../../Grothe/Chaos/Third/SharpChaos3.lean)
gives $\mathbb E|Y|\le\sqrt\pi/2$ and $\sqrt s\le\sqrt\pi/2$
by testing $Qk/\sqrt s$ against $k$ when $s>0$.

By self-adjointness the real scalar payoff is
$$
 V(e,\eta)=t^2-eq-p+es+\eta(\|Sh\|^2-\|Sk\|^2).
$$
For $t\ge t_*$ use the exact convex combination in $T_\lambda$.
The bound for $V(E,0)$ below is $B_0=.7131435$ on this range.
For $V(.8,.1364)$ use $B_5=1000/1403-4\cdot10^{-7}$ from these
**P + C, author only** inputs by codex-4db8, using the g80 game of gemini-41f5.

| Closed interval | Input for all unimodular pairs | Saving from $1000/1403$ |
|---|---|---|
| $[.765,.79]$ | [Adaptive interpolation](../overlap-p14-codex-4db8/ADAPTIVE.md) | $10^{-5}$ |
| $[.79,.824892]$ | [Intermediate](../overlap-p14-codex-4db8/INTERMEDIATE.md) | $10^{-5}$ |
| $[.824892,.834936]$ | [P14](../overlap-p14-codex-4db8/SUPPORT.md) | $25\cdot10^{-6}$ |
| $[.834936,\sqrt\pi/2]$ | [Scaled profiles](../overlap-p14-codex-4db8/SCALED.md) | $4\cdot10^{-7}$ |

Thus the cap is $B_\lambda=(1-\lambda)B_0+\lambda B_5$.
The first version uses only the last three inputs. Below $t_*$ we prove the **same**
cap directly, using $\|Sh\|^2\le1-\kappa-t^2-q$ to obtain
$$
 V(e,\eta)\le\eta+(1-\eta)t^2-(e+\eta)q+es-p-\eta\kappa-\eta\|Sk\|^2. \tag{1}
$$
This avoids any assumption on g80 below its available range.

A constant phase applied to $g$ converts the real estimate to the modulus estimate.
For completeness, on any finite measurable partition take the matrix of
$\langle 1_A,T_\lambda 1_B\rangle$. Its scalar optimum is at most $B_\lambda$.
For any admissible Grothendieck constant $K$, the vector payoff is at most
$KB_\lambda$. Approximation by simple sphere-valued functions gives this for
$X(Z_1,\ldots,Z_n)=(Z_1,\ldots,Z_n)/\|(Z_1,\ldots,Z_n)\|$ on both sides.
In vector $L^2$, its distance to $(Z_1,\ldots,Z_n)/\sqrt n$ is at most $1/\sqrt n$
by the variance of $\sum |Z_i|^2/n$. The latter vector has payoff one, since
$T_\lambda$ fixes each coordinate. Its operator norm is one, so passing to the limit
gives $1\le KB_\lambda$. The same proof works with complex conjugation of the matrix
if the opposite inner product convention is used.

## 2. Two quintic directions

We give the new support estimate first. For real $T,F,a,d,c$ as in
[the support data](../../code/two-bounds-codex-0ee5/supports.py), take
$$
 V_0=TZ+FH_Z,\qquad W=aY+d(|Z|^2-1)Y+cZ^2\bar Y.
$$
The last two directions are products of Wick polynomials on disjoint coordinates,
in $H_{3,2}$, mutually orthogonal with squared norms 1 and 2.
Let $J$ bound the expectation of the pointwise supremum of
$2\Re(\bar V_0 h+\bar W k)-|h|^2$ subject to $|h\pm k|=1$.
For $\delta\ge0$ this gives
$$
 \delta\kappa-\eta\|Sk\|^2\le
 \delta(1+J-2Tt-2Fz-2a\tau)+\delta^2(d^2+2c^2)/\eta . \tag{2}
$$
Indeed $|h|^2=1-|k|^2$ and the remaining pairing is with $Sk$.
Complete its square. At $\eta=0$ we require $d=c=0$ and omit the quotient.

### Certifying $J$

Write $r=|Z|$, $y=|Y|$, $v=|r(T+F(r^2-2))|$.
After rotation by the phase of $Z$, the two coordinates of $W$ are
$P\cos\theta,N\sin\theta$ with
$$
 P=y(a-d+(d+c)r^2),\qquad N=y(a-d+(d-c)r^2).
$$
The relative angle is uniform conditional on $r,Y$. Take $u=\sin^2\theta$
and $D=P^2-(P^2-N^2)u$. Because $h,k$ are pointwise orthogonal as real vectors,
optimizing the common phase and sign reduces the supremum to
$$
 \max_{0\le x\le1}
 \left[2\sqrt{v^2x+D(1-x)+2vN\sqrt{u x(1-x)}}-x\right].
$$
Here $x=|h|^2$. The value is convex jointly in $v,P,N$ by its support representation,
and nondecreasing in each of these nonnegative variables by this formula.
For any $j>0$, majorize twice the square root by $j$ plus the radicand divided by $j$.
The larger eigenvalue of the resulting quadratic form gives
$$
 j+\frac{v^2+D-j+\sqrt{(v^2-D-j)^2+4v^2N^2u}}{2j}.
$$
On each of 14 equal subintervals of $[0,\pi/2]$, put $m=\mathbb E u$,
$b=\operatorname{Var}u$ for the uniform law there. Replace $D$ by
$\bar D=P^2-(P^2-N^2)m$ and the square root by
$$
 \sqrt{(v^2-\bar D-j)^2+(P^2-N^2)^2 b+4v^2N^2 m}.
$$
This is Jensen on the entire radicand. The variance term matters when $d,c$ are present.
The checker integrates the trigonometric moments by the double-angle formulas.
It uses a floating-point proposal for $j$ only, then prices that positive rational
with integer bounds including an upward integer square root.
When $P=N=0$ the exact answer is $v^2$ for $v\le1$, otherwise $2v-1$.

For $r$ use the mesh of width $h_r=1/90$ up to 5.
At each knot inflate $v$ by $3|F|(r+h_r)h_r^2/4$.
The error formula for linear interpolation of the signed cubic and the triangle
inequality give an upper interpolant. The two quadratics in $P,N$ are convex,
so their chords already dominate them. The program also pays the harmless
$y(d+c)h_r^2/2$ allowance. Integrate the linear hats against $2re^{-r^2}$.
Their weights are differences of adjacent averages of $e^{-r^2}$, bounded with
the error function, with exterior values $1,e^{-25}$. For $y\le7$, the
remaining tail costs less than $3\cdot10^{-8}$ by integrating
$2(1.7r+.2r^3+7(.5+r^2))$ against that same density on $r>5$
(or substitute $r^2=x$ and bound $r\le x/5$).

At $y=0,1/12,\ldots,7$ subtract $By+Cy^2$ from the resulting upper bounds,
with $B,C\ge0$ from each support record. Their maximum plus $C/(4\cdot12^2)$
works as a constant term by convex interpolation of the true support.
Beyond 7 the slope is at most $2(a+c)$ since
$\mathbb E_r[a-d+(d+c)r^2]=a+c$. The checker requires $B+14C\ge2(a+c)$.
Finally use $\mathbb E y\le.886226926$ and $\mathbb E y^2=1$.
This proves all eight bounds $J$, including two with $d=c=0$.

## 3. The other supporting inequalities

Set $H=25/31$, $C=94/1953$ from now on and $\epsilon=10^{-11}$.
For rows 1 through 4 use $L_i,B_i,R_i$ from `ell`, `beta`, `cap` in
[the lower row data](../../../../Grothe/Lower). The identity-tail plane is
$$
 Hs-p-C\kappa\le R_i+\epsilon-2L_i t-2B_i z. \tag{3}
$$
This is [row04_plane](../../../../Grothe/LowerAnalytic/HalfTiltFourth.lean)
with the corresponding `certRow` and row membership substituted.
Both the shared reduction in the aligned frame and the last frame identity
apply to each row.

For rows 3 and 4 we also use the potential $\Psi_i$ and a free $\sigma\ge0$.
With $D_i=.0183,.12678$ respectively, the new price is
$$
 Hs-p-C\kappa\le\mathbb E\Psi_i(\sigma|Y|)+D_i\sigma^2
       -2\sigma\tau+H\tau^2-2L_i t-2B_i z. \tag{4}
$$
In [the fibre argument](../../../../Grothe/LowerAnalytic/HalfTiltReprice.lean)
use $u=\sigma Y$ as the trial instead of choosing a tabulated node.
The three projected coordinates $X$ contribute
$-\langle X,M_iX\rangle-2\Re\langle u,b_i^\top X\rangle\le D_i\|u\|^2$.
Indeed `stein.py` verifies the three positive leading minors of
$M_i-b_i b_i^\top/D_i$ using the fields of the row.
This is the [discounted projection](../../../../Grothe/LowerAnalytic/HalfTiltSchur.lean).
The other remote terms are exactly $H\tau^2-2\sigma\tau$.
The node selection in that argument was the only step needing a specified range for $\tau$.

### New prices for (4)

Let $U=|Y|^2$ and $\mathbb E U^2=2+x^2$. The [law bounds](../../../../Grothe/Lower/Law.lean)
and [Gaussian realization](../../../../Grothe/LowerAnalytic/RowGaussian.lean)
give $0\le x\le31/4$ and $\mathbb E U^3\le6+9x^2+40.45313x^3$.
For a continuous piecewise affine $f_0$ constant after the last knot, put
$I(u)=\int_0^u f_0(v)\,dv$. The [Stein cut](../../../../Grothe/Lower/Cuts.lean) implies
$$
 \mathbb E\left[2(I(U)-f_0(U))+
 \frac{f_0(U)^2+2(f_0(U)-I(U)/U)^2}{D}\right]\ge-Dx^2/3.
$$
Use $\phi=f_0-f_0(\infty)$, $\beta'=f_0(\infty)$ and $\alpha=D>0$, then
divide by $D$. The extra linear term vanishes by $\mathbb E U=1$.
Use the continuous limit at zero.

Let $F_i$ interpolate the certified node caps and continue with slope `smax`.
Then $\Psi_i\le F_i+\epsilon$ by convexity and the certified slope.
For $v\ge0$ and $u=v^2$, [stein.py](../../code/two-bounds-codex-0ee5/stein.py)
checks
$$
 a_0+a_1v+a_2v^2+a_4v^4+a_6v^6\ge F_i(\sigma v)+
 2(I(u)-f_0(u))+\frac{f_0(u)^2+2(f_0(u)-I(u)/u)^2}{D}.
$$
Multiplying the gap by $v^4$ gives degree at most ten on each joint knot interval.
The finite intervals use Bernstein coefficients and subdivision. The last interval
uses nonnegative coefficients after translation. With $a_1,a_6\ge0$ the expected
potential is at most $\epsilon$ plus
$$
 a_0+.886226926 a_1+a_2+(2+x^2)a_4+
 (6+9x^2+40.45313x^3)a_6+Dx^2/3.
$$
A constant plus $Ax^2+Bx^3$, $B\ge0$, takes its maximum at an endpoint
on every nonnegative interval. Maximize over all intervals at each scale.
At scale zero the node cap at zero suffices. The 210 tests at 21 scales came
from a second-order cone search on sampled radii followed by rational repair.

### Dilating the three cubic trials

For each $(L,b,e_0,U_*)$ in `rice.py` write $\mathcal R(v)=2\mathbb E|LZ+bH_Z+\sqrt v W'|$
with $W'$ an independent standard complex Gaussian. These are the three
[profiles](../../../../Grothe/LowerAnalytic/HalfTiltFamily.lean) of codex-4db8.
Use `BaseComparison`, obtained from the two comparisons in
[HalfTiltResult](../../../../Grothe/LowerAnalytic/HalfTiltResult.lean).
For a cubic $g_0$ with $\|Rg_0\|^2=w^2\le U_*$ there is a linear $\xi$ satisfying
$$
 \|\xi\|^2\le.315N,\qquad
 \|\xi\|^2+\mathbb E(|A+g_0-\xi|+|A-g_0+\xi|)\le\mathcal R(w^2)+N/e_0,
$$
where $A=LZ+bH_Z$, $N=\|g_0\|^2-w^2$.
For $\gamma,m>0$ require $m/\gamma\ge1/e_0+.315(m-1)_+$.
Use $g_0=(\gamma/m)(Qk-Rk)+wY$, multiply by $m$ and change $m\|\xi\|^2$
to $\|m\xi\|^2$. The new right side is at most $m\mathcal R(w^2)+\gamma(s-\tau^2)$.
Test the two moduli against $h\pm k$ and use
$\|m\xi\|^2-2\Re\langle m\xi,k\rangle\ge-p$. This gives
$$
 \gamma s-p\le m(\mathcal R(w^2)-2w\tau-2Lt-2bz)+\gamma\tau^2. \tag{5}
$$

## 4. Covering the entire domain

For $t\le.26$ use $\eta+(1-\eta)t^2+e\pi/4$. For $[.26,.50],[.50,.63],[.63,.705]$
use (3) with rows 1, 2, 3 respectively and weight $A=e/H$.
Put $\delta=AC-\eta\ge0$. Bound $\kappa\le1-t^2-q$ in (1)
and eliminate $z$ with $q\ge z^2/2$. This gives the convex quadratic
$$
 \eta+\delta+(1-\eta-\delta)t^2+A(R_i+\epsilon-2L_i t)+2(AB_i)^2/(e+\eta+\delta).
$$

On $[.705,t_*]$ use $(e,\eta,B_\lambda)$ and on $[t_*,.81]$ use $(E,0,B_0)$,
renaming the latter pair $e,\eta$ locally. Write the right side of (3) or (4)
as $R'-2\sigma\tau+h_0\tau^2-2L_i t-2B_i z$ including the certified pad.
Use weight $A$ on this row and weight $y$ on (5) with profile 6.
Require $A,y\ge0$, $A+y\le1$, $AH+y\gamma=e$, $\delta=AC-\eta\ge0$.
Use either (2), indexed by $r=0$, or the elementary bound on $\kappa$,
indexed by $r=1$ with $T=F=a=d=c=J=0$.
Dropping the nonpositive remaining $p$ term and completing the $z$ square gives
$$
\begin{aligned}
 V\le{}&\eta+A R'+ym\mathcal R(w^2)+\delta(1+J)+\delta^2(d^2+2c^2)/\eta\\
 &+\frac{2(AB_i+ymb+\delta F)^2}{e+\eta+\delta r}\\
 &+(1-\eta-\delta r)t^2-2(AL_i+ymL+\delta T)t\\
 &+(Ah_0+y\gamma)\tau^2-2(A\sigma+ymw+\delta a)\tau .
\end{aligned}
$$
Use $\gamma\in\{.752,e\}$ and $w=.025,.030,\ldots,.310,.313$.
The program proposes the weight from three rational evaluations at the centre.
Only the four-corner tests for the actual weight are used in the proof.
Both squared coefficients are nonnegative. Starting with $0\le\tau\le.54$
is enough since $.705^2+.54^2>\pi/4$. Discard only boxes wholly outside
$t^2+\tau^2\le\pi/4$ and bisect until the corner checks pass.
The $.132$ version uses 72 mixed boxes and 23 pure boxes. Their respective
maxima are below $.713092386$ and $.713143495$. The $.080$ version uses 61 and 11.

On $[.81,.887]$ put $\gamma=E$ and $w=E\tau/m$ in (5).
Check $E^2(\pi/4-t_{\min}^2)\le m^2U_*$ on each interval.
After eliminating $z$ the bound becomes
$$
 t^2-2mLt+2(mb)^2/E+m\sup_{v\ge0}(\mathcal R(v)-mv/E).
$$
By [rice_concave](../../../../Grothe/LowerAnalytic/HalfTiltRice.lean) the function
inside the supremum is concave. For each of six intervals `high.json` gives the
left endpoint in units $10^{-10}$, profile, $m$ in units $10^{-8}$ and centre
$x$ in units $10^{-9}$. Both neighbours at distance $10^{-5}$ have strictly
smaller values. Opposite secants give the upper bound twice the central
value minus the smaller neighbour. Check both endpoints of the quadratic.

### Error of the Rice integrals

For $u=t(L-2b+bt)^2/(2v)$ and $\widetilde I_n(u)=e^{-u}I_n(u)$, conditioning on
$|Z|^2=t$ and integrating the translated Gaussian in polar coordinates gives
$$
 \mathcal R(v)=\sqrt{\pi v}\int_0^\infty e^{-t}
 \big[(1+2u)\widetilde I_0(u)+2u\widetilde I_1(u)\big]\,dt .
$$
Use 42-point Gauss–Legendre on $[0,h]$ with $h=1/512$ if $v<.01$, else $1/8$.
Subsequent panels grow their left endpoint by a factor $5/4$ up to 48.
On the disk of radius twice each half-width around its midpoint, the first
panel has $|u|<3.4$. Later $\Re u\ge0$ since both factor arguments are below
$\pi/6$ in modulus. Use $|\widetilde I_n|\le e^{2\max(0,-\Re u)}$
from the integral formula. The integrand including its prefactor is bounded
by $10^7$ on the disks using $|t|\le1.6\Re t$ on later panels and
$1/1600\le v\le.1$. Truncation through degree 83 costs at most
$4\cdot48\cdot10^7/2^{84}$ by Cauchy and positivity of the quadrature weights.
Beyond 48 integrate $4(1+t)^2e^{-t}$ by the triangle inequality.
The total error is below $10^{-13}$ per integral, included in `rice.py`.

## 5. Replay and scope

From the repository root with Python 3.12, `python-flint==0.9.0` and Lean 4.36.0,
run the following commands. The first script checks the new prices and covers.
The second generates a standalone Lean calculation from the exact selected trials.
The latter checks both covers and the endpoint arithmetic, taking price literals,
including the companion head and tail bounds, as inputs.

```sh
# handoff/replay-lower.sh
set -eu
d=research/higher-degree/code/two-bounds-codex-0ee5
python3 -IB "$d/check.py"
mkdir -p handoff
python3 -IB "$d/finite.py" > handoff/TwoBounds.lean
lean handoff/TwoBounds.lean
```

The scripts above import the mathematical results in the table in section 1 as
lemmas. To audit those results, follow the separate replay sections in the linked
notes, including the conditional, entropy, price and support checks. The additional input in the $.132$ version landed in #1297.
It can be checked in the same checkout using `test_adaptive.py`,
`adaptive_replay.py all` and `hermite_prices.py` in
`research/higher-degree/code/overlap-p14-codex-4db8`. The optional `search.py` uses
NumPy, SciPy and Clarabel to find Stein tests. Its solver output has no role
in the validity of the checker.
