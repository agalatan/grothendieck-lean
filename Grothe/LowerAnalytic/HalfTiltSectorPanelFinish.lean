import Grothe.LowerAnalytic.HalfTiltSectorPanelGrid
import Grothe.LowerAnalytic.HalfTiltSectorPanelVertexRun
import Grothe.LowerAnalytic.HalfTiltSectorPanelCheck

/-!
# From checked vertices and slabs to the sector comparison

The small slabs supply the bottom edge of each first strip. The fitted
polynomial guards then pay for convex interpolation all the way to the
top edge. The exterior slabs handle all remaining translations.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel.Vertex

theorem valid_vertices {a : TiltRow} (ha : a ∈ profiles) (hv : valid a = true)
    {V : Array Data} (hc : V.toList.all (fun v ↦ v.accept a) = true) : Valid a V := by
  intro v hm
  exact Data.sound ha hv (List.all_eq_true.mp hc v (by simpa using hm))

theorem Valid.append {a : TiltRow} {V W : Array Data} (hv : Valid a V) (hw : Valid a W) :
    Valid a (V ++ W) := by
  intro v hm
  rcases Array.mem_append.mp hm with h | h
  · exact hv v h
  · exact hw v h

def Covered (a : TiltRow) : Prop :=
  slabs.all (run a) = true ∧ ∃ (V : Array Data) (B : List Band), Valid a V ∧ grid a V B = true

theorem Covered.claim {a : TiltRow} (ha : a ∈ profiles) (hc : Covered a)
    {w s : ℝ} (hw : w ∈ Set.Icc (0 : ℝ) 10) (hs : s ∈ Set.Icc (0 : ℝ) 4.8) :
    rectangleClaim a w s := by
  obtain ⟨ho,V,B,hv,hg⟩ := hc
  by_cases h : s ≤ 0.05 ∨ 2.6 ≤ w
  · exact outer_of_check ha ho hw hs h
  push Not at h
  have hb : rectangleClaim a w 0.05 :=
    outer_of_check ha ho hw (by norm_num) (Or.inl le_rfl)
  exact grid_sound ha hv hg hb ⟨hw.1,h.2.le⟩ ⟨h.1.le,hs.2⟩

theorem sector_of_covers (h₁ : Covered .six) (h₂ : Covered .seven) (h₃ : Covered .peak) :
    SectorComparison := by
  apply sector_of_rectangles
  intro a ha w hw s hs
  refine Covered.claim ha ?_ hw hs
  simp only [profiles, List.mem_cons, List.not_mem_nil, or_false] at ha
  rcases ha with rfl | rfl | rfl
  · exact h₁
  · exact h₂
  · exact h₃

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel.Vertex
