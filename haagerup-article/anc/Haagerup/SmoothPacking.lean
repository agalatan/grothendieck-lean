/-
Copyright (c) 2026 Alin Galatan. Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alin Galatan
-/
import Haagerup.ModePacking
import Mathlib.Algebra.BigOperators.Group.Finset.Sigma

/-!
# Packed overlaps at the fine Laguerre scale

Each certified stripe is already a column in base 2^1408. Subtracting one packed
bias makes its signed coefficients the midpoints at scale 2^608, with no truncation.
The coefficient bound 2^25 and midpoint bound 2^676 give a bound of 2^1389 on the
64 × 64 double sum. We pack the second radial index so that an entire row of the
triangle can be checked using one product for each of the two components.
-/

set_option warningAsError true
set_option exponentiation.threshold 2048

namespace Haagerup.SmoothPacking
open HaagerupKernel.Cell Haagerup.PackedDot
open Haagerup.ModePacking (stats stats_eq)

abbrev Words := ℕ → ℕ → ℕ
abbrev Matrix := ℕ → ℕ → ℤ

private def ones : ℕ := ((1 <<< (1408 * 251)) - 1) / ((1 <<< 1408) - 1)

/-- Remove the midpoint bias from all 251 positions at once. -/
def word (w : ℕ) : ℤ := Int.sub (Int.ofNat w) (Int.ofNat (ones <<< 676))

/-- The order-`a` midpoint in cell `i` and degree `n`, at scale 2^608. -/
def mid (W : Words) (a n i : ℕ) : ℤ := Lag.mid (W a i) n

/-- All second degrees in the first contraction for cell `i`. -/
def right (W : Words) (C : Matrix) (b i : ℕ) : ℤ :=
  sumInt 64 fun j => word (W b j) * C i j

/-- One complete product row, with the half-radix bias for signed extraction. -/
def productRow (W : Words) (C : Matrix) (a b n₁ : ℕ) : ℕ :=
  let p := sumInt 64 fun i => right W C b i * mid W a n₁ i
  (p + Int.ofNat (ones <<< 1407)).toNat

/-- The exact signed double sum at one pair of degrees. -/
def dot (W : Words) (a b : ℕ) (C : Matrix) (n₁ n₂ : ℕ) : ℤ :=
  let p := productRow W C a b n₁
  Int.sub (Int.ofNat ((p >>> (1408 * n₂)) &&& (2 ^ 1408 - 1))) (Int.ofNat (2 ^ 1407))

private def absSum (row : ℕ → ℕ) (n : ℕ) : ℕ → ℕ
  | 0 => 0
  | i + 1 =>
    let x := Nat.land (Nat.shiftRight (row i) (Nat.mul 1408 n)) ((1 <<< 1408) - 1)
    let b := Nat.pow 2 676
    Nat.add (absSum row n i) (Nat.add (Nat.sub x b) (Nat.sub b x))

/-- Sum of midpoint magnitudes at a fixed degree. -/
def lagSum (W : Words) (a n : ℕ) : ℤ := Int.ofNat (absSum (W a) n 64)

/-- The only rounding of the product occurs after adding the two-sided error bound. -/
def component (W : Words) (a b : ℕ) (C : Matrix) (s : ℤ × ℤ) (n₁ n₂ : ℕ) : ℤ × ℤ :=
  let p := dot W a b C n₁ n₂
  let e := s.2 * (64 * lagSum W a n₁ + 64 * lagSum W b n₂) + s.1
  ivDivPosL (p - e, p + e) sh680

/-- Fine intervals for the real and imaginary parts of mode `m`. -/
def E (W : Words) (Cr Ci : ℕ → Matrix) (m n₁ n₂ : ℕ) : (ℤ × ℤ) × (ℤ × ℤ) :=
  let a := (m - 17) + (17 - m)
  let b := (m - 18) + (18 - m)
  (component W a b (Cr m) (stats (Cr m)) n₁ n₂, component W a b (Ci m) (stats (Ci m)) n₁ n₂)

private theorem sum_congr {n : ℕ} {f g : ℕ → ℤ} (h : ∀ i < n, f i = g i) :
    sumInt n f = sumInt n g := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [sumInt, sumInt, ih (fun i hi => h i (by omega)), h n (by omega)]

private theorem sum_eq (n : ℕ) (f : ℕ → ℤ) :
    sumInt n f = ∑ i ∈ Finset.range n, f i := by
  induction n with
  | zero => simp [sumInt]
  | succ n ih => rw [sumInt, ih, Finset.sum_range_succ]

private theorem pack_mod (w n : ℕ) :
    pack 1408 n (fun k => Lag.mid w k + (2 : ℤ) ^ 676) = (↑(w % 2 ^ (1408 * n)) : ℤ) := by
  rw [pack_eq_sum]
  induction n with
  | zero => simp
  | succ n ih =>
    have h := Nat.mod_add_div (w % (2 ^ (1408 * n) * 2 ^ 1408)) (2 ^ (1408 * n))
    rw [Nat.mod_mul_right_mod, Nat.mod_mul_right_div_self, Nat.mul_comm (2 ^ (1408 * n))] at h
    rw [Finset.sum_range_succ, ih, Nat.mul_succ, Nat.pow_add, ← h, Nat.cast_add, Nat.cast_mul,
      Nat.cast_pow, Nat.cast_ofNat, Lag.mid, sub_add_cancel, Nat.shiftLeft_eq, Nat.one_mul,
      Nat.and_two_pow_sub_one_eq_mod, Nat.shiftRight_eq_div_pow]
    rfl

set_option maxRecDepth 4096 in
private theorem input_bias :
    Int.ofNat (ones <<< 676) = pack 1408 251 (fun _ => (2 : ℤ) ^ 676) := by decide +kernel

set_option maxRecDepth 4096 in
private theorem output_bias :
    Int.ofNat (ones <<< 1407) = pack 1408 251 (fun _ => ↑(2 ^ 1407 : ℕ)) := by decide +kernel

/-- A certified word has no digits above degree 250. -/
theorem word_eq {a i w : ℕ} (hw : Lag.stripeOK a i w = true) :
    word w = pack 1408 251 (Lag.mid w) := by
  have hpow (n : ℕ) : w < 1 <<< n → w < 2 ^ n := by
    rw [Nat.shiftLeft_eq, Nat.one_mul]
    exact id
  have h := hpow _ (Lag.stripeOK_size hw)
  change (w : ℤ) - Int.ofNat (ones <<< 676) = _
  rw [sub_eq_iff_eq_add, input_bias, pack_add, pack_mod, Nat.mod_eq_of_lt h]

theorem lagSum_eq (W : Words) (a n : ℕ) :
    lagSum W a n = sumInt 64 fun i => Int.ofNat (mid W a n i).natAbs := by
  have h (k : ℕ) :
      (absSum (W a) n k : ℤ) = sumInt k fun i => Int.ofNat (mid W a n i).natAbs := by
    induction k with
    | zero => rfl
    | succ k ih =>
      rw [absSum, sumInt]
      change ((absSum (W a) n k + _ : ℕ) : ℤ) = _
      rw [Nat.cast_add, ih]
      congr 1
      apply congrArg Int.ofNat
      let x := (W a k >>> (1408 * n)) &&& ((1 <<< 1408) - 1)
      change ((x - 2 ^ 676) + (2 ^ 676 - x) : ℕ) = ((x : ℤ) - (2 : ℤ) ^ 676).natAbs
      omega
  exact h 64

private theorem getD_ofFn {α : Type} {n : ℕ} (f : Fin n → α) (i : ℕ) (d : α) (h : i < n) :
    (Array.ofFn f).getD i d = f ⟨i, h⟩ := by
  have he : i < (Array.ofFn f).size := by rw [Array.size_ofFn]; exact h
  simp only [Array.getD, he, ↓reduceDIte]
  exact Array.getElem_ofFn he

attribute [local irreducible] Array.ofFn sumInt maxAbsInt

variable {W : Words} (hw : ∀ a < 19, ∀ i < 64, Lag.stripeOK a i (W a i) = true)
include hw

theorem mid_bound {a n i : ℕ} (ha : a < 19) (hn : n ≤ 250) (hi : i < 64) :
    |mid W a n i| ≤ 2 ^ 676 := by
  have hc := Int.ofNat_le.mpr (Lag.stripeOK_spec ha hi hn (hw a ha i hi)).2.2
  rw [Int.natCast_pow, Nat.cast_ofNat, Int.natCast_natAbs] at hc
  exact hc

private theorem dot_bilinear (a : ℕ) {b : ℕ} (hb : b < 19) (C : Matrix) (n₁ n₂ : ℕ) :
    dot W a b C n₁ n₂ =
      bilinear 1408 251 64 64 (mid W b) (fun j i => C i j) (mid W a) n₂ n₁ := by
  have hp : (sumInt 64 fun i => right W C b i * mid W a n₁ i) =
      mulColumn 64 (mulColumn 64 (fun j => pack 1408 251 (fun n => mid W b n j)) C)
        (mid W a) n₁ := by
    refine sum_congr fun i _ => ?_
    apply congrArg (· * mid W a n₁ i)
    exact sum_congr fun j hj => by rw [word_eq (hw b hb j hj)]; rfl
  unfold dot productRow
  dsimp only
  rw [hp, output_bias]
  rfl

theorem dot_eq {a b n₁ n₂ : ℕ} (ha : a < 19) (hb : b < 19)
    (h₁ : n₁ ≤ 250) (h₂ : n₂ ≤ 250) (C : Matrix)
    (hC : ∀ i < 64, ∀ j < 64, |C i j| ≤ 2 ^ 25) :
    dot W a b C n₁ n₂ = sumInt 64 fun j =>
      (sumInt 64 fun i => mid W a n₁ i * C i j) * mid W b n₂ j := by
  rw [dot_bilinear hw a hb C n₁ n₂,
    bilinear_eq_of_bounds (bits := 1408) (rows := 251) (m := 64) (n := 64)
      (by decide) (mid W b) (fun j i => C i j) (mid W a) (i := n₂) (j := n₁) (by omega)
      (fun _ hr _ hi => mid_bound hw hb (by omega) hi)
      (fun j hj i hi => hC i hi j hj)
      (fun _ hi => mid_bound hw ha h₁ hi) (by decide +kernel)]
  simp only [matMul, sum_eq, Finset.sum_mul]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun j _ => Finset.sum_congr rfl fun i _ => ?_
  ring

private theorem row_value {a n i : ℕ} (ha : a < 19) (hn : n ≤ 250) (hi : i < 64) :
    (((Lag.mAndOk sh416).getD a #[]).getD n (false, #[], 0)).2.1.getD i 0 =
      mid W a n i := by
  rw [(Lag.mAndOk_spec ha hn (W a) (hw a ha)).1, Lag.checkedRow]
  dsimp only
  rw [getD_ofFn _ i 0 hi]
  rfl

private theorem row_sum {a n : ℕ} (ha : a < 19) (hn : n ≤ 250) :
    (((Lag.mAndOk sh416).getD a #[]).getD n (false, #[], 0)).2.2 = lagSum W a n := by
  rw [(Lag.mAndOk_spec ha hn (W a) (hw a ha)).1, Lag.checkedRow, lagSum_eq]
  dsimp only
  refine sum_congr fun i hi => ?_
  rw [getD_ofFn _ i 0 hi]
  rfl

-- One component of the original array calculation, before packing.
private def arrayComponent (arr : Array ℤ) (idxM a b nr n₁ n₂ : ℕ) : ℤ × ℤ :=
  let maRows := (Lag.mAndOk sh416).getD a #[]
  let mbRows := (Lag.mAndOk sh416).getD b #[]
  let g := Array.ofFn fun r : Fin (nr + 1) =>
    let ma := (maRows.getD r.val (false, #[], 0)).2.1
    Array.ofFn fun j : Fin 64 =>
      sumInt 64 fun i => ma.getD i 0 * getCoeff arr idxM (64 * i + j.val)
  let gr := g.getD n₁ #[]
  let mb := (mbRows.getD n₂ (false, #[], 0)).2.1
  let p := sumInt 64 fun j => gr.getD j 0 * mb.getD j 0
  let sa := (maRows.getD n₁ (false, #[], 0)).2.2
  let sb := (mbRows.getD n₂ (false, #[], 0)).2.2
  let e := maxAbsInt 4096 (fun c => getCoeff arr idxM c) * (64 * sa + 64 * sb) +
    sumInt 4096 (fun c => Int.ofNat (getCoeff arr idxM c).natAbs)
  ivDivPosL (p - e, p + e) sh680

private theorem component_eq {idxM a b nr n₁ n₂ : ℕ} (ha : a < 19) (hb : b < 19)
    (h₁ : n₁ ≤ 250) (h₂ : n₂ ≤ 250) (hr : n₁ ≤ nr)
    {arr : Array ℤ} {C : ℕ → ℕ → ℤ}
    (hC : ∀ i < 64, ∀ j < 64, C i j = getCoeff arr idxM (64 * i + j))
    (hbound : ∀ c < 4096, |getCoeff arr idxM c| ≤ 2 ^ 25) :
    arrayComponent arr idxM a b nr n₁ n₂ = component W a b C (stats C) n₁ n₂ := by
  have hc : ∀ i < 64, ∀ j < 64, |C i j| ≤ 2 ^ 25 := by
    intro i hi j hj
    rw [hC i hi j hj]
    exact hbound _ (by omega)
  let maRows := (Lag.mAndOk sh416).getD a #[]
  let mbRows := (Lag.mAndOk sh416).getD b #[]
  let g := Array.ofFn fun r : Fin (nr + 1) =>
    let ma := (maRows.getD r.val (false, #[], 0)).2.1
    Array.ofFn fun j : Fin 64 =>
      sumInt 64 fun i => ma.getD i 0 * getCoeff arr idxM (64 * i + j.val)
  have hp :
      (sumInt 64 fun j => (g.getD n₁ #[]).getD j 0 *
        (mbRows.getD n₂ (false, #[], 0)).2.1.getD j 0) = dot W a b C n₁ n₂ := by
    rw [dot_eq hw ha hb h₁ h₂ C hc]
    refine sum_congr fun j hj => ?_
    unfold g maRows mbRows
    rw [getD_ofFn _ n₁ #[] (by omega), getD_ofFn _ j 0 hj, row_value hw hb h₂ hj]
    dsimp only
    refine congrArg (· * mid W b n₂ j) (sum_congr fun i hi => ?_)
    rw [row_value hw ha h₁ hi, hC i hi j hj]
  unfold g maRows mbRows at hp
  unfold arrayComponent component
  dsimp only
  rw [hp, row_sum hw ha h₁, row_sum hw hb h₂, stats_eq hC]

/-- The two components agree exactly with a lookup in the original triangular table. -/
theorem modeOverlapsAt_get (cr ci : Array ℤ) {idxM : ℕ} (hM : idxM < 36)
    (Cr Ci : ℕ → ℕ → ℤ)
    (hCr : ∀ i < 64, ∀ j < 64, Cr i j = getCoeff cr idxM (64 * i + j))
    (hCi : ∀ i < 64, ∀ j < 64, Ci i j = getCoeff ci idxM (64 * i + j))
    (hr : ∀ c < 4096, |getCoeff cr idxM c| ≤ 2 ^ 25)
    (hi : ∀ c < 4096, |getCoeff ci idxM c| ≤ 2 ^ 25) :
    let m := (idxM : ℤ) - 17
    let k₀ := (m.natAbs + (1 - m).natAbs - 1) / 2
    ∀ n₁ ≤ 250 - k₀, ∀ n₂ ≤ 250 - k₀ - n₁,
      ((((modeOverlapsAt sh416 sh680 cr ci lagTable1024).2.getD idxM #[]).getD n₁ #[]).getD
        n₂ ((0, 0), (0, 0))) = (component W m.natAbs (1 - m).natAbs Cr (stats Cr) n₁ n₂,
          component W m.natAbs (1 - m).natAbs Ci (stats Ci) n₁ n₂) := by
  intro m k₀ n₁ h₁ n₂ h₂
  let a := m.natAbs
  let b := (1 - m).natAbs
  have ha : a < 19 := by omega
  have hb : b < 19 := by omega
  have h₁' : n₁ ≤ 250 := by omega
  have h₂' : n₂ ≤ 250 := by omega
  unfold modeOverlapsAt
  rw [getD_ofFn _ idxM #[] hM]
  dsimp only
  simp only [Int.ofNat_eq_natCast]
  rw [getD_ofFn _ n₁ #[] (show n₁ < 250 - k₀ + 1 by omega),
    getD_ofFn _ n₂ ((0, 0), (0, 0)) (show n₂ < 250 - k₀ + 1 - n₁ by omega)]
  exact Prod.ext (component_eq hw ha hb h₁' h₂' h₁ hCr hr)
    (component_eq hw ha hb h₁' h₂' h₁ hCi hi)

omit hw in
/-- The lookup contract for checking all of the fine overlap intervals. -/
theorem matches_of_stripes (W : Words)
    (hw : ∀ a < 19, ∀ i < 64, Lag.stripeOK a i (W a i) = true)
    (cr ci : Array ℤ) (Cr Ci : ℕ → Matrix)
    (hCr : ∀ m < 36, ∀ i < 64, ∀ j < 64, Cr m i j = getCoeff cr m (64 * i + j))
    (hCi : ∀ m < 36, ∀ i < 64, ∀ j < 64, Ci m i j = getCoeff ci m (64 * i + j))
    (hr : ∀ m < 36, ∀ c < 4096, |getCoeff cr m c| ≤ 2 ^ 25)
    (hi : ∀ m < 36, ∀ c < 4096, |getCoeff ci m c| ≤ 2 ^ 25) :
    ∀ (m : ℕ), m < 36 →
      let k₀ := (((m : ℤ) - 17).natAbs + (1 - ((m : ℤ) - 17)).natAbs - 1) / 2
      ∀ n₁ ≤ 250 - k₀, ∀ n₂ ≤ 250 - k₀ - n₁,
      ((((modeOverlapsAt sh416 sh680 cr ci lagTable1024).2.getD m #[]).getD n₁ #[]).getD
        n₂ ((0, 0), (0, 0))) = E W Cr Ci m n₁ n₂ := by
  intro m hm k₀ n₁ h₁ n₂ h₂
  have ha : ((m : ℤ) - 17).natAbs = (m - 17) + (17 - m) := by omega
  have hb : (1 - ((m : ℤ) - 17)).natAbs = (m - 18) + (18 - m) := by omega
  rw [modeOverlapsAt_get hw cr ci hm (Cr m) (Ci m) (hCr m hm) (hCi m hm)
    (hr m hm) (hi m hm) n₁ h₁ n₂ h₂, ha, hb]
  rfl

end Haagerup.SmoothPacking
