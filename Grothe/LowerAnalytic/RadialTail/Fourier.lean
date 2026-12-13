import Grothe.LowerAnalytic.RadialTail.Series
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.MeasureTheory.Constructions.BorelSpace.Complex
import Mathlib.MeasureTheory.Integral.Bochner.ContinuousLinearMap

/-!
# Angular mean of the reciprocal distance

For a uniform phase the monomials are orthonormal. Integrating the product
of the two power series leaves just its diagonal. The geometric bound
applies jointly to both summation indices.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail.Angle

open MeasureTheory
open scoped ComplexConjugate

def diagonal (x : ℝ) : ℝ := ∑' n : ℕ, (coef n * x^n)^2

variable {Ω : Type*} {Z : Ω → ℂ} {x : ℝ}

private def product (x : ℝ) (Z : Ω → ℂ) (p : ℕ × ℕ) (u : Ω) : ℂ :=
  term (x*Z u) p.1 * conj (term (x*Z u) p.2)

private lemma product_norm (hZ : ∀ u, ‖Z u‖ = 1) (x : ℝ) (p : ℕ × ℕ) (u : Ω) :
    ‖product x Z p u‖ = ‖term x p.1‖ * ‖term x p.2‖ := by
  simp only [product, norm_mul, Complex.norm_conj, norm_term, hZ, mul_one]

private lemma product_eq (hZ : ∀ u, ‖Z u‖ = 1) (hx : |x| < 1) (u : Ω) :
    (↑(‖1-(x:ℂ)*Z u‖⁻¹) : ℂ) = ∑' p, product x Z p u := by
  have hh : ‖(x:ℂ)*Z u‖ < 1 := by simpa [hZ] using hx
  have ha := summable_term hh
  have hb : Summable (fun n ↦ ‖conj (term (x*Z u) n)‖) := by
    simpa only [Complex.norm_conj] using ha
  rw [← square hh, ← Complex.normSq_eq_norm_sq, ← Complex.mul_conj, Complex.conj_tsum]
  exact tsum_mul_tsum_of_summable_norm ha hb

variable [MeasurableSpace Ω] {μ : Measure Ω}

private lemma product_mean
    (ho : ∀ i j : ℕ, (∫ u, Z u ^ i * conj (Z u ^ j) ∂μ) = if i = j then 1 else 0)
    (x : ℝ) (p : ℕ × ℕ) :
    (∫ u, product x Z p u ∂μ) = if p.1 = p.2 then (↑((coef p.1 * x^p.1)^2) : ℂ) else 0 := by
  have he (u : Ω) : product x Z p u =
      ((coef p.1:ℂ)*x^p.1*(coef p.2*x^p.2)) * (Z u^p.1 * conj (Z u^p.2)) := by
    simp only [product, term, mul_pow, map_mul, map_pow, Complex.conj_ofReal]
    ring
  simp_rw [he, integral_const_mul, ho]
  split
  · rename_i h
    rw [h]
    push_cast
    ring
  · ring

private lemma diagonal_tsum (x : ℝ) :
    (∑' p : ℕ × ℕ, if p.1 = p.2 then (↑((coef p.1 * x^p.1)^2) : ℂ) else 0) = diagonal x := by
  have inj : Function.Injective (fun n : ℕ ↦ (n,n)) := fun _ _ h ↦ congrArg Prod.fst h
  let f (p : ℕ × ℕ) := if p.1 = p.2 then (↑((coef p.1 * x^p.1)^2) : ℂ) else 0
  have hs : Function.support f ⊆ Set.range (fun n : ℕ ↦ (n,n)) := by
    rintro ⟨i,j⟩ hij
    by_cases h : i = j
    · exact ⟨i, by simp [h]⟩
    exact False.elim (hij (by simp [f,h]))
  change (∑' p, f p) = _
  rw [← inj.tsum_eq hs, diagonal, Complex.ofReal_tsum]
  simp [f]

theorem reciprocal_mean [IsProbabilityMeasure μ] (hZ : ∀ u, ‖Z u‖ = 1) (hm : Measurable Z)
    (ho : ∀ i j : ℕ, (∫ u, Z u ^ i * conj (Z u ^ j) ∂μ) = if i = j then 1 else 0)
    (hx : |x| < 1) :
    (∫ u, ‖1-(x:ℂ)*Z u‖⁻¹ ∂μ) = diagonal x := by
  have h : Summable fun n ↦ ‖term x n‖ := summable_term (by simpa using hx)
  have hi (p : ℕ × ℕ) : Integrable (product x Z p) μ := by
    refine (integrable_const (‖term x p.1‖ * ‖term x p.2‖)).mono' ?_ ?_
    · unfold product term
      fun_prop
    exact Filter.Eventually.of_forall fun u ↦ (product_norm hZ x p u).le
  have hs : Summable (fun p ↦ ∫ u, ‖product x Z p u‖ ∂μ) := by
    simp_rw [product_norm hZ]
    simpa using h.mul_of_nonneg h (fun n ↦ norm_nonneg _) (fun n ↦ norm_nonneg _)
  apply Complex.ofReal_injective
  rw [← integral_complex_ofReal]
  simp_rw [product_eq hZ hx, ← integral_tsum_of_summable_integral_norm hi hs,
    product_mean ho, diagonal_tsum]


open Finset

def truncation (N : ℕ) (x : ℝ) : ℝ := (1-x) * ∑ n ∈ range N, (coef n * x^n)^2

/-- After multiplication by 1-x the geometric remainder is bounded even at x=1. -/
theorem truncation_bounds (N : ℕ) (hx : 0 ≤ x) (hu : x ≤ 1) :
    truncation N x ≤ (1-x)*diagonal x ∧
    (1-x)*diagonal x ≤ truncation N x + (coef N * x^N)^2/(1+x) := by
  rcases hu.eq_or_lt with he | h
  · subst x
    simp only [truncation, sub_self, zero_mul, zero_add]
    exact ⟨le_rfl, by positivity⟩
  have hh : x^2 < 1 := by nlinarith
  have hs := summable_geometric_of_lt_one (sq_nonneg x) hh
  have ht : Summable (fun n : ℕ ↦ (coef n * x^n)^2) := by
    refine Summable.of_nonneg_of_le (fun n ↦ sq_nonneg _) (fun n ↦ ?_) hs
    rw [← pow_mul, mul_comm 2, pow_mul]
    exact pow_le_pow_left₀ (mul_nonneg (coef_nonneg n) (by positivity))
      (mul_le_of_le_one_left (by positivity) (coef_anti (Nat.zero_le n))) 2
  have hd : (∑' n : ℕ, (coef (n+N) * x^(n+N))^2) ≤ (coef N * x^N)^2 * (1-x^2)⁻¹ := by
    rw [← tsum_geometric_of_lt_one (sq_nonneg x) hh, ← tsum_mul_left]
    refine ((summable_nat_add_iff N).mpr ht).tsum_le_tsum (fun n ↦ ?_) (hs.mul_left _)
    have h₀ := pow_le_pow_left₀ (mul_nonneg (coef_nonneg (n+N)) (pow_nonneg hx (n+N)))
      (mul_le_mul_of_nonneg_right (coef_anti (Nat.le_add_left N n)) (pow_nonneg hx (n+N))) 2
    refine le_trans h₀ (le_of_eq ?_)
    rw [pow_add, ← pow_mul, mul_comm 2, pow_mul]
    ring
  unfold diagonal truncation
  rw [← ht.sum_add_tsum_nat_add N, mul_add]
  refine ⟨le_add_of_nonneg_right (mul_nonneg (sub_nonneg.mpr h.le)
    (tsum_nonneg fun _ ↦ sq_nonneg _)), add_le_add le_rfl ?_⟩
  refine (mul_le_mul_of_nonneg_left hd (sub_nonneg.mpr h.le)).trans_eq ?_
  have h₁ : 0 < 1-x^2 := by linarith
  field_simp
  ring

end Grothe.LowerAnalytic.RadialTail.Angle
