import Grothe.LowerAnalytic.HalfTiltSectorPanelGeometry

/-!
# A compact adaptive generator for the small-amplitude panels

The construction is only a way to find the rational prices. Soundness
uses a separate test on the generated tree. In particular neither the
rounded square roots nor the stopping rule need to be trusted.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel

private def root36 (q : ℚ) : ℚ :=
  (Nat.sqrt (q.num.toNat * 2^72 / q.den) : ℚ) / 2^36

private def suggest (B : Slab) (c : Cell) (l h : ℚ) : Quote :=
  let v := max B.δ l
  let m := (v + max v h)/2
  let g := if l ≤ B.δ ∨ 2.6 ≤ B.lo then 0 else
    2/(l^2+h^2+B.S^2*(capQ (c.lo^2)+capQ (c.hi^2)))
  ⟨v,m,g,[]⟩

private def grow (B : Slab) (a : TiltRow) (ratio : ℚ) : ℕ → Cell → Tree
  | 0, c =>
    .leaf (suggest B c (root36 (B.lower a c)) (root36 (B.upper a c) + 1/2^36))
  | n+1, c =>
    let l := root36 (B.lower a c)
    let h := root36 (B.upper a c) + 1/2^36
    let H := lengthQ a c.hi
    let dr := H - lengthQ a c.lo
    let span := root36 (B.hi*H) * CapTab.piHi / c.N
    let dw := (B.hi-B.lo)/2
    if h*ratio ≤ max l B.δ ∨ h < B.δ ∨ (h-l < 3*dw ∧ dr < dw) ∨
        (h < 6*B.δ ∧ 10*dr < 7*B.δ) ∨ dr+span ≤ B.δ*3/5 then
      .leaf (suggest B c l h)
    else
      let radial := decide (span ≤ dr)
      .split radial (grow B a ratio n (c.left radial)) (grow B a ratio n (c.right radial))

private def initial (f : Cell → Tree) : ℕ → Cell → Tree
  | 0, c => f c
  | n+1, c =>
    let radial := decide (3 ≤ n)
    .split radial (initial f n (c.left radial)) (initial f n (c.right radial))

/-- Start with 64 annuli and eight sectors of a half-circle. -/
def Slab.tree (B : Slab) (a : TiltRow) (ratio : ℚ) : Tree :=
  initial (grow B a ratio 14) 9 Cell.root

private def band (l h : ℚ) (n : ℕ) (δ ratio : ℚ) : List (Slab × ℚ) :=
  let step := (h-l)/n
  let S : ℚ := if 2.6 ≤ l then 4.8 else 0.05
  (List.range n).map fun i ↦
    (⟨l+i*step,l+(i+1 : ℚ)*step,S,δ⟩,ratio)

/-- Each split ratio is only used to generate a candidate tree. -/
def slabs : List (Slab × ℚ) :=
  band 0 0.28 14 0.012 0.63 ++
  band 0.28 0.8 13 0.017 0.57 ++
  band 0.8 1 10 0.010 0.63 ++
  band 1 1.34 25 0.008 0.67 ++
  band 1.34 1.55 10 0.010 0.64 ++
  band 1.55 2.6 18 0.022 0.54 ++
  band 2.6 2.8 8 0.009 0.59 ++
  band 2.8 3.2 5 0.029 0.55 ++
  band 3.2 4 5 0.064 0.50 ++
  band 4 10 15 0.142 0.42

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel
