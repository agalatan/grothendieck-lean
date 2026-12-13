import QuantumXY.PartialPair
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
  absolute : ∀ i j, 0 < Refined.weight G (i,j) →
    absoluteMoment (corr v i j) - 1/10^7 ≤ ∫ ω, |cosine (z ω) i j| ∂μ

variable (b : Matching G)

lemma avg_integrable (h : Moments G v μ z) (i j : V) :
    Integrable (fun ω => planarValue b (z ω) i j) μ :=
  ((integrable_const 1).add ((h.integrable i j).const_mul (retain b i j))).add
    ((h.integrable i j).abs.const_mul (b.flag i j * boost))

lemma average_integrable (h : Moments G v μ z) :
    Integrable (fun ω => G.arc (planarValue b (z ω))) μ := by
  simp only [Refined.arc_sum]
  exact integrable_finsetSum _ (fun e _ => (avg_integrable b h e.1 e.2).const_mul _)

lemma average_eq (h : Moments G v μ z) :
    (∫ ω, G.arc (planarValue b (z ω)) ∂μ) =
      G.arc (fun i j => 1 + retain b i j * (∫ ω, cosine (z ω) i j ∂μ) +
        b.flag i j * boost * (∫ ω, |cosine (z ω) i j| ∂μ)) := by
  simp only [Refined.arc_sum]
  rw [integral_finsetSum (f := fun e : V × V => fun ω =>
    Refined.weight G e * planarValue b (z ω) e.1 e.2) _
      (fun e _ => (avg_integrable b h _ _).const_mul _)]
  refine Finset.sum_congr rfl ?_
  rintro ⟨i,j⟩ _
  rw [integral_const_mul]
  congr 1
  change (∫ ω, planarValue b (z ω) i j ∂μ) = _
  unfold planarValue
  have hi : Integrable (fun ω => 1 + retain b i j * cosine (z ω) i j) μ :=
    (integrable_const 1).add ((h.integrable i j).const_mul (retain b i j))
  rw [integral_add hi
    ((h.integrable i j).abs.const_mul (b.flag i j * boost)),
    integral_add (integrable_const 1) ((h.integrable i j).const_mul (retain b i j)),
    integral_const_mul,integral_const_mul,integral_const]
  simp

private lemma retain_le (loopless : ∀ i, G.q i i = 0) (i j : V) : retain b i j ≤ 1 := by
  have hh : ∀ a d, 0 ≤ 1-loss*b.outside a d ∧ 1-loss*b.outside a d ≤ 1 := by
    intro a d
    obtain ⟨hl,hu⟩ := b.bounds loopless a d
    unfold loss
    constructor <;> linarith
  exact (mul_le_mul (hh i j).2 (hh j i).2 (hh j i).1 zero_le_one).trans_eq (one_mul _)

/-- The single draw is used for the whole graph. Only positive edges
need to meet the two accuracy targets. -/
theorem average_lower (loopless : ∀ i, G.q i i = 0) (h : Moments G v μ z) :
    b.energy v - 2/10^7 ≤ ∫ ω, G.arc (planarValue b (z ω)) ∂μ := by
  rw [average_eq b h,← G.arc_const (2/10^7)]
  unfold Matching.energy
  rw [← Graph.arc_sub,Refined.arc_sum,Refined.arc_sum]
  refine Finset.sum_le_sum ?_
  rintro ⟨i,j⟩ _
  rcases (Refined.weight_nonneg G (i,j)).eq_or_lt with he | he
  · rw [← he,zero_mul,zero_mul]
  apply mul_le_mul_of_nonneg_left _ he.le
  have hp := mul_le_mul_of_nonneg_left (h.signed i j he) (retain_nonneg b loopless i j)
  have hn : 0 ≤ b.flag i j * boost := mul_nonneg (b.nonneg i j) (by unfold boost; norm_num)
  have hq := mul_le_mul_of_nonneg_left (h.absolute i j he) hn
  have hc : b.flag i j * boost ≤ 1 := by
    rcases b.capacity loopless i j with hf | hf <;> rw [hf] <;> norm_num [boost]
  change 1 + retain b i j * signedMoment (corr v i j) +
    b.flag i j * boost * absoluteMoment (corr v i j) - 2/10^7 ≤ _
  linarith only [hp,hq,hc,retain_le b loopless i j]

end QuantumXY.Qubit
