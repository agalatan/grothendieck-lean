import Grothe.LowerAnalytic.HalfTiltQuadrature

/-!
# The 13-point panel rule

Round the nodes and normalized weights of the 13-point Gauss–Legendre
rule to multiples of `2⁻⁵²`, adjusting the central weight to preserve mass.
The proof checks all required rational moments directly, so it does not
depend on the procedure used to choose the nodes.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory

def nodeNum (i : Fin 13) : ℤ :=
  #[-4432366438494990, -4132495808816367, -3609986790734888, -2892884245745200,
    -2019831786446111, -1037891985859977, 0, 1037891985859977, 2019831786446111,
    2892884245745200, 3609986790734888, 4132495808816367, 4432366438494990][i.val]

def weightNum (i : Fin 13) : ℤ :=
  #[91161874387771, 207439176171003, 312715344438733, 401149086288525,
    467960137124370, 509544423156097, 523659544237498, 509544423156097,
    467960137124370, 401149086288525, 312715344438733, 207439176171003,
    91161874387771][i.val]

def node (i : Fin 13) : ℚ := (nodeNum i : ℚ) / 2^52

def weight (i : Fin 13) : ℚ := (weightNum i : ℚ) / 2^52

theorem node_abs_le (i : Fin 13) : |node i| ≤ 1 := by
  revert i
  decide +kernel

theorem weight_nonneg (i : Fin 13) : 0 ≤ weight i := by
  revert i
  decide +kernel

theorem weight_sum : ∑ i, weight i = 1 := by
  decide +kernel

set_option maxHeartbeats 4000000 in
theorem momentError13 : momentError node weight 60 ≤ 225 / 10^17 := by
  decide +kernel

/-- Two-sided error certificate on a single normalized panel. -/
theorem quadrature13 {f : ℂ → ℂ} (hf : Differentiable ℂ f) {M : ℝ} (hM : 0 ≤ M)
    (hbound : ∀ z ∈ Metric.sphere (0 : ℂ) 2, ‖f z‖ ≤ M) :
    |(∫ x : ℝ in (-1 : ℝ)..1, (f x).re) / 2 -
      ∑ i, (weight i : ℝ) * (f (node i : ℝ)).re| ≤ M * (225 / 10^17) := by
  refine (quadrature_error node weight 60 node_abs_le weight_nonneg weight_sum hf hM hbound).trans ?_
  have h := (Rat.cast_le (K := ℝ)).mpr momentError13
  push_cast at h
  exact mul_le_mul_of_nonneg_left h hM

end Grothe.LowerAnalytic.HalfTilt
