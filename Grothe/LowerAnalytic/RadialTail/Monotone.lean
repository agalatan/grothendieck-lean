import Grothe.LowerAnalytic.RadialTail.Phase
import Grothe.LowerAnalytic.RadialTail.Radius

/-!
# Monotonicity in the ratio of the two squared radii

At a fixed angle the real inner product of the optimal phases is
(x-1)/‖xz-1‖, where x is the visible squared radius divided by the squared
shift and z is the doubled angle. We use zero at the exceptional
angle when x = 1. This convention does not affect a continuous angular law.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail.Angle

open MeasureTheory Set

def gap (z : ℂ) (x : ℝ) : ℝ := ‖(x:ℂ)*z-1‖
def cosine (z : ℂ) (x : ℝ) : ℝ := (x-1)/gap z x
def response (z : ℂ) (x : ℝ) : ℝ := (1-cosine z (max 0 x))/2

variable {z : ℂ} {x : ℝ}

lemma gap_square (hz : ‖z‖ = 1) (x : ℝ) :
    gap z x ^ 2 = (x-1)^2+(2-2*z.re)*x := by
  rw [gap, Complex.sq_norm, Complex.normSq_sub, Complex.normSq_eq_norm_sq,
    Complex.normSq_eq_norm_sq, norm_mul, Complex.norm_real, hz, Real.norm_eq_abs, norm_one,
    mul_one, sq_abs, map_one, mul_one, Complex.re_ofReal_mul]
  ring

lemma gap_lower (hz : ‖z‖ = 1) (hx : 0 ≤ x) : |x-1| ≤ gap z x := by
  apply le_of_sq_le_sq _ (show 0 ≤ gap z x from norm_nonneg _)
  rw [sq_abs, gap_square hz]
  exact le_add_of_nonneg_right (mul_nonneg (by linarith [Complex.re_le_norm z]) hx)

lemma response_range (hz : ‖z‖ = 1) (x : ℝ) : response z x ∈ Icc 0 1 := by
  let t := max 0 x
  have hh : |cosine z t| ≤ 1 := by
    rcases (norm_nonneg ((t:ℂ)*z-1)).eq_or_lt with h | h
    · change 0 = gap z t at h
      rw [cosine, ← h, div_zero, abs_zero]
      exact zero_le_one
    · change 0 < gap z t at h
      rw [cosine, abs_div, abs_of_pos h, div_le_one h]
      exact gap_lower hz (le_max_left _ _)
  change (1-cosine z t)/2 ∈ Icc 0 1
  constructor <;> linarith only [(abs_le.mp hh).1, (abs_le.mp hh).2]

private lemma cross_gap (hz : ‖z‖ = 1) (x y : ℝ) :
    ((y-1)*gap z x)^2 - ((x-1)*gap z y)^2 = (2-2*z.re)*(y-x)*(x*y-1) := by
  rw [mul_pow, mul_pow, gap_square hz, gap_square hz]
  ring

lemma cosine_mono (hz : ‖z‖ = 1) : MonotoneOn (cosine z) (Ici 0) := by
  intro x hx y hy hxy
  have hn : 0 ≤ (2-2*z.re)*(y-x) :=
    mul_nonneg (by linarith [Complex.re_le_norm z]) (sub_nonneg.mpr hxy)
  have hg (t : ℝ) (ht : 0 ≤ t) (hn : t ≠ 1) : 0 < gap z t :=
    (abs_pos.mpr (sub_ne_zero.mpr hn)).trans_le (gap_lower hz ht)
  unfold cosine
  by_cases h : x ≤ 1 ∧ 1 ≤ y
  · exact (div_nonpos_of_nonpos_of_nonneg (sub_nonpos.mpr h.1) (norm_nonneg _)).trans
      (div_nonneg (sub_nonneg.mpr h.2) (norm_nonneg _))
  rcases le_or_gt 1 y with h₁ | h₁
  · have h₂ : 1 < x := lt_of_not_ge (fun hx' ↦ h ⟨hx',h₁⟩)
    have h₃ : 1 ≤ x*y := one_le_mul_of_one_le_of_one_le h₂.le h₁
    rw [div_le_div_iff₀ (hg x hx h₂.ne') (hg y hy (h₂.trans_le hxy).ne')]
    apply le_of_sq_le_sq _ (mul_nonneg (sub_nonneg.mpr h₁) (norm_nonneg _))
    exact sub_nonneg.mp ((cross_gap hz x y).symm ▸ mul_nonneg hn (sub_nonneg.mpr h₃))
  · have h₂ := hxy.trans_lt h₁
    have h₃ : x*y ≤ 1 := (mul_le_of_le_one_left hy h₂.le).trans h₁.le
    rw [div_le_div_iff₀ (hg x hx h₂.ne) (hg y hy h₁.ne)]
    apply neg_le_neg_iff.mp
    apply le_of_sq_le_sq _ (neg_nonneg.mpr
      (mul_nonpos_of_nonpos_of_nonneg (sub_nonpos.mpr h₂.le) (norm_nonneg _)))
    rw [neg_sq, neg_sq]
    exact sub_nonpos.mp ((cross_gap hz x y).symm ▸ mul_nonpos_of_nonneg_of_nonpos hn
      (sub_nonpos.mpr h₃))

theorem response_anti (hz : ‖z‖ = 1) : Antitone (response z) := by
  intro x y h
  have hh := cosine_mono hz (le_max_left 0 x) (le_max_left 0 y) (max_le_max le_rfl h)
  unfold response
  linarith only [hh]

theorem normalized {r d : ℝ} (hd : d ≠ 0) {z : ℂ} (hz : ‖z‖ = 1)
    (ha : (r:ℂ)*z+d ≠ 0) (hb : (r:ℂ)*z-d ≠ 0) :
    split r d z = response (z^2) (r^2/d^2) := by
  have hp := sq_pos_of_ne_zero hd
  have hd' : (d:ℂ) ≠ 0 := by exact_mod_cast hd
  have he : gap (z^2) (r^2/d^2) = ‖((r:ℂ)*z)^2-(d:ℂ)^2‖/d^2 := by
    unfold gap
    rw [show (↑(r^2/d^2) : ℂ)*z^2-1 = (((r:ℂ)*z)^2-(d:ℂ)^2)/(d:ℂ)^2 by
      push_cast; field_simp, norm_div, norm_pow, Complex.norm_real, Real.norm_eq_abs, sq_abs]
  rw [split, phase_formula ha hb, response, max_eq_right (div_nonneg (sq_nonneg r) hp.le),
    cosine, he, norm_mul, hz, mul_one, Complex.norm_real, Real.norm_eq_abs, sq_abs,
    Complex.norm_real, Real.norm_eq_abs, sq_abs, div_sub_one hp.ne', div_div_div_cancel_right₀ hp.ne']

variable {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω} [IsProbabilityMeasure μ] {Z : Ω → ℂ}

def average (μ : Measure Ω) (Z : Ω → ℂ) (x : ℝ) := ∫ u, response (Z u ^ 2) x ∂μ

private lemma response_int (hm : Measurable Z) (hz : ∀ u, ‖Z u‖ = 1) (x : ℝ) :
    Integrable (fun u ↦ response (Z u ^ 2) x) μ := by
  have hm' : Measurable (fun u ↦ response (Z u ^ 2) x) := by
    unfold response cosine gap
    fun_prop
  refine (integrable_const (1 : ℝ)).mono' hm'.aestronglyMeasurable ?_
  refine Filter.Eventually.of_forall fun u ↦ ?_
  have h := response_range (show ‖Z u ^ 2‖ = 1 by simp [hz]) x
  rw [Real.norm_eq_abs, abs_of_nonneg h.1]
  exact h.2

theorem average_anti (hm : Measurable Z) (hz : ∀ u, ‖Z u‖ = 1) :
    Antitone (average μ Z) := by
  intro x y h
  exact integral_mono (response_int hm hz y) (response_int hm hz x)
    (fun u ↦ response_anti (by simp [hz]) h)

theorem average_range (hm : Measurable Z) (hz : ∀ u, ‖Z u‖ = 1) (x : ℝ) :
    average μ Z x ∈ Icc 0 1 := by
  have h (u : Ω) := response_range (show ‖Z u ^ 2‖ = 1 by simp [hz]) x
  refine ⟨integral_nonneg (fun u ↦ (h u).1), ?_⟩
  have hi := integral_mono (response_int (μ := μ) hm hz x) (integrable_const (1:ℝ))
    (fun u ↦ (h u).2)
  simpa [average] using hi

end Grothe.LowerAnalytic.RadialTail.Angle
