import Chaos.Core.Radial

/-!
# Gaussian dilation and the absolute moment of a homogeneous function

Compare the Gaussian density with the geometric mean of two dilates. Choosing
their scales using the subgaussian estimate for cosh gives an exponential bound
with no differentiation of an absolute value. The comparison works for any
homogeneous function, including the norm of a vector of homogeneous polynomials.
-/

open MeasureTheory ProbabilityTheory MvPolynomial

namespace Chaos.Core

noncomputable section

namespace Dilation

variable {n : ℕ}

private def density (x : Fin n → ℝ) : ℝ := ∏ i, gaussianPDFReal 0 1 (x i)

private lemma density_nonneg (x : Fin n → ℝ) : 0 ≤ density x :=
  Finset.prod_nonneg fun _ _ ↦ gaussianPDFReal_nonneg _ _ _

private lemma gaussian_density (n : ℕ) :
    stdGaussian n = volume.withDensity (fun x ↦ ENNReal.ofReal (density x)) := by
  apply Measure.pi_eq
  intro s hs
  rw [withDensity_apply _ (MeasurableSet.univ_pi hs), volume_pi, Measure.restrict_pi_pi]
  have hi : Integrable density (Measure.pi fun i ↦ volume.restrict (s i)) :=
    Integrable.fintype_prod (f := fun _ ↦ gaussianPDFReal 0 1)
      fun _ ↦ (integrable_gaussianPDFReal _ _).restrict
  rw [← ofReal_integral_eq_lintegral_ofReal hi (ae_of_all _ density_nonneg)]
  unfold density
  rw [integral_fintype_prod_eq_prod (fun _ : Fin n ↦ gaussianPDFReal 0 1),
    ENNReal.ofReal_prod_of_nonneg (fun _ _ ↦ integral_nonneg (gaussianPDFReal_nonneg _ _))]
  exact Finset.prod_congr rfl fun i _ ↦ (gaussianReal_apply_eq_integral 0 one_ne_zero (s i)).symm

private lemma to_volume (f : (Fin n → ℝ) → ℝ) :
    (∫ x, f x ∂stdGaussian n) = ∫ x, density x * f x := by
  rw [gaussian_density, integral_withDensity_eq_integral_toReal_smul
    (by unfold density; fun_prop) (by simp)]
  simp only [ENNReal.toReal_ofReal (density_nonneg _), smul_eq_mul]

private lemma density_sq_le {a b : ℝ} (hab : a ^ 2 + b ^ 2 ≤ 2) (x : Fin n → ℝ) :
    density x ^ 2 ≤ density (a • x) * density (b • x) := by
  unfold density
  rw [← Finset.prod_pow, ← Finset.prod_mul_distrib]
  refine Finset.prod_le_prod₀ (fun _ _ ↦ sq_nonneg _) fun i _ ↦ ?_
  simp only [gaussianPDFReal, Pi.smul_apply, smul_eq_mul, sub_zero, NNReal.coe_one, mul_one]
  rw [mul_pow, mul_mul_mul_comm, ← sq, ← Real.exp_nat_mul, ← Real.exp_add]
  apply mul_le_mul_of_nonneg_left _ (sq_nonneg _)
  apply Real.exp_le_exp.mpr
  push_cast
  linarith only [mul_le_mul_of_nonneg_right hab (sq_nonneg (x i))]

private lemma scale_integral (g : (Fin n → ℝ) → ℝ) {a : ℝ} (ha : 0 < a) :
    (∫ x, a ^ n * (density (a • x) * g (a • x))) = ∫ x, g x ∂stdGaussian n := by
  rw [integral_const_mul, Measure.integral_comp_smul_of_nonneg volume
    (fun x ↦ density x * g x) a (hR := ha.le), Module.finrank_pi, Fintype.card_fin,
    smul_eq_mul, mul_inv_cancel_left₀ (pow_ne_zero _ ha.ne'), to_volume]

private lemma compare {f g : (Fin n → ℝ) → ℝ} (hv : 0 < ∫ x, g x ^ 2 ∂stdGaussian n)
    {a b c : ℝ} (ha : 0 < a) (hb : 0 < b) (hab : a ^ 2 + b ^ 2 ≤ 2)
    (hg : ∀ x, g (b • x) = c * f x) :
    a ^ n * b ^ n * c ^ 2 * (∫ x, |f x| ∂stdGaussian n) ^ 2 ≤
      ∫ x, g x ^ 2 ∂stdGaussian n := by
  let P := fun x : Fin n → ℝ ↦ a ^ n * (density (a • x) * 1)
  let Q := fun x : Fin n → ℝ ↦ b ^ n * (density (b • x) * g (b • x) ^ 2)
  have hp : (∫ x, P x) = 1 := by
    simpa [P] using scale_integral (n := n) (fun _ ↦ 1) ha
  have hq : (∫ x, Q x) = ∫ x, g x ^ 2 ∂stdGaussian n := scale_integral (fun x ↦ g x ^ 2) hb
  have ip := Integrable.of_integral_ne_zero (hp.trans_ne one_ne_zero)
  have iq := Integrable.of_integral_ne_zero (hq.trans_ne hv.ne')
  let A := a ^ n * b ^ n * c ^ 2
  let m := ∫ x, |f x| ∂stdGaussian n
  have hm : 0 ≤ m := integral_nonneg fun _ ↦ abs_nonneg _
  have hA : 0 ≤ A := by unfold A; positivity
  have hi : (∫ x, 2 * (A * m) * (density x * |f x|)) ≤
      ∫ x, A * m ^ 2 * P x + Q x := by
    refine integral_mono_of_nonneg (ae_of_all _ fun x ↦
      mul_nonneg (by positivity) (mul_nonneg (density_nonneg x) (abs_nonneg _)))
      ((ip.const_mul _).add iq) (ae_of_all _ fun x ↦ ?_)
    have hx : 0 ≤ P x := by unfold P; have := density_nonneg (a • x); positivity
    have hy : 0 ≤ Q x := by unfold Q; have := density_nonneg (b • x); positivity
    have hz : A * (density x * |f x|) ^ 2 ≤ P x * Q x := by
      unfold A P Q
      rw [hg, mul_pow, sq_abs]
      convert mul_le_mul_of_nonneg_right (density_sq_le hab x)
        (show 0 ≤ a ^ n * b ^ n * c ^ 2 * f x ^ 2 by positivity) using 1 <;> ring
    apply le_of_sq_le_sq _ (by positivity)
    linarith only [mul_le_mul_of_nonneg_left hz (show 0 ≤ 4 * A * m ^ 2 by positivity),
      sq_nonneg (A * m ^ 2 * P x - Q x)]
  rw [integral_const_mul, ← to_volume (fun x ↦ |f x|),
    integral_add (ip.const_mul _) iq, integral_const_mul, hp, hq] at hi
  change A * m ^ 2 ≤ _
  dsimp only [m] at *
  linarith only [hi]

private lemma scales (t : ℝ) :
    Real.exp ((-t - t ^ 2 / 2) / 2) ^ 2 + Real.exp ((t - t ^ 2 / 2) / 2) ^ 2 ≤ 2 := by
  rw [← Real.exp_nat_mul, ← Real.exp_nat_mul]
  push_cast
  rw [mul_div_cancel₀ _ (by norm_num : (2 : ℝ) ≠ 0),
    mul_div_cancel₀ _ (by norm_num : (2 : ℝ) ≠ 0), Real.exp_sub, Real.exp_sub, ← add_div]
  have h := Real.cosh_le_exp_half_sq t
  rw [Real.cosh_eq] at h
  exact (div_le_iff₀ (Real.exp_pos _)).mpr (by linarith)

/-- The dilation test only needs the second moment of a rescaled input.
For homogeneous functions it is enough to take `g = f`. -/
theorem bound {d : ℕ} {f g : (Fin n → ℝ) → ℝ} (t : ℝ)
    (hv : 0 < ∫ x, g x ^ 2 ∂stdGaussian n)
    (hg : ∀ x, g (Real.exp ((t - t ^ 2 / 2) / 2) • x) =
      Real.exp ((t - t ^ 2 / 2) / 2) ^ d * f x) :
    Real.exp (d * t - (n + (d : ℝ)) * t ^ 2 / 2) * (∫ x, |f x| ∂stdGaussian n) ^ 2 ≤
      ∫ x, g x ^ 2 ∂stdGaussian n := by
  have h := compare hv (Real.exp_pos _) (Real.exp_pos _) (scales t) hg
  rw [← Real.exp_nat_mul, ← Real.exp_nat_mul, ← Real.exp_nat_mul, ← Real.exp_nat_mul,
    ← Real.exp_add, ← Real.exp_add] at h
  convert h using 3
  push_cast
  ring

end Dilation

variable {n d : ℕ} {F G : MvPolynomial (Fin n) ℝ}

/-- The Gaussian norm comparison for any homogeneous function of degree `d`.
The inequality is stated without division by the second moment. -/
theorem homogeneous_l1_sq_le {g : (Fin n → ℝ) → ℝ}
    (hg : ∀ b : ℝ, 0 < b → ∀ x, g (b • x) = b ^ d * g x)
    (hv : 0 < ∫ x, g x ^ 2 ∂stdGaussian n) :
    Real.exp ((d : ℝ) ^ 2 / (2 * (n + (d : ℝ)))) * (∫ x, |g x| ∂stdGaussian n) ^ 2 ≤
      ∫ x, g x ^ 2 ∂stdGaussian n := by
  let t := (d : ℝ) / (n + (d : ℝ))
  have h := Dilation.bound (d := d) t hv (hg _ (Real.exp_pos _))
  convert h using 3
  dsimp only [t]
  by_cases hn : (n : ℝ) + d = 0
  · simp [hn]
  field_simp
  ring

private lemma homogeneous_of_euler
    (he : ∑ i, X i * pderiv i F = C (d : ℝ) * F) : F.IsHomogeneous d := by
  intro m hm
  have h := congrArg (fun P : MvPolynomial (Fin n) ℝ ↦ P.coeff m) he
  have hc (i : Fin n) : (X i * MvPolynomial.pderiv i F).coeff m = (m i : ℝ) * F.coeff m := by
    rw [coeff_X_mul']
    split_ifs with hi
    · have hpos : 1 ≤ m i := Nat.one_le_iff_ne_zero.mpr (Finsupp.mem_support_iff.mp hi)
      rw [coeff_pderiv, tsub_add_cancel_of_le (Finsupp.single_le_iff.mpr hpos),
        Finsupp.tsub_apply, Finsupp.single_eq_same, Nat.cast_sub hpos, Nat.cast_one,
        sub_add_cancel, mul_comm]
    · simp [Finsupp.notMem_support_iff.mp hi]
  simp only [coeff_sum, hc, ← Finset.sum_mul, coeff_C_mul] at h
  change Finsupp.weight (fun _ ↦ (1 : ℕ)) m = d
  rw [← Finsupp.degree_eq_weight_one, Finsupp.degree_eq_sum]
  exact_mod_cast mul_right_cancel₀ hm h

/-- In a single Wiener chaos, vanishing Laplacian forces ordinary homogeneity. -/
theorem WienerChaos.homogeneous_of_lap_eq_zero (hF : WienerChaos d F)
    (hl : Radial.lap F = 0) : F.IsHomogeneous d := by
  have he := hF.eig
  rw [ouL_apply, Finset.sum_sub_distrib, ← Radial.lap, hl, zero_sub, neg_inj,
    ← map_natCast C] at he
  exact homogeneous_of_euler he

private lemma exp_real_threshold : Real.pi < 2 * Real.exp (625 / 1384) := by
  have h := Real.sum_le_exp_of_nonneg (by norm_num : (0 : ℝ) ≤ 625 / 1384) 8
  norm_num [Finset.sum_range_succ, Nat.factorial] at h
  linarith only [h, Real.pi_lt_d4]

/-- A quadratic dimension range for every nonzero harmonic chaos, including squarefree sums. -/
theorem WienerChaos.l1_lt_of_harmonic_dilation (hF : WienerChaos d F)
    (hn : 0 < n) (hv : 0 < gaussE n (F ^ 2)) (hl : Radial.lap F = 0)
    (hreg : 625 * (n + d) ≤ 692 * d ^ 2) :
    (∫ x, |eval x F| ∂stdGaussian n) < √(2 / Real.pi) * √(gaussE n (F ^ 2)) := by
  have hb : Real.exp ((d : ℝ) ^ 2 / (2 * (n + (d : ℝ)))) *
      (∫ x, |eval x F| ∂stdGaussian n) ^ 2 ≤ gaussE n (F ^ 2) := by
    simp only [gaussE_apply, map_pow] at hv ⊢
    exact homogeneous_l1_sq_le (d := d)
      (fun b _ x ↦ (hF.homogeneous_of_lap_eq_zero hl).eval_smul b x) hv
  have hpos : 0 < (n : ℝ) := by exact_mod_cast hn
  have he : Real.pi < 2 * Real.exp ((d : ℝ) ^ 2 / (2 * (n + (d : ℝ)))) := by
    apply exp_real_threshold.trans_le
    gcongr 2 * Real.exp ?_
    rw [div_le_div_iff₀ (by norm_num) (by positivity)]
    have : 625 * ((n : ℝ) + d) ≤ 692 * (d : ℝ) ^ 2 := by exact_mod_cast hreg
    linarith
  apply lt_of_pow_lt_pow_left₀ 2 (by positivity)
  rw [mul_pow, Real.sq_sqrt (by positivity), Real.sq_sqrt hv.le, div_mul_eq_mul_div,
    lt_div_iff₀ Real.pi_pos]
  apply lt_of_mul_lt_mul_left _ (Real.exp_pos ((d : ℝ) ^ 2 / (2 * (n + (d : ℝ))))).le
  linarith only [mul_le_mul_of_nonneg_left hb Real.pi_pos.le, mul_lt_mul_of_pos_right he hv]

private lemma exp_pair_threshold : 4 < Real.pi * Real.exp (2500 / 10349) := by
  have h := Real.sum_le_exp_of_nonneg (by norm_num : (0 : ℝ) ≤ 2500 / 10349) 7
  norm_num [Finset.sum_range_succ, Nat.factorial] at h
  have hp : (3.14159 : ℝ) < Real.pi := by linarith only [Real.pi_gt_d20]
  linarith only [h, mul_lt_mul_of_pos_right hp (Real.exp_pos (2500 / 10349))]

/-- Apply the dilation estimate directly to the Euclidean norm of two harmonic components.
The components can share all coordinates and need no distributional symmetry. -/
theorem WienerChaos.pair_l1_lt_of_harmonic_dilation (hF : WienerChaos d F)
    (hG : WienerChaos d G) (hn : 0 < n) (hv : 0 < gaussE n (F ^ 2 + G ^ 2))
    (hlF : Radial.lap F = 0) (hlG : Radial.lap G = 0)
    (hreg : 5000 * (n + d) ≤ 10349 * d ^ 2) :
    (∫ x, √(eval x F ^ 2 + eval x G ^ 2) ∂stdGaussian n) <
      √Real.pi / 2 * √(gaussE n (F ^ 2 + G ^ 2)) := by
  let g := fun x ↦ √(eval x F ^ 2 + eval x G ^ 2)
  have hg (b : ℝ) (hb : 0 < b) (x : Fin n → ℝ) : g (b • x) = b ^ d * g x := by
    unfold g
    rw [(hF.homogeneous_of_lap_eq_zero hlF).eval_smul,
      (hG.homogeneous_of_lap_eq_zero hlG).eval_smul, mul_pow, mul_pow, ← mul_add,
      Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq (by positivity)]
  have heq : (∫ x, g x ^ 2 ∂stdGaussian n) = gaussE n (F ^ 2 + G ^ 2) := by
    rw [gaussE_apply]
    exact integral_congr_ae (ae_of_all _ fun x ↦ by
      simp only [g, Real.sq_sqrt (by positivity : 0 ≤ eval x F ^ 2 + eval x G ^ 2),
        map_add, map_pow])
  have hb := homogeneous_l1_sq_le hg (heq.trans_gt hv)
  rw [heq] at hb
  simp only [g, abs_of_nonneg (Real.sqrt_nonneg _)] at hb
  have hpos : 0 < (n : ℝ) := by exact_mod_cast hn
  have he : 4 < Real.pi * Real.exp ((d : ℝ) ^ 2 / (2 * (n + (d : ℝ)))) := by
    apply exp_pair_threshold.trans_le
    gcongr Real.pi * Real.exp ?_
    rw [div_le_div_iff₀ (by norm_num) (by positivity)]
    have : 5000 * ((n : ℝ) + d) ≤ 10349 * (d : ℝ) ^ 2 := by exact_mod_cast hreg
    linarith
  apply lt_of_pow_lt_pow_left₀ 2 (by positivity)
  rw [mul_pow, div_pow, Real.sq_sqrt Real.pi_pos.le, Real.sq_sqrt hv.le]
  apply lt_of_mul_lt_mul_left _ (Real.exp_pos ((d : ℝ) ^ 2 / (2 * (n + (d : ℝ))))).le
  linarith only [hb, mul_lt_mul_of_pos_right he hv]

namespace Dilation

open Radial

private lemma euler (hF : WienerChaos d F) :
    ∑ i, X i * pderiv i F = C (d : ℝ) * F + lap F := by
  have he := hF.eig
  rw [ouL_apply, Finset.sum_sub_distrib, ← lap, ← map_natCast C] at he
  linear_combination -he

/-- If the second Laplacian vanishes, only two ordinary homogeneous degrees occur. -/
private lemma top (hF : WienerChaos (d + 2) F) (hl : lap (lap F) = 0)
    (hL : WienerChaos d (lap F)) : (F + C (1 / 2 : ℝ) * lap F).IsHomogeneous (d + 2) := by
  apply homogeneous_of_euler
  simp only [map_add, pderiv_C_mul, mul_add, Finset.sum_add_distrib,
    mul_left_comm (X _) (C _), ← Finset.mul_sum]
  rw [euler hF, euler hL, hl, Nat.cast_add, Nat.cast_ofNat, map_add, map_ofNat]
  have hh : 2 * C (1 / 2 : ℝ) = (1 : Poly n) := by
    rw [← map_ofNat C 2, ← map_mul]
    norm_num
  linear_combination -lap F * hh

private lemma corrected (hF : WienerChaos (d + 2) F) (hl : lap (lap F) = 0)
    (b : ℝ) (x : Fin n → ℝ) :
    eval (b • x) (F + C ((1 - b ^ 2) / 2) * lap F) = b ^ (d + 2) * eval x F := by
  have hL : WienerChaos d (lap F) :=
    WienerChaos.finset_sum _ (fun j _ ↦ (hF.pderiv j).pderiv j)
  have ht := (top hF hl hL).eval_smul b x
  have hb := (hL.homogeneous_of_lap_eq_zero hl).eval_smul b x
  simp only [map_add, map_mul, eval_C, hb, pow_add] at ht ⊢
  linear_combination ht

private lemma corrected_sq (hF : WienerChaos (d + 2) F) (r : ℝ) :
    gaussE n ((F + C r * lap F) ^ 2) =
      gaussE n (F ^ 2) + r ^ 2 * gaussE n (lap F ^ 2) := by
  have hL : WienerChaos d (lap F) :=
    WienerChaos.finset_sum _ (fun j _ ↦ (hF.pderiv j).pderiv j)
  have ho : gaussE n (F * lap F) = 0 :=
    (gaussE_isGaussianExpectation n).ortho_eigen
      (show -((d + 2 : ℕ) : ℝ) ≠ -(d : ℝ) by push_cast; linarith)
      (by rw [hF.eig, map_neg, map_natCast, neg_mul])
      (by rw [hL.eig, map_neg, map_natCast, neg_mul])
  rw [show (F + C r * lap F) ^ 2 =
    F ^ 2 + C (2 * r) * (F * lap F) + C (r ^ 2) * lap F ^ 2 by
      rw [map_mul, map_ofNat, map_pow]; ring,
    map_add, map_add, C_mul_apply, C_mul_apply, ho, mul_zero, add_zero]

private lemma correction_bound {k : ℝ} (hk : 2 ≤ k) :
    let t := 1 / k
    let b := Real.exp ((t - t ^ 2 / 2) / 2)
    ((1 - b ^ 2) / 2) ^ 2 * k ^ 2 ≤ 25 / 64 := by
  intro t b
  have hk' : 0 < k := by linarith
  have ht : 0 < t := by unfold t; positivity
  have ht' : t ≤ 1 / 2 := by unfold t; gcongr
  have h₁ : 1 ≤ b ^ 2 := by
    exact one_le_pow₀ (Real.one_le_exp (by nlinarith))
  have h₂ : b ^ 2 ≤ 1 + 5 / 4 * t := by
    have h := Real.add_one_le_exp ((-t - t ^ 2 / 2) / 2)
    have h' := scales t
    change _ + b ^ 2 ≤ 2 at h'
    nlinarith only [h, h', mul_le_mul_of_nonneg_right ht' ht.le,
      sq_nonneg (Real.exp ((-t - t ^ 2 / 2) / 2) - 1)]
  have he : t * k = 1 := one_div_mul_cancel hk'.ne'
  rw [← mul_pow]
  have hx : - (5 / 8 : ℝ) ≤ (1 - b ^ 2) / 2 * k := by
    linarith only [mul_le_mul_of_nonneg_right h₂ hk'.le, he]
  have hy : (1 - b ^ 2) / 2 * k ≤ 0 :=
    mul_nonpos_of_nonpos_of_nonneg (by linarith) hk'.le
  nlinarith only [hx, hy]

end Dilation

/-- A nonharmonic range. The second Laplacian vanishes and the first has small
Gaussian energy relative to the original polynomial. Here the order is `d + 2`. -/
theorem WienerChaos.l1_lt_of_biharmonic (hF : WienerChaos (d + 2) F)
    (hv : 0 < gaussE n (F ^ 2)) (hl : Radial.lap (Radial.lap F) = 0)
    (he : 8 * gaussE n (Radial.lap F ^ 2) ≤ ((d : ℝ) + 2) ^ 2 * gaussE n (F ^ 2))
    (hreg : n + (d + 2) ≤ (d + 2) ^ 2) :
    (∫ x, |eval x F| ∂stdGaussian n) < √(2 / Real.pi) * √(gaussE n (F ^ 2)) := by
  let k := (d : ℝ) + 2
  let t := 1 / k
  let b := Real.exp ((t - t ^ 2 / 2) / 2)
  let r := (1 - b ^ 2) / 2
  let G := F + C r * Radial.lap F
  have hk : 2 ≤ k := by unfold k; simp
  have hk' : 0 < k := by linarith
  have hg : gaussE n (G ^ 2) = gaussE n (F ^ 2) + r ^ 2 * gaussE n (Radial.lap F ^ 2) :=
    Dilation.corrected_sq hF r
  have hg' : 0 < ∫ x, eval x G ^ 2 ∂stdGaussian n := by
    have h : 0 < gaussE n (G ^ 2) := by
      rw [hg]
      exact add_pos_of_pos_of_nonneg hv
        (mul_nonneg (sq_nonneg _) (by rw [sq]; exact gaussE_mul_self_nonneg _))
    simpa only [gaussE_apply, map_pow] using h
  have hi := Dilation.bound (d := d + 2) (f := fun x ↦ eval x F) t hg'
    (Dilation.corrected hF hl b)
  have hdim : (n : ℝ) + k ≤ k ^ 2 := by unfold k; exact_mod_cast hreg
  have ht : 1 / 2 ≤ ((d + 2 : ℕ) : ℝ) * t - (n + ((d + 2 : ℕ) : ℝ)) * t ^ 2 / 2 := by
    rw [show ((d + 2 : ℕ) : ℝ) = k by unfold k; push_cast; rfl]
    unfold t
    field_simp
    linarith
  have hq : r ^ 2 * k ^ 2 ≤ 25 / 64 := Dilation.correction_bound hk
  have hu : gaussE n (G ^ 2) ≤ 537 / 512 * gaussE n (F ^ 2) := by
    rw [hg]
    change 8 * _ ≤ k ^ 2 * _ at he
    linarith only [mul_le_mul_of_nonneg_right hq hv.le,
      mul_le_mul_of_nonneg_left he (sq_nonneg r)]
  have hlower : (1648 / 1000 : ℝ) ≤ Real.exp (1 / 2) := by
    refine le_trans ?_ (Real.sum_le_exp_of_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 2) 6)
    norm_num [Finset.sum_range_succ, Nat.factorial]
  have h := (mul_le_mul_of_nonneg_right (hlower.trans (Real.exp_le_exp.mpr ht))
    (sq_nonneg _)).trans hi
  rw [show (∫ x, eval x G ^ 2 ∂stdGaussian n) = gaussE n (G ^ 2) by
    simp only [gaussE_apply, map_pow]] at h
  apply lt_of_pow_lt_pow_left₀ 2 (by positivity)
  rw [mul_pow, Real.sq_sqrt (by positivity), Real.sq_sqrt hv.le, div_mul_eq_mul_div,
    lt_div_iff₀ Real.pi_pos]
  linarith only [mul_le_mul_of_nonneg_right Real.pi_lt_d4.le
    (sq_nonneg (∫ x, |eval x F| ∂stdGaussian n)), h.trans hu, hv]

end
end Chaos.Core
