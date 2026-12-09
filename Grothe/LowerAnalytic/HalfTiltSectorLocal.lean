import Grothe.LowerAnalytic.HalfTiltExcess
import Grothe.LowerAnalytic.HalfTiltSectorEnergy

/-!
# A quadratic bound at small amplitudes

Near the pole we use the isotropic bound. Away from the pole the
longitudinal part of the perturbation can be subtracted exactly from
the numerator. A single bound on both signed perturbations then gives
two independent quadratic forms, one even and one odd.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Grothe.Lower

noncomputable section

/-- In coordinates normalized by the allowance it suffices to cover
amplitudes below the square root of 23. -/
theorem sector_allowance_exterior {a : TiltRow} (ha : a ∈ profiles) (d : Fin 6 → ℂ)
    (h : 23 ≤ allowance a d) :
    sectionCost a d ≤ reference a (d 0) + 2 * variation a (d 0) (d 1) (d 2) + allowance a d := by
  have he : 0 ≤ evenEnergy d := by unfold evenEnergy; positivity
  have ho : 0 ≤ oddEnergy a d := by unfold oddEnergy; positivity
  have hc := sector_energy_bound ha d (t := 6.55) (r := 3.22) (s := 6.55)
    (by norm_num) (by norm_num) (by norm_num)
  norm_num [div_eq_mul_inv] at hc
  linarith only [h, hc, allowance_split ha d, he, ho]

/-- Only use the transverse estimate when its denominator is at least
half of the reference modulus. -/
def localForm (x d : ℂ) (R : ℝ) : ℝ :=
  if 2*R ≤ ‖x‖ then (‖d‖^2 - (hre x d / ‖x‖)^2) / (‖x‖ - R)
  else ‖d‖^2 / ‖x‖

theorem excess_transverse {x d : ℂ} {R : ℝ} (hd : ‖d‖ ≤ R) (hr : R < ‖x‖) :
    excess x d ≤ (‖d‖^2 - (hre x d / ‖x‖)^2) / (‖x‖ - R) := by
  have hx := lt_of_le_of_lt ((norm_nonneg d).trans hd) hr
  let c := hre x d / ‖x‖
  have hc : ‖x‖ * c = hre x d := mul_div_cancel₀ _ hx.ne'
  have he : ‖x‖ + c ≤ ‖x+d‖ := by
    apply le_of_mul_le_mul_left _ hx
    have hh := (le_abs_self _).trans (abs_hre_le x (x+d))
    rw [show hre x (x+d) = ‖x‖^2 + hre x d by
      rw [← hre_self, hre, hre, hre, mul_add, Complex.add_re]] at hh
    linarith only [hh, hc]
  have hb : ‖x‖ - R ≤ ‖x‖ + c := by
    apply le_of_mul_le_mul_left _ hx
    linarith only [hc, (abs_le.mp (abs_hre_le x d)).1, mul_le_mul_of_nonneg_left hd hx.le]
  have h : ‖x+d‖^2 = ‖x‖^2 + 2*hre x d + ‖d‖^2 := by
    simp only [Complex.sq_norm, Complex.normSq_apply, Complex.add_re, Complex.add_im, hre_eq]
    ring
  rw [le_div_iff₀ (sub_pos.mpr hr)]
  have hs : 0 ≤ (‖x+d‖ - (‖x‖ + c)) * (‖x+d‖ + (‖x‖ + c) - 2*(‖x‖-R)) :=
    mul_nonneg (sub_nonneg.mpr he) (by linarith only [he, hb])
  change (2*‖x+d‖ - 2*‖x‖ - 2*c) * (‖x‖ - R) ≤ ‖d‖^2 - c^2
  linarith only [hs, h, hc]

theorem excess_le_localForm {x d : ℂ} {R : ℝ} (hx : 0 < ‖x‖) (hd : ‖d‖ ≤ R) :
    excess x d ≤ localForm x d R := by
  unfold localForm
  split_ifs with h
  · exact excess_transverse hd (by linarith only [h, hx])
  · exact excess_local hx d

theorem localForm_pair (x e o : ℂ) (R : ℝ) :
    localForm x (e+o) R + localForm x (e-o) R = 2 * (localForm x e R + localForm x o R) := by
  have h : ‖e+o‖^2 + ‖e-o‖^2 = 2*(‖e‖^2+‖o‖^2) := by
    simp only [Complex.sq_norm, Complex.normSq_apply, Complex.add_re, Complex.add_im,
      Complex.sub_re, Complex.sub_im]
    ring
  unfold localForm
  split_ifs
  · rw [show hre x (e+o) = hre x e + hre x o by rw [hre, hre, hre, mul_add, Complex.add_re],
      show hre x (e-o) = hre x e - hre x o by rw [hre, hre, hre, mul_sub, Complex.sub_re]]
    linear_combination h / (‖x‖ - R)
  · linear_combination h / ‖x‖

/-- A common radius suffices to separate the two perturbations. -/
theorem local_pair {x e o : ℂ} {R : ℝ} (hx : 0 < ‖x‖) (hp : ‖e+o‖ ≤ R) (hm : ‖e-o‖ ≤ R) :
    ‖x+e+o‖ + ‖x+e-o‖ ≤ 2*‖x‖ + 2*(hre x e / ‖x‖) + localForm x e R + localForm x o R := by
  have h := add_le_add (excess_le_localForm hx hp) (excess_le_localForm hx hm)
  rw [localForm_pair, excess, excess, ← add_assoc x e o, ← add_sub_assoc x e o,
    show hre x (e+o) = hre x e + hre x o by rw [hre, hre, hre, mul_add, Complex.add_re],
    show hre x (e-o) = hre x e - hre x o by rw [hre, hre, hre, mul_sub, Complex.sub_re],
    add_div, sub_div] at h
  linarith only [h]

end

end Grothe.LowerAnalytic.HalfTilt
