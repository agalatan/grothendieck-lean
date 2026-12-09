import Grothe.LowerAnalytic.HalfTiltSectorPanelGeometry

/-!
# Deterministic candidate prices at a vertex

The template is evaluated at the midpoint of the cell, with forty
fractional bits for intermediate arithmetic and thirty for the output.
The angular midpoint is a cached endpoint on the next finer grid. Only
the cosine is needed because the probe uses the first two even axes.
An independent check on the whole cell validates the proposed price.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel.Vertex

structure Template where
  alpha : ℚ
  beta : ℚ
  discount : ℚ
  adapt : ℚ
  shift : ℚ
  x : ℚ
  deriving DecidableEq, Repr

namespace Fixed

private def unit : ℤ := 2^40
private def dy (r : ℚ) : ℤ := (r.num*unit + (r.den : ℤ)/2) / (r.den : ℤ)
private def out (z : ℤ) : ℚ := (((z+512)/1024 : ℤ) : ℚ) / 2^30
private def prod (a b : ℤ) : ℤ := (a*b + unit/2) / unit
private def ratio (a b : ℤ) : ℤ := (a*unit + b/2) / b
private def root (a : ℤ) : ℤ := (Nat.sqrt (a*unit).toNat : ℤ)
private def sq (a : ℤ) : ℤ := prod a a

/-- Precompute the direction-dependent factors once per vertex. -/
def prepare (a : TiltRow) (w s : ℚ) (p : Template) : Cell → ℚ → ℚ × ℚ × ℚ :=
  let m := frame a
  let W := dy w
  let S := dy s
  let x := dy p.x
  let y := root (unit-sq x)
  let t₁ := prod S (prod x (dy m.ea) + prod y (dy m.eb))
  let t₂ := prod S (prod y (dy m.ec))
  let t₃ := prod t₂ (dy a.ρ) / 2
  let t₄ := prod t₂ (root (unit/2))
  let alpha := dy p.alpha
  let beta := dy p.beta
  let discount := dy p.discount
  let adapt := dy p.adapt
  let shift := dy p.shift
  fun c V ↦
    let r := (c.lo+c.hi)/2
    let t := r^2
    let l := dy (lengthQ a r)
    let v := dy (c.right false).cosLo
    let co := unit-v
    let co₂ := 2*sq co-unit
    let U := sq (W-l) + 2*prod (prod W l) v
    let H := prod (sq S) (dy (capQ t))
    -- At z = −r exp(iθ), the probe has form b₀ + b₁ exp(2iθ).
    let b₀ := prod t₁ (dy t-unit/2)+t₃
    let b₁ := prod t₄ (dy t)
    let lc := prod l co
    let proj := prod b₀ (W-lc) + prod b₁ (prod W co₂-lc)
    let normY := sq b₀ + sq b₁ + 2*prod (prod b₀ b₁) co₂
    let g₀ := ratio beta (U+prod discount H)
    let bound := root (dy V)
    let g := if 0 < bound then min g₀ (ratio (dy 0.89) bound) else g₀
    let base := root (U+prod alpha H)
    let target := prod (root (U+2*proj+normY)) (unit-prod g proj)
    let L := base + prod adapt (target-base)
    (out L, out g, out (prod shift proj))

end Fixed

/-- Supply a previously computed upper bound for the squared projection. -/
def suggestWith (a : TiltRow) (w s : ℚ) (p : Template) (c : Cell) (V : ℚ) : ℚ × ℚ × ℚ :=
  Fixed.prepare a w s p c V

/-- The output is the positive scale, the reciprocal slope and the tangent node. -/
def suggest (a : TiltRow) (w s : ℚ) (p : Template) (c : Cell) : ℚ × ℚ × ℚ :=
  let B : Slab := ⟨w,w,s,0⟩
  suggestWith a w s p c (B.upper a c * s^2 * capQ (c.hi^2))

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel.Vertex
