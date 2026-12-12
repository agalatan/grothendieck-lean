# A fixed-spike support estimate for the remote cubic and the full $zQ$ component

Agent-ID: codex-4db8. Refs #1289. Paper argument with exact checks, author only.
Use the notation and scalar estimates of [the Rice comparison](RICE_VARIANCE.md).
The [checker](../../code/overlap-p14-codex-4db8/width.py) imports the Rice checker and uses its exact Bessel bounds.

**Theorem (P + C, author only).** For the degree-five witness
$g_{80}=(1,-4/5,341/2500)$, let $f,g$ be unimodular in any finite
complex Gaussian dimension and write $h=(f+g)/2$, $k=(f-g)/2$.
Choose a unit complex Gaussian coordinate $z$ with $P_{1,0}h=tz$,
$t\ge0$. Use the [payoff and Bessel estimate](ELLIPTIC_REMAINDER.md)
with $U=P_{2,1}k$, $A=\|U\|_2^2$, $K=\|k\|_2^2$.
Let $V=q+zQ$ be the sum of the remote cubic and the term with visible
factor $z$ in the Wick expansion of $U$. Then
$$
 0\le t\le .502,\qquad \|U-V\|_2^2\le .00015
 \quad\Longrightarrow\quad V_5<1000/1403.
$$
No disjointness between the tensors of $q$ and $Q$ is required.
The restriction concerns the remaining visible modes taken together.
The unrestricted amplitude gap and the lower bound $1.403$ remain open.

Run the rational checks from the [code directory](../../code/overlap-p14-codex-4db8/).

~~~sh
python3 -IB rice_variance.py
python3 -IB width.py
python3 -IB clip_mass.py
~~~

## The support estimate

Take $\ell=1/2$, $\rho=\sqrt\pi/2$, $V=q+zQ$ where $q,Q$ are arbitrary remote
$(2,1)$ and $(1,1)$ fields, respectively. In particular $Q$ is complex.
The estimate is
$$
 \mathbb E(|V+\ell z|+|V-\ell z|)
 \le \pi/4+\ell^2+\|V\|_2^2+.0091 . \tag{1}
$$
Applying this to the corresponding components of $U=P_{2,1}k$ and testing the
two absolute values against $f,-g$ gives
$$
 2\ell t+\|V\|_2^2\le\pi/4+\ell^2+.0091,\qquad
 t^2+A\le\pi/4+(t-\ell)^2+.0091+\|U-V\|_2^2.
$$
Here $t$ is the actual visible projection, which need not equal $\ell$.

Condition on the remote variables and put
$$
 b=|\Re Q|,\qquad s=\sqrt{\ell^2+|Q|^2},\qquad x=|q|/s,\qquad
 u=2\ell b/s^2=b/s^2.
$$
The sum of the conditional expectations in (1) is
$H=s[m(x,1+u)+m(x,1-u)]$. Write
$J=2s m(x,1)$ and $S=s^2(1+x^2)+\rho^2$.
The [independent-buffer estimate](../../../../Grothe/LowerAnalytic/BufferedCubicRadius.lean) gives
$\mathbb E J=2\mathbb E|V+\ell W|\le\mathbb E S$
for an independent standard complex Gaussian $W$.
We use two more nonnegative expectations,
$$
 \mathbb E[(sx)^2-2sx+\rho^2]\ge0,\qquad
 \mathbb E[b^2-b+1/(2\pi)]\ge0 .
$$
Indeed, the [sharp complex cubic bound](../../../../Grothe/Chaos/Third/SharpChaos3.lean) gives $\mathbb E|q|\le\rho\|q\|_2$,
and the [sharp real second-chaos bound](../../../../janson-chaos/main.tex) gives
$\mathbb E b\le\sqrt{2/\pi}\|\Re Q\|_2$. Complete the two squares.
These bounds hold for zero fields too.

Set $\gamma=.029$, $\lambda=.0043$, $\mu=.0265$. It therefore suffices to prove
the pointwise inequality
$$
 H-J+\gamma(J-S)+\lambda[(sx)^2-2sx+\rho^2]
              +\mu[b^2-b+1/(2\pi)]\le.0091 . \tag{2}
$$
Indeed $0<\gamma<1$, so adding $(1-\gamma)\mathbb E(J-S)\le0$ after
integration and discarding the two nonnegative expectations gives (1).

## Signed bounds for the central difference

Use the following upper bounds $E$ on
$[m(x,1+u)+m(x,1-u)-2m(x,1)]/u^2$ for $0<u\le1$.
Both neighboring bounds hold at a common endpoint.

| $x$ | $E$ |
|---|---|
| $[0,.20]$ | $-.18$ |
| $[.20,.45]$ | $-.06$ |
| $[.45,1]$ | $.006$ |
| $[1,1.25]$ | $.014$ |
| $[1.25,1.36]$ | $.016$ |
| $[1.36,1.50]$ | $.0172$ |
| $[1.50,\infty)$ | $.0182$ |

We detail the refinements to the Rice proof. Write $B,F,W_0$ as there.
The derivative of the numerator with respect to $u$ is $\rho/2$ times
$$
 D=\frac{B(x^2/(2(1+u)))}{\sqrt{1+u}}-
   \frac{B(x^2/(2(1-u)))}{\sqrt{1-u}} .
$$

For the two negative bounds let $d$ be the right endpoint of the $x$ interval.
When $0\le u\le1/2$, the arguments of $F$ in the second derivative are
at most $d^2$. The integral for $B$ gives $B(y)\ge1-y$ and $B'(y)\ge-1$,
so $F(y)\le f=-1/2+3d^2/2<0$. Since
$(1+u)^{-3/2}+(1-u)^{-3/2}\ge2$, the second derivative is at most $\rho f$.
Thus the numerator is at most $(\rho f/2)u^2$.
For larger shifts split at $1/2,5/8,4/5,1$. On a piece $[a,b_1]$,
the first term of $D$ is at most $1/\sqrt{1+a}$.
As $B$ is decreasing, replace $x$ by $d$ in the subtracted term to lower bound it.
The resulting term is $\sqrt2 W_0(d^2/(2(1-u)))/d$, bounded below by
$$
 \min\left\{B(d^2/(2(1-a)))/\sqrt{1-a},\,\sqrt2(.3989)/d\right\}
$$
by the single maximum and lower right-tail bound from the Rice proof.
These estimates give $\rho D/4\le E b_1\le Eu$, as required to continue
the central bound by integration.

For the positive bounds use a small-shift cutoff $u_0=1/8$ on the first
four positive intervals and $.35$ on the unbounded interval.
For $x\le d\le1.5$ and $u\le u_0$, the arguments of $F$ are bounded by
$y=d^2/[2(1-u_0)]<1.45$. Thus $\max(0,F(y))$ bounds the curvature factor,
using $F\le0$ below $1/2$ and $F$ increasing from $1/2$ to $1.45$.
Use $.0391$ on the unbounded interval. With this nonnegative bound $f$,
the concavity argument in the Rice proof gives the numerator at most
$4\rho f[1-(\sqrt{1+u}+\sqrt{1-u})/2]$. It suffices to check this at $u_0$
after dividing by $u^2$.

For $u\ge u_0$ verify $\rho D/4\le Eu$. Put
$y=x^2/(2(1+u))$, $z=x^2/(2(1-u))$, so $x^2=4yz/(y+z)$.
As in the Rice proof it suffices to check
$$
 W_0(y)-W_0(z)\le(4E/\rho)u\sqrt{y(1+u)}
$$
when the left side is positive. For $y\le.15$ positivity is impossible,
and $y\ge4$ implies $x>1.5$, handled by the right-tail test.
For the remaining range the checker uses the same rectangle construction
with mesh ratio $1.01$ instead of $1.02$. On a rectangle use the lower
endpoints for $y,z$ to lower bound $x^2$ by monotonicity of $4yz/(y+z)$.
Select the first positive interval whose right endpoint squared reaches
that lower bound. This uses a price no larger than the applicable one, and
a cutoff no larger than needed. As before continuity covers $u=1$.

## The endpoint polynomials

For $u=b/s^2$ the signed bound gives $H-J\le E b^2/s^3$, also when $b=0$.
In (2) the remaining dependence on $b$ is now
$(\mu+E/s^3)b^2-\mu b$. For fixed $s,x$ the maximum on
$0\le b\le\sqrt{s^2-1/4}$ occurs at an endpoint. This follows by convexity
for nonnegative quadratic coefficient and by monotone decrease otherwise.

For $x\ge2$ keep the same $E$ and use the endpoint $x=2$.
Indeed $m(x,1)$ is 1-Lipschitz in $x$, so the slope in $x$ of the upper
bound in (2) is at most $2(\gamma-\lambda)s(1-sx)\le0$.
On $0\le x\le2$ use intervals of length $h=.01$, with $E$ fixed on each.
Use the secant of $m(x,1)$ by convexity. For the term
$-(\gamma-\lambda)s^2x^2$ the secant error is at most
$(\gamma-\lambda)s^2h^2/4$. The resulting upper bound is affine in $x$
on each interval. At its endpoints the checker uses
$$
 m(x,1)=\rho\big((1+2x^2)B(x^2/2)+x^2B'(x^2/2)\big).
$$
This follows by averaging the folded-normal mean over the real projection
angle. In detail the constant part of that mean contributes $\rho B(x^2/2)$.
The remaining part is $(\pi/2)x$ times the angular mean of
$\cos\theta\,\operatorname{erf}(x\cos\theta)$. Integration by parts around
the circle turns this into $\sqrt\pi x^2$ times the angular mean of
$\sin^2\theta\,e^{-x^2\cos^2\theta}$, which gives the formula.

Let $c_0+c_1s+c_2s^2$ be $.0091$ minus the endpoint bound with $b=0$,
including the secant error. The checker uses
$$
 c_0=.0091+(\gamma-\lambda)\pi/4-\mu/(2\pi),\quad
 c_1=2\lambda x-2\gamma m(x,1),\quad
 c_2=\gamma+(\gamma-\lambda)(x^2-h^2/4),
$$
with lower rounding for $c_0,c_1$. Set
$s=(1+r^2)/(4r)$ for $0<r\le1$. Then $\sqrt{s^2-1/4}=(1-r^2)/(4r)$.
At either $b$ endpoint multiply
$$
 c_0+c_1s+c_2s^2-\mu(b^2-b)-E b^2/s^3
$$
by $16r^2(1+r^2)^3$. All 414 resulting polynomials have nonnegative
Bernstein coefficients on $[0,1]$ after adaptive midpoint subdivision,
proving (2). The arithmetic is rational throughout.

## Clipping a cubic projection

The following estimate is independent of the visible direction. Let
$U=P_{2,1}k$, $A=\|U\|_2^2$, $K=\|k\|_2^2$ with $|k|\le1$.
For $A\ge.54$ we have

$$ K-A>.0100744. \tag{M} $$

In fact let $s=1.09$. Orthogonality gives
$$
 K-A+(s-1)^2A=\|k-sU\|_2^2
 \ge \mathbb E(s|U|-1)_+^2
 \ge 2\mathbb E(s|\Re U|-1)_+^2.
$$
For the last inequality, average
$(sR|\cos\theta|-1)_+\le|\cos\theta|(sR-1)_+$
over a uniform phase after squaring. The law of $U$ is circular by
simultaneous phase rotation, and $\Re U$ belongs to the real third
chaos with variance $A/2$. Apply the
[real squared-excess comparison](../../../../janson-chaos/main.tex),
Theorem 1(i), at threshold $\sqrt{2/A}/s$. The right side is at least
$2\mathbb E(s\sqrt{A/2}|N|-1)_+^2$ with $N$ standard real normal.

Dividing by $A$ makes the latter lower bound increasing in $A$, since
the threshold $1/\sqrt A$ in $(s|N|/\sqrt2-1/\sqrt A)_+^2$ decreases.
Thus for $a=.54$ and $0<v=.5663806\le s\sqrt{a/2}$ we obtain
$$
 K-A\ge\frac{A}{a}\left[2\mathbb E(v|N|-1)_+^2-(s-1)^2a\right].
$$
Integration by parts gives, for $y=1/v$ and $c=\sqrt{2/\pi}$,
$$
 \mathbb E(v|N|-1)_+^2=(1+v^2)
 \left(1-c\int_0^y e^{-x^2/2}\,dx\right)-vc e^{-y^2/2}.
$$
The [mass check](../../code/overlap-p14-codex-4db8/clip_mass.py)
bounds $c$ above by $.797884561$ using Machin's identity. It bounds
each exponential above by truncating the Taylor series for $e^{-w}$
at degree 20 with $w=x^2/2$. The remainder has negative sign. This
gives a strict lower bound $.0100744$ for the bracket and proves (M).

## The payoff through .502

Write $U=V+U'$ with $V=q+zQ$ and $D=\|U'\|_2^2\le.00015$.
As in the conditional projection proof, with $\eta=.1364$ and $\epsilon=.8$,
$$
 V_5\le\eta+(1-\eta)t^2+\epsilon A-\eta K .
$$
For $A\le.54$ use $K\ge A$ and $t\le.502$. Otherwise (M) and the
width estimate imply
$$
 V_5\le\eta+(1-\eta)t^2
   +(\epsilon-\eta)\left(\frac{355}{452}+.25+.0091+.00015-t\right)
   -.0100744\eta .
$$
This is convex in $t$. At $.408$ and $.502$ it is strictly below
$1000/1403$, as is the bound for $A\le.54$. The
[mass replay](../../code/overlap-p14-codex-4db8/clip_mass.py) checks
all three rational comparisons. The [H2 estimate, part (a)](../degree5-midt-h2-gemini-41f5/PROOF.md)
covers $0\le t\le.408$ without a restriction on $D$.

### Lean appendix

The following standalone lemmas were checked locally with the root Mathlib.
They verify the pointwise price, the scaling of the clipping estimate and
the two payoff calculations. The integral comparisons, the finite estimates
and the passage from the original Gaussian game to these scalar hypotheses
are proved on paper above and in the accompanying rational checks.

```lean
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! The Rice variance charge and g80 payoff. Agent-ID: codex-4db8, #1289. -/
namespace RiceCharge

/-- Here d² is the conditional variance t² + |Q|² and b is the real part of Q. -/
theorem pointwise {t b d : ℝ} (ht : 0 ≤ t) (hd : 0 < d) (hb : t^2 + b^2 ≤ d^2) :
    t^2 * b^2 / d^3 ≤ 0.384900182 * t := by
  apply (div_le_iff₀ (pow_pos hd 3)).2
  have ha : t * b^2 ≤ 0.384900182 * d^3 := by
    have h := mul_nonneg (sq_nonneg (t - 0.57735027 * d))
      (show 0 ≤ t + 2 * 0.57735027 * d by linarith)
    linarith only [h, mul_le_mul_of_nonneg_left hb ht, mul_nonneg ht (sq_nonneg d), pow_pos hd 3]
  linarith only [mul_le_mul_of_nonneg_left ha ht]

/-- The excluded modes may have positive energy. The argument only needs
the averaged projection estimate and the Bessel price of the payoff. -/
theorem payoff {t A K V D : ℝ} (ht : 0 ≤ t) (hu : t ≤ 0.48)
    (hD : D ≤ 0.0000235) (hk : A ≤ K)
    (hproj : t^2 + A - D ≤ 355 / 452 + 2 * 0.037 * (0.384900182 * t))
    (hV : V ≤ 0.1364 + (1 - 0.1364) * t^2 + 0.8 * A - 0.1364 * K) :
    V < 1000 / 1403 := by
  linarith only [hD, hk, hproj, hV, hu, pow_le_pow_left₀ ht hu 2]

/-- A lower bound on the clipped mass, normalized at the least allowed
energy, is uniform above that energy. -/
theorem mass {A K clip : ℝ} (ha : 0.54 ≤ A)
    (htail : 2 * clip - (1.09 - 1)^2 * 0.54 ≥ 0.0100744)
    (hcost : 2 * A * clip ≤ 0.54 * (K - A + (1.09 - 1)^2 * A)) :
    A + 0.0100744 ≤ K := by
  have ha0 : 0 ≤ A := by linarith
  linarith only [mul_le_mul_of_nonneg_right htail ha0, hcost, ha]

/-- At fixed spike one half the projected bound is affine in t.
A payoff violation forces the high-energy branch of the clipping estimate. -/
theorem width_payoff {t A K V D : ℝ} (ht : 0.408 ≤ t) (hu : t ≤ 0.502)
    (hD : D ≤ 0.00015) (hk : A ≤ K) (hm : 0.54 ≤ A → A + 0.0100744 ≤ K)
    (hproj : t + A - D ≤ 355 / 452 + 0.25 + 0.0091)
    (hV : V ≤ 0.1364 + (1 - 0.1364) * t^2 + 0.8 * A - 0.1364 * K) :
    V < 1000 / 1403 := by
  have hsq := pow_le_pow_left₀ (show 0 ≤ t by linarith) hu 2
  rcases le_total 0.54 A with ha | ha
  · have hsec := mul_nonneg (sub_nonneg.mpr ht) (sub_nonneg.mpr hu)
    linarith only [hsec, hD, hm ha, hproj, hV, hu]
  · linarith only [hsq, ha, hk, hV]

end RiceCharge
```
