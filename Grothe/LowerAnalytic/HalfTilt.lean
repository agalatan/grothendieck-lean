import Grothe.LowerAnalytic.HalfTiltBudget
import Mathlib.Analysis.Complex.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.GCongr
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-!
# Joint first-chaos comparison from a polarized flow

The measure here includes the factor `r dr`. The two probes may depend on all the
same coordinates. Each uses its own direction budget, but both are charged to the
same density deficit. Neither independence nor a positive lower bound on the deficit
is needed. The analytic flow identities and the scalar kernel certificate are inputs.
-/

set_option warningAsError true

open MeasureTheory Real
open scoped ComplexConjugate

namespace Grothe.LowerAnalytic.HalfTilt

noncomputable section

variable {Ω : Type*} [MeasurableSpace Ω] {ν : Measure Ω}

/-- Real part of the linear insertion, with one of the three scale factors inside. -/
def probe (c : ℝ) (H A P : ℂ) (k : ℝ) : ℝ := c * (H * conj A * P).re * k

private lemma young (x g e m : ℝ) (he : 0 ≤ e) (hm : 0 ≤ m) (hg : g ^ 2 ≤ e * m) :
    4 * x * g ≤ 4 * x ^ 2 * e + m := by
  rcases he.eq_or_lt with h | h
  · subst e
    have : g = 0 := by nlinarith
    simp [this, hm]
  apply le_of_mul_le_mul_left _ h
  nlinarith only [sq_nonneg (2 * x * e - g), hg]

private lemma probe_sq (b : Budget) (c v : ℝ) (H A P : ℂ) (k : ℝ) (hv : c ^ 2 * ‖P‖ ^ 2 ≤ v) :
    probe c H A P k ^ 2 ≤
      (‖H‖ ^ 2 * b.weight v) * (‖A‖ ^ 2 * (c ^ 2 * ‖P‖ ^ 2 * k ^ 2 / b.weight v)) := by
  have hv0 : 0 ≤ v := le_trans (by positivity) hv
  have hw : 0 < b.weight v := b.weight_pos hv0
  have hr := pow_le_pow_left₀ (abs_nonneg _) (Complex.abs_re_le_norm (H * conj A * P)) 2
  rw [sq_abs, norm_mul, norm_mul, RCLike.norm_conj] at hr
  calc
    _ ≤ c ^ 2 * (‖H‖ * ‖A‖ * ‖P‖) ^ 2 * k ^ 2 := by
      unfold probe
      rw [mul_pow, mul_pow]
      gcongr
    _ = ‖H‖ ^ 2 * ‖A‖ ^ 2 * (c ^ 2 * ‖P‖ ^ 2) * k ^ 2 := by ring
    _ = _ := by field_simp

/-- Data for a single direction. The last identity is the Gaussian pairing with
the lifted cubic, whose directional derivative has squared norm at most three. -/
structure Direction (b : Budget) (ν : Measure Ω) (c : ℝ) (A P : Ω → ℂ) (v k : Ω → ℝ) where
  H : Ω → ℂ
  energy : ℝ
  energy_le : energy ≤ 3
  probe_int : Integrable (fun x ↦ probe c (H x) (A x) (P x) (k x)) ν
  cost_int : Integrable (fun x ↦ ‖H x‖ ^ 2 * b.weight (v x)) ν
  kernel_int : Integrable (fun x ↦ ‖A x‖ ^ 2 * (v x * k x ^ 2 / b.weight (v x))) ν
  pairing : 2 * (∫ x, ‖H x‖ ^ 2 * b.weight (v x) ∂ν) =
    b.weight (c ^ 2 * (3 + (1 + 1 / 2) * energy))

variable {b : Budget} {c : ℝ} {A P : Ω → ℂ} {v k k₁ k₂ p : Ω → ℝ}

/-- The normalized response in this direction before phase averaging. -/
def Direction.response (h : Direction b ν c A P v k) : ℝ :=
  ∫ x, probe c (h.H x) (A x) (P x) (k x) ∂ν

/-- The affine lower bound from Young's inequality is integrable even when
only the sum of the two kernels with the smaller numerator is known to be
integrable. This lets the two directions be compared jointly. -/
theorem Direction.exists_minorant (h : Direction b ν c A P v k)
    (hu : 2 * c ^ 2 ≤ b.limit) (hv : ∀ᵐ x ∂ν, c ^ 2 * ‖P x‖ ^ 2 ≤ v x) :
    ∃ g : Ω → ℝ, Integrable g ν ∧ 2 * h.response ^ 2 ≤ (∫ x, g x ∂ν) ∧
      ∀ᵐ x ∂ν, g x ≤ ‖A x‖ ^ 2 * (c ^ 2 * ‖P x‖ ^ 2 * k x ^ 2 / b.weight (v x)) := by
  have hb := direction_budget b (u := 2 * c ^ 2) (by positivity) hu h.energy_le
    (cost := 2 * (∫ x, ‖h.H x‖ ^ 2 * b.weight (v x) ∂ν)) (by
      rw [h.pairing, show 2 * c ^ 2 / 2 = c ^ 2 by ring])
  have hl := h.probe_int.const_mul (4 * h.response)
  have hi := h.cost_int.const_mul (4 * h.response ^ 2)
  refine ⟨_, hl.sub hi, ?_, ?_⟩
  · rw [integral_sub' hl hi, integral_const_mul, integral_const_mul]
    have hcost := mul_le_mul_of_nonneg_left hb (sq_nonneg h.response)
    unfold Direction.response at hcost ⊢
    linarith only [hcost]
  · filter_upwards [hv] with x hx
    have hw := b.weight_pos (le_trans (by positivity) hx)
    exact sub_le_iff_le_add'.mpr (young h.response _ _ _
      (mul_nonneg (sq_nonneg ‖h.H x‖) hw.le) (by positivity)
      (probe_sq b c (v x) (h.H x) (A x) (P x) (k x) hx))

theorem Direction.response_sq_le (h : Direction b ν c A P v k)
    (hu : 2 * c ^ 2 ≤ b.limit) (hv : ∀ᵐ x ∂ν, c ^ 2 * ‖P x‖ ^ 2 ≤ v x) :
    2 * h.response ^ 2 ≤ ∫ x, ‖A x‖ ^ 2 * (v x * k x ^ 2 / b.weight (v x)) ∂ν := by
  obtain ⟨g, hg, hr, hle⟩ := h.exists_minorant hu hv
  refine hr.trans (integral_mono_ae hg h.kernel_int ?_)
  filter_upwards [hv, hle] with x hx hgx
  have hw := b.weight_pos (le_trans (by positivity) hx)
  exact hgx.trans (mul_le_mul_of_nonneg_left (div_le_div_of_nonneg_right
    (mul_le_mul_of_nonneg_right hx (sq_nonneg _)) hw.le) (sq_nonneg _))

/-- The two kernels are compared *jointly*. The signed affine correction can be
negative at the origin. Its integral is controlled by the sixth moment. -/
def KernelBound (b : Budget) (v k₁ k₂ p : ℝ) : Prop :=
  3 * π / 16 * v * (k₁ ^ 2 + k₂ ^ 2) / b.weight v ≤
    b.factor * p + b.correction * (v - b.mean)

/-- Integrated form of the pointwise certificate. Here `p` is minus the density
derivative and the hypotheses on mass and moment come from the squared excess. -/
theorem joint_bound (h₁ : Direction b ν c A P v k₁) (h₂ : Direction b ν c A P v k₂)
    (hu : 2 * c ^ 2 ≤ b.limit) (hv : ∀ᵐ x ∂ν, c ^ 2 * ‖P x‖ ^ 2 ≤ v x)
    (hk : ∀ᵐ x ∂ν, KernelBound b (v x) (k₁ x) (k₂ x) (p x))
    (ha : Integrable (fun x ↦ ‖A x‖ ^ 2) ν)
    (hm : Integrable (fun x ↦ ‖A x‖ ^ 2 * v x) ν)
    (hp : Integrable (fun x ↦ ‖A x‖ ^ 2 * p x) ν)
    {m₄ m₆ : ℝ} (hlo : 2 ≤ m₄) (hhi : m₄ ≤ 44)
    (h₆ : m₆ ≤ 9 * m₄ - 12 + 4045313 / 100000 * (m₄ - 2) ^ ((3 : ℝ) / 2))
    (hmass : (∫ x, ‖A x‖ ^ 2 ∂ν) = 3 * (3 * (m₄ - 2) / 2) / 6)
    (hmoment : (∫ x, ‖A x‖ ^ 2 * v x ∂ν) = c ^ 2 * (3 * (5 * (m₆ - 6) / 2) / 30)) :
    π ^ 2 * c ^ 4 / 8 * (h₁.response ^ 2 + h₂.response ^ 2) ≤
      b.factor * (π * c ^ 4 / 3 * ∫ x, ‖A x‖ ^ 2 * p x ∂ν) := by
  have hb := measure_budget b (u := 2 * c ^ 2) (by positivity) hu hlo hhi h₆ hmass
    (moment := ∫ x, ‖A x‖ ^ 2 * v x ∂ν) (by rw [hmoment]; ring)
  have ih := h₁.kernel_int.add h₂.kernel_int
  have ip := hp.const_mul b.factor
  have ia := ha.const_mul b.mean
  have im := (hm.sub ia).const_mul b.correction
  have hint := integral_mono_ae (ih.const_mul (3 * π / 16)) (ip.add im) (by
    filter_upwards [hk] with x hx
    unfold KernelBound at hx
    simp only [Pi.add_apply, Pi.sub_apply]
    convert mul_le_mul_of_nonneg_left hx (sq_nonneg ‖A x‖) using 1 <;> ring)
  rw [integral_const_mul, integral_add' h₁.kernel_int h₂.kernel_int, integral_add' ip im,
    integral_const_mul, integral_const_mul, integral_sub' hm ia, integral_const_mul] at hint
  have hsum := add_le_add (h₁.response_sq_le hu hv) (h₂.response_sq_le hu hv)
  have hresult : 3 * π / 16 * (2 * h₁.response ^ 2 + 2 * h₂.response ^ 2) ≤
      b.factor * ∫ x, ‖A x‖ ^ 2 * p x ∂ν :=
    (mul_le_mul_of_nonneg_left hsum (by positivity : 0 ≤ 3 * π / 16)).trans
      (hint.trans (add_le_of_nonpos_right
        (mul_nonpos_of_nonneg_of_nonpos b.correction_nonneg (sub_nonpos.mpr hb))))
  convert mul_le_mul_of_nonneg_left hresult (by positivity : 0 ≤ π * c ^ 4 / 3) using 1 <;>
    ring

/-- Complete the square once for both linear responses. -/
theorem retained_bound {D k a b x y base payoff factor : ℝ} (hk : 0 < k)
    (hc : a ^ 2 + b ^ 2 ≤ factor * D)
    (hs : payoff ≤ base - D + 2 * (a * x + b * y) - k * (x ^ 2 + y ^ 2)) :
    payoff ≤ base - (1 - factor / k) * D := by
  apply le_of_mul_le_mul_left _ hk
  have hd : k * (base - (1 - factor / k) * D) = k * (base - D) + factor * D := by
    field_simp
    ring
  rw [hd]
  linarith only [mul_le_mul_of_nonneg_left hs hk.le, hc, sq_nonneg (a - k * x),
    sq_nonneg (b - k * y)]

end

end Grothe.LowerAnalytic.HalfTilt
