import QuantumXY.Adaptive

/-! Explicit charges for an ordinary matching of pairs with fixed amplitudes. -/
noncomputable section
namespace QuantumXY.Refined

def atten (k : ℝ) : ℝ := 2*k^2/(1+k^2)
def boost (k : ℝ) : ℝ := 2*k/(1+k^2)
def factor : ℝ := (63661/100000)/(2/Real.pi)

def momentFloor (t : ℝ) : ℝ :=
  factor*(2/Real.pi + ∑ j ∈ Finset.range 7, (absCoeff (j+1)-absCoeff j)*t^(2*(j+1)))

theorem moment_lower {t : ℝ} (ht : -1 ≤ t) (ht' : t ≤ 1) :
    momentFloor t ≤ absoluteMoment t := by
  have hc : ∀ j : ℕ, 0 ≤ (absCoeff (j+1)-absCoeff j)*t^(2*(j+1)) := by
    intro j
    rw [wallis_abs (j+1), wallis_abs j, Real.Wallis.W_succ]
    have hh : 1 ≤ (2*(j : ℝ)+2)/(2*j+1)*((2*j+2)/(2*j+3)) := by
      field_simp
      linarith
    have := Real.Wallis.W_pos j
    apply mul_nonneg
    · linarith only [mul_le_mul_of_nonneg_left hh
        (by positivity : 0 ≤ 2/Real.pi*Real.Wallis.W j)]
    · rw [pow_mul]
      positivity
  have hf : factor ≤ 1 := by
    unfold factor
    rw [div_le_iff₀ (by positivity),one_mul,le_div_iff₀ Real.pi_pos]
    linarith only [Real.pi_lt_d6]
  unfold momentFloor
  refine le_trans (mul_le_of_le_one_left (add_nonneg (by positivity)
    (Finset.sum_nonneg fun j _ => hc j)) hf) ?_
  have hh := sum_le_hasSum (Finset.range 7) (fun j _ => hc j) (absolute_phase t ht ht')
  linarith only [hh]

variable {V R : Type*} [Fintype V] [NormedAddCommGroup R] [InnerProductSpace ℝ R]
  {G : Graph V}

/-- A symmetric partial pairing with at most one nonzero entry per row.
A zero amplitude means that the qubit keeps its original polarization. -/
structure Pairs (G : Graph V) where
  k : V → V → ℝ
  pos : ∀ i j, 0 ≤ k i j
  cap : ∀ i j, k i j ≤ 26/100
  symm : ∀ i j, k i j = k j i
  support : ∀ i j, G.q i j = 0 → k i j = 0
  unique : ∀ i j l, k i j ≠ 0 → k i l ≠ 0 → j = l

namespace Pairs
variable (p : Pairs G)

lemma cancel (i j : V) :
    G.q i j * (atten (p.k i j)/G.q i j) = atten (p.k i j) := by
  by_cases h : G.q i j = 0
  · simp [p.support i j h,atten]
  exact mul_div_cancel₀ _ h

lemma row (i : V) : (∑ j, atten (p.k i j)) ≤ δ := by
  classical
  by_cases h : ∃ j, p.k i j ≠ 0
  · obtain ⟨j,hj⟩ := h
    rw [Finset.sum_eq_single j]
    · exact (schmidt (p.pos i j) (p.cap i j)).2
    · intro l _ hl
      have hh : p.k i l = 0 := by
        by_contra ht
        exact hl (p.unique i l j ht hj)
      simp [hh,atten]
    · simp
  simp only [not_exists, not_not] at h
  norm_num [h,atten,δ]

variable (v : V → R)

def plan (H : ℝ → ℝ) : Plan G where
  d i j := atten (p.k i j)/G.q i j
  u i j := boost (p.k i j)*H (corr v i j)
  pos i j := div_nonneg (schmidt (p.pos i j) (p.cap i j)).1 (G.q0 i j)
  symm i j := by rw [p.cancel, p.cancel, p.symm i j]
  cap i := by simp only [mean,p.cancel]; exact p.row i

/-- The expected energy in the moment model dominates the score computed
using the truncated absolute series on every internal edge. -/
theorem plan_le (hv : ∀ i, ‖v i‖ = 1) :
    (p.plan v momentFloor).paired v ≤ (p.plan v absoluteMoment).paired v := by
  refine G.arc_mono (fun i j => ?_)
  have hp : 0 ≤ boost (p.k i j) := by
    have := p.pos i j
    unfold boost
    positivity
  have hh := mul_le_mul_of_nonneg_left
    (moment_lower (corr_bounds hv i j).1 (corr_bounds hv i j).2) hp
  simp only [plan,Plan.other,Plan.own,Plan.load]
  linarith only [hh]

end Pairs
end QuantumXY.Refined
