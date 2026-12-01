import Grothe.Chaos.Fourth.WickGraphData

/-!
# Sharp moment inequalities for `Chaos2` and `Chaos4` from Wick multigraph contractions

This standalone module proves:
1. **Quadratic chaos (`Chaos2`) moment identities and bounds**:
   * `Chaos2.second_moment_eq`: `E (G ^ 2) = (1 / 2) * ∑ i, ∑ j, (cw G [i, j]) ^ 2`,
   * `Chaos2.third_moment_eq`: `E (G ^ 3) = ∑ i, ∑ j, ∑ k, cw G [i, j] * cw G [i, k] * cw G [j, k]`,
   * `Chaos2.abs_third_moment_sq_le`: `(E (G ^ 3)) ^ 2 ≤ 8 * (E (G ^ 2)) ^ 3`,
   * `Chaos2.fourth_moment_le_15`: `E (G ^ 4) ≤ 15 * (E (G ^ 2)) ^ 2`.
2. **Uniform 3-pair triangle Cauchy–Schwarz bound on 6-vertex 4-regular loopless multigraphs** and
   the **sharp fourth-chaos sixth-moment theorem**:
   * `gsum_phiC_six_abs_le`: `|gval E F es| ≤ (24 * E (F ^ 2)) ^ 3` for every 4-regular loopless
     multigraph `es : List (Fin 6 × Fin 6)`,
   * `Chaos4.sixth_moment_le_4464675`: `E (F ^ 6) ≤ 4464675 * (E (F ^ 2)) ^ 3` (attained at
     `He₄(X₁) / √24`).
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open MvPolynomial

namespace Grothe.Chaos.Fourth

noncomputable section

/-! ### Section 1: Generic `gsum` composition, Cauchy–Schwarz, and `normSqList` -/

section gsum_helpers

variable {ι : Type*} [Fintype ι] {N : ℕ}

omit [Fintype ι] in
lemma phiC_permInv (F : MvPolynomial ι ℝ) : PermInv (phiC (N := N) F) := fun w w' h ↦ by
  unfold phiC
  rw [Finset.prod_congr rfl fun v _ ↦ cw_perm F (h v)]

lemma gsum_append (φ : (Fin N → List ι) → ℝ) (L₁ L₂ : List (Fin N × Fin N))
    (w : Fin N → List ι) :
    gsum φ (L₁ ++ L₂) w = gsum (fun w' ↦ gsum φ L₂ w') L₁ w := by
  induction L₁ generalizing w with
  | nil => rfl
  | cons e L₁ ih =>
    simp only [List.cons_append, gsum_cons]
    exact Finset.sum_congr rfl fun j _ ↦ ih _

lemma gsum_nonneg {φ : (Fin N → List ι) → ℝ} (hφ : ∀ w, 0 ≤ φ w)
    (es : List (Fin N × Fin N)) (w : Fin N → List ι) : 0 ≤ gsum φ es w := by
  induction es generalizing w with
  | nil => exact hφ w
  | cons e es ih =>
    simp only [gsum_cons]
    exact Finset.sum_nonneg fun j _ ↦ ih _

lemma gsum_mono {φ ψ : (Fin N → List ι) → ℝ} (h : ∀ w, φ w ≤ ψ w)
    (es : List (Fin N × Fin N)) (w : Fin N → List ι) : gsum φ es w ≤ gsum ψ es w := by
  induction es generalizing w with
  | nil => exact h w
  | cons e es ih =>
    simp only [gsum_cons]
    exact Finset.sum_le_sum fun j _ ↦ ih _

/-- Cauchy–Schwarz for nested edge sums `gsum`. -/
lemma gsum_prod_sq_le (A B : (Fin N → List ι) → ℝ) (es : List (Fin N × Fin N))
    (w : Fin N → List ι) :
    (gsum (fun w' ↦ A w' * B w') es w) ^ 2
      ≤ gsum (fun w' ↦ (A w') ^ 2) es w * gsum (fun w' ↦ (B w') ^ 2) es w := by
  induction es generalizing w with
  | nil => simp only [gsum_nil]; exact le_of_eq (by ring)
  | cons e es ih =>
    simp only [gsum_cons]
    have h1 : (∑ j : ι, gsum (fun w' ↦ A w' * B w') es (addE e.1 e.2 j w)) ^ 2
        ≤ (∑ j : ι, |gsum (fun w' ↦ A w' * B w') es (addE e.1 e.2 j w)|) ^ 2 := by
      have habs := Finset.abs_sum_le_sum_abs (f := fun j : ι ↦
        gsum (fun w' ↦ A w' * B w') es (addE e.1 e.2 j w)) Finset.univ
      exact (sq_abs _).symm.trans_le (pow_le_pow_left₀ (abs_nonneg _) habs 2)
    have h2 : ∑ j : ι, |gsum (fun w' ↦ A w' * B w') es (addE e.1 e.2 j w)|
        ≤ ∑ j : ι, √(gsum (fun w' ↦ (A w') ^ 2) es (addE e.1 e.2 j w))
            * √(gsum (fun w' ↦ (B w') ^ 2) es (addE e.1 e.2 j w)) := by
      refine Finset.sum_le_sum fun j _ ↦ ?_
      have ha : 0 ≤ gsum (fun w' ↦ (A w') ^ 2) es (addE e.1 e.2 j w) :=
        gsum_nonneg (fun _ ↦ sq_nonneg _) _ _
      have hb : 0 ≤ gsum (fun w' ↦ (B w') ^ 2) es (addE e.1 e.2 j w) :=
        gsum_nonneg (fun _ ↦ sq_nonneg _) _ _
      rw [← Real.sqrt_mul ha, ← Real.sqrt_sq_eq_abs]
      exact Real.sqrt_le_sqrt (ih _)
    have h3 : (∑ j : ι, √(gsum (fun w' ↦ (A w') ^ 2) es (addE e.1 e.2 j w))
            * √(gsum (fun w' ↦ (B w') ^ 2) es (addE e.1 e.2 j w))) ^ 2
        ≤ (∑ j : ι, (√(gsum (fun w' ↦ (A w') ^ 2) es (addE e.1 e.2 j w))) ^ 2)
          * (∑ j : ι, (√(gsum (fun w' ↦ (B w') ^ 2) es (addE e.1 e.2 j w))) ^ 2) :=
      Finset.sum_mul_sq_le_sq_mul_sq Finset.univ _ _
    have h2sq : (∑ j : ι, |gsum (fun w' ↦ A w' * B w') es (addE e.1 e.2 j w)|) ^ 2
        ≤ (∑ j : ι, √(gsum (fun w' ↦ (A w') ^ 2) es (addE e.1 e.2 j w))
            * √(gsum (fun w' ↦ (B w') ^ 2) es (addE e.1 e.2 j w))) ^ 2 :=
      pow_le_pow_left₀ (Finset.sum_nonneg fun _ _ ↦ abs_nonneg _) h2 2
    refine (h1.trans (h2sq.trans h3)).trans_eq ?_
    congr 1 <;> refine Finset.sum_congr rfl fun j _ ↦
      Real.sq_sqrt (gsum_nonneg (fun _ ↦ sq_nonneg _) _ _)

end gsum_helpers

/-! ### Section 2: Quadratic chaos (`Chaos2`) moments -/

lemma cw2_symm {ι : Type*} (F : MvPolynomial ι ℝ) (i j : ι) : cw F [i, j] = cw F [j, i] :=
  cw_perm F (List.Perm.swap j i [])

section chaos2_moments

variable {ι : Type*} [Fintype ι] [DecidableEq ι] {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ}
  (hE : IsGaussianExpectation E) {G : MvPolynomial ι ℝ} (hG : Chaos2 G)
include hE hG

theorem Chaos2.second_moment_eq :
    E (G ^ 2) = (1 / 2 : ℝ) * ∑ i : ι, ∑ j : ι, (cw G [i, j]) ^ 2 := by
  rw [wg2_2_moment hE hG, gval_full2 hE hG wg2_2_2 (by decide)]
  unfold wg2_2_2
  simp only [gsum_cons, gsum_nil, phiC, Fin.prod_univ_two]
  congr 1
  refine Finset.sum_congr rfl fun j₁ _ ↦ Finset.sum_congr rfl fun j₂ _ ↦ ?_
  have h0 : addE (0 : Fin 2) 1 j₂ (addE 0 1 j₁ fun _ ↦ []) 0 = [j₂, j₁] := rfl
  have h1 : addE (0 : Fin 2) 1 j₂ (addE 0 1 j₁ fun _ ↦ []) 1 = [j₂, j₁] := rfl
  rw [h0, h1, cw2_symm G j₂ j₁]
  ring

theorem Chaos2.third_moment_eq :
    E (G ^ 3) = ∑ i : ι, ∑ j : ι, ∑ k : ι, cw G [i, j] * cw G [i, k] * cw G [j, k] := by
  rw [wg2_3_moment hE hG, one_mul, gval_full2 hE hG wg2_3_4 (by decide)]
  unfold wg2_3_4
  simp only [gsum_cons, gsum_nil, phiC, Fin.prod_univ_three]
  refine Finset.sum_congr rfl fun i _ ↦ Finset.sum_congr rfl fun j _ ↦
    Finset.sum_congr rfl fun k _ ↦ ?_
  have h0 : addE (1 : Fin 3) 2 k (addE 0 2 j (addE 0 1 i fun _ ↦ [])) 0 = [j, i] := rfl
  have h1 : addE (1 : Fin 3) 2 k (addE 0 2 j (addE 0 1 i fun _ ↦ [])) 1 = [k, i] := rfl
  have h2 : addE (1 : Fin 3) 2 k (addE 0 2 j (addE 0 1 i fun _ ↦ [])) 2 = [k, j] := rfl
  rw [h0, h1, h2, cw2_symm G j i, cw2_symm G k i, cw2_symm G k j]

theorem Chaos2.third_moment_sq_le :
    (E (G ^ 3)) ^ 2 ≤ 8 * (E (G ^ 2)) ^ 3 := by
  set S2 : ℝ := ∑ i : ι, ∑ j : ι, (cw G [i, j]) ^ 2
  have hS2_nn : 0 ≤ S2 := Finset.sum_nonneg fun _ _ ↦ Finset.sum_nonneg fun _ _ ↦ sq_nonneg _
  have hEG2 : E (G ^ 2) = (1 / 2 : ℝ) * S2 := hG.second_moment_eq hE
  rw [hG.third_moment_eq hE, hEG2]
  have hre : (∑ i : ι, ∑ j : ι, ∑ k : ι, cw G [i, j] * cw G [i, k] * cw G [j, k])
      = ∑ p : ι × ι, cw G [p.1, p.2] * (∑ i : ι, cw G [i, p.1] * cw G [i, p.2]) := by
    rw [Fintype.sum_prod_type]
    conv_lhs => rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun j _ ↦ ?_
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun k _ ↦ ?_
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun i _ ↦ by ring
  rw [hre]
  have hcs1 := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ
    (fun p : ι × ι ↦ cw G [p.1, p.2])
    (fun p : ι × ι ↦ ∑ i : ι, cw G [i, p.1] * cw G [i, p.2])
  have hp1 : (∑ p : ι × ι, (cw G [p.1, p.2]) ^ 2) = S2 := Fintype.sum_prod_type _
  have hp2 : ∑ p : ι × ι, (∑ i : ι, cw G [i, p.1] * cw G [i, p.2]) ^ 2 ≤ S2 ^ 2 := by
    rw [Fintype.sum_prod_type]
    have hle : ∀ j k : ι, (∑ i : ι, cw G [i, j] * cw G [i, k]) ^ 2
        ≤ (∑ i : ι, (cw G [i, j]) ^ 2) * (∑ i : ι, (cw G [i, k]) ^ 2) :=
      fun j k ↦ Finset.sum_mul_sq_le_sq_mul_sq Finset.univ _ _
    refine (Finset.sum_le_sum fun j _ ↦ Finset.sum_le_sum fun k _ ↦ hle j k).trans_eq ?_
    have hsym : ∀ u : ι, (∑ i : ι, (cw G [i, u]) ^ 2) = ∑ i : ι, (cw G [u, i]) ^ 2 :=
      fun u ↦ Finset.sum_congr rfl fun i _ ↦ by rw [cw2_symm]
    simp_rw [hsym, ← Finset.mul_sum, ← Finset.sum_mul]
    ring
  have hcomb : (∑ p : ι × ι, cw G [p.1, p.2] * ∑ i : ι, cw G [i, p.1] * cw G [i, p.2]) ^ 2
      ≤ S2 * S2 ^ 2 := by
    rw [hp1] at hcs1
    exact hcs1.trans (mul_le_mul_of_nonneg_left hp2 hS2_nn)
  linarith

theorem Chaos2.fourth_moment_le_15 :
    E (G ^ 4) ≤ 15 * (E (G ^ 2)) ^ 2 := by
  set S2 : ℝ := ∑ i : ι, ∑ j : ι, (cw G [i, j]) ^ 2
  have hEG2 : E (G ^ 2) = (1 / 2 : ℝ) * S2 := hG.second_moment_eq hE
  rw [wg2_4_moment hE hG, gval_full2 hE hG wg2_4_7 (by decide),
    gval_full2 hE hG wg2_4_8 (by decide), hEG2]
  have h7 : gsum (phiC G) wg2_4_7 (fun _ ↦ []) = S2 ^ 2 := by
    unfold wg2_4_7
    simp only [gsum_cons, gsum_nil, phiC, Fin.prod_univ_four]
    have hinner : ∀ i₁ i₂ j₁ j₂ : ι,
        cw G (addE (2 : Fin 4) 3 j₂ (addE 2 3 j₁ (addE 0 1 i₂ (addE 0 1 i₁ fun _ ↦ []))) 0)
          * cw G (addE (2 : Fin 4) 3 j₂ (addE 2 3 j₁ (addE 0 1 i₂ (addE 0 1 i₁ fun _ ↦ []))) 1)
          * cw G (addE (2 : Fin 4) 3 j₂ (addE 2 3 j₁ (addE 0 1 i₂ (addE 0 1 i₁ fun _ ↦ []))) 2)
          * cw G (addE (2 : Fin 4) 3 j₂ (addE 2 3 j₁ (addE 0 1 i₂ (addE 0 1 i₁ fun _ ↦ []))) 3)
        = (cw G [i₁, i₂]) ^ 2 * (cw G [j₁, j₂]) ^ 2 := fun i₁ i₂ j₁ j₂ ↦ by
      change cw G [i₂, i₁] * cw G [i₂, i₁] * cw G [j₂, j₁] * cw G [j₂, j₁] = _
      rw [cw2_symm G i₂ i₁, cw2_symm G j₂ j₁]; ring
    simp_rw [hinner, ← Finset.mul_sum, ← Finset.sum_mul]
    ring
  have h8 : gsum (phiC G) wg2_4_8 (fun _ ↦ []) ≤ S2 ^ 2 := by
    unfold wg2_4_8
    simp only [gsum_cons, gsum_nil, phiC, Fin.prod_univ_four]
    have hinner : ∀ i₁ i₂ j₁ j₂ : ι,
        cw G (addE (2 : Fin 4) 3 j₂ (addE 1 3 j₁ (addE 0 2 i₂ (addE 0 1 i₁ fun _ ↦ []))) 0)
          * cw G (addE (2 : Fin 4) 3 j₂ (addE 1 3 j₁ (addE 0 2 i₂ (addE 0 1 i₁ fun _ ↦ []))) 1)
          * cw G (addE (2 : Fin 4) 3 j₂ (addE 1 3 j₁ (addE 0 2 i₂ (addE 0 1 i₁ fun _ ↦ []))) 2)
          * cw G (addE (2 : Fin 4) 3 j₂ (addE 1 3 j₁ (addE 0 2 i₂ (addE 0 1 i₁ fun _ ↦ []))) 3)
        = (cw G [i₁, i₂] * cw G [j₁, j₂]) * (cw G [i₁, j₁] * cw G [i₂, j₂]) :=
      fun i₁ i₂ j₁ j₂ ↦ by
        change cw G [i₂, i₁] * cw G [j₁, i₁] * cw G [j₂, i₂] * cw G [j₂, j₁] = _
        rw [cw2_symm G i₂ i₁, cw2_symm G j₁ i₁, cw2_symm G j₂ i₂, cw2_symm G j₂ j₁]
        ring
    simp_rw [hinner]
    have hre : (∑ i₁ : ι, ∑ i₂ : ι, ∑ j₁ : ι, ∑ j₂ : ι,
          (cw G [i₁, i₂] * cw G [j₁, j₂]) * (cw G [i₁, j₁] * cw G [i₂, j₂]))
        = ∑ i₂ : ι, ∑ j₁ : ι, (∑ i₁ : ι, cw G [i₁, i₂] * cw G [i₁, j₁])
            * (∑ j₂ : ι, cw G [j₁, j₂] * cw G [i₂, j₂]) := by
      conv_lhs => rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun i₂ _ ↦ ?_
      conv_lhs => rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun j₁ _ ↦ ?_
      simp_rw [Finset.sum_mul, Finset.mul_sum]
      exact Finset.sum_congr rfl fun i₁ _ ↦ Finset.sum_congr rfl fun j₂ _ ↦ by ring
    rw [hre]
    have hsq : ∀ i₂ j₁ : ι,
        (∑ i₁ : ι, cw G [i₁, i₂] * cw G [i₁, j₁]) * (∑ j₂ : ι, cw G [j₁, j₂] * cw G [i₂, j₂])
        ≤ (∑ i₁ : ι, (cw G [i₁, i₂]) ^ 2) * (∑ i₁ : ι, (cw G [i₁, j₁]) ^ 2) := fun i₂ j₁ ↦ by
      have heq : (∑ j₂ : ι, cw G [j₁, j₂] * cw G [i₂, j₂])
          = ∑ i₁ : ι, cw G [i₁, i₂] * cw G [i₁, j₁] :=
        Finset.sum_congr rfl fun u _ ↦ by rw [cw2_symm G j₁ u, cw2_symm G i₂ u, mul_comm]
      rw [heq, ← sq]
      exact Finset.sum_mul_sq_le_sq_mul_sq Finset.univ _ _
    refine (Finset.sum_le_sum fun i₂ _ ↦ Finset.sum_le_sum fun j₁ _ ↦ hsq i₂ j₁).trans_eq ?_
    have hsym : ∀ u : ι, (∑ i : ι, (cw G [i, u]) ^ 2) = ∑ i : ι, (cw G [u, i]) ^ 2 :=
      fun u ↦ Finset.sum_congr rfl fun i _ ↦ by rw [cw2_symm]
    simp_rw [hsym, ← Finset.mul_sum, ← Finset.sum_mul]
    ring
  rw [h7]
  linarith

end chaos2_moments

/-! ### Section 3: Nonnegativity of `E ((J2 E F) ^ 3)` for `Chaos4 F` -/

section j2_third_nonneg

variable {ι : Type*} [Fintype ι] [DecidableEq ι] {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ}
  (hE : IsGaussianExpectation E) {F : MvPolynomial ι ℝ} (hF : Chaos4 F)
include hE hF

theorem Chaos4.J2_third_moment_nonneg : 0 ≤ E ((J2 E F) ^ 3) := by
  have hJ2 : Chaos2 (J2 E F) := hF.J2_chaos2 hE
  rw [hJ2.third_moment_eq hE]
  choose t ht using hF.quartic
  set T : ι → ι × ι × ι → ℝ := fun i p ↦ t i p.2.2 p.2.1 p.1
  have hcw : ∀ j k : ι, cw (J2 E F) [j, k]
      = (1 / 12 : ℝ) * ∑ p : ι × ι × ι, T j p * T k p := fun j k ↦ by
    unfold cw
    simp only [dw_cons, dw_nil]
    have hsum : pderiv j (pderiv k (J2 E F))
        = C ((1 / 12 : ℝ) * ∑ c, ∑ b, ∑ a, t j a b c * t k a b c) := by
      unfold J2 tau3 gam3 gam
      rw [map_sub, pderiv_C, sub_zero, pderiv_C_mul, pderiv_C_mul]
      have hs : pderiv j (pderiv k (∑ c, ∑ b, ∑ a,
            pderiv a (pderiv b (pderiv c F)) * pderiv a (pderiv b (pderiv c F))))
          = C (2 * ∑ c, ∑ b, ∑ a, t j a b c * t k a b c) := by
        simp only [map_sum, pderiv_mul, map_add, ht, pderiv_C, zero_mul, mul_zero, add_zero,
          zero_add, ← map_mul, Finset.mul_sum]
        refine Finset.sum_congr rfl fun c _ ↦ Finset.sum_congr rfl fun b _ ↦
          Finset.sum_congr rfl fun a _ ↦ ?_
        rw [← C_add]; congr 1; ring
      rw [hs, ← C_mul]; congr 1; ring
    rw [hsum, constantCoeff_C]
    congr 1
    rw [Fintype.sum_prod_type]
    simp_rw [Fintype.sum_prod_type]
    rfl
  refine Finset.sum_nonneg fun i _ ↦ ?_
  have hi : (∑ j : ι, ∑ k : ι, cw (J2 E F) [i, j] * cw (J2 E F) [i, k] * cw (J2 E F) [j, k])
      = (1 / 12 : ℝ) * ∑ p : ι × ι × ι, (∑ j : ι, cw (J2 E F) [i, j] * T j p) ^ 2 := by
    conv_lhs =>
      arg 2; ext j; arg 2; ext k
      rw [hcw j k]
    simp_rw [mul_left_comm _ (1 / 12 : ℝ), ← Finset.mul_sum]
    congr 1
    trans ∑ j : ι, ∑ p : ι × ι × ι, ∑ k : ι,
        cw (J2 E F) [i, j] * cw (J2 E F) [i, k] * (T j p * T k p)
    · refine Finset.sum_congr rfl fun j _ ↦ ?_
      simp_rw [Finset.mul_sum]
      exact Finset.sum_comm
    · rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun p _ ↦ ?_
      rw [sq, Finset.sum_mul]
      refine Finset.sum_congr rfl fun j _ ↦ ?_
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun k _ ↦ by ring
  rw [hi]
  exact mul_nonneg (by norm_num) (Finset.sum_nonneg fun _ _ ↦ sq_nonneg _)

end j2_third_nonneg

/-! ### Section 4: Uniform 3-pair triangle Cauchy–Schwarz and sharp sixth moment -/

section sixth_moment

variable {ι : Type*} [Fintype ι]

def normSqList (F : MvPolynomial ι ℝ) : ℕ → List ι → ℝ
  | 0, u => (cw F u) ^ 2
  | k + 1, u => ∑ j : ι, normSqList F k (j :: u)

@[simp] lemma normSqList_zero (F : MvPolynomial ι ℝ) (u : List ι) :
    normSqList F 0 u = (cw F u) ^ 2 := rfl

@[simp] lemma normSqList_succ (F : MvPolynomial ι ℝ) (k : ℕ) (u : List ι) :
    normSqList F (k + 1) u = ∑ j : ι, normSqList F k (j :: u) := rfl

lemma normSqList_nonneg (F : MvPolynomial ι ℝ) (k : ℕ) (u : List ι) :
    0 ≤ normSqList F k u := by
  induction k generalizing u with
  | zero => exact sq_nonneg _
  | succ k ih => exact Finset.sum_nonneg fun j _ ↦ ih (j :: u)

lemma normSqList_perm (F : MvPolynomial ι ℝ) (k : ℕ) {u u' : List ι} (h : u.Perm u') :
    normSqList F k u = normSqList F k u' := by
  induction k generalizing u u' with
  | zero => simp only [normSqList_zero, cw_perm F h]
  | succ k ih =>
    simp only [normSqList_succ]
    exact Finset.sum_congr rfl fun j _ ↦ ih (h.cons j)

lemma normSqList_four_eq [DecidableEq ι] {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ}
    (hE : IsGaussianExpectation E) {F : MvPolynomial ι ℝ} (hF : Chaos4 F) :
    normSqList F 4 [] = 24 * E (F ^ 2) := by
  have hm := wg4_2_moment hE hF
  rw [gval_full4 hE hF wg4_2_4 (by decide)] at hm
  have hg : gsum (phiC F) wg4_2_4 (fun _ ↦ []) = normSqList F 4 [] := by
    unfold wg4_2_4
    simp only [gsum_cons, gsum_nil, phiC, Fin.prod_univ_two, normSqList_succ, normSqList_zero]
    refine Finset.sum_congr rfl fun j₁ _ ↦ Finset.sum_congr rfl fun j₂ _ ↦
      Finset.sum_congr rfl fun j₃ _ ↦ Finset.sum_congr rfl fun j₄ _ ↦ ?_
    change cw F [j₄, j₃, j₂, j₁] * cw F [j₄, j₃, j₂, j₁] = (cw F [j₄, j₃, j₂, j₁]) ^ 2
    ring
  rw [hg] at hm
  linarith

/-- Pair index `v / 2 ∈ Fin 3` grouping `Fin 6` into `{0, 1}`, `{2, 3}`, `{4, 5}`. -/
def pairIdx (v : Fin 6) : Fin 3 := ⟨v.1 / 2, by omega⟩

def pairV0 (r : Fin 3) : Fin 6 := ⟨2 * r.1, by omega⟩
def pairV1 (r : Fin 3) : Fin 6 := ⟨2 * r.1 + 1, by omega⟩

def btwPair (r s : Fin 3) (e : Fin 6 × Fin 6) : Bool :=
  (pairIdx e.1 == r && pairIdx e.2 == s) || (pairIdx e.1 == s && pairIdx e.2 == r)

def inPairAll (e : Fin 6 × Fin 6) : Bool :=
  pairIdx e.1 == pairIdx e.2

lemma edge_trichotomy (e : Fin 6 × Fin 6) :
    (if btwPair 1 2 e then 1 else 0) + (if btwPair 0 2 e then 1 else 0)
      + (if btwPair 0 1 e then 1 else 0) + (if inPairAll e then 1 else 0) = 1 := by
  revert e
  decide

lemma perm_four_partition (es : List (Fin 6 × Fin 6)) :
    es.Perm (es.filter (btwPair 1 2) ++ es.filter (btwPair 0 2)
      ++ es.filter (btwPair 0 1) ++ es.filter inPairAll) := by
  rw [List.perm_iff_count]
  intro e
  simp only [List.count_append]
  induction es with
  | nil => simp
  | cons x xs ih =>
    have hx := edge_trichotomy x
    simp only [List.filter_cons]
    by_cases hxe : x = e
    · subst hxe
      rcases Bool.eq_false_or_eq_true (btwPair 1 2 x) with h1 | h1 <;>
      rcases Bool.eq_false_or_eq_true (btwPair 0 2 x) with h2 | h2 <;>
      rcases Bool.eq_false_or_eq_true (btwPair 0 1 x) with h3 | h3 <;>
      rcases Bool.eq_false_or_eq_true (inPairAll x) with h4 | h4 <;>
      simp only [h1, h2, h3, h4, Bool.false_eq_true, ↓reduceIte, List.count_cons_self] at hx ⊢ <;>
      omega
    · have hne : (x == e) = false := beq_false_of_ne hxe
      rcases Bool.eq_false_or_eq_true (btwPair 1 2 x) with h1 | h1 <;>
      rcases Bool.eq_false_or_eq_true (btwPair 0 2 x) with h2 | h2 <;>
      rcases Bool.eq_false_or_eq_true (btwPair 0 1 x) with h3 | h3 <;>
      rcases Bool.eq_false_or_eq_true (inPairAll x) with h4 | h4 <;>
      simp only [h1, h2, h3, h4, Bool.false_eq_true, ↓reduceIte, List.count_cons, hne] at hx ⊢ <;>
      omega

/-- Internal pair sum on `{2r, 2r + 1}` along internal edges `es`. -/
def pairFactor (F : MvPolynomial ι ℝ) (r : Fin 3) :
    List (Fin 6 × Fin 6) → (Fin 6 → List ι) → ℝ
  | [], w => cw F (w (pairV0 r)) * cw F (w (pairV1 r))
  | e :: es, w =>
    if pairIdx e.1 = r then ∑ j : ι, pairFactor F r es (addE e.1 e.2 j w)
    else pairFactor F r es w

omit [Fintype ι] in
lemma addE_eq_of_pairIdx_ne {a b : Fin 6} {r : Fin 3} (ha : pairIdx a ≠ r) (hb : pairIdx b ≠ r)
    (j : ι) (w : Fin 6 → List ι) (v : Fin 6) (hv : pairIdx v = r) :
    addE a b j w v = w v := by
  have hva : v ≠ a := fun h ↦ ha (h ▸ hv)
  have hvb : v ≠ b := fun h ↦ hb (h ▸ hv)
  simp [addE, hva, hvb]

lemma pairFactor_congr_pair (F : MvPolynomial ι ℝ) (r : Fin 3) (es : List (Fin 6 × Fin 6))
    {w w' : Fin 6 → List ι}
    (h0 : w (pairV0 r) = w' (pairV0 r)) (h1 : w (pairV1 r) = w' (pairV1 r)) :
    pairFactor F r es w = pairFactor F r es w' := by
  induction es generalizing w w' with
  | nil => simp [pairFactor, h0, h1]
  | cons e es ih =>
    simp only [pairFactor]
    split_ifs with he
    · refine Finset.sum_congr rfl fun j _ ↦ ih ?_ ?_
      · simp [addE, h0]
      · simp [addE, h1]
    · exact ih h0 h1

lemma gsum_inPair_eq_prod (F : MvPolynomial ι ℝ) (es : List (Fin 6 × Fin 6))
    (hin : ∀ e ∈ es, inPairAll e = true) (w : Fin 6 → List ι) :
    gsum (phiC F) es w
      = pairFactor F 0 es w * pairFactor F 1 es w * pairFactor F 2 es w := by
  induction es generalizing w with
  | nil =>
    simp only [gsum_nil, pairFactor, phiC, Fin.prod_univ_six]
    change cw F (w 0) * cw F (w 1) * cw F (w 2) * cw F (w 3) * cw F (w 4) * cw F (w 5)
      = (cw F (w 0) * cw F (w 1)) * (cw F (w 2) * cw F (w 3)) * (cw F (w 4) * cw F (w 5))
    ring
  | cons e es ih =>
    have he : pairIdx e.1 = pairIdx e.2 := by
      simpa [inPairAll] using hin e List.mem_cons_self
    have hes : ∀ x ∈ es, inPairAll x = true := fun x hx ↦ hin x (List.mem_cons_of_mem e hx)
    simp only [gsum_cons, Finset.sum_congr rfl fun j _ ↦ ih hes (addE e.1 e.2 j w), pairFactor]
    have hr : pairIdx e.1 = 0 ∨ pairIdx e.1 = 1 ∨ pairIdx e.1 = 2 := by
      rcases pairIdx e.1 with ⟨v, hv⟩; omega
    have hp0 : ∀ r : Fin 3, pairIdx (pairV0 r) = r := by intro r; revert r; decide
    have hp1 : ∀ r : Fin 3, pairIdx (pairV1 r) = r := by intro r; revert r; decide
    rcases hr with h0 | h1 | h2
    · have hne1 : pairIdx e.1 ≠ 1 := by rw [h0]; decide
      have hne2 : pairIdx e.1 ≠ 2 := by rw [h0]; decide
      have hne1' : pairIdx e.2 ≠ 1 := he ▸ hne1
      have hne2' : pairIdx e.2 ≠ 2 := he ▸ hne2
      rw [ite_eq_left h0, ite_eq_right hne1, ite_eq_right hne2]
      have hc : ∀ j : ι,
          pairFactor F 1 es (addE e.1 e.2 j w) = pairFactor F 1 es w ∧
          pairFactor F 2 es (addE e.1 e.2 j w) = pairFactor F 2 es w := fun j ↦
        ⟨pairFactor_congr_pair F 1 es (addE_eq_of_pairIdx_ne hne1 hne1' j w _ (hp0 1))
          (addE_eq_of_pairIdx_ne hne1 hne1' j w _ (hp1 1)),
         pairFactor_congr_pair F 2 es (addE_eq_of_pairIdx_ne hne2 hne2' j w _ (hp0 2))
          (addE_eq_of_pairIdx_ne hne2 hne2' j w _ (hp1 2))⟩
      calc ∑ j : ι, pairFactor F 0 es (addE e.1 e.2 j w)
              * pairFactor F 1 es (addE e.1 e.2 j w) * pairFactor F 2 es (addE e.1 e.2 j w)
          = ∑ j : ι, pairFactor F 0 es (addE e.1 e.2 j w)
              * (pairFactor F 1 es w * pairFactor F 2 es w) :=
            Finset.sum_congr rfl fun j _ ↦ by rw [(hc j).1, (hc j).2]; ring
        _ = (∑ j : ι, pairFactor F 0 es (addE e.1 e.2 j w))
              * pairFactor F 1 es w * pairFactor F 2 es w := by
            rw [← Finset.sum_mul]; ring
    · have hne0 : pairIdx e.1 ≠ 0 := by rw [h1]; decide
      have hne2 : pairIdx e.1 ≠ 2 := by rw [h1]; decide
      have hne0' : pairIdx e.2 ≠ 0 := he ▸ hne0
      have hne2' : pairIdx e.2 ≠ 2 := he ▸ hne2
      rw [ite_eq_right hne0, ite_eq_left h1, ite_eq_right hne2]
      have hc : ∀ j : ι,
          pairFactor F 0 es (addE e.1 e.2 j w) = pairFactor F 0 es w ∧
          pairFactor F 2 es (addE e.1 e.2 j w) = pairFactor F 2 es w := fun j ↦
        ⟨pairFactor_congr_pair F 0 es (addE_eq_of_pairIdx_ne hne0 hne0' j w _ (hp0 0))
          (addE_eq_of_pairIdx_ne hne0 hne0' j w _ (hp1 0)),
         pairFactor_congr_pair F 2 es (addE_eq_of_pairIdx_ne hne2 hne2' j w _ (hp0 2))
          (addE_eq_of_pairIdx_ne hne2 hne2' j w _ (hp1 2))⟩
      calc ∑ j : ι, pairFactor F 0 es (addE e.1 e.2 j w)
              * pairFactor F 1 es (addE e.1 e.2 j w) * pairFactor F 2 es (addE e.1 e.2 j w)
          = ∑ j : ι, pairFactor F 1 es (addE e.1 e.2 j w)
              * (pairFactor F 0 es w * pairFactor F 2 es w) :=
            Finset.sum_congr rfl fun j _ ↦ by rw [(hc j).1, (hc j).2]; ring
        _ = pairFactor F 0 es w * (∑ j : ι, pairFactor F 1 es (addE e.1 e.2 j w))
              * pairFactor F 2 es w := by
            rw [← Finset.sum_mul]; ring
    · have hne0 : pairIdx e.1 ≠ 0 := by rw [h2]; decide
      have hne1 : pairIdx e.1 ≠ 1 := by rw [h2]; decide
      have hne0' : pairIdx e.2 ≠ 0 := he ▸ hne0
      have hne1' : pairIdx e.2 ≠ 1 := he ▸ hne1
      rw [ite_eq_right hne0, ite_eq_right hne1, ite_eq_left h2]
      have hc : ∀ j : ι,
          pairFactor F 0 es (addE e.1 e.2 j w) = pairFactor F 0 es w ∧
          pairFactor F 1 es (addE e.1 e.2 j w) = pairFactor F 1 es w := fun j ↦
        ⟨pairFactor_congr_pair F 0 es (addE_eq_of_pairIdx_ne hne0 hne0' j w _ (hp0 0))
          (addE_eq_of_pairIdx_ne hne0 hne0' j w _ (hp1 0)),
         pairFactor_congr_pair F 1 es (addE_eq_of_pairIdx_ne hne1 hne1' j w _ (hp0 1))
          (addE_eq_of_pairIdx_ne hne1 hne1' j w _ (hp1 1))⟩
      calc ∑ j : ι, pairFactor F 0 es (addE e.1 e.2 j w)
              * pairFactor F 1 es (addE e.1 e.2 j w) * pairFactor F 2 es (addE e.1 e.2 j w)
          = ∑ j : ι, pairFactor F 2 es (addE e.1 e.2 j w)
              * (pairFactor F 0 es w * pairFactor F 1 es w) :=
            Finset.sum_congr rfl fun j _ ↦ by rw [(hc j).1, (hc j).2]; ring
        _ = pairFactor F 0 es w * pairFactor F 1 es w
              * (∑ j : ι, pairFactor F 2 es (addE e.1 e.2 j w)) := by
            rw [← Finset.sum_mul]; ring

lemma pairIdx_pairV0 (r : Fin 3) : pairIdx (pairV0 r) = r := by revert r; decide

lemma pairIdx_pairV1 (r : Fin 3) : pairIdx (pairV1 r) = r := by revert r; decide

lemma pairV0_ne_pairV1 (r : Fin 3) : pairV0 r ≠ pairV1 r := by revert r; decide

lemma pair_internal_cases {e : Fin 6 × Fin 6} {r : Fin 3}
    (h1 : pairIdx e.1 = r) (h2 : pairIdx e.2 = r) (hne : e.1 ≠ e.2) :
    (e.1 = pairV0 r ∧ e.2 = pairV1 r) ∨ (e.1 = pairV1 r ∧ e.2 = pairV0 r) := by
  revert e r h1 h2 hne
  decide

lemma pairFactor_sq_le (F : MvPolynomial ι ℝ) (r : Fin 3) (es : List (Fin 6 × Fin 6))
    (hin : ∀ e ∈ es, inPairAll e = true) (hloop : ∀ e ∈ es, e.1 ≠ e.2) (w : Fin 6 → List ι) :
    (pairFactor F r es w) ^ 2
      ≤ normSqList F (degE es (pairV0 r)) (w (pairV0 r))
        * normSqList F (degE es (pairV1 r)) (w (pairV1 r)) := by
  induction es generalizing w with
  | nil =>
    simp only [pairFactor, degE_nil, normSqList_zero]
    exact le_of_eq (by ring)
  | cons e es ih =>
    have he_in : pairIdx e.1 = pairIdx e.2 := by simpa [inPairAll] using hin e List.mem_cons_self
    have hes_in : ∀ x ∈ es, inPairAll x = true := fun x hx ↦ hin x (List.mem_cons_of_mem e hx)
    have hes_lp : ∀ x ∈ es, x.1 ≠ x.2 := fun x hx ↦ hloop x (List.mem_cons_of_mem e hx)
    have hp0 := pairIdx_pairV0 r
    have hp1 := pairIdx_pairV1 r
    have hv01 := pairV0_ne_pairV1 r
    simp only [pairFactor]
    split_ifs with hr
    · have hcases := pair_internal_cases hr (he_in ▸ hr) (hloop e List.mem_cons_self)
      have hd0 : degE (e :: es) (pairV0 r) = degE es (pairV0 r) + 1 := by
        rw [degE_cons]
        rcases hcases with ⟨ha, hb⟩ | ⟨ha, hb⟩
        · rw [ha, hb, ite_eq_left rfl, ite_eq_right hv01.symm]
        · rw [ha, hb, ite_eq_right hv01.symm, ite_eq_left rfl]
      have hd1 : degE (e :: es) (pairV1 r) = degE es (pairV1 r) + 1 := by
        rw [degE_cons]
        rcases hcases with ⟨ha, hb⟩ | ⟨ha, hb⟩
        · rw [ha, hb, ite_eq_right hv01, ite_eq_left rfl]
        · rw [ha, hb, ite_eq_left rfl, ite_eq_right hv01]
      rw [hd0, hd1, normSqList_succ, normSqList_succ]
      have hstep : ∀ j : ι, (pairFactor F r es (addE e.1 e.2 j w)) ^ 2
          ≤ normSqList F (degE es (pairV0 r)) (j :: w (pairV0 r))
            * normSqList F (degE es (pairV1 r)) (j :: w (pairV1 r)) := fun j ↦ by
        refine (ih hes_in hes_lp (addE e.1 e.2 j w)).trans_eq ?_
        rcases hcases with ⟨ha, hb⟩ | ⟨ha, hb⟩
        · simp [addE, ha, hb, hv01, hv01.symm]
        · simp [addE, ha, hb, hv01, hv01.symm]
      have h1 : (∑ j : ι, pairFactor F r es (addE e.1 e.2 j w)) ^ 2
          ≤ (∑ j : ι, |pairFactor F r es (addE e.1 e.2 j w)|) ^ 2 := by
        have habs := Finset.abs_sum_le_sum_abs
          (f := fun j : ι ↦ pairFactor F r es (addE e.1 e.2 j w)) Finset.univ
        exact (sq_abs _).symm.trans_le (pow_le_pow_left₀ (abs_nonneg _) habs 2)
      have h2 : ∑ j : ι, |pairFactor F r es (addE e.1 e.2 j w)|
          ≤ ∑ j : ι, √(normSqList F (degE es (pairV0 r)) (j :: w (pairV0 r)))
              * √(normSqList F (degE es (pairV1 r)) (j :: w (pairV1 r))) := by
        refine Finset.sum_le_sum fun j _ ↦ ?_
        rw [← Real.sqrt_mul (normSqList_nonneg _ _ _), ← Real.sqrt_sq_eq_abs]
        exact Real.sqrt_le_sqrt (hstep j)
      have h2sq : (∑ j : ι, |pairFactor F r es (addE e.1 e.2 j w)|) ^ 2
          ≤ (∑ j : ι, √(normSqList F (degE es (pairV0 r)) (j :: w (pairV0 r)))
              * √(normSqList F (degE es (pairV1 r)) (j :: w (pairV1 r)))) ^ 2 :=
        pow_le_pow_left₀ (Finset.sum_nonneg fun _ _ ↦ abs_nonneg _) h2 2
      have h3 := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ
        (fun j : ι ↦ √(normSqList F (degE es (pairV0 r)) (j :: w (pairV0 r))))
        (fun j : ι ↦ √(normSqList F (degE es (pairV1 r)) (j :: w (pairV1 r))))
      refine (h1.trans (h2sq.trans h3)).trans_eq ?_
      congr 1 <;> refine Finset.sum_congr rfl fun j _ ↦ Real.sq_sqrt (normSqList_nonneg _ _ _)
    · have hr2 : pairIdx e.2 ≠ r := he_in ▸ hr
      have hd0 : degE (e :: es) (pairV0 r) = degE es (pairV0 r) := by
        rw [degE_cons]
        have hne1 : e.1 ≠ pairV0 r := fun h ↦ hr (h ▸ hp0)
        have hne2 : e.2 ≠ pairV0 r := fun h ↦ hr2 (h ▸ hp0)
        simp [hne1, hne2]
      have hd1 : degE (e :: es) (pairV1 r) = degE es (pairV1 r) := by
        rw [degE_cons]
        have hne1 : e.1 ≠ pairV1 r := fun h ↦ hr (h ▸ hp1)
        have hne2 : e.2 ≠ pairV1 r := fun h ↦ hr2 (h ▸ hp1)
        simp [hne1, hne2]
      rw [hd0, hd1]
      exact ih hes_in hes_lp w

/-- Pulling a pair-only factor outside `gsum` over edges disjoint from `{2r, 2r + 1}`. -/
lemma gsum_pull_pair {A B : (Fin 6 → List ι) → ℝ} (r : Fin 3)
    (hA : ∀ w w' : Fin 6 → List ι,
      w (pairV0 r) = w' (pairV0 r) → w (pairV1 r) = w' (pairV1 r) → A w = A w')
    (L : List (Fin 6 × Fin 6)) (hdisj : ∀ e ∈ L, pairIdx e.1 ≠ r ∧ pairIdx e.2 ≠ r)
    (w : Fin 6 → List ι) :
    gsum (fun w' ↦ A w' * B w') L w = A w * gsum B L w := by
  have hp0 := pairIdx_pairV0 r
  have hp1 := pairIdx_pairV1 r
  induction L generalizing w with
  | nil => rfl
  | cons e L ih =>
    obtain ⟨he1, he2⟩ := hdisj e List.mem_cons_self
    have hL : ∀ x ∈ L, pairIdx x.1 ≠ r ∧ pairIdx x.2 ≠ r :=
      fun x hx ↦ hdisj x (List.mem_cons_of_mem e hx)
    simp only [gsum_cons]
    calc ∑ j : ι, gsum (fun w' ↦ A w' * B w') L (addE e.1 e.2 j w)
        = ∑ j : ι, A w * gsum B L (addE e.1 e.2 j w) :=
          Finset.sum_congr rfl fun j _ ↦ by
            rw [ih hL, hA (addE e.1 e.2 j w) w
              (addE_eq_of_pairIdx_ne he1 he2 j w _ hp0)
              (addE_eq_of_pairIdx_ne he1 he2 j w _ hp1)]
      _ = A w * ∑ j : ι, gsum B L (addE e.1 e.2 j w) := (Finset.mul_sum _ _ _).symm

lemma hit_once_cases {e : Fin 6 × Fin 6} {r : Fin 3}
    (h : (pairIdx e.1 = r ∧ pairIdx e.2 ≠ r) ∨ (pairIdx e.1 ≠ r ∧ pairIdx e.2 = r)) :
    let v0 := pairV0 r; let v1 := pairV1 r
    ((e.1 = v0 ∨ e.2 = v0) ∧ e.1 ≠ v1 ∧ e.2 ≠ v1 ∧
      (if e.1 = v0 then 1 else 0) + (if e.2 = v0 then 1 else 0) = 1) ∨
    ((e.1 = v1 ∨ e.2 = v1) ∧ e.1 ≠ v0 ∧ e.2 ≠ v0 ∧
      (if e.1 = v1 then 1 else 0) + (if e.2 = v1 then 1 else 0) = 1) := by
  revert e r h
  decide

/-- Exact evaluation of `gsum` of `normSqList` products along edges hitting `{2r, 2r + 1}` once. -/
lemma gsum_normSq_hit_once (F : MvPolynomial ι ℝ) (r : Fin 3) (k0 k1 : ℕ)
    (L : List (Fin 6 × Fin 6))
    (hhit : ∀ e ∈ L, (pairIdx e.1 = r ∧ pairIdx e.2 ≠ r) ∨ (pairIdx e.1 ≠ r ∧ pairIdx e.2 = r))
    (w : Fin 6 → List ι) :
    gsum (fun w' ↦ normSqList F k0 (w' (pairV0 r)) * normSqList F k1 (w' (pairV1 r))) L w
      = normSqList F (k0 + degE L (pairV0 r)) (w (pairV0 r))
        * normSqList F (k1 + degE L (pairV1 r)) (w (pairV1 r)) := by
  induction L generalizing w with
  | nil => simp
  | cons e L ih =>
    have he := hit_once_cases (hhit e List.mem_cons_self)
    have hL : ∀ x ∈ L, (pairIdx x.1 = r ∧ pairIdx x.2 ≠ r) ∨ (pairIdx x.1 ≠ r ∧ pairIdx x.2 = r) :=
      fun x hx ↦ hhit x (List.mem_cons_of_mem e hx)
    simp only [gsum_cons, Finset.sum_congr rfl fun j _ ↦ ih hL (addE e.1 e.2 j w)]
    rcases he with ⟨hv0, hne1a, hne1b, hcnt0⟩ | ⟨hv1, hne0a, hne0b, hcnt1⟩
    · have hd0 : k0 + degE (e :: L) (pairV0 r) = (k0 + degE L (pairV0 r)) + 1 := by
        rw [degE_cons]; omega
      have hd1 : degE (e :: L) (pairV1 r) = degE L (pairV1 r) := by
        rw [degE_cons]; simp [hne1a, hne1b]
      rw [hd0, hd1, normSqList_succ, Finset.sum_mul]
      refine Finset.sum_congr rfl fun j _ ↦ ?_
      have hw1 : addE e.1 e.2 j w (pairV1 r) = w (pairV1 r) := by
        simp [addE, hne1a.symm, hne1b.symm]
      have hw0 : addE e.1 e.2 j w (pairV0 r) = j :: w (pairV0 r) := by
        rcases hv0 with ha | hb
        · have hb' : pairV0 r ≠ e.2 := fun h ↦ by simp [ha, ← h] at hcnt0
          simp [addE, ha, hb']
        · have ha' : pairV0 r ≠ e.1 := fun h ↦ by simp [hb, ← h] at hcnt0
          simp [addE, hb, ha']
      rw [hw0, hw1]
    · have hd1 : k1 + degE (e :: L) (pairV1 r) = (k1 + degE L (pairV1 r)) + 1 := by
        rw [degE_cons]; omega
      have hd0 : degE (e :: L) (pairV0 r) = degE L (pairV0 r) := by
        rw [degE_cons]; simp [hne0a, hne0b]
      rw [hd0, hd1, normSqList_succ, Finset.mul_sum]
      refine Finset.sum_congr rfl fun j _ ↦ ?_
      have hw0 : addE e.1 e.2 j w (pairV0 r) = w (pairV0 r) := by
        simp [addE, hne0a.symm, hne0b.symm]
      have hw1 : addE e.1 e.2 j w (pairV1 r) = j :: w (pairV1 r) := by
        rcases hv1 with ha | hb
        · have hb' : pairV1 r ≠ e.2 := fun h ↦ by simp [ha, ← h] at hcnt1
          simp [addE, ha, hb']
        · have ha' : pairV1 r ≠ e.1 := fun h ↦ by simp [hb, ← h] at hcnt1
          simp [addE, hb, ha']
      rw [hw0, hw1]

lemma degE_perm {N : ℕ} {L₁ L₂ : List (Fin N × Fin N)} (h : L₁.Perm L₂) (v : Fin N) :
    degE L₁ v = degE L₂ v := by
  unfold degE
  rw [h.countP_eq, h.countP_eq]

lemma degE_append {N : ℕ} (L₁ L₂ : List (Fin N × Fin N)) (v : Fin N) :
    degE (L₁ ++ L₂) v = degE L₁ v + degE L₂ v := by
  simp only [degE, List.countP_append]
  omega

lemma degE_eq_zero_of_disj {L : List (Fin 6 × Fin 6)} {r : Fin 3}
    (hdisj : ∀ e ∈ L, pairIdx e.1 ≠ r ∧ pairIdx e.2 ≠ r) :
    degE L (pairV0 r) = 0 ∧ degE L (pairV1 r) = 0 := by
  have hp0 := pairIdx_pairV0 r
  have hp1 := pairIdx_pairV1 r
  induction L with
  | nil => simp
  | cons e L ih =>
    obtain ⟨he1, he2⟩ := hdisj e List.mem_cons_self
    obtain ⟨ih0, ih1⟩ := ih fun x hx ↦ hdisj x (List.mem_cons_of_mem e hx)
    refine ⟨?_, ?_⟩
    · rw [degE_cons, ih0]
      have h1 : e.1 ≠ pairV0 r := fun h ↦ he1 (h ▸ hp0)
      have h2 : e.2 ≠ pairV0 r := fun h ↦ he2 (h ▸ hp0)
      simp [h1, h2]
    · rw [degE_cons, ih1]
      have h1 : e.1 ≠ pairV1 r := fun h ↦ he1 (h ▸ hp1)
      have h2 : e.2 ≠ pairV1 r := fun h ↦ he2 (h ▸ hp1)
      simp [h1, h2]

lemma btwPair_disj {r s t : Fin 3} (hr : r ≠ t) (hs : s ≠ t) {e : Fin 6 × Fin 6}
    (hb : btwPair r s e = true) : pairIdx e.1 ≠ t ∧ pairIdx e.2 ≠ t := by
  revert r s t hr hs e hb; decide

lemma btwPair_hit_left {r s : Fin 3} (hrs : r ≠ s) {e : Fin 6 × Fin 6}
    (hb : btwPair r s e = true) :
    (pairIdx e.1 = r ∧ pairIdx e.2 ≠ r) ∨ (pairIdx e.1 ≠ r ∧ pairIdx e.2 = r) := by
  revert r s hrs e hb; decide

lemma btwPair_hit_right {r s : Fin 3} (hrs : r ≠ s) {e : Fin 6 × Fin 6}
    (hb : btwPair r s e = true) :
    (pairIdx e.1 = s ∧ pairIdx e.2 ≠ s) ∨ (pairIdx e.1 ≠ s ∧ pairIdx e.2 = s) := by
  revert r s hrs e hb; decide

lemma gsum_pairFactor_sq_congr (F : MvPolynomial ι ℝ) (r : Fin 3)
    (esIn L : List (Fin 6 × Fin 6)) {u u' : Fin 6 → List ι}
    (h0 : u (pairV0 r) = u' (pairV0 r)) (h1 : u (pairV1 r) = u' (pairV1 r)) :
    gsum (fun w'' ↦ (pairFactor F r esIn w'') ^ 2) L u
      = gsum (fun w'' ↦ (pairFactor F r esIn w'') ^ 2) L u' := by
  induction L generalizing u u' with
  | nil => simp only [gsum_nil, pairFactor_congr_pair F r esIn h0 h1]
  | cons e L ih =>
    simp only [gsum_cons]
    exact Finset.sum_congr rfl fun j _ ↦ ih (by simp [addE, h0]) (by simp [addE, h1])

/-- **Uniform 3-pair triangle Cauchy–Schwarz bound**: every 6-vertex 4-regular loopless multigraph
contraction of `F` has absolute value at most `(normSqList F 4 []) ^ 3`. -/
theorem gsum_phiC_six_sq_le (F : MvPolynomial ι ℝ) (es : List (Fin 6 × Fin 6))
    (hdeg : ∀ v : Fin 6, degE es v = 4) (hloop : ∀ e ∈ es, e.1 ≠ e.2) :
    (gsum (phiC F) es (fun _ ↦ [])) ^ 2 ≤ (normSqList F 4 []) ^ 6 := by
  set es12 := es.filter (btwPair 1 2)
  set es02 := es.filter (btwPair 0 2)
  set es01 := es.filter (btwPair 0 1)
  set esIn := es.filter inPairAll
  have hperm : es.Perm ((es12 ++ es02) ++ (es01 ++ esIn)) := by
    simpa only [es12, es02, es01, esIn, List.append_assoc] using perm_four_partition es
  rw [gsum_perm (phiC_permInv F) hperm, gsum_append _ (es12 ++ es02) (es01 ++ esIn)]
  have hin : ∀ e ∈ esIn, inPairAll e = true := fun _ h ↦ (List.mem_filter.mp h).2
  have hin_lp : ∀ e ∈ esIn, e.1 ≠ e.2 := fun e h ↦ hloop e (List.mem_of_mem_filter h)
  have hdisj01_2 : ∀ e ∈ es01, pairIdx e.1 ≠ 2 ∧ pairIdx e.2 ≠ 2 :=
    fun _ he ↦ btwPair_disj (by decide) (by decide) (List.mem_filter.mp he).2
  have hdisj02_1 : ∀ e ∈ es02, pairIdx e.1 ≠ 1 ∧ pairIdx e.2 ≠ 1 :=
    fun _ he ↦ btwPair_disj (by decide) (by decide) (List.mem_filter.mp he).2
  have hdisj12_0 : ∀ e ∈ es12, pairIdx e.1 ≠ 0 ∧ pairIdx e.2 ≠ 0 :=
    fun _ he ↦ btwPair_disj (by decide) (by decide) (List.mem_filter.mp he).2
  have hhit2 : ∀ e ∈ es12 ++ es02,
      (pairIdx e.1 = 2 ∧ pairIdx e.2 ≠ 2) ∨ (pairIdx e.1 ≠ 2 ∧ pairIdx e.2 = 2) := by
    intro e he
    rcases List.mem_append.mp he with h | h
    · exact btwPair_hit_right (by decide) (List.mem_filter.mp h).2
    · exact btwPair_hit_right (by decide) (List.mem_filter.mp h).2
  have hhit0 : ∀ e ∈ es02 ++ es01,
      (pairIdx e.1 = 0 ∧ pairIdx e.2 ≠ 0) ∨ (pairIdx e.1 ≠ 0 ∧ pairIdx e.2 = 0) := by
    intro e he
    rcases List.mem_append.mp he with h | h
    · exact btwPair_hit_left (by decide) (List.mem_filter.mp h).2
    · exact btwPair_hit_left (by decide) (List.mem_filter.mp h).2
  have hhit1 : ∀ e ∈ es12 ++ es01,
      (pairIdx e.1 = 1 ∧ pairIdx e.2 ≠ 1) ∨ (pairIdx e.1 ≠ 1 ∧ pairIdx e.2 = 1) := by
    intro e he
    rcases List.mem_append.mp he with h | h
    · exact btwPair_hit_left (by decide) (List.mem_filter.mp h).2
    · exact btwPair_hit_right (by decide) (List.mem_filter.mp h).2
  set P0 : (Fin 6 → List ι) → ℝ := pairFactor F 0 esIn
  set P1 : (Fin 6 → List ι) → ℝ := pairFactor F 1 esIn
  set P2 : (Fin 6 → List ι) → ℝ := pairFactor F 2 esIn
  have hinner : ∀ w' : Fin 6 → List ι,
      gsum (phiC F) (es01 ++ esIn) w' = P2 w' * gsum (fun w'' ↦ P0 w'' * P1 w'') es01 w' := by
    intro w'
    rw [gsum_append]
    have h1 : gsum (fun w'' ↦ gsum (phiC F) esIn w'') es01 w'
        = gsum (fun w'' ↦ P2 w'' * (P0 w'' * P1 w'')) es01 w' := by
      refine gsum_congr es01 w' fun u _ ↦ ?_
      rw [gsum_inPair_eq_prod F esIn hin u]; ring
    rw [h1]
    exact gsum_pull_pair 2 (fun u u' h0 h1 ↦ pairFactor_congr_pair F 2 esIn h0 h1) es01 hdisj01_2 w'
  simp_rw [hinner]
  have hcs_top := gsum_prod_sq_le P2 (fun w' ↦ gsum (fun w'' ↦ P0 w'' * P1 w'') es01 w')
    (es12 ++ es02) (fun _ ↦ [])
  -- Degree sums on each pair:
  have hdeg_tot : ∀ v : Fin 6,
      degE es12 v + degE es02 v + degE es01 v + degE esIn v = 4 := fun v ↦ by
    have hp := degE_perm hperm v
    rw [degE_append, degE_append, degE_append] at hp
    linarith [hdeg v]
  -- Bound Factor 1: `gsum (P2^2) (es12 ++ es02) ≤ (normSqList F 4 [])^2`
  have hf2 : gsum (fun w' ↦ (P2 w') ^ 2) (es12 ++ es02) (fun _ ↦ [])
      ≤ (normSqList F 4 []) ^ 2 := by
    have hm1 := gsum_mono (fun w' ↦ pairFactor_sq_le F 2 esIn hin hin_lp w')
      (es12 ++ es02) (fun _ ↦ [])
    rw [gsum_normSq_hit_once F 2 _ _ (es12 ++ es02) hhit2 (fun _ ↦ [])] at hm1
    have ⟨hz0, hz1⟩ := degE_eq_zero_of_disj hdisj01_2
    have hd4 : degE esIn (pairV0 2) + degE (es12 ++ es02) (pairV0 2) = 4 := by
      rw [degE_append]; linarith [hdeg_tot (pairV0 2)]
    have hd5 : degE esIn (pairV1 2) + degE (es12 ++ es02) (pairV1 2) = 4 := by
      rw [degE_append]; linarith [hdeg_tot (pairV1 2)]
    rw [hd4, hd5, ← sq] at hm1
    exact hm1
  -- Bound Factor 2: `gsum ((gsum (P0 * P1) es01)^2) (es12 ++ es02) ≤ (normSqList F 4 [])^4`
  have hf01 : gsum (fun w' ↦ (gsum (fun w'' ↦ P0 w'' * P1 w'') es01 w') ^ 2)
      (es12 ++ es02) (fun _ ↦ []) ≤ (normSqList F 4 []) ^ 4 := by
    have hm_cs := gsum_mono (fun w' ↦ gsum_prod_sq_le P0 P1 es01 w') (es12 ++ es02) (fun _ ↦ [])
    rw [gsum_append, gsum_append] at hm_cs
    have hpull02 : ∀ w1 : Fin 6 → List ι,
        gsum (fun w' ↦ gsum (fun w'' ↦ (P0 w'') ^ 2) es01 w'
            * gsum (fun w'' ↦ (P1 w'') ^ 2) es01 w') es02 w1
        = gsum (fun w'' ↦ (P1 w'') ^ 2) es01 w1
            * gsum (fun w'' ↦ (P0 w'') ^ 2) (es02 ++ es01) w1 := fun w1 ↦ by
      rw [gsum_append]
      conv_lhs =>
        arg 1; ext w'
        rw [mul_comm]
      exact gsum_pull_pair 1 (fun _ _ h2 h3 ↦ gsum_pairFactor_sq_congr F 1 esIn es01 h2 h3)
        es02 hdisj02_1 w1
    rw [gsum_congr es12 _ fun w1 _ ↦ hpull02 w1] at hm_cs
    have hpull12 : gsum (fun w1 ↦ gsum (fun w'' ↦ (P1 w'') ^ 2) es01 w1
          * gsum (fun w'' ↦ (P0 w'') ^ 2) (es02 ++ es01) w1) es12 (fun _ ↦ [])
        = gsum (fun w'' ↦ (P0 w'') ^ 2) (es02 ++ es01) (fun _ ↦ [])
          * gsum (fun w'' ↦ (P1 w'') ^ 2) (es12 ++ es01) (fun _ ↦ []) := by
      rw [gsum_append _ es12 es01]
      conv_lhs =>
        arg 1; ext w1
        rw [mul_comm]
      exact gsum_pull_pair 0
        (fun _ _ h0 h1 ↦ gsum_pairFactor_sq_congr F 0 esIn (es02 ++ es01) h0 h1)
        es12 hdisj12_0 (fun _ ↦ [])
    rw [hpull12] at hm_cs
    have hb0 : gsum (fun w'' ↦ (P0 w'') ^ 2) (es02 ++ es01) (fun _ ↦ [])
        ≤ (normSqList F 4 []) ^ 2 := by
      have hm0 := gsum_mono (fun w' ↦ pairFactor_sq_le F 0 esIn hin hin_lp w')
        (es02 ++ es01) (fun _ ↦ [])
      rw [gsum_normSq_hit_once F 0 _ _ (es02 ++ es01) hhit0 (fun _ ↦ [])] at hm0
      have ⟨hz0, hz1⟩ := degE_eq_zero_of_disj hdisj12_0
      have hd0 : degE esIn (pairV0 0) + degE (es02 ++ es01) (pairV0 0) = 4 := by
        rw [degE_append]; linarith [hdeg_tot (pairV0 0)]
      have hd1 : degE esIn (pairV1 0) + degE (es02 ++ es01) (pairV1 0) = 4 := by
        rw [degE_append]; linarith [hdeg_tot (pairV1 0)]
      rw [hd0, hd1, ← sq] at hm0
      exact hm0
    have hb1 : gsum (fun w'' ↦ (P1 w'') ^ 2) (es12 ++ es01) (fun _ ↦ [])
        ≤ (normSqList F 4 []) ^ 2 := by
      have hm1 := gsum_mono (fun w' ↦ pairFactor_sq_le F 1 esIn hin hin_lp w')
        (es12 ++ es01) (fun _ ↦ [])
      rw [gsum_normSq_hit_once F 1 _ _ (es12 ++ es01) hhit1 (fun _ ↦ [])] at hm1
      have ⟨hz0, hz1⟩ := degE_eq_zero_of_disj hdisj02_1
      have hd2 : degE esIn (pairV0 1) + degE (es12 ++ es01) (pairV0 1) = 4 := by
        rw [degE_append]; linarith [hdeg_tot (pairV0 1)]
      have hd3 : degE esIn (pairV1 1) + degE (es12 ++ es01) (pairV1 1) = 4 := by
        rw [degE_append]; linarith [hdeg_tot (pairV1 1)]
      rw [hd2, hd3, ← sq] at hm1
      exact hm1
    have hnn0 := gsum_nonneg (fun w'' ↦ sq_nonneg (P0 w'')) (es02 ++ es01) (fun _ ↦ [])
    have hnn_n4 : 0 ≤ (normSqList F 4 []) ^ 2 := sq_nonneg _
    have hmul := mul_le_mul hb0 hb1 (gsum_nonneg (fun w'' ↦ sq_nonneg (P1 w'')) _ _) hnn_n4
    rw [gsum_append]
    exact hm_cs.trans (hmul.trans_eq (by ring))
  have hnn2 := gsum_nonneg (fun w' ↦ sq_nonneg (P2 w')) (es12 ++ es02) (fun _ ↦ [])
  have hnn01 := gsum_nonneg (fun w' ↦ sq_nonneg (gsum (fun w'' ↦ P0 w'' * P1 w'') es01 w'))
    (es12 ++ es02) (fun _ ↦ [])
  have hmul := mul_le_mul hf2 hf01 hnn01 (sq_nonneg _)
  exact hcs_top.trans (hmul.trans_eq (by ring))

/-- Decidable check `(∀ v, degE es v = 4) ∧ (∀ e ∈ es, e.1 ≠ e.2)`. -/
def closed4Loopless (es : List (Fin 6 × Fin 6)) : Prop :=
  (∀ v : Fin 6, degE es v = 4) ∧ (∀ e ∈ es, e.1 ≠ e.2)

instance (es : List (Fin 6 × Fin 6)) : Decidable (closed4Loopless es) := by
  unfold closed4Loopless; infer_instance

lemma gval_six_le_of_closed [DecidableEq ι] {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ}
    (hE : IsGaussianExpectation E) {F : MvPolynomial ι ℝ} (hF : Chaos4 F)
    (hF2_nn : 0 ≤ E (F ^ 2)) {es : List (Fin 6 × Fin 6)} (hc : closed4Loopless es) :
    gval E F es ≤ 13824 * (E (F ^ 2)) ^ 3 := by
  rw [gval_full4 hE hF es hc.1]
  have hsq := gsum_phiC_six_sq_le F es hc.1 hc.2
  rw [normSqList_four_eq hE hF] at hsq
  have hrhs_nn : 0 ≤ (24 * E (F ^ 2)) ^ 3 := by positivity
  have habs : |gsum (phiC F) es (fun _ ↦ [])| ≤ (24 * E (F ^ 2)) ^ 3 := by
    rw [← Real.sqrt_sq_eq_abs, ← Real.sqrt_sq hrhs_nn]
    exact Real.sqrt_le_sqrt (hsq.trans_eq (by ring))
  exact (le_abs_self _).trans (habs.trans_eq (by ring))

/-- **Sharp sixth-moment inequality on `Chaos4`**:
`E (F ^ 6) ≤ 4,464,675 * (E (F ^ 2)) ^ 3` (with equality at `He₄(X₁) / √24`). -/
theorem Chaos4.sixth_moment_le_4464675 [DecidableEq ι] {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ}
    (hE : IsGaussianExpectation E) {F : MvPolynomial ι ℝ} (hF : Chaos4 F)
    (hF2_nn : 0 ≤ E (F ^ 2)) :
    E (F ^ 6) ≤ 4464675 * (E (F ^ 2)) ^ 3 := by
  rw [wg4_6_moment hE hF]
  have b296 := gval_six_le_of_closed hE hF hF2_nn (es := wg4_6_296) (by decide)
  have b297 := gval_six_le_of_closed hE hF hF2_nn (es := wg4_6_297) (by decide)
  have b298 := gval_six_le_of_closed hE hF hF2_nn (es := wg4_6_298) (by decide)
  have b299 := gval_six_le_of_closed hE hF hF2_nn (es := wg4_6_299) (by decide)
  have b300 := gval_six_le_of_closed hE hF hF2_nn (es := wg4_6_300) (by decide)
  have b301 := gval_six_le_of_closed hE hF hF2_nn (es := wg4_6_301) (by decide)
  have b302 := gval_six_le_of_closed hE hF hF2_nn (es := wg4_6_302) (by decide)
  have b303 := gval_six_le_of_closed hE hF hF2_nn (es := wg4_6_303) (by decide)
  have b304 := gval_six_le_of_closed hE hF hF2_nn (es := wg4_6_304) (by decide)
  have b305 := gval_six_le_of_closed hE hF hF2_nn (es := wg4_6_305) (by decide)
  have b306 := gval_six_le_of_closed hE hF hF2_nn (es := wg4_6_306) (by decide)
  have b307 := gval_six_le_of_closed hE hF hF2_nn (es := wg4_6_307) (by decide)
  have b308 := gval_six_le_of_closed hE hF hF2_nn (es := wg4_6_308) (by decide)
  have b309 := gval_six_le_of_closed hE hF hF2_nn (es := wg4_6_309) (by decide)
  have b310 := gval_six_le_of_closed hE hF hF2_nn (es := wg4_6_310) (by decide)
  have b311 := gval_six_le_of_closed hE hF hF2_nn (es := wg4_6_311) (by decide)
  have b312 := gval_six_le_of_closed hE hF hF2_nn (es := wg4_6_312) (by decide)
  have b313 := gval_six_le_of_closed hE hF hF2_nn (es := wg4_6_313) (by decide)
  have b314 := gval_six_le_of_closed hE hF hF2_nn (es := wg4_6_314) (by decide)
  have b315 := gval_six_le_of_closed hE hF hF2_nn (es := wg4_6_315) (by decide)
  have b316 := gval_six_le_of_closed hE hF hF2_nn (es := wg4_6_316) (by decide)
  have b317 := gval_six_le_of_closed hE hF hF2_nn (es := wg4_6_317) (by decide)
  have b318 := gval_six_le_of_closed hE hF hF2_nn (es := wg4_6_318) (by decide)
  have b319 := gval_six_le_of_closed hE hF hF2_nn (es := wg4_6_319) (by decide)
  linarith

end sixth_moment

end

end Grothe.Chaos.Fourth
