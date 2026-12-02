import Grothe.Chaos.Fourth.SharpChaos4
import Grothe.Chaos.Core.ComplexTransfer

/-!
# Complex `(3, 1)` and `(2, 2)` quartic Wiener chaos transfer via `U(1)` phase projection

Specializes the degree-generic `U(1)` phase-projection theorem, circular moment identities, and
complex polynomial pair algebra `CPoly` of `Grothe.Chaos.Core.ComplexTransfer` to fourth Wiener
chaos `V₄(ℝᵈ)` and the explicit `(3, 1)` and `(2, 2)` Wick quartics on `ℝ^{2n}`.
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open Filter MeasureTheory MvPolynomial Real Set Grothe.Chaos.Core
open scoped Topology ComplexConjugate

namespace Grothe.Chaos.Fourth

export Grothe.Chaos.Core (
  CPoly cZero cAdd cSub cScale cMulC cMul cConst
  evalCPoly evalCPoly_add evalCPoly_sub evalCPoly_scale evalCPoly_mulC
  evalCPoly_mul evalCPoly_const
  totalDegree_cMul totalDegree_cScale totalDegree_cSub totalDegree_cAdd
  ouLC gamC ouLC_add ouLC_sub ouLC_scale ouLC_const ouLC_mul
  gamC_mul_left gamC_comm gamC_mul_right
  rotDC rotDC_add rotDC_sub rotDC_scale rotDC_const rotDC_mul
  xP yP zTwo zbarTwo totalDegree_zTwo totalDegree_zbarTwo
  ouLC_zTwo ouLC_zbarTwo gamC_zTwo_zTwo gamC_zbarTwo_zbarTwo gamC_zTwo_zbarTwo
  Jstd Jstd_anti rotDC_zTwo rotDC_zbarTwo
)

noncomputable section

/-! ### Section 1: `U(1)` phase-projection bounds on `Chaos4 × Chaos4` -/

theorem chaos4_pair_l1_lt {d : ℕ} {a b : MvPolynomial (Fin d) ℝ} {K : ℝ} (hK : 0 < K)
    (hslice : ∀ θ : ℝ,
      0 < gaussE d ((C (Real.cos θ) * a - C (Real.sin θ) * b) ^ 2) →
      ∫ x, |eval x (C (Real.cos θ) * a - C (Real.sin θ) * b)| ∂(stdGaussian d)
        < K * √(gaussE d ((C (Real.cos θ) * a - C (Real.sin θ) * b) ^ 2)))
    (hpos : 0 < gaussE d (a ^ 2 + b ^ 2)) :
    ∫ x, √(eval x a ^ 2 + eval x b ^ 2) ∂(stdGaussian d)
      < (Real.pi / (2 * √2)) * K * √(gaussE d (a ^ 2 + b ^ 2)) :=
  Core.chaos_pair_l1_lt hK hslice hpos

/-- **Sharp unconditional complex-pair `L¹`–`L²` bound (`<`) on `Chaos4 × Chaos4`**: whenever
`0 < gaussE d (a ^ 2 + b ^ 2)`,
`∫ x, √(a(x)² + b(x)²) ∂γ_d < (√π / 2) · √(gaussE d (a ^ 2 + b ^ 2))`. -/
theorem chaos4_pair_l1_lt_sqrt_pi_div_two {d : ℕ} {a b : MvPolynomial (Fin d) ℝ}
    (ha : Chaos4 a) (hb : Chaos4 b) (hpos : 0 < gaussE d (a ^ 2 + b ^ 2)) :
    ∫ x, √(eval x a ^ 2 + eval x b ^ 2) ∂(stdGaussian d)
      < (√Real.pi / 2) * √(gaussE d (a ^ 2 + b ^ 2)) :=
  Core.chaos_pair_l1_lt_sqrt_pi_div_two
    (fun θ hθ ↦ chaos4_l1_lt_sqrt_two_div_pi_sharp
      ((ha.const_mul (Real.cos θ)).sub (hb.const_mul (Real.sin θ))) hθ) hpos

/-- **Sharp unconditional complex-pair `L¹`–`L²` bound (`≤`) on `Chaos4 × Chaos4`**:
`∫ x, √(a(x)² + b(x)²) ∂γ_d ≤ (√π / 2) · √(gaussE d (a ^ 2 + b ^ 2))`. -/
theorem chaos4_pair_l1_le_sqrt_pi_div_two {d : ℕ} {a b : MvPolynomial (Fin d) ℝ}
    (ha : Chaos4 a) (hb : Chaos4 b) :
    ∫ x, √(eval x a ^ 2 + eval x b ^ 2) ∂(stdGaussian d)
      ≤ (√Real.pi / 2) * √(gaussE d (a ^ 2 + b ^ 2)) :=
  Core.chaos_pair_l1_le_sqrt_pi_div_two
    (fun θ hθ ↦ chaos4_l1_lt_sqrt_two_div_pi_sharp
      ((ha.const_mul (Real.cos θ)).sub (hb.const_mul (Real.sin θ))) hθ)

/-- Unconditional global complex-pair bound on `Chaos4` (legacy rational corollary). -/
theorem chaos4_pair_l1_lt_global {d : ℕ} {a b : MvPolynomial (Fin d) ℝ}
    (ha : Chaos4 a) (hb : Chaos4 b) (hpos : 0 < gaussE d (a ^ 2 + b ^ 2)) :
    ∫ x, √(eval x a ^ 2 + eval x b ^ 2) ∂(stdGaussian d)
      < (829 * Real.pi / (2000 * √2)) * √(gaussE d (a ^ 2 + b ^ 2)) := by
  have h := chaos4_pair_l1_lt (K := 829 / 1000) (by norm_num)
    (fun θ hθ ↦ chaos4_l1_lt_829_div_1000
      ((ha.const_mul (Real.cos θ)).sub (hb.const_mul (Real.sin θ))) hθ) hpos
  exact h.trans_eq (by ring)

theorem chaos4_pair_l1_le_global {d : ℕ} {a b : MvPolynomial (Fin d) ℝ}
    (ha : Chaos4 a) (hb : Chaos4 b) :
    ∫ x, √(eval x a ^ 2 + eval x b ^ 2) ∂(stdGaussian d)
      ≤ (829 * Real.pi / (2000 * √2)) * √(gaussE d (a ^ 2 + b ^ 2)) := by
  have h := chaos4_pair_l1_le_sqrt_pi_div_two ha hb
  have hc : √Real.pi / 2 ≤ 829 * Real.pi / (2000 * √2) := by
    have hpi : 0 < Real.pi := Real.pi_pos
    have hpi_lt : 31415 / 10000 < Real.pi := by have := Real.pi_gt_d4; linarith
    have hs2_pos : (0 : ℝ) < 2000 * √2 := by positivity
    rw [div_le_div_iff₀ (by norm_num) hs2_pos]
    have hsq : (√Real.pi * (2000 * √2)) ^ 2 ≤ (829 * Real.pi * 2) ^ 2 := by
      simp only [mul_pow, Real.sq_sqrt hpi.le, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)]
      nlinarith
    exact le_of_sq_le_sq hsq (by positivity)
  exact h.trans (mul_le_mul_of_nonneg_right hc (Real.sqrt_nonneg _))

lemma const_829_pi_div_2000_sqrt2_lt :
    (829 * Real.pi) / (2000 * √2) < 461 / 500 := by
  have hpi_lt : Real.pi < 31416 / 10000 := by
    have h := Real.pi_lt_d4
    norm_num at h ⊢
    exact h
  have hs2_pos : (0 : ℝ) < 2000 * √2 := by positivity
  rw [div_lt_iff₀ hs2_pos]
  have h1 : 829 * Real.pi < 829 * (31416 / 10000 : ℝ) :=
    mul_lt_mul_of_pos_left hpi_lt (by norm_num)
  have h2 : (829 * (31416 / 10000 : ℝ)) ^ 2 < ((461 / 500 : ℝ) * (2000 * √2)) ^ 2 := by
    simp only [mul_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)]
    norm_num
  have hrhs_nn : (0 : ℝ) ≤ (461 / 500 : ℝ) * (2000 * √2) := by positivity
  have hlt2 : 829 * (31416 / 10000 : ℝ) < (461 / 500 : ℝ) * (2000 * √2) := by
    rw [← Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 829 * (31416 / 10000)),
      ← Real.sqrt_sq hrhs_nn]
    exact Real.sqrt_lt_sqrt (by norm_num) h2
  linarith

lemma const_pi_sqrt17_div_10_sqrt2_lt :
    (Real.pi * √17) / (10 * √2) < 916 / 1000 := by
  have hpi_lt : Real.pi < 31416 / 10000 := by
    have h := Real.pi_lt_d4
    norm_num at h ⊢
    exact h
  have hs2_pos : (0 : ℝ) < 10 * √2 := by positivity
  rw [div_lt_iff₀ hs2_pos]
  have h1 : Real.pi * √17 < (31416 / 10000 : ℝ) * √17 :=
    mul_lt_mul_of_pos_right hpi_lt (by positivity)
  have h2 : ((31416 / 10000 : ℝ) * √17) ^ 2 < ((916 / 1000 : ℝ) * (10 * √2)) ^ 2 := by
    simp only [mul_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 17),
      Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)]
    norm_num
  have h3 : (31416 / 10000 : ℝ) * √17 < (916 / 1000 : ℝ) * (10 * √2) := by
    rw [← Real.sqrt_sq (by positivity : (0 : ℝ) ≤ (31416 / 10000) * √17),
      ← Real.sqrt_sq (by positivity : (0 : ℝ) ≤ (916 / 1000) * (10 * √2))]
    exact Real.sqrt_lt_sqrt (by positivity) h2
  linarith

/-! ### Section 2: Weight-2 circular invariance on `H_{3,1}(ℂⁿ)` -/

/-- `q = a + i b` has rotational weight `2` under antisymmetric `J`: `D_J a = -2 b`, `D_J b = 2 a`.
This holds for every `(3, 1)`-Wick quartic `q ∈ H_{3,1}(ℂⁿ)`. -/
structure CircularWeight2 {ι : Type*} [Fintype ι] (J : ι → ι → ℝ)
    (a b : MvPolynomial ι ℝ) : Prop where
  anti : ∀ i j, J i j = -J j i
  da : rotD J a = -(2 * b)
  db : rotD J b = 2 * a

lemma CircularWeight2.toCircularWeight {ι : Type*} [Fintype ι] {J : ι → ι → ℝ}
    {a b : MvPolynomial ι ℝ} (hc : CircularWeight2 J a b) :
    Core.CircularWeight 2 J a b where
  w_ne_zero := by decide
  anti := hc.anti
  da := by simpa only [Nat.cast_ofNat, map_ofNat] using hc.da
  db := by simpa only [Nat.cast_ofNat, map_ofNat] using hc.db

theorem CircularWeight2.slice_moments {ι : Type*} [Fintype ι] {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ}
    (hE : IsGaussianExpectation E) {J : ι → ι → ℝ} {a b : MvPolynomial ι ℝ}
    (hc : CircularWeight2 J a b) (θ : ℝ) :
    E ((C (Real.cos θ) * a - C (Real.sin θ) * b) ^ 2) = (1 / 2 : ℝ) * E (a ^ 2 + b ^ 2) ∧
    E ((C (Real.cos θ) * a - C (Real.sin θ) * b) ^ 4)
      = (3 / 8 : ℝ) * E ((a ^ 2 + b ^ 2) ^ 2) :=
  hc.toCircularWeight.slice_moments hE θ

theorem circularWeight2_l1_lt_sqrt17 {d : ℕ} {J : Fin d → Fin d → ℝ}
    {a b : MvPolynomial (Fin d) ℝ} (ha : Chaos4 a) (hb : Chaos4 b)
    (_hc : CircularWeight2 J a b) (hpos : 0 < gaussE d (a ^ 2 + b ^ 2))
    (_hchi : gaussE d ((a ^ 2 + b ^ 2) ^ 2) - 2 * (gaussE d (a ^ 2 + b ^ 2)) ^ 2
        ≤ 30 * (gaussE d (a ^ 2 + b ^ 2)) ^ 2
      ∨ (292 / 3 : ℝ) * (gaussE d (a ^ 2 + b ^ 2)) ^ 2
        ≤ gaussE d ((a ^ 2 + b ^ 2) ^ 2) - 2 * (gaussE d (a ^ 2 + b ^ 2)) ^ 2) :
    ∫ x, √(eval x a ^ 2 + eval x b ^ 2) ∂(stdGaussian d)
      < (Real.pi * √17 / (10 * √2)) * √(gaussE d (a ^ 2 + b ^ 2)) := by
  have h := chaos4_pair_l1_lt_sqrt_pi_div_two ha hb hpos
  have hc : √Real.pi / 2 ≤ Real.pi * √17 / (10 * √2) := by
    have hpi : 0 < Real.pi := Real.pi_pos
    have hpi_gt : 31415 / 10000 < Real.pi := by have := Real.pi_gt_d4; linarith
    have hs2_pos : (0 : ℝ) < 10 * √2 := by positivity
    rw [div_le_div_iff₀ (by norm_num) hs2_pos]
    have hsq : (√Real.pi * (10 * √2)) ^ 2 ≤ (Real.pi * √17 * 2) ^ 2 := by
      simp only [mul_pow, Real.sq_sqrt hpi.le, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2),
        Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 17)]
      nlinarith
    exact le_of_sq_le_sq hsq (by positivity)
  exact h.trans_le (mul_le_mul_of_nonneg_right hc (Real.sqrt_nonneg _))

theorem circularWeight2_l1_lt_sqrt_pi_div_two {d : ℕ} {J : Fin d → Fin d → ℝ}
    {a b : MvPolynomial (Fin d) ℝ} (ha : Chaos4 a) (hb : Chaos4 b)
    (_hc : CircularWeight2 J a b) (hpos : 0 < gaussE d (a ^ 2 + b ^ 2))
    (_hchi : 220 * (gaussE d (a ^ 2 + b ^ 2)) ^ 2
        ≤ gaussE d ((a ^ 2 + b ^ 2) ^ 2) - 2 * (gaussE d (a ^ 2 + b ^ 2)) ^ 2) :
    ∫ x, √(eval x a ^ 2 + eval x b ^ 2) ∂(stdGaussian d)
      < (√Real.pi / 2) * √(gaussE d (a ^ 2 + b ^ 2)) :=
  chaos4_pair_l1_lt_sqrt_pi_div_two ha hb hpos

/-! ### Section 3: Complex `(3, 1)` and `(2, 2)` Wick quartic basis terms -/

section wick_quartics

variable (n : ℕ)

/-- Unnormalized `(3, 1)`-Wick basis element `4 · W_{3,1}(a, b, q; k)`. -/
def w31Term (a b q k : Fin n) : CPoly (Fin (n + n)) :=
  cSub
    (cSub
      (cSub (cMul (cMul (cMul (zTwo n a) (zTwo n b)) (zTwo n q)) (zbarTwo n k))
        (cScale (if a = k then 2 else 0) (cMul (zTwo n b) (zTwo n q))))
      (cScale (if b = k then 2 else 0) (cMul (zTwo n a) (zTwo n q))))
    (cScale (if q = k then 2 else 0) (cMul (zTwo n a) (zTwo n b)))

/-- Unnormalized `(2, 2)`-Wick basis element `4 · W_{2,2}(a, b; j, k)`. -/
def w22Term (a b j k : Fin n) : CPoly (Fin (n + n)) :=
  cAdd
    (cAdd
      (cSub
        (cSub
          (cSub
            (cSub (cMul (cMul (zTwo n a) (zTwo n b)) (cMul (zbarTwo n j) (zbarTwo n k)))
              (cScale (if a = j then 2 else 0) (cMul (zTwo n b) (zbarTwo n k))))
            (cScale (if a = k then 2 else 0) (cMul (zTwo n b) (zbarTwo n j))))
          (cScale (if b = j then 2 else 0) (cMul (zTwo n a) (zbarTwo n k))))
        (cScale (if b = k then 2 else 0) (cMul (zTwo n a) (zbarTwo n j))))
      (cConst (if a = j ∧ b = k then 4 else 0)))
    (cConst (if a = k ∧ b = j then 4 else 0))

private lemma ouLC_zz (a b : Fin n) :
    ouLC (cMul (zTwo n a) (zTwo n b)) = cScale (-2) (cMul (zTwo n a) (zTwo n b)) := by
  rw [ouLC_mul, ouLC_zTwo, ouLC_zTwo, gamC_zTwo_zTwo]
  apply Prod.ext <;> dsimp only [cAdd, cMul, cScale, cZero] <;>
    simp only [map_neg, map_one, map_ofNat] <;> ring

private lemma ouLC_zbar_zbar (j k : Fin n) :
    ouLC (cMul (zbarTwo n j) (zbarTwo n k)) = cScale (-2) (cMul (zbarTwo n j) (zbarTwo n k)) := by
  rw [ouLC_mul, ouLC_zbarTwo, ouLC_zbarTwo, gamC_zbarTwo_zbarTwo]
  apply Prod.ext <;> dsimp only [cAdd, cMul, cScale, cZero] <;>
    simp only [map_neg, map_one, map_ofNat] <;> ring

private lemma ouLC_zzz (a b q : Fin n) :
    ouLC (cMul (cMul (zTwo n a) (zTwo n b)) (zTwo n q))
      = cScale (-3) (cMul (cMul (zTwo n a) (zTwo n b)) (zTwo n q)) := by
  rw [ouLC_mul, ouLC_zz, ouLC_zTwo, gamC_mul_left, gamC_zTwo_zTwo, gamC_zTwo_zTwo]
  apply Prod.ext <;> dsimp only [cAdd, cMul, cScale, cZero] <;>
    simp only [map_neg, map_one, map_ofNat] <;> ring

private lemma ouLC_z_zbar (b k : Fin n) :
    ouLC (cMul (zTwo n b) (zbarTwo n k))
      = cAdd (cScale (-2) (cMul (zTwo n b) (zbarTwo n k)))
          (cConst (2 * (if b = k then 2 else 0))) := by
  rw [ouLC_mul, ouLC_zTwo, ouLC_zbarTwo, gamC_zTwo_zbarTwo]
  apply Prod.ext <;> dsimp only [cAdd, cMul, cScale, cConst] <;>
    simp only [map_neg, map_one, map_mul, map_ofNat] <;> ring

lemma ouLC_w31Term (a b q k : Fin n) :
    ouLC (w31Term n a b q k) = cScale (-4) (w31Term n a b q k) := by
  unfold w31Term
  rw [ouLC_sub, ouLC_sub, ouLC_sub,
    ouLC_scale, ouLC_scale, ouLC_scale, ouLC_zz, ouLC_zz, ouLC_zz,
    ouLC_mul, ouLC_zzz, ouLC_zbarTwo,
    gamC_mul_left, gamC_mul_left, gamC_zTwo_zbarTwo, gamC_zTwo_zbarTwo, gamC_zTwo_zbarTwo]
  apply Prod.ext <;> dsimp only [cSub, cAdd, cMul, cScale, cConst] <;>
    simp only [map_neg, map_one, map_ofNat] <;> ring

lemma ouLC_w22Term (a b j k : Fin n) :
    ouLC (w22Term n a b j k) = cScale (-4) (w22Term n a b j k) := by
  unfold w22Term
  rw [ouLC_add, ouLC_add, ouLC_const, ouLC_const,
    ouLC_sub, ouLC_sub, ouLC_sub, ouLC_sub,
    ouLC_scale, ouLC_scale, ouLC_scale, ouLC_scale,
    ouLC_z_zbar, ouLC_z_zbar, ouLC_z_zbar, ouLC_z_zbar,
    ouLC_mul, ouLC_zz, ouLC_zbar_zbar,
    gamC_mul_left, gamC_mul_right, gamC_mul_right,
    gamC_zTwo_zbarTwo, gamC_zTwo_zbarTwo, gamC_zTwo_zbarTwo, gamC_zTwo_zbarTwo]
  have hd1 : (if a = j ∧ b = k then (4 : ℝ) else 0)
      = (if a = j then 2 else 0) * (if b = k then 2 else 0) := by
    by_cases h1 : a = j <;> by_cases h2 : b = k <;> simp [h1, h2]
    norm_num
  have hd2 : (if a = k ∧ b = j then (4 : ℝ) else 0)
      = (if a = k then 2 else 0) * (if b = j then 2 else 0) := by
    by_cases h1 : a = k <;> by_cases h2 : b = j <;> simp [h1, h2]
    norm_num
  rw [hd1, hd2]
  apply Prod.ext <;> dsimp only [cAdd, cSub, cMul, cScale, cConst, cZero] <;>
    simp only [map_neg, map_mul, map_ofNat] <;> ring

lemma totalDegree_w31Term (a b q k : Fin n) :
    (w31Term n a b q k).1.totalDegree ≤ 4 ∧ (w31Term n a b q k).2.totalDegree ≤ 4 := by
  unfold w31Term
  have h4 := totalDegree_cMul
    (totalDegree_cMul (totalDegree_cMul (totalDegree_zTwo n a) (totalDegree_zTwo n b))
      (totalDegree_zTwo n q)) (totalDegree_zbarTwo n k)
  have h2a := totalDegree_cScale (if a = k then 2 else 0)
    (totalDegree_cMul (totalDegree_zTwo n b) (totalDegree_zTwo n q))
  have h2b := totalDegree_cScale (if b = k then 2 else 0)
    (totalDegree_cMul (totalDegree_zTwo n a) (totalDegree_zTwo n q))
  have h2q := totalDegree_cScale (if q = k then 2 else 0)
    (totalDegree_cMul (totalDegree_zTwo n a) (totalDegree_zTwo n b))
  exact totalDegree_cSub (totalDegree_cSub (totalDegree_cSub h4
    ⟨h2a.1.trans (by decide), h2a.2.trans (by decide)⟩)
    ⟨h2b.1.trans (by decide), h2b.2.trans (by decide)⟩)
    ⟨h2q.1.trans (by decide), h2q.2.trans (by decide)⟩

lemma totalDegree_w22Term (a b j k : Fin n) :
    (w22Term n a b j k).1.totalDegree ≤ 4 ∧ (w22Term n a b j k).2.totalDegree ≤ 4 := by
  unfold w22Term
  have h4 := totalDegree_cMul
    (totalDegree_cMul (totalDegree_zTwo n a) (totalDegree_zTwo n b))
    (totalDegree_cMul (totalDegree_zbarTwo n j) (totalDegree_zbarTwo n k))
  have h1 := totalDegree_cScale (if a = j then 2 else 0)
    (totalDegree_cMul (totalDegree_zTwo n b) (totalDegree_zbarTwo n k))
  have h2 := totalDegree_cScale (if a = k then 2 else 0)
    (totalDegree_cMul (totalDegree_zTwo n b) (totalDegree_zbarTwo n j))
  have h3 := totalDegree_cScale (if b = j then 2 else 0)
    (totalDegree_cMul (totalDegree_zTwo n a) (totalDegree_zbarTwo n k))
  have h4' := totalDegree_cScale (if b = k then 2 else 0)
    (totalDegree_cMul (totalDegree_zTwo n a) (totalDegree_zbarTwo n j))
  have hc : ∀ r : ℝ, (cConst r : CPoly (Fin (n + n))).1.totalDegree ≤ 4
      ∧ (cConst r : CPoly (Fin (n + n))).2.totalDegree ≤ 4 := fun r ↦ by
    dsimp only [cConst]; simp [totalDegree_C]
  exact totalDegree_cAdd (totalDegree_cAdd
    (totalDegree_cSub (totalDegree_cSub (totalDegree_cSub (totalDegree_cSub h4
      ⟨h1.1.trans (by decide), h1.2.trans (by decide)⟩)
      ⟨h2.1.trans (by decide), h2.2.trans (by decide)⟩)
      ⟨h3.1.trans (by decide), h3.2.trans (by decide)⟩)
      ⟨h4'.1.trans (by decide), h4'.2.trans (by decide)⟩) (hc _)) (hc _)

lemma rotDC_w31Term (a b q k : Fin n) :
    rotDC (Jstd n) (w31Term n a b q k)
      = (-(2 * (w31Term n a b q k).2), 2 * (w31Term n a b q k).1) := by
  unfold w31Term
  simp only [rotDC_sub, rotDC_scale, rotDC_mul, rotDC_zTwo, rotDC_zbarTwo]
  apply Prod.ext <;> dsimp only [cSub, cAdd, cMul, cScale] <;> ring

end wick_quartics

end

end Grothe.Chaos.Fourth
