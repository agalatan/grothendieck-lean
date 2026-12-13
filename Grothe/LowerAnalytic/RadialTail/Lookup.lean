import Grothe.LowerAnalytic.RadialTail.Table
import Grothe.LowerAnalytic.RadialTail.Sample
import Grothe.LowerAnalytic.RadialTail.Radius

/-!
# Soundness of the angular table lookup

The radial entries are upper bounds. The two index checks in the price
function round in opposite directions and both lower-bound the angular mean.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail.Angle.Table

open MeasureTheory Real
open Finset (range)

theorem sum_range {M : Type*} [AddCommMonoid M] (n : ℕ) (f : ℕ → M) :
    ((List.range n).map f).sum = ∑ i ∈ range n, f i := by
  induction n with
  | zero => simp
  | succ n ih => simp [List.range_succ, ih, Finset.sum_range_succ]

private theorem cast_coeff (i : ℕ) : (coeff i : ℝ) = coef i := by
  induction i with
  | zero => simp [coeff,coef]
  | succ i ih => simp [coeff,coef,ih]

private theorem cast_poly (n : ℕ) (x : ℚ) : (poly n x : ℝ) = truncation n x := by
  rw [poly, sum_range, truncation]
  push_cast
  simp only [cast_coeff]

private theorem cast_left (x : ℚ) : (left x : ℝ) = upperSide 12 x := by
  simp [left,upperSide,cast_poly]

private theorem cast_right (x : ℚ) : (right x : ℝ) = lowerSide 12 x := by
  simp [right,lowerSide,cast_poly,cast_coeff]

variable {d : Data}

theorem ranges (h : Valid d) {i : ℕ} (hi : i ≤ 2000) :
    (d.high i : ℝ)/10^7 ≤ upperSide 12 (i/2000) ∧
    (d.low i : ℝ)/10^7 ≤ lowerSide 12 (i/2000) := by
  have hh := of_decide_eq_true (List.all_eq_true.mp h.2.2.1 i (List.mem_range.mpr (Nat.lt_succ_iff.mpr hi)))
  have hl := (Rat.cast_le (K := ℝ)).mpr hh.1
  have hr := (Rat.cast_le (K := ℝ)).mpr hh.2
  rw [cast_left] at hl
  rw [cast_right] at hr
  push_cast at hl hr
  exact ⟨hl,hr⟩

private theorem cast_root {r s : ℚ} (hr : 0 < (r:ℝ)) (hs : 0 ≤ (s:ℝ))
    (h : rootOK r s) : point r s ≤ 1 - (root r s : ℝ) := by
  have h₁ := (Rat.cast_le (K := ℝ)).mpr h.2
  push_cast at h₁
  have hp : 0 < (r:ℝ)^2+s := by positivity
  unfold point
  refine sub_le_sub_left ((le_div_iff₀ (sqrt_pos.mpr hp)).mpr ?_) _
  apply le_of_sq_le_sq _ hr.le
  rwa [mul_pow, sq_sqrt hp.le]

theorem cast_model {s : ℚ} (hs : 0 ≤ (s:ℝ))
    (h₁ : rootOK 0.1 s) (h₂ : rootOK 0.355 s) : model s ≤ (modelBound s : ℝ) := by
  have ha := cast_root (by norm_num) hs h₁
  have hb := cast_root (by norm_num) hs h₂
  unfold model modelBound
  push_cast at ha hb ⊢
  linarith only [ha,hb]

variable {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω} [IsProbabilityMeasure μ] {Z : Ω → ℂ}

theorem lookup (h : Valid d) (hZ : Uniform μ Z) {s a : ℕ} {r : ℝ}
    (hs : 0 < (s:ℝ)/10^13) (ha : r ≤ (a:ℝ)/10^13) :
    (d.price s a : ℝ)/10^7 ≤ average μ Z (r/(s/10^13)) := by
  have hn := (average_range (μ := μ) hZ.meas hZ.unit (r/(s/10^13))).1
  unfold Data.price
  split
  · dsimp only
    split
    · rename_i h'
      set j := (a*2000+s-1)/s
      have hh : (j:ℝ) ≤ 2000 := by exact_mod_cast h'.1
      have he : (a:ℝ)*2000 ≤ (s:ℝ)*j := by exact_mod_cast h'.2
      refine (ranges h h'.1).1.trans (upper_side hZ 12 (by positivity)
        (by rw [div_le_one (by norm_num : (0:ℝ) < 2000)]; exact hh) ?_)
      rw [div_le_iff₀ hs]
      linarith only [he,ha]
    · simpa using hn
  · dsimp only
    split
    · rename_i h'
      set j := s*2000/a
      have hh : (j:ℝ) ≤ 2000 := by exact_mod_cast h'.1
      have he : (a:ℝ)*j ≤ (s:ℝ)*2000 := by exact_mod_cast h'.2
      refine (ranges h h'.1).2.trans (lower_side hZ 12 (by positivity)
        (by rw [div_le_one (by norm_num : (0:ℝ) < 2000)]; exact hh) ?_)
      rw [div_mul_eq_mul_div, div_le_iff₀ hs]
      linarith only [he, mul_le_mul_of_nonneg_right ha (Nat.cast_nonneg (α := ℝ) j)]
    · simpa using hn

end Grothe.LowerAnalytic.RadialTail.Angle.Table
