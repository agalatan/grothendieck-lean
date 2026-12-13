import Grothe.Upper.Weighted.OneCoord

set_option warningAsError true

/-!
# Two-coordinate anisotropic weighted-`L²` Schur and mixed Wick–Schur bounds

For rates `α₁, α₂ > 0`, define the product weighted complex Gaussian measure
`muAlpha2 α₁ α₂ = (muAlpha α₁).prod (muAlpha α₂)` on `ℂ × ℂ` (so `muAlpha2 1 1 = mu2`).

## Main results

- `norm_HholPair_diag_le`: for diagonal cross-covariance `⟨a₁, 0, a₂⟩` satisfying
  `Admissible1 α₁ a₁` and `Admissible1 α₂ a₂`, and arbitrary `F, G ∈ L²(muAlpha2 α₁ α₂)`,
  `‖HholPair F G ⟨a₁, 0, a₂⟩‖ ≤ detCost1 α₁ ‖a₁‖ * detCost1 α₂ ‖a₂‖ * ‖F‖_{α₁,α₂} * ‖G‖_{α₁,α₂}`.
- `sum_norm_wickCoeff1_sq_le`: Bessel's inequality and Gaussian density comparison in the first
  coordinate: for `0 < α₁ ≤ 1`, `0 < α₂`, and any finite set `S` of standard Hermite indices,
  `∑ i ∈ S, ∫ ‖wickCoeff1 i F z₂‖² ∂(muAlpha α₂) ≤ α₁⁻¹ * ∫ ‖F u‖² ∂(muAlpha2 α₁ α₂)`.
- `wick1Pair_matched` and `norm_wick1Pair_le`: mixed standard-Wick (coordinate 1, degree `≤ d`)
  and weighted-Schur (coordinate 2, `Admissible1 α₂ a₂`) correlation bounds, discharging both the
  matched-degree witness condition and the closed-form `M ^ d` polynomial circle estimate.
-/

namespace Grothe.Upper.Weighted

open MeasureTheory ProbabilityTheory Complex Real Finset
open scoped Real ComplexConjugate ENNReal InnerProductSpace

noncomputable section

/-! ### 1. Product weighted measure `muAlpha2` and coordinate permutation on `ℝ⁴` -/

/-- Anisotropic product complex Gaussian measure `muAlpha α₁ ⊗ muAlpha α₂` on `ℂ × ℂ`. -/
def muAlpha2 (α₁ α₂ : ℝ) : Measure (ℂ × ℂ) :=
  (muAlpha α₁).prod (muAlpha α₂)

lemma muAlpha2_one_one : muAlpha2 1 1 = mu2 := by
  simp [muAlpha2, muAlpha_one, mu2]

lemma sFinite_muAlpha (α : ℝ) : SFinite (muAlpha α) := by
  by_cases hα : 0 < α
  · have hprob : IsProbabilityMeasure (muAlpha α) := by
      refine ⟨?_⟩
      rw [muAlpha, Measure.map_apply measurable_toC' MeasurableSet.univ, Set.preimage_univ,
        withDensity_apply _ MeasurableSet.univ, Measure.restrict_univ]
      have hint := integrable_phi1_sq (half_pos hα)
      rw [← ofReal_integral_eq_lintegral_ofReal hint
        (Filter.Eventually.of_forall fun _ ↦ sq_nonneg _),
        integral_phi1_sq (half_pos hα), ENNReal.ofReal_one]
    infer_instance
  · have h0 : ∀ p : ℝ × ℝ, phi1 (α / 2) p ^ 2 = 0 := fun p ↦ by
      have hle : α / 2 / π ≤ 0 := div_nonpos_of_nonpos_of_nonneg (by linarith) Real.pi_pos.le
      simp [phi1, Real.sqrt_eq_zero_of_nonpos hle]
    have hzero : muAlpha α = 0 := by simp [muAlpha, h0]
    rw [hzero]; infer_instance

instance (α : ℝ) : SFinite (muAlpha α) := sFinite_muAlpha α

abbrev V4 := (ℝ × ℝ) × (ℝ × ℝ)

def toC2Pair (Y : V4) : ℂ × ℂ := (toC' Y.1, toC' Y.2)

@[fun_prop]
lemma measurable_toC2Pair : Measurable toC2Pair :=
  (measurable_toC'.comp measurable_fst).prodMk (measurable_toC'.comp measurable_snd)

lemma muAlpha2_eq_map_withDensity (α₁ α₂ : ℝ) :
    muAlpha2 α₁ α₂ =
      ((volume : Measure V4).withDensity fun Y ↦
        ENNReal.ofReal (phi1 (α₁ / 2) Y.1 ^ 2 * phi1 (α₂ / 2) Y.2 ^ 2)).map toC2Pair := by
  have hm1 : Measurable fun p : ℝ × ℝ ↦ ENNReal.ofReal (phi1 (α₁ / 2) p ^ 2) :=
    ((measurable_phi1 (α₁ / 2)).pow_const 2).ennreal_ofReal
  have hm2 : Measurable fun p : ℝ × ℝ ↦ ENNReal.ofReal (phi1 (α₂ / 2) p ^ 2) :=
    ((measurable_phi1 (α₂ / 2)).pow_const 2).ennreal_ofReal
  have hwd1 : SFinite ((volume : Measure (ℝ × ℝ)).withDensity
      fun p ↦ ENNReal.ofReal (phi1 (α₁ / 2) p ^ 2)) := inferInstance
  have hwd2 : SFinite ((volume : Measure (ℝ × ℝ)).withDensity
      fun p ↦ ENNReal.ofReal (phi1 (α₂ / 2) p ^ 2)) := inferInstance
  unfold muAlpha2 muAlpha
  have hpair : toC2Pair = Prod.map toC' toC' := rfl
  rw [hpair, Measure.map_prod_map _ _ measurable_toC' measurable_toC',
    MeasureTheory.prod_withDensity hm1 hm2, ← Measure.volume_eq_prod]
  congr 1
  congr 1; funext Y
  exact (ENNReal.ofReal_mul (sq_nonneg _)).symm

lemma integral_muAlpha2_eq_phi {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {α₁ α₂ : ℝ} {F : ℂ × ℂ → E} (hFm : AEStronglyMeasurable F (muAlpha2 α₁ α₂)) :
    ∫ u, F u ∂(muAlpha2 α₁ α₂) =
      ∫ Y : V4, (phi1 (α₁ / 2) Y.1 ^ 2 * phi1 (α₂ / 2) Y.2 ^ 2) • F (toC2Pair Y) := by
  have hm_wd : Measurable fun Y : V4 ↦
      ENNReal.ofReal (phi1 (α₁ / 2) Y.1 ^ 2 * phi1 (α₂ / 2) Y.2 ^ 2) :=
    ((((measurable_phi1 (α₁ / 2)).comp measurable_fst).pow_const 2).mul
      (((measurable_phi1 (α₂ / 2)).comp measurable_snd).pow_const 2)).ennreal_ofReal
  have hlt : ∀ᵐ Y : V4, ENNReal.ofReal (phi1 (α₁ / 2) Y.1 ^ 2 * phi1 (α₂ / 2) Y.2 ^ 2) < ⊤ :=
    Filter.Eventually.of_forall fun _ ↦ ENNReal.ofReal_lt_top
  rw [muAlpha2_eq_map_withDensity] at hFm ⊢
  rw [integral_map measurable_toC2Pair.aemeasurable hFm,
    integral_withDensity_eq_integral_toReal_smul hm_wd hlt]
  refine integral_congr_ae (Filter.Eventually.of_forall fun Y ↦ ?_)
  dsimp only
  rw [ENNReal.toReal_ofReal (mul_nonneg (sq_nonneg _) (sq_nonneg _))]

lemma integrable_muAlpha2_iff {α₁ α₂ : ℝ} {F : ℂ × ℂ → ℝ} (hFm : Measurable F) :
    Integrable F (muAlpha2 α₁ α₂) ↔
      Integrable (fun Y : V4 ↦
        (phi1 (α₁ / 2) Y.1 ^ 2 * phi1 (α₂ / 2) Y.2 ^ 2) * F (toC2Pair Y)) := by
  have hm_wd : Measurable fun Y : V4 ↦
      ENNReal.ofReal (phi1 (α₁ / 2) Y.1 ^ 2 * phi1 (α₂ / 2) Y.2 ^ 2) :=
    ((((measurable_phi1 (α₁ / 2)).comp measurable_fst).pow_const 2).mul
      (((measurable_phi1 (α₂ / 2)).comp measurable_snd).pow_const 2)).ennreal_ofReal
  have hlt : ∀ᵐ Y : V4, ENNReal.ofReal (phi1 (α₁ / 2) Y.1 ^ 2 * phi1 (α₂ / 2) Y.2 ^ 2) < ⊤ :=
    Filter.Eventually.of_forall fun _ ↦ ENNReal.ofReal_lt_top
  rw [muAlpha2_eq_map_withDensity,
    integrable_map_measure hFm.aestronglyMeasurable measurable_toC2Pair.aemeasurable,
    integrable_withDensity_iff_integrable_smul' hm_wd hlt]
  refine integrable_congr (Filter.Eventually.of_forall fun Y ↦ ?_)
  dsimp only [Function.comp_apply]
  rw [ENNReal.toReal_ofReal (mul_nonneg (sq_nonneg _) (sq_nonneg _)), smul_eq_mul]

/-- Coordinate transposition `(x, ξ) ↦ ((x.1, ξ.1), (x.2, ξ.2))` matching `toC2 x ξ` with
`toC2Pair ((x.1, ξ.1), (x.2, ξ.2))`. -/
def splitC2 (q : V4) : V4 :=
  ((q.1.1, q.2.1), (q.1.2, q.2.2))

lemma splitC2_involutive (q : V4) : splitC2 (splitC2 q) = q := rfl

lemma toC2_splitC2 (q : V4) : toC2 (splitC2 q).1 (splitC2 q).2 = toC2Pair q := rfl

@[fun_prop]
lemma measurable_splitC2 : Measurable splitC2 := by
  unfold splitC2; fun_prop

lemma measurePreserving_splitC2 :
    MeasurePreserving splitC2 (volume : Measure V4) (volume : Measure V4) := by
  have hvol : (volume : Measure V4) =
      ((volume : Measure ℝ).prod volume).prod ((volume : Measure ℝ).prod volume) := by
    rw [Measure.volume_eq_prod, Measure.volume_eq_prod]
  rw [hvol]
  let μ := (volume : Measure ℝ)
  have h1 := measurePreserving_prodAssoc μ μ (μ.prod μ)
  have h2 := measurePreserving_prodAssoc μ μ μ
  have hsw := (Measure.measurePreserving_swap (μ := μ) (ν := μ)).prod (MeasurePreserving.id μ)
  have inner := (h2.comp hsw).comp h2.symm
  have h3 := (MeasurePreserving.id μ).prod inner
  have h4 := measurePreserving_prodAssoc μ μ (μ.prod μ)
  convert (h4.symm.comp h3).comp h1 using 1; ext _ <;> rfl

/-! ### 2. Factorization of `kHol ⟨a₁, 0, a₂⟩` and anisotropic `L*L` bound -/

lemma kHol_diag_splitC2 {a₁ a₂ : ℂ} (ha₁ : 1 - a₁ ^ 2 ≠ 0) (ha₂ : 1 - a₂ ^ 2 ≠ 0)
    (X Y : V4) :
    kHol ⟨a₁, 0, a₂⟩ (splitC2 X).1 (splitC2 X).2 (splitC2 Y).1 (splitC2 Y).2 =
      kHol1 a₁ X.1 Y.1 * kHol1 a₂ X.2 Y.2 := by
  have hdet : (⟨a₁, 0, a₂⟩ : Sym2C).detIm = (1 - a₁ ^ 2) * (1 - a₂ ^ 2) := by
    simp [Sym2C.detIm, Sym2C.sq]; ring
  have hA_a : (⟨a₁, 0, a₂⟩ : Sym2C).Amat.a = A1 a₁ := by
    simp only [Sym2C.Amat, hdet, Sym2C.sq, A1]
    field_simp [ha₁, ha₂]; ring
  have hA_b : (⟨a₁, 0, a₂⟩ : Sym2C).Amat.b = 0 := by
    simp [Sym2C.Amat, Sym2C.sq]
  have hA_c : (⟨a₁, 0, a₂⟩ : Sym2C).Amat.c = A1 a₂ := by
    simp only [Sym2C.Amat, hdet, Sym2C.sq, A1]
    field_simp [ha₁, ha₂]; ring
  have hC_a : (⟨a₁, 0, a₂⟩ : Sym2C).Cmat.a = C1 a₁ := by
    simp [Sym2C.Cmat, hA_a, hA_b, C1, A1]
  have hC_b : (⟨a₁, 0, a₂⟩ : Sym2C).Cmat.b = 0 := by
    simp [Sym2C.Cmat, hA_b]
  have hC_c : (⟨a₁, 0, a₂⟩ : Sym2C).Cmat.c = C1 a₂ := by
    simp [Sym2C.Cmat, hA_b, hA_c, C1, A1]
  simp only [kHol, kExp, Sym2C.form, hdet, hA_a, hA_b, hA_c, hC_a, hC_b, hC_c,
    kHol1, kExp1, splitC2]
  have hπ : (π : ℂ) ≠ 0 := by exact_mod_cast Real.pi_ne_zero
  have hexp :
      (-(A1 a₁ * ↑X.1.1 * ↑X.1.1 + 0 * (↑X.1.1 * ↑X.2.1 + ↑X.2.1 * ↑X.1.1) +
            A1 a₂ * ↑X.2.1 * ↑X.2.1) / 2 -
          (A1 a₁ * ↑Y.1.1 * ↑Y.1.1 + 0 * (↑Y.1.1 * ↑Y.2.1 + ↑Y.2.1 * ↑Y.1.1) +
            A1 a₂ * ↑Y.2.1 * ↑Y.2.1) / 2 +
          (C1 a₁ * ↑X.1.1 * ↑Y.1.1 + 0 * (↑X.1.1 * ↑Y.2.1 + ↑X.2.1 * ↑Y.1.1) +
            C1 a₂ * ↑X.2.1 * ↑Y.2.1)) +
        (-(A1 a₁ * ↑X.1.2 * ↑X.1.2 + 0 * (↑X.1.2 * ↑X.2.2 + ↑X.2.2 * ↑X.1.2) +
            A1 a₂ * ↑X.2.2 * ↑X.2.2) / 2 -
          (A1 a₁ * ↑Y.1.2 * ↑Y.1.2 + 0 * (↑Y.1.2 * ↑Y.2.2 + ↑Y.2.2 * ↑Y.1.2) +
            A1 a₂ * ↑Y.2.2 * ↑Y.2.2) / 2 +
          (C1 a₁ * ↑X.1.2 * ↑Y.1.2 + 0 * (↑X.1.2 * ↑Y.2.2 + ↑X.2.2 * ↑Y.1.2) +
            C1 a₂ * ↑X.2.2 * ↑Y.2.2)) =
      ((-A1 a₁ * ↑(X.1.1 ^ 2 + Y.1.1 ^ 2) / 2 + C1 a₁ * ↑(X.1.1 * Y.1.1)) +
        (-A1 a₁ * ↑(X.1.2 ^ 2 + Y.1.2 ^ 2) / 2 + C1 a₁ * ↑(X.1.2 * Y.1.2))) +
      ((-A1 a₂ * ↑(X.2.1 ^ 2 + Y.2.1 ^ 2) / 2 + C1 a₂ * ↑(X.2.1 * Y.2.1)) +
        (-A1 a₂ * ↑(X.2.2 ^ 2 + Y.2.2 ^ 2) / 2 + C1 a₂ * ↑(X.2.2 * Y.2.2))) := by
    push_cast; ring
  rw [hexp, Complex.exp_add]
  push_cast
  field_simp [hπ, ha₁, ha₂]

def gw2 (j₁ j₂ : ℝ) (G : ℂ × ℂ → ℂ) (Y : V4) : ℂ :=
  G (toC2Pair Y) * ((phi1 j₁ Y.1 * phi1 j₂ Y.2 : ℝ) : ℂ)

def L4d (a₁ a₂ : ℂ) (j₁ j₂ : ℝ) (X Y : V4) : ℂ :=
  L2 a₁ j₁ X.1 Y.1 * L2 a₂ j₂ X.2 Y.2

lemma HholPair_diag_eq {a₁ a₂ : ℂ} (ha₁ : 1 - a₁ ^ 2 ≠ 0) (ha₂ : 1 - a₂ ^ 2 ≠ 0)
    {j₁ j₂ : ℝ} (hj₁ : 0 < j₁) (hj₂ : 0 < j₂) (F G : ℂ × ℂ → ℂ) :
    HholPair F G ⟨a₁, 0, a₂⟩ =
      ∫ q : V4 × V4,
        conj (gw2 j₁ j₂ F q.1) * (L4d a₁ a₂ j₁ j₂ q.1 q.2 * gw2 j₁ j₂ G q.2) := by
  have hmp : MeasurePreserving (Prod.map splitC2 splitC2)
      (volume : Measure (V4 × V4)) (volume : Measure (V4 × V4)) := by
    rw [Measure.volume_eq_prod]
    exact measurePreserving_splitC2.prod measurePreserving_splitC2
  unfold HholPair
  change ∫ q : V4 × V4,
      conj (F (toC2 q.1.1 q.1.2)) * G (toC2 q.2.1 q.2.2) *
        kHol ⟨a₁, 0, a₂⟩ q.1.1 q.1.2 q.2.1 q.2.2 = _
  have hm_map : Measurable (Prod.map splitC2 splitC2) :=
    (measurable_splitC2.comp measurable_fst).prodMk (measurable_splitC2.comp measurable_snd)
  let e : V4 × V4 ≃ᵐ V4 × V4 :=
    { toFun := Prod.map splitC2 splitC2
      invFun := Prod.map splitC2 splitC2
      left_inv := fun q ↦ Prod.ext (splitC2_involutive q.1) (splitC2_involutive q.2)
      right_inv := fun q ↦ Prod.ext (splitC2_involutive q.1) (splitC2_involutive q.2)
      measurable_toFun := hm_map
      measurable_invFun := hm_map }
  have hmp_e : MeasurePreserving e volume volume := hmp
  rw [← hmp_e.integral_comp e.measurableEmbedding]
  refine congrArg (integral _) (funext fun q ↦ ?_)
  change conj (F (toC2 (splitC2 q.1).1 (splitC2 q.1).2)) *
      G (toC2 (splitC2 q.2).1 (splitC2 q.2).2) *
      kHol ⟨a₁, 0, a₂⟩ (splitC2 q.1).1 (splitC2 q.1).2 (splitC2 q.2).1 (splitC2 q.2).2 = _
  rw [toC2_splitC2, toC2_splitC2, kHol_diag_splitC2 ha₁ ha₂ q.1 q.2,
    kHol1_eq a₁ hj₁ q.1.1 q.2.1, kHol1_eq a₂ hj₂ q.1.2 q.2.2]
  simp only [gw2, L4d, map_mul, Complex.conj_ofReal]
  push_cast; ring

lemma norm_M4d {a₁ a₂ : ℂ} {j₁ j₂ : ℝ} (hZ₁ : 0 < Z1 a₁ j₁) (hZ₂ : 0 < Z1 a₂ j₂)
    (Y Y' : V4) :
    ‖∫ X : V4, conj (L4d a₁ a₂ j₁ j₂ X Y) * L4d a₁ a₂ j₁ j₂ X Y'‖ =
      (‖cst1 a₁ j₁‖ ^ 2 * (P1s a₁ j₁ Y.1.1 Y'.1.1 * P1s a₁ j₁ Y.1.2 Y'.1.2)) *
        (‖cst1 a₂ j₂‖ ^ 2 * (P1s a₂ j₂ Y.2.1 Y'.2.1 * P1s a₂ j₂ Y.2.2 Y'.2.2)) := by
  have he : ∀ X : V4, conj (L4d a₁ a₂ j₁ j₂ X Y) * L4d a₁ a₂ j₁ j₂ X Y' =
      (conj (L2 a₁ j₁ X.1 Y.1) * L2 a₁ j₁ X.1 Y'.1) *
        (conj (L2 a₂ j₂ X.2 Y.2) * L2 a₂ j₂ X.2 Y'.2) := fun X ↦ by
    simp only [L4d, map_mul]; ring
  simp_rw [he]
  rw [Measure.volume_eq_prod,
    integral_prod_mul (fun x₁ : ℝ × ℝ ↦ conj (L2 a₁ j₁ x₁ Y.1) * L2 a₁ j₁ x₁ Y'.1)
      (fun x₂ : ℝ × ℝ ↦ conj (L2 a₂ j₂ x₂ Y.2) * L2 a₂ j₂ x₂ Y'.2),
    norm_mul, norm_M2 a₁ hZ₁, norm_M2 a₂ hZ₂]

lemma integrable_tri_diag {a₁ a₂ : ℂ} {j₁ j₂ : ℝ}
    (hZ₁ : 0 < Z1 a₁ j₁) (hT₁ : 0 < T1 a₁ j₁)
    (hZ₂ : 0 < Z1 a₂ j₂) (hT₂ : 0 < T1 a₂ j₂)
    {G : ℂ × ℂ → ℂ} (hGm : Measurable G)
    (hG2 : Integrable (fun Y : V4 ↦ ‖gw2 j₁ j₂ G Y‖ ^ 2)) :
    Integrable (LstarL.tri (L4d a₁ a₂ j₁ j₂) (gw2 j₁ j₂ G))
      ((volume : Measure V4).prod ((volume : Measure V4).prod (volume : Measure V4))) := by
  have hgwm : Measurable (gw2 j₁ j₂ G) :=
    (hGm.comp measurable_toC2Pair).mul
      (Complex.measurable_ofReal.comp
        (((measurable_phi1 j₁).comp measurable_fst).mul
          ((measurable_phi1 j₂).comp measurable_snd)))
  have hL4c : Continuous fun p : V4 × V4 ↦ L4d a₁ a₂ j₁ j₂ p.1 p.2 := by
    unfold L4d L2 L1s; fun_prop
  have htrim : Measurable (LstarL.tri (L4d a₁ a₂ j₁ j₂) (gw2 j₁ j₂ G)) := by
    unfold LstarL.tri
    have hm1 : Measurable fun p : V4 × (V4 × V4) ↦
        L4d a₁ a₂ j₁ j₂ p.1 p.2.1 * gw2 j₁ j₂ G p.2.1 :=
      (hL4c.measurable.comp (measurable_fst.prodMk (measurable_fst.comp measurable_snd))).mul
        (hgwm.comp (measurable_fst.comp measurable_snd))
    have hm2 : Measurable fun p : V4 × (V4 × V4) ↦
        L4d a₁ a₂ j₁ j₂ p.1 p.2.2 * gw2 j₁ j₂ G p.2.2 :=
      (hL4c.measurable.comp (measurable_fst.prodMk (measurable_snd.comp measurable_snd))).mul
        (hgwm.comp (measurable_snd.comp measurable_snd))
    exact (Complex.continuous_conj.measurable.comp hm1).mul hm2
  rw [Integrable, and_iff_right htrim.aestronglyMeasurable, HasFiniteIntegral]
  rw [lintegral_prod_symm _ htrim.eNorm.aemeasurable]
  set K₁ : (ℝ × ℝ) → (ℝ × ℝ) → ℝ := fun y y' ↦ Qabs1 a₁ j₁ y.1 y'.1 * Qabs1 a₁ j₁ y.2 y'.2
  set K₂ : (ℝ × ℝ) → (ℝ × ℝ) → ℝ := fun y y' ↦ Qabs1 a₂ j₂ y.1 y'.1 * Qabs1 a₂ j₂ y.2 y'.2
  set K : V4 → V4 → ℝ := fun Y Y' ↦ K₁ Y.1 Y'.1 * K₂ Y.2 Y'.2
  have hK_nonneg : ∀ Y Y', 0 ≤ K Y Y' := fun _ _ ↦
    mul_nonneg (mul_nonneg (Qabs1_nonneg _ _ _ _) (Qabs1_nonneg _ _ _ _))
      (mul_nonneg (Qabs1_nonneg _ _ _ _) (Qabs1_nonneg _ _ _ _))
  have hK_symm : ∀ Y Y', K Y Y' = K Y' Y := fun Y Y' ↦ by
    simp only [K, K₁, K₂, Qabs1]
    congr 1 <;> (congr 1 <;> congr 2 <;> congr 2 <;> ring)
  have hinner_X : ∀ q : V4 × V4,
      (∫⁻ X : V4, ‖LstarL.tri (L4d a₁ a₂ j₁ j₂) (gw2 j₁ j₂ G) (X, q)‖ₑ) =
        ENNReal.ofReal
            ((‖cst1 a₁ j₁‖ ^ 2 * ‖cst1 a₂ j₂‖ ^ 2) * ‖gw2 j₁ j₂ G q.1‖ * ‖gw2 j₁ j₂ G q.2‖) *
          ENNReal.ofReal (K q.1 q.2) := by
    intro q
    have hpt : ∀ X : V4,
        ‖LstarL.tri (L4d a₁ a₂ j₁ j₂) (gw2 j₁ j₂ G) (X, q)‖ₑ =
          ENNReal.ofReal
              ((‖cst1 a₁ j₁‖ ^ 2 * ‖cst1 a₂ j₂‖ ^ 2) * ‖gw2 j₁ j₂ G q.1‖ * ‖gw2 j₁ j₂ G q.2‖) *
            ENNReal.ofReal
              (((‖L1s a₁ j₁ X.1.1 q.1.1.1‖ * ‖L1s a₁ j₁ X.1.1 q.2.1.1‖) *
                  (‖L1s a₁ j₁ X.1.2 q.1.1.2‖ * ‖L1s a₁ j₁ X.1.2 q.2.1.2‖)) *
                ((‖L1s a₂ j₂ X.2.1 q.1.2.1‖ * ‖L1s a₂ j₂ X.2.1 q.2.2.1‖) *
                  (‖L1s a₂ j₂ X.2.2 q.1.2.2‖ * ‖L1s a₂ j₂ X.2.2 q.2.2.2‖))) := by
      intro X
      rw [← ofReal_norm, ← ENNReal.ofReal_mul (by positivity)]
      congr 1
      simp only [LstarL.tri, L4d, L2, norm_mul, Complex.norm_conj]
      ring
    simp_rw [hpt]
    rw [lintegral_const_mul' _ _ ENNReal.ofReal_ne_top]
    congr 1
    have hi11 := integrable_norm_L1s_mul a₁ hZ₁ q.1.1.1 q.2.1.1
    have hi12 := integrable_norm_L1s_mul a₁ hZ₁ q.1.1.2 q.2.1.2
    have hi21 := integrable_norm_L1s_mul a₂ hZ₂ q.1.2.1 q.2.2.1
    have hi22 := integrable_norm_L1s_mul a₂ hZ₂ q.1.2.2 q.2.2.2
    have hip1 : Integrable (fun x₁ : ℝ × ℝ ↦
        (‖L1s a₁ j₁ x₁.1 q.1.1.1‖ * ‖L1s a₁ j₁ x₁.1 q.2.1.1‖) *
          (‖L1s a₁ j₁ x₁.2 q.1.1.2‖ * ‖L1s a₁ j₁ x₁.2 q.2.1.2‖)) := by
      rw [Measure.volume_eq_prod]; exact hi11.mul_prod hi12
    have hip2 : Integrable (fun x₂ : ℝ × ℝ ↦
        (‖L1s a₂ j₂ x₂.1 q.1.2.1‖ * ‖L1s a₂ j₂ x₂.1 q.2.2.1‖) *
          (‖L1s a₂ j₂ x₂.2 q.1.2.2‖ * ‖L1s a₂ j₂ x₂.2 q.2.2.2‖)) := by
      rw [Measure.volume_eq_prod]; exact hi21.mul_prod hi22
    have hip := hip1.mul_prod hip2
    rw [Measure.volume_eq_prod,
      ← ofReal_integral_eq_lintegral_ofReal hip
        (Filter.Eventually.of_forall fun _ ↦ by positivity),
      integral_prod_mul
        (fun x₁ : ℝ × ℝ ↦
          (‖L1s a₁ j₁ x₁.1 q.1.1.1‖ * ‖L1s a₁ j₁ x₁.1 q.2.1.1‖) *
            (‖L1s a₁ j₁ x₁.2 q.1.1.2‖ * ‖L1s a₁ j₁ x₁.2 q.2.1.2‖))
        (fun x₂ : ℝ × ℝ ↦
          (‖L1s a₂ j₂ x₂.1 q.1.2.1‖ * ‖L1s a₂ j₂ x₂.1 q.2.2.1‖) *
            (‖L1s a₂ j₂ x₂.2 q.1.2.2‖ * ‖L1s a₂ j₂ x₂.2 q.2.2.2‖))]
    congr 1
    have hv1 : ∫ x₁ : ℝ × ℝ,
        (‖L1s a₁ j₁ x₁.1 q.1.1.1‖ * ‖L1s a₁ j₁ x₁.1 q.2.1.1‖) *
          (‖L1s a₁ j₁ x₁.2 q.1.1.2‖ * ‖L1s a₁ j₁ x₁.2 q.2.1.2‖) = K₁ q.1.1 q.2.1 := by
      rw [Measure.volume_eq_prod,
        integral_prod_mul (fun u : ℝ ↦ ‖L1s a₁ j₁ u q.1.1.1‖ * ‖L1s a₁ j₁ u q.2.1.1‖)
          (fun u : ℝ ↦ ‖L1s a₁ j₁ u q.1.1.2‖ * ‖L1s a₁ j₁ u q.2.1.2‖),
        integral_norm_L1s_mul a₁ hZ₁, integral_norm_L1s_mul a₁ hZ₁]
    have hv2 : ∫ x₂ : ℝ × ℝ,
        (‖L1s a₂ j₂ x₂.1 q.1.2.1‖ * ‖L1s a₂ j₂ x₂.1 q.2.2.1‖) *
          (‖L1s a₂ j₂ x₂.2 q.1.2.2‖ * ‖L1s a₂ j₂ x₂.2 q.2.2.2‖) = K₂ q.1.2 q.2.2 := by
      rw [Measure.volume_eq_prod,
        integral_prod_mul (fun u : ℝ ↦ ‖L1s a₂ j₂ u q.1.2.1‖ * ‖L1s a₂ j₂ u q.2.2.1‖)
          (fun u : ℝ ↦ ‖L1s a₂ j₂ u q.1.2.2‖ * ‖L1s a₂ j₂ u q.2.2.2‖),
        integral_norm_L1s_mul a₂ hZ₂, integral_norm_L1s_mul a₂ hZ₂]
    rw [hv1, hv2]
  simp_rw [hinner_X]
  set C_row := (2 * π ^ 2 / (Z1 a₁ j₁ * T1 a₁ j₁)) * (2 * π ^ 2 / (Z1 a₂ j₂ * T1 a₂ j₂))
  have hKrow : ∀ Y : V4,
      ∫⁻ Y' : V4, ENNReal.ofReal (K Y Y') ≤ ENNReal.ofReal C_row := by
    intro Y
    have hm11 : Measurable fun v' : ℝ ↦ ENNReal.ofReal (Qabs1 a₁ j₁ Y.1.1 v') :=
      Continuous.measurable (by unfold Qabs1; fun_prop) |>.ennreal_ofReal
    have hm12 : Measurable fun v' : ℝ ↦ ENNReal.ofReal (Qabs1 a₁ j₁ Y.1.2 v') :=
      Continuous.measurable (by unfold Qabs1; fun_prop) |>.ennreal_ofReal
    have hm21 : Measurable fun v' : ℝ ↦ ENNReal.ofReal (Qabs1 a₂ j₂ Y.2.1 v') :=
      Continuous.measurable (by unfold Qabs1; fun_prop) |>.ennreal_ofReal
    have hm22 : Measurable fun v' : ℝ ↦ ENNReal.ofReal (Qabs1 a₂ j₂ Y.2.2 v') :=
      Continuous.measurable (by unfold Qabs1; fun_prop) |>.ennreal_ofReal
    have hmK1 : Measurable fun y₁' : ℝ × ℝ ↦ ENNReal.ofReal (K₁ Y.1 y₁') :=
      Continuous.measurable (by unfold K₁ Qabs1; fun_prop) |>.ennreal_ofReal
    have hmK2 : Measurable fun y₂' : ℝ × ℝ ↦ ENNReal.ofReal (K₂ Y.2 y₂') :=
      Continuous.measurable (by unfold K₂ Qabs1; fun_prop) |>.ennreal_ofReal
    have hsp : ∀ Y' : V4,
        ENNReal.ofReal (K Y Y') = ENNReal.ofReal (K₁ Y.1 Y'.1) * ENNReal.ofReal (K₂ Y.2 Y'.2) :=
      fun Y' ↦ ENNReal.ofReal_mul (mul_nonneg (Qabs1_nonneg _ _ _ _) (Qabs1_nonneg _ _ _ _))
    simp_rw [hsp]
    rw [Measure.volume_eq_prod, lintegral_prod_mul hmK1.aemeasurable hmK2.aemeasurable]
    have hr1 : ∫⁻ y₁' : ℝ × ℝ, ENNReal.ofReal (K₁ Y.1 y₁') ≤
        ENNReal.ofReal (2 * π ^ 2 / (Z1 a₁ j₁ * T1 a₁ j₁)) := by
      have hs1 : ∀ y₁' : ℝ × ℝ, ENNReal.ofReal (K₁ Y.1 y₁') =
          ENNReal.ofReal (Qabs1 a₁ j₁ Y.1.1 y₁'.1) * ENNReal.ofReal (Qabs1 a₁ j₁ Y.1.2 y₁'.2) :=
        fun y₁' ↦ ENNReal.ofReal_mul (Qabs1_nonneg _ _ _ _)
      simp_rw [hs1]
      rw [Measure.volume_eq_prod, lintegral_prod_mul hm11.aemeasurable hm12.aemeasurable]
      refine (mul_le_mul' (lintegral_Qabs1_le a₁ hZ₁ hT₁ Y.1.1)
        (lintegral_Qabs1_le a₁ hZ₁ hT₁ Y.1.2)).trans ?_
      rw [← ENNReal.ofReal_mul (by positivity)]
      refine ENNReal.ofReal_le_ofReal ?_
      have hsq : √(2 / (Z1 a₁ j₁ * T1 a₁ j₁)) * √(2 / (Z1 a₁ j₁ * T1 a₁ j₁)) =
          2 / (Z1 a₁ j₁ * T1 a₁ j₁) := Real.mul_self_sqrt (by positivity)
      have hv : (π * √(2 / (Z1 a₁ j₁ * T1 a₁ j₁))) * (π * √(2 / (Z1 a₁ j₁ * T1 a₁ j₁))) =
          2 * π ^ 2 / (Z1 a₁ j₁ * T1 a₁ j₁) := by
        calc (π * √(2 / (Z1 a₁ j₁ * T1 a₁ j₁))) * (π * √(2 / (Z1 a₁ j₁ * T1 a₁ j₁)))
            = π ^ 2 * (√(2 / (Z1 a₁ j₁ * T1 a₁ j₁)) * √(2 / (Z1 a₁ j₁ * T1 a₁ j₁))) := by ring
          _ = 2 * π ^ 2 / (Z1 a₁ j₁ * T1 a₁ j₁) := by rw [hsq]; ring
      exact hv.le
    have hr2 : ∫⁻ y₂' : ℝ × ℝ, ENNReal.ofReal (K₂ Y.2 y₂') ≤
        ENNReal.ofReal (2 * π ^ 2 / (Z1 a₂ j₂ * T1 a₂ j₂)) := by
      have hs2 : ∀ y₂' : ℝ × ℝ, ENNReal.ofReal (K₂ Y.2 y₂') =
          ENNReal.ofReal (Qabs1 a₂ j₂ Y.2.1 y₂'.1) * ENNReal.ofReal (Qabs1 a₂ j₂ Y.2.2 y₂'.2) :=
        fun y₂' ↦ ENNReal.ofReal_mul (Qabs1_nonneg _ _ _ _)
      simp_rw [hs2]
      rw [Measure.volume_eq_prod, lintegral_prod_mul hm21.aemeasurable hm22.aemeasurable]
      refine (mul_le_mul' (lintegral_Qabs1_le a₂ hZ₂ hT₂ Y.2.1)
        (lintegral_Qabs1_le a₂ hZ₂ hT₂ Y.2.2)).trans ?_
      rw [← ENNReal.ofReal_mul (by positivity)]
      refine ENNReal.ofReal_le_ofReal ?_
      have hsq : √(2 / (Z1 a₂ j₂ * T1 a₂ j₂)) * √(2 / (Z1 a₂ j₂ * T1 a₂ j₂)) =
          2 / (Z1 a₂ j₂ * T1 a₂ j₂) := Real.mul_self_sqrt (by positivity)
      have hv : (π * √(2 / (Z1 a₂ j₂ * T1 a₂ j₂))) * (π * √(2 / (Z1 a₂ j₂ * T1 a₂ j₂))) =
          2 * π ^ 2 / (Z1 a₂ j₂ * T1 a₂ j₂) := by
        calc (π * √(2 / (Z1 a₂ j₂ * T1 a₂ j₂))) * (π * √(2 / (Z1 a₂ j₂ * T1 a₂ j₂)))
            = π ^ 2 * (√(2 / (Z1 a₂ j₂ * T1 a₂ j₂)) * √(2 / (Z1 a₂ j₂ * T1 a₂ j₂))) := by ring
          _ = 2 * π ^ 2 / (Z1 a₂ j₂ * T1 a₂ j₂) := by rw [hsq]; ring
      exact hv.le
    refine (mul_le_mul' hr1 hr2).trans ?_
    rw [← ENNReal.ofReal_mul (by positivity)]
  have hKm : Measurable fun q : V4 × V4 ↦ K q.1 q.2 :=
    Continuous.measurable (by unfold K K₁ K₂ Qabs1; fun_prop)
  set c2 := ‖cst1 a₁ j₁‖ ^ 2 * ‖cst1 a₂ j₂‖ ^ 2
  have hc2 : 0 ≤ c2 := by dsimp only [c2]; positivity
  have hamgm : ∀ q : V4 × V4,
      ENNReal.ofReal (c2 * ‖gw2 j₁ j₂ G q.1‖ * ‖gw2 j₁ j₂ G q.2‖) *
        ENNReal.ofReal (K q.1 q.2) ≤
      ENNReal.ofReal (c2 / 2) *
        (ENNReal.ofReal (‖gw2 j₁ j₂ G q.1‖ ^ 2) * ENNReal.ofReal (K q.1 q.2) +
          ENNReal.ofReal (‖gw2 j₁ j₂ G q.2‖ ^ 2) * ENNReal.ofReal (K q.1 q.2)) := by
    intro q
    have hc2_half : 0 ≤ c2 / 2 := div_nonneg hc2 zero_le_two
    have hK0 : 0 ≤ K q.1 q.2 := hK_nonneg q.1 q.2
    rw [← ENNReal.ofReal_mul (by positivity), ← ENNReal.ofReal_mul (sq_nonneg _),
      ← ENNReal.ofReal_mul (sq_nonneg _),
      ← ENNReal.ofReal_add (mul_nonneg (sq_nonneg _) hK0) (mul_nonneg (sq_nonneg _) hK0),
      ← ENNReal.ofReal_mul hc2_half]
    refine ENNReal.ofReal_le_ofReal ?_
    have h2 : 2 * (‖gw2 j₁ j₂ G q.1‖ * ‖gw2 j₁ j₂ G q.2‖) ≤
        ‖gw2 j₁ j₂ G q.1‖ ^ 2 + ‖gw2 j₁ j₂ G q.2‖ ^ 2 := by
      nlinarith [sq_nonneg (‖gw2 j₁ j₂ G q.1‖ - ‖gw2 j₁ j₂ G q.2‖)]
    nlinarith [mul_nonneg hc2 (hK_nonneg q.1 q.2)]
  refine lt_of_le_of_lt (lintegral_mono hamgm) ?_
  rw [lintegral_const_mul' _ _ ENNReal.ofReal_ne_top]
  refine ENNReal.mul_lt_top ENNReal.ofReal_lt_top ?_
  have hmA : Measurable fun q : V4 × V4 ↦
      ENNReal.ofReal (‖gw2 j₁ j₂ G q.1‖ ^ 2) * ENNReal.ofReal (K q.1 q.2) :=
    ((hgwm.comp measurable_fst).norm.pow_const 2 |>.ennreal_ofReal).mul hKm.ennreal_ofReal
  have hmB : Measurable fun q : V4 × V4 ↦
      ENNReal.ofReal (‖gw2 j₁ j₂ G q.2‖ ^ 2) * ENNReal.ofReal (K q.1 q.2) :=
    ((hgwm.comp measurable_snd).norm.pow_const 2 |>.ennreal_ofReal).mul hKm.ennreal_ofReal
  rw [lintegral_add_left hmA]
  have hltG : ∫⁻ Y : V4, ENNReal.ofReal (‖gw2 j₁ j₂ G Y‖ ^ 2) < ⊤ := by
    have h := hG2.hasFiniteIntegral; rw [HasFiniteIntegral] at h
    refine lt_of_eq_of_lt (lintegral_congr fun Y ↦ ?_) h
    rw [← ofReal_norm, Real.norm_of_nonneg (sq_nonneg _)]
  have h1 : ∫⁻ q : V4 × V4,
      ENNReal.ofReal (‖gw2 j₁ j₂ G q.1‖ ^ 2) * ENNReal.ofReal (K q.1 q.2) < ⊤ := by
    rw [Measure.volume_eq_prod, lintegral_prod _ hmA.aemeasurable]
    calc ∫⁻ Y : V4, ∫⁻ Y' : V4,
          ENNReal.ofReal (‖gw2 j₁ j₂ G Y‖ ^ 2) * ENNReal.ofReal (K Y Y')
        = ∫⁻ Y : V4, ENNReal.ofReal (‖gw2 j₁ j₂ G Y‖ ^ 2) *
            ∫⁻ Y' : V4, ENNReal.ofReal (K Y Y') :=
          lintegral_congr fun _ ↦ lintegral_const_mul' _ _ ENNReal.ofReal_ne_top
      _ ≤ ∫⁻ Y : V4, ENNReal.ofReal (‖gw2 j₁ j₂ G Y‖ ^ 2) * ENNReal.ofReal C_row :=
          lintegral_mono fun Y ↦ mul_le_mul' le_rfl (hKrow Y)
      _ = (∫⁻ Y : V4, ENNReal.ofReal (‖gw2 j₁ j₂ G Y‖ ^ 2)) * ENNReal.ofReal C_row :=
          lintegral_mul_const' _ _ ENNReal.ofReal_ne_top
      _ < ⊤ := ENNReal.mul_lt_top hltG ENNReal.ofReal_lt_top
  have h2 : ∫⁻ q : V4 × V4,
      ENNReal.ofReal (‖gw2 j₁ j₂ G q.2‖ ^ 2) * ENNReal.ofReal (K q.1 q.2) < ⊤ := by
    rw [Measure.volume_eq_prod, lintegral_prod_symm _ hmB.aemeasurable]
    calc ∫⁻ Y' : V4, ∫⁻ Y : V4,
          ENNReal.ofReal (‖gw2 j₁ j₂ G Y'‖ ^ 2) * ENNReal.ofReal (K Y Y')
        = ∫⁻ Y' : V4, ENNReal.ofReal (‖gw2 j₁ j₂ G Y'‖ ^ 2) *
            ∫⁻ Y : V4, ENNReal.ofReal (K Y' Y) := by
          refine lintegral_congr fun Y' ↦ ?_
          simp_rw [hK_symm _ Y']
          exact lintegral_const_mul' _ _ ENNReal.ofReal_ne_top
      _ ≤ ∫⁻ Y' : V4, ENNReal.ofReal (‖gw2 j₁ j₂ G Y'‖ ^ 2) * ENNReal.ofReal C_row :=
          lintegral_mono fun Y' ↦ mul_le_mul' le_rfl (hKrow Y')
      _ = (∫⁻ Y' : V4, ENNReal.ofReal (‖gw2 j₁ j₂ G Y'‖ ^ 2)) * ENNReal.ofReal C_row :=
          lintegral_mul_const' _ _ ENNReal.ofReal_ne_top
      _ < ⊤ := ENNReal.mul_lt_top hltG ENNReal.ofReal_lt_top
  exact ENNReal.add_lt_top.2 ⟨h1, h2⟩

private lemma detCost1_nonneg_of_adm {α : ℝ} (hα : 0 < α) {a : ℂ} (hadm : Admissible1 α a) :
    0 ≤ detCost1 α ‖a‖ := by
  have hp1 : Complex.normSq (((1 - α : ℝ) : ℂ) + (α : ℂ) * a) < 1 := by
    rw [Complex.normSq_eq_norm_sq]
    nlinarith [hadm.1, norm_nonneg (((1 - α : ℝ) : ℂ) + (α : ℂ) * a)]
  have hp2 : Complex.normSq (((1 - α : ℝ) : ℂ) - (α : ℂ) * a) < 1 := by
    rw [Complex.normSq_eq_norm_sq]
    nlinarith [hadm.2, norm_nonneg (((1 - α : ℝ) : ℂ) - (α : ℂ) * a)]
  have hsum_ns : Complex.normSq (((1 - α : ℝ) : ℂ) + (α : ℂ) * a) +
      Complex.normSq (((1 - α : ℝ) : ℂ) - (α : ℂ) * a) =
      2 * ((1 - α) ^ 2 + α ^ 2 * ‖a‖ ^ 2) := by
    rw [← Complex.normSq_eq_norm_sq]
    simp [Complex.normSq_apply]; ring
  have hden : 0 < 1 - α / 2 + α / 2 * ‖a‖ ^ 2 := by nlinarith [sq_nonneg ‖a‖, hα]
  unfold detCost1; positivity

private lemma cst1_row_le_detCost1_sq {α : ℝ} (hα : 0 < α) {a : ℂ} (hadm : Admissible1 α a) :
    ‖cst1 a (α / 2)‖ ^ 2 * (2 * π ^ 2 / (Z1 a (α / 2) * B01 a (α / 2))) ≤
      detCost1 α ‖a‖ ^ 2 := by
  set j := α / 2
  have hj : 0 < j := by positivity
  have hZ : 0 < Z1 a j := hadm.Z1_pos hα
  have hB : 0 < B01 a j := hadm.B01_pos hα
  have hns : 0 < Complex.normSq (1 - a ^ 2) := Complex.normSq_pos.2 hadm.one_sub_sq_ne_zero
  have hcst : ‖cst1 a j‖ ^ 2 =
      1 / (16 * j ^ 2 * π ^ 2 * Complex.normSq (1 - a ^ 2)) := by
    have hn1 : ‖cst1 a j‖ = ((2 * π) ^ 2)⁻¹ * ‖1 - a ^ 2‖⁻¹ * (π / j) := by
      unfold cst1
      rw [norm_mul, norm_mul, norm_inv, norm_inv,
        Complex.norm_of_nonneg (by positivity : (0 : ℝ) ≤ (2 * π) ^ 2),
        Complex.norm_of_nonneg (div_nonneg Real.pi_pos.le hj.le)]
    rw [hn1, mul_pow, mul_pow, inv_pow, inv_pow, ← Complex.normSq_eq_norm_sq]
    have hπ : π ≠ 0 := Real.pi_ne_zero
    field_simp [hπ, hj.ne', hns.ne']
    ring
  rw [hcst]
  have hlhs : 1 / (16 * j ^ 2 * π ^ 2 * Complex.normSq (1 - a ^ 2)) *
      (2 * π ^ 2 / (Z1 a j * B01 a j)) =
      1 / (4 * j ^ 2 * (2 * Complex.normSq (1 - a ^ 2) * Z1 a j * B01 a j)) := by
    have hπ : π ≠ 0 := Real.pi_ne_zero
    field_simp [hπ, hj.ne', hns.ne', hZ.ne', hB.ne']; ring
  have hrhs : detCost1 α ‖a‖ ^ 2 =
      1 / (4 * j ^ 2 * (1 - j + j * ‖a‖ ^ 2) ^ 2) := by
    unfold detCost1
    have : α = 2 * j := by ring
    rw [this]; field_simp [hj.ne']; ring
  rw [hlhs, hrhs]
  have hdet := oneCoord_det_lower hα hadm
  have hp1 : Complex.normSq (((1 - α : ℝ) : ℂ) + (α : ℂ) * a) < 1 := by
    rw [Complex.normSq_eq_norm_sq]
    nlinarith [hadm.1, norm_nonneg (((1 - α : ℝ) : ℂ) + (α : ℂ) * a)]
  have hp2 : Complex.normSq (((1 - α : ℝ) : ℂ) - (α : ℂ) * a) < 1 := by
    rw [Complex.normSq_eq_norm_sq]
    nlinarith [hadm.2, norm_nonneg (((1 - α : ℝ) : ℂ) - (α : ℂ) * a)]
  have hsum_ns : Complex.normSq (((1 - α : ℝ) : ℂ) + (α : ℂ) * a) +
      Complex.normSq (((1 - α : ℝ) : ℂ) - (α : ℂ) * a) =
      2 * ((1 - α) ^ 2 + α ^ 2 * ‖a‖ ^ 2) := by
    rw [← Complex.normSq_eq_norm_sq]; simp [Complex.normSq_apply]; ring
  have h1j_pos : 0 < 1 - j + j * ‖a‖ ^ 2 := by
    have : α = 2 * j := by ring
    nlinarith [sq_nonneg ‖a‖, hj]
  exact one_div_le_one_div_of_le (by positivity)
    (mul_le_mul_of_nonneg_left hdet (by positivity))

/-- **Two-coordinate anisotropic diagonal Gaussian Schur inequality**: for `0 < α₁`, `0 < α₂`,
`Admissible1 α₁ a₁`, `Admissible1 α₂ a₂`, and arbitrary `F, G ∈ L²(muAlpha2 α₁ α₂)`,
`‖HholPair F G ⟨a₁, 0, a₂⟩‖ ≤ detCost1 α₁ ‖a₁‖ * detCost1 α₂ ‖a₂‖ * ‖F‖_{α₁,α₂} * ‖G‖_{α₁,α₂}`. -/
theorem norm_HholPair_diag_le {α₁ α₂ : ℝ} (hα₁ : 0 < α₁) (hα₂ : 0 < α₂)
    {a₁ a₂ : ℂ} (hadm₁ : Admissible1 α₁ a₁) (hadm₂ : Admissible1 α₂ a₂)
    {F G : ℂ × ℂ → ℂ} (hFm : Measurable F) (hGm : Measurable G)
    (hFi : Integrable (fun u ↦ ‖F u‖ ^ 2) (muAlpha2 α₁ α₂))
    (hGi : Integrable (fun u ↦ ‖G u‖ ^ 2) (muAlpha2 α₁ α₂)) :
    ‖HholPair F G ⟨a₁, 0, a₂⟩‖ ≤
      detCost1 α₁ ‖a₁‖ * detCost1 α₂ ‖a₂‖ *
        √(∫ u, ‖F u‖ ^ 2 ∂(muAlpha2 α₁ α₂)) *
        √(∫ u, ‖G u‖ ^ 2 ∂(muAlpha2 α₁ α₂)) := by
  set j₁ := α₁ / 2
  set j₂ := α₂ / 2
  have hj₁ : 0 < j₁ := half_pos hα₁
  have hj₂ : 0 < j₂ := half_pos hα₂
  have hZ₁ : 0 < Z1 a₁ j₁ := hadm₁.Z1_pos hα₁
  have hT₁ : 0 < T1 a₁ j₁ := hadm₁.T1_pos hα₁
  have hB₁ : 0 < B01 a₁ j₁ := hadm₁.B01_pos hα₁
  have hZ₂ : 0 < Z1 a₂ j₂ := hadm₂.Z1_pos hα₂
  have hT₂ : 0 < T1 a₂ j₂ := hadm₂.T1_pos hα₂
  have hB₂ : 0 < B01 a₂ j₂ := hadm₂.B01_pos hα₂
  have hdc₁ : 0 ≤ detCost1 α₁ ‖a₁‖ := detCost1_nonneg_of_adm hα₁ hadm₁
  have hdc₂ : 0 ≤ detCost1 α₂ ‖a₂‖ := detCost1_nonneg_of_adm hα₂ hadm₂
  have hgw_sq : ∀ (H : ℂ × ℂ → ℂ) (Y : V4),
      ‖gw2 j₁ j₂ H Y‖ ^ 2 = (phi1 j₁ Y.1 ^ 2 * phi1 j₂ Y.2 ^ 2) * ‖H (toC2Pair Y)‖ ^ 2 :=
    fun H Y ↦ by
      simp only [gw2, norm_mul,
        Complex.norm_of_nonneg (mul_nonneg (phi1_nonneg Y.1) (phi1_nonneg Y.2))]
      ring
  have hFi_p : Integrable (fun X : V4 ↦ ‖gw2 j₁ j₂ F X‖ ^ 2) := by
    simp_rw [hgw_sq]
    exact (integrable_muAlpha2_iff (hFm.norm.pow_const 2)).1 hFi
  have hGi_p : Integrable (fun Y : V4 ↦ ‖gw2 j₁ j₂ G Y‖ ^ 2) := by
    simp_rw [hgw_sq]
    exact (integrable_muAlpha2_iff (hGm.norm.pow_const 2)).1 hGi
  have hnF_eq : ∫ u, ‖F u‖ ^ 2 ∂(muAlpha2 α₁ α₂) = ∫ X : V4, ‖gw2 j₁ j₂ F X‖ ^ 2 := by
    rw [integral_muAlpha2_eq_phi hFi.aestronglyMeasurable]
    simp_rw [hgw_sq, smul_eq_mul]; rfl
  have hnG_eq : ∫ u, ‖G u‖ ^ 2 ∂(muAlpha2 α₁ α₂) = ∫ Y : V4, ‖gw2 j₁ j₂ G Y‖ ^ 2 := by
    rw [integral_muAlpha2_eq_phi hGi.aestronglyMeasurable]
    simp_rw [hgw_sq, smul_eq_mul]; rfl
  rw [hnF_eq, hnG_eq,
    HholPair_diag_eq hadm₁.one_sub_sq_ne_zero hadm₂.one_sub_sq_ne_zero hj₁ hj₂ F G]
  by_cases hint : Integrable (fun q : V4 × V4 ↦
      conj (gw2 j₁ j₂ F q.1) * (L4d a₁ a₂ j₁ j₂ q.1 q.2 * gw2 j₁ j₂ G q.2))
  swap
  · rw [integral_undef hint, norm_zero]; positivity
  rw [Measure.volume_eq_prod] at hint ⊢
  rw [integral_prod _ hint]
  simp_rw [integral_const_mul]
  refine (norm_integral_le_integral_norm _).trans ?_
  simp_rw [norm_mul, Complex.norm_conj]
  have hint3 := integrable_tri_diag hZ₁ hT₁ hZ₂ hT₂ hGm hGi_p
  have hLg2 : Integrable (fun X : V4 ↦ ‖∫ Y : V4, L4d a₁ a₂ j₁ j₂ X Y * gw2 j₁ j₂ G Y‖ ^ 2) := by
    refine (hint3.integral_prod_left.re).congr (Filter.Eventually.of_forall fun X ↦ ?_)
    simp only [RCLike.re_to_complex]
    exact (LstarL.norm_integral_sq (fun Y ↦ L4d a₁ a₂ j₁ j₂ X Y * gw2 j₁ j₂ G Y)).symm
  -- Bound `∫ X, ‖∫ Y, L4d X Y * gw2 G Y‖²` via `LstarL` + Schur's test
  set P2₁ : (ℝ × ℝ) → (ℝ × ℝ) → ℝ := fun y y' ↦ P1s a₁ j₁ y.1 y'.1 * P1s a₁ j₁ y.2 y'.2
  set P2₂ : (ℝ × ℝ) → (ℝ × ℝ) → ℝ := fun y y' ↦ P1s a₂ j₂ y.1 y'.1 * P1s a₂ j₂ y.2 y'.2
  set P4d : V4 → V4 → ℝ := fun Y Y' ↦ P2₁ Y.1 Y'.1 * P2₂ Y.2 Y'.2
  have hP4_nonneg : ∀ Y Y', 0 ≤ P4d Y Y' := fun _ _ ↦
    mul_nonneg (mul_nonneg (P1s_nonneg _ _ _ _) (P1s_nonneg _ _ _ _))
      (mul_nonneg (P1s_nonneg _ _ _ _) (P1s_nonneg _ _ _ _))
  have hP1_symm : ∀ (a : ℂ) (j v v' : ℝ), P1s a j v v' = P1s a j v' v := fun _ _ _ _ ↦ by
    simp only [P1s]; congr 2; ring
  have hP4_symm : ∀ Y Y', P4d Y Y' = P4d Y' Y := fun Y Y' ↦ by
    simp only [P4d, P2₁, P2₂, hP1_symm]
  have hP4_int : ∀ Y, Integrable (fun Y' ↦ P4d Y Y') := fun Y ↦ by
    have h1 : Integrable (fun y₁' ↦ P2₁ Y.1 y₁') := by
      rw [Measure.volume_eq_prod]
      exact (integrable_P1s_right a₁ hZ₁ hT₁ Y.1.1).mul_prod
        (integrable_P1s_right a₁ hZ₁ hT₁ Y.1.2)
    have h2 : Integrable (fun y₂' ↦ P2₂ Y.2 y₂') := by
      rw [Measure.volume_eq_prod]
      exact (integrable_P1s_right a₂ hZ₂ hT₂ Y.2.1).mul_prod
        (integrable_P1s_right a₂ hZ₂ hT₂ Y.2.2)
    rw [Measure.volume_eq_prod]
    exact h1.mul_prod h2
  set R_cap := (2 * π ^ 2 / (Z1 a₁ j₁ * B01 a₁ j₁)) * (2 * π ^ 2 / (Z1 a₂ j₂ * B01 a₂ j₂))
  have hP4_row : ∀ Y, ∫ Y', P4d Y Y' ≤ R_cap := fun Y ↦ by
    rw [Measure.volume_eq_prod,
      integral_prod_mul (fun y₁' ↦ P2₁ Y.1 y₁') (fun y₂' ↦ P2₂ Y.2 y₂')]
    have hr1 : ∫ y₁', P2₁ Y.1 y₁' ≤ 2 * π ^ 2 / (Z1 a₁ j₁ * B01 a₁ j₁) := by
      rw [Measure.volume_eq_prod,
        integral_prod_mul (fun v' ↦ P1s a₁ j₁ Y.1.1 v') (fun v' ↦ P1s a₁ j₁ Y.1.2 v')]
      refine (mul_le_mul (integral_P1s_right_le a₁ hZ₁ hT₁ Y.1.1)
        (integral_P1s_right_le a₁ hZ₁ hT₁ Y.1.2)
        (integral_nonneg fun _ ↦ P1s_nonneg _ _ _ _) (by positivity)).trans ?_
      have hsq : √(2 / (Z1 a₁ j₁ * B01 a₁ j₁)) * √(2 / (Z1 a₁ j₁ * B01 a₁ j₁)) =
          2 / (Z1 a₁ j₁ * B01 a₁ j₁) := Real.mul_self_sqrt (by positivity)
      have hv : (π * √(2 / (Z1 a₁ j₁ * B01 a₁ j₁))) * (π * √(2 / (Z1 a₁ j₁ * B01 a₁ j₁))) =
          2 * π ^ 2 / (Z1 a₁ j₁ * B01 a₁ j₁) := by
        calc (π * √(2 / (Z1 a₁ j₁ * B01 a₁ j₁))) * (π * √(2 / (Z1 a₁ j₁ * B01 a₁ j₁)))
            = π ^ 2 * (√(2 / (Z1 a₁ j₁ * B01 a₁ j₁)) * √(2 / (Z1 a₁ j₁ * B01 a₁ j₁))) := by ring
          _ = 2 * π ^ 2 / (Z1 a₁ j₁ * B01 a₁ j₁) := by rw [hsq]; ring
      exact hv.le
    have hr2 : ∫ y₂', P2₂ Y.2 y₂' ≤ 2 * π ^ 2 / (Z1 a₂ j₂ * B01 a₂ j₂) := by
      rw [Measure.volume_eq_prod,
        integral_prod_mul (fun v' ↦ P1s a₂ j₂ Y.2.1 v') (fun v' ↦ P1s a₂ j₂ Y.2.2 v')]
      refine (mul_le_mul (integral_P1s_right_le a₂ hZ₂ hT₂ Y.2.1)
        (integral_P1s_right_le a₂ hZ₂ hT₂ Y.2.2)
        (integral_nonneg fun _ ↦ P1s_nonneg _ _ _ _) (by positivity)).trans ?_
      have hsq : √(2 / (Z1 a₂ j₂ * B01 a₂ j₂)) * √(2 / (Z1 a₂ j₂ * B01 a₂ j₂)) =
          2 / (Z1 a₂ j₂ * B01 a₂ j₂) := Real.mul_self_sqrt (by positivity)
      have hv : (π * √(2 / (Z1 a₂ j₂ * B01 a₂ j₂))) * (π * √(2 / (Z1 a₂ j₂ * B01 a₂ j₂))) =
          2 * π ^ 2 / (Z1 a₂ j₂ * B01 a₂ j₂) := by
        calc (π * √(2 / (Z1 a₂ j₂ * B01 a₂ j₂))) * (π * √(2 / (Z1 a₂ j₂ * B01 a₂ j₂)))
            = π ^ 2 * (√(2 / (Z1 a₂ j₂ * B01 a₂ j₂)) * √(2 / (Z1 a₂ j₂ * B01 a₂ j₂))) := by ring
          _ = 2 * π ^ 2 / (Z1 a₂ j₂ * B01 a₂ j₂) := by rw [hsq]; ring
      exact hv.le
    exact mul_le_mul hr1 hr2
      (integral_nonneg fun _ ↦ mul_nonneg (P1s_nonneg _ _ _ _) (P1s_nonneg _ _ _ _))
      (by positivity)
  have hgwm : Measurable (gw2 j₁ j₂ G) :=
    (hGm.comp measurable_toC2Pair).mul
      (Complex.measurable_ofReal.comp
        (((measurable_phi1 j₁).comp measurable_fst).mul
          ((measurable_phi1 j₂).comp measurable_snd)))
  have hP4m : Measurable fun q : V4 × V4 ↦ P4d q.1 q.2 :=
    Continuous.measurable (by unfold P4d P2₁ P2₂ P1s; fun_prop)
  have hrow1_m : Measurable fun q : V4 × V4 ↦ ‖gw2 j₁ j₂ G q.1‖ ^ 2 * P4d q.1 q.2 :=
    ((hgwm.comp measurable_fst).norm.pow_const 2).mul hP4m
  have hrow2_m : Measurable fun q : V4 × V4 ↦ ‖gw2 j₁ j₂ G q.2‖ ^ 2 * P4d q.1 q.2 :=
    ((hgwm.comp measurable_snd).norm.pow_const 2).mul hP4m
  have hrow1_int : Integrable (fun q : V4 × V4 ↦ ‖gw2 j₁ j₂ G q.1‖ ^ 2 * P4d q.1 q.2)
      ((volume : Measure V4).prod volume) := by
    rw [integrable_prod_iff hrow1_m.aestronglyMeasurable]
    refine ⟨Filter.Eventually.of_forall fun Y ↦ ?_, ?_⟩
    · dsimp only; exact (hP4_int Y).const_mul _
    · refine (hGi_p.mul_const R_cap).mono'
        hrow1_m.norm.stronglyMeasurable.integral_prod_right'.aestronglyMeasurable
        (Filter.Eventually.of_forall fun Y ↦ ?_)
      dsimp only
      have hnn : ∀ Y', 0 ≤ ‖gw2 j₁ j₂ G Y‖ ^ 2 * P4d Y Y' := fun Y' ↦
        mul_nonneg (sq_nonneg _) (hP4_nonneg Y Y')
      have heq : ∫ Y', ‖‖gw2 j₁ j₂ G Y‖ ^ 2 * P4d Y Y'‖ = ‖gw2 j₁ j₂ G Y‖ ^ 2 * ∫ Y', P4d Y Y' := by
        simp_rw [Real.norm_of_nonneg (hnn _)]; exact integral_const_mul _ _
      rw [Real.norm_of_nonneg (integral_nonneg fun _ ↦ norm_nonneg _), heq]
      exact mul_le_mul_of_nonneg_left (hP4_row Y) (sq_nonneg _)
  have hrow2_int : Integrable (fun q : V4 × V4 ↦ ‖gw2 j₁ j₂ G q.2‖ ^ 2 * P4d q.1 q.2)
      ((volume : Measure V4).prod volume) := by
    rw [integrable_prod_iff' hrow2_m.aestronglyMeasurable]
    refine ⟨Filter.Eventually.of_forall fun Y' ↦ ?_, ?_⟩
    · refine ((hP4_int Y').const_mul (‖gw2 j₁ j₂ G Y'‖ ^ 2)).congr
        (Filter.Eventually.of_forall fun Y ↦ ?_)
      dsimp only; rw [hP4_symm Y' Y]
    · refine (hGi_p.mul_const R_cap).mono'
        hrow2_m.norm.stronglyMeasurable.integral_prod_left'.aestronglyMeasurable
        (Filter.Eventually.of_forall fun Y' ↦ ?_)
      dsimp only
      have hnn : ∀ Y, 0 ≤ ‖gw2 j₁ j₂ G Y'‖ ^ 2 * P4d Y Y' := fun Y ↦
        mul_nonneg (sq_nonneg _) (hP4_nonneg Y Y')
      have heq : ∫ Y, ‖‖gw2 j₁ j₂ G Y'‖ ^ 2 * P4d Y Y'‖ = ‖gw2 j₁ j₂ G Y'‖ ^ 2 * ∫ Y, P4d Y' Y := by
        simp_rw [Real.norm_of_nonneg (hnn _), hP4_symm _ Y']; exact integral_const_mul _ _
      rw [Real.norm_of_nonneg (integral_nonneg fun _ ↦ norm_nonneg _), heq]
      exact mul_le_mul_of_nonneg_left (hP4_row Y') (sq_nonneg _)
  set c2 := ‖cst1 a₁ j₁‖ ^ 2 * ‖cst1 a₂ j₂‖ ^ 2
  have hc2_0 : 0 ≤ c2 := by positivity
  have hLg_bound : ∫ X : V4, ‖∫ Y : V4, L4d a₁ a₂ j₁ j₂ X Y * gw2 j₁ j₂ G Y‖ ^ 2 ≤
      (detCost1 α₁ ‖a₁‖ * detCost1 α₂ ‖a₂‖) ^ 2 * ∫ Y : V4, ‖gw2 j₁ j₂ G Y‖ ^ 2 := by
    have hstep1 := LstarL.integral_norm_sq_le (L4d a₁ a₂ j₁ j₂) (gw2 j₁ j₂ G) hint3
    have hpt_eq : ∀ q : V4 × V4,
        ‖gw2 j₁ j₂ G q.1‖ * ‖gw2 j₁ j₂ G q.2‖ *
          ‖∫ X : V4, conj (L4d a₁ a₂ j₁ j₂ X q.1) * L4d a₁ a₂ j₁ j₂ X q.2‖ =
        ‖gw2 j₁ j₂ G q.1‖ * ‖gw2 j₁ j₂ G q.2‖ * (c2 * P4d q.1 q.2) := fun q ↦ by
      rw [norm_M4d hZ₁ hZ₂]
      simp only [c2, P4d, P2₁, P2₂]; ring
    simp_rw [hpt_eq] at hstep1
    have hdom_int : Integrable (fun q : V4 × V4 ↦
        (c2 / 2) *
          (‖gw2 j₁ j₂ G q.1‖ ^ 2 * P4d q.1 q.2 + ‖gw2 j₁ j₂ G q.2‖ ^ 2 * P4d q.1 q.2)) := by
      rw [Measure.volume_eq_prod]
      exact (hrow1_int.add hrow2_int).const_mul _
    have hlhs_int : Integrable (fun q : V4 × V4 ↦
        ‖gw2 j₁ j₂ G q.1‖ * ‖gw2 j₁ j₂ G q.2‖ * (c2 * P4d q.1 q.2)) := by
      refine hdom_int.mono'
        ((((hgwm.comp measurable_fst).norm.mul (hgwm.comp measurable_snd).norm).mul
          (hP4m.const_mul _))).aestronglyMeasurable
        (Filter.Eventually.of_forall fun q ↦ ?_)
      rw [Real.norm_of_nonneg (mul_nonneg (by positivity) (mul_nonneg hc2_0 (hP4_nonneg _ _)))]
      have h2 : 2 * (‖gw2 j₁ j₂ G q.1‖ * ‖gw2 j₁ j₂ G q.2‖) ≤
          ‖gw2 j₁ j₂ G q.1‖ ^ 2 + ‖gw2 j₁ j₂ G q.2‖ ^ 2 := by
        nlinarith [sq_nonneg (‖gw2 j₁ j₂ G q.1‖ - ‖gw2 j₁ j₂ G q.2‖)]
      nlinarith [mul_nonneg hc2_0 (hP4_nonneg q.1 q.2)]
    have hschur : ∫ q : V4 × V4, ‖gw2 j₁ j₂ G q.1‖ * ‖gw2 j₁ j₂ G q.2‖ * (c2 * P4d q.1 q.2) ≤
        (c2 * R_cap) * ∫ Y : V4, ‖gw2 j₁ j₂ G Y‖ ^ 2 := by
      refine (integral_mono hlhs_int hdom_int fun q ↦ ?_).trans ?_
      · have h2 : 2 * (‖gw2 j₁ j₂ G q.1‖ * ‖gw2 j₁ j₂ G q.2‖) ≤
            ‖gw2 j₁ j₂ G q.1‖ ^ 2 + ‖gw2 j₁ j₂ G q.2‖ ^ 2 := by
          nlinarith [sq_nonneg (‖gw2 j₁ j₂ G q.1‖ - ‖gw2 j₁ j₂ G q.2‖)]
        nlinarith [mul_nonneg hc2_0 (hP4_nonneg q.1 q.2)]
      · rw [Measure.volume_eq_prod, integral_const_mul, integral_add hrow1_int hrow2_int]
        have hi1 : ∫ q : V4 × V4, ‖gw2 j₁ j₂ G q.1‖ ^ 2 * P4d q.1 q.2 ∂(volume.prod volume) ≤
            R_cap * ∫ Y : V4, ‖gw2 j₁ j₂ G Y‖ ^ 2 := by
          rw [integral_prod _ hrow1_int]
          simp_rw [integral_const_mul]
          rw [mul_comm R_cap, ← integral_mul_const]
          have hint_l : Integrable (fun X : V4 ↦ ‖gw2 j₁ j₂ G X‖ ^ 2 * ∫ Y' : V4, P4d X Y') :=
            hrow1_int.integral_prod_left.congr
              (Filter.Eventually.of_forall fun X ↦ by dsimp only; exact integral_const_mul _ _)
          exact integral_mono hint_l (hGi_p.mul_const _) fun Y ↦
            mul_le_mul_of_nonneg_left (hP4_row Y) (sq_nonneg _)
        have hi2 : ∫ q : V4 × V4, ‖gw2 j₁ j₂ G q.2‖ ^ 2 * P4d q.1 q.2 ∂(volume.prod volume) ≤
            R_cap * ∫ Y : V4, ‖gw2 j₁ j₂ G Y‖ ^ 2 := by
          rw [integral_prod_symm _ hrow2_int]
          simp_rw [hP4_symm _ _, integral_const_mul]
          rw [mul_comm R_cap, ← integral_mul_const]
          have hint_r : Integrable (fun Y' : V4 ↦ ‖gw2 j₁ j₂ G Y'‖ ^ 2 * ∫ Y : V4, P4d Y' Y) :=
            hrow2_int.integral_prod_right.congr
              (Filter.Eventually.of_forall fun Y' ↦ by
                dsimp only; simp_rw [hP4_symm _ Y']; exact integral_const_mul _ _)
          exact integral_mono hint_r (hGi_p.mul_const _) fun Y' ↦
            mul_le_mul_of_nonneg_left (hP4_row Y') (sq_nonneg _)
        nlinarith [hc2_0]
    have hc_prod : c2 * R_cap ≤ (detCost1 α₁ ‖a₁‖ * detCost1 α₂ ‖a₂‖) ^ 2 := by
      have hc1 := cst1_row_le_detCost1_sq hα₁ hadm₁
      have hc2' := cst1_row_le_detCost1_sq hα₂ hadm₂
      have heq_c : c2 * R_cap =
          (‖cst1 a₁ j₁‖ ^ 2 * (2 * π ^ 2 / (Z1 a₁ j₁ * B01 a₁ j₁))) *
            (‖cst1 a₂ j₂‖ ^ 2 * (2 * π ^ 2 / (Z1 a₂ j₂ * B01 a₂ j₂))) := by
        simp only [c2, R_cap]; ring
      rw [heq_c, mul_pow]
      exact mul_le_mul hc1 hc2' (by positivity) (sq_nonneg _)
    exact (hstep1.trans hschur).trans
      (mul_le_mul_of_nonneg_right hc_prod (integral_nonneg fun _ ↦ sq_nonneg _))
  -- Cauchy-Schwarz via AM-GM scaling
  set NF := ∫ X : V4, ‖gw2 j₁ j₂ F X‖ ^ 2
  set NG := ∫ Y : V4, ‖gw2 j₁ j₂ G Y‖ ^ 2
  set D12 := detCost1 α₁ ‖a₁‖ * detCost1 α₂ ‖a₂‖
  have hNF0 : 0 ≤ NF := integral_nonneg fun _ ↦ sq_nonneg _
  have hNG0 : 0 ≤ NG := integral_nonneg fun _ ↦ sq_nonneg _
  have hD12_0 : 0 ≤ D12 := mul_nonneg hdc₁ hdc₂
  have hK0 : 0 ≤ NF * (D12 ^ 2 * NG) := by positivity
  have hcs : ∫ X : V4, ‖gw2 j₁ j₂ F X‖ * ‖∫ Y : V4, L4d a₁ a₂ j₁ j₂ X Y * gw2 j₁ j₂ G Y‖ ≤
      √(NF * (D12 ^ 2 * NG)) := by
    rcases hNF0.lt_or_eq with hNF_pos | hNF_zero
    · refine le_of_forall_pos_lt_add fun ε hε ↦ ?_
      let K := NF * (D12 ^ 2 * NG)
      let s := √K + ε / 2
      have hs : 0 < s := by positivity
      let t := s / NF
      have ht : 0 < t := div_pos hs hNF_pos
      have ham : ∫ X : V4, ‖gw2 j₁ j₂ F X‖ * ‖∫ Y : V4, L4d a₁ a₂ j₁ j₂ X Y * gw2 j₁ j₂ G Y‖ ≤
          (t * NF + (D12 ^ 2 * NG) / t) / 2 := by
        calc ∫ X : V4, ‖gw2 j₁ j₂ F X‖ * ‖∫ Y : V4, L4d a₁ a₂ j₁ j₂ X Y * gw2 j₁ j₂ G Y‖
            ≤ ∫ X : V4,
                (t * ‖gw2 j₁ j₂ F X‖ ^ 2 +
                  ‖∫ Y : V4, L4d a₁ a₂ j₁ j₂ X Y * gw2 j₁ j₂ G Y‖ ^ 2 / t) / 2 :=
              integral_mono_of_nonneg (Filter.Eventually.of_forall fun _ ↦ by positivity)
                (((hFi_p.const_mul t).add (hLg2.div_const t)).div_const 2)
                (Filter.Eventually.of_forall fun _ ↦ SchurMain.mul_le_amgm ht)
          _ = (t * NF +
                (∫ X : V4, ‖∫ Y : V4, L4d a₁ a₂ j₁ j₂ X Y * gw2 j₁ j₂ G Y‖ ^ 2) / t) / 2 := by
              rw [integral_div, integral_add (hFi_p.const_mul t) (hLg2.div_const t),
                integral_const_mul, integral_div]
          _ ≤ (t * NF + (D12 ^ 2 * NG) / t) / 2 := by
              have := div_le_div_of_nonneg_right hLg_bound ht.le
              linarith
      have hts : t * NF = s := div_mul_cancel₀ s hNF_pos.ne'
      have hdiv : (D12 ^ 2 * NG) / t = K / s := by
        dsimp only [t, K]; field_simp [hNF_pos.ne', hs.ne']
      have hKs : K / s ≤ s := by
        rw [div_le_iff₀ hs]
        have hsqK : √K ^ 2 = K := Real.sq_sqrt hK0
        have hs_eq : s = √K + ε / 2 := rfl
        rw [hs_eq]
        nlinarith [Real.sqrt_nonneg K, hε]
      rw [hts, hdiv] at ham
      have hs_eq : s = √K + ε / 2 := rfl
      linarith
    · have hzero : ∀ᵐ X : V4, ‖gw2 j₁ j₂ F X‖ ^ 2 = 0 :=
        (integral_eq_zero_iff_of_nonneg_ae
          (Filter.Eventually.of_forall fun _ ↦ sq_nonneg _) hFi_p).1 hNF_zero.symm
      have hint_zero :
          ∫ X : V4, ‖gw2 j₁ j₂ F X‖ * ‖∫ Y : V4, L4d a₁ a₂ j₁ j₂ X Y * gw2 j₁ j₂ G Y‖ = 0 := by
        refine integral_eq_zero_of_ae ?_
        filter_upwards [hzero] with X hX
        have hX0 : ‖gw2 j₁ j₂ F X‖ = 0 := sq_eq_zero_iff.1 hX
        simp [hX0]
      rw [hint_zero]
      exact Real.sqrt_nonneg _
  refine hcs.trans ?_
  rw [Real.sqrt_mul hNF0, Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq hD12_0]
  dsimp only [D12]
  exact le_of_eq (by ring)

/-! ### 3. Mixed standard-Wick (coordinate 1) and weighted-Schur (coordinate 2) pairing -/

lemma inner_hvec (i j : ℕ × ℕ) : ⟪hvec i, hvec j⟫_ℂ = if i = j then 1 else 0 := by
  rw [hvec, hvec, inner_toLp]
  simp only [hfun, map_mul, Complex.conj_ofReal]
  have he : ∀ z,
      (nrm i.1 i.2 : ℂ) * conj (ev z (H i.1 i.2)) * ((nrm j.1 j.2 : ℂ) * ev z (H j.1 j.2))
        = ((nrm i.1 i.2 : ℂ) * nrm j.1 j.2) * (conj (ev z (H i.1 i.2)) * ev z (H j.1 j.2)) :=
    fun _ ↦ by ring
  simp_rw [he]
  rw [integral_const_mul, integral_hermite]
  by_cases h : i = j
  · subst h
    simp only [and_self, ↓reduceIte]
    exact_mod_cast nrm_sq_mul i.1 i.2
  · have hne : ¬ (i.1 = j.1 ∧ i.2 = j.2) := fun ⟨h1, h2⟩ ↦ h (Prod.ext h1 h2)
    simp [h, hne]

theorem orthonormal_hvec : Orthonormal ℂ hvec :=
  orthonormal_iff_ite.2 inner_hvec

@[fun_prop]
lemma measurable_hfun (i : ℕ × ℕ) : Measurable (hfun i) :=
  measurable_const.mul (continuous_ev (H i.1 i.2)).measurable

/-- Standard-Gaussian Hermite fibre coefficient
`z₂ ↦ ∫ z₁, conj (hfun i z₁) * F (z₁, z₂) ∂gaussC`. -/
def wickCoeff1 (i : ℕ × ℕ) (F : ℂ × ℂ → ℂ) (z₂ : ℂ) : ℂ :=
  ∫ z₁, conj (hfun i z₁) * F (z₁, z₂) ∂gaussC

@[fun_prop]
lemma measurable_wickCoeff1 (i : ℕ × ℕ) {F : ℂ × ℂ → ℂ} (hFm : Measurable F) :
    Measurable (wickCoeff1 i F) := by
  unfold wickCoeff1
  have hm : Measurable fun u : ℂ × ℂ ↦ conj (hfun i u.1) * F (u.1, u.2) :=
    (Complex.continuous_conj.measurable.comp ((measurable_hfun i).comp measurable_fst)).mul hFm
  exact (StronglyMeasurable.integral_prod_left' hm.stronglyMeasurable).measurable

/-- Product density comparison: for `0 < α₁ ≤ 1` and `F ∈ L²(muAlpha2 α₁ α₂)`,
`F ∈ L²(gaussC.prod (muAlpha α₂))` with squared norm at most `α₁⁻¹ * ∫ ‖F‖² ∂(muAlpha2 α₁ α₂)`. -/
theorem integral_norm_sq_gaussC_prod_le {α₁ α₂ : ℝ} (hα₁0 : 0 < α₁) (hα₁1 : α₁ ≤ 1)
    {F : ℂ × ℂ → ℂ} (hFm : Measurable F)
    (hFi : Integrable (fun u ↦ ‖F u‖ ^ 2) (muAlpha2 α₁ α₂)) :
    Integrable (fun u ↦ ‖F u‖ ^ 2) (gaussC.prod (muAlpha α₂)) ∧
      ∫ u, ‖F u‖ ^ 2 ∂(gaussC.prod (muAlpha α₂)) ≤
        α₁⁻¹ * ∫ u, ‖F u‖ ^ 2 ∂(muAlpha2 α₁ α₂) := by
  have hFm2 : Measurable fun u : ℂ × ℂ ↦ ‖F u‖ ^ 2 := hFm.norm.pow_const 2
  have hi_p : Integrable (fun Y : V4 ↦
      (phi1 (α₁ / 2) Y.1 ^ 2 * phi1 (α₂ / 2) Y.2 ^ 2) * ‖F (toC2Pair Y)‖ ^ 2) :=
    (integrable_muAlpha2_iff hFm2).1 hFi
  have hpt : ∀ Y : V4,
      (phi1 (1 / 2) Y.1 ^ 2 * phi1 (α₂ / 2) Y.2 ^ 2) * ‖F (toC2Pair Y)‖ ^ 2 ≤
        α₁⁻¹ * ((phi1 (α₁ / 2) Y.1 ^ 2 * phi1 (α₂ / 2) Y.2 ^ 2) * ‖F (toC2Pair Y)‖ ^ 2) :=
    fun Y ↦ by
      have h1 := phi1_half_sq_le hα₁0 hα₁1 Y.1
      have hnn : 0 ≤ phi1 (α₂ / 2) Y.2 ^ 2 * ‖F (toC2Pair Y)‖ ^ 2 := by positivity
      calc (phi1 (1 / 2) Y.1 ^ 2 * phi1 (α₂ / 2) Y.2 ^ 2) * ‖F (toC2Pair Y)‖ ^ 2
          = phi1 (1 / 2) Y.1 ^ 2 * (phi1 (α₂ / 2) Y.2 ^ 2 * ‖F (toC2Pair Y)‖ ^ 2) := by ring
        _ ≤ (α₁⁻¹ * phi1 (α₁ / 2) Y.1 ^ 2) *
              (phi1 (α₂ / 2) Y.2 ^ 2 * ‖F (toC2Pair Y)‖ ^ 2) :=
            mul_le_mul_of_nonneg_right h1 hnn
        _ = α₁⁻¹ * ((phi1 (α₁ / 2) Y.1 ^ 2 * phi1 (α₂ / 2) Y.2 ^ 2) * ‖F (toC2Pair Y)‖ ^ 2) := by
            ring
  have hi_1 : Integrable (fun Y : V4 ↦
      (phi1 (1 / 2) Y.1 ^ 2 * phi1 (α₂ / 2) Y.2 ^ 2) * ‖F (toC2Pair Y)‖ ^ 2) := by
    refine (hi_p.const_mul α₁⁻¹).mono'
      (((((measurable_phi1 (1 / 2)).comp measurable_fst).pow_const 2).mul
        (((measurable_phi1 (α₂ / 2)).comp measurable_snd).pow_const 2)).mul
        (hFm2.comp measurable_toC2Pair)).aestronglyMeasurable
      (Filter.Eventually.of_forall fun Y ↦ ?_)
    rw [Real.norm_of_nonneg (by positivity)]
    exact hpt Y
  have hi_mu1 : Integrable (fun u ↦ ‖F u‖ ^ 2) (muAlpha2 1 α₂) :=
    (integrable_muAlpha2_iff hFm2).2 hi_1
  have hmu1_eq : muAlpha2 1 α₂ = gaussC.prod (muAlpha α₂) := by
    rw [muAlpha2, muAlpha_one]
  have hi_g : Integrable (fun u ↦ ‖F u‖ ^ 2) (gaussC.prod (muAlpha α₂)) := by
    rwa [← hmu1_eq]
  refine ⟨hi_g, ?_⟩
  rw [← hmu1_eq, integral_muAlpha2_eq_phi hi_mu1.aestronglyMeasurable,
    integral_muAlpha2_eq_phi hFi.aestronglyMeasurable, ← integral_const_mul]
  simpa [smul_eq_mul] using integral_mono hi_1 (hi_p.const_mul α₁⁻¹) hpt

/-- Fibrewise Bessel inequality + first-coordinate density comparison:
`∑ i ∈ S, ∫ ‖wickCoeff1 i F z₂‖² ∂(muAlpha α₂) ≤ α₁⁻¹ * ∫ ‖F u‖² ∂(muAlpha2 α₁ α₂)`. -/
theorem sum_norm_wickCoeff1_sq_le {α₁ α₂ : ℝ} (hα₁0 : 0 < α₁) (hα₁1 : α₁ ≤ 1)
    (S : Finset (ℕ × ℕ)) {F : ℂ × ℂ → ℂ} (hFm : Measurable F)
    (hFi : Integrable (fun u ↦ ‖F u‖ ^ 2) (muAlpha2 α₁ α₂)) :
    (∀ i, Integrable (fun z₂ ↦ ‖wickCoeff1 i F z₂‖ ^ 2) (muAlpha α₂)) ∧
      ∑ i ∈ S, ∫ z₂, ‖wickCoeff1 i F z₂‖ ^ 2 ∂(muAlpha α₂) ≤
        α₁⁻¹ * ∫ u, ‖F u‖ ^ 2 ∂(muAlpha2 α₁ α₂) := by
  obtain ⟨hi_g, hle_g⟩ := integral_norm_sq_gaussC_prod_le hα₁0 hα₁1 hFm hFi
  have hae_fib : ∀ᵐ z₂ ∂(muAlpha α₂), Integrable (fun z₁ ↦ ‖F (z₁, z₂)‖ ^ 2) gaussC :=
    hi_g.prod_left_ae
  have hae_memLp : ∀ᵐ z₂ ∂(muAlpha α₂), MemLp (fun z₁ ↦ F (z₁, z₂)) 2 gaussC := by
    filter_upwards [hae_fib] with z₂ hz₂
    have hm1 : Measurable fun z₁ : ℂ ↦ F (z₁, z₂) :=
      hFm.comp (measurable_id.prodMk measurable_const)
    exact (memLp_two_iff_integrable_sq_norm hm1.aestronglyMeasurable).2 hz₂
  have hsingle_le : ∀ i, ∀ᵐ z₂ ∂(muAlpha α₂),
      ‖wickCoeff1 i F z₂‖ ^ 2 ≤ ∫ z₁, ‖F (z₁, z₂)‖ ^ 2 ∂gaussC := by
    intro i
    filter_upwards [hae_memLp] with z₂ hlp
    have hin : wickCoeff1 i F z₂ = ⟪hvec i, hlp.toLp (fun z₁ ↦ F (z₁, z₂))⟫_ℂ := by
      rw [hvec, inner_toLp]; rfl
    rw [hin]
    have h1 := pow_le_pow_left₀ (norm_nonneg _)
      (norm_inner_le_norm (𝕜 := ℂ) (hvec i) (hlp.toLp (fun z₁ ↦ F (z₁, z₂)))) 2
    have hn1 : ‖hvec i‖ = 1 := orthonormal_hvec.1 i
    have hn2 : ‖hlp.toLp (fun z₁ ↦ F (z₁, z₂))‖ ^ 2 = ∫ z₁, ‖F (z₁, z₂)‖ ^ 2 ∂gaussC := by
      calc ‖hlp.toLp (fun z₁ ↦ F (z₁, z₂))‖ ^ 2
          = RCLike.re ⟪hlp.toLp (fun z₁ ↦ F (z₁, z₂)), hlp.toLp (fun z₁ ↦ F (z₁, z₂))⟫_ℂ :=
            norm_sq_eq_re_inner (𝕜 := ℂ) _
        _ = ∫ z₁, ‖F (z₁, z₂)‖ ^ 2 ∂gaussC := by
            rw [L2.inner_def, ← integral_re (L2.integrable_inner (𝕜 := ℂ) _ _)]
            refine integral_congr_ae ?_
            filter_upwards [hlp.coeFn_toLp] with z₁ hz₁
            rw [hz₁, ← norm_sq_eq_re_inner]
    rw [hn1, one_mul] at h1
    rwa [← hn2]
  have hint_fib : Integrable (fun z₂ ↦ ∫ z₁, ‖F (z₁, z₂)‖ ^ 2 ∂gaussC) (muAlpha α₂) :=
    hi_g.integral_prod_right
  have hint_i : ∀ i, Integrable (fun z₂ ↦ ‖wickCoeff1 i F z₂‖ ^ 2) (muAlpha α₂) := fun i ↦ by
    refine hint_fib.mono' ((measurable_wickCoeff1 i hFm).norm.pow_const 2).aestronglyMeasurable ?_
    filter_upwards [hsingle_le i] with z₂ hz₂
    rw [Real.norm_of_nonneg (sq_nonneg _)]
    exact hz₂
  refine ⟨hint_i, ?_⟩
  rw [← MeasureTheory.integral_finsetSum _ (fun i _ ↦ hint_i i)]
  have hbessel : ∀ᵐ z₂ ∂(muAlpha α₂),
      ∑ i ∈ S, ‖wickCoeff1 i F z₂‖ ^ 2 ≤ ∫ z₁, ‖F (z₁, z₂)‖ ^ 2 ∂gaussC := by
    filter_upwards [hae_memLp] with z₂ hlp
    have hin : ∀ i, wickCoeff1 i F z₂ = ⟪hvec i, hlp.toLp (fun z₁ ↦ F (z₁, z₂))⟫_ℂ := fun i ↦ by
      rw [hvec, inner_toLp]; rfl
    simp_rw [hin]
    have hb := orthonormal_hvec.sum_inner_products_le (s := S)
      (hlp.toLp (fun z₁ ↦ F (z₁, z₂)))
    have hn2 : ‖hlp.toLp (fun z₁ ↦ F (z₁, z₂))‖ ^ 2 = ∫ z₁, ‖F (z₁, z₂)‖ ^ 2 ∂gaussC := by
      calc ‖hlp.toLp (fun z₁ ↦ F (z₁, z₂))‖ ^ 2
          = RCLike.re ⟪hlp.toLp (fun z₁ ↦ F (z₁, z₂)), hlp.toLp (fun z₁ ↦ F (z₁, z₂))⟫_ℂ :=
            norm_sq_eq_re_inner (𝕜 := ℂ) _
        _ = ∫ z₁, ‖F (z₁, z₂)‖ ^ 2 ∂gaussC := by
            rw [L2.inner_def, ← integral_re (L2.integrable_inner (𝕜 := ℂ) _ _)]
            refine integral_congr_ae ?_
            filter_upwards [hlp.coeFn_toLp] with z₁ hz₁
            rw [hz₁, ← norm_sq_eq_re_inner]
    rwa [← hn2]
  have hint_sum : Integrable (fun z₂ ↦ ∑ i ∈ S, ‖wickCoeff1 i F z₂‖ ^ 2) (muAlpha α₂) :=
    integrable_finsetSum _ fun i _ ↦ hint_i i
  refine (integral_mono_ae hint_sum hint_fib hbessel).trans ?_
  rw [← integral_prod_symm _ hi_g]
  exact hle_g

lemma detCost1_le_zero {α : ℝ} (hα0 : 0 < α) (hα2 : α < 2) (u : ℝ) :
    detCost1 α u ≤ detCost1 α 0 := by
  unfold detCost1
  have h0 : 0 < 1 - α / 2 := by linarith
  simp only [ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true, zero_pow, mul_zero, add_zero]
  exact one_div_le_one_div_of_le (by positivity)
    (mul_le_mul_of_nonneg_left (by nlinarith [sq_nonneg u]) hα0.le)

/-- Mixed standard-Wick (coordinate 1, finite index set `S`) and weighted-Schur (coordinate 2)
holomorphic correlation. -/
def wick1Pair (S : Finset (ℕ × ℕ)) (F G : ℂ × ℂ → ℂ) (a₁ a₂ : ℂ) : ℂ :=
  ∑ i ∈ S, a₁ ^ (i.1 + i.2) * Hhol1 (wickCoeff1 i F) (wickCoeff1 i G) a₂

/-- **Mixed Wick–Schur circle bound**: when `S` consists of standard Hermite indices of total
degree `i.1 + i.2 ≤ d`, `0 < α₁ ≤ 1`, `0 < α₂ < 2`, `Admissible1 α₂ a₂`, and `‖a₁‖ ≤ M` (`1 ≤ M`),
the mixed pairing is bounded by `detCost1 α₂ 0 * α₁⁻¹ * M ^ d * ‖F‖_{α₁,α₂} * ‖G‖_{α₁,α₂}`. -/
theorem norm_wick1Pair_le {α₁ α₂ : ℝ} (hα₁0 : 0 < α₁) (hα₁1 : α₁ ≤ 1)
    (hα₂0 : 0 < α₂) (hα₂2 : α₂ < 2)
    {S : Finset (ℕ × ℕ)} {d : ℕ} (hdeg : ∀ i ∈ S, i.1 + i.2 ≤ d)
    {a₁ a₂ : ℂ} {M : ℝ} (hM1 : 1 ≤ M) (ha₁ : ‖a₁‖ ≤ M) (hadm₂ : Admissible1 α₂ a₂)
    {F G : ℂ × ℂ → ℂ} (hFm : Measurable F) (hGm : Measurable G)
    (hFi : Integrable (fun u ↦ ‖F u‖ ^ 2) (muAlpha2 α₁ α₂))
    (hGi : Integrable (fun u ↦ ‖G u‖ ^ 2) (muAlpha2 α₁ α₂)) :
    ‖wick1Pair S F G a₁ a₂‖ ≤
      detCost1 α₂ 0 * M ^ d *
        (α₁⁻¹ * ((∫ u, ‖F u‖ ^ 2 ∂(muAlpha2 α₁ α₂)) +
          (∫ u, ‖G u‖ ^ 2 ∂(muAlpha2 α₁ α₂))) / 2) := by
  obtain ⟨hiF, hsumF⟩ := sum_norm_wickCoeff1_sq_le hα₁0 hα₁1 S hFm hFi
  obtain ⟨hiG, hsumG⟩ := sum_norm_wickCoeff1_sq_le hα₁0 hα₁1 S hGm hGi
  have hdc0 : 0 ≤ detCost1 α₂ 0 := by
    unfold detCost1
    have : 0 < 1 - α₂ / 2 := by linarith
    positivity
  have hM0 : 0 ≤ M ^ d := pow_nonneg (zero_le_one.trans hM1) d
  unfold wick1Pair
  refine (norm_sum_le S _).trans ?_
  have hterm : ∀ i ∈ S,
      ‖a₁ ^ (i.1 + i.2) * Hhol1 (wickCoeff1 i F) (wickCoeff1 i G) a₂‖ ≤
        M ^ d * ((detCost1 α₂ 0 / 2) *
          ((∫ z₂, ‖wickCoeff1 i F z₂‖ ^ 2 ∂(muAlpha α₂)) +
            (∫ z₂, ‖wickCoeff1 i G z₂‖ ^ 2 ∂(muAlpha α₂)))) := by
    intro i hi
    rw [norm_mul, norm_pow]
    have hpow : ‖a₁‖ ^ (i.1 + i.2) ≤ M ^ d :=
      (pow_le_pow_left₀ (norm_nonneg a₁) ha₁ _).trans (pow_le_pow_right₀ hM1 (hdeg i hi))
    have h1 := norm_Hhol1_le hα₂0 hadm₂ (measurable_wickCoeff1 i hFm)
      (measurable_wickCoeff1 i hGm) (hiF i) (hiG i)
    have h2 : detCost1 α₂ ‖a₂‖ ≤ detCost1 α₂ 0 := detCost1_le_zero hα₂0 hα₂2 ‖a₂‖
    set x := √(∫ z₂, ‖wickCoeff1 i F z₂‖ ^ 2 ∂(muAlpha α₂))
    set y := √(∫ z₂, ‖wickCoeff1 i G z₂‖ ^ 2 ∂(muAlpha α₂))
    have hx2 : x ^ 2 = ∫ z₂, ‖wickCoeff1 i F z₂‖ ^ 2 ∂(muAlpha α₂) :=
      Real.sq_sqrt (integral_nonneg fun _ ↦ sq_nonneg _)
    have hy2 : y ^ 2 = ∫ z₂, ‖wickCoeff1 i G z₂‖ ^ 2 ∂(muAlpha α₂) :=
      Real.sq_sqrt (integral_nonneg fun _ ↦ sq_nonneg _)
    have hxy : x * y ≤ (x ^ 2 + y ^ 2) / 2 := by nlinarith [sq_nonneg (x - y)]
    have hH : ‖Hhol1 (wickCoeff1 i F) (wickCoeff1 i G) a₂‖ ≤
        (detCost1 α₂ 0 / 2) * (x ^ 2 + y ^ 2) := by
      have h1' : ‖Hhol1 (wickCoeff1 i F) (wickCoeff1 i G) a₂‖ ≤ detCost1 α₂ ‖a₂‖ * (x * y) := by
        simpa only [mul_assoc] using h1
      have hxy0 : 0 ≤ x * y := mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)
      have hstep := h1'.trans ((mul_le_mul_of_nonneg_right h2 hxy0).trans
        (mul_le_mul_of_nonneg_left hxy hdc0))
      linarith
    rw [hx2, hy2] at hH
    exact mul_le_mul hpow hH (norm_nonneg _) hM0
  refine (sum_le_sum hterm).trans ?_
  rw [← mul_sum]
  have hsum_in :
      ∑ i ∈ S, (detCost1 α₂ 0 / 2) *
          ((∫ z₂, ‖wickCoeff1 i F z₂‖ ^ 2 ∂(muAlpha α₂)) +
            (∫ z₂, ‖wickCoeff1 i G z₂‖ ^ 2 ∂(muAlpha α₂))) ≤
        detCost1 α₂ 0 *
          (α₁⁻¹ * ((∫ u, ‖F u‖ ^ 2 ∂(muAlpha2 α₁ α₂)) +
            (∫ u, ‖G u‖ ^ 2 ∂(muAlpha2 α₁ α₂))) / 2) := by
    rw [← mul_sum, sum_add_distrib]
    nlinarith [hsumF, hsumG, hdc0]
  exact (mul_le_mul_of_nonneg_left hsum_in hM0).trans_eq (by ring)

end

end Grothe.Upper.Weighted
