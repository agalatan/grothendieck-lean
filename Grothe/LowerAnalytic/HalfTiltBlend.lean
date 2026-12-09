import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Tactic.Linarith

/-!
# Mixing an identity-tail row with a fixed trial for the pure cubic

Both estimates test the same pair and the same visible cubic. We keep its
pairing `z` until after mixing, then complete a single square. The energy of
the half-difference `k` pays for the identity-tail term.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

private theorem blend_square {d z q : ℝ} (hd : 0 < d) (hz : z^2 ≤ 2*q) (b : ℝ) :
    -2*b*z - d*q ≤ 2*b^2/d := by
  apply (le_div_iff₀ hd).mpr
  linarith only [sq_nonneg (2*b + d*z), mul_le_mul_of_nonneg_left hz (sq_nonneg d)]

/-- Use weight `y` on the fixed trial of radius `w` and weight `1-y` on the
existing row with visible coefficients `ℓ, β` and raw price `R`. Here `p, q, s`
are the squared norms of `Pk, Qh, Qk`, and `τ` is the remote norm. -/
theorem blend_bound {t p q s k z τ y ℓ β R w B : ℝ}
    (hy0 : 0 ≤ y) (hy1 : y ≤ 1) (hp : 0 ≤ p) (hz : z^2 ≤ 2*q)
    (hk : k ≤ 1 - t^2 - q)
    (hold : 25/31*s - p - 94/1953*k ≤ R - 2*ℓ*t - 2*β*z)
    (hnew : 0.7519*s - p ≤ 0.7519/0.752 *
      (B - 2*w*τ + 0.752*τ^2 - 2*0.8129036*t - 2*0.1346442*z)) :
    let A := (1-y)*(0.7519/(25/31))
    let M := y*(0.7519/0.752)
    t^2 - 0.7519*q - p + 0.7519*s ≤
      (1-A*(94/1953))*t^2 - 2*(A*ℓ+M*0.8129036)*t + A*(R+94/1953)
      + M*(B-2*w*τ+0.752*τ^2) + 2*(A*β+M*0.1346442)^2/(0.7519+A*(94/1953)) := by
  let A := (1-y)*(0.7519/(25/31))
  let M := y*(0.7519/0.752)
  have ha : 0 ≤ A := mul_nonneg (sub_nonneg.mpr hy1) (by norm_num)
  have hleft : 0 ≤ 1-y-A := by unfold A; linarith only [hy1]
  have hd : 0 < 0.7519 + A*(94/1953) :=
    add_pos_of_pos_of_nonneg (by norm_num) (mul_nonneg ha (by norm_num))
  have hs := blend_square hd hz (A*β + M*0.1346442)
  have hm := mul_le_mul_of_nonneg_left hold ha
  have hn := mul_le_mul_of_nonneg_left hnew hy0
  have he := mul_le_mul_of_nonneg_left hk (mul_nonneg ha (by norm_num : (0 : ℝ) ≤ 94/1953))
  have hrem := mul_nonneg hleft hp
  dsimp only [A, M] at hm he hs hrem ⊢
  linarith only [hm, hn, he, hs, hrem]

end Grothe.LowerAnalytic.HalfTilt
