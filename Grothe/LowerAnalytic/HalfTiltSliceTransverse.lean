import Grothe.LowerAnalytic.HalfTiltSliceClass

/-!
# A transverse second moment on each vertical fibre

Differentiating a radial density in the vertical coordinate multiplies
its horizontal squared-radius derivative by twice the ordinate.
Integration by parts therefore removes the transverse square from the
first derivative. All estimates are uniform down to the zero slice.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Real Set MeasureTheory Filter
open scoped Topology

variable {P : SliceParam} {v : ℝ} {f g : ℝ → ℝ}

noncomputable section

def Good.transverse (h : P.Good) (f : ℝ → ℝ) (v : ℝ) : ℝ :=
  ∫ y in Ioi 0, y^2 * h.eval f v y

theorem RationalPart.level_mul (hf : P.RationalPart f) :
    P.RationalPart (fun t => t * P.A t * P.A t * f t) := by
  have ha : P.RationalPart P.A :=
    (RationalPart.scalar _).add ((RationalPart.scalar _).mul .radius)
  exact ((RationalPart.radius.mul ha).mul ha).mul hf

theorem scale_le (h : P.Good) (f : ℝ → ℝ) (hv : 0 ≤ v) (y : ℝ) :
    |y^2 * h.eval f v y| ≤ |h.eval (fun t => t * P.A t * P.A t * f t) v y| := by
  have he : h.eval (fun t => t * P.A t * P.A t * f t) v y =
      (v+y^2) * h.eval f v y := by
    conv => rhs; lhs; rw [← h.level_radius v y]
    rw [level, max_eq_left (h.radius_nonneg hv y)]
    unfold Good.eval A
    ring
  rw [he, abs_mul, abs_mul, abs_of_nonneg (sq_nonneg _), abs_of_nonneg (by positivity : 0 ≤ v+y^2)]
  exact mul_le_mul_of_nonneg_right (le_add_of_nonneg_left hv) (abs_nonneg _)

theorem Good.transverse_int (h : P.Good) (hf : P.RationalPart f) (hv : 0 ≤ v) :
    IntegrableOn (fun y => y^2 * h.eval f v y) (Ioi 0) := by
  refine (h.eval_integrable hf.level_mul hv).norm.mono'
    (((continuous_id'.pow 2).mul (h.eval_continuous hf hv)).aestronglyMeasurable) ?_
  exact Eventually.of_forall fun y => by simpa only [Real.norm_eq_abs] using scale_le h f hv y

theorem Good.transverse_deriv (h : P.Good) (hf : P.RationalPart f) (hg : P.RationalPart g)
    (hd : P.Decays f g) (hv : 0 ≤ v) :
    HasDerivWithinAt (h.transverse f) (h.transverse g v) (Ici 0) v := by
  obtain ⟨M,hi,hb⟩ := h.majorant hg.level_mul
  exact half_integral_deriv (F := fun u y => y^2 * h.eval f u y)
    (G := fun u y => y^2 * h.eval g u y) (μ := volume.restrict (Ioi 0))
    (fun _ hx => h.transverse_int hf hx) (fun _ hx => (h.transverse_int hg hx).1)
    hi (Eventually.of_forall fun y u hu => (scale_le h g hu y).trans (hb y u hu))
    (Eventually.of_forall fun y _ hx => ((h.eval_deriv hd hx y).const_mul _).hasDerivWithinAt) hv

private theorem vertical (h : P.Good) (hd : P.Decays f g) (hv : 0 ≤ v) (y : ℝ) :
    HasDerivAt (fun x => x * h.eval f v x) (h.eval f v y + 2 * (y^2 * h.eval g v y)) y := by
  have hr := (h.deriv_inverse (v := v+y^2) (by positivity)).comp y ((hasDerivAt_pow 2 y).const_add v)
  obtain ⟨d,hf,he⟩ := hd _ (h.radius_nonneg hv y)
  have hc : HasDerivAt (h.radius v) (P.jac (h.radius v y) * (2*y)) y := by
    simpa only [Nat.cast_ofNat, Nat.reduceSub, pow_one] using! hr
  have ha := (hasDerivAt_id' y).mul (hc.neg.exp.mul (hf.comp y hc))
  refine ha.congr_deriv ?_
  simp only [Function.comp_apply, Pi.neg_apply, Pi.mul_apply, Good.eval, he]
  ring

private theorem boundary (h : P.Good) (hf : P.RationalPart f) (hv : 0 ≤ v) :
    Tendsto (fun y => y * h.eval f v y) atTop (𝓝 0) := by
  obtain ⟨C,_,hb⟩ := hf.level_mul.gaussian_bound h
  have hu : Tendsto (fun y : ℝ => C/y) atTop (𝓝 0) := tendsto_const_nhds.div_atTop tendsto_id
  apply squeeze_zero_norm' _ hu
  filter_upwards [eventually_gt_atTop (0 : ℝ)] with y hy
  rw [Real.norm_eq_abs, le_div_iff₀ hy]
  have hh := (scale_le h f hv y).trans (hb _ (h.radius_nonneg hv y))
  rw [abs_mul, abs_of_pos hy]
  rw [abs_mul, abs_of_nonneg (sq_nonneg _)] at hh
  linarith only [hh]

theorem Good.transverse_ibp (h : P.Good) (hf : P.RationalPart f) (hg : P.RationalPart g)
    (hd : P.Decays f g) (hv : 0 ≤ v) :
    h.transverse g v = -(h.project f v) / 2 := by
  have hf' := h.eval_integrable hf hv
  have hg' := (h.transverse_int hg hv).const_mul 2
  have he := integral_Ioi_of_hasDerivAt_of_tendsto'
    (fun y (_ : y ∈ Ici (0 : ℝ)) => vertical h hd hv y) (hf'.add hg') (boundary h hf hv)
  rw [integral_add hf' hg', integral_const_mul, zero_mul] at he
  unfold transverse project
  linarith only [he]

end

end Grothe.LowerAnalytic.HalfTilt.SliceParam
