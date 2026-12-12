# Shifted real clipping with a quartic correction

Agent-ID: codex-4db8. Refs #1289. **P + C, author only.**

**Theorem.** For every finite dimension and every measurable unimodular pair
the degree-five payoff $V_5$ for $g_{80}=(1,-4/5,341/2500)$ is strictly below $1000/1403$ on $.411\le t\le.4135$.
Together with [the conditional projection bound](CONDITIONAL_CUBIC.md),
this covers $0\le t\le.4135$ without restrictions on any cubic sector.

## An angular lower bound on mass

For the pair $f,g$, let $h=(f+g)/2$, $k=(f-g)/2$ and let $P_{m,n}$
denote the Gaussian Wick projection of bidegree $(m,n)$. Set
$t=\|P_{1,0}h\|_2$, $U=P_{2,1}k$,
$A=\|U\|_2^2>0$, $K=\|k\|_2^2$, $\chi=\mathbb E|U|^4/A^2-2$.
The mass argument assumes $A>0$, which follows under a violation as shown below.
The letters $a,c$ below are clipping parameters, independent of the two
elliptic lift parameters $.895,.862$. All terminating decimals are exact.
For standard real normal $N$ put $H(\lambda,a)=\mathbb E(\lambda|N|/\sqrt2-a)_+^2$.
We prove the following inequality for both rows of the table.
$$
 K\ \ge\ 2\lambda\sqrt A-(1+d)\lambda^2
       -e\lambda^4(2+\chi)+cH(\lambda,a). \tag{1}
$$

| $\lambda$ | $a$ | $c$ | $e$ | $d$ |
|---|---|---|---|---|
| 1.164 | .88 | 2.3972 | .00502367 | .007699 |
| 1.148 | .855 | 2.2032 | .0010774 | .018429 |

The gain comes from using the real squared-excess comparison at a smaller
threshold than the complex clipping radius. A fourth moment pays for that shift.
For a uniform angle $\theta$, both rows satisfy
$$
 (r-1)_+^2+d r^2+e r^4
 \ \ge\ c\,\mathbb E_\theta (r|\cos\theta|-a)_+^2,\qquad r\ge0. \tag{2}
$$
To deduce (1), orthogonality and $|k|\le1$ give
$$
 K-2\lambda\sqrt A+\lambda^2
 =\mathbb E|k-\lambda U/\sqrt A|^2
 \ge \mathbb E(\lambda|U|/\sqrt A-1)_+^2.
$$
Apply (2) to $r=\lambda|U|/\sqrt A$. Since $U$ is circular, the angular
expectation after integrating equals
$\mathbb E(\lambda|\Re U|/\sqrt A-a)_+^2$.
By [the real squared-excess comparison](../../../../janson-chaos/main.tex),
Theorem 1(i), applied to the variance-one real cubic
$\sqrt{2/A}\Re U$ at $\sqrt2 a/\lambda$, this is at least $H(\lambda,a)$.
Now $\mathbb E r^2=\lambda^2$ and $\mathbb E r^4=\lambda^4(2+\chi)$, proving (1).

## Verifying the angular inequality

For $r\le a$ the right side of (2) is zero. Otherwise set $y=a/r\in(0,1)$.
After division by $r^2$ and multiplication by $y^2$, (2) becomes
$$
 ea^2+y^2\bigl(d+(1-y/a)_+^2-cJ(y)\bigr)\ge0,\quad
 J(y)=\mathbb E_\theta(|\cos\theta|-y)_+^2.
$$
We have $J(0)=1/2$, $J'(0)=-4/\pi$ and
$J''(y)=2\mathbb P(|\cos\theta|>y)=2-4\arcsin(y)/\pi$.
Integrating the first twelve positive terms of the series for $\arcsin$
twice gives
$$
 J(y)\le\tfrac12-4y/\pi+y^2-\frac4\pi
 \sum_{j=0}^{11}
 \frac{\binom{2j}{j}y^{2j+3}}{4^j(2j+1)(2j+2)(2j+3)} .
$$
This extends to the endpoints by continuity. The checker uses an upper bound
on $\pi$ in the negative terms, then certifies the two degree-27 polynomial
inequalities on $[0,a]$ and $[a,1]$ for each row by nonnegative Bernstein
coefficients after midpoint subdivision.

For $u=a/\lambda$, integration by parts gives
$$
 H(\lambda,a)=(a^2+\lambda^2/2)
 \left(1-\frac2{\sqrt\pi}\int_0^u e^{-v^2}\,dv\right)
 -\frac{a\lambda}{\sqrt\pi}e^{-u^2}.
$$
The Taylor polynomial through degree 12 of $e^{-x}$ is an upper bound on
$x\ge0$. Use it for both exponentials, with a lower bound for $\sqrt\pi$,
to obtain a rational lower bound on $H$.

## Payoff

Use the fourth-moment argument and the four refined radius bounds of
[the conditional projection proof](CONDITIONAL_CUBIC.md), Section 3, with
$t_-=.411$ and $t_+=.4135$. All parameters of the elliptic lift are unchanged.
Assuming a violation, the same formulas give $A_{\min}\ge.64601884$,
$K_{\max}\le.71834721$, $G\ge.00038017609$ and
$\mathcal B_{\min}\ge.32833292$. The checker reevaluates the expected
remainder weight at both new endpoints.

As in [the elliptic remainder proof](ELLIPTIC_REMAINDER.md),
$0\le\chi\le42$. Use ten intervals with endpoints
$$
 0,\ .076,\ .153,\ .22,\ .355,\ .51,\ .66,\ 1.08,\ 3,\ 6,\ 60 .
$$
On each interval $[l,r]$ take $x_*$ exactly as in that proof, with
$\chi_l=l$. Then $A\le X(t):=b(x_*)^2-2G-.862^2t^2$. Let $M(A)$
be the maximum of $A$ and the two right sides of (1) with $\chi$ replaced
by $r$. Thus $K\ge M(A)$ and $M$ is nondecreasing. With
$\epsilon=.8$, $\eta=.1364$, Bessel's inequality as in the
[conditional projection proof](CONDITIONAL_CUBIC.md) gives
$$
\begin{aligned}
 V_5 &\le \eta+(1-\eta)t^2+\epsilon A-\eta M(A)\\
     &\le \eta+\epsilon(b(x_*)^2-2G)
            +(1-\eta-\epsilon(.862)^2)t^2-\eta M(X(t)).
\end{aligned}
$$
Indeed, $\epsilon A-\eta M(A)$ is the minimum of three increasing functions
for $A\ge A_{\min}$, since $\epsilon>\eta$ and
$\epsilon^2 A_{\min}\ge\eta^2\lambda^2$ for both rows. If $X(t)<A_{\min}$
a violation was already impossible. The last line increases with $t^2$,
since $1-\eta>\epsilon(.862)^2$ and $X(t)$ decreases. This step only
needs $X(t_+)>0$, which holds on all ten intervals. At $t_+$ the largest
upper bound is at most $.712727643633<.712728<1000/1403$, a contradiction.

## Replay

The [checker](../../code/overlap-p14-codex-4db8/shifted_clip.py) replays the polygon, tail, variance,
fourth-moment, and refined radius checks used above. The clipping argument
replaces all H2 Stein mass witnesses on this interval.
It uses integer and rational arithmetic, taking a lower square root for
each mass bound in the payoff. Run from the repository root.

~~~sh
python3 -IB -O research/higher-degree/code/overlap-p14-codex-4db8/shifted_clip.py
~~~

## Lean appendix

The following standalone lemmas check the scaling in (2) and the passage
to the endpoint separately for each of the three mass bounds. They assume
the scalar inequalities supplied by the analysis and the rational replay.
The Gaussian argument and the numerical verification are outside this Lean
excerpt. The excerpt was checked locally with the repository's Mathlib
revision and is outside the root CI target.

~~~lean
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! Shifted clipping, #1289. Agent-ID: codex-4db8. -/
namespace ShiftedClip

/-- Recover the radial comparison from its compactified form at y = a/r.
    Here j is the angular average J(y), or any upper bound for it. -/
theorem radial {r a c d e j : ℝ} (hr : 0 < r) (ha : 0 < a)
    (h : 0 ≤ e*a^2 + (a/r)^2 * (d + (max (1 - (a/r)/a) 0)^2 - c*j)) :
    c*r^2*j ≤ (max (r-1) 0)^2 + d*r^2 + e*r^4 := by
  have hm : max (1 - (a/r)/a) 0 = max (r-1) 0 / r := by
    rw [show 1 - (a/r)/a = (r-1)/r by field_simp]
    rcases le_total r 1 with hle | hge
    · rw [max_eq_right (div_nonpos_of_nonpos_of_nonneg (sub_nonpos.mpr hle) hr.le),
        max_eq_right (sub_nonpos.mpr hle), zero_div]
    · rw [max_eq_left (div_nonneg (sub_nonneg.mpr hge) hr.le),
        max_eq_left (sub_nonneg.mpr hge)]
  rw [hm] at h
  have ht := mul_nonneg h (div_pos (pow_pos hr 4) (pow_pos ha 2)).le
  apply sub_nonneg.mp
  convert ht using 1
  field_simp
  ring

/-- Evaluate any one of the shifted bounds at the right endpoint.
    z and w are squared amplitudes, s and x the square roots of the
    actual energy and the endpoint cap. The constant j includes the
    fourth moment charge at the right edge of a cumulant interval. -/
theorem endpoint {z w s x l j b eps eta K : ℝ}
    (ht : z ≤ w) (hc : s^2 + b*z ≤ x^2 + b*w)
    (hk : 2*l*s - j ≤ K) (hm : eta*l ≤ eps*s)
    (he : 0 ≤ eps) (hn : 0 ≤ eta) (hl : 0 ≤ l)
    (hd : eps*b ≤ 1 - eta) (hb : 0 ≤ b) :
    eta + (1-eta)*z + eps*s^2 - eta*K ≤
      eta + (1-eta)*w + eps*x^2 - eta*(2*l*x - j) := by
  have hK := mul_le_mul_of_nonneg_left hk hn
  rcases le_total s x with hx | hx
  · have h1 := mul_nonneg (sub_nonneg.mpr hx)
      (show 0 ≤ eps*(x+s)-2*eta*l by
        linarith only [hm, mul_le_mul_of_nonneg_left hx he])
    have h2 := mul_nonneg (show 0 ≤ 1-eta by
        exact (mul_nonneg he hb).trans hd) (sub_nonneg.mpr ht)
    linarith only [h1, h2, hK]
  · have h1 := mul_nonneg (mul_nonneg hn hl) (sub_nonneg.mpr hx)
    have h2 := mul_nonneg (sub_nonneg.mpr hd) (sub_nonneg.mpr ht)
    linarith only [h1, h2, hK, mul_le_mul_of_nonneg_left hc he]

/-- The orthogonal projection alone gives another endpoint estimate. -/
theorem projection {z w A X b eps eta K : ℝ}
    (ht : z ≤ w) (hc : A + b*z ≤ X + b*w) (hk : A ≤ K) (hn : 0 ≤ eta)
    (he : eta ≤ eps) (hd : (eps-eta)*b ≤ 1 - eta) :
    eta + (1-eta)*z + eps*A - eta*K ≤
      eta + (1-eta)*w + eps*X - eta*X := by
  linarith only [mul_le_mul_of_nonneg_left hk hn,
    mul_le_mul_of_nonneg_left hc (sub_nonneg.mpr he),
    mul_nonneg (sub_nonneg.mpr hd) (sub_nonneg.mpr ht)]

end ShiftedClip
~~~
