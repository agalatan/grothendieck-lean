import Grothe.LowerAnalytic.HalfTiltAverage

/-!
# Rational coordinates for the corrected cubic

The real coordinates split into two even pairs and two odd triples.
The conjugation in the first block reverses the off-diagonal entry
in the imaginary pair. The odd block gives the coefficient after
subtracting the linear correction.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector

open MeasureTheory Grothe.Lower Real
open scoped ComplexConjugate

noncomputable section

structure Frame where
  ea : ℚ
  eb : ℚ
  ec : ℚ
  oa : ℚ
  ob : ℚ
  oc : ℚ
  od : ℚ
  deriving DecidableEq

def frame (a : TiltRow) : Frame :=
  if a = .six then ⟨1.116126, 0.161203, 1.016537, 0.867183, 0.432342, 0.912577, 0.867183⟩
  else if a = .seven then ⟨1.124569, 0.163823, 1.022621, 0.867183, 0.402223, 0.906560, 0.867183⟩
  else ⟨1.139039, 0.169384, 1.033496, 0.869716, 0.376773, 0.905661, 0.869716⟩

def pair (x : Fin 10 → ℝ) (i j : Fin 10) : ℂ := (x i : ℂ) + (x j : ℂ) * Complex.I

def rebuild (a : TiltRow) (w : ℂ) (s : ℝ) (x : Fin 10 → ℝ) : Fin 6 → ℂ :=
  let m := frame a
  let d := (s : ℂ) * ((m.oc : ℂ) * pair x 5 8)
  ![w, (s : ℂ) * ((m.ea : ℂ) * pair x 0 2 + (m.eb : ℂ) * conj (pair x 1 3)),
    (s : ℂ) * ((m.ec : ℂ) * pair x 1 3),
    (s : ℂ) * ((m.oa : ℂ) * pair x 4 7 + (m.ob : ℂ) * pair x 5 8) + ((a.α : ℝ) : ℂ) * d,
    d, (s : ℂ) * ((m.od : ℂ) * pair x 6 9)]

variable (a : TiltRow) (w : ℂ) (s : ℝ) (x : Fin 10 → ℝ)

theorem rebuild_zero : rebuild a w s x 0 = w := rfl
theorem rebuild_one : rebuild a w s x 1 =
    (s : ℂ) * (((frame a).ea : ℂ) * pair x 0 2 + ((frame a).eb : ℂ) * conj (pair x 1 3)) := rfl
theorem rebuild_two : rebuild a w s x 2 =
    (s : ℂ) * (((frame a).ec : ℂ) * pair x 1 3) := rfl
theorem rebuild_three : rebuild a w s x 3 - ((a.α : ℝ) : ℂ) * rebuild a w s x 4 =
    (s : ℂ) * (((frame a).oa : ℂ) * pair x 4 7 + ((frame a).ob : ℂ) * pair x 5 8) := by
  exact add_sub_cancel_right _ _
theorem rebuild_four : rebuild a w s x 4 =
    (s : ℂ) * (((frame a).oc : ℂ) * pair x 5 8) := rfl
theorem rebuild_five : rebuild a w s x 5 =
    (s : ℂ) * (((frame a).od : ℂ) * pair x 6 9) := rfl

end

end Grothe.LowerAnalytic.HalfTilt.Sector
