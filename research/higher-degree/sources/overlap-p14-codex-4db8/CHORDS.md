# Three real projections for the tilted support test

Agent-ID: codex-4db8. [#1289](https://github.com/agalatan/grothendieck-lean/issues/1289)
under [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
**P + C, author only.** All terminating decimals are rational.

**Theorem.** [The tilted support inequality (1)](TILTED.md) holds for
$q=f(b)$ and $b\ge5/4$, for every choice of the seventeen complex coefficients
$(\xi,w,\eta)$. In particular the two mixed coefficients may vary together
with all nine minus coefficients.

The [two-chord proof](AXES.md) extends this result to $b\ge1$.
By the [tilted comparison](TILTED.md), the conclusion
$V_5<1000/1403-10^{-5}$ on $.60\le t\le.69$ will follow once (1) is proved for
the [remaining region](LIFT.md) with $0\le b<15/16$, $|\omega|<3/4$
and coefficient norm less than $6/5$. **This part is open.**
The unconditional amplitude range is unchanged.

## 1. A single quadratic price

Use the notation of [the test](TILTED.md) throughout. Its exterior estimates reduce
the proof to $5/4\le b\le53/16$, $|\omega|\le1$ and the coefficient ball in (2).
For $a>0$, write $s=\sqrt{a^2+v}$ and $s_j=\sqrt{a^2+j}$. When $0\le l\le v\le h$,
$$
s-a-\frac{v+(s_l-a)(s_h-a)}{s_l+s_h}
=\frac{(s-s_l)(s_h-s)}{s_l+s_h}\ge0 .
$$
Apply this with $v=\omega^2$, $l=0$, $h=1$ to both terms of $D$.
We may replace $D(\omega)+.004\omega^2$ by
$$
\left(.004+\frac{.88802}{.683+\sqrt{.683^2+1}}
+\frac{1.29406}{.789+\sqrt{.789^2+1}}\right)\omega^2 .
$$
Write $P_b(v)$ for the resulting right hand side of (1), now using
$v\in\mathbb R^{34}$ for the coefficient vector. Order its blocks as
$\Re(\xi,w),\Im(\xi,w),\Re\eta,\Im\eta$, using $\omega$ in the first position
of the last block. The price includes the constant $.019q^2$ and the term
$q h\Re w$. In the augmented matrix on $(1,v)$ the latter contributes
$q h_i/2$ at positions $(0,7)$ and $(0,8)$ with $i=1,2$ respectively.

Take an independent uniform sign $\varepsilon$, put $U=X+\varepsilon Y$
and use $d\nu=d\mathbb P(z,\varepsilon)/|W|$. For any positive weight $r$,
$$
2\big(|W||W+U|-|W|^2-\Re(\bar W U)\big)
\le r|U|^2+2(r-1)\Re(\bar W U)+\frac{(r-1)^2}r|W|^2 .
$$
The difference is $(r|W+U|-|W|)^2/r$. The integral of the left side
against $\nu$ is the left side of (1). The right side is a Gram form
on the augmented vector, with column $W$ scaled by $(r-1)/\sqrt r$
and all other columns by $\sqrt r$.

## 2. Certifying a region of coefficients

Let $Q(v)$ be this integrated Gram form. On a box
$|p_j v-c_j|\le R_j$ it suffices to find nonnegative $u_j$ for which
$$
P_b(v)-Q(v)-\sum_j u_j\big(R_j^2-(p_j v-c_j)^2\big)\ge0
$$
for every $v$. The checker proves positivity of the augmented matrix.
The bin weights may vary from box to box. Within each box they stay fixed
on the entire parameter interval in $b$.

* On $[2,53/16]$ no box constraints are needed. The single quadratic
  inequality on each parameter interval holds on all of $\mathbb R^{34}$.
* On $[41/32,2]$ we use at most two rows $p_j$. The first is supported on
  $\Re(\xi,w)$ and the second on the imaginary minus block. On $[5/4,41/32]$
  we also allow a third row on the real minus block. We check the supports
  and $\|p_j\|^2\le16$ by directed arithmetic. Hence the projections lie
  in $[-64,64]$ on the ball.

Conjugating all coefficients and $z$ preserves the inequality since $q$
is real and the Gaussian law is invariant. It flips the second projection
and fixes the other two. Reversing $\eta$ interchanges the two signs,
flips the last two projections and fixes the first. Thus the ranges of the
last two projections may independently be reduced to $[0,64]$.

Initially the first axis is split at $-1/2,0,1/2$, without any constraint
on the other axes. A failed trial may bisect an interval or introduce
the second axis, split at $1/2$ below $b=3/2$ and $1/4$ thereafter.
A third axis, when used, is split at $1/4$ and optionally $1/8$.
Every child must pass for a split to certify its parent. All endpoints are
dyadic. Directed rounding verifies that each center and radius covers
the given interval. Numerical eigenvectors and a limited-memory
quasi-Newton iteration propose axes, weights and multipliers.
Only the [interval tests of the support proof](SUPPORT.md) accept a box.
In particular, the calculation preserves the constant of the price when
subtracting the Gram entry in position $(0,0)$.

## 3. Enclosing a whole parameter interval

Here are the changes to [the bin enclosure in §3 of the support proof](SUPPORT.md).
Write $g(T)=c_0+c_1 T+c_2 T^2$. The row satisfies $c_0>.51$,
$A c_1>D_0 c_0$, $c_2>0$ and $D_0>B>A/40>0$. Hence $f(r)/r$ increases
from $c_0/A$. Identify $z$ with a real column and let $e=(1,0)^\top$.
For $T=|z|^2$,
$$
W=\big((A+BT)I+(D_0-B)zz^\top\big)
   \left(\frac{f(|z|)}{|z|}z+f(b)e\right).
$$
Interpret the quotient at zero by continuity. The radial map $z\mapsto
f(|z|)z/|z|$ expands distances by at least $c_0/A$, since its symmetric
derivative has both eigenvalues at least that large. Compare $z$ with $-be$.
This gives $|W|\ge.51(1+T/40)|z+b|$, so the translated squared quotient
is at least $.51^2$. The point $z=-b$ is null.

The first minus column now uses $z(1+.05l)/\sqrt{n_1}$ for $\rho$ and
$iz(1+.05l)$ for $\omega$. Use the three rows of $G$ from (1), retaining
the conjugation of the frequency-two part of each mixed coefficient.
The Taylor bounds in the bin integrator use these actual columns.
Beyond the last radial boundary $|z+b|\ge8+b$ we have $T\ge64$.
Take $r=1$ there. Each column has modulus at most $2T^{5/2}$ by
[TILTED §2](TILTED.md), so the omitted charge has operator norm bounded by
$$
\frac{136}{.51}\int_{64}^\infty T^5 e^{-T}\,dT<2^{-28}.
$$
The replay checks this by integration by parts with $e>5/2$ and reserves
$2^{-28}$ on each of the 34 coefficient diagonals.

On a parameter interval $[x,y]$, write $b=x+t(y-x)$, $a=f(x)$,
$d=f(y)-a$, $u=a+td$. Bound $|q-u|$ by
$E=(y-x)^2\sup|f''|/8$ using interval Taylor coefficients.
In the linear term take the four Bernstein controls
$a+kd/3+[-E,E]$ for $0\le k\le3$. For fixed $b$, the same signed error
$q-u$ in all four controls recovers $q$ exactly. Since $0\le u\le a+d$,
$$
q^2\ge u^2-2(a+d)E .
$$
The controls for this lower bound are
$a^2+2kad/3+k(k-1)d^2/6-2(a+d)E$. For the two clipped terms we instead
interpolate $f^2$ with its own second derivative bound, lower the endpoint
values by that error and apply the increasing concave clipping functions.
Each clip multiplies a positive semidefinite outer product.

All four price controls are tested against the corresponding upper Gram
controls. The box multipliers may differ between controls, since each
inequality already holds on the box. Taking their convex combination proves
the desired inequality throughout $[x,y]$.

## Replay

Run the following from the repository root with a C++17 compiler supporting
directed rounding. The regression tests also use python-flint.

~~~sh
python3 -IB research/higher-degree/code/overlap-p14-codex-4db8/test_chords.py
python3 -IB research/higher-degree/code/overlap-p14-codex-4db8/chords.py
~~~

[The driver](../../code/overlap-p14-codex-4db8/chords.py) takes the
pinned integrator and interval box checker from the support proof.
[The price and cover](../../code/overlap-p14-codex-4db8/chords.cpp)
use 48 intervals below 2 and 26 above, with endpoints in units of $1/4096$.
The driver checks the complete partition and rejects any failed test.

## Lean appendix

These lemmas verify the secant, the scalar weight inequality and the
interpolation of both tilt terms. The integrals, matrix bounds and finite
partition are checked separately as described above.

~~~lean
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-! Quadratic certificates for the two-atom tilted price.
Agent-ID: codex-4db8, #1289. -/
namespace TiltedPrice

/-- Rationalized secant of the shifted square root in the squared variable v. -/
noncomputable def chord (a l h v : ℝ) : ℝ :=
  (v + (√(a^2 + l) - a) * (√(a^2 + h) - a)) / (√(a^2 + l) + √(a^2 + h))

theorem chord_le {a l h v : ℝ} (ha : 0 < a) (hl : 0 ≤ l) (hv : l ≤ v) (hh : v ≤ h) :
    chord a l h v ≤ √(a^2 + v) - a := by
  have hp := Real.sqrt_pos.mpr (add_pos_of_pos_of_nonneg (pow_pos ha 2) hl)
  have hlo := Real.sqrt_le_sqrt (add_le_add_right hv (a^2))
  have hhi := Real.sqrt_le_sqrt (add_le_add_right hh (a^2))
  unfold chord
  rw [div_le_iff₀ (add_pos_of_pos_of_nonneg hp (Real.sqrt_nonneg _))]
  nlinarith only [Real.sq_sqrt (add_nonneg (sq_nonneg a) (hl.trans hv)),
    mul_nonneg (sub_nonneg.mpr hlo) (sub_nonneg.mpr hhi)]

noncomputable def price (ω : ℝ) : ℝ :=
  0.88802 * (√(0.683^2 + ω^2) - 0.683) + 1.29406 * (√(0.789^2 + ω^2) - 0.789)

noncomputable def line (l h v : ℝ) : ℝ :=
  0.88802 * chord 0.683 l h v + 1.29406 * chord 0.789 l h v

theorem line_le {ω l h : ℝ} (hl : 0 ≤ l) (hv : l ≤ ω^2) (hh : ω^2 ≤ h) :
    line l h (ω^2) ≤ price ω := by
  exact add_le_add
    (mul_le_mul_of_nonneg_left (chord_le (by norm_num) hl hv hh) (by norm_num))
    (mul_le_mul_of_nonneg_left (chord_le (by norm_num) hl hv hh) (by norm_num))

/-- Each quadratic test can be run globally. Only the chosen cell requires a chord bound. -/
theorem select {ι : Type*} (l h : ι → ℝ)
    (cover : ∀ v : ℝ, 0 ≤ v → v ≤ 1 → ∃ i, 0 ≤ l i ∧ l i ≤ v ∧ v ≤ h i)
    {ω U : ℝ} (hω : |ω| ≤ 1) (tested : ∀ i, U ≤ line (l i) (h i) (ω^2)) :
    U ≤ price ω := by
  have hs : ω^2 ≤ 1 := by
    obtain ⟨hl, hr⟩ := abs_le.mp hω
    nlinarith [mul_nonneg (sub_nonneg.mpr hl) (sub_nonneg.mpr hr)]
  obtain ⟨i, hl, hv, hh⟩ := cover _ (sq_nonneg ω) hs
  exact (tested i).trans (line_le hl hv hh)

/-- The factor on a bin need not be optimal, or even close.
Here h = |W|, r = |W+U|, x = Re (conj W * U), y = |U|². -/
theorem bin_weight {h r x y u : ℝ} (hp : 0 < u)
    (hr : r^2 = h^2 + 2*x + y) :
    2*(h*r-h^2-x) ≤ u*y + 2*(u-1)*x + (u-1)^2*h^2/u := by
  apply (mul_le_mul_iff_left₀ hp).mp
  have he := div_mul_cancel₀ ((u-1)^2*h^2) hp.ne'
  have he' : u^2*r^2 = u^2*(h^2 + 2*x + y) := by rw [hr]
  linarith only [sq_nonneg (u*r-h), he, he']

/-- A single interpolation error e covers the q-linear and q-square terms.
The tested linear term may use the same signed perturbation at every control. -/
theorem tilt_lower {q u b e : ℝ} (hu : 0 ≤ u) (hub : u ≤ b)
    (he : |q-u| ≤ e) : u^2 - 2*b*e ≤ q^2 := by
  have he0 := (abs_nonneg _).trans he
  have h := (abs_le.mp he).1
  nlinarith only [sq_nonneg (q-u), mul_le_mul_of_nonneg_left h hu,
    mul_le_mul_of_nonneg_right hub he0]

/-- Elevate the quadratic to the same cubic Bernstein basis as the Grams. -/
theorem square_controls (a d t : ℝ) :
    (1-t)^3*a^2 + 3*t*(1-t)^2*(a^2+2*a*d/3) +
    3*t^2*(1-t)*(a^2+4*a*d/3+d^2/3) + t^3*(a^2+2*a*d+d^2) = (a+t*d)^2 := by
  ring

/-- Recover the q-dependent charge after interpolating the controls.
The linear coefficient v can have either sign. -/
theorem recover {q a d t e x y v z : ℝ}
    (hu : 0 ≤ a + t*d) (hub : a+t*d ≤ a+d) (he : |q-(a+t*d)| ≤ e)
    (cost : ∀ s : ℝ, |s| ≤ e →
        x ≤ y + (a+t*d+s)*v + 0.019*((a+t*d)^2-2*(a+d)*e) + z) :
    x ≤ y + q*v + 0.019*q^2 + z := by
  have h := cost _ he
  rw [show a+t*d+(q-(a+t*d)) = q by ring] at h
  linarith only [h, tilt_lower hu hub he]

end TiltedPrice

#print axioms TiltedPrice.chord_le
#print axioms TiltedPrice.line_le
#print axioms TiltedPrice.select
#print axioms TiltedPrice.bin_weight
#print axioms TiltedPrice.tilt_lower
#print axioms TiltedPrice.square_controls
#print axioms TiltedPrice.recover
~~~
