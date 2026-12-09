import Grothe.LowerAnalytic.HalfTiltSliceRadial
import Grothe.LowerAnalytic.HalfTiltSliceSegment
import Grothe.LowerAnalytic.HalfTiltSliceMoments

/-!
# Primitives for the two projected quadratic weights

The transverse integration by parts eliminates a factor of the squared
vertical coordinate. The identities hold at the origin as well, so
differentiation never divides by the horizontal coordinate.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Holomorphic Set MeasureTheory Real Filter

noncomputable section

variable {P : SliceParam} {v : ℝ} {f g : ℝ → ℝ}

private theorem inv_eq (h : P.Good) {t : ℝ} (ht : 0 ≤ t) :
    t * P.A t * P.A t * P.invSq' t = P.jac t - P.radialWeight t - P.invSq t := by
  have ha := (h.A_pos ht).ne'
  have hb := (h.B_pos ht).ne'
  unfold invSq' radialWeight invSq jac
  field_simp
  unfold A B
  ring

private theorem inv_ibp (h : P.Good) (hv : 0 ≤ v) :
    h.project P.invSq v + 2*v*h.project P.invSq' v =
      2*h.project P.jac v - 2*h.project P.radialWeight v := by
  have he := h.transverse_ibp P.inv_raw P.inv'_raw h.inv_decays hv
  rw [h.transverse_eq P.inv'_raw hv] at he
  have hi : h.project (fun t => t * P.A t * P.A t * P.invSq' t) v =
      h.project P.jac v - h.project P.radialWeight v - h.project P.invSq v := by
    have ha := h.eval_integrable (RationalPart.jac (P := P)) hv
    have hb := h.eval_integrable P.radial_raw hv
    unfold Good.project
    rw [← integral_sub ha hb, ← integral_sub (ha.sub' hb) (h.eval_integrable P.inv_raw hv)]
    apply integral_congr_ae
    filter_upwards with y
    dsimp only [Good.eval]
    rw [inv_eq h (h.radius_nonneg hv y)]
    ring
  rw [hi] at he
  linarith only [he]

private theorem width_eq (h : P.Good) (hv : 0 ≤ v) :
    h.transverse P.widthWeight v = h.project P.radialWeight v - v*h.project P.widthWeight v := by
  rw [h.transverse_eq P.width_raw hv]
  congr 1
  unfold Good.project
  apply integral_congr_ae
  filter_upwards with y
  have ha := (h.A_pos (h.radius_nonneg hv y)).ne'
  unfold Good.eval widthWeight invSq radialWeight
  field_simp

def Good.law₁ (h : P.Good) (v : ℝ) :=
  (2*h.project P.radialWeight v - h.project P.jac v) / π

def Good.law₂ (h : P.Good) (v : ℝ) :=
  ((2*h.project P.radialWeight v - 4*h.transverse P.widthWeight v)/√2 +
    P.rho*h.project P.jac v) / π

theorem Good.signed_profiles (h : P.Good) :
    ∃ p q j : Profile, ∀ v, 0 ≤ v →
      (p.ell v = h.law₁ v ∧ q.ell v = h.law₂ v ∧
      p.d v = (h.project P.invSq' v + h.jet v/2) / π ∧
      q.d v = (-h.project P.widthWeight v / √2 + P.rho*h.jet v/2) / π) ∧
      j.h v + 2*v*j.d v = h.marginal v ∧
      p.h v = h.project P.invSq v / π - j.h v/2 ∧
      q.h v = √2 * h.transverse P.widthWeight v / π - P.rho*j.h v/2 := by
  obtain ⟨j,hj⟩ := h.segment_profile
  obtain ⟨z,hz,hz'⟩ := h.profile_of_project P.inv_raw P.inv'_raw h.inv_decays (1/π)
  obtain ⟨y,hy⟩ := h.transverse_profile P.width_raw (2/π)
  refine ⟨combine z.extend j 1 (-1/2), combine y j (1/√2) (-(P.rho : ℝ)/2), j, fun v hv =>
    ⟨?_, (hj v hv).1, ?_, ?_⟩⟩
  case refine_2 =>
    dsimp only [combine]
    rw [z.extend_h hv, hz]
    ring
  case refine_3 =>
    dsimp only [combine]
    rw [(hy v hv).1]
    have he : 2 / √2 = √2 := by
      rw [div_eq_iff (by positivity), ← sq, sq_sqrt (by norm_num)]
    conv_rhs => rw [← he]
    ring
  have hzv : z.extend.d v = z.d v := ite_eq_left hv
  have he := (hj v hv).1
  rw [marginal] at he
  dsimp only [Profile.ell, combine, law₁, law₂]
  rw [z.extend_h hv, hzv, hz, hz', (hy v hv).1, (hy v hv).2, (width_eq h hv),
    show j.h v = 2 * h.project P.jac v / π - 2*v*j.d v from eq_sub_of_add_eq he,
    (hj v hv).2]
  refine ⟨?_, ?_, ?_, ?_⟩
  · dsimp only
    rw [show h.project P.invSq v = 2*h.project P.jac v - 2*h.project P.radialWeight v -
      2*v*h.project P.invSq' v from eq_sub_of_add_eq (inv_ibp h hv)]
    ring
  all_goals ring

theorem Good.quadratic_profiles (h : P.Good) :
    ∃ p q : Profile, ∀ v, 0 ≤ v →
      p.ell v = h.law₁ v ∧ q.ell v = h.law₂ v ∧
      p.d v = (h.project P.invSq' v + h.jet v/2) / π ∧
      q.d v = (-h.project P.widthWeight v / √2 + P.rho*h.jet v/2) / π := by
  obtain ⟨p,q,j,hj⟩ := h.signed_profiles
  exact ⟨p,q,fun v hv ↦ (hj v hv).1⟩

end

end Grothe.LowerAnalytic.HalfTilt.SliceParam
