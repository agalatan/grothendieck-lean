import Grothe.LowerAnalytic.RadialGame.Forms
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Tactic.Linarith

/-!
# Mixing an identity-tail row with a fixed trial for the pure cubic

Retain the same visible cubic pairing z in the two tests and the energy
bound. Completing the square only after mixing turns each price into
two separate quadratic polynomials in t and τ.

Agent-ID: codex-4db8, #1245 and #1373. Retuned by codex-c71e, #1309.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open RadialGame

theorem blend_square {d z q : ℝ} (hd : 0 < d) (hz : z^2 ≤ 2*q) (b : ℝ) :
    -2*b*z - d*q ≤ 2*b^2/d := by
  apply (le_div_iff₀ hd).mpr
  linarith only [sq_nonneg (2*b + d*z), mul_le_mul_of_nonneg_left hz (sq_nonneg d)]

/-- Use weight y on the fixed trial of radius w, A on row 4, and an energy
estimate v for the half-difference. We choose A so that the coefficient
of s is exactly .756372. The cap on y ensures that A + y ≤ 1. -/
theorem blend_bound {t p q s k z τ y ℓ β R w B : ℝ} (m : Method)
    (hy0 : 0 ≤ y) (hy1 : y ≤ 918/1000) (hp : 0 ≤ p) (hz : z^2 ≤ 2*q)
    (hk : let v := plane m
          k ≤ (v.D : ℝ) - 2*v.a*t + v.b*z - v.c*τ - v.r*(t^2+q))
    (hold : 25/31*s - p - 94/1953*k ≤ R - 2*ℓ*t - 2*β*z)
    (hnew : 0.752*s - p ≤ B - 2*w*τ + 0.752*τ^2 - 2*0.8129036*t - 2*0.1346442*z) :
    let A := (0.756372 - y*0.752)/(25/31)
    let L := A*(94/1953)
    let v := plane m
    t^2 - 0.756372*q - p + 0.756372*s ≤
      (1-L*v.r)*t^2 - 2*(A*ℓ+y*0.8129036+L*v.a)*t + A*R + L*v.D - L*v.c*τ
      + y*(B-2*w*τ+0.752*τ^2) +
      2*(A*β+y*0.1346442-L*v.b/2)^2/(0.756372+L*v.r) := by
  let A := (0.756372 - y*0.752)/(25/31)
  have ha : 0 ≤ A := by unfold A; linarith only [hy1]
  have hleft : 0 ≤ 1-y-A := by unfold A; linarith only [hy1]
  have hr : (0 : ℝ) ≤ (plane m).r := by cases m <;> norm_num [plane]
  have hd : 0 < 0.756372 + A*(94/1953)*(plane m).r := by positivity
  have hs := blend_square hd hz (A*β + y*0.1346442-A*(94/1953)*(plane m).b/2)
  have hm := mul_le_mul_of_nonneg_left hold ha
  have hn := mul_le_mul_of_nonneg_left hnew hy0
  have he := mul_le_mul_of_nonneg_left hk (mul_nonneg ha (by norm_num : (0 : ℝ) ≤ 94/1953))
  have hrem := mul_nonneg hleft hp
  dsimp only [A] at hm he hs hrem ⊢
  linarith only [hm, hn, he, hs, hrem]

end Grothe.LowerAnalytic.HalfTilt
