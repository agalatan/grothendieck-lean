import Grothe.LowerAnalytic.CapPolar
import Grothe.LowerAnalytic.HalfTiltSectorPanel
import Grothe.LowerAnalytic.HalfTiltSectorPolar

/-!
# The cost of clipping the reciprocal near a translated pole

The radial Jacobian cancels the inverse distance. What remains on each ray
is a triangle of area δ/2. The same estimate works at every translation.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector

open Grothe.Lower Real MeasureTheory Set

noncomputable section

private def triangle (δ : ℝ) (p : ℝ × ℝ) : ℝ := max (1-p.1/δ) 0

private theorem triangle_integral {δ : ℝ} (hδ : 0 < δ) :
    (∫ p in Complex.polarCoord.target, triangle δ p) = δ * π := by
  let f (r : ℝ) := (Ioc 0 δ).indicator (fun u ↦ 1-u/δ) r
  have hr : (∫ r in Ioi (0 : ℝ), f r) = δ/2 := by
    unfold f
    rw [← integral_indicator measurableSet_Ioi, indicator_indicator,
      inter_eq_right.mpr Ioc_subset_Ioi_self, integral_indicator measurableSet_Ioc,
      ← intervalIntegral.integral_of_le hδ.le,
      intervalIntegral.integral_sub (by apply Continuous.intervalIntegrable; fun_prop)
        (by apply Continuous.intervalIntegrable; fun_prop),
      intervalIntegral.integral_const, smul_eq_mul, intervalIntegral.integral_div, integral_id]
    field_simp
    ring
  have hpt : ∀ p ∈ Ioi (0 : ℝ) ×ˢ Ioo (-π) π,
      triangle δ p = f p.1 * (fun _ : ℝ ↦ (1 : ℝ)) p.2 := by
    intro p hp
    have hu : 0 < p.1 := hp.1
    rw [triangle, mul_one]
    by_cases h : p.1 ≤ δ
    · rw [max_eq_left (sub_nonneg.mpr ((div_le_one hδ).mpr h))]
      exact (indicator_of_mem (show p.1 ∈ Ioc 0 δ from ⟨hu,h⟩) (fun u : ℝ ↦ 1-u/δ)).symm
    rw [max_eq_right (sub_nonpos.mpr ((one_le_div hδ).mpr (le_of_not_ge h)))]
    exact (indicator_of_notMem (show p.1 ∉ Ioc 0 δ from fun hx ↦ h hx.2)
      (fun u : ℝ ↦ 1-u/δ)).symm
  rw [Complex.polarCoord_target, setIntegral_congr_fun (measurableSet_Ioi.prod measurableSet_Ioo) hpt]
  refine (setIntegral_target_mul f (fun _ ↦ (1 : ℝ))).trans ?_
  rw [hr, ← integral_Ioc_eq_integral_Ioo, ← intervalIntegral.integral_of_le
    (by linarith only [pi_pos] : -π ≤ π), intervalIntegral.integral_const, smul_eq_mul]
  ring

variable {P : SliceParam}

private theorem weight_cap (h : P.Good) (ha : 0.543 ≤ (P.a : ℝ)) (hb : 0.134 ≤ (P.b : ℝ))
    (w : ℂ) : h.planeWeight w * radiusCap (Complex.normSq (h.preimage w)) ≤ 1.94/π := by
  have hh := mul_le_mul_of_nonneg_left (cap_weight (h.inverse_nonneg w) ha hb)
    (inv_nonneg.mpr pi_pos.le)
  rw [SliceParam.Good.preimage, h.inverse_normSq, SliceParam.Good.planeWeight,
    SliceParam.jac, SliceParam.A, SliceParam.B]
  simp only [div_eq_mul_inv] at hh ⊢
  linarith only [hh]

/-- Integrate a nonnegative remainder after clipping the inverse distance.
The majorant only needs to hold away from the pole. -/
theorem disk_charge (h : P.Good) {a : TiltRow} (hp : P = ⟨a.l-2*a.β, a.β, a.ρ⟩)
    (ha : 0.543 ≤ (P.a : ℝ)) (hb : 0.134 ≤ (P.b : ℝ)) {δ : ℝ} (hδ : 0 < δ)
    (s : ℝ) (q : ℂ) {F : ℂ → ℝ} (hm : Measurable F) (hi : Integrable F gaussC)
    (hf : ∀ z, 0 ≤ F z)
    (hr : ∀ z, 0 < ‖translated a q z‖ →
      ‖translated a q z‖ * F z ≤
        s^2 * radiusCap (Complex.normSq z) * max (1-‖translated a q z‖/δ) 0) :
    (∫ z, F z ∂gaussC) ≤ 1.94*δ*s^2 := by
  have ht : Integrable (triangle δ) (volume.restrict Complex.polarCoord.target) := by
    apply Integrable.of_integral_ne_zero
    rw [triangle_integral hδ]
    positivity
  rw [h.shifted_polar q hm hi]
  refine (integral_mono_of_nonneg ?_ (ht.const_mul (1.94/π*s^2)) ?_).trans_eq ?_
  · filter_upwards [ae_restrict_mem Complex.polarCoord.open_target.measurableSet] with p hpt
    have hpos : 0 < p.1 := hpt.1
    exact mul_nonneg (h.planeWeight_nonneg _) (mul_nonneg hpos.le (hf _))
  · filter_upwards [ae_restrict_mem Complex.polarCoord.open_target.measurableSet] with p hpt
    have hpos : 0 < p.1 := hpt.1
    let w := Complex.polarCoord.symm p - q
    have hw : ‖translated a q (h.preimage w)‖ = p.1 := by
      rw [show w = Complex.polarCoord.symm p - q from rfl, h.translated_preimage hp,
        Complex.norm_polarCoord_symm, abs_of_pos hpos]
    have he := hr (h.preimage w) (hpos.trans_eq hw.symm)
    rw [hw] at he
    refine (mul_le_mul_of_nonneg_left he (h.planeWeight_nonneg w)).trans ?_
    have hm' := mul_le_mul_of_nonneg_right (weight_cap h ha hb w)
      (mul_nonneg (sq_nonneg s) (le_max_right (1-p.1/δ) 0))
    change _ ≤ 1.94/π*s^2 * max (1-p.1/δ) 0
    linarith only [hm']
  · rw [integral_const_mul, triangle_integral hδ,
      show 1.94/π*s^2*(δ*π) = 1.94/π*π*(δ*s^2) by ring, div_mul_cancel₀ _ pi_pos.ne']
    ring

end

end Grothe.LowerAnalytic.HalfTilt.Sector
