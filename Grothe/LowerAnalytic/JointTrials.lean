-- Grothe/LowerAnalytic/JointTrials.lean
import Grothe.Lower.JointCover
import Grothe.LowerAnalytic.ClippedProjection

/-!
# Free-scale trials for a unit remote cubic

The row node caps are the same ones used by the pure cubic proof. The
Stein calculations price the original potential at each selected scale.
We keep both real coordinates of the projected quadratic form.
Agent-ID: codex-0ee5, #1344.
-/

set_option warningAsError true

open MeasureTheory Real Grothe.Lower Grothe.Lower.Joint MvPolynomial
open scoped ComplexConjugate

namespace Grothe.LowerAnalytic.Joint

variable {n : ℕ}

theorem trial_facts {a : Trial} (ha : a ∈ trials) :
    a.idx < rowData.length ∧ 0 ≤ (a.sigma : ℝ) := by
  have h := List.all_eq_true.mp checked a ha
  simp only [Trial.valid, Bool.and_eq_true, decide_eq_true_eq] at h
  exact ⟨h.1.1, Rat.cast_nonneg.mpr h.1.2⟩

theorem gates {a : Trial} (ha : a ∈ trials) :
    a.row.E.psdOK = true ∧ (a.row.E.subDiag (-1) ε ε).psdOK = true ∧
    (rowR a.idx).psdOK = true ∧ ((rowR a.idx).subDiag (-1) ε).psdOK = true ∧
    ((rowR a.idx).subDiag ε 0).psdOK = true := by
  have hk := (trial_facts ha).1
  have hmem : a.row ∈ rowData := by
    rw [Trial.row, List.getD_eq_getElem _ _ hk]
    exact List.getElem_mem hk
  have he := List.all_eq_true.mp rowData_gatesOK _ hmem
  simp only [rowGatesOK, Bool.and_eq_true] at he
  have hk' : a.idx < rowGates.length := rowGates_consistent.1 ▸ hk
  have hr := List.all_eq_true.mp rowGates_ok _ (List.getElem_mem hk')
  simp only [Bool.and_eq_true] at hr
  have hR : rowR a.idx = (rowGates[a.idx]).2.2.2 := by
    unfold rowR
    rw [List.getD_eq_getElem _ _ hk']
  rw [hR]
  exact ⟨he.1.1, he.1.2, hr.1.1, hr.1.2, hr.2⟩

/-- This includes the zero-scale trials, as well as a nonzero trial
against a unit direction selected when the remote projection is zero. -/
theorem trial_integral {a : Trial} (ha : a ∈ trials) (hcaps : TailNodeCaps (nuHat (47/2000)))
    {Y : L2G n} (hY : Y ∈ H21 n) (h1 : ‖Y‖ = 1) :
    (∫ y, pot a.row.E (rowR a.idx) a.row.ell a.row.beta (aFib a.row.b1 a.row.b2 a.row.b3)
      (nuHat (47/2000)) ‖(((a.sigma : ℝ) : ℂ) • Y : L2G n) y‖ ∂(stdGaussian (n+n))) ≤
      (a.price : ℝ) + capPad := by
  let r := a.row
  let R := rowR a.idx
  let ν := nuHat (47/2000)
  let Ψ := pot r.E R r.ell r.beta (aFib r.b1 r.b2 r.b3) ν
  obtain ⟨hE,_,hR,_,_⟩ := gates ha
  obtain ⟨A,B,hA,hcirc,hAA,hrep⟩ := law_of_unit_H21 n hY h1
  have hm := gaussian_moments A B hA hAA hcirc
  have hs := steinCut_of_inputs _ hm (gaussian_gramInputs A B hA hAA hcirc)
  have hmean : ∫ y, √(eval y (radU A B)) ∂(stdGaussian (n+n)) ≤ Clipped.meanCap := by
    have hπ : √Real.pi < 2 * (Clipped.meanCap : ℝ) :=
      (Real.sqrt_lt' (by norm_num [Clipped.meanCap])).mpr (by
        norm_num [Clipped.meanCap]
        linarith only [Real.pi_lt_d20])
    linarith only [hπ, first_moment_lt_sqrt_pi_div_two_unit A B hA hAA hcirc]
  have hb := trial_price hm hs hmean ha (Ψ := fun s => Ψ s - capPad)
    (fun hk => capsHold_rowPot ν a.idx hk (hcaps a.idx hk))
  let σ : ℝ := a.sigma
  let q := (σ : ℂ) • Y
  have hσ : 0 ≤ σ := (trial_facts ha).2
  have hscaled : ∀ᵐ y ∂(stdGaussian (n+n)), ‖q y‖ = σ * √(eval y (radU A B)) := by
    filter_upwards [Lp.coeFn_smul (σ : ℂ) Y, hrep] with y hy hy'
    rw [show q = (σ : ℂ) • Y from rfl, hy, Pi.smul_apply, norm_smul,
      Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg hσ, hy']
    congr 1
    rw [← Real.sqrt_sq (norm_nonneg _), Complex.sq_norm, Complex.normSq_mk, radU]
    simp only [map_add, map_mul]
  have hi : Integrable (fun y => Ψ ‖q y‖) (stdGaussian (n+n)) := by
    simpa using integrable_pot_comp (E := r.E) (R := R) (ℓ := r.ell) (β := r.beta)
      (a := aFib r.b1 r.b2 r.b3) (ν := ν) hE hR (Lp.memLp q).aestronglyMeasurable
      ((Lp.memLp q).integrable one_le_two).norm 1 zero_le_one
  have hi' : Integrable (fun y => Ψ (σ * √(eval y (radU A B)))) (stdGaussian (n+n)) :=
    hi.congr (hscaled.mono fun _ hy => congrArg Ψ hy)
  have he := hb.integral (hi'.sub (integrable_const _))
  rw [integral_sub hi' (integrable_const _), integral_const, probReal_univ, one_smul] at he
  change (∫ y, Ψ ‖q y‖ ∂(stdGaussian (n+n))) ≤ _
  rw [integral_congr_ae (hscaled.mono fun _ hy => congrArg Ψ hy)]
  exact sub_le_iff_le_add.mp he

/-- Project the positive form onto the real line through Y. In particular
the imaginary components are among the components discarded here. -/
theorem form_lower (M : Sym3) (h : M.psdOK = true) (Y x y : L2G n) (h1 : ‖Y‖ = 1)
    (u : ℝ) :
    let a := (inner ℂ Y x).re
    let b := (inner ℂ Y y).re
    M.m11*u^2 + 2*(M.m12 : ℝ)*u*a + 2*(M.m13 : ℝ)*u*b +
      M.m22*a^2 + 2*(M.m23 : ℝ)*a*b + M.m33*b^2 ≤
        formH3 M ((u : ℂ) • Y) x y := by
  let a := (inner ℂ Y x).re
  let b := (inner ℂ Y y).re
  have hrem := formH3_nonneg M h (0 : L2G n) (x - (a : ℂ) • Y) (y - (b : ℂ) • Y)
  have hxy (z : L2G n) : (inner ℂ z Y).re = (inner ℂ Y z).re := by
    rw [← inner_conj_symm, Complex.conj_re]
  simp only [formH3, inner_zero_left, inner_zero_right, inner_sub_left, inner_sub_right,
    inner_smul_left, inner_smul_right, Complex.conj_ofReal, Complex.sub_re, Complex.re_ofReal_mul,
    hxy x, hxy y, Complex.zero_re, re_inner_self, h1, a, b] at hrem ⊢
  linear_combination hrem

end Grothe.LowerAnalytic.Joint
