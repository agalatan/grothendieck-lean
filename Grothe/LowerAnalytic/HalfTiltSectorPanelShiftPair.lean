import Grothe.LowerAnalytic.HalfTiltSectorPanelShift
import Grothe.LowerAnalytic.HalfTiltSectorPanelAlgebra
import Grothe.LowerAnalytic.HalfTiltSectorPair

/-!
# Applying the shifted cubic majorant to a complex perturbation

The real pairing of the reference field with the perturbation supplies
the scalar argument of the cubic. Expanding the squared modulus gives
the panel form plus constant and linear terms.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel

open Grothe.Lower

noncomputable section

/-- The factor L is included on both sides to avoid division in the price. -/
def ShiftBound (L g V A B C D : ℝ) : Prop :=
  ∀ c y : ℝ, c^2 ≤ V → L*(2*y) ≤ (1-g*c)*y^2 + L*(A+B*c+C*c^2+D*c^3)

variable {L g V h K A B C D : ℝ}

theorem shiftBound_of_K (hL : 0 < L) (hV : g^2*V < 1)
    (hK : 0 ≤ K) (hk : L*g^4 ≤ K*((1-g^2*V)*(1-g*h)^2)) :
    let A := L+K*V*h^2
    let B := g*A-2*K*V*h
    let C := g*B+K*(V-h^2)
    let D := g*C+2*K*h
    ShiftBound L g V A B C D := by
  intro A B C D c y hc
  have hu := mul_le_mul_of_nonneg_left (shiftPoly_bound hL hc hV hK hk y) hL.le
  rw [mul_add, mul_div_cancel₀ _ hL.ne'] at hu
  exact hu

private theorem sq_add (X d : ℂ) :
    ‖X+d‖^2 = ‖X‖^2 + 2*hre X d + ‖d‖^2 := by
  simp only [Complex.sq_norm, Complex.normSq_apply, Complex.add_re, Complex.add_im, hre_eq]
  ring

theorem shift_panel (hb : ShiftBound L g V A B C D) (X d : ℂ) (hc : (hre X d)^2 ≤ V) :
    L*(2*‖X+d‖) ≤ ‖X‖^2+L*A + (2-g*‖X‖^2+L*B)*hre X d +
      panelForm 1 (L*C-2*g) (-g) (L*D) X d := by
  have h := hb _ ‖X+d‖ hc
  rw [sq_add] at h
  rw [form_identity]
  linarith only [h]

end

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel
