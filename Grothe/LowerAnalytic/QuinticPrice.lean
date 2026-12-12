-- Grothe/LowerAnalytic/QuinticPrice.lean
import Grothe.LowerAnalytic.CapTables

/-!
# The cost of the visible fifth-order displacement

On the three sign intervals we dominate the absolute quadratic in |Z|²
by rational quadratics. Rounding the cuts is harmless because each
majorant covers **both** signs on its entire interval. The integrals
use only the existing Gaussian moment tables, including the tail.
Source: #1354, §3 (3). Agent-ID: codex-0ee5, #1344.
-/

set_option warningAsError true

open MeasureTheory Real GrotheKernel

namespace Grothe.LowerAnalytic.Quintic

def lo : ℚ := 59074635/10^8
def hi : ℚ := 218746276/10^8

/-- Coefficients of the upper envelopes outside and inside the middle ring.
The extra 2 in the seventh decimal of the constant covers the root errors. -/
def c₁ (mid : Bool) : ℚ := if mid then -482050600/10^9 else 482051010/10^9
def c₃ (mid : Bool) : ℚ := if mid then 1482050808/10^9 else -1482050807/10^9
def c₅ (mid : Bool) : ℚ := if mid then -288675134/10^9 else 288675135/10^9

/-- An upper endpoint of a signed monomial integral. -/
def upper (c : ℚ) (x : ℚ × ℚ) : ℚ := c * (if 0 ≤ c then x.2 else x.1)

def panelCost (mid : Bool) (x : ℕ → ℚ × ℚ) : ℚ :=
  upper (c₁ mid) (x 1) + upper (c₃ mid) (x 3) + upper (c₅ mid) (x 5)

def charge (mid : Bool) (a b : ℚ) : ℕ → ℚ
  | 0 => panelCost mid (radEnc a b)
  | n+1 => charge mid a ((a+b)/2) n + charge mid ((a+b)/2) b n

def total : ℚ :=
  charge false 0 lo 0 + charge true lo hi 3 + charge false hi 4 3 +
    panelCost false (tailEnc 4)

theorem checked : total < 71021572/10^8 := by native_decide

noncomputable section

/-- The factor left after dividing the displaced quintic by Z. -/
def residual (t : ℝ) : ℝ := (t^2-6*t+6)/√12 - 5/4 + t/4

def poly (m : Bool) (t : ℝ) : ℝ := c₁ m + c₃ m*t + c₅ m*t^2

private theorem round (t : ℝ) (ht : 0 ≤ t) :
    residual t ≤ poly false t - 2/10^7 ∧ -residual t ≤ poly true t - 2/10^7 := by
  have ha : (28867513459:ℝ)/10^11 ≤ 1/√12 := by
    rw [le_div_iff₀ (by positivity)]
    nlinarith only [Real.sq_sqrt (show (0:ℝ) ≤ 12 by norm_num), Real.sqrt_nonneg 12]
  have hb : (1:ℝ)/√12 ≤ 28867513460/10^11 := by
    rw [div_le_iff₀ (by positivity)]
    nlinarith only [Real.sq_sqrt (show (0:ℝ) ≤ 12 by norm_num), Real.sqrt_nonneg 12]
  rw [one_div] at ha hb
  have ha₁ := mul_le_mul_of_nonneg_right ha ht
  have hb₁ := mul_le_mul_of_nonneg_right hb ht
  have ha₂ := mul_le_mul_of_nonneg_right ha (sq_nonneg t)
  have hb₂ := mul_le_mul_of_nonneg_right hb (sq_nonneg t)
  unfold residual poly
  rw [div_eq_mul_one_div (t^2-6*t+6)]
  norm_num [c₁, c₃, c₅]
  constructor <;> linarith only [ha,hb,ha₁,hb₁,ha₂,hb₂,ht,sq_nonneg t]

theorem outside {r : ℝ} (hr : 0 ≤ r) (h : r ≤ lo ∨ (hi : ℝ) ≤ r) :
    |residual (r^2)| ≤ poly false (r^2) := by
  obtain ⟨h₁,h₂⟩ := round _ (sq_nonneg r)
  apply abs_le.mpr
  refine ⟨?_, by linarith only [h₁]⟩
  suffices hh : poly true (r^2) - 2/10^7 ≤ poly false (r^2) by linarith only [h₂,hh]
  norm_num [poly,c₁,c₃,c₅]
  rcases h with h | h
  · have hs := pow_le_pow_left₀ hr h 2
    have hu := sq_nonneg (r^2-(lo:ℝ)^2)
    norm_num [lo] at hs hu
    linarith only [hs,hu]
  · have hs := pow_le_pow_left₀ (by norm_num [hi]) h 2
    have hu := sq_nonneg (r^2-(hi:ℝ)^2)
    norm_num [hi] at hs hu
    linarith only [hs,hu]

theorem inside {r : ℝ} (hl : (lo : ℝ) ≤ r) (hu : r ≤ hi) :
    |residual (r^2)| ≤ poly true (r^2) := by
  obtain ⟨h₁,h₂⟩ := round _ (sq_nonneg r)
  apply abs_le.mpr
  refine ⟨by linarith only [h₂], ?_⟩
  have ha := pow_le_pow_left₀ (by norm_num [lo]) hl 2
  have hb := pow_le_pow_left₀ ((by norm_num [lo] : (0:ℝ) ≤ lo).trans hl) hu 2
  have hc := mul_nonneg (sub_nonneg.mpr ha) (sub_nonneg.mpr hb)
  norm_num [lo,hi,poly,c₁,c₃,c₅] at ha hb hc h₁ ⊢
  linarith only [ha,hb,hc,h₁]

def cost (mid : Bool) (x : ℕ → ℝ) : ℝ :=
  c₁ mid * x 1 + c₃ mid * x 3 + c₅ mid * x 5

private lemma cost_le {x : ℕ → ℝ} {e : ℕ → ℚ × ℚ}
    (h : ∀ i ≤ 16, ((e i).1 : ℝ) ≤ x i ∧ x i ≤ (e i).2) (m : Bool) :
    cost m x ≤ (panelCost m e : ℝ) := by
  have hu (c : ℚ) (i : ℕ) (hi : i ≤ 16) : c*x i ≤ (upper c (e i) : ℝ) := by
    unfold upper
    split
    · push_cast
      exact mul_le_mul_of_nonneg_left (h i hi).2 (by exact_mod_cast ‹(0:ℚ) ≤ c›)
    · push_cast
      exact mul_le_mul_of_nonpos_left (h i hi).1 (by exact_mod_cast le_of_not_ge ‹¬(0:ℚ) ≤ c›)
  unfold cost panelCost
  push_cast
  exact add_le_add (add_le_add (hu _ 1 (by decide)) (hu _ 3 (by decide))) (hu _ 5 (by decide))

theorem charge_le (m : Bool) {a b : ℚ} (ha : 0 ≤ a) (hab : a ≤ b) (hb : b ≤ 8) (n : ℕ) :
    cost m (radI a b) ≤ (charge m a b n : ℝ) := by
  induction n generalizing a b with
  | zero =>
    rw [charge]
    exact cost_le (fun _ hm => radEnc_sound ha hab hb hm) m
  | succ n ih =>
    let c := (a+b)/2
    have h₁ := ih ha (show a ≤ c by unfold c; linarith) (by unfold c; linarith)
    have h₂ := ih (a := c) (by unfold c; linarith) (by unfold c; linarith) hb
    have h (i : ℕ) : radI a b i = radI a c i + radI c b i := by
      exact (intervalIntegral.integral_add_adjacent_intervals
        (Continuous.intervalIntegrable (by fun_prop) _ _)
        (Continuous.intervalIntegrable (by fun_prop) _ _)).symm
    rw [charge, Rat.cast_add]
    refine le_trans (le_of_eq ?_) (add_le_add h₁ h₂)
    unfold cost
    rw [h 1,h 3,h 5]
    ring

def piece (mid : Bool) (w : ℂ → ℝ) (z : ℂ) : ℝ := w z * (‖z‖ * poly mid (‖z‖^2))

private theorem integrate {w : ℂ → ℝ} (hw : Measurable w) (h1 : ∀ z, |w z| ≤ 1)
    {x : ℕ → ℝ} (hx : ∀ i, ∫ z, w z * ‖z‖ ^ i ∂gaussC = x i) (m : Bool) :
    Integrable (piece m w) gaussC ∧ ∫ z, piece m w z ∂gaussC = cost m x := by
  have hp (i : ℕ) : Integrable (fun z => w z * ‖z‖^i) gaussC := by
    refine (integrable_one_add_normSq_pow i).mono'
      (hw.mul (measurable_norm.pow_const i)).aestronglyMeasurable
      (Filter.Eventually.of_forall fun z => ?_)
    rw [Real.norm_eq_abs, abs_mul, abs_pow, abs_norm]
    exact (mul_le_of_le_one_left (by positivity) (h1 z)).trans
      (pow_le_pow_left₀ (norm_nonneg z) (norm_le_one_add_normSq z) _)
  have he : piece m w = fun z =>
      (c₁ m : ℝ)*(w z * ‖z‖^1) + c₃ m*(w z * ‖z‖^3) + c₅ m*(w z * ‖z‖^5) := by
    ext z
    unfold piece poly
    ring
  have i₁ := (hp 1).const_mul (c₁ m : ℝ)
  have i₃ := (hp 3).const_mul (c₃ m : ℝ)
  have i₅ := (hp 5).const_mul (c₅ m : ℝ)
  rw [he]
  refine ⟨(i₁.fun_add i₃).fun_add i₅, ?_⟩
  dsimp only
  rw [integral_add (i₁.fun_add i₃) i₅, integral_add i₁ i₃]
  simp only [integral_const_mul, hx, cost]

private theorem ring_price (m : Bool) {a b : ℚ} (ha : 0 ≤ a) (hab : a ≤ b) (hb : b ≤ 8) (n : ℕ) :
    Integrable (piece m (cellInd a b (-π) π)) gaussC ∧
    (∫ z, piece m (cellInd a b (-π) π) z ∂gaussC) ≤ (charge m a b n : ℝ) := by
  have hm (i : ℕ) : (∫ z, cellInd a b (-π) π z * ‖z‖^i ∂gaussC) = radI a b i := by
    have h := integral_cell (fun _ => 1) measurable_const i
      (show (0:ℝ) ≤ a by exact_mod_cast ha) (show (a:ℝ) ≤ b by exact_mod_cast hab)
      le_rfl (neg_le_self pi_pos.le) le_rfl
    simp only [mul_one, intervalIntegral.integral_const, smul_eq_mul] at h
    rw [h, radI_eq]
    field_simp
    ring
  obtain ⟨i,h⟩ := integrate (measurable_cellInd _ _ _ _) (abs_cellInd_le _ _ _ _) hm m
  exact ⟨i,h.le.trans (charge_le m ha hab hb n)⟩

private theorem tail_price :
    Integrable (piece false (tailInd 4)) gaussC ∧
    (∫ z, piece false (tailInd 4) z ∂gaussC) ≤ (panelCost false (tailEnc 4) : ℝ) := by
  have hm (i : ℕ) : (∫ z, tailInd 4 z * ‖z‖^i ∂gaussC) = tailI 4 i := by
    have h := integral_tail (fun _ => 1) measurable_const i (by norm_num : (0:ℝ) < 4)
    simp only [mul_one, intervalIntegral.integral_const, smul_eq_mul] at h
    rw [h, tailI_eq]
    field_simp
    ring
  obtain ⟨i,h⟩ := integrate (measurable_tailInd _) (abs_tailInd_le _) hm false
  refine ⟨i,h.le.trans (cost_le ?_ false)⟩
  intro j hj
  simpa only [Rat.cast_ofNat] using tailEnc_sound (by norm_num : (1:ℚ) ≤ 4) (by norm_num) hj

def envelope (z : ℂ) : ℝ :=
  piece false (cellInd 0 lo (-π) π) z + piece true (cellInd lo hi (-π) π) z +
    piece false (cellInd hi 4 (-π) π) z + piece false (tailInd 4) z

theorem dominates (z : ℂ) : ‖z‖ * |residual (‖z‖^2)| ≤ envelope z := by
  have h₀ := norm_nonneg z
  have ha : (lo : ℝ) ≤ hi := by norm_num [lo,hi]
  have hb : (hi : ℝ) ≤ 4 := by norm_num [hi]
  simp only [envelope,piece,cellInd,tailInd,Complex.neg_pi_lt_arg,Complex.arg_le_pi,
    and_true,h₀,true_and]
  rcases lt_or_ge ‖z‖ (lo : ℝ) with h | h
  · simp only [h, h.trans_le ha, (h.trans_le ha).trans_le hb, not_le.mpr h,
      not_le.mpr (h.trans_le ha), not_le.mpr ((h.trans_le ha).trans_le hb),
      false_and, ite_true, ite_false, zero_mul, one_mul, add_zero]
    exact mul_le_mul_of_nonneg_left (outside h₀ (.inl h.le)) h₀
  rcases lt_or_ge ‖z‖ (hi : ℝ) with k | k
  · simp only [h, not_lt.mpr h, k, not_le.mpr k, k.trans_le hb, not_le.mpr (k.trans_le hb),
      true_and, false_and, ite_false, ite_true, zero_mul, one_mul, zero_add, add_zero]
    exact mul_le_mul_of_nonneg_left (inside h k.le) h₀
  have he := mul_le_mul_of_nonneg_left (outside h₀ (.inr k)) h₀
  rcases lt_or_ge ‖z‖ 4 with l | l
  · simp [not_lt.mpr h,not_lt.mpr k,k,l,not_le.mpr l]
    exact he
  · simp [not_lt.mpr h,not_lt.mpr k,not_lt.mpr l,l]
    exact he

theorem price : Integrable envelope gaussC ∧ (∫ z, envelope z ∂gaussC) < 71021572/10^8 := by
  obtain ⟨i₀,h₀⟩ := ring_price false (a := 0) (b := lo) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) 0
  obtain ⟨i₁,h₁⟩ := ring_price true (a := lo) (b := hi) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) 3
  obtain ⟨i₂,h₂⟩ := ring_price false (a := hi) (b := 4) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) 3
  obtain ⟨i₃,h₃⟩ := tail_price
  simp only [Rat.cast_zero, Rat.cast_ofNat] at i₀ h₀ i₂ h₂
  unfold envelope
  refine ⟨((i₀.fun_add i₁).fun_add i₂).fun_add i₃, ?_⟩
  rw [integral_add ((i₀.fun_add i₁).fun_add i₂) i₃, integral_add (i₀.fun_add i₁) i₂, integral_add i₀ i₁]
  refine lt_of_le_of_lt (add_le_add (add_le_add (add_le_add h₀ h₁) h₂) h₃) ?_
  have h := (Rat.cast_lt (K := ℝ)).mpr checked
  unfold total at h
  push_cast at h
  exact h

end
end Grothe.LowerAnalytic.Quintic
