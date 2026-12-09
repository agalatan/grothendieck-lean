import Grothe.LowerAnalytic.HalfTiltHolomorphicBoundary
import Grothe.LowerAnalytic.HalfTiltFlow

/-!
# Polynomial evaluations of the gradient-square measure

The tests 1 and s+3 have second radial derivatives 2 and 6(s+1).
The shift by three absorbs the unit mean contributed by the extra normal
in the physical argument. Gaussian integration by parts evaluates the
real boundary in terms of just the fourth and sixth moments.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

open MeasureTheory ProbabilityTheory Filter MvPolynomial Grothe.Lower

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic

def unitTest : Test where
  g := fun _ ↦ 1
  dg := fun _ ↦ 0
  ddg := fun _ ↦ 0
  first s := hasDerivAt_const s 1
  second s := hasDerivAt_const s 0

def affineTest : Test where
  g := fun s ↦ s + 3
  dg := fun _ ↦ 1
  ddg := fun _ ↦ 0
  first s := (hasDerivAt_id' s).add_const 3
  second s := hasDerivAt_const s 1

theorem unitTest_bounded : unitTest.Bounded := by
  refine ⟨continuous_const, ⟨1, ?_⟩, ⟨0, ?_⟩, ⟨0, ?_⟩⟩
  · intro s hs
    simp [unitTest, hs]
  · simp [unitTest]
  · simp [unitTest]

theorem affineTest_bounded : affineTest.Bounded := by
  refine ⟨continuous_const, ⟨3, ?_⟩, ⟨1, ?_⟩, ⟨0, ?_⟩⟩
  · intro s hs
    change |s + 3| ≤ _
    rw [abs_of_nonneg (by positivity)]
    linarith
  · simp [affineTest]
  · simp [affineTest]

theorem unitTest_boundary (x : ℝ) : unitTest.boundary x = x^2 - 1 := by
  simp only [Test.boundary, unitTest, mul_one]
  rw [integral_sub (integrable_const _) (integrable_pow_gaussian 2), integral_sq_gaussianReal]
  simp

theorem affineTest_boundary (x : ℝ) : affineTest.boundary x = x^4 + 3*x^2 - 6 := by
  have he (y : ℝ) : (x^2-y^2) * (x^2 + y^2 + 3) =
      (x^4 + 3*x^2) - (y^4 + 3*y^2) := by ring
  simp only [Test.boundary, affineTest, he]
  have hi := (integrable_pow_gaussian 2).const_mul (3 : ℝ)
  rw [integral_sub (integrable_const _) (normal_four_int.fun_add hi),
    integral_add normal_four_int hi, integral_const_mul, normal_four, integral_sq_gaussianReal]
  norm_num

theorem unitTest_smooth (s : ℝ) :
    unitTest.kernel₂ s = smooth (fun _ ↦ 2) s := by
  simp [Test.kernel₂, Test.psi, Test.kernel, unitTest, smooth]

theorem affineTest_smooth (s : ℝ) :
    affineTest.kernel₂ s = smooth (fun u ↦ 6*u) s := by
  unfold smooth
  rw [integral_const_mul, integral_add (integrable_const _) (integrable_pow_gaussian 2),
    integral_const, probReal_univ, one_smul, integral_sq_gaussianReal]
  simp only [Test.kernel₂, Test.psi, Test.kernel, affineTest]
  ring

variable {n : ℕ} (F : MvPolynomial (Fin n) ℝ) (hF : ouL F = -(3 * F))
  (hn : (∫ x, eval x F ^ 2 ∂stdGaussian n) = 1)

include hF hn in
private theorem gam_moments :
    gaussE n (gam F F) = 3 ∧
    gaussE n (gam F F * F^2) = gaussE n (F^4) ∧
    5 * gaussE n (gam F F * F^4) = 3 * gaussE n (F^6) := by
  have hE := gaussE_isGaussianExpectation n
  have h₀ := gE_mul_ouL hE F F
  have h₂ := gE_mul_ouL hE (F * F * F) F
  have h₄ := gE_mul_ouL hE (F * F * F * F * F) F
  have hs : gaussE n (F^2) = 1 := by simpa only [gaussE_apply, map_pow] using hn
  rw [hF, show F * -(3 * F) = -(3 * F^2) by ring, map_neg, ofNat_mul_apply] at h₀
  rw [hF, gam_mul_left, gam_mul_left, show F * F * F * -(3 * F) = -(3 * F^4) by ring,
    map_neg, ofNat_mul_apply,
    show F * F * gam F F + F * (F * gam F F + F * gam F F) = 3 * (gam F F * F^2) by ring,
    ofNat_mul_apply] at h₂
  rw [hF, gam_mul_left, gam_mul_left, gam_mul_left, gam_mul_left,
    show F * F * F * F * F * -(3 * F) = -(3 * F^6) by ring,
    map_neg, ofNat_mul_apply,
    show F*F*F*F * gam F F + F * (F*F*F * gam F F +
      F * (F*F * gam F F + F * (F * gam F F + F * gam F F))) =
      5 * (gam F F * F^4) by ring, ofNat_mul_apply] at h₄
  exact ⟨by linarith only [h₀, hs], by linarith only [h₂], by linarith only [h₄]⟩

include hn

theorem sigma_mass :
    (reference F hF).sigma.real Set.univ = (gaussE n (F^4) - 3) / 2 := by
  have h := gradient_test F hF unitTest unitTest_bounded (integrable_const 2)
    (fun s _ ↦ unitTest_smooth s)
  simp only [unitTest_boundary, integral_const, smul_eq_mul] at h
  have he : gaussE n ((gam F F - 3) * (F^2 - 1)) = (reference F hF).sigma.real Set.univ * 2 := by
    simpa only [gaussE_apply, map_mul, map_sub, map_pow, map_ofNat, map_one] using h
  have hs : gaussE n (F^2) = 1 := by simpa only [gaussE_apply, map_pow] using hn
  obtain ⟨h₀, h₂, _⟩ := gam_moments F hF hn
  rw [show (gam F F - 3) * (F^2 - 1) =
    gam F F * F^2 - gam F F - 3 * F^2 + 3 * 1 by ring,
    map_add, map_sub, map_sub, ofNat_mul_apply, ofNat_mul_apply,
    (gaussE_isGaussianExpectation n).one] at he
  linarith only [he, h₀, h₂, hs]

theorem sigma_first (c : ℝ) :
    (∫ z, (reference F hF).argument c z ∂(reference F hF).sigma) =
      c^2 * (gaussE n (F^6) - 15) / 10 := by
  let f := reference F hF
  have hi : Integrable (fun z ↦ ‖f.stageP z.1‖^2 + z.2^2) f.sigma := by
    have hj := f.integrable_argument 1
    unfold Flow.argument at hj
    simpa only [one_pow, one_mul] using hj
  have h := gradient_test F hF affineTest affineTest_bounded (hi.const_mul 6)
    (fun s _ ↦ affineTest_smooth s)
  simp only [affineTest_boundary, integral_const_mul] at h
  have he : gaussE n ((gam F F - 3) * (F^4 + 3*F^2 - 6)) =
      6 * ∫ z, (‖f.stageP z.1‖^2 + z.2^2) ∂f.sigma := by
    simpa only [gaussE_apply, map_mul, map_sub, map_add, map_pow, map_ofNat] using h
  have hs : gaussE n (F^2) = 1 := by simpa only [gaussE_apply, map_pow] using hn
  obtain ⟨h₀, h₂, h₄⟩ := gam_moments F hF hn
  rw [show (gam F F - 3) * (F^4 + 3*F^2 - 6) =
    gam F F * F^4 + 3 * (gam F F * F^2) - 6 * gam F F - 3 * F^4 - 9 * F^2 + 18 * 1 by ring]
    at he
  simp only [map_add, map_sub] at he
  rw [ofNat_mul_apply, ofNat_mul_apply, ofNat_mul_apply, ofNat_mul_apply, ofNat_mul_apply,
    (gaussE_isGaussianExpectation n).one] at he
  have hr : (∫ z, (‖f.stageP z.1‖^2 + z.2^2) ∂f.sigma) = (gaussE n (F^6) - 15)/10 := by
    linarith only [he, h₀, h₂, h₄, hs]
  unfold Flow.argument
  rw [integral_const_mul, hr]
  ring

omit hn in
private theorem projected_eq {m : ℕ} (Q : (Fin m → ℝ) → ℝ) (P : MvPolynomial (Fin m) ℝ)
    (h : Q =ᵐ[stdGaussian m] fun x ↦ eval x P) (k : ℕ) :
    (∫ x, Q x ^ k ∂stdGaussian m) = gaussE m (P^k) := by
  rw [gaussE_apply]
  refine integral_congr_ae ?_
  filter_upwards [h] with x hx
  rw [hx, map_pow]

omit hn in
theorem tail_identity {m : ℕ} (P : MvPolynomial (Fin (m+m)) ℝ)
    (hp : ouL P = -(3 * P)) (hs : (∫ x, eval x P ^ 2 ∂stdGaussian (m+m)) = 1)
    {q : L2G m} {c : ℝ} (hm : 0 < m) (hq : q ∈ H21 m)
    (he : (fun x ↦ (q x).re / c) =ᵐ[stdGaussian (m+m)] fun x ↦ eval x P) :
    TailIdentity (reference P hp).sigma ((reference P hp).argument c) q c := by
  have hmeas : Measurable (fun x ↦ (q x).re / c) :=
    (Complex.continuous_re.measurable.comp (Lp.stronglyMeasurable q).measurable).div_const c
  intro k hk
  interval_cases k
  · obtain ⟨i₀, e₀⟩ := hingeProfile_mass hmeas (projected_int hm hq c 4)
    obtain ⟨j₀, f₀⟩ := hingeProfile_mass measurable_id normal_four_int
    simp only [id_eq, normal_four] at f₀
    simp only [pow_zero, one_mul, mul_one, integral_const, smul_eq_mul]
    rw [integral_sub i₀ j₀, e₀, f₀, projected_eq _ P he 4, sigma_mass P hp hs]
    ring
  · obtain ⟨i₁, e₁⟩ := hingeProfile_first hmeas (projected_int hm hq c 6)
    obtain ⟨j₁, f₁⟩ := hingeProfile_first measurable_id normal_six_int
    simp only [id_eq, normal_six] at f₁
    simp only [pow_one, mul_sub]
    rw [integral_sub i₁ j₁, e₁, f₁, projected_eq _ P he 6, sigma_first P hp hs]
    ring

end Grothe.LowerAnalytic.HalfTilt.Holomorphic
