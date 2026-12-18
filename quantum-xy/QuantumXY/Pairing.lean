import QuantumXY.Guarantee

/-! Bounds on the two angular moments used to score partially entangled pairs. -/
noncomputable section
namespace QuantumXY

/-- Mean absolute cosine under the density proportional to cos^(2k). -/
def absCoeff : ℕ → ℝ
  | 0 => 2/Real.pi
  | k+1 => absCoeff k * (1 + 1/((2*(k : ℝ)+1)*(2*(k : ℝ)+3)))

private lemma coeff_step (k : ℕ) : 0 < absCoeff k ∧ absCoeff k ≤ absCoeff (k+1) := by
  have hp : 0 < absCoeff k := by
    induction k with
    | zero => rw [absCoeff]; positivity
    | succ k ih => rw [absCoeff]; positivity
  refine ⟨hp, ?_⟩
  rw [absCoeff, mul_add, mul_one]
  exact le_add_of_nonneg_right (by positivity)

/-- Absolute phase identity from the polar integral in the paper. -/
def AbsPhase (H : ℝ → ℝ) : Prop :=
  ∀ t : ℝ, -1 ≤ t → t ≤ 1 →
    HasSum (fun k : ℕ => (absCoeff (k+1)-absCoeff k) * t^(2*(k+1))) (H t - 2/Real.pi)

theorem AbsPhase.lower {H : ℝ → ℝ} (h : AbsPhase H) {t : ℝ} (ht : -1 ≤ t) (ht' : t ≤ 1) :
    phaseFloor t ≤ H t := by
  have hs := sum_le_hasSum (Finset.range 3) (fun k _ =>
    mul_nonneg (sub_nonneg.mpr (coeff_step k).2)
      (by rw [pow_mul]; positivity : 0 ≤ t^(2*(k+1)))) (h t ht ht')
  norm_num [Finset.sum_range_succ, absCoeff] at hs
  refine (phase_floor t).trans ?_
  linarith only [hs]

theorem Phase.upper {F : ℝ → ℝ} (h : Phase F) {t : ℝ} (ht : -1 ≤ t) (ht' : t ≤ 1) :
    F t ≤ beta t := by
  rcases le_total t 0 with ht0 | ht0
  · have hn : F t ≤ 0 := by
      refine hasSum_le (fun k => ?_) (h.series t ht ht') (hasSum_zero (α := ℝ))
      have hc := coeff_pos k
      rw [pow_succ, pow_mul]
      exact mul_nonpos_of_nonneg_of_nonpos (by positivity)
        (mul_nonpos_of_nonneg_of_nonpos (by positivity) ht0)
    unfold beta
    linarith
  have hs := h.series 1 (by norm_num) le_rfl
  simp only [one_pow, mul_one, h.one] at hs
  have hs' := hs.mul_right t
  rw [one_mul] at hs'
  refine le_trans (hasSum_le (fun k => ?_) (h.series t ht ht') hs') (by unfold beta; linarith)
  have hc := coeff_pos k
  apply mul_le_mul_of_nonneg_left _ (by positivity)
  rw [pow_succ]
  exact mul_le_of_le_one_left ht0 (pow_le_one₀ ht0 ht')

end QuantumXY
