import Grothe.LowerAnalytic.RadialTail.Integral
import Grothe.LowerAnalytic.RadialTail.Fourier

/-!
# The angular mean of the separation of two phases

The variable x is the ratio of the smaller squared radius to the larger one.
Both orientations use the same diagonal. At equal radii the scalar product
vanishes away from the two exceptional angles.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail.Angle

open MeasureTheory
open scoped ComplexConjugate

lemma phase_formula {z w : ℂ} (ha : z+w ≠ 0) (hb : z-w ≠ 0) :
    separation (ph (z+w)) (ph (z-w)) =
      (1-(‖z‖^2-‖w‖^2)/‖z^2-w^2‖)/2 := by
  have he : (conj (z+w) * (z-w)).re = ‖z‖^2-‖w‖^2 := by
    rw [Complex.sq_norm, Complex.sq_norm]
    simp only [Complex.normSq_apply, Complex.mul_re, Complex.conj_re, Complex.conj_im,
      Complex.add_re, Complex.sub_re, Complex.add_im, Complex.sub_im]
    ring
  have eq : conj (ph (z+w)) * ph (z-w) =
      (conj (z+w) * (z-w))/(↑‖z+w‖ * (↑‖z-w‖ : ℂ)) := by
    rw [ph, ph, map_div₀, Complex.conj_ofReal, div_mul_div_comm]
  rw [separation_eq (ph_unit ha) (ph_unit hb), eq, ← Complex.ofReal_mul,
    Complex.div_ofReal_re, he, sq_sub_sq z w, norm_mul]

def split (r d : ℝ) (z : ℂ) : ℝ :=
  separation (ph (r*z+d)) (ph (r*z-d))

lemma balanced {r d : ℝ} (h : r^2 = d^2) {z : ℂ} (hz : ‖z‖ = 1)
    (ha : (r:ℂ)*z+d ≠ 0) (hb : (r:ℂ)*z-d ≠ 0) : split r d z = 1/2 := by
  rw [split, phase_formula ha hb]
  simp [hz,h]

private lemma symmetry (a b : ℝ) {z : ℂ} (hz : ‖z‖ = 1) :
    ‖(a:ℂ)*z-b‖ = ‖(b:ℂ)*z-a‖ := by
  have hh : z * conj z = 1 := by rw [Complex.mul_conj', hz]; norm_num
  have he : (a:ℂ)*z-b = -(z*conj ((b:ℂ)*z-a)) := by
    rw [map_sub, map_mul, Complex.conj_ofReal, Complex.conj_ofReal]
    linear_combination (b:ℂ) * hh
  rw [he, norm_neg, norm_mul, Complex.norm_conj, hz, one_mul]

def scaled (q x r d : ℝ) : Prop :=
  r^2 = q ∧ d^2 = q*x ∨ r^2 = q*x ∧ d^2 = q

private lemma norm_formula {r d q x : ℝ} (hq : 0 < q) (hr : scaled q x r d)
    {z : ℂ} (hz : ‖z‖ = 1) :
    ‖((r:ℂ)*z)^2-(d:ℂ)^2‖ = q*‖1-(x:ℂ)*z^2‖ := by
  have h : ‖((q*x:ℝ):ℂ)*z^2-(q:ℂ)‖ = q*‖1-(x:ℂ)*z^2‖ := by
    rw [show ((q*x:ℝ):ℂ)*z^2-(q:ℂ) = -(q:ℂ)*(1-(x:ℂ)*z^2) by push_cast; ring,
      norm_mul, norm_neg, Complex.norm_real, Real.norm_eq_abs, abs_of_pos hq]
  rw [mul_pow, ← Complex.ofReal_pow, ← Complex.ofReal_pow]
  rcases hr with ⟨hl,hu⟩ | ⟨hl,hu⟩
  · rw [hl, hu, symmetry q (q*x) (show ‖z^2‖ = 1 by simp [hz])]
    exact h
  · rwa [hl,hu]

private lemma distance (x : ℝ) {z : ℂ} (hz : ‖z‖ = 1) :
    1-|x| ≤ ‖1-(x:ℂ)*z^2‖ := by
  have h := norm_sub_norm_le (1:ℂ) ((x:ℂ)*z^2)
  rw [norm_one, norm_mul, norm_pow, hz, Complex.norm_real, Real.norm_eq_abs, one_pow, mul_one] at h
  exact h

theorem split_eq {r d q x : ℝ} (hq : 0 < q) (hr : scaled q x r d) (hx : |x| < 1)
    {z : ℂ} (hz : ‖z‖ = 1) :
    split r d z = (1-(r^2-d^2)/q*‖1-(x:ℂ)*z^2‖⁻¹)/2 := by
  have hp := mul_pos hq ((sub_pos.mpr hx).trans_le (distance x hz))
  rw [← norm_formula hq hr hz, norm_pos_iff, sq_sub_sq, mul_ne_zero_iff] at hp
  rw [split, phase_formula hp.1 hp.2, norm_formula hq hr hz]
  simp only [norm_mul, hz, mul_one, Complex.norm_real, Real.norm_eq_abs, sq_abs]
  ring

variable {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω} [IsProbabilityMeasure μ] {Z : Ω → ℂ}

theorem split_mean (hZ : ∀ u, ‖Z u‖ = 1) (hm : Measurable Z)
    (ho : ∀ i j : ℕ, (∫ u, Z u ^ i * conj (Z u ^ j) ∂μ) = if i = j then 1 else 0)
    {r d q x : ℝ} (hq : 0 < q) (hr : scaled q x r d) (hx : |x| < 1) :
    (∫ u, split r d (Z u) ∂μ) = (1-(r^2-d^2)/q*diagonal x)/2 := by
  have ho' (i j : ℕ) :
      (∫ u, (Z u ^ 2)^i * conj ((Z u ^ 2)^j) ∂μ) = if i = j then 1 else 0 := by
    simp_rw [← pow_mul, ho]
    simp
  have h := reciprocal_mean (Z := fun u ↦ Z u ^ 2) (fun u ↦ by simp [hZ])
    (by fun_prop) ho' hx
  have hi : Integrable (fun u ↦ ‖1-(x:ℂ)*Z u^2‖⁻¹) μ := by
    refine (integrable_const (1-|x|)⁻¹).mono' (by fun_prop) ?_
    refine Filter.Eventually.of_forall fun u ↦ ?_
    rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
    exact inv_anti₀ (sub_pos.mpr hx) (distance x (hZ u))
  simp_rw [fun u ↦ split_eq hq hr hx (hZ u)]
  rw [integral_div, integral_sub (integrable_const _) (hi.const_mul _), integral_const_mul, h]
  simp

theorem balanced_mean {r d : ℝ} (he : r^2 = d^2) (hZ : ∀ u, ‖Z u‖ = 1)
    (h : ∀ᵐ u ∂μ, (r:ℂ)*Z u+d ≠ 0 ∧ (r:ℂ)*Z u-d ≠ 0) :
    (∫ u, split r d (Z u) ∂μ) = 1/2 := by
  rw [integral_congr_ae (g := fun _ ↦ (1:ℝ)/2) (h.mono fun u hu ↦
    balanced he (hZ u) hu.1 hu.2)]
  simp

end Grothe.LowerAnalytic.RadialTail.Angle
