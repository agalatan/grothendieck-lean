import Grothe.LowerAnalytic.HalfTiltSliceParams
import Grothe.LowerAnalytic.HalfTiltSlicePlane

/-!
# The real coordinate used by the physical profiles

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory

theorem TiltRow.coord_eq (a : TiltRow) (z : ℂ) :
    a.params.coord z = (Lf a.l a.β z).re := by
  simp only [SliceParam.coord, SliceParam.A, TiltRow.params, Lf, Complex.mul_re,
    Complex.ofReal_re, Complex.ofReal_im, Rat.cast_sub, Rat.cast_mul, Rat.cast_ofNat]
  ring

theorem TiltRow.coord_int (a : TiltRow) : Integrable a.params.coord gaussC := by
  rw [show a.params.coord = fun z ↦ (Lf a.l a.β z).re from funext a.coord_eq]
  exact (integrable_Lf a.l a.β).re

end Grothe.LowerAnalytic.HalfTilt
