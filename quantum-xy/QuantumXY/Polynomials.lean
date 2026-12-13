import QuantumXY.Cap

/-! Two certificates for the marginal gain. The common denominator depends
affinely on the cross term b uᵢ + a uⱼ, so only its endpoints are needed. -/
noncomputable section
namespace QuantumXY

def charge (t : ℝ) : ℝ := α*(1+t)-1+loss*(1-t)/4
def intercept : ℝ := 2*α-2+loss/2
def gradient : ℝ := 2-loss
def tangent (r t : ℝ) : ℝ := 7/11*(1+r*(2*t-r)/3)
def phaseFloor (t : ℝ) : ℝ :=
  max (tangent 0 t) (max (tangent (-62/100) t) (tangent (62/100) t))
def reward (t : ℝ) : ℝ := boost * phaseFloor t + 2*loss*charge t

private lemma tangent_le (r t : ℝ) : tangent r t ≤ 2/Real.pi * (1+t^2/3) := by
  have hp : (7 : ℝ)/11 ≤ 2/Real.pi :=
    (le_div_iff₀ Real.pi_pos).mpr (by linarith [Real.pi_lt_d4])
  unfold tangent
  linarith only [sq_nonneg (t-r),
    mul_le_mul_of_nonneg_right hp (by positivity : 0 ≤ 1+t^2/3)]

theorem phase_floor (t : ℝ) : phaseFloor t ≤ 2/Real.pi * (1+t^2/3) :=
  max_le (tangent_le _ _) (max_le (tangent_le _ _) (tangent_le _ _))

def ceiling (t m : ℝ) : ℝ := 1+(beta t+1/1000)*m
def width (t m : ℝ) : ℝ := 1+(1-beta t+1/1000)*m
def fixedCost : ℝ := loss*(intercept+gradient/2)
def net (t : ℝ) : ℝ :=
  reward t+loss*gradient*(1-beta t)-fixedCost*(beta t+1/1000)

private def first (r t m : ℝ) : ℝ :=
  (4*c-A*ceiling t m)*(2*ceiling t m-3*m) +
    J*((boost*tangent r t+2*loss*charge t-loss*gradient)*m-loss*intercept*ceiling t m)

private lemma first_left {m : ℝ} (hm : 0 ≤ m) : 0 ≤ first (-62/100) (-1) m := by
  unfold first J ceiling beta c A tangent charge boost gradient intercept loss α
  linarith only [hm, sq_nonneg m]

private lemma first_neg {m : ℝ} (hm : 0 ≤ m) : 0 ≤ first 0 (-31/100) m := by
  unfold first J ceiling beta c A tangent charge boost gradient intercept loss α
  linarith only [hm, sq_nonneg (m-264/1000)]

private lemma first_pos {m : ℝ} (hm : 0 ≤ m) : 0 ≤ first 0 (31/100) m := by
  unfold first J ceiling beta c A tangent charge boost gradient intercept loss α
  linarith only [hm, sq_nonneg (m-303/1000)]

private lemma first_right {m : ℝ} (hm : 0 ≤ m) : 0 ≤ first (62/100) 1 m := by
  unfold first J ceiling beta c A tangent charge boost gradient intercept loss α
  linarith only [hm, sq_nonneg (m-313/1000)]

set_option maxHeartbeats 1500000 in
private lemma between {r t p q m : ℝ} (hp : p ≤ t) (hq : t ≤ q) (hpq : p < q)
    (hl : 0 ≤ first r p m) (hr : 0 ≤ first r q m) : 0 ≤ first r t m := by
  apply nonneg_of_mul_nonneg_right _ (sub_pos.mpr hpq)
  have h₁ := mul_nonneg (sub_nonneg.mpr hq) hl
  have h₂ := mul_nonneg (sub_nonneg.mpr hp) hr
  have h₃ := mul_nonneg (mul_nonneg (sub_nonneg.mpr hp) (sub_nonneg.mpr hq)) (sq_nonneg m)
  simp only [first, ceiling, beta, A, tangent, charge] at h₁ h₂ ⊢
  linarith only [h₁, h₂, mul_nonneg (sub_nonneg.mpr hpq.le) h₃]

theorem first_poly {m t : ℝ} (hm : 0 ≤ m) (ht : -1 ≤ t) (ht' : t ≤ 1) :
    0 ≤ (4*c-A*ceiling t m)*(2*ceiling t m-3*m) +
      J*((reward t-loss*gradient)*m-loss*intercept*ceiling t m) := by
  suffices ∃ r, tangent r t ≤ phaseFloor t ∧ 0 ≤ first r t m by
    obtain ⟨r, hr, h⟩ := this
    unfold first J c boost at h
    unfold J c reward boost
    linarith only [h, mul_le_mul_of_nonneg_right hr hm]
  unfold phaseFloor
  rcases le_total t (-31/100) with h | h
  · refine ⟨-62/100, (le_max_left _ _).trans (le_max_right _ _),
      between ht h (by norm_num) (first_left hm) ?_⟩
    convert first_neg hm using 1
    unfold first tangent
    ring
  rcases le_total t (31/100) with k | k
  · exact ⟨0, le_max_left _ _, between h k (by norm_num) (first_neg hm) (first_pos hm)⟩
  refine ⟨62/100, (le_max_right _ _).trans (le_max_right _ _),
    between k ht' (by norm_num) ?_ (first_right hm)⟩
  convert first_pos hm using 1
  unfold first tangent
  ring

private def second (t m : ℝ) : ℝ :=
  (4*c-A*ceiling t m)*width t m + J*(net t*m-fixedCost)

set_option maxHeartbeats 800000 in
private lemma second_left {t : ℝ} : 0 ≤ second t (2/5) := by
  have h₁ : tangent 0 t ≤ phaseFloor t := le_max_left _ _
  have h₂ : tangent (62/100) t ≤ phaseFloor t :=
    (le_max_right _ _).trans (le_max_right _ _)
  unfold tangent at h₁ h₂
  unfold second J net width ceiling beta c A reward fixedCost charge boost gradient intercept loss α
  rcases le_total t (31/100) with h | h <;>
    linarith only [h, h₁, h₂, sq_nonneg (t-31/100)]

private lemma second_right {t : ℝ} : 0 ≤ second t 1 := by
  have h : tangent 0 t ≤ phaseFloor t := le_max_left _ _
  unfold tangent at h
  unfold second J net width ceiling beta c A reward fixedCost charge boost gradient intercept loss α
  linarith only [h, sq_nonneg (t-784/1000), sq_nonneg (t-783/1000)]

set_option maxHeartbeats 1000000 in
theorem large_product {t m : ℝ} (ht : -1 ≤ t) (ht' : t ≤ 1) (hm : 2/5 ≤ m) (hm' : m ≤ 1) :
    0 ≤ (4*c-A*ceiling t m)*width t m + J*(net t*m-fixedCost) := by
  have h₁ := mul_nonneg (sub_nonneg.mpr hm') (second_left (t := t))
  have h₂ := mul_nonneg (sub_nonneg.mpr hm) (second_right (t := t))
  have h₃ := mul_nonneg (mul_nonneg (sub_nonneg.mpr hm) (sub_nonneg.mpr hm'))
    (mul_nonneg (show 0 ≤ beta t+1/1000 by unfold beta; linarith)
      (show 0 ≤ 1-beta t+1/1000 by unfold beta; linarith))
  simp only [second, width, ceiling, A] at h₁ h₂ ⊢
  linarith only [h₁, h₂, h₃]

end QuantumXY
