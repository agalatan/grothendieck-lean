import Grothe.LowerAnalytic.HalfTiltHolomorphicUnit
import Grothe.LowerAnalytic.HalfTiltSpline

/-!
# A common sample space for every tested direction

The independent draws and the observables A, P are fixed by the cubic.
Only the insertion H varies. Consequently the two physical kernels use
literally the same measure and argument in the joint budget.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

open MeasureTheory MvPolynomial

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic

variable {n : ℕ} (F : MvPolynomial (Fin n) ℝ) (hF : ouL F = -(3 * F))

private def zeroTest : Test where
  g := fun _ ↦ 0
  dg := fun _ ↦ 0
  ddg := fun _ ↦ 0
  first s := hasDerivAt_const s 0
  second s := hasDerivAt_const s 0

def reference := cubicFlow F 0 hF zeroTest

/-- This is exactly the radial argument used by the directional comparison. -/
theorem noise_argument (c : ℝ) :
    noiseArg (2*c^2) (fun z ↦ c^2 * ‖(reference F hF).stageP z‖^2) =
      (reference F hF).argument c := by
  funext z
  unfold noiseArg radialArg Flow.argument
  ring

/-- Package the physical response and its cost on the common product law.
The input kernel only needs to agree on the nonnegative half-line. -/
theorem response_direction (hn : (∫ x, eval x F ^ 2 ∂stdGaussian n) = 1)
    (α : Fin n → ℝ) (ha : ∑ i, α i ^ 2 = 1) (p : Profile) (c : ℝ) (b : Budget)
    (k : ℝ → ℝ → ℝ) (hk : ∀ s, 0 ≤ s → k s (2*c^2) = p.physical s (2*c^2)) :
    let f := reference F hF
    let v := noiseArg (2*c^2) (fun z ↦ c^2 * ‖f.stageP z‖^2)
    ∃ d : Direction b (noisyLaw (n+1)) c (f.stageA ∘ Prod.fst) (f.stageP ∘ Prod.fst)
      v (fun z ↦ k (v z) (2*c^2)),
      (∫ x, eval x (form α) * eval x F * (-2 * (c * p.h (c^2 * eval x F ^ 2))) ∂stdGaussian n) =
        c^2 * d.response := by
  dsimp only
  rw [noise_argument]
  let f := reference F hF
  have he : (fun z ↦ k (f.argument c z) (2*c^2)) =
      (fun z ↦ p.physical (f.argument c z) (2*c^2)) := by
    funext z
    exact hk _ (by unfold Flow.argument; positivity)
  rw [he]
  refine ⟨unitDirection F α hF (p.dilate c).test hn ha p c b, ?_⟩
  exact inserted_probe F (form α) hF (form_eigen α) p c

end Grothe.LowerAnalytic.HalfTilt.Holomorphic
