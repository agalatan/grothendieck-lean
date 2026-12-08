import Chaos.ClipGaussian
import Chaos.ClipPair

/-!
# Angular clipping for the mass row of the complex Grothendieck witness

For any positive order and any two components, the mass potential at
`e = 25/31` and `c = 1/2 + 94/1953` costs at most `1479/10000` after subtracting
the energy price. No upper bound on the input energy is needed.

Agent-ID: codex-a6e3 · #1251
-/

open MeasureTheory MvPolynomial Real

noncomputable section

namespace Chaos.AngularClip

open Chaos.Core

/-- The same clipped quadratic as the lower certificate's mass potential. -/
def massPotential (e c r : ℝ) : ℝ :=
  if r ≤ c / e then e ^ 2 * r ^ 2 / c else 2 * e * r - c

theorem massPotential_eq {e c : ℝ} (he : 0 < e) (hc : 0 < c) (r : ℝ) :
    massPotential e c r = c * clip (e / c * r) := by
  unfold massPotential clip
  split_ifs with h
  · have hl : e / c * r ≤ 1 := by
      rw [div_mul_eq_mul_div, div_le_iff₀ hc]
      linarith only [(le_div_iff₀ he).mp h]
    rw [max_eq_right (sub_nonpos.mpr hl)]
    field_simp
    ring
  · have hl : 1 ≤ e / c * r := by
      rw [div_mul_eq_mul_div, le_div_iff₀ hc]
      linarith only [(div_lt_iff₀ he).mp (lt_of_not_ge h)]
    rw [max_eq_left (sub_nonneg.mpr hl)]
    field_simp
    ring

private lemma moment_bounds :
    6089 / 10000 ≤ A ∧ 78199 / 100000 ≤ B ∧ B ≤ 7822 / 10000 := by
  have hl : (5512 / 10000 : ℝ) ≤ √3 / π := by
    rw [le_div_iff₀ pi_pos]
    have hs : (17320 / 10000 : ℝ) ≤ √3 := by
      rw [Real.le_sqrt (by norm_num) (by norm_num)]
      norm_num
    linarith only [hs, Real.pi_lt_d4]
  have hu : √3 / π ≤ (55134 / 100000 : ℝ) := by
    rw [div_le_iff₀ pi_pos]
    have hs : √3 ≤ (173206 / 100000 : ℝ) := by
      rw [Real.sqrt_le_iff]
      norm_num
    linarith only [hs, Real.pi_gt_d6]
  unfold A B
  rw [show √3 / (2 * π) = √3 / π / 2 by ring]
  exact ⟨by linarith, by linarith, by linarith⟩

private lemma scalar_mass {v y : ℝ} (hv : 0 ≤ v)
    (hy : B * y ≤ 32102 / 100000 * (B / A) ^ 2 *
      ((25 / 31 / (1 / 2 + 94 / 1953)) ^ 2 * v) + 211 / 1000) :
    (1 / 2 + 94 / 1953) * y - 25 / 31 * v ≤ 1479 / 10000 := by
  obtain ⟨ha,hb,hb'⟩ := moment_bounds
  have hs : 32102 / 100000 * (B / A) ^ 2 *
      (25 / 31 / (1 / 2 + 94 / 1953)) ^ 2 ≤ B * (25 / 31 / (1 / 2 + 94 / 1953)) := by
    have ha₂ : (6089 / 10000 : ℝ) ^ 2 ≤ A ^ 2 := pow_le_pow_left₀ (by norm_num) ha _
    have ht : 32102 / 100000 * (25 / 31) * B ≤ (1 / 2 + 94 / 1953) * A ^ 2 := by
      linarith only [ha₂, hb']
    have hA := A_pos
    have hB := B_pos
    field_simp
    linarith only [ht]
  apply (mul_le_mul_iff_right₀ B_pos).mp
  linarith only [hy, mul_le_mul_of_nonneg_right hs hv, hb]

/-- The scaled radial clip is integrable for any polynomial pair, including at scale zero. -/
theorem radial_clip_scaled_integrable {n : ℕ} (F G : MvPolynomial (Fin n) ℝ) (k : ℝ) :
    Integrable (fun x ↦ clip (k * √(eval x F ^ 2 + eval x G ^ 2))) (gaussianMeasure n) := by
  have hF := MvPolynomial.continuous_eval F
  have hG := MvPolynomial.continuous_eval G
  have hi : Integrable (fun x ↦ eval x F ^ 2 + eval x G ^ 2) (gaussianMeasure n) := by
    have hu := integrable_eval (F ^ 2 + G ^ 2)
    simp only [map_add, map_pow] at hu
    exact hu
  refine (hi.const_mul (k ^ 2)).mono' (Continuous.aestronglyMeasurable (by fun_prop))
    (Filter.Eventually.of_forall fun x ↦ ?_)
  rw [Real.norm_of_nonneg (clip_nonneg _)]
  exact (clip_le_sq _).trans (by rw [mul_pow, Real.sq_sqrt (by positivity)])

/-- The unit-scale radial clip is integrable for any polynomial pair. -/
theorem radial_clip_integrable {n : ℕ} (F G : MvPolynomial (Fin n) ℝ) :
    Integrable (fun x ↦ clip (√(eval x F ^ 2 + eval x G ^ 2))) (gaussianMeasure n) := by
  simpa only [one_mul] using radial_clip_scaled_integrable F G 1

/-- The mass integral exists for every polynomial pair. -/
theorem mass_integrable {n : ℕ} (F G : MvPolynomial (Fin n) ℝ)
    {e c : ℝ} (he : 0 < e) (hc : 0 < c) :
    Integrable (fun x ↦ massPotential e c (√(eval x F ^ 2 + eval x G ^ 2)))
      (gaussianMeasure n) := by
  simp_rw [massPotential_eq he hc]
  exact (radial_clip_scaled_integrable F G (e / c)).const_mul c

-- Keep the exact angular factors here. The mass estimate needs the unrounded intercept.
private lemma radial_clip_raw {n d : ℕ} {F G : MvPolynomial (Fin n) ℝ} {k : ℝ}
    (hd : 0 < d) (hF : IsRealChaos d F) (hG : IsRealChaos d G) (hk : 0 ≤ k) :
    B * (∫ x, clip (k * √(eval x F ^ 2 + eval x G ^ 2)) ∂gaussianMeasure n) ≤
      32102 / 100000 * (B / A) ^ 2 *
        (k ^ 2 * ∫ x, eval x F ^ 2 + eval x G ^ 2 ∂gaussianMeasure n) + 211 / 1000 := by
  have mul {P : MvPolynomial (Fin n) ℝ} (hp : IsRealChaos d P) :
      IsRealChaos d (MvPolynomial.C k * P) := by
    have hw : WienerChaos d P := ⟨hp.1, hp.2⟩
    exact ⟨(hw.const_mul k).1, (hw.const_mul k).2⟩
  have hn : NormalBound (32102/100000) (211/1000) := fun _ hs ↦ gaussian_clip_le hs
  have h := pair_clip_bound hn hd (mul hF) (mul hG)
  have hid (x y : ℝ) : (k * x) ^ 2 + (k * y) ^ 2 = k ^ 2 * (x ^ 2 + y ^ 2) := by ring
  simp_rw [map_mul, eval_C, hid, Real.sqrt_mul (sq_nonneg k),
    Real.sqrt_sq hk, integral_const_mul] at h
  exact h

private lemma scalar_clip {v y : ℝ} (hv : 0 ≤ v)
    (hy : B * y ≤ 32102 / 100000 * (B / A) ^ 2 * v + 211 / 1000) :
    y ≤ 67727 / 100000 * v + 26983 / 100000 := by
  obtain ⟨ha, hb, hb'⟩ := moment_bounds
  have ha₂ : (6089 / 10000 : ℝ) ^ 2 ≤ A ^ 2 := pow_le_pow_left₀ (by norm_num) ha _
  have ht : 32102 / 100000 * B ≤ 67727 / 100000 * A ^ 2 := by
    linarith only [ha₂, hb']
  have hs : 32102 / 100000 * (B / A) ^ 2 ≤ B * (67727 / 100000) := by
    have hA := A_pos
    have hB := B_pos
    field_simp
    linarith only [ht]
  apply (mul_le_mul_iff_right₀ B_pos).mp
  linarith only [hy, mul_le_mul_of_nonneg_right hs hv, hb]

/-- At every nonnegative scale the expected radial clip has an affine upper bound
in the scaled second moment. Both components may use the same coordinates. -/
theorem radial_clip_scaled_le {n d : ℕ} {F G : MvPolynomial (Fin n) ℝ} {k : ℝ}
    (hd : 0 < d) (hF : IsRealChaos d F) (hG : IsRealChaos d G) (hk : 0 ≤ k) :
    (∫ x, clip (k * √(eval x F ^ 2 + eval x G ^ 2)) ∂gaussianMeasure n) ≤
      67727 / 100000 * k ^ 2 * (∫ x, eval x F ^ 2 + eval x G ^ 2 ∂gaussianMeasure n) +
        26983 / 100000 := by
  rw [mul_assoc (67727 / 100000 : ℝ)]
  exact scalar_clip (mul_nonneg (sq_nonneg k) (integral_nonneg (fun _ ↦ by positivity)))
    (radial_clip_raw hd hF hG hk)

/-- Unit-scale radial clipping for two chaoses of the same positive order. -/
theorem radial_clip_le {n d : ℕ} {F G : MvPolynomial (Fin n) ℝ}
    (hd : 0 < d) (hF : IsRealChaos d F) (hG : IsRealChaos d G) :
    (∫ x, clip (√(eval x F ^ 2 + eval x G ^ 2)) ∂gaussianMeasure n) ≤
      67727 / 100000 * (∫ x, eval x F ^ 2 + eval x G ^ 2 ∂gaussianMeasure n) +
        26983 / 100000 := by
  simpa only [one_pow, one_mul, mul_one] using radial_clip_scaled_le hd hF hG zero_le_one

/-- At the witness parameters, the radial mass estimate holds throughout
every positive chaos order, including for correlated or zero components. -/
theorem mass_le {n d : ℕ} {F G : MvPolynomial (Fin n) ℝ}
    (hd : 0 < d) (hF : IsRealChaos d F) (hG : IsRealChaos d G) :
    (∫ x, massPotential (25/31) (1/2 + 94/1953)
      (√(eval x F ^ 2 + eval x G ^ 2)) ∂gaussianMeasure n) -
      25/31 * (∫ x, eval x F ^ 2 + eval x G ^ 2 ∂gaussianMeasure n) ≤ 1479/10000 := by
  let k : ℝ := 25 / 31 / (1 / 2 + 94 / 1953)
  have hk : 0 < k := by unfold k; norm_num
  have h := radial_clip_raw hd hF hG hk.le
  simp_rw [massPotential_eq (by norm_num : (0 : ℝ) < 25/31)
    (by norm_num : (0 : ℝ) < 1/2 + 94/1953), integral_const_mul]
  exact scalar_mass (integral_nonneg (fun _ ↦ by positivity)) h

end Chaos.AngularClip
