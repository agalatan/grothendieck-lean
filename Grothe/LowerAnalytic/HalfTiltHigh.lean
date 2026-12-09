import Grothe.Lower.Cert.FirstChaos
import Grothe.LowerAnalytic.Witness
import Grothe.LowerAnalytic.CapPolar
import Mathlib.MeasureTheory.Measure.Lebesgue.VolumeOfBalls
import Mathlib.MeasureTheory.Constructions.HaarToSphere
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# Large amplitudes for the cubic witness

Clipping the first-chaos test at the unit circle controls the entire
half-difference energy. This pays for removing the identity tail.
Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

open MeasureTheory Real Set Grothe.Lower
open scoped ComplexConjugate

namespace Grothe.LowerAnalytic.HalfTilt

/-- The remaining scalar calculation removes the identity tail. The constants
in `hold` are exactly those of `FirstChaosProfile.phase_budget`. -/
theorem high_of_energy {t p q s y : ℝ} (hp : 0 ≤ p) (ht : 0.88175 ≤ t)
    (hu : t ≤ 9/10)
    (hy : y ≤ 33/5 * (√π/2 - t) + 50/3267)
    (hold : t^2 - ((1 - (FirstChaos.weight : ℝ)) * (191/250)) * q - p
      + ((1 - (FirstChaos.weight : ℝ)) * (191/250)) * s
      + ((1 - (FirstChaos.weight : ℝ)) * (47/2000)) * (1 - y - t^2 - q)
      - ((1 - (FirstChaos.weight : ℝ)) * (47/2000)) * (y - p - s) ≤ (FirstChaos.cap : ℝ)) :
    t^2 - 7519/10000 * q - p + 7519/10000 * s ≤ 713164237/1000000000 := by
  have hpi : √π < 1.77246 := by
    rw [Real.sqrt_lt' (by norm_num)]
    linarith only [Real.pi_lt_d20]
  norm_num [FirstChaos.weight, FirstChaos.cap] at hold
  linarith only [hp, ht, hy, hold, hpi, mul_nonneg (sub_nonneg.mpr ht) (sub_nonneg.mpr hu)]

private noncomputable def cut (r : ℝ) : ℝ := max (1 - 33/10 * r) 0 ^ 2

private lemma cut_cont : Continuous cut := by unfold cut; fun_prop

private lemma cut_le_one {r : ℝ} (hr : 0 ≤ r) : cut r ≤ 1 := by
  have hh : max (1 - 33/10 * r) 0 ≤ (1 : ℝ) := max_le (by linarith) zero_le_one
  unfold cut
  simpa using pow_le_pow_left₀ (le_max_right _ _) hh 2

private lemma cut_radial :
    ∫ r in Ioi (0 : ℝ), r * cut r = 25/3267 := by
  have h : ∫ r in Ioi (0 : ℝ), r * cut r =
      ∫ r in (0 : ℝ)..(10/33), r * (1 - 33/10 * r)^2 := by
    rw [intervalIntegral.integral_of_le (by norm_num : (0 : ℝ) ≤ 10/33),
      show Ioc (0 : ℝ) (10/33) = Ioi 0 ∩ Iic (10/33) from rfl,
      ← setIntegral_indicator measurableSet_Iic]
    apply setIntegral_congr_fun measurableSet_Ioi
    intro x _
    change x * cut x = (Iic (10/33 : ℝ)).indicator (fun r ↦ r * (1 - 33/10 * r)^2) x
    unfold cut
    by_cases h : x ∈ Iic (10/33 : ℝ)
    · rw [indicator_of_mem h, max_eq_left (by change x ≤ 10/33 at h; linarith)]
    · rw [indicator_of_notMem h, max_eq_right (by
        change ¬x ≤ 10/33 at h
        linarith)]
      ring
  rw [h, intervalIntegral.integral_eq_sub_of_hasDerivAt
    (f := fun x : ℝ ↦ x^2/2 - 11/5 * x^3 + 1089/400 * x^4)]
  · norm_num
  · intro x _
    convert! (((((hasDerivAt_id' x).pow 2).div_const 2).sub
      (((hasDerivAt_id' x).pow 3).const_mul (11/5))).add
      (((hasDerivAt_id' x).pow 4).const_mul (1089/400))) using 1
    ring
  · exact Continuous.intervalIntegrable (by fun_prop) _ _

private lemma cut_budget : ∫ z : ℂ, cut ‖z‖ ∂gaussC ≤ 50/3267 := by
  have hcont : Continuous fun z : ℂ ↦ cut ‖z‖ := cut_cont.comp continuous_norm
  have hi : Integrable (fun z : ℂ ↦ cut ‖z‖) volume := by
    apply hcont.integrable_of_hasCompactSupport
    refine HasCompactSupport.of_support_subset_isCompact (isCompact_closedBall (0 : ℂ) 1) ?_
    intro z hz
    rw [Metric.mem_closedBall, dist_zero_right]
    by_contra! h
    exact hz (by simp [cut, max_eq_right (by linarith : 1 - 33/10 * ‖z‖ ≤ 0)])
  rw [integral_gaussC_eq_volume _ hcont.measurable]
  calc
    _ ≤ ∫ z : ℂ, π⁻¹ * cut ‖z‖ := by
      refine integral_mono_of_nonneg ?_ (hi.const_mul π⁻¹) ?_
      · filter_upwards with z
        change 0 ≤ π⁻¹ * exp (-Complex.normSq z) * cut ‖z‖
        unfold cut
        positivity
      · filter_upwards with z
        exact mul_le_mul_of_nonneg_right
          (mul_le_of_le_one_right (by positivity : 0 ≤ π⁻¹)
            (Real.exp_le_one_iff.mpr (neg_nonpos.mpr (Complex.normSq_nonneg _))))
          (sq_nonneg _)
    _ = 50/3267 := by
      rw [integral_const_mul, integral_fun_norm_addHaar (volume : Measure ℂ) cut]
      simp only [Complex.finrank_real_complex, measureReal_def, Complex.volume_ball,
        ENNReal.toReal_mul, ENNReal.toReal_pow, ENNReal.toReal_ofReal zero_le_one,
        ENNReal.coe_toReal, NNReal.coe_real_pi, one_pow, one_mul, smul_eq_mul, nsmul_eq_mul,
        Nat.cast_ofNat, Nat.reduceSub, pow_one, cut_radial]
      field_simp
      ring

/-- Each complex coordinate divided by √2 has the standard complex Gaussian law. -/
theorem coordinate_law {n : ℕ} (i : Fin n) (F : ℂ → ℝ) (hF : Continuous F) :
    ∫ x, F (((((√2 : ℝ) : ℂ)⁻¹) • zL n i : L2G n) x) ∂(stdGaussian (n+n))
      = ∫ z, F z ∂gaussC := by
  have hne : Fin.castAdd n i ≠ Fin.natAdd n i := by
    intro he
    have := congrArg Fin.val he
    simp only [Fin.val_castAdd, Fin.val_natAdd] at this
    omega
  rw [integral_gaussC_eq_gauss2 F hF, ← integral_pi_two _ _ hne (fun p ↦ F (F2 p))
    (hF.comp (by unfold F2; fun_prop))]
  apply integral_congr_ae
  filter_upwards [Lp.coeFn_smul (((√2 : ℝ) : ℂ)⁻¹) (zL n i),
    MemLp.coeFn_toLp (memLp_zc n i)] with x he hz
  rw [he, Pi.smul_apply, smul_eq_mul, zL, hz]
  congr 1
  simp [F2, div_eq_inv_mul, zc, Complex.ext_iff]

private lemma clipped_point (z h : ℂ) (hh : ‖h‖ ≤ 1) :
    1 - ‖h‖ ^ 2 ≤ 33/5 * (‖z‖ - (conj z * h).re) + cut ‖z‖ := by
  have hh' : (conj z * h).re ≤ ‖z‖ * ‖h‖ := by
    simpa [norm_mul] using Complex.re_le_norm (conj z * h)
  unfold cut
  rcases le_total 0 (1 - 33/10 * ‖z‖) with h₀ | h₀
  · rw [max_eq_left h₀]
    linarith only [hh', sq_nonneg (‖h‖ - 33/10 * ‖z‖)]
  · rw [max_eq_right h₀]
    linarith only [hh', sq_nonneg (1 - ‖h‖),
      mul_nonneg (neg_nonneg.mpr h₀) (sub_nonneg.mpr hh)]

private lemma sq_norm_integral {n : ℕ} (h : L2G n) :
    ∫ x, ‖h x‖ ^ 2 ∂(stdGaussian (n + n)) = ‖h‖ ^ 2 := by
  have hsq := inner_self_eq_norm_sq_to_K (𝕜 := ℂ) h
  rw [inner_L2] at hsq
  have hi : ∫ x, conj (h x) * h x ∂(stdGaussian (n + n)) =
      ((∫ x, ‖h x‖ ^ 2 ∂(stdGaussian (n + n)) : ℝ) : ℂ) := by
    rw [← integral_complex_ofReal]
    congr 1
    ext x
    rw [Complex.conj_mul']
    push_cast
    rfl
  rw [hi] at hsq
  exact Complex.ofReal_injective (by rw [Complex.ofReal_pow]; exact hsq)

/-- A clipped linear test bounds the full half-difference energy, including
the part outside the first and third chaoses. -/
theorem energy_clip {n : ℕ} (Z h : L2G n)
    (hlaw : ∀ F : ℂ → ℝ, Continuous F →
      ∫ x, F (Z x) ∂(stdGaussian (n+n)) = ∫ z, F z ∂gaussC)
    (hm : ∫ x, ‖Z x‖ ∂(stdGaussian (n+n)) = √π/2)
    (hh : ∀ᵐ x ∂(stdGaussian (n+n)), ‖h x‖ ≤ 1) :
    1 - ‖h‖ ^ 2 ≤ 33/5 * (√π/2 - (inner ℂ Z h).re) + 50/3267 := by
  have hi : Integrable (fun x ↦ cut ‖Z x‖) (stdGaussian (n+n)) := by
    refine (integrable_const (1 : ℝ)).mono'
      (cut_cont.comp_aestronglyMeasurable (Lp.aestronglyMeasurable Z).norm) ?_
    filter_upwards with x
    rw [Real.norm_eq_abs, abs_of_nonneg (show 0 ≤ cut ‖Z x‖ from sq_nonneg _)]
    exact cut_le_one (norm_nonneg _)
  have hz : Integrable (fun x ↦ conj (Z x) * h x) (stdGaussian (n+n)) := by
    simpa only [RCLike.inner_apply'] using L2.integrable_inner (𝕜 := ℂ) Z h
  have hall := integral_mono_ae
    ((integrable_const (1 : ℝ)).sub (Lp.memLp h).norm.integrable_sq)
    (((((Lp.memLp Z).integrable one_le_two).norm.sub hz.re).const_mul (33/5)).add hi)
    (hh.mono fun x hx ↦ clipped_point (Z x) (h x) hx)
  simp only [Pi.add_apply, Pi.sub_apply] at hall
  rw [integral_sub (integrable_const _) (Lp.memLp h).norm.integrable_sq, integral_const,
    probReal_univ, one_smul, sq_norm_integral, integral_add _ hi, integral_const_mul,
    integral_sub ((Lp.memLp Z).integrable one_le_two).norm hz.re, hm,
    hlaw (fun z ↦ cut ‖z‖) (cut_cont.comp continuous_norm)] at hall
  · rw [integral_re hz] at hall
    rw [inner_L2]
    exact hall.trans (add_le_add le_rfl cut_budget)
  · exact ((((Lp.memLp Z).integrable one_le_two).norm.sub hz.re).const_mul _)

end Grothe.LowerAnalytic.HalfTilt
