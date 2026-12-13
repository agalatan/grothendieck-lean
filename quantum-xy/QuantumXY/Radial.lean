import QuantumXY.Tilt
import QuantumXY.Angle

/-! Separating radius and direction in an independent pair of projections. -/
noncomputable section
namespace QuantumXY.Gaussian
open Real MeasureTheory Set
open scoped ComplexConjugate

lemma nonzero : ∀ᵐ x ∂gaussC, x ≠ 0 := by
  have he : gaussC.real {0} = 0 := by
    rw [← integral_indicator_one (measurableSet_singleton (0 : ℂ)),
      integral_gaussC_eq_volume (Set.indicator ({0} : Set ℂ) 1) (measurable_one.indicator (measurableSet_singleton _))]
    apply integral_eq_zero_of_ae
    filter_upwards [volume.ae_ne (0 : ℂ)] with x hx
    simp [hx]
  have hz : gaussC {0} = 0 := (measureReal_eq_zero_iff (measure_ne_top _ _)).mp he
  simpa [ae_iff] using hz

def radius (n : ℕ) := ∫ x : ℂ, ‖x‖^n ∂gaussC

lemma radius_even (k : ℕ) : radius (2*k) = k.factorial := by
  unfold radius
  simp_rw [pow_mul,← Complex.normSq_eq_norm_sq]
  exact integral_normSq_pow_eq k

lemma radius_odd (k : ℕ) : radius (2*k+1) = Real.Gamma ((k:ℝ)+3/2) :=
  integral_norm_odd_pow k

lemma radius_pos (n : ℕ) : 0 < radius n := by
  rcases Nat.even_or_odd n with ⟨k,h⟩ | ⟨k,h⟩
  · rw [h,← two_mul,radius_even]
    positivity
  rw [h,radius_odd]
  exact Real.Gamma_pos_of_pos (by positivity)

lemma radius_integrable (n : ℕ) : Integrable (fun z : ℂ => ‖z‖^n) gaussC :=
  Integrable.of_integral_ne_zero (radius_pos n).ne'

lemma polar_cos (p : ℝ × ℝ) (hp : p ∈ Ioi (0 : ℝ) ×ˢ Ioo (-π) π) :
    cosine 1 (Complex.polarCoord.symm p) = Real.cos p.2 := by
  have h : 0 < p.1 := hp.1
  rw [cosine,norm_one,one_mul,norm_polarCoord_symm_of_mem hp,Complex.inner,
    Complex.polarCoord_symm_apply]
  simp [ne_of_gt h,-Complex.ofReal_cos]

lemma radial_angle (n k : ℕ) :
    (∫ y : ℂ, ‖y‖^n * |cosine 1 y|^k ∂gaussC) = radius n * circle k := by
  have hf : Measurable (fun y : ℂ => ‖y‖^n * |cosine 1 y|^k) :=
    (measurable_norm.pow_const _).mul
      ((continuous_abs.measurable.comp (cosine_meas.comp (measurable_const.prodMk measurable_id))).pow_const _)
  rw [integral_gaussC_polar _ hf]
  have hp : ∀ p ∈ Ioi (0 : ℝ) ×ˢ Ioo (-π) π,
      p.1 * (π⁻¹ * Real.exp (-p.1 ^ 2)) *
        (‖Complex.polarCoord.symm p‖^n * |cosine 1 (Complex.polarCoord.symm p)|^k) =
        (π⁻¹ * (p.1 * Real.exp (-p.1 ^ 2) * p.1^n)) * |Real.cos p.2|^k := by
    intro p h
    rw [norm_polarCoord_symm_of_mem h,polar_cos p h]
    ring
  have he := setIntegral_prod_mul (μ := volume) (ν := volume)
    (fun r : ℝ => π⁻¹ * (r * Real.exp (-r ^ 2) * r^n)) (fun θ : ℝ => |Real.cos θ|^k)
    (Ioi 0) (Ioo (-π) π)
  beta_reduce at he
  rw [setIntegral_congr_fun (measurableSet_Ioi.prod measurableSet_Ioo) hp,
    Measure.volume_eq_prod,he,integral_const_mul,circle_eq,radius,
    integral_gaussC_radial (fun r => r ^ n) (by fun_prop)]
  field_simp

lemma rotate_cos {x : ℂ} (hx : x ≠ 0) (y : ℂ) :
    cosine x ((‖x‖⁻¹ • x) * y) = cosine 1 y := by
  have hn := norm_pos_iff.mpr hx
  have hc : ‖‖x‖⁻¹ • x‖ = 1 := by simp [hx]
  rw [cosine,cosine,norm_mul,hc,norm_one,one_mul,Complex.inner,Complex.inner]
  have he : (‖x‖⁻¹ • x) * y * conj x = ‖x‖ • y := by
    rw [smul_mul_assoc,smul_mul_assoc,mul_right_comm,Complex.mul_conj,Complex.normSq_eq_norm_sq]
    simp only [Complex.real_smul,Complex.ofReal_pow,Complex.ofReal_inv]
    field_simp
  rw [he]
  simp only [Complex.smul_re,smul_eq_mul,map_one,mul_one]
  rw [mul_div_mul_left _ _ hn.ne']

lemma radial_pair (n k : ℕ) :
    (∫ p, (‖p.1‖^n * ‖p.2‖^n) * |cosine p.1 p.2|^k ∂mu2) =
      radius n ^ 2 * circle k := by
  have hi : Integrable (fun p : ℂ × ℂ => (‖p.1‖^n * ‖p.2‖^n) * |cosine p.1 p.2|^k) mu2 := by
    refine ((radius_integrable n).mul_prod (radius_integrable n)).mono'
      (Measurable.aestronglyMeasurable (((measurable_fst.norm.pow_const n).mul (measurable_snd.norm.pow_const n)).mul
        ((continuous_abs.measurable.comp cosine_meas).pow_const k))) (Filter.Eventually.of_forall fun p => ?_)
    rw [Real.norm_of_nonneg (by positivity)]
    exact mul_le_of_le_one_right (by positivity)
      (pow_le_one₀ (abs_nonneg _) (cosine_le _ _))
  rw [integral_prod _ hi, sq,mul_assoc]
  conv_rhs => lhs; unfold radius
  rw [← integral_mul_const]
  apply integral_congr_ae
  filter_upwards [nonzero] with x hx
  have hc : ‖‖x‖⁻¹ • x‖ = 1 := by simp [hx]
  rw [← integral_rot_gaussC _ hc (fun y => (‖x‖^n*‖y‖^n) * |cosine x y|^k)]
  simp only [norm_mul,hc,one_mul,rotate_cos hx,mul_assoc]
  rw [integral_const_mul,radial_angle]

end QuantumXY.Gaussian
