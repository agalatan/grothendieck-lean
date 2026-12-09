import Grothe.LowerAnalytic.HalfTiltSectorPanelVertexOps
import Grothe.LowerAnalytic.HalfTiltSectorPanelConvex

/-!
# From the integrated majorant to the vertex plane

The same checked tree controls both reflected signs. The pointwise
majorants each bound twice a norm, so their average bounds the sum of
the two norms in the section cost.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel.Vertex

open MeasureTheory

theorem bound {a : TiltRow} (ha : a ∈ profiles) {w s : ℚ} (hw : 0 ≤ w)
    {t : Tree} (ht : t.check Cell.root (testCell a w s) = true) {P : Plane}
    (h : ∀ x : Fin 10 → ℝ, (∑ i, x i^2) = 1 →
      Integrable (total t a w s x) gaussC ∧ (∫ z, total t a w s x z ∂gaussC) ≤ P.eval x) :
    P.Bound a w s := by
  intro x hx
  obtain ⟨hi,hb⟩ := h x hx
  let d := rebuild a ((w : ℝ) : ℂ) s x
  have hk (σ : ℂ) : Integrable
      (fun z ↦ ‖translated a (d 0) z + HalfTilt.expansion (perturb a d σ) z‖) gaussC :=
    ((translated_int a (d 0)).add (expansion_int (perturb a d σ))).norm
  rw [← signedCost_sum, signedCost, signedCost, ← integral_add (hk 1) (hk (-1))]
  refine le_trans (integral_mono_ae ((hk 1).add (hk (-1))) hi
    (Filter.Eventually.of_forall fun z ↦ ?_)) hb
  have hp := major_bound ha hw ht z _ (frame_cap ha (w : ℝ) s x hx 1 z norm_one)
  have hm := major_bound ha hw ht z _ (frame_cap ha (w : ℝ) s x hx (-1) z (by simp))
  rw [total_eq]
  dsimp only [Pi.add_apply, d, rebuild_zero]
  linarith only [hp,hm]

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel.Vertex
