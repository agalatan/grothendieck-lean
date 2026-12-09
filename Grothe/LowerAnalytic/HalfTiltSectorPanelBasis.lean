import Grothe.LowerAnalytic.HalfTiltSectorPanelAction
import Grothe.LowerAnalytic.HalfTiltSectorFields
import Grothe.LowerAnalytic.HalfTiltSectorPair

/-!
# The ten real tangent coordinates as fixed Fourier polynomials

The even frame uses a conjugate in its second column. Consequently only
the radial part of that column changes sign in the fourth basis vector.
The odd frame is complex linear, so its last three columns are the first
three multiplied by i.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel

open Grothe.Lower Complex
open scoped ComplexConjugate

private def imagF : Fourier := [{imag := 1}]

private theorem eval_imagF (x : Fin 10 → ℝ) (w s : ℝ) (z : ℂ) :
    Fourier.eval imagF x w s z = I := by
  simp [imagF, Term.eval, Term.factor, Term.phase]

open Grothe.LowerAnalytic.HalfTilt.Sector.Fourier in
def evenBasis (a : TiltRow) : Fin 4 → Fourier :=
  let m := frame a
  let L := add (scale m.ea radius) (scale (-m.ea/2) oneF)
  let B := add (scale m.eb radius) (scale ((m.ec*a.ρ-m.eb)/2) oneF)
  let D := scale m.ec (mul (square Fourier.visible) halfRoot)
  ![L, add B D, mul imagF L, mul imagF (sub D B)]

open Grothe.LowerAnalytic.HalfTilt.Sector.Fourier in
def oddBasis (a : TiltRow) : Fin 6 → Fourier :=
  ![oddA a, oddB a, oddC a, mul imagF (oddA a), mul imagF (oddB a), mul imagF (oddC a)]

def evenX (x : Fin 10 → ℝ) : Fin 4 → ℝ := ![x 0,x 1,x 2,x 3]
def oddX (x : Fin 10 → ℝ) : Fin 6 → ℝ := ![x 4,x 5,x 6,x 7,x 8,x 9]

theorem split_norm (x : Fin 10 → ℝ) (hx : ∑ i, x i^2 = 1) :
    (∑ i, evenX x i^2) + (∑ i, oddX x i^2) = 1 := by
  rw [← hx]
  simp [evenX, oddX, Fin.sum_univ_succ]
  ring

set_option maxHeartbeats 600000 in
private theorem even_expansion (a : TiltRow) (w : ℂ) (s : ℝ) (x : Fin 10 → ℝ) (z : ℂ) :
    let d := rebuild a w s x
    evenLinear a d / 2 + d 1 * fB1 z + d 2 * fB2 z =
      (s : ℂ) * expansion (evenX x) (fun i ↦ probe (evenBasis a i) z) := by
  simp [evenLinear, rebuild_one, rebuild_two, fB1, fB2, expansion, evenX, Fin.sum_univ_four,
    probe, evenBasis, eval_imagF, pair, div_eq_mul_inv]
  ring

private theorem odd_expansion (a : TiltRow) (w : ℂ) (s : ℝ) (x : Fin 10 → ℝ) (z : ℂ) :
    let d := rebuild a w s x
    (d 3 - ((a.α : ℝ) : ℂ) * d 4) * z + d 4 * fB4 z + d 5 * conj z =
      (s : ℂ) * expansion (oddX x) (fun i ↦ probe (oddBasis a i) z) := by
  dsimp only
  rw [rebuild_three, rebuild_four, rebuild_five]
  simp [fB4, expansion, oddX, Fin.sum_univ_six, probe, oddBasis, eval_imagF,
    Fourier.oddA, Fourier.oddB, Fourier.oddC, pair, div_eq_mul_inv]
  ring

theorem perturb_eq (a : TiltRow) (w : ℂ) (s : ℝ) (x : Fin 10 → ℝ) (σ z : ℂ) :
    HalfTilt.expansion (perturb a (rebuild a w s x) σ) z =
      (s : ℂ) * (expansion (evenX x) (fun i ↦ probe (evenBasis a i) z) +
        σ * expansion (oddX x) (fun i ↦ probe (oddBasis a i) z)) := by
  have he (d : Fin 6 → ℂ) : HalfTilt.expansion (perturb a d σ) z =
      (evenLinear a d / 2 + d 1 * fB1 z + d 2 * fB2 z) +
      σ * ((d 3 - ((a.α : ℝ) : ℂ) * d 4) * z + d 4 * fB4 z + d 5 * conj z) := by
    simp [HalfTilt.expansion, perturb, Fin.sum_univ_six, fibreB]
    ring
  rw [he, even_expansion, odd_expansion]
  ring

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel
