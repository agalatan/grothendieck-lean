import Grothe.LowerAnalytic.HalfTiltProfiles

/-!
# Scalar prices for the nine upper profile bands

The benchmark `B v` is the sum of the two expected moduli before dilation.
Three Rice samples bound `B v - (m/ε) v` on the half-line. The kernel checks
each resulting intercept including the cost of the linear correction.

Agent-ID: codex-4db8, #1245, #1260 and #1373. Retuned by codex-c71e, #1309.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

/-- Price per unit of cubic energy in the undilated comparison. -/
def Band.price (b : Band) : ℚ := if b.lo < 21/25 then 1000/752 else 10000/7564

/-- The uniform estimate holds for every nonnegative variance. -/
def PeakEstimate (b : Band) (B : ℝ → ℝ) : Prop :=
  ∀ v : ℝ, 0 ≤ v → B v - (b.scale : ℝ)/(755406/1000000)*v ≤ b.peakPrice

private def Band.priceOK (b : Band) : Prop :=
  0 < b.scale ∧ 0 < b.energy ∧
  315/1000 * max (b.scale - 1) 0 ≤ b.scale/(755406/1000000) - b.price ∧
  b.scale * b.peakPrice + 2*(b.scale*b.baseCubic)^2/(755406/1000000) ≤ b.c

private instance (b : Band) : Decidable b.priceOK := by unfold Band.priceOK; infer_instance

private theorem prices_checked : bands.all (fun b => decide b.priceOK) = true := by
  decide +kernel

variable {b : Band}

private theorem price_ok (hb : b ∈ bands) : b.priceOK :=
  of_decide_eq_true (List.all_eq_true.mp prices_checked b hb)

theorem scale_pos (hb : b ∈ bands) : 0 < (b.scale : ℝ) := by
  exact_mod_cast (price_ok hb).1

theorem energy_pos (hb : b ∈ bands) : 0 < (b.energy : ℝ) := by
  exact_mod_cast (price_ok hb).2.1

theorem limit_eq_scale (b : Band) :
    (b.limit : ℝ) = (b.scale : ℝ)^2 * b.energy := by
  simp only [Band.limit, Rat.cast_mul, Rat.cast_pow]

theorem scale_price (hb : b ∈ bands) :
    0.315 * max ((b.scale : ℝ) - 1) 0 ≤ (b.scale : ℝ)/(755406/1000000) - b.price := by
  have h := Rat.cast_le (K := ℝ) |>.mpr (price_ok hb).2.2.1
  norm_num at h ⊢
  exact h

/-- Add the cost of the scaled cubic to the uniform Rice price. -/
theorem profile_price {B : ℝ → ℝ} {v : ℝ}
    (hb : b ∈ bands) (h : PeakEstimate b B) (hv : 0 ≤ v) :
    (b.scale : ℝ) * (B v - (b.scale : ℝ)/(755406/1000000)*v) +
      2*((b.scale : ℝ)*b.baseCubic)^2/(755406/1000000) ≤ b.c := by
  have hc := Rat.cast_le (K := ℝ) |>.mpr (price_ok hb).2.2.2
  push_cast at hc
  exact (add_le_add_left (mul_le_mul_of_nonneg_left (h v hv) (scale_pos hb).le) _).trans hc

end Grothe.LowerAnalytic.HalfTilt
