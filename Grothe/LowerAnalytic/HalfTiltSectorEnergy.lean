import Grothe.LowerAnalytic.HalfTiltSectorPhase

/-!
# An energy reduction for the six-sector comparison

In coordinates in which the perturbation has diagonal energy, the
allowance dominates the even and odd energies with separate constants.
Reflection then bounds the linear loss in terms of just the even energy.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Grothe.Lower
open scoped ComplexConjugate

noncomputable section

def evenEnergy (d : Fin 6 → ℂ) : ℝ := ‖d 1‖^2 + ‖d 2‖^2

def oddEnergy (a : TiltRow) (d : Fin 6 → ℂ) : ℝ :=
  ‖d 3 - ((a.α : ℝ) : ℂ) * d 4‖^2 + ‖d 4‖^2 + ‖d 5‖^2

private theorem constants {a : TiltRow} (ha : a ∈ profiles) :
    1.32 ≤ (a.price : ℝ) ∧ 1.02 ≤ (a.price : ℝ) - a.penalty ∧
    1 + (a.ρ : ℝ)^2 ≤ 1.26 ∧ |(a.coupling : ℝ)| ≤ 0.63 ∧
    1.447 ≤ (a.price : ℝ) + 2 * a.coupling * (a.α : ℝ) - (1 + (a.price : ℝ)) * (a.α : ℝ)^2 := by
  simp only [profiles, List.mem_cons, List.not_mem_nil, or_false] at ha
  rcases ha with rfl | rfl | rfl <;>
    norm_num [TiltRow.six, TiltRow.seven, TiltRow.peak, TiltRow.penalty]

private theorem even_center {a : TiltRow} (ha : a ∈ profiles) (d : Fin 6 → ℂ) :
    ‖evenLinear a d / 2‖^2 ≤ 0.315 * evenEnergy d := by
  have he : ‖evenLinear a d‖^2 ≤ 1.26 * evenEnergy d := by
    unfold evenLinear evenEnergy
    refine (pow_le_pow_left₀ (norm_nonneg _) (norm_add_le _ _) 2).trans ?_
    rw [norm_mul, Complex.norm_real, Real.norm_eq_abs, Complex.norm_conj]
    refine le_trans ?_ (mul_le_mul_of_nonneg_right (constants ha).2.2.1 (by positivity))
    rw [← sq_abs (a.ρ : ℝ)]
    linarith only [sq_nonneg (|(a.ρ : ℝ)| * ‖d 1‖ - ‖d 2‖)]
  rw [norm_div, Complex.norm_ofNat]
  linarith only [he]

private theorem even_energy_upper {a : TiltRow} (ha : a ∈ profiles) (d : Fin 6 → ℂ) :
    (∑ j, ‖evenCoeffs a d j‖^2) ≤ 1.315 * evenEnergy d := by
  have he := even_center ha d
  simp only [evenEnergy] at he ⊢
  simp [evenCoeffs, Fin.sum_univ_six] at he ⊢
  linarith only [he]

theorem power_upper {a : TiltRow} (ha : a ∈ profiles) (d : Fin 6 → ℂ) :
    power a d ≤ 1.315 * evenEnergy d + oddEnergy a d := by
  have he := even_center ha d
  unfold evenEnergy at he
  simp [power, perturb, Fin.sum_univ_six, oddEnergy, evenEnergy] at he ⊢
  linarith only [he]

private theorem change_coords (u v : ℂ) (α : ℝ) :
    ‖u - (α : ℂ)*v‖^2 = ‖u‖^2 + α^2 * ‖v‖^2 - 2*α*hre u v ∧
    hre (u - (α : ℂ)*v) v = hre u v - α*‖v‖^2 := by
  simp only [hre_eq, Complex.sq_norm, Complex.normSq_apply, Complex.sub_re, Complex.sub_im,
    Complex.re_ofReal_mul, Complex.im_ofReal_mul]
  constructor <;> ring

private theorem odd_lower {a : TiltRow} (ha : a ∈ profiles) (u v w : ℂ) :
    0.75 * (‖u - ((a.α : ℝ) : ℂ)*v‖^2 + ‖v‖^2 + ‖w‖^2) ≤
    (a.price : ℝ) * (‖u‖^2 + ‖v‖^2 + ‖w‖^2) - (a.α : ℝ)^2 * ‖v‖^2 + a.cross * hre u v := by
  obtain ⟨hp, _, _, hc, ht⟩ := constants ha
  let y := u - ((a.α : ℝ) : ℂ)*v
  have h := mul_le_mul hc (abs_hre_le y v) (abs_nonneg _) (by norm_num)
  rw [← abs_mul] at h
  have hb : 0 ≤ 0.57 * ‖y‖^2 + 0.697 * ‖v‖^2 + 2 * a.coupling * hre y v := by
    linarith only [(abs_le.mp h).1, sq_nonneg (0.57*‖y‖ - 0.63*‖v‖), sq_nonneg ‖v‖]
  have he := mul_le_mul_of_nonneg_right hp (by positivity : 0 ≤ ‖y‖^2 + ‖w‖^2)
  have ht' := mul_le_mul_of_nonneg_right ht (sq_nonneg ‖v‖)
  obtain ⟨hy, hy'⟩ := change_coords u v a.α
  dsimp only [y] at hb he
  rw [hy, hy'] at hb
  rw [hy] at he
  rw [hy, TiltRow.cross]
  linarith only [hb, he, ht', sq_nonneg ‖w‖]

theorem allowance_split {a : TiltRow} (ha : a ∈ profiles) (d : Fin 6 → ℂ) :
    0.705 * evenEnergy d + 0.75 * oddEnergy a d ≤ allowance a d := by
  have hp := mul_le_mul_of_nonneg_right (constants ha).2.1
    (show 0 ≤ evenEnergy d by unfold evenEnergy; positivity)
  have he := even_center ha d
  rw [norm_div, Complex.norm_ofNat] at he
  simp only [evenEnergy] at hp he ⊢
  unfold oddEnergy allowance
  rw [Fin.sum_univ_six]
  linarith only [he, hp, odd_lower ha (d 3) (d 4) (d 5)]

private theorem mean_bound (c : Fin 6 → ℂ) (t : ℝ) :
    2*t*(∫ z, ‖expansion c z‖ ∂gaussC) ≤ (∑ j, ‖c j‖^2) + t^2 := by
  have h := integral_mono ((expansion_int c).norm.const_mul (2*t))
    ((expansion_sq_int c).add (integrable_const (t^2))) (fun z ↦ by
      change 2*t*‖expansion c z‖ ≤ ‖expansion c z‖^2 + t^2
      linarith only [sq_nonneg (‖expansion c z‖ - t)])
  rw [integral_const_mul, integral_add' (expansion_sq_int c) (integrable_const _),
    expansion_sq, integral_const, probReal_univ, one_smul] at h
  exact h

private theorem signed_mean (a : TiltRow) (d : Fin 6 → ℂ) (s : ℂ) :
    signedCost a d s ≤ (∫ z, ‖translated a (d 0) z‖ ∂gaussC) +
      (∫ z, ‖expansion (perturb a d s) z‖ ∂gaussC) := by
  have hx := translated_int a (d 0)
  have he := expansion_int (perturb a d s)
  rw [← integral_add hx.norm he.norm]
  exact integral_mono (hx.add he).norm (hx.norm.add he.norm) (fun _ ↦ norm_add_le _ _)

private theorem projected_lower (q c : ℂ) : -‖c‖ ≤ hre q c / ‖q‖ := by
  by_cases h : q = 0
  · simp [h]
  rw [le_div_iff₀ (norm_pos_iff.mpr h), neg_mul, mul_comm]
  exact (abs_le.mp (abs_hre_le q c)).1

/-- The three free positive parameters allow any supporting line to the
square-root bound for the cost and its two linear losses. -/
theorem sector_energy_bound {a : TiltRow} (ha : a ∈ profiles) (d : Fin 6 → ℂ)
    {t r s : ℝ} (ht : 0 < t) (hr : 0 < r) (hs : 0 < s) :
    sectionCost a d - reference a (d 0) - 2*variation a (d 0) (d 1) (d 2) ≤
      (1.315 * evenEnergy d + oddEnergy a d + t^2) / t +
        (0.315 * evenEnergy d + r^2) / (2*r) + (1.315 * evenEnergy d + s^2) / (2*s) := by
  have hc : sectionCost a d - reference a (d 0) ≤
      (1.315 * evenEnergy d + oddEnergy a d + t^2) / t := by
    have hu := mean_bound (perturb a d 1) t
    have hv := mean_bound (perturb a d (-1)) t
    rw [perturb_neg] at hv
    have hx := power_upper ha d
    have hm := signed_mean a d (-1)
    have hp := signed_mean a d 1
    change 2*t*_ ≤ power a d + t^2 at hu
    change sectionCost a d - 2 * (∫ z, ‖translated a (d 0) z‖ ∂gaussC) ≤ _
    rw [le_div_iff₀ ht]
    linarith only [hu, hv, hx, mul_le_mul_of_nonneg_left hm ht.le,
      mul_le_mul_of_nonneg_left hp ht.le, congrArg (t * ·) (signedCost_sum a d)]
  have he : ‖evenLinear a d / 2‖ ≤ (0.315 * evenEnergy d + r^2) / (2*r) := by
    rw [le_div_iff₀ (by positivity)]
    linarith only [even_center ha d, sq_nonneg (‖evenLinear a d / 2‖ - r)]
  have hf : (∫ z, ‖expansion (evenCoeffs a d) z‖ ∂gaussC) ≤
      (1.315 * evenEnergy d + s^2) / (2*s) := by
    rw [le_div_iff₀ (by positivity)]
    linarith only [mean_bound (evenCoeffs a d) s, even_energy_upper ha d]
  linarith only [hc, he, hf, variation_reflection a d, projected_lower (d 0) (evenLinear a d / 2)]

/-- A nonrectangular exterior, valid at every translation including zero. -/
theorem sector_energy_exterior {a : TiltRow} (ha : a ∈ profiles) (d : Fin 6 → ℂ)
    (h : 33 ≤ evenEnergy d + 1.75 * oddEnergy a d ∨ 12.1 ≤ oddEnergy a d) :
    sectionCost a d ≤ reference a (d 0) + 2 * variation a (d 0) (d 1) (d 2) + allowance a d := by
  have he : 0 ≤ evenEnergy d := by unfold evenEnergy; positivity
  have ho : 0 ≤ oddEnergy a d := by unfold oddEnergy; positivity
  have hb := allowance_split ha d
  rcases h with h | h
  · have hc := sector_energy_bound ha d (t := 6) (r := 3.2) (s := 6.6)
      (by norm_num) (by norm_num) (by norm_num)
    norm_num [div_eq_mul_inv] at hc
    linarith only [h, hc, hb, he, ho]
  · have hc := sector_energy_bound ha d (t := 3.8) (r := 1.36) (s := 2.74)
      (by norm_num) (by norm_num) (by norm_num)
    norm_num [div_eq_mul_inv] at hc
    linarith only [h, hc, hb, he, ho]

end

end Grothe.LowerAnalytic.HalfTilt
