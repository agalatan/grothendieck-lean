import Grothe.Chaos.SOS.Poly
import Mathlib

/-!
# Real-valued soundness of integer polynomials, Bernstein tables, and de Casteljau subdivision

Proves analytic soundness over `ℝ` for the computable checkers in `Grothe/Chaos/SOS/Poly.lean`,
together with `rfl` verification of the precomputed tables `bernCols{4,8,12,18,20}` and
`rayWts{2,4,6,12}`.
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open Finset

namespace Grothe.Chaos.SOS

/-! ### Section 1: Kernel `rfl` identities for precomputed Bernstein tables -/

lemma bernCols4_eq : bernCols4 = mkBernCols 4 := by rfl
lemma bernCols8_eq : bernCols8 = mkBernCols 8 := by rfl
lemma bernCols12_eq : bernCols12 = mkBernCols 12 := by rfl
lemma bernCols18_eq : bernCols18 = mkBernCols 18 := by rfl
lemma bernCols20_eq : bernCols20 = mkBernCols 20 := by rfl

lemma rayWts2_eq : rayWts2 = mkRayWts 2 := by rfl
lemma rayWts4_eq : rayWts4 = mkRayWts 4 := by rfl
lemma rayWts6_eq : rayWts6 = mkRayWts 6 := by rfl
lemma rayWts12_eq : rayWts12 = mkRayWts 12 := by rfl

/-! ### Section 2: Real-valued evaluation and analytic soundness -/

noncomputable section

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

/-- Monomials expressed in the Bernstein basis. -/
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

/-- Horner evaluation of a little-endian `List Int` over `ℝ`. -/
def evalInt : List Int → ℝ → ℝ
  | [], _ => 0
  | a :: p, x => (a : ℝ) + x * evalInt p x

@[simp] lemma evalInt_nil (x : ℝ) : evalInt [] x = 0 := rfl

@[simp] lemma evalInt_cons (a : Int) (p : List Int) (x : ℝ) :
    evalInt (a :: p) x = (a : ℝ) + x * evalInt p x := rfl

lemma intPos_iff (a : Int) : intPos a = true ↔ 0 < a := by
  cases a with
  | ofNat n =>
    cases n with
    | zero => simp [intPos]
    | succ m =>
      change true = true ↔ (0 : Int) < Int.ofNat (m + 1)
      simp
  | negSucc n =>
    change false = true ↔ (0 : Int) < Int.negSucc n
    simp

lemma intIsZero_iff (a : Int) : intIsZero a = true ↔ a = 0 := by
  cases a with
  | ofNat n =>
    cases n with
    | zero =>
      change true = true ↔ (0 : Int) = 0
      simp
    | succ m =>
      change false = true ↔ Int.ofNat (m + 1) = 0
      simp only [Bool.false_eq_true, false_iff]
      intro h
      exact Nat.succ_ne_zero m (Int.ofNat.inj h)
  | negSucc n =>
    change false = true ↔ Int.negSucc n = 0
    simp

lemma intNonneg_iff (a : Int) : intNonneg a = true ↔ 0 ≤ a := by
  cases a with
  | ofNat n =>
    change true = true ↔ (0 : Int) ≤ Int.ofNat n
    simp
  | negSucc n =>
    change false = true ↔ (0 : Int) ≤ Int.negSucc n
    simp

lemma intPow2_eq (n : ℕ) : intPow2 n = (2 : Int) ^ n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simp only [intPow2, ih, pow_succ]
    change (2 : Int) * (2 : Int) ^ n = (2 : Int) ^ n * 2
    ring

lemma evalInt_add : ∀ (p q : List Int) (x : ℝ),
    evalInt (pAdd p q) x = evalInt p x + evalInt q x
  | [], q, _ => by simp [pAdd]
  | _ :: _, [], _ => by simp [pAdd]
  | a :: p, b :: q, x => by
    simp only [pAdd, evalInt_cons, evalInt_add p q x]
    change ((a + b : Int) : ℝ) + x * (evalInt p x + evalInt q x) = _
    push_cast; ring

lemma evalInt_neg : ∀ (q : List Int) (x : ℝ), evalInt (pNeg q) x = -evalInt q x
  | [], _ => by simp [pNeg]
  | b :: q, x => by
    simp only [pNeg, evalInt_cons, evalInt_neg q x]
    change ((-b : Int) : ℝ) + x * -evalInt q x = _
    push_cast; ring

lemma evalInt_sub : ∀ (p q : List Int) (x : ℝ),
    evalInt (pSub p q) x = evalInt p x - evalInt q x
  | [], q, x => by simp [pSub, evalInt_neg]
  | _ :: _, [], _ => by simp [pSub]
  | a :: p, b :: q, x => by
    simp only [pSub, evalInt_cons, evalInt_sub p q x]
    change ((a - b : Int) : ℝ) + x * (evalInt p x - evalInt q x) = _
    push_cast; ring

lemma evalInt_scale (c : Int) : ∀ (p : List Int) (x : ℝ),
    evalInt (pScale c p) x = (c : ℝ) * evalInt p x
  | [], _ => by simp [pScale]
  | a :: p, x => by
    simp only [pScale, evalInt_cons, evalInt_scale c p x]
    change ((c * a : Int) : ℝ) + x * ((c : ℝ) * evalInt p x) = _
    push_cast; ring

lemma evalInt_mul : ∀ (p q : List Int) (x : ℝ),
    evalInt (pMul p q) x = evalInt p x * evalInt q x
  | [], _, _ => by simp [pMul]
  | a :: p, q, x => by
    simp only [pMul, evalInt_add, evalInt_scale, evalInt_cons, evalInt_mul p q x]
    have h0 : ((Int.ofNat 0 : Int) : ℝ) = 0 := Int.cast_zero
    rw [h0]
    ring

lemma evalInt_eq_sum : ∀ (p : List Int) (x : ℝ),
    evalInt p x = ∑ k ∈ range p.length, (p.getD k 0 : ℝ) * x ^ k
  | [], _ => by simp
  | a :: p, x => by
    simp only [evalInt_cons, List.length_cons, evalInt_eq_sum p x, Finset.sum_range_succ',
      List.getD_cons_zero, List.getD_cons_succ, pow_zero, mul_one, pow_succ]
    rw [Finset.mul_sum, add_comm]
    congr 1
    exact Finset.sum_congr rfl fun _ _ ↦ by ring

lemma allZero_iff : ∀ (p : List Int), allZero p = true ↔ ∀ a ∈ p, a = 0
  | [] => by simp [allZero]
  | a :: p => by
    unfold allZero
    split_ifs with h
    · rw [intIsZero_iff] at h
      subst h
      simp [allZero_iff p]
    · simp only [false_iff]
      intro hall
      apply h
      rw [intIsZero_iff]
      exact hall a (List.mem_cons_self ..)

lemma getD_eq_zero_of_allZero {p : List Int} (hz : allZero p = true) (k : ℕ) :
    p.getD k 0 = 0 := by
  by_cases hlt : k < p.length
  · rw [List.getD_eq_getElem _ _ hlt]
    exact (allZero_iff p).1 hz p[k] (List.getElem_mem hlt)
  · exact List.getD_eq_default _ _ (Nat.le_of_not_lt hlt)

lemma getD_eq_zero_of_trim {d : ℕ} {p : List Int} (ht : pTrimOK d p = true) {k : ℕ}
    (hk : d + 1 ≤ k) : p.getD k 0 = 0 := by
  unfold pTrimOK at ht
  by_cases hlt : k < p.length
  · have hmem : p[k] ∈ p.drop (d + 1) := by
      have hidx : k - (d + 1) < (p.drop (d + 1)).length := by simp; omega
      have hget : (p.drop (d + 1))[k - (d + 1)] = p[k] := by
        simp [Nat.add_sub_cancel' hk]
      rw [← hget]
      exact List.getElem_mem hidx
    rw [List.getD_eq_getElem _ _ hlt]
    exact (allZero_iff _).1 ht p[k] hmem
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

lemma pAdd_length_le : ∀ (p q : List Int), (pAdd p q).length ≤ max p.length q.length
  | [], _ => by simp [pAdd]
  | _ :: _, [] => by simp [pAdd]
  | _ :: p, _ :: q => by
    simp only [pAdd, List.length_cons]
    have := pAdd_length_le p q
    omega

lemma pScale_length (c : Int) : ∀ (p : List Int), (pScale c p).length = p.length
  | [] => rfl
  | _ :: p => by simp [pScale, pScale_length c p]

lemma pMul_pair_length_le (a w : Int) : ∀ (p : List Int),
    (pMul p [a, w]).length ≤ p.length + 1
  | [] => by simp [pMul]
  | x :: p => by
    simp only [pMul]
    have h1 := pAdd_length_le (pScale x [a, w]) (Int.ofNat 0 :: pMul p [a, w])
    have h2 := pMul_pair_length_le a w p
    simp only [pScale_length, List.length_cons, List.length_nil] at h1 ⊢
    omega

lemma pAffineAux_length_le (p : List Int) (a w : Int) : ∀ (n : ℕ) (acc : List Int),
    (pAffineAux p a w n acc).length ≤ acc.length + n
  | 0, acc => by simp [pAffineAux]
  | j + 1, acc => by
    simp only [pAffineAux]
    have h1 := pAffineAux_length_le p a w j (pAdd (pMul acc [a, w]) [p.getD j 0])
    have h2 := pAdd_length_le (pMul acc [a, w]) [p.getD j 0]
    have h3 := pMul_pair_length_le a w acc
    simp only [List.length_singleton] at h2
    omega

lemma pAffine_length_le (p : List Int) (d : ℕ) (a w : Int) :
    (pAffine p d a w).length ≤ d + 1 := by
  simpa [pAffine] using pAffineAux_length_le p a w (d + 1) []

lemma evalInt_pAffineAux (p : List Int) (a w : Int) (t : ℝ) : ∀ (n : ℕ) (acc : List Int),
    evalInt (pAffineAux p a w n acc) t
      = evalInt acc t * ((a : ℝ) + (w : ℝ) * t) ^ n
        + ∑ k ∈ range n, (p.getD k 0 : ℝ) * ((a : ℝ) + (w : ℝ) * t) ^ k
  | 0, acc => by simp [pAffineAux]
  | j + 1, acc => by
    simp only [pAffineAux, evalInt_pAffineAux p a w t j, evalInt_add, evalInt_mul, evalInt_cons,
      evalInt_nil, mul_zero, add_zero, Finset.sum_range_succ, pow_succ]
    ring

lemma evalInt_pAffine {d : ℕ} {p : List Int} (ht : pTrimOK d p = true) (a w : Int) (t : ℝ) :
    evalInt (pAffine p d a w) t = evalInt p ((a : ℝ) + (w : ℝ) * t) := by
  rw [pAffine, evalInt_pAffineAux, evalInt_nil, zero_mul, zero_add, evalInt_eq_sum_of_trim ht]

lemma evalInt_pAffine_eq_sum (p : List Int) (d : ℕ) (a w : Int) (t : ℝ) :
    evalInt (pAffine p d a w) t
      = ∑ k ∈ range (d + 1), ((pAffine p d a w).getD k 0 : ℝ) * t ^ k := by
  rw [evalInt_eq_sum]
  refine Finset.sum_subset (Finset.range_mono (pAffine_length_le p d a w)) fun k hk hkn ↦ ?_
  simp only [Finset.mem_range] at hk hkn
  rw [List.getD_eq_default _ _ (Nat.le_of_not_lt hkn), Int.cast_zero, zero_mul]

/-! ### Section 3: `lcmChoose` divisibility and `evalBern` -/

lemma foldl_lcm_pos : ∀ (l : List ℕ) (acc : ℕ), 0 < acc → (∀ x ∈ l, 0 < x) →
    0 < l.foldl Nat.lcm acc
  | [], _, ha, _ => ha
  | x :: xs, _, ha, hx =>
    foldl_lcm_pos xs _ (Nat.lcm_pos ha (hx x (List.mem_cons_self ..)))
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

private lemma allPos_mem : ∀ {b : List Int}, allPos b = true → ∀ a ∈ b, (0 : ℝ) < a
  | [], _, _, h => absurd h List.not_mem_nil
  | hd :: xs, hpos, a, ha => by
    unfold allPos at hpos
    by_cases hx : intPos hd = true
    · simp only [hx, ↓reduceIte] at hpos
      rcases List.mem_cons.1 ha with rfl | hmem
      · exact_mod_cast (intPos_iff a).1 hx
      · exact allPos_mem hpos a hmem
    · simp [hx] at hpos

private lemma allNonneg_mem : ∀ {b : List Int}, allNonneg b = true → ∀ a ∈ b, (0 : ℝ) ≤ a
  | [], _, _, h => absurd h List.not_mem_nil
  | hd :: xs, hnn, a, ha => by
    unfold allNonneg at hnn
    by_cases hx : intNonneg hd = true
    · simp only [hx, ↓reduceIte] at hnn
      rcases List.mem_cons.1 ha with rfl | hmem
      · exact_mod_cast (intNonneg_iff a).1 hx
      · exact allNonneg_mem hnn a hmem
    · simp [hx] at hnn

lemma evalBern_pos_of_allPos {b : List Int} (hb : b ≠ []) (hpos : allPos b = true)
    {t : ℝ} (ht0 : 0 ≤ t) (ht1 : t ≤ 1) : 0 < evalBern b t := by
  have hall := allPos_mem hpos
  obtain ⟨d, hd⟩ : ∃ d, b.length = d + 1 :=
    Nat.exists_eq_succ_of_ne_zero (List.length_pos_iff.2 hb).ne'
  have hmem_pos : ∀ m ∈ range b.length, (0 : ℝ) < (b.getD m 0 : ℝ) := by
    intro m hm
    have hm' : m < b.length := Finset.mem_range.1 hm
    rw [List.getD_eq_getElem _ _ hm']
    exact hall b[m] (List.getElem_mem hm')
  have hge_one : ∀ m ∈ range b.length, (1 : ℝ) ≤ (b.getD m 0 : ℝ) := by
    intro m hm
    have hlt : (0 : Int) < b.getD m 0 := by
      have : (0 : ℝ) < (b.getD m 0 : ℝ) := hmem_pos m hm
      exact_mod_cast this
    have : (1 : Int) ≤ b.getD m 0 := by omega
    exact_mod_cast this
  have hsum : (1 : ℝ) ≤ evalBern b t := by
    rw [evalBern, hd, Nat.add_sub_cancel, ← bbasis_sum d t]
    refine Finset.sum_le_sum fun m hm ↦ ?_
    have hnn := bbasis_nonneg d m ht0 ht1
    have h1 := hge_one m (by rwa [hd])
    nlinarith
  linarith

lemma evalBern_nonneg_of_allNonneg {b : List Int} (hnn : allNonneg b = true)
    {t : ℝ} (ht0 : 0 ≤ t) (ht1 : t ≤ 1) : 0 ≤ evalBern b t := by
  have hall := allNonneg_mem hnn
  refine Finset.sum_nonneg fun m hm ↦ mul_nonneg ?_ (bbasis_nonneg _ _ ht0 ht1)
  have hm' : m < b.length := Finset.mem_range.1 hm
  rw [List.getD_eq_getElem _ _ hm']
  exact hall b[m] (List.getElem_mem hm')

/-! ### Section 4: Soundness of `toBernCols` and `toBernRayNat` -/

lemma addScaledCol_length (c : Int) : ∀ (acc : List Int) (col : List Nat),
    (addScaledCol c acc col).length = acc.length
  | [], _ => rfl
  | _ :: _, [] => rfl
  | _ :: acc, _ :: col => by
    simp only [addScaledCol, List.length_cons, addScaledCol_length c acc col]

lemma addScaledCol_getD (c : Int) : ∀ (acc : List Int) (col : List Nat) (k : ℕ),
    acc.length = col.length →
    (addScaledCol c acc col).getD k 0 = acc.getD k 0 + c * (col.getD k 0 : Int)
  | [], [], k, _ => by simp [addScaledCol]
  | a :: acc, w :: col, 0, _ => by
    simp only [addScaledCol, List.getD_cons_zero]
    cases w with
    | zero => simp
    | succ m => rfl
  | a :: acc, w :: col, k + 1, hlen => by
    simp only [addScaledCol, List.getD_cons_succ]
    exact addScaledCol_getD c acc col k (by simp at hlen; exact hlen)

lemma toBernColsAux_spec : ∀ (p : List Int) (cols : List (List Nat)) (acc b : List Int),
    (∀ col ∈ cols, col.length = acc.length) →
    toBernColsAux p cols acc = some b →
    b.length = acc.length ∧
    allZero (p.drop cols.length) = true ∧
    ∀ k < acc.length, (b.getD k 0 : ℝ) = (acc.getD k 0 : ℝ) +
      ∑ j ∈ range cols.length, (p.getD j 0 : ℝ) * (((cols.getD j []).getD k 0 : ℕ) : ℝ)
  | [], cols, acc, b, _, h => by
    simp only [toBernColsAux, Option.some.injEq] at h
    subst h
    refine ⟨rfl, by simp [allZero], fun k _ ↦ by simp⟩
  | c :: p, [], acc, b, _, h => by
    simp only [toBernColsAux] at h
    split_ifs at h with hz
    · simp only [Option.some.injEq] at h
      subst h
      exact ⟨rfl, by simpa using hz, fun k _ ↦ by simp⟩
  | c :: p, col :: cols, acc, b, hlen, h => by
    have hcol_len : col.length = acc.length := hlen col (List.mem_cons_self ..)
    have hcols_len : ∀ col' ∈ cols, col'.length = acc.length :=
      fun col' h' ↦ hlen col' (List.mem_cons_of_mem _ h')
    simp only [toBernColsAux] at h
    split_ifs at h with hc0
    · rw [intIsZero_iff] at hc0
      subst hc0
      obtain ⟨hb_len, hdrop, hget⟩ := toBernColsAux_spec p cols acc b hcols_len h
      refine ⟨hb_len, by simpa using hdrop, fun k hk ↦ ?_⟩
      rw [hget k hk, List.length_cons, Finset.sum_range_succ']
      simp
    · have hcols_len' : ∀ col' ∈ cols, col'.length = (addScaledCol c acc col).length := by
        intro col' h'
        rw [addScaledCol_length]
        exact hcols_len col' h'
      obtain ⟨hb_len, hdrop, hget⟩ :=
        toBernColsAux_spec p cols (addScaledCol c acc col) b hcols_len' h
      rw [addScaledCol_length] at hb_len
      refine ⟨hb_len, by simpa using hdrop, fun k hk ↦ ?_⟩
      have hk' : k < (addScaledCol c acc col).length := by rwa [addScaledCol_length]
      rw [hget k hk', addScaledCol_getD c acc col k hcol_len.symm, Int.cast_add, Int.cast_mul,
        Int.cast_natCast, List.length_cons, Finset.sum_range_succ']
      simp only [List.getD_cons_zero, List.getD_cons_succ]
      ring

/-- Analytic identity for `toBernCols p (mkBernCols d)`: if it returns `some b`, then
`evalBern b t = (lcmChoose d : ℝ) * evalInt p t` for all `t : ℝ`. -/
theorem evalBern_toBernCols {d : ℕ} {p b : List Int}
    (h : toBernCols p (mkBernCols d) = some b) (t : ℝ) :
    b.length = d + 1 ∧ evalBern b t = (lcmChoose d : ℝ) * evalInt p t := by
  have hmk_len : (mkBernCols d).length = d + 1 := by simp [mkBernCols]
  have hcol_len : ∀ col ∈ mkBernCols d,
      col.length = (List.replicate (mkBernCols d).length (Int.ofNat 0)).length := by
    intro col hcol
    rw [List.length_replicate, hmk_len]
    unfold mkBernCols at hcol
    obtain ⟨j, _, rfl⟩ := List.mem_map.1 hcol
    simp [mkBernCol]
  obtain ⟨hb_len, hdrop, hget⟩ := toBernColsAux_spec p (mkBernCols d) _ b hcol_len h
  rw [List.length_replicate, hmk_len] at hb_len
  rw [hmk_len] at hdrop
  refine ⟨hb_len, ?_⟩
  have htrim : pTrimOK d p = true := hdrop
  rw [evalBern, hb_len, Nat.add_sub_cancel, evalInt_eq_sum_of_trim htrim]
  have hentry : ∀ k ∈ range (d + 1), (b.getD k 0 : ℝ) =
      ∑ j ∈ range (d + 1),
        (p.getD j 0 : ℝ) * (if j ≤ k then ((k.choose j : ℝ) *
          ((lcmChoose d / d.choose j : ℕ) : ℝ)) else 0) := by
    intro k hk
    have hk' : k < d + 1 := Finset.mem_range.1 hk
    have hk'' : k < (List.replicate (mkBernCols d).length (Int.ofNat 0)).length := by
      rwa [List.length_replicate, hmk_len]
    rw [hget k hk'', hmk_len]
    have hrep0 : ((List.replicate (d + 1) (Int.ofNat 0)).getD k 0 : ℝ) = 0 := by
      rw [List.getD_eq_getElem _ _ (by simp [hk']), List.getElem_replicate]
      exact Int.cast_zero
    rw [hrep0, zero_add]
    refine Finset.sum_congr rfl fun j hj ↦ ?_
    have hj' : j < d + 1 := Finset.mem_range.1 hj
    have hcolj : (mkBernCols d).getD j [] = mkBernCol d (lcmChoose d) j := by
      rw [List.getD_eq_getElem _ _ (by rw [hmk_len]; exact hj')]
      simp [mkBernCols]
    rw [hcolj]
    have hentryj : (mkBernCol d (lcmChoose d) j).getD k 0 =
        if j ≤ k then k.choose j * (lcmChoose d / d.choose j) else 0 := by
      rw [List.getD_eq_getElem _ _ (by simp [mkBernCol, hk'])]
      simp [mkBernCol]
    rw [hentryj]
    split_ifs <;> simp
  have hL : ∑ k ∈ range (d + 1), (b.getD k 0 : ℝ) * bbasis d k t =
      ∑ k ∈ range (d + 1), ∑ j ∈ range (d + 1),
        (p.getD j 0 : ℝ) * (if j ≤ k then ((k.choose j : ℝ) *
          ((lcmChoose d / d.choose j : ℕ) : ℝ)) else 0) * bbasis d k t := by
    refine Finset.sum_congr rfl fun k hk ↦ ?_
    rw [hentry k hk, Finset.sum_mul]
  rw [hL, Finset.sum_comm, Finset.mul_sum]
  refine Finset.sum_congr rfl fun j hj ↦ ?_
  have hj' : j ≤ d := Nat.lt_succ_iff.1 (Finset.mem_range.1 hj)
  have hcj : (d.choose j : ℝ) ≠ 0 := by exact_mod_cast (Nat.choose_pos hj').ne'
  have hdvd : (d.choose j : ℝ) * ((lcmChoose d / d.choose j : ℕ) : ℝ) = (lcmChoose d : ℝ) := by
    exact_mod_cast Nat.mul_div_cancel' (choose_dvd_lcmChoose d j hj')
  have hdiv : ((lcmChoose d / d.choose j : ℕ) : ℝ) = (lcmChoose d : ℝ) / (d.choose j : ℝ) := by
    rw [eq_div_iff hcj, mul_comm, hdvd]
  rw [pow_eq_bbasis d j hj' t, Finset.mul_sum, Finset.mul_sum]
  refine Finset.sum_congr rfl fun k _ ↦ ?_
  split_ifs with hjk
  · rw [hdiv]; ring
  · ring

lemma toBernRayNat_spec : ∀ (p : List Int) (wts : List Nat) (b : List Int),
    toBernRayNat p wts = some b →
    b.length = wts.length ∧
    allZero (p.drop wts.length) = true ∧
    ∀ k < wts.length, b.getD k 0 = p.getD k 0 * (wts.getD k 0 : Int)
  | [], [], b, h => by
    simp only [toBernRayNat, Option.some.injEq] at h
    subst h
    exact ⟨rfl, rfl, fun k hk ↦ by simp at hk⟩
  | [], w :: ws, b, h => by
    simp only [toBernRayNat] at h
    cases hrest : toBernRayNat [] ws with
    | none => simp [hrest] at h
    | some rest =>
      simp only [hrest, Option.some.injEq] at h
      subst h
      obtain ⟨hlen, _, hget⟩ := toBernRayNat_spec [] ws rest hrest
      refine ⟨by simp [hlen], by simp [allZero], fun k hk ↦ ?_⟩
      cases k with
      | zero => simp
      | succ k =>
        simp only [List.getD_cons_succ]
        simpa using hget k (by simp at hk; omega)
  | c :: p, [], b, h => by
    simp only [toBernRayNat] at h
    split_ifs at h with hz
    · simp only [Option.some.injEq] at h
      subst h
      exact ⟨rfl, by simpa using hz, fun k hk ↦ by simp at hk⟩
  | c :: p, w :: ws, b, h => by
    simp only [toBernRayNat] at h
    cases hrest : toBernRayNat p ws with
    | none => simp [hrest] at h
    | some rest =>
      simp only [hrest, Option.some.injEq] at h
      subst h
      obtain ⟨hlen, hdrop, hget⟩ := toBernRayNat_spec p ws rest hrest
      refine ⟨by simp [hlen], by simpa using hdrop, fun k hk ↦ ?_⟩
      cases k with
      | zero => simp only [List.getD_cons_zero]; rfl
      | succ k =>
        simp only [List.getD_cons_succ]
        exact hget k (by simp at hk; omega)

/-- Analytic identity for `toBernRayNat p (mkRayWts d)` on `y = t / (1 - t)`. -/
theorem evalBern_toBernRayNat {d : ℕ} {p b : List Int}
    (h : toBernRayNat p (mkRayWts d) = some b) {t : ℝ} (ht1 : t ≠ 1) :
    b.length = d + 1 ∧
      evalBern b t = (lcmChoose d : ℝ) * (1 - t) ^ d * evalInt p (t / (1 - t)) := by
  have hw_len : (mkRayWts d).length = d + 1 := by simp [mkRayWts]
  obtain ⟨hb_len, hdrop, hget⟩ := toBernRayNat_spec p (mkRayWts d) b h
  rw [hw_len] at hb_len hdrop
  refine ⟨hb_len, ?_⟩
  have h1t : 1 - t ≠ 0 := sub_ne_zero.2 (Ne.symm ht1)
  have htrim : pTrimOK d p = true := hdrop
  rw [evalBern, hb_len, Nat.add_sub_cancel, evalInt_eq_sum_of_trim htrim, Finset.mul_sum]
  refine Finset.sum_congr rfl fun k hk ↦ ?_
  have hk' : k ≤ d := Nat.lt_succ_iff.1 (Finset.mem_range.1 hk)
  have hidx := hget k (by rw [hw_len]; exact Finset.mem_range.1 hk)
  have hw_k : (mkRayWts d).getD k 0 = lcmChoose d / d.choose k := by
    rw [List.getD_eq_getElem _ _ (by rw [hw_len]; exact Finset.mem_range.1 hk)]
    simp [mkRayWts]
  rw [hw_k] at hidx
  have hdvd : (d.choose k : ℝ) * ((lcmChoose d / d.choose k : ℕ) : ℝ) = (lcmChoose d : ℝ) := by
    exact_mod_cast Nat.mul_div_cancel' (choose_dvd_lcmChoose d k hk')
  rw [hidx, bbasis, Int.cast_mul, Int.cast_natCast, div_pow]
  have hpow : (1 - t) ^ d = (1 - t) ^ k * (1 - t) ^ (d - k) := by
    rw [← pow_add, Nat.add_sub_of_le hk']
  have h1 : (p.getD k 0 : ℝ) * ((lcmChoose d / d.choose k : ℕ) : ℝ)
      * ((d.choose k : ℝ) * t ^ k * (1 - t) ^ (d - k))
      = (lcmChoose d : ℝ) * (p.getD k 0 : ℝ) * t ^ k * (1 - t) ^ (d - k) := by
    linear_combination (p.getD k 0 : ℝ) * t ^ k * (1 - t) ^ (d - k) * hdvd
  rw [hpow, h1]
  field_simp [h1t]

/-! ### Section 5: Soundness of `toBernSeg`, `toBernRay`, and de Casteljau subdivision -/

lemma foldl_add_range (f : ℕ → Int) : ∀ (n : ℕ) (acc : Int),
    (List.range n).foldl (fun a k ↦ Int.add a (f k)) acc = acc + ∑ k ∈ range n, f k
  | 0, acc => by simp
  | n + 1, acc => by
    rw [List.range_succ, List.foldl_append, List.foldl_cons, List.foldl_nil,
      foldl_add_range f n acc, Finset.sum_range_succ]
    change acc + ∑ k ∈ range n, f k + f n = _
    ring

lemma evalBern_toBernSeg {d : ℕ} {p : List Int} (ht : pTrimOK d p = true) (a w : Int) (t : ℝ) :
    evalBern (toBernSeg p d a w) t = (lcmChoose d : ℝ) * evalInt p ((a : ℝ) + (w : ℝ) * t) := by
  set q := pAffine p d a w
  set M := lcmChoose d
  have hlen : (toBernSeg p d a w).length = d + 1 := by simp [toBernSeg]
  rw [evalBern, hlen, Nat.add_sub_cancel, ← evalInt_pAffine ht a w t, evalInt_pAffine_eq_sum]
  have hget : ∀ m ∈ range (d + 1),
      ((toBernSeg p d a w).getD m 0 : ℝ)
        = ∑ k ∈ range (m + 1),
            (q.getD k 0 : ℝ) * ((m.choose k : ℝ) * ((M / d.choose k : ℕ) : ℝ)) := by
    intro m hm
    have hm' : m < d + 1 := Finset.mem_range.1 hm
    have hidx : (toBernSeg p d a w).getD m 0
        = (List.range (m + 1)).foldl (fun acc k ↦
            Int.add acc (Int.mul (q.getD k 0) (Int.ofNat (m.choose k * (M / d.choose k))))) 0 := by
      rw [List.getD_eq_getElem _ _ (by rw [hlen]; exact hm')]
      simp [toBernSeg, q, M]
    rw [hidx, foldl_add_range, zero_add, Int.cast_sum]
    refine Finset.sum_congr rfl fun k _ ↦ ?_
    change ((q.getD k 0 * ((m.choose k * (M / d.choose k) : ℕ) : Int) : Int) : ℝ) = _
    simp only [Int.cast_mul, Int.cast_natCast, Nat.cast_mul]
  have hL : ∑ m ∈ range (d + 1), ((toBernSeg p d a w).getD m 0 : ℝ) * bbasis d m t
      = ∑ m ∈ range (d + 1), ∑ k ∈ range (d + 1),
          if k ≤ m then (q.getD k 0 : ℝ) * ((m.choose k : ℝ) * ((M / d.choose k : ℕ) : ℝ))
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

lemma evalBern_toBernRay {d : ℕ} {p : List Int} (ht : pTrimOK d p = true) (a w : Int) {t : ℝ}
    (ht1 : t ≠ 1) :
    evalBern (toBernRay p d a w) t
      = (lcmChoose d : ℝ) * (1 - t) ^ d * evalInt p ((a : ℝ) + (w : ℝ) * (t / (1 - t))) := by
  set q := pAffine p d a w
  set M := lcmChoose d
  have h1t : 1 - t ≠ 0 := sub_ne_zero.2 (Ne.symm ht1)
  have hlen : (toBernRay p d a w).length = d + 1 := by simp [toBernRay]
  rw [evalBern, hlen, Nat.add_sub_cancel, ← evalInt_pAffine ht a w (t / (1 - t)),
    evalInt_pAffine_eq_sum, Finset.mul_sum]
  refine Finset.sum_congr rfl fun k hk ↦ ?_
  have hk' : k ≤ d := Nat.lt_succ_iff.1 (Finset.mem_range.1 hk)
  have hidx : (toBernRay p d a w).getD k 0 = q.getD k 0 * ((M / d.choose k : ℕ) : Int) := by
    rw [List.getD_eq_getElem _ _ (by rw [hlen]; exact Finset.mem_range.1 hk)]
    simp [toBernRay, q, M]
  have hdvd : (d.choose k : ℝ) * ((M / d.choose k : ℕ) : ℝ) = (M : ℝ) := by
    exact_mod_cast Nat.mul_div_cancel' (choose_dvd_lcmChoose d k hk')
  rw [hidx, bbasis, Int.cast_mul, Int.cast_natCast, div_pow]
  have hpow : (1 - t) ^ d = (1 - t) ^ k * (1 - t) ^ (d - k) := by
    rw [← pow_add, Nat.add_sub_of_le hk']
  have h1 : (q.getD k 0 : ℝ) * ((M / d.choose k : ℕ) : ℝ)
      * ((d.choose k : ℝ) * t ^ k * (1 - t) ^ (d - k))
      = (M : ℝ) * (q.getD k 0 : ℝ) * t ^ k * (1 - t) ^ (d - k) := by
    linear_combination (q.getD k 0 : ℝ) * t ^ k * (1 - t) ^ (d - k) * hdvd
  rw [hpow, h1]
  field_simp [h1t]
  ring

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
    have ih := dcSplitAux_spec k (dcStep cur)
      (Int.mul (cur.getLastD (Int.ofNat 0)) (intPow2 (k + 1)) :: rAcc) hstep_len
    obtain ⟨ih1, ih2, ih3⟩ := ih
    have hhead : cur.headD (Int.ofNat 0) = cur.getD 0 0 := by cases cur <;> simp
    have hlast : cur.getLastD (Int.ofNat 0) = cur.getD (k + 1) 0 := by
      rw [getLastD_eq_getLast cur (Int.ofNat 0) hne, List.getLast_eq_getElem,
        List.getD_eq_getElem _ _ (by omega)]
      congr 1; omega
    have hp2 : intPow2 (k + 1) = (2 : Int) ^ (k + 1) := intPow2_eq (k + 1)
    simp only [dcSplitAux]
    refine ⟨by rw [List.length_cons, ih1], fun m hm ↦ ?_, ?_⟩
    · cases m with
      | zero =>
        simp only [List.getD_cons_zero, hhead, hp2, Nat.sub_zero, Function.iterate_zero_apply]
        rfl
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
      · simp only [Nat.sub_self, Function.iterate_zero_apply, hlast, hp2]
        rfl

lemma dcSplit_ne_nil {b : List Int} (hb : b ≠ []) :
    (dcSplit b).1 ≠ [] ∧ (dcSplit b).2 ≠ [] := by
  cases b with
  | nil => exact absurd rfl hb
  | cons x xs =>
    have h := dcSplitAux_spec xs.length (x :: xs) [] (by simp)
    refine ⟨List.ne_nil_of_length_pos (by simp [dcSplit, h.1]),
      List.ne_nil_of_length_pos (by simp [dcSplit, h.2.2])⟩

lemma evalBern_dcSplit_left {b : List Int} (hb : b ≠ []) (s : ℝ) :
    evalBern (dcSplit b).1 s = (2 : ℝ) ^ (b.length - 1) * evalBern b (s / 2) := by
  obtain ⟨d, hd⟩ : ∃ d, b.length = d + 1 :=
    Nat.exists_eq_succ_of_ne_zero (List.length_pos_iff.2 hb).ne'
  have hspec : (dcSplit b).1.length = d + 1 ∧
      ∀ m ≤ d, (dcSplit b).1.getD m 0 = (dcStep^[m] b).getD 0 0 * (2 : Int) ^ (d - m) := by
    cases b with
    | nil => exact absurd rfl hb
    | cons x xs =>
      simp only [dcSplit, List.length_cons] at hd ⊢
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
      simp only [dcSplit, List.length_cons] at hd ⊢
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

/-- Soundness of adaptive de Casteljau strict positivity on `[0, 1]`. -/
theorem bernAutoStrictOK_sound : ∀ (depth : ℕ) (b : List Int),
    b ≠ [] → bernAutoStrictOK depth b = true → ∀ t : ℝ, 0 ≤ t → t ≤ 1 → 0 < evalBern b t
  | depth, b, hb, hok, t, ht0, ht1 => by
    unfold bernAutoStrictOK at hok
    by_cases hap : allPos b = true
    · exact evalBern_pos_of_allPos hb hap ht0 ht1
    · simp only [hap, Bool.false_eq_true, ↓reduceIte] at hok
      cases b with
      | nil => exact absurd rfl hb
      | cons x xs =>
        simp only at hok
        split_ifs at hok with hbad
        cases depth with
        | zero => simp at hok
        | succ d' =>
          simp only [Bool.and_eq_true] at hok
          obtain ⟨hL, hR⟩ := hok
          obtain ⟨hneL, hneR⟩ := dcSplit_ne_nil (List.cons_ne_nil x xs)
          have h2pos : (0 : ℝ) < (2 : ℝ) ^ ((x :: xs).length - 1) := by positivity
          by_cases hhalf : t ≤ 1 / 2
          · have hsub := bernAutoStrictOK_sound d' (dcSplit (x :: xs)).1 hneL hL (2 * t)
              (by linarith) (by linarith)
            rw [evalBern_dcSplit_left (List.cons_ne_nil x xs) (2 * t),
              show (2 * t) / 2 = t by ring] at hsub
            exact pos_of_mul_pos_right hsub h2pos.le
          · have hsub := bernAutoStrictOK_sound d' (dcSplit (x :: xs)).2 hneR hR (2 * t - 1)
              (by linarith) (by linarith)
            rw [evalBern_dcSplit_right (List.cons_ne_nil x xs) (2 * t - 1),
              show (1 + (2 * t - 1)) / 2 = t by ring] at hsub
            exact pos_of_mul_pos_right hsub h2pos.le

/-- Soundness of adaptive de Casteljau nonnegativity on `[0, 1]`. -/
theorem bernAutoNonnegOK_sound : ∀ (depth : ℕ) (b : List Int),
    b ≠ [] → bernAutoNonnegOK depth b = true → ∀ t : ℝ, 0 ≤ t → t ≤ 1 → 0 ≤ evalBern b t
  | depth, b, hb, hok, t, ht0, ht1 => by
    unfold bernAutoNonnegOK at hok
    by_cases hap : allNonneg b = true
    · exact evalBern_nonneg_of_allNonneg hap ht0 ht1
    · simp only [hap, Bool.false_eq_true, ↓reduceIte] at hok
      cases b with
      | nil => exact absurd rfl hb
      | cons x xs =>
        simp only at hok
        split_ifs at hok with hbad
        cases depth with
        | zero => simp at hok
        | succ d' =>
          simp only [Bool.and_eq_true] at hok
          obtain ⟨hL, hR⟩ := hok
          obtain ⟨hneL, hneR⟩ := dcSplit_ne_nil (List.cons_ne_nil x xs)
          have h2pos : (0 : ℝ) < (2 : ℝ) ^ ((x :: xs).length - 1) := by positivity
          by_cases hhalf : t ≤ 1 / 2
          · have hsub := bernAutoNonnegOK_sound d' (dcSplit (x :: xs)).1 hneL hL (2 * t)
              (by linarith) (by linarith)
            rw [evalBern_dcSplit_left (List.cons_ne_nil x xs) (2 * t),
              show (2 * t) / 2 = t by ring] at hsub
            exact nonneg_of_mul_nonneg_right hsub h2pos
          · have hsub := bernAutoNonnegOK_sound d' (dcSplit (x :: xs)).2 hneR hR (2 * t - 1)
              (by linarith) (by linarith)
            rw [evalBern_dcSplit_right (List.cons_ne_nil x xs) (2 * t - 1),
              show (1 + (2 * t - 1)) / 2 = t by ring] at hsub
            exact nonneg_of_mul_nonneg_right hsub h2pos

/-- Soundness of `checkBernCols` at degree `d` on `[0, 1]`. -/
theorem checkBernCols_sound {depth d : ℕ} {p : List Int}
    (hok : checkBernCols depth (mkBernCols d) p = true) {t : ℝ} (ht0 : 0 ≤ t) (ht1 : t ≤ 1) :
    0 < evalInt p t := by
  unfold checkBernCols at hok
  cases h : toBernCols p (mkBernCols d) with
  | none => simp [h] at hok
  | some b =>
    simp only [h] at hok
    obtain ⟨hlen, heval⟩ := evalBern_toBernCols h t
    have hbne : b ≠ [] := List.ne_nil_of_length_pos (by omega)
    have hpos := bernAutoStrictOK_sound depth b hbne hok t ht0 ht1
    rw [heval] at hpos
    have hM : (0 : ℝ) < (lcmChoose d : ℝ) := by exact_mod_cast lcmChoose_pos d
    exact pos_of_mul_pos_right hpos hM.le

/-- Soundness of `checkBernRayNat` at degree `d` on `[0, ∞)`. -/
theorem checkBernRayNat_sound {depth d : ℕ} {p : List Int}
    (hok : checkBernRayNat depth (mkRayWts d) p = true) {y : ℝ} (hy : 0 ≤ y) :
    0 < evalInt p y := by
  unfold checkBernRayNat at hok
  cases h : toBernRayNat p (mkRayWts d) with
  | none => simp [h] at hok
  | some b =>
    simp only [h] at hok
    set t : ℝ := y / (1 + y)
    have h1y : 0 < 1 + y := by linarith
    have ht0 : 0 ≤ t := div_nonneg hy h1y.le
    have ht1_lt : t < 1 := (div_lt_one h1y).2 (by linarith)
    have ht1 : t ≤ 1 := ht1_lt.le
    have h1t : 1 - t = 1 / (1 + y) := by
      dsimp only [t]; field_simp [h1y.ne']; ring
    have hty : t / (1 - t) = y := by
      rw [h1t]; dsimp only [t]; field_simp [h1y.ne']
    obtain ⟨hlen, heval⟩ := evalBern_toBernRayNat h ht1_lt.ne
    have hbne : b ≠ [] := List.ne_nil_of_length_pos (by omega)
    have hpos := bernAutoStrictOK_sound depth b hbne hok t ht0 ht1
    rw [heval, hty] at hpos
    have hM : (0 : ℝ) < (lcmChoose d : ℝ) * (1 - t) ^ d := by
      have h1 : (0 : ℝ) < (lcmChoose d : ℝ) := by exact_mod_cast lcmChoose_pos d
      have h2 : (0 : ℝ) < 1 - t := by linarith
      positivity
    exact pos_of_mul_pos_right hpos hM.le

lemma pScalePow_length (D : Int) (d : ℕ) (p : List Int) :
    (pScalePow D d p).length = d + 1 := by
  simp [pScalePow]

lemma pTrimOK_pScalePow (D : Int) (d : ℕ) (p : List Int) :
    pTrimOK d (pScalePow D d p) = true := by
  unfold pTrimOK
  rw [List.drop_eq_nil_of_le (by rw [pScalePow_length])]
  rfl

lemma evalInt_pScalePow (D : Int) (d : ℕ) (p : List Int) (ht : pTrimOK d p = true)
    (hD : (D : ℝ) ≠ 0) (x : ℝ) :
    evalInt (pScalePow D d p) x = (D : ℝ) ^ d * evalInt p (x / (D : ℝ)) := by
  rw [evalInt_eq_sum, pScalePow_length, evalInt_eq_sum_of_trim ht, Finset.mul_sum]
  refine Finset.sum_congr rfl fun k hk ↦ ?_
  have hkd : k ≤ d := Nat.lt_succ_iff.1 (Finset.mem_range.1 hk)
  have hget : (pScalePow D d p).getD k 0 = Int.mul (p.getD k 0) (D ^ (d - k)) := by
    have hlt : k < (pScalePow D d p).length := by
      rw [pScalePow_length]; exact Finset.mem_range.1 hk
    rw [List.getD_eq_getElem _ _ hlt]
    simp [pScalePow]
  rw [hget]
  change (((p.getD k 0) * D ^ (d - k) : Int) : ℝ) * x ^ k = _
  rw [Int.cast_mul, Int.cast_pow, div_pow]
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

theorem unitSegStrictOK_sound {d depth : ℕ} {p : List Int}
    (hok : unitSegStrictOK d p depth = true) {w : ℝ} (hw0 : 0 ≤ w) (hw1 : w ≤ 1) :
    0 < evalInt p w := by
  simp only [unitSegStrictOK, Bool.and_eq_true] at hok
  have hbne : toBernSeg p d 0 1 ≠ [] := List.ne_nil_of_length_pos (by simp [toBernSeg])
  have hval := bernAutoStrictOK_sound depth _ hbne hok.2 w hw0 hw1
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
  have hbne : toBernRay p d a w ≠ [] := List.ne_nil_of_length_pos (by simp [toBernRay])
  have hval := bernAutoStrictOK_sound depth _ hbne hbern t ht0 ht_lt.le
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
  have hbne : toBernSeg (pScalePow (D : Int) d p) d
      (lo * (D : ℚ)).num ((hi - lo) * (D : ℚ)).num ≠ [] :=
    List.ne_nil_of_length_pos (by simp [toBernSeg])
  have hval := bernAutoStrictOK_sound depth _ hbne hbern t ht0 ht1
  rw [evalBern_toBernSeg (pTrimOK_pScalePow (D : Int) d p) _ _ t] at hval
  have harg : (((lo * (D : ℚ)).num : Int) : ℝ)
      + ((((hi - lo) * (D : ℚ)).num : Int) : ℝ) * t = (D : ℝ) * x := by
    rw [haR, hwR]; simp only [t]; field_simp [(sub_pos.2 hltR).ne']; ring
  rw [harg, evalInt_pScalePow (D : Int) d p htrim (by exact_mod_cast hDpos.ne'),
    Int.cast_natCast, mul_div_cancel_left₀ x hDR.ne'] at hval
  have hM : (0 : ℝ) < (lcmChoose d : ℝ) * (D : ℝ) ^ d :=
    mul_pos (by exact_mod_cast lcmChoose_pos d) (pow_pos hDR d)
  rw [← mul_assoc] at hval
  exact (mul_pos_iff_of_pos_left hM).1 hval

end

end Grothe.Chaos.SOS
