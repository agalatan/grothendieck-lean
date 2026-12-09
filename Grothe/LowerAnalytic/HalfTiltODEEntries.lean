import Grothe.LowerAnalytic.HalfTiltODEFit
import Grothe.LowerAnalytic.HalfTiltSectorNet

/-!
# The reference polynomial as a list of rectangle entries

The list includes the quadratic allowance left after charging the
reference loss. The two real even coordinates share the same fitted
linear-response polynomial.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Sector.Radial SectorSOS

namespace SectorSOS.Entry

theorem value_append (ts us : List Entry) (x : Fin 10 → ℝ) (w s : ℝ) :
    value (ts ++ us) x w s = value ts x w s + value us x w s := by
  simp only [value, List.map_append, List.sum_append]

theorem value_cons (t : Entry) (ts : List Entry) (x : Fin 10 → ℝ) (w s : ℝ) :
    value (t :: ts) x w s = t.lower x * w^t.shift * s^t.amp + value ts x w s := by
  simp only [value, List.map_cons, List.sum_cons]

def ofCoeffs (u : Word) (c : ℚ) (amp : ℕ) : ℕ → Coeff → List Entry
  | _, [] => []
  | k, a :: p => ⟨u,c*a,0,k,amp⟩ :: ofCoeffs u c amp (k+1) p

theorem value_ofCoeffs (u : Word) (c : ℚ) (amp k : ℕ) (p : Coeff)
    (x : Fin 10 → ℝ) (w s : ℝ) :
    value (ofCoeffs u c amp k p) x w s = c * Word.eval u x * w^k * s^amp * val p w := by
  induction p generalizing k with
  | nil => simp [ofCoeffs, value]
  | cons a p ih =>
    rw [ofCoeffs, value_cons, ih, val_cons, pow_succ]
    simp only [lower, Rat.cast_mul, Rat.cast_zero, zero_mul, sub_zero]
    ring

end SectorSOS.Entry

namespace Sector.Radial

def referenceEntries (ea eb ec : ℚ) (f : Fit) : List Entry :=
  Entry.ofCoeffs [] 1 0 0 f.P ++
  Entry.ofCoeffs [0] ea 1 0 f.Q ++
  Entry.ofCoeffs [1] eb 1 0 f.Q ++
  Entry.ofCoeffs [1] ec 1 0 f.R ++
  [⟨[],999/1000,0,0,2⟩]

theorem value_referenceEntries (ea eb ec : ℚ) (f : Fit) (x : Fin 10 → ℝ) (w s : ℝ) :
    Entry.value (referenceEntries ea eb ec f) x w s =
      val f.P w + (s*(ea*x 0 + eb*x 1))*val f.Q w + (s*ec*x 1)*val f.R w + 0.999*s^2 := by
  simp only [referenceEntries, Entry.value_append, Entry.value_ofCoeffs, Entry.value_cons,
    Entry.lower, Word.eval_nil, Word.eval_cons, Rat.cast_zero, Rat.cast_div, Rat.cast_ofNat,
    Rat.cast_one, pow_zero, pow_one]
  rw [show Entry.value [] x w s = 0 by simp [Entry.value]]
  norm_num
  ring

end Sector.Radial

end Grothe.LowerAnalytic.HalfTilt
