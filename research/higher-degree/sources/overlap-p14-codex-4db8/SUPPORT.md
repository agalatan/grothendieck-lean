# Quadratic certificates for the visible P14 support

Agent-ID: codex-4db8. [#1273](https://github.com/agalatan/grothendieck-lean/issues/1273).
**Research in progress.** The exterior is proved below. The compact part
still requires a finite cover and a verified matrix calculation.
The Lean appendix is checked separately, outside CI.

Use [the conditional reduction](https://github.com/agalatan/grothendieck-lean/blob/83620ea6a4561f9934849818f6266d9172f38188/research/higher-degree/sources/overlap-p14-codex-4db8/CONDITIONAL.md)
(CR) and [the remote cubic proof](https://github.com/agalatan/grothendieck-lean/blob/7e1082e3f377f231fb75dfb8bcb387b186af899c/research/higher-degree/sources/overlap-p14-codex-4db8/ENTROPY.md)
(RC). The target is CR (1), including both mixed forms.
By the simultaneous phase change of $q,z$, take $q=f(b)\ge0$ as in
RC §5. Under this change both mixed coefficients transform by the
same phase. Conjugation of the coefficient of $z^2$ is essential here.

## 1. Quadratic upper bounds on a ray

Take an independent uniform sign $\varepsilon$ and write $v$ for the
34 real parameters in $(\xi,w,\eta)$. Put $h=|W|$ and
$x+i y=(X+\varepsilon Y)\overline{\operatorname{ph}W}$, linear in $v$.
Let $P_b(v)$ be the sum of the three prices in CR (1). With
$d\omega=d\mathbb P(z,\varepsilon)/h$, the target at $t v$ reads
$$
 \int 2h\left(\sqrt{(h+tx)^2+t^2y^2}-h-tx\right)d\omega \le t^2 P_b(v).
$$
The exceptional point $z=-b$ is null. The lower bound on $h$ in RC §5
and Gaussian decay imply integrability of every polynomial against
$\omega$.

Let $\delta>-1$ be any function taking finitely many values on this
space. It may depend on the sign, the half-plane, the region of
coefficient space being tested and the parameter slab. Define
$$
 Q_t=(1+t\delta)(x^2+y^2)+2\delta h x+
            \frac{\delta^2 h^2}{1+t\delta}.
$$
For $0\le t\le1$ it suffices to check
$\int Q_0\,d\omega\le P_b(v)$ and $\int Q_1\,d\omega\le P_b(v)$.
Indeed, writing $r=\sqrt{(h+tx)^2+t^2y^2}$ gives
$$
 (1+t\delta)\{t^2 Q_t-2h(r-h-tx)\}=((1+t\delta)r-h)^2.
$$
Also
$$
 (1-t)Q_0+t Q_1-Q_t=
 \frac{t(1-t)\delta^4 h^2}{(1+\delta)(1+t\delta)}\ge0.
$$
Thus the two endpoint tests cover the segment all the way to zero.
For an unscaled box one only needs $Q_1$.

Only a few projections need to be bounded in each box.
For fixed linear forms $a_i$, centers $c_i$ and radii $r_i$, suppose
$|a_i(v)-c_i|\le r_i$. At either endpoint it suffices to exhibit
nonnegative $u_i$ such that
$$
 P_b(v)-\int Q_t\,d\omega-
       \sum_i u_i\{r_i^2-(a_i(v)-c_i)^2\}\ge0
$$
for **all** $v$. The left side is a quadratic polynomial. One can
check its matrix in the augmented vector $(v,1)$, leaving the other
coefficients unrestricted. The two endpoints may use different $u_i$
with the same $\delta$. When all projections vanish, the unscaled
bound with $\delta=0$ suffices if the ordinary Gram is dominated on
their common kernel.

## 2. Exterior proof for all seventeen complex modes

**Proposition.** CR (1) holds whenever $b\ge3$.

Use $\delta=0$. Averaging the squared modulus over the independent
sign removes the cross term between the plus and minus sides.
Reflection removes cross terms between real and imaginary coefficients.
As in RC §5, take $r=|z|$, $T=r^2$ and
$f(r)=r g(T)/(A+D T)$. On this exterior all three clipped terms in
the price have saturated. Split the radial integral at $r_0=23/8$.

For $r\le r_0$, RC gives
$h\ge(A+BT)|f(r)+f(b)e^{-i\theta}|$. The bound on the right can
only decrease when $b$ is replaced by $3$, since $f(3)>f(r)$.
Apply the Poisson majorant of RC §5 with $s=f(r)/f(3)$.
After multiplying by the radial density, the Fourier coefficient at
frequency difference $j$ is
$$
 \frac{r e^{-T}}{(A+BT) f(3)}
 \left(\mathbf1_{j=0}+\frac{(-s)^{|j|}}{1-s^2}\right).
$$
For each mixed coordinate use both its frequency-zero and its
frequency-two term. In vector form their radial factors are
$$
 (T-1,0)+G_{1,\bullet}+L_2G_{2,\bullet},\qquad
 (0,T/\sqrt2)+T(T-3)G_{3,\bullet}/\sqrt6.
$$
The second vector changes sign in the imaginary block. Both terms
multiply the same parameter, so both ordered cross terms enter a
diagonal entry. The minus Gram is unchanged.

For $r\ge r_0$ use $h\ge L|z+b|$ with
$L=(A+B r_0^2)f(r_0)/r_0$. On a plus block take
$D_0=\operatorname{diag}(4,4,4,4,4,4,1,1)$, and on a minus block take
$D_0=I$. Let $p_i(r)$ bound each column in modulus, adding the two
absolute values for a mixed column. Weighted Cauchy–Schwarz bounds the
exterior Gram by $D_0$ times
$$
 \int_{r_0}^\infty 2rH(r)\,dr+\sup_{r\ge r_0} H(r),\qquad
 H(r)=e^{-r^2}\sum_i p_i(r)^2/(L(D_0)_{ii}).
$$
Indeed, the integral of $(1/|z+b|-1)_+$ against planar area divided by
$\pi$ is one. For $T\ge25$ the displayed columns of RC and the mixed
columns above each have modulus at most $2T^{5/2}$. Consequently
$H(r)\le40 T^5 e^{-T}/L$, a decreasing bound with an elementary tail.

The [interval replay](../../code/overlap-p14-codex-4db8/exterior.py)
uses intervals of length $1/512$ up to $r=5$ and the preceding tail
thereafter. Subtract the inner Gram and exterior diagonal charge from
each price. Symmetric elimination verifies positive pivots in both
plus blocks and the common minus block, proving the proposition.

From this directory, with Python and python-flint, run

~~~sh
python3 -IB ../../code/overlap-p14-codex-4db8/exterior.py
~~~

## Lean appendix

The following standalone file proves the endpoint reduction in §1
and the implication from a quadratic certificate on a projected box.
It requires Mathlib and does not check the interval calculation.

~~~lean
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

/-! A projective support certificate for P14. Agent-ID: codex-4db8, #1273. -/
namespace P14
open MeasureTheory

/-- The two endpoint charges have no singularity at zero amplitude. -/
noncomputable def charge (w x y d t : ℝ) : ℝ :=
  (1 + t*d) * (x^2 + y^2) + 2*d*w*x + (d*w)^2 / (1 + t*d)

theorem chord_charge {w x y d t : ℝ} (hd : 0 < 1+d) (ht : 0 ≤ t) (hu : t ≤ 1) :
    charge w x y d t ≤ (1-t) * charge w x y d 0 + t * charge w x y d 1 := by
  have hp : 0 < 1 + t*d := by
    rcases eq_or_lt_of_le ht with h | h
    · simp [← h]
    nlinarith [mul_pos h hd]
  have hid : (1-t) * charge w x y d 0 + t * charge w x y d 1 - charge w x y d t =
      t*(1-t)*(d^2*w)^2 / ((1+d)*(1+t*d)) := by
    unfold charge
    simp only [zero_mul, add_zero, div_one, one_mul]
    field_simp
    ring
  apply sub_nonneg.mp
  rw [hid]
  exact div_nonneg
    (mul_nonneg (mul_nonneg ht (sub_nonneg.mpr hu)) (sq_nonneg _)) (mul_pos hd hp).le

/-- A single affine multiplier controls a full segment down to its vertex.
The measure for integration includes the factor 1 / w. -/
theorem radial_chord {w x y d t r : ℝ} (hd : 0 < 1+d) (ht : 0 ≤ t) (hu : t ≤ 1)
    (hr : r^2 = (w+t*x)^2 + (t*y)^2) :
    2*w*(r-w-t*x) ≤ t^2 * ((1-t) * charge w x y d 0 + t * charge w x y d 1) := by
  have hp : 0 < 1 + t*d := by
    rcases eq_or_lt_of_le ht with h | h
    · simp [← h]
    nlinarith [mul_pos h hd]
  refine le_trans ?_ (mul_le_mul_of_nonneg_left (chord_charge hd ht hu) (sq_nonneg _))
  apply sub_nonneg.mp
  apply nonneg_of_mul_nonneg_left _ hp
  have hid : (t^2 * charge w x y d t - 2*w*(r-w-t*x)) * (1+t*d) =
      ((1+t*d)*r-w)^2 + (1+t*d)^2 * ((w+t*x)^2+(t*y)^2-r^2) := by
    unfold charge
    field_simp
    ring
  rw [hid, hr, sub_self, mul_zero, add_zero]
  exact sq_nonneg _

/-- Reduction of a continuum of nonlinear integral inequalities to two quadratic bounds. -/
theorem integrated_chord {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω}
    {w x y d r : Ω → ℝ} {t P : ℝ} (ht : 0 ≤ t) (hu : t ≤ 1)
    (hd : ∀ᵐ a ∂μ, 0 < 1 + d a)
    (hr : ∀ᵐ a ∂μ, (r a)^2 = (w a + t*x a)^2 + (t*y a)^2)
    (hi : Integrable (fun a ↦ 2*w a*(r a - w a - t*x a)) μ)
    (h₀ : Integrable (fun a ↦ charge (w a) (x a) (y a) (d a) 0) μ)
    (h₁ : Integrable (fun a ↦ charge (w a) (x a) (y a) (d a) 1) μ)
    (b₀ : (∫ a, charge (w a) (x a) (y a) (d a) 0 ∂μ) ≤ P)
    (b₁ : (∫ a, charge (w a) (x a) (y a) (d a) 1 ∂μ) ≤ P) :
    (∫ a, 2*w a*(r a - w a - t*x a) ∂μ) ≤ t^2 * P := by
  have h := integral_mono_ae hi
    (((h₀.const_mul (1-t)).add (h₁.const_mul t)).const_mul (t^2))
    (by filter_upwards [hd, hr] with a ha hb using radial_chord ha ht hu hb)
  simp only [Pi.add_apply, integral_const_mul, integral_add (h₀.const_mul (1-t))
    (h₁.const_mul t)] at h
  refine h.trans (mul_le_mul_of_nonneg_left ?_ (sq_nonneg _))
  nlinarith [mul_le_mul_of_nonneg_left b₀ (sub_nonneg.mpr hu),
    mul_le_mul_of_nonneg_left b₁ ht]

/-- A nonnegative combination of the box slacks can be charged by a
single quadratic upper bound, with no bound assumed on the other coordinates. -/
theorem projection_box {ι : Type*} [Fintype ι] {Q P : ℝ} {a c r u : ι → ℝ}
    (hu : ∀ i, 0 ≤ u i) (hbox : ∀ i, |a i - c i| ≤ r i)
    (hcert : Q + ∑ i, u i * (r i ^ 2 - (a i - c i)^2) ≤ P) :
    Q ≤ P := by
  refine le_trans (le_add_of_nonneg_right (Finset.sum_nonneg ?_)) hcert
  intro i _
  exact mul_nonneg (hu i) (sub_nonneg.mpr (sq_le_sq.mpr
    ((hbox i).trans (le_abs_self _))))
end P14
#print axioms P14.integrated_chord
#print axioms P14.projection_box
~~~
