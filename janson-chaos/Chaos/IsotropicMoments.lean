import Chaos.VectorMoments
import Chaos.Core.MomentIsotropic

/-!
# Isotropic Gaussian comparisons for vectors and complex Wick polynomials

For a fixed total second moment, the isotropic reference has equal variance
in each coordinate. In two dimensions its unit-energy version is a standard
complex Gaussian, with real and imaginary parts of variance one half.

Agent-ID: codex-4db8 · #1216
-/

open MeasureTheory MvPolynomial
namespace Chaos

open Chaos.Core Chaos.Core.Moments

variable {m n d : ℕ} {p : ℝ}

private lemma combine_gaps {A B C : Prop} {p x y z : ℝ}
    (h : 0 ≤ (p - 2) * (x - y) ∧ (A → B → C → 0 < (p - 2) * (x - y)))
    (hk : 0 ≤ (p - 2) * (y - z)) :
    0 ≤ (p - 2) * (x - z) ∧ (A → B → C → 0 < (p - 2) * (x - z)) := by
  rw [show x - z = (x - y) + (y - z) by ring, mul_add]
  exact ⟨add_nonneg h.1 hk, fun a b c ↦ add_pos_of_pos_of_nonneg (h.2 a b c) hk⟩

/-- Compare the norm of a vector of real chaoses of the same order with an
isotropic Gaussian of equal total second moment. The Gaussian moment is an
upper bound for `1 ≤ p < 2` and a lower bound for `2 < p`. -/
theorem vector_moment_isotropic {F : Fin m → MvPolynomial (Fin n) ℝ}
    (hm : 0 < m) (hd : 0 < d) (hF : ∀ i, IsRealChaos d (F i)) (hp : 1 ≤ p) :
    let gap := (p - 2) * ((∫ x, (√(∑ i, eval x (F i) ^ 2)) ^ p ∂gaussianMeasure n) -
      (√((∫ x, ∑ i, eval x (F i) ^ 2 ∂gaussianMeasure n) / m)) ^ p *
        ∫ a, (√(∑ i, a i ^ 2)) ^ p ∂gaussianMeasure m)
    0 ≤ gap ∧ (1 < d → p ≠ 2 → (∃ i, F i ≠ 0) → 0 < gap) := by
  have he : (∑ i, gaussE n (F i ^ 2)) =
      ∫ x, ∑ i, eval x (F i) ^ 2 ∂gaussianMeasure n := by
    rw [← map_sum, gaussE_apply]
    simp only [map_sum, map_pow, gaussianMeasure, stdGaussian]
  have hv (a : Fin m → ℝ) : varianceForm F a =
      ∫ x, (∑ i, a i * eval x (F i)) ^ 2 ∂gaussianMeasure n := by
    simp only [varianceForm, gaussE_apply, linearCombination, map_pow, map_sum,
      map_mul, eval_C, gaussianMeasure, stdGaussian]
  have hi := isotropic_moment hm F hp
  simp_rw [he, hv] at hi
  exact combine_gaps (vector_moment_compare hd hF hp) hi

private lemma norm_standard_complex (z : Fin 2 → ℝ) :
    ‖stdComplexCoord 1 0 z‖ = √(z 0 ^ 2 + z 1 ^ 2) / √2 := by
  rw [Complex.norm_eq_sqrt_sq_add_sq]
  change √((z 0 / √2) ^ 2 + (z 1 / √2) ^ 2) = _
  rw [div_pow, div_pow, Real.sq_sqrt zero_le_two, ← add_div, Real.sqrt_div' _ zero_le_two]

private lemma pair_reference (e p : ℝ) :
    (√(e / 2)) ^ p * (∫ z, (√(z 0 ^ 2 + z 1 ^ 2)) ^ p ∂gaussianMeasure 2) =
      (√e) ^ p * ∫ z, ‖stdComplexCoord 1 0 z‖ ^ p ∂gaussianMeasure 2 := by
  rw [← integral_const_mul, ← integral_const_mul]
  refine integral_congr_ae (Filter.Eventually.of_forall fun z ↦ ?_)
  dsimp only
  rw [← Real.mul_rpow (Real.sqrt_nonneg _) (Real.sqrt_nonneg _),
    ← Real.mul_rpow (Real.sqrt_nonneg _) (norm_nonneg _), norm_standard_complex,
    Real.sqrt_div' e zero_le_two, div_mul_eq_mul_div, mul_div_assoc]

/-- Two components may share all Gaussian inputs. Their reference is a standard
complex Gaussian rescaled to match their combined second moment. -/
theorem pair_moment_compare {F G : MvPolynomial (Fin n) ℝ}
    (hd : 0 < d) (hF : IsRealChaos d F) (hG : IsRealChaos d G) (hp : 1 ≤ p) :
    let energy := ∫ x, eval x F ^ 2 + eval x G ^ 2 ∂gaussianMeasure n
    let gap := (p - 2) * ((∫ x, (√(eval x F ^ 2 + eval x G ^ 2)) ^ p ∂gaussianMeasure n) -
      (√energy) ^ p * ∫ z, ‖stdComplexCoord 1 0 z‖ ^ p ∂gaussianMeasure 2)
    0 ≤ gap ∧ (1 < d → p ≠ 2 → 0 < energy → 0 < gap) := by
  have hf (i : Fin 2) : IsRealChaos d (![F, G] i) := by
    fin_cases i
    · exact hF
    · exact hG
  have h := vector_moment_isotropic (by decide : 0 < 2) hd hf hp
  simp only [Fin.sum_univ_two, Matrix.cons_val_zero, Matrix.cons_val_one, Nat.cast_ofNat,
    pair_reference] at h
  refine ⟨h.1, fun hd' hp' hv ↦ h.2 hd' hp' ?_⟩
  by_contra! hz
  have hzF : F = 0 := hz 0
  have hzG : G = 0 := hz 1
  simp [hzF, hzG] at hv

/-- Every mixed complex Wick bidegree of positive total order satisfies
the modulus comparison. Strictness refers to the resulting Wick polynomial. -/
theorem complexWick_moment_compare {k l : ℕ} (hd : 0 < k + l)
    (c : (Fin k → Fin n) → (Fin l → Fin n) → ℂ) (hp : 1 ≤ p) :
    let energy := ∫ x, ‖complexWick c x‖ ^ 2 ∂gaussianMeasure (n + n)
    let gap := (p - 2) * ((∫ x, ‖complexWick c x‖ ^ p ∂gaussianMeasure (n + n)) -
      (√energy) ^ p * ∫ z, ‖stdComplexCoord 1 0 z‖ ^ p ∂gaussianMeasure 2)
    0 ≤ gap ∧ (1 < k + l → p ≠ 2 → 0 < energy → 0 < gap) := by
  simp only [complexWick, norm_evalPair_sq]
  simp only [norm_evalPair]
  exact pair_moment_compare hd (complexWickPolynomial_mem c).1 (complexWickPolynomial_mem c).2 hp

end Chaos
