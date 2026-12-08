import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Tactic.Linarith

/-!
# The interval between the transported rows and the clipped profiles

Only rows 9 and 10 of the historical witness are needed. The free variables
are the visible amplitude t, the energies p = ‖Pk‖², q = ‖Qh‖², s = ‖Qk‖²
and the real pairing z of Qh with the visible cubic of squared norm two.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

/-- Two supporting planes after expanding the retained squares at 149/200.
The constants are fields one, two and six of the original rows, plus the pad. -/
def ArchivedPlanes (t p s z : ℝ) : Prop :=
  149/200 * s - p ≤ -2 * (6815851586966399/9007199254740992) * t
    - 2 * (4027940465957599/36028797018963968) * z
    + 625211660683819/500000000000000 + 1/10^11 ∧
  149/200 * s - p ≤ -2 * (7058939128553667/9007199254740992) * t
    - 2 * (2205902508200569/18014398509481984) * z
    + 642994263522709/500000000000000 + 1/10^11

/-- Two remote Gram bounds. Here x is the energy of the remote projection. -/
def RemoteGram (t s x : ℝ) : Prop :=
  x / 1.068692 + (s - x) / 0.833838 ≤ 0.951022 - t^2 / 0.833838 ∧
  (0.79 ≤ t → x / 1.057259 + (s - x) / 0.833838 ≤ 0.951022 - t^2 / 0.833838)

private theorem plane_bound {t p q s z l u a b c d f : ℝ}
    (ht : l ≤ t) (ht' : t ≤ u)
    (hz : z^2 ≤ 2*q) (hs : s ≤ a - b*t^2)
    (hplane : 149/200 * s - p ≤ -2*c*t - 2*d*z + f)
    (hb : 0 ≤ 1 - 0.0069*b)
    (hl : (1 - 0.0069*b)*l^2 - 2*c*l + f + 2*d^2/0.7519 + 0.0069*a ≤ 0.713165)
    (hu : (1 - 0.0069*b)*u^2 - 2*c*u + f + 2*d^2/0.7519 + 0.0069*a ≤ 0.713165)
    (hlu : l < u) : t^2 - 0.7519*q - p + 0.7519*s ≤ 0.713165 := by
  have hi : (1 - 0.0069*b)*t^2 - 2*c*t + f + 2*d^2/0.7519 + 0.0069*a ≤ 0.713165 := by
    apply le_of_mul_le_mul_left _ (sub_pos.mpr hlu)
    linarith only [mul_le_mul_of_nonneg_left hl (sub_nonneg.mpr ht'),
      mul_le_mul_of_nonneg_left hu (sub_nonneg.mpr ht),
      mul_nonneg (mul_nonneg hb (sub_nonneg.mpr ht)) (mul_nonneg (sub_nonneg.mpr ht')
        (sub_nonneg.mpr hlu.le))]
  have hsq := sq_nonneg (0.7519*z + 2*d)
  norm_num at hi hs hplane hsq ⊢
  linarith only [hi, hs, hz, hplane, hsq]

/-- A single 30/70 mixture joins the two archived planes. The change of Gram
coefficient at .79 is only needed for the final 63 ten-thousandths. -/
theorem middle_bound {t p q s z x : ℝ} (ht : 0.75881 ≤ t) (ht' : t ≤ 0.7963)
    (hz : z^2 ≤ 2*q) (hx : x + t^2 ≤ Real.pi / 4)
    (hp : ArchivedPlanes t p s z) (hg : RemoteGram t s x) :
    t^2 - 0.7519*q - p + 0.7519*s ≤ 0.713165 := by
  have hs : s ≤ 0.96560 - 1.21975*t^2 := by
    have h := hg.1
    norm_num at h ⊢
    linarith only [h, hx, Real.pi_lt_d20, sq_nonneg t]
  rcases le_total t 0.779 with hu | hl
  · apply plane_bound ht hu hz hs (c := 6815851586966399/9007199254740992)
      (d := 4027940465957599/36028797018963968)
      (f := 625211660683819/500000000000000 + 1/10^11)
    · linarith only [hp.1]
    all_goals norm_num
  rcases le_total t 0.786 with hu | hl'
  · apply plane_bound hl hu hz hs
      (c := (3*6815851586966399 + 7*7058939128553667)/(10*9007199254740992))
      (d := (3*4027940465957599 + 14*2205902508200569)/(10*36028797018963968))
      (f := (3*625211660683819 + 7*642994263522709)/(10*500000000000000) + 1/10^11)
    · linarith only [hp.1, hp.2]
    all_goals norm_num
  have h10 : 149/200 * s - p ≤ -2*(7058939128553667/9007199254740992)*t -
      2*(2205902508200569/18014398509481984)*z +
      (642994263522709/500000000000000 + 1/10^11) := by linarith only [hp.2]
  rcases le_total t 0.79 with hu | hl''
  · apply plane_bound hl' hu hz hs h10 <;> norm_num
  have hs' : s ≤ 0.95897 - 1.21132*t^2 := by
    have h := hg.2 hl''
    norm_num at h ⊢
    linarith only [h, hx, Real.pi_lt_d20, sq_nonneg t]
  apply plane_bound hl'' ht' hz hs' h10 <;> norm_num

end Grothe.LowerAnalytic.HalfTilt
