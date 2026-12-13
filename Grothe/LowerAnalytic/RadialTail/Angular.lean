import Grothe.LowerAnalytic.RadialTail.Nodes
import Grothe.LowerAnalytic.RadialTail.Verified

/-!
# Uniform angular comparison, including the two tails

Below the mesh the test is at most the allowed error. Above the mesh the
last node already dominates the supremum of the test. On the mesh use
concavity of the true mean and the quantitative chord bound for the test.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail.Angle

open MeasureTheory Real Table

private theorem point_small {s r : ℝ} (hs : 0 ≤ s) (hr : 0 < r) :
    point r s ≤ s/(2*r^2) := by
  let z := √(r^2+s)
  have he : z^2 = r^2+s := sq_sqrt (by positivity)
  have hz : r ≤ z := le_of_sq_le_sq (by linarith only [he,hs]) (sqrt_nonneg _)
  have hp := hr.trans_le hz
  calc
    point r s = s/(z*(z+r)) := by
      change 1-r/z = _
      field_simp
      linarith only [he]
    _ ≤ _ := div_le_div_of_nonneg_left hs (by positivity : 0 < 2*r^2)
      (by nlinarith only [hz,hr])

private theorem small {s : ℝ} (hs : 0 ≤ s) (hu : s ≤ 0.00001) : model s ≤ 0.0001 := by
  unfold model
  refine le_trans (add_le_add (mul_le_mul_of_nonneg_left
    (point_small hs (r := 0.1) (by norm_num)) (by norm_num : (0:ℝ) ≤ 0.095))
    (mul_le_mul_of_nonneg_left (point_small hs (r := 0.355) (by norm_num))
      (by norm_num : (0:ℝ) ≤ 0.895))) ?_
  calc
    _ ≤ (0.095:ℝ)*(0.00001/(2*0.1^2))+0.895*(0.00001/(2*0.355^2)) := by gcongr
    _ ≤ _ := by norm_num

private theorem large (s : ℝ) : model s ≤ 0.99 := by
  unfold model point
  linarith only [show 0 ≤ 0.1 / √(0.1^2+s) by positivity,
    show 0 ≤ 0.355 / √(0.355^2+s) by positivity]

variable {Ω Ξ : Type*} [MeasurableSpace Ω] [MeasurableSpace Ξ]
  {μ : Measure Ω} {ν : Measure Ξ} [IsProbabilityMeasure μ] [IsProbabilityMeasure ν]
  {Z : Ω → ℂ} {T : Ξ → ℝ}

def angular (μ : Measure Ω) (Z : Ω → ℂ) (ν : Measure Ξ) (T : Ξ → ℝ) (s : ℝ) :=
  ∫ x, average μ Z (radial (T x)/s) ∂ν

private theorem angular_mono (hZ : Uniform μ Z)
    (hT : ∀ᵐ x ∂ν, 0 < T x) (hm : Measurable T) {s u : ℝ} (hs : 0 < s) (hu : s ≤ u) :
    angular μ Z ν T s ≤ angular μ Z ν T u := by
  have hi (r : ℝ) : Integrable (fun x ↦ average μ Z (radial (T x)/r)) ν := by
    have hm' : Measurable (fun x ↦ radial (T x)/r) := by unfold radial radius; fun_prop
    refine (integrable_const (1:ℝ)).mono'
      ((average_anti (μ := μ) hZ.meas hZ.unit).measurable.comp hm').aestronglyMeasurable ?_
    filter_upwards with x
    have hr := average_range (μ := μ) hZ.meas hZ.unit (radial (T x)/r)
    rw [Real.norm_eq_abs,abs_of_nonneg hr.1]
    exact hr.2
  refine integral_mono_ae (hi s) (hi u) ?_
  filter_upwards [hT] with x hx
  exact average_anti hZ.meas hZ.unit
    (div_le_div_of_nonneg_left (by unfold radial radius; positivity) hs hu)

private def grid (i : ℕ) : ℝ := (data.node i : ℝ)/10^13

private theorem grid_bound (hZ : Uniform μ Z)
    (hT : ∀ᵐ x ∂ν, 0 < T x) (hm : Measurable T)
    (hd : ∀ t, 0 ≤ t → mass ν T t = 1-exp (-t)) {i : ℕ} (hi : i ≤ last) :
    0 < grid i ∧ model (grid i) - 0.000025 ≤ angular μ Z ν T (grid i) ∧
    (if i = last then 0.99 ≤ angular μ Z ν T (grid i) else grid (i+1) ≤ 1.05*grid i) := by
  have hh := of_decide_eq_true (List.all_eq_true.mp Table.checked.2.2.2.2 i
    (List.mem_range.mpr (Nat.lt_succ_iff.mpr hi)))
  obtain ⟨hs,ha,hb,hc,he⟩ := hh
  have hs' := (Rat.cast_lt (K := ℝ)).mpr hs
  have hc' := (Rat.cast_le (K := ℝ)).mpr hc
  rw [Rat.cast_zero] at hs'
  have hmo := cast_model hs'.le ha hb
  push_cast at hs' hc' hmo
  have hl := node_sum Table.checked hZ hT hm hd hs'
  refine ⟨hs',le_trans ?_ hl,?_⟩
  · unfold grid
    linarith only [hc',hmo]
  split <;> rename_i hn
  · rw [ite_eq_left hn] at he
    have := (Rat.cast_le (K := ℝ)).mpr he
    push_cast at this
    exact this.trans hl
  · rw [ite_eq_right hn] at he
    have hb' : (100:ℝ)*data.node (i+1) ≤ 105*(data.node i:ℝ) := by exact_mod_cast he.2
    unfold grid
    linarith only [hb']

theorem angular_bound (hZ : Uniform μ Z)
    (hT : ∀ᵐ x ∂ν, 0 < T x) (hm : Measurable T)
    (hd : ∀ t, 0 ≤ t → mass ν T t = 1-exp (-t))
    (hn : ∀ y, ∀ᵐ x ∂ν, T x ≠ y) {s : ℝ} (hs : 0 < s) :
    model s - 0.0001 ≤ angular μ Z ν T s := by
  have hnode := fun {i} (hi : i ≤ last) ↦ grid_bound hZ hT hm hd hi
  by_cases hu : s ≤ grid last
  · suffices ∀ i ≤ last, s ≤ grid i → model s - 0.0001 ≤ angular μ Z ν T s from
      this last le_rfl hu
    intro i hi hu'
    induction i with
    | zero =>
      have he : grid 0 = 0.00001 := by rw [grid,Table.checked.1]; norm_num
      rw [he] at hu'
      exact (sub_nonpos.mpr (small hs.le hu')).trans
        (integral_nonneg fun x ↦ (average_range hZ.meas hZ.unit _).1)
    | succ i ih =>
      have hi' : i < last := Nat.lt_of_succ_le hi
      rcases le_total s (grid i) with h | h
      · exact ih hi'.le h
      obtain ⟨hp,hl,hb⟩ := hnode hi'.le
      rw [ite_eq_right hi'.ne] at hb
      exact between_nodes (a := 0.5585678) (b := 0.1428161) (by norm_num) (by norm_num)
        hT hm hd hn (average_anti hZ.meas hZ.unit) (average_range hZ.meas hZ.unit)
        hp h hu' hb hl (hnode hi).2.1
  obtain ⟨hp,_,hb⟩ := hnode (le_refl last)
  rw [ite_eq_left rfl] at hb
  exact le_trans (by linarith only [large s] : model s - 0.0001 ≤ 0.99)
    (hb.trans (angular_mono hZ hT hm hp (not_le.mp hu).le))

end Grothe.LowerAnalytic.RadialTail.Angle
