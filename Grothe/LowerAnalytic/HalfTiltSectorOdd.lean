import Grothe.LowerAnalytic.HalfTiltSectorCubic

/-!
# Eliminating high powers of the odd perturbation

Fix the squared length of the odd coefficient vector using the sphere
constraint. Then L can be taken to be that length times the squared
operator norm of the odd field. The new price is quadratic in the odd
coordinates, with no restriction on the size of the even perturbation.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Grothe.Lower

noncomputable section

/-- All the terms beyond quadratic order in the odd coordinates, before
division by the positive interpolation denominator. -/
def oddTail (U V H C : ℝ) : ℝ :=
  (3*U-C)*V^2 + 12*V*H + V^3

def oddTailPrice (U V H C L T δ : ℝ) : ℝ :=
  (3*U*L+(L-T)*L)*V + 12*L*H - (C-T)*(2*δ*V-δ^2)

/-- The price is affine in both V and H. Its slack consists of a term
vanishing at the cap and a square centred at a free node. -/
theorem oddTail_le {U V H C L T : ℝ} (δ : ℝ) (hu : 0 ≤ U) (hv : 0 ≤ V) (hh : 0 ≤ H)
    (hl : V ≤ L) (ht : T ≤ L) (hc : T ≤ C) :
    oddTail U V H C ≤ oddTailPrice U V H C L T δ := by
  have hp : 0 ≤ L+V-T := by linarith only [hv, ht]
  have h₁ : 0 ≤ (L-V)*(3*U*V+12*H+V*(L+V-T)) :=
    mul_nonneg (sub_nonneg.mpr hl) (by positivity)
  have h₂ := mul_nonneg (sub_nonneg.mpr hc) (sq_nonneg (V-δ))
  unfold oddTail oddTailPrice
  linarith only [h₁, h₂]

/-- U is the even squared modulus, V the odd squared modulus, and H the
square of their real pairing. -/
def reducedCubic (m n U V H L T δ : ℝ) : ℝ :=
  let C := 2*m^2 + m*n + 2*n^2
  normCubic m n U + V/m +
    ((U-m^2)*(3*U-m^2-2*m*n-4*n^2)*V + 4*(3*U-C)*H +
      oddTailPrice U V H C L T δ)/(m*n*(m+n)^3)

set_option maxHeartbeats 600000 in
private theorem paired_expansion (m n : ℝ) (x y : ℂ) :
    pairedCubic m n x y =
      let U := ‖x‖^2
      let V := ‖y‖^2
      let H := (hre x y)^2
      let C := 2*m^2 + m*n + 2*n^2
      normCubic m n U + V/m +
        ((U-m^2)*(3*U-m^2-2*m*n-4*n^2)*V + 4*(3*U-C)*H +
          oddTail U V H C)/(m*n*(m+n)^3) := by
  unfold pairedCubic normCubic oddTail
  ring

theorem reducedCubic_upper {m n L T : ℝ} (hm : 0 < m) (hn : 0 < n) (x y : ℂ)
    (δ : ℝ) (hl : ‖y‖^2 ≤ L) (ht : T ≤ L) (hc : T ≤ 2*m^2 + m*n + 2*n^2) :
    ‖x+y‖ + ‖x-y‖ ≤ reducedCubic m n (‖x‖^2) (‖y‖^2) ((hre x y)^2) L T δ := by
  refine (pairedCubic_upper hm hn x y).trans ?_
  rw [paired_expansion]
  unfold reducedCubic
  exact add_le_add le_rfl (div_le_div_of_nonneg_right
    (add_le_add le_rfl (oddTail_le δ (sq_nonneg _) (sq_nonneg _) (sq_nonneg _) hl ht hc))
    (by positivity))

end

end Grothe.LowerAnalytic.HalfTilt
