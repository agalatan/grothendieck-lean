import Grothe.LowerAnalytic.HalfTiltHolomorphicMean
import Grothe.LowerAnalytic.HalfTiltHolomorphicDecay
import Mathlib.Analysis.Calculus.FDeriv.Measurable
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus

/-!
# The integrated polarized identity

Pass to both ends of the reciprocal scale r = 1/Q. The interval derivative
is measurable as a derivative and bounded by an integrable Gaussian moment.
This allows the fundamental theorem of calculus without differentiating
a degenerate ellipse at the boundary.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

open Filter MeasureTheory MvPolynomial
open scoped ComplexConjugate Topology

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic.Flow

variable {n : ℕ} (f : Flow n) (h : f.test.Bounded) (hd : WDeg f.w 1 f.H)

private theorem continuous_val (P : MvPolynomial (Fin n) ℂ) (x : Sample n) :
    Continuous (fun q ↦ f.val P q x) := by
  refine (MvPolynomial.continuous_eval P).comp (continuous_pi fun i ↦ ?_)
  unfold Z ellipse major minor
  fun_prop

include h

theorem mean_one :
    Tendsto (fun r : ℝ ↦ ∫ x, f.G r⁻¹ x ∂law n) (𝓝[<] 1) (𝓝 (∫ x, f.G 1 x ∂law n)) := by
  have hi : Tendsto (fun r : ℝ ↦ r⁻¹) (𝓝[<] 1) (𝓝[>] 1) := by
    refine tendsto_nhdsWithin_iff.mpr ⟨?_, ?_⟩
    · simpa using (continuousAt_inv₀ (one_ne_zero : (1 : ℝ) ≠ 0)).tendsto.mono_left
        (nhdsWithin_le_nhds (s := Set.Iio 1))
    · filter_upwards [Ioo_mem_nhdsLT (zero_lt_one : (0 : ℝ) < 1)] with r hr
      exact (one_lt_inv₀ hr.1).mpr hr.2
  have hb : Regular (Set.Icc 1 2) f.G := f.regular_G h isCompact_Icc fun _ ht ↦ ht.1
  have hmem : ∀ᶠ t in 𝓝[>] (1 : ℝ), t ∈ Set.Icc (1 : ℝ) 2 := by
    filter_upwards [Ioo_mem_nhdsGT (one_lt_two : (1 : ℝ) < 2)] with t ht
    exact ⟨ht.1.le, ht.2.le⟩
  have hl : Tendsto (fun q ↦ ∫ x, f.G q x ∂law n) (𝓝[>] 1) (𝓝 (∫ x, f.G 1 x ∂law n)) := by
    refine hb.bound.tendsto_integral hmem hb.2 fun x ↦ ?_
    have hg : Continuous f.test.g :=
      continuous_iff_continuousAt.mpr fun t ↦ (f.test.first t).continuousAt
    have hp := f.continuous_val f.P x
    have hh := f.continuous_val f.H x
    have hc : ContinuousAt (fun q ↦ f.G q x) 1 := by
      unfold G Test.value factor p Flow.h
      fun_prop (disch := norm_num)
    exact hc.continuousWithinAt
  exact hl.comp hi

include hd

theorem mean_zero :
    Tendsto (fun r : ℝ ↦ ∫ x, f.G r⁻¹ x ∂law n) (𝓝[>] 0) (𝓝 0) := by
  obtain ⟨b, hb, hle⟩ := (f.scaled_G h hd).envelope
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
def density (r : ℝ) : ℂ := (r⁻¹ : ℝ) * (∫ x, f.source r⁻¹ x ∂law n)

theorem integrable_density : IntervalIntegrable f.density volume 0 1 := by
  rw [intervalIntegrable_iff_integrableOn_Ioc_of_le zero_le_one,
    integrableOn_Ioc_iff_integrableOn_Ioo]
  obtain ⟨b, hb, hle⟩ := (f.scaled_source h hd).envelope
  let F (r : ℝ) := ∫ x, f.G r⁻¹ x ∂law n
  have hi : IntegrableOn (fun _ : ℝ ↦ ∫ x, b x ∂law n) (Set.Ioo 0 1) volume :=
    integrableOn_const (by rw [Real.volume_Ioo]; exact ENNReal.ofReal_ne_top)
  refine Integrable.mono' hi ?_ ?_
  · refine (stronglyMeasurable_deriv F).aestronglyMeasurable.congr ?_
    filter_upwards [ae_restrict_mem measurableSet_Ioo] with r hr
    exact (f.mean_derivative h hr.1 hr.2).deriv
  · filter_upwards [ae_restrict_mem measurableSet_Ioo] with r hr
    have hq : 1 ≤ r⁻¹ := (one_le_inv₀ hr.1).mpr hr.2.le
    have he := norm_integral_le_of_norm_le hb (Eventually.of_forall (hle r⁻¹ hq))
    rw [integral_const_mul, sq, mul_assoc, norm_mul, Complex.norm_real, Real.norm_eq_abs,
      abs_of_pos (inv_pos.mpr hr.1)] at he
    exact (le_mul_of_one_le_left (norm_nonneg _) hq).trans he

/-- Polarized interpolation for every weighted cubic eigenpolynomial and
every insertion of weighted degree at most one. -/
theorem integrated :
    (∫ x, f.G 1 x ∂law n) = ∫ r in (0 : ℝ)..1, f.density r := by
  have hi := intervalIntegral.integral_eq_sub_of_hasDerivAt_of_tendsto
    (zero_lt_one : (0 : ℝ) < 1) (fun _ hr ↦ f.mean_derivative h hr.1 hr.2)
    (f.integrable_density h hd) (f.mean_zero h hd) (f.mean_one h)
  simpa only [sub_zero, density] using! hi.symm

omit h hd in
/-- The extra independent imaginary sample is absent at the real endpoint. -/
theorem real_endpoint :
    (∫ x, f.G 1 x ∂law n) = ∫ x, f.test.value 1
      (eval (fun i ↦ (x i : ℂ)) f.P) (eval (fun i ↦ (x i : ℂ)) f.H) ∂stdGaussian n := by
  let L (x : Fin n → ℝ) := f.test.value 1
    (eval (fun i ↦ (x i : ℂ)) f.P) (eval (fun i ↦ (x i : ℂ)) f.H)
  have he : f.G 1 = fun x ↦ L x.1 := by
    funext x
    have hz : f.Z 1 x = fun i ↦ (x.1 i : ℂ) := funext fun i ↦ ellipse_one _ _ _
    simp [G, L, Flow.h, p, val, hz, factor]
  rw [he, law, integral_fun_fst L]
  simp [L]

def liftedP (r : ℝ) (x : Sample n) : ℂ := (Real.sqrt r : ℂ)^3 * f.p r⁻¹ x
def liftedH (r : ℝ) (x : Sample n) : ℂ := Real.sqrt r * f.h r⁻¹ x
def liftedA (r : ℝ) (x : Sample n) : ℂ := (r : ℂ)^2 * f.A r⁻¹ x

omit h hd in
theorem density_eq {r : ℝ} (hr : 0 < r) :
    f.density r = (r : ℂ) * ∫ x, f.liftedH r x * conj (f.liftedA r x) *
      f.liftedP r x * f.test.kernel (‖f.liftedP r x‖^2) ∂law n := by
  rw [density, ← integral_const_mul, ← integral_const_mul]
  refine integral_congr_ae (Eventually.of_forall fun x ↦ ?_)
  have hnorm : ‖f.liftedP r x‖^2 = r^3 * ‖f.p r⁻¹ x‖^2 := by
    rw [liftedP, norm_mul, norm_pow, Complex.norm_real, Real.norm_eq_abs,
      abs_of_nonneg (Real.sqrt_nonneg _), mul_pow, ← pow_mul, Nat.mul_comm 3 2,
      pow_mul, Real.sq_sqrt hr.le]
  have hs : (Real.sqrt r : ℂ)^2 = (r : ℂ) := by
    rw [← Complex.ofReal_pow, Real.sq_sqrt hr.le]
  have hq := Complex.ofReal_ne_zero.mpr hr.ne'
  dsimp only
  rw [hnorm]
  simp only [source, liftedP, liftedA, liftedH, factor, inv_pow, inv_inv,
    Complex.ofReal_inv, Complex.ofReal_pow, map_mul, map_pow, Complex.conj_ofReal]
  rw [show (Real.sqrt r : ℂ)^3 = Real.sqrt r * (r : ℂ) by rw [← hs]; ring]
  field_simp
  ring_nf
  rw [hs]
  ring

/-- The inserted Gaussian identity in the normalized variables of (4).
The test kernel is 2g′ + s g″. -/
theorem polarized :
    (∫ x, f.test.value 1 (eval (fun i ↦ (x i : ℂ)) f.P)
      (eval (fun i ↦ (x i : ℂ)) f.H) ∂stdGaussian n) =
    ∫ r in (0 : ℝ)..1, (r : ℂ) * ∫ x, f.liftedH r x * conj (f.liftedA r x) *
      f.liftedP r x * f.test.kernel (‖f.liftedP r x‖^2) ∂law n := by
  rw [← f.real_endpoint, f.integrated h hd]
  refine intervalIntegral.integral_congr_uIoo ?_
  rw [Set.uIoo_of_lt (zero_lt_one : (0 : ℝ) < 1)]
  exact fun _ hr ↦ f.density_eq hr.1

end Grothe.LowerAnalytic.HalfTilt.Holomorphic.Flow
