import QuantumXY.Endpoints
import QuantumXY.Projection
import QuantumXY.AngularLaw

/-! A common random direction source for the physical qubit theorem. -/
noncomputable section
namespace QuantumXY.Gaussian
open MeasureTheory

variable {V : Type*} [Fintype V] {a b : EuclideanSpace ℝ V}
  {v : V → EuclideanSpace ℝ V}

lemma project_map (ha : ‖a‖ = 1) : (source V).map (project a) = gaussC := by
  have he := congrArg (Measure.map Prod.fst) (pair_law ha ha rfl)
  rw [Measure.map_map measurable_fst
    ((project a).continuous.measurable.prodMk (project a).continuous.measurable),
    Measure.map_map measurable_fst (correlate _).continuous.measurable] at he
  change (source V).map (project a) = mu2.map Prod.fst at he
  simpa only [mu2,Measure.map_fst_prod,measure_univ,one_smul] using he

def direction (x : ℂ) : ℂ := if x = 0 then 1 else ‖x‖⁻¹ • x

lemma direction_unit (x : ℂ) : ‖direction x‖ = 1 := by
  unfold direction
  split
  · exact norm_one
  next hx => simp [hx]

lemma direction_meas : Measurable direction := by
  unfold direction
  exact Measurable.ite (measurableSet_singleton _) measurable_const
    (measurable_norm.inv.smul measurable_id)

lemma projected_ne (ha : ‖a‖ = 1) : ∀ᵐ g ∂source V, project a g ≠ 0 := by
  apply ae_of_ae_map (project a).continuous.measurable.aemeasurable (p := fun x => x ≠ 0)
  rw [project_map ha]
  exact nonzero

def draw (v : V → EuclideanSpace ℝ V) (g : V → ℂ) (i : V) :=
  direction (project (v i) g)

lemma draw_unit (g : V → ℂ) (i : V) : ‖draw v g i‖ = 1 := direction_unit _

lemma draw_meas (i j : V) : Measurable (fun g => Qubit.cosine (draw v g) i j) := by
  have hm (k : V) : Measurable (fun g => draw v g k) :=
    direction_meas.comp (project (v k)).continuous.measurable
  have hc : Continuous (fun p : ℂ × ℂ => inner ℝ p.1 p.2) := continuous_fst.inner continuous_snd
  exact (hc.measurable.comp ((hm i).prodMk (hm j))).neg

lemma draw_integrable (i j : V) :
    Integrable (fun g => Qubit.cosine (draw v g) i j) (source V) := by
  apply bounded_integral (draw_meas i j)
  intro g
  rw [Qubit.cosine,abs_neg]
  simpa only [draw_unit,one_mul] using abs_real_inner_le_norm (draw v g i) (draw v g j)

private lemma correspondence (hv : ∀ i, ‖v i‖ = 1) (i j : V) :
    ∀ᵐ g ∂source V, Qubit.cosine (draw v g) i j =
      cosine (project (v i) g) (project (-v j) g) := by
  filter_upwards [projected_ne (hv i),projected_ne (hv j)] with g hi hj
  rw [Qubit.cosine,draw,draw,direction,direction,ite_eq_right hi,ite_eq_right hj,project_neg,
    cosine,inner_neg_right,norm_neg,real_inner_smul_left,real_inner_smul_right]
  ring

theorem expectation (hv : ∀ i, ‖v i‖ = 1) (i j : V) (f : ℝ → ℝ) (hf : Measurable f) :
    (∫ g, f (Qubit.cosine (draw v g) i j) ∂source V) =
      ∫ p, f (sample (corr v i j) p) ∂mu2 := by
  have he := pair_law (hv i) (show ‖-v j‖ = 1 by rw [norm_neg,hv])
    (show inner ℝ (v i) (-v j) = corr v i j by rw [inner_neg_right,corr])
  have hm := (project (v i)).continuous.measurable.prodMk (project (-v j)).continuous.measurable
  have hk : Measurable (fun p : ℂ × ℂ => f (cosine p.1 p.2)) := hf.comp cosine_meas
  have ht := congrArg (fun μ : Measure (ℂ × ℂ) => ∫ p, f (cosine p.1 p.2) ∂μ) he
  rw [integral_map hm.aemeasurable hk.aestronglyMeasurable,
    integral_map (correlate _).continuous.measurable.aemeasurable hk.aestronglyMeasurable] at ht
  refine Eq.trans (integral_congr_ae ((correspondence hv i j).mono (fun _ h => congrArg f h))) ?_
  exact ht

theorem signed_draw (hv : ∀ i, ‖v i‖ = 1) (i j : V) :
    (∫ g, Qubit.cosine (draw v g) i j ∂source V) = signedMoment (corr v i j) :=
  (expectation hv i j id measurable_id).trans (signed_eq (abs_le.mpr (corr_bounds hv i j)))

theorem absolute_draw (hv : ∀ i, ‖v i‖ = 1) (i j : V) :
    (∫ g, |Qubit.cosine (draw v g) i j| ∂source V) = absoluteMoment (corr v i j) :=
  (expectation hv i j abs continuous_abs.measurable).trans
    (absolute_eq (abs_le.mpr (corr_bounds hv i j)))

theorem moments (G : Graph V) (hv : ∀ i, ‖v i‖ = 1) :
    Qubit.Moments G v (source V) (draw v) where
  unit := draw_unit
  integrable := draw_integrable
  signed i j _ := by rw [signed_draw hv]; exact sub_le_self _ (by norm_num)
  absolute i j _ := by rw [absolute_draw hv]; exact sub_le_self _ (by norm_num)

end QuantumXY.Gaussian
