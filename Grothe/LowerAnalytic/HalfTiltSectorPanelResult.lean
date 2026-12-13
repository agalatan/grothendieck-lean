import Grothe.LowerAnalytic.HalfTiltSectorDisk
import Grothe.LowerAnalytic.HalfTiltSectorFrameCap
import Grothe.LowerAnalytic.HalfTiltSliceParams

/-!
# Reduction to a single integrated polynomial price

On the Gaussian tail it suffices to integrate the squared perturbation.
The bounded annuli can each use their own three scalar price parameters
and a common pointwise cap on the two signed perturbations.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector

open Grothe.Lower MeasureTheory

noncomputable section

/-- K bounds both squared perturbation norms at the actual amplitude.
The parameter V may give a larger bound valid on an entire amplitude interval. -/
def Priced (δ K : ℝ) (x d e : ℂ) (J : ℝ) : Prop :=
  (1 ≤ ‖x‖ ∧ ‖d‖^2 + ‖e‖^2 ≤ 2*J) ∨
    ∃ l m g V : ℝ, 0 < l ∧ l ≤ m ∧ 0 ≤ g ∧ K ≤ V ∧
      g*(‖x‖^2+V) ≤ 2 ∧ (l ≤ ‖x‖ ∨ (l = δ ∧ g = 0)) ∧
      panelInv l m (‖x‖^2) *
        (panelPrice g (‖x‖^2) (hre x d) (‖d‖^2) V +
         panelPrice g (‖x‖^2) (hre x e) (‖e‖^2) V) ≤ 2*J

theorem Priced.bound {δ K J : ℝ} {x d e : ℂ} (h : Priced δ K x d e J) (hx : 0 < ‖x‖)
    (hd : ‖d‖^2 ≤ K) (he : ‖e‖^2 ≤ K) :
    ‖x‖ * max ((excess x d+excess x e)/2-J) 0 ≤ K * max (1-‖x‖/δ) 0 := by
  have h0 := mul_nonneg ((sq_nonneg _).trans hd) (le_max_right (1-‖x‖/δ) 0)
  rw [mul_max_of_nonneg _ _ hx.le, mul_zero, max_le_iff]
  refine ⟨?_, h0⟩
  rcases h with ⟨hl,hu⟩ | ⟨l,m,g,V,hl,hm,hg,hV,hc,hr,hJ⟩
  · have hj : 0 ≤ J := by linarith only [hu, sq_nonneg ‖d‖, sq_nonneg ‖e‖]
    have hd' := (le_div_iff₀ hx).mp (excess_local hx d)
    have he' := (le_div_iff₀ hx).mp (excess_local hx e)
    linarith only [hd', he', hu, mul_le_mul_of_nonneg_right hl hj, h0]
  have hb (u : ℂ) (hu : ‖u‖^2 ≤ K) :
      ‖x‖ * (excess x u - panelInv l m (‖x‖^2) *
        panelPrice g (‖x‖^2) (hre x u) (‖u‖^2) V) ≤ K * max (1-‖x‖/δ) 0 :=
    (mul_le_mul_of_nonneg_left (le_max_left _ _) hx.le).trans
      ((panel_excess hx hg (hu.trans hV) hc hl hm hr).trans
        (mul_le_mul_of_nonneg_right hu (le_max_right _ _)))
  linarith only [hb d hd, hb e he, mul_le_mul_of_nonneg_left hJ hx.le]

private theorem row_lower {a : TiltRow} (ha : a ∈ profiles) :
    0.543 ≤ (a.params.a : ℝ) ∧ 0.134 ≤ (a.params.b : ℝ) := by
  simp only [profiles, List.mem_cons, List.not_mem_nil, or_false] at ha
  rcases ha with rfl | rfl | rfl <;>
    norm_num [TiltRow.params, TiltRow.six, TiltRow.seven, TiltRow.peak]

/-- The remaining integral is a polynomial on each panel. -/
theorem sector_of_panel {a : TiltRow} (ha : a ∈ profiles) (w : ℂ) (s : ℝ) (x : Fin 10 → ℝ)
    (hx : ∑ i, x i^2 = 1) {δ : ℝ} (hδ : 1/125 ≤ δ) (J : ℂ → ℝ)
    (hm : Measurable J) (hi : Integrable J gaussC)
    (hp : ∀ z, let d := rebuild a w s x
      Priced δ (s^2*radiusCap (Complex.normSq z)) (translated a w z)
        (expansion (perturb a d 1) z) (expansion (perturb a d (-1)) z) (J z))
    (hJ : (∫ z, J z ∂gaussC) ≤ (1-2*δ)*s^2) :
    let d := rebuild a w s x
    sectionCost a d ≤ reference a w + 2 * variation a w (d 1) (d 2) + 0.99953*s^2 := by
  let d := rebuild a w s x
  let F (z : ℂ) := max (pairedRemainder a d z - J z) 0
  obtain ⟨hr,he⟩ := pairedRemainder_integral a d
  have hfm : Measurable F := ((remainder_measurable a d).sub hm).max measurable_const
  have hfi : Integrable F gaussC := (hr.sub hi).sup (integrable_const 0)
  obtain ⟨ha',hb'⟩ := row_lower ha
  have hF := disk_charge (SliceParam.good_params ha) (a := a) rfl ha' hb'
    (by linarith only [hδ] : 0 < δ) s w
    hfm hfi (fun _ ↦ le_max_right _ _) (fun z hz ↦
      (hp z).bound hz (frame_cap ha w s x hx 1 z norm_one)
        (frame_cap ha w s x hx (-1) z (by simp)))
  have hh := integral_mono (hr.sub' hi) hfi (fun z ↦ le_max_left _ _)
  rw [integral_sub hr hi, he, show d 0 = w from rfl] at hh
  change sectionCost a d ≤ reference a w + 2 * variation a w (d 1) (d 2) + 0.99953*s^2
  linarith only [hh, hF, hJ, mul_le_mul_of_nonneg_right hδ (sq_nonneg s), sq_nonneg s]

end

end Grothe.LowerAnalytic.HalfTilt.Sector
