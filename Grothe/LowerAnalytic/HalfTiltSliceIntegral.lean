import Grothe.LowerAnalytic.HalfTiltSliceTail
import Grothe.LowerAnalytic.HalfTiltSliceEdge

/-!
# Integrating the two radial majorants

The fixed cutoff 50 in t lies beyond y = 40 for all the finite cells.
For large v the entire slice lies in the range of the first majorant.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Real Set MeasureTheory

variable {P : SliceParam} {v w : ℝ} {f : ℝ → ℝ}

theorem Good.levels (h : P.Good) :
    P.level 7 ≤ 18 ∧ P.level 24 ≤ 1600 ∧ 1632 ≤ P.level 50 := by
  have ha := (Rat.cast_le (K := ℝ)).mpr h.1
  have hA := (Rat.cast_le (K := ℝ)).mpr h.2.1
  have hb := (Rat.cast_le (K := ℝ)).mpr h.2.2.1
  have hB := (Rat.cast_le (K := ℝ)).mpr h.2.2.2.1
  norm_num at ha hA hb hB
  have ha' := h.a_pos
  have hb' := h.b_pos
  norm_num [level]
  refine ⟨?_,?_,?_⟩
  · have h7 : (P.a : ℝ) + P.b * 7 ≤ 1.568 := by linarith
    nlinarith only [pow_le_pow_left₀ (by positivity) h7 2]
  · have h24 : (P.a : ℝ) + P.b * 24 ≤ 4.016 := by linarith
    nlinarith only [pow_le_pow_left₀ (by positivity) h24 2]
  · have h50 : 7.24 ≤ (P.a : ℝ) + P.b * 50 := by linarith
    nlinarith only [pow_le_pow_left₀ (by norm_num) h50 2]

theorem Good.edge_large (h : P.Good) (hv : v ≤ 32) : 40 ≤ P.edge v 50 := by
  apply Real.le_sqrt_of_sq_le
  linarith only [hv, h.levels.2.2]

private theorem majorize {c : ℝ} (hv : 0 ≤ v) (hw : 0 ≤ w) (_hc : 0 ≤ c)
    (hi : IntegrableOn (fun y : ℝ => ((v+y^2)⁻¹)^2) (Ioi w))
    (hf : Continuous f) (hle : ∀ y ∈ Ioi w, |f y| * (v+y^2)^2 ≤ c) :
    IntegrableOn f (Ioi w) ∧
    |∫ y in Ioi w, f y| ≤ c * ∫ y in Ioi w, ((v+y^2)⁻¹)^2 := by
  have hb (y : ℝ) (hy : y ∈ Ioi w) : ‖f y‖ ≤ c * ((v+y^2)⁻¹)^2 := by
    have hy' := hw.trans_lt hy
    rw [Real.norm_eq_abs, inv_pow, ← div_eq_mul_inv, le_div_iff₀ (by positivity)]
    exact hle y hy
  have hm := hi.const_mul c
  have hf' : IntegrableOn f (Ioi w) := by
    refine hm.mono' hf.aestronglyMeasurable ?_
    filter_upwards [ae_restrict_mem measurableSet_Ioi] with y hy
    exact hb y hy
  refine ⟨hf', ?_⟩
  rw [← Real.norm_eq_abs, ← integral_const_mul]
  exact (norm_integral_le_integral_norm f).trans
    (setIntegral_mono_on hf'.norm hm measurableSet_Ioi hb)

theorem Good.remainder (h : P.Good) (hv : 0 ≤ v) (hw : 40 ≤ w)
    (hf : Continuous (fun y => f (h.radius v y)))
    (hle : ∀ t : ℝ, 24 ≤ t → |f t| * (P.level t)^2 ≤ 3/4) :
    IntegrableOn (fun y => f (h.radius v y)) (Ioi w) ∧
    |∫ y in Ioi w, f (h.radius v y)| ≤ 0.000004 := by
  have hw' : 0 < w := by linarith
  obtain ⟨hi, hu⟩ := slice_tail hv hw'
  have hb := majorize hv hw'.le (by norm_num : (0 : ℝ) ≤ 3/4) hi hf (by
    intro y hy
    have hy' := hw.trans (le_of_lt hy)
    rw [← h.level_radius v y]
    apply hle
    apply h.level_strict.le_iff_le.mp
    rw [h.level_radius]
    nlinarith only [h.levels.2.1, hv, hy'])
  refine ⟨hb.1, hb.2.trans ?_⟩
  have he : 1 / (3*w^3) ≤ (1 : ℝ) / (3*40^3) := by gcongr
  linarith only [hu.trans he]

theorem Good.integrable (h : P.Good) (hv : 0 ≤ v)
    (hf : Continuous (fun y => f (h.radius v y)))
    (hle : ∀ t : ℝ, 24 ≤ t → |f t| * (P.level t)^2 ≤ 3/4) :
    IntegrableOn (fun y => f (h.radius v y)) (Ioi 0) := by
  rw [← Ioc_union_Ioi_eq_Ioi (by norm_num : (0 : ℝ) ≤ 40)]
  exact (hf.integrableOn_Icc.mono_set Ioc_subset_Icc_self).union
    (h.remainder hv le_rfl hf hle).1

theorem Good.far (h : P.Good) (hv : 18 ≤ v)
    (hf : Continuous (fun y => f (h.radius v y)))
    (hle : ∀ t : ℝ, 7 ≤ t → |f t| * (P.level t)^2 ≤ 2) :
    |∫ y in Ioi 0, f (h.radius v y)| ≤ 2 / (v*√v) := by
  have hv' : 0 < v := by linarith
  have hb := majorize hv'.le le_rfl (by norm_num : (0 : ℝ) ≤ 2) (slice_mass hv').1 hf (by
    intro y _
    rw [← h.level_radius v y]
    apply hle
    apply h.level_strict.le_iff_le.mp
    rw [h.level_radius]
    linarith only [h.levels.1, hv, sq_nonneg y])
  exact hb.2.trans (by
    simpa only [← mul_div_assoc, mul_one] using
      mul_le_mul_of_nonneg_left (slice_mass_le hv') (by norm_num : (0 : ℝ) ≤ 2))

end Grothe.LowerAnalytic.HalfTilt.SliceParam
