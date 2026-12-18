import QuantumXY.TentDraw

/-! The enhanced observable fits the same bounded, Lipschitz comparison
as the original signed cosine. -/
noncomputable section
namespace QuantumXY.Gaussian
open MeasureTheory Refined
variable {V : Type*} [Fintype V] {v : V → EuclideanSpace ℝ V}

lemma tent_abs (k : Fin 270) (x : ℝ) (hx : |x| ≤ 1) : |tentGain k x| ≤ 1 := by
  obtain ⟨hl,hu⟩ := tentGain_bounds k hx
  rwa [abs_of_nonneg hl]

theorem moments (G : Graph V) (hv : ∀ i, ‖v i‖ = 1) :
    Qubit.Moments G v (source V) (draw v) where
  unit := draw_unit
  integrable := draw_integrable
  signed i j _ := by rw [signed_draw hv]; exact sub_le_self _ (by norm_num)
  tentIntegrable i j k := by
    apply tent_integrable k (draw_meas (v := v) i j)
    intro g
    rw [Qubit.cosine,abs_neg]
    simpa only [draw_unit,one_mul] using abs_real_inner_le_norm (draw v g i) (draw v g j)
  tent i j k _ := (sub_le_self _ (by norm_num)).trans (tent_draw hv i j k)

end QuantumXY.Gaussian
