import Grothe.LowerAnalytic.HalfTiltSectorPanelConvex
import Grothe.LowerAnalytic.HalfTiltSectorPanelVertex
import Grothe.LowerAnalytic.HalfTiltSectorPanelSuggest

/-!
# Compact rational witnesses for the vertex checker

The dyadic plane has 36 fractional bits and the two Schur witnesses
have 28. Reflection forces half the tensor entries to vanish. For the
odd block we also only need the strict upper triangle. The checker
remains sound for arbitrary data, including truncated or empty lists.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel.Vertex

structure Data where
  w : ℚ
  s : ℚ
  kr : ℕ
  ka : ℕ
  tid : ℕ
  p : ℤ
  q : ℤ
  r : ℤ
  ηe : ℤ
  he : List ℤ
  ηo : ℤ
  ho : List ℤ
  deriving Repr

private def templates : Array Template := #[
  ⟨0.2,0.8,0.7,0,0,0.7⟩,
  ⟨0.24,0.91,0.85,0,0,0.7⟩,
  ⟨0.222,0.79,0.71,0.26,0.4,0.3⟩,
  ⟨0.232,0.798,0.734,0.366,0.461,0.455⟩,
  ⟨0.232,0.719,0.645,0.555,0.656,0.592⟩,
  ⟨0.192,0.623,0.436,0.753,0.745,0.713⟩,
  ⟨0.211,0.698,0.524,0.555,0.684,0.626⟩,
  ⟨0.21,0.695,0.591,0.476,0.592,0.529⟩,
  ⟨0.28,0.62,0.83,0.32,0.65,0.45⟩,
  ⟨0.19,0.7,0.5,0.65,0.7,0.7⟩,
  ⟨0.17,0.53,0.42,0.71,0.74,0.72⟩,
  ⟨0.17,0.4,0.45,0.5,0.5,0.65⟩,
  ⟨0.2,0.25,0.5,0.25,0.55,0.69⟩,
  ⟨0.18,0.15,0.6,0,0,0.7⟩,
  ⟨0.2,0.05,0.6,0,0,0.7⟩,
  ⟨0.14,0.7,0.42,0,0,0.7⟩,
  ⟨0.21,0.96,0.86,0.14,0.3,0.2⟩,
  ⟨0.23,1.14,1.12,0.18,0.24,0.21⟩,
  ⟨0.23,0.88,0.59,0.46,0.54,0.6⟩,
  ⟨0.27,0.95,0.67,0.55,0.22,0.69⟩,
  ⟨0.2,1,1,0.1,0.2,0.4⟩]

def Data.template (v : Data) : Template :=
  templates.getD v.tid ⟨0.2,0.8,0.7,0,0,0.7⟩

def Data.plane (v : Data) : Plane := ⟨(v.p : ℚ)/2^36,(v.q : ℚ)/2^36,(v.r : ℚ)/2^36⟩

private def indexTable (n : ℕ) (upper : Bool) : Array ℕ :=
  let half := n/2
  let step := fun (acc : ℕ × Array ℕ) (t : ℕ) ↦
    let k := t / (n*n)
    let i := t / n % n
    let j := t % n
    if (k/2 + i/half + j/half) % 2 = 0 ∧ (upper = false ∨ i < j) then
      (acc.1+1,acc.2.push acc.1)
    else (acc.1,acc.2.push (4*n*n))
  ((List.range (4*n*n)).foldl step (0,#[])).2

private def evenIndices := indexTable 4 false
private def oddIndices := indexTable 6 true

private def unpack {n : ℕ} (ix : Array ℕ) (entries : Array ℚ) : Skew.Tensor n ℚ :=
  fun k i j ↦ entries.getD (ix.getD ((k.val*n+i.val)*n+j.val) (4*n*n)) 0

def Data.cert (v : Data) : Proof :=
  ⟨⟨unpack evenIndices ((v.he.map fun t ↦ (t : ℚ)/2^28).toArray), some ((v.ηe : ℚ)/2^28)⟩,
    ⟨unpack oddIndices ((v.ho.map fun t ↦ (t : ℚ)/2^28).toArray), some ((v.ηo : ℚ)/2^28)⟩⟩

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel.Vertex
