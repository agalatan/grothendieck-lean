import Grothe.Upper.Kernel.CayleyCellKernel
import Grothe.Upper.Weighted.FastTransformKernel
import Grothe.Upper.Weighted.LaguerreSound

set_option warningAsError true
set_option maxRecDepth 2000
set_option exponentiation.threshold 4096

/-!
# Soundness of the Mathlib-Free `Nat`-SWAR Transform Kernel (`FastTransformSound`)

Connects the executable `Nat`-SWAR evaluators in `Grothe.Upper.Weighted.FastTransformKernel` to
the mathematical specification and Frobenius / `ℓ¹` error theorems in
`Grothe.Upper.Weighted.SymmetricPower`, `Grothe.Upper.Weighted.DyadicWick`, and
`Grothe.Upper.Weighted.ProjectionTail`.
-/

namespace Grothe.Upper.Weighted

open Finset Polynomial Real MeasureTheory
open Grothe.Upper Grothe.Upper.Kernel Grothe.Upper.Kernel.Cell Grothe.Upper.Kernel.WideCell
open Grothe.Upper.Kernel.CayleyCell
open Grothe.Upper.Weighted.LaguerreKernel
open Grothe.Upper.Weighted.FastTransformKernel
open scoped ComplexConjugate

noncomputable section

/-! ### 1. Fixed-point rounding & structural sum equivalences -/

lemma clampIntK_eq_clampInt {B : ℤ} (hB : 0 ≤ B) (q : ℤ) :
    clampIntK B q = clampInt B q := by
  unfold clampIntK clampInt
  split_ifs with h1 h2
  · rw [min_eq_left h1.le, max_eq_right (by linarith)]
  · rw [min_eq_right (not_lt.1 h1), max_eq_left h2.le]
  · rw [min_eq_right (not_lt.1 h1), max_eq_right (not_lt.1 h2)]

lemma roundFixedK_eq_roundFixed {B : ℤ} (hB : 0 ≤ B) (x : ℤ) :
    roundFixedK B x = roundFixed B x := by
  unfold roundFixedK roundFixed
  exact clampIntK_eq_clampInt hB _

lemma mulFixedK_eq_mulFixed {B : ℤ} (hB : 0 ≤ B) (a b : ℤ) :
    mulFixedK B a b = mulFixed B a b := by
  unfold mulFixedK mulFixed
  exact roundFixedK_eq_roundFixed hB _

lemma b58Int_eq : (b58Int : ℤ) = (2 : ℤ) ^ 58 := rfl

lemma b58Int_nonneg : (0 : ℤ) ≤ b58Int := by unfold b58Int; positivity

lemma b58Int_pos : (0 : ℤ) < b58Int := by unfold b58Int; positivity

lemma sumNat_eq_sum (n : ℕ) (f : ℕ → ℕ) :
    sumNat n f = ∑ i ∈ range n, f i := by
  induction n with
  | zero => rfl
  | succ m ih => simp only [sumNat, sum_range_succ, ih]

lemma sumInt_eq_finset_sum (n : ℕ) (f : ℕ → ℤ) :
    sumInt n f = ∑ i ∈ range n, f i := by
  induction n with
  | zero => simp [sumInt]
  | succ m ih => simp only [sumInt, sum_range_succ, ih]

/-! ### 2. Soundness of `buildQuarticCre33` and `buildReflCreCim82` + Cauchy coefficient bounds -/

private lemma polyConvRK_eq (m n : ℕ) (A B : ℕ → ℤ) (k : ℕ) :
    polyConvRK m n A B k = polyConvR m n A B k := by
  unfold polyConvRK polyConvR
  rw [sumInt_eq_finset_sum]
  exact sum_congr rfl fun a _ ↦ by split_ifs <;> simp_all

private lemma quarticBase9K_eq (s1 s2 s3 s4 : ℤ) :
    quarticBase9K s1 s2 s3 s4 = quarticBase9 s1 s2 s3 s4 := by
  funext k
  rcases k with _ | _ | _ | _ | _ | _ | _ | _ | _ | k <;> rfl

private lemma quarticMode33K_eq (s1 s2 s3 s4 : ℤ) (k : ℕ) :
    quarticMode33K s1 s2 s3 s4 k = quarticMode33 s1 s2 s3 s4 k := by
  unfold quarticMode33K quarticMode33
  have h1 : quarticBase9K s1 s2 s3 s4 = quarticBase9 s1 s2 s3 s4 := quarticBase9K_eq ..
  have h2 : polyConvRK 9 9 (quarticBase9 s1 s2 s3 s4) (quarticBase9 s1 s2 s3 s4) =
      polyConvR 9 9 (quarticBase9 s1 s2 s3 s4) (quarticBase9 s1 s2 s3 s4) := by
    funext j; exact polyConvRK_eq ..
  have h3 : polyConvRK 17 9
        (polyConvR 9 9 (quarticBase9 s1 s2 s3 s4) (quarticBase9 s1 s2 s3 s4))
        (quarticBase9 s1 s2 s3 s4) =
      polyConvR 17 9
        (polyConvR 9 9 (quarticBase9 s1 s2 s3 s4) (quarticBase9 s1 s2 s3 s4))
        (quarticBase9 s1 s2 s3 s4) := by
    funext j; exact polyConvRK_eq ..
  have h4 : polyConvRK 25 9
        (polyConvR 17 9
          (polyConvR 9 9 (quarticBase9 s1 s2 s3 s4) (quarticBase9 s1 s2 s3 s4))
          (quarticBase9 s1 s2 s3 s4))
        (quarticBase9 s1 s2 s3 s4) =
      polyConvR 25 9
        (polyConvR 17 9
          (polyConvR 9 9 (quarticBase9 s1 s2 s3 s4) (quarticBase9 s1 s2 s3 s4))
          (quarticBase9 s1 s2 s3 s4))
        (quarticBase9 s1 s2 s3 s4) := by
    funext j; exact polyConvRK_eq ..
  dsimp only
  rw [h1, h2, h3, h4]
  simp only [beq_iff_eq, decide_eq_true_eq]

private lemma polyConvCK_eq (m n : ℕ) (A B : ℕ → ℤ × ℤ) (k : ℕ) :
    polyConvCK m n A B k = polyConvC m n A B k := by
  unfold polyConvCK polyConvC
  rw [sumInt_eq_finset_sum, sumInt_eq_finset_sum]
  ext <;> (dsimp only; exact sum_congr rfl fun a _ ↦ by split_ifs <;> simp_all)

private lemma reflPhaseU0K_eq (c0 c1 c2 c3 c4 c5 c6 : ℤ) :
    reflPhaseU0K c0 c1 c2 c3 c4 c5 c6 = reflPhaseU0 c0 c1 c2 c3 c4 c5 c6 := by
  funext k
  rcases k with _ | _ | _ | _ | _ | _ | _ | k <;> rfl

private lemma reflPhaseUK_eq (bPh c0 c1 c2 c3 c4 c5 c6 : ℤ) :
    reflPhaseUK bPh c0 c1 c2 c3 c4 c5 c6 = reflPhaseU bPh c0 c1 c2 c3 c4 c5 c6 := by
  funext k
  unfold reflPhaseUK reflPhaseU
  rw [reflPhaseU0K_eq]
  by_cases hk : k = 3 <;> simp [hk]

private lemma reflPhaseVK_eq (bPh c0 c1 c2 c3 c4 c5 c6 : ℤ) :
    reflPhaseVK bPh c0 c1 c2 c3 c4 c5 c6 = reflPhaseV bPh c0 c1 c2 c3 c4 c5 c6 := by
  funext k
  unfold reflPhaseVK reflPhaseV
  dsimp only
  rw [reflPhaseU0K_eq, polyConvCK_eq]
  by_cases hk : k = 6 <;> simp [hk]

private lemma reflPhaseMode82K_eq (bPh c0 c1 c2 c3 c4 c5 c6 : ℤ) (z64 : ℕ → ℤ × ℤ) (k : ℕ) :
    reflPhaseMode82K bPh c0 c1 c2 c3 c4 c5 c6 z64 k =
      reflPhaseMode82 bPh c0 c1 c2 c3 c4 c5 c6 z64 k := by
  unfold reflPhaseMode82K reflPhaseMode82
  dsimp only
  have huv : polyConvCK 7 13 (reflPhaseUK bPh c0 c1 c2 c3 c4 c5 c6)
        (reflPhaseVK bPh c0 c1 c2 c3 c4 c5 c6) =
      polyConvC 7 13 (reflPhaseU bPh c0 c1 c2 c3 c4 c5 c6)
        (reflPhaseV bPh c0 c1 c2 c3 c4 c5 c6) := by
    funext j; rw [reflPhaseUK_eq, reflPhaseVK_eq, polyConvCK_eq]
  rw [huv, polyConvCK_eq]

/-- General Cauchy Fourier-coefficient bound: if a trigonometric polynomial
`∑_{j < M} c j * exp(i θ)^j` is bounded in norm by `D` on the unit circle, then `‖c k‖ ≤ D`
for every `k < M`. -/
private lemma norm_fourier_coeff_le_of_circle_bound {M : ℕ} {c : ℕ → ℂ} {D : ℝ}
    (hbd : ∀ w : ℂ, ‖w‖ = 1 → ‖∑ j ∈ range M, c j * w ^ j‖ ≤ D)
    {k : ℕ} (hk : k < M) :
    ‖c k‖ ≤ D := by
  have hexp_norm : ∀ θ : ℝ, ‖Complex.exp ((θ : ℂ) * Complex.I)‖ = 1 :=
    fun θ ↦ Complex.norm_exp_ofReal_mul_I θ
  let g : ℝ → ℂ := fun θ ↦
    (∑ j ∈ range M, c j * (Complex.exp ((θ : ℂ) * Complex.I)) ^ j) *
      Complex.exp (((-(k : ℤ) : ℤ) : ℂ) * ((θ : ℂ) * Complex.I))
  have hg_cont : Continuous g := by unfold g; fun_prop
  have hg_int : IntervalIntegrable g MeasureTheory.volume (-Real.pi) Real.pi :=
    hg_cont.intervalIntegrable _ _
  have hg_norm : ∀ θ : ℝ, ‖g θ‖ ≤ D := fun θ ↦ by
    dsimp only [g]
    rw [norm_mul,
      show (((-(k : ℤ) : ℤ) : ℂ) * ((θ : ℂ) * Complex.I)) =
        (((-(k : ℤ) : ℤ) * θ : ℝ) : ℂ) * Complex.I by push_cast; ring,
      Complex.norm_exp_ofReal_mul_I, mul_one]
    exact hbd _ (hexp_norm θ)
  -- Evaluate `∫_{-π}^π g(θ) dθ = 2 π * c k`
  have hint_term : ∀ j : ℕ,
      (∫ θ in (-Real.pi)..Real.pi,
        c j * ((Complex.exp ((θ : ℂ) * Complex.I)) ^ j *
          Complex.exp (((-(k : ℤ) : ℤ) : ℂ) * ((θ : ℂ) * Complex.I)))) =
      if j = k then ((2 * Real.pi : ℝ) : ℂ) * c j else 0 := fun j ↦ by
    have hpow : ∀ θ : ℝ,
        (Complex.exp ((θ : ℂ) * Complex.I)) ^ j *
            Complex.exp (((-(k : ℤ) : ℤ) : ℂ) * ((θ : ℂ) * Complex.I)) =
          Complex.exp ((((j : ℤ) - (k : ℤ) : ℤ) : ℂ) * ((θ : ℂ) * Complex.I)) := fun θ ↦ by
      rw [← Complex.exp_nat_mul, ← Complex.exp_add]
      congr 1; push_cast; ring
    simp_rw [hpow]
    rw [intervalIntegral.integral_const_mul]
    set d : ℤ := (j : ℤ) - (k : ℤ)
    by_cases hjk : j = k
    · subst hjk
      have hd0 : d = 0 := sub_self _
      rw [hd0, ite_eq_left rfl]
      simp [intervalIntegral.integral_const, Complex.real_smul]
      ring
    · rw [ite_eq_right hjk]
      have hd_ne : d ≠ 0 := by dsimp [d]; omega
      have hc_ne : ((d : ℂ) * Complex.I) ≠ 0 :=
        mul_ne_zero (by exact_mod_cast hd_ne) Complex.I_ne_zero
      have he : ∀ θ : ℝ, Complex.exp ((d : ℂ) * ((θ : ℂ) * Complex.I)) =
          Complex.exp (((d : ℂ) * Complex.I) * (θ : ℂ)) := fun θ ↦ by ring_nf
      simp_rw [he]
      rw [integral_exp_mul_complex hc_ne]
      have hper : Complex.exp (((d : ℂ) * Complex.I) * (Real.pi : ℂ)) =
          Complex.exp (((d : ℂ) * Complex.I) * (-(Real.pi : ℂ))) := by
        have hadd : ((d : ℂ) * Complex.I) * (Real.pi : ℂ) =
            ((d : ℂ) * Complex.I) * (-(Real.pi : ℂ)) +
              (d : ℂ) * (2 * (Real.pi : ℂ) * Complex.I) := by ring
        rw [hadd, Complex.exp_add, Complex.exp_int_mul_two_pi_mul_I, mul_one]
      simp [hper]
  have hint_eq : (∫ θ in (-Real.pi)..Real.pi, g θ) = ((2 * Real.pi : ℝ) : ℂ) * c k := by
    have hrew : g = fun (θ : ℝ) ↦ ∑ j ∈ range M,
        c j * ((Complex.exp ((θ : ℂ) * Complex.I)) ^ j *
          Complex.exp (((-(k : ℤ) : ℤ) : ℂ) * ((θ : ℂ) * Complex.I))) := by
      funext θ; dsimp only [g]; rw [sum_mul]; exact sum_congr rfl fun _ _ ↦ mul_assoc ..
    rw [hrew, intervalIntegral.integral_finsetSum fun j _ ↦
      (by fun_prop : Continuous _).intervalIntegrable _ _]
    simp_rw [hint_term]
    rw [sum_ite_eq' (range M) k, ite_eq_left (mem_range.2 hk)]
  have hle_pi : -Real.pi ≤ Real.pi := by linarith [Real.pi_pos]
  have hnorm_int : ‖∫ θ in (-Real.pi)..Real.pi, g θ‖ ≤ 2 * Real.pi * D := by
    calc ‖∫ θ in (-Real.pi)..Real.pi, g θ‖
        ≤ ∫ θ in (-Real.pi)..Real.pi, ‖g θ‖ :=
          intervalIntegral.norm_integral_le_integral_norm hle_pi
      _ ≤ ∫ _θ in (-Real.pi)..Real.pi, D :=
          intervalIntegral.integral_mono_on hle_pi hg_int.norm intervalIntegrable_const
            fun θ _ ↦ hg_norm θ
      _ = 2 * Real.pi * D := by rw [intervalIntegral.integral_const, smul_eq_mul]; ring
  rw [hint_eq, norm_mul, Complex.norm_real,
    Real.norm_of_nonneg (by positivity : (0 : ℝ) ≤ 2 * Real.pi)] at hnorm_int
  exact le_of_mul_le_mul_left hnorm_int (by positivity : (0 : ℝ) < 2 * Real.pi)

private lemma conj_pow_eq_re_sub_im (w : ℂ) (d : ℕ) :
    (conj w) ^ d = (((w ^ d).re : ℝ) : ℂ) - (((w ^ d).im : ℝ) : ℂ) * Complex.I := by
  rw [← map_pow]
  apply Complex.ext <;> simp [-map_pow]

private lemma sub_inv_pow_eq_two_I_im (w : ℂ) (d : ℕ) :
    w ^ d - (conj w) ^ d = 2 * Complex.I * (((w ^ d).im : ℝ) : ℂ) := by
  have hz1 : w ^ d = (((w ^ d).re : ℝ) : ℂ) + (((w ^ d).im : ℝ) : ℂ) * Complex.I :=
    (Complex.re_add_im (w ^ d)).symm
  linear_combination hz1 - conj_pow_eq_re_sub_im w d

private lemma buildQuarticModes33Arr_getD (s1 s2 s3 s4 : ℤ) {k : ℕ} (hk : k < 33) :
    (buildQuarticModes33Arr s1 s2 s3 s4).getD k 0 = quarticMode33K s1 s2 s3 s4 k := by
  unfold buildQuarticModes33Arr quarticMode33K
  rw [array_ofFn_getD _ k 0 hk]
  dsimp only
  set u1 := quarticBase9K s1 s2 s3 s4
  set u2 := polyConvRK 9 9 u1 u1
  set u3 := polyConvRK 17 9 u2 u1
  set u4 := polyConvRK 25 9 u3 u1
  set u2Arr : Array Int := Array.ofFn fun (j : Fin 17) ↦ u2 j.val
  have hu2 : ∀ a < 17, u2Arr.getD a 0 = u2 a := fun a ha ↦ array_ofFn_getD _ a 0 ha
  set u3Arr : Array Int := Array.ofFn fun (j : Fin 25) ↦
    polyConvRK 17 9 (fun a ↦ u2Arr.getD a 0) u1 j.val
  have hu3 : ∀ a < 25, u3Arr.getD a 0 = u3 a := fun a ha ↦ by
    rw [array_ofFn_getD _ a 0 ha]; dsimp only [u3, polyConvRK]
    rw [sumInt_eq_finset_sum, sumInt_eq_finset_sum]
    refine sum_congr rfl fun b hb ↦ ?_
    rw [hu2 b (mem_range.1 hb)]
  set u4Arr : Array Int := Array.ofFn fun (j : Fin 33) ↦
    polyConvRK 25 9 (fun a ↦ u3Arr.getD a 0) u1 j.val
  have hu4 : ∀ a < 33, u4Arr.getD a 0 = u4 a := fun a ha ↦ by
    rw [array_ofFn_getD _ a 0 ha]; dsimp only [u4, polyConvRK]
    rw [sumInt_eq_finset_sum, sumInt_eq_finset_sum]
    refine sum_congr rfl fun b hb ↦ ?_
    rw [hu3 b (mem_range.1 hb)]
  have h1 : (if decide (8 ≤ k ∧ k < 25) then 50 * ((2 : ℤ) ^ 44) * u2Arr.getD (k - 8) 0 else 0) =
      (if decide (8 ≤ k ∧ k < 25) then 50 * ((2 : ℤ) ^ 44) * u2 (k - 8) else 0) := by
    by_cases h : 8 ≤ k ∧ k < 25
    · simp only [decide_eq_true h, ↓reduceIte, hu2 (k - 8) (by omega)]
    · simp [h]
  have h2 : (if decide (4 ≤ k ∧ k < 29) then 150 * ((2 : ℤ) ^ 22) * u3Arr.getD (k - 4) 0 else 0) =
      (if decide (4 ≤ k ∧ k < 29) then 150 * ((2 : ℤ) ^ 22) * u3 (k - 4) else 0) := by
    by_cases h : 4 ≤ k ∧ k < 29
    · simp only [decide_eq_true h, ↓reduceIte, hu3 (k - 4) (by omega)]
    · simp [h]
  have h3 : 250 * u4Arr.getD k 0 = (if decide (k < 33) then 250 * u4 k else 0) := by
    simp only [decide_eq_true hk, ↓reduceIte, hu4 k hk]
  rw [h1, h2, h3]

/-- Soundness of `buildQuarticCre33`: certifies unit-disk bound `‖F u‖ ≤ 1` for
`scaledWideCellFn 64 u1 u2 lut1 lut2 33 15 cre33 #[]` AND entrywise coefficient bound
`|getWideCoeff nCells cre33 k cell| ≤ 2 ^ 88`. -/
theorem buildQuarticCre33_sound {u1 u2 lut1 lut2 : Array ℕ}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    {sines cre33 : Array Int}
    (hok : buildQuarticCre33 ((u1.size - 1) * (u2.size - 1)) sines = (true, cre33)) :
    let nCells := (u1.size - 1) * (u2.size - 1)
    (∀ u, ‖scaledWideCellFn 64 u1 u2 lut1 lut2 33 15 cre33 #[] u‖ ≤ 1) ∧
      (∀ k < 33, ∀ cell < nCells, |getWideCoeff nCells cre33 k cell| ≤ (2 ^ 88 : ℤ)) := by
  intro nCells
  unfold buildQuarticCre33 at hok
  simp only [Prod.mk.injEq, Bool.and_eq_true, decide_eq_true_eq] at hok
  obtain ⟨⟨_, hok_cells⟩, hcre_eq⟩ := hok
  subst hcre_eq
  have hcells_spec : ∀ cell < nCells,
      ∃ s1 s2 s3 s4 : ℤ,
        10 * (|s1| + |s2| + |s3| + |s4|) ≤ (2 ^ 22 : ℤ) ∧
        ∀ k < 33,
          getWideCoeff nCells
            (Array.ofFn fun (idx : Fin (33 * nCells)) ↦
              let k := idx.val / nCells
              let c := idx.val % nCells
              ((Array.ofFn fun (cIdx : Fin nCells) ↦
                let c := cIdx.val
                let s1 := sines.getD (4 * c) 0
                let s2 := sines.getD (4 * c + 1) 0
                let s3 := sines.getD (4 * c + 2) 0
                let s4 := sines.getD (4 * c + 3) 0
                (decide (10 * (s1.natAbs + s2.natAbs + s3.natAbs + s4.natAbs) ≤ 2 ^ 22),
                 buildQuarticModes33Arr s1 s2 s3 s4)).getD c (false, #[])).2.getD k 0)
            k cell = quarticMode33 s1 s2 s3 s4 k ∧
          getWideCoeff nCells (#[] : Array Int) k cell = 0 := by
    intro cell hcell
    have hcell_ok := List.all_eq_true.1 hok_cells cell (List.mem_range.2 hcell)
    rw [array_ofFn_getD _ cell (false, #[]) hcell] at hcell_ok
    dsimp only at hcell_ok
    rw [decide_eq_true_eq] at hcell_ok
    set s1 := sines.getD (4 * cell) 0
    set s2 := sines.getD (4 * cell + 1) 0
    set s3 := sines.getD (4 * cell + 2) 0
    set s4 := sines.getD (4 * cell + 3) 0
    have hcapZ : 10 * (|s1| + |s2| + |s3| + |s4|) ≤ (2 ^ 22 : ℤ) := by
      have hZ : ((10 * (s1.natAbs + s2.natAbs + s3.natAbs + s4.natAbs) : ℕ) : ℤ) ≤
          ((2 ^ 22 : ℕ) : ℤ) := Int.ofNat_le.2 hcell_ok
      push_cast at hZ
      have hZ' : 10 * (|s1| + |s2| + |s3| + |s4|) ≤ 4194304 := by
        simpa only [Int.natCast_natAbs] using hZ
      linarith
    refine ⟨s1, s2, s3, s4, hcapZ, fun k hk ↦ ⟨?_, by simp [getWideCoeff]⟩⟩
    have hnC_pos : 0 < nCells := lt_of_le_of_lt (Nat.zero_le _) hcell
    have hidx_lt : k * nCells + cell < 33 * nCells := by
      calc k * nCells + cell < k * nCells + nCells := Nat.add_lt_add_left hcell _
        _ = (k + 1) * nCells := by ring
        _ ≤ 33 * nCells := Nat.mul_le_mul_right nCells hk
    unfold getWideCoeff
    rw [array_ofFn_getD _ (k * nCells + cell) 0 hidx_lt]
    dsimp only
    have hdiv : (k * nCells + cell) / nCells = k := by
      rw [Nat.mul_comm k nCells, Nat.mul_add_div hnC_pos, Nat.div_eq_of_lt hcell, add_zero]
    have hmod : (k * nCells + cell) % nCells = cell := by
      rw [Nat.mul_comm k nCells, Nat.mul_add_mod, Nat.mod_eq_of_lt hcell]
    rw [hdiv, hmod, array_ofFn_getD _ cell (false, #[]) hcell]
    dsimp only
    rw [buildQuarticModes33Arr_getD s1 s2 s3 s4 hk, quarticMode33K_eq]
  have hF1 : ∀ u, ‖scaledWideCellFn 64 u1 u2 lut1 lut2 33 15 _ #[] u‖ ≤ 1 :=
    norm_scaledWideCellFn_quartic_le_one hu1 hu2 hlut1 hlut2 _ #[] hcells_spec
  refine ⟨hF1, fun k hk cell hcell ↦ ?_⟩
  obtain ⟨s1, s2, s3, s4, hcap, hk_spec⟩ := hcells_spec cell hcell
  rw [(hk_spec k hk).1]
  -- Evaluate the 33-mode quartic polynomial on the unit circle and apply Cauchy's bound
  have hcircle : ∀ w : ℂ, ‖w‖ = 1 →
      ‖∑ j ∈ range 33, ((quarticMode33 s1 s2 s3 s4 j : ℤ) : ℂ) * w ^ j‖ ≤ (2 : ℝ) ^ 88 := by
    intro w hw
    have hw_ne : w ≠ 0 := fun h0 ↦ by simp [h0] at hw
    -- Use `norm_quartic_four_sine_le_one` via the exact algebraic factorization of `quarticMode33`
    set u1_fn := quarticBase9 s1 s2 s3 s4
    set u2_fn := polyConvR 9 9 u1_fn u1_fn
    set u3_fn := polyConvR 17 9 u2_fn u1_fn
    set u4_fn := polyConvR 25 9 u3_fn u1_fn
    have hwc : w * conj w = 1 := by
      rw [mul_comm, ← Complex.normSq_eq_conj_mul_self, Complex.normSq_eq_norm_sq, hw]; simp
    let θ : ℝ := (10 : ℝ) / ((2 : ℝ) ^ 22) *
      ((s1 : ℝ) * (w ^ 1).im + (s2 : ℝ) * (w ^ 2).im +
        (s3 : ℝ) * (w ^ 3).im + (s4 : ℝ) * (w ^ 4).im)
    have hθ_abs : |θ| ≤ 1 := by
      have him_le : ∀ d : ℕ, |(w ^ d).im| ≤ 1 := fun d ↦
        (Complex.abs_im_le_norm (w ^ d)).trans_eq (by rw [norm_pow, hw, one_pow])
      have hsum_im : |(s1 : ℝ) * (w ^ 1).im + (s2 : ℝ) * (w ^ 2).im +
          (s3 : ℝ) * (w ^ 3).im + (s4 : ℝ) * (w ^ 4).im| ≤
          |(s1 : ℝ)| + |(s2 : ℝ)| + |(s3 : ℝ)| + |(s4 : ℝ)| := by
        calc |(s1 : ℝ) * (w ^ 1).im + (s2 : ℝ) * (w ^ 2).im +
                (s3 : ℝ) * (w ^ 3).im + (s4 : ℝ) * (w ^ 4).im|
            ≤ |(s1 : ℝ) * (w ^ 1).im| + |(s2 : ℝ) * (w ^ 2).im| +
                |(s3 : ℝ) * (w ^ 3).im| + |(s4 : ℝ) * (w ^ 4).im| := by
              refine (abs_add_le _ _).trans (add_le_add ?_ le_rfl)
              refine (abs_add_le _ _).trans (add_le_add ?_ le_rfl)
              exact abs_add_le _ _
          _ ≤ |(s1 : ℝ)| + |(s2 : ℝ)| + |(s3 : ℝ)| + |(s4 : ℝ)| := by
              simp only [abs_mul]
              have m1 := mul_le_of_le_one_right (abs_nonneg (s1 : ℝ)) (him_le 1)
              have m2 := mul_le_of_le_one_right (abs_nonneg (s2 : ℝ)) (him_le 2)
              have m3 := mul_le_of_le_one_right (abs_nonneg (s3 : ℝ)) (him_le 3)
              have m4 := mul_le_of_le_one_right (abs_nonneg (s4 : ℝ)) (him_le 4)
              linarith
      have hsR : (10 : ℝ) * (|(s1 : ℝ)| + |(s2 : ℝ)| + |(s3 : ℝ)| + |(s4 : ℝ)|) ≤
          (2 : ℝ) ^ 22 := by
        have hcast :
            ((10 * (|s1| + |s2| + |s3| + |s4|) : ℤ) : ℝ) ≤ (((2 : ℤ) ^ 22 : ℤ) : ℝ) :=
          Int.cast_le.2 hcap
        simpa only [Int.cast_mul, Int.cast_add, Int.cast_abs, Int.cast_ofNat, Int.cast_pow]
          using hcast
      dsimp only [θ]
      rw [abs_mul, abs_of_pos (by positivity : (0 : ℝ) < 10 / (2 : ℝ) ^ 22)]
      calc (10 / (2 : ℝ) ^ 22) *
              |(s1 : ℝ) * (w ^ 1).im + (s2 : ℝ) * (w ^ 2).im +
                (s3 : ℝ) * (w ^ 3).im + (s4 : ℝ) * (w ^ 4).im|
          ≤ (10 / (2 : ℝ) ^ 22) * (|(s1 : ℝ)| + |(s2 : ℝ)| + |(s3 : ℝ)| + |(s4 : ℝ)|) :=
            mul_le_mul_of_nonneg_left hsum_im (by positivity)
        _ ≤ 1 := by linarith
    have hU1_eval : ∑ j ∈ range 9, ((u1_fn j : ℤ) : ℂ) * w ^ j =
        w ^ 4 * (Complex.I * (((2 : ℝ) ^ 22 / 5 : ℝ) : ℂ) * (θ : ℂ)) := by
      have h9 : ∑ j ∈ range 9, ((u1_fn j : ℤ) : ℂ) * w ^ j =
          (-(s4 : ℂ)) * w ^ 0 + (-(s3 : ℂ)) * w ^ 1 + (-(s2 : ℂ)) * w ^ 2 +
            (-(s1 : ℂ)) * w ^ 3 + 0 * w ^ 4 + (s1 : ℂ) * w ^ 5 + (s2 : ℂ) * w ^ 6 +
            (s3 : ℂ) * w ^ 7 + (s4 : ℂ) * w ^ 8 := by
        iterate 9 rw [sum_range_succ]
        simp [u1_fn, quarticBase9]
      rw [h9]
      have hw_inv : ∀ a b : ℕ, a + b = 4 → w ^ a = w ^ 4 * (conj w) ^ b := fun a b hab ↦ by
        calc w ^ a = w ^ a * (w * conj w) ^ b := by rw [hwc, one_pow, mul_one]
          _ = w ^ (a + b) * (conj w) ^ b := by rw [mul_pow w (conj w) b, ← mul_assoc, ← pow_add]
          _ = w ^ 4 * (conj w) ^ b := by rw [hab]
      rw [hw_inv 0 4 rfl, hw_inv 1 3 rfl, hw_inv 2 2 rfl, hw_inv 3 1 rfl]
      have hfactor : (-(s4 : ℂ)) * (w ^ 4 * conj w ^ 4) + (-(s3 : ℂ)) * (w ^ 4 * conj w ^ 3) +
            (-(s2 : ℂ)) * (w ^ 4 * conj w ^ 2) + (-(s1 : ℂ)) * (w ^ 4 * conj w ^ 1) +
            0 * w ^ 4 + (s1 : ℂ) * w ^ 5 + (s2 : ℂ) * w ^ 6 +
            (s3 : ℂ) * w ^ 7 + (s4 : ℂ) * w ^ 8 =
          w ^ 4 * ((s1 : ℂ) * (w ^ 1 - conj w ^ 1) + (s2 : ℂ) * (w ^ 2 - conj w ^ 2) +
            (s3 : ℂ) * (w ^ 3 - conj w ^ 3) + (s4 : ℂ) * (w ^ 4 - conj w ^ 4)) := by ring
      rw [hfactor, sub_inv_pow_eq_two_I_im w 1, sub_inv_pow_eq_two_I_im w 2,
        sub_inv_pow_eq_two_I_im w 3, sub_inv_pow_eq_two_I_im w 4]
      dsimp only [θ]
      push_cast; ring
    have hU2_eval : ∑ j ∈ range 17, ((u2_fn j : ℤ) : ℂ) * w ^ j =
        (∑ j ∈ range 9, ((u1_fn j : ℤ) : ℂ) * w ^ j) ^ 2 := by
      simpa only [sq] using polyConvR_eval 9 9 (by norm_num) (by norm_num) u1_fn u1_fn w
    have hU3_eval : ∑ j ∈ range 25, ((u3_fn j : ℤ) : ℂ) * w ^ j =
        (∑ j ∈ range 9, ((u1_fn j : ℤ) : ℂ) * w ^ j) ^ 3 := by
      have h := polyConvR_eval 17 9 (by norm_num) (by norm_num) u2_fn u1_fn w
      change ∑ j ∈ range 25, ((u3_fn j : ℤ) : ℂ) * w ^ j = _ at h
      rw [h, hU2_eval]; ring
    have hU4_eval : ∑ j ∈ range 33, ((u4_fn j : ℤ) : ℂ) * w ^ j =
        (∑ j ∈ range 9, ((u1_fn j : ℤ) : ℂ) * w ^ j) ^ 4 := by
      have h := polyConvR_eval 25 9 (by norm_num) (by norm_num) u3_fn u1_fn w
      change ∑ j ∈ range 33, ((u4_fn j : ℤ) : ℂ) * w ^ j = _ at h
      rw [h, hU3_eval]; ring
    have hshift_sum : ∀ (sh len : ℕ) (f : ℕ → ℤ), sh + len ≤ 33 →
        (∑ k ∈ range 33,
          ((if sh ≤ k ∧ k < sh + len then f (k - sh) else 0 : ℤ) : ℂ) * w ^ k) =
        w ^ sh * ∑ j ∈ range len, ((f j : ℤ) : ℂ) * w ^ j := by
      intro sh len f hle
      rw [mul_sum]
      let φ : ℕ → ℕ := fun j ↦ sh + j
      have hinj : Set.InjOn φ (range len : Set ℕ) := fun a _ b _ h ↦ by dsimp [φ] at h; omega
      have hsub : (range len).image φ ⊆ range 33 := by
        intro k hk
        rcases mem_image.1 hk with ⟨j, hj, rfl⟩
        have := mem_range.1 hj
        exact mem_range.2 (by dsimp [φ]; omega)
      rw [← sum_subset hsub]
      · rw [sum_image hinj]
        refine sum_congr rfl fun j hj ↦ ?_
        have hjl : j < len := mem_range.1 hj
        dsimp only [φ]
        rw [ite_eq_left ⟨Nat.le_add_right sh j, by omega⟩, Nat.add_sub_cancel_left, pow_add]
        ring
      · intro k _ hknot
        have hnot : ¬(sh ≤ k ∧ k < sh + len) := by
          rintro ⟨h1, h2⟩
          exact hknot (mem_image.2 ⟨k - sh, mem_range.2 (by omega), by dsimp [φ]; omega⟩)
        rw [ite_eq_right hnot, Int.cast_zero, zero_mul]
    have hsplit : (∑ j ∈ range 33, ((quarticMode33 s1 s2 s3 s4 j : ℤ) : ℂ) * w ^ j) =
        (((2 : ℝ) ^ 88 : ℝ) : ℂ) * w ^ 16 *
          ((1 : ℂ) + 2 * Complex.I * (θ : ℂ) - 2 * (θ : ℂ) ^ 2 -
            (6 / 5 : ℂ) * Complex.I * (θ : ℂ) ^ 3 + (2 / 5 : ℂ) * (θ : ℂ) ^ 4) := by
      unfold quarticMode33
      dsimp only
      simp_rw [Int.cast_add, add_mul]
      rw [sum_add_distrib, sum_add_distrib, sum_add_distrib, sum_add_distrib]
      have s0 : ∑ k ∈ range 33,
          ((if k = 16 then (2 ^ 88 : ℤ) else 0 : ℤ) : ℂ) * w ^ k =
          (((2 : ℝ) ^ 88 : ℝ) : ℂ) * w ^ 16 := by
        rw [sum_eq_single 16]
        · simp; norm_num
        · intro k _ hne; rw [ite_eq_right hne, Int.cast_zero, zero_mul]
        · intro hnot; exfalso; exact hnot (mem_range.2 (by norm_num))
      have s_u1 := hshift_sum 12 9 (fun j ↦ 10 * (2 ^ 66 : ℤ) * u1_fn j) (by norm_num)
      have s_u2 := hshift_sum 8 17 (fun j ↦ 50 * (2 ^ 44 : ℤ) * u2_fn j) (by norm_num)
      have s_u3 := hshift_sum 4 25 (fun j ↦ 150 * (2 ^ 22 : ℤ) * u3_fn j) (by norm_num)
      have s_u4 : ∑ k ∈ range 33,
          ((if k < 33 then 250 * u4_fn k else 0 : ℤ) : ℂ) * w ^ k =
          (250 : ℂ) * ∑ k ∈ range 33, ((u4_fn k : ℤ) : ℂ) * w ^ k := by
        rw [mul_sum]
        refine sum_congr rfl fun k hk ↦ ?_
        rw [ite_eq_left (mem_range.1 hk), Int.cast_mul]; ring
      have f1 : ∑ j ∈ range 9, ((10 * (2 ^ 66 : ℤ) * u1_fn j : ℤ) : ℂ) * w ^ j =
          ((10 * (2 : ℝ) ^ 66 : ℝ) : ℂ) *
            ∑ j ∈ range 9, ((u1_fn j : ℤ) : ℂ) * w ^ j := by
        rw [mul_sum]; refine sum_congr rfl fun j _ ↦ ?_; push_cast; ring
      have f2 : ∑ j ∈ range 17, ((50 * (2 ^ 44 : ℤ) * u2_fn j : ℤ) : ℂ) * w ^ j =
          ((50 * (2 : ℝ) ^ 44 : ℝ) : ℂ) *
            ∑ j ∈ range 17, ((u2_fn j : ℤ) : ℂ) * w ^ j := by
        rw [mul_sum]; refine sum_congr rfl fun j _ ↦ ?_; push_cast; ring
      have f3 : ∑ j ∈ range 25, ((150 * (2 ^ 22 : ℤ) * u3_fn j : ℤ) : ℂ) * w ^ j =
          ((150 * (2 : ℝ) ^ 22 : ℝ) : ℂ) *
            ∑ j ∈ range 25, ((u3_fn j : ℤ) : ℂ) * w ^ j := by
        rw [mul_sum]; refine sum_congr rfl fun j _ ↦ ?_; push_cast; ring
      rw [s0, s_u1, s_u2, s_u3, s_u4, f1, f2, f3, hU4_eval, hU3_eval, hU2_eval, hU1_eval]
      have hI2 : Complex.I * Complex.I = -1 := Complex.I_mul_I
      push_cast
      linear_combination
        ((2 : ℂ) ^ 88 * w ^ 16 *
          (2 * (θ : ℂ) ^ 2 + (6 / 5 : ℂ) * Complex.I * (θ : ℂ) ^ 3 +
            (2 / 5 : ℂ) * (θ : ℂ) ^ 4 * (Complex.I * Complex.I - 1))) * hI2
    rw [hsplit, norm_mul, norm_mul, Complex.norm_real,
      Real.norm_of_nonneg (by positivity : (0 : ℝ) ≤ (2 : ℝ) ^ 88),
      norm_pow, hw, one_pow, mul_one]
    exact (mul_le_mul_of_nonneg_left (norm_quartic_four_sine_le_one hθ_abs)
      (by positivity)).trans_eq (mul_one _)
  have hcauchy := norm_fourier_coeff_le_of_circle_bound hcircle hk
  rw [Complex.norm_intCast] at hcauchy
  exact_mod_cast hcauchy

private lemma buildReflUV19Arr_getD (bPh c0 c1 c2 c3 c4 c5 c6 : ℤ) {a : ℕ} (ha : a < 19) :
    (buildReflUV19Arr bPh c0 c1 c2 c3 c4 c5 c6).getD a (0, 0) =
      polyConvCK 7 13 (reflPhaseUK bPh c0 c1 c2 c3 c4 c5 c6)
        (reflPhaseVK bPh c0 c1 c2 c3 c4 c5 c6) a := by
  unfold buildReflUV19Arr
  rw [array_ofFn_getD _ a (0, 0) ha]
  unfold polyConvCK
  ext <;> (
    dsimp only
    rw [sumInt_eq_finset_sum, sumInt_eq_finset_sum]
    refine sum_congr rfl fun j hj ↦ ?_
    have hj7 : j < 7 := mem_range.1 hj
    by_cases hcond : j ≤ a ∧ a - j < 13
    · simp only [decide_eq_true hcond, ↓reduceIte]
      rw [array_ofFn_getD _ j (0, 0) hj7, array_ofFn_getD _ (a - j) (0, 0) hcond.2]
    · simp [hcond])

private lemma reflPhaseMode82K_array_eq (nCells cell : ℕ) (cre64 cim64 : Array Int)
    (bPh c0 c1 c2 c3 c4 c5 c6 : ℤ) (k : ℕ) :
    polyConvCK 19 64
      (fun a ↦ (buildReflUV19Arr bPh c0 c1 c2 c3 c4 c5 c6).getD a (0, 0))
      (fun b ↦ (Array.ofFn fun (jIdx : Fin 64) ↦
        (getWideCoeff nCells cre64 jIdx.val cell,
         getWideCoeff nCells cim64 jIdx.val cell)).getD b (0, 0)) k =
    reflPhaseMode82 bPh c0 c1 c2 c3 c4 c5 c6
      (fun j ↦ (getWideCoeff nCells cre64 j cell, getWideCoeff nCells cim64 j cell)) k := by
  rw [← reflPhaseMode82K_eq]
  unfold reflPhaseMode82K polyConvCK
  ext <;> (
    dsimp only
    rw [sumInt_eq_finset_sum, sumInt_eq_finset_sum]
    refine sum_congr rfl fun a ha ↦ ?_
    have ha19 : a < 19 := mem_range.1 ha
    by_cases hcond : a ≤ k ∧ k - a < 64
    · have hb64 : k - a < 64 := hcond.2
      simp only [decide_eq_true hcond, ↓reduceIte]
      rw [buildReflUV19Arr_getD bPh c0 c1 c2 c3 c4 c5 c6 ha19,
        array_ofFn_getD _ (k - a) (0, 0) hb64]; rfl
    · simp [hcond])

private lemma reflPhaseMode82_coeff_le (nCells cell : ℕ)
    (cre64 cim64 qre64 qim64 : Array Int)
    (hsos64 : sosCellTotWide 64 nCells cre64 cim64 qre64 qim64 cell ≤ (2 ^ 64 : ℤ))
    {c0 c1 c2 c3 c4 c5 c6 : ℤ}
    (hc_sum : |c0| + 2 * (|c1| + |c2| + |c3| + |c4| + |c5| + |c6|) ≤ (2 ^ 15 : ℤ))
    {k : ℕ} (hk : k < 82) :
    let p := reflPhaseMode82 (2 ^ 15) c0 c1 c2 c3 c4 c5 c6
      (fun j ↦ (getWideCoeff nCells cre64 j cell, getWideCoeff nCells cim64 j cell)) k
    |p.1| ≤ (2 ^ 78 : ℤ) ∧ |p.2| ≤ (2 ^ 78 : ℤ) := by
  intro p
  let z64 : ℕ → ℤ × ℤ := fun m ↦
    (getWideCoeff nCells cre64 m cell, getWideCoeff nCells cim64 m cell)
  set cr_fn : ℕ → ℤ := fun j ↦ (reflPhaseMode82 (2 ^ 15) c0 c1 c2 c3 c4 c5 c6 z64 j).1
  set ci_fn : ℕ → ℤ := fun j ↦ (reflPhaseMode82 (2 ^ 15) c0 c1 c2 c3 c4 c5 c6 z64 j).2
  have hcircle : ∀ w : ℂ, ‖w‖ = 1 →
      ‖∑ j ∈ range 82, cellIntC cr_fn ci_fn j * w ^ j‖ ≤ (2 : ℝ) ^ 78 := by
    intro w hw1
    have hwc : w * conj w = 1 := by
      rw [mul_comm, ← Complex.normSq_eq_conj_mul_self, Complex.normSq_eq_norm_sq, hw1]; simp
    have hZ64_norm :
        ‖∑ j ∈ range 64, cellIntC (fun j ↦ (z64 j).1) (fun j ↦ (z64 j).2) j * w ^ j‖ ≤
          (2 : ℝ) ^ 32 := by
      have hsos := norm_sq_poly_pair_le_sos_wide 64
        (fun j ↦ getWideCoeff nCells cre64 j cell)
        (fun j ↦ getWideCoeff nCells cim64 j cell)
        (fun j ↦ getWideCoeff nCells qre64 j cell)
        (fun j ↦ getWideCoeff nCells qim64 j cell) hw1
      have hcap : ((sosCellTotWide 64 nCells cre64 cim64 qre64 qim64 cell : ℤ) : ℝ) ≤
          ((2 : ℝ) ^ 32) ^ 2 := by
        have : ((sosCellTotWide 64 nCells cre64 cim64 qre64 qim64 cell : ℤ) : ℝ) ≤
            ((2 ^ 64 : ℤ) : ℝ) := Int.cast_le.2 hsos64
        refine this.trans_eq ?_
        push_cast; norm_num
      exact le_of_sq_le_sq (hsos.trans hcap) (by positivity)
    let ψ : ℝ := ((c0 : ℝ) + 2 * ((c1 : ℝ) * (w ^ 1).re - (c2 : ℝ) * (w ^ 1).im +
      (c3 : ℝ) * (w ^ 2).re - (c4 : ℝ) * (w ^ 2).im +
      (c5 : ℝ) * (w ^ 3).re - (c6 : ℝ) * (w ^ 3).im)) / ((2 : ℝ) ^ 15)
    have hψ_abs : |ψ| ≤ 1 := by
      have hre_le : ∀ d : ℕ, |(w ^ d).re| ≤ 1 := fun d ↦
        (Complex.abs_re_le_norm (w ^ d)).trans_eq (by rw [norm_pow, hw1, one_pow])
      have him_le : ∀ d : ℕ, |(w ^ d).im| ≤ 1 := fun d ↦
        (Complex.abs_im_le_norm (w ^ d)).trans_eq (by rw [norm_pow, hw1, one_pow])
      have hterm_le : ∀ (c : ℝ) (x : ℝ), |x| ≤ 1 → |c * x| ≤ |c| := fun c x hx ↦ by
        rw [abs_mul]; exact mul_le_of_le_one_right (abs_nonneg c) hx
      have h6_le : |(c1 : ℝ) * (w ^ 1).re - (c2 : ℝ) * (w ^ 1).im +
          (c3 : ℝ) * (w ^ 2).re - (c4 : ℝ) * (w ^ 2).im +
          (c5 : ℝ) * (w ^ 3).re - (c6 : ℝ) * (w ^ 3).im| ≤
          |(c1 : ℝ)| + |(c2 : ℝ)| + |(c3 : ℝ)| +
            |(c4 : ℝ)| + |(c5 : ℝ)| + |(c6 : ℝ)| := by
        set a1 := (c1 : ℝ) * (w ^ 1).re
        set a2 := -((c2 : ℝ) * (w ^ 1).im)
        set a3 := (c3 : ℝ) * (w ^ 2).re
        set a4 := -((c4 : ℝ) * (w ^ 2).im)
        set a5 := (c5 : ℝ) * (w ^ 3).re
        set a6 := -((c6 : ℝ) * (w ^ 3).im)
        have hrew : a1 - (c2 : ℝ) * (w ^ 1).im + a3 - (c4 : ℝ) * (w ^ 2).im +
            a5 - (c6 : ℝ) * (w ^ 3).im = a1 + a2 + a3 + a4 + a5 + a6 := by
          dsimp only [a2, a4, a6]; ring
        rw [hrew]
        calc |a1 + a2 + a3 + a4 + a5 + a6|
            ≤ |a1| + |a2| + |a3| + |a4| + |a5| + |a6| := by
              refine (abs_add_le _ _).trans (add_le_add ?_ le_rfl)
              refine (abs_add_le _ _).trans (add_le_add ?_ le_rfl)
              refine (abs_add_le _ _).trans (add_le_add ?_ le_rfl)
              refine (abs_add_le _ _).trans (add_le_add ?_ le_rfl)
              exact abs_add_le _ _
          _ ≤ |(c1 : ℝ)| + |(c2 : ℝ)| + |(c3 : ℝ)| +
                |(c4 : ℝ)| + |(c5 : ℝ)| + |(c6 : ℝ)| := by
              dsimp only [a1, a2, a3, a4, a5, a6]
              simp only [abs_neg]
              linarith [hterm_le c1 _ (hre_le 1), hterm_le c2 _ (him_le 1),
                hterm_le c3 _ (hre_le 2), hterm_le c4 _ (him_le 2),
                hterm_le c5 _ (hre_le 3), hterm_le c6 _ (him_le 3)]
      have hcR : |(c0 : ℝ)| + 2 * (|(c1 : ℝ)| + |(c2 : ℝ)| + |(c3 : ℝ)| +
          |(c4 : ℝ)| + |(c5 : ℝ)| + |(c6 : ℝ)|) ≤ (2 : ℝ) ^ 15 := by
        have hcast : ((|c0| + 2 * (|c1| + |c2| + |c3| + |c4| + |c5| + |c6|) : ℤ) : ℝ) ≤
            (((2 : ℤ) ^ 15 : ℤ) : ℝ) := Int.cast_le.2 hc_sum
        simpa only [Int.cast_add, Int.cast_mul, Int.cast_abs, Int.cast_ofNat, Int.cast_pow]
          using hcast
      dsimp only [ψ]
      rw [abs_div, abs_of_pos (by positivity : (0 : ℝ) < (2 : ℝ) ^ 15),
        div_le_one (by positivity)]
      refine (abs_add_le _ _).trans ?_
      rw [abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
      linarith
    set u0_fn := reflPhaseU0 c0 c1 c2 c3 c4 c5 c6
    have hU0_eval :
        ∑ k ∈ range 7, cellIntC (fun k ↦ (u0_fn k).1) (fun k ↦ (u0_fn k).2) k * w ^ k =
          w ^ 3 * (Complex.I * (((2 : ℝ) ^ 15 : ℝ) : ℂ) * (ψ : ℂ)) := by
      have h7 : ∑ k ∈ range 7,
            cellIntC (fun k ↦ (u0_fn k).1) (fun k ↦ (u0_fn k).2) k * w ^ k =
          cellIntC (fun k ↦ (u0_fn k).1) (fun k ↦ (u0_fn k).2) 0 * w ^ 0 +
          cellIntC (fun k ↦ (u0_fn k).1) (fun k ↦ (u0_fn k).2) 1 * w ^ 1 +
          cellIntC (fun k ↦ (u0_fn k).1) (fun k ↦ (u0_fn k).2) 2 * w ^ 2 +
          cellIntC (fun k ↦ (u0_fn k).1) (fun k ↦ (u0_fn k).2) 3 * w ^ 3 +
          cellIntC (fun k ↦ (u0_fn k).1) (fun k ↦ (u0_fn k).2) 4 * w ^ 4 +
          cellIntC (fun k ↦ (u0_fn k).1) (fun k ↦ (u0_fn k).2) 5 * w ^ 5 +
          cellIntC (fun k ↦ (u0_fn k).1) (fun k ↦ (u0_fn k).2) 6 * w ^ 6 := by
        iterate 7 rw [sum_range_succ]
        ring
      rw [h7]
      have hw_inv : ∀ a b : ℕ, a + b = 3 → w ^ a = w ^ 3 * (conj w) ^ b := fun a b hab ↦ by
        calc w ^ a = w ^ a * (w * conj w) ^ b := by rw [hwc, one_pow, mul_one]
          _ = w ^ (a + b) * (conj w) ^ b := by rw [mul_pow w (conj w) b, ← mul_assoc, ← pow_add]
          _ = w ^ 3 * (conj w) ^ b := by rw [hab]
      rw [hw_inv 0 3 rfl, hw_inv 1 2 rfl, hw_inv 2 1 rfl]
      have hpair : ∀ (cx cy : ℤ) (d : ℕ),
          (((-cy : ℤ) : ℂ) + (cx : ℂ) * Complex.I) * w ^ d +
            ((cy : ℂ) + (cx : ℂ) * Complex.I) * (conj w) ^ d =
          2 * Complex.I * ((cx : ℂ) * (((w ^ d).re : ℝ) : ℂ) -
            (cy : ℂ) * (((w ^ d).im : ℝ) : ℂ)) := fun cx cy d ↦ by
        have hz1 : w ^ d = (((w ^ d).re : ℝ) : ℂ) + (((w ^ d).im : ℝ) : ℂ) * Complex.I :=
          (Complex.re_add_im (w ^ d)).symm
        push_cast
        linear_combination (-(cy : ℂ) + (cx : ℂ) * Complex.I) * hz1 +
          ((cy : ℂ) + (cx : ℂ) * Complex.I) * conj_pow_eq_re_sub_im w d
      dsimp only [u0_fn, reflPhaseU0, cellIntC]
      push_cast
      have hfactor :
          ((c6 : ℂ) + (c5 : ℂ) * Complex.I) * (w ^ 3 * conj w ^ 3) +
          ((c4 : ℂ) + (c3 : ℂ) * Complex.I) * (w ^ 3 * conj w ^ 2) +
          ((c2 : ℂ) + (c1 : ℂ) * Complex.I) * (w ^ 3 * conj w ^ 1) +
          (0 + (c0 : ℂ) * Complex.I) * w ^ 3 +
          (-(c2 : ℂ) + (c1 : ℂ) * Complex.I) * w ^ 4 +
          (-(c4 : ℂ) + (c3 : ℂ) * Complex.I) * w ^ 5 +
          (-(c6 : ℂ) + (c5 : ℂ) * Complex.I) * w ^ 6 =
          w ^ 3 * ((c0 : ℂ) * Complex.I +
            ((((-(c2 : ℤ) : ℤ) : ℂ) + (c1 : ℂ) * Complex.I) * w ^ 1 +
              ((c2 : ℂ) + (c1 : ℂ) * Complex.I) * conj w ^ 1) +
            ((((-(c4 : ℤ) : ℤ) : ℂ) + (c3 : ℂ) * Complex.I) * w ^ 2 +
              ((c4 : ℂ) + (c3 : ℂ) * Complex.I) * conj w ^ 2) +
            ((((-(c6 : ℤ) : ℤ) : ℂ) + (c5 : ℂ) * Complex.I) * w ^ 3 +
              ((c6 : ℂ) + (c5 : ℂ) * Complex.I) * conj w ^ 3)) := by push_cast; ring
      rw [hfactor, hpair c1 c2 1, hpair c3 c4 2, hpair c5 c6 3]
      dsimp only [ψ]
      push_cast; ring
    set u_fn := reflPhaseU (2 ^ 15) c0 c1 c2 c3 c4 c5 c6
    set v_fn := reflPhaseV (2 ^ 15) c0 c1 c2 c3 c4 c5 c6
    have hU_eval :
        ∑ k ∈ range 7, cellIntC (fun k ↦ (u_fn k).1) (fun k ↦ (u_fn k).2) k * w ^ k =
          w ^ 3 * (((2 : ℝ) ^ 15 : ℝ) : ℂ) * ((1 : ℂ) + Complex.I * (ψ : ℂ)) := by
      have hadd : ∀ k ∈ range 7,
          cellIntC (fun k ↦ (u_fn k).1) (fun k ↦ (u_fn k).2) k * w ^ k =
            cellIntC (fun k ↦ (u0_fn k).1) (fun k ↦ (u0_fn k).2) k * w ^ k +
              (if k = 3 then (((2 : ℝ) ^ 15 : ℝ) : ℂ) * w ^ 3 else 0) := by
        intro k _
        dsimp only [u_fn, reflPhaseU, cellIntC]
        split_ifs with hk3
        · subst hk3; push_cast; ring
        · push_cast; ring
      rw [sum_congr rfl hadd, sum_add_distrib, hU0_eval,
        sum_ite_eq' (range 7) 3, ite_eq_left (mem_range.2 (by norm_num))]
      ring
    have hV_eval :
        ∑ k ∈ range 13, cellIntC (fun k ↦ (v_fn k).1) (fun k ↦ (v_fn k).2) k * w ^ k =
          w ^ 6 * ((2 * ((2 : ℝ) ^ 15) ^ 2 : ℝ) : ℂ) * ((1 : ℂ) - (ψ : ℂ) ^ 2 / 2) := by
      have hadd : ∀ k ∈ range 13,
          cellIntC (fun k ↦ (v_fn k).1) (fun k ↦ (v_fn k).2) k * w ^ k =
            cellIntC (fun k ↦ (polyConvC 7 7 u0_fn u0_fn k).1)
              (fun k ↦ (polyConvC 7 7 u0_fn u0_fn k).2) k * w ^ k +
              (if k = 6 then ((2 * ((2 : ℝ) ^ 15) ^ 2 : ℝ) : ℂ) * w ^ 6 else 0) := by
        intro k _
        dsimp only [v_fn, reflPhaseV, cellIntC]
        split_ifs with hk6
        · subst hk6; push_cast; ring
        · push_cast; ring
      have hconv7 := polyConvC_eval 7 7 (by norm_num) (by norm_num) u0_fn u0_fn w
      change ∑ k ∈ range 13, _ = _ at hconv7
      rw [sum_congr rfl hadd, sum_add_distrib, hconv7, hU0_eval,
        sum_ite_eq' (range 13) 6, ite_eq_left (mem_range.2 (by norm_num))]
      have hI2 : Complex.I * Complex.I = -1 := Complex.I_mul_I
      push_cast
      linear_combination (w ^ 6 * ((2 : ℂ) ^ 15) ^ 2 * (ψ : ℂ) ^ 2) * hI2
    let uv_fn := polyConvC 7 13 u_fn v_fn
    have heval82 := polyConvC_eval 19 64 (by norm_num) (by norm_num) uv_fn z64 w
    have heval19 := polyConvC_eval 7 13 (by norm_num) (by norm_num) u_fn v_fn w
    change ‖∑ j ∈ range (19 + 64 - 1),
        cellIntC (fun j ↦ (polyConvC 19 64 uv_fn z64 j).1)
          (fun j ↦ (polyConvC 19 64 uv_fn z64 j).2) j * w ^ j‖ ≤ _
    rw [heval82]
    change ‖(∑ a ∈ range (7 + 13 - 1),
        cellIntC (fun a ↦ (polyConvC 7 13 u_fn v_fn a).1)
          (fun a ↦ (polyConvC 7 13 u_fn v_fn a).2) a * w ^ a) *
      (∑ b ∈ range 64, cellIntC (fun b ↦ (z64 b).1) (fun b ↦ (z64 b).2) b * w ^ b)‖ ≤ _
    rw [heval19, hU_eval, hV_eval]
    have hprod_uv :
        (w ^ 3 * (((2 : ℝ) ^ 15 : ℝ) : ℂ) * ((1 : ℂ) + Complex.I * (ψ : ℂ))) *
          (w ^ 6 * ((2 * ((2 : ℝ) ^ 15) ^ 2 : ℝ) : ℂ) * ((1 : ℂ) - (ψ : ℂ) ^ 2 / 2)) =
        (((2 : ℝ) ^ 46 : ℝ) : ℂ) * w ^ 9 *
          (((1 : ℂ) + Complex.I * (ψ : ℂ)) * ((1 : ℂ) - (ψ : ℂ) ^ 2 / 2)) := by
      push_cast; ring
    rw [hprod_uv, norm_mul, norm_mul, norm_mul, Complex.norm_real,
      Real.norm_of_nonneg (by positivity : (0 : ℝ) ≤ (2 : ℝ) ^ 46),
      norm_pow, hw1, one_pow, mul_one]
    have huv_bd : (2 : ℝ) ^ 46 *
        ‖((1 : ℂ) + Complex.I * (ψ : ℂ)) * ((1 : ℂ) - (ψ : ℂ) ^ 2 / 2)‖ ≤ (2 : ℝ) ^ 46 :=
      (mul_le_mul_of_nonneg_left (norm_refl_phase_factor_le_one hψ_abs)
        (by positivity)).trans_eq (mul_one _)
    calc ((2 : ℝ) ^ 46 * _) * _
        ≤ (2 : ℝ) ^ 46 * (2 : ℝ) ^ 32 :=
          mul_le_mul huv_bd hZ64_norm (norm_nonneg _) (by positivity)
      _ = (2 : ℝ) ^ 78 := by norm_num
  have hcauchy := norm_fourier_coeff_le_of_circle_bound hcircle hk
  have hre_le : |(cr_fn k : ℝ)| ≤ (2 : ℝ) ^ 78 := by
    have h1 := (Complex.abs_re_le_norm (cellIntC cr_fn ci_fn k)).trans hcauchy
    simpa [cellIntC] using h1
  have him_le : |(ci_fn k : ℝ)| ≤ (2 : ℝ) ^ 78 := by
    have h1 := (Complex.abs_im_le_norm (cellIntC cr_fn ci_fn k)).trans hcauchy
    simpa [cellIntC] using h1
  exact ⟨by exact_mod_cast hre_le, by exact_mod_cast him_le⟩

/-- Soundness of `buildReflCreCim82`: certifies unit-disk bound `‖F u‖ ≤ 1` for
`scaledWideCellFn 54 u1 u2 lut1 lut2 82 40 cre82 cim82` AND entrywise coefficient bounds
`|getWideCoeff nCells cre82 k cell| ≤ 2 ^ 78` and `|getWideCoeff nCells cim82 k cell| ≤ 2 ^ 78`. -/
theorem buildReflCreCim82_sound {u1 u2 lut1 lut2 : Array ℕ}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    {cParams cre64 cim64 qre64 qim64 cre82 cim82 : Array Int}
    (hsos : sosAllOKWide32 64 ((u1.size - 1) * (u2.size - 1))
      cre64 cim64 qre64 qim64 = true)
    (hok : buildReflCreCim82 ((u1.size - 1) * (u2.size - 1)) cParams cre64 cim64 =
      (true, cre82, cim82)) :
    let nCells := (u1.size - 1) * (u2.size - 1)
    (∀ u, ‖scaledWideCellFn 54 u1 u2 lut1 lut2 82 40 cre82 cim82 u‖ ≤ 1) ∧
      (∀ k < 82, ∀ cell < nCells,
        |getWideCoeff nCells cre82 k cell| ≤ (2 ^ 78 : ℤ) ∧
          |getWideCoeff nCells cim82 k cell| ≤ (2 ^ 78 : ℤ)) := by
  intro nCells
  unfold buildReflCreCim82 at hok
  simp only [Prod.mk.injEq, Bool.and_eq_true, decide_eq_true_eq] at hok
  obtain ⟨⟨_, hok_cells⟩, hcre_eq, hcim_eq⟩ := hok
  unfold sosAllOKWide32 sosCap32 at hsos
  simp only [Bool.and_eq_true] at hsos
  have hsos_all := hsos.2
  have hcells_spec : ∀ cell < nCells,
      sosCellTotWide 64 nCells cre64 cim64 qre64 qim64 cell ≤ (2 ^ 64 : ℤ) ∧
      ∃ c0 c1 c2 c3 c4 c5 c6 : ℤ,
        |c0| + 2 * (|c1| + |c2| + |c3| + |c4| + |c5| + |c6|) ≤ (2 ^ 15 : ℤ) ∧
        ∀ k < 82,
          (getWideCoeff nCells cre82 k cell, getWideCoeff nCells cim82 k cell) =
            reflPhaseMode82 (2 ^ 15) c0 c1 c2 c3 c4 c5 c6
              (fun j ↦ (getWideCoeff nCells cre64 j cell, getWideCoeff nCells cim64 j cell)) k := by
    intro cell hcell
    have hsos_cell : sosCellTotWide 64 nCells cre64 cim64 qre64 qim64 cell ≤ (2 ^ 64 : ℤ) := by
      have h1 := List.all_eq_true.1 hsos_all cell (List.mem_range.2 hcell)
      exact of_decide_eq_true h1
    have hcell_ok := List.all_eq_true.1 hok_cells cell (List.mem_range.2 hcell)
    rw [array_ofFn_getD _ cell (false, #[]) hcell] at hcell_ok
    dsimp only at hcell_ok
    rw [decide_eq_true_eq] at hcell_ok
    set c0 := cParams.getD (7 * cell) 0
    set c1 := cParams.getD (7 * cell + 1) 0
    set c2 := cParams.getD (7 * cell + 2) 0
    set c3 := cParams.getD (7 * cell + 3) 0
    set c4 := cParams.getD (7 * cell + 4) 0
    set c5 := cParams.getD (7 * cell + 5) 0
    set c6 := cParams.getD (7 * cell + 6) 0
    have hcapZ : |c0| + 2 * (|c1| + |c2| + |c3| + |c4| + |c5| + |c6|) ≤ (2 ^ 15 : ℤ) := by
      have hZ := Int.ofNat_le.2 hcell_ok
      push_cast at hZ
      have hZ' : |c0| + 2 * (|c1| + |c2| + |c3| + |c4| + |c5| + |c6|) ≤ 32768 := by
        simpa only [Int.natCast_natAbs] using hZ
      linarith
    refine ⟨hsos_cell, c0, c1, c2, c3, c4, c5, c6, hcapZ, fun k hk ↦ ?_⟩
    have hnC_pos : 0 < nCells := lt_of_le_of_lt (Nat.zero_le _) hcell
    have hidx_lt : k * nCells + cell < 82 * nCells := by
      calc k * nCells + cell < k * nCells + nCells := Nat.add_lt_add_left hcell _
        _ = (k + 1) * nCells := by ring
        _ ≤ 82 * nCells := Nat.mul_le_mul_right nCells hk
    have hdiv : (k * nCells + cell) / nCells = k := by
      rw [Nat.mul_comm k nCells, Nat.mul_add_div hnC_pos, Nat.div_eq_of_lt hcell, add_zero]
    have hmod : (k * nCells + cell) % nCells = cell := by
      rw [Nat.mul_comm k nCells, Nat.mul_add_mod, Nat.mod_eq_of_lt hcell]
    rw [← hcre_eq, ← hcim_eq]
    unfold getWideCoeff
    rw [array_ofFn_getD _ (k * nCells + cell) 0 hidx_lt,
      array_ofFn_getD _ (k * nCells + cell) 0 hidx_lt]
    dsimp only
    rw [hdiv, hmod, array_ofFn_getD _ cell (false, #[]) hcell]
    dsimp only
    rw [array_ofFn_getD _ k (0, 0) hk, Prod.mk.eta]
    exact reflPhaseMode82K_array_eq nCells cell cre64 cim64 ((2 : ℤ) ^ 15) c0 c1 c2 c3 c4 c5 c6 k
  have hF1 := norm_scaledWideCellFn_reflPhase_le_one hu1 hu2 hlut1 hlut2
    cre64 cim64 qre64 qim64 cre82 cim82 hcells_spec
  refine ⟨hF1, fun k hk cell hcell ↦ ?_⟩
  obtain ⟨hsos_c, c0, c1, c2, c3, c4, c5, c6, hcap, hk_spec⟩ := hcells_spec cell hcell
  obtain ⟨hreZ, himZ⟩ := reflPhaseMode82_coeff_le nCells cell cre64 cim64 qre64 qim64
    hsos_c hcap hk
  have hpair := hk_spec k hk
  have hcr_eq : getWideCoeff nCells cre82 k cell = _ := congrArg Prod.fst hpair
  have hci_eq : getWideCoeff nCells cim82 k cell = _ := congrArg Prod.snd hpair
  exact ⟨hcr_eq ▸ hreZ, hci_eq ▸ himZ⟩

lemma checkReflCells82OK_eq (nCells : ℕ) (cParams cre64 cim64 : Array Int) :
    checkReflCells82OK nCells cParams = (buildReflCreCim82 nCells cParams cre64 cim64).1 := by
  unfold checkReflCells82OK buildReflCreCim82
  dsimp only
  congr 1
  rw [Bool.eq_iff_iff, List.all_eq_true, List.all_eq_true]
  constructor <;> intro h c hc
  · have hc' := List.mem_range.1 hc
    rw [array_ofFn_getD _ c (false, #[]) hc']; exact h c hc
  · have hc' := List.mem_range.1 hc
    have h1 := h c hc
    rw [array_ofFn_getD _ c (false, #[]) hc'] at h1; exact h1

lemma buildReflModeCols82_eq (shCell h w : ℕ) (cParams cre64 cim64 : Array Int)
    {idxM : ℕ} (hidx : idxM < 82) :
    let res := buildReflCreCim82 (h * w) cParams cre64 cim64
    buildReflModeCols82 shCell h w cParams cre64 cim64 idxM =
      (shiftCellCols shCell h w res.2.1 idxM, shiftCellCols shCell h w res.2.2 idxM) := by
  intro res
  unfold res buildReflModeCols82 buildReflCreCim82 shiftCellCols
  dsimp only
  ext : 1 <;> (
    dsimp only
    refine Array.ext (Array.size_ofFn.trans Array.size_ofFn.symm) fun l hl1 _ ↦ ?_
    rw [Array.size_ofFn] at hl1
    rw [Array.getElem_ofFn, Array.getElem_ofFn]
    refine Array.ext (Array.size_ofFn.trans Array.size_ofFn.symm) fun p hp1 _ ↦ ?_
    rw [Array.size_ofFn] at hp1
    rw [Array.getElem_ofFn, Array.getElem_ofFn]
    dsimp only
    by_cases hpl : p < h ∧ l < w
    · have hc_lt : w * p + l < h * w := by
        calc w * p + l < w * p + w := Nat.add_lt_add_left hpl.2 _
          _ = w * (p + 1) := by ring
          _ ≤ w * h := Nat.mul_le_mul_left w hpl.1
          _ = h * w := Nat.mul_comm w h
      have hnC_pos : 0 < h * w := lt_of_le_of_lt (Nat.zero_le _) hc_lt
      have hidx_lt : idxM * (h * w) + (w * p + l) < 82 * (h * w) := by
        calc idxM * (h * w) + (w * p + l) < idxM * (h * w) + h * w :=
              Nat.add_lt_add_left hc_lt _
          _ = (idxM + 1) * (h * w) := by ring
          _ ≤ 82 * (h * w) := Nat.mul_le_mul_right (h * w) hidx
      have hdiv : (idxM * (h * w) + (w * p + l)) / (h * w) = idxM := by
        rw [Nat.mul_comm idxM (h * w), Nat.mul_add_div hnC_pos, Nat.div_eq_of_lt hc_lt, add_zero]
      have hmod : (idxM * (h * w) + (w * p + l)) % (h * w) = w * p + l := by
        rw [Nat.mul_comm idxM (h * w), Nat.mul_add_mod, Nat.mod_eq_of_lt hc_lt]
      simp only [decide_eq_true hpl, ↓reduceIte]
      unfold getWideCoeff
      rw [array_ofFn_getD _ _ (0, 0) hc_lt, array_ofFn_getD _ _ 0 hidx_lt]
      dsimp only
      rw [hdiv, hmod, array_ofFn_getD _ _ (false, #[]) hc_lt]
      dsimp only
      rw [array_ofFn_getD _ idxM (0, 0) hidx]
    · simp [hpl])

lemma getWideCoeff_scaleArray46 (nCells : ℕ) (arr : Array Int) (k cell : ℕ) :
    getWideCoeff nCells (scaleArray46 arr) k cell =
      getWideCoeff nCells arr k cell * (2 : ℤ) ^ 46 := by
  unfold getWideCoeff scaleArray46
  simp only [Array.getD_eq_getD_getElem?, Array.getElem?_map]
  cases arr[k * nCells + cell]? <;> simp

/-- Direct soundness of 32-bit 82-mode Fejér–Riesz SOS tables (`sosAllOKWide32 82`): certifies
`‖scaledWideCellFn 54 u1 u2 lut1 lut2 82 40 (scaleArray46 cre32) (scaleArray46 cim32) u‖ ≤ 1`
AND entrywise coefficient bounds `|c| ≤ 2 ^ 78`. -/
theorem sos32_to_refl82_sound {u1 u2 lut1 lut2 : Array ℕ}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    {cre32 cim32 qre32 qim32 : Array Int}
    (hsos_ok : sosAllOKWide32 82 ((u1.size - 1) * (u2.size - 1))
      cre32 cim32 qre32 qim32 = true) :
    let nCells := (u1.size - 1) * (u2.size - 1)
    let cre82 := scaleArray46 cre32
    let cim82 := scaleArray46 cim32
    (∀ u : ℂ × ℂ,
      ‖scaledWideCellFn 54 u1 u2 lut1 lut2 82 40 cre82 cim82 u‖ ≤ 1) ∧
    (∀ k < 82, ∀ cell < nCells,
      |getWideCoeff nCells cre82 k cell| ≤ (2 ^ 78 : ℤ) ∧
        |getWideCoeff nCells cim82 k cell| ≤ (2 ^ 78 : ℤ)) := by
  intro nCells cre82 cim82
  have hsos_cell : ∀ cell < nCells,
      sosCellTotWide 82 nCells cre32 cim32 qre32 qim32 cell ≤ sosCap32 := by
    unfold sosAllOKWide32 at hsos_ok
    simp only [Bool.and_eq_true, List.all_eq_true, List.mem_range, decide_eq_true_eq] at hsos_ok
    exact hsos_ok.2
  have hcircle82 : ∀ cell < nCells, ∀ w : ℂ, ‖w‖ = 1 →
      ‖∑ k ∈ range 82,
        cellIntC (fun k ↦ getWideCoeff nCells cre82 k cell)
          (fun k ↦ getWideCoeff nCells cim82 k cell) k * w ^ k‖ ≤ (2 : ℝ) ^ 78 := by
    intro cell hcell w hw
    have hsq32 := norm_sq_poly_pair_le_sos_wide 82
      (fun k ↦ getWideCoeff nCells cre32 k cell)
      (fun k ↦ getWideCoeff nCells cim32 k cell)
      (fun k ↦ getWideCoeff nCells qre32 k cell)
      (fun k ↦ getWideCoeff nCells qim32 k cell) hw
    have hcap32 : ((sosCellTotWide 82 nCells cre32 cim32 qre32 qim32 cell : ℤ) : ℝ) ≤
        ((2 : ℝ) ^ 32) ^ 2 := by
      have h1 : ((sosCellTotWide 82 nCells cre32 cim32 qre32 qim32 cell : ℤ) : ℝ) ≤
          (sosCap32 : ℝ) := Int.cast_le.2 (hsos_cell cell hcell)
      exact h1.trans_eq (by unfold sosCap32; push_cast; norm_num)
    have h32 : ‖∑ k ∈ range 82,
        cellIntC (fun k ↦ getWideCoeff nCells cre32 k cell)
          (fun k ↦ getWideCoeff nCells cim32 k cell) k * w ^ k‖ ≤ (2 : ℝ) ^ 32 :=
      le_of_sq_le_sq (hsq32.trans hcap32) (by positivity)
    have hfac : ∑ k ∈ range 82,
        cellIntC (fun k ↦ getWideCoeff nCells cre82 k cell)
          (fun k ↦ getWideCoeff nCells cim82 k cell) k * w ^ k =
        (((2 : ℝ) ^ 46 : ℝ) : ℂ) * ∑ k ∈ range 82,
          cellIntC (fun k ↦ getWideCoeff nCells cre32 k cell)
            (fun k ↦ getWideCoeff nCells cim32 k cell) k * w ^ k := by
      rw [Finset.mul_sum]
      refine sum_congr rfl fun k _ ↦ ?_
      simp only [cellIntC, cre82, cim82, getWideCoeff_scaleArray46]
      push_cast; ring
    rw [hfac, norm_mul, Complex.norm_real,
      Real.norm_of_nonneg (by positivity : (0 : ℝ) ≤ (2 : ℝ) ^ 46)]
    calc (2 : ℝ) ^ 46 * _ ≤ (2 : ℝ) ^ 46 * (2 : ℝ) ^ 32 :=
          mul_le_mul_of_nonneg_left h32 (by positivity)
      _ = (2 : ℝ) ^ 78 := by norm_num
  refine ⟨fun u ↦ ?_, fun k hk cell hcell ↦ ?_⟩
  · unfold scaledWideCellFn wideCellFn
    split_ifs with h
    · simp
    · push Not at h
      obtain ⟨hz1, hz2, hr1, hr2⟩ := h
      have hph1 : ‖ph u.1‖ = 1 := by simp [ph, div_self (norm_ne_zero_iff.2 hz1)]
      have hph2 : ‖ph u.2‖ = 1 := by simp [ph, div_self (norm_ne_zero_iff.2 hz2)]
      set w := ph u.1 * conj (ph u.2)
      have hw : ‖w‖ = 1 := by rw [norm_mul, Complex.norm_conj, hph1, hph2, mul_one]
      have hb1 := (dyadBin256_spec hu1 hlut1 hr1).1
      have hb2 := (dyadBin256_spec hu2 hlut2 hr2).1
      set cell := wideCellIdx (u2.size - 1) lut1 lut2 u.1 u.2
      have hcell : cell < nCells := by dsimp only [cell, wideCellIdx, nCells]; nlinarith
      have hsum_eq : ∑ k ∈ range 82, wideCoeffC nCells cre82 cim82 k cell * w ^ k =
          (∑ k ∈ range 82,
            cellIntC (fun k ↦ getWideCoeff nCells cre82 k cell)
              (fun k ↦ getWideCoeff nCells cim82 k cell) k * w ^ k) /
            (((2 : ℝ) ^ 24 : ℝ) : ℂ) := by
        rw [Finset.sum_div]
        refine sum_congr rfl fun k _ ↦ ?_
        unfold wideCoeffC cellIntC
        rw [div_mul_eq_mul_div]
      dsimp only
      rw [hsum_eq, norm_div, norm_mul, norm_mul, norm_pow, Complex.norm_conj, hph2, hw, one_pow,
        mul_one, one_mul, norm_div, Complex.norm_of_nonneg (by positivity : (0 : ℝ) ≤ (2 : ℝ) ^ 24),
        Complex.norm_of_nonneg (by positivity : (0 : ℝ) ≤ (2 : ℝ) ^ 54), div_div]
      rw [div_le_one (by positivity)]
      exact (hcircle82 cell hcell w hw).trans_eq (by norm_num)
  · have hcauchy := norm_fourier_coeff_le_of_circle_bound (hcircle82 cell hcell) hk
    have hre_le : |(getWideCoeff nCells cre82 k cell : ℝ)| ≤ (2 : ℝ) ^ 78 := by
      have h1 := (Complex.abs_re_le_norm (cellIntC (fun k ↦ getWideCoeff nCells cre82 k cell)
        (fun k ↦ getWideCoeff nCells cim82 k cell) k)).trans hcauchy
      simpa [cellIntC] using h1
    have him_le : |(getWideCoeff nCells cim82 k cell : ℝ)| ≤ (2 : ℝ) ^ 78 := by
      have h1 := (Complex.abs_im_le_norm (cellIntC (fun k ↦ getWideCoeff nCells cre82 k cell)
        (fun k ↦ getWideCoeff nCells cim82 k cell) k)).trans hcauchy
      simpa [cellIntC] using h1
    exact ⟨by exact_mod_cast hre_le, by exact_mod_cast him_le⟩

lemma buildReflSosModeCols82_eq (h w : ℕ) (cre32 cim32 : Array Int) (idxM : ℕ) :
    buildReflSosModeCols82 h w cre32 cim32 idxM =
      (shiftCellCols 20 h w (scaleArray46 cre32) idxM,
       shiftCellCols 20 h w (scaleArray46 cim32) idxM) := by
  unfold buildReflSosModeCols82 shiftCellCols
  refine Prod.ext ?_ ?_ <;> (
    refine Array.ext ?_ fun l hl1 hl2 ↦ ?_
    · simp only [Array.size_ofFn]
    · simp only [Array.getElem_ofFn]
      refine Array.ext ?_ fun p hp1 hp2 ↦ ?_
      · simp only [Array.size_ofFn]
      · simp only [Array.getElem_ofFn]
        by_cases hpl : p < h ∧ l < w
        · simp only [decide_eq_true hpl, ↓reduceIte, getWideCoeff_scaleArray46]
          have hpow : (2 : ℤ) ^ 46 = (2 : ℤ) ^ 26 * (2 : ℤ) ^ 20 := by norm_num
          rw [hpow, ← mul_assoc, Int.mul_ediv_cancel _ (by norm_num : (2 : ℤ) ^ 20 ≠ 0)]
        · simp [hpl])

/-! ### 3. Exact `Nat`-SWAR algebra (`packTree`, `unpackTree`, matrix contractions) -/

private lemma shiftLeft_eq_mul_pow (a s : ℕ) : a <<< s = a * 2 ^ s :=
  Nat.shiftLeft_eq a s

private lemma shiftRight_eq_div_pow (a s : ℕ) : a >>> s = a / 2 ^ s :=
  Nat.shiftRight_eq_div_pow a s

private lemma and_two_pow_sub_one_eq_mod (a s : ℕ) :
    a &&& (2 ^ s - 1) = a % 2 ^ s :=
  Nat.and_two_pow_sub_one_eq_mod a s

lemma packTree_lt (wBits : ℕ) :
    ∀ (d base : ℕ) {f : ℕ → ℕ},
      (∀ c < 1 <<< d, f (base + c) < 1 <<< wBits) →
      packTree wBits d base f < 1 <<< (wBits * (1 <<< d))
  | 0, base, f, hf => by
    simpa [packTree, shiftLeft_eq_mul_pow] using hf 0 (by simp [shiftLeft_eq_mul_pow])
  | d + 1, base, f, hf => by
    simp only [packTree]
    set half := 1 <<< d
    have h2 : 1 <<< (d + 1) = half + half := by
      simp only [half, shiftLeft_eq_mul_pow, pow_succ]; omega
    have hlo := packTree_lt wBits d base (f := f) fun c hc ↦
      hf c (by rw [h2]; omega)
    have hhi := packTree_lt wBits d (base + half) (f := f) fun c hc ↦ by
      rw [Nat.add_assoc]; exact hf (half + c) (by rw [h2]; omega)
    set M := 2 ^ (wBits * half)
    have hloM : packTree wBits d base f < M := by
      simpa only [M, half, shiftLeft_eq_mul_pow, one_mul] using hlo
    have hhiM : packTree wBits d (base + half) f < M := by
      simpa only [M, half, shiftLeft_eq_mul_pow, one_mul] using hhi
    rw [shiftLeft_eq_mul_pow (packTree wBits d (base + half) f) (wBits * half),
      shiftLeft_eq_mul_pow 1 (wBits * (1 <<< (d + 1))), one_mul, h2, Nat.mul_add, pow_add]
    change packTree wBits d base f + packTree wBits d (base + half) f * M < M * M
    have hhi_le : packTree wBits d (base + half) f + 1 ≤ M := hhiM
    calc packTree wBits d base f + packTree wBits d (base + half) f * M
        < M + packTree wBits d (base + half) f * M := Nat.add_lt_add_right hloM _
      _ = (packTree wBits d (base + half) f + 1) * M := by ring
      _ ≤ M * M := Nat.mul_le_mul_right M hhi_le

lemma packTree_add (wBits : ℕ) :
    ∀ (d base : ℕ) (f g : ℕ → ℕ),
      packTree wBits d base (fun c ↦ f c + g c) =
        packTree wBits d base f + packTree wBits d base g
  | 0, base, f, g => rfl
  | d + 1, base, f, g => by
    simp only [packTree, shiftLeft_eq_mul_pow]
    rw [packTree_add wBits d base f g, packTree_add wBits d (base + (1 * 2 ^ d)) f g]
    ring

lemma packTree_mul (wBits : ℕ) :
    ∀ (d base : ℕ) (f : ℕ → ℕ) (k : ℕ),
      packTree wBits d base f * k = packTree wBits d base (fun c ↦ f c * k)
  | 0, base, f, k => rfl
  | d + 1, base, f, k => by
    simp only [packTree, shiftLeft_eq_mul_pow]
    rw [Nat.add_mul, ← packTree_mul wBits d base f k,
      ← packTree_mul wBits d (base + (1 * 2 ^ d)) f k]
    ring

lemma sumNat_packTree (wBits d base : ℕ) :
    ∀ (n : ℕ) (F : ℕ → ℕ → ℕ),
      sumNat n (fun l ↦ packTree wBits d base (F l)) =
        packTree wBits d base (fun c ↦ sumNat n (fun l ↦ F l c))
  | 0, _ => by
    have hz : ∀ m b, packTree wBits m b (fun _ ↦ 0) = 0 := by
      intro m; induction m with
      | zero => intro _; rfl
      | succ m ih => intro b; simp [packTree, ih, shiftLeft_eq_mul_pow]
    exact (hz d base).symm
  | n + 1, F => by
    simp only [sumNat, sumNat_packTree wBits d base n F, ← packTree_add]

private lemma unpackTreeAux_spec (wBits : ℕ) {masks : Array ℕ} :
    ∀ (d : ℕ),
      (∀ k ≤ d, masks.getD k 0 = (1 <<< (wBits * (1 <<< k))) - 1) →
      ∀ (base : ℕ) {f : ℕ → ℕ},
        (∀ c < 1 <<< d, f (base + c) < 1 <<< wBits) →
        ∀ (acc : Array ℕ),
          unpackTreeAux wBits masks d (packTree wBits d base f) acc =
            acc ++ Array.ofFn fun (cIdx : Fin (1 <<< d)) ↦ f (base + cIdx.val)
  | 0, hmasks, base, f, hf, acc => by
    simp only [unpackTreeAux, packTree, hmasks 0 le_rfl]
    have hsh : 1 <<< (wBits * (1 <<< 0)) = 2 ^ wBits := by
      simp [shiftLeft_eq_mul_pow]
    have hlt : f base < 2 ^ wBits := by
      simpa [shiftLeft_eq_mul_pow] using hf 0 (by simp [shiftLeft_eq_mul_pow])
    rw [hsh, and_two_pow_sub_one_eq_mod, Nat.mod_eq_of_lt hlt]
    ext idx h1 h2
    · simp
    · simp only [Array.size_push] at h1
      rcases Nat.lt_succ_iff_lt_or_eq.1 h1 with hlt_acc | heq_acc
      · rw [Array.getElem_push_lt hlt_acc, Array.getElem_append_left hlt_acc]
      · subst heq_acc
        rw [Array.getElem_push_eq, Array.getElem_append_right (le_refl _)]
        simp
  | d + 1, hmasks, base, f, hf, acc => by
    simp only [unpackTreeAux, packTree]
    set half := 1 <<< d
    set halfShift := wBits * half
    have h2 : 1 <<< (d + 1) = half + half := by
      simp only [half, shiftLeft_eq_mul_pow, pow_succ]; omega
    have hmask_d : masks.getD d 0 = 2 ^ halfShift - 1 := by
      rw [hmasks d (Nat.le_succ d)]
      simp [halfShift, half, shiftLeft_eq_mul_pow]
    set lo := packTree wBits d base f
    set hi := packTree wBits d (base + half) f
    have hlo_f : ∀ c < half, f (base + c) < 1 <<< wBits :=
      fun c hc ↦ hf c (by rw [h2]; omega)
    have hhi_f : ∀ c < half, f (base + half + c) < 1 <<< wBits :=
      fun c hc ↦ by rw [Nat.add_assoc]; exact hf (half + c) (by rw [h2]; omega)
    have hlo_lt : lo < 2 ^ halfShift := by
      have h := packTree_lt wBits d base hlo_f
      simpa [halfShift, half, shiftLeft_eq_mul_pow] using h
    have hpow_pos : 0 < 2 ^ halfShift := Nat.two_pow_pos halfShift
    have hand_eq : (lo + (hi <<< halfShift)) &&& masks.getD d 0 = lo := by
      rw [hmask_d, and_two_pow_sub_one_eq_mod, shiftLeft_eq_mul_pow,
        Nat.add_mul_mod_self_right, Nat.mod_eq_of_lt hlo_lt]
    have hshr_eq : (lo + (hi <<< halfShift)) >>> halfShift = hi := by
      rw [shiftRight_eq_div_pow, shiftLeft_eq_mul_pow,
        Nat.add_mul_div_right _ _ hpow_pos, Nat.div_eq_of_lt hlo_lt, zero_add]
    rw [hand_eq, hshr_eq,
      unpackTreeAux_spec wBits d (fun k hk ↦ hmasks k (Nat.le_trans hk (Nat.le_succ d)))
        base hlo_f acc,
      unpackTreeAux_spec wBits d (fun k hk ↦ hmasks k (Nat.le_trans hk (Nat.le_succ d)))
        (base + half) hhi_f _,
      Array.append_assoc]
    congr 1
    ext idx h1 h2
    · simp [h2, half]
    · simp only [Array.size_append, Array.size_ofFn] at h1
      rw [Array.getElem_ofFn]
      by_cases hlt_half : idx < half
      · rw [Array.getElem_append_left (by simpa using hlt_half), Array.getElem_ofFn]
      · have hge : half ≤ idx := not_lt.1 hlt_half
        rw [Array.getElem_append_right (by simpa using hge)]
        simp only [Array.size_ofFn, Array.getElem_ofFn]
        rw [Nat.add_assoc, Nat.add_sub_of_le hge]

lemma unpackTree_packTree (wBits d : ℕ) {masks : Array ℕ}
    (hmasks : masks = buildTreeMasks wBits d)
    (base : ℕ) {f : ℕ → ℕ} (hf : ∀ c < 1 <<< d, f (base + c) < 1 <<< wBits) :
    unpackTree wBits d masks (packTree wBits d base f) =
      Array.ofFn fun (cIdx : Fin (1 <<< d)) ↦ f (base + cIdx.val) := by
  unfold unpackTree
  have hm : ∀ k ≤ d, masks.getD k 0 = (1 <<< (wBits * (1 <<< k))) - 1 := by
    intro k hk
    rw [hmasks]; unfold buildTreeMasks
    rw [array_ofFn_getD _ k 0 (Nat.lt_succ_of_le hk)]
  rw [unpackTreeAux_spec wBits d hm base hf (Array.mkEmpty (1 <<< d))]
  simp

/-- Exact dot-product identity for `swarRawDotBlock`: whenever `0 ≤ A + biasA`, `0 ≤ b + biasB`,
and the biased dot products fit in `wBits` bits (`< 2 ^ wBits`), `swarRawDotBlock` computes the
exact integer inner product `∑_{l < nCols} A(i0 + c, l) * b(l)`. -/
theorem swarRawDotBlock_spec (wBits d nCols : ℕ) {biasA biasB : ℤ}
    {masks : Array ℕ} (hmasks : masks = buildTreeMasks wBits d)
    (aRows : Array (Array Int)) (i0 : ℕ)
    {pCols : Array ℕ} {sumA : Array Int}
    (hp : (pCols, sumA) = packRowBlock wBits d nCols biasA aRows i0)
    (bRow : Array Int)
    (hA_nn : ∀ c < 1 <<< d, ∀ l < nCols, 0 ≤ (aRows.getD (i0 + c) #[]).getD l 0 + biasA)
    (hb_nn : ∀ l < nCols, 0 ≤ bRow.getD l 0 + biasB)
    (hfit : ∀ c < 1 <<< d,
      (∑ l ∈ range nCols,
        ((aRows.getD (i0 + c) #[]).getD l 0 + biasA).toNat *
          (bRow.getD l 0 + biasB).toNat) < 1 <<< wBits) :
    (swarRawDotBlock wBits d nCols biasA biasB masks pCols sumA bRow).size = 1 <<< d ∧
      ∀ c < 1 <<< d,
        (swarRawDotBlock wBits d nCols biasA biasB masks pCols sumA bRow).getD c 0 =
          ∑ l ∈ range nCols, (aRows.getD (i0 + c) #[]).getD l 0 * bRow.getD l 0 := by
  unfold packRowBlock at hp
  simp only [Prod.mk.injEq] at hp
  obtain ⟨hpCols, hsumA⟩ := hp
  unfold swarRawDotBlock
  refine ⟨Array.size_ofFn, fun c hc ↦ ?_⟩
  rw [array_ofFn_getD _ c 0 hc]; dsimp only
  -- Express `acc` as a single `packTree`
  have hterm_pack : ∀ l < nCols,
      (let bShift := (bRow.getD l 0 + biasB).toNat
       if bShift == 0 then 0 else pCols.getD l 0 * bShift) =
      packTree wBits d 0 fun c' ↦
        ((aRows.getD (i0 + c') #[]).getD l 0 + biasA).toNat *
          (bRow.getD l 0 + biasB).toNat := by
    intro l hl
    dsimp only
    set bS := (bRow.getD l 0 + biasB).toNat
    by_cases hb0 : bS = 0
    · rw [hb0]; simp only [beq_self_eq_true, ↓reduceIte, mul_zero]
      have hz : ∀ m b, packTree wBits m b (fun _ ↦ 0) = 0 := by
        intro m; induction m with
        | zero => intro _; rfl
        | succ m ih => intro b; simp [packTree, ih, shiftLeft_eq_mul_pow]
      exact (hz d 0).symm
    · rw [beq_false_of_ne hb0, ite_eq_right Bool.false_ne_true, hpCols,
        array_ofFn_getD _ l 0 hl, packTree_mul]
  have hsumNat_congr : ∀ (n : ℕ) (f g : ℕ → ℕ), (∀ l < n, f l = g l) →
      sumNat n f = sumNat n g := by
    intro n; induction n with
    | zero => intros; rfl
    | succ m ih =>
      intro f g hfg
      simp only [sumNat, ih f g (fun l hl ↦ hfg l (Nat.lt_succ_of_lt hl)),
        hfg m (Nat.lt_succ_self m)]
  rw [hsumNat_congr nCols _ _ hterm_pack, sumNat_packTree,
    unpackTree_packTree wBits d hmasks 0 (fun c' hc' ↦ by
      simpa only [zero_add, sumNat_eq_sum] using hfit c' hc'),
    array_ofFn_getD _ c 0 hc]
  dsimp only
  rw [zero_add, sumNat_eq_sum, hsumA, array_ofFn_getD _ c 0 hc,
    sumInt_eq_finset_sum, sumInt_eq_finset_sum]
  simp only [Int.ofNat_eq_natCast]
  push_cast
  have hprod_sum :
      (∑ x ∈ range nCols,
        ((((aRows.getD (i0 + c) #[]).getD x 0 + biasA).toNat : ℤ) *
          (((bRow.getD x 0 + biasB).toNat : ℤ)))) =
      (∑ l ∈ range nCols, (aRows.getD (i0 + c) #[]).getD l 0 * bRow.getD l 0) +
        biasB * (∑ l ∈ range nCols, (aRows.getD (i0 + c) #[]).getD l 0) +
        biasA * (∑ l ∈ range nCols, bRow.getD l 0) +
        (nCols : ℤ) * biasA * biasB := by
    have hitem : ∀ l ∈ range nCols,
        (((aRows.getD (i0 + c) #[]).getD l 0 + biasA).toNat : ℤ) *
          (((bRow.getD l 0 + biasB).toNat : ℤ)) =
        (aRows.getD (i0 + c) #[]).getD l 0 * bRow.getD l 0 +
          biasB * (aRows.getD (i0 + c) #[]).getD l 0 +
          biasA * bRow.getD l 0 + biasA * biasB := by
      intro l hl
      have hln : l < nCols := mem_range.1 hl
      rw [Int.toNat_of_nonneg (hA_nn c hc l hln), Int.toNat_of_nonneg (hb_nn l hln)]
      ring
    rw [sum_congr rfl hitem, sum_add_distrib, sum_add_distrib, sum_add_distrib,
      ← mul_sum, ← mul_sum, sum_const, card_range, nsmul_eq_mul]
    ring
  linarith

/-- Rounded SWAR dot-product identity for `swarRoundDotBlock` (`B = 2 ^ 58`, `nCols ≤ 160`,
`wBits ≥ 128`). -/
theorem swarRoundDotBlock_spec {wBits : ℕ} (hw : 128 ≤ wBits) (d : ℕ)
    {nCols : ℕ} (hnC : nCols ≤ 160)
    {masks : Array ℕ} (hmasks : masks = buildTreeMasks wBits d)
    (aRows : Array (Array Int)) (i0 : ℕ)
    {pCols : Array ℕ} {sumA : Array Int}
    (hp : (pCols, sumA) = packRowBlock wBits d nCols b58Int aRows i0)
    (bRow : Array Int)
    (hA_bdd : ∀ c < 1 <<< d, ∀ l < nCols, |(aRows.getD (i0 + c) #[]).getD l 0| ≤ b58Int)
    (hb_bdd : ∀ l < nCols, |bRow.getD l 0| ≤ b58Int) :
    (swarRoundDotBlock wBits d nCols b58Int masks pCols sumA bRow).size = 1 <<< d ∧
      ∀ c < 1 <<< d,
        (swarRoundDotBlock wBits d nCols b58Int masks pCols sumA bRow).getD c 0 =
          roundFixed (2 ^ 58)
            (∑ l ∈ range nCols, (aRows.getD (i0 + c) #[]).getD l 0 * bRow.getD l 0) := by
  have hA_nn : ∀ c < 1 <<< d, ∀ l < nCols,
      0 ≤ (aRows.getD (i0 + c) #[]).getD l 0 + b58Int :=
    fun c hc l hl ↦ by linarith [(abs_le.1 (hA_bdd c hc l hl)).1]
  have hb_nn : ∀ l < nCols, 0 ≤ bRow.getD l 0 + b58Int :=
    fun l hl ↦ by linarith [(abs_le.1 (hb_bdd l hl)).1]
  have hfit : ∀ c < 1 <<< d,
      (∑ l ∈ range nCols,
        ((aRows.getD (i0 + c) #[]).getD l 0 + b58Int).toNat *
          (bRow.getD l 0 + b58Int).toNat) < 1 <<< wBits := by
    intro c hc
    have hterm_le : ∀ l ∈ range nCols,
        ((aRows.getD (i0 + c) #[]).getD l 0 + b58Int).toNat *
          (bRow.getD l 0 + b58Int).toNat ≤ 2 ^ 118 := by
      intro l hl
      have hln : l < nCols := mem_range.1 hl
      have ha2 : ((aRows.getD (i0 + c) #[]).getD l 0 + b58Int).toNat ≤ 2 ^ 59 := by
        have h1 : (aRows.getD (i0 + c) #[]).getD l 0 + b58Int ≤ (2 ^ 59 : ℤ) := by
          have := (abs_le.1 (hA_bdd c hc l hln)).2; unfold b58Int at *; omega
        exact Int.toNat_le.2 h1
      have hb2 : (bRow.getD l 0 + b58Int).toNat ≤ 2 ^ 59 := by
        have h1 : bRow.getD l 0 + b58Int ≤ (2 ^ 59 : ℤ) := by
          have := (abs_le.1 (hb_bdd l hln)).2; unfold b58Int at *; omega
        exact Int.toNat_le.2 h1
      exact (Nat.mul_le_mul ha2 hb2).trans_eq (by decide)
    calc (∑ l ∈ range nCols, _)
        ≤ ∑ _l ∈ range nCols, 2 ^ 118 := sum_le_sum hterm_le
      _ = nCols * 2 ^ 118 := by simp
      _ ≤ 160 * 2 ^ 118 := Nat.mul_le_mul_right _ hnC
      _ < 2 ^ 128 := by decide
      _ ≤ 2 ^ wBits := Nat.pow_le_pow_right (by decide) hw
      _ = 1 <<< wBits := by simp [shiftLeft_eq_mul_pow]
  obtain ⟨hsz_raw, hraw⟩ :=
    swarRawDotBlock_spec wBits d nCols hmasks aRows i0 hp bRow hA_nn hb_nn hfit
  unfold swarRoundDotBlock
  refine ⟨Array.size_ofFn, fun c hc ↦ ?_⟩
  rw [array_ofFn_getD _ c 0 hc, hraw c hc, roundFixedK_eq_roundFixed b58Int_nonneg, b58Int_eq]

/-- Matrix multiplication identity for `swarMatMulRaw`. -/
theorem swarMatMulRaw_spec (wBits d nA nIn nB : ℕ) {biasA biasB : ℤ}
    (aRows bRows : Array (Array Int))
    (hA_nn : ∀ i, ∀ l < nIn, 0 ≤ (aRows.getD i #[]).getD l 0 + biasA)
    (hb_nn : ∀ j < nB, ∀ l < nIn, 0 ≤ (bRows.getD j #[]).getD l 0 + biasB)
    (hfit : ∀ i, ∀ j < nB,
      (∑ l ∈ range nIn,
        ((aRows.getD i #[]).getD l 0 + biasA).toNat *
          ((bRows.getD j #[]).getD l 0 + biasB).toNat) < 1 <<< wBits) :
    let M := swarMatMulRaw wBits d nA nIn nB biasA biasB aRows bRows
    M.size = nA ∧
      ∀ i < nA, (M.getD i #[]).size = nB ∧
        ∀ j < nB, (M.getD i #[]).getD j 0 =
          ∑ l ∈ range nIn, (aRows.getD i #[]).getD l 0 * (bRows.getD j #[]).getD l 0 := by
  intro M
  unfold M swarMatMulRaw
  set m := 1 <<< d
  have hm_pos : 0 < m := by dsimp [m]; rw [shiftLeft_eq_mul_pow]; positivity
  set nBlocks := (nA + m - 1) / m
  refine ⟨Array.size_ofFn, fun i hi ↦ ?_⟩
  rw [array_ofFn_getD _ i #[] hi]; dsimp only
  refine ⟨Array.size_ofFn, fun j hj ↦ ?_⟩
  rw [array_ofFn_getD _ j 0 hj]; dsimp only
  have hblk_lt : i / m < nBlocks := by
    have hmul : (i / m + 1) * m ≤ nA + m - 1 := by
      have hdm := Nat.div_mul_le_self i m
      calc (i / m + 1) * m = (i / m) * m + m := by ring
        _ ≤ i + m := Nat.add_le_add_right hdm m
        _ ≤ nA + m - 1 := by omega
    calc i / m + 1 = ((i / m + 1) * m) / m := (Nat.mul_div_cancel _ hm_pos).symm
      _ ≤ (nA + m - 1) / m := Nat.div_le_div_right hmul
  have hc_lt : i % m < m := Nat.mod_lt i hm_pos
  rw [array_ofFn_getD _ (i / m) #[] hblk_lt]; dsimp only
  rw [array_ofFn_getD _ j #[] hj]
  generalize hp_eq : packRowBlock wBits d nIn biasA aRows (i / m * m) = pr
  rcases pr with ⟨pCols, sumA⟩
  obtain ⟨_, hspec⟩ := swarRawDotBlock_spec wBits d nIn rfl aRows (i / m * m) hp_eq.symm
    (bRows.getD j #[])
    (fun c _ l hl ↦ hA_nn _ l hl)
    (fun l hl ↦ hb_nn j hj l hl)
    (fun c _ ↦ hfit _ j hj)
  rw [hspec (i % m) hc_lt]
  have hid : i / m * m + i % m = i := by
    rw [Nat.mul_comm (i / m) m]; exact Nat.div_add_mod i m
  rw [hid]

/-- Rounded `Nat`-SWAR matrix product identity for `swarMatMulRound` (`wBits ≥ 128`, `nIn ≤ 160`). -/
theorem swarMatMulRound_spec {wBits : ℕ} (hw : 128 ≤ wBits) (d N : ℕ)
    {nIn : ℕ} (hnIn : nIn ≤ 160) (nOutCols : ℕ)
    (aRows bRows : Array (Array Int))
    (hA_bdd : ∀ i, ∀ l < nIn, |(aRows.getD i #[]).getD l 0| ≤ b58Int)
    (hb_bdd : ∀ j < nOutCols, ∀ l < nIn, |(bRows.getD j #[]).getD l 0| ≤ b58Int) :
    let M := swarMatMulRound wBits d N nIn nOutCols b58Int aRows bRows
    M.size = N ∧
      ∀ i < N, (M.getD i #[]).size = nOutCols ∧
        ∀ j < nOutCols,
          |(M.getD i #[]).getD j 0| ≤ b58Int ∧
          (M.getD i #[]).getD j 0 =
            roundFixed (2 ^ 58)
              (∑ l ∈ range nIn, (aRows.getD i #[]).getD l 0 * (bRows.getD j #[]).getD l 0) := by
  intro M
  unfold M swarMatMulRound
  set m := 1 <<< d
  have hm_pos : 0 < m := by dsimp [m]; rw [shiftLeft_eq_mul_pow]; positivity
  set nBlocks := (N + m - 1) / m
  refine ⟨Array.size_ofFn, fun i hi ↦ ?_⟩
  rw [array_ofFn_getD _ i #[] hi]; dsimp only
  refine ⟨Array.size_ofFn, fun j hj ↦ ?_⟩
  rw [array_ofFn_getD _ j 0 hj]; dsimp only
  have hblk_lt : i / m < nBlocks := by
    have hmul : (i / m + 1) * m ≤ N + m - 1 := by
      have hdm := Nat.div_mul_le_self i m
      calc (i / m + 1) * m = (i / m) * m + m := by ring
        _ ≤ i + m := Nat.add_le_add_right hdm m
        _ ≤ N + m - 1 := by omega
    calc i / m + 1 = ((i / m + 1) * m) / m := (Nat.mul_div_cancel _ hm_pos).symm
      _ ≤ (N + m - 1) / m := Nat.div_le_div_right hmul
  have hc_lt : i % m < m := Nat.mod_lt i hm_pos
  rw [array_ofFn_getD _ (i / m) #[] hblk_lt]; dsimp only
  rw [array_ofFn_getD _ j #[] hj]
  generalize hp_eq : packRowBlock wBits d nIn b58Int aRows (i / m * m) = pr
  rcases pr with ⟨pCols, sumA⟩
  obtain ⟨_, hspec⟩ := swarRoundDotBlock_spec hw d hnIn rfl aRows (i / m * m) hp_eq.symm
    (bRows.getD j #[])
    (fun c _ l hl ↦ hA_bdd _ l hl)
    (fun l hl ↦ hb_bdd j hj l hl)
  have hid : i / m * m + i % m = i := by
    rw [Nat.mul_comm (i / m) m]; exact Nat.div_add_mod i m
  rw [hspec (i % m) hc_lt, hid]
  refine ⟨?_, rfl⟩
  rw [b58Int_eq]
  exact abs_roundFixed_le (by norm_num) _

/-- Upper-triangular equivalence between `fastDyadicModeUpper` and `dyadicMode (2 ^ 58) N`:
for `i < N` and `j < N - i` (with `cCols` zero on `l ≥ nRCols`), `(fastDyadicModeUpper ...)[i][j]`
equals `dyadicMode (2 ^ 58) N ... i j`. -/
theorem fastDyadicModeUpper_eq_dyadicMode (d N : ℕ) {nRCols : ℕ} (hnR : nRCols ≤ 160)
    (lRows cCols rRows : Array (Array Int))
    (hL_bdd : ∀ i, ∀ p < 160, |(lRows.getD i #[]).getD p 0| ≤ b58Int)
    (hC_bdd : ∀ l < 160, ∀ p < 160, |(cCols.getD l #[]).getD p 0| ≤ b58Int)
    (hC_zero : ∀ l, nRCols ≤ l → l < 160 → ∀ p < 160, (cCols.getD l #[]).getD p 0 = 0)
    (hR_bdd : ∀ j, ∀ l < nRCols, |(rRows.getD j #[]).getD l 0| ≤ b58Int) :
    let out := fastDyadicModeUpper d N nRCols lRows cCols rRows
    out.size = N ∧
      ∀ i < N, (out.getD i #[]).size = N - i ∧
        ∀ j < N - i,
          (out.getD i #[]).getD j 0 =
            dyadicMode (2 ^ 58) N
              (fun i' p ↦ (lRows.getD i' #[]).getD p 0)
              (fun p l ↦ (cCols.getD l #[]).getD p 0)
              (fun j' l ↦ (rRows.getD j' #[]).getD l 0) i j := by
  intro out
  unfold out fastDyadicModeUpper
  set temp := swarMatMulRound 128 d N 160 160 b58Int lRows cCols
  obtain ⟨ht_sz, ht_spec⟩ := swarMatMulRound_spec (le_refl 128) d N (le_refl 160) 160
    lRows cCols hL_bdd hC_bdd
  have ht_bdd : ∀ i', ∀ l < nRCols, |(temp.getD i' #[]).getD l 0| ≤ b58Int := by
    intro i' l hl
    by_cases hi' : i' < N
    · exact ((ht_spec i' hi').2 l (lt_of_lt_of_le hl hnR)).1
    · have hge : temp.size ≤ i' := by rw [ht_sz]; exact not_lt.1 hi'
      simp [Array.getD, not_lt.2 hge, b58Int_nonneg]
  set m := 1 <<< d
  have hm_pos : 0 < m := by dsimp [m]; rw [shiftLeft_eq_mul_pow]; positivity
  set nBlocks := (N + m - 1) / m
  refine ⟨Array.size_ofFn, fun i hi ↦ ?_⟩
  rw [array_ofFn_getD _ i #[] hi]; dsimp only
  refine ⟨Array.size_ofFn, fun j hj ↦ ?_⟩
  rw [array_ofFn_getD _ j 0 hj]; dsimp only
  have hblk_lt : i / m < nBlocks := by
    have hmul : (i / m + 1) * m ≤ N + m - 1 := by
      have hdm := Nat.div_mul_le_self i m
      calc (i / m + 1) * m = (i / m) * m + m := by ring
        _ ≤ i + m := Nat.add_le_add_right hdm m
        _ ≤ N + m - 1 := by omega
    calc i / m + 1 = ((i / m + 1) * m) / m := (Nat.mul_div_cancel _ hm_pos).symm
      _ ≤ (N + m - 1) / m := Nat.div_le_div_right hmul
  have hc_lt : i % m < m := Nat.mod_lt i hm_pos
  rw [array_ofFn_getD _ (i / m) #[] hblk_lt]; dsimp only
  have hi0_le : i / m * m ≤ i := Nat.div_mul_le_self i m
  have hj_max : j < N - min N (i / m * m) := by omega
  rw [array_ofFn_getD _ j #[] hj_max]
  generalize hp_eq : packRowBlock 128 d nRCols b58Int temp (i / m * m) = pr
  rcases pr with ⟨pCols, sumA⟩
  obtain ⟨_, hdot⟩ := swarRoundDotBlock_spec (le_refl 128) d hnR rfl temp (i / m * m)
    hp_eq.symm (rRows.getD j #[])
    (fun c _ l hl ↦ ht_bdd _ l hl)
    (fun l hl ↦ hR_bdd j l hl)
  have hid : i / m * m + i % m = i := by
    rw [Nat.mul_comm (i / m) m]; exact Nat.div_add_mod i m
  rw [hdot (i % m) hc_lt, hid]
  unfold dyadicMode
  rw [ite_eq_left (by omega : i + j < N)]
  congr 1
  -- Show `∑_{l < nRCols} temp[i][l] * rRows[j][l] = ∑_{l < 160} roundFixed ... * rRows[j][l]`
  have htemp_zero : ∀ l, nRCols ≤ l → l < 160 →
      roundFixed (2 ^ 58)
        (∑ p ∈ range 160, (lRows.getD i #[]).getD p 0 * (cCols.getD l #[]).getD p 0) = 0 := by
    intro l hge hlt
    have h0 : (∑ p ∈ range 160, (lRows.getD i #[]).getD p 0 * (cCols.getD l #[]).getD p 0) = 0 :=
      sum_eq_zero fun p hp ↦ by rw [hC_zero l hge hlt p (mem_range.1 hp), mul_zero]
    rw [h0]
    unfold roundFixed clampInt
    decide
  rw [← sum_subset (range_subset_range.2 hnR)]
  · refine sum_congr rfl fun l hl ↦ ?_
    have hl160 : l < 160 := lt_of_lt_of_le (mem_range.1 hl) hnR
    rw [((ht_spec i hi).2 l hl160).2]
  · intro l hl160 hlnot
    rw [mem_range] at hl160 hlnot
    rw [htemp_zero l (not_lt.1 hlnot) hl160, zero_mul]

/-! ### 4. Banded SWAR dot product & exact unrounded tail projection soundness -/

private lemma buildPref_spec (nCols : ℕ) (row : Array Int) :
    ∀ (k : ℕ), k ≤ nCols →
      ∀ (cur : Int) (acc : Array Int),
        cur = ∑ l ∈ range (nCols - k), row.getD l 0 →
        acc.size = nCols - k + 1 →
        (∀ j ≤ nCols - k, acc.getD j 0 = ∑ l ∈ range j, row.getD l 0) →
        (packRowBlockWithPrefix.buildPref nCols row k cur acc).size = nCols + 1 ∧
          ∀ j ≤ nCols,
            (packRowBlockWithPrefix.buildPref nCols row k cur acc).getD j 0 =
              ∑ l ∈ range j, row.getD l 0
  | 0, _, cur, acc, _, hsz, hacc => by
    unfold packRowBlockWithPrefix.buildPref
    rw [Nat.sub_zero] at hsz hacc
    exact ⟨hsz, hacc⟩
  | k' + 1, hk, cur, acc, hcur, hsz, hacc => by
    unfold packRowBlockWithPrefix.buildPref
    set m := nCols - (k' + 1)
    have hsub : nCols - k' = m + 1 := by dsimp [m]; omega
    have hcur' : cur + row.getD m 0 = ∑ l ∈ range (nCols - k'), row.getD l 0 := by
      rw [hsub, sum_range_succ, hcur]
    have hsz' : (acc.push (cur + row.getD m 0)).size = nCols - k' + 1 := by
      rw [Array.size_push, hsz, hsub]
    have hacc' : ∀ j ≤ nCols - k',
        (acc.push (cur + row.getD m 0)).getD j 0 = ∑ l ∈ range j, row.getD l 0 := by
      intro j hj
      rw [hsub] at hj
      rcases Nat.le_iff_lt_or_eq.1 hj with hlt | rfl
      · have hm_lt : j < acc.size := by rw [hsz]; exact hlt
        rw [array_push_getD_lt_wide acc _ 0 hm_lt]
        exact hacc j (Nat.le_of_lt_succ hlt)
      · have heq_sz : acc.size = m + 1 := hsz
        rw [array_push_getD_eq_wide acc _ 0 heq_sz, hcur, sum_range_succ]
    exact buildPref_spec nCols row k' (Nat.le_of_succ_le hk) _ _ hcur' hsz' hacc'

lemma packRowBlockWithPrefix_spec (wBits d nCols : ℕ) (biasA : ℤ)
    (aRows : Array (Array Int)) (i0 : ℕ) :
    let pr := packRowBlockWithPrefix wBits d nCols biasA aRows i0
    pr.1 = (packRowBlock wBits d nCols biasA aRows i0).1 ∧
      pr.2.size = 1 <<< d ∧
      ∀ c < 1 <<< d,
        (pr.2.getD c #[]).size = nCols + 1 ∧
          ∀ k ≤ nCols,
            (pr.2.getD c #[]).getD k 0 =
              ∑ l ∈ range k, (aRows.getD (i0 + c) #[]).getD l 0 := by
  intro pr
  unfold pr packRowBlockWithPrefix packRowBlock
  refine ⟨rfl, Array.size_ofFn, fun c hc ↦ ?_⟩
  rw [array_ofFn_getD _ c #[] hc]
  dsimp only
  exact buildPref_spec nCols (aRows.getD (i0 + c) #[]) nCols le_rfl 0 (#[(0 : Int)])
    (by simp) (by simp) (fun j hj ↦ by
      have hj0 : j = 0 := by omega
      subst hj0; simp)

/-- Soundness of `swarRoundBandBlock` over column slice `[colOff, colOff + bandLen)`. -/
theorem swarRoundBandBlock_spec {wBits : ℕ} (hw : 128 ≤ wBits) (d nCols bandLen colOff : ℕ)
    (hband : bandLen ≤ 160) (hslice : colOff + bandLen ≤ nCols)
    {masks : Array ℕ} (hmasks : masks = buildTreeMasks wBits d)
    (aRows : Array (Array Int)) (i0 : ℕ)
    {pCols : Array ℕ} {prefs : Array (Array Int)}
    (hp : (pCols, prefs) = packRowBlockWithPrefix wBits d nCols b58Int aRows i0)
    (bRow : Array Int)
    (hA_bdd : ∀ c < 1 <<< d, ∀ l < nCols, |(aRows.getD (i0 + c) #[]).getD l 0| ≤ b58Int)
    (hb_bdd : ∀ l < bandLen, |bRow.getD l 0| ≤ b58Int) :
    let out := swarRoundBandBlock wBits d bandLen b58Int masks pCols prefs bRow colOff
    out.size = 1 <<< d ∧
      ∀ c < 1 <<< d,
        out.getD c 0 =
          roundFixed (2 ^ 58)
            (∑ l ∈ range bandLen,
              (aRows.getD (i0 + c) #[]).getD (colOff + l) 0 * bRow.getD l 0) := by
  intro out
  have hpr := packRowBlockWithPrefix_spec wBits d nCols b58Int aRows i0
  rw [← hp] at hpr
  obtain ⟨hp1, _, hprefs⟩ := hpr
  -- Build shifted `aShift` with `aShift[r][l] = aRows[r][colOff + l]`
  let aShift : Array (Array Int) :=
    Array.ofFn fun (rIdx : Fin (i0 + (1 <<< d))) ↦
      Array.ofFn fun (lIdx : Fin bandLen) ↦
        (aRows.getD rIdx.val #[]).getD (colOff + lIdx.val) 0
  have haShift_get : ∀ c < 1 <<< d, ∀ l < bandLen,
      (aShift.getD (i0 + c) #[]).getD l 0 = (aRows.getD (i0 + c) #[]).getD (colOff + l) 0 := by
    intro c hc l hl
    dsimp only [aShift]
    rw [array_ofFn_getD _ (i0 + c) #[] (Nat.add_lt_add_left hc i0),
      array_ofFn_getD _ l 0 hl]
  generalize hpS : packRowBlock wBits d bandLen b58Int aShift i0 = prS
  rcases prS with ⟨pColsS, sumAS⟩
  obtain ⟨_, hdot⟩ := swarRoundDotBlock_spec hw d hband hmasks aShift i0 hpS.symm bRow
    (fun c hc l hl ↦ by rw [haShift_get c hc l hl]; exact hA_bdd c hc _ (by omega))
    hb_bdd
  unfold out swarRoundBandBlock
  refine ⟨Array.size_ofFn, fun c hc ↦ ?_⟩
  rw [array_ofFn_getD _ c 0 hc]; dsimp only
  -- Show `acc` and `sA` match `swarRoundDotBlock` on `aShift`
  have hpCols_eq : ∀ l < bandLen, pCols.getD (colOff + l) 0 = pColsS.getD l 0 := by
    intro l hl
    dsimp only at hp1
    unfold packRowBlock at hp1 hpS
    simp only [Prod.mk.injEq] at hpS
    rw [hp1, ← hpS.1,
      array_ofFn_getD _ (colOff + l) 0 (by omega),
      array_ofFn_getD _ l 0 hl]
    dsimp only
    have hpack_congr : ∀ (d' b' : ℕ) (f g : ℕ → ℕ),
        (∀ x < 1 <<< d', f (b' + x) = g (b' + x)) →
        packTree wBits d' b' f = packTree wBits d' b' g := by
      intro d'; induction d' with
      | zero =>
        intro b' f g hfg
        simp only [packTree]
        simpa using hfg 0 (by simp [shiftLeft_eq_mul_pow])
      | succ d' ih =>
        intro b' f g hfg
        have h2 : 1 <<< (d' + 1) = (1 <<< d') + (1 <<< d') := by
          simp only [shiftLeft_eq_mul_pow, pow_succ]; omega
        simp only [packTree]
        rw [ih b' f g (fun x hx ↦ hfg x (by rw [h2]; omega)),
          ih (b' + (1 <<< d')) f g (fun x hx ↦ by
            rw [Nat.add_assoc]; exact hfg ((1 <<< d') + x) (by rw [h2]; omega))]
    exact hpack_congr d 0 _ _ fun c' hc' ↦ by
      simp only [zero_add]
      rw [haShift_get c' hc' l hl]
  have hacc_eq :
      (sumNat bandLen fun l ↦
        let bShift := (bRow.getD l 0 + b58Int).toNat
        if bShift == 0 then 0 else pCols.getD (colOff + l) 0 * bShift) =
      (sumNat bandLen fun l ↦
        let bShift := (bRow.getD l 0 + b58Int).toNat
        if bShift == 0 then 0 else pColsS.getD l 0 * bShift) := by
    have hcongr : ∀ (n : ℕ) (f g : ℕ → ℕ), (∀ l < n, f l = g l) → sumNat n f = sumNat n g := by
      intro n; induction n with
      | zero => intros; rfl
      | succ m ih =>
        intro f g hfg
        simp only [sumNat, ih f g (fun l hl ↦ hfg l (Nat.lt_succ_of_lt hl)),
          hfg m (Nat.lt_succ_self m)]
    exact hcongr bandLen _ _ fun l hl ↦ by dsimp only; rw [hpCols_eq l hl]
  have hsA_eq :
      (prefs.getD c #[]).getD (colOff + bandLen) 0 - (prefs.getD c #[]).getD colOff 0 =
        sumAS.getD c 0 := by
    dsimp only at hprefs
    have hpc := (hprefs c hc).2
    rw [hpc (colOff + bandLen) hslice, hpc colOff (by omega)]
    unfold packRowBlock at hpS
    simp only [Prod.mk.injEq] at hpS
    rw [← hpS.2, array_ofFn_getD _ c 0 hc]
    dsimp only
    rw [sumInt_eq_finset_sum, sum_range_add, add_sub_cancel_left]
    exact sum_congr rfl fun l hl ↦ (haShift_get c hc l (mem_range.1 hl)).symm
  have hd_c := hdot c hc
  unfold swarRoundDotBlock swarRawDotBlock at hd_c
  rw [array_ofFn_getD _ c 0 hc, array_ofFn_getD _ c 0 hc] at hd_c
  dsimp only at hd_c
  rw [hacc_eq, hsA_eq, hd_c]
  congr 1
  exact sum_congr rfl fun l hl ↦ by rw [haShift_get c hc l (mem_range.1 hl)]

private lemma rawCellCols_spec (n1B n2B : ℕ) (arr : Array Int) (idxM l p : ℕ)
    (hl : l < 160) (hp : p < 160) :
    ((rawCellCols n1B n2B arr idxM).getD l #[]).getD p 0 =
      if p < n1B ∧ l < n2B then getWideCoeff (n1B * n2B) arr idxM (n2B * p + l) else 0 := by
  unfold rawCellCols
  rw [array_ofFn_getD _ l #[] hl, array_ofFn_getD _ p 0 hp]
  by_cases h : p < n1B ∧ l < n2B <;> simp [h]

private lemma truncated_sq_credit_le {v err : ℤ} {S X : ℝ} (hS : 0 < S)
    (herr : |(v : ℝ) - S * X| ≤ (err : ℝ)) :
    ((if 0 < (Int.ofNat v.natAbs - err) then
        (Int.ofNat v.natAbs - err) * (Int.ofNat v.natAbs - err) else 0 : ℤ) : ℝ) / (S ^ 2) ≤
      X ^ 2 := by
  have hcast_abs : ((Int.ofNat v.natAbs : ℤ) : ℝ) = |(v : ℝ)| := by
    rw [Int.ofNat_eq_natCast, Int.natCast_natAbs, Int.cast_abs]
  split_ifs with hpos
  · have hmagR : (0 : ℝ) < |(v : ℝ)| - (err : ℝ) := by
      have h1 : (0 : ℝ) < ((Int.ofNat v.natAbs - err : ℤ) : ℝ) := Int.cast_pos.2 hpos
      simpa only [Int.cast_sub, hcast_abs] using h1
    have hle_SX : |(v : ℝ)| - (err : ℝ) ≤ S * |X| := by
      have htri : |(v : ℝ)| - |S * X| ≤ |(v : ℝ) - S * X| := abs_sub_abs_le_abs_sub _ _
      rw [abs_mul, abs_of_pos hS] at htri
      linarith
    have hsq_le : (|(v : ℝ)| - (err : ℝ)) ^ 2 ≤ (S * |X|) ^ 2 :=
      pow_le_pow_left₀ hmagR.le hle_SX 2
    rw [mul_pow, sq_abs] at hsq_le
    rw [div_le_iff₀ (sq_pos_of_pos hS)]
    have hnum : (((Int.ofNat v.natAbs - err) * (Int.ofNat v.natAbs - err) : ℤ) : ℝ) =
        (|(v : ℝ)| - (err : ℝ)) ^ 2 := by
      push_cast; rw [hcast_abs]; ring
    rw [hnum, mul_comm (X ^ 2) (S ^ 2)]
    exact hsq_le
  · rw [Int.cast_zero, zero_div]; exact sq_nonneg X

/-- Bilinear `160 × 160` integer contraction error bound:
`|(∑_{l < 160} (∑_{p < 160} lA_p * C_{p, l}) * lB_l) - 2^204 * exactMode| ≤ 160 * (2 * B + 160) * 2^88`. -/
private lemma quartic_bilinear_mode_err_le
    {u1 : Array ℕ} (hu1 : dyadEdges256OK u1 = true)
    (cre33 : Array Int) {idxM aOrd bOrd i k : ℕ}
    (hik : i + k < 376)
    (hcre_bdd : ∀ cell < 25600, |getWideCoeff 25600 cre33 idxM cell| ≤ (2 ^ 88 : ℤ))
    {rowA rowB : Array Int}
    (hA_err : ∀ p < 160,
      |((rowA.getD p 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) - normLagBin (21 / 25) u1 aOrd i p| ≤
        1 / ((2 : ℝ) ^ 58))
    (hB_err : ∀ l < 160,
      |((rowB.getD l 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) - normLagBin (21 / 25) u1 bOrd k l| ≤
        1 / ((2 : ℝ) ^ 58)) :
    let v : ℤ := ∑ l ∈ range 160,
      (∑ p ∈ range 160,
        rowA.getD p 0 * getWideCoeff 25600 cre33 idxM (160 * p + l)) * rowB.getD l 0
    let em := exactMode 376 (normLagBin (21 / 25) u1 aOrd)
      (cellSliceReal 64 160 160 cre33 idxM) (normLagBin (21 / 25) u1 bOrd) i k
    |(v : ℝ) - ((2 : ℝ) ^ 204) * em| ≤
      ((160 * (2 * b58Int + 160) * ((2 : ℤ) ^ 88) : ℤ) : ℝ) := by
  intro v em
  let B : ℝ := (2 : ℝ) ^ 58
  let D : ℝ := (2 : ℝ) ^ 88
  have hB_pos : 0 < B := by dsimp [B]; positivity
  let L : ℕ → ℝ := fun p ↦ B * normLagBin (21 / 25) u1 aOrd i p
  let R : ℕ → ℝ := fun l ↦ B * normLagBin (21 / 25) u1 bOrd k l
  let Lh : ℕ → ℝ := fun p ↦ ((rowA.getD p 0 : ℤ) : ℝ)
  let Rh : ℕ → ℝ := fun l ↦ ((rowB.getD l 0 : ℤ) : ℝ)
  let C : ℕ → ℕ → ℝ := fun p l ↦ ((getWideCoeff 25600 cre33 idxM (160 * p + l) : ℤ) : ℝ)
  have hL_diff : ∀ p < 160, |Lh p - L p| ≤ 1 := fun p hp ↦ by
    have h1 := hA_err p hp
    have hrew : Lh p / ((2 : ℝ) ^ 58) - normLagBin (21 / 25) u1 aOrd i p =
        (Lh p - L p) / B := by dsimp [L, B]; ring
    rw [hrew, abs_div, abs_of_pos hB_pos, div_le_div_iff_of_pos_right hB_pos] at h1
    exact h1
  have hR_diff : ∀ l < 160, |Rh l - R l| ≤ 1 := fun l hl ↦ by
    have h1 := hB_err l hl
    have hrew : Rh l / ((2 : ℝ) ^ 58) - normLagBin (21 / 25) u1 bOrd k l =
        (Rh l - R l) / B := by dsimp [R, B]; ring
    rw [hrew, abs_div, abs_of_pos hB_pos, div_le_div_iff_of_pos_right hB_pos] at h1
    exact h1
  have hL_sum : ∑ p ∈ range 160, |L p| ≤ B := by
    have h1 := sum_abs_normLagBin_le_one (by norm_num : (0 : ℝ) < 21 / 25) hu1 aOrd i 160
    calc ∑ p ∈ range 160, |L p|
        = B * ∑ p ∈ range 160, |normLagBin (21 / 25) u1 aOrd i p| := by
          rw [mul_sum]; exact sum_congr rfl fun p _ ↦ by dsimp [L]; rw [abs_mul, abs_of_pos hB_pos]
      _ ≤ B * 1 := mul_le_mul_of_nonneg_left h1 hB_pos.le
      _ = B := mul_one B
  have hR_sum : ∑ l ∈ range 160, |R l| ≤ B := by
    have h1 := sum_abs_normLagBin_le_one (by norm_num : (0 : ℝ) < 21 / 25) hu1 bOrd k 160
    calc ∑ l ∈ range 160, |R l|
        = B * ∑ l ∈ range 160, |normLagBin (21 / 25) u1 bOrd k l| := by
          rw [mul_sum]; exact sum_congr rfl fun l _ ↦ by dsimp [R]; rw [abs_mul, abs_of_pos hB_pos]
      _ ≤ B * 1 := mul_le_mul_of_nonneg_left h1 hB_pos.le
      _ = B := mul_one B
  have hC_le : ∀ p < 160, ∀ l < 160, |C p l| ≤ D := fun p hp l hl ↦ by
    have hc := hcre_bdd (160 * p + l) (by omega)
    dsimp [C, D]; exact_mod_cast hc
  have hem_eq : ((2 : ℝ) ^ 204) * em =
      ∑ l ∈ range 160, ∑ p ∈ range 160, L p * C p l * R l := by
    dsimp only [em, exactMode]
    rw [ite_eq_left hik, mul_sum]
    refine sum_congr rfl fun l hl ↦ ?_
    have hl160 : l < 160 := mem_range.1 hl
    rw [sum_mul, mul_sum]
    refine sum_congr rfl fun p hp ↦ ?_
    have hp160 : p < 160 := mem_range.1 hp
    dsimp only [cellSliceReal, L, R, C, B]
    rw [ite_eq_left ⟨hp160, hl160⟩]
    have hpow : (2 : ℝ) ^ 204 = ((2 : ℝ) ^ 58) * ((2 : ℝ) ^ 58) * ((2 : ℝ) ^ (24 + 64)) := by
      norm_num
    rw [hpow]; ring
  have hv_eq : (v : ℝ) = ∑ l ∈ range 160, ∑ p ∈ range 160, Lh p * C p l * Rh l := by
    dsimp only [v, Lh, Rh, C]
    push_cast
    refine sum_congr rfl fun l _ ↦ ?_
    rw [sum_mul]
  rw [hv_eq, hem_eq, ← sum_sub_distrib]
  calc |∑ l ∈ range 160, (∑ p ∈ range 160, Lh p * C p l * Rh l -
          ∑ p ∈ range 160, L p * C p l * R l)|
      ≤ ∑ l ∈ range 160, |∑ p ∈ range 160, (Lh p * C p l * Rh l - L p * C p l * R l)| := by
        refine (abs_sum_le_sum_abs _ _).trans (le_of_eq (sum_congr rfl fun l _ ↦ ?_))
        rw [← sum_sub_distrib]
    _ ≤ ∑ l ∈ range 160, ∑ p ∈ range 160, |Lh p * C p l * Rh l - L p * C p l * R l| :=
        sum_le_sum fun l _ ↦ abs_sum_le_sum_abs _ _
    _ ≤ ∑ l ∈ range 160, ∑ p ∈ range 160,
          D * (|R l| + |L p| + 1) := by
        refine sum_le_sum fun l hl ↦ sum_le_sum fun p hp ↦ ?_
        have hl160 := mem_range.1 hl
        have hp160 := mem_range.1 hp
        have hid : Lh p * C p l * Rh l - L p * C p l * R l =
            C p l * ((Lh p - L p) * R l + L p * (Rh l - R l) + (Lh p - L p) * (Rh l - R l)) := by
          ring
        rw [hid, abs_mul]
        refine mul_le_mul (hC_le p hp160 l hl160) ?_ (abs_nonneg _) (by dsimp [D]; positivity)
        have t1 : |(Lh p - L p) * R l| ≤ |R l| := by
          rw [abs_mul]; exact (mul_le_mul_of_nonneg_right (hL_diff p hp160) (abs_nonneg _)).trans_eq
            (one_mul _)
        have t2 : |L p * (Rh l - R l)| ≤ |L p| := by
          rw [abs_mul]; exact (mul_le_mul_of_nonneg_left (hR_diff l hl160) (abs_nonneg _)).trans_eq
            (mul_one _)
        have t3 : |(Lh p - L p) * (Rh l - R l)| ≤ 1 := by
          rw [abs_mul]; exact (mul_le_mul (hL_diff p hp160) (hR_diff l hl160)
            (abs_nonneg _) zero_le_one).trans_eq (one_mul 1)
        calc |(Lh p - L p) * R l + L p * (Rh l - R l) + (Lh p - L p) * (Rh l - R l)|
            ≤ |(Lh p - L p) * R l + L p * (Rh l - R l)| + |(Lh p - L p) * (Rh l - R l)| :=
              abs_add_le _ _
          _ ≤ |(Lh p - L p) * R l| + |L p * (Rh l - R l)| + |(Lh p - L p) * (Rh l - R l)| :=
              add_le_add (abs_add_le _ _) le_rfl
          _ ≤ |R l| + |L p| + 1 := by linarith
    _ = D * (160 * (∑ l ∈ range 160, |R l|) + 160 * (∑ p ∈ range 160, |L p|) + 160 * 160) := by
        simp_rw [← mul_sum]
        congr 1
        simp only [sum_add_distrib, sum_const, card_range, nsmul_eq_mul]
        rw [← mul_sum]
        ring
    _ ≤ D * (160 * B + 160 * B + 160 * 160) := by
        refine mul_le_mul_of_nonneg_left ?_ (by dsimp [D]; positivity)
        linarith [hR_sum, hL_sum]
    _ = ((160 * (2 * b58Int + 160) * ((2 : ℤ) ^ 88) : ℤ) : ℝ) := by
        dsimp [D, B]; rw [b58Int_eq]; push_cast; ring

private lemma list_sum_div (L : List ℝ) (d : ℝ) :
    L.sum / d = (L.map (· / d)).sum := by
  induction L with
  | nil => simp
  | cons x xs ih => simp [List.sum_cons, add_div, ih]

private def quarticProjModes : List ℤ := [-4, -3, -2, -1, 0, 2, 3, 4, 5, 6]

@[irreducible] private def quarticProjModeSet (m : ℤ) : Finset (ℕ × ℕ × ℕ) :=
  let idxM := (m + 15).toNat
  let aOrd := m.natAbs
  let bOrd := (1 - m).natAbs
  let nCut := (751 - aOrd - bOrd) / 2 + 1
  ((range nCut ×ˢ range nCut).filter fun ik ↦ ik.2 < nCut - ik.1).image
    fun ik ↦ (idxM, ik.1, ik.2)

private lemma quarticProjModeSet_def (m : ℤ) :
    quarticProjModeSet m =
      let idxM := (m + 15).toNat
      let aOrd := m.natAbs
      let bOrd := (1 - m).natAbs
      let nCut := (751 - aOrd - bOrd) / 2 + 1
      ((range nCut ×ˢ range nCut).filter fun ik ↦ ik.2 < nCut - ik.1).image
        fun ik ↦ (idxM, ik.1, ik.2) := by
  unfold quarticProjModeSet; rfl

@[irreducible] private def quarticModeCredit
    (lag7 : Array (Array (Array Int))) (cre33 : Array Int) (m : ℤ) : ℤ :=
  let d88 : ℤ := (2 : ℤ) ^ 88
  let err : ℤ := 160 * (2 * b58Int + 160) * d88
  let idxM := (m + 15).toNat
  let aOrd := m.natAbs
  let bOrd := (1 - m).natAbs
  let nCut := (751 - aOrd - bOrd) / 2 + 1
  let cCols := rawCellCols 160 160 cre33 idxM
  let lA := lag7.getD aOrd #[]
  let lB := lag7.getD bOrd #[]
  let t1 := swarMatMulRaw 192 7 nCut 160 160 b58Int d88 lA cCols
  let biasT1 : ℤ := 160 * b58Int * d88
  let vMat := swarMatMulRaw 256 7 nCut 160 nCut biasT1 b58Int t1 lB
  sumInt nCut fun i ↦
    let vRow := vMat.getD i #[]
    sumInt (nCut - i) fun k ↦
      let mag := Int.ofNat (vRow.getD k 0).natAbs - err
      if 0 < mag then mag * mag else 0

private lemma quarticTailCredit_eq_sum (lag7 : Array (Array (Array Int))) (cre33 : Array Int) :
    quarticTailCredit lag7 cre33 =
      (quarticProjModes.map (quarticModeCredit lag7 cre33)).sum := by
  unfold quarticTailCredit quarticModeCredit
  have haux : ∀ (L : List ℤ) (init : ℤ),
      L.foldl (fun acc m ↦
        let d88 : ℤ := (2 : ℤ) ^ 88
        let err : ℤ := 160 * (2 * b58Int + 160) * d88
        let idxM := (m + 15).toNat
        let aOrd := m.natAbs
        let bOrd := (1 - m).natAbs
        let nCut := (751 - aOrd - bOrd) / 2 + 1
        let cCols := rawCellCols 160 160 cre33 idxM
        let lA := lag7.getD aOrd #[]
        let lB := lag7.getD bOrd #[]
        let t1 := swarMatMulRaw 192 7 nCut 160 160 b58Int d88 lA cCols
        let biasT1 : ℤ := 160 * b58Int * d88
        let vMat := swarMatMulRaw 256 7 nCut 160 nCut biasT1 b58Int t1 lB
        acc + sumInt nCut fun i ↦
          let vRow := vMat.getD i #[]
          sumInt (nCut - i) fun k ↦
            let mag := Int.ofNat (vRow.getD k 0).natAbs - err
            if 0 < mag then mag * mag else 0) init =
      init + (L.map (fun m ↦
        let d88 : ℤ := (2 : ℤ) ^ 88
        let err : ℤ := 160 * (2 * b58Int + 160) * d88
        let idxM := (m + 15).toNat
        let aOrd := m.natAbs
        let bOrd := (1 - m).natAbs
        let nCut := (751 - aOrd - bOrd) / 2 + 1
        let cCols := rawCellCols 160 160 cre33 idxM
        let lA := lag7.getD aOrd #[]
        let lB := lag7.getD bOrd #[]
        let t1 := swarMatMulRaw 192 7 nCut 160 160 b58Int d88 lA cCols
        let biasT1 : ℤ := 160 * b58Int * d88
        let vMat := swarMatMulRaw 256 7 nCut 160 nCut biasT1 b58Int t1 lB
        sumInt nCut fun i ↦
          let vRow := vMat.getD i #[]
          sumInt (nCut - i) fun k ↦
            let mag := Int.ofNat (vRow.getD k 0).natAbs - err
            if 0 < mag then mag * mag else 0)).sum := by
    intro L; induction L with
    | nil => intro init; simp
    | cons x xs ih =>
      intro init; simp only [List.foldl_cons, List.map_cons, List.sum_cons, ih]; ring
  exact (haux quarticProjModes 0).trans (zero_add _)

private lemma quarticProjModes_bounds :
    ∀ m ∈ quarticProjModes,
      (m + 15).toNat < 33 ∧ (m + 15).toNat ≠ 16 ∧
        m.natAbs < 7 ∧ (1 - m).natAbs < 7 ∧
        (((m + 15).toNat : ℤ) - 15) = m ∧
        (751 - m.natAbs - (1 - m).natAbs) / 2 + 1 ≤ 376 ∧
        m.natAbs + (1 - m).natAbs ≤ 751 := by
  intro m hm
  simp only [quarticProjModes, List.mem_cons, List.not_mem_nil, or_false] at hm
  rcases hm with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> decide

private lemma quarticModeCredit_le
    {u1 : Array ℕ} (hu1 : dyadEdges256OK u1 = true)
    {cre33 : Array Int}
    (hcre_bdd : ∀ k < 33, ∀ cell < 25600, |getWideCoeff 25600 cre33 k cell| ≤ (2 ^ 88 : ℤ))
    {lag7 : Array (Array (Array Int))}
    (hlag_sz : ∀ a < 7, (lag7.getD a #[]).size = 376)
    (hlag_a : ∀ a < 7, ∀ n < 376, ∀ b < 160,
      |(((lag7.getD a #[]).getD n #[]).getD b 0 : ℤ)| ≤ b58Int ∧
      |((((lag7.getD a #[]).getD n #[]).getD b 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) -
        normLagBin (21 / 25) u1 a n b| ≤ 1 / ((2 : ℝ) ^ 58))
    {m : ℤ} (hm : m ∈ quarticProjModes) :
    ((quarticModeCredit lag7 cre33 m : ℤ) : ℝ) / ((2 : ℝ) ^ 408) ≤
      ∑ t ∈ quarticProjModeSet m,
        (exactMode 376 (normLagBin (21 / 25) u1 ((t.1 : ℤ) - 15).natAbs)
            (cellSliceReal 64 160 160 cre33 t.1)
            (normLagBin (21 / 25) u1 (1 - ((t.1 : ℤ) - 15)).natAbs) t.2.1 t.2.2 ^ 2 +
          exactMode 376 (normLagBin (21 / 25) u1 ((t.1 : ℤ) - 15).natAbs)
            (cellSliceReal 64 160 160 (#[] : Array Int) t.1)
            (normLagBin (21 / 25) u1 (1 - ((t.1 : ℤ) - 15)).natAbs) t.2.1 t.2.2 ^ 2) := by
  obtain ⟨hidx_lt, _, ha_lt, hb_lt, hm_id, hnCut_le, _⟩ := quarticProjModes_bounds m hm
  generalize hidxM_def : (m + 15).toNat = idxM
  generalize haOrd_def : m.natAbs = aOrd
  generalize hbOrd_def : (1 - m).natAbs = bOrd
  generalize hnCut_def : (751 - aOrd - bOrd) / 2 + 1 = nCut
  rw [hidxM_def] at hidx_lt hm_id
  rw [haOrd_def] at ha_lt hnCut_le
  rw [hbOrd_def] at hb_lt hnCut_le
  rw [hnCut_def] at hnCut_le
  let d88 : ℤ := (2 : ℤ) ^ 88
  generalize hcCols_def : rawCellCols 160 160 cre33 idxM = cCols
  generalize hlA_def : lag7.getD aOrd #[] = lA
  generalize hlB_def : lag7.getD bOrd #[] = lB
  have hlA_bdd : ∀ i, ∀ p < 160, |(lA.getD i #[]).getD p 0| ≤ b58Int := by
    intro i p hp
    rw [← hlA_def]
    by_cases hi : i < 376
    · exact (hlag_a aOrd ha_lt i hi p hp).1
    · have hge : (lag7.getD aOrd #[]).size ≤ i := by rw [hlag_sz aOrd ha_lt]; exact not_lt.1 hi
      have h0 : (lag7.getD aOrd #[]).getD i #[] = #[] := by
        dsimp only [Array.getD]; rw [dite_eq_right (not_lt.2 hge)]
      rw [h0]; simp [b58Int_nonneg]
  have hlB_bdd : ∀ k, ∀ l < 160, |(lB.getD k #[]).getD l 0| ≤ b58Int := by
    intro k l hl
    rw [← hlB_def]
    by_cases hk : k < 376
    · exact (hlag_a bOrd hb_lt k hk l hl).1
    · have hge : (lag7.getD bOrd #[]).size ≤ k := by rw [hlag_sz bOrd hb_lt]; exact not_lt.1 hk
      have h0 : (lag7.getD bOrd #[]).getD k #[] = #[] := by
        dsimp only [Array.getD]; rw [dite_eq_right (not_lt.2 hge)]
      rw [h0]; simp [b58Int_nonneg]
  have hcCols_bdd : ∀ l < 160, ∀ p < 160, |(cCols.getD l #[]).getD p 0| ≤ d88 := by
    intro l hl p hp
    rw [← hcCols_def, rawCellCols_spec 160 160 cre33 idxM l p hl hp, ite_eq_left ⟨hp, hl⟩]
    exact hcre_bdd idxM hidx_lt (160 * p + l) (by omega)
  have ht1_spec := swarMatMulRaw_spec 192 7 nCut 160 160 (biasA := b58Int) (biasB := d88)
    lA cCols
    (fun i p hp ↦ by linarith [(abs_le.1 (hlA_bdd i p hp)).1])
    (fun l hl p hp ↦ by linarith [(abs_le.1 (hcCols_bdd l hl p hp)).1])
    (fun i l hl ↦ by
      have hterm : ∀ p ∈ range 160,
          ((lA.getD i #[]).getD p 0 + b58Int).toNat *
            ((cCols.getD l #[]).getD p 0 + d88).toNat ≤ 2 ^ 148 := by
        intro p hp
        have hp' := mem_range.1 hp
        have ha : ((lA.getD i #[]).getD p 0 + b58Int).toNat ≤ 2 ^ 59 :=
          Int.toNat_le.2 (by have := (abs_le.1 (hlA_bdd i p hp')).2; unfold b58Int at *; omega)
        have hc : ((cCols.getD l #[]).getD p 0 + d88).toNat ≤ 2 ^ 89 :=
          Int.toNat_le.2 (by have := (abs_le.1 (hcCols_bdd l hl p hp')).2; dsimp [d88] at *; omega)
        exact (Nat.mul_le_mul ha hc).trans_eq (by decide)
      calc (∑ p ∈ range 160, _) ≤ ∑ _p ∈ range 160, 2 ^ 148 := sum_le_sum hterm
        _ = 160 * 2 ^ 148 := by simp
        _ < 1 <<< 192 := by simp [shiftLeft_eq_mul_pow])
  generalize ht1_def : swarMatMulRaw 192 7 nCut 160 160 b58Int d88 lA cCols = t1 at ht1_spec
  let biasT1 : ℤ := 160 * b58Int * d88
  have ht1_bdd : ∀ i, ∀ l < 160, |(t1.getD i #[]).getD l 0| ≤ biasT1 := by
    intro i l hl
    by_cases hi : i < nCut
    · rw [((ht1_spec.2 i hi).2 l hl)]
      calc |∑ p ∈ range 160, (lA.getD i #[]).getD p 0 * (cCols.getD l #[]).getD p 0|
          ≤ ∑ p ∈ range 160, |(lA.getD i #[]).getD p 0 * (cCols.getD l #[]).getD p 0| :=
            abs_sum_le_sum_abs _ _
        _ ≤ ∑ _p ∈ range 160, b58Int * d88 := by
            refine sum_le_sum fun p hp ↦ ?_
            rw [abs_mul]
            exact mul_le_mul (hlA_bdd i p (mem_range.1 hp))
              (hcCols_bdd l hl p (mem_range.1 hp)) (abs_nonneg _) b58Int_nonneg
        _ = biasT1 := by simp [biasT1, mul_assoc]
    · have hge : t1.size ≤ i := by rw [ht1_spec.1]; exact not_lt.1 hi
      have hbn : (0 : ℤ) ≤ biasT1 := by dsimp [biasT1, d88]; unfold b58Int; positivity
      simp [Array.getD, not_lt.2 hge, hbn]
  have hv_spec := swarMatMulRaw_spec 256 7 nCut 160 nCut (biasA := biasT1) (biasB := b58Int)
    t1 lB
    (fun i l hl ↦ by linarith [(abs_le.1 (ht1_bdd i l hl)).1])
    (fun k _ l hl ↦ by linarith [(abs_le.1 (hlB_bdd k l hl)).1])
    (fun i k _ ↦ by
      have hterm : ∀ l ∈ range 160,
          ((t1.getD i #[]).getD l 0 + biasT1).toNat *
            ((lB.getD k #[]).getD l 0 + b58Int).toNat ≤ 320 * 2 ^ 205 := by
        intro l hl
        have hl' := mem_range.1 hl
        have ha : ((t1.getD i #[]).getD l 0 + biasT1).toNat ≤ 320 * 2 ^ 146 :=
          Int.toNat_le.2 (by
            have := (abs_le.1 (ht1_bdd i l hl')).2
            dsimp [biasT1, d88] at *; unfold b58Int at *; omega)
        have hb : ((lB.getD k #[]).getD l 0 + b58Int).toNat ≤ 2 ^ 59 :=
          Int.toNat_le.2 (by have := (abs_le.1 (hlB_bdd k l hl')).2; unfold b58Int at *; omega)
        exact (Nat.mul_le_mul ha hb).trans_eq (by decide)
      calc (∑ l ∈ range 160, _) ≤ ∑ _l ∈ range 160, 320 * 2 ^ 205 := sum_le_sum hterm
        _ = 160 * (320 * 2 ^ 205) := by simp
        _ < 1 <<< 256 := by simp [shiftLeft_eq_mul_pow])
  generalize hvMat_def : swarMatMulRaw 256 7 nCut 160 nCut biasT1 b58Int t1 lB = vMat at hv_spec
  have hqmc_eq : quarticModeCredit lag7 cre33 m =
      sumInt nCut fun i ↦
        let vRow := vMat.getD i #[]
        sumInt (nCut - i) fun k ↦
          let mag := Int.ofNat (vRow.getD k 0).natAbs - 160 * (2 * b58Int + 160) * d88
          if 0 < mag then mag * mag else 0 := by
    unfold quarticModeCredit
    dsimp only
    simp only [hidxM_def, haOrd_def, hbOrd_def, hnCut_def, hcCols_def, hlA_def, hlB_def,
      ht1_def, hvMat_def, d88, biasT1]
  have hqpms_eq : quarticProjModeSet m =
      ((range nCut ×ˢ range nCut).filter fun ik ↦ ik.2 < nCut - ik.1).image
        fun ik ↦ (idxM, ik.1, ik.2) := by
    rw [quarticProjModeSet_def]
    dsimp only
    simp only [hidxM_def, haOrd_def, hbOrd_def, hnCut_def]
  rw [hqmc_eq, hqpms_eq]
  rw [sum_image (fun ⟨i1, k1⟩ _ ⟨i2, k2⟩ _ h ↦ by
    simp only [Prod.mk.injEq] at h; ext <;> simp [h.2.1, h.2.2])]
  rw [sumInt_eq_finset_sum]
  simp_rw [sumInt_eq_finset_sum]
  rw [Int.cast_sum, sum_div, sum_filter, sum_product]
  refine sum_le_sum fun i hi ↦ ?_
  have hi_lt : i < nCut := mem_range.1 hi
  rw [Int.cast_sum, sum_div]
  have hrhs_i :
      (∑ x ∈ range nCut,
        if x < nCut - i then
          exactMode 376 (normLagBin (21 / 25) u1 ((idxM : ℤ) - 15).natAbs)
              (cellSliceReal 64 160 160 cre33 idxM)
              (normLagBin (21 / 25) u1 (1 - ((idxM : ℤ) - 15)).natAbs) i x ^ 2 +
            exactMode 376 (normLagBin (21 / 25) u1 ((idxM : ℤ) - 15).natAbs)
              (cellSliceReal 64 160 160 (#[] : Array Int) idxM)
              (normLagBin (21 / 25) u1 (1 - ((idxM : ℤ) - 15)).natAbs) i x ^ 2
        else 0) =
      ∑ k ∈ range (nCut - i),
        (exactMode 376 (normLagBin (21 / 25) u1 aOrd)
            (cellSliceReal 64 160 160 cre33 idxM)
            (normLagBin (21 / 25) u1 bOrd) i k ^ 2 +
          exactMode 376 (normLagBin (21 / 25) u1 ((idxM : ℤ) - 15).natAbs)
            (cellSliceReal 64 160 160 (#[] : Array Int) idxM)
            (normLagBin (21 / 25) u1 (1 - ((idxM : ℤ) - 15)).natAbs) i k ^ 2) := by
    refine (sum_subset (range_subset_range.2 (Nat.sub_le nCut i)) fun k _ hknot ↦ ?_).symm.trans
      (sum_congr rfl fun k hk ↦ ?_)
    · rw [mem_range] at hknot; exact ite_eq_right hknot
    · rw [ite_eq_left (mem_range.1 hk), hm_id, haOrd_def, hbOrd_def]
  dsimp only
  rw [hrhs_i]
  refine sum_le_sum fun k hk ↦ ?_
  have hk_lt : k < nCut - i := mem_range.1 hk
  have hik_376 : i + k < 376 := by omega
  have hv_ik : (vMat.getD i #[]).getD k 0 =
      ∑ l ∈ range 160,
        (∑ p ∈ range 160,
          (lA.getD i #[]).getD p 0 * getWideCoeff 25600 cre33 idxM (160 * p + l)) *
        (lB.getD k #[]).getD l 0 := by
    rw [(hv_spec.2 i hi_lt).2 k (by omega)]
    refine sum_congr rfl fun l hl ↦ ?_
    rw [(ht1_spec.2 i hi_lt).2 l (mem_range.1 hl)]
    congr 1
    refine sum_congr rfl fun p hp ↦ ?_
    rw [← hcCols_def, rawCellCols_spec 160 160 cre33 idxM l p (mem_range.1 hl) (mem_range.1 hp),
      ite_eq_left ⟨mem_range.1 hp, mem_range.1 hl⟩]
  have herr_ik := quartic_bilinear_mode_err_le (idxM := idxM) (aOrd := aOrd) (bOrd := bOrd)
    (i := i) (k := k) (rowA := lA.getD i #[]) (rowB := lB.getD k #[])
    hu1 cre33 hik_376 (hcre_bdd idxM hidx_lt)
    (fun p hp ↦ by rw [← hlA_def]; exact (hlag_a aOrd ha_lt i (by omega) p hp).2)
    (fun l hl ↦ by rw [← hlB_def]; exact (hlag_a bOrd hb_lt k (by omega) l hl).2)
  dsimp only at herr_ik
  rw [← hv_ik] at herr_ik
  have h408 : (2 : ℝ) ^ 408 = ((2 : ℝ) ^ 204) ^ 2 := by norm_num
  rw [h408]
  exact (truncated_sq_credit_le (by positivity : (0 : ℝ) < (2 : ℝ) ^ 204) herr_ik).trans
    (le_add_of_nonneg_right (sq_nonneg _))

attribute [local irreducible] Array.ofFn sumInt sumNat quarticTailCredit exactMode

/-- **Soundness of `quarticTailCredit`**: produces an admissible 2D weighted-Wick index set
`S_idx : Finset Idx2` (`i.1.1 ≠ i.1.2 + 1`, total degree `≤ 751`, charge `1`) subtracting
`quarticTailCredit lag7 cre33 / 2^408` from `∫ ‖F - phase2‖² ∂(muAlpha2 (21/25) (21/25))`. -/
theorem quarticTailCredit_sound {shLag : ℕ}
    {u1 lut1 : Array ℕ} (hu1 : dyadEdges256OK u1 = true) (hlut1 : binLUT256OK u1 lut1 = true)
    (hu1_sz : u1.size - 1 = 160)
    {cre33 : Array Int}
    (hF1 : ∀ u, ‖scaledWideCellFn 64 u1 u1 lut1 lut1 33 15 cre33 #[] u‖ ≤ 1)
    (hcre_bdd : ∀ k < 33, ∀ cell < 25600, |getWideCoeff 25600 cre33 k cell| ≤ (2 ^ 88 : ℤ))
    {orders : List (ℕ × ℕ)} {lag7 : Array (Array (Array Int))}
    (horders : orders = [(0, 376), (1, 376), (2, 376), (3, 376), (4, 376), (5, 376), (6, 376)])
    (hok_lag : normLagMulti58 shLag 21 25 u1 orders = (true, lag7)) :
    let F := scaledWideCellFn 64 u1 u1 lut1 lut1 33 15 cre33 #[]
    ∃ S_idx : Finset Idx2,
      (∀ i ∈ S_idx, i.1.1 ≠ i.1.2 + 1) ∧
      (∀ i ∈ S_idx, i.1.1 + i.1.2 + i.2.1 + i.2.2 ≤ 751) ∧
      (∀ i ∈ S_idx, i.1.1 + i.2.1 = i.1.2 + i.2.2 + 1) ∧
      (∫ u, ‖resE2 (21 / 25) (21 / 25) S_idx F u‖ ^ 2 ∂(muAlpha2 (21 / 25) (21 / 25)) ≤
        (∫ u, ‖F u - phase2 u‖ ^ 2 ∂(muAlpha2 (21 / 25) (21 / 25))) -
          ((quarticTailCredit lag7 cre33 : ℤ) : ℝ) / ((2 : ℝ) ^ 408)) := by
  intro F
  obtain ⟨_, hlag_orders⟩ := normLagMulti58_sound hu1 hok_lag
  have hord_len : orders.length = 7 := by rw [horders]; rfl
  have hord_get : ∀ a < 7, orders.getD a (0, 0) = (a, 376) := by
    intro a ha; rw [horders]
    rcases a with _ | _ | _ | _ | _ | _ | _ | a <;> first | rfl | omega
  have hlag_sz : ∀ a < 7, (lag7.getD a #[]).size = 376 := by
    intro a ha
    have hspec := hlag_orders a (hord_len.symm ▸ ha)
    dsimp only at hspec; rw [hord_get a ha] at hspec; exact hspec.2.2.2.1
  have hlag_a : ∀ a < 7, ∀ n < 376, ∀ b < 160,
      |(((lag7.getD a #[]).getD n #[]).getD b 0 : ℤ)| ≤ b58Int ∧
      |((((lag7.getD a #[]).getD n #[]).getD b 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) -
        normLagBin (21 / 25) u1 a n b| ≤ 1 / ((2 : ℝ) ^ 58) := by
    intro a ha n hn b hb
    have hspec := hlag_orders a (hord_len.symm ▸ ha)
    dsimp only at hspec; rw [hord_get a ha] at hspec
    obtain ⟨_, _, _, _, hrow⟩ := hspec
    obtain ⟨hbdd, herr⟩ := (hrow n hn).2 b hb
    rw [b58Int_eq]
    exact ⟨hbdd, by norm_num at herr ⊢; exact herr⟩
  generalize hM_def : quarticProjModes.toFinset.biUnion quarticProjModeSet = M_proj
  have hM_lt : ∀ t ∈ M_proj, t.1 < 33 := by
    intro t ht; rw [← hM_def] at ht
    rcases mem_biUnion.1 ht with ⟨m, hm, htm⟩
    rw [quarticProjModeSet_def] at htm
    rcases mem_image.1 htm with ⟨_, _, rfl⟩
    exact (quarticProjModes_bounds m (List.mem_toFinset.1 hm)).1
  have hM_ne : ∀ t ∈ M_proj, t.1 ≠ 15 + 1 := by
    intro t ht; rw [← hM_def] at ht
    rcases mem_biUnion.1 ht with ⟨m, hm, htm⟩
    rw [quarticProjModeSet_def] at htm
    rcases mem_image.1 htm with ⟨_, _, rfl⟩
    exact (quarticProjModes_bounds m (List.mem_toFinset.1 hm)).2.1
  have hM_N : ∀ t ∈ M_proj, t.2.1 + t.2.2 < 376 := by
    intro t ht; rw [← hM_def] at ht
    rcases mem_biUnion.1 ht with ⟨m, hm, htm⟩
    rw [quarticProjModeSet_def] at htm
    rcases mem_image.1 htm with ⟨⟨i, k⟩, hik, rfl⟩
    simp only [mem_filter, mem_product, mem_range] at hik
    have hcut := (quarticProjModes_bounds m (List.mem_toFinset.1 hm)).2.2.2.2.2.1
    dsimp only
    omega
  have hM_deg : ∀ t ∈ M_proj,
      2 * (t.2.1 + t.2.2) + ((t.1 : ℤ) - 15).natAbs +
        (1 - ((t.1 : ℤ) - 15)).natAbs ≤ 751 := by
    intro t ht; rw [← hM_def] at ht
    rcases mem_biUnion.1 ht with ⟨m, hm, htm⟩
    rw [quarticProjModeSet_def] at htm
    rcases mem_image.1 htm with ⟨⟨i, k⟩, hik, rfl⟩
    simp only [mem_filter, mem_product, mem_range] at hik
    obtain ⟨_, _, _, _, hm_id, _, hm_ab⟩ := quarticProjModes_bounds m (List.mem_toFinset.1 hm)
    dsimp only
    rw [hm_id]
    omega
  obtain ⟨hS_no_ph, hS_deg, hS_ch, hres_eq⟩ :=
    integral_norm_resE2_scaledWideCellFn_eq
      (by norm_num : (0 : ℝ) < 21 / 25) (by norm_num : (0 : ℝ) < 21 / 25)
      64 376 751 hu1 hu1 hlut1 hlut1 (by omega) (by omega) 33 15 cre33 #[] hF1
      hM_lt hM_ne hM_N hM_deg
  use M_proj.image (fun t ↦ wideIdxOf 15 t.1 t.2.1 t.2.2)
  refine ⟨hS_no_ph, hS_deg, hS_ch, ?_⟩
  dsimp only [F]
  rw [hres_eq, hu1_sz]
  suffices hcredit_le :
      ((quarticTailCredit lag7 cre33 : ℤ) : ℝ) / ((2 : ℝ) ^ 408) ≤
        ∑ t ∈ M_proj,
          (exactMode 376 (normLagBin (21 / 25) u1 ((t.1 : ℤ) - 15).natAbs)
              (cellSliceReal 64 160 160 cre33 t.1)
              (normLagBin (21 / 25) u1 (1 - ((t.1 : ℤ) - 15)).natAbs) t.2.1 t.2.2 ^ 2 +
            exactMode 376 (normLagBin (21 / 25) u1 ((t.1 : ℤ) - 15).natAbs)
              (cellSliceReal 64 160 160 (#[] : Array Int) t.1)
              (normLagBin (21 / 25) u1 (1 - ((t.1 : ℤ) - 15)).natAbs) t.2.1 t.2.2 ^ 2) by
    exact sub_le_sub_left hcredit_le _
  have hdisj : (quarticProjModes.toFinset : Set ℤ).PairwiseDisjoint quarticProjModeSet := by
    intro m1 hm1 m2 hm2 hne
    dsimp only [Function.onFun]
    rw [Finset.disjoint_left]
    intro t ht1 ht2
    rw [quarticProjModeSet_def] at ht1 ht2
    rcases mem_image.1 ht1 with ⟨_, _, rfl⟩
    rcases mem_image.1 ht2 with ⟨_, _, heq⟩
    simp only [Prod.mk.injEq] at heq
    have id1 := (quarticProjModes_bounds m1 (List.mem_toFinset.1 hm1)).2.2.2.2.1
    have id2 := (quarticProjModes_bounds m2 (List.mem_toFinset.1 hm2)).2.2.2.2.1
    omega
  have hmodes_nodup : quarticProjModes.Nodup := by decide
  rw [← hM_def, sum_biUnion hdisj, List.sum_toFinset _ hmodes_nodup]
  rw [quarticTailCredit_eq_sum, Int.cast_list_sum, list_sum_div, List.map_map]
  exact List.sum_le_sum fun m hm ↦
    quarticModeCredit_le hu1 hcre_bdd hlag_sz hlag_a hm

lemma normLagBin_zero_zero_eq_mass {α : ℝ} (hα : 0 < α) {uArr : Array ℕ}
    {b : ℕ} (hb : b < uArr.size - 1) :
    normLagBin α uArr 0 0 b = weightedBinMass α uArr b := by
  simp only [normLagBin, hb, ↓reduceIte, risingFact, Nat.cast_one, Real.sqrt_one, div_one,
    weightedDyadLagInt_zero_zero_eq_mass hα]

/-- **Soundness of `quarticPhaseCorrLo`** (`quartic_residual` in `check.py`, lines 104–118):
bounds `∫ ‖F u - phase2 u‖ ^ 2 ∂(muAlpha2 (21/25) (21/25))` above by
`2 * (1 - quarticPhaseCorrLo lag7 cre33 / 2^204)`. -/
theorem quarticPhaseCorrLo_sound
    {u1 lut1 : Array ℕ} (hu1 : dyadEdges256OK u1 = true) (hlut1 : binLUT256OK u1 lut1 = true)
    (hu1_sz : u1.size - 1 = 160)
    {cre33 : Array Int}
    (hF1 : ∀ u, ‖scaledWideCellFn 64 u1 u1 lut1 lut1 33 15 cre33 #[] u‖ ≤ 1)
    (hcre_bdd : ∀ cell < 25600, |getWideCoeff 25600 cre33 16 cell| ≤ (2 ^ 88 : ℤ))
    {lag7 : Array (Array (Array Int))}
    (hlag0 : ∀ b < 160,
      |((((lag7.getD 0 #[]).getD 0 #[]).getD b 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) -
        normLagBin (21 / 25) u1 0 0 b| ≤ 1 / ((2 : ℝ) ^ 58)) :
    let F := scaledWideCellFn 64 u1 u1 lut1 lut1 33 15 cre33 #[]
    ∫ u, ‖F u - phase2 u‖ ^ 2 ∂(muAlpha2 (21 / 25) (21 / 25)) ≤
      2 * (1 - ((quarticPhaseCorrLo lag7 cre33 : ℤ) : ℝ) / ((2 : ℝ) ^ 204)) := by
  intro F
  have hα : (0 : ℝ) < 21 / 25 := by norm_num
  have hbase := integral_norm_sub_phase2_scaledWideCellFn_le hα hα 64 hu1 hu1 hlut1 hlut1
    (by decide : 15 + 1 < 33) cre33 #[] hF1
  dsimp only at hbase
  rw [hu1_sz] at hbase
  have herr := quartic_bilinear_mode_err_le (idxM := 16) (aOrd := 0) (bOrd := 0)
    (i := 0) (k := 0) (rowA := (lag7.getD 0 #[]).getD 0 #[])
    (rowB := (lag7.getD 0 #[]).getD 0 #[])
    hu1 cre33 (by decide : 0 + 0 < 376) hcre_bdd hlag0 hlag0
  dsimp only at herr
  have hem_eq :
      exactMode 376 (normLagBin (21 / 25) u1 0) (cellSliceReal 64 160 160 cre33 16)
          (normLagBin (21 / 25) u1 0) 0 0 =
        ∑ b1 ∈ range 160, ∑ b2 ∈ range 160,
          weightedBinMass (21 / 25) u1 b1 *
            ((getWideCoeff (160 * 160) cre33 (15 + 1) (160 * b1 + b2) : ℝ) /
              ((2 : ℝ) ^ (24 + 64))) *
            weightedBinMass (21 / 25) u1 b2 := by
    unfold exactMode
    rw [ite_eq_left (by decide : 0 + 0 < 376)]
    simp_rw [sum_mul]
    rw [sum_comm]
    refine sum_congr rfl fun b1 hb1 ↦ sum_congr rfl fun b2 hb2 ↦ ?_
    have hb1' : b1 < 160 := mem_range.1 hb1
    have hb2' : b2 < 160 := mem_range.1 hb2
    rw [normLagBin_zero_zero_eq_mass hα (hu1_sz.symm ▸ hb1'),
      normLagBin_zero_zero_eq_mass hα (hu1_sz.symm ▸ hb2')]
    unfold cellSliceReal
    rw [ite_eq_left ⟨hb1', hb2'⟩]
  have hqp_eq :
      ((quarticPhaseCorrLo lag7 cre33 : ℤ) : ℝ) =
        ((∑ l ∈ range 160,
          (∑ p ∈ range 160,
            ((lag7.getD 0 #[]).getD 0 #[]).getD p 0 *
              getWideCoeff 25600 cre33 16 (160 * p + l)) *
          ((lag7.getD 0 #[]).getD 0 #[]).getD l 0 : ℤ) : ℝ) -
        ((160 * (2 * b58Int + 160) * ((2 : ℤ) ^ 88) : ℤ) : ℝ) := by
    unfold quarticPhaseCorrLo
    simp_rw [sumInt_eq_finset_sum]
    push_cast
    rfl
  have hle_em :
      ((quarticPhaseCorrLo lag7 cre33 : ℤ) : ℝ) / ((2 : ℝ) ^ 204) ≤
        exactMode 376 (normLagBin (21 / 25) u1 0) (cellSliceReal 64 160 160 cre33 16)
          (normLagBin (21 / 25) u1 0) 0 0 := by
    rw [div_le_iff₀ (by positivity : (0 : ℝ) < (2 : ℝ) ^ 204),
      mul_comm _ ((2 : ℝ) ^ 204), hqp_eq]
    linarith [(abs_le.1 herr).2]
  rw [← hem_eq] at hbase
  linarith

/-! ### 4b. Reflected 1D conditional tail projection soundness (`reflTailOrigProjShard`) -/

def reflKIdxs (m : ℕ) : List ℕ :=
  if m == 0 then [40]
  else if m ≤ 40 then [40 - m, 40 + m]
  else [40 + m]

private lemma reflKIdxs_props {m : ℕ} (hm : m ≤ 41) :
    (reflKIdxs m).Nodup ∧
      ∀ k ∈ reflKIdxs m, k < 82 ∧ ((k : ℤ) - 40).natAbs = m := by
  have hm_lt : m < 42 := Nat.lt_succ_of_le hm
  revert hm
  have hfin : ∀ m' : Fin 42,
      (reflKIdxs m'.val).Nodup ∧
        ∀ k ∈ reflKIdxs m'.val, k < 82 ∧ ((k : ℤ) - 40).natAbs = m'.val := by decide
  intro _
  exact hfin ⟨m, hm_lt⟩

def reflIdx1 (k r_i : ℕ) : ℕ × ℕ :=
  if 40 ≤ k then (r_i + (k - 40), r_i) else (r_i, r_i + (40 - k))

private lemma reflIdx1_props (k r_i : ℕ) :
    ((reflIdx1 k r_i).1 : ℤ) - (reflIdx1 k r_i).2 = (k : ℤ) - 40 ∧
      min (reflIdx1 k r_i).1 (reflIdx1 k r_i).2 = r_i ∧
      (reflIdx1 k r_i).1 + (reflIdx1 k r_i).2 = 2 * r_i + ((k : ℤ) - 40).natAbs := by
  unfold reflIdx1
  split_ifs with h <;> dsimp only <;> omega

private lemma reflIdx1_inj {k₁ r₁ k₂ r₂ : ℕ} (h : reflIdx1 k₁ r₁ = reflIdx1 k₂ r₂) :
    k₁ = k₂ ∧ r₁ = r₂ := by
  have p1 := reflIdx1_props k₁ r₁
  have p2 := reflIdx1_props k₂ r₂
  rw [h] at p1
  omega

@[irreducible] def reflModeSet1 (m : ℕ) : Finset (ℕ × ℕ) :=
  let nCut := (19600 - m) / 2 + 1
  (reflKIdxs m).toFinset.biUnion fun k ↦ (range nCut).image (reflIdx1 k)

private lemma reflModeSet1_def (m : ℕ) :
    reflModeSet1 m =
      let nCut := (19600 - m) / 2 + 1
      (reflKIdxs m).toFinset.biUnion fun k ↦ (range nCut).image (reflIdx1 k) := by
  unfold reflModeSet1; rfl

private lemma refl_unrounded_col_err_le
    {u1 : Array ℕ} (hu1 : dyadEdges256OK u1 = true)
    (arr : Array Int) {m k r_i b2 : ℕ}
    (hb2 : b2 < 144)
    (harr_bdd : ∀ cell < 16128, |getWideCoeff 16128 arr k cell| ≤ (2 ^ 78 : ℤ))
    {rowL : Array Int}
    (hL_err : ∀ b1 < 112,
      |((rowL.getD b1 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) - normLagBin (99 / 100) u1 m r_i b1| ≤
        1 / ((2 : ℝ) ^ 58)) :
    let v : ℤ := ∑ b1 ∈ range 112, rowL.getD b1 0 * getWideCoeff 16128 arr k (144 * b1 + b2)
    let ex : ℝ := ∑ b1 ∈ range 112,
      normLagBin (99 / 100) u1 m r_i b1 * cellSliceReal 54 112 144 arr k b1 b2
    |(v : ℝ) - ((2 : ℝ) ^ 136) * ex| ≤ ((112 * ((2 : ℤ) ^ 78) : ℤ) : ℝ) := by
  intro v ex
  have _ := hu1
  have hex_eq : ((2 : ℝ) ^ 136) * ex =
      ∑ b1 ∈ range 112,
        (((2 : ℝ) ^ 58) * normLagBin (99 / 100) u1 m r_i b1) *
          ((getWideCoeff 16128 arr k (144 * b1 + b2) : ℤ) : ℝ) := by
    dsimp only [ex]
    rw [mul_sum]
    refine sum_congr rfl fun b1 hb1 ↦ ?_
    have hb1' : b1 < 112 := mem_range.1 hb1
    unfold cellSliceReal
    rw [ite_eq_left ⟨hb1', hb2⟩]
    have h136 : (2 : ℝ) ^ 136 = ((2 : ℝ) ^ 58) * ((2 : ℝ) ^ (24 + 54)) := by norm_num
    rw [h136]; change _ = _; ring
  have hv_eq : (v : ℝ) =
      ∑ b1 ∈ range 112,
        ((rowL.getD b1 0 : ℤ) : ℝ) * ((getWideCoeff 16128 arr k (144 * b1 + b2) : ℤ) : ℝ) := by
    dsimp only [v]; push_cast; rfl
  rw [hv_eq, hex_eq, ← sum_sub_distrib]
  calc |∑ b1 ∈ range 112,
          (((rowL.getD b1 0 : ℤ) : ℝ) * ((getWideCoeff 16128 arr k (144 * b1 + b2) : ℤ) : ℝ) -
            (((2 : ℝ) ^ 58) * normLagBin (99 / 100) u1 m r_i b1) *
              ((getWideCoeff 16128 arr k (144 * b1 + b2) : ℤ) : ℝ))|
      ≤ ∑ b1 ∈ range 112,
          |(((rowL.getD b1 0 : ℤ) : ℝ) - ((2 : ℝ) ^ 58) * normLagBin (99 / 100) u1 m r_i b1) *
            ((getWideCoeff 16128 arr k (144 * b1 + b2) : ℤ) : ℝ)| := by
        refine (abs_sum_le_sum_abs _ _).trans (le_of_eq (sum_congr rfl fun b1 _ ↦ ?_))
        ring_nf
    _ ≤ ∑ _b1 ∈ range 112, (1 : ℝ) * ((2 : ℝ) ^ 78) := by
        refine sum_le_sum fun b1 hb1 ↦ ?_
        have hb1' : b1 < 112 := mem_range.1 hb1
        rw [abs_mul]
        have h1 : |((rowL.getD b1 0 : ℤ) : ℝ) -
            ((2 : ℝ) ^ 58) * normLagBin (99 / 100) u1 m r_i b1| ≤ 1 := by
          have he := hL_err b1 hb1'
          have hB : (0 : ℝ) < (2 : ℝ) ^ 58 := by positivity
          have hrw : ((rowL.getD b1 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) -
              normLagBin (99 / 100) u1 m r_i b1 =
              (((rowL.getD b1 0 : ℤ) : ℝ) -
                ((2 : ℝ) ^ 58) * normLagBin (99 / 100) u1 m r_i b1) / ((2 : ℝ) ^ 58) := by ring
          rw [hrw, abs_div, abs_of_pos hB, div_le_div_iff_of_pos_right hB] at he
          exact he
        have h2 : |((getWideCoeff 16128 arr k (144 * b1 + b2) : ℤ) : ℝ)| ≤ (2 : ℝ) ^ 78 := by
          exact_mod_cast harr_bdd (144 * b1 + b2) (by omega)
        exact mul_le_mul h1 h2 (abs_nonneg _) zero_le_one
    _ = ((112 * ((2 : ℤ) ^ 78) : ℤ) : ℝ) := by simp; norm_num

private def reflSingleArrStep (nCut : ℕ) (leftRows : Array (Array Int)) (k : ℕ)
    (acc : Array Int × Array Int) (arr : Array Int) : Array Int × Array Int :=
  let h := 112
  let w := 144
  let nCells := h * w
  let den : Int := (2 : Int) ^ 78
  let thresh : Int := Int.ofNat h * den
  let (origCur, projCur) := acc
  let origNext := Array.ofFn fun (cIdx : Fin nCells) ↦
    let z := getWideCoeff nCells arr k cIdx.val
    origCur.getD cIdx.val 0 + z * z
  let cCols : Array (Array Int) := Array.ofFn fun (jIdx : Fin w) ↦
    let j := jIdx.val
    Array.ofFn fun (iIdx : Fin h) ↦
      getWideCoeff nCells arr k (w * iIdx.val + j)
  let prodMat := swarMatMulRaw 192 8 nCut h w b58Int den leftRows cCols
  let projNext := Array.ofFn fun (jIdx : Fin w) ↦
    let j := jIdx.val
    let colAdd := sumInt nCut fun r_i ↦
      let val := Int.ofNat ((prodMat.getD r_i #[]).getD j 0).natAbs - thresh
      if 0 < val then val * val else 0
    projCur.getD j 0 + colAdd
  (origNext, projNext)

private lemma reflSingleArrStep_spec
    {u1 : Array ℕ} (hu1 : dyadEdges256OK u1 = true)
    {m nCut k : ℕ} (hnCut : nCut = (19600 - m) / 2 + 1)
    {leftRows : Array (Array Int)}
    (hl_sz : leftRows.size = nCut)
    (hl_bdd : ∀ r_i < nCut, ∀ b1 < 112,
      |((leftRows.getD r_i #[]).getD b1 0 : ℤ)| ≤ b58Int ∧
      |(((leftRows.getD r_i #[]).getD b1 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) -
        normLagBin (99 / 100) u1 m r_i b1| ≤ 1 / ((2 : ℝ) ^ 58))
    {arr : Array Int}
    (harr_bdd : ∀ cell < 16128, |getWideCoeff 16128 arr k cell| ≤ (2 ^ 78 : ℤ))
    (acc : Array Int × Array Int) :
    let nxt := reflSingleArrStep nCut leftRows k acc arr
    nxt.1.size = 16128 ∧
      nxt.2.size = 144 ∧
      (∀ c < 16128,
        nxt.1.getD c 0 = acc.1.getD c 0 + getWideCoeff 16128 arr k c ^ 2) ∧
      (∀ b2 < 144, acc.2.getD b2 0 ≤ nxt.2.getD b2 0 ∧
        (((nxt.2.getD b2 0 - acc.2.getD b2 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 272) ≤
          ∑ r_i ∈ range nCut,
            (∑ b1 ∈ range 112,
              normLagBin (99 / 100) u1 m r_i b1 *
                cellSliceReal 54 112 144 arr k b1 b2) ^ 2)) := by
  intro nxt
  have _ := hnCut
  let den : ℤ := (2 : ℤ) ^ 78
  generalize hcCols_def :
      (Array.ofFn fun (jIdx : Fin 144) ↦
        Array.ofFn fun (iIdx : Fin 112) ↦
          getWideCoeff 16128 arr k (144 * iIdx.val + jIdx.val)) = cCols
  have hcCols_get : ∀ j < 144, ∀ i < 112,
      (cCols.getD j #[]).getD i 0 = getWideCoeff 16128 arr k (144 * i + j) := by
    intro j hj i hi
    rw [← hcCols_def, array_ofFn_getD _ j #[] hj, array_ofFn_getD _ i 0 hi]
  have hl_all : ∀ r_i, ∀ b1 < 112, |((leftRows.getD r_i #[]).getD b1 0 : ℤ)| ≤ b58Int := by
    intro r_i b1 hb1
    by_cases hr : r_i < nCut
    · exact (hl_bdd r_i hr b1 hb1).1
    · have hge : leftRows.size ≤ r_i := by rw [hl_sz]; exact not_lt.1 hr
      have h0 : leftRows.getD r_i #[] = #[] := by
        dsimp only [Array.getD]; rw [dite_eq_right (not_lt.2 hge)]
      rw [h0]; simp [b58Int_nonneg]
  have hc_bdd : ∀ j < 144, ∀ i < 112, |(cCols.getD j #[]).getD i 0| ≤ den := by
    intro j hj i hi
    rw [hcCols_get j hj i hi]
    exact harr_bdd (144 * i + j) (by omega)
  have hpm_spec := swarMatMulRaw_spec 192 8 nCut 112 144 (biasA := b58Int) (biasB := den)
    leftRows cCols
    (fun r_i b1 hb1 ↦ by linarith [(abs_le.1 (hl_all r_i b1 hb1)).1])
    (fun j hj b1 hb1 ↦ by linarith [(abs_le.1 (hc_bdd j hj b1 hb1)).1])
    (fun r_i j hj ↦ by
      have hterm : ∀ b1 ∈ range 112,
          ((leftRows.getD r_i #[]).getD b1 0 + b58Int).toNat *
            ((cCols.getD j #[]).getD b1 0 + den).toNat ≤ 2 ^ 138 := by
        intro b1 hb1
        have hb1' := mem_range.1 hb1
        have ha : ((leftRows.getD r_i #[]).getD b1 0 + b58Int).toNat ≤ 2 ^ 59 :=
          Int.toNat_le.2 (by have := (abs_le.1 (hl_all r_i b1 hb1')).2; unfold b58Int at *; omega)
        have hb : ((cCols.getD j #[]).getD b1 0 + den).toNat ≤ 2 ^ 79 :=
          Int.toNat_le.2 (by have := (abs_le.1 (hc_bdd j hj b1 hb1')).2; dsimp [den] at *; omega)
        exact (Nat.mul_le_mul ha hb).trans_eq (by decide)
      calc (∑ b1 ∈ range 112, _) ≤ ∑ _b1 ∈ range 112, 2 ^ 138 := sum_le_sum hterm
        _ = 112 * 2 ^ 138 := by simp
        _ < 1 <<< 192 := by simp [shiftLeft_eq_mul_pow])
  generalize hpm_def : swarMatMulRaw 192 8 nCut 112 144 b58Int den leftRows cCols = prodMat
    at hpm_spec
  have hnxt1 : nxt.1 = Array.ofFn fun (cIdx : Fin 16128) ↦
      let z := getWideCoeff 16128 arr k cIdx.val
      acc.1.getD cIdx.val 0 + z * z := by
    unfold nxt reflSingleArrStep; rfl
  have hnxt2 : nxt.2 = Array.ofFn fun (jIdx : Fin 144) ↦
      let j := jIdx.val
      let colAdd := sumInt nCut fun r_i ↦
        let val := Int.ofNat ((prodMat.getD r_i #[]).getD j 0).natAbs - 112 * den
        if 0 < val then val * val else 0
      acc.2.getD j 0 + colAdd := by
    unfold nxt reflSingleArrStep
    dsimp only
    simp only [hcCols_def, hpm_def, den]
    rfl
  refine ⟨by rw [hnxt1, Array.size_ofFn], by rw [hnxt2, Array.size_ofFn],
    fun c hc ↦ ?_, fun b2 hb2 ↦ ?_⟩
  · rw [hnxt1, array_ofFn_getD _ c 0 hc]; dsimp only; ring
  · rw [hnxt2, array_ofFn_getD _ b2 0 hb2]; dsimp only
    rw [sumInt_eq_finset_sum]
    have hadd_nn : (0 : ℤ) ≤ ∑ r_i ∈ range nCut,
        if 0 < Int.ofNat ((prodMat.getD r_i #[]).getD b2 0).natAbs - 112 * den then
          (Int.ofNat ((prodMat.getD r_i #[]).getD b2 0).natAbs - 112 * den) *
            (Int.ofNat ((prodMat.getD r_i #[]).getD b2 0).natAbs - 112 * den)
        else 0 :=
      sum_nonneg fun r_i _ ↦ by split_ifs with h <;> [exact mul_nonneg h.le h.le; exact le_rfl]
    refine ⟨by omega, ?_⟩
    rw [add_sub_cancel_left, Int.cast_sum, sum_div]
    refine sum_le_sum fun r_i hr_i ↦ ?_
    have hr_lt : r_i < nCut := mem_range.1 hr_i
    have hpm_get : (prodMat.getD r_i #[]).getD b2 0 =
        ∑ b1 ∈ range 112,
          (leftRows.getD r_i #[]).getD b1 0 * getWideCoeff 16128 arr k (144 * b1 + b2) := by
      rw [(hpm_spec.2 r_i hr_lt).2 b2 hb2]
      exact sum_congr rfl fun b1 hb1 ↦ by rw [hcCols_get b2 hb2 b1 (mem_range.1 hb1)]
    have herr := refl_unrounded_col_err_le (m := m) (k := k) (r_i := r_i) (b2 := b2)
      (rowL := leftRows.getD r_i #[])
      hu1 arr hb2 harr_bdd (fun b1 hb1 ↦ (hl_bdd r_i hr_lt b1 hb1).2)
    dsimp only at herr
    rw [← hpm_get] at herr
    have h272 : (2 : ℝ) ^ 272 = ((2 : ℝ) ^ 136) ^ 2 := by norm_num
    rw [h272]
    exact truncated_sq_credit_le (by positivity : (0 : ℝ) < (2 : ℝ) ^ 136) herr

/-- **Per-shard soundness of `reflTailOrigProjShard`**: for any nodup subset `mList ⊆ {0, …, 41}`,
`reflTailOrigProjShard` computes the exact squared Fourier energy of all modes in
`mList.flatMap reflKIdxs` and a certified lower bound (at scale `2 ^ 272`) on the 1st-coordinate
conditional weighted-Wick projection energy over `mList.toFinset.biUnion reflModeSet1`. -/
theorem reflTailOrigProjShard_sound {shLag : ℕ}
    {u1 u2 lut1 lut2 : Array ℕ}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    (hu1_sz : u1.size - 1 = 112) (hu2_sz : u2.size - 1 = 144)
    {cre82 cim82 : Array Int}
    (hcre_bdd : ∀ k < 82, ∀ cell < 16128, |getWideCoeff 16128 cre82 k cell| ≤ (2 ^ 78 : ℤ))
    (hcim_bdd : ∀ k < 82, ∀ cell < 16128, |getWideCoeff 16128 cim82 k cell| ≤ (2 ^ 78 : ℤ))
    {mList : List ℕ} (hm_le : ∀ m ∈ mList, m ≤ 41) (hm_nodup : mList.Nodup)
    {orders : List (ℕ × ℕ)} {lagOrders : Array (Array (Array Int))}
    (horders : orders = mList.map fun m ↦ (m, (19600 - m) / 2 + 1))
    (hok_lag : normLagMulti58 shLag 99 100 u1 orders = (true, lagOrders)) :
    let F := scaledWideCellFn 54 u1 u2 lut1 lut2 82 40 cre82 cim82
    let pr := reflTailOrigProjShard mList lagOrders cre82 cim82
    pr.1.size = 16128 ∧
      pr.2.size = 144 ∧
      (∀ c < 16128, 0 ≤ pr.1.getD c 0 ∧
        pr.1.getD c 0 =
          ((mList.flatMap reflKIdxs).map fun k ↦
            getWideCoeff 16128 cre82 k c ^ 2 + getWideCoeff 16128 cim82 k c ^ 2).sum) ∧
      (∀ b2 < 144, 0 ≤ pr.2.getD b2 0) ∧
      (∑ b2 ∈ range 144,
          weightedBinMass (1 / 2) u2 b2 * (((pr.2.getD b2 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 272)) ≤
        ∑ i₁ ∈ mList.toFinset.biUnion reflModeSet1,
          ∫ z₂, ‖condCoeff1 (99 / 100) i₁ F z₂‖ ^ 2 ∂(muAlpha (1 / 2))) := by
  intro F pr
  obtain ⟨_, hlag_spec⟩ := normLagMulti58_sound hu1 hok_lag
  have hord_len : orders.length = mList.length := by rw [horders, List.length_map]
  -- Step invariant for one mode `k < 82` (`[cre82, cim82].foldl`)
  have hmode_step : ∀ (m nCut k : ℕ), m ≤ 41 → nCut = (19600 - m) / 2 + 1 →
      k < 82 → ((k : ℤ) - 40).natAbs = m →
      ∀ (leftRows : Array (Array Int)),
        leftRows.size = nCut →
        (∀ r_i < nCut, ∀ b1 < 112,
          |((leftRows.getD r_i #[]).getD b1 0 : ℤ)| ≤ b58Int ∧
          |(((leftRows.getD r_i #[]).getD b1 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) -
            normLagBin (99 / 100) u1 m r_i b1| ≤ 1 / ((2 : ℝ) ^ 58)) →
        ∀ (acc : Array Int × Array Int),
          let nxt := [cre82, cim82].foldl (reflSingleArrStep nCut leftRows k) acc
          nxt.1.size = 16128 ∧ nxt.2.size = 144 ∧
            (∀ c < 16128, nxt.1.getD c 0 = acc.1.getD c 0 +
              (getWideCoeff 16128 cre82 k c ^ 2 + getWideCoeff 16128 cim82 k c ^ 2)) ∧
            (∀ b2 < 144, acc.2.getD b2 0 ≤ nxt.2.getD b2 0) ∧
            (∑ b2 ∈ range 144,
              weightedBinMass (1 / 2) u2 b2 *
                (((nxt.2.getD b2 0 - acc.2.getD b2 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 272)) ≤
              ∑ i₁ ∈ (range nCut).image (reflIdx1 k),
                ∫ z₂, ‖condCoeff1 (99 / 100) i₁ F z₂‖ ^ 2 ∂(muAlpha (1 / 2))) := by
    intro m nCut k _ hnCut hk_lt hk_abs leftRows hl_sz hl_bdd acc
    dsimp only [List.foldl]
    obtain ⟨_, _, ho1, hp1⟩ := reflSingleArrStep_spec hu1 hnCut hl_sz hl_bdd
      (hcre_bdd k hk_lt) acc
    obtain ⟨hs1, hs2, ho2, hp2⟩ := reflSingleArrStep_spec hu1 hnCut hl_sz hl_bdd
      (hcim_bdd k hk_lt) (reflSingleArrStep nCut leftRows k acc cre82)
    refine ⟨hs1, hs2, fun c hc ↦ ?_, fun b2 hb2 ↦ (hp1 b2 hb2).1.trans (hp2 b2 hb2).1, ?_⟩
    · rw [ho2 c hc, ho1 c hc]; ring
    · rw [sum_image (fun r1 _ r2 _ h ↦ (reflIdx1_inj h).2)]
      -- Evaluate `∫ ‖condCoeff1‖²` for each `r_i < nCut`
      have hrhs_eq :
          (∑ r_i ∈ range nCut,
            ∫ z₂, ‖condCoeff1 (99 / 100) (reflIdx1 k r_i) F z₂‖ ^ 2 ∂(muAlpha (1 / 2))) =
          ∑ b2 ∈ range 144, weightedBinMass (1 / 2) u2 b2 *
            (∑ r_i ∈ range nCut,
              ((∑ b1 ∈ range 112,
                  normLagBin (99 / 100) u1 m r_i b1 *
                    cellSliceReal 54 112 144 cre82 k b1 b2) ^ 2 +
                (∑ b1 ∈ range 112,
                  normLagBin (99 / 100) u1 m r_i b1 *
                    cellSliceReal 54 112 144 cim82 k b1 b2) ^ 2)) := by
        have hper_r : ∀ r_i ∈ range nCut,
            ∫ z₂, ‖condCoeff1 (99 / 100) (reflIdx1 k r_i) F z₂‖ ^ 2 ∂(muAlpha (1 / 2)) =
              ∑ b2 ∈ range 144, weightedBinMass (1 / 2) u2 b2 *
                ((∑ b1 ∈ range 112,
                    normLagBin (99 / 100) u1 m r_i b1 *
                      cellSliceReal 54 112 144 cre82 k b1 b2) ^ 2 +
                  (∑ b1 ∈ range 112,
                    normLagBin (99 / 100) u1 m r_i b1 *
                      cellSliceReal 54 112 144 cim82 k b1 b2) ^ 2) := by
          intro r_i _
          obtain ⟨hdiff, hmin, _⟩ := reflIdx1_props k r_i
          have hrng : -(40 : ℤ) ≤ ((reflIdx1 k r_i).1 : ℤ) - (reflIdx1 k r_i).2 ∧
              ((reflIdx1 k r_i).1 : ℤ) - (reflIdx1 k r_i).2 < (82 : ℤ) - (40 : ℤ) := by omega
          have hcc := integral_norm_condCoeff1_scaledWideCellFn_sq
            (by norm_num : (0 : ℝ) < 99 / 100) (by norm_num : (0 : ℝ) < 1 / 2)
            54 hu1 hu2 hlut1 hlut2 82 40 cre82 cim82 (reflIdx1 k r_i) hrng
          dsimp only [F]
          rw [hcc, hu1_sz, hu2_sz]
          refine sum_congr rfl fun b2 _ ↦ ?_
          congr 1
          have htoNat :
              (((reflIdx1 k r_i).1 : ℤ) - (reflIdx1 k r_i).2 + ((40 : ℕ) : ℤ)).toNat = k := by
            omega
          have hnatAbs : (((reflIdx1 k r_i).1 : ℤ) - (reflIdx1 k r_i).2).natAbs = m := by
            rw [hdiff]; exact hk_abs
          rw [htoNat, hnatAbs, hmin]
        rw [sum_congr rfl hper_r, sum_comm]
        exact sum_congr rfl fun b2 _ ↦ (mul_sum _ _ _).symm
      rw [hrhs_eq]
      refine sum_le_sum fun b2 hb2 ↦ ?_
      have hb2' : b2 < 144 := mem_range.1 hb2
      have hmass_nn : 0 ≤ weightedBinMass (1 / 2) u2 b2 := by
        rw [← integral_norm_dyadBinAtom_sq (by norm_num) hu2 (hu2_sz.symm ▸ hb2') 0]
        exact integral_nonneg fun _ ↦ sq_nonneg _
      refine mul_le_mul_of_nonneg_left ?_ hmass_nn
      rw [sum_add_distrib]
      have hsplit :
          (((reflSingleArrStep nCut leftRows k
              (reflSingleArrStep nCut leftRows k acc cre82) cim82).2.getD b2 0 -
                acc.2.getD b2 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 272) =
          (((reflSingleArrStep nCut leftRows k acc cre82).2.getD b2 0 -
              acc.2.getD b2 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 272) +
          (((reflSingleArrStep nCut leftRows k
              (reflSingleArrStep nCut leftRows k acc cre82) cim82).2.getD b2 0 -
              (reflSingleArrStep nCut leftRows k acc cre82).2.getD b2 0 : ℤ) : ℝ) /
            ((2 : ℝ) ^ 272) := by push_cast; ring
      rw [hsplit]
      exact add_le_add (hp1 b2 hb2').2 (hp2 b2 hb2').2
  -- Fold over `kIdxs = reflKIdxs m`
  have hklist_step : ∀ (m : ℕ), m ≤ 41 →
      ∀ (leftRows : Array (Array Int)),
        leftRows.size = (19600 - m) / 2 + 1 →
        (∀ r_i < (19600 - m) / 2 + 1, ∀ b1 < 112,
          |((leftRows.getD r_i #[]).getD b1 0 : ℤ)| ≤ b58Int ∧
          |(((leftRows.getD r_i #[]).getD b1 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) -
            normLagBin (99 / 100) u1 m r_i b1| ≤ 1 / ((2 : ℝ) ^ 58)) →
        ∀ (acc : Array Int × Array Int),
          acc.1.size = 16128 → acc.2.size = 144 →
          let nCut := (19600 - m) / 2 + 1
          let nxt := (reflKIdxs m).foldl (fun acc2 k ↦
            [cre82, cim82].foldl (reflSingleArrStep nCut leftRows k) acc2) acc
          nxt.1.size = 16128 ∧ nxt.2.size = 144 ∧
            (∀ c < 16128, nxt.1.getD c 0 = acc.1.getD c 0 +
              ((reflKIdxs m).map fun k ↦
                getWideCoeff 16128 cre82 k c ^ 2 + getWideCoeff 16128 cim82 k c ^ 2).sum) ∧
            (∀ b2 < 144, acc.2.getD b2 0 ≤ nxt.2.getD b2 0) ∧
            (∑ b2 ∈ range 144,
              weightedBinMass (1 / 2) u2 b2 *
                (((nxt.2.getD b2 0 - acc.2.getD b2 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 272)) ≤
              ∑ i₁ ∈ reflModeSet1 m,
                ∫ z₂, ‖condCoeff1 (99 / 100) i₁ F z₂‖ ^ 2 ∂(muAlpha (1 / 2))) := by
    intro m hm leftRows hl_sz hl_bdd acc hacc1 hacc2
    obtain ⟨hk_nodup, hk_props⟩ := reflKIdxs_props hm
    rw [reflModeSet1_def]
    have hdisj_k : ((reflKIdxs m).toFinset : Set ℕ).PairwiseDisjoint
        (fun k ↦ (range ((19600 - m) / 2 + 1)).image (reflIdx1 k)) := by
      intro k1 _ k2 _ hne
      dsimp only [Function.onFun]
      rw [Finset.disjoint_left]
      intro x hx1 hx2
      rcases mem_image.1 hx1 with ⟨r1, _, rfl⟩
      rcases mem_image.1 hx2 with ⟨r2, _, heq⟩
      exact hne (reflIdx1_inj heq).1.symm
    rw [sum_biUnion hdisj_k, List.sum_toFinset _ hk_nodup]
    -- Induct on `ks : List ℕ` satisfying `hk_props`
    suffices hgen : ∀ (ks : List ℕ),
        (∀ k ∈ ks, k < 82 ∧ ((k : ℤ) - 40).natAbs = m) →
        ∀ (a0 : Array Int × Array Int), a0.1.size = 16128 → a0.2.size = 144 →
          let nCut := (19600 - m) / 2 + 1
          let fn := ks.foldl (fun acc2 k ↦
            [cre82, cim82].foldl (reflSingleArrStep nCut leftRows k) acc2) a0
          fn.1.size = 16128 ∧ fn.2.size = 144 ∧
            (∀ c < 16128, fn.1.getD c 0 = a0.1.getD c 0 +
              (ks.map fun k ↦
                getWideCoeff 16128 cre82 k c ^ 2 + getWideCoeff 16128 cim82 k c ^ 2).sum) ∧
            (∀ b2 < 144, a0.2.getD b2 0 ≤ fn.2.getD b2 0) ∧
            (∑ b2 ∈ range 144,
              weightedBinMass (1 / 2) u2 b2 *
                (((fn.2.getD b2 0 - a0.2.getD b2 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 272)) ≤
              (ks.map fun k ↦
                ∑ i₁ ∈ (range nCut).image (reflIdx1 k),
                  ∫ z₂, ‖condCoeff1 (99 / 100) i₁ F z₂‖ ^ 2 ∂(muAlpha (1 / 2))).sum) from
      hgen (reflKIdxs m) hk_props acc hacc1 hacc2
    intro ks; induction ks with
    | nil =>
      intro _ a0 hs1 hs2
      dsimp only [List.foldl, List.map, List.sum_nil]
      refine ⟨hs1, hs2, fun c _ ↦ by ring, fun _ _ ↦ le_rfl, ?_⟩
      simp
    | cons k ks ih =>
      intro hks a0 hs1 hs2
      dsimp only
      rw [List.foldl_cons, List.map_cons, List.sum_cons]
      obtain ⟨hk_lt, hk_abs⟩ := hks k List.mem_cons_self
      obtain ⟨h1_s1, h1_s2, h1_o, h1_p, h1_sum⟩ :=
        hmode_step m ((19600 - m) / 2 + 1) k hm rfl hk_lt hk_abs leftRows hl_sz hl_bdd a0
      obtain ⟨h2_s1, h2_s2, h2_o, h2_p, h2_sum⟩ :=
        ih (fun k' hk' ↦ hks k' (List.mem_cons_of_mem k hk')) _ h1_s1 h1_s2
      refine ⟨h2_s1, h2_s2, fun c hc ↦ ?_,
        fun b2 hb2 ↦ (h1_p b2 hb2).trans (h2_p b2 hb2), ?_⟩
      · rw [h2_o c hc, h1_o c hc, List.map_cons, List.sum_cons]; ring
      · have htel :
            (∑ b2 ∈ range 144,
              weightedBinMass (1 / 2) u2 b2 *
                ((((ks.foldl (fun acc2 k' ↦
                  [cre82, cim82].foldl (reflSingleArrStep ((19600 - m) / 2 + 1) leftRows k')
                    acc2) ([cre82, cim82].foldl
                      (reflSingleArrStep ((19600 - m) / 2 + 1) leftRows k) a0)).2.getD b2 0 -
                  a0.2.getD b2 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 272))) =
            (∑ b2 ∈ range 144,
              weightedBinMass (1 / 2) u2 b2 *
                (((([cre82, cim82].foldl
                    (reflSingleArrStep ((19600 - m) / 2 + 1) leftRows k) a0).2.getD b2 0 -
                  a0.2.getD b2 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 272))) +
            (∑ b2 ∈ range 144,
              weightedBinMass (1 / 2) u2 b2 *
                ((((ks.foldl (fun acc2 k' ↦
                  [cre82, cim82].foldl (reflSingleArrStep ((19600 - m) / 2 + 1) leftRows k')
                    acc2) ([cre82, cim82].foldl
                      (reflSingleArrStep ((19600 - m) / 2 + 1) leftRows k) a0)).2.getD b2 0 -
                  ([cre82, cim82].foldl
                    (reflSingleArrStep ((19600 - m) / 2 + 1) leftRows k) a0).2.getD b2 0 :
                    ℤ) : ℝ) / ((2 : ℝ) ^ 272))) := by
          rw [← sum_add_distrib]
          exact sum_congr rfl fun b2 _ ↦ by push_cast; ring
        rw [htel]
        exact add_le_add h1_sum h2_sum
  -- Fold over `idx ∈ List.range mList.length`
  have hpr_eq : pr =
      (List.range mList.length).foldl (fun acc idx ↦
        let m := mList.getD idx 0
        let nCut := (19600 - m) / 2 + 1
        let leftRows := lagOrders.getD idx #[]
        (reflKIdxs m).foldl (fun acc2 k ↦
          [cre82, cim82].foldl (reflSingleArrStep nCut leftRows k) acc2) acc)
        (Array.replicate 16128 0, Array.replicate 144 0) := by
    unfold pr reflTailOrigProjShard reflKIdxs reflSingleArrStep; rfl
  have houter : ∀ (n : ℕ), n ≤ mList.length →
      let cur := (List.range n).foldl (fun acc idx ↦
        let m := mList.getD idx 0
        let nCut := (19600 - m) / 2 + 1
        let leftRows := lagOrders.getD idx #[]
        (reflKIdxs m).foldl (fun acc2 k ↦
          [cre82, cim82].foldl (reflSingleArrStep nCut leftRows k) acc2) acc)
        (Array.replicate 16128 0, Array.replicate 144 0)
      cur.1.size = 16128 ∧ cur.2.size = 144 ∧
        (∀ c < 16128, cur.1.getD c 0 =
          (((mList.take n).flatMap reflKIdxs).map fun k ↦
            getWideCoeff 16128 cre82 k c ^ 2 + getWideCoeff 16128 cim82 k c ^ 2).sum) ∧
        (∀ b2 < 144, 0 ≤ cur.2.getD b2 0) ∧
        (∑ b2 ∈ range 144,
          weightedBinMass (1 / 2) u2 b2 * (((cur.2.getD b2 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 272)) ≤
          ((mList.take n).map fun m ↦
            ∑ i₁ ∈ reflModeSet1 m,
              ∫ z₂, ‖condCoeff1 (99 / 100) i₁ F z₂‖ ^ 2 ∂(muAlpha (1 / 2))).sum) := by
    intro n; induction n with
    | zero =>
      intro _
      simp [List.range_zero, Array.getD]
    | succ n ih =>
      intro hn
      have hn_lt : n < mList.length := hn
      obtain ⟨hs1, hs2, ho_prev, hp_nn, hp_sum⟩ := ih (Nat.le_of_lt hn_lt)
      rw [List.range_succ, List.foldl_append, List.foldl_cons, List.foldl_nil]
      set prev := (List.range n).foldl (fun acc idx ↦
        let m := mList.getD idx 0
        let nCut := (19600 - m) / 2 + 1
        let leftRows := lagOrders.getD idx #[]
        (reflKIdxs m).foldl (fun acc2 k ↦
          [cre82, cim82].foldl (reflSingleArrStep nCut leftRows k) acc2) acc)
        (Array.replicate 16128 0, Array.replicate 144 0)
      set m := mList.getD n 0
      have hm_mem : m ∈ mList := by
        dsimp [m]; rw [List.getD_eq_getElem?_getD, List.getElem?_eq_getElem hn_lt]; simp
      have hm_41 : m ≤ 41 := hm_le m hm_mem
      have hord_n : orders.getD n (0, 0) = (m, (19600 - m) / 2 + 1) := by
        rw [horders, List.getD_eq_getElem?_getD, List.getElem?_map,
          List.getElem?_eq_getElem hn_lt]
        dsimp [m]
        rw [List.getD_eq_getElem?_getD, List.getElem?_eq_getElem hn_lt]; rfl
      have hsp_n := hlag_spec n (hord_len.symm ▸ hn_lt)
      dsimp only at hsp_n
      rw [hord_n] at hsp_n
      obtain ⟨_, _, _, hl_sz, hl_rows⟩ := hsp_n
      have hl_bdd : ∀ r_i < (19600 - m) / 2 + 1, ∀ b1 < 112,
          |(((lagOrders.getD n #[]).getD r_i #[]).getD b1 0 : ℤ)| ≤ b58Int ∧
          |((((lagOrders.getD n #[]).getD r_i #[]).getD b1 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) -
            normLagBin (99 / 100) u1 m r_i b1| ≤ 1 / ((2 : ℝ) ^ 58) := by
        intro r_i hr b1 hb1
        obtain ⟨hb, he⟩ := (hl_rows r_i hr).2 b1 (by omega)
        rw [b58Int_eq]; exact ⟨hb, by norm_num at he ⊢; exact he⟩
      obtain ⟨hns1, hns2, hno, hnp_le, hnp_sum⟩ :=
        hklist_step m hm_41 (lagOrders.getD n #[]) hl_sz hl_bdd prev hs1 hs2
      have htake_succ : mList.take (n + 1) = mList.take n ++ [m] := by
        rw [List.take_add_one, List.getElem?_eq_getElem hn_lt, Option.toList_some]
        dsimp [m]; rw [List.getD_eq_getElem?_getD, List.getElem?_eq_getElem hn_lt]; rfl
      refine ⟨hns1, hns2, fun c hc ↦ ?_,
        fun b2 hb2 ↦ (hp_nn b2 hb2).trans (hnp_le b2 hb2), ?_⟩
      · rw [hno c hc, ho_prev c hc, htake_succ, List.flatMap_append, List.map_append,
          List.sum_append, List.flatMap_cons, List.flatMap_nil, List.append_nil]
      · rw [htake_succ, List.map_append, List.sum_append, List.map_cons, List.map_nil,
          List.sum_cons, List.sum_nil, add_zero]
        have htel :
            (∑ b2 ∈ range 144,
              weightedBinMass (1 / 2) u2 b2 *
                ((((reflKIdxs m).foldl (fun acc2 k ↦
                  [cre82, cim82].foldl (reflSingleArrStep ((19600 - m) / 2 + 1)
                    (lagOrders.getD n #[]) k) acc2) prev).2.getD b2 0 : ℤ) : ℝ) /
                  ((2 : ℝ) ^ 272)) =
            (∑ b2 ∈ range 144,
              weightedBinMass (1 / 2) u2 b2 *
                (((prev.2.getD b2 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 272))) +
            (∑ b2 ∈ range 144,
              weightedBinMass (1 / 2) u2 b2 *
                (((((reflKIdxs m).foldl (fun acc2 k ↦
                  [cre82, cim82].foldl (reflSingleArrStep ((19600 - m) / 2 + 1)
                    (lagOrders.getD n #[]) k) acc2) prev).2.getD b2 0 -
                  prev.2.getD b2 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 272))) := by
          rw [← sum_add_distrib]
          exact sum_congr rfl fun b2 _ ↦ by push_cast; ring
        have hrew :
            (∑ b2 ∈ range 144,
              weightedBinMass (1 / 2) u2 b2 *
                (((((reflKIdxs m).foldl (fun acc2 k ↦
                  [cre82, cim82].foldl (reflSingleArrStep ((19600 - m) / 2 + 1)
                    (lagOrders.getD n #[]) k) acc2) prev).2.getD b2 0 : ℤ) : ℝ) /
                  ((2 : ℝ) ^ 272))) =
            (∑ b2 ∈ range 144,
              weightedBinMass (1 / 2) u2 b2 *
                ((((reflKIdxs m).foldl (fun acc2 k ↦
                  [cre82, cim82].foldl (reflSingleArrStep ((19600 - m) / 2 + 1)
                    (lagOrders.getD n #[]) k) acc2) prev).2.getD b2 0 : ℤ) : ℝ) /
                  ((2 : ℝ) ^ 272)) := by
          exact sum_congr rfl fun b2 _ ↦ by ring
        rw [hrew, htel]
        exact add_le_add hp_sum hnp_sum
  obtain ⟨hs1, hs2, ho, hp_nn, hp_sum⟩ := houter mList.length le_rfl
  rw [List.take_length] at ho hp_sum
  rw [← hpr_eq] at hs1 hs2 ho hp_nn hp_sum
  refine ⟨hs1, hs2, fun c hc ↦ ⟨?_, ho c hc⟩, hp_nn, ?_⟩
  · rw [ho c hc]
    exact List.sum_nonneg fun x hx ↦ by
      rcases List.mem_map.1 hx with ⟨k, _, rfl⟩; positivity
  · have hdisj_m : (mList.toFinset : Set ℕ).PairwiseDisjoint reflModeSet1 := by
      intro m1 hm1 m2 hm2 hne
      dsimp only [Function.onFun]
      rw [Finset.disjoint_left]
      intro i₁ hi1 hi2
      rw [reflModeSet1_def] at hi1 hi2
      rcases mem_biUnion.1 hi1 with ⟨k1, hk1, hr1⟩
      rcases mem_biUnion.1 hi2 with ⟨k2, hk2, hr2⟩
      rcases mem_image.1 hr1 with ⟨r_1, _, rfl⟩
      rcases mem_image.1 hr2 with ⟨r_2, _, heq⟩
      obtain ⟨hkk, _⟩ := reflIdx1_inj heq
      rw [hkk] at hk2
      have a1 := ((reflKIdxs_props (hm_le m1 (List.mem_toFinset.1 hm1))).2 k1
        (List.mem_toFinset.1 hk1)).2
      have a2 := ((reflKIdxs_props (hm_le m2 (List.mem_toFinset.1 hm2))).2 k1
        (List.mem_toFinset.1 hk2)).2
      omega
    rw [sum_biUnion hdisj_m, List.sum_toFinset _ hm_nodup]
    exact hp_sum

private lemma reflKIdxs_range42_perm :
    ((List.range 42).flatMap reflKIdxs).Perm (List.range 82) := by
  have hnodup1 : ((List.range 42).flatMap reflKIdxs).Nodup := by decide
  have hnodup2 : (List.range 82).Nodup := List.nodup_range
  rw [List.perm_ext_iff_of_nodup hnodup1 hnodup2]
  intro k
  by_cases hk : k < 82
  · revert hk
    have hfin : ∀ k' : Fin 82,
        k'.val ∈ (List.range 42).flatMap reflKIdxs ↔ k'.val ∈ List.range 82 := by decide
    intro hk; exact hfin ⟨k, hk⟩
  · constructor
    · intro hmem
      rcases List.mem_flatMap.1 hmem with ⟨m, hm, hkm⟩
      have hm41 : m ≤ 41 := by rw [List.mem_range] at hm; omega
      exact (hk ((reflKIdxs_props hm41).2 k hkm).1).elim
    · intro hmem; rw [List.mem_range] at hmem; exact (hk hmem).elim

lemma reflModeSet1_deg_le {m : ℕ} (hm : m ≤ 41) :
    ∀ i₁ ∈ reflModeSet1 m, i₁.1 + i₁.2 ≤ 19600 := by
  intro i₁ hi
  rw [reflModeSet1_def] at hi
  rcases mem_biUnion.1 hi with ⟨k, hk, hr⟩
  rcases mem_image.1 hr with ⟨r_i, hr_i, rfl⟩
  rw [mem_range] at hr_i
  have habs := ((reflKIdxs_props hm).2 k (List.mem_toFinset.1 hk)).2
  have hsum := (reflIdx1_props k r_i).2.2
  omega

lemma reflModeSet1_disjoint {m1 m2 : ℕ} (h1 : m1 ≤ 41) (h2 : m2 ≤ 41) (hne : m1 ≠ m2) :
    Disjoint (reflModeSet1 m1) (reflModeSet1 m2) := by
  rw [Finset.disjoint_left]
  intro i₁ hi1 hi2
  rw [reflModeSet1_def] at hi1 hi2
  rcases mem_biUnion.1 hi1 with ⟨k1, hk1, hr1⟩
  rcases mem_biUnion.1 hi2 with ⟨k2, hk2, hr2⟩
  rcases mem_image.1 hr1 with ⟨r_1, _, rfl⟩
  rcases mem_image.1 hr2 with ⟨r_2, _, heq⟩
  obtain ⟨hkk, _⟩ := reflIdx1_inj heq
  rw [hkk] at hk2
  have a1 := ((reflKIdxs_props h1).2 k1 (List.mem_toFinset.1 hk1)).2
  have a2 := ((reflKIdxs_props h2).2 k1 (List.mem_toFinset.1 hk2)).2
  omega

/-- **Soundness of `reflWeightedOrigHi` & `reflWeightedProjLo`** (`verify_reflected_tail` in
`check.py`, lines 354–362): combines a complete `origTot` (`82`-mode sum) and `projTot`
(projection lower bound over `S₁`) with `xwRow, ywRow` (`normLagOrder58` at `(0, 1)`) to certify
`∫ ‖condRes1 (99/100) S₁ F u‖² ∂(muAlpha2 (99/100) (1/2))`. -/
theorem reflWeightedOrigProj_sound
    {u1 u2 lut1 lut2 : Array ℕ}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    (hu1_sz : u1.size - 1 = 112) (hu2_sz : u2.size - 1 = 144)
    {cre82 cim82 : Array Int}
    (hF1 : ∀ u, ‖scaledWideCellFn 54 u1 u2 lut1 lut2 82 40 cre82 cim82 u‖ ≤ 1)
    {S₁ : Finset (ℕ × ℕ)}
    {origTot projTot xwRow ywRow : Array Int}
    (horig : ∀ c < 16128, 0 ≤ origTot.getD c 0 ∧
      origTot.getD c 0 =
        ((List.range 82).map fun k ↦
          getWideCoeff 16128 cre82 k c ^ 2 + getWideCoeff 16128 cim82 k c ^ 2).sum)
    (hproj_nn : ∀ b2 < 144, 0 ≤ projTot.getD b2 0)
    (hproj_le :
      ∑ b2 ∈ range 144,
        weightedBinMass (1 / 2) u2 b2 * (((projTot.getD b2 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 272)) ≤
      ∑ i₁ ∈ S₁, ∫ z₂,
        ‖condCoeff1 (99 / 100) i₁ (scaledWideCellFn 54 u1 u2 lut1 lut2 82 40 cre82 cim82) z₂‖ ^ 2
        ∂(muAlpha (1 / 2)))
    (hxw : ∀ b1 < 112,
      |((xwRow.getD b1 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) - normLagBin (99 / 100) u1 0 0 b1| ≤
        1 / ((2 : ℝ) ^ 58))
    (hyw : ∀ b2 < 144,
      |((ywRow.getD b2 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) - normLagBin (1 / 2) u2 0 0 b2| ≤
        1 / ((2 : ℝ) ^ 58)) :
    let F := scaledWideCellFn 54 u1 u2 lut1 lut2 82 40 cre82 cim82
    ∫ u, ‖condRes1 (99 / 100) S₁ F u‖ ^ 2 ∂(muAlpha2 (99 / 100) (1 / 2)) ≤
      ((reflWeightedOrigHi xwRow ywRow origTot * ((2 : ℤ) ^ 58) -
          reflWeightedProjLo ywRow projTot : ℤ) : ℝ) / ((2 : ℝ) ^ 330) := by
  intro F
  have hα₁ : (0 : ℝ) < 99 / 100 := by norm_num
  have hα₂ : (0 : ℝ) < 1 / 2 := by norm_num
  have hFm : Measurable F :=
    measurable_scaledWideCellFn 54 u1 u2 lut1 lut2 82 40 cre82 cim82
  obtain ⟨_, _, hres_eq⟩ := integral_norm_condRes1_sq hα₁ hα₂ S₁ hFm hF1
  -- Upper bound on `∫ ‖F‖²`
  have hfull_eq := integral_norm_scaledWideCellFn_sq hα₁ hα₂ 54 hu1 hu2 hlut1 hlut2
    82 40 cre82 cim82
  dsimp only at hfull_eq
  have hfull_le :
      ∫ u, ‖F u‖ ^ 2 ∂(muAlpha2 (99 / 100) (1 / 2)) ≤
        ((reflWeightedOrigHi xwRow ywRow origTot : ℤ) : ℝ) / ((2 : ℝ) ^ 272) := by
    dsimp only [F]
    rw [hfull_eq, hu1_sz, hu2_sz]
    unfold reflWeightedOrigHi
    simp_rw [sumInt_eq_finset_sum]
    rw [Int.cast_sum, sum_div]
    refine sum_le_sum fun b1 hb1 ↦ ?_
    have hb1' : b1 < 112 := mem_range.1 hb1
    rw [Int.cast_sum, sum_div]
    refine sum_le_sum fun b2 hb2 ↦ ?_
    have hb2' : b2 < 144 := mem_range.1 hb2
    have hx_nn : 0 ≤ weightedBinMass (99 / 100) u1 b1 := by
      rw [← integral_norm_dyadBinAtom_sq hα₁ hu1 (hu1_sz.symm ▸ hb1') 0]
      exact integral_nonneg fun _ ↦ sq_nonneg _
    have hy_nn : 0 ≤ weightedBinMass (1 / 2) u2 b2 := by
      rw [← integral_norm_dyadBinAtom_sq hα₂ hu2 (hu2_sz.symm ▸ hb2') 0]
      exact integral_nonneg fun _ ↦ sq_nonneg _
    have hx_hi : weightedBinMass (99 / 100) u1 b1 ≤
        ((max 0 (xwRow.getD b1 0 + 1) : ℤ) : ℝ) / ((2 : ℝ) ^ 58) := by
      have he := hxw b1 hb1'
      rw [normLagBin_zero_zero_eq_mass hα₁ (hu1_sz.symm ▸ hb1')] at he
      have h1 : weightedBinMass (99 / 100) u1 b1 ≤
          (((xwRow.getD b1 0 + 1 : ℤ) : ℝ)) / ((2 : ℝ) ^ 58) := by
        push_cast; rw [add_div]; linarith [(abs_le.1 he).1]
      exact h1.trans (div_le_div_of_nonneg_right
        (Int.cast_le.2 (le_max_right 0 _)) (by positivity))
    have hy_hi : weightedBinMass (1 / 2) u2 b2 ≤
        ((max 0 (ywRow.getD b2 0 + 1) : ℤ) : ℝ) / ((2 : ℝ) ^ 58) := by
      have he := hyw b2 hb2'
      rw [normLagBin_zero_zero_eq_mass hα₂ (hu2_sz.symm ▸ hb2')] at he
      have h1 : weightedBinMass (1 / 2) u2 b2 ≤
          (((ywRow.getD b2 0 + 1 : ℤ) : ℝ)) / ((2 : ℝ) ^ 58) := by
        push_cast; rw [add_div]; linarith [(abs_le.1 he).1]
      exact h1.trans (div_le_div_of_nonneg_right
        (Int.cast_le.2 (le_max_right 0 _)) (by positivity))
    have hcell_eq :
        ∑ k ∈ range 82,
          (cellSliceReal 54 112 144 cre82 k b1 b2 ^ 2 +
            cellSliceReal 54 112 144 cim82 k b1 b2 ^ 2) =
        ((max 0 (origTot.getD (144 * b1 + b2) 0) : ℤ) : ℝ) / ((2 : ℝ) ^ 156) := by
      have hc_lt : 144 * b1 + b2 < 16128 := by omega
      obtain ⟨ho_nn, ho_eq⟩ := horig (144 * b1 + b2) hc_lt
      have hlist_eq_fin :
          ((List.range 82).map fun k ↦
            getWideCoeff 16128 cre82 k (144 * b1 + b2) ^ 2 +
              getWideCoeff 16128 cim82 k (144 * b1 + b2) ^ 2).sum =
          ∑ k ∈ range 82,
            (getWideCoeff 16128 cre82 k (144 * b1 + b2) ^ 2 +
              getWideCoeff 16128 cim82 k (144 * b1 + b2) ^ 2) := by
        rw [← List.sum_toFinset _ List.nodup_range, List.toFinset_range]
      rw [max_eq_right ho_nn, ho_eq, hlist_eq_fin, Int.cast_sum, sum_div]
      refine sum_congr rfl fun k _ ↦ ?_
      unfold cellSliceReal
      rw [ite_eq_left ⟨hb1', hb2'⟩, ite_eq_left ⟨hb1', hb2'⟩]
      push_cast
      have h156 : (2 : ℝ) ^ 156 = ((2 : ℝ) ^ (24 + 54)) ^ 2 := by norm_num
      rw [h156, div_pow, div_pow, add_div]
    rw [hcell_eq]
    have hcell_nn : 0 ≤ ((max 0 (origTot.getD (144 * b1 + b2) 0) : ℤ) : ℝ) / ((2 : ℝ) ^ 156) :=
      div_nonneg (by exact_mod_cast le_max_left 0 _) (by positivity)
    calc weightedBinMass (99 / 100) u1 b1 * weightedBinMass (1 / 2) u2 b2 *
            (((max 0 (origTot.getD (144 * b1 + b2) 0) : ℤ) : ℝ) / ((2 : ℝ) ^ 156))
        ≤ (((max 0 (xwRow.getD b1 0 + 1) : ℤ) : ℝ) / ((2 : ℝ) ^ 58)) *
            (((max 0 (ywRow.getD b2 0 + 1) : ℤ) : ℝ) / ((2 : ℝ) ^ 58)) *
            (((max 0 (origTot.getD (144 * b1 + b2) 0) : ℤ) : ℝ) / ((2 : ℝ) ^ 156)) :=
          mul_le_mul_of_nonneg_right (mul_le_mul hx_hi hy_hi hy_nn
            (div_nonneg (by exact_mod_cast le_max_left 0 _) (by positivity))) hcell_nn
      _ = ((max 0 (xwRow.getD b1 0 + 1) * max 0 (ywRow.getD b2 0 + 1) *
            max 0 (origTot.getD (144 * b1 + b2) 0) : ℤ) : ℝ) / ((2 : ℝ) ^ 272) := by
          have h272 : (2 : ℝ) ^ 272 = ((2 : ℝ) ^ 58) * ((2 : ℝ) ^ 58) * ((2 : ℝ) ^ 156) := by
            norm_num
          rw [h272]; push_cast; ring
  -- Lower bound on `∑ i₁ ∈ S₁, ∫ ‖condCoeff1‖²`
  have hlow_le :
      ((reflWeightedProjLo ywRow projTot : ℤ) : ℝ) / ((2 : ℝ) ^ 330) ≤
        ∑ i₁ ∈ S₁, ∫ z₂, ‖condCoeff1 (99 / 100) i₁ F z₂‖ ^ 2 ∂(muAlpha (1 / 2)) := by
    refine le_trans ?_ hproj_le
    unfold reflWeightedProjLo
    rw [sumInt_eq_finset_sum, Int.cast_sum, sum_div]
    refine sum_le_sum fun b2 hb2 ↦ ?_
    have hb2' : b2 < 144 := mem_range.1 hb2
    have hy_lo : ((max 0 (ywRow.getD b2 0 - 1) : ℤ) : ℝ) / ((2 : ℝ) ^ 58) ≤
        weightedBinMass (1 / 2) u2 b2 := by
      have hy_nn : 0 ≤ weightedBinMass (1 / 2) u2 b2 := by
        rw [← integral_norm_dyadBinAtom_sq hα₂ hu2 (hu2_sz.symm ▸ hb2') 0]
        exact integral_nonneg fun _ ↦ sq_nonneg _
      have he := hyw b2 hb2'
      rw [normLagBin_zero_zero_eq_mass hα₂ (hu2_sz.symm ▸ hb2')] at he
      have h1 : (((ywRow.getD b2 0 - 1 : ℤ) : ℝ)) / ((2 : ℝ) ^ 58) ≤
          weightedBinMass (1 / 2) u2 b2 := by
        push_cast; rw [sub_div]; linarith [(abs_le.1 he).2]
      rcases max_cases (0 : ℤ) (ywRow.getD b2 0 - 1) with ⟨h0, _⟩ | ⟨h1', _⟩
      · rw [h0, Int.cast_zero, zero_div]; exact hy_nn
      · rw [h1']; exact h1
    have hp_nn := hproj_nn b2 hb2'
    rw [max_eq_right hp_nn]
    have h330 : (2 : ℝ) ^ 330 = ((2 : ℝ) ^ 58) * ((2 : ℝ) ^ 272) := by norm_num
    rw [h330, Int.cast_mul, mul_div_mul_comm]
    exact mul_le_mul_of_nonneg_right hy_lo
      (div_nonneg (by exact_mod_cast hp_nn) (by positivity))
  rw [hres_eq]
  have hsplit330 :
      ((reflWeightedOrigHi xwRow ywRow origTot * ((2 : ℤ) ^ 58) -
          reflWeightedProjLo ywRow projTot : ℤ) : ℝ) / ((2 : ℝ) ^ 330) =
      ((reflWeightedOrigHi xwRow ywRow origTot : ℤ) : ℝ) / ((2 : ℝ) ^ 272) -
        ((reflWeightedProjLo ywRow projTot : ℤ) : ℝ) / ((2 : ℝ) ^ 330) := by
    have h330 : (2 : ℝ) ^ 330 = ((2 : ℝ) ^ 272) * ((2 : ℝ) ^ 58) := by norm_num
    rw [h330]; push_cast; ring
  rw [hsplit330]
  linarith

/-! ### 5. Quartic symmetric-power rotation & order-13 binomial moment head soundness -/

private lemma buildChooseLoop_spec (h : ℕ) :
    ∀ (rem u : ℕ) (prev : Array Int) (acc : Array (Array Int)),
      acc.size = u + 1 →
      (∀ v ≤ u, (acc.getD v #[]).size = h + 1 ∧
        ∀ j ≤ h, ((acc.getD v #[]).getD j 0) = (v.choose j : ℤ)) →
      (∀ j ≤ h, prev.getD j 0 = (u.choose j : ℤ)) →
      let out := buildChooseTable.loop h rem prev acc
      out.size = u + 1 + rem ∧
        ∀ v ≤ u + rem, (out.getD v #[]).size = h + 1 ∧
          ∀ j ≤ h, ((out.getD v #[]).getD j 0) = (v.choose j : ℤ)
  | 0, u, _, acc, hsz, hacc, _ => by
    unfold buildChooseTable.loop
    exact ⟨by omega, by simpa using hacc⟩
  | rem' + 1, u, prev, acc, hsz, hacc, hprev => by
    unfold buildChooseTable.loop
    set nxt : Array Int := Array.ofFn fun (jIdx : Fin (h + 1)) ↦
      let j := jIdx.val
      if j == 0 then 1 else prev.getD (j - 1) 0 + prev.getD j 0
    have hnxt_sz : nxt.size = h + 1 := by dsimp [nxt]; rw [Array.size_ofFn]
    have hnxt : ∀ j ≤ h, nxt.getD j 0 = ((u + 1).choose j : ℤ) := by
      intro j hj
      dsimp only [nxt]
      rw [array_ofFn_getD _ j 0 (Nat.lt_succ_of_le hj)]
      dsimp only
      cases j with
      | zero => simp
      | succ j' =>
        simp only [beq_iff_eq, Nat.add_eq_zero_iff, one_ne_zero, and_false, ↓reduceIte,
          Nat.add_sub_cancel]
        rw [hprev j' (by omega), hprev (j' + 1) hj, Nat.choose_succ_succ]
        push_cast; ring
    have hsz' : (acc.push nxt).size = (u + 1) + 1 := by rw [Array.size_push, hsz]
    have hacc' : ∀ v ≤ u + 1, ((acc.push nxt).getD v #[]).size = h + 1 ∧
        ∀ j ≤ h, (((acc.push nxt).getD v #[]).getD j 0) = (v.choose j : ℤ) := by
      intro v hv
      rcases Nat.le_iff_lt_or_eq.1 hv with hlt | rfl
      · rw [array_push_getD_lt_wide acc nxt #[] (by omega)]
        exact hacc v (by omega)
      · rw [array_push_getD_eq_wide acc nxt #[] hsz]
        exact ⟨hnxt_sz, hnxt⟩
    obtain ⟨hs_out, ha_out⟩ := buildChooseLoop_spec h rem' (u + 1) nxt (acc.push nxt)
      hsz' hacc' hnxt
    exact ⟨by dsimp only at hs_out ⊢; omega, fun v hv ↦ ha_out v (by omega)⟩

lemma buildChooseTable_spec (maxU h : ℕ) :
    (buildChooseTable maxU h).size = maxU ∧
      ∀ u < maxU, ((buildChooseTable maxU h).getD u #[]).size = h + 1 ∧
        ∀ j ≤ h, (((buildChooseTable maxU h).getD u #[]).getD j 0) = (u.choose j : ℤ) := by
  unfold buildChooseTable
  by_cases h0 : maxU = 0
  · subst h0; simp
  · have h0b : ¬((maxU == 0) = true) := by simp [h0]
    rw [ite_eq_right h0b]
    set row0 : Array Int :=
      Array.ofFn fun (jIdx : Fin (h + 1)) ↦ if jIdx.val == 0 then (1 : Int) else 0
    have hrow0_sz : row0.size = h + 1 := by dsimp [row0]; rw [Array.size_ofFn]
    have hrow0 : ∀ j ≤ h, row0.getD j 0 = ((0 : ℕ).choose j : ℤ) := by
      intro j hj
      dsimp only [row0]
      rw [array_ofFn_getD _ j 0 (Nat.lt_succ_of_le hj)]
      cases j <;> simp
    have hacc0 : ∀ v ≤ 0, ((#[row0].getD v #[]).size = h + 1) ∧
        ∀ j ≤ h, ((#[row0].getD v #[]).getD j 0) = (v.choose j : ℤ) := by
      intro v hv
      have hv0 : v = 0 := by omega
      subst hv0
      exact ⟨hrow0_sz, hrow0⟩
    obtain ⟨hsz, hacc⟩ := buildChooseLoop_spec h (maxU - 1) 0 row0 #[row0] rfl hacc0 hrow0
    have hsz' : (buildChooseTable.loop h (maxU - 1) row0 #[row0]).size = maxU := by
      have h1 : #[row0].size = 1 := rfl
      omega
    exact ⟨hsz', fun u hu ↦ hacc u (by omega)⟩

noncomputable def arrToPoly (m : ℕ) (arr : Array Int) : ℝ[X] :=
  ∑ j ∈ range m, C ((arr.getD j 0 : ℤ) : ℝ) * X ^ j

lemma coeff_arrToPoly (m : ℕ) (arr : Array Int) (j : ℕ) :
    (arrToPoly m arr).coeff j = if j < m then ((arr.getD j 0 : ℤ) : ℝ) else 0 := by
  unfold arrToPoly
  rw [finsetSum_coeff]
  have hterm : ∀ k ∈ range m,
      (C ((arr.getD k 0 : ℤ) : ℝ) * X ^ k).coeff j =
        if k = j then ((arr.getD k 0 : ℤ) : ℝ) else 0 := by
    intro k _
    rw [coeff_C_mul, coeff_X_pow]
    by_cases hkj : j = k
    · subst hkj; simp
    · have hjk : k ≠ j := Ne.symm hkj
      simp [hkj, hjk]
  rw [sum_congr rfl hterm, sum_ite_eq' (range m) j]
  by_cases hj : j < m
  · simp [hj]
  · simp [hj]

private lemma mulLinK_spec (a b : ℤ) (m : ℕ) (q : Array Int) :
    arrToPoly (m + 1) (mulLinK a b m q) =
      (C (a : ℝ) * X + C (b : ℝ)) * arrToPoly m q := by
  ext j
  rw [coeff_arrToPoly, add_mul, coeff_add, mul_assoc, coeff_C_mul, coeff_C_mul]
  have hX : (X * arrToPoly m q).coeff j =
      if 0 < j then (arrToPoly m q).coeff (j - 1) else 0 := by
    cases j with
    | zero => simp
    | succ j' => simp [coeff_X_mul]
  rw [hX]
  conv_rhs => rhs; rhs; rw [coeff_arrToPoly]
  by_cases hlt : j < m + 1
  · rw [ite_eq_left hlt]
    unfold mulLinK
    rw [array_ofFn_getD _ j 0 hlt]
    dsimp only
    by_cases hj0 : 0 < j
    · have hjm1 : j - 1 < m := by omega
      rw [ite_eq_left hj0, ite_eq_left hj0, coeff_arrToPoly, ite_eq_left hjm1]
      by_cases hjm : j < m
      · rw [ite_eq_left hjm, ite_eq_left hjm]; push_cast; ring
      · rw [ite_eq_right hjm, ite_eq_right hjm]; push_cast; ring
    · rw [ite_eq_right hj0, ite_eq_right hj0]
      by_cases hjm : j < m
      · rw [ite_eq_left hjm, ite_eq_left hjm]; push_cast; ring
      · rw [ite_eq_right hjm, ite_eq_right hjm]; push_cast; ring
  · rw [ite_eq_right hlt]
    have h1 : ¬(j < m) := by omega
    rw [ite_eq_right h1, mul_zero, add_zero]
    by_cases hj0 : 0 < j
    · rw [ite_eq_left hj0, coeff_arrToPoly, ite_eq_right (by omega), mul_zero]
    · rw [ite_eq_right hj0, mul_zero]

private lemma checkMulLinK_spec (a b : ℤ) (n : ℕ) (q p : Array Int)
    (hok : checkMulLinK a b n q p = true) :
    (C (a : ℝ) * X + C (b : ℝ)) * arrToPoly n q = arrToPoly (n + 1) p := by
  rw [← mulLinK_spec]
  unfold checkMulLinK at hok
  rw [List.all_eq_true] at hok
  ext j
  rw [coeff_arrToPoly, coeff_arrToPoly]
  by_cases hj : j < n + 1
  · rw [ite_eq_left hj, ite_eq_left hj]
    have hj_ok := hok j (List.mem_range.2 hj)
    dsimp only at hj_ok
    simp only [decide_eq_true_eq, beq_iff_eq] at hj_ok
    unfold mulLinK
    rw [array_ofFn_getD _ j 0 hj]
    dsimp only
    rw [hj_ok]
  · rw [ite_eq_right hj, ite_eq_right hj]

private lemma powLinLoopK_spec (a b : ℤ) :
    ∀ (rem step : ℕ) (cur : Array Int),
      arrToPoly (step + 1) cur = (C (a : ℝ) * X + C (b : ℝ)) ^ step →
      arrToPoly (step + rem + 1) (powLinLoopK a b rem step cur) =
        (C (a : ℝ) * X + C (b : ℝ)) ^ (step + rem)
  | 0, step, cur, hcur => by
    unfold powLinLoopK; simpa using hcur
  | rem' + 1, step, cur, hcur => by
    unfold powLinLoopK
    have hnxt : arrToPoly ((step + 1) + 1) (mulLinK a b (step + 1) cur) =
        (C (a : ℝ) * X + C (b : ℝ)) ^ (step + 1) := by
      rw [mulLinK_spec, hcur, pow_succ']
    have ih := powLinLoopK_spec a b rem' (step + 1) (mulLinK a b (step + 1) cur) hnxt
    simpa [Nat.add_assoc, Nat.add_comm 1 rem'] using ih

private lemma ivMulNonnegR_enclose {iv s : ℤ × ℤ} {x y : ℝ}
    (hx : (iv.1 : ℝ) ≤ x ∧ x ≤ (iv.2 : ℝ))
    (hy0 : 0 ≤ (s.1 : ℝ)) (hy : (s.1 : ℝ) ≤ y ∧ y ≤ (s.2 : ℝ)) :
    (((ivMulNonnegR iv s).1 : ℤ) : ℝ) ≤ x * y ∧
      x * y ≤ (((ivMulNonnegR iv s).2 : ℤ) : ℝ) := by
  have hy_nn : 0 ≤ y := hy0.trans hy.1
  have hs2_nn : 0 ≤ (s.2 : ℝ) := hy_nn.trans hy.2
  unfold ivMulNonnegR
  dsimp only
  constructor
  · split_ifs with h1
    · push_cast
      have hi1 : (0 : ℝ) ≤ (iv.1 : ℝ) := Int.cast_nonneg_iff.2 h1
      exact mul_le_mul hx.1 hy.1 hy0 (hi1.trans hx.1)
    · push_cast
      have hi1 : (iv.1 : ℝ) ≤ 0 := Int.cast_nonpos.2 (le_of_not_ge h1)
      calc (iv.1 : ℝ) * (s.2 : ℝ) ≤ (iv.1 : ℝ) * y :=
            mul_le_mul_of_nonpos_left hy.2 hi1
        _ ≤ x * y := mul_le_mul_of_nonneg_right hx.1 hy_nn
  · split_ifs with h2
    · push_cast
      have hi2 : (0 : ℝ) ≤ (iv.2 : ℝ) := Int.cast_nonneg_iff.2 h2
      exact mul_le_mul hx.2 hy.2 hy_nn hi2
    · push_cast
      have hi2 : (iv.2 : ℝ) ≤ 0 := Int.cast_nonpos.2 (le_of_not_ge h2)
      calc x * y ≤ (iv.2 : ℝ) * y := mul_le_mul_of_nonneg_right hx.2 hy_nn
        _ ≤ (iv.2 : ℝ) * (s.1 : ℝ) := mul_le_mul_of_nonpos_left hy.1 hi2

private lemma ivDivPos_enclose {m2 : ℤ × ℤ} {hLo hHi : ℤ} {M H : ℝ}
    (hhLo : 0 < hLo)
    (hM : (m2.1 : ℝ) ≤ M ∧ M ≤ (m2.2 : ℝ))
    (hH : (hLo : ℝ) ≤ H ∧ H ≤ (hHi : ℝ)) :
    let lo := if 0 ≤ m2.1 then m2.1 / hHi else -((-m2.1 + hLo - 1) / hLo)
    let hi := if 0 ≤ m2.2 then (m2.2 + hLo - 1) / hLo else -((-m2.2) / hHi)
    (lo : ℝ) ≤ M / H ∧ M / H ≤ (hi : ℝ) := by
  intro lo hi
  have hLoR : (0 : ℝ) < (hLo : ℝ) := Int.cast_pos.2 hhLo
  have hHR : 0 < H := hLoR.trans_le hH.1
  have hHiR : 0 < (hHi : ℝ) := hHR.trans_le hH.2
  have hhHi : 0 < hHi := Int.cast_pos.1 hHiR
  constructor
  · rw [le_div_iff₀ hHR]
    dsimp only [lo]
    split_ifs with h1
    · have hq_nn : 0 ≤ m2.1 / hHi := Int.ediv_nonneg h1 hhHi.le
      have hmul : (m2.1 / hHi) * hHi ≤ m2.1 := Int.ediv_mul_le m2.1 hhHi.ne'
      calc ((m2.1 / hHi : ℤ) : ℝ) * H
          ≤ ((m2.1 / hHi : ℤ) : ℝ) * (hHi : ℝ) :=
            mul_le_mul_of_nonneg_left hH.2 (Int.cast_nonneg_iff.2 hq_nn)
        _ ≤ (m2.1 : ℝ) := by exact_mod_cast hmul
        _ ≤ M := hM.1
    · set q : ℤ := (-m2.1 + hLo - 1) / hLo
      have hq_nn : 0 ≤ q := Int.ediv_nonneg (by omega) hhLo.le
      have hrem : hLo * q + (-m2.1 + hLo - 1) % hLo = -m2.1 + hLo - 1 :=
        Int.mul_ediv_add_emod (-m2.1 + hLo - 1) hLo
      have hmod_lt : (-m2.1 + hLo - 1) % hLo < hLo := Int.emod_lt_of_pos _ hhLo
      have hmul : (-q) * hLo ≤ m2.1 := by nlinarith
      calc ((-q : ℤ) : ℝ) * H
          ≤ ((-q : ℤ) : ℝ) * (hLo : ℝ) :=
            mul_le_mul_of_nonpos_left hH.1 (Int.cast_nonpos.2 (by linarith))
        _ ≤ (m2.1 : ℝ) := by exact_mod_cast hmul
        _ ≤ M := hM.1
  · rw [div_le_iff₀ hHR]
    dsimp only [hi]
    split_ifs with h2
    · set q : ℤ := (m2.2 + hLo - 1) / hLo
      have hq_nn : 0 ≤ q := Int.ediv_nonneg (by omega) hhLo.le
      have hrem : hLo * q + (m2.2 + hLo - 1) % hLo = m2.2 + hLo - 1 :=
        Int.mul_ediv_add_emod (m2.2 + hLo - 1) hLo
      have hmod_lt : (m2.2 + hLo - 1) % hLo < hLo := Int.emod_lt_of_pos _ hhLo
      have hmul : m2.2 ≤ q * hLo := by nlinarith
      calc M ≤ (m2.2 : ℝ) := hM.2
        _ ≤ ((q : ℤ) : ℝ) * (hLo : ℝ) := by exact_mod_cast hmul
        _ ≤ ((q : ℤ) : ℝ) * H :=
            mul_le_mul_of_nonneg_left hH.1 (Int.cast_nonneg_iff.2 hq_nn)
    · set q : ℤ := (-m2.2) / hHi
      have hq_nn : 0 ≤ q := Int.ediv_nonneg (by omega) hhHi.le
      have hmul : q * hHi ≤ -m2.2 := Int.ediv_mul_le (-m2.2) hhHi.ne'
      have hmul2 : m2.2 ≤ (-q) * hHi := by linarith
      calc M ≤ (m2.2 : ℝ) := hM.2
        _ ≤ ((-q : ℤ) : ℝ) * (hHi : ℝ) := by exact_mod_cast hmul2
        _ ≤ ((-q : ℤ) : ℝ) * H :=
            mul_le_mul_of_nonpos_left hH.2 (Int.cast_nonpos.2 (by omega))

/-- **Soundness of `directUSymGrade58`**: when `directUSymGrade58 cNum sNum hDen n = (true, U)`
(`ct = cNum / hDen`, `st = sNum / hDen`), `U` is `(n + 1) × (n + 1)` with every entry bounded by
`b58Int = 2 ^ 58` and within `1 / 2 ^ 58` of `uSym ct st n i j`. -/
theorem directUSymGrade58_sound {cNum sNum hDen n : ℕ} {U : Array (Array Int)}
    (hok : directUSymGrade58 cNum sNum hDen n = (true, U)) :
    let ct : ℝ := (cNum : ℝ) / (hDen : ℝ)
    let st : ℝ := (sNum : ℝ) / (hDen : ℝ)
    U.size = n + 1 ∧
      ∀ i ≤ n, (U.getD i #[]).size = n + 1 ∧
        ∀ j ≤ n,
          |((U.getD i #[]).getD j 0 : ℤ)| ≤ b58Int ∧
          |(((U.getD i #[]).getD j 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) - uSym ct st n i j| ≤
            1 / ((2 : ℝ) ^ 58) := by
  intro ct st
  unfold directUSymGrade58 at hok
  by_cases hn0 : n = 0
  · subst hn0
    simp only [beq_self_eq_true, ↓reduceIte, Prod.mk.injEq, decide_eq_true_eq] at hok
    obtain ⟨_, hU⟩ := hok
    subst hU
    refine ⟨rfl, fun i hi ↦ ?_⟩
    have hi0 : i = 0 := by omega
    subst hi0
    refine ⟨rfl, fun j hj ↦ ?_⟩
    have hj0 : j = 0 := by omega
    subst hj0
    have hu00 : uSym ct st 0 0 0 = 1 := by simp [uSym, bCoeff]
    have hget0 : ((#[#[b58Int]] : Array (Array Int)).getD 0 #[]).getD 0 0 = 2 ^ 58 := by
      simp [Array.getD, b58Int_eq]
    rw [hu00, hget0, b58Int_eq]
    constructor <;> norm_num
  · simp only [beq_iff_eq, hn0, ↓reduceIte] at hok
    set cZ : ℤ := Int.ofNat cNum
    set sZ : ℤ := Int.ofNat sNum
    set p0 := powLinLoopK cZ (-sZ) n 0 #[1]
    set chooseN := (buildChooseTable (n + 1) n).getD n #[]
    set hPow : ℕ := hDen ^ n
    set shDrop : ℕ := if 2304 < hPow.log2 then hPow.log2 - 2304 else 0
    set hShLo : ℤ := Int.ofNat (hPow >>> shDrop)
    set hShHi : ℤ := hShLo + 1
    set sqB : Array (ℤ × ℤ) := Array.ofFn fun (k : Fin (n + 1)) ↦
      let bk := (chooseN.getD k.val 1).toNat <<< 256
      let rt := Nat.sqrt bk
      (Int.ofNat rt, Int.ofNat (rt + 1))
    set invSqB : Array (ℤ × ℤ) := Array.ofFn fun (k : Fin (n + 1)) ↦
      let bk := (chooseN.getD k.val 1).toNat
      let num : ℕ := 1 <<< 4096
      let qLo := num / bk
      let qHi := (num + bk - 1) / bk
      (Int.ofNat (Nat.sqrt qLo), Int.ofNat (Nat.sqrt qHi + 1))
    set unit : ℤ := (2 : ℤ) ^ (128 + 2048 - 58)
    set divPow : ℤ := (2 : ℤ) ^ shDrop
    -- Extract `okInit = true` by observing `directUSymRowsLoop` propagates `okAcc == false`
    have hokAcc_true : ∀ (rem i : ℕ) (pCur : Array Int) (okA : Bool) (rows : Array (Array Int)),
        (directUSymRowsLoop n cZ sZ divPow hShLo hShHi unit sqB invSqB rem i pCur okA rows).1 =
          true → okA = true := by
      intro rem; induction rem with
      | zero => intro _ _ okA _ h; unfold directUSymRowsLoop at h; exact h
      | succ rem' ih =>
        intro i pCur okA rows h
        unfold directUSymRowsLoop at h
        dsimp only at h
        split_ifs at h with hr0
        · simp only [Bool.and_eq_true] at h; exact h.1
        · have h1 := ih _ _ _ _ h
          simp only [Bool.and_eq_true] at h1; exact h1.1.1
    have hokInit : 0 < cNum ∧ 0 < sNum ∧ 0 < hDen ∧ 0 < hShLo ∧ n ≤ 1920 := by
      have h1 := hokAcc_true (n + 1) 0 p0
        (decide (0 < cNum ∧ 0 < sNum ∧ 0 < hDen ∧ 0 < hShLo ∧ n ≤ 1920))
        (Array.mkEmpty (n + 1)) (congrArg Prod.fst hok)
      exact of_decide_eq_true h1
    obtain ⟨hc_pos, _, hh_pos, hhShLo_pos, _⟩ := hokInit
    -- `chooseN` matches `n.choose k`
    have hchN : ∀ k ≤ n, (chooseN.getD k 1).toNat = n.choose k := by
      intro k hk
      obtain ⟨hsz_row, hspec⟩ := (buildChooseTable_spec (n + 1) n).2 n (Nat.lt_succ_self n)
      have hk_lt : k < chooseN.size := by dsimp [chooseN]; omega
      have hget : chooseN.getD k 1 = chooseN.getD k 0 := by
        dsimp only [Array.getD]; rw [dite_eq_left hk_lt, dite_eq_left hk_lt]
      rw [hget, hspec k hk]; simp
    -- Enclosures of `sqB`, `invSqB`, and `[hShLo, hShHi]`
    have hsqB_enc : ∀ k ≤ n,
        0 ≤ ((sqB.getD k (0, 0)).1 : ℝ) ∧
        ((sqB.getD k (0, 0)).1 : ℝ) ≤ √(n.choose k : ℝ) * ((2 : ℝ) ^ 128) ∧
        √(n.choose k : ℝ) * ((2 : ℝ) ^ 128) ≤ ((sqB.getD k (0, 0)).2 : ℝ) := by
      intro k hk
      dsimp only [sqB]
      rw [array_ofFn_getD _ k (0, 0) (Nat.lt_succ_of_le hk)]
      dsimp only
      rw [hchN k hk, shiftLeft_eq_mul_pow]
      set bk := n.choose k * 2 ^ 256
      have h1 : Nat.sqrt bk * Nat.sqrt bk ≤ bk := Nat.sqrt_le bk
      have h2 : bk < (Nat.sqrt bk + 1) * (Nat.sqrt bk + 1) := Nat.lt_succ_sqrt bk
      have hbkR : √(bk : ℝ) = √(n.choose k : ℝ) * ((2 : ℝ) ^ 128) := by
        have hcast_bk : (bk : ℝ) = (n.choose k : ℝ) * (((2 : ℝ) ^ 128) ^ 2) := by
          dsimp only [bk]; push_cast; norm_num
        rw [hcast_bk, Real.sqrt_mul (Nat.cast_nonneg _), Real.sqrt_sq (by positivity)]
      simp only [Int.ofNat_eq_natCast, Int.cast_natCast]
      refine ⟨Nat.cast_nonneg _, ?_, ?_⟩
      · rw [← hbkR, ← Real.sqrt_sq (Nat.cast_nonneg _)]
        refine Real.sqrt_le_sqrt ?_
        rw [sq]; exact_mod_cast h1
      · rw [← hbkR]
        calc √(bk : ℝ) ≤ √(((Nat.sqrt bk + 1 : ℕ) : ℝ) ^ 2) :=
              Real.sqrt_le_sqrt (by rw [sq]; exact_mod_cast h2.le)
          _ = ((Nat.sqrt bk + 1 : ℕ) : ℝ) := Real.sqrt_sq (Nat.cast_nonneg _)
    have hinvSqB_enc : ∀ k ≤ n,
        0 ≤ ((invSqB.getD k (0, 0)).1 : ℝ) ∧
        ((invSqB.getD k (0, 0)).1 : ℝ) ≤ ((2 : ℝ) ^ 2048) / √(n.choose k : ℝ) ∧
        ((2 : ℝ) ^ 2048) / √(n.choose k : ℝ) ≤ ((invSqB.getD k (0, 0)).2 : ℝ) := by
      intro k hk
      dsimp only [invSqB]
      rw [array_ofFn_getD _ k (0, 0) (Nat.lt_succ_of_le hk)]
      dsimp only
      rw [hchN k hk, shiftLeft_eq_mul_pow, one_mul]
      set bk := n.choose k
      have hbk_pos : 0 < bk := Nat.choose_pos hk
      have hbkR_pos : (0 : ℝ) < (bk : ℝ) := Nat.cast_pos.2 hbk_pos
      set qLo := (2 ^ 4096) / bk
      set qHi := (2 ^ 4096 + bk - 1) / bk
      have hqLo : (qLo : ℝ) ≤ ((2 : ℝ) ^ 4096) / (bk : ℝ) := by
        rw [le_div_iff₀ hbkR_pos]
        exact_mod_cast Nat.div_mul_le_self (2 ^ 4096) bk
      have hqHi : ((2 : ℝ) ^ 4096) / (bk : ℝ) ≤ (qHi : ℝ) := by
        rw [div_le_iff₀ hbkR_pos]
        have hleN : 2 ^ 4096 ≤ qHi * bk := by
          dsimp only [qHi]
          have hdm := (Nat.div_add_mod (2 ^ 4096 + bk - 1) bk).symm
          have hmod := Nat.mod_lt (2 ^ 4096 + bk - 1) hbk_pos
          have hmul_comm : bk * ((2 ^ 4096 + bk - 1) / bk) =
              ((2 ^ 4096 + bk - 1) / bk) * bk := Nat.mul_comm _ _
          omega
        exact_mod_cast hleN
      have htarg : √(((2 : ℝ) ^ 4096) / (bk : ℝ)) = ((2 : ℝ) ^ 2048) / √(bk : ℝ) := by
        rw [Real.sqrt_div (by positivity),
          show ((2 : ℝ) ^ 4096) = ((2 : ℝ) ^ 2048) ^ 2 by norm_num,
          Real.sqrt_sq (by positivity)]
      simp only [Int.ofNat_eq_natCast, Int.cast_natCast]
      refine ⟨Nat.cast_nonneg _, ?_, ?_⟩
      · rw [← htarg]
        calc (Nat.sqrt qLo : ℝ) = √((Nat.sqrt qLo : ℝ) ^ 2) :=
              (Real.sqrt_sq (Nat.cast_nonneg _)).symm
          _ ≤ √(qLo : ℝ) := Real.sqrt_le_sqrt (by rw [sq]; exact_mod_cast Nat.sqrt_le qLo)
          _ ≤ √(((2 : ℝ) ^ 4096) / (bk : ℝ)) := Real.sqrt_le_sqrt hqLo
      · rw [← htarg]
        calc √(((2 : ℝ) ^ 4096) / (bk : ℝ)) ≤ √(qHi : ℝ) := Real.sqrt_le_sqrt hqHi
          _ ≤ √(((Nat.sqrt qHi + 1 : ℕ) : ℝ) ^ 2) :=
              Real.sqrt_le_sqrt (by rw [sq]; exact_mod_cast (Nat.lt_succ_sqrt qHi).le)
          _ = ((Nat.sqrt qHi + 1 : ℕ) : ℝ) := Real.sqrt_sq (Nat.cast_nonneg _)
    have hhSh_enc : (hShLo : ℝ) ≤ ((hDen : ℝ) ^ n) / (divPow : ℝ) ∧
        ((hDen : ℝ) ^ n) / (divPow : ℝ) ≤ (hShHi : ℝ) := by
      have hd_pos : (0 : ℝ) < (divPow : ℝ) := by dsimp [divPow]; positivity
      have hd_eq : (divPow : ℝ) = (2 : ℝ) ^ shDrop := by dsimp [divPow]; push_cast; rfl
      rw [hd_eq] at hd_pos ⊢
      dsimp only [hShLo, hShHi, hPow]
      rw [shiftRight_eq_div_pow]
      set q := (hDen ^ n) / (2 ^ shDrop)
      have h1 : q * 2 ^ shDrop ≤ hDen ^ n := Nat.div_mul_le_self _ _
      have h2 : hDen ^ n ≤ (q + 1) * 2 ^ shDrop := by
        have hlt := Nat.lt_div_mul_add (a := hDen ^ n) (Nat.pow_pos (by decide : 0 < 2) (n := shDrop))
        rw [← Nat.succ_mul] at hlt
        exact hlt.le
      simp only [Int.ofNat_eq_natCast]
      constructor
      · rw [le_div_iff₀ hd_pos]; exact_mod_cast h1
      · rw [div_le_iff₀ hd_pos]; exact_mod_cast h2
    -- Single-entry soundness for `i ≤ j ≤ n`
    have hentry_sound : ∀ {i j : ℕ} (hi : i ≤ n) (hj : j ≤ n) (pij : ℤ),
        (pij : ℝ) = ((hDen : ℝ) ^ n) * bCoeff ct (-st) st ct (n - i) i j →
        let pr := directUSymEntry58 divPow hShLo hShHi unit
          (sqB.getD i (0, 0)) (invSqB.getD j (0, 0)) pij
        pr.1 = true →
          |pr.2| ≤ b58Int ∧
            |((pr.2 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) - uSym ct st n i j| ≤ 1 / ((2 : ℝ) ^ 58) := by
      intro i j hi hj pij hpij pr hpr
      have hd_pos : 0 < divPow := by dsimp [divPow]; positivity
      have hdR_pos : (0 : ℝ) < (divPow : ℝ) := Int.cast_pos.2 hd_pos
      have hp_iv : (((pij / divPow, pij / divPow + 1).1 : ℤ) : ℝ) ≤ (pij : ℝ) / (divPow : ℝ) ∧
          (pij : ℝ) / (divPow : ℝ) ≤ (((pij / divPow, pij / divPow + 1).2 : ℤ) : ℝ) := by
        dsimp only
        constructor
        · rw [le_div_iff₀ hdR_pos]; exact_mod_cast Int.ediv_mul_le pij hd_pos.ne'
        · rw [div_le_iff₀ hdR_pos]
          have hrem := Int.mul_ediv_add_emod pij divPow
          have hmod := Int.emod_lt_of_pos pij hd_pos
          have hleZ : pij ≤ (pij / divPow + 1) * divPow := by nlinarith
          exact_mod_cast hleZ
      obtain ⟨hsi0, hsi1, hsi2⟩ := hsqB_enc i hi
      obtain ⟨hij0, hij1, hij2⟩ := hinvSqB_enc j hj
      have hm1 := ivMulNonnegR_enclose hp_iv hsi0 ⟨hsi1, hsi2⟩
      have hm2 := ivMulNonnegR_enclose hm1 hij0 ⟨hij1, hij2⟩
      have hdiv_iv := ivDivPos_enclose hhShLo_pos hm2 hhSh_enc
      -- Relate `M / H` to `uSym ct st n i j * (2^58 * unit)`
      have hMH_eq :
          (((pij : ℝ) / (divPow : ℝ)) * (√(n.choose i : ℝ) * ((2 : ℝ) ^ 128)) *
            (((2 : ℝ) ^ 2048) / √(n.choose j : ℝ))) /
            (((hDen : ℝ) ^ n) / (divPow : ℝ)) =
          uSym ct st n i j * (((2 : ℝ) ^ 58) * (unit : ℝ)) := by
        have hhR : (0 : ℝ) < (hDen : ℝ) ^ n := pow_pos (Nat.cast_pos.2 hh_pos) n
        have hcj_pos : (0 : ℝ) < √(n.choose j : ℝ) :=
          Real.sqrt_pos.2 (Nat.cast_pos.2 (Nat.choose_pos hj))
        unfold uSym
        rw [ite_eq_left ⟨hi, hj⟩, Real.sqrt_div (Nat.cast_nonneg _), hpij]
        have hu_eq : (unit : ℝ) = (2 : ℝ) ^ 2118 := by dsimp [unit]; push_cast; norm_num
        rw [hu_eq]
        field_simp [hdR_pos.ne', hhR.ne', hcj_pos.ne']
      rw [hMH_eq] at hdiv_iv
      unfold pr directUSymEntry58 at hpr ⊢
      dsimp only at hpr ⊢
      rw [decide_eq_true_eq] at hpr
      obtain ⟨hk_lo, hk_hi, hlo_k, hhi_k⟩ := hpr
      refine ⟨abs_le.2 ⟨hk_lo, hk_hi⟩, ?_⟩
      set k := ((if 0 ≤ (ivMulNonnegR (ivMulNonnegR (pij / divPow, pij / divPow + 1)
          (sqB.getD i (0, 0))) (invSqB.getD j (0, 0))).1 then _ else _) +
        (if 0 ≤ (ivMulNonnegR (ivMulNonnegR (pij / divPow, pij / divPow + 1)
          (sqB.getD i (0, 0))) (invSqB.getD j (0, 0))).2 then _ else _) + unit) / (2 * unit)
      have huR_pos : (0 : ℝ) < (unit : ℝ) := by dsimp [unit]; positivity
      have hloR : (((k - 1) * unit : ℤ) : ℝ) ≤
          uSym ct st n i j * (((2 : ℝ) ^ 58) * (unit : ℝ)) :=
        (Int.cast_le.2 hlo_k).trans hdiv_iv.1
      have hhiR : uSym ct st n i j * (((2 : ℝ) ^ 58) * (unit : ℝ)) ≤
          (((k + 1) * unit : ℤ) : ℝ) :=
        hdiv_iv.2.trans (Int.cast_le.2 hhi_k)
      push_cast at hloR hhiR
      have h1 : (k : ℝ) - 1 ≤ uSym ct st n i j * ((2 : ℝ) ^ 58) :=
        le_of_mul_le_mul_right (by linarith) huR_pos
      have h2 : uSym ct st n i j * ((2 : ℝ) ^ 58) ≤ (k : ℝ) + 1 :=
        le_of_mul_le_mul_right (by linarith) huR_pos
      have hB : (0 : ℝ) < (2 : ℝ) ^ 58 := by positivity
      have hdiff : ((k : ℝ) / ((2 : ℝ) ^ 58) - uSym ct st n i j) =
          ((k : ℝ) - uSym ct st n i j * ((2 : ℝ) ^ 58)) / ((2 : ℝ) ^ 58) := by
        field_simp [hB.ne']
      rw [hdiff, abs_div, abs_of_pos hB, div_le_div_iff_of_pos_right hB, abs_le]
      exact ⟨by linarith, by linarith⟩
    -- Relate `(C cZ * X - C sZ)^{n - i} * (C sZ * X + C cZ)^i` to `hDen^n * bCoeff`
    have hpoly_coeff : ∀ {i : ℕ} (hi : i ≤ n) (pCur : Array Int),
        arrToPoly (n + 1) pCur =
          (C (cZ : ℝ) * X + C ((-sZ : ℤ) : ℝ)) ^ (n - i) *
            (C (sZ : ℝ) * X + C (cZ : ℝ)) ^ i →
        ∀ j ≤ n, (pCur.getD j 0 : ℝ) =
          ((hDen : ℝ) ^ n) * bCoeff ct (-st) st ct (n - i) i j := by
      intro i hi pCur hpCur j hj
      have hc := congrArg (fun P : ℝ[X] ↦ P.coeff j) hpCur
      rw [coeff_arrToPoly, ite_eq_left (Nat.lt_succ_of_le hj)] at hc
      rw [hc]
      have hhR_ne : (hDen : ℝ) ≠ 0 := (Nat.cast_pos.2 hh_pos).ne'
      have hcZ_eq : (cZ : ℝ) = (hDen : ℝ) * ct := by
        dsimp [cZ, ct]; simp only [Int.cast_natCast]; field_simp [hhR_ne]
      have hsZ_eq : (sZ : ℝ) = (hDen : ℝ) * st := by
        dsimp [sZ, st]; simp only [Int.cast_natCast]; field_simp [hhR_ne]
      have hneg_sZ : ((-sZ : ℤ) : ℝ) = (hDen : ℝ) * (-st) := by
        push_cast; rw [hsZ_eq]; ring
      have hlin1 : C (cZ : ℝ) * X + C ((-sZ : ℤ) : ℝ) =
          C (hDen : ℝ) * (C ct * X - C st) := by
        rw [hcZ_eq, hneg_sZ]; simp only [map_mul, map_neg]; ring
      have hlin2 : C (sZ : ℝ) * X + C (cZ : ℝ) =
          C (hDen : ℝ) * (C st * X + C ct) := by
        rw [hcZ_eq, hsZ_eq]; simp only [map_mul]; ring
      have hP_eq : (C (cZ : ℝ) * X + C ((-sZ : ℤ) : ℝ)) ^ (n - i) *
            (C (sZ : ℝ) * X + C (cZ : ℝ)) ^ i =
          C ((hDen : ℝ) ^ n) * bPoly ct st (n - i) i := by
        rw [hlin1, hlin2, mul_pow, mul_pow, ← C_pow, ← C_pow]
        unfold bPoly
        have hpow_n : (hDen : ℝ) ^ (n - i) * (hDen : ℝ) ^ i = (hDen : ℝ) ^ n := by
          rw [← pow_add, Nat.sub_add_cancel hi]
        calc (C ((hDen : ℝ) ^ (n - i)) * (C ct * X - C st) ^ (n - i)) *
                (C ((hDen : ℝ) ^ i) * (C st * X + C ct) ^ i)
            = (C ((hDen : ℝ) ^ (n - i)) * C ((hDen : ℝ) ^ i)) *
                ((C ct * X - C st) ^ (n - i) * (C st * X + C ct) ^ i) := by ring
          _ = C ((hDen : ℝ) ^ n) * ((C ct * X - C st) ^ (n - i) * (C st * X + C ct) ^ i) := by
              rw [← map_mul, hpow_n]
      rw [hP_eq, coeff_C_mul, coeff_bPoly_eq_bCoeff]
    -- Polynomial invariant for `p0`
    have hp0_poly : arrToPoly (n + 1) p0 =
        (C (cZ : ℝ) * X + C ((-sZ : ℤ) : ℝ)) ^ (n - 0) *
          (C (sZ : ℝ) * X + C (cZ : ℝ)) ^ 0 := by
      rw [Nat.sub_zero, pow_zero, mul_one]
      have h1 : arrToPoly 1 (#[(1 : ℤ)]) = (C (cZ : ℝ) * X + C ((-sZ : ℤ) : ℝ)) ^ 0 := by
        ext j
        rw [coeff_arrToPoly, pow_zero, coeff_one]
        by_cases hj0 : j = 0
        · subst hj0; simp [Array.getD]
        · have hnot : ¬(j < 1) := by omega
          simp [hnot, hj0]
      simpa [p0] using powLinLoopK_spec cZ (-sZ) n 0 #[1] h1
    -- Nonzero linear factor `C cZ * X + C (-sZ) ≠ 0`
    have hlin_ne : (C (cZ : ℝ) * X + C ((-sZ : ℤ) : ℝ)) ≠ 0 := by
      intro h0
      have hc1 := congrArg (fun P : ℝ[X] ↦ P.coeff 1) h0
      simp only [coeff_add, coeff_C_mul, coeff_X_one, mul_one, coeff_C_of_ne_zero one_ne_zero,
        add_zero, coeff_zero] at hc1
      have : (0 : ℝ) < (cZ : ℝ) := by dsimp [cZ]; exact_mod_cast hc_pos
      linarith
    -- Induction over `directUSymRowsLoop`
    have hrows_loop : ∀ (rem i : ℕ), i + rem = n + 1 →
        ∀ (pCur : Array Int) (okA : Bool) (rows : Array (Array Int)),
          rows.size = i →
          (∀ r < i, (rows.getD r #[]).size = n + 1 ∧
            ∀ j ≤ n,
              |((rows.getD r #[]).getD j 0 : ℤ)| ≤ b58Int ∧
              |(((rows.getD r #[]).getD j 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) -
                uSym ct st n r j| ≤ 1 / ((2 : ℝ) ^ 58)) →
          arrToPoly (n + 1) pCur =
            (C (cZ : ℝ) * X + C ((-sZ : ℤ) : ℝ)) ^ (n - i) *
              (C (sZ : ℝ) * X + C (cZ : ℝ)) ^ i →
          ∀ {UOut : Array (Array Int)},
            directUSymRowsLoop n cZ sZ divPow hShLo hShHi unit sqB invSqB
              rem i pCur okA rows = (true, UOut) →
            UOut.size = n + 1 ∧
              ∀ r ≤ n, (UOut.getD r #[]).size = n + 1 ∧
                ∀ j ≤ n,
                  |((UOut.getD r #[]).getD j 0 : ℤ)| ≤ b58Int ∧
                  |(((UOut.getD r #[]).getD j 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) -
                    uSym ct st n r j| ≤ 1 / ((2 : ℝ) ^ 58) := by
      intro rem; induction rem with
      | zero =>
        intro i hi_eq _ _ rows hsz hrows _ UOut hloop
        unfold directUSymRowsLoop at hloop
        simp only [Prod.mk.injEq] at hloop
        rcases hloop with ⟨_, rfl⟩
        exact ⟨by omega, fun r hr ↦ hrows r (by omega)⟩
      | succ rem' ih =>
        intro i hi_eq pCur okA rows hsz hrows hpCur UOut hloop
        have hi_le : i ≤ n := by omega
        unfold directUSymRowsLoop at hloop
        dsimp only at hloop
        set pairs : Array (Bool × ℤ) := Array.ofFn fun (jIdx : Fin (n + 1)) ↦
          let j := jIdx.val
          if j < i then (true, (rows.getD j #[]).getD i 0)
          else directUSymEntry58 divPow hShLo hShHi unit (sqB.getD i (0, 0))
            (invSqB.getD j (0, 0)) (pCur.getD j 0)
        set okRow := (List.range (n + 1)).all fun j ↦ (pairs.getD j (false, 0)).1
        set row := Array.ofFn fun (jIdx : Fin (n + 1)) ↦ (pairs.getD jIdx.val (false, 0)).2
        have hrow_spec : okRow = true →
            row.size = n + 1 ∧
              ∀ j ≤ n,
                |(row.getD j 0 : ℤ)| ≤ b58Int ∧
                |((row.getD j 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) - uSym ct st n i j| ≤
                  1 / ((2 : ℝ) ^ 58) := by
          intro hokR
          refine ⟨by dsimp [row]; rw [Array.size_ofFn], fun j hj ↦ ?_⟩
          have hj_lt : j < n + 1 := Nat.lt_succ_of_le hj
          have hj_ok := List.all_eq_true.1 hokR j (List.mem_range.2 hj_lt)
          dsimp only [row, pairs] at hj_ok ⊢
          rw [array_ofFn_getD _ j 0 hj_lt, array_ofFn_getD _ j (false, 0) hj_lt]
          rw [array_ofFn_getD _ j (false, 0) hj_lt] at hj_ok
          dsimp only at hj_ok ⊢
          by_cases hji : j < i
          · simp only [hji, ↓reduceIte]
            rw [uSym_symm ct st n i j]
            exact (hrows j hji).2 i hi_le
          · simp only [hji, ↓reduceIte] at hj_ok ⊢
            exact hentry_sound hi_le hj (pCur.getD j 0) (hpoly_coeff hi_le pCur hpCur j hj) hj_ok
        have hrows'_spec : okRow = true →
            (rows.push row).size = i + 1 ∧
              ∀ r < i + 1, ((rows.push row).getD r #[]).size = n + 1 ∧
                ∀ j ≤ n,
                  |(((rows.push row).getD r #[]).getD j 0 : ℤ)| ≤ b58Int ∧
                  |((((rows.push row).getD r #[]).getD j 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) -
                    uSym ct st n r j| ≤ 1 / ((2 : ℝ) ^ 58) := by
          intro hokR
          refine ⟨by rw [Array.size_push, hsz], fun r hr ↦ ?_⟩
          rcases Nat.lt_succ_iff_lt_or_eq.1 hr with hlt | rfl
          · rw [array_push_getD_lt_wide rows row #[] (by omega)]
            exact hrows r hlt
          · rw [array_push_getD_eq_wide rows row #[] hsz]
            exact hrow_spec hokR
        by_cases hr0 : rem' == 0
        · simp only [hr0, ↓reduceIte, Prod.mk.injEq, Bool.and_eq_true] at hloop
          have hr0' : rem' = 0 := beq_iff_eq.1 hr0
          subst hr0'
          rcases hloop with ⟨⟨_, hokR⟩, rfl⟩
          obtain ⟨hsz', hr'⟩ := hrows'_spec hokR
          exact ⟨by omega, fun r hr ↦ hr' r (by omega)⟩
        · simp only [hr0, Bool.false_eq_true, ↓reduceIte] at hloop
          have hr_pos : 0 < rem' := Nat.pos_of_ne_zero (by simpa using hr0)
          have hi_lt : i < n := by omega
          have hok_all := hokAcc_true rem' (i + 1) _ _ _ (congrArg Prod.fst hloop)
          simp only [Bool.and_eq_true] at hok_all
          obtain ⟨⟨_, hokR⟩, hokDiv⟩ := hok_all
          obtain ⟨hsz', hr'⟩ := hrows'_spec hokR
          set qArr := synthDivLinK cZ sZ pCur n 0 0 (Array.mkEmpty n)
          have hq_mul := checkMulLinK_spec cZ (-sZ) n qArr pCur hokDiv
          have hsub_i : n - i = (n - (i + 1)) + 1 := by omega
          have hp_fac : arrToPoly (n + 1) pCur =
              (C (cZ : ℝ) * X + C ((-sZ : ℤ) : ℝ)) *
                ((C (cZ : ℝ) * X + C ((-sZ : ℤ) : ℝ)) ^ (n - (i + 1)) *
                  (C (sZ : ℝ) * X + C (cZ : ℝ)) ^ i) := by
            rw [hpCur, hsub_i, pow_succ']; ring
          have hq_poly : arrToPoly n qArr =
              (C (cZ : ℝ) * X + C ((-sZ : ℤ) : ℝ)) ^ (n - (i + 1)) *
                (C (sZ : ℝ) * X + C (cZ : ℝ)) ^ i :=
            mul_left_cancel₀ hlin_ne (hq_mul.trans hp_fac)
          have hpNext : arrToPoly (n + 1) (mulLinK sZ cZ n qArr) =
              (C (cZ : ℝ) * X + C ((-sZ : ℤ) : ℝ)) ^ (n - (i + 1)) *
                (C (sZ : ℝ) * X + C (cZ : ℝ)) ^ (i + 1) := by
            rw [mulLinK_spec, hq_poly, pow_succ']; ring
          exact ih (i + 1) (by omega) _ _ _ hsz' hr' hpNext hloop
    exact hrows_loop (n + 1) 0 (by omega) p0 _ (Array.mkEmpty (n + 1)) rfl
      (fun _ hr ↦ (Nat.not_lt_zero _ hr).elim) hp0_poly hok

private lemma directUSymGrade58_zero_snd (cNum sNum hDen : ℕ) :
    (directUSymGrade58 cNum sNum hDen 0).2 = #[#[b58Int]] := rfl

attribute [local irreducible] directUSymGrade58

lemma isqrtSplitRow_spec {n : ℕ} (hn : 0 < n) :
    (isqrtSplitRow n).size = n + 1 ∧
      ∀ k ≤ n,
        0 ≤ (isqrtSplitRow n).getD k 0 ∧
          (isqrtSplitRow n).getD k 0 ≤ b58Int ∧
          |(((isqrtSplitRow n).getD k 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) - rSplit n k| ≤
            1 / ((2 : ℝ) ^ 58) := by
  have hn0 : n ≠ 0 := hn.ne'
  unfold isqrtSplitRow
  simp only [beq_iff_eq, hn0, ↓reduceIte]
  refine ⟨Array.size_ofFn, fun k hk ↦ ?_⟩
  rw [array_ofFn_getD _ k 0 (Nat.lt_succ_of_le hk)]
  dsimp only
  set q := (2 ^ 116 * k) / n
  set rt := Nat.sqrt q
  have hq_le : q ≤ 2 ^ 116 := by
    have h1 : 2 ^ 116 * k ≤ 2 ^ 116 * n := Nat.mul_le_mul_left _ hk
    exact (Nat.div_le_div_right h1).trans_eq (Nat.mul_div_cancel _ hn)
  have hrt_le : rt ≤ 2 ^ 58 := by
    have hsq : rt * rt ≤ 2 ^ 58 * 2 ^ 58 :=
      (Nat.sqrt_le q).trans (hq_le.trans_eq (by decide))
    exact Nat.mul_self_le_mul_self_iff.1 hsq
  simp only [Int.ofNat_eq_natCast]
  refine ⟨Nat.cast_nonneg rt, by rw [b58Int_eq]; exact_mod_cast hrt_le, ?_⟩
  unfold rSplit
  rw [ite_eq_left ⟨hn, hk⟩]
  have hnR : (0 : ℝ) < (n : ℝ) := Nat.cast_pos.2 hn
  have hqLo : (q : ℝ) ≤ (((2 : ℝ) ^ 116) * (k : ℝ)) / (n : ℝ) := by
    rw [le_div_iff₀ hnR]; exact_mod_cast Nat.div_mul_le_self (2 ^ 116 * k) n
  have hqHi : (((2 : ℝ) ^ 116) * (k : ℝ)) / (n : ℝ) ≤ ((q + 1 : ℕ) : ℝ) := by
    rw [div_le_iff₀ hnR]
    have hlt := Nat.lt_div_mul_add (a := 2 ^ 116 * k) hn
    rw [← Nat.succ_mul] at hlt
    exact_mod_cast hlt.le
  have htarg : √((((2 : ℝ) ^ 116) * (k : ℝ)) / (n : ℝ)) =
      ((2 : ℝ) ^ 58) * √((k : ℝ) / (n : ℝ)) := by
    rw [mul_div_assoc, Real.sqrt_mul (by positivity),
      show ((2 : ℝ) ^ 116) = ((2 : ℝ) ^ 58) ^ 2 by norm_num,
      Real.sqrt_sq (by positivity)]
  have hlo : (rt : ℝ) ≤ ((2 : ℝ) ^ 58) * √((k : ℝ) / (n : ℝ)) := by
    rw [← htarg]
    calc (rt : ℝ) = √((rt : ℝ) ^ 2) := (Real.sqrt_sq (Nat.cast_nonneg _)).symm
      _ ≤ √(q : ℝ) := Real.sqrt_le_sqrt (by rw [sq]; exact_mod_cast Nat.sqrt_le q)
      _ ≤ √((((2 : ℝ) ^ 116) * (k : ℝ)) / (n : ℝ)) := Real.sqrt_le_sqrt hqLo
  have hhi : ((2 : ℝ) ^ 58) * √((k : ℝ) / (n : ℝ)) ≤ (rt : ℝ) + 1 := by
    rw [← htarg]
    have hsq_rt : q + 1 ≤ (rt + 1) * (rt + 1) := Nat.lt_succ_sqrt q
    calc √((((2 : ℝ) ^ 116) * (k : ℝ)) / (n : ℝ))
        ≤ √((q + 1 : ℕ) : ℝ) := Real.sqrt_le_sqrt hqHi
      _ ≤ √(((rt + 1 : ℕ) : ℝ) ^ 2) :=
          Real.sqrt_le_sqrt (by rw [sq]; exact_mod_cast hsq_rt)
      _ = (rt : ℝ) + 1 := by rw [Real.sqrt_sq (Nat.cast_nonneg _)]; push_cast; ring
  rw [Int.cast_natCast]
  have hB : (0 : ℝ) < (2 : ℝ) ^ 58 := by positivity
  have hdiff : (rt : ℝ) / ((2 : ℝ) ^ 58) - √((k : ℝ) / (n : ℝ)) =
      ((rt : ℝ) - ((2 : ℝ) ^ 58) * √((k : ℝ) / (n : ℝ))) / ((2 : ℝ) ^ 58) := by
    field_simp [hB.ne']
  rw [hdiff, abs_div, abs_of_pos hB, div_le_div_iff_of_pos_right hB, abs_le]
  exact ⟨by linarith, by linarith⟩

lemma fastAdvanceStep_eq_dyadicAdvance (cInt sInt : ℤ) (n : ℕ) (prev : Array (Array Int)) :
    let out := fastAdvanceStep cInt sInt n prev
    let roots := fun k ↦ (isqrtSplitRow n).getD k 0
    let prevFn := fun p q ↦ (prev.getD p #[]).getD q 0
    out.size = n + 1 ∧
      ∀ i ≤ n, (out.getD i #[]).size = n + 1 ∧
        ∀ j ≤ n,
          ((out.getD i #[]).getD j 0 : ℤ) =
            dyadicAdvance b58Int cInt sInt n roots prevFn i j ∧
          |((out.getD i #[]).getD j 0 : ℤ)| ≤ b58Int := by
  intro out roots prevFn
  unfold out fastAdvanceStep
  refine ⟨Array.size_ofFn, fun i hi ↦ ?_⟩
  rw [array_ofFn_getD _ i #[] (Nat.lt_succ_of_le hi)]
  dsimp only
  set rArr := isqrtSplitRow n
  set ri := rArr.getD i 0
  set rni := rArr.getD (n - i) 0
  set a := mulFixedK b58Int rni (-sInt)
  set b := mulFixedK b58Int ri cInt
  set d := mulFixedK b58Int rni cInt
  set e := mulFixedK b58Int ri sInt
  set prevI := if i < n then prev.getD i #[] else #[]
  set prevIm1 := if 0 < i then prev.getD (i - 1) #[] else #[]
  have hloop : ∀ (rem j : ℕ), j + rem = n + 1 →
      ∀ (hiPrev : ℤ) (acc : Array Int),
        acc.size = j →
        hiPrev = (if 0 < j then
          let x := if i < n then prevFn i (j - 1) else 0
          let y := if 0 < i then prevFn (i - 1) (j - 1) else 0
          mulFixed b58Int d x + mulFixed b58Int e y else 0) →
        (∀ c < j, acc.getD c 0 = dyadicAdvance b58Int cInt sInt n roots prevFn i c) →
        let row := fastAdvanceStep.loop n rArr i a b d e prevI prevIm1 rem j hiPrev acc
        row.size = n + 1 ∧
          ∀ c ≤ n, row.getD c 0 = dyadicAdvance b58Int cInt sInt n roots prevFn i c := by
    intro rem; induction rem with
    | zero =>
      intro j hj_eq _ acc hsz _ hacc
      unfold fastAdvanceStep.loop
      exact ⟨by omega, fun c hc ↦ hacc c (by omega)⟩
    | succ rem' ih =>
      intro j hj_eq hiPrev acc hsz hhiP hacc
      have hj_le : j ≤ n := by omega
      unfold fastAdvanceStep.loop
      dsimp only
      have hx_eq : (if i < n then prevI.getD j 0 else 0) =
          (if i < n then prevFn i j else 0) := by
        dsimp only [prevI, prevFn]; split_ifs <;> rfl
      have hy_eq : (if 0 < i then prevIm1.getD j 0 else 0) =
          (if 0 < i then prevFn (i - 1) j else 0) := by
        dsimp only [prevIm1, prevFn]; split_ifs <;> rfl
      have hd_eq : d = mulFixed b58Int (roots (n - i)) cInt :=
        mulFixedK_eq_mulFixed b58Int_nonneg _ _
      have he_eq : e = mulFixed b58Int (roots i) sInt :=
        mulFixedK_eq_mulFixed b58Int_nonneg _ _
      have ha_eq : a = mulFixed b58Int (roots (n - i)) (-sInt) :=
        mulFixedK_eq_mulFixed b58Int_nonneg _ _
      have hb_eq : b = mulFixed b58Int (roots i) cInt :=
        mulFixedK_eq_mulFixed b58Int_nonneg _ _
      by_cases hjn : j < n
      · simp only [hjn, ↓reduceIte]
        set entry := roundFixedK b58Int
          (hiPrev * rArr.getD j 0 +
            (mulFixedK b58Int a (if i < n then prevI.getD j 0 else 0) +
              mulFixedK b58Int b (if 0 < i then prevIm1.getD j 0 else 0)) *
            rArr.getD (n - j) 0)
        have hentry : entry = dyadicAdvance b58Int cInt sInt n roots prevFn i j := by
          unfold dyadicAdvance
          rw [ite_eq_left ⟨hi, hj_le⟩]
          dsimp only [entry]
          rw [roundFixedK_eq_roundFixed b58Int_nonneg,
            mulFixedK_eq_mulFixed b58Int_nonneg, mulFixedK_eq_mulFixed b58Int_nonneg,
            hx_eq, hy_eq, hhiP, hd_eq, he_eq, ha_eq, hb_eq, ite_eq_left hjn]
        set hiNext := mulFixedK b58Int d (if i < n then prevI.getD j 0 else 0) +
          mulFixedK b58Int e (if 0 < i then prevIm1.getD j 0 else 0)
        have hhiNext : hiNext = (if 0 < j + 1 then
            let x := if i < n then prevFn i ((j + 1) - 1) else 0
            let y := if 0 < i then prevFn (i - 1) ((j + 1) - 1) else 0
            mulFixed b58Int d x + mulFixed b58Int e y else 0) := by
          dsimp only [hiNext]
          rw [mulFixedK_eq_mulFixed b58Int_nonneg, mulFixedK_eq_mulFixed b58Int_nonneg,
            hx_eq, hy_eq, ite_eq_left (Nat.zero_lt_succ j), Nat.add_sub_cancel]
        refine ih (j + 1) (by omega) hiNext (acc.push entry)
          (by rw [Array.size_push, hsz]) hhiNext fun c hc ↦ ?_
        rcases Nat.lt_succ_iff_lt_or_eq.1 hc with hlt | rfl
        · rw [array_push_getD_lt_wide acc entry 0 (by omega)]; exact hacc c hlt
        · rw [array_push_getD_eq_wide acc entry 0 hsz]; exact hentry
      · simp only [hjn, ↓reduceIte]
        set entry := roundFixedK b58Int (hiPrev * rArr.getD j 0)
        have hentry : entry = dyadicAdvance b58Int cInt sInt n roots prevFn i j := by
          unfold dyadicAdvance
          rw [ite_eq_left ⟨hi, hj_le⟩]
          dsimp only [entry]
          rw [roundFixedK_eq_roundFixed b58Int_nonneg, hhiP, hd_eq, he_eq, ite_eq_right hjn,
            zero_mul, add_zero]
        have hrem0 : rem' = 0 := by omega
        subst hrem0
        have hjn_eq : j = n := by omega
        subst hjn_eq
        unfold fastAdvanceStep.loop
        refine ⟨by rw [Array.size_push, hsz], fun c hc ↦ ?_⟩
        rcases Nat.le_iff_lt_or_eq.1 hc with hlt | rfl
        · rw [array_push_getD_lt_wide acc entry 0 (by omega)]; exact hacc c hlt
        · rw [array_push_getD_eq_wide acc entry 0 hsz]; exact hentry
  obtain ⟨hr_sz, hr_get⟩ := hloop (n + 1) 0 (by omega) 0 (Array.mkEmpty (n + 1)) rfl rfl
    (fun _ hc ↦ (Nat.not_lt_zero _ hc).elim)
  refine ⟨hr_sz, fun j hj ↦ ⟨hr_get j hj, ?_⟩⟩
  rw [hr_get j hj]
  unfold dyadicAdvance
  rw [ite_eq_left ⟨hi, hj⟩]
  dsimp only
  exact abs_roundFixed_le b58Int_nonneg _

/-! ### 5b. Quartic energy shard & head numerator soundness -/

/-- Generalized `swarRoundDotBlock_spec` valid whenever `nCols * 2 ^ 118 < 1 <<< wBits`. -/
lemma swarRoundDotBlock_spec_gen {wBits d nCols : ℕ}
    (hfit_n : nCols * 2 ^ 118 < 1 <<< wBits)
    {masks : Array ℕ} (hmasks : masks = buildTreeMasks wBits d)
    (aRows : Array (Array Int)) (i0 : ℕ)
    {pCols : Array ℕ} {sumA : Array Int}
    (hp : (pCols, sumA) = packRowBlock wBits d nCols b58Int aRows i0)
    (bRow : Array Int)
    (hA_bdd : ∀ c < 1 <<< d, ∀ l < nCols, |(aRows.getD (i0 + c) #[]).getD l 0| ≤ b58Int)
    (hb_bdd : ∀ l < nCols, |bRow.getD l 0| ≤ b58Int) :
    (swarRoundDotBlock wBits d nCols b58Int masks pCols sumA bRow).size = 1 <<< d ∧
      ∀ c < 1 <<< d,
        (swarRoundDotBlock wBits d nCols b58Int masks pCols sumA bRow).getD c 0 =
          roundFixed (2 ^ 58)
            (∑ l ∈ range nCols, (aRows.getD (i0 + c) #[]).getD l 0 * bRow.getD l 0) := by
  have hA_nn : ∀ c < 1 <<< d, ∀ l < nCols,
      0 ≤ (aRows.getD (i0 + c) #[]).getD l 0 + b58Int :=
    fun c hc l hl ↦ by linarith [(abs_le.1 (hA_bdd c hc l hl)).1]
  have hb_nn : ∀ l < nCols, 0 ≤ bRow.getD l 0 + b58Int :=
    fun l hl ↦ by linarith [(abs_le.1 (hb_bdd l hl)).1]
  have hfit : ∀ c < 1 <<< d,
      (∑ l ∈ range nCols,
        ((aRows.getD (i0 + c) #[]).getD l 0 + b58Int).toNat *
          (bRow.getD l 0 + b58Int).toNat) < 1 <<< wBits := by
    intro c hc
    have hterm_le : ∀ l ∈ range nCols,
        ((aRows.getD (i0 + c) #[]).getD l 0 + b58Int).toNat *
          (bRow.getD l 0 + b58Int).toNat ≤ 2 ^ 118 := by
      intro l hl
      have hln : l < nCols := mem_range.1 hl
      have ha2 : ((aRows.getD (i0 + c) #[]).getD l 0 + b58Int).toNat ≤ 2 ^ 59 := by
        have h1 : (aRows.getD (i0 + c) #[]).getD l 0 + b58Int ≤ (2 ^ 59 : ℤ) := by
          have := (abs_le.1 (hA_bdd c hc l hln)).2; unfold b58Int at *; omega
        exact Int.toNat_le.2 h1
      have hb2 : (bRow.getD l 0 + b58Int).toNat ≤ 2 ^ 59 := by
        have h1 : bRow.getD l 0 + b58Int ≤ (2 ^ 59 : ℤ) := by
          have := (abs_le.1 (hb_bdd l hln)).2; unfold b58Int at *; omega
        exact Int.toNat_le.2 h1
      exact (Nat.mul_le_mul ha2 hb2).trans_eq (by decide)
    calc (∑ l ∈ range nCols, _)
        ≤ ∑ _l ∈ range nCols, 2 ^ 118 := sum_le_sum hterm_le
      _ = nCols * 2 ^ 118 := by simp
      _ < 1 <<< wBits := hfit_n
  obtain ⟨_, hraw⟩ :=
    swarRawDotBlock_spec wBits d nCols hmasks aRows i0 hp bRow hA_nn hb_nn hfit
  unfold swarRoundDotBlock
  refine ⟨Array.size_ofFn, fun c hc ↦ ?_⟩
  rw [array_ofFn_getD _ c 0 hc, hraw c hc, roundFixedK_eq_roundFixed b58Int_nonneg, b58Int_eq]

lemma buildAttenArr_spec (N : ℕ) (nuInt : ℤ) :
    (buildAttenArr N nuInt).size = 2 * N + 1 ∧
      ∀ d ≤ 2 * N, (buildAttenArr N nuInt).getD d 0 = dyadicAtten b58Int nuInt d ∧
        |(buildAttenArr N nuInt).getD d 0| ≤ b58Int := by
  unfold buildAttenArr
  have hloop : ∀ (rem step : ℕ) (cur : ℤ) (acc : Array Int),
      acc.size = step + 1 →
      cur = dyadicAtten b58Int nuInt step →
      (∀ d ≤ step, acc.getD d 0 = dyadicAtten b58Int nuInt d) →
      (buildAttenArr.loop nuInt rem cur acc).size = step + 1 + rem ∧
        ∀ d ≤ step + rem,
          (buildAttenArr.loop nuInt rem cur acc).getD d 0 = dyadicAtten b58Int nuInt d := by
    intro rem; induction rem with
    | zero =>
      intro step cur acc hsz _ hacc
      unfold buildAttenArr.loop
      exact ⟨by omega, fun d hd ↦ hacc d (by omega)⟩
    | succ rem' ih =>
      intro step cur acc hsz hcur hacc
      unfold buildAttenArr.loop
      set nxt := mulFixedK b58Int cur nuInt
      have hnxt : nxt = dyadicAtten b58Int nuInt (step + 1) := by
        dsimp only [nxt, dyadicAtten]
        rw [mulFixedK_eq_mulFixed b58Int_nonneg, hcur]
      obtain ⟨hsz', hacc'⟩ := ih (step + 1) nxt (acc.push nxt)
        (by rw [Array.size_push, hsz]) hnxt fun d hd ↦ by
          rcases Nat.le_iff_lt_or_eq.1 hd with hlt | rfl
          · rw [array_push_getD_lt_wide acc nxt 0 (by omega)]
            exact hacc d (Nat.le_of_lt_succ hlt)
          · rw [array_push_getD_eq_wide acc nxt 0 hsz]; exact hnxt
      change (buildAttenArr.loop nuInt rem' nxt (acc.push nxt)).size = step + 1 + (rem' + 1) ∧
        ∀ d ≤ step + (rem' + 1),
          (buildAttenArr.loop nuInt rem' nxt (acc.push nxt)).getD d 0 =
            dyadicAtten b58Int nuInt d
      exact ⟨by omega, fun d hd ↦ hacc' d (by omega)⟩
  obtain ⟨hsz, hget⟩ := hloop (2 * N) 0 b58Int #[b58Int] rfl rfl fun d hd ↦ by
    have hd0 : d = 0 := by omega
    subst hd0; rfl
  refine ⟨by omega, fun d hd ↦ ⟨hget d (by omega), ?_⟩⟩
  rw [hget d (by omega)]
  exact abs_dyadicAtten_le b58Int_nonneg nuInt d

lemma shiftCellCols_spec (sh n1B n2B : ℕ) (arr : Array Int) (idxM : ℕ)
    (harr : ∀ cell < n1B * n2B, |getWideCoeff (n1B * n2B) arr idxM cell| ≤ ((2 : ℤ) ^ (58 + sh)))
    (l p : ℕ) (hl : l < 160) (hp : p < 160) :
    let val := ((shiftCellCols sh n1B n2B arr idxM).getD l #[]).getD p 0
    |val| ≤ b58Int ∧
      (n2B ≤ l → val = 0) ∧
      ((val : ℝ) / ((2 : ℝ) ^ 58) -
        cellSliceReal (sh + 34) n1B n2B arr idxM p l) ∈ Set.Icc (-(1 / ((2 : ℝ) ^ 58)))
          (1 / ((2 : ℝ) ^ 58)) := by
  intro val
  unfold val shiftCellCols
  rw [array_ofFn_getD _ l #[] hl, array_ofFn_getD _ p 0 hp]
  dsimp only
  by_cases hpl : p < n1B ∧ l < n2B
  · rw [ite_eq_left (decide_eq_true hpl)]
    set raw := getWideCoeff (n1B * n2B) arr idxM (n2B * p + l)
    have hraw_bdd : |raw| ≤ (2 : ℤ) ^ (58 + sh) := harr (n2B * p + l) (by nlinarith [hpl.1, hpl.2])
    set D : ℤ := (2 : ℤ) ^ sh
    have hD_pos : 0 < D := by dsimp [D]; positivity
    have hDR_pos : (0 : ℝ) < (D : ℝ) := Int.cast_pos.2 hD_pos
    have hdiv_mul : (raw / D) * D ≤ raw := Int.ediv_mul_le raw hD_pos.ne'
    have hrem := Int.mul_ediv_add_emod raw D
    have hmod_lt := Int.emod_lt_of_pos raw hD_pos
    have hmod_nn := Int.emod_nonneg raw hD_pos.ne'
    have hpow_split : ((2 : ℤ) ^ (58 + sh)) = b58Int * D := by
      dsimp [D]; rw [b58Int_eq, pow_add]
    rw [hpow_split] at hraw_bdd
    obtain ⟨hr_lo, hr_hi⟩ := abs_le.1 hraw_bdd
    have hq_lo : -b58Int ≤ raw / D := by
      by_contra hlt; push Not at hlt
      have h1 : raw / D + 1 ≤ -b58Int := by omega
      have h2 : (raw / D + 1) * D ≤ (-b58Int) * D := Int.mul_le_mul_of_nonneg_right h1 hD_pos.le
      nlinarith
    have hq_hi : raw / D ≤ b58Int := by
      by_contra hgt; push Not at hgt
      have h1 : b58Int + 1 ≤ raw / D := by omega
      have h2 : (b58Int + 1) * D ≤ (raw / D) * D := Int.mul_le_mul_of_nonneg_right h1 hD_pos.le
      nlinarith
    refine ⟨abs_le.2 ⟨hq_lo, hq_hi⟩, fun hge ↦ (not_lt.2 hge hpl.2).elim, ?_⟩
    unfold cellSliceReal
    rw [ite_eq_left hpl]
    have h24_sh : ((2 : ℝ) ^ (24 + (sh + 34))) = ((2 : ℝ) ^ 58) * (D : ℝ) := by
      dsimp [D]; push_cast
      rw [show 24 + (sh + 34) = 58 + sh by omega, pow_add]
    rw [h24_sh]
    have hB : (0 : ℝ) < (2 : ℝ) ^ 58 := by positivity
    have hrew : ((raw / D : ℤ) : ℝ) / ((2 : ℝ) ^ 58) -
        (raw : ℝ) / (((2 : ℝ) ^ 58) * (D : ℝ)) =
        ((((raw / D) * D - raw : ℤ) : ℝ) / (D : ℝ)) / ((2 : ℝ) ^ 58) := by
      push_cast; field_simp [hB.ne', hDR_pos.ne']
    rw [hrew, Set.mem_Icc]
    have hnum_lo : -(D : ℝ) ≤ (((raw / D) * D - raw : ℤ) : ℝ) := by
      have : -D ≤ (raw / D) * D - raw := by nlinarith
      exact_mod_cast this
    have hnum_hi : (((raw / D) * D - raw : ℤ) : ℝ) ≤ 0 := by
      have : (raw / D) * D - raw ≤ 0 := by omega
      exact_mod_cast this
    constructor
    · rw [← neg_div, div_le_div_iff_of_pos_right hB]
      rw [le_div_iff₀ hDR_pos]
      linarith
    · refine (div_nonpos_of_nonpos_of_nonneg ?_ hB.le).trans (by positivity)
      exact div_nonpos_of_nonpos_of_nonneg hnum_hi hDR_pos.le
  · rw [ite_eq_right (by simpa [decide_eq_true_eq] using hpl)]
    unfold cellSliceReal
    rw [ite_eq_right hpl]
    simp [b58Int_nonneg, Set.mem_Icc]

private lemma array_getD_of_ge {α : Type*} (a : Array α) (i : ℕ) (d : α) (h : a.size ≤ i) :
    a.getD i d = d := by
  unfold Array.getD
  exact dite_eq_right (not_lt.2 h)

/-- Soundness of `buildQuarticBand33`: matches `dyadicMode (2 ^ 58) N` unconditionally on all
`(p, q)` for each `m < 33`, and satisfies the Frobenius error bound `M_err / 2 ^ 58`
(`M_err = 182000` for `N = 1920`, `L_err = 555`). -/
theorem buildQuarticBand33_spec (d N : ℕ) {L_err : ℕ} (hNL : N * 160 ≤ L_err ^ 2)
    (hB_large : ((L_err * 160 + 2 * 160 + L_err : ℕ) : ℝ) ≤ ((2 : ℝ) ^ 58))
    {u1 : Array ℕ} (hu1 : dyadEdges256OK u1 = true)
    (lag18 : Array (Array (Array Int))) (cre33 : Array Int)
    (hlag_sz : ∀ a < 18, (lag18.getD a #[]).size = N)
    (hlag : ∀ a < 18, ∀ n < N, ∀ b < 160,
      |(((lag18.getD a #[]).getD n #[]).getD b 0 : ℤ)| ≤ b58Int ∧
      |((((lag18.getD a #[]).getD n #[]).getD b 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) -
        normLagBin 1 u1 a n b| ≤ 1 / ((2 : ℝ) ^ 58))
    (hcre : ∀ m < 33, ∀ cell < 25600, |getWideCoeff 25600 cre33 m cell| ≤ (2 ^ 88 : ℤ)) :
    let band33 := buildQuarticBand33 d N lag18 cre33
    band33.size = 33 ∧
      ∀ m < 33,
        let aOrd := (Int.ofNat m - 15).natAbs
        let bOrd := (1 - (Int.ofNat m - 15)).natAbs
        (∀ p q : ℕ, |(((band33.getD m #[]).getD p #[]).getD q 0 : ℤ)| ≤ b58Int) ∧
        frobNorm N N (fun p q ↦
          ((((band33.getD m #[]).getD p #[]).getD q 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) -
            exactMode N (normLagBin 1 u1 aOrd)
              (cellSliceReal 64 160 160 cre33 m) (normLagBin 1 u1 bOrd) p q) ≤
          ((L_err * 160 + 2 * 160 + L_err + 161 * L_err + N : ℕ) : ℝ) / ((2 : ℝ) ^ 58) := by
  intro band33
  unfold band33 buildQuarticBand33
  refine ⟨Array.size_ofFn, fun m hm ↦ ?_⟩
  rw [array_ofFn_getD _ m #[] hm]; dsimp only
  set mSigned : ℤ := Int.ofNat m - 15
  set aOrd := mSigned.natAbs
  set bOrd := (1 - mSigned).natAbs
  have ha18 : aOrd < 18 := by dsimp [aOrd, mSigned]; omega
  have hb18 : bOrd < 18 := by dsimp [bOrd, mSigned]; omega
  set lRows := lag18.getD aOrd #[]
  set rRows := lag18.getD bOrd #[]
  set cCols := shiftCellCols 30 160 160 cre33 m
  have hL_bdd : ∀ i, ∀ p < 160, |(lRows.getD i #[]).getD p 0| ≤ b58Int := by
    intro i p hp
    by_cases hi : i < N
    · exact (hlag aOrd ha18 i hi p hp).1
    · have hge : lRows.size ≤ i := by dsimp [lRows]; rw [hlag_sz aOrd ha18]; omega
      rw [array_getD_of_ge lRows i #[] hge]
      simp [Array.getD, b58Int_nonneg]
  have hR_bdd : ∀ j, ∀ l < 160, |(rRows.getD j #[]).getD l 0| ≤ b58Int := by
    intro j l hl
    by_cases hj : j < N
    · exact (hlag bOrd hb18 j hj l hl).1
    · have hge : rRows.size ≤ j := by dsimp [rRows]; rw [hlag_sz bOrd hb18]; omega
      rw [array_getD_of_ge rRows j #[] hge]
      simp [Array.getD, b58Int_nonneg]
  have hC_spec : ∀ l < 160, ∀ p < 160,
      |(cCols.getD l #[]).getD p 0| ≤ b58Int ∧
      |(((cCols.getD l #[]).getD p 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) -
        cellSliceReal 64 160 160 cre33 m p l| ≤ 1 / ((2 : ℝ) ^ 58) := by
    intro l hl p hp
    obtain ⟨h1, _, h3⟩ := shiftCellCols_spec 30 160 160 cre33 m (hcre m hm) l p hl hp
    exact ⟨h1, abs_le.2 h3⟩
  obtain ⟨hout_sz, hout_get⟩ := fastDyadicModeUpper_eq_dyadicMode d N (le_refl 160)
    lRows cCols rRows hL_bdd (fun l hl p hp ↦ (hC_spec l hl p hp).1)
    (fun l hge hlt _ _ ↦ (not_lt.2 hge hlt).elim) hR_bdd
  set out := fastDyadicModeUpper d N 160 lRows cCols rRows
  have hout_all : ∀ p q : ℕ, ((out.getD p #[]).getD q 0 : ℤ) =
      dyadicMode (2 ^ 58) N
        (fun i' b ↦ (lRows.getD i' #[]).getD b 0)
        (fun b l ↦ (cCols.getD l #[]).getD b 0)
        (fun j' l ↦ (rRows.getD j' #[]).getD l 0) p q := by
    intro p q
    by_cases hpq : p + q < N
    · exact (hout_get p (by omega)).2 q (by omega)
    · have h0_rhs : dyadicMode (2 ^ 58) N
          (fun i' b ↦ (lRows.getD i' #[]).getD b 0)
          (fun b l ↦ (cCols.getD l #[]).getD b 0)
          (fun j' l ↦ (rRows.getD j' #[]).getD l 0) p q = 0 := by
        unfold dyadicMode; exact ite_eq_right hpq
      rw [h0_rhs]
      by_cases hpN : p < N
      · have hge : (out.getD p #[]).size ≤ q := by rw [(hout_get p hpN).1]; omega
        rw [array_getD_of_ge (out.getD p #[]) q 0 hge]
      · have hge : out.size ≤ p := by rw [hout_sz]; omega
        rw [array_getD_of_ge out p #[] hge]; rfl
  refine ⟨fun p q ↦ ?_, ?_⟩
  · rw [hout_all p q]
    unfold dyadicMode
    split_ifs
    · rw [b58Int_eq]; exact abs_roundFixed_le (by norm_num) _
    · exact b58Int_nonneg
  · simp_rw [hout_all]
    have hH : (0 : ℤ) < 2 ^ 57 := by norm_num
    have hB : ((2 ^ 58 : ℤ)) = 2 * (2 ^ 57 : ℤ) := by norm_num
    have hBC : (((2 ^ 58 : ℤ) : ℝ)) = (2 : ℝ) ^ 58 := by push_cast; norm_num
    have hC1 : ∀ p < 160, ∀ l < 160, |cellSliceReal 64 160 160 cre33 m p l| ≤ 1 := by
      intro p hp l hl
      unfold cellSliceReal
      rw [ite_eq_left ⟨hp, hl⟩, abs_div, abs_of_pos (by positivity : (0 : ℝ) < (2 : ℝ) ^ (24 + 64)),
        div_le_one (by positivity)]
      have hc := hcre m hm (160 * p + l) (by omega)
      rw [← Int.cast_abs]
      exact_mod_cast hc
    have hsub := frobNorm_dyadicMode_sub_le hH hB hNL (by rwa [hBC])
      (L_int := fun i' b ↦ (lRows.getD i' #[]).getD b 0)
      (C_int := fun b l ↦ (cCols.getD l #[]).getD b 0)
      (R_int := fun j' l ↦ (rRows.getD j' #[]).getD l 0)
      (opNormLe_normLagBin zero_lt_one hu1 aOrd N 160)
      (opNormLe_normLagBin zero_lt_one hu1 bOrd N 160)
      (fun i _ ↦ sum_abs_normLagBin_le_one zero_lt_one hu1 aOrd i 160)
      (fun j _ ↦ sum_abs_normLagBin_le_one zero_lt_one hu1 bOrd j 160)
      hC1
      (fun i hi p hp ↦ by rw [hBC]; exact (hlag aOrd ha18 i hi p hp).2)
      (fun j hj l hl ↦ by rw [hBC]; exact (hlag bOrd hb18 j hj l hl).2)
      (fun p hp l hl ↦ by rw [hBC]; exact (hC_spec l hl p hp).2)
    simpa only [hBC] using hsub

/-- Global checkpointed symmetric-power matrix sequence `(ok, U_n)`: resets via
`directUSymGrade58` at `n = 0` and every `n % resetStep == 0`, and steps via `fastAdvanceStep`
in between. -/
def globalUSymArr (resetStep cNum sNum hDen : ℕ) (cInt sInt : ℤ) : ℕ → Bool × Array (Array Int)
  | 0 => directUSymGrade58 cNum sNum hDen 0
  | k + 1 =>
    if (k + 1) % resetStep == 0 then
      directUSymGrade58 cNum sNum hDen (k + 1)
    else
      let (okP, prev) := globalUSymArr resetStep cNum sNum hDen cInt sInt k
      (okP, fastAdvanceStep cInt sInt (k + 1) prev)

/-- Entry lookup `U_int n i j` for `globalUSymArr`. -/
def globalUSymInt (resetStep cNum sNum hDen : ℕ) (cInt sInt : ℤ) (n i j : ℕ) : ℤ :=
  (((globalUSymArr resetStep cNum sNum hDen cInt sInt n).2.getD i #[]).getD j 0 : ℤ)

/-- **Frobenius soundness of `globalUSymInt`**: if every grade `n ≤ N` succeeds
(`(globalUSymArr ... n).1 = true`), then for all `n ≤ N`, `|globalUSymInt n i j| ≤ 2 ^ 58`
and `frobNorm (n + 1) (n + 1) (globalUSymInt n / 2^58 - uSym ct st n) ≤ 18 * (n + 1)^2 / 2^58`. -/
theorem globalUSymInt_frobNorm_le (resetStep cNum sNum hDen N : ℕ) (cInt sInt : ℤ)
    (hcs_num : (cNum : ℝ) ^ 2 + (sNum : ℝ) ^ 2 = (hDen : ℝ) ^ 2)
    (hh_pos : 0 < hDen)
    (hc_abs : |cInt| ≤ b58Int) (hs_abs : |sInt| ≤ b58Int)
    (hc_err : |((cInt : ℤ) : ℝ) / ((2 : ℝ) ^ 58) - (cNum : ℝ) / (hDen : ℝ)| ≤ 1 / ((2 : ℝ) ^ 58))
    (hs_err : |((sInt : ℤ) : ℝ) / ((2 : ℝ) ^ 58) - (sNum : ℝ) / (hDen : ℝ)| ≤ 1 / ((2 : ℝ) ^ 58))
    (hok_all : ∀ n ≤ N, (globalUSymArr resetStep cNum sNum hDen cInt sInt n).1 = true) :
    let ct : ℝ := (cNum : ℝ) / (hDen : ℝ)
    let st : ℝ := (sNum : ℝ) / (hDen : ℝ)
    ∀ n ≤ N,
      ((globalUSymArr resetStep cNum sNum hDen cInt sInt n).2.size = n + 1 ∧
        ∀ i ≤ n, ((globalUSymArr resetStep cNum sNum hDen cInt sInt n).2.getD i #[]).size = n + 1 ∧
          ∀ j ≤ n, |globalUSymInt resetStep cNum sNum hDen cInt sInt n i j| ≤ b58Int) ∧
      frobNorm (n + 1) (n + 1)
        (fun i j ↦
          ((globalUSymInt resetStep cNum sNum hDen cInt sInt n i j : ℤ) : ℝ) / ((2 : ℝ) ^ 58) -
            uSym ct st n i j) ≤
        (18 * ((n + 1 : ℕ) : ℝ) ^ 2) / ((2 : ℝ) ^ 58) := by
  intro ct st
  have hhR : (0 : ℝ) < (hDen : ℝ) := Nat.cast_pos.2 hh_pos
  have hcs : ct ^ 2 + st ^ 2 = 1 := by
    dsimp [ct, st]; rw [div_pow, div_pow, ← add_div, hcs_num, div_self (pow_ne_zero 2 hhR.ne')]
  -- First prove structural size + `b58Int` bounds for all `n ≤ N`
  have hstruct : ∀ n ≤ N,
      (globalUSymArr resetStep cNum sNum hDen cInt sInt n).2.size = n + 1 ∧
        ∀ i ≤ n, ((globalUSymArr resetStep cNum sNum hDen cInt sInt n).2.getD i #[]).size = n + 1 ∧
          ∀ j ≤ n, |globalUSymInt resetStep cNum sNum hDen cInt sInt n i j| ≤ b58Int := by
    intro n
    induction n with
    | zero =>
      intro hn
      have h0 := hok_all 0 hn
      unfold globalUSymInt
      unfold globalUSymArr at h0 ⊢
      have heq : directUSymGrade58 cNum sNum hDen 0 =
          (true, (directUSymGrade58 cNum sNum hDen 0).2) := Prod.ext h0 rfl
      obtain ⟨hsz, hrows⟩ := directUSymGrade58_sound heq
      exact ⟨hsz, fun i hi ↦ ⟨(hrows i hi).1, fun j hj ↦ (hrows i hi).2 j hj |>.1⟩⟩
    | succ k ih =>
      intro hk1
      have h1 := hok_all (k + 1) hk1
      unfold globalUSymInt
      unfold globalUSymArr at h1 ⊢
      by_cases hmod : (k + 1) % resetStep == 0
      · simp only [hmod, ↓reduceIte] at h1 ⊢
        have heq : directUSymGrade58 cNum sNum hDen (k + 1) =
            (true, (directUSymGrade58 cNum sNum hDen (k + 1)).2) := Prod.ext h1 rfl
        obtain ⟨hsz, hrows⟩ := directUSymGrade58_sound heq
        exact ⟨hsz, fun i hi ↦ ⟨(hrows i hi).1, fun j hj ↦ (hrows i hi).2 j hj |>.1⟩⟩
      · simp only [hmod, Bool.false_eq_true, ↓reduceIte]
        set prev := (globalUSymArr resetStep cNum sNum hDen cInt sInt k).2
        obtain ⟨hsz, hrows⟩ := fastAdvanceStep_eq_dyadicAdvance cInt sInt (k + 1) prev
        exact ⟨hsz, fun i hi ↦ ⟨(hrows i hi).1, fun j hj ↦ (hrows i hi).2 j hj |>.2⟩⟩
  -- Define truncated error sequence `d n = 2^58 * frobNorm (n+1) (n+1) ...` for `n ≤ N`
  let d : ℕ → ℝ := fun n ↦
    if n ≤ N then
      ((2 : ℝ) ^ 58) * frobNorm (n + 1) (n + 1) (fun i j ↦
        ((globalUSymInt resetStep cNum sNum hDen cInt sInt n i j : ℤ) : ℝ) / ((2 : ℝ) ^ 58) -
          uSym ct st n i j)
    else 0
  have hd_nn : ∀ n, 0 ≤ d n := by
    intro n; dsimp only [d]; split_ifs
    · exact mul_nonneg (by positivity) (frobNorm_nonneg ..)
    · exact le_rfl
  have hd0 : d 0 ≤ 0 := by
    dsimp only [d]
    rw [ite_eq_left (Nat.zero_le N)]
    unfold globalUSymInt globalUSymArr
    rw [directUSymGrade58_zero_snd]
    have hf0 : frobNorm 1 1 (fun i j ↦
        ((((#[#[b58Int]] : Array (Array Int)).getD i #[]).getD j 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) -
          uSym ct st 0 i j) = 0 := by
      unfold frobNorm frobSq
      rw [sum_range_one, sum_range_one]
      have hu00 : uSym ct st 0 0 0 = 1 := by simp [uSym, bCoeff]
      have hg00 : ((#[#[b58Int]] : Array (Array Int)).getD 0 #[]).getD 0 0 = 2 ^ 58 := by
        simp [Array.getD, b58Int_eq]
      dsimp only
      rw [hu00, hg00]; norm_num
    rw [hf0, mul_zero]
  have hstep : ∀ n : ℕ, 0 < n →
      d n ≤ √(((n + 1 : ℕ) : ℝ) / (n : ℝ)) * d (n - 1) + 18 * ((n + 1 : ℕ) : ℝ) := by
    intro n hn
    by_cases hnN : n ≤ N
    · obtain ⟨k, rfl⟩ := Nat.exists_eq_succ_of_ne_zero hn.ne'
      rw [Nat.succ_eq_add_one] at hnN ⊢
      rw [Nat.add_sub_cancel]
      have hkN : k ≤ N := Nat.le_of_succ_le hnN
      dsimp only [d]
      rw [ite_eq_left hnN, ite_eq_left hkN]
      by_cases hmod : (k + 1) % resetStep == 0
      · -- Reset checkpoint: direct `1 / 2^58` entrywise error gives `frobNorm ≤ (k + 2) / 2^58`
        have h1 := hok_all (k + 1) hnN
        unfold globalUSymArr at h1
        simp only [hmod, ↓reduceIte] at h1
        have heq : directUSymGrade58 cNum sNum hDen (k + 1) =
            (true, (directUSymGrade58 cNum sNum hDen (k + 1)).2) := Prod.ext h1 rfl
        obtain ⟨_, hrows⟩ := directUSymGrade58_sound heq
        have hf_le : frobNorm (k + 1 + 1) (k + 1 + 1) (fun i j ↦
            ((globalUSymInt resetStep cNum sNum hDen cInt sInt (k + 1) i j : ℤ) : ℝ) /
              ((2 : ℝ) ^ 58) - uSym ct st (k + 1) i j) ≤
            ((k + 1 + 1 : ℕ) : ℝ) / ((2 : ℝ) ^ 58) := by
          have hb := frobNorm_entry_bound (m := k + 1 + 1) (n := k + 1 + 1)
            (c := 1 / ((2 : ℝ) ^ 58)) (by positivity)
            (A := fun i j ↦
              ((globalUSymInt resetStep cNum sNum hDen cInt sInt (k + 1) i j : ℤ) : ℝ) /
                ((2 : ℝ) ^ 58) - uSym ct st (k + 1) i j)
            (fun i hi j hj ↦ by
              unfold globalUSymInt globalUSymArr
              simp only [hmod, ↓reduceIte]
              exact ((hrows i (Nat.lt_succ_iff.1 hi)).2 j (Nat.lt_succ_iff.1 hj)).2)
          have hrt : √(((k + 1 + 1) * (k + 1 + 1) : ℕ) : ℝ) = ((k + 1 + 1 : ℕ) : ℝ) := by
            rw [Nat.cast_mul, ← sq, Real.sqrt_sq (Nat.cast_nonneg _)]
          rw [hrt, one_div_mul_eq_div] at hb
          exact hb
        have hmul_le : ((2 : ℝ) ^ 58) * frobNorm (k + 1 + 1) (k + 1 + 1) (fun i j ↦
            ((globalUSymInt resetStep cNum sNum hDen cInt sInt (k + 1) i j : ℤ) : ℝ) /
              ((2 : ℝ) ^ 58) - uSym ct st (k + 1) i j) ≤ ((k + 1 + 1 : ℕ) : ℝ) := by
          have := mul_le_mul_of_nonneg_left hf_le (by positivity : (0 : ℝ) ≤ (2 : ℝ) ^ 58)
          rwa [mul_div_cancel₀ _ (by positivity)] at this
        have hnn_prev : 0 ≤ √(((k + 1 + 1 : ℕ) : ℝ) / ((k + 1 : ℕ) : ℝ)) *
            (((2 : ℝ) ^ 58) * frobNorm (k + 1) (k + 1) (fun i j ↦
              ((globalUSymInt resetStep cNum sNum hDen cInt sInt k i j : ℤ) : ℝ) /
                ((2 : ℝ) ^ 58) - uSym ct st k i j)) :=
          mul_nonneg (Real.sqrt_nonneg _) (mul_nonneg (by positivity) (frobNorm_nonneg ..))
        linarith
      · -- Advance step: `frobNorm_dyadicAdvance_sub_le`
        set prev := (globalUSymArr resetStep cNum sNum hDen cInt sInt k).2
        obtain ⟨_, hadv⟩ := fastAdvanceStep_eq_dyadicAdvance cInt sInt (k + 1) prev
        have hk1_pos : 0 < k + 1 := by omega
        obtain ⟨_, hr_spec⟩ := isqrtSplitRow_spec hk1_pos
        have hprev_bdd : ∀ p < k + 1, ∀ q < k + 1,
            |((prev.getD p #[]).getD q 0 : ℤ)| ≤ b58Int :=
          fun p hp q hq ↦ ((hstruct k hkN).2 p (Nat.lt_succ_iff.1 hp)).2 q (Nat.lt_succ_iff.1 hq)
        have hH : (0 : ℤ) < 2 ^ 57 := by norm_num
        have hB : b58Int = 2 * (2 ^ 57 : ℤ) := by rw [b58Int_eq]; norm_num
        have hb58R : (b58Int : ℝ) = (2 : ℝ) ^ 58 := by rw [b58Int_eq]; push_cast; norm_num
        have hf_adv := frobNorm_dyadicAdvance_sub_le hH hB hcs hc_abs hs_abs
          (by rwa [hb58R]) (by rwa [hb58R]) hk1_pos
          (roots := fun r ↦ (isqrtSplitRow (k + 1)).getD r 0)
          (prev := fun p q ↦ (prev.getD p #[]).getD q 0)
          (fun r hr ↦ ⟨(hr_spec r hr).1, (hr_spec r hr).2.1⟩)
          (fun r hr ↦ by rw [hb58R]; exact (hr_spec r hr).2.2)
          hprev_bdd
        rw [hb58R, Nat.add_sub_cancel] at hf_adv
        have hf_eq : frobNorm (k + 1 + 1) (k + 1 + 1) (fun i j ↦
            ((globalUSymInt resetStep cNum sNum hDen cInt sInt (k + 1) i j : ℤ) : ℝ) /
              ((2 : ℝ) ^ 58) - uSym ct st (k + 1) i j) =
            frobNorm (k + 1 + 1) (k + 1 + 1) (fun i j ↦
              ((dyadicAdvance b58Int cInt sInt (k + 1)
                (fun r ↦ (isqrtSplitRow (k + 1)).getD r 0)
                (fun p q ↦ (prev.getD p #[]).getD q 0) i j : ℤ) : ℝ) / ((2 : ℝ) ^ 58) -
                uSym ct st (k + 1) i j) := by
          unfold frobNorm frobSq
          congr 1
          refine sum_congr rfl fun i hi ↦ sum_congr rfl fun j hj ↦ ?_
          have hent : globalUSymInt resetStep cNum sNum hDen cInt sInt (k + 1) i j =
              dyadicAdvance b58Int cInt sInt (k + 1)
                (fun r ↦ (isqrtSplitRow (k + 1)).getD r 0)
                (fun p q ↦ (prev.getD p #[]).getD q 0) i j := by
            unfold globalUSymInt globalUSymArr
            simp only [hmod, Bool.false_eq_true, ↓reduceIte]
            exact ((hadv i (Nat.lt_succ_iff.1 (mem_range.1 hi))).2
              j (Nat.lt_succ_iff.1 (mem_range.1 hj))).1
          dsimp only
          rw [hent]
        rw [hf_eq]
        have hmul := mul_le_mul_of_nonneg_left hf_adv (by positivity : (0 : ℝ) ≤ (2 : ℝ) ^ 58)
        have hrhs : ((2 : ℝ) ^ 58) *
            (√(((k + 1 + 1 : ℕ) : ℝ) / ((k + 1 : ℕ) : ℝ)) *
              frobNorm (k + 1) (k + 1) (fun p q ↦
                (((prev.getD p #[]).getD q 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) - uSym ct st k p q) +
              18 * ((k + 1 + 1 : ℕ) : ℝ) / ((2 : ℝ) ^ 58)) =
            √(((k + 1 + 1 : ℕ) : ℝ) / ((k + 1 : ℕ) : ℝ)) *
              (((2 : ℝ) ^ 58) * frobNorm (k + 1) (k + 1) (fun p q ↦
                ((globalUSymInt resetStep cNum sNum hDen cInt sInt k p q : ℤ) : ℝ) /
                  ((2 : ℝ) ^ 58) - uSym ct st k p q)) +
              18 * ((k + 1 + 1 : ℕ) : ℝ) := by
          unfold globalUSymInt prev
          field_simp
        linarith
    · dsimp only [d]
      rw [ite_eq_right hnN]
      have h1 : 0 ≤ √(((n + 1 : ℕ) : ℝ) / (n : ℝ)) * d (n - 1) :=
        mul_nonneg (Real.sqrt_nonneg _) (hd_nn _)
      have h2 : (0 : ℝ) ≤ 18 * ((n + 1 : ℕ) : ℝ) := by positivity
      dsimp only [d] at h1
      linarith
  intro n hn
  refine ⟨hstruct n hn, ?_⟩
  have hrec := symPower_err_recursion hd0 hstep n
  dsimp only [d] at hrec
  rw [ite_eq_left hn] at hrec
  rw [le_div_iff₀' (by positivity : (0 : ℝ) < (2 : ℝ) ^ 58)]
  exact hrec

private lemma globalUSymArr_at_reset {resetStep : ℕ} (cNum sNum hDen : ℕ) (cInt sInt : ℤ)
    {k : ℕ} (hk : k % resetStep == 0) :
    globalUSymArr resetStep cNum sNum hDen cInt sInt k =
      directUSymGrade58 cNum sNum hDen k := by
  cases k with
  | zero => rfl
  | succ m =>
    unfold globalUSymArr
    simp only [hk, ↓reduceIte]

private lemma fastQuartic_stepGrade_ok_true
    (N resetStep cNum sNum hDen : ℕ) (cInt sInt : ℤ)
    (atten : Array Int) (masks128 masks192 : Array ℕ)
    (band33 : Array (Array (Array Int))) :
    ∀ (rem k : ℕ) (okA : Bool) (prev : Array (Array Int)) (acc out : Array (Array Int)),
      fastQuarticEnergyShard.stepGrade N resetStep cNum sNum hDen cInt sInt band33
        atten masks128 masks192 rem k okA prev acc = (true, out) →
      okA = true
  | 0, _, okA, _, _, _, h => by
    unfold fastQuarticEnergyShard.stepGrade at h
    exact (Prod.mk.inj h).1
  | rem' + 1, k, okA, prev, acc, out, h => by
    unfold fastQuarticEnergyShard.stepGrade at h
    dsimp only at h
    have h1 := fastQuartic_stepGrade_ok_true N resetStep cNum sNum hDen cInt sInt
      atten masks128 masks192 band33 rem' (k + 1) _ _ _ out h
    exact (Bool.and_eq_true_iff.1 h1).1

/-- **Soundness of `fastQuarticEnergyShard`**: when `fastQuarticEnergyShard` returns
`(true, energies)` on `[kLo, kHi)` (`N ≤ 1920`), every grade `n ∈ [kLo, kHi]` succeeds in
`globalUSymArr`, and for each `k ∈ [kLo, kHi)` and `v < min (2 * k + 2) (N - k)`,
`energies[k - kLo][v]` is nonnegative and equals the exact grade-antidiagonal squared sum of
`dyadicQuarticRot b58Int N (globalUSymInt ...) W_int k p₂ q₂`. -/
theorem fastQuarticEnergyShard_sound {N : ℕ} (hN : N ≤ 1920)
    (resetStep kLo kHi cNum sNum hDen : ℕ) (cInt sInt nuInt : ℤ)
    (band33 : Array (Array (Array Int)))
    {energies : Array (Array Int)}
    (hok : fastQuarticEnergyShard N resetStep kLo kHi cNum sNum hDen cInt sInt nuInt band33 =
      (true, energies)) :
    let bandFn := fun m p q ↦ (((band33.getD m #[]).getD p #[]).getD q 0 : ℤ)
    let W_int := dyadicQuarticWick b58Int bandFn (dyadicAtten b58Int nuInt)
    let U_int := globalUSymInt resetStep cNum sNum hDen cInt sInt
    0 < resetStep ∧ kLo ≤ kHi ∧ kHi ≤ N ∧ (kLo % resetStep == 0) = true ∧
      (∀ n, kLo ≤ n → n ≤ kHi →
        (globalUSymArr resetStep cNum sNum hDen cInt sInt n).1 = true) ∧
      energies.size = kHi - kLo ∧
      ∀ k, kLo ≤ k → k < kHi →
        let count := min (2 * k + 2) (N - k)
        (energies.getD (k - kLo) #[]).size = count ∧
          ∀ v < count,
            0 ≤ (energies.getD (k - kLo) #[]).getD v 0 ∧
            ((energies.getD (k - kLo) #[]).getD v 0 : ℤ) =
              ∑ p₂ ∈ range (k + 2), ∑ q₂ ∈ range (k + 1),
                if p₂ + q₂ = v then dyadicQuarticRot b58Int N U_int W_int k p₂ q₂ ^ 2 else 0 := by
  intro bandFn W_int U_int
  unfold fastQuarticEnergyShard at hok
  set atten := buildAttenArr N nuInt
  set masks128 := buildTreeMasks 128 8
  set masks192 := buildTreeMasks 192 8
  obtain ⟨_, hatten_spec⟩ := buildAttenArr_spec N nuInt
  have hok0 := fastQuartic_stepGrade_ok_true N resetStep cNum sNum hDen cInt sInt
    atten masks128 masks192 band33 (kHi - kLo) kLo _ _ _ energies hok
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hok0
  obtain ⟨⟨hrs_pos, hkLo_Hi, hkHi_N, hkLo_mod⟩, hokInit⟩ := hok0
  have huInit_glob : globalUSymArr resetStep cNum sNum hDen cInt sInt kLo =
      (true, (directUSymGrade58 cNum sNum hDen kLo).2) := by
    rw [globalUSymArr_at_reset cNum sNum hDen cInt sInt hkLo_mod]
    exact Prod.ext hokInit rfl
  -- Helper: any matrix `M` from `globalUSymArr` when `.1 = true` has all entries `|M[p][q]| ≤ b58Int`
  have hglob_entry_bdd : ∀ (m : ℕ),
      (globalUSymArr resetStep cNum sNum hDen cInt sInt m).1 = true →
      ∀ p q : ℕ, |(((globalUSymArr resetStep cNum sNum hDen cInt sInt m).2.getD p #[]).getD q 0 : ℤ)| ≤
        b58Int := by
    intro m
    induction m with
    | zero =>
      intro hm p q
      unfold globalUSymArr at hm ⊢
      obtain ⟨hsz, hrows⟩ := directUSymGrade58_sound (Prod.ext hm rfl)
      by_cases hp : p ≤ 0
      · by_cases hq : q ≤ 0
        · exact ((hrows p hp).2 q hq).1
        · rw [array_getD_of_ge _ q 0 (by rw [(hrows p hp).1]; omega)]; exact b58Int_nonneg
      · rw [array_getD_of_ge _ p #[] (by rw [hsz]; omega)]; simp [Array.getD, b58Int_nonneg]
    | succ r _ =>
      intro hm p q
      unfold globalUSymArr at hm ⊢
      by_cases hmod : (r + 1) % resetStep == 0
      · simp only [hmod, ↓reduceIte] at hm ⊢
        obtain ⟨hsz, hrows⟩ := directUSymGrade58_sound (Prod.ext hm rfl)
        by_cases hp : p ≤ r + 1
        · by_cases hq : q ≤ r + 1
          · exact ((hrows p hp).2 q hq).1
          · rw [array_getD_of_ge _ q 0 (by rw [(hrows p hp).1]; omega)]; exact b58Int_nonneg
        · rw [array_getD_of_ge _ p #[] (by rw [hsz]; omega)]; simp [Array.getD, b58Int_nonneg]
      · simp only [hmod, Bool.false_eq_true, ↓reduceIte]
        obtain ⟨hsz, hrows⟩ := fastAdvanceStep_eq_dyadicAdvance cInt sInt (r + 1)
          (globalUSymArr resetStep cNum sNum hDen cInt sInt r).2
        by_cases hp : p ≤ r + 1
        · by_cases hq : q ≤ r + 1
          · exact ((hrows p hp).2 q hq).2
          · rw [array_getD_of_ge _ q 0 (by rw [(hrows p hp).1]; omega)]; exact b58Int_nonneg
        · rw [array_getD_of_ge _ p #[] (by rw [hsz]; omega)]; simp [Array.getD, b58Int_nonneg]
  -- Induction across `stepGrade`
  have hloop : ∀ (rem k : ℕ), kLo ≤ k → k + rem = kHi →
      ∀ (okA : Bool) (prev : Array (Array Int)) (acc out : Array (Array Int)),
        (∀ m, kLo ≤ m → m ≤ k →
          (globalUSymArr resetStep cNum sNum hDen cInt sInt m).1 = true) →
        prev = (globalUSymArr resetStep cNum sNum hDen cInt sInt k).2 →
        acc.size = k - kLo →
        (∀ r, kLo ≤ r → r < k →
          let cnt := min (2 * r + 2) (N - r)
          (acc.getD (r - kLo) #[]).size = cnt ∧
            ∀ v < cnt,
              0 ≤ (acc.getD (r - kLo) #[]).getD v 0 ∧
              ((acc.getD (r - kLo) #[]).getD v 0 : ℤ) =
                ∑ p₂ ∈ range (r + 2), ∑ q₂ ∈ range (r + 1),
                  if p₂ + q₂ = v then dyadicQuarticRot b58Int N U_int W_int r p₂ q₂ ^ 2 else 0) →
        fastQuarticEnergyShard.stepGrade N resetStep cNum sNum hDen cInt sInt band33
          atten masks128 masks192 rem k okA prev acc = (true, out) →
        (∀ m, kLo ≤ m → m ≤ kHi →
          (globalUSymArr resetStep cNum sNum hDen cInt sInt m).1 = true) ∧
        out.size = kHi - kLo ∧
        ∀ r, kLo ≤ r → r < kHi →
          let cnt := min (2 * r + 2) (N - r)
          (out.getD (r - kLo) #[]).size = cnt ∧
            ∀ v < cnt,
              0 ≤ (out.getD (r - kLo) #[]).getD v 0 ∧
              ((out.getD (r - kLo) #[]).getD v 0 : ℤ) =
                ∑ p₂ ∈ range (r + 2), ∑ q₂ ∈ range (r + 1),
                  if p₂ + q₂ = v then dyadicQuarticRot b58Int N U_int W_int r p₂ q₂ ^ 2 else 0 := by
    intro rem; induction rem with
    | zero =>
      intro k _ hk_eq _ _ acc out hglob _ hsz hacc hstep
      unfold fastQuarticEnergyShard.stepGrade at hstep
      rcases Prod.mk.inj hstep with ⟨_, rfl⟩
      have hkHi : k = kHi := by omega
      subst hkHi
      exact ⟨hglob, hsz, hacc⟩
    | succ rem' ih =>
      intro k hkLo hk_eq okA prev acc out hglob hprev hsz hacc hstep
      have hkN : k < N := by omega
      set n := k + 1
      unfold fastQuarticEnergyShard.stepGrade at hstep
      dsimp only at hstep
      have hok_step := fastQuartic_stepGrade_ok_true N resetStep cNum sNum hDen cInt sInt
        atten masks128 masks192 band33 rem' (k + 1) _ _ _ out hstep
      obtain ⟨_, hokNext⟩ := Bool.and_eq_true_iff.1 hok_step
      set nextPair := if n % resetStep == 0 then directUSymGrade58 cNum sNum hDen n
        else (true, fastAdvanceStep cInt sInt n prev)
      set next := nextPair.2
      have hglob_n : globalUSymArr resetStep cNum sNum hDen cInt sInt n = (true, next) := by
        dsimp only [n, next, nextPair] at hokNext ⊢
        unfold globalUSymArr
        by_cases hmod : (k + 1) % resetStep == 0
        · simp only [hmod, ↓reduceIte] at hokNext ⊢
          exact Prod.ext hokNext rfl
        · simp only [hmod, Bool.false_eq_true, ↓reduceIte]
          rw [← hprev]
          exact Prod.ext (hglob k hkLo le_rfl) rfl
      have hglob' : ∀ m, kLo ≤ m → m ≤ k + 1 →
          (globalUSymArr resetStep cNum sNum hDen cInt sInt m).1 = true := by
        intro m hm1 hm2
        rcases Nat.le_iff_lt_or_eq.1 hm2 with hlt | rfl
        · exact hglob m hm1 (Nat.le_of_lt_succ hlt)
        · exact congrArg Prod.fst hglob_n
      have hprev_bdd : ∀ p q : ℕ, |((prev.getD p #[]).getD q 0 : ℤ)| ≤ b58Int := by
        rw [hprev]; exact hglob_entry_bdd k (hglob k hkLo le_rfl)
      have hnext_bdd : ∀ p q : ℕ, |((next.getD p #[]).getD q 0 : ℤ)| ≤ b58Int := by
        have h2 : next = (globalUSymArr resetStep cNum sNum hDen cInt sInt n).2 :=
          (congrArg Prod.snd hglob_n).symm
        rw [h2]; exact hglob_entry_bdd n (congrArg Prod.fst hglob_n)
      -- Verify `tRows[p₂][j] = roundFixed b58Int (∑ i ∈ range (k + 2), W_int k i j * U_int (k + 1) p₂ i)`
      set width := min (N - k) (n + 1)
      set count := min (2 * k + 2) (N - k)
      set mBlk := 256
      set nBlk := (width + mBlk - 1) / mBlk
      set packedNext := Array.ofFn fun (bIdx : Fin nBlk) ↦
        packRowBlockWithPrefix 128 8 (n + 1) b58Int next (bIdx.val * mBlk)
      set tBlkCols : Array (Array (Array Int)) := Array.ofFn fun (bIdx : Fin nBlk) ↦
        let (pCols, prefs) := packedNext.getD bIdx.val (#[], #[])
        Array.ofFn fun (jIdx : Fin n) ↦
          let j := jIdx.val
          let first := j - 15
          let last := min n (j + 17)
          let bLen := last - first + 1
          let wCol := Array.ofFn fun (idx : Fin bLen) ↦
            let i := first + idx.val
            let m := i + 15 - j
            let p := min i j
            let q := min (n - i) (n - 1 - j)
            let bVal := ((band33.getD m #[]).getD p #[]).getD q 0
            mulFixedK b58Int bVal (atten.getD (2 * k + 1 - i - j) 0)
          swarRoundBandBlock 128 8 bLen b58Int masks128 pCols prefs wCol first
      set tRows : Array (Array Int) := Array.ofFn fun (p2Idx : Fin width) ↦
        let blk := p2Idx.val / mBlk
        let c := p2Idx.val % mBlk
        let cols := tBlkCols.getD blk #[]
        Array.ofFn fun (jIdx : Fin n) ↦ (cols.getD jIdx.val #[]).getD c 0
      have htRows_spec : ∀ p₂ < width, ∀ j < n,
          (tRows.getD p₂ #[]).getD j 0 =
            roundFixed b58Int (∑ i ∈ range (k + 2), W_int k i j * U_int (k + 1) p₂ i) ∧
          |((tRows.getD p₂ #[]).getD j 0 : ℤ)| ≤ b58Int := by
        intro p₂ hp₂ j hj
        have hmBlk_pos : 0 < mBlk := by decide
        have hblk_lt : p₂ / mBlk < nBlk := by
          have hmul : (p₂ / mBlk + 1) * mBlk ≤ width + mBlk - 1 := by
            have hdm := Nat.div_mul_le_self p₂ mBlk
            calc (p₂ / mBlk + 1) * mBlk = (p₂ / mBlk) * mBlk + mBlk := by ring
              _ ≤ p₂ + mBlk := Nat.add_le_add_right hdm mBlk
              _ ≤ width + mBlk - 1 := by omega
          calc p₂ / mBlk + 1 = ((p₂ / mBlk + 1) * mBlk) / mBlk :=
                (Nat.mul_div_cancel _ hmBlk_pos).symm
            _ ≤ (width + mBlk - 1) / mBlk := Nat.div_le_div_right hmul
        have hc_lt : p₂ % mBlk < 1 <<< 8 := Nat.mod_lt p₂ hmBlk_pos
        have hpN_get : packedNext.getD (p₂ / mBlk) (#[], #[]) =
            packRowBlockWithPrefix 128 8 (n + 1) b58Int next ((p₂ / mBlk) * mBlk) := by
          dsimp only [packedNext]; rw [array_ofFn_getD _ (p₂ / mBlk) (#[], #[]) hblk_lt]
        generalize hpr : packRowBlockWithPrefix 128 8 (n + 1) b58Int next
          ((p₂ / mBlk) * mBlk) = pr at hpN_get
        rcases pr with ⟨pCols, prefs⟩
        dsimp only [tRows]
        rw [array_ofFn_getD _ p₂ #[] hp₂]; dsimp only
        rw [array_ofFn_getD _ j 0 hj]; dsimp only
        dsimp only [tBlkCols]
        rw [array_ofFn_getD _ (p₂ / mBlk) #[] hblk_lt]
        dsimp only
        unfold Array.getD at hpN_get
        rw [hpN_get]
        dsimp only
        rw [array_ofFn_getD _ j #[] hj]; dsimp only
        set first := j - 15
        set last := min n (j + 17)
        set bLen := last - first + 1
        have hfl : first ≤ last := by dsimp [first, last, n]; omega
        have hbLen160 : bLen ≤ 160 := by dsimp [bLen, first, last, n]; omega
        have hslice : first + bLen ≤ n + 1 := by dsimp [bLen, first, last]; omega
        set wCol := Array.ofFn fun (idx : Fin bLen) ↦
          let i := first + idx.val
          let m := i + 15 - j
          let p := min i j
          let q := min (n - i) (n - 1 - j)
          let bVal := ((band33.getD m #[]).getD p #[]).getD q 0
          mulFixedK b58Int bVal (atten.getD (2 * k + 1 - i - j) 0)
        have hwCol_spec : ∀ idx < bLen,
            wCol.getD idx 0 = W_int k (first + idx) j ∧ |wCol.getD idx 0| ≤ b58Int := by
          intro idx hidx
          dsimp only [wCol]
          rw [array_ofFn_getD _ idx 0 hidx]; dsimp only
          rw [mulFixedK_eq_mulFixed b58Int_nonneg]
          refine ⟨?_, abs_mulFixed_le b58Int_nonneg _ _⟩
          dsimp only [W_int, dyadicQuarticWick, bandFn]
          have hcond : first + idx ≤ k + 1 ∧ j ≤ k ∧ j ≤ first + idx + 15 ∧
              first + idx ≤ j + 17 := by dsimp [first, last, bLen, n] at hidx hj ⊢; omega
          rw [ite_eq_left hcond]
          have hd_le : 2 * k + 1 - (first + idx) - j ≤ 2 * N := by omega
          rw [(hatten_spec _ hd_le).1]
          have hn1 : n - 1 = k := rfl
          rfl
        obtain ⟨_, hband_dot⟩ := swarRoundBandBlock_spec (le_refl 128) 8 (n + 1) bLen first
          hbLen160 hslice rfl next ((p₂ / mBlk) * mBlk) hpr.symm wCol
          (fun c _ l _ ↦ hnext_bdd _ _)
          (fun idx hidx ↦ (hwCol_spec idx hidx).2)
        rw [hband_dot (p₂ % mBlk) hc_lt, ← b58Int_eq]
        have hid_p2 : (p₂ / mBlk) * mBlk + p₂ % mBlk = p₂ := by
          rw [Nat.mul_comm (p₂ / mBlk) mBlk]; exact Nat.div_add_mod p₂ mBlk
        have hnext_U : ∀ i : ℕ, (next.getD p₂ #[]).getD i 0 = U_int (k + 1) p₂ i := by
          intro i; dsimp only [U_int, globalUSymInt]; rw [show k + 1 = n from rfl, hglob_n]
        have hsum_eq : (∑ idx ∈ range bLen,
              (next.getD ((p₂ / mBlk) * mBlk + p₂ % mBlk) #[]).getD (first + idx) 0 *
                wCol.getD idx 0) =
            ∑ i ∈ range (k + 2), W_int k i j * U_int (k + 1) p₂ i := by
          rw [hid_p2]
          have h1 : (∑ idx ∈ range bLen,
                (next.getD p₂ #[]).getD (first + idx) 0 * wCol.getD idx 0) =
              ∑ idx ∈ range bLen, W_int k (first + idx) j * U_int (k + 1) p₂ (first + idx) :=
            sum_congr rfl fun idx hidx ↦ by
              rw [(hwCol_spec idx (mem_range.1 hidx)).1, hnext_U (first + idx), mul_comm]
          rw [h1, show bLen = (first + bLen) - first by omega,
            ← sum_Ico_eq_sum_range (fun i ↦ W_int k i j * U_int (k + 1) p₂ i) first (first + bLen)]
          have hsub_Ico : Ico first (first + bLen) ⊆ range (k + 2) := by
            intro i hi; rw [mem_Ico] at hi; rw [mem_range]; omega
          refine sum_subset hsub_Ico fun i hi hinot ↦ ?_
          rw [mem_range] at hi; rw [mem_Ico] at hinot
          have hW0 : W_int k i j = 0 := by
            dsimp only [W_int, dyadicQuarticWick]
            refine ite_eq_right fun hc ↦ hinot ?_
            dsimp [first, last, bLen, n] at *; omega
          rw [hW0, zero_mul]
        rw [hsum_eq]
        exact ⟨rfl, abs_roundFixed_le b58Int_nonneg _⟩
      have htRows_bdd_all : ∀ p₂ : ℕ, ∀ j < n, |((tRows.getD p₂ #[]).getD j 0 : ℤ)| ≤ b58Int := by
        intro p₂ j hj
        by_cases hp₂ : p₂ < width
        · exact (htRows_spec p₂ hp₂ j hj).2
        · have hge : tRows.size ≤ p₂ := by dsimp [tRows]; rw [Array.size_ofFn]; omega
          rw [array_getD_of_ge tRows p₂ #[] hge]; simp [Array.getD, b58Int_nonneg]
      -- Verify `zBlkCols` matches `dyadicQuarticRot b58Int N U_int W_int k p₂ q₂`
      set wBitsZ := if n < 1024 then 128 else 192
      set masksZ := if n < 1024 then masks128 else masks192
      have hmasksZ : masksZ = buildTreeMasks wBitsZ 8 := by
        dsimp only [masksZ, wBitsZ, masks128, masks192]; split_ifs <;> rfl
      have hfitZ : n * 2 ^ 118 < 1 <<< wBitsZ := by
        dsimp only [wBitsZ]
        split_ifs with h1024
        · rw [shiftLeft_eq_mul_pow, one_mul]
          calc n * 2 ^ 118 ≤ 1023 * 2 ^ 118 := Nat.mul_le_mul_right _ (by omega)
            _ < 2 ^ 128 := by decide
        · rw [shiftLeft_eq_mul_pow, one_mul]
          have hn_le : n ≤ 1920 := by dsimp [n]; omega
          calc n * 2 ^ 118 ≤ 1920 * 2 ^ 118 := Nat.mul_le_mul_right _ hn_le
            _ < 2 ^ 192 := by decide
      set zBlkCols : Array (Array (Array Int)) := Array.ofFn fun (bIdx : Fin nBlk) ↦
        let p2_0 := bIdx.val * mBlk
        let maxQ2 := min n (count - min count p2_0)
        let (pCols, sumT) := packRowBlock wBitsZ 8 n b58Int tRows p2_0
        Array.ofFn fun (q2Idx : Fin maxQ2) ↦
          swarRoundDotBlock wBitsZ 8 n b58Int masksZ pCols sumT (prev.getD q2Idx.val #[])
      have hz_spec : ∀ p₂ < width, ∀ q₂ < n, p₂ + q₂ < count →
          (((zBlkCols.getD (p₂ / mBlk) #[]).getD q₂ #[]).getD (p₂ % mBlk) 0 : ℤ) =
            dyadicQuarticRot b58Int N U_int W_int k p₂ q₂ := by
        intro p₂ hp₂ q₂ hq₂ hpq_cnt
        have hmBlk_pos : 0 < mBlk := by decide
        have hblk_lt : p₂ / mBlk < nBlk := by
          have hmul : (p₂ / mBlk + 1) * mBlk ≤ width + mBlk - 1 := by
            have hdm := Nat.div_mul_le_self p₂ mBlk
            calc (p₂ / mBlk + 1) * mBlk = (p₂ / mBlk) * mBlk + mBlk := by ring
              _ ≤ p₂ + mBlk := Nat.add_le_add_right hdm mBlk
              _ ≤ width + mBlk - 1 := by omega
          calc p₂ / mBlk + 1 = ((p₂ / mBlk + 1) * mBlk) / mBlk :=
                (Nat.mul_div_cancel _ hmBlk_pos).symm
            _ ≤ (width + mBlk - 1) / mBlk := Nat.div_le_div_right hmul
        have hc_lt : p₂ % mBlk < 1 <<< 8 := Nat.mod_lt p₂ hmBlk_pos
        have hp2_0_le : (p₂ / mBlk) * mBlk ≤ p₂ := Nat.div_mul_le_self p₂ mBlk
        have hq2_max : q₂ < min n (count - min count ((p₂ / mBlk) * mBlk)) := by omega
        dsimp only [zBlkCols]
        rw [array_ofFn_getD _ (p₂ / mBlk) #[] hblk_lt]; dsimp only
        rw [array_ofFn_getD _ q₂ #[] hq2_max]
        generalize hpT : packRowBlock wBitsZ 8 n b58Int tRows ((p₂ / mBlk) * mBlk) = prT
        rcases prT with ⟨pCols, sumT⟩
        obtain ⟨_, hdot⟩ := swarRoundDotBlock_spec_gen hfitZ hmasksZ tRows ((p₂ / mBlk) * mBlk)
          hpT.symm (prev.getD q₂ #[])
          (fun c _ j hj ↦ htRows_bdd_all _ j hj)
          (fun j _ ↦ hprev_bdd q₂ j)
        have hid_p2 : (p₂ / mBlk) * mBlk + p₂ % mBlk = p₂ := by
          rw [Nat.mul_comm (p₂ / mBlk) mBlk]; exact Nat.div_add_mod p₂ mBlk
        rw [hdot (p₂ % mBlk) hc_lt, hid_p2, ← b58Int_eq]
        dsimp only [dyadicQuarticRot]
        have hrot_cond : k < N ∧ p₂ ≤ k + 1 ∧ q₂ ≤ k ∧ k + p₂ + q₂ < N := by
          dsimp [width, count, n] at hp₂ hq₂ hpq_cnt; omega
        rw [ite_eq_left hrot_cond]
        congr 1
        refine sum_congr rfl fun j hj ↦ ?_
        have hj_n : j < n := mem_range.1 hj
        rw [(htRows_spec p₂ hp₂ j hj_n).1]
        congr 1
        dsimp only [U_int, globalUSymInt]
        rw [← hprev]
      -- Verify `energyK`
      set energyK : Array Int := Array.ofFn fun (vIdx : Fin count) ↦
        let v := vIdx.val
        let pLo := v - min v (n - 1)
        let pHi := min (width - 1) v
        if width == 0 || pHi < pLo then 0
        else
          sumInt (pHi - pLo + 1) fun off ↦
            let p2 := pLo + off
            let q2 := v - p2
            let z := ((zBlkCols.getD (p2 / mBlk) #[]).getD q2 #[]).getD (p2 % mBlk) 0
            z * z
      have heK_spec : energyK.size = count ∧
          ∀ v < count,
            0 ≤ energyK.getD v 0 ∧
            (energyK.getD v 0 : ℤ) =
              ∑ p₂ ∈ range (k + 2), ∑ q₂ ∈ range (k + 1),
                if p₂ + q₂ = v then dyadicQuarticRot b58Int N U_int W_int k p₂ q₂ ^ 2 else 0 := by
        refine ⟨Array.size_ofFn, fun v hv ↦ ?_⟩
        dsimp only [energyK]
        rw [array_ofFn_getD _ v 0 hv]; dsimp only
        set pLo := v - min v (n - 1)
        set pHi := min (width - 1) v
        have hw_pos : 0 < width := by dsimp [width, n]; omega
        have hpLo_Hi : pLo ≤ pHi := by dsimp [pLo, pHi, width, count, n] at hv ⊢; omega
        have hcond_f : (width == 0 || decide (pHi < pLo)) = false := by
          have h1 : (width == 0) = false := beq_eq_false_iff_ne.2 hw_pos.ne'
          have h2 : decide (pHi < pLo) = false := decide_eq_false (not_lt.2 hpLo_Hi)
          rw [h1, h2]; rfl
        change (if (width == 0 || decide (pHi < pLo)) = true then 0 else _) ≥ 0 ∧ _
        rw [hcond_f]
        simp only [Bool.false_eq_true, ↓reduceIte, ge_iff_le]
        rw [sumInt_eq_finset_sum]
        refine ⟨sum_nonneg fun off _ ↦ mul_self_nonneg _, ?_⟩
        have hterm_eq : ∀ off ∈ range (pHi - pLo + 1),
            let p2 := pLo + off
            let q2 := v - p2
            (((zBlkCols.getD (p2 / mBlk) #[]).getD q2 #[]).getD (p2 % mBlk) 0) *
              (((zBlkCols.getD (p2 / mBlk) #[]).getD q2 #[]).getD (p2 % mBlk) 0) =
            dyadicQuarticRot b58Int N U_int W_int k p2 q2 ^ 2 := by
          intro off hoff
          have hoff_lt : off < pHi - pLo + 1 := mem_range.1 hoff
          have hp2_w : pLo + off < width := by dsimp [pLo, pHi] at hoff_lt ⊢; omega
          have hq2_n : v - (pLo + off) < n := by dsimp [pLo, pHi, n] at hoff_lt ⊢; omega
          have hpq_v : (pLo + off) + (v - (pLo + off)) = v := by
            dsimp [pLo, pHi] at hoff_lt ⊢; omega
          dsimp only
          rw [hz_spec (pLo + off) hp2_w (v - (pLo + off)) hq2_n (by omega), sq]
        rw [sum_congr rfl hterm_eq,
          show pHi - pLo + 1 = (pHi + 1) - pLo by omega,
          ← sum_Ico_eq_sum_range
              (fun p₂ ↦ dyadicQuarticRot b58Int N U_int W_int k p₂ (v - p₂) ^ 2) pLo (pHi + 1)]
        have hsub_p2 : Ico pLo (pHi + 1) ⊆ range (k + 2) := by
          intro p2 hp2; rw [mem_Ico] at hp2; rw [mem_range]
          dsimp [pHi, width, n] at hp2; omega
        calc ∑ p₂ ∈ Ico pLo (pHi + 1), dyadicQuarticRot b58Int N U_int W_int k p₂ (v - p₂) ^ 2
            = ∑ p₂ ∈ Ico pLo (pHi + 1),
                ∑ q₂ ∈ range (k + 1),
                  if p₂ + q₂ = v then dyadicQuarticRot b58Int N U_int W_int k p₂ q₂ ^ 2 else 0 := by
              refine sum_congr rfl fun p₂ hp₂ ↦ ?_
              rw [mem_Ico] at hp₂
              have hq_mem : v - p₂ ∈ range (k + 1) := by
                rw [mem_range]; dsimp [pLo, pHi, n] at hp₂; omega
              have hp2_le_v : p₂ ≤ v := by dsimp [pHi] at hp₂; omega
              rw [sum_eq_single (v - p₂)]
              · rw [ite_eq_left (by omega)]
              · intro q₂ _ hne; exact ite_eq_right (by omega)
              · intro hnot; exact (hnot hq_mem).elim
          _ = ∑ p₂ ∈ range (k + 2), ∑ q₂ ∈ range (k + 1),
                if p₂ + q₂ = v then dyadicQuarticRot b58Int N U_int W_int k p₂ q₂ ^ 2 else 0 := by
              refine sum_subset hsub_p2 fun p₂ hp₂ hnot ↦ ?_
              rw [mem_range] at hp₂; rw [mem_Ico] at hnot
              refine sum_eq_zero fun q₂ hq₂ ↦ ?_
              rw [mem_range] at hq₂
              by_cases heq_v : p₂ + q₂ = v
              · exfalso; apply hnot
                dsimp [pLo, pHi, width, count, n] at hv ⊢
                omega
              · exact ite_eq_right heq_v
      refine ih (k + 1) (by omega) (by omega) _ next (acc.push energyK) out hglob'
        (congrArg Prod.snd hglob_n).symm
        (by rw [Array.size_push, hsz]; omega)
        (fun r hr1 hr2 ↦ ?_) hstep
      rcases Nat.lt_succ_iff_lt_or_eq.1 hr2 with hlt | rfl
      · rw [array_push_getD_lt_wide acc energyK #[] (by omega)]
        exact hacc r hr1 hlt
      · rw [array_push_getD_eq_wide acc energyK #[] hsz]
        exact heK_spec
  obtain ⟨hglob_all, hsz_out, hout_spec⟩ := hloop (kHi - kLo) kLo le_rfl (by omega) _ _
    (Array.mkEmpty (kHi - kLo)) energies
    (fun m hm1 hm2 ↦ by
      have hm_eq : m = kLo := by omega
      subst hm_eq
      exact congrArg Prod.fst huInit_glob)
    (congrArg Prod.snd huInit_glob).symm
    (by simp)
    (fun r hr1 hr2 ↦ (by omega : False).elim)
    hok
  exact ⟨hrs_pos, hkLo_Hi, hkHi_N, hkLo_mod, hglob_all, hsz_out, hout_spec⟩

/-- Truncated polynomial multiplication `polyMulTrunc N a b` agrees on all coefficients `k < N`
with `P * Q` whenever `a` and `b` represent `P` and `Q` on degrees `< N`. -/
lemma polyMulTrunc_spec (N : ℕ) (a b : Array Int) (P Q : ℝ[X])
    (ha : ∀ i < N, ((a.getD i 0 : ℤ) : ℝ) = P.coeff i)
    (hb : ∀ j < N, ((b.getD j 0 : ℤ) : ℝ) = Q.coeff j) :
    (polyMulTrunc N a b).size = N ∧
      ∀ k < N, (((polyMulTrunc N a b).getD k 0 : ℤ) : ℝ) = (P * Q).coeff k := by
  unfold polyMulTrunc
  set na := min N a.size
  set nb := min N b.size
  refine ⟨Array.size_ofFn, fun k hk ↦ ?_⟩
  rw [array_ofFn_getD _ k 0 hk]; dsimp only
  set iLo := k - min k (nb - 1)
  set iHi := min (na - 1) k
  rw [coeff_mul, Finset.Nat.sum_antidiagonal_eq_sum_range_succ fun i j ↦ P.coeff i * Q.coeff j]
  have hrhs_arr : ∑ i ∈ range (k + 1), P.coeff i * Q.coeff (k - i) =
      ∑ i ∈ range (k + 1), ((a.getD i 0 : ℤ) : ℝ) * ((b.getD (k - i) 0 : ℤ) : ℝ) :=
    sum_congr rfl fun i hi ↦ by
      have hik : i ≤ k := Nat.lt_succ_iff.1 (mem_range.1 hi)
      rw [ha i (by omega), hb (k - i) (by omega)]
  rw [hrhs_arr]
  have hvanish : ∀ i ∈ range (k + 1),
      (na = 0 ∨ nb = 0 ∨ i < iLo ∨ iHi < i) →
      ((a.getD i 0 : ℤ) : ℝ) * ((b.getD (k - i) 0 : ℤ) : ℝ) = 0 := by
    intro i hi hcond
    have hik : i ≤ k := Nat.lt_succ_iff.1 (mem_range.1 hi)
    by_cases hia : a.size ≤ i
    · rw [array_getD_of_ge a i 0 hia]; simp
    · by_cases hjb : b.size ≤ k - i
      · rw [array_getD_of_ge b (k - i) 0 hjb]; simp
      · exfalso
        dsimp [na, nb, iLo, iHi] at hcond
        omega
  by_cases hcond : ((na == 0 || nb == 0) || decide (iHi < iLo)) = true
  · simp only [hcond, ↓reduceIte, Int.cast_zero]
    symm
    refine sum_eq_zero fun i hi ↦ hvanish i hi ?_
    simp only [Bool.or_eq_true, beq_iff_eq, decide_eq_true_eq] at hcond
    rcases hcond with (h1 | h2) | h3
    · exact Or.inl h1
    · exact Or.inr (Or.inl h2)
    · exact Or.inr (Or.inr (by omega))
  · simp only [hcond, Bool.false_eq_true, ↓reduceIte]
    rw [sumInt_eq_finset_sum, Int.cast_sum]
    simp only [Bool.or_eq_true, beq_iff_eq, decide_eq_true_eq, not_or, not_lt] at hcond
    obtain ⟨⟨hna0, hnb0⟩, hiLo_Hi⟩ := hcond
    have hterm : ∀ off ∈ range (iHi - iLo + 1),
        (((a.getD (iLo + off) 0 * b.getD (k - (iLo + off)) 0 : ℤ) : ℝ)) =
          ((a.getD (iLo + off) 0 : ℤ) : ℝ) * ((b.getD (k - (iLo + off)) 0 : ℤ) : ℝ) :=
      fun _ _ ↦ Int.cast_mul _ _
    rw [sum_congr rfl hterm,
      show iHi - iLo + 1 = (iHi + 1) - iLo by omega,
      ← sum_Ico_eq_sum_range
          (fun i ↦ ((a.getD i 0 : ℤ) : ℝ) * ((b.getD (k - i) 0 : ℤ) : ℝ)) iLo (iHi + 1)]
    have hsub : Ico iLo (iHi + 1) ⊆ range (k + 1) := by
      intro i hi; rw [mem_Ico] at hi; rw [mem_range]; dsimp [iHi] at hi; omega
    refine sum_subset hsub fun i hi hinot ↦ ?_
    rw [mem_Ico] at hinot
    exact hvanish i hi (Or.inr (Or.inr (by omega)))

lemma buildPolyPows_spec (N : ℕ) (p : Array Int) (P : ℝ[X])
    (hp : ∀ k < N, ((p.getD k 0 : ℤ) : ℝ) = P.coeff k) (h : ℕ) :
    (buildPolyPows N p h).size = h + 1 ∧
      ∀ i ≤ h, ∀ k < N,
        ((((buildPolyPows N p h).getD i #[]).getD k 0 : ℤ) : ℝ) = (P ^ i).coeff k := by
  unfold buildPolyPows
  set onePoly : Array Int := Array.ofFn fun (idx : Fin N) ↦ if idx.val == 0 then 1 else 0
  have hone : ∀ k < N, ((onePoly.getD k 0 : ℤ) : ℝ) = (P ^ 0).coeff k := by
    intro k hk
    dsimp only [onePoly]
    rw [array_ofFn_getD _ k 0 hk, pow_zero, coeff_one]
    cases k <;> simp
  have hloop : ∀ (rem step : ℕ) (cur : Array Int) (acc : Array (Array Int)),
      acc.size = step + 1 →
      (∀ k < N, ((cur.getD k 0 : ℤ) : ℝ) = (P ^ step).coeff k) →
      (∀ i ≤ step, ∀ k < N, (((acc.getD i #[]).getD k 0 : ℤ) : ℝ) = (P ^ i).coeff k) →
      (buildPolyPows.loop N p rem cur acc).size = step + 1 + rem ∧
        ∀ i ≤ step + rem, ∀ k < N,
          ((((buildPolyPows.loop N p rem cur acc).getD i #[]).getD k 0 : ℤ) : ℝ) =
            (P ^ i).coeff k := by
    intro rem; induction rem with
    | zero =>
      intro step cur acc hsz _ hacc
      unfold buildPolyPows.loop
      exact ⟨by omega, fun i hi k hk ↦ hacc i (by omega) k hk⟩
    | succ rem' ih =>
      intro step cur acc hsz hcur hacc
      unfold buildPolyPows.loop
      set nxt := polyMulTrunc N cur p
      have hnxt : ∀ k < N, ((nxt.getD k 0 : ℤ) : ℝ) = (P ^ (step + 1)).coeff k := by
        intro k hk
        rw [pow_succ]
        exact (polyMulTrunc_spec N cur p (P ^ step) P hcur hp).2 k hk
      obtain ⟨hsz', hacc'⟩ := ih (step + 1) nxt (acc.push nxt)
        (by rw [Array.size_push, hsz]) hnxt fun i hi k hk ↦ by
          rcases Nat.le_iff_lt_or_eq.1 hi with hlt | rfl
          · rw [array_push_getD_lt_wide acc nxt #[] (by omega)]
            exact hacc i (Nat.le_of_lt_succ hlt) k hk
          · rw [array_push_getD_eq_wide acc nxt #[] hsz]; exact hnxt k hk
      change (buildPolyPows.loop N p rem' nxt (acc.push nxt)).size = step + 1 + (rem' + 1) ∧
        ∀ i ≤ step + (rem' + 1), ∀ k < N,
          ((((buildPolyPows.loop N p rem' nxt (acc.push nxt)).getD i #[]).getD k 0 : ℤ) : ℝ) =
            (P ^ i).coeff k
      exact ⟨by omega, fun i hi k hk ↦ hacc' i (by omega) k hk⟩
  obtain ⟨hsz, hget⟩ := hloop h 0 onePoly #[onePoly] rfl hone fun i hi k hk ↦ by
    have hi0 : i = 0 := by omega
    subst hi0; exact hone k hk
  have hsz' : (buildPolyPows.loop N p h onePoly #[onePoly]).size = h + 1 := by omega
  exact ⟨hsz', fun i hi k hk ↦ hget i (by omega) k hk⟩

/-- Grade-slice `[kLo, kHi)` contribution to `quarticHeadApprox N h ΔP ΔQ E_hat`. -/
def quarticShardHeadApprox (N h kLo kHi : ℕ) (ΔP ΔQ : ℝ[X]) (E_hat : ℕ → ℕ → ℝ) : ℝ[X] :=
  ∑ i ∈ range (h + 1), ∑ j ∈ range (h + 1 - i),
    ΔP ^ i * ΔQ ^ j *
      ∑ k ∈ Ico kLo kHi, ∑ v ∈ range (min (2 * k + 2) (N - k)),
        monomial (k + v)
          ((-1 : ℝ) ^ v * E_hat k v *
            (((2 * k + 1 - v).choose i : ℕ) : ℝ) * ((v.choose j : ℕ) : ℝ))

lemma quarticShardHeadApprox_add (N h : ℕ) {k₁ k₂ k₃ : ℕ} (h12 : k₁ ≤ k₂) (h23 : k₂ ≤ k₃)
    (ΔP ΔQ : ℝ[X]) (E_hat : ℕ → ℕ → ℝ) :
    quarticShardHeadApprox N h k₁ k₂ ΔP ΔQ E_hat +
        quarticShardHeadApprox N h k₂ k₃ ΔP ΔQ E_hat =
      quarticShardHeadApprox N h k₁ k₃ ΔP ΔQ E_hat := by
  unfold quarticShardHeadApprox
  rw [← sum_add_distrib]
  refine sum_congr rfl fun i _ ↦ ?_
  rw [← sum_add_distrib]
  refine sum_congr rfl fun j _ ↦ ?_
  rw [← mul_add, sum_Ico_consecutive _ h12 h23]

lemma quarticShardHeadApprox_full (N h : ℕ) (ΔP ΔQ : ℝ[X]) (E_hat : ℕ → ℕ → ℝ) :
    quarticShardHeadApprox N h 0 N ΔP ΔQ E_hat = quarticHeadApprox N h ΔP ΔQ E_hat := by
  unfold quarticShardHeadApprox quarticHeadApprox
  simp only [Nat.Ico_zero_eq_range]

/-- **Soundness of `quarticHeadShardNumerators`**: for `kLo ≤ kHi ≤ N`, `0 < pInts.size`,
`1 < qInts.size`, `qInts.getD 0 0 = 0`, and `P = ofListQ (pInts / 10^15)`,
`Q = ofListQ (qInts / 10^15)`, defining `ΔP = P - 1` (`1 + ΔP = P`) and
`ΔQ` (`-X * (1 + ΔQ) = Q`), every entry `n < N` of `quarticHeadShardNumerators` divided by
`2 ^ 116 * (10 ^ 15) ^ 13` equals `(quarticShardHeadApprox N 13 kLo kHi ΔP ΔQ E_hat).coeff n`. -/
theorem quarticHeadShardNumerators_spec {N kLo kHi : ℕ} (hkLo : kLo ≤ kHi) (hkHi : kHi ≤ N)
    (pInts qInts : Array Int) (hp_sz : 0 < pInts.size) (hq_sz : 1 < qInts.size)
    (energies : Array (Array Int)) (E_hat : ℕ → ℕ → ℝ)
    (hE : ∀ k, kLo ≤ k → k < kHi → ∀ v < min (2 * k + 2) (N - k),
      E_hat k v = (((energies.getD (k - kLo) #[]).getD v 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 116)) :
    let d15 : ℝ := (10 : ℝ) ^ 15
    let ΔP : ℝ[X] := (arrToPoly pInts.size pInts - C d15) * C (d15⁻¹)
    let ΔQ : ℝ[X] :=
      (-(∑ j ∈ range (qInts.size - 1), C ((qInts.getD (j + 1) 0 : ℤ) : ℝ) * X ^ j) - C d15) *
        C (d15⁻¹)
    let out := quarticHeadShardNumerators N kLo kHi pInts qInts energies
    out.size = N ∧
      ∀ n < N,
        ((out.getD n 0 : ℤ) : ℝ) / (((2 : ℝ) ^ 116) * (d15 ^ 13)) =
          (quarticShardHeadApprox N 13 kLo kHi ΔP ΔQ E_hat).coeff n := by
  intro d15 ΔP ΔQ out
  have hd15_pos : 0 < d15 := by dsimp [d15]; positivity
  have hd15_ne : d15 ≠ 0 := hd15_pos.ne'
  unfold out quarticHeadShardNumerators
  dsimp only
  set dp : Array Int := Array.ofFn fun (i : Fin pInts.size) ↦
    if i.val == 0 then pInts.getD 0 0 - (10 : ℤ) ^ 15 else pInts.getD i.val 0
  set dqNeg : Array Int := Array.ofFn fun (i : Fin (qInts.size - 1)) ↦
    let v := qInts.getD (i.val + 1) 0
    if i.val == 0 then -(v + (10 : ℤ) ^ 15) else -v
  have hdp_coeff : ∀ k < N, ((dp.getD k 0 : ℤ) : ℝ) = (C d15 * ΔP).coeff k := by
    intro k _
    have hmul : C d15 * ΔP = arrToPoly pInts.size pInts - C d15 := by
      dsimp only [ΔP]
      rw [mul_comm (C d15), mul_assoc, ← map_mul, inv_mul_cancel₀ hd15_ne, map_one, mul_one]
    rw [hmul, coeff_sub, coeff_arrToPoly]
    by_cases hk_sz : k < pInts.size
    · dsimp only [dp]
      rw [array_ofFn_getD _ k 0 hk_sz, ite_eq_left hk_sz]
      cases k with
      | zero => rw [coeff_C_zero]; simp [d15]; norm_num
      | succ k' => simp [coeff_C_succ]
    · have hge : dp.size ≤ k := by dsimp [dp]; rw [Array.size_ofFn]; omega
      rw [array_getD_of_ge dp k 0 hge, ite_eq_right hk_sz]
      have hk0 : k ≠ 0 := by omega
      rw [coeff_C_of_ne_zero hk0]; simp
  have hdq_coeff : ∀ k < N, ((dqNeg.getD k 0 : ℤ) : ℝ) = (C d15 * ΔQ).coeff k := by
    intro k _
    have hmul : C d15 * ΔQ =
        -(∑ j ∈ range (qInts.size - 1), C ((qInts.getD (j + 1) 0 : ℤ) : ℝ) * X ^ j) - C d15 := by
      dsimp only [ΔQ]
      rw [mul_comm (C d15), mul_assoc, ← map_mul, inv_mul_cancel₀ hd15_ne, map_one, mul_one]
    rw [hmul, coeff_sub, coeff_neg, finsetSum_coeff]
    have hsum_k : (∑ j ∈ range (qInts.size - 1),
          (C ((qInts.getD (j + 1) 0 : ℤ) : ℝ) * X ^ j).coeff k) =
        if k < qInts.size - 1 then ((qInts.getD (k + 1) 0 : ℤ) : ℝ) else 0 := by
      have hterm : ∀ j ∈ range (qInts.size - 1),
          (C ((qInts.getD (j + 1) 0 : ℤ) : ℝ) * X ^ j).coeff k =
            if j = k then ((qInts.getD (j + 1) 0 : ℤ) : ℝ) else 0 := by
        intro j _
        rw [coeff_C_mul, coeff_X_pow]
        by_cases hkj : k = j
        · subst hkj; simp
        · have hjk : j ≠ k := Ne.symm hkj; simp [hkj, hjk]
      rw [sum_congr rfl hterm, sum_ite_eq' (range (qInts.size - 1)) k]
      by_cases hk : k < qInts.size - 1 <;> simp [hk]
    rw [hsum_k]
    by_cases hk_sz : k < qInts.size - 1
    · dsimp only [dqNeg]
      rw [array_ofFn_getD _ k 0 hk_sz, ite_eq_left hk_sz]
      cases k with
      | zero => rw [coeff_C_zero]; simp [d15]; ring
      | succ k' => simp [coeff_C_succ]
    · have hge : dqNeg.size ≤ k := by dsimp [dqNeg]; rw [Array.size_ofFn]; omega
      rw [array_getD_of_ge dqNeg k 0 hge, ite_eq_right hk_sz]
      have hk0 : k ≠ 0 := by omega
      rw [coeff_C_of_ne_zero hk0]; simp
  obtain ⟨_, hpowP⟩ := buildPolyPows_spec N dp (C d15 * ΔP) hdp_coeff 13
  obtain ⟨_, hpowQ⟩ := buildPolyPows_spec N dqNeg (C d15 * ΔQ) hdq_coeff 13
  obtain ⟨_, hch⟩ := buildChooseTable_spec (2 * N) 13
  set choose := buildChooseTable (2 * N) 13
  set nGrades := kHi - kLo
  set moments : Array (Array (Array Int)) :=
    Array.ofFn fun (iIdx : Fin 14) ↦
      let i := iIdx.val
      Array.ofFn fun (jIdx : Fin (14 - i)) ↦
        let j := jIdx.val
        Array.ofFn fun (nIdx : Fin N) ↦
          let n := nIdx.val
          sumInt nGrades fun idx ↦
            let k := kLo + idx
            let count := min (2 * k + 2) (N - k)
            if decide (k ≤ n ∧ n - k < count) then
              let v := n - k
              let w0 := (energies.getD idx #[]).getD v 0
              if w0 == 0 then 0
              else
                let u := 2 * k + 1 - v
                let w := if v % 2 == 1 then -w0 else w0
                let ci := (choose.getD u #[]).getD i 0
                let cj := (choose.getD v #[]).getD j 0
                w * ci * cj
            else 0
  let M_poly : ℕ → ℕ → ℝ[X] := fun i j ↦
    C ((2 : ℝ) ^ 116) *
      ∑ k ∈ Ico kLo kHi, ∑ v ∈ range (min (2 * k + 2) (N - k)),
        monomial (k + v)
          ((-1 : ℝ) ^ v * E_hat k v *
            (((2 * k + 1 - v).choose i : ℕ) : ℝ) * ((v.choose j : ℕ) : ℝ))
  have hmom_spec : ∀ i < 14, ∀ j < 14 - i, ∀ n < N,
      (((((moments.getD i #[]).getD j #[]).getD n 0 : ℤ)) : ℝ) = (M_poly i j).coeff n := by
    intro i hi j hj n hn
    dsimp only [moments]
    rw [array_ofFn_getD _ i #[] hi]; dsimp only
    rw [array_ofFn_getD _ j #[] hj]; dsimp only
    rw [array_ofFn_getD _ n 0 hn]; dsimp only
    rw [sumInt_eq_finset_sum, Int.cast_sum]
    dsimp only [M_poly]
    rw [coeff_C_mul, finsetSum_coeff]
    have hIco : kLo + nGrades = kHi := by dsimp [nGrades]; omega
    have hsub_g : kLo + nGrades - kLo = nGrades := by omega
    conv_rhs => rw [← hIco, sum_Ico_eq_sum_range, hsub_g, mul_sum]
    refine sum_congr rfl fun idx hidx ↦ ?_
    set k := kLo + idx
    have hk_lo : kLo ≤ k := Nat.le_add_right kLo idx
    have hk_hi : k < kHi := by have := mem_range.1 hidx; dsimp [k, nGrades] at *; omega
    set count := min (2 * k + 2) (N - k)
    rw [finsetSum_coeff]
    by_cases hkn : k ≤ n ∧ n - k < count
    · rw [ite_eq_left (decide_eq_true hkn)]
      set v := n - k
      have hv_mem : v ∈ range count := mem_range.2 hkn.2
      rw [sum_eq_single v]
      · have hkv_eq : k + v = n := by dsimp [v]; omega
        rw [coeff_monomial, Finsupp.single_apply, ite_eq_left hkv_eq]
        set w0 := (energies.getD idx #[]).getD v 0
        have hk_sub : k - kLo = idx := by dsimp [k]; omega
        have hE_kv := hE k hk_lo hk_hi v hkn.2
        rw [hk_sub] at hE_kv
        change E_hat k v = (w0 : ℝ) / ((2 : ℝ) ^ 116) at hE_kv
        have hw0_eq : (w0 : ℝ) = ((2 : ℝ) ^ 116) * E_hat k v := by
          rw [hE_kv]; field_simp
        by_cases hw0_z : w0 == 0
        · simp only [hw0_z, ↓reduceIte, Int.cast_zero]
          have hw0' : w0 = 0 := beq_iff_eq.1 hw0_z
          rw [hw0', Int.cast_zero, zero_div] at hE_kv
          rw [hE_kv]; ring
        · simp only [hw0_z, Bool.false_eq_true, ↓reduceIte]
          set u := 2 * k + 1 - v
          have hu_lt : u < 2 * N := by dsimp [u, v, count] at hkn ⊢; omega
          have hv_lt : v < 2 * N := by dsimp [v, count] at hkn ⊢; omega
          rw [(hch u hu_lt).2 i (by omega), (hch v hv_lt).2 j (by omega)]
          have hsign : ((if v % 2 == 1 then -w0 else w0 : ℤ) : ℝ) =
              (-1 : ℝ) ^ v * ((2 : ℝ) ^ 116) * E_hat k v := by
            rcases Nat.mod_two_eq_zero_or_one v with hpar | hpar
            · have hf : (v % 2 == 1) = false := by simp [hpar]
              rw [hf]; simp only [Bool.false_eq_true, ↓reduceIte, hw0_eq]
              have hp1 : (-1 : ℝ) ^ v = 1 := (Nat.even_iff.2 hpar).neg_one_pow
              rw [hp1]; ring
            · have ht : (v % 2 == 1) = true := by simp [hpar]
              rw [ht]; simp only [↓reduceIte, Int.cast_neg, hw0_eq]
              have hp1 : (-1 : ℝ) ^ v = -1 := (Nat.odd_iff.2 hpar).neg_one_pow
              rw [hp1]; ring
          rw [Int.cast_mul, Int.cast_mul, hsign]
          push_cast; ring
      · intro v' _ hne
        rw [coeff_monomial, Finsupp.single_apply, ite_eq_right (by dsimp [v] at hne; omega)]
      · intro hnot; exact (hnot hv_mem).elim
    · rw [ite_eq_right (by simpa [decide_eq_true_eq] using hkn), Int.cast_zero]
      symm
      rw [mul_eq_zero]; right
      refine sum_eq_zero fun v' hv' ↦ ?_
      have hv'_lt : v' < count := mem_range.1 hv'
      rw [coeff_monomial, Finsupp.single_apply, ite_eq_right (by omega)]
  set powP := buildPolyPows N dp 13
  set powQ := buildPolyPows N dqNeg 13
  set pairProds : Array (Array (Array Int)) :=
    Array.ofFn fun (iIdx : Fin 14) ↦
      let i := iIdx.val
      let pi := powP.getD i #[]
      Array.ofFn fun (jIdx : Fin (14 - i)) ↦
        let j := jIdx.val
        let pij := polyMulTrunc N pi (powQ.getD j #[])
        let r := (moments.getD i #[]).getD j #[]
        polyMulTrunc N pij r
  refine ⟨Array.size_ofFn, fun n hn ↦ ?_⟩
  rw [array_ofFn_getD _ n 0 hn]; dsimp only
  rw [sumInt_eq_finset_sum, Int.cast_sum, sum_div]
  unfold quarticShardHeadApprox
  rw [finsetSum_coeff]
  refine sum_congr rfl fun i hi ↦ ?_
  have hi14 : i < 14 := mem_range.1 hi
  rw [sumInt_eq_finset_sum, Int.cast_sum, sum_div, finsetSum_coeff]
  refine sum_congr rfl fun j hj ↦ ?_
  have hj14 : j < 14 - i := mem_range.1 hj
  dsimp only [pairProds]
  rw [array_ofFn_getD _ i #[] hi14]; dsimp only
  rw [array_ofFn_getD _ j #[] hj14]; dsimp only
  have hpij := (polyMulTrunc_spec N (powP.getD i #[]) (powQ.getD j #[])
    ((C d15 * ΔP) ^ i) ((C d15 * ΔQ) ^ j)
    (fun k hk ↦ hpowP i (by omega) k hk)
    (fun k hk ↦ hpowQ j (by omega) k hk)).2
  have hprod := (polyMulTrunc_spec N
    (polyMulTrunc N (powP.getD i #[]) (powQ.getD j #[]))
    ((moments.getD i #[]).getD j #[])
    (((C d15 * ΔP) ^ i) * ((C d15 * ΔQ) ^ j))
    (M_poly i j)
    hpij
    (hmom_spec i hi14 j hj14)).2 n hn
  push_cast
  rw [hprod]
  have hpoly_scale : (((C d15 * ΔP) ^ i) * ((C d15 * ΔQ) ^ j) * M_poly i j) =
      C (((2 : ℝ) ^ 116) * d15 ^ (i + j)) *
        (ΔP ^ i * ΔQ ^ j *
          ∑ k ∈ Ico kLo kHi, ∑ v ∈ range (min (2 * k + 2) (N - k)),
            monomial (k + v)
              ((-1 : ℝ) ^ v * E_hat k v *
                (((2 * k + 1 - v).choose i : ℕ) : ℝ) * ((v.choose j : ℕ) : ℝ))) := by
    dsimp only [M_poly]
    rw [mul_pow (C d15) ΔP i, mul_pow (C d15) ΔQ j,
      ← C_pow (a := d15) (n := i), ← C_pow (a := d15) (n := j), pow_add]
    simp only [map_mul]; ring
  rw [hpoly_scale, coeff_C_mul]
  have hd_comb : d15 ^ (i + j) * (((10 : ℝ) ^ 15) ^ (13 - i - j)) = d15 ^ 13 := by
    change d15 ^ (i + j) * d15 ^ (13 - i - j) = d15 ^ 13
    rw [← pow_add]
    congr 1; omega
  have hden_pos : (((2 : ℝ) ^ 116) * (d15 ^ 13)) ≠ 0 := by positivity
  rw [div_eq_iff hden_pos]
  linear_combination
    ((2 : ℝ) ^ 116) * (ΔP ^ i * ΔQ ^ j *
      ∑ k ∈ Ico kLo kHi, ∑ v ∈ range (min (2 * k + 2) (N - k)),
        monomial (k + v)
          ((-1 : ℝ) ^ v * E_hat k v *
            (((2 * k + 1 - v).choose i : ℕ) : ℝ) * ((v.choose j : ℕ) : ℝ))).coeff n * hd_comb

/-! ### 6a. Soundness of `unpackTreeLim`, `reflEnergyBlock`, and `reflModeEnergyCol` -/

private lemma unpackTreeAux_toList_spec (wBits : ℕ) (masks : Array ℕ) :
    ∀ (d w : ℕ) (acc : Array ℕ),
      (unpackTreeAux wBits masks d w acc).toList =
          acc.toList ++ (unpackTreeAux wBits masks d w #[]).toList ∧
        (unpackTreeAux wBits masks d w #[]).toList.length = 1 <<< d
  | 0, w, acc => by
    simp [unpackTreeAux, shiftLeft_eq_mul_pow]
  | d + 1, w, acc => by
    unfold unpackTreeAux
    dsimp only
    set m := masks.getD d 0
    set hs := wBits * (1 <<< d)
    obtain ⟨h1, hl1⟩ := unpackTreeAux_toList_spec wBits masks d (w &&& m) acc
    obtain ⟨h2, _⟩ := unpackTreeAux_toList_spec wBits masks d (w >>> hs)
      (unpackTreeAux wBits masks d (w &&& m) acc)
    obtain ⟨h2_emp, hl2⟩ := unpackTreeAux_toList_spec wBits masks d (w >>> hs)
      (unpackTreeAux wBits masks d (w &&& m) #[])
    obtain ⟨h1_emp, _⟩ := unpackTreeAux_toList_spec wBits masks d (w &&& m) #[]
    have h1_emp' : (unpackTreeAux wBits masks d (w &&& m) #[]).toList =
        (unpackTreeAux wBits masks d (w &&& m) #[]).toList := rfl
    clear h1_emp h1_emp'
    refine ⟨?_, ?_⟩
    · rw [h2, h1, h2_emp, List.append_assoc]
    · rw [h2_emp, List.length_append, hl1, hl2]
      simp only [shiftLeft_eq_mul_pow, pow_succ]
      omega

private lemma unpackTreeLimAux_toList_spec (wBits : ℕ) (masks : Array ℕ) :
    ∀ (d lim : ℕ), lim ≤ 1 <<< d →
      ∀ (w : ℕ) (acc : Array ℕ),
        (unpackTreeLimAux wBits masks d lim w acc).toList =
          acc.toList ++ ((unpackTreeAux wBits masks d w #[]).toList).take lim
  | 0, 0, _, w, acc => by
    simp [unpackTreeLimAux]
  | 0, lim + 1, hlim, w, acc => by
    have hl0 : lim = 0 := by simp [shiftLeft_eq_mul_pow] at hlim; omega
    subst hl0
    simp [unpackTreeLimAux, unpackTreeAux]
  | d + 1, 0, _, w, acc => by
    simp [unpackTreeLimAux]
  | d + 1, lim + 1, hlim, w, acc => by
    simp only [unpackTreeLimAux, unpackTreeAux]
    set half := 1 <<< d
    set m := masks.getD d 0
    set hs := wBits * half
    obtain ⟨_, hlen1⟩ := unpackTreeAux_toList_spec wBits masks d (w &&& m) #[]
    obtain ⟨h2_emp, _⟩ := unpackTreeAux_toList_spec wBits masks d (w >>> hs)
      (unpackTreeAux wBits masks d (w &&& m) #[])
    rw [h2_emp]
    by_cases hle : lim + 1 ≤ half
    · rw [ite_eq_left hle,
        unpackTreeLimAux_toList_spec wBits masks d (lim + 1) hle (w &&& m) acc,
        List.take_append_of_le_length (by omega)]
    · rw [ite_eq_right hle]
      have hsub_le : lim + 1 - half ≤ half := by
        have h2 : 1 <<< (d + 1) = half + half := by
          dsimp [half]; simp only [shiftLeft_eq_mul_pow, pow_succ]; omega
        omega
      rw [unpackTreeLimAux_toList_spec wBits masks d (lim + 1 - half) hsub_le (w >>> hs) _,
        unpackTreeLimAux_toList_spec wBits masks d half le_rfl (w &&& m) acc,
        List.take_of_length_le (by omega), List.append_assoc,
        List.take_append (i := lim + 1), hlen1]
      have htake1 : ((unpackTreeAux wBits masks d (w &&& m) #[]).toList).take (lim + 1) =
          (unpackTreeAux wBits masks d (w &&& m) #[]).toList :=
        List.take_of_length_le (by omega)
      rw [htake1]

lemma unpackTreeLim_spec (wBits d lim : ℕ) (masks : Array ℕ) (w : ℕ) :
    (unpackTreeLim wBits d lim masks w).size = min lim (1 <<< d) ∧
      ∀ c < min lim (1 <<< d),
        (unpackTreeLim wBits d lim masks w).getD c 0 =
          (unpackTree wBits d masks w).getD c 0 := by
  unfold unpackTreeLim unpackTree
  set k := min lim (1 <<< d)
  have hk_le : k ≤ 1 <<< d := min_le_right _ _
  have hlist1 := unpackTreeLimAux_toList_spec wBits masks d k hk_le w (Array.mkEmpty k)
  obtain ⟨hlist2, hlen2⟩ := unpackTreeAux_toList_spec wBits masks d w (Array.mkEmpty (1 <<< d))
  have hem1 : (Array.mkEmpty k : Array ℕ).toList = [] := rfl
  have hem2 : (Array.mkEmpty (1 <<< d) : Array ℕ).toList = [] := rfl
  rw [hem1, List.nil_append] at hlist1
  rw [hem2, List.nil_append] at hlist2
  have hsz1 : (unpackTreeLimAux wBits masks d k w (Array.mkEmpty k)).size = k := by
    rw [← Array.length_toList, hlist1, List.length_take, hlen2, min_eq_left hk_le]
  have hsz2 : (unpackTreeAux wBits masks d w (Array.mkEmpty (1 <<< d))).size = 1 <<< d := by
    rw [← Array.length_toList, hlist2, hlen2]
  refine ⟨hsz1, fun c hc ↦ ?_⟩
  have hc1 : c < (unpackTreeLimAux wBits masks d k w (Array.mkEmpty k)).size := by omega
  have hc2 : c < (unpackTreeAux wBits masks d w (Array.mkEmpty (1 <<< d))).size := by omega
  unfold Array.getD
  rw [dite_eq_left hc1, dite_eq_left hc2]
  change (unpackTreeLimAux wBits masks d k w (Array.mkEmpty k))[c]'hc1 =
    (unpackTreeAux wBits masks d w (Array.mkEmpty (1 <<< d)))[c]'hc2
  rw [← Array.getElem_toList (xs := unpackTreeLimAux wBits masks d k w (Array.mkEmpty k)),
    ← Array.getElem_toList (xs := unpackTreeAux wBits masks d w (Array.mkEmpty (1 <<< d)))]
  simp only [hlist1, hlist2, List.getElem_take]

theorem reflEnergyBlock_spec (d : ℕ) {w : ℕ} (hw : w ≤ 160) {active : ℕ} (hact : active ≤ 1 <<< d)
    {masks128 : Array ℕ} (hmasks : masks128 = buildTreeMasks 128 d)
    (tempRe tempIm : Array (Array Int)) (i0 : ℕ)
    {pReBlk pImBlk : Array ℕ × Array Int}
    (hpRe : pReBlk = packReflRowBlock d w tempRe i0)
    (hpIm : pImBlk = packReflRowBlock d w tempIm i0)
    (rRow : Array Int)
    {bShift : Array ℕ} {constBias : ℤ}
    (hrPrep : (bShift, constBias) =
      (Array.ofFn fun (lIdx : Fin w) ↦ (rRow.getD lIdx.val 0 + b58Int).toNat,
       b58Int * (sumInt w fun l ↦ rRow.getD l 0) + Int.ofNat w * b58Int * b58Int))
    (hRe_bdd : ∀ c < 1 <<< d, ∀ l < w, |(tempRe.getD (i0 + c) #[]).getD l 0| ≤ b58Int)
    (hIm_bdd : ∀ c < 1 <<< d, ∀ l < w, |(tempIm.getD (i0 + c) #[]).getD l 0| ≤ b58Int)
    (hR_bdd : ∀ l < w, |rRow.getD l 0| ≤ b58Int) :
    let out := reflEnergyBlock d w active masks128 pReBlk pImBlk bShift constBias
    out.size = active ∧
      ∀ c < active,
        (out.getD c 0 : ℤ) =
          let re := roundFixed (2 ^ 58)
            (∑ l ∈ range w, (tempRe.getD (i0 + c) #[]).getD l 0 * rRow.getD l 0)
          let im := roundFixed (2 ^ 58)
            (∑ l ∈ range w, (tempIm.getD (i0 + c) #[]).getD l 0 * rRow.getD l 0)
          (re ^ 2 + im ^ 2) / (2 ^ 26 : ℤ) := by
  intro out
  simp only [Prod.mk.injEq] at hrPrep
  obtain ⟨hbShift, hconstBias⟩ := hrPrep
  unfold packReflRowBlock at hpRe hpIm
  generalize hpRe0 : packRowBlock 128 d w b58Int tempRe i0 = prRe at hpRe
  generalize hpIm0 : packRowBlock 128 d w b58Int tempIm i0 = prIm at hpIm
  rcases prRe with ⟨cRe0, sRe0⟩
  rcases prIm with ⟨cIm0, sIm0⟩
  obtain ⟨_, hdotRe⟩ := swarRoundDotBlock_spec (le_refl 128) d hw hmasks tempRe i0
    hpRe0.symm rRow hRe_bdd hR_bdd
  obtain ⟨_, hdotIm⟩ := swarRoundDotBlock_spec (le_refl 128) d hw hmasks tempIm i0
    hpIm0.symm rRow hIm_bdd hR_bdd
  unfold out reflEnergyBlock
  subst hpRe; subst hpIm
  dsimp only
  refine ⟨Array.size_ofFn, fun c hc ↦ ?_⟩
  have hc_m : c < 1 <<< d := lt_of_lt_of_le hc hact
  rw [array_ofFn_getD _ c 0 hc]; dsimp only
  have hsum_congr : ∀ (cols : Array ℕ),
      (sumNat w fun l ↦
        let bs := bShift.getD l 0
        if bs == 0 then 0 else cols.getD l 0 * bs) =
      (sumNat w fun l ↦
        let bS := (rRow.getD l 0 + b58Int).toNat
        if bS == 0 then 0 else cols.getD l 0 * bS) := by
    intro cols
    rw [sumNat_eq_sum, sumNat_eq_sum]
    refine sum_congr rfl fun l hl ↦ ?_
    have hlw : l < w := mem_range.1 hl
    dsimp only
    rw [hbShift, array_ofFn_getD _ l 0 hlw]
  rw [hsum_congr cRe0, hsum_congr cIm0]
  obtain ⟨_, hunpRe⟩ := unpackTreeLim_spec 128 d active masks128
    (sumNat w fun l ↦
      let bS := (rRow.getD l 0 + b58Int).toNat
      if bS == 0 then 0 else cRe0.getD l 0 * bS)
  obtain ⟨_, hunpIm⟩ := unpackTreeLim_spec 128 d active masks128
    (sumNat w fun l ↦
      let bS := (rRow.getD l 0 + b58Int).toNat
      if bS == 0 then 0 else cIm0.getD l 0 * bS)
  have hc_min : c < min active (1 <<< d) := lt_min hc hc_m
  rw [hunpRe c hc_min, hunpIm c hc_min,
    array_ofFn_getD _ c 0 hc_m, array_ofFn_getD _ c 0 hc_m, hconstBias]
  dsimp only
  have hdr := hdotRe c hc_m
  have hdi := hdotIm c hc_m
  unfold swarRoundDotBlock swarRawDotBlock at hdr hdi
  rw [array_ofFn_getD _ c 0 hc_m, array_ofFn_getD _ c 0 hc_m] at hdr hdi
  dsimp only at hdr hdi
  have hsub_add : ∀ (u s cb : ℤ), u + -(b58Int * s) - cb = u - b58Int * s - cb :=
    fun _ _ _ ↦ by ring
  rw [hsub_add, hsub_add, hdr, hdi]
  set re := roundFixed (2 ^ 58)
    (∑ l ∈ range w, (tempRe.getD (i0 + c) #[]).getD l 0 * rRow.getD l 0)
  set im := roundFixed (2 ^ 58)
    (∑ l ∈ range w, (tempIm.getD (i0 + c) #[]).getD l 0 * rRow.getD l 0)
  have hnn : 0 ≤ re ^ 2 + im ^ 2 := add_nonneg (sq_nonneg re) (sq_nonneg im)
  rw [shiftRight_eq_div_pow, ← sq, ← sq]
  have hdiv_nat : ((((re ^ 2 + im ^ 2).toNat / 2 ^ 26 : ℕ) : ℤ)) =
      ((re ^ 2 + im ^ 2).toNat : ℤ) / (2 ^ 26 : ℤ) := by
    push_cast; rfl
  rw [hdiv_nat, Int.toNat_of_nonneg hnn]

theorem reflModeEnergyCol_spec (d : ℕ) {w : ℕ} (hw : w ≤ 160) (N : ℕ)
    {masks128 : Array ℕ} (hmasks : masks128 = buildTreeMasks 128 d)
    (aOrd bOrd : ℕ)
    (lRows cColsRe cColsIm rRows : Array (Array Int))
    (hL_bdd : ∀ i, ∀ p < 160, |(lRows.getD i #[]).getD p 0| ≤ b58Int)
    (hCRe_bdd : ∀ l < 160, ∀ p < 160, |(cColsRe.getD l #[]).getD p 0| ≤ b58Int)
    (hCIm_bdd : ∀ l < 160, ∀ p < 160, |(cColsIm.getD l #[]).getD p 0| ≤ b58Int)
    (hCRe_z : ∀ l, w ≤ l → l < 160 → ∀ p < 160, (cColsRe.getD l #[]).getD p 0 = 0)
    (hCIm_z : ∀ l, w ≤ l → l < 160 → ∀ p < 160, (cColsIm.getD l #[]).getD p 0 = 0)
    (hR_bdd : ∀ v, ∀ l < w, |(rRows.getD v #[]).getD l 0| ≤ b58Int)
    {rPreps : Array (Array ℕ × ℤ)} (hrPreps : rPreps = prepReflRRows N w rRows)
    {tempRe tempIm : Array (Array Int)}
    (htRe : tempRe = swarMatMulRound 128 d N 160 w b58Int lRows cColsRe)
    (htIm : tempIm = swarMatMulRound 128 d N 160 w b58Int lRows cColsIm)
    {pRe pIm : Array (Array ℕ × Array Int)}
    (hpRe : pRe = Array.ofFn fun (bIdx : Fin ((N + (1 <<< d) - 1) / (1 <<< d))) ↦
      packReflRowBlock d w tempRe (bIdx.val * (1 <<< d)))
    (hpIm : pIm = Array.ofFn fun (bIdx : Fin ((N + (1 <<< d) - 1) / (1 <<< d))) ↦
      packReflRowBlock d w tempIm (bIdx.val * (1 <<< d)))
    {j : ℕ} (hj : j < N) :
    let out := reflModeEnergyCol d w N masks128 aOrd bOrd rPreps pRe pIm j
    out.size = N - j ∧
      ∀ i < N - j,
        (out.getD i 0 : ℤ) =
          if aOrd / 2 ≤ i ∧ bOrd / 2 ≤ j then
            let u := i - aOrd / 2
            let v := j - bOrd / 2
            let re := dyadicMode (2 ^ 58) N
              (fun i' p ↦ (lRows.getD i' #[]).getD p 0)
              (fun p l ↦ (cColsRe.getD l #[]).getD p 0)
              (fun j' l ↦ (rRows.getD j' #[]).getD l 0) u v
            let im := dyadicMode (2 ^ 58) N
              (fun i' p ↦ (lRows.getD i' #[]).getD p 0)
              (fun p l ↦ (cColsIm.getD l #[]).getD p 0)
              (fun j' l ↦ (rRows.getD j' #[]).getD l 0) u v
            (re ^ 2 + im ^ 2) / (2 ^ 26 : ℤ)
          else 0 := by
  intro out
  obtain ⟨htRe_sz, htRe_spec⟩ := swarMatMulRound_spec (le_refl 128) d N (le_refl 160) w
    lRows cColsRe hL_bdd (fun l hl p hp ↦ hCRe_bdd l (lt_of_lt_of_le hl hw) p hp)
  obtain ⟨htIm_sz, htIm_spec⟩ := swarMatMulRound_spec (le_refl 128) d N (le_refl 160) w
    lRows cColsIm hL_bdd (fun l hl p hp ↦ hCIm_bdd l (lt_of_lt_of_le hl hw) p hp)
  rw [← htRe] at htRe_sz htRe_spec
  rw [← htIm] at htIm_sz htIm_spec
  have htRe_bdd : ∀ r, ∀ l < w, |(tempRe.getD r #[]).getD l 0| ≤ b58Int := by
    intro r l hl
    by_cases hr : r < N
    · exact ((htRe_spec r hr).2 l hl).1
    · rw [array_getD_of_ge tempRe r #[] (by rw [htRe_sz]; omega)]
      simp [Array.getD, b58Int_nonneg]
  have htIm_bdd : ∀ r, ∀ l < w, |(tempIm.getD r #[]).getD l 0| ≤ b58Int := by
    intro r l hl
    by_cases hr : r < N
    · exact ((htIm_spec r hr).2 l hl).1
    · rw [array_getD_of_ge tempIm r #[] (by rw [htIm_sz]; omega)]
      simp [Array.getD, b58Int_nonneg]
  unfold out reflModeEnergyCol
  dsimp only
  set len := N - j
  set halfA := aOrd / 2
  set halfB := bOrd / 2
  by_cases hgate : halfB ≤ j ∧ halfA < len
  · rw [ite_eq_left (decide_eq_true hgate)]
    refine ⟨Array.size_ofFn, fun i hi ↦ ?_⟩
    rw [array_ofFn_getD _ i 0 hi]; dsimp only
    by_cases hiA : i < halfA
    · rw [ite_eq_left hiA, Int.ofNat_zero, ite_eq_right (by omega)]
    · rw [ite_eq_right hiA]
      have hiA_le : halfA ≤ i := not_lt.1 hiA
      rw [ite_eq_left ⟨hiA_le, hgate.1⟩]
      set u := i - halfA
      set v := j - halfB
      have hv_lt : v < N := by dsimp [v]; omega
      set m := 1 <<< d
      have hm_pos : 0 < m := by dsimp [m]; rw [shiftLeft_eq_mul_pow]; positivity
      set maxU := len - halfA
      have hu_lt : u < maxU := by dsimp [u, maxU]; omega
      set nB := (maxU + m - 1) / m
      have hblk_lt : u / m < nB := by
        have hmul : (u / m + 1) * m ≤ maxU + m - 1 := by
          have hdm := Nat.div_mul_le_self u m
          calc (u / m + 1) * m = (u / m) * m + m := by ring
            _ ≤ u + m := Nat.add_le_add_right hdm m
            _ ≤ maxU + m - 1 := by omega
        calc u / m + 1 = ((u / m + 1) * m) / m := (Nat.mul_div_cancel _ hm_pos).symm
          _ ≤ (maxU + m - 1) / m := Nat.div_le_div_right hmul
      have hblk_N : u / m < (N + m - 1) / m := by
        refine lt_of_lt_of_le hblk_lt (Nat.div_le_div_right ?_)
        dsimp [maxU, len]; omega
      rw [array_ofFn_getD _ (u / m) #[] hblk_lt]; dsimp only
      set active := min m (maxU - (u / m) * m)
      have hact_m : active ≤ m := min_le_left _ _
      have hc_act : u % m < active := by
        have h1 : u % m < m := Nat.mod_lt u hm_pos
        have h2 := Nat.div_add_mod u m
        rw [Nat.mul_comm] at h2
        dsimp [active]; omega
      have hrP_v : rPreps.getD v (#[], 0) =
          (Array.ofFn fun (lIdx : Fin w) ↦ ((rRows.getD v #[]).getD lIdx.val 0 + b58Int).toNat,
           b58Int * (sumInt w fun l ↦ (rRows.getD v #[]).getD l 0) +
             Int.ofNat w * b58Int * b58Int) := by
        rw [hrPreps]; unfold prepReflRRows
        rw [array_ofFn_getD _ v (#[], 0) hv_lt]
      generalize hrP_pair : rPreps.getD v (#[], 0) = rPv at hrP_v ⊢
      rcases rPv with ⟨bShift, constBias⟩
      have hpRe_b : pRe.getD (u / m) (#[], #[]) = packReflRowBlock d w tempRe ((u / m) * m) := by
        rw [hpRe, array_ofFn_getD _ (u / m) (#[], #[]) hblk_N]
      have hpIm_b : pIm.getD (u / m) (#[], #[]) = packReflRowBlock d w tempIm ((u / m) * m) := by
        rw [hpIm, array_ofFn_getD _ (u / m) (#[], #[]) hblk_N]
      obtain ⟨_, heBlk⟩ := reflEnergyBlock_spec d hw hact_m hmasks tempRe tempIm ((u / m) * m)
        hpRe_b hpIm_b (rRows.getD v #[]) hrP_v
        (fun c _ l hl ↦ htRe_bdd _ l hl)
        (fun c _ l hl ↦ htIm_bdd _ l hl)
        (fun l hl ↦ hR_bdd v l hl)
      unfold Array.getD at hrP_pair
      rw [hrP_pair]; dsimp only
      rw [heBlk (u % m) hc_act]
      have hid_u : (u / m) * m + u % m = u := by
        rw [Nat.mul_comm (u / m) m]; exact Nat.div_add_mod u m
      rw [hid_u]
      have huN : u < N := by dsimp [u, len] at hi ⊢; omega
      have huvN : u + v < N := by dsimp [u, v, len] at hi ⊢; omega
      have hre_eq : roundFixed (2 ^ 58)
            (∑ l ∈ range w, (tempRe.getD u #[]).getD l 0 * (rRows.getD v #[]).getD l 0) =
          dyadicMode (2 ^ 58) N
            (fun i' p ↦ (lRows.getD i' #[]).getD p 0)
            (fun p l ↦ (cColsRe.getD l #[]).getD p 0)
            (fun j' l ↦ (rRows.getD j' #[]).getD l 0) u v := by
        unfold dyadicMode
        rw [ite_eq_left huvN]
        congr 1
        rw [← sum_subset (range_subset_range.2 hw)]
        · exact sum_congr rfl fun l hl ↦ by rw [((htRe_spec u huN).2 l (mem_range.1 hl)).2]
        · intro l hl160 hlnot
          rw [mem_range] at hl160 hlnot
          have h0 : (∑ p ∈ range 160,
              (lRows.getD u #[]).getD p 0 * (cColsRe.getD l #[]).getD p 0) = 0 :=
            sum_eq_zero fun p hp ↦ by
              rw [hCRe_z l (not_lt.1 hlnot) hl160 p (mem_range.1 hp), mul_zero]
          rw [h0, show roundFixed (2 ^ 58) 0 = 0 by unfold roundFixed clampInt; decide, zero_mul]
      have him_eq : roundFixed (2 ^ 58)
            (∑ l ∈ range w, (tempIm.getD u #[]).getD l 0 * (rRows.getD v #[]).getD l 0) =
          dyadicMode (2 ^ 58) N
            (fun i' p ↦ (lRows.getD i' #[]).getD p 0)
            (fun p l ↦ (cColsIm.getD l #[]).getD p 0)
            (fun j' l ↦ (rRows.getD j' #[]).getD l 0) u v := by
        unfold dyadicMode
        rw [ite_eq_left huvN]
        congr 1
        rw [← sum_subset (range_subset_range.2 hw)]
        · exact sum_congr rfl fun l hl ↦ by rw [((htIm_spec u huN).2 l (mem_range.1 hl)).2]
        · intro l hl160 hlnot
          rw [mem_range] at hl160 hlnot
          have h0 : (∑ p ∈ range 160,
              (lRows.getD u #[]).getD p 0 * (cColsIm.getD l #[]).getD p 0) = 0 :=
            sum_eq_zero fun p hp ↦ by
              rw [hCIm_z l (not_lt.1 hlnot) hl160 p (mem_range.1 hp), mul_zero]
          rw [h0, show roundFixed (2 ^ 58) 0 = 0 by unfold roundFixed clampInt; decide, zero_mul]
      dsimp only
      rw [hre_eq, him_eq]
  · rw [ite_eq_right (by simpa [decide_eq_true_eq] using hgate)]
    refine ⟨Array.size_replicate, fun i hi ↦ ?_⟩
    have hrep : (Array.replicate len (0 : ℕ)).getD i 0 = 0 := by
      unfold Array.getD
      have hi_sz : i < (Array.replicate len (0 : ℕ)).size := by rw [Array.size_replicate]; exact hi
      rw [dite_eq_left hi_sz]
      change (Array.replicate len (0 : ℕ))[i]'hi_sz = 0
      exact Array.getElem_replicate hi_sz
    rw [hrep, Int.ofNat_zero]
    symm
    exact ite_eq_right fun hc ↦ hgate ⟨hc.2, lt_of_le_of_lt hc.1 hi⟩

/-! ### 6b. Soundness of `buildReflFastWeights96`, `reflConvRowsLoop`, and `fastReflSameParityHorner` -/

private lemma choose_mul_factorial_le_pow (n r : ℕ) : n.choose r * r.factorial ≤ n ^ r := by
  rw [Nat.mul_comm, ← Nat.descFactorial_eq_factorial_mul_choose]
  exact Nat.descFactorial_le_pow n r

private lemma five_pow_le_factorial : ∀ r : ℕ, 5 ^ r ≤ 27 * r.factorial
  | 0 => by decide
  | 1 => by decide
  | 2 => by decide
  | 3 => by decide
  | 4 => by decide
  | r + 5 => by
    have ih := five_pow_le_factorial (r + 4)
    show 5 ^ ((r + 4) + 1) ≤ 27 * ((r + 4) + 1).factorial
    rw [pow_succ, Nat.factorial_succ]
    nlinarith [Nat.factorial_pos (r + 4)]

private lemma five_pow_div_factorial_le_243 (r : ℕ) :
    (5 : ℝ) ^ r / (r.factorial : ℝ) ≤ 243 := by
  have hpos : (0 : ℝ) < (r.factorial : ℝ) := Nat.cast_pos.2 (Nat.factorial_pos r)
  rw [div_le_iff₀ hpos]
  have h : ((5 ^ r : ℕ) : ℝ) ≤ ((27 * r.factorial : ℕ) : ℝ) := Nat.cast_le.2 (five_pow_le_factorial r)
  push_cast at h
  linarith

private lemma sum_half_pow_range_le_two (K : ℕ) :
    ∑ t ∈ range K, ((1 : ℝ) / 2) ^ t ≤ 2 := by
  have htel : ∀ m : ℕ, ∑ t ∈ range m, ((1 : ℝ) / 2) ^ t = 2 - 2 * ((1 : ℝ) / 2) ^ m := by
    intro m; induction m with
    | zero => norm_num
    | succ m ih => rw [sum_range_succ, ih, pow_succ]; ring
  rw [htel K]
  have : (0 : ℝ) ≤ 2 * ((1 : ℝ) / 2) ^ K := by positivity
  linarith

private lemma five_pow_46_add_le : ∀ t : ℕ,
    (5 : ℝ) ^ (46 + t) / ((46 + t).factorial : ℝ) ≤
      ((5 : ℝ) ^ 46 / ((46 : ℕ).factorial : ℝ)) * ((1 : ℝ) / 2) ^ t
  | 0 => by simp
  | k + 1 => by
    have ih := five_pow_46_add_le k
    have hstep : (5 : ℝ) ^ (46 + (k + 1)) / ((46 + (k + 1)).factorial : ℝ) =
        ((5 : ℝ) ^ (46 + k) / ((46 + k).factorial : ℝ)) *
          (5 / ((46 + k + 1 : ℕ) : ℝ)) := by
      rw [show 46 + (k + 1) = (46 + k) + 1 by omega, pow_succ, Nat.factorial_succ, Nat.cast_mul]
      field_simp
    have hhalf : (5 : ℝ) / ((46 + k + 1 : ℕ) : ℝ) ≤ (1 : ℝ) / 2 := by
      rw [div_le_div_iff₀ (by positivity) (by norm_num)]
      have : (10 : ℝ) ≤ ((46 + k + 1 : ℕ) : ℝ) := by
        exact_mod_cast (show 10 ≤ 46 + k + 1 by omega)
      linarith
    rw [hstep, pow_succ]
    calc ((5 : ℝ) ^ (46 + k) / ((46 + k).factorial : ℝ)) * (5 / ((46 + k + 1 : ℕ) : ℝ))
        ≤ (((5 : ℝ) ^ 46 / ((46 : ℕ).factorial : ℝ)) * ((1 : ℝ) / 2) ^ k) * ((1 : ℝ) / 2) :=
          mul_le_mul ih hhalf (by positivity) (by positivity)
      _ = ((5 : ℝ) ^ 46 / ((46 : ℕ).factorial : ℝ)) * (((1 : ℝ) / 2) ^ k * ((1 : ℝ) / 2)) := by
          ring

private lemma five_pow_tail_46_le (M : ℕ) :
    ∑ r ∈ Ico 46 M, (5 : ℝ) ^ r / (r.factorial : ℝ) ≤
      2 * (5 : ℝ) ^ 46 / ((46 : ℕ).factorial : ℝ) := by
  by_cases hM : 46 ≤ M
  · rw [sum_Ico_eq_sum_range]
    calc ∑ t ∈ range (M - 46), (5 : ℝ) ^ (46 + t) / ((46 + t).factorial : ℝ)
        ≤ ∑ t ∈ range (M - 46),
            ((5 : ℝ) ^ 46 / ((46 : ℕ).factorial : ℝ)) * ((1 : ℝ) / 2) ^ t :=
          sum_le_sum fun t _ ↦ five_pow_46_add_le t
      _ = ((5 : ℝ) ^ 46 / ((46 : ℕ).factorial : ℝ)) *
            ∑ t ∈ range (M - 46), ((1 : ℝ) / 2) ^ t := (mul_sum ..).symm
      _ ≤ ((5 : ℝ) ^ 46 / ((46 : ℕ).factorial : ℝ)) * 2 :=
          mul_le_mul_of_nonneg_left (sum_half_pow_range_le_two _) (by positivity)
      _ = 2 * (5 : ℝ) ^ 46 / ((46 : ℕ).factorial : ℝ) := by ring
  · rw [Ico_eq_empty (by omega), sum_empty]; positivity

private lemma packTree_zero' (wBits : ℕ) :
    ∀ (d base : ℕ), packTree wBits d base (fun _ ↦ 0) = 0
  | 0, _ => rfl
  | d + 1, b => by simp [packTree, packTree_zero' wBits d, shiftLeft_eq_mul_pow]

private lemma packTree_sum_range (wBits d base L : ℕ) (F : ℕ → ℕ → ℕ) :
    packTree wBits d base (fun c ↦ ∑ r ∈ range L, F r c) =
      ∑ r ∈ range L, packTree wBits d base (F r) := by
  have h := sumNat_packTree wBits d base L F
  simp only [sumNat_eq_sum] at h
  exact h.symm

lemma buildPowA128Loop_spec {rDen a : ℕ} (hRD : 0 < rDen) (ha : a ≤ rDen) (steps : ℕ) :
    (buildPowA128Loop rDen a steps (2 ^ 128) #[2 ^ 128]).size = steps + 1 ∧
      ∀ m ≤ steps,
        ((buildPowA128Loop rDen a steps (2 ^ 128) #[2 ^ 128]).getD m 0 : ℝ) ≤
            ((2 : ℝ) ^ 128) * ((a : ℝ) / (rDen : ℝ)) ^ m ∧
          ((2 : ℝ) ^ 128) * ((a : ℝ) / (rDen : ℝ)) ^ m -
            ((buildPowA128Loop rDen a steps (2 ^ 128) #[2 ^ 128]).getD m 0 : ℝ) ≤ (m : ℝ) := by
  set a_q : ℝ := (a : ℝ) / (rDen : ℝ) with ha_q
  have hRDR : (0 : ℝ) < (rDen : ℝ) := Nat.cast_pos.2 hRD
  have haq0 : 0 ≤ a_q := div_nonneg (Nat.cast_nonneg _) hRDR.le
  have haq1 : a_q ≤ 1 := (div_le_one hRDR).2 (Nat.cast_le.2 ha)
  have hloop : ∀ (rem step cur : ℕ) (acc : Array ℕ),
      acc.size = step + 1 →
      (cur : ℝ) ≤ ((2 : ℝ) ^ 128) * a_q ^ step →
      ((2 : ℝ) ^ 128) * a_q ^ step - (cur : ℝ) ≤ (step : ℝ) →
      (∀ m ≤ step,
        (acc.getD m 0 : ℝ) ≤ ((2 : ℝ) ^ 128) * a_q ^ m ∧
        ((2 : ℝ) ^ 128) * a_q ^ m - (acc.getD m 0 : ℝ) ≤ (m : ℝ)) →
      (buildPowA128Loop rDen a rem cur acc).size = step + 1 + rem ∧
        ∀ m ≤ step + rem,
          ((buildPowA128Loop rDen a rem cur acc).getD m 0 : ℝ) ≤ ((2 : ℝ) ^ 128) * a_q ^ m ∧
          ((2 : ℝ) ^ 128) * a_q ^ m - ((buildPowA128Loop rDen a rem cur acc).getD m 0 : ℝ) ≤
            (m : ℝ) := by
    intro rem; induction rem with
    | zero =>
      intro step cur acc hsz _ _ hacc
      unfold buildPowA128Loop
      exact ⟨by omega, fun m hm ↦ hacc m (by omega)⟩
    | succ rem' ih =>
      intro step cur acc hsz hcur_hi hcur_err hacc
      have hunf : buildPowA128Loop rDen a (rem' + 1) cur acc =
          buildPowA128Loop rDen a rem' ((cur * a) / rDen) (acc.push ((cur * a) / rDen)) := rfl
      rw [hunf]
      have hmul_le : (cur * a) / rDen * rDen ≤ cur * a := Nat.div_mul_le_self _ _
      have hmul_gt : cur * a < (cur * a) / rDen * rDen + rDen := Nat.lt_div_mul_add hRD
      generalize hnxt : (cur * a) / rDen = nxt at hmul_le hmul_gt
      have hnxt_le_cur : (nxt : ℝ) ≤ (cur : ℝ) * a_q := by
        rw [ha_q, ← mul_div_assoc, le_div_iff₀ hRDR]
        exact_mod_cast hmul_le
      have hcur_sub_nxt : (cur : ℝ) * a_q - (nxt : ℝ) ≤ 1 := by
        have hR : (cur : ℝ) * (a : ℝ) ≤ (nxt : ℝ) * (rDen : ℝ) + (rDen : ℝ) := by
          exact_mod_cast hmul_gt.le
        rw [ha_q, ← mul_div_assoc, sub_le_iff_le_add, div_le_iff₀ hRDR]
        linarith
      have hnxt_hi : (nxt : ℝ) ≤ ((2 : ℝ) ^ 128) * a_q ^ (step + 1) := by
        rw [pow_succ]
        calc (nxt : ℝ) ≤ (cur : ℝ) * a_q := hnxt_le_cur
          _ ≤ (((2 : ℝ) ^ 128) * a_q ^ step) * a_q := mul_le_mul_of_nonneg_right hcur_hi haq0
          _ = ((2 : ℝ) ^ 128) * (a_q ^ step * a_q) := by ring
      have hnxt_err : ((2 : ℝ) ^ 128) * a_q ^ (step + 1) - (nxt : ℝ) ≤ ((step + 1 : ℕ) : ℝ) := by
        have hnonneg : 0 ≤ ((2 : ℝ) ^ 128) * a_q ^ step - (cur : ℝ) := sub_nonneg.2 hcur_hi
        have hprod : a_q * (((2 : ℝ) ^ 128) * a_q ^ step - (cur : ℝ)) ≤ (step : ℝ) := by
          calc a_q * (((2 : ℝ) ^ 128) * a_q ^ step - (cur : ℝ))
              ≤ 1 * (((2 : ℝ) ^ 128) * a_q ^ step - (cur : ℝ)) :=
                mul_le_mul_of_nonneg_right haq1 hnonneg
            _ ≤ (step : ℝ) := by linarith
        have key : ((2 : ℝ) ^ 128) * a_q ^ (step + 1) - (nxt : ℝ) =
            a_q * (((2 : ℝ) ^ 128) * a_q ^ step - (cur : ℝ)) + ((cur : ℝ) * a_q - (nxt : ℝ)) := by
          ring
        rw [key]; push_cast; linarith
      obtain ⟨hsz', hacc'⟩ := ih (step + 1) nxt (acc.push nxt)
        (by rw [Array.size_push, hsz]) hnxt_hi hnxt_err fun m hm ↦ by
          rcases Nat.le_iff_lt_or_eq.1 hm with hlt | rfl
          · rw [array_push_getD_lt_wide acc nxt 0 (by omega)]
            exact hacc m (Nat.le_of_lt_succ hlt)
          · rw [array_push_getD_eq_wide acc nxt 0 hsz]
            exact ⟨hnxt_hi, hnxt_err⟩
      exact ⟨by omega, fun m hm ↦ hacc' m (by omega)⟩
  have h0 : ∀ m ≤ 0,
      ((#[2 ^ 128] : Array ℕ).getD m 0 : ℝ) ≤ ((2 : ℝ) ^ 128) * a_q ^ m ∧
        ((2 : ℝ) ^ 128) * a_q ^ m - ((#[2 ^ 128] : Array ℕ).getD m 0 : ℝ) ≤ (m : ℝ) := by
    intro m hm
    have hm0 : m = 0 := by omega
    subst hm0
    have hg : (#[2 ^ 128] : Array ℕ).getD 0 0 = 2 ^ 128 := rfl
    rw [hg]; push_cast; norm_num
  obtain ⟨hsz, hget⟩ := hloop steps 0 (2 ^ 128) #[2 ^ 128] rfl
    (by push_cast; norm_num) (by push_cast; norm_num) h0
  exact ⟨by omega, fun m hm ↦ hget m (by omega)⟩

/-- Exact signed binomial coefficient `(-1)^r * choose(2i, r) * a_q^{2i - r} * (1 - a_q)^r`. -/
def reflFastWeightExact (a_q : ℝ) (i r : ℕ) : ℝ :=
  (-1 : ℝ) ^ r * (((2 * i).choose r : ℕ) : ℝ) * a_q ^ (2 * i - r) * (1 - a_q) ^ r

/-- **Soundness of `buildReflFastWeights96`** (`hOrd = 45`): for `N ≤ 10000`, `0 < rDen`,
`a ≤ rDen`, and `(2 * N : ℝ) * (1 - a / rDen) ≤ 5`, every entry `W[i][r]` (`i < N`, `r ≤ 45`)
satisfies `|W[i][r]| ≤ 2 ^ 96` and `|W[i][r] / 2^96 - reflFastWeightExact a_q i r| ≤ 2 / 2^96`,
and the `r ≥ 46` tail satisfies `∑_{r = 46}^{2i} |reflFastWeightExact a_q i r| ≤ 2 * 5^46 / 46!`. -/
theorem buildReflFastWeights96_sound {N rDen a : ℕ} (hN : N ≤ 10000)
    (hRD : 0 < rDen) (ha : a ≤ rDen)
    (h5 : (2 * (N : ℝ)) * (1 - (a : ℝ) / (rDen : ℝ)) ≤ 5) :
    let a_q : ℝ := (a : ℝ) / (rDen : ℝ)
    let W := buildReflFastWeights96 N rDen a 45
    W.size = N ∧
      ∀ i < N,
        (∀ r ≤ 45, |(W.getD i #[]).getD r 0| ≤ (2 ^ 96 : ℤ)) ∧
        (∀ r ≤ 45,
          |(((W.getD i #[]).getD r 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 96) - reflFastWeightExact a_q i r| ≤
            2 / ((2 : ℝ) ^ 96)) ∧
        (∑ r ∈ Ico 46 (2 * i + 1), |reflFastWeightExact a_q i r| ≤
          2 * (5 : ℝ) ^ 46 / ((46 : ℕ).factorial : ℝ)) := by
  intro a_q W
  have hRDR : (0 : ℝ) < (rDen : ℝ) := Nat.cast_pos.2 hRD
  have haq0 : 0 ≤ a_q := div_nonneg (Nat.cast_nonneg _) hRDR.le
  have haq1 : a_q ≤ 1 := (div_le_one hRDR).2 (Nat.cast_le.2 ha)
  set b_q : ℝ := 1 - a_q
  have hbq0 : 0 ≤ b_q := sub_nonneg.2 haq1
  have hbq_eq : b_q = ((rDen - a : ℕ) : ℝ) / (rDen : ℝ) := by
    dsimp only [b_q, a_q]
    rw [Nat.cast_sub ha, sub_div, div_self hRDR.ne']
  obtain ⟨_, hpowA⟩ := buildPowA128Loop_spec hRD ha (2 * N)
  obtain ⟨_, hch⟩ := buildChooseTable_spec (2 * N + 1) 45
  unfold W buildReflFastWeights96
  refine ⟨Array.size_ofFn, fun i hi ↦ ?_⟩
  rw [array_ofFn_getD _ i #[] hi]; dsimp only
  -- Helper bound for any `r` and `i < N`: `choose(2i, r) * b_q^r ≤ 5^r / r!`
  have hch_bq_le : ∀ r : ℕ, (((2 * i).choose r : ℕ) : ℝ) * b_q ^ r ≤
      (5 : ℝ) ^ r / (r.factorial : ℝ) := fun r ↦ by
    have hfac_pos : (0 : ℝ) < (r.factorial : ℝ) := Nat.cast_pos.2 (Nat.factorial_pos r)
    rw [le_div_iff₀ hfac_pos]
    have h1 : (((2 * i).choose r : ℕ) : ℝ) * (r.factorial : ℝ) ≤ ((2 * i : ℕ) : ℝ) ^ r := by
      exact_mod_cast choose_mul_factorial_le_pow (2 * i) r
    have h2 : ((2 * i : ℕ) : ℝ) * b_q ≤ 5 := by
      have hiN : ((2 * i : ℕ) : ℝ) ≤ 2 * (N : ℝ) := by
        have : (i : ℝ) ≤ (N : ℝ) := by exact_mod_cast hi.le
        push_cast; linarith
      exact (mul_le_mul_of_nonneg_right hiN hbq0).trans h5
    calc (((2 * i).choose r : ℕ) : ℝ) * b_q ^ r * (r.factorial : ℝ)
        = ((((2 * i).choose r : ℕ) : ℝ) * (r.factorial : ℝ)) * b_q ^ r := by ring
      _ ≤ ((2 * i : ℕ) : ℝ) ^ r * b_q ^ r := mul_le_mul_of_nonneg_right h1 (pow_nonneg hbq0 r)
      _ = (((2 * i : ℕ) : ℝ) * b_q) ^ r := (mul_pow _ _ r).symm
      _ ≤ (5 : ℝ) ^ r := pow_le_pow_left₀ (by positivity) h2 r
  -- Helper bound: `choose(2i, r) * a_q^{2i - r} * b_q^r ≤ 1` when `r ≤ 2 * i`
  have hbinom_le_one : ∀ r ≤ 2 * i,
      (((2 * i).choose r : ℕ) : ℝ) * a_q ^ (2 * i - r) * b_q ^ r ≤ 1 := fun r hr ↦ by
    have hsum1 : (b_q + a_q) ^ (2 * i) = 1 := by
      have : b_q + a_q = 1 := by dsimp [b_q]; ring
      rw [this, one_pow]
    rw [← hsum1, add_pow]
    have hmem : r ∈ range (2 * i + 1) := mem_range.2 (by omega)
    have hterm_eq : b_q ^ r * a_q ^ (2 * i - r) * (((2 * i).choose r : ℕ) : ℝ) =
        (((2 * i).choose r : ℕ) : ℝ) * a_q ^ (2 * i - r) * b_q ^ r := by ring
    rw [← hterm_eq]
    exact single_le_sum (f := fun m ↦ b_q ^ m * a_q ^ (2 * i - m) * (((2 * i).choose m : ℕ) : ℝ))
      (fun k _ ↦ by positivity) hmem
  -- Shared entry analysis for `r ≤ 45`
  have hentry : ∀ r ≤ 45,
      let val :=
        (Array.ofFn fun (rIdx : Fin 46) ↦
          let r' := rIdx.val
          if r' ≤ 2 * i then
            let pa := (buildPowA128Loop rDen a (2 * N) (2 ^ 128) #[2 ^ 128]).getD (2 * i - r') 0
            let ch := (((buildChooseTable (2 * N + 1) 45).getD (2 * i) #[]).getD r' 0).toNat
            let num := pa * ch *
              (Array.ofFn fun (x : Fin 46) ↦ (rDen - a) ^ x.val).getD r' 0
            let den := (Array.ofFn fun (x : Fin 46) ↦ rDen ^ x.val).getD r' 1
            let wAbs : Int := Int.ofNat ((num / den) >>> 32)
            if r' % 2 == 0 then wAbs else -wAbs
          else 0).getD r 0
      |val| ≤ (2 ^ 96 : ℤ) ∧
        |((val : ℤ) : ℝ) / ((2 : ℝ) ^ 96) - reflFastWeightExact a_q i r| ≤
          2 / ((2 : ℝ) ^ 96) := by
    intro r hr
    have hr_lt : r < 46 := by omega
    dsimp only
    rw [array_ofFn_getD _ r 0 hr_lt]; dsimp only
    by_cases hri : r ≤ 2 * i
    · rw [ite_eq_left hri]
      rw [array_ofFn_getD _ r 0 hr_lt, array_ofFn_getD _ r 1 hr_lt]; dsimp only
      set powA := buildPowA128Loop rDen a (2 * N) (2 ^ 128) #[2 ^ 128]
      set pa := powA.getD (2 * i - r) 0
      have hpa_spec := hpowA (2 * i - r) (by omega)
      have hch_eq :
          (((buildChooseTable (2 * N + 1) 45).getD (2 * i) #[]).getD r 0).toNat =
            (2 * i).choose r := by
        have h1 := (hch (2 * i) (by omega)).2 r hr
        exact congrArg Int.toNat h1
      rw [hch_eq]
      set num := pa * (2 * i).choose r * (rDen - a) ^ r
      set den := rDen ^ r
      have hden_pos : 0 < den := Nat.pow_pos hRD
      have hdenR_pos : (0 : ℝ) < (den : ℝ) := Nat.cast_pos.2 hden_pos
      set exactAbs : ℝ := (((2 * i).choose r : ℕ) : ℝ) * a_q ^ (2 * i - r) * b_q ^ r
      have hexact_le1 : exactAbs ≤ 1 := hbinom_le_one r hri
      have hnum_div_eq : (num : ℝ) / (den : ℝ) =
          (pa : ℝ) * ((((2 * i).choose r : ℕ) : ℝ) * b_q ^ r) := by
        dsimp only [num, den]
        rw [hbq_eq, div_pow]
        push_cast; field_simp [hdenR_pos.ne']
      -- Upper bound: `num / den ≤ 2 ^ 128`
      have hnd_le128 : (num : ℝ) / (den : ℝ) ≤ (2 : ℝ) ^ 128 := by
        rw [hnum_div_eq]
        calc (pa : ℝ) * ((((2 * i).choose r : ℕ) : ℝ) * b_q ^ r)
            ≤ (((2 : ℝ) ^ 128) * a_q ^ (2 * i - r)) *
                ((((2 * i).choose r : ℕ) : ℝ) * b_q ^ r) :=
              mul_le_mul_of_nonneg_right hpa_spec.1 (by positivity)
          _ = ((2 : ℝ) ^ 128) * exactAbs := by dsimp [exactAbs]; ring
          _ ≤ ((2 : ℝ) ^ 128) * 1 := mul_le_mul_of_nonneg_left hexact_le1 (by positivity)
          _ = (2 : ℝ) ^ 128 := mul_one _
      have hq_le_real : ((num / den : ℕ) : ℝ) ≤ (num : ℝ) / (den : ℝ) := by
        rw [le_div_iff₀ hdenR_pos]
        exact_mod_cast Nat.div_mul_le_self num den
      have hq_nat_le : num / den ≤ 2 ^ 128 := by
        have hR : ((num / den : ℕ) : ℝ) ≤ (2 : ℝ) ^ 128 := hq_le_real.trans hnd_le128
        exact_mod_cast hR
      set qSh := (num / den) >>> 32
      have hqSh_le : qSh ≤ 2 ^ 96 := by
        dsimp only [qSh]
        rw [shiftRight_eq_div_pow]
        calc (num / den) / 2 ^ 32 ≤ (2 ^ 128) / 2 ^ 32 := Nat.div_le_div_right hq_nat_le
          _ = 2 ^ 96 := by norm_num
      -- Lower bound: `2^96 * exactAbs - qSh ≤ 2`
      have hq_gt_real : (num : ℝ) / (den : ℝ) - 1 ≤ ((num / den : ℕ) : ℝ) := by
        have hdm := Nat.div_add_mod num den
        have hml := Nat.mod_lt num hden_pos
        have hnat : num ≤ (num / den) * den + den := by
          rw [Nat.mul_comm (num / den) den]; omega
        have hR : (num : ℝ) ≤ ((num / den : ℕ) : ℝ) * (den : ℝ) + (den : ℝ) := by
          exact_mod_cast hnat
        rw [sub_le_iff_le_add, div_le_iff₀ hdenR_pos]
        linarith
      have hqSh_gt_real : ((num / den : ℕ) : ℝ) / ((2 : ℝ) ^ 32) - 1 ≤ (qSh : ℝ) := by
        dsimp only [qSh]
        rw [shiftRight_eq_div_pow]
        have hd32 : (0 : ℕ) < 2 ^ 32 := by norm_num
        have hdm := Nat.div_add_mod (num / den) (2 ^ 32)
        have hml := Nat.mod_lt (num / den) hd32
        have hnat : num / den ≤ ((num / den) / 2 ^ 32) * 2 ^ 32 + 2 ^ 32 := by
          rw [Nat.mul_comm _ (2 ^ 32)]; omega
        have hR : ((num / den : ℕ) : ℝ) ≤
            (((num / den) / 2 ^ 32 : ℕ) : ℝ) * ((2 : ℝ) ^ 32) + ((2 : ℝ) ^ 32) := by
          exact_mod_cast hnat
        rw [sub_le_iff_le_add, div_le_iff₀ (by positivity : (0 : ℝ) < (2 : ℝ) ^ 32)]
        linarith
      have hqSh_le_exact : (qSh : ℝ) ≤ ((2 : ℝ) ^ 96) * exactAbs := by
        dsimp only [qSh]
        rw [shiftRight_eq_div_pow]
        have h1 : (((num / den) / 2 ^ 32 : ℕ) : ℝ) * ((2 : ℝ) ^ 32) ≤ ((num / den : ℕ) : ℝ) := by
          exact_mod_cast Nat.div_mul_le_self (num / den) (2 ^ 32)
        have h2 : ((num / den : ℕ) : ℝ) ≤ ((2 : ℝ) ^ 128) * exactAbs := by
          refine hq_le_real.trans ?_
          rw [hnum_div_eq]
          calc (pa : ℝ) * ((((2 * i).choose r : ℕ) : ℝ) * b_q ^ r)
              ≤ (((2 : ℝ) ^ 128) * a_q ^ (2 * i - r)) *
                  ((((2 * i).choose r : ℕ) : ℝ) * b_q ^ r) :=
                mul_le_mul_of_nonneg_right hpa_spec.1 (by positivity)
            _ = ((2 : ℝ) ^ 128) * exactAbs := by dsimp [exactAbs]; ring
        have h128 : ((2 : ℝ) ^ 128) = ((2 : ℝ) ^ 96) * ((2 : ℝ) ^ 32) := by norm_num
        rw [h128] at h2
        nlinarith
      have hexact_sub_qSh : ((2 : ℝ) ^ 96) * exactAbs - (qSh : ℝ) ≤ 2 := by
        have hpa_err : ((2 : ℝ) ^ 128) * a_q ^ (2 * i - r) - (pa : ℝ) ≤ 2 * (N : ℝ) := by
          refine hpa_spec.2.trans ?_
          have : ((2 * i - r : ℕ) : ℝ) ≤ ((2 * N : ℕ) : ℝ) :=
            Nat.cast_le.2 (by omega)
          push_cast at this; exact this
        have hcb_27 : (((2 * i).choose r : ℕ) : ℝ) * b_q ^ r ≤ 243 :=
          (hch_bq_le r).trans (five_pow_div_factorial_le_243 r)
        have h128_diff : ((2 : ℝ) ^ 128) * exactAbs - (num : ℝ) / (den : ℝ) ≤ 486 * (N : ℝ) := by
          rw [hnum_div_eq]
          have hrew : ((2 : ℝ) ^ 128) * exactAbs -
              (pa : ℝ) * ((((2 * i).choose r : ℕ) : ℝ) * b_q ^ r) =
              (((2 : ℝ) ^ 128) * a_q ^ (2 * i - r) - (pa : ℝ)) *
                ((((2 * i).choose r : ℕ) : ℝ) * b_q ^ r) := by
            dsimp [exactAbs]; ring
          rw [hrew]
          calc (((2 : ℝ) ^ 128) * a_q ^ (2 * i - r) - (pa : ℝ)) *
                  ((((2 * i).choose r : ℕ) : ℝ) * b_q ^ r)
              ≤ (2 * (N : ℝ)) * 243 :=
                mul_le_mul hpa_err hcb_27 (by positivity) (by positivity)
            _ = 486 * (N : ℝ) := by ring
        have hN_R : (N : ℝ) ≤ 10000 := by exact_mod_cast hN
        have h54 : (486 * (N : ℝ) + 1) / ((2 : ℝ) ^ 32) ≤ 1 := by
          rw [div_le_one (by positivity)]
          linarith
        have h128_div : (((2 : ℝ) ^ 128) * exactAbs) / ((2 : ℝ) ^ 32) =
            ((2 : ℝ) ^ 96) * exactAbs := by
          have : ((2 : ℝ) ^ 128) = ((2 : ℝ) ^ 96) * ((2 : ℝ) ^ 32) := by norm_num
          rw [this]; ring
        have hstep1 : ((2 : ℝ) ^ 96) * exactAbs - ((num / den : ℕ) : ℝ) / ((2 : ℝ) ^ 32) ≤ 1 := by
          rw [← h128_div, ← sub_div]
          refine (div_le_div_of_nonneg_right (by linarith [hq_gt_real, h128_diff])
            (by positivity)).trans h54
        linarith [hqSh_gt_real, hstep1]
      have habs_diff : |(qSh : ℝ) / ((2 : ℝ) ^ 96) - exactAbs| ≤ 2 / ((2 : ℝ) ^ 96) := by
        have h96 : (0 : ℝ) < (2 : ℝ) ^ 96 := by positivity
        have e1 : ((qSh : ℝ) - ((2 : ℝ) ^ 96) * exactAbs) / ((2 : ℝ) ^ 96) =
            (qSh : ℝ) / ((2 : ℝ) ^ 96) - exactAbs := by
          rw [sub_div, mul_div_cancel_left₀ _ h96.ne']
        rw [← e1, abs_div, abs_of_pos h96]
        exact div_le_div_of_nonneg_right
          (abs_le.2 ⟨by linarith [hexact_sub_qSh], by linarith [hqSh_le_exact]⟩) h96.le
      -- Handle parity sign `(-1)^r`
      rcases Nat.mod_two_eq_zero_or_one r with hpar | hpar
      · have ht : (r % 2 == 0) = true := by simp [hpar]
        rw [ht]; simp only [↓reduceIte, Int.ofNat_eq_natCast]
        refine ⟨by rw [abs_of_nonneg (Nat.cast_nonneg _)]; exact_mod_cast hqSh_le, ?_⟩
        unfold reflFastWeightExact
        rw [(Nat.even_iff.2 hpar).neg_one_pow, one_mul, Int.cast_natCast]
        exact habs_diff
      · have hf : (r % 2 == 0) = false := by simp [hpar]
        rw [hf]; simp only [Bool.false_eq_true, ↓reduceIte, Int.ofNat_eq_natCast, abs_neg]
        refine ⟨by rw [abs_of_nonneg (Nat.cast_nonneg _)]; exact_mod_cast hqSh_le, ?_⟩
        unfold reflFastWeightExact
        rw [(Nat.odd_iff.2 hpar).neg_one_pow, Int.cast_neg, Int.cast_natCast]
        have hneg_eq : -(qSh : ℝ) / ((2 : ℝ) ^ 96) -
            (-1 * (((2 * i).choose r : ℕ) : ℝ) * a_q ^ (2 * i - r) * (1 - a_q) ^ r) =
            -((qSh : ℝ) / ((2 : ℝ) ^ 96) - exactAbs) := by
          dsimp [exactAbs, b_q]; ring
        rw [hneg_eq, abs_neg]
        exact habs_diff
    · rw [ite_eq_right hri]
      have h0 : reflFastWeightExact a_q i r = 0 := by
        unfold reflFastWeightExact
        rw [Nat.choose_eq_zero_of_lt (not_le.1 hri), Nat.cast_zero]
        ring
      rw [h0]; simp; positivity
  refine ⟨fun r hr ↦ (hentry r hr).1, fun r hr ↦ (hentry r hr).2, ?_⟩
  -- Tail `r ∈ Ico 46 (2 * i + 1)`
  refine (sum_le_sum fun r hr ↦ ?_).trans (five_pow_tail_46_le (2 * i + 1))
  unfold reflFastWeightExact
  rw [abs_mul, abs_mul, abs_mul, abs_neg_one_pow, one_mul,
    abs_of_nonneg (Nat.cast_nonneg _), abs_of_nonneg (pow_nonneg haq0 _),
    abs_of_nonneg (pow_nonneg hbq0 _)]
  have haq_pow_le1 : a_q ^ (2 * i - r) ≤ 1 := pow_le_one₀ haq0 haq1
  calc (((2 * i).choose r : ℕ) : ℝ) * a_q ^ (2 * i - r) * b_q ^ r
      ≤ (((2 * i).choose r : ℕ) : ℝ) * 1 * b_q ^ r :=
        mul_le_mul_of_nonneg_right
          (mul_le_mul_of_nonneg_left haq_pow_le1 (Nat.cast_nonneg _)) (pow_nonneg hbq0 _)
    _ ≤ (5 : ℝ) ^ r / (r.factorial : ℝ) := by rw [mul_one]; exact hch_bq_le r

/-- Exact integer floor-convolution specification for `reflConvRowsLoop` (`hOrd = 45`):
every lane `c < jCnt` at row `k < maxLen` equals
`(∑_{r < min 46 (k + 1)} e_fn (k - r) c * W[k - r][r]) / 2 ^ 96`. -/
lemma reflConvRowsLoop_spec (jD jCnt maxLen : ℕ) (hjCnt : jCnt ≤ 1 <<< jD)
    (masks200 : Array ℕ) (hmasks : masks200 = buildTreeMasks 200 jD)
    (e_fn : ℕ → ℕ → ℕ)
    (he_bdd : ∀ i < maxLen, ∀ c < 1 <<< jD, e_fn i c ≤ 82 * 2 ^ 91)
    (ePacked : Array ℕ)
    (heP : ∀ i < maxLen, ePacked.getD i 0 = packTree 200 jD 0 (e_fn i))
    (W : Array (Array Int))
    (hW_bdd : ∀ i < maxLen, ∀ r ≤ 45, |(W.getD i #[]).getD r 0| ≤ (2 ^ 96 : ℤ))
    (wBias : Array (Array ℕ))
    (hwB : ∀ i < maxLen, ∀ r ≤ 45,
      (wBias.getD i #[]).getD r 0 = ((W.getD i #[]).getD r 0 + (2 ^ 96 : ℤ)).toNat) :
    let convRows := reflConvRowsLoop 45 jD jCnt masks200 ePacked wBias
      maxLen 0 0 (Array.mkEmpty maxLen)
    convRows.size = maxLen ∧
      ∀ k < maxLen, ∀ c < jCnt,
        ((convRows.getD k #[]).getD c 0 : ℤ) =
          (∑ r ∈ range (min 46 (k + 1)),
            (e_fn (k - r) c : ℤ) * (W.getD (k - r) #[]).getD r 0) / ((2 ^ 96 : ℤ)) := by
  intro convRows
  have hlane : ∀ (F : ℕ → ℕ), (∀ c < 1 <<< jD, F c < 1 <<< 200) → ∀ c < jCnt,
      (unpackTreeLim 200 jD jCnt masks200 (packTree 200 jD 0 F)).getD c 0 = F c := by
    intro F hF c hc
    have hc2 : c < 1 <<< jD := lt_of_lt_of_le hc hjCnt
    rw [(unpackTreeLim_spec 200 jD jCnt masks200 _).2 c (lt_min hc hc2),
      unpackTree_packTree 200 jD hmasks 0 (fun c' hc' ↦ by rw [Nat.zero_add]; exact hF c' hc'),
      array_ofFn_getD _ c 0 hc2]
    simp only [Nat.zero_add]
  have hloop : ∀ (rem k winPrev : ℕ) (acc : Array (Array Int)),
      k + rem = maxLen →
      winPrev = packTree 200 jD 0 (fun c ↦ ∑ i ∈ Ico (k - 46) k, e_fn i c) →
      acc.size = k →
      (∀ k' < k, ∀ c < jCnt,
        ((acc.getD k' #[]).getD c 0 : ℤ) =
          (∑ r ∈ range (min 46 (k' + 1)),
            (e_fn (k' - r) c : ℤ) * (W.getD (k' - r) #[]).getD r 0) / ((2 ^ 96 : ℤ))) →
      let out := reflConvRowsLoop 45 jD jCnt masks200 ePacked wBias rem k winPrev acc
      out.size = maxLen ∧
        ∀ k' < maxLen, ∀ c < jCnt,
          ((out.getD k' #[]).getD c 0 : ℤ) =
            (∑ r ∈ range (min 46 (k' + 1)),
              (e_fn (k' - r) c : ℤ) * (W.getD (k' - r) #[]).getD r 0) / ((2 ^ 96 : ℤ)) := by
    intro rem; induction rem with
    | zero =>
      intro k winPrev acc hk _ hsz hacc
      unfold reflConvRowsLoop
      have hk_eq : k = maxLen := by omega
      subst hk_eq
      exact ⟨hsz, hacc⟩
    | succ rem' ih =>
      intro k winPrev acc hk hwin hsz hacc
      have hk_lt : k < maxLen := by omega
      unfold reflConvRowsLoop
      dsimp only
      -- 1. Prove `winNext = packTree 200 jD 0 (fun c ↦ ∑ i ∈ Ico (k - 45) (k + 1), e_fn i c)`
      set winNext := winPrev + ePacked.getD k 0 -
        (if 45 + 1 ≤ k then ePacked.getD (k - (45 + 1)) 0 else 0)
      have hwinNext : winNext =
          packTree 200 jD 0 (fun c ↦ ∑ i ∈ Ico (k - 45) (k + 1), e_fn i c) := by
        dsimp only [winNext]
        rw [hwin, heP k hk_lt, ← packTree_add]
        have hadd_Ico : (fun c ↦ (∑ i ∈ Ico (k - 46) k, e_fn i c) + e_fn k c) =
            (fun c ↦ ∑ i ∈ Ico (k - 46) (k + 1), e_fn i c) := by
          funext c
          exact (sum_Ico_succ_top (Nat.sub_le k 46) (f := fun i ↦ e_fn i c)).symm
        rw [hadd_Ico]
        by_cases h46 : 45 + 1 ≤ k
        · rw [ite_eq_left h46, heP (k - 46) (by omega)]
          have hsplit_bot : (fun c ↦ ∑ i ∈ Ico (k - 46) (k + 1), e_fn i c) =
              (fun c ↦ e_fn (k - 46) c + ∑ i ∈ Ico (k - 45) (k + 1), e_fn i c) := by
            funext c
            have hsucc : k - 46 + 1 = k - 45 := by omega
            rw [sum_eq_sum_Ico_succ_bot (by omega : k - 46 < k + 1), hsucc]
          rw [hsplit_bot, packTree_add, Nat.add_sub_cancel_left]
        · rw [ite_eq_right h46, Nat.sub_zero]
          have h01 : k - 46 = 0 := by omega
          have h02 : k - 45 = 0 := by omega
          rw [h01, h02]
      -- Bijection `r ∈ range (min 46 (k + 1)) ↔ i = k - r ∈ Ico (k - 45) (k + 1)`
      set rLim := min (45 + 1) (k + 1)
      have hIco_eq_range : ∀ c : ℕ,
          (∑ i ∈ Ico (k - 45) (k + 1), e_fn i c) =
            ∑ r ∈ range rLim, e_fn (k - r) c := fun c ↦ by
        symm
        refine sum_bij (fun r _ ↦ k - r)
          (fun r hr ↦ by rw [mem_range] at hr; rw [mem_Ico]; dsimp [rLim] at hr; omega)
          (fun r1 hr1 r2 hr2 heq ↦ by
            rw [mem_range] at hr1 hr2; dsimp [rLim] at hr1 hr2; omega)
          (fun i hi ↦ ⟨k - i, by rw [mem_Ico] at hi; rw [mem_range]; dsimp [rLim]; omega,
            by rw [mem_Ico] at hi; omega⟩)
          (fun _ _ ↦ rfl)
      -- 2. Prove `uPacked = packTree 200 jD 0 (fun c ↦ ∑ r ∈ range rLim, e_fn (k - r) c * wBias[k - r][r])`
      set uPacked : ℕ := sumNat rLim fun r ↦
        let i := k - r
        let ep := ePacked.getD i 0
        if ep == 0 then 0 else ep * ((wBias.getD i #[]).getD r 0)
      have huPacked : uPacked = packTree 200 jD 0 (fun c ↦
          ∑ r ∈ range rLim, e_fn (k - r) c * ((wBias.getD (k - r) #[]).getD r 0)) := by
        dsimp only [uPacked]
        rw [sumNat_eq_sum]
        have hterm : ∀ r ∈ range rLim,
            (let i := k - r
             let ep := ePacked.getD i 0
             if ep == 0 then 0 else ep * ((wBias.getD i #[]).getD r 0)) =
            packTree 200 jD 0 (fun c ↦
              e_fn (k - r) c * ((wBias.getD (k - r) #[]).getD r 0)) := by
          intro r hr
          have hr_lt : r < rLim := mem_range.1 hr
          have hi_lt : k - r < maxLen := by omega
          dsimp only
          rw [heP (k - r) hi_lt]
          by_cases hz : (packTree 200 jD 0 (e_fn (k - r)) == 0) = true
          · rw [ite_eq_left hz]
            have hpz : packTree 200 jD 0 (e_fn (k - r)) = 0 := beq_iff_eq.1 hz
            rw [← packTree_mul, hpz, zero_mul]
          · rw [ite_eq_right hz, packTree_mul]
        rw [sum_congr rfl hterm, packTree_sum_range]
      -- 3. Non-overflow `< 1 <<< 200` for `winNext` and `uPacked`
      have hfit_S : ∀ c < 1 <<< jD,
          (∑ i ∈ Ico (k - 45) (k + 1), e_fn i c) < 1 <<< 200 := by
        intro c hc
        rw [hIco_eq_range c, shiftLeft_eq_mul_pow, one_mul]
        have hrL : rLim ≤ 46 := min_le_left _ _
        calc ∑ r ∈ range rLim, e_fn (k - r) c
            ≤ ∑ _r ∈ range rLim, 82 * 2 ^ 91 :=
              sum_le_sum fun r hr ↦ he_bdd (k - r) (by have := mem_range.1 hr; omega) c hc
          _ = rLim * (82 * 2 ^ 91) := by simp
          _ ≤ 46 * (82 * 2 ^ 91) := Nat.mul_le_mul_right _ hrL
          _ < 2 ^ 200 := by decide
      have hfit_U : ∀ c < 1 <<< jD,
          (∑ r ∈ range rLim, e_fn (k - r) c * ((wBias.getD (k - r) #[]).getD r 0)) <
            1 <<< 200 := by
        intro c hc
        rw [shiftLeft_eq_mul_pow, one_mul]
        have hrL : rLim ≤ 46 := min_le_left _ _
        have hterm : ∀ r ∈ range rLim,
            e_fn (k - r) c * ((wBias.getD (k - r) #[]).getD r 0) ≤ (82 * 2 ^ 91) * 2 ^ 97 := by
          intro r hr
          have hr_lt : r < rLim := mem_range.1 hr
          have hr45 : r ≤ 45 := by dsimp [rLim] at hr_lt; omega
          have hi_lt : k - r < maxLen := by omega
          have he := he_bdd (k - r) hi_lt c hc
          have hw : (wBias.getD (k - r) #[]).getD r 0 ≤ 2 ^ 97 := by
            rw [hwB (k - r) hi_lt r hr45]
            have := (abs_le.1 (hW_bdd (k - r) hi_lt r hr45)).2
            exact Int.toNat_le.2 (by omega)
          exact Nat.mul_le_mul he hw
        calc (∑ r ∈ range rLim, _)
            ≤ ∑ _r ∈ range rLim, (82 * 2 ^ 91) * 2 ^ 97 := sum_le_sum hterm
          _ = rLim * ((82 * 2 ^ 91) * 2 ^ 97) := by simp
          _ ≤ 46 * ((82 * 2 ^ 91) * 2 ^ 97) := Nat.mul_le_mul_right _ hrL
          _ < 2 ^ 200 := by decide
      set rowK : Array Int := Array.ofFn fun (cIdx : Fin jCnt) ↦
        let c := cIdx.val
        Int.ofNat ((unpackTreeLim 200 jD jCnt masks200 uPacked).getD c 0 >>> 96) -
          Int.ofNat ((unpackTreeLim 200 jD jCnt masks200 winNext).getD c 0)
      have hrowK : ∀ c < jCnt, (rowK.getD c 0 : ℤ) =
          (∑ r ∈ range (min 46 (k + 1)),
            (e_fn (k - r) c : ℤ) * (W.getD (k - r) #[]).getD r 0) / ((2 ^ 96 : ℤ)) := by
        intro c hc
        dsimp only [rowK]
        rw [array_ofFn_getD _ c 0 hc]; dsimp only
        rw [huPacked, hwinNext, hlane _ hfit_U c hc, hlane _ hfit_S c hc, hIco_eq_range c,
          shiftRight_eq_div_pow]
        set S_nat : ℕ := ∑ r ∈ range rLim, e_fn (k - r) c
        set U_nat : ℕ := ∑ r ∈ range rLim, e_fn (k - r) c * ((wBias.getD (k - r) #[]).getD r 0)
        have hUZ : (U_nat : ℤ) =
            (∑ r ∈ range rLim, (e_fn (k - r) c : ℤ) * (W.getD (k - r) #[]).getD r 0) +
              (S_nat : ℤ) * (2 ^ 96 : ℤ) := by
          dsimp only [U_nat, S_nat]
          push_cast
          rw [sum_mul, ← sum_add_distrib]
          refine sum_congr rfl fun r hr ↦ ?_
          have hr_lt : r < rLim := mem_range.1 hr
          have hr45 : r ≤ 45 := by dsimp [rLim] at hr_lt; omega
          have hi_lt : k - r < maxLen := by omega
          rw [hwB (k - r) hi_lt r hr45]
          have hw_nn : 0 ≤ (W.getD (k - r) #[]).getD r 0 + (2 ^ 96 : ℤ) := by
            have := (abs_le.1 (hW_bdd (k - r) hi_lt r hr45)).1
            omega
          rw [Int.toNat_of_nonneg hw_nn]
          ring
        have hdivZ : Int.ofNat (U_nat / 2 ^ 96) = (U_nat : ℤ) / (2 ^ 96 : ℤ) := by
          rw [Int.ofNat_eq_natCast]; exact_mod_cast Int.natCast_div U_nat (2 ^ 96)
        rw [hdivZ, Int.ofNat_eq_natCast, hUZ,
          Int.add_mul_ediv_right _ _ (by positivity : (2 ^ 96 : ℤ) ≠ 0)]
        dsimp only [rLim]
        rw [show min (45 + 1) (k + 1) = min 46 (k + 1) from rfl]
        omega
      refine ih (k + 1) winNext (acc.push rowK) (by omega)
        (by
          have hsub : k + 1 - 46 = k - 45 := by omega
          rw [hsub]; exact hwinNext)
        (by rw [Array.size_push, hsz])
        fun k' hk' c hc ↦ ?_
      rcases Nat.lt_succ_iff_lt_or_eq.1 hk' with hlt | rfl
      · rw [array_push_getD_lt_wide acc rowK #[] (by omega)]
        exact hacc k' hlt c hc
      · rw [array_push_getD_eq_wide acc rowK #[] hsz]
        exact hrowK c hc
  exact hloop maxLen 0 0 (Array.mkEmpty maxLen) (by omega)
    (by
      have hz : (fun c ↦ ∑ i ∈ Ico (0 - 46) 0, e_fn i c) = fun _ ↦ 0 := by
        funext c; simp
      rw [hz, packTree_zero'])
    (by simp)
    (fun k' hk' ↦ (Nat.not_lt_zero k' hk').elim)

lemma hornerShiftAddCol_spec (rDen r : ℤ) {N j c : ℕ} (hj : j < N)
    (convRows : Array (Array Int)) (cols : ℕ → ℕ → ℤ)
    (hcol : ∀ k < N - j, (convRows.getD k #[]).getD c 0 = cols j k)
    (p : Array Int)
    (hp : ∀ m < N - 1 - j, p.getD m 0 = evalSlowLoop rDen r cols N (N - 1 - j) m) :
    let out := hornerShiftAddCol rDen r (N - j) c convRows p
    out.size = N - j ∧
      ∀ k < N - j, out.getD k 0 = evalSlowLoop rDen r cols N (N - j) k := by
  intro out
  set s := N - 1 - j
  have hs1 : N - j = s + 1 := by dsimp [s]; omega
  have hsN : s < N := by dsimp [s]; omega
  have hj_eq : N - 1 - s = j := by dsimp [s]; omega
  unfold out hornerShiftAddCol
  refine ⟨Array.size_ofFn, fun k hk ↦ ?_⟩
  rw [array_ofFn_getD _ k 0 hk]; dsimp only
  rw [hs1] at hk ⊢
  unfold evalSlowLoop
  rw [ite_eq_left hk, ite_eq_left hsN, hj_eq, hcol k (by omega)]
  congr 1
  unfold hornerShift
  rw [ite_eq_left hk]
  simp only [beq_iff_eq]
  split_ifs with h0 h1 h2
  · rfl
  · rw [hp 0 (by omega)]
  · rw [hp 1 (by omega), hp 0 (by omega)]
  · rw [hp (k - 1) (by omega), hp (k - 2) (by omega), hp (k - 3) (by omega)]

lemma reflHornerWithinBlockLoop_spec (N j0 : ℕ) (rDen b0 b1 : ℤ)
    (convRows : Array (Array Int)) (cols : ℕ → ℕ → ℤ) :
    ∀ (cRem : ℕ), j0 + cRem ≤ N →
      (∀ c < cRem, ∀ k < N - (j0 + c),
        (convRows.getD k #[]).getD c 0 = cols (j0 + c) k) →
      ∀ (p0 p1 : Array Int),
        (∀ m < N - (j0 + cRem), p0.getD m 0 = evalSlowLoop rDen b0 cols N (N - (j0 + cRem)) m) →
        (∀ m < N - (j0 + cRem), p1.getD m 0 = evalSlowLoop rDen b1 cols N (N - (j0 + cRem)) m) →
        let (q0, q1) := reflHornerWithinBlockLoop N j0 rDen b0 b1 convRows cRem (p0, p1)
        (∀ m < N - j0, q0.getD m 0 = evalSlowLoop rDen b0 cols N (N - j0) m) ∧
          (∀ m < N - j0, q1.getD m 0 = evalSlowLoop rDen b1 cols N (N - j0) m)
  | 0, _, _, p0, p1, hp0, hp1 => by
    unfold reflHornerWithinBlockLoop
    rw [Nat.add_zero] at hp0 hp1
    exact ⟨hp0, hp1⟩
  | c + 1, hj, hcol, p0, p1, hp0, hp1 => by
    unfold reflHornerWithinBlockLoop
    dsimp only
    have hjc : j0 + c < N := by omega
    have hsub : N - 1 - (j0 + c) = N - (j0 + (c + 1)) := by omega
    have h0' := (hornerShiftAddCol_spec rDen b0 hjc (c := c) convRows cols
      (hcol c (Nat.lt_succ_self c)) p0 (by rwa [hsub])).2
    have h1' := (hornerShiftAddCol_spec rDen b1 hjc (c := c) convRows cols
      (hcol c (Nat.lt_succ_self c)) p1 (by rwa [hsub])).2
    exact reflHornerWithinBlockLoop_spec N j0 rDen b0 b1 convRows cols c (by omega)
      (fun c' hc' ↦ hcol c' (Nat.lt_succ_of_lt hc')) _ _ h0' h1'

lemma hornerFinalMul_spec (rDen a b : ℤ) (N : ℕ) (isOdd : Bool) (cols : ℕ → ℕ → ℤ)
    (p : Array Int) (hp : ∀ m < N, p.getD m 0 = evalSlowLoop rDen b cols N N m) :
    let r := if isOdd then a else b
    let out := hornerFinalMul rDen r N p
    out.size = N ∧
      ∀ k < N, out.getD k 0 = evalSlow rDen N a b isOdd cols k := by
  intro r out
  unfold out hornerFinalMul
  refine ⟨Array.size_ofFn, fun k hk ↦ ?_⟩
  rw [array_ofFn_getD _ k 0 hk]; dsimp only
  unfold evalSlow hornerLinear
  dsimp only
  change _ = if k < N then Int.tdiv (r * evalSlowLoop rDen b cols N N k + _) rDen else 0
  rw [ite_eq_left hk, hp k hk]
  by_cases hk0 : 0 < k
  · rw [ite_eq_left hk0, ite_eq_left hk0, hp (k - 1) (by omega)]
  · rw [ite_eq_right hk0, ite_eq_right hk0]


/-! ### 6c. Abstract `ℓ¹` error of the floor-divided `46`-tap fast-coordinate convolution -/

/-- Floor-divided `46`-tap fast-coordinate convolution
`(∑_{r < min 46 (k + 1)} E (k - r) * W (k - r) r) / 2 ^ 96`. -/
def fastConvCol (W : ℕ → ℕ → ℤ) (E : ℕ → ℤ) (k : ℕ) : ℤ :=
  (∑ r ∈ range (min 46 (k + 1)), E (k - r) * W (k - r) r) / (2 ^ 96 : ℤ)

lemma abs_ediv_sub_div_le_one (z : ℤ) {D : ℤ} (hD : 0 < D) :
    |((z / D : ℤ) : ℝ) - (z : ℝ) / (D : ℝ)| ≤ 1 := by
  have hDR : (0 : ℝ) < (D : ℝ) := Int.cast_pos.2 hD
  have hdiv := Int.mul_ediv_add_emod z D
  have hm0 : 0 ≤ z % D := Int.emod_nonneg z hD.ne'
  have hm1 : z % D < D := Int.emod_lt_of_pos z hD
  have hR : (z : ℝ) = (D : ℝ) * ((z / D : ℤ) : ℝ) + ((z % D : ℤ) : ℝ) := by
    exact_mod_cast hdiv.symm
  have hm0R : (0 : ℝ) ≤ ((z % D : ℤ) : ℝ) := by exact_mod_cast hm0
  have hm1R : ((z % D : ℤ) : ℝ) < (D : ℝ) := by exact_mod_cast hm1
  have heq : ((z / D : ℤ) : ℝ) - (z : ℝ) / (D : ℝ) = -(((z % D : ℤ) : ℝ) / (D : ℝ)) := by
    rw [hR]; field_simp; ring
  rw [heq, abs_neg, abs_div, abs_of_nonneg hm0R, abs_of_pos hDR, div_le_one hDR]
  exact hm1R.le

private lemma X_mul_reflPoly_sq_pow_eq (q : ℝ) (i : ℕ) :
    (X * reflPoly q ^ 2) ^ i =
      ∑ r ∈ range (2 * i + 1), monomial (i + r) (reflFastWeightExact q i r) := by
  have hrp : reflPoly q = C (-(1 - q)) * X + C q := by
    rw [reflPoly, C_neg]; ring
  rw [mul_pow, ← pow_mul, hrp, add_pow, mul_sum]
  refine sum_congr rfl fun r _ ↦ ?_
  rw [← C_mul_X_pow_eq_monomial]
  unfold reflFastWeightExact
  rw [show (((2 * i).choose r : ℕ) : ℝ[X]) = C (((2 * i).choose r : ℕ) : ℝ) from
    (map_natCast C _).symm]
  rw [mul_pow, ← C_pow, ← C_pow, pow_add, C_mul, C_mul, C_mul, C_pow, C_pow, C_pow, C_neg, C_neg,
    C_1, C_pow, neg_pow (C (1 - q))]
  ring

private lemma reflFastWeightExact_eq_zero {q : ℝ} {i r : ℕ} (h : 2 * i < r) :
    reflFastWeightExact q i r = 0 := by
  unfold reflFastWeightExact
  rw [Nat.choose_eq_zero_of_lt h, Nat.cast_zero]
  ring

private lemma coeff_double_monomial_sum (M R : ℕ) (c : ℕ → ℕ → ℝ) {k : ℕ} (hk : k < M) :
    (∑ i ∈ range M, ∑ r ∈ range R, monomial (i + r) (c i r)).coeff k =
      ∑ r ∈ range (min R (k + 1)), c (k - r) r := by
  rw [finsetSum_coeff]
  simp_rw [finsetSum_coeff, coeff_monomial, Finsupp.single_apply]
  rw [sum_comm]
  have hinner : ∀ r ∈ range R,
      (∑ i ∈ range M, if i + r = k then c i r else 0) = if r ≤ k then c (k - r) r else 0 := by
    intro r _
    by_cases hr : r ≤ k
    · rw [ite_eq_left hr, sum_eq_single (k - r)]
      · rw [ite_eq_left (by omega)]
      · intro i _ hne; exact ite_eq_right (by omega)
      · intro hnot; exact (hnot (mem_range.2 (by omega))).elim
    · rw [ite_eq_right hr]
      exact sum_eq_zero fun i _ ↦ ite_eq_right (by omega)
  rw [sum_congr rfl hinner, ← sum_filter]
  congr 1
  ext r
  simp only [mem_filter, mem_range]
  omega

/-- **`ℓ¹` error of `fastConvCol`** against the exact fast-coordinate column polynomial
`∑_{i < M} E i * (X * reflPoly a_q ^ 2) ^ i` on coefficients `k < M`: floor rounding (`≤ 1` per
coefficient), the `46`-tap weight error (`2 / 2^96` per tap), and the `r ≥ 46` binomial tail `T`. -/
theorem fastConvCol_l1_err_le {a_q T : ℝ} {M : ℕ}
    (W : ℕ → ℕ → ℤ) (E : ℕ → ℤ) (hE0 : ∀ i < M, 0 ≤ E i)
    (hW_err : ∀ i < M, ∀ r ≤ 45,
      |((W i r : ℤ) : ℝ) / ((2 : ℝ) ^ 96) - reflFastWeightExact a_q i r| ≤ 2 / ((2 : ℝ) ^ 96))
    (hW_tail : ∀ i < M, ∑ r ∈ Ico 46 (2 * i + 1), |reflFastWeightExact a_q i r| ≤ T) :
    ∑ k ∈ range M,
      |((fastConvCol W E k : ℤ) : ℝ) -
        (∑ i ∈ range M, C ((E i : ℤ) : ℝ) * (X * reflPoly a_q ^ 2) ^ i).coeff k| ≤
      (M : ℝ) + (92 / ((2 : ℝ) ^ 96) + T) * ∑ i ∈ range M, ((E i : ℤ) : ℝ) := by
  set S96 : ℝ := (2 : ℝ) ^ 96 with hS96
  have hS : (0 : ℝ) < S96 := by positivity
  set Pint : ℝ[X] := ∑ i ∈ range M, C ((E i : ℤ) : ℝ) * (X * reflPoly a_q ^ 2) ^ i
  set Qhat : ℝ[X] := ∑ i ∈ range M, ∑ r ∈ range 46,
    monomial (i + r) (((E i : ℤ) : ℝ) * (((W i r : ℤ) : ℝ) / S96))
  set Qtr : ℝ[X] := ∑ i ∈ range M, ∑ r ∈ range 46,
    monomial (i + r) (((E i : ℤ) : ℝ) * reflFastWeightExact a_q i r)
  have hE0R : ∀ i < M, (0 : ℝ) ≤ ((E i : ℤ) : ℝ) := fun i hi ↦ by exact_mod_cast hE0 i hi
  -- Step 1: floor rounding
  have hstep1 : ∀ k < M, |((fastConvCol W E k : ℤ) : ℝ) - Qhat.coeff k| ≤ 1 := by
    intro k hk
    rw [coeff_double_monomial_sum M 46 _ hk]
    unfold fastConvCol
    have hsum : (∑ r ∈ range (min 46 (k + 1)),
          ((E (k - r) : ℤ) : ℝ) * (((W (k - r) r : ℤ) : ℝ) / S96)) =
        ((∑ r ∈ range (min 46 (k + 1)), E (k - r) * W (k - r) r : ℤ) : ℝ) /
          (((2 ^ 96 : ℤ)) : ℝ) := by
      push_cast; rw [sum_div]
      exact sum_congr rfl fun r _ ↦ by rw [hS96]; ring
    rw [hsum]
    exact abs_ediv_sub_div_le_one _ (by positivity)
  -- Step 2: weight error
  have hstep2 : l1 (Qhat - Qtr) ≤ (92 / S96) * ∑ i ∈ range M, ((E i : ℤ) : ℝ) := by
    have hdiff : Qhat - Qtr = ∑ i ∈ range M, ∑ r ∈ range 46,
        monomial (i + r) (((E i : ℤ) : ℝ) *
          (((W i r : ℤ) : ℝ) / S96 - reflFastWeightExact a_q i r)) := by
      simp only [Qhat, Qtr, ← sum_sub_distrib, ← map_sub, mul_sub]
    rw [hdiff]
    refine (l1_sum_le _ _).trans ?_
    rw [mul_sum]
    refine sum_le_sum fun i hi ↦ ?_
    have hiM := mem_range.1 hi
    refine (l1_sum_le _ _).trans ?_
    calc ∑ r ∈ range 46, l1 (monomial (i + r) (((E i : ℤ) : ℝ) *
            (((W i r : ℤ) : ℝ) / S96 - reflFastWeightExact a_q i r)))
        ≤ ∑ _r ∈ range 46, ((E i : ℤ) : ℝ) * (2 / S96) := by
          refine sum_le_sum fun r hr ↦ ?_
          rw [l1_monomial, abs_mul, abs_of_nonneg (hE0R i hiM)]
          exact mul_le_mul_of_nonneg_left
            (hW_err i hiM r (by have := mem_range.1 hr; omega)) (hE0R i hiM)
      _ = 92 / S96 * ((E i : ℤ) : ℝ) := by simp; ring
  -- Step 3: binomial tail
  have hstep3 : l1 (Qtr - Pint) ≤ T * ∑ i ∈ range M, ((E i : ℤ) : ℝ) := by
    have hdiff : Qtr - Pint = ∑ i ∈ range M, -(∑ r ∈ Ico 46 (max (2 * i + 1) 46),
        monomial (i + r) (((E i : ℤ) : ℝ) * reflFastWeightExact a_q i r)) := by
      simp only [Qtr, Pint, ← sum_sub_distrib]
      refine sum_congr rfl fun i _ ↦ ?_
      rw [X_mul_reflPoly_sq_pow_eq, mul_sum]
      simp_rw [C_mul_monomial]
      set f : ℕ → ℝ[X] := fun r ↦ monomial (i + r) (((E i : ℤ) : ℝ) * reflFastWeightExact a_q i r)
      have h1 : ∑ r ∈ range (2 * i + 1), f r = ∑ r ∈ range (max (2 * i + 1) 46), f r := by
        refine sum_subset (range_subset_range.2 (le_max_left _ _)) fun r _ hr ↦ ?_
        rw [mem_range] at hr
        simp only [f, reflFastWeightExact_eq_zero (by omega : 2 * i < r), mul_zero, map_zero]
      have h2 : ∑ r ∈ range (max (2 * i + 1) 46), f r =
          ∑ r ∈ range 46, f r + ∑ r ∈ Ico 46 (max (2 * i + 1) 46), f r :=
        (sum_range_add_sum_Ico f (le_max_right _ _)).symm
      change ∑ r ∈ range 46, f r - ∑ r ∈ range (2 * i + 1), f r = _
      rw [h1, h2]; ring
    rw [hdiff, mul_sum]
    refine (l1_sum_le _ _).trans (sum_le_sum fun i hi ↦ ?_)
    have hiM := mem_range.1 hi
    rw [l1_neg_eq]
    have hIco : Ico 46 (max (2 * i + 1) 46) = Ico 46 (2 * i + 1) := by
      ext r; simp only [mem_Ico]; omega
    rw [hIco]
    refine (l1_sum_le _ _).trans ?_
    simp_rw [l1_monomial, abs_mul, abs_of_nonneg (hE0R i hiM)]
    rw [← mul_sum, mul_comm]
    exact mul_le_mul_of_nonneg_right (hW_tail i hiM) (hE0R i hiM)
  -- Combine
  calc ∑ k ∈ range M, |((fastConvCol W E k : ℤ) : ℝ) - Pint.coeff k|
      ≤ ∑ k ∈ range M, (|((fastConvCol W E k : ℤ) : ℝ) - Qhat.coeff k| +
          |(Qhat - Qtr).coeff k| + |(Qtr - Pint).coeff k|) := by
        refine sum_le_sum fun k _ ↦ ?_
        rw [coeff_sub, coeff_sub]
        set x := ((fastConvCol W E k : ℤ) : ℝ)
        calc |x - Pint.coeff k|
            = |(x - Qhat.coeff k) + (Qhat.coeff k - Qtr.coeff k) + (Qtr.coeff k - Pint.coeff k)| := by
              ring_nf
          _ ≤ |x - Qhat.coeff k| + |Qhat.coeff k - Qtr.coeff k| + |Qtr.coeff k - Pint.coeff k| :=
              (abs_add_le _ _).trans (add_le_add (abs_add_le _ _) le_rfl)
    _ = (∑ k ∈ range M, |((fastConvCol W E k : ℤ) : ℝ) - Qhat.coeff k|) +
          (∑ k ∈ range M, |(Qhat - Qtr).coeff k|) + ∑ k ∈ range M, |(Qtr - Pint).coeff k| := by
        rw [sum_add_distrib, sum_add_distrib]
    _ ≤ (M : ℝ) + (92 / S96) * (∑ i ∈ range M, ((E i : ℤ) : ℝ)) +
          T * ∑ i ∈ range M, ((E i : ℤ) : ℝ) := by
        refine add_le_add (add_le_add ?_ ((sum_abs_coeff_le_l1 _ M).trans hstep2))
          ((sum_abs_coeff_le_l1 _ M).trans hstep3)
        calc ∑ k ∈ range M, |((fastConvCol W E k : ℤ) : ℝ) - Qhat.coeff k|
            ≤ ∑ _k ∈ range M, (1 : ℝ) := sum_le_sum fun k hk ↦ hstep1 k (mem_range.1 hk)
          _ = (M : ℝ) := by simp
    _ = (M : ℝ) + (92 / S96 + T) * ∑ i ∈ range M, ((E i : ℤ) : ℝ) := by ring


/-! ### 6d. Block-streaming structure of `fastReflSameParityHorner` -/

lemma reflEnergyBlock_le (d w active : ℕ) (masks128 : Array ℕ)
    (pReBlk pImBlk : Array ℕ × Array Int) (bShift : Array ℕ) (constBias : Int) (c : ℕ) :
    (reflEnergyBlock d w active masks128 pReBlk pImBlk bShift constBias).getD c 0 ≤ 2 ^ 91 := by
  rcases pReBlk with ⟨cRe, nSumRe⟩
  rcases pImBlk with ⟨cIm, nSumIm⟩
  unfold reflEnergyBlock
  dsimp only
  by_cases hc : c < active
  · rw [array_ofFn_getD _ c 0 hc]
    dsimp only
    generalize hre : roundFixedK b58Int _ = re
    generalize him : roundFixedK b58Int _ = im
    have hbd : ∀ (x : ℤ) (y : ℤ), roundFixedK b58Int y = x → x * x ≤ 2 ^ 58 * 2 ^ 58 := by
      intro x y hxy
      have hx : |x| ≤ 2 ^ 58 := by
        rw [← hxy, roundFixedK_eq_roundFixed b58Int_nonneg, ← b58Int_eq]
        exact abs_roundFixed_le b58Int_nonneg _
      rw [← abs_mul_abs_self x]
      exact mul_le_mul hx hx (abs_nonneg _) (by positivity)
    have h1 := hbd re _ hre
    have h2 := hbd im _ him
    rw [shiftRight_eq_div_pow]
    refine Nat.div_le_of_le_mul ?_
    rw [Int.toNat_le]
    push_cast
    nlinarith
  · rw [array_getD_of_ge _ c 0 (by rw [Array.size_ofFn]; omega)]
    positivity

private lemma getD_ofFn_nat_le {n C : ℕ} (f : Fin n → ℕ) (hf : ∀ b, f b ≤ C) (i : ℕ) :
    (Array.ofFn f).getD i 0 ≤ C := by
  by_cases hi : i < n
  · rw [array_ofFn_getD _ i 0 hi]; exact hf _
  · rw [array_getD_of_ge _ i 0 (by rw [Array.size_ofFn]; omega)]; positivity

private lemma getD_getD_ofFn_le {n C : ℕ} (f : Fin n → Array ℕ)
    (hf : ∀ b : Fin n, ∀ c, (f b).getD c 0 ≤ C) (x y : ℕ) :
    ((Array.ofFn f).getD x #[]).getD y 0 ≤ C := by
  by_cases hx : x < n
  · rw [array_ofFn_getD _ x _ hx]; exact hf _ _
  · rw [array_getD_of_ge _ x _ (by rw [Array.size_ofFn]; omega)]; simp [Array.getD]

lemma reflModeEnergyCol_le (d w N : ℕ) (masks128 : Array ℕ) (aOrd bOrd : ℕ)
    (rPreps : Array (Array ℕ × ℤ)) (pRe pIm : Array (Array ℕ × Array Int)) (j i : ℕ) :
    (reflModeEnergyCol d w N masks128 aOrd bOrd rPreps pRe pIm j).getD i 0 ≤ 2 ^ 91 := by
  unfold reflModeEnergyCol
  by_cases hg : decide (bOrd / 2 ≤ j ∧ aOrd / 2 < N - j) = true
  · simp only [hg, ↓reduceIte]
    generalize rPreps.getD (j - bOrd / 2) (#[], 0) = pr
    rcases pr with ⟨bShift, constBias⟩
    refine getD_ofFn_nat_le _ (fun b ↦ ?_) i
    split
    · positivity
    · exact getD_getD_ofFn_le _ (fun _ _ ↦ reflEnergyBlock_le ..) _ _
  · simp only [hg, Bool.false_eq_true, ↓reduceIte]
    unfold Array.getD
    split
    · simp
    · positivity

lemma modeEnergyCol_le (d w N : ℕ) (masks128 : Array ℕ) (mp : ReflModePack) (j i : ℕ) :
    (modeEnergyCol d w N masks128 mp j).getD i 0 ≤ 2 ^ 91 := by
  rcases mp with ⟨aOrd, bOrd, rPreps, pRe, pIm⟩
  exact reflModeEnergyCol_le ..

/-- Shard energy at fast index `i`, slow column `j`: the sum over the shard's pre-packed modes of
the floored energy columns, cut to `i < N - j`. -/
def fastShardEnergy (d w N : ℕ) (masks128 : Array ℕ) (modePacked : Array ReflModePack)
    (j i : ℕ) : ℕ :=
  if i < N - j then
    ∑ mPos ∈ range modePacked.size,
      (modeEnergyCol d w N masks128 (modePacked.getD mPos (0, 0, #[], #[], #[])) j).getD i 0
  else 0

lemma fastShardEnergy_le (d w N : ℕ) (masks128 : Array ℕ) (modePacked : Array ReflModePack)
    (hsz : modePacked.size ≤ 82) (j i : ℕ) :
    fastShardEnergy d w N masks128 modePacked j i ≤ 82 * 2 ^ 91 := by
  unfold fastShardEnergy
  split_ifs
  · calc (∑ mPos ∈ range modePacked.size, _)
        ≤ ∑ _mPos ∈ range modePacked.size, 2 ^ 91 := sum_le_sum fun _ _ ↦ modeEnergyCol_le ..
      _ = modePacked.size * 2 ^ 91 := by simp
      _ ≤ 82 * 2 ^ 91 := Nat.mul_le_mul_right _ hsz
  · positivity

lemma fastShardBlockEPacked_getD (d w N : ℕ) (masks128 : Array ℕ)
    (modePacked : Array ReflModePack) (j0 jCnt : ℕ) {i : ℕ} (hi : i < N - j0) :
    (fastShardBlockEPacked d w N masks128 modePacked j0 jCnt).getD i 0 =
      packTree 200 9 0 (fun c ↦
        if c < jCnt then fastShardEnergy d w N masks128 modePacked (j0 + c) i else 0) := by
  unfold fastShardBlockEPacked
  dsimp only
  rw [array_ofFn_getD _ i 0 hi]
  dsimp only
  congr 1
  funext c
  by_cases hc : c < jCnt
  · rw [ite_eq_left hc]
    unfold fastShardEnergy
    by_cases hic : i < N - (j0 + c)
    · rw [ite_eq_left (by simp [hc, hic]), ite_eq_left hic, sumNat_eq_sum]
      refine sum_congr rfl fun mPos hm ↦ ?_
      rw [array_ofFn_getD _ mPos #[] (mem_range.1 hm)]
      dsimp only
      rw [array_ofFn_getD _ c #[] hc]
    · rw [ite_eq_right (by simp [hic]), ite_eq_right hic]
  · rw [ite_eq_right (by simp [hc]), ite_eq_right hc]

/-- Kernel slow-coordinate columns of a shard: the floor-divided `46`-tap contraction of the shard
energies. -/
def fastShardCols (d w N : ℕ) (masks128 : Array ℕ) (modePacked : Array ReflModePack)
    (W : Array (Array Int)) (j k : ℕ) : ℤ :=
  fastConvCol (fun i r ↦ (W.getD i #[]).getD r 0)
    (fun i ↦ (fastShardEnergy d w N masks128 modePacked j i : ℤ)) k

lemma fastShardBlockStep_spec (d w N : ℕ) (masks128 : Array ℕ) (wBias : Array (Array ℕ))
    (modePacked : Array ReflModePack) (hsz : modePacked.size ≤ 82) (rDenZ b0Z b1Z : ℤ)
    (W : Array (Array Int))
    (hW_bdd : ∀ i < N, ∀ r ≤ 45, |(W.getD i #[]).getD r 0| ≤ (2 ^ 96 : ℤ))
    (hwB : ∀ i < N, ∀ r ≤ 45,
      (wBias.getD i #[]).getD r 0 = ((W.getD i #[]).getD r 0 + (2 ^ 96 : ℤ)).toNat)
    {jb : ℕ} (hjb : jb * 512 < N) (p0 p1 : Array Int)
    (hp0 : ∀ m < N - min N ((jb + 1) * 512),
      p0.getD m 0 = evalSlowLoop rDenZ b0Z (fastShardCols d w N masks128 modePacked W) N
        (N - min N ((jb + 1) * 512)) m)
    (hp1 : ∀ m < N - min N ((jb + 1) * 512),
      p1.getD m 0 = evalSlowLoop rDenZ b1Z (fastShardCols d w N masks128 modePacked W) N
        (N - min N ((jb + 1) * 512)) m) :
    let q := fastShardBlockStep d w N masks128 wBias modePacked rDenZ b0Z b1Z jb (p0, p1)
    (∀ m < N - jb * 512, q.1.getD m 0 = evalSlowLoop rDenZ b0Z
        (fastShardCols d w N masks128 modePacked W) N (N - jb * 512) m) ∧
      (∀ m < N - jb * 512, q.2.getD m 0 = evalSlowLoop rDenZ b1Z
        (fastShardCols d w N masks128 modePacked W) N (N - jb * 512) m) := by
  intro q
  set j0 := jb * 512 with hj0
  set jCnt := min 512 (N - j0) with hjCnt
  have hjCnt9 : jCnt ≤ 1 <<< 9 := by
    rw [Nat.shiftLeft_eq, one_mul]; exact min_le_left _ _
  have hconv := reflConvRowsLoop_spec 9 jCnt (N - j0) hjCnt9 (buildTreeMasks 200 9) rfl
    (fun i c ↦ if c < jCnt then fastShardEnergy d w N masks128 modePacked (j0 + c) i else 0)
    (fun i _ c _ ↦ by
      split_ifs
      · exact fastShardEnergy_le d w N masks128 modePacked hsz _ _
      · positivity)
    (fastShardBlockEPacked d w N masks128 modePacked j0 jCnt)
    (fun i hi ↦ fastShardBlockEPacked_getD d w N masks128 modePacked j0 jCnt hi)
    W (fun i hi r hr ↦ hW_bdd i (by omega) r hr) wBias (fun i hi r hr ↦ hwB i (by omega) r hr)
  obtain ⟨_, hrows⟩ := hconv
  have hcol : ∀ c < jCnt, ∀ k < N - (j0 + c),
      ((reflConvRowsLoop 45 9 jCnt (buildTreeMasks 200 9)
          (fastShardBlockEPacked d w N masks128 modePacked j0 jCnt) wBias
          (N - j0) 0 0 (Array.mkEmpty (N - j0))).getD k #[]).getD c 0 =
        fastShardCols d w N masks128 modePacked W (j0 + c) k := by
    intro c hc k hk
    rw [hrows k (by omega) c hc]
    unfold fastShardCols fastConvCol
    congr 1
    refine sum_congr rfl fun r _ ↦ ?_
    rw [ite_eq_left hc]
  have hend : j0 + jCnt = min N ((jb + 1) * 512) := by
    rw [hjCnt, hj0]; rw [Nat.add_mul, one_mul]; omega
  have hspec := reflHornerWithinBlockLoop_spec N j0 rDenZ b0Z b1Z
    (reflConvRowsLoop 45 9 jCnt (buildTreeMasks 200 9)
      (fastShardBlockEPacked d w N masks128 modePacked j0 jCnt) wBias
      (N - j0) 0 0 (Array.mkEmpty (N - j0)))
    (fastShardCols d w N masks128 modePacked W) jCnt (by omega) hcol p0 p1
    (by rw [hend]; exact hp0) (by rw [hend]; exact hp1)
  exact hspec

lemma fastShardBlockLoop_spec (d w N : ℕ) (masks128 : Array ℕ) (wBias : Array (Array ℕ))
    (modePacked : Array ReflModePack) (hsz : modePacked.size ≤ 82) (rDenZ b0Z b1Z : ℤ)
    (W : Array (Array Int))
    (hW_bdd : ∀ i < N, ∀ r ≤ 45, |(W.getD i #[]).getD r 0| ≤ (2 ^ 96 : ℤ))
    (hwB : ∀ i < N, ∀ r ≤ 45,
      (wBias.getD i #[]).getD r 0 = ((W.getD i #[]).getD r 0 + (2 ^ 96 : ℤ)).toNat) :
    ∀ (t : ℕ), t * 512 < N + 512 → ∀ (p0 p1 : Array Int),
      (∀ m < N - min N (t * 512),
        p0.getD m 0 = evalSlowLoop rDenZ b0Z (fastShardCols d w N masks128 modePacked W) N
          (N - min N (t * 512)) m) →
      (∀ m < N - min N (t * 512),
        p1.getD m 0 = evalSlowLoop rDenZ b1Z (fastShardCols d w N masks128 modePacked W) N
          (N - min N (t * 512)) m) →
      let q := fastShardBlockLoop d w N masks128 wBias modePacked rDenZ b0Z b1Z t (p0, p1)
      (∀ m < N, q.1.getD m 0 =
          evalSlowLoop rDenZ b0Z (fastShardCols d w N masks128 modePacked W) N N m) ∧
        (∀ m < N, q.2.getD m 0 =
          evalSlowLoop rDenZ b1Z (fastShardCols d w N masks128 modePacked W) N N m)
  | 0, _, p0, p1, hp0, hp1 => by
    simp only [zero_mul, Nat.min_zero, Nat.sub_zero] at hp0 hp1
    exact ⟨hp0, hp1⟩
  | jb + 1, ht, p0, p1, hp0, hp1 => by
    have hjb : jb * 512 < N := by rw [Nat.add_mul, one_mul] at ht; omega
    obtain ⟨h0, h1⟩ := fastShardBlockStep_spec d w N masks128 wBias modePacked hsz rDenZ b0Z b1Z
      W hW_bdd hwB hjb p0 p1 hp0 hp1
    have hmin : N - min N (jb * 512) = N - jb * 512 := by rw [min_eq_right hjb.le]
    show (∀ m < N, (fastShardBlockLoop d w N masks128 wBias modePacked rDenZ b0Z b1Z jb
        (fastShardBlockStep d w N masks128 wBias modePacked rDenZ b0Z b1Z jb (p0, p1))).1.getD m 0 =
          _) ∧ _
    exact fastShardBlockLoop_spec d w N masks128 wBias modePacked hsz rDenZ b0Z b1Z W hW_bdd hwB
      jb (by omega) _ _ (by rw [hmin]; exact h0) (by rw [hmin]; exact h1)


/-- **`fastReflSameParityHorner` computes the signed slow Horner evaluation** of the shard's
`46`-tap fast-coordinate columns: `out_ρ[k] = ± evalSlow rDen N a b_ρ isOdd cols k` (sign `-` for
odd shards). -/
theorem fastReflSameParityHorner_eq {d N rDen aFast b0 b1 : ℕ} (hN : N ≤ 10000)
    (hRD : 0 < rDen) (ha : aFast ≤ rDen)
    (h5 : (2 * (N : ℝ)) * (1 - (aFast : ℝ) / (rDen : ℝ)) ≤ 5)
    {isOdd : Bool} {mIdxs : List ℕ} (hlen : mIdxs.length ≤ 82)
    {lagU1Map lagU2Map : ℕ → Array (Array Int)}
    {modeCols : ℕ → Array (Array Int) × Array (Array Int)}
    {okPar : Bool} {out0 out1 : Array Int}
    (hres : fastReflSameParityHorner d N rDen aFast b0 b1 isOdd mIdxs lagU1Map lagU2Map modeCols =
      (okPar, out0, out1)) :
    let cols := fastShardCols d 144 N (buildTreeMasks 128 d)
      (reflModePacks d N mIdxs lagU1Map lagU2Map modeCols) (buildReflFastWeights96 N rDen aFast 45)
    ∀ k < N,
      out0.getD k 0 = (if isOdd then -1 else 1) *
          evalSlow (rDen : ℤ) N (aFast : ℤ) (b0 : ℤ) isOdd cols k ∧
        out1.getD k 0 = (if isOdd then -1 else 1) *
          evalSlow (rDen : ℤ) N (aFast : ℤ) (b1 : ℤ) isOdd cols k := by
  intro cols
  set W := buildReflFastWeights96 N rDen aFast 45 with hW
  set modePacked := reflModePacks d N mIdxs lagU1Map lagU2Map modeCols with hmp
  obtain ⟨_, hWi⟩ := buildReflFastWeights96_sound hN hRD ha h5
  have hW_bdd : ∀ i < N, ∀ r ≤ 45, |(W.getD i #[]).getD r 0| ≤ (2 ^ 96 : ℤ) :=
    fun i hi r hr ↦ (hWi i hi).1 r hr
  have hwB : ∀ i < N, ∀ r ≤ 45,
      ((reflFastWeightsBiased N rDen aFast).getD i #[]).getD r 0 =
        ((W.getD i #[]).getD r 0 + (2 ^ 96 : ℤ)).toNat := by
    intro i hi r hr
    unfold reflFastWeightsBiased
    rw [array_ofFn_getD _ i #[] hi]
    dsimp only
    rw [array_ofFn_getD _ r 0 (by omega)]
  have hsz : modePacked.size ≤ 82 := by
    rw [hmp]; unfold reflModePacks; simpa using hlen
  have hloop := fastShardBlockLoop_spec d 144 N (buildTreeMasks 128 d)
    (reflFastWeightsBiased N rDen aFast) modePacked hsz (rDen : ℤ) (b0 : ℤ) (b1 : ℤ) W hW_bdd hwB
    ((N + 511) / 512) (by omega) #[] #[]
    (fun m hm ↦ by exfalso; omega) (fun m hm ↦ by exfalso; omega)
  obtain ⟨hq0, hq1⟩ := hloop
  unfold fastReflSameParityHorner at hres
  simp only [Int.ofNat_eq_natCast] at hres
  set q := fastShardBlockLoop d 144 N (buildTreeMasks 128 d) (reflFastWeightsBiased N rDen aFast)
    modePacked (rDen : ℤ) (b0 : ℤ) (b1 : ℤ) ((N + 511) / 512) (#[], #[]) with hq
  intro k hk
  cases isOdd with
  | false =>
    simp only [Bool.not_false, ↓reduceIte, Prod.mk.injEq] at hres
    obtain ⟨_, ho0, ho1⟩ := hres
    have e0 := (hornerFinalMul_spec (rDen : ℤ) (aFast : ℤ) (b0 : ℤ) N false cols q.1 hq0).2 k hk
    have e1 := (hornerFinalMul_spec (rDen : ℤ) (aFast : ℤ) (b1 : ℤ) N false cols q.2 hq1).2 k hk
    simp only [Bool.false_eq_true, ↓reduceIte] at e0 e1
    rw [← ho0, ← ho1, e0, e1]
    simp
  | true =>
    simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte, Prod.mk.injEq] at hres
    obtain ⟨_, ho0, ho1⟩ := hres
    have e0 := (hornerFinalMul_spec (rDen : ℤ) (aFast : ℤ) (b0 : ℤ) N true cols q.1 hq0).2 k hk
    have e1 := (hornerFinalMul_spec (rDen : ℤ) (aFast : ℤ) (b1 : ℤ) N true cols q.2 hq1).2 k hk
    simp only [↓reduceIte] at e0 e1
    rw [← ho0, ← ho1, array_ofFn_getD _ k 0 hk, array_ofFn_getD _ k 0 hk]
    dsimp only
    rw [e0, e1]
    simp


/-! ### 6e. Aggregated reflected head error over a same-parity shard partition -/

private lemma l1_X_mul_reflPoly_sq_le_one' {q : ℝ} (hq0 : 0 ≤ q) (hq1 : q ≤ 1) :
    l1 (X * reflPoly q ^ 2) ≤ 1 := by
  calc l1 (X * reflPoly q ^ 2) ≤ l1 (X : ℝ[X]) * l1 (reflPoly q ^ 2) := l1_mul_le _ _
    _ ≤ 1 * (l1 (reflPoly q) ^ 2) := by
        rw [l1_X]; exact mul_le_mul_of_nonneg_left (l1_pow_le _ 2) zero_le_one
    _ ≤ 1 := by rw [one_mul]; exact pow_le_one₀ (l1_nonneg _) (l1_reflPoly_le_one hq0 hq1)

private lemma l1_pow_X_mul_reflPoly_sq_le_one {q : ℝ} (hq0 : 0 ≤ q) (hq1 : q ≤ 1) (n : ℕ) :
    l1 ((X * reflPoly q ^ 2) ^ n) ≤ 1 :=
  (l1_pow_le _ n).trans (pow_le_one₀ (l1_nonneg _) (l1_X_mul_reflPoly_sq_le_one' hq0 hq1))

/-- Reflected double Horner polynomial `reflPoly qr * ∑_j (∑_i Δ i j (X P_a²)^i) (X P_b²)^j`. -/
def reflDoublePoly (qr qa qb : ℝ) (N : ℕ) (Δ : ℕ → ℕ → ℝ) : ℝ[X] :=
  reflPoly qr * ∑ j ∈ range N,
    (∑ i ∈ range (N - j), C (Δ i j) * (X * reflPoly qa ^ 2) ^ i) * (X * reflPoly qb ^ 2) ^ j

private lemma l1_reflDoublePoly_le {qr qa qb : ℝ} (hr0 : 0 ≤ qr) (hr1 : qr ≤ 1)
    (ha0 : 0 ≤ qa) (ha1 : qa ≤ 1) (hb0 : 0 ≤ qb) (hb1 : qb ≤ 1) (N : ℕ) (Δ : ℕ → ℕ → ℝ) :
    l1 (reflDoublePoly qr qa qb N Δ) ≤ ∑ j ∈ range N, ∑ i ∈ range (N - j), |Δ i j| := by
  unfold reflDoublePoly
  refine (l1_mul_le _ _).trans ?_
  refine (mul_le_mul_of_nonneg_right (l1_reflPoly_le_one hr0 hr1) (l1_nonneg _)).trans ?_
  rw [one_mul]
  refine (l1_sum_le _ _).trans (sum_le_sum fun j _ ↦ ?_)
  refine (l1_mul_le _ _).trans ?_
  refine (mul_le_mul_of_nonneg_left (l1_pow_X_mul_reflPoly_sq_le_one hb0 hb1 j)
    (l1_nonneg _)).trans ?_
  rw [mul_one]
  refine (l1_sum_le _ _).trans (sum_le_sum fun i _ ↦ ?_)
  refine (l1_mul_le _ _).trans ?_
  rw [l1_C]
  exact (mul_le_mul_of_nonneg_left (l1_pow_X_mul_reflPoly_sq_le_one ha0 ha1 i)
    (abs_nonneg _)).trans_eq (mul_one _)

private lemma reflDoublePoly_sub (qr qa qb : ℝ) (N : ℕ) (Δ₁ Δ₂ : ℕ → ℕ → ℝ) :
    reflDoublePoly qr qa qb N Δ₁ - reflDoublePoly qr qa qb N Δ₂ =
      reflDoublePoly qr qa qb N (fun i j ↦ Δ₁ i j - Δ₂ i j) := by
  unfold reflDoublePoly
  rw [← mul_sub, ← sum_sub_distrib]
  congr 1
  refine sum_congr rfl fun j _ ↦ ?_
  rw [← sub_mul, ← sum_sub_distrib]
  congr 1
  refine sum_congr rfl fun i _ ↦ ?_
  rw [← sub_mul, ← map_sub]

private lemma sum_reflDoublePoly {ι : Type*} (S : Finset ι) (qr qa qb : ℝ) (N : ℕ)
    (Δ : ι → ℕ → ℕ → ℝ) :
    ∑ s ∈ S, reflDoublePoly qr qa qb N (Δ s) =
      reflDoublePoly qr qa qb N (fun i j ↦ ∑ s ∈ S, Δ s i j) := by
  unfold reflDoublePoly
  rw [← mul_sum, sum_comm]
  congr 1
  refine sum_congr rfl fun j _ ↦ ?_
  rw [← sum_mul, sum_comm]
  congr 1
  refine sum_congr rfl fun i _ ↦ ?_
  rw [← sum_mul, ← map_sum]

/-- **Aggregated reflected finite-head `ℓ¹` error** for a same-parity shard partition `S`:
the summed shard outputs `∑_s out_s / 2^90` approximate
`bivarKernel (-reflPoly a_q) (reflPoly b_q) μ` on `k < N` within the per-shard floor/weight/tail
budget plus the `164`-slice mode error and the `2 ^ 26` flooring of the energies. -/
theorem refl_shards_total_l1_err_le {ι : Type*} (S : Finset ι) (odd : ι → Bool)
    {B R_DEN a b : ℤ} (hB58 : B = 2 ^ 58)
    (hRD : 0 < R_DEN) (ha0 : 0 ≤ a) (ha1 : a ≤ R_DEN) (hb0 : 0 ≤ b) (hb1 : b ≤ R_DEN)
    {N L_ref : ℕ} (hB_large : ((13 * L_ref : ℕ) : ℝ) ≤ (B : ℝ))
    {re_true im_true : ℕ → ℕ → ℕ → ℝ} {re_int im_int : ℕ → ℕ → ℕ → ℤ}
    (hnorm : ∑ m_idx ∈ range 82,
      (frobSq N N (re_true m_idx) + frobSq N N (im_true m_idx)) ≤ 1)
    (hre_err : ∀ m_idx < 82,
      frobNorm N N (fun u v ↦ ((re_int m_idx u v : ℤ) : ℝ) / (B : ℝ) - re_true m_idx u v) ≤
        (L_ref : ℝ) / (B : ℝ))
    (him_err : ∀ m_idx < 82,
      frobNorm N N (fun u v ↦ ((im_int m_idx u v : ℤ) : ℝ) / (B : ℝ) - im_true m_idx u v) ≤
        (L_ref : ℝ) / (B : ℝ))
    {μ : ℕ × ℕ → ℝ} (hpar : ∀ p : ℕ × ℕ, (p.1 + p.2) % 2 = 0 → μ p = 0)
    (hμ_eq : ∀ δ < 2, ∀ i j, i + j < N →
      μ (2 * i + δ, 2 * j + 1 - δ) = exactReflEnergy N re_true im_true δ i j)
    {T : ℝ} (hT0 : 0 ≤ T) (W : ℕ → ℕ → ℤ)
    (hW_err : ∀ i < N, ∀ r ≤ 45,
      |((W i r : ℤ) : ℝ) / ((2 : ℝ) ^ 96) - reflFastWeightExact ((a : ℝ) / (R_DEN : ℝ)) i r| ≤
        2 / ((2 : ℝ) ^ 96))
    (hW_tail : ∀ i < N,
      ∑ r ∈ Ico 46 (2 * i + 1), |reflFastWeightExact ((a : ℝ) / (R_DEN : ℝ)) i r| ≤ T)
    (E : ι → ℕ → ℕ → ℕ) (hE_bdd : ∀ s j i, E s j i ≤ 82 * 2 ^ 91)
    (hE_ev : ∀ j i, i + j < N →
      ∑ s ∈ S.filter (fun s ↦ odd s = false), ((E s j i : ℕ) : ℤ) =
        dyadicReflEnergy N re_int im_int 0 i j)
    (hE_od : ∀ j i, i + j < N →
      ∑ s ∈ S.filter (fun s ↦ odd s = true), ((E s j i : ℕ) : ℤ) =
        dyadicReflEnergy N re_int im_int 1 i j)
    (out : ι → ℕ → ℤ)
    (hout : ∀ s ∈ S, ∀ k < N, out s k = (if odd s then -1 else 1) *
      evalSlow R_DEN N a b (odd s) (fun j k ↦ fastConvCol W (fun i ↦ (E s j i : ℤ)) k) k) :
    let a_q := (a : ℝ) / (R_DEN : ℝ)
    let b_q := (b : ℝ) / (R_DEN : ℝ)
    ∑ k ∈ range N,
      |((∑ s ∈ S, out s k : ℤ) : ℝ) / ((2 : ℝ) ^ 90) -
        bivarKernel (-reflPoly a_q) (reflPoly b_q) μ k| ≤
      (S.card : ℝ) * (2 * (N : ℝ) ^ 2 + (92 / ((2 : ℝ) ^ 96) + T) * (82 * 2 ^ 91 * (N : ℝ) ^ 2)) /
          ((2 : ℝ) ^ 90) +
        (3 * (((13 * L_ref : ℕ) : ℝ) / (B : ℝ)) + ((82 * N ^ 2 : ℕ) : ℝ) / ((2 : ℝ) ^ 90)) := by
  intro a_q b_q
  set S90 : ℝ := (2 : ℝ) ^ 90 with hS90
  have hS : 0 < S90 := by positivity
  have hRDR : (0 : ℝ) < (R_DEN : ℝ) := Int.cast_pos.2 hRD
  have haq0 : 0 ≤ a_q := div_nonneg (by exact_mod_cast ha0) hRDR.le
  have haq1 : a_q ≤ 1 := (div_le_one hRDR).2 (Int.cast_le.2 ha1)
  have hbq0 : 0 ≤ b_q := div_nonneg (by exact_mod_cast hb0) hRDR.le
  have hbq1 : b_q ≤ 1 := (div_le_one hRDR).2 (Int.cast_le.2 hb1)
  set c : ℝ := 92 / ((2 : ℝ) ^ 96) + T with hc
  have hc0 : 0 ≤ c := by positivity
  set eSh : ℝ := 2 * (N : ℝ) ^ 2 + c * (82 * 2 ^ 91 * (N : ℝ) ^ 2) with heSh
  let cols : ι → ℕ → ℕ → ℤ := fun s j k ↦ fastConvCol W (fun i ↦ (E s j i : ℤ)) k
  let Ecol : ι → ℕ → ℕ → ℝ := fun s i j ↦ (((E s j i : ℕ) : ℤ) : ℝ)
  let rq : ι → ℝ := fun s ↦ if odd s then a_q else b_q
  let Ps : ι → ℝ[X] := fun s ↦ reflDoublePoly (rq s) a_q b_q N (Ecol s)
  -- Per-shard error
  have hshard : ∀ s ∈ S, ∑ k ∈ range N,
      |((evalSlow R_DEN N a b (odd s) (cols s) k : ℤ) : ℝ) - (Ps s).coeff k| ≤ eSh := by
    intro s _
    have h1 : ∑ k ∈ range N,
        |((evalSlow R_DEN N a b (odd s) (cols s) k : ℤ) : ℝ) - (Ps s).coeff k| ≤
        ((N * (N + 1) / 2 : ℕ) : ℝ) + ∑ j ∈ range N, ∑ k ∈ range (N - j),
          |((cols s j k : ℤ) : ℝ) -
            (∑ i ∈ range (N - j), C (Ecol s i j) * (X * reflPoly a_q ^ 2) ^ i).coeff k| :=
      evalSlow_l1_err_le hRD ha0 ha1 hb0 hb1 N (odd s) (cols s)
        (fun j ↦ ∑ i ∈ range (N - j), C (Ecol s i j) * (X * reflPoly a_q ^ 2) ^ i)
    have hcol : ∀ j ∈ range N, ∑ k ∈ range (N - j),
        |((cols s j k : ℤ) : ℝ) -
          (∑ i ∈ range (N - j), C (Ecol s i j) * (X * reflPoly a_q ^ 2) ^ i).coeff k| ≤
        (N : ℝ) + c * (82 * 2 ^ 91 * (N : ℝ)) := by
      intro j hj
      have h2 := fastConvCol_l1_err_le (a_q := a_q) (T := T) (M := N - j) W
        (fun i ↦ (E s j i : ℤ)) (fun _ _ ↦ Int.natCast_nonneg _)
        (fun i hi r hr ↦ hW_err i (by omega) r hr) (fun i hi ↦ hW_tail i (by omega))
      refine h2.trans ?_
      have hNj : ((N - j : ℕ) : ℝ) ≤ (N : ℝ) := Nat.cast_le.2 (Nat.sub_le N j)
      have hEsum : ∑ i ∈ range (N - j), (((E s j i : ℕ) : ℤ) : ℝ) ≤ 82 * 2 ^ 91 * (N : ℝ) := by
        calc ∑ i ∈ range (N - j), (((E s j i : ℕ) : ℤ) : ℝ)
            ≤ ∑ _i ∈ range (N - j), (82 * 2 ^ 91 : ℝ) := by
              refine sum_le_sum fun i _ ↦ ?_
              have := hE_bdd s j i
              push_cast
              exact_mod_cast this
          _ = ((N - j : ℕ) : ℝ) * (82 * 2 ^ 91) := by simp
          _ ≤ (N : ℝ) * (82 * 2 ^ 91) := mul_le_mul_of_nonneg_right hNj (by positivity)
          _ = 82 * 2 ^ 91 * (N : ℝ) := by ring
      exact add_le_add hNj (mul_le_mul_of_nonneg_left hEsum hc0)
    have htri : ((N * (N + 1) / 2 : ℕ) : ℝ) ≤ (N : ℝ) ^ 2 := by
      have : N * (N + 1) / 2 ≤ N ^ 2 := by
        rcases N with _ | n
        · simp
        · exact Nat.div_le_of_le_mul (by nlinarith)
      exact_mod_cast this
    refine h1.trans ?_
    calc ((N * (N + 1) / 2 : ℕ) : ℝ) + ∑ j ∈ range N, ∑ k ∈ range (N - j), _
        ≤ (N : ℝ) ^ 2 + ∑ _j ∈ range N, ((N : ℝ) + c * (82 * 2 ^ 91 * (N : ℝ))) :=
          add_le_add htri (sum_le_sum hcol)
      _ = eSh := by rw [heSh]; simp; ring
  -- Integer-energy and true polynomials per parity
  let Pev : ℝ[X] := reflDoublePoly b_q a_q b_q N
    (fun i j ↦ ((dyadicReflEnergy N re_int im_int 0 i j : ℤ) : ℝ))
  let Pod : ℝ[X] := reflDoublePoly a_q a_q b_q N
    (fun i j ↦ ((dyadicReflEnergy N re_int im_int 1 i j : ℤ) : ℝ))
  let Tev : ℝ[X] := reflDoublePoly b_q a_q b_q N
    (fun i j ↦ S90 * exactReflEnergy N re_true im_true 0 i j)
  let Tod : ℝ[X] := reflDoublePoly a_q a_q b_q N
    (fun i j ↦ S90 * exactReflEnergy N re_true im_true 1 i j)
  -- Shard sums equal the integer-energy polynomials
  have hdpoly_congr : ∀ (qr : ℝ) (Δ₁ Δ₂ : ℕ → ℕ → ℝ),
      (∀ j < N, ∀ i < N - j, Δ₁ i j = Δ₂ i j) →
      reflDoublePoly qr a_q b_q N Δ₁ = reflDoublePoly qr a_q b_q N Δ₂ := by
    intro qr Δ₁ Δ₂ h
    unfold reflDoublePoly
    congr 1
    refine sum_congr rfl fun j hj ↦ ?_
    congr 1
    refine sum_congr rfl fun i hi ↦ ?_
    rw [h j (mem_range.1 hj) i (mem_range.1 hi)]
  have hev_sum : ∑ s ∈ S.filter (fun s ↦ odd s = false), Ps s = Pev := by
    have hrq : ∀ s ∈ S.filter (fun s ↦ odd s = false), Ps s = reflDoublePoly b_q a_q b_q N (Ecol s) := by
      intro s hs
      have hfs : odd s = false := (mem_filter.1 hs).2
      simp only [Ps, rq, hfs, Bool.false_eq_true, ↓reduceIte]
    rw [sum_congr rfl hrq, sum_reflDoublePoly]
    refine hdpoly_congr _ _ _ fun j hj i hi ↦ ?_
    simp only [Ecol]
    rw [← Int.cast_sum, hE_ev j i (by omega)]
  have hod_sum : ∑ s ∈ S.filter (fun s ↦ odd s = true), Ps s = Pod := by
    have hrq : ∀ s ∈ S.filter (fun s ↦ odd s = true), Ps s = reflDoublePoly a_q a_q b_q N (Ecol s) := by
      intro s hs
      have hfs : odd s = true := (mem_filter.1 hs).2
      simp only [Ps, rq, hfs, ↓reduceIte]
    rw [sum_congr rfl hrq, sum_reflDoublePoly]
    refine hdpoly_congr _ _ _ fun j hj i hi ↦ ?_
    simp only [Ecol]
    rw [← Int.cast_sum, hE_od j i (by omega)]
  -- Truth: `S90 * bivarKernel = (Tev - Tod).coeff`
  have hbk : ∀ k < N, S90 * bivarKernel (-reflPoly a_q) (reflPoly b_q) μ k =
      Tev.coeff k - Tod.coeff k := by
    intro k hk
    rw [bivarKernel_neg_reflPoly_eq_horner_poly μ hpar hk, coeff_sub]
    have hT : ∀ (qr : ℝ) (δ : ℕ) (hδ : δ < 2),
        reflDoublePoly qr a_q b_q N (fun i j ↦ S90 * exactReflEnergy N re_true im_true δ i j) =
          C S90 * (reflPoly qr * ∑ j ∈ range N,
            (∑ i ∈ range (N - j), C (μ (2 * i + δ, 2 * j + 1 - δ)) * (X * reflPoly a_q ^ 2) ^ i) *
              (X * reflPoly b_q ^ 2) ^ j) := by
      intro qr δ hδ
      unfold reflDoublePoly
      rw [mul_left_comm]
      refine congrArg (reflPoly qr * ·) ?_
      rw [mul_sum]
      refine sum_congr rfl fun j hj ↦ ?_
      have hin : (∑ i ∈ range (N - j),
            C (S90 * exactReflEnergy N re_true im_true δ i j) * (X * reflPoly a_q ^ 2) ^ i) =
          C S90 * ∑ i ∈ range (N - j),
            C (μ (2 * i + δ, 2 * j + 1 - δ)) * (X * reflPoly a_q ^ 2) ^ i := by
        rw [mul_sum]
        refine sum_congr rfl fun i hi ↦ ?_
        have hij : i + j < N := by have := mem_range.1 hj; have := mem_range.1 hi; omega
        rw [hμ_eq δ hδ i j hij, map_mul]
        ring
      rw [hin]
      ring
    have hTev := hT b_q 0 (by norm_num)
    have hTod := hT a_q 1 (by norm_num)
    simp only [Nat.add_zero, Nat.sub_zero, Nat.add_sub_cancel] at hTev hTod
    change S90 * ((reflPoly b_q * _).coeff k - (reflPoly a_q * _).coeff k) =
      (reflDoublePoly b_q a_q b_q N _).coeff k - (reflDoublePoly a_q a_q b_q N _).coeff k
    rw [hTev, hTod, coeff_C_mul, coeff_C_mul]
    ring
  -- Combine pointwise
  have hpt : ∀ k ∈ range N,
      |((∑ s ∈ S, out s k : ℤ) : ℝ) - S90 * bivarKernel (-reflPoly a_q) (reflPoly b_q) μ k| ≤
        (∑ s ∈ S, |((evalSlow R_DEN N a b (odd s) (cols s) k : ℤ) : ℝ) - (Ps s).coeff k|) +
          |(Pev - Tev).coeff k| + |(Pod - Tod).coeff k| := by
    intro k hk
    have hkN := mem_range.1 hk
    rw [hbk k hkN]
    have hout_sum : ((∑ s ∈ S, out s k : ℤ) : ℝ) =
        ∑ s ∈ S, (if odd s then (-1 : ℝ) else 1) *
          ((evalSlow R_DEN N a b (odd s) (cols s) k : ℤ) : ℝ) := by
      rw [Int.cast_sum]
      refine sum_congr rfl fun s hs ↦ ?_
      rw [hout s hs k hkN]
      split_ifs <;> push_cast <;> ring
    have hPs_sum : ∑ s ∈ S, (if odd s then (-1 : ℝ) else 1) * (Ps s).coeff k =
        Pev.coeff k - Pod.coeff k := by
      rw [← sum_filter_add_sum_filter_not S (fun s ↦ odd s = true)]
      have h1 : ∑ s ∈ S.filter (fun s ↦ odd s = true),
          (if odd s then (-1 : ℝ) else 1) * (Ps s).coeff k = -Pod.coeff k := by
        rw [← hod_sum, finsetSum_coeff, ← sum_neg_distrib]
        refine sum_congr rfl fun s hs ↦ ?_
        rw [(mem_filter.1 hs).2]; simp
      have h2 : ∑ s ∈ S.filter (fun s ↦ ¬ odd s = true),
          (if odd s then (-1 : ℝ) else 1) * (Ps s).coeff k = Pev.coeff k := by
        have hfilt : S.filter (fun s ↦ ¬ odd s = true) = S.filter (fun s ↦ odd s = false) := by
          ext s; simp
        rw [hfilt, ← hev_sum, finsetSum_coeff]
        refine sum_congr rfl fun s hs ↦ ?_
        rw [(mem_filter.1 hs).2]; simp
      rw [h1, h2]; ring
    have hdecomp : (∑ s ∈ S, (if odd s then (-1 : ℝ) else 1) *
          ((evalSlow R_DEN N a b (odd s) (cols s) k : ℤ) : ℝ)) - (Tev.coeff k - Tod.coeff k) =
        (∑ s ∈ S, (if odd s then (-1 : ℝ) else 1) *
          (((evalSlow R_DEN N a b (odd s) (cols s) k : ℤ) : ℝ) - (Ps s).coeff k)) +
          (Pev - Tev).coeff k - (Pod - Tod).coeff k := by
      rw [coeff_sub, coeff_sub]
      have : ∑ s ∈ S, (if odd s then (-1 : ℝ) else 1) *
            (((evalSlow R_DEN N a b (odd s) (cols s) k : ℤ) : ℝ) - (Ps s).coeff k) =
          (∑ s ∈ S, (if odd s then (-1 : ℝ) else 1) *
            ((evalSlow R_DEN N a b (odd s) (cols s) k : ℤ) : ℝ)) -
          ∑ s ∈ S, (if odd s then (-1 : ℝ) else 1) * (Ps s).coeff k := by
        rw [← sum_sub_distrib]; exact sum_congr rfl fun s _ ↦ by ring
      rw [this, hPs_sum]; ring
    rw [hout_sum, hdecomp]
    have habs_sgn : |∑ s ∈ S, (if odd s then (-1 : ℝ) else 1) *
          (((evalSlow R_DEN N a b (odd s) (cols s) k : ℤ) : ℝ) - (Ps s).coeff k)| ≤
        ∑ s ∈ S, |((evalSlow R_DEN N a b (odd s) (cols s) k : ℤ) : ℝ) - (Ps s).coeff k| := by
      refine (abs_sum_le_sum_abs _ _).trans (le_of_eq (sum_congr rfl fun s _ ↦ ?_))
      rw [abs_mul]; split_ifs <;> simp
    calc |(∑ s ∈ S, (if odd s then (-1 : ℝ) else 1) *
            (((evalSlow R_DEN N a b (odd s) (cols s) k : ℤ) : ℝ) - (Ps s).coeff k)) +
          (Pev - Tev).coeff k - (Pod - Tod).coeff k|
        ≤ |(∑ s ∈ S, (if odd s then (-1 : ℝ) else 1) *
            (((evalSlow R_DEN N a b (odd s) (cols s) k : ℤ) : ℝ) - (Ps s).coeff k)) +
          (Pev - Tev).coeff k| + |(Pod - Tod).coeff k| := abs_sub _ _
      _ ≤ _ := add_le_add ((abs_add_le _ _).trans (add_le_add habs_sgn le_rfl)) le_rfl
  -- Energy-difference ℓ¹ bounds
  have hdiff_ev : l1 (Pev - Tev) ≤ ∑ j ∈ range N, ∑ i ∈ range (N - j),
      |((dyadicReflEnergy N re_int im_int 0 i j : ℤ) : ℝ) - S90 * exactReflEnergy N re_true im_true 0 i j| := by
    simp only [Pev, Tev]
    rw [reflDoublePoly_sub]
    exact l1_reflDoublePoly_le hbq0 hbq1 haq0 haq1 hbq0 hbq1 N _
  have hdiff_od : l1 (Pod - Tod) ≤ ∑ j ∈ range N, ∑ i ∈ range (N - j),
      |((dyadicReflEnergy N re_int im_int 1 i j : ℤ) : ℝ) - S90 * exactReflEnergy N re_true im_true 1 i j| := by
    simp only [Pod, Tod]
    rw [reflDoublePoly_sub]
    exact l1_reflDoublePoly_le haq0 haq1 haq0 haq1 hbq0 hbq1 N _
  have hfloor := refl_energy_floor_l1_err_le hB58 hB_large hnorm hre_err him_err
  have habs_div : ∀ x y : ℝ, |x - S90 * y| / S90 = |x / S90 - y| := fun x y ↦ by
    rw [show x / S90 - y = (x - S90 * y) / S90 by field_simp, abs_div, abs_of_pos hS]
  have henergy : (∑ j ∈ range N, ∑ i ∈ range (N - j),
        |((dyadicReflEnergy N re_int im_int 0 i j : ℤ) : ℝ) -
          S90 * exactReflEnergy N re_true im_true 0 i j| +
      ∑ j ∈ range N, ∑ i ∈ range (N - j),
        |((dyadicReflEnergy N re_int im_int 1 i j : ℤ) : ℝ) -
          S90 * exactReflEnergy N re_true im_true 1 i j|) / S90 ≤
      3 * (((13 * L_ref : ℕ) : ℝ) / (B : ℝ)) + ((82 * N ^ 2 : ℕ) : ℝ) / ((2 : ℝ) ^ 90) := by
    refine le_trans (le_of_eq ?_) hfloor
    rw [sum_range_succ, sum_range_one, add_div, sum_div, sum_div]
    congr 1 <;> refine sum_congr rfl fun j _ ↦ ?_ <;> rw [sum_div] <;>
      exact sum_congr rfl fun i _ ↦ habs_div _ _
  -- Final assembly
  have hsum_k : ∑ k ∈ range N,
      |((∑ s ∈ S, out s k : ℤ) : ℝ) - S90 * bivarKernel (-reflPoly a_q) (reflPoly b_q) μ k| ≤
      (S.card : ℝ) * eSh +
        (∑ j ∈ range N, ∑ i ∈ range (N - j),
          |((dyadicReflEnergy N re_int im_int 0 i j : ℤ) : ℝ) -
            S90 * exactReflEnergy N re_true im_true 0 i j| +
        ∑ j ∈ range N, ∑ i ∈ range (N - j),
          |((dyadicReflEnergy N re_int im_int 1 i j : ℤ) : ℝ) -
            S90 * exactReflEnergy N re_true im_true 1 i j|) := by
    refine (sum_le_sum hpt).trans ?_
    rw [sum_add_distrib, sum_add_distrib, sum_comm]
    have hcard : ∑ s ∈ S, ∑ k ∈ range N,
        |((evalSlow R_DEN N a b (odd s) (cols s) k : ℤ) : ℝ) - (Ps s).coeff k| ≤
        (S.card : ℝ) * eSh := by
      calc _ ≤ ∑ _s ∈ S, eSh := sum_le_sum hshard
        _ = (S.card : ℝ) * eSh := by simp
    have h2 := (sum_abs_coeff_le_l1 (Pev - Tev) N).trans hdiff_ev
    have h3 := (sum_abs_coeff_le_l1 (Pod - Tod) N).trans hdiff_od
    linarith
  have hrew : ∑ k ∈ range N,
      |((∑ s ∈ S, out s k : ℤ) : ℝ) / ((2 : ℝ) ^ 90) -
        bivarKernel (-reflPoly a_q) (reflPoly b_q) μ k| =
      (∑ k ∈ range N,
        |((∑ s ∈ S, out s k : ℤ) : ℝ) - S90 * bivarKernel (-reflPoly a_q) (reflPoly b_q) μ k|) /
          S90 := by
    rw [sum_div]
    exact sum_congr rfl fun k _ ↦ (habs_div _ _).symm
  rw [hrew]
  calc (∑ k ∈ range N, _) / S90
      ≤ ((S.card : ℝ) * eSh + (∑ j ∈ range N, ∑ i ∈ range (N - j), _ +
          ∑ j ∈ range N, ∑ i ∈ range (N - j), _)) / S90 :=
        div_le_div_of_nonneg_right hsum_k hS.le
    _ = (S.card : ℝ) * eSh / S90 + (∑ j ∈ range N, ∑ i ∈ range (N - j),
          |((dyadicReflEnergy N re_int im_int 0 i j : ℤ) : ℝ) -
            S90 * exactReflEnergy N re_true im_true 0 i j| +
        ∑ j ∈ range N, ∑ i ∈ range (N - j),
          |((dyadicReflEnergy N re_int im_int 1 i j : ℤ) : ℝ) -
            S90 * exactReflEnergy N re_true im_true 1 i j|) / S90 := by rw [add_div]
    _ ≤ _ := add_le_add le_rfl henergy


/-! ### 6f. Energy identification of the packed reflected modes -/

/-- Floored energy of reflected mode `m` at fast index `i`, slow column `j`. -/
def reflModeTerm (re_int im_int : ℕ → ℕ → ℕ → ℤ) (m i j : ℕ) : ℤ :=
  if Int.natAbs ((m : ℤ) - 40) / 2 ≤ i ∧ Int.natAbs (41 - (m : ℤ)) / 2 ≤ j then
    (re_int m (i - Int.natAbs ((m : ℤ) - 40) / 2) (j - Int.natAbs (41 - (m : ℤ)) / 2) ^ 2 +
      im_int m (i - Int.natAbs ((m : ℤ) - 40) / 2) (j - Int.natAbs (41 - (m : ℤ)) / 2) ^ 2) /
      (2 ^ 26 : ℤ)
  else 0

lemma dyadicReflEnergy_eq_sum_term (N : ℕ) (re_int im_int : ℕ → ℕ → ℕ → ℤ) {δ i j : ℕ}
    (hδ : δ < 2) (hij : i + j < N) :
    dyadicReflEnergy N re_int im_int δ i j =
      ∑ m ∈ range 82,
        if Int.natAbs ((m : ℤ) - 40) % 2 = δ then reflModeTerm re_int im_int m i j else 0 := by
  unfold dyadicReflEnergy
  rw [ite_eq_left ⟨hδ, hij⟩]
  refine sum_congr rfl fun m _ ↦ ?_
  unfold reflModeTerm
  dsimp only
  split_ifs <;> first | rfl | (exfalso; tauto)

/-- Real part of the dyadic reflected mode `m` built from the kernel's lag and cell tables. -/
def reflModeRe (N : ℕ) (lagU1Map lagU2Map : ℕ → Array (Array Int))
    (modeCols : ℕ → Array (Array Int) × Array (Array Int)) (m u v : ℕ) : ℤ :=
  dyadicMode (2 ^ 58) N
    (fun i' p ↦ ((lagU1Map (Int.natAbs ((m : ℤ) - 40))).getD i' #[]).getD p 0)
    (fun p l ↦ ((modeCols m).1.getD l #[]).getD p 0)
    (fun j' l ↦ ((lagU2Map (Int.natAbs (41 - (m : ℤ)))).getD j' #[]).getD l 0) u v

/-- Imaginary part of the dyadic reflected mode `m`. -/
def reflModeIm (N : ℕ) (lagU1Map lagU2Map : ℕ → Array (Array Int))
    (modeCols : ℕ → Array (Array Int) × Array (Array Int)) (m u v : ℕ) : ℤ :=
  dyadicMode (2 ^ 58) N
    (fun i' p ↦ ((lagU1Map (Int.natAbs ((m : ℤ) - 40))).getD i' #[]).getD p 0)
    (fun p l ↦ ((modeCols m).2.getD l #[]).getD p 0)
    (fun j' l ↦ ((lagU2Map (Int.natAbs (41 - (m : ℤ)))).getD j' #[]).getD l 0) u v

private lemma list_map_toArray_getD {α β : Type*} (F : α → β) (l : List α) (dflt : β) (a0 : α)
    {pos : ℕ} (h : pos < l.length) :
    (l.map F).toArray.getD pos dflt = F (l.getD pos a0) := by
  simp [Array.getD, h, List.getD_eq_getElem?_getD]

private lemma sum_range_length_getD (g : ℕ → ℤ) (l : List ℕ) :
    ∑ pos ∈ range l.length, g (l.getD pos 0) = (l.map g).sum := by
  induction l with
  | nil => simp
  | cons x xs ih =>
    rw [List.length_cons, sum_range_succ']
    simp only [List.getD_cons_succ, List.getD_cons_zero, List.map_cons, List.sum_cons, ih]
    ring

lemma modeEnergyCol_reflModePacks {d N : ℕ} {mIdxs : List ℕ}
    {lagU1Map lagU2Map : ℕ → Array (Array Int)}
    {modeCols : ℕ → Array (Array Int) × Array (Array Int)}
    (hL : ∀ a i, ∀ p < 160, |((lagU1Map a).getD i #[]).getD p 0| ≤ b58Int)
    (hR : ∀ b v, ∀ l < 144, |((lagU2Map b).getD v #[]).getD l 0| ≤ b58Int)
    (hC1 : ∀ m ∈ mIdxs, ∀ l < 160, ∀ p < 160, |((modeCols m).1.getD l #[]).getD p 0| ≤ b58Int)
    (hC2 : ∀ m ∈ mIdxs, ∀ l < 160, ∀ p < 160, |((modeCols m).2.getD l #[]).getD p 0| ≤ b58Int)
    (hZ1 : ∀ m ∈ mIdxs, ∀ l, 144 ≤ l → l < 160 → ∀ p < 160, ((modeCols m).1.getD l #[]).getD p 0 = 0)
    (hZ2 : ∀ m ∈ mIdxs, ∀ l, 144 ≤ l → l < 160 → ∀ p < 160, ((modeCols m).2.getD l #[]).getD p 0 = 0)
    {pos : ℕ} (hpos : pos < mIdxs.length) {j : ℕ} (hj : j < N) {i : ℕ} (hi : i < N - j) :
    (((modeEnergyCol d 144 N (buildTreeMasks 128 d)
        ((reflModePacks d N mIdxs lagU1Map lagU2Map modeCols).getD pos (0, 0, #[], #[], #[]))
          j).getD i 0 : ℕ) : ℤ) =
      reflModeTerm (reflModeRe N lagU1Map lagU2Map modeCols)
        (reflModeIm N lagU1Map lagU2Map modeCols) (mIdxs.getD pos 0) i j := by
  have hm : mIdxs.getD pos 0 ∈ mIdxs := by
    rw [List.getD_eq_getElem?_getD, List.getElem?_eq_getElem hpos, Option.getD_some]
    exact List.getElem_mem hpos
  unfold reflModePacks
  dsimp only
  rw [list_map_toArray_getD _ _ _ 0 hpos]
  generalize mIdxs.getD pos 0 = m at hm ⊢
  rcases hmc : modeCols m with ⟨cRe, cIm⟩
  have hcRe : (modeCols m).1 = cRe := by rw [hmc]
  have hcIm : (modeCols m).2 = cIm := by rw [hmc]
  have hspec := (reflModeEnergyCol_spec d (by norm_num : 144 ≤ 160) N rfl
    (Int.ofNat m - 40).natAbs (1 - (Int.ofNat m - 40)).natAbs
    (lagU1Map (Int.ofNat m - 40).natAbs) cRe cIm (lagU2Map (1 - (Int.ofNat m - 40)).natAbs)
    (hL _) (fun l hl p hp ↦ hcRe ▸ hC1 m hm l hl p hp) (fun l hl p hp ↦ hcIm ▸ hC2 m hm l hl p hp)
    (fun l h1 h2 p hp ↦ hcRe ▸ hZ1 m hm l h1 h2 p hp)
    (fun l h1 h2 p hp ↦ hcIm ▸ hZ2 m hm l h1 h2 p hp) (hR _) rfl rfl rfl rfl rfl hj).2 i hi
  change (((reflModeEnergyCol d 144 N (buildTreeMasks 128 d) _ _ _ _ _ j).getD i 0 : ℕ) : ℤ) = _
  rw [hspec]
  have hb : (1 - (Int.ofNat m - 40)) = 41 - (m : ℤ) := by rw [Int.ofNat_eq_natCast]; ring
  unfold reflModeTerm reflModeRe reflModeIm
  rw [hb, hcRe, hcIm]
  simp only [Int.ofNat_eq_natCast]

lemma fastShardEnergy_reflModePacks {d N : ℕ} {mIdxs : List ℕ}
    {lagU1Map lagU2Map : ℕ → Array (Array Int)}
    {modeCols : ℕ → Array (Array Int) × Array (Array Int)}
    (hL : ∀ a i, ∀ p < 160, |((lagU1Map a).getD i #[]).getD p 0| ≤ b58Int)
    (hR : ∀ b v, ∀ l < 144, |((lagU2Map b).getD v #[]).getD l 0| ≤ b58Int)
    (hC1 : ∀ m ∈ mIdxs, ∀ l < 160, ∀ p < 160, |((modeCols m).1.getD l #[]).getD p 0| ≤ b58Int)
    (hC2 : ∀ m ∈ mIdxs, ∀ l < 160, ∀ p < 160, |((modeCols m).2.getD l #[]).getD p 0| ≤ b58Int)
    (hZ1 : ∀ m ∈ mIdxs, ∀ l, 144 ≤ l → l < 160 → ∀ p < 160, ((modeCols m).1.getD l #[]).getD p 0 = 0)
    (hZ2 : ∀ m ∈ mIdxs, ∀ l, 144 ≤ l → l < 160 → ∀ p < 160, ((modeCols m).2.getD l #[]).getD p 0 = 0)
    {j i : ℕ} (hij : i + j < N) :
    ((fastShardEnergy d 144 N (buildTreeMasks 128 d)
        (reflModePacks d N mIdxs lagU1Map lagU2Map modeCols) j i : ℕ) : ℤ) =
      (mIdxs.map fun m ↦ reflModeTerm (reflModeRe N lagU1Map lagU2Map modeCols)
        (reflModeIm N lagU1Map lagU2Map modeCols) m i j).sum := by
  have hj : j < N := by omega
  have hi : i < N - j := by omega
  have hsz : (reflModePacks d N mIdxs lagU1Map lagU2Map modeCols).size = mIdxs.length := by
    unfold reflModePacks; simp
  unfold fastShardEnergy
  rw [ite_eq_left hi, Nat.cast_sum, hsz, ← sum_range_length_getD]
  refine sum_congr rfl fun pos hpos ↦ ?_
  exact modeEnergyCol_reflModePacks hL hR hC1 hC2 hZ1 hZ2 (mem_range.1 hpos) hj hi

end

end Grothe.Upper.Weighted

