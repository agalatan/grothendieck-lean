import QuantumXY.Grid
import QuantumXY.PhaseError

/-! The mean loss of one rounded planar direction. -/
noncomputable section
namespace QuantumXY.Grid
open Gaussian MeasureTheory Real
variable {V : Type*} [Fintype V] {K : ℕ}

def quantize (K : ℕ) (g : V → ℂ) (i : V) := decode K (encode K (g i))

omit [Fintype V] in
lemma quantize_meas (K : ℕ) : Measurable (quantize (V := V) K) :=
  by
    apply Measurable.of_eval
    intro i
    have hm : Measurable (fun g : V → ℂ => g i) := measurable_pi_apply i
    exact (measurable_of_countable (decode K)).comp ((encode_meas K).comp hm)

def cost (g : V → ℂ) : ℝ := ∑ i, (2+‖g i‖^2)

lemma cost_mean : (∫ g, cost g ∂source V) = (Fintype.card V : ℝ)*3 := by
  have he (i : V) : (∫ g, ‖g i‖^2 ∂source V) = 1 := by
    have hm : MeasurePreserving (Function.eval i) (source V) gaussC :=
      measurePreserving_eval (fun _ : V => gaussC) i
    have hi := integral_map (μ := source V) hm.measurable.aemeasurable
      (show Measurable (fun z : ℂ => ‖z‖^2) by fun_prop).aestronglyMeasurable
    rw [hm.map_eq] at hi
    have hh : radius (2*1) = 1 := by rw [radius_even]; norm_num
    exact hi.symm.trans hh
  have hn (i : V) : Integrable (fun g : V → ℂ => ‖g i‖^2) (source V) :=
    Integrable.of_integral_ne_zero (by rw [he]; norm_num)
  unfold cost
  rw [integral_finsetSum (f := fun i (g : V → ℂ) => 2+‖g i‖^2) _ (fun i _ => (integrable_const 2).add (hn i))]
  simp_rw [integral_add (integrable_const 2) (hn _),he,integral_const,probReal_univ,one_smul]
  simp only [Finset.sum_const,Finset.card_univ,nsmul_eq_mul]
  ring

lemma cost_integrable : Integrable cost (source V) := by
  cases isEmpty_or_nonempty V with
  | inl h => simp
  | inr h =>
    apply Integrable.of_integral_ne_zero
    rw [cost_mean]
    positivity

lemma project_error (hK : 0 < K) {u : EuclideanSpace ℝ V} (hu : ‖u‖ = 1) (g : V → ℂ) :
    ‖project u g - project u (quantize K g)‖ ≤ cost g / K := by
  rw [← map_sub]
  change ‖∑ i, u i • (g i - quantize K g i)‖ ≤ _
  refine (norm_sum_le _ _).trans ?_
  rw [cost,Finset.sum_div]
  refine Finset.sum_le_sum fun i _ => ?_
  rw [norm_smul]
  have hi := (PiLp.norm_apply_le u i).trans_eq hu
  exact (mul_le_of_le_one_left (norm_nonneg _) hi).trans (quantize_error hK (g i))

def size (V : Type*) [Fintype V] := 10^20 * (Fintype.card V+1)

lemma size_pos (V : Type*) [Fintype V] : 0 < size V := by unfold size; positivity

lemma size_bound : (Fintype.card V : ℝ) / size V ≤ 1 / 10^20 := by
  unfold size
  push_cast
  field_simp
  linarith

def penalty (u : EuclideanSpace ℝ V) (g : V → ℂ) :=
  2*(1/10^9)*‖project u g‖⁻¹ + 2/(1/10^9)*(cost g / size V)

variable {u : EuclideanSpace ℝ V}

lemma penalty_integrable (hu : ‖u‖ = 1) : Integrable (penalty u) (source V) :=
  ((inverse_integrable hu).const_mul _).add ((cost_integrable.div_const _).const_mul _)

lemma penalty_le (hu : ‖u‖ = 1) :
    (∫ g, penalty u g ∂source V) ≤ 1/10^8 := by
  unfold penalty
  rw [integral_add ((inverse_integrable hu).const_mul _)
      ((cost_integrable.div_const _).const_mul _),integral_const_mul,
    integral_const_mul,integral_div,inverse_projection hu,cost_mean]
  have hh : √π ≤ 2 := by
    rw [Real.sqrt_le_iff]
    constructor <;> linarith [Real.pi_lt_four]
  rw [mul_comm (Fintype.card V : ℝ) 3,mul_div_assoc]
  linarith only [hh,size_bound (V := V)]

lemma direction_error (hu : ‖u‖ = 1) :
    ∀ᵐ g ∂source V, ‖direction (project u g) - direction (project u (quantize (size V) g))‖ ≤
      penalty u g := by
  filter_upwards [projected_ne hu] with g hg
  exact (phase_stability hg _ (by norm_num : (0:ℝ) < 1/10^9)).trans
    (add_le_add le_rfl (mul_le_mul_of_nonneg_left (project_error (size_pos V) hu g)
      (by norm_num)))

end QuantumXY.Grid
