import Grothe.LowerAnalytic.RowGaussian
import Grothe.LowerAnalytic.CircularFourth
import Grothe.LowerAnalytic.CircularTensor

/-!
# Real projections of a circular cubic

Normalize the complex cubic to have second moment one. Its real part
then has second moment one half, so normalizing the real projection
multiplies the fourth and sixth moments by four and eight. The circular
identities convert these to 3/2 and 5/2 times the radial moments.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory MvPolynomial Grothe.Lower

private theorem projected_pow {n : ℕ} {q : L2G n} {A B : MvPolynomial (Fin (n+n)) ℝ}
    (h : ⇑q =ᵐ[stdGaussian (n+n)] fun x => (‖q‖ : ℂ) * (⟨eval x A, eval x B⟩ : ℂ))
    (c : ℝ) (k : ℕ) :
    (fun x => ((q x).re / c)^k) =ᵐ[stdGaussian (n+n)]
      fun x => (‖q‖ / c)^k * eval x (A^k) := by
  filter_upwards [h] with x hx
  simp only [hx, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im, zero_mul,
    sub_zero, map_pow, ← mul_pow]
  rw [mul_div_right_comm]

theorem projected_int {n : ℕ} (hn : 0 < n) {q : L2G n} (hq : q ∈ H21 n) (c : ℝ) (k : ℕ) :
    Integrable (fun x => ((q x).re / c)^k) (stdGaussian (n+n)) := by
  obtain ⟨A, B, _, _, _, h⟩ := poly_rep_H21 n hn hq
  exact ((integrable_eval (A^k)).const_mul ((‖q‖ / c)^k)).congr (projected_pow h c k).symm

/-- Fourth and sixth moments of the standardized projection in terms of
the radial moments of the normalized circular cubic. -/
theorem projected_moments {n : ℕ} (hn : 0 < n) {q : L2G n} (hq : q ∈ H21 n)
    {c : ℝ} (hc : 0 < c) (hu : ‖q‖^2 = 2*c^2) :
    ∃ m₄ m₆ : ℝ, m₄ ≤ 44 ∧
      m₆ ≤ 9 * m₄ - 12 + 4045313 / 100000 * (m₄ - 2) ^ ((3 : ℝ) / 2) ∧
      (∫ x, ((q x).re / c)^4 ∂(stdGaussian (n+n))) = 3*m₄/2 ∧
      (∫ x, ((q x).re / c)^6 ∂(stdGaussian (n+n))) = 5*m₆/2 := by
  obtain ⟨A, B, hA, hAB, haa, h⟩ := poly_rep_H21 n hn hq
  have hE := gaussE_isGaussianExpectation (n+n)
  have hs : (‖q‖ / c)^2 = 2 := by
    rw [div_pow, hu, mul_div_cancel_right₀ _ (by positivity)]
  have he (k : ℕ) : (∫ x, ((q x).re / c)^k ∂(stdGaussian (n+n))) =
      (‖q‖ / c)^k * gaussE (n+n) (A^k) := by
    rw [integral_congr_ae (projected_pow h c k), integral_const_mul, gaussE_apply]
  refine ⟨∫ x, eval x (radU A B)^2 ∂(stdGaussian (n+n)),
    ∫ x, eval x (radU A B)^3 ∂(stdGaussian (n+n)),
    hAB.gaussian_fourth_moment_le_44 A B hA haa, ?_, ?_, ?_⟩
  · simpa only [C6_eq] using hAB.gaussian_sixth hA haa (hAB.tensorFacts hE hA)
  · rw [he 4, hAB.gE_pow_four hE, gaussE_apply,
      show (‖q‖ / c)^4 = 2^2 by rw [← hs]; ring]
    simp only [map_pow]
    ring
  · rw [he 6, hAB.gE_pow_six hE, gaussE_apply,
      show (‖q‖ / c)^6 = 2^3 by rw [← hs]; ring]
    simp only [map_pow]
    ring

end Grothe.LowerAnalytic.HalfTilt
