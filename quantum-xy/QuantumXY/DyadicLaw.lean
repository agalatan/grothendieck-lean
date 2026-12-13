import QuantumXY.Tickets
import Mathlib.MeasureTheory.Constructions.Pi

/-! The table is used independently at each vertex. A coordinatewise
domination bound gives an additive error for any bounded observable. -/
noncomputable section
namespace QuantumXY.Dyadic
open MeasureTheory
variable {V α : Type*} [Fintype V] [Fintype α] [MeasurableSpace α] [MeasurableSingletonClass α]

def iid (V : Type*) [Fintype V] (μ : Measure α) := Measure.pi fun _ : V => μ
instance (μ : Measure α) [IsProbabilityMeasure μ] : IsProbabilityMeasure (iid V μ) := by
  unfold iid
  infer_instance

variable {μ ν : Measure α} [IsProbabilityMeasure μ] [IsProbabilityMeasure ν]
  {K : ℕ}

omit [Fintype α] [MeasurableSingletonClass α] in
lemma atom (μ : Measure α) [IsProbabilityMeasure μ] (x : V → α) :
    (iid V μ).real {x} = ∏ i, μ.real {x i} := by
  have he : ({x} : Set (V → α)) = Set.univ.pi (fun i => {x i}) := by
    ext y
    simp [funext_iff]
  rw [Measure.real,he,iid,Measure.pi_pi,ENNReal.toReal_prod]
  rfl

omit [Fintype α] [MeasurableSingletonClass α] in
lemma dominate (hK : 0 < K) (h : ∀ a, (1-1/(K:ℝ))*μ.real {a} ≤ ν.real {a}) (x : V → α) :
    (1-(Fintype.card V:ℝ)/K)*(iid V μ).real {x} ≤ (iid V ν).real {x} := by
  have hp : (1:ℝ) ≤ K := by exact_mod_cast hK
  have hs : 1/(K:ℝ) ≤ 1 := div_le_one_of_le₀ hp (by linarith)
  have he : 1-(Fintype.card V:ℝ)/K ≤ (1-1/(K:ℝ))^Fintype.card V := by
    simpa only [sub_eq_add_neg,mul_neg,← mul_div_assoc,mul_one] using
      one_add_mul_le_pow (by linarith : (-2:ℝ) ≤ -(1/(K:ℝ))) (Fintype.card V)
  refine (mul_le_mul_of_nonneg_right he measureReal_nonneg).trans ?_
  rw [atom,atom,← Finset.card_univ,← Finset.prod_const,← Finset.prod_mul_distrib]
  exact Finset.prod_le_prod₀ (fun i _ => mul_nonneg (sub_nonneg.mpr hs) measureReal_nonneg)
    (fun i _ => h (x i))

lemma compare (hK : 0 < K) (h : ∀ a, (1-1/(K:ℝ))*μ.real {a} ≤ ν.real {a})
    (F : (V → α) → ℝ) (hb : ∀ x, |F x| ≤ 1) :
    (∫ x, F x ∂iid V μ) - 2*((Fintype.card V:ℝ)/K) ≤ ∫ x, F x ∂iid V ν := by
  classical
  let d : ℝ := (Fintype.card V:ℝ)/K
  have hp : 0 ≤ d := by unfold d; positivity
  have hl : (1-d)*(∫ x, 1 + F x ∂iid V μ) ≤ ∫ x, 1 + F x ∂iid V ν := by
    rw [integral_fintype Integrable.of_finite,integral_fintype Integrable.of_finite,
      Finset.mul_sum]
    refine Finset.sum_le_sum fun x _ => ?_
    rw [smul_eq_mul,smul_eq_mul,← mul_assoc]
    exact mul_le_mul_of_nonneg_right (dominate hK h x) (by linarith [(abs_le.mp (hb x)).1])
  have hu : (∫ x, F x ∂iid V μ) ≤ 1 := by
    have hh := integral_mono (μ := iid V μ) (f := F) Integrable.of_finite (integrable_const 1)
      (fun x => (abs_le.mp (hb x)).2)
    simpa using hh
  rw [integral_add (integrable_const 1) (show Integrable F (iid V μ) from Integrable.of_finite),
    integral_add (integrable_const 1) (show Integrable F (iid V ν) from Integrable.of_finite)] at hl
  simp only [integral_const,probReal_univ,one_smul] at hl
  change _ - 2*d ≤ _
  linarith only [hl,mul_le_mul_of_nonneg_left hu hp]

variable {β : Type*} [MeasurableSpace β]

omit [Fintype α] [MeasurableSingletonClass α] in
lemma change_law (ρ : Measure β) [IsProbabilityMeasure ρ] (q : β → α) (hq : Measurable q)
    (F : (V → α) → ℝ) (hf : Measurable F) :
    (∫ x, F x ∂iid V (ρ.map q)) =
      ∫ x, F (fun i => q (x i)) ∂iid V ρ := by
  have he : (iid V ρ).map (fun x i => q (x i)) = iid V (ρ.map q) :=
    Measure.pi_map_pi (μ := fun _ => ρ) (f := fun _ => q) (fun _ => hq.aemeasurable)
  rw [← he,integral_map _ hf.aestronglyMeasurable]
  exact (Measurable.of_eval (fun i => hq.comp (measurable_pi_apply i))).aemeasurable

end QuantumXY.Dyadic
