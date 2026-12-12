-- janson-chaos/Chaos/Core/Weighted.lean and Grothe/Janson/Weighted.lean
import Grothe.Janson.Gaussian

/-!
# Weighted Ornstein–Uhlenbeck eigenfunctions

Copied from `janson-chaos/Chaos/Core/Weighted.lean` (namespace `Chaos.Core` renamed
`Grothe.Janson`) so that the main proof uses no separate package; the package `janson-chaos/`
stays the reference for the article.

Giving each Gaussian coordinate a positive integer weight allows independent
linear noise and an ordinary chaos to have the same eigenvalue. The weights
multiply both the coordinate generators and the squared partial derivatives.

Agent-ID: codex-0ee5 · #1377
-/

open MvPolynomial

namespace Grothe.Janson

noncomputable section

variable {n d : ℕ} {w : Fin n → ℕ} {F G : MvPolynomial (Fin n) ℝ}

/-- The negative of the weighted Gaussian generator. -/
def weightedNumber (w : Fin n → ℕ) (F : MvPolynomial (Fin n) ℝ) :=
  ∑ i, C (w i : ℝ) * (X i * pderiv i F - pderiv i (pderiv i F))

/-- The diagonal of the weighted carré du champ. -/
def weightedEnergy (w : Fin n → ℕ) (F : MvPolynomial (Fin n) ℝ) :=
  ∑ i, C (w i : ℝ) * (pderiv i F * pderiv i F)

/-- A polynomial of one weighted Hermite order. -/
structure WeightedChaos (w : Fin n → ℕ) (d : ℕ) (F : MvPolynomial (Fin n) ℝ) : Prop where
  pos : ∀ i, 0 < w i
  eig : weightedNumber w F = d * F

lemma WienerChaos.weighted (hF : WienerChaos d F) : WeightedChaos (fun _ ↦ 1) d F where
  pos _ := one_pos
  eig := by
    simpa only [weightedNumber, Nat.cast_one, map_one, one_mul, ouL_apply,
      ← Finset.sum_neg_distrib, neg_sub] using neg_eq_iff_eq_neg.mpr hF.eig

lemma WeightedChaos.const_mul (hF : WeightedChaos w d F) (a : ℝ) :
    WeightedChaos w d (C a * F) where
  pos := hF.pos
  eig := by
    rw [mul_left_comm (d : MvPolynomial (Fin n) ℝ) (C a), ← hF.eig]
    unfold weightedNumber
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ ↦ ?_
    rw [pderiv_C_mul, pderiv_C_mul]
    ring

lemma WeightedChaos.sub (hF : WeightedChaos w d F) (hG : WeightedChaos w d G) :
    WeightedChaos w d (F - G) where
  pos := hF.pos
  eig := by
    rw [mul_sub, ← hF.eig, ← hG.eig]
    unfold weightedNumber
    rw [← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun i _ ↦ ?_
    simp only [map_sub]
    ring

lemma WeightedChaos.add (hF : WeightedChaos w d F) (hG : WeightedChaos w d G) :
    WeightedChaos w d (F + G) := by
  simpa using hF.sub (hG.const_mul (-1))

/-- Gaussian integration by parts in each coordinate identifies the mean energy. -/
lemma WeightedChaos.energy_mean (hF : WeightedChaos w d F) (hv : gaussE n (F ^ 2) = 1) :
    gaussE n (weightedEnergy w F) = d := by
  calc
    _ = gaussE n (F * weightedNumber w F) := by
      rw [weightedEnergy, weightedNumber, Finset.mul_sum, map_sum, map_sum]
      refine Finset.sum_congr rfl fun i _ ↦ ?_
      have hi := (gaussE_isGaussianExpectation n).ibp i (F * pderiv i F)
      rw [mul_left_comm, pderiv_mul, map_add] at hi
      rw [mul_left_comm F, C_mul_apply, C_mul_apply, mul_sub, map_sub, hi, add_sub_cancel_right]
    _ = d := by
      rw [hF.eig, mul_left_comm F, ← sq, ← map_natCast (C : ℝ →+* MvPolynomial (Fin n) ℝ),
        C_mul_apply, hv, mul_one]
end

end Grothe.Janson
