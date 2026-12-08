import Chaos.Core.PairNorm
import Chaos.NearGauss.Signed

/-!
# Complex Wick quadratics

The two real coordinates of a standard complex Gaussian are divided by √2.
The factor 1/2 is applied to their product. The coefficients need no symmetry.
-/

open MeasureTheory MvPolynomial
open scoped ComplexConjugate

noncomputable section

namespace Chaos.Core

variable {n : ℕ}

/-- The centered sesquilinear form ∑ cᵢⱼ (Zᵢ conj Zⱼ − δᵢⱼ) in standard complex Gaussians. -/
def complexWick11 (c : Fin n → Fin n → ℂ) (x : Fin (n + n) → ℝ) : ℂ :=
  ∑ i, ∑ j, c i j * (evalCPoly x (zTwo n i) * conj (evalCPoly x (zTwo n j)) / 2 -
    if i = j then 1 else 0)

private def wickTerm (i j : Fin n) : CPoly (Fin (n + n)) :=
  cSub (cMul (zTwo n i) (zbarTwo n j)) (cConst (if i = j then 2 else 0))

private lemma wickTerm_chaos (i j : Fin n) :
    WienerChaos 2 (wickTerm i j).1 ∧ WienerChaos 2 (wickTerm i j).2 := by
  have hd := totalDegree_cSub (totalDegree_cMul (totalDegree_zTwo n i)
    (totalDegree_zbarTwo n j)) (W := cConst (if i = j then 2 else 0)) (by simp [cConst])
  have he : ouLC (wickTerm i j) = cScale (-2) (wickTerm i j) := by
    unfold wickTerm
    rw [ouLC_sub, ouLC_const, ouLC_mul, ouLC_zTwo, ouLC_zbarTwo, gamC_zTwo_zbarTwo]
    apply Prod.ext <;> simp only [cSub, cAdd, cZero, cMul, cScale, map_neg, map_ofNat,
      map_one] <;> ring
  exact ⟨⟨hd.1, by simpa [ouLC, cScale, map_ofNat] using congrArg Prod.fst he⟩,
    ⟨hd.2, by simpa [ouLC, cScale, map_ofNat] using congrArg Prod.snd he⟩⟩

private lemma wick_repr (c : Fin n → Fin n → ℂ) :
    ∃ a b : MvPolynomial (Fin (n + n)) ℝ, WienerChaos 2 a ∧ WienerChaos 2 b ∧
      ∀ x, complexWick11 c x = ⟨eval x a, eval x b⟩ := by
  let P := fun i j ↦ cMulC (c i j / 2) (wickTerm i j)
  refine ⟨∑ i, ∑ j, (P i j).1, ∑ i, ∑ j, (P i j).2, ?_, ?_, ?_⟩
  · refine WienerChaos.finset_sum _ fun i _ ↦ WienerChaos.finset_sum _ fun j _ ↦ ?_
    obtain ⟨ha, hb⟩ := wickTerm_chaos i j
    exact (ha.const_mul _).sub (hb.const_mul _)
  · refine WienerChaos.finset_sum _ fun i _ ↦ WienerChaos.finset_sum _ fun j _ ↦ ?_
    obtain ⟨ha, hb⟩ := wickTerm_chaos i j
    exact (hb.const_mul _).add (ha.const_mul _)
  · intro x
    have hc (j : Fin n) : evalCPoly x (zbarTwo n j) = conj (evalCPoly x (zTwo n j)) := by
      apply Complex.ext <;> simp [evalCPoly, zTwo, zbarTwo]
    have h : complexWick11 c x = ∑ i, ∑ j, evalCPoly x (P i j) := by
      unfold complexWick11
      refine Finset.sum_congr rfl fun i _ ↦ Finset.sum_congr rfl fun j _ ↦ ?_
      unfold P wickTerm
      rw [evalCPoly_mulC, evalCPoly_sub, evalCPoly_mul, evalCPoly_const, hc]
      split_ifs <;> push_cast <;> ring
    rw [h]
    apply Complex.ext <;> simp [evalCPoly]

/-- Sharp comparison on complex bidegree (1,1), including zero. -/
theorem complex_wick11_l1_le (c : Fin n → Fin n → ℂ) :
    (∫ x, ‖complexWick11 c x‖ ∂stdGaussian (n + n)) ≤
      √Real.pi / 2 * √(∫ x, ‖complexWick11 c x‖ ^ 2 ∂stdGaussian (n + n)) := by
  obtain ⟨a, b, ha, hb, h⟩ := wick_repr c
  obtain ⟨h₁, h₂, _⟩ := pair_norm_integrals rfl h
  rw [h₁, h₂]
  exact ha.pair_l1_le_quadratic hb

/-- Strict comparison on complex bidegree (1,1) for positive second moment. -/
theorem complex_wick11_l1_lt (c : Fin n → Fin n → ℂ)
    (hv : 0 < ∫ x, ‖complexWick11 c x‖ ^ 2 ∂stdGaussian (n + n)) :
    (∫ x, ‖complexWick11 c x‖ ∂stdGaussian (n + n)) <
      √Real.pi / 2 * √(∫ x, ‖complexWick11 c x‖ ^ 2 ∂stdGaussian (n + n)) := by
  obtain ⟨a, b, ha, hb, h⟩ := wick_repr c
  obtain ⟨h₁, h₂, _⟩ := pair_norm_integrals rfl h
  rw [h₁, h₂]
  exact ha.pair_l1_lt_quadratic hb (h₂ ▸ hv)

end Chaos.Core
