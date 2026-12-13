import Grothe.LowerAnalytic.RadialTail.Lookup

/-!
# Soundness of the lower estimate at a positive squared shift

Each mass is a difference of two survival weights. Extend the finite
sequence constantly beyond its final entry for use in the integral lemma.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail.Angle.Table

open MeasureTheory Real
open Finset (range)

def time (i : ℕ) : ℝ := ((i+1 : ℕ) : ℝ)*(1/2000)
def radial (t : ℝ) : ℝ := radius 0.5585678 0.1428161 t
def surv (d : Data) (i : ℕ) : ℝ := (d.weight (min i bins) : ℝ)/10^11

variable {d : Data}

theorem bin_data (h : Valid d) {i : ℕ} (hi : i < bins) :
    radial (time i) ≤ (d.rad i : ℝ)/10^13 ∧
    d.weight (i+1) ≤ d.weight i ∧ d.weight i * 7996001 ≤ d.weight (i+1)*8000000 := by
  have hh := of_decide_eq_true (List.all_eq_true.mp h.2.2.2.1 i (List.mem_range.mpr hi))
  refine ⟨?_,hh.2⟩
  have hr := (Rat.cast_le (K := ℝ)).mpr hh.1
  push_cast at hr
  simpa [radial, time, radius, div_eq_mul_inv] using hr

private theorem next (h : Valid d) (i : ℕ) :
    surv d (i+1) ≤ surv d i ∧ surv d i*(1-1/2000+(1/2000)^2/2) ≤ surv d (i+1) := by
  unfold surv
  by_cases hi : i < bins
  · rw [min_eq_left hi.le, min_eq_left (Nat.succ_le_of_lt hi)]
    obtain ⟨_, hm, hs⟩ := bin_data h hi
    have hu : (d.weight i : ℝ)*7996001 ≤ (d.weight (i+1) : ℝ)*8000000 := by exact_mod_cast hs
    exact ⟨by gcongr, by linarith only [hu]⟩
  rw [min_eq_right (not_lt.mp hi), min_eq_right (by omega : bins ≤ i+1)]
  exact ⟨le_rfl, mul_le_of_le_one_right (by positivity) (by norm_num)⟩

private theorem sum_eq (h : Valid d) (s : ℕ) :
    (d.sum s : ℝ)/10^18 = ∑ i ∈ range bins,
      (surv d i - surv d (i+1))*((d.price s (d.rad i) : ℝ)/10^7) := by
  rw [Data.sum, sum_range, Nat.cast_sum, Finset.sum_div]
  refine Finset.sum_congr rfl fun i hi ↦ ?_
  have hi' := Finset.mem_range.mp hi
  rw [Nat.cast_mul, Nat.cast_sub (bin_data h hi').2.1, surv, surv,
    min_eq_left hi'.le, min_eq_left (Nat.succ_le_of_lt hi')]
  ring

variable {Ω Ξ : Type*} [MeasurableSpace Ω] [MeasurableSpace Ξ]
  {μ : Measure Ω} {ν : Measure Ξ} [IsProbabilityMeasure μ] [IsProbabilityMeasure ν]
  {Z : Ω → ℂ} {T : Ξ → ℝ}

theorem node_sum (h : Valid d) (hZ : Uniform μ Z)
    (hT : ∀ᵐ x ∂ν, 0 < T x) (hm : Measurable T)
    (hd : ∀ t, 0 ≤ t → mass ν T t = 1-exp (-t)) {s : ℕ}
    (hs : 0 < (s:ℝ)/10^13) :
    (d.sum s : ℝ)/10^18 ≤ ∫ x, average μ Z (radial (T x)/(s/10^13)) ∂ν := by
  let f := fun t ↦ average μ Z (radial (max 0 t)/(s/10^13))
  have hf : Antitone f := by
    intro x y he
    apply average_anti hZ.meas hZ.unit
    have hx : 0 ≤ max 0 x := le_max_left _ _
    have hy : 0 ≤ max 0 y := le_max_left _ _
    unfold radial radius
    gcongr
  have hr (x : ℝ) : f x ∈ Set.Icc (0:ℝ) 1 := average_range hZ.meas hZ.unit _
  have hi : Integrable (fun x ↦ f (T x)) ν := by
    refine (integrable_const (1:ℝ)).mono' (hf.measurable.comp hm).aestronglyMeasurable ?_
    filter_upwards with x
    rw [Real.norm_eq_abs,abs_of_nonneg (hr _).1]
    exact (hr _).2
  have he : (fun x ↦ average μ Z (radial (T x)/(s/10^13))) =ᵐ[ν] fun x ↦ f (T x) := by
    filter_upwards [hT] with x hx
    simp [f,max_eq_right hx.le]
  have hw : surv d 0 = 1 := by norm_num [surv,h.2.1]
  rw [sum_eq h, integral_congr_ae he]
  refine lower_sum (h := 1/2000) (by norm_num) hm hd hf (fun t ↦ (hr t).1) hi hw
    (antitone_nat_of_succ_le fun i ↦ (next h i).1) (fun i ↦ (next h i).2) bins ?_
  intro i hi'
  dsimp only [f]
  rw [max_eq_right (by positivity)]
  exact lookup h hZ hs (bin_data h hi').1

end Grothe.LowerAnalytic.RadialTail.Angle.Table
