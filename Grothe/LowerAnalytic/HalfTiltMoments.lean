import Grothe.LowerAnalytic.HalfTiltQuadrature

/-!
# The 15-point panel rule

Round the nodes and normalized weights of the 15-point Gauss–Legendre
rule to multiples of `2⁻⁵²`. To reduce the low moment errors, shift the
seven outer weights on each side by `(-1, 2, 0, -1, 1, -1, 2)` units,
from the outside in. Set the central weight by mass conservation.
The kernel verifies the resulting rational rule directly.

Agent-ID: codex-4db8, #1245 and #1373.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory

def nodeNum (i : Fin 15) : ℤ :=
  #[-4449522736001896, -4221104100760100, -3819982852980402, -3262487425014242,
    -2571430063798738, -1775099859826094, -906097646755991, 0, 906097646755991,
    1775099859826094, 2571430063798738, 3262487425014242, 3819982852980402,
    4221104100760100, 4449522736001896][i.val]

def weightNum (i : Fin 15) : ℤ :=
  #[69250144597073, 158450252623491, 241301112682634, 314285226550037,
    374404966680302, 419197305150501, 446827981688879, 456165647424662,
    446827981688879, 419197305150501, 374404966680302, 314285226550037,
    241301112682634, 158450252623491, 69250144597073][i.val]

def node (i : Fin 15) : ℚ := (nodeNum i : ℚ) / 2^52

def weight (i : Fin 15) : ℚ := (weightNum i : ℚ) / 2^52

theorem node_abs_le (i : Fin 15) : |node i| ≤ 1 := by
  revert i
  decide +kernel

theorem weight_nonneg (i : Fin 15) : 0 ≤ weight i := by
  revert i
  decide +kernel

theorem weight_sum : ∑ i, weight i = 1 := by
  decide +kernel

set_option maxHeartbeats 4000000 in
theorem momentError15 : momentError node weight 60 ≤ 17 / 10^18 := by
  decide +kernel

/-- Two-sided error certificate on a single normalized panel. -/
theorem quadrature15 {f : ℂ → ℂ} (hf : Differentiable ℂ f) {M : ℝ} (hM : 0 ≤ M)
    (hbound : ∀ z ∈ Metric.sphere (0 : ℂ) 2, ‖f z‖ ≤ M) :
    |(∫ x : ℝ in (-1 : ℝ)..1, (f x).re) / 2 -
      ∑ i, (weight i : ℝ) * (f (node i : ℝ)).re| ≤ M * (17 / 10^18) := by
  refine (quadrature_error node weight 60 node_abs_le weight_nonneg weight_sum hf hM hbound).trans ?_
  have h := (Rat.cast_le (K := ℝ)).mpr momentError15
  push_cast at h
  exact mul_le_mul_of_nonneg_left h hM

end Grothe.LowerAnalytic.HalfTilt
