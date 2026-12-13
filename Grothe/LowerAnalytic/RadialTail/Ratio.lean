import Grothe.LowerAnalytic.RadialTail.Kernel

/-!
# The scalar test for the change of law

For b(x) = x²/(a+x²) the second derivative is 2 h(x²).
This file checks the scaled potential, its first two derivatives, and bounded
derivatives of the radial profile through order three on the positive half-line.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail.Test

open Set

def h (a s : ℝ) : ℝ := a*(a-3*s)/(a+s)^3
def d (a s : ℝ) : ℝ := 6*a*(s-a)/(a+s)^4
def d₂ (a s : ℝ) : ℝ := 6*a*(5*a-3*s)/(a+s)^5
def d₃ (a s : ℝ) : ℝ := 24*a*(3*s-7*a)/(a+s)^6
def potential (a c y : ℝ) : ℝ := -((c*y)^2/(a+(c*y)^2))/c
def deriv (a c y : ℝ) : ℝ := -2*a*(c*y)/(a+(c*y)^2)^2

variable {a c s : ℝ}

theorem kernel_eq (a s : ℝ) : d a s = -kernel a s := by unfold d kernel; ring

theorem origin (a c : ℝ) : deriv a c 0 = 0 := by simp [deriv]

theorem first (ha : 0 < a) (hc : 0 < c) (y : ℝ) :
    HasDerivAt (potential a c) (deriv a c y) y := by
  have H := ((hasDerivAt_id' y).const_mul c).pow 2
  have hp : 0 < a + (c*y)^2 := by positivity
  convert ((H.div (H.const_add a) hp.ne').neg.div_const c) using 1
  · rfl
  unfold deriv
  norm_num
  field_simp
  ring

theorem second (ha : 0 < a) (c y : ℝ) :
    HasDerivAt (deriv a c) (-2*c*h a (c^2*y^2)) y := by
  have H := (hasDerivAt_id' y).const_mul c
  have hp : 0 < a + (c*y)^2 := by positivity
  convert (H.const_mul (-2*a)).div (((H.pow 2).const_add a).pow 2)
    (pow_ne_zero 2 hp.ne') using 1
  · rfl
  unfold h
  rw [← mul_pow]
  norm_num
  field_simp
  ring

theorem dh (ha : 0 < a) (hs : 0 ≤ s) : HasDerivAt (h a) (d a s) s := by
  have H := hasDerivAt_id' s
  have hp : 0 < a + s := by positivity
  convert (((H.const_mul 3).const_sub a).const_mul a).div ((H.const_add a).pow 3)
    (pow_ne_zero 3 hp.ne') using 1
  · rfl
  unfold d
  norm_num
  field_simp
  ring

theorem dd (ha : 0 < a) (hs : 0 ≤ s) : HasDerivAt (d a) (d₂ a s) s := by
  have H := hasDerivAt_id' s
  have hp : 0 < a + s := by positivity
  convert ((H.sub_const a).const_mul (6*a)).div ((H.const_add a).pow 4)
    (pow_ne_zero 4 hp.ne') using 1
  · rfl
  unfold d₂
  norm_num
  field_simp
  ring

theorem dd₂ (ha : 0 < a) (hs : 0 ≤ s) : HasDerivAt (d₂ a) (d₃ a s) s := by
  have H := hasDerivAt_id' s
  have hp : 0 < a + s := by positivity
  convert (((H.const_mul 3).const_sub (5*a)).const_mul (6*a)).div
    ((H.const_add a).pow 5) (pow_ne_zero 5 hp.ne') using 1
  · rfl
  unfold d₃
  norm_num
  field_simp
  ring

theorem continuous (ha : 0 < a) : ContinuousOn (d₃ a) (Ici 0) := by
  unfold d₃
  refine ContinuousOn.div (by fun_prop) (by fun_prop) (fun s hs ↦ ?_)
  have : 0 ≤ s := hs
  positivity

private theorem quotient {x c : ℝ} (ha : 0 < a) (hs : 0 ≤ s) (hc : 0 ≤ c)
    (hx : |x| ≤ c*(a+s)) (k : ℕ) : |x/(a+s)^(k+1)| ≤ c/a^k := by
  rw [abs_div, abs_of_pos (by positivity : 0 < (a+s)^(k+1)), pow_succ]
  calc
    _ ≤ c*(a+s)/((a+s)^k*(a+s)) := div_le_div_of_nonneg_right hx (by positivity)
    _ = c/(a+s)^k := mul_div_mul_right _ _ (by positivity)
    _ ≤ _ := div_le_div_of_nonneg_left hc (by positivity)
      (pow_le_pow_left₀ ha.le (le_add_of_nonneg_right hs) k)

def bound (a : ℝ) := 3*a/a^2 + 6*a/a^3 + 30*a/a^4 + 168*a/a^5

theorem bounded (ha : 0 < a) (hs : 0 ≤ s) :
    |h a s| ≤ bound a ∧ |d a s| ≤ bound a ∧ |d₂ a s| ≤ bound a ∧
      |d₃ a s| ≤ bound a := by
  have h₀ : |a*(a-3*s)| ≤ 3*a*(a+s) := by
    rw [abs_mul, abs_of_pos ha, mul_assoc, mul_left_comm (3 : ℝ)]
    exact mul_le_mul_of_nonneg_left (abs_le.mpr (by constructor <;> linarith)) ha.le
  have h₁ : |6*a*(s-a)| ≤ 6*a*(a+s) := by
    rw [abs_mul, abs_of_pos (by positivity : 0 < 6*a)]
    exact mul_le_mul_of_nonneg_left (abs_le.mpr (by constructor <;> linarith)) (by positivity)
  have h₂ : |6*a*(5*a-3*s)| ≤ 30*a*(a+s) := by
    rw [abs_mul, abs_of_pos (by positivity : 0 < 6*a),
      show 30*a*(a+s) = 6*a*(5*(a+s)) by ring]
    exact mul_le_mul_of_nonneg_left (abs_le.mpr (by constructor <;> linarith)) (by positivity)
  have h₃ : |24*a*(3*s-7*a)| ≤ 168*a*(a+s) := by
    rw [abs_mul, abs_of_pos (by positivity : 0 < 24*a),
      show 168*a*(a+s) = 24*a*(7*(a+s)) by ring]
    exact mul_le_mul_of_nonneg_left (abs_le.mpr (by constructor <;> linarith)) (by positivity)
  unfold h d d₂ d₃ bound
  refine ⟨(quotient ha hs (by positivity) h₀ 2).trans ?_,
    (quotient ha hs (by positivity) h₁ 3).trans ?_, (quotient ha hs (by positivity) h₂ 4).trans ?_,
    (quotient ha hs (by positivity) h₃ 5).trans ?_⟩ <;>
    linarith only [show (0:ℝ) ≤ 3*a/a^2 by positivity, show (0:ℝ) ≤ 6*a/a^3 by positivity,
      show (0:ℝ) ≤ 30*a/a^4 by positivity, show (0:ℝ) ≤ 168*a/a^5 by positivity]

end Grothe.LowerAnalytic.RadialTail.Test
