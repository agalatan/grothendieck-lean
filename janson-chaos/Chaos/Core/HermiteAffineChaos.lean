import Chaos.Core.HermiteAffine
import Chaos.Core.VectorStrict

/-! # Comparison for a chaos expansion with an affine zero

In a basis aligned with a specified Gaussian direction, active Hermite
orders have complementary chaos orders, so their coefficients are orthogonal.

Agent-ID: codex-8dc2 · #1062
-/

open MeasureTheory ProbabilityTheory Chaos.GaussianHilbertCompat MvPolynomial

namespace Chaos.Core.Hermite

variable {ι : Type*} {m d : ℕ}

private lemma orthogonal (n : ι → ℕ) (hin : Function.Injective n) (hd : ∀ i, n i ≤ d)
    (P : ι → MvPolynomial (Fin m) ℝ) (hp : ∀ i, WienerChaos (d - n i) (P i))
    (i j : ι) (hij : i ≠ j) :
    (∫ y, eval y (P i) * eval y (P j) ∂stdGaussian m) = 0 := by
  have hn : d - n i ≠ d - n j := by
    have := hin.ne hij
    have := hd i
    have := hd j
    omega
  have he (k : ι) : ouL (P k) = C (-((d - n k : ℕ) : ℝ)) * P k := by
    rw [(hp k).eig, map_neg, map_natCast, neg_mul]
  have hne : -((d - n i : ℕ) : ℝ) ≠ -((d - n j : ℕ) : ℝ) := by simpa using hn
  have h := (gaussE_isGaussianExpectation m).ortho_eigen hne (he i) (he j)
  simpa only [gaussE_apply, map_mul] using h

/-- In coordinates adapted to the affine zero, every nonzero chaos of order at
least two satisfies strict Gaussian comparison. List only the active orders. -/
theorem affine_chaos_lt [Fintype ι] [Nonempty ι] (hd : 2 ≤ d) (n : ι → ℕ)
    (hin : Function.Injective n) (hn : ∀ i, n i ≤ d)
    (P : ι → MvPolynomial (Fin m) ℝ) (hp : ∀ i, WienerChaos (d - n i) (P i))
    (hv : ∀ i, 0 < gaussE m (P i ^ 2))
    (a : ℝ) (ha : ∀ᵐ y ∂stdGaussian m, ∑ i, hermiteEval (n i) a * eval y (P i) = 0) :
    (∫ x, ∫ y, |∑ i, hermiteEval (n i) x * eval y (P i)| ∂stdGaussian m ∂gaussianReal 0 1) <
      √(2 / Real.pi) * √(∫ x, ∫ y, (∑ i, hermiteEval (n i) x * eval y (P i)) ^ 2
        ∂stdGaussian m ∂gaussianReal 0 1) := by
  let Q (i : ι) (y : Fin m → ℝ) := eval y (P i)
  have hq (i : ι) : MemLp (Q i) 2 (stdGaussian m) := memLp_eval _
  have ho := orthogonal n hin hn P hp
  have hv' (i : ι) : 0 < ∫ y, Q i y ^ 2 ∂stdGaussian m := by
    simpa only [Q, gaussE_apply, map_pow] using hv i
  by_cases h : ∃ i, n i ≠ 1
  · apply lt_of_pow_lt_pow_left₀ 2 (by positivity)
    rw [mul_pow, Real.sq_sqrt (by positivity), Real.sq_sqrt
      (integral_nonneg fun _ ↦ integral_nonneg fun _ ↦ sq_nonneg _)]
    exact affine_sq_lt n Q hq ho hv' a ha h
  push Not at h
  obtain ⟨i⟩ := ‹Nonempty ι›
  have hs : ∀ j, j = i := fun j ↦ hin ((h j).trans (h i).symm)
  have he (x : ℝ) (y : Fin m → ℝ) :
      ∑ j, hermiteEval (n j) x * eval y (P j) = x * eval y (P i) := by
    rw [Finset.sum_eq_single i, h i]
    · simp [hermiteEval]
    · exact fun j _ hji ↦ (hji (hs j)).elim
    · simp
  have hp1 : WienerChaos (d-1) (P i) := by simpa only [h i] using hp i
  have hlt : (∫ y, |eval y (P i)| ∂stdGaussian m) < √(gaussE m (P i ^ 2)) := by
    simpa [Real.sqrt_sq_eq_abs] using vector_l1_lt_l2 (fun _ : Fin 1 ↦ P i) (fun _ ↦ hp1) (by omega)
      (by simpa using hv i)
  have h2 : (∫ x : ℝ, x ^ 2 ∂gaussianReal 0 1) = 1 := by
    simpa [hermiteEval, sq] using hermiteEval_inner_gaussianReal 1 1
  simp_rw [he, abs_mul, mul_pow, integral_const_mul, integral_mul_const, abs_normal, h2, one_mul]
  apply mul_lt_mul_of_pos_left _ (by positivity)
  simpa only [gaussE_apply, map_pow] using hlt

end Chaos.Core.Hermite
