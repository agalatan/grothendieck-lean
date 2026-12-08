import Grothe.LowerAnalytic.HalfTiltSectors

/-!
# Second moment and pointwise control of a six-fibre expansion

The integrated Gram matrix is the identity. At a fixed point the squared
norm of the vector of basis values is a cubic in the squared radius.
These two facts give the exact total energy and a bound on the exterior.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Real
open scoped ComplexConjugate

noncomputable section

/-- Linear combination of the six orthonormal fibre functions. -/
def expansion (c : Fin 6 → ℂ) (z : ℂ) : ℂ := ∑ j, c j * fibreB j z

private theorem expansion_memLp (c : Fin 6 → ℂ) : MemLp (expansion c) 2 gaussC :=
  memLp_finsetSum Finset.univ (fun j _ ↦ (memLp_fibreB j).const_mul (c j))

theorem expansion_int (c : Fin 6 → ℂ) : Integrable (expansion c) gaussC :=
  (expansion_memLp c).integrable one_le_two

theorem expansion_sq_int (c : Fin 6 → ℂ) :
    Integrable (fun z ↦ ‖expansion c z‖ ^ 2) gaussC :=
  (memLp_two_iff_integrable_sq_norm (expansion_memLp c).aestronglyMeasurable).mp
    (expansion_memLp c)

private def pair (c : Fin 6 → ℂ) (i j : Fin 6) (z : ℂ) : ℂ :=
  (conj (c i) * c j) * (conj (fibreB i z) * fibreB j z)

private theorem pair_int (c : Fin 6 → ℂ) (i j : Fin 6) : Integrable (pair c i j) gaussC := by
  have hi : MemLp (fun z ↦ conj (fibreB i z)) 2 gaussC :=
    (memLp_fibreB i).of_le (Complex.continuous_conj.comp (continuous_fibreB i)).aestronglyMeasurable
      (Filter.Eventually.of_forall fun z ↦ by simp)
  exact (hi.integrable_mul (memLp_fibreB j)).const_mul _

private theorem pair_sum (c : Fin 6 → ℂ) (z : ℂ) :
    ((‖expansion c z‖ ^ 2 : ℝ) : ℂ) = ∑ i, ∑ j, pair c i j z := by
  rw [← Complex.normSq_eq_norm_sq, ← Complex.mul_conj, mul_comm, expansion,
    map_sum, Finset.sum_mul]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun j _ ↦ ?_
  rw [map_mul, pair]
  ring

private theorem pair_integral (c : Fin 6 → ℂ) (i j : Fin 6) :
    (∫ z, pair c i j z ∂gaussC) = if i = j then ((‖c i‖ ^ 2 : ℝ) : ℂ) else 0 := by
  unfold pair
  rw [integral_const_mul]
  change conj (c i) * c j * fibreGram i j = _
  rw [fibreGram_eq]
  by_cases h : i = j
  · subst j
    rw [ite_eq_left rfl, ite_eq_left rfl, mul_one, mul_comm, Complex.mul_conj,
      Complex.normSq_eq_norm_sq]
  · rw [ite_eq_right h, ite_eq_right h, mul_zero]

/-- The integrated squared norm is exactly the sum of the coefficient energies. -/
theorem expansion_sq (c : Fin 6 → ℂ) :
    (∫ z, ‖expansion c z‖ ^ 2 ∂gaussC) = ∑ j, ‖c j‖ ^ 2 := by
  apply Complex.ofReal_injective
  rw [← integral_ofReal' (fun z ↦ ‖expansion c z‖ ^ 2), Complex.ofReal_sum]
  simp_rw [pair_sum]
  rw [integral_finsetSum _ (fun i _ ↦ integrable_finsetSum _ (fun j _ ↦ pair_int c i j))]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  rw [integral_finsetSum _ (fun j _ ↦ pair_int c i j)]
  simp only [pair_integral, Finset.sum_ite_eq, Finset.mem_univ, ite_true]

private theorem fibre_trace (z : ℂ) :
    (∑ j, ‖fibreB j z‖ ^ 2) = Complex.normSq z ^ 3 -
      (Complex.normSq z + 1) * (Complex.normSq z ^ 2 - 4) / 2 := by
  have hs : (√2 : ℝ) ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  rw [Fin.sum_univ_six]
  change ‖(1 : ℂ)‖ ^ 2 + ‖fB1 z‖ ^ 2 + ‖fB2 z‖ ^ 2 + ‖z‖ ^ 2 +
    ‖fB4 z‖ ^ 2 + ‖conj z‖ ^ 2 = _
  rw [norm_one, norm_fB1_eq, sq_abs, norm_fB2_eq, div_pow, hs, Complex.norm_conj,
    fB4, norm_div, norm_mul, Complex.norm_real, Complex.norm_real, Real.norm_eq_abs,
    Real.norm_eq_abs, div_pow, mul_pow, sq_abs, sq_abs, hs, ← Complex.normSq_eq_norm_sq]
  ring

/-- Outside the given radius the pointwise Cauchy bound costs at most the cubic
power of the squared radius times the total energy. -/
theorem expansion_tail (c : Fin 6 → ℂ) {z : ℂ} (ht : 10 ≤ Complex.normSq z) :
    ‖expansion c z‖ ^ 2 ≤ (∑ j, ‖c j‖ ^ 2) * Complex.normSq z ^ 3 := by
  have h : ‖expansion c z‖ ≤ ∑ j, ‖c j‖ * ‖fibreB j z‖ := by
    simpa only [expansion, norm_mul] using norm_sum_le Finset.univ (fun j ↦ c j * fibreB j z)
  refine (pow_le_pow_left₀ (norm_nonneg _) h 2).trans ?_
  refine (Finset.sum_mul_sq_le_sq_mul_sq Finset.univ (fun j ↦ ‖c j‖)
    (fun j ↦ ‖fibreB j z‖)).trans ?_
  refine mul_le_mul_of_nonneg_left ?_ (Finset.sum_nonneg fun _ _ ↦ sq_nonneg _)
  rw [fibre_trace]
  exact sub_le_self _ (div_nonneg (mul_nonneg (by linarith only [ht])
    (by nlinarith only [ht])) (by norm_num))

end

end Grothe.LowerAnalytic.HalfTilt
