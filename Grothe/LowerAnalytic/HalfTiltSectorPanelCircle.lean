import Grothe.LowerAnalytic.CapTablesMk

/-!
# Shared angular endpoints for adaptive panels

The geometry and Fourier transforms share unit-circle enclosures for
dyadic half-grids of up to 1024 cells. Each enclosure is computed on
first use. Other grids have an exact direct fallback.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel.Circle

private theorem scale (N j m : ℕ) (hm : 0 < m) :
    CapTab.unitBall (N*m) (j*m) = CapTab.unitBall N j := by
  have he (x : ℚ) :
      2*x*(↑(j*m) : ℚ)/(8*(↑(N*m) : ℚ)) = 2*x*j/(8*N) := by
    simp only [Nat.cast_mul, ← mul_assoc]
    exact mul_div_mul_right _ _ (by positivity)
  simp only [CapTab.unitBall, he]

private def grid : Array (Thunk CapTab.CBall) :=
  ((List.range 2048).map fun i ↦ Thunk.mk fun _ ↦ CapTab.unitBall 2048 i).toArray

private theorem grid_eq {i : ℕ} (hi : i < 2048) :
    (grid.getD i (Thunk.pure ⟨0,0,0⟩)).get = CapTab.unitBall 2048 i := by
  exact congrArg Thunk.get (toArray_map_range_getD 2048
    (fun j ↦ Thunk.mk fun _ ↦ CapTab.unitBall 2048 j) (Thunk.pure ⟨0,0,0⟩) hi)

private def viaGrid (N j m : ℕ) : CapTab.CBall :=
  if 0 < m ∧ j*m < 2048 ∧ N*m = 2048 then (grid.getD (j*m) (Thunk.pure ⟨0,0,0⟩)).get
  else CapTab.unitBall N j

def ball (N j : ℕ) : CapTab.CBall := viaGrid N j (2048/N)

theorem ball_eq (N j : ℕ) : ball N j = CapTab.unitBall N j := by
  suffices ∀ m, viaGrid N j m = CapTab.unitBall N j from this _
  intro m
  unfold viaGrid
  split
  · next h =>
      rw [grid_eq h.2.1, ← h.2.2, scale N j m h.1]
  · rfl

def cosInterval (N j k : ℕ) : ℚ × ℚ :=
  if k = 0 then (1/N,1/N) else
    (CapTab.angFrom k (ball N (k*j%N)) (ball N (k*(j+1)%N))).1

theorem cosInterval_eq (N j k : ℕ) :
    cosInterval N j k = (GrotheKernel.angEnc N j k).1 := by
  simp only [cosInterval, ball_eq, GrotheKernel.angEnc, GrotheKernel.angSign,
    Int.natCast_nonneg, ite_true, Int.natAbs_natCast, CapTab.angEnc]
  split <;> rfl

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel.Circle
