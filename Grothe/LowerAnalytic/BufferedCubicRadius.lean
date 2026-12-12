-- Grothe/LowerAnalytic/BufferedCubicRadius.lean
import Grothe.LowerAnalytic.HalfTiltRemote
import Grothe.LowerAnalytic.ThirdChaosBridge

/-!
# All-buffer complex PVD and exact remote cubic energy cap

This module connects the sharp third-chaos `L¹`–`L²` bounds (`ThirdChaosBridge.lean`) and Hilbert
`H₂,₁` projection bounds (`WitnessCap.lean`) to the coordinate-frame fibre theory
(`RowGaussian.lean`):

1. **Remote residual scale bounds** (`norm_pres_lt_sqrt_pi_div_two`,
   `norm_pres_le_sqrt_pi_div_two`): in the coordinate-frame fibre decomposition,
   `‖pres‖ < √π / 2`.
2. **All-buffer complex PVD** (`Circular.buffered_first_moment_le_sqrt_pi_div_two`,
   `buffered_norm_H21_le_sqrt_pi_div_two`):
   for every circular cubic `(a, b)` (`Chaos3 a`, `Circular J a b`) and every `σ : ℝ`,
   `∫ x, (∫ z : ℂ, √((eval x a + σ * z.re)^2 + (eval x b + σ * z.im)^2) ∂gaussC) ∂(stdGaussian d)`
   `≤ (√π / 2) * √(gaussE d (radU a b) + σ^2)`, by the weighted Janson
   inequality. The two independent real buffer coordinates have weight three,
   so the sum stays in one eigenspace. The comparison works in every positive
   order, including for pairs without circular symmetry.
3. **Joint energy bound** (`pair_response_energy_le_pi_div_four`):
   write `p` for the remote cubic of a response `u` and `v` for the real orthogonal
   projection of its visible `z` coefficient onto purely imaginary remote (1,1)
   quadratics. Put `E(u) = ‖p‖² + ‖v‖² + (Re ⟪ζ₀,u⟫)²`. Testing each response
   separately and polarizing gives `E(h) + E(k) ≤ π/4`, strictly if either cubic
   component of either response is nonzero. Keeping the aligned linear term of
   `h` and the two cubic terms of `k` gives `pres_skew_energy_le_pi_div_four`.
   Dropping `‖v‖²` gives the remote cap used by `circularSharedReduction_frame_sharp`.
-/

set_option warningAsError true

open MeasureTheory ProbabilityTheory Real Set MvPolynomial Grothe.Lower
open scoped ComplexConjugate

namespace Grothe.LowerAnalytic

noncomputable section

/-! ### Section 1: Remote residual scale bounds in the coordinate frame -/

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

/-! ### Section 2: A fresh Gaussian pair with the weight of the original chaos -/

private lemma pderiv_rename_of_notMem_range {ι κ : Type*} [DecidableEq κ] (f : ι → κ) {k : κ}
    (hk : k ∉ Set.range f) (p : MvPolynomial ι ℝ) :
    pderiv k (rename f p) = 0 := by
  induction p using MvPolynomial.induction_on with
  | C a => simp
  | add p q hp hq => simp [map_add, hp, hq]
  | mul_X p i hp =>
    have hne : f i ≠ k := fun h ↦ hk ⟨i, h⟩
    simp [map_mul, rename_X, hp, pderiv_X_of_ne hne]

private lemma notMem_range_castAdd {d₁ d₂ : ℕ} (j : Fin d₂) :
    Fin.natAdd d₁ j ∉ Set.range (Fin.castAdd d₂) := by
  rintro ⟨i, hi⟩
  have h := congrArg Fin.val hi
  simp only [Fin.val_castAdd, Fin.val_natAdd] at h
  omega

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

section buffer

variable {n d : ℕ} {a b : MvPolynomial (Fin n) ℝ}

private def bufferWeight (n d : ℕ) : Fin (n + 2) → ℕ :=
  Fin.addCases (fun _ : Fin n ↦ 1) (fun _ : Fin 2 ↦ d)

private def buffered (a : MvPolynomial (Fin n) ℝ) (s : ℝ) (j : Fin 2) :
    MvPolynomial (Fin (n + 2)) ℝ :=
  rename (Fin.castAdd 2) a + C s * X (Fin.natAdd n j)

private lemma buffered_chaos (ha : Grothe.Janson.WienerChaos d a) (hd : 0 < d)
    (s : ℝ) (j : Fin 2) :
    Grothe.Janson.WeightedChaos (bufferWeight n d) d (buffered a s j) := by
  have hw (i : Fin (n + 2)) : 0 < bufferWeight n d i := by
    cases i using Fin.addCases <;> simp [bufferWeight, hd]
  have hL : Grothe.Janson.WeightedChaos (bufferWeight n d) d
      (rename (Fin.castAdd 2) a) := by
    refine ⟨hw, ?_⟩
    rw [Grothe.Janson.weightedNumber, Fin.sum_univ_add]
    have hzero (l : Fin 2) : pderiv (Fin.natAdd n l) (rename (Fin.castAdd 2) a) = 0 :=
      pderiv_rename_of_notMem_range _ (notMem_range_castAdd l) _
    have h := congrArg (rename (Fin.castAdd 2)) ha.weighted.eig
    simp only [Grothe.Janson.weightedNumber, map_sum, map_mul, map_sub, map_natCast,
      rename_X, Nat.cast_one] at h
    simpa only [hzero, map_zero, mul_zero, sub_zero, Finset.sum_const_zero, add_zero,
      bufferWeight, Fin.addCases_left, Nat.cast_one, map_one, one_mul,
      pderiv_rename (Fin.castAdd_injective n 2)] using h
  have hR : Grothe.Janson.WeightedChaos (bufferWeight n d) d
      (X (Fin.natAdd n j) : MvPolynomial (Fin (n + 2)) ℝ) := by
    refine ⟨hw, ?_⟩
    rw [Grothe.Janson.weightedNumber, Finset.sum_eq_single (Fin.natAdd n j)]
    · simp [bufferWeight]
    · intro k _ hne
      rw [pderiv_X_of_ne (Ne.symm hne), map_zero, mul_zero, sub_zero, mul_zero]
    · simp
  exact hL.add (hR.const_mul s)

private lemma eval_buffered (a : MvPolynomial (Fin n) ℝ) (s : ℝ) (j : Fin 2)
    (x : Fin n → ℝ) (y : Fin 2 → ℝ) :
    eval (joinFin n 2 (x, y)) (buffered a s j) = eval x a + s * y j := by
  have he : joinFin n 2 (x, y) ∘ Fin.castAdd 2 = x := funext (joinFin_castAdd x y)
  rw [buffered, map_add, map_mul, eval_C, eval_X, eval_rename, he, joinFin_natAdd]

private lemma buffered_second (a : MvPolynomial (Fin n) ℝ) (s : ℝ) (j : Fin 2) :
    gaussE (n + 2) (buffered a s j ^ 2) = gaussE n (a ^ 2) + s ^ 2 := by
  let i := Fin.natAdd n j
  let R := rename (Fin.castAdd 2) a
  have hr : gaussE (n + 2) (R ^ 2) = gaussE n (a ^ 2) := by
    rw [gaussE_apply, integral_stdGaussian_add (d₁ := n) (d₂ := 2) (integrable_eval _),
      gaussE_apply]
    refine integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_)
    have he (y : Fin 2 → ℝ) : joinFin n 2 (x, y) ∘ Fin.castAdd 2 = x :=
      funext (joinFin_castAdd x y)
    simp only [R, map_pow, eval_rename, he, integral_const, probReal_univ, one_smul]
  have hz : gaussE (n + 2) (X i * R) = 0 := by
    rw [(gaussE_isGaussianExpectation _).ibp, pderiv_rename_of_notMem_range _
      (notMem_range_castAdd j), map_zero]
  have hx : buffered a s j ^ 2 = R ^ 2 + C (2*s) * (X i * R) + C (s^2) * X i ^ 2 := by
    change (R + C s * X i) ^ 2 = _
    rw [map_mul, map_ofNat, map_pow]
    ring
  rw [hx, map_add, map_add, C_mul_apply, C_mul_apply, hr, hz, gE_X_sq]
  ring

private lemma buffered_nonlinear (ha : Grothe.Janson.Nonlinear a) (s : ℝ) (j : Fin 2) :
    Grothe.Janson.Nonlinear (buffered a s j) := by
  obtain ⟨i, x, y, hxy⟩ := ha
  have he (z : Fin n → ℝ) :
      eval (joinFin n 2 (z, 0)) (pderiv (Fin.castAdd 2 i) (buffered a s j)) =
        eval z (pderiv i a) := by
    have hne : Fin.natAdd n j ≠ Fin.castAdd 2 i :=
      fun h ↦ notMem_range_castAdd j ⟨i, h.symm⟩
    rw [buffered, map_add, pderiv_C_mul, pderiv_X_of_ne hne, mul_zero, add_zero,
      pderiv_rename (Fin.castAdd_injective n 2), eval_rename,
      show joinFin n 2 (z, 0) ∘ Fin.castAdd 2 = z from funext (joinFin_castAdd z 0)]
  refine ⟨Fin.castAdd 2 i, joinFin n 2 (x, 0), joinFin n 2 (y, 0), ?_⟩
  rwa [he, he]

private lemma buffered_variance (a b : MvPolynomial (Fin n) ℝ) (σ : ℝ) :
    Grothe.Janson.gaussE (n + 2)
      (buffered a (σ / √2) 0 ^ 2 + buffered b (σ / √2) 1 ^ 2) =
      gaussE n (radU a b) + σ ^ 2 := by
  let s := σ / √2
  let A := buffered a s 0
  let B := buffered b s 1
  rw [Grothe.Janson.gaussE_apply]
  change (∫ x, eval x (A ^ 2 + B ^ 2) ∂stdGaussian (n + 2)) = _
  rw [← gaussE_apply, map_add, buffered_second, buffered_second, radU, map_add, ← sq,
    ← sq b, show s ^ 2 = σ ^ 2 / 2 by rw [show s = σ / √2 from rfl, div_pow,
      Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)]]
  ring

private lemma buffered_integral (a b : MvPolynomial (Fin n) ℝ) (σ : ℝ) :
    ∫ x, (∫ z : ℂ, √((eval x a + σ * z.re) ^ 2 + (eval x b + σ * z.im) ^ 2) ∂gaussC)
      ∂(stdGaussian n) = ∫ x, √(eval x (buffered a (σ / √2) 0) ^ 2 +
        eval x (buffered b (σ / √2) 1) ^ 2) ∂Grothe.Janson.stdGaussian (n + 2) := by
  let s := σ / √2
  let A := buffered a s 0
  let B := buffered b s 1
  have hi : Integrable (fun x ↦ √(eval x A ^ 2 + eval x B ^ 2)) (stdGaussian (n + 2)) := by
    simpa only [radU, map_add, map_mul, sq] using
      integrable_sqrt (eval_radU_nonneg A B) (integrable_eval _)
  change _ = ∫ x, √(eval x A ^ 2 + eval x B ^ 2) ∂stdGaussian (n + 2)
  rw [integral_stdGaussian_add hi]
  refine integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_)
  dsimp only
  rw [integral_gaussC_of_continuous _ (by fun_prop)]
  refine integral_congr_ae (Filter.Eventually.of_forall fun y ↦ ?_)
  dsimp only [A, B, s]
  rw [eval_buffered, eval_buffered]
  simp [toC, Complex.div_ofReal_re, Complex.div_ofReal_im]
  ring_nf

/-- Adding an independent standard complex Gaussian preserves the sharp first-moment
comparison for two real polynomials of the same positive Hermite order. No circularity
or independence of the two polynomial components is required. -/
theorem buffered_pair_first_moment (ha : Grothe.Janson.WienerChaos d a)
    (hb : Grothe.Janson.WienerChaos d b) (hd : 0 < d) (σ : ℝ) :
    ∫ x, (∫ z : ℂ, √((eval x a + σ * z.re) ^ 2 + (eval x b + σ * z.im) ^ 2) ∂gaussC)
      ∂(stdGaussian n) ≤ (√Real.pi / 2) * √(gaussE n (radU a b) + σ ^ 2) := by
  rw [buffered_integral, ← buffered_variance]
  exact (buffered_chaos ha hd _ _).pair_l1_le (buffered_chaos hb hd _ _) hd

/-- Independent linear Gaussian noise preserves strictness for nonzero pairs in higher chaos. -/
theorem buffered_pair_first_moment_lt (ha : Grothe.Janson.WienerChaos d a)
    (hb : Grothe.Janson.WienerChaos d b) (hd : 1 < d) (hne : a ≠ 0 ∨ b ≠ 0) (σ : ℝ) :
    ∫ x, (∫ z : ℂ, √((eval x a + σ * z.re) ^ 2 + (eval x b + σ * z.im) ^ 2) ∂gaussC)
      ∂(stdGaussian n) < (√Real.pi / 2) * √(gaussE n (radU a b) + σ ^ 2) := by
  have hd' : 0 < d := by omega
  rw [buffered_integral, ← buffered_variance]
  refine (buffered_chaos ha hd' _ _).pair_l1_lt (buffered_chaos hb hd' _ _) hd' ?_
  exact hne.imp (fun h ↦ buffered_nonlinear (ha.nonlinear hd h) _ _)
    (fun h ↦ buffered_nonlinear (hb.nonlinear hd h) _ _)

end buffer

/-- **All-buffer complex PVD**: for any circular cubic `(a, b)` (`Chaos3 a`, `Circular J a b`) and
any real buffer amplitude `σ : ℝ`,
`∫ x, (∫ z : ℂ, √((eval x a + σ * z.re)^2 + (eval x b + σ * z.im)^2) ∂gaussC) ∂(stdGaussian d)`
`≤ (√π / 2) * √(gaussE d (radU a b) + σ^2)`. -/
theorem Circular.buffered_first_moment_le_sqrt_pi_div_two {d : ℕ} {J : Fin d → Fin d → ℝ}
    {a b : MvPolynomial (Fin d) ℝ} (hc : Circular J a b) (ha : Chaos3 a) (σ : ℝ) :
    ∫ x, (∫ z : ℂ, √((eval x a + σ * z.re) ^ 2 + (eval x b + σ * z.im) ^ 2) ∂gaussC)
        ∂(stdGaussian d)
      ≤ (√Real.pi / 2) * √(gaussE d (radU a b) + σ ^ 2) := by
  exact buffered_pair_first_moment ha.wienerChaos (hc.chaos3_right ha).wienerChaos
    (by norm_num) σ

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

/-- Use the Wick representation without normalizing. This also covers the zero cubic. -/
private lemma buffered_H21_repr (n : ℕ) {ψ : L2G n} (hψ : ψ ∈ H21 n) (σ : ℝ) :
    ∃ a b : MvPolynomial (Fin (n + n)) ℝ, Chaos3 a ∧ Circular (Jstd n) a b ∧
      gaussE (n + n) (radU a b) = ‖ψ‖ ^ 2 ∧
      (∫ x, (∫ z : ℂ, ‖ψ x + (σ : ℂ) * z‖ ∂gaussC) ∂(stdGaussian (n + n))) =
        ∫ x, (∫ z : ℂ, √((eval x a + σ * z.re) ^ 2 + (eval x b + σ * z.im) ^ 2) ∂gaussC)
          ∂(stdGaussian (n + n)) := by
  obtain ⟨c, rfl⟩ := exists_wick_repr n hψ
  refine ⟨reP n c, imP n c, chaos3_reP n c, circular_reP_imP n c, ?_, ?_⟩
  · rw [gaussE_apply, norm_sq_eq_integral]
    refine integral_congr_ae ?_
    filter_upwards [repr_ae n c] with x hx
    rw [hx, Complex.sq_norm, Complex.normSq_mk, radU, map_add, map_mul, map_mul]
  · refine integral_congr_ae ?_
    filter_upwards [repr_ae n c] with x hx
    rw [hx]
    refine integral_congr_ae (Filter.Eventually.of_forall fun z ↦ ?_)
    dsimp only
    rw [Complex.norm_def, Complex.normSq_apply]
    congr 1
    simp only [Complex.add_re, Complex.add_im, Complex.re_ofReal_mul, Complex.im_ofReal_mul]
    ring

/-- The buffered bound on `H₂,₁` is strict at every finite amplitude if the cubic is nonzero. -/
theorem buffered_norm_H21_lt_sqrt_pi_div_two (n : ℕ) {ψ : L2G n} (hψ : ψ ∈ H21 n)
    (h0 : ψ ≠ 0) (σ : ℝ) :
    ∫ x, (∫ z : ℂ, ‖ψ x + (σ : ℂ) * z‖ ∂gaussC) ∂(stdGaussian (n + n))
      < (√Real.pi / 2) * √(‖ψ‖ ^ 2 + σ ^ 2) := by
  obtain ⟨a, b, ha, hc, hvar, he⟩ := buffered_H21_repr n hψ σ
  rw [he, ← hvar]
  refine buffered_pair_first_moment_lt ha.wienerChaos
    (hc.chaos3_right ha).wienerChaos (by norm_num) ?_ σ
  by_contra! h
  rw [h.1, h.2] at hvar
  simp [radU] at hvar
  exact (sq_pos_of_pos (norm_pos_iff.mpr h0)).ne hvar

/-- **All-buffer `L¹`–`L²` inequality on `H₂,₁`**: for every `ψ ∈ H21 n` and `σ : ℝ`,
`∫ x, (∫ z : ℂ, ‖ψ x + (σ : ℂ) * z‖ ∂gaussC) ∂(stdGaussian (n + n))`
`≤ (√π / 2) * √(‖ψ‖^2 + σ^2)`. -/
theorem buffered_norm_H21_le_sqrt_pi_div_two (n : ℕ) {ψ : L2G n} (hψ : ψ ∈ H21 n) (σ : ℝ) :
    ∫ x, (∫ z : ℂ, ‖ψ x + (σ : ℂ) * z‖ ∂gaussC) ∂(stdGaussian (n + n))
      ≤ (√Real.pi / 2) * √(‖ψ‖ ^ 2 + σ ^ 2) := by
  obtain ⟨a, b, ha, hc, hvar, he⟩ := buffered_H21_repr n hψ σ
  rw [he, ← hvar]
  exact hc.buffered_first_moment_le_sqrt_pi_div_two ha σ

/-- Radial form of `buffered_norm_H21_le_sqrt_pi_div_two`:
`∫ x, (∫ z : ℂ, ‖(‖ψ x‖ : ℂ) + (σ : ℂ) * z‖ ∂gaussC) ∂(stdGaussian (n + n))`
`≤ (√π / 2) * √(‖ψ‖^2 + σ^2)`. -/
theorem buffered_norm_H21_real_le_sqrt_pi_div_two (n : ℕ) {ψ : L2G n} (hψ : ψ ∈ H21 n) (σ : ℝ) :
    ∫ x, (∫ z : ℂ, ‖(‖ψ x‖ : ℂ) + (σ : ℂ) * z‖ ∂gaussC) ∂(stdGaussian (n + n))
      ≤ (√Real.pi / 2) * √(‖ψ‖ ^ 2 + σ ^ 2) := by
  simp_rw [← integral_norm_add_gaussC_eq_norm]
  exact buffered_norm_H21_le_sqrt_pi_div_two n hψ σ

/-! ### Section 3: A joint cap on the remote cubic and a visible quadratic coefficient -/

private lemma integrable_linear {d : ℕ} (a : Fin d → ℝ) :
    Integrable (fun x ↦ ∑ i, a i * x i) (stdGaussian d) := by
  refine (integrable_eval (∑ i, C (a i) * X i)).congr (Filter.Eventually.of_forall fun x ↦ ?_)
  simp only [map_sum, map_mul, eval_C, eval_X]

/-- At fixed remote variables a purely imaginary coefficient costs no variance
when the real part of the visible coefficient is moved to a fresh coordinate. -/
private lemma integral_skew_buffer (u c : ℂ) (hc : c.re = 0) (t : ℝ) :
    (∫ z, ‖(t : ℂ) * z + (u + c * z)‖ ∂gaussC) =
      ∫ z, (∫ w, ‖u + c * z + (t : ℂ) * w‖ ∂gaussC) ∂gaussC := by
  by_cases ht : t = 0
  · simp [ht]
  let s := √(t ^ 2 + c.im ^ 2)
  have hs : 0 < s := by unfold s; positivity
  have he : s ^ 2 = t ^ 2 + c.im ^ 2 := Real.sq_sqrt (by positivity)
  let F (p : ℝ × ℝ) := ‖u + F2 p‖
  have hF : Continuous F := by unfold F F2; fun_prop
  have h₂ := integral_two_linear (d := 2) le_rfl ![t, -c.im] ![c.im, t] s hs
    (by simp [Fin.sum_univ_two, he]) (by simp [Fin.sum_univ_two, he, add_comm])
    (by simp [Fin.sum_univ_two]; ring) F hF
  let a : Fin 4 → ℝ := ![0, -c.im, t, 0]
  let b : Fin 4 → ℝ := ![c.im, 0, 0, t]
  have h₄ := integral_two_linear (d := 4) (by decide) a b s hs
    (by simp [a, Fin.sum_univ_four, he, add_comm])
    (by simp [b, Fin.sum_univ_four, he, add_comm])
    (by simp [a, b, Fin.sum_univ_four]) F hF
  let H (x : Fin 4 → ℝ) := F (∑ i, a i * x i, ∑ i, b i * x i)
  have hi : Integrable H (stdGaussian 4) := by
    exact ((integrable_const u).add (((integrable_linear a).ofReal.add
      ((integrable_linear b).ofReal.mul_const Complex.I)).div_const (↑(√2 : ℝ) : ℂ))).norm
  refine Eq.trans ?_ ((h₂.trans h₄.symm).trans ?_)
  · rw [integral_gaussC_of_continuous _ (by fun_prop)]
    refine integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_)
    dsimp only [F]
    congr 1
    apply Complex.ext <;>
      simp [F2, toC, Fin.sum_univ_two, hc, Complex.div_ofReal_re, Complex.div_ofReal_im] <;> ring
  · have hm : StronglyMeasurable fun p : ℂ × ℂ ↦ ‖u + c * p.1 + (t : ℂ) * p.2‖ :=
      (show Continuous _ by fun_prop).stronglyMeasurable
    rw [integral_stdGaussian_add (d₁ := 2) (d₂ := 2) hi,
      integral_gaussC _ hm.integral_prod_right'.aestronglyMeasurable]
    refine integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_)
    dsimp only
    rw [integral_gaussC_of_continuous _ (by fun_prop)]
    refine integral_congr_ae (Filter.Eventually.of_forall fun y ↦ ?_)
    have h₀ : joinFin 2 2 (x, y) 0 = x 0 := joinFin_castAdd x y 0
    have h₁ : joinFin 2 2 (x, y) 1 = x 1 := joinFin_castAdd x y 1
    have h₂' : joinFin 2 2 (x, y) 2 = y 0 := joinFin_natAdd x y 0
    have h₃ : joinFin 2 2 (x, y) 3 = y 1 := joinFin_natAdd x y 1
    dsimp only [H, F]
    congr 1
    apply Complex.ext <;>
      simp [F2, toC, a, b, Fin.sum_univ_four, h₀, h₁, h₂', h₃, hc,
        Complex.div_ofReal_re, Complex.div_ofReal_im] <;> ring

/-- The purely imaginary part of the remote quadratic space of bidegree (1,1),
viewed as a real subspace. This coefficient multiplies the visible coordinate. -/
def skewQuadratic (n : ℕ) : Submodule ℝ (L2G n) where
  carrier := {u | u ∈ Kspace n 3 ∧ ∀ᵐ y ∂stdGaussian (n + n), (u y).re = 0}
  zero_mem' := by
    refine ⟨Submodule.zero_mem _, ?_⟩
    filter_upwards [Lp.coeFn_zero ℂ 2 (stdGaussian (n + n))] with y hy
    rw [hy]
    rfl
  add_mem' := by
    intro u v hu hv
    refine ⟨Submodule.add_mem _ hu.1 hv.1, ?_⟩
    filter_upwards [Lp.coeFn_add u v, hu.2, hv.2] with y h h₁ h₂
    rw [h, Pi.add_apply, Complex.add_re, h₁, h₂, add_zero]
  smul_mem' := by
    intro r u hu
    refine ⟨((Kspace n 3).restrictScalars ℝ).smul_mem r hu.1, ?_⟩
    filter_upwards [Lp.coeFn_smul r u, hu.2] with y h h₁
    rw [h, Pi.smul_apply, Complex.smul_re, h₁, smul_zero]

instance (n : ℕ) : (skewQuadratic n).HasOrthogonalProjection := by
  have : FiniteDimensional ℝ ((Kspace n 3).restrictScalars ℝ) :=
    Module.Finite.iff_fg.mpr
      (Module.Finite.iff_fg.mp (finiteDimensional_Kspace (n := n) 3)).restrictScalars
  have : FiniteDimensional ℝ (skewQuadratic n) :=
    Submodule.finiteDimensional_of_le (S₂ := (Kspace n 3).restrictScalars ℝ)
      (fun _ hu ↦ hu.1)
  have := Submodule.isComplete_of_finiteDimensional (skewQuadratic n)
  infer_instance

private lemma inner_skew {n : ℕ} (u : L2G n) :
    (inner ℂ ((skewQuadratic n).starProjection u) u).re =
      ‖(skewQuadratic n).starProjection u‖ ^ 2 := by
  set v := (skewQuadratic n).starProjection u
  have hr : inner ℝ v u = ‖v‖ ^ 2 := by
    rw [← real_inner_self_eq_norm_sq v]
    change inner ℝ v u = inner ℝ v ((skewQuadratic n).starProjection u)
    rw [← Submodule.inner_starProjection_left_eq_right,
      Submodule.starProjection_eq_self_iff.mpr ((skewQuadratic n).starProjection_apply_mem u)]
  have hc := norm_add_sq (𝕜 := ℂ) v u
  change ‖v + u‖ ^ 2 = ‖v‖ ^ 2 + 2 * (inner ℂ v u).re + ‖u‖ ^ 2 at hc
  linarith only [hc, norm_add_sq_real v u, hr]

private lemma visible_quadratic_mem {n : ℕ} {v : L2G n} (hv : v ∈ Kspace n 3) :
    T n 3 v ∈ H21 (n + 1) := by
  change v ∈ Submodule.span ℂ (Set.range fun p : Fin n × Fin n ↦ qL n p.1 p.2) at hv
  obtain ⟨c, rfl⟩ := (Submodule.mem_span_range_iff_exists_fun ℂ).mp hv
  rw [map_sum]
  refine Submodule.sum_mem _ fun ⟨i, j⟩ _ ↦ ?_
  rw [map_smul]
  apply Submodule.smul_mem
  have hw : wickL (n + 1) 0 i.succ j.succ = ((√2 : ℝ) : ℂ) • T n 3 (qL n i j) := by
    refine lp_eq_of_joinR (wickL_ae' _ _ _ _) (smul_T_ae _ _ _ (qL_ae n i j)) fun z y ↦ ?_
    rw [wickFn_joinR, tensorFn_joinR]
    simp only [joinR_zc0, joinR_zc_succ, ite_false, fibreB, Matrix.cons_val, Fin.isValue,
      Fin.succ_inj, (Fin.succ_ne_zero _).symm, zero_mul, sub_zero]
    split_ifs <;> ring
  have h := wickL_mem_H21 (n + 1) 0 i.succ j.succ
  rw [hw] at h
  have hs : ((√2 : ℝ) : ℂ) ≠ 0 := by exact_mod_cast sqrt_two_ne
  simpa only [inv_smul_smul₀ hs] using Submodule.smul_mem _ ((√2 : ℝ) : ℂ)⁻¹ h

private lemma skew_lift_norm {n : ℕ} (p v : L2G n) :
    ‖T n 0 p + T n 3 v‖ ^ 2 = ‖p‖ ^ 2 + ‖v‖ ^ 2 := by
  rw [← re_inner_self, inner_add_left, inner_add_right, inner_add_right]
  rw [inner_T, inner_T, inner_T, inner_T, ite_eq_left rfl,
    ite_eq_right (by decide : (0 : Fin 6) ≠ 3), ite_eq_right (by decide : (3 : Fin 6) ≠ 0), ite_eq_left rfl,
    mul_one, mul_zero, mul_zero, mul_one, zero_add, add_zero, Complex.add_re,
    re_inner_self, re_inner_self]

private lemma integral_visible_add_remote {n : ℕ} (t : ℝ) {p v : L2G n}
    (hv : v ∈ skewQuadratic n) :
    (∫ x, ‖(((t : ℂ) • zeta0 n) + (T n 0 p + T n 3 v)) x‖ ∂stdGaussian ((n + 1) + (n + 1))) =
      (∫ x, (∫ w : ℂ, ‖(T n 0 p + T n 3 v) x + (t : ℂ) * w‖ ∂gaussC)
        ∂stdGaussian ((n + 1) + (n + 1))) := by
  let q := T n 0 p + T n 3 v
  have hzeta : ⇑((t : ℂ) • zeta0 n) =ᵐ[stdGaussian ((n + 1) + (n + 1))]
      fun x ↦ (t : ℂ) * (((√2 : ℝ) : ℂ)⁻¹ * zc (n + 1) 0 x) := by
    filter_upwards [Lp.coeFn_smul (t : ℂ) (zeta0 n),
      Lp.coeFn_smul (((√2 : ℝ) : ℂ)⁻¹) (zL (n + 1) 0), zL_ae (n + 1) 0]
      with x h0 h1 h2
    rw [h0, Pi.smul_apply, smul_eq_mul, zeta0, h1, Pi.smul_apply, smul_eq_mul, h2]
  let Q := fun x ↦ tensorFn n (fibreB 0) ⇑p x + tensorFn n (fibreB 3) ⇑v x
  have hQ : ⇑q =ᵐ[stdGaussian ((n + 1) + (n + 1))] Q := by
    filter_upwards [Lp.coeFn_add (T n 0 p) (T n 3 v), Tfun_ae 0 p, Tfun_ae 3 v] with x h h₁ h₂
    change (T n 0 p + T n 3 v) x = _
    rw [h, Pi.add_apply]
    exact congrArg₂ (· + ·) h₁ h₂
  let L := (t : ℂ) • zeta0 n + q
  let A := fun x ↦ ‖(t : ℂ) * (((√2 : ℝ) : ℂ)⁻¹ * zc (n + 1) 0 x) + Q x‖
  let B := fun x ↦ ∫ w, ‖Q x + (t : ℂ) * w‖ ∂gaussC
  have hA : (fun x ↦ ‖L x‖) =ᵐ[stdGaussian ((n + 1) + (n + 1))] A := by
    filter_upwards [Lp.coeFn_add ((t : ℂ) • zeta0 n) q, hzeta, hQ] with x h h₁ h₂
    dsimp only [L, A]
    rw [h, Pi.add_apply, h₁, h₂]
  have hB : (fun x ↦ ∫ w, ‖q x + (t : ℂ) * w‖ ∂gaussC) =ᵐ[stdGaussian ((n + 1) + (n + 1))] B :=
    hQ.mono fun x hx ↦ by dsimp only [B]; rw [hx]
  have hiA := (((Lp.memLp L).integrable one_le_two).norm).congr hA
  have hiB : Integrable B (stdGaussian ((n + 1) + (n + 1))) := by
    have hiZ : Integrable (fun z : ℂ ↦ z) gaussC := integrable_fibreB 3
    have hi := (((Lp.memLp q).integrable one_le_two).comp_fst gaussC).add
      ((hiZ.const_mul (t : ℂ)).comp_snd (stdGaussian ((n + 1) + (n + 1))))
    exact hi.norm.integral_prod_left.congr hB
  change (∫ x, ‖L x‖ ∂_) = _
  rw [integral_congr_ae hA, integral_congr_ae hB, integral_split2 A hiA, integral_split2 B hiB]
  refine integral_congr_ae ?_
  filter_upwards [hv.2] with y hy
  have hs : ((√2 : ℝ) : ℂ) ≠ 0 := by exact_mod_cast sqrt_two_ne
  have he (z : ℂ) : Q (joinR z y) = p y + v y * z := by
    dsimp only [Q]
    rw [tensorFn_joinR, tensorFn_joinR]
    change p y * 1 + v y * z = _
    rw [mul_one]
  simp only [A, B, he, joinR_zc0, inv_mul_cancel_left₀ hs]
  exact integral_skew_buffer (p y) (v y) hy t

/-- Hilbert adjoint of the isometric embedding of the `j`-th fibre. This definition
does not require a choice of pointwise representatives. -/
def fibreAdjoint (n : ℕ) (j : Fin 6) : L2G (n + 1) →L[ℂ] L2G n :=
  ContinuousLinearMap.adjoint ((T n j).mkContinuous 1 (by
    intro x
    rw [one_mul]
    apply le_of_sq_le_sq _ (norm_nonneg _)
    rw [← re_inner_self, inner_T, ite_eq_left rfl, mul_one, re_inner_self]))

private lemma inner_fibreAdjoint {n : ℕ} (j : Fin 6) (p : L2G n) (u : L2G (n + 1)) :
    inner ℂ p (fibreAdjoint n j u) = inner ℂ (T n j p) u :=
  ContinuousLinearMap.adjoint_inner_right _ _ _

/-- The part of the cubic orthogonal to the visible linear term that can
share its Gaussian comparison. The second projection is real-linear. -/
def responseCubic {n : ℕ} (u : L2G (n + 1)) : L2G (n + 1) :=
  T n 0 ((H21 n).starProjection (fibreAdjoint n 0 u)) +
    T n 3 ((skewQuadratic n).starProjection (fibreAdjoint n 3 u))

/-- The real visible linear direction and two mutually orthogonal cubics. -/
def responseEnergy {n : ℕ} (u : L2G (n + 1)) : ℝ :=
  ‖responseCubic u‖ ^ 2 + (inner ℂ (zeta0 n) u).re ^ 2

private lemma response_cubic_pairing {n : ℕ} (u : L2G (n + 1)) :
    (inner ℂ (responseCubic u) u).re = ‖responseCubic u‖ ^ 2 := by
  rw [responseCubic, skew_lift_norm, inner_add_left, Complex.add_re,
    ← inner_fibreAdjoint, ← inner_fibreAdjoint, inner_skew]
  congr 1
  rw [← re_inner_self, ← Submodule.inner_starProjection_left_eq_right,
    Submodule.starProjection_eq_self_iff.mpr ((H21 n).starProjection_apply_mem _)]

/-- A sharp three-term cap for one bounded response, with equality forcing
both its remote cubic and its imaginary quadratic coefficient to vanish. -/
theorem response_energy_le_pi_div_four {n : ℕ} (u : L2G (n + 1))
    (hu : ∀ᵐ x ∂stdGaussian ((n + 1) + (n + 1)), ‖u x‖ ≤ 1) :
    responseEnergy u ≤ Real.pi / 4 ∧
      (responseEnergy u = Real.pi / 4 → responseCubic u = 0) := by
  set p := (H21 n).starProjection (fibreAdjoint n 0 u)
  set v := (skewQuadratic n).starProjection (fibreAdjoint n 3 u)
  have hp : p ∈ H21 n := (H21 n).starProjection_apply_mem _
  have hv : v ∈ skewQuadratic n := (skewQuadratic n).starProjection_apply_mem _
  have hq : responseCubic u ∈ H21 (n + 1) := Submodule.add_mem _
    (HalfTilt.remote_le n (Submodule.mem_map.mpr ⟨p, hp, rfl⟩)) (visible_quadratic_mem hv.1)
  let t := (inner ℂ (zeta0 n) u).re
  let w := (t : ℂ) • zeta0 n + responseCubic u
  have hw : responseEnergy u ≤ ∫ x, ‖w x‖ ∂stdGaussian ((n + 1) + (n + 1)) := by
    calc
      _ = (inner ℂ w u).re := by
        rw [responseEnergy, show w = (t : ℂ) • zeta0 n + responseCubic u from rfl, inner_add_left,
          inner_smul_left, Complex.conj_ofReal, Complex.add_re, Complex.re_ofReal_mul,
          response_cubic_pairing, add_comm, sq t]
      _ ≤ ‖inner ℂ w u‖ := Complex.re_le_norm _
      _ ≤ ∫ x, ‖conj (w x) * u x‖ ∂stdGaussian ((n + 1) + (n + 1)) := by
        rw [inner_L2]; exact norm_integral_le_integral_norm _
      _ ≤ _ := integral_mono_of_nonneg (Filter.Eventually.of_forall fun _ ↦ norm_nonneg _)
        ((Lp.memLp w).integrable one_le_two).norm (by
          filter_upwards [hu] with x hx
          rw [norm_mul, Complex.norm_conj]
          exact mul_le_of_le_one_right (norm_nonneg _) hx)
  have hb := hw.trans_eq (integral_visible_add_remote (p := p) t hv)
  have hweak := hb.trans (buffered_norm_H21_le_sqrt_pi_div_two (n + 1) hq t)
  have hnn : 0 ≤ responseEnergy u := by unfold responseEnergy; positivity
  have hAM : √Real.pi / 2 * √(responseEnergy u) ≤ (Real.pi / 4 + responseEnergy u) / 2 := by
    nlinarith only [sq_nonneg (√Real.pi / 2 - √(responseEnergy u)), Real.sq_sqrt hnn,
      Real.sq_sqrt Real.pi_pos.le]
  refine ⟨?_, ?_⟩
  · linarith only [hweak.trans hAM]
  · intro he
    by_contra hn
    have hs := hb.trans_lt (buffered_norm_H21_lt_sqrt_pi_div_two (n + 1) hq hn t)
    linarith only [he, hs.trans_le hAM]

/-- A six-term joint cap. Applying the single-response bound twice and polarizing
retains all three terms of both the half-sum and the half-difference. -/
theorem pair_response_energy_le_pi_div_four {n : ℕ} (f g : L2G (n + 1))
    (hf : ∀ᵐ x ∂stdGaussian ((n + 1) + (n + 1)), ‖f x‖ ≤ 1)
    (hg : ∀ᵐ x ∂stdGaussian ((n + 1) + (n + 1)), ‖g x‖ ≤ 1) :
    responseEnergy (hOf (n + 1) f g) + responseEnergy (kOf (n + 1) f g) ≤ Real.pi / 4 ∧
      (responseEnergy (hOf (n + 1) f g) + responseEnergy (kOf (n + 1) f g) = Real.pi / 4 →
        responseCubic (hOf (n + 1) f g) = 0 ∧ responseCubic (kOf (n + 1) f g) = 0) := by
  obtain ⟨hf', ef⟩ := response_energy_le_pi_div_four f hf
  obtain ⟨hg', eg⟩ := response_energy_le_pi_div_four g hg
  set h := hOf (n + 1) f g
  set k := kOf (n + 1) f g
  have hp : responseCubic f = responseCubic h + responseCubic k := by
    calc
      _ = responseCubic (h + k) := congrArg _ (hOf_add_kOf _ f g).symm
      _ = _ := by simp only [responseCubic, map_add]; abel
  have hm : responseCubic g = responseCubic h - responseCubic k := by
    calc
      _ = responseCubic (h - k) := congrArg _ (hOf_sub_kOf _ f g).symm
      _ = _ := by simp only [responseCubic, map_sub]; abel
  have hpar : responseEnergy f + responseEnergy g = 2 * (responseEnergy h + responseEnergy k) := by
    have h₁ := congrArg (inner ℂ (zeta0 n)) (hOf_add_kOf (n + 1) f g).symm
    have h₂ := congrArg (inner ℂ (zeta0 n)) (hOf_sub_kOf (n + 1) f g).symm
    rw [inner_add_right] at h₁
    rw [inner_sub_right] at h₂
    unfold responseEnergy
    rw [hp, hm, h₁, h₂, Complex.add_re, Complex.sub_re]
    linarith only [parallelogram_law_with_norm ℂ (responseCubic h) (responseCubic k)]
  refine ⟨by linarith only [hpar, hf', hg'], ?_⟩
  intro he
  rw [ef (by linarith only [hpar, he, hg', hf'])] at hp
  rw [eg (by linarith only [hpar, he, hg', hf'])] at hm
  have hhk := sub_eq_zero.mp hm.symm
  rw [hhk] at hp
  rw [← two_smul ℝ (responseCubic k)] at hp
  have hk := (smul_eq_zero.mp hp.symm).resolve_left (by norm_num)
  exact ⟨hhk.trans hk, hk⟩

section joint

variable {n : ℕ}
    {ft gt : (Fin ((n + 1) + (n + 1)) → ℝ) → ℂ}
    (hfm : Measurable ft) (hgm : Measurable gt)
    (hfb : ∀ x, ‖ft x‖ ≤ 1) (hgb : ∀ x, ‖gt x‖ ≤ 1) (f g : L2G (n + 1))
    (hfa : ⇑f =ᵐ[stdGaussian ((n + 1) + (n + 1))] ft)
    (hga : ⇑g =ᵐ[stdGaussian ((n + 1) + (n + 1))] gt)
    (hP : (H10 (n + 1)).starProjection (hOf (n + 1) f g)
      = ((tOf (n + 1) f g : ℝ) : ℂ) • zeta0 n)

/-- The real orthogonal projection of the visible `z` coefficient of the half-difference
onto purely imaginary remote quadratics of bidegree (1,1). -/
abbrev skewResidual : L2G n := (skewQuadratic n).starProjection (cK hfm hgm hfb hgb 3)

include hfa hga hP

private lemma pres_skew_comparison :
    let E := ‖pres hfm hgm hfb hgb‖ ^ 2 + ‖skewResidual hfm hgm hfb hgb‖ ^ 2 +
      tOf (n + 1) f g ^ 2
    E ≤ Real.pi / 4 ∧
      (E = Real.pi / 4 → pres hfm hgm hfb hgb = 0 ∧ skewResidual hfm hgm hfb hgb = 0) := by
  have hf : ∀ᵐ x ∂stdGaussian ((n + 1) + (n + 1)), ‖f x‖ ≤ 1 :=
    hfa.mono fun x hx ↦ hx.symm ▸ hfb x
  have hg : ∀ᵐ x ∂stdGaussian ((n + 1) + (n + 1)), ‖g x‖ ≤ 1 :=
    hga.mono fun x hx ↦ hx.symm ▸ hgb x
  obtain ⟨hb, he⟩ := pair_response_energy_le_pi_div_four f g hf hg
  set h := hOf (n + 1) f g
  set k := kOf (n + 1) f g
  have hz : (H10 (n + 1)).starProjection (zeta0 n) = zeta0 n :=
    Submodule.starProjection_eq_self_iff.mpr zeta0_mem
  have ht : (inner ℂ (zeta0 n) h).re = tOf (n + 1) f g := by
    rw [← hz, Submodule.inner_starProjection_left_eq_right, hP, inner_smul_right,
      inner_self_eq_norm_sq_to_K, norm_zeta0]
    simp
  have hc (j : Fin 6) : fibreAdjoint n j k = cK hfm hgm hfb hgb j := by
    apply ext_inner_left ℂ
    intro w
    rw [inner_fibreAdjoint]
    exact inner_T_left (measurable_kt hfm hgm) (norm_kt_le hfb hgb) j w k (kOf_ae f g hfa hga)
  have hk : ‖responseCubic k‖ ^ 2 =
      ‖pres hfm hgm hfb hgb‖ ^ 2 + ‖skewResidual hfm hgm hfb hgb‖ ^ 2 := by
    rw [responseCubic, skew_lift_norm, hc, hc]
  have hdrop : ‖pres hfm hgm hfb hgb‖ ^ 2 + ‖skewResidual hfm hgm hfb hgb‖ ^ 2 +
      tOf (n + 1) f g ^ 2 ≤ responseEnergy h + responseEnergy k := by
    rw [← hk, ← ht, responseEnergy, responseEnergy]
    linarith only [sq_nonneg ‖responseCubic h‖, sq_nonneg (inner ℂ (zeta0 n) k).re]
  refine ⟨hdrop.trans hb, fun hEq ↦ ?_⟩
  have hzero := (he (le_antisymm hb (hEq ▸ hdrop))).2
  rw [hzero, norm_zero, zero_pow two_ne_zero] at hk
  exact ⟨norm_eq_zero.mp (by nlinarith only [hk, sq_nonneg ‖skewResidual hfm hgm hfb hgb‖]),
    norm_eq_zero.mp (by nlinarith only [hk, sq_nonneg ‖pres hfm hgm hfb hgb‖])⟩

/-- The aligned joint cap is strict if either retained cubic component is nonzero. -/
theorem pres_skew_energy_lt_pi_div_four
    (hne : pres hfm hgm hfb hgb ≠ 0 ∨ skewResidual hfm hgm hfb hgb ≠ 0) :
    ‖pres hfm hgm hfb hgb‖ ^ 2 + ‖skewResidual hfm hgm hfb hgb‖ ^ 2 +
      tOf (n + 1) f g ^ 2 < Real.pi / 4 := by
  obtain ⟨h, he⟩ := pres_skew_comparison hfm hgm hfb hgb f g hfa hga hP
  exact h.lt_of_ne (fun heq ↦ hne.elim (· (he heq).1) (· (he heq).2))

/-- Joint energy cap retaining the imaginary quadratic coefficient of the visible Gaussian. -/
theorem pres_skew_energy_le_pi_div_four :
    ‖pres hfm hgm hfb hgb‖ ^ 2 + ‖skewResidual hfm hgm hfb hgb‖ ^ 2 +
      tOf (n + 1) f g ^ 2 ≤ Real.pi / 4 :=
  (pres_skew_comparison hfm hgm hfb hgb f g hfa hga hP).1

/-- Dropping the quadratic term gives the remote cap used by the circular reduction. -/
theorem pres_sq_add_tOf_sq_le_pi_div_four :
    ‖pres hfm hgm hfb hgb‖ ^ 2 + tOf (n + 1) f g ^ 2 ≤ Real.pi / 4 := by
  have h := pres_skew_energy_le_pi_div_four hfm hgm hfb hgb f g hfa hga hP
  linarith only [h, sq_nonneg ‖skewResidual hfm hgm hfb hgb‖]

end joint

/-- Sharp physical joint scale in the aligned frame: `physicalScale t τ` together with the
exact uninflated all-amplitude remote cubic energy cap `τ ^ 2 + t ^ 2 ≤ π / 4`. -/
def sharpPhysicalScale (t τ : ℝ) : Prop :=
  physicalScale t τ ∧ τ ^ 2 + t ^ 2 ≤ Real.pi / 4

/-- **Simultaneous circular Gaussian reduction in the aligned frame with the sharp remote cubic
energy cap** `τ ^ 2 + t ^ 2 ≤ π / 4` (`pres_sq_add_tOf_sq_le_pi_div_four`). -/
theorem circularSharedReduction_frame_sharp {n : ℕ} (hn : 0 < n) {e ν : ℝ} (he : epsHat e ν = ε)
    (f g : L2G (n + 1))
    (hf : f ∈ Unimod (stdGaussian ((n + 1) + (n + 1))))
    (hg : g ∈ Unimod (stdGaussian ((n + 1) + (n + 1))))
    (hP : (H10 (n + 1)).starProjection (hOf (n + 1) f g)
      = ((tOf (n + 1) f g : ℝ) : ℂ) • zeta0 n)
    (hcaps : TailNodeCaps (nuHat ν)) :
    CircularSharedReduction rowData (VhatOf (n + 1) e ν f g) (tOf (n + 1) f g) (QhOf (n + 1) f g)
      (vL (n + 1) 0) (sharpPhysicalScale (tOf (n + 1) f g)) := by
  have hfm : Measurable (trunc ⇑f) := measurable_trunc (Lp.stronglyMeasurable f).measurable
  have hgm : Measurable (trunc ⇑g) := measurable_trunc (Lp.stronglyMeasurable g).measurable
  have hfb := norm_trunc_le ⇑f
  have hgb := norm_trunc_le ⇑g
  have hfa : ⇑f =ᵐ[stdGaussian ((n + 1) + (n + 1))] trunc ⇑f := trunc_ae hf
  have hga : ⇑g =ᵐ[stdGaussian ((n + 1) + (n + 1))] trunc ⇑g := trunc_ae hg
  set p := pres hfm hgm hfb hgb
  obtain ⟨A, B, hA, hc, haa, hpA⟩ := poly_rep_H21 n hn (pres_mem hfm hgm hfb hgb)
  set X1 : (Fin (n + n) → ℝ) → ℂ := fun y ↦ (‖p‖ : ℂ) * (⟨eval y A, eval y B⟩ : ℂ) with hX1def
  have hX : ∀ y, ‖X1 y‖ ^ 2 = ‖p‖ ^ 2 * eval y (radU A B) := fun y ↦ by
    rw [hX1def, norm_mul, mul_pow, Complex.norm_real, Real.norm_eq_abs, sq_abs, Complex.sq_norm,
      Complex.normSq_mk, radU]
    simp only [map_add, map_mul]
  have hP_norm : ∀ y, ‖(⟨eval y A, eval y B⟩ : ℂ)‖ = √(eval y (radU A B)) := fun y ↦ by
    rw [← Real.sqrt_sq (norm_nonneg _), Complex.sq_norm, Complex.normSq_mk, radU]
    simp only [map_add, map_mul]
  have hP_meas : AEStronglyMeasurable (fun y : Fin (n + n) → ℝ ↦ (⟨eval y A, eval y B⟩ : ℂ))
      (stdGaussian (n + n)) := by
    have heq : (fun y : Fin (n + n) → ℝ ↦ (⟨eval y A, eval y B⟩ : ℂ))
        = fun y ↦ ((eval y A : ℝ) : ℂ) + ((eval y B : ℝ) : ℂ) * Complex.I := by
      funext y; apply Complex.ext <;> simp
    rw [heq]
    exact (Complex.continuous_ofReal.comp_aestronglyMeasurable
        (integrable_eval A).aestronglyMeasurable).add
      ((Complex.continuous_ofReal.comp_aestronglyMeasurable
        (integrable_eval B).aestronglyMeasurable).mul_const _)
  have hP_int : Integrable (fun y : Fin (n + n) → ℝ ↦ ‖(⟨eval y A, eval y B⟩ : ℂ)‖)
      (stdGaussian (n + n)) := by
    simp_rw [hP_norm]
    exact integrable_sqrt (eval_radU_nonneg A B) (integrable_eval _)
  refine ⟨n + n, Jstd n, A, B, X1, ⇑(X2e hfm hgm hfb hgb), ⇑(X3e hfm hgm hfb hgb), ‖p‖, _,
    hA, haa, hc, gaussian_moments A B hA haa hc, gaussian_gramInputs A B hA haa hc,
    norm_nonneg _, norm_pres_le_93 hfm hgm hfb hgb,
    ⟨⟨norm_pres_le_rho hfm hgm hfb hgb,
      fun k ↦ PhysicalRice.pres_sq_le_priced k hfm hgm hfb hgb f g hfa hga hP⟩,
      pres_sq_add_tOf_sq_le_pi_div_four hfm hgm hfb hgb f g hfa hga hP⟩, hX, ?_⟩
  intro r hr
  obtain ⟨k, hk, rfl⟩ := List.mem_iff_getElem.1 hr
  have hkr : rowData.getD k row01 = rowData[k] := List.getD_eq_getElem _ _ hk
  have hg' := List.all_eq_true.1 rowData_gatesOK _ hr
  simp only [rowGatesOK, Bool.and_eq_true] at hg'
  have hk' : k < rowGates.length := rowGates_consistent.1 ▸ hk
  have hRg := List.all_eq_true.1 rowGates_ok _ (List.getElem_mem hk')
  simp only [Bool.and_eq_true] at hRg
  have hRk : rowR k = (rowGates[k]).2.2.2 := by unfold rowR; rw [List.getD_eq_getElem _ _ hk']
  have hδ := List.all_eq_true.1 rowData_delta_pos _ hr
  simp only [decide_eq_true_eq] at hδ
  have hcaps' := capsHold_rowPot (nuHat ν) k hk (hcaps k hk)
  rw [hkr] at hcaps'
  refine ⟨_, rowSharedWith_frame hfm hgm hfb hgb (rowData[k]) (rowR k) hg'.1.1 hg'.1.2
    (hRk ▸ hRg.1.1) (hRk ▸ hRg.1.2) (hRk ▸ hRg.2) he hcaps' (by exact_mod_cast hδ.le) f g hf hg
    hfa hga hP X1 hpA (fun y ↦ eval y (radU A B)) hX (fun y ↦ eval_radU_nonneg A B y), ?_⟩
  intro σ' hσ'
  have hi := integrable_pot_comp (E := (rowData[k]).E) (R := rowR k) (ℓ := (rowData[k]).ell)
    (β := (rowData[k]).beta) (a := aFib (rowData[k]).b1 (rowData[k]).b2 (rowData[k]).b3)
    (ν := nuHat ν) hg'.1.1 (hRk ▸ hRg.1.1) hP_meas hP_int σ' hσ'
  simpa only [hP_norm] using hi

end

end Grothe.LowerAnalytic
