import Grothe.LowerAnalytic.HalfTiltFamily

/-!
# Integrability of the reference modulus and its first variation

The normalized real pairing is bounded by the norm of the increment,
including at a zero of the reference field. The increments are products
of integrable functions on separate Gaussian coordinates.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Grothe.Lower
open scoped ComplexConjugate

noncomputable section

/-- Twice the expected modulus of the visible polynomial translated by `q`. -/
def reference (a : TiltRow) (q : ℂ) : ℝ :=
  2 * ∫ z, ‖Lf a.l a.β z + q‖ ∂gaussC

/-- The first variation along the two corrected even terms. -/
def variation (a : TiltRow) (q u v : ℂ) : ℝ :=
  ∫ z, hre (Lf a.l a.β z + q)
    (u * fibreB 1 z + v * fibreB 2 z + (u + ((a.ρ : ℝ) : ℂ) * conj v) / 2) /
      ‖Lf a.l a.β z + q‖ ∂gaussC

private theorem normalized_int {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω}
    {A D : Ω → ℂ} (ha : Integrable A μ) (hd : Integrable D μ) :
    Integrable (fun x => hre (A x) (D x) / ‖A x‖) μ := by
  have hn := Complex.continuous_re.comp_aestronglyMeasurable
    ((Complex.continuous_conj.comp_aestronglyMeasurable ha.1).mul hd.1)
  refine hd.norm.mono' (hn.aemeasurable.div ha.norm.1.aemeasurable).aestronglyMeasurable ?_
  filter_upwards with x
  by_cases hx : A x = 0
  · simp [hx]
  rw [Real.norm_eq_abs, abs_div, abs_norm, div_le_iff₀ (norm_pos_iff.mpr hx), mul_comm]
  exact abs_hre_le _ _

theorem reference_int (a : TiltRow) {n : ℕ} (q : L2G n) :
    Integrable (fun y => reference a (q y)) (stdGaussian (n+n)) := by
  have hq := (Lp.memLp q).integrable one_le_two
  have ha := ((integrable_Lf a.l a.β).comp_snd (stdGaussian (n+n))).add (hq.comp_fst gaussC)
  exact ha.norm.integral_prod_left.const_mul 2

theorem variation_int (a : TiltRow) {n : ℕ} (q u v : L2G n) :
    Integrable (fun y => variation a (q y) (u y) (v y)) (stdGaussian (n+n)) := by
  have hq := (Lp.memLp q).integrable one_le_two
  have hu := (Lp.memLp u).integrable one_le_two
  have hv := (Lp.memLp v).integrable one_le_two
  have hc : Integrable (fun y => conj (v y)) (stdGaussian (n+n)) :=
    hv.norm.mono' (Complex.continuous_conj.comp_aestronglyMeasurable hv.1)
      (Filter.Eventually.of_forall fun _ => by simp)
  have ha := ((integrable_Lf a.l a.β).comp_snd (stdGaussian (n+n))).add (hq.comp_fst gaussC)
  have he := ((hu.add (hc.const_mul ((a.ρ : ℝ) : ℂ))).div_const 2).comp_fst gaussC
  have hd := ((hu.mul_prod (integrable_fibreB 1)).add (hv.mul_prod (integrable_fibreB 2))).add he
  exact (normalized_int ha hd).integral_prod_left

end

end Grothe.LowerAnalytic.HalfTilt
