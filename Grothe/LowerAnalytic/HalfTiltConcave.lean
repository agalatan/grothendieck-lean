import Mathlib.Analysis.Convex.Function
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.Tactic.Linarith

/-!
# A distribution criterion for concavity in squared radius

The increase of the expected maximum from radius `s` to radius `t` is
the area under the distribution function on that interval. If the ratio
of this function to the radius decreases, comparison with a line through
the origin gives a supporting line in the squared radius.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Set

variable {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω} [IsProbabilityMeasure μ]
  {X : Ω → ℝ}

private theorem max_increment (hi : Integrable X μ) (hm : Measurable X)
    {s t : ℝ} (hst : s ≤ t) :
    (∫ x, max (X x) t ∂μ) - (∫ x, max (X x) s ∂μ) =
      ∫ r in s..t, μ.real {x | X x ≤ r} := by
  let D : Set (Ω × ℝ) := {p | X p.1 ≤ p.2}
  let f (x : Ω) (r : ℝ) := D.indicator (fun _ => (1 : ℝ)) (x, r)
  have hD : MeasurableSet D := measurableSet_le (hm.comp measurable_fst) measurable_snd
  have hf : Integrable (Function.uncurry f) (μ.prod (volume.restrict (Ico s t))) :=
    (integrable_const (1 : ℝ)).indicator hD
  have hleft (x : Ω) : (∫ r in Ico s t, f x r) = max (X x) t - max (X x) s := by
    have he : f x = (Ici (X x)).indicator (fun _ => (1 : ℝ)) := by
      funext r
      simp only [f, D, indicator, mem_ofPred_eq, mem_Ici]
    have hset : Ico s t ∩ Ici (X x) = Ico (max (X x) s) t := by
      ext r
      simp only [mem_inter_iff, mem_Ico, mem_Ici, max_le_iff]
      tauto
    rw [he, setIntegral_indicator measurableSet_Ici, hset, setIntegral_const,
      smul_eq_mul, mul_one, Real.volume_real_Ico]
    simp only [max_def]
    split_ifs <;> linarith
  have hright (r : ℝ) : (∫ x, f x r ∂μ) = μ.real {x | X x ≤ r} := by
    have he : (fun x => f x r) = {x | X x ≤ r}.indicator (fun _ => (1 : ℝ)) := by
      funext x
      simp only [f, D, indicator, mem_ofPred_eq]
    rw [he, integral_indicator_const _ (measurableSet_le hm measurable_const),
      smul_eq_mul, mul_one]
  have hmax (r : ℝ) : Integrable (fun x => max (X x) r) μ := hi.sup (integrable_const r)
  rw [← integral_sub (hmax t) (hmax s), intervalIntegral.integral_of_le hst,
    ← integral_Ico_eq_integral_Ioc]
  simpa only [hleft, hright] using integral_integral_swap (f := f) hf

private theorem max_support (hi : Integrable X μ) (hm : Measurable X)
    (hscale : ∀ {s t : ℝ}, 0 < s → s ≤ t →
      s * μ.real {x | X x ≤ t} ≤ t * μ.real {x | X x ≤ s})
    {s t : ℝ} (hs : 0 ≤ s) (ht : 0 < t) :
    t * ((∫ x, max (X x) s ∂μ) - (∫ x, max (X x) t ∂μ)) ≤
      (s^2 - t^2)/2 * μ.real {x | X x ≤ t} := by
  let P (r : ℝ) := μ.real {x | X x ≤ r}
  have hP : Monotone P := fun _ _ h => measureReal_mono (fun _ hx => le_trans hx h)
  rcases le_total t s with h | h
  · have hc : (∫ r in t..s, t * P r) ≤ ∫ r in t..s, r * P t := by
      apply intervalIntegral.integral_mono_on_of_le_Ioo h (hP.intervalIntegrable.const_mul _)
        ((continuous_id.intervalIntegrable _ _).mul_const _)
      exact fun _ hr => hscale ht hr.1.le
    rw [intervalIntegral.integral_const_mul, intervalIntegral.integral_mul_const, integral_id] at hc
    rw [max_increment hi hm h]
    exact hc
  · have hc : (∫ r in s..t, r * P t) ≤ ∫ r in s..t, t * P r := by
      apply intervalIntegral.integral_mono_on_of_le_Ioo h
        ((continuous_id.intervalIntegrable _ _).mul_const _) (hP.intervalIntegrable.const_mul _)
      exact fun _ hr => hscale (hs.trans_lt hr.1) hr.2.le
    rw [intervalIntegral.integral_const_mul, intervalIntegral.integral_mul_const, integral_id,
      ← max_increment hi hm h] at hc
    unfold P at hc
    linarith only [hc]

/-- A nonincreasing ratio `P(X ≤ r) / r` on positive radii makes the expected
maximum with `√v` concave on the whole closed half-line. -/
theorem concave_max_sqrt (hi : Integrable X μ) (hm : Measurable X)
    (hscale : ∀ {s t : ℝ}, 0 < s → s ≤ t →
      s * μ.real {x | X x ≤ t} ≤ t * μ.real {x | X x ≤ s}) :
    ConcaveOn ℝ (Ici (0 : ℝ)) (fun v => ∫ x, max (X x) (Real.sqrt v) ∂μ) := by
  refine LinearOrder.concaveOn_of_lt (convex_Ici _) ?_
  intro x hx y hy hxy a b ha hb hab
  change 0 ≤ x at hx
  change 0 ≤ y at hy
  simp only [smul_eq_mul]
  have hw : 0 < a*x+b*y := add_pos_of_nonneg_of_pos (mul_nonneg ha.le hx)
    (mul_pos hb (hx.trans_lt hxy))
  have ht := Real.sqrt_pos.mpr hw
  have h1 := max_support hi hm hscale (Real.sqrt_nonneg x) ht
  have h2 := max_support hi hm hscale (Real.sqrt_nonneg y) ht
  rw [Real.sq_sqrt hx, Real.sq_sqrt hw.le] at h1
  rw [Real.sq_sqrt hy, Real.sq_sqrt hw.le] at h2
  apply le_of_mul_le_mul_left _ ht
  have hcomb := add_le_add (mul_le_mul_of_nonneg_left h1 ha.le)
    (mul_le_mul_of_nonneg_left h2 hb.le)
  set r := Real.sqrt (a*x+b*y)
  have hzero := congrArg (fun z : ℝ => z *
    (r * (∫ w, max (X w) r ∂μ) - (a*x+b*y)/2 * μ.real {w | X w ≤ r})) hab
  linarith only [hcomb, hzero]

end Grothe.LowerAnalytic.HalfTilt
