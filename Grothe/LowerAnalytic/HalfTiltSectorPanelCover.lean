import Grothe.LowerAnalytic.HalfTiltSectorPanelGenerator

/-!
# Coverage of the two panel ranges

A slab may be skipped if its amplitude is insufficient. Every accepted
slab starts at or before the previous endpoint, and the final one
includes 10. Thus both ranges are closed at the join and the endpoints.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel

open Set

private def covers (x S : ℚ) : List (Slab × ℚ) → Bool
  | [] => false
  | (B,_) :: rest =>
    if B.S < S then covers x S rest
    else decide (B.lo ≤ x ∧ 0 ≤ B.lo ∧ B.hi ≤ 10 ∧ 1/125 ≤ B.δ) &&
      (decide (10 ≤ B.hi) || covers B.hi S rest)

private theorem covers_sound {x S : ℚ} {L : List (Slab × ℚ)} {w s : ℝ}
    (h : covers x S L = true) (hw : (x : ℝ) ≤ w) (hw' : w ≤ 10)
    (hs : 0 ≤ s) (hs' : s ≤ S) :
    ∃ r ∈ L, 0 ≤ (r.1.lo : ℝ) ∧ (r.1.hi : ℝ) ≤ 10 ∧ 1/125 ≤ (r.1.δ : ℝ) ∧
      w ∈ Icc (r.1.lo : ℝ) r.1.hi ∧ s^2 ≤ (r.1.S : ℝ)^2 := by
  induction L generalizing x with
  | nil => simp [covers] at h
  | cons r rs ih =>
    obtain ⟨B,ratio⟩ := r
    rw [covers] at h
    split at h
    · obtain ⟨t,ht,ht'⟩ := ih h hw
      exact ⟨t,List.mem_cons_of_mem _ ht,ht'⟩
    · next hS =>
      simp only [Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at h
      obtain ⟨⟨hl,hl',hh,hδ⟩,hend⟩ := h
      rcases le_or_gt w (B.hi : ℝ) with hb | hb
      · have ht := hs'.trans (Rat.cast_le.mpr (not_lt.mp hS))
        refine ⟨(B,ratio),List.mem_cons_self,?_,?_,?_,?_,pow_le_pow_left₀ hs ht _⟩
        · exact_mod_cast hl'
        · exact_mod_cast hh
        · have hd := (Rat.cast_le (K := ℝ)).mpr hδ
          push_cast at hd
          exact hd
        · exact ⟨(Rat.cast_le.mpr hl).trans hw,hb⟩
      · have hn : ¬ (10 : ℚ) ≤ B.hi := by
          exact not_le.mpr (by exact_mod_cast hb.trans_le hw')
        obtain ⟨t,ht,ht'⟩ := ih (hend.resolve_left hn) hb.le
        exact ⟨t,List.mem_cons_of_mem _ ht,ht'⟩

set_option maxHeartbeats 4000000 in
private theorem small : covers 0 0.05 slabs = true := by decide +kernel

set_option maxHeartbeats 4000000 in
private theorem exterior : covers 2.6 4.8 slabs = true := by decide +kernel

theorem slabs_cover {w s : ℝ} (hw : w ∈ Icc (0 : ℝ) 10) (hs : s ∈ Icc (0 : ℝ) 4.8)
    (h : s ≤ 0.05 ∨ 2.6 ≤ w) :
    ∃ r ∈ slabs, 0 ≤ (r.1.lo : ℝ) ∧ (r.1.hi : ℝ) ≤ 10 ∧ 1/125 ≤ (r.1.δ : ℝ) ∧
      w ∈ Icc (r.1.lo : ℝ) r.1.hi ∧ s^2 ≤ (r.1.S : ℝ)^2 := by
  rcases h with h | h
  · exact covers_sound small (by simpa only [Rat.cast_zero] using hw.1) hw.2 hs.1
      (by norm_num; norm_num at h; exact h)
  · exact covers_sound exterior (by norm_num; norm_num at h; exact h) hw.2 hs.1
      (by have hh := hs.2; norm_num at hh ⊢; exact hh)

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel
