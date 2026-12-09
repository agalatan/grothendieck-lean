import Grothe.LowerAnalytic.HalfTiltHolomorphicExtend
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus

/-!
# Averaging a profile on a radial segment

The operation f ↦ ∫₀¹ f(z²v) dz preserves bounded C³ profiles.
Each derivative brings down two more powers of z. The identity
J + 2vJ′ = f follows by evaluating the derivative of z f(z²v).

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Holomorphic MeasureTheory Real Set Filter

noncomputable section

def average (n : ℕ) (f : ℝ → ℝ) (v : ℝ) := ∫ z in Ioc (0 : ℝ) 1, z^n * f (z^2*v)

variable {f g : ℝ → ℝ} {M : ℝ}

private theorem segment (n : ℕ) (hb : ∀ t, |f t| ≤ M) (v : ℝ) :
    ∀ᵐ z ∂volume.restrict (Ioc (0 : ℝ) 1), ‖z^n * f (z^2*v)‖ ≤ M := by
  filter_upwards [ae_restrict_mem measurableSet_Ioc] with z hz
  rw [Real.norm_eq_abs, abs_mul, abs_pow, abs_of_pos hz.1]
  exact (mul_le_of_le_one_left (abs_nonneg _) (pow_le_one₀ hz.1.le hz.2)).trans (hb _)

theorem average_bound (n : ℕ) (hb : ∀ t, |f t| ≤ M) (v : ℝ) : |average n f v| ≤ M := by
  have hu : (volume.restrict (Ioc (0 : ℝ) 1)).real univ = 1 := by
    simp [Measure.real, Measure.restrict_apply, Real.volume_Ioc]
  simpa only [average, Real.norm_eq_abs, hu, mul_one] using
    (norm_integral_le_of_norm_le_const (segment n hb v))

theorem average_continuous (n : ℕ) (hf : Continuous f) :
    Continuous (average n f) := by
  have he : average n f = fun v => ∫ z in (0 : ℝ)..1, z^n * f (z^2*v) := by
    funext v
    rw [average, intervalIntegral.integral_of_le zero_le_one]
  rw [he]
  exact intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
    (f := fun v z : ℝ => z^n * f (z^2*v)) (by unfold Function.uncurry; fun_prop) 0 1

theorem average_deriv (n : ℕ) (hd : ∀ t, HasDerivAt f (g t) t)
    (hg : Continuous g) (hb : ∀ t, |g t| ≤ M) (v : ℝ) :
    HasDerivAt (average n f) (average (n+2) g v) v := by
  have hf : Continuous f := continuous_iff_continuousAt.mpr fun t => (hd t).continuousAt
  have hi : IntegrableOn (fun z : ℝ => z^n * f (z^2*v)) (Ioc 0 1) :=
    (show Continuous (fun z : ℝ => z^n * f (z^2*v)) by fun_prop).integrableOn_Icc.mono_set
      Ioc_subset_Icc_self
  refine (hasDerivAt_integral_of_dominated_loc_of_deriv_le
    (F := fun u z : ℝ => z^n * f (z^2*u)) (F' := fun u z : ℝ => z^(n+2) * g (z^2*u))
    (μ := volume.restrict (Ioc 0 1)) (bound := fun _ => M) (s := univ) univ_mem
    (Eventually.of_forall fun _ => by fun_prop) hi (by fun_prop) ?_
    (integrable_const _) ?_).2
  · filter_upwards [ae_restrict_mem measurableSet_Ioc] with z hz u _
    rw [Real.norm_eq_abs, abs_mul, abs_pow, abs_of_pos hz.1]
    exact (mul_le_of_le_one_left (abs_nonneg _) (pow_le_one₀ hz.1.le hz.2)).trans (hb _)
  · filter_upwards with z u _
    have hc := ((hd (z^2*u)).comp u ((hasDerivAt_id' u).const_mul (z^2))).const_mul (z^n)
    exact hc.congr_deriv (by rw [pow_add]; ring)

theorem average_identity (hd : ∀ t, HasDerivAt f (g t) t) (hg : Continuous g) (v : ℝ) :
    average 0 f v + 2*v*average 2 g v = f v := by
  have hf : Continuous f := continuous_iff_continuousAt.mpr fun t => (hd t).continuousAt
  have he (z : ℝ) : HasDerivAt (fun x => x * f (x^2*v))
      (f (z^2*v) + 2*v*(z^2*g (z^2*v))) z := by
    have hu := (hasDerivAt_id' z).mul ((hd (z^2*v)).comp z ((hasDerivAt_pow 2 z).mul_const v))
    refine hu.congr_deriv ?_
    simp only [Function.comp_apply, Nat.reduceSub, pow_one, Nat.cast_ofNat]
    ring
  have hi := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := 1)
    (fun z _ => he z) (Continuous.intervalIntegrable (by fun_prop) _ _)
  have hc : Continuous (fun z : ℝ => f (z^2*v)) := by fun_prop
  have hj : Continuous (fun z : ℝ => 2*v*(z^2*g (z^2*v))) := by fun_prop
  rw [intervalIntegral.integral_of_le zero_le_one,
    integral_add (hc.integrableOn_Icc.mono_set Ioc_subset_Icc_self)
      (hj.integrableOn_Icc.mono_set Ioc_subset_Icc_self), integral_const_mul] at hi
  simpa only [average, pow_zero, one_mul, one_pow, zero_mul, sub_zero] using hi

def averageProfile (p : Profile) : Profile where
  h := average 0 p.h
  d := average 2 p.d
  d₂ := average 4 p.d₂
  d₃ := average 6 p.d₃
  first := average_deriv 0 p.first
    (continuous_iff_continuousAt.mpr fun t => (p.second t).continuousAt) p.b₁
  second := average_deriv 2 p.second
    (continuous_iff_continuousAt.mpr fun t => (p.third t).continuousAt) p.b₂
  third := average_deriv 4 p.third p.cont p.b₃
  cont := average_continuous 6 p.cont
  bound := p.bound
  b₀ := average_bound 0 p.b₀
  b₁ := average_bound 2 p.b₁
  b₂ := average_bound 4 p.b₂
  b₃ := average_bound 6 p.b₃

end

end Grothe.LowerAnalytic.HalfTilt.SliceParam
