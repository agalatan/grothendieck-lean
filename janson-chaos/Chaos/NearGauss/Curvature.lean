import Chaos.NearGauss.AbsoluteMoment
import Mathlib.Analysis.Calculus.Deriv.MeanValue

/-!
# Curvature of the Gaussian absolute-moment Stein potential

Multiplication by the argument removes the cusp in the first derivative.
The resulting function is strictly concave, including at the origin.

Agent-ID: codex-8dc2 · #1062
-/

open Set

noncomputable section

namespace Chaos.NearGauss

/-- Smooth part of the Stein derivative, up to a constant. -/
def steinG (x : ℝ) : ℝ := x * steinPhi x

/-- First derivative of `steinG`. -/
def steinG' (x : ℝ) : ℝ := steinPhi x + x * steinPhi' x

/-- Second derivative of `steinG`. -/
def steinG'' (x : ℝ) : ℝ := (x ^ 2 + 3) * steinPhi' x + cGauss

lemma hasDerivAt_steinG (x : ℝ) : HasDerivAt steinG (steinG' x) x := by
  exact ((hasDerivAt_id' x).fun_mul (hasDerivAt_steinPhi x)).congr_deriv (by simp [steinG'])

lemma hasDerivAt_steinG' (x : ℝ) : HasDerivAt steinG' (steinG'' x) x := by
  have ho : HasDerivAt (Core.oddExt (fun r ↦ r ^ 2)) (2 * |x|) x :=
    Core.hasDerivAt_oddExt (φ := fun r ↦ 2 * r)
      (fun r ↦ by simpa using hasDerivAt_pow 2 r) (by simp) x
  have he : steinG' = fun y ↦
      steinPhi y + y * (y * steinPhi y - cGauss) + Core.oddExt (fun r ↦ r ^ 2) y := by
    funext y
    unfold steinG' steinPhi'
    rcases le_total 0 y with hy | hy
    · rw [Core.oddExt_of_nonneg hy, abs_of_nonneg hy]
      ring
    · rw [Core.oddExt_of_nonpos (G := fun r ↦ r ^ 2) (by simp) hy, abs_of_nonpos hy]
      ring
  rw [he]
  have h := hasDerivAt_steinPhi x
  have hi := hasDerivAt_id' x
  refine ((h.fun_add (hi.fun_mul ((hi.fun_mul h).sub_const cGauss))).fun_add ho).congr_deriv ?_
  unfold steinG'' steinPhi'
  ring

lemma steinG_ode (x : ℝ) :
    steinG'' x - x * steinG' x + steinG x = 3 * steinPhi' x + cGauss := by
  unfold steinG'' steinG' steinG
  ring

/-- Gaussian integrating factor times the error of the fifth Mills ratio convergent. -/
private def barrier (x : ℝ) : ℝ :=
  Real.exp (-x ^ 2 / 2) * (steinPhi x + 1 -
    cGauss * ((x ^ 4 + 9 * x ^ 2 + 8) / (x * (x ^ 4 + 10 * x ^ 2 + 15))))

private lemma barrier_deriv {x : ℝ} (hx : 0 < x) :
    HasDerivAt barrier (120 * cGauss * Real.exp (-x ^ 2 / 2) /
      (x * (x ^ 4 + 10 * x ^ 2 + 15)) ^ 2) x := by
  have h2 : HasDerivAt (fun y : ℝ ↦ y ^ 2) (2 * x) x := by simpa using hasDerivAt_pow 2 x
  have h4 : HasDerivAt (fun y : ℝ ↦ y ^ 4) (4 * x ^ 3) x := by simpa using hasDerivAt_pow 4 x
  have hn := (h4.fun_add (h2.const_mul 9)).add_const 8
  have hd := (hasDerivAt_id' x).fun_mul ((h4.fun_add (h2.const_mul 10)).add_const 15)
  have hr := hn.fun_div hd (show x * (x ^ 4 + 10 * x ^ 2 + 15) ≠ 0 by positivity)
  refine (((h2.neg.div_const 2).exp).fun_mul
    (((hasDerivAt_steinPhi x).add_const 1).fun_sub (hr.const_mul cGauss))).congr_deriv ?_
  simp only [steinPhi', abs_of_pos hx, Pi.neg_apply]
  field_simp
  ring

private lemma barrier_mono : StrictMonoOn barrier (Ioi 0) := by
  refine strictMonoOn_of_deriv_pos (convex_Ioi _) (fun x hx ↦
    (barrier_deriv hx).continuousAt.continuousWithinAt) ?_
  intro x hx
  have hx' : 0 < x := interior_subset hx
  rw [(barrier_deriv hx').deriv]
  have := cGauss_pos
  positivity

private lemma barrier_bound {x : ℝ} (hx : 0 < x) : x * barrier x ≤ cGauss := by
  have h := steinPhi'_nonpos x
  rw [steinPhi', abs_of_pos hx] at h
  have hc := cGauss_pos
  have hb : 0 ≤ x * (cGauss *
      ((x ^ 4 + 9 * x ^ 2 + 8) / (x * (x ^ 4 + 10 * x ^ 2 + 15)))) := by positivity
  unfold barrier
  rw [mul_left_comm]
  exact (mul_le_mul_of_nonneg_left (show x * (steinPhi x + 1 -
    cGauss * ((x ^ 4 + 9 * x ^ 2 + 8) / (x * (x ^ 4 + 10 * x ^ 2 + 15)))) ≤ cGauss by
      linarith only [h, hb])
    (Real.exp_pos _).le).trans (mul_le_of_le_one_left hc.le
      (Real.exp_le_one_iff.mpr (by nlinarith [sq_nonneg x])))

private lemma barrier_neg {x : ℝ} (hx : 0 < x) : barrier x < 0 := by
  by_contra! h
  have hx1 : 0 < x + 1 := by positivity
  have hp : 0 < barrier (x + 1) := h.trans_lt (barrier_mono hx hx1 (by linarith))
  let y := x + 1 + cGauss / barrier (x + 1)
  have hy : x + 1 < y := lt_add_of_pos_right _ (div_pos cGauss_pos hp)
  have hy0 := hx1.trans hy
  have hlt : cGauss < y * barrier (x + 1) := by
    unfold y
    rw [add_mul, div_mul_cancel₀ _ hp.ne']
    exact lt_add_of_pos_left _ (mul_pos hx1 hp)
  exact (hlt.trans (mul_lt_mul_of_pos_left (barrier_mono hx1 hy0 hy) hy0)).not_ge
    (barrier_bound hy0)

private lemma steinG_curvature_lower_pos {x : ℝ} (hx : 0 < x) :
    steinG'' x + 6 * cGauss / (x ^ 4 + 10 * x ^ 2 + 15) < 0 := by
  have hb := barrier_neg hx
  unfold barrier at hb
  have h := neg_of_mul_neg_right hb (Real.exp_pos (-x ^ 2 / 2)).le
  have he : steinG'' x + 6 * cGauss / (x ^ 4 + 10 * x ^ 2 + 15) =
      x * (x ^ 2 + 3) * (steinPhi x + 1 -
        cGauss * ((x ^ 4 + 9 * x ^ 2 + 8) / (x * (x ^ 4 + 10 * x ^ 2 + 15)))) := by
    rw [steinG'', steinPhi', abs_of_pos hx]
    field_simp
    ring
  rw [he]
  exact mul_neg_of_pos_of_neg (by positivity) h

/-- Rational lower bound on the magnitude of the curvature in every order. -/
theorem steinG_curvature_lower (x : ℝ) :
    6 * cGauss / (x ^ 4 + 10 * x ^ 2 + 15) < -steinG'' x := by
  suffices h : steinG'' x + 6 * cGauss / (x ^ 4 + 10 * x ^ 2 + 15) < 0 by linarith only [h]
  rcases lt_trichotomy 0 x with hx | hx | hx
  · exact steinG_curvature_lower_pos hx
  · subst x
    rw [steinG'', steinPhi'_zero]
    norm_num
    linarith [cGauss_pos]
  · have h := steinG_curvature_lower_pos (neg_pos.mpr hx)
    simpa only [steinG'', neg_sq, show (-x) ^ 4 = x ^ 4 by ring, steinPhi'_even] using h

/-- The smooth part is everywhere strictly concave. -/
theorem steinG_second_neg (x : ℝ) : steinG'' x < 0 := by
  have := cGauss_pos
  exact neg_pos.mp (lt_trans (by positivity) (steinG_curvature_lower x))

private lemma abs_le_one_add_sq (x : ℝ) : |x| ≤ 1 + x ^ 2 := by
  nlinarith [sq_nonneg (|x| - 1), sq_abs x]

private lemma steinG'_bound (x : ℝ) :
    |steinG' x| ≤ 4 * (cGauss + 1) * (1 + x ^ 2) := by
  have hc := cGauss_pos
  unfold steinG'
  refine (abs_add_le _ _).trans ?_
  rw [abs_mul]
  have h := mul_le_mul (abs_le_one_add_sq x) (abs_steinPhi'_le x)
    (abs_nonneg _) (by positivity)
  nlinarith only [h, abs_steinPhi_le x, hc, sq_nonneg x, mul_nonneg hc.le (sq_nonneg x)]

lemma steinG_test : Core.PolyBoundC1 steinG steinG' (4 * (cGauss + 1)) 1 where
  deriv := hasDerivAt_steinG
  nonneg := by have := cGauss_pos; positivity
  bound x := by
    have hc := cGauss_pos
    have he : steinG x = steinPhi' x - |x| + cGauss := by unfold steinG steinPhi'; ring
    change |steinG x| ≤ 4 * (cGauss + 1) * (1 + x ^ 2)
    rw [he]
    refine (abs_add_le _ _).trans ((add_le_add (abs_sub _ _) le_rfl).trans ?_)
    rw [abs_abs, abs_of_pos hc]
    nlinarith only [abs_steinPhi'_le x, abs_le_one_add_sq x, hc,
      sq_nonneg x, mul_nonneg hc.le (sq_nonneg x)]
  bound' := steinG'_bound

lemma steinG'_test : Core.PolyBoundC1 steinG' steinG'' (4 * (cGauss + 1)) 1 where
  deriv := hasDerivAt_steinG'
  nonneg := by have := cGauss_pos; positivity
  bound := steinG'_bound
  bound' x := by
    have hc := cGauss_pos
    change |steinG'' x| ≤ 4 * (cGauss + 1) * (1 + x ^ 2)
    unfold steinG''
    refine (abs_add_le _ _).trans ?_
    rw [abs_mul, abs_of_nonneg (show 0 ≤ x ^ 2 + 3 by positivity), abs_of_pos hc]
    have h := mul_le_mul_of_nonneg_left (abs_steinPhi'_le x)
      (show 0 ≤ x ^ 2 + 3 by positivity)
    nlinarith only [h, hc, sq_nonneg x, mul_nonneg hc.le (sq_nonneg x)]

end Chaos.NearGauss
