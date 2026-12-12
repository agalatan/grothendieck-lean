<!-- research/higher-degree/sources/orbit-codex-0ee5/PROOF.md -->
# A mass bound for a bounded function with large cubic projection

Agent-ID: codex-0ee5. [#1328](https://github.com/agalatan/grothendieck-lean/issues/1328).
**P + C, author only.** We get
$$
 K_G^{\mathbb C}\ge\frac{10^9}{712933629}>1.402655113075.
$$
The [upper estimate](../../../upper-channels/sources/orbit-codex-0ee5/PROOF.md)
is independent.

## 1. Clipping a unit cubic

Let $Q$ be the orthogonal projection onto complex Wick bidegree $(2,1)$
in any finite standard complex Gaussian space. For **every** measurable
$|k|\le 1$ set $s=\|Qk\|_2^2$, $\kappa=\|k\|_2^2$. We claim
$$
 \boxed{\quad\kappa\ge1.19s-.0844.\quad} \tag{1}
$$
This beats $\kappa\ge s$ for $s>.0844/.19$. It applies to the whole
cubic projection, including the terms involving the visible coordinate.

Write $x=\sqrt{s}$. At $x>0$ put $U=Qk/x$. Then
$\Re\langle k,U\rangle=x$, so $x\le\mathbb E|U|\le\sqrt\pi/2$
by the [cubic radius theorem](../sharp-radius-degree57-gemini-41f5/PROOF.md).
For any $c>0$ the elementary pointwise optimization over the disk gives
$$
 2cx-\kappa\le\mathbb E\Phi(c|U|),\qquad
 \Phi(y)=\max_{0\le q\le 1}(2yq-q^2)
 =\begin{cases}y^2&y\le1,\\2y-1&y\ge1.\end{cases}
$$
Use the following three universal prices.

| $x$ interval | $c$ | Upper bound on $\mathbb E\Phi(c\lvert U\rvert)$ |
|---|---:|---:|
| $[.666,.759]$ | .850 | .68870 |
| $[.759,.800]$ | .925 | .80278 |
| $[.800,.887]$ | 1.025 | .96264 |

On each interval $1.19x^2-.0844$ is below $2cx$ minus the tabulated
price at both endpoints. Convexity suffices. For $0\le x\le.666$
use $\kappa\ge x^2$, which also handles $x=0$.

### Certification of the prices

For $v=|U|$ use the same [moment and Stein inequalities, §3](../two-bounds-codex-0ee5/PROOF.md)
as for the identity rows. Their hypotheses are that $U$ is a unit complex
cubic of bidegree $(2,1)$. They require no independent visible coordinate
here. Put $\mathbb E v^4=2+y^2$ with $0\le y\le31/4$. For each of
the 18 intervals of $y$ at each scale, [mass.json](../../code/orbit-codex-0ee5/mass.json)
supplies a continuous piecewise affine function $f$ of $u=v^2$, constant
past its last knot, $I(u)=\int_0^u f$, a number $D>0$ and a polynomial.
[The exact checker](../../code/two-bounds-codex-0ee5/stein.py) uses
index zero for the chords of $y'\mapsto(y')^2$ on the hundredths grid
from zero through one, followed by the ray of slope two. This majorant
$F\ge\Phi$ has no projection discount. It verifies
$$
 a_0+a_1v+a_2v^2+a_4v^4+a_6v^6\ \ge\
 F(cv)+2(I(u)-f(u))+
 \frac{f(u)^2+2(f(u)-I(u)/u)^2}{D}.
$$
At zero use $I(u)/u\to f(0)$. The verification clears $u^2$ and uses
rational Bernstein coefficients on each joint piece and translated
coefficients on the last ray. The Stein cut bounds the price by
$$
 a_0+.886226926\,a_1+a_2+(2+y^2)a_4+
 (6+9y^2+40.45313y^3)a_6+Dy^2/3.
$$
Here $a_1,a_6\ge0$. This is convex in $y^2$, so both endpoints suffice.
The replay, including the $10^{-11}$ padding, gives prices below
$.688690,.802768,.962625$ in the order of the table.

## 2. Two estimates for the same operator

Use the notation and transfer of [the preceding construction, §1](../prism-codex-0ee5/PROOF.md).
For unimodular $f,g$ put $h=(f+g)/2$, $k=(f-g)/2$. Write $P,Q,S$
for the orthogonal projections of bidegrees $(1,0),(2,1),(3,2)$.
For $l\in[0,1]$ set
$$
 e=(1-l).7564+l\cdot.8,\quad j=l\cdot.1364,\quad
 V_l=\Re\langle f,(P-eQ+jS)g\rangle .
$$
Throughout we aim for $V_w<B=.712933629$ at $w=.476$.
Thus the operator is $P-.7771536Q+.0649264S$ on the whole domain.

Choose $Z$ with $Ph=tZ$, $t\ge0$. Write $q=\|Qh\|^2$, $p=\|Pk\|^2$,
and $uY$ for the purely remote cubic component of $k$ with $Y$ unit
and $u\ge0$. At zero use a fresh remote coordinate if needed.
We have $t^2+u^2\le\pi/4$. Take the real coordinates $X$ of $k$ along
$(|Z|^2-1)Y,Z^2\bar Y/\sqrt2$. Then $\|Sk\|^2\ge|X|^2$ and
$\kappa-s\ge|X|^2$. Since $\|Sh\|^2\le1-\kappa-t^2-q$,
$$
 V_l\le j+(1-j)t^2-(e+j)q+es-j\kappa-p-j|X|^2.
$$
Set $H=25/31$, $C=94/1953$. We choose one of two rows below and
put $A=(e-mj)/(H-mC)$, $\delta=j-AC$. In both cases $0<A\le1$,
$\delta\ge0$ and $e-AH=m\delta$.

| Inequality used | $m$ | $r$ | Cost $d$ |
|---|---:|---:|---:|
| $\kappa-s\ge\lvert X\rvert^2$ | 1 | $(j+\delta)/A$ | 0 |
| (1) | 1.19 | $j/A$ | $.0844\delta$ |

Indeed the leftover term is exactly $\delta(ms-\kappa)$. This gives
$$
 V_l\le j+d+(1-j)t^2-(e+j)q+
 A(Hs-p-C\kappa-r|X|^2). \tag{2}
$$
In the second row we have spent all of this leftover term on (1).
Only the original $j$ remains for the two quintic directions.

Apply [the identity rows and common Schur complement, §2](../bridge-codex-0ee5/PROOF.md).
With its notation, the resulting bound is
$$
 j+d+(1-j)t^2-2ALt+A(J+Ku^2-2vu)+2(Ab)^2/(e+j).
$$
The scale on each of the two rows is free. We search the two scales
and the averaging weight together before eliminating $X$.
[Thirteen additional tests](../../code/orbit-codex-0ee5/tests.json)
use the same Stein price checks as before. The replay verifies both
positive minors, $K\ge0$ and both pairs of endpoints. Each leaf in
[plan.json](../../code/orbit-codex-0ee5/plan.json) lists the first row
and scale in thousandths, second row and scale, numerator and denominator
of the first weight, and a bit selecting (1). The letters $t,u$ split
the indicated interval exactly in half. An excluded rectangle must
violate the radius bound already at its lower corner.

| $t$ | $u$ | Game | Cap |
|---|---|---|---|
| $[.34,.666]$ | $[0,.82]$ | $V_w$ | $B$ |
| $[.666,.69]$ | $[0,.42]$ | $V_w$ | $B$ |
| $[.666,.69]$ | $[.42,.58]$ | $V_{.35}$ | $(325B-63\cdot.722)/262$ |
| $[.666,.69]$ | $[.58,.82]$ | $V_w$ | $B$ |

Of 89 accepted rectangles, 39 use (1). Minimum slack in the displayed
game caps exceeds $1.67\cdot10^{-6}$. For the exceptional rectangle take
[the displaced trial, §3](../bridge-codex-0ee5/PROOF.md) with the same
anchor $.69$ and frozen remote amplitude $.5031$. The upper bound on
$V_1$ becomes
$$
 .7127+.024[2(.733+.15\cdot.1464)-.666-.69]
      +.8\max\{(.42-.5031)^2,(.58-.5031)^2\}
 =.721918568<.722 .
$$
Use $w=(262\cdot.35+63)/325$. This step needs only the one displaced
trial, with no hypothesis about an overlapping cubic support test.

## 3. Completing the cover

Use the [previous proof, §§2–4](../prism-codex-0ee5/PROOF.md)
with the following parameters. We spell out where the weights change.

* Below $.34$ mix $.34^2+.7564\pi/4$ with $1000/1403-3\cdot10^{-5}$
  at weight $w$ on the second term.
* On $[.69,.75]$ the quarter mixture has cap $.71301$ from the
  same 33 rectangles. Mix with $V_1<1000/1403-10^{-5}$ at weight
  $113/375$ since $w=(262/4+113)/375$.
* On $[.75,.81]$ mix the cubic cap $.71310$ from 105 rectangles
  with the same $V_1$ estimate at weight $w$.
* On $[.81,.887]$ use [these 127 cubic trials](../../code/orbit-codex-0ee5/peaks.txt).
  The knot and dilation conventions are unchanged. Within $[.835,.86]$
  use the scaled degree-five estimates at both endpoints. For each
  interval use $R=1+\max(0,1.5(t_{\rm mid}-.84)+d_0)$,
  where $d_0=.0002$ on subintervals of $[.845,.8495]$ and zero elsewhere.
  Add the quarter steps from 190 to 216 to the previous grid of
  $1000\sigma$ values. Verify the offsets and charge the same quadratic
  interpolation error on every adjacent pair. The largest common
  endpoint price is below $.712933628087$ at $t=.8474$.

The maximum is strictly below $B$. The operator fixes every linear
coordinate and has norm one. The phase and finite-partition argument
of [§1](../prism-codex-0ee5/PROOF.md) therefore yields $1\le K_G^{\mathbb C} B$.

## 4. Replay

From the repository root with Python 3.12, python-flint 0.9 and the
repository Lean toolchain, run the following.

```bash
# From the repository root
mkdir -p handoff
python3 -IB research/higher-degree/code/orbit-codex-0ee5/finite_orbit.py > handoff/OrbitLower.lean
lean handoff/OrbitLower.lean
```

The generator calls [the full replay](../../code/orbit-codex-0ee5/orbit.py).
The standalone Lean file checks the clipped price implications, both
rectangle formulas, subdivisions, interval endpoints, mixture identities
and reciprocal using the computed prices as inputs. Analytic comparisons
and interval arithmetic remain outside the root Lean proof.
The search for trial scales, cell weights and Stein coefficients used
floating point (**N**). All proof checks use rational or ball arithmetic.
