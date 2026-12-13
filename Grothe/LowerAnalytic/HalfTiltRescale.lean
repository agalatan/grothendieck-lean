import Grothe.LowerAnalytic.HalfTiltFormula

/-!
# A rescaling of the real coordinate in the Gaussian benchmark

Replacing `x` by `2√v x` cancels the inverse length in the plane formula.
After collecting both exponentials, the new score depends polynomially on
the variance outside and inside the exponential. Its Gaussian majorant is
uniform all the way down to zero variance.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Real

noncomputable section

/-- The horizontal change of variables, with the Gaussian density factored out. -/
def flatScore (a b v : ℝ) (z : ℂ) : ℝ :=
  let t := z.im ^ 2 + 4 * v * z.re ^ 2
  let A := a + b * t
  2 * (v + (A + b) * (A + 8 * b * v * z.re ^ 2)) *
    exp (-(z.re ^ 2 * (4 * (v + A ^ 2) - 1)))

theorem flatScore_nonneg {a b v : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) (hv : 0 ≤ v) (z : ℂ) :
    0 ≤ flatScore a b v z := by
  unfold flatScore
  positivity

/-- A common quadratic bound in the squared radius for all three profiles. -/
theorem flatScore_le {a b v : ℝ} (ha : 1 / 2 ≤ a) (ha' : a ≤ 3 / 5)
    (hb : 0 ≤ b) (hb' : b ≤ 3 / 20) (hv : 0 ≤ v) (hv' : v ≤ 1 / 10) (z : ℂ) :
    flatScore a b v z ≤
      2 * (1 / 10 + (3 / 4 + 3 / 20 * Complex.normSq z) * (3 / 5 + 27 / 100 * Complex.normSq z)) := by
  let t := z.im ^ 2 + 4 * v * z.re ^ 2
  let A := a + b * t
  have hx : z.re ^ 2 ≤ Complex.normSq z := by
    rw [Complex.normSq_apply]
    linarith only [sq_nonneg z.im]
  have ht : t ≤ Complex.normSq z := by
    unfold t
    rw [Complex.normSq_apply]
    linarith only [mul_le_mul_of_nonneg_right hv' (sq_nonneg z.re), sq_nonneg z.re]
  have hlo : 1 / 2 ≤ A := ha.trans (le_add_of_nonneg_right (by unfold t; positivity))
  have hA : 0 ≤ A := by linarith only [hlo]
  have hhi : A ≤ 3 / 5 + 3 / 20 * Complex.normSq z :=
    add_le_add ha' (mul_le_mul hb' ht (by unfold t; positivity) (by norm_num))
  have he : 8 * b * v * z.re ^ 2 ≤ 8 * (3 / 20) * (1 / 10) * Complex.normSq z := by
    gcongr
  have hd : 0 ≤ 4 * (v + A ^ 2) - 1 := by
    linarith only [hv, pow_le_pow_left₀ (by norm_num) hlo 2]
  change 2 * (v + (A + b) * (A + 8 * b * v * z.re ^ 2)) *
    exp (-(z.re ^ 2 * (4 * (v + A ^ 2) - 1))) ≤ _
  refine (mul_le_of_le_one_right (by positivity)
    (exp_le_one_iff.mpr (neg_nonpos.mpr (mul_nonneg (sq_nonneg _) hd)))).trans ?_
  have h₁ : A + b ≤ 3 / 4 + 3 / 20 * Complex.normSq z := by linarith only [hhi, hb']
  have h₂ : A + 8 * b * v * z.re ^ 2 ≤ 3 / 5 + 27 / 100 * Complex.normSq z := by
    linarith only [hhi, he]
  exact mul_le_mul_of_nonneg_left (add_le_add hv'
    (mul_le_mul h₁ h₂ (by positivity)
      (add_nonneg (by norm_num) (mul_nonneg (by norm_num) (Complex.normSq_nonneg z))))) (by norm_num)

theorem flatScore_int {a b v : ℝ} (ha : 1 / 2 ≤ a) (ha' : a ≤ 3 / 5)
    (hb : 0 ≤ b) (hb' : b ≤ 3 / 20) (hv : 0 ≤ v) (hv' : v ≤ 1 / 10) :
    Integrable (flatScore a b v) gaussC := by
  refine integrable_of_le_qw' _ (by unfold flatScore; fun_prop) 2 fun z ↦ ?_
  rw [abs_of_nonneg (flatScore_nonneg (by linarith only [ha]) hb hv z)]
  refine (flatScore_le ha ha' hb hb' hv hv' z).trans ?_
  unfold qw
  linarith only [Complex.normSq_nonneg z, sq_nonneg (Complex.normSq z)]

private theorem rescale_point (a b x y : ℝ) {r : ℝ} (hr : 0 < r) :
    2 * r * (exp (-((2 * r * x) ^ 2)) * planeScore a b r ⟨2 * r * x, y⟩) =
      exp (-(x ^ 2)) * flatScore a b (r ^ 2) ⟨x,y⟩ := by
  let t := y ^ 2 + 4 * r ^ 2 * x ^ 2
  let A := a + b * t
  let C := (A + b) * (A + 8 * b * r ^ 2 * x ^ 2)
  have hn : Complex.normSq ⟨2 * r * x, y⟩ = t := by
    simp only [Complex.normSq_apply, t]
    ring
  have hs : 2 * r * x * (a + b * t) / r = 2 * x * A := by
    rw [div_eq_iff hr.ne']
    unfold A
    ring
  have hP : planeScore a b r ⟨2 * r * x, y⟩ =
      (r + C / r) * exp (-((2 * x * A) ^ 2)) := by
    simp only [planeScore, hn, hs]
    unfold C A
    ring
  have hc : 2 * r * (r + C / r) = 2 * (r ^ 2 + C) := by
    field_simp
  have hd : -((2 * r * x) ^ 2) + -((2 * x * A) ^ 2) =
      -(x ^ 2) + -(x ^ 2 * (4 * (r ^ 2 + A ^ 2) - 1)) := by ring
  rw [hP]
  change _ = exp (-(x ^ 2)) * (2 * (r ^ 2 + C) *
    exp (-(x ^ 2 * (4 * (r ^ 2 + A ^ 2) - 1))))
  calc
    _ = 2 * r * (r + C / r) * exp (-((2 * r * x) ^ 2) + -((2 * x * A) ^ 2)) := by
      rw [exp_add]
      ring
    _ = _ := by rw [hc, hd, exp_add]; ring

private theorem rescale_line (a b y : ℝ) {v : ℝ} (hv : 0 < v) :
    (∫ x : ℝ, exp (-(x ^ 2)) * planeScore a b (√v) ⟨x,y⟩) =
      ∫ x : ℝ, exp (-(x ^ 2)) * flatScore a b v ⟨x,y⟩ := by
  let F := fun x : ℝ ↦ exp (-(x ^ 2)) * planeScore a b (√v) ⟨x,y⟩
  have hr := Real.sqrt_pos.mpr hv
  have h : (∫ x, F x) = 2 * √v * ∫ x : ℝ, F (2 * √v * x) := by
    rw [Measure.integral_comp_mul_left, abs_of_pos (by positivity), smul_eq_mul,
      mul_inv_cancel_left₀ (by positivity)]
  refine h.trans ?_
  rw [← integral_const_mul]
  refine integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_)
  simpa only [Real.sq_sqrt hv.le] using rescale_point a b x y hr

/-- The Rice benchmark as a Gaussian integral with the variance entering
the polynomial factors and the exponent through rational operations. -/
theorem rice_flat {l b v : ℝ} (ha : 1 / 2 ≤ l - 2 * b) (ha' : l - 2 * b ≤ 3 / 5)
    (hb : 0 ≤ b) (hb' : b ≤ 3 / 20) (hv : 0 < v) (hv' : v ≤ 1 / 10) :
    rice l b v = √π * ∫ z, flatScore (l - 2 * b) b v z ∂gaussC := by
  have hl : 0 ≤ l - 2 * b := by linarith only [ha]
  rw [rice_plane hl hb hv, plane_replace (planeScore_int hl hb (Real.sqrt_pos.mpr hv))
    (flatScore_int ha ha' hb hb' hv.le hv') (fun y ↦ rescale_line _ _ y hv)]

end

end Grothe.LowerAnalytic.HalfTilt
