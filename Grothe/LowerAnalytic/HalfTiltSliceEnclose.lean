import Grothe.LowerAnalytic.HalfTiltSliceKernels
import Grothe.LowerAnalytic.HalfTiltSliceCheck

/-!
# From a signed table to enclosures of the actual integrals

The two estimates for each probe include both signs of the tail.
Only a lower bound is used for the density, whose omitted part is
nonnegative.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Real Set MeasureTheory

variable {P : SliceParam} {a b : ℚ} {v : ℝ} {H N : Heights → ℤ} {f : ℝ → ℝ}

private theorem truncated (h : P.Good) (ho : ordered 0 cuts = true)
    (hv : v ∈ Icc (a : ℝ) b) (hv0 : 0 ≤ v) (hc : P.Covers H f)
    (hi : IntegrableOn (fun y => f (h.radius v y)) (Ioi 0)) :
    (∫ y in Ioc 0 (P.edge v 50), f (h.radius v y)) ≤
      (cap (crossSections a b P.table) H : ℝ) := by
  have he := Majorizes.bound h hv hv0 (hc.majorizes ho le_rfl)
    (hi.mono_set Ioc_subset_Ioi_self)
  simpa only [cap, table, Rat.cast_div, Rat.cast_intCast, Rat.cast_pow, Rat.cast_ofNat] using he

private theorem split_slice {w : ℝ} {F : ℝ → ℝ} (hw : 0 ≤ w) (hi : IntegrableOn F (Ioi 0)) :
    (∫ y in Ioi 0, F y) = (∫ y in Ioc 0 w, F y) + ∫ y in Ioi w, F y := by
  have he := setIntegral_union Ioc_disjoint_Ioi_same measurableSet_Ioi
    (hi.mono_set Ioc_subset_Ioi_self) (hi.mono_set (Ioi_subset_Ioi hw))
  rwa [Ioc_union_Ioi_eq_Ioi hw] at he

theorem Good.density_cap (h : P.Good) (ho : ordered 0 cuts = true)
    (hv : v ∈ Icc (a : ℝ) b) (hv0 : 0 ≤ v) :
    ((-cap (crossSections a b P.table) Heights.negP : ℚ) : ℝ) ≤ h.density v := by
  have hi := h.density_integrable hv0
  have he := truncated h ho hv hv0 h.covers_density hi.neg
  rw [integral_neg] at he
  rw [Rat.cast_neg, density, split_slice (sqrt_nonneg (P.level 50 - v)) hi]
  apply le_add_of_le_of_nonneg (neg_le.mp he)
  exact integral_nonneg (fun y => h.density_nonneg (h.radius_nonneg hv0 y) 0)

private theorem band (h : P.Good) (ho : ordered 0 cuts = true)
    (hv : v ∈ Icc (a : ℝ) b) (hv0 : 0 ≤ v) (hv32 : v ≤ 32)
    (hn : P.Covers N (fun t => -f t)) (hp : P.Covers H f)
    (hf : Continuous (fun y => f (h.radius v y)))
    (hle : ∀ t : ℝ, 24 ≤ t → |f t| * (P.level t)^2 ≤ 3/4) :
    let zs := crossSections a b P.table
    π * ((∫ y in Ioi 0, f (h.radius v y)) / π) ∈
      Icc ((-cap zs N - 0.000004 : ℚ) : ℝ) ((cap zs H + 0.000004 : ℚ) : ℝ) := by
  have hi := h.integrable (f := f) hv0 hf hle
  have lo := truncated h ho hv hv0 hn hi.neg
  have up := truncated h ho hv hv0 hp hi
  rw [integral_neg] at lo
  have tail := abs_le.mp (h.remainder (f := f) hv0 (h.edge_large hv32) hf hle).2
  dsimp only
  rw [mul_div_cancel₀ _ pi_ne_zero, split_slice (show 0 ≤ P.edge v 50 from sqrt_nonneg _) hi,
    Rat.cast_sub, Rat.cast_neg, Rat.cast_add, Rat.cast_ofScientific]
  exact ⟨by linarith only [lo, tail.1], add_le_add up tail.2⟩

theorem Good.box_bound (h : P.Good) (ho : ordered 0 cuts = true)
    (hv : v ∈ Icc (a : ℝ) b) (hv0 : 0 ≤ v) (hv32 : v ≤ 32)
    {u : ℚ} (hu : (u : ℝ) ∈ Icc 0 0.098) {S : Heights → Signed}
    (hS : ∀ T, S (P.pack T) = signs (P.box u T)) :
    (bounds (crossSections a b P.table) S).Encloses (h.first v u) (h.second v u) := by
  obtain ⟨n₁,p₁,n₂,p₂⟩ := h.covers_signs hS
  have hc := (h.continuous_values hv0 u).2
  have he₁ := band (f := fun t => (P.values u t).first)
    (N := fun z => (S z).neg₁) (H := fun z => (S z).pos₁) h ho hv hv0 hv32 n₁ p₁ hc.1
    (fun _ ht => (h.values_large hu ht).2.2.1)
  have he₂ := band (f := fun t => (P.values u t).second)
    (N := fun z => (S z).neg₂) (H := fun z => (S z).pos₂) h ho hv hv0 hv32 n₂ p₂ hc.2
    (fun _ ht => (h.values_large hu ht).2.2.2)
  dsimp only [KernelBox.Encloses, bounds, first, second]
  exact ⟨he₁,he₂⟩

theorem Good.enclosed (h : P.Good) (ho : ordered 0 cuts = true)
    (hv : v ∈ Icc (a : ℝ) b) (hv0 : 0 ≤ v) (hv32 : v ≤ 32) :
    let zs := crossSections a b P.table
    (bounds zs Heights.left).Encloses (h.first v 0) (h.second v 0) ∧
    (bounds zs Heights.right).Encloses (h.first v 0.098) (h.second v 0.098) ∧
    ((-cap zs Heights.negP : ℚ) : ℝ) ≤ h.density v := by
  refine ⟨?_, ?_, h.density_cap ho hv hv0⟩
  · simpa only [Rat.cast_zero] using h.box_bound ho hv hv0 hv32
      (u := 0) (by norm_num [mem_Icc]) (S := Heights.left) (fun _ => rfl)
  · simpa only [Rat.cast_ofScientific] using h.box_bound ho hv hv0 hv32
      (u := 0.098) (by norm_num [mem_Icc]) (S := Heights.right) (fun _ => rfl)

end Grothe.LowerAnalytic.HalfTilt.SliceParam
