-- Grothe/Phase/Sharp.lean
import Grothe.Phase.Circle
import Grothe.Statement
import Grothe.Transfer

/-!
# Sharpness by finite Fourier matrices

Take the columns `(exp(i t), exp(-i t))` at the midpoints of equal intervals
partitioning `[0, π]`. Integrating the two exponentials over each interval
multiplies both midpoint values by the same factor `2 sin(π / (2 n))`.
This gives a finite bound uniform in the two scalar phases. Orthogonal
row vectors, on the other hand, earn `√2` on every column.
-/

namespace Grothe.Phase

open Real intervalIntegral Filter Finset
open scoped ComplexConjugate Topology
noncomputable section

private def wave (a b : ℂ) (t : ℝ) : ℂ :=
  a * Complex.exp ((t : ℂ) * Complex.I) + b * Complex.exp (-(t : ℂ) * Complex.I)

private lemma wave_integral (a b : ℂ) (c h : ℝ) :
    (∫ t in c - h..c + h, wave a b t) = ↑(2 * sin h) * wave a b c := by
  have neg : (∫ t in -h..h, Complex.exp (-(t : ℂ) * Complex.I)) = 2 * sin h := by
    simp_rw [← Complex.ofReal_neg]
    rw [integral_comp_neg (fun x : ℝ => Complex.exp ((x : ℂ) * Complex.I)), neg_neg,
      integral_exp_mul_I_eq_sin]
  rw [sub_eq_add_neg, ← integral_comp_add_left]
  simp only [wave, Complex.ofReal_add, neg_add, add_mul, Complex.exp_add, ← mul_assoc]
  rw [integral_add (Continuous.intervalIntegrable (by fun_prop) _ _)
    (Continuous.intervalIntegrable (by fun_prop) _ _), integral_const_mul, integral_const_mul,
    integral_exp_mul_I_eq_sin, neg, Complex.ofReal_mul, Complex.ofReal_ofNat]
  ring

private lemma wave_midpoint (a b : ℂ) (c h : ℝ) (hh : 0 ≤ h) :
    2 * sin h * ‖wave a b c‖ ≤ ∫ t in c - h..c + h, ‖wave a b t‖ := by
  calc
    _ ≤ ‖∫ t in c - h..c + h, wave a b t‖ := by
      rw [wave_integral, norm_mul, Complex.norm_real, Real.norm_eq_abs]
      exact mul_le_mul_of_nonneg_right (le_abs_self _) (norm_nonneg _)
    _ ≤ _ := norm_integral_le_integral_norm (by linarith)

private lemma wave_sum {n : ℕ} (hn : 0 < n) {a b : ℂ} (ha : ‖a‖ = 1) (hb : ‖b‖ = 1) :
    let h := π / 2 / n
    2 * sin h * (∑ j : Fin n, ‖wave a b ((2 * (j.val : ℝ) + 1) * h)‖) ≤ 4 := by
  intro h
  let d (j : ℕ) := 2 * (j : ℝ) * h
  have dh : d n = π := by unfold d h; field_simp
  have hf : Continuous (fun t => ‖wave a b t‖) := by unfold wave; fun_prop
  rw [Fin.sum_univ_eq_sum_range (fun j => ‖wave a b ((2 * (j : ℝ) + 1) * h)‖),
    Finset.mul_sum]
  calc
    _ ≤ ∑ j ∈ range n, ∫ t in d j..d (j + 1), ‖wave a b t‖ := by
      refine sum_le_sum fun j _ => ?_
      rw [show d j = (2 * (j : ℝ) + 1) * h - h by unfold d; ring,
        show d (j + 1) = (2 * (j : ℝ) + 1) * h + h by unfold d; push_cast; ring]
      exact wave_midpoint a b _ h (by unfold h; positivity)
    _ = _ := by
      rw [sum_integral_adjacent_intervals (a := d) (fun _ _ => hf.intervalIntegrable _ _),
        dh, show d 0 = 0 by simp [d]]
      exact circle_unit ha hb

/-- Two Fourier rows with a half-step shift. -/
def fourierPair (n : ℕ) (i : Fin 2) (j : Fin n) : ℂ :=
  let t := (2 * (j.val : ℝ) + 1) * (π / 2 / n)
  if i = 0 then Complex.exp ((t : ℂ) * Complex.I) else Complex.exp (-(t : ℂ) * Complex.I)

private lemma half_step {n : ℕ} (hn : 0 < n) :
    0 < sin (π / 2 / n) := by
  apply sin_pos_of_pos_of_lt_pi (by positivity)
  have hn' : 1 ≤ (n : ℝ) := by exact_mod_cast hn
  exact (div_le_self (by positivity) hn').trans_lt (by linarith [pi_pos])

/-- Uniform in all choices of phases, including phases depending on `n`. -/
theorem fourierPair_scalar {n : ℕ} (hn : 0 < n) :
    2 * sin (π / 2 / n) * Statement.scalarOpt (fourierPair n) ≤ 4 := by
  have hs := mul_pos zero_lt_two (half_step hn)
  apply (le_div_iff₀' hs).mp
  apply csSup_le (scalarSet_nonempty (fourierPair n))
  rintro _ ⟨ε, δ, hε, hδ, rfl⟩
  apply (le_div_iff₀' hs).mpr
  rw [sum_comm]
  refine le_trans (mul_le_mul_of_nonneg_left (norm_sum_le _ _) hs.le) ?_
  have h := wave_sum hn (a := conj (ε 0)) (b := conj (ε 1)) (by simp [hε]) (by simp [hε])
  refine le_trans (mul_le_mul_of_nonneg_left (sum_le_sum fun j _ => ?_) hs.le) h
  rw [Fin.sum_univ_two, ← mul_assoc, ← mul_assoc, ← add_mul, norm_mul, hδ, mul_one]
  simp only [fourierPair, wave, ↓reduceIte, one_ne_zero]
  rw [mul_comm _ (conj (ε 0)), mul_comm _ (conj (ε 1))]

private lemma wave_sum_exact {n : ℕ} (hn : 0 < n) :
    let h := π / 2 / n
    2 * sin h * ‖∑ j : Fin n, wave 1 (-1) ((2 * (j.val : ℝ) + 1) * h)‖ = 4 := by
  intro h
  let d (j : ℕ) := 2 * (j : ℝ) * h
  have dh : d n = π := by unfold d h; field_simp
  have hf : Continuous (wave 1 (-1)) := by unfold wave; fun_prop
  have hfull : (∫ t in (0 : ℝ)..π, wave 1 (-1) t) = 4 * Complex.I := by
    have H := wave_integral 1 (-1) (π / 2) (π / 2)
    rw [sub_self, add_halves, sin_pi_div_two, wave, Complex.ofReal_div, Complex.ofReal_ofNat,
      Complex.exp_pi_div_two_mul_I, ← neg_div, Complex.exp_neg_pi_div_two_mul_I] at H
    rw [H]
    push_cast
    ring
  have hs : 0 < 2 * sin h := mul_pos zero_lt_two (half_step hn)
  have hc : ‖(↑(2 * sin h) : ℂ)‖ = 2 * sin h := Complex.norm_of_nonneg hs.le
  rw [← hc, ← norm_mul, Fin.sum_univ_eq_sum_range
    (fun j => wave 1 (-1) ((2 * (j : ℝ) + 1) * h)), Finset.mul_sum]
  have hsumeq : (∑ j ∈ range n, (↑(2 * sin h) : ℂ) *
      wave 1 (-1) ((2 * (j : ℝ) + 1) * h)) = 4 * Complex.I := by
    calc
      _ = ∑ j ∈ range n, ∫ t in d j..d (j + 1), wave 1 (-1) t := by
        refine sum_congr rfl fun j _ => ?_
        rw [show d j = (2 * (j : ℝ) + 1) * h - h by unfold d; ring,
          show d (j + 1) = (2 * (j : ℝ) + 1) * h + h by unfold d; push_cast; ring, wave_integral]
      _ = _ := by
        rw [sum_integral_adjacent_intervals (a := d) (fun _ _ => hf.intervalIntegrable _ _),
          dh, show d 0 = 0 by simp [d]]
        exact hfull
  rw [hsumeq, norm_mul, Complex.norm_I, mul_one]
  norm_num

/-- Opposite phases on the rows and constant phases on the columns attain the cap. -/
theorem fourierPair_scalar_eq {n : ℕ} (hn : 0 < n) :
    2 * sin (π / 2 / n) * Statement.scalarOpt (fourierPair n) = 4 := by
  apply le_antisymm (fourierPair_scalar hn)
  have ht := le_scalarOpt (fourierPair n)
    (ε := fun i => if i = 0 then 1 else -1) (δ := fun _ => 1)
    (fun i => by split <;> simp) (fun _ => by simp)
  have hl := mul_le_mul_of_nonneg_left ht (mul_pos zero_lt_two (half_step hn)).le
  rw [sum_comm] at hl
  have hw := wave_sum_exact hn
  simp only [Fin.sum_univ_two, fourierPair, ↓reduceIte, one_ne_zero, map_one, map_neg,
    mul_one, mul_neg] at hl
  rw [← hw]
  simpa only [wave, one_mul, neg_one_mul] using! hl

private lemma fourierPair_unit {n : ℕ} (i : Fin 2) (j : Fin n) : ‖fourierPair n i j‖ = 1 := by
  unfold fourierPair
  dsimp only
  split
  · exact Complex.norm_exp_ofReal_mul_I _
  · rw [← Complex.ofReal_neg, Complex.norm_exp_ofReal_mul_I]

/-- Orthogonal row vectors give a dimension-two realization of the lower estimate. -/
theorem fourierPair_vector (n : ℕ) :
    (n : ℝ) * √2 ≤ Statement.vectorOpt (fourierPair n) := by
  let A := fourierPair n
  let x (i : Fin 2) := EuclideanSpace.single i (1 : ℂ)
  let y (j : Fin n) : EuclideanSpace ℂ (Fin 2) :=
    WithLp.toLp 2 fun i => conj (A i j) * ↑(√2 / 2)
  have hu : ∀ i j, ‖A i j‖ = 1 := fourierPair_unit
  have hx (i : Fin 2) : ‖x i‖ = 1 := by simp [x]
  have hy (j : Fin n) : ‖y j‖ = 1 := by
    apply (sq_eq_sq₀ (norm_nonneg _) zero_le_one).mp
    rw [EuclideanSpace.norm_sq_eq, Fin.sum_univ_two]
    simp only [y, norm_mul, Complex.norm_conj, hu, one_mul,
      Complex.norm_real, Real.norm_eq_abs, sq_abs, div_pow, sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)]
    norm_num
  have term (i : Fin 2) (j : Fin n) : A i j * inner ℂ (x i) (y j) = ↑(√2 / 2) := by
    rw [EuclideanSpace.inner_single_left, map_one, one_mul]
    change A i j * (conj (A i j) * ↑(√2 / 2)) = _
    rw [← mul_assoc, Complex.mul_conj', hu]
    simp
  refine le_trans ?_ (le_vectorOpt A hx hy)
  simp_rw [term]
  rw [sum_comm]
  simp_rw [Fin.sum_univ_two, ← Complex.ofReal_add, add_halves]
  rw [sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul, norm_mul, Complex.norm_natCast, Complex.norm_real,
    Real.norm_eq_abs, abs_of_nonneg (sqrt_nonneg _)]

private lemma fourierPair_orthogonal {n : ℕ} (hn : 1 < n) :
    ∑ j : Fin n, fourierPair n 0 j * conj (fourierPair n 1 j) = 0 := by
  let ζ := Complex.exp (2 * π * Complex.I / n)
  have hz : ∑ j : Fin n, ζ ^ j.val = 0 := by
    rw [Fin.sum_univ_eq_sum_range (fun j => ζ ^ j)]
    exact (Complex.isPrimitiveRoot_exp n (by omega)).geom_sum_eq_zero hn
  calc
    _ = ∑ j : Fin n, Complex.exp (π * Complex.I / n) * ζ ^ j.val := by
      refine sum_congr rfl fun j _ => ?_
      simp only [fourierPair, ↓reduceIte, one_ne_zero, ← Complex.exp_conj, map_mul, map_neg,
        Complex.conj_ofReal, Complex.conj_I, ζ, ← Complex.exp_nat_mul, ← Complex.exp_add]
      congr 1
      push_cast
      ring
    _ = _ := by rw [← Finset.mul_sum, hz, mul_zero]

/-- The nonconstant term cancels in the sum of squared column norms. -/
theorem fourierPair_vector_eq {n : ℕ} (hn : 1 < n) :
    Statement.vectorOpt (fourierPair n) = (n : ℝ) * √2 := by
  apply le_antisymm _ (fourierPair_vector n)
  let A := fourierPair n
  apply csSup_le (vectorSet_nonempty A)
  rintro _ ⟨ι, _, x, y, hx, hy, rfl⟩
  let p (j : Fin n) := conj (A 0 j) • x 0 + conj (A 1 j) • x 1
  have he (j : Fin n) : ‖p j‖ ^ 2 = 2 +
      2 * Complex.reCLM (A 0 j * conj (A 1 j) * inner ℂ (x 0) (x 1)) := by
    unfold p
    rw [@norm_add_sq ℂ, inner_smul_left, inner_smul_right]
    simp only [norm_smul, Complex.norm_conj, hx, fourierPair_unit, A,
      starRingEnd_self_apply, RCLike.re_to_complex, ← mul_assoc, Complex.reCLM_apply]
    ring
  have hs : ∑ j, ‖p j‖ ^ 2 = (n : ℝ) * 2 := by
    simp_rw [he]
    rw [sum_add_distrib, ← Finset.mul_sum, ← map_sum, ← Finset.sum_mul,
      show ∑ j, A 0 j * conj (A 1 j) = 0 from fourierPair_orthogonal hn]
    simp
  rw [Fin.sum_univ_two, ← Finset.sum_add_distrib]
  apply (norm_sum_le _ _).trans
  have h (j : Fin n) := norm_inner_le_norm (𝕜 := ℂ) (p j) (y j)
  simp only [p, inner_add_left, inner_smul_left, starRingEnd_self_apply, hy, mul_one] at h
  apply (Finset.sum_le_sum (fun j _ => h j)).trans
  change (∑ j, ‖p j‖) ≤ _
  apply le_of_sq_le_sq _ (by positivity)
  have hc := sum_mul_sq_le_sq_mul_sq univ (fun j => ‖p j‖) (fun _ => (1 : ℝ))
  simp only [mul_one, hs, one_pow, sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul] at hc
  rw [mul_pow, sq_sqrt (by norm_num)]
  linarith only [hc]

/-- A concrete strict separation already occurs for two rows and three columns. -/
theorem fourierPair_three : Statement.scalarOpt (fourierPair 3) = 4 ∧
    4 < Statement.vectorOpt (fourierPair 3) := by
  constructor
  · have hs := fourierPair_scalar_eq (n := 3) (by decide)
    rw [show π / 2 / (↑(3 : ℕ) : ℝ) = π / 6 by push_cast; ring, sin_pi_div_six] at hs
    linarith
  · apply lt_of_lt_of_le _ (fourierPair_vector 3)
    norm_num
    nlinarith [sq_sqrt (by norm_num : (0 : ℝ) ≤ 2), sqrt_nonneg (2 : ℝ)]

/-- Every bound on a single Fourier pair must absorb its finite gap. -/
theorem fourierPair_gap {n : ℕ} (hn : 0 < n) {K : ℝ}
    (h : Statement.vectorOpt (fourierPair n) ≤ K * Statement.scalarOpt (fourierPair n)) :
    (n : ℝ) * sin (π / 2 / n) / √2 ≤ K := by
  have hv := (fourierPair_vector n).trans h
  have hm := mul_le_mul_of_nonneg_left hv (mul_pos zero_lt_two (half_step hn)).le
  rw [mul_left_comm _ K, fourierPair_scalar_eq hn] at hm
  rw [div_le_iff₀ (by positivity)]
  apply (mul_le_mul_iff_right₀ (by positivity : 0 < 2 * √2)).mp
  rw [← mul_assoc (2 * √2) K, mul_comm (2 * √2) K, mul_assoc K, mul_assoc 2 (√2) (√2),
    ← sq, sq_sqrt (by norm_num)]
  linarith only [hm]

/-- No smaller constant works simultaneously for every finite number of columns. -/
theorem sharp {K : ℝ}
    (h : ∀ (n : ℕ) (A : Fin 2 → Fin n → ℂ), Statement.vectorOpt A ≤ K * Statement.scalarOpt A) :
    π / (2 * √2) ≤ K := by
  have ht : Tendsto (fun n : ℕ => π / (2 * √2) * sinc (π / 2 / n)) atTop
      (𝓝 (π / (2 * √2))) := by
    simpa only [sinc_zero, mul_one, Function.comp_apply] using (continuous_sinc.continuousAt.tendsto.comp
      (tendsto_const_div_atTop_nhds_zero_nat (π / 2))).const_mul (π / (2 * √2))
  refine le_of_tendsto ht ?_
  filter_upwards [eventually_gt_atTop (0 : ℕ)] with n hn
  rw [sinc_of_ne_zero (by positivity)]
  convert fourierPair_gap hn (h n (fourierPair n)) using 1
  field_simp

end
end Grothe.Phase
