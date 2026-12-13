/-
Copyright (c) 2026 Grothendieck Formalization Project. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import Grothe.Upper.Weighted.WeightedBound

/-!
# Fast Integer-Cleared Budget Lemmas for `Cert.Final`

Clears rational denominators and large exponents (`17600`, `18002`, `3841`) into pure `ℤ`
inequalities so `weighted_budgets_ok` evaluates in milliseconds via GMP integer arithmetic without
rational `Nat.gcd` normalization.
-/

namespace Grothe.Upper.Weighted

open Finset
open Grothe.Upper.Kernel.Cell

section FastBudget

lemma list_abs_sum_le_one_of_int {arr : Array Int}
    (h : sumInt arr.size (fun j ↦ |arr.getD j 0|) ≤ (10 : ℤ) ^ 15) :
    ((arr.toList.map fun (z : Int) ↦ (z : ℚ) / ((10 : ℚ) ^ 15)).map fun q ↦ |q|).sum ≤ 1 := by
  have hsum : ((arr.toList.map fun (z : Int) ↦ (z : ℚ) / ((10 : ℚ) ^ 15)).map fun q ↦ |q|).sum =
      ((sumInt arr.size fun j ↦ |arr.getD j 0| : ℤ) : ℚ) / (10 : ℚ) ^ 15 := by
    rw [sumInt_eq_finset_sum, List.map_map]
    have hL : arr.toList.map ((fun (q : ℚ) ↦ |q|) ∘ fun (z : ℤ) ↦ (z : ℚ) / (10 : ℚ) ^ 15) =
        (List.range arr.size).map fun j ↦ |(arr.getD j 0 : ℚ)| / (10 : ℚ) ^ 15 := by
      refine List.ext_getElem (by simp) fun j hj1 hj2 ↦ ?_
      simp only [List.getElem_map, Function.comp_apply, List.getElem_range, Array.getElem_toList,
        abs_div, abs_of_pos (by positivity : (0 : ℚ) < 10 ^ 15), Array.getD_eq_getD_getElem?,
        Array.getElem?_eq_getElem (by simpa using hj1), Option.getD_some]
    have hrange : ∀ (n : ℕ) (g : ℕ → ℚ), ((List.range n).map g).sum = ∑ j ∈ range n, g j := by
      intro n g
      induction n with
      | zero => simp
      | succ n ih =>
        rw [List.range_succ, List.map_append, List.sum_append, ih, sum_range_succ]
        simp
    rw [hL, hrange]
    push_cast
    rw [Finset.sum_div]
  rw [hsum, div_le_one (by positivity)]
  exact_mod_cast h

lemma beta_p_of_int {pInts : Array Int} {bNum bDen : ℤ} (hbD : 0 < bDen)
    (h : 2 * 1920 * sumInt pInts.size
      (fun j ↦ |pInts.getD j 0 - if j = 0 then 10 ^ 15 else 0|) * bDen ≤ bNum * (10 : ℤ) ^ 15) :
    2 * 1920 * (((∑ j ∈ range pInts.size,
      |pInts.getD j 0 - if j = 0 then 10 ^ 15 else 0| : ℤ)) : ℚ) / 10 ^ 15 ≤
        (bNum : ℚ) / bDen := by
  rw [← sumInt_eq_finset_sum, div_le_div_iff₀ (by positivity) (by exact_mod_cast hbD)]
  exact_mod_cast h

lemma beta_q_of_int {qInts : Array Int} {bNum bDen : ℤ} (hbD : 0 < bDen)
    (h : 2 * 1920 * sumInt (qInts.size - 1)
      (fun j ↦ |qInts.getD (j + 1) 0 + if j = 0 then 10 ^ 15 else 0|) * bDen ≤
        3 * bNum * (10 : ℤ) ^ 15) :
    2 * 1920 * ((((∑ j ∈ range (qInts.size - 1),
      |qInts.getD (j + 1) 0 + if j = 0 then 10 ^ 15 else 0| : ℤ)) : ℚ) / 10 ^ 15 / 3) ≤
        (bNum : ℚ) / bDen := by
  rw [← sumInt_eq_finset_sum, div_div, mul_div_assoc',
    div_le_div_iff₀ (by positivity) (by exact_mod_cast hbD)]
  have h' : 2 * 1920 * sumInt (qInts.size - 1)
      (fun j ↦ |qInts.getD (j + 1) 0 + if j = 0 then 10 ^ 15 else 0|) * bDen ≤
        bNum * ((10 : ℤ) ^ 15 * 3) := by linarith
  exact_mod_cast h'

/-- Integer lower bound numerator for `quarticPhaseSumQ` at denominator `16 ^ 375 * 10 ^ 40`. -/
def quarticPhaseLoInt : ℤ :=
  sumInt 376 fun k ↦
    ((Nat.choose (2 * k) k : ℤ) ^ 2) * (16 : ℤ) ^ (375 - k) * ((10 : ℤ) ^ 40 / ((k : ℤ) + 1))

set_option exponentiation.threshold 1024 in
lemma phase_sum_of_int {eNum eDen : ℤ} (heD : 0 < eDen)
    (h : (4 * (10 : ℤ) ^ 20 * (16 : ℤ) ^ 375 * (10 : ℤ) ^ 40 -
      314159265358979323846 * quarticPhaseLoInt) * eDen ≤
        eNum * (4 * (10 : ℤ) ^ 20 * (16 : ℤ) ^ 375 * (10 : ℤ) ^ 40)) :
    1 - piLoQ / 4 * quarticPhaseSumQ ≤ (eNum : ℚ) / eDen := by
  have h16 : (0 : ℚ) < (16 : ℚ) ^ 375 := pow_pos (by norm_num) 375
  have hlo : (quarticPhaseLoInt : ℚ) / ((16 : ℚ) ^ 375 * (10 : ℚ) ^ 40) ≤ quarticPhaseSumQ := by
    unfold quarticPhaseLoInt quarticPhaseSumQ
    rw [sumInt_eq_finset_sum]
    push_cast
    rw [Finset.sum_div]
    refine Finset.sum_le_sum fun k hk ↦ ?_
    have hk375 : k ≤ 375 := by have := Finset.mem_range.1 hk; omega
    have hkpos : (0 : ℤ) < (k : ℤ) + 1 := by omega
    have hfl : ((((10 : ℤ) ^ 40 / ((k : ℤ) + 1) : ℤ)) : ℚ) * ((k : ℚ) + 1) ≤ (10 : ℚ) ^ 40 := by
      have := Int.ediv_mul_le ((10 : ℤ) ^ 40) (ne_of_gt hkpos)
      exact_mod_cast this
    have hp16 : (16 : ℚ) ^ (375 - k) * (16 : ℚ) ^ k = (16 : ℚ) ^ 375 := by
      rw [← pow_add, Nat.sub_add_cancel hk375]
    have hD1 : (0 : ℚ) < (16 : ℚ) ^ 375 * (10 : ℚ) ^ 40 := mul_pos h16 (by norm_num)
    have hD2 : (0 : ℚ) < (16 : ℚ) ^ k * ((k : ℚ) + 1) :=
      mul_pos (pow_pos (by norm_num) k) (by positivity)
    rw [div_le_div_iff₀ hD1 hD2]
    have hfl' := mul_le_mul_of_nonneg_left hfl
      (mul_nonneg (sq_nonneg _) h16.le : (0 : ℚ) ≤ (Nat.choose (2 * k) k : ℚ) ^ 2 * 16 ^ 375)
    calc ((Nat.choose (2 * k) k : ℚ) ^ 2 * 16 ^ (375 - k) *
          ((((10 : ℤ) ^ 40 / ((k : ℤ) + 1) : ℤ)) : ℚ)) * (16 ^ k * ((k : ℚ) + 1))
        = ((Nat.choose (2 * k) k : ℚ) ^ 2 * (16 ^ (375 - k) * 16 ^ k)) *
            (((((10 : ℤ) ^ 40 / ((k : ℤ) + 1) : ℤ)) : ℚ) * ((k : ℚ) + 1)) := by ring
      _ = ((Nat.choose (2 * k) k : ℚ) ^ 2 * 16 ^ 375) *
            (((((10 : ℤ) ^ 40 / ((k : ℤ) + 1) : ℤ)) : ℚ) * ((k : ℚ) + 1)) := by rw [hp16]
      _ ≤ ((Nat.choose (2 * k) k : ℚ) ^ 2 * 16 ^ 375) * (10 : ℚ) ^ 40 := hfl'
      _ = (Nat.choose (2 * k) k : ℚ) ^ 2 * (16 ^ 375 * 10 ^ 40) := by ring
  have hpi0 : (0 : ℚ) ≤ piLoQ / 4 := by unfold piLoQ; positivity
  refine (sub_le_sub_left (mul_le_mul_of_nonneg_left hlo hpi0) 1).trans ?_
  unfold piLoQ
  have hD : (0 : ℚ) < 4 * 10 ^ 20 * 16 ^ 375 * 10 ^ 40 :=
    mul_pos (mul_pos (by norm_num) h16) (by norm_num)
  have hD0 : (16 : ℚ) ^ 375 ≠ 0 := h16.ne'
  rw [show (1 : ℚ) - 314159265358979323846 / 10 ^ 20 / 4 *
        ((quarticPhaseLoInt : ℚ) / (16 ^ 375 * 10 ^ 40)) =
      (4 * 10 ^ 20 * 16 ^ 375 * 10 ^ 40 - 314159265358979323846 * (quarticPhaseLoInt : ℚ)) /
        (4 * 10 ^ 20 * 16 ^ 375 * 10 ^ 40) by field_simp,
    div_le_div_iff₀ hD (by exact_mod_cast heD)]
  exact_mod_cast h

set_option exponentiation.threshold 1024 in
lemma quartic_eres_of_int {corrLo credit eNum eDen : ℤ} (heD : 0 < eDen)
    (h : (2 * ((2 : ℤ) ^ 204 - corrLo) * (2 : ℤ) ^ 204 - credit) * eDen ≤
      eNum * (2 : ℤ) ^ 408) :
    2 * (1 - (corrLo : ℚ) / 2 ^ 204) - (credit : ℚ) / 2 ^ 408 ≤ (eNum : ℚ) / eDen := by
  have h408 : (0 : ℚ) < (2 : ℚ) ^ 408 := pow_pos (by norm_num) 408
  rw [show (2 : ℚ) * (1 - (corrLo : ℚ) / 2 ^ 204) - (credit : ℚ) / 2 ^ 408 =
      ((2 * (2 ^ 204 - (corrLo : ℚ)) * 2 ^ 204 - (credit : ℚ))) / (2 : ℚ) ^ 408 by
      field_simp,
    div_le_div_iff₀ h408 (by exact_mod_cast heD)]
  exact_mod_cast h

lemma quartic_cpoly_of_int {corrLo cNum cDen : ℤ} (hcD : 0 < cDen)
    (h : 625 * ((2 : ℤ) ^ 204 + 2 * ((2 : ℤ) ^ 204 - corrLo)) * cDen ^ 2 ≤
      441 * cNum ^ 2 * (2 : ℤ) ^ 204) :
    ((21 / 25 : ℚ)⁻¹ * (21 / 25 : ℚ)⁻¹) * (1 + 2 * (1 - (corrLo : ℚ) / 2 ^ 204)) ≤
      ((cNum : ℚ) / cDen) ^ 2 := by
  have hD : (0 : ℚ) < 441 * (2 : ℚ) ^ 204 := mul_pos (by norm_num) (pow_pos (by norm_num) 204)
  rw [div_pow, show ((21 / 25 : ℚ)⁻¹ * (21 / 25 : ℚ)⁻¹) * (1 + 2 * (1 - (corrLo : ℚ) / 2 ^ 204)) =
      (625 * (2 ^ 204 + 2 * (2 ^ 204 - (corrLo : ℚ)))) / (441 * (2 : ℚ) ^ 204) by
      field_simp; ring,
    div_le_div_iff₀ hD (pow_pos (by exact_mod_cast hcD) 2)]
  have hq : ((625 * ((2 : ℤ) ^ 204 + 2 * ((2 : ℤ) ^ 204 - corrLo)) * cDen ^ 2 : ℤ) : ℚ) ≤
      ((441 * cNum ^ 2 * (2 : ℤ) ^ 204 : ℤ) : ℚ) := by exact_mod_cast h
  push_cast at hq
  refine le_of_le_of_eq (le_of_eq_of_le ?_ hq) ?_ <;> ring

lemma weighted_poly_mass_of_int {arr : Array Int} (_hsz : 0 < arr.size) {bNum bDen : ℤ}
    (hbD : 0 < bDen)
    (h : 51 * sumInt arr.size
        (fun j ↦ |arr.getD j 0| * (2601 : ℤ) ^ j * (2500 : ℤ) ^ (arr.size - 1 - j)) * bDen ≤
      50 * bNum * (10 : ℤ) ^ 15 * (2500 : ℤ) ^ (arr.size - 1)) :
    let l := arr.toList.map fun (z : Int) ↦ (z : ℚ) / ((10 : ℚ) ^ 15)
    51 / 50 * ∑ j ∈ range l.length, |l.getD j 0| * ((51 / 50 : ℚ) ^ 2) ^ j ≤
      (bNum : ℚ) / bDen := by
  intro l
  have hlen : l.length = arr.size := by simp [l]
  rw [hlen]
  have hsum : ∑ j ∈ range arr.size, |l.getD j 0| * ((51 / 50 : ℚ) ^ 2) ^ j =
      ((sumInt arr.size fun j ↦
        |arr.getD j 0| * (2601 : ℤ) ^ j * (2500 : ℤ) ^ (arr.size - 1 - j) : ℤ) : ℚ) /
        ((10 : ℚ) ^ 15 * (2500 : ℚ) ^ (arr.size - 1)) := by
    rw [sumInt_eq_finset_sum]
    push_cast
    rw [Finset.sum_div]
    refine Finset.sum_congr rfl fun j hj ↦ ?_
    have hj1 : j ≤ arr.size - 1 := by have := Finset.mem_range.1 hj; omega
    have hget : l.getD j 0 = (arr.getD j 0 : ℚ) / (10 : ℚ) ^ 15 := by
      simp only [l, List.getD_eq_getElem?_getD, List.getElem?_map, Array.getElem?_toList,
        Array.getD_eq_getD_getElem?]
      cases arr[j]? <;> simp
    have hp : (2500 : ℚ) ^ (arr.size - 1) = (2500 : ℚ) ^ (arr.size - 1 - j) * (2500 : ℚ) ^ j := by
      rw [← pow_add, Nat.sub_add_cancel hj1]
    rw [hget, abs_div, abs_of_pos (by positivity : (0 : ℚ) < 10 ^ 15),
      show ((51 / 50 : ℚ) ^ 2) ^ j = (2601 : ℚ) ^ j / (2500 : ℚ) ^ j by norm_num [div_pow], hp]
    field_simp
  have hD : (0 : ℚ) < 50 * (10 : ℚ) ^ 15 * (2500 : ℚ) ^ (arr.size - 1) :=
    mul_pos (by norm_num) (pow_pos (by norm_num) _)
  rw [hsum, show (51 / 50 : ℚ) * (((sumInt arr.size fun j ↦
        |arr.getD j 0| * (2601 : ℤ) ^ j * (2500 : ℤ) ^ (arr.size - 1 - j) : ℤ) : ℚ) /
        ((10 : ℚ) ^ 15 * (2500 : ℚ) ^ (arr.size - 1))) =
      (51 * ((sumInt arr.size fun j ↦
        |arr.getD j 0| * (2601 : ℤ) ^ j * (2500 : ℤ) ^ (arr.size - 1 - j) : ℤ) : ℚ)) /
        (50 * (10 : ℚ) ^ 15 * (2500 : ℚ) ^ (arr.size - 1)) by ring,
    div_le_div_iff₀ hD (by exact_mod_cast hbD)]
  have hq : ((51 * sumInt arr.size
      (fun j ↦ |arr.getD j 0| * (2601 : ℤ) ^ j * (2500 : ℤ) ^ (arr.size - 1 - j)) * bDen : ℤ) :
        ℚ) ≤ ((50 * bNum * (10 : ℤ) ^ 15 * (2500 : ℤ) ^ (arr.size - 1) : ℤ) : ℚ) := by
    exact_mod_cast h
  push_cast at hq
  refine le_of_le_of_eq (le_of_eq_of_le ?_ hq) ?_ <;> ring

lemma hardy_cmp_of_int {cNum cDen p q tNum tDen : ℤ} {m : ℕ}
    (hcD : 0 < cDen) (htD : 0 < tDen) (hp : 0 < p) (hm : 4 ≤ m)
    (h : cNum * tDen ^ 2 * q ^ m ≤ tNum ^ 2 * cDen * (p ^ 4 - q ^ 4) * p ^ (m - 4)) :
    ((cNum : ℚ) / cDen) * ((p : ℚ) / q)⁻¹ ^ m ≤
      ((tNum : ℚ) / tDen) ^ 2 * (1 - ((p : ℚ) / q)⁻¹ ^ 4) := by
  have hpQ : (0 : ℚ) < p := by exact_mod_cast hp
  have hpm : (p : ℚ) ^ m = (p : ℚ) ^ 4 * (p : ℚ) ^ (m - 4) := by
    rw [← pow_add, Nat.add_sub_of_le hm]
  rw [inv_div, div_pow, div_pow, div_pow,
    show ((cNum : ℚ) / cDen) * ((q : ℚ) ^ m / (p : ℚ) ^ m) =
      ((cNum : ℚ) * (q : ℚ) ^ m) / ((cDen : ℚ) * (p : ℚ) ^ m) by ring,
    show ((tNum : ℚ) ^ 2 / (tDen : ℚ) ^ 2) * (1 - (q : ℚ) ^ 4 / (p : ℚ) ^ 4) =
      ((tNum : ℚ) ^ 2 * ((p : ℚ) ^ 4 - (q : ℚ) ^ 4)) / ((tDen : ℚ) ^ 2 * (p : ℚ) ^ 4) by
      field_simp,
    div_le_div_iff₀ (mul_pos (by exact_mod_cast hcD) (pow_pos hpQ m))
      (mul_pos (pow_pos (by exact_mod_cast htD) 2) (pow_pos hpQ 4)), hpm]
  have hq0 : ((cNum * tDen ^ 2 * q ^ m : ℤ) : ℚ) ≤
      ((tNum ^ 2 * cDen * (p ^ 4 - q ^ 4) * p ^ (m - 4) : ℤ) : ℚ) := by exact_mod_cast h
  push_cast at hq0
  have hq := mul_le_mul_of_nonneg_right hq0 (pow_nonneg hpQ.le 4)
  refine le_of_le_of_eq (le_of_eq_of_le ?_ hq) ?_ <;> ring

lemma poly_cmp_of_int {cNum cDen bNum bDen tNum tDen : ℤ} {k m : ℕ}
    (hcD : 0 < cDen) (hbD : 0 < bDen) (htD : 0 < tDen)
    (h : (2 * cNum * cDen + cNum ^ 2) * bNum ^ k * (50 : ℤ) ^ m * tDen ≤
      tNum * cDen ^ 2 * bDen ^ k * (51 : ℤ) ^ m) :
    (2 * ((cNum : ℚ) / cDen) + ((cNum : ℚ) / cDen) ^ 2) * ((bNum : ℚ) / bDen) ^ k *
      (51 / 50 : ℚ)⁻¹ ^ m ≤ (tNum : ℚ) / tDen := by
  have hcQ : (0 : ℚ) < cDen := by exact_mod_cast hcD
  have hbQ : (0 : ℚ) < bDen := by exact_mod_cast hbD
  have htQ : (0 : ℚ) < tDen := by exact_mod_cast htD
  have hD : (0 : ℚ) < (cDen : ℚ) ^ 2 * (bDen : ℚ) ^ k * (51 : ℚ) ^ m :=
    mul_pos (mul_pos (pow_pos hcQ 2) (pow_pos hbQ k)) (pow_pos (by norm_num) m)
  rw [inv_div, div_pow, div_pow, div_pow,
    show (2 * ((cNum : ℚ) / cDen) + (cNum : ℚ) ^ 2 / (cDen : ℚ) ^ 2) *
          ((bNum : ℚ) ^ k / (bDen : ℚ) ^ k) * ((50 : ℚ) ^ m / (51 : ℚ) ^ m) =
        ((2 * (cNum : ℚ) * cDen + (cNum : ℚ) ^ 2) * (bNum : ℚ) ^ k * (50 : ℚ) ^ m) /
          ((cDen : ℚ) ^ 2 * (bDen : ℚ) ^ k * (51 : ℚ) ^ m) by
      field_simp,
    div_le_div_iff₀ hD htQ]
  have hq : (((2 * cNum * cDen + cNum ^ 2) * bNum ^ k * (50 : ℤ) ^ m * tDen : ℤ) : ℚ) ≤
      ((tNum * cDen ^ 2 * bDen ^ k * (51 : ℤ) ^ m : ℤ) : ℚ) := by exact_mod_cast h
  push_cast at hq
  refine le_of_le_of_eq (le_of_eq_of_le ?_ hq) ?_ <;> ring

lemma refl_eres_of_int {num rNum rDen : ℤ} {e : ℕ} (hrD : 0 < rDen)
    (h : num * rDen ≤ rNum * (2 : ℤ) ^ e) :
    (num : ℚ) / 2 ^ e ≤ (rNum : ℚ) / rDen := by
  rw [div_le_div_iff₀ (pow_pos (by norm_num) e) (by exact_mod_cast hrD)]
  exact_mod_cast h

lemma refl_rpoly_cmp_of_int {rNum rDen tNum tDen : ℤ} {n m : ℕ}
    (hrD : 0 < rDen) (htD : 0 < tDen) (hm : 4 ≤ m)
    (h : (rNum ^ 2 * (590057879 : ℤ) ^ (n * 2)) * tDen ^ 2 * (100 : ℤ) ^ m ≤
      tNum ^ 2 * (rDen ^ 2 * (500000000 : ℤ) ^ (n * 2)) *
        ((118 : ℤ) ^ 4 - (100 : ℤ) ^ 4) * (118 : ℤ) ^ (m - 4)) :
    (((rNum : ℚ) / rDen) * (19995 / 20000 * (118 / 100 : ℚ) +
        (1 - 19995 / 20000) * (118 / 100 : ℚ) ^ 3) ^ n) ^ 2 *
        (118 / 100 : ℚ)⁻¹ ^ m ≤
      ((tNum : ℚ) / tDen) ^ 2 * (1 - (118 / 100 : ℚ)⁻¹ ^ 4) := by
  have hg : (19995 / 20000 * (118 / 100 : ℚ) + (1 - 19995 / 20000) * (118 / 100 : ℚ) ^ 3) =
      (590057879 : ℚ) / 500000000 := by norm_num
  have hlhs : (((rNum : ℚ) / rDen) * ((590057879 : ℚ) / 500000000) ^ n) ^ 2 =
      ((rNum ^ 2 * (590057879 : ℤ) ^ (n * 2) : ℤ) : ℚ) /
        ((rDen ^ 2 * (500000000 : ℤ) ^ (n * 2) : ℤ) : ℚ) := by
    rw [mul_pow, ← pow_mul, div_pow, div_pow, div_mul_div_comm]
    push_cast
    rfl
  rw [hg, hlhs]
  exact hardy_cmp_of_int (mul_pos (pow_pos hrD 2) (pow_pos (by norm_num) (n * 2)))
    htD (by norm_num) hm h

/-- Pre-summed integer head array `w₀ qTot[n] + w₁ r0Tot[n] + w₂ r1Tot[n]` for `n < 4500`. -/
def weightedCombHeadInt (w0 w1 w2 : ℤ) (nums : ℕ → Array Int)
    (out0 out1 : Fin 14 → Array Int) : Array Int :=
  let qArr := Array.ofFn (n := 15) fun s ↦ nums s.val
  let r0Arr := Array.ofFn (n := 14) fun s ↦ out0 s
  let r1Arr := Array.ofFn (n := 14) fun s ↦ out1 s
  Array.ofFn (n := 4500) fun idx ↦
    let n := idx.val
    let qv : ℤ := if n < 1920 then sumInt 15 fun s ↦ (qArr.getD s #[]).getD n 0 else 0
    let r0v : ℤ := sumInt 14 fun s ↦ (r0Arr.getD s #[]).getD n 0
    let r1v : ℤ := sumInt 14 fun s ↦ (r1Arr.getD s #[]).getD n 0
    w0 * qv + w1 * r0v + w2 * r1v

lemma weightedCombHeadInt_spec (w0 w1 w2 wDen : ℤ) (hwD : 0 < wDen)
    (nums : ℕ → Array Int) (out0 out1 : Fin 14 → Array Int) {n : ℕ} (hn : n < 4500) :
    let wQ : Fin 3 → ℚ := ![(w0 : ℚ) / wDen, (w1 : ℚ) / wDen, (w2 : ℚ) / wDen]
    ∑ p, wQ p * weightedHatQ nums out0 out1 p n =
      (((weightedCombHeadInt w0 w1 w2 nums out0 out1).getD n 0 : ℤ) : ℚ) /
        ((wDen : ℚ) * (2 : ℚ) ^ 90) := by
  intro wQ
  have hget : (weightedCombHeadInt w0 w1 w2 nums out0 out1).getD n 0 =
      w0 * (if n < 1920 then ∑ s ∈ range 15, (nums s).getD n 0 else 0) +
      w1 * (∑ s : Fin 14, (out0 s).getD n 0) +
      w2 * (∑ s : Fin 14, (out1 s).getD n 0) := by
    unfold weightedCombHeadInt
    rw [Array.getD_eq_getD_getElem?, Array.getElem?_ofFn, dite_eq_left_of_eq_true (eq_true hn),
      Option.getD_some]
    dsimp only
    have hq : (sumInt 15 fun s ↦
        ((Array.ofFn (n := 15) fun s ↦ nums s.val).getD s #[]).getD n 0) =
        ∑ s ∈ range 15, (nums s).getD n 0 := by
      rw [sumInt_eq_finset_sum]
      refine Finset.sum_congr rfl fun s hs ↦ ?_
      have hs15 := Finset.mem_range.1 hs
      rw [Array.getD_eq_getD_getElem? (xs := Array.ofFn _), Array.getElem?_ofFn,
        dite_eq_left_of_eq_true (eq_true hs15), Option.getD_some]
    have hr0 : (sumInt 14 fun s ↦
        ((Array.ofFn (n := 14) fun s ↦ out0 s).getD s #[]).getD n 0) =
        ∑ s : Fin 14, (out0 s).getD n 0 := by
      rw [sumInt_eq_finset_sum, ← Fin.sum_univ_eq_sum_range]
      refine Finset.sum_congr rfl fun s _ ↦ ?_
      rw [Array.getD_eq_getD_getElem? (xs := Array.ofFn _), Array.getElem?_ofFn,
        dite_eq_left_of_eq_true (eq_true s.isLt), Option.getD_some]
    have hr1 : (sumInt 14 fun s ↦
        ((Array.ofFn (n := 14) fun s ↦ out1 s).getD s #[]).getD n 0) =
        ∑ s : Fin 14, (out1 s).getD n 0 := by
      rw [sumInt_eq_finset_sum, ← Fin.sum_univ_eq_sum_range]
      refine Finset.sum_congr rfl fun s _ ↦ ?_
      rw [Array.getD_eq_getD_getElem? (xs := Array.ofFn _), Array.getElem?_ofFn,
        dite_eq_left_of_eq_true (eq_true s.isLt), Option.getD_some]
    rw [hq, hr0, hr1]
  have hwD0 : (wDen : ℚ) ≠ 0 := by exact_mod_cast hwD.ne'
  rw [hget, Fin.sum_univ_three]
  simp only [wQ, weightedHatQ, hn, ↓reduceIte, Matrix.cons_val_zero, Matrix.cons_val_one,
    Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons]
  split_ifs <;> (push_cast; field_simp)
  ring

lemma lin_loss_of_int {w0 w1 w2 wDen linNum linDen lossNum lossDen : ℤ}
    (hwD : 0 < wDen) (hlinD : 0 < linDen) (hlossD : 0 < lossDen)
    {nums : ℕ → Array Int} {out0 out1 : Fin 14 → Array Int}
    (hlin : linNum * (wDen * (2 : ℤ) ^ 90) ≤
      (weightedCombHeadInt w0 w1 w2 nums out0 out1).getD 0 0 * linDen)
    (hloss : (sumInt 4499 fun i ↦
      |(weightedCombHeadInt w0 w1 w2 nums out0 out1).getD (i + 1) 0|) * lossDen ≤
        lossNum * (wDen * (2 : ℤ) ^ 90)) :
    let wQ : Fin 3 → ℚ := ![(w0 : ℚ) / wDen, (w1 : ℚ) / wDen, (w2 : ℚ) / wDen]
    (linNum : ℚ) / linDen ≤ ∑ p, wQ p * weightedHatQ nums out0 out1 p 0 ∧
      ∑ n ∈ Ico 1 4500, |∑ p, wQ p * weightedHatQ nums out0 out1 p n| ≤
        (lossNum : ℚ) / lossDen := by
  intro wQ
  have hD : (0 : ℚ) < (wDen : ℚ) * (2 : ℚ) ^ 90 :=
    mul_pos (by exact_mod_cast hwD) (pow_pos (by norm_num) 90)
  constructor
  · rw [weightedCombHeadInt_spec w0 w1 w2 wDen hwD nums out0 out1 (by norm_num),
      div_le_div_iff₀ (by exact_mod_cast hlinD) hD]
    exact_mod_cast hlin
  · have hsum : ∑ n ∈ Ico 1 4500, |∑ p, wQ p * weightedHatQ nums out0 out1 p n| =
        (((sumInt 4499 fun i ↦
          |(weightedCombHeadInt w0 w1 w2 nums out0 out1).getD (i + 1) 0|) : ℤ) : ℚ) /
          ((wDen : ℚ) * (2 : ℚ) ^ 90) := by
      rw [sumInt_eq_finset_sum, Finset.sum_Ico_eq_sum_range]
      push_cast
      rw [Finset.sum_div]
      refine Finset.sum_congr rfl fun i hi ↦ ?_
      have hi' : 1 + i < 4500 := by have := Finset.mem_range.1 hi; omega
      rw [weightedCombHeadInt_spec w0 w1 w2 wDen hwD nums out0 out1 hi', abs_div,
        abs_of_pos hD, add_comm 1 i]
    rw [hsum, div_le_div_iff₀ hD (by exact_mod_cast hlossD)]
    exact_mod_cast hloss

end FastBudget

end Grothe.Upper.Weighted
