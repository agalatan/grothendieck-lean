import QuantumXY.Payments

/-! Eleven intervals. The knot centers are witnesses for cubic
nonnegativity. All the arithmetic is checked by the kernel. -/
noncomputable section
namespace QuantumXY.Row

def node (t h a b r l j v : ℝ) : Row :=
  ⟨t, h, A^2/h, 4*c+(a+b*t), boost*tangent r t + 2*loss*charge t, l, j, v⟩

def Strip (p q h k a b r l l' j j' v v' : ℝ) (f : Bool) : Prop :=
  let x := node p h a b r l j v
  let y := node q k a b r l' j' v'
  Checks x y f ∧ (f = false → Tilt x ∧ Tilt y ∧ Ordered x y)

lemma knotNeg100_4100 : Knot (-100/100) (4100/10000) 0 := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num)
  unfold base c γ α L
  have h := sq_nonneg (u-1872954/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma knot0_4100 : Knot (0/100) (4100/10000) 0 := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num)
  unfold base c γ α L
  have h := sq_nonneg (u-2245183/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma knot0_4450 : Knot (0/100) (4450/10000) 0 := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num)
  unfold base c γ α L
  have h := sq_nonneg (u-2211420/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma knot30_4450 : Knot (30/100) (4450/10000) 0 := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num)
  unfold base c γ α L
  have h := sq_nonneg (u-2376200/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma knot30_4420 : Knot (30/100) (4420/10000) 0 := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num)
  unfold base c γ α L
  have h := sq_nonneg (u-2378376/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma knot42_4614 : Knot (42/100) (4614/10000) 0 := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num)
  unfold base c γ α L
  have h := sq_nonneg (u-2443868/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma shift30_6562698_365 : Knot (30/100) (6562698/10000000) (365/100*fixedCost) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num [fixedCost, loss, gradient, intercept, α])
  unfold fixedCost gradient intercept loss base c γ α L
  have h := sq_nonneg (u-2196854/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma shift42_6562698_320 : Knot (42/100) (6562698/10000000) (320/100*fixedCost) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num [fixedCost, loss, gradient, intercept, α])
  unfold fixedCost gradient intercept loss base c γ α L
  have h := sq_nonneg (u-2292922/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma knot51_4777 : Knot (51/100) (4777/10000) 0 := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num)
  unfold base c γ α L
  have h := sq_nonneg (u-2501889/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma shift42_6369028_320 : Knot (42/100) (6369028/10000000) (320/100*fixedCost) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num [fixedCost, loss, gradient, intercept, α])
  unfold fixedCost gradient intercept loss base c γ α L
  have h := sq_nonneg (u-2303101/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma shift51_6369028_295 : Knot (51/100) (6369028/10000000) (295/100*fixedCost) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num [fixedCost, loss, gradient, intercept, α])
  unfold fixedCost gradient intercept loss base c γ α L
  have h := sq_nonneg (u-2382095/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma knot59_4939 : Knot (59/100) (4939/10000) 0 := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num)
  unfold base c γ α L
  have h := sq_nonneg (u-2562184/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma shift51_6276011_295 : Knot (51/100) (6276011/10000000) (295/100*fixedCost) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num [fixedCost, loss, gradient, intercept, α])
  unfold fixedCost gradient intercept loss base c γ α L
  have h := sq_nonneg (u-2386196/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma shift59_6276011_275 : Knot (59/100) (6276011/10000000) (275/100*fixedCost) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num [fixedCost, loss, gradient, intercept, α])
  unfold fixedCost gradient intercept loss base c γ α L
  have h := sq_nonneg (u-2463548/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma knot64_5050 : Knot (64/100) (5050/10000) 0 := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num)
  unfold base c γ α L
  have h := sq_nonneg (u-2605397/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma shift59_6280000_275 : Knot (59/100) (6280000/10000000) (275/100*fixedCost) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num [fixedCost, loss, gradient, intercept, α])
  unfold fixedCost gradient intercept loss base c γ α L
  have h := sq_nonneg (u-2463412/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma shift64_6280000_259 : Knot (64/100) (6280000/10000000) (259/100*fixedCost) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num [fixedCost, loss, gradient, intercept, α])
  unfold fixedCost gradient intercept loss base c γ α L
  have h := sq_nonneg (u-2517303/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma knot69_5169 : Knot (69/100) (5169/10000) 0 := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num)
  unfold base c γ α L
  have h := sq_nonneg (u-2654167/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma shift64_6279840_259 : Knot (64/100) (6279840/10000000) (259/100*fixedCost) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num [fixedCost, loss, gradient, intercept, α])
  unfold fixedCost gradient intercept loss base c γ α L
  have h := sq_nonneg (u-2517307/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma shift69_6330765_243 : Knot (69/100) (6330765/10000000) (243/100*fixedCost) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num [fixedCost, loss, gradient, intercept, α])
  unfold fixedCost gradient intercept loss base c γ α L
  have h := sq_nonneg (u-2575121/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma knot75_5327 : Knot (75/100) (5327/10000) 0 := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num)
  unfold base c γ α L
  have h := sq_nonneg (u-2722311/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma shift69_6329566_243 : Knot (69/100) (6329566/10000000) (243/100*fixedCost) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num [fixedCost, loss, gradient, intercept, α])
  unfold fixedCost gradient intercept loss base c γ α L
  have h := sq_nonneg (u-2575142/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma shift75_6469450_230 : Knot (75/100) (6469450/10000000) (230/100*fixedCost) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num [fixedCost, loss, gradient, intercept, α])
  unfold fixedCost gradient intercept loss base c γ α L
  have h := sq_nonneg (u-2652031/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma knot85_5635 : Knot (85/100) (5635/10000) 0 := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num)
  unfold base c γ α L
  have h := sq_nonneg (u-2872910/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma shift75_6436775_227 : Knot (75/100) (6436775/10000000) (227/100*fixedCost) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num [fixedCost, loss, gradient, intercept, α])
  unfold fixedCost gradient intercept loss base c γ α L
  have h := sq_nonneg (u-2652951/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma shift85_6979625_201 : Knot (85/100) (6979625/10000000) (201/100*fixedCost) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num [fixedCost, loss, gradient, intercept, α])
  unfold fixedCost gradient intercept loss base c γ α L
  have h := sq_nonneg (u-2832437/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma knot98_6321 : Knot (98/100) (6321/10000) 0 := by
  apply knot_top <;> norm_num [A, fixedCost, loss, gradient, intercept, α]

lemma shift98_7685330_178 : Knot (98/100) (7685330/10000000) (178/100*fixedCost) := by
  apply knot_top <;> norm_num [A, fixedCost, loss, gradient, intercept, α]

lemma knot100_6321 : Knot (100/100) (6321/10000) 0 := by
  apply knot_top <;> norm_num [A, fixedCost, loss, gradient, intercept, α]

lemma shift98_7685330_170 : Knot (98/100) (7685330/10000000) (170/100*fixedCost) := by
  apply knot_top <;> norm_num [A, fixedCost, loss, gradient, intercept, α]

lemma shift100_7793900_165 : Knot (100/100) (7793900/10000000) (165/100*fixedCost) := by
  apply knot_top <;> norm_num [A, fixedCost, loss, gradient, intercept, α]

set_option maxHeartbeats 3200000 in
lemma strip0 : Strip (-100/100) (0/100) (4100/10000) (4100/10000)
    (19000/100000) (19000/100000) (-3/5) (180/100) (380/100) (240/100) (400/100)
    (6280000/10000000) (8180000/10000000) true := by
  norm_num [Strip, Checks, Test, node, a₂, a₁, a₀, Budgets, Anti, rate, cost,
    slope, u, n, beta, tangent, charge, fixedCost, pivot, levy, gradient, intercept,
    α, c, A, J, loss, boost]

set_option maxHeartbeats 3200000 in
lemma strip1 : Strip (0/100) (30/100) (4450/10000) (4450/10000)
    (18005/100000) (-37596/100000) (0/5) (260/100) (260/100) (295/100) (295/100)
    (6952620/10000000) (6952620/10000000) true := by
  norm_num [Strip, Checks, Test, node, a₂, a₁, a₀, Budgets, Anti, rate, cost,
    slope, u, n, beta, tangent, charge, fixedCost, pivot, levy, gradient, intercept,
    α, c, A, J, loss, boost]

set_option maxHeartbeats 3200000 in
lemma strip2 : Strip (30/100) (42/100) (4420/10000) (4614/10000)
    (16154/100000) (-31731/100000) (3/5) (365/100) (320/100) (388/100) (341/100)
    (6562698/10000000) (6562698/10000000) false := by
  refine ⟨?_, fun _ => ⟨⟨?_, ?_, shift30_6562698_365, ?_, ?_, ?_⟩,
    ⟨?_, ?_, shift42_6562698_320, ?_, ?_, ?_⟩, ?_⟩⟩
  all_goals norm_num [Checks, Test, node, a₂, a₁, a₀, Budgets, Anti, rate, cost,
    slope, u, n, beta, tangent, charge, fixedCost, pivot, levy, gradient, intercept,
    α, c, A, J, loss, boost, Ordered, square, roof, factor]

set_option maxHeartbeats 3200000 in
lemma strip3 : Strip (42/100) (51/100) (4614/10000) (4777/10000)
    (11943/100000) (-21672/100000) (3/5) (320/100) (295/100) (341/100) (311/100)
    (6369028/10000000) (6369028/10000000) false := by
  refine ⟨?_, fun _ => ⟨⟨?_, ?_, shift42_6369028_320, ?_, ?_, ?_⟩,
    ⟨?_, ?_, shift51_6369028_295, ?_, ?_, ?_⟩, ?_⟩⟩
  all_goals norm_num [Checks, Test, node, a₂, a₁, a₀, Budgets, Anti, rate, cost,
    slope, u, n, beta, tangent, charge, fixedCost, pivot, levy, gradient, intercept,
    α, c, A, J, loss, boost, Ordered, square, roof, factor]

set_option maxHeartbeats 3200000 in
lemma strip4 : Strip (51/100) (59/100) (4777/10000) (4939/10000)
    (6669/100000) (-11371/100000) (3/5) (295/100) (275/100) (311/100) (288/100)
    (6276011/10000000) (6276011/10000000) false := by
  refine ⟨?_, fun _ => ⟨⟨?_, ?_, shift51_6276011_295, ?_, ?_, ?_⟩,
    ⟨?_, ?_, shift59_6276011_275, ?_, ?_, ?_⟩, ?_⟩⟩
  all_goals norm_num [Checks, Test, node, a₂, a₁, a₀, Budgets, Anti, rate, cost,
    slope, u, n, beta, tangent, charge, fixedCost, pivot, levy, gradient, intercept,
    α, c, A, J, loss, boost, Ordered, square, roof, factor]

set_option maxHeartbeats 3200000 in
lemma strip5 : Strip (59/100) (64/100) (4939/10000) (5050/10000)
    (0/100000) (0/100000) (3/5) (275/100) (259/100) (288/100) (276/100)
    (6280000/10000000) (6280000/10000000) false := by
  refine ⟨?_, fun _ => ⟨⟨?_, ?_, shift59_6280000_275, ?_, ?_, ?_⟩,
    ⟨?_, ?_, shift64_6280000_259, ?_, ?_, ?_⟩, ?_⟩⟩
  all_goals norm_num [Checks, Test, node, a₂, a₁, a₀, Budgets, Anti, rate, cost,
    slope, u, n, beta, tangent, charge, fixedCost, pivot, levy, gradient, intercept,
    α, c, A, J, loss, boost, Ordered, square, roof, factor]

set_option maxHeartbeats 3200000 in
lemma strip6 : Strip (64/100) (69/100) (5050/10000) (5169/10000)
    (-6520/100000) (10185/100000) (3/5) (259/100) (243/100) (276/100) (265/100)
    (6279840/10000000) (6330765/10000000) false := by
  refine ⟨?_, fun _ => ⟨⟨?_, ?_, shift64_6279840_259, ?_, ?_, ?_⟩,
    ⟨?_, ?_, shift69_6330765_243, ?_, ?_, ?_⟩, ?_⟩⟩
  all_goals norm_num [Checks, Test, node, a₂, a₁, a₀, Budgets, Anti, rate, cost,
    slope, u, n, beta, tangent, charge, fixedCost, pivot, levy, gradient, intercept,
    α, c, A, J, loss, boost, Ordered, square, roof, factor]

set_option maxHeartbeats 3200000 in
lemma strip7 : Strip (69/100) (75/100) (5169/10000) (5327/10000)
    (-15591/100000) (23314/100000) (3/5) (243/100) (230/100) (265/100) (255/100)
    (6329566/10000000) (6469450/10000000) false := by
  refine ⟨?_, fun _ => ⟨⟨?_, ?_, shift69_6329566_243, ?_, ?_, ?_⟩,
    ⟨?_, ?_, shift75_6469450_230, ?_, ?_, ?_⟩, ?_⟩⟩
  all_goals norm_num [Checks, Test, node, a₂, a₁, a₀, Budgets, Anti, rate, cost,
    slope, u, n, beta, tangent, charge, fixedCost, pivot, levy, gradient, intercept,
    α, c, A, J, loss, boost, Ordered, square, roof, factor]

set_option maxHeartbeats 3200000 in
lemma strip8 : Strip (75/100) (85/100) (5327/10000) (5635/10000)
    (-39146/100000) (54285/100000) (3/5) (227/100) (201/100) (255/100) (245/100)
    (6436775/10000000) (6979625/10000000) false := by
  refine ⟨?_, fun _ => ⟨⟨?_, ?_, shift75_6436775_227, ?_, ?_, ?_⟩,
    ⟨?_, ?_, shift85_6979625_201, ?_, ?_, ?_⟩, ?_⟩⟩
  all_goals norm_num [Checks, Test, node, a₂, a₁, a₀, Budgets, Anti, rate, cost,
    slope, u, n, beta, tangent, charge, fixedCost, pivot, levy, gradient, intercept,
    α, c, A, J, loss, boost, Ordered, square, roof, factor]

set_option maxHeartbeats 3200000 in
lemma strip9 : Strip (85/100) (98/100) (5635/10000) (6321/10000)
    (-39146/100000) (54285/100000) (3/5) (201/100) (178/100) (245/100) (240/100)
    (6979625/10000000) (7685330/10000000) false := by
  refine ⟨?_, fun _ => ⟨⟨?_, ?_, shift85_6979625_201, ?_, ?_, ?_⟩,
    ⟨?_, ?_, shift98_7685330_178, ?_, ?_, ?_⟩, ?_⟩⟩
  all_goals norm_num [Checks, Test, node, a₂, a₁, a₀, Budgets, Anti, rate, cost,
    slope, u, n, beta, tangent, charge, fixedCost, pivot, levy, gradient, intercept,
    α, c, A, J, loss, boost, Ordered, square, roof, factor]

set_option maxHeartbeats 3200000 in
lemma strip10 : Strip (98/100) (100/100) (6321/10000) (6321/10000)
    (-39146/100000) (54285/100000) (3/5) (170/100) (165/100) (240/100) (240/100)
    (7685330/10000000) (7793900/10000000) false := by
  refine ⟨?_, fun _ => ⟨⟨?_, ?_, shift98_7685330_170, ?_, ?_, ?_⟩,
    ⟨?_, ?_, shift100_7793900_165, ?_, ?_, ?_⟩, ?_⟩⟩
  all_goals norm_num [Checks, Test, node, a₂, a₁, a₀, Budgets, Anti, rate, cost,
    slope, u, n, beta, tangent, charge, fixedCost, pivot, levy, gradient, intercept,
    α, c, A, J, loss, boost, Ordered, square, roof, factor]

end QuantumXY.Row
