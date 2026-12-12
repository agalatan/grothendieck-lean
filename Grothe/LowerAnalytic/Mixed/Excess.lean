-- Grothe/LowerAnalytic/Mixed/Excess.lean
import Grothe.LowerAnalytic.HalfTiltNoise

/-!
# The scalar Gaussian slope estimate for the mixed witness

Excess §2, in the variance-1/2 normalization of HalfTilt. Compare the two
scales 1 ± y to 1. The derivative estimate gains a quartic correction after
integration. At y = 1 this leaves enough slack to use a Lipschitz bound
for the whole exterior. The noise integral lemmas and log tangent argument
are adapted from codex-4db8's ConditionalShift.lean (§§3–4).

Agent-ID: codex-6832, #1389.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.Seven

open MeasureTheory Real Set Filter HalfTilt
open scoped Topology

noncomputable section

private lemma increase {f : ℝ → ℝ} {a b : ℝ} (hab : a ≤ b)
    (hc : ContinuousOn f (Icc a b))
    (hd : ∀ t ∈ Ioo a b, ∃ d : ℝ, HasDerivAt f d t ∧ 0 ≤ d) :
    f a ≤ f b := by
  rw [← interior_Icc] at hd
  have hm := monotoneOn_of_deriv_nonneg (convex_Icc a b) hc
    (fun t h ↦ (hd t h).choose_spec.1.differentiableAt.differentiableWithinAt)
    (fun t h ↦ by rw [(hd t h).choose_spec.1.deriv]; exact (hd t h).choose_spec.2)
  exact hm (left_mem_Icc.mpr hab) (right_mem_Icc.mpr hab) hab

private lemma start {f : ℝ → ℝ} {y : ℝ} (hy : 0 ≤ y) (hz : f 0 = 0)
    (hd : ∀ t ∈ Icc 0 y, ∃ d : ℝ, HasDerivAt f d t ∧ 0 ≤ d) : 0 ≤ f y := by
  have hc : ContinuousOn f (Icc 0 y) :=
    fun t h ↦ (hd t h).choose_spec.1.continuousAt.continuousWithinAt
  exact hz ▸ increase hy hc (fun t h ↦ hd t ⟨h.1.le, h.2.le⟩)

private lemma logOne {y : ℝ} (hy : 0 ≤ y) (hu : y < 1) :
    0 ≤ log (1+y) - log (1-y) - 2*y := by
  refine start (f := fun t ↦ log (1+t) - log (1-t) - 2*t) hy (by simp) ?_
  intro t ht
  have ha : 0 < 1+t := by linarith [ht.1]
  have hb : 0 < 1-t := by linarith [ht.2]
  have hi := hasDerivAt_id' t
  refine ⟨_, (((hi.const_add 1).log ha.ne').sub
    ((hi.const_sub 1).log hb.ne')).sub (hi.const_mul 2), ?_⟩
  field_simp
  nlinarith [sq_nonneg t]

private lemma logTwo {y : ℝ} (hy : 0 ≤ y) (hu : y < 1) :
    0 ≤ (1+y)*log (1+y) + (1-y)*log (1-y) - y^2 := by
  refine start (f := fun t ↦ (1+t)*log (1+t) + (1-t)*log (1-t) - t^2) hy (by simp) ?_
  intro t ht
  have ha : 0 < 1+t := by linarith [ht.1]
  have hb : 0 < 1-t := by linarith [ht.2]
  have h₁ := (hasDerivAt_id' t).const_add 1
  have h₂ := (hasDerivAt_id' t).const_sub 1
  refine ⟨_, ((h₁.mul (h₁.log ha.ne')).add (h₂.mul (h₂.log hb.ne'))).sub
    (hasDerivAt_pow 2 t), ?_⟩
  convert logOne ht.1 (ht.2.trans_lt hu) using 1
  field_simp
  ring

private lemma logThree {y : ℝ} (hy : 0 ≤ y) (hu : y < 1) :
    0 ≤ (1+y)^2*log (1+y) - (1-y)^2*log (1-y) - 2*y - 2*y^3/3 := by
  refine start (f := fun t ↦ (1+t)^2*log (1+t) - (1-t)^2*log (1-t) - 2*t - 2*t^3/3)
    hy (by simp) ?_
  intro t ht
  have ha : 0 < 1+t := by linarith [ht.1]
  have hb : 0 < 1-t := by linarith [ht.2]
  have hi := hasDerivAt_id' t
  have h₁ := hi.const_add 1
  have h₂ := hi.const_sub 1
  have d₁ := (h₁.fun_pow 2).mul (h₁.log ha.ne')
  have d₂ := (h₂.fun_pow 2).mul (h₂.log hb.ne')
  refine ⟨_, (((d₁.sub d₂).sub (hi.const_mul 2)).sub
    (((hasDerivAt_pow 3 t).const_mul 2).div_const 3)), ?_⟩
  convert mul_nonneg (by norm_num : (0:ℝ) ≤ 2) (logTwo ht.1 (ht.2.trans_lt hu)) using 1
  field_simp
  ring

private lemma log_support {p q : ℝ} (hp : 0 < p) (hq : 0 < q) :
    p*(log q - log p) ≤ q-p := by
  have h := log_le_sub_one_of_pos (div_pos hq hp)
  rw [log_div hq.ne' hp.ne'] at h
  have h' := mul_le_mul_of_nonneg_left h hp.le
  rwa [mul_sub p (q/p), mul_div_cancel₀ _ hp.ne', mul_one] at h'

private lemma difference {a b p q c : ℝ} (hb : 0 < b) (hab : b ≤ a)
    (hp : 0 < p) (hq : 0 < q) (hc : 0 < c)
    (h : a*log p - b*log q ≤ (a-b)*log c) :
    a*p - b*q ≤ (a-b)*c := by
  linarith only [mul_le_mul_of_nonneg_left h hp.le,
    mul_le_mul_of_nonneg_left (log_support hp hq) hb.le,
    mul_le_mul_of_nonneg_left (log_support hp hc) (sub_nonneg.mpr hab)]

private lemma scaled_log (x : ℝ) {a : ℝ} (ha : 0 < a) :
    a^2 * log (exp (-(x/a)^2) / a^2) = -x^2 - 2*a^2*log a := by
  rw [log_div (by positivity) (by positivity), log_exp, Real.log_pow]
  push_cast
  field_simp


private abbrev rate : ℝ := 0.3678795

private lemma decay {v : ℝ} (hv : 0 ≤ v) (hu : v ≤ 1) :
    exp (-1 - v/3) ≤ rate * (1-4*v/15) := by
  have he : exp (-1) ≤ rate := by
    rw [exp_neg, inv_le_iff_one_le_mul₀ (exp_pos _)]
    unfold rate
    linarith only [Real.exp_one_gt_d9]
  have hn : 0 ≤ 1 - 4*v/15 := by linarith
  have h : exp (-(v/3)) ≤ 1-4*v/15 := by
    rw [exp_neg, inv_le_iff_one_le_mul₀ (exp_pos _)]
    have hp := Real.sum_le_exp_of_nonneg (by positivity : 0 ≤ v/3) 3
    norm_num [Finset.sum_range_succ, Nat.factorial] at hp
    nlinarith only [mul_le_mul_of_nonneg_right hp hn, hv,
      mul_le_mul_of_nonneg_left hu hv, mul_le_mul_of_nonneg_left hu (sq_nonneg v)]
  rw [sub_eq_add_neg, exp_add]
  exact mul_le_mul he h (exp_pos _).le (by unfold rate; norm_num)

theorem slope_density (x : ℝ) {y : ℝ} (hy : 0 ≤ y) (hu : y < 1) :
    exp (-(x/(1+y))^2) - exp (-(x/(1-y))^2) ≤ 4*y * (rate*(1-4*y^2/15)) := by
  have ha : 0 < 1+y := by linarith
  have hb : 0 < 1-y := by linarith
  have h : (1+y)^2 * log (exp (-(x/(1+y))^2) / (1+y)^2) -
      (1-y)^2 * log (exp (-(x/(1-y))^2) / (1-y)^2) ≤
      ((1+y)^2 - (1-y)^2) * log (exp (-1-y^2/3)) := by
    rw [scaled_log x ha, scaled_log x hb, log_exp]
    linarith only [logThree hy hu]
  have hh := difference (by positivity) (by nlinarith) (by positivity) (by positivity)
    (by positivity) h
  rw [mul_div_cancel₀ _ (by positivity : (1+y)^2 ≠ 0),
    mul_div_cancel₀ _ (by positivity : (1-y)^2 ≠ 0),
    show (1+y)^2 - (1-y)^2 = 4*y by ring] at hh
  exact hh.trans (mul_le_mul_of_nonneg_left
    (decay (sq_nonneg y) (by nlinarith)) (by positivity))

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

private def increment (x r y : ℝ) :=
  √π * ((noise x (r*(1+y)) + noise x (r*|1-y|))/2 - noise x r)

private lemma inc_cont (x r : ℝ) : Continuous (increment x r) := by
  have hn := noise_cont x
  unfold increment
  fun_prop

private lemma inc_deriv (x : ℝ) {r y : ℝ} (hr : 0 < r) (hy : 0 ≤ y) (hu : y < 1) :
    HasDerivAt (increment x r) (r/2 * (exp (-((x/r)/(1+y))^2) -
      exp (-((x/r)/(1-y))^2))) y := by
  have hi := hasDerivAt_id' y
  have d₁ := (noise_deriv x (by positivity : 0 < r*(1+y))).comp y
    ((hi.const_add 1).const_mul r)
  have d₂ := (noise_deriv x (mul_pos hr (sub_pos.mpr hu))).comp y
    ((hi.const_sub 1).const_mul r)
  refine (((((d₁.add d₂).div_const 2).sub_const (noise x r)).const_mul
    (√π)).congr_of_eventuallyEq ?_).congr_deriv ?_
  · filter_upwards [gt_mem_nhds hu] with t ht
    unfold increment
    rw [abs_of_pos (sub_pos.mpr ht)]
    rfl
  · rw [div_mul_eq_div_div, div_mul_eq_div_div]
    field_simp
    ring

private lemma inc_inside (x : ℝ) {r y : ℝ} (hr : 0 < r) (hy : 0 ≤ y) (hu : y ≤ 1) :
    increment x r y ≤ r*rate*(y^2 - 2*y^4/15) := by
  let f := fun t : ℝ ↦ r*rate*(t^2 - 2*t^4/15) - increment x r t
  have hc : Continuous f := by
    have hc' := inc_cont x r
    unfold f
    fun_prop
  have hz : f 0 = 0 := by simp [f, increment]
  apply sub_nonneg.mp
  rw [← hz]
  refine increase (f := f) hy hc.continuousOn ?_
  intro t ht
  have h := ht.2.trans_le hu
  have d := ((hasDerivAt_pow 2 t).sub
    (((hasDerivAt_pow 4 t).const_mul 2).div_const 15)).const_mul (r*rate)
  refine ⟨_, d.sub (inc_deriv x hr ht.1.le h), ?_⟩
  norm_num
  linarith only [mul_le_mul_of_nonneg_left (slope_density (x/r) ht.1.le h)
    (show 0 ≤ r/2 by positivity)]

private lemma inc_outer_deriv (x : ℝ) {r y : ℝ} (hr : 0 < r) (hy : 1 < y) :
    ∃ d : ℝ, HasDerivAt (increment x r) d y ∧ d ≤ r := by
  have hy' : 0 < y := by linarith
  have hi := hasDerivAt_id' y
  have d₁ := (noise_deriv x (by positivity : 0 < r*(1+y))).comp y
    ((hi.const_add 1).const_mul r)
  have d₂ := (noise_deriv x (mul_pos hr (sub_pos.mpr hy))).comp y
    ((hi.sub_const 1).const_mul r)
  refine ⟨r/2 * (exp (-(x/(r*(1+y)))^2) + exp (-(x/(r*(y-1)))^2)), ?_, ?_⟩
  · refine (((((d₁.add d₂).div_const 2).sub_const (noise x r)).const_mul
      (√π)).congr_of_eventuallyEq ?_).congr_deriv ?_
    · filter_upwards [lt_mem_nhds hy] with t ht
      unfold increment
      rw [abs_of_neg (sub_neg.mpr ht), neg_sub]
      rfl
    · field_simp

  · have step (z : ℝ) : exp (-z^2) ≤ 1 := exp_le_one_iff.mpr (neg_nonpos.mpr (sq_nonneg z))
    linarith only [mul_le_mul_of_nonneg_left (step (x/(r*(1+y)))) hr.le,
      mul_le_mul_of_nonneg_left (step (x/(r*(y-1)))) hr.le]

private lemma inc_all (x : ℝ) {r y : ℝ} (hr : 0 < r) (hy : 0 ≤ y) :
    increment x r y ≤ r*rate*y^2 := by
  rcases le_total y 1 with h | h
  · exact (inc_inside x hr hy h).trans (mul_le_mul_of_nonneg_left
      (sub_le_self _ (by positivity)) (by unfold rate; positivity))
  let f := fun t : ℝ ↦ r*t - increment x r t
  have hc : Continuous f := (continuous_const.mul continuous_id').sub (inc_cont x r)
  have hd : f 1 ≤ f y := by
    refine increase h hc.continuousOn ?_
    intro t ht
    obtain ⟨d,hd,hl⟩ := inc_outer_deriv x hr ht.1
    exact ⟨_, ((hasDerivAt_id' t).const_mul r).sub hd, sub_nonneg.mpr (by simpa using hl)⟩
  have hi := inc_inside x hr zero_le_one le_rfl
  have hq : rate*(1^2 - 2*1^4/15) + y - 1 ≤ rate*y^2 := by
    unfold rate
    nlinarith only [sq_nonneg (2*0.3678795*y-1)]
  unfold f at hd
  calc
    _ ≤ r*rate*(1^2 - 2*1^4/15) + r*y - r := by linarith only [hd, hi]
    _ = r * (rate*(1^2 - 2*1^4/15) + y - 1) := by ring
    _ ≤ r * (rate*y^2) := mul_le_mul_of_nonneg_left hq hr.le
    _ = _ := by ring

/-- Uniform in the intercept and the slope, including both singular scales.
The independent real Gaussian in noise has variance 1/2. -/
theorem slope_price (x b : ℝ) {r : ℝ} (hr : 0 < r) :
    π/2 * ((noise x |r+b| + noise x |r-b|)/2 - noise x r) ≤ 0.326025/r*b^2 := by
  have hp : √π ≤ 1.772454 :=
    (sqrt_le_iff).mpr ⟨by norm_num, by linarith only [pi_lt_d20]⟩
  have he : √π/2*rate ≤ 0.326025 := by unfold rate; linarith only [hp]
  have h := inc_all x (y := |b|/r) hr (by positivity)
  have h₁ : r * (1+|b|/r) = r+|b| := by field_simp
  have h₂ : r * |1 - |b|/r| = abs (r - |b|) := by
    calc
      _ = |r * (1 - |b|/r)| := by rw [abs_mul, abs_of_pos hr]
      _ = _ := by rw [mul_sub, mul_one, mul_div_cancel₀ _ hr.ne']
  unfold increment at h
  rw [h₁, h₂, div_pow, sq_abs] at h
  have eq : noise x |r+b| + noise x |r-b| = noise x (r+|b|) + noise x (abs (r - |b|)) := by
    rcases le_total 0 b with hb | hb
    · rw [abs_of_nonneg hb, abs_of_pos (by linarith : 0 < r+b)]
    rw [abs_of_nonpos hb, sub_neg_eq_add, ← sub_eq_add_neg, abs_of_pos (by linarith : 0 < r-b),
      add_comm]
  rw [eq]
  calc
    _ = √π/2 * (√π * ((noise x (r+|b|) + noise x (abs (r - |b|)))/2 - noise x r)) := by
      rw [← mul_assoc, show √π/2 * √π = π/2 by
        rw [div_mul_eq_mul_div, ← sq, sq_sqrt pi_pos.le]]
    _ ≤ √π/2 * (r*rate*(b^2/r^2)) := mul_le_mul_of_nonneg_left h (by positivity)
    _ = (√π/2*rate)/r*b^2 := by field_simp
    _ ≤ _ := by gcongr

variable {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω} [IsProbabilityMeasure μ]
  {X B : Ω → ℝ}

omit [IsProbabilityMeasure μ] in
lemma noise_int (hx : Integrable X μ) (hb : Integrable B μ) :
    Integrable (fun y ↦ noise (X y) (B y)) μ := by
  have h : Integrable (fun p : Ω × ℂ ↦ max |X p.1| (B p.1 * |p.2.re|))
      (μ.prod gaussC) :=
    (hx.abs.comp_fst gaussC).sup (hb.mul_prod integrable_id.re.abs)
  exact h.integral_prod_left

/-- Average over the other coordinates. No independence between X and B
is required and B can have arbitrary order. -/
theorem conditional_slope (hx : Integrable X μ) (hb : Integrable B μ)
    (hs : Integrable (fun y ↦ B y ^ 2) μ) {r : ℝ} (hr : 0 < r) :
    π/2 * (∫ y, (noise (X y) |r+B y| + noise (X y) |r-B y|)/2 ∂μ) ≤
      π/2 * (∫ y, noise (X y) r ∂μ) + 0.326025/r * (∫ y, B y ^ 2 ∂μ) := by
  have hi : Integrable (fun _ ↦ r) μ := integrable_const r
  have hp := noise_int hx (hi.add hb).abs
  have hm := noise_int hx (hi.sub hb).abs
  have hc := noise_int hx hi
  have hav : Integrable (fun y ↦ (noise (X y) |r+B y| + noise (X y) |r-B y|)/2) μ :=
    (hp.add hm).div_const 2
  rw [add_comm (π/2 * _), ← sub_le_iff_le_add, ← mul_sub, ← integral_sub hav hc,
    ← integral_const_mul, ← integral_const_mul]
  exact integral_mono ((hav.sub hc).const_mul _) (hs.const_mul _)
    (fun y ↦ slope_price (X y) (B y) hr)

end

end Grothe.LowerAnalytic.Seven
