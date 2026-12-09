import Grothe.LowerAnalytic.HalfTiltSliceTransverse
import Grothe.LowerAnalytic.HalfTiltSliceRegular

/-!
# Profiles of transverse moments

The transverse moment has a bounded primitive on the whole positive
half-line. Its derivative is a projection by vertical integration by
parts. This supplies three derivatives without any loss at zero.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Holomorphic Set MeasureTheory Real Filter

noncomputable section

variable {P : SliceParam} {v : ℝ} {f g : ℝ → ℝ}

theorem Good.transverse_eq (h : P.Good) (hf : P.RationalPart f) (hv : 0 ≤ v) :
    h.transverse f v = h.project (fun t => t * P.A t * P.A t * f t) v - v * h.project f v := by
  unfold transverse project
  rw [← integral_const_mul, ← integral_sub (h.eval_integrable hf.level_mul hv)
    ((h.eval_integrable hf hv).const_mul v)]
  apply integral_congr_ae
  filter_upwards with y
  have he := h.level_radius v y
  rw [level, max_eq_left (h.radius_nonneg hv y)] at he
  unfold Good.eval A
  linear_combination -exp (-h.radius v y) * f (h.radius v y) * he

theorem Good.transverse_profile (h : P.Good) (hf : P.RationalPart f) (c : ℝ) :
    ∃ p : Profile, ∀ v, 0 ≤ v → p.h v = c * h.transverse f v ∧
      p.d v = (-c/2) * h.project f v := by
  obtain ⟨g,hg,hd⟩ := hf.next h
  obtain ⟨q,hq,_⟩ := h.profile_of_project hf hg hd (-c/2)
  obtain ⟨M,hi,hb⟩ := h.majorant hf.level_mul
  let C := |c| * ∫ y in Ioi 0, M y
  have hb₀ (s : ℝ) (hs : 0 ≤ s) : |c * h.transverse f s| ≤ C := by
    rw [abs_mul, transverse, ← Real.norm_eq_abs]
    exact mul_le_mul_of_nonneg_left ((norm_integral_le_integral_norm _).trans (integral_mono
      (h.transverse_int hf hs).norm hi (fun y => by
        rw [Real.norm_eq_abs]
        exact (scale_le h f hs y).trans (hb y s hs)))) (abs_nonneg _)
  have he (s : ℝ) (hs : 0 ≤ s) :
      HasDerivWithinAt (fun v => c * h.transverse f v) (q.h s) (Ici 0) s := by
    refine ((h.transverse_deriv hf hg hd hs).const_mul c).congr_deriv ?_
    rw [h.transverse_ibp hf hg hd hs, hq]
    ring
  let p : RightProfile :=
    { h := fun v => c * h.transverse f v
      d := q.h
      d₂ := q.d
      d₃ := q.d₂
      first := he
      second := q.first
      third := q.second
      cont := fun x hx => (q.third x hx).continuousWithinAt
      bound := max C q.bound
      b₀ := fun x hx => (hb₀ x hx).trans (le_max_left _ _)
      b₁ := fun x hx => (q.b₀ x hx).trans (le_max_right _ _)
      b₂ := fun x hx => (q.b₁ x hx).trans (le_max_right _ _)
      b₃ := fun x hx => (q.b₂ x hx).trans (le_max_right _ _) }
  refine ⟨p.extend, fun x hx => ⟨p.extend_h hx, ?_⟩⟩
  have hh : p.extend.d x = q.h x := ite_eq_left hx
  rw [hh, hq]

end

end Grothe.LowerAnalytic.HalfTilt.SliceParam
