import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.MeasureTheory.Measure.Lebesgue.Integral
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.Deriv.Inv
import Mathlib.Analysis.Calculus.Deriv.Comp

/-!
# Second derivative of the absolute-value potential

Split the real integral at the moving zero. The contributions of
the moving boundary cancel in the first derivative, leaving twice
the cumulative distribution minus its total mass. A second derivative
then evaluates the density at the zero.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open MeasureTheory Set

noncomputable section

def cumulative (f : ℝ → ℝ) (s : ℝ) : ℝ := ∫ x in Iic s, f x

def imbalance (f : ℝ → ℝ) (s : ℝ) : ℝ := 2 * cumulative f s - ∫ x, f x

def potential (f : ℝ → ℝ) (c y : ℝ) : ℝ := -(∫ x, f x * |x/c+y|)

variable {f : ℝ → ℝ} {c : ℝ}

theorem cumulative_deriv (hf : Continuous f) (hi : Integrable f) (s : ℝ) :
    HasDerivAt (cumulative f) (f s) s := by
  have he : cumulative f = fun u => (∫ x in (0 : ℝ)..u, f x) + cumulative f 0 := by
    funext u
    exact sub_eq_iff_eq_add.mp (intervalIntegral.integral_Iic_sub_Iic hi.integrableOn hi.integrableOn)
  rw [he]
  exact (intervalIntegral.integral_hasDerivAt_right (hf.intervalIntegrable 0 s)
    (hf.stronglyMeasurableAtFilter _ _) hf.continuousAt).add_const _

theorem imbalance_zero (hi : Integrable f) (he : ∀ x, f (-x) = f x) : imbalance f 0 = 0 := by
  have h := integral_comp_neg_Ioi 0 f
  simp only [he, neg_zero] at h
  have hs := intervalIntegral.integral_Iic_add_Ioi (b := 0) hi.integrableOn hi.integrableOn
  rw [h] at hs
  unfold imbalance cumulative
  linarith only [hs]

theorem imbalance_deriv (hf : Continuous f) (hi : Integrable f) (c y : ℝ) :
    HasDerivAt (fun x => imbalance f (-c*x)) (-2*c*f (-c*y)) y := by
  have hd := (((cumulative_deriv hf hi (-c*y)).const_mul 2).sub_const
    (∫ x, f x)).comp y ((hasDerivAt_id' y).const_mul (-c))
  exact hd.congr_deriv (by ring)

theorem potential_eq (hi : Integrable f) (hj : Integrable (fun x => f x * x))
    (hc : 0 < c) (y : ℝ) :
    potential f c y = imbalance (fun x => f x * x) (-c*y) / c + y * imbalance f (-c*y) := by
  let G := fun x => f x * x / c + y * f x
  have hg : Integrable G := (hj.div_const c).add (hi.const_mul y)
  have he (x : ℝ) : |f x * (|x/c+y|)| = |G x| := by
    rw [abs_mul, abs_abs, ← abs_mul]
    congr 1
    unfold G
    ring
  have hfi : Integrable (fun x => f x * |x/c+y|) := by
    refine hg.norm.mono' (hi.1.mul (by fun_prop)) ?_
    exact Filter.Eventually.of_forall fun x => by simpa only [Real.norm_eq_abs] using (he x).le
  have hl : (∫ x in Iic (-c*y), f x * |x/c+y|) = -(∫ x in Iic (-c*y), G x) := by
    rw [← integral_neg]
    refine setIntegral_congr_fun measurableSet_Iic fun x hx => ?_
    have hx' : x/c ≤ -y := (div_le_iff₀ hc).mpr (by linarith only [mem_Iic.mp hx])
    rw [abs_of_nonpos (by linarith only [hx'] : x/c+y ≤ 0)]
    unfold G
    ring
  have hr : (∫ x in Ioi (-c*y), f x * |x/c+y|) = ∫ x in Ioi (-c*y), G x := by
    refine setIntegral_congr_fun measurableSet_Ioi fun x hx => ?_
    have hx' : -y ≤ x/c := (le_div_iff₀ hc).mpr (by linarith only [mem_Ioi.mp hx])
    rw [abs_of_nonneg (by linarith only [hx'] : 0 ≤ x/c+y)]
    unfold G
    ring
  have hs := intervalIntegral.integral_Iic_add_Ioi (b := -c*y) hg.integrableOn hg.integrableOn
  rw [potential, ← intervalIntegral.integral_Iic_add_Ioi (b := -c*y) hfi.integrableOn hfi.integrableOn, hl, hr,
    eq_sub_of_add_eq' hs]
  unfold G imbalance cumulative
  rw [integral_add (hj.div_const c).integrableOn (hi.const_mul y).integrableOn,
    integral_add (hj.div_const c) (hi.const_mul y)]
  simp only [integral_div, integral_const_mul]
  ring

theorem potential_deriv (hf : Continuous f) (hi : Integrable f)
    (hj : Integrable (fun x => f x * x)) (hc : 0 < c) (y : ℝ) :
    HasDerivAt (potential f c) (imbalance f (-c*y)) y := by
  rw [show potential f c = _ from funext (potential_eq hi hj hc)]
  have he := ((imbalance_deriv (hf.mul continuous_id') hj c y).div_const c).add
    ((hasDerivAt_id' y).mul (imbalance_deriv hf hi c y))
  exact he.congr_deriv (by simp only [Pi.mul_apply]; field_simp; ring)

end

end Grothe.LowerAnalytic.HalfTilt.SliceParam
