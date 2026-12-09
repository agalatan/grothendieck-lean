import Grothe.LowerAnalytic.HalfTiltSectorBernstein

/-!
# Absorbing the cubic term with one small matrix test

The four coefficients in the even direction lie in the closed unit ball.
For each block complete the square against the four response matrices.
This tests a single matrix of the original block size.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector

open Finset

noncomputable section

variable {ι κ : Type*} [Fintype ι] [Fintype κ]

def form2 (M : ι → ι → ℝ) (y : ι → ℝ) : ℝ :=
  ∑ i, y i * ∑ j, M i j * y j

def responseSq (C : κ → ι → ι → ℝ) (y : ι → ℝ) : ℝ :=
  ∑ k, ∑ i, (∑ j, C k i j * y j)^2

/-- This criterion uses CᵀC, so no symmetry hypothesis on C is needed. -/
theorem panel_schur (M : ι → ι → ℝ) (C : κ → ι → ι → ℝ) {η R : ℝ} (hη : 0 < η)
    (h : ∀ y, form2 M y + responseSq C y / (2*η) ≤ (R-η/2) * ∑ i, y i^2)
    (x : κ → ℝ) (hx : ∑ k, x k^2 ≤ 1) (y : ι → ℝ) :
    form2 M y + ∑ k, x k * form2 (C k) y ≤ R * ∑ i, y i^2 := by
  have one (k : κ) : 2*η * (x k * form2 (C k) y) ≤
      (∑ i, (∑ j, C k i j * y j)^2) + η^2 * x k^2 * ∑ i, y i^2 := by
    rw [form2, Finset.mul_sum, Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
    refine Finset.sum_le_sum fun i _ ↦ ?_
    linarith only [sq_nonneg ((∑ j, C k i j * y j) - η*x k*y i)]
  have he := Finset.sum_le_sum (s := Finset.univ) (fun k _ ↦ one k)
  rw [← Finset.mul_sum, Finset.sum_add_distrib, ← Finset.sum_mul, ← Finset.mul_sum] at he
  have hxy := mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hx (sq_nonneg η))
    (show 0 ≤ ∑ i, y i^2 from Finset.sum_nonneg fun _ _ ↦ sq_nonneg _)
  have hc : (∑ k, x k * form2 (C k) y) ≤ responseSq C y / (2*η) + η/2 * ∑ i, y i^2 := by
    rw [← sub_le_iff_le_add, le_div_iff₀ (by positivity)]
    unfold responseSq
    linarith only [he, hxy]
  linarith only [hc, h y]

end

end Grothe.LowerAnalytic.HalfTilt.Sector
