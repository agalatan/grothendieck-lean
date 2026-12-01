import Grothe.Chaos.Third.SOSCheck
import Grothe.Chaos.Third.Stein
import Grothe.Chaos.Third.Bernstein

/-!
# Analytic soundness of the real third-chaos SOS slab checker

This module proves `chaos3SOSRow_sound`: whenever `checkChaos3SOSRow r = true` for a certificate
row `r : Chaos3SOSRow`, every normalized real third-chaos polynomial `F ∈ V₃(ℝᵈ)` (`Chaos3 F`,
`gaussE d (F * F) = 1`) whose fourth cumulant `s = gaussE d (F ^ 4) - 3` lies in `[r.sLo, r.sHi]`
satisfies the strict Gaussian `L¹` bound
`∫ x, |eval x F| ∂(stdGaussian d) < (r.bound : ℝ)`.

## Proof architecture

1. **Strict pure-integer Bernstein soundness** (`bernAutoStrictOK_sound`, `unitSegStrictOK_sound`,
   `rayIntStrictOK_sound`, `segRatStrictOK_sound`): strict positivity of leaf Bernstein coefficients
   implies strict polynomial positivity on `[0, 1]`, `[a, ∞)`, and `[lo, hi]`.
2. **Piecewise-polynomial spline `C¹` gluing** (`glueFrom_spec`, `rowSplines_spec`): the seven
   primitives `G₁, G₂, G₃, G₈, H₄, H₇, H₉` glue with matching value and derivative across every
   knot `a_k = u_k / 20`, vanish at the required boundary endpoints, and satisfy polynomial growth
   bounds of degree `4`.
3. **Pointwise majorant soundness** (`pointwise_majorant_le`): on every finite segment
   `[a_k, a_{k+1}]` and on the tail `[a_K, ∞)`, combining the `3 × 3` `(DF, Dτ, Dη)` Gram cone
   (`eval_gram3_nonneg`), the Hessian-gradient and operator-norm cones (`eval_sigP_sq_le`,
   `eval_nuP_sq_le`, `eval_wEtaP_le`), and the Sylvester PSD completions (`quad2_nonneg`,
   `quad3_nonneg`, `quad4_nonneg`) yields `|F(x)| ≤ BasePoly(x) + ∑_{j} Br_j(x)` everywhere on `ℝᵈ`.
4. **Gaussian Stein integration & multiaffine 4-corner envelope** (`chaos3SOSRow_sound`): the seven
   Malliavin–Stein brackets integrate to `0` (`chaos3_odd_bracket`, `chaos3_even_bracket`), and the
   exact moment formulas and sixth-order trace bounds of `Chaos3Moments.lean` reduce
   `gaussE d BasePoly < r.bound` to the four `(s_ep, θ) ∈ {sLo, sHi} × {0, 1}` Bernstein polynomial
   checks on `[r.xLo, 1]`.
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open Finset MeasureTheory MvPolynomial

namespace Grothe.Chaos.Third


noncomputable section

/-! ### Section 1: Strict pure-integer Bernstein soundness -/

private lemma pScalePow_length' (D : Int) (d : ℕ) (p : List Int) :
    (pScalePow D d p).length = d + 1 := by
  simp [pScalePow]

private lemma pTrimOK_pScalePow' (D : Int) (d : ℕ) (p : List Int) :
    pTrimOK d (pScalePow D d p) = true := by
  unfold pTrimOK
  rw [List.drop_eq_nil_of_le (by rw [pScalePow_length'])]
  rfl

private lemma evalInt_pScalePow' (D : Int) (d : ℕ) (p : List Int) (ht : pTrimOK d p = true)
    (hD : (D : ℝ) ≠ 0) (x : ℝ) :
    evalInt (pScalePow D d p) x = (D : ℝ) ^ d * evalInt p (x / (D : ℝ)) := by
  rw [evalInt_eq_sum, pScalePow_length', evalInt_eq_sum_of_trim ht, Finset.mul_sum]
  refine Finset.sum_congr rfl fun k hk ↦ ?_
  have hkd : k ≤ d := Nat.lt_succ_iff.1 (Finset.mem_range.1 hk)
  have hget : (pScalePow D d p).getD k 0 = p.getD k 0 * D ^ (d - k) := by
    have hlt : k < (pScalePow D d p).length := by
      rw [pScalePow_length']; exact Finset.mem_range.1 hk
    rw [List.getD_eq_getElem _ _ hlt]
    simp [pScalePow]
  rw [hget, Int.cast_mul, Int.cast_pow, div_pow]
  have hpow : (D : ℝ) ^ d = (D : ℝ) ^ (d - k) * (D : ℝ) ^ k := by
    rw [← pow_add, Nat.sub_add_cancel hkd]
  rw [hpow]
  field_simp [hD]

private lemma rat_mul_dvd_cast (q : ℚ) (D : ℕ) (hdvd : q.den ∣ D) :
    (((q * (D : ℚ)).num : Int) : ℝ) = (q : ℝ) * (D : ℝ) := by
  obtain ⟨k, hk⟩ := hdvd
  have hEq : q * (D : ℚ) = ((q.num * (k : Int) : Int) : ℚ) := by
    have hden0 : (q.den : ℚ) ≠ 0 := by exact_mod_cast q.den_ne_zero
    have hq : q * (q.den : ℚ) = (q.num : ℚ) := by
      conv_lhs => arg 1; rw [← Rat.num_div_den q]
      exact div_mul_cancel₀ _ hden0
    rw [hk]
    push_cast
    rw [← mul_assoc, hq]
  have hnum : (q * (D : ℚ)).num = q.num * (k : Int) := by
    rw [hEq]; exact Rat.num_intCast _
  rw [hnum]
  have hR : ((q * (D : ℚ) : ℚ) : ℝ) = (((q.num * (k : Int) : Int) : ℚ) : ℝ) :=
    congrArg ((↑) : ℚ → ℝ) hEq
  simpa using hR.symm

private lemma evalBern_pos_of_all_pos {b : List Int} (hb : b ≠ [])
    (hall : ∀ x ∈ b, 0 < x) {t : ℝ} (ht0 : 0 ≤ t) (ht1 : t ≤ 1) :
    0 < evalBern b t := by
  have hpos_len : 0 < b.length := List.length_pos_iff.2 hb
  have hterm_nn : ∀ m ∈ range b.length,
      0 ≤ (b.getD m 0 : ℝ) * bbasis (b.length - 1) m t := fun m hm ↦ by
    have hlt : m < b.length := Finset.mem_range.1 hm
    have hbm : (0 : ℝ) < (b.getD m 0 : ℝ) := by
      rw [List.getD_eq_getElem _ _ hlt]
      exact_mod_cast hall b[m] (List.getElem_mem hlt)
    have h1 : 0 ≤ 1 - t := sub_nonneg.2 ht1
    unfold bbasis
    exact mul_nonneg hbm.le
      (mul_nonneg (mul_nonneg (Nat.cast_nonneg _) (pow_nonneg ht0 _)) (pow_nonneg h1 _))
  unfold evalBern
  rcases ht1.eq_or_lt with rfl | ht_lt
  · refine Finset.sum_pos' hterm_nn ⟨b.length - 1, Finset.mem_range.2 (by omega), ?_⟩
    have hlt : b.length - 1 < b.length := by omega
    have hbm : (0 : ℝ) < (b.getD (b.length - 1) 0 : ℝ) := by
      rw [List.getD_eq_getElem _ _ hlt]
      exact_mod_cast hall b[b.length - 1] (List.getElem_mem hlt)
    unfold bbasis
    simp only [Nat.choose_self, Nat.cast_one, one_pow, mul_one, Nat.sub_self, pow_zero]
    linarith
  · refine Finset.sum_pos' hterm_nn ⟨0, Finset.mem_range.2 hpos_len, ?_⟩
    have hbm : (0 : ℝ) < (b.getD 0 0 : ℝ) := by
      rw [List.getD_eq_getElem _ _ hpos_len]
      exact_mod_cast hall b[0] (List.getElem_mem hpos_len)
    have h1 : 0 < 1 - t := sub_pos.2 ht_lt
    unfold bbasis
    simp only [Nat.choose_zero_right, Nat.cast_one, pow_zero, mul_one, one_mul, Nat.sub_zero]
    exact mul_pos hbm (pow_pos h1 _)

private lemma bernAutoStrictOK_nil : ∀ depth, bernAutoStrictOK depth [] = false
  | 0 => rfl
  | depth + 1 => by simp [bernAutoStrictOK, dcSplit, bernAutoStrictOK_nil depth]

theorem bernAutoStrictOK_sound : ∀ (depth : ℕ) (b : List Int),
    bernAutoStrictOK depth b = true → ∀ t : ℝ, 0 ≤ t → t ≤ 1 → 0 < evalBern b t
  | 0, b, hok, t, ht0, ht1 => by
    simp only [bernAutoStrictOK, Bool.and_eq_true, Bool.not_eq_true', List.isEmpty_eq_false_iff,
      List.all_eq_true, decide_eq_true_eq] at hok
    exact evalBern_pos_of_all_pos hok.1 hok.2 ht0 ht1
  | depth + 1, b, hok, t, ht0, ht1 => by
    simp only [bernAutoStrictOK, Bool.or_eq_true, Bool.and_eq_true, Bool.not_eq_true',
      List.isEmpty_eq_false_iff, List.all_eq_true, decide_eq_true_eq] at hok
    rcases hok with ⟨hb, hall⟩ | ⟨hl, hr⟩
    · exact evalBern_pos_of_all_pos hb hall ht0 ht1
    · have hb : b ≠ [] := by
        intro hnil
        rw [hnil, show (dcSplit []).1 = [] from rfl, bernAutoStrictOK_nil] at hl
        exact Bool.false_ne_true hl
      have hpow : (0 : ℝ) < (2 : ℝ) ^ (b.length - 1) := by positivity
      by_cases hhalf : t ≤ 1 / 2
      · have hval := bernAutoStrictOK_sound depth (dcSplit b).1 hl (2 * t)
          (by linarith) (by linarith)
        rw [evalBern_dcSplit_left hb (2 * t), show (2 * t) / 2 = t by ring] at hval
        exact (mul_pos_iff_of_pos_left hpow).1 hval
      · push Not at hhalf
        have hval := bernAutoStrictOK_sound depth (dcSplit b).2 hr (2 * t - 1)
          (by linarith) (by linarith)
        rw [evalBern_dcSplit_right hb (2 * t - 1), show (1 + (2 * t - 1)) / 2 = t by ring] at hval
        exact (mul_pos_iff_of_pos_left hpow).1 hval

theorem unitSegStrictOK_sound {d depth : ℕ} {p : List Int}
    (hok : unitSegStrictOK d p depth = true) {w : ℝ} (hw0 : 0 ≤ w) (hw1 : w ≤ 1) :
    0 < evalInt p w := by
  simp only [unitSegStrictOK, Bool.and_eq_true] at hok
  have hval := bernAutoStrictOK_sound depth _ hok.2 w hw0 hw1
  rw [evalBern_toBernSeg hok.1 0 1 w] at hval
  simp only [Int.cast_zero, Int.cast_one, one_mul, zero_add] at hval
  have hM : (0 : ℝ) < (lcmChoose d : ℝ) := by exact_mod_cast lcmChoose_pos d
  exact (mul_pos_iff_of_pos_left hM).1 hval

theorem rayIntStrictOK_sound {d depth : ℕ} {a w : Int} {p : List Int}
    (hok : rayIntStrictOK d a w p depth = true) {r : ℝ} (hr : (a : ℝ) ≤ r) :
    0 < evalInt p r := by
  simp only [rayIntStrictOK, Bool.and_eq_true, decide_eq_true_eq] at hok
  obtain ⟨⟨hw, htrim⟩, hbern⟩ := hok
  have hwR : (0 : ℝ) < (w : ℝ) := by exact_mod_cast hw
  have hden : 0 < r - (a : ℝ) + (w : ℝ) := by linarith
  set t : ℝ := (r - (a : ℝ)) / (r - (a : ℝ) + (w : ℝ))
  have ht0 : 0 ≤ t := div_nonneg (sub_nonneg.2 hr) hden.le
  have ht_lt : t < 1 := (div_lt_one hden).2 (by linarith)
  have hval := bernAutoStrictOK_sound depth _ hbern t ht0 ht_lt.le
  rw [evalBern_toBernRay htrim a w ht_lt.ne] at hval
  have h1t : 0 < 1 - t := sub_pos.2 ht_lt
  have harg : (a : ℝ) + (w : ℝ) * (t / (1 - t)) = r := by
    have h1t_eq : 1 - t = (w : ℝ) / (r - (a : ℝ) + (w : ℝ)) := by
      simp only [t]; field_simp [hden.ne']; ring
    rw [h1t_eq]
    simp only [t]
    field_simp [hden.ne', hwR.ne']
    ring
  rw [harg] at hval
  have hM : (0 : ℝ) < (lcmChoose d : ℝ) * (1 - t) ^ d :=
    mul_pos (by exact_mod_cast lcmChoose_pos d) (pow_pos h1t d)
  exact (mul_pos_iff_of_pos_left hM).1 hval

theorem segRatStrictOK_sound {d depth : ℕ} {lo hi : ℚ} {p : List Int}
    (hok : segRatStrictOK d lo hi p depth = true) {x : ℝ}
    (hlo : (lo : ℝ) ≤ x) (hhi : x ≤ (hi : ℝ)) :
    0 < evalInt p x := by
  simp only [segRatStrictOK, Bool.and_eq_true, decide_eq_true_eq] at hok
  obtain ⟨⟨hlh, htrim⟩, hbern⟩ := hok
  set D : ℕ := Nat.lcm lo.den hi.den
  have hDpos : 0 < D := Nat.lcm_pos lo.den_pos hi.den_pos
  have hDR : (0 : ℝ) < (D : ℝ) := by exact_mod_cast hDpos
  have haR : (((lo * (D : ℚ)).num : Int) : ℝ) = (lo : ℝ) * (D : ℝ) :=
    rat_mul_dvd_cast lo D (Nat.dvd_lcm_left _ _)
  have hhiR : (((hi * (D : ℚ)).num : Int) : ℝ) = (hi : ℝ) * (D : ℝ) :=
    rat_mul_dvd_cast hi D (Nat.dvd_lcm_right _ _)
  have hwR : ((((hi - lo) * (D : ℚ)).num : Int) : ℝ) = ((hi : ℝ) - (lo : ℝ)) * (D : ℝ) := by
    have hsub : (hi - lo) * (D : ℚ) = ((hi * (D : ℚ)).num - (lo * (D : ℚ)).num : Int) := by
      have h1 : hi * (D : ℚ) = ((hi * (D : ℚ)).num : ℚ) := by
        have hR' : ((hi * (D : ℚ) : ℚ) : ℝ) = (((hi * (D : ℚ)).num : Int) : ℝ) := by
          simpa using hhiR.symm
        exact_mod_cast hR'
      have h2 : lo * (D : ℚ) = ((lo * (D : ℚ)).num : ℚ) := by
        have hR' : ((lo * (D : ℚ) : ℚ) : ℝ) = (((lo * (D : ℚ)).num : Int) : ℝ) := by
          simpa using haR.symm
        exact_mod_cast hR'
      rw [sub_mul, h1, h2]; push_cast; rfl
    rw [hsub, Rat.num_intCast, Int.cast_sub, hhiR, haR]; ring
  have hltR : (lo : ℝ) < (hi : ℝ) := by exact_mod_cast hlh
  set t : ℝ := (x - (lo : ℝ)) / ((hi : ℝ) - (lo : ℝ))
  have ht0 : 0 ≤ t := div_nonneg (sub_nonneg.2 hlo) (sub_pos.2 hltR).le
  have ht1 : t ≤ 1 := (div_le_one (sub_pos.2 hltR)).2 (by linarith)
  have hval := bernAutoStrictOK_sound depth _ hbern t ht0 ht1
  rw [evalBern_toBernSeg (pTrimOK_pScalePow' (D : Int) d p) _ _ t] at hval
  have harg : (((lo * (D : ℚ)).num : Int) : ℝ)
      + ((((hi - lo) * (D : ℚ)).num : Int) : ℝ) * t = (D : ℝ) * x := by
    rw [haR, hwR]; simp only [t]; field_simp [(sub_pos.2 hltR).ne']; ring
  rw [harg, evalInt_pScalePow' (D : Int) d p htrim (by exact_mod_cast hDpos.ne'),
    Int.cast_natCast, mul_div_cancel_left₀ x hDR.ne'] at hval
  have hpos : (0 : ℝ) < (lcmChoose d : ℝ) * (D : ℝ) ^ d := by
    have hM : (0 : ℝ) < (lcmChoose d : ℝ) := by exact_mod_cast lcmChoose_pos d
    positivity
  exact (mul_pos_iff_of_pos_left hpos).1 (by linarith only [hval])

lemma evalInt_pSymDet3 (a00 a01 a02 a11 a12 a22 : List Int) (x : ℝ) :
    evalInt (pSymDet3 a00 a01 a02 a11 a12 a22) x =
      symDet3 (evalInt a00 x) (evalInt a01 x) (evalInt a02 x)
        (evalInt a11 x) (evalInt a12 x) (evalInt a22 x) := by
  simp only [pSymDet3, symDet3, evalInt_add, evalInt_sub, evalInt_mul]
  ring

lemma evalInt_pSymDet4 (a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 : List Int) (x : ℝ) :
    evalInt (pSymDet4 a00 a01 a02 a03 a11 a12 a13 a22 a23 a33) x =
      symDet4 (evalInt a00 x) (evalInt a01 x) (evalInt a02 x) (evalInt a03 x)
        (evalInt a11 x) (evalInt a12 x) (evalInt a13 x)
        (evalInt a22 x) (evalInt a23 x) (evalInt a33 x) := by
  simp only [pSymDet4, symDet4, evalInt_add, evalInt_sub, evalInt_mul]
  ring

set_option allowUnsafeReducibility true in
attribute [local irreducible]
  bernAutoStrictOK unitSegStrictOK rayIntStrictOK segRatStrictOK pSymDet3 pSymDet4

/-! ### Section 2: `prefixSums` and piecewise-polynomial `C¹` spline gluing -/

lemma prefixSumsAux_length : ∀ (acc : Int) (ds : List Int),
    (prefixSumsAux acc ds).length = ds.length + 1
  | _, [] => rfl
  | acc, d :: ds => by simp [prefixSumsAux, prefixSumsAux_length (acc + d) ds]

lemma prefixSumsAux_getD_zero (acc : Int) (ds : List Int) :
    (prefixSumsAux acc ds).getD 0 0 = acc := by
  cases ds <;> rfl

lemma prefixSumsAux_getD_succ : ∀ (acc : Int) (ds : List Int) (k : ℕ), k < ds.length →
    (prefixSumsAux acc ds).getD (k + 1) 0
      = (prefixSumsAux acc ds).getD k 0 + ds.getD k 0
  | _, [], _, hk => absurd hk (Nat.not_lt_zero _)
  | acc, d :: ds, 0, _ => by cases ds <;> rfl
  | acc, d :: ds, k + 1, hk => by
    simp only [List.length_cons] at hk
    simp only [prefixSumsAux, List.getD_cons_succ]
    exact prefixSumsAux_getD_succ (acc + d) ds k (by omega)

lemma prefixSums_getD_zero (ds : List Int) : (prefixSums ds).getD 0 0 = 0 :=
  prefixSumsAux_getD_zero 0 ds

lemma prefixSums_getD_succ {ds : List Int} {k : ℕ} (hk : k < ds.length) :
    (prefixSums ds).getD (k + 1) 0 = (prefixSums ds).getD k 0 + ds.getD k 0 :=
  prefixSumsAux_getD_succ 0 ds k hk

lemma hKnots240_getD_succ (knots : List ℕ) (psi : List Int) (K : ℕ) {k : ℕ} (hk : k < K) :
    (hKnots240 knots psi K).getD (k + 1) 0
      = (hKnots240 knots psi K).getD k 0 + (trapDeltas240 knots psi K).getD k 0 := by
  unfold hKnots240
  set ps := prefixSums (trapDeltas240 knots psi K)
  have hlen : ps.length = K + 1 := by
    simp [ps, prefixSums, prefixSumsAux_length, trapDeltas240]
  have hk0 : k < ps.length := by omega
  have hk1 : k + 1 < ps.length := by omega
  have hm0 : (ps.map (· - ps.getD K 0)).getD k 0 = ps.getD k 0 - ps.getD K 0 := by
    rw [List.getD_eq_getElem _ _ (by simp [hk0]), List.getD_eq_getElem _ _ hk0]; simp
  have hm1 : (ps.map (· - ps.getD K 0)).getD (k + 1) 0 = ps.getD (k + 1) 0 - ps.getD K 0 := by
    rw [List.getD_eq_getElem _ _ (by simp [hk1]), List.getD_eq_getElem _ _ hk1]; simp
  rw [hm0, hm1, prefixSums_getD_succ (by simp [trapDeltas240, hk])]
  ring

lemma hKnots240_getD_end (knots : List ℕ) (psi : List Int) (K : ℕ) :
    (hKnots240 knots psi K).getD K 0 = 0 := by
  dsimp only [hKnots240]
  set ps := prefixSums (trapDeltas240 knots psi K)
  have hK : K < ps.length := by
    simp [ps, prefixSums, prefixSumsAux_length, trapDeltas240]
  have hm : (ps.map (· - ps.getD K 0)).getD K 0 = ps[K] - ps.getD K 0 := by
    rw [List.getD_eq_getElem _ _ (by simp [hK]), List.getElem_map]
  rw [hm, List.getD_eq_getElem _ _ hK, sub_self]

/-- Right-to-left piecewise spline gluing over `m` pieces starting at `K - m`. -/
def glueFrom (a : ℕ → ℝ) (P : ℕ → ℝ → ℝ) (K : ℕ) : ℕ → ℝ → ℝ
  | 0, t => P K t
  | m + 1, t =>
    let k := K - (m + 1)
    if t < a (k + 1) then P k t else glueFrom a P K m t

private lemma mono_of_step {a : ℕ → ℝ} {K : ℕ} (ha : ∀ i < K, a i < a (i + 1)) :
    ∀ {i j : ℕ}, i ≤ j → j ≤ K → a i ≤ a j
  | i, j, hij, hj => by
    induction j, hij using Nat.le_induction with
    | base => exact le_rfl
    | succ l _ ihl => exact (ihl (by omega)).trans (ha l (by omega)).le

lemma glueFrom_deriv_and_val (a : ℕ → ℝ) (P P' : ℕ → ℝ → ℝ) (K : ℕ)
    (ha : ∀ k < K, a k < a (k + 1))
    (hd : ∀ k ≤ K, ∀ t, HasDerivAt (P k) (P' k t) t)
    (hv_match : ∀ k < K, P k (a (k + 1)) = P (k + 1) (a (k + 1)))
    (hd_match : ∀ k < K, P' k (a (k + 1)) = P' (k + 1) (a (k + 1))) :
    ∀ m ≤ K,
      (∀ t, HasDerivAt (glueFrom a P K m) (glueFrom a P' K m t) t) ∧
      glueFrom a P K m (a (K - m)) = P (K - m) (a (K - m)) ∧
      glueFrom a P' K m (a (K - m)) = P' (K - m) (a (K - m)) ∧
      (∀ k, K - m ≤ k → k < K → ∀ t, a k ≤ t → t ≤ a (k + 1) →
        glueFrom a P K m t = P k t ∧ glueFrom a P' K m t = P' k t) ∧
      (∀ t, a K ≤ t → glueFrom a P K m t = P K t ∧ glueFrom a P' K m t = P' K t)
  | 0, _ => by
    dsimp only [glueFrom, Nat.sub_zero]
    refine ⟨hd K le_rfl, rfl, rfl, fun k hk1 hk2 ↦ absurd hk2 (not_lt.2 hk1), fun _ _ ↦ ⟨rfl, rfl⟩⟩
  | m + 1, hm => by
    obtain ⟨ih_d, ih_v0, ih_d0, ih_seg, ih_tail⟩ :=
      glueFrom_deriv_and_val a P P' K ha hd hv_match hd_match m (by omega)
    set k0 := K - (m + 1)
    have hk0_lt : k0 < K := by omega
    have hk0_succ : K - m = k0 + 1 := by omega
    rw [hk0_succ] at ih_v0 ih_d0 ih_seg
    have hv_knot : P k0 (a (k0 + 1)) = glueFrom a P K m (a (k0 + 1)) :=
      (hv_match k0 hk0_lt).trans ih_v0.symm
    have hd_knot : P' k0 (a (k0 + 1)) = glueFrom a P' K m (a (k0 + 1)) :=
      (hd_match k0 hk0_lt).trans ih_d0.symm
    have hderiv : ∀ t, HasDerivAt (glueFrom a P K (m + 1)) (glueFrom a P' K (m + 1) t) t :=
      fun t ↦ hasDerivAt_glue (a (k0 + 1)) (hd k0 hk0_lt.le) ih_d hv_knot hd_knot t
    have hak0 : a k0 < a (k0 + 1) := ha k0 hk0_lt
    have hv_at : glueFrom a P K (m + 1) (a k0) = P k0 (a k0) := by
      change (if a k0 < a (k0 + 1) then P k0 (a k0) else _) = _; simp [hak0]
    have hd_at : glueFrom a P' K (m + 1) (a k0) = P' k0 (a k0) := by
      change (if a k0 < a (k0 + 1) then P' k0 (a k0) else _) = _; simp [hak0]
    refine ⟨hderiv, hv_at, hd_at, fun k hk_ge hk_lt t hlo hhi ↦ ?_, fun t htK ↦ ?_⟩
    · by_cases hkeq : k = k0
      · subst hkeq
        change ((if t < a (k0 + 1) then P k0 t else glueFrom a P K m t) = P k0 t) ∧
          ((if t < a (k0 + 1) then P' k0 t else glueFrom a P' K m t) = P' k0 t)
        rcases hhi.lt_or_eq with hlt | rfl
        · simp [hlt]
        · simp [hv_knot.symm, hd_knot.symm]
      · have hk_ge' : k0 + 1 ≤ k := by omega
        have hmono : a (k0 + 1) ≤ a k := mono_of_step ha hk_ge' hk_lt.le
        have hnot_lt : ¬ t < a (k0 + 1) := not_lt.2 (hmono.trans hlo)
        change ((if t < a (k0 + 1) then P k0 t else glueFrom a P K m t) = P k t) ∧
          ((if t < a (k0 + 1) then P' k0 t else glueFrom a P' K m t) = P' k t)
        simp only [hnot_lt, ↓reduceIte]
        exact ih_seg k hk_ge' hk_lt t hlo hhi
    · have hmono : a (k0 + 1) ≤ a K := mono_of_step ha hk0_lt le_rfl
      have hnot_lt : ¬ t < a (k0 + 1) := not_lt.2 (hmono.trans htK)
      change ((if t < a (k0 + 1) then P k0 t else glueFrom a P K m t) = P K t) ∧
        ((if t < a (k0 + 1) then P' k0 t else glueFrom a P' K m t) = P' K t)
      simp only [hnot_lt, ↓reduceIte]
      exact ih_tail t htK

lemma glueFrom_polyBound (a : ℕ → ℝ) (P : ℕ → ℝ → ℝ) (K : ℕ)
    (hb : ∀ k ≤ K, ∃ M ≥ 0, ∀ t : ℝ, |P k t| ≤ M * (1 + t ^ 4)) :
    ∀ m ≤ K, ∃ M ≥ 0, ∀ t : ℝ, |glueFrom a P K m t| ≤ M * (1 + t ^ 4)
  | 0, _ => hb K le_rfl
  | m + 1, hm => by
    obtain ⟨M1, hM1, hb1⟩ := hb (K - (m + 1)) (by omega)
    obtain ⟨M2, hM2, hb2⟩ := glueFrom_polyBound a P K hb m (by omega)
    refine ⟨M1 + M2, add_nonneg hM1 hM2, fun t ↦ ?_⟩
    simp only [glueFrom]
    have h1t : 0 ≤ 1 + t ^ 4 := by positivity
    split_ifs
    · exact (hb1 t).trans (by nlinarith)
    · exact (hb2 t).trans (by nlinarith)

private lemma one_add_abs_pow4_le (t : ℝ) : (1 + |t|) ^ 4 ≤ 8 * (1 + t ^ 4) := by
  have hsq : |t| ^ 2 = t ^ 2 := sq_abs t
  have h4 : |t| ^ 4 = t ^ 4 := by rw [show (4 : ℕ) = 2 * 2 from rfl, pow_mul, hsq, ← pow_mul]
  have hid : 8 * (1 + t ^ 4) - (1 + |t|) ^ 4
      = (|t| - 1) ^ 2 * (7 * |t| ^ 2 + 10 * |t| + 7) := by
    nlinarith [hsq, h4]
  nlinarith [sq_nonneg (|t| - 1), sq_nonneg |t|, abs_nonneg t]

private lemma evalInt_deg4_bound (c0 c1 c2 c3 c4 : Int) (u0 h : ℝ) (hh : 0 < h) :
    ∃ M ≥ 0, ∀ t : ℝ,
      |evalInt [c0, c1, c2, c3, c4] ((t - u0) / h)| ≤ M * (1 + t ^ 4) := by
  set B : ℝ := (1 + |u0|) / h
  have hB : 0 ≤ B := div_nonneg (by positivity) hh.le
  set Bmax : ℝ := 1 + B
  have hBmax1 : 1 ≤ Bmax := by simp [Bmax]; positivity
  set Csum : ℝ := |(c0 : ℝ)| + |(c1 : ℝ)| + |(c2 : ℝ)| + |(c3 : ℝ)| + |(c4 : ℝ)|
  refine ⟨8 * Csum * Bmax ^ 4, by positivity, fun t ↦ ?_⟩
  set w := (t - u0) / h
  have hw_le : |w| ≤ Bmax * (1 + |t|) := by
    have h1 : |t - u0| ≤ (1 + |u0|) * (1 + |t|) :=
      (abs_sub _ _).trans (by nlinarith [abs_nonneg t, abs_nonneg u0])
    have h2 : |w| = |t - u0| / h := by simp [w, abs_div, abs_of_pos hh]
    rw [h2, div_le_iff₀ hh]
    have hhB : B * (1 + |t|) * h = (1 + |u0|) * (1 + |t|) := by
      simp only [B]; field_simp [hh.ne']
    have hBB : B * (1 + |t|) * h ≤ Bmax * (1 + |t|) * h := by
      simp only [Bmax]; nlinarith [abs_nonneg t, hh.le]
    linarith
  have h1t : 1 ≤ 1 + |t| := by linarith [abs_nonneg t]
  have hw_pow : ∀ j ≤ 4, |w| ^ j ≤ Bmax ^ 4 * (1 + |t|) ^ 4 := fun j hj ↦ by
    have hj_le : |w| ^ j ≤ (Bmax * (1 + |t|)) ^ j := pow_le_pow_left₀ (abs_nonneg w) hw_le j
    rw [mul_pow] at hj_le
    exact hj_le.trans (mul_le_mul (pow_le_pow_right₀ hBmax1 hj)
      (pow_le_pow_right₀ h1t hj) (by positivity) (by positivity))
  have hw1 : |w| ≤ Bmax ^ 4 * (1 + |t|) ^ 4 := by simpa using hw_pow 1 (by omega)
  have hw2 : |w| ^ 2 ≤ Bmax ^ 4 * (1 + |t|) ^ 4 := hw_pow 2 (by omega)
  have hw3 : |w| ^ 3 ≤ Bmax ^ 4 * (1 + |t|) ^ 4 := hw_pow 3 (by omega)
  have hw4 : |w| ^ 4 ≤ Bmax ^ 4 * (1 + |t|) ^ 4 := hw_pow 4 (by omega)
  have heval : evalInt [c0, c1, c2, c3, c4] w
      = (c0 : ℝ) + (c1 : ℝ) * w + (c2 : ℝ) * w ^ 2 + (c3 : ℝ) * w ^ 3 + (c4 : ℝ) * w ^ 4 := by
    simp [evalInt]; ring
  rw [heval]
  have htri : |(c0 : ℝ) + (c1 : ℝ) * w + (c2 : ℝ) * w ^ 2 + (c3 : ℝ) * w ^ 3
        + (c4 : ℝ) * w ^ 4|
      ≤ |(c0 : ℝ)| + |(c1 : ℝ)| * |w| + |(c2 : ℝ)| * |w| ^ 2
        + |(c3 : ℝ)| * |w| ^ 3 + |(c4 : ℝ)| * |w| ^ 4 := by
    have a1 := abs_add_le ((c0 : ℝ) + (c1 : ℝ) * w + (c2 : ℝ) * w ^ 2 + (c3 : ℝ) * w ^ 3)
      ((c4 : ℝ) * w ^ 4)
    have a2 := abs_add_le ((c0 : ℝ) + (c1 : ℝ) * w + (c2 : ℝ) * w ^ 2) ((c3 : ℝ) * w ^ 3)
    have a3 := abs_add_le ((c0 : ℝ) + (c1 : ℝ) * w) ((c2 : ℝ) * w ^ 2)
    have a4 := abs_add_le (c0 : ℝ) ((c1 : ℝ) * w)
    rw [abs_mul, abs_pow] at a1 a2 a3
    rw [abs_mul] at a4
    linarith
  have h1B : 1 ≤ Bmax ^ 4 * (1 + |t|) ^ 4 := by simpa using hw_pow 0 (by omega)
  have hstep : |(c0 : ℝ)| + |(c1 : ℝ)| * |w| + |(c2 : ℝ)| * |w| ^ 2
        + |(c3 : ℝ)| * |w| ^ 3 + |(c4 : ℝ)| * |w| ^ 4
      ≤ Csum * (Bmax ^ 4 * (1 + |t|) ^ 4) := by
    simp only [Csum]; nlinarith [abs_nonneg (c0 : ℝ), abs_nonneg (c1 : ℝ),
      abs_nonneg (c2 : ℝ), abs_nonneg (c3 : ℝ), abs_nonneg (c4 : ℝ)]
  have h8 := one_add_abs_pow4_le t
  have hCB : 0 ≤ Csum * Bmax ^ 4 := by positivity
  exact htri.trans (hstep.trans (by nlinarith))

private lemma hasDerivAt_prim240 (g0 p0 p1 p2 p3 dk : Int) (u0 kdR : ℝ)
    (hdk : (dk : ℝ) ≠ 0) (hkd : kdR ≠ 0) (t : ℝ) :
    HasDerivAt
      (fun y ↦ (1 / (240 * kdR))
        * evalInt [g0, 12 * dk * p0, 6 * dk * p1, 4 * dk * p2, 3 * dk * p3]
            ((y - u0) / ((dk : ℝ) / 20)))
      ((1 / kdR) * evalInt [p0, p1, p2, p3] ((t - u0) / ((dk : ℝ) / 20))) t := by
  set h : ℝ := (dk : ℝ) / 20
  have hh : h ≠ 0 := div_ne_zero hdk (by norm_num)
  set w : ℝ → ℝ := fun y ↦ (y - u0) / h
  have hw : HasDerivAt w (1 / h) t := by
    have h1 := ((hasDerivAt_id' t).sub_const u0).div_const h
    simpa [w, div_eq_mul_inv] using h1
  have hpoly : ∀ x : ℝ, HasDerivAt
      (fun z : ℝ ↦ (g0 : ℝ) + (12 * (dk : ℝ) * (p0 : ℝ)) * z
        + (6 * (dk : ℝ) * (p1 : ℝ)) * z ^ 2 + (4 * (dk : ℝ) * (p2 : ℝ)) * z ^ 3
        + (3 * (dk : ℝ) * (p3 : ℝ)) * z ^ 4)
      ((12 * (dk : ℝ) * (p0 : ℝ)) + 2 * (6 * (dk : ℝ) * (p1 : ℝ)) * x
        + 3 * (4 * (dk : ℝ) * (p2 : ℝ)) * x ^ 2
        + 4 * (3 * (dk : ℝ) * (p3 : ℝ)) * x ^ 3) x := fun x ↦ by
    have d1 := ((hasDerivAt_id' x).const_mul (12 * (dk : ℝ) * (p0 : ℝ))).const_add (g0 : ℝ)
    have d2 := (hasDerivAt_pow 2 x).const_mul (6 * (dk : ℝ) * (p1 : ℝ))
    have d3 := (hasDerivAt_pow 3 x).const_mul (4 * (dk : ℝ) * (p2 : ℝ))
    have d4 := (hasDerivAt_pow 4 x).const_mul (3 * (dk : ℝ) * (p3 : ℝ))
    exact (((d1.add d2).add d3).add d4).congr_deriv (by ring)
  have hcomp := ((hpoly (w t)).comp t hw).const_mul (1 / (240 * kdR))
  refine (hcomp.congr_of_eventuallyEq (Filter.Eventually.of_forall fun y ↦ ?_)).congr_deriv ?_
  · dsimp only [Function.comp_apply]
    simp only [evalInt_cons, evalInt_nil, Int.cast_mul, Int.cast_ofNat]
    ring
  · simp only [evalInt_cons, evalInt_nil, w, h]
    field_simp [hdk, hkd]
    ring

/-! ### Section 3: Zero-square-root sub-cone nonnegativity helpers -/

private lemma cone_B_nonneg {ae lb t2 η σr τ : ℝ} (hae : 0 < ae)
    (hd : 0 < 2 * ae * t2 - 3 * lb ^ 2) (hη : 0 ≤ η) (hσ : σr ^ 2 ≤ 6 * τ ^ 2 * η) :
    0 ≤ ae * η + lb * σr + t2 * τ ^ 2 := by
  have ht2 : 0 < t2 := by nlinarith [sq_nonneg lb]
  set S := ae * η + t2 * τ ^ 2
  have hS : 0 ≤ S := by positivity
  have hsq : (lb * σr) ^ 2 ≤ S ^ 2 := by
    have hτ2η : 0 ≤ τ ^ 2 * η := mul_nonneg (sq_nonneg τ) hη
    nlinarith [sq_nonneg (ae * η - t2 * τ ^ 2), mul_nonneg (sq_nonneg lb) (sub_nonneg.2 hσ)]
  nlinarith [sq_nonneg (S + lb * σr)]

private lemma cone_nu0_nonneg {lam l c0 ν : ℝ} (hlam : 0 < lam)
    (hd : 0 < 4 * lam * c0 - l ^ 2) :
    0 ≤ lam * ν ^ 2 + l * ν + c0 := by
  have hid : 4 * lam * (lam * ν ^ 2 + l * ν + c0)
      = (2 * lam * ν + l) ^ 2 + (4 * lam * c0 - l ^ 2) := by ring
  have hnn : 0 ≤ 4 * lam * (lam * ν ^ 2 + l * ν + c0) := by
    rw [hid]; positivity
  exact nonneg_of_mul_nonneg_right hnn (by positivity)

private lemma cone_op_nonneg {sm alpha l opc τ η ν : ℝ} (hsm : 0 < sm) (hal : 0 < alpha)
    (hd : 0 < 4 * alpha * opc - l ^ 2) (hτ : 0 ≤ τ) (hη : 0 ≤ η)
    (hν : ν ^ 2 ≤ 3 * sm * τ * η) :
    0 ≤ (3 * sm * alpha) * (τ * η) + l * ν + opc := by
  have hopc : 0 < opc := by nlinarith [sq_nonneg l]
  set S := (3 * sm * alpha) * (τ * η) + opc
  have hS : 0 ≤ S := by positivity
  have hsq : (l * ν) ^ 2 ≤ S ^ 2 := by
    have hsm_nn : 0 ≤ 3 * sm * (τ * η) := by positivity
    nlinarith [sq_nonneg ((3 * sm * alpha) * (τ * η) - opc),
      mul_nonneg hd.le hsm_nn, mul_nonneg (sq_nonneg l) (sub_nonneg.2 hν)]
  nlinarith [sq_nonneg (S + l * ν)]

private lemma cone_nu1_nonneg {sm alpha1 L1 c1 τ η ν : ℝ} (hsm : 0 < sm) (hal : 0 < alpha1)
    (hd : 0 < 4 * alpha1 * c1 - L1 ^ 2) (hτ : 0 ≤ τ) (hη : 0 ≤ η)
    (hν : ν ^ 2 ≤ 3 * sm * τ * η) :
    0 ≤ (3 * sm * alpha1) * (η * (η - 1) ^ 2) + L1 * ((η - 1) * ν) + c1 * τ := by
  have hc1 : 0 < c1 := by nlinarith [sq_nonneg L1]
  set S := (3 * sm * alpha1) * (η * (η - 1) ^ 2) + c1 * τ
  have hS : 0 ≤ S := by positivity
  have hsq : (L1 * ((η - 1) * ν)) ^ 2 ≤ S ^ 2 := by
    have hfac : 0 ≤ 3 * sm * τ * η * (η - 1) ^ 2 := by positivity
    have hν' : ((η - 1) * ν) ^ 2 ≤ 3 * sm * τ * η * (η - 1) ^ 2 := by
      nlinarith [mul_nonneg (sub_nonneg.2 hν) (sq_nonneg (η - 1))]
    nlinarith [sq_nonneg ((3 * sm * alpha1) * (η * (η - 1) ^ 2) - c1 * τ),
      mul_nonneg hd.le hfac, mul_nonneg (sq_nonneg L1) (sub_nonneg.2 hν')]
  nlinarith [sq_nonneg (S + L1 * ((η - 1) * ν))]

/-! ### Section 4: Row spline functions and `C¹` / growth properties -/

/-- Real knot `a_k = u_k / 20` of a certificate row. -/
def rowKnot (r : Chaos3SOSRow) (k : ℕ) : ℝ :=
  (r.knots.getD k 0 : ℝ) / 20

/-- Local unit coordinate `w = (t - a_k) / (a_{k+1} - a_k)` on segment `k`. -/
def rowW (r : Chaos3SOSRow) (k : ℕ) (t : ℝ) : ℝ :=
  (t - rowKnot r k) /
    ((((r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int) : Int) : ℝ) / 20)

/-- Raw integer polynomial coefficients `[c0, c1, c2, c3]` of `kden * φ₁` in `w` on segment `k`. -/
def rowP1Raw (r : Chaos3SOSRow) (k : ℕ) : List Int :=
  pAdd [r.phi1.getD k 0, r.phi1.getD (k + 1) 0 - r.phi1.getD k 0]
    (pAdd (pScale (r.phi1B2.getD k 0) [0, 1, -1])
          (pScale (r.phi1B3.getD k 0) [0, -1, 3, -2]))

/-- Piece `k` (`k ≤ K`) of `G₁` and its derivative `φ₁`. -/
def rowG1Piece (r : Chaos3SOSRow) (g1Kn : List Int) (K k : ℕ) (t : ℝ) : ℝ :=
  let kdR : ℝ := (r.kden : ℝ)
  if k < K then
    let dk : Int := (r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int)
    let p := rowP1Raw r k
    (1 / (240 * kdR)) *
      evalInt [g1Kn.getD k 0, 12 * dk * p.getD 0 0, 6 * dk * p.getD 1 0,
               4 * dk * p.getD 2 0, 3 * dk * p.getD 3 0] (rowW r k t)
  else
    (g1Kn.getD K 0 : ℝ) / (240 * kdR) + (r.phi1.getD K 0 : ℝ) / kdR * (t - rowKnot r K)

def rowPhi1Piece (r : Chaos3SOSRow) (K k : ℕ) (t : ℝ) : ℝ :=
  let kdR : ℝ := (r.kden : ℝ)
  if k < K then
    let p := rowP1Raw r k
    (1 / kdR) * evalInt [p.getD 0 0, p.getD 1 0, p.getD 2 0, p.getD 3 0] (rowW r k t)
  else
    (r.phi1.getD K 0 : ℝ) / kdR

/-- Piece `k` (`k ≤ K`) of a compactly-supported quadratic primitive (`G₂, G₃, G₈, H₄, H₇, H₉`)
and its piecewise-linear derivative (`φ₂, φ₃, φ₈, ψ₄, ψ₇, ψ₉`). -/
def rowLinPrimPiece (r : Chaos3SOSRow) (gKn arr : List Int) (K k : ℕ) (t : ℝ) : ℝ :=
  let kdR : ℝ := (r.kden : ℝ)
  if k < K then
    let dk : Int := (r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int)
    let p0 : Int := arr.getD k 0
    let p1 : Int := arr.getD (k + 1) 0 - p0
    (1 / (240 * kdR)) *
      evalInt [gKn.getD k 0, 12 * dk * p0, 6 * dk * p1, 0, 0] (rowW r k t)
  else 0

def rowLinDerivPiece (r : Chaos3SOSRow) (arr : List Int) (K k : ℕ) (t : ℝ) : ℝ :=
  let kdR : ℝ := (r.kden : ℝ)
  if k < K then
    let p0 : Int := arr.getD k 0
    let p1 : Int := arr.getD (k + 1) 0 - p0
    (1 / kdR) * evalInt [p0, p1, 0, 0] (rowW r k t)
  else 0

/-- Bundled `C¹` and degree-4 growth specification for a glued spline pair `(G, φ)`. -/
structure SplineSpec (r : Chaos3SOSRow) (K : ℕ) (G φ : ℝ → ℝ) (P P' : ℕ → ℝ → ℝ) : Prop where
  deriv : ∀ t, HasDerivAt G (φ t) t
  seg : ∀ k < K, ∀ t, rowKnot r k ≤ t → t ≤ rowKnot r (k + 1) →
    G t = P k t ∧ φ t = P' k t
  tail : ∀ t, rowKnot r K ≤ t → G t = P K t ∧ φ t = P' K t
  bound : ∃ M ≥ 0, (∀ t, |G t| ≤ M * (1 + t ^ 4)) ∧ (∀ t, |φ t| ≤ M * (1 + t ^ 4))

private lemma rowW_at_left (r : Chaos3SOSRow) (k : ℕ) :
    rowW r k (rowKnot r k) = 0 := by
  simp [rowW]

private lemma rowW_at_right (r : Chaos3SOSRow) {k : ℕ}
    (hk : r.knots.getD k 0 < r.knots.getD (k + 1) 0) :
    rowW r k (rowKnot r (k + 1)) = 1 := by
  unfold rowW rowKnot
  have hlt : (r.knots.getD k 0 : ℝ) < (r.knots.getD (k + 1) 0 : ℝ) := by exact_mod_cast hk
  have hsub : (((r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int) : Int) : ℝ)
      = (r.knots.getD (k + 1) 0 : ℝ) - (r.knots.getD k 0 : ℝ) := by push_cast; ring
  rw [hsub]
  have hne : ((r.knots.getD (k + 1) 0 : ℝ) - (r.knots.getD k 0 : ℝ)) / 20 ≠ 0 :=
    div_ne_zero (sub_pos.2 hlt).ne' (by norm_num)
  have hnum : (r.knots.getD (k + 1) 0 : ℝ) / 20 - (r.knots.getD k 0 : ℝ) / 20
      = ((r.knots.getD (k + 1) 0 : ℝ) - (r.knots.getD k 0 : ℝ)) / 20 := by ring
  rw [hnum, div_self hne]

private lemma rowP1Raw_props (r : Chaos3SOSRow) (k : ℕ) :
    let p := rowP1Raw r k
    p.getD 0 0 = r.phi1.getD k 0 ∧
    p.getD 0 0 + p.getD 1 0 + p.getD 2 0 + p.getD 3 0 = r.phi1.getD (k + 1) 0 ∧
    12 * p.getD 0 0 + 6 * p.getD 1 0 + 4 * p.getD 2 0 + 3 * p.getD 3 0
      = 6 * (r.phi1.getD k 0 + r.phi1.getD (k + 1) 0) + 2 * r.phi1B2.getD k 0 ∧
    evalInt p = evalInt [p.getD 0 0, p.getD 1 0, p.getD 2 0, p.getD 3 0] := by
  dsimp only [rowP1Raw, pAdd, pScale, List.map]
  simp only [List.getD_cons_zero, List.getD_cons_succ]
  refine ⟨by ring, by ring, by ring, trivial⟩

private lemma qScaleInt_cast (q : ℚ) (D : ℕ) (hdvd : q.den ∣ D) :
    (qScaleInt D q : ℝ) = (q : ℝ) * (D : ℝ) :=
  rat_mul_dvd_cast q D hdvd

set_option allowUnsafeReducibility true in
attribute [local irreducible] pAdd pSub pMul pScale qScaleInt

private lemma rowG1_splineSpec (r : Chaos3SOSRow) (g1Kn : List Int) (K : ℕ)
    (hg1 : g1Kn = prefixSums (g1Deltas240 r.knots r.phi1 r.phi1B2 K)) (hkd : 0 < r.kden)
    (hknots : ∀ k < K, r.knots.getD k 0 < r.knots.getD (k + 1) 0) :
    SplineSpec r K
      (glueFrom (rowKnot r) (rowG1Piece r g1Kn K) K K)
      (glueFrom (rowKnot r) (rowPhi1Piece r K) K K)
      (rowG1Piece r g1Kn K) (rowPhi1Piece r K) := by
  have hkdR : (0 : ℝ) < (r.kden : ℝ) := by exact_mod_cast hkd
  have ha : ∀ k < K, rowKnot r k < rowKnot r (k + 1) := fun k hk ↦ by
    unfold rowKnot
    have hlt : (r.knots.getD k 0 : ℝ) < (r.knots.getD (k + 1) 0 : ℝ) :=
      by exact_mod_cast hknots k hk
    linarith
  have hd : ∀ k ≤ K, ∀ t, HasDerivAt (rowG1Piece r g1Kn K k) (rowPhi1Piece r K k t) t := by
    intro k hk t
    unfold rowG1Piece rowPhi1Piece
    by_cases hlt : k < K
    · simp only [hlt, ↓reduceIte]
      have hdk_pos : (0 : Int) < (r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int) := by
        have := hknots k hlt; omega
      have hdk_ne : (((r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int) : Int) : ℝ) ≠ 0 :=
        by exact_mod_cast hdk_pos.ne'
      exact hasDerivAt_prim240 _ _ _ _ _ _ (rowKnot r k) (r.kden : ℝ) hdk_ne hkdR.ne' t
    · simp only [hlt, ↓reduceIte]
      have h1 := (((hasDerivAt_id' t).sub_const (rowKnot r K)).const_mul
        ((r.phi1.getD K 0 : ℝ) / (r.kden : ℝ))).const_add
        ((g1Kn.getD K 0 : ℝ) / (240 * (r.kden : ℝ)))
      exact h1.congr_deriv (by ring)
  have hv_match : ∀ k < K,
      rowG1Piece r g1Kn K k (rowKnot r (k + 1))
        = rowG1Piece r g1Kn K (k + 1) (rowKnot r (k + 1)) := fun k hk ↦ by
    have hw1 := rowW_at_right r (hknots k hk)
    obtain ⟨_, _, hp_int, _⟩ := rowP1Raw_props r k
    have hg_step : g1Kn.getD (k + 1) 0 = g1Kn.getD k 0
        + (6 * (r.phi1.getD k 0 + r.phi1.getD (k + 1) 0) + 2 * r.phi1B2.getD k 0)
            * ((r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int)) := by
      rw [hg1, prefixSums_getD_succ (by simp [g1Deltas240, hk])]
      have hget : (g1Deltas240 r.knots r.phi1 r.phi1B2 K).getD k 0
          = (6 * (r.phi1.getD k 0 + r.phi1.getD (k + 1) 0) + 2 * r.phi1B2.getD k 0)
              * ((r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int)) := by
        rw [List.getD_eq_getElem _ _ (by simp [g1Deltas240, hk])]
        simp [g1Deltas240]
      rw [hget]
    unfold rowG1Piece
    simp only [hk, ↓reduceIte, hw1]
    by_cases hk1 : k + 1 < K
    · simp only [hk1, ↓reduceIte, rowW_at_left]
      simp only [evalInt_cons, evalInt_nil, mul_zero, add_zero]
      have hsum : (g1Kn.getD k 0 : ℝ)
          + ((12 * ((r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int))
              * (rowP1Raw r k).getD 0 0 : Int) : ℝ)
          + ((6 * ((r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int))
              * (rowP1Raw r k).getD 1 0 : Int) : ℝ)
          + ((4 * ((r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int))
              * (rowP1Raw r k).getD 2 0 : Int) : ℝ)
          + ((3 * ((r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int))
              * (rowP1Raw r k).getD 3 0 : Int) : ℝ)
          = (g1Kn.getD (k + 1) 0 : ℝ) := by
        have hInt : g1Kn.getD k 0
            + 12 * ((r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int))
                * (rowP1Raw r k).getD 0 0
            + 6 * ((r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int))
                * (rowP1Raw r k).getD 1 0
            + 4 * ((r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int))
                * (rowP1Raw r k).getD 2 0
            + 3 * ((r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int))
                * (rowP1Raw r k).getD 3 0
            = g1Kn.getD (k + 1) 0 := by
          rw [hg_step]; linear_combination
            ((r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int)) * hp_int
        exact_mod_cast hInt
      linear_combination (1 / (240 * (r.kden : ℝ))) * hsum
    · have hkK : k + 1 = K := by omega
      simp only [hk1, ↓reduceIte]
      rw [hkK]
      simp only [sub_self, mul_zero, add_zero, evalInt_cons, evalInt_nil, one_mul]
      have hInt : g1Kn.getD k 0
          + 12 * ((r.knots.getD K 0 : Int) - (r.knots.getD k 0 : Int))
              * (rowP1Raw r k).getD 0 0
          + 6 * ((r.knots.getD K 0 : Int) - (r.knots.getD k 0 : Int))
              * (rowP1Raw r k).getD 1 0
          + 4 * ((r.knots.getD K 0 : Int) - (r.knots.getD k 0 : Int))
              * (rowP1Raw r k).getD 2 0
          + 3 * ((r.knots.getD K 0 : Int) - (r.knots.getD k 0 : Int))
              * (rowP1Raw r k).getD 3 0
          = g1Kn.getD K 0 := by
        have hg_step' : g1Kn.getD K 0 = g1Kn.getD k 0
            + (6 * (r.phi1.getD k 0 + r.phi1.getD (k + 1) 0) + 2 * r.phi1B2.getD k 0)
                * ((r.knots.getD K 0 : Int) - (r.knots.getD k 0 : Int)) := by
          simpa only [hkK] using hg_step
        rw [hg_step']; linear_combination
          ((r.knots.getD K 0 : Int) - (r.knots.getD k 0 : Int)) * hp_int
      have hR : (g1Kn.getD k 0 : ℝ)
          + ((12 * ((r.knots.getD K 0 : Int) - (r.knots.getD k 0 : Int))
              * (rowP1Raw r k).getD 0 0 : Int) : ℝ)
          + ((6 * ((r.knots.getD K 0 : Int) - (r.knots.getD k 0 : Int))
              * (rowP1Raw r k).getD 1 0 : Int) : ℝ)
          + ((4 * ((r.knots.getD K 0 : Int) - (r.knots.getD k 0 : Int))
              * (rowP1Raw r k).getD 2 0 : Int) : ℝ)
          + ((3 * ((r.knots.getD K 0 : Int) - (r.knots.getD k 0 : Int))
              * (rowP1Raw r k).getD 3 0 : Int) : ℝ)
          = (g1Kn.getD K 0 : ℝ) := by exact_mod_cast hInt
      have hdiv : (1 / (240 * (r.kden : ℝ))) * (g1Kn.getD K 0 : ℝ)
          = (g1Kn.getD K 0 : ℝ) / (240 * (r.kden : ℝ)) := one_div_mul_eq_div _ _
      linear_combination (1 / (240 * (r.kden : ℝ))) * hR + hdiv
  have hd_match : ∀ k < K,
      rowPhi1Piece r K k (rowKnot r (k + 1))
        = rowPhi1Piece r K (k + 1) (rowKnot r (k + 1)) := fun k hk ↦ by
    have hw1 := rowW_at_right r (hknots k hk)
    obtain ⟨_, hp_one, _, _⟩ := rowP1Raw_props r k
    obtain ⟨hp_next0, _, _, _⟩ := rowP1Raw_props r (k + 1)
    unfold rowPhi1Piece
    simp only [hk, ↓reduceIte, hw1]
    by_cases hk1 : k + 1 < K
    · simp only [hk1, ↓reduceIte, rowW_at_left, evalInt_cons, evalInt_nil, mul_zero, add_zero]
      have hR : ((rowP1Raw r k).getD 0 0 : ℝ) + ((rowP1Raw r k).getD 1 0 : ℝ)
          + ((rowP1Raw r k).getD 2 0 : ℝ) + ((rowP1Raw r k).getD 3 0 : ℝ)
          = ((rowP1Raw r (k + 1)).getD 0 0 : ℝ) := by
        exact_mod_cast hp_one.trans hp_next0.symm
      linarith [congrArg ((1 / (r.kden : ℝ)) * ·) hR]
    · have hkK : k + 1 = K := by omega
      simp only [hk1, ↓reduceIte, evalInt_cons, evalInt_nil, mul_zero, add_zero, one_mul]
      rw [hkK] at hp_one
      have hR : ((rowP1Raw r k).getD 0 0 : ℝ) + ((rowP1Raw r k).getD 1 0 : ℝ)
          + ((rowP1Raw r k).getD 2 0 : ℝ) + ((rowP1Raw r k).getD 3 0 : ℝ)
          = (r.phi1.getD K 0 : ℝ) := by exact_mod_cast hp_one
      have hdiv : (1 / (r.kden : ℝ)) * (r.phi1.getD K 0 : ℝ)
          = (r.phi1.getD K 0 : ℝ) / (r.kden : ℝ) := one_div_mul_eq_div _ _
      linarith [congrArg ((1 / (r.kden : ℝ)) * ·) hR]
  obtain ⟨hderiv, _, _, hseg, htail⟩ :=
    glueFrom_deriv_and_val (rowKnot r) (rowG1Piece r g1Kn K) (rowPhi1Piece r K) K ha hd
      hv_match hd_match K le_rfl
  have hbG : ∀ k ≤ K, ∃ M ≥ 0, ∀ t : ℝ, |rowG1Piece r g1Kn K k t| ≤ M * (1 + t ^ 4) := by
    intro k _
    unfold rowG1Piece
    by_cases hlt : k < K
    · simp only [hlt, ↓reduceIte]
      set dk : Int := (r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int)
      have hdk_pos : 0 < ((dk : ℝ) / 20) := by
        have : (r.knots.getD k 0 : ℝ) < (r.knots.getD (k + 1) 0 : ℝ) :=
          by exact_mod_cast hknots k hlt
        simp only [dk]; push_cast; linarith
      obtain ⟨M0, hM0, hb0⟩ := evalInt_deg4_bound (g1Kn.getD k 0)
        (12 * dk * (rowP1Raw r k).getD 0 0) (6 * dk * (rowP1Raw r k).getD 1 0)
        (4 * dk * (rowP1Raw r k).getD 2 0) (3 * dk * (rowP1Raw r k).getD 3 0)
        (rowKnot r k) ((dk : ℝ) / 20) hdk_pos
      refine ⟨(1 / (240 * (r.kden : ℝ))) * M0, by positivity, fun t ↦ ?_⟩
      rw [abs_mul, abs_of_pos (by positivity : 0 < 1 / (240 * (r.kden : ℝ))),
        mul_assoc (1 / (240 * (r.kden : ℝ))) M0]
      exact mul_le_mul_of_nonneg_left (hb0 t) (by positivity)
    · simp only [hlt, ↓reduceIte]
      set cA : ℝ := (g1Kn.getD K 0 : ℝ) / (240 * (r.kden : ℝ))
        - (r.phi1.getD K 0 : ℝ) / (r.kden : ℝ) * rowKnot r K
      set cB : ℝ := (r.phi1.getD K 0 : ℝ) / (r.kden : ℝ)
      refine ⟨8 * (|cA| + |cB|), by positivity, fun t ↦ ?_⟩
      have hrew : (g1Kn.getD K 0 : ℝ) / (240 * (r.kden : ℝ))
          + (r.phi1.getD K 0 : ℝ) / (r.kden : ℝ) * (t - rowKnot r K) = cA + cB * t := by
        simp [cA, cB]; ring
      rw [hrew]
      have h1 : |cA + cB * t| ≤ |cA| + |cB| * |t| :=
        (abs_add_le _ _).trans (by rw [abs_mul])
      have h4 : 1 ≤ 1 + |t| := by linarith [abs_nonneg t]
      have h2 : |t| ≤ (1 + |t|) ^ 4 := by
        calc |t| ≤ (1 + |t|) ^ 1 := by simp
          _ ≤ (1 + |t|) ^ 4 := pow_le_pow_right₀ h4 (by omega)
      have h3 := one_add_abs_pow4_le t
      have h5 : 1 ≤ (1 + |t|) ^ 4 := one_le_pow₀ h4
      nlinarith [abs_nonneg cA, abs_nonneg cB]
  have hbP : ∀ k ≤ K, ∃ M ≥ 0, ∀ t : ℝ, |rowPhi1Piece r K k t| ≤ M * (1 + t ^ 4) := by
    intro k _
    unfold rowPhi1Piece
    by_cases hlt : k < K
    · simp only [hlt, ↓reduceIte]
      set dk : Int := (r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int)
      have hdk_pos : 0 < ((dk : ℝ) / 20) := by
        have : (r.knots.getD k 0 : ℝ) < (r.knots.getD (k + 1) 0 : ℝ) :=
          by exact_mod_cast hknots k hlt
        simp only [dk]; push_cast; linarith
      obtain ⟨M0, hM0, hb0⟩ := evalInt_deg4_bound ((rowP1Raw r k).getD 0 0)
        ((rowP1Raw r k).getD 1 0) ((rowP1Raw r k).getD 2 0) ((rowP1Raw r k).getD 3 0) 0
        (rowKnot r k) ((dk : ℝ) / 20) hdk_pos
      refine ⟨(1 / (r.kden : ℝ)) * M0, by positivity, fun t ↦ ?_⟩
      rw [abs_mul, abs_of_pos (by positivity : 0 < 1 / (r.kden : ℝ)), mul_assoc]
      have heq : evalInt [(rowP1Raw r k).getD 0 0, (rowP1Raw r k).getD 1 0,
          (rowP1Raw r k).getD 2 0, (rowP1Raw r k).getD 3 0] (rowW r k t)
          = evalInt [(rowP1Raw r k).getD 0 0, (rowP1Raw r k).getD 1 0,
              (rowP1Raw r k).getD 2 0, (rowP1Raw r k).getD 3 0, 0] (rowW r k t) := by
        simp [evalInt]
      rw [heq]
      exact mul_le_mul_of_nonneg_left (hb0 t) (by positivity)
    · simp only [hlt, ↓reduceIte]
      refine ⟨|(r.phi1.getD K 0 : ℝ) / (r.kden : ℝ)|, abs_nonneg _, fun t ↦ ?_⟩
      have : 0 ≤ t ^ 4 := by positivity
      nlinarith [abs_nonneg ((r.phi1.getD K 0 : ℝ) / (r.kden : ℝ))]
  obtain ⟨MG, hMG, hbG_all⟩ :=
    glueFrom_polyBound (rowKnot r) (rowG1Piece r g1Kn K) K hbG K le_rfl
  obtain ⟨MP, hMP, hbP_all⟩ :=
    glueFrom_polyBound (rowKnot r) (rowPhi1Piece r K) K hbP K le_rfl
  refine ⟨hderiv, fun k hk t hlo hhi ↦ hseg k (by omega) hk t hlo hhi, htail,
    ⟨MG + MP, add_nonneg hMG hMP, fun t ↦ (hbG_all t).trans ?_, fun t ↦ (hbP_all t).trans ?_⟩⟩
  · have : 0 ≤ 1 + t ^ 4 := by positivity
    nlinarith
  · have : 0 ≤ 1 + t ^ 4 := by positivity
    nlinarith

private lemma rowLin_splineSpec (r : Chaos3SOSRow) (gKn arr : List Int) (K : ℕ)
    (hkd : 0 < r.kden)
    (hknots : ∀ k < K, r.knots.getD k 0 < r.knots.getD (k + 1) 0)
    (hstep : ∀ k < K, gKn.getD (k + 1) 0 = gKn.getD k 0 + (trapDeltas240 r.knots arr K).getD k 0)
    (hgEnd : gKn.getD K 0 = 0) (hpEnd : arr.getD K 0 = 0) :
    SplineSpec r K
      (glueFrom (rowKnot r) (rowLinPrimPiece r gKn arr K) K K)
      (glueFrom (rowKnot r) (rowLinDerivPiece r arr K) K K)
      (rowLinPrimPiece r gKn arr K) (rowLinDerivPiece r arr K) := by
  have hkdR : (0 : ℝ) < (r.kden : ℝ) := by exact_mod_cast hkd
  have ha : ∀ k < K, rowKnot r k < rowKnot r (k + 1) := fun k hk ↦ by
    unfold rowKnot
    have hlt : (r.knots.getD k 0 : ℝ) < (r.knots.getD (k + 1) 0 : ℝ) :=
      by exact_mod_cast hknots k hk
    linarith
  have hd : ∀ k ≤ K, ∀ t,
      HasDerivAt (rowLinPrimPiece r gKn arr K k) (rowLinDerivPiece r arr K k t) t := by
    intro k _ t
    unfold rowLinPrimPiece rowLinDerivPiece
    by_cases hlt : k < K
    · simp only [hlt, ↓reduceIte]
      have hdk_pos : (0 : Int) < (r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int) := by
        have := hknots k hlt; omega
      have hdk_ne : (((r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int) : Int) : ℝ) ≠ 0 :=
        by exact_mod_cast hdk_pos.ne'
      have hp := hasDerivAt_prim240 (gKn.getD k 0) (arr.getD k 0)
        (arr.getD (k + 1) 0 - arr.getD k 0) 0 0 _ (rowKnot r k) (r.kden : ℝ) hdk_ne hkdR.ne' t
      exact hp.congr_of_eventuallyEq (Filter.Eventually.of_forall fun y ↦ by
        dsimp only [rowW]; simp only [mul_zero])
    · simp only [hlt, ↓reduceIte]
      exact hasDerivAt_const t 0
  have hv_match : ∀ k < K,
      rowLinPrimPiece r gKn arr K k (rowKnot r (k + 1))
        = rowLinPrimPiece r gKn arr K (k + 1) (rowKnot r (k + 1)) := fun k hk ↦ by
    have hw1 := rowW_at_right r (hknots k hk)
    have htrap : (trapDeltas240 r.knots arr K).getD k 0
        = 6 * (arr.getD k 0 + arr.getD (k + 1) 0)
            * ((r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int)) := by
      rw [List.getD_eq_getElem _ _ (by simp [trapDeltas240, hk])]
      simp [trapDeltas240]
    have hg_next : gKn.getD k 0
        + 12 * ((r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int)) * arr.getD k 0
        + 6 * ((r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int))
            * (arr.getD (k + 1) 0 - arr.getD k 0)
        = gKn.getD (k + 1) 0 := by
      rw [hstep k hk, htrap]; ring
    unfold rowLinPrimPiece
    simp only [hk, ↓reduceIte, hw1]
    by_cases hk1 : k + 1 < K
    · simp only [hk1, ↓reduceIte, rowW_at_left, evalInt_cons, evalInt_nil, mul_zero, add_zero,
        Int.cast_zero]
      have hR : (gKn.getD k 0 : ℝ)
          + ((12 * ((r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int))
              * arr.getD k 0 : Int) : ℝ)
          + ((6 * ((r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int))
              * (arr.getD (k + 1) 0 - arr.getD k 0) : Int) : ℝ)
          = (gKn.getD (k + 1) 0 : ℝ) := by exact_mod_cast hg_next
      linarith [congrArg ((1 / (240 * (r.kden : ℝ))) * ·) hR]
    · have hkK : k + 1 = K := by omega
      simp only [hk1, ↓reduceIte, evalInt_cons, evalInt_nil, mul_zero, add_zero, one_mul,
        Int.cast_zero]
      rw [hkK, hgEnd] at hg_next
      have hR : (gKn.getD k 0 : ℝ)
          + ((12 * ((r.knots.getD K 0 : Int) - (r.knots.getD k 0 : Int))
              * arr.getD k 0 : Int) : ℝ)
          + ((6 * ((r.knots.getD K 0 : Int) - (r.knots.getD k 0 : Int))
              * (arr.getD K 0 - arr.getD k 0) : Int) : ℝ) = 0 := by exact_mod_cast hg_next
      rw [hkK]
      linarith [congrArg ((1 / (240 * (r.kden : ℝ))) * ·) hR]
  have hd_match : ∀ k < K,
      rowLinDerivPiece r arr K k (rowKnot r (k + 1))
        = rowLinDerivPiece r arr K (k + 1) (rowKnot r (k + 1)) := fun k hk ↦ by
    have hw1 := rowW_at_right r (hknots k hk)
    unfold rowLinDerivPiece
    simp only [hk, ↓reduceIte, hw1]
    by_cases hk1 : k + 1 < K
    · simp only [hk1, ↓reduceIte, rowW_at_left, evalInt_cons, evalInt_nil, mul_zero, add_zero,
        Int.cast_zero]
      have hR : (arr.getD k 0 : ℝ) + ((arr.getD (k + 1) 0 - arr.getD k 0 : Int) : ℝ)
          = (arr.getD (k + 1) 0 : ℝ) := by push_cast; ring
      linarith [congrArg ((1 / (r.kden : ℝ)) * ·) hR]
    · have hkK : k + 1 = K := by omega
      simp only [hk1, ↓reduceIte]
      rw [hkK, hpEnd]
      simp only [evalInt_cons, evalInt_nil, mul_zero, add_zero, one_mul, Int.cast_zero]
      have hR : (arr.getD k 0 : ℝ) + ((0 - arr.getD k 0 : Int) : ℝ) = 0 := by push_cast; ring
      linarith [congrArg ((1 / (r.kden : ℝ)) * ·) hR]
  obtain ⟨hderiv, _, _, hseg, htail⟩ :=
    glueFrom_deriv_and_val (rowKnot r) (rowLinPrimPiece r gKn arr K) (rowLinDerivPiece r arr K)
      K ha hd hv_match hd_match K le_rfl
  have hbG : ∀ k ≤ K, ∃ M ≥ 0, ∀ t : ℝ, |rowLinPrimPiece r gKn arr K k t| ≤ M * (1 + t ^ 4) := by
    intro k _
    unfold rowLinPrimPiece
    by_cases hlt : k < K
    · simp only [hlt, ↓reduceIte]
      set dk : Int := (r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int)
      have hdk_pos : 0 < ((dk : ℝ) / 20) := by
        have : (r.knots.getD k 0 : ℝ) < (r.knots.getD (k + 1) 0 : ℝ) :=
          by exact_mod_cast hknots k hlt
        simp only [dk]; push_cast; linarith
      obtain ⟨M0, hM0, hb0⟩ := evalInt_deg4_bound (gKn.getD k 0) (12 * dk * arr.getD k 0)
        (6 * dk * (arr.getD (k + 1) 0 - arr.getD k 0)) 0 0
        (rowKnot r k) ((dk : ℝ) / 20) hdk_pos
      refine ⟨(1 / (240 * (r.kden : ℝ))) * M0, by positivity, fun t ↦ ?_⟩
      rw [abs_mul, abs_of_pos (by positivity : 0 < 1 / (240 * (r.kden : ℝ))),
        mul_assoc (1 / (240 * (r.kden : ℝ))) M0]
      exact mul_le_mul_of_nonneg_left (hb0 t) (by positivity)
    · simp only [hlt, ↓reduceIte]
      exact ⟨0, le_rfl, fun _ ↦ by simp⟩
  have hbP : ∀ k ≤ K, ∃ M ≥ 0, ∀ t : ℝ, |rowLinDerivPiece r arr K k t| ≤ M * (1 + t ^ 4) := by
    intro k _
    unfold rowLinDerivPiece
    by_cases hlt : k < K
    · simp only [hlt, ↓reduceIte]
      set dk : Int := (r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int)
      have hdk_pos : 0 < ((dk : ℝ) / 20) := by
        have : (r.knots.getD k 0 : ℝ) < (r.knots.getD (k + 1) 0 : ℝ) :=
          by exact_mod_cast hknots k hlt
        simp only [dk]; push_cast; linarith
      obtain ⟨M0, hM0, hb0⟩ := evalInt_deg4_bound (arr.getD k 0)
        (arr.getD (k + 1) 0 - arr.getD k 0) 0 0 0 (rowKnot r k) ((dk : ℝ) / 20) hdk_pos
      refine ⟨(1 / (r.kden : ℝ)) * M0, by positivity, fun t ↦ ?_⟩
      rw [abs_mul, abs_of_pos (by positivity : 0 < 1 / (r.kden : ℝ)), mul_assoc]
      have heq : evalInt [arr.getD k 0, arr.getD (k + 1) 0 - arr.getD k 0, 0, 0] (rowW r k t)
          = evalInt [arr.getD k 0, arr.getD (k + 1) 0 - arr.getD k 0, 0, 0, 0] (rowW r k t) := by
        simp [evalInt]
      rw [heq]
      exact mul_le_mul_of_nonneg_left (hb0 t) (by positivity)
    · simp only [hlt, ↓reduceIte]
      exact ⟨0, le_rfl, fun _ ↦ by simp⟩
  obtain ⟨MG, hMG, hbG_all⟩ :=
    glueFrom_polyBound (rowKnot r) (rowLinPrimPiece r gKn arr K) K hbG K le_rfl
  obtain ⟨MP, hMP, hbP_all⟩ :=
    glueFrom_polyBound (rowKnot r) (rowLinDerivPiece r arr K) K hbP K le_rfl
  refine ⟨hderiv, fun k hk t hlo hhi ↦ hseg k (by omega) hk t hlo hhi, htail,
    ⟨MG + MP, add_nonneg hMG hMP, fun t ↦ (hbG_all t).trans ?_, fun t ↦ (hbP_all t).trans ?_⟩⟩
  · have : 0 ≤ 1 + t ^ 4 := by positivity
    nlinarith
  · have : 0 ≤ 1 + t ^ 4 := by positivity
    nlinarith

/-! ### Section 5: Pointwise majorant soundness (`|F(x)| ≤ BasePoly(x) + ∑ Br_j(x)`) -/

/-- Real scalar parameter `v / 10^15`. -/
def rowScR (v : Int) : ℝ :=
  (v : ℝ) / (chaos3ScalarScale : ℝ)

/-- Polynomial base majorant `BasePoly(x)` for a certificate row `r`. -/
def rowBasePoly {d : ℕ} (r : Chaos3SOSRow) (F : MvPolynomial (Fin d) ℝ) :
    MvPolynomial (Fin d) ℝ :=
  let sc (v : Int) : MvPolynomial (Fin d) ℝ := C (rowScR v)
  let tm1 := tauP F - 1
  let em1 := etaP F - 1
  sc r.lam0 + sc r.lam1 * F ^ 2 + sc r.lam2 * F ^ 4 + sc r.lam3 * F ^ 6
    + sc r.gvt * F ^ 2 * tm1 + sc r.gve * F ^ 2 * em1
    + sc r.m00 * tm1 ^ 2 + C (2 * rowScR r.m01) * (tm1 * em1) + sc r.m11 * em1 ^ 2
    + sc r.lamE3 * em1 ^ 3 + sc r.lamE4 * em1 ^ 4
    + sc r.mu00 * wTauP F + C (2 * rowScR r.mu01) * wTauEtaP F + sc r.mu11 * wEtaP F
    + sc r.lamNu2 * nuP F ^ 2

private lemma int_ediv_cast_eq_div {a b : Int} (hb : b ≠ 0) (hdvd : b ∣ a) :
    ((a / b : Int) : ℝ) = (a : ℝ) / (b : ℝ) := by
  obtain ⟨q, rfl⟩ := hdvd
  rw [Int.mul_ediv_cancel_left _ hb]
  have hbR : (b : ℝ) ≠ 0 := by exact_mod_cast hb
  push_cast
  field_simp [hbR]

private lemma find_knot_seg (a : ℕ → ℝ) (ha0 : a 0 = 0) :
    ∀ (K : ℕ), (∀ k < K, a k < a (k + 1)) → ∀ t : ℝ, 0 ≤ t →
      a K ≤ t ∨ ∃ k < K, a k ≤ t ∧ t ≤ a (k + 1)
  | 0, _, t, ht => Or.inl (ha0.symm ▸ ht)
  | K + 1, ha, t, ht => by
    by_cases htK : a (K + 1) ≤ t
    · exact Or.inl htK
    · push Not at htK
      rcases find_knot_seg a ha0 K (fun k hk ↦ ha k (by omega)) t ht with hge | ⟨k, hk, h1, h2⟩
      · exact Or.inr ⟨K, Nat.lt_succ_self K, hge, htK.le⟩
      · exact Or.inr ⟨k, by omega, h1, h2⟩

private lemma linRaw_pos_on_unit {a0 a1 : Int} (h0 : 0 < a0) (h1 : 0 < a1)
    {w : ℝ} (hw0 : 0 ≤ w) (hw1 : w ≤ 1) :
    0 < evalInt [a0, a1 - a0] w := by
  have heq : evalInt [a0, a1 - a0] w = (1 - w) * (a0 : ℝ) + w * (a1 : ℝ) := by
    simp [evalInt]; ring
  rw [heq]
  have ha0R : (0 : ℝ) < (a0 : ℝ) := by exact_mod_cast h0
  have ha1R : (0 : ℝ) < (a1 : ℝ) := by exact_mod_cast h1
  rcases hw1.eq_or_lt with rfl | hlt
  · linarith
  · have : 0 < (1 - w) * (a0 : ℝ) := mul_pos (sub_pos.2 hlt) ha0R
    have : 0 ≤ w * (a1 : ℝ) := mul_nonneg hw0 ha1R.le
    linarith

private lemma linRaw_nonneg_on_unit {a0 a1 : Int} (h0 : 0 ≤ a0) (h1 : 0 ≤ a1)
    {w : ℝ} (hw0 : 0 ≤ w) (hw1 : w ≤ 1) :
    0 ≤ evalInt [a0, a1 - a0] w := by
  have heq : evalInt [a0, a1 - a0] w = (1 - w) * (a0 : ℝ) + w * (a1 : ℝ) := by
    simp [evalInt]; ring
  rw [heq]
  have ha0R : (0 : ℝ) ≤ (a0 : ℝ) := by exact_mod_cast h0
  have ha1R : (0 : ℝ) ≤ (a1 : ℝ) := by exact_mod_cast h1
  exact add_nonneg (mul_nonneg (sub_nonneg.2 hw1) ha0R) (mul_nonneg hw0 ha1R)

set_option maxHeartbeats 800000 in
private lemma seg_pointwise_le {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F)
    (r : Chaos3SOSRow) (g1Kn g2Kn g3Kn g8Kn h4Kn h7Kn h9Kn : List Int) (K k : ℕ)
    (hk : k < K) (hkd : 0 < r.kden)
    (hdiv1 : chaos3SOSScale % (9600 * (r.kden : Int)) = 0)
    (hdiv2 : chaos3SOSScale % (chaos3SqrtMScale * (r.kden : Int)) = 0)
    (hlamNu2 : 0 < r.lamNu2) (hsm : 0 < r.sqrtMUb)
    (hsm_ge : √(invM F) ≤ (r.sqrtMUb : ℝ) / (chaos3SqrtMScale : ℝ))
    (hlamE4 : 0 < r.lamE4) (hmu00 : 0 < r.mu00)
    (hknots : r.knots.getD k 0 < r.knots.getD (k + 1) 0)
    (hkSign0 : 0 < r.ae.getD k 0 ∧ 0 < r.t2.getD k 0 ∧
      0 < r.alphaOp.getD k 0 ∧ 0 < r.alpha1.getD k 0 ∧
      0 ≤ r.xiWe.getD k 0 ∧ 0 ≤ r.st.getD k 0 ∧ 0 ≤ r.se.getD k 0 ∧
      0 ≤ r.ste.getD k 0 ∧ 0 ≤ r.see2.getD k 0 ∧ 0 ≤ r.ste2.getD k 0)
    (hkSign1 : 0 < r.ae.getD (k + 1) 0 ∧ 0 < r.t2.getD (k + 1) 0 ∧
      0 < r.alphaOp.getD (k + 1) 0 ∧ 0 < r.alpha1.getD (k + 1) 0 ∧
      0 ≤ r.xiWe.getD (k + 1) 0 ∧ 0 ≤ r.st.getD (k + 1) 0 ∧ 0 ≤ r.se.getD (k + 1) 0 ∧
      0 ≤ r.ste.getD (k + 1) 0 ∧ 0 ≤ r.see2.getD (k + 1) 0 ∧ 0 ≤ r.ste2.getD (k + 1) 0)
    (hseg : checkChaos3Seg r g1Kn g2Kn g3Kn g8Kn h4Kn h7Kn h9Kn k = true)
    (x : Fin d → ℝ) (hlo : rowKnot r k ≤ |eval x F|) (hhi : |eval x F| ≤ rowKnot r (k + 1)) :
    let rVal := |eval x F|
    let τ := eval x (tauP F)
    let η := eval x (etaP F)
    let σr := realSgn (eval x F) * eval x (sigP F)
    let νr := realSgn (eval x F) * eval x (nuP F)
    let G1 := rowG1Piece r g1Kn K k rVal
    let p1v := rowPhi1Piece r K k rVal
    let G2 := rowLinPrimPiece r g2Kn r.phi2 K k rVal
    let p2v := rowLinDerivPiece r r.phi2 K k rVal
    let G3 := rowLinPrimPiece r g3Kn r.phi3 K k rVal
    let p3v := rowLinDerivPiece r r.phi3 K k rVal
    let G8 := rowLinPrimPiece r g8Kn r.phi8 K k rVal
    let p8v := rowLinDerivPiece r r.phi8 K k rVal
    let H4 := rowLinPrimPiece r h4Kn r.psi4 K k rVal
    let ps4v := rowLinDerivPiece r r.psi4 K k rVal
    let H7 := rowLinPrimPiece r h7Kn r.psi7 K k rVal
    let ps7v := rowLinDerivPiece r r.psi7 K k rVal
    let H9 := rowLinPrimPiece r h9Kn r.psi9 K k rVal
    let ps9v := rowLinDerivPiece r r.psi9 K k rVal
    rVal ≤ eval x (rowBasePoly r F)
      + (3 * τ * p1v - 3 * rVal * G1)
      + ((3 * τ * p2v - 3 * rVal * G2) * (τ - 1) + 2 * σr * G2)
      + ((3 * τ * p3v - 3 * rVal * G3) * (η - 1) + 2 * νr * G3)
      + ((3 * τ * p8v - 3 * rVal * G8) * (η - 1) ^ 2 + 4 * (η - 1) * νr * G8)
      + (2 * σr * ps4v - 4 * (τ - η) * H4)
      + (2 * νr * ps7v - 2 * (η - 1) * H7)
      + (2 * (η - 1) * νr * ps9v + (eval x (wEtaP F) - 2 * (η - 1) ^ 2) * H9) := by
  intro rVal τ η σr νr G1 p1v G2 p2v G3 p3v G8 p8v H4 ps4v H7 ps7v H9 ps9v
  unfold checkChaos3Seg at hseg
  simp only [Bool.and_eq_true] at hseg
  obtain ⟨⟨⟨⟨⟨⟨⟨⟨⟨_, hCB⟩, hNu0⟩, hOp⟩, hNu1⟩, hDw⟩, hDg⟩, hM2⟩, hM3⟩, hM4⟩ := hseg
  set kd : Int := (r.kden : Int)
  have hkd0 : kd ≠ 0 := Int.natCast_ne_zero.2 hkd.ne'
  have hkd_int_pos : (0 : Int) < kd := Int.natCast_pos.2 hkd
  have hkdR_pos : (0 : ℝ) < (kd : ℝ) := by exact_mod_cast hkd_int_pos
  set w : ℝ := rowW r k rVal
  have hdk_pos_R :
      0 < ((((r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int) : Int) : ℝ) / 20) := by
    have : (r.knots.getD k 0 : ℝ) < (r.knots.getD (k + 1) 0 : ℝ) := by exact_mod_cast hknots
    push_cast; linarith
  have hw0 : 0 ≤ w := div_nonneg (sub_nonneg.2 hlo) hdk_pos_R.le
  have hw1 : w ≤ 1 := by
    unfold w rowW rowKnot at *
    rw [div_le_one hdk_pos_R]
    push_cast
    linarith
  have hdvd9600 : (9600 * kd) ∣ chaos3SOSScale := Int.dvd_of_emod_eq_zero hdiv1
  have hkMul_R : ((chaos3SOSScale / kd : Int) : ℝ) = (chaos3SOSScale : ℝ) / (kd : ℝ) :=
    int_ediv_cast_eq_div hkd0 (dvd_trans ⟨9600, by ring⟩ hdvd9600)
  have hprimMul_R : ((chaos3SOSScale / (240 * kd) : Int) : ℝ)
      = (chaos3SOSScale : ℝ) / (240 * (kd : ℝ)) := by
    have h1 := int_ediv_cast_eq_div (b := 240 * kd)
      (mul_pos (by norm_num) hkd_int_pos).ne' (dvd_trans ⟨40, by ring⟩ hdvd9600)
    simpa only [Int.cast_mul, Int.cast_ofNat] using h1
  have hrprimMul_R : ((chaos3SOSScale / (4800 * kd) : Int) : ℝ)
      = (chaos3SOSScale : ℝ) / (4800 * (kd : ℝ)) := by
    have h1 := int_ediv_cast_eq_div (b := 4800 * kd)
      (mul_pos (by norm_num) hkd_int_pos).ne' (dvd_trans ⟨2, by ring⟩ hdvd9600)
    simpa only [Int.cast_mul, Int.cast_ofNat] using h1
  have hsmRatio_R : ((chaos3SOSScale / (chaos3SqrtMScale * kd) : Int) : ℝ)
      = (chaos3SOSScale : ℝ) / ((chaos3SqrtMScale : ℝ) * (kd : ℝ)) := by
    have hcs_pos : (0 : Int) < chaos3SqrtMScale := by unfold chaos3SqrtMScale; norm_num
    have h1 := int_ediv_cast_eq_div (mul_pos hcs_pos hkd_int_pos).ne'
      (Int.dvd_of_emod_eq_zero hdiv2)
    simpa only [Int.cast_mul] using h1
  set smR : ℝ := (r.sqrtMUb : ℝ) / (chaos3SqrtMScale : ℝ)
  have hsmR_pos : 0 < smR := div_pos (by exact_mod_cast hsm) (by unfold chaos3SqrtMScale; norm_num)
  set SR : ℝ := (chaos3SOSScale : ℝ)
  have hSR_pos : 0 < SR := by unfold SR chaos3SOSScale; norm_num
  have hRu_val : evalInt [(r.knots.getD k 0 : Int),
      (r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int)] w = 20 * rVal := by
    simp only [evalInt_cons, evalInt_nil, mul_zero, add_zero]
    unfold w rowW rowKnot
    set ak : ℝ := (r.knots.getD k 0 : ℝ)
    set ak1 : ℝ := (r.knots.getD (k + 1) 0 : ℝ)
    have hcast0 : ((r.knots.getD k 0 : Int) : ℝ) = ak := Int.cast_natCast _
    have hcast1 : (((r.knots.getD (k + 1) 0 : Int) - (r.knots.getD k 0 : Int) : Int) : ℝ)
        = ak1 - ak := by push_cast; rfl
    have hne : ak1 - ak ≠ 0 := by
      have : 0 < ak1 - ak := by rw [← hcast1]; linarith [hdk_pos_R]
      exact this.ne'
    rw [hcast0, hcast1]
    field_simp [hne]; ring
  have hτ_nn : 0 ≤ τ := eval_tauP_nonneg F x
  have hη_nn : 0 ≤ η := eval_etaP_nonneg F x
  have hσ_le : σr ^ 2 ≤ 6 * τ ^ 2 * η := by
    calc σr ^ 2 = realSgn (eval x F) ^ 2 * eval x (sigP F) ^ 2 := by simp [σr, mul_pow]
      _ ≤ 1 * (6 * τ ^ 2 * η) := mul_le_mul (realSgn_sq_le_one _) (eval_sigP_sq_le F x)
          (sq_nonneg _) zero_le_one
      _ = 6 * τ ^ 2 * η := one_mul _
  have hν_le : νr ^ 2 ≤ 3 * smR * τ * η := by
    calc νr ^ 2 = realSgn (eval x F) ^ 2 * eval x (nuP F) ^ 2 := by simp [νr, mul_pow]
      _ ≤ 1 * (3 * √(invM F) * τ * η) := mul_le_mul (realSgn_sq_le_one _)
          (hF.eval_nuP_sq_le x) (sq_nonneg _) zero_le_one
      _ = 3 * √(invM F) * τ * η := one_mul _
      _ ≤ 3 * smR * τ * η :=
          mul_le_mul_of_nonneg_right
            (mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hsm_ge (by norm_num)) hτ_nn)
            hη_nn
  have hwE_le : eval x (wEtaP F) ≤ 4 * smR * η :=
    (hF.eval_wEtaP_le x).trans
      (mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hsm_ge (by norm_num)) hη_nn)
  set kMul : Int := chaos3SOSScale / kd
  set primMul : Int := chaos3SOSScale / (240 * kd)
  set rprimMul : Int := chaos3SOSScale / (4800 * kd)
  set smRatio : Int := chaos3SOSScale / (chaos3SqrtMScale * kd)
  set opMul : Int := 3 * r.sqrtMUb * smRatio
  set weMul : Int := 4 * r.sqrtMUb * smRatio
  have hkMul_pos : (0 : ℝ) < (kMul : ℝ) := by rw [hkMul_R]; positivity
  set S : Int := chaos3SOSPerScalar
  have hS_pos : (0 : Int) < S := by unfold S chaos3SOSPerScalar; norm_num
  set uk : Int := (r.knots.getD k 0 : Int)
  set dk : Int := (r.knots.getD (k + 1) 0 : Int) - uk
  set Ru : List Int := [uk, dk]
  set Vu : List Int := pMul Ru Ru
  set V2u : List Int := pMul Vu Vu
  set V3u : List Int := pMul V2u Vu
  let linRaw (arr : List Int) : List Int := [arr.getD k 0, arr.getD (k + 1) 0 - arr.getD k 0]
  let linS (arr : List Int) : List Int := pScale kMul (linRaw arr)
  let prim240 (g0 : Int) (lr : List Int) : List Int :=
    [g0, 12 * dk * lr.getD 0 0, 6 * dk * lr.getD 1 0]
  set p1Raw : List Int := rowP1Raw r k
  set g1_240 : List Int :=
    [g1Kn.getD k 0, 12 * dk * p1Raw.getD 0 0, 6 * dk * p1Raw.getD 1 0,
     4 * dk * p1Raw.getD 2 0, 3 * dk * p1Raw.getD 3 0]
  set p1 : List Int := pScale kMul p1Raw
  set p2 : List Int := linS r.phi2
  set p3 : List Int := linS r.phi3
  set p8 : List Int := linS r.phi8
  set ps4 : List Int := linS r.psi4
  set ps7 : List Int := linS r.psi7
  set ps9 : List Int := linS r.psi9
  set lbP : List Int := linS r.lB
  set aeP : List Int := linS r.ae
  set t2P : List Int := linS r.t2
  set lnu0P : List Int := linS r.lnu0
  set lnuOpP : List Int := linS r.lnuOp
  set alphaP : List Int := pScale kMul (linRaw r.alphaOp)
  set alpha1P : List Int := pScale kMul (linRaw r.alpha1)
  set xiWeP : List Int := pScale kMul (linRaw r.xiWe)
  set opAlphaP : List Int := pScale opMul (linRaw r.alphaOp)
  set opAlpha1P : List Int := pScale opMul (linRaw r.alpha1)
  set weXiP : List Int := pScale weMul (linRaw r.xiWe)
  set stP : List Int := linS r.st
  set seP : List Int := linS r.se
  set steP : List Int := linS r.ste
  set see2P : List Int := linS r.see2
  set ste2P : List Int := linS r.ste2
  set g2 : List Int := pScale primMul (prim240 (g2Kn.getD k 0) (linRaw r.phi2))
  set g3 : List Int := pScale primMul (prim240 (g3Kn.getD k 0) (linRaw r.phi3))
  set g8 : List Int := pScale primMul (prim240 (g8Kn.getD k 0) (linRaw r.phi8))
  set h4 : List Int := pScale primMul (prim240 (h4Kn.getD k 0) (linRaw r.psi4))
  set h7 : List Int := pScale primMul (prim240 (h7Kn.getD k 0) (linRaw r.psi7))
  set h9 : List Int := pScale primMul (prim240 (h9Kn.getD k 0) (linRaw r.psi9))
  set Rg1 : List Int := pScale rprimMul (pMul Ru g1_240)
  set Rg2 : List Int := pScale rprimMul (pMul Ru (prim240 (g2Kn.getD k 0) (linRaw r.phi2)))
  set Rg3 : List Int := pScale rprimMul (pMul Ru (prim240 (g3Kn.getD k 0) (linRaw r.phi3)))
  set Rg8 : List Int := pScale rprimMul (pMul Ru (prim240 (g8Kn.getD k 0) (linRaw r.phi8)))
  set T3P : List Int := pScale kMul (r.tau3.getD k [])
  set nu0SqP : List Int := pScale kMul (r.nu0Sq.getD k [])
  set opCP : List Int := pScale kMul (r.opC.getD k [])
  set c1P : List Int := pScale kMul (r.c1Nu1.getD k [])
  set q03P : List Int := pScale kMul (r.q03.getD k [])
  -- Positivity of cone coefficients on w ∈ [0, 1]:
  have hae_pos : 0 < evalInt aeP w := by
    rw [evalInt_scale]; exact mul_pos hkMul_pos
      (linRaw_pos_on_unit hkSign0.1 hkSign1.1 hw0 hw1)
  have hal_pos : 0 < evalInt alphaP w := by
    rw [evalInt_scale]; exact mul_pos hkMul_pos
      (linRaw_pos_on_unit hkSign0.2.2.1 hkSign1.2.2.1 hw0 hw1)
  have hal1_pos : 0 < evalInt alpha1P w := by
    rw [evalInt_scale]; exact mul_pos hkMul_pos
      (linRaw_pos_on_unit hkSign0.2.2.2.1 hkSign1.2.2.2.1 hw0 hw1)
  have hxi_nn : 0 ≤ evalInt xiWeP w := by
    rw [evalInt_scale]; exact mul_nonneg hkMul_pos.le
      (linRaw_nonneg_on_unit hkSign0.2.2.2.2.1 hkSign1.2.2.2.2.1 hw0 hw1)
  have hst_nn : 0 ≤ evalInt stP w := by
    rw [evalInt_scale]; exact mul_nonneg hkMul_pos.le
      (linRaw_nonneg_on_unit hkSign0.2.2.2.2.2.1 hkSign1.2.2.2.2.2.1 hw0 hw1)
  have hse_nn : 0 ≤ evalInt seP w := by
    rw [evalInt_scale]; exact mul_nonneg hkMul_pos.le
      (linRaw_nonneg_on_unit hkSign0.2.2.2.2.2.2.1 hkSign1.2.2.2.2.2.2.1 hw0 hw1)
  have hste_nn : 0 ≤ evalInt steP w := by
    rw [evalInt_scale]; exact mul_nonneg hkMul_pos.le
      (linRaw_nonneg_on_unit hkSign0.2.2.2.2.2.2.2.1 hkSign1.2.2.2.2.2.2.2.1 hw0 hw1)
  have hsee2_nn : 0 ≤ evalInt see2P w := by
    rw [evalInt_scale]; exact mul_nonneg hkMul_pos.le
      (linRaw_nonneg_on_unit hkSign0.2.2.2.2.2.2.2.2.1 hkSign1.2.2.2.2.2.2.2.2.1 hw0 hw1)
  have hste2_nn : 0 ≤ evalInt ste2P w := by
    rw [evalInt_scale]; exact mul_nonneg hkMul_pos.le
      (linRaw_nonneg_on_unit hkSign0.2.2.2.2.2.2.2.2.2 hkSign1.2.2.2.2.2.2.2.2.2 hw0 hw1)
  -- Sub-cone 1: C_B
  have hCB_val : 0 < 2 * evalInt aeP w * evalInt t2P w - 3 * evalInt lbP w ^ 2 := by
    have hv := unitSegStrictOK_sound hCB hw0 hw1
    rw [evalInt_sub, evalInt_scale, evalInt_scale, evalInt_mul, evalInt_mul] at hv
    have heq : ((2 : Int) : ℝ) * (evalInt aeP w * evalInt t2P w)
          - ((3 : Int) : ℝ) * (evalInt lbP w * evalInt lbP w)
        = 2 * evalInt aeP w * evalInt t2P w - 3 * evalInt lbP w ^ 2 := by push_cast; ring
    rwa [heq] at hv
  have hC_B : 0 ≤ evalInt aeP w * η + evalInt lbP w * σr + evalInt t2P w * τ ^ 2 :=
    cone_B_nonneg hae_pos hCB_val hη_nn hσ_le
  -- Sub-cone 2: C_nu0
  have hlamNu2S_pos : (0 : ℝ) < ((S * r.lamNu2 : Int) : ℝ) :=
    by exact_mod_cast mul_pos hS_pos hlamNu2
  have hNu0_val : 0 < 4 * ((S * r.lamNu2 : Int) : ℝ) * evalInt nu0SqP w - evalInt lnu0P w ^ 2 := by
    have hv := unitSegStrictOK_sound hNu0 hw0 hw1
    rw [evalInt_sub, evalInt_scale, evalInt_mul] at hv
    have heq : ((4 * (S * r.lamNu2) : Int) : ℝ) * evalInt nu0SqP w
          - evalInt lnu0P w * evalInt lnu0P w
        = 4 * ((S * r.lamNu2 : Int) : ℝ) * evalInt nu0SqP w - evalInt lnu0P w ^ 2 := by
      push_cast; ring
    rwa [heq] at hv
  have hC_nu0 : 0 ≤ ((S * r.lamNu2 : Int) : ℝ) * νr ^ 2 + evalInt lnu0P w * νr
      + evalInt nu0SqP w :=
    cone_nu0_nonneg hlamNu2S_pos hNu0_val
  -- Sub-cone 3: C_op
  have hOp_val : 0 < 4 * evalInt alphaP w * evalInt opCP w - evalInt lnuOpP w ^ 2 := by
    have hv := unitSegStrictOK_sound hOp hw0 hw1
    rw [evalInt_sub, evalInt_scale, evalInt_mul, evalInt_mul] at hv
    have heq : ((4 : Int) : ℝ) * (evalInt alphaP w * evalInt opCP w)
          - evalInt lnuOpP w * evalInt lnuOpP w
        = 4 * evalInt alphaP w * evalInt opCP w - evalInt lnuOpP w ^ 2 := by push_cast; ring
    rwa [heq] at hv
  have hopAlpha_eq : evalInt opAlphaP w = 3 * smR * evalInt alphaP w := by
    simp only [opAlphaP, alphaP, evalInt_scale, opMul, Int.cast_mul, Int.cast_ofNat,
      hsmRatio_R, hkMul_R, smR]
    field_simp [hkdR_pos.ne']
  have hC_op : 0 ≤ evalInt opAlphaP w * (τ * η) + evalInt lnuOpP w * νr + evalInt opCP w := by
    rw [hopAlpha_eq]
    exact cone_op_nonneg hsmR_pos hal_pos hOp_val hτ_nn hη_nn hν_le
  -- Sub-cone 4: C_nu1
  set Lnu1 : List Int := pAdd (pScale 4 g8) (pScale 2 ps9)
  have hNu1_val : 0 < 4 * evalInt alpha1P w * evalInt c1P w - evalInt Lnu1 w ^ 2 := by
    have hv := unitSegStrictOK_sound hNu1 hw0 hw1
    rw [evalInt_sub, evalInt_scale, evalInt_mul, evalInt_mul] at hv
    have heq : ((4 : Int) : ℝ) * (evalInt alpha1P w * evalInt c1P w)
          - evalInt Lnu1 w * evalInt Lnu1 w
        = 4 * evalInt alpha1P w * evalInt c1P w - evalInt Lnu1 w ^ 2 := by push_cast; ring
    rwa [heq] at hv
  have hopAlpha1_eq : evalInt opAlpha1P w = 3 * smR * evalInt alpha1P w := by
    simp only [opAlpha1P, alpha1P, evalInt_scale, opMul, Int.cast_mul, Int.cast_ofNat,
      hsmRatio_R, hkMul_R, smR]
    field_simp [hkdR_pos.ne']
  have hC_nu1 : 0 ≤ evalInt opAlpha1P w * (η * (η - 1) ^ 2)
      + evalInt Lnu1 w * ((η - 1) * νr) + evalInt c1P w * τ := by
    rw [hopAlpha1_eq]
    exact cone_nu1_nonneg hsmR_pos hal1_pos hNu1_val hτ_nn hη_nn hν_le
  -- Sub-cone 5: C_we & C_bdry
  have hweXi_eq : evalInt weXiP w = 4 * smR * evalInt xiWeP w := by
    simp only [weXiP, xiWeP, evalInt_scale, weMul, Int.cast_mul, Int.cast_ofNat,
      hsmRatio_R, hkMul_R, smR]
    field_simp [hkdR_pos.ne']
  have hC_we : 0 ≤ evalInt weXiP w * η - evalInt xiWeP w * eval x (wEtaP F) := by
    rw [hweXi_eq]
    have h1 : evalInt xiWeP w * eval x (wEtaP F) ≤ evalInt xiWeP w * (4 * smR * η) :=
      mul_le_mul_of_nonneg_left hwE_le hxi_nn
    have h2 : evalInt xiWeP w * (4 * smR * η) = 4 * smR * evalInt xiWeP w * η := by ring
    linarith only [h1, h2]
  have hC_bdry : 0 ≤ evalInt stP w * τ + evalInt seP w * η + evalInt steP w * (τ * η)
      + evalInt see2P w * (η * (η - 1) ^ 2) + evalInt ste2P w * (τ * (η - 1) ^ 2) :=
    add_nonneg
      (add_nonneg
        (add_nonneg
          (add_nonneg (mul_nonneg hst_nn hτ_nn) (mul_nonneg hse_nn hη_nn))
          (mul_nonneg hste_nn (mul_nonneg hτ_nn hη_nn)))
        (mul_nonneg hsee2_nn (mul_nonneg hη_nn (sq_nonneg _))))
      (mul_nonneg hste2_nn (mul_nonneg hτ_nn (sq_nonneg _)))
  -- Sub-cone 6: C_gram
  set mu00S : Int := S * r.mu00
  set mu01S : Int := S * r.mu01
  set mu11S : Int := S * r.mu11
  set mu11T : List Int := pAdd [mu11S] (pAdd xiWeP h9)
  set DwP : List Int := pSub (pScale mu00S mu11T) [mu01S * mu01S]
  set lAP : List Int := pSub (pScale 2 (pAdd g2 ps4)) lbP
  set LnuRem : List Int := pSub (pSub (pScale 2 (pAdd g3 ps7)) lnu0P) lnuOpP
  have hDw_val := unitSegStrictOK_sound hDw hw0 hw1
  have hDw_eq : evalInt DwP w = (mu00S : ℝ) * evalInt mu11T w - (mu01S : ℝ) ^ 2 := by
    simp only [DwP, evalInt_sub, evalInt_scale, evalInt_cons, evalInt_nil, mul_zero, add_zero,
      Int.cast_mul]; ring
  rw [hDw_eq] at hDw_val
  have hDg_goal : 0 ≤ ((mu00S : ℝ) * evalInt mu11T w - (mu01S : ℝ) ^ 2) * evalInt T3P w
      - 3 / 16 * (evalInt mu11T w * evalInt lAP w ^ 2
          - 2 * (mu01S : ℝ) * evalInt lAP w * evalInt LnuRem w
          + (mu00S : ℝ) * evalInt LnuRem w ^ 2) := by
    have hv := unitSegStrictOK_sound hDg hw0 hw1
    rw [evalInt_sub (p := pScale 16 _), evalInt_scale (c := 16), evalInt_mul, hDw_eq,
      evalInt_scale (c := 3), evalInt_add (p := pSub _ _), evalInt_sub (p := pMul mu11T _),
      evalInt_mul, evalInt_mul, evalInt_scale (c := 2 * mu01S), evalInt_mul,
      evalInt_scale (c := mu00S), evalInt_mul] at hv
    have heq : 16 * (((mu00S : ℝ) * evalInt mu11T w - (mu01S : ℝ) ^ 2) * evalInt T3P w
          - 3 / 16 * (evalInt mu11T w * evalInt lAP w ^ 2
              - 2 * (mu01S : ℝ) * evalInt lAP w * evalInt LnuRem w
              + (mu00S : ℝ) * evalInt LnuRem w ^ 2))
        = ((16 : Int) : ℝ) * (((mu00S : ℝ) * evalInt mu11T w - (mu01S : ℝ) ^ 2) * evalInt T3P w)
          - ((3 : Int) : ℝ) * (evalInt mu11T w * (evalInt lAP w * evalInt lAP w)
              - ((2 * mu01S : Int) : ℝ) * (evalInt lAP w * evalInt LnuRem w)
              + (mu00S : ℝ) * (evalInt LnuRem w * evalInt LnuRem w)) := by push_cast; ring
    rw [← heq] at hv
    exact ((mul_pos_iff_of_pos_left (by norm_num : (0 : ℝ) < 16)).1 hv).le
  have hmu00S_pos : (0 : ℝ) < (mu00S : ℝ) := by exact_mod_cast mul_pos hS_pos hmu00
  have hC_gram : 0 ≤ (mu00S : ℝ) * eval x (wTauP F) + 2 * (mu01S : ℝ) * eval x (wTauEtaP F)
      + evalInt mu11T w * eval x (wEtaP F) + evalInt lAP w * σr
      + evalInt LnuRem w * νr + evalInt T3P w * τ :=
    eval_gram3_nonneg F x (realSgn_sq_le_one (eval x F)) hmu00S_pos hDw_val hDg_goal
  -- Sub-cone 7: 4 × 4 Q_sos via quad4_nonneg
  set lam0S : Int := S * r.lam0
  set lam1V : Int := (S / 400) * r.lam1
  set lam2V : Int := (S / 160000) * r.lam2
  set lam3V : Int := (S / 64000000) * r.lam3
  set rNeg1 : Int := chaos3SOSScale / 20
  set gvtV : Int := (S / 400) * r.gvt
  set gveV : Int := (S / 400) * r.gve
  set m00S : Int := S * r.m00
  set m01S : Int := S * r.m01
  set m11S : Int := S * r.m11
  set lamE3S : Int := S * r.lamE3
  set lamE4S : Int := S * r.lamE4
  set lamBase : List Int :=
    pAdd (pSub [lam0S] (pScale rNeg1 Ru))
      (pAdd (pScale lam1V Vu) (pAdd (pScale lam2V V2u) (pScale lam3V V3u)))
  set sumSub0 : List Int :=
    pAdd nu0SqP (pAdd opCP (pAdd c1P (pAdd T3P (pAdd aeP (pAdd t2P
      (pAdd opAlphaP (pAdd weXiP (pAdd stP (pAdd seP steP)))))))))
  set twoQ00 : List Int := pScale 2 (pSub (pAdd lamBase (pScale 3 (pSub p1 Rg1))) sumSub0)
  set twoQ01 : List Int :=
    pSub
      (pSub (pAdd (pScale gvtV Vu) (pAdd (pScale 3 p1) (pScale 3 (pSub p2 Rg2)))) (pScale 4 h4))
      (pAdd T3P (pAdd c1P (pAdd (pScale 2 t2P) (pAdd opAlphaP (pAdd stP steP)))))
  set twoQ02 : List Int :=
    pSub
      (pSub (pAdd (pScale gveV Vu) (pAdd (pScale 3 (pSub p3 Rg3)) (pScale 4 h4))) (pScale 2 h7))
      (pAdd aeP (pAdd opAlphaP (pAdd weXiP (pAdd seP steP))))
  set twoQ03 : List Int := pScale 2 q03P
  set twoQ11 : List Int := pScale 2 (pSub (pAdd [m00S] (pScale 3 p2)) t2P)
  set twoQ12 : List Int := pSub (pAdd [2 * m01S] (pScale 3 p3)) (pAdd opAlphaP steP)
  set twoQ13 : List Int := pSub (pScale 3 p8) ste2P
  set twoQ22 : List Int :=
    pScale 2
      (pSub
        (pSub (pSub (pAdd [m11S] (pScale 3 (pSub p8 Rg8))) (pScale 2 h9))
          (pAdd opAlpha1P (pAdd see2P ste2P)))
        (pScale 2 q03P))
  set twoQ23 : List Int := pSub [lamE3S] (pAdd opAlpha1P see2P)
  set twoQ33 : List Int := [2 * lamE4S]
  have hd1_Q : 0 < evalInt twoQ33 w := by
    simp only [twoQ33, evalInt_cons, evalInt_nil, mul_zero, add_zero]
    have : 0 < 2 * lamE4S := mul_pos (by norm_num) (mul_pos hS_pos hlamE4)
    exact_mod_cast this
  have hd2_Q : 0 < evalInt twoQ33 w * evalInt twoQ11 w - evalInt twoQ13 w ^ 2 := by
    have hv := unitSegStrictOK_sound hM2 hw0 hw1
    simpa only [evalInt_sub, evalInt_mul, sq] using hv
  have hd3_Q : 0 < symDet3 (evalInt twoQ33 w) (evalInt twoQ13 w) (evalInt twoQ23 w)
      (evalInt twoQ11 w) (evalInt twoQ12 w) (evalInt twoQ22 w) := by
    have hv := unitSegStrictOK_sound hM3 hw0 hw1
    rwa [evalInt_pSymDet3] at hv
  have hd4_Q : 0 ≤ symDet4 (evalInt twoQ33 w) (evalInt twoQ13 w) (evalInt twoQ23 w)
      (evalInt twoQ03 w) (evalInt twoQ11 w) (evalInt twoQ12 w) (evalInt twoQ01 w)
      (evalInt twoQ22 w) (evalInt twoQ02 w) (evalInt twoQ00 w) := by
    have hv := (unitSegStrictOK_sound hM4 hw0 hw1).le
    rwa [evalInt_pSymDet4] at hv
  have hQ_nn := quad4_nonneg (x0 := (η - 1) ^ 2) (x1 := τ - 1) (x2 := η - 1) (x3 := 1)
    hd1_Q hd2_Q hd3_Q hd4_Q
  -- Bridge piece evaluations to SR-scaled List Int evaluations:
  have hnu_sq_le : νr ^ 2 ≤ eval x (nuP F) ^ 2 := by
    calc νr ^ 2 = realSgn (eval x F) ^ 2 * eval x (nuP F) ^ 2 := by simp [νr, mul_pow]
      _ ≤ 1 * eval x (nuP F) ^ 2 :=
          mul_le_mul_of_nonneg_right (realSgn_sq_le_one _) (sq_nonneg _)
      _ = eval x (nuP F) ^ 2 := one_mul _
  have hF_even2 : eval x F ^ 2 = rVal ^ 2 := (sq_abs (eval x F)).symm
  have hF_even4 : eval x F ^ 4 = rVal ^ 4 := by
    rw [show (4 : ℕ) = 2 * 2 from rfl, pow_mul, hF_even2, ← pow_mul]
  have hF_even6 : eval x F ^ 6 = rVal ^ 6 := by
    rw [show (6 : ℕ) = 2 * 3 from rfl, pow_mul, hF_even2, ← pow_mul]
  have hVu : evalInt Vu w = 400 * rVal ^ 2 := by simp [Vu, evalInt_mul, hRu_val]; ring
  have hV2u : evalInt V2u w = 160000 * rVal ^ 4 := by simp [V2u, evalInt_mul, hVu]; ring
  have hV3u : evalInt V3u w = 64000000 * rVal ^ 6 := by simp [V3u, evalInt_mul, hV2u, hVu]; ring
  have hkd_eq : (kd : ℝ) = (r.kden : ℝ) := Int.cast_natCast r.kden
  obtain ⟨_, _, _, hp1_eval⟩ := rowP1Raw_props r k
  have hp1_eq : evalInt p1 w = SR * p1v := by
    simp only [p1, evalInt_scale, hkMul_R, p1v, rowPhi1Piece, hk, ↓reduceIte, p1Raw, ← hkd_eq, w]
    rw [congrFun hp1_eval (rowW r k rVal)]; field_simp [hkdR_pos.ne']
  have hRg1_eq : evalInt Rg1 w = SR * (rVal * G1) := by
    simp only [Rg1, evalInt_scale, evalInt_mul, hrprimMul_R, hRu_val, G1, rowG1Piece, hk,
      ↓reduceIte, g1_240, p1Raw, dk, uk, ← hkd_eq, w]
    field_simp [hkdR_pos.ne']; ring
  have hlin_eq : ∀ arr, evalInt (linS arr) w = SR * rowLinDerivPiece r arr K k rVal := fun arr ↦ by
    simp only [linS, linRaw, evalInt_scale, hkMul_R, rowLinDerivPiece, hk, ↓reduceIte,
      evalInt_cons, evalInt_nil, mul_zero, add_zero, Int.cast_zero, ← hkd_eq, w]
    field_simp [hkdR_pos.ne']
  have hprim_eq : ∀ gKn arr,
      evalInt (pScale primMul (prim240 (gKn.getD k 0) (linRaw arr))) w
        = SR * rowLinPrimPiece r gKn arr K k rVal := fun gKn arr ↦ by
    simp only [prim240, linRaw, evalInt_scale, hprimMul_R, rowLinPrimPiece, hk, ↓reduceIte,
      evalInt_cons, evalInt_nil, mul_zero, add_zero, Int.cast_zero, List.getD_cons_zero,
      List.getD_cons_succ, dk, uk, ← hkd_eq, w]
    field_simp [hkdR_pos.ne']
  have hrprim_eq : ∀ gKn arr,
      evalInt (pScale rprimMul (pMul Ru (prim240 (gKn.getD k 0) (linRaw arr)))) w
        = SR * (rVal * rowLinPrimPiece r gKn arr K k rVal) := fun gKn arr ↦ by
    simp only [prim240, linRaw, evalInt_scale, evalInt_mul, hrprimMul_R, hRu_val,
      rowLinPrimPiece, hk, ↓reduceIte, evalInt_cons, evalInt_nil, mul_zero, add_zero,
      Int.cast_zero, List.getD_cons_zero, List.getD_cons_succ, dk, uk, ← hkd_eq, w]
    field_simp [hkdR_pos.ne']; push_cast; ring
  have hsc_eq : ∀ v : Int, SR * rowScR v = (S : ℝ) * (v : ℝ) := fun v ↦ by
    unfold SR rowScR chaos3SOSScale chaos3ScalarScale S chaos3SOSPerScalar
    norm_num; ring
  have hrNeg1_eq : (rNeg1 : ℝ) * (20 * rVal) = SR * rVal := by
    unfold rNeg1 SR chaos3SOSScale; norm_num; ring
  have hlam1V_eq : (lam1V : ℝ) * (400 * rVal ^ 2) = (S : ℝ) * (r.lam1 : ℝ) * rVal ^ 2 := by
    unfold lam1V S chaos3SOSPerScalar; push_cast; ring
  have hlam2V_eq : (lam2V : ℝ) * (160000 * rVal ^ 4) = (S : ℝ) * (r.lam2 : ℝ) * rVal ^ 4 := by
    unfold lam2V S chaos3SOSPerScalar; push_cast; ring
  have hlam3V_eq : (lam3V : ℝ) * (64000000 * rVal ^ 6) = (S : ℝ) * (r.lam3 : ℝ) * rVal ^ 6 := by
    unfold lam3V S chaos3SOSPerScalar; push_cast; ring
  have hgvtV_eq : (gvtV : ℝ) * (400 * rVal ^ 2) = (S : ℝ) * (r.gvt : ℝ) * rVal ^ 2 := by
    unfold gvtV S chaos3SOSPerScalar; push_cast; ring
  have hgveV_eq : (gveV : ℝ) * (400 * rVal ^ 2) = (S : ℝ) * (r.gve : ℝ) * rVal ^ 2 := by
    unfold gveV S chaos3SOSPerScalar; push_cast; ring
  have hbase_eval : SR * eval x (rowBasePoly r F)
      ≥ (S : ℝ) * (r.lam0 : ℝ) + (S : ℝ) * (r.lam1 : ℝ) * rVal ^ 2
        + (S : ℝ) * (r.lam2 : ℝ) * rVal ^ 4 + (S : ℝ) * (r.lam3 : ℝ) * rVal ^ 6
        + (S : ℝ) * (r.gvt : ℝ) * rVal ^ 2 * (τ - 1)
        + (S : ℝ) * (r.gve : ℝ) * rVal ^ 2 * (η - 1)
        + (S : ℝ) * (r.m00 : ℝ) * (τ - 1) ^ 2 + 2 * (S : ℝ) * (r.m01 : ℝ) * ((τ - 1) * (η - 1))
        + (S : ℝ) * (r.m11 : ℝ) * (η - 1) ^ 2
        + (S : ℝ) * (r.lamE3 : ℝ) * (η - 1) ^ 3 + (S : ℝ) * (r.lamE4 : ℝ) * (η - 1) ^ 4
        + (S : ℝ) * (r.mu00 : ℝ) * eval x (wTauP F)
        + 2 * (S : ℝ) * (r.mu01 : ℝ) * eval x (wTauEtaP F)
        + (S : ℝ) * (r.mu11 : ℝ) * eval x (wEtaP F)
        + ((S * r.lamNu2 : Int) : ℝ) * νr ^ 2 := by
    unfold rowBasePoly
    simp only [map_add, map_sub, map_mul, map_pow, map_one, eval_C, hF_even2, hF_even4, hF_even6]
    have hmul_sc : ∀ v : Int, SR * rowScR v = (S : ℝ) * (v : ℝ) := hsc_eq
    have hnu_term : ((S * r.lamNu2 : Int) : ℝ) * νr ^ 2
        ≤ SR * rowScR r.lamNu2 * eval x (nuP F) ^ 2 := by
      rw [hmul_sc r.lamNu2, ← Int.cast_mul]
      exact mul_le_mul_of_nonneg_left hnu_sq_le hlamNu2S_pos.le
    have hbase_eq : SR * (rowScR r.lam0 + rowScR r.lam1 * rVal ^ 2 + rowScR r.lam2 * rVal ^ 4
          + rowScR r.lam3 * rVal ^ 6 + rowScR r.gvt * rVal ^ 2 * (τ - 1)
          + rowScR r.gve * rVal ^ 2 * (η - 1) + rowScR r.m00 * (τ - 1) ^ 2
          + 2 * rowScR r.m01 * ((τ - 1) * (η - 1)) + rowScR r.m11 * (η - 1) ^ 2
          + rowScR r.lamE3 * (η - 1) ^ 3 + rowScR r.lamE4 * (η - 1) ^ 4
          + rowScR r.mu00 * eval x (wTauP F) + 2 * rowScR r.mu01 * eval x (wTauEtaP F)
          + rowScR r.mu11 * eval x (wEtaP F) + rowScR r.lamNu2 * eval x (nuP F) ^ 2)
        = (S : ℝ) * (r.lam0 : ℝ) + (S : ℝ) * (r.lam1 : ℝ) * rVal ^ 2
          + (S : ℝ) * (r.lam2 : ℝ) * rVal ^ 4 + (S : ℝ) * (r.lam3 : ℝ) * rVal ^ 6
          + (S : ℝ) * (r.gvt : ℝ) * rVal ^ 2 * (τ - 1)
          + (S : ℝ) * (r.gve : ℝ) * rVal ^ 2 * (η - 1)
          + (S : ℝ) * (r.m00 : ℝ) * (τ - 1) ^ 2
          + 2 * (S : ℝ) * (r.m01 : ℝ) * ((τ - 1) * (η - 1))
          + (S : ℝ) * (r.m11 : ℝ) * (η - 1) ^ 2
          + (S : ℝ) * (r.lamE3 : ℝ) * (η - 1) ^ 3 + (S : ℝ) * (r.lamE4 : ℝ) * (η - 1) ^ 4
          + (S : ℝ) * (r.mu00 : ℝ) * eval x (wTauP F)
          + 2 * (S : ℝ) * (r.mu01 : ℝ) * eval x (wTauEtaP F)
          + (S : ℝ) * (r.mu11 : ℝ) * eval x (wEtaP F)
          + SR * rowScR r.lamNu2 * eval x (nuP F) ^ 2 := by
      linear_combination
        hmul_sc r.lam0 + rVal ^ 2 * hmul_sc r.lam1 + rVal ^ 4 * hmul_sc r.lam2
        + rVal ^ 6 * hmul_sc r.lam3 + rVal ^ 2 * (τ - 1) * hmul_sc r.gvt
        + rVal ^ 2 * (η - 1) * hmul_sc r.gve + (τ - 1) ^ 2 * hmul_sc r.m00
        + 2 * ((τ - 1) * (η - 1)) * hmul_sc r.m01 + (η - 1) ^ 2 * hmul_sc r.m11
        + (η - 1) ^ 3 * hmul_sc r.lamE3 + (η - 1) ^ 4 * hmul_sc r.lamE4
        + eval x (wTauP F) * hmul_sc r.mu00 + 2 * eval x (wTauEtaP F) * hmul_sc r.mu01
        + eval x (wEtaP F) * hmul_sc r.mu11
    linarith only [hbase_eq, hnu_term]
  -- Expand twoQ00..twoQ33, Lnu1, mu11T, lAP, LnuRem at w:
  have hid_seg :
      2 * ((S : ℝ) * (r.lam0 : ℝ) + (S : ℝ) * (r.lam1 : ℝ) * rVal ^ 2
        + (S : ℝ) * (r.lam2 : ℝ) * rVal ^ 4 + (S : ℝ) * (r.lam3 : ℝ) * rVal ^ 6
        + (S : ℝ) * (r.gvt : ℝ) * rVal ^ 2 * (τ - 1)
        + (S : ℝ) * (r.gve : ℝ) * rVal ^ 2 * (η - 1)
        + (S : ℝ) * (r.m00 : ℝ) * (τ - 1) ^ 2 + 2 * (S : ℝ) * (r.m01 : ℝ) * ((τ - 1) * (η - 1))
        + (S : ℝ) * (r.m11 : ℝ) * (η - 1) ^ 2
        + (S : ℝ) * (r.lamE3 : ℝ) * (η - 1) ^ 3 + (S : ℝ) * (r.lamE4 : ℝ) * (η - 1) ^ 4
        + (S : ℝ) * (r.mu00 : ℝ) * eval x (wTauP F)
        + 2 * (S : ℝ) * (r.mu01 : ℝ) * eval x (wTauEtaP F)
        + (S : ℝ) * (r.mu11 : ℝ) * eval x (wEtaP F)
        + ((S * r.lamNu2 : Int) : ℝ) * νr ^ 2 - SR * rVal
        + (3 * τ * evalInt p1 w - 3 * evalInt Rg1 w)
        + ((3 * τ * evalInt p2 w - 3 * evalInt Rg2 w) * (τ - 1) + 2 * σr * evalInt g2 w)
        + ((3 * τ * evalInt p3 w - 3 * evalInt Rg3 w) * (η - 1) + 2 * νr * evalInt g3 w)
        + ((3 * τ * evalInt p8 w - 3 * evalInt Rg8 w) * (η - 1) ^ 2
            + 4 * (η - 1) * νr * evalInt g8 w)
        + (2 * σr * evalInt ps4 w - 4 * (τ - η) * evalInt h4 w)
        + (2 * νr * evalInt ps7 w - 2 * (η - 1) * evalInt h7 w)
        + (2 * (η - 1) * νr * evalInt ps9 w
            + (eval x (wEtaP F) - 2 * (η - 1) ^ 2) * evalInt h9 w))
      = 2 * ((mu00S : ℝ) * eval x (wTauP F) + 2 * (mu01S : ℝ) * eval x (wTauEtaP F)
          + evalInt mu11T w * eval x (wEtaP F) + evalInt lAP w * σr
          + evalInt LnuRem w * νr + evalInt T3P w * τ)
        + 2 * (evalInt aeP w * η + evalInt lbP w * σr + evalInt t2P w * τ ^ 2)
        + 2 * (((S * r.lamNu2 : Int) : ℝ) * νr ^ 2 + evalInt lnu0P w * νr + evalInt nu0SqP w)
        + 2 * (evalInt opAlphaP w * (τ * η) + evalInt lnuOpP w * νr + evalInt opCP w)
        + 2 * (evalInt opAlpha1P w * (η * (η - 1) ^ 2)
            + evalInt Lnu1 w * ((η - 1) * νr) + evalInt c1P w * τ)
        + 2 * (evalInt weXiP w * η - evalInt xiWeP w * eval x (wEtaP F))
        + 2 * (evalInt stP w * τ + evalInt seP w * η + evalInt steP w * (τ * η)
            + evalInt see2P w * (η * (η - 1) ^ 2) + evalInt ste2P w * (τ * (η - 1) ^ 2))
        + (evalInt twoQ33 w * ((η - 1) ^ 2) ^ 2 + evalInt twoQ11 w * (τ - 1) ^ 2
            + evalInt twoQ22 w * (η - 1) ^ 2 + evalInt twoQ00 w * 1 ^ 2
            + 2 * evalInt twoQ13 w * ((η - 1) ^ 2 * (τ - 1))
            + 2 * evalInt twoQ23 w * ((η - 1) ^ 2 * (η - 1))
            + 2 * evalInt twoQ03 w * ((η - 1) ^ 2 * 1)
            + 2 * evalInt twoQ12 w * ((τ - 1) * (η - 1))
            + 2 * evalInt twoQ01 w * ((τ - 1) * 1)
            + 2 * evalInt twoQ02 w * ((η - 1) * 1)) := by
    simp only [twoQ00, twoQ01, twoQ02, twoQ03, twoQ11, twoQ12, twoQ13, twoQ22, twoQ23, twoQ33,
      lamBase, sumSub0, mu11T, lAP, LnuRem, Lnu1,
      evalInt_add, evalInt_sub, evalInt_scale, evalInt_cons, evalInt_nil,
      hRu_val, hVu, hV2u, hV3u, hrNeg1_eq, hlam1V_eq, hlam2V_eq, hlam3V_eq, hgvtV_eq, hgveV_eq,
      lam0S, m00S, m01S, m11S, mu00S, mu01S, mu11S, lamE3S, lamE4S,
      Int.cast_mul, Int.cast_ofNat, mul_zero, add_zero]
    ring
  have hnn_rhs : 0 ≤ 2 * ((S : ℝ) * (r.lam0 : ℝ) + (S : ℝ) * (r.lam1 : ℝ) * rVal ^ 2
        + (S : ℝ) * (r.lam2 : ℝ) * rVal ^ 4 + (S : ℝ) * (r.lam3 : ℝ) * rVal ^ 6
        + (S : ℝ) * (r.gvt : ℝ) * rVal ^ 2 * (τ - 1)
        + (S : ℝ) * (r.gve : ℝ) * rVal ^ 2 * (η - 1)
        + (S : ℝ) * (r.m00 : ℝ) * (τ - 1) ^ 2 + 2 * (S : ℝ) * (r.m01 : ℝ) * ((τ - 1) * (η - 1))
        + (S : ℝ) * (r.m11 : ℝ) * (η - 1) ^ 2
        + (S : ℝ) * (r.lamE3 : ℝ) * (η - 1) ^ 3 + (S : ℝ) * (r.lamE4 : ℝ) * (η - 1) ^ 4
        + (S : ℝ) * (r.mu00 : ℝ) * eval x (wTauP F)
        + 2 * (S : ℝ) * (r.mu01 : ℝ) * eval x (wTauEtaP F)
        + (S : ℝ) * (r.mu11 : ℝ) * eval x (wEtaP F)
        + ((S * r.lamNu2 : Int) : ℝ) * νr ^ 2 - SR * rVal
        + (3 * τ * evalInt p1 w - 3 * evalInt Rg1 w)
        + ((3 * τ * evalInt p2 w - 3 * evalInt Rg2 w) * (τ - 1) + 2 * σr * evalInt g2 w)
        + ((3 * τ * evalInt p3 w - 3 * evalInt Rg3 w) * (η - 1) + 2 * νr * evalInt g3 w)
        + ((3 * τ * evalInt p8 w - 3 * evalInt Rg8 w) * (η - 1) ^ 2
            + 4 * (η - 1) * νr * evalInt g8 w)
        + (2 * σr * evalInt ps4 w - 4 * (τ - η) * evalInt h4 w)
        + (2 * νr * evalInt ps7 w - 2 * (η - 1) * evalInt h7 w)
        + (2 * (η - 1) * νr * evalInt ps9 w
            + (eval x (wEtaP F) - 2 * (η - 1) ^ 2) * evalInt h9 w)) := by
    rw [hid_seg]
    linarith only [hC_gram, hC_B, hC_nu0, hC_op, hC_nu1, hC_we, hC_bdry, hQ_nn]
  have hp2_eq : evalInt p2 w = SR * p2v := hlin_eq r.phi2
  have hp3_eq : evalInt p3 w = SR * p3v := hlin_eq r.phi3
  have hp8_eq : evalInt p8 w = SR * p8v := hlin_eq r.phi8
  have hps4_eq : evalInt ps4 w = SR * ps4v := hlin_eq r.psi4
  have hps7_eq : evalInt ps7 w = SR * ps7v := hlin_eq r.psi7
  have hps9_eq : evalInt ps9 w = SR * ps9v := hlin_eq r.psi9
  have hg2_eq : evalInt g2 w = SR * G2 := hprim_eq g2Kn r.phi2
  have hg3_eq : evalInt g3 w = SR * G3 := hprim_eq g3Kn r.phi3
  have hg8_eq : evalInt g8 w = SR * G8 := hprim_eq g8Kn r.phi8
  have hh4_eq : evalInt h4 w = SR * H4 := hprim_eq h4Kn r.psi4
  have hh7_eq : evalInt h7 w = SR * H7 := hprim_eq h7Kn r.psi7
  have hh9_eq : evalInt h9 w = SR * H9 := hprim_eq h9Kn r.psi9
  have hRg2_eq : evalInt Rg2 w = SR * (rVal * G2) := hrprim_eq g2Kn r.phi2
  have hRg3_eq : evalInt Rg3 w = SR * (rVal * G3) := hrprim_eq g3Kn r.phi3
  have hRg8_eq : evalInt Rg8 w = SR * (rVal * G8) := hrprim_eq g8Kn r.phi8
  rw [hp1_eq, hRg1_eq, hp2_eq, hp3_eq, hp8_eq, hps4_eq, hps7_eq, hps9_eq,
    hg2_eq, hg3_eq, hg8_eq, hh4_eq, hh7_eq, hh9_eq, hRg2_eq, hRg3_eq, hRg8_eq] at hnn_rhs
  have hSR_diff : 0 ≤ 2 * SR * (eval x (rowBasePoly r F) - rVal
      + (3 * τ * p1v - 3 * rVal * G1)
      + ((3 * τ * p2v - 3 * rVal * G2) * (τ - 1) + 2 * σr * G2)
      + ((3 * τ * p3v - 3 * rVal * G3) * (η - 1) + 2 * νr * G3)
      + ((3 * τ * p8v - 3 * rVal * G8) * (η - 1) ^ 2 + 4 * (η - 1) * νr * G8)
      + (2 * σr * ps4v - 4 * (τ - η) * H4)
      + (2 * νr * ps7v - 2 * (η - 1) * H7)
      + (2 * (η - 1) * νr * ps9v + (eval x (wEtaP F) - 2 * (η - 1) ^ 2) * H9)) := by
    have hdist : 2 * SR * (eval x (rowBasePoly r F) - rVal
        + (3 * τ * p1v - 3 * rVal * G1)
        + ((3 * τ * p2v - 3 * rVal * G2) * (τ - 1) + 2 * σr * G2)
        + ((3 * τ * p3v - 3 * rVal * G3) * (η - 1) + 2 * νr * G3)
        + ((3 * τ * p8v - 3 * rVal * G8) * (η - 1) ^ 2 + 4 * (η - 1) * νr * G8)
        + (2 * σr * ps4v - 4 * (τ - η) * H4)
        + (2 * νr * ps7v - 2 * (η - 1) * H7)
        + (2 * (η - 1) * νr * ps9v + (eval x (wEtaP F) - 2 * (η - 1) ^ 2) * H9))
      = 2 * (SR * eval x (rowBasePoly r F) - SR * rVal
        + (3 * τ * (SR * p1v) - 3 * (SR * (rVal * G1)))
        + ((3 * τ * (SR * p2v) - 3 * (SR * (rVal * G2))) * (τ - 1) + 2 * σr * (SR * G2))
        + ((3 * τ * (SR * p3v) - 3 * (SR * (rVal * G3))) * (η - 1) + 2 * νr * (SR * G3))
        + ((3 * τ * (SR * p8v) - 3 * (SR * (rVal * G8))) * (η - 1) ^ 2
            + 4 * (η - 1) * νr * (SR * G8))
        + (2 * σr * (SR * ps4v) - 4 * (τ - η) * (SR * H4))
        + (2 * νr * (SR * ps7v) - 2 * (η - 1) * (SR * H7))
        + (2 * (η - 1) * νr * (SR * ps9v)
            + (eval x (wEtaP F) - 2 * (η - 1) ^ 2) * (SR * H9))) := by ring
    linarith only [hdist, hbase_eval, hnn_rhs]
  have h2SR : 0 < 2 * SR := mul_pos (by norm_num) hSR_pos
  have hdiff := nonneg_of_mul_nonneg_right hSR_diff h2SR
  linarith only [hdiff]

set_option maxHeartbeats 800000 in
private lemma tail_pointwise_le {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (r : Chaos3SOSRow) (g1Kn : List Int) (K : ℕ) (hkd : 0 < r.kden)
    (hdiv1 : chaos3SOSScale % (9600 * (r.kden : Int)) = 0)
    (hlamNu2 : 0 < r.lamNu2) (hlamE4 : 0 < r.lamE4) (_hdelta : 0 ≤ r.deltaM11)
    (hetaHigh : 0 ≤ 4 * r.lamE4 * r.deltaM11 - r.lamE3 * r.lamE3)
    (hm00 : 0 < r.m00)
    (hmu00 : 0 < r.mu00) (hmu_det : 0 < r.mu00 * r.mu11 - r.mu01 * r.mu01)
    (htailSigns : 0 ≤ r.xt0Tail ∧ 0 ≤ r.xt2Tail ∧ 0 ≤ r.xe0Tail ∧ 0 ≤ r.xe2Tail ∧ 0 ≤ r.xteTail)
    (htail : checkChaos3Tail r (g1Kn.getD K 0) K = true)
    (x : Fin d → ℝ) (hge : rowKnot r K ≤ |eval x F|) :
    let rVal := |eval x F|
    let τ := eval x (tauP F)
    let G1 := rowG1Piece r g1Kn K K rVal
    let p1v := rowPhi1Piece r K K rVal
    rVal ≤ eval x (rowBasePoly r F) + (3 * τ * p1v - 3 * rVal * G1) := by
  intro rVal τ G1 p1v
  set η := eval x (etaP F)
  unfold checkChaos3Tail at htail
  simp only [Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at htail
  obtain ⟨huK_mod, hm2_tail, hm3_tail⟩ := htail
  set uK : ℕ := r.knots.getD K 0
  set aTail : Int := ((uK / 20 : ℕ) : Int)
  have haTail_eq : (aTail : ℝ) = rowKnot r K := by
    unfold aTail rowKnot
    have hdvd : 20 ∣ uK := Nat.dvd_of_mod_eq_zero huK_mod
    obtain ⟨q, hq⟩ := hdvd
    change (((uK / 20 : ℕ) : Int) : ℝ) = (uK : ℝ) / 20
    rw [hq, Nat.mul_div_cancel_left _ (by norm_num)]
    push_cast; ring
  have hr_ge : (aTail : ℝ) ≤ rVal := haTail_eq ▸ hge
  have haTail_nn : 0 ≤ (aTail : ℝ) := by unfold aTail; positivity
  set kd : Int := (r.kden : Int)
  have hkd0 : kd ≠ 0 := Int.natCast_ne_zero.2 hkd.ne'
  have hkd_int_pos : (0 : Int) < kd := Int.natCast_pos.2 hkd
  have hkdR_pos : (0 : ℝ) < (kd : ℝ) := by exact_mod_cast hkd_int_pos
  have hdvd9600 : (9600 * kd) ∣ chaos3SOSScale := Int.dvd_of_emod_eq_zero hdiv1
  have hkMul_R : ((chaos3SOSScale / kd : Int) : ℝ) = (chaos3SOSScale : ℝ) / (kd : ℝ) :=
    int_ediv_cast_eq_div hkd0 (dvd_trans ⟨9600, by ring⟩ hdvd9600)
  have hprimMul_R : ((chaos3SOSScale / (240 * kd) : Int) : ℝ)
      = (chaos3SOSScale : ℝ) / (240 * (kd : ℝ)) := by
    have h1 := int_ediv_cast_eq_div (b := 240 * kd)
      (mul_pos (by norm_num : (0 : Int) < 240) hkd_int_pos).ne'
      (dvd_trans ⟨40, by ring⟩ hdvd9600)
    simpa only [Int.cast_mul, Int.cast_ofNat] using h1
  set SR : ℝ := (chaos3SOSScale : ℝ)
  have hSR_pos : 0 < SR := by unfold SR chaos3SOSScale; norm_num
  set S : Int := chaos3SOSPerScalar
  have hS_pos : (0 : Int) < S := by unfold S chaos3SOSPerScalar; norm_num
  set kMul : Int := chaos3SOSScale / kd
  set primMul : Int := chaos3SOSScale / (240 * kd)
  set p1K : Int := kMul * r.phi1.getD K 0
  set g1Tail : List Int := [primMul * g1Kn.getD K 0 - aTail * p1K, p1K]
  set rK2 : Int := aTail * aTail
  set xt0 : Int := S * r.xt0Tail
  set xt2 : Int := S * r.xt2Tail
  set xe0 : Int := S * r.xe0Tail
  set xe2 : Int := S * r.xe2Tail
  set xte : Int := S * r.xteTail
  set xtTP : List Int := [xt0 - xt2 * rK2, 0, xt2]
  set xeTP : List Int := [xe0 - xe2 * rK2, 0, xe2]
  set m00S : Int := S * r.m00
  set m01S : Int := S * r.m01
  set m11EffS : Int := S * (r.m11 - r.deltaM11)
  set gvtS : Int := S * r.gvt
  set gveS : Int := S * r.gve
  set twoP11 : List Int := [2 * m00S]
  set twoP12 : List Int := [2 * m01S - xte]
  set twoP22 : List Int := [2 * m11EffS]
  set twoP02 : List Int := pSub [-2 * m01S - 2 * m11EffS, 0, gveS] xeTP
  set twoP01 : List Int := pSub [-2 * m00S - 2 * m01S + 3 * p1K, 0, gvtS] xtTP
  set p00Raw : List Int :=
    pSub
      [S * r.lam0 + m00S + 2 * m01S + m11EffS, -chaos3SOSScale,
       S * r.lam1 - gvtS - gveS, 0, S * r.lam2, 0, S * r.lam3]
      (pScale 3 (pMul [0, 1] g1Tail))
  set twoP00 : List Int := pScale 2 p00Raw
  -- Q_tail PSD via quad3_nonneg:
  have hd1_T : 0 < evalInt twoP11 rVal := by
    simp only [twoP11, evalInt_cons, evalInt_nil, mul_zero, add_zero]
    have : 0 < 2 * m00S := mul_pos (by norm_num) (mul_pos hS_pos hm00)
    exact_mod_cast this
  have hd2_T : 0 < evalInt twoP11 rVal * evalInt twoP22 rVal - evalInt twoP12 rVal ^ 2 := by
    simp only [twoP11, twoP22, twoP12, evalInt_cons, evalInt_nil, mul_zero, add_zero]
    exact_mod_cast hm2_tail
  have hd3_T : 0 ≤ symDet3 (evalInt twoP11 rVal) (evalInt twoP12 rVal) (evalInt twoP01 rVal)
      (evalInt twoP22 rVal) (evalInt twoP02 rVal) (evalInt twoP00 rVal) := by
    have hv := (rayIntStrictOK_sound hm3_tail hr_ge).le
    rwa [evalInt_pSymDet3] at hv
  have hQ_tail := quad3_nonneg (x0 := τ) (x1 := η) (x2 := 1) hd1_T hd2_T hd3_T
  -- w-cone PSD:
  have hw_cone : 0 ≤ (S : ℝ) * (r.mu00 : ℝ) * eval x (wTauP F)
      + 2 * ((S : ℝ) * (r.mu01 : ℝ)) * eval x (wTauEtaP F)
      + (S : ℝ) * (r.mu11 : ℝ) * eval x (wEtaP F) := by
    have hsum : (S : ℝ) * (r.mu00 : ℝ) * eval x (wTauP F)
          + 2 * ((S : ℝ) * (r.mu01 : ℝ)) * eval x (wTauEtaP F)
          + (S : ℝ) * (r.mu11 : ℝ) * eval x (wEtaP F)
        = ∑ i : Fin d, ((S : ℝ) * (r.mu00 : ℝ) * eval x (pderiv i (tauP F)) ^ 2
            + 2 * ((S : ℝ) * (r.mu01 : ℝ))
                * (eval x (pderiv i (tauP F)) * eval x (pderiv i (etaP F)))
            + (S : ℝ) * (r.mu11 : ℝ) * eval x (pderiv i (etaP F)) ^ 2) := by
      unfold wTauP wTauEtaP wEtaP gam
      simp only [map_sum, map_mul, sq, Finset.mul_sum, ← Finset.sum_add_distrib]
    rw [hsum]
    refine Finset.sum_nonneg fun i _ ↦ quad2_nonneg ?_ ?_
    · exact_mod_cast mul_pos hS_pos hmu00
    · have : 0 < (S * r.mu00) * (S * r.mu11) - (S * r.mu01) ^ 2 := by
        have h1 : (S * r.mu00) * (S * r.mu11) - (S * r.mu01) ^ 2
            = S ^ 2 * (r.mu00 * r.mu11 - r.mu01 * r.mu01) := by ring
        rw [h1]; exact mul_pos (by positivity) hmu_det
      have hR : (0 : ℝ) < (((S * r.mu00) * (S * r.mu11) - (S * r.mu01) ^ 2 : Int) : ℝ) :=
        by exact_mod_cast this
      push_cast at hR; linarith
  -- eta_high cone PSD:
  have heta_cone : 0 ≤ 2 * ((S : ℝ) * (r.lamE4 : ℝ)) * ((η - 1) ^ 2) ^ 2
      + 2 * ((S : ℝ) * (r.lamE3 : ℝ)) * ((η - 1) ^ 2 * (η - 1))
      + 2 * ((S : ℝ) * (r.deltaM11 : ℝ)) * (η - 1) ^ 2 := by
    refine quad2_nonneg ?_ ?_
    · have : 0 < 2 * (S * r.lamE4) := mul_pos (by norm_num) (mul_pos hS_pos hlamE4)
      exact_mod_cast this
    · have : 0 ≤ 4 * (S * r.lamE4) * (S * r.deltaM11) - (S * r.lamE3) ^ 2 := by
        have h1 : 4 * (S * r.lamE4) * (S * r.deltaM11) - (S * r.lamE3) ^ 2
            = S ^ 2 * (4 * r.lamE4 * r.deltaM11 - r.lamE3 * r.lamE3) := by ring
        rw [h1]; exact mul_nonneg (sq_nonneg S) hetaHigh
      have hR : (0 : ℝ) ≤ ((4 * (S * r.lamE4) * (S * r.deltaM11) - (S * r.lamE3) ^ 2 : Int) : ℝ) :=
        by exact_mod_cast this
      push_cast at hR; linarith
  -- Tail boundary cones:
  have hτ_nn : 0 ≤ τ := eval_tauP_nonneg F x
  have hη_nn : 0 ≤ η := eval_etaP_nonneg F x
  have hr2_ge : (rK2 : ℝ) ≤ rVal ^ 2 := by
    have hrK2_eq : (rK2 : ℝ) = (aTail : ℝ) ^ 2 := by dsimp only [rK2]; push_cast; ring
    rw [hrK2_eq]
    exact pow_le_pow_left₀ haTail_nn hr_ge 2
  have hxt_nn : 0 ≤ evalInt xtTP rVal := by
    simp only [xtTP, evalInt_cons, evalInt_nil, mul_zero, add_zero, Int.cast_sub, Int.cast_mul,
      Int.cast_zero]
    have h0 : (0 : ℝ) ≤ (xt0 : ℝ) := by exact_mod_cast mul_nonneg hS_pos.le htailSigns.1
    have h2 : (0 : ℝ) ≤ (xt2 : ℝ) := by exact_mod_cast mul_nonneg hS_pos.le htailSigns.2.1
    have hmul : 0 ≤ (xt2 : ℝ) * (rVal ^ 2 - (rK2 : ℝ)) := mul_nonneg h2 (sub_nonneg.2 hr2_ge)
    linarith only [h0, hmul]
  have hxe_nn : 0 ≤ evalInt xeTP rVal := by
    simp only [xeTP, evalInt_cons, evalInt_nil, mul_zero, add_zero, Int.cast_sub, Int.cast_mul,
      Int.cast_zero]
    have h0 : (0 : ℝ) ≤ (xe0 : ℝ) := by exact_mod_cast mul_nonneg hS_pos.le htailSigns.2.2.1
    have h2 : (0 : ℝ) ≤ (xe2 : ℝ) := by exact_mod_cast mul_nonneg hS_pos.le htailSigns.2.2.2.1
    have hmul : 0 ≤ (xe2 : ℝ) * (rVal ^ 2 - (rK2 : ℝ)) := mul_nonneg h2 (sub_nonneg.2 hr2_ge)
    linarith only [h0, hmul]
  have hxte_nn : (0 : ℝ) ≤ (xte : ℝ) :=
    by exact_mod_cast mul_nonneg hS_pos.le htailSigns.2.2.2.2
  have htail_bdry : 0 ≤ evalInt xtTP rVal * τ + evalInt xeTP rVal * η + (xte : ℝ) * (τ * η) :=
    add_nonneg (add_nonneg (mul_nonneg hxt_nn hτ_nn) (mul_nonneg hxe_nn hη_nn))
      (mul_nonneg hxte_nn (mul_nonneg hτ_nn hη_nn))
  have hnu_nn : 0 ≤ (S : ℝ) * (r.lamNu2 : ℝ) * eval x (nuP F) ^ 2 := by
    have : (0 : ℝ) < (S : ℝ) * (r.lamNu2 : ℝ) := by exact_mod_cast mul_pos hS_pos hlamNu2
    exact mul_nonneg this.le (sq_nonneg _)
  -- Bridge G1, p1v on tail:
  have hkd_eq : (kd : ℝ) = (r.kden : ℝ) := Int.cast_natCast r.kden
  have hp1K_eq : (p1K : ℝ) = SR * p1v := by
    simp only [p1K, Int.cast_mul, hkMul_R, p1v, rowPhi1Piece, lt_irrefl, ↓reduceIte, ← hkd_eq]
    field_simp [hkdR_pos.ne']
  have hg1T_eq : evalInt g1Tail rVal = SR * G1 := by
    simp only [g1Tail, evalInt_cons, evalInt_nil, mul_zero, add_zero, Int.cast_sub, Int.cast_mul,
      hprimMul_R, hp1K_eq, haTail_eq, G1, rowG1Piece, lt_irrefl, ↓reduceIte, p1v, rowPhi1Piece,
      ← hkd_eq]
    field_simp [hkdR_pos.ne']; ring
  have hF_even2 : eval x F ^ 2 = rVal ^ 2 := (sq_abs (eval x F)).symm
  have hF_even4 : eval x F ^ 4 = rVal ^ 4 := by
    rw [show (4 : ℕ) = 2 * 2 from rfl, pow_mul, hF_even2, ← pow_mul]
  have hF_even6 : eval x F ^ 6 = rVal ^ 6 := by
    rw [show (6 : ℕ) = 2 * 3 from rfl, pow_mul, hF_even2, ← pow_mul]
  have hsc_eq : ∀ v : Int, SR * rowScR v = (S : ℝ) * (v : ℝ) := fun v ↦ by
    unfold SR rowScR chaos3SOSScale chaos3ScalarScale S chaos3SOSPerScalar
    norm_num; ring
  have hbase_eq : SR * eval x (rowBasePoly r F)
      = (S : ℝ) * (r.lam0 : ℝ) + (S : ℝ) * (r.lam1 : ℝ) * rVal ^ 2
        + (S : ℝ) * (r.lam2 : ℝ) * rVal ^ 4 + (S : ℝ) * (r.lam3 : ℝ) * rVal ^ 6
        + (S : ℝ) * (r.gvt : ℝ) * rVal ^ 2 * (τ - 1)
        + (S : ℝ) * (r.gve : ℝ) * rVal ^ 2 * (η - 1)
        + (S : ℝ) * (r.m00 : ℝ) * (τ - 1) ^ 2 + 2 * (S : ℝ) * (r.m01 : ℝ) * ((τ - 1) * (η - 1))
        + (S : ℝ) * (r.m11 : ℝ) * (η - 1) ^ 2
        + (S : ℝ) * (r.lamE3 : ℝ) * (η - 1) ^ 3 + (S : ℝ) * (r.lamE4 : ℝ) * (η - 1) ^ 4
        + (S : ℝ) * (r.mu00 : ℝ) * eval x (wTauP F)
        + 2 * (S : ℝ) * (r.mu01 : ℝ) * eval x (wTauEtaP F)
        + (S : ℝ) * (r.mu11 : ℝ) * eval x (wEtaP F)
        + (S : ℝ) * (r.lamNu2 : ℝ) * eval x (nuP F) ^ 2 := by
    unfold rowBasePoly
    simp only [map_add, map_sub, map_mul, map_pow, map_one, eval_C, hF_even2, hF_even4, hF_even6]
    linear_combination
      hsc_eq r.lam0 + rVal ^ 2 * hsc_eq r.lam1 + rVal ^ 4 * hsc_eq r.lam2
      + rVal ^ 6 * hsc_eq r.lam3 + rVal ^ 2 * (τ - 1) * hsc_eq r.gvt
      + rVal ^ 2 * (η - 1) * hsc_eq r.gve + (τ - 1) ^ 2 * hsc_eq r.m00
      + 2 * ((τ - 1) * (η - 1)) * hsc_eq r.m01 + (η - 1) ^ 2 * hsc_eq r.m11
      + (η - 1) ^ 3 * hsc_eq r.lamE3 + (η - 1) ^ 4 * hsc_eq r.lamE4
      + eval x (wTauP F) * hsc_eq r.mu00 + 2 * eval x (wTauEtaP F) * hsc_eq r.mu01
      + eval x (wEtaP F) * hsc_eq r.mu11 + eval x (nuP F) ^ 2 * hsc_eq r.lamNu2
  have hid_tail : 2 * SR * (eval x (rowBasePoly r F) - rVal + (3 * τ * p1v - 3 * rVal * G1))
      = 2 * ((S : ℝ) * (r.mu00 : ℝ) * eval x (wTauP F)
          + 2 * ((S : ℝ) * (r.mu01 : ℝ)) * eval x (wTauEtaP F)
          + (S : ℝ) * (r.mu11 : ℝ) * eval x (wEtaP F))
        + 2 * ((S : ℝ) * (r.lamNu2 : ℝ) * eval x (nuP F) ^ 2)
        + (2 * ((S : ℝ) * (r.lamE4 : ℝ)) * ((η - 1) ^ 2) ^ 2
            + 2 * ((S : ℝ) * (r.lamE3 : ℝ)) * ((η - 1) ^ 2 * (η - 1))
            + 2 * ((S : ℝ) * (r.deltaM11 : ℝ)) * (η - 1) ^ 2)
        + 2 * (evalInt xtTP rVal * τ + evalInt xeTP rVal * η + (xte : ℝ) * (τ * η))
        + (evalInt twoP11 rVal * τ ^ 2 + evalInt twoP22 rVal * η ^ 2
            + evalInt twoP00 rVal * 1 ^ 2 + 2 * evalInt twoP12 rVal * (τ * η)
            + 2 * evalInt twoP01 rVal * (τ * 1) + 2 * evalInt twoP02 rVal * (η * 1)) := by
    have hmul : 2 * SR * (eval x (rowBasePoly r F) - rVal + (3 * τ * p1v - 3 * rVal * G1))
        = 2 * (SR * eval x (rowBasePoly r F) - SR * rVal
            + 3 * τ * (SR * p1v) - 3 * rVal * (SR * G1)) := by ring
    rw [hmul, hbase_eq, ← hp1K_eq, ← hg1T_eq]
    simp only [twoP11, twoP12, twoP22, twoP01, twoP02, twoP00, p00Raw,
      evalInt_sub, evalInt_scale, evalInt_mul, evalInt_cons, evalInt_nil,
      m00S, m01S, m11EffS, gvtS, gveS, SR,
      Int.cast_add, Int.cast_sub, Int.cast_mul, Int.cast_neg, Int.cast_ofNat, Int.cast_one,
      Int.cast_zero, mul_zero, add_zero]
    ring
  have hnn : 0 ≤ 2 * SR * (eval x (rowBasePoly r F) - rVal + (3 * τ * p1v - 3 * rVal * G1)) := by
    rw [hid_tail]
    linarith [hw_cone, hnu_nn, heta_cone, htail_bdry, hQ_tail]
  have h2SR : 0 < 2 * SR := by positivity
  have hdiff := nonneg_of_mul_nonneg_right hnn h2SR
  linarith

/-! ### Section 6: Stein bracket expectations, 4-corner envelope, and `chaos3SOSRow_sound` -/

private lemma odd_bracket_integrable_zero {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : ouL F = -(3 * F)) (W : MvPolynomial (Fin d) ℝ)
    {G φ : ℝ → ℝ} (hderiv : ∀ t, HasDerivAt G (φ t) t) (hG0 : G 0 = 0)
    (hbnd : ∃ M ≥ 0, (∀ t, |G t| ≤ M * (1 + t ^ 4)) ∧ (∀ t, |φ t| ≤ M * (1 + t ^ 4))) :
    Integrable (fun x ↦ (3 * eval x (tauP F) * φ |eval x F| - 3 * |eval x F| * G |eval x F|)
        * eval x W + realSgn (eval x F) * eval x (gam F W) * G |eval x F|) (stdGaussian d) ∧
    ∫ x, ((3 * eval x (tauP F) * φ |eval x F| - 3 * |eval x F| * G |eval x F|) * eval x W
        + realSgn (eval x F) * eval x (gam F W) * G |eval x F|) ∂(stdGaussian d) = 0 := by
  obtain ⟨M, hM, hbG, hbP⟩ := hbnd
  have hg : PolyBoundC1 (oddExt G) (fun t ↦ φ |t|) M 2 :=
    polyBoundC1_oddExt hderiv hG0 hM (fun t _ ↦ hbG t) (fun t _ ↦ hbP t)
  have hint0 : Integrable (fun x ↦
      eval x (3 * tauP F * W) * (fun t ↦ φ |t|) (eval x F)
        - eval x (3 * F * W) * oddExt G (eval x F)
        + eval x (gam F W) * oddExt G (eval x F)) (stdGaussian d) :=
    ((hg.integrable' (3 * tauP F * W) F).sub (hg.integrable (3 * F * W) F)).add
      (hg.integrable (gam F W) F)
  have hint : Integrable (fun x ↦
      (3 * eval x (tauP F) * φ |eval x F| - 3 * |eval x F| * G |eval x F|) * eval x W
        + realSgn (eval x F) * eval x (gam F W) * G |eval x F|) (stdGaussian d) :=
    hint0.congr (Filter.Eventually.of_forall fun x ↦ by
      have hmul : eval x F * oddExt G (eval x F) = |eval x F| * G |eval x F| := by
        unfold oddExt; rw [← mul_assoc, mul_realSgn_self]
      unfold oddExt at *
      simp only [map_mul, map_ofNat]
      linear_combination -3 * eval x W * hmul)
  exact ⟨hint, chaos3_odd_bracket (k := 2) hF W hderiv hG0 hM
    (fun t _ ↦ hbG t) (fun t _ ↦ hbP t)⟩

private lemma even_bracket_integrable_zero {d : ℕ} (F W : MvPolynomial (Fin d) ℝ)
    {H ψ : ℝ → ℝ} (hderiv : ∀ t, HasDerivAt H (ψ t) t) (hψ0 : ψ 0 = 0)
    (hbnd : ∃ M ≥ 0, (∀ t, |H t| ≤ M * (1 + t ^ 4)) ∧ (∀ t, |ψ t| ≤ M * (1 + t ^ 4))) :
    Integrable (fun x ↦ realSgn (eval x F) * eval x (gam F W) * ψ |eval x F|
        + eval x (ouL W) * H |eval x F|) (stdGaussian d) ∧
    ∫ x, (realSgn (eval x F) * eval x (gam F W) * ψ |eval x F|
        + eval x (ouL W) * H |eval x F|) ∂(stdGaussian d) = 0 := by
  obtain ⟨M, hM, hbH, hbP⟩ := hbnd
  have hg : PolyBoundC1 (evenExt H) (fun t ↦ realSgn t * ψ |t|) M 2 :=
    polyBoundC1_evenExt hderiv hψ0 hM (fun t _ ↦ hbH t) (fun t _ ↦ hbP t)
  have hint0 : Integrable (fun x ↦
      eval x (gam F W) * (fun t ↦ realSgn t * ψ |t|) (eval x F)
        + eval x (ouL W) * evenExt H (eval x F)) (stdGaussian d) :=
    (hg.integrable' (gam F W) F).add (hg.integrable (ouL W) F)
  have hint : Integrable (fun x ↦ realSgn (eval x F) * eval x (gam F W) * ψ |eval x F|
      + eval x (ouL W) * H |eval x F|) (stdGaussian d) :=
    hint0.congr (Filter.Eventually.of_forall fun x ↦ by unfold evenExt; ring)
  exact ⟨hint, chaos3_even_bracket (k := 2) F W hderiv hψ0 hM
    (fun t _ ↦ hbH t) (fun t _ ↦ hbP t)⟩

/-- Pure-algebra tangent lower bound `s √s ≥ (3/2) r s - (1/2) r³`. -/
private lemma s32_tangent_le {s r : ℝ} (hs : 0 ≤ s) (hr : 0 ≤ r) :
    3 / 2 * r * s - 1 / 2 * r ^ 3 ≤ s * √s := by
  set t := √s
  have ht0 : 0 ≤ t := Real.sqrt_nonneg s
  have ht2 : t ^ 2 = s := Real.sq_sqrt hs
  have hid : t ^ 3 - (3 / 2 * r * t ^ 2 - 1 / 2 * r ^ 3)
      = 1 / 2 * (t - r) ^ 2 * (2 * t + r) := by ring
  have hnn : 0 ≤ t ^ 3 - (3 / 2 * r * t ^ 2 - 1 / 2 * r ^ 3) := by rw [hid]; positivity
  rw [← ht2]
  nlinarith

/-- Pure-algebra secant upper bound `s √s ≤ (1 - λ) σ₀ + λ σ₁` on `[s₀, s₁]`. -/
private lemma s32_secant_ge {s s0 s1 sig0 sig1 lam : ℝ}
    (hs0 : 0 ≤ s0) (hs1 : 0 ≤ s1) (hl0 : 0 ≤ lam) (hl1 : lam ≤ 1)
    (hsig0_nn : 0 ≤ sig0) (hsig0 : s0 ^ 3 ≤ sig0 ^ 2)
    (hsig1_nn : 0 ≤ sig1) (hsig1 : s1 ^ 3 ≤ sig1 ^ 2)
    (hs_eq : s = (1 - lam) * s0 + lam * s1) :
    s * √s ≤ (1 - lam) * sig0 + lam * sig1 := by
  set u := 1 - lam
  have hu : 0 ≤ u := sub_nonneg.2 hl1
  set a := √s0
  set b := √s1
  have ha0 : 0 ≤ a := Real.sqrt_nonneg s0
  have hb0 : 0 ≤ b := Real.sqrt_nonneg s1
  have ha2 : a ^ 2 = s0 := Real.sq_sqrt hs0
  have hb2 : b ^ 2 = s1 := Real.sq_sqrt hs1
  have hs_nn : 0 ≤ s := by rw [hs_eq]; positivity
  have ha3 : a ^ 3 ≤ sig0 := by
    have hsq : (a ^ 3) ^ 2 ≤ sig0 ^ 2 := by
      rw [show (a ^ 3) ^ 2 = (a ^ 2) ^ 3 by ring, ha2]; exact hsig0
    nlinarith [sq_nonneg (sig0 - a ^ 3), pow_nonneg ha0 3]
  have hb3 : b ^ 3 ≤ sig1 := by
    have hsq : (b ^ 3) ^ 2 ≤ sig1 ^ 2 := by
      rw [show (b ^ 3) ^ 2 = (b ^ 2) ^ 3 by ring, hb2]; exact hsig1
    nlinarith [sq_nonneg (sig1 - b ^ 3), pow_nonneg hb0 3]
  have hid : (u + lam) * (u * a ^ 3 + lam * b ^ 3) ^ 2 - (u * a ^ 2 + lam * b ^ 2) ^ 3
      = u * lam * (a - b) ^ 2 * (u * a ^ 3 * (a + 2 * b) + lam * b ^ 3 * (2 * a + b)) := by ring
  have huv1 : u + lam = 1 := by simp [u]
  have h1 : (u * a ^ 2 + lam * b ^ 2) ^ 3 ≤ (u * a ^ 3 + lam * b ^ 3) ^ 2 := by
    have hnn : 0 ≤ (u + lam) * (u * a ^ 3 + lam * b ^ 3) ^ 2
        - (u * a ^ 2 + lam * b ^ 2) ^ 3 := by rw [hid]; positivity
    rw [huv1, one_mul] at hnn; linarith
  have hs3 : (s * √s) ^ 2 = (u * a ^ 2 + lam * b ^ 2) ^ 3 := by
    rw [mul_pow, Real.sq_sqrt hs_nn, hs_eq, ← ha2, ← hb2]; ring
  have hlin : u * a ^ 3 + lam * b ^ 3 ≤ u * sig0 + lam * sig1 := by nlinarith
  have h2 : (u * a ^ 3 + lam * b ^ 3) ^ 2 ≤ (u * sig0 + lam * sig1) ^ 2 := by
    have : 0 ≤ u * a ^ 3 + lam * b ^ 3 := by positivity
    nlinarith
  have hsq_all : (s * √s) ^ 2 ≤ (u * sig0 + lam * sig1) ^ 2 := by linarith
  have hrhs_nn : 0 ≤ u * sig0 + lam * sig1 := by positivity
  nlinarith [sq_nonneg (u * sig0 + lam * sig1 - s * √s), Real.sqrt_nonneg s]

private lemma le_of_sq_le_sq_of_nonneg {x y : ℝ} (hy : 0 ≤ y) (h : x ^ 2 ≤ y ^ 2) : x ≤ y := by
  nlinarith [sq_nonneg (y + x)]

/-- Pure-algebra secant upper bound `s² √s ≤ (1 - λ) (s₀ σ₀) + λ (s₁ σ₁)` on `[s₀, s₁]`. -/
private lemma s52_secant_ge {s s0 s1 sig0 sig1 lam : ℝ}
    (hs0 : 0 ≤ s0) (hs1 : 0 ≤ s1) (hl0 : 0 ≤ lam) (hl1 : lam ≤ 1)
    (hsig0_nn : 0 ≤ sig0) (hsig0 : s0 ^ 3 ≤ sig0 ^ 2)
    (hsig1_nn : 0 ≤ sig1) (hsig1 : s1 ^ 3 ≤ sig1 ^ 2)
    (hs_eq : s = (1 - lam) * s0 + lam * s1) :
    s ^ 2 * √s ≤ (1 - lam) * (s0 * sig0) + lam * (s1 * sig1) := by
  set u := 1 - lam
  have hu : 0 ≤ u := sub_nonneg.2 hl1
  set a := √s0
  set b := √s1
  have ha0 : 0 ≤ a := Real.sqrt_nonneg s0
  have hb0 : 0 ≤ b := Real.sqrt_nonneg s1
  have ha2 : a ^ 2 = s0 := Real.sq_sqrt hs0
  have hb2 : b ^ 2 = s1 := Real.sq_sqrt hs1
  have hs_nn : 0 ≤ s := by rw [hs_eq]; exact add_nonneg (mul_nonneg hu hs0) (mul_nonneg hl0 hs1)
  have ha3 : a ^ 3 ≤ sig0 :=
    le_of_sq_le_sq_of_nonneg hsig0_nn
      (by rw [show (a ^ 3) ^ 2 = (a ^ 2) ^ 3 by ring, ha2]; exact hsig0)
  have hb3 : b ^ 3 ≤ sig1 :=
    le_of_sq_le_sq_of_nonneg hsig1_nn
      (by rw [show (b ^ 3) ^ 2 = (b ^ 2) ^ 3 by ring, hb2]; exact hsig1)
  have h1 : (u * a ^ 2 + lam * b ^ 2) ^ 5 ≤ (u * a ^ 5 + lam * b ^ 5) ^ 2 := by
    have hq1 : 0 ≤ u ^ 3 * (3 * a ^ 8 + 6 * a ^ 7 * b + 4 * a ^ 6 * b ^ 2 + 2 * a ^ 5 * b ^ 3) :=
      by positivity
    have hq2 : 0 ≤ u ^ 2 * lam * (3 * a ^ 8 + 6 * a ^ 7 * b + 9 * a ^ 6 * b ^ 2
        + 12 * a ^ 5 * b ^ 3 + 5 * a ^ 4 * b ^ 4 + 4 * a ^ 3 * b ^ 5 + 3 * a ^ 2 * b ^ 6
        + 2 * a * b ^ 7 + b ^ 8) := by positivity
    have hq3 : 0 ≤ u * lam ^ 2 * (a ^ 8 + 2 * a ^ 7 * b + 3 * a ^ 6 * b ^ 2 + 4 * a ^ 5 * b ^ 3
        + 5 * a ^ 4 * b ^ 4 + 12 * a ^ 3 * b ^ 5 + 9 * a ^ 2 * b ^ 6 + 6 * a * b ^ 7
        + 3 * b ^ 8) := by positivity
    have hq4 : 0 ≤ lam ^ 3 * (2 * a ^ 3 * b ^ 5 + 4 * a ^ 2 * b ^ 6 + 6 * a * b ^ 7
        + 3 * b ^ 8) := by positivity
    have hq_all := add_nonneg (add_nonneg (add_nonneg hq1 hq2) hq3) hq4
    have hid : (u + lam) ^ 3 * (u * a ^ 5 + lam * b ^ 5) ^ 2 - (u * a ^ 2 + lam * b ^ 2) ^ 5
        = u * lam * (a - b) ^ 2 * (u ^ 3 * (3 * a ^ 8 + 6 * a ^ 7 * b + 4 * a ^ 6 * b ^ 2
            + 2 * a ^ 5 * b ^ 3)
          + u ^ 2 * lam * (3 * a ^ 8 + 6 * a ^ 7 * b + 9 * a ^ 6 * b ^ 2 + 12 * a ^ 5 * b ^ 3
            + 5 * a ^ 4 * b ^ 4 + 4 * a ^ 3 * b ^ 5 + 3 * a ^ 2 * b ^ 6 + 2 * a * b ^ 7 + b ^ 8)
          + u * lam ^ 2 * (a ^ 8 + 2 * a ^ 7 * b + 3 * a ^ 6 * b ^ 2 + 4 * a ^ 5 * b ^ 3
            + 5 * a ^ 4 * b ^ 4 + 12 * a ^ 3 * b ^ 5 + 9 * a ^ 2 * b ^ 6 + 6 * a * b ^ 7
            + 3 * b ^ 8)
          + lam ^ 3 * (2 * a ^ 3 * b ^ 5 + 4 * a ^ 2 * b ^ 6 + 6 * a * b ^ 7 + 3 * b ^ 8)) :=
      by ring
    have huv1 : u + lam = 1 := by simp [u]
    have hnn : 0 ≤ (u + lam) ^ 3 * (u * a ^ 5 + lam * b ^ 5) ^ 2
        - (u * a ^ 2 + lam * b ^ 2) ^ 5 := by
      rw [hid]; exact mul_nonneg (mul_nonneg (mul_nonneg hu hl0) (sq_nonneg _)) hq_all
    rw [huv1, one_pow, one_mul] at hnn; linarith only [hnn]
  have hs5 : (s ^ 2 * √s) ^ 2 = (u * a ^ 2 + lam * b ^ 2) ^ 5 := by
    rw [mul_pow, Real.sq_sqrt hs_nn, hs_eq, ← ha2, ← hb2]; ring
  have ha5 : a ^ 5 ≤ s0 * sig0 := by
    rw [← ha2, show a ^ 5 = a ^ 2 * a ^ 3 by ring]
    exact mul_le_mul_of_nonneg_left ha3 (sq_nonneg a)
  have hb5 : b ^ 5 ≤ s1 * sig1 := by
    rw [← hb2, show b ^ 5 = b ^ 2 * b ^ 3 by ring]
    exact mul_le_mul_of_nonneg_left hb3 (sq_nonneg b)
  have hlin : u * a ^ 5 + lam * b ^ 5 ≤ u * (s0 * sig0) + lam * (s1 * sig1) :=
    add_le_add (mul_le_mul_of_nonneg_left ha5 hu) (mul_le_mul_of_nonneg_left hb5 hl0)
  have hlhs_nn : 0 ≤ u * a ^ 5 + lam * b ^ 5 :=
    add_nonneg (mul_nonneg hu (pow_nonneg ha0 5)) (mul_nonneg hl0 (pow_nonneg hb0 5))
  have h2 : (u * a ^ 5 + lam * b ^ 5) ^ 2 ≤ (u * (s0 * sig0) + lam * (s1 * sig1)) ^ 2 :=
    pow_le_pow_left₀ hlhs_nn hlin 2
  have hsq_all : (s ^ 2 * √s) ^ 2 ≤ (u * (s0 * sig0) + lam * (s1 * sig1)) ^ 2 := by
    linarith only [hs5, h1, h2]
  have hrhs_nn : 0 ≤ u * (s0 * sig0) + lam * (s1 * sig1) :=
    add_nonneg (mul_nonneg hu (mul_nonneg hs0 hsig0_nn)) (mul_nonneg hl0 (mul_nonneg hs1 hsig1_nn))
  exact le_of_sq_le_sq_of_nonneg hrhs_nn hsq_all

section corner_sec

private lemma chaos3ScalarScale_pos_Q : (0 : ℚ) < (chaos3ScalarScale : ℚ) := by
  unfold chaos3ScalarScale; norm_num

private lemma chaos3CornerDen_pos_R : (0 : ℝ) < (chaos3CornerDen : ℝ) := by
  unfold chaos3CornerDen; norm_num

private lemma hscQ_cast_helper (v : Int) :
    (((v : ℚ) / (chaos3ScalarScale : ℚ) : ℚ) : ℝ) = rowScR v := by
  simp [rowScR]

private lemma corner_quad_helper {a b D N R q : ℝ} (ha : a = D * N) (hb : b = D * R)
    (h1 : 0 < a) (h2 : 0 < a * a - b * b * q) :
    0 < D * N ∧ 0 < D ^ 2 * (N ^ 2 - R ^ 2 * q) := by
  rw [ha] at h1
  rw [ha, hb] at h2
  refine ⟨h1, ?_⟩
  have hid : D * N * (D * N) - D * R * (D * R) * q = D ^ 2 * (N ^ 2 - R ^ 2 * q) := by ring
  linarith only [h2, hid]

set_option allowUnsafeReducibility true in
attribute [local irreducible] chaos3ScalarScale chaos3CornerDen

set_option maxHeartbeats 800000 in
set_option maxRecDepth 100000 in
/-- Soundness of one `(s_ep, θ)` corner check at a point `x ∈ [r.xLo, 1]`. -/
private lemma corner_pos_at_x (r : Chaos3SOSRow) (sEp sigSec theta : ℚ)
    (hc : checkChaos3Corner r sEp sigSec theta = true)
    {x : ℝ} (hxLo : (r.xLo : ℝ) ≤ x) (hx1 : x ≤ 1) :
    let lam0 := rowScR r.lam0
    let lam1 := rowScR r.lam1
    let lam2 := rowScR r.lam2
    let lam3 := rowScR r.lam3
    let m00 := rowScR r.m00
    let m01 := rowScR r.m01
    let m11 := rowScR r.m11
    let mu00 := rowScR r.mu00
    let mu01 := rowScR r.mu01
    let mu11 := rowScR r.mu11
    let gvt := rowScR r.gvt
    let gve := rowScR r.gve
    let lamNu2 := rowScR r.lamNu2
    let lamE3 := rowScR r.lamE3
    let lamE4 := rowScR r.lamE4
    let le3Pos : ℝ := if 0 < r.lamE3 then lamE3 else 0
    let le3Neg : ℝ := if r.lamE3 < 0 then -lamE3 else 0
    let C0 : ℝ := lam0 + lam1 + 3 * lam2 + 15 * lam3
    let Cs : ℝ := lam2 + 15 * lam3 + gvt / 3
    let Cm : ℝ := 8 * m00 + 8 * m01 + 2 * m11 + 16 * mu00 + 16 * mu01 + 4 * mu11 + 6 * gve
    let Cu : ℝ := 6 * m00 + 24 * mu00
    let sMid : ℝ := ((r.sLo : ℝ) + (r.sHi : ℝ)) / 2
    let sigTan : ℝ := 3 / 2 * (r.rAnch : ℝ) * (sEp : ℝ) - 1 / 2 * (r.rAnch : ℝ) ^ 3
    let ssqSec : ℝ := ((r.sLo : ℝ) + (r.sHi : ℝ)) * (sEp : ℝ) - (r.sLo : ℝ) * (r.sHi : ℝ)
    let ssqTan : ℝ := 2 * sMid * (sEp : ℝ) - sMid * sMid
    let s52Sec : ℝ := (sEp : ℝ) * (sigSec : ℝ)
    let q : ℝ := 36 + 54 * x ^ 2
    let p6 : ℝ := 32400 * x + 9720 * x ^ 2 + 14580 * x ^ 3
    let cQ1Pos : ℝ := (1 - (theta : ℝ)) * (4320 * lam3 + 8 * le3Neg) * ssqTan
    let cQ1Neg : ℝ :=
      ((1 - (theta : ℝ)) * (9 * lamNu2 + 8 * le3Pos) + (12 + 48 * (theta : ℝ)) * lamE4) * ssqSec
    let Nval : ℝ := ((r.bound : ℝ) - C0 - (sEp : ℝ) * Cs) * q ^ 3
      - ((sEp : ℝ) * Cm + (sEp : ℝ) * Cu * x ^ 2) * q ^ 2 + (cQ1Pos - cQ1Neg) * q
    let Rval : ℝ :=
      (lam3 * (sigSec : ℝ) * p6
        + ((lamNu2 * (6 + 9 * (theta : ℝ)) + 8 * (theta : ℝ) * le3Pos) * (sigSec : ℝ)
            - (theta : ℝ) * (4320 * lam3 + 8 * le3Neg) * sigTan)) * q
        + (1 - (theta : ℝ)) * 48 * lamE4 * s52Sec
    0 < Nval - √q * Rval := by
  intro lam0 lam1 lam2 lam3 m00 m01 m11 mu00 mu01 mu11 gvt gve lamNu2 lamE3 lamE4
    le3Pos le3Neg C0 Cs Cm Cu sMid sigTan ssqSec ssqTan s52Sec q p6 cQ1Pos cQ1Neg Nval Rval
  unfold checkChaos3Corner at hc
  simp only [Bool.and_eq_true, List.all_cons, List.all_nil, and_true, decide_eq_true_eq] at hc
  obtain ⟨⟨⟨d1, d2, d3, d4, d5, d6, d7⟩, hN_ok⟩, hNR_ok⟩ := hc
  have hDR_pos : (0 : ℝ) < (chaos3CornerDen : ℝ) := chaos3CornerDen_pos_R
  have hq_pos : 0 < q := by simp only [q]; positivity
  have hx1' : x ≤ ((1 : ℚ) : ℝ) := by simpa using hx1
  have hN_val := segRatStrictOK_sound hN_ok hxLo hx1'
  have hNR_val := segRatStrictOK_sound hNR_ok hxLo hx1'
  have hle3Pos_cast :
      ((if (0 : ℚ) < (r.lamE3 : ℚ) / (chaos3ScalarScale : ℚ)
          then (r.lamE3 : ℚ) / (chaos3ScalarScale : ℚ) else 0 : ℚ) : ℝ) = le3Pos := by
    have hpos_iff : (0 : ℚ) < (r.lamE3 : ℚ) / (chaos3ScalarScale : ℚ) ↔ 0 < r.lamE3 := by
      rw [div_pos_iff_of_pos_right chaos3ScalarScale_pos_Q]; exact_mod_cast Iff.rfl
    dsimp only [le3Pos]
    by_cases h : 0 < r.lamE3
    · have hq : (0 : ℚ) < (r.lamE3 : ℚ) / (chaos3ScalarScale : ℚ) := hpos_iff.2 h
      simp only [hq, h, ↓reduceIte, hscQ_cast_helper]; rfl
    · have hq : ¬ (0 : ℚ) < (r.lamE3 : ℚ) / (chaos3ScalarScale : ℚ) := hpos_iff.not.2 h
      simp only [hq, h, ↓reduceIte, Rat.cast_zero]
  have hle3Neg_cast :
      ((if (r.lamE3 : ℚ) / (chaos3ScalarScale : ℚ) < 0
          then -((r.lamE3 : ℚ) / (chaos3ScalarScale : ℚ)) else 0 : ℚ) : ℝ) = le3Neg := by
    have hsc_pos := chaos3ScalarScale_pos_Q
    have hneg_iff : (r.lamE3 : ℚ) / (chaos3ScalarScale : ℚ) < 0 ↔ r.lamE3 < 0 := by
      rw [div_neg_iff]; simp [hsc_pos, not_lt.2 hsc_pos.le]
    dsimp only [le3Neg]
    by_cases h : r.lamE3 < 0
    · have hq : (r.lamE3 : ℚ) / (chaos3ScalarScale : ℚ) < 0 := hneg_iff.2 h
      simp only [hq, h, ↓reduceIte, Rat.cast_neg, hscQ_cast_helper]; rfl
    · have hq : ¬ (r.lamE3 : ℚ) / (chaos3ScalarScale : ℚ) < 0 := hneg_iff.not.2 h
      simp only [hq, h, ↓reduceIte, Rat.cast_zero]
  have hq_eval : evalInt [36, 0, 54] x = q := by simp [evalInt, q]; ring
  have hp6_eval : evalInt [0, 32400, 9720, 14580] x = p6 := by simp [evalInt, p6]; ring
  have hc1 := qScaleInt_cast _ _ d1
  have hc2 := qScaleInt_cast _ _ d2
  have hc3 := qScaleInt_cast _ _ d3
  have hc4 := qScaleInt_cast _ _ d4
  have hc5 := qScaleInt_cast _ _ d5
  have hc6 := qScaleInt_cast _ _ d6
  have hc7 := qScaleInt_cast _ _ d7
  rw [evalInt_sub, evalInt_mul, evalInt_mul, evalInt_mul, hq_eval] at hNR_val
  obtain ⟨hN_D, hNR_D⟩ := corner_quad_helper (D := (chaos3CornerDen : ℝ)) (N := Nval) (R := Rval)
    (by
      simp only [evalInt_add, evalInt_sub, evalInt_scale, evalInt_mul, hq_eval,
        evalInt_cons, evalInt_nil, mul_zero, add_zero, zero_add, Int.cast_zero,
        hc1, hc2, hc3, hc4]
      simp only [hle3Pos_cast, hle3Neg_cast, Rat.cast_add, Rat.cast_sub, Rat.cast_mul,
        Rat.cast_div, Rat.cast_intCast, Rat.cast_ofNat, Rat.cast_one]
      simp only [Nval, C0, Cs, Cm, Cu, sMid, ssqSec, ssqTan, cQ1Pos, cQ1Neg,
        lam0, lam1, lam2, lam3, m00, m01, m11, mu00, mu01, mu11, gvt, gve, lamNu2, lamE4, rowScR]
      ring)
    (by
      simp only [evalInt_add, evalInt_scale, evalInt_mul, hq_eval, hp6_eval,
        evalInt_cons, evalInt_nil, mul_zero, add_zero, hc5, hc6, hc7]
      simp only [hle3Pos_cast, hle3Neg_cast, Rat.cast_add, Rat.cast_sub, Rat.cast_mul,
        Rat.cast_div, Rat.cast_pow, Rat.cast_intCast, Rat.cast_ofNat, Rat.cast_one]
      simp only [Rval, sigTan, s52Sec, lam3, lamNu2, lamE4, rowScR]
      ring)
    hN_val hNR_val
  have hN_pos : 0 < Nval := (mul_pos_iff_of_pos_left hDR_pos).1 hN_D
  have hNR_pos : 0 < Nval ^ 2 - Rval ^ 2 * q :=
    (mul_pos_iff_of_pos_left (pow_pos hDR_pos 2)).1 hNR_D
  by_contra hle
  push Not at hle
  have hge : Nval ≤ √q * Rval := by linarith only [hle]
  have hsq_le : Nval ^ 2 ≤ (√q * Rval) ^ 2 := pow_le_pow_left₀ hN_pos.le hge 2
  rw [mul_pow, Real.sq_sqrt hq_pos.le] at hsq_le
  linarith only [hNR_pos, hsq_le]

end corner_sec

private lemma multiaff_pos {lam θ a00 a01 a10 a11 : ℝ}
    (hl0 : 0 ≤ lam) (hl1 : lam ≤ 1) (ht0 : 0 ≤ θ) (ht1 : θ ≤ 1)
    (h00 : 0 < a00) (h01 : 0 < a01) (h10 : 0 < a10) (h11 : 0 < a11) :
    0 < (1 - lam) * (1 - θ) * a00 + (1 - lam) * θ * a01
      + lam * (1 - θ) * a10 + lam * θ * a11 := by
  have hw00 : 0 ≤ (1 - lam) * (1 - θ) := mul_nonneg (sub_nonneg.2 hl1) (sub_nonneg.2 ht1)
  have hw01 : 0 ≤ (1 - lam) * θ := mul_nonneg (sub_nonneg.2 hl1) ht0
  have hw10 : 0 ≤ lam * (1 - θ) := mul_nonneg hl0 (sub_nonneg.2 ht1)
  have hw11 : 0 ≤ lam * θ := mul_nonneg hl0 ht0
  by_cases hl : lam ≤ 1 / 2
  · by_cases ht : θ ≤ 1 / 2
    · have hw : 1 / 4 ≤ (1 - lam) * (1 - θ) := by nlinarith
      nlinarith [mul_nonneg hw01 h01.le, mul_nonneg hw10 h10.le, mul_nonneg hw11 h11.le]
    · have hw : 1 / 4 ≤ (1 - lam) * θ := by nlinarith
      nlinarith [mul_nonneg hw00 h00.le, mul_nonneg hw10 h10.le, mul_nonneg hw11 h11.le]
  · by_cases ht : θ ≤ 1 / 2
    · have hw : 1 / 4 ≤ lam * (1 - θ) := by nlinarith
      nlinarith [mul_nonneg hw00 h00.le, mul_nonneg hw01 h01.le, mul_nonneg hw11 h11.le]
    · have hw : 1 / 4 ≤ lam * θ := by nlinarith
      nlinarith [mul_nonneg hw00 h00.le, mul_nonneg hw01 h01.le, mul_nonneg hw10 h10.le]

set_option maxHeartbeats 800000 in
/-- **Analytic soundness of `checkChaos3SOSRow`**: a verified row `r` certifies the strict Gaussian
`L¹` bound `∫ x, |eval x F| ∂(stdGaussian d) < r.bound` on the fourth-cumulant slab
`s = gaussE d (F ^ 4) - 3 ∈ [r.sLo, r.sHi]`. -/
theorem chaos3SOSRow_sound {d : ℕ} {F : MvPolynomial (Fin d) ℝ} {r : Chaos3SOSRow}
    (hok : checkChaos3SOSRow r = true) (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1)
    (hsLo : (r.sLo : ℝ) ≤ gaussE d (F ^ 4) - 3) (hsHi : gaussE d (F ^ 4) - 3 ≤ (r.sHi : ℝ)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < (r.bound : ℝ) := by
  have hE := gaussE_isGaussianExpectation d
  unfold checkChaos3SOSRow at hok
  simp only [Bool.and_eq_true] at hok
  obtain ⟨⟨⟨⟨⟨⟨⟨⟨⟨hSlab, hScale⟩, hParams⟩, hGrid⟩, _⟩, hBdry⟩, hKnotSigns⟩, hSegs⟩, hTail⟩,
    hCorners⟩ := hok
  set K : ℕ := r.knots.length - 1
  simp only [decide_eq_true_eq, beq_iff_eq] at hSlab hScale hParams hGrid hBdry
  obtain ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨hsLo_nn, hsLo_lt_sHi⟩, _⟩, _⟩, hsigLo_nn⟩, hsigLo_sq⟩, hsigHi_nn⟩,
    hsigHi_sq⟩, hrAnch_nn⟩, _⟩, _⟩, hxLo_cond⟩ := hSlab
  obtain ⟨⟨hkd_pos, hdiv1⟩, hdiv2⟩ := hScale
  obtain ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨hlam3_pos, hlamNu2_pos⟩, hsm_pos⟩, hsm_hi⟩, hlamE4_pos⟩, hdelta_nn⟩,
    hetaHigh⟩, hm00_pos⟩, _⟩, _⟩, hmu00_pos⟩, _⟩, hmu_det⟩, hxt0⟩, hxt2⟩, hxe0⟩, hxe2⟩,
    hxte⟩ := hParams
  obtain ⟨⟨⟨_, _⟩, hk0_zero⟩, hknots_all⟩ := hGrid
  obtain ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨hphi2K, hphi3K⟩, hphi8K⟩, hpsi40⟩, hpsi4K⟩, hpsi70⟩, hpsi7K⟩, hpsi90⟩,
    hpsi9K⟩, hg2K⟩, hg3K⟩, hg8K⟩ := hBdry
  obtain ⟨⟨⟨hc00, hc01⟩, hc10⟩, hc11⟩ := hCorners
  have hknots : ∀ k < K, r.knots.getD k 0 < r.knots.getD (k + 1) 0 := fun k hk ↦ by
    rw [List.all_eq_true] at hknots_all
    exact of_decide_eq_true (hknots_all k (List.mem_range.2 hk))
  -- Step 1: Invariant bounds (m > 0, u ≤ m ≤ 1, s = 36 m + 54 u, √m ≤ smR)
  set m := invM F
  set u := invU F
  set t3 := invT3M F
  set t4 := invT4M F
  set s := gaussE d (F ^ 4) - 3
  have hF2_sq : gaussE d (F ^ 2) = 1 := by rw [sq, hF2]
  have htrM : ∑ i, gramM F i i = 1 := by rw [hF.trace_gramM hE, hF2]
  have hm_pos : 0 < m := by
    rcases (invM_nonneg F).eq_or_lt with hm0 | hm_pos
    · exfalso
      have hsum0 : ∑ i : Fin d, ∑ j : Fin d, gramM F i j ^ 2 = 0 := by
        rw [← invM_eq_sum_sq]; exact hm0.symm
      have hdiag0 : ∀ i : Fin d, gramM F i i = 0 := fun i ↦ by
        have hi0 : ∑ j : Fin d, gramM F i j ^ 2 = 0 :=
          (Finset.sum_eq_zero_iff_of_nonneg fun k _ ↦
            Finset.sum_nonneg fun j _ ↦ sq_nonneg _).1 hsum0 i (Finset.mem_univ i)
        have hii : gramM F i i ^ 2 = 0 :=
          (Finset.sum_eq_zero_iff_of_nonneg fun j _ ↦ sq_nonneg _).1 hi0 i (Finset.mem_univ i)
        exact sq_eq_zero_iff.1 hii
      have : (∑ i : Fin d, gramM F i i) = 0 := Finset.sum_eq_zero fun i _ ↦ hdiag0 i
      linarith
    · exact hm_pos
  have hm_le_one : m ≤ 1 := by
    have h := invM_le_sq_trace F
    rw [htrM, one_pow] at h; exact h
  have hu_nn : 0 ≤ u := invU_nonneg F
  have hu_le_m : u ≤ m := invU_le_invM F
  have hs_eq_mu : s = 36 * m + 54 * u := by
    have hw := hF.wick4_inv hE
    rw [hF2_sq, one_pow, mul_one] at hw
    exact hw
  have hs_pos : 0 < s := by rw [hs_eq_mu]; positivity
  set smR : ℝ := (r.sqrtMUb : ℝ) / (chaos3SqrtMScale : ℝ)
  have hsmR_pos : 0 < smR :=
    div_pos (by exact_mod_cast hsm_pos) (by unfold chaos3SqrtMScale; norm_num)
  have hsm_ge : √m ≤ smR := by
    have h1 : (r.sHi : ℝ) ≤ 36 * smR ^ 2 := by
      have hq : (r.sHi : ℝ) ≤ ((36 * ((r.sqrtMUb : ℚ) / (chaos3SqrtMScale : ℚ)) ^ 2 : ℚ) : ℝ) :=
        by exact_mod_cast hsm_hi
      simpa [smR] using hq
    have h2 : 36 * m ≤ 36 * smR ^ 2 := by linarith only [hs_eq_mu, hu_nn, hsHi, h1]
    have h3 : (√m) ^ 2 ≤ smR ^ 2 := by rw [Real.sq_sqrt hm_pos.le]; linarith only [h2]
    exact le_of_sq_le_sq_of_nonneg hsmR_pos.le h3
  -- Step 2: Spline specifications & boundary zeros
  set g1Kn := prefixSums (g1Deltas240 r.knots r.phi1 r.phi1B2 K)
  set g2Kn := prefixSums (trapDeltas240 r.knots r.phi2 K)
  set g3Kn := prefixSums (trapDeltas240 r.knots r.phi3 K)
  set g8Kn := prefixSums (trapDeltas240 r.knots r.phi8 K)
  set h4Kn := hKnots240 r.knots r.psi4 K
  set h7Kn := hKnots240 r.knots r.psi7 K
  set h9Kn := hKnots240 r.knots r.psi9 K
  have sp1 := rowG1_splineSpec r g1Kn K rfl hkd_pos hknots
  have sp2 := rowLin_splineSpec r g2Kn r.phi2 K hkd_pos hknots
    (fun k hk ↦ prefixSums_getD_succ (by simp [trapDeltas240, hk])) hg2K hphi2K
  have sp3 := rowLin_splineSpec r g3Kn r.phi3 K hkd_pos hknots
    (fun k hk ↦ prefixSums_getD_succ (by simp [trapDeltas240, hk])) hg3K hphi3K
  have sp8 := rowLin_splineSpec r g8Kn r.phi8 K hkd_pos hknots
    (fun k hk ↦ prefixSums_getD_succ (by simp [trapDeltas240, hk])) hg8K hphi8K
  have sp4 := rowLin_splineSpec r h4Kn r.psi4 K hkd_pos hknots
    (fun k hk ↦ hKnots240_getD_succ r.knots r.psi4 K hk)
    (hKnots240_getD_end r.knots r.psi4 K) hpsi4K
  have sp7 := rowLin_splineSpec r h7Kn r.psi7 K hkd_pos hknots
    (fun k hk ↦ hKnots240_getD_succ r.knots r.psi7 K hk)
    (hKnots240_getD_end r.knots r.psi7 K) hpsi7K
  have sp9 := rowLin_splineSpec r h9Kn r.psi9 K hkd_pos hknots
    (fun k hk ↦ hKnots240_getD_succ r.knots r.psi9 K hk)
    (hKnots240_getD_end r.knots r.psi9 K) hpsi9K
  set G1f := glueFrom (rowKnot r) (rowG1Piece r g1Kn K) K K
  set P1f := glueFrom (rowKnot r) (rowPhi1Piece r K) K K
  set G2f := glueFrom (rowKnot r) (rowLinPrimPiece r g2Kn r.phi2 K) K K
  set P2f := glueFrom (rowKnot r) (rowLinDerivPiece r r.phi2 K) K K
  set G3f := glueFrom (rowKnot r) (rowLinPrimPiece r g3Kn r.phi3 K) K K
  set P3f := glueFrom (rowKnot r) (rowLinDerivPiece r r.phi3 K) K K
  set G8f := glueFrom (rowKnot r) (rowLinPrimPiece r g8Kn r.phi8 K) K K
  set P8f := glueFrom (rowKnot r) (rowLinDerivPiece r r.phi8 K) K K
  set H4f := glueFrom (rowKnot r) (rowLinPrimPiece r h4Kn r.psi4 K) K K
  set Ps4f := glueFrom (rowKnot r) (rowLinDerivPiece r r.psi4 K) K K
  set H7f := glueFrom (rowKnot r) (rowLinPrimPiece r h7Kn r.psi7 K) K K
  set Ps7f := glueFrom (rowKnot r) (rowLinDerivPiece r r.psi7 K) K K
  set H9f := glueFrom (rowKnot r) (rowLinPrimPiece r h9Kn r.psi9 K) K K
  set Ps9f := glueFrom (rowKnot r) (rowLinDerivPiece r r.psi9 K) K K
  have hK_pos : 0 < K := by omega
  have hknot0 : rowKnot r 0 = 0 := by unfold rowKnot; rw [hk0_zero]; simp
  have hw00 : rowW r 0 0 = 0 := by unfold rowW; rw [hknot0]; simp
  have hknot1_ge : 0 ≤ rowKnot r 1 := by
    have hlt01 : rowKnot r 0 < rowKnot r 1 := by
      unfold rowKnot
      have h01 : (r.knots.getD 0 0 : ℝ) < (r.knots.getD 1 0 : ℝ) :=
        by exact_mod_cast hknots 0 hK_pos
      linarith only [h01]
    linarith only [hknot0, hlt01]
  have hG1_0 : G1f 0 = 0 := by
    rw [(sp1.seg 0 hK_pos 0 (hknot0.symm ▸ le_rfl) hknot1_ge).1]
    unfold rowG1Piece
    simp only [hK_pos, ↓reduceIte, hw00, evalInt_cons, evalInt_nil, mul_zero, add_zero]
    rw [show g1Kn.getD 0 0 = 0 from prefixSums_getD_zero _]
    simp
  have hG2_0 : G2f 0 = 0 := by
    rw [(sp2.seg 0 hK_pos 0 (hknot0.symm ▸ le_rfl) hknot1_ge).1]
    unfold rowLinPrimPiece
    simp only [hK_pos, ↓reduceIte, hw00, evalInt_cons, evalInt_nil, mul_zero, add_zero]
    rw [show g2Kn.getD 0 0 = 0 from prefixSums_getD_zero _]
    simp
  have hG3_0 : G3f 0 = 0 := by
    rw [(sp3.seg 0 hK_pos 0 (hknot0.symm ▸ le_rfl) hknot1_ge).1]
    unfold rowLinPrimPiece
    simp only [hK_pos, ↓reduceIte, hw00, evalInt_cons, evalInt_nil, mul_zero, add_zero]
    rw [show g3Kn.getD 0 0 = 0 from prefixSums_getD_zero _]
    simp
  have hG8_0 : G8f 0 = 0 := by
    rw [(sp8.seg 0 hK_pos 0 (hknot0.symm ▸ le_rfl) hknot1_ge).1]
    unfold rowLinPrimPiece
    simp only [hK_pos, ↓reduceIte, hw00, evalInt_cons, evalInt_nil, mul_zero, add_zero]
    rw [show g8Kn.getD 0 0 = 0 from prefixSums_getD_zero _]
    simp
  have hPs4_0 : Ps4f 0 = 0 := by
    rw [(sp4.seg 0 hK_pos 0 (hknot0.symm ▸ le_rfl) hknot1_ge).2]
    unfold rowLinDerivPiece
    simp only [hK_pos, ↓reduceIte, hw00, evalInt_cons, evalInt_nil, mul_zero, add_zero]
    rw [hpsi40]; simp
  have hPs7_0 : Ps7f 0 = 0 := by
    rw [(sp7.seg 0 hK_pos 0 (hknot0.symm ▸ le_rfl) hknot1_ge).2]
    unfold rowLinDerivPiece
    simp only [hK_pos, ↓reduceIte, hw00, evalInt_cons, evalInt_nil, mul_zero, add_zero]
    rw [hpsi70]; simp
  have hPs9_0 : Ps9f 0 = 0 := by
    rw [(sp9.seg 0 hK_pos 0 (hknot0.symm ▸ le_rfl) hknot1_ge).2]
    unfold rowLinDerivPiece
    simp only [hK_pos, ↓reduceIte, hw00, evalInt_cons, evalInt_nil, mul_zero, add_zero]
    rw [hpsi90]; simp
  -- Step 3: Pointwise majorant inequality everywhere on ℝᵈ
  let br1 (x : Fin d → ℝ) : ℝ :=
    (3 * eval x (tauP F) * P1f |eval x F| - 3 * |eval x F| * G1f |eval x F|) * eval x 1
      + realSgn (eval x F) * eval x (gam F 1) * G1f |eval x F|
  let br2 (x : Fin d → ℝ) : ℝ :=
    (3 * eval x (tauP F) * P2f |eval x F| - 3 * |eval x F| * G2f |eval x F|)
        * eval x (tauP F - 1)
      + realSgn (eval x F) * eval x (gam F (tauP F - 1)) * G2f |eval x F|
  let br3 (x : Fin d → ℝ) : ℝ :=
    (3 * eval x (tauP F) * P3f |eval x F| - 3 * |eval x F| * G3f |eval x F|)
        * eval x (etaP F - 1)
      + realSgn (eval x F) * eval x (gam F (etaP F - 1)) * G3f |eval x F|
  let br8 (x : Fin d → ℝ) : ℝ :=
    (3 * eval x (tauP F) * P8f |eval x F| - 3 * |eval x F| * G8f |eval x F|)
        * eval x ((etaP F - 1) ^ 2)
      + realSgn (eval x F) * eval x (gam F ((etaP F - 1) ^ 2)) * G8f |eval x F|
  let br4 (x : Fin d → ℝ) : ℝ :=
    realSgn (eval x F) * eval x (gam F (tauP F)) * Ps4f |eval x F|
      + eval x (ouL (tauP F)) * H4f |eval x F|
  let br7 (x : Fin d → ℝ) : ℝ :=
    realSgn (eval x F) * eval x (gam F (etaP F - 1)) * Ps7f |eval x F|
      + eval x (ouL (etaP F - 1)) * H7f |eval x F|
  let W9 : MvPolynomial (Fin d) ℝ := C (1 / 2) * ((etaP F - 1) * (etaP F - 1))
  let br9 (x : Fin d → ℝ) : ℝ :=
    realSgn (eval x F) * eval x (gam F W9) * Ps9f |eval x F|
      + eval x (ouL W9) * H9f |eval x F|
  have hgam_sub_one : ∀ Q : MvPolynomial (Fin d) ℝ, gam F (Q - 1) = gam F Q := fun Q ↦ by
    unfold gam; simp
  have hgam_1 : gam F 1 = 0 := by unfold gam; simp
  have hgam_tau : gam F (tauP F) = 2 * sigP F := by
    unfold sigP; rw [← map_ofNat C 2, ← mul_assoc, ← C_mul]; norm_num
  have hgam_tm1 : gam F (tauP F - 1) = 2 * sigP F := by
    rw [hgam_sub_one, hgam_tau]
  have hgam_em1 : gam F (etaP F - 1) = 2 * nuP F := by
    rw [hgam_sub_one]; unfold nuP; rw [← map_ofNat C 2, ← mul_assoc, ← C_mul]; norm_num
  have hgam_em1_sq : gam F ((etaP F - 1) ^ 2) = 4 * (etaP F - 1) * nuP F := by
    rw [sq, gam_comm, gam_mul_left, gam_comm _ F, hgam_em1]; ring
  have hgam_W9 : gam F W9 = 2 * (etaP F - 1) * nuP F := by
    dsimp only [W9]
    have h1 : gam F ((etaP F - 1) * (etaP F - 1)) = 4 * (etaP F - 1) * nuP F := by
      rw [gam_comm, gam_mul_left, gam_comm _ F, hgam_em1]; ring
    unfold gam at h1 ⊢
    have h2 : ∑ i, pderiv i F * pderiv i (C (1 / 2) * ((etaP F - 1) * (etaP F - 1)))
        = C (1 / 2) * ∑ i, pderiv i F * pderiv i ((etaP F - 1) * (etaP F - 1)) := by
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun i _ ↦ by rw [pderiv_C_mul]; ring
    rw [h2, h1]
    have hc : (C (1 / 2) : MvPolynomial (Fin d) ℝ) * 4 = 2 := by
      rw [← map_ofNat C 4, ← map_ofNat C 2, ← C_mul]; norm_num
    linear_combination hc * ((etaP F - 1) * nuP F)
  have houL_em1 : ouL (etaP F - 1) = -(2 * (etaP F - 1)) := by
    have h1 := hF.ouL_etaP hE
    rw [hF2, map_one] at h1
    rw [map_sub, h1, ← map_one C, ouL_C, sub_zero]
  have houL_W9 : ouL W9 = wEtaP F - 2 * ((etaP F - 1) * (etaP F - 1)) := by
    have h1 := hF.ouL_etaP_sub_sq hE
    rwa [hF2, map_one] at h1
  have hpt : ∀ x : Fin d → ℝ,
      |eval x F| ≤ eval x (rowBasePoly r F)
        + (br1 x + br2 x + br3 x + br8 x + br4 x + br7 x + br9 x) := fun x ↦ by
    have hbr_simp : br1 x + br2 x + br3 x + br8 x + br4 x + br7 x + br9 x
        = (3 * eval x (tauP F) * P1f |eval x F| - 3 * |eval x F| * G1f |eval x F|)
          + ((3 * eval x (tauP F) * P2f |eval x F| - 3 * |eval x F| * G2f |eval x F|)
              * (eval x (tauP F) - 1)
              + 2 * (realSgn (eval x F) * eval x (sigP F)) * G2f |eval x F|)
          + ((3 * eval x (tauP F) * P3f |eval x F| - 3 * |eval x F| * G3f |eval x F|)
              * (eval x (etaP F) - 1)
              + 2 * (realSgn (eval x F) * eval x (nuP F)) * G3f |eval x F|)
          + ((3 * eval x (tauP F) * P8f |eval x F| - 3 * |eval x F| * G8f |eval x F|)
              * (eval x (etaP F) - 1) ^ 2
              + 4 * (eval x (etaP F) - 1) * (realSgn (eval x F) * eval x (nuP F)) * G8f |eval x F|)
          + (2 * (realSgn (eval x F) * eval x (sigP F)) * Ps4f |eval x F|
              - 4 * (eval x (tauP F) - eval x (etaP F)) * H4f |eval x F|)
          + (2 * (realSgn (eval x F) * eval x (nuP F)) * Ps7f |eval x F|
              - 2 * (eval x (etaP F) - 1) * H7f |eval x F|)
          + (2 * (eval x (etaP F) - 1) * (realSgn (eval x F) * eval x (nuP F)) * Ps9f |eval x F|
              + (eval x (wEtaP F) - 2 * (eval x (etaP F) - 1) ^ 2) * H9f |eval x F|) := by
      dsimp only [br1, br2, br3, br8, br4, br7, br9]
      rw [hgam_1, hgam_tm1, hgam_em1, hgam_em1_sq, hgam_tau, hgam_W9,
        hF.ouL_tauP, houL_em1, houL_W9]
      clear_value G1f P1f G2f P2f G3f P3f G8f P8f H4f Ps4f H7f Ps7f H9f Ps9f
      simp only [map_one, map_zero, map_sub, map_mul, map_pow, map_neg, map_ofNat]
      ring
    rw [hbr_simp]
    have ha_inc : ∀ k < K, rowKnot r k < rowKnot r (k + 1) := fun k hk ↦ by
      unfold rowKnot
      have hlt : (r.knots.getD k 0 : ℝ) < (r.knots.getD (k + 1) 0 : ℝ) :=
        by exact_mod_cast hknots k hk
      linarith only [hlt]
    rcases find_knot_seg (rowKnot r) hknot0 K ha_inc |eval x F| (abs_nonneg _) with
      htail_r | ⟨k, hk, hlo, hhi⟩
    · rw [(sp1.tail _ htail_r).1, (sp1.tail _ htail_r).2,
          (sp2.tail _ htail_r).1, (sp2.tail _ htail_r).2,
          (sp3.tail _ htail_r).1, (sp3.tail _ htail_r).2,
          (sp8.tail _ htail_r).1, (sp8.tail _ htail_r).2,
          (sp4.tail _ htail_r).1, (sp4.tail _ htail_r).2,
          (sp7.tail _ htail_r).1, (sp7.tail _ htail_r).2,
          (sp9.tail _ htail_r).1, (sp9.tail _ htail_r).2]
      simp only [rowLinPrimPiece, rowLinDerivPiece, lt_irrefl, ↓reduceIte, mul_zero, zero_mul,
        sub_zero, add_zero]
      exact tail_pointwise_le r g1Kn K hkd_pos hdiv1 hlamNu2_pos hlamE4_pos hdelta_nn hetaHigh
        hm00_pos hmu00_pos hmu_det ⟨hxt0, hxt2, hxe0, hxe2, hxte⟩ hTail x htail_r
    · rw [(sp1.seg k hk _ hlo hhi).1, (sp1.seg k hk _ hlo hhi).2,
          (sp2.seg k hk _ hlo hhi).1, (sp2.seg k hk _ hlo hhi).2,
          (sp3.seg k hk _ hlo hhi).1, (sp3.seg k hk _ hlo hhi).2,
          (sp8.seg k hk _ hlo hhi).1, (sp8.seg k hk _ hlo hhi).2,
          (sp4.seg k hk _ hlo hhi).1, (sp4.seg k hk _ hlo hhi).2,
          (sp7.seg k hk _ hlo hhi).1, (sp7.seg k hk _ hlo hhi).2,
          (sp9.seg k hk _ hlo hhi).1, (sp9.seg k hk _ hlo hhi).2]
      rw [List.all_eq_true] at hKnotSigns hSegs
      have hks0 := hKnotSigns k (List.mem_range.2 (by omega))
      have hks1 := hKnotSigns (k + 1) (List.mem_range.2 (by omega))
      simp only [Bool.and_eq_true, decide_eq_true_eq] at hks0 hks1
      have hseg_k := hSegs k (List.mem_range.2 hk)
      have hle := seg_pointwise_le hF r g1Kn g2Kn g3Kn g8Kn h4Kn h7Kn h9Kn K k hk hkd_pos
        hdiv1 hdiv2 hlamNu2_pos hsm_pos hsm_ge hlamE4_pos hmu00_pos (hknots k hk)
        ⟨hks0.1.1.1.1.1.1.1.1.1, hks0.1.1.1.1.1.1.1.1.2, hks0.1.1.1.1.1.1.1.2,
         hks0.1.1.1.1.1.1.2, hks0.1.1.1.1.1.2, hks0.1.1.1.1.2, hks0.1.1.1.2,
         hks0.1.1.2, hks0.1.2, hks0.2⟩
        ⟨hks1.1.1.1.1.1.1.1.1.1, hks1.1.1.1.1.1.1.1.1.2, hks1.1.1.1.1.1.1.1.2,
         hks1.1.1.1.1.1.1.2, hks1.1.1.1.1.1.2, hks1.1.1.1.1.2, hks1.1.1.1.2,
         hks1.1.1.2, hks1.1.2, hks1.2⟩
        hseg_k x hlo hhi
      linarith only [hle]
  -- Step 4: Integrate pointwise majorant via zero-mean Stein brackets
  obtain ⟨hi1, hz1⟩ := odd_bracket_integrable_zero hF.eig 1 sp1.deriv hG1_0 sp1.bound
  obtain ⟨hi2, hz2⟩ := odd_bracket_integrable_zero hF.eig (tauP F - 1) sp2.deriv hG2_0 sp2.bound
  obtain ⟨hi3, hz3⟩ := odd_bracket_integrable_zero hF.eig (etaP F - 1) sp3.deriv hG3_0 sp3.bound
  obtain ⟨hi8, hz8⟩ :=
    odd_bracket_integrable_zero hF.eig ((etaP F - 1) ^ 2) sp8.deriv hG8_0 sp8.bound
  obtain ⟨hi4, hz4⟩ := even_bracket_integrable_zero F (tauP F) sp4.deriv hPs4_0 sp4.bound
  obtain ⟨hi7, hz7⟩ := even_bracket_integrable_zero F (etaP F - 1) sp7.deriv hPs7_0 sp7.bound
  obtain ⟨hi9, hz9⟩ := even_bracket_integrable_zero F W9 sp9.deriv hPs9_0 sp9.bound
  have hi_abs : Integrable (fun x ↦ |eval x F|) (stdGaussian d) :=
    (integrable_eval F).norm
  have hi_base : Integrable (fun x ↦ eval x (rowBasePoly r F)) (stdGaussian d) :=
    integrable_eval (rowBasePoly r F)
  have hi_add : ∀ {f g : (Fin d → ℝ) → ℝ},
      Integrable f (stdGaussian d) → Integrable g (stdGaussian d) →
      Integrable (fun x ↦ f x + g x) (stdGaussian d) := fun hf hg ↦ hf.add hg
  have hint_add : ∀ {f g : (Fin d → ℝ) → ℝ},
      Integrable f (stdGaussian d) → Integrable g (stdGaussian d) →
      ∫ x, (f x + g x) ∂(stdGaussian d)
        = (∫ x, f x ∂(stdGaussian d)) + ∫ x, g x ∂(stdGaussian d) :=
    fun hf hg ↦ integral_add hf hg
  have hi12 : Integrable (fun x ↦ br1 x + br2 x) (stdGaussian d) := hi_add hi1 hi2
  have hi123 : Integrable (fun x ↦ br1 x + br2 x + br3 x) (stdGaussian d) := hi_add hi12 hi3
  have hi1238 : Integrable (fun x ↦ br1 x + br2 x + br3 x + br8 x) (stdGaussian d) :=
    hi_add hi123 hi8
  have hi12384 : Integrable (fun x ↦ br1 x + br2 x + br3 x + br8 x + br4 x) (stdGaussian d) :=
    hi_add hi1238 hi4
  have hi123847 :
      Integrable (fun x ↦ br1 x + br2 x + br3 x + br8 x + br4 x + br7 x) (stdGaussian d) :=
    hi_add hi12384 hi7
  have hi_br : Integrable (fun x ↦ br1 x + br2 x + br3 x + br8 x + br4 x + br7 x + br9 x)
      (stdGaussian d) := hi_add hi123847 hi9
  have hbr_int0 : ∫ x, (br1 x + br2 x + br3 x + br8 x + br4 x + br7 x + br9 x)
      ∂(stdGaussian d) = 0 := by
    rw [hint_add hi123847 hi9, hint_add hi12384 hi7, hint_add hi1238 hi4,
        hint_add hi123 hi8, hint_add hi12 hi3, hint_add hi1 hi2,
        hz1, hz2, hz3, hz8, hz4, hz7, hz9]
    ring
  have hl1_le_base : ∫ x, |eval x F| ∂(stdGaussian d) ≤ gaussE d (rowBasePoly r F) := by
    calc ∫ x, |eval x F| ∂(stdGaussian d)
        ≤ ∫ x, (eval x (rowBasePoly r F)
            + (br1 x + br2 x + br3 x + br8 x + br4 x + br7 x + br9 x)) ∂(stdGaussian d) :=
          integral_mono hi_abs (hi_add hi_base hi_br) hpt
      _ = (∫ x, eval x (rowBasePoly r F) ∂(stdGaussian d))
            + ∫ x, (br1 x + br2 x + br3 x + br8 x + br4 x + br7 x + br9 x) ∂(stdGaussian d) :=
          hint_add hi_base hi_br
      _ = gaussE d (rowBasePoly r F) := by rw [hbr_int0, add_zero]; rfl
  -- Step 5: Exact moment evaluation & 4-corner multiaffine envelope
  set x := √(u / m)
  have hx0 : 0 ≤ x := Real.sqrt_nonneg _
  have hx1 : x ≤ 1 := by
    have hdiv : u / m ≤ 1 := (div_le_one hm_pos).2 hu_le_m
    exact Real.sqrt_le_one.2 hdiv
  have hx2_eq : m * x ^ 2 = u := by
    simp only [x, Real.sq_sqrt (div_nonneg hu_nn hm_pos.le)]
    exact mul_div_cancel₀ u hm_pos.ne'
  have hsqrt_u : √u = √m * x := by
    rw [← hx2_eq, Real.sqrt_mul hm_pos.le, Real.sqrt_sq hx0]
  set q : ℝ := 36 + 54 * x ^ 2
  have hq_pos : 0 < q := by simp only [q]; positivity
  have hs_mq : s = m * q := by rw [hs_eq_mu, ← hx2_eq]; simp [q]; ring
  have hm_sq : m = s / q := by rw [hs_mq, mul_div_cancel_right₀ m hq_pos.ne']
  have hsqrt_m : √m = √s / √q := by
    rw [hm_sq, Real.sqrt_div hs_pos.le]
  have hxLo : (r.xLo : ℝ) ≤ x := by
    by_cases hs36 : r.sLo ≤ 36
    · simp only [hs36, ↓reduceIte, decide_eq_true_eq] at hxLo_cond
      rw [hxLo_cond]; simpa using hx0
    · simp only [hs36, ↓reduceIte, Bool.and_eq_true, decide_eq_true_eq] at hxLo_cond
      obtain ⟨⟨_, _⟩, hxLo_s⟩ := hxLo_cond
      have h1 : 36 + 54 * (r.xLo : ℝ) ^ 2 ≤ (r.sLo : ℝ) := by exact_mod_cast hxLo_s
      have h2 : s ≤ q := by rw [hs_mq]; exact mul_le_of_le_one_left hq_pos.le hm_le_one
      have h3 : (r.xLo : ℝ) ^ 2 ≤ x ^ 2 := by
        dsimp only [q] at h2
        linarith only [h1, hsLo, h2]
      exact le_of_sq_le_sq_of_nonneg hx0 h3
  -- θ ∈ [0, 1] interpolation of t3 ∈ [m², m √m] and t4 ≤ √m t3:
  have ht3_lo : m ^ 2 ≤ t3 := by
    have h := invM_sq_le_trace_mul_invT3M F
    rwa [htrM, one_mul] at h
  have ht3_hi : t3 ≤ m * √m := invT3M_le F
  set θ : ℝ := if m * √m = m ^ 2 then 0 else (t3 - m ^ 2) / (m * √m - m ^ 2)
  have hθ0 : 0 ≤ θ := by
    simp only [θ]; split_ifs with h
    · exact le_rfl
    · exact div_nonneg (sub_nonneg.2 ht3_lo) (sub_nonneg.2 (ht3_lo.trans ht3_hi))
  have hθ1 : θ ≤ 1 := by
    simp only [θ]; split_ifs with h
    · exact zero_le_one
    · have hpos : 0 < m * √m - m ^ 2 :=
        lt_of_le_of_ne (sub_nonneg.2 (ht3_lo.trans ht3_hi)) (Ne.symm (sub_ne_zero.2 h))
      exact (div_le_one hpos).2 (by linarith only [ht3_hi])
  have ht3_eq : t3 = (1 - θ) * m ^ 2 + θ * (m * √m) := by
    dsimp only [θ]; split_ifs with h
    · rw [sub_zero, one_mul]
      have h1 : t3 ≤ m ^ 2 := by rw [← h]; exact ht3_hi
      linarith only [ht3_lo, h1]
    · set m32 : ℝ := m * √m
      set m2 : ℝ := m ^ 2
      have hne : m32 - m2 ≠ 0 := sub_ne_zero.2 h
      field_simp [hne]; ring
  have ht4_le : t4 ≤ (1 - θ) * (m ^ 2 * √m) + θ * m ^ 2 := by
    have hsq := invT4M_sq_le F
    have hrhs : m * t3 ^ 2 = (√m * t3) ^ 2 := by rw [mul_pow, Real.sq_sqrt hm_pos.le]
    rw [hrhs] at hsq
    have ht3_nn : 0 ≤ √m * t3 := mul_nonneg (Real.sqrt_nonneg m) (invT3M_nonneg F)
    have h1 : t4 ≤ √m * t3 := le_of_sq_le_sq_of_nonneg ht3_nn hsq
    have h2 : √m * t3 = (1 - θ) * (m ^ 2 * √m) + θ * m ^ 2 := by
      rw [ht3_eq]
      have hm_self : √m * (m * √m) = m ^ 2 := by
        calc √m * (m * √m) = m * (√m * √m) := by ring
          _ = m * m := by rw [Real.mul_self_sqrt hm_pos.le]
          _ = m ^ 2 := (sq m).symm
      linear_combination θ * hm_self
    linarith only [h1, h2]
  -- Upper bound on gaussE d (rowBasePoly r F):
  set lam0 := rowScR r.lam0
  set lam1 := rowScR r.lam1
  set lam2 := rowScR r.lam2
  set lam3 := rowScR r.lam3
  set m00 := rowScR r.m00
  set m01 := rowScR r.m01
  set m11 := rowScR r.m11
  set mu00 := rowScR r.mu00
  set mu01 := rowScR r.mu01
  set mu11 := rowScR r.mu11
  set gvt := rowScR r.gvt
  set gve := rowScR r.gve
  set lamNu2 := rowScR r.lamNu2
  set lamE3 := rowScR r.lamE3
  set lamE4 := rowScR r.lamE4
  set le3Pos : ℝ := if 0 < r.lamE3 then lamE3 else 0
  set le3Neg : ℝ := if r.lamE3 < 0 then -lamE3 else 0
  have hle3_split : lamE3 = le3Pos - le3Neg := by
    dsimp only [le3Pos, le3Neg]
    rcases lt_trichotomy 0 r.lamE3 with h | h | h
    · have h1 : ¬ r.lamE3 < 0 := not_lt.2 h.le
      simp only [h, h1, ↓reduceIte, sub_zero]
    · have hl0 : lamE3 = 0 := by simp [lamE3, rowScR, ← h]
      simp [← h, hl0]
    · have h1 : ¬ 0 < r.lamE3 := not_lt.2 h.le
      simp only [h1, h, ↓reduceIte, zero_sub, neg_neg]
  have hle3Pos_nn : 0 ≤ le3Pos := by
    simp only [le3Pos]; split_ifs with h
    · exact div_nonneg (by exact_mod_cast h.le) (by unfold chaos3ScalarScale; norm_num)
    · exact le_rfl
  have hle3Neg_nn : 0 ≤ le3Neg := by
    simp only [le3Neg]; split_ifs with h
    · have : (r.lamE3 : ℝ) ≤ 0 := by exact_mod_cast h.le
      have hd : (0 : ℝ) < (chaos3ScalarScale : ℝ) := by unfold chaos3ScalarScale; norm_num
      simp only [lamE3, rowScR]; exact neg_nonneg.2 (div_nonpos_of_nonpos_of_nonneg this hd.le)
    · exact le_rfl
  have hlam3_R : 0 < lam3 :=
    div_pos (by exact_mod_cast hlam3_pos) (by unfold chaos3ScalarScale; norm_num)
  have hlamNu2_R : 0 < lamNu2 :=
    div_pos (by exact_mod_cast hlamNu2_pos) (by unfold chaos3ScalarScale; norm_num)
  have hlamE4_R : 0 < lamE4 :=
    div_pos (by exact_mod_cast hlamE4_pos) (by unfold chaos3ScalarScale; norm_num)
  set p6 : ℝ := 32400 * x + 9720 * x ^ 2 + 14580 * x ^ 3
  have hbase_moment : gaussE d (rowBasePoly r F)
      ≤ (lam0 + lam1 + 3 * lam2 + 15 * lam3)
        + (lam2 + 15 * lam3 + gvt / 3) * s
        + (8 * m00 + 8 * m01 + 2 * m11 + 16 * mu00 + 16 * mu01 + 4 * mu11 + 6 * gve) * m
        + (6 * m00 + 24 * mu00) * u
        + lam3 * (m * √m * p6 - 4320 * t3)
        + 8 * le3Pos * t3 - 8 * le3Neg * t3
        + lamE4 * ((12 + 48 * θ) * m ^ 2 + 48 * (1 - θ) * (m ^ 2 * √m))
        + lamNu2 * (9 * t3 + 6 * m * √m) := by
    have hC1 : (1 : MvPolynomial (Fin d) ℝ) = C (gaussE d (F * F)) := by rw [hF2, map_one]
    have hm_F4 : gaussE d (F ^ 4) = 3 + s := by simp [s]
    have hm_F6 : gaussE d (F ^ 6) ≤ 15 + 15 * s + m * √m * p6 - 4320 * t3 := by
      have hw6 := hF.wick6_signed_le hE
      rw [hF2_sq, hm_F4, one_pow, mul_one] at hw6
      have hp6_id : 216 * (135 / 2 * u * √u + 45 * u * √m + 150 * m * √u) = m * √m * p6 := by
        rw [hsqrt_u, ← hx2_eq]; simp only [p6]; ring
      linarith only [hw6, hp6_id]
    have hm_gvt : gaussE d (F ^ 2 * (tauP F - 1)) = s / 3 := by
      rw [hC1, hF.gE_F_sq_tau_sub hE, hF2_sq, one_pow, mul_one]
    have hm_gve : gaussE d (F ^ 2 * (etaP F - 1)) = 6 * m := by
      rw [hC1, hF.gE_F_sq_eta_sub hE]
    have hm_tsq : gaussE d ((tauP F - 1) ^ 2) = 8 * m + 6 * u := by
      rw [hC1, hF.gE_tau_sub_sq hE]
    have hm_te : gaussE d ((tauP F - 1) * (etaP F - 1)) = 4 * m := by
      rw [hC1, hF.gE_tau_eta_sub hE]
    have hm_esq : gaussE d ((etaP F - 1) ^ 2) = 2 * m := by
      rw [hC1, hF.gE_eta_sub_sq hE]
    have hm_e3 : gaussE d ((etaP F - 1) ^ 3) = 8 * t3 := by
      rw [hC1, hF.gE_eta_sub_cube hE]
    have hm_e4 : gaussE d ((etaP F - 1) ^ 4) = 12 * m ^ 2 + 48 * t4 := by
      rw [hC1, hF.gE_eta_sub_four hE]
    have hm_wt : gaussE d (wTauP F) = 16 * m + 24 * u := hF.gE_wTauP hE
    have hm_wte : gaussE d (wTauEtaP F) = 8 * m := hF.gE_wTauEtaP hE
    have hm_we : gaussE d (wEtaP F) = 4 * m := hF.gE_wEtaP hE
    have hm_nu2 : gaussE d (nuP F ^ 2) ≤ 9 * t3 + 6 * m * √m := hF.gE_nuP_sq_le hE
    unfold rowBasePoly
    simp only [map_add, mul_assoc (C _), C_mul_apply, gE_C hE, hF2_sq, hm_F4,
      hm_gvt, hm_gve, hm_tsq, hm_te, hm_esq, hm_e3, hm_e4, hm_wt, hm_wte, hm_we]
    change lam0 + lam1 * 1 + lam2 * (3 + s) + lam3 * gaussE d (F ^ 6)
        + gvt * (s / 3) + gve * (6 * m) + m00 * (8 * m + 6 * u)
        + 2 * m01 * (4 * m) + m11 * (2 * m)
        + lamE3 * (8 * t3) + lamE4 * (12 * m ^ 2 + 48 * t4)
        + mu00 * (16 * m + 24 * u) + 2 * mu01 * (8 * m) + mu11 * (4 * m)
        + lamNu2 * gaussE d (nuP F ^ 2) ≤ _
    have hb6 : lam3 * gaussE d (F ^ 6) ≤ lam3 * (15 + 15 * s + m * √m * p6 - 4320 * t3) :=
      mul_le_mul_of_nonneg_left hm_F6 hlam3_R.le
    have hb4 : lamE4 * (12 * m ^ 2 + 48 * t4)
        ≤ lamE4 * ((12 + 48 * θ) * m ^ 2 + 48 * (1 - θ) * (m ^ 2 * √m)) :=
      mul_le_mul_of_nonneg_left (by linarith only [ht4_le]) hlamE4_R.le
    have hbnu : lamNu2 * gaussE d (nuP F ^ 2) ≤ lamNu2 * (9 * t3 + 6 * m * √m) :=
      mul_le_mul_of_nonneg_left hm_nu2 hlamNu2_R.le
    have hid_base : lam0 + lam1 * 1 + lam2 * (3 + s) + lam3 * gaussE d (F ^ 6)
        + gvt * (s / 3) + gve * (6 * m) + m00 * (8 * m + 6 * u)
        + 2 * m01 * (4 * m) + m11 * (2 * m)
        + (le3Pos - le3Neg) * (8 * t3) + lamE4 * (12 * m ^ 2 + 48 * t4)
        + mu00 * (16 * m + 24 * u) + 2 * mu01 * (8 * m) + mu11 * (4 * m)
        + lamNu2 * gaussE d (nuP F ^ 2)
      = (lam0 + lam1 + 3 * lam2 + 15 * lam3)
        + (lam2 + 15 * lam3 + gvt / 3) * s
        + (8 * m00 + 8 * m01 + 2 * m11 + 16 * mu00 + 16 * mu01 + 4 * mu11 + 6 * gve) * m
        + (6 * m00 + 24 * mu00) * u
        + (lam3 * gaussE d (F ^ 6) - lam3 * (15 + 15 * s))
        + 8 * le3Pos * t3 - 8 * le3Neg * t3
        + lamE4 * (12 * m ^ 2 + 48 * t4)
        + lamNu2 * gaussE d (nuP F ^ 2) := by ring
    rw [hle3_split]
    linarith only [hid_base, hb6, hb4, hbnu]
  -- Step 6: Multiaffine convex combination over (lam, θ) ∈ [0, 1]²
  have hsLo_lt_R : (r.sLo : ℝ) < (r.sHi : ℝ) := by exact_mod_cast hsLo_lt_sHi
  set lam : ℝ := (s - (r.sLo : ℝ)) / ((r.sHi : ℝ) - (r.sLo : ℝ))
  have hlam0 : 0 ≤ lam := div_nonneg (sub_nonneg.2 hsLo) (sub_pos.2 hsLo_lt_R).le
  have hlam1 : lam ≤ 1 := (div_le_one (sub_pos.2 hsLo_lt_R)).2 (by linarith only [hsHi])
  have hs_conv : s = (1 - lam) * (r.sLo : ℝ) + lam * (r.sHi : ℝ) := by
    simp only [lam]; field_simp [(sub_pos.2 hsLo_lt_R).ne']; ring
  set sMid : ℝ := ((r.sLo : ℝ) + (r.sHi : ℝ)) / 2
  have hssq_sec : s ^ 2 ≤ ((r.sLo : ℝ) + (r.sHi : ℝ)) * s - (r.sLo : ℝ) * (r.sHi : ℝ) := by
    have h1 : 0 ≤ (s - (r.sLo : ℝ)) * ((r.sHi : ℝ) - s) :=
      mul_nonneg (sub_nonneg.2 hsLo) (sub_nonneg.2 hsHi)
    have h2 : ((r.sLo : ℝ) + (r.sHi : ℝ)) * s - (r.sLo : ℝ) * (r.sHi : ℝ) - s ^ 2
        = (s - (r.sLo : ℝ)) * ((r.sHi : ℝ) - s) := by ring
    linarith only [h1, h2]
  have hssq_tan : 2 * sMid * s - sMid * sMid ≤ s ^ 2 := by
    have h1 : 0 ≤ (s - sMid) ^ 2 := sq_nonneg _
    have h2 : s ^ 2 - (2 * sMid * s - sMid * sMid) = (s - sMid) ^ 2 := by ring
    linarith only [h1, h2]
  have hs32_tan : 3 / 2 * (r.rAnch : ℝ) * s - 1 / 2 * (r.rAnch : ℝ) ^ 3 ≤ s * √s :=
    s32_tangent_le hs_pos.le (by exact_mod_cast hrAnch_nn)
  have hs32_sec : s * √s ≤ (1 - lam) * (r.sigLo : ℝ) + lam * (r.sigHi : ℝ) :=
    s32_secant_ge (by exact_mod_cast hsLo_nn)
      (le_trans (by exact_mod_cast hsLo_nn) hsLo_lt_R.le) hlam0 hlam1
      (by exact_mod_cast hsigLo_nn) (by exact_mod_cast hsigLo_sq)
      (by exact_mod_cast hsigHi_nn) (by exact_mod_cast hsigHi_sq) hs_conv
  have hs52_sec : s ^ 2 * √s
      ≤ (1 - lam) * ((r.sLo : ℝ) * (r.sigLo : ℝ)) + lam * ((r.sHi : ℝ) * (r.sigHi : ℝ)) :=
    s52_secant_ge (by exact_mod_cast hsLo_nn)
      (le_trans (by exact_mod_cast hsLo_nn) hsLo_lt_R.le) hlam0 hlam1
      (by exact_mod_cast hsigLo_nn) (by exact_mod_cast hsigLo_sq)
      (by exact_mod_cast hsigHi_nn) (by exact_mod_cast hsigHi_sq) hs_conv
  -- Evaluate the 4 corner inequalities at x:
  have hp00 := corner_pos_at_x r r.sLo r.sigLo 0 hc00 hxLo hx1
  have hp01 := corner_pos_at_x r r.sLo r.sigLo 1 hc01 hxLo hx1
  have hp10 := corner_pos_at_x r r.sHi r.sigHi 0 hc10 hxLo hx1
  have hp11 := corner_pos_at_x r r.sHi r.sigHi 1 hc11 hxLo hx1
  set w00 := (1 - lam) * (1 - θ)
  set w01 := (1 - lam) * θ
  set w10 := lam * (1 - θ)
  set w11 := lam * θ
  have hmargin : 0 < w00 * _ + w01 * _ + w10 * _ + w11 * _ :=
    multiaff_pos hlam0 hlam1 hθ0 hθ1 hp00 hp01 hp10 hp11
  simp only [Rat.cast_zero, Rat.cast_one] at hmargin
  -- Relate q^3 * ((r.bound : ℝ) - gaussE d (rowBasePoly r F)) to the multiaffine margin:
  have hmq_pow2 : m ^ 2 * q ^ 3 = s ^ 2 * q := by
    rw [hm_sq]; field_simp [hq_pos.ne']
  have hmq_pow32 : m * √m * q ^ 3 = s * √s * q * √q := by
    have hq3 : q ^ 3 = q * q * (√q * √q) := by rw [Real.mul_self_sqrt hq_pos.le]; ring
    rw [hsqrt_m, hm_sq, hq3]
    field_simp [hq_pos.ne', (Real.sqrt_pos.2 hq_pos).ne']
  have hmq_pow52 : m ^ 2 * √m * q ^ 3 = s ^ 2 * √s * √q := by
    have hq3 : q ^ 3 = q * q * (√q * √q) := by rw [Real.mul_self_sqrt hq_pos.le]; ring
    rw [hsqrt_m, hm_sq, hq3]
    field_simp [hq_pos.ne', (Real.sqrt_pos.2 hq_pos).ne']
  have hm_q3 : m * q ^ 3 = s * q ^ 2 := by rw [hm_sq]; field_simp [hq_pos.ne']
  have hu_q3 : u * q ^ 3 = s * x ^ 2 * q ^ 2 := by
    rw [← hx2_eq, hm_sq]; field_simp [hq_pos.ne']
  set sigSecI := (1 - lam) * (r.sigLo : ℝ) + lam * (r.sigHi : ℝ)
  set s52SecI := (1 - lam) * ((r.sLo : ℝ) * (r.sigLo : ℝ))
    + lam * ((r.sHi : ℝ) * (r.sigHi : ℝ))
  set ssqSecI := ((r.sLo : ℝ) + (r.sHi : ℝ)) * s - (r.sLo : ℝ) * (r.sHi : ℝ)
  set ssqTanI := 2 * sMid * s - sMid * sMid
  set sigTanI := 3 / 2 * (r.rAnch : ℝ) * s - 1 / 2 * (r.rAnch : ℝ) ^ 3
  have hp6_nn : 0 ≤ p6 :=
    add_nonneg
      (add_nonneg (mul_nonneg (by norm_num) hx0) (mul_nonneg (by norm_num) (sq_nonneg x)))
      (mul_nonneg (by norm_num) (pow_nonneg hx0 3))
  have hc_pos_nn : 0 ≤ (1 - θ) * (4320 * lam3 + 8 * le3Neg) :=
    mul_nonneg (sub_nonneg.2 hθ1)
      (add_nonneg (mul_nonneg (by norm_num) hlam3_R.le) (mul_nonneg (by norm_num) hle3Neg_nn))
  have hc_neg_nn : 0 ≤ (1 - θ) * (9 * lamNu2 + 8 * le3Pos) + (12 + 48 * θ) * lamE4 :=
    add_nonneg
      (mul_nonneg (sub_nonneg.2 hθ1)
        (add_nonneg (mul_nonneg (by norm_num) hlamNu2_R.le) (mul_nonneg (by norm_num) hle3Pos_nn)))
      (mul_nonneg (add_nonneg (by norm_num) (mul_nonneg (by norm_num) hθ0)) hlamE4_R.le)
  have hc_r1_nn : 0 ≤ lam3 * p6 + (lamNu2 * (6 + 9 * θ) + 8 * θ * le3Pos) :=
    add_nonneg (mul_nonneg hlam3_R.le hp6_nn)
      (add_nonneg
        (mul_nonneg hlamNu2_R.le (add_nonneg (by norm_num) (mul_nonneg (by norm_num) hθ0)))
        (mul_nonneg (mul_nonneg (by norm_num) hθ0) hle3Pos_nn))
  have hc_rtan_nn : 0 ≤ θ * (4320 * lam3 + 8 * le3Neg) :=
    mul_nonneg hθ0
      (add_nonneg (mul_nonneg (by norm_num) hlam3_R.le) (mul_nonneg (by norm_num) hle3Neg_nn))
  have hc_r52_nn : 0 ≤ (1 - θ) * 48 * lamE4 :=
    mul_nonneg (mul_nonneg (sub_nonneg.2 hθ1) (by norm_num)) hlamE4_R.le
  -- Combine q^3 * gaussE d (rowBasePoly r F) ≤ q^3 * r.bound - multiaffine margin:
  have hq3_pos : 0 < q ^ 3 := pow_pos hq_pos 3
  have hsqrt_q_nn : 0 ≤ √q := Real.sqrt_nonneg q
  have hstep1 : q ^ 3 * ((r.bound : ℝ) - gaussE d (rowBasePoly r F))
      ≥ ((r.bound : ℝ) - (lam0 + lam1 + 3 * lam2 + 15 * lam3)
          - s * (lam2 + 15 * lam3 + gvt / 3)) * q ^ 3
        - (s * (8 * m00 + 8 * m01 + 2 * m11 + 16 * mu00 + 16 * mu01 + 4 * mu11 + 6 * gve)
            + s * (6 * m00 + 24 * mu00) * x ^ 2) * q ^ 2
        + ((1 - θ) * (4320 * lam3 + 8 * le3Neg) * s ^ 2
            - ((1 - θ) * (9 * lamNu2 + 8 * le3Pos) + (12 + 48 * θ) * lamE4) * s ^ 2) * q
        - √q * (((lam3 * p6 + (lamNu2 * (6 + 9 * θ) + 8 * θ * le3Pos)) * (s * √s)
            - θ * (4320 * lam3 + 8 * le3Neg) * (s * √s)) * q
            + (1 - θ) * 48 * lamE4 * (s ^ 2 * √s)) := by
    have hmul_b := mul_le_mul_of_nonneg_left hbase_moment hq3_pos.le
    rw [ht3_eq] at hmul_b
    have hid_alg :
        ((lam0 + lam1 + 3 * lam2 + 15 * lam3) + (lam2 + 15 * lam3 + gvt / 3) * s) * q ^ 3
          + (8 * m00 + 8 * m01 + 2 * m11 + 16 * mu00 + 16 * mu01 + 4 * mu11 + 6 * gve)
              * (m * q ^ 3)
          + (6 * m00 + 24 * mu00) * (u * q ^ 3)
          + lam3 * (p6 * (m * √m * q ^ 3)
              - 4320 * ((1 - θ) * (m ^ 2 * q ^ 3) + θ * (m * √m * q ^ 3)))
          + 8 * le3Pos * ((1 - θ) * (m ^ 2 * q ^ 3) + θ * (m * √m * q ^ 3))
          - 8 * le3Neg * ((1 - θ) * (m ^ 2 * q ^ 3) + θ * (m * √m * q ^ 3))
          + lamE4 * ((12 + 48 * θ) * (m ^ 2 * q ^ 3) + 48 * (1 - θ) * (m ^ 2 * √m * q ^ 3))
          + lamNu2 * (9 * ((1 - θ) * (m ^ 2 * q ^ 3) + θ * (m * √m * q ^ 3))
              + 6 * (m * √m * q ^ 3))
        = (lam0 + lam1 + 3 * lam2 + 15 * lam3 + s * (lam2 + 15 * lam3 + gvt / 3)) * q ^ 3
          + (s * (8 * m00 + 8 * m01 + 2 * m11 + 16 * mu00 + 16 * mu01 + 4 * mu11 + 6 * gve)
              + s * (6 * m00 + 24 * mu00) * x ^ 2) * q ^ 2
          - ((1 - θ) * (4320 * lam3 + 8 * le3Neg) * s ^ 2
              - ((1 - θ) * (9 * lamNu2 + 8 * le3Pos) + (12 + 48 * θ) * lamE4) * s ^ 2) * q
          + √q * (((lam3 * p6 + (lamNu2 * (6 + 9 * θ) + 8 * θ * le3Pos)) * (s * √s)
              - θ * (4320 * lam3 + 8 * le3Neg) * (s * √s)) * q
              + (1 - θ) * 48 * lamE4 * (s ^ 2 * √s)) := by
      rw [hm_q3, hu_q3, hmq_pow2, hmq_pow32, hmq_pow52]; ring
    linarith only [hmul_b, hid_alg]
  have hstep2 :
      ((r.bound : ℝ) - (lam0 + lam1 + 3 * lam2 + 15 * lam3)
          - s * (lam2 + 15 * lam3 + gvt / 3)) * q ^ 3
        - (s * (8 * m00 + 8 * m01 + 2 * m11 + 16 * mu00 + 16 * mu01 + 4 * mu11 + 6 * gve)
            + s * (6 * m00 + 24 * mu00) * x ^ 2) * q ^ 2
        + ((1 - θ) * (4320 * lam3 + 8 * le3Neg) * s ^ 2
            - ((1 - θ) * (9 * lamNu2 + 8 * le3Pos) + (12 + 48 * θ) * lamE4) * s ^ 2) * q
        - √q * (((lam3 * p6 + (lamNu2 * (6 + 9 * θ) + 8 * θ * le3Pos)) * (s * √s)
            - θ * (4320 * lam3 + 8 * le3Neg) * (s * √s)) * q
            + (1 - θ) * 48 * lamE4 * (s ^ 2 * √s))
      ≥ ((r.bound : ℝ) - (lam0 + lam1 + 3 * lam2 + 15 * lam3)
          - s * (lam2 + 15 * lam3 + gvt / 3)) * q ^ 3
        - (s * (8 * m00 + 8 * m01 + 2 * m11 + 16 * mu00 + 16 * mu01 + 4 * mu11 + 6 * gve)
            + s * (6 * m00 + 24 * mu00) * x ^ 2) * q ^ 2
        + ((1 - θ) * (4320 * lam3 + 8 * le3Neg) * ssqTanI
            - ((1 - θ) * (9 * lamNu2 + 8 * le3Pos) + (12 + 48 * θ) * lamE4) * ssqSecI) * q
        - √q * (((lam3 * p6 + (lamNu2 * (6 + 9 * θ) + 8 * θ * le3Pos)) * sigSecI
            - θ * (4320 * lam3 + 8 * le3Neg) * sigTanI) * q
            + (1 - θ) * 48 * lamE4 * s52SecI) := by
    have t1 : (1 - θ) * (4320 * lam3 + 8 * le3Neg) * ssqTanI * q
        ≤ (1 - θ) * (4320 * lam3 + 8 * le3Neg) * s ^ 2 * q :=
      mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hssq_tan hc_pos_nn) hq_pos.le
    have t2 : ((1 - θ) * (9 * lamNu2 + 8 * le3Pos) + (12 + 48 * θ) * lamE4) * s ^ 2 * q
        ≤ ((1 - θ) * (9 * lamNu2 + 8 * le3Pos) + (12 + 48 * θ) * lamE4) * ssqSecI * q :=
      mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hssq_sec hc_neg_nn) hq_pos.le
    have t3_le : √q * ((lam3 * p6 + (lamNu2 * (6 + 9 * θ) + 8 * θ * le3Pos)) * (s * √s) * q)
        ≤ √q * ((lam3 * p6 + (lamNu2 * (6 + 9 * θ) + 8 * θ * le3Pos)) * sigSecI * q) :=
      mul_le_mul_of_nonneg_left
        (mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hs32_sec hc_r1_nn) hq_pos.le)
        hsqrt_q_nn
    have t4_le : √q * (θ * (4320 * lam3 + 8 * le3Neg) * sigTanI * q)
        ≤ √q * (θ * (4320 * lam3 + 8 * le3Neg) * (s * √s) * q) :=
      mul_le_mul_of_nonneg_left
        (mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hs32_tan hc_rtan_nn) hq_pos.le)
        hsqrt_q_nn
    have t5_le : √q * ((1 - θ) * 48 * lamE4 * (s ^ 2 * √s))
        ≤ √q * ((1 - θ) * 48 * lamE4 * s52SecI) :=
      mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left hs52_sec hc_r52_nn) hsqrt_q_nn
    linarith only [t1, t2, t3_le, t4_le, t5_le]
  have hmultiaff :
      ((r.bound : ℝ) - (lam0 + lam1 + 3 * lam2 + 15 * lam3)
          - s * (lam2 + 15 * lam3 + gvt / 3)) * q ^ 3
        - (s * (8 * m00 + 8 * m01 + 2 * m11 + 16 * mu00 + 16 * mu01 + 4 * mu11 + 6 * gve)
            + s * (6 * m00 + 24 * mu00) * x ^ 2) * q ^ 2
        + ((1 - θ) * (4320 * lam3 + 8 * le3Neg) * ssqTanI
            - ((1 - θ) * (9 * lamNu2 + 8 * le3Pos) + (12 + 48 * θ) * lamE4) * ssqSecI) * q
        - √q * (((lam3 * p6 + (lamNu2 * (6 + 9 * θ) + 8 * θ * le3Pos)) * sigSecI
            - θ * (4320 * lam3 + 8 * le3Neg) * sigTanI) * q
            + (1 - θ) * 48 * lamE4 * s52SecI)
      = w00 * ((((r.bound : ℝ) - (lam0 + lam1 + 3 * lam2 + 15 * lam3)
            - (r.sLo : ℝ) * (lam2 + 15 * lam3 + gvt / 3)) * q ^ 3
          - ((r.sLo : ℝ) * (8 * m00 + 8 * m01 + 2 * m11 + 16 * mu00 + 16 * mu01 + 4 * mu11
                + 6 * gve) + (r.sLo : ℝ) * (6 * m00 + 24 * mu00) * x ^ 2) * q ^ 2
          + ((1 - 0) * (4320 * lam3 + 8 * le3Neg) * (2 * sMid * (r.sLo : ℝ) - sMid * sMid)
              - ((1 - 0) * (9 * lamNu2 + 8 * le3Pos) + (12 + 48 * 0) * lamE4)
                  * (((r.sLo : ℝ) + (r.sHi : ℝ)) * (r.sLo : ℝ)
                      - (r.sLo : ℝ) * (r.sHi : ℝ))) * q)
          - √q * ((lam3 * (r.sigLo : ℝ) * p6
              + ((lamNu2 * (6 + 9 * 0) + 8 * 0 * le3Pos) * (r.sigLo : ℝ)
                  - 0 * (4320 * lam3 + 8 * le3Neg)
                      * (3 / 2 * (r.rAnch : ℝ) * (r.sLo : ℝ) - 1 / 2 * (r.rAnch : ℝ) ^ 3))) * q
              + (1 - 0) * 48 * lamE4 * ((r.sLo : ℝ) * (r.sigLo : ℝ))))
        + w01 * ((((r.bound : ℝ) - (lam0 + lam1 + 3 * lam2 + 15 * lam3)
            - (r.sLo : ℝ) * (lam2 + 15 * lam3 + gvt / 3)) * q ^ 3
          - ((r.sLo : ℝ) * (8 * m00 + 8 * m01 + 2 * m11 + 16 * mu00 + 16 * mu01 + 4 * mu11
                + 6 * gve) + (r.sLo : ℝ) * (6 * m00 + 24 * mu00) * x ^ 2) * q ^ 2
          + ((1 - 1) * (4320 * lam3 + 8 * le3Neg) * (2 * sMid * (r.sLo : ℝ) - sMid * sMid)
              - ((1 - 1) * (9 * lamNu2 + 8 * le3Pos) + (12 + 48 * 1) * lamE4)
                  * (((r.sLo : ℝ) + (r.sHi : ℝ)) * (r.sLo : ℝ)
                      - (r.sLo : ℝ) * (r.sHi : ℝ))) * q)
          - √q * ((lam3 * (r.sigLo : ℝ) * p6
              + ((lamNu2 * (6 + 9 * 1) + 8 * 1 * le3Pos) * (r.sigLo : ℝ)
                  - 1 * (4320 * lam3 + 8 * le3Neg)
                      * (3 / 2 * (r.rAnch : ℝ) * (r.sLo : ℝ) - 1 / 2 * (r.rAnch : ℝ) ^ 3))) * q
              + (1 - 1) * 48 * lamE4 * ((r.sLo : ℝ) * (r.sigLo : ℝ))))
        + w10 * ((((r.bound : ℝ) - (lam0 + lam1 + 3 * lam2 + 15 * lam3)
            - (r.sHi : ℝ) * (lam2 + 15 * lam3 + gvt / 3)) * q ^ 3
          - ((r.sHi : ℝ) * (8 * m00 + 8 * m01 + 2 * m11 + 16 * mu00 + 16 * mu01 + 4 * mu11
                + 6 * gve) + (r.sHi : ℝ) * (6 * m00 + 24 * mu00) * x ^ 2) * q ^ 2
          + ((1 - 0) * (4320 * lam3 + 8 * le3Neg) * (2 * sMid * (r.sHi : ℝ) - sMid * sMid)
              - ((1 - 0) * (9 * lamNu2 + 8 * le3Pos) + (12 + 48 * 0) * lamE4)
                  * (((r.sLo : ℝ) + (r.sHi : ℝ)) * (r.sHi : ℝ)
                      - (r.sLo : ℝ) * (r.sHi : ℝ))) * q)
          - √q * ((lam3 * (r.sigHi : ℝ) * p6
              + ((lamNu2 * (6 + 9 * 0) + 8 * 0 * le3Pos) * (r.sigHi : ℝ)
                  - 0 * (4320 * lam3 + 8 * le3Neg)
                      * (3 / 2 * (r.rAnch : ℝ) * (r.sHi : ℝ) - 1 / 2 * (r.rAnch : ℝ) ^ 3))) * q
              + (1 - 0) * 48 * lamE4 * ((r.sHi : ℝ) * (r.sigHi : ℝ))))
        + w11 * ((((r.bound : ℝ) - (lam0 + lam1 + 3 * lam2 + 15 * lam3)
            - (r.sHi : ℝ) * (lam2 + 15 * lam3 + gvt / 3)) * q ^ 3
          - ((r.sHi : ℝ) * (8 * m00 + 8 * m01 + 2 * m11 + 16 * mu00 + 16 * mu01 + 4 * mu11
                + 6 * gve) + (r.sHi : ℝ) * (6 * m00 + 24 * mu00) * x ^ 2) * q ^ 2
          + ((1 - 1) * (4320 * lam3 + 8 * le3Neg) * (2 * sMid * (r.sHi : ℝ) - sMid * sMid)
              - ((1 - 1) * (9 * lamNu2 + 8 * le3Pos) + (12 + 48 * 1) * lamE4)
                  * (((r.sLo : ℝ) + (r.sHi : ℝ)) * (r.sHi : ℝ)
                      - (r.sLo : ℝ) * (r.sHi : ℝ))) * q)
          - √q * ((lam3 * (r.sigHi : ℝ) * p6
              + ((lamNu2 * (6 + 9 * 1) + 8 * 1 * le3Pos) * (r.sigHi : ℝ)
                  - 1 * (4320 * lam3 + 8 * le3Neg)
                      * (3 / 2 * (r.rAnch : ℝ) * (r.sHi : ℝ) - 1 / 2 * (r.rAnch : ℝ) ^ 3))) * q
              + (1 - 1) * 48 * lamE4 * ((r.sHi : ℝ) * (r.sigHi : ℝ)))) := by
    dsimp only [w00, w01, w10, w11, sigSecI, s52SecI, ssqSecI, ssqTanI, sigTanI]
    rw [hs_conv]
    clear_value lam0 lam1 lam2 lam3 m00 m01 m11 mu00 mu01 mu11 gvt gve
      lamNu2 lamE4 le3Pos le3Neg p6 q x lam θ sMid
    ring
  have hmargin' : 0 < ((r.bound : ℝ) - (lam0 + lam1 + 3 * lam2 + 15 * lam3)
          - s * (lam2 + 15 * lam3 + gvt / 3)) * q ^ 3
        - (s * (8 * m00 + 8 * m01 + 2 * m11 + 16 * mu00 + 16 * mu01 + 4 * mu11 + 6 * gve)
            + s * (6 * m00 + 24 * mu00) * x ^ 2) * q ^ 2
        + ((1 - θ) * (4320 * lam3 + 8 * le3Neg) * ssqTanI
            - ((1 - θ) * (9 * lamNu2 + 8 * le3Pos) + (12 + 48 * θ) * lamE4) * ssqSecI) * q
        - √q * (((lam3 * p6 + (lamNu2 * (6 + 9 * θ) + 8 * θ * le3Pos)) * sigSecI
            - θ * (4320 * lam3 + 8 * le3Neg) * sigTanI) * q
            + (1 - θ) * 48 * lamE4 * s52SecI) := by
    rw [hmultiaff]
    exact hmargin
  have hpos_q3 : 0 < q ^ 3 * ((r.bound : ℝ) - gaussE d (rowBasePoly r F)) := by
    linarith only [hstep1, hstep2, hmargin']
  have hdiff_pos : 0 < (r.bound : ℝ) - gaussE d (rowBasePoly r F) :=
    (mul_pos_iff_of_pos_left hq3_pos).1 hpos_q3
  linarith only [hl1_le_base, hdiff_pos]

end

end Grothe.Chaos.Third
