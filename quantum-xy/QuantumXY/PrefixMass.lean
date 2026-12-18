import QuantumXY.CellEstimates

/-! A lexicographic grid prefix comprises complete rows and a partial row.
The mass outside the square belongs to the prefix exactly when the center does. -/
noncomputable section
namespace QuantumXY.Grid
open Gaussian MeasureTheory ProbabilityTheory Set Real

variable (K : ℕ)

/-- Points in the window whose bin strictly precedes `i`. -/
def before (i : Axis K) : Set ℝ := {x | x ∈ window K ∧ bin K (x / √2) < i}

theorem mem_before (i : Axis K) (x : ℝ) :
    x ∈ before K i ↔ x ∈ window K ∧ (x / √2 + K) * K < (i.val : ℝ) := by
  refine and_congr_right fun hx ↦ ?_
  obtain ⟨hl,hu⟩ := abs_le.mp (show |x / √2| ≤ K from hx)
  have ha : 0 ≤ (x / √2 + K) * K := mul_nonneg (by linarith) (by positivity)
  have hb : ⌊(x / √2 + K) * K⌋₊ ≤ 2*K*K :=
    Nat.floor_le_of_le (by push_cast; nlinarith)
  change min ⌊(x / √2 + K) * K⌋₊ (2*K*K) < i.val ↔ _
  rw [min_eq_left hb, Nat.floor_lt ha]

private lemma prefix_preimage (a : Cell K) :
    toC' ⁻¹' (encode K ⁻¹' {b | b.1 < a.1 ∨ (b.1 = a.1 ∧ b.2 < a.2)}) =
      (before K a.1 ×ˢ window K ∪ slice K a.1 ×ˢ before K a.2) ∪
      (if (center K).1 < a.1 ∨ ((center K).1 = a.1 ∧ (center K).2 < a.2)
       then (window K ×ˢ window K)ᶜ else ∅) := by
  ext p
  have hr : (toC' p).re = p.1 / √2 := by simp [toC']
  have hi : (toC' p).im = p.2 / √2 := by simp [toC']
  simp only [mem_preimage, mem_ofPred_eq, encode, hr, hi, max_le_iff, center]
  split_ifs <;> simp only [slice, before, window, mem_union, mem_prod, mem_ofPred_eq] <;> grind

/-- Gaussian mass of the cells strictly before `a` in row-major order. -/
theorem prefix_mass (a : Cell K) :
    (gaussC.map (encode K)).real {b | b.1 < a.1 ∨ (b.1 = a.1 ∧ b.2 < a.2)} =
      (gaussianReal 0 1).real (before K a.1) * (gaussianReal 0 1).real (window K) +
      (gaussianReal 0 1).real (slice K a.1) * (gaussianReal 0 1).real (before K a.2) +
      (if (center K).1 < a.1 ∨ ((center K).1 = a.1 ∧ (center K).2 < a.2)
       then 1 - (gaussianReal 0 1).real (window K) ^ 2 else 0) := by
  have hs := (Set.to_countable {b : Cell K | b.1 < a.1 ∨ (b.1 = a.1 ∧ b.2 < a.2)}).measurableSet
  rw [map_measureReal_apply (encode_meas K) hs, gaussC_eq_map_gauss2,
    map_measureReal_apply measurable_toC' (encode_meas K hs), prefix_preimage]
  have hw : MeasurableSet (window K) :=
    measurableSet_le (by fun_prop : Measurable (fun x : ℝ ↦ |x / √2|)) measurable_const
  have hb : MeasurableSet (before K a.1) :=
    hw.inter (((bin_meas K).comp (by fun_prop : Measurable (fun x : ℝ ↦ x / √2)))
      (Set.to_countable (Iio a.1)).measurableSet)
  have hd : Disjoint (before K a.1 ×ˢ window K) (slice K a.1 ×ˢ before K a.2) :=
    Set.disjoint_left.mpr fun _ h h' ↦ (ne_of_lt h.1.2) h'.1.2
  have ho : Disjoint (before K a.1 ×ˢ window K ∪ slice K a.1 ×ˢ before K a.2)
      (window K ×ˢ window K)ᶜ := by
    refine Set.disjoint_left.mpr ?_
    rintro p (h | h) hn
    · exact hn ⟨h.1.1,h.2⟩
    · exact hn ⟨h.1.1,h.2.1⟩
  unfold gauss2
  split
  · rw [measureReal_union ho (hw.prod hw).compl, probReal_compl_eq_one_sub (hw.prod hw),
      measureReal_union' hd (hb.prod hw), measureReal_prod_prod, measureReal_prod_prod,
      measureReal_prod_prod, sq]
  · rw [union_empty, measureReal_union' hd (hb.prod hw),
      measureReal_prod_prod, measureReal_prod_prod, add_zero]

end QuantumXY.Grid
