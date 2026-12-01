import JansonChaos

/-!
# Axioms of the public theorems

Lean prints, for each public theorem of `Grothe.Chaos.Third.Statement` and `Grothe.Chaos.Fourth.Statement`,
the axioms its proof depends on. They may be only Lean's standard axioms `propext`, `Classical.choice` and
`Quot.sound` (no evaluated facts, no custom axiom). `check_axioms.py` checks the report:

  lake env lean Axioms.lean | python3 check_axioms.py
-/

#print axioms Grothe.Chaos.Fourth.Statement.complex_wick22_l1_le
#print axioms Grothe.Chaos.Fourth.Statement.complex_wick22_l1_le_sqrt_pi_div_two
#print axioms Grothe.Chaos.Fourth.Statement.complex_wick22_l1_lt
#print axioms Grothe.Chaos.Fourth.Statement.complex_wick22_l1_lt_461_div_500
#print axioms Grothe.Chaos.Fourth.Statement.complex_wick22_l1_lt_sqrt_pi_div_two
#print axioms Grothe.Chaos.Fourth.Statement.complex_wick31_fourth_moment_bounds
#print axioms Grothe.Chaos.Fourth.Statement.complex_wick31_l1_le
#print axioms Grothe.Chaos.Fourth.Statement.complex_wick31_l1_le_sqrt_pi_div_two
#print axioms Grothe.Chaos.Fourth.Statement.complex_wick31_l1_lt
#print axioms Grothe.Chaos.Fourth.Statement.complex_wick31_l1_lt_461_div_500
#print axioms Grothe.Chaos.Fourth.Statement.complex_wick31_l1_lt_916_div_1000_regime
#print axioms Grothe.Chaos.Fourth.Statement.complex_wick31_l1_lt_sqrt_pi_div_two
#print axioms Grothe.Chaos.Fourth.Statement.complex_wick31_l1_lt_sqrt17_regime
#print axioms Grothe.Chaos.Fourth.Statement.real_fourth_chaos_cumulant_bounds
#print axioms Grothe.Chaos.Fourth.Statement.real_fourth_chaos_cumulant_ge_div_d
#print axioms Grothe.Chaos.Fourth.Statement.real_fourth_chaos_cumulant_le_636
#print axioms Grothe.Chaos.Fourth.Statement.real_fourth_chaos_cumulant_pos
#print axioms Grothe.Chaos.Fourth.Statement.real_fourth_chaos_l1_le_829_div_1000
#print axioms Grothe.Chaos.Fourth.Statement.real_fourth_chaos_l1_le_sqrt_two_div_pi
#print axioms Grothe.Chaos.Fourth.Statement.real_fourth_chaos_l1_lt_829_div_1000
#print axioms Grothe.Chaos.Fourth.Statement.real_fourth_chaos_l1_lt_83_div_100
#print axioms Grothe.Chaos.Fourth.Statement.real_fourth_chaos_l1_lt_sqrt_two_div_pi
#print axioms Grothe.Chaos.Fourth.Statement.real_fourth_chaos_l1_lt_sqrt17_div_5
#print axioms Grothe.Chaos.Fourth.Statement.real_fourth_chaos_sixth_moment_le
#print axioms Grothe.Chaos.Fourth.Statement.real_fourth_chaos_skewness_kurtosis_le
#print axioms Grothe.Chaos.Fourth.Statement.real_fourth_chaos_skewness_kurtosis_lt
#print axioms Grothe.Chaos.Fourth.Statement.wickQuartic_l1_le_829_div_1000
#print axioms Grothe.Chaos.Fourth.Statement.wickQuartic_l1_le_sqrt_two_div_pi
#print axioms Grothe.Chaos.Fourth.Statement.wickQuartic_l1_lt_829_div_1000
#print axioms Grothe.Chaos.Fourth.Statement.wickQuartic_l1_lt_sqrt_two_div_pi
#print axioms Grothe.Chaos.Third.Statement.complex_wick21_l1_le_sqrt_pi_div_two
#print axioms Grothe.Chaos.Third.Statement.complex_wick21_l1_lt_sqrt_pi_div_two
#print axioms Grothe.Chaos.Third.Statement.real_third_chaos_l1_le_nearGauss_slope
#print axioms Grothe.Chaos.Third.Statement.real_third_chaos_l1_le_sqrt_two_div_pi
#print axioms Grothe.Chaos.Third.Statement.real_third_chaos_l1_le_sqrt17_div_5
#print axioms Grothe.Chaos.Third.Statement.real_third_chaos_l1_lt_sqrt_two_div_pi
#print axioms Grothe.Chaos.Third.Statement.wickCubic_l1_le_sqrt_two_div_pi
#print axioms Grothe.Chaos.Third.Statement.wickCubic_l1_lt_sqrt_two_div_pi
