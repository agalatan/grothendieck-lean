import Grothe.LowerAnalytic.HalfTiltVariation

/-!
# Two bounds on the modulus remainder

The global bound is linear in the perturbation. Away from the origin,
the tangent to the square root gives a quadratic bound. At zero the
convention for the first variation is division by zero in ℝ.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Grothe.Lower

noncomputable section

def excess (x d : ℂ) : ℝ := 2*‖x+d‖ - 2*‖x‖ - 2*(hre x d / ‖x‖)

theorem excess_global (x d : ℂ) : excess x d ≤ ‖d‖^2 / 4 + 16 := by
  have hh : |hre x d / ‖x‖| ≤ ‖d‖ := by
    by_cases h : x = 0
    · simp [h]
    rw [abs_div, abs_norm, div_le_iff₀ (norm_pos_iff.mpr h), mul_comm]
    exact abs_hre_le x d
  unfold excess
  linarith only [(abs_le.mp hh).1, norm_add_le x d, sq_nonneg (‖d‖ - 8)]

theorem excess_local {x : ℂ} (hx : 0 < ‖x‖) (d : ℂ) :
    excess x d ≤ ‖d‖^2 / ‖x‖ := by
  have h : ‖x+d‖^2 = ‖x‖^2 + 2*hre x d + ‖d‖^2 := by
    simp only [← Complex.normSq_eq_norm_sq, Complex.normSq_apply, Complex.add_re,
      Complex.add_im, hre_eq]
    ring
  rw [le_div_iff₀ hx, excess, sub_mul, mul_assoc, div_mul_cancel₀ _ hx.ne']
  nlinarith only [h, sq_nonneg (‖x+d‖ - ‖x‖)]

variable {X D : ℂ → ℂ}

theorem excess_int (hX : Integrable X gaussC) (hD : Integrable D gaussC) :
    Integrable (fun z => excess (X z) (D z)) gaussC :=
  ((((hX.add hD).norm.const_mul 2).sub (hX.norm.const_mul 2)).sub
    ((normalized_int hX hD).const_mul 2))

theorem excess_integral (hX : Integrable X gaussC) (hD : Integrable D gaussC) :
    (∫ z, excess (X z) (D z) ∂gaussC) =
      2*(∫ z, ‖X z+D z‖ ∂gaussC) - 2*(∫ z, ‖X z‖ ∂gaussC) -
        2*(∫ z, hre (X z) (D z) / ‖X z‖ ∂gaussC) := by
  have h₁ : Integrable (fun z => 2 * ‖X z + D z‖) gaussC :=
    (hX.add hD).norm.const_mul (2:ℝ)
  have h₂ := hX.norm.const_mul (2:ℝ)
  have h₃ := (normalized_int hX hD).const_mul (2:ℝ)
  unfold excess
  rw [integral_sub (h₁.sub' h₂) h₃, integral_sub h₁ h₂]
  simp only [integral_const_mul]

end

end Grothe.LowerAnalytic.HalfTilt
