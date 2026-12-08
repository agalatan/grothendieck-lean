import Grothe.LowerAnalytic.HalfTiltDisk
import Grothe.LowerAnalytic.HalfTiltExp
import Mathlib.Tactic.FieldSimp

/-!
# Integer evaluation of the quadrature integrand

The parameters and coordinates use separate common denominators. Clearing
them in the polynomial and in the argument of the exponential leaves only
the approximation error from `expNum`.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

def paramDen : ℕ := 300000000
def coordDen : ℕ := 20*2^52

private def scaleDen : ℕ := paramDen * coordDen^2

/-- Common denominator for every node and parameter row. -/
def valueDen : ℕ := (paramDen * scaleDen)^2 * 2^128

theorem valueDen_pos : 0 < valueDen := by
  unfold valueDen scaleDen paramDen coordDen
  positivity

/-- Here `u` represents `a+b*(y²+4*v*x²)` at denominator
`paramDen * scaleDen`, and `w` represents `v` at its square. -/
def valueNum (a b v x y : ℕ) : ℕ :=
  let u := a*scaleDen + b*(paramDen*y^2 + 4*v*x^2)
  let w := v*paramDen*scaleDen^2
  let d := (paramDen*scaleDen)^2
  let p := y^2*d + 4*x^2*(w + u^2)
  2*(w+(u+b*scaleDen)*(u+8*b*v*x^2)) * expNum p (coordDen^2*d)

private theorem decode (a b v x y D R : ℝ) (hD : 0 < D) (hR : 0 < R) :
    let s := D*R^2
    let u := a*s + b*(D*y^2 + 4*v*x^2)
    let w := v*D*s^2
    let d := (D*s)^2
    let A := a/D + b/D*((y/R)^2 + 4*(v/D)*(x/R)^2)
    (y^2*d + 4*x^2*(w + u^2))/(R^2*d) =
      (y/R)^2 + 4*(x/R)^2*(v/D + A^2) ∧
    2*(w+(u+b*s)*(u+8*b*v*x^2))/d =
      2*(v/D + (A+b/D)*(A+8*(b/D)*(v/D)*(x/R)^2)) := by
  dsimp only
  constructor <;> field_simp

private theorem kernel_error {a b v x y z : ℝ}
    (ha₀ : 0 ≤ a) (ha : a ≤ 3/5) (hb₀ : 0 ≤ b) (hb : b ≤ 3/20)
    (hv₀ : 0 ≤ v) (hv : v ≤ 1/10) (hx₀ : 0 ≤ x) (hx : x ≤ 6)
    (hy₀ : 0 ≤ y) (hy : y ≤ 6)
    (hz : |z - Real.exp (-(y^2 + 4*x^2*(v+(a+b*(y^2+4*v*x^2))^2)))| ≤ 1/10^16) :
    let A := a+b*(y^2+4*v*x^2)
    |2*(v+(A+b)*(A+8*b*v*x^2))*z - densityKernel a b v x y| ≤ 3/10^14 := by
  let A := a+b*(y^2+4*v*x^2)
  have hA : A ≤ 204/25 := by
    calc
      A ≤ 3/5 + 3/20*((6:ℝ)^2 + 4*(1/10)*6^2) := by unfold A; gcongr
      _ = 204/25 := by norm_num
  have hA₀ : 0 ≤ A := by unfold A; positivity
  have hp : 2*(v+(A+b)*(A+8*b*v*x^2)) ≤ 300 := by
    calc
      _ ≤ 2*((1:ℝ)/10+(204/25+3/20)*(204/25+8*(3/20)*(1/10)*6^2)) := by gcongr
      _ ≤ 300 := by norm_num
  dsimp only [densityKernel]
  rw [← mul_sub, abs_mul, abs_of_nonneg (by positivity : 0 ≤ 2*(v+(A+b)*(A+8*b*v*x^2)))]
  exact (mul_le_mul hp hz (abs_nonneg _) (by norm_num)).trans (by norm_num)

theorem valueNum_error (a b v x y : ℕ)
    (ha : (a:ℝ)/paramDen ≤ 3/5) (hb : (b:ℝ)/paramDen ≤ 3/20)
    (hv : (v:ℝ)/paramDen ≤ 1/10) (hx : (x:ℝ)/coordDen ≤ 6) (hy : (y:ℝ)/coordDen ≤ 6) :
    |(valueNum a b v x y : ℝ)/valueDen - densityKernel ((a:ℝ)/paramDen)
      ((b:ℝ)/paramDen) ((v:ℝ)/paramDen) ((x:ℝ)/coordDen) ((y:ℝ)/coordDen)| ≤ 3/10^14 := by
  have hD : 0 < paramDen := by unfold paramDen; positivity
  have hR : 0 < coordDen := by unfold coordDen; positivity
  have hD' : 0 < (paramDen : ℝ) := by exact_mod_cast hD
  have hR' : 0 < (coordDen : ℝ) := by exact_mod_cast hR
  obtain ⟨he, hp⟩ := decode a b v x y paramDen coordDen hD' hR'
  let u := a*scaleDen + b*(paramDen*y^2 + 4*v*x^2)
  let w := v*paramDen*scaleDen^2
  let d := (paramDen*scaleDen)^2
  let p := y^2*d + 4*x^2*(w + u^2)
  have hz := expNum_error p (coordDen^2*d) (by unfold d scaleDen; positivity)
  dsimp only [valueNum, valueDen, p, d, w, u, scaleDen] at hz ⊢
  -- Keep the denominator as 2^128 to match expNum_error.
  simp only [Nat.cast_add, Nat.cast_mul, Nat.cast_pow, Nat.cast_ofNat] at hz ⊢
  rw [he] at hz
  rw [← div_mul_div_comm, hp]
  exact kernel_error (by positivity) ha (by positivity) hb (by positivity) hv
    (by positivity) hx (by positivity) hy hz

end Grothe.LowerAnalytic.HalfTilt
