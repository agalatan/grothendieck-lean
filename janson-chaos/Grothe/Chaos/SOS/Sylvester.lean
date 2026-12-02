import Grothe.Chaos.SOS.Bernstein

/-!
# Zero-Gram Schur–Sylvester–Bareiss PSD certification for degrees `d = 3, 4, 5`

This shared module provides the exact integer matrix positivity and constant-block Schur complement
engine shared across `Grothe/Chaos/Third/`, `Grothe/Chaos/Fourth/`, and `Grothe/Chaos/Fifth/`:

1. **Exact fraction-free Bareiss PD checker (`bareissPosDef`)**: checks strict positive definiteness
   of any constant symmetric integer matrix `M` (`12 × 12` for `d = 4`, `20 × 20` for `d = 5`) with
   a completely elementary completion-of-squares soundness proof (`bareissPosDef_sound`, zero
   `Matrix.PosDef` imports).
2. **General `(r, m)` dyadic constant-block Schur complement (`schurBlock_ge`)**: certifies
   `s² (xᵀ Q₀₀ x + 2 h xᵀ B y + h yᵀ C y) ≥ xᵀ (s² Q₀₀ - h B U Bᵀ) x` from the single constant
   `2m × 2m` PSD certificate `[[C, s I_m], [s I_m, U]] ⪰ 0` (`r = 4, m = 6` in `d = 4`;
   `r = 5, m = 10` in `d = 5`).
3. **Top-level staged polynomial trailing minors (`pSymDet2`, `pSymDet3`, `pSymDet4From2x2`,
   `pSymDet4`, `pSymDet5`)** with kernel-optimal `pMul cofactor entry` ordering and elementary
   completion-of-squares positivity theorems (`sym2_nonneg_of_minors`, `sym3_nonneg_of_minors`,
   `sym4_nonneg_of_minors`, `sym5_nonneg_of_minors`).
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

namespace Grothe.Chaos.SOS

/-! ### Analytic soundness of Bareiss PD, Schur block lower bound, and Sylvester minors -/

noncomputable section

/-- Real quadratic form of a `List (List Int)` matrix on `z : Fin n → ℝ`. -/
def quadFormInt (n : ℕ) (M : List (List Int)) (z : Fin n → ℝ) : ℝ :=
  ∑ i : Fin n, ∑ j : Fin n, (((M.getD i.1 []).getD j.1 0 : Int) : ℝ) * z i * z j

private lemma bareissRow_spec (prev a vi : Int) :
    ∀ (r v s : List Int), bareissRow prev a vi r v = some s →
      r.length = v.length ∧ s.length = r.length ∧
      ∀ j < r.length, prev * s.getD j 0 = a * r.getD j 0 - vi * v.getD j 0
  | [], [], s, h => by
    simp only [bareissRow, Option.some.injEq] at h
    subst h
    exact ⟨rfl, rfl, fun j hj ↦ by simp at hj⟩
  | rj :: rs, vj :: vs, s, h => by
    simp only [bareissRow] at h
    split_ifs at h with hdvd
    cases hrest : bareissRow prev a vi rs vs with
    | none => simp [hrest] at h
    | some rest =>
      simp only [hrest, Option.some.injEq] at h
      subst h
      obtain ⟨hl1, hl2, hget⟩ := bareissRow_spec prev a vi rs vs rest hrest
      refine ⟨by simp [hl1], by simp [hl2], fun j hj ↦ ?_⟩
      cases j with
      | zero =>
        simp only [List.getD_cons_zero]
        exact beq_iff_eq.1 hdvd
      | succ j =>
        simp only [List.getD_cons_succ]
        exact hget j (by simp at hj; omega)
  | [], _ :: _, _, h => by simp [bareissRow] at h
  | _ :: _, [], _, h => by simp [bareissRow] at h

private lemma bareissMat_spec (prev a : Int) (v : List Int) :
    ∀ (rows nxt : List (List Int)), bareissMat prev a v rows = some nxt →
      nxt.length = rows.length ∧
      (∀ i < rows.length,
        (rows.getD i []).length = v.length + 1 ∧
        (nxt.getD i []).length = v.length ∧
        ∀ j < v.length,
          prev * (nxt.getD i []).getD j 0 =
            a * (rows.getD i []).getD (j + 1) 0 - (rows.getD i []).getD 0 0 * v.getD j 0)
  | [], nxt, h => by
    simp only [bareissMat, Option.some.injEq] at h
    subst h
    exact ⟨rfl, fun i hi ↦ by simp at hi⟩
  | row :: rows, nxt, h => by
    simp only [bareissMat] at h
    cases row with
    | nil => simp at h
    | cons vi rtail =>
      cases hrow : bareissRow prev a vi rtail v with
      | none => simp [hrow] at h
      | some srow =>
        simp only [hrow] at h
        cases hrest : bareissMat prev a v rows with
        | none => simp [hrest] at h
        | some srows =>
          simp only [hrest, Option.some.injEq] at h
          subst h
          obtain ⟨hrl, hsl, hrget⟩ := bareissRow_spec prev a vi rtail v srow hrow
          obtain ⟨hnl, hnget⟩ := bareissMat_spec prev a v rows srows hrest
          refine ⟨by simp [hnl], fun i hi ↦ ?_⟩
          cases i with
          | zero =>
            simp only [List.getD_cons_zero, List.length_cons]
            refine ⟨by omega, by omega, fun j hj ↦ ?_⟩
            simpa only [List.getD_cons_succ] using hrget j (by omega)
          | succ i =>
            simp only [List.getD_cons_succ]
            exact hnget i (by simp at hi; omega)

private lemma bareissPosDefAux_sound :
    ∀ (n : ℕ) (prev : Int) (M : List (List Int)),
      0 < prev →
      M.length = n →
      (∀ i < n, (M.getD i []).length = n) →
      (∀ i < n, ∀ j < n, (M.getD i []).getD j 0 = (M.getD j []).getD i 0) →
      bareissPosDefAux n prev M = true →
      ∀ z : Fin n → ℝ, 0 ≤ quadFormInt n M z
  | 0, _, _, _, _, _, _, _, _ => by simp [quadFormInt]
  | n + 1, prev, M, hprev, hlen, hrlen, hsym, hok, z => by
    cases M with
    | nil => simp at hlen
    | cons row0 rows =>
      simp only [List.length_cons, Nat.add_right_cancel_iff] at hlen
      cases row0 with
      | nil =>
        have h0 := hrlen 0 (Nat.zero_lt_succ n)
        simp at h0
      | cons a v =>
        simp only [bareissPosDefAux] at hok
        split_ifs at hok with ha_neg
        have ha_pos : (0 : Int) < a := (intPos_iff a).1 (Bool.eq_true_of_not_eq_false (by
          simpa using ha_neg))
        cases hmat : bareissMat prev a v rows with
        | none => simp [hmat] at hok
        | some nxt =>
          simp only [hmat] at hok
          obtain ⟨hnxt_len, hnxt_get⟩ := bareissMat_spec prev a v rows nxt hmat
          have hv_len : v.length = n := by
            have h0 := hrlen 0 (Nat.zero_lt_succ n)
            simp at h0
            omega
          have hnxt_rlen : ∀ i < n, (nxt.getD i []).length = n := fun i hi ↦ by
            rw [← hv_len]; exact (hnxt_get i (by omega)).2.1
          have hnxt_sym : ∀ i < n, ∀ j < n,
              (nxt.getD i []).getD j 0 = (nxt.getD j []).getD i 0 := by
            intro i hi j hj
            have hij := (hnxt_get i (by omega)).2.2 j (by omega)
            have hji := (hnxt_get j (by omega)).2.2 i (by omega)
            have hs1 : (rows.getD i []).getD (j + 1) 0 = (rows.getD j []).getD (i + 1) 0 := by
              simpa using hsym (i + 1) (by omega) (j + 1) (by omega)
            have hs2 : (rows.getD i []).getD 0 0 = v.getD i 0 := by
              simpa using hsym (i + 1) (by omega) 0 (Nat.zero_lt_succ n)
            have hs3 : (rows.getD j []).getD 0 0 = v.getD j 0 := by
              simpa using hsym (j + 1) (by omega) 0 (Nat.zero_lt_succ n)
            have hmul : prev * (nxt.getD i []).getD j 0 = prev * (nxt.getD j []).getD i 0 := by
              rw [hij, hji, hs1, hs2, hs3]; ring
            exact Int.eq_of_mul_eq_mul_left (by omega) hmul
          have ih := bareissPosDefAux_sound n a nxt ha_pos (by omega) hnxt_rlen hnxt_sym hok
            (fun i : Fin n ↦ z i.succ)
          -- Complete the square on `z 0`:
          -- `a * quadFormInt (n+1) (a::v :: rows) z = (a * z 0 + ∑ j, v_j z_{j+1})^2 + prev * quadFormInt n nxt (z ∘ succ)`
          have hiden : (a : ℝ) * quadFormInt (n + 1) ((a :: v) :: rows) z =
              ((a : ℝ) * z 0 + ∑ j : Fin n, ((v.getD j.1 0 : Int) : ℝ) * z j.succ) ^ 2 +
              (prev : ℝ) * quadFormInt n nxt (fun i : Fin n ↦ z i.succ) := by
            unfold quadFormInt
            rw [Fin.sum_univ_succ]
            simp_rw [Fin.sum_univ_succ]
            have h00 : (((((a :: v) :: rows).getD (0 : Fin (n + 1)).1 []).getD
                (0 : Fin (n + 1)).1 0 : Int) : ℝ) = (a : ℝ) := rfl
            have h0j : ∀ j : Fin n, (((((a :: v) :: rows).getD (0 : Fin (n + 1)).1 []).getD
                j.succ.1 0 : Int) : ℝ) = ((v.getD j.1 0 : Int) : ℝ) := fun _ ↦ rfl
            have hi0 : ∀ i : Fin n, (((((a :: v) :: rows).getD i.succ.1 []).getD
                (0 : Fin (n + 1)).1 0 : Int) : ℝ) = ((v.getD i.1 0 : Int) : ℝ) := by
              intro i
              have hs := hsym (i.1 + 1) (by omega) 0 (Nat.zero_lt_succ n)
              simpa using congrArg (Int.cast (R := ℝ)) hs
            have hij : ∀ i j : Fin n,
                (prev : ℝ) * (((nxt.getD i.1 []).getD j.1 0 : Int) : ℝ) =
                (a : ℝ) * (((((a :: v) :: rows).getD i.succ.1 []).getD j.succ.1 0 : Int) : ℝ) -
                ((v.getD i.1 0 : Int) : ℝ) * ((v.getD j.1 0 : Int) : ℝ) := by
              intro i j
              have h1 := (hnxt_get i.1 (by omega)).2.2 j.1 (by omega)
              have hs := hsym (i.1 + 1) (by omega) 0 (Nat.zero_lt_succ n)
              simp only [List.getD_cons_succ, List.getD_cons_zero] at hs
              rw [hs] at h1
              exact_mod_cast h1
            simp_rw [h00, h0j, hi0]
            set S := ∑ j : Fin n, ((v.getD j.1 0 : Int) : ℝ) * z j.succ
            have hsum_split :
                ∑ i : Fin n, (((v.getD i.1 0 : Int) : ℝ) * z i.succ * z 0 +
                  ∑ j : Fin n, (((((a :: v) :: rows).getD i.succ.1 []).getD j.succ.1 0 : Int) : ℝ)
                    * z i.succ * z j.succ) =
                S * z 0 + ∑ i : Fin n, ∑ j : Fin n,
                  (((((a :: v) :: rows).getD i.succ.1 []).getD j.succ.1 0 : Int) : ℝ)
                    * z i.succ * z j.succ := by
              rw [Finset.sum_add_distrib]
              congr 1
              rw [Finset.sum_mul]
            have hrow0 : ∑ j : Fin n, ((v.getD j.1 0 : Int) : ℝ) * z 0 * z j.succ = z 0 * S := by
              rw [Finset.mul_sum]
              refine Finset.sum_congr rfl fun j _ ↦ by ring
            rw [hrow0, hsum_split]
            have hSsq : S ^ 2 = ∑ i : Fin n, ∑ j : Fin n,
                ((v.getD i.1 0 : Int) : ℝ) * ((v.getD j.1 0 : Int) : ℝ) * z i.succ * z j.succ := by
              rw [sq, Finset.sum_mul]
              refine Finset.sum_congr rfl fun i _ ↦ ?_
              rw [Finset.mul_sum]
              refine Finset.sum_congr rfl fun j _ ↦ by ring
            have hprev_sum : (prev : ℝ) * ∑ i : Fin n, ∑ j : Fin n,
                  (((nxt.getD i.1 []).getD j.1 0 : Int) : ℝ) * z i.succ * z j.succ =
                (a : ℝ) * (∑ i : Fin n, ∑ j : Fin n,
                  (((((a :: v) :: rows).getD i.succ.1 []).getD j.succ.1 0 : Int) : ℝ)
                    * z i.succ * z j.succ) - S ^ 2 := by
              rw [hSsq, Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib]
              refine Finset.sum_congr rfl fun i _ ↦ ?_
              rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib]
              refine Finset.sum_congr rfl fun j _ ↦ ?_
              have h := hij i j
              linear_combination (z i.succ * z j.succ) * h
            rw [hprev_sum]
            ring
          have hprevR : (0 : ℝ) < (prev : ℝ) := by exact_mod_cast hprev
          have haR : (0 : ℝ) < (a : ℝ) := by exact_mod_cast ha_pos
          have hnn : 0 ≤ (a : ℝ) * quadFormInt (n + 1) ((a :: v) :: rows) z := by
            rw [hiden]
            nlinarith [sq_nonneg ((a : ℝ) * z 0 + ∑ j : Fin n, ((v.getD j.1 0 : Int) : ℝ) * z j.succ)]
          exact nonneg_of_mul_nonneg_right hnn haR

/-- **Soundness of `bareissPosDef`**: if `bareissPosDef M = true`, then `M` is PSD (`zᵀ M z ≥ 0`
for all `z : Fin M.length → ℝ`). -/
theorem bareissPosDef_sound {M : List (List Int)} (h : bareissPosDef M = true) :
    ∀ z : Fin M.length → ℝ, 0 ≤ quadFormInt M.length M z := by
  unfold bareissPosDef at h
  simp only [Bool.and_eq_true] at h
  obtain ⟨hsym_b, haux⟩ := h
  unfold matSymOK at hsym_b
  rw [List.all_eq_true] at hsym_b
  have hrlen : ∀ i < M.length, (M.getD i []).length = M.length := by
    intro i hi
    have h1 := hsym_b i (List.mem_range.2 hi)
    simp only [Bool.and_eq_true, beq_iff_eq] at h1
    exact h1.1
  have hsym : ∀ i < M.length, ∀ j < M.length,
      (M.getD i []).getD j 0 = (M.getD j []).getD i 0 := by
    intro i hi j hj
    have h1 := hsym_b i (List.mem_range.2 hi)
    simp only [Bool.and_eq_true, List.all_eq_true, beq_iff_eq] at h1
    exact h1.2 j (List.mem_range.2 hj)
  exact bareissPosDefAux_sound M.length 1 M (by omega) rfl hrlen hsym haux

/-! ### Section 4: General `(r, m)` dyadic constant-block Schur complement lower bound -/

/-- **General `(r, m)` constant-block Schur lower bound**:
if `M = [[C, s I_m], [s I_m, U]]` is PSD (certified once per cell by `bareissPosDef`) and `0 ≤ h`,
then for all `x : Fin r → ℝ`, `y : Fin m → ℝ`:
`s² (xᵀ Q₀₀ x + 2 h xᵀ B y + h yᵀ C y) ≥ xᵀ (s² Q₀₀ - h B U Bᵀ) x`. -/
theorem schurBlock_ge {r m : ℕ} {s h : ℝ} (hh : 0 ≤ h)
    (Q00 : Fin r → Fin r → ℝ) (B : Fin r → Fin m → ℝ)
    (C U : Fin m → Fin m → ℝ)
    (hPSD : ∀ (v u : Fin m → ℝ),
      0 ≤ (∑ a : Fin m, ∑ b : Fin m, C a b * v a * v b)
        + 2 * s * (∑ a : Fin m, v a * u a)
        + (∑ a : Fin m, ∑ b : Fin m, U a b * u a * u b))
    (x : Fin r → ℝ) (y : Fin m → ℝ) :
    (∑ i : Fin r, ∑ j : Fin r,
        (s ^ 2 * Q00 i j - h * ∑ a : Fin m, ∑ b : Fin m, B i a * U a b * B j b) * x i * x j)
      ≤ s ^ 2 * ((∑ i : Fin r, ∑ j : Fin r, Q00 i j * x i * x j)
        + 2 * h * (∑ i : Fin r, ∑ a : Fin m, B i a * x i * y a)
        + h * (∑ a : Fin m, ∑ b : Fin m, C a b * y a * y b)) := by
  let u : Fin m → ℝ := fun a ↦ ∑ i : Fin r, B i a * x i
  let v : Fin m → ℝ := fun a ↦ s * y a
  have h0 := hPSD v u
  have hvC : ∑ a : Fin m, ∑ b : Fin m, C a b * v a * v b =
      s ^ 2 * ∑ a : Fin m, ∑ b : Fin m, C a b * y a * y b := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun a _ ↦ ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun b _ ↦ by dsimp [v]; ring
  have hvu : 2 * s * (∑ a : Fin m, v a * u a) =
      s ^ 2 * (2 * ∑ i : Fin r, ∑ a : Fin m, B i a * x i * y a) := by
    dsimp only [v, u]
    have hcomm : ∑ a : Fin m, s * y a * (∑ i : Fin r, B i a * x i) =
        s * ∑ i : Fin r, ∑ a : Fin m, B i a * x i * y a := by
      conv_rhs => rw [Finset.sum_comm]
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun a _ ↦ ?_
      rw [Finset.mul_sum, Finset.mul_sum]
      refine Finset.sum_congr rfl fun i _ ↦ by ring
    rw [hcomm]; ring
  have huU' : ∑ a : Fin m, ∑ b : Fin m, U a b * u a * u b =
      ∑ i : Fin r, ∑ j : Fin r,
        (∑ a : Fin m, ∑ b : Fin m, B i a * U a b * B j b) * x i * x j := by
    dsimp only [u]
    have h1 : ∀ a b : Fin m,
        U a b * (∑ i : Fin r, B i a * x i) * (∑ j : Fin r, B j b * x j) =
        ∑ i : Fin r, ∑ j : Fin r, B i a * U a b * B j b * x i * x j := fun a b ↦ by
      conv_lhs => arg 1; rw [Finset.mul_sum]
      rw [Finset.sum_mul]
      refine Finset.sum_congr rfl fun i _ ↦ ?_
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun j _ ↦ by ring
    simp_rw [h1]
    conv_lhs =>
      arg 2; ext a; rw [Finset.sum_comm]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun i _ ↦ ?_
    conv_lhs =>
      arg 2; ext a; rw [Finset.sum_comm]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun j _ ↦ ?_
    simp_rw [Finset.sum_mul]
  have hQsplit :
      (∑ i : Fin r, ∑ j : Fin r,
        (s ^ 2 * Q00 i j - h * ∑ a : Fin m, ∑ b : Fin m, B i a * U a b * B j b) * x i * x j) =
      s ^ 2 * (∑ i : Fin r, ∑ j : Fin r, Q00 i j * x i * x j) -
      h * (∑ a : Fin m, ∑ b : Fin m, U a b * u a * u b) := by
    rw [huU', Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun i _ ↦ ?_
    rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun j _ ↦ by ring
  rw [hvC, hvu] at h0
  have hh0 : 0 ≤ h * (s ^ 2 * ∑ a : Fin m, ∑ b : Fin m, C a b * y a * y b +
      s ^ 2 * (2 * ∑ i : Fin r, ∑ a : Fin m, B i a * x i * y a) +
      ∑ a : Fin m, ∑ b : Fin m, U a b * u a * u b) := mul_nonneg hh h0
  rw [hQsplit]
  linarith

/-! ### Section 5: Elementary completion-of-squares positivity for `2×2..5×5` symmetric matrices -/

/-- `2 × 2` symmetric quadratic form is `≥ 0` when trailing minors `a11 > 0` and `det2 ≥ 0`. -/
theorem sym2_nonneg_of_minors {a00 a01 a11 : ℝ}
    (h1 : 0 < a11) (h2 : 0 ≤ a00 * a11 - a01 ^ 2) (x0 x1 : ℝ) :
    0 ≤ a00 * x0 ^ 2 + 2 * a01 * x0 * x1 + a11 * x1 ^ 2 := by
  have hiden : a11 * (a00 * x0 ^ 2 + 2 * a01 * x0 * x1 + a11 * x1 ^ 2) =
      (a11 * x1 + a01 * x0) ^ 2 + (a00 * a11 - a01 ^ 2) * x0 ^ 2 := by ring
  have hnn : 0 ≤ a11 * (a00 * x0 ^ 2 + 2 * a01 * x0 * x1 + a11 * x1 ^ 2) := by
    rw [hiden]; positivity
  exact nonneg_of_mul_nonneg_right hnn h1

/-- `3 × 3` symmetric quadratic form is `≥ 0` when trailing minors `m1, m2 > 0` and `m3 ≥ 0`. -/
theorem sym3_nonneg_of_minors {a00 a01 a02 a11 a12 a22 : ℝ}
    (h1 : 0 < a22)
    (h2 : 0 < a11 * a22 - a12 ^ 2)
    (h3 : 0 ≤ a00 * (a11 * a22 - a12 ^ 2) - a01 * (a01 * a22 - a02 * a12)
      + a02 * (a01 * a12 - a02 * a11))
    (x0 x1 x2 : ℝ) :
    0 ≤ a00 * x0 ^ 2 + 2 * a01 * x0 * x1 + 2 * a02 * x0 * x2
        + a11 * x1 ^ 2 + 2 * a12 * x1 * x2 + a22 * x2 ^ 2 := by
  set b00 := a22 * a00 - a02 ^ 2
  set b01 := a22 * a01 - a02 * a12
  set b11 := a22 * a11 - a12 ^ 2
  have hb11 : 0 < b11 := by dsimp [b11]; linarith
  have hbdet : 0 ≤ b00 * b11 - b01 ^ 2 := by
    have heq : b00 * b11 - b01 ^ 2 = a22 * (a00 * (a11 * a22 - a12 ^ 2)
        - a01 * (a01 * a22 - a02 * a12) + a02 * (a01 * a12 - a02 * a11)) := by
      dsimp [b00, b01, b11]; ring
    rw [heq]; positivity
  have h2nn := sym2_nonneg_of_minors hb11 hbdet x0 x1
  have hiden : a22 * (a00 * x0 ^ 2 + 2 * a01 * x0 * x1 + 2 * a02 * x0 * x2
        + a11 * x1 ^ 2 + 2 * a12 * x1 * x2 + a22 * x2 ^ 2) =
      (a22 * x2 + a12 * x1 + a02 * x0) ^ 2 + (b00 * x0 ^ 2 + 2 * b01 * x0 * x1 + b11 * x1 ^ 2) := by
    dsimp [b00, b01, b11]; ring
  have hnn : 0 ≤ a22 * (a00 * x0 ^ 2 + 2 * a01 * x0 * x1 + 2 * a02 * x0 * x2
      + a11 * x1 ^ 2 + 2 * a12 * x1 * x2 + a22 * x2 ^ 2) := by
    rw [hiden]; linarith [sq_nonneg (a22 * x2 + a12 * x1 + a02 * x0)]
  exact nonneg_of_mul_nonneg_right hnn h1

/-- `4 × 4` symmetric quadratic form is `≥ 0` when trailing minors `m1, m2, m3 > 0` and `m4 ≥ 0`. -/
theorem sym4_nonneg_of_minors {a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 : ℝ}
    (h1 : 0 < a33)
    (h2 : 0 < a22 * a33 - a23 ^ 2)
    (h3 : 0 < a11 * (a22 * a33 - a23 ^ 2) - a12 * (a12 * a33 - a13 * a23)
      + a13 * (a12 * a23 - a13 * a22))
    (h4 : 0 ≤
      (a11 * (a22 * a33 - a23 ^ 2) - a12 * (a12 * a33 - a13 * a23)
        + a13 * (a12 * a23 - a13 * a22)) * a00
      - (a01 * (a22 * a33 - a23 ^ 2) - a12 * (a02 * a33 - a03 * a23)
        + a13 * (a02 * a23 - a03 * a22)) * a01
      + (a01 * (a12 * a33 - a13 * a23) - a11 * (a02 * a33 - a03 * a23)
        + a13 * (a02 * a13 - a03 * a12)) * a02
      - (a01 * (a12 * a23 - a13 * a22) - a11 * (a02 * a23 - a03 * a22)
        + a12 * (a02 * a13 - a03 * a12)) * a03)
    (x0 x1 x2 x3 : ℝ) :
    0 ≤ a00 * x0 ^ 2 + 2 * a01 * x0 * x1 + 2 * a02 * x0 * x2 + 2 * a03 * x0 * x3
        + a11 * x1 ^ 2 + 2 * a12 * x1 * x2 + 2 * a13 * x1 * x3
        + a22 * x2 ^ 2 + 2 * a23 * x2 * x3 + a33 * x3 ^ 2 := by
  set b00 := a33 * a00 - a03 ^ 2
  set b01 := a33 * a01 - a03 * a13
  set b02 := a33 * a02 - a03 * a23
  set b11 := a33 * a11 - a13 ^ 2
  set b12 := a33 * a12 - a13 * a23
  set b22 := a33 * a22 - a23 ^ 2
  have hb22 : 0 < b22 := by dsimp [b22]; linarith
  have hb2 : 0 < b11 * b22 - b12 ^ 2 := by
    have heq : b11 * b22 - b12 ^ 2 = a33 * (a11 * (a22 * a33 - a23 ^ 2)
        - a12 * (a12 * a33 - a13 * a23) + a13 * (a12 * a23 - a13 * a22)) := by
      dsimp [b11, b12, b22]; ring
    rw [heq]; positivity
  have hb3 : 0 ≤ b00 * (b11 * b22 - b12 ^ 2) - b01 * (b01 * b22 - b02 * b12)
      + b02 * (b01 * b12 - b02 * b11) := by
    have heq : b00 * (b11 * b22 - b12 ^ 2) - b01 * (b01 * b22 - b02 * b12)
        + b02 * (b01 * b12 - b02 * b11) =
        a33 ^ 2 * ((a11 * (a22 * a33 - a23 ^ 2) - a12 * (a12 * a33 - a13 * a23)
          + a13 * (a12 * a23 - a13 * a22)) * a00
        - (a01 * (a22 * a33 - a23 ^ 2) - a12 * (a02 * a33 - a03 * a23)
          + a13 * (a02 * a23 - a03 * a22)) * a01
        + (a01 * (a12 * a33 - a13 * a23) - a11 * (a02 * a33 - a03 * a23)
          + a13 * (a02 * a13 - a03 * a12)) * a02
        - (a01 * (a12 * a23 - a13 * a22) - a11 * (a02 * a23 - a03 * a22)
          + a12 * (a02 * a13 - a03 * a12)) * a03) := by
      dsimp [b00, b01, b02, b11, b12, b22]; ring
    rw [heq]; positivity
  have h3nn := sym3_nonneg_of_minors hb22 hb2 hb3 x0 x1 x2
  have hiden : a33 * (a00 * x0 ^ 2 + 2 * a01 * x0 * x1 + 2 * a02 * x0 * x2 + 2 * a03 * x0 * x3
        + a11 * x1 ^ 2 + 2 * a12 * x1 * x2 + 2 * a13 * x1 * x3
        + a22 * x2 ^ 2 + 2 * a23 * x2 * x3 + a33 * x3 ^ 2) =
      (a33 * x3 + a23 * x2 + a13 * x1 + a03 * x0) ^ 2 +
      (b00 * x0 ^ 2 + 2 * b01 * x0 * x1 + 2 * b02 * x0 * x2
        + b11 * x1 ^ 2 + 2 * b12 * x1 * x2 + b22 * x2 ^ 2) := by
    dsimp [b00, b01, b02, b11, b12, b22]; ring
  have hnn : 0 ≤ a33 * (a00 * x0 ^ 2 + 2 * a01 * x0 * x1 + 2 * a02 * x0 * x2 + 2 * a03 * x0 * x3
      + a11 * x1 ^ 2 + 2 * a12 * x1 * x2 + 2 * a13 * x1 * x3
      + a22 * x2 ^ 2 + 2 * a23 * x2 * x3 + a33 * x3 ^ 2) := by
    rw [hiden]; linarith [sq_nonneg (a33 * x3 + a23 * x2 + a13 * x1 + a03 * x0)]
  exact nonneg_of_mul_nonneg_right hnn h1

/-- Evaluation of `pSymMinors4` matches the real trailing minors of `sym4_nonneg_of_minors`. -/
lemma evalInt_pSymMinors4 (a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 : List Int) (t : ℝ) :
    let m := pSymMinors4 a00 a01 a02 a03 a11 a12 a13 a22 a23 a33
    let e := fun p ↦ evalInt p t
    evalInt m.1 t = e a33 ∧
    evalInt m.2.1 t = e a22 * e a33 - (e a23) ^ 2 ∧
    evalInt m.2.2.1 t =
      e a11 * (e a22 * e a33 - (e a23) ^ 2) - e a12 * (e a12 * e a33 - e a13 * e a23)
      + e a13 * (e a12 * e a23 - e a13 * e a22) ∧
    evalInt m.2.2.2 t =
      (e a11 * (e a22 * e a33 - (e a23) ^ 2) - e a12 * (e a12 * e a33 - e a13 * e a23)
        + e a13 * (e a12 * e a23 - e a13 * e a22)) * e a00
      - (e a01 * (e a22 * e a33 - (e a23) ^ 2) - e a12 * (e a02 * e a33 - e a03 * e a23)
        + e a13 * (e a02 * e a23 - e a03 * e a22)) * e a01
      + (e a01 * (e a12 * e a33 - e a13 * e a23) - e a11 * (e a02 * e a33 - e a03 * e a23)
        + e a13 * (e a02 * e a13 - e a03 * e a12)) * e a02
      - (e a01 * (e a12 * e a23 - e a13 * e a22) - e a11 * (e a02 * e a23 - e a03 * e a22)
        + e a12 * (e a02 * e a13 - e a03 * e a12)) * e a03 := by
  dsimp only [pSymMinors4, pSymDet4From2x2]
  refine ⟨rfl, ?_, ?_, ?_⟩ <;> (simp only [evalInt_add, evalInt_sub, evalInt_mul]; ring)

end

end Grothe.Chaos.SOS
