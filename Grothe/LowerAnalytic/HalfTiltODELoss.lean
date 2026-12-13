import Grothe.LowerAnalytic.HalfTiltODELift

/-!
# Reference loss on the positive-amplitude panels

The exact angular masses keep the error small for large translations:
`w * C w 0 ≤ 2` on the whole half-line. The three interpolations receive
a separate allowance after the four scalar errors have been combined.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Radial

open Real Set

private theorem controls (w : ℝ) :
    0 ≤ S w 0 ∧ S w 0 ≤ C w 0 ∧ C w 0 ≤ 1 ∧ w * C w 0 ≤ 2 := by
  have hx := ratio_pos (sq_nonneg w)
  rw [S_zero, C_zero]
  refine ⟨by positivity, ?_, ?_, ?_⟩
  · exact div_le_self (by positivity) (le_add_of_nonneg_right (by positivity))
  · simpa only [Real.sqrt_one] using Real.sqrt_le_sqrt (ratio_le_one (sq_nonneg w))
  · have hb : (w * √(ratio (w^2)))^2 ≤ 4 := by
      rw [mul_pow, sq_sqrt hx.le, ratio]
      field_simp
      linarith
    nlinarith only [hb]

private theorem combined {H F : Axis → ℝ} {w ρ ε : ℝ}
    (hw : w ∈ Icc (0 : ℝ) 10) (hρ : ρ ∈ Icc (0 : ℝ) 1) (hε : 0 ≤ ε)
    (he : ∀ j, |H j - F j| ≤ ε * moment j w 0) :
    |(2*H .mass + 4*w^2*H .sin) - (2*F .mass + 4*w^2*F .sin)| ≤ 164*ε ∧
    |2*w*(H .sin-H .cos) - 2*w*(F .sin-F .cos)| ≤ 8*ε ∧
    |2*w*(ρ*H .sin-√2*H .second) - 2*w*(ρ*F .sin-√2*F .second)| ≤ 16*ε := by
  obtain ⟨hY,hYX,hX,hwX⟩ := controls w
  have hw₀ := hw.1
  have hρ₀ := hρ.1
  have hwY : w*S w 0 ≤ 2 := (mul_le_mul_of_nonneg_left hYX hw₀).trans hwX
  have hw₂ : w^2*S w 0 ≤ 20 := by
    rw [sq, mul_assoc]
    exact (mul_le_mul_of_nonneg_left hwY hw₀).trans (by linarith only [hw.2])
  have h₀ := he .mass
  have h₁ := he .sin
  have h₂ := he .cos
  have h₃ := he .second
  norm_num [moment, beta] at h₀ h₁ h₂ h₃
  refine ⟨?_, ?_, ?_⟩
  · rw [show (2*H .mass + 4*w^2*H .sin) - (2*F .mass + 4*w^2*F .sin) =
        2*(H .mass-F .mass) + 4*w^2*(H .sin-F .sin) by ring]
    refine (abs_add_le _ _).trans ?_
    rw [abs_mul, abs_mul, abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 2),
      abs_of_nonneg (by positivity : 0 ≤ 4*w^2)]
    refine (add_le_add (mul_le_mul_of_nonneg_left h₀ (by norm_num : (0 : ℝ) ≤ 2))
      (mul_le_mul_of_nonneg_left h₁ (by positivity : 0 ≤ 4*w^2))).trans ?_
    linarith only [mul_le_mul_of_nonneg_right hX hε, mul_le_mul_of_nonneg_right hw₂ hε]
  · rw [← mul_sub, sub_sub_sub_comm, abs_mul,
      abs_of_nonneg (by positivity : 0 ≤ 2*w)]
    refine (mul_le_mul_of_nonneg_left ((abs_sub _ _).trans (add_le_add h₁ h₂))
      (by positivity : 0 ≤ 2*w)).trans ?_
    linarith only [mul_le_mul_of_nonneg_right hwX hε]
  · rw [← mul_sub, sub_sub_sub_comm, ← mul_sub, ← mul_sub (√2), abs_mul,
      abs_of_nonneg (by positivity : 0 ≤ 2*w)]
    have hrt : √2 ≤ (3 : ℝ)/2 := by nlinarith [sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)]
    have ht : |ρ*(H .sin-F .sin)-√2*(H .second-F .second)| ≤ 4*ε*C w 0 := by
      refine (abs_sub _ _).trans ?_
      rw [abs_mul, abs_mul, abs_of_nonneg hρ₀, abs_of_nonneg (sqrt_nonneg _)]
      refine (add_le_add (mul_le_mul hρ.2 h₁ (abs_nonneg _) zero_le_one)
        (mul_le_mul hrt h₃ (abs_nonneg _) (by norm_num))).trans ?_
      linarith only [mul_nonneg hY hε]
    refine (mul_le_mul_of_nonneg_left ht (by positivity : 0 ≤ 2*w)).trans ?_
    linarith only [mul_le_mul_of_nonneg_right hwX hε]

theorem reference_loss {w ρ s u v P Q R : ℝ} {H F : Axis → ℝ}
    (hw : w ∈ Icc (0 : ℝ) 10) (hρ : ρ ∈ Icc (0 : ℝ) 1)
    (hs : 0.05 ≤ s) (hu : |u| ≤ 2*s) (hv : |v| ≤ 2*s)
    (he : ∀ j, |H j - F j| ≤ 1/134217728 * moment j w 0)
    (hP : |2*F .mass + 4*w^2*F .sin - P| ≤ 1/33554432)
    (hQ : |2*w*(F .sin-F .cos) - Q| ≤ 1/33554432)
    (hR : |2*w*(ρ*F .sin-√2*F .second) - R| ≤ 1/33554432) :
    |(2*H .mass + 4*w^2*H .sin + u*(2*w*(H .sin-H .cos)) +
      v*(2*w*(ρ*H .sin-√2*H .second))) - (P+u*Q+v*R)| ≤ 0.00053*s^2 := by
  obtain ⟨hC,hA,hB⟩ := combined hw hρ (by norm_num : (0 : ℝ) ≤ 1/134217728) he
  have h₀ := (abs_sub_le _ _ _).trans (add_le_add hC hP)
  have h₁ := (abs_sub_le _ _ _).trans (add_le_add hA hQ)
  have h₂ := (abs_sub_le _ _ _).trans (add_le_add hB hR)
  have hs₀ : 0 ≤ 2*s := by linarith only [hs]
  rw [add_sub_add_comm, add_sub_add_comm, ← mul_sub u, ← mul_sub v]
  refine (abs_add_le _ _).trans ((add_le_add (abs_add_le _ _) le_rfl).trans ?_)
  rw [abs_mul, abs_mul]
  refine (add_le_add (add_le_add h₀ (mul_le_mul hu h₁ (abs_nonneg _) hs₀))
    (mul_le_mul hv h₂ (abs_nonneg _) hs₀)).trans ?_
  nlinarith only [hs, sq_nonneg (s-0.05)]

end Grothe.LowerAnalytic.HalfTilt.Sector.Radial
