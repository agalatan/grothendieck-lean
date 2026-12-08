import Grothe.LowerAnalytic.HalfTiltBudget
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Basic

/-!
# The Row 6 budget with a Gaussian integration by parts

The interpolation measure includes the density `r |Aᵣ|²`. Keep the numerator
`v₀ = (u/2)|Pᵣ|²` in the Cauchy estimate, while the kernels depend on
`v = v₀ + (u/2)N²`. The two scalar inequalities are those of `extended.py`,
with the factor π absorbed into the kernels and the density derivative.
The Gaussian integration by parts identity and the scalar inequalities are
hypotheses. See Appendix A of the half-tilt GLOBAL.txt.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

open MeasureTheory Real

namespace Grothe.LowerAnalytic.HalfTilt

noncomputable section

/-- Row 6 through the largest fixed trial radius, 0.313. -/
def Budget.extended : Budget :=
  ⟨0.098, 0.9412, 0.16, 4.459, 0.274, 0.000035, by norm_num, by norm_num, by norm_num,
    by norm_num, by norm_num⟩

theorem Budget.extended_factor_lt : Budget.extended.factor < 0.22 * (1 + 0.5092 ^ 2) := by
  norm_num [Budget.extended]

/-- The signed kernel pair enters through its squared Euclidean norm. -/
def extendedKernel (v k₁ k₂ : ℝ) : ℝ :=
  3 * ((π * k₁) ^ 2 + (π * k₂) ^ 2) / (16 * Budget.extended.weight v)

variable {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω} [IsFiniteMeasure μ]

/-- The Gaussian identity makes the integrated correction vanish. Combining
the inequalities before integrating avoids any need to divide by the mass
or to assume integrability of the larger quantity `v F`. -/
theorem integral_ibp_bound (b : Budget) {u : ℝ} (hu : 0 ≤ u)
    {N v₀ v F H H' p : Ω → ℝ}
    (hv : ∀ᵐ x ∂μ, v x = v₀ x + u / 2 * N x ^ 2)
    (hl : ∀ᵐ x ∂μ, H x - u * H' x ≤ F x)
    (hr : ∀ᵐ x ∂μ, v x * F x - u / 2 * H x ≤
      b.factor * p x + b.correction * π * (v x - b.mean))
    (hF : Integrable (fun x ↦ v₀ x * F x) μ)
    (hN : Integrable (fun x ↦ N x ^ 2 * (H x - u * H' x)) μ)
    (hH : Integrable H μ) (hp : Integrable p μ) (hi : Integrable v μ)
    (hibp : (∫ x, N x ^ 2 * (H x - u * H' x) ∂μ) = ∫ x, H x ∂μ)
    (hmean : (∫ x, v x ∂μ) ≤ b.mean * μ.real Set.univ) :
    (∫ x, v₀ x * F x ∂μ) ≤ b.factor * ∫ x, p x ∂μ := by
  have hD := (hN.sub hH).const_mul (u / 2)
  have hp' := hp.const_mul b.factor
  have hb : Integrable (fun _ : Ω ↦ b.mean) μ := integrable_const _
  have hm := (hi.sub hb).const_mul (b.correction * π)
  have hint := integral_mono_ae (hF.add hD) (hp'.add hm) (by
    filter_upwards [hv, hl, hr] with x hx h₁ h₂
    simp only [Pi.add_apply, Pi.sub_apply]
    rw [hx] at h₂ ⊢
    have h := mul_le_mul_of_nonneg_left h₁
      (mul_nonneg (div_nonneg hu (by norm_num : (0 : ℝ) ≤ 2)) (sq_nonneg (N x)))
    linarith only [h, h₂])
  rw [integral_add' hF hD, integral_const_mul, integral_sub' hN hH, hibp,
    sub_self, mul_zero, add_zero, integral_add' hp' hm, integral_const_mul,
    integral_const_mul, integral_sub' hi hb, integral_const, smul_eq_mul] at hint
  rw [mul_comm b.mean] at hmean
  exact hint.trans (add_le_of_nonpos_right
    (mul_nonpos_of_nonneg_of_nonpos (mul_nonneg b.correction_nonneg pi_pos.le)
      (sub_nonpos.mpr hmean)))

/-- The two inequalities of Appendix A imply the integrated Row 6 estimate
at the extended budget. Here `p = -π f'` and `H'` is the radial derivative
of the piecewise affine test. The moment hypotheses allow zero excess. -/
theorem extended_integral_bound {u : ℝ} (hu : 0 ≤ u) (hu' : u ≤ Budget.extended.limit)
    {N v₀ v k₁ k₂ H H' p : Ω → ℝ}
    (hv : ∀ᵐ x ∂μ, v x = v₀ x + u / 2 * N x ^ 2)
    (hl : ∀ᵐ x ∂μ, H x - u * H' x ≤ extendedKernel (v x) (k₁ x) (k₂ x))
    (hr : ∀ᵐ x ∂μ, v x * extendedKernel (v x) (k₁ x) (k₂ x) - u / 2 * H x ≤
      0.274 * p x + 0.000035 * π * (v x - 4.459))
    (hF : Integrable (fun x ↦ v₀ x * extendedKernel (v x) (k₁ x) (k₂ x)) μ)
    (hN : Integrable (fun x ↦ N x ^ 2 * (H x - u * H' x)) μ)
    (hH : Integrable H μ) (hp : Integrable p μ) (hi : Integrable v μ)
    (hibp : (∫ x, N x ^ 2 * (H x - u * H' x) ∂μ) = ∫ x, H x ∂μ)
    {m₄ m₆ : ℝ} (hlo : 2 ≤ m₄) (hhi : m₄ ≤ 44)
    (h₆ : m₆ ≤ 9 * m₄ - 12 + 4045313 / 100000 * (m₄ - 2) ^ ((3 : ℝ) / 2))
    (hmass : μ.real Set.univ = 3 * (3 * (m₄ - 2) / 2) / 6)
    (hmoment : (∫ x, v x ∂μ) = u / 2 * (3 * (5 * (m₆ - 6) / 2) / 30)) :
    (∫ x, v₀ x * extendedKernel (v x) (k₁ x) (k₂ x) ∂μ) ≤ 0.274 * ∫ x, p x ∂μ :=
  integral_ibp_bound Budget.extended hu hv hl hr hF hN hH hp hi hibp
    (measure_budget Budget.extended hu hu' hlo hhi h₆ hmass hmoment)

end

end Grothe.LowerAnalytic.HalfTilt
