import Grothe.LowerAnalytic.HalfTiltNoise
import Grothe.LowerAnalytic.RadialGame.NormalSlope

/-!
# Cost of splitting the variance of a real Gaussian

Use the real part of a circular Gaussian, so that its variance is 1/2.
At fixed total scale v we compare v√(1+u) and v√(1-u) with v. Writing
u = 2s/(1+s²) makes a simple majorant of the derivative integrable all
the way to the singular endpoint s = 1.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.RadialGame

open MeasureTheory Real Set Filter HalfTilt
open scoped Topology

noncomputable section

def noise (x r : ℝ) := ∫ w : ℂ, max |x| (r * |w.re|) ∂gaussC

private lemma noise_cont (x : ℝ) : Continuous (noise x) := by
  refine continuous_iff_continuousAt.mpr fun r ↦ ?_
  let K := r + 1
  have hi := (integrable_const (μ := gaussC) |x|).add (integrable_id.re.abs.const_mul |K|)
  refine continuousAt_of_dominated (F := fun u (w : ℂ) ↦ max |x| (u*|w.re|))
    (Eventually.of_forall fun _ ↦ by fun_prop) ?_ hi
    (Eventually.of_forall fun _ ↦ by fun_prop)
  filter_upwards [gt_mem_nhds (show r < K by unfold K; linarith)] with u hu
  refine Eventually.of_forall fun w ↦ ?_
  rw [Real.norm_eq_abs, abs_of_nonneg ((abs_nonneg x).trans (le_max_left _ _)), Pi.add_apply]
  apply max_le (le_add_of_nonneg_right (by positivity))
  exact (mul_le_mul_of_nonneg_right (hu.le.trans (le_abs_self K)) (abs_nonneg _)).trans
    (le_add_of_nonneg_left (abs_nonneg _))

private lemma noise_deriv (x : ℝ) {r : ℝ} (hr : 0 < r) :
    HasDerivAt (noise x) ((√π)⁻¹ * exp (-(x/r)^2)) r := by
  have h := (hasDerivAt_const r x).fun_div (hasDerivAt_id' r) hr.ne'
  have he := (hasDerivAt_id' r).mul ((h.fun_pow 2).neg.exp)
  have hp := ((primitive_deriv (x/r)).comp r h).const_mul (2*x)
  refine (((he.add hp).const_mul (√π)⁻¹).congr_of_eventuallyEq ?_).congr_deriv ?_
  · filter_upwards [lt_mem_nhds hr] with s hs
    exact noise_max x hs
  · norm_num
    field_simp
    ring_nf
    simp

private def spread (x v u : ℝ) :=
  (noise x (v * √(1+u)) + noise x (v * √(1-u))) / 2 - noise x v

private lemma spread_cont (x v : ℝ) : Continuous (spread x v) := by
  have hn := noise_cont x
  unfold spread
  fun_prop

private lemma branch_deriv (x : ℝ) {v a : ℝ} (hv : 0 < v) (ha : 0 < a) :
    HasDerivAt (fun t ↦ noise x (v * √t))
      (v / (2 * √π) * (exp (-((x/v)^2)/a) / √a)) a := by
  have hr := ((hasDerivAt_id' a).sqrt ha.ne').const_mul v
  refine ((noise_deriv x (by positivity : 0 < v*√a)).comp a hr).congr_deriv ?_
  rw [div_mul_eq_div_div, div_pow, sq_sqrt ha.le, neg_div]
  field_simp

private def splitRate (x v u : ℝ) := v / (4 * √π) *
  (exp (-((x/v)^2)/(1+u)) / √(1+u) - exp (-((x/v)^2)/(1-u)) / √(1-u))

private lemma spread_deriv (x : ℝ) {v u : ℝ} (hv : 0 < v) (hu : 0 ≤ u) (hh : u < 1) :
    HasDerivAt (spread x v) (splitRate x v u) u := by
  have hi := hasDerivAt_id' u
  have h₁ := (branch_deriv x hv (by linarith : 0 < 1+u)).comp u (hi.const_add 1)
  have h₂ := (branch_deriv x hv (by linarith : 0 < 1-u)).comp u (hi.const_sub 1)
  refine (((h₁.add h₂).div_const 2).sub_const (noise x v)).congr_deriv ?_
  unfold splitRate
  ring

private def turn (s : ℝ) := 2*s/(1+s^2)

private lemma turn_deriv (s : ℝ) :
    HasDerivAt turn (2*(1-s^2)/(1+s^2)^2) s := by
  refine (((hasDerivAt_id' s).const_mul 2).div ((hasDerivAt_pow 2 s).const_add 1)
    (by positivity)).congr_deriv ?_
  ring

private def envelope (s : ℝ) := s^2 / (1+s^2) / √(1+s^2)

private lemma envelope_deriv (s : ℝ) :
    HasDerivAt envelope (s * (2-s^2) / (1+s^2)^2 / √(1+s^2)) s := by
  have ha : 0 < 1+s^2 := by positivity
  have hb : 0 < √(1+s^2) := by positivity
  have h := hasDerivAt_pow 2 s
  refine ((h.div (h.const_add 1) ha.ne').div ((h.const_add 1).sqrt ha.ne') hb.ne').congr_deriv ?_
  norm_num
  field_simp
  ring_nf
  simp only [sq_sqrt ha.le]
  ring

private lemma rate_bound (x : ℝ) {v s : ℝ} (hv : 0 < v) (hs : 0 ≤ s) (ht : s < 1) :
    splitRate x v (turn s) * (2*(1-s^2)/(1+s^2)^2) ≤
      v / √π * exp (-(3/2)) * (s * (2-s^2) / (1+s^2)^2 / √(1+s^2)) := by
  have ha : 0 < 1+s^2 := by positivity
  have hb : 0 < 1-s^2 := by nlinarith
  have hc : 0 < √(1-s^2) := by positivity
  have hu : 0 ≤ turn s := by unfold turn; positivity
  have hh : turn s < 1 := by
    unfold turn
    rw [div_lt_iff₀ ha]
    nlinarith [sq_pos_of_pos (sub_pos.mpr ht)]
  have he : √(√((1+turn s)*(1-turn s))) = √(1-s^2) / √(1+s^2) := by
    have h : (1+turn s)*(1-turn s) = ((1-s^2)/(1+s^2))^2 := by
      unfold turn
      field_simp
      ring
    rw [h, Real.sqrt_sq (by positivity), Real.sqrt_div hb.le]
  have h := density_difference ((x/v)^2) hu hh
  rw [he] at h
  unfold splitRate
  apply (mul_le_mul_of_nonneg_right
    (mul_le_mul_of_nonneg_left h (show 0 ≤ v / (4*√π) by positivity))
    (show 0 ≤ 2*(1-s^2)/(1+s^2)^2 by positivity)).trans
  have ht' : 2*√(1-s^2) ≤ 2-s^2 := by
    nlinarith [sq_sqrt hb.le, sq_nonneg (√(1-s^2)-1)]
  calc
    _ = v / √π * exp (-(3/2)) * (s * (2*√(1-s^2)) / (1+s^2)^2 / √(1+s^2)) := by
      unfold turn
      field_simp
      simp only [sq_sqrt ha.le, sq_sqrt hb.le]
      ring
    _ ≤ _ := by gcongr

private lemma spread_bound (x : ℝ) {v s : ℝ} (hv : 0 < v) (hs : 0 ≤ s) (ht : s ≤ 1) :
    spread x v (turn s) ≤ v / √π * exp (-(3/2)) * envelope s := by
  let c := v / √π * exp (-(3/2))
  let D := fun t ↦ c * envelope t - spread x v (turn t)
  have hc : Continuous D := by
    have he : Continuous envelope := by
      unfold envelope
      fun_prop (disch := intros; positivity)
    have hu : Continuous turn := by
      unfold turn
      fun_prop (disch := intros; positivity)
    exact (continuous_const.mul he).sub ((spread_cont x v).comp hu)
  have hd (t : ℝ) (h : t ∈ interior (Icc (0 : ℝ) 1)) :
      ∃ d : ℝ, HasDerivAt D d t ∧ 0 ≤ d := by
    rw [interior_Icc] at h
    have h₁ := h.1.le
    have h₂ := h.2
    have hu : 0 ≤ turn t := by unfold turn; positivity
    have hh : turn t < 1 := by
      unfold turn
      rw [div_lt_iff₀ (by positivity)]
      nlinarith [sq_pos_of_pos (sub_pos.mpr h₂)]
    have dr := (spread_deriv x hv hu hh).comp t (turn_deriv t)
    exact ⟨_, ((envelope_deriv t).const_mul c).sub dr, sub_nonneg.mpr (rate_bound x hv h₁ h₂)⟩
  have hm := monotoneOn_of_deriv_nonneg (convex_Icc 0 1) hc.continuousOn
    (fun t h ↦ (hd t h).choose_spec.1.differentiableAt.differentiableWithinAt)
    (fun t h ↦ by rw [(hd t h).choose_spec.1.deriv]; exact (hd t h).choose_spec.2)
  have hz : D 0 = 0 := by
    simp [D, envelope, spread, turn]
  exact sub_nonneg.mp (hz ▸ hm (left_mem_Icc.mpr zero_le_one) ⟨hs,ht⟩ hs)

private lemma leading : √π / 2 * exp (-(3/2)) ≤ 0.198 := by
  have hp : √π ≤ 1.773 :=
    (sqrt_le_iff).mpr ⟨by norm_num, by linarith only [pi_lt_d20]⟩
  have he := Real.sum_le_exp_of_nonneg (by norm_num : (0 : ℝ) ≤ 3/2) 7
  norm_num [Finset.sum_range_succ, Nat.factorial] at he
  rw [exp_neg, ← div_eq_mul_inv, div_le_iff₀ (by positivity)]
  linarith only [he, hp]

/-- Difference between the mean cost at the two shared scales and the
cost at the single independent scale, with the circular projection factor. -/
def increment (x r b : ℝ) := π / 2 *
  ((noise x |r+b| + noise x |r-b|) / 2 - noise x (√(r^2+b^2)))

private lemma small_increment (x : ℝ) {r b : ℝ} (hr : 0 < r) (hb : 0 ≤ b) (hbr : b ≤ r) :
    increment x r b ≤ 0.198 * r * (b^2 / (r^2+b^2)) := by
  let s := b/r
  let v := √(r^2+b^2)
  have hs : 0 ≤ s := div_nonneg hb hr.le
  have ht : s ≤ 1 := (div_le_one hr).mpr hbr
  have hv : 0 < v := by unfold v; positivity
  have hv' : v^2 = r^2+b^2 := sq_sqrt (by positivity)
  have hu : turn s = 2*r*b/(r^2+b^2) := by
    unfold turn s
    field_simp
  have H := spread_bound x hv hs ht
  have plus : v*√(1+turn s) = |r+b| := by
    have hu' : 0 ≤ turn s := by unfold turn; positivity
    rw [← sqrt_sq_eq_abs, ← Real.sqrt_sq hv.le, ← sqrt_mul (sq_nonneg _), hv', hu]
    congr 1
    field_simp
    ring
  have minus : v*√(1-turn s) = |r-b| := by
    rw [← sqrt_sq_eq_abs, ← Real.sqrt_sq hv.le, ← sqrt_mul (sq_nonneg _), hv', hu]
    congr 1
    field_simp
    ring
  have scale : v / √(1+s^2) = r := by
    rw [div_eq_iff (by positivity)]
    apply (sq_eq_sq₀ hv.le (by positivity)).mp
    rw [hv', mul_pow, sq_sqrt (by positivity)]
    unfold s
    field_simp
  have env : v * envelope s = r * (b^2 / (r^2+b^2)) := by
    rw [envelope, ← mul_div_assoc, mul_comm v, mul_div_assoc, scale]
    unfold s
    field_simp
  have eq : increment x r b = π/2 * spread x v (turn s) := by
    rw [spread, plus, minus]
    rfl
  rw [eq]
  calc
    _ ≤ π/2 * (v / √π * exp (-(3/2)) * envelope s) :=
      mul_le_mul_of_nonneg_left H (by positivity)
    _ = √π / 2 * exp (-(3/2)) * (v * envelope s) := by
      field_simp
      rw [sq_sqrt pi_pos.le]
    _ ≤ _ := by
      rw [env, mul_assoc (0.198 : ℝ)]
      exact mul_le_mul_of_nonneg_right leading (by positivity)

/-- The conditional Gaussian comparison, uniform in the intercept and valid
also at the degenerate scale where one of the variances vanishes. -/
theorem increment_le (x b : ℝ) {r : ℝ} (hr : 0 < r) :
    increment x r b ≤ 0.198 * r * (b^2 / (r^2+b^2)) := by
  have he : increment x r b = increment x r |b| := by
    rcases le_total 0 b with h | h
    · rw [abs_of_nonneg h]
    rw [abs_of_nonpos h]
    simp only [increment, sub_neg_eq_add, ← sub_eq_add_neg, neg_sq]
    rw [add_comm (noise x |r-b|)]
  rw [he]
  rcases le_total |b| r with h | h
  · simpa only [sq_abs] using small_increment x hr (abs_nonneg b) h
  have hs : increment x r |b| = increment x |b| r := by
    rw [increment, increment, add_comm r |b|, abs_sub_comm r |b|, add_comm (r^2) (|b|^2)]
  rw [hs]
  apply (small_increment x (hr.trans_le h) hr.le h).trans
  rw [add_comm (|b|^2), ← sq_abs b]
  have ho : 0 < |b| := hr.trans_le h
  field_simp
  linarith

end

end Grothe.LowerAnalytic.RadialGame
