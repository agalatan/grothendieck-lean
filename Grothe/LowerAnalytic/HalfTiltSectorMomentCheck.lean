import Grothe.LowerAnalytic.CapTablesMk
import Grothe.LowerAnalytic.HalfTiltSectorAlgebra
import Grothe.LowerAnalytic.HalfTiltSectorRadial

/-!
# Two factors in the Fourier moment calculation

Enclose each power of the square root of two by interval multiplication.
The real part of a power of i is determined exactly by its index modulo four.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector

open GrotheKernel Grothe.Interval Real

namespace Weighted

def rootPow : ℕ → Ival
  | 0 => ofRatI 1
  | n+1 => mulI (rootPow n) sqrt2I

theorem mem_rootPow (n : ℕ) : mem (√2 ^ n) (rootPow n) := by
  induction n with
  | zero => simpa only [rootPow, pow_zero, Rat.cast_one] using mem_ofRatI 1
  | succ n ih =>
    rw [rootPow, pow_succ]
    exact mem_mul ih mem_sqrt2I

def realPhase (n : ℕ) : ℚ :=
  if n % 4 = 0 then 1 else if n % 4 = 2 then -1 else 0

theorem realPhase_cast (n : ℕ) : (realPhase n : ℝ) = (Complex.I ^ n).re := by
  unfold realPhase
  rw [Complex.I_pow_eq_pow_mod]
  have h : n % 4 < 4 := Nat.mod_lt _ (by decide)
  generalize n % 4 = k at h ⊢
  interval_cases k <;> simp [Complex.I_sq, Complex.I_pow_three]

end Weighted

end Grothe.LowerAnalytic.HalfTilt.Sector
