import Grothe.LowerAnalytic.HalfTiltExcess

/-!
# A cubic price for a whole ball of perturbations

Write c for the real pairing and v for the squared perturbation.
For any nonnegative g with g times the sum of the two squared norms
at most one, the price has one quadratic and one cubic part. Taking
g to be the reciprocal of the squared reference norm plus a cap on v
makes both parts polynomial in the perturbation. Pairing opposite
signs leaves only a quadratic dependence on the odd coordinates.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Grothe.Lower

noncomputable section

def ballPrice (g r c v : ℝ) : ℝ :=
  v - g*c^2 + g*c*(g*(2-g*r^2)*c^2 - v)

/-- The gap is a weighted sum of three squares. Here t is the change
of modulus and f is the modulus remainder times the reference norm. -/
theorem ballPrice_gap {g r c v t f : ℝ} (hf : f = 2*r*t-2*c) (hv : v = f+t^2) :
    ballPrice g r c v - f = (1-g*c)*(t-g*c*r)^2 + (g*c)^2*t^2 +
      g*c^2*(1-g*(r^2+v)) := by
  rw [hv, hf]
  unfold ballPrice
  ring

theorem excess_ballPrice {x d : ℂ} {g : ℝ} (hx : 0 < ‖x‖)
    (hg : 0 ≤ g) (hcap : g*(‖x‖^2+‖d‖^2) ≤ 1) :
    excess x d ≤ ballPrice g ‖x‖ (hre x d) (‖d‖^2) / ‖x‖ := by
  rw [le_div_iff₀ hx, ← sub_nonneg]
  have h₁ : hre x d ≤ ‖x‖^2+‖d‖^2 := by
    linarith only [(le_abs_self _).trans (abs_hre_le x d), sq_nonneg (‖x‖-‖d‖),
      sq_nonneg ‖x‖, sq_nonneg ‖d‖]
  have hh := sub_nonneg.mpr ((mul_le_mul_of_nonneg_left h₁ hg).trans hcap)
  have hc := sub_nonneg.mpr hcap
  have hf : excess x d * ‖x‖ = 2*‖x‖*(‖x+d‖-‖x‖)-2*hre x d := by
    rw [excess, sub_mul, mul_assoc, div_mul_cancel₀ _ hx.ne']
    ring
  have hv : ‖d‖^2 = excess x d * ‖x‖ + (‖x+d‖-‖x‖)^2 := by
    rw [hf]
    have h : ‖x+d‖^2 = ‖x‖^2 + 2*hre x d + ‖d‖^2 := by
      simp only [Complex.sq_norm, Complex.normSq_apply, Complex.add_re, Complex.add_im, hre_eq]
      ring
    linarith only [h]
  rw [ballPrice_gap hf hv]
  positivity

def evenOddPrice (g r a b u v z : ℝ) : ℝ :=
  u + v - g*(a^2+b^2) + g*(g*(2-g*r^2)*a*(a^2+3*b^2) - a*(u+v) - 2*b*z)

theorem ballPrice_pair (g r a b u v z : ℝ) :
    ballPrice g r (a+b) (u+v+2*z) + ballPrice g r (a-b) (u+v-2*z) =
      2 * evenOddPrice g r a b u v z := by
  unfold ballPrice evenOddPrice
  ring

/-- With g fixed for a ball, this single estimate works down to zero
amplitude. The cubic terms all contain an even coefficient. -/
theorem ballPrice_pair_upper {x : ℂ} (e o : ℂ) {g : ℝ} (hx : 0 < ‖x‖) (hg : 0 ≤ g)
    (hp : g*(‖x‖^2+‖e+o‖^2) ≤ 1) (hm : g*(‖x‖^2+‖e-o‖^2) ≤ 1) :
    ‖x+e+o‖ + ‖x+e-o‖ ≤ 2*‖x‖ + 2*(hre x e / ‖x‖) +
      evenOddPrice g ‖x‖ (hre x e) (hre x o) (‖e‖^2) (‖o‖^2) (hre e o) / ‖x‖ := by
  have h := add_le_add (excess_ballPrice hx hg hp) (excess_ballPrice hx hg hm)
  have hs : ‖e+o‖^2 = ‖e‖^2 + ‖o‖^2 + 2*hre e o ∧
      ‖e-o‖^2 = ‖e‖^2 + ‖o‖^2 - 2*hre e o := by
    simp only [hre_eq, Complex.sq_norm, Complex.normSq_apply, Complex.add_re, Complex.add_im,
      Complex.sub_re, Complex.sub_im]
    constructor <;> ring
  rw [excess, excess, ← add_assoc x e o, ← add_sub_assoc x e o, hs.1, hs.2,
    show hre x (e+o) = hre x e + hre x o by rw [hre, hre, hre, mul_add, Complex.add_re],
    show hre x (e-o) = hre x e - hre x o by rw [hre, hre, hre, mul_sub, Complex.sub_re],
    ← add_div, ballPrice_pair, mul_div_assoc, add_div, sub_div] at h
  linarith only [h]

end

end Grothe.LowerAnalytic.HalfTilt
