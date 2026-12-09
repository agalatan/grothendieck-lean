import Grothe.LowerAnalytic.HalfTiltHolomorphicIntegral
import Grothe.LowerAnalytic.HalfTiltHolomorphicSmooth

/-!
# The inserted cubic response

A real section of P is F+i y, with y the independent extra coordinate.
The real part removes the odd term pointwise. Averaging the remaining
test against y implements the second Gaussian smoothing, giving −2F h(F²).
The right side uses the physical kernel ℓ′−2ℓ″−h′ at |Pᵣ|²+N².

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

open Filter MeasureTheory ProbabilityTheory MvPolynomial
open scoped ComplexConjugate

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic.Flow

variable {n : ℕ} (f : Flow (n + 1)) (p₀ : Profile)
  (F H : (Fin n → ℝ) → ℝ)

/-- The polynomial lift on real inputs. The distinguished variable can
be any coordinate. -/
structure RealSection (j : Fin (n+1)) : Prop where
  poly : ∀ t : ℝ, ∀ x : Fin n → ℝ,
    eval (fun i ↦ ((@Fin.insertNth n (fun _ ↦ ℝ) j t x i : ℝ) : ℂ)) f.P = F x + Complex.I * t
  multiplier : ∀ t : ℝ, ∀ x : Fin n → ℝ,
    eval (fun i ↦ ((@Fin.insertNth n (fun _ ↦ ℝ) j t x i : ℝ) : ℂ)) f.H = H x

private def endpoint (x : Fin (n+1) → ℝ) : ℂ :=
  f.test.value 1 (eval (fun i ↦ (x i : ℂ)) f.P) (eval (fun i ↦ (x i : ℂ)) f.H)

private theorem integrable_endpoint (h : f.test.Bounded) :
    Integrable f.endpoint (stdGaussian (n+1)) := by
  have hs : IsCompact ({1} : Set ℝ) := isCompact_singleton
  have hi := (f.regular_G h hs (by simp)).integrable (Set.mem_singleton (1 : ℝ))
  have he : f.G 1 = fun x ↦ f.endpoint x.1 := by
    funext x
    have hz : f.Z 1 x = fun i ↦ (x.1 i : ℂ) := funext fun i ↦ ellipse_one _ _ _
    simp [G, endpoint, Flow.h, p, val, hz, factor]
  rw [he, law] at hi
  exact hi.of_comp_fst (by exact NeZero.ne _)

private lemma real_value (p : Profile) (x y t : ℝ) :
    (p.test.value 1 (x + Complex.I * t) y).re = y * x * p.test.g (x^2 + t^2) := by
  have hn : ‖(x : ℂ) + Complex.I * t‖^2 = x^2 + t^2 := by
    rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]
    simp [sq]
  simp [Test.value, hn]

theorem response_endpoint {j : Fin (n+1)} (hs : f.RealSection F H j)
    (ht : f.test = p₀.test) :
    (∫ x, f.endpoint x ∂stdGaussian (n+1)).re =
      ∫ x, H x * F x * (-2 * p₀.h (F x ^ 2)) ∂stdGaussian n := by
  have hi := f.integrable_endpoint (ht.symm ▸ p₀.bounded)
  have he : (∫ x, f.endpoint x ∂stdGaussian (n+1)).re =
      ∫ x, (f.endpoint x).re ∂stdGaussian (n+1) := (integral_re hi).symm
  rw [he]
  have hmp : MeasurePreserving (MeasurableEquiv.piFinSuccAbove (fun _ ↦ ℝ) j).symm
      ((gaussianReal 0 1).prod (stdGaussian n)) (stdGaussian (n + 1)) :=
    (measurePreserving_piFinSuccAbove (fun _ ↦ gaussianReal 0 1) j).symm _
  have hx : Integrable (fun z : ℝ × (Fin n → ℝ) ↦ (f.endpoint (Fin.insertNth j z.1 z.2)).re)
      ((gaussianReal 0 1).prod (stdGaussian n)) :=
    (hmp.integrable_comp_emb (MeasurableEquiv.measurableEmbedding _)).2 hi.re
  rw [← hmp.integral_comp' (f := (MeasurableEquiv.piFinSuccAbove (fun _ ↦ ℝ) j).symm)
    (fun x ↦ (f.endpoint x).re)]
  change (∫ z, (f.endpoint (Fin.insertNth j z.1 z.2)).re
    ∂(gaussianReal 0 1).prod (stdGaussian n)) = _
  rw [integral_prod_symm _ hx]
  refine integral_congr_ae (Eventually.of_forall fun x ↦ ?_)
  simp only [endpoint, hs.poly, hs.multiplier, ht, real_value, integral_const_mul]
  rw [← p₀.smooth_test]
  rfl

/-- Formula (4) before extracting the dilation c³. The inner independent
normal is exactly the smoothing in the right-hand kernel. -/
theorem response {j : Fin (n+1)} (hs : f.RealSection F H j)
    (ht : f.test = p₀.test) (hd : WDeg f.w 1 f.H) :
    (∫ x, H x * F x * (-2 * p₀.h (F x ^ 2)) ∂stdGaussian n) =
      (∫ r in (0 : ℝ)..1, (r : ℂ) * ∫ x, f.liftedH r x * conj (f.liftedA r x) *
        f.liftedP r x * (smooth p₀.kernel (‖f.liftedP r x‖^2) : ℂ) ∂law (n+1)).re := by
  rw [← f.response_endpoint p₀ F H hs ht]
  have he := f.polarized (ht.symm ▸ p₀.bounded) hd
  unfold endpoint
  rw [he]
  simp only [ht, p₀.kernel_eq]

end Grothe.LowerAnalytic.HalfTilt.Holomorphic.Flow
