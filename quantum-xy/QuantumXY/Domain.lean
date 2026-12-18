import QuantumXY.IntegerCheck

namespace QuantumXY.Refined.Cert
noncomputable section

/-- All constraints used by the local check, ordered so that r ≤ q. -/
structure Point where
  t : ℝ
  y : ℝ
  v : ℝ
  q : ℝ
  r : ℝ
  y0 : 0 ≤ y
  y1 : y ≤ 1
  v0 : 0 ≤ v
  v1 : v ≤ 1
  q0 : 0 ≤ q
  r0 : 0 ≤ r
  order : r ≤ q
  minor : q*r ≤ y*v
  side : 2*q ≤ 1+y
  side' : 2*r ≤ 1+v
  tri : 2*q*(1-y*t) ≤ 1-y^2 + 4/100000
  tri' : 2*r*(1-v*t) ≤ 1-v^2 + 4/100000

structure Inside (b : Box) (p : Point) : Prop where
  tl : val b.tl ≤ 1+p.t
  th : 1+p.t ≤ val b.th
  yl : val b.yl ≤ p.y
  yh : p.y ≤ val b.yh
  vl : val b.vl ≤ p.v
  vh : p.v ≤ val b.vh
  ql : val b.ql ≤ p.q
  qh : p.q ≤ val b.qh
  rl : val b.rl ≤ p.r
  rh : p.r ≤ val b.rh

def Cleared (t y v q r : ℝ) : Prop :=
  ∃ f g : ℝ, 0 ≤ f ∧ 0 ≤ g ∧
    deficit y v q r (W q r t (score t q r y v)) (S (score t q r y v)) f g = 0

def Valid (b : Box) : Prop := ∀ p : Point, Inside b p → Cleared p.t p.y p.v p.q p.r

end
end QuantumXY.Refined.Cert
