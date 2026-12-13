import Mathlib.Analysis.SpecialFunctions.Gaussian.FourierTransform
import Mathlib.Probability.Distributions.Gaussian.Real
import Mathlib.MeasureTheory.Measure.CharacteristicFunction.Basic
import Mathlib.LinearAlgebra.Complex.FiniteDimensional
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.Analysis.SpecialFunctions.PolarCoord
import Mathlib.Analysis.SpecialFunctions.Gamma.Basic
import Mathlib.Tactic.LinearCombination

/-! The standard complex Gaussian used for the common random projection.
Adapted from the Gaussian measure and radial integrals in
`Grothe/Upper/Rounding/GaussianCore.lean` so this package needs only Mathlib.
Each real component has variance one half, which cancels on normalization. -/
namespace QuantumXY.Gaussian
open MeasureTheory ProbabilityTheory Complex Real Set Finset
open scoped Real ComplexConjugate InnerProductSpace NNReal ENNReal Nat
noncomputable section

abbrev gauss2 : Measure (ℝ × ℝ) := (gaussianReal 0 1).prod (gaussianReal 0 1)

def stdGaussian (d : ℕ) : Measure (Fin d → ℝ) := Measure.pi fun _ => gaussianReal 0 1

instance (d : ℕ) : IsProbabilityMeasure (stdGaussian d) := by unfold stdGaussian; infer_instance

lemma gaussianPDFReal_mul (x y : ℝ) :
    gaussianPDFReal 0 1 x * gaussianPDFReal 0 1 y = (2 * π)⁻¹ * Real.exp (-(x ^ 2 + y ^ 2) / 2) := by
  simp only [gaussianPDFReal_def, NNReal.coe_one, mul_one, sub_zero]
  have h : (√(2 * π))⁻¹ * (√(2 * π))⁻¹ = (2 * π)⁻¹ := by
    rw [← mul_inv, Real.mul_self_sqrt (by positivity)]
  rw [← h, show -(x ^ 2 + y ^ 2) / 2 = -x ^ 2 / 2 + -y ^ 2 / 2 by ring, Real.exp_add]; ring

lemma integral_gauss2_eq (F : ℝ × ℝ → ℝ) :
    ∫ p, F p ∂gauss2 = ∫ p : ℝ × ℝ, gaussianPDFReal 0 1 p.1 * gaussianPDFReal 0 1 p.2 * F p := by
  rw [gauss2, gaussianReal_of_var_ne_zero 0 one_ne_zero,
    MeasureTheory.prod_withDensity (measurable_gaussianPDF 0 1) (measurable_gaussianPDF 0 1),
    integral_withDensity_eq_integral_toReal_smul (by fun_prop)
      (Filter.Eventually.of_forall fun _ => ENNReal.mul_lt_top gaussianPDF_lt_top gaussianPDF_lt_top),
    ← Measure.volume_eq_prod]
  congr 1; ext p
  rw [ENNReal.toReal_mul, toReal_gaussianPDF, toReal_gaussianPDF, smul_eq_mul]

def toC (x : Fin 2 → ℝ) : ℂ := ((x 0 : ℂ) + (x 1 : ℂ) * Complex.I) / ((√2 : ℝ) : ℂ)

lemma continuous_toC : Continuous toC := by unfold toC; fun_prop

lemma measurable_toC : Measurable toC := continuous_toC.measurable

def gaussC : Measure ℂ := (stdGaussian 2).map toC

instance : IsProbabilityMeasure gaussC :=
  ⟨by rw [gaussC, Measure.map_apply measurable_toC MeasurableSet.univ, Set.preimage_univ, measure_univ]⟩

abbrev mu2 : Measure (ℂ × ℂ) := gaussC.prod gaussC

def toC' (p : ℝ × ℝ) : ℂ := ((p.1 : ℂ) + (p.2 : ℂ) * Complex.I) / ((√2 : ℝ) : ℂ)

lemma measurable_toC' : Measurable toC' := by unfold toC'; fun_prop

lemma gaussC_eq_map_gauss2 : gaussC = gauss2.map toC' := by
  have e : gauss2 = (stdGaussian 2).map MeasurableEquiv.finTwoArrow :=
    (measurePreserving_finTwoArrow (gaussianReal 0 1)).map_eq.symm
  rw [gaussC, e, Measure.map_map measurable_toC' MeasurableEquiv.finTwoArrow.measurable]
  congr 1

lemma dual_complex_apply (L : StrongDual ℝ ℂ) (z : ℂ) :
    L z = z.re * L 1 + z.im * L Complex.I := by
  conv_lhs => rw [← Complex.re_add_im z]
  rw [map_add, show (z.re : ℂ) = z.re • (1 : ℂ) by simp,
    show (z.im : ℂ) * Complex.I = z.im • Complex.I by simp, map_smul, map_smul,
    smul_eq_mul, smul_eq_mul]

private def toCL : (Fin 2 → ℝ) →L[ℝ] ℂ :=
  LinearMap.toContinuousLinearMap
    { toFun := toC
      map_add' := fun x y => by simp [toC]; ring
      map_smul' := fun a x => by simp [toC]; ring }

private lemma charFunDual_real (L : StrongDual ℝ ℝ) :
    charFunDual (gaussianReal 0 1) L = Complex.exp (-((L 1 : ℝ) : ℂ) ^ 2 / 2) := by
  rw [charFunDual_eq_charFun_map_one, gaussianReal_map_continuousLinearMap, charFun_gaussianReal]
  simp [Real.toNNReal_of_nonneg (sq_nonneg (L 1)), neg_div]

lemma charFunDual_gaussC (L : StrongDual ℝ ℂ) :
    charFunDual gaussC L = Complex.exp (-(((L 1) ^ 2 + (L Complex.I) ^ 2 : ℝ) : ℂ) / 4) := by
  change charFunDual ((stdGaussian 2).map toCL) L = _
  rw [charFunDual_map, stdGaussian, charFunDual_pi, Fin.prod_univ_two,
    charFunDual_real, charFunDual_real, ← Complex.exp_add]
  have hs : (2 : ℝ)⁻¹ * √2 = (√2)⁻¹ := by
    field_simp
    nlinarith [Real.sq_sqrt (show (0 : ℝ) ≤ 2 by norm_num)]
  have h0 : (L.comp toCL |>.comp (.single ℝ (fun _ : Fin 2 => ℝ) 0)) 1 = L 1 / √2 := by
    change L (toC (Pi.single 0 1)) = _
    rw [dual_complex_apply]
    simp [toC, div_eq_mul_inv, mul_comm, hs]
  have h1 : (L.comp toCL |>.comp (.single ℝ (fun _ : Fin 2 => ℝ) 1)) 1 = L Complex.I / √2 := by
    change L (toC (Pi.single 1 1)) = _
    rw [dual_complex_apply]
    simp [toC, div_eq_mul_inv, mul_comm, hs]
  rw [h0, h1]
  congr 1
  have hs2 : (((√2 : ℝ) : ℂ) ^ 2) = 2 := by
    exact_mod_cast Real.sq_sqrt (show (0 : ℝ) ≤ 2 by norm_num)
  push_cast
  rw [div_pow, div_pow, hs2]
  ring

private def rotCL (c : ℂ) : ℂ →L[ℝ] ℂ :=
  LinearMap.toContinuousLinearMap
    { toFun := fun z => c * z
      map_add' := fun x y => by ring
      map_smul' := fun r x => by simp; ring }

theorem map_rot_gaussC (c : ℂ) (hc : ‖c‖ = 1) : gaussC.map (fun z => c * z) = gaussC := by
  change gaussC.map (rotCL c) = gaussC
  apply Measure.ext_of_charFunDual
  ext L
  rw [charFunDual_map, charFunDual_gaussC, charFunDual_gaussC]
  simp only [ContinuousLinearMap.comp_apply, rotCL,
    LinearMap.coe_toContinuousLinearMap', LinearMap.coe_mk, AddHom.coe_mk, mul_one]
  have hn : c.re ^ 2 + c.im ^ 2 = 1 := by
    have h0 : Complex.normSq c = 1 := by rw [Complex.normSq_eq_norm_sq, hc, one_pow]
    rw [Complex.normSq_apply] at h0; linarith
  have he : (L c) ^ 2 + (L (c * Complex.I)) ^ 2 = (L 1) ^ 2 + (L Complex.I) ^ 2 := by
    rw [dual_complex_apply L c, dual_complex_apply L (c * Complex.I)]
    simp only [Complex.mul_re, Complex.mul_im, Complex.I_re, Complex.I_im, mul_zero, mul_one,
      zero_sub, add_zero]
    linear_combination ((L 1) ^ 2 + (L Complex.I) ^ 2) * hn
  congr 1; push_cast
  have heC : (L c : ℂ) ^ 2 + (L (c * Complex.I) : ℂ) ^ 2 =
      (L 1 : ℂ) ^ 2 + (L Complex.I : ℂ) ^ 2 := by exact_mod_cast he
  linear_combination -(1 / 4 : ℂ) * heC

theorem integral_rot_gaussC {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] (c : ℂ)
    (hc : ‖c‖ = 1) (f : ℂ → E) : ∫ z, f (c * z) ∂gaussC = ∫ z, f z ∂gaussC := by
  have hc0 : c ≠ 0 := by rintro rfl; simp at hc
  let e : ℂ ≃ᵐ ℂ :=
    { toFun := fun z => c * z, invFun := fun z => c⁻¹ * z,
      left_inv := fun z => by simp [hc0], right_inv := fun z => by simp [hc0],
      measurable_toFun := measurable_const.mul measurable_id,
      measurable_invFun := measurable_const.mul measurable_id }
  have := integral_map_equiv e f (μ := gaussC)
  rw [show (⇑e) = fun z => c * z from rfl, map_rot_gaussC c hc] at this
  exact this.symm

theorem integral_gaussC_eq_volume (F : ℂ → ℝ) (hF : Measurable F) :
    ∫ z, F z ∂gaussC = ∫ z : ℂ, (π⁻¹ * Real.exp (-Complex.normSq z)) * F z := by
  rw [gaussC_eq_map_gauss2, integral_map measurable_toC'.aemeasurable hF.aestronglyMeasurable,
    integral_gauss2_eq]
  have e2 : ∫ p : ℝ × ℝ, gaussianPDFReal 0 1 p.1 * gaussianPDFReal 0 1 p.2 * F (toC' p)
      = ∫ z : ℂ, gaussianPDFReal 0 1 z.re * gaussianPDFReal 0 1 z.im * F (toC' (z.re, z.im)) := by
    rw [← Complex.volume_preserving_equiv_real_prod.symm.integral_comp
      Complex.measurableEquivRealProd.symm.measurableEmbedding]
    rfl
  rw [e2]
  have e3 := Measure.integral_comp_smul (μ := (volume : Measure ℂ))
    (fun z : ℂ => gaussianPDFReal 0 1 z.re * gaussianPDFReal 0 1 z.im * F (toC' (z.re, z.im))) √2
  rw [Complex.finrank_real_complex] at e3
  have hs : (√2 : ℝ) ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  rw [hs] at e3
  have e4 : ∀ w : ℂ, gaussianPDFReal 0 1 ((√2 : ℝ) • w).re * gaussianPDFReal 0 1 ((√2 : ℝ) • w).im
      * F (toC' (((√2 : ℝ) • w).re, ((√2 : ℝ) • w).im))
      = (2 * π)⁻¹ * Real.exp (-Complex.normSq w) * F w := by
    intro w
    have h2 : (√2 : ℝ) ≠ 0 := by positivity
    have ht : toC' (((√2 : ℝ) • w).re, ((√2 : ℝ) • w).im) = w := by
      unfold toC'
      apply Complex.ext <;> simp [Complex.div_re, Complex.div_im, Complex.normSq_ofReal] <;>
        field_simp <;> rw [hs] <;> ring
    rw [ht, gaussianPDFReal_mul]
    congr 2
    simp only [Complex.smul_re, Complex.smul_im, smul_eq_mul, Complex.normSq_apply]
    rw [mul_pow, mul_pow, hs]; ring_nf
  simp_rw [e4] at e3
  have e5 : ∫ z : ℂ, π⁻¹ * Real.exp (-Complex.normSq z) * F z
      = 2 * ∫ w : ℂ, (2 * π)⁻¹ * Real.exp (-Complex.normSq w) * F w := by
    rw [← integral_const_mul]
    congr 1; funext w; field_simp
  rw [e5, e3, smul_eq_mul]
  norm_num; ring

theorem integral_gaussC_polar (F : ℂ → ℝ) (hF : Measurable F) :
    ∫ z, F z ∂gaussC = ∫ p in Ioi (0 : ℝ) ×ˢ Ioo (-π) π,
      p.1 * (π⁻¹ * Real.exp (-p.1 ^ 2)) * F (Complex.polarCoord.symm p) := by
  have hT : polarCoord.target = Ioi (0 : ℝ) ×ˢ Ioo (-π) π := rfl
  rw [integral_gaussC_eq_volume F hF, ← Complex.integral_comp_polarCoord_symm, hT]
  congr 1; funext p
  rw [smul_eq_mul, Complex.normSq_eq_norm_sq, Complex.norm_polarCoord_symm, sq_abs]
  ring

lemma norm_polarCoord_symm_of_mem {p : ℝ × ℝ} (hp : p ∈ Ioi (0 : ℝ) ×ˢ Ioo (-π) π) :
    ‖Complex.polarCoord.symm p‖ = p.1 := by
  rw [Complex.norm_polarCoord_symm, abs_of_pos hp.1]

lemma integral_gaussC_radial (f : ℝ → ℝ) (hf : Measurable f) :
    ∫ z, f ‖z‖ ∂gaussC = 2 * ∫ r in Ioi (0 : ℝ), r * Real.exp (-r ^ 2) * f r := by
  rw [integral_gaussC_polar (fun z => f ‖z‖) (hf.comp measurable_norm)]
  have hp : ∀ p ∈ Ioi (0 : ℝ) ×ˢ Ioo (-π) π,
      p.1 * (π⁻¹ * Real.exp (-p.1 ^ 2)) * f ‖Complex.polarCoord.symm p‖
        = (π⁻¹ * (p.1 * Real.exp (-p.1 ^ 2) * f p.1)) * (1 : ℝ) := by
    intro p hp
    rw [norm_polarCoord_symm_of_mem hp]; ring
  have hprod := setIntegral_prod_mul (μ := volume) (ν := volume)
    (fun r : ℝ => π⁻¹ * (r * Real.exp (-r ^ 2) * f r)) (fun _ : ℝ => (1 : ℝ))
    (Ioi 0) (Ioo (-π) π)
  beta_reduce at hprod
  rw [setIntegral_congr_fun (measurableSet_Ioi.prod measurableSet_Ioo) hp,
    Measure.volume_eq_prod, hprod, integral_const_mul]
  have hangle : ∫ _θ in Ioo (-π) π, (1 : ℝ) = 2 * π := by
    simp only [integral_const, smul_eq_mul, mul_one, Measure.real,
      Measure.restrict_apply_univ, Real.volume_Ioo]
    rw [ENNReal.toReal_ofReal (by linarith [Real.pi_pos])]; ring
  rw [hangle]; field_simp

theorem integral_normSq_pow_eq (n : ℕ) :
    ∫ z : ℂ, Complex.normSq z ^ n ∂gaussC = n.factorial := by
  have heq : ∀ z : ℂ, Complex.normSq z ^ n = ‖z‖ ^ (2 * n) := fun z => by
    rw [Complex.normSq_eq_norm_sq, ← pow_mul]
  simp_rw [heq]
  rw [integral_gaussC_radial (fun r => r ^ (2 * n)) (by fun_prop),
    ← Real.Gamma_nat_eq_factorial n, Real.Gamma_eq_integral (by positivity)]
  conv_rhs => rw [← integral_comp_rpow_Ioi_of_pos (show (0 : ℝ) < 2 by norm_num)]
  rw [← integral_const_mul]
  refine setIntegral_congr_fun measurableSet_Ioi fun r hr => ?_
  have hp : (r ^ (2 : ℝ)) ^ ((n : ℝ) + 1 - 1) = r ^ (2 * n) := by
    rw [← rpow_mul hr.le, show (2 : ℝ) * ((n : ℝ) + 1 - 1) = ((2 * n : ℕ) : ℝ) by push_cast; ring]
    exact rpow_natCast _ _
  rw [hp]; norm_num [smul_eq_mul]; ring

theorem integral_norm_odd_pow (n : ℕ) :
    ∫ z : ℂ, ‖z‖ ^ (2 * n + 1) ∂gaussC = Real.Gamma ((n : ℝ) + 3 / 2) := by
  rw [integral_gaussC_radial (fun r => r ^ (2 * n + 1)) (by fun_prop),
    Real.Gamma_eq_integral (by positivity)]
  conv_rhs => rw [← integral_comp_rpow_Ioi_of_pos (show (0 : ℝ) < 2 by norm_num)]
  rw [← integral_const_mul]
  refine setIntegral_congr_fun measurableSet_Ioi fun r hr => ?_
  have hp : (r ^ (2 : ℝ)) ^ ((n : ℝ) + 3 / 2 - 1) = r ^ (2 * n + 1) := by
    rw [← rpow_mul hr.le,
      show (2 : ℝ) * ((n : ℝ) + 3 / 2 - 1) = ((2 * n + 1 : ℕ) : ℝ) by push_cast; ring]
    exact rpow_natCast _ _
  rw [hp]; norm_num [smul_eq_mul]; ring

end
end QuantumXY.Gaussian
