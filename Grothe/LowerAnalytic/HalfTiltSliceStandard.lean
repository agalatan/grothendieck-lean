import Grothe.LowerAnalytic.HalfTilt
import Grothe.LowerAnalytic.HalfTiltSliceCheck

/-!
# From the two standard endpoint tests to the kernel bound

The two signed kernels are affine in energy. Their squared norm is convex, so it
suffices to check energies zero and .064. Both comparisons use boxes scaled by π,
with a sign-dependent rational bound on π for the moment correction.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Real Set

private theorem rhs_le {a pL : ℚ} {v p : ℝ} (hv : (a : ℝ) ≤ v) (hp : (pL : ℝ) ≤ p) :
    (rhs a pL : ℝ) ≤ 0.26 * p + 0.001 * π * (v - 2.92) := by
  have hd := mul_le_mul_of_nonneg_left hv pi_pos.le
  unfold rhs
  split
  · rename_i h
    have hs : (0 : ℝ) ≤ (a : ℝ) - 2.92 := by
      simpa only [Rat.cast_sub, Rat.cast_ofScientific] using (Rat.cast_nonneg (K := ℝ)).mpr h
    norm_num
    linarith only [hp, hd, mul_le_mul_of_nonneg_right pi_gt_three.le hs]
  · rename_i h
    have hs : (a : ℝ) - 2.92 ≤ 0 := by
      simpa only [Rat.cast_sub, Rat.cast_ofScientific] using
        (Rat.cast_nonpos (K := ℝ)).mpr (le_of_not_ge h)
    norm_num
    linarith only [hp, hd, mul_le_mul_of_nonpos_right
      (show π ≤ 22 / 7 by linarith only [pi_lt_d4]) hs]

private theorem endpoint {a b pL : ℚ} {B : KernelBox} {v x y : ℝ}
    (ha : 0 ≤ a) (hv : v ∈ Icc (a : ℝ) b)
    (hB : B.Encloses x y) (ht : lhs a b B ≤ rhs a pL) :
    3*v*((π*x)^2 + (π*y)^2) ≤ (rhs a pL : ℝ) * (16 * Budget.standard.weight v) := by
  have ha' : (0 : ℝ) ≤ a := by exact_mod_cast ha
  have hv' := ha'.trans hv.1
  have hb' := hv'.trans hv.2
  have hw := Budget.standard.weight_pos ha'
  have hw' := Budget.standard.weight_pos hv'
  have hs : (π*x)^2 + (π*y)^2 ≤ (B.upperSq : ℝ) := by
    -- Cancel the common positive weight in the box's squared-norm estimate.
    have he := hB.upper (a := 0) (v := 0) le_rfl (by norm_num)
    norm_num [extendedKernel, KernelBox.weighted, Budget.weight, Budget.extended] at he
    linarith only [he]
  have hs' : (0 : ℝ) ≤ B.upperSq := (by positivity : 0 ≤ (π*x)^2 + (π*y)^2).trans hs
  have hd : 16 * Budget.standard.weight a ≤ 16 * Budget.standard.weight v :=
    mul_le_mul_of_nonneg_left (add_le_add_right
      (mul_le_mul_of_nonneg_left hv.1 Budget.standard.slope_nonneg) _) (by norm_num)
  have hc : (lhs a b B : ℝ) = 3 * b * (B.upperSq : ℝ) / (16 * Budget.standard.weight a) := by
    norm_num [lhs, Budget.standard, Budget.weight]
  apply (div_le_iff₀ (by positivity : 0 < 16 * Budget.standard.weight v)).mp
  refine le_trans ?_ ((Rat.cast_le (K := ℝ)).mpr ht)
  rw [hc]
  exact div_le_div₀ (by positivity)
    (mul_le_mul (mul_le_mul_of_nonneg_left hv.2 (by norm_num)) hs (by positivity)
      (by positivity)) (by positivity) hd

private theorem sq_mix {t : ℝ} (ht : t ∈ Icc (0 : ℝ) 1) (x y : ℝ) :
    ((1-t)*x + t*y)^2 ≤ (1-t)*x^2 + t*y^2 := by
  linarith only [mul_nonneg (mul_nonneg (sub_nonneg.mpr ht.2) ht.1) (sq_nonneg (x-y))]

/-- The two rational tests imply the standard comparison on the entire energy interval. -/
theorem standard_of_test {a b pL : ℚ} {B C : KernelBox} {v p u : ℝ} {f g : ℝ → ℝ}
    (ht : standardTest a b pL B C = true) (ha : 0 ≤ a) (hv : v ∈ Icc (a : ℝ) b)
    (hp : (pL : ℝ) ≤ p) (hu : u ∈ Icc (0 : ℝ) 0.064)
    (hf : EnergyAffine f) (hg : EnergyAffine g)
    (hB : B.Encloses (f 0) (g 0)) (hC : C.Encloses (f 0.098) (g 0.098)) :
    KernelBound Budget.standard v (f u) (g u) (p / π) := by
  unfold standardTest at ht
  obtain ⟨hl, hr⟩ := of_decide_eq_true ht
  have hD : (B.atEnergy C 0.064).Encloses (f 0.064) (g 0.064) := by
    simpa only [Rat.cast_ofScientific] using
      hB.atEnergy hC hf hg (u := 0.064) (by constructor <;> norm_num)
  have h₀ := endpoint ha hv hB hl
  have h₁ := endpoint ha hv hD hr
  have hv' := (show (0 : ℝ) ≤ a by exact_mod_cast ha).trans hv.1
  have hw := Budget.standard.weight_pos hv'
  let t := u / 0.064
  have ht' : t ∈ Icc (0 : ℝ) 1 :=
    ⟨div_nonneg hu.1 (by norm_num), (div_le_one (by norm_num : (0 : ℝ) < 0.064)).2 hu.2⟩
  have he : u = (1-t)*0 + t*0.064 := by dsimp only [t]; ring
  unfold KernelBound
  apply (div_le_iff₀ hw).mpr
  apply le_of_mul_le_mul_left _ (by positivity : (0 : ℝ) < 16 * π)
  calc
    _ = 3*v*((π*f u)^2 + (π*g u)^2) := by ring
    _ ≤ (rhs a pL : ℝ) * (16 * Budget.standard.weight v) := by
      rw [hf.mix he, hg.mix he]
      have hm := add_le_add (sq_mix ht' (π*f 0) (π*f 0.064)) (sq_mix ht' (π*g 0) (π*g 0.064))
      linarith only [mul_le_mul_of_nonneg_left hm (by positivity : 0 ≤ 3*v),
        mul_le_mul_of_nonneg_left h₀ (sub_nonneg.mpr ht'.2), mul_le_mul_of_nonneg_left h₁ ht'.1]
    _ ≤ (0.26 * p + 0.001 * π * (v - 2.92)) * (16 * Budget.standard.weight v) :=
      mul_le_mul_of_nonneg_right (rhs_le hv.1 hp) (by positivity)
    _ = _ := by
      change _ = 16 * π * ((0.26 * (p / π) + 0.001 * (v - 2.92)) * Budget.standard.weight v)
      field_simp

/-- Beyond the mesh, the positive moment correction alone covers the two probes. -/
theorem standard_far {v x y p : ℝ} (hv : 32 ≤ v) (hx : |x| ≤ 0.006) (hy : |y| ≤ 0.006)
    (hp : 0 ≤ p) : KernelBound Budget.standard v x y (p / π) := by
  have hv' : 0 ≤ v := by linarith only [hv]
  have hw : 1 ≤ Budget.standard.weight v := by
    change 1 ≤ 0.95 + 0.2 * v
    linarith only [hv]
  have hw' := Budget.standard.weight_pos hv'
  have hs : x^2 + y^2 ≤ 0.000072 := by
    have hx' := pow_le_pow_left₀ (abs_nonneg x) hx 2
    have hy' := pow_le_pow_left₀ (abs_nonneg y) hy 2
    rw [sq_abs] at hx' hy'
    linarith only [hx', hy']
  unfold KernelBound
  apply (div_le_iff₀ hw').mpr
  calc
    _ ≤ 3 * 4 / 16 * v * 0.000072 := by gcongr; exact pi_le_four
    _ ≤ 0.001 * (v - 2.92) := by linarith only [hv]
    _ ≤ (0.26 * (p / π) + 0.001 * (v - 2.92)) * Budget.standard.weight v := by
      have hm : 0 ≤ 0.001 * (v - 2.92) := by linarith only [hv]
      exact (le_mul_of_one_le_right hm hw).trans
        (mul_le_mul_of_nonneg_right (le_add_of_nonneg_left (by positivity)) hw'.le)

end Grothe.LowerAnalytic.HalfTilt.SliceParam
