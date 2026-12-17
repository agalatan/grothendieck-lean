-- Grothe/Phase/Rounding.lean
import Grothe.Phase.Circle
import Grothe.Phase.Columns

/-!
# Sharp uniform comparison for two rows

For row vectors with inner product z, take a,b with 2ab = z and |a|² + |b|² = 1.
The pair g(t) = a exp(it) + b exp(-it), conj(g(t)) has equal moduli pointwise
and the right second moments. Thus the same two-term circle estimate applies
to every column, even when the row vectors have non-real overlap.
-/

namespace Grothe.Phase

open Real intervalIntegral
open scoped ComplexConjugate

private lemma split_overlap {z : ℂ} (hz : ‖z‖ ≤ 1) :
    ∃ a b : ℂ, ‖a‖ ^ 2 + ‖b‖ ^ 2 = 1 ∧ 2 * a * b = z := by
  let s := √(1 - ‖z‖ ^ 2)
  have hs : s ^ 2 = 1 - ‖z‖ ^ 2 := sq_sqrt (by nlinarith [norm_nonneg z])
  let r := √((1 + s) / 2)
  have hs₀ : 0 ≤ s := sqrt_nonneg _
  have hr : r ^ 2 = (1 + s) / 2 := sq_sqrt (by positivity)
  have hr₀ : 0 < r := by unfold r; positivity
  have hr' : (r : ℂ) ≠ 0 := by exact_mod_cast hr₀.ne'
  refine ⟨r, z / (2 * r), ?_, by field_simp⟩
  rw [norm_div, norm_mul, Complex.norm_real, Real.norm_eq_abs, abs_of_pos hr₀,
    Complex.norm_ofNat, div_pow]
  field_simp
  nlinarith [congrArg (fun t : ℝ => t ^ 2) hr]

private lemma column_energy {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    {x y : H} (hx : ‖x‖ = 1) (hy : ‖y‖ = 1)
    {a b : ℂ} (hab : ‖a‖ ^ 2 + ‖b‖ ^ 2 = 1) (hz : 2 * a * b = inner ℂ x y)
    (p q : ℂ) :
    ‖p * a + q * conj b‖ ^ 2 + ‖p * b + q * conj a‖ ^ 2 =
      ‖conj p • x + conj q • y‖ ^ 2 := by
  have add (u v : ℂ) : ‖u + v‖ ^ 2 = ‖u‖ ^ 2 + ‖v‖ ^ 2 + 2 * (u * conj v).re := by
    simp only [← Complex.normSq_eq_norm_sq, Complex.normSq_add]
  rw [add, add, @norm_add_sq ℂ, inner_smul_left, inner_smul_right, ← hz]
  simp only [norm_smul, norm_mul, mul_pow, Complex.norm_conj, hx, hy, map_mul,
    starRingEnd_self_apply, RCLike.re_to_complex]
  have h : p * (conj q * (2 * a * b)) =
      p * a * (conj q * b) + p * b * (conj q * a) := by ring
  rw [h, Complex.add_re]
  linarith only [congrArg (fun t : ℝ => (‖p‖ ^ 2 + ‖q‖ ^ 2) * t) hab]

private noncomputable def wave (a b : ℂ) (t : ℝ) :=
  a * Complex.exp ((t : ℂ) * Complex.I) + b * Complex.exp (-(t : ℂ) * Complex.I)

private lemma wave_linear (a b p q : ℂ) (t : ℝ) :
    wave (p * a + q * conj b) (p * b + q * conj a) t =
      p * wave a b t + q * conj (wave a b t) := by
  simp only [wave, map_add, map_mul, ← Complex.exp_conj, Complex.conj_ofReal, Complex.conj_I,
    map_neg, neg_mul, mul_neg, neg_neg]
  ring

variable {n : ℕ}

/-- The sum of the column norms admits the same rounding, with one common pair of phases. -/
theorem sum_column_bound {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    (A : Fin 2 → Fin n → ℂ) {x y : H} (hx : ‖x‖ = 1) (hy : ‖y‖ = 1) :
    (2 * √2 / π) * ∑ j, ‖conj (A 0 j) • x + conj (A 1 j) • y‖ ≤
      Statement.scalarOpt A := by
  obtain ⟨a, b, hab, hz⟩ := split_overlap (z := inner ℂ x y)
    (by simpa [hx, hy] using norm_inner_le_norm (𝕜 := ℂ) x y)
  let f (j : Fin n) (t : ℝ) := ‖A 0 j * wave a b t + A 1 j * conj (wave a b t)‖
  have hf (j : Fin n) : Continuous (f j) := by unfold f wave; fun_prop
  have hg : Continuous (fun t => ‖wave a b t‖) := by unfold wave; fun_prop
  have h₁ (j : Fin n) : (2 * √2 / π) * ‖conj (A 0 j) • x + conj (A 1 j) • y‖ ≤
      π⁻¹ * ∫ t in (0 : ℝ)..π, f j t := by
    have hc := circle_lower (A 0 j * a + A 1 j * conj b) (A 0 j * b + A 1 j * conj a)
    rw [column_energy hx hy hab hz, sqrt_sq (norm_nonneg _)] at hc
    change _ ≤ π⁻¹ * ∫ t in (0 : ℝ)..π, ‖wave (A 0 j * a + A 1 j * conj b) (A 0 j * b + A 1 j * conj a) t‖ at hc
    simpa only [f, wave_linear] using hc
  have h₂ : (∫ t in (0 : ℝ)..π, ∑ j, f j t) ≤
      ∫ t in (0 : ℝ)..π, Statement.scalarOpt A * ‖wave a b t‖ :=
    integral_mono_on pi_pos.le
      (continuous_finsetSum _ (fun j _ => hf j) |>.intervalIntegrable _ _)
      ((continuous_const.mul hg).intervalIntegrable _ _)
      (fun t _ => columns_scaled A _ _ (Complex.norm_conj _))
  have h₃ : π⁻¹ * (∫ t in (0 : ℝ)..π, ‖wave a b t‖) ≤ 1 := by
    simpa only [hab, sqrt_one, wave] using circle_upper a b
  rw [integral_const_mul] at h₂
  rw [Finset.mul_sum]
  apply (Finset.sum_le_sum (fun j _ => h₁ j)).trans
  rw [← Finset.mul_sum, ← integral_finsetSum (f := f) (fun j _ => (hf j).intervalIntegrable _ _)]
  apply (mul_le_mul_of_nonneg_left h₂ (inv_nonneg.mpr pi_pos.le)).trans
  rw [mul_left_comm]
  exact mul_le_of_le_one_right (scalarOpt_nonneg A) h₃

/-- Uniform two-row Grothendieck inequality in the repository's original optima. -/
theorem two_rows (A : Fin 2 → Fin n → ℂ) :
    Statement.vectorOpt A ≤ π / (2 * √2) * Statement.scalarOpt A := by
  apply csSup_le (vectorSet_nonempty A)
  rintro _ ⟨ι, _, x, y, hx, hy, rfl⟩
  rw [Fin.sum_univ_two, ← Finset.sum_add_distrib]
  apply (norm_sum_le _ _).trans
  have h (j : Fin n) := norm_inner_le_norm (𝕜 := ℂ)
    (conj (A 0 j) • x 0 + conj (A 1 j) • x 1) (y j)
  simp only [inner_add_left, inner_smul_left, starRingEnd_self_apply, hy, mul_one] at h
  apply (Finset.sum_le_sum (fun j _ => h j)).trans
  have hm := sum_column_bound A (hx 0) (hx 1)
  rw [div_mul_eq_mul_div, div_le_iff₀ pi_pos] at hm
  rw [div_mul_eq_mul_div, le_div_iff₀ (by positivity)]
  linarith only [hm]

end Grothe.Phase
