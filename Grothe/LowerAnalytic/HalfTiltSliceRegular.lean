import Grothe.LowerAnalytic.HalfTiltSliceMarginal
import Grothe.LowerAnalytic.HalfTiltHolomorphicExtend

/-!
# Bounded third derivatives of projected densities

The iterated derivative construction is independent of the order of the
remote chaos. At zero all three witnesses are right derivatives. The
extension of a right profile preserves every one of them.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Holomorphic Real Set

noncomputable section

variable {P : SliceParam} {f g : ℝ → ℝ}

private theorem normalized_bound (h : P.Good) (hf : P.RationalPart f) (c : ℝ) :
    ∃ C : ℝ, ∀ v, 0 ≤ v → |c * h.project f v| ≤ C := by
  obtain ⟨C,hC⟩ := h.project_bound hf
  refine ⟨|c| * C, fun v hv => ?_⟩
  rw [abs_mul]
  exact mul_le_mul_of_nonneg_left (hC v hv) (abs_nonneg _)

theorem Good.profile_of_project (h : P.Good) (hf : P.RationalPart f)
    (hg : P.RationalPart g) (hd : P.Decays f g) (c : ℝ) :
    ∃ p : RightProfile, p.h = (fun v => c * h.project f v) ∧
      p.d = (fun v => c * h.project g v) := by
  obtain ⟨j,hj,hgj⟩ := hg.next h
  obtain ⟨k,hk,hjk⟩ := hj.next h
  obtain ⟨A,hA⟩ := normalized_bound h hf c
  obtain ⟨B,hB⟩ := normalized_bound h hg c
  obtain ⟨C,hC⟩ := normalized_bound h hj c
  obtain ⟨D,hD⟩ := normalized_bound h hk c
  let p : RightProfile :=
    { h := fun v => c * h.project f v
      d := fun v => c * h.project g v
      d₂ := fun v => c * h.project j v
      d₃ := fun v => c * h.project k v
      first := fun _ hv => (h.project_deriv hf hg hd hv).const_mul c
      second := fun _ hv => (h.project_deriv hg hj hgj hv).const_mul c
      third := fun _ hv => (h.project_deriv hj hk hjk hv).const_mul c
      cont := continuousOn_const.mul (h.project_continuous hk)
      bound := max (max A B) (max C D)
      b₀ := fun x hx => (hA x hx).trans ((le_max_left _ _).trans (le_max_left _ _))
      b₁ := fun x hx => (hB x hx).trans ((le_max_right _ _).trans (le_max_left _ _))
      b₂ := fun x hx => (hC x hx).trans ((le_max_left _ _).trans (le_max_right _ _))
      b₃ := fun x hx => (hD x hx).trans ((le_max_right _ _).trans (le_max_right _ _)) }
  exact ⟨p, rfl, rfl⟩

theorem Good.marginal_profile (h : P.Good) :
    ∃ p : Profile, ∀ v, 0 ≤ v → p.h v = h.marginal v ∧ p.d v = -h.density v / π := by
  obtain ⟨p,hp,hd⟩ := h.profile_of_project .jac P.slope_raw h.jac_decays (2/π)
  refine ⟨p.extend, fun v hv => ?_⟩
  have he : p.extend.d v = p.d v := ite_eq_left hv
  rw [p.extend_h hv, he, hp, hd, h.density_project, marginal]
  constructor <;> ring

end

end Grothe.LowerAnalytic.HalfTilt.SliceParam
