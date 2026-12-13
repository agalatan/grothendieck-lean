import Grothe.Lower.HalfTiltGrid
import Grothe.LowerAnalytic.RadialTail.Mix

/-!
# Reusing the pure cubic bound below the peak

At low amplitude the projected half-difference already controls its mass.
In the middle range, if the mass k is small, raise it to 0.18 in the scalar
grid. Raise s by 0.0001 times the mass difference and p by 0.752 times the
change in s. This preserves every fixed-radius trial and improves every
fourth-row constraint. The grid objective increases by more than the missing
separation penalty. No new sample or rectangle is needed.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.RadialTail

open Grothe.Lower HalfTilt RadialGame

private lemma enough {k y : ℝ} (hk : 0.18 ≤ k) (hm : y ≤ 0.71313546588) :
    y - 2*nu*k ≤ (target : ℝ) := by
  norm_num [target, cap, nu]
  linarith only [hk,hm]

theorem low {t p q s k : ℝ} (ht : 0 ≤ t) (ht' : t ≤ 0.726) (hp : 0 ≤ p) (hq : 0 ≤ q)
    (hs : s ≤ k) (hm : t^2 - 0.756372*q - p + 0.756372*s ≤ 0.71313546588) :
    t^2 - 0.756372*q - p + 0.756372*s - 2*nu*k ≤ (target : ℝ) := by
  rcases le_total 0.18 k with h | h
  · exact enough h hm
  norm_num [target, cap, nu]
  linarith only [pow_le_pow_left₀ ht ht' 2,hp,hq,hs,h]

private theorem room {t q z τ : ℝ} (ht : 0.726 ≤ t) (ht' : t ≤ 0.8012)
    (hd : τ^2 + t^2 ≤ Real.pi/4) (hq : q ≤ 0.1) (hz : z^2 ≤ 2*q)
    (m : Method) :
    let v := plane m
    (0.18 : ℝ) ≤ (v.D : ℝ) - 2*v.a*t + v.b*z - v.c*τ - v.r*(t^2+q) := by
  have ht₂ := pow_le_pow_left₀ (by linarith only [ht] : 0 ≤ t) ht' 2
  have hτ : τ ≤ 0.6 := by nlinarith [Real.pi_lt_d20]
  have hl : -0.45 ≤ z := by nlinarith
  cases m <;> norm_num [plane] <;> linarith only [ht',ht₂,hq,hτ,hl]

/-- These are exactly the four inputs of the existing middle grid, together
with s ≤ k. -/
theorem middle {t p q s k z τ : ℝ}
    (ht : 0.726 ≤ t) (ht' : t ≤ 0.8012) (hu : 0 ≤ τ) (hdisk : τ^2 + t^2 ≤ Real.pi/4)
    (hp : 0 ≤ p) (hz : z^2 ≤ 2*q) (hs : s ≤ k)
    (hk : ∀ m : Method, let v := plane m
      k ≤ (v.D : ℝ) - 2*v.a*t + v.b*z - v.c*τ - v.r*(t^2+q))
    (hprices : ∀ a : Option TiltPrice, (a ≠ none → 0 < τ) → 25/31*s - p - 94/1953*k ≤
      ((a.elim (1.2213 : ℚ) TiltPrice.intercept : ℚ) : ℝ) -
        2*a.elim (0 : ℚ) TiltPrice.radius*τ + 25/31*τ^2 + capPad - 2*row04.ell*t - 2*row04.beta*z)
    (h4 : 25/31*s - p - 94/1953*k ≤
      (row04.cap : ℝ) + capPad - 2*row04.ell*t - 2*row04.beta*z)
    (h6 : GridTrials t p s z τ) :
    t^2 - 0.756372*q - p + 0.756372*s - 2*nu*k ≤ (target : ℝ) := by
  rcases le_total 0.18 k with h | h
  · exact enough h (grid_bound ht ht' hu hdisk hp hz hk hprices h4 h6)
  rcases le_total q 0.1 with hq | hq
  · let Δ := 0.0001*(0.18-k)
    have hΔ : 0 ≤ Δ := by unfold Δ; linarith only [h]
    have he : 25/31*(s+Δ) - (p+0.752*Δ) - 94/1953*0.18 ≤ 25/31*s-p-94/1953*k := by
      unfold Δ
      linarith only [h]
    have ht₆ : GridTrials t (p+0.752*Δ) (s+Δ) z τ := by
      intro g hg
      linarith only [h6 g hg]
    have hnew := grid_bound ht ht' hu hdisk (by positivity : 0 ≤ p+0.752*Δ) hz
      (room ht ht' hdisk hq hz) (fun a ha ↦ he.trans (hprices a ha)) (he.trans h4) ht₆
    unfold Δ at hnew
    norm_num [target, cap, nu]
    linarith only [hnew,h]
  norm_num [target, cap, nu]
  linarith only [pow_le_pow_left₀ (by linarith only [ht] : 0 ≤ t) ht' 2,hq,hp,hs,h]

end Grothe.LowerAnalytic.RadialTail
