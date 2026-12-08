import JansonChaos

/-!
# Axioms of the public theorems

Lean prints, for each public theorem listed below,
the axioms its proof depends on. They may be only Lean's standard axioms `propext`, `Classical.choice` and
`Quot.sound` (no evaluated facts, no custom axiom). `check_axioms.py` checks the report:

  lake env lean Axioms.lean | python3 check_axioms.py
-/

#print axioms Chaos.Core.hessian_ouL
#print axioms Chaos.Core.Radial.gam_radius_pow
#print axioms Chaos.Core.Radial.gam_radius_pow_sq
#print axioms Chaos.Core.Radial.gaussE_radius_pow
#print axioms Chaos.Core.Radial.gaussE_radius_pow_mul
#print axioms Chaos.Core.Radial.gaussE_radius_pow_mul_sq
#print axioms Chaos.Core.Radial.third_moment
#print axioms Chaos.Core.gamma_fourth
#print axioms Chaos.Core.WienerChaos.abs_moment_ratio_le
#print axioms Chaos.Core.WienerChaos.abs_moment_sq_le_fourth
#print axioms Chaos.Core.WienerChaos.abs_moment_sq_le_fourth_skew
#print axioms Chaos.Core.WienerChaos.abs_moment_sq_le_gamma
#print axioms Chaos.Core.WienerChaos.centered_square_decomposition
#print axioms Chaos.Core.WienerChaos.energy_le_perp
#print axioms Chaos.Core.WienerChaos.fourth_cumulant_lower
#print axioms Chaos.Core.WienerChaos.fourth_cumulant_lower_gradient
#print axioms Chaos.Core.WienerChaos.fourth_cumulant_lower_skew
#print axioms Chaos.Core.WienerChaos.fourth_moment_lower_cubic26
#print axioms Chaos.Core.WienerChaos.fourth_moment_lower_harmonic
#print axioms Chaos.Core.WienerChaos.gamma_mean
#print axioms Chaos.Core.WienerChaos.gamma_perp_bounds
#print axioms Chaos.Core.WienerChaos.gamma_perp_variance_le
#print axioms Chaos.Core.WienerChaos.gamma_third
#print axioms Chaos.Core.WienerChaos.gamma_variance_cubic
#print axioms Chaos.Core.WienerChaos.gamma_variance_gradient
#print axioms Chaos.Core.WienerChaos.gamma_variance_le
#print axioms Chaos.Core.WienerChaos.gamma_variance_le_skew
#print axioms Chaos.Core.WienerChaos.gamma_variance_quartic
#print axioms Chaos.Core.WienerChaos.l1_le_of_cubic_radial
#print axioms Chaos.Core.WienerChaos.l1_lt_of_cubic_radial
#print axioms Chaos.Core.WienerChaos.l1_lt_of_dim_le_twice_order
#print axioms Chaos.Core.WienerChaos.l1_lt_of_dim_lt_order
#print axioms Chaos.Core.WienerChaos.l1_lt_of_harmonic
#print axioms Chaos.Core.WienerChaos.l1_lt_of_harmonic_dimension
#print axioms Chaos.Core.WienerChaos.l1_lt_of_low_dimension
#print axioms Chaos.Core.WienerChaos.l1_lt_of_radial
#print axioms Chaos.Core.WienerChaos.l1_lt_of_radial_integer
#print axioms Chaos.Core.WienerChaos.l1_lt_of_radial_variance
#print axioms Chaos.Core.WienerChaos.l1_lt_sqrt17_div_five
#print axioms Chaos.Core.WienerChaos.modePair_eq
#print axioms Chaos.Core.WienerChaos.tendsto_phaseRegularized
#print axioms Chaos.Core.WienerChaos.square_mode_moments
#print axioms Chaos.Core.WienerChaos.pair_l1_le_of_cubic_radial
#print axioms Chaos.Core.WienerChaos.pair_l1_lt_of_harmonic
#print axioms Chaos.Core.WienerChaos.pair_l1_lt_of_radial
#print axioms Chaos.Core.WienerChaos.phaseBoundary_eq
#print axioms Chaos.Core.WienerChaos.radial_l1_bound
#print axioms Chaos.Core.WienerChaos.radial_l1_bound_of_variance
#print axioms Chaos.Core.gaussE_energy_le
#print axioms Chaos.Core.l1_le_of_cubic_radial_family
#print axioms Chaos.Core.l1_le_of_linear_block_radial
#print axioms Chaos.Core.l1_lt_of_linear_block
#print axioms Chaos.Core.linear_block_deficit
#print axioms Chaos.Core.linear_block_moments
#print axioms Chaos.Core.linear_form_moments
#print axioms Chaos.Core.vector_l1_lt_l2
#print axioms Chaos.Fourth.Statement.complex_wick22_l1_le
#print axioms Chaos.Fourth.Statement.complex_wick22_l1_le_sqrt_pi_div_two
#print axioms Chaos.Fourth.Statement.complex_wick22_l1_lt
#print axioms Chaos.Fourth.Statement.complex_wick22_l1_lt_461_div_500
#print axioms Chaos.Fourth.Statement.complex_wick22_l1_lt_sqrt_pi_div_two
#print axioms Chaos.Fourth.Statement.complex_wick31_fourth_moment_bounds
#print axioms Chaos.Fourth.Statement.complex_wick31_l1_le
#print axioms Chaos.Fourth.Statement.complex_wick31_l1_le_sqrt_pi_div_two
#print axioms Chaos.Fourth.Statement.complex_wick31_l1_lt
#print axioms Chaos.Fourth.Statement.complex_wick31_l1_lt_461_div_500
#print axioms Chaos.Fourth.Statement.complex_wick31_l1_lt_916_div_1000_regime
#print axioms Chaos.Fourth.Statement.complex_wick31_l1_lt_sqrt_pi_div_two
#print axioms Chaos.Fourth.Statement.complex_wick31_l1_lt_sqrt17_regime
#print axioms Chaos.Fourth.Statement.real_fourth_chaos_cumulant_bounds
#print axioms Chaos.Fourth.Statement.real_fourth_chaos_cumulant_ge_div_d
#print axioms Chaos.Fourth.Statement.real_fourth_chaos_cumulant_le_636
#print axioms Chaos.Fourth.Statement.real_fourth_chaos_cumulant_pos
#print axioms Chaos.Fourth.Statement.real_fourth_chaos_l1_gap_of_cumulant_ge
#print axioms Chaos.Fourth.Statement.real_fourth_chaos_l1_le_829_div_1000
#print axioms Chaos.Fourth.Statement.real_fourth_chaos_l1_le_sqrt_two_div_pi
#print axioms Chaos.Fourth.Statement.real_fourth_chaos_l1_lt_829_div_1000
#print axioms Chaos.Fourth.Statement.real_fourth_chaos_l1_lt_83_div_100
#print axioms Chaos.Fourth.Statement.real_fourth_chaos_l1_lt_sqrt_two_div_pi
#print axioms Chaos.Fourth.Statement.real_fourth_chaos_l1_lt_sqrt17_div_5
#print axioms Chaos.Fourth.Statement.real_fourth_chaos_sixth_moment_le
#print axioms Chaos.Fourth.Statement.real_fourth_chaos_skewness_kurtosis_le
#print axioms Chaos.Fourth.Statement.real_fourth_chaos_skewness_kurtosis_lt
#print axioms Chaos.Fourth.Statement.wickQuartic_l1_le_829_div_1000
#print axioms Chaos.Fourth.Statement.wickQuartic_l1_le_sqrt_two_div_pi
#print axioms Chaos.Fourth.Statement.wickQuartic_l1_lt_829_div_1000
#print axioms Chaos.Fourth.Statement.wickQuartic_l1_lt_sqrt_two_div_pi
#print axioms Chaos.Fourth.abs_bdryStep1_4_le
#print axioms Chaos.Fourth.abs_bdryStep2_4_le
#print axioms Chaos.Fourth.hasDerivAt_multM4_psi
#print axioms Chaos.Fourth.hasDerivAt_multQ4_chi
#print axioms Chaos.NearGauss.Boundary.abs_le_sq_one_sub_of_deriv2
#print axioms Chaos.NearGauss.Boundary.one_sub_pow_le
#print axioms Chaos.NearGauss.Endpoint.abs_two_mul_multM_le
#print axioms Chaos.NearGauss.Endpoint.abs_two_mul_multM_le_sub
#print axioms Chaos.NearGauss.Endpoint.abs_two_mul_multQ_le
#print axioms Chaos.NearGauss.Endpoint.boundaryM
#print axioms Chaos.NearGauss.Endpoint.boundaryQ
#print axioms Chaos.NearGauss.Multipliers.hasDerivAt_multM_psi
#print axioms Chaos.NearGauss.Multipliers.hasDerivAt_multQ_chi
#print axioms Chaos.Third.Statement.complex_wick21_l1_le_sqrt_pi_div_two
#print axioms Chaos.Third.Statement.complex_wick21_l1_lt_sqrt_pi_div_two
#print axioms Chaos.Third.Statement.real_third_chaos_l1_le_nearGauss_slope
#print axioms Chaos.Third.Statement.real_third_chaos_l1_le_sqrt_two_div_pi
#print axioms Chaos.Third.Statement.real_third_chaos_l1_le_sqrt17_div_5
#print axioms Chaos.Third.Statement.real_third_chaos_l1_lt_sqrt_two_div_pi
#print axioms Chaos.Third.Statement.wickCubic_l1_le_sqrt_two_div_pi
#print axioms Chaos.Third.Statement.wickCubic_l1_lt_sqrt_two_div_pi
#print axioms Chaos.Third.abs_bdryStep1_le
#print axioms Chaos.Third.abs_bdryStep2_le
#print axioms Chaos.Third.hasDerivAt_multM_psi
#print axioms Chaos.Third.hasDerivAt_multQ_chi

-- Regularized entropy and finite weighted cancellation in arbitrary order.
#print axioms Chaos.Core.EntropyKernel.hasDerivAt_kernel_y
#print axioms Chaos.Core.EntropyKernel.hasDerivAt_kernel_e
#print axioms Chaos.Core.EntropyKernel.hasDerivAt_dy
#print axioms Chaos.Core.EntropyKernel.coordinate_derivatives
#print axioms Chaos.Core.EntropyKernel.euler
#print axioms Chaos.Core.EntropyKernel.denom_ne_zero
#print axioms Chaos.Core.EntropyKernel.norm_mul_kernel_le
#print axioms Chaos.Core.EntropyKernel.boundary_re
#print axioms Chaos.Core.EntropyKernel.mass_nonneg
#print axioms Chaos.Core.EntropyKernel.mass_pos
#print axioms Chaos.Core.EntropyKernel.scale_cancellation

-- Polynomial Stein identities, the signed deficit and the quadratic comparison.
#print axioms Chaos.Core.WienerChaos.abs_moment_deficit
#print axioms Chaos.Core.WienerChaos.abs_moment_deficit_lower
#print axioms Chaos.Core.WienerChaos.centered_gamma_moment
#print axioms Chaos.Core.WienerChaos.gamma_moment
#print axioms Chaos.Core.WienerChaos.gamma_moment_weighted
#print axioms Chaos.Core.WienerChaos.hermite_four_gamma
#print axioms Chaos.Core.WienerChaos.hermite_two_gamma
#print axioms Chaos.Core.WienerChaos.l1_le_quadratic
#print axioms Chaos.Core.WienerChaos.l1_lt_of_polynomial_moments
#print axioms Chaos.Core.WienerChaos.l1_lt_of_stein_remainder
#print axioms Chaos.Core.WienerChaos.l1_lt_quadratic
#print axioms Chaos.Core.WienerChaos.pair_l1_le_quadratic
#print axioms Chaos.Core.WienerChaos.pair_l1_lt_quadratic
#print axioms Chaos.Core.WienerChaos.quadratic_abs_moment_gap
#print axioms Chaos.Core.WienerChaos.quadratic_centered_gamma
#print axioms Chaos.Core.WienerChaos.quadratic_fluctuation
#print axioms Chaos.Core.WienerChaos.quadratic_fourth_le
#print axioms Chaos.Core.WienerChaos.quadratic_gamma_variance
#print axioms Chaos.Core.WienerChaos.quadratic_remainder
#print axioms Chaos.Core.WienerChaos.stein_chain
#print axioms Chaos.Core.WienerChaos.two_step_stein
#print axioms Chaos.Core.complex_wick11_l1_le
#print axioms Chaos.Core.complex_wick11_l1_lt
#print axioms Chaos.NearGauss.steinG_curvature_lower
#print axioms Chaos.NearGauss.steinG_second_neg

-- Real chaos extended by one imaginary Gaussian coordinate.
#print axioms Chaos.Core.Entropy.freshWeight_pos
#print axioms Chaos.Core.Entropy.oldVars_X
#print axioms Chaos.Core.Entropy.pderiv_oldVars_succ
#print axioms Chaos.Core.Entropy.pderiv_oldVars_zero
#print axioms Chaos.Core.Entropy.pderiv_freshPoly_zero
#print axioms Chaos.Core.Entropy.pderiv_freshPoly_succ
#print axioms Chaos.Core.Entropy.freshPoly_eigen
#print axioms Chaos.Core.Entropy.freshPoly_square
#print axioms Chaos.Core.Entropy.eval_oldVars
#print axioms Chaos.Core.Entropy.eval_freshPoly
#print axioms Chaos.Core.Entropy.eval_freshPoly_square
#print axioms Chaos.Core.Entropy.integral_fresh
#print axioms Chaos.Core.Entropy.integral_freshPoly

-- Dilation estimates and Wick graph recursion in arbitrary order.
#print axioms Chaos.Core.Dilation.bound
#print axioms Chaos.Core.WickGraph.gval_full
#print axioms Chaos.Core.WickGraph.gval_step_cert
#print axioms Chaos.Core.WienerChaos.homogeneous_of_lap_eq_zero
#print axioms Chaos.Core.WienerChaos.l1_lt_of_biharmonic
#print axioms Chaos.Core.WienerChaos.l1_lt_of_harmonic_dilation
#print axioms Chaos.Core.WienerChaos.pair_l1_lt_of_harmonic_dilation
#print axioms Chaos.Core.homogeneous_l1_sq_le
