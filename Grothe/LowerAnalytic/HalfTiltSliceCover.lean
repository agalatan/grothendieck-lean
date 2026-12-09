import Grothe.LowerAnalytic.HalfTiltSliceCheck

/-!
# Coverage of the closed radial interval

Both endpoints are included in the box tests. This also covers knots
and zero, which can be discarded in the Gaussian integration by parts
but are required in the pointwise small-energy theorem.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Set

variable {l : ℚ} {rs : List (RadialRow × List ℚ)} {v : ℝ}

theorem adjacent_mem (hc : adjacent l rs = true) {r : RadialRow × List ℚ} (hr : r ∈ rs) :
    l ≤ r.1.a ∧ r.1.b ≤ 32 := by
  induction rs generalizing l with
  | nil => simp at hr
  | cons s rs ih =>
    simp only [adjacent, Bool.and_eq_true, decide_eq_true_eq] at hc
    rcases List.mem_cons.mp hr with rfl | hr
    · exact ⟨hc.1.1.ge, hc.1.2.2⟩
    obtain ⟨ha,hb⟩ := ih hc.2 hr
    exact ⟨hc.1.2.1.trans ha, hb⟩

theorem adjacent_cover (hc : adjacent l rs = true) (hv : (l : ℝ) ≤ v) (hv' : v < 32) :
    ∃ r ∈ rs, v ∈ Icc (r.1.a : ℝ) r.1.b := by
  induction rs generalizing l with
  | nil =>
    simp only [adjacent, decide_eq_true_eq] at hc
    rw [hc, Rat.cast_ofNat] at hv
    exact (hv'.not_ge hv).elim
  | cons r rs ih =>
    simp only [adjacent, Bool.and_eq_true, decide_eq_true_eq] at hc
    rcases le_total v (r.1.b : ℝ) with hb | hb
    · exact ⟨r, List.mem_cons_self, by rw [hc.1.1]; exact ⟨hv,hb⟩⟩
    obtain ⟨s,hs,hs'⟩ := ih hc.2 hb
    exact ⟨s, List.mem_cons_of_mem _ hs, hs'⟩

theorem contained_encloses {B C : KernelBox} {x y : ℝ} (hc : contained B C = true)
    (h : B.Encloses x y) : C.Encloses x y := by
  unfold contained at hc
  obtain ⟨hl,hh,hl',hh'⟩ := of_decide_eq_true hc
  exact ⟨⟨(Rat.cast_le.mpr hl).trans h.1.1, h.1.2.trans (Rat.cast_le.mpr hh)⟩,
    ⟨(Rat.cast_le.mpr hl').trans h.2.1, h.2.2.trans (Rat.cast_le.mpr hh')⟩⟩

end Grothe.LowerAnalytic.HalfTilt.SliceParam
