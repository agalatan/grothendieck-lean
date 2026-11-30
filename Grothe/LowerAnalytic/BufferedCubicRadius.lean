import Grothe.LowerAnalytic.RowGaussian
import Grothe.LowerAnalytic.ThirdChaosBridge

/-!
# Sharp `H₂,₁` projection bounds, all-buffer complex PVD, and exact remote cubic energy cap

This module connects the sharp third-chaos `L¹`–`L²` bounds (`ThirdChaosBridge.lean`) to the
Hilbert-space `H₂,₁` and coordinate-frame fibre theory (`WitnessCap.lean`, `RowGaussian.lean`):

1. **Hilbert-space sharp `H₂,₁` `L¹`–`L²` and projection bounds**
   (`integral_norm_H21_lt_sqrt_pi_div_two`, `integral_norm_H21_le_sqrt_pi_div_two`,
   `norm_starProjection_H21_lt_sqrt_pi_div_two`, `norm_starProjection_H21_le`,
   `norm_QkOf_le_sqrt_pi_div_two`):
   for every `ψ ∈ H21 n` with `ψ ≠ 0`, `∫ x, ‖ψ x‖ ∂(stdGaussian (n + n)) < (√π / 2) ‖ψ‖`, and
   every `c ∈ L2G n` with `‖c x‖ ≤ 1` a.e. satisfies `‖(H21 n).starProjection c‖ < √π / 2`.
2. **All-buffer complex PVD** (`Circular.buffered_first_moment_le_sqrt_pi_div_two`,
   `buffered_norm_H21_le_sqrt_pi_div_two`):
   for every circular cubic `(a, b)` (`Chaos3 a`, `Circular J a b`) and every `σ : ℝ`,
   `∫ x, (∫ z : ℂ, √((eval x a + σ * z.re)^2 + (eval x b + σ * z.im)^2) ∂gaussC) ∂(stdGaussian d)`
   `≤ (√π / 2) * √(gaussE d (radU a b) + σ^2)`, proved by lifting `(a, b)` together with `N`
   normalized diagonal `(2, 1)` Wick cubics to `Fin (d + (N + N))`, applying
   `Circular.first_moment_le_sqrt_pi_div_two`, and executing an algebraic 3rd-order smoothed
   Lindeberg swap as `N → ∞` and `ε → 0⁺`.
3. **Exact uninflated all-amplitude remote cubic energy cap** (`pres_sq_add_tOf_sq_le_pi_div_four`):
   in the aligned coordinate frame `(H10 (n + 1)).starProjection h = t • zeta0 n`, pairing `(f, g)`
   against `zeta0 n ± λ • T n 0 pres` at `λ = t / (π / 4 - ‖pres‖^2) ≥ 0` proves
   `‖pres‖^2 + t^2 ≤ π / 4` across the entire physical range `t ∈ [0, √π / 2]`.
-/

set_option warningAsError true

open MeasureTheory ProbabilityTheory Real Set MvPolynomial Grothe.Lower
open scoped ComplexConjugate

namespace Grothe.LowerAnalytic

noncomputable section

/-! ### Section 1: Sharp `H₂,₁` `L¹`–`L²` and projection norm bounds -/

/-- **Sharp `L¹` bound on unit `H₂,₁`**: every unit `ψ ∈ H21 n` satisfies
`∫ x, ‖ψ x‖ ∂(stdGaussian (n + n)) < √π / 2`. -/
theorem integral_norm_H21_lt_sqrt_pi_div_two_unit (n : ℕ) {ψ : L2G n} (hψ : ψ ∈ H21 n)
    (h1 : ‖ψ‖ = 1) :
    ∫ x, ‖ψ x‖ ∂(stdGaussian (n + n)) < √Real.pi / 2 := by
  obtain ⟨A, B, hA, hc, haa, hae⟩ := law_of_unit_H21 n hψ h1
  have hlt := first_moment_lt_sqrt_pi_div_two_unit A B hA haa hc
  refine lt_of_eq_of_lt ?_ hlt
  refine integral_congr_ae (hae.mono fun x hx ↦ ?_)
  dsimp only
  rw [hx, Complex.norm_def, Complex.normSq_mk, radU]
  simp only [map_add, map_mul]

/-- **Sharp `L¹`–`L²` inequality on `H₂,₁`, strict form**: every nonzero `ψ ∈ H21 n` satisfies
`∫ x, ‖ψ x‖ ∂(stdGaussian (n + n)) < (√π / 2) * ‖ψ‖`. -/
theorem integral_norm_H21_lt_sqrt_pi_div_two (n : ℕ) {ψ : L2G n} (hψ : ψ ∈ H21 n)
    (hne : ψ ≠ 0) :
    ∫ x, ‖ψ x‖ ∂(stdGaussian (n + n)) < (√Real.pi / 2) * ‖ψ‖ := by
  have hpos : 0 < ‖ψ‖ := norm_pos_iff.mpr hne
  set u : L2G n := ((‖ψ‖ : ℂ)⁻¹) • ψ
  have hu_mem : u ∈ H21 n := Submodule.smul_mem _ _ hψ
  have hu_norm : ‖u‖ = 1 := by
    rw [norm_smul, norm_inv, Complex.norm_real, Real.norm_eq_abs, abs_norm,
      inv_mul_cancel₀ hpos.ne']
  have hunit := integral_norm_H21_lt_sqrt_pi_div_two_unit n hu_mem hu_norm
  have hscale : ∫ x, ‖u x‖ ∂(stdGaussian (n + n))
      = ‖ψ‖⁻¹ * ∫ x, ‖ψ x‖ ∂(stdGaussian (n + n)) := by
    rw [← integral_const_mul]
    refine integral_congr_ae ?_
    filter_upwards [Lp.coeFn_smul ((‖ψ‖ : ℂ)⁻¹) ψ] with x hx
    rw [hx, Pi.smul_apply, norm_smul, norm_inv, Complex.norm_real, Real.norm_eq_abs, abs_norm]
  rw [hscale] at hunit
  have hmul := mul_lt_mul_of_pos_left hunit hpos
  rw [← mul_assoc, mul_inv_cancel₀ hpos.ne', one_mul] at hmul
  linarith

/-- **Sharp `L¹`–`L²` inequality on `H₂,₁`**: every `ψ ∈ H21 n` satisfies
`∫ x, ‖ψ x‖ ∂(stdGaussian (n + n)) ≤ (√π / 2) * ‖ψ‖`. -/
theorem integral_norm_H21_le_sqrt_pi_div_two (n : ℕ) {ψ : L2G n} (hψ : ψ ∈ H21 n) :
    ∫ x, ‖ψ x‖ ∂(stdGaussian (n + n)) ≤ (√Real.pi / 2) * ‖ψ‖ := by
  by_cases hne : ψ = 0
  · rw [hne, norm_zero, mul_zero]
    refine le_of_eq (integral_eq_zero_of_ae ?_)
    filter_upwards [Lp.coeFn_zero ℂ 2 (stdGaussian (n + n))] with x hx
    rw [hx]; simp
  · exact (integral_norm_H21_lt_sqrt_pi_div_two n hψ hne).le

private lemma norm_sq_starProjection_le_l1 (n : ℕ) (K : Submodule ℂ (L2G n))
    [K.HasOrthogonalProjection] {c : L2G n} (hc : ∀ᵐ x ∂(stdGaussian (n + n)), ‖c x‖ ≤ 1) :
    ‖K.starProjection c‖ ^ 2 ≤ ∫ x, ‖K.starProjection c x‖ ∂(stdGaussian (n + n)) := by
  rw [← re_inner_starProjection K c]
  calc (inner ℂ c (K.starProjection c)).re
      ≤ ‖inner ℂ c (K.starProjection c)‖ := Complex.re_le_norm _
    _ ≤ ∫ x, ‖conj (c x) * K.starProjection c x‖ ∂(stdGaussian (n + n)) := by
        rw [inner_L2]
        exact norm_integral_le_integral_norm _
    _ ≤ ∫ x, ‖K.starProjection c x‖ ∂(stdGaussian (n + n)) :=
        integral_mono_of_nonneg (Filter.Eventually.of_forall fun _ ↦ norm_nonneg _)
          ((Lp.memLp _).integrable one_le_two).norm (by
            filter_upwards [hc] with x hx
            rw [norm_mul, Complex.norm_conj]
            exact mul_le_of_le_one_left (norm_nonneg _) hx)

/-- **Strict projection norm bound on `H₂,₁`**: for every `c : L2G n` with `‖c x‖ ≤ 1` a.e.,
`‖(H21 n).starProjection c‖ < √π / 2`. -/
theorem norm_starProjection_H21_lt_sqrt_pi_div_two (n : ℕ) {c : L2G n}
    (hc : ∀ᵐ x ∂(stdGaussian (n + n)), ‖c x‖ ≤ 1) :
    ‖(H21 n).starProjection c‖ < √Real.pi / 2 := by
  set w := (H21 n).starProjection c
  by_cases hw : w = 0
  · rw [hw, norm_zero]
    positivity
  · have hpos : 0 < ‖w‖ := norm_pos_iff.mpr hw
    have hw_mem : w ∈ H21 n := (H21 n).starProjection_apply_mem c
    have hl1 := integral_norm_H21_lt_sqrt_pi_div_two n hw_mem hw
    have hsq : ‖w‖ ^ 2 ≤ ∫ x, ‖w x‖ ∂(stdGaussian (n + n)) :=
      norm_sq_starProjection_le_l1 n (H21 n) hc
    have hlt : ‖w‖ * ‖w‖ < (√Real.pi / 2) * ‖w‖ := by nlinarith
    exact lt_of_mul_lt_mul_right hlt hpos.le

/-- **Sharp projection norm bound on `H₂,₁`**: for every `c : L2G n` with `‖c x‖ ≤ 1` a.e.,
`‖(H21 n).starProjection c‖ ≤ √π / 2`. -/
theorem norm_starProjection_H21_le (n : ℕ) {c : L2G n}
    (hc : ∀ᵐ x ∂(stdGaussian (n + n)), ‖c x‖ ≤ 1) :
    ‖(H21 n).starProjection c‖ ≤ √Real.pi / 2 :=
  (norm_starProjection_H21_lt_sqrt_pi_div_two n hc).le

/-- **Sharp cubic difference projection bound** `‖QkOf n f g‖ < √π / 2` for unimodular `(f, g)`. -/
theorem norm_QkOf_lt_sqrt_pi_div_two (n : ℕ) {f g : L2G n}
    (hf : f ∈ Unimod (stdGaussian (n + n))) (hg : g ∈ Unimod (stdGaussian (n + n))) :
    ‖QkOf n f g‖ < √Real.pi / 2 :=
  norm_starProjection_H21_lt_sqrt_pi_div_two n (norm_kOf_le n hf hg)

/-- **Sharp cubic difference projection bound** `‖QkOf n f g‖ ≤ √π / 2` for unimodular `(f, g)`. -/
theorem norm_QkOf_le_sqrt_pi_div_two (n : ℕ) {f g : L2G n}
    (hf : f ∈ Unimod (stdGaussian (n + n))) (hg : g ∈ Unimod (stdGaussian (n + n))) :
    ‖QkOf n f g‖ ≤ √Real.pi / 2 :=
  (norm_QkOf_lt_sqrt_pi_div_two n hf hg).le

/-- **Strict remote residual scale bound** `‖pres‖ < √π / 2` in the fibre frame. -/
theorem norm_pres_lt_sqrt_pi_div_two {n : ℕ} {ft gt : (Fin ((n + 1) + (n + 1)) → ℝ) → ℂ}
    (hfm : Measurable ft) (hgm : Measurable gt)
    (hfb : ∀ x, ‖ft x‖ ≤ 1) (hgb : ∀ x, ‖gt x‖ ≤ 1) :
    ‖pres hfm hgm hfb hgb‖ < √Real.pi / 2 := by
  refine norm_starProjection_H21_lt_sqrt_pi_div_two n ?_
  filter_upwards [cfL_ae (measurable_kt hfm hgm) (norm_kt_le hfb hgb) 0] with y hy
  rw [cK, hy, ← cbound_zero]
  exact norm_cf_le (norm_kt_le hfb hgb) 0 y

/-- **Remote residual scale bound** `‖pres‖ ≤ √π / 2` in the fibre frame. -/
theorem norm_pres_le_sqrt_pi_div_two {n : ℕ} {ft gt : (Fin ((n + 1) + (n + 1)) → ℝ) → ℂ}
    (hfm : Measurable ft) (hgm : Measurable gt)
    (hfb : ∀ x, ‖ft x‖ ≤ 1) (hgb : ∀ x, ‖gt x‖ ≤ 1) :
    ‖pres hfm hgm hfb hgb‖ ≤ √Real.pi / 2 :=
  (norm_pres_lt_sqrt_pi_div_two hfm hgm hfb hgb).le

/-! ### Section 2: Lifting `Chaos3` and `Circular` across independent Gaussian blocks -/

private lemma pderiv_rename_of_notMem_range {ι κ : Type*} [DecidableEq κ] (f : ι → κ) {k : κ}
    (hk : k ∉ Set.range f) (p : MvPolynomial ι ℝ) :
    pderiv k (rename f p) = 0 := by
  induction p using MvPolynomial.induction_on with
  | C a => simp
  | add p q hp hq => simp [map_add, hp, hq]
  | mul_X p i hp =>
    have hne : f i ≠ k := fun h ↦ hk ⟨i, h⟩
    simp [map_mul, rename_X, hp, pderiv_X_of_ne hne]

private lemma ouL_rename {ι κ : Type*} [Fintype ι] [Fintype κ] [DecidableEq ι] [DecidableEq κ]
    {f : ι → κ} (hf : Function.Injective f) (p : MvPolynomial ι ℝ) :
    ouL (rename f p) = rename f (ouL p) := by
  rw [ouL_apply, ouL_apply, map_sum]
  simp_rw [map_sub, map_mul, rename_X]
  rw [← Finset.sum_subset (Finset.subset_univ (Finset.univ.image f))]
  · rw [Finset.sum_image (fun i _ j _ h ↦ hf h)]
    refine Finset.sum_congr rfl fun i _ ↦ ?_
    rw [pderiv_rename hf, pderiv_rename hf]
  · intro k _ hk
    have hkr : k ∉ Set.range f := fun ⟨i, hi⟩ ↦ hk (Finset.mem_image.mpr ⟨i, Finset.mem_univ _, hi⟩)
    rw [pderiv_rename_of_notMem_range f hkr p, map_zero, mul_zero, sub_zero]

private lemma Chaos3.rename_inj {ι κ : Type*} [Fintype ι] [Fintype κ] [DecidableEq ι]
    [DecidableEq κ] {f : ι → κ} (hf : Function.Injective f) {p : MvPolynomial ι ℝ}
    (hp : Chaos3 p) : Chaos3 (rename f p) where
  eig := by rw [ouL_rename hf, hp.eig, map_neg, map_mul, map_ofNat]
  cubic i j k := by
    by_cases hk : k ∈ Set.range f
    · obtain ⟨k₀, rfl⟩ := hk
      rw [pderiv_rename hf]
      by_cases hj : j ∈ Set.range f
      · obtain ⟨j₀, rfl⟩ := hj
        rw [pderiv_rename hf]
        by_cases hi : i ∈ Set.range f
        · obtain ⟨i₀, rfl⟩ := hi
          rw [pderiv_rename hf]
          obtain ⟨t, ht⟩ := hp.cubic i₀ j₀ k₀
          exact ⟨t, by rw [ht, rename_C]⟩
        · exact ⟨0, by rw [pderiv_rename_of_notMem_range f hi, map_zero]⟩
      · exact ⟨0, by rw [pderiv_rename_of_notMem_range f hj, map_zero, map_zero]⟩
    · exact ⟨0, by rw [pderiv_rename_of_notMem_range f hk, map_zero, map_zero, map_zero]⟩

private def Jsum {d₁ d₂ : ℕ} (J₁ : Fin d₁ → Fin d₁ → ℝ) (J₂ : Fin d₂ → Fin d₂ → ℝ) :
    Fin (d₁ + d₂) → Fin (d₁ + d₂) → ℝ :=
  Fin.addCases
    (fun i ↦ Fin.addCases (fun j ↦ J₁ i j) (fun _ ↦ 0))
    (fun i ↦ Fin.addCases (fun _ ↦ 0) (fun j ↦ J₂ i j))

private lemma Jsum_LL {d₁ d₂ : ℕ} (J₁ : Fin d₁ → Fin d₁ → ℝ) (J₂ : Fin d₂ → Fin d₂ → ℝ)
    (i j : Fin d₁) : Jsum J₁ J₂ (Fin.castAdd d₂ i) (Fin.castAdd d₂ j) = J₁ i j := by
  simp [Jsum]

private lemma Jsum_LR {d₁ d₂ : ℕ} (J₁ : Fin d₁ → Fin d₁ → ℝ) (J₂ : Fin d₂ → Fin d₂ → ℝ)
    (i : Fin d₁) (j : Fin d₂) : Jsum J₁ J₂ (Fin.castAdd d₂ i) (Fin.natAdd d₁ j) = 0 := by
  simp [Jsum]

private lemma Jsum_RL {d₁ d₂ : ℕ} (J₁ : Fin d₁ → Fin d₁ → ℝ) (J₂ : Fin d₂ → Fin d₂ → ℝ)
    (i : Fin d₂) (j : Fin d₁) : Jsum J₁ J₂ (Fin.natAdd d₁ i) (Fin.castAdd d₂ j) = 0 := by
  simp [Jsum]

private lemma Jsum_RR {d₁ d₂ : ℕ} (J₁ : Fin d₁ → Fin d₁ → ℝ) (J₂ : Fin d₂ → Fin d₂ → ℝ)
    (i j : Fin d₂) : Jsum J₁ J₂ (Fin.natAdd d₁ i) (Fin.natAdd d₁ j) = J₂ i j := by
  simp [Jsum]

private lemma notMem_range_castAdd {d₁ d₂ : ℕ} (j : Fin d₂) :
    Fin.natAdd d₁ j ∉ Set.range (Fin.castAdd d₂) := by
  rintro ⟨i, hi⟩
  have h := congrArg Fin.val hi
  simp only [Fin.val_castAdd, Fin.val_natAdd] at h
  omega

private lemma notMem_range_natAdd {d₁ d₂ : ℕ} (i : Fin d₁) :
    Fin.castAdd d₂ i ∉ Set.range (Fin.natAdd d₁) := by
  rintro ⟨j, hj⟩
  have h := congrArg Fin.val hj
  simp only [Fin.val_castAdd, Fin.val_natAdd] at h
  omega

private lemma rotD_Jsum_left {d₁ d₂ : ℕ} (J₁ : Fin d₁ → Fin d₁ → ℝ) (J₂ : Fin d₂ → Fin d₂ → ℝ)
    (P : MvPolynomial (Fin d₁) ℝ) :
    rotD (Jsum J₁ J₂) (rename (Fin.castAdd d₂) P) = rename (Fin.castAdd d₂) (rotD J₁ P) := by
  rw [rotD, rotD, map_sum]
  simp_rw [Fin.sum_univ_add, Jsum_LL, Jsum_LR, Jsum_RL, Jsum_RR, map_zero, zero_mul,
    Finset.sum_const_zero, zero_add, add_zero]
  have hr : ∑ x : Fin d₂, ∑ x_1 : Fin d₂, C (J₂ x_1 x) *
      (X (Fin.natAdd d₁ x_1) * pderiv (Fin.natAdd d₁ x) (rename (Fin.castAdd d₂) P)) = 0 := by
    refine Finset.sum_eq_zero fun x _ ↦ Finset.sum_eq_zero fun x_1 _ ↦ ?_
    rw [pderiv_rename_of_notMem_range _ (notMem_range_castAdd x), mul_zero, mul_zero]
  rw [hr, add_zero]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  rw [map_sum]
  refine Finset.sum_congr rfl fun j _ ↦ ?_
  rw [pderiv_rename (Fin.castAdd_injective d₁ d₂)]
  simp only [map_mul, rename_C, rename_X]

private lemma rotD_Jsum_right {d₁ d₂ : ℕ} (J₁ : Fin d₁ → Fin d₁ → ℝ) (J₂ : Fin d₂ → Fin d₂ → ℝ)
    (Q : MvPolynomial (Fin d₂) ℝ) :
    rotD (Jsum J₁ J₂) (rename (Fin.natAdd d₁) Q) = rename (Fin.natAdd d₁) (rotD J₂ Q) := by
  rw [rotD, rotD, map_sum]
  simp_rw [Fin.sum_univ_add, Jsum_LL, Jsum_LR, Jsum_RL, Jsum_RR, map_zero, zero_mul,
    Finset.sum_const_zero, zero_add, add_zero]
  have hl : ∑ x : Fin d₁, ∑ x_1 : Fin d₁, C (J₁ x_1 x) *
      (X (Fin.castAdd d₂ x_1) * pderiv (Fin.castAdd d₂ x) (rename (Fin.natAdd d₁) Q)) = 0 := by
    refine Finset.sum_eq_zero fun x _ ↦ Finset.sum_eq_zero fun x_1 _ ↦ ?_
    rw [pderiv_rename_of_notMem_range _ (notMem_range_natAdd x), mul_zero, mul_zero]
  rw [hl, zero_add]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  rw [map_sum]
  refine Finset.sum_congr rfl fun j _ ↦ ?_
  rw [pderiv_rename (Fin.natAdd_injective d₂ d₁)]
  simp only [map_mul, rename_C, rename_X]

private lemma Circular.sum {d₁ d₂ : ℕ} {J₁ : Fin d₁ → Fin d₁ → ℝ} {J₂ : Fin d₂ → Fin d₂ → ℝ}
    {a₁ b₁ : MvPolynomial (Fin d₁) ℝ} {a₂ b₂ : MvPolynomial (Fin d₂) ℝ}
    (hc₁ : Circular J₁ a₁ b₁) (hc₂ : Circular J₂ a₂ b₂) :
    Circular (Jsum J₁ J₂)
      (rename (Fin.castAdd d₂) a₁ + rename (Fin.natAdd d₁) a₂)
      (rename (Fin.castAdd d₂) b₁ + rename (Fin.natAdd d₁) b₂) where
  anti i j := by
    induction i using Fin.addCases with
    | left i =>
      induction j using Fin.addCases with
      | left j => simp [Jsum_LL, hc₁.anti i j]
      | right j => simp [Jsum_LR, Jsum_RL]
    | right i =>
      induction j using Fin.addCases with
      | left j => simp [Jsum_RL, Jsum_LR]
      | right j => simp [Jsum_RR, hc₂.anti i j]
  sq_diag i := by
    induction i using Fin.addCases with
    | left i =>
      rw [Fin.sum_univ_add]
      simp [Jsum_LL, Jsum_LR, hc₁.sq_diag i]
    | right i =>
      rw [Fin.sum_univ_add]
      simp [Jsum_RL, Jsum_RR, hc₂.sq_diag i]
  sq_off i k hik := by
    induction i using Fin.addCases with
    | left i =>
      induction k using Fin.addCases with
      | left k =>
        have hne : i ≠ k := fun h ↦ hik (h ▸ rfl)
        rw [Fin.sum_univ_add]
        simp [Jsum_LL, Jsum_LR, hc₁.sq_off i k hne]
      | right k =>
        rw [Fin.sum_univ_add]
        simp [Jsum_LL, Jsum_LR, Jsum_RR]
    | right i =>
      induction k using Fin.addCases with
      | left k =>
        rw [Fin.sum_univ_add]
        simp [Jsum_LL, Jsum_RL, Jsum_RR]
      | right k =>
        have hne : i ≠ k := fun h ↦ hik (h ▸ rfl)
        rw [Fin.sum_univ_add]
        simp [Jsum_RL, Jsum_RR, hc₂.sq_off i k hne]
  da := by
    rw [rotD_add, rotD_Jsum_left, rotD_Jsum_right, hc₁.da, hc₂.da, map_neg, map_neg, neg_add]
  db := by
    rw [rotD_add, rotD_Jsum_left, rotD_Jsum_right, hc₁.db, hc₂.db]

/-- Product-Gaussian measurable equivalence `(Fin d₁ → ℝ) × (Fin d₂ → ℝ) ≃ᵐ (Fin (d₁ + d₂) → ℝ)`. -/
private def joinFin (d₁ d₂ : ℕ) :
    (Fin d₁ → ℝ) × (Fin d₂ → ℝ) ≃ᵐ (Fin (d₁ + d₂) → ℝ) :=
  (MeasurableEquiv.sumPiEquivProdPi (fun _ : Fin d₁ ⊕ Fin d₂ ↦ ℝ)).symm.trans
    (MeasurableEquiv.piCongrLeft (fun _ : Fin (d₁ + d₂) ↦ ℝ) finSumFinEquiv)

private lemma measurePreserving_joinFin (d₁ d₂ : ℕ) :
    MeasurePreserving (joinFin d₁ d₂) ((stdGaussian d₁).prod (stdGaussian d₂))
      (stdGaussian (d₁ + d₂)) :=
  (measurePreserving_piCongrLeft (fun _ : Fin (d₁ + d₂) ↦ gaussianReal 0 1) finSumFinEquiv).comp
    (measurePreserving_sumPiEquivProdPi_symm (fun _ : Fin d₁ ⊕ Fin d₂ ↦ gaussianReal 0 1))

private lemma joinFin_castAdd {d₁ d₂ : ℕ} (x : Fin d₁ → ℝ) (y : Fin d₂ → ℝ) (i : Fin d₁) :
    joinFin d₁ d₂ (x, y) (Fin.castAdd d₂ i) = x i := by
  change (MeasurableEquiv.piCongrLeft (fun _ : Fin (d₁ + d₂) ↦ ℝ) finSumFinEquiv)
    ((MeasurableEquiv.sumPiEquivProdPi (fun _ : Fin d₁ ⊕ Fin d₂ ↦ ℝ)).symm (x, y))
    (finSumFinEquiv (Sum.inl i)) = x i
  rw [MeasurableEquiv.coe_piCongrLeft, Equiv.piCongrLeft_apply_apply]
  rfl

private lemma joinFin_natAdd {d₁ d₂ : ℕ} (x : Fin d₁ → ℝ) (y : Fin d₂ → ℝ) (j : Fin d₂) :
    joinFin d₁ d₂ (x, y) (Fin.natAdd d₁ j) = y j := by
  change (MeasurableEquiv.piCongrLeft (fun _ : Fin (d₁ + d₂) ↦ ℝ) finSumFinEquiv)
    ((MeasurableEquiv.sumPiEquivProdPi (fun _ : Fin d₁ ⊕ Fin d₂ ↦ ℝ)).symm (x, y))
    (finSumFinEquiv (Sum.inr j)) = y j
  rw [MeasurableEquiv.coe_piCongrLeft, Equiv.piCongrLeft_apply_apply]
  rfl

private lemma integral_stdGaussian_add {d₁ d₂ : ℕ} {G : (Fin (d₁ + d₂) → ℝ) → ℝ}
    (hG : Integrable G (stdGaussian (d₁ + d₂))) :
    ∫ u, G u ∂(stdGaussian (d₁ + d₂))
      = ∫ x, (∫ y, G (joinFin d₁ d₂ (x, y)) ∂(stdGaussian d₂)) ∂(stdGaussian d₁) := by
  have hm := measurePreserving_joinFin d₁ d₂
  have hi : Integrable (fun p ↦ G (joinFin d₁ d₂ p)) ((stdGaussian d₁).prod (stdGaussian d₂)) :=
    (hm.integrable_comp_emb (joinFin d₁ d₂).measurableEmbedding).2 hG
  rw [← hm.integral_comp' G, integral_prod _ hi]

/-! ### Section 3: Algebraic 3rd-order smoothed Lindeberg swap and all-buffer complex PVD -/

private def smoothNorm (ε : ℝ) (w : ℂ) : ℝ := √(Complex.normSq w + ε ^ 2)

private lemma continuous_smoothNorm (ε : ℝ) : Continuous (smoothNorm ε) :=
  Real.continuous_sqrt.comp (Complex.continuous_normSq.add continuous_const)

private lemma smoothNorm_nonneg (ε : ℝ) (w : ℂ) : 0 ≤ smoothNorm ε w :=
  Real.sqrt_nonneg _

private lemma norm_le_smoothNorm (ε : ℝ) (w : ℂ) : ‖w‖ ≤ smoothNorm ε w := by
  rw [Complex.norm_def, smoothNorm]
  exact Real.sqrt_le_sqrt (by linarith [sq_nonneg ε])

private lemma smoothNorm_le_norm_add (ε : ℝ) (hε : 0 ≤ ε) (w : ℂ) :
    smoothNorm ε w ≤ ‖w‖ + ε := by
  rw [smoothNorm, Real.sqrt_le_left (by positivity), Complex.normSq_eq_norm_sq]
  nlinarith [norm_nonneg w]

private def taylor2 (ε : ℝ) (w₀ δ : ℂ) : ℝ :=
  let r := smoothNorm ε w₀
  let L := 2 * (w₀.re * δ.re + w₀.im * δ.im)
  let Q := Complex.normSq δ
  r + L / (2 * r) + Q / (2 * r) - L ^ 2 / (8 * r ^ 3)

private lemma abs_taylor2_aux (ε r L q s' T : ℝ)
    (hε : 0 < ε) (hr_ge : ε ≤ r) (hq0 : 0 ≤ q)
    (hL_sq : L ^ 2 ≤ 4 * r ^ 2 * q ^ 2) (hs'0 : 0 ≤ s')
    (hs'_sq : s' ^ 2 = r ^ 2 + L + q ^ 2)
    (hT_eq : T = r + L / (2 * r) + (q ^ 2 / (2 * r) - L ^ 2 / (8 * r ^ 3))) :
    |s' - T| ≤ (13 / ε ^ 2) * q ^ 3 := by
  have hr0 : 0 < r := lt_of_lt_of_le hε hr_ge
  have hL_abs : |L| ≤ 2 * r * q := by
    have hsq : L ^ 2 ≤ (2 * r * q) ^ 2 := by
      calc L ^ 2 ≤ 4 * r ^ 2 * q ^ 2 := hL_sq
        _ = (2 * r * q) ^ 2 := by ring
    exact abs_le.mpr (abs_le_of_sq_le_sq' hsq (by positivity))
  have hL_lo : -(2 * r * q) ≤ L := (abs_le.mp hL_abs).1
  have hL_hi : L ≤ 2 * r * q := (abs_le.mp hL_abs).2
  have hquad_nn : 0 ≤ q ^ 2 / (2 * r) - L ^ 2 / (8 * r ^ 3) := by
    rw [sub_nonneg, div_le_div_iff₀ (by positivity : 0 < 8 * r ^ 3) (by positivity : 0 < 2 * r)]
    calc L ^ 2 * (2 * r) ≤ (4 * r ^ 2 * q ^ 2) * (2 * r) :=
          mul_le_mul_of_nonneg_right hL_sq (by positivity)
      _ = q ^ 2 * (8 * r ^ 3) := by ring
  have hquad_hi : q ^ 2 / (2 * r) - L ^ 2 / (8 * r ^ 3) ≤ q ^ 2 / (2 * r) := by
    have : 0 ≤ L ^ 2 / (8 * r ^ 3) := by positivity
    linarith
  have hL_div_lo : -q ≤ L / (2 * r) := by
    rw [le_div_iff₀ (by positivity)]
    linarith
  have hL_div_hi : L / (2 * r) ≤ q := by
    rw [div_le_iff₀ (by positivity)]
    linarith
  have hT_lo : r - q ≤ T := by linarith [hT_eq, hL_div_lo, hquad_nn]
  have hT_hi : T ≤ r + q + q ^ 2 / (2 * r) := by linarith [hT_eq, hL_div_hi, hquad_hi]
  rcases le_or_gt q (r / 2) with hsmall | hlarge
  · have hT_half : r / 2 ≤ T := by linarith [hT_lo, hsmall]
    have hsum_half : r / 2 ≤ s' + T := by linarith [hs'0, hT_half]
    have alg : 64 * r ^ 6 * (T ^ 2 - s' ^ 2)
        = 32 * r ^ 4 * L * q ^ 2 + 16 * r ^ 4 * (q ^ 2) ^ 2 - 8 * r ^ 2 * L ^ 3
          - 8 * r ^ 2 * q ^ 2 * L ^ 2 + L ^ 4 := by
      rw [hT_eq, hs'_sq]
      field_simp [hr0.ne']
      ring
    have h_abs_alg : 64 * r ^ 6 * |T ^ 2 - s' ^ 2| ≤ 160 * r ^ 5 * q ^ 3 := by
      have h64 : (0 : ℝ) ≤ 64 * r ^ 6 := by positivity
      rw [← abs_of_nonneg h64, ← abs_mul, alg]
      have b1 : |32 * r ^ 4 * L * q ^ 2| ≤ 64 * r ^ 5 * q ^ 3 := by
        rw [show 32 * r ^ 4 * L * q ^ 2 = (32 * r ^ 4 * q ^ 2) * L by ring,
          abs_mul, abs_of_nonneg (by positivity)]
        calc (32 * r ^ 4 * q ^ 2) * |L|
            ≤ (32 * r ^ 4 * q ^ 2) * (2 * r * q) :=
              mul_le_mul_of_nonneg_left hL_abs (by positivity)
          _ = 64 * r ^ 5 * q ^ 3 := by ring
      have b2 : |16 * r ^ 4 * (q ^ 2) ^ 2| ≤ 8 * r ^ 5 * q ^ 3 := by
        rw [abs_of_nonneg (by positivity)]
        calc 16 * r ^ 4 * (q ^ 2) ^ 2 = (16 * r ^ 4 * q ^ 3) * q := by ring
          _ ≤ (16 * r ^ 4 * q ^ 3) * (r / 2) :=
              mul_le_mul_of_nonneg_left hsmall (by positivity)
          _ = 8 * r ^ 5 * q ^ 3 := by ring
      have b3 : |8 * r ^ 2 * L ^ 3| ≤ 64 * r ^ 5 * q ^ 3 := by
        rw [abs_mul, abs_of_nonneg (by positivity : 0 ≤ 8 * r ^ 2), abs_pow]
        calc 8 * r ^ 2 * |L| ^ 3
            ≤ 8 * r ^ 2 * (2 * r * q) ^ 3 :=
              mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (abs_nonneg L) hL_abs 3) (by positivity)
          _ = 64 * r ^ 5 * q ^ 3 := by ring
      have b4 : |8 * r ^ 2 * q ^ 2 * L ^ 2| ≤ 16 * r ^ 5 * q ^ 3 := by
        rw [abs_of_nonneg (by positivity)]
        calc 8 * r ^ 2 * q ^ 2 * L ^ 2
            ≤ 8 * r ^ 2 * q ^ 2 * (4 * r ^ 2 * q ^ 2) :=
              mul_le_mul_of_nonneg_left hL_sq (by positivity)
          _ = (32 * r ^ 4 * q ^ 3) * q := by ring
          _ ≤ (32 * r ^ 4 * q ^ 3) * (r / 2) :=
              mul_le_mul_of_nonneg_left hsmall (by positivity)
          _ = 16 * r ^ 5 * q ^ 3 := by ring
      have b5 : |L ^ 4| ≤ 8 * r ^ 5 * q ^ 3 := by
        rw [abs_of_nonneg (by positivity)]
        calc L ^ 4 = (L ^ 2) ^ 2 := by ring
          _ ≤ (4 * r ^ 2 * q ^ 2) ^ 2 := pow_le_pow_left₀ (sq_nonneg L) hL_sq 2
          _ = (16 * r ^ 4 * q ^ 3) * q := by ring
          _ ≤ (16 * r ^ 4 * q ^ 3) * (r / 2) :=
              mul_le_mul_of_nonneg_left hsmall (by positivity)
          _ = 8 * r ^ 5 * q ^ 3 := by ring
      have htri : |32 * r ^ 4 * L * q ^ 2 + 16 * r ^ 4 * (q ^ 2) ^ 2 - 8 * r ^ 2 * L ^ 3
          - 8 * r ^ 2 * q ^ 2 * L ^ 2 + L ^ 4|
          ≤ |32 * r ^ 4 * L * q ^ 2| + |16 * r ^ 4 * (q ^ 2) ^ 2| + |8 * r ^ 2 * L ^ 3|
            + |8 * r ^ 2 * q ^ 2 * L ^ 2| + |L ^ 4| := by
        calc |32 * r ^ 4 * L * q ^ 2 + 16 * r ^ 4 * (q ^ 2) ^ 2 - 8 * r ^ 2 * L ^ 3
              - 8 * r ^ 2 * q ^ 2 * L ^ 2 + L ^ 4|
            ≤ |32 * r ^ 4 * L * q ^ 2 + 16 * r ^ 4 * (q ^ 2) ^ 2 - 8 * r ^ 2 * L ^ 3
              - 8 * r ^ 2 * q ^ 2 * L ^ 2| + |L ^ 4| := abs_add_le _ _
          _ ≤ |32 * r ^ 4 * L * q ^ 2 + 16 * r ^ 4 * (q ^ 2) ^ 2 - 8 * r ^ 2 * L ^ 3|
              + |8 * r ^ 2 * q ^ 2 * L ^ 2| + |L ^ 4| := by gcongr; exact abs_sub _ _
          _ ≤ |32 * r ^ 4 * L * q ^ 2 + 16 * r ^ 4 * (q ^ 2) ^ 2| + |8 * r ^ 2 * L ^ 3|
              + |8 * r ^ 2 * q ^ 2 * L ^ 2| + |L ^ 4| := by gcongr; exact abs_sub _ _
          _ ≤ _ := by gcongr; exact abs_add_le _ _
      linarith
    have hdiff_prod : |T ^ 2 - s' ^ 2| = (s' + T) * |s' - T| := by
      have : T ^ 2 - s' ^ 2 = -(s' + T) * (s' - T) := by ring
      rw [this, abs_mul, abs_neg, abs_of_nonneg (by linarith [hsum_half, hr0])]
    have hstep1 : (r / 2) * |s' - T| ≤ |T ^ 2 - s' ^ 2| := by
      rw [hdiff_prod]
      exact mul_le_mul_of_nonneg_right hsum_half (abs_nonneg _)
    have hstep2 : (32 * r ^ 5) * (r ^ 2 * |s' - T|) ≤ (32 * r ^ 5) * (5 * q ^ 3) := by
      calc (32 * r ^ 5) * (r ^ 2 * |s' - T|)
          = (64 * r ^ 6) * ((r / 2) * |s' - T|) := by ring
        _ ≤ (64 * r ^ 6) * |T ^ 2 - s' ^ 2| := mul_le_mul_of_nonneg_left hstep1 (by positivity)
        _ ≤ 160 * r ^ 5 * q ^ 3 := h_abs_alg
        _ = (32 * r ^ 5) * (5 * q ^ 3) := by ring
    have hstep3 : r ^ 2 * |s' - T| ≤ 5 * q ^ 3 :=
      le_of_mul_le_mul_left hstep2 (by positivity)
    have hstep4 : ε ^ 2 * |s' - T| ≤ 5 * q ^ 3 :=
      (mul_le_mul_of_nonneg_right (pow_le_pow_left₀ hε.le hr_ge 2) (abs_nonneg _)).trans hstep3
    rw [div_mul_eq_mul_div, le_div_iff₀ (by positivity)]
    have hq3_nn : 0 ≤ q ^ 3 := by positivity
    linarith [hstep4]
  · have hr_le_2q : r ≤ 2 * q := by linarith
    have he_le_2q : ε ≤ 2 * q := le_trans hr_ge hr_le_2q
    have hs'_hi : s' ≤ r + q := by
      have hsq : s' ^ 2 ≤ (r + q) ^ 2 := by
        rw [hs'_sq]
        have : r ^ 2 + L + q ^ 2 ≤ r ^ 2 + 2 * r * q + q ^ 2 := by linarith [hL_hi]
        linarith [show (r + q) ^ 2 = r ^ 2 + 2 * r * q + q ^ 2 by ring]
      exact (abs_le_of_sq_le_sq' hsq (by positivity)).2
    have he2 : ε ^ 2 ≤ 4 * q ^ 2 := by
      calc ε ^ 2 ≤ (2 * q) ^ 2 := pow_le_pow_left₀ hε.le he_le_2q 2
        _ = 4 * q ^ 2 := by ring
    rw [abs_le]
    constructor
    · have hQ_div : q ^ 2 / (2 * r) ≤ q ^ 2 / (2 * ε) :=
        div_le_div_of_nonneg_left (sq_nonneg q) (by positivity) (by linarith)
      have h1 : T - s' ≤ 3 * q + q ^ 2 / (2 * ε) := by
        linarith [hT_hi, hs'0, hr_le_2q, hQ_div]
      have h2 : ε ^ 2 * (3 * q + q ^ 2 / (2 * ε)) ≤ 13 * q ^ 3 := by
        have h_eq : ε ^ 2 * (q ^ 2 / (2 * ε)) = (ε * q ^ 2) / 2 := by
          field_simp [hε.ne']
        rw [mul_add, h_eq]
        have heq2 : ε * q ^ 2 ≤ 2 * q ^ 3 := by
          have := mul_le_mul_of_nonneg_right he_le_2q (sq_nonneg q)
          linarith [show 2 * q * q ^ 2 = 2 * q ^ 3 by ring]
        have h3q : ε ^ 2 * (3 * q) ≤ 12 * q ^ 3 := by
          have := mul_le_mul_of_nonneg_right he2 (by positivity : 0 ≤ 3 * q)
          linarith [show 4 * q ^ 2 * (3 * q) = 12 * q ^ 3 by ring]
        linarith
      have h3 : 3 * q + q ^ 2 / (2 * ε) ≤ (13 / ε ^ 2) * q ^ 3 := by
        rw [div_mul_eq_mul_div, le_div_iff₀ (by positivity)]
        linarith
      linarith
    · have h1 : s' - T ≤ 2 * q := by linarith [hs'_hi, hT_lo]
      have h2 : ε ^ 2 * (2 * q) ≤ 13 * q ^ 3 := by
        have := mul_le_mul_of_nonneg_right he2 (by positivity : 0 ≤ 2 * q)
        have hq3_nn : 0 ≤ q ^ 3 := by positivity
        linarith [show 4 * q ^ 2 * (2 * q) = 8 * q ^ 3 by ring]
      have h3 : 2 * q ≤ (13 / ε ^ 2) * q ^ 3 := by
        rw [div_mul_eq_mul_div, le_div_iff₀ (by positivity)]
        linarith
      linarith

/-- Pure-algebraic 3rd-order Taylor remainder for `√(Complex.normSq (w₀ + δ) + ε^2)`. -/
private lemma abs_smoothNorm_sub_taylor2_le {ε : ℝ} (hε : 0 < ε) (w₀ δ : ℂ) :
    |smoothNorm ε (w₀ + δ) - taylor2 ε w₀ δ| ≤ (13 / ε ^ 2) * ‖δ‖ ^ 3 := by
  have hr2 : (smoothNorm ε w₀) ^ 2 = Complex.normSq w₀ + ε ^ 2 :=
    Real.sq_sqrt (by linarith [Complex.normSq_nonneg w₀, sq_nonneg ε])
  refine abs_taylor2_aux ε (smoothNorm ε w₀) (2 * (w₀.re * δ.re + w₀.im * δ.im)) ‖δ‖
    (smoothNorm ε (w₀ + δ)) (taylor2 ε w₀ δ) hε ?_ (norm_nonneg δ) ?_
    (smoothNorm_nonneg ε (w₀ + δ)) ?_ ?_
  · conv_lhs => rw [← Real.sqrt_sq hε.le]
    exact Real.sqrt_le_sqrt (by linarith [Complex.normSq_nonneg w₀])
  · rw [hr2, ← Complex.normSq_eq_norm_sq]
    simp only [Complex.normSq_apply]
    nlinarith [sq_nonneg (w₀.re * δ.im - w₀.im * δ.re), sq_nonneg (ε * δ.re), sq_nonneg (ε * δ.im)]
  · rw [smoothNorm, Real.sq_sqrt (by linarith [Complex.normSq_nonneg (w₀ + δ), sq_nonneg ε]), hr2,
      ← Complex.normSq_eq_norm_sq]
    simp only [Complex.normSq_apply, Complex.add_re, Complex.add_im]
    ring
  · unfold taylor2
    rw [Complex.normSq_eq_norm_sq]
    ring

private lemma pow_three_le_one_add_pow_four {r : ℝ} (hr : 0 ≤ r) : r ^ 3 ≤ 1 + r ^ 4 := by
  rcases le_or_gt r 1 with h | h
  · have : r ^ 3 ≤ 1 := pow_le_one₀ hr h
    linarith [pow_nonneg hr 4]
  · have : r ^ 3 ≤ r ^ 4 := pow_le_pow_right₀ h.le (by omega)
    linarith

/-- First and second moments under `gaussC` of a continuous charge-1 function of unit `L²` norm. -/
private lemma charge1_moments {F : ℂ → ℂ} (hF : Continuous F)
    (h_neg : ∀ z, F (-z) = -F z) (h_I : ∀ z, F (Complex.I * z) = Complex.I * F z)
    (h_int2 : Integrable (fun z ↦ Complex.normSq (F z)) gaussC)
    (h_norm2 : ∫ z, Complex.normSq (F z) ∂gaussC = 1) :
    Integrable F gaussC ∧
    (∫ z, F z ∂gaussC = 0) ∧
    (∫ z, (F z).re ^ 2 ∂gaussC = 1 / 2) ∧
    (∫ z, (F z).im ^ 2 ∂gaussC = 1 / 2) ∧
    (∫ z, (F z).re * (F z).im ∂gaussC = 0) := by
  have hF_int : Integrable F gaussC := by
    refine ((integrable_const (1 : ℝ)).add h_int2).mono' hF.aestronglyMeasurable
      (Filter.Eventually.of_forall fun z ↦ ?_)
    dsimp only [Pi.add_apply]
    rw [Complex.normSq_eq_norm_sq]
    nlinarith [sq_nonneg (‖F z‖ - 1)]
  have h_mean : ∫ z, F z ∂gaussC = 0 :=
    integral_eq_zero_of_rot F (-1) (by simp) (fun z ↦ by simpa using h_neg z)
  have h_re2_int : Integrable (fun z ↦ (F z).re ^ 2) gaussC :=
    h_int2.mono' (by fun_prop) (Filter.Eventually.of_forall fun z ↦ by
      rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _), Complex.normSq_apply]
      nlinarith [sq_nonneg (F z).im])
  have h_im2_int : Integrable (fun z ↦ (F z).im ^ 2) gaussC :=
    h_int2.mono' (by fun_prop) (Filter.Eventually.of_forall fun z ↦ by
      rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _), Complex.normSq_apply]
      nlinarith [sq_nonneg (F z).re])
  have h_re_eq_im : ∫ z, (F z).re ^ 2 ∂gaussC = ∫ z, (F z).im ^ 2 ∂gaussC := by
    have hrot := integral_rot_continuous Complex.I (by simp) (fun z ↦ (F z).re ^ 2) (by fun_prop)
    have hpt : ∀ z, (F (Complex.I * z)).re ^ 2 = (F z).im ^ 2 := fun z ↦ by
      rw [h_I z, Complex.I_mul_re, neg_sq]
    simp_rw [hpt] at hrot
    exact hrot.symm
  have h_sum_re_im : ∫ z, (F z).re ^ 2 ∂gaussC + ∫ z, (F z).im ^ 2 ∂gaussC = 1 := by
    rw [← integral_add h_re2_int h_im2_int, ← h_norm2]
    exact integral_congr_ae (Filter.Eventually.of_forall fun z ↦ by
      simp [Complex.normSq_apply, sq])
  have h_sq_zero : ∫ z, (F z) ^ 2 ∂gaussC = 0 :=
    integral_eq_zero_of_rot (fun z ↦ (F z) ^ 2) Complex.I (by simp) fun z ↦ by
      rw [h_I z, mul_pow, Complex.I_sq, neg_one_mul]
  have h_sq_int : Integrable (fun z ↦ (F z) ^ 2) gaussC :=
    h_int2.mono' (by fun_prop) (Filter.Eventually.of_forall fun z ↦ by
      rw [norm_pow, Complex.normSq_eq_norm_sq])
  have h_cross : ∫ z, (F z).re * (F z).im ∂gaussC = 0 := by
    have him := integral_im h_sq_int
    simp only [RCLike.im_to_complex, h_sq_zero, Complex.zero_im] at him
    have hpt : (fun z ↦ ((F z) ^ 2).im) = fun z ↦ 2 * ((F z).re * (F z).im) := by
      ext z; simp [sq, Complex.mul_im]; ring
    rw [hpt, integral_const_mul] at him
    linarith
  exact ⟨hF_int, h_mean, by linarith, by linarith, h_cross⟩

private lemma integrable_norm_pow_four_id : Integrable (fun z : ℂ ↦ 1 + ‖z‖ ^ 4) gaussC := by
  refine (integrable_const 1).add ?_
  have h := integrable_normSq_pow 2 (by norm_num)
  refine h.congr (Filter.Eventually.of_forall fun z ↦ ?_)
  dsimp only
  rw [Complex.normSq_eq_norm_sq]; ring

private lemma integrable_norm_pow_four_fB4 : Integrable (fun z : ℂ ↦ 1 + ‖fB4 z‖ ^ 4) gaussC := by
  refine (integrable_const 1).add ?_
  have hcf : Continuous fB4 := continuous_fB4
  have hct : Continuous toC := continuous_toC
  rw [integrable_gaussC_iff _
    (by fun_prop : Continuous fun z : ℂ ↦ ‖fB4 z‖ ^ 4).aestronglyMeasurable]
  refine integrable_of_abs_le_eval
    (by fun_prop : Continuous fun x : Fin 2 → ℝ ↦ ‖fB4 (toC x)‖ ^ 4).aestronglyMeasurable
    ((1 + Pn) ^ 6) fun x ↦ ?_
  rw [abs_of_nonneg (by positivity)]
  have hsq : ‖fB4 (toC x)‖ ^ 2 ≤ (1 + Complex.normSq (toC x)) ^ 3 := norm_sq_fibreB_le 4 (toC x)
  have h4 := pow_le_pow_left₀ (sq_nonneg _) hsq 2
  simp only [map_pow, map_add, map_one, eval_Pn]
  linarith [h4, show ((1 + Complex.normSq (toC x)) ^ 3) ^ 2
    = (1 + Complex.normSq (toC x)) ^ 6 by ring]

private lemma moments_id_gaussC :
    Integrable (fun z : ℂ ↦ Complex.normSq z) gaussC ∧
    Integrable (fun z : ℂ ↦ z) gaussC ∧
    (∫ z : ℂ, z ∂gaussC = 0) ∧
    (∫ z : ℂ, z.re ^ 2 ∂gaussC = 1 / 2) ∧
    (∫ z : ℂ, z.im ^ 2 ∂gaussC = 1 / 2) ∧
    (∫ z : ℂ, z.re * z.im ∂gaussC = 0) := by
  have hi2 : Integrable (fun z : ℂ ↦ Complex.normSq z) gaussC := by
    simpa using integrable_normSq_pow 1 (by norm_num)
  exact ⟨hi2, charge1_moments continuous_id (fun _ ↦ rfl) (fun _ ↦ rfl) hi2 integral_normSq_gaussC⟩

private lemma moments_fB4_gaussC :
    Integrable (fun z : ℂ ↦ Complex.normSq (fB4 z)) gaussC ∧
    Integrable fB4 gaussC ∧
    (∫ z : ℂ, fB4 z ∂gaussC = 0) ∧
    (∫ z : ℂ, (fB4 z).re ^ 2 ∂gaussC = 1 / 2) ∧
    (∫ z : ℂ, (fB4 z).im ^ 2 ∂gaussC = 1 / 2) ∧
    (∫ z : ℂ, (fB4 z).re * (fB4 z).im ∂gaussC = 0) := by
  have hi2 : Integrable (fun z : ℂ ↦ Complex.normSq (fB4 z)) gaussC := by
    have h := (memLp_two_iff_integrable_sq_norm (continuous_fibreB 4).aestronglyMeasurable).1
      (memLp_fibreB 4)
    refine h.congr (Filter.Eventually.of_forall fun z ↦ ?_)
    exact (Complex.normSq_eq_norm_sq (fB4 z)).symm
  have hn2 : ∫ z : ℂ, Complex.normSq (fB4 z) ∂gaussC = 1 := by
    have hg := fibreGram_eq 4 4
    simp only [fibreGram, fibreB, Matrix.cons_val, Fin.isValue, ite_true] at hg
    have hpt : (fun z : ℂ ↦ conj (fB4 z) * fB4 z)
        = fun z : ℂ ↦ ((Complex.normSq (fB4 z) : ℝ) : ℂ) := by
      ext z; rw [mul_comm, Complex.mul_conj]
    rw [hpt, integral_ofReal'] at hg
    exact Complex.ofReal_injective hg
  refine ⟨hi2, charge1_moments continuous_fB4 ?_ ?_ hi2 hn2⟩
  · intro z; simp only [fB4, Complex.normSq_neg]; ring
  · intro z; simp only [fB4, map_mul, Complex.normSq_I, one_mul]; ring

private lemma integral_taylor2_charge1 {F : ℂ → ℂ}
    (hm : Integrable (fun z ↦ Complex.normSq (F z)) gaussC ∧
      Integrable F gaussC ∧
      (∫ z, F z ∂gaussC = 0) ∧
      (∫ z, (F z).re ^ 2 ∂gaussC = 1 / 2) ∧
      (∫ z, (F z).im ^ 2 ∂gaussC = 1 / 2) ∧
      (∫ z, (F z).re * (F z).im ∂gaussC = 0))
    (ε s : ℝ) (w₀ : ℂ) :
    Integrable (fun z ↦ taylor2 ε w₀ ((s : ℂ) * F z)) gaussC ∧
    ∫ z, taylor2 ε w₀ ((s : ℂ) * F z) ∂gaussC
      = smoothNorm ε w₀ + s ^ 2 / (2 * smoothNorm ε w₀)
        - s ^ 2 * Complex.normSq w₀ / (4 * smoothNorm ε w₀ ^ 3) := by
  rcases hm with ⟨hi2, hF, hmean, hre2, him2, hcross⟩
  set r := smoothNorm ε w₀
  have hre_int : Integrable (fun z ↦ (F z).re) gaussC := hF.re
  have him_int : Integrable (fun z ↦ (F z).im) gaussC := hF.im
  have hre2_int : Integrable (fun z ↦ (F z).re ^ 2) gaussC :=
    hi2.mono' ((continuous_pow 2).comp_aestronglyMeasurable hre_int.aestronglyMeasurable)
      (Filter.Eventually.of_forall fun z ↦ by
        rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _), Complex.normSq_apply]
        nlinarith [sq_nonneg (F z).im])
  have him2_int : Integrable (fun z ↦ (F z).im ^ 2) gaussC :=
    hi2.mono' ((continuous_pow 2).comp_aestronglyMeasurable him_int.aestronglyMeasurable)
      (Filter.Eventually.of_forall fun z ↦ by
        rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _), Complex.normSq_apply]
        nlinarith [sq_nonneg (F z).re])
  have hcr_int : Integrable (fun z ↦ (F z).re * (F z).im) gaussC :=
    hi2.mono' (hre_int.aestronglyMeasurable.mul him_int.aestronglyMeasurable)
      (Filter.Eventually.of_forall fun z ↦ by
        rw [Real.norm_eq_abs, Complex.normSq_apply, abs_le]
        constructor <;>
          nlinarith [sq_nonneg ((F z).re + (F z).im), sq_nonneg ((F z).re - (F z).im)])
  have hmean_re : ∫ z, (F z).re ∂gaussC = 0 := by
    have h := integral_re hF
    simp only [RCLike.re_to_complex, hmean, Complex.zero_re] at h
    exact h
  have hmean_im : ∫ z, (F z).im ∂gaussC = 0 := by
    have h := integral_im hF
    simp only [RCLike.im_to_complex, hmean, Complex.zero_im] at h
    exact h
  have hpt : ∀ z, taylor2 ε w₀ ((s : ℂ) * F z)
      = r * (1 : ℝ) + (s * w₀.re / r) * (F z).re + (s * w₀.im / r) * (F z).im
        + (s ^ 2 / (2 * r) - s ^ 2 * w₀.re ^ 2 / (2 * r ^ 3)) * (F z).re ^ 2
        + (s ^ 2 / (2 * r) - s ^ 2 * w₀.im ^ 2 / (2 * r ^ 3)) * (F z).im ^ 2
        + (-(s ^ 2 * w₀.re * w₀.im / r ^ 3)) * ((F z).re * (F z).im) := fun z ↦ by
    unfold taylor2
    change r + _ / (2 * r) + _ / (2 * r) - _ / (8 * r ^ 3) = _
    simp only [Complex.re_ofReal_mul, Complex.im_ofReal_mul, Complex.normSq_apply]
    ring
  have hint : Integrable (fun z ↦ taylor2 ε w₀ ((s : ℂ) * F z)) gaussC := by
    simp_rw [hpt]
    exact ((((((integrable_const (1 : ℝ)).const_mul _).add (hre_int.const_mul _)).add
      (him_int.const_mul _)).add (hre2_int.const_mul _)).add (him2_int.const_mul _)).add
      (hcr_int.const_mul _)
  refine ⟨hint, ?_⟩
  simp_rw [hpt]
  rw [integral_lin6 (integrable_const 1) hre_int him_int hre2_int him2_int hcr_int,
    integral_const, probReal_univ, one_smul, hmean_re, hmean_im, hre2, him2, hcross,
    Complex.normSq_apply]
  ring

private def C_lind : ℝ :=
  13 * ((∫ z : ℂ, (1 + ‖z‖ ^ 4) ∂gaussC) + ∫ z : ℂ, (1 + ‖fB4 z‖ ^ 4) ∂gaussC)

private lemma C_lind_nonneg : 0 ≤ C_lind := by
  unfold C_lind
  have h1 : 0 ≤ ∫ z : ℂ, (1 + ‖z‖ ^ 4) ∂gaussC := integral_nonneg fun z ↦ by positivity
  have h2 : 0 ≤ ∫ z : ℂ, (1 + ‖fB4 z‖ ^ 4) ∂gaussC := integral_nonneg fun z ↦ by positivity
  linarith

private lemma integrable_smoothNorm_comp {α : Type*} [MeasurableSpace α] {μ : Measure α}
    [IsProbabilityMeasure μ] {G : α → ℂ} (hGm : AEStronglyMeasurable G μ)
    (hGi : Integrable (fun x ↦ ‖G x‖) μ) (ε : ℝ) (hε : 0 ≤ ε) :
    Integrable (fun x ↦ smoothNorm ε (G x)) μ := by
  refine (hGi.add (integrable_const ε)).mono'
    ((continuous_smoothNorm ε).comp_aestronglyMeasurable hGm)
    (Filter.Eventually.of_forall fun x ↦ ?_)
  rw [Real.norm_eq_abs, abs_of_nonneg (smoothNorm_nonneg ε (G x))]
  exact smoothNorm_le_norm_add ε hε (G x)

/-- Single-step smoothed Lindeberg swap between `z` and `fB4 z` under `gaussC`. -/
private lemma one_step_lindeberg_gaussC {ε : ℝ} (hε : 0 < ε) (s : ℝ) (w₀ : ℂ) :
    |∫ z : ℂ, smoothNorm ε (w₀ + (s : ℂ) * z) ∂gaussC
      - ∫ z : ℂ, smoothNorm ε (w₀ + (s : ℂ) * fB4 z) ∂gaussC|
      ≤ (C_lind / ε ^ 2) * |s| ^ 3 := by
  obtain ⟨ht1_int, ht1_eq⟩ := integral_taylor2_charge1 moments_id_gaussC ε s w₀
  obtain ⟨ht2_int, ht2_eq⟩ := integral_taylor2_charge1 moments_fB4_gaussC ε s w₀
  have hs1_int : Integrable (fun z : ℂ ↦ smoothNorm ε (w₀ + (s : ℂ) * z)) gaussC := by
    refine integrable_smoothNorm_comp (by fun_prop) ?_ ε hε.le
    refine ((integrable_const ‖w₀‖).add (moments_id_gaussC.2.1.norm.const_mul |s|)).mono'
      (by fun_prop) (Filter.Eventually.of_forall fun z ↦ ?_)
    dsimp only [Pi.add_apply]
    rw [Real.norm_eq_abs, abs_norm]
    refine (norm_add_le _ _).trans ?_
    rw [norm_mul, Complex.norm_real, Real.norm_eq_abs]
  have hs2_int : Integrable (fun z : ℂ ↦ smoothNorm ε (w₀ + (s : ℂ) * fB4 z)) gaussC := by
    refine integrable_smoothNorm_comp (continuous_const.add
      (continuous_const.mul continuous_fB4)).aestronglyMeasurable ?_ ε hε.le
    refine ((integrable_const ‖w₀‖).add (moments_fB4_gaussC.2.1.norm.const_mul |s|)).mono'
      (continuous_const.add (continuous_const.mul continuous_fB4)).norm.aestronglyMeasurable
      (Filter.Eventually.of_forall fun z ↦ ?_)
    dsimp only [Pi.add_apply, Pi.mul_apply]
    rw [Real.norm_eq_abs, abs_norm]
    refine (norm_add_le _ _).trans ?_
    rw [norm_mul, Complex.norm_real, Real.norm_eq_abs]
  have hdiff : ∫ z : ℂ, smoothNorm ε (w₀ + (s : ℂ) * z) ∂gaussC
        - ∫ z : ℂ, smoothNorm ε (w₀ + (s : ℂ) * fB4 z) ∂gaussC
      = (∫ z : ℂ, (smoothNorm ε (w₀ + (s : ℂ) * z) - taylor2 ε w₀ ((s : ℂ) * z)) ∂gaussC)
        - ∫ z : ℂ, (smoothNorm ε (w₀ + (s : ℂ) * fB4 z)
            - taylor2 ε w₀ ((s : ℂ) * fB4 z)) ∂gaussC := by
    rw [integral_sub hs1_int ht1_int, integral_sub hs2_int ht2_int, ht1_eq, ht2_eq]
    ring
  rw [hdiff]
  have hb1 : |∫ z : ℂ, (smoothNorm ε (w₀ + (s : ℂ) * z) - taylor2 ε w₀ ((s : ℂ) * z)) ∂gaussC|
      ≤ (13 / ε ^ 2) * |s| ^ 3 * ∫ z : ℂ, (1 + ‖z‖ ^ 4) ∂gaussC := by
    calc |∫ z : ℂ, (smoothNorm ε (w₀ + (s : ℂ) * z) - taylor2 ε w₀ ((s : ℂ) * z)) ∂gaussC|
        ≤ ∫ z : ℂ, |smoothNorm ε (w₀ + (s : ℂ) * z) - taylor2 ε w₀ ((s : ℂ) * z)| ∂gaussC :=
          abs_integral_le_integral_abs
      _ ≤ ∫ z : ℂ, ((13 / ε ^ 2) * |s| ^ 3) * (1 + ‖z‖ ^ 4) ∂gaussC := by
          refine integral_mono_of_nonneg (Filter.Eventually.of_forall fun _ ↦ abs_nonneg _)
            (integrable_norm_pow_four_id.const_mul _) (Filter.Eventually.of_forall fun z ↦ ?_)
          refine (abs_smoothNorm_sub_taylor2_le hε w₀ ((s : ℂ) * z)).trans ?_
          rw [norm_mul, Complex.norm_real, Real.norm_eq_abs, mul_pow, ← mul_assoc]
          exact mul_le_mul_of_nonneg_left (pow_three_le_one_add_pow_four (norm_nonneg z))
            (by positivity)
      _ = (13 / ε ^ 2) * |s| ^ 3 * ∫ z : ℂ, (1 + ‖z‖ ^ 4) ∂gaussC := integral_const_mul _ _
  have hb2 : |∫ z : ℂ, (smoothNorm ε (w₀ + (s : ℂ) * fB4 z)
        - taylor2 ε w₀ ((s : ℂ) * fB4 z)) ∂gaussC|
      ≤ (13 / ε ^ 2) * |s| ^ 3 * ∫ z : ℂ, (1 + ‖fB4 z‖ ^ 4) ∂gaussC := by
    calc |∫ z : ℂ, (smoothNorm ε (w₀ + (s : ℂ) * fB4 z)
            - taylor2 ε w₀ ((s : ℂ) * fB4 z)) ∂gaussC|
        ≤ ∫ z : ℂ, |smoothNorm ε (w₀ + (s : ℂ) * fB4 z)
            - taylor2 ε w₀ ((s : ℂ) * fB4 z)| ∂gaussC := abs_integral_le_integral_abs
      _ ≤ ∫ z : ℂ, ((13 / ε ^ 2) * |s| ^ 3) * (1 + ‖fB4 z‖ ^ 4) ∂gaussC := by
          refine integral_mono_of_nonneg (Filter.Eventually.of_forall fun _ ↦ abs_nonneg _)
            (integrable_norm_pow_four_fB4.const_mul _) (Filter.Eventually.of_forall fun z ↦ ?_)
          refine (abs_smoothNorm_sub_taylor2_le hε w₀ ((s : ℂ) * fB4 z)).trans ?_
          rw [norm_mul, Complex.norm_real, Real.norm_eq_abs, mul_pow, ← mul_assoc]
          exact mul_le_mul_of_nonneg_left (pow_three_le_one_add_pow_four (norm_nonneg (fB4 z)))
            (by positivity)
      _ = (13 / ε ^ 2) * |s| ^ 3 * ∫ z : ℂ, (1 + ‖fB4 z‖ ^ 4) ∂gaussC := integral_const_mul _ _
  have htri := abs_sub
    (∫ z : ℂ, (smoothNorm ε (w₀ + (s : ℂ) * z) - taylor2 ε w₀ ((s : ℂ) * z)) ∂gaussC)
    (∫ z : ℂ, (smoothNorm ε (w₀ + (s : ℂ) * fB4 z) - taylor2 ε w₀ ((s : ℂ) * fB4 z)) ∂gaussC)
  have hrew : (C_lind / ε ^ 2) * |s| ^ 3
      = (13 / ε ^ 2) * |s| ^ 3 * ∫ z : ℂ, (1 + ‖z‖ ^ 4) ∂gaussC
        + (13 / ε ^ 2) * |s| ^ 3 * ∫ z : ℂ, (1 + ‖fB4 z‖ ^ 4) ∂gaussC := by
    unfold C_lind; ring
  linarith

private def S_lin (m : ℕ) (y : Fin (m + m) → ℝ) : ℂ :=
  ∑ l : Fin m, zc m l y / (√2 : ℝ)

private def S_cub (m : ℕ) (y : Fin (m + m) → ℝ) : ℂ :=
  ∑ l : Fin m, fB4 (zc m l y / (√2 : ℝ))

private def aDiagRaw (m : ℕ) : MvPolynomial (Fin (m + m)) ℝ :=
  ∑ l : Fin m, reW m l l l

private def bDiagRaw (m : ℕ) : MvPolynomial (Fin (m + m)) ℝ :=
  ∑ l : Fin m, imW m l l l

private lemma fB4_zc_eq (m : ℕ) (l : Fin m) (y : Fin (m + m) → ℝ) :
    fB4 (zc m l y / (√2 : ℝ)) = (4 : ℂ)⁻¹ * ⟨eval y (reW m l l l), eval y (imW m l l l)⟩ := by
  have hn : Complex.normSq (zc m l y / (√2 : ℝ))
      = (y (Fin.castAdd m l) ^ 2 + y (Fin.natAdd m l) ^ 2) / 2 := by
    rw [div_eq_mul_inv, map_mul, Complex.normSq_mk, Complex.normSq_inv, Complex.normSq_ofReal,
      Real.mul_self_sqrt (by norm_num : (0 : ℝ) ≤ 2)]
    dsimp only [zc]
    ring
  have hdiv : ∀ (w u : ℂ), w / ((√2 : ℝ) : ℂ) * u / ((√2 : ℝ) : ℂ) = (2 : ℂ)⁻¹ * (w * u) :=
    fun w u ↦ by rw [div_mul_eq_mul_div, div_div, ← sq, sqrt2_sq_C, div_eq_inv_mul]
  unfold fB4
  rw [hn, hdiv]
  apply Complex.ext <;>
    simp [zc, reW, imW, xP, yP, -Complex.ofReal_pow, Complex.mul_re, Complex.mul_im] <;>
    norm_num <;>
    ring

private lemma S_cub_eq_poly (m : ℕ) (y : Fin (m + m) → ℝ) :
    S_cub m y = (4 : ℂ)⁻¹ * ⟨eval y (aDiagRaw m), eval y (bDiagRaw m)⟩ := by
  unfold S_cub aDiagRaw bDiagRaw
  simp_rw [fB4_zc_eq, ← Finset.mul_sum]
  congr 1
  apply Complex.ext <;> simp [map_sum]

private lemma continuous_S_lin (m : ℕ) : Continuous (S_lin m) := by
  unfold S_lin
  exact continuous_finsetSum _ fun l _ ↦ (continuous_zc m l).div_const _

private lemma continuous_S_cub (m : ℕ) : Continuous (S_cub m) := by
  have heq : S_cub m = fun y ↦ (4 : ℂ)⁻¹ * (((eval y (aDiagRaw m) : ℝ) : ℂ)
      + ((eval y (bDiagRaw m) : ℝ) : ℂ) * Complex.I) := by
    ext y; rw [S_cub_eq_poly]; congr 1; apply Complex.ext <;> simp
  rw [heq]
  have ha := MvPolynomial.continuous_eval (aDiagRaw m)
  have hb := MvPolynomial.continuous_eval (bDiagRaw m)
  exact continuous_const.mul ((Complex.continuous_ofReal.comp ha).add
    ((Complex.continuous_ofReal.comp hb).mul continuous_const))

private lemma integrable_S_lin (m : ℕ) : Integrable (S_lin m) (stdGaussian (m + m)) := by
  unfold S_lin
  exact integrable_finsetSum _ fun l _ ↦ (integrable_zc m l).div_const _

private lemma integrable_S_cub (m : ℕ) : Integrable (S_cub m) (stdGaussian (m + m)) := by
  have heq : S_cub m = fun y ↦ (4 : ℂ)⁻¹ * (((eval y (aDiagRaw m) : ℝ) : ℂ)
      + ((eval y (bDiagRaw m) : ℝ) : ℂ) * Complex.I) := by
    ext y; rw [S_cub_eq_poly]; congr 1; apply Complex.ext <;> simp
  rw [heq]
  exact (((integrable_eval (aDiagRaw m)).ofReal.add
    ((integrable_eval (bDiagRaw m)).ofReal.mul_const Complex.I)).const_mul _)

private lemma integrable_normSq_S_cub (m : ℕ) :
    Integrable (fun y ↦ Complex.normSq (S_cub m y)) (stdGaussian (m + m)) := by
  have hpt : (fun y ↦ Complex.normSq (S_cub m y))
      = fun y ↦ (1 / 16 : ℝ) * eval y (radU (aDiagRaw m) (bDiagRaw m)) := by
    ext y
    rw [S_cub_eq_poly, map_mul, Complex.normSq_mk, radU]
    have h4 : ((4 : ℂ)⁻¹).re * ((4 : ℂ)⁻¹).re + ((4 : ℂ)⁻¹).im * ((4 : ℂ)⁻¹).im = 1 / 16 := by
      norm_num
    rw [h4, Complex.normSq_mk]
    simp only [map_add, map_mul]
  rw [hpt]
  exact (integrable_eval _).const_mul _

private lemma S_lin_succ_joinR (m : ℕ) (z : ℂ) (y : Fin (m + m) → ℝ) :
    S_lin (m + 1) (joinR z y) = S_lin m y + z := by
  unfold S_lin
  rw [Fin.sum_univ_succ, joinR_zc0]
  simp_rw [joinR_zc_succ]
  have hs : ((√2 : ℝ) : ℂ) ≠ 0 := by exact_mod_cast sqrt_two_ne
  have hz : (((√2 : ℝ) : ℂ) * z) / ((√2 : ℝ) : ℂ) = z := mul_div_cancel_left₀ z hs
  change (((√2 : ℝ) : ℂ) * z) / ((√2 : ℝ) : ℂ) + S_lin m y = S_lin m y + z
  rw [hz, add_comm]

private lemma S_cub_succ_joinR (m : ℕ) (z : ℂ) (y : Fin (m + m) → ℝ) :
    S_cub (m + 1) (joinR z y) = S_cub m y + fB4 z := by
  unfold S_cub
  rw [Fin.sum_univ_succ, joinR_zc0]
  simp_rw [joinR_zc_succ]
  have hs : ((√2 : ℝ) : ℂ) ≠ 0 := by exact_mod_cast sqrt_two_ne
  have hz : (((√2 : ℝ) : ℂ) * z) / ((√2 : ℝ) : ℂ) = z := mul_div_cancel_left₀ z hs
  change fB4 ((((√2 : ℝ) : ℂ) * z) / ((√2 : ℝ) : ℂ)) + S_cub m y = S_cub m y + fB4 z
  rw [hz, add_comm]

/-- `m`-step inductive Lindeberg swap between `S_lin m` and `S_cub m`. -/
private lemma lindeberg_ind {ε : ℝ} (hε : 0 < ε) (s : ℝ) :
    ∀ (m : ℕ) (w₀ : ℂ),
      |∫ y, smoothNorm ε (w₀ + (s : ℂ) * S_lin m y) ∂(stdGaussian (m + m))
        - ∫ y, smoothNorm ε (w₀ + (s : ℂ) * S_cub m y) ∂(stdGaussian (m + m))|
        ≤ (m : ℝ) * ((C_lind / ε ^ 2) * |s| ^ 3) := by
  intro m
  induction m with
  | zero =>
    intro w₀
    simp [S_lin, S_cub]
  | succ m ih =>
    intro w₀
    have hlin_int : ∀ (k : ℕ) (w : ℂ),
        Integrable (fun y ↦ smoothNorm ε (w + (s : ℂ) * S_lin k y)) (stdGaussian (k + k)) := by
      intro k w
      refine integrable_smoothNorm_comp (continuous_const.add
        (continuous_const.mul (continuous_S_lin k))).aestronglyMeasurable ?_ ε hε.le
      refine ((integrable_const ‖w‖).add ((integrable_S_lin k).norm.const_mul |s|)).mono'
        (continuous_const.add (continuous_const.mul (continuous_S_lin k))).norm.aestronglyMeasurable
        (Filter.Eventually.of_forall fun y ↦ ?_)
      dsimp only [Pi.add_apply, Pi.mul_apply]
      rw [Real.norm_eq_abs, abs_norm]
      refine (norm_add_le _ _).trans ?_
      rw [norm_mul, Complex.norm_real, Real.norm_eq_abs]
    have hcub_int : ∀ (k : ℕ) (w : ℂ),
        Integrable (fun y ↦ smoothNorm ε (w + (s : ℂ) * S_cub k y)) (stdGaussian (k + k)) := by
      intro k w
      refine integrable_smoothNorm_comp (continuous_const.add
        (continuous_const.mul (continuous_S_cub k))).aestronglyMeasurable ?_ ε hε.le
      refine ((integrable_const ‖w‖).add ((integrable_S_cub k).norm.const_mul |s|)).mono'
        (continuous_const.add (continuous_const.mul (continuous_S_cub k))).norm.aestronglyMeasurable
        (Filter.Eventually.of_forall fun y ↦ ?_)
      dsimp only [Pi.add_apply, Pi.mul_apply]
      rw [Real.norm_eq_abs, abs_norm]
      refine (norm_add_le _ _).trans ?_
      rw [norm_mul, Complex.norm_real, Real.norm_eq_abs]
    rw [integral_split2 _ (hlin_int (m + 1) w₀), integral_split2 _ (hcub_int (m + 1) w₀)]
    simp_rw [S_lin_succ_joinR, S_cub_succ_joinR, mul_add, ← add_assoc]
    have hprod_mid : Integrable
        (Function.uncurry fun (y : Fin (m + m) → ℝ) (z : ℂ) ↦
          smoothNorm ε (w₀ + (s : ℂ) * S_lin m y + (s : ℂ) * fB4 z))
        ((stdGaussian (m + m)).prod gaussC) := by
      have hcm : Continuous fun p : (Fin (m + m) → ℝ) × ℂ ↦
          w₀ + (s : ℂ) * S_lin m p.1 + (s : ℂ) * fB4 p.2 :=
        (continuous_const.add (continuous_const.mul ((continuous_S_lin m).comp continuous_fst))).add
          (continuous_const.mul (continuous_fB4.comp continuous_snd))
      refine integrable_smoothNorm_comp hcm.aestronglyMeasurable ?_ ε hε.le
      have dom : Integrable (fun p : (Fin (m + m) → ℝ) × ℂ ↦
          ‖w₀‖ + |s| * ‖S_lin m p.1‖ + |s| * ‖fB4 p.2‖) ((stdGaussian (m + m)).prod gaussC) :=
        ((integrable_const ‖w₀‖).add
          (((integrable_S_lin m).norm.const_mul |s|).comp_fst gaussC)).add
          ((moments_fB4_gaussC.2.1.norm.const_mul |s|).comp_snd (stdGaussian (m + m)))
      refine dom.mono' hcm.norm.aestronglyMeasurable (Filter.Eventually.of_forall fun p ↦ ?_)
      rw [Real.norm_eq_abs, abs_norm]
      refine (norm_add_le _ _).trans ((add_le_add (norm_add_le _ _) le_rfl).trans ?_)
      simp only [norm_mul, Complex.norm_real, Real.norm_eq_abs, le_refl]
    have hprod_cub : Integrable
        (Function.uncurry fun (y : Fin (m + m) → ℝ) (z : ℂ) ↦
          smoothNorm ε (w₀ + (s : ℂ) * S_cub m y + (s : ℂ) * fB4 z))
        ((stdGaussian (m + m)).prod gaussC) := by
      have hcc : Continuous fun p : (Fin (m + m) → ℝ) × ℂ ↦
          w₀ + (s : ℂ) * S_cub m p.1 + (s : ℂ) * fB4 p.2 :=
        (continuous_const.add (continuous_const.mul ((continuous_S_cub m).comp continuous_fst))).add
          (continuous_const.mul (continuous_fB4.comp continuous_snd))
      refine integrable_smoothNorm_comp hcc.aestronglyMeasurable ?_ ε hε.le
      have dom : Integrable (fun p : (Fin (m + m) → ℝ) × ℂ ↦
          ‖w₀‖ + |s| * ‖S_cub m p.1‖ + |s| * ‖fB4 p.2‖) ((stdGaussian (m + m)).prod gaussC) :=
        ((integrable_const ‖w₀‖).add
          (((integrable_S_cub m).norm.const_mul |s|).comp_fst gaussC)).add
          ((moments_fB4_gaussC.2.1.norm.const_mul |s|).comp_snd (stdGaussian (m + m)))
      refine dom.mono' hcc.norm.aestronglyMeasurable (Filter.Eventually.of_forall fun p ↦ ?_)
      rw [Real.norm_eq_abs, abs_norm]
      refine (norm_add_le _ _).trans ((add_le_add (norm_add_le _ _) le_rfl).trans ?_)
      simp only [norm_mul, Complex.norm_real, Real.norm_eq_abs, le_refl]
    have hprod_lin : Integrable
        (Function.uncurry fun (y : Fin (m + m) → ℝ) (z : ℂ) ↦
          smoothNorm ε (w₀ + (s : ℂ) * S_lin m y + (s : ℂ) * z))
        ((stdGaussian (m + m)).prod gaussC) := by
      have hcl : Continuous fun p : (Fin (m + m) → ℝ) × ℂ ↦
          w₀ + (s : ℂ) * S_lin m p.1 + (s : ℂ) * p.2 :=
        (continuous_const.add (continuous_const.mul ((continuous_S_lin m).comp continuous_fst))).add
          (continuous_const.mul continuous_snd)
      refine integrable_smoothNorm_comp hcl.aestronglyMeasurable ?_ ε hε.le
      have dom : Integrable (fun p : (Fin (m + m) → ℝ) × ℂ ↦
          ‖w₀‖ + |s| * ‖S_lin m p.1‖ + |s| * ‖p.2‖) ((stdGaussian (m + m)).prod gaussC) :=
        ((integrable_const ‖w₀‖).add
          (((integrable_S_lin m).norm.const_mul |s|).comp_fst gaussC)).add
          ((moments_id_gaussC.2.1.norm.const_mul |s|).comp_snd (stdGaussian (m + m)))
      refine dom.mono' hcl.norm.aestronglyMeasurable (Filter.Eventually.of_forall fun p ↦ ?_)
      rw [Real.norm_eq_abs, abs_norm]
      refine (norm_add_le _ _).trans ((add_le_add (norm_add_le _ _) le_rfl).trans ?_)
      simp only [norm_mul, Complex.norm_real, Real.norm_eq_abs, le_refl]
    set I_lin := ∫ y, (∫ z, smoothNorm ε (w₀ + (s : ℂ) * S_lin m y + (s : ℂ) * z) ∂gaussC)
      ∂(stdGaussian (m + m))
    set I_mid := ∫ y, (∫ z, smoothNorm ε (w₀ + (s : ℂ) * S_lin m y + (s : ℂ) * fB4 z) ∂gaussC)
      ∂(stdGaussian (m + m))
    set I_cub := ∫ y, (∫ z, smoothNorm ε (w₀ + (s : ℂ) * S_cub m y + (s : ℂ) * fB4 z) ∂gaussC)
      ∂(stdGaussian (m + m))
    have hstep1 : |I_lin - I_mid| ≤ (C_lind / ε ^ 2) * |s| ^ 3 := by
      have hi_lin_l : Integrable
          (fun y ↦ ∫ z, smoothNorm ε (w₀ + (s : ℂ) * S_lin m y + (s : ℂ) * z) ∂gaussC)
          (stdGaussian (m + m)) := hprod_lin.integral_prod_left
      have hi_mid_l : Integrable
          (fun y ↦ ∫ z, smoothNorm ε (w₀ + (s : ℂ) * S_lin m y + (s : ℂ) * fB4 z) ∂gaussC)
          (stdGaussian (m + m)) := hprod_mid.integral_prod_left
      dsimp only [I_lin, I_mid]
      rw [← integral_sub hi_lin_l hi_mid_l]
      calc |∫ y, (∫ z, smoothNorm ε (w₀ + (s : ℂ) * S_lin m y + (s : ℂ) * z) ∂gaussC
              - ∫ z, smoothNorm ε (w₀ + (s : ℂ) * S_lin m y + (s : ℂ) * fB4 z) ∂gaussC)
              ∂(stdGaussian (m + m))|
          ≤ ∫ y, |∫ z, smoothNorm ε (w₀ + (s : ℂ) * S_lin m y + (s : ℂ) * z) ∂gaussC
              - ∫ z, smoothNorm ε (w₀ + (s : ℂ) * S_lin m y + (s : ℂ) * fB4 z) ∂gaussC|
              ∂(stdGaussian (m + m)) := abs_integral_le_integral_abs
        _ ≤ ∫ _, (C_lind / ε ^ 2) * |s| ^ 3 ∂(stdGaussian (m + m)) :=
            integral_mono_of_nonneg (Filter.Eventually.of_forall fun _ ↦ abs_nonneg _)
              (integrable_const _)
              (Filter.Eventually.of_forall fun y ↦ one_step_lindeberg_gaussC hε s _)
        _ = (C_lind / ε ^ 2) * |s| ^ 3 := by simp
    have hstep2 : |I_mid - I_cub| ≤ (m : ℝ) * ((C_lind / ε ^ 2) * |s| ^ 3) := by
      have hsw_mid := integral_integral_swap hprod_mid
      have hsw_cub := integral_integral_swap hprod_cub
      have hi_mid_r : Integrable
          (fun z ↦ ∫ y, smoothNorm ε (w₀ + (s : ℂ) * S_lin m y + (s : ℂ) * fB4 z)
            ∂(stdGaussian (m + m))) gaussC := hprod_mid.integral_prod_right
      have hi_cub_r : Integrable
          (fun z ↦ ∫ y, smoothNorm ε (w₀ + (s : ℂ) * S_cub m y + (s : ℂ) * fB4 z)
            ∂(stdGaussian (m + m))) gaussC := hprod_cub.integral_prod_right
      rw [show I_mid = _ from hsw_mid, show I_cub = _ from hsw_cub,
        ← integral_sub hi_mid_r hi_cub_r]
      have hcomm : ∀ (z : ℂ) (w : ℂ), w₀ + w + (s : ℂ) * fB4 z = (w₀ + (s : ℂ) * fB4 z) + w :=
        fun _ _ ↦ by ring
      simp_rw [hcomm]
      calc |∫ z, (∫ y, smoothNorm ε ((w₀ + (s : ℂ) * fB4 z) + (s : ℂ) * S_lin m y)
                ∂(stdGaussian (m + m))
              - ∫ y, smoothNorm ε ((w₀ + (s : ℂ) * fB4 z) + (s : ℂ) * S_cub m y)
                ∂(stdGaussian (m + m))) ∂gaussC|
          ≤ ∫ z, |∫ y, smoothNorm ε ((w₀ + (s : ℂ) * fB4 z) + (s : ℂ) * S_lin m y)
                ∂(stdGaussian (m + m))
              - ∫ y, smoothNorm ε ((w₀ + (s : ℂ) * fB4 z) + (s : ℂ) * S_cub m y)
                ∂(stdGaussian (m + m))| ∂gaussC := abs_integral_le_integral_abs
        _ ≤ ∫ _, (m : ℝ) * ((C_lind / ε ^ 2) * |s| ^ 3) ∂gaussC :=
            integral_mono_of_nonneg (Filter.Eventually.of_forall fun _ ↦ abs_nonneg _)
              (integrable_const _) (Filter.Eventually.of_forall fun z ↦ ih _)
        _ = (m : ℝ) * ((C_lind / ε ^ 2) * |s| ^ 3) := by simp
    have htri : |I_lin - I_cub| ≤ |I_lin - I_mid| + |I_mid - I_cub| := by
      have : I_lin - I_cub = (I_lin - I_mid) + (I_mid - I_cub) := by ring
      rw [this]; exact abs_add_le _ _
    push_cast
    linarith

private lemma integral_S_cub_eq_zero (m : ℕ) :
    ∫ y, S_cub m y ∂(stdGaussian (m + m)) = 0 := by
  induction m with
  | zero => simp [S_cub]
  | succ m ih =>
    rw [integral_split2 _ (integrable_S_cub (m + 1))]
    simp_rw [S_cub_succ_joinR]
    have hinner : ∀ y, ∫ z, (S_cub m y + fB4 z) ∂gaussC = S_cub m y := fun y ↦ by
      rw [integral_add (integrable_const _) moments_fB4_gaussC.2.1, moments_fB4_gaussC.2.2.1,
        integral_const, probReal_univ, one_smul, add_zero]
    simp_rw [hinner]
    exact ih

private lemma integral_normSq_S_cub (m : ℕ) :
    ∫ y, Complex.normSq (S_cub m y) ∂(stdGaussian (m + m)) = (m : ℝ) := by
  induction m with
  | zero => simp [S_cub]
  | succ m ih =>
    rw [integral_split2 _ (integrable_normSq_S_cub (m + 1))]
    simp_rw [S_cub_succ_joinR]
    have hinner : ∀ y, ∫ z, Complex.normSq (S_cub m y + fB4 z) ∂gaussC
        = Complex.normSq (S_cub m y) + 1 := fun y ↦ by
      have hpt : ∀ z, Complex.normSq (S_cub m y + fB4 z)
          = (Complex.normSq (S_cub m y) + (fB4 z).re ^ 2 + (fB4 z).im ^ 2)
            + (2 * (S_cub m y).re * (fB4 z).re + 2 * (S_cub m y).im * (fB4 z).im) := fun z ↦ by
        simp only [Complex.normSq_apply, Complex.add_re, Complex.add_im]; ring
      simp_rw [hpt]
      have hfB4 := moments_fB4_gaussC
      have hcf : Continuous fB4 := continuous_fB4
      have hf_re : Integrable (fun z ↦ (fB4 z).re) gaussC := hfB4.2.1.re
      have hf_im : Integrable (fun z ↦ (fB4 z).im) gaussC := hfB4.2.1.im
      have hr_i : Integrable (fun z ↦ (fB4 z).re ^ 2) gaussC :=
        hfB4.1.mono' (by fun_prop) (Filter.Eventually.of_forall fun z ↦ by
          rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _), Complex.normSq_apply]
          nlinarith [sq_nonneg (fB4 z).im])
      have hi_i : Integrable (fun z ↦ (fB4 z).im ^ 2) gaussC :=
        hfB4.1.mono' (by fun_prop) (Filter.Eventually.of_forall fun z ↦ by
          rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _), Complex.normSq_apply]
          nlinarith [sq_nonneg (fB4 z).re])
      have h1 : Integrable (fun z ↦ Complex.normSq (S_cub m y) + (fB4 z).re ^ 2 + (fB4 z).im ^ 2)
          gaussC := ((integrable_const _).add hr_i).add hi_i
      have h2 : Integrable (fun z ↦ 2 * (S_cub m y).re * (fB4 z).re
          + 2 * (S_cub m y).im * (fB4 z).im) gaussC :=
        (hf_re.const_mul _).add (hf_im.const_mul _)
      rw [integral_add h1 h2]
      have h1_eq : (fun z ↦ Complex.normSq (S_cub m y) + (fB4 z).re ^ 2 + (fB4 z).im ^ 2)
          = fun z ↦ Complex.normSq (S_cub m y) + Complex.normSq (fB4 z) := by
        ext z; simp [Complex.normSq_apply, sq]; ring
      rw [h1_eq, integral_add (integrable_const _) hfB4.1, integral_const, probReal_univ, one_smul]
      have hn2 : ∫ z, Complex.normSq (fB4 z) ∂gaussC = 1 := by
        have hcs : (fun z ↦ Complex.normSq (fB4 z)) = fun z ↦ (fB4 z).re ^ 2 + (fB4 z).im ^ 2 := by
          ext z; simp [Complex.normSq_apply, sq]
        rw [hcs, integral_add hr_i hi_i, hfB4.2.2.2.1, hfB4.2.2.2.2.1]; norm_num
      have hm_re : ∫ z, (fB4 z).re ∂gaussC = 0 := by
        have h := integral_re hfB4.2.1
        simp only [RCLike.re_to_complex, hfB4.2.2.1, Complex.zero_re] at h; exact h
      have hm_im : ∫ z, (fB4 z).im ∂gaussC = 0 := by
        have h := integral_im hfB4.2.1
        simp only [RCLike.im_to_complex, hfB4.2.2.1, Complex.zero_im] at h; exact h
      rw [hn2, integral_add (hf_re.const_mul _) (hf_im.const_mul _),
        integral_const_mul, integral_const_mul, hm_re, hm_im]
      ring
    simp_rw [hinner]
    rw [integral_add (integrable_normSq_S_cub m) (integrable_const 1), ih, integral_const,
      probReal_univ, one_smul]
    push_cast; ring

private lemma integral_smoothNorm_S_lin_eq_gaussC {N : ℕ} (hN : 1 ≤ N) {σ : ℝ} (hσ : 0 < σ)
    (ε : ℝ) (w₀ : ℂ) :
    ∫ y, smoothNorm ε (w₀ + ((σ / √(N : ℝ) : ℝ) : ℂ) * S_lin N y) ∂(stdGaussian (N + N))
      = ∫ z, smoothNorm ε (w₀ + (σ : ℂ) * z) ∂gaussC := by
  set s := σ / √(N : ℝ)
  set c : Fin N → ℂ := fun _ ↦ ((s / √2 : ℝ) : ℂ)
  have hlin_eq : ∀ y, ((s : ℂ) * S_lin N y) = linC N c y := fun y ↦ by
    unfold S_lin linC c
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun l _ ↦ ?_
    push_cast; ring
  simp_rw [hlin_eq]
  have hd : 2 ≤ N + N := by omega
  have hs' : 0 < σ / √2 := by positivity
  have hN_pos : (0 : ℝ) < N := by exact_mod_cast hN
  have hsum_c : ∑ l : Fin N, ‖c l‖ ^ 2 = (σ / √2) ^ 2 := by
    simp only [c, Complex.norm_real, Real.norm_eq_abs, sq_abs, Finset.sum_const, Finset.card_univ,
      Fintype.card_fin, nsmul_eq_mul]
    dsimp only [s]
    rw [div_pow, div_pow, div_pow, Real.sq_sqrt hN_pos.le]
    field_simp [hN_pos.ne', sqrt_two_ne]
  have hcont_F : Continuous (fun p : ℝ × ℝ ↦ smoothNorm ε (w₀ + ⟨p.1, p.2⟩)) := by
    have hmk : (fun p : ℝ × ℝ ↦ smoothNorm ε (w₀ + ⟨p.1, p.2⟩))
        = fun p : ℝ × ℝ ↦ smoothNorm ε (w₀ + ((p.1 : ℂ) + (p.2 : ℂ) * Complex.I)) := by
      ext p; congr 2; apply Complex.ext <;> simp
    rw [hmk]
    have := continuous_smoothNorm ε
    fun_prop
  have htwo := integral_two_linear hd (aVec N c) (bVec N c) (σ / √2) hs'
    (by rw [sum_aVec_sq, hsum_c]) (by rw [sum_bVec_sq, hsum_c]) (sum_aVec_mul_bVec N c)
    (fun p : ℝ × ℝ ↦ smoothNorm ε (w₀ + ⟨p.1, p.2⟩)) hcont_F
  have hlhs : ∀ y, smoothNorm ε (w₀ + linC N c y)
      = smoothNorm ε (w₀ + ⟨∑ i, aVec N c i * y i, ∑ i, bVec N c i * y i⟩) := fun y ↦ by
    congr 2
    apply Complex.ext
    · exact linC_re N c y
    · exact linC_im N c y
  simp_rw [hlhs]
  rw [htwo]
  rw [integral_gaussC_eq_gauss2 (fun z ↦ smoothNorm ε (w₀ + (σ : ℂ) * z))
    ((continuous_smoothNorm ε).comp (continuous_const.add (continuous_const.mul continuous_id)))]
  refine integral_congr_ae (Filter.Eventually.of_forall fun p ↦ ?_)
  dsimp only
  congr 2
  apply Complex.ext <;>
    simp [F2, Complex.mul_re, Complex.mul_im, Complex.div_ofReal_re, Complex.div_ofReal_im] <;>
    ring

private def aDiag (N : ℕ) (σ : ℝ) : MvPolynomial (Fin (N + N)) ℝ :=
  C (σ / (4 * √(N : ℝ))) * aDiagRaw N

private def bDiag (N : ℕ) (σ : ℝ) : MvPolynomial (Fin (N + N)) ℝ :=
  C (σ / (4 * √(N : ℝ))) * bDiagRaw N

private lemma chaos3_aDiag (N : ℕ) (σ : ℝ) : Chaos3 (aDiag N σ) :=
  (Chaos3.finset_sum _ fun l _ ↦ chaos3_reW N l l l).const_mul _

private lemma circular_aDiag_bDiag (N : ℕ) (σ : ℝ) :
    Circular (Jstd N) (aDiag N σ) (bDiag N σ) where
  anti := Jstd_anti N
  sq_diag := Jstd_sq_diag N
  sq_off := Jstd_sq_off N
  da := by
    unfold aDiag bDiag aDiagRaw bDiagRaw
    rw [rotD_C_mul, rotD_finset_sum]
    simp_rw [rotD_reW]
    rw [Finset.sum_neg_distrib, mul_neg]
  db := by
    unfold aDiag bDiag aDiagRaw bDiagRaw
    rw [rotD_C_mul, rotD_finset_sum]
    simp_rw [rotD_imW]

private lemma eval_aDiag_bDiag_eq (N : ℕ) (σ : ℝ) (y : Fin (N + N) → ℝ) :
    (⟨eval y (aDiag N σ), eval y (bDiag N σ)⟩ : ℂ)
      = ((σ / √(N : ℝ) : ℝ) : ℂ) * S_cub N y := by
  rw [S_cub_eq_poly]
  unfold aDiag bDiag
  apply Complex.ext <;>
    simp [Complex.mul_re, Complex.mul_im, map_mul, eval_C] <;>
    ring

/-- **All-buffer complex PVD**: for any circular cubic `(a, b)` (`Chaos3 a`, `Circular J a b`) and
any real buffer amplitude `σ : ℝ`,
`∫ x, (∫ z : ℂ, √((eval x a + σ * z.re)^2 + (eval x b + σ * z.im)^2) ∂gaussC) ∂(stdGaussian d)`
`≤ (√π / 2) * √(gaussE d (radU a b) + σ^2)`. -/
theorem Circular.buffered_first_moment_le_sqrt_pi_div_two {d : ℕ} {J : Fin d → Fin d → ℝ}
    {a b : MvPolynomial (Fin d) ℝ} (hc : Circular J a b) (ha : Chaos3 a) (σ : ℝ) :
    ∫ x, (∫ z : ℂ, √((eval x a + σ * z.re) ^ 2 + (eval x b + σ * z.im) ^ 2) ∂gaussC)
        ∂(stdGaussian d)
      ≤ (√Real.pi / 2) * √(gaussE d (radU a b) + σ ^ 2) := by
  have aux_pos : ∀ {σ' : ℝ}, 0 < σ' →
      ∫ x, (∫ z : ℂ, √((eval x a + σ' * z.re) ^ 2 + (eval x b + σ' * z.im) ^ 2) ∂gaussC)
          ∂(stdGaussian d)
        ≤ (√Real.pi / 2) * √(gaussE d (radU a b) + σ' ^ 2) := by
    intro σ' hσ'
    set I_lhs := ∫ x, (∫ z : ℂ,
      √((eval x a + σ' * z.re) ^ 2 + (eval x b + σ' * z.im) ^ 2) ∂gaussC) ∂(stdGaussian d)
    set R_rhs := (√Real.pi / 2) * √(gaussE d (radU a b) + σ' ^ 2)
    have hbound : ∀ {ε : ℝ}, 0 < ε → ∀ {N : ℕ}, 1 ≤ N →
        I_lhs ≤ R_rhs + ε + (C_lind * σ' ^ 3 / ε ^ 2) / √(N : ℝ) := by
      intro ε hε N hN
      set s := σ' / √(N : ℝ)
      have hN_pos : (0 : ℝ) < N := by exact_mod_cast hN
      have hs_pos : 0 < s := by positivity
      set A_tot : MvPolynomial (Fin (d + (N + N))) ℝ :=
        rename (Fin.castAdd (N + N)) a + rename (Fin.natAdd d) (aDiag N σ')
      set B_tot : MvPolynomial (Fin (d + (N + N))) ℝ :=
        rename (Fin.castAdd (N + N)) b + rename (Fin.natAdd d) (bDiag N σ')
      have hA_tot : Chaos3 A_tot :=
        (ha.rename_inj (Fin.castAdd_injective d (N + N))).add
          ((chaos3_aDiag N σ').rename_inj (Fin.natAdd_injective (N + N) d))
      have hC_tot : Circular (Jsum J (Jstd N)) A_tot B_tot :=
        hc.sum (circular_aDiag_bDiag N σ')
      have hpvd := hC_tot.first_moment_le_sqrt_pi_div_two hA_tot
      have heval_A : ∀ (x : Fin d → ℝ) (y : Fin (N + N) → ℝ),
          eval (joinFin d (N + N) (x, y)) A_tot = eval x a + eval y (aDiag N σ') := fun x y ↦ by
        have hL : joinFin d (N + N) (x, y) ∘ Fin.castAdd (N + N) = x := funext (joinFin_castAdd x y)
        have hR : joinFin d (N + N) (x, y) ∘ Fin.natAdd d = y := funext (joinFin_natAdd x y)
        unfold A_tot
        rw [map_add, eval_rename, eval_rename, hL, hR]
      have heval_B : ∀ (x : Fin d → ℝ) (y : Fin (N + N) → ℝ),
          eval (joinFin d (N + N) (x, y)) B_tot = eval x b + eval y (bDiag N σ') := fun x y ↦ by
        have hL : joinFin d (N + N) (x, y) ∘ Fin.castAdd (N + N) = x := funext (joinFin_castAdd x y)
        have hR : joinFin d (N + N) (x, y) ∘ Fin.natAdd d = y := funext (joinFin_natAdd x y)
        unfold B_tot
        rw [map_add, eval_rename, eval_rename, hL, hR]
      have hnorm_tot : ∀ (x : Fin d → ℝ) (y : Fin (N + N) → ℝ),
          √(eval (joinFin d (N + N) (x, y)) (radU A_tot B_tot))
            = ‖(⟨eval x a, eval x b⟩ : ℂ) + (s : ℂ) * S_cub N y‖ := fun x y ↦ by
        rw [Complex.norm_def, radU]
        congr 1
        simp only [map_add, map_mul, heval_A, heval_B]
        have he := eval_aDiag_bDiag_eq N σ' y
        have hre := congrArg Complex.re he
        have him := congrArg Complex.im he
        dsimp only at hre him
        rw [hre, him, Complex.normSq_apply]
        simp only [Complex.add_re, Complex.add_im]
        ring
      have hvar_tot : gaussE (d + (N + N)) (radU A_tot B_tot) = gaussE d (radU a b) + σ' ^ 2 := by
        rw [gaussE_apply, integral_stdGaussian_add (integrable_eval _)]
        have hinner : ∀ x : Fin d → ℝ,
            ∫ y, eval (joinFin d (N + N) (x, y)) (radU A_tot B_tot) ∂(stdGaussian (N + N))
              = eval x (radU a b) + σ' ^ 2 := fun x ↦ by
          have hpt : ∀ y, eval (joinFin d (N + N) (x, y)) (radU A_tot B_tot)
              = (eval x (radU a b) + s ^ 2 * Complex.normSq (S_cub N y))
                + (2 * eval x a * s * (S_cub N y).re + 2 * eval x b * s * (S_cub N y).im) := by
            intro y
            have hn := hnorm_tot x y
            have hsq := congrArg (fun t : ℝ ↦ t ^ 2) hn
            rw [Real.sq_sqrt (eval_radU_nonneg _ _ _), ← Complex.normSq_eq_norm_sq] at hsq
            rw [hsq]
            simp only [radU, map_add, map_mul, Complex.normSq_apply, Complex.add_re,
              Complex.add_im, Complex.re_ofReal_mul, Complex.im_ofReal_mul]
            ring
          simp_rw [hpt]
          have hS_re : Integrable (fun y ↦ (S_cub N y).re) (stdGaussian (N + N)) :=
            (integrable_S_cub N).re
          have hS_im : Integrable (fun y ↦ (S_cub N y).im) (stdGaussian (N + N)) :=
            (integrable_S_cub N).im
          have h1 : Integrable (fun y ↦ eval x (radU a b) + s ^ 2 * Complex.normSq (S_cub N y))
              (stdGaussian (N + N)) :=
            (integrable_const _).add ((integrable_normSq_S_cub N).const_mul _)
          have h2 : Integrable (fun y ↦ 2 * eval x a * s * (S_cub N y).re
              + 2 * eval x b * s * (S_cub N y).im) (stdGaussian (N + N)) :=
            (hS_re.const_mul _).add (hS_im.const_mul _)
          have hm_re : ∫ y, (S_cub N y).re ∂(stdGaussian (N + N)) = 0 := by
            have h := integral_re (integrable_S_cub N)
            simp only [RCLike.re_to_complex, integral_S_cub_eq_zero N, Complex.zero_re] at h
            exact h
          have hm_im : ∫ y, (S_cub N y).im ∂(stdGaussian (N + N)) = 0 := by
            have h := integral_im (integrable_S_cub N)
            simp only [RCLike.im_to_complex, integral_S_cub_eq_zero N, Complex.zero_im] at h
            exact h
          rw [integral_add h1 h2,
            integral_add (integrable_const _) ((integrable_normSq_S_cub N).const_mul _),
            integral_const, probReal_univ, one_smul, integral_const_mul, integral_normSq_S_cub N,
            integral_add (hS_re.const_mul _) (hS_im.const_mul _),
            integral_const_mul, integral_const_mul, hm_re, hm_im]
          dsimp only [s]
          rw [div_pow, Real.sq_sqrt hN_pos.le]
          field_simp [hN_pos.ne']
          ring
        simp_rw [hinner]
        rw [integral_add (integrable_eval _) (integrable_const _), ← gaussE_apply, integral_const,
          probReal_univ, one_smul]
      rw [hvar_tot] at hpvd
      have hint_sqrt_tot : Integrable (fun u ↦ √(eval u (radU A_tot B_tot)))
          (stdGaussian (d + (N + N))) :=
        integrable_sqrt (eval_radU_nonneg _ _) (integrable_eval _)
      have hsplit_tot := integral_stdGaussian_add hint_sqrt_tot
      simp_rw [hnorm_tot] at hsplit_tot
      have hprod_tot : Integrable (fun p : (Fin d → ℝ) × (Fin (N + N) → ℝ) ↦
          ‖(⟨eval p.1 a, eval p.1 b⟩ : ℂ) + (s : ℂ) * S_cub N p.2‖)
          ((stdGaussian d).prod (stdGaussian (N + N))) := by
        have hm := measurePreserving_joinFin d (N + N)
        have hi := (hm.integrable_comp_emb (joinFin d (N + N)).measurableEmbedding).2 hint_sqrt_tot
        exact hi.congr (Filter.Eventually.of_forall fun p ↦ hnorm_tot p.1 p.2)
      set fy : (Fin d → ℝ) → ℝ := fun x ↦
        ∫ y, ‖(⟨eval x a, eval x b⟩ : ℂ) + (s : ℂ) * S_cub N y‖ ∂(stdGaussian (N + N))
      set K_err : ℝ := (N : ℝ) * ((C_lind / ε ^ 2) * |s| ^ 3)
      have hfy_int : Integrable fy (stdGaussian d) := hprod_tot.integral_prod_left
      have hfy_eps : Integrable (fun x ↦ fy x + ε) (stdGaussian d) :=
        hfy_int.add (integrable_const ε)
      have hx_dom : Integrable (fun x : Fin d → ℝ ↦ (fy x + ε) + K_err) (stdGaussian d) :=
        hfy_eps.add (integrable_const K_err)
      have hpt_x : ∀ x : Fin d → ℝ,
          ∫ z : ℂ, √((eval x a + σ' * z.re) ^ 2 + (eval x b + σ' * z.im) ^ 2) ∂gaussC
            ≤ (fy x + ε) + K_err := by
        intro x
        set w₀ : ℂ := ⟨eval x a, eval x b⟩
        have h1 : ∫ z : ℂ, √((eval x a + σ' * z.re) ^ 2 + (eval x b + σ' * z.im) ^ 2) ∂gaussC
            ≤ ∫ z : ℂ, smoothNorm ε (w₀ + (σ' : ℂ) * z) ∂gaussC := by
          have hs_int : Integrable (fun z : ℂ ↦ smoothNorm ε (w₀ + (σ' : ℂ) * z)) gaussC := by
            refine integrable_smoothNorm_comp (by fun_prop) ?_ ε hε.le
            refine ((integrable_const ‖w₀‖).add (moments_id_gaussC.2.1.norm.const_mul |σ'|)).mono'
              (by fun_prop) (Filter.Eventually.of_forall fun z ↦ ?_)
            dsimp only [Pi.add_apply]
            rw [Real.norm_eq_abs, abs_norm]
            exact (norm_add_le _ _).trans (by rw [norm_mul, Complex.norm_real, Real.norm_eq_abs])
          refine integral_mono_of_nonneg
            (Filter.Eventually.of_forall fun _ ↦ Real.sqrt_nonneg _) hs_int
            (Filter.Eventually.of_forall fun z ↦ ?_)
          dsimp only
          have heq : √((eval x a + σ' * z.re) ^ 2 + (eval x b + σ' * z.im) ^ 2)
              = ‖w₀ + (σ' : ℂ) * z‖ := by
            rw [Complex.norm_def, Complex.normSq_apply]
            congr 1
            simp only [w₀, Complex.add_re, Complex.add_im, Complex.re_ofReal_mul,
              Complex.im_ofReal_mul]
            ring
          rw [heq]
          exact norm_le_smoothNorm ε _
        rw [← integral_smoothNorm_S_lin_eq_gaussC hN hσ' ε w₀] at h1
        have hlind := (abs_le.mp (lindeberg_ind hε s N w₀)).2
        have h2 : ∫ y, smoothNorm ε (w₀ + (s : ℂ) * S_cub N y) ∂(stdGaussian (N + N))
            ≤ (∫ y, ‖w₀ + (s : ℂ) * S_cub N y‖ ∂(stdGaussian (N + N))) + ε := by
          have hn_int : Integrable (fun y ↦ ‖w₀ + (s : ℂ) * S_cub N y‖)
              (stdGaussian (N + N)) := by
            refine ((integrable_const ‖w₀‖).add ((integrable_S_cub N).norm.const_mul |s|)).mono'
              ((continuous_const.add (continuous_const.mul (continuous_S_cub N))).norm
                |>.aestronglyMeasurable)
              (Filter.Eventually.of_forall fun y ↦ ?_)
            dsimp only [Pi.add_apply, Pi.mul_apply]
            rw [Real.norm_eq_abs, abs_norm]
            exact (norm_add_le _ _).trans (by rw [norm_mul, Complex.norm_real, Real.norm_eq_abs])
          calc ∫ y, smoothNorm ε (w₀ + (s : ℂ) * S_cub N y) ∂(stdGaussian (N + N))
              ≤ ∫ y, (‖w₀ + (s : ℂ) * S_cub N y‖ + ε) ∂(stdGaussian (N + N)) :=
                integral_mono_of_nonneg
                  (Filter.Eventually.of_forall fun y ↦ smoothNorm_nonneg ε _)
                  (hn_int.add (integrable_const ε))
                  (Filter.Eventually.of_forall fun y ↦ smoothNorm_le_norm_add ε hε.le _)
            _ = (∫ y, ‖w₀ + (s : ℂ) * S_cub N y‖ ∂(stdGaussian (N + N))) + ε := by
                rw [integral_add hn_int (integrable_const ε), integral_const, probReal_univ,
                  one_smul]
        dsimp only [fy, K_err, w₀] at h1 hlind h2 ⊢
        linarith
      have h_int_x := integral_mono_of_nonneg
        (Filter.Eventually.of_forall fun x ↦ integral_nonneg fun z ↦ Real.sqrt_nonneg _)
        hx_dom (Filter.Eventually.of_forall hpt_x)
      rw [integral_add hfy_eps (integrable_const K_err),
        integral_add hfy_int (integrable_const ε)] at h_int_x
      simp only [integral_const, probReal_univ, one_smul] at h_int_x
      dsimp only [fy, K_err] at h_int_x
      rw [← hsplit_tot] at h_int_x
      have herr_eq : (N : ℝ) * ((C_lind / ε ^ 2) * |s| ^ 3)
          = (C_lind * σ' ^ 3 / ε ^ 2) / √(N : ℝ) := by
        rw [abs_of_pos hs_pos]
        dsimp only [s]
        have hsqrt_pos : 0 < √(N : ℝ) := Real.sqrt_pos.mpr hN_pos
        have hsqrt3 : (√(N : ℝ)) ^ 3 = (N : ℝ) * √(N : ℝ) := by
          rw [pow_succ, Real.sq_sqrt hN_pos.le]
        rw [div_pow, hsqrt3]
        field_simp [hε.ne', hN_pos.ne', hsqrt_pos.ne']
      rw [herr_eq] at h_int_x
      dsimp only [I_lhs, R_rhs]
      linarith [h_int_x, hpvd]
    by_contra! hlt
    set δ := I_lhs - R_rhs
    have hδ : 0 < δ := sub_pos.mpr hlt
    set ε := δ / 3
    have hε : 0 < ε := by positivity
    set K := C_lind * σ' ^ 3 / ε ^ 2
    have hK_nn : 0 ≤ K := by
      have := C_lind_nonneg
      positivity
    obtain ⟨N, hN_gt⟩ := exists_nat_gt ((3 * K / δ) ^ 2 + 1)
    have hN1 : 1 ≤ N := by
      have h1 : (1 : ℝ) < N := lt_of_le_of_lt (by linarith [sq_nonneg (3 * K / δ)]) hN_gt
      exact le_of_lt (by exact_mod_cast h1)
    have hN_sq : (3 * K / δ) ^ 2 < (N : ℝ) := lt_of_le_of_lt (by linarith) hN_gt
    have hN_pos : (0 : ℝ) < N := by exact_mod_cast hN1
    have hsqrt_gt : 3 * K / δ < √(N : ℝ) := by
      rw [← Real.sqrt_sq (by positivity : 0 ≤ 3 * K / δ)]
      exact Real.sqrt_lt_sqrt (by positivity) hN_sq
    have herr_lt : K / √(N : ℝ) < δ / 3 := by
      rw [div_lt_iff₀ (Real.sqrt_pos.mpr hN_pos)]
      have := (div_lt_iff₀ hδ).mp hsqrt_gt
      linarith
    have hb := hbound hε hN1
    change I_lhs ≤ R_rhs + ε + K / √(N : ℝ) at hb
    dsimp only [ε, δ] at hb herr_lt
    linarith
  rcases lt_trichotomy σ 0 with hneg | rfl | hpos
  · have hpos' : 0 < -σ := neg_pos.mpr hneg
    have h := aux_pos hpos'
    rw [neg_sq] at h
    refine le_of_eq_of_le ?_ h
    refine integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_)
    dsimp only
    have hrot := integral_rot_continuous (-1) (by simp)
      (fun z : ℂ ↦ √((eval x a + -σ * z.re) ^ 2 + (eval x b + -σ * z.im) ^ 2)) (by fun_prop)
    rw [← hrot]
    refine integral_congr_ae (Filter.Eventually.of_forall fun z ↦ ?_)
    dsimp only
    congr 1
    simp only [neg_one_mul, Complex.neg_re, Complex.neg_im]
    ring
  · simp only [ zero_mul, add_zero, zero_pow two_ne_zero, integral_const, probReal_univ, one_smul]
    have hpt : (fun x : Fin d → ℝ ↦ √(eval x a ^ 2 + eval x b ^ 2))
        = fun x ↦ √(eval x (radU a b)) := by
      ext x; simp [radU, sq]
    rw [hpt]
    exact hc.first_moment_le_sqrt_pi_div_two ha
  · exact aux_pos hpos

/-- Radial-invariance identity for the complex Gaussian buffer:
`∫ z, ‖w + σ z‖ ∂gaussC = ∫ z, ‖(‖w‖ : ℂ) + σ z‖ ∂gaussC`. -/
lemma integral_norm_add_gaussC_eq_norm (w : ℂ) (σ : ℝ) :
    ∫ z : ℂ, ‖w + (σ : ℂ) * z‖ ∂gaussC = ∫ z : ℂ, ‖(‖w‖ : ℂ) + (σ : ℂ) * z‖ ∂gaussC := by
  by_cases hw : w = 0
  · simp [hw]
  · have hn : 0 < ‖w‖ := norm_pos_iff.mpr hw
    have hnc : (‖w‖ : ℂ) ≠ 0 := by exact_mod_cast hn.ne'
    set c : ℂ := conj w / (‖w‖ : ℂ)
    have hc : ‖c‖ = 1 := by
      simp [c, div_self hn.ne']
    rw [← integral_rot_gaussC c hc (fun z ↦ ‖(‖w‖ : ℂ) + (σ : ℂ) * z‖)]
    refine integral_congr_ae (Filter.Eventually.of_forall fun z ↦ ?_)
    dsimp only
    have hmul : c * (w + (σ : ℂ) * z) = (‖w‖ : ℂ) + (σ : ℂ) * (c * z) := by
      dsimp only [c]
      have hcw : conj w * w = (‖w‖ : ℂ) ^ 2 := Complex.conj_mul' w
      field_simp [hnc]
      linear_combination hcw
    rw [← hmul, norm_mul, hc, one_mul]

/-- **All-buffer `L¹`–`L²` inequality on `H₂,₁`**: for every `ψ ∈ H21 n` and `σ : ℝ`,
`∫ x, (∫ z : ℂ, ‖ψ x + (σ : ℂ) * z‖ ∂gaussC) ∂(stdGaussian (n + n))`
`≤ (√π / 2) * √(‖ψ‖^2 + σ^2)`. -/
theorem buffered_norm_H21_le_sqrt_pi_div_two (n : ℕ) {ψ : L2G n} (hψ : ψ ∈ H21 n) (σ : ℝ) :
    ∫ x, (∫ z : ℂ, ‖ψ x + (σ : ℂ) * z‖ ∂gaussC) ∂(stdGaussian (n + n))
      ≤ (√Real.pi / 2) * √(‖ψ‖ ^ 2 + σ ^ 2) := by
  by_cases h0 : ψ = 0
  · subst h0
    rw [norm_zero, zero_pow two_ne_zero, zero_add, Real.sqrt_sq_eq_abs]
    have hae : (fun x ↦ ∫ z : ℂ, ‖(0 : L2G n) x + (σ : ℂ) * z‖ ∂gaussC)
        =ᵐ[stdGaussian (n + n)] fun _ ↦ (√Real.pi / 2) * |σ| := by
      filter_upwards [Lp.coeFn_zero ℂ 2 (stdGaussian (n + n))] with x hx
      rw [hx]
      simp only [Pi.zero_apply, zero_add, norm_mul, Complex.norm_real, Real.norm_eq_abs]
      rw [integral_const_mul, PhysicalRice.mean_norm]
      ring
    rw [integral_congr_ae hae, integral_const, probReal_univ, one_smul]
  · have hpos : 0 < ‖ψ‖ := norm_pos_iff.mpr h0
    have hnc : (‖ψ‖ : ℂ) ≠ 0 := by exact_mod_cast hpos.ne'
    obtain ⟨A, B, hA, hc, haa, hae⟩ := law_of_unit_H21 n
      (Submodule.smul_mem _ ((‖ψ‖ : ℂ)⁻¹) hψ) (by
        rw [norm_smul, norm_inv, Complex.norm_real, Real.norm_eq_abs, abs_norm,
          inv_mul_cancel₀ hpos.ne'])
    set a := C ‖ψ‖ * A
    set b := C ‖ψ‖ * B
    have ha : Chaos3 a := hA.const_mul ‖ψ‖
    have hcirc : Circular (Jstd n) a b :=
      { anti := hc.anti
        sq_diag := hc.sq_diag
        sq_off := hc.sq_off
        da := by rw [rotD_C_mul, hc.da, mul_neg]
        db := by rw [rotD_C_mul, hc.db] }
    have hvar : gaussE (n + n) (radU a b) = ‖ψ‖ ^ 2 := by
      have hE := gaussE_isGaussianExpectation (n + n)
      have hU : gaussE (n + n) (radU a b) = 2 * gaussE (n + n) (a * a) := by
        unfold radU; rw [map_add, ← hcirc.gE_sq_eq hE]; ring
      have haa' : gaussE (n + n) (a * a) = ‖ψ‖ ^ 2 / 2 := by
        rw [gaussE_apply]
        have hpt : (fun x ↦ eval x (a * a)) = fun x ↦ ‖ψ‖ ^ 2 * eval x A ^ 2 := by
          ext x; simp [a, map_mul, eval_C]; ring
        rw [hpt, integral_const_mul, haa]; ring
      rw [hU, haa']; ring
    have hpvd := hcirc.buffered_first_moment_le_sqrt_pi_div_two ha σ
    rw [hvar] at hpvd
    refine le_of_eq_of_le ?_ hpvd
    refine integral_congr_ae ?_
    filter_upwards [hae, Lp.coeFn_smul ((‖ψ‖ : ℂ)⁻¹) ψ] with x h1 h2
    have hψx : ψ x = ⟨eval x a, eval x b⟩ := by
      have hmul : (‖ψ‖ : ℂ) * (((‖ψ‖ : ℂ)⁻¹ • ψ) x) = ψ x := by
        rw [h2, Pi.smul_apply, smul_eq_mul, ← mul_assoc, mul_inv_cancel₀ hnc, one_mul]
      rw [← hmul, h1]
      apply Complex.ext <;> simp [a, b, map_mul, eval_C]
    rw [hψx]
    refine integral_congr_ae (Filter.Eventually.of_forall fun z ↦ ?_)
    dsimp only
    rw [Complex.norm_def, Complex.normSq_apply]
    congr 1
    simp only [Complex.add_re, Complex.add_im, Complex.re_ofReal_mul, Complex.im_ofReal_mul]
    ring

/-- Radial form of `buffered_norm_H21_le_sqrt_pi_div_two`:
`∫ x, (∫ z : ℂ, ‖(‖ψ x‖ : ℂ) + (σ : ℂ) * z‖ ∂gaussC) ∂(stdGaussian (n + n))`
`≤ (√π / 2) * √(‖ψ‖^2 + σ^2)`. -/
theorem buffered_norm_H21_real_le_sqrt_pi_div_two (n : ℕ) {ψ : L2G n} (hψ : ψ ∈ H21 n) (σ : ℝ) :
    ∫ x, (∫ z : ℂ, ‖(‖ψ x‖ : ℂ) + (σ : ℂ) * z‖ ∂gaussC) ∂(stdGaussian (n + n))
      ≤ (√Real.pi / 2) * √(‖ψ‖ ^ 2 + σ ^ 2) := by
  simp_rw [← integral_norm_add_gaussC_eq_norm]
  exact buffered_norm_H21_le_sqrt_pi_div_two n hψ σ

/-! ### Section 4: Exact uninflated all-amplitude remote cubic energy cap -/

/-- **Exact uninflated all-amplitude remote cubic energy cap** (`higher-degree/STATUS.md` `4.18j`):
in the aligned coordinate frame `(H10 (n + 1)).starProjection h = t • zeta0 n`,
`‖pres‖^2 + t^2 ≤ π / 4` across the entire physical range `t ∈ [0, √π / 2]`. -/
theorem pres_sq_add_tOf_sq_le_pi_div_four {n : ℕ}
    {ft gt : (Fin ((n + 1) + (n + 1)) → ℝ) → ℂ}
    (hfm : Measurable ft) (hgm : Measurable gt)
    (hfb : ∀ x, ‖ft x‖ ≤ 1) (hgb : ∀ x, ‖gt x‖ ≤ 1) (f g : L2G (n + 1))
    (hfa : ⇑f =ᵐ[stdGaussian ((n + 1) + (n + 1))] ft)
    (hga : ⇑g =ᵐ[stdGaussian ((n + 1) + (n + 1))] gt)
    (hP : (H10 (n + 1)).starProjection (hOf (n + 1) f g)
      = ((tOf (n + 1) f g : ℝ) : ℂ) • zeta0 n) :
    ‖pres hfm hgm hfb hgb‖ ^ 2 + tOf (n + 1) f g ^ 2 ≤ Real.pi / 4 := by
  set p := pres hfm hgm hfb hgb
  set τ := ‖p‖
  set t := tOf (n + 1) f g
  have ht_nn : 0 ≤ t := norm_nonneg _
  have hτ_nn : 0 ≤ τ := norm_nonneg _
  have hτ_lt : τ < √Real.pi / 2 := norm_pres_lt_sqrt_pi_div_two hfm hgm hfb hgb
  have hR_sq : (√Real.pi / 2) ^ 2 = Real.pi / 4 := by
    rw [div_pow, Real.sq_sqrt Real.pi_pos.le]; norm_num
  have hτ_sq_lt : τ ^ 2 < Real.pi / 4 := by
    rw [← hR_sq]
    exact sq_lt_sq.mpr (by rw [abs_of_nonneg hτ_nn, abs_of_nonneg (by positivity)]; exact hτ_lt)
  set D := Real.pi / 4 - τ ^ 2
  have hD_pos : 0 < D := sub_pos.mpr hτ_sq_lt
  set lam := t / D
  have hlam_nn : 0 ≤ lam := div_nonneg ht_nn hD_pos.le
  -- Pair `(h, k)` against `(zeta0 n, T n 0 p)`
  have hz : (H10 (n + 1)).starProjection (zeta0 n) = zeta0 n :=
    Submodule.starProjection_eq_self_iff.mpr zeta0_mem
  have hpair_h : (inner ℂ (zeta0 n) (hOf (n + 1) f g)).re = t := by
    rw [← hz, Submodule.inner_starProjection_left_eq_right, hP, inner_smul_right,
      inner_self_eq_norm_sq_to_K, norm_zeta0]
    simp [t]
  have hpair_k : (inner ℂ (T n 0 p) (kOf (n + 1) f g)).re = τ ^ 2 := by
    rw [inner_T_left (measurable_kt hfm hgm) (norm_kt_le hfb hgb) 0 p (kOf (n + 1) f g)
      (kOf_ae f g hfa hga), inner_pres_proj hfm hgm hfb hgb, re_inner_self]
  set q : L2G n := (lam : ℂ) • p
  have hq_mem : q ∈ H21 n := Submodule.smul_mem _ _ (pres_mem hfm hgm hfb hgb)
  have hq_norm_sq : ‖q‖ ^ 2 = lam ^ 2 * τ ^ 2 := by
    rw [norm_smul, Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg hlam_nn, mul_pow]
  set w_plus : L2G (n + 1) := zeta0 n + T n 0 q
  set w_minus : L2G (n + 1) := zeta0 n - T n 0 q
  have hpolar : t + lam * τ ^ 2
      = ((inner ℂ w_plus f).re + (inner ℂ w_minus g).re) / 2 := by
    have hTq : T n 0 q = (lam : ℂ) • T n 0 p := map_smul (T n 0) (lam : ℂ) p
    have hwf : inner ℂ w_plus f = inner ℂ (zeta0 n + (lam : ℂ) • T n 0 p)
        (hOf (n + 1) f g + kOf (n + 1) f g) := by
      dsimp only [w_plus]
      rw [hTq]
      congr 1
      exact (hOf_add_kOf (n + 1) f g).symm
    have hwg : inner ℂ w_minus g = inner ℂ (zeta0 n - (lam : ℂ) • T n 0 p)
        (hOf (n + 1) f g - kOf (n + 1) f g) := by
      dsimp only [w_minus]
      rw [hTq]
      congr 1
      exact (hOf_sub_kOf (n + 1) f g).symm
    rw [hwf, hwg]
    simp only [inner_add_left, inner_sub_left, inner_add_right, inner_sub_right,
      inner_smul_left, Complex.conj_ofReal, Complex.add_re, Complex.sub_re,
      Complex.re_ofReal_mul, hpair_h, hpair_k]
    ring
  have hpair_le : ∀ (w : L2G (n + 1)) (u : L2G (n + 1))
      (ut : (Fin ((n + 1) + (n + 1)) → ℝ) → ℂ),
      (⇑u =ᵐ[stdGaussian ((n + 1) + (n + 1))] ut) → (∀ x, ‖ut x‖ ≤ 1) →
      (inner ℂ w u).re ≤ ∫ x, ‖w x‖ ∂(stdGaussian ((n + 1) + (n + 1))) := by
    intro w u ut hu hub
    calc (inner ℂ w u).re
        ≤ ‖inner ℂ w u‖ := Complex.re_le_norm _
      _ ≤ ∫ x, ‖conj (w x) * u x‖ ∂(stdGaussian ((n + 1) + (n + 1))) := by
          rw [inner_L2]; exact norm_integral_le_integral_norm _
      _ ≤ ∫ x, ‖w x‖ ∂(stdGaussian ((n + 1) + (n + 1))) :=
          integral_mono_of_nonneg (Filter.Eventually.of_forall fun _ ↦ norm_nonneg _)
            ((Lp.memLp w).integrable one_le_two).norm (by
              filter_upwards [hu] with x hx
              rw [norm_mul, Complex.norm_conj, hx]
              exact mul_le_of_le_one_right (norm_nonneg _) (hub x))
  have hzeta_ae : ⇑(zeta0 n) =ᵐ[stdGaussian ((n + 1) + (n + 1))]
      fun x ↦ (((√2 : ℝ) : ℂ)⁻¹) * zc (n + 1) 0 x := by
    filter_upwards [Lp.coeFn_smul (((√2 : ℝ) : ℂ)⁻¹) (zL (n + 1) 0), zL_ae (n + 1) 0]
      with x h1 h2
    rw [zeta0, h1, Pi.smul_apply, smul_eq_mul, h2]
  have hTq_ae : ⇑(T n 0 q) =ᵐ[stdGaussian ((n + 1) + (n + 1))] tensorFn n (fibreB 0) ⇑q :=
    T_ae 0 q (Filter.EventuallyEq.refl _ _)
  have hw_plus_l1 : ∫ x, ‖w_plus x‖ ∂(stdGaussian ((n + 1) + (n + 1)))
      = ∫ y, (∫ z : ℂ, ‖q y + (1 : ℂ) * z‖ ∂gaussC) ∂(stdGaussian (n + n)) := by
    have hae : (fun x ↦ ‖w_plus x‖) =ᵐ[stdGaussian ((n + 1) + (n + 1))]
        fun x ↦ ‖(((√2 : ℝ) : ℂ)⁻¹) * zc (n + 1) 0 x + tensorFn n (fibreB 0) ⇑q x‖ := by
      filter_upwards [Lp.coeFn_add (zeta0 n) (T n 0 q), hzeta_ae, hTq_ae] with x h1 h2 h3
      rw [h1, Pi.add_apply, h2, h3]
    have hi : Integrable (fun x ↦
        ‖(((√2 : ℝ) : ℂ)⁻¹) * zc (n + 1) 0 x + tensorFn n (fibreB 0) ⇑q x‖)
        (stdGaussian ((n + 1) + (n + 1))) :=
      (((Lp.memLp w_plus).integrable one_le_two).norm).congr hae
    rw [integral_congr_ae hae, integral_split2 _ hi]
    refine integral_congr_ae (Filter.Eventually.of_forall fun y ↦ ?_)
    refine integral_congr_ae (Filter.Eventually.of_forall fun z ↦ ?_)
    dsimp only
    rw [joinR_zc0, tensorFn_joinR]
    have hs : ((√2 : ℝ) : ℂ) ≠ 0 := by exact_mod_cast sqrt_two_ne
    simp only [fibreB, Matrix.cons_val_zero, Fin.isValue, mul_one, one_mul]
    congr 1
    field_simp [hs]
    ring
  have hw_minus_l1 : ∫ x, ‖w_minus x‖ ∂(stdGaussian ((n + 1) + (n + 1)))
      = ∫ y, (∫ z : ℂ, ‖q y + (1 : ℂ) * z‖ ∂gaussC) ∂(stdGaussian (n + n)) := by
    have hae : (fun x ↦ ‖w_minus x‖) =ᵐ[stdGaussian ((n + 1) + (n + 1))]
        fun x ↦ ‖(((√2 : ℝ) : ℂ)⁻¹) * zc (n + 1) 0 x - tensorFn n (fibreB 0) ⇑q x‖ := by
      filter_upwards [Lp.coeFn_sub (zeta0 n) (T n 0 q), hzeta_ae, hTq_ae] with x h1 h2 h3
      rw [h1, Pi.sub_apply, h2, h3]
    have hi : Integrable (fun x ↦
        ‖(((√2 : ℝ) : ℂ)⁻¹) * zc (n + 1) 0 x - tensorFn n (fibreB 0) ⇑q x‖)
        (stdGaussian ((n + 1) + (n + 1))) :=
      (((Lp.memLp w_minus).integrable one_le_two).norm).congr hae
    rw [integral_congr_ae hae, integral_split2 _ hi]
    refine integral_congr_ae (Filter.Eventually.of_forall fun y ↦ ?_)
    dsimp only
    have hrot := integral_rot_gaussC (-1) (by simp) (fun z : ℂ ↦ ‖q y + (1 : ℂ) * z‖)
    rw [← hrot]
    refine integral_congr_ae (Filter.Eventually.of_forall fun z ↦ ?_)
    dsimp only
    rw [joinR_zc0, tensorFn_joinR]
    have hs : ((√2 : ℝ) : ℂ) ≠ 0 := by exact_mod_cast sqrt_two_ne
    simp only [fibreB, Matrix.cons_val_zero, Fin.isValue, mul_one, one_mul, neg_one_mul]
    rw [← norm_neg]
    congr 1
    field_simp [hs]
    ring
  have hbuf := buffered_norm_H21_le_sqrt_pi_div_two n hq_mem 1
  simp only [hq_norm_sq, one_pow, Complex.ofReal_one] at hbuf
  have hp_f := hpair_le w_plus f ft hfa hfb
  have hp_g := hpair_le w_minus g gt hga hgb
  rw [hw_plus_l1] at hp_f
  rw [hw_minus_l1] at hp_g
  have hineq : t + lam * τ ^ 2 ≤ (√Real.pi / 2) * √(lam ^ 2 * τ ^ 2 + 1) := by
    linarith [hpolar, hp_f, hp_g, hbuf]
  have hsq_ineq : (t + lam * τ ^ 2) ^ 2 ≤ (Real.pi / 4) * (lam ^ 2 * τ ^ 2 + 1) := by
    have h1 := pow_le_pow_left₀ (by positivity) hineq 2
    rw [mul_pow, hR_sq, Real.sq_sqrt (by positivity)] at h1
    exact h1
  have hlhs_eq : t + lam * τ ^ 2 = t * (Real.pi / 4) / D := by
    dsimp only [lam]
    field_simp [hD_pos.ne']
    dsimp only [D]
    ring
  have hrhs_eq : (Real.pi / 4) * (lam ^ 2 * τ ^ 2 + 1)
      = (Real.pi / 4) * (t ^ 2 * τ ^ 2 + D ^ 2) / D ^ 2 := by
    dsimp only [lam]
    field_simp [hD_pos.ne']
  rw [hlhs_eq, div_pow, hrhs_eq, div_le_div_iff_of_pos_right (pow_pos hD_pos 2)] at hsq_ineq
  have hpi4 : 0 < Real.pi / 4 := by positivity
  have hmul_D : t ^ 2 * D ≤ D ^ 2 := by
    have h2 : (Real.pi / 4) * (t ^ 2 * (Real.pi / 4))
        ≤ (Real.pi / 4) * (t ^ 2 * τ ^ 2 + D ^ 2) := by linarith [hsq_ineq]
    have h3 := le_of_mul_le_mul_left h2 hpi4
    dsimp only [D] at h3 ⊢
    nlinarith
  have ht_sq_le : t ^ 2 ≤ D := le_of_mul_le_mul_right (by linarith [hmul_D]) hD_pos
  dsimp only [D] at ht_sq_le
  linarith

end

end Grothe.LowerAnalytic
