import QuantumXY.EnhancedPairValue
import Mathlib.MeasureTheory.Integral.Bochner.Basic

/-! Average over any common source of planar directions. The predictions
needed from that source consist of two angular moments on each positive
edge. No distribution or collision assumption on matchings is required. -/
noncomputable section
namespace QuantumXY.Qubit
open MeasureTheory
variable {V R Ω : Type*} [Fintype V] [NormedAddCommGroup R] [InnerProductSpace ℝ R]
  {G : Graph V} [MeasurableSpace Ω] {μ : Measure Ω} [IsProbabilityMeasure μ]
  {z : Ω → V → ℂ} {v : V → R}

/-- The two remaining moment tests on the angular source. A pointwise
loss of 10⁻⁷ in each expectation fits the implementation allowance. -/
structure Moments (G : Graph V) (v : V → R) (μ : Measure Ω) (z : Ω → V → ℂ) : Prop where
  unit : ∀ ω i, ‖z ω i‖ = 1
  integrable : ∀ i j, Integrable (fun ω => cosine (z ω) i j) μ
  signed : ∀ i j, 0 < Refined.weight G (i,j) →
    signedMoment (corr v i j) - 1/10^7 ≤ ∫ ω, cosine (z ω) i j ∂μ
  tentIntegrable : ∀ i j k, Integrable (fun ω => Refined.tentGain k (cosine (z ω) i j)) μ
  tent : ∀ i j k, 0 < Refined.weight G (i,j) →
    Refined.boostK k * (absoluteMoment (corr v i j) +
      7/10 * Refined.lossK k * (1-(corr v i j)^2)) - 1/10^7 ≤
      ∫ ω, Refined.tentGain k (cosine (z ω) i j) ∂μ

variable (b : Matching G)

lemma avg_integrable (h : Moments G v μ z) (i j : V) :
    Integrable (fun ω => planarValue b v (z ω) i j) μ :=
  ((integrable_const 1).add ((h.integrable i j).const_mul (retain b v i j))).add
    ((h.tentIntegrable i j (Matching.chosen G v i j)).const_mul (b.flag i j))

lemma average_integrable (h : Moments G v μ z) :
    Integrable (fun ω => G.arc (planarValue b v (z ω))) μ := by
  simp only [Refined.arc_sum]
  exact integrable_finsetSum _ (fun e _ => (avg_integrable b h e.1 e.2).const_mul _)

lemma average_eq (h : Moments G v μ z) :
    (∫ ω, G.arc (planarValue b v (z ω)) ∂μ) =
      G.arc (fun i j => 1 + retain b v i j * (∫ ω, cosine (z ω) i j ∂μ) +
        b.flag i j * (∫ ω, Refined.tentGain (Matching.chosen G v i j) (cosine (z ω) i j) ∂μ)) := by
  simp only [Refined.arc_sum]
  rw [integral_finsetSum (f := fun e : V × V => fun ω =>
    Refined.weight G e * planarValue b v (z ω) e.1 e.2) _
      (fun e _ => (avg_integrable b h _ _).const_mul _)]
  refine Finset.sum_congr rfl ?_
  rintro ⟨i,j⟩ _
  rw [integral_const_mul]
  congr 1
  change (∫ ω, planarValue b v (z ω) i j ∂μ) = _
  unfold planarValue
  have hi : Integrable (fun ω => 1 + retain b v i j * cosine (z ω) i j) μ :=
    (integrable_const 1).add ((h.integrable i j).const_mul (retain b v i j))
  rw [integral_add hi
    ((h.tentIntegrable i j (Matching.chosen G v i j)).const_mul (b.flag i j)),
    integral_add (integrable_const 1) ((h.integrable i j).const_mul (retain b v i j)),
    integral_const_mul,integral_const_mul,integral_const]
  simp

/-- The single draw is used for the whole graph. Only positive edges
need to meet the two accuracy targets. -/
theorem average_lower (loopless : ∀ i, G.q i i = 0) (h : Moments G v μ z) :
    b.energy v - 2/10^7 ≤ ∫ ω, G.arc (planarValue b v (z ω)) ∂μ := by
  rw [average_eq b h,← G.arc_const (2/10^7)]
  unfold Matching.energy
  rw [← Graph.arc_sub,Refined.arc_sum,Refined.arc_sum]
  refine Finset.sum_le_sum ?_
  rintro ⟨i,j⟩ _
  rcases (Refined.weight_nonneg G (i,j)).eq_or_lt with he | he
  · rw [← he,zero_mul,zero_mul]
  apply mul_le_mul_of_nonneg_left _ he.le
  have hp := mul_le_mul_of_nonneg_left (h.signed i j he) (retained_bounds b v loopless i j).1
  have hq := mul_le_mul_of_nonneg_left (h.tent i j (Matching.chosen G v i j) he) (b.nonneg i j)
  have hc : b.flag i j ≤ 1 := by
    rcases b.capacity loopless i j with hf | hf <;> simp [hf]
  change 1 + retain b v i j * signedMoment (corr v i j) +
    b.flag i j * Matching.pairBoost G v i j *
      (absoluteMoment (corr v i j) + 7/10 * Matching.pairLoss G v i j * (1-(corr v i j)^2)) -
        2/10^7 ≤ _
  unfold Matching.pairBoost Matching.pairLoss
  linarith only [hp,hq,hc,(retained_bounds b v loopless i j).2]

end QuantumXY.Qubit
