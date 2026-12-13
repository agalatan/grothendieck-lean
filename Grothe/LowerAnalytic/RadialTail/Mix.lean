import Grothe.Lower.Basic

/-!
# Keeping the change of law and the two cubic tests together

All variables here are real. The two test bounds refer to the same squared error
outside the remote cubic subspace. Mixing the tests first cancels this error.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.RadialTail

def e : ℚ := 756372/1000000
def nu : ℚ := 975/10000000000
def cap : ℚ := 71313546549/100000000000
def target : ℚ := cap - nu*(1-cap)

/-- The expected separation of the reference phases may lose up to 690 times the
Gaussian deficit. The support includes that same deficit with a negative sign. -/
theorem law_absorption {a d k g : ℝ} (ha : 0 ≤ a) (hu : a ≤ 0.00144)
    (hd : 0 ≤ d) (hk : g - 0.0001 - 690*d ≤ k) :
    -d - a*k + a^2/8*(3.18 + 3.18) ≤ -a*(g - 0.0001 - a*3.18/4) := by
  have hc : 0 ≤ 1 - 690*a := by linarith
  linarith only [mul_nonneg hd hc, mul_le_mul_of_nonneg_left hk ha]

/-- At one fixed dilation, remove the nonremote energy while retaining the
separation term, with the same coefficient on all intervals. -/
theorem mix_tests {y k x H r e m a w n g : ℝ}
    (hH : 0 ≤ H) (hw : 0 ≤ w) (hw' : w ≤ 1)
    (hc : w*m*a = 2*n) (hr : (1-w)*r+w/e ≤ 0)
    (hp : y ≤ x + r*H) (hq : y - m*a*k ≤ x + H/e - m*a*g) :
    y - 2*n*k ≤ x - 2*n*g := by
  have hs := mul_nonpos_of_nonpos_of_nonneg hr hH
  rw [← hc]
  simp only [div_eq_mul_inv] at hq hs
  linarith only [hs, mul_le_mul_of_nonneg_left hp (sub_nonneg.mpr hw'),
    mul_le_mul_of_nonneg_left hq hw]

/-- A price for a second dilation bounds the same Rice function at the actual
variance. Only the variance cutoff and the difference of the two slopes enter. -/
theorem price_gain {m r e v v₀ y p q : ℝ}
    (hm : 0 ≤ m) (hr : m ≤ r) (he : 0 < e) (hv : v ≤ v₀)
    (hq : y - r/e*v ≤ q) :
    m*(y-m/e*v) ≤ m*p - m*(p-q-(r-m)/e*v₀) := by
  have hs := mul_le_mul_of_nonneg_left hv (div_nonneg (sub_nonneg.mpr hr) he.le)
  rw [div_eq_mul_inv] at hs hq
  simp only [div_eq_mul_inv]
  linarith only [mul_le_mul_of_nonneg_left hs hm, mul_le_mul_of_nonneg_left hq hm]

/-- The variance cuts used on the central intervals include both endpoints. -/
theorem variance_cases {v y b low high mass₁ mass₂ : ℝ} (split : Bool)
    (small : v ≤ 0.04 → y ≤ b - low)
    (all : 0.04 ≤ v → y ≤ b - mass₁)
    (middle : 0.04 ≤ v → v ≤ 0.0406 → y ≤ b - (mass₁ + high))
    (large : 0.0406 ≤ v → y ≤ b - mass₂) :
    y ≤ b - min low (if split then min (mass₁ + high) mass₂ else mass₁) := by
  rcases le_total v 0.04 with h | h
  · exact (small h).trans (sub_le_sub_left (min_le_left _ _) _)
  refine le_trans ?_ (sub_le_sub_left (min_le_right _ _) _)
  cases split
  · exact all h
  rcases le_total v 0.0406 with hl | hl
  · exact (middle h hl).trans (sub_le_sub_left (min_le_left _ _) _)
  · exact (large hl).trans (sub_le_sub_left (min_le_right _ _) _)

end Grothe.LowerAnalytic.RadialTail
