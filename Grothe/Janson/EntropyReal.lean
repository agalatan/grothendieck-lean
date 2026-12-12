-- janson-chaos/Chaos/Core/EntropyReal.lean and Grothe/Janson/EntropyReal.lean
import Grothe.Janson.EntropyComparison
import Grothe.Janson.EntropyFresh
import Grothe.Janson.PhaseBoundary

/-!
# Sharp real comparison in every positive order

Copied from `janson-chaos/Chaos/Core/EntropyReal.lean` (namespace `Chaos.Core` renamed
`Grothe.Janson`) so that the main proof uses no separate package; the package `janson-chaos/`
stays the reference for the article.

The fresh variable has the order of the original eigenfunction as its weight.
Consequently the weighted phase inequality applies to the whole polynomial,
and the boundary identity evaluates the limit of its regularization.

Agent-ID: codex-4db8 · #1203
-/

noncomputable section
namespace Grothe.Janson

open MeasureTheory MvPolynomial Filter Complex
open scoped Topology ComplexConjugate

variable {n d : ℕ} {w : Fin n → ℕ} {F : MvPolynomial (Fin n) ℝ}

namespace Entropy

def weightedFreshFlow (hF : WeightedChaos w d F) (hd : 0 < d) {ε : ℝ} (he : 0 < ε) : Flow (n + 1) where
  w := weightedFreshWeight w d
  hw := weightedFreshWeight_pos hF.pos hd
  d := d
  hd := hd
  H := freshPoly F
  eigen := freshPoly_eigen F hF
  ε := ε
  hε := he

open EntropyKernel

theorem weighted_fresh_boundary (hF : WeightedChaos w d F) (hd : 0 < d) {ε : ℝ} (he : 0 < ε) :
    (weightedFreshFlow hF hd he).slope 1 = weightedPhaseRegularized w d F ε := by
  let f := weightedFreshFlow hF hd he
  let g := fun H A : ℂ ↦ (A * kernel H (conj H) ε).re
  have hi : Integrable (f.G 1) (law (n + 1)) :=
    (f.regular_G (isCompact_singleton (x := (1 : ℝ))) (by simp)).integrable (by simp)
  have hz (x : Sample (n+1)) : f.Z 1 x = fun i ↦ (x.1 i : ℂ) := by
    funext i
    exact ellipse_one _ _ _
  have hx (x : Sample (n+1)) : (f.G 1 x).re =
      g (eval (fun i ↦ (x.1 i : ℂ)) (freshPoly F))
        (∑ i, (weightedFreshWeight w d i : ℂ) *
          eval (fun j ↦ (x.1 j : ℂ)) (pderiv i (freshPoly F)) ^ 2) := by
    simp only [Flow.G, Flow.a, Flow.h, Flow.val, hz, Flow.reg, one_pow, mul_one, Flow.A,
      map_sum, map_mul, eval_C, map_pow]
    rfl
  change f.slope 1 = _
  rw [Flow.slope, one_pow, div_one]
  rw [show (∫ z, f.G 1 z ∂law (n+1)).re = ∫ z, (f.G 1 z).re ∂law (n+1) from (integral_re hi).symm]
  simp_rw [hx]
  rw [law, integral_fun_fst (fun x : Fin (n+1) → ℝ ↦
    g (eval (fun i ↦ (x i : ℂ)) (freshPoly F))
      (∑ i, (weightedFreshWeight w d i : ℂ) * eval (fun j ↦ (x j : ℂ)) (pderiv i (freshPoly F)) ^ 2)),
    probReal_univ, one_smul, integral_freshPoly F w d g]
  unfold weightedPhaseRegularized
  refine integral_congr_ae (Eventually.of_forall fun p ↦ ?_)
  dsimp only [g]
  rw [boundary_re]
  simp

def freshFlow (hF : WienerChaos d F) (hd : 0 < d) {ε : ℝ} (he : 0 < ε) : Flow (n + 1) where
  w := freshWeight n d
  hw := freshWeight_pos n hd
  d := d
  hd := hd
  H := freshPoly F
  eigen := freshPoly_eigen F hF.weighted
  ε := ε
  hε := he

theorem fresh_boundary (hF : WienerChaos d F) (hd : 0 < d) {ε : ℝ} (he : 0 < ε) :
    (freshFlow hF hd he).slope 1 = phaseRegularized d F ε := by
  have heq : phaseRegularized d F ε = weightedPhaseRegularized (fun _ ↦ 1) d F ε := by
    simp [phaseRegularized, weightedPhaseRegularized, weightedEnergy, gam]
  rw [heq]
  exact weighted_fresh_boundary hF.weighted hd he

end Entropy

/-- At variance one, a real Gaussian polynomial of a single positive order has
absolute first moment at most that of a standard normal. -/
theorem WeightedChaos.l1_le_unit (hF : WeightedChaos w d F) (hd : 0 < d) (hv : gaussE n (F ^ 2) = 1) :
    (∫ x, |eval x F| ∂stdGaussian n) ≤ √(2 / Real.pi) := by
  have hpos : ∀ᶠ ε in 𝓝[>] (0 : ℝ), 0 ≤ weightedPhaseRegularized w d F ε := by
    filter_upwards [self_mem_nhdsWithin] with ε he
    rw [← Entropy.weighted_fresh_boundary hF hd (show 0 < ε from he)]
    simpa only [Entropy.Flow.slope, one_pow, div_one] using
      (Entropy.weightedFreshFlow hF hd (show 0 < ε from he)).boundary_nonneg
  have h := ge_of_tendsto (hF.tendsto_phaseRegularized hv) hpos
  have hh := nonneg_of_mul_nonneg_right h (by positivity : 0 < 2 * (d : ℝ))
  exact (div_le_one (by positivity : 0 < √(2 / Real.pi))).mp (sub_nonneg.mp hh)

theorem normalized_moments (F : MvPolynomial (Fin n) ℝ) (hv : 0 < gaussE n (F ^ 2)) :
    gaussE n ((C (√(gaussE n (F ^ 2)))⁻¹ * F) ^ 2) = 1 ∧
    (∫ x, |eval x (C (√(gaussE n (F ^ 2)))⁻¹ * F)| ∂stdGaussian n) =
      (∫ x, |eval x F| ∂stdGaussian n) / √(gaussE n (F ^ 2)) := by
  constructor
  · rw [mul_pow, ← map_pow, C_mul_apply, inv_pow, Real.sq_sqrt hv.le, inv_mul_cancel₀ hv.ne']
  · simp only [map_mul, eval_C, abs_mul, abs_of_nonneg (inv_nonneg.mpr (Real.sqrt_nonneg _)),
      integral_const_mul, div_eq_inv_mul]

/-- Sharp real Gaussian first-moment comparison in every dimension and positive order. -/
theorem WeightedChaos.l1_le (hF : WeightedChaos w d F) (hd : 0 < d) :
    (∫ x, |eval x F| ∂stdGaussian n) ≤ √(2 / Real.pi) * √(gaussE n (F ^ 2)) := by
  by_cases hz : F = 0
  · simp [hz]
  have hv := gaussE_sq_pos hz
  obtain ⟨h₂, h₁⟩ := normalized_moments F hv
  have hu := (hF.const_mul _).l1_le_unit hd h₂
  rw [h₁] at hu
  exact (div_le_iff₀ (Real.sqrt_pos.mpr hv)).mp hu

/-- The ordinary comparison is the case of unit weights. -/
theorem WienerChaos.l1_le (hF : WienerChaos d F) (hd : 0 < d) :
    (∫ x, |eval x F| ∂stdGaussian n) ≤ √(2 / Real.pi) * √(gaussE n (F ^ 2)) :=
  hF.weighted.l1_le hd

theorem WienerChaos.l1_le_unit (hF : WienerChaos d F) (hd : 0 < d) (hv : gaussE n (F ^ 2) = 1) :
    (∫ x, |eval x F| ∂stdGaussian n) ≤ √(2 / Real.pi) :=
  hF.weighted.l1_le_unit hd hv

end Grothe.Janson
