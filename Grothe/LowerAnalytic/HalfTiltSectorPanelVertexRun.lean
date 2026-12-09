import Grothe.LowerAnalytic.HalfTiltSectorPanelData
import Grothe.LowerAnalytic.HalfTiltSectorPanelMesh
import Grothe.LowerAnalytic.HalfTiltSectorPanelVertexCheck

/-!
# Generating a vertex tree from compact profile data

Only the mesh exponents and the price template are needed to reconstruct
the pointwise part of the certificate. The independent verification of
the result allows any choice of those parameters.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel.Vertex

private def grow (kr ka : ℕ) (quoteCell : Cell → Quote) : ℕ → Cell → Tree
  | 0, c => .leaf (quoteCell c)
  | n+1, c =>
    match split kr ka c with
    | none => .leaf (quoteCell c)
    | some b => .split b (grow kr ka quoteCell n (c.left b)) (grow kr ka quoteCell n (c.right b))

def Data.tree (v : Data) (a : TiltRow) : Tree :=
  let f := Fixed.prepare a v.w v.s v.template
  let quoteCell := fun c ↦
    let V := ceiling a v.w v.s c
    let (L,g,h) := f c V
    (⟨h,L,g,columns L g h V⟩ : Quote)
  grow v.kr v.ka quoteCell (max v.kr 4 + max v.ka 1) Cell.root

def Data.accept (v : Data) (a : TiltRow) : Bool :=
  decide (0 ≤ v.w) && verify a (v.tree a) v.w v.s v.plane v.cert

theorem Data.sound {a : TiltRow} (ha : a ∈ profiles) (hv : valid a = true)
    {v : Data} (h : v.accept a = true) : v.plane.Bound a v.w v.s := by
  rw [Data.accept, Bool.and_eq_true, decide_eq_true_eq] at h
  exact verify_sound ha hv h.1 h.2

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel.Vertex
