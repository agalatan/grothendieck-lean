import Chaos.Core.CubicRadial
import Chaos.Core.LinearMoment
import Chaos.Core.VectorStrict

/-!
# Sharp comparison for a Gaussian block of degree one

Partition the coordinates in any order. If the polynomial is linear in the first
block, its conditional absolute moment is the Gaussian constant times the Euclidean
norm of its coefficients. Strict Jensen applies whenever these coefficients belong
to a common positive chaos and their total second moment is positive.
-/

open MeasureTheory MvPolynomial ProbabilityTheory

namespace Chaos.Core

variable {l m n k : ℕ} {F : MvPolynomial (Fin l) ℝ}

private lemma integrate_blocks (e : Fin m ⊕ Fin n ≃ Fin l)
    (P : Fin m → MvPolynomial (Fin n) ℝ)
    (h : ∀ z, eval z F = ∑ i, z (e (.inl i)) * eval (fun j ↦ z (e (.inr j))) (P i))
    (g : ℝ → ℝ) (hi : Integrable (fun z ↦ g (eval z F)) (stdGaussian l)) :
    (∫ z, g (eval z F) ∂stdGaussian l) =
      ∫ y, ∫ x, g (∑ i, x i * eval y (P i)) ∂stdGaussian m ∂stdGaussian n := by
  let E := (MeasurableEquiv.sumPiEquivProdPi (fun _ : Fin m ⊕ Fin n ↦ ℝ)).symm.trans
    (MeasurableEquiv.piCongrLeft (fun _ ↦ ℝ) e)
  have he : MeasurePreserving E ((stdGaussian m).prod (stdGaussian n)) (stdGaussian l) :=
    (measurePreserving_piCongrLeft (fun _ ↦ gaussianReal 0 1) e).comp
      (measurePreserving_sumPiEquivProdPi_symm (fun _ ↦ gaussianReal 0 1))
  have hiv : Integrable (fun z ↦ g (eval (E z) F)) ((stdGaussian m).prod (stdGaussian n)) :=
    (he.integrable_comp_emb E.measurableEmbedding).mpr hi
  rw [← he.integral_comp' (fun z ↦ g (eval z F)), integral_prod_symm _ hiv]
  refine integral_congr_ae (Filter.Eventually.of_forall fun y ↦
    integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_))
  simp only [h, E, MeasurableEquiv.trans_apply,
    MeasurableEquiv.piCongrLeft_apply_apply]
  rfl

/-- Exact first absolute and second moments for any polynomial linear in a Gaussian block. -/
theorem linear_block_moments (e : Fin m ⊕ Fin n ≃ Fin l)
    (P : Fin m → MvPolynomial (Fin n) ℝ)
    (h : ∀ z, eval z F = ∑ i, z (e (.inl i)) * eval (fun j ↦ z (e (.inr j))) (P i)) :
    (∫ z, |eval z F| ∂stdGaussian l) =
      √(2 / Real.pi) * ∫ y, √(∑ i, eval y (P i) ^ 2) ∂stdGaussian n ∧
    gaussE l (F ^ 2) = gaussE n (∑ i, P i ^ 2) := by
  constructor
  · rw [integrate_blocks e P h abs (integrable_eval F).abs, ← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun y ↦ ?_)
    exact (linear_form_moments (fun i ↦ eval y (P i))).1
  · have hi : Integrable (fun z ↦ eval z F ^ 2) (stdGaussian l) := by
      exact (integrable_eval (F ^ 2)).congr (Filter.Eventually.of_forall fun z ↦ map_pow (eval z) F 2)
    rw [gaussE_apply, gaussE_apply]
    simp only [map_pow, map_sum]
    rw [integrate_blocks e P h (fun t ↦ t ^ 2) hi]
    refine integral_congr_ae (Filter.Eventually.of_forall fun y ↦ ?_)
    exact (linear_form_moments (fun i ↦ eval y (P i))).2

/-- The strict comparison in every order `k+1 ≥ 2` for one linear block.
For a multilinear chaos it suffices that every term meets the block exactly once. -/
theorem l1_lt_of_linear_block (e : Fin m ⊕ Fin n ≃ Fin l)
    (P : Fin m → MvPolynomial (Fin n) ℝ) (hp : ∀ i, WienerChaos k (P i)) (hk : 0 < k)
    (h : ∀ z, eval z F = ∑ i, z (e (.inl i)) * eval (fun j ↦ z (e (.inr j))) (P i))
    (hv : 0 < gaussE l (F ^ 2)) :
    (∫ z, |eval z F| ∂stdGaussian l) < √(2 / Real.pi) * √(gaussE l (F ^ 2)) := by
  obtain ⟨h₁, h₂⟩ := linear_block_moments e P h
  rw [h₁, h₂]
  exact mul_lt_mul_of_pos_left (vector_l1_lt_l2 P hp hk (h₂ ▸ hv)) (by positivity)

/-- The gap at unit variance is exactly half the squared distance of the conditional
standard deviation from one, in units of the Gaussian absolute moment. -/
theorem linear_block_deficit (e : Fin m ⊕ Fin n ≃ Fin l)
    (P : Fin m → MvPolynomial (Fin n) ℝ)
    (h : ∀ z, eval z F = ∑ i, z (e (.inl i)) * eval (fun j ↦ z (e (.inr j))) (P i))
    (hv : gaussE l (F ^ 2) = 1) :
    √(2 / Real.pi) - (∫ z, |eval z F| ∂stdGaussian l) =
      √(2 / Real.pi) / 2 * ∫ y, (√(∑ i, eval y (P i) ^ 2) - 1) ^ 2 ∂stdGaussian n := by
  obtain ⟨h₁, h₂⟩ := linear_block_moments e P h
  let S := ∑ i, P i ^ 2
  have he (y : Fin n → ℝ) : (√(∑ i, eval y (P i) ^ 2) - 1) ^ 2 =
      eval y S - 2 * √(∑ i, eval y (P i) ^ 2) + 1 := by
    rw [sub_sq, Real.sq_sqrt (Finset.sum_nonneg fun _ _ ↦ sq_nonneg _)]
    simp only [S, map_sum, map_pow, mul_one, one_pow]
  simp_rw [he]
  have hi := (integrable_vector_norm P).const_mul (2 : ℝ)
  have hs : Integrable (fun y ↦ eval y S - 2 * √(∑ i, eval y (P i) ^ 2)) (stdGaussian n) :=
    (integrable_eval S).sub hi
  rw [h₁, integral_add hs (integrable_const (1 : ℝ)),
    integral_sub (integrable_eval S) hi, integral_const_mul, integral_const,
    ← gaussE_apply, show gaussE n S = 1 from h₂.symm.trans hv]
  simp only [probReal_univ, smul_eq_mul, one_mul]
  ring

/-- A quantitative bound in the cubic radial range of the coefficient vector.
There is no restriction on the dimension of the independent linear block. -/
theorem l1_le_of_linear_block_radial (e : Fin m ⊕ Fin n ≃ Fin l)
    (P : Fin m → MvPolynomial (Fin n) ℝ) (hp : ∀ i, WienerChaos k (P i))
    (hr : CubicRadialRange n k)
    (h : ∀ z, eval z F = ∑ i, z (e (.inl i)) * eval (fun j ↦ z (e (.inr j))) (P i))
    (hv : 0 < gaussE l (F ^ 2)) :
    (∫ z, |eval z F| ∂stdGaussian l) ≤
      √(2 / Real.pi) * (79784 / 100000 * √(gaussE l (F ^ 2))) := by
  obtain ⟨h₁, h₂⟩ := linear_block_moments e P h
  rw [h₁, h₂]
  exact mul_le_mul_of_nonneg_left (l1_le_of_cubic_radial_family hp hr (h₂ ▸ hv)) (by positivity)

end Chaos.Core
