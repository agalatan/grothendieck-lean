import Grothe.Upper.Weighted.Rectangular
import Grothe.Upper.Rounding.ChaosRealise
import Mathlib.Algebra.MvPolynomial.CommRing
import Mathlib.Data.Nat.Choose.Central
import Mathlib.MeasureTheory.Measure.Lebesgue.EqHaar

set_option warningAsError true

/-!
# Weighted phase split, 2D weighted-Wick projection, and low-degree polynomial tail

Formalizes the weighted Wick projection and polynomial-tail algebra of
`two-bounds §4`, `projection §§1–3`, and `joint-cells §3`:

1. Radial scaling `scaleC` pushing `muAlpha α` (`α > 0`) to `gaussC`, the orthonormal weighted Wick
   bases `hfunAlpha α` and `hfunAlpha2 α₁ α₂`, and polynomial degree preservation `IsPoly2Deg d`
   under Gaussian weight changes and rotated Ornstein–Uhlenbeck smoothing `smoothMap`;
2. The weighted 1D phase projection `phaseProj1 α N` and residual `phaseRes1 α N`, proving
   `∫ z, ‖phaseRes1 α N z‖ ^ 2 ∂(muAlpha α) =
     1 - (π / 4) * ∑ k ∈ range N, (Nat.choose (2 * k) k : ℝ) ^ 2 / (16 ^ k * (k + 1))`;
3. The 2D weighted-Wick decomposition `F = polyS + phaseU2 + resE` on `muAlpha2 α α`, density
   comparison `‖polyS‖_{mu2}² ≤ α⁻² * (1 + ‖F - phase2‖_{α,α}²)`, and integer bin-matrix residual
   lower bounds;
4. Polarized bidegree cross-energies `symCross` and the weighted Wiener `l1w` polynomial tail bound
   `∑' n, |bivarKernel P Q μ (n + K)| ≤ (∑' p, |μ p|) * b_* ^ d * r⁻¹ ^ (2 * K + 1)`.
-/

namespace Grothe.Upper.Weighted

open MeasureTheory ProbabilityTheory Complex Real Finset MvPolynomial
open scoped Real ComplexConjugate ENNReal InnerProductSpace Polynomial

noncomputable section

/-! ### 1. Radial scaling `scaleC`, weighted Wick bases, and degree preservation -/

/-- Real scalar dilation `z ↦ (c : ℂ) * z` on `ℂ`. -/
def scaleC (c : ℝ) (z : ℂ) : ℂ := (c : ℂ) * z

@[fun_prop]
lemma continuous_scaleC (c : ℝ) : Continuous (scaleC c) := by
  unfold scaleC; fun_prop

@[fun_prop]
lemma measurable_scaleC (c : ℝ) : Measurable (scaleC c) :=
  (continuous_scaleC c).measurable

lemma scaleC_mul (c₁ c₂ : ℝ) (z : ℂ) :
    scaleC c₁ (scaleC c₂ z) = scaleC (c₁ * c₂) z := by
  simp only [scaleC, Complex.ofReal_mul, mul_assoc]

lemma scaleC_one (z : ℂ) : scaleC 1 z = z := by
  simp [scaleC]

private def scaleLinR2 (c : ℝ) : (ℝ × ℝ) →ₗ[ℝ] (ℝ × ℝ) where
  toFun p := (c * p.1, c * p.2)
  map_add' p q := by ext <;> simp <;> ring
  map_smul' r p := by ext <;> simp <;> ring

private lemma det_scaleLinR2 (c : ℝ) : LinearMap.det (scaleLinR2 c) = c ^ 2 := by
  rw [← LinearMap.det_toMatrix (Module.Basis.finTwoProd ℝ), Matrix.det_fin_two]
  simp [LinearMap.toMatrix_apply, scaleLinR2, Module.Basis.finTwoProd, LinearEquiv.finTwoArrow, sq]

private lemma toC'_scaleLinR2 (c : ℝ) (p : ℝ × ℝ) :
    toC' (scaleLinR2 c p) = scaleC c (toC' p) := by
  simp only [toC', scaleLinR2, scaleC, LinearMap.coe_mk, AddHom.coe_mk, Complex.ofReal_mul]
  ring

/-- Pushing `muAlpha α` (`α > 0`) forward by `z ↦ √α * z` yields `gaussC`. -/
theorem map_scaleC_muAlpha {α : ℝ} (hα : 0 < α) :
    (muAlpha α).map (scaleC √α) = gaussC := by
  have hs : 0 < √α := Real.sqrt_pos.2 hα
  have hdet : LinearMap.det (scaleLinR2 √α) ≠ 0 := by
    rw [det_scaleLinR2, Real.sq_sqrt hα.le]; exact hα.ne'
  have hmL : Measurable (scaleLinR2 √α) :=
    (scaleLinR2 √α).continuous_of_finiteDimensional.measurable
  rw [← muAlpha_one, muAlpha, muAlpha,
    Measure.map_map (measurable_scaleC √α) measurable_toC']
  have hcomp : scaleC √α ∘ toC' = toC' ∘ scaleLinR2 √α := by
    funext p; exact (toC'_scaleLinR2 √α p).symm
  rw [hcomp, ← Measure.map_map measurable_toC' hmL]
  congr 1
  ext s hs_meas
  rw [Measure.map_apply hmL hs_meas, withDensity_apply _ hs_meas,
    withDensity_apply _ (hmL hs_meas)]
  have hlin_inv : ∀ p, scaleLinR2 (√α)⁻¹ (scaleLinR2 √α p) = p := fun p ↦ by
    ext <;> simp [scaleLinR2, ← mul_assoc, inv_mul_cancel₀ hs.ne']
  have hlin_inv' : ∀ q, scaleLinR2 √α (scaleLinR2 (√α)⁻¹ q) = q := fun q ↦ by
    ext <;> simp [scaleLinR2, ← mul_assoc, mul_inv_cancel₀ hs.ne']
  let e : (ℝ × ℝ) ≃ᵐ (ℝ × ℝ) :=
    { toFun := scaleLinR2 √α
      invFun := scaleLinR2 (√α)⁻¹
      left_inv := hlin_inv
      right_inv := hlin_inv'
      measurable_toFun := hmL
      measurable_invFun := (scaleLinR2 (√α)⁻¹).continuous_of_finiteDimensional.measurable }
  have hmp : Measure.map e (volume : Measure (ℝ × ℝ)) = ENNReal.ofReal (α⁻¹) • volume := by
    change Measure.map (scaleLinR2 √α) volume = _
    rw [Measure.map_linearMap_addHaar_eq_smul_addHaar volume hdet, det_scaleLinR2,
      Real.sq_sqrt hα.le, abs_of_pos (inv_pos.2 hα)]
  have hpt : ∀ p : ℝ × ℝ,
      ENNReal.ofReal (phi1 (α / 2) p ^ 2) =
        ENNReal.ofReal (α * phi1 (1 / 2) (e p) ^ 2) := fun p ↦ by
    congr 1
    rw [phi1_sq (half_pos hα).le, phi1_sq (by norm_num)]
    simp only [e, scaleLinR2, Gauss2.gR, MeasurableEquiv.coe_mk, Equiv.coe_fn_mk,
      LinearMap.coe_mk, AddHom.coe_mk]
    have hsq : √α ^ 2 = α := Real.sq_sqrt hα.le
    have hexp_eq :
        -((2 * (α / 2)) * p.1 ^ 2 + 2 * 0 * p.1 * p.2 + (2 * (α / 2)) * p.2 ^ 2) / 2 =
        -((2 * (1 / 2)) * (√α * p.1) ^ 2 + 2 * 0 * (√α * p.1) * (√α * p.2) +
          (2 * (1 / 2)) * (√α * p.2) ^ 2) / 2 := by
      rw [mul_pow, mul_pow, hsq]; ring
    simp only [zero_mul, add_zero]
    rw [hexp_eq]
    ring
  simp_rw [hpt]
  rw [← MeasureTheory.lintegral_indicator (hmL hs_meas)]
  have hind : ∀ p, (scaleLinR2 √α ⁻¹' s).indicator
      (fun p ↦ ENNReal.ofReal (α * phi1 (1 / 2) (e p) ^ 2)) p =
      (s.indicator (fun q ↦ ENNReal.ofReal (α * phi1 (1 / 2) q ^ 2))) (e p) := fun p ↦ by
    simp only [Set.indicator, Set.mem_preimage]; rfl
  simp_rw [hind]
  rw [← lintegral_map
    ((((measurable_phi1 (1 / 2)).pow_const 2).const_mul α).ennreal_ofReal.indicator hs_meas)
    e.measurable, hmp, lintegral_smul_measure, MeasureTheory.lintegral_indicator hs_meas,
    smul_eq_mul, ← lintegral_const_mul' _ _ ENNReal.ofReal_ne_top]
  refine setLIntegral_congr_fun hs_meas fun q _ ↦ ?_
  rw [← ENNReal.ofReal_mul (inv_pos.2 hα).le, ← mul_assoc, inv_mul_cancel₀ hα.ne', one_mul]

theorem measurePreserving_scaleC {α : ℝ} (hα : 0 < α) :
    MeasurePreserving (scaleC √α) (muAlpha α) gaussC :=
  ⟨measurable_scaleC √α, map_scaleC_muAlpha hα⟩

def scaleC_MeasurableEquiv {α : ℝ} (hα : 0 < α) : ℂ ≃ᵐ ℂ where
  toFun := scaleC √α
  invFun := scaleC (√α)⁻¹
  left_inv z := by
    have hs : √α ≠ 0 := (Real.sqrt_pos.2 hα).ne'
    rw [scaleC_mul, inv_mul_cancel₀ hs, scaleC_one]
  right_inv z := by
    have hs : √α ≠ 0 := (Real.sqrt_pos.2 hα).ne'
    rw [scaleC_mul, mul_inv_cancel₀ hs, scaleC_one]
  measurable_toFun := measurable_scaleC √α
  measurable_invFun := measurable_scaleC (√α)⁻¹

lemma map_scaleC_MeasurableEquiv {α : ℝ} (hα : 0 < α) :
    (muAlpha α).map (scaleC_MeasurableEquiv hα) = gaussC :=
  map_scaleC_muAlpha hα

/-- Orthonormal Wick basis on `L²(muAlpha α)` obtained by scaling `hfun`. -/
def hfunAlpha (α : ℝ) (i : ℕ × ℕ) (z : ℂ) : ℂ :=
  hfun i (scaleC √α z)

/-- Product orthonormal Wick basis on `L²(muAlpha2 α₁ α₂)`. -/
def hfunAlpha2 (α₁ α₂ : ℝ) (i : Idx2) (u : ℂ × ℂ) : ℂ :=
  hfunAlpha α₁ i.1 u.1 * hfunAlpha α₂ i.2 u.2

@[fun_prop]
lemma measurable_hfunAlpha (α : ℝ) (i : ℕ × ℕ) : Measurable (hfunAlpha α i) :=
  (measurable_hfun i).comp (measurable_scaleC √α)

@[fun_prop]
lemma measurable_hfunAlpha2 (α₁ α₂ : ℝ) (i : Idx2) : Measurable (hfunAlpha2 α₁ α₂ i) :=
  ((measurable_hfunAlpha α₁ i.1).comp measurable_fst).mul
    ((measurable_hfunAlpha α₂ i.2).comp measurable_snd)

lemma memLp_hfunAlpha {α : ℝ} (hα : 0 < α) (i : ℕ × ℕ) :
    MemLp (hfunAlpha α i) 2 (muAlpha α) :=
  (memLp_hfun i).comp_measurePreserving (measurePreserving_scaleC hα)

lemma memLp_hfunAlpha2 {α₁ α₂ : ℝ} (hα₁ : 0 < α₁) (hα₂ : 0 < α₂) (i : Idx2) :
    MemLp (hfunAlpha2 α₁ α₂ i) 2 (muAlpha2 α₁ α₂) :=
  memLp_prod_mul (memLp_hfunAlpha hα₁ i.1) (memLp_hfunAlpha hα₂ i.2)

lemma memLp_sum_finset {Ω ι : Type*} [MeasurableSpace Ω] {μ : Measure Ω}
    (S : Finset ι) (f : ι → Ω → ℂ) (hf : ∀ i ∈ S, MemLp (f i) 2 μ) :
    MemLp (fun x ↦ ∑ i ∈ S, f i x) 2 μ := by
  classical
  induction S using Finset.induction_on with
  | empty => simp
  | insert a S ha ih =>
    simp_rw [Finset.sum_insert ha]
    exact (hf a (Finset.mem_insert_self a S)).add
      (ih fun i hi ↦ hf i (Finset.mem_insert_of_mem hi))

lemma integral_hfunAlpha_mul {α : ℝ} (hα : 0 < α) (i j : ℕ × ℕ) :
    ∫ z, conj (hfunAlpha α i z) * hfunAlpha α j z ∂(muAlpha α) =
      if i = j then 1 else 0 := by
  let e := scaleC_MeasurableEquiv hα
  have h1 := integral_map_equiv e (fun w ↦ conj (hfun i w) * hfun j w) (μ := muAlpha α)
  rw [map_scaleC_MeasurableEquiv hα] at h1
  have h0 : ∫ z, conj (hfunAlpha α i z) * hfunAlpha α j z ∂(muAlpha α) =
      ∫ w, conj (hfun i w) * hfun j w ∂gaussC := h1.symm
  have hin : ∫ w, conj (hfun i w) * hfun j w ∂gaussC = ⟪hvec i, hvec j⟫_ℂ := by
    rw [hvec, hvec, inner_toLp]
  exact h0.trans (hin.trans (inner_hvec i j))

lemma integral_hfunAlpha2_mul {α₁ α₂ : ℝ} (hα₁ : 0 < α₁) (hα₂ : 0 < α₂) (i j : Idx2) :
    ∫ u, conj (hfunAlpha2 α₁ α₂ i u) * hfunAlpha2 α₁ α₂ j u ∂(muAlpha2 α₁ α₂) =
      if i = j then 1 else 0 := by
  have hpt : ∀ u : ℂ × ℂ,
      conj (hfunAlpha2 α₁ α₂ i u) * hfunAlpha2 α₁ α₂ j u =
        (conj (hfunAlpha α₁ i.1 u.1) * hfunAlpha α₁ j.1 u.1) *
          (conj (hfunAlpha α₂ i.2 u.2) * hfunAlpha α₂ j.2 u.2) := fun _ ↦ by
    simp only [hfunAlpha2, map_mul]; ring
  simp_rw [hpt]
  rw [muAlpha2,
    integral_prod_mul (fun z₁ ↦ conj (hfunAlpha α₁ i.1 z₁) * hfunAlpha α₁ j.1 z₁)
      (fun z₂ ↦ conj (hfunAlpha α₂ i.2 z₂) * hfunAlpha α₂ j.2 z₂),
    integral_hfunAlpha_mul hα₁, integral_hfunAlpha_mul hα₂]
  by_cases h1 : i.1 = j.1
  · by_cases h2 : i.2 = j.2
    · rw [ite_eq_left (Prod.ext h1 h2), ite_eq_left h1, ite_eq_left h2, mul_one]
    · have hne : i ≠ j := fun h ↦ h2 (congrArg Prod.snd h)
      simp [hne, h1, h2]
  · have hne : i ≠ j := fun h ↦ h1 (congrArg Prod.fst h)
    simp [hne, h1]

lemma hfunAlpha_rot (α : ℝ) (i : ℕ × ℕ) {c : ℂ} (hc : ‖c‖ = 1) (z : ℂ) :
    hfunAlpha α i (c * z) = c ^ i.1 * conj c ^ i.2 * hfunAlpha α i z := by
  have hcc : conj c * c = 1 := by
    rw [← Complex.normSq_eq_conj_mul_self, Complex.normSq_eq_norm_sq, hc]; simp
  have hsc : scaleC √α (c * z) = c * scaleC √α z := by simp [scaleC]; ring
  simp only [hfunAlpha, hfun, hsc, ev_mul_H hcc]; ring

lemma hfunAlpha2_rot2 (α₁ α₂ : ℝ) (i : Idx2) {c : ℂ} (hc : ‖c‖ = 1) (u : ℂ × ℂ) :
    hfunAlpha2 α₁ α₂ i (rot2 c u) =
      c ^ (i.1.1 + i.2.1) * conj c ^ (i.1.2 + i.2.2) * hfunAlpha2 α₁ α₂ i u := by
  simp only [hfunAlpha2, rot2, hfunAlpha_rot _ _ hc, pow_add]; ring

/-- Orthogonality of `H p q` to lower-degree bivariate monomials in `L²(gaussC)`. -/
lemma ip_H_monomial_eq_zero_of_lt {p q : ℕ} {s : Fin 2 →₀ ℕ} (c : ℂ)
    (hdeg : s 0 + s 1 < p + q) :
    ip (H p q) (monomial s c) = 0 := by
  induction p generalizing s c with
  | succ p ih =>
    rw [H_succ_left, ip_A0, pderiv_monomial]
    rcases Nat.eq_zero_or_pos (s 0) with h0 | hpos
    · simp [h0, ip]
    · apply ih
      have hs0 : ((s - Finsupp.single 0 1 : Fin 2 →₀ ℕ) : Fin 2 → ℕ) 0 = s 0 - 1 := by simp
      have hs1 : ((s - Finsupp.single 0 1 : Fin 2 →₀ ℕ) : Fin 2 → ℕ) 1 = s 1 := by simp
      rw [hs0, hs1]; omega
  | zero =>
    induction q generalizing s c with
    | succ q ih =>
      rw [H_zero_succ, ip_A1, pderiv_monomial]
      rcases Nat.eq_zero_or_pos (s 1) with h1 | hpos
      · simp [h1, ip]
      · apply ih
        have hs0 : ((s - Finsupp.single 1 1 : Fin 2 →₀ ℕ) : Fin 2 → ℕ) 0 = s 0 := by simp
        have hs1 : ((s - Finsupp.single 1 1 : Fin 2 →₀ ℕ) : Fin 2 → ℕ) 1 = s 1 - 1 := by simp
        rw [hs0, hs1]; omega
    | zero => omega

/-- Any `CPoly` of `totalDegree < p + q` is orthogonal to `H p q` in `L²(gaussC)`. -/
lemma ip_H_eq_zero_of_totalDegree_lt {p q : ℕ} {P : CPoly}
    (hP : P.totalDegree < p + q) :
    ip (H p q) P = 0 := by
  have hsum := P.as_sum
  unfold ip
  conv_lhs => rw [hsum]
  rw [Finset.mul_sum, map_sum]
  refine Finset.sum_eq_zero fun s hs ↦ ?_
  have hle : s 0 + s 1 ≤ P.totalDegree := by
    have h1 := MvPolynomial.le_totalDegree hs
    rwa [Finsupp.sum_fintype _ _ (fun _ ↦ rfl), Fin.sum_univ_two] at h1
  exact ip_H_monomial_eq_zero_of_lt (P.coeff s) (lt_of_le_of_lt hle hP)

private lemma totalDegree_pderiv_le {σ : Type*} (i : σ) (P : MvPolynomial σ ℂ) :
    (pderiv i P).totalDegree ≤ P.totalDegree := by
  classical
  change (pderiv i P).support.sup (fun s ↦ s.sum fun _ e ↦ e) ≤ P.totalDegree
  refine Finset.sup_le fun s hs ↦ ?_
  rw [MvPolynomial.mem_support_iff, MvPolynomial.coeff_pderiv] at hs
  have hmem : s + Finsupp.single i 1 ∈ P.support := by
    rw [MvPolynomial.mem_support_iff]
    intro h0; apply hs; rw [h0, zero_mul]
  have hle : (s + Finsupp.single i 1).sum (fun _ e ↦ e) ≤ P.totalDegree :=
    MvPolynomial.le_totalDegree hmem
  have hsum : (s + Finsupp.single i 1).sum (fun _ e ↦ e) = s.sum (fun _ e ↦ e) + 1 := by
    rw [Finsupp.sum_add_index' (fun _ ↦ rfl) (fun _ _ _ ↦ rfl), Finsupp.sum_single_index rfl]
  omega

private lemma totalDegree_X_le_one {τ : Type*} (k : τ) :
    (X k : MvPolynomial τ ℂ).totalDegree ≤ 1 := by
  rw [MvPolynomial.X]
  refine (MvPolynomial.totalDegree_monomial_le _ _).trans ?_
  simp

private lemma totalDegree_A0_le (P : CPoly) :
    (Grothe.Upper.A0 P).totalDegree ≤ P.totalDegree + 1 := by
  unfold Grothe.Upper.A0
  refine (MvPolynomial.totalDegree_sub _ _).trans (max_le ?_ ?_)
  · have hmul := MvPolynomial.totalDegree_mul (X 0 : CPoly) P
    have hX := totalDegree_X_le_one (τ := Fin 2) 0
    omega
  · exact (totalDegree_pderiv_le 1 P).trans (Nat.le_succ _)

private lemma totalDegree_A1_le (P : CPoly) :
    (Grothe.Upper.A1 P).totalDegree ≤ P.totalDegree + 1 := by
  unfold Grothe.Upper.A1
  refine (MvPolynomial.totalDegree_sub _ _).trans (max_le ?_ ?_)
  · have hmul := MvPolynomial.totalDegree_mul (X 1 : CPoly) P
    have hX := totalDegree_X_le_one (τ := Fin 2) 1
    omega
  · exact (totalDegree_pderiv_le 0 P).trans (Nat.le_succ _)

lemma totalDegree_H_le (p q : ℕ) : (H p q).totalDegree ≤ p + q := by
  induction p with
  | zero =>
    induction q with
    | zero => simp [H_zero_zero]
    | succ q ih =>
      rw [H_zero_succ]
      have h1 := totalDegree_A1_le (H 0 q)
      omega
  | succ p ih =>
    rw [H_succ_left]
    have h1 := totalDegree_A0_le (H p q)
    omega

/-- A map `A : ℂ × ℂ → ℂ` is represented by a `4`-variable polynomial in `(u.1, conj u.1, u.2,
conj u.2)` of total degree at most `d`. -/
def IsPoly2Deg (d : ℕ) (A : ℂ × ℂ → ℂ) : Prop :=
  ∃ P : P4, P.totalDegree ≤ d ∧ ∀ u, A u = ev4 u P

lemma IsPoly2Deg.mono {d₁ d₂ : ℕ} {A : ℂ × ℂ → ℂ} (hA : IsPoly2Deg d₁ A) (hd : d₁ ≤ d₂) :
    IsPoly2Deg d₂ A := by
  obtain ⟨P, hP, heq⟩ := hA
  exact ⟨P, hP.trans hd, heq⟩

lemma isPoly2Deg_zero (d : ℕ) : IsPoly2Deg d (fun _ ↦ 0) :=
  ⟨0, by simp, fun _ ↦ by simp [ev4]⟩

lemma IsPoly2Deg.add {d : ℕ} {A B : ℂ × ℂ → ℂ} (hA : IsPoly2Deg d A) (hB : IsPoly2Deg d B) :
    IsPoly2Deg d (fun u ↦ A u + B u) := by
  obtain ⟨P, hP, heqP⟩ := hA
  obtain ⟨Q, hQ, heqQ⟩ := hB
  refine ⟨P + Q, (MvPolynomial.totalDegree_add P Q).trans (max_le hP hQ), fun u ↦ ?_⟩
  simp [ev4, heqP, heqQ]

lemma IsPoly2Deg.sub {d : ℕ} {A B : ℂ × ℂ → ℂ} (hA : IsPoly2Deg d A) (hB : IsPoly2Deg d B) :
    IsPoly2Deg d (fun u ↦ A u - B u) := by
  obtain ⟨P, hP, heqP⟩ := hA
  obtain ⟨Q, hQ, heqQ⟩ := hB
  refine ⟨P - Q, (MvPolynomial.totalDegree_sub P Q).trans (max_le hP hQ), fun u ↦ ?_⟩
  simp [ev4, heqP, heqQ]

lemma IsPoly2Deg.const_mul {d : ℕ} (c : ℂ) {A : ℂ × ℂ → ℂ} (hA : IsPoly2Deg d A) :
    IsPoly2Deg d (fun u ↦ c * A u) := by
  obtain ⟨P, hP, heqP⟩ := hA
  refine ⟨C c * P, ?_, fun u ↦ by simp [ev4, heqP]⟩
  refine (MvPolynomial.totalDegree_mul _ _).trans ?_
  rw [MvPolynomial.totalDegree_C, zero_add]
  exact hP

lemma isPoly2Deg_finset_sum {ι : Type*} (S : Finset ι) (d : ℕ) (f : ι → ℂ × ℂ → ℂ)
    (hf : ∀ i ∈ S, IsPoly2Deg d (f i)) :
    IsPoly2Deg d (fun u ↦ ∑ i ∈ S, f i u) := by
  classical
  induction S using Finset.induction_on with
  | empty => simpa using isPoly2Deg_zero d
  | insert a S ha ih =>
    simp_rw [Finset.sum_insert ha]
    exact (hf a (Finset.mem_insert_self a S)).add
      (ih fun i hi ↦ hf i (Finset.mem_insert_of_mem hi))

private def scaleCPoly (c : ℝ) : CPoly →ₐ[ℂ] CPoly :=
  MvPolynomial.aeval ![C (c : ℂ) * X 0, C (c : ℂ) * X 1]

private lemma ev_scaleC (c : ℝ) (z : ℂ) (P : CPoly) :
    ev (scaleC c z) P = ev z (scaleCPoly c P) := by
  induction P using MvPolynomial.induction_on with
  | C a => simp [scaleCPoly, ev]
  | add P Q hP hQ => simp only [map_add, ev] at *; rw [hP, hQ]
  | mul_X P k hP =>
    simp only [map_mul, ev] at *; rw [hP]
    fin_cases k <;> simp [scaleCPoly, zv, scaleC, Complex.conj_ofReal]

private lemma totalDegree_aeval_le {σ τ : Type*} (ψ : σ → MvPolynomial τ ℂ)
    (hψ : ∀ i, (ψ i).totalDegree ≤ 1) (P : MvPolynomial σ ℂ) :
    (MvPolynomial.aeval ψ P).totalDegree ≤ P.totalDegree := by
  classical
  conv_lhs => rw [P.as_sum]
  rw [map_sum]
  refine (MvPolynomial.totalDegree_finsetSum _ _).trans (Finset.sup_le fun s hs ↦ ?_)
  rw [MvPolynomial.aeval_monomial, algebraMap_eq]
  refine (MvPolynomial.totalDegree_mul _ _).trans ?_
  rw [MvPolynomial.totalDegree_C, zero_add]
  have hprod : (s.prod fun i e ↦ ψ i ^ e).totalDegree ≤ s.sum fun i e ↦ e := by
    rw [Finsupp.prod]
    refine (MvPolynomial.totalDegree_finsetProd _ _).trans ?_
    rw [Finsupp.sum]
    refine Finset.sum_le_sum fun i _ ↦ ?_
    refine (MvPolynomial.totalDegree_pow _ _).trans ?_
    exact le_trans (Nat.mul_le_mul_left _ (hψ i)) (by simp)
  exact hprod.trans (MvPolynomial.le_totalDegree hs)

private lemma totalDegree_CX_le {τ : Type*} (c : ℂ) (k : τ) :
    (C c * X k : MvPolynomial τ ℂ).totalDegree ≤ 1 := by
  refine (MvPolynomial.totalDegree_mul _ _).trans ?_
  rw [MvPolynomial.totalDegree_C, zero_add]
  exact totalDegree_X_le_one k

lemma isPoly2Deg_hfunAlpha_fst (α : ℝ) (i : ℕ × ℕ) :
    IsPoly2Deg (i.1 + i.2) (fun u ↦ hfunAlpha α i u.1) := by
  have hsc : ∀ k : Fin 2, (![C (√α : ℂ) * X 0, C (√α : ℂ) * X 1] k : CPoly).totalDegree ≤ 1 := by
    intro k; fin_cases k <;> exact totalDegree_CX_le _ _
  have hX : ∀ k : Fin 2, (![X 0, X 1] k : P4).totalDegree ≤ 1 := by
    intro k; fin_cases k <;> exact totalDegree_X_le_one _
  let P1 : CPoly := C (nrm i.1 i.2 : ℂ) * scaleCPoly √α (H i.1 i.2)
  refine ⟨sX P1, ?_, fun u ↦ ?_⟩
  · refine (totalDegree_aeval_le _ hX P1).trans ?_
    refine (MvPolynomial.totalDegree_mul _ _).trans ?_
    rw [MvPolynomial.totalDegree_C, zero_add]
    exact (totalDegree_aeval_le _ hsc _).trans (totalDegree_H_le i.1 i.2)
  · rw [ev4_sX]
    dsimp only [hfunAlpha, hfun]
    rw [ev_scaleC]
    simp [P1, ev]

lemma isPoly2Deg_hfunAlpha2 (α₁ α₂ : ℝ) (i : Idx2) :
    IsPoly2Deg (i.1.1 + i.1.2 + i.2.1 + i.2.2) (hfunAlpha2 α₁ α₂ i) := by
  have hsc1 : ∀ k : Fin 2, (![C (√α₁ : ℂ) * X 0, C (√α₁ : ℂ) * X 1] k : CPoly).totalDegree ≤ 1 := by
    intro k; fin_cases k <;> exact totalDegree_CX_le _ _
  have hsc2 : ∀ k : Fin 2, (![C (√α₂ : ℂ) * X 0, C (√α₂ : ℂ) * X 1] k : CPoly).totalDegree ≤ 1 := by
    intro k; fin_cases k <;> exact totalDegree_CX_le _ _
  let sZ4 : CPoly →ₐ[ℂ] P4 := MvPolynomial.aeval ![X 2, X 3]
  have hX : ∀ k : Fin 2, (![X 0, X 1] k : P4).totalDegree ≤ 1 := by
    intro k; fin_cases k <;> exact totalDegree_X_le_one _
  have hZ : ∀ k : Fin 2, (![X 2, X 3] k : P4).totalDegree ≤ 1 := by
    intro k; fin_cases k <;> exact totalDegree_X_le_one _
  let P1 : CPoly := C (nrm i.1.1 i.1.2 : ℂ) * scaleCPoly √α₁ (H i.1.1 i.1.2)
  let P2 : CPoly := C (nrm i.2.1 i.2.2 : ℂ) * scaleCPoly √α₂ (H i.2.1 i.2.2)
  refine ⟨sX P1 * sZ4 P2, ?_, fun u ↦ ?_⟩
  · refine (MvPolynomial.totalDegree_mul _ _).trans ?_
    have hd1 : (sX P1).totalDegree ≤ i.1.1 + i.1.2 := by
      refine (totalDegree_aeval_le _ hX P1).trans ((MvPolynomial.totalDegree_mul _ _).trans ?_)
      rw [MvPolynomial.totalDegree_C, zero_add]
      exact (totalDegree_aeval_le _ hsc1 _).trans (totalDegree_H_le _ _)
    have hd2 : (sZ4 P2).totalDegree ≤ i.2.1 + i.2.2 := by
      refine (totalDegree_aeval_le _ hZ P2).trans ((MvPolynomial.totalDegree_mul _ _).trans ?_)
      rw [MvPolynomial.totalDegree_C, zero_add]
      exact (totalDegree_aeval_le _ hsc2 _).trans (totalDegree_H_le _ _)
    omega
  · have hevZ : ∀ Q : CPoly, ev4 u (sZ4 Q) = ev u.2 Q := fun Q ↦ by
      induction Q using MvPolynomial.induction_on with
      | C _ => simp [ev4, ev, sZ4]
      | add _ _ h1 h2 => simp only [map_add, ev4, ev] at *; rw [h1, h2]
      | mul_X _ k hk =>
        simp only [map_mul, ev4, ev] at *; rw [hk]; fin_cases k <;> simp [sZ4, wv, zv]
    change hfunAlpha2 α₁ α₂ i u = eval (wv u) (sX P1 * sZ4 P2)
    rw [map_mul, ← ev4, ← ev4, ev4_sX, hevZ]
    dsimp only [hfunAlpha2, hfunAlpha, hfun]
    rw [ev_scaleC, ev_scaleC]
    simp [P1, P2, ev]

private lemma continuous_ev4 (P : P4) : Continuous fun u : ℂ × ℂ ↦ ev4 u P := by
  induction P using MvPolynomial.induction_on with
  | C a => simpa [ev4] using continuous_const
  | add P₁ P₂ h1 h2 =>
    have : (fun u ↦ ev4 u (P₁ + P₂)) = fun u ↦ ev4 u P₁ + ev4 u P₂ := by
      funext u; simp [ev4]
    rw [this]; exact h1.add h2
  | mul_X P₁ k hk =>
    have : (fun u ↦ ev4 u (P₁ * X k)) = fun u ↦ ev4 u P₁ * wv u k := by
      funext u; simp [ev4]
    rw [this]
    refine hk.mul ?_
    fin_cases k <;> simp [wv] <;> fun_prop

private def permConj4 : Equiv.Perm (Fin 4) :=
  Equiv.swap (0 : Fin 4) 1 * Equiv.swap (2 : Fin 4) 3

private def conjP4 : P4 →+* P4 :=
  (MvPolynomial.map (starRingEnd ℂ)).comp (rename permConj4).toRingHom

private lemma ev4_conjP4 (Q : P4) (u : ℂ × ℂ) : ev4 u (conjP4 Q) = conj (ev4 u Q) := by
  have hp0 : permConj4 0 = 1 := by decide
  have hp1 : permConj4 1 = 0 := by decide
  have hp2 : permConj4 2 = 3 := by decide
  have hp3 : permConj4 3 = 2 := by decide
  induction Q using MvPolynomial.induction_on with
  | C a => simp [conjP4, ev4]
  | add _ _ h1 h2 => simp only [map_add, ev4] at *; rw [h1, h2]
  | mul_X _ k hk =>
    simp only [map_mul, ev4] at *; rw [hk]
    fin_cases k <;> simp [conjP4, hp0, hp1, hp2, hp3, wv]

lemma IsPoly2Deg.memLp {d : ℕ} {A : ℂ × ℂ → ℂ} (hA : IsPoly2Deg d A) :
    MemLp A 2 mu2 := by
  obtain ⟨P, -, heq⟩ := hA
  have hint_sq : Integrable (fun u : ℂ × ℂ ↦ ‖ev4 u P‖ ^ 2) mu2 := by
    refine (integrable_ev4 (conjP4 P * P)).norm.congr (Filter.Eventually.of_forall fun u ↦ ?_)
    change ‖eval (wv u) (conjP4 P * P)‖ = ‖ev4 u P‖ ^ 2
    rw [map_mul, ← ev4, ← ev4, ev4_conjP4, norm_mul, Complex.norm_conj, sq]
  have hmem : MemLp (fun u ↦ ev4 u P) 2 mu2 :=
    (memLp_two_iff_integrable_sq_norm (continuous_ev4 P).aestronglyMeasurable).2 hint_sq
  exact hmem.ae_eq (Filter.Eventually.of_forall fun u ↦ (heq u).symm)

private lemma eval_aeval_eq {σ τ : Type*} (v : τ → ℂ) (ψ : σ → MvPolynomial τ ℂ)
    (R : MvPolynomial σ ℂ) :
    eval v (MvPolynomial.aeval ψ R) = eval (fun i ↦ eval v (ψ i)) R := by
  induction R using MvPolynomial.induction_on with
  | C a => simp
  | add R₁ R₂ h1 h2 => simp only [map_add, h1, h2]
  | mul_X R₁ k hk => simp only [map_mul, aeval_X, eval_X, hk]

private lemma equivFunOnFinite_symm_apply {α M : Type*} [Finite α] [Zero M]
    (f : α → M) (i : α) :
    (Finsupp.equivFunOnFinite.symm f) i = f i :=
  congrFun (Finsupp.equivFunOnFinite.apply_symm_apply f) i

/-- Rotated Ornstein–Uhlenbeck smoothing preserves `IsPoly2Deg d`. -/
lemma IsPoly2Deg.smoothMap (ct st se ce : ℝ) {d : ℕ} {A : ℂ × ℂ → ℂ} (hA : IsPoly2Deg d A) :
    IsPoly2Deg d (Grothe.Upper.smoothMap ct st se ce A) := by
  obtain ⟨P, hP, heq⟩ := hA
  let ψ : Fin 4 → MvPolynomial (Fin 6) ℂ :=
    ![C (ct : ℂ) * X 0 + C (st : ℂ) * X 2,
      C (ct : ℂ) * X 1 + C (st : ℂ) * X 3,
      C (-((se * st : ℝ) : ℂ)) * X 0 + C ((se * ct : ℝ) : ℂ) * X 2 + C (ce : ℂ) * X 4,
      C (-((se * st : ℝ) : ℂ)) * X 1 + C ((se * ct : ℝ) : ℂ) * X 3 + C (ce : ℂ) * X 5]
  have hψ_deg : ∀ i : Fin 4, (ψ i).totalDegree ≤ 1 := by
    intro i
    fin_cases i
    · exact (MvPolynomial.totalDegree_add _ _).trans
        (max_le (totalDegree_CX_le _ _) (totalDegree_CX_le _ _))
    · exact (MvPolynomial.totalDegree_add _ _).trans
        (max_le (totalDegree_CX_le _ _) (totalDegree_CX_le _ _))
    · exact (MvPolynomial.totalDegree_add _ _).trans
        (max_le ((MvPolynomial.totalDegree_add _ _).trans
          (max_le (totalDegree_CX_le _ _) (totalDegree_CX_le _ _))) (totalDegree_CX_le _ _))
    · exact (MvPolynomial.totalDegree_add _ _).trans
        (max_le ((MvPolynomial.totalDegree_add _ _).trans
          (max_le (totalDegree_CX_le _ _) (totalDegree_CX_le _ _))) (totalDegree_CX_le _ _))
  let Q6 : MvPolynomial (Fin 6) ℂ := MvPolynomial.aeval ψ P
  have hQ6_deg : Q6.totalDegree ≤ d := (totalDegree_aeval_le ψ hψ_deg P).trans hP
  let trunc4 (m : Fin 6 →₀ ℕ) : Fin 4 →₀ ℕ :=
    Finsupp.equivFunOnFinite.symm ![m 0, m 1, m 2, m 3]
  let Q4 : P4 := ∑ m ∈ Q6.support,
    monomial (trunc4 m) (Q6.coeff m * mom (m 4) (m 5))
  refine ⟨Q4, ?_, fun x ↦ ?_⟩
  · refine (MvPolynomial.totalDegree_finsetSum _ _).trans (Finset.sup_le fun m hm ↦ ?_)
    refine (MvPolynomial.totalDegree_monomial_le _ _).trans ?_
    have hm_le := (MvPolynomial.le_totalDegree hm).trans hQ6_deg
    rw [Finsupp.sum_fintype _ _ (fun _ ↦ rfl), Fin.sum_univ_four]
    rw [Finsupp.sum_fintype _ _ (fun _ ↦ rfl), Fin.sum_univ_six] at hm_le
    simp only [trunc4, equivFunOnFinite_symm_apply, id_eq, Fin.isValue, Matrix.cons_val_zero,
      Matrix.cons_val_one, Matrix.cons_val] at hm_le ⊢
    omega
  · unfold Grothe.Upper.smoothMap
    simp_rw [heq]
    let w6 (x z : ℂ × ℂ) : Fin 6 → ℂ := ![x.1, conj x.1, x.2, conj x.2, z.2, conj z.2]
    have hev6 : ∀ z : ℂ × ℂ, ev4 (smoothEff ct st se ce x z) P = eval (w6 x z) Q6 := fun z ↦ by
      change eval (wv (smoothEff ct st se ce x z)) P = eval (w6 x z) (MvPolynomial.aeval ψ P)
      rw [eval_aeval_eq]
      have hfun_eq : wv (smoothEff ct st se ce x z) = fun i ↦ eval (w6 x z) (ψ i) := by
        funext i
        fin_cases i <;> simp [wv, smoothEff, ψ, w6, Complex.conj_ofReal]
      rw [hfun_eq]
    have hQ6_sum : ∀ z : ℂ × ℂ, eval (w6 x z) Q6 =
        ∑ m ∈ Q6.support, eval (w6 x z) (monomial m (Q6.coeff m)) := fun z ↦ by
      conv_lhs => rw [Q6.as_sum]
      exact map_sum (eval (w6 x z)) _ _
    simp_rw [hev6, hQ6_sum]
    have hint_m : ∀ m : Fin 6 →₀ ℕ,
        Integrable (fun z : ℂ × ℂ ↦
          eval (w6 x z) (monomial m (Q6.coeff m))) mu2 := fun m ↦ by
      have hm_eq : ∀ z : ℂ × ℂ, eval (w6 x z) (monomial m (Q6.coeff m)) =
          (Q6.coeff m *
            (x.1 ^ m 0 * conj x.1 ^ m 1 * x.2 ^ m 2 * conj x.2 ^ m 3)) *
            ((1 : ℂ) * (z.2 ^ m 4 * conj z.2 ^ m 5)) := fun z ↦ by
        rw [eval_monomial, Finsupp.prod_fintype _ _ (fun _ ↦ pow_zero _), Fin.prod_univ_six]
        simp only [w6, Fin.isValue, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val]
        ring
      simp_rw [hm_eq]
      exact ((integrable_const (1 : ℂ)).mul_prod (integrable_monomial (m 4) (m 5))).const_mul _
    rw [integral_finsetSum _ fun m _ ↦ hint_m m]
    simp only [Q4, ev4, map_sum]
    refine Finset.sum_congr rfl fun m _ ↦ ?_
    have hm_eq : ∀ z : ℂ × ℂ, eval (w6 x z) (monomial m (Q6.coeff m)) =
        (Q6.coeff m *
          (x.1 ^ m 0 * conj x.1 ^ m 1 * x.2 ^ m 2 * conj x.2 ^ m 3)) *
          ((1 : ℂ) * (z.2 ^ m 4 * conj z.2 ^ m 5)) := fun z ↦ by
      rw [eval_monomial, Finsupp.prod_fintype _ _ (fun _ ↦ pow_zero _), Fin.prod_univ_six]
      simp only [w6, Fin.isValue, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val]
      ring
    simp_rw [hm_eq]
    rw [integral_const_mul,
      integral_prod_mul (fun _ : ℂ ↦ (1 : ℂ)) (fun z2 : ℂ ↦ z2 ^ m 4 * conj z2 ^ m 5),
      integral_const, probReal_univ, one_smul, one_mul, integral_moment]
    rw [eval_monomial, Finsupp.prod_fintype _ _ (fun _ ↦ pow_zero _), Fin.prod_univ_four]
    simp only [trunc4, equivFunOnFinite_symm_apply, wv, mom,
      Fin.isValue, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val]
    ring

/-- Any `IsPoly2Deg d` map is orthogonal in `L²(mu2)` to `hvec2 i` whenever
`d < i.1.1 + i.1.2 + i.2.1 + i.2.2`. -/
theorem IsPoly2Deg.inner_hvec2_eq_zero {d : ℕ} {B : ℂ × ℂ → ℂ} (hB : IsPoly2Deg d B)
    (hBL : MemLp B 2 mu2) {i : Idx2} (hi : d < i.1.1 + i.1.2 + i.2.1 + i.2.2) :
    ⟪hvec2 i, hBL.toLp B⟫_ℂ = 0 := by
  obtain ⟨P, hP, heq⟩ := hB
  rw [inner_hvec2_left]
  have hint_eq : ∫ u, conj (H2 i u) * (hBL.toLp B) u ∂mu2 =
      ∫ u, conj (H2 i u) * ev4 u P ∂mu2 := by
    refine integral_congr_ae ?_
    filter_upwards [hBL.coeFn_toLp] with u hu
    rw [hu, heq u]
  rw [hint_eq]
  have hPsum : ∀ u : ℂ × ℂ, ev4 u P =
      ∑ s ∈ P.support, eval (wv u) (monomial s (P.coeff s)) := fun u ↦ by
    unfold ev4
    conv_lhs => rw [P.as_sum]
    exact map_sum (eval (wv u)) _ _
  simp_rw [hPsum, Finset.mul_sum]
  have hint_s : ∀ s : Fin 4 →₀ ℕ,
      Integrable (fun u : ℂ × ℂ ↦
        conj (H2 i u) * eval (wv u) (monomial s (P.coeff s))) mu2 := by
    intro s
    have hm : IsPoly2Deg (s 0 + s 1 + s 2 + s 3)
        (fun u ↦ eval (wv u) (monomial s (P.coeff s))) := by
      refine ⟨monomial s (P.coeff s), ?_, fun _ ↦ rfl⟩
      refine (MvPolynomial.totalDegree_monomial_le _ _).trans ?_
      rw [Finsupp.sum_fintype _ _ (fun _ ↦ rfl), Fin.sum_univ_four]
      exact le_rfl
    exact (memLp_H2 i).star.integrable_mul hm.memLp
  rw [integral_finsetSum _ fun s _ ↦ hint_s s]
  suffices h0 : ∑ s ∈ P.support,
      ∫ u, conj (H2 i u) * eval (wv u) (monomial s (P.coeff s)) ∂mu2 = 0
    by rw [h0, mul_zero]
  refine Finset.sum_eq_zero fun s hs ↦ ?_
  have hs_deg : s 0 + s 1 + s 2 + s 3 ≤ d := by
    have h1 := (MvPolynomial.le_totalDegree hs).trans hP
    rwa [Finsupp.sum_fintype _ _ (fun _ ↦ rfl), Fin.sum_univ_four] at h1
  let s1 : Fin 2 →₀ ℕ := Finsupp.equivFunOnFinite.symm ![s 0, s 1]
  let s2 : Fin 2 →₀ ℕ := Finsupp.equivFunOnFinite.symm ![s 2, s 3]
  have hfac : ∀ u : ℂ × ℂ, conj (H2 i u) * eval (wv u) (monomial s (P.coeff s)) =
      P.coeff s * ((conj (ev u.1 (H i.1.1 i.1.2)) * ev u.1 (monomial s1 1)) *
        (conj (ev u.2 (H i.2.1 i.2.2)) * ev u.2 (monomial s2 1))) := fun u ↦ by
    change conj (H2 i u) * ev4 u (monomial s (P.coeff s)) = _
    rw [ev4_monomial, ev_monomial, ev_monomial]
    simp only [H2, map_mul, s1, s2, equivFunOnFinite_symm_apply,
      Fin.isValue, Matrix.cons_val_zero, Matrix.cons_val_one]
    ring
  simp_rw [hfac]
  rw [integral_const_mul,
    integral_prod_mul (fun z1 ↦ conj (ev z1 (H i.1.1 i.1.2)) * ev z1 (monomial s1 1))
      (fun z2 ↦ conj (ev z2 (H i.2.1 i.2.2)) * ev z2 (monomial s2 1)),
    ← ip_eq_integral, ← ip_eq_integral]
  have hsplit : s 0 + s 1 < i.1.1 + i.1.2 ∨ s 2 + s 3 < i.2.1 + i.2.2 := by omega
  rcases hsplit with h1 | h2
  · have hz : ip (H i.1.1 i.1.2) (monomial s1 1) = 0 := by
      apply ip_H_monomial_eq_zero_of_lt
      simpa [s1] using h1
    simp [hz]
  · have hz : ip (H i.2.1 i.2.2) (monomial s2 1) = 0 := by
      apply ip_H_monomial_eq_zero_of_lt
      simpa [s2] using h2
    simp [hz]

/-! ### 2. Weighted 1D phase projection `phaseProj1` and residual energy `phaseRes1` -/

/-- Closed-form binomial identity `phaseR k = choose(2k, k)² / (16^k * (k + 1))`. -/
theorem phaseR_eq_choose (k : ℕ) :
    (phaseR k : ℝ) = ((Nat.choose (2 * k) k : ℝ) ^ 2) / (16 ^ k * ((k : ℝ) + 1)) := by
  induction k with
  | zero => simp [phaseR]
  | succ k ih =>
    have hcb := Nat.succ_mul_centralBinom_succ k
    simp only [Nat.centralBinom] at hcb
    have hchooseR : ((k : ℝ) + 1) * (Nat.choose (2 * (k + 1)) (k + 1) : ℝ) =
        2 * (2 * (k : ℝ) + 1) * (Nat.choose (2 * k) k : ℝ) := by
      exact_mod_cast hcb
    have hk1 : (k : ℝ) + 1 ≠ 0 := by positivity
    have hk2 : (k : ℝ) + 2 ≠ 0 := by positivity
    have h16 : (16 : ℝ) ^ k ≠ 0 := by positivity
    rw [phaseR]
    push_cast
    rw [ih]
    have hch_div : (Nat.choose (2 * (k + 1)) (k + 1) : ℝ) =
        2 * (2 * (k : ℝ) + 1) * (Nat.choose (2 * k) k : ℝ) / ((k : ℝ) + 1) := by
      rw [eq_div_iff hk1, mul_comm]; exact hchooseR
    rw [hch_div, pow_succ]
    field_simp [hk1, hk2, h16]
    ring

lemma ph_scaleC_pos {c : ℝ} (hc : 0 < c) (z : ℂ) : ph (scaleC c z) = ph z := by
  unfold ph scaleC
  rcases eq_or_ne z 0 with rfl | hz
  · simp
  · rw [norm_mul, Complex.norm_of_nonneg hc.le, Complex.ofReal_mul]
    have hcC : (c : ℂ) ≠ 0 := by exact_mod_cast hc.ne'
    exact mul_div_mul_left z ((‖z‖ : ℝ) : ℂ) hcC

lemma integral_norm_ph_sq_gaussC : ∫ z, ‖ph z‖ ^ 2 ∂gaussC = 1 := by
  have hae : ∀ᵐ z ∂gaussC, ‖ph z‖ ^ 2 = 1 := by
    have h0 : gaussC {0} = 0 := by
      rw [gaussC_eq_map_gauss2, Measure.map_apply measurable_toC' (measurableSet_singleton 0)]
      have hpre : toC' ⁻¹' {(0 : ℂ)} = {(0, 0)} := by
        ext ⟨x, y⟩
        simp only [Set.mem_preimage, Set.mem_singleton_iff, toC', div_eq_zero_iff,
          Complex.ofReal_eq_zero, Prod.mk.injEq]
        have hs2 : √2 ≠ 0 := by positivity
        simp only [hs2, or_false]
        constructor
        · intro h
          have hre := congrArg Complex.re h
          have him := congrArg Complex.im h
          simp at hre him
          exact ⟨hre, him⟩
        · rintro ⟨rfl, rfl⟩; simp
      rw [hpre, gauss2, Measure.prod_apply (measurableSet_singleton _)]
      have hsing : ∀ x : ℝ, (gaussianReal 0 1) {x} = 0 := fun x ↦ by
        rw [gaussianReal_of_var_ne_zero 0 one_ne_zero]
        simp
      have hfn : (fun x : ℝ ↦ (gaussianReal 0 1) (Prod.mk x ⁻¹' {(0, 0)})) = fun _ ↦ 0 := by
        funext x
        by_cases hx : x = 0
        · subst hx
          have : Prod.mk (0 : ℝ) ⁻¹' {((0 : ℝ), (0 : ℝ))} = {0} := by ext y; simp
          rw [this, hsing]
        · have : Prod.mk x ⁻¹' {((0 : ℝ), (0 : ℝ))} = ∅ := by ext y; simp [hx]
          simp [this]
      simp [hfn]
    filter_upwards [compl_mem_ae_iff.2 h0] with z hz
    simp only [Set.mem_compl_iff, Set.mem_singleton_iff] at hz
    unfold ph
    rw [norm_div, Complex.norm_real, Real.norm_of_nonneg (norm_nonneg _),
      div_self (norm_ne_zero_iff.2 hz), one_pow]
  rw [integral_congr_ae hae, integral_const, probReal_univ, smul_eq_mul, mul_one]

lemma integral_norm_ph_sq_muAlpha {α : ℝ} (hα : 0 < α) :
    ∫ z, ‖ph z‖ ^ 2 ∂(muAlpha α) = 1 := by
  let e := scaleC_MeasurableEquiv hα
  have h1 := integral_map_equiv e (fun w ↦ ‖ph w‖ ^ 2) (μ := muAlpha α)
  rw [map_scaleC_MeasurableEquiv hα, integral_norm_ph_sq_gaussC] at h1
  refine Eq.trans ?_ h1.symm
  refine integral_congr_ae (Filter.Eventually.of_forall fun z ↦ ?_)
  dsimp only [e, scaleC_MeasurableEquiv, MeasurableEquiv.coe_mk, Equiv.coe_fn_mk]
  rw [ph_scaleC_pos (Real.sqrt_pos.2 hα)]

/-- Standard-Gaussian inner product `∫ w, conj (hfun (k + 1, k) w) * ph w ∂gaussC`. -/
def phaseInner1 (k : ℕ) : ℂ :=
  ∫ w, conj (hfun (k + 1, k) w) * ph w ∂gaussC

lemma norm_phaseInner1_sq (k : ℕ) :
    ‖phaseInner1 k‖ ^ 2 =
      (π / 4) * (((Nat.choose (2 * k) k : ℝ) ^ 2) / (16 ^ k * ((k : ℝ) + 1))) := by
  have heq : phaseInner1 k = ⟪hvec (k + 1, k), phaseLp⟫_ℂ := by
    rw [hvec, phaseLp, inner_toLp]; rfl
  rw [heq, phase_energy k, phaseCoeff, phaseR_eq_choose]

lemma integral_hfunAlpha_ph {α : ℝ} (hα : 0 < α) (k : ℕ) :
    ∫ z, conj (hfunAlpha α (k + 1, k) z) * ph z ∂(muAlpha α) = phaseInner1 k := by
  let e := scaleC_MeasurableEquiv hα
  have h1 := integral_map_equiv e (fun w ↦ conj (hfun (k + 1, k) w) * ph w) (μ := muAlpha α)
  rw [map_scaleC_MeasurableEquiv hα] at h1
  refine Eq.trans ?_ h1.symm
  refine integral_congr_ae (Filter.Eventually.of_forall fun z ↦ ?_)
  dsimp only [e, scaleC_MeasurableEquiv, MeasurableEquiv.coe_mk, Equiv.coe_fn_mk, hfunAlpha]
  rw [ph_scaleC_pos (Real.sqrt_pos.2 hα)]

lemma integral_hfunAlpha_ph_of_ne {α : ℝ} (hα : 0 < α) {i : ℕ × ℕ} (hi : i.1 ≠ i.2 + 1) :
    ∫ z, conj (hfunAlpha α i z) * ph z ∂(muAlpha α) = 0 := by
  obtain ⟨c, hc1, hcne⟩ := exists_charge_witness hi
  have hcc : conj c * c = 1 := by
    rw [← Complex.normSq_eq_conj_mul_self, Complex.normSq_eq_norm_sq, hc1]; simp
  have hph_c : ∀ z, ph (c * z) = c * ph z := fun z ↦ by
    simp only [ph, norm_mul, hc1, one_mul]; ring
  let e := scaleC_MeasurableEquiv hα
  have h1 := integral_map_equiv e (fun w ↦ conj (hfun i w) * ph w) (μ := muAlpha α)
  rw [map_scaleC_MeasurableEquiv hα] at h1
  have h2 : ∫ z, conj (hfunAlpha α i z) * ph z ∂(muAlpha α) =
      ∫ w, conj (hfun i w) * ph w ∂gaussC := by
    refine Eq.trans ?_ h1.symm
    refine integral_congr_ae (Filter.Eventually.of_forall fun z ↦ ?_)
    dsimp only [e, scaleC_MeasurableEquiv, MeasurableEquiv.coe_mk, Equiv.coe_fn_mk, hfunAlpha]
    rw [ph_scaleC_pos (Real.sqrt_pos.2 hα)]
  rw [h2]
  let erot : ℂ ≃ᵐ ℂ :=
    { toFun := fun w ↦ c * w
      invFun := fun w ↦ conj c * w
      left_inv := fun w ↦ by dsimp only; rw [← mul_assoc, hcc, one_mul]
      right_inv := fun w ↦ by dsimp only; rw [← mul_assoc, mul_comm c (conj c), hcc, one_mul]
      measurable_toFun := measurable_const.mul measurable_id
      measurable_invFun := measurable_const.mul measurable_id }
  have hrot := integral_map_equiv erot (fun w ↦ conj (hfun i w) * ph w) (μ := gaussC)
  have hmap_rot : gaussC.map erot = gaussC := map_rot_gaussC c hc1
  rw [hmap_rot] at hrot
  have hpt : ∀ w, conj (hfun i (c * w)) * ph (c * w) =
      (conj (c ^ i.1 * conj c ^ i.2) * c) * (conj (hfun i w) * ph w) := fun w ↦ by
    simp only [hfun, ev_mul_H hcc, hph_c, map_mul, Complex.conj_ofReal]; ring
  change (∫ w, conj (hfun i w) * ph w ∂gaussC) =
    ∫ w, conj (hfun i (c * w)) * ph (c * w) ∂gaussC at hrot
  simp_rw [hpt, integral_const_mul] at hrot
  have hz : (conj (c ^ i.1 * conj c ^ i.2) * c - 1) *
      ∫ w, conj (hfun i w) * ph w ∂gaussC = 0 := by
    rw [sub_mul, ← hrot, one_mul, sub_self]
  exact (mul_eq_zero.1 hz).resolve_left (sub_ne_zero.2 hcne)

/-- Degree-`(2N - 1)` orthogonal projection of `ph` in `L²(muAlpha α)`. -/
def phaseProj1 (α : ℝ) (N : ℕ) (z : ℂ) : ℂ :=
  ∑ k ∈ range N, phaseInner1 k * hfunAlpha α (k + 1, k) z

/-- Phase projection residual `U_{2N-1} = ph - phaseProj1 α N`. -/
def phaseRes1 (α : ℝ) (N : ℕ) (z : ℂ) : ℂ :=
  ph z - phaseProj1 α N z

@[fun_prop]
lemma measurable_phaseProj1 (α : ℝ) (N : ℕ) : Measurable (phaseProj1 α N) := by
  unfold phaseProj1
  exact Finset.measurable_sum _ fun k _ ↦ measurable_const.mul (measurable_hfunAlpha α _)

@[fun_prop]
lemma measurable_phaseRes1 (α : ℝ) (N : ℕ) : Measurable (phaseRes1 α N) :=
  measurable_ph.sub (measurable_phaseProj1 α N)

lemma memLp_phaseProj1 {α : ℝ} (hα : 0 < α) (N : ℕ) :
    MemLp (phaseProj1 α N) 2 (muAlpha α) := by
  unfold phaseProj1
  exact memLp_sum_finset (range N) _ fun k _ ↦ (memLp_hfunAlpha hα (k + 1, k)).const_mul _

lemma isProbabilityMeasure_muAlpha {α : ℝ} (hα : 0 < α) :
    IsProbabilityMeasure (muAlpha α) := by
  have hmp := measurePreserving_scaleC hα
  refine ⟨?_⟩
  have hu : (muAlpha α) Set.univ = ((muAlpha α).map (scaleC √α)) Set.univ := by
    rw [Measure.map_apply (measurable_scaleC √α) MeasurableSet.univ, Set.preimage_univ]
  rw [hu, hmp.map_eq, measure_univ]

lemma memLp_ph_muAlpha {α : ℝ} (hα : 0 < α) : MemLp ph 2 (muAlpha α) := by
  have := isProbabilityMeasure_muAlpha hα
  exact MemLp.of_bound measurable_ph.aestronglyMeasurable 1 (Filter.Eventually.of_forall norm_ph_le)

lemma memLp_phaseRes1 {α : ℝ} (hα : 0 < α) (N : ℕ) :
    MemLp (phaseRes1 α N) 2 (muAlpha α) :=
  (memLp_ph_muAlpha hα).sub (memLp_phaseProj1 hα N)

lemma phaseProj1_rot (α : ℝ) (N : ℕ) {c : ℂ} (hc : ‖c‖ = 1) (z : ℂ) :
    phaseProj1 α N (c * z) = c * phaseProj1 α N z := by
  have hcc : c * conj c = 1 := by
    rw [mul_comm, ← Complex.normSq_eq_conj_mul_self, Complex.normSq_eq_norm_sq, hc]; simp
  unfold phaseProj1
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun k _ ↦ ?_
  rw [hfunAlpha_rot α (k + 1, k) hc z, pow_succ',
    show c * c ^ k * conj c ^ k = c * (c * conj c) ^ k by rw [mul_pow]; ring, hcc, one_pow, mul_one]
  ring

lemma phaseRes1_rot (α : ℝ) (N : ℕ) {c : ℂ} (hc : ‖c‖ = 1) (z : ℂ) :
    phaseRes1 α N (c * z) = c * phaseRes1 α N z := by
  have hph : ph (c * z) = c * ph z := by simp only [ph, norm_mul, hc, one_mul]; ring
  simp only [phaseRes1, hph, phaseProj1_rot α N hc, mul_sub]

private def orthLinComb {Ω ι : Type*} (S : Finset ι) (c : ι → ℂ) (e : ι → Ω → ℂ) (x : Ω) : ℂ :=
  ∑ i ∈ S, c i * e i x

private lemma integral_norm_orthLinComb_sq {Ω ι : Type*} [MeasurableSpace Ω] [DecidableEq ι]
    {μ : Measure Ω} (S : Finset ι) (c : ι → ℂ) (e : ι → Ω → ℂ)
    (he : ∀ i ∈ S, MemLp (e i) 2 μ)
    (horth : ∀ i ∈ S, ∀ j ∈ S, ∫ x, conj (e i x) * e j x ∂μ = if i = j then 1 else 0) :
    ∫ x, ‖orthLinComb S c e x‖ ^ 2 ∂μ = ∑ i ∈ S, ‖c i‖ ^ 2 := by
  have hpt : ∀ x, (‖orthLinComb S c e x‖ ^ 2 : ℝ) =
      (∑ i ∈ S, ∑ j ∈ S, (conj (c i) * c j) * (conj (e i x) * e j x)).re := fun x ↦ by
    have h1 : ((‖orthLinComb S c e x‖ ^ 2 : ℝ) : ℂ) =
        conj (orthLinComb S c e x) * orthLinComb S c e x := by
      rw [mul_comm, Complex.mul_conj, Complex.normSq_eq_norm_sq]
    have h2 := congrArg Complex.re h1
    rw [Complex.ofReal_re] at h2
    rw [h2]
    congr 1
    simp only [orthLinComb, map_sum, Finset.sum_mul]
    refine Finset.sum_congr rfl fun i _ ↦ ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun j _ ↦ ?_
    rw [map_mul]; ring
  simp_rw [hpt]
  have hint_ij : ∀ i ∈ S, ∀ j ∈ S,
      Integrable (fun x ↦ (conj (c i) * c j) * (conj (e i x) * e j x)) μ :=
    fun i hi j hj ↦ ((he i hi).star.integrable_mul (he j hj)).const_mul _
  have hsum_int : Integrable
      (fun x ↦ ∑ i ∈ S, ∑ j ∈ S, (conj (c i) * c j) * (conj (e i x) * e j x)) μ :=
    integrable_finsetSum S fun i hi ↦ integrable_finsetSum S fun j hj ↦ hint_ij i hi j hj
  have hre := integral_re hsum_int
  simp only [RCLike.re_to_complex] at hre
  rw [hre]
  have hinner_sum :
      (∫ x, ∑ i ∈ S, ∑ j ∈ S, (conj (c i) * c j) * (conj (e i x) * e j x) ∂μ) =
        ∑ i ∈ S, ((‖c i‖ ^ 2 : ℝ) : ℂ) := by
    rw [integral_finsetSum S fun i hi ↦ integrable_finsetSum S fun j hj ↦ hint_ij i hi j hj]
    refine Finset.sum_congr rfl fun i hi ↦ ?_
    rw [integral_finsetSum S fun j hj ↦ hint_ij i hi j hj]
    have hrow : ∑ j ∈ S, ∫ x, (conj (c i) * c j) * (conj (e i x) * e j x) ∂μ =
        ∑ j ∈ S, if i = j then conj (c i) * c i else 0 := by
      refine Finset.sum_congr rfl fun j hj ↦ ?_
      rw [integral_const_mul, horth i hi j hj]
      split_ifs with hij
      · subst hij; ring
      · ring
    rw [hrow, Finset.sum_ite_eq S i (fun _ ↦ conj (c i) * c i), ite_eq_left hi,
      mul_comm, Complex.mul_conj, Complex.normSq_eq_norm_sq]
  rw [hinner_sum, ← Complex.ofReal_sum, Complex.ofReal_re]

/-- General orthonormal-projection squared-norm identity on any measure space. -/
lemma integral_norm_orthProj_sq {Ω ι : Type*} [MeasurableSpace Ω] [DecidableEq ι]
    {μ : Measure Ω} {S : Finset ι} {e : ι → Ω → ℂ} {f : Ω → ℂ}
    (hf : MemLp f 2 μ) (he : ∀ i ∈ S, MemLp (e i) 2 μ)
    (horth : ∀ i ∈ S, ∀ j ∈ S, ∫ x, conj (e i x) * e j x ∂μ = if i = j then 1 else 0) :
    (∫ x, ‖∑ i ∈ S, (∫ y, conj (e i y) * f y ∂μ) * e i x‖ ^ 2 ∂μ =
      ∑ i ∈ S, ‖∫ y, conj (e i y) * f y ∂μ‖ ^ 2) ∧
    (∫ x, ‖f x - ∑ i ∈ S, (∫ y, conj (e i y) * f y ∂μ) * e i x‖ ^ 2 ∂μ =
      (∫ x, ‖f x‖ ^ 2 ∂μ) - ∑ i ∈ S, ‖∫ y, conj (e i y) * f y ∂μ‖ ^ 2) := by
  let c : ι → ℂ := fun i ↦ ∫ y, conj (e i y) * f y ∂μ
  have hP_sq : ∫ x, ‖orthLinComb S c e x‖ ^ 2 ∂μ = ∑ i ∈ S, ‖c i‖ ^ 2 :=
    integral_norm_orthLinComb_sq S c e he horth
  have hPL : MemLp (orthLinComb S c e) 2 μ :=
    memLp_sum_finset S _ fun i hi ↦ (he i hi).const_mul (c i)
  refine ⟨hP_sq, ?_⟩
  change ∫ x, ‖f x - orthLinComb S c e x‖ ^ 2 ∂μ = (∫ x, ‖f x‖ ^ 2 ∂μ) - ∑ i ∈ S, ‖c i‖ ^ 2
  have hcross : ∫ x, (conj (orthLinComb S c e x) * f x).re ∂μ = ∑ i ∈ S, ‖c i‖ ^ 2 := by
    have hpt : ∀ x, conj (orthLinComb S c e x) * f x =
        ∑ i ∈ S, conj (c i) * (conj (e i x) * f x) := fun x ↦ by
      simp only [orthLinComb, map_sum, map_mul, Finset.sum_mul, mul_assoc]
    have hint_i : ∀ i ∈ S, Integrable (fun x ↦ conj (c i) * (conj (e i x) * f x)) μ :=
      fun i hi ↦ ((he i hi).star.integrable_mul hf).const_mul _
    have hmul_int : Integrable (fun x ↦ conj (orthLinComb S c e x) * f x) μ :=
      hPL.star.integrable_mul hf
    have hre_eq := integral_re hmul_int
    simp only [RCLike.re_to_complex] at hre_eq
    rw [hre_eq]
    simp_rw [hpt]
    rw [integral_finsetSum S hint_i]
    have hval : ∑ i ∈ S, ∫ x, conj (c i) * (conj (e i x) * f x) ∂μ =
        ∑ i ∈ S, ((‖c i‖ ^ 2 : ℝ) : ℂ) := by
      refine Finset.sum_congr rfl fun i _ ↦ ?_
      rw [integral_const_mul]
      change conj (c i) * c i = _
      rw [mul_comm, Complex.mul_conj, Complex.normSq_eq_norm_sq]
    rw [hval, ← Complex.ofReal_sum, Complex.ofReal_re]
  have hsub_pt : ∀ x, ‖f x - orthLinComb S c e x‖ ^ 2 =
      (‖f x‖ ^ 2 + ‖orthLinComb S c e x‖ ^ 2) - 2 * (conj (orthLinComb S c e x) * f x).re :=
    fun x ↦ by
      rw [← Complex.normSq_eq_norm_sq, ← Complex.normSq_eq_norm_sq, ← Complex.normSq_eq_norm_sq]
      simp only [Complex.normSq_apply, Complex.sub_re, Complex.sub_im, Complex.mul_re,
        Complex.conj_re, Complex.conj_im]
      ring
  simp_rw [hsub_pt]
  have hf2 : Integrable (fun x ↦ ‖f x‖ ^ 2) μ := hf.integrable_norm_pow (by norm_num)
  have hP2 : Integrable (fun x ↦ ‖orthLinComb S c e x‖ ^ 2) μ :=
    hPL.integrable_norm_pow (by norm_num)
  have hadd_int : Integrable (fun x ↦ ‖f x‖ ^ 2 + ‖orthLinComb S c e x‖ ^ 2) μ := hf2.add hP2
  have hmul_int : Integrable (fun x ↦ conj (orthLinComb S c e x) * f x) μ :=
    hPL.star.integrable_mul hf
  have hcr_int : Integrable (fun x ↦ (conj (orthLinComb S c e x) * f x).re) μ := hmul_int.re
  have h2cr_int : Integrable (fun x ↦ 2 * (conj (orthLinComb S c e x) * f x).re) μ :=
    hcr_int.const_mul 2
  rw [integral_sub hadd_int h2cr_int, integral_add hf2 hP2, integral_const_mul, hP_sq, hcross]
  ring

/-- Exact `L²(muAlpha α)` energy of the phase projection `phaseProj1 α N` and residual
`phaseRes1 α N`, matching `two-bounds §4` and `projection §2`. -/
theorem integral_norm_phaseRes1_sq {α : ℝ} (hα : 0 < α) (N : ℕ) :
    (∫ z, ‖phaseProj1 α N z‖ ^ 2 ∂(muAlpha α) =
      (π / 4) * ∑ k ∈ range N, ((Nat.choose (2 * k) k : ℝ) ^ 2) / (16 ^ k * ((k : ℝ) + 1))) ∧
  (∫ z, ‖phaseRes1 α N z‖ ^ 2 ∂(muAlpha α) =
    1 - (π / 4) * ∑ k ∈ range N, ((Nat.choose (2 * k) k : ℝ) ^ 2) / (16 ^ k * ((k : ℝ) + 1))) := by
  let e : ℕ → ℂ → ℂ := fun k z ↦ hfunAlpha α (k + 1, k) z
  have horth : ∀ i ∈ range N, ∀ j ∈ range N,
      ∫ z, conj (e i z) * e j z ∂(muAlpha α) = if i = j then 1 else 0 := by
    intro i _ j _
    dsimp only [e]
    rw [integral_hfunAlpha_mul hα]
    by_cases h : i = j
    · simp [h]
    · have hne : (i + 1, i) ≠ (j + 1, j) := fun hp ↦ h (congrArg Prod.snd hp)
      simp [h, hne]
  have hcoeff : ∀ k, ∫ y, conj (e k y) * ph y ∂(muAlpha α) = phaseInner1 k :=
    fun k ↦ integral_hfunAlpha_ph hα k
  obtain ⟨hP, hR⟩ := integral_norm_orthProj_sq (S := range N) (e := e)
    (memLp_ph_muAlpha hα) (fun k _ ↦ memLp_hfunAlpha hα (k + 1, k)) horth
  simp_rw [hcoeff] at hP hR
  have hsum_eq : ∑ k ∈ range N, ‖phaseInner1 k‖ ^ 2 =
      (π / 4) * ∑ k ∈ range N, ((Nat.choose (2 * k) k : ℝ) ^ 2) / (16 ^ k * ((k : ℝ) + 1)) := by
    simp_rw [norm_phaseInner1_sq]
    rw [Finset.mul_sum]
  rw [integral_norm_ph_sq_muAlpha hα] at hR
  exact ⟨hP.trans hsum_eq, hR.trans (by rw [hsum_eq])⟩

lemma integral_norm_phaseProj1_sq_le_one {α : ℝ} (hα : 0 < α) (N : ℕ) :
    ∫ z, ‖phaseProj1 α N z‖ ^ 2 ∂(muAlpha α) ≤ 1 := by
  obtain ⟨hP, hR⟩ := integral_norm_phaseRes1_sq hα N
  have hnn : 0 ≤ ∫ z, ‖phaseRes1 α N z‖ ^ 2 ∂(muAlpha α) :=
    integral_nonneg fun _ ↦ sq_nonneg _
  linarith

lemma isPoly2Deg_phaseProj1_fst (α : ℝ) {N d : ℕ} (hd : 2 * N ≤ d + 1) :
    IsPoly2Deg d (fun u : ℂ × ℂ ↦ phaseProj1 α N u.1) := by
  unfold phaseProj1
  refine isPoly2Deg_finset_sum (range N) d _ fun k hk ↦ ?_
  have hk_lt : k < N := Finset.mem_range.1 hk
  exact (isPoly2Deg_hfunAlpha_fst α (k + 1, k)).const_mul (phaseInner1 k) |>.mono (by omega)

/-! ### 3. 2D weighted-Wick decomposition, conditional projection, and bin-matrix lower bounds -/

lemma isProbabilityMeasure_muAlpha2 {α₁ α₂ : ℝ} (hα₁ : 0 < α₁) (hα₂ : 0 < α₂) :
    IsProbabilityMeasure (muAlpha2 α₁ α₂) := by
  have := isProbabilityMeasure_muAlpha hα₁
  have := isProbabilityMeasure_muAlpha hα₂
  unfold muAlpha2
  infer_instance

/-- Two-coordinate Gaussian density comparison (`0 < α₁ ≤ 1`, `0 < α₂ ≤ 1`):
`∫ ‖F u‖² ∂mu2 ≤ (α₁⁻¹ * α₂⁻¹) * ∫ ‖F u‖² ∂(muAlpha2 α₁ α₂)`. -/
theorem integral_norm_sq_mu2_le {α₁ α₂ : ℝ} (hα₁0 : 0 < α₁) (hα₁1 : α₁ ≤ 1)
    (hα₂0 : 0 < α₂) (hα₂1 : α₂ ≤ 1) {F : ℂ × ℂ → ℂ} (hFm : Measurable F)
    (hFi : Integrable (fun u ↦ ‖F u‖ ^ 2) (muAlpha2 α₁ α₂)) :
    Integrable (fun u ↦ ‖F u‖ ^ 2) mu2 ∧
      ∫ u, ‖F u‖ ^ 2 ∂mu2 ≤ (α₁⁻¹ * α₂⁻¹) * ∫ u, ‖F u‖ ^ 2 ∂(muAlpha2 α₁ α₂) := by
  obtain ⟨hi1, hle1⟩ := integral_norm_sq_gaussC_prod_le hα₁0 hα₁1 hFm hFi
  let esw : (ℂ × ℂ) ≃ᵐ (ℂ × ℂ) := MeasurableEquiv.prodComm
  let Fsw : ℂ × ℂ → ℂ := fun v ↦ F (esw v)
  have hFsw_m : Measurable Fsw := hFm.comp esw.measurable
  have hmap1 : (muAlpha2 α₂ 1).map esw = gaussC.prod (muAlpha α₂) := by
    rw [muAlpha2, muAlpha_one]
    exact Measure.prod_swap
  have hi_sw1 : Integrable (fun v ↦ ‖Fsw v‖ ^ 2) (muAlpha2 α₂ 1) := by
    have h1 : Integrable (fun u ↦ ‖F u‖ ^ 2) ((muAlpha2 α₂ 1).map esw) := by rwa [hmap1]
    exact (integrable_map_equiv esw (fun u : ℂ × ℂ ↦ ‖F u‖ ^ 2)).1 h1
  obtain ⟨hi2, hle2⟩ := integral_norm_sq_gaussC_prod_le hα₂0 hα₂1 hFsw_m hi_sw1
  have hmu1 : muAlpha 1 = gaussC := muAlpha_one
  rw [hmu1] at hi2 hle2
  have hmap2 : mu2.map esw = gaussC.prod gaussC := Measure.prod_swap
  have hi_mu2 : Integrable (fun u ↦ ‖F u‖ ^ 2) mu2 := by
    have hi2' : Integrable ((fun u ↦ ‖F u‖ ^ 2) ∘ esw) mu2 := hi2
    have h2 := (integrable_map_equiv esw (fun u : ℂ × ℂ ↦ ‖F u‖ ^ 2)).2 hi2'
    rwa [hmap2] at h2
  refine ⟨hi_mu2, ?_⟩
  have heq_mu2 : ∫ u, ‖F u‖ ^ 2 ∂mu2 = ∫ v, ‖Fsw v‖ ^ 2 ∂(gaussC.prod gaussC) := by
    have h := integral_map_equiv esw (fun u : ℂ × ℂ ↦ ‖F u‖ ^ 2) (μ := mu2)
    rw [hmap2] at h
    exact h
  have heq_sw1 : ∫ v, ‖Fsw v‖ ^ 2 ∂(muAlpha2 α₂ 1) =
      ∫ u, ‖F u‖ ^ 2 ∂(gaussC.prod (muAlpha α₂)) := by
    have h := integral_map_equiv esw (fun u : ℂ × ℂ ↦ ‖F u‖ ^ 2) (μ := muAlpha2 α₂ 1)
    rw [hmap1] at h
    exact h.symm
  rw [heq_mu2]
  rw [heq_sw1] at hle2
  calc ∫ v, ‖Fsw v‖ ^ 2 ∂(gaussC.prod gaussC)
      ≤ α₂⁻¹ * ∫ u, ‖F u‖ ^ 2 ∂(gaussC.prod (muAlpha α₂)) := hle2
    _ ≤ α₂⁻¹ * (α₁⁻¹ * ∫ u, ‖F u‖ ^ 2 ∂(muAlpha2 α₁ α₂)) :=
        mul_le_mul_of_nonneg_left hle1 (inv_nonneg.2 hα₂0.le)
    _ = (α₁⁻¹ * α₂⁻¹) * ∫ u, ‖F u‖ ^ 2 ∂(muAlpha2 α₁ α₂) := by ring

/-- Non-phase residual upper bound `‖F - phase2‖_{α₁,α₂}² ≤ 2 - 2 Re ⟨phase2, F⟩_{α₁,α₂}` for
any disk-valued map `‖F u‖ ≤ 1`. -/
theorem integral_norm_sub_phase2_sq_le {α₁ α₂ : ℝ} (hα₁ : 0 < α₁) (hα₂ : 0 < α₂)
    {F : ℂ × ℂ → ℂ} (hFm : Measurable F) (hF1 : ∀ u, ‖F u‖ ≤ 1) :
    ∫ u, ‖F u - phase2 u‖ ^ 2 ∂(muAlpha2 α₁ α₂) ≤
      2 - 2 * (∫ u, conj (phase2 u) * F u ∂(muAlpha2 α₁ α₂)).re := by
  have := isProbabilityMeasure_muAlpha2 hα₁ hα₂
  have hFL : MemLp F 2 (muAlpha2 α₁ α₂) :=
    MemLp.of_bound hFm.aestronglyMeasurable 1 (Filter.Eventually.of_forall hF1)
  have hPL : MemLp phase2 2 (muAlpha2 α₁ α₂) :=
    MemLp.of_bound measurable_phase2.aestronglyMeasurable 1
      (Filter.Eventually.of_forall norm_phase2_le)
  have hsub_int : Integrable (fun u ↦ ‖F u - phase2 u‖ ^ 2) (muAlpha2 α₁ α₂) :=
    (hFL.sub hPL).integrable_norm_pow (by norm_num)
  have hmul_int : Integrable (fun u ↦ conj (phase2 u) * F u) (muAlpha2 α₁ α₂) :=
    hPL.star.integrable_mul hFL
  have hpt : ∀ u, ‖F u - phase2 u‖ ^ 2 ≤ 2 - 2 * (conj (phase2 u) * F u).re := fun u ↦ by
    have hf : ‖F u‖ ^ 2 ≤ 1 := by
      simpa using pow_le_pow_left₀ (norm_nonneg _) (hF1 u) 2
    have hp : ‖phase2 u‖ ^ 2 ≤ 1 := by
      simpa using pow_le_pow_left₀ (norm_nonneg _) (norm_phase2_le u) 2
    have hid : ‖F u - phase2 u‖ ^ 2 =
        ‖F u‖ ^ 2 + ‖phase2 u‖ ^ 2 - 2 * (conj (phase2 u) * F u).re := by
      rw [← Complex.normSq_eq_norm_sq, ← Complex.normSq_eq_norm_sq, ← Complex.normSq_eq_norm_sq]
      simp only [Complex.normSq_apply, Complex.sub_re, Complex.sub_im, Complex.mul_re,
        Complex.conj_re, Complex.conj_im]
      ring
    linarith
  have h2re_int : Integrable (fun u ↦ 2 * (conj (phase2 u) * F u).re) (muAlpha2 α₁ α₂) := by
    simpa only [RCLike.re_to_complex] using hmul_int.re.const_mul 2
  have hrhs_int : Integrable (fun u ↦ 2 - 2 * (conj (phase2 u) * F u).re) (muAlpha2 α₁ α₂) :=
    (integrable_const (2 : ℝ)).sub h2re_int
  refine (integral_mono hsub_int hrhs_int hpt).trans_eq ?_
  have hre := integral_re hmul_int
  simp only [RCLike.re_to_complex] at hre
  rw [integral_sub (integrable_const (2 : ℝ)) h2re_int,
    integral_const, probReal_univ, smul_eq_mul, one_mul, integral_const_mul, hre]

/-- Two-coordinate weighted-Wick inner product `⟨hfunAlpha2 α₁ α₂ i, F⟩_{α₁,α₂}`. -/
def coeffAlpha2 (α₁ α₂ : ℝ) (F : ℂ × ℂ → ℂ) (i : Idx2) : ℂ :=
  ∫ u, conj (hfunAlpha2 α₁ α₂ i u) * F u ∂(muAlpha2 α₁ α₂)

/-- First-coordinate phase projection lifted to `ℂ × ℂ`. -/
def phaseProj2 (α₁ : ℝ) (N : ℕ) (u : ℂ × ℂ) : ℂ :=
  phaseProj1 α₁ N u.1

/-- First-coordinate phase residual lifted to `ℂ × ℂ`. -/
def phaseU2 (α₁ : ℝ) (N : ℕ) (u : ℂ × ℂ) : ℂ :=
  phaseRes1 α₁ N u.1

/-- Finite 2D weighted-Wick projection onto index set `S_idx`. -/
def projL2 (α₁ α₂ : ℝ) (S_idx : Finset Idx2) (F : ℂ × ℂ → ℂ) (u : ℂ × ℂ) : ℂ :=
  ∑ i ∈ S_idx, coeffAlpha2 α₁ α₂ F i * hfunAlpha2 α₁ α₂ i u

/-- Non-phase projected 2D residual `E = (F - phase2) - L`. -/
def resE2 (α₁ α₂ : ℝ) (S_idx : Finset Idx2) (F : ℂ × ℂ → ℂ) (u : ℂ × ℂ) : ℂ :=
  (F u - phase2 u) - projL2 α₁ α₂ S_idx F u

/-- Combined low-degree polynomial part `S = P_d + L`. -/
def polyS2 (α₁ α₂ : ℝ) (N : ℕ) (S_idx : Finset Idx2) (F : ℂ × ℂ → ℂ) (u : ℂ × ℂ) : ℂ :=
  phaseProj2 α₁ N u + projL2 α₁ α₂ S_idx F u

lemma phase_split_decomp (α₁ α₂ : ℝ) (N : ℕ) (S_idx : Finset Idx2) (F : ℂ × ℂ → ℂ) (u : ℂ × ℂ) :
    F u = polyS2 α₁ α₂ N S_idx F u + phaseU2 α₁ N u + resE2 α₁ α₂ S_idx F u := by
  simp only [polyS2, phaseU2, resE2, phaseProj2, phaseRes1, phase2]
  ring

@[fun_prop]
lemma measurable_phaseProj2 (α₁ : ℝ) (N : ℕ) : Measurable (phaseProj2 α₁ N) :=
  (measurable_phaseProj1 α₁ N).comp measurable_fst

@[fun_prop]
lemma measurable_phaseU2 (α₁ : ℝ) (N : ℕ) : Measurable (phaseU2 α₁ N) :=
  (measurable_phaseRes1 α₁ N).comp measurable_fst

@[fun_prop]
lemma measurable_projL2 (α₁ α₂ : ℝ) (S_idx : Finset Idx2) (F : ℂ × ℂ → ℂ) :
    Measurable (projL2 α₁ α₂ S_idx F) := by
  unfold projL2
  exact Finset.measurable_sum _ fun i _ ↦ measurable_const.mul (measurable_hfunAlpha2 α₁ α₂ i)

@[fun_prop]
lemma measurable_resE2 (α₁ α₂ : ℝ) (S_idx : Finset Idx2) {F : ℂ × ℂ → ℂ} (hFm : Measurable F) :
    Measurable (resE2 α₁ α₂ S_idx F) :=
  (hFm.sub measurable_phase2).sub (measurable_projL2 α₁ α₂ S_idx F)

@[fun_prop]
lemma measurable_polyS2 (α₁ α₂ : ℝ) (N : ℕ) (S_idx : Finset Idx2) (F : ℂ × ℂ → ℂ) :
    Measurable (polyS2 α₁ α₂ N S_idx F) :=
  (measurable_phaseProj2 α₁ N).add (measurable_projL2 α₁ α₂ S_idx F)

lemma memLp_phaseProj2 {α₁ α₂ : ℝ} (hα₁ : 0 < α₁) (hα₂ : 0 < α₂) (N : ℕ) :
    MemLp (phaseProj2 α₁ N) 2 (muAlpha2 α₁ α₂) := by
  have := isProbabilityMeasure_muAlpha hα₂
  have h1 := memLp_prod_mul (memLp_phaseProj1 hα₁ N) (memLp_const (1 : ℂ) (μ := muAlpha α₂))
  unfold phaseProj2 muAlpha2
  simpa using h1

lemma memLp_phaseU2 {α₁ α₂ : ℝ} (hα₁ : 0 < α₁) (hα₂ : 0 < α₂) (N : ℕ) :
    MemLp (phaseU2 α₁ N) 2 (muAlpha2 α₁ α₂) := by
  have := isProbabilityMeasure_muAlpha hα₂
  have h1 := memLp_prod_mul (memLp_phaseRes1 hα₁ N) (memLp_const (1 : ℂ) (μ := muAlpha α₂))
  unfold phaseU2 muAlpha2
  simpa using h1

lemma memLp_projL2 {α₁ α₂ : ℝ} (hα₁ : 0 < α₁) (hα₂ : 0 < α₂) (S_idx : Finset Idx2)
    (F : ℂ × ℂ → ℂ) :
    MemLp (projL2 α₁ α₂ S_idx F) 2 (muAlpha2 α₁ α₂) :=
  memLp_sum_finset S_idx _ fun i _ ↦ (memLp_hfunAlpha2 hα₁ hα₂ i).const_mul _

lemma coeffAlpha2_phase2_eq_zero {α₁ α₂ : ℝ} (hα₁ : 0 < α₁) {i : Idx2} (hi : i.1.1 ≠ i.1.2 + 1) :
    coeffAlpha2 α₁ α₂ phase2 i = 0 := by
  unfold coeffAlpha2 phase2
  have hpt : ∀ u : ℂ × ℂ, conj (hfunAlpha2 α₁ α₂ i u) * ph u.1 =
      (conj (hfunAlpha α₁ i.1 u.1) * ph u.1) * (conj (hfunAlpha α₂ i.2 u.2) * 1) := fun _ ↦ by
    simp only [hfunAlpha2, map_mul]; ring
  simp_rw [hpt]
  rw [muAlpha2,
    integral_prod_mul (fun z₁ ↦ conj (hfunAlpha α₁ i.1 z₁) * ph z₁)
      (fun z₂ ↦ conj (hfunAlpha α₂ i.2 z₂) * 1),
    integral_hfunAlpha_ph_of_ne hα₁ hi, zero_mul]

/-- Exact energy of `projL2` and `resE2` on `muAlpha2 α₁ α₂` when `S_idx` omits first-coordinate
charge `1`. -/
theorem integral_norm_resE2_sq {α₁ α₂ : ℝ} (hα₁ : 0 < α₁) (hα₂ : 0 < α₂)
    {S_idx : Finset Idx2} (hS : ∀ i ∈ S_idx, i.1.1 ≠ i.1.2 + 1)
    {F : ℂ × ℂ → ℂ} (hFL : MemLp F 2 (muAlpha2 α₁ α₂)) :
    (∫ u, ‖projL2 α₁ α₂ S_idx F u‖ ^ 2 ∂(muAlpha2 α₁ α₂) =
      ∑ i ∈ S_idx, ‖coeffAlpha2 α₁ α₂ F i‖ ^ 2) ∧
    (∫ u, ‖resE2 α₁ α₂ S_idx F u‖ ^ 2 ∂(muAlpha2 α₁ α₂) =
      (∫ u, ‖F u - phase2 u‖ ^ 2 ∂(muAlpha2 α₁ α₂)) -
        ∑ i ∈ S_idx, ‖coeffAlpha2 α₁ α₂ F i‖ ^ 2) := by
  have := isProbabilityMeasure_muAlpha2 hα₁ hα₂
  have hPL : MemLp phase2 2 (muAlpha2 α₁ α₂) :=
    MemLp.of_bound measurable_phase2.aestronglyMeasurable 1
      (Filter.Eventually.of_forall norm_phase2_le)
  have hDL : MemLp (fun u ↦ F u - phase2 u) 2 (muAlpha2 α₁ α₂) := hFL.sub hPL
  have horth : ∀ i ∈ S_idx, ∀ j ∈ S_idx,
      ∫ u, conj (hfunAlpha2 α₁ α₂ i u) * hfunAlpha2 α₁ α₂ j u ∂(muAlpha2 α₁ α₂) =
        if i = j then 1 else 0 :=
    fun i _ j _ ↦ integral_hfunAlpha2_mul hα₁ hα₂ i j
  have hc_eq : ∀ i ∈ S_idx,
      (∫ u, conj (hfunAlpha2 α₁ α₂ i u) * (F u - phase2 u) ∂(muAlpha2 α₁ α₂)) =
        coeffAlpha2 α₁ α₂ F i := by
    intro i hi
    have hintF : Integrable (fun u ↦ conj (hfunAlpha2 α₁ α₂ i u) * F u) (muAlpha2 α₁ α₂) :=
      (memLp_hfunAlpha2 hα₁ hα₂ i).star.integrable_mul hFL
    have hintP : Integrable (fun u ↦ conj (hfunAlpha2 α₁ α₂ i u) * phase2 u) (muAlpha2 α₁ α₂) :=
      (memLp_hfunAlpha2 hα₁ hα₂ i).star.integrable_mul hPL
    simp_rw [mul_sub]
    rw [integral_sub hintF hintP]
    change coeffAlpha2 α₁ α₂ F i - coeffAlpha2 α₁ α₂ phase2 i = coeffAlpha2 α₁ α₂ F i
    rw [coeffAlpha2_phase2_eq_zero hα₁ (hS i hi), sub_zero]
  obtain ⟨hP, hR⟩ := integral_norm_orthProj_sq (S := S_idx) (e := hfunAlpha2 α₁ α₂)
    hDL (fun i _ ↦ memLp_hfunAlpha2 hα₁ hα₂ i) horth
  have hL_eq : ∀ u,
      ∑ i ∈ S_idx, (∫ y, conj (hfunAlpha2 α₁ α₂ i y) * (F y - phase2 y) ∂(muAlpha2 α₁ α₂)) *
        hfunAlpha2 α₁ α₂ i u = projL2 α₁ α₂ S_idx F u := fun u ↦ by
    unfold projL2
    exact Finset.sum_congr rfl fun i hi ↦ by rw [hc_eq i hi]
  have hsum_eq :
      ∑ i ∈ S_idx, ‖∫ y, conj (hfunAlpha2 α₁ α₂ i y) * (F y - phase2 y) ∂(muAlpha2 α₁ α₂)‖ ^ 2 =
        ∑ i ∈ S_idx, ‖coeffAlpha2 α₁ α₂ F i‖ ^ 2 :=
    Finset.sum_congr rfl fun i hi ↦ by rw [hc_eq i hi]
  simp_rw [hL_eq, hsum_eq] at hP hR
  exact ⟨hP, hR⟩

/-- Orthogonality of `phaseProj2 α₁ N` and `projL2 α₁ α₂ S_idx F`, plus standard-Gaussian norm
comparison `‖polyS2‖_{mu2}² ≤ (α₁⁻¹ * α₂⁻¹) * (1 + ‖F - phase2‖_{α₁,α₂}²)`. -/
theorem integral_norm_polyS2_sq_mu2_le {α₁ α₂ : ℝ} (hα₁0 : 0 < α₁) (hα₁1 : α₁ ≤ 1)
    (hα₂0 : 0 < α₂) (hα₂1 : α₂ ≤ 1) (N : ℕ)
    {S_idx : Finset Idx2} (hS : ∀ i ∈ S_idx, i.1.1 ≠ i.1.2 + 1)
    {F : ℂ × ℂ → ℂ} (hFL : MemLp F 2 (muAlpha2 α₁ α₂)) :
    ∫ u, ‖polyS2 α₁ α₂ N S_idx F u‖ ^ 2 ∂mu2 ≤
      (α₁⁻¹ * α₂⁻¹) * (1 + ∫ u, ‖F u - phase2 u‖ ^ 2 ∂(muAlpha2 α₁ α₂)) := by
  have := isProbabilityMeasure_muAlpha2 hα₁0 hα₂0
  have hP2L := memLp_phaseProj2 (α₂ := α₂) hα₁0 hα₂0 N
  have hLL := memLp_projL2 hα₁0 hα₂0 S_idx F
  have hSL : MemLp (polyS2 α₁ α₂ N S_idx F) 2 (muAlpha2 α₁ α₂) := hP2L.add hLL
  have horth_cross :
      ∫ u, conj (phaseProj2 α₁ N u) * projL2 α₁ α₂ S_idx F u ∂(muAlpha2 α₁ α₂) = 0 := by
    have hpt : ∀ u, conj (phaseProj2 α₁ N u) * projL2 α₁ α₂ S_idx F u =
        ∑ k ∈ range N, ∑ i ∈ S_idx,
          (conj (phaseInner1 k) * coeffAlpha2 α₁ α₂ F i) *
            ((conj (hfunAlpha α₁ (k + 1, k) u.1) * hfunAlpha α₁ i.1 u.1) *
              (1 * hfunAlpha α₂ i.2 u.2)) := fun u ↦ by
      simp only [phaseProj2, phaseProj1, projL2, hfunAlpha2, map_sum, map_mul, Finset.sum_mul]
      refine Finset.sum_congr rfl fun k _ ↦ ?_
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun i _ ↦ ?_
      ring
    simp_rw [hpt]
    have hint_ki : ∀ k ∈ range N, ∀ i ∈ S_idx,
        Integrable (fun u : ℂ × ℂ ↦
          (conj (phaseInner1 k) * coeffAlpha2 α₁ α₂ F i) *
            ((conj (hfunAlpha α₁ (k + 1, k) u.1) * hfunAlpha α₁ i.1 u.1) *
              (1 * hfunAlpha α₂ i.2 u.2))) (muAlpha2 α₁ α₂) := by
      intro k _ i _
      have h1 : Integrable (fun z₁ ↦ conj (hfunAlpha α₁ (k + 1, k) z₁) * hfunAlpha α₁ i.1 z₁)
          (muAlpha α₁) := (memLp_hfunAlpha hα₁0 (k + 1, k)).star.integrable_mul
        (memLp_hfunAlpha hα₁0 i.1)
      have := isProbabilityMeasure_muAlpha hα₂0
      have h2 : Integrable (fun z₂ ↦ (1 : ℂ) * hfunAlpha α₂ i.2 z₂) (muAlpha α₂) :=
        ((memLp_hfunAlpha hα₂0 i.2).integrable one_le_two).const_mul 1
      exact (h1.mul_prod h2).const_mul _
    rw [integral_finsetSum (range N)
      fun k hk ↦ integrable_finsetSum S_idx fun i hi ↦ hint_ki k hk i hi]
    refine Finset.sum_eq_zero fun k hk ↦ ?_
    rw [integral_finsetSum S_idx fun i hi ↦ hint_ki k hk i hi]
    refine Finset.sum_eq_zero fun i hi ↦ ?_
    rw [integral_const_mul, muAlpha2,
      integral_prod_mul (fun z₁ ↦ conj (hfunAlpha α₁ (k + 1, k) z₁) * hfunAlpha α₁ i.1 z₁)
        (fun z₂ ↦ (1 : ℂ) * hfunAlpha α₂ i.2 z₂),
      integral_hfunAlpha_mul hα₁0]
    have hne : (k + 1, k) ≠ i.1 := by
      intro heq
      have h1 := congrArg Prod.fst heq
      have h2 := congrArg Prod.snd heq
      exact hS i hi (by dsimp at h1 h2; omega)
    simp [hne]
  have hS_norm :
      ∫ u, ‖polyS2 α₁ α₂ N S_idx F u‖ ^ 2 ∂(muAlpha2 α₁ α₂) =
        (∫ u, ‖phaseProj2 α₁ N u‖ ^ 2 ∂(muAlpha2 α₁ α₂)) +
          ∫ u, ‖projL2 α₁ α₂ S_idx F u‖ ^ 2 ∂(muAlpha2 α₁ α₂) := by
    have hpt : ∀ u, ‖polyS2 α₁ α₂ N S_idx F u‖ ^ 2 =
        (‖phaseProj2 α₁ N u‖ ^ 2 + ‖projL2 α₁ α₂ S_idx F u‖ ^ 2) +
          2 * (conj (phaseProj2 α₁ N u) * projL2 α₁ α₂ S_idx F u).re := fun u ↦ by
      unfold polyS2
      rw [← Complex.normSq_eq_norm_sq, ← Complex.normSq_eq_norm_sq, ← Complex.normSq_eq_norm_sq]
      simp only [Complex.normSq_apply, Complex.add_re, Complex.add_im, Complex.mul_re,
        Complex.conj_re, Complex.conj_im]
      ring
    simp_rw [hpt]
    have hi1 : Integrable (fun u ↦ ‖phaseProj2 α₁ N u‖ ^ 2) (muAlpha2 α₁ α₂) :=
      hP2L.integrable_norm_pow (by norm_num)
    have hi2 : Integrable (fun u ↦ ‖projL2 α₁ α₂ S_idx F u‖ ^ 2) (muAlpha2 α₁ α₂) :=
      hLL.integrable_norm_pow (by norm_num)
    have hic : Integrable (fun u ↦ conj (phaseProj2 α₁ N u) * projL2 α₁ α₂ S_idx F u)
        (muAlpha2 α₁ α₂) := hP2L.star.integrable_mul hLL
    have hi12 : Integrable (fun u ↦ ‖phaseProj2 α₁ N u‖ ^ 2 + ‖projL2 α₁ α₂ S_idx F u‖ ^ 2)
        (muAlpha2 α₁ α₂) := hi1.add hi2
    have hi2c : Integrable (fun u ↦ 2 * (conj (phaseProj2 α₁ N u) * projL2 α₁ α₂ S_idx F u).re)
        (muAlpha2 α₁ α₂) := by
      simpa only [RCLike.re_to_complex] using hic.re.const_mul 2
    have hre := integral_re hic
    simp only [RCLike.re_to_complex] at hre
    rw [integral_add hi12 hi2c, integral_add hi1 hi2,
      integral_const_mul, hre, horth_cross, Complex.zero_re, mul_zero, add_zero]
  have hP2_le : ∫ u, ‖phaseProj2 α₁ N u‖ ^ 2 ∂(muAlpha2 α₁ α₂) ≤ 1 := by
    have := isProbabilityMeasure_muAlpha hα₂0
    have hpt : ∀ u : ℂ × ℂ, ‖phaseProj2 α₁ N u‖ ^ 2 = ‖phaseProj1 α₁ N u.1‖ ^ 2 * (1 : ℝ) :=
      fun _ ↦ by simp [phaseProj2]
    simp_rw [hpt]
    rw [muAlpha2, integral_prod_mul (fun z₁ ↦ ‖phaseProj1 α₁ N z₁‖ ^ 2) (fun _ ↦ (1 : ℝ)),
      integral_const, probReal_univ, smul_eq_mul, mul_one, mul_one]
    exact integral_norm_phaseProj1_sq_le_one hα₁0 N
  obtain ⟨hL_eq, hR_eq⟩ := integral_norm_resE2_sq hα₁0 hα₂0 hS hFL
  have hR_nn : 0 ≤ ∫ u, ‖resE2 α₁ α₂ S_idx F u‖ ^ 2 ∂(muAlpha2 α₁ α₂) :=
    integral_nonneg fun _ ↦ sq_nonneg _
  have hL_le : ∫ u, ‖projL2 α₁ α₂ S_idx F u‖ ^ 2 ∂(muAlpha2 α₁ α₂) ≤
      ∫ u, ‖F u - phase2 u‖ ^ 2 ∂(muAlpha2 α₁ α₂) := by linarith
  have hS_le : ∫ u, ‖polyS2 α₁ α₂ N S_idx F u‖ ^ 2 ∂(muAlpha2 α₁ α₂) ≤
      1 + ∫ u, ‖F u - phase2 u‖ ^ 2 ∂(muAlpha2 α₁ α₂) := by linarith
  obtain ⟨_, hmu2_le⟩ := integral_norm_sq_mu2_le hα₁0 hα₁1 hα₂0 hα₂1
    (measurable_polyS2 α₁ α₂ N S_idx F) (hSL.integrable_norm_pow (by norm_num))
  exact hmu2_le.trans
    (mul_le_mul_of_nonneg_left hS_le
      (mul_nonneg (inv_nonneg.2 hα₁0.le) (inv_nonneg.2 hα₂0.le)))

lemma isPoly2Deg_polyS2 (α₁ α₂ : ℝ) {N d : ℕ} (hdN : 2 * N ≤ d + 1)
    {S_idx : Finset Idx2} (hdS : ∀ i ∈ S_idx, i.1.1 + i.1.2 + i.2.1 + i.2.2 ≤ d)
    (F : ℂ × ℂ → ℂ) :
    IsPoly2Deg d (polyS2 α₁ α₂ N S_idx F) := by
  refine (isPoly2Deg_phaseProj1_fst α₁ hdN).add ?_
  exact isPoly2Deg_finset_sum S_idx d _ fun i hi ↦
    ((isPoly2Deg_hfunAlpha2 α₁ α₂ i).const_mul (coeffAlpha2 α₁ α₂ F i)).mono (hdS i hi)

lemma polyS2_rot2 (α₁ α₂ : ℝ) (N : ℕ) {S_idx : Finset Idx2}
    (hchS : ∀ i ∈ S_idx, i.1.1 + i.2.1 = i.1.2 + i.2.2 + 1)
    (F : ℂ × ℂ → ℂ) {c : ℂ} (hc : ‖c‖ = 1) (u : ℂ × ℂ) :
    polyS2 α₁ α₂ N S_idx F (rot2 c u) = c * polyS2 α₁ α₂ N S_idx F u := by
  have hcc : c * conj c = 1 := by
    rw [mul_comm, ← Complex.normSq_eq_conj_mul_self, Complex.normSq_eq_norm_sq, hc]; simp
  unfold polyS2 phaseProj2 projL2
  rw [show (rot2 c u).1 = c * u.1 from rfl, phaseProj1_rot α₁ N hc, mul_add, Finset.mul_sum]
  congr 1
  refine Finset.sum_congr rfl fun i hi ↦ ?_
  rw [hfunAlpha2_rot2 α₁ α₂ i hc, hchS i hi, pow_succ',
    show c * c ^ (i.1.2 + i.2.2) * conj c ^ (i.1.2 + i.2.2) =
      c * (c * conj c) ^ (i.1.2 + i.2.2) by rw [mul_pow]; ring,
    hcc, one_pow, mul_one]
  ring

lemma phaseU2_rot2 (α₁ : ℝ) (N : ℕ) {c : ℂ} (hc : ‖c‖ = 1) (u : ℂ × ℂ) :
    phaseU2 α₁ N (rot2 c u) = c * phaseU2 α₁ N u :=
  phaseRes1_rot α₁ N hc u.1

lemma resE2_rot2 (α₁ α₂ : ℝ) {S_idx : Finset Idx2}
    (hchS : ∀ i ∈ S_idx, i.1.1 + i.2.1 = i.1.2 + i.2.2 + 1)
    {F : ℂ × ℂ → ℂ} (hchF : ∀ c v, ‖c‖ = 1 → F (rot2 c v) = c * F v)
    {c : ℂ} (hc : ‖c‖ = 1) (u : ℂ × ℂ) :
    resE2 α₁ α₂ S_idx F (rot2 c u) = c * resE2 α₁ α₂ S_idx F u := by
  have hL : projL2 α₁ α₂ S_idx F (rot2 c u) = c * projL2 α₁ α₂ S_idx F u := by
    have h0 := polyS2_rot2 α₁ α₂ 0 hchS F hc u
    simpa [polyS2, phaseProj2, phaseProj1] using h0
  simp only [resE2, hchF c u hc, phase2_rot2 hc, hL]
  ring

/-- Conditional 1st-coordinate weighted-Wick coefficient of `F` at `z₂`. -/
def condCoeff1 (α₁ : ℝ) (i : ℕ × ℕ) (F : ℂ × ℂ → ℂ) (z₂ : ℂ) : ℂ :=
  ∫ z₁, conj (hfunAlpha α₁ i z₁) * F (z₁, z₂) ∂(muAlpha α₁)

/-- Conditional 1st-coordinate weighted-Wick projection onto `S₁`. -/
def condProj1 (α₁ : ℝ) (S₁ : Finset (ℕ × ℕ)) (F : ℂ × ℂ → ℂ) (u : ℂ × ℂ) : ℂ :=
  ∑ i ∈ S₁, condCoeff1 α₁ i F u.2 * hfunAlpha α₁ i u.1

/-- Conditional 1st-coordinate residual `E = F - L`. -/
def condRes1 (α₁ : ℝ) (S₁ : Finset (ℕ × ℕ)) (F : ℂ × ℂ → ℂ) (u : ℂ × ℂ) : ℂ :=
  F u - condProj1 α₁ S₁ F u

@[fun_prop]
lemma measurable_condCoeff1 (α₁ : ℝ) (i : ℕ × ℕ) {F : ℂ × ℂ → ℂ} (hFm : Measurable F) :
    Measurable (condCoeff1 α₁ i F) := by
  have hm : Measurable fun p : ℂ × ℂ ↦ conj (hfunAlpha α₁ i p.1) * F (p.1, p.2) :=
    (Complex.continuous_conj.measurable.comp ((measurable_hfunAlpha α₁ i).comp measurable_fst)).mul
      hFm
  exact hm.stronglyMeasurable.integral_prod_left.measurable

@[fun_prop]
lemma measurable_condProj1 (α₁ : ℝ) (S₁ : Finset (ℕ × ℕ)) {F : ℂ × ℂ → ℂ} (hFm : Measurable F) :
    Measurable (condProj1 α₁ S₁ F) := by
  unfold condProj1
  exact Finset.measurable_sum _ fun i _ ↦
    ((measurable_condCoeff1 α₁ i hFm).comp measurable_snd).mul
      ((measurable_hfunAlpha α₁ i).comp measurable_fst)

@[fun_prop]
lemma measurable_condRes1 (α₁ : ℝ) (S₁ : Finset (ℕ × ℕ)) {F : ℂ × ℂ → ℂ} (hFm : Measurable F) :
    Measurable (condRes1 α₁ S₁ F) :=
  hFm.sub (measurable_condProj1 α₁ S₁ hFm)

/-- Exact conditional projection and residual energy identities on `muAlpha2 α₁ α₂` for bounded
measurable `F`. -/
theorem integral_norm_condRes1_sq {α₁ α₂ : ℝ} (hα₁ : 0 < α₁) (hα₂ : 0 < α₂)
    (S₁ : Finset (ℕ × ℕ)) {F : ℂ × ℂ → ℂ} (hFm : Measurable F)
    {M : ℝ} (hFM : ∀ u, ‖F u‖ ≤ M) :
    (∀ i ∈ S₁, Integrable (fun z₂ ↦ ‖condCoeff1 α₁ i F z₂‖ ^ 2) (muAlpha α₂)) ∧
    (∫ u, ‖condProj1 α₁ S₁ F u‖ ^ 2 ∂(muAlpha2 α₁ α₂) =
      ∑ i ∈ S₁, ∫ z₂, ‖condCoeff1 α₁ i F z₂‖ ^ 2 ∂(muAlpha α₂)) ∧
    (∫ u, ‖condRes1 α₁ S₁ F u‖ ^ 2 ∂(muAlpha2 α₁ α₂) =
      (∫ u, ‖F u‖ ^ 2 ∂(muAlpha2 α₁ α₂)) -
        ∑ i ∈ S₁, ∫ z₂, ‖condCoeff1 α₁ i F z₂‖ ^ 2 ∂(muAlpha α₂)) := by
  have := isProbabilityMeasure_muAlpha hα₁
  have := isProbabilityMeasure_muAlpha hα₂
  have := isProbabilityMeasure_muAlpha2 hα₁ hα₂
  have horth : ∀ i ∈ S₁, ∀ j ∈ S₁,
      ∫ z₁, conj (hfunAlpha α₁ i z₁) * hfunAlpha α₁ j z₁ ∂(muAlpha α₁) =
        if i = j then 1 else 0 :=
    fun i _ j _ ↦ integral_hfunAlpha_mul hα₁ i j
  have hfib_LP : ∀ z₂ : ℂ, MemLp (fun z₁ ↦ F (z₁, z₂)) 2 (muAlpha α₁) := fun z₂ ↦
    MemLp.of_bound (hFm.comp (measurable_id.prodMk measurable_const)).aestronglyMeasurable M
      (Filter.Eventually.of_forall fun z₁ ↦ hFM (z₁, z₂))
  have hfib : ∀ z₂ : ℂ,
      (∫ z₁, ‖condProj1 α₁ S₁ F (z₁, z₂)‖ ^ 2 ∂(muAlpha α₁) =
        ∑ i ∈ S₁, ‖condCoeff1 α₁ i F z₂‖ ^ 2) ∧
      (∫ z₁, ‖condRes1 α₁ S₁ F (z₁, z₂)‖ ^ 2 ∂(muAlpha α₁) =
        (∫ z₁, ‖F (z₁, z₂)‖ ^ 2 ∂(muAlpha α₁)) -
          ∑ i ∈ S₁, ‖condCoeff1 α₁ i F z₂‖ ^ 2) := by
    intro z₂
    dsimp only [condProj1, condRes1, condCoeff1]
    exact integral_norm_orthProj_sq (S := S₁) (e := hfunAlpha α₁)
      (hfib_LP z₂) (fun i _ ↦ memLp_hfunAlpha hα₁ i) horth
  have hFL : MemLp F 2 (muAlpha2 α₁ α₂) :=
    MemLp.of_bound hFm.aestronglyMeasurable M (Filter.Eventually.of_forall hFM)
  have hFi : Integrable (fun u ↦ ‖F u‖ ^ 2) (muAlpha2 α₁ α₂) :=
    hFL.integrable_norm_pow (by norm_num)
  have hF_fib_int : Integrable (fun z₂ ↦ ∫ z₁, ‖F (z₁, z₂)‖ ^ 2 ∂(muAlpha α₁)) (muAlpha α₂) :=
    hFi.integral_prod_right
  have hc_int : ∀ i ∈ S₁, Integrable (fun z₂ ↦ ‖condCoeff1 α₁ i F z₂‖ ^ 2) (muAlpha α₂) := by
    intro i hi
    refine hF_fib_int.mono'
      (((measurable_condCoeff1 α₁ i hFm).norm.pow_const 2).aestronglyMeasurable)
      (Filter.Eventually.of_forall fun z₂ ↦ ?_)
    rw [Real.norm_of_nonneg (sq_nonneg _)]
    have hle1 : ‖condCoeff1 α₁ i F z₂‖ ^ 2 ≤ ∑ j ∈ S₁, ‖condCoeff1 α₁ j F z₂‖ ^ 2 :=
      Finset.single_le_sum (f := fun j ↦ ‖condCoeff1 α₁ j F z₂‖ ^ 2)
        (fun _ _ ↦ sq_nonneg _) hi
    have hnn : 0 ≤ ∫ z₁, ‖condRes1 α₁ S₁ F (z₁, z₂)‖ ^ 2 ∂(muAlpha α₁) :=
      integral_nonneg fun _ ↦ sq_nonneg _
    linarith [(hfib z₂).2]
  have hPL : MemLp (condProj1 α₁ S₁ F) 2 (muAlpha2 α₁ α₂) := by
    refine memLp_sum_finset S₁ _ fun i hi ↦ ?_
    have hci : MemLp (condCoeff1 α₁ i F) 2 (muAlpha α₂) :=
      (memLp_two_iff_integrable_sq_norm
        (measurable_condCoeff1 α₁ i hFm).aestronglyMeasurable).2 (hc_int i hi)
    have hp := memLp_prod_mul (memLp_hfunAlpha hα₁ i) hci
    unfold muAlpha2
    simpa only [mul_comm] using hp
  have hRL : MemLp (condRes1 α₁ S₁ F) 2 (muAlpha2 α₁ α₂) := hFL.sub hPL
  have hPi : Integrable (fun u ↦ ‖condProj1 α₁ S₁ F u‖ ^ 2) (muAlpha2 α₁ α₂) :=
    hPL.integrable_norm_pow (by norm_num)
  have hRi : Integrable (fun u ↦ ‖condRes1 α₁ S₁ F u‖ ^ 2) (muAlpha2 α₁ α₂) :=
    hRL.integrable_norm_pow (by norm_num)
  refine ⟨hc_int, ?_, ?_⟩
  · rw [muAlpha2, integral_prod_symm _ hPi]
    simp_rw [(hfib _).1]
    exact integral_finsetSum S₁ hc_int
  · rw [muAlpha2, integral_prod_symm _ hRi]
    simp_rw [(hfib _).2]
    rw [integral_sub hF_fib_int (integrable_finsetSum S₁ hc_int),
      ← integral_prod_symm _ hFi, integral_finsetSum S₁ hc_int]

lemma integral_norm_condProj1_sq_le {α₁ α₂ : ℝ} (hα₁ : 0 < α₁) (hα₂ : 0 < α₂)
    (S₁ : Finset (ℕ × ℕ)) {F : ℂ × ℂ → ℂ} (hFm : Measurable F)
    {M : ℝ} (hFM : ∀ u, ‖F u‖ ≤ M) :
    ∫ u, ‖condProj1 α₁ S₁ F u‖ ^ 2 ∂(muAlpha2 α₁ α₂) ≤
      ∫ u, ‖F u‖ ^ 2 ∂(muAlpha2 α₁ α₂) := by
  obtain ⟨_, hP, hR⟩ := integral_norm_condRes1_sq hα₁ hα₂ S₁ hFm hFM
  have hnn : 0 ≤ ∫ u, ‖condRes1 α₁ S₁ F u‖ ^ 2 ∂(muAlpha2 α₁ α₂) :=
    integral_nonneg fun _ ↦ sq_nonneg _
  linarith

/-- Standard 1st-coordinate Wick coefficients of `condProj1 α₁ S₁ F` vanish above degree `d` when
`∀ i ∈ S₁, i.1 + i.2 ≤ d`. -/
lemma wickCoeff1_condProj1_eq_zero_of_gt (α₁ : ℝ) {S₁ : Finset (ℕ × ℕ)} {d : ℕ}
    (hd : ∀ i ∈ S₁, i.1 + i.2 ≤ d) (F : ℂ × ℂ → ℂ) {j : ℕ × ℕ} (hj : d < j.1 + j.2)
    (z₂ : ℂ) :
    wickCoeff1 j (condProj1 α₁ S₁ F) z₂ = 0 := by
  unfold wickCoeff1 condProj1
  simp_rw [Finset.mul_sum]
  have hint : ∀ i ∈ S₁, Integrable
      (fun z₁ : ℂ ↦ conj (hfun j z₁) * (condCoeff1 α₁ i F z₂ * hfunAlpha α₁ i z₁)) gaussC := by
    intro i _
    have h1 : MemLp (fun z₁ ↦ hfunAlpha α₁ i z₁) 2 gaussC := by
      have hp : IsPoly2Deg (i.1 + i.2) (fun u : ℂ × ℂ ↦ hfunAlpha α₁ i u.1) :=
        isPoly2Deg_hfunAlpha_fst α₁ i
      obtain ⟨P, -, heq⟩ := hp
      have hsq : Integrable (fun z₁ : ℂ ↦ ‖ev z₁ (C (nrm i.1 i.2 : ℂ) *
          scaleCPoly √α₁ (H i.1 i.2))‖ ^ 2) gaussC := by
        let Q : CPoly := C (nrm i.1 i.2 : ℂ) * scaleCPoly √α₁ (H i.1 i.2)
        have hQp : Integrable (fun z₁ : ℂ ↦ ev z₁ (conjP Q * Q)) gaussC :=
          integrable_ev (conjP Q * Q)
        refine hQp.norm.congr (Filter.Eventually.of_forall fun z₁ ↦ ?_)
        change ‖eval (zv z₁) (conjP Q * Q)‖ = ‖ev z₁ Q‖ ^ 2
        rw [map_mul, ← ev, ← ev, ev_conjP, norm_mul, Complex.norm_conj, sq]
      have hmQ : Measurable (fun z₁ : ℂ ↦ hfunAlpha α₁ i z₁) := measurable_hfunAlpha α₁ i
      refine (memLp_two_iff_integrable_sq_norm hmQ.aestronglyMeasurable).2 ?_
      refine hsq.congr (Filter.Eventually.of_forall fun z₁ ↦ ?_)
      dsimp only [hfunAlpha, hfun]
      rw [ev_scaleC]
      simp [ev]
    exact (memLp_hfun j).star.integrable_mul (h1.const_mul _)
  rw [integral_finsetSum S₁ hint]
  refine Finset.sum_eq_zero fun i hi ↦ ?_
  have hpt : ∀ z₁, conj (hfun j z₁) * (condCoeff1 α₁ i F z₂ * hfunAlpha α₁ i z₁) =
      (condCoeff1 α₁ i F z₂ * (nrm j.1 j.2 : ℂ) * (nrm i.1 i.2 : ℂ)) *
        (conj (ev z₁ (H j.1 j.2)) * ev z₁ (scaleCPoly √α₁ (H i.1 i.2))) := fun z₁ ↦ by
    dsimp only [hfun, hfunAlpha]
    rw [ev_scaleC, map_mul, Complex.conj_ofReal]
    ring
  simp_rw [hpt]
  rw [integral_const_mul, ← ip_eq_integral]
  have hsc : ∀ k : Fin 2, (![C (√α₁ : ℂ) * X 0, C (√α₁ : ℂ) * X 1] k : CPoly).totalDegree ≤ 1 := by
    intro k; fin_cases k <;> exact totalDegree_CX_le _ _
  have hdeg : (scaleCPoly √α₁ (H i.1 i.2)).totalDegree < j.1 + j.2 :=
    lt_of_le_of_lt ((totalDegree_aeval_le _ hsc _).trans (totalDegree_H_le i.1 i.2))
      (lt_of_le_of_lt (hd i hi) hj)
  rw [ip_H_eq_zero_of_totalDegree_lt hdeg, mul_zero]

/-- 1D integer bin-product perturbation lower bound: if `|B * T_i - b_i| ≤ 1` and `|c_i| ≤ Δ` on
`h` radial bins, then `max 0 (|∑ b_i c_i| - h * Δ) / (B * Δ) ≤ |∑ T_i (c_i / Δ)|`. -/
theorem abs_bin_linear_ge {h : ℕ} {B Δ : ℝ} (hB : 0 < B) (hΔ : 0 < Δ)
    (T : Fin h → ℝ) (b c : Fin h → ℤ)
    (hb : ∀ i, |B * T i - (b i : ℝ)| ≤ 1) (hc : ∀ i, |(c i : ℝ)| ≤ Δ) :
    max 0 (|∑ i, (b i : ℝ) * (c i : ℝ)| - (h : ℝ) * Δ) / (B * Δ) ≤
      |∑ i, T i * ((c i : ℝ) / Δ)| := by
  have hdiff : |(∑ i, (b i : ℝ) * (c i : ℝ)) - B * ∑ i, T i * (c i : ℝ)| ≤ (h : ℝ) * Δ := by
    have heq : (∑ i, (b i : ℝ) * (c i : ℝ)) - B * ∑ i, T i * (c i : ℝ) =
        ∑ i, -((B * T i - (b i : ℝ)) * (c i : ℝ)) := by
      rw [Finset.mul_sum, ← Finset.sum_sub_distrib]
      exact Finset.sum_congr rfl fun i _ ↦ by ring
    rw [heq]
    refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
    calc ∑ i : Fin h, |-((B * T i - (b i : ℝ)) * (c i : ℝ))|
        ≤ ∑ _i : Fin h, (1 : ℝ) * Δ := by
          refine Finset.sum_le_sum fun i _ ↦ ?_
          rw [abs_neg, abs_mul]
          exact mul_le_mul (hb i) (hc i) (abs_nonneg _) zero_le_one
      _ = (h : ℝ) * Δ := by simp [one_mul]
  have habs : |∑ i, (b i : ℝ) * (c i : ℝ)| - (h : ℝ) * Δ ≤ B * |∑ i, T i * (c i : ℝ)| := by
    have htri := abs_sub_abs_le_abs_sub (∑ i, (b i : ℝ) * (c i : ℝ)) (B * ∑ i, T i * (c i : ℝ))
    rw [abs_mul, abs_of_pos hB] at htri
    linarith
  have hBD : 0 < B * Δ := mul_pos hB hΔ
  rw [div_le_iff₀ hBD]
  have hrhs : |∑ i, T i * ((c i : ℝ) / Δ)| * (B * Δ) = B * |∑ i, T i * (c i : ℝ)| := by
    have hfac : (∑ i, T i * ((c i : ℝ) / Δ)) * Δ = ∑ i, T i * (c i : ℝ) := by
      rw [Finset.sum_mul]
      exact Finset.sum_congr rfl fun i _ ↦ by field_simp [hΔ.ne']
    calc |∑ i, T i * ((c i : ℝ) / Δ)| * (B * Δ)
        = B * (|∑ i, T i * ((c i : ℝ) / Δ)| * |Δ|) := by rw [abs_of_pos hΔ]; ring
      _ = B * |(∑ i, T i * ((c i : ℝ) / Δ)) * Δ| := by rw [abs_mul]
      _ = B * |∑ i, T i * (c i : ℝ)| := by rw [hfac]
  rw [hrhs]
  exact max_le (mul_nonneg hB.le (abs_nonneg _)) habs

/-- 2D integer bin-matrix perturbation lower bound matching `projection §2` and `joint-cells §3`:
if `∑ |Ta_i| ≤ 1`, `∑ |Tb_j| ≤ 1`, `|B * Ta_i - ba_i| ≤ 1`, `|B * Tb_j - bb_j| ≤ 1`, and
`|C_{ij}| ≤ Δ` on `h × h` cells, then
`max 0 (|∑ ba_i C_{ij} bb_j| - Δ h (2B + h)) / (Δ B²) ≤ |∑ Ta_i (C_{ij} / Δ) Tb_j|`. -/
theorem abs_bin_bilinear_ge {h : ℕ} {B Δ : ℝ} (hB : 0 < B) (hΔ : 0 < Δ)
    (Ta Tb : Fin h → ℝ) (ba bb : Fin h → ℤ) (C : Fin h → Fin h → ℤ)
    (hTa1 : ∑ i, |Ta i| ≤ 1) (hTb1 : ∑ j, |Tb j| ≤ 1)
    (hba : ∀ i, |B * Ta i - (ba i : ℝ)| ≤ 1) (hbb : ∀ j, |B * Tb j - (bb j : ℝ)| ≤ 1)
    (hC : ∀ i j, |(C i j : ℝ)| ≤ Δ) :
    max 0 (|∑ i, ∑ j, (ba i : ℝ) * (C i j : ℝ) * (bb j : ℝ)| -
        Δ * (h : ℝ) * (2 * B + (h : ℝ))) / (Δ * B ^ 2) ≤
      |∑ i, ∑ j, Ta i * ((C i j : ℝ) / Δ) * Tb j| := by
  have hbb_sum : ∑ j, |(bb j : ℝ)| ≤ B + (h : ℝ) := by
    have hpt : ∀ j, |(bb j : ℝ)| ≤ B * |Tb j| + 1 := fun j ↦ by
      have h1 := abs_sub_abs_le_abs_sub (bb j : ℝ) (B * Tb j)
      rw [abs_sub_comm, abs_mul, abs_of_pos hB] at h1
      linarith [hbb j]
    calc ∑ j, |(bb j : ℝ)|
        ≤ ∑ j : Fin h, (B * |Tb j| + 1) := Finset.sum_le_sum fun j _ ↦ hpt j
      _ = B * (∑ j, |Tb j|) + (h : ℝ) := by simp [Finset.sum_add_distrib, ← Finset.mul_sum]
      _ ≤ B * 1 + (h : ℝ) := add_le_add (mul_le_mul_of_nonneg_left hTb1 hB.le) le_rfl
      _ = B + (h : ℝ) := by ring
  let V : ℝ := ∑ i, ∑ j, (ba i : ℝ) * (C i j : ℝ) * (bb j : ℝ)
  let W : ℝ := ∑ i, ∑ j, Ta i * (C i j : ℝ) * Tb j
  have hdiff : |V - B ^ 2 * W| ≤ Δ * (h : ℝ) * (2 * B + (h : ℝ)) := by
    have hsplit : B ^ 2 * W - V =
        (∑ i, ∑ j, (B * Ta i) * (C i j : ℝ) * (B * Tb j - (bb j : ℝ))) +
          ∑ i, ∑ j, (B * Ta i - (ba i : ℝ)) * (C i j : ℝ) * (bb j : ℝ) := by
      dsimp only [V, W]
      rw [Finset.mul_sum]
      simp_rw [Finset.mul_sum]
      rw [← Finset.sum_add_distrib]
      rw [← Finset.sum_sub_distrib]
      refine Finset.sum_congr rfl fun i _ ↦ ?_
      rw [← Finset.sum_add_distrib, ← Finset.sum_sub_distrib]
      exact Finset.sum_congr rfl fun j _ ↦ by ring
    rw [abs_sub_comm, hsplit]
    refine (abs_add_le _ _).trans ?_
    have hs1 : |∑ i, ∑ j, (B * Ta i) * (C i j : ℝ) * (B * Tb j - (bb j : ℝ))| ≤
        Δ * (h : ℝ) * B := by
      refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
      calc ∑ i : Fin h, |∑ j : Fin h, (B * Ta i) * (C i j : ℝ) * (B * Tb j - (bb j : ℝ))|
          ≤ ∑ i : Fin h, ∑ _j : Fin h, (B * |Ta i|) * Δ * 1 := by
            refine Finset.sum_le_sum fun i _ ↦ (Finset.abs_sum_le_sum_abs _ _).trans ?_
            refine Finset.sum_le_sum fun j _ ↦ ?_
            rw [abs_mul, abs_mul, abs_mul, abs_of_pos hB]
            exact mul_le_mul
              (mul_le_mul_of_nonneg_left (hC i j) (mul_nonneg hB.le (abs_nonneg _)))
              (hbb j) (abs_nonneg _) (mul_nonneg (mul_nonneg hB.le (abs_nonneg _)) hΔ.le)
        _ = Δ * (h : ℝ) * B * (∑ i, |Ta i|) := by
            simp only [mul_one, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
            rw [Finset.mul_sum]
            exact Finset.sum_congr rfl fun i _ ↦ by ring
        _ ≤ Δ * (h : ℝ) * B * 1 :=
            mul_le_mul_of_nonneg_left hTa1 (by positivity)
        _ = Δ * (h : ℝ) * B := mul_one _
    have hs2 : |∑ i, ∑ j, (B * Ta i - (ba i : ℝ)) * (C i j : ℝ) * (bb j : ℝ)| ≤
        Δ * (h : ℝ) * (B + (h : ℝ)) := by
      refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
      calc ∑ i : Fin h, |∑ j : Fin h, (B * Ta i - (ba i : ℝ)) * (C i j : ℝ) * (bb j : ℝ)|
          ≤ ∑ _i : Fin h, ∑ j : Fin h, (1 * Δ) * |(bb j : ℝ)| := by
            refine Finset.sum_le_sum fun i _ ↦ (Finset.abs_sum_le_sum_abs _ _).trans ?_
            refine Finset.sum_le_sum fun j _ ↦ ?_
            rw [abs_mul, abs_mul]
            exact mul_le_mul_of_nonneg_right
              (mul_le_mul (hba i) (hC i j) (abs_nonneg _) zero_le_one) (abs_nonneg _)
        _ = Δ * (h : ℝ) * (∑ j, |(bb j : ℝ)|) := by
            simp only [one_mul, ← Finset.mul_sum, Finset.sum_const, Finset.card_univ,
              Fintype.card_fin, nsmul_eq_mul]
            ring
        _ ≤ Δ * (h : ℝ) * (B + (h : ℝ)) :=
            mul_le_mul_of_nonneg_left hbb_sum (by positivity)
    linarith
  have habs : |V| - Δ * (h : ℝ) * (2 * B + (h : ℝ)) ≤ B ^ 2 * |W| := by
    have htri := abs_sub_abs_le_abs_sub V (B ^ 2 * W)
    rw [abs_mul, abs_of_pos (pow_pos hB 2)] at htri
    linarith
  have hden : 0 < Δ * B ^ 2 := mul_pos hΔ (pow_pos hB 2)
  rw [div_le_iff₀ hden]
  have hrhs : |∑ i, ∑ j, Ta i * ((C i j : ℝ) / Δ) * Tb j| * (Δ * B ^ 2) = B ^ 2 * |W| := by
    have hfac : (∑ i, ∑ j, Ta i * ((C i j : ℝ) / Δ) * Tb j) * Δ = W := by
      dsimp only [W]
      rw [Finset.sum_mul]
      refine Finset.sum_congr rfl fun i _ ↦ ?_
      rw [Finset.sum_mul]
      exact Finset.sum_congr rfl fun j _ ↦ by field_simp [hΔ.ne']
    calc |∑ i, ∑ j, Ta i * ((C i j : ℝ) / Δ) * Tb j| * (Δ * B ^ 2)
        = B ^ 2 * (|∑ i, ∑ j, Ta i * ((C i j : ℝ) / Δ) * Tb j| * |Δ|) := by
            rw [abs_of_pos hΔ]; ring
      _ = B ^ 2 * |(∑ i, ∑ j, Ta i * ((C i j : ℝ) / Δ) * Tb j) * Δ| := by rw [abs_mul]
      _ = B ^ 2 * |W| := by rw [hfac]
  rw [hrhs]
  exact max_le (mul_nonneg (pow_nonneg hB.le 2) (abs_nonneg _)) habs

/-! ### 4. Polarized bidegree cross-energies `symCross` and weighted Wiener `l1w` polynomial tail -/

/-- Polarized real bidegree cross-table `∑_{bideg i = nm} Re (conj ⟪hvec2 i, F⟫ ⟪hvec2 i, G⟫)`. -/
def symCross (F G : Lp ℂ 2 mu2) (nm : ℕ × ℕ) : ℝ :=
  ∑' i : bideg ⁻¹' {nm}, (conj ⟪hvec2 i, F⟫_ℂ * ⟪hvec2 i, G⟫_ℂ).re

/-- Combined polynomial-vs-full bidegree table `2 * symCross S F - energy S` so that
`energy (R + S) = energy R + polyCross S (R + S)`. -/
def polyCross (S F : Lp ℂ 2 mu2) (nm : ℕ × ℕ) : ℝ :=
  2 * symCross S F nm - energy S nm

lemma symCross_self (F : Lp ℂ 2 mu2) (nm : ℕ × ℕ) :
    symCross F F nm = energy F nm := by
  unfold symCross energy
  refine tsum_congr fun i ↦ ?_
  rw [mul_comm, Complex.mul_conj, Complex.normSq_eq_norm_sq, Complex.ofReal_re]

lemma symCross_comm (F G : Lp ℂ 2 mu2) (nm : ℕ × ℕ) :
    symCross F G nm = symCross G F nm := by
  unfold symCross
  refine tsum_congr fun i ↦ ?_
  have h : conj (conj ⟪hvec2 i, F⟫_ℂ * ⟪hvec2 i, G⟫_ℂ) =
      conj ⟪hvec2 i, G⟫_ℂ * ⟪hvec2 i, F⟫_ℂ := by
    rw [map_mul, Complex.conj_conj, mul_comm]
  rw [← h, Complex.conj_re]

private lemma summable_norm_inner_mul (F G : Lp ℂ 2 mu2) :
    Summable (fun i : Idx2 ↦ ‖⟪hvec2 i, F⟫_ℂ‖ * ‖⟪hvec2 i, G⟫_ℂ‖) ∧
      ∑' i : Idx2, ‖⟪hvec2 i, F⟫_ℂ‖ * ‖⟪hvec2 i, G⟫_ℂ‖ ≤ ‖F‖ * ‖G‖ := by
  have hfin : ∀ s : Finset Idx2,
      ∑ i ∈ s, ‖⟪hvec2 i, F⟫_ℂ‖ * ‖⟪hvec2 i, G⟫_ℂ‖ ≤ ‖F‖ * ‖G‖ := by
    intro s
    have hcs := Finset.sum_mul_sq_le_sq_mul_sq s
      (fun i ↦ ‖⟪hvec2 i, F⟫_ℂ‖) (fun i ↦ ‖⟪hvec2 i, G⟫_ℂ‖)
    have hF_le : ∑ i ∈ s, ‖⟪hvec2 i, F⟫_ℂ‖ ^ 2 ≤ ‖F‖ ^ 2 := by
      simpa only [hermiteBasis2_apply] using
        hermiteBasis2.orthonormal.sum_inner_products_le (s := s) F
    have hG_le : ∑ i ∈ s, ‖⟪hvec2 i, G⟫_ℂ‖ ^ 2 ≤ ‖G‖ ^ 2 := by
      simpa only [hermiteBasis2_apply] using
        hermiteBasis2.orthonormal.sum_inner_products_le (s := s) G
    have hsq : (∑ i ∈ s, ‖⟪hvec2 i, F⟫_ℂ‖ * ‖⟪hvec2 i, G⟫_ℂ‖) ^ 2 ≤ (‖F‖ * ‖G‖) ^ 2 := by
      calc (∑ i ∈ s, ‖⟪hvec2 i, F⟫_ℂ‖ * ‖⟪hvec2 i, G⟫_ℂ‖) ^ 2
          ≤ (∑ i ∈ s, ‖⟪hvec2 i, F⟫_ℂ‖ ^ 2) * (∑ i ∈ s, ‖⟪hvec2 i, G⟫_ℂ‖ ^ 2) := hcs
        _ ≤ ‖F‖ ^ 2 * ‖G‖ ^ 2 :=
            mul_le_mul hF_le hG_le (Finset.sum_nonneg fun _ _ ↦ sq_nonneg _) (sq_nonneg _)
        _ = (‖F‖ * ‖G‖) ^ 2 := (mul_pow _ _ 2).symm
    exact (pow_le_pow_iff_left₀
      (Finset.sum_nonneg fun _ _ ↦ mul_nonneg (norm_nonneg _) (norm_nonneg _))
      (mul_nonneg (norm_nonneg _) (norm_nonneg _)) (by norm_num)).1 hsq
  have hsum : Summable (fun i : Idx2 ↦ ‖⟪hvec2 i, F⟫_ℂ‖ * ‖⟪hvec2 i, G⟫_ℂ‖) :=
    summable_of_sum_le (fun _ ↦ mul_nonneg (norm_nonneg _) (norm_nonneg _)) hfin
  exact ⟨hsum, Real.tsum_le_of_sum_le (fun _ ↦ mul_nonneg (norm_nonneg _) (norm_nonneg _)) hfin⟩

theorem summable_abs_symCross (F G : Lp ℂ 2 mu2) :
    Summable (fun nm : ℕ × ℕ ↦ |symCross F G nm|) ∧
      ∑' nm : ℕ × ℕ, |symCross F G nm| ≤ ‖F‖ * ‖G‖ := by
  obtain ⟨hsum, htot⟩ := summable_norm_inner_mul F G
  have hfib_hasSum := hsum.hasSum.tsum_fiberwise bideg
  have hmaj : ∀ nm : ℕ × ℕ, |symCross F G nm| ≤
      ∑' i : bideg ⁻¹' {nm}, ‖⟪hvec2 i, F⟫_ℂ‖ * ‖⟪hvec2 i, G⟫_ℂ‖ := by
    intro nm
    have hsub : Summable (fun i : bideg ⁻¹' {nm} ↦ ‖⟪hvec2 i, F⟫_ℂ‖ * ‖⟪hvec2 i, G⟫_ℂ‖) :=
      hsum.subtype _
    have hpt : ∀ i : bideg ⁻¹' {nm},
        |(conj ⟪hvec2 i, F⟫_ℂ * ⟪hvec2 i, G⟫_ℂ).re| ≤
          ‖⟪hvec2 i, F⟫_ℂ‖ * ‖⟪hvec2 i, G⟫_ℂ‖ := fun i ↦
      (Complex.abs_re_le_norm _).trans_eq (by rw [norm_mul, Complex.norm_conj])
    have hre_sum : Summable (fun i : bideg ⁻¹' {nm} ↦
        (conj ⟪hvec2 i, F⟫_ℂ * ⟪hvec2 i, G⟫_ℂ).re) :=
      Summable.of_norm (Summable.of_nonneg_of_le (fun _ ↦ abs_nonneg _) hpt hsub)
    refine (norm_tsum_le_tsum_norm hre_sum.norm).trans ?_
    exact hre_sum.norm.tsum_le_tsum hpt hsub
  have hs_sym : Summable (fun nm ↦ |symCross F G nm|) :=
    Summable.of_nonneg_of_le (fun _ ↦ abs_nonneg _) hmaj hfib_hasSum.summable
  refine ⟨hs_sym, ?_⟩
  exact (hs_sym.tsum_le_tsum hmaj hfib_hasSum.summable).trans (hfib_hasSum.tsum_eq.le.trans htot)

theorem summable_abs_polyCross (S F : Lp ℂ 2 mu2) :
    Summable (fun nm : ℕ × ℕ ↦ |polyCross S F nm|) ∧
      ∑' nm : ℕ × ℕ, |polyCross S F nm| ≤ 2 * (‖S‖ * ‖F‖) + ‖S‖ ^ 2 := by
  obtain ⟨hs1, hle1⟩ := summable_abs_symCross S F
  have hs2 := (hasSum_energy_bideg S).summable
  have hmaj_sum : Summable (fun nm ↦ 2 * |symCross S F nm| + energy S nm) :=
    (hs1.mul_left 2).add hs2
  have hpt : ∀ nm, |polyCross S F nm| ≤ 2 * |symCross S F nm| + energy S nm := fun nm ↦ by
    unfold polyCross
    refine (abs_sub_le (2 * symCross S F nm) 0 (energy S nm)).trans ?_
    simp only [sub_zero, zero_sub, abs_neg, abs_mul, Nat.abs_ofNat,
      abs_of_nonneg (energy_nonneg S nm), le_rfl]
  have hs_pc : Summable (fun nm ↦ |polyCross S F nm|) :=
    Summable.of_nonneg_of_le (fun _ ↦ abs_nonneg _) hpt hmaj_sum
  refine ⟨hs_pc, ?_⟩
  calc ∑' nm, |polyCross S F nm|
      ≤ ∑' nm, (2 * |symCross S F nm| + energy S nm) := hs_pc.tsum_le_tsum hpt hmaj_sum
    _ = 2 * (∑' nm, |symCross S F nm|) + ∑' nm, energy S nm := by
        rw [(hs1.mul_left 2).tsum_add hs2, tsum_mul_left]
    _ ≤ 2 * (‖S‖ * ‖F‖) + ‖S‖ ^ 2 :=
        add_le_add (mul_le_mul_of_nonneg_left hle1 zero_le_two) (hasSum_energy_bideg S).tsum_eq.le

theorem energy_add_eq_polyCross (R S : Lp ℂ 2 mu2) (nm : ℕ × ℕ) :
    energy (R + S) nm = energy R nm + polyCross S (R + S) nm := by
  obtain ⟨hsum_RS, _⟩ := summable_norm_inner_mul S (R + S)
  have hsub_RS : Summable (fun i : bideg ⁻¹' {nm} ↦
      ‖⟪hvec2 i, S⟫_ℂ‖ * ‖⟪hvec2 i, R + S⟫_ℂ‖) :=
    hsum_RS.comp_injective Subtype.val_injective
  have hs_re : Summable (fun i : bideg ⁻¹' {nm} ↦
      (conj ⟪hvec2 i, S⟫_ℂ * ⟪hvec2 i, R + S⟫_ℂ).re) :=
    Summable.of_norm (Summable.of_nonneg_of_le (fun _ ↦ abs_nonneg _)
      (fun i ↦ (Complex.abs_re_le_norm _).trans_eq (by rw [norm_mul, Complex.norm_conj]))
      hsub_RS)
  have hs_R : Summable (fun i : bideg ⁻¹' {nm} ↦ ‖⟪hvec2 i, R⟫_ℂ‖ ^ 2) :=
    (hasSum_energy2 R).summable.comp_injective Subtype.val_injective
  have hs_S : Summable (fun i : bideg ⁻¹' {nm} ↦ ‖⟪hvec2 i, S⟫_ℂ‖ ^ 2) :=
    (hasSum_energy2 S).summable.comp_injective Subtype.val_injective
  simp only [energy, polyCross, symCross]
  rw [← tsum_mul_left, ← (hs_re.mul_left 2).tsum_sub hs_S,
    ← hs_R.tsum_add ((hs_re.mul_left 2).sub hs_S)]
  refine tsum_congr fun i ↦ ?_
  rw [inner_add_right]
  set r : ℂ := ⟪hvec2 i, R⟫_ℂ
  set s : ℂ := ⟪hvec2 i, S⟫_ℂ
  rw [← Complex.normSq_eq_norm_sq, ← Complex.normSq_eq_norm_sq, ← Complex.normSq_eq_norm_sq]
  simp only [Complex.normSq_apply, Complex.add_re, Complex.add_im, Complex.mul_re,
    Complex.conj_re, Complex.conj_im]
  ring

theorem bivarKernel_energy_add (P Q : ℝ[X]) (hP : l1 P ≤ 1) (hQ : l1 Q ≤ 1)
    (R S : Lp ℂ 2 mu2) (j : ℕ) :
    bivarKernel P Q (energy (R + S)) j =
      bivarKernel P Q (energy R) j + bivarKernel P Q (polyCross S (R + S)) j := by
  have hbd : ∀ {μ : ℕ × ℕ → ℝ}, Summable (fun p ↦ |μ p|) →
      Summable (fun p ↦ μ p * (termOf P Q p).coeff j) := fun {μ} hμ ↦
    Summable.of_norm (Summable.of_nonneg_of_le (fun _ ↦ abs_nonneg _)
      (fun p ↦ by
        rw [Real.norm_eq_abs, abs_mul]
        exact mul_le_of_le_one_right (abs_nonneg _)
          ((abs_coeff_le_l1 _ j).trans (l1_termOf_le_one hP hQ p))) hμ)
  have hsR := hbd (summable_abs_energy R)
  have hsPC := hbd (summable_abs_polyCross S (R + S)).1
  unfold bivarKernel
  simp_rw [energy_add_eq_polyCross R S, add_mul]
  exact hsR.tsum_add hsPC

lemma symCross_eq_zero_of_even {F G : Lp ℂ 2 mu2} (hF : ChargeOne F)
    {nm : ℕ × ℕ} (he : (nm.1 + nm.2) % 2 = 0) :
    symCross F G nm = 0 := by
  unfold symCross
  have h0 : ∀ i : bideg ⁻¹' {nm}, (conj ⟪hvec2 i, F⟫_ℂ * ⟪hvec2 i, G⟫_ℂ).re = 0 := fun i ↦ by
    have hb : bideg i.1 = nm := i.2
    have hi : i.1.1.1 + i.1.2.1 ≠ i.1.1.2 + i.1.2.2 + 1 := by
      intro h; rw [← hb] at he; simp only [bideg] at he; omega
    rw [hF i.1 hi]; simp
  simp_rw [h0, tsum_zero]

lemma polyCross_eq_zero_of_even {S F : Lp ℂ 2 mu2} (hS : ChargeOne S)
    {nm : ℕ × ℕ} (he : (nm.1 + nm.2) % 2 = 0) :
    polyCross S F nm = 0 := by
  unfold polyCross
  have heS : energy S nm = 0 := by
    rw [← symCross_self]; exact symCross_eq_zero_of_even hS he
  rw [symCross_eq_zero_of_even hS he, heS]; ring

lemma polyCross_eq_zero_of_gt {d : ℕ} {B : ℂ × ℂ → ℂ} (hB : IsPoly2Deg d B)
    (hBL : MemLp B 2 mu2) (F : Lp ℂ 2 mu2) {nm : ℕ × ℕ} (hgt : d < nm.1 + nm.2) :
    polyCross (hBL.toLp B) F nm = 0 := by
  have h0 : ∀ i : bideg ⁻¹' {nm}, ⟪hvec2 i, hBL.toLp B⟫_ℂ = 0 := fun i ↦ by
    have hb : bideg i.1 = nm := i.2
    apply hB.inner_hvec2_eq_zero hBL
    rw [← hb] at hgt
    simp only [bideg] at hgt
    omega
  unfold polyCross symCross energy
  have h1 : ∀ i : bideg ⁻¹' {nm}, (conj ⟪hvec2 i, hBL.toLp B⟫_ℂ * ⟪hvec2 i, F⟫_ℂ).re = 0 :=
    fun i ↦ by rw [h0 i]; simp
  have h2 : ∀ i : bideg ⁻¹' {nm}, ‖⟪hvec2 i, hBL.toLp B⟫_ℂ‖ ^ 2 = 0 :=
    fun i ↦ by rw [h0 i]; simp
  simp_rw [h1, h2, tsum_zero]; ring

/-- Weighted polynomial `ℓ¹` norm `∑_{n ∈ p.support} |p.coeff n| * w^n`. -/
def l1w (w : ℝ) (p : ℝ[X]) : ℝ :=
  p.sum fun k a ↦ |a| * w ^ k

lemma l1w_def (w : ℝ) (p : ℝ[X]) :
    l1w w p = ∑ k ∈ p.support, |p.coeff k| * w ^ k := rfl

lemma l1w_nonneg {w : ℝ} (hw : 0 ≤ w) (p : ℝ[X]) : 0 ≤ l1w w p :=
  Finset.sum_nonneg fun _ _ ↦ mul_nonneg (abs_nonneg _) (pow_nonneg hw _)

@[simp]
lemma l1w_zero (w : ℝ) : l1w w 0 = 0 := by simp [l1w]

lemma l1w_eq_sum_range (w : ℝ) (p : ℝ[X]) {N : ℕ} (hN : p.natDegree < N) :
    l1w w p = ∑ k ∈ range N, |p.coeff k| * w ^ k := by
  rw [l1w_def]
  refine Finset.sum_subset ?_ ?_
  · intro k hk
    exact Finset.mem_range.2 (lt_of_le_of_lt (Polynomial.le_natDegree_of_mem_supp k hk) hN)
  · intro k _ hk
    simp [Polynomial.notMem_support_iff.1 hk]

lemma l1w_add_le {w : ℝ} (hw : 0 ≤ w) (p q : ℝ[X]) :
    l1w w (p + q) ≤ l1w w p + l1w w q := by
  let N := (p + q).natDegree + p.natDegree + q.natDegree + 1
  rw [l1w_eq_sum_range w (p + q) (N := N) (by omega),
    l1w_eq_sum_range w p (N := N) (by omega),
    l1w_eq_sum_range w q (N := N) (by omega), ← Finset.sum_add_distrib]
  refine Finset.sum_le_sum fun k _ ↦ ?_
  rw [Polynomial.coeff_add, ← add_mul]
  exact mul_le_mul_of_nonneg_right (abs_add_le _ _) (pow_nonneg hw _)

lemma l1w_sum_le {ι : Type*} {w : ℝ} (hw : 0 ≤ w) (s : Finset ι) (f : ι → ℝ[X]) :
    l1w w (∑ i ∈ s, f i) ≤ ∑ i ∈ s, l1w w (f i) := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | insert a s ha ih =>
    rw [Finset.sum_insert ha, Finset.sum_insert ha]
    exact (l1w_add_le hw _ _).trans (add_le_add le_rfl ih)

@[simp]
lemma l1w_monomial (w : ℝ) (n : ℕ) (c : ℝ) :
    l1w w (Polynomial.monomial n c) = |c| * w ^ n := by
  simp [l1w, Polynomial.sum_monomial_index]

@[simp]
lemma l1w_X (w : ℝ) : l1w w (Polynomial.X : ℝ[X]) = w := by
  rw [← Polynomial.monomial_one_one_eq_X]; simp

@[simp]
lemma l1w_one (w : ℝ) : l1w w (1 : ℝ[X]) = 1 := by
  have h1 : (1 : ℝ[X]) = Polynomial.monomial 0 1 := by simp
  rw [h1, l1w_monomial]; simp

lemma l1w_mul_le {w : ℝ} (hw : 0 ≤ w) (p q : ℝ[X]) :
    l1w w (p * q) ≤ l1w w p * l1w w q := by
  calc l1w w (p * q)
      = l1w w (∑ i ∈ p.support, ∑ j ∈ q.support,
          Polynomial.monomial (i + j) (p.coeff i * q.coeff j)) := by
        rw [Polynomial.mul_eq_sum_sum]; rfl
    _ ≤ ∑ i ∈ p.support, ∑ j ∈ q.support, |p.coeff i * q.coeff j| * w ^ (i + j) :=
        (l1w_sum_le hw _ _).trans (Finset.sum_le_sum fun _ _ ↦
          (l1w_sum_le hw _ _).trans (Finset.sum_le_sum fun _ _ ↦ by rw [l1w_monomial]))
    _ = l1w w p * l1w w q := by
        rw [l1w_def, l1w_def, Finset.sum_mul_sum]
        refine Finset.sum_congr rfl fun i _ ↦ Finset.sum_congr rfl fun j _ ↦ ?_
        rw [abs_mul, pow_add]; ring

lemma l1w_pow_le {w : ℝ} (hw : 0 ≤ w) (p : ℝ[X]) (n : ℕ) :
    l1w w (p ^ n) ≤ (l1w w p) ^ n := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [pow_succ, pow_succ]
    exact (l1w_mul_le hw _ _).trans (mul_le_mul_of_nonneg_right ih (l1w_nonneg hw p))

/-- For odd total degree `(p.1 + p.2) % 2 = 1`, `r * l1w (r²) (termOf P Q p) ≤ b ^ d` whenever
`1 ≤ b`, `0 ≤ r`, `r * l1w (r²) P ≤ b`, `r * l1w (r²) Q ≤ b`, and `p.1 + p.2 ≤ d`. -/
lemma mul_l1w_termOf_le {P Q : ℝ[X]} {r b : ℝ} (hr : 0 ≤ r) (hb1 : 1 ≤ b)
    (hP : r * l1w (r ^ 2) P ≤ b) (hQ : r * l1w (r ^ 2) Q ≤ b)
    {p : ℕ × ℕ} {d : ℕ} (hodd : (p.1 + p.2) % 2 = 1) (hdeg : p.1 + p.2 ≤ d) :
    r * l1w (r ^ 2) (termOf P Q p) ≤ b ^ d := by
  have hw0 : 0 ≤ r ^ 2 := sq_nonneg r
  have hsh : 2 * shiftOf p + 1 = p.1 + p.2 := by
    unfold shiftOf; omega
  have h1 : l1w (r ^ 2) (termOf P Q p) ≤
      (r ^ 2) ^ shiftOf p * ((l1w (r ^ 2) P) ^ p.1 * (l1w (r ^ 2) Q) ^ p.2) := by
    unfold termOf
    have hX : l1w (r ^ 2) (Polynomial.X ^ shiftOf p : ℝ[X]) ≤ (r ^ 2) ^ shiftOf p := by
      simpa using l1w_pow_le hw0 (Polynomial.X : ℝ[X]) (shiftOf p)
    have hPQ : l1w (r ^ 2) (P ^ p.1 * Q ^ p.2) ≤
        (l1w (r ^ 2) P) ^ p.1 * (l1w (r ^ 2) Q) ^ p.2 :=
      (l1w_mul_le hw0 _ _).trans
        (mul_le_mul (l1w_pow_le hw0 P p.1) (l1w_pow_le hw0 Q p.2)
          (l1w_nonneg hw0 _) (pow_nonneg (l1w_nonneg hw0 P) _))
    exact (l1w_mul_le hw0 _ _).trans
      (mul_le_mul hX hPQ (l1w_nonneg hw0 _) (pow_nonneg hw0 _))
  calc r * l1w (r ^ 2) (termOf P Q p)
      ≤ r * ((r ^ 2) ^ shiftOf p * ((l1w (r ^ 2) P) ^ p.1 * (l1w (r ^ 2) Q) ^ p.2)) :=
        mul_le_mul_of_nonneg_left h1 hr
    _ = r ^ (2 * shiftOf p + 1) * (l1w (r ^ 2) P) ^ p.1 * (l1w (r ^ 2) Q) ^ p.2 := by
        rw [← pow_mul, pow_succ']; ring
    _ = (r * l1w (r ^ 2) P) ^ p.1 * (r * l1w (r ^ 2) Q) ^ p.2 := by
        rw [hsh, pow_add, mul_pow, mul_pow]; ring
    _ ≤ b ^ p.1 * b ^ p.2 :=
        mul_le_mul
          (pow_le_pow_left₀ (mul_nonneg hr (l1w_nonneg hw0 P)) hP p.1)
          (pow_le_pow_left₀ (mul_nonneg hr (l1w_nonneg hw0 Q)) hQ p.2)
          (pow_nonneg (mul_nonneg hr (l1w_nonneg hw0 Q)) _)
          (pow_nonneg (zero_le_one.trans hb1) _)
    _ = b ^ (p.1 + p.2) := (pow_add b p.1 p.2).symm
    _ ≤ b ^ d := pow_le_pow_right₀ hb1 hdeg

/-- **Low-degree polynomial bivariate tail bound** (`projection §3`, `joint-cells §3`):
for any bidegree table `μ` supported on odd total degrees `p.1 + p.2 ≤ d` and any radius `r ≥ 1`,
`∑' n, |bivarKernel P Q μ (n + K)| ≤ (∑' p, |μ p|) * b ^ d * r⁻¹ ^ (2 * K + 1)`. -/
theorem tsum_abs_bivarKernel_deg_le (P Q : ℝ[X]) {μ : ℕ × ℕ → ℝ} {d : ℕ}
    (hpar : ∀ p, (p.1 + p.2) % 2 = 0 → μ p = 0)
    (hdeg : ∀ p, d < p.1 + p.2 → μ p = 0)
    {r b : ℝ} (hr1 : 1 ≤ r) (hb1 : 1 ≤ b)
    (hP : r * l1w (r ^ 2) P ≤ b) (hQ : r * l1w (r ^ 2) Q ≤ b) (K : ℕ) :
    ∑' n, |bivarKernel P Q μ (n + K)| ≤ (∑' p, |μ p|) * b ^ d * r⁻¹ ^ (2 * K + 1) := by
  have hr0 : 0 < r := zero_lt_one.trans_le hr1
  let Dset : Finset (ℕ × ℕ) :=
    (range (d + 1) ×ˢ range (d + 1)).filter fun p ↦ p.1 + p.2 ≤ d
  have hmemD : ∀ p : ℕ × ℕ, p ∉ Dset → μ p = 0 := by
    intro p hp
    apply hdeg p
    by_contra hle
    push Not at hle
    exact hp (Finset.mem_filter.2 ⟨Finset.mem_product.2
      ⟨Finset.mem_range.2 (by omega), Finset.mem_range.2 (by omega)⟩, hle⟩)
  have hbk_eq : ∀ j, bivarKernel P Q μ j = ∑ p ∈ Dset, μ p * (termOf P Q p).coeff j := fun j ↦ by
    unfold bivarKernel
    exact tsum_eq_sum fun p hp ↦ by rw [hmemD p hp, zero_mul]
  have hterm_tail : ∀ (p : ℕ × ℕ) (J : ℕ), p ∈ Dset →
      ∑ n ∈ range J, |μ p * (termOf P Q p).coeff (n + K)| ≤
        |μ p| * b ^ d * r⁻¹ ^ (2 * K + 1) := by
    intro p J hpD
    by_cases hp_even : (p.1 + p.2) % 2 = 0
    · simp [hpar p hp_even]
    · have hp_odd : (p.1 + p.2) % 2 = 1 := by omega
      have hp_le : p.1 + p.2 ≤ d := (Finset.mem_filter.1 hpD).2
      have hpoly := mul_l1w_termOf_le hr0.le hb1 hP hQ hp_odd hp_le
      have hsum_coeff :
          (∑ n ∈ range J, |(termOf P Q p).coeff (n + K)|) * r ^ (2 * K + 1) ≤ b ^ d := by
        let M := max (J + K) ((termOf P Q p).natDegree + 1)
        calc (∑ n ∈ range J, |(termOf P Q p).coeff (n + K)|) * r ^ (2 * K + 1)
            = ∑ n ∈ range J, |(termOf P Q p).coeff (n + K)| * r ^ (2 * K + 1) :=
              Finset.sum_mul _ _ _
          _ ≤ ∑ n ∈ range J, |(termOf P Q p).coeff (n + K)| * r ^ (2 * (n + K) + 1) := by
              refine Finset.sum_le_sum fun n _ ↦ mul_le_mul_of_nonneg_left
                (pow_le_pow_right₀ hr1 (by omega)) (abs_nonneg _)
          _ = r * ∑ n ∈ range J, |(termOf P Q p).coeff (n + K)| * (r ^ 2) ^ (n + K) := by
              rw [Finset.mul_sum]
              refine Finset.sum_congr rfl fun n _ ↦ ?_
              rw [← pow_mul, pow_succ']; ring
          _ ≤ r * ∑ k ∈ range M, |(termOf P Q p).coeff k| * (r ^ 2) ^ k := by
              refine mul_le_mul_of_nonneg_left ?_ hr0.le
              have hinj : ∀ a ∈ range J, ∀ b ∈ range J,
                  (fun n : ℕ ↦ n + K) a = (fun n : ℕ ↦ n + K) b → a = b := by
                intro a _ b _ h; dsimp only at h; omega
              rw [← Finset.sum_image (f := fun k ↦ |(termOf P Q p).coeff k| * (r ^ 2) ^ k) hinj]
              refine Finset.sum_le_sum_of_subset_of_nonneg (fun k hk ↦ ?_)
                (fun _ _ _ ↦ mul_nonneg (abs_nonneg _) (pow_nonneg (sq_nonneg r) _))
              rcases Finset.mem_image.1 hk with ⟨n, hn, rfl⟩
              have hnJ := Finset.mem_range.1 hn
              exact Finset.mem_range.2 (lt_of_lt_of_le (by omega : n + K < J + K) (le_max_left _ _))
          _ = r * l1w (r ^ 2) (termOf P Q p) := by
              rw [l1w_eq_sum_range (r ^ 2) (termOf P Q p) (N := M)
                (lt_of_lt_of_le (Nat.lt_succ_self _) (le_max_right _ _))]
          _ ≤ b ^ d := hpoly
      have hdiv : ∑ n ∈ range J, |(termOf P Q p).coeff (n + K)| ≤ b ^ d * r⁻¹ ^ (2 * K + 1) := by
        have hr_inv : r ^ (2 * K + 1) * r⁻¹ ^ (2 * K + 1) = 1 := by
          rw [← mul_pow, mul_inv_cancel₀ hr0.ne', one_pow]
        have hmul := mul_le_mul_of_nonneg_right hsum_coeff
          (pow_nonneg (inv_nonneg.2 hr0.le) (2 * K + 1))
        rwa [mul_assoc, hr_inv, mul_one] at hmul
      simp_rw [abs_mul]
      rw [← Finset.mul_sum, mul_assoc]
      exact mul_le_mul_of_nonneg_left hdiv (abs_nonneg _)
  refine Real.tsum_le_of_sum_range_le (fun _ ↦ abs_nonneg _) fun J ↦ ?_
  calc ∑ n ∈ range J, |bivarKernel P Q μ (n + K)|
      ≤ ∑ n ∈ range J, ∑ p ∈ Dset, |μ p * (termOf P Q p).coeff (n + K)| := by
        refine Finset.sum_le_sum fun n _ ↦ ?_
        rw [hbk_eq]
        exact Finset.abs_sum_le_sum_abs _ _
    _ = ∑ p ∈ Dset, ∑ n ∈ range J, |μ p * (termOf P Q p).coeff (n + K)| := Finset.sum_comm
    _ ≤ ∑ p ∈ Dset, |μ p| * b ^ d * r⁻¹ ^ (2 * K + 1) :=
        Finset.sum_le_sum fun p hp ↦ hterm_tail p J hp
    _ = (∑ p ∈ Dset, |μ p|) * b ^ d * r⁻¹ ^ (2 * K + 1) := by
        rw [← Finset.sum_mul, ← Finset.sum_mul]
    _ = (∑' p, |μ p|) * b ^ d * r⁻¹ ^ (2 * K + 1) := by
        have hts : (∑' p, |μ p|) = ∑ p ∈ Dset, |μ p| :=
          tsum_eq_sum fun p hp ↦ by rw [hmemD p hp, abs_zero]
        rw [hts]

end

end Grothe.Upper.Weighted
