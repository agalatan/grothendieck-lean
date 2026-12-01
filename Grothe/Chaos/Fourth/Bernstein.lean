import Grothe.Chaos.Fourth.SOSCheck
import Mathlib

/-!
# Univariate integer polynomial evaluation and 1D Bernstein / de Casteljau soundness

This standalone module proves the real-evaluation identities and strict positivity soundness
(`unitSegStrictOK_sound`, `unitRayStrictOK_sound`) for the pure-integer `List Int` polynomial and
Bernstein subdivision routines in `Grothe/Chaos/Fourth/SOSCheck.lean`.
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open Finset

namespace Grothe.Chaos.Fourth

noncomputable section

/-! ### Univariate Bernstein basis on `[0, 1]` -/

/-- The Bernstein basis polynomial `C(n, m) s^m (1 − s)^(n − m)`. -/
def bbasis (n m : ℕ) (s : ℝ) : ℝ :=
  (n.choose m : ℝ) * s ^ m * (1 - s) ^ (n - m)

lemma filter_le_range' {n j : ℕ} (hj : j ≤ n) :
    (range (n + 1)).filter (fun k ↦ k ≤ j) = range (j + 1) := by
  ext k; simp only [Finset.mem_filter, Finset.mem_range]; omega

lemma filter_ge_range' {n k : ℕ} :
    (range (n + 1)).filter (fun m ↦ k ≤ m) = Finset.Ico k (n + 1) := by
  ext m; simp only [Finset.mem_filter, Finset.mem_range, Finset.mem_Ico]; omega

lemma bbasis_nonneg (n m : ℕ) {s : ℝ} (hs0 : 0 ≤ s) (hs1 : s ≤ 1) : 0 ≤ bbasis n m s := by
  have : 0 ≤ 1 - s := by linarith
  unfold bbasis; positivity

lemma bbasis_sum (n : ℕ) (s : ℝ) : ∑ m ∈ range (n + 1), bbasis n m s = 1 := by
  calc ∑ m ∈ range (n + 1), bbasis n m s
      = ∑ m ∈ range (n + 1), s ^ m * (1 - s) ^ (n - m) * (n.choose m : ℝ) :=
        Finset.sum_congr rfl fun m _ ↦ by simp only [bbasis]; ring
    _ = (s + (1 - s)) ^ n := (add_pow s (1 - s) n).symm
    _ = 1 := by simp

/-- Monomials in the Bernstein basis. -/
lemma pow_eq_bbasis (n k : ℕ) (hk : k ≤ n) (s : ℝ) : s ^ k = ∑ m ∈ range (n + 1),
    (if k ≤ m then ((m.choose k : ℝ) / (n.choose k : ℝ)) else 0) * bbasis n m s := by
  have hck : (0 : ℝ) < n.choose k := by exact_mod_cast Nat.choose_pos hk
  have e1 : ∀ m ∈ range (n + 1),
      (if k ≤ m then ((m.choose k : ℝ) / (n.choose k : ℝ)) else 0) * bbasis n m s
        = if k ≤ m then ((m.choose k : ℝ) / (n.choose k : ℝ)) * bbasis n m s else 0 := by
    intro m _; split_ifs <;> simp
  rw [Finset.sum_congr rfl e1, ← Finset.sum_filter, filter_ge_range', Finset.sum_Ico_eq_sum_range,
    show n + 1 - k = n - k + 1 by omega]
  have key : ∀ i ∈ range (n - k + 1),
      ((k + i).choose k : ℝ) / (n.choose k : ℝ) * bbasis n (k + i) s
        = s ^ k * (((n - k).choose i : ℝ) * s ^ i * (1 - s) ^ (n - k - i)) := by
    intro i hi
    have hi' : i ≤ n - k := by simpa [Nat.lt_succ_iff] using hi
    have hc := Nat.choose_mul (n := n) (k := k + i) (s := k) (by omega)
    rw [show k + i - k = i by omega] at hc
    have hcast : (n.choose (k + i) : ℝ) * ((k + i).choose k : ℝ)
        = (n.choose k : ℝ) * ((n - k).choose i : ℝ) := by exact_mod_cast hc
    simp only [bbasis]
    rw [show n - (k + i) = n - k - i by omega, pow_add]
    field_simp
    linear_combination (s ^ k * s ^ i * (1 - s) ^ (n - k - i)) * hcast
  rw [Finset.sum_congr rfl key, ← Finset.mul_sum]
  have h1 :
      ∑ i ∈ range (n - k + 1), ((n - k).choose i : ℝ) * s ^ i * (1 - s) ^ (n - k - i) = 1 :=
    bbasis_sum (n - k) s
  rw [h1, mul_one]

/-! ### Real evaluation of integer polynomials -/

/-- Horner evaluation of a little-endian `List Int` over `ℝ`. -/
def evalInt : List Int → ℝ → ℝ
  | [], _ => 0
  | a :: p, x => (a : ℝ) + x * evalInt p x

@[simp] lemma evalInt_nil (x : ℝ) : evalInt [] x = 0 := rfl

@[simp] lemma evalInt_cons (a : Int) (p : List Int) (x : ℝ) :
    evalInt (a :: p) x = (a : ℝ) + x * evalInt p x := rfl

lemma evalInt_add : ∀ (p q : List Int) (x : ℝ),
    evalInt (pAdd p q) x = evalInt p x + evalInt q x
  | [], q, _ => by simp [pAdd]
  | _ :: _, [], _ => by simp [pAdd]
  | a :: p, b :: q, x => by
    simp only [pAdd, evalInt_cons, Int.cast_add, evalInt_add p q x]; ring

lemma evalInt_map_neg : ∀ (q : List Int) (x : ℝ),
    evalInt (q.map (- ·)) x = -evalInt q x
  | [], _ => by simp
  | b :: q, x => by
    simp only [List.map_cons, evalInt_cons, Int.cast_neg, evalInt_map_neg q x]; ring

lemma evalInt_sub : ∀ (p q : List Int) (x : ℝ),
    evalInt (pSub p q) x = evalInt p x - evalInt q x
  | [], q, x => by simp [pSub, evalInt_map_neg]
  | _ :: _, [], _ => by simp [pSub]
  | a :: p, b :: q, x => by
    simp only [pSub, evalInt_cons, Int.cast_sub, evalInt_sub p q x]; ring

lemma evalInt_map_mul (c : Int) : ∀ (p : List Int) (x : ℝ),
    evalInt (p.map (c * ·)) x = (c : ℝ) * evalInt p x
  | [], _ => by simp
  | a :: p, x => by
    simp only [List.map_cons, evalInt_cons, Int.cast_mul, evalInt_map_mul c p x]
    ring

lemma evalInt_scale (c : Int) (p : List Int) (x : ℝ) :
    evalInt (pScale c p) x = (c : ℝ) * evalInt p x := by
  unfold pScale
  by_cases hc : c == 0
  · have hc0 : c = 0 := beq_iff_eq.mp hc
    simp [hc0]
  · simp [hc, evalInt_map_mul]

lemma evalInt_mul : ∀ (p q : List Int) (x : ℝ),
    evalInt (pMul p q) x = evalInt p x * evalInt q x
  | [], _, _ => by simp [pMul]
  | a :: p, q, x => by
    simp only [pMul, evalInt_add, evalInt_scale, evalInt_cons, Int.cast_zero, zero_add,
      evalInt_mul p q x]
    ring

lemma evalInt_eq_sum : ∀ (p : List Int) (x : ℝ),
    evalInt p x = ∑ k ∈ range p.length, (p.getD k 0 : ℝ) * x ^ k
  | [], _ => by simp
  | a :: p, x => by
    simp only [evalInt_cons, List.length_cons, evalInt_eq_sum p x, Finset.sum_range_succ',
      List.getD_cons_zero, List.getD_cons_succ, pow_zero, mul_one, pow_succ]
    rw [Finset.mul_sum, add_comm]
    congr 1
    exact Finset.sum_congr rfl fun k _ ↦ by ring

lemma getD_eq_zero_of_trim {d : ℕ} {p : List Int} (ht : pTrimOK d p = true) {k : ℕ}
    (hk : d + 1 ≤ k) : p.getD k 0 = 0 := by
  unfold pTrimOK at ht
  rw [List.all_eq_true] at ht
  by_cases hlt : k < p.length
  · have hmem : p[k] ∈ p.drop (d + 1) := by
      have hidx : k - (d + 1) < (p.drop (d + 1)).length := by simp; omega
      have hget : (p.drop (d + 1))[k - (d + 1)] = p[k] := by
        simp [Nat.add_sub_cancel' hk]
      rw [← hget]
      exact List.getElem_mem hidx
    have h0 := ht p[k] hmem
    simp only [beq_iff_eq] at h0
    rw [List.getD_eq_getElem _ _ hlt, h0]
  · exact List.getD_eq_default _ _ (Nat.le_of_not_lt hlt)

lemma evalInt_eq_sum_of_trim {d : ℕ} {p : List Int} (ht : pTrimOK d p = true) (x : ℝ) :
    evalInt p x = ∑ k ∈ range (d + 1), (p.getD k 0 : ℝ) * x ^ k := by
  rw [evalInt_eq_sum]
  by_cases hle : p.length ≤ d + 1
  · refine Finset.sum_subset (Finset.range_mono hle) fun k hk hkn ↦ ?_
    simp only [Finset.mem_range] at hk hkn
    rw [List.getD_eq_default _ _ (Nat.le_of_not_lt hkn), Int.cast_zero, zero_mul]
  · refine (Finset.sum_subset (Finset.range_mono (Nat.not_le.1 hle).le) fun k hk hkn ↦ ?_).symm
    simp only [Finset.mem_range] at hk hkn
    rw [getD_eq_zero_of_trim ht (Nat.le_of_not_lt hkn), Int.cast_zero, zero_mul]

/-! ### Exact integer Bernstein basis and de Casteljau soundness -/

lemma foldl_lcm_pos : ∀ (l : List ℕ) (acc : ℕ), 0 < acc → (∀ x ∈ l, 0 < x) →
    0 < l.foldl Nat.lcm acc
  | [], _, ha, _ => ha
  | x :: xs, _, ha, hx =>
    foldl_lcm_pos xs _ (Nat.lcm_pos ha (hx x List.mem_cons_self))
      fun y hy ↦ hx y (List.mem_cons_of_mem _ hy)

lemma dvd_foldl_lcm_acc : ∀ (l : List ℕ) (acc : ℕ), acc ∣ l.foldl Nat.lcm acc
  | [], _ => dvd_refl _
  | x :: xs, acc => (Nat.dvd_lcm_left acc x).trans (dvd_foldl_lcm_acc xs _)

lemma mem_dvd_foldl_lcm : ∀ (l : List ℕ) (acc x : ℕ), x ∈ l → x ∣ l.foldl Nat.lcm acc
  | [], _, _, h => absurd h List.not_mem_nil
  | y :: ys, acc, x, h => by
    rcases List.mem_cons.1 h with rfl | hx
    · exact (Nat.dvd_lcm_right acc x).trans (dvd_foldl_lcm_acc ys _)
    · exact mem_dvd_foldl_lcm ys _ x hx

lemma lcmChoose_eq_map (d : ℕ) :
    lcmChoose d = ((List.range (d + 1)).map (d.choose ·)).foldl Nat.lcm 1 := by
  unfold lcmChoose
  rw [List.foldl_map]

lemma lcmChoose_pos (d : ℕ) : 0 < lcmChoose d := by
  rw [lcmChoose_eq_map]
  refine foldl_lcm_pos _ 1 Nat.one_pos fun x hx ↦ ?_
  obtain ⟨j, hj, rfl⟩ := List.mem_map.1 hx
  rw [List.mem_range] at hj
  exact Nat.choose_pos (Nat.lt_succ_iff.1 hj)

lemma choose_dvd_lcmChoose (d k : ℕ) (hk : k ≤ d) : d.choose k ∣ lcmChoose d := by
  rw [lcmChoose_eq_map]
  exact mem_dvd_foldl_lcm _ 1 _ (List.mem_map.2 ⟨k, List.mem_range.2 (Nat.lt_succ_of_le hk), rfl⟩)

/-- Real value of a Bernstein coefficient list `b` of length `d + 1` at `t ∈ [0, 1]`. -/
def evalBern (b : List Int) (t : ℝ) : ℝ :=
  ∑ m ∈ range b.length, (b.getD m 0 : ℝ) * bbasis (b.length - 1) m t

lemma foldl_add_range (f : ℕ → Int) : ∀ (n : ℕ) (acc : Int),
    (List.range n).foldl (fun a k ↦ a + f k) acc = acc + ∑ k ∈ range n, f k
  | 0, acc => by simp
  | n + 1, acc => by
    rw [List.range_succ, List.foldl_append, List.foldl_cons, List.foldl_nil,
      foldl_add_range f n acc, Finset.sum_range_succ]
    ring

lemma evalBern_toBernUnit {d : ℕ} {p : List Int} (ht : pTrimOK d p = true) (t : ℝ) :
    evalBern (toBernUnit p d) t = (lcmChoose d : ℝ) * evalInt p t := by
  set M := lcmChoose d
  have hlen : (toBernUnit p d).length = d + 1 := by simp [toBernUnit]
  rw [evalBern, hlen, Nat.add_sub_cancel, evalInt_eq_sum_of_trim ht]
  have hget : ∀ m ∈ range (d + 1),
      ((toBernUnit p d).getD m 0 : ℝ)
        = ∑ k ∈ range (m + 1),
            (p.getD k 0 : ℝ) * ((m.choose k : ℝ) * ((M / d.choose k : ℕ) : ℝ)) := by
    intro m hm
    have hm' : m < d + 1 := Finset.mem_range.1 hm
    have hidx : (toBernUnit p d).getD m 0
        = (List.range (m + 1)).foldl (fun acc k ↦
            acc + p.getD k 0 * ((m.choose k * (M / d.choose k) : ℕ) : Int)) 0 := by
      rw [List.getD_eq_getElem _ _ (by rw [hlen]; exact hm')]
      simp [toBernUnit, M]
    rw [hidx, foldl_add_range, zero_add, Int.cast_sum]
    refine Finset.sum_congr rfl fun k _ ↦ ?_
    simp only [Int.cast_mul, Int.cast_natCast, Nat.cast_mul]
  have hL : ∑ m ∈ range (d + 1), ((toBernUnit p d).getD m 0 : ℝ) * bbasis d m t
      = ∑ m ∈ range (d + 1), ∑ k ∈ range (d + 1),
          if k ≤ m then (p.getD k 0 : ℝ) * ((m.choose k : ℝ) * ((M / d.choose k : ℕ) : ℝ))
            * bbasis d m t else 0 := by
    refine Finset.sum_congr rfl fun m hm ↦ ?_
    have hm' : m ≤ d := Nat.lt_succ_iff.1 (Finset.mem_range.1 hm)
    rw [hget m hm, Finset.sum_mul, ← Finset.sum_filter, filter_le_range' hm']
  rw [hL, Finset.sum_comm, Finset.mul_sum]
  refine Finset.sum_congr rfl fun k hk ↦ ?_
  have hk' : k ≤ d := Nat.lt_succ_iff.1 (Finset.mem_range.1 hk)
  have hck : (d.choose k : ℝ) ≠ 0 := by exact_mod_cast (Nat.choose_pos hk').ne'
  have hdvd : (d.choose k : ℝ) * ((M / d.choose k : ℕ) : ℝ) = (M : ℝ) := by
    exact_mod_cast Nat.mul_div_cancel' (choose_dvd_lcmChoose d k hk')
  have hdiv : ((M / d.choose k : ℕ) : ℝ) = (M : ℝ) / (d.choose k : ℝ) := by
    rw [eq_div_iff hck, mul_comm, hdvd]
  rw [pow_eq_bbasis d k hk' t, Finset.mul_sum, Finset.mul_sum]
  refine Finset.sum_congr rfl fun m _ ↦ ?_
  split_ifs with hkm
  · rw [hdiv]; ring
  · ring

lemma evalBern_toBernRayUnit {d : ℕ} {p : List Int} (ht : pTrimOK d p = true) {t : ℝ}
    (ht1 : t ≠ 1) :
    evalBern (toBernRayUnit p d) t
      = (lcmChoose d : ℝ) * (1 - t) ^ d * evalInt p (t / (1 - t)) := by
  set M := lcmChoose d
  have h1t : 1 - t ≠ 0 := sub_ne_zero.2 (Ne.symm ht1)
  have hlen : (toBernRayUnit p d).length = d + 1 := by simp [toBernRayUnit]
  rw [evalBern, hlen, Nat.add_sub_cancel, evalInt_eq_sum_of_trim ht, Finset.mul_sum]
  refine Finset.sum_congr rfl fun k hk ↦ ?_
  have hk' : k ≤ d := Nat.lt_succ_iff.1 (Finset.mem_range.1 hk)
  have hidx : (toBernRayUnit p d).getD k 0 = p.getD k 0 * ((M / d.choose k : ℕ) : Int) := by
    rw [List.getD_eq_getElem _ _ (by rw [hlen]; exact Finset.mem_range.1 hk)]
    simp [toBernRayUnit, M]
  have hdvd : (d.choose k : ℝ) * ((M / d.choose k : ℕ) : ℝ) = (M : ℝ) := by
    exact_mod_cast Nat.mul_div_cancel' (choose_dvd_lcmChoose d k hk')
  rw [hidx, bbasis, Int.cast_mul, Int.cast_natCast, div_pow]
  have hpow : (1 - t) ^ d = (1 - t) ^ k * (1 - t) ^ (d - k) := by
    rw [← pow_add, Nat.add_sub_of_le hk']
  have h1 : (p.getD k 0 : ℝ) * ((M / d.choose k : ℕ) : ℝ)
      * ((d.choose k : ℝ) * t ^ k * (1 - t) ^ (d - k))
      = (M : ℝ) * (p.getD k 0 : ℝ) * t ^ k * (1 - t) ^ (d - k) := by
    linear_combination (p.getD k 0 : ℝ) * t ^ k * (1 - t) ^ (d - k) * hdvd
  rw [hpow, h1]
  field_simp [h1t]

lemma dcStep_length : ∀ (b : List Int), (dcStep b).length = b.length - 1
  | [] => rfl
  | [_] => rfl
  | _ :: y :: rest => by
    simp only [dcStep, List.length_cons, dcStep_length (y :: rest)]
    omega

lemma dcStep_getD : ∀ (b : List Int) (i : ℕ), i + 1 < b.length →
    (dcStep b).getD i 0 = b.getD i 0 + b.getD (i + 1) 0
  | [], _, h => by simp at h
  | [_], _, h => by simp at h
  | x :: y :: rest, 0, _ => by simp [dcStep]
  | _ :: y :: rest, i + 1, h => by
    simp only [dcStep, List.getD_cons_succ]
    exact dcStep_getD (y :: rest) i (by simp only [List.length_cons] at h ⊢; omega)

lemma dcStep_iter_length : ∀ (k : ℕ) (b : List Int), (dcStep^[k] b).length = b.length - k
  | 0, _ => by simp
  | k + 1, b => by
    rw [Function.iterate_succ_apply', dcStep_length, dcStep_iter_length k b]; omega

lemma dcStep_iter_getD : ∀ (k : ℕ) (b : List Int) (i : ℕ), i + k < b.length →
    (dcStep^[k] b).getD i 0 = ∑ j ∈ range (k + 1), (k.choose j : Int) * b.getD (i + j) 0
  | 0, b, i, _ => by simp
  | k + 1, b, i, hi => by
    rw [Function.iterate_succ_apply', dcStep_getD _ i (by rw [dcStep_iter_length]; omega),
      dcStep_iter_getD k b i (by omega), dcStep_iter_getD k b (i + 1) (by omega)]
    conv_lhs =>
      arg 1
      rw [Finset.sum_range_succ']
    conv_lhs =>
      arg 2
      rw [Finset.sum_range_succ]
    conv_rhs =>
      rw [Finset.sum_range_succ, Finset.sum_range_succ']
    simp only [Nat.choose_zero_right, Nat.choose_self, Nat.cast_one, one_mul, add_zero]
    have hmid : ∑ j ∈ range k, ((k + 1).choose (j + 1) : Int) * b.getD (i + (j + 1)) 0
        = ∑ j ∈ range k, (k.choose (j + 1) : Int) * b.getD (i + (j + 1)) 0
          + ∑ j ∈ range k, (k.choose j : Int) * b.getD (i + 1 + j) 0 := by
      rw [← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl fun j _ ↦ ?_
      rw [Nat.choose_succ_succ, Nat.cast_add, show i + 1 + j = i + (j + 1) by omega]; ring
    rw [hmid, show i + 1 + k = i + (k + 1) by omega]; ring

private lemma getLastD_eq_getLast {α : Type*} :
    ∀ (l : List α) (d : α) (h : l ≠ []), l.getLastD d = l.getLast h
  | [], _, h => absurd rfl h
  | [_], _, _ => rfl
  | _ :: b :: l, d, _ => getLastD_eq_getLast (b :: l) d (List.cons_ne_nil _ _)

lemma dcSplitAux_spec : ∀ (k : ℕ) (cur rAcc : List Int), cur.length = k + 1 →
    (dcSplitAux k cur rAcc).1.length = k + 1 ∧
    (∀ m ≤ k, (dcSplitAux k cur rAcc).1.getD m 0
      = (dcStep^[m] cur).getD 0 0 * (2 : Int) ^ (k - m)) ∧
    (dcSplitAux k cur rAcc).2
      = ((List.range (k + 1)).map fun j ↦
          (dcStep^[k - j] cur).getD j 0 * (2 : Int) ^ j) ++ rAcc
  | 0, cur, rAcc, hlen => by
    cases cur with
    | nil => simp at hlen
    | cons x rest =>
      cases rest with
      | nil =>
        refine ⟨rfl, fun m hm ↦ ?_, ?_⟩
        · have : m = 0 := Nat.eq_zero_of_le_zero hm
          subst this; simp [dcSplitAux]
        · simp [dcSplitAux]
      | cons _ _ => simp at hlen
  | k + 1, cur, rAcc, hlen => by
    have hne : cur ≠ [] := by intro h; simp [h] at hlen
    have hstep_len : (dcStep cur).length = k + 1 := by rw [dcStep_length, hlen]; omega
    have ih := dcSplitAux_spec k (dcStep cur) ((cur.getLastD 0 * (2 : Int) ^ (k + 1)) :: rAcc)
      hstep_len
    obtain ⟨ih1, ih2, ih3⟩ := ih
    have hhead : cur.headD 0 = cur.getD 0 0 := by cases cur <;> simp
    have hlast : cur.getLastD 0 = cur.getD (k + 1) 0 := by
      rw [getLastD_eq_getLast cur 0 hne, List.getLast_eq_getElem,
        List.getD_eq_getElem _ _ (by omega)]
      congr 1; omega
    simp only [dcSplitAux]
    refine ⟨by rw [List.length_cons, ih1], fun m hm ↦ ?_, ?_⟩
    · cases m with
      | zero => simp only [List.getD_cons_zero, hhead, Nat.sub_zero, Function.iterate_zero_apply]
      | succ m =>
        simp only [List.getD_cons_succ, ih2 m (by omega), Nat.succ_sub_succ_eq_sub,
          Function.iterate_succ_apply]
    · rw [ih3]
      conv_rhs =>
        rw [List.range_succ, List.map_append, List.map_singleton, List.append_assoc,
          List.singleton_append]
      congr 1
      · refine List.map_congr_left fun j hj ↦ ?_
        have hj' : j < k + 1 := List.mem_range.1 hj
        rw [show k + 1 - j = (k - j) + 1 by omega, Function.iterate_succ_apply]
      · simp only [Nat.sub_self, Function.iterate_zero_apply, hlast]

lemma evalBern_dcSplit_left {b : List Int} (hb : b ≠ []) (s : ℝ) :
    evalBern (dcSplit b).1 s = (2 : ℝ) ^ (b.length - 1) * evalBern b (s / 2) := by
  obtain ⟨d, hd⟩ : ∃ d, b.length = d + 1 :=
    Nat.exists_eq_succ_of_ne_zero (List.length_pos_iff.2 hb).ne'
  have hspec : (dcSplit b).1.length = d + 1 ∧
      ∀ m ≤ d, (dcSplit b).1.getD m 0 = (dcStep^[m] b).getD 0 0 * (2 : Int) ^ (d - m) := by
    cases b with
    | nil => exact absurd rfl hb
    | cons x xs =>
      simp only [dcSplit, List.length_cons, Nat.add_sub_cancel] at hd ⊢
      have h := dcSplitAux_spec d (x :: xs) [] (by simp [hd])
      rw [show xs.length = d by omega]
      exact ⟨h.1, h.2.1⟩
  rw [evalBern, evalBern, hspec.1, hd, Nat.add_sub_cancel]
  have hL : ∑ m ∈ range (d + 1), ((dcSplit b).1.getD m 0 : ℝ) * bbasis d m s
      = ∑ m ∈ range (d + 1), ∑ j ∈ range (d + 1),
          if j ≤ m then (b.getD j 0 : ℝ) * ((m.choose j : ℝ) * (2 : ℝ) ^ (d - m)) * bbasis d m s
          else 0 := by
    refine Finset.sum_congr rfl fun m hm ↦ ?_
    have hm' : m ≤ d := Nat.lt_succ_iff.1 (Finset.mem_range.1 hm)
    rw [hspec.2 m hm', dcStep_iter_getD m b 0 (by omega), Int.cast_mul, Int.cast_sum, Int.cast_pow,
      Int.cast_ofNat, Finset.sum_mul, Finset.sum_mul, ← Finset.sum_filter, filter_le_range' hm']
    refine Finset.sum_congr rfl fun j _ ↦ ?_
    simp only [zero_add, Int.cast_mul, Int.cast_natCast]; ring
  rw [hL, Finset.sum_comm, Finset.mul_sum]
  refine Finset.sum_congr rfl fun j hj ↦ ?_
  have hj' : j ≤ d := Nat.lt_succ_iff.1 (Finset.mem_range.1 hj)
  rw [← Finset.sum_filter, filter_ge_range', Finset.sum_Ico_eq_sum_range,
    show d + 1 - j = d - j + 1 by omega]
  have hterm : ∀ r ∈ range (d - j + 1),
      (b.getD j 0 : ℝ) * (((j + r).choose j : ℝ) * (2 : ℝ) ^ (d - (j + r))) * bbasis d (j + r) s
        = (b.getD j 0 : ℝ) * ((d.choose j : ℝ) * s ^ j)
          * (((d - j).choose r : ℝ) * s ^ r * (2 * (1 - s)) ^ (d - j - r)) := by
    intro r hr
    have hr' : r ≤ d - j := Nat.lt_succ_iff.1 (Finset.mem_range.1 hr)
    have hcm := Nat.choose_mul (n := d) (k := j + r) (s := j) (by omega)
    rw [show j + r - j = r by omega] at hcm
    have hcmR : (d.choose (j + r) : ℝ) * ((j + r).choose j : ℝ)
        = (d.choose j : ℝ) * ((d - j).choose r : ℝ) := by exact_mod_cast hcm
    simp only [bbasis]
    rw [show d - (j + r) = d - j - r by omega, pow_add, mul_pow]
    linear_combination (b.getD j 0 : ℝ) * s ^ j * s ^ r * (2 : ℝ) ^ (d - j - r)
      * (1 - s) ^ (d - j - r) * hcmR
  rw [Finset.sum_congr rfl hterm, ← Finset.mul_sum]
  have hbin :
      ∑ r ∈ range (d - j + 1), ((d - j).choose r : ℝ) * s ^ r * (2 * (1 - s)) ^ (d - j - r)
        = (s + 2 * (1 - s)) ^ (d - j) := by
    rw [add_pow]
    refine Finset.sum_congr rfl fun r _ ↦ by ring
  rw [hbin, bbasis]
  have h2pow : (2 : ℝ) ^ d = (2 : ℝ) ^ j * (2 : ℝ) ^ (d - j) := by
    rw [← pow_add, Nat.add_sub_of_le hj']
  rw [h2pow, div_pow, show (1 - s / 2) = (s + 2 * (1 - s)) / 2 by ring, div_pow]
  field_simp

lemma evalBern_dcSplit_right {b : List Int} (hb : b ≠ []) (s : ℝ) :
    evalBern (dcSplit b).2 s = (2 : ℝ) ^ (b.length - 1) * evalBern b ((1 + s) / 2) := by
  obtain ⟨d, hd⟩ : ∃ d, b.length = d + 1 :=
    Nat.exists_eq_succ_of_ne_zero (List.length_pos_iff.2 hb).ne'
  have hspec : (dcSplit b).2
      = (List.range (d + 1)).map fun j ↦ (dcStep^[d - j] b).getD j 0 * (2 : Int) ^ j := by
    cases b with
    | nil => exact absurd rfl hb
    | cons x xs =>
      simp only [dcSplit, List.length_cons, Nat.add_sub_cancel] at hd ⊢
      have h := dcSplitAux_spec d (x :: xs) [] (by simp [hd])
      rw [show xs.length = d by omega, h.2.2, List.append_nil]
  have hlen2 : (dcSplit b).2.length = d + 1 := by rw [hspec]; simp
  rw [evalBern, evalBern, hlen2, hd, Nat.add_sub_cancel]
  have hL : ∑ j ∈ range (d + 1), ((dcSplit b).2.getD j 0 : ℝ) * bbasis d j s
      = ∑ j ∈ range (d + 1), ∑ m ∈ range (d + 1),
          if j ≤ m then (b.getD m 0 : ℝ) * (((d - j).choose (m - j) : ℝ) * (2 : ℝ) ^ j)
            * bbasis d j s
          else 0 := by
    refine Finset.sum_congr rfl fun j hj ↦ ?_
    have hj' : j ≤ d := Nat.lt_succ_iff.1 (Finset.mem_range.1 hj)
    have hget : (dcSplit b).2.getD j 0 = (dcStep^[d - j] b).getD j 0 * (2 : Int) ^ j := by
      rw [List.getD_eq_getElem _ _ (by rw [hlen2]; exact Finset.mem_range.1 hj)]
      simp [hspec]
    rw [hget, dcStep_iter_getD (d - j) b j (by omega), Int.cast_mul, Int.cast_sum, Int.cast_pow,
      Int.cast_ofNat, Finset.sum_mul, Finset.sum_mul, ← Finset.sum_filter, filter_ge_range',
      Finset.sum_Ico_eq_sum_range, show d + 1 - j = d - j + 1 by omega]
    refine Finset.sum_congr rfl fun r _ ↦ ?_
    simp only [Nat.add_sub_cancel_left, Int.cast_mul, Int.cast_natCast]; ring
  rw [hL, Finset.sum_comm, Finset.mul_sum]
  refine Finset.sum_congr rfl fun m hm ↦ ?_
  have hm' : m ≤ d := Nat.lt_succ_iff.1 (Finset.mem_range.1 hm)
  rw [← Finset.sum_filter, filter_le_range' hm']
  have hterm : ∀ j ∈ range (m + 1),
      (b.getD m 0 : ℝ) * (((d - j).choose (m - j) : ℝ) * (2 : ℝ) ^ j) * bbasis d j s
        = (b.getD m 0 : ℝ) * ((d.choose m : ℝ) * (1 - s) ^ (d - m))
          * ((m.choose j : ℝ) * (2 * s) ^ j * (1 - s) ^ (m - j)) := by
    intro j hj
    have hj' : j ≤ m := Nat.lt_succ_iff.1 (Finset.mem_range.1 hj)
    have hcm : d.choose j * (d - j).choose (m - j) = d.choose m * m.choose j :=
      (Nat.choose_mul (n := d) (k := m) (s := j) hj').symm
    have hcmR : (d.choose j : ℝ) * ((d - j).choose (m - j) : ℝ)
        = (d.choose m : ℝ) * (m.choose j : ℝ) := by exact_mod_cast hcm
    simp only [bbasis]
    have hpow : (1 - s) ^ (d - j) = (1 - s) ^ (d - m) * (1 - s) ^ (m - j) := by
      rw [← pow_add, show d - m + (m - j) = d - j by omega]
    rw [hpow, mul_pow]
    linear_combination (b.getD m 0 : ℝ) * (2 : ℝ) ^ j * s ^ j * (1 - s) ^ (d - m)
      * (1 - s) ^ (m - j) * hcmR
  rw [Finset.sum_congr rfl hterm, ← Finset.mul_sum]
  have hbin : ∑ j ∈ range (m + 1), (m.choose j : ℝ) * (2 * s) ^ j * (1 - s) ^ (m - j)
      = (2 * s + (1 - s)) ^ m := by
    rw [add_pow]
    refine Finset.sum_congr rfl fun j _ ↦ by ring
  rw [hbin, bbasis]
  have h2pow : (2 : ℝ) ^ d = (2 : ℝ) ^ m * (2 : ℝ) ^ (d - m) := by
    rw [← pow_add, Nat.add_sub_of_le hm']
  rw [h2pow, show 1 - (1 + s) / 2 = (1 - s) / 2 by ring, show 2 * s + (1 - s) = 1 + s by ring,
    div_pow, div_pow]
  field_simp

/-! ### Strict positivity soundness (`unitSegStrictOK_sound`, `unitRayStrictOK_sound`) -/

lemma evalBern_pos_of_all_pos {b : List Int} (hne : b ≠ []) (hall : ∀ x ∈ b, 0 < x)
    {t : ℝ} (ht0 : 0 ≤ t) (ht1 : t ≤ 1) : 0 < evalBern b t := by
  obtain ⟨d, hd⟩ : ∃ d, b.length = d + 1 :=
    Nat.exists_eq_succ_of_ne_zero (List.length_pos_iff.2 hne).ne'
  rw [evalBern, hd, Nat.add_sub_cancel]
  have hle : ∑ m ∈ range (d + 1), bbasis d m t
      ≤ ∑ m ∈ range (d + 1), (b.getD m 0 : ℝ) * bbasis d m t := by
    refine Finset.sum_le_sum fun m hm ↦ ?_
    have hm' : m < b.length := by rw [hd]; exact Finset.mem_range.1 hm
    have hpos : 0 < b.getD m 0 := by
      rw [List.getD_eq_getElem _ _ hm']
      exact hall b[m] (List.getElem_mem hm')
    have h1 : (1 : ℝ) ≤ (b.getD m 0 : ℝ) := by exact_mod_cast Int.add_one_le_iff.mpr hpos
    have hbb := bbasis_nonneg d m ht0 ht1
    nlinarith
  rw [bbasis_sum] at hle
  linarith

lemma bernAutoStrictOK_nil : ∀ depth : ℕ, bernAutoStrictOK depth [] = false
  | 0 => rfl
  | depth + 1 => by simp [bernAutoStrictOK, dcSplit, bernAutoStrictOK_nil depth]

lemma bernAutoStrictOK_sound : ∀ (depth : ℕ) {b : List Int},
    bernAutoStrictOK depth b = true → ∀ {t : ℝ}, 0 ≤ t → t ≤ 1 → 0 < evalBern b t
  | 0, b, h, t, ht0, ht1 => by
    simp only [bernAutoStrictOK, Bool.and_eq_true, Bool.not_eq_true',
      List.all_eq_true, decide_eq_true_eq] at h
    have hne : b ≠ [] := fun hb ↦ by simp [hb] at h
    exact evalBern_pos_of_all_pos hne h.2 ht0 ht1
  | depth + 1, b, h, t, ht0, ht1 => by
    have hne : b ≠ [] := fun hb ↦ by
      subst hb; rw [bernAutoStrictOK_nil] at h; exact Bool.noConfusion h
    simp only [bernAutoStrictOK, Bool.or_eq_true, Bool.and_eq_true, Bool.not_eq_true',
      List.all_eq_true, decide_eq_true_eq] at h
    rcases h with ⟨_, hall⟩ | ⟨hl, hr⟩
    · exact evalBern_pos_of_all_pos hne hall ht0 ht1
    · have h2pos : (0 : ℝ) < (2 : ℝ) ^ (b.length - 1) := by positivity
      by_cases hmid : t ≤ 1 / 2
      · have hp := bernAutoStrictOK_sound depth hl (t := 2 * t) (by linarith) (by linarith)
        rw [evalBern_dcSplit_left hne (2 * t), show 2 * t / 2 = t by ring] at hp
        exact pos_of_mul_pos_right hp h2pos.le
      · have hp := bernAutoStrictOK_sound depth hr (t := 2 * t - 1) (by linarith) (by linarith)
        rw [evalBern_dcSplit_right hne (2 * t - 1), show (1 + (2 * t - 1)) / 2 = t by ring] at hp
        exact pos_of_mul_pos_right hp h2pos.le

/-- **Soundness of `unitSegStrictOK`**: `0 < evalInt p w` for all `w ∈ [0, 1]`. -/
theorem unitSegStrictOK_sound {d depth : ℕ} {p : List Int}
    (h : unitSegStrictOK d p depth = true) {w : ℝ} (hw0 : 0 ≤ w) (hw1 : w ≤ 1) :
    0 < evalInt p w := by
  simp only [unitSegStrictOK, Bool.and_eq_true] at h
  have hb := bernAutoStrictOK_sound depth h.2 hw0 hw1
  rw [evalBern_toBernUnit h.1 w] at hb
  have hm : (0 : ℝ) < (lcmChoose d : ℝ) := by exact_mod_cast lcmChoose_pos d
  exact pos_of_mul_pos_right hb hm.le

/-- **Soundness of `unitRayStrictOK`**: `0 < evalInt p y` for all `y ≥ 0`. -/
theorem unitRayStrictOK_sound {d depth : ℕ} {p : List Int}
    (h : unitRayStrictOK d p depth = true) {y : ℝ} (hy : 0 ≤ y) :
    0 < evalInt p y := by
  simp only [unitRayStrictOK, Bool.and_eq_true] at h
  set t : ℝ := y / (1 + y)
  have h1y : 0 < 1 + y := by linarith
  have ht0 : 0 ≤ t := div_nonneg hy h1y.le
  have ht1_lt : t < 1 := (div_lt_one h1y).2 (by linarith)
  have hb := bernAutoStrictOK_sound depth h.2 ht0 ht1_lt.le
  rw [evalBern_toBernRayUnit h.1 ht1_lt.ne] at hb
  have hfac : 0 < (lcmChoose d : ℝ) * (1 - t) ^ d := by
    have hm : (0 : ℝ) < (lcmChoose d : ℝ) := by exact_mod_cast lcmChoose_pos d
    have h1t : 0 < 1 - t := by linarith
    positivity
  have hquot : t / (1 - t) = y := by
    simp only [t]
    field_simp [h1y.ne']
    ring
  rw [hquot] at hb
  exact pos_of_mul_pos_right hb hfac.le

/-! ### Real evaluation of `pSymDet3` and `pSymDet4` -/

lemma evalInt_pSymDet3 (a00 a01 a02 a11 a12 a22 : List Int) (x : ℝ) :
    evalInt (pSymDet3 a00 a01 a02 a11 a12 a22) x
      = evalInt a00 x * (evalInt a11 x * evalInt a22 x - evalInt a12 x ^ 2)
        - evalInt a01 x * (evalInt a01 x * evalInt a22 x - evalInt a12 x * evalInt a02 x)
        + evalInt a02 x * (evalInt a01 x * evalInt a12 x - evalInt a11 x * evalInt a02 x) := by
  unfold pSymDet3
  simp only [evalInt_add, evalInt_sub, evalInt_mul]
  ring

lemma evalInt_pSymDet4 (a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 : List Int) (x : ℝ) :
    evalInt (pSymDet4 a00 a01 a02 a03 a11 a12 a13 a22 a23 a33) x
      = evalInt a00 x * evalInt (pSymDet3 a11 a12 a13 a22 a23 a33) x
        - evalInt a01 x
          * (evalInt a01 x * (evalInt a22 x * evalInt a33 x - evalInt a23 x ^ 2)
            - evalInt a12 x * (evalInt a02 x * evalInt a33 x - evalInt a23 x * evalInt a03 x)
            + evalInt a13 x * (evalInt a02 x * evalInt a23 x - evalInt a22 x * evalInt a03 x))
        + evalInt a02 x
          * (evalInt a01 x * (evalInt a12 x * evalInt a33 x - evalInt a13 x * evalInt a23 x)
            - evalInt a11 x * (evalInt a02 x * evalInt a33 x - evalInt a03 x * evalInt a23 x)
            + evalInt a13 x * (evalInt a02 x * evalInt a13 x - evalInt a12 x * evalInt a03 x))
        - evalInt a03 x
          * (evalInt a01 x * (evalInt a12 x * evalInt a23 x - evalInt a22 x * evalInt a13 x)
            - evalInt a11 x * (evalInt a02 x * evalInt a23 x - evalInt a22 x * evalInt a03 x)
            + evalInt a12 x * (evalInt a02 x * evalInt a13 x - evalInt a12 x * evalInt a03 x)) := by
  unfold pSymDet4
  simp only [evalInt_add, evalInt_sub, evalInt_mul]
  ring

end

end Grothe.Chaos.Fourth
