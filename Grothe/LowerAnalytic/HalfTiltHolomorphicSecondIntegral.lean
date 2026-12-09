import Grothe.LowerAnalytic.HalfTiltHolomorphicSecondMean
import Grothe.LowerAnalytic.HalfTiltHolomorphicIntegral
import Grothe.LowerAnalytic.HalfTiltHolomorphicStage

/-!
# Integrating the second insertion

Take H=A, the weighted sum of squares of the complex derivatives.
The endpoint and derivative both have linear decay in the reciprocal
scale. The resulting density is the squared modulus of stageA times
the second radial kernel.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

open MeasureTheory MvPolynomial Filter
open scoped ComplexConjugate Topology

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic.Flow

variable {n : ℕ} (f : Flow n) (h : f.test.Bounded) (hd : f.h = f.A)

include h hd in
theorem scaled_G₂ :
    Bound (Set.Ici 1) (fun q x ↦ (q : ℂ) * f.G₂ q x) := by
  refine ((f.scaled_A.mul f.scaled_square).mul (f.scaled_g h)).mono fun q hq x ↦ ?_
  have hpos : 0 < q := zero_lt_one.trans_le hq
  have hn := Complex.ofReal_ne_zero.mpr hpos.ne'
  simp only [G₂, G, Test.value, hd, factor, Complex.ofReal_inv, Complex.ofReal_pow,
    Complex.ofReal_mul, ← Complex.mul_conj']
  simp only [norm_mul, norm_div, norm_pow, Complex.norm_conj, norm_inv]
  have hq' := norm_ne_zero_iff.mpr hn
  exact le_of_eq (by field_simp)

include h hd in
theorem scaled_source₂ :
    Bound (Set.Ici 1) (fun q x ↦ (q : ℂ)^2 * f.source₂ q x) := by
  have hk : Bound (Set.Ici 1) (fun q x ↦
      (f.test.kernel₂ (factor q * ‖f.p q x‖^2) : ℂ)) := by
    have hs := f.scaled_square
    simp only [Test.kernel₂, Complex.ofReal_add, Complex.ofReal_mul, Complex.ofReal_ofNat]
    simp only [Complex.ofReal_mul] at hs
    exact ((Bound.const 2).mul (f.scaled_psi h)).add (hs.mul (f.scaled_kernel h))
  refine ((f.scaled_A.mul f.scaled_A.conj).mul hk).mono fun q hq x ↦ ?_
  have hpos : 0 < q := zero_lt_one.trans_le hq
  have hn := Complex.ofReal_ne_zero.mpr hpos.ne'
  simp only [source₂, hd, factor, Complex.ofReal_inv, Complex.ofReal_pow,
    map_div₀, map_pow, Complex.conj_ofReal]
  exact le_of_eq (congrArg norm (by field_simp))

private theorem continuous_val₂ (P : MvPolynomial (Fin n) ℂ) (x : Sample n) :
    Continuous (fun q ↦ f.val P q x) := by
  refine (MvPolynomial.continuous_eval P).comp (continuous_pi fun i ↦ ?_)
  unfold Z ellipse major minor
  fun_prop

include h

theorem mean_one₂ :
    Tendsto (fun r : ℝ ↦ ∫ x, f.G₂ r⁻¹ x ∂law n) (𝓝[<] 1) (𝓝 (∫ x, f.G₂ 1 x ∂law n)) := by
  have hi : Tendsto (fun r : ℝ ↦ r⁻¹) (𝓝[<] 1) (𝓝[>] 1) := by
    refine tendsto_nhdsWithin_iff.mpr ⟨?_, ?_⟩
    · simpa using (continuousAt_inv₀ (one_ne_zero : (1 : ℝ) ≠ 0)).tendsto.mono_left
        (nhdsWithin_le_nhds (s := Set.Iio 1))
    · filter_upwards [Ioo_mem_nhdsLT (zero_lt_one : (0 : ℝ) < 1)] with r hr
      exact (one_lt_inv₀ hr.1).mpr hr.2
  have hb : Regular (Set.Icc 1 2) f.G₂ := f.regular_G₂ h isCompact_Icc fun _ ht ↦ ht.1
  have hmem : ∀ᶠ t in 𝓝[>] (1 : ℝ), t ∈ Set.Icc (1 : ℝ) 2 := by
    filter_upwards [Ioo_mem_nhdsGT (one_lt_two : (1 : ℝ) < 2)] with t ht
    exact ⟨ht.1.le, ht.2.le⟩
  have hl : Tendsto (fun q ↦ ∫ x, f.G₂ q x ∂law n) (𝓝[>] 1) (𝓝 (∫ x, f.G₂ 1 x ∂law n)) := by
    refine hb.bound.tendsto_integral hmem hb.2 fun x ↦ ?_
    have hg : Continuous f.test.g :=
      continuous_iff_continuousAt.mpr fun t ↦ (f.test.first t).continuousAt
    have hp := f.continuous_val₂ f.P x
    have hh := f.continuous_val₂ f.H x
    have hc : ContinuousAt (fun q ↦ f.G₂ q x) 1 := by
      unfold G₂ G Test.value factor p Flow.h
      fun_prop (disch := norm_num)
    exact hc.continuousWithinAt
  exact hl.comp hi

include hd

theorem mean_zero₂ :
    Tendsto (fun r : ℝ ↦ ∫ x, f.G₂ r⁻¹ x ∂law n) (𝓝[>] 0) (𝓝 0) := by
  obtain ⟨b, hb, hle⟩ := (f.scaled_G₂ h hd).envelope
  have hlim : Tendsto (fun r : ℝ ↦ r * ∫ x, b x ∂law n) (𝓝[>] 0) (𝓝 0) := by
    have hr : Tendsto (fun r : ℝ ↦ r) (𝓝[>] 0) (𝓝 0) := tendsto_id.mono_left nhdsWithin_le_nhds
    simpa using hr.mul_const (∫ x, b x ∂law n)
  refine squeeze_zero_norm' ?_ hlim
  filter_upwards [Ioo_mem_nhdsGT (zero_lt_one : (0 : ℝ) < 1)] with r hr
  have hq : 1 ≤ r⁻¹ := (one_le_inv₀ hr.1).mpr hr.2.le
  have he := norm_integral_le_of_norm_le hb (Eventually.of_forall (hle r⁻¹ hq))
  rw [integral_const_mul, norm_mul, Complex.norm_real, Real.norm_eq_abs,
    abs_of_pos (inv_pos.mpr hr.1)] at he
  exact (inv_mul_le_iff₀ hr.1).mp he

/-- This is the actual derivative on the open interval. -/
def density₂ (r : ℝ) : ℂ := (r⁻¹ : ℝ) * (∫ x, f.source₂ r⁻¹ x ∂law n)

theorem integrable_density₂ : IntervalIntegrable f.density₂ volume 0 1 := by
  rw [intervalIntegrable_iff_integrableOn_Ioc_of_le zero_le_one,
    integrableOn_Ioc_iff_integrableOn_Ioo]
  obtain ⟨b, hb, hle⟩ := (f.scaled_source₂ h hd).envelope
  let F (r : ℝ) := ∫ x, f.G₂ r⁻¹ x ∂law n
  have hi : IntegrableOn (fun _ : ℝ ↦ ∫ x, b x ∂law n) (Set.Ioo 0 1) volume :=
    integrableOn_const (by rw [Real.volume_Ioo]; exact ENNReal.ofReal_ne_top)
  refine Integrable.mono' hi ?_ ?_
  · refine (stronglyMeasurable_deriv F).aestronglyMeasurable.congr ?_
    filter_upwards [ae_restrict_mem measurableSet_Ioo] with r hr
    exact (f.mean_derivative₂ h hr.1 hr.2).deriv
  · filter_upwards [ae_restrict_mem measurableSet_Ioo] with r hr
    have hq : 1 ≤ r⁻¹ := (one_le_inv₀ hr.1).mpr hr.2.le
    have he := norm_integral_le_of_norm_le hb (Eventually.of_forall (hle r⁻¹ hq))
    rw [integral_const_mul, sq, mul_assoc, norm_mul, Complex.norm_real, Real.norm_eq_abs,
      abs_of_pos (inv_pos.mpr hr.1)] at he
    exact (le_mul_of_one_le_left (norm_nonneg _) hq).trans he

/-- The second insertion gives the weighted gradient-square measure. -/
theorem integrated₂ :
    (∫ x, f.G₂ 1 x ∂law n) = ∫ r in (0 : ℝ)..1, f.density₂ r := by
  have hi := intervalIntegral.integral_eq_sub_of_hasDerivAt_of_tendsto
    (zero_lt_one : (0 : ℝ) < 1) (fun _ hr ↦ f.mean_derivative₂ h hr.1 hr.2)
    (f.integrable_density₂ h hd) (f.mean_zero₂ h hd) (f.mean_one₂ h)
  simpa only [sub_zero, density₂] using! hi.symm

omit h in
theorem density₂_eq {r : ℝ} (hr : 0 < r) :
    f.density₂ r = ∫ x, ((‖f.stageA (r,x)‖^2 *
      f.test.kernel₂ (‖f.stageP (r,x)‖^2) : ℝ) : ℂ) ∂law n := by
  rw [density₂, ← integral_const_mul]
  refine integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_)
  dsimp only
  have hs : (Real.sqrt r : ℂ)^2 = (r : ℂ) := by
    rw [← Complex.ofReal_pow, Real.sq_sqrt hr.le]
  have hq := Complex.ofReal_ne_zero.mpr hr.ne'
  have hn : ‖f.stageP (r,x)‖^2 = r^3 * ‖f.p r⁻¹ x‖^2 := by
    simp only [stageP, liftedP]
    rw [norm_mul, norm_pow, Complex.norm_real, Real.norm_eq_abs,
      abs_of_nonneg (Real.sqrt_nonneg _), mul_pow, ← pow_mul, Nat.mul_comm 3 2,
      pow_mul, Real.sq_sqrt hr.le]
  rw [hn]
  simp only [source₂, hd, stageA, liftedA, factor, inv_pow, inv_inv,
    Complex.ofReal_inv, Complex.ofReal_pow, Complex.ofReal_mul, ← Complex.mul_conj',
    map_mul, map_pow, Complex.conj_ofReal]
  field_simp
  ring_nf
  rw [hs]
  ring

end Grothe.LowerAnalytic.HalfTilt.Holomorphic.Flow
