import QuantumXY.IntegerCheck
import QuantumXY.Vertex

/-! Common denominator and the degree-10 rational absolute-moment polynomial. -/
noncomputable section
namespace QuantumXY.Refined.Cert

/-- Expose the usual division notation when reasoning about the integer bounds. -/
theorem div_eq {x y : ℕ} : Nat.div x y = x / y := rfl

def val (n : ℕ) : ℝ := (n : ℝ) / U
lemma val_eq (n : ℕ) : val n = (n:ℝ)/1000000 := by norm_num [val, U]
lemma val_nonneg (n : ℕ) : 0 ≤ val n := by rw [val_eq]; positivity
@[simp] lemma val_zero : val 0 = 0 := by norm_num [val_eq]
@[simp] lemma val_one : val U = 1 := by norm_num [val_eq, U]
lemma val_mono {n m : ℕ} (h : n ≤ m) : val n ≤ val m := by
  rw [val_eq, val_eq]
  gcongr

def curve (t : ℝ) : ℝ :=
  6366197/10000000*(1+t^2/3+4*t^4/45+64*t^6/1575+256*t^8/11025+16384*t^10/1091475)

end QuantumXY.Refined.Cert
