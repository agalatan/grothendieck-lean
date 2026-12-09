import Grothe.LowerAnalytic.HalfTiltSectors
import Grothe.LowerAnalytic.CapPolar

/-!
# A uniform inverse estimate for translated visible cubics

At squared radius at least ten, the visible cubic expands distances
to every other point by a factor at least one. Inside this disk the
visible cubic stays a distance at least 10/3 from shifts of norm ten.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Real Grothe.Lower Set

private lemma row_range {a : TiltRow} (ha : a ∈ profiles) :
    0.54 ≤ (a.l:ℝ)-2*a.β ∧ (a.l:ℝ)-2*a.β ≤ 0.56 ∧
    0.134 ≤ (a.β:ℝ) ∧ (a.β:ℝ) ≤ 0.144 := by
  simp only [profiles, List.mem_cons, List.not_mem_nil, or_false] at ha
  rcases ha with rfl | rfl | rfl <;> norm_num [TiltRow.six, TiltRow.seven, TiltRow.peak]

private theorem root {l b : ℝ} (ha : 0.54 ≤ l-2*b) (hb : 0 ≤ b) (q : ℂ) :
    ∃ u, Lf l b u = -q := by
  let f (r : ℝ) := r * (l + b*(r^2-2))
  have hs : ‖q‖ ∈ Icc (f 0) (f (2*‖q‖)) := by
    refine ⟨by simp [f], ?_⟩
    have hu : 1/2 ≤ l + b*((2*‖q‖)^2-2) := by
      linarith only [ha, mul_nonneg hb (sq_nonneg (2*‖q‖))]
    unfold f
    linarith only [mul_le_mul_of_nonneg_left hu (norm_nonneg q)]
  obtain ⟨r, hr, he⟩ := intermediate_value_Icc (by positivity : 0 ≤ 2*‖q‖)
    (show ContinuousOn f _ from (by unfold f; fun_prop)) hs
  let A := l + b*(r^2-2)
  have hp : 0 < A := by unfold A; linarith only [ha, mul_nonneg hb (sq_nonneg r)]
  have hn : ‖-q / (A:ℂ)‖ = r := by
    rw [norm_div, norm_neg, Complex.norm_real, Real.norm_eq_abs, abs_of_pos hp,
      div_eq_iff hp.ne']
    exact he.symm
  refine ⟨-q / (A:ℂ), ?_⟩
  rw [Lf, Complex.normSq_eq_norm_sq, hn]
  exact div_mul_cancel₀ _ (Complex.ofReal_ne_zero.mpr hp.ne')

private lemma expand {l b : ℝ} (ha : 0.54 ≤ l-2*b) (hb : 0.134 ≤ b)
    {z : ℂ} (ht : 10 ≤ Complex.normSq z) (u : ℂ) :
    ‖z-u‖ ≤ ‖Lf l b z - Lf l b u‖ := by
  have he : hre (z-u) (Lf l b z - Lf l b u) =
      (l-2*b+b*(Complex.normSq z + Complex.normSq u)/2)*‖z-u‖^2 +
      b/2*(Complex.normSq z-Complex.normSq u)^2 := by
    simp only [hre_eq, Lf, ← Complex.normSq_eq_norm_sq, Complex.normSq_apply,
      Complex.sub_re, Complex.sub_im, Complex.mul_re, Complex.mul_im,
      Complex.ofReal_re, Complex.ofReal_im]
    ring
  have hb' : 0 ≤ b := by linarith
  have h₁ : 1 ≤ l-2*b+b*(Complex.normSq z + Complex.normSq u)/2 := by
    linarith only [ha, hb, mul_le_mul_of_nonneg_left
      (ht.trans (le_add_of_nonneg_right (Complex.normSq_nonneg u))) hb']
  rcases eq_or_ne z u with rfl | h
  · simp
  apply le_of_mul_le_mul_left _ (norm_sub_pos_iff.mpr h)
  apply le_trans _ (abs_hre_le (z-u) (Lf l b z - Lf l b u))
  rw [he, ← sq]
  exact le_trans ((le_mul_of_one_le_left (sq_nonneg _) h₁).trans
    (le_add_of_nonneg_right (by positivity))) (le_abs_self _)

theorem shift_root {a : TiltRow} (ha : a ∈ profiles) (q : ℂ) :
    ∃ u : ℂ, ∀ z, 10 ≤ Complex.normSq z → ‖z-u‖ ≤ ‖Lf a.l a.β z + q‖ := by
  obtain ⟨hl, _, hb, _⟩ := row_range ha
  obtain ⟨u, hu⟩ := root hl (by linarith) q
  exact ⟨u, fun z ht => by simpa only [hu, sub_neg_eq_add] using expand hl hb ht u⟩

theorem shift_near {a : TiltRow} (ha : a ∈ profiles) {q z : ℂ} (hq : 10 ≤ ‖q‖)
    (hz : Complex.normSq z ≤ 10) : 10/3 ≤ ‖Lf a.l a.β z + q‖ := by
  obtain ⟨hl, hl', hb, hb'⟩ := row_range ha
  have ht := Complex.normSq_nonneg z
  have hn : ‖z‖ ≤ 10/3 := by
    rw [Complex.normSq_eq_norm_sq] at hz
    nlinarith
  have hb₀ : 0 ≤ (a.β:ℝ) := by linarith
  have hc : |(a.l:ℝ)+a.β*(Complex.normSq z-2)| ≤ 2 := by
    rw [abs_le]
    constructor <;> linarith only [hl, hl', hb', mul_nonneg hb₀ ht, mul_le_mul_of_nonneg_left hz hb₀]
  have hi : ‖Lf a.l a.β z‖ ≤ 20/3 := by
    rw [Lf, norm_mul, Complex.norm_real, Real.norm_eq_abs]
    exact (mul_le_mul hn hc (abs_nonneg _) (by norm_num)).trans (by norm_num)
  have hm := norm_sub_norm_le q (-Lf a.l a.β z)
  rw [norm_neg, sub_neg_eq_add, add_comm q] at hm
  linarith

theorem gaussC_ne (u : ℂ) : ∀ᵐ z ∂gaussC, z ≠ u := by
  have hz : gaussC.real {u} = 0 := by
    rw [← integral_indicator_one (measurableSet_singleton u)]
    change (∫ z, ({u} : Set ℂ).indicator (fun _ => (1 : ℝ)) z ∂gaussC) = 0
    rw [integral_gaussC_eq_volume _ (measurable_const.indicator (measurableSet_singleton u))]
    refine integral_eq_zero_of_ae ?_
    filter_upwards [(volume : Measure ℂ).ae_ne u] with z h
    simp [h]
  rw [measureReal_eq_zero_iff] at hz
  rw [ae_iff, show {z : ℂ | ¬ z ≠ u} = {u} by ext; simp]
  exact hz

end Grothe.LowerAnalytic.HalfTilt
