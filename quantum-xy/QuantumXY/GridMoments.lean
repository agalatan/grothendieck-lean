import QuantumXY.GridCost

/-! Uniform first-moment estimates for both angular observables under
coordinatewise quantization. No union bound over the graph is needed. -/
noncomputable section
namespace QuantumXY.Grid
open Gaussian MeasureTheory

lemma cosine_diff {x y u w : ℂ} (hy : ‖y‖ = 1) (hu : ‖u‖ = 1) :
    |-inner ℝ x y - -inner ℝ u w| ≤ ‖x-u‖ + ‖y-w‖ := by
  have he : -inner ℝ x y - -inner ℝ u w =
      -(inner ℝ (x-u) y + inner ℝ u (y-w)) := by
    rw [inner_sub_left,inner_sub_right]
    ring
  rw [he,abs_neg]
  refine (abs_add_le _ _).trans (add_le_add ?_ ?_)
  · simpa only [hy,mul_one] using abs_real_inner_le_norm (x-u) y
  simpa only [hu,one_mul] using abs_real_inner_le_norm u (y-w)

variable {V : Type*} [Fintype V] {v : V → EuclideanSpace ℝ V}

def observable (v : V → EuclideanSpace ℝ V) (i j : V) (g : V → ℂ) :=
  Qubit.cosine (draw v g) i j

lemma bound (i j : V) (g : V → ℂ) : |observable v i j g| ≤ 1 := by
  rw [observable,Qubit.cosine,abs_neg]
  simpa only [draw_unit,one_mul] using abs_real_inner_le_norm (draw v g i) (draw v g j)

lemma grid_mean (hv : ∀ i, ‖v i‖ = 1) (i j : V) (f : ℝ → ℝ)
    (hf : Measurable f) (hf1 : ∀ t, |t| ≤ 1 → |f t| ≤ 1)
    (lip : ∀ r s, f r - f s ≤ |r-s|) :
    (∫ g, f (observable v i j g) ∂source V) - 2/10^8 ≤
      ∫ g, f (observable v i j (quantize (size V) g)) ∂source V := by
  have hi := bounded_integral (μ := source V) (hf.comp (draw_meas (v := v) i j))
    (fun g => hf1 _ (bound i j g))
  have hj := bounded_integral (μ := source V)
    ((hf.comp (draw_meas (v := v) i j)).comp (quantize_meas (size V)))
    (fun g => hf1 _ (bound i j _))
  have he : ∀ᵐ g ∂source V, f (observable v i j g) -
      f (observable v i j (quantize (size V) g)) ≤ penalty (v i) g + penalty (v j) g := by
    filter_upwards [direction_error (hv i),direction_error (hv j)] with g h₁ h₂
    exact (lip _ _).trans ((cosine_diff (draw_unit (v := v) g j)
      (draw_unit (v := v) (quantize (size V) g) i)).trans (add_le_add h₁ h₂))
  have hu := integral_mono_ae
    (f := fun g => f (observable v i j g) - f (observable v i j (quantize (size V) g)))
    (g := fun g => penalty (v i) g + penalty (v j) g) (hi.sub hj)
    ((penalty_integrable (hv i)).add (penalty_integrable (hv j))) he
  rw [integral_sub (f := fun g => f (observable v i j g))
      (g := fun g => f (observable v i j (quantize (size V) g))) hi hj,
    integral_add (penalty_integrable (hv i)) (penalty_integrable (hv j))] at hu
  linarith only [hu,penalty_le (hv i),penalty_le (hv j)]

end QuantumXY.Grid
