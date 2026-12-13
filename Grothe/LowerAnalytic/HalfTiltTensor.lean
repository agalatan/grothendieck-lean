import Grothe.LowerAnalytic.HalfTiltRule
import Mathlib.MeasureTheory.Integral.DominatedConvergence

/-!
# Tensor quadrature for the Gaussian benchmark

Approximate the vertical average first. The horizontal average preserves
its uniform error and commutes with the finite vertical rule. Applying
the horizontal rule at the vertical nodes then incurs one more uniform
error, since the vertical weights are positive and normalized.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Set

private theorem average_error {F G : ℝ → ℝ} (hF : Continuous F) (hG : Continuous G)
    {ε : ℝ} (h : ∀ x ∈ Icc (0 : ℝ) 6, |F x - G x| ≤ ε) :
    |(∫ x in (0 : ℝ)..6, F x) / 6 - (∫ x in (0 : ℝ)..6, G x) / 6| ≤ ε := by
  have h₆ : (0 : ℝ) < 6 := by norm_num
  rw [← sub_div, ← intervalIntegral.integral_sub (hF.intervalIntegrable _ _)
    (hG.intervalIntegrable _ _), abs_div, abs_of_pos h₆, div_le_iff₀ h₆, ← Real.norm_eq_abs]
  have he (x : ℝ) (hx : x ∈ uIoc (0 : ℝ) 6) : ‖F x - G x‖ ≤ ε := by
    rw [uIoc_of_le h₆.le] at hx
    rw [Real.norm_eq_abs]
    exact h x ⟨hx.1.le, hx.2⟩
  simpa only [sub_zero, abs_of_pos h₆] using intervalIntegral.norm_integral_le_of_norm_le_const he

private theorem average_rule (n : ℕ) {F : ℝ → ℝ → ℝ} (hF : Continuous F.uncurry) :
    (∫ x in (0 : ℝ)..6, rule n (F x)) / 6 =
      rule n (fun y ↦ (∫ x in (0 : ℝ)..6, F x y) / 6) := by
  let term (i : Fin n) (j : Fin 15) (x : ℝ) :=
    (weight j : ℝ) * F x (panelPoint n i (node j))
  have hc (i : Fin n) (j : Fin 15) : Continuous (term i j) :=
    continuous_const.mul (hF.comp (continuous_id.prodMk continuous_const))
  have hi (i : Fin n) (_ : i ∈ Finset.univ) :
      IntervalIntegrable (fun x ↦ ∑ j, term i j x) volume 0 6 :=
    (continuous_finsetSum _ (fun j _ ↦ hc i j)).intervalIntegrable _ _
  have hj (i : Fin n) (j : Fin 15) (_ : j ∈ Finset.univ) :
      IntervalIntegrable (term i j) volume 0 6 := (hc i j).intervalIntegrable _ _
  unfold rule panelMean
  rw [intervalIntegral.integral_div, intervalIntegral.integral_finsetSum hi,
    div_right_comm, Finset.sum_div]
  congr 1
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  rw [intervalIntegral.integral_finsetSum (hj i), Finset.sum_div]
  refine Finset.sum_congr rfl fun j _ ↦ ?_
  unfold term
  rw [intervalIntegral.integral_const_mul, mul_div_assoc]

/-- Sum of the two one-dimensional errors for the mean on the square [0,6]². -/
theorem tensor_error {a b v : ℝ} (h : Window a b v) :
    |(∫ x in (0 : ℝ)..6, ∫ y in (0 : ℝ)..6, densityKernel a b v x y) / 36 -
      rule 10 (fun y ↦ rule 20 (fun x ↦ densityKernel a b v x y))| ≤ 266 / 10^16 := by
  have hc : Continuous (densityKernel a b v).uncurry := by
    unfold Function.uncurry densityKernel
    fun_prop
  have hf : Continuous (fun x ↦ (∫ y in (0 : ℝ)..6, densityKernel a b v x y) / 6) :=
    (intervalIntegral.continuous_parametric_intervalIntegral_of_continuous' hc 0 6).div_const 6
  have hg : Continuous (fun x ↦ rule 10 (densityKernel a b v x)) := by
    unfold rule panelMean densityKernel
    fun_prop
  have hy := average_error hf hg (fun _ hx ↦ rule_y h hx)
  rw [intervalIntegral.integral_div, average_rule 10 hc, div_div,
    show (6 : ℝ) * 6 = 36 by norm_num] at hy
  have hx := panelMean_error (by decide : 0 < 10) node_abs_le weight_nonneg weight_sum
    (F := fun y ↦ (∫ x in (0 : ℝ)..6, densityKernel a b v x y) / 6)
    (G := fun y ↦ rule 20 (fun x ↦ densityKernel a b v x y)) (fun _ h' ↦ rule_x h h')
  exact (abs_sub_le _ _ _).trans ((add_le_add hy hx).trans (by norm_num))

end Grothe.LowerAnalytic.HalfTilt
