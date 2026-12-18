import QuantumXY.Payments

/-! Eleven intervals. The knot centers are witnesses for cubic
nonnegativity. All the arithmetic is checked by the kernel. -/
noncomputable section
namespace QuantumXY.Row

def node (t h a b r l j v : ℝ) : Row :=
  ⟨t, h, A^2/h, 4*c+(a+b*t), boost*tangent r t + 2*loss*charge t,
    smallBoost*tangent r t + 2*smallLoss*smallCharge t, l, j, v⟩

def Strip (p q h k a b r l l' j j' v v' : ℝ) (f : Bool) : Prop :=
  let x := node p h a b r l j v
  let y := node q k a b r l' j' v'
  Checks x y f ∧ (f = false → Tilt x ∧ Tilt y ∧ Ordered x y)

lemma knotNeg100_4100 : Knot (-100/100) (4100/10000) 0 := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num)
  unfold base c γ α L
  have h := sq_nonneg (u-1853960/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma knot0_4100 : Knot (0/100) (4100/10000) 0 := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num)
  unfold base c γ α L
  have h := sq_nonneg (u-2227138/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma knot0_4450 : Knot (0/100) (4450/10000) 0 := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num)
  unfold base c γ α L
  have h := sq_nonneg (u-2193420/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma knot30_4450 : Knot (30/100) (4450/10000) 0 := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num)
  unfold base c γ α L
  have h := sq_nonneg (u-2358431/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma knot39_4592 : Knot (39/100) (4592/10000) 0 := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num)
  unfold base c γ α L
  have h := sq_nonneg (u-2406876/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma shift30_6612605_354 : Knot (30/100) (6612605/10000000) (354/100*fixedCost) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num [fixedCost, smallLoss, smallGradient, smallIntercept, α])
  unfold fixedCost smallGradient smallIntercept smallLoss base c γ α L
  have h := sq_nonneg (u-2179887/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma shift39_6612605_320 : Knot (39/100) (6612605/10000000) (320/100*fixedCost) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num [fixedCost, smallLoss, smallGradient, smallIntercept, α])
  unfold fixedCost smallGradient smallIntercept smallLoss base c γ α L
  have h := sq_nonneg (u-2251600/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma knot46_4713 : Knot (46/100) (4713/10000) 0 := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num)
  unfold base c γ α L
  have h := sq_nonneg (u-2449369/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma shift39_6430596_320 : Knot (39/100) (6430596/10000000) (320/100*fixedCost) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num [fixedCost, smallLoss, smallGradient, smallIntercept, α])
  unfold fixedCost smallGradient smallIntercept smallLoss base c γ α L
  have h := sq_nonneg (u-2261630/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma shift46_6430596_306 : Knot (46/100) (6430596/10000000) (306/100*fixedCost) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num [fixedCost, smallLoss, smallGradient, smallIntercept, α])
  unfold fixedCost smallGradient smallIntercept smallLoss base c γ α L
  have h := sq_nonneg (u-2320438/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma knot51_4806 : Knot (51/100) (4806/10000) 0 := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num)
  unfold base c γ α L
  have h := sq_nonneg (u-2482921/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma shift46_6332418_306 : Knot (46/100) (6332418/10000000) (306/100*fixedCost) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num [fixedCost, smallLoss, smallGradient, smallIntercept, α])
  unfold fixedCost smallGradient smallIntercept smallLoss base c γ α L
  have h := sq_nonneg (u-2325272/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma shift51_6332418_295 : Knot (51/100) (6332418/10000000) (295/100*fixedCost) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num [fixedCost, smallLoss, smallGradient, smallIntercept, α])
  unfold fixedCost smallGradient smallIntercept smallLoss base c γ α L
  have h := sq_nonneg (u-2370057/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma knot56_4904 : Knot (56/100) (4904/10000) 0 := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num)
  unfold base c γ α L
  have h := sq_nonneg (u-2519766/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma shift51_6266296_295 : Knot (51/100) (6266296/10000000) (295/100*fixedCost) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num [fixedCost, smallLoss, smallGradient, smallIntercept, α])
  unfold fixedCost smallGradient smallIntercept smallLoss base c γ α L
  have h := sq_nonneg (u-2372975/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma shift56_6266296_284 : Knot (56/100) (6266296/10000000) (284/100*fixedCost) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num [fixedCost, smallLoss, smallGradient, smallIntercept, α])
  unfold fixedCost smallGradient smallIntercept smallLoss base c γ α L
  have h := sq_nonneg (u-2420397/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma knot64_5076 : Knot (64/100) (5076/10000) 0 := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num)
  unfold base c γ α L
  have h := sq_nonneg (u-2587209/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma shift56_6227392_286 : Knot (56/100) (6227392/10000000) (286/100*fixedCost) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num [fixedCost, smallLoss, smallGradient, smallIntercept, α])
  unfold fixedCost smallGradient smallIntercept smallLoss base c γ α L
  have h := sq_nonneg (u-2421592/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma shift64_6227392_269 : Knot (64/100) (6227392/10000000) (269/100*fixedCost) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num [fixedCost, smallLoss, smallGradient, smallIntercept, α])
  unfold fixedCost smallGradient smallIntercept smallLoss base c γ α L
  have h := sq_nonneg (u-2504288/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma knot69_5195 : Knot (69/100) (5195/10000) 0 := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num)
  unfold base c γ α L
  have h := sq_nonneg (u-2636265/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma shift64_6235340_269 : Knot (64/100) (6235340/10000000) (269/100*fixedCost) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num [fixedCost, smallLoss, smallGradient, smallIntercept, α])
  unfold fixedCost smallGradient smallIntercept smallLoss base c γ α L
  have h := sq_nonneg (u-2504081/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma shift69_6294140_255 : Knot (69/100) (6294140/10000000) (255/100*fixedCost) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num [fixedCost, smallLoss, smallGradient, smallIntercept, α])
  unfold fixedCost smallGradient smallIntercept smallLoss base c γ α L
  have h := sq_nonneg (u-2561135/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma knot76_5379 : Knot (76/100) (5379/10000) 0 := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num)
  unfold base c γ α L
  have h := sq_nonneg (u-2717504/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma shift69_6295034_255 : Knot (69/100) (6295034/10000000) (255/100*fixedCost) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num [fixedCost, smallLoss, smallGradient, smallIntercept, α])
  unfold fixedCost smallGradient smallIntercept smallLoss base c γ α L
  have h := sq_nonneg (u-2561120/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma shift76_6437036_238 : Knot (76/100) (6437036/10000000) (238/100*fixedCost) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num [fixedCost, smallLoss, smallGradient, smallIntercept, α])
  unfold fixedCost smallGradient smallIntercept smallLoss base c γ α L
  have h := sq_nonneg (u-2652493/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma knot98_6337 : Knot (98/100) (6337/10000) 0 := by
  apply knot_top <;> norm_num [A, fixedCost, smallLoss, smallGradient, smallIntercept, α]

lemma shift76_6449584_238 : Knot (76/100) (6449584/10000000) (238/100*fixedCost) := by
  intro u hu hu'
  apply cap_of_cubic hu hu' (by norm_num) (by norm_num)
    (by norm_num [fixedCost, smallLoss, smallGradient, smallIntercept, α])
  unfold fixedCost smallGradient smallIntercept smallLoss base c γ α L
  have h := sq_nonneg (u-2652496/10000000)
  linarith only [hu, hu', h, mul_nonneg h (sub_nonneg.mpr hu')]

lemma shift98_7634482_179 : Knot (98/100) (7634482/10000000) (179/100*fixedCost) := by
  apply knot_top <;> norm_num [A, fixedCost, smallLoss, smallGradient, smallIntercept, α]

lemma knot100_6337 : Knot (100/100) (6337/10000) 0 := by
  apply knot_top <;> norm_num [A, fixedCost, smallLoss, smallGradient, smallIntercept, α]

lemma shift100_7742200_175 : Knot (100/100) (7742200/10000000) (175/100*fixedCost) := by
  apply knot_top <;> norm_num [A, fixedCost, smallLoss, smallGradient, smallIntercept, α]

set_option maxHeartbeats 3200000 in
lemma strip0 : Strip (-100/100) (0/100) (4100/10000) (4100/10000)
    (18992/100000) (18992/100000) (-3/5) (180/100) (380/100) (240/100) (400/100)
    (6240000/10000000) (8139200/10000000) true := by
  norm_num [Strip, Checks, Test, node, a₂, a₁, a₀, Budgets, Anti, rate, cost,
    slope, u, n, beta, tangent, charge, fixedCost, pivot, levy, gradient, intercept,
    smallGradient, smallIntercept, smallCharge, smallLoss, smallBoost,
    α, c, A, J, loss, boost]

set_option maxHeartbeats 3200000 in
lemma strip1 : Strip (0/100) (30/100) (4450/10000) (4450/10000)
    (17866/100000) (-37303/100000) (0/5) (280/100) (280/100) (290/100) (290/100)
    (6907510/10000000) (6907510/10000000) true := by
  norm_num [Strip, Checks, Test, node, a₂, a₁, a₀, Budgets, Anti, rate, cost,
    slope, u, n, beta, tangent, charge, fixedCost, pivot, levy, gradient, intercept,
    smallGradient, smallIntercept, smallCharge, smallLoss, smallBoost,
    α, c, A, J, loss, boost]

set_option maxHeartbeats 3200000 in
lemma strip2 : Strip (30/100) (39/100) (4450/10000) (4592/10000)
    (16286/100000) (-32205/100000) (3/5) (354/100) (320/100) (373/100) (339/100)
    (6612605/10000000) (6612605/10000000) false := by
  refine ⟨?_, fun _ => ⟨⟨?_, ?_, shift30_6612605_354, ?_, ?_, ?_⟩,
    ⟨?_, ?_, shift39_6612605_320, ?_, ?_, ?_⟩, ?_⟩⟩
  all_goals norm_num [Strip, Checks, Test, node, a₂, a₁, a₀, Budgets, Anti, rate, cost,
    slope, u, n, beta, tangent, charge, fixedCost, pivot, levy, gradient, intercept,
    smallGradient, smallIntercept, smallCharge, smallLoss, smallBoost,
    α, c, A, J, loss, boost, Ordered, square, roof, factor]

set_option maxHeartbeats 3200000 in
lemma strip3 : Strip (39/100) (46/100) (4592/10000) (4713/10000)
    (13900/100000) (-26074/100000) (3/5) (320/100) (306/100) (339/100) (315/100)
    (6430596/10000000) (6430596/10000000) false := by
  refine ⟨?_, fun _ => ⟨⟨?_, ?_, shift39_6430596_320, ?_, ?_, ?_⟩,
    ⟨?_, ?_, shift46_6430596_306, ?_, ?_, ?_⟩, ?_⟩⟩
  all_goals norm_num [Strip, Checks, Test, node, a₂, a₁, a₀, Budgets, Anti, rate, cost,
    slope, u, n, beta, tangent, charge, fixedCost, pivot, levy, gradient, intercept,
    smallGradient, smallIntercept, smallCharge, smallLoss, smallBoost,
    α, c, A, J, loss, boost, Ordered, square, roof, factor]

set_option maxHeartbeats 3200000 in
lemma strip4 : Strip (46/100) (51/100) (4713/10000) (4806/10000)
    (11319/100000) (-20382/100000) (3/5) (306/100) (295/100) (315/100) (299/100)
    (6332418/10000000) (6332418/10000000) false := by
  refine ⟨?_, fun _ => ⟨⟨?_, ?_, shift46_6332418_306, ?_, ?_, ?_⟩,
    ⟨?_, ?_, shift51_6332418_295, ?_, ?_, ?_⟩, ?_⟩⟩
  all_goals norm_num [Strip, Checks, Test, node, a₂, a₁, a₀, Budgets, Anti, rate, cost,
    slope, u, n, beta, tangent, charge, fixedCost, pivot, levy, gradient, intercept,
    smallGradient, smallIntercept, smallCharge, smallLoss, smallBoost,
    α, c, A, J, loss, boost, Ordered, square, roof, factor]

set_option maxHeartbeats 3200000 in
lemma strip5 : Strip (51/100) (56/100) (4806/10000) (4904/10000)
    (7786/100000) (-13434/100000) (3/5) (295/100) (284/100) (299/100) (286/100)
    (6266296/10000000) (6266296/10000000) false := by
  refine ⟨?_, fun _ => ⟨⟨?_, ?_, shift51_6266296_295, ?_, ?_, ?_⟩,
    ⟨?_, ?_, shift56_6266296_284, ?_, ?_, ?_⟩, ?_⟩⟩
  all_goals norm_num [Strip, Checks, Test, node, a₂, a₁, a₀, Budgets, Anti, rate, cost,
    slope, u, n, beta, tangent, charge, fixedCost, pivot, levy, gradient, intercept,
    smallGradient, smallIntercept, smallCharge, smallLoss, smallBoost,
    α, c, A, J, loss, boost, Ordered, square, roof, factor]

set_option maxHeartbeats 3200000 in
lemma strip6 : Strip (56/100) (64/100) (4904/10000) (5076/10000)
    (2576/100000) (-4222/100000) (3/5) (286/100) (269/100) (286/100) (269/100)
    (6227392/10000000) (6227392/10000000) false := by
  refine ⟨?_, fun _ => ⟨⟨?_, ?_, shift56_6227392_286, ?_, ?_, ?_⟩,
    ⟨?_, ?_, shift64_6227392_269, ?_, ?_, ?_⟩, ?_⟩⟩
  all_goals norm_num [Strip, Checks, Test, node, a₂, a₁, a₀, Budgets, Anti, rate, cost,
    slope, u, n, beta, tangent, charge, fixedCost, pivot, levy, gradient, intercept,
    smallGradient, smallIntercept, smallCharge, smallLoss, smallBoost,
    α, c, A, J, loss, boost, Ordered, square, roof, factor]

set_option maxHeartbeats 3200000 in
lemma strip7 : Strip (64/100) (69/100) (5076/10000) (5195/10000)
    (-7573/100000) (11760/100000) (3/5) (269/100) (255/100) (269/100) (262/100)
    (6235340/10000000) (6294140/10000000) false := by
  refine ⟨?_, fun _ => ⟨⟨?_, ?_, shift64_6235340_269, ?_, ?_, ?_⟩,
    ⟨?_, ?_, shift69_6294140_255, ?_, ?_, ?_⟩, ?_⟩⟩
  all_goals norm_num [Strip, Checks, Test, node, a₂, a₁, a₀, Budgets, Anti, rate, cost,
    slope, u, n, beta, tangent, charge, fixedCost, pivot, levy, gradient, intercept,
    smallGradient, smallIntercept, smallCharge, smallLoss, smallBoost,
    α, c, A, J, loss, boost, Ordered, square, roof, factor]

set_option maxHeartbeats 3200000 in
lemma strip8 : Strip (69/100) (76/100) (5195/10000) (5379/10000)
    (-13447/100000) (20286/100000) (3/5) (255/100) (238/100) (262/100) (245/100)
    (6295034/10000000) (6437036/10000000) false := by
  refine ⟨?_, fun _ => ⟨⟨?_, ?_, shift69_6295034_255, ?_, ?_, ?_⟩,
    ⟨?_, ?_, shift76_6437036_238, ?_, ?_, ?_⟩, ?_⟩⟩
  all_goals norm_num [Strip, Checks, Test, node, a₂, a₁, a₀, Budgets, Anti, rate, cost,
    slope, u, n, beta, tangent, charge, fixedCost, pivot, levy, gradient, intercept,
    smallGradient, smallIntercept, smallCharge, smallLoss, smallBoost,
    α, c, A, J, loss, boost, Ordered, square, roof, factor]

set_option maxHeartbeats 3200000 in
lemma strip9 : Strip (76/100) (98/100) (5379/10000) (6337/10000)
    (-38837/100000) (53859/100000) (3/5) (238/100) (179/100) (245/100) (220/100)
    (6449584/10000000) (7634482/10000000) false := by
  refine ⟨?_, fun _ => ⟨⟨?_, ?_, shift76_6449584_238, ?_, ?_, ?_⟩,
    ⟨?_, ?_, shift98_7634482_179, ?_, ?_, ?_⟩, ?_⟩⟩
  all_goals norm_num [Strip, Checks, Test, node, a₂, a₁, a₀, Budgets, Anti, rate, cost,
    slope, u, n, beta, tangent, charge, fixedCost, pivot, levy, gradient, intercept,
    smallGradient, smallIntercept, smallCharge, smallLoss, smallBoost,
    α, c, A, J, loss, boost, Ordered, square, roof, factor]

set_option maxHeartbeats 3200000 in
lemma strip10 : Strip (98/100) (100/100) (6337/10000) (6337/10000)
    (-38837/100000) (53859/100000) (3/5) (179/100) (175/100) (220/100) (220/100)
    (7634482/10000000) (7742200/10000000) false := by
  refine ⟨?_, fun _ => ⟨⟨?_, ?_, shift98_7634482_179, ?_, ?_, ?_⟩,
    ⟨?_, ?_, shift100_7742200_175, ?_, ?_, ?_⟩, ?_⟩⟩
  all_goals norm_num [Strip, Checks, Test, node, a₂, a₁, a₀, Budgets, Anti, rate, cost,
    slope, u, n, beta, tangent, charge, fixedCost, pivot, levy, gradient, intercept,
    smallGradient, smallIntercept, smallCharge, smallLoss, smallBoost,
    α, c, A, J, loss, boost, Ordered, square, roof, factor]

end QuantumXY.Row
