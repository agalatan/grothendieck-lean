import QuantumXY.Phase

/-! The partially entangled pair has Schmidt weights 15 and 2, normalized
by √229. Its transverse correlation is 60/229 and each marginal loses 8/229.
Only two intervals, with a common endpoint 79/125, are needed. -/
noncomputable section
namespace QuantumXY

def loss : ℝ := 8/229
def boost : ℝ := 60/229
def beta (t : ℝ) : ℝ := (1+t)/2
def phaseFloor (t : ℝ) : ℝ := 7/11*(1+(31/50)*(2*t-31/50)/3)
def reward (t : ℝ) : ℝ := boost * phaseFloor t + loss * (1+t)

/-- The absolute phase moment dominates a quadratic. Its tangent is enough. -/
theorem phase_floor (t : ℝ) : phaseFloor t ≤ 2/Real.pi * (1+t^2/3) := by
  have hp : (7 : ℝ)/11 ≤ 2/Real.pi :=
    (le_div_iff₀ Real.pi_pos).mpr (by linarith [Real.pi_lt_d4])
  unfold phaseFloor
  linarith only [sq_nonneg (t-31/50),
    mul_le_mul_of_nonneg_right hp (by positivity : 0 ≤ 1+t^2/3)]

private def mid : ℝ := 632/1000
private def slope : ℝ := 23/1000
private def poly (t m z E : ℝ) : ℝ :=
  (4*c + 4*(1-c)*E - A*z)*(2*z-3*m) + 4*(1-c)*(reward t*m - loss*z)

private lemma at_left {m : ℝ} (hm : 0 ≤ m) : 0 ≤ poly (-1) m 1 0 := by
  unfold poly c A reward boost phaseFloor loss
  linarith only [hm]

private lemma at_mid {m : ℝ} (hm : 0 ≤ m) :
    0 ≤ poly mid m (1+beta mid*m) 0 := by
  unfold poly c A reward boost phaseFloor loss beta mid
  linarith only [hm, sq_nonneg (m-2786/10000)]

/-- Reduce the right endpoint by the curvature contribution of the excess line. -/
private lemma at_right {m : ℝ} (hm : 0 ≤ m) :
    0 ≤ poly 1 m (1+m) (slope*(1-mid)) - 4*(1-c)*slope*(1-mid)^2*m := by
  unfold poly c A reward boost phaseFloor loss slope mid
  linarith only [hm, sq_nonneg (m-414/1000)]

private lemma near_right {m : ℝ} (hm : 0 ≤ m) :
    0 ≤ poly (49/50) m (1+m) (slope*(49/50-mid)) := by
  unfold poly c A reward boost phaseFloor loss slope mid
  linarith only [hm, sq_nonneg (m-41/100)]

set_option maxHeartbeats 800000 in
private lemma low {t m : ℝ} (hm : 0 ≤ m) (ht : -1 ≤ t) (ht' : t ≤ mid) :
    0 ≤ poly t m (1+beta t*m) 0 := by
  have h₁ := mul_nonneg (sub_nonneg.mpr ht') (at_left hm)
  have h₂ := mul_nonneg (sub_nonneg.mpr ht) (at_mid hm)
  have h₃ := mul_nonneg (mul_nonneg (sub_nonneg.mpr ht) (sub_nonneg.mpr ht')) (sq_nonneg m)
  simp only [poly, c, A, reward, boost, phaseFloor, loss, beta] at h₁ h₂ ⊢
  unfold mid at h₁ h₂ h₃
  linarith only [h₁, h₂, h₃]

set_option maxHeartbeats 1000000 in
private lemma high {t m : ℝ} (hm : 0 ≤ m) (ht : mid ≤ t) (ht' : t ≤ 1) :
    0 ≤ poly t m (1+beta t*m) (slope*(t-mid)) := by
  have h₁ := mul_nonneg (sub_nonneg.mpr ht') (at_mid hm)
  have h₂ := mul_nonneg (sub_nonneg.mpr ht) (at_right hm)
  have h₃ := mul_nonneg (mul_nonneg (sub_nonneg.mpr ht) (sub_nonneg.mpr ht')) (sq_nonneg m)
  have h₄ := mul_nonneg (sq_nonneg (t-mid)) hm
  simp only [poly, c, A, reward, boost, phaseFloor, loss, beta] at h₁ h₂ ⊢
  unfold slope at h₂ ⊢
  unfold mid at h₁ h₂ h₃ h₄ ⊢
  linarith only [h₁, h₂, h₃, h₄]

/- From the polynomial certificate to the actual edge contribution. The
denominator is bounded below even when the SDP vectors are approximate. -/
set_option maxHeartbeats 800000 in
private lemma pay {s m z t E R G η : ℝ} (hs : 2*m ≤ s)
    (hz : 1 ≤ z) (hz' : z ≤ 2) (hη : 0 ≤ η) (hs' : s ≤ z+η)
    (he : 0 ≤ E) (he' : E ≤ R) (hg : 0 ≤ G)
    (hgain : reward t*m-loss*s ≤ (2*s-3*m)*G) (hpoly : 0 ≤ poly t m z E) :
    A*s ≤ 4*c+4*(1-c)*(R+G)+7*η := by
  let d := 2*(z+η)-3*m
  have hd : 1/2 ≤ d := by unfold d; linarith
  have h₁ : 0 ≤ d*(4*c+4*(1-c)*(E+G)-A*z+6*η) := by
    have hg' := mul_le_mul_of_nonneg_right hs' hg
    have heη := mul_nonneg he hη
    have hzη := mul_le_mul_of_nonneg_right hz' hη
    have hdη := mul_le_mul_of_nonneg_right hd hη
    unfold poly at hpoly
    simp only [c, A, loss, d] at hpoly hgain hdη ⊢
    linarith only [hpoly, hgain, hη, hg', heη, hzη, hdη, hs']
  have h₂ := nonneg_of_mul_nonneg_right h₁ (by linarith : 0 < d)
  unfold c A at h₂ ⊢
  linarith only [h₂, he', hs', hη]

theorem edge_scalar {F : ℝ → ℝ} (hf : Phase F)
    {s m t G η : ℝ} (ht : -1 ≤ t) (ht' : t ≤ 1) (hm : 0 ≤ m) (hm' : m ≤ 1)
    (hs : 2*m ≤ s) (hcap : s ≤ 1+m) (hη : 0 ≤ η)
    (hs' : t ≤ 49/50 → s ≤ 1+beta t*m+η) (hg : 0 ≤ G)
    (hgain : reward t*m-loss*s ≤ (2*s-3*m)*G) :
    A*s ≤ 4*c+4*(1-c)*(excess F t + G)+7*η := by
  rcases le_total t (49/50) with h | h
  · have hb : 0 ≤ beta t := by unfold beta; linarith
    have hb' : beta t ≤ 1 := by unfold beta; linarith
    have hz : 1 ≤ 1+beta t*m := by nlinarith
    have hz' : 1+beta t*m ≤ 2 := by nlinarith
    rcases le_total t mid with hmid | hmid
    · exact pay hs hz hz' hη (hs' h) le_rfl (excess_nonneg hf ht ht') hg hgain
        (low hm ht hmid)
    · exact pay hs hz hz' hη (hs' h) (mul_nonneg (by norm_num [slope])
        (sub_nonneg.mpr hmid)) (line65 hf (by unfold mid at hmid; linarith) ht') hg hgain
        (high hm hmid ht')
  · have hr : reward (49/50) ≤ reward t := by
      unfold reward boost phaseFloor loss
      linarith
    have he : slope*(49/50-mid) ≤ excess F t := by
      unfold slope mid
      linarith [line65 hf (by linarith : 632/1000 ≤ t) ht']
    apply pay hs (show 1 ≤ 1+m by linarith) (by linarith) hη (by linarith)
      (by norm_num [slope, mid]) he hg _ (near_right hm)
    linarith only [hgain, mul_le_mul_of_nonneg_right hr hm]

end QuantumXY
