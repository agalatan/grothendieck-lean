import Grothe.LowerAnalytic.HalfTiltSliceCover
import Grothe.LowerAnalytic.HalfTiltSliceEnclose
import Grothe.LowerAnalytic.HalfTiltSliceStandard

/-!
# Assembly of the two scalar comparisons

For Row 6 the same two endpoint enclosures prove the standard
inequality and supply the signed data for the extended slabs.
The other profiles only need the standard comparison.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Real Set

namespace SliceParam

def Good.Standard {P : SliceParam} (h : P.Good) : Prop :=
  ∀ u, 0 < u → u ≤ 0.064 → ∀ v, 0 ≤ v →
    KernelBound Budget.standard v (h.first v u) (h.second v u) (h.density v / π)

variable {P : SliceParam}

private theorem certified_six (h : six.Good) (ho : ordered 0 cuts = true)
    (hc : adjacent 0 radialPairs = true) (he : checkExtended = true) :
    RadialEnclosures h.first h.second h.density := by
  refine ⟨fun _ hv => (h.affine hv).1, fun _ hv => (h.affine hv).2, ?_, ?_⟩
  · intro r hr v hv
    have hh := adjacent_mem hc hr
    have hv0 := (show (0 : ℝ) ≤ r.1.a by exact_mod_cast hh.1).trans hv.1
    have hv32 := hv.2.trans (show (r.1.b : ℝ) ≤ 32 by exact_mod_cast hh.2)
    obtain ⟨hB,hC,hp⟩ := h.enclosed ho hv hv0 hv32
    have ht : checkSix six.table r.1 = true := List.all_eq_true.mp he r hr
    simp only [checkSix, extendedTest, Bool.and_eq_true, decide_eq_true_eq] at ht
    exact ⟨contained_encloses ht.1.1.1 hB, contained_encloses ht.1.1.2 hC,
      (Rat.cast_le.mpr ht.1.2).trans hp⟩
  · intro v hv u hu
    exact h.far_bounds hv ⟨by linarith only [hu.1], hu.2⟩

private theorem standard_all (h : P.Good) (hc : adjacent 0 radialPairs = true)
    (ht : ∀ r ∈ radialPairs, ∀ v ∈ Icc (r.1.a : ℝ) r.1.b, 0 ≤ v → v ≤ 32 →
      ∃ (B C : KernelBox) (pL : ℚ), standardTest r.1.a r.1.b pL B C = true ∧
        B.Encloses (h.first v 0) (h.second v 0) ∧ C.Encloses (h.first v 0.098) (h.second v 0.098) ∧
        (pL : ℝ) ≤ h.density v)
    (u : ℝ) (hu : 0 < u) (hu' : u ≤ 0.064) (v : ℝ) (hv : 0 ≤ v) :
    KernelBound Budget.standard v (h.first v u) (h.second v u) (h.density v / π) := by
  rcases le_or_gt 32 v with hv' | hv'
  · obtain ⟨hx,hy,hp⟩ := h.far_bounds hv' (u := u) ⟨hu.le, by linarith only [hu']⟩
    exact standard_far hv' hx hy hp
  obtain ⟨r,hr,hvr⟩ := adjacent_cover hc (by simpa only [Rat.cast_zero] using hv) hv'
  obtain ⟨B,C,pL,hs,hB,hC,hp⟩ := ht r hr v hvr hv hv'.le
  exact standard_of_test hs (adjacent_mem hc hr).1 hvr hp ⟨hu.le,hu'⟩
    (h.affine hv).1 (h.affine hv).2 hB hC

theorem row_six (h : six.Good) (ho : ordered 0 cuts = true)
    (hc : adjacent 0 radialPairs = true) (he : checkExtended = true) :
    h.Standard ∧ RadialEnclosures h.first h.second h.density := by
  have large := certified_six h ho hc he
  refine ⟨standard_all h hc ?_, large⟩
  intro r hr v hv _ _
  have ht : checkSix six.table r.1 = true := List.all_eq_true.mp he r hr
  simp only [checkSix, Bool.and_eq_true] at ht
  exact ⟨r.1.left, r.1.right, r.1.p, ht.2, large.boxes r hr v hv⟩

theorem row_other (h : P.Good)
    (ho : ordered 0 cuts = true) (hc : adjacent 0 radialPairs = true)
    (hs : checkStandard P = true) : h.Standard := by
  refine standard_all h hc ?_
  intro r hr v hv hv0 hv32
  have ht : checkSmall P.table r.1.a r.1.b = true := List.all_eq_true.mp hs r hr
  let zs := crossSections r.1.a r.1.b P.table
  exact ⟨bounds zs Heights.left, bounds zs Heights.right, -cap zs Heights.negP,
    ht, h.enclosed ho hv hv0 hv32⟩

end SliceParam

end Grothe.LowerAnalytic.HalfTilt
