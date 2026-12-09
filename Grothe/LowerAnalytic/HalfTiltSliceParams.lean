import Grothe.LowerAnalytic.HalfTiltFamily
import Grothe.LowerAnalytic.HalfTiltOrdinate

/-!
# The scalar parameters of the three comparison rows

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

def TiltRow.params (a : TiltRow) : SliceParam := ⟨a.l - 2*a.β, a.β, a.ρ⟩

namespace SliceParam

theorem good_params {a : TiltRow} (ha : a ∈ profiles) : a.params.Good := by
  simp only [profiles, List.mem_cons, List.not_mem_nil, or_false] at ha
  rcases ha with rfl | rfl | rfl <;> decide +kernel

end SliceParam

end Grothe.LowerAnalytic.HalfTilt
