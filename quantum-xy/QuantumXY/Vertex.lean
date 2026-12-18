import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-! Shared scalar definitions: the Gaussian rounding constant, the vertex
residual and the local data of one endpoint of an edge. -/
noncomputable section
namespace QuantumXY

def α : ℝ := 9349 / 10000

def residual (y s b : ℝ) : ℝ := ((y-s)^2 + b - s^2)/(1+y)

/-- The last bound is the squared triangle inequality. The penultimate bound
uses the existence of exact optimal vectors, even when t is approximate. -/
structure EndPoint (y q t e : ℝ) : Prop where
  y0 : 0 ≤ y
  y1 : y ≤ 1
  q0 : 0 ≤ q
  e0 : 0 ≤ e
  e2 : e ≤ 2
  cap : q-y ≤ 1-q
  triangle : y^2+q^2-2*y*q*t ≤ (1-q+e)^2

end QuantumXY
