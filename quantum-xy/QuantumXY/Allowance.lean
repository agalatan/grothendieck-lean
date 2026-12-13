import QuantumXY.Phase
import Mathlib.Analysis.Real.Sqrt

/-! The scalar allowance for an edge. On each interval the appropriate quartic
lies above its secant. This gives a short exact alternative to Bernstein subdivision. -/
noncomputable section
namespace QuantumXY

private def quartic (f g x : ℝ) : ℝ :=
  (f-g*x^2)*(1+x)^2 - A*(1-x^2) + B

private lemma secant {f g l r x : ℝ} (hl : 0 ≤ l) (hlr : l < r)
    (hx : l ≤ x) (hx' : x ≤ r) (hg : 0 ≤ g)
    (hl' : 0 ≤ quartic f g l) (hr' : 0 ≤ quartic f g r)
    (hq : 0 ≤ g - f - A + 2*g*(l+r) + g*(l^2+l*r+r^2)) :
    0 ≤ quartic f g x := by
  let q := g - f - A + 2*g*(l+r) + g*(l^2+l*r+r^2)
  have hr := hl.trans hlr.le
  have hx0 := hl.trans hx
  have h : 0 ≤ q + g*(2+l+r)*x + g*x^2 :=
    add_nonneg (add_nonneg hq (by positivity)) (by positivity)
  apply nonneg_of_mul_nonneg_right _ (sub_pos.mpr hlr)
  rw [show (r-l)*quartic f g x =
    (r-x)*quartic f g l + (x-l)*quartic f g r +
    (r-l)*(x-l)*(r-x)*(q + g*(2+l+r)*x + g*x^2) by unfold q quartic; ring]
  exact add_nonneg (add_nonneg (mul_nonneg (sub_nonneg.mpr hx') hl')
    (mul_nonneg (sub_nonneg.mpr hx) hr')) (mul_nonneg (mul_nonneg
      (mul_nonneg (sub_nonneg.mpr hlr.le) (sub_nonneg.mpr hx)) (sub_nonneg.mpr hx')) h)

private lemma use_line {a b e v : ℝ} (h : a+b*(1-2*v^2) ≤ e)
    (hp : 0 ≤ quartic (4*c-A+4*(1-c)*(a+b)) (8*(1-c)*b) v) :
    A*(1-v^2)-B ≤ (4*c-A+4*(1-c)*e)*(1+v)^2 := by
  have H := mul_le_mul_of_nonneg_right h (sq_nonneg (1+v))
  unfold quartic c at hp
  unfold c
  linarith only [H, hp]

variable {F : ℝ → ℝ}

set_option maxHeartbeats 800000 in
private theorem edge_poly (hf : Phase F) {v : ℝ} (hv : 0 ≤ v) (hv' : v ≤ 1/2) :
    A*(1-v^2)-B ≤ (4*c-A+4*(1-c)*excess F (1-2*v^2))*(1+v)^2 := by
  have ht : 0 ≤ 1-2*v^2 := by nlinarith
  have ht' : 1-2*v^2 ≤ 1 := by nlinarith
  by_cases h₁ : v ≤ 33/100
  · apply use_line (line82 hf ht ht')
    apply secant (by norm_num) (by norm_num) hv h₁ <;> norm_num [quartic, c, A, B]
  by_cases h₂ : v ≤ 38/100
  · apply use_line (line72 hf ht ht')
    apply secant (by norm_num) (by norm_num) (le_of_not_ge h₁) h₂ <;>
      norm_num [quartic, c, A, B]
  by_cases h₃ : v ≤ 42/100
  · apply use_line (line70 hf ht ht')
    apply secant (by norm_num) (by norm_num) (le_of_not_ge h₂) h₃ <;>
      norm_num [quartic, c, A, B]
  have h := mul_nonneg (excess_nonneg hf (by linarith : -1 ≤ 1-2*v^2) ht')
    (sq_nonneg (1+v))
  unfold A B c
  nlinarith only [h, h₃, sq_nonneg (v-42/100)]

def beta (t : ℝ) : ℝ := (1+t)/2
def radius (t : ℝ) : ℝ := 1/(1+Real.sqrt (1-beta t))
def allowance (F : ℝ → ℝ) (t : ℝ) : ℝ := 4*c+4*(1-c)*excess F t

lemma allowance_base (hf : Phase F) {t : ℝ} (ht : -1 ≤ t) (ht' : t ≤ 1) :
    A ≤ allowance F t := by
  unfold allowance A c
  linarith [excess_nonneg hf ht ht']

/-- Inequality (7), with the positive part taken before multiplication. -/
theorem edge_scalar (hf : Phase F) {t : ℝ} (ht : -1 ≤ t) (ht' : t ≤ 1) :
    A + max (A*beta t-B) 0 * (radius t)^2 ≤ allowance F t := by
  rcases le_total (A*beta t-B) 0 with h | h
  · rw [max_eq_right h, zero_mul, add_zero]
    exact allowance_base hf ht ht'
  rw [max_eq_left h]
  let v := Real.sqrt (1-beta t)
  have hv : 0 ≤ v := Real.sqrt_nonneg _
  have hv2 : v^2 = 1-beta t := Real.sq_sqrt (by unfold beta; linarith)
  have hv' : v ≤ 1/2 := by
    unfold A beta B at h
    unfold beta at hv2
    nlinarith
  have H := edge_poly hf hv hv'
  rw [show 1-2*v^2 = t by unfold beta at hv2; linarith, show 1-v^2 = beta t by linarith] at H
  change A + (A*beta t-B)*(1/(1+v))^2 ≤ 4*c+4*(1-c)*excess F t
  have hpos : 0 < 1+v := by linarith
  field_simp
  linarith only [H]

/-- At the nearly parallel endpoint no inverse stability estimate is needed. -/
theorem endpoint_scalar (hf : Phase F) {t : ℝ} (ht : 19/20 ≤ t) (ht' : t ≤ 1) :
    2*A-B ≤ allowance F t := by
  unfold allowance A B c
  linarith [line82 hf (by linarith : 0 ≤ t) ht']

end QuantumXY
