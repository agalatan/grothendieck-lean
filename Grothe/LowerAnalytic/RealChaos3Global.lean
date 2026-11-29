import Grothe.LowerAnalytic.RealChaos3Sound
import Grothe.LowerAnalytic.RealChaos3Rows.Row00
import Grothe.LowerAnalytic.RealChaos3Rows.Row01
import Grothe.LowerAnalytic.RealChaos3Rows.Row02
import Grothe.LowerAnalytic.RealChaos3Rows.Row03
import Grothe.LowerAnalytic.RealChaos3Rows.Row04
import Grothe.LowerAnalytic.RealChaos3Rows.Row05
import Grothe.LowerAnalytic.RealChaos3Rows.Row06
import Grothe.LowerAnalytic.RealChaos3Rows.Row07
import Grothe.LowerAnalytic.RealChaos3Rows.Row08
import Grothe.LowerAnalytic.RealChaos3Rows.Row09
import Grothe.LowerAnalytic.RealChaos3Rows.Row10
import Grothe.LowerAnalytic.RealChaos3Rows.Row11
import Grothe.LowerAnalytic.RealChaos3Rows.Row12
import Grothe.LowerAnalytic.RealChaos3Rows.Row13
import Grothe.LowerAnalytic.RealChaos3Rows.Row14
import Grothe.LowerAnalytic.RealChaos3Rows.Row15
import Grothe.LowerAnalytic.RealChaos3Rows.Row16
import Grothe.LowerAnalytic.RealChaos3Rows.Row17
import Grothe.LowerAnalytic.RealChaos3Rows.Row18
import Grothe.LowerAnalytic.RealChaos3Rows.Row19
import Grothe.LowerAnalytic.RealChaos3Rows.Row20
import Grothe.LowerAnalytic.RealChaos3Rows.Row21
import Grothe.LowerAnalytic.RealChaos3Rows.Row22
import Grothe.LowerAnalytic.RealChaos3Rows.Row23
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# Certified Global (`≤ 399/500`) and Bulk/Collar (`< √(2/π)` on `s ≥ 1/2000`) Bounds on `V₃(ℝᵈ)`

Assembles the 24 kernel-checked SOS rows (`Row00`–`Row23`) with the analytic soundness theorem
`realChaos3Row_sound` (`RealChaos3Sound.lean`) and the fourth-cumulant cap `s(F) ≤ 90`
(`Chaos3.rcS_le_90`) to prove:

1. **Unconditional rational bound on `V₃(ℝᵈ)` (`Row00` + `Row07`–`Row23` on `s ∈ [0, 90]`):**
   `∫ x, |eval x F| ∂(stdGaussian d) ≤ (399 / 500) * √(gaussE d (F * F))`
   (strictly `< (399 / 500) * √(gaussE d (F * F)) < (√17 / 5) * √(gaussE d (F * F))` for `F ≠ 0`,
   closing GitHub issue `#458`).
2. **Certified sharp Gaussian bound across `s(F) ≥ (1 / 2000) * E[F²]²` (`Row01`–`Row23`):**
   `∫ x, |eval x F| ∂(stdGaussian d) < √(2 / π) * √(gaussE d (F * F))`
   via `1595769 / 2000000 < √(2 / π)` (`Row01`–`Row06`, collar `[1/2000, 1/20]`) and
   `39893 / 50000 < √(2 / π)` (`Row07`–`Row23`, bulk `[1/20, 90]`).

All 24 row certificates are verified by proof-producing kernel reduction (`decide +kernel`) with
zero `native_decide` axioms.

Agent-ID: gemini-fc45
-/

set_option warningAsError true

open Finset MeasureTheory MvPolynomial Grothe.Lower

namespace Grothe.LowerAnalytic

/-! ### Row Chains and `decide +kernel` Dispatch -/

/-- Check that `rows` forms a contiguous non-empty slab cover from `cur` to `goal`. -/
def rc3ChainTo (cur goal : ℚ) : List RealChaos3Row → Bool
  | [] => false
  | [r] => (r.sLo == cur) && (r.sHi == goal)
  | r :: r' :: rs => (r.sLo == cur) && rc3ChainTo r.sHi goal (r' :: rs)

lemma rc3ChainTo_sound {cur goal : ℚ} {rows : List RealChaos3Row}
    (hch : rc3ChainTo cur goal rows = true) {s : ℝ}
    (hlo : (cur : ℝ) ≤ s) (hhi : s ≤ (goal : ℝ)) :
    ∃ r ∈ rows, (r.sLo : ℝ) ≤ s ∧ s ≤ (r.sHi : ℝ) := by
  induction rows generalizing cur with
  | nil => simp [rc3ChainTo] at hch
  | cons r rs ih =>
    cases rs with
    | nil =>
      simp only [rc3ChainTo, Bool.and_eq_true, beq_iff_eq] at hch
      exact ⟨r, List.mem_cons_self .., hch.1 ▸ hlo, hch.2 ▸ hhi⟩
    | cons r' rs' =>
      simp only [rc3ChainTo, Bool.and_eq_true, beq_iff_eq] at hch
      by_cases hs : s ≤ (r.sHi : ℝ)
      · exact ⟨r, List.mem_cons_self .., hch.1 ▸ hlo, hs⟩
      · have hs' : (r.sHi : ℝ) < s := lt_of_not_ge hs
        obtain ⟨r'', hr'', h1, h2⟩ := ih hch.2 hs'.le
        exact ⟨r'', List.mem_cons_of_mem _ hr'', h1, h2⟩

/-- The 6 collar rows (`Row01`–`Row06`) covering `[1/2000, 1/20]` below `1595769 / 2000000`. -/
def realChaos3CollarRows : List RealChaos3Row :=
  [realChaos3Row01, realChaos3Row02, realChaos3Row03, realChaos3Row04, realChaos3Row05,
   realChaos3Row06]

theorem realChaos3CollarRows_chain :
    rc3ChainTo (1 / 2000) (1 / 20) realChaos3CollarRows = true := by
  decide +kernel

/-- The 17 bulk rows (`Row07`–`Row23`) covering `[1/20, 90]` below `39893 / 50000`. -/
def realChaos3BulkRows : List RealChaos3Row :=
  [realChaos3Row07, realChaos3Row08, realChaos3Row09, realChaos3Row10, realChaos3Row11,
   realChaos3Row12, realChaos3Row13, realChaos3Row14, realChaos3Row15, realChaos3Row16,
   realChaos3Row17, realChaos3Row18, realChaos3Row19, realChaos3Row20, realChaos3Row21,
   realChaos3Row22, realChaos3Row23]

theorem realChaos3BulkRows_chain :
    rc3ChainTo (1 / 20) 90 realChaos3BulkRows = true := by
  decide +kernel

theorem realChaos3CollarRows_ok :
    ∀ r ∈ realChaos3CollarRows, checkRealChaos3Row r (1595769 / 2000000) = true := by
  intro r hr
  simp only [realChaos3CollarRows, List.mem_cons, List.not_mem_nil, or_false] at hr
  rcases hr with rfl | rfl | rfl | rfl | rfl | rfl
  · exact realChaos3Row01_ok
  · exact realChaos3Row02_ok
  · exact realChaos3Row03_ok
  · exact realChaos3Row04_ok
  · exact realChaos3Row05_ok
  · exact realChaos3Row06_ok

theorem realChaos3BulkRows_ok :
    ∀ r ∈ realChaos3BulkRows, checkRealChaos3Row r (39893 / 50000) = true := by
  intro r hr
  simp only [realChaos3BulkRows, List.mem_cons, List.not_mem_nil, or_false] at hr
  rcases hr with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl |
    rfl | rfl | rfl | rfl | rfl
  · exact realChaos3Row07_ok
  · exact realChaos3Row08_ok
  · exact realChaos3Row09_ok
  · exact realChaos3Row10_ok
  · exact realChaos3Row11_ok
  · exact realChaos3Row12_ok
  · exact realChaos3Row13_ok
  · exact realChaos3Row14_ok
  · exact realChaos3Row15_ok
  · exact realChaos3Row16_ok
  · exact realChaos3Row17_ok
  · exact realChaos3Row18_ok
  · exact realChaos3Row19_ok
  · exact realChaos3Row20_ok
  · exact realChaos3Row21_ok
  · exact realChaos3Row22_ok
  · exact realChaos3Row23_ok

noncomputable section

/-! ### Numerical Constants (`1595769/2000000 < √(2/π)`, `399/500 < √17/5`) -/

lemma rat_collar_lt_sqrt_two_div_pi : (1595769 / 2000000 : ℝ) < √(2 / Real.pi) := by
  have hpi_pos : 0 < Real.pi := Real.pi_pos
  have hsq : (1595769 / 2000000 : ℝ) ^ 2 < 2 / Real.pi := by
    rw [lt_div_iff₀ hpi_pos]
    calc
      (1595769 / 2000000 : ℝ) ^ 2 * Real.pi
        < (1595769 / 2000000 : ℝ) ^ 2 * 3.14159265358979323847 :=
          mul_lt_mul_of_pos_left Real.pi_lt_d20 (by norm_num)
      _ < 2 := by norm_num
  have hnn : (0 : ℝ) ≤ 1595769 / 2000000 := by norm_num
  rw [← Real.sqrt_sq hnn]
  exact Real.sqrt_lt_sqrt (sq_nonneg _) hsq

lemma rat_bulk_lt_sqrt_two_div_pi : (39893 / 50000 : ℝ) < √(2 / Real.pi) :=
  lt_trans (by norm_num : (39893 / 50000 : ℝ) < 1595769 / 2000000) rat_collar_lt_sqrt_two_div_pi

lemma rat_399_500_lt_sqrt17_div_5 : (399 / 500 : ℝ) < √17 / 5 := by
  have hsq : (399 / 500 : ℝ) ^ 2 < (√17 / 5) ^ 2 := by
    rw [div_pow √17 5, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 17)]
    norm_num
  nlinarith only [hsq, Real.sqrt_nonneg 17]

/-! ### Variance Positivity and Homogeneous Rescaling on `V₃(ℝᵈ)` -/

lemma Chaos3.const_mul_real {ι : Type*} [Fintype ι] {P : MvPolynomial ι ℝ}
    (hP : Chaos3 P) (c : ℝ) : Chaos3 (C c * P) where
  eig := by rw [ouL_C_mul, hP.eig]; ring
  cubic i j k := by
    obtain ⟨t, ht⟩ := hP.cubic i j k
    exact ⟨c * t, by rw [pderiv_C_mul, pderiv_C_mul, pderiv_C_mul, ht, MvPolynomial.C_mul]⟩

lemma Chaos3.gE_sq_nonneg {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) :
    0 ≤ gaussE d (F * F) := by
  rw [hF.gE_sq_eq_kernel (gaussE_isGaussianExpectation d)]
  exact mul_nonneg (by norm_num)
    (Finset.sum_nonneg fun _ _ ↦ Finset.sum_nonneg fun _ _ ↦ Finset.sum_nonneg fun _ _ ↦
      sq_nonneg _)

lemma Chaos3.gE_sq_pos_of_ne_zero {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F)
    (hne : F ≠ 0) :
    0 < gaussE d (F * F) := by
  rcases hF.gE_sq_nonneg.eq_or_lt with h0 | hpos
  · exfalso
    apply hne
    apply hF.eq_zero_of_cubicKernel_zero
    intro a b c
    by_contra habc
    have hker := hF.gE_sq_eq_kernel (gaussE_isGaussianExpectation d)
    rw [← h0] at hker
    have hterm : 0 < cubicKernel F a b c ^ 2 := sq_pos_of_ne_zero habc
    have h1 : cubicKernel F a b c ^ 2 ≤ ∑ k, cubicKernel F a b k ^ 2 :=
      Finset.single_le_sum (fun _ _ ↦ sq_nonneg _) (Finset.mem_univ c)
    have h2 : (∑ k, cubicKernel F a b k ^ 2) ≤ ∑ j, ∑ k, cubicKernel F a j k ^ 2 :=
      Finset.single_le_sum (fun _ _ ↦ Finset.sum_nonneg fun _ _ ↦ sq_nonneg _) (Finset.mem_univ b)
    have h3 : (∑ j, ∑ k, cubicKernel F a j k ^ 2)
        ≤ ∑ i, ∑ j, ∑ k, cubicKernel F i j k ^ 2 :=
      Finset.single_le_sum
        (fun _ _ ↦ Finset.sum_nonneg fun _ _ ↦ Finset.sum_nonneg fun _ _ ↦ sq_nonneg _)
        (Finset.mem_univ a)
    linarith only [hker, hterm, h1, h2, h3]
  · exact hpos

lemma rcS_const_mul {d : ℕ} (c : ℝ) (F : MvPolynomial (Fin d) ℝ) :
    rcS (gaussE d) (C c * F) = c ^ 4 * rcS (gaussE d) F := by
  unfold rcS
  have hp4 : (C c * F) ^ 4 = C (c ^ 4) * F ^ 4 := by rw [mul_pow, ← map_pow]
  have hp2 : (C c * F) ^ 2 = C (c ^ 2) * F ^ 2 := by rw [mul_pow, ← map_pow]
  rw [hp4, hp2, C_mul_apply, C_mul_apply]
  ring

/-! ### Unit-Variance Certified Theorems -/

/-- For unit-variance nonzero `Chaos3 F`, `E|F| < 399 / 500` across all `s ∈ [0, 90]`. -/
theorem Chaos3.abs_first_moment_lt_399_500_unit {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1) (hne : F ≠ 0) :
    ∫ x, |eval x F| ∂(stdGaussian d) < 399 / 500 := by
  have hE := gaussE_isGaussianExpectation d
  set s := rcS (gaussE d) F
  by_cases hs : s ≤ 1 / 20
  · have h0 := hF.rcS_nonneg hE
    have hlt := realChaos3Row_sound realChaos3Row00_ok hF hF2 hne
      (by simpa [realChaos3Row00] using h0)
      (by simpa [realChaos3Row00] using hs)
    simpa using hlt
  · have hs' : (1 / 20 : ℝ) < s := lt_of_not_ge hs
    have hs90 := hF.rcS_le_90 hE hF2
    obtain ⟨r, hr, hlo, hhi⟩ := rc3ChainTo_sound realChaos3BulkRows_chain
      (by simpa using hs'.le) (by simpa using hs90)
    have hlt := realChaos3Row_sound (realChaos3BulkRows_ok r hr) hF hF2 hne hlo hhi
    have hclaim : ((39893 / 50000 : ℚ) : ℝ) < 399 / 500 := by norm_num
    exact hlt.trans hclaim

/-- For unit-variance nonzero `Chaos3 F` with `1 / 2000 ≤ rcS (gaussE d) F`,
`E|F| < √(2 / π)`. -/
theorem Chaos3.abs_first_moment_lt_sqrt_two_div_pi_unit_of_s_ge {d : ℕ}
    {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1) (hne : F ≠ 0)
    (hs_ge : (1 / 2000 : ℝ) ≤ rcS (gaussE d) F) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) := by
  have hE := gaussE_isGaussianExpectation d
  set s := rcS (gaussE d) F
  by_cases hs : s ≤ 1 / 20
  · obtain ⟨r, hr, hlo, hhi⟩ := rc3ChainTo_sound realChaos3CollarRows_chain
      (by simpa using hs_ge) (by simpa using hs)
    have hlt := realChaos3Row_sound (realChaos3CollarRows_ok r hr) hF hF2 hne hlo hhi
    have hclaim : ((1595769 / 2000000 : ℚ) : ℝ) = 1595769 / 2000000 := by norm_num
    rw [hclaim] at hlt
    exact hlt.trans rat_collar_lt_sqrt_two_div_pi
  · have hs' : (1 / 20 : ℝ) < s := lt_of_not_ge hs
    have hs90 := hF.rcS_le_90 hE hF2
    obtain ⟨r, hr, hlo, hhi⟩ := rc3ChainTo_sound realChaos3BulkRows_chain
      (by simpa using hs'.le) (by simpa using hs90)
    have hlt := realChaos3Row_sound (realChaos3BulkRows_ok r hr) hF hF2 hne hlo hhi
    have hclaim : ((39893 / 50000 : ℚ) : ℝ) = 39893 / 50000 := by norm_num
    rw [hclaim] at hlt
    exact hlt.trans rat_bulk_lt_sqrt_two_div_pi

/-! ### Homogeneous Theorems for Arbitrary `Chaos3 F` -/

/-- **Unconditional strict rational bound (`< 399/500`) on `V₃(ℝᵈ)`:**
every nonzero `Chaos3 F` satisfies `∫ |F| dγ < (399 / 500) * √(E[F²])`. -/
theorem Chaos3.abs_first_moment_lt_399_500 {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hne : F ≠ 0) :
    ∫ x, |eval x F| ∂(stdGaussian d) < (399 / 500 : ℝ) * √(gaussE d (F * F)) := by
  have hv_pos := hF.gE_sq_pos_of_ne_zero hne
  set σ := √(gaussE d (F * F))
  have hσ_pos : 0 < σ := Real.sqrt_pos.mpr hv_pos
  have hσ_sq : σ ^ 2 = gaussE d (F * F) := Real.sq_sqrt hv_pos.le
  set F₀ : MvPolynomial (Fin d) ℝ := C σ⁻¹ * F
  have hF₀ : Chaos3 F₀ := hF.const_mul_real σ⁻¹
  have hne₀ : F₀ ≠ 0 := by
    intro hz
    apply hne
    have h1 : C σ * F₀ = 0 := by rw [hz, mul_zero]
    simpa [F₀, ← mul_assoc, ← C_mul, mul_inv_cancel₀ hσ_pos.ne'] using h1
  have hF₀2 : gaussE d (F₀ * F₀) = 1 := by
    have hmul : F₀ * F₀ = C (σ⁻¹ ^ 2) * (F * F) := by
      simp only [F₀, sq, C_mul]; ring
    rw [hmul, C_mul_apply, ← hσ_sq]
    field_simp [hσ_pos.ne']
  have hlt := hF₀.abs_first_moment_lt_399_500_unit hF₀2 hne₀
  have hscale : (∫ x, |eval x F| ∂(stdGaussian d)) = σ * ∫ x, |eval x F₀| ∂(stdGaussian d) := by
    have hpt : ∀ x, |eval x F| = σ * |eval x F₀| := fun x ↦ by
      have hev : eval x F = σ * eval x F₀ := by
        simp only [F₀, map_mul, eval_C]
        field_simp [hσ_pos.ne']
      rw [hev, abs_mul, abs_of_pos hσ_pos]
    simp_rw [hpt]
    exact integral_const_mul σ _
  rw [hscale, mul_comm (399 / 500 : ℝ) σ]
  exact mul_lt_mul_of_pos_left hlt hσ_pos

/-- **Unconditional non-strict rational bound (`≤ 399/500`) on `V₃(ℝᵈ)`:**
every `Chaos3 F` satisfies `∫ |F| dγ ≤ (399 / 500) * √(E[F²])`. -/
theorem Chaos3.abs_first_moment_le_399_500 {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) :
    ∫ x, |eval x F| ∂(stdGaussian d) ≤ (399 / 500 : ℝ) * √(gaussE d (F * F)) := by
  by_cases hne : F = 0
  · subst hne; simp
  · exact (hF.abs_first_moment_lt_399_500 hne).le

/-- **Closing GitHub Issue `#458`:** every nonzero `Chaos3 F` satisfies
`∫ |F| dγ < (√17 / 5) * √(E[F²])`. -/
theorem Chaos3.abs_first_moment_lt_sqrt17_div_5 {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hne : F ≠ 0) :
    ∫ x, |eval x F| ∂(stdGaussian d) < (√17 / 5) * √(gaussE d (F * F)) := by
  have hσ_pos : 0 < √(gaussE d (F * F)) := Real.sqrt_pos.mpr (hF.gE_sq_pos_of_ne_zero hne)
  exact (hF.abs_first_moment_lt_399_500 hne).trans
    (mul_lt_mul_of_pos_right rat_399_500_lt_sqrt17_div_5 hσ_pos)

/-- **Homogeneous sharp bound on `s(F) ≥ (1 / 2000) * E[F²]²`:**
every nonzero `Chaos3 F` with `(1 / 2000) * E[F²]² ≤ rcS (gaussE d) F` satisfies
`∫ |F| dγ < √(2 / π) * √(E[F²])`. -/
theorem Chaos3.abs_first_moment_lt_sqrt_two_div_pi_of_s_ge {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hne : F ≠ 0)
    (hs_ge : (1 / 2000 : ℝ) * gaussE d (F * F) ^ 2 ≤ rcS (gaussE d) F) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) * √(gaussE d (F * F)) := by
  have hv_pos := hF.gE_sq_pos_of_ne_zero hne
  set σ := √(gaussE d (F * F))
  have hσ_pos : 0 < σ := Real.sqrt_pos.mpr hv_pos
  have hσ_sq : σ ^ 2 = gaussE d (F * F) := Real.sq_sqrt hv_pos.le
  set F₀ : MvPolynomial (Fin d) ℝ := C σ⁻¹ * F
  have hF₀ : Chaos3 F₀ := hF.const_mul_real σ⁻¹
  have hne₀ : F₀ ≠ 0 := by
    intro hz
    apply hne
    have h1 : C σ * F₀ = 0 := by rw [hz, mul_zero]
    simpa [F₀, ← mul_assoc, ← C_mul, mul_inv_cancel₀ hσ_pos.ne'] using h1
  have hF₀2 : gaussE d (F₀ * F₀) = 1 := by
    have hmul : F₀ * F₀ = C (σ⁻¹ ^ 2) * (F * F) := by
      simp only [F₀, sq, C_mul]; ring
    rw [hmul, C_mul_apply, ← hσ_sq]
    field_simp [hσ_pos.ne']
  have hs₀_ge : (1 / 2000 : ℝ) ≤ rcS (gaussE d) F₀ := by
    rw [rcS_const_mul]
    have hpow4 : σ⁻¹ ^ 4 = (gaussE d (F * F) ^ 2)⁻¹ := by
      have hσ4 : σ ^ 4 = gaussE d (F * F) ^ 2 := by rw [← hσ_sq]; ring
      rw [inv_pow, hσ4]
    rw [hpow4]
    have hv2_pos : 0 < gaussE d (F * F) ^ 2 := sq_pos_of_pos hv_pos
    have hmul := mul_le_mul_of_nonneg_left hs_ge (inv_nonneg.mpr hv2_pos.le)
    rwa [mul_comm (1 / 2000 : ℝ), ← mul_assoc, inv_mul_cancel₀ hv2_pos.ne', one_mul] at hmul
  have hlt := hF₀.abs_first_moment_lt_sqrt_two_div_pi_unit_of_s_ge hF₀2 hne₀ hs₀_ge
  have hscale : (∫ x, |eval x F| ∂(stdGaussian d)) = σ * ∫ x, |eval x F₀| ∂(stdGaussian d) := by
    have hpt : ∀ x, |eval x F| = σ * |eval x F₀| := fun x ↦ by
      have hev : eval x F = σ * eval x F₀ := by
        simp only [F₀, map_mul, eval_C]
        field_simp [hσ_pos.ne']
      rw [hev, abs_mul, abs_of_pos hσ_pos]
    simp_rw [hpt]
    exact integral_const_mul σ _
  rw [hscale, mul_comm √(2 / Real.pi) σ]
  exact mul_lt_mul_of_pos_left hlt hσ_pos

end

end Grothe.LowerAnalytic
