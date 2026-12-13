import QuantumXY.Pairing
import Mathlib.Analysis.Real.Pi.Wallis
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Algebra.InfiniteSum.ENNReal

/-! Explicit angular functions. Wallis' product normalizes both coefficient
sequences, so the two series converge even at ±1. -/
noncomputable section
namespace QuantumXY

open Filter Real.Wallis
open scoped Topology

private lemma partial_coeff (n : ℕ) :
    ∑ i ∈ Finset.range n, coeff i = 4*(n : ℝ)*(n+1)*coeff n := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [Finset.sum_range_succ, ih, coeff]
    push_cast
    field_simp
    ring

private lemma wallis_coeff (n : ℕ) :
    (2*(n : ℝ)+1)*(n+1)*W n*coeff n = 1 := by
  induction n with
  | zero => norm_num [W, coeff]
  | succ n ih =>
    rw [W_succ, coeff]
    push_cast
    conv_rhs => rw [← ih]
    field_simp
    ring

/-- The signed angular coefficients sum to one, including the factor π/4. -/
theorem signed_sum : HasSum (fun n => Real.pi/4*coeff n) 1 := by
  apply (hasSum_iff_tendsto_nat_of_nonneg (fun i => by have := coeff_pos i; positivity) _).mpr
  have h := ((tendsto_natCast_div_add_atTop (1/2 : ℝ)).const_mul (Real.pi/2)).div
    tendsto_W_nhds_pi_div_two (by positivity)
  rw [mul_one, div_self (by positivity : Real.pi/2 ≠ 0)] at h
  refine h.congr (fun n => ?_)
  rw [← Finset.mul_sum, partial_coeff]
  have hw := W_pos n
  simp only [Pi.div_apply]
  field_simp
  linarith only [congrArg (fun r : ℝ => n * r) (wallis_coeff n)]

lemma wallis_abs (n : ℕ) : absCoeff n = 2/Real.pi*W n := by
  induction n with
  | zero => simp [absCoeff, W]
  | succ n ih =>
    rw [absCoeff, ih, W_succ]
    field_simp
    ring

private lemma abs_step (n : ℕ) : 0 ≤ absCoeff (n+1)-absCoeff n := by
  rw [absCoeff, wallis_abs n]
  have := W_pos n
  rw [mul_add, mul_one, add_sub_cancel_left]
  positivity

theorem abs_sum : HasSum (fun n => absCoeff (n+1)-absCoeff n) (1-2/Real.pi) := by
  apply (hasSum_iff_tendsto_nat_of_nonneg abs_step _).mpr
  have h := (tendsto_W_nhds_pi_div_two.const_mul (2/Real.pi)).sub_const (2/Real.pi)
  rw [show 2/Real.pi * (Real.pi/2) = 1 by field_simp] at h
  refine h.congr (fun n => ?_)
  rw [Finset.sum_range_sub, wallis_abs, absCoeff]

def signedMoment (t : ℝ) : ℝ := ∑' k : ℕ, Real.pi/4 * coeff k * t^(2*k+1)
def absoluteMoment (t : ℝ) : ℝ :=
  2/Real.pi + ∑' k : ℕ, (absCoeff (k+1)-absCoeff k) * t^(2*(k+1))

private lemma norm_term {t b : ℝ} (ht : -1 ≤ t) (ht' : t ≤ 1) (hb : 0 ≤ b) (n : ℕ) :
    ‖b*t^n‖ ≤ b := by
  rw [Real.norm_eq_abs, abs_mul, abs_of_nonneg hb, abs_pow]
  exact mul_le_of_le_one_right hb (pow_le_one₀ (abs_nonneg _) (abs_le.mpr ⟨ht, ht'⟩))

theorem signed_phase : Phase signedMoment where
  series t ht ht' := (signed_sum.summable.of_norm_bounded
    (f := fun k => Real.pi/4 * coeff k * t^(2*k+1))
    (fun k => norm_term ht ht' (by have := coeff_pos k; positivity) _)).hasSum
  one := by simp only [signedMoment, one_pow, mul_one, signed_sum.tsum_eq]

theorem absolute_phase : AbsPhase absoluteMoment := by
  intro t ht ht'
  unfold absoluteMoment
  rw [add_sub_cancel_left]
  exact (abs_sum.summable.of_norm_bounded
    (f := fun k => (absCoeff (k+1)-absCoeff k)*t^(2*(k+1)))
    (fun k => norm_term ht ht' (abs_step k) _)).hasSum

end QuantumXY
