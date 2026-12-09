import Grothe.LowerAnalytic.HalfTiltSliceAlgebra
import Grothe.LowerAnalytic.HalfTiltSliceDominated
import Grothe.LowerAnalytic.HalfTiltSliceTail

/-!
# Uniform Gaussian majorants and derivatives under the slice integral

A polynomial in the radius times the Gaussian is bounded, so one may
insert two powers of the squared output radius before estimating the
integrand. The resulting majorant is uniform in the horizontal
coordinate, even on slices passing through zero.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open MeasureTheory Real Set Filter

variable {P : SliceParam} {f g : ℝ → ℝ} {v : ℝ}

noncomputable section

def Good.eval (h : P.Good) (f : ℝ → ℝ) (v y : ℝ) : ℝ :=
  exp (-h.radius v y) * f (h.radius v y)

def Good.project (h : P.Good) (f : ℝ → ℝ) (v : ℝ) : ℝ :=
  ∫ y in Ioi 0, h.eval f v y

def Decays (P : SliceParam) (f : ℝ → ℝ) (g : ℝ → ℝ) : Prop :=
  ∀ t, 0 ≤ t → ∃ d, HasDerivAt f d t ∧ g t = (d - f t) * P.jac t

theorem RationalPart.next (h : P.Good) (hf : P.RationalPart f) :
    ∃ g, P.RationalPart g ∧ P.Decays f g := by
  obtain ⟨d,hd,he⟩ := hf.derivative h
  exact ⟨_, (hd.sub hf).mul .jac, fun t ht => ⟨d t, he t ht, rfl⟩⟩

theorem Good.eval_deriv (h : P.Good) (hd : P.Decays f g) (hv : 0 ≤ v) (y : ℝ) :
    HasDerivAt (fun x => h.eval f x y) (h.eval g v y) v := by
  obtain ⟨d,hd,he⟩ := hd _ (h.radius_nonneg hv y)
  have hr := h.deriv_radius hv y
  have he' := hr.neg.exp.mul (hd.comp v hr)
  unfold eval
  rw [he]
  convert he' using 1
  · rfl
  · simp only [Pi.neg_apply, Function.comp_apply]
    ring

theorem Good.eval_continuous (h : P.Good) (hf : P.RationalPart f) (hv : 0 ≤ v) :
    Continuous (h.eval f v) := by
  obtain ⟨_,_,hd⟩ := hf.derivative h
  refine continuous_iff_continuousAt.mpr fun y => ?_
  have hr := (h.radius_continuous v).continuousAt (x := y)
  exact hr.neg.rexp.mul ((hd _ (h.radius_nonneg hv y)).continuousAt.comp hr)

theorem Good.majorant (h : P.Good) (hf : P.RationalPart f) :
    ∃ M : ℝ → ℝ, IntegrableOn M (Ioi 0) ∧ ∀ y v, 0 ≤ v → |h.eval f v y| ≤ M y := by
  have ha : P.RationalPart P.A :=
    (RationalPart.scalar _).add ((RationalPart.scalar _).mul .radius)
  have hr : P.RationalPart (fun t => 1 + t * P.A t * P.A t) :=
    (RationalPart.scalar 1).add ((RationalPart.radius.mul ha).mul ha)
  obtain ⟨C,_,hc⟩ := ((hf.mul hr).mul hr).gaussian_bound h
  refine ⟨fun y => C * (((1 : ℝ)+y^2)⁻¹)^2, (slice_mass zero_lt_one).1.const_mul C, ?_⟩
  intro y v hv
  have ht := h.radius_nonneg hv y
  have he : 1 + h.radius v y * P.A (h.radius v y) * P.A (h.radius v y) = 1 + (v+y^2) := by
    conv => rhs; rw [← h.level_radius v y]
    rw [level, max_eq_left ht]
    unfold A
    ring
  have hb := hc _ ht
  rw [he, ← mul_assoc, ← mul_assoc, abs_mul, abs_mul, abs_of_pos (by positivity :
    0 < 1+(v+y^2))] at hb
  dsimp only
  rw [inv_pow, ← div_eq_mul_inv, le_div_iff₀ (by positivity), sq, ← mul_assoc]
  refine le_trans ?_ hb
  unfold eval
  gcongr <;> linarith

theorem Good.eval_integrable (h : P.Good) (hf : P.RationalPart f) (hv : 0 ≤ v) :
    IntegrableOn (h.eval f v) (Ioi 0) := by
  obtain ⟨_,hi,hb⟩ := h.majorant hf
  exact hi.mono' (h.eval_continuous hf hv).aestronglyMeasurable
    (Eventually.of_forall fun y => by rw [Real.norm_eq_abs]; exact hb y v hv)

theorem Good.project_deriv (h : P.Good) (hf : P.RationalPart f) (hg : P.RationalPart g)
    (hd : P.Decays f g) (hv : 0 ≤ v) :
    HasDerivWithinAt (h.project f) (h.project g v) (Ici 0) v := by
  obtain ⟨M,hi,hb⟩ := h.majorant hg
  exact half_integral_deriv (F := h.eval f) (G := h.eval g) (μ := volume.restrict (Ioi 0))
    (fun _ hx => h.eval_integrable hf hx) (fun _ hx => (h.eval_continuous hg hx).aestronglyMeasurable)
    hi (Eventually.of_forall hb) (Eventually.of_forall fun y _ hx =>
      (h.eval_deriv hd hx y).hasDerivWithinAt) hv

theorem Good.project_continuous (h : P.Good) (hf : P.RationalPart f) :
    ContinuousOn (h.project f) (Ici 0) := by
  obtain ⟨_,hg,hd⟩ := hf.next h
  exact fun _ hx => (h.project_deriv hf hg hd hx).continuousWithinAt

theorem Good.project_bound (h : P.Good) (hf : P.RationalPart f) :
    ∃ C : ℝ, ∀ v, 0 ≤ v → |h.project f v| ≤ C := by
  obtain ⟨M,hi,hb⟩ := h.majorant hf
  refine ⟨∫ y in Ioi 0, M y, fun v hv => ?_⟩
  rw [project, ← Real.norm_eq_abs]
  exact (norm_integral_le_integral_norm _).trans (integral_mono
    (h.eval_integrable hf hv).norm hi (fun y => by rw [Real.norm_eq_abs]; exact hb y v hv))

end

end Grothe.LowerAnalytic.HalfTilt.SliceParam
