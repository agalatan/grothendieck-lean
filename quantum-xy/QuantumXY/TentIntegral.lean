import QuantumXY.TentShape
import QuantumXY.Parity

/-! Pairing opposite Gaussian samples removes the angular bias from a
lower bound on the positive part of each profile increment. -/
noncomputable section
namespace QuantumXY.Gaussian
open Real MeasureTheory Set

private lemma paired_circle (L : ℝ) :
    (∫ θ in Ioo (-π) π, paired L (cos θ)) = 4 * ∫ θ in (0:ℝ)..π/2, paired L (cos θ) := by
  let f := fun θ : ℝ => paired L (cos θ)
  have hc : Continuous f := (paired_cont L).comp continuous_cos
  have hi := hc.intervalIntegrable (μ := volume)
  have he : (∫ θ in (-π)..0, f θ) = ∫ θ in (0 : ℝ)..π, f θ := by
    simpa [f] using (intervalIntegral.integral_comp_neg (a := 0) (b := π) f).symm
  have hr : (∫ θ in π/2..π, f θ) = ∫ θ in (0 : ℝ)..π/2, f θ := by
    simpa only [f,Real.cos_pi_sub,paired_neg,sub_zero,show π-π/2 = π/2 by ring] using
      (intervalIntegral.integral_comp_sub_left (a := 0) (b := π/2) f π).symm
  change (∫ θ in Ioo (-π) π, f θ) = 4 * ∫ θ in (0:ℝ)..π/2, f θ
  rw [← integral_Ioc_eq_integral_Ioo,← intervalIntegral.integral_of_le (by linarith [Real.pi_pos] :
    -π ≤ π),← intervalIntegral.integral_add_adjacent_intervals (hi (-π) 0) (hi 0 π),he,
    ← intervalIntegral.integral_add_adjacent_intervals (hi 0 (π/2)) (hi (π/2) π),hr]
  ring

set_option maxHeartbeats 650000 in
private lemma paired_radial (L : ℝ) :
    (∫ y : ℂ, paired L (cosine 1 y) ∂gaussC) =
      2/π * ∫ θ in (0:ℝ)..π/2, paired L (cos θ) := by
  have hf : Measurable (fun y : ℂ => paired L (cosine 1 y)) :=
    (paired_cont L).measurable.comp (cosine_meas.comp (measurable_const.prodMk measurable_id))
  rw [integral_gaussC_polar _ hf]
  have hp : ∀ p ∈ Ioi (0 : ℝ) ×ˢ Ioo (-π) π,
      p.1 * (π⁻¹ * Real.exp (-p.1 ^ 2)) * paired L (cosine 1 (Complex.polarCoord.symm p)) =
        (π⁻¹ * (p.1 * Real.exp (-p.1 ^ 2) * 1)) * paired L (Real.cos p.2) := by
    intro p h
    rw [polar_cos p h]
    ring
  have he := setIntegral_prod_mul (μ := volume) (ν := volume)
    (fun r : ℝ => π⁻¹ * (r * Real.exp (-r ^ 2) * 1)) (fun θ : ℝ => paired L (cos θ))
    (Ioi 0) (Ioo (-π) π)
  beta_reduce at he
  have hn := integral_gaussC_radial (fun _ => 1) measurable_const
  rw [integral_const,probReal_univ,one_smul] at hn
  rw [setIntegral_congr_fun (measurableSet_Ioi.prod measurableSet_Ioo) hp,
    Measure.volume_eq_prod,he,integral_const_mul,paired_circle]
  rw [show (∫ r in Ioi (0:ℝ), r*exp (-r^2)*1) = 1/2 by linarith only [hn]]
  ring

private lemma independent_pair {L : ℝ} (hl : 0 < L) (hu : L ≤ 3/5) :
    L*(1 + 2189/8000*L)/π ≤ ∫ p, paired L (cosine p.1 p.2) ∂mu2 := by
  have hi : Integrable (fun p : ℂ × ℂ => paired L (cosine p.1 p.2)) mu2 :=
    bounded_integral ((paired_cont L).measurable.comp cosine_meas) fun p => by
      rw [abs_of_nonneg (show 0 ≤ paired L _ from Real.sqrt_nonneg _)]
      exact paired_le hl (by linarith) _
  rw [integral_prod _ hi]
  have hh : (fun x : ℂ => ∫ y, paired L (cosine x y) ∂gaussC) =ᵐ[gaussC]
      (fun _ => 2/π * ∫ θ in (0:ℝ)..π/2, paired L (cos θ)) := by
    filter_upwards [nonzero] with x hx
    have hc : ‖‖x‖⁻¹ • x‖ = 1 := by simp [hx]
    rw [← integral_rot_gaussC _ hc (fun y => paired L (cosine x y))]
    simp only [rotate_cos hx,paired_radial]
  rw [integral_congr_ae hh,integral_const,probReal_univ,one_smul]
  exact le_trans (le_of_eq (by ring)) (mul_le_mul_of_nonneg_left (paired_int hl hu)
    (by positivity : 0 ≤ 2/π))

private lemma paired_kernel (t L : ℝ) (p : ℂ × ℂ) :
    2 * paired L (cosine p.1 p.2) ≤ kernel t p * wedge L (cosine p.1 p.2) +
      kernel (-t) p * wedge L (cosine p.1 (-p.2)) := by
  have he : cosine p.1 (-p.2) = -cosine p.1 p.2 := by
    rw [cosine,inner_neg_right,norm_neg,neg_div,cosine]
  rw [he]
  have ha : 0 ≤ kernel t p * wedge L (cosine p.1 p.2) :=
    mul_nonneg (Real.exp_pos _).le (wedge_nonneg _ _)
  have hb : 0 ≤ kernel (-t) p * wedge L (-cosine p.1 p.2) :=
    mul_nonneg (Real.exp_pos _).le (wedge_nonneg _ _)
  have hi : kernel t p * kernel (-t) p = 1 := by
    rw [kernel,kernel,← exp_add,show 2*t*inner ℝ p.1 p.2 + 2*(-t)*inner ℝ p.1 p.2 = 0 by ring,
      exp_zero]
  have hm := Real.sq_sqrt (mul_nonneg (wedge_nonneg L (cosine p.1 p.2))
    (wedge_nonneg L (-cosine p.1 p.2)))
  unfold paired
  apply le_of_sq_le_sq _ (add_nonneg ha hb)
  have hg := congrArg (fun x => x * wedge L (cosine p.1 p.2) * wedge L (-cosine p.1 p.2)) hi
  linarith only [hm, hg, sq_nonneg (kernel t p * wedge L (cosine p.1 p.2) -
    kernel (-t) p * wedge L (-cosine p.1 p.2))]

lemma wedge_integrable {L : ℝ} (hl : 0 < L) (hu : L ≤ 3/5) (t : ℝ) :
    Integrable (fun p => wedge L (sample t p)) mu2 :=
  bounded_integral ((wedge_cont L).measurable.comp (sample_meas t)) fun p => by
    rw [abs_of_nonneg (wedge_nonneg _ _)]
    exact wedge_le hl (by linarith) _

private lemma opposite_kernel (t L : ℝ) (x : ℂ) :
    (∫ y, kernel (-t) (x,y) * wedge L (cosine x (-y)) ∂gaussC) =
      ∫ y, kernel t (x,y) * wedge L (cosine x y) ∂gaussC := by
  rw [← integral_rot_gaussC (-1) (by simp) (fun y => kernel t (x,y) * wedge L (cosine x y))]
  congr 1
  funext y
  rw [neg_one_mul,kernel,kernel,inner_neg_right,mul_neg,neg_mul,mul_neg]

private lemma kernel_wedge_integrable {s : ℝ} (L : ℝ) (hb : ∀ x, |wedge L x| ≤ 1)
    (hs : |s| < 1) (g : ℂ × ℂ → ℝ) (hg : Measurable g) :
    Integrable (fun p => kernel s p * wedge L (g p)) mu2 := by
  refine (integrable_kernel hs).mono'
    ((kernel_meas s).mul ((wedge_cont L).measurable.comp hg)).aestronglyMeasurable
    (Filter.Eventually.of_forall fun p => ?_)
  rw [Real.norm_eq_abs,abs_mul,abs_of_pos (show 0 < kernel s p from Real.exp_pos _)]
  exact mul_le_of_le_one_right (Real.exp_pos _).le (hb _)

set_option maxHeartbeats 650000 in
lemma wedge_lower {t L : ℝ} (ht : |t| ≤ 1) (hl : 0 < L) (hu : L ≤ 3/5) :
    (1-t^2) * (L*(1 + 2189/8000*L)/π) ≤ ∫ p, wedge L (sample t p) ∂mu2 := by
  rcases ht.eq_or_lt with h | h
  · rw [← sq_abs,h,one_pow,sub_self,zero_mul]
    exact integral_nonneg fun _ => wedge_nonneg _ _
  have hb (x : ℝ) : |wedge L x| ≤ 1 := by
    rw [abs_of_nonneg (wedge_nonneg _ _)]
    exact wedge_le hl (by linarith) _
  rw [tilt h (wedge_cont L).measurable (fun x _ => hb x)]
  apply mul_le_mul_of_nonneg_left _ (sub_nonneg.mpr (sq_lt h).le)
  refine (independent_pair hl hu).trans ?_
  have hi : Integrable (fun p : ℂ × ℂ => paired L (cosine p.1 p.2)) mu2 :=
    bounded_integral ((paired_cont L).measurable.comp cosine_meas) fun p => by
      rw [abs_of_nonneg (show 0 ≤ paired L _ from Real.sqrt_nonneg _)]
      exact paired_le hl (by linarith) _
  have hp := kernel_wedge_integrable L hb h _ cosine_meas
  have hg : Measurable (fun p : ℂ × ℂ => cosine p.1 (-p.2)) := by
    unfold cosine
    fun_prop
  have hm := kernel_wedge_integrable (s := -t) L hb (by rwa [abs_neg]) _ hg
  have he : (∫ p, kernel (-t) p * wedge L (cosine p.1 (-p.2)) ∂mu2) =
      ∫ p, kernel t p * wedge L (cosine p.1 p.2) ∂mu2 := by
    rw [integral_prod _ hm,integral_prod _ hp]
    congr 1
    funext x
    exact opposite_kernel t L x
  have hz := integral_mono (hi.const_mul 2) (hp.add hm) (paired_kernel t L)
  rw [integral_const_mul,integral_add' hp hm,he] at hz
  linarith only [hz]

end QuantumXY.Gaussian
