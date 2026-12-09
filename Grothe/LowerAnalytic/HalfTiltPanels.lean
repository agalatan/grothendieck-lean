import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# A composite quadrature rule on [0,6]

Each panel contributes one normalized average. A uniform local error
bound survives averaging, as does a uniform perturbation bound on the
integrand when the weights form a probability vector.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory

noncomputable section

/-- Map the reference interval [−1,1] to the panel indexed by `i`. -/
def panelPoint (n : ℕ) (i : Fin n) (t : ℝ) : ℝ :=
  (3 / (n : ℝ)) * (2 * (i : ℝ) + 1 + t)

/-- The average of the thirteen-node estimates over all panels. -/
def panelMean (n : ℕ) (node weight : Fin 13 → ℚ) (F : ℝ → ℝ) : ℝ :=
  (∑ i : Fin n, ∑ j, (weight j : ℝ) * F (panelPoint n i (node j))) / n

variable {n : ℕ}

theorem panelPoint_mem (i : Fin n) {t : ℝ} (ht : |t| ≤ 1) :
    panelPoint n i t ∈ Set.Icc (0 : ℝ) 6 := by
  have hn : (0 : ℝ) < n := by exact_mod_cast Nat.zero_lt_of_lt i.isLt
  have hi : (i : ℝ) + 1 ≤ n := by exact_mod_cast Nat.succ_le_of_lt i.isLt
  have hi' : (0 : ℝ) ≤ i := by positivity
  obtain ⟨hl, hh⟩ := abs_le.mp ht
  unfold panelPoint
  constructor
  · exact mul_nonneg (by positivity) (by linarith)
  · rw [div_mul_eq_mul_div, div_le_iff₀ hn]
    linarith

private theorem mean_error (hn : 0 < n) {A B : Fin n → ℝ} {ε : ℝ}
    (h : ∀ i, |A i - B i| ≤ ε) :
    |(∑ i, A i) / n - (∑ i, B i) / n| ≤ ε := by
  have hp : (0 : ℝ) < n := by exact_mod_cast hn
  rw [← sub_div, ← Finset.sum_sub_distrib, abs_div, abs_of_pos hp, div_le_iff₀ hp]
  refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
  simpa [mul_comm] using Finset.sum_le_sum (s := Finset.univ) (fun i _ ↦ h i)

private theorem integral_panels (hn : 0 < n) {F : ℝ → ℝ} (hF : Continuous F) :
    (∫ x in (0 : ℝ)..6, F x) / 6 =
      (∑ i : Fin n, (∫ t in (-1 : ℝ)..1, F (panelPoint n i t)) / 2) / n := by
  have hp : (0 : ℝ) < n := by exact_mod_cast hn
  let a := fun k : ℕ ↦ 6 * (k : ℝ) / n
  have hs := intervalIntegral.sum_integral_adjacent_intervals (a := a) (n := n)
    (f := F) (μ := volume) (fun _ _ ↦ hF.intervalIntegrable _ _)
  have h₀ : a 0 = 0 := by simp [a]
  have hₙ : a n = 6 := by unfold a; exact mul_div_cancel_right₀ _ hp.ne'
  rw [← Fin.sum_univ_eq_sum_range, h₀, hₙ] at hs
  have hi (i : Fin n) :
      (∫ t in (-1 : ℝ)..1, F (panelPoint n i t)) / 2 =
        (n : ℝ) / 6 * ∫ x in a i..a (i.val + 1), F x := by
    unfold panelPoint
    rw [intervalIntegral.integral_comp_add_left (fun x ↦ F ((3 / (n : ℝ)) * x))
        (2 * (i : ℝ) + 1),
      intervalIntegral.integral_comp_mul_left F (by positivity : 3 / (n : ℝ) ≠ 0),
      smul_eq_mul,
      show 3 / (n : ℝ) * (2 * (i : ℝ) + 1 + -1) = a i by unfold a; ring,
      show 3 / (n : ℝ) * (2 * (i : ℝ) + 1 + 1) = a (i.val + 1) by
        unfold a; push_cast; ring]
    field_simp
    ring
  simp_rw [hi]
  rw [← Finset.mul_sum, hs]
  field_simp

/-- Applying the same error bound on each normalized panel costs that bound
for the average on [0,6], regardless of the number of panels. -/
theorem panelMean_bound (hn : 0 < n) (node weight : Fin 13 → ℚ) {F : ℝ → ℝ}
    (hF : Continuous F) {ε : ℝ}
    (h : ∀ i : Fin n, |(∫ t in (-1 : ℝ)..1, F (panelPoint n i t)) / 2 -
      ∑ j, (weight j : ℝ) * F (panelPoint n i (node j))| ≤ ε) :
    |(∫ x in (0 : ℝ)..6, F x) / 6 - panelMean n node weight F| ≤ ε := by
  rw [integral_panels hn hF, panelMean]
  exact mean_error hn h

/-- A normalized positive rule preserves a uniform error on the sampling interval. -/
theorem panelMean_error (hn : 0 < n) {node weight : Fin 13 → ℚ}
    (hnode : ∀ j, |node j| ≤ 1) (hw : ∀ j, 0 ≤ weight j) (hs : ∑ j, weight j = 1)
    {F G : ℝ → ℝ} {ε : ℝ} (h : ∀ x ∈ Set.Icc (0 : ℝ) 6, |F x - G x| ≤ ε) :
    |panelMean n node weight F - panelMean n node weight G| ≤ ε := by
  unfold panelMean
  refine mean_error hn fun i ↦ ?_
  rw [← Finset.sum_sub_distrib]
  refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
  have hsum : ∑ j, (weight j : ℝ) = 1 := by exact_mod_cast hs
  calc
    _ ≤ ∑ j, (weight j : ℝ) * ε := by
      refine Finset.sum_le_sum fun j _ ↦ ?_
      have hw' : 0 ≤ (weight j : ℝ) := by exact_mod_cast hw j
      rw [← mul_sub, abs_mul, abs_of_nonneg hw']
      exact mul_le_mul_of_nonneg_left (h _ (panelPoint_mem i (by exact_mod_cast hnode j))) hw'
    _ = ε := by rw [← Finset.sum_mul, hsum, one_mul]

end

end Grothe.LowerAnalytic.HalfTilt
