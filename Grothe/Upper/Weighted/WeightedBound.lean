import Grothe.Upper.Weighted.ShardChecks

set_option warningAsError true

/-!
# The weighted four-channel upper bound from its shard checks

`weighted_isBound_of_checks` combines the quartic channel (`QuarticChannel`) and the two
reflected channels (`ReflChannel`) through `multi_cutoff_l1_transfer`, given the `Bool` shard
checks of `ShardChecks` and the rational budget inequalities, as hypotheses over abstract data.
The generated certificate (`Grothe.Upper.Weighted.Cert`) discharges them.

Agent-ID: gemini-753f
-/

namespace Grothe.Upper.Weighted

open Finset Polynomial MeasureTheory
open Grothe.Upper Grothe.Upper.Data Grothe.Upper.Kernel Grothe.Upper.Kernel.WideCell
open Grothe.Upper.Optima
open Grothe.Upper.Kernel.CayleyCell
open Grothe.Upper.Weighted.LaguerreKernel Grothe.Upper.Weighted.FastTransformKernel

noncomputable section

/-- Cast a rational inequality to `ℝ`, pushing casts through arithmetic but not into sums. -/
macro "rat_cast_le " h:term : tactic =>
  `(tactic| (have hq := (Rat.cast_le (K := ℝ)).2 $h
             simp only [Rat.cast_mul, Rat.cast_sub, Rat.cast_add, Rat.cast_div, Rat.cast_pow,
               Rat.cast_intCast, Rat.cast_natCast, Rat.cast_ofNat, Rat.cast_one, Rat.cast_zero,
               Rat.cast_inv, Rat.cast_neg] at hq ⊢
             first | exact hq | linarith))

/-! ### Generic helpers -/

lemma floor_b58_err {num den : ℕ} (hd : 0 < den) (hle : num ≤ den) :
    |b58Int * (num : ℤ) / (den : ℤ)| ≤ b58Int ∧
    |(((b58Int * (num : ℤ) / (den : ℤ) : ℤ)) : ℝ) / ((2 : ℝ) ^ 58) - (num : ℝ) / (den : ℝ)| ≤
      1 / ((2 : ℝ) ^ 58) := by
  have hdZ : (0 : ℤ) < (den : ℤ) := by exact_mod_cast hd
  have hb : (0 : ℤ) ≤ b58Int := by unfold b58Int; positivity
  set z : ℤ := b58Int * (num : ℤ) with hz
  set q : ℤ := z / (den : ℤ) with hq
  have h1 : q * (den : ℤ) ≤ z := Int.ediv_mul_le z (ne_of_gt hdZ)
  have h2 : z < (q + 1) * (den : ℤ) := by
    have := Int.lt_ediv_add_one_mul_self z hdZ
    linarith
  have hz0 : 0 ≤ z := mul_nonneg hb (by positivity)
  have hzle : z ≤ b58Int * (den : ℤ) := mul_le_mul_of_nonneg_left (by exact_mod_cast hle) hb
  have hq0 : 0 ≤ q := Int.ediv_nonneg hz0 hdZ.le
  have hqle : q ≤ b58Int := by
    by_contra hcon
    push Not at hcon
    have : (b58Int + 1) * (den : ℤ) ≤ q * (den : ℤ) :=
      mul_le_mul_of_nonneg_right (by omega) hdZ.le
    nlinarith
  refine ⟨by rw [abs_of_nonneg hq0]; exact hqle, ?_⟩
  have hdR : (0 : ℝ) < (den : ℝ) := by exact_mod_cast hd
  have hb58 : ((b58Int : ℤ) : ℝ) = (2 : ℝ) ^ 58 := by unfold b58Int; push_cast; ring
  have h1R : (q : ℝ) * (den : ℝ) ≤ ((b58Int : ℤ) : ℝ) * (num : ℝ) := by
    have := (Int.cast_le (R := ℝ)).2 h1
    push_cast [hz] at this
    exact this
  have h2R : ((b58Int : ℤ) : ℝ) * (num : ℝ) < ((q : ℝ) + 1) * (den : ℝ) := by
    have := (Int.cast_lt (R := ℝ)).2 h2
    push_cast [hz] at this
    exact this
  rw [hb58] at h1R h2R
  have hP : (0 : ℝ) < (2 : ℝ) ^ 58 := by positivity
  rw [abs_le]
  constructor
  · rw [div_sub_div _ _ hP.ne' hdR.ne', le_div_iff₀ (by positivity)]
    nlinarith
  · rw [div_sub_div _ _ hP.ne' hdR.ne', div_le_iff₀ (by positivity)]
    nlinarith

lemma l1_le_sum_range_of_coeff (p : ℝ[X]) (m : ℕ) (h : ∀ j, m ≤ j → p.coeff j = 0) :
    l1 p ≤ ∑ j ∈ range m, |p.coeff j| := by
  unfold l1
  rw [Polynomial.sum_def]
  refine sum_le_sum_of_subset_of_nonneg (fun j hj ↦ ?_) (fun _ _ _ ↦ abs_nonneg _)
  rw [mem_range]
  by_contra hcon
  exact (mem_support_iff.1 hj) (h j (by omega))

lemma scaled_list_getD (arr : Array Int) (n : ℕ) :
    (((arr.toList.map fun (z : Int) ↦ (z : ℚ) / ((10 : ℚ) ^ 15)).getD n 0 : ℚ) : ℝ) =
      ((arr.getD n 0 : ℤ) : ℝ) / (10 : ℝ) ^ 15 := by
  rw [List.getD_eq_getElem?_getD, List.getElem?_map, Array.getElem?_toList,
    Array.getD_eq_getD_getElem?]
  cases arr[n]? <;> simp

lemma arr_getD_eq_zero_of_le {arr : Array Int} {n : ℕ} (h : arr.size ≤ n) : arr.getD n 0 = 0 := by
  rw [Array.getD_eq_getD_getElem?, Array.getElem?_eq_none h]
  rfl

/-- `1 + ΔP = ofListQ pl` for the quartic preprocessor. -/
lemma quartic_P_eq (pInts : Array Int) :
    (1 : ℝ[X]) + (arrToPoly pInts.size pInts - C ((10 : ℝ) ^ 15)) * C (((10 : ℝ) ^ 15)⁻¹) =
      ofListQ (pInts.toList.map fun (z : Int) ↦ (z : ℚ) / ((10 : ℚ) ^ 15)) := by
  ext n
  rw [coeff_ofListQ, scaled_list_getD, coeff_add, coeff_mul_C, coeff_sub, coeff_C,
    coeff_arrToPoly, coeff_one]
  by_cases hn : n < pInts.size
  · rw [ite_eq_left hn]
    split_ifs <;> field_simp <;> ring
  · rw [ite_eq_right hn, arr_getD_eq_zero_of_le (by omega)]
    split_ifs <;> simp_all

/-- `-X (1 + ΔQ) = ofListQ ql` for the quartic preprocessor (`qInts₀ = 0`). -/
lemma quartic_Q_eq (qInts : Array Int) (hq0 : qInts.getD 0 0 = 0) :
    -X * ((1 : ℝ[X]) + (-(∑ j ∈ range (qInts.size - 1),
        C ((qInts.getD (j + 1) 0 : ℤ) : ℝ) * X ^ j) - C ((10 : ℝ) ^ 15)) *
        C (((10 : ℝ) ^ 15)⁻¹)) =
      ofListQ (qInts.toList.map fun (z : Int) ↦ (z : ℚ) / ((10 : ℚ) ^ 15)) := by
  have hsum : ∀ n, (∑ j ∈ range (qInts.size - 1),
      C ((qInts.getD (j + 1) 0 : ℤ) : ℝ) * X ^ j).coeff n = ((qInts.getD (n + 1) 0 : ℤ) : ℝ) := by
    intro n
    rw [finsetSum_coeff]
    by_cases hn : n < qInts.size - 1
    · rw [sum_eq_single n]
      · simp
      · intro b _ hb; rw [coeff_C_mul, coeff_X_pow, ite_eq_right (Ne.symm hb), mul_zero]
      · intro h; exact absurd (mem_range.2 hn) h
    · rw [sum_eq_zero, arr_getD_eq_zero_of_le (by omega)]
      · simp
      · intro b hb
        rw [coeff_C_mul, coeff_X_pow, ite_eq_right (by intro h; subst h; exact hn (mem_range.1 hb)),
          mul_zero]
  ext n
  rw [coeff_ofListQ, scaled_list_getD]
  cases n with
  | zero =>
    rw [hq0]
    simp
  | succ n =>
    rw [neg_mul, coeff_neg, coeff_X_mul, coeff_add, coeff_mul_C, coeff_sub, coeff_neg, hsum,
      coeff_C, coeff_one]
    split_ifs <;> field_simp <;> ring

lemma l1w_ofListQ_le (l : List ℚ) {w : ℝ} (hw : 0 ≤ w) :
    l1w w (ofListQ l) ≤ (((∑ j ∈ range l.length, |l.getD j 0| * ((w : ℝ) ^ j)) : ℝ)) := by
  rw [l1w_def]
  calc ∑ k ∈ (ofListQ l).support, |(ofListQ l).coeff k| * w ^ k
      ≤ ∑ k ∈ range l.length, |(ofListQ l).coeff k| * w ^ k := by
        refine sum_le_sum_of_subset_of_nonneg (fun j hj ↦ ?_)
          (fun _ _ _ ↦ mul_nonneg (abs_nonneg _) (pow_nonneg hw _))
        rw [mem_range]
        by_contra hcon
        apply mem_support_iff.1 hj
        rw [coeff_ofListQ, List.getD_eq_getElem?_getD, List.getElem?_eq_none (by omega)]
        simp
    _ = _ := by
        refine sum_congr rfl fun j _ ↦ ?_
        rw [coeff_ofListQ, Rat.cast_abs]

lemma toLp_smoothMap_congr {ct st se ce ct' st' se' ce' : ℝ} (h1 : ct = ct') (h2 : st = st')
    (h3 : se = se') (h4 : ce = ce') (F : ℂ × ℂ → ℂ)
    (hA : MemLp (smoothMap ct st se ce F) 2 mu2) (hB : MemLp (smoothMap ct' st' se' ce' F) 2 mu2) :
    hA.toLp (smoothMap ct st se ce F) = hB.toLp (smoothMap ct' st' se' ce' F) := by
  subst h1 h2 h3 h4
  rfl

lemma nat_le_of_sq_add {a b c : ℕ} (h : a ^ 2 + b ^ 2 = c ^ 2) : a ≤ c := by
  have : a ^ 2 ≤ c ^ 2 := by omega
  exact (Nat.pow_le_pow_iff_left (by norm_num)).1 this

lemma real_pythag {a b c : ℕ} (h : a ^ 2 + b ^ 2 = c ^ 2) (hc : 0 < c) :
    ((a : ℝ) / c) ^ 2 + ((b : ℝ) / c) ^ 2 = 1 := by
  have hcR : (c : ℝ) ≠ 0 := by positivity
  have hR : (a : ℝ) ^ 2 + (b : ℝ) ^ 2 = (c : ℝ) ^ 2 := by exact_mod_cast h
  field_simp
  linarith

/-! ### Quartic channel -/

/-- Rational lower bound `3.14159265358979323846 < π`. -/
def piLoQ : ℚ := 314159265358979323846 / 10 ^ 20

/-- Partial phase sum `∑_{k < 376} C(2k,k)² / (16^k (k + 1))`. -/
def quarticPhaseSumQ : ℚ :=
  ∑ k ∈ range 376, ((Nat.choose (2 * k) k : ℚ) ^ 2) / (16 ^ k * ((k : ℚ) + 1))

/-- Quartic head error at perturbation budget `β`. -/
def quarticHeadErr (β : ℝ) : ℝ :=
  15 * 1920 / ((2 : ℝ) ^ 90) +
    (3 * (((6 * (555 * 160 + 2 * 160 + 555 + 161 * 555 + 1920) + 4 * 1920 +
      4 * (18 * 1921 ^ 2) + 4 * 1920 ^ 2 : ℕ) : ℝ) / ((2 ^ 58 : ℤ) : ℝ)) +
      4 * β ^ 14 / ((14 : ℕ).factorial : ℝ))

lemma phase_energy_le {E : ℚ} (h : 1 - piLoQ / 4 * quarticPhaseSumQ ≤ E) :
    1 - (Real.pi / 4) *
      ∑ k ∈ range 376, ((Nat.choose (2 * k) k : ℝ) ^ 2) / (16 ^ k * ((k : ℝ) + 1)) ≤ (E : ℝ) := by
  have hS : (∑ k ∈ range 376, ((Nat.choose (2 * k) k : ℝ) ^ 2) / (16 ^ k * ((k : ℝ) + 1))) =
      ((quarticPhaseSumQ : ℚ) : ℝ) := by
    unfold quarticPhaseSumQ
    push_cast
    rfl
  have hS0 : (0 : ℝ) ≤ ((quarticPhaseSumQ : ℚ) : ℝ) := by
    rw [← hS]
    exact sum_nonneg fun k _ ↦ by positivity
  have hpi : ((piLoQ : ℚ) : ℝ) < Real.pi := by
    have := Real.pi_gt_d20
    unfold piLoQ
    push_cast
    linarith
  have hE : (1 : ℝ) - ((piLoQ : ℚ) : ℝ) / 4 * ((quarticPhaseSumQ : ℚ) : ℝ) ≤ (E : ℝ) := by
    exact_mod_cast h
  rw [hS]
  nlinarith


lemma coeff_shift_sum (qInts : Array Int) (n : ℕ) :
    (∑ j ∈ range (qInts.size - 1), C ((qInts.getD (j + 1) 0 : ℤ) : ℝ) * X ^ j).coeff n =
      ((qInts.getD (n + 1) 0 : ℤ) : ℝ) := by
  rw [finsetSum_coeff]
  by_cases hn : n < qInts.size - 1
  · rw [sum_eq_single n]
    · simp
    · intro b _ hb; rw [coeff_C_mul, coeff_X_pow, ite_eq_right (Ne.symm hb), mul_zero]
    · intro h; exact absurd (mem_range.2 hn) h
  · rw [sum_eq_zero, arr_getD_eq_zero_of_le (by omega)]
    · simp
    · intro b hb
      rw [coeff_C_mul, coeff_X_pow, ite_eq_right (by intro h; subst h; exact hn (mem_range.1 hb)),
        mul_zero]

lemma l1_dP_le (pInts : Array Int) (hp : 0 < pInts.size) :
    l1 ((arrToPoly pInts.size pInts - C ((10 : ℝ) ^ 15)) * C (((10 : ℝ) ^ 15)⁻¹)) ≤
      (((∑ j ∈ range pInts.size, |pInts.getD j 0 - if j = 0 then 10 ^ 15 else 0| : ℤ)) : ℝ) /
        (10 : ℝ) ^ 15 := by
  have hc : ∀ j, ((arrToPoly pInts.size pInts - C ((10 : ℝ) ^ 15)) *
      C (((10 : ℝ) ^ 15)⁻¹)).coeff j =
      (((if j < pInts.size then pInts.getD j 0 else 0) - if j = 0 then 10 ^ 15 else 0 : ℤ) : ℝ) /
        (10 : ℝ) ^ 15 := by
    intro j
    rw [coeff_mul_C, coeff_sub, coeff_arrToPoly, coeff_C, div_eq_mul_inv]
    split_ifs <;> push_cast <;> ring
  refine (l1_le_sum_range_of_coeff _ pInts.size fun j hj ↦ ?_).trans (le_of_eq ?_)
  · rw [hc, ite_eq_right (by omega), ite_eq_right (by omega)]
    simp
  · push_cast
    rw [sum_div]
    refine sum_congr rfl fun j hj ↦ ?_
    rw [hc, ite_eq_left (mem_range.1 hj), abs_div, abs_of_pos (by positivity : (0 : ℝ) < 10 ^ 15)]
    push_cast
    rfl

lemma l1_dQ_le (qInts : Array Int) (hq : 1 < qInts.size) :
    l1 ((-(∑ j ∈ range (qInts.size - 1), C ((qInts.getD (j + 1) 0 : ℤ) : ℝ) * X ^ j) -
        C ((10 : ℝ) ^ 15)) * C (((10 : ℝ) ^ 15)⁻¹)) ≤
      (((∑ j ∈ range (qInts.size - 1),
        |qInts.getD (j + 1) 0 + if j = 0 then 10 ^ 15 else 0| : ℤ)) : ℝ) / (10 : ℝ) ^ 15 := by
  have hc : ∀ j, ((-(∑ j ∈ range (qInts.size - 1), C ((qInts.getD (j + 1) 0 : ℤ) : ℝ) * X ^ j) -
        C ((10 : ℝ) ^ 15)) * C (((10 : ℝ) ^ 15)⁻¹)).coeff j =
      -((qInts.getD (j + 1) 0 + if j = 0 then 10 ^ 15 else 0 : ℤ) : ℝ) / (10 : ℝ) ^ 15 := by
    intro j
    rw [coeff_mul_C, coeff_sub, coeff_neg, coeff_shift_sum, coeff_C, div_eq_mul_inv]
    split_ifs <;> push_cast <;> ring
  refine (l1_le_sum_range_of_coeff _ (qInts.size - 1) fun j hj ↦ ?_).trans (le_of_eq ?_)
  · rw [hc, arr_getD_eq_zero_of_le (by omega), ite_eq_right (by omega)]
    simp
  · push_cast
    rw [sum_div]
    refine sum_congr rfl fun j _ ↦ ?_
    rw [hc, neg_div, abs_neg, abs_div, abs_of_pos (by positivity : (0 : ℝ) < 10 ^ 15)]
    push_cast
    rfl


set_option exponentiation.threshold 1024 in
/-- **Quartic channel**: kernel, summability, domination, head error and Hardy tail from the
quartic shard checks and the rational budget inequalities. -/
theorem quartic_channel_full
    {sines pInts qInts : Array Int} {pl ql : List ℚ}
    (hpl : pl = pInts.toList.map fun (z : Int) ↦ (z : ℚ) / ((10 : ℚ) ^ 15))
    (hql : ql = qInts.toList.map fun (z : Int) ↦ (z : ℚ) / ((10 : ℚ) ^ 15))
    {cNum sNum hDen seNum ceNum eDen : ℕ}
    (hcs : cNum ^ 2 + sNum ^ 2 = hDen ^ 2) (hh : 0 < hDen)
    (hse : seNum ^ 2 + ceNum ^ 2 = eDen ^ 2) (he : 0 < eDen)
    {ctQ stQ seQ ceQ : ℚ} (hct : (ctQ : ℝ) = (cNum : ℝ) / (hDen : ℝ))
    (hst : (stQ : ℝ) = (sNum : ℝ) / (hDen : ℝ)) (hseQ : (seQ : ℝ) = (seNum : ℝ) / (eDen : ℝ))
    (hceQ : (ceQ : ℝ) = (ceNum : ℝ) / (eDen : ℝ))
    {cInt sInt nuInt : ℤ} (hcI : cInt = b58Int * (cNum : ℤ) / (hDen : ℤ))
    (hsI : sInt = b58Int * (sNum : ℤ) / (hDen : ℤ))
    (hnuI : nuInt = b58Int * (seNum : ℤ) / (eDen : ℤ))
    {k : ℕ} {steps1 steps2 steps3 : List ℕ} {corrLo credit : ℤ}
    (htail : quarticTailOK ctQ stQ seQ pl ql sines k steps1 steps2 steps3 corrLo credit = true)
    {cut : ℕ → ℕ} {nums : ℕ → Array Int} (hcut0 : cut 0 = 0) (hcut15 : cut 15 = 1920)
    (hmono : ∀ a b, a ≤ b → b ≤ 15 → cut a ≤ cut b) (σq : ℕ → ℕ)
    (hσq : ∀ k < 1920, σq k < 15 ∧ cut (σq k) ≤ k ∧ k < cut (σq k + 1))
    (hhead : ∀ s < 15, quarticHeadShardOK sines pInts qInts cNum sNum hDen cInt sInt nuInt
      (cut s) (cut (s + 1)) (nums s) = true)
    (hp_sz : 0 < pInts.size) (hq_sz : 1 < qInts.size) (hq0 : qInts.getD 0 0 = 0)
    (hpl1 : (pl.map fun q ↦ |q|).sum ≤ 1) (hql1 : (ql.map fun q ↦ |q|).sum ≤ 1)
    {β : ℚ} (hβ0 : 0 ≤ β) (hβ_half : β ≤ 1 / 2)
    (hβP : 2 * 1920 * (((∑ j ∈ range pInts.size,
      |pInts.getD j 0 - if j = 0 then 10 ^ 15 else 0| : ℤ)) : ℚ) / 10 ^ 15 ≤ β)
    (hβQ : 2 * 1920 * ((((∑ j ∈ range (qInts.size - 1),
      |qInts.getD (j + 1) 0 + if j = 0 then 10 ^ 15 else 0| : ℤ)) : ℚ) / 10 ^ 15 / 3) ≤ β)
    {E_phase E_res C_poly b_poly T₁ T₂ T₃ T_poly : ℚ}
    (hEph : 1 - piLoQ / 4 * quarticPhaseSumQ ≤ E_phase) (hEph0 : 0 ≤ E_phase)
    (hEres : 2 * (1 - (corrLo : ℚ) / 2 ^ 204) - (credit : ℚ) / 2 ^ 408 ≤ E_res)
    (hEres0 : 0 ≤ E_res) (hCpoly0 : 0 ≤ C_poly)
    (hCpoly : ((21 / 25 : ℚ)⁻¹ * (21 / 25 : ℚ)⁻¹) * (1 + 2 * (1 - (corrLo : ℚ) / 2 ^ 204)) ≤
      C_poly ^ 2)
    (hT₁0 : 0 ≤ T₁) (hT₂0 : 0 ≤ T₂) (hT₃0 : 0 ≤ T₃) (hb_poly1 : 1 ≤ b_poly)
    (hP_w : 51 / 50 * ∑ j ∈ range pl.length, |pl.getD j 0| * ((51 / 50 : ℚ) ^ 2) ^ j ≤ b_poly)
    (hQ_w : 51 / 50 * ∑ j ∈ range ql.length, |ql.getD j 0| * ((51 / 50 : ℚ) ^ 2) ^ j ≤ b_poly)
    (hcmp1 : ((165 / 100 : ℚ) * E_phase) ^ 2 * (101500 / 100000 : ℚ)⁻¹ ^ (2 * (2 * 1920 + 1)) ≤
      T₁ ^ 2 * (1 - (101500 / 100000 : ℚ)⁻¹ ^ 4))
    (hcmp2 : (2 * (220 / 100 : ℚ)) ^ 2 * (E_phase * E_res) *
      (100496 / 100000 : ℚ)⁻¹ ^ (2 * (2 * 1920 + 1)) ≤
      T₂ ^ 2 * (1 - (100496 / 100000 : ℚ)⁻¹ ^ 4))
    (hcmp3 : ((225 / 100 : ℚ) * E_res) ^ 2 * (100338 / 100000 : ℚ)⁻¹ ^ (2 * (2 * 1920 + 1)) ≤
      T₃ ^ 2 * (1 - (100338 / 100000 : ℚ)⁻¹ ^ 4))
    (hcmp_poly : (2 * C_poly + C_poly ^ 2) * b_poly ^ 751 * (51 / 50 : ℚ)⁻¹ ^ (2 * 1920 + 1) ≤
      T_poly) :
    ∃ h : ℕ → ℝ, (Summable fun n ↦ |h n|) ∧ DominatedKernel (radialKernel h) ∧
      ∑ n ∈ range 1920,
        |((∑ s ∈ range 15, (nums s).getD n 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 90) - h n| ≤
          quarticHeadErr (β : ℝ) ∧
      ∑' n, |h (n + 1920)| ≤ ((T₁ + T₂ + T₃ + T_poly : ℚ) : ℝ) := by
  obtain ⟨hok1, hok2, hok3, hcre, hlag7, hcorr, hcred⟩ := quarticTailOK_spec htail
  obtain ⟨hcre', hlag18, -, -⟩ := quarticHeadShardOK_spec (hhead 0 (by norm_num))
  have hen := fun s (hs : s < 15) ↦ (quarticHeadShardOK_spec (hhead s hs)).2.2.1
  have hnums := fun s (hs : s < 15) ↦ (quarticHeadShardOK_spec (hhead s hs)).2.2.2
  set cre33 := (buildQuarticCre33 25600 sines).2 with hcre33
  have hd : (ctQ : ℝ) ^ 2 + (stQ : ℝ) ^ 2 = 1 := by rw [hct, hst]; exact real_pythag hcs hh
  have he' : (seQ : ℝ) ^ 2 + (ceQ : ℝ) ^ 2 = 1 := by rw [hseQ, hceQ]; exact real_pythag hse he
  have hP : l1 (ofListQ pl) ≤ 1 :=
    (l1_ofListQ_le pl).trans (by exact_mod_cast hpl1)
  have hQ : l1 (ofListQ ql) ≤ 1 :=
    (l1_ofListQ_le ql).trans (by exact_mod_cast hql1)
  have hr2 : (0 : ℝ) ≤ ((51 / 50 : ℚ) : ℝ) ^ 2 := by positivity
  have hP_w' : ((51 / 50 : ℚ) : ℝ) * l1w (((51 / 50 : ℚ) : ℝ) ^ 2) (ofListQ pl) ≤ (b_poly : ℝ) := by
    refine le_trans (mul_le_mul_of_nonneg_left (l1w_ofListQ_le pl hr2) (by norm_num)) ?_
    have hq := (Rat.cast_le (K := ℝ)).2 hP_w
    push_cast at hq ⊢
    linarith
  have hQ_w' : ((51 / 50 : ℚ) : ℝ) * l1w (((51 / 50 : ℚ) : ℝ) ^ 2) (ofListQ ql) ≤ (b_poly : ℝ) := by
    refine le_trans (mul_le_mul_of_nonneg_left (l1w_ofListQ_le ql hr2) (by norm_num)) ?_
    have hq := (Rat.cast_le (K := ℝ)).2 hQ_w
    push_cast at hq ⊢
    linarith
  have hcmp2' : (2 * ((220 / 100 : ℚ) : ℝ) * √((E_phase : ℝ) * (E_res : ℝ))) ^ 2 *
      ((100496 / 100000 : ℚ) : ℝ)⁻¹ ^ (2 * (2 * 1920 + 1)) ≤
      (T₂ : ℝ) ^ 2 * (1 - ((100496 / 100000 : ℚ) : ℝ)⁻¹ ^ 4) := by
    rw [mul_pow, Real.sq_sqrt (by positivity)]
    rat_cast_le hcmp2
  obtain ⟨hF1, htl⟩ := quartic_channel_tail hd he' hP hQ (rho1Q := 101500 / 100000)
    (m1Q := 165 / 100) (rho2Q := 100496 / 100000) (m2Q := 220 / 100)
    (rho3Q := 100338 / 100000) (m3Q := 225 / 100) (by norm_num) (by norm_num) (by norm_num)
    (by norm_num) (by norm_num) (by norm_num) hok1 hok2 hok3 hcre hlag7
    (E_phase := (E_phase : ℝ)) (E_res := (E_res : ℝ)) (C_poly := (C_poly : ℝ))
    (r_poly := ((51 / 50 : ℚ) : ℝ)) (b_poly := (b_poly : ℝ)) (T₁ := (T₁ : ℝ)) (T₂ := (T₂ : ℝ))
    (T₃ := (T₃ : ℝ)) (T_poly := (T_poly : ℝ))
    (phase_energy_le hEph) (by rw [hcorr, hcred]; rat_cast_le hEres)
    (by exact_mod_cast hEres0) (by exact_mod_cast hCpoly0)
    (by rw [hcorr]; rat_cast_le hCpoly)
    (by exact_mod_cast hT₁0) (by exact_mod_cast hT₂0) (by exact_mod_cast hT₃0) (by norm_num)
    (by exact_mod_cast hb_poly1) hP_w' hQ_w' (by rat_cast_le hcmp1) hcmp2'
    (by rat_cast_le hcmp3) (by rat_cast_le hcmp_poly)
  set F := quarticChannelFn cre33 with hFdef
  set hFm : Measurable F := measurable_scaledWideCellFn 64 cayleyTCellU cayleyTCellU
    cayleyTCellLut cayleyTCellLut 33 15 cre33 #[]
  set hGL := memLp_smoothMap (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ) (ceQ : ℝ) hFm hF1 with hGLdef
  set G := hGL.toLp (smoothMap (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ) (ceQ : ℝ) F) with hGdef
  refine ⟨bivarKernel (ofListQ pl) (ofListQ ql) (energy G), ?_, ?_, ?_, ?_⟩
  · exact summable_abs_bivarKernel _ _ hP hQ _ (summable_abs_energy G)
  · have hch : ∀ c u, ‖c‖ = 1 → smoothMap (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ) (ceQ : ℝ) F (rot2 c u) =
        c * smoothMap (ctQ : ℝ) (stQ : ℝ) (seQ : ℝ) (ceQ : ℝ) F u :=
      fun c u hc ↦ smoothMap_rot2 _ _ _ _
        (fun c' v hc' ↦ scaledWideCellFn_rot2 64 _ _ _ _ 33 15 cre33 #[] hc' v) hc u
    exact (rounding_diskKernel (measurable_smoothMap _ _ _ _ hFm)
      (norm_smoothMap_le _ _ _ _ hF1) hch hGL hP hQ).dominated
  · have hcle := nat_le_of_sq_add hcs
    have hsle := nat_le_of_sq_add (by rw [add_comm] at hcs; exact hcs)
    have hsele := nat_le_of_sq_add hse
    obtain ⟨hc_abs, hc_err⟩ := floor_b58_err hh hcle
    obtain ⟨hs_abs, hs_err⟩ := floor_b58_err hh hsle
    obtain ⟨hnu_abs, hnu_err⟩ := floor_b58_err he hsele
    subst hcI hsI hnuI
    have hhd := quartic_channel_head_err cut σq hcut0 hcut15 hmono hσq hcre hlag18
      (by exact_mod_cast hcs) hh (by exact_mod_cast hse) he hc_abs hs_abs hnu_abs hc_err hs_err
      hnu_err hp_sz hq_sz (fun s ↦ (fastQuarticEnergyShard 1920 60 (cut s) (cut (s + 1)) cNum
        sNum hDen _ _ _ (buildQuarticBand33 8 1920
          (normLagMulti58 3584 1 1 cayleyTCellU ((List.range 18).map fun a ↦ (a, 1920))).2
          cre33)).2) nums hen (fun s hs n _ ↦ hnums s hs n) (β := (β : ℝ))
      (by exact_mod_cast hβ0) (by rat_cast_le hβ_half)
    obtain ⟨_, hhd⟩ := hhd
    have hPeq := quartic_P_eq pInts
    have hQeq := quartic_Q_eq qInts hq0
    rw [← hpl] at hPeq
    rw [← hql] at hQeq
    have hβP' := l1_dP_le pInts hp_sz
    have hβQ' := l1_dQ_le qInts hq_sz
    have hβPR : (2 * (1920 : ℝ)) * l1 ((arrToPoly pInts.size pInts - C ((10 : ℝ) ^ 15)) *
        C (((10 : ℝ) ^ 15)⁻¹)) ≤ (β : ℝ) := by
      refine le_trans (mul_le_mul_of_nonneg_left hβP' (by norm_num)) ?_
      rat_cast_le hβP
    have hβQR : (2 * (1920 : ℝ)) * (l1 ((-(∑ j ∈ range (qInts.size - 1),
        C ((qInts.getD (j + 1) 0 : ℤ) : ℝ) * X ^ j) - C ((10 : ℝ) ^ 15)) *
          C (((10 : ℝ) ^ 15)⁻¹)) / 3) ≤ (β : ℝ) := by
      refine le_trans (mul_le_mul_of_nonneg_left
        (div_le_div_of_nonneg_right hβQ' (by norm_num)) (by norm_num)) ?_
      rat_cast_le hβQ
    have h := hhd (by rw [hPeq]; exact hP) (by rw [hQeq]; exact hQ) hβPR hβQR (by norm_num)
    rw [hPeq, hQeq, toLp_smoothMap_congr hct.symm hst.symm hseQ.symm hceQ.symm F _ hGL] at h
    unfold quarticHeadErr
    exact h
  · refine htl.trans (le_of_eq ?_)
    push_cast
    ring

/-- Elementwise sum of the four reflected tail projections. -/
def projSum (proj : Fin 4 → Array Int) : Array Int :=
  Array.ofFn (n := 144) fun j ↦ ∑ s, (proj s).getD j 0

lemma projSum_getD (proj : Fin 4 → Array Int) {j : ℕ} (hj : j < 144) :
    (projSum proj).getD j 0 = ∑ s, (proj s).getD j 0 := by
  unfold projSum
  rw [Array.getD_eq_getD_getElem?, Array.getElem?_ofFn]
  simp [hj]

/-- `L_ref` of the reflected head error at `L_err = 849`, `N = 4500`. -/
def reflLRef : ℕ := 1265 * 160 + 2 * 160 + 1265 + 161 * 1265 + 10000

lemma l1_neg_reflPoly_le {s : ℝ} (hs0 : 0 ≤ s) (hs1 : s ≤ 1) : l1 (-reflPoly s) ≤ 1 := by
  have h : l1 (-reflPoly s) = l1 (reflPoly s) := by
    unfold l1
    rw [Polynomial.sum_def, Polynomial.sum_def, support_neg]
    exact sum_congr rfl fun n _ ↦ by rw [coeff_neg, abs_neg]
  rw [h]
  exact l1_reflPoly_le_one hs0 hs1

set_option exponentiation.threshold 65536 in
/-- **Reflected channel** at fast rate `aFast / 20000` and slow rate `b / 20000` (`b ∈ {b0, b1}`):
kernel, summability, domination, head error and Hardy tail from the reflected shard checks. -/
theorem refl_channel_full {cre32 cim32 qre32 qim32 : Array Int} {aFast b0 b1 : ℕ}
    (ha_le : aFast ≤ 100000) (hb0_le : b0 ≤ 100000) (hb1_le : b1 ≤ 100000) (hb_ne : b0 ≠ b1)
    (h5 : (2 * (10000 : ℝ)) * (1 - ((aFast : ℕ) : ℝ) / ((100000 : ℕ) : ℝ)) ≤ 5)
    {odd : Fin 14 → Bool} {A B M : Fin 14 → List ℕ}
    {out0 out1 : Fin 14 → Array Int}
    (hhead : ∀ s, reflHeadShardOK cre32 cim32 aFast b0 b1 (odd s) (A s) (B s) (M s)
      (out0 s) (out1 s) = true)
    (hcellsOK : reflCellsOK cre32 cim32 qre32 qim32 = true)
    (σ : ℕ → Fin 14) (hσ : ∀ m < 82, m ∈ M (σ m)) (hms : ∀ s, ∀ m ∈ M s, m < 82 ∧ σ m = s)
    (hnodup : ∀ s, (M s).Nodup)
    (hpar : ∀ s, ∀ m ∈ M s, (((m : ℤ) - 40).natAbs % 2 = 1 ↔ odd s = true))
    (hA : ∀ s, ∀ m ∈ M s, ((m : ℤ) - 40).natAbs ∈ A s)
    (hB : ∀ s, ∀ m ∈ M s, (41 - (m : ℤ)).natAbs ∈ B s) (hMlen : ∀ s, (M s).length ≤ 82)
    {TM : Fin 4 → List ℕ} {proj : Fin 4 → Array Int}
    (htail : ∀ s, reflTailShardOK cre32 cim32 (TM s) (proj s) = true)
    (hTle : ∀ s, ∀ m ∈ TM s, m ≤ 41) (hTnodup : ∀ s, (TM s).Nodup)
    (hTdisj : ∀ s₁ s₂ m, m ∈ TM s₁ → m ∈ TM s₂ → s₁ = s₂)
    {origHi : ℤ} (horig : reflTailOrigOK cre32 cim32 origHi = true)
    {ρQ D_cap E_res C_poly T_res T_poly : ℚ} (hρQ1 : 1 < ρQ)
    (hE : ((origHi * 2 ^ 58 - reflWeightedProjLo reflTailYW (projSum proj) : ℤ) : ℚ) / 2 ^ 330 ≤
      E_res)
    (hD0 : 0 ≤ D_cap) (hTres0 : 0 ≤ T_res) (hTpoly0 : 0 ≤ T_poly)
    (hCpoly_le : 3 * (detCost1 (4 / 100) 0 / (99 / 100)) ≤ (C_poly : ℝ))
    (hcmp_res : (D_cap * E_res) ^ 2 * ρQ⁻¹ ^ (2 * (2 * 10000 + 1)) ≤
      T_res ^ 2 * (1 - ρQ⁻¹ ^ 4))
    (hcmp_poly : (C_poly * ((aFast : ℚ) / 100000 * (118 / 100 : ℚ) +
        (1 - (aFast : ℚ) / 100000) * (118 / 100 : ℚ) ^ 3) ^ 19600) ^ 2 *
        (118 / 100 : ℚ)⁻¹ ^ (2 * (2 * 10000 + 1)) ≤ T_poly ^ 2 * (1 - (118 / 100 : ℚ)⁻¹ ^ 4))
    {b : ℕ} (hb : b = b0 ∨ b = b1)
    (hgate : let ρ : ℝ := (ρQ : ℝ)
      let ρ' : ℝ := 118 / 100
      let s₁ : ℝ := (aFast : ℝ) / 100000
      let s₂ : ℝ := (b : ℝ) / 100000
      0 < (1 - s₁) * ρ ^ 3 ∧ (1 - s₁) * ρ ^ 3 < s₁ * ρ ∧
      s₁ * ρ - (1 - s₁) * ρ ^ 3 < 1 ∧
      4 * (99 / 100) * (s₁ * ρ) * ((1 - s₁) * ρ ^ 3) ≤
        (1 - 99 / 100) * (s₁ * ρ - 9 * ((1 - s₁) * ρ ^ 3)) ∧
      0 < (1 - s₂) * ρ ^ 3 ∧ (1 - s₂) * ρ ^ 3 < s₂ * ρ ∧ s₂ * ρ - (1 - s₂) * ρ ^ 3 < 1 ∧
      4 * (1 / 2) * (s₂ * ρ) * ((1 - s₂) * ρ ^ 3) ≤
        (1 - 1 / 2) * (s₂ * ρ - 9 * ((1 - s₂) * ρ ^ 3)) ∧
      0 < (1 - s₂) * ρ' ^ 3 ∧ (1 - s₂) * ρ' ^ 3 < s₂ * ρ' ∧ s₂ * ρ' - (1 - s₂) * ρ' ^ 3 < 1 ∧
      4 * (4 / 100) * (s₂ * ρ') * ((1 - s₂) * ρ' ^ 3) ≤
        (1 - 4 / 100) * (s₂ * ρ' - 9 * ((1 - s₂) * ρ' ^ 3)) ∧
      detCost1 (99 / 100) (s₁ * ρ - (1 - s₁) * ρ ^ 3) *
        detCost1 (1 / 2) (s₂ * ρ - (1 - s₂) * ρ ^ 3) ≤ (D_cap : ℝ)) :
    ∃ h : ℕ → ℝ, (Summable fun n ↦ |h n|) ∧ DominatedKernel (radialKernel h) ∧
      ∑ n ∈ range 10000,
        |((∑ s, (if b = b0 then out0 s else out1 s).getD n 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 90) -
          h n| ≤ reflHeadErr 14 10000 reflLRef ∧
      ∑' n, |h (n + 10000)| ≤ ((T_res + T_poly : ℚ) : ℝ) := by
  obtain ⟨hg1, hg2, hg3, hg4, hg5, hg6, hg7, hg8, hg9, hg10, hg11, hg12, hgD⟩ := hgate
  have hsos := reflCellsOK_spec hcellsOK
  set cre82 := scaleArray46 cre32
  set cim82 := scaleArray46 cim32
  obtain ⟨hxwOK, hywOK, horigEq⟩ := reflTailOrigOK_spec horig
  obtain ⟨-, -, -, -, hxw_rows⟩ := normLagOrder58_sound wide_tig_u1_ok hxwOK
  obtain ⟨-, -, -, -, hyw_rows⟩ := normLagOrder58_sound wide_tig_u2_ok hywOK
  have hxw : ∀ b1 < 112, |((reflTailXW.getD b1 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) -
      normLagBin (99 / 100) wideTigU1 0 0 b1| ≤ 1 / ((2 : ℝ) ^ 58) := by
    intro b1 hb1
    have h := ((hxw_rows 0 (by norm_num)).2 b1 (by omega)).2
    simp only [reflTailXW]
    simpa only [Nat.cast_ofNat] using h
  have hyw : ∀ b2 < 144, |((reflTailYW.getD b2 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) -
      normLagBin (1 / 2) wideTigU2 0 0 b2| ≤ 1 / ((2 : ℝ) ^ 58) := by
    intro b2 hb2
    have h := ((hyw_rows 0 (by norm_num)).2 b2 (by omega)).2
    simp only [reflTailYW]
    simpa only [Nat.cast_ofNat, Nat.cast_one] using h
  have hlagT := fun s ↦ (reflTailShardOK_spec (htail s)).1
  have hprojEq := fun s ↦ (reflTailShardOK_spec (htail s)).2
  have hb20 : b ≤ 100000 := by rcases hb with rfl | rfl <;> assumption
  set s₁ : ℝ := (aFast : ℝ) / 100000 with hs₁
  set s₂ : ℝ := (b : ℝ) / 100000 with hs₂
  have hs₁0 : 0 ≤ s₁ := by positivity
  have hs₁1 : s₁ ≤ 1 := by
    rw [hs₁, div_le_one (by norm_num)]
    exact_mod_cast ha_le
  have hs₂0 : 0 ≤ s₂ := by positivity
  have hs₂1 : s₂ ≤ 1 := by
    rw [hs₂, div_le_one (by norm_num)]
    exact_mod_cast hb20
  have hρR1 : (1 : ℝ) < (ρQ : ℝ) := by exact_mod_cast hρQ1
  obtain ⟨hF1, htl⟩ := refl_channel_tail TM
    (fun s ↦ (normLagMulti58 20480 99 100 wideTigU1
      ((TM s).map fun m ↦ (m, (19600 - m) / 2 + 1))).2) hsos hTle hTnodup hTdisj hlagT
    hxw hyw (projTot := projSum proj)
    (fun b2 hb2 ↦ by rw [projSum_getD proj hb2]; exact sum_congr rfl fun s _ ↦ by rw [hprojEq s])
    hs₁0 hs₁1 hs₂0 hs₂1 (α' := 4 / 100) (ρ := (ρQ : ℝ)) (ρ' := 118 / 100) (by norm_num)
    (by norm_num) hρR1 (by norm_num) hg1 hg2 hg3 hg4 hg5 hg6 hg7 hg8 hg9 hg10 hg11 hg12
    (K := 10000) (D_cap := (D_cap : ℝ)) (E_res := (E_res : ℝ)) (C_poly := (C_poly : ℝ))
    (T_res := (T_res : ℝ)) (T_poly := (T_poly : ℝ)) (by exact_mod_cast hD0)
    (by exact_mod_cast hTres0) (by exact_mod_cast hTpoly0) hgD
    (by rw [horigEq]; rat_cast_le hE) hCpoly_le (by rat_cast_le hcmp_res)
    (by rat_cast_le hcmp_poly)
  set F := reflChannelFn cre82 cim82 with hFdef
  set hFm : Measurable F :=
    measurable_scaledWideCellFn 54 wideTigU1 wideTigU2 wideTigLut1 wideTigLut2 82 40 cre82 cim82
  set hFL : MemLp F 2 mu2 :=
    MemLp.of_bound hFm.aestronglyMeasurable 1 (Filter.Eventually.of_forall hF1) with hFLdef
  have hP : l1 (-reflPoly s₁) ≤ 1 := l1_neg_reflPoly_le hs₁0 hs₁1
  have hQ : l1 (reflPoly s₂) ≤ 1 := l1_reflPoly_le_one hs₂0 hs₂1
  refine ⟨bivarKernel (-reflPoly s₁) (reflPoly s₂) (energy (hFL.toLp F)), ?_, ?_,
    ?_, htl.trans (le_of_eq (by push_cast; ring))⟩
  · exact summable_abs_bivarKernel _ _ hP hQ _ (summable_abs_energy _)
  · exact (rounding_diskKernel hFm hF1
      (fun c u hc ↦ scaledWideCellFn_rot2 54 _ _ _ _ 82 40 cre82 cim82 hc u) hFL hP hQ).dominated
  · -- Head: lag maps, fast kernel identities, and the head error theorem
    set U1 : Fin 14 → ℕ → Array (Array Int) := fun s ↦ lagMapOf (A s)
      (normLagMulti58 18432 1 1 wideTigU1 ((A s).map fun a ↦ (a, 10000))).2
    set U2 : Fin 14 → ℕ → Array (Array Int) := fun s ↦ lagMapOf (B s)
      (normLagMulti58 18432 1 1 wideTigU2 ((B s).map fun b ↦ (b, 10000))).2
    have hsp := fun s ↦ reflHeadShardOK_spec (hhead s)
    have hU1s := fun s ↦ lagMapOf_sound wide_tig_u1_ok (hsp s).1
    have hU2s := fun s ↦ lagMapOf_sound wide_tig_u2_ok (hsp s).2.1
    have hb58 : (b58Int : ℤ) = 2 ^ 58 := rfl
    have hout := fun s ↦ fastReflSameParityHorner_eq (d := 11) (by norm_num) (by norm_num)
      ha_le (by norm_num at h5 ⊢; linarith) (hMlen s) (hsp s).2.2
    have hhd := refl_channel_head_err σ odd M U1 U2 hsos (aFast := aFast) (N := 10000)
      (L_err := 1265) ha_le (by norm_num) h5 (by norm_num) (by norm_num) hσ hms hnodup hpar
      (fun s a i p _ ↦ by rw [hb58]; exact (hU1s s).1 a i p)
      (fun s b' v l _ ↦ by rw [hb58]; exact (hU2s s).1 b' v l)
      (fun s m hm i hi p hp ↦ by
        have h := (hU1s s).2 _ (hA s m hm) i hi p hp
        simpa only [Nat.cast_one, div_one] using h)
      (fun s m hm j hj l hl ↦ by
        have h := (hU2s s).2 _ (hB s m hm) j hj l hl
        simpa only [Nat.cast_one, div_one] using h)
      hb20 (fun s ↦ if b = b0 then out0 s else out1 s)
      (fun s k hk ↦ by
        rcases hb with rfl | rfl
        · simpa using ((hout s) k hk).1
        · simpa [hb_ne.symm] using ((hout s) k hk).2)
    obtain ⟨_, hhd⟩ := hhd
    have hcard : Fintype.card (Fin 14) = 14 := Fintype.card_fin 14
    rw [hcard] at hhd
    refine le_of_eq_of_le ?_ hhd
    refine sum_congr rfl fun n _ ↦ ?_
    have hs1_eq : (((aFast : ℤ) : ℝ) / ((100000 : ℤ) : ℝ)) = s₁ := by
      simp [s₁]
    have hs2_eq : (((b : ℤ) : ℝ) / ((100000 : ℤ) : ℝ)) = s₂ := by
      simp [s₂]
    rw [hs1_eq, hs2_eq]

/-- Rational mirror of `quarticHeadErr`. -/
def quarticHeadErrQ (β : ℚ) : ℚ :=
  15 * 1920 / ((2 : ℚ) ^ 90) +
    (3 * (((6 * (555 * 160 + 2 * 160 + 555 + 161 * 555 + 1920) + 4 * 1920 +
      4 * (18 * 1921 ^ 2) + 4 * 1920 ^ 2 : ℕ) : ℚ) / ((2 ^ 58 : ℤ) : ℚ)) +
      4 * β ^ 14 / ((14 : ℕ).factorial : ℚ))

lemma quarticHeadErr_eq (β : ℚ) : quarticHeadErr (β : ℝ) = ((quarticHeadErrQ β : ℚ) : ℝ) := by
  unfold quarticHeadErr quarticHeadErrQ
  push_cast
  ring

/-- Rational mirror of `reflHeadErr`. -/
def reflHeadErrQ (S N L_ref : ℕ) : ℚ :=
  (S : ℚ) * (2 * (N : ℚ) ^ 2 + (92 / ((2 : ℚ) ^ 96) +
      2 * (5 : ℚ) ^ 46 / ((46 : ℕ).factorial : ℚ)) * (82 * 2 ^ 91 * (N : ℚ) ^ 2)) /
      ((2 : ℚ) ^ 90) +
    (3 * (((13 * L_ref : ℕ) : ℚ) / ((2 ^ 58 : ℤ) : ℚ)) + ((82 * N ^ 2 : ℕ) : ℚ) / ((2 : ℚ) ^ 90))

lemma reflHeadErr_eq (S N L_ref : ℕ) :
    reflHeadErr S N L_ref = ((reflHeadErrQ S N L_ref : ℚ) : ℝ) := by
  unfold reflHeadErr reflHeadErrQ
  push_cast
  ring

/-- Approximate heads of the three channels (quartic, reflected `18582`, reflected `18583`). -/
def weightedHatQ (nums : ℕ → Array Int) (out0 out1 : Fin 14 → Array Int) :
    Fin 3 → ℕ → ℚ :=
  ![fun n ↦ if n < 1920 then ((∑ s ∈ range 15, (nums s).getD n 0 : ℤ) : ℚ) / 2 ^ 90 else 0,
    fun n ↦ if n < 10000 then ((∑ s, (out0 s).getD n 0 : ℤ) : ℚ) / 2 ^ 90 else 0,
    fun n ↦ if n < 10000 then ((∑ s, (out1 s).getD n 0 : ℤ) : ℚ) / 2 ^ 90 else 0]

set_option exponentiation.threshold 65536 in
/-- **Weighted four-channel upper bound** (three active channels) from the shard checks and the
rational budget inequalities. -/
theorem weighted_isBound_of_checks
    -- quartic channel data and checks
    {sines pInts qInts : Array Int} {pl ql : List ℚ}
    (hpl : pl = pInts.toList.map fun (z : Int) ↦ (z : ℚ) / ((10 : ℚ) ^ 15))
    (hql : ql = qInts.toList.map fun (z : Int) ↦ (z : ℚ) / ((10 : ℚ) ^ 15))
    {cNum sNum hDen seNum ceNum eDen : ℕ}
    (hcs : cNum ^ 2 + sNum ^ 2 = hDen ^ 2) (hh : 0 < hDen)
    (hse : seNum ^ 2 + ceNum ^ 2 = eDen ^ 2) (he : 0 < eDen)
    {ctQ stQ seQ ceQ : ℚ} (hct : (ctQ : ℝ) = (cNum : ℝ) / (hDen : ℝ))
    (hst : (stQ : ℝ) = (sNum : ℝ) / (hDen : ℝ)) (hseQ : (seQ : ℝ) = (seNum : ℝ) / (eDen : ℝ))
    (hceQ : (ceQ : ℝ) = (ceNum : ℝ) / (eDen : ℝ))
    {cInt sInt nuInt : ℤ} (hcI : cInt = b58Int * (cNum : ℤ) / (hDen : ℤ))
    (hsI : sInt = b58Int * (sNum : ℤ) / (hDen : ℤ))
    (hnuI : nuInt = b58Int * (seNum : ℤ) / (eDen : ℤ))
    {k : ℕ} {steps1 steps2 steps3 : List ℕ} {corrLo credit : ℤ}
    (hqtail : quarticTailOK ctQ stQ seQ pl ql sines k steps1 steps2 steps3 corrLo credit = true)
    {cut : ℕ → ℕ} {nums : ℕ → Array Int} (hcut0 : cut 0 = 0) (hcut15 : cut 15 = 1920)
    (hmono : ∀ a b, a ≤ b → b ≤ 15 → cut a ≤ cut b) (σq : ℕ → ℕ)
    (hσq : ∀ k < 1920, σq k < 15 ∧ cut (σq k) ≤ k ∧ k < cut (σq k + 1))
    (hqhead : ∀ s < 15, quarticHeadShardOK sines pInts qInts cNum sNum hDen cInt sInt nuInt
      (cut s) (cut (s + 1)) (nums s) = true)
    (hp_sz : 0 < pInts.size) (hq_sz : 1 < qInts.size) (hq0 : qInts.getD 0 0 = 0)
    (hpl1 : (pl.map fun q ↦ |q|).sum ≤ 1) (hql1 : (ql.map fun q ↦ |q|).sum ≤ 1)
    {β : ℚ} (hβ0 : 0 ≤ β) (hβ_half : β ≤ 1 / 2)
    (hβP : 2 * 1920 * (((∑ j ∈ range pInts.size,
      |pInts.getD j 0 - if j = 0 then 10 ^ 15 else 0| : ℤ)) : ℚ) / 10 ^ 15 ≤ β)
    (hβQ : 2 * 1920 * ((((∑ j ∈ range (qInts.size - 1),
      |qInts.getD (j + 1) 0 + if j = 0 then 10 ^ 15 else 0| : ℤ)) : ℚ) / 10 ^ 15 / 3) ≤ β)
    {E_phase E_res C_poly b_poly T₁ T₂ T₃ T_poly : ℚ}
    (hEph : 1 - piLoQ / 4 * quarticPhaseSumQ ≤ E_phase) (hEph0 : 0 ≤ E_phase)
    (hEres : 2 * (1 - (corrLo : ℚ) / 2 ^ 204) - (credit : ℚ) / 2 ^ 408 ≤ E_res)
    (hEres0 : 0 ≤ E_res) (hCpoly0 : 0 ≤ C_poly)
    (hCpoly : ((21 / 25 : ℚ)⁻¹ * (21 / 25 : ℚ)⁻¹) * (1 + 2 * (1 - (corrLo : ℚ) / 2 ^ 204)) ≤
      C_poly ^ 2)
    (hT₁0 : 0 ≤ T₁) (hT₂0 : 0 ≤ T₂) (hT₃0 : 0 ≤ T₃) (hb_poly1 : 1 ≤ b_poly)
    (hP_w : 51 / 50 * ∑ j ∈ range pl.length, |pl.getD j 0| * ((51 / 50 : ℚ) ^ 2) ^ j ≤ b_poly)
    (hQ_w : 51 / 50 * ∑ j ∈ range ql.length, |ql.getD j 0| * ((51 / 50 : ℚ) ^ 2) ^ j ≤ b_poly)
    (hcmp1 : ((165 / 100 : ℚ) * E_phase) ^ 2 * (101500 / 100000 : ℚ)⁻¹ ^ (2 * (2 * 1920 + 1)) ≤
      T₁ ^ 2 * (1 - (101500 / 100000 : ℚ)⁻¹ ^ 4))
    (hcmp2 : (2 * (220 / 100 : ℚ)) ^ 2 * (E_phase * E_res) *
      (100496 / 100000 : ℚ)⁻¹ ^ (2 * (2 * 1920 + 1)) ≤
      T₂ ^ 2 * (1 - (100496 / 100000 : ℚ)⁻¹ ^ 4))
    (hcmp3 : ((225 / 100 : ℚ) * E_res) ^ 2 * (100338 / 100000 : ℚ)⁻¹ ^ (2 * (2 * 1920 + 1)) ≤
      T₃ ^ 2 * (1 - (100338 / 100000 : ℚ)⁻¹ ^ 4))
    (hcmp_poly : (2 * C_poly + C_poly ^ 2) * b_poly ^ 751 * (51 / 50 : ℚ)⁻¹ ^ (2 * 1920 + 1) ≤
      T_poly)
    -- reflected channels data and checks
    {cre32 cim32 qre32 qim32 : Array Int} {aFast b0 b1 : ℕ}
    (ha_le : aFast ≤ 100000) (hb0_le : b0 ≤ 100000) (hb1_le : b1 ≤ 100000) (hb_ne : b0 ≠ b1)
    (h5 : (2 * (10000 : ℝ)) * (1 - ((aFast : ℕ) : ℝ) / ((100000 : ℕ) : ℝ)) ≤ 5)
    {odd : Fin 14 → Bool} {A B M : Fin 14 → List ℕ}
    {out0 out1 : Fin 14 → Array Int}
    (hrhead : ∀ s, reflHeadShardOK cre32 cim32 aFast b0 b1 (odd s) (A s) (B s) (M s)
      (out0 s) (out1 s) = true)
    (hcellsOK : reflCellsOK cre32 cim32 qre32 qim32 = true)
    (σ : ℕ → Fin 14) (hσ : ∀ m < 82, m ∈ M (σ m)) (hms : ∀ s, ∀ m ∈ M s, m < 82 ∧ σ m = s)
    (hnodup : ∀ s, (M s).Nodup)
    (hpar : ∀ s, ∀ m ∈ M s, (((m : ℤ) - 40).natAbs % 2 = 1 ↔ odd s = true))
    (hA : ∀ s, ∀ m ∈ M s, ((m : ℤ) - 40).natAbs ∈ A s)
    (hB : ∀ s, ∀ m ∈ M s, (41 - (m : ℤ)).natAbs ∈ B s) (hMlen : ∀ s, (M s).length ≤ 82)
    {TM : Fin 4 → List ℕ} {proj : Fin 4 → Array Int}
    (hrtail : ∀ s, reflTailShardOK cre32 cim32 (TM s) (proj s) = true)
    (hTle : ∀ s, ∀ m ∈ TM s, m ≤ 41) (hTnodup : ∀ s, (TM s).Nodup)
    (hTdisj : ∀ s₁ s₂ m, m ∈ TM s₁ → m ∈ TM s₂ → s₁ = s₂)
    {origHi : ℤ} (horig : reflTailOrigOK cre32 cim32 origHi = true)
    {ρQ D_cap R_res R_poly T_res T_poly' : ℚ} (hρQ1 : 1 < ρQ)
    (hE : ((origHi * 2 ^ 58 - reflWeightedProjLo reflTailYW (projSum proj) : ℤ) : ℚ) / 2 ^ 330 ≤
      R_res)
    (hD0 : 0 ≤ D_cap) (hTres0 : 0 ≤ T_res) (hTpoly0 : 0 ≤ T_poly')
    (hRpoly_le : 3 * (detCost1 (4 / 100) 0 / (99 / 100)) ≤ (R_poly : ℝ))
    (hcmp_res : (D_cap * R_res) ^ 2 * ρQ⁻¹ ^ (2 * (2 * 10000 + 1)) ≤
      T_res ^ 2 * (1 - ρQ⁻¹ ^ 4))
    (hcmp_rpoly : (R_poly * ((aFast : ℚ) / 100000 * (118 / 100 : ℚ) +
        (1 - (aFast : ℚ) / 100000) * (118 / 100 : ℚ) ^ 3) ^ 19600) ^ 2 *
        (118 / 100 : ℚ)⁻¹ ^ (2 * (2 * 10000 + 1)) ≤ T_poly' ^ 2 * (1 - (118 / 100 : ℚ)⁻¹ ^ 4))
    (hgate : ∀ b : ℕ, (b = b0 ∨ b = b1) →
      let ρ : ℝ := (ρQ : ℝ)
      let ρ' : ℝ := 118 / 100
      let s₁ : ℝ := (aFast : ℝ) / 100000
      let s₂ : ℝ := (b : ℝ) / 100000
      0 < (1 - s₁) * ρ ^ 3 ∧ (1 - s₁) * ρ ^ 3 < s₁ * ρ ∧
      s₁ * ρ - (1 - s₁) * ρ ^ 3 < 1 ∧
      4 * (99 / 100) * (s₁ * ρ) * ((1 - s₁) * ρ ^ 3) ≤
        (1 - 99 / 100) * (s₁ * ρ - 9 * ((1 - s₁) * ρ ^ 3)) ∧
      0 < (1 - s₂) * ρ ^ 3 ∧ (1 - s₂) * ρ ^ 3 < s₂ * ρ ∧ s₂ * ρ - (1 - s₂) * ρ ^ 3 < 1 ∧
      4 * (1 / 2) * (s₂ * ρ) * ((1 - s₂) * ρ ^ 3) ≤
        (1 - 1 / 2) * (s₂ * ρ - 9 * ((1 - s₂) * ρ ^ 3)) ∧
      0 < (1 - s₂) * ρ' ^ 3 ∧ (1 - s₂) * ρ' ^ 3 < s₂ * ρ' ∧ s₂ * ρ' - (1 - s₂) * ρ' ^ 3 < 1 ∧
      4 * (4 / 100) * (s₂ * ρ') * ((1 - s₂) * ρ' ^ 3) ≤
        (1 - 4 / 100) * (s₂ * ρ' - 9 * ((1 - s₂) * ρ' ^ 3)) ∧
      detCost1 (99 / 100) (s₁ * ρ - (1 - s₁) * ρ ^ 3) *
        detCost1 (1 / 2) (s₂ * ρ - (1 - s₂) * ρ ^ 3) ≤ (D_cap : ℝ))
    -- transfer budget
    {wQ : Fin 3 → ℚ} {linQ lossQ costQ U : ℚ}
    (hw0 : ∀ p, 0 ≤ wQ p) (hw1 : ∑ p, wQ p = 1)
    (hlin : linQ ≤ ∑ p, wQ p * weightedHatQ nums out0 out1 p 0)
    (hloss : ∑ n ∈ Ico 1 10000, |∑ p, wQ p * weightedHatQ nums out0 out1 p n| ≤ lossQ)
    (hcost : wQ 0 * (quarticHeadErrQ β + (T₁ + T₂ + T₃ + T_poly)) +
      (wQ 1 + wQ 2) * (reflHeadErrQ 14 10000 reflLRef + (T_res + T_poly')) ≤ costQ)
    (hslope : 0 < linQ - lossQ - costQ) (hU : 1 / (linQ - lossQ - costQ) ≤ U) :
    IsBound (U : ℝ) := by
  obtain ⟨hq, hq_s, hq_d, hq_err, hq_tl⟩ := quartic_channel_full hpl hql hcs hh hse he hct hst
    hseQ hceQ hcI hsI hnuI hqtail hcut0 hcut15 hmono σq hσq hqhead hp_sz hq_sz hq0 hpl1 hql1
    hβ0 hβ_half hβP hβQ hEph hEph0 hEres hEres0 hCpoly0 hCpoly hT₁0 hT₂0 hT₃0 hb_poly1 hP_w
    hQ_w hcmp1 hcmp2 hcmp3 hcmp_poly
  have hrefl := fun (b : ℕ) (hb : b = b0 ∨ b = b1) ↦ refl_channel_full ha_le hb0_le hb1_le hb_ne
    h5 hrhead hcellsOK σ hσ hms hnodup hpar hA hB hMlen hrtail hTle hTnodup hTdisj horig hρQ1
    hE hD0 hTres0 hTpoly0 hRpoly_le hcmp_res hcmp_rpoly hb (hgate b hb)
  obtain ⟨h1, h1_s, h1_d, h1_err, h1_tl⟩ := hrefl b0 (Or.inl rfl)
  obtain ⟨h2, h2_s, h2_d, h2_err, h2_tl⟩ := hrefl b1 (Or.inr rfl)
  let H : Fin 3 → ℕ → ℝ := ![hq, h1, h2]
  let Hhat : Fin 3 → ℕ → ℝ := fun p n ↦ (weightedHatQ nums out0 out1 p n : ℝ)
  let Kc : Fin 3 → ℕ := ![1920, 10000, 10000]
  let err : Fin 3 → ℝ :=
    ![((quarticHeadErrQ β : ℚ) : ℝ), ((reflHeadErrQ 14 10000 reflLRef : ℚ) : ℝ),
      ((reflHeadErrQ 14 10000 reflLRef : ℚ) : ℝ)]
  let tl : Fin 3 → ℝ := ![((T₁ + T₂ + T₃ + T_poly : ℚ) : ℝ), ((T_res + T_poly' : ℚ) : ℝ),
    ((T_res + T_poly' : ℚ) : ℝ)]
  refine multi_cutoff_l1_transfer (k := 3) (K_top := 10000) (by norm_num)
    (w := fun p ↦ (wQ p : ℝ)) (K := Kc) (h := H) (h_hat := Hhat) (err := err) (tl := tl)
    (lin_floor := (linQ : ℝ)) (loss_ceil := (lossQ : ℝ)) (cost_ceil := (costQ : ℝ))
    (fun p ↦ by exact_mod_cast hw0 p) (by exact_mod_cast hw1) (fun p ↦ by fin_cases p <;> simp [Kc])
    (fun p ↦ by fin_cases p <;> simp [H, hq_s, h1_s, h2_s])
    (fun p ↦ by fin_cases p <;> simp [H, hq_d, h1_d, h2_d])
    (fun p n hn ↦ by
      fin_cases p <;> simp [Hhat, weightedHatQ] <;> intro h <;> simp [Kc] at hn <;> omega)
    (fun p ↦ ?_) (fun p ↦ ?_) ?_ ?_ ?_ (by exact_mod_cast hslope) (by exact_mod_cast hU)
  · fin_cases p
    · change ∑ n ∈ range 1920, |((weightedHatQ nums out0 out1 0 n : ℚ) : ℝ) - hq n| ≤
        ((quarticHeadErrQ β : ℚ) : ℝ)
      rw [← quarticHeadErr_eq]
      refine le_of_eq_of_le (sum_congr rfl fun n hn ↦ ?_) hq_err
      have hv : ((weightedHatQ nums out0 out1 0 n : ℚ) : ℝ) =
          ((∑ s ∈ range 15, (nums s).getD n 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 90) := by
        simp [weightedHatQ, mem_range.1 hn]
      rw [hv]
    · change ∑ n ∈ range 10000, |((weightedHatQ nums out0 out1 1 n : ℚ) : ℝ) - h1 n| ≤
        ((reflHeadErrQ 14 10000 reflLRef : ℚ) : ℝ)
      rw [← reflHeadErr_eq]
      refine le_of_eq_of_le (sum_congr rfl fun n hn ↦ ?_) h1_err
      have hv : ((weightedHatQ nums out0 out1 1 n : ℚ) : ℝ) =
          ((∑ s, (if b0 = b0 then out0 s else out1 s).getD n 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 90) := by
        simp [weightedHatQ, mem_range.1 hn]
      rw [hv]
    · change ∑ n ∈ range 10000, |((weightedHatQ nums out0 out1 2 n : ℚ) : ℝ) - h2 n| ≤
        ((reflHeadErrQ 14 10000 reflLRef : ℚ) : ℝ)
      rw [← reflHeadErr_eq]
      refine le_of_eq_of_le (sum_congr rfl fun n hn ↦ ?_) h2_err
      have hv : ((weightedHatQ nums out0 out1 2 n : ℚ) : ℝ) =
          ((∑ s, (if b1 = b0 then out0 s else out1 s).getD n 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 90) := by
        simp [weightedHatQ, mem_range.1 hn, hb_ne.symm]
      rw [hv]
  · fin_cases p
    · exact hq_tl
    · exact h1_tl
    · exact h2_tl
  · have := (Rat.cast_le (K := ℝ)).2 hlin
    push_cast at this
    exact this
  · have := (Rat.cast_le (K := ℝ)).2 hloss
    push_cast at this
    exact this
  · have := (Rat.cast_le (K := ℝ)).2 hcost
    simp only [Fin.sum_univ_three, err, tl, Matrix.cons_val_zero, Matrix.cons_val_one,
      Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons]
    push_cast at this ⊢
    linarith

end

end Grothe.Upper.Weighted
