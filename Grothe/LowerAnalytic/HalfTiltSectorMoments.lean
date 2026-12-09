import Grothe.LowerAnalytic.CapGridT
import Grothe.LowerAnalytic.HalfTiltSectorWeights

/-!
# Weighted trigonometric moments on the sector grid

Prices are rational on a grid of 64 annuli and 128 half-circle sectors.
The lower half-circle uses the reflected prices. The exact cell partition
assigns points on rays without a separate exceptional-set argument.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector

open MeasureTheory Real Finset GrotheKernel

structure Price where
  cell : ℕ → ℕ → ℚ
  tail : ℚ

def Price.Pos (m : Price) : Prop :=
  0 < m.tail ∧ ∀ i < 64, ∀ j < 128, 0 < m.cell i j

def mirror (s : ℕ) : ℕ := if s < 128 then 127 - s else s - 128

noncomputable section

def step : ℝ := 6 / 64

theorem step_pos : 0 < step := by norm_num [step]

def Price.eval (m : Price) (z : ℂ) : ℝ :=
  if ridx step z < 64 then (m.cell (ridx step z) (mirror (jidx 256 z)) : ℝ) else m.tail

theorem Price.pos {m : Price} (hm : m.Pos) (z : ℂ) : 0 < m.eval z := by
  unfold Price.eval
  split_ifs with h
  · have hj : mirror (jidx 256 z) < 128 := by
      have := jidx_lt 256 (by decide) z
      unfold mirror
      split_ifs <;> omega
    exact_mod_cast hm.2 _ h _ hj
  · exact_mod_cast hm.1

def cosMoment (m n : Price) (j p : ℕ) (k : ℤ) : ℝ :=
  ∫ z : ℂ, W j (m.eval z) (n.eval z) * (‖z‖^p * cos (k*z.arg)) ∂gaussC

private def cell (i s : ℕ) :=
  cellInd (i*step) ((i+1)*step) (thN 256 s) (thN 256 (s+1))

private def coeff (m n : Price) (j i s : ℕ) : ℝ :=
  W j (m.cell i (mirror s)) (n.cell i (mirror s))

private theorem split_price (m n : Price) (j : ℕ) (F : ℂ → ℝ) (z : ℂ) :
    W j (m.eval z) (n.eval z) * F z =
      ∑ i ∈ range 64, ∑ s ∈ range 256, coeff m n j i s * (cell i s z * F z) +
        W j m.tail n.tail * (tailInd 6 z * F z) := by
  have hc (i : ℕ) (hi : i ∈ range 64) (s : ℕ) :
      cell i s z * (W j (m.eval z) (n.eval z) * F z) =
        coeff m n j i s * (cell i s z * F z) := by
    unfold cell coeff Price.eval
    rw [cellInd_eq step_pos (by decide : 0 < 256)]
    by_cases h : ridx step z = i ∧ jidx 256 z = s
    · simp [h, mem_range.mp hi]
    · simp [h]
  have ht : tailInd (64*step) z * (W j (m.eval z) (n.eval z) * F z) =
      W j m.tail n.tail * (tailInd 6 z * F z) := by
    rw [show (6 : ℝ) = 64*step by norm_num [step]]
    unfold Price.eval
    rw [show (64 : ℝ) = ((64 : ℕ) : ℝ) by norm_num, tailInd_eq step_pos]
    by_cases h : 64 ≤ ridx step z
    · simp [h, Nat.not_lt.mpr h]
    · simp [h]
  have hs : ∑ i ∈ range 64, ∑ s ∈ range 256, cell i s z * (W j (m.eval z) (n.eval z) * F z) =
      ∑ i ∈ range 64, ∑ s ∈ range 256, coeff m n j i s * (cell i s z * F z) :=
    Finset.sum_congr rfl fun i hi ↦ Finset.sum_congr rfl fun s _ ↦ hc i hi s
  rw [← ht, ← hs]
  have hp := partition step_pos (by decide : 0 < 256) 64 z
  norm_num only [Nat.cast_ofNat] at hp
  simp only [cell, ← Finset.sum_mul, ← add_mul, hp, one_mul]

private theorem weighted (m n : Price) (j : ℕ) (F : ℂ → ℝ)
    (hi : ∀ f : ℂ → ℝ, Measurable f → (∀ z, |f z| ≤ 1) →
      Integrable (fun z ↦ f z * F z) gaussC) :
    Integrable (fun z ↦ W j (m.eval z) (n.eval z) * F z) gaussC ∧
    (∫ z, W j (m.eval z) (n.eval z) * F z ∂gaussC) =
      ∑ i ∈ range 64, ∑ s ∈ range 256,
        coeff m n j i s * (∫ z, cell i s z * F z ∂gaussC) +
        W j m.tail n.tail * (∫ z, tailInd 6 z * F z ∂gaussC) := by
  have hc (i s : ℕ) : Integrable (fun z ↦ coeff m n j i s * (cell i s z * F z)) gaussC :=
    (hi _ (measurable_cellInd _ _ _ _) (abs_cellInd_le _ _ _ _)).const_mul _
  have ht := (hi _ (measurable_tailInd 6) (abs_tailInd_le _)).const_mul (W j m.tail n.tail)
  have hr (i : ℕ) := integrable_finsetSum (range 256) (fun s _ ↦ hc i s)
  have hs := integrable_finsetSum (range 64) (fun i _ ↦ hr i)
  simp_rw [split_price m n j F]
  refine ⟨hs.add ht, ?_⟩
  rw [integral_add hs ht, integral_finsetSum _ (fun i _ ↦ hr i), integral_const_mul]
  congr 1
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  rw [integral_finsetSum _ (fun s _ ↦ hc i s)]
  exact Finset.sum_congr rfl fun s _ ↦ integral_const_mul _ _

private theorem cos_test (p : ℕ) (k : ℤ) (f : ℂ → ℝ) (hf : Measurable f) (hb : ∀ z, |f z| ≤ 1) :
    Integrable (fun z ↦ f z * (‖z‖^p * cos (k*z.arg))) gaussC := by
  simpa [ptVal] using integrable_ind_mul_ptVal hf hb ⟨p, k, KQ.ofRat 1, KQ.zero⟩

private theorem sin_test (p : ℕ) (k : ℤ) (f : ℂ → ℝ) (hf : Measurable f) (hb : ∀ z, |f z| ≤ 1) :
    Integrable (fun z ↦ f z * (‖z‖^p * sin (k*z.arg))) gaussC := by
  simpa [ptVal] using integrable_ind_mul_ptVal hf hb ⟨p, k, KQ.zero, KQ.ofRat 1⟩

theorem integrable_cos (m n : Price) (j p : ℕ) (k : ℤ) :
    Integrable (fun z : ℂ ↦ W j (m.eval z) (n.eval z) * (‖z‖^p * cos (k*z.arg))) gaussC :=
  (weighted m n j _ (cos_test p k)).1

theorem integrable_sin (m n : Price) (j p : ℕ) (k : ℤ) :
    Integrable (fun z : ℂ ↦ W j (m.eval z) (n.eval z) * (‖z‖^p * sin (k*z.arg))) gaussC :=
  (weighted m n j _ (sin_test p k)).1

private theorem angles (g : ℝ → ℝ) (s : ℕ) (hs : s < 128) :
    (∫ x in thN 256 (128-1-s)..thN 256 (128-1-s+1), g x) =
      ∫ x in thN 256 (128+s)..thN 256 (128+s+1), g (-x) := by
  rw [intervalIntegral.integral_comp_neg]
  have h : s ≤ 128-1 := by omega
  have a : thN 256 (128-1-s) = -thN 256 (128+s+1) := by
    unfold thN
    rw [Nat.cast_sub h]
    norm_num
    ring
  have b : thN 256 (128-1-s+1) = -thN 256 (128+s) := by
    unfold thN
    rw [Nat.cast_add, Nat.cast_sub h]
    norm_num
    ring
  rw [a, b]

private theorem pair_sum (f : ℕ → ℝ) :
    ∑ s ∈ range 256, f s = ∑ s ∈ range 128, (f (128-1-s) + f (128+s)) := by
  rw [Finset.sum_add_distrib, Finset.sum_range_reflect]
  exact Finset.sum_range_add f 128 128

private theorem pair_cell (i s p : ℕ) (hs : s < 128) (g : ℝ → ℝ) (hg : Measurable g) :
    (∫ z, cell i (128-1-s) z * (‖z‖^p * g z.arg) ∂gaussC) +
      (∫ z, cell i (128+s) z * (‖z‖^p * g z.arg) ∂gaussC) =
    radI (i*step) ((i+1)*step) p * (1 / (2*π)) *
      ((∫ x in thN 256 (128+s)..thN 256 (128+s+1), g (-x)) +
       ∫ x in thN 256 (128+s)..thN 256 (128+s+1), g x) := by
  have h := step_pos
  have ha : 0 ≤ i*step := by positivity
  have hb : i*step ≤ (i+1)*step := by linarith
  obtain ⟨a,b,c⟩ := thN_bounds (by decide : 0 < 256) (by omega : 128-1-s < 256)
  obtain ⟨d,e,f⟩ := thN_bounds (by decide : 0 < 256) (by omega : 128+s < 256)
  unfold cell
  rw [integral_cell g hg p ha hb a b c, integral_cell g hg p ha hb d e f,
    angles g s hs, radI_eq]
  ring

private theorem paired (m n : Price) (j p : ℕ) (g : ℝ → ℝ) (hg : Measurable g)
    (hi : ∀ f : ℂ → ℝ, Measurable f → (∀ z, |f z| ≤ 1) →
      Integrable (fun z ↦ f z * (‖z‖^p * g z.arg)) gaussC) :
    (∫ z, W j (m.eval z) (n.eval z) * (‖z‖^p * g z.arg) ∂gaussC) =
      ∑ i ∈ range 64, radI (i*step) ((i+1)*step) p *
        ∑ s ∈ range 128, W j (m.cell i s) (n.cell i s) *
          ((1 / (2*π)) * ((∫ x in thN 256 (128+s)..thN 256 (128+s+1), g (-x)) +
            ∫ x in thN 256 (128+s)..thN 256 (128+s+1), g x)) +
      W j m.tail n.tail * (tailI 6 p * (1 / (2*π)) * ∫ x in (-π)..π, g x) := by
  rw [(weighted m n j _ hi).2, integral_tail g hg p (by norm_num : (0 : ℝ) < 6), tailI_eq]
  congr 1
  · refine Finset.sum_congr rfl fun i _ ↦ ?_
    rw [pair_sum, Finset.mul_sum]
    refine Finset.sum_congr rfl fun s hs ↦ ?_
    have h := mem_range.mp hs
    have h₁ : mirror (128-1-s) = s := by unfold mirror; split_ifs <;> omega
    have h₂ : mirror (128+s) = s := by unfold mirror; split_ifs <;> omega
    unfold coeff
    rw [h₁, h₂, ← mul_add, pair_cell i s p h g hg]
    ring
  · ring

theorem integral_sin_eq_zero (m n : Price) (j p : ℕ) (k : ℤ) :
    (∫ z : ℂ, W j (m.eval z) (n.eval z) * (‖z‖^p * sin (k*z.arg)) ∂gaussC) = 0 := by
  rw [paired m n j p (fun x ↦ sin (k*x)) (by fun_prop) (sin_test p k)]
  simp only [mul_neg, sin_neg, intervalIntegral.integral_neg, neg_add_cancel,
    integral_sin_int_mul, mul_zero, Finset.sum_const_zero, add_zero]

theorem cosMoment_eq (m n : Price) (j p : ℕ) (k : ℤ) :
    cosMoment m n j p k =
      ∑ i ∈ range 64, radI (i*step) ((i+1)*step) p *
        ∑ s ∈ range 128, W j (m.cell i s) (n.cell i s) *
          (2 * angC (thN 256 (128+s)) (thN 256 (128+s+1)) k) +
      W j m.tail n.tail * (if k = 0 then tailI 6 p else 0) := by
  rw [cosMoment, paired m n j p (fun x ↦ cos (k*x)) (by fun_prop) (cos_test p k)]
  simp only [mul_neg, cos_neg, integral_cos_int_mul]
  congr 1
  · refine Finset.sum_congr rfl fun i _ ↦ ?_
    congr 1
    refine Finset.sum_congr rfl fun s _ ↦ ?_
    unfold angC
    ring
  · split_ifs
    · have hp := pi_ne_zero
      field_simp
    · ring

end

end Grothe.LowerAnalytic.HalfTilt.Sector
