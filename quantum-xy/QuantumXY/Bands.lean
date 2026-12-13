import QuantumXY.Polynomials

/-! The nine intervals of the refined edge certificate. Each test is a closed
rational inequality in Lean. No numerical results are imported from Python. -/
noncomputable section
namespace QuantumXY.Row

def node (t h a b r : ℝ) : Row :=
  ⟨t, h, A^2/h, 4*c+(a+b*t), boost*tangent r t + 2*loss*charge t⟩

def Strip (p q h k a b r : ℝ) (f : Bool) : Prop :=
  Checks (node p h a b r) (node q k a b r) f

set_option maxHeartbeats 2000000 in
lemma strip0 : Strip (-1) 0 (49/100) (49/100)
    (19/100) (19/100) (-62/100) true := by
  norm_num [Strip, Checks, Test, node, a₂, a₁, a₀, second, threshold, q₀, q₁, n, u,
    width, beta, tangent, charge, fixedCost, gradient, intercept, α, c, A, cut, J, loss, boost]

set_option maxHeartbeats 2000000 in
lemma strip1 : Strip 0 (45/100) (49/100) (49/100)
    (13/100) (-24/100) (62/100) false := by
  norm_num [Strip, Checks, Test, node, a₂, a₁, a₀, second, threshold, q₀, q₁, n, u,
    width, beta, tangent, charge, fixedCost, gradient, intercept, α, c, A, cut, J, loss, boost]

set_option maxHeartbeats 2000000 in
lemma strip2 : Strip (45/100) (58/100) (49/100) (49/100)
    (9088/100000) (-159/1000) (62/100) false := by
  norm_num [Strip, Checks, Test, node, a₂, a₁, a₀, second, threshold, q₀, q₁, n, u,
    width, beta, tangent, charge, fixedCost, gradient, intercept, α, c, A, cut, J, loss, boost]

set_option maxHeartbeats 2000000 in
lemma strip3 : Strip (58/100) (64/100) (49/100) (503/1000)
    0 0 (62/100) false := by
  norm_num [Strip, Checks, Test, node, a₂, a₁, a₀, second, threshold, q₀, q₁, n, u,
    width, beta, tangent, charge, fixedCost, gradient, intercept, α, c, A, cut, J, loss, boost]

set_option maxHeartbeats 2000000 in
lemma strip4 : Strip (64/100) (70/100) (503/1000) (5175/10000)
    (-6666/100000) (104/1000) (62/100) false := by
  norm_num [Strip, Checks, Test, node, a₂, a₁, a₀, second, threshold, q₀, q₁, n, u,
    width, beta, tangent, charge, fixedCost, gradient, intercept, α, c, A, cut, J, loss, boost]

set_option maxHeartbeats 2000000 in
lemma strip5 : Strip (70/100) (78/100) (5175/10000) (539/1000)
    (-1281/10000) (194/1000) (62/100) false := by
  norm_num [Strip, Checks, Test, node, a₂, a₁, a₀, second, threshold, q₀, q₁, n, u,
    width, beta, tangent, charge, fixedCost, gradient, intercept, α, c, A, cut, J, loss, boost]

set_option maxHeartbeats 2000000 in
lemma strip6 : Strip (78/100) (86/100) (539/1000) (565/1000)
    (-3997/10000) (554/1000) (62/100) false := by
  norm_num [Strip, Checks, Test, node, a₂, a₁, a₀, second, threshold, q₀, q₁, n, u,
    width, beta, tangent, charge, fixedCost, gradient, intercept, α, c, A, cut, J, loss, boost]

set_option maxHeartbeats 2000000 in
lemma strip7 : Strip (86/100) (98/100) (565/1000) A
    (-3997/10000) (554/1000) (62/100) false := by
  norm_num [Strip, Checks, Test, node, a₂, a₁, a₀, second, threshold, q₀, q₁, n, u,
    width, beta, tangent, charge, fixedCost, gradient, intercept, α, c, A, cut, J, loss, boost]

set_option maxHeartbeats 2000000 in
lemma strip8 : Strip (98/100) 1 A A
    (-3997/10000) (554/1000) (62/100) false := by
  norm_num [Strip, Checks, Test, node, a₂, a₁, a₀, second, threshold, q₀, q₁, n, u,
    width, beta, tangent, charge, fixedCost, gradient, intercept, α, c, A, cut, J, loss, boost]

end QuantumXY.Row
