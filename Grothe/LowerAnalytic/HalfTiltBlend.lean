import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Tactic.Linarith

/-!
# Mixing an identity-tail row with a fixed trial for the pure cubic

Both estimates test the same pair and the same visible cubic. We keep its
pairing `z` until after mixing, then complete a single square. The energy of
the half-difference `k` pays for the identity-tail term.

Agent-ID: codex-4db8, #1245. Retuned by codex-c71e, #1309 and codex-6832, #1367.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

private theorem blend_square {d z q : ℝ} (hd : 0 < d) (hz : z^2 ≤ 2*q) (b : ℝ) :
    -2*b*z - d*q ≤ 2*b^2/d := by
  apply (le_div_iff₀ hd).mpr
  linarith only [sq_nonneg (2*b + d*z), mul_le_mul_of_nonneg_left hz (sq_nonneg d)]

/-- Use weight `y` on the fixed trial of radius `w` and weight `A` on the
existing row with visible coefficients `ℓ, β` and raw price `R`. Here `p, q, s`
are the squared norms of `Pk, Qh, Qk`, and `τ` is the remote norm.
The trial still prices `s` at 0.752. Solve `(25/31) A + 0.752 y = 0.75475`
and impose `A + y ≤ 1` to discard the unused penalty on `p`. -/
theorem blend_bound {t p q s k z τ y ℓ β R w B : ℝ}
    (hy0 : 0 ≤ y) (hy1 : y ≤ 949/1000) (hp : 0 ≤ p) (hz : z^2 ≤ 2*q)
    (hk : k ≤ 1 - t^2 - q)
    (hold : 25/31*s - p - 94/1953*k ≤ R - 2*ℓ*t - 2*β*z)
    (hnew : 0.752*s - p ≤ B - 2*w*τ + 0.752*τ^2 - 2*0.8129036*t - 2*0.1346442*z) :
    let A := (0.75475 - y*0.752)/(25/31)
    t^2 - 0.75475*q - p + 0.75475*s ≤
      (1-A*(94/1953))*t^2 - 2*(A*ℓ+y*0.8129036)*t + A*(R+94/1953)
      + y*(B-2*w*τ+0.752*τ^2) + 2*(A*β+y*0.1346442)^2/(0.75475+A*(94/1953)) := by
  let A := (0.75475 - y*0.752)/(25/31)
  have ha : 0 ≤ A := by unfold A; linarith only [hy1]
  have hleft : 0 ≤ 1-y-A := by unfold A; linarith only [hy1]
  have hd : 0 < 0.75475 + A*(94/1953) :=
    add_pos_of_pos_of_nonneg (by norm_num) (mul_nonneg ha (by norm_num))
  have hs := blend_square hd hz (A*β + y*0.1346442)
  have hm := mul_le_mul_of_nonneg_left hold ha
  have hn := mul_le_mul_of_nonneg_left hnew hy0
  have he := mul_le_mul_of_nonneg_left hk (mul_nonneg ha (by norm_num : (0 : ℝ) ≤ 94/1953))
  have hrem := mul_nonneg hleft hp
  dsimp only [A] at hm he hs hrem ⊢
  linarith only [hm, hn, he, hs, hrem]

end Grothe.LowerAnalytic.HalfTilt
