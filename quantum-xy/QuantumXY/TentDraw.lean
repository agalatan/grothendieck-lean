import QuantumXY.TentCoefficients
import QuantumXY.TentIntegral
import QuantumXY.GaussianRounding

/-! The improved internal gain has the same exterior payment as a single
Schmidt profile, and a positive bonus at nonzero strength away from collinearity. -/
noncomputable section
namespace QuantumXY.Gaussian
open MeasureTheory Refined

lemma tent_integrable {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω}
    [IsProbabilityMeasure μ] {g : Ω → ℝ} (k : Fin 270) (hg : Measurable g)
    (hb : ∀ p, |g p| ≤ 1) : Integrable (fun p => tentGain k (g p)) μ :=
  bounded_integral ((tentGain_cont k).measurable.comp hg) fun p => by
    obtain ⟨hl,hu⟩ := tentGain_bounds k (hb p)
    rwa [abs_of_nonneg hl]

set_option maxHeartbeats 500000 in
private lemma tent_expectation {t : ℝ} (ht : |t| ≤ 1) (k : Fin 270) :
    boostK k * (absoluteMoment t + 7/10 * lossK k * (1-t^2)) ≤
      ∫ p, tentGain k (sample t p) ∂mu2 := by
  obtain ⟨hl,hu⟩ := menu_bounds k
  rcases hl.eq_or_lt with h | h
  · have hh : boostK k = 0 := by
      unfold boostK
      rw [show (k.val:ℝ) = 0 by linarith only [h],mul_zero,zero_div]
    rw [hh,zero_mul]
    exact integral_nonneg fun p => (tentGain_bounds k (sample_le t p)).1
  obtain ⟨ha,hb,hc,hd,he⟩ := windows h hu
  have ht' : 0 ≤ 1-t^2 := by rw [← sq_abs]; nlinarith [abs_nonneg t]
  have hi : Integrable (fun p => |sample t p|) mu2 :=
    (bounded_integral (sample_meas t) (sample_le t)).abs
  have hw := (wedge_integrable ha (hb.trans hc) t).const_mul (height₀ ((k.val:ℝ)/1000))
  have hw' := (wedge_integrable (ha.trans_le hb) hc t).const_mul (height₁ ((k.val:ℝ)/1000))
  have hs := hi.const_mul (boostK k)
  have hm := integral_mono ((hs.add hw').add hw)
    (tent_integrable k (sample_meas t) (sample_le t)) (fun p => wedges_le k (sample t p) rfl h hu)
  rw [integral_add' (hs.add hw') hw, integral_add' hs hw',
    integral_const_mul, integral_const_mul, integral_const_mul, absolute_eq ht] at hm
  refine le_trans ?_ hm
  have hp := mul_le_mul_of_nonneg_right (area k rfl h hu) ht'
  have hg := mul_le_mul_of_nonneg_left (wedge_lower ht ha (hb.trans hc)) hd
  have hf := mul_le_mul_of_nonneg_left (wedge_lower ht (ha.trans_le hb) hc) he
  linarith only [hp,hg,hf]

theorem tent_draw {V : Type*} [Fintype V] {v : V → EuclideanSpace ℝ V}
    (hv : ∀ i, ‖v i‖ = 1) (i j : V) (k : Fin 270) :
    boostK k * (absoluteMoment (corr v i j) + 7/10 * lossK k * (1-(corr v i j)^2)) ≤
      ∫ g, tentGain k (Qubit.cosine (draw v g) i j) ∂source V := by
  rw [expectation hv i j (tentGain k) (tentGain_cont k).measurable]
  exact tent_expectation (abs_le.mpr (corr_bounds hv i j)) k

end QuantumXY.Gaussian
