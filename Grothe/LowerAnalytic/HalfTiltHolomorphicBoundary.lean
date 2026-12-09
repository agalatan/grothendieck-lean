import Grothe.LowerAnalytic.HalfTiltHolomorphicJoint
import Grothe.LowerAnalytic.HalfTiltHolomorphicMass

/-!
# Real boundary of the second insertion

H equals the weighted gradient square. On the real section H = Γ(F) − 3
and the real part of conj(P)² is F² − y². Taking the extra Gaussian average
leaves an identity for a real function of F on the original sample space.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

open MeasureTheory ProbabilityTheory Filter MvPolynomial
open scoped ComplexConjugate

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic

def Test.boundary (t : Test) (x : ℝ) : ℝ :=
  ∫ y, (x^2 - y^2) * t.g (x^2 + y^2) ∂gaussianReal 0 1

namespace Flow

variable {n : ℕ} (f : Flow (n+1))

private def edge (x : Fin (n+1) → ℝ) : ℂ :=
  let p := eval (fun i ↦ (x i : ℂ)) f.P
  f.test.value 1 p (eval (fun i ↦ (x i : ℂ)) f.H) * conj p

private lemma edge_value (t : Test) (x y z : ℝ) :
    (t.value 1 (x + Complex.I * z) y * conj ((x : ℂ) + Complex.I * z)).re =
      y * ((x^2 - z^2) * t.g (x^2 + z^2)) := by
  have hn : ‖(x : ℂ) + Complex.I * z‖^2 = x^2 + z^2 := by
    rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]
    simp [sq]
  simp [Test.value, hn]
  ring

theorem boundary₂ {F H : (Fin n → ℝ) → ℝ} {j : Fin (n+1)}
    (hs : f.RealSection F H j) (h : f.test.Bounded) :
    (∫ x, f.G₂ 1 x ∂law (n+1)).re =
      ∫ x, H x * f.test.boundary (F x) ∂stdGaussian n := by
  have hi := (f.regular_G₂ h isCompact_singleton (by simp)).integrable
    (Set.mem_singleton (1 : ℝ))
  have he : f.G₂ 1 = fun x ↦ f.edge x.1 := by
    funext x
    have hz : f.Z 1 x = fun i ↦ (x.1 i : ℂ) := funext fun i ↦ ellipse_one _ _ _
    simp [G₂, G, edge, Flow.h, p, val, hz, factor]
  rw [he, law] at hi ⊢
  have hi' : Integrable f.edge (stdGaussian (n+1)) :=
    hi.of_comp_fst (by exact NeZero.ne _)
  have hr : (∫ x, f.edge x ∂stdGaussian (n+1)).re =
      ∫ x, (f.edge x).re ∂stdGaussian (n+1) := (integral_re hi').symm
  rw [integral_fun_fst f.edge, probReal_univ, one_smul, hr]
  have hmp : MeasurePreserving (MeasurableEquiv.piFinSuccAbove (fun _ ↦ ℝ) j).symm
      ((gaussianReal 0 1).prod (stdGaussian n)) (stdGaussian (n + 1)) :=
    (measurePreserving_piFinSuccAbove (fun _ ↦ gaussianReal 0 1) j).symm _
  have hx : Integrable (fun z : ℝ × (Fin n → ℝ) ↦ (f.edge (Fin.insertNth j z.1 z.2)).re)
      ((gaussianReal 0 1).prod (stdGaussian n)) :=
    (hmp.integrable_comp_emb (MeasurableEquiv.measurableEmbedding _)).2 hi'.re
  rw [← hmp.integral_comp' (f := (MeasurableEquiv.piFinSuccAbove (fun _ ↦ ℝ) j).symm)
    (fun x ↦ (f.edge x).re)]
  change (∫ z, (f.edge (Fin.insertNth j z.1 z.2)).re
    ∂(gaussianReal 0 1).prod (stdGaussian n)) = _
  rw [integral_prod_symm _ hx]
  refine integral_congr_ae (Eventually.of_forall fun x ↦ ?_)
  simp only [edge, hs.poly, hs.multiplier, edge_value, integral_const_mul, Test.boundary]

end Flow

variable {n : ℕ} (F : MvPolynomial (Fin n) ℝ) (hF : ouL F = -(3 * F)) (t : Test)

theorem cubic_gradient :
    let f := cubicFlow F (gam F F - 3) hF t
    f.h = f.A := by
  let f := cubicFlow F (gam F F - 3) hF t
  funext q x
  have he := congrArg (eval (f.Z q x)) (freshPoly_square F 3)
  simp only [map_sum, map_mul, map_pow, map_sub, map_natCast] at he
  change eval (f.Z q x) (oldVars n (gam F F - 3)) = _
  rw [map_sub, map_ofNat, map_sub, map_ofNat]
  simpa only [Nat.cast_ofNat] using! he.symm

/-- The measure on the right is fixed as the test varies. -/
theorem gradient_test (ht : t.Bounded) {k : ℝ → ℝ}
    (hi : Integrable (fun z ↦ k (‖(reference F hF).stageP z.1‖^2 + z.2^2))
      (reference F hF).sigma)
    (hk : ∀ s, 0 ≤ s → t.kernel₂ s = smooth k s) :
    (∫ x, (eval x (gam F F) - 3) * t.boundary (eval x F) ∂stdGaussian n) =
      ∫ z, k (‖(reference F hF).stageP z.1‖^2 + z.2^2) ∂(reference F hF).sigma := by
  let f := cubicFlow F (gam F F - 3) hF t
  have hb := f.boundary₂ (cubicSection F (gam F F - 3) hF t) ht
  rw [f.mass_smoothed ht (cubic_gradient F hF t) hi hk, Complex.ofReal_re] at hb
  simp only [map_sub, map_ofNat] at hb
  exact hb.symm

end Grothe.LowerAnalytic.HalfTilt.Holomorphic
