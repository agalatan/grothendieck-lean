import Grothe.Chaos.Fourth.WickSix

/-!
# Fourth-cumulant decomposition, skewness–kurtosis, contraction polytope, and gradient cones

This standalone module proves the algebraic and Gaussian moment identities and inequalities for a
real fourth Wiener chaos polynomial `Chaos4 F`:
1. **Fourth cumulant & skewness–kurtosis**:
   * `Chaos4.fourth_cumulant_decomp`:
     `E (F ^ 4) - 3 * (E (F ^ 2)) ^ 2 = 36 * E ((J2 E F) ^ 2) + 54 * E ((J4c E F) ^ 2)
       + 12 * E ((J6 E F) ^ 2)`,
   * `Chaos4.third_moment_eq_six_J4c`: `E (F ^ 3) = 6 * E (F * J4c E F)`,
   * `Chaos4.skewness_sq_le` and `Chaos4.skewness_sq_lt` on `gaussE d`.
2. **Contraction polytope bounds** (finite-sum Cauchy–Schwarz and `dw_mul`, zero spectral theory):
   * `Chaos4.J2_sq_le`: `E ((J2 E F) ^ 2) ≤ 2 * (E (F ^ 2)) ^ 2`,
   * `Chaos4.J2_sq_ge_card`: `2 * (E (F ^ 2)) ^ 2 ≤ (Fintype.card ι : ℝ) * E ((J2 E F) ^ 2)`,
   * `Chaos4.J4c_chaos4` and `Chaos4.J4c_sq_le`: `E ((J4c E F) ^ 2) ≤ 6 * (E (F ^ 2)) ^ 2`,
   * `Chaos4.J6_sq_le`: `E ((J6 E F) ^ 2) ≤ 10 * E ((J2 E F) ^ 2)`,
   * `Chaos4.fourth_cumulant_le_636`: `E (F ^ 4) - 3 * (E (F ^ 2)) ^ 2 ≤ 636 * (E (F ^ 2)) ^ 2`.
3. **Tower moments (`Mu`, `Mw`, `ru2`, `ru3`, `u_2^4`, `u_3^4`, `u_3^3`) and gradient cones**
   for `Grothe/Chaos/Fourth/SOSSound.lean`.
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open MeasureTheory MvPolynomial

namespace Grothe.Chaos.Fourth

noncomputable section

/-! ### Section 1: Orthogonality, fourth cumulant decomposition, and third moment -/

private lemma ouL_eig_ofNat {ι : Type*} [Fintype ι] (P : MvPolynomial ι ℝ) (n : ℕ)
    (h : ouL P = -((n : MvPolynomial ι ℝ) * P)) :
    ouL P = -(C (n : ℝ) * P) := by
  simpa only [map_natCast] using h

lemma tau3_decomp {ι : Type*} [Fintype ι] (E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ)
    (F : MvPolynomial ι ℝ) : tau3 F = C (E (F * F)) + J2 E F := by
  unfold J2; ring

lemma tau2_decomp {ι : Type*} [Fintype ι] (E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ)
    (F : MvPolynomial ι ℝ) : tau2 F = C (E (F * F)) + 2 * J2 E F + J4c E F := by
  unfold J2 J4c; ring

lemma tau1_decomp {ι : Type*} [Fintype ι] (E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ)
    (F : MvPolynomial ι ℝ) : tau1 F = C (E (F * F)) + 3 * J2 E F + 3 * J4c E F + J6 E F := by
  unfold J2 J4c J6; ring

lemma sq_decomp {ι : Type*} [Fintype ι] (E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ)
    (F : MvPolynomial ι ℝ) :
    F * F = C (E (F * F)) + 4 * J2 E F + 6 * J4c E F + 4 * J6 E F + R8 E F := by
  unfold R8; ring

section cumulant

variable {ι : Type*} [Fintype ι] [DecidableEq ι] {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ}
  (hE : IsGaussianExpectation E) {F : MvPolynomial ι ℝ} (hF : Chaos4 F)
include hE hF

omit [DecidableEq ι] in
lemma Chaos4.gE_self : E F = 0 :=
  gE_eq_zero_of_ouL hE (ouL_eig_ofNat F 4 hF.eig) (by norm_num)

lemma Chaos4.gE_J2 : E (J2 E F) = 0 :=
  gE_eq_zero_of_ouL hE (ouL_eig_ofNat _ 2 (hF.ouL_J2 hE)) (by norm_num)

lemma Chaos4.gE_J4c : E (J4c E F) = 0 :=
  gE_eq_zero_of_ouL hE (ouL_eig_ofNat _ 4 (hF.ouL_J4c hE)) (by norm_num)

lemma Chaos4.gE_J6 : E (J6 E F) = 0 :=
  gE_eq_zero_of_ouL hE (ouL_eig_ofNat _ 6 (hF.ouL_J6 hE)) (by norm_num)

lemma Chaos4.gE_R8 : E (R8 E F) = 0 :=
  gE_eq_zero_of_ouL hE (ouL_eig_ofNat _ 8 (hF.ouL_R8 hE)) (by norm_num)

lemma Chaos4.orthog_J2_J4c : E (J2 E F * J4c E F) = 0 :=
  gE_orthog_of_ouL hE (ouL_eig_ofNat _ 2 (hF.ouL_J2 hE))
    (ouL_eig_ofNat _ 4 (hF.ouL_J4c hE)) (by norm_num)

lemma Chaos4.orthog_J2_J6 : E (J2 E F * J6 E F) = 0 :=
  gE_orthog_of_ouL hE (ouL_eig_ofNat _ 2 (hF.ouL_J2 hE))
    (ouL_eig_ofNat _ 6 (hF.ouL_J6 hE)) (by norm_num)

lemma Chaos4.orthog_J2_R8 : E (J2 E F * R8 E F) = 0 :=
  gE_orthog_of_ouL hE (ouL_eig_ofNat _ 2 (hF.ouL_J2 hE))
    (ouL_eig_ofNat _ 8 (hF.ouL_R8 hE)) (by norm_num)

lemma Chaos4.orthog_J4c_J6 : E (J4c E F * J6 E F) = 0 :=
  gE_orthog_of_ouL hE (ouL_eig_ofNat _ 4 (hF.ouL_J4c hE))
    (ouL_eig_ofNat _ 6 (hF.ouL_J6 hE)) (by norm_num)

lemma Chaos4.orthog_J4c_R8 : E (J4c E F * R8 E F) = 0 :=
  gE_orthog_of_ouL hE (ouL_eig_ofNat _ 4 (hF.ouL_J4c hE))
    (ouL_eig_ofNat _ 8 (hF.ouL_R8 hE)) (by norm_num)

lemma Chaos4.orthog_J6_R8 : E (J6 E F * R8 E F) = 0 :=
  gE_orthog_of_ouL hE (ouL_eig_ofNat _ 6 (hF.ouL_J6 hE))
    (ouL_eig_ofNat _ 8 (hF.ouL_R8 hE)) (by norm_num)

lemma Chaos4.orthog_F_J2 : E (F * J2 E F) = 0 :=
  gE_orthog_of_ouL hE (ouL_eig_ofNat _ 4 hF.eig)
    (ouL_eig_ofNat _ 2 (hF.ouL_J2 hE)) (by norm_num)

lemma Chaos4.orthog_F_J6 : E (F * J6 E F) = 0 :=
  gE_orthog_of_ouL hE (ouL_eig_ofNat _ 4 hF.eig)
    (ouL_eig_ofNat _ 6 (hF.ouL_J6 hE)) (by norm_num)

lemma Chaos4.orthog_F_R8 : E (F * R8 E F) = 0 :=
  gE_orthog_of_ouL hE (ouL_eig_ofNat _ 4 hF.eig)
    (ouL_eig_ofNat _ 8 (hF.ouL_R8 hE)) (by norm_num)

omit [DecidableEq ι] in
/-- Gaussian IBP identity `E[F^4] = 3 E[F^2 · τ₁(F)]` on `Chaos4`. -/
theorem Chaos4.fourth_moment_eq_three_tau1 :
    E (F ^ 4) = 3 * E (F * F * tau1 F) := by
  have hibp := gE_mul_ouL hE (F * F * F) F
  have hlhs : F * F * F * ouL F = -(C 4 * F ^ 4) := by
    rw [hF.eig, show (4 : MvPolynomial ι ℝ) = C 4 from map_ofNat C 4]; ring
  have hgam : gam (F * F * F) F = C 12 * (F * F * tau1 F) := by
    unfold tau1 gam
    have hc : C 12 * (F * F * (C (1 / 4 : ℝ) * ∑ i : ι, pderiv i F * pderiv i F))
        = (C 12 * C (1 / 4 : ℝ)) * (F * F * ∑ i : ι, pderiv i F * pderiv i F) := by ring
    rw [hc, ← C_mul, show (12 : ℝ) * (1 / 4 : ℝ) = 3 by norm_num, mul_left_comm, Finset.mul_sum,
      Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ ↦ ?_
    rw [pderiv_mul, pderiv_mul]
    simp only [map_ofNat]
    ring
  rw [hlhs, hgam, map_neg, C_mul_apply, C_mul_apply] at hibp
  linarith

/-- **Exact fourth-cumulant chaos decomposition**:
`E (F ^ 4) - 3 * (E (F ^ 2)) ^ 2 = 36 * E (J2 ^ 2) + 54 * E (J4c ^ 2) + 12 * E (J6 ^ 2)`. -/
theorem Chaos4.fourth_cumulant_decomp :
    E (F ^ 4) - 3 * (E (F ^ 2)) ^ 2
      = 36 * E ((J2 E F) ^ 2) + 54 * E ((J4c E F) ^ 2) + 12 * E ((J6 E F) ^ 2) := by
  set S : ℝ := E (F * F)
  have hS : E (F ^ 2) = S := by rw [sq]
  rw [hS, hF.fourth_moment_eq_three_tau1 hE]
  have hexp : F * F * tau1 F
      = C (S ^ 2) + C (7 * S) * J2 E F + C (9 * S) * J4c E F + C (5 * S) * J6 E F
        + C S * R8 E F + C 12 * (J2 E F) ^ 2 + C 18 * (J4c E F) ^ 2 + C 4 * (J6 E F) ^ 2
        + C 30 * (J2 E F * J4c E F) + C 16 * (J2 E F * J6 E F) + C 3 * (J2 E F * R8 E F)
        + C 18 * (J4c E F * J6 E F) + C 3 * (J4c E F * R8 E F) + (J6 E F * R8 E F) := by
    conv_lhs => rw [sq_decomp E F, tau1_decomp E F]
    simp only [map_pow, map_mul, map_ofNat]
    ring
  rw [hexp]
  simp only [map_add, C_mul_apply, gE_C hE, hF.gE_J2 hE, hF.gE_J4c hE, hF.gE_J6 hE, hF.gE_R8 hE,
    hF.orthog_J2_J4c hE, hF.orthog_J2_J6 hE, hF.orthog_J2_R8 hE, hF.orthog_J4c_J6 hE,
    hF.orthog_J4c_R8 hE, hF.orthog_J6_R8 hE]
  ring

/-- **Exact third-moment identity**: `E (F ^ 3) = 6 * E (F * J4c E F)`. -/
theorem Chaos4.third_moment_eq_six_J4c :
    E (F ^ 3) = 6 * E (F * J4c E F) := by
  have hexp : F ^ 3
      = C (E (F * F)) * F + C 4 * (F * J2 E F) + C 6 * (F * J4c E F)
        + C 4 * (F * J6 E F) + (F * R8 E F) := by
    calc F ^ 3 = F * (F * F) := by ring
      _ = _ := by
        conv_lhs => arg 2; rw [sq_decomp E F]
        simp only [map_ofNat]
        ring
  rw [hexp]
  simp only [map_add, C_mul_apply, hF.gE_self hE, hF.orthog_F_J2 hE, hF.orthog_F_J6 hE,
    hF.orthog_F_R8 hE]
  ring

end cumulant

/-! ### Section 2: Sharp contraction inequalities (`a₁ ≤ 32`, `a₂ ≤ 216`, `a₃ ≤ 10 a₁`) -/

section contractions

/-- Iterated Leibniz splits of a derivative word `w` into `(u, v)`. -/
def splits {ι : Type*} : List ι → List (List ι × List ι)
  | [] => [([], [])]
  | j :: w => (splits w).flatMap fun p ↦ [(j :: p.1, p.2), (p.1, j :: p.2)]

private lemma list_sum_flatMap {α β : Type*} [AddCommMonoid β] (f : α → List β) :
    ∀ l : List α, (l.flatMap f).sum = (l.map fun x ↦ (f x).sum).sum
  | [] => rfl
  | x :: l => by simp [List.sum_append, list_sum_flatMap f l]

lemma dw_mul {ι : Type*} (P Q : MvPolynomial ι ℝ) : ∀ w : List ι,
    dw (P * Q) w = ((splits w).map fun p ↦ dw P p.1 * dw Q p.2).sum
  | [] => by simp [splits]
  | j :: w => by
    rw [dw_cons, dw_mul P Q w, map_list_sum, List.map_map]
    simp only [splits, List.map_flatMap, list_sum_flatMap]
    congr 1
    refine List.map_congr_left fun p _ ↦ ?_
    simp only [Function.comp_apply, pderiv_mul, List.map_cons, List.map_nil, List.sum_cons,
      List.sum_nil, add_zero, dw_cons]

lemma splits_perm {ι : Type*} : ∀ (w : List ι) {p : List ι × List ι},
    p ∈ splits w → (p.1 ++ p.2).Perm w
  | [], p, hp => by
    simp only [splits, List.mem_singleton] at hp
    subst hp; simp
  | j :: w, p, hp => by
    simp only [splits, List.mem_flatMap, List.mem_cons, List.not_mem_nil, or_false] at hp
    obtain ⟨q, hq, rfl | rfl⟩ := hp
    · exact (splits_perm w hq).cons j
    · exact List.perm_middle.trans ((splits_perm w hq).cons j)

lemma list_sum_sq_le_length_mul_sum_sq : ∀ L : List ℝ,
    L.sum ^ 2 ≤ (L.length : ℝ) * (L.map (· ^ 2)).sum
  | [] => by simp
  | x :: xs => by
    simp only [List.sum_cons, List.length_cons, Nat.cast_add, Nat.cast_one, List.map_cons]
    have ih := list_sum_sq_le_length_mul_sum_sq xs
    have hcs : ((xs.length : ℝ) * x - xs.sum) ^ 2 ≥ 0 := sq_nonneg _
    by_cases h0 : xs.length = 0
    · have hnil : xs = [] := List.eq_nil_of_length_eq_zero h0
      subst hnil; simp
    · have hpos : (0 : ℝ) < (xs.length : ℝ) := by exact_mod_cast Nat.pos_of_ne_zero h0
      nlinarith

/-- General factorial norm identity `(n ! : ℝ) * E (P ^ 2) = normSqList P n []` for any degree-`n`
Ornstein–Uhlenbeck eigenfunction `P`. -/
lemma factorial_mul_second_moment_eq_normSqList {ι : Type*} [Fintype ι]
    {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ} (hE : IsGaussianExpectation E) {P : MvPolynomial ι ℝ}
    (n : ℕ) (heig : ∀ w : List ι, ouL (dw P w) = -(C ((n : ℝ) - (w.length : ℝ)) * dw P w))
    (htop : ∀ w : List ι, w.length = n → dw P w = C (cw P w)) :
    (Nat.factorial n : ℝ) * E (P ^ 2) = normSqList P n [] := by
  suffices hgen : ∀ (k : ℕ) (w : List ι), w.length + k = n →
      (Nat.factorial k : ℝ) * E (dw P w * dw P w) = normSqList P k w by
    simpa only [List.length_nil, zero_add, dw_nil, sq] using hgen n [] (by simp)
  intro k
  induction k with
  | zero =>
    intro w hw
    simp only [Nat.factorial_zero, Nat.cast_one, one_mul, normSqList_zero]
    rw [htop w hw, ← C_mul, gE_C hE, sq]
  | succ k ih =>
    intro w hw
    have hibp := gE_mul_ouL hE (dw P w) (dw P w)
    have he := heig w
    have hsub : (n : ℝ) - (w.length : ℝ) = ((k + 1 : ℕ) : ℝ) := by
      have : (w.length : ℝ) + ((k + 1 : ℕ) : ℝ) = (n : ℝ) := by exact_mod_cast hw
      linarith
    rw [he, hsub, show dw P w * -(C ((k + 1 : ℕ) : ℝ) * dw P w)
      = -(C ((k + 1 : ℕ) : ℝ) * (dw P w * dw P w)) by ring, map_neg, C_mul_apply] at hibp
    have hstep : ((k + 1 : ℕ) : ℝ) * E (dw P w * dw P w)
        = ∑ j : ι, E (dw P (j :: w) * dw P (j :: w)) := by
      have hg : E (gam (dw P w) (dw P w)) = ∑ j : ι, E (dw P (j :: w) * dw P (j :: w)) := by
        unfold gam; rw [map_sum]; rfl
      linarith
    rw [Nat.factorial_succ, Nat.cast_mul, show ((k + 1 : ℕ) : ℝ) * (Nat.factorial k : ℝ)
      * E (dw P w * dw P w) = (Nat.factorial k : ℝ) * (((k + 1 : ℕ) : ℝ) * E (dw P w * dw P w))
      by ring, hstep, Finset.mul_sum, normSqList_succ]
    refine Finset.sum_congr rfl fun j _ ↦ ih (j :: w) (by simp only [List.length_cons]; omega)

private def finConsEquiv (n : ℕ) (ι : Type*) : (ι × (Fin n → ι)) ≃ (Fin (n + 1) → ι) where
  toFun p := Fin.cases p.1 p.2
  invFun g := (g 0, fun k ↦ g k.succ)
  left_inv p := by ext <;> simp
  right_inv g := by
    ext i
    refine Fin.cases ?_ ?_ i <;> simp

lemma normSqList_eq_sum_pi {ι : Type*} [Fintype ι] (P : MvPolynomial ι ℝ) :
    ∀ (n : ℕ) (u : List ι),
      normSqList P n u = ∑ g : Fin n → ι, (cw P ((List.finRange n).map g ++ u)) ^ 2
  | 0, u => by
    simp only [normSqList_zero, List.finRange_zero, List.map_nil, List.nil_append,
      Finset.univ_unique, Finset.sum_singleton]
  | n + 1, u => by
    rw [normSqList_succ]
    simp_rw [normSqList_eq_sum_pi P n]
    rw [← Fintype.sum_prod_type (fun p : ι × (Fin n → ι) ↦
      (cw P ((List.finRange n).map p.2 ++ p.1 :: u)) ^ 2)]
    refine Fintype.sum_equiv (finConsEquiv n ι) _ _ fun p ↦ ?_
    have hmap : (List.finRange (n + 1)).map (finConsEquiv n ι p)
        = p.1 :: (List.finRange n).map p.2 := by
      rw [List.finRange_succ]
      simp [finConsEquiv, List.map_map]
    rw [hmap, List.cons_append]
    have hp : ((List.finRange n).map p.2 ++ p.1 :: u).Perm
        (p.1 :: ((List.finRange n).map p.2 ++ u)) := List.perm_middle
    rw [cw_perm P hp]

private lemma splits_map {α β : Type*} (f : α → β) : ∀ w : List α,
    splits (w.map f) = (splits w).map fun p ↦ (p.1.map f, p.2.map f)
  | [] => rfl
  | j :: w => by
    simp only [List.map_cons, splits, splits_map f w, List.flatMap_map, List.map_flatMap]
    congr 1

/-- Reindexing invariance of `∑ g : Fin n → ι, ψ (L.map g)` under a permutation of `finRange n`. -/
private lemma sum_pi_perm_fin {ι : Type*} [Fintype ι] {n : ℕ} {L : List (Fin n)}
    (hp : L.Perm (List.finRange n)) (ψ : List ι → ℝ) :
    ∑ g : Fin n → ι, ψ (L.map g) = ∑ g : Fin n → ι, ψ ((List.finRange n).map g) := by
  have hlen : L.length = n := by rw [hp.length_eq, List.length_finRange]
  have hnodup : L.Nodup := hp.nodup_iff.mpr (List.nodup_finRange n)
  let σfun : Fin n → Fin n := fun k ↦ L[k.1]'(hlen.symm ▸ k.2)
  have hσ_inj : Function.Injective σfun := fun k₁ k₂ heq ↦ by
    ext
    exact (List.Nodup.getElem_inj_iff hnodup).mp heq
  let σ : Equiv.Perm (Fin n) := Equiv.ofBijective σfun (Finite.injective_iff_bijective.mp hσ_inj)
  have hL_eq : L = (List.finRange n).map σ := by
    apply List.ext_getElem
    · simp [hlen]
    · intro k _ _; simp [σ, σfun]
  rw [hL_eq]
  simp_rw [List.map_map]
  exact Fintype.sum_equiv (Equiv.arrowCongr σ.symm (Equiv.refl ι))
    (fun g ↦ ψ ((List.finRange n).map (g ∘ σ))) (fun g ↦ ψ ((List.finRange n).map g))
    fun g ↦ by congr 2

private def splits4Idx : List (List (Fin 4) × List (Fin 4)) :=
  (splits ([0, 1, 2, 3] : List (Fin 4))).filter fun p ↦ p.1.length == 2

private lemma splits4Idx_length : splits4Idx.length = 6 := by decide

private lemma splits4Idx_spec : ∀ p ∈ splits4Idx,
    p.1.length = 2 ∧ p.2.length = 2 ∧ (p.1 ++ p.2).Perm (List.finRange 4) := by
  decide

private def splits6Idx : List (List (Fin 6) × List (Fin 6)) :=
  (splits ([0, 1, 2, 3, 4, 5] : List (Fin 6))).filter fun p ↦ p.1.length == 3

private lemma splits6Idx_length : splits6Idx.length = 20 := by decide

private lemma splits6Idx_spec : ∀ p ∈ splits6Idx,
    p.1.length = 3 ∧ p.2.length = 3 ∧ (p.1 ++ p.2).Perm (List.finRange 6) := by
  decide

private lemma splits4Idx_eq :
    ((splits ([0, 1, 2, 3] : List (Fin 4))).filter fun p ↦ p.1.length == 2) = splits4Idx := rfl

private lemma splits6Idx_eq :
    ((splits ([0, 1, 2, 3, 4, 5] : List (Fin 6))).filter fun p ↦ p.1.length == 3)
      = splits6Idx := rfl

attribute [local irreducible] splits4Idx splits6Idx

private lemma dw_sub {ι : Type*} (P Q : MvPolynomial ι ℝ) : ∀ w : List ι,
    dw (P - Q) w = dw P w - dw Q w
  | [] => rfl
  | j :: w => by simp only [dw_cons, dw_sub P Q w, map_sub]

private lemma dw_C_mul {ι : Type*} (c : ℝ) (P : MvPolynomial ι ℝ) : ∀ w : List ι,
    dw (C c * P) w = C c * dw P w
  | [] => rfl
  | j :: w => by simp only [dw_cons, dw_C_mul c P w, pderiv_C_mul]

private lemma dw_finset_sum {ι α : Type*} (s : Finset α) (g : α → MvPolynomial ι ℝ) :
    ∀ w : List ι, dw (∑ x ∈ s, g x) w = ∑ x ∈ s, dw (g x) w
  | [] => rfl
  | j :: w => by simp only [dw_cons, dw_finset_sum s g w, map_sum]

private lemma dw_append {ι : Type*} (P : MvPolynomial ι ℝ) (u : List ι) : ∀ w : List ι,
    dw (dw P u) w = dw P (w ++ u)
  | [] => rfl
  | j :: w => by simp only [dw_cons, List.cons_append, dw_append P u w]

private lemma list_map_C_sum {ι α : Type*} (f : α → ℝ) : ∀ L : List α,
    (L.map fun x ↦ (C (f x) : MvPolynomial ι ℝ)).sum = C (L.map f).sum
  | [] => by simp
  | x :: xs => by simp [list_map_C_sum f xs]

private lemma finset_sum_list_map_sum {α β γ : Type*} [AddCommMonoid γ] (s : Finset β)
    (h : α → β → γ) : ∀ L : List α,
    (∑ b ∈ s, (L.map fun a ↦ h a b).sum) = (L.map fun a ↦ ∑ b ∈ s, h a b).sum
  | [] => by simp
  | a :: L => by simp [Finset.sum_add_distrib, finset_sum_list_map_sum s h L]

private lemma sum_comm_2_2 {α β γ δ : Type*} [Fintype α] [Fintype β] [Fintype γ] [Fintype δ]
    (f : α → β → γ → δ → ℝ) :
    (∑ a, ∑ b, ∑ c, ∑ d, f a b c d) = ∑ c, ∑ d, ∑ a, ∑ b, f a b c d := by
  trans ∑ a, ∑ c, ∑ d, ∑ b, f a b c d
  · refine Finset.sum_congr rfl fun a _ ↦ ?_
    rw [Finset.sum_comm]
    exact Finset.sum_congr rfl fun c _ ↦ Finset.sum_comm
  · rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun c _ ↦ ?_
    rw [Finset.sum_comm]

variable {ι : Type*} [Fintype ι] [DecidableEq ι] {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ}
  (hE : IsGaussianExpectation E) {F : MvPolynomial ι ℝ} (hF : Chaos4 F)
include hE hF

omit [DecidableEq ι] hE in
lemma Chaos4.cw_J2_eq (i j : ι) :
    cw (J2 E F) [i, j]
      = (1 / 12 : ℝ) * ∑ c : ι, ∑ b : ι, ∑ a : ι, cw F [i, a, b, c] * cw F [j, a, b, c] := by
  have ht : ∀ u a b c : ι, pderiv u (pderiv a (pderiv b (pderiv c F))) = C (cw F [u, a, b, c]) :=
    fun u a b c ↦ hF.dw_four (w := [u, a, b, c]) rfl
  change constantCoeff (pderiv i (pderiv j (J2 E F))) = _
  have hsum : pderiv i (pderiv j (J2 E F))
      = C ((1 / 12 : ℝ) * ∑ c, ∑ b, ∑ a, cw F [i, a, b, c] * cw F [j, a, b, c]) := by
    unfold J2 tau3 gam3 gam
    rw [map_sub, pderiv_C, sub_zero, pderiv_C_mul, pderiv_C_mul]
    have hs : pderiv i (pderiv j (∑ c, ∑ b, ∑ a,
          pderiv a (pderiv b (pderiv c F)) * pderiv a (pderiv b (pderiv c F))))
        = C (2 * ∑ c, ∑ b, ∑ a, cw F [i, a, b, c] * cw F [j, a, b, c]) := by
      simp only [map_sum, pderiv_mul, map_add, ht, pderiv_C, zero_mul, mul_zero, add_zero,
        zero_add, ← map_mul, Finset.mul_sum]
      refine Finset.sum_congr rfl fun c _ ↦ Finset.sum_congr rfl fun b _ ↦
        Finset.sum_congr rfl fun a _ ↦ ?_
      rw [← C_add]; apply congrArg C; ring
    rw [hs, ← C_mul]; apply congrArg C; ring
  rw [hsum, constantCoeff_C]

lemma Chaos4.sum_cw4_sq :
    ∑ p : ι × ι × ι × ι, (cw F [p.1, p.2.1, p.2.2.1, p.2.2.2]) ^ 2 = 24 * E (F ^ 2) := by
  have hn := normSqList_four_eq hE hF
  simp only [normSqList_succ, normSqList_zero] at hn
  rw [Fintype.sum_prod_type]
  simp_rw [Fintype.sum_prod_type]
  rw [← hn]
  refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
    Finset.sum_congr rfl fun c _ ↦ Finset.sum_congr rfl fun d _ ↦ ?_
  have hp : ([a, b, c, d] : List ι).Perm [d, c, b, a] :=
    (List.reverse_perm [a, b, c, d]).symm
  rw [cw_perm F hp]

/-- **Sharp `J2` contraction upper bound (`a₁ ≤ 32 S²`)**:
`E ((J2 E F) ^ 2) ≤ 2 * (E (F ^ 2)) ^ 2`. -/
theorem Chaos4.J2_sq_le : E ((J2 E F) ^ 2) ≤ 2 * (E (F ^ 2)) ^ 2 := by
  have hJ2 := (hF.J2_chaos2 hE).second_moment_eq hE
  set T : ι → ι × ι × ι → ℝ := fun i q ↦ cw F [i, q.2.2, q.2.1, q.1]
  have hcw : ∀ i j : ι, cw (J2 E F) [i, j] = (1 / 12 : ℝ) * ∑ q : ι × ι × ι, T i q * T j q := by
    intro i j
    rw [hF.cw_J2_eq i j]
    apply congrArg ((1 / 12 : ℝ) * ·)
    rw [Fintype.sum_prod_type]
    simp_rw [Fintype.sum_prod_type]
    rfl
  have htot : ∑ i : ι, ∑ q : ι × ι × ι, (T i q) ^ 2 = 24 * E (F ^ 2) := by
    have hn := normSqList_four_eq hE hF
    simp only [normSqList_succ, normSqList_zero] at hn
    simp_rw [Fintype.sum_prod_type]
    rw [← hn]
    refine Finset.sum_congr rfl fun i _ ↦ Finset.sum_congr rfl fun c _ ↦
      Finset.sum_congr rfl fun b _ ↦ Finset.sum_congr rfl fun a _ ↦ ?_
    have hp : ([i, a, b, c] : List ι).Perm [a, b, c, i] :=
      (List.perm_append_singleton i [a, b, c]).symm
    dsimp only [T]
    rw [cw_perm F hp]
  rw [hJ2]
  have hle : ∑ i : ι, ∑ j : ι, (cw (J2 E F) [i, j]) ^ 2
      ≤ (1 / 144 : ℝ) * (∑ i : ι, ∑ q : ι × ι × ι, (T i q) ^ 2) ^ 2 := by
    have hij : ∀ i j : ι, (cw (J2 E F) [i, j]) ^ 2
        ≤ (1 / 144 : ℝ) * ((∑ q : ι × ι × ι, (T i q) ^ 2) * ∑ q : ι × ι × ι, (T j q) ^ 2) := by
      intro i j
      rw [hcw i j, mul_pow, show (1 / 12 : ℝ) ^ 2 = 1 / 144 by norm_num]
      exact mul_le_mul_of_nonneg_left (Finset.sum_mul_sq_le_sq_mul_sq Finset.univ _ _) (by norm_num)
    refine (Finset.sum_le_sum fun i _ ↦ Finset.sum_le_sum fun j _ ↦ hij i j).trans_eq ?_
    simp_rw [← Finset.mul_sum, ← Finset.sum_mul]
    ring
  rw [htot] at hle
  linarith

/-- **Dimension-dependent lower bound on `J2` (`s ≥ (72 / d) S²`)**:
`2 * (E (F ^ 2)) ^ 2 ≤ (Fintype.card ι : ℝ) * E ((J2 E F) ^ 2)`. -/
theorem Chaos4.J2_sq_ge_card :
    2 * (E (F ^ 2)) ^ 2 ≤ (Fintype.card ι : ℝ) * E ((J2 E F) ^ 2) := by
  have hJ2 := (hF.J2_chaos2 hE).second_moment_eq hE
  have htr : ∑ i : ι, cw (J2 E F) [i, i] = 2 * E (F ^ 2) := by
    have hn := normSqList_four_eq hE hF
    have h1 : ∑ i : ι, cw (J2 E F) [i, i] = (1 / 12 : ℝ) * normSqList F 4 [] := by
      simp only [normSqList_succ, normSqList_zero]
      rw [Finset.mul_sum]
      apply Finset.sum_congr rfl; intro i _
      rw [hF.cw_J2_eq i i]
      apply congrArg ((1 / 12 : ℝ) * ·)
      apply Finset.sum_congr rfl; intro c _
      apply Finset.sum_congr rfl; intro b _
      apply Finset.sum_congr rfl; intro a _
      have hp : ([i, a, b, c] : List ι).Perm [a, b, c, i] :=
        (List.perm_append_singleton i [a, b, c]).symm
      rw [cw_perm F hp, sq]
    rw [h1, hn]
    ring
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ (fun _ : ι ↦ (1 : ℝ))
    (fun i : ι ↦ cw (J2 E F) [i, i])
  have h1sum : (∑ _ : ι, (1 : ℝ) ^ 2) = (Fintype.card ι : ℝ) := by
    rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]; ring
  simp only [one_mul] at hcs
  rw [htr, h1sum] at hcs
  have hdiag : ∑ i : ι, (cw (J2 E F) [i, i]) ^ 2
      ≤ ∑ i : ι, ∑ j : ι, (cw (J2 E F) [i, j]) ^ 2 := by
    refine Finset.sum_le_sum fun i _ ↦ ?_
    exact Finset.single_le_sum (f := fun j ↦ (cw (J2 E F) [i, j]) ^ 2)
      (fun j _ ↦ sq_nonneg _) (Finset.mem_univ i)
  have hcard_nn : (0 : ℝ) ≤ Fintype.card ι := Nat.cast_nonneg _
  have hstep := hcs.trans (mul_le_mul_of_nonneg_left hdiag hcard_nn)
  rw [hJ2]
  linarith

/-- Explicit 4-th derivative formula showing `J4c E F` belongs to `Chaos4`. -/
lemma Chaos4.J4c_dw_four (w : List ι) (hw : w.length = 4) :
    dw (J4c E F) w
      = C ((1 / 12 : ℝ) * ∑ b : ι, ∑ a : ι,
          (((splits w).filter fun p ↦ p.1.length == 2).map fun p ↦
            cw F (p.1 ++ [a, b]) * cw F (p.2 ++ [a, b])).sum) := by
  have hJ2_zero : dw (J2 E F) w = 0 := (hF.J2_chaos2 hE).dw_eq_zero (by omega)
  have hlin : J4c E F = tau2 F - C 2 * J2 E F - C (E (F * F)) := by
    unfold J4c J2; simp only [map_ofNat]; ring
  have hC0 : dw (C (E (F * F)) : MvPolynomial ι ℝ) w = 0 := by
    match w, hw with
    | [_, _, _, _], _ => simp [dw_cons, dw_nil]
  rw [hlin, dw_sub, dw_sub, dw_C_mul, hJ2_zero, hC0, mul_zero, sub_zero, sub_zero]
  unfold tau2 gam2 gam
  rw [dw_C_mul, dw_finset_sum]
  simp_rw [dw_finset_sum]
  rw [C_mul, map_sum C]
  simp_rw [map_sum C]
  apply congrArg (C (1 / 12) * ·)
  apply Finset.sum_congr rfl; intro b _
  apply Finset.sum_congr rfl; intro a _
  change dw (dw F [a, b] * dw F [a, b]) w = _
  rw [dw_mul]
  have hfilt : (((splits w).map fun p ↦ dw (dw F [a, b]) p.1 * dw (dw F [a, b]) p.2).sum)
      = ((((splits w).filter fun p ↦ p.1.length == 2).map fun p ↦
          C (cw F (p.1 ++ [a, b]) * cw F (p.2 ++ [a, b]))).sum) := by
    have haux : ∀ L : List (List ι × List ι),
        (∀ p ∈ L, p.1.length + p.2.length = 4) →
        (L.map fun p ↦ dw (dw F [a, b]) p.1 * dw (dw F [a, b]) p.2).sum
          = ((L.filter fun p ↦ p.1.length == 2).map fun p ↦
              C (cw F (p.1 ++ [a, b]) * cw F (p.2 ++ [a, b]))).sum := by
      intro L hlen
      induction L with
      | nil => simp
      | cons p L ih =>
        have hp4 := hlen p List.mem_cons_self
        have hL4 : ∀ q ∈ L, q.1.length + q.2.length = 4 :=
          fun q hq ↦ hlen q (List.mem_cons_of_mem _ hq)
        simp only [List.map_cons, List.sum_cons, List.filter_cons]
        by_cases h2 : p.1.length = 2
        · have hb2 : p.2.length = 2 := by omega
          have hbeq : (p.1.length == 2) = true := beq_iff_eq.mpr h2
          rw [hbeq, ite_eq_left rfl, List.map_cons, List.sum_cons, ih hL4, dw_append, dw_append,
            hF.dw_four (w := p.1 ++ [a, b]) (by simp [h2]),
            hF.dw_four (w := p.2 ++ [a, b]) (by simp [hb2]), ← C_mul]
        · have hbeq : (p.1.length == 2) = false := beq_false_of_ne h2
          rw [hbeq, ite_eq_right Bool.false_ne_true, ih hL4, dw_append, dw_append]
          have hz : dw F (p.1 ++ [a, b]) * dw F (p.2 ++ [a, b]) = 0 := by
            rcases Nat.lt_or_ge 2 p.1.length with hgt | hle
            · rw [hF.dw_eq_zero (w := p.1 ++ [a, b]) (by simp; omega), zero_mul]
            · rw [hF.dw_eq_zero (w := p.2 ++ [a, b]) (by simp; omega), mul_zero]
          rw [hz, zero_add]
    refine haux _ fun p hp ↦ ?_
    have hpe := (splits_perm w hp).length_eq
    rw [List.length_append, hw] at hpe
    exact hpe
  rw [hfilt, list_map_C_sum]

/-- **`J4c E F` belongs to `Chaos4`**. -/
theorem Chaos4.J4c_chaos4 : Chaos4 (J4c E F) where
  eig := hF.ouL_J4c hE
  quartic i j k l := ⟨_, hF.J4c_dw_four hE [i, j, k, l] rfl⟩

/-- **Sharp `J4c` contraction upper bound (`a₂ ≤ 216 S²`)**:
`E ((J4c E F) ^ 2) ≤ 6 * (E (F ^ 2)) ^ 2`. -/
theorem Chaos4.J4c_sq_le : E ((J4c E F) ^ 2) ≤ 6 * (E (F ^ 2)) ^ 2 := by
  have hJ4c := hF.J4c_chaos4 hE
  have hn := normSqList_four_eq hE hJ4c
  rw [normSqList_eq_sum_pi] at hn
  simp only [List.append_nil] at hn
  set ψ4 : List ι → ℝ := fun L ↦
    (∑ b : ι, ∑ a : ι, cw F (L.take 2 ++ [a, b]) * cw F (L.drop 2 ++ [a, b])) ^ 2
  have hpt : ∀ g : Fin 4 → ι,
      (cw (J4c E F) ((List.finRange 4).map g)) ^ 2
        ≤ (1 / 24 : ℝ) * (splits4Idx.map fun p ↦ ψ4 ((p.1 ++ p.2).map g)).sum := by
    intro g
    have hdw := hF.J4c_dw_four hE ((List.finRange 4).map g) (by simp)
    have hcw : cw (J4c E F) ((List.finRange 4).map g)
        = (1 / 12 : ℝ) * (splits4Idx.map fun p ↦
            ∑ b : ι, ∑ a : ι, cw F (p.1.map g ++ [a, b]) * cw F (p.2.map g ++ [a, b])).sum := by
      change constantCoeff (dw (J4c E F) ((List.finRange 4).map g)) = _
      rw [hdw, constantCoeff_C]
      apply congrArg ((1 / 12 : ℝ) * ·)
      have hfr : (List.finRange 4 : List (Fin 4)) = [0, 1, 2, 3] := by decide
      rw [hfr, splits_map, List.filter_map]
      have hpred : ((fun p : List ι × List ι ↦ p.1.length == 2)
          ∘ fun p : List (Fin 4) × List (Fin 4) ↦ (p.1.map g, p.2.map g))
          = fun p ↦ p.1.length == 2 := by
        ext p; simp
      rw [hpred, splits4Idx_eq]
      simp_rw [List.map_map]
      simp only [Function.comp_def]
      trans ∑ b : ι, (splits4Idx.map fun p ↦
          ∑ a : ι, cw F (p.1.map g ++ [a, b]) * cw F (p.2.map g ++ [a, b])).sum
      · apply Finset.sum_congr rfl; intro b _
        exact finset_sum_list_map_sum Finset.univ
          (fun (p : List (Fin 4) × List (Fin 4)) (a : ι) ↦
            cw F (p.1.map g ++ [a, b]) * cw F (p.2.map g ++ [a, b])) splits4Idx
      · exact finset_sum_list_map_sum Finset.univ
          (fun (p : List (Fin 4) × List (Fin 4)) (b : ι) ↦
            ∑ a : ι, cw F (p.1.map g ++ [a, b]) * cw F (p.2.map g ++ [a, b])) splits4Idx
    rw [hcw, mul_pow]
    have hcs := list_sum_sq_le_length_mul_sum_sq (splits4Idx.map fun p ↦
      ∑ b : ι, ∑ a : ι, cw F (p.1.map g ++ [a, b]) * cw F (p.2.map g ++ [a, b]))
    rw [List.length_map, splits4Idx_length, List.map_map] at hcs
    have hmap_eq : (splits4Idx.map ((· ^ 2) ∘ fun p : List (Fin 4) × List (Fin 4) ↦
          ∑ b : ι, ∑ a : ι, cw F (p.1.map g ++ [a, b]) * cw F (p.2.map g ++ [a, b])))
        = splits4Idx.map fun p ↦ ψ4 ((p.1 ++ p.2).map g) := by
      refine List.map_congr_left fun p hp ↦ ?_
      have h1 : p.1.length = 2 := (splits4Idx_spec p hp).1
      simp only [Function.comp_apply, ψ4, List.map_append]
      rw [List.take_left' (by simp [h1]), List.drop_left' (by simp [h1])]
    rw [hmap_eq, show ((6 : ℕ) : ℝ) = 6 by norm_num] at hcs
    rw [show (1 / 12 : ℝ) ^ 2 = 1 / 144 by norm_num]
    linarith
  have hsum_le := (Finset.sum_le_sum fun g (_ : g ∈ Finset.univ) ↦ hpt g).trans_eq (by
    rw [← Finset.mul_sum, finset_sum_list_map_sum Finset.univ
      (fun p g ↦ ψ4 ((p.1 ++ p.2).map g)) splits4Idx])
  have heach : ∀ p ∈ splits4Idx,
      (∑ g : Fin 4 → ι, ψ4 ((p.1 ++ p.2).map g))
        = ∑ g : Fin 4 → ι, ψ4 ((List.finRange 4).map g) :=
    fun p hp ↦ sum_pi_perm_fin (splits4Idx_spec p hp).2.2 ψ4
  rw [List.map_congr_left heach] at hsum_le
  have hconst : (splits4Idx.map fun _ ↦ ∑ g : Fin 4 → ι, ψ4 ((List.finRange 4).map g)).sum
      = 6 * ∑ g : Fin 4 → ι, ψ4 ((List.finRange 4).map g) := by
    rw [List.map_const', List.sum_replicate, splits4Idx_length, nsmul_eq_mul]
    norm_num
  rw [hconst] at hsum_le
  have hbase : ∑ g : Fin 4 → ι, ψ4 ((List.finRange 4).map g) ≤ 576 * (E (F ^ 2)) ^ 2 := by
    set Q2 : ι × ι → ι × ι → ℝ := fun q r ↦ cw F [q.1, q.2, r.1, r.2]
    have hrew : (∑ g : Fin 4 → ι, ψ4 ((List.finRange 4).map g))
        = ∑ q₁ : ι × ι, ∑ q₂ : ι × ι, (∑ r : ι × ι, Q2 q₁ r * Q2 q₂ r) ^ 2 := by
      have hfr : (List.finRange 4 : List (Fin 4)) = [0, 1, 2, 3] := by decide
      simp_rw [hfr]
      dsimp only [List.map, ψ4, List.take, List.drop, List.cons_append, List.nil_append]
      let e4 : ((ι × ι) × (ι × ι)) ≃ (Fin 4 → ι) :=
        { toFun := fun x i ↦ match i with
            | 0 => x.1.1 | 1 => x.1.2 | 2 => x.2.1 | 3 => x.2.2
          invFun := fun g ↦ ((g 0, g 1), (g 2, g 3))
          left_inv := fun ⟨⟨_, _⟩, ⟨_, _⟩⟩ ↦ rfl
          right_inv := fun g ↦ by ext i; fin_cases i <;> rfl }
      rw [← Fintype.sum_equiv e4 _ _ fun x ↦ rfl, Fintype.sum_prod_type]
      refine Finset.sum_congr rfl fun q₁ _ ↦ Finset.sum_congr rfl fun q₂ _ ↦ ?_
      apply congrArg (· ^ 2)
      rw [Fintype.sum_prod_type, Finset.sum_comm]
      rfl
    rw [hrew]
    have hcs_qq : ∀ q₁ q₂ : ι × ι,
        (∑ r : ι × ι, Q2 q₁ r * Q2 q₂ r) ^ 2
          ≤ (∑ r : ι × ι, (Q2 q₁ r) ^ 2) * ∑ r : ι × ι, (Q2 q₂ r) ^ 2 :=
      fun _ _ ↦ Finset.sum_mul_sq_le_sq_mul_sq Finset.univ _ _
    have h1 : (∑ q₁ : ι × ι, ∑ q₂ : ι × ι, (∑ r : ι × ι, Q2 q₁ r * Q2 q₂ r) ^ 2)
        ≤ (∑ q : ι × ι, ∑ r : ι × ι, (Q2 q r) ^ 2) ^ 2 := by
      refine (Finset.sum_le_sum fun q₁ _ ↦ Finset.sum_le_sum fun q₂ _ ↦ hcs_qq q₁ q₂).trans_eq ?_
      rw [sq, Finset.sum_mul]
      exact Finset.sum_congr rfl fun q₁ _ ↦ (Finset.mul_sum _ _ _).symm
    have htot : ∑ q : ι × ι, ∑ r : ι × ι, (Q2 q r) ^ 2 = 24 * E (F ^ 2) := by
      have hs4 := hF.sum_cw4_sq hE
      dsimp only [Q2]
      rw [Fintype.sum_prod_type] at hs4
      simp_rw [Fintype.sum_prod_type] at hs4 ⊢
      exact hs4
    rw [htot] at h1
    linarith
  linarith

/-- Explicit 6-th derivative formula for `J6 E F`. -/
lemma Chaos4.J6_dw_six (w : List ι) (hw : w.length = 6) :
    dw (J6 E F) w
      = C ((1 / 4 : ℝ) * ∑ u : ι,
          (((splits w).filter fun p ↦ p.1.length == 3).map fun p ↦
            cw F (p.1 ++ [u]) * cw F (p.2 ++ [u])).sum) := by
  have hJ4_zero : dw (J4c E F) w = 0 := (hF.J4c_chaos4 hE).dw_eq_zero (by omega)
  have hJ2_zero : dw (J2 E F) w = 0 := (hF.J2_chaos2 hE).dw_eq_zero (by omega)
  have hlin : J6 E F = tau1 F - C 3 * J4c E F - C 3 * J2 E F - C (E (F * F)) := by
    unfold J6 J4c J2; simp only [map_ofNat]; ring
  have hC0 : dw (C (E (F * F)) : MvPolynomial ι ℝ) w = 0 := by
    match w, hw with
    | [_, _, _, _, _, _], _ => simp [dw_cons, dw_nil]
  rw [hlin, dw_sub, dw_sub, dw_sub, dw_C_mul, dw_C_mul, hJ4_zero, hJ2_zero, hC0,
    mul_zero, sub_zero, sub_zero, sub_zero]
  unfold tau1 gam
  rw [dw_C_mul, dw_finset_sum, C_mul, map_sum C]
  apply congrArg (C (1 / 4) * ·)
  apply Finset.sum_congr rfl; intro u _
  change dw (dw F [u] * dw F [u]) w = _
  rw [dw_mul]
  have hfilt : (((splits w).map fun p ↦ dw (dw F [u]) p.1 * dw (dw F [u]) p.2).sum)
      = ((((splits w).filter fun p ↦ p.1.length == 3).map fun p ↦
          C (cw F (p.1 ++ [u]) * cw F (p.2 ++ [u]))).sum) := by
    have haux : ∀ L : List (List ι × List ι),
        (∀ p ∈ L, p.1.length + p.2.length = 6) →
        (L.map fun p ↦ dw (dw F [u]) p.1 * dw (dw F [u]) p.2).sum
          = ((L.filter fun p ↦ p.1.length == 3).map fun p ↦
              C (cw F (p.1 ++ [u]) * cw F (p.2 ++ [u]))).sum := by
      intro L hlen
      induction L with
      | nil => simp
      | cons p L ih =>
        have hp6 := hlen p List.mem_cons_self
        have hL6 : ∀ q ∈ L, q.1.length + q.2.length = 6 :=
          fun q hq ↦ hlen q (List.mem_cons_of_mem _ hq)
        simp only [List.map_cons, List.sum_cons, List.filter_cons]
        by_cases h3 : p.1.length = 3
        · have hb3 : p.2.length = 3 := by omega
          have hbeq : (p.1.length == 3) = true := beq_iff_eq.mpr h3
          rw [hbeq, ite_eq_left rfl, List.map_cons, List.sum_cons, ih hL6, dw_append, dw_append,
            hF.dw_four (w := p.1 ++ [u]) (by simp [h3]),
            hF.dw_four (w := p.2 ++ [u]) (by simp [hb3]), ← C_mul]
        · have hbeq : (p.1.length == 3) = false := beq_false_of_ne h3
          rw [hbeq, ite_eq_right Bool.false_ne_true, ih hL6, dw_append, dw_append]
          have hz : dw F (p.1 ++ [u]) * dw F (p.2 ++ [u]) = 0 := by
            rcases Nat.lt_or_ge 3 p.1.length with hgt | hle
            · rw [hF.dw_eq_zero (w := p.1 ++ [u]) (by simp; omega), zero_mul]
            · rw [hF.dw_eq_zero (w := p.2 ++ [u]) (by simp; omega), mul_zero]
          rw [hz, zero_add]
    refine haux _ fun p hp ↦ ?_
    have hpe := (splits_perm w hp).length_eq
    rw [List.length_append, hw] at hpe
    exact hpe
  rw [hfilt, list_map_C_sum]

lemma Chaos4.J6_ouL_dw (w : List ι) :
    ouL (dw (J6 E F) w) = -(C ((6 : ℝ) - (w.length : ℝ)) * dw (J6 E F) w) := by
  induction w with
  | nil => simp [hF.ouL_J6 hE, map_ofNat]
  | cons j w ih =>
    rw [dw_cons, Grothe.Chaos.Fourth.ouL_pderiv, ih, map_neg, pderiv_C_mul, List.length_cons,
      Nat.cast_succ]
    rw [show (6 : ℝ) - (w.length + 1) = (6 - w.length) - 1 by ring]
    simp only [map_sub, map_one]
    ring

/-- **Sharp `J6` contraction upper bound (`a₃ ≤ 10 a₁`)**:
`E ((J6 E F) ^ 2) ≤ 10 * E ((J2 E F) ^ 2)`. -/
theorem Chaos4.J6_sq_le : E ((J6 E F) ^ 2) ≤ 10 * E ((J2 E F) ^ 2) := by
  have htop : ∀ w : List ι, w.length = 6 → dw (J6 E F) w = C (cw (J6 E F) w) := by
    intro w hw
    change dw (J6 E F) w = C (constantCoeff (dw (J6 E F) w))
    rw [hF.J6_dw_six hE w hw, constantCoeff_C]
  have hn := factorial_mul_second_moment_eq_normSqList hE 6 (hF.J6_ouL_dw hE) htop
  have hfac : (Nat.factorial 6 : ℝ) = 720 := by norm_num [Nat.factorial]
  rw [hfac, normSqList_eq_sum_pi] at hn
  simp only [List.append_nil] at hn
  set ψ6 : List ι → ℝ := fun L ↦
    (∑ u : ι, cw F (L.take 3 ++ [u]) * cw F (L.drop 3 ++ [u])) ^ 2
  have hpt : ∀ g : Fin 6 → ι,
      (cw (J6 E F) ((List.finRange 6).map g)) ^ 2
        ≤ (5 / 4 : ℝ) * (splits6Idx.map fun p ↦ ψ6 ((p.1 ++ p.2).map g)).sum := by
    intro g
    have hdw := hF.J6_dw_six hE ((List.finRange 6).map g) (by simp)
    have hcw : cw (J6 E F) ((List.finRange 6).map g)
        = (1 / 4 : ℝ) * (splits6Idx.map fun p ↦
            ∑ u : ι, cw F (p.1.map g ++ [u]) * cw F (p.2.map g ++ [u])).sum := by
      change constantCoeff (dw (J6 E F) ((List.finRange 6).map g)) = _
      rw [hdw, constantCoeff_C]
      apply congrArg ((1 / 4 : ℝ) * ·)
      have hfr : (List.finRange 6 : List (Fin 6)) = [0, 1, 2, 3, 4, 5] := by decide
      rw [hfr, splits_map, List.filter_map]
      have hpred : ((fun p : List ι × List ι ↦ p.1.length == 3)
          ∘ fun p : List (Fin 6) × List (Fin 6) ↦ (p.1.map g, p.2.map g))
          = fun p ↦ p.1.length == 3 := by
        ext p; simp
      rw [hpred, splits6Idx_eq]
      simp_rw [List.map_map]
      simp only [Function.comp_def]
      exact finset_sum_list_map_sum Finset.univ
        (fun p u ↦ cw F (p.1.map g ++ [u]) * cw F (p.2.map g ++ [u])) splits6Idx
    rw [hcw, mul_pow]
    have hcs := list_sum_sq_le_length_mul_sum_sq (splits6Idx.map fun p ↦
      ∑ u : ι, cw F (p.1.map g ++ [u]) * cw F (p.2.map g ++ [u]))
    rw [List.length_map, splits6Idx_length, List.map_map] at hcs
    have hmap_eq : (splits6Idx.map ((· ^ 2) ∘ fun p : List (Fin 6) × List (Fin 6) ↦
          ∑ u : ι, cw F (p.1.map g ++ [u]) * cw F (p.2.map g ++ [u])))
        = splits6Idx.map fun p ↦ ψ6 ((p.1 ++ p.2).map g) := by
      refine List.map_congr_left fun p hp ↦ ?_
      have h1 : p.1.length = 3 := (splits6Idx_spec p hp).1
      simp only [Function.comp_apply, ψ6, List.map_append]
      rw [List.take_left' (by simp [h1]), List.drop_left' (by simp [h1])]
    rw [hmap_eq, show ((20 : ℕ) : ℝ) = 20 by norm_num] at hcs
    rw [show (1 / 4 : ℝ) ^ 2 = 1 / 16 by norm_num]
    linarith
  have hsum_le := (Finset.sum_le_sum fun g (_ : g ∈ Finset.univ) ↦ hpt g).trans_eq (by
    rw [← Finset.mul_sum, finset_sum_list_map_sum Finset.univ
      (fun p g ↦ ψ6 ((p.1 ++ p.2).map g)) splits6Idx])
  have heach : ∀ p ∈ splits6Idx,
      (∑ g : Fin 6 → ι, ψ6 ((p.1 ++ p.2).map g))
        = ∑ g : Fin 6 → ι, ψ6 ((List.finRange 6).map g) :=
    fun p hp ↦ sum_pi_perm_fin (splits6Idx_spec p hp).2.2 ψ6
  rw [List.map_congr_left heach] at hsum_le
  have hconst : (splits6Idx.map fun _ ↦ ∑ g : Fin 6 → ι, ψ6 ((List.finRange 6).map g)).sum
      = 20 * ∑ g : Fin 6 → ι, ψ6 ((List.finRange 6).map g) := by
    rw [List.map_const', List.sum_replicate, splits6Idx_length, nsmul_eq_mul]
    norm_num
  rw [hconst] at hsum_le
  have hbase : ∑ g : Fin 6 → ι, ψ6 ((List.finRange 6).map g) = 288 * E ((J2 E F) ^ 2) := by
    have hJ2 := (hF.J2_chaos2 hE).second_moment_eq hE
    have hfr : (List.finRange 6 : List (Fin 6)) = [0, 1, 2, 3, 4, 5] := by decide
    simp_rw [hfr]
    dsimp only [List.map, ψ6, List.take, List.drop, List.cons_append, List.nil_append]
    let e6 : ((ι × ι × ι) × (ι × ι × ι)) ≃ (Fin 6 → ι) :=
      { toFun := fun x i ↦ match i with
          | 0 => x.1.1 | 1 => x.1.2.1 | 2 => x.1.2.2
          | 3 => x.2.1 | 4 => x.2.2.1 | 5 => x.2.2.2
        invFun := fun g ↦ ((g 0, g 1, g 2), (g 3, g 4, g 5))
        left_inv := fun ⟨⟨_, _, _⟩, ⟨_, _, _⟩⟩ ↦ rfl
        right_inv := fun g ↦ by ext i; fin_cases i <;> rfl }
    rw [← Fintype.sum_equiv e6 (fun x : (ι × ι × ι) × (ι × ι × ι) ↦
      (∑ u : ι, cw F [x.1.1, x.1.2.1, x.1.2.2, u] * cw F [x.2.1, x.2.2.1, x.2.2.2, u]) ^ 2)
      _ fun x ↦ rfl]
    have hcw_perm4 : ∀ (u a b c : ι), cw F [a, b, c, u] = cw F [u, a, b, c] := fun u a b c ↦ by
      refine cw_perm F ?_
      exact List.perm_append_singleton u [a, b, c]
    have hprod : ∑ x : (ι × ι × ι) × (ι × ι × ι),
          (∑ u : ι, cw F [x.1.1, x.1.2.1, x.1.2.2, u] * cw F [x.2.1, x.2.2.1, x.2.2.2, u]) ^ 2
        = ∑ u : ι, ∑ v : ι, (12 * cw (J2 E F) [u, v]) ^ 2 := by
      have h1 : ∀ u v : ι,
          12 * cw (J2 E F) [u, v]
            = ∑ q : ι × ι × ι, cw F [q.1, q.2.1, q.2.2, u] * cw F [q.1, q.2.1, q.2.2, v] := by
        intro u v
        rw [hF.cw_J2_eq u v, ← mul_assoc, show (12 : ℝ) * (1 / 12 : ℝ) = 1 by norm_num, one_mul]
        symm
        rw [Fintype.sum_prod_type]
        simp_rw [Fintype.sum_prod_type]
        trans ∑ b : ι, ∑ c : ι, ∑ a : ι, cw F [a, b, c, u] * cw F [a, b, c, v]
        · rw [Finset.sum_comm]
          apply Finset.sum_congr rfl; intro b _
          rw [Finset.sum_comm]
        · rw [Finset.sum_comm]
          apply Finset.sum_congr rfl; intro c _
          apply Finset.sum_congr rfl; intro b _
          apply Finset.sum_congr rfl; intro a _
          rw [hcw_perm4 u a b c, hcw_perm4 v a b c]
      simp_rw [h1]
      rw [Fintype.sum_prod_type]
      trans ∑ q₁ : ι × ι × ι, ∑ q₂ : ι × ι × ι, ∑ u : ι, ∑ v : ι,
          (cw F [q₁.1, q₁.2.1, q₁.2.2, u] * cw F [q₂.1, q₂.2.1, q₂.2.2, u])
            * (cw F [q₁.1, q₁.2.1, q₁.2.2, v] * cw F [q₂.1, q₂.2.1, q₂.2.2, v])
      · refine Finset.sum_congr rfl fun q₁ _ ↦ Finset.sum_congr rfl fun q₂ _ ↦ ?_
        rw [sq, Finset.sum_mul]
        exact Finset.sum_congr rfl fun u _ ↦ Finset.mul_sum _ _ _
      · symm
        trans ∑ u : ι, ∑ v : ι, ∑ q₁ : ι × ι × ι, ∑ q₂ : ι × ι × ι,
            (cw F [q₁.1, q₁.2.1, q₁.2.2, u] * cw F [q₂.1, q₂.2.1, q₂.2.2, u])
              * (cw F [q₁.1, q₁.2.1, q₁.2.2, v] * cw F [q₂.1, q₂.2.1, q₂.2.2, v])
        · refine Finset.sum_congr rfl fun u _ ↦ Finset.sum_congr rfl fun v _ ↦ ?_
          rw [sq, Finset.sum_mul]
          refine Finset.sum_congr rfl fun q₁ _ ↦ ?_
          rw [Finset.mul_sum]
          exact Finset.sum_congr rfl fun q₂ _ ↦ by ring
        · exact sum_comm_2_2 _
    rw [hprod]
    simp_rw [mul_pow, ← Finset.mul_sum]
    linarith
  linarith

/-- **Sharp fourth-cumulant upper bound**:
`E (F ^ 4) - 3 * (E (F ^ 2)) ^ 2 ≤ 636 * (E (F ^ 2)) ^ 2`. -/
theorem Chaos4.fourth_cumulant_le_636 :
    E (F ^ 4) - 3 * (E (F ^ 2)) ^ 2 ≤ 636 * (E (F ^ 2)) ^ 2 := by
  have hd := hF.fourth_cumulant_decomp hE
  have h2 := hF.J2_sq_le hE
  have h4 := hF.J4c_sq_le hE
  have h6 := hF.J6_sq_le hE
  linarith

theorem Chaos4.fourth_moment_le_639 :
    E (F ^ 4) ≤ 639 * (E (F ^ 2)) ^ 2 := by
  linarith [hF.fourth_cumulant_le_636 hE]

end contractions

/-! ### Section 3: Standard Gaussian (`gaussE d`) positivity, skewness–kurtosis, and strict `<` -/

section gauss_moments

lemma gaussE_sq_nonneg {d : ℕ} (P : MvPolynomial (Fin d) ℝ) : 0 ≤ gaussE d (P ^ 2) := by
  rw [sq]; exact gaussE_mul_self_nonneg P

lemma gaussE_mul_sq_le {d : ℕ} (P Q : MvPolynomial (Fin d) ℝ) :
    (gaussE d (P * Q)) ^ 2 ≤ gaussE d (P ^ 2) * gaussE d (Q ^ 2) := by
  have hquad : ∀ t : ℝ,
      0 ≤ gaussE d (P ^ 2) - 2 * t * gaussE d (P * Q) + t ^ 2 * gaussE d (Q ^ 2) := by
    intro t
    have hnn := gaussE_sq_nonneg (P - C t * Q)
    have hexp : (P - C t * Q) ^ 2 = P ^ 2 - C (2 * t) * (P * Q) + C (t ^ 2) * Q ^ 2 := by
      simp only [map_mul, map_pow, map_ofNat]; ring
    rw [hexp, map_add, map_sub, C_mul_apply, C_mul_apply] at hnn
    linarith
  have hQ_nn := gaussE_sq_nonneg Q
  rcases eq_or_lt_of_le hQ_nn with hQ0 | hQpos
  · rw [← hQ0, mul_zero]
    by_contra hne
    have hnz : gaussE d (P * Q) ≠ 0 := fun h ↦ hne (by simp [h])
    have ht := hquad ((gaussE d (P ^ 2) + 1) / (2 * gaussE d (P * Q)))
    rw [← hQ0, mul_zero, add_zero] at ht
    have hsim : 2 * ((gaussE d (P ^ 2) + 1) / (2 * gaussE d (P * Q))) * gaussE d (P * Q)
        = gaussE d (P ^ 2) + 1 := by
      field_simp [hnz]
    linarith
  · have ht := hquad (gaussE d (P * Q) / gaussE d (Q ^ 2))
    have hmul := mul_le_mul_of_nonneg_left ht hQpos.le
    have hsim : gaussE d (Q ^ 2)
          * (gaussE d (P ^ 2) - 2 * (gaussE d (P * Q) / gaussE d (Q ^ 2)) * gaussE d (P * Q)
            + (gaussE d (P * Q) / gaussE d (Q ^ 2)) ^ 2 * gaussE d (Q ^ 2))
        = gaussE d (P ^ 2) * gaussE d (Q ^ 2) - (gaussE d (P * Q)) ^ 2 := by
      field_simp [hQpos.ne']
      ring
    linarith

variable {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
include hF

/-- **Sharp skewness–kurtosis inequality (`≤`)** on `Chaos4`. -/
theorem Chaos4.skewness_sq_le :
    (gaussE d (F ^ 3)) ^ 2
      ≤ (2 / 3 : ℝ) * (gaussE d (F ^ 4) - 3 * (gaussE d (F ^ 2)) ^ 2) * gaussE d (F ^ 2) := by
  have hE := gaussE_isGaussianExpectation d
  rw [hF.third_moment_eq_six_J4c hE, mul_pow, hF.fourth_cumulant_decomp hE]
  have hcs := gaussE_mul_sq_le F (J4c (gaussE d) F)
  have hJ2_nn := gaussE_sq_nonneg (J2 (gaussE d) F)
  have hJ6_nn := gaussE_sq_nonneg (J6 (gaussE d) F)
  have hF2_nn := gaussE_sq_nonneg F
  nlinarith

lemma Chaos4.pos_dim_of_sq_pos (hpos : 0 < gaussE d (F ^ 2)) : 0 < d := by
  cases d with
  | zero =>
    have h0 : ouL F = 0 := by simp [ouL_apply]
    have he := hF.eig
    rw [h0] at he
    have hF0 : F = 0 := by
      have h4 : (4 : MvPolynomial (Fin 0) ℝ) * F = 0 := neg_eq_zero.mp he.symm
      calc F = C (1 / 4 : ℝ) * ((4 : MvPolynomial (Fin 0) ℝ) * F) := by
            rw [show (4 : MvPolynomial (Fin 0) ℝ) = C 4 from map_ofNat C 4, ← mul_assoc, ← C_mul]
            norm_num
        _ = 0 := by rw [h4, mul_zero]
    rw [hF0] at hpos
    simp at hpos
  | succ n => exact Nat.succ_pos n

lemma Chaos4.J2_sq_pos_of_sq_pos (hpos : 0 < gaussE d (F ^ 2)) :
    0 < gaussE d ((J2 (gaussE d) F) ^ 2) := by
  have hd : 0 < (d : ℝ) := by exact_mod_cast hF.pos_dim_of_sq_pos hpos
  have hge := hF.J2_sq_ge_card (gaussE_isGaussianExpectation d)
  rw [Fintype.card_fin] at hge
  have hsq : 0 < 2 * (gaussE d (F ^ 2)) ^ 2 := by positivity
  by_contra hle
  push Not at hle
  have hnp : (d : ℝ) * gaussE d ((J2 (gaussE d) F) ^ 2) ≤ 0 :=
    mul_nonpos_of_nonneg_of_nonpos hd.le hle
  linarith

theorem Chaos4.fourth_cumulant_ge_div_d (hd : 0 < d) :
    (72 / (d : ℝ)) * (gaussE d (F ^ 2)) ^ 2
      ≤ gaussE d (F ^ 4) - 3 * (gaussE d (F ^ 2)) ^ 2 := by
  have hE := gaussE_isGaussianExpectation d
  have hdR : (0 : ℝ) < (d : ℝ) := by exact_mod_cast hd
  rw [hF.fourth_cumulant_decomp hE]
  have hge := hF.J2_sq_ge_card hE
  rw [Fintype.card_fin] at hge
  have hJ4_nn := gaussE_sq_nonneg (J4c (gaussE d) F)
  have hJ6_nn := gaussE_sq_nonneg (J6 (gaussE d) F)
  have hdiv : (2 / (d : ℝ)) * (gaussE d (F ^ 2)) ^ 2 ≤ gaussE d ((J2 (gaussE d) F) ^ 2) := by
    rw [div_mul_eq_mul_div, div_le_iff₀ hdR]
    linarith
  have h36 : (72 / (d : ℝ)) * (gaussE d (F ^ 2)) ^ 2
      = 36 * ((2 / (d : ℝ)) * (gaussE d (F ^ 2)) ^ 2) := by ring
  linarith

theorem Chaos4.fourth_cumulant_pos (hpos : 0 < gaussE d (F ^ 2)) :
    0 < gaussE d (F ^ 4) - 3 * (gaussE d (F ^ 2)) ^ 2 := by
  have hd := hF.pos_dim_of_sq_pos hpos
  have hdR : (0 : ℝ) < (d : ℝ) := by exact_mod_cast hd
  have hge := hF.fourth_cumulant_ge_div_d hd
  have hpos_lhs : 0 < (72 / (d : ℝ)) * (gaussE d (F ^ 2)) ^ 2 := by positivity
  linarith

/-- **Strict skewness–kurtosis inequality (`<`)** for nonzero `Chaos4 F`. -/
theorem Chaos4.skewness_sq_lt (hpos : 0 < gaussE d (F ^ 2)) :
    (gaussE d (F ^ 3)) ^ 2
      < (2 / 3 : ℝ) * (gaussE d (F ^ 4) - 3 * (gaussE d (F ^ 2)) ^ 2) * gaussE d (F ^ 2) := by
  have hE := gaussE_isGaussianExpectation d
  rw [hF.third_moment_eq_six_J4c hE, mul_pow, hF.fourth_cumulant_decomp hE]
  have hcs := gaussE_mul_sq_le F (J4c (gaussE d) F)
  have hJ2_pos := hF.J2_sq_pos_of_sq_pos hpos
  have hJ6_nn := gaussE_sq_nonneg (J6 (gaussE d) F)
  nlinarith

end gauss_moments

/-! ### Section 4: Unit-variance tower moments (`Mu`, `Mw`, `ru2`, `ru3`, `u_2^4`, `u_3^4`) -/

/-- Centered tower observables `u_1 = τ_1 - 1`, `u_2 = τ_2 - 1`, `u_3 = τ_3 - 1`. -/
def u1Poly {ι : Type*} [Fintype ι] (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ := tau1 F - 1
def u2Poly {ι : Type*} [Fintype ι] (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ := tau2 F - 1
def u3Poly {ι : Type*} [Fintype ι] (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ := tau3 F - 1

/-- Contraction coordinates `a_1, a_2, a_3` and fourth cumulant `s` on `Fin d → ℝ`. -/
def a1Param {d : ℕ} (F : MvPolynomial (Fin d) ℝ) : ℝ := 16 * gaussE d ((J2 (gaussE d) F) ^ 2)
def a2Param {d : ℕ} (F : MvPolynomial (Fin d) ℝ) : ℝ := 36 * gaussE d ((J4c (gaussE d) F) ^ 2)
def a3Param {d : ℕ} (F : MvPolynomial (Fin d) ℝ) : ℝ := 16 * gaussE d ((J6 (gaussE d) F) ^ 2)
def sParam {d : ℕ} (F : MvPolynomial (Fin d) ℝ) : ℝ := gaussE d (F ^ 4) - 3

private lemma two_add_pow4_le (x y : ℝ) :
    (2 * x + y) ^ 4 ≤ 432 * x ^ 4 + (27 / 8 : ℝ) * y ^ 4 := by
  nlinarith [sq_nonneg ((4 * x - y) * (19 * y + 44 * x)), sq_nonneg ((4 * x - y) * x)]

section unit_tower

variable {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
include hF hunit

omit hF in
lemma u1Poly_eq :
    u1Poly F = 3 * J2 (gaussE d) F + 3 * J4c (gaussE d) F + J6 (gaussE d) F := by
  have h1 : gaussE d (F * F) = 1 := by rwa [← sq]
  unfold u1Poly
  rw [tau1_decomp (gaussE d) F, h1, map_one]
  ring

omit hF in
lemma u2Poly_eq : u2Poly F = 2 * J2 (gaussE d) F + J4c (gaussE d) F := by
  have h1 : gaussE d (F * F) = 1 := by rwa [← sq]
  unfold u2Poly
  rw [tau2_decomp (gaussE d) F, h1, map_one]
  ring

omit hF in
lemma u3Poly_eq : u3Poly F = J2 (gaussE d) F := by
  have h1 : gaussE d (F * F) = 1 := by rwa [← sq]
  unfold u3Poly J2
  rw [h1, map_one]

omit hunit in
lemma ouL_u1Poly : ouL (u1Poly F) = -(6 * (u1Poly F - u2Poly F)) := by
  unfold u1Poly u2Poly
  rw [map_sub, hF.ouL_tau1, show ouL (1 : MvPolynomial (Fin d) ℝ) = 0 by simp [ouL_apply]]
  ring

omit hunit in
lemma ouL_u2Poly : ouL (u2Poly F) = -(4 * (u2Poly F - u3Poly F)) := by
  unfold u2Poly u3Poly
  rw [map_sub, hF.ouL_tau2, show ouL (1 : MvPolynomial (Fin d) ℝ) = 0 by simp [ouL_apply]]
  ring

lemma ouL_u3Poly : ouL (u3Poly F) = -(2 * u3Poly F) := by
  rw [u3Poly_eq hunit]
  exact hF.ouL_J2 (gaussE_isGaussianExpectation d)

lemma sParam_eq :
    sParam F = (9 / 4 : ℝ) * a1Param F + (3 / 2 : ℝ) * a2Param F + (3 / 4 : ℝ) * a3Param F := by
  have hd := hF.fourth_cumulant_decomp (gaussE_isGaussianExpectation d)
  rw [hunit] at hd
  unfold sParam a1Param a2Param a3Param
  linarith

lemma a_polytope_bounds :
    0 ≤ a1Param F ∧ a1Param F ≤ 32 ∧
    0 ≤ a2Param F ∧ a2Param F ≤ 216 ∧
    0 ≤ a3Param F ∧ a3Param F ≤ 10 * a1Param F := by
  have hE := gaussE_isGaussianExpectation d
  have h2 := hF.J2_sq_le hE
  have h4 := hF.J4c_sq_le hE
  have h6 := hF.J6_sq_le hE
  rw [hunit] at h2 h4
  have nn2 := gaussE_sq_nonneg (J2 (gaussE d) F)
  have nn4 := gaussE_sq_nonneg (J4c (gaussE d) F)
  have nn6 := gaussE_sq_nonneg (J6 (gaussE d) F)
  unfold a1Param a2Param a3Param
  refine ⟨by linarith, by linarith, by linarith, by linarith, by linarith, by linarith⟩

lemma a1Param_le_min {sHi : ℝ} (hs : sParam F ≤ sHi) :
    a1Param F ≤ min 32 ((4 / 9 : ℝ) * sHi) := by
  obtain ⟨_, ha1, ha2_nn, _, ha3_nn, _⟩ := a_polytope_bounds hF hunit
  have hseq := sParam_eq hF hunit
  exact le_min ha1 (by linarith)

lemma a2Param_le_min {sHi : ℝ} (hs : sParam F ≤ sHi) :
    a2Param F ≤ min 216 ((2 / 3 : ℝ) * sHi) := by
  obtain ⟨ha1_nn, _, _, ha2, ha3_nn, _⟩ := a_polytope_bounds hF hunit
  have hseq := sParam_eq hF hunit
  exact le_min ha2 (by linarith)

omit hunit in
/-- `lst1` zero-mean identity: `E[3 F^2 - F^4 + 3 F^2 u_1] = 0`. -/
lemma gE_lst1_zero : gaussE d (3 * F ^ 2 - F ^ 4 + 3 * F ^ 2 * u1Poly F) = 0 := by
  have hE := gaussE_isGaussianExpectation d
  have hm := hF.fourth_moment_eq_three_tau1 hE
  have heq : 3 * F ^ 2 - F ^ 4 + 3 * F ^ 2 * u1Poly F = C 3 * (F * F * tau1 F) - F ^ 4 := by
    unfold u1Poly; simp only [map_ofNat]; ring
  rw [heq, map_sub, C_mul_apply, hm]
  ring

lemma gE_F2_u2 :
    gaussE d (F ^ 2 * u2Poly F) = (1 / 2 : ℝ) * a1Param F + (1 / 6 : ℝ) * a2Param F := by
  have hE := gaussE_isGaussianExpectation d
  have h1 : gaussE d (F * F) = 1 := by rwa [← sq]
  have hexp : F ^ 2 * u2Poly F
      = C 2 * J2 (gaussE d) F + J4c (gaussE d) F
        + C 8 * (J2 (gaussE d) F) ^ 2 + C 6 * (J4c (gaussE d) F) ^ 2
        + C 16 * (J2 (gaussE d) F * J4c (gaussE d) F)
        + C 8 * (J2 (gaussE d) F * J6 (gaussE d) F)
        + C 2 * (J2 (gaussE d) F * R8 (gaussE d) F)
        + C 4 * (J4c (gaussE d) F * J6 (gaussE d) F)
        + (J4c (gaussE d) F * R8 (gaussE d) F) := by
    rw [sq, sq_decomp (gaussE d) F, u2Poly_eq hunit, h1, map_one]
    simp only [map_ofNat]; ring
  rw [hexp]
  simp only [map_add, C_mul_apply, hF.gE_J2 hE, hF.gE_J4c hE, hF.orthog_J2_J4c hE,
    hF.orthog_J2_J6 hE, hF.orthog_J2_R8 hE, hF.orthog_J4c_J6 hE, hF.orthog_J4c_R8 hE]
  unfold a1Param a2Param
  ring

lemma gE_F2_u3 : gaussE d (F ^ 2 * u3Poly F) = (1 / 4 : ℝ) * a1Param F := by
  have hE := gaussE_isGaussianExpectation d
  have h1 : gaussE d (F * F) = 1 := by rwa [← sq]
  have hexp : F ^ 2 * u3Poly F
      = J2 (gaussE d) F + C 4 * (J2 (gaussE d) F) ^ 2
        + C 6 * (J2 (gaussE d) F * J4c (gaussE d) F)
        + C 4 * (J2 (gaussE d) F * J6 (gaussE d) F)
        + (J2 (gaussE d) F * R8 (gaussE d) F) := by
    rw [sq, sq_decomp (gaussE d) F, u3Poly_eq hunit, h1, map_one]
    simp only [map_ofNat]; ring
  rw [hexp]
  simp only [map_add, C_mul_apply, hF.gE_J2 hE, hF.orthog_J2_J4c hE, hF.orthog_J2_J6 hE,
    hF.orthog_J2_R8 hE]
  unfold a1Param
  ring

lemma gE_u1_sq :
    gaussE d (u1Poly F ^ 2)
      = (1 / 12 : ℝ) * sParam F + (6 / 16 : ℝ) * a1Param F + (9 / 72 : ℝ) * a2Param F := by
  have hE := gaussE_isGaussianExpectation d
  have hexp : u1Poly F ^ 2
      = C 9 * (J2 (gaussE d) F) ^ 2 + C 9 * (J4c (gaussE d) F) ^ 2 + (J6 (gaussE d) F) ^ 2
        + C 18 * (J2 (gaussE d) F * J4c (gaussE d) F)
        + C 6 * (J2 (gaussE d) F * J6 (gaussE d) F)
        + C 6 * (J4c (gaussE d) F * J6 (gaussE d) F) := by
    rw [u1Poly_eq hunit]; simp only [map_ofNat]; ring
  rw [hexp, sParam_eq hF hunit]
  simp only [map_add, C_mul_apply, hF.orthog_J2_J4c hE, hF.orthog_J2_J6 hE, hF.orthog_J4c_J6 hE]
  unfold a1Param a2Param a3Param
  ring

lemma gE_two_u1_u2 :
    2 * gaussE d (u1Poly F * u2Poly F)
      = (12 / 16 : ℝ) * a1Param F + (12 / 72 : ℝ) * a2Param F := by
  have hE := gaussE_isGaussianExpectation d
  have hexp : u1Poly F * u2Poly F
      = C 6 * (J2 (gaussE d) F) ^ 2 + C 3 * (J4c (gaussE d) F) ^ 2
        + C 9 * (J2 (gaussE d) F * J4c (gaussE d) F)
        + C 2 * (J2 (gaussE d) F * J6 (gaussE d) F)
        + (J4c (gaussE d) F * J6 (gaussE d) F) := by
    rw [u1Poly_eq hunit, u2Poly_eq hunit]; simp only [map_ofNat]; ring
  rw [hexp]
  simp only [map_add, C_mul_apply, hF.orthog_J2_J4c hE, hF.orthog_J2_J6 hE, hF.orthog_J4c_J6 hE]
  unfold a1Param a2Param
  ring

lemma gE_u2_sq :
    gaussE d (u2Poly F ^ 2) = (4 / 16 : ℝ) * a1Param F + (2 / 72 : ℝ) * a2Param F := by
  have hE := gaussE_isGaussianExpectation d
  have hexp : u2Poly F ^ 2
      = C 4 * (J2 (gaussE d) F) ^ 2 + (J4c (gaussE d) F) ^ 2
        + C 4 * (J2 (gaussE d) F * J4c (gaussE d) F) := by
    rw [u2Poly_eq hunit]; simp only [map_ofNat]; ring
  rw [hexp]
  simp only [map_add, C_mul_apply, hF.orthog_J2_J4c hE]
  unfold a1Param a2Param
  ring

lemma gE_two_u1_u3 :
    2 * gaussE d (u1Poly F * u3Poly F) = (6 / 16 : ℝ) * a1Param F := by
  have hE := gaussE_isGaussianExpectation d
  have hexp : u1Poly F * u3Poly F
      = C 3 * (J2 (gaussE d) F) ^ 2
        + C 3 * (J2 (gaussE d) F * J4c (gaussE d) F)
        + (J2 (gaussE d) F * J6 (gaussE d) F) := by
    rw [u1Poly_eq hunit, u3Poly_eq hunit]; simp only [map_ofNat]; ring
  rw [hexp]
  simp only [map_add, C_mul_apply, hF.orthog_J2_J4c hE, hF.orthog_J2_J6 hE]
  unfold a1Param
  ring

lemma gE_two_u2_u3 :
    2 * gaussE d (u2Poly F * u3Poly F) = (4 / 16 : ℝ) * a1Param F := by
  have hE := gaussE_isGaussianExpectation d
  have hexp : u2Poly F * u3Poly F
      = C 2 * (J2 (gaussE d) F) ^ 2 + (J2 (gaussE d) F * J4c (gaussE d) F) := by
    rw [u2Poly_eq hunit, u3Poly_eq hunit]; simp only [map_ofNat]; ring
  rw [hexp]
  simp only [map_add, C_mul_apply, hF.orthog_J2_J4c hE]
  unfold a1Param
  ring

omit hF in
lemma gE_u3_sq : gaussE d (u3Poly F ^ 2) = (1 / 16 : ℝ) * a1Param F := by
  rw [u3Poly_eq hunit]; unfold a1Param; ring

lemma gE_w11 :
    gaussE d (gam (u1Poly F) (u1Poly F))
      = (1 / 2 : ℝ) * sParam F + (9 / 36 : ℝ) * a2Param F := by
  have hE := gaussE_isGaussianExpectation d
  have hibp := gE_mul_ouL hE (u1Poly F) (u1Poly F)
  rw [ouL_u1Poly hF] at hibp
  have hexp : u1Poly F * -(6 * (u1Poly F - u2Poly F))
      = -(C 6 * u1Poly F ^ 2 - C 6 * (u1Poly F * u2Poly F)) := by
    simp only [map_ofNat]; ring
  rw [hexp, map_neg, map_sub, C_mul_apply, C_mul_apply] at hibp
  have hu11 := gE_u1_sq hF hunit
  have hu12 := gE_two_u1_u2 hF hunit
  linarith

lemma gE_two_w12 :
    2 * gaussE d (gam (u1Poly F) (u2Poly F))
      = (12 / 8 : ℝ) * a1Param F + (24 / 36 : ℝ) * a2Param F := by
  have hE := gaussE_isGaussianExpectation d
  have hibp := gE_mul_ouL hE (u1Poly F) (u2Poly F)
  rw [ouL_u2Poly hF] at hibp
  have hexp : u1Poly F * -(4 * (u2Poly F - u3Poly F))
      = -(C 4 * (u1Poly F * u2Poly F) - C 4 * (u1Poly F * u3Poly F)) := by
    simp only [map_ofNat]; ring
  rw [hexp, map_neg, map_sub, C_mul_apply, C_mul_apply] at hibp
  have hu12 := gE_two_u1_u2 hF hunit
  have hu13 := gE_two_u1_u3 hF hunit
  linarith

lemma gE_w22 :
    gaussE d (gam (u2Poly F) (u2Poly F))
      = (4 / 8 : ℝ) * a1Param F + (4 / 36 : ℝ) * a2Param F := by
  have hE := gaussE_isGaussianExpectation d
  have hibp := gE_mul_ouL hE (u2Poly F) (u2Poly F)
  rw [ouL_u2Poly hF] at hibp
  have hexp : u2Poly F * -(4 * (u2Poly F - u3Poly F))
      = -(C 4 * u2Poly F ^ 2 - C 4 * (u2Poly F * u3Poly F)) := by
    simp only [map_ofNat]; ring
  rw [hexp, map_neg, map_sub, C_mul_apply, C_mul_apply] at hibp
  have hu22 := gE_u2_sq hF hunit
  have hu23 := gE_two_u2_u3 hF hunit
  linarith

lemma gE_two_w13 :
    2 * gaussE d (gam (u1Poly F) (u3Poly F)) = (6 / 8 : ℝ) * a1Param F := by
  have hE := gaussE_isGaussianExpectation d
  have hibp := gE_mul_ouL hE (u1Poly F) (u3Poly F)
  rw [ouL_u3Poly hF hunit] at hibp
  have hexp : u1Poly F * -(2 * u3Poly F) = -(C 2 * (u1Poly F * u3Poly F)) := by
    simp only [map_ofNat]; ring
  rw [hexp, map_neg, C_mul_apply] at hibp
  linarith [gE_two_u1_u3 hF hunit]

lemma gE_two_w23 :
    2 * gaussE d (gam (u2Poly F) (u3Poly F)) = (4 / 8 : ℝ) * a1Param F := by
  have hE := gaussE_isGaussianExpectation d
  have hibp := gE_mul_ouL hE (u2Poly F) (u3Poly F)
  rw [ouL_u3Poly hF hunit] at hibp
  have hexp : u2Poly F * -(2 * u3Poly F) = -(C 2 * (u2Poly F * u3Poly F)) := by
    simp only [map_ofNat]; ring
  rw [hexp, map_neg, C_mul_apply] at hibp
  linarith [gE_two_u2_u3 hF hunit]

lemma gE_w33 : gaussE d (gam (u3Poly F) (u3Poly F)) = (1 / 8 : ℝ) * a1Param F := by
  have hE := gaussE_isGaussianExpectation d
  have hibp := gE_mul_ouL hE (u3Poly F) (u3Poly F)
  rw [ouL_u3Poly hF hunit] at hibp
  have hexp : u3Poly F * -(2 * u3Poly F) = -(C 2 * u3Poly F ^ 2) := by
    simp only [map_ofNat]; ring
  rw [hexp, map_neg, C_mul_apply] at hibp
  linarith [gE_u3_sq hunit]

lemma gE_u3_pow4_le : gaussE d (u3Poly F ^ 4) ≤ (15 / 256 : ℝ) * (a1Param F) ^ 2 := by
  have hE := gaussE_isGaussianExpectation d
  rw [u3Poly_eq hunit]
  have h4 := (hF.J2_chaos2 hE).fourth_moment_le_15 hE
  unfold a1Param
  linarith

lemma gE_u2_pow4_le :
    gaussE d (u2Poly F ^ 4)
      ≤ (405 / 16 : ℝ) * (a1Param F) ^ 2 + (213 / 128 : ℝ) * (a2Param F) ^ 2 := by
  have hE := gaussE_isGaussianExpectation d
  have hpt : gaussE d (u2Poly F ^ 4)
      ≤ 432 * gaussE d ((J2 (gaussE d) F) ^ 4)
        + (27 / 8 : ℝ) * gaussE d ((J4c (gaussE d) F) ^ 4) := by
    have hle : gaussE d (C 432 * (J2 (gaussE d) F) ^ 4
        + C (27 / 8 : ℝ) * (J4c (gaussE d) F) ^ 4 - u2Poly F ^ 4) ≥ 0 := by
      rw [gaussE_apply]
      refine integral_nonneg fun x ↦ ?_
      rw [u2Poly_eq hunit]
      simp only [Pi.zero_apply, map_sub, map_add, map_pow, map_mul, eval_C, map_ofNat]
      linarith [two_add_pow4_le (eval x (J2 (gaussE d) F)) (eval x (J4c (gaussE d) F))]
    rw [map_sub, map_add, C_mul_apply, C_mul_apply] at hle
    linarith
  have hJ2_4 := (hF.J2_chaos2 hE).fourth_moment_le_15 hE
  have hJ4_4 := (hF.J4c_chaos4 hE).fourth_moment_le_639 hE
  unfold a1Param a2Param
  linarith

lemma gE_u3_pow3_nonneg : 0 ≤ gaussE d (u3Poly F ^ 3) := by
  rw [u3Poly_eq hunit]
  exact hF.J2_third_moment_nonneg (gaussE_isGaussianExpectation d)

lemma gE_u3_pow3_le {om : ℝ} (hom : 0 ≤ om) (hom_sq : a1Param F / 32 ≤ om ^ 2) :
    gaussE d (u3Poly F ^ 3) ≤ (om / 4) * a1Param F := by
  have hE := gaussE_isGaussianExpectation d
  rw [u3Poly_eq hunit]
  have hsq := (hF.J2_chaos2 hE).third_moment_sq_le hE
  have ha1_nn := (a_polytope_bounds hF hunit).1
  have hrhs_nn : 0 ≤ (om / 4) * a1Param F := by positivity
  have hsq2 : (gaussE d ((J2 (gaussE d) F) ^ 3)) ^ 2 ≤ ((om / 4) * a1Param F) ^ 2 := by
    have hrew : 8 * (gaussE d ((J2 (gaussE d) F) ^ 2)) ^ 3
        = (a1Param F / 32) * (a1Param F / 4) ^ 2 := by
      unfold a1Param; ring
    rw [hrew] at hsq
    have hm := mul_le_mul_of_nonneg_right hom_sq (sq_nonneg (a1Param F / 4))
    linarith
  have habs : |gaussE d ((J2 (gaussE d) F) ^ 3)| ≤ (om / 4) * a1Param F := by
    rw [← Real.sqrt_sq_eq_abs, ← Real.sqrt_sq hrhs_nn]
    exact Real.sqrt_le_sqrt hsq2
  exact (le_abs_self _).trans habs

end unit_tower

/-! ### Section 5: Pointwise gradient cones (`eval x` on `Fin d → ℝ`) -/

/-- Borel sign `sgnR t ∈ {-1, 1}` with `t * sgnR t = |t|` and `(sgnR t)^2 = 1` everywhere. -/
def sgnR (t : ℝ) : ℝ := if t < 0 then -1 else 1

lemma mul_sgnR_eq_abs (t : ℝ) : t * sgnR t = |t| := by
  unfold sgnR
  split_ifs with h
  · rw [abs_of_neg h]; ring
  · rw [abs_of_nonneg (not_lt.mp h)]; ring

lemma sgnR_sq (t : ℝ) : (sgnR t) ^ 2 = 1 := by
  unfold sgnR; split_ifs <;> norm_num

def s1Val {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (x : Fin d → ℝ) : ℝ :=
  (1 / 2 : ℝ) * sgnR (eval x F) * eval x (gam F (u1Poly F))

def s2Val {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (x : Fin d → ℝ) : ℝ :=
  (1 / 2 : ℝ) * sgnR (eval x F) * eval x (gam F (u2Poly F))

def s3Val {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (x : Fin d → ℝ) : ℝ :=
  (1 / 2 : ℝ) * sgnR (eval x F) * eval x (gam F (u3Poly F))

section pointwise_cones

lemma tau_eval_nonneg {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (x : Fin d → ℝ) :
    0 ≤ eval x (tau1 F) ∧ 0 ≤ eval x (tau2 F) ∧ 0 ≤ eval x (tau3 F) := by
  refine ⟨?_, ?_, ?_⟩
  · unfold tau1 gam
    simp only [map_mul, eval_C, map_sum]
    exact mul_nonneg (by norm_num) (Finset.sum_nonneg fun _ _ ↦ mul_self_nonneg _)
  · unfold tau2 gam2 gam
    simp only [map_mul, eval_C, map_sum]
    exact mul_nonneg (by norm_num)
      (Finset.sum_nonneg fun _ _ ↦ Finset.sum_nonneg fun _ _ ↦ mul_self_nonneg _)
  · unfold tau3 gam3 gam
    simp only [map_mul, eval_C, map_sum]
    exact mul_nonneg (by norm_num) (Finset.sum_nonneg fun _ _ ↦
      Finset.sum_nonneg fun _ _ ↦ Finset.sum_nonneg fun _ _ ↦ mul_self_nonneg _)

/-- Generic `2 × 2` AM–GM / rotated-cone inequality `0 ≤ a X + b Y - 2 l S`. -/
lemma cone2_nonneg {a b l c X Y S : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) (hX : 0 ≤ X) (hY : 0 ≤ Y)
    (hS : S ^ 2 ≤ c * X * Y) (hab : c * l ^ 2 ≤ a * b) :
    0 ≤ a * X + b * Y - 2 * l * S := by
  have hls : (2 * l * S) ^ 2 ≤ (a * X + b * Y) ^ 2 := by
    have h1 : 4 * l ^ 2 * S ^ 2 ≤ 4 * l ^ 2 * (c * X * Y) :=
      mul_le_mul_of_nonneg_left hS (by positivity)
    have h2 : 4 * (c * l ^ 2) * (X * Y) ≤ 4 * (a * b) * (X * Y) :=
      mul_le_mul_of_nonneg_right (by linarith) (mul_nonneg hX hY)
    have h3 : 4 * (a * b) * (X * Y) ≤ (a * X + b * Y) ^ 2 := by
      nlinarith [sq_nonneg (a * X - b * Y)]
    linarith
  have hsum_nn : 0 ≤ a * X + b * Y := by positivity
  have habs : |2 * l * S| ≤ a * X + b * Y := by
    rw [← Real.sqrt_sq_eq_abs, ← Real.sqrt_sq hsum_nn]
    exact Real.sqrt_le_sqrt hls
  linarith [le_abs_self (2 * l * S)]

lemma s1Val_sq_le {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (x : Fin d → ℝ) :
    (s1Val F x) ^ 2 ≤ 12 * (eval x (tau1 F)) ^ 2 * eval x (tau2 F) := by
  have hs : (s1Val F x) ^ 2 = (1 / 4 : ℝ) * (eval x (gam F (u1Poly F))) ^ 2 := by
    unfold s1Val
    calc ((1 / 2 : ℝ) * sgnR (eval x F) * eval x (gam F (u1Poly F))) ^ 2
        = (1 / 4 : ℝ) * (sgnR (eval x F)) ^ 2 * (eval x (gam F (u1Poly F))) ^ 2 := by ring
      _ = (1 / 4 : ℝ) * (eval x (gam F (u1Poly F))) ^ 2 := by rw [sgnR_sq, mul_one]
  rw [hs]
  have hgam : eval x (gam F (u1Poly F))
      = (1 / 2 : ℝ) * ∑ p : Fin d × Fin d,
          (eval x (pderiv p.1 F) * eval x (pderiv p.2 F))
            * eval x (pderiv p.1 (pderiv p.2 F)) := by
    rw [Fintype.sum_prod_type]
    unfold u1Poly tau1 gam
    simp only [map_sub, pderiv_one, sub_zero, map_sum, pderiv_mul, pderiv_C, zero_mul, zero_add,
      map_add, map_mul, eval_C]
    rw [Finset.mul_sum]
    apply Finset.sum_congr rfl; intro i _
    simp_rw [Finset.mul_sum]
    apply Finset.sum_congr rfl; intro a _
    ring
  rw [hgam, mul_pow]
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ
    (fun p : Fin d × Fin d ↦ eval x (pderiv p.1 F) * eval x (pderiv p.2 F))
    (fun p : Fin d × Fin d ↦ eval x (pderiv p.1 (pderiv p.2 F)))
  have ht1 : (∑ p : Fin d × Fin d, (eval x (pderiv p.1 F) * eval x (pderiv p.2 F)) ^ 2)
      = 16 * (eval x (tau1 F)) ^ 2 := by
    rw [Fintype.sum_prod_type]
    unfold tau1 gam
    simp only [map_mul, eval_C, map_sum, mul_pow]
    simp_rw [← Finset.mul_sum, ← Finset.sum_mul, ← sq]
    ring
  have ht2 : (∑ p : Fin d × Fin d, (eval x (pderiv p.1 (pderiv p.2 F))) ^ 2)
      = 12 * eval x (tau2 F) := by
    rw [Fintype.sum_prod_type, Finset.sum_comm]
    unfold tau2 gam2 gam
    simp only [map_mul, eval_C, map_sum, ← sq, map_pow]
    ring
  rw [ht1, ht2] at hcs
  linarith

lemma s2Val_sq_le {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (x : Fin d → ℝ) :
    (s2Val F x) ^ 2 ≤ 8 * eval x (tau1 F) * eval x (tau2 F) * eval x (tau3 F) := by
  have hs : (s2Val F x) ^ 2 = (1 / 4 : ℝ) * (eval x (gam F (u2Poly F))) ^ 2 := by
    unfold s2Val
    calc ((1 / 2 : ℝ) * sgnR (eval x F) * eval x (gam F (u2Poly F))) ^ 2
        = (1 / 4 : ℝ) * (sgnR (eval x F)) ^ 2 * (eval x (gam F (u2Poly F))) ^ 2 := by ring
      _ = (1 / 4 : ℝ) * (eval x (gam F (u2Poly F))) ^ 2 := by rw [sgnR_sq, mul_one]
  rw [hs]
  have hgam : eval x (gam F (u2Poly F))
      = (1 / 6 : ℝ) * ∑ i : Fin d, eval x (pderiv i F)
          * ∑ q : Fin d × Fin d, eval x (pderiv q.1 (pderiv q.2 F))
              * eval x (pderiv i (pderiv q.1 (pderiv q.2 F))) := by
    simp_rw [Fintype.sum_prod_type]
    unfold u2Poly tau2 gam2 gam
    simp only [map_sub, pderiv_one, sub_zero, map_sum, pderiv_mul, pderiv_C, zero_mul, zero_add,
      map_add, map_mul, eval_C]
    rw [Finset.mul_sum]
    apply Finset.sum_congr rfl; intro i _
    rw [Finset.sum_comm]
    simp_rw [Finset.mul_sum]
    apply Finset.sum_congr rfl; intro a _
    apply Finset.sum_congr rfl; intro b _
    ring
  rw [hgam, mul_pow]
  have hcs1 := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ
    (fun i : Fin d ↦ eval x (pderiv i F))
    (fun i : Fin d ↦ ∑ q : Fin d × Fin d, eval x (pderiv q.1 (pderiv q.2 F))
      * eval x (pderiv i (pderiv q.1 (pderiv q.2 F))))
  have ht1 : (∑ i : Fin d, (eval x (pderiv i F)) ^ 2) = 4 * eval x (tau1 F) := by
    unfold tau1 gam; simp only [map_mul, eval_C, map_sum, ← sq, map_pow]; ring
  have hinner : ∀ i : Fin d,
      (∑ q : Fin d × Fin d, eval x (pderiv q.1 (pderiv q.2 F))
          * eval x (pderiv i (pderiv q.1 (pderiv q.2 F)))) ^ 2
        ≤ (12 * eval x (tau2 F))
          * ∑ q : Fin d × Fin d, (eval x (pderiv i (pderiv q.1 (pderiv q.2 F)))) ^ 2 := by
    intro i
    have hcs2 := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ
      (fun q : Fin d × Fin d ↦ eval x (pderiv q.1 (pderiv q.2 F)))
      (fun q : Fin d × Fin d ↦ eval x (pderiv i (pderiv q.1 (pderiv q.2 F))))
    have ht2 : (∑ q : Fin d × Fin d, (eval x (pderiv q.1 (pderiv q.2 F))) ^ 2)
        = 12 * eval x (tau2 F) := by
      rw [Fintype.sum_prod_type, Finset.sum_comm]
      unfold tau2 gam2 gam
      simp only [map_mul, eval_C, map_sum, ← sq, map_pow]
      ring
    rwa [ht2] at hcs2
  have hsum_in : (∑ i : Fin d, (∑ q : Fin d × Fin d, eval x (pderiv q.1 (pderiv q.2 F))
        * eval x (pderiv i (pderiv q.1 (pderiv q.2 F)))) ^ 2)
      ≤ (12 * eval x (tau2 F)) * (24 * eval x (tau3 F)) := by
    refine (Finset.sum_le_sum fun i _ ↦ hinner i).trans_eq ?_
    rw [← Finset.mul_sum]
    apply congrArg ((12 * eval x (tau2 F)) * ·)
    unfold tau3 gam3 gam
    simp only [map_mul, eval_C, map_sum, ← sq, map_pow]
    simp_rw [Fintype.sum_prod_type]
    trans ∑ a : Fin d, ∑ b : Fin d, ∑ i : Fin d,
        (eval x (pderiv i (pderiv a (pderiv b F)))) ^ 2
    · rw [Finset.sum_comm]
      exact Finset.sum_congr rfl fun a _ ↦ Finset.sum_comm
    · rw [Finset.sum_comm]
      ring
  have ht1_nn : 0 ≤ 4 * eval x (tau1 F) := by linarith [(tau_eval_nonneg F x).1]
  rw [ht1] at hcs1
  have hcomb := hcs1.trans (mul_le_mul_of_nonneg_left hsum_in ht1_nn)
  linarith

lemma w33_eval_le {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
    {om : ℝ} (hom : 0 ≤ om) (hom_sq : a1Param F / 32 ≤ om ^ 2)
    (x : Fin d → ℝ) :
    eval x (gam (u3Poly F) (u3Poly F)) ≤ 4 * om * eval x (tau3 F) := by
  have hE := gaussE_isGaussianExpectation d
  set T : Fin d → Fin d × Fin d × Fin d → ℝ := fun i q ↦ cw F [i, q.2.2, q.2.1, q.1]
  set Y : Fin d × Fin d × Fin d → ℝ := fun q ↦ eval x (pderiv q.2.2 (pderiv q.2.1 (pderiv q.1 F)))
  have hdu3 : ∀ i : Fin d, eval x (pderiv i (u3Poly F)) = (1 / 12 : ℝ) * ∑ q, T i q * Y q := by
    intro i
    have ht : ∀ a b c : Fin d,
        pderiv i (pderiv a (pderiv b (pderiv c F))) = C (cw F [i, a, b, c]) :=
      fun a b c ↦ hF.dw_four (w := [i, a, b, c]) rfl
    simp_rw [Fintype.sum_prod_type, Finset.mul_sum]
    unfold u3Poly tau3 gam3 gam
    simp only [map_sub, pderiv_one, sub_zero, map_sum, pderiv_mul, pderiv_C, zero_mul, zero_add,
      map_add, ht, map_mul, eval_C]
    rw [Finset.mul_sum]
    apply Finset.sum_congr rfl; intro c _
    rw [Finset.mul_sum]
    apply Finset.sum_congr rfl; intro b _
    rw [Finset.mul_sum]
    apply Finset.sum_congr rfl; intro a _
    simp only [T, Y]; ring
  have hw33 : eval x (gam (u3Poly F) (u3Poly F))
      = (1 / 144 : ℝ) * ∑ q₁, ∑ q₂, (∑ i : Fin d, T i q₁ * T i q₂) * (Y q₁ * Y q₂) := by
    unfold gam
    simp only [map_sum, map_mul]
    simp_rw [← sq, hdu3, mul_pow, show (1 / 12 : ℝ) ^ 2 = 1 / 144 by norm_num, ← Finset.mul_sum]
    apply congrArg ((1 / 144 : ℝ) * ·)
    trans ∑ i : Fin d, ∑ q₁, ∑ q₂, (T i q₁ * T i q₂) * (Y q₁ * Y q₂)
    · refine Finset.sum_congr rfl fun i _ ↦ ?_
      rw [sq, Finset.sum_mul]
      refine Finset.sum_congr rfl fun q₁ _ ↦ ?_
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun q₂ _ ↦ by ring
    · rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun q₁ _ ↦ ?_
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun q₂ _ ↦ ?_
      rw [← Finset.sum_mul]
  have hY_sum : ∑ q, (Y q) ^ 2 = 24 * eval x (tau3 F) := by
    simp_rw [Fintype.sum_prod_type]
    unfold tau3 gam3 gam Y
    simp only [map_mul, eval_C, map_sum, ← sq, map_pow]
    ring
  have hG_sum : ∑ p : (Fin d × Fin d × Fin d) × (Fin d × Fin d × Fin d),
        (∑ i : Fin d, T i p.1 * T i p.2) ^ 2
      = 144 * (a1Param F / 8) := by
    have hJ2 := (hF.J2_chaos2 hE).second_moment_eq hE
    have hcw : ∀ i j : Fin d, 12 * cw (J2 (gaussE d) F) [i, j] = ∑ q, T i q * T j q := by
      intro i j
      rw [hF.cw_J2_eq i j, ← mul_assoc, show (12 : ℝ) * (1 / 12 : ℝ) = 1 by norm_num, one_mul]
      simp_rw [Fintype.sum_prod_type]
      rfl
    rw [Fintype.sum_prod_type]
    trans ∑ i : Fin d, ∑ j : Fin d, (∑ q, T i q * T j q) ^ 2
    · trans ∑ q₁, ∑ q₂, ∑ i : Fin d, ∑ j : Fin d, (T i q₁ * T i q₂) * (T j q₁ * T j q₂)
      · refine Finset.sum_congr rfl fun q₁ _ ↦ Finset.sum_congr rfl fun q₂ _ ↦ ?_
        rw [sq, Finset.sum_mul]
        exact Finset.sum_congr rfl fun i _ ↦ Finset.mul_sum _ _ _
      · symm
        trans ∑ i : Fin d, ∑ j : Fin d, ∑ q₁, ∑ q₂, (T i q₁ * T i q₂) * (T j q₁ * T j q₂)
        · refine Finset.sum_congr rfl fun i _ ↦ Finset.sum_congr rfl fun j _ ↦ ?_
          rw [sq, Finset.sum_mul]
          refine Finset.sum_congr rfl fun q₁ _ ↦ ?_
          rw [Finset.mul_sum]
          exact Finset.sum_congr rfl fun q₂ _ ↦ by ring
        · exact sum_comm_2_2 _
    · simp_rw [← hcw, mul_pow, ← Finset.mul_sum]
      unfold a1Param
      linarith
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ
    (fun p : (Fin d × Fin d × Fin d) × (Fin d × Fin d × Fin d) ↦ ∑ i : Fin d, T i p.1 * T i p.2)
    (fun p : (Fin d × Fin d × Fin d) × (Fin d × Fin d × Fin d) ↦ Y p.1 * Y p.2)
  have hYY : (∑ p : (Fin d × Fin d × Fin d) × (Fin d × Fin d × Fin d), (Y p.1 * Y p.2) ^ 2)
      = (24 * eval x (tau3 F)) ^ 2 := by
    rw [Fintype.sum_prod_type]
    simp_rw [mul_pow, ← Finset.mul_sum, ← Finset.sum_mul, hY_sum]
    ring
  rw [hG_sum, hYY, Fintype.sum_prod_type] at hcs
  have ht3_nn : 0 ≤ eval x (tau3 F) := (tau_eval_nonneg F x).2.2
  have hrhs_nn : 0 ≤ 4 * om * eval x (tau3 F) := by positivity
  have hsq_fin : (eval x (gam (u3Poly F) (u3Poly F))) ^ 2 ≤ (4 * om * eval x (tau3 F)) ^ 2 := by
    rw [hw33, mul_pow]
    have h1 : 144 * (a1Param F / 8) * (24 * eval x (tau3 F)) ^ 2
        ≤ 144 * (4 * om ^ 2) * (24 * eval x (tau3 F)) ^ 2 :=
      mul_le_mul_of_nonneg_right (by linarith) (sq_nonneg _)
    linarith
  have habs : |eval x (gam (u3Poly F) (u3Poly F))| ≤ 4 * om * eval x (tau3 F) := by
    rw [← Real.sqrt_sq_eq_abs, ← Real.sqrt_sq hrhs_nn]
    exact Real.sqrt_le_sqrt hsq_fin
  exact (le_abs_self _).trans habs

lemma s3Val_sq_le {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
    {om : ℝ} (hom : 0 ≤ om) (hom_sq : a1Param F / 32 ≤ om ^ 2)
    (x : Fin d → ℝ) :
    (s3Val F x) ^ 2 ≤ 4 * om * eval x (tau1 F) * eval x (tau3 F) := by
  have hs : (s3Val F x) ^ 2 = (1 / 4 : ℝ) * (eval x (gam F (u3Poly F))) ^ 2 := by
    unfold s3Val
    calc ((1 / 2 : ℝ) * sgnR (eval x F) * eval x (gam F (u3Poly F))) ^ 2
        = (1 / 4 : ℝ) * (sgnR (eval x F)) ^ 2 * (eval x (gam F (u3Poly F))) ^ 2 := by ring
      _ = (1 / 4 : ℝ) * (eval x (gam F (u3Poly F))) ^ 2 := by rw [sgnR_sq, mul_one]
  rw [hs]
  have hcs : (eval x (gam F (u3Poly F))) ^ 2
      ≤ (4 * eval x (tau1 F)) * eval x (gam (u3Poly F) (u3Poly F)) := by
    unfold tau1 gam
    simp only [map_mul, eval_C, map_sum, ← sq, map_pow]
    exact (Finset.sum_mul_sq_le_sq_mul_sq Finset.univ
      (fun i : Fin d ↦ eval x (pderiv i F))
      (fun i : Fin d ↦ eval x (pderiv i (u3Poly F)))).trans_eq (by ring)
  have hw := w33_eval_le hF hom hom_sq x
  have ht1_nn : 0 ≤ 4 * eval x (tau1 F) := by linarith [(tau_eval_nonneg F x).1]
  have hm := hcs.trans (mul_le_mul_of_nonneg_left hw ht1_nn)
  linarith

end pointwise_cones

end

end Grothe.Chaos.Fourth
