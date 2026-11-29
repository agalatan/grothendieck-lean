import Grothe.LowerAnalytic.RealChaos3Contractions
import Grothe.LowerAnalytic.RealChaos3Brackets
import Mathlib.Analysis.SpecialFunctions.Gaussian.GaussianIntegral
import Mathlib.MeasureTheory.Integral.IntegralEqImproper
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.MeasureTheory.Integral.IntervalIntegral.IntegrationByParts

/-!
# Oscillation-Preserving Two-Step Ornstein–Uhlenbeck Kernel Identity on `V₃(ℝᵈ)`

Establishes the exact singularity-free two-step Stein–Ornstein–Uhlenbeck Gaussian scale-mixture
representation of `∫ |F| dγ` for unit-variance `Chaos3 F` (`gaussE d (F * F) = 1`), using only
the polynomial variable `z ∈ (0, 1)` (`θ = z⁶`) so that zero fractional `Real.rpow` powers or
Leibniz integral-differentiation theorems are needed:

1. **Kernel positivity (`rcKz5_nonneg`) and square-root exponential majorant
   (`one_sub_exp_neg_le_sqrt`):**
   `0 ≤ rcKz5 k l z` on `z ∈ (0, 1]` for `l ∈ {4, 6, 8}`, and
   `1 - exp(-u) ≤ (16 / 25) * √u` for all `u ≥ 0` (certified via `decide +kernel`).
2. **Quartic-growth Stein–Ornstein–Uhlenbeck resolvent (`Chaos3.stein_ouL_resolvent_quartic`):**
   for `Q` in the `k`-th Wiener chaos (`IsChaosOf k Q`) and `C²` test `h` of at most quartic growth,
   `E[(h''(F) - F h'(F) + (k/3) h(F)) Q] = -(1/3) E[h''(F) (Γ(F, F) - 3) Q]`.
3. **Master two-step cumulant identity (`Chaos3.abs_first_moment_two_step_eq`):**
   `∫ |F| dγ = c (1 - s/24 + κ₆/240) - (1/27) ∑_{k ∈ {2,4}} ∑_{l ∈ {0,2,4,6,8}}`
   `E[g̃_{k,l}(F) U W_{k,l}]`
   where `g̃_{k,l} = rcGklTilde k l` is the centered Gaussian scale-mixture kernel.

Agent-ID: gemini-fc45
-/

set_option warningAsError true

open Filter MeasureTheory MvPolynomial Real Set Grothe.Lower
open scoped Topology

namespace Grothe.LowerAnalytic

/-! ### Part 1: Certified Degree-13 Polynomial for `1 - exp(-u) ≤ (16 / 25) * √u` -/

private def expSqrtPoly13 : List Int :=
  [72634054790231359488, -177329235327713280000, 0, 216466351718400000000,
   0, -176160768000000000000, 0, 107520000000000000000,
   0, -52500000000000000000, 0, 21362304687500000000,
   0, -7450580596923828125]

private lemma expSqrtPoly13_ok :
    segOK 13 0 1 (.split .leaf (.split .leaf .leaf)) expSqrtPoly13 = true := by
  decide +kernel

noncomputable section

private lemma abs_sub_le_add (a b : ℝ) : |a - b| ≤ |a| + |b| := by
  rw [sub_eq_add_neg]
  exact (abs_add_le a (-b)).trans_eq (by rw [abs_neg])

@[fun_prop]
private lemma measurable_eval_poly {d : ℕ} (P : MvPolynomial (Fin d) ℝ) :
    Measurable (fun x : Fin d → ℝ ↦ eval x P) :=
  (continuous_eval P).measurable

/-! ### Part 2: Kernel Definitions, `rcKz5_nonneg`, and Exponential Taylor Bounds -/

/-- Gaussian first-absolute-moment constant `c = √(2 / π)`. -/
def rcC : ℝ := √(2 / Real.pi)

lemma rcC_pos : 0 < rcC := by
  unfold rcC
  exact Real.sqrt_pos.mpr (div_pos zero_lt_two Real.pi_pos)

/-- Polynomial-Laurent kernel `6 z⁵ K_{k/3, l/3}(z⁶)` for `(k, l) ∈ {2, 4} × {0, 2, 4, 6, 8}`. -/
def rcKz5 (k l : ℕ) (z : ℝ) : ℝ :=
  let al : ℝ := (k : ℝ) / 3
  let be : ℝ := (l : ℝ) / 3
  let d : ℝ := be + 2 - al
  let c_be : ℝ := 6 * ((be ^ 2 - 1) / (be + 4)) / d
  let c_al : ℝ := -6 * ((1 - al) * (3 - al) / (al + 2)) / d
  let c_2 : ℝ := 90 / ((be + 4) * (al + 2))
  let t_be : ℝ := if l ≤ 5 then c_be * z ^ (5 - l) else c_be / z ^ (l - 5)
  t_be + c_al * z ^ (11 - k) + c_2 * z ^ 17

/-- Singularity-free centered two-step Ornstein–Uhlenbeck scale-mixture kernel `g̃_{k,l}(y)`. -/
def rcGklTilde (k l : ℕ) (y : ℝ) : ℝ :=
  if l ≤ 4 then
    9 * rcC / (2 * (6 - (l : ℝ)) * (12 - (k : ℝ)))
      - (rcC / 2) * ∫ z in (0 : ℝ)..1,
          (rcKz5 k l z / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))
  else
    (rcC / 2) * ∫ z in (0 : ℝ)..1,
      (rcKz5 k l z / √(1 - z ^ 6)) * (1 - Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))))

/-- Strict/non-strict positivity of `rcKz5 k l z` on `z ∈ (0, 1]` for `l ∈ {4, 6, 8}`. -/
theorem rcKz5_nonneg {k l : ℕ} (hk : k = 2 ∨ k = 4) (hl : l = 4 ∨ l = 6 ∨ l = 8)
    {z : ℝ} (hz0 : 0 < z) (hz1 : z ≤ 1) :
    0 ≤ rcKz5 k l z := by
  rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl
  · have hsq : 0 ≤ 21 * (1 - z ^ 8) ^ 2 + 384 * z ^ 16 := by positivity
    have heq : rcKz5 2 4 z = z * ((21 * (1 - z ^ 8) ^ 2 + 384 * z ^ 16) / 64) := by
      unfold rcKz5; norm_num; ring
    rw [heq]; positivity
  · have hz10 : z ^ 10 ≤ 1 := pow_le_one₀ hz0.le hz1
    have hnum : 0 ≤ (9 / 10 : ℝ) - (21 / 40) * z ^ 10 + (45 / 8) * z ^ 18 := by
      have : 0 ≤ z ^ 18 := pow_nonneg hz0.le 18
      linarith
    have heq : rcKz5 2 6 z = ((9 / 10 : ℝ) - (21 / 40) * z ^ 10 + (45 / 8) * z ^ 18) / z := by
      unfold rcKz5; norm_num; field_simp [hz0.ne']; ring
    rw [heq]; exact div_nonneg hnum hz0.le
  · have hz12 : z ^ 12 ≤ 1 := pow_le_one₀ hz0.le hz1
    have hnum : 0 ≤ (11 / 8 : ℝ) - (7 / 16) * z ^ 12 + (81 / 16) * z ^ 20 := by
      have : 0 ≤ z ^ 20 := pow_nonneg hz0.le 20
      linarith
    have heq : rcKz5 2 8 z
        = ((11 / 8 : ℝ) - (7 / 16) * z ^ 12 + (81 / 16) * z ^ 20) / z ^ 3 := by
      unfold rcKz5; norm_num; field_simp [hz0.ne']; ring
    rw [heq]; exact div_nonneg hnum (pow_nonneg hz0.le 3)
  · have heq : rcKz5 4 4 z = (7 / 16 : ℝ) * z + (1 / 2) * z ^ 7 + (81 / 16) * z ^ 17 := by
      unfold rcKz5; norm_num
    rw [heq]; positivity
  · have heq : rcKz5 4 6 z = (9 / 8 : ℝ) / z + (3 / 8) * z ^ 7 + (9 / 2) * z ^ 17 := by
      unfold rcKz5; norm_num
    rw [heq]; positivity
  · have heq : rcKz5 4 8 z = (33 / 20 : ℝ) / z ^ 3 + (3 / 10) * z ^ 7 + (81 / 20) * z ^ 17 := by
      unfold rcKz5; norm_num
    rw [heq]; positivity

/-- Alternating Taylor remainder `(-1)^m * (exp(-u) - ∑_{j < m} (-u)^j / j!) ≥ 0` for `u ≥ 0`. -/
private def altExpRem (m : ℕ) (u : ℝ) : ℝ :=
  (-1 : ℝ) ^ m * (Real.exp (-u) - ∑ j ∈ Finset.range m, (-u) ^ j / (j.factorial : ℝ))

private lemma hasDerivAt_altExpRem (m : ℕ) (u : ℝ) :
    HasDerivAt (altExpRem (m + 1)) (altExpRem m u) u := by
  unfold altExpRem
  have hexp : HasDerivAt (fun t : ℝ ↦ Real.exp (-t)) (-Real.exp (-u)) u :=
    ((hasDerivAt_id' u).fun_neg).exp.congr_deriv (by ring)
  have hterm : ∀ j : ℕ, HasDerivAt (fun t : ℝ ↦ (-t) ^ j / (j.factorial : ℝ))
      ((if j = 0 then 0 else -((-u) ^ (j - 1) / ((j - 1).factorial : ℝ)))) u := fun j ↦ by
    cases j with
    | zero =>
      simpa using hasDerivAt_const u (1 : ℝ)
    | succ i =>
      have hp : HasDerivAt (fun t : ℝ ↦ (-t) ^ (i + 1))
          (-((i + 1 : ℝ) * (-u) ^ i)) u := by
        have h1 := (hasDerivAt_pow (i + 1) (-u)).comp u (hasDerivAt_id' u).neg
        exact h1.congr_deriv (by push_cast; ring)
      have hd := hp.div_const ((i + 1).factorial : ℝ)
      refine hd.congr_deriv ?_
      have hfac : ((i + 1).factorial : ℝ) = (i + 1 : ℝ) * (i.factorial : ℝ) := by
        rw [Nat.factorial_succ]; push_cast; ring
      have hi_ne : (i + 1 : ℝ) ≠ 0 := by positivity
      simp only [Nat.add_eq_zero_iff, one_ne_zero, and_false, ↓reduceIte, Nat.add_sub_cancel]
      rw [hfac]
      field_simp [hi_ne, (Nat.cast_ne_zero.mpr (Nat.factorial_ne_zero i))]
  have hsum : HasDerivAt (fun t : ℝ ↦ ∑ j ∈ Finset.range (m + 1), (-t) ^ j / (j.factorial : ℝ))
      (∑ j ∈ Finset.range (m + 1),
        if j = 0 then (0 : ℝ) else -((-u) ^ (j - 1) / ((j - 1).factorial : ℝ))) u :=
    HasDerivAt.fun_sum fun j _ ↦ hterm j
  have hsum_eq : (∑ j ∈ Finset.range (m + 1),
      if j = 0 then (0 : ℝ) else -((-u) ^ (j - 1) / ((j - 1).factorial : ℝ)))
        = -(∑ i ∈ Finset.range m, (-u) ^ i / (i.factorial : ℝ)) := by
    rw [Finset.sum_range_succ']
    simp [Finset.sum_neg_distrib]
  have hd := (hexp.fun_sub hsum).const_mul ((-1 : ℝ) ^ (m + 1))
  refine hd.congr_deriv ?_
  rw [hsum_eq, pow_succ]
  ring

private lemma continuous_altExpRem (m : ℕ) : Continuous (altExpRem m) := by
  unfold altExpRem; fun_prop

private lemma altExpRem_nonneg : ∀ (m : ℕ) {u : ℝ}, 0 ≤ u → 0 ≤ altExpRem m u
  | 0, u, _ => by simp [altExpRem, (Real.exp_pos (-u)).le]
  | m + 1, u, hu => by
    have h0 : altExpRem (m + 1) 0 = 0 := by
      simp [altExpRem, Finset.sum_range_succ']
    have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt
      (f := altExpRem (m + 1)) (f' := altExpRem m) (a := 0) (b := u)
      (fun t _ ↦ hasDerivAt_altExpRem m t)
      ((continuous_altExpRem m).intervalIntegrable 0 u)
    rw [h0, sub_zero] at hftc
    rw [← hftc]
    exact intervalIntegral.integral_nonneg hu fun t ht ↦ altExpRem_nonneg m ht.1

private lemma exp_neg_taylor_bounds {u : ℝ} (hu : 0 ≤ u) :
    (0 ≤ 1 - Real.exp (-u) ∧ 1 - Real.exp (-u) ≤ u) ∧
    (0 ≤ Real.exp (-u) - (1 - u) ∧ Real.exp (-u) - (1 - u) ≤ u ^ 2 / 2) ∧
    (0 ≤ 1 - u + u ^ 2 / 2 - Real.exp (-u) ∧
      1 - u + u ^ 2 / 2 - Real.exp (-u) ≤ u ^ 3 / 6) := by
  have h1 : 0 ≤ 1 - Real.exp (-u) :=
    sub_nonneg.mpr (Real.exp_le_one_iff.mpr (neg_nonpos.mpr hu))
  have h2 := altExpRem_nonneg 2 hu
  have h3 := altExpRem_nonneg 3 hu
  have h4 := altExpRem_nonneg 4 hu
  simp only [altExpRem, Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty,
    Nat.factorial] at h2 h3 h4
  norm_num at h2 h3 h4
  exact ⟨⟨h1, by linarith⟩, ⟨by linarith, by linarith⟩, ⟨by linarith, by linarith⟩⟩

private lemma mul_exp_neg_bounds {u : ℝ} (hu : 0 ≤ u) :
    u * Real.exp (-u) ≤ 1 ∧ u ^ 2 * Real.exp (-u) ≤ 2 := by
  have hquad : 1 + u + u ^ 2 / 2 ≤ Real.exp u := Real.quadratic_le_exp_of_nonneg hu
  have hexp_pos : 0 < Real.exp (-u) := Real.exp_pos (-u)
  have hprod : Real.exp u * Real.exp (-u) = 1 := by
    rw [← Real.exp_add, add_neg_cancel, Real.exp_zero]
  have hm := mul_le_mul_of_nonneg_right hquad hexp_pos.le
  rw [hprod] at hm
  have hu_nn : 0 ≤ u * Real.exp (-u) := mul_nonneg hu hexp_pos.le
  have hu2_nn : 0 ≤ (u ^ 2 / 2) * Real.exp (-u) := mul_nonneg (by positivity) hexp_pos.le
  constructor <;> linarith

/-- **Certified square-root exponential bound:** `1 - exp(-u) ≤ (16 / 25) * √u` for all `u ≥ 0`. -/
theorem one_sub_exp_neg_le_sqrt {u : ℝ} (hu : 0 ≤ u) :
    1 - Real.exp (-u) ≤ (16 / 25 : ℝ) * √u := by
  set t := √u
  have ht0 : 0 ≤ t := Real.sqrt_nonneg u
  have ht2 : t ^ 2 = u := Real.sq_sqrt hu
  by_cases hle : t ≤ 25 / 16
  · let x := (16 / 25 : ℝ) * t
    have hx0 : 0 ≤ x := by positivity
    have hx1 : x ≤ 1 := by dsimp only [x]; linarith
    have htx : t = (25 / 16 : ℝ) * x := by dsimp only [x]; ring
    have hbern := segOK_sound Nat.zero_lt_one expSqrtPoly13_ok (x := x)
      (by norm_num; exact hx0) (by norm_num; exact hx1)
    have hev : evalInt expSqrtPoly13 x
        = (113490710609736499200 : ℝ) * ((16 / 25 : ℝ) - t + t ^ 3 / 2 - t ^ 5 / 6
            + t ^ 7 / 24 - t ^ 9 / 120 + t ^ 11 / 720 - t ^ 13 / 5040) := by
      simp only [expSqrtPoly13, evalInt_cons, evalInt_nil, htx]
      ring
    rw [hev] at hbern
    have hp_nn : 0 ≤ (16 / 25 : ℝ) - t + t ^ 3 / 2 - t ^ 5 / 6
        + t ^ 7 / 24 - t ^ 9 / 120 + t ^ 11 / 720 - t ^ 13 / 5040 := by
      linarith
    have h8 := altExpRem_nonneg 8 hu
    simp only [altExpRem, Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty,
      Nat.factorial] at h8
    norm_num at h8
    rw [← ht2] at h8 ⊢
    have hmul := mul_nonneg ht0 hp_nn
    have hcomb : (1 - (1 + -t ^ 2 + (t ^ 2) ^ 2 / 2 + (-t ^ 2) ^ 3 / 6
          + (t ^ 2) ^ 4 / 24 + (-t ^ 2) ^ 5 / 120 + (t ^ 2) ^ 6 / 720
          + (-t ^ 2) ^ 7 / 5040))
        + t * ((16 / 25 : ℝ) - t + t ^ 3 / 2 - t ^ 5 / 6
          + t ^ 7 / 24 - t ^ 9 / 120 + t ^ 11 / 720 - t ^ 13 / 5040)
        = (16 / 25 : ℝ) * t := by ring
    linarith
  · have ht_gt : (25 / 16 : ℝ) < t := lt_of_not_ge hle
    have hexp_pos : 0 < Real.exp (-u) := Real.exp_pos (-u)
    linarith

/-! ### Part 3: Integrability of `(√(1 - z⁶))⁻¹` and Endpoint Algebra on `z ∈ [0, 1]` -/

lemma one_sub_z_le_one_sub_z6 {z : ℝ} (hz0 : 0 ≤ z) (hz1 : z ≤ 1) :
    1 - z ≤ 1 - z ^ 6 := by
  have hfac : (1 - z ^ 6) - (1 - z)
      = (1 - z) * (z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5) := by ring
  have hnn : 0 ≤ (1 - z) * (z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5) :=
    mul_nonneg (sub_nonneg.mpr hz1) (by positivity)
  linarith

lemma one_sub_z6_pos {z : ℝ} (hz0 : 0 ≤ z) (hz1 : z < 1) : 0 < 1 - z ^ 6 :=
  lt_of_lt_of_le (sub_pos.mpr hz1) (one_sub_z_le_one_sub_z6 hz0 hz1.le)

private lemma sqrt_z6_pows {s p : ℝ} (hs2 : s ^ 2 = p) :
    s ^ 3 = p * s ∧ s ^ 4 = p ^ 2 ∧ s ^ 5 = p ^ 2 * s ∧
      s ^ 6 = p ^ 3 ∧ s ^ 7 = p ^ 3 * s ∧ s ^ 8 = p ^ 4 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · rw [show 3 = 2 + 1 from rfl, pow_add, pow_one, hs2]
  · rw [show 4 = 2 * 2 from rfl, pow_mul, hs2]
  · rw [show 5 = 2 * 2 + 1 from rfl, pow_add, pow_mul, pow_one, hs2]
  · rw [show 6 = 2 * 3 from rfl, pow_mul, hs2]
  · rw [show 7 = 2 * 3 + 1 from rfl, pow_add, pow_mul, pow_one, hs2]
  · rw [show 8 = 2 * 4 from rfl, pow_mul, hs2]

private lemma hasDerivAt_sqrt_one_sub_z6 {z : ℝ} (hz0 : 0 ≤ z) (hz1 : z < 1) :
    HasDerivAt (fun t : ℝ ↦ √(1 - t ^ 6)) (-(3 * z ^ 5 / √(1 - z ^ 6))) z := by
  have hp : 0 < 1 - z ^ 6 := one_sub_z6_pos hz0 hz1
  have hs : √(1 - z ^ 6) ≠ 0 := (Real.sqrt_pos.mpr hp).ne'
  refine (((hasDerivAt_pow 6 z).const_sub 1).sqrt hp.ne').congr_deriv ?_
  push_cast; field_simp [hs]; ring

private lemma hasDerivAt_exp_z6 {z : ℝ} (hz0 : 0 ≤ z) (hz1 : z < 1) (y : ℝ) :
    HasDerivAt (fun t : ℝ ↦ Real.exp (-(t ^ 6 * y ^ 2 / (2 * (1 - t ^ 6)))))
      (-(3 * z ^ 5 * y ^ 2 / (1 - z ^ 6) ^ 2)
        * Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))) z := by
  have hp : 0 < 1 - z ^ 6 := one_sub_z6_pos hz0 hz1
  have hn : HasDerivAt (fun t : ℝ ↦ t ^ 6 * y ^ 2) (6 * z ^ 5 * y ^ 2) z :=
    ((hasDerivAt_pow 6 z).mul_const (y ^ 2)).congr_deriv (by push_cast; ring)
  have hd : HasDerivAt (fun t : ℝ ↦ 2 * (1 - t ^ 6)) (-(12 * z ^ 5)) z :=
    (((hasDerivAt_pow 6 z).const_sub 1).const_mul 2).congr_deriv (by push_cast; ring)
  have hq : HasDerivAt (fun t : ℝ ↦ -(t ^ 6 * y ^ 2 / (2 * (1 - t ^ 6))))
      (-(3 * z ^ 5 * y ^ 2 / (1 - z ^ 6) ^ 2)) z :=
    ((hn.fun_div hd (by positivity)).fun_neg).congr_deriv (by field_simp [hp.ne']; ring)
  exact hq.exp.congr_deriv (mul_comm _ _)

lemma integrableOn_inv_sqrt_one_sub_z :
    IntegrableOn (fun z : ℝ ↦ (√(1 - z))⁻¹) (Ioc 0 1) := by
  refine intervalIntegral.integrableOn_deriv_of_nonneg (g := fun z : ℝ ↦ -2 * √(1 - z)) ?_ ?_ ?_
  · fun_prop
  · intro z hz
    have hpos : 0 < 1 - z := sub_pos.mpr hz.2
    have hd := (((hasDerivAt_id' z).const_sub 1).sqrt hpos.ne').const_mul (-2 : ℝ)
    refine hd.congr_deriv ?_
    have hs : √(1 - z) ≠ 0 := (Real.sqrt_pos.mpr hpos).ne'
    field_simp [hs]
  · intro z _
    positivity

theorem intervalIntegrable_inv_sqrt_one_sub_z6 {a b : ℝ}
    (ha : 0 ≤ a) (hab : a ≤ b) (hb : b ≤ 1) :
    IntervalIntegrable (fun z : ℝ ↦ (√(1 - z ^ 6))⁻¹) volume a b := by
  rw [intervalIntegrable_iff_integrableOn_Ioc_of_le hab]
  have hsub : Ioc a b ⊆ Ioc 0 1 := fun z hz ↦ ⟨ha.trans_lt hz.1, hz.2.trans hb⟩
  refine (integrableOn_inv_sqrt_one_sub_z.mono_set hsub).mono'
    (by fun_prop) ?_
  filter_upwards [ae_restrict_mem measurableSet_Ioc] with z hz
  have hz0 : 0 ≤ z := ha.trans hz.1.le
  have hz1 : z ≤ 1 := hz.2.trans hb
  rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
  rcases eq_or_lt_of_le hz1 with rfl | hlt
  · simp
  · have hp : 0 < √(1 - z) := Real.sqrt_pos.mpr (sub_pos.mpr hlt)
    exact inv_anti₀ hp (Real.sqrt_le_sqrt (one_sub_z_le_one_sub_z6 hz0 hz1))

lemma pow_sub_one_sub_linear_bounds : ∀ (n : ℕ) {z : ℝ}, 0 ≤ z → z ≤ 1 →
    0 ≤ z ^ n - 1 - (n : ℝ) * (z - 1) ∧
      z ^ n - 1 - (n : ℝ) * (z - 1) ≤ (n : ℝ) ^ 2 * (1 - z) ^ 2
  | 0, z, _, _ => by simp
  | n + 1, z, hz0, hz1 => by
    obtain ⟨ih0, ih1⟩ := pow_sub_one_sub_linear_bounds n hz0 hz1
    have hrec : z ^ (n + 1) - 1 - ((n + 1 : ℕ) : ℝ) * (z - 1)
        = z * (z ^ n - 1 - (n : ℝ) * (z - 1)) + (n : ℝ) * (1 - z) ^ 2 := by
      push_cast; ring
    rw [hrec]
    constructor
    · exact add_nonneg (mul_nonneg hz0 ih0) (by positivity)
    · have hm : z * (z ^ n - 1 - (n : ℝ) * (z - 1)) ≤ 1 * ((n : ℝ) ^ 2 * (1 - z) ^ 2) :=
        mul_le_mul hz1 ih1 ih0 zero_le_one
      have hn_nn : (0 : ℝ) ≤ n := Nat.cast_nonneg n
      push_cast
      nlinarith only [hm, sq_nonneg (1 - z), mul_nonneg hn_nn (sq_nonneg (1 - z))]

private lemma inv_sqrt_taylor_bounds {w : ℝ} (hw0 : 0 ≤ w) (hw1 : w ≤ 1 / 64) :
    |(√(1 - w))⁻¹ - (1 + w / 2 + 3 * w ^ 2 / 8)| ≤ w ^ 3 ∧
    |(√(1 - w) ^ 3)⁻¹ - (1 + 3 * w / 2)| ≤ 6 * w ^ 2 ∧
    |(√(1 - w) ^ 5)⁻¹ - 1| ≤ 10 * w := by
  set s := √(1 - w)
  have h1w_pos : 0 < 1 - w := by linarith
  have hs_pos : 0 < s := Real.sqrt_pos.mpr h1w_pos
  have hs_sq : s ^ 2 = 1 - w := Real.sq_sqrt h1w_pos.le
  have hs_le1 : s ≤ 1 := by
    rw [← Real.sqrt_one]; exact Real.sqrt_le_sqrt (by linarith)
  refine ⟨?_, ?_, ?_⟩
  · set b := 1 + w / 2 + 3 * w ^ 2 / 8
    have hb_ge1 : 1 ≤ b := by simp only [b]; nlinarith
    have hsum_ge1 : 1 ≤ s⁻¹ + b := by
      have : 0 < s⁻¹ := inv_pos.mpr hs_pos
      linarith
    have hdiff : s⁻¹ - b
        = (w ^ 3 * (5 / 8 + (15 / 64) * w + (9 / 64) * w ^ 2))
            / ((1 - w) * (s⁻¹ + b)) := by
      have h1 : (s⁻¹ - b) * (s⁻¹ + b) = (1 - (1 - w) * b ^ 2) / (1 - w) := by
        have hsq : (s⁻¹) ^ 2 = (1 - w)⁻¹ := by rw [inv_pow, hs_sq]
        calc
          (s⁻¹ - b) * (s⁻¹ + b) = (s⁻¹) ^ 2 - b ^ 2 := by ring
          _ = (1 - w)⁻¹ - b ^ 2 := by rw [hsq]
          _ = (1 - (1 - w) * b ^ 2) / (1 - w) := by field_simp [h1w_pos.ne']
      have h2 : 1 - (1 - w) * b ^ 2 = w ^ 3 * (5 / 8 + (15 / 64) * w + (9 / 64) * w ^ 2) := by
        simp only [b]; ring
      have hden : s⁻¹ + b ≠ 0 := by linarith
      calc
        s⁻¹ - b = ((s⁻¹ - b) * (s⁻¹ + b)) / (s⁻¹ + b) := (mul_div_cancel_right₀ _ hden).symm
        _ = (w ^ 3 * (5 / 8 + (15 / 64) * w + (9 / 64) * w ^ 2))
              / ((1 - w) * (s⁻¹ + b)) := by rw [h1, h2, div_div]
    rw [hdiff, abs_div, abs_mul, abs_pow, abs_of_nonneg hw0]
    have hnum : |5 / 8 + (15 / 64) * w + (9 / 64) * w ^ 2| ≤ 3 / 4 := by
      rw [abs_le]; constructor <;> nlinarith
    have hden : 3 / 4 ≤ |(1 - w) * (s⁻¹ + b)| := by
      rw [abs_of_pos (by positivity)]
      nlinarith
    have hdiv : |5 / 8 + (15 / 64) * w + (9 / 64) * w ^ 2| / |(1 - w) * (s⁻¹ + b)| ≤ 1 :=
      (div_le_one (by linarith)).mpr (hnum.trans hden)
    calc
      w ^ 3 * |5 / 8 + (15 / 64) * w + (9 / 64) * w ^ 2| / |(1 - w) * (s⁻¹ + b)|
        = w ^ 3 * (|5 / 8 + (15 / 64) * w + (9 / 64) * w ^ 2| / |(1 - w) * (s⁻¹ + b)|) :=
          mul_div_assoc _ _ _
      _ ≤ w ^ 3 * 1 := mul_le_mul_of_nonneg_left hdiv (pow_nonneg hw0 3)
      _ = w ^ 3 := mul_one _
  · set b := 1 + 3 * w / 2
    have hsum_pos : 1 ≤ (s ^ 3)⁻¹ + b := by
      have : 0 < (s ^ 3)⁻¹ := by positivity
      simp only [b]; linarith
    have hs6 : (s ^ 3) ^ 2 = (1 - w) ^ 3 := by
      calc (s ^ 3) ^ 2 = (s ^ 2) ^ 3 := by ring
        _ = (1 - w) ^ 3 := by rw [hs_sq]
    have hdiff : (s ^ 3)⁻¹ - b
        = (w ^ 2 * (15 / 4 - (5 / 4) * w - (15 / 4) * w ^ 2 + (9 / 4) * w ^ 3))
            / ((1 - w) ^ 3 * ((s ^ 3)⁻¹ + b)) := by
      have h1 : ((s ^ 3)⁻¹ - b) * ((s ^ 3)⁻¹ + b) = (1 - (1 - w) ^ 3 * b ^ 2) / (1 - w) ^ 3 := by
        have hsq : ((s ^ 3)⁻¹) ^ 2 = ((1 - w) ^ 3)⁻¹ := by rw [inv_pow, hs6]
        calc
          ((s ^ 3)⁻¹ - b) * ((s ^ 3)⁻¹ + b) = ((s ^ 3)⁻¹) ^ 2 - b ^ 2 := by ring
          _ = ((1 - w) ^ 3)⁻¹ - b ^ 2 := by rw [hsq]
          _ = (1 - (1 - w) ^ 3 * b ^ 2) / (1 - w) ^ 3 := by field_simp [(pow_pos h1w_pos 3).ne']
      have h2 : 1 - (1 - w) ^ 3 * b ^ 2
          = w ^ 2 * (15 / 4 - (5 / 4) * w - (15 / 4) * w ^ 2 + (9 / 4) * w ^ 3) := by
        simp only [b]; ring
      have hden : (s ^ 3)⁻¹ + b ≠ 0 := by linarith
      calc
        (s ^ 3)⁻¹ - b = (((s ^ 3)⁻¹ - b) * ((s ^ 3)⁻¹ + b)) / ((s ^ 3)⁻¹ + b) :=
          (mul_div_cancel_right₀ _ hden).symm
        _ = (w ^ 2 * (15 / 4 - (5 / 4) * w - (15 / 4) * w ^ 2 + (9 / 4) * w ^ 3))
              / ((1 - w) ^ 3 * ((s ^ 3)⁻¹ + b)) := by rw [h1, h2, div_div]
    rw [hdiff, abs_div, abs_mul, abs_pow, abs_of_nonneg hw0]
    have hnum : |15 / 4 - (5 / 4) * w - (15 / 4) * w ^ 2 + (9 / 4) * w ^ 3| ≤ 4 := by
      rw [abs_le]; constructor <;> nlinarith [pow_nonneg hw0 3]
    have h1w3 : (3 / 4 : ℝ) ≤ (1 - w) ^ 3 := by nlinarith [sq_nonneg w]
    have hden : 3 / 4 ≤ |(1 - w) ^ 3 * ((s ^ 3)⁻¹ + b)| := by
      rw [abs_of_pos (by positivity)]
      nlinarith
    have hdiv : |15 / 4 - (5 / 4) * w - (15 / 4) * w ^ 2 + (9 / 4) * w ^ 3|
        / |(1 - w) ^ 3 * ((s ^ 3)⁻¹ + b)| ≤ 6 := by
      rw [div_le_iff₀ (by linarith)]
      linarith
    rw [mul_div_assoc]
    nlinarith [mul_le_mul_of_nonneg_left hdiv (sq_nonneg w)]
  · have hsum_pos : 1 ≤ (s ^ 5)⁻¹ + 1 := by
      have : 0 < (s ^ 5)⁻¹ := by positivity
      linarith
    have hs10 : (s ^ 5) ^ 2 = (1 - w) ^ 5 := by
      calc (s ^ 5) ^ 2 = (s ^ 2) ^ 5 := by ring
        _ = (1 - w) ^ 5 := by rw [hs_sq]
    have hdiff : (s ^ 5)⁻¹ - 1
        = (w * (5 - 10 * w + 10 * w ^ 2 - 5 * w ^ 3 + w ^ 4))
            / ((1 - w) ^ 5 * ((s ^ 5)⁻¹ + 1)) := by
      have h1 : ((s ^ 5)⁻¹ - 1) * ((s ^ 5)⁻¹ + 1) = (1 - (1 - w) ^ 5) / (1 - w) ^ 5 := by
        have hsq : ((s ^ 5)⁻¹) ^ 2 = ((1 - w) ^ 5)⁻¹ := by rw [inv_pow, hs10]
        calc
          ((s ^ 5)⁻¹ - 1) * ((s ^ 5)⁻¹ + 1) = ((s ^ 5)⁻¹) ^ 2 - 1 := by ring
          _ = ((1 - w) ^ 5)⁻¹ - 1 := by rw [hsq]
          _ = (1 - (1 - w) ^ 5) / (1 - w) ^ 5 := by field_simp [(pow_pos h1w_pos 5).ne']
      have h2 : 1 - (1 - w) ^ 5 = w * (5 - 10 * w + 10 * w ^ 2 - 5 * w ^ 3 + w ^ 4) := by ring
      have hden : (s ^ 5)⁻¹ + 1 ≠ 0 := by linarith
      calc
        (s ^ 5)⁻¹ - 1 = (((s ^ 5)⁻¹ - 1) * ((s ^ 5)⁻¹ + 1)) / ((s ^ 5)⁻¹ + 1) :=
          (mul_div_cancel_right₀ _ hden).symm
        _ = (w * (5 - 10 * w + 10 * w ^ 2 - 5 * w ^ 3 + w ^ 4))
              / ((1 - w) ^ 5 * ((s ^ 5)⁻¹ + 1)) := by rw [h1, h2, div_div]
    rw [hdiff, abs_div, abs_mul, abs_of_nonneg hw0]
    have hnum : |5 - 10 * w + 10 * w ^ 2 - 5 * w ^ 3 + w ^ 4| ≤ 6 := by
      rw [abs_le]
      have hw3 : w ^ 3 ≤ w ^ 2 := by nlinarith [sq_nonneg w]
      have hw4 : w ^ 4 ≤ w ^ 2 := by nlinarith [sq_nonneg w, sq_nonneg (w ^ 2)]
      constructor <;> nlinarith [sq_nonneg w, pow_nonneg hw0 4]
    have h1w5 : (3 / 4 : ℝ) ≤ (1 - w) ^ 5 := by
      have h1 : (1 - 5 * w : ℝ) ≤ (1 - w) ^ 5 := by
        have : (1 - w) ^ 5 - (1 - 5 * w) = w ^ 2 * (10 - 10 * w + 5 * w ^ 2 - w ^ 3) := by ring
        have hw3 : w ^ 3 ≤ 1 := by nlinarith [sq_nonneg w]
        nlinarith [sq_nonneg w]
      linarith
    have hden : 3 / 4 ≤ |(1 - w) ^ 5 * ((s ^ 5)⁻¹ + 1)| := by
      rw [abs_of_pos (by positivity)]
      nlinarith
    have hdiv : |5 - 10 * w + 10 * w ^ 2 - 5 * w ^ 3 + w ^ 4|
        / |(1 - w) ^ 5 * ((s ^ 5)⁻¹ + 1)| ≤ 10 := by
      rw [div_le_iff₀ (by linarith)]
      linarith
    rw [mul_div_assoc]
    nlinarith [mul_le_mul_of_nonneg_left hdiv hw0]

/-! ### Part 4: Quartic-Growth Multidimensional Stein–OU Resolvent Lemma -/

lemma integrable_comp_mul_eval_poly6 {d : ℕ} (F P : MvPolynomial (Fin d) ℝ) {u : ℝ → ℝ}
    (hu : Continuous u) {M : ℝ} (hM : 0 ≤ M)
    (hgrow : ∀ y : ℝ, |u y| ≤ M * (1 + y ^ 6)) :
    Integrable (fun x ↦ u (eval x F) * eval x P) (stdGaussian d) := by
  refine integrable_of_abs_le_eval
    ((hu.comp (continuous_eval F)).mul (continuous_eval P)).aestronglyMeasurable
    (C M * (1 + F ^ 6) * (1 + P * P)) fun x ↦ ?_
  have h1 : |u (eval x F)| ≤ M * (1 + eval x F ^ 6) := hgrow (eval x F)
  have h2 : |eval x P| ≤ 1 + eval x P ^ 2 := by
    nlinarith [sq_nonneg (|eval x P| - 1), sq_abs (eval x P)]
  rw [abs_mul]
  have hmul := mul_le_mul h1 h2 (abs_nonneg _) (by positivity)
  simpa only [map_mul, map_add, eval_C, map_one, map_pow, sq] using hmul

lemma ouL_comp_ibp_poly6 {d : ℕ} (F V : MvPolynomial (Fin d) ℝ) {h h' : ℝ → ℝ}
    (hh : ∀ y, HasDerivAt h (h' y) y) (hh'_cont : Continuous h')
    {M : ℝ} (hM : 0 ≤ M)
    (h_grow : ∀ y, |h y| ≤ M * (1 + y ^ 6)) (h'_grow : ∀ y, |h' y| ≤ M * (1 + y ^ 6)) :
    ∫ x, (h' (eval x F) * eval x (gam F V) + h (eval x F) * eval x (ouL V)) ∂(stdGaussian d)
      = 0 := by
  have hh_cont : Continuous h := continuous_iff_continuousAt.mpr fun y ↦ (hh y).continuousAt
  have hcoord : ∀ i : Fin d,
      ∫ x, (h' (eval x F) * eval x (pderiv i F * pderiv i V)
        + h (eval x F) * eval x (pderiv i (pderiv i V) - X i * pderiv i V)) ∂(stdGaussian d)
        = 0 := fun i ↦ by
    let Φ : (Fin d → ℝ) → ℝ := fun x ↦ h (eval x F) * eval x (pderiv i V)
    let D : (Fin d → ℝ) → ℝ := fun x ↦
      h' (eval x F) * eval x (pderiv i F) * eval x (pderiv i V)
        + h (eval x F) * eval x (pderiv i (pderiv i V))
    have hΦ : Integrable Φ (stdGaussian d) :=
      integrable_comp_mul_eval_poly6 F (pderiv i V) hh_cont hM h_grow
    have hD1 : Integrable (fun x ↦ h' (eval x F) * eval x (pderiv i F * pderiv i V))
        (stdGaussian d) :=
      integrable_comp_mul_eval_poly6 F (pderiv i F * pderiv i V) hh'_cont hM h'_grow
    have hD2 : Integrable (fun x ↦ h (eval x F) * eval x (pderiv i (pderiv i V)))
        (stdGaussian d) :=
      integrable_comp_mul_eval_poly6 F (pderiv i (pderiv i V)) hh_cont hM h_grow
    have hD : Integrable D (stdGaussian d) := by
      refine (hD1.add hD2).congr (Eventually.of_forall fun x ↦ ?_)
      simp only [D, Pi.add_apply, map_mul]; ring
    have hxΦ : Integrable (fun x ↦ x i * Φ x) (stdGaussian d) := by
      refine (integrable_comp_mul_eval_poly6 F (X i * pderiv i V) hh_cont hM h_grow).congr
        (Eventually.of_forall fun x ↦ ?_)
      simp only [Φ, map_mul, eval_X]; ring
    have hslice : ∀ x, HasDerivAt (fun t ↦ Φ (Function.update x i t)) (D x) (x i) := fun x ↦ by
      have hf : HasDerivAt (fun t ↦ h (eval (Function.update x i t) F))
          (h' (eval (Function.update x i (x i)) F)
            * eval (Function.update x i (x i)) (pderiv i F)) (x i) :=
        (hh _).comp (x i) (hasDerivAt_eval_update F x i (x i))
      have hg := hasDerivAt_eval_update (pderiv i V) x i (x i)
      have hmul := hf.mul hg
      rw [Function.update_eq_self] at hmul
      exact hmul
    have hst := stein_coordinate i Φ D hΦ hD hxΦ hslice
    have hsub : ∫ x, (D x - x i * Φ x) ∂(stdGaussian d) = 0 := by
      rw [integral_sub hD hxΦ, hst, sub_self]
    rw [← hsub]
    refine integral_congr_ae (Eventually.of_forall fun x ↦ ?_)
    simp only [D, Φ, map_mul, map_sub, eval_X]; ring
  have hint_each : ∀ i ∈ (Finset.univ : Finset (Fin d)),
      Integrable (fun x ↦ h' (eval x F) * eval x (pderiv i F * pderiv i V)
        + h (eval x F) * eval x (pderiv i (pderiv i V) - X i * pderiv i V)) (stdGaussian d) :=
    fun i _ ↦ (integrable_comp_mul_eval_poly6 F _ hh'_cont hM h'_grow).add
      (integrable_comp_mul_eval_poly6 F _ hh_cont hM h_grow)
  have heq : (fun x ↦ h' (eval x F) * eval x (gam F V) + h (eval x F) * eval x (ouL V))
      = fun x ↦ ∑ i : Fin d, (h' (eval x F) * eval x (pderiv i F * pderiv i V)
          + h (eval x F) * eval x (pderiv i (pderiv i V) - X i * pderiv i V)) := by
    funext x
    simp only [gam, ouL_apply, map_sum, Finset.mul_sum, Finset.sum_add_distrib]
  rw [heq, integral_finsetSum _ hint_each]
  exact Finset.sum_eq_zero fun i _ ↦ hcoord i

lemma Chaos3.stein_radial_mul_poly6 {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F)
    (Q : MvPolynomial (Fin d) ℝ) {g g' : ℝ → ℝ}
    (hg : ∀ y, HasDerivAt g (g' y) y) (hg'_cont : Continuous g')
    {M : ℝ} (hM : 0 ≤ M)
    (hg_grow : ∀ y, |g y| ≤ M * (1 + y ^ 6)) (hg'_grow : ∀ y, |g' y| ≤ M * (1 + y ^ 6)) :
    ∫ x, (3 * eval x (rcTau F) * g' (eval x F) * eval x Q
      - 3 * eval x F * g (eval x F) * eval x Q
      + g (eval x F) * eval x (gam F Q)) ∂(stdGaussian d) = 0 := by
  have hg_cont : Continuous g := continuous_iff_continuousAt.mpr fun y ↦ (hg y).continuousAt
  have hcoord : ∀ i : Fin d,
      ∫ x, (g' (eval x F) * eval x (pderiv i F * pderiv i F * Q)
        + g (eval x F) * eval x (pderiv i Q * pderiv i F)
        + g (eval x F) * eval x (Q * (pderiv i (pderiv i F) - X i * pderiv i F))) ∂(stdGaussian d)
        = 0 := fun i ↦ by
    let U : (Fin d → ℝ) → ℝ := fun x ↦ g (eval x F) * eval x (Q * pderiv i F)
    let D : (Fin d → ℝ) → ℝ := fun x ↦
      g' (eval x F) * eval x (pderiv i F) * eval x (Q * pderiv i F)
        + g (eval x F) * eval x (pderiv i (Q * pderiv i F))
    have hU : Integrable U (stdGaussian d) :=
      integrable_comp_mul_eval_poly6 F (Q * pderiv i F) hg_cont hM hg_grow
    have hD1 : Integrable (fun x ↦ g' (eval x F) * eval x (pderiv i F * (Q * pderiv i F)))
        (stdGaussian d) :=
      integrable_comp_mul_eval_poly6 F _ hg'_cont hM hg'_grow
    have hD2 : Integrable (fun x ↦ g (eval x F) * eval x (pderiv i (Q * pderiv i F)))
        (stdGaussian d) :=
      integrable_comp_mul_eval_poly6 F _ hg_cont hM hg_grow
    have hD : Integrable D (stdGaussian d) := by
      refine (hD1.add hD2).congr (Eventually.of_forall fun x ↦ ?_)
      simp only [D, Pi.add_apply, map_mul]; ring
    have hxU : Integrable (fun x ↦ x i * U x) (stdGaussian d) := by
      refine (integrable_comp_mul_eval_poly6 F (X i * (Q * pderiv i F)) hg_cont hM hg_grow).congr
        (Eventually.of_forall fun x ↦ ?_)
      simp only [U, map_mul, eval_X]; ring
    have hslice : ∀ x, HasDerivAt (fun t ↦ U (Function.update x i t)) (D x) (x i) := fun x ↦ by
      have hf : HasDerivAt (fun t ↦ g (eval (Function.update x i t) F))
          (g' (eval (Function.update x i (x i)) F)
            * eval (Function.update x i (x i)) (pderiv i F)) (x i) :=
        (hg _).comp (x i) (hasDerivAt_eval_update F x i (x i))
      have hq := hasDerivAt_eval_update (Q * pderiv i F) x i (x i)
      have hmul := hf.mul hq
      rw [Function.update_eq_self] at hmul
      exact hmul
    have hst := stein_coordinate i U D hU hD hxU hslice
    have hsub : ∫ x, (D x - x i * U x) ∂(stdGaussian d) = 0 := by
      rw [integral_sub hD hxU, hst, sub_self]
    rw [← hsub]
    refine integral_congr_ae (Eventually.of_forall fun x ↦ ?_)
    simp only [D, U, pderiv_mul, map_add, map_mul, map_sub, eval_X]
    ring
  have hint_each : ∀ i ∈ (Finset.univ : Finset (Fin d)),
      Integrable (fun x ↦ g' (eval x F) * eval x (pderiv i F * pderiv i F * Q)
        + g (eval x F) * eval x (pderiv i Q * pderiv i F)
        + g (eval x F) * eval x (Q * (pderiv i (pderiv i F) - X i * pderiv i F)))
        (stdGaussian d) := fun i _ ↦
    ((integrable_comp_mul_eval_poly6 F _ hg'_cont hM hg'_grow).add
      (integrable_comp_mul_eval_poly6 F _ hg_cont hM hg_grow)).add
      (integrable_comp_mul_eval_poly6 F _ hg_cont hM hg_grow)
  have heq : (fun x ↦ 3 * eval x (rcTau F) * g' (eval x F) * eval x Q
      - 3 * eval x F * g (eval x F) * eval x Q
      + g (eval x F) * eval x (gam F Q))
      = fun x ↦ ∑ i : Fin d, (g' (eval x F) * eval x (pderiv i F * pderiv i F * Q)
          + g (eval x F) * eval x (pderiv i Q * pderiv i F)
          + g (eval x F) * eval x (Q * (pderiv i (pderiv i F) - X i * pderiv i F))) := by
    funext x
    have hL : eval x (ouL F) = -3 * eval x F := by
      rw [hF.eig]; simp only [map_neg, map_mul, map_ofNat]; ring
    have htau : 3 * eval x (rcTau F) = eval x (gam F F) := by
      simp only [rcTau, map_mul, eval_C]; ring
    have hmid : (∑ i : Fin d, eval x (pderiv i Q * pderiv i F)) = eval x (gam F Q) := by
      simp only [gam, map_sum, map_mul]
      exact Finset.sum_congr rfl fun i _ ↦ mul_comm _ _
    have hsum : (∑ i : Fin d, (g' (eval x F) * eval x (pderiv i F * pderiv i F * Q)
        + g (eval x F) * eval x (pderiv i Q * pderiv i F)
        + g (eval x F) * eval x (Q * (pderiv i (pderiv i F) - X i * pderiv i F))))
        = g' (eval x F) * (eval x (gam F F) * eval x Q)
          + g (eval x F) * eval x (gam F Q)
          + g (eval x F) * (eval x Q * eval x (ouL F)) := by
      simp only [Finset.sum_add_distrib, ← Finset.mul_sum, hmid]
      simp only [gam, ouL_apply, map_sum, map_mul, ← Finset.sum_mul, ← Finset.mul_sum]
    rw [hsum, hL, ← htau]
    ring
  rw [heq, integral_finsetSum _ hint_each]
  exact Finset.sum_eq_zero fun i _ ↦ hcoord i

/-- **Stein–OU resolvent identity on `V₃` against `Q` in the `k`-th Wiener chaos:**
`E[(h''(F) - F h'(F) + (k/3) h(F)) Q] = -(1/3) E[h''(F) (Γ(F, F) - 3) Q]`. -/
theorem Chaos3.stein_ouL_resolvent_poly6 {d k : ℕ} {F Q : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hQ : IsChaosOf k Q) {h h' h'' : ℝ → ℝ}
    (hh : ∀ y, HasDerivAt h (h' y) y) (hh' : ∀ y, HasDerivAt h' (h'' y) y)
    (hh''_cont : Continuous h'') {M : ℝ} (hM : 0 ≤ M)
    (h0_grow : ∀ y, |h y| ≤ M * (1 + y ^ 6))
    (h1_grow : ∀ y, |h' y| ≤ M * (1 + y ^ 6))
    (h2_grow : ∀ y, |h'' y| ≤ M * (1 + y ^ 6)) :
    ∫ x, (h'' (eval x F) - eval x F * h' (eval x F)
        + ((k : ℝ) / 3) * h (eval x F)) * eval x Q ∂(stdGaussian d)
      = -(1 / 3 : ℝ) * ∫ x, h'' (eval x F) * eval x ((gam F F - C 3) * Q) ∂(stdGaussian d) := by
  have hh_cont : Continuous h := continuous_iff_continuousAt.mpr fun y ↦ (hh y).continuousAt
  have hh'_cont : Continuous h' := continuous_iff_continuousAt.mpr fun y ↦ (hh' y).continuousAt
  have hou := ouL_comp_ibp_poly6 F Q hh hh'_cont hM h0_grow h1_grow
  have hst := hF.stein_radial_mul_poly6 Q hh' hh''_cont hM h1_grow h2_grow
  have i_gam : Integrable (fun x ↦ h' (eval x F) * eval x (gam F Q)) (stdGaussian d) :=
    integrable_comp_mul_eval_poly6 F (gam F Q) hh'_cont hM h1_grow
  have i_h0 : Integrable (fun x ↦ h (eval x F) * eval x Q) (stdGaussian d) :=
    integrable_comp_mul_eval_poly6 F Q hh_cont hM h0_grow
  have i_h1F : Integrable (fun x ↦ eval x F * h' (eval x F) * eval x Q) (stdGaussian d) := by
    refine (integrable_comp_mul_eval_poly6 F (F * Q) hh'_cont hM h1_grow).congr
      (Eventually.of_forall fun x ↦ ?_)
    simp only [map_mul]; ring
  have i_h2 : Integrable (fun x ↦ h'' (eval x F) * eval x Q) (stdGaussian d) :=
    integrable_comp_mul_eval_poly6 F Q hh''_cont hM h2_grow
  have i_h2U : Integrable (fun x ↦ h'' (eval x F) * eval x ((gam F F - C 3) * Q))
      (stdGaussian d) :=
    integrable_comp_mul_eval_poly6 F ((gam F F - C 3) * Q) hh''_cont hM h2_grow
  have hou' : ∫ x, h' (eval x F) * eval x (gam F Q) ∂(stdGaussian d)
      = (k : ℝ) * ∫ x, h (eval x F) * eval x Q ∂(stdGaussian d) := by
    have heq : (fun x ↦ h' (eval x F) * eval x (gam F Q) + h (eval x F) * eval x (ouL Q))
        = fun x ↦ h' (eval x F) * eval x (gam F Q) - (k : ℝ) * (h (eval x F) * eval x Q) := by
      funext x
      rw [hQ.eig]; simp only [map_neg, map_mul, eval_C]; ring
    rw [heq, integral_sub i_gam (i_h0.const_mul (k : ℝ)), integral_const_mul] at hou
    linarith
  have hst' : ∫ x, (3 * h'' (eval x F) * eval x Q + h'' (eval x F) * eval x ((gam F F - C 3) * Q)
      - 3 * (eval x F * h' (eval x F) * eval x Q)
      + h' (eval x F) * eval x (gam F Q)) ∂(stdGaussian d) = 0 := by
    rw [← hst]
    refine integral_congr_ae (Eventually.of_forall fun x ↦ ?_)
    simp only [rcTau, map_mul, map_sub, eval_C]; ring
  have i_3h2 : Integrable (fun x ↦ 3 * h'' (eval x F) * eval x Q) (stdGaussian d) :=
    (i_h2.const_mul 3).congr (Eventually.of_forall fun x ↦ by dsimp; ring)
  have hsplit1 := integral_add ((i_3h2.add i_h2U).sub (i_h1F.const_mul 3)) i_gam
  have hsplit2 := integral_sub (i_3h2.add i_h2U) (i_h1F.const_mul 3)
  have hsplit3 := integral_add i_3h2 i_h2U
  dsimp only [Pi.add_apply, Pi.sub_apply] at hsplit1 hsplit2 hsplit3
  have h3h2 : ∫ x, 3 * h'' (eval x F) * eval x Q ∂(stdGaussian d)
      = 3 * ∫ x, h'' (eval x F) * eval x Q ∂(stdGaussian d) := by
    rw [← integral_const_mul]
    exact integral_congr_ae (Eventually.of_forall fun x ↦ by ring)
  rw [hsplit1, hsplit2, hsplit3, h3h2, integral_const_mul, hou'] at hst'
  have hlhs : ∫ x, (h'' (eval x F) - eval x F * h' (eval x F)
      + ((k : ℝ) / 3) * h (eval x F)) * eval x Q ∂(stdGaussian d)
      = ∫ x, h'' (eval x F) * eval x Q ∂(stdGaussian d)
        - ∫ x, eval x F * h' (eval x F) * eval x Q ∂(stdGaussian d)
        + ((k : ℝ) / 3) * ∫ x, h (eval x F) * eval x Q ∂(stdGaussian d) := by
    have heq : (fun x ↦ (h'' (eval x F) - eval x F * h' (eval x F)
        + ((k : ℝ) / 3) * h (eval x F)) * eval x Q)
        = fun x ↦ (h'' (eval x F) * eval x Q - eval x F * h' (eval x F) * eval x Q)
            + ((k : ℝ) / 3) * (h (eval x F) * eval x Q) := by
      funext x; ring
    have hs1 := integral_add (i_h2.sub i_h1F) (i_h0.const_mul ((k : ℝ) / 3))
    have hs2 := integral_sub i_h2 i_h1F
    dsimp only [Pi.add_apply, Pi.sub_apply] at hs1 hs2
    rw [heq, hs1, hs2, integral_const_mul]
  rw [hlhs]
  linarith

/-! ### Part 5: Step 0 — Stein ODE Solution `rcG0`, Derivative `rcR`, and Modes `0, 2, 4` -/

private def rcR (y : ℝ) : ℝ :=
  -rcC * ∫ z in (0 : ℝ)..1,
    (3 * z ^ 5 / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))

private def rcG0 (y : ℝ) : ℝ :=
  Real.exp (y ^ 2 / 2) * ∫ t in (0 : ℝ)..y, (|t| - rcC) * Real.exp (-(t ^ 2 / 2))

private lemma hasDerivAt_rcG0_ode (y : ℝ) :
    HasDerivAt rcG0 (y * rcG0 y + |y| - rcC) y := by
  unfold rcG0
  have hf_cont : Continuous (fun t : ℝ ↦ (|t| - rcC) * Real.exp (-(t ^ 2 / 2))) := by fun_prop
  have hint := intervalIntegral.integral_hasDerivAt_right
    (hf_cont.intervalIntegrable 0 y) (hf_cont.stronglyMeasurableAtFilter volume (𝓝 y))
    hf_cont.continuousAt
  have hexp : HasDerivAt (fun t : ℝ ↦ Real.exp (t ^ 2 / 2)) (y * Real.exp (y ^ 2 / 2)) y :=
    (((hasDerivAt_pow 2 y).div_const 2).exp).congr_deriv (by push_cast; ring)
  have hmul := hexp.fun_mul hint
  refine hmul.congr_deriv ?_
  have hprod : Real.exp (y ^ 2 / 2) * Real.exp (-(y ^ 2 / 2)) = 1 := by
    rw [← Real.exp_add, add_neg_cancel, Real.exp_zero]
  calc
    (y * Real.exp (y ^ 2 / 2) * ∫ t in (0 : ℝ)..y, (|t| - rcC) * Real.exp (-(t ^ 2 / 2)))
        + Real.exp (y ^ 2 / 2) * ((|y| - rcC) * Real.exp (-(y ^ 2 / 2)))
      = y * (Real.exp (y ^ 2 / 2) * ∫ t in (0 : ℝ)..y, (|t| - rcC) * Real.exp (-(t ^ 2 / 2)))
          + (|y| - rcC) * (Real.exp (y ^ 2 / 2) * Real.exp (-(y ^ 2 / 2))) := by ring
    _ = y * (Real.exp (y ^ 2 / 2) * ∫ t in (0 : ℝ)..y, (|t| - rcC) * Real.exp (-(t ^ 2 / 2)))
          + |y| - rcC := by rw [hprod]; ring

private lemma intervalIntegrable_rcR_integrand (y : ℝ) {a b : ℝ}
    (ha : 0 ≤ a) (hab : a ≤ b) (hb : b ≤ 1) :
    IntervalIntegrable
      (fun z : ℝ ↦ (3 * z ^ 5 / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))))
      volume a b := by
  rw [intervalIntegrable_iff_integrableOn_Ioc_of_le hab]
  have hbase := (intervalIntegrable_iff_integrableOn_Ioc_of_le hab).mp
    ((intervalIntegrable_inv_sqrt_one_sub_z6 ha hab hb).const_mul 3)
  refine hbase.mono' (by fun_prop) ?_
  filter_upwards [ae_restrict_mem measurableSet_Ioc] with z hz
  have hz0 : 0 ≤ z := ha.trans hz.1.le
  have hz1 : z ≤ 1 := hz.2.trans hb
  rw [Real.norm_eq_abs, abs_of_nonneg]
  · rcases eq_or_lt_of_le hz1 with rfl | hlt
    · simp
    · have hp : 0 < 1 - z ^ 6 := one_sub_z6_pos hz0 hlt
      have hexp : Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))) ≤ 1 :=
        Real.exp_le_one_iff.mpr (neg_nonpos.mpr (by positivity))
      have hz5 : z ^ 5 ≤ 1 := pow_le_one₀ hz0 hz1
      calc
        (3 * z ^ 5 / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))
          ≤ (3 * 1 / √(1 - z ^ 6)) * 1 := by
            gcongr
        _ = 3 * (√(1 - z ^ 6))⁻¹ := by ring
  · rcases eq_or_lt_of_le hz1 with rfl | hlt
    · simp
    · have hp : 0 < 1 - z ^ 6 := one_sub_z6_pos hz0 hlt
      positivity

private lemma rcR_at_zero : rcR 0 = -rcC := by
  unfold rcR
  have hint : ∫ z in (0 : ℝ)..1,
      (3 * z ^ 5 / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * 0 ^ 2 / (2 * (1 - z ^ 6)))) = 1 := by
    have heq : (fun z : ℝ ↦
        (3 * z ^ 5 / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * 0 ^ 2 / (2 * (1 - z ^ 6)))))
        = fun z : ℝ ↦ 3 * z ^ 5 / √(1 - z ^ 6) := by
      funext z; simp
    have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt_of_tendsto zero_lt_one
      (f := fun z : ℝ ↦ -√(1 - z ^ 6))
      (f' := fun z : ℝ ↦ 3 * z ^ 5 / √(1 - z ^ 6))
      (fa := -1) (fb := 0)
      (fun z hz ↦ by
        exact ((hasDerivAt_sqrt_one_sub_z6 hz.1.le hz.2).fun_neg).congr_deriv (neg_neg _))
      (by simpa [heq] using intervalIntegrable_rcR_integrand 0 le_rfl zero_le_one le_rfl)
      (by
        have hc : Continuous (fun z : ℝ ↦ -√(1 - z ^ 6)) := by fun_prop
        have ht := (hc.tendsto 0).mono_left (nhdsWithin_le_nhds (s := Ioi 0))
        simp only [zero_pow (by decide : 6 ≠ 0), sub_zero, Real.sqrt_one] at ht
        exact ht)
      (by
        have hc : Continuous (fun z : ℝ ↦ -√(1 - z ^ 6)) := by fun_prop
        have ht := (hc.tendsto 1).mono_left (nhdsWithin_le_nhds (s := Iio 1))
        simp only [one_pow, sub_self, Real.sqrt_zero, neg_zero] at ht
        exact ht)
    rw [heq, hftc]; ring
  rw [hint, mul_one]

private lemma rcC_mul_gauss_half_Ioi :
    rcC * ∫ t in Ioi (0 : ℝ), Real.exp (-(t ^ 2 / 2)) = 1 := by
  have heq : (fun t : ℝ ↦ Real.exp (-(t ^ 2 / 2))) = fun t : ℝ ↦ Real.exp (-(1 / 2) * t ^ 2) := by
    funext t; ring_nf
  rw [heq, integral_gaussian_Ioi (1 / 2)]
  unfold rcC
  have hpi_pos : 0 < Real.pi := Real.pi_pos
  have hdiv : Real.pi / (1 / 2 : ℝ) = 2 * Real.pi := by ring
  rw [hdiv, ← mul_div_assoc, ← Real.sqrt_mul (by positivity : (0 : ℝ) ≤ 2 / Real.pi),
    show (2 / Real.pi) * (2 * Real.pi) = (2 : ℝ) ^ 2 by field_simp [hpi_pos.ne'],
    Real.sqrt_sq zero_le_two]
  ring

private lemma rcG0_step_integral (y : ℝ) {b : ℝ} (hb0 : 0 < b) (hb1 : b < 1) :
    1 - √(1 - b ^ 6) * Real.exp (-(b ^ 6 * y ^ 2 / (2 * (1 - b ^ 6))))
      = (∫ z in (0 : ℝ)..b,
          (3 * z ^ 5 / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))))
        + y * Real.exp (y ^ 2 / 2)
            * ∫ t in y..(y / √(1 - b ^ 6)), Real.exp (-(t ^ 2 / 2)) := by
  let F0 : ℝ → ℝ := fun z ↦ √(1 - z ^ 6) * Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))
  let dF0 : ℝ → ℝ := fun z ↦
    -((3 * z ^ 5 / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))
      + y * Real.exp (y ^ 2 / 2) *
          (Real.exp (-((y / √(1 - z ^ 6)) ^ 2 / 2)) * (3 * z ^ 5 * y / (√(1 - z ^ 6)) ^ 3)))
  have hdF0 : ∀ z ∈ uIcc 0 b, HasDerivAt F0 (dF0 z) z := by
    intro z hz
    rw [uIcc_of_le hb0.le] at hz
    have hz1 : z < 1 := hz.2.trans_lt hb1
    have hp : 0 < 1 - z ^ 6 := one_sub_z6_pos hz.1 hz1
    have hs : 0 < √(1 - z ^ 6) := Real.sqrt_pos.mpr hp
    have hs2 : √(1 - z ^ 6) ^ 2 = 1 - z ^ 6 := Real.sq_sqrt hp.le
    have hprod := (hasDerivAt_sqrt_one_sub_z6 hz.1 hz1).fun_mul
      (hasDerivAt_exp_z6 hz.1 hz1 y)
    refine hprod.congr_deriv ?_
    have hexp_split : Real.exp (y ^ 2 / 2) * Real.exp (-((y / √(1 - z ^ 6)) ^ 2 / 2))
        = Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))) := by
      rw [← Real.exp_add, div_pow, hs2]
      congr 1; field_simp [hp.ne']; ring
    dsimp only [dF0]
    rw [← mul_assoc (y * Real.exp (y ^ 2 / 2)), mul_assoc y, hexp_split]
    set E := Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))
    field_simp [hs.ne', hp.ne']
    rw [hs2]
    ring
  have hdF0_cont : ContinuousOn dF0 (uIcc 0 b) := by
    rw [uIcc_of_le hb0.le]
    intro z hz
    have hp : 0 < 1 - z ^ 6 := one_sub_z6_pos hz.1 (hz.2.trans_lt hb1)
    have hs : √(1 - z ^ 6) ≠ 0 := (Real.sqrt_pos.mpr hp).ne'
    unfold dF0
    refine ContinuousAt.continuousWithinAt ?_
    fun_prop (disch := positivity)
  have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt hdF0
    (hdF0_cont.intervalIntegrable)
  have hF0_0 : F0 0 = 1 := by simp [F0]
  rw [hF0_0] at hftc
  let φ : ℝ → ℝ := fun z ↦ y / √(1 - z ^ 6)
  let φ' : ℝ → ℝ := fun z ↦ 3 * z ^ 5 * y / √(1 - z ^ 6) ^ 3
  have hφ : ∀ z ∈ uIcc 0 b, HasDerivAt φ (φ' z) z := by
    intro z hz
    rw [uIcc_of_le hb0.le] at hz
    have hz1 : z < 1 := hz.2.trans_lt hb1
    have hp : 0 < 1 - z ^ 6 := one_sub_z6_pos hz.1 hz1
    have hs : 0 < √(1 - z ^ 6) := Real.sqrt_pos.mpr hp
    have hd := (hasDerivAt_const z y).fun_div (hasDerivAt_sqrt_one_sub_z6 hz.1 hz1) hs.ne'
    refine hd.congr_deriv ?_
    dsimp only [φ']
    field_simp [hs.ne']; ring
  have hφ'_cont : ContinuousOn φ' (uIcc 0 b) := by
    rw [uIcc_of_le hb0.le]
    intro z hz
    have hp : 0 < 1 - z ^ 6 := one_sub_z6_pos hz.1 (hz.2.trans_lt hb1)
    unfold φ'
    refine ContinuousAt.continuousWithinAt ?_
    fun_prop (disch := positivity)
  have hcov := intervalIntegral.integral_comp_mul_deriv hφ hφ'_cont
    (g := fun t : ℝ ↦ Real.exp (-(t ^ 2 / 2))) (by fun_prop)
  have hφ0 : φ 0 = y := by simp [φ]
  rw [hφ0] at hcov
  have hi1 : IntervalIntegrable
      (fun z : ℝ ↦ (3 * z ^ 5 / √(1 - z ^ 6))
        * Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))) volume 0 b :=
    intervalIntegrable_rcR_integrand y le_rfl hb0.le hb1.le
  have hi2 : IntervalIntegrable
      (fun z : ℝ ↦ y * Real.exp (y ^ 2 / 2) *
        (Real.exp (-((φ z) ^ 2 / 2)) * φ' z)) volume 0 b := by
    refine ContinuousOn.intervalIntegrable ?_
    rw [uIcc_of_le hb0.le]
    intro z hz
    have hp : 0 < 1 - z ^ 6 := one_sub_z6_pos hz.1 (hz.2.trans_lt hb1)
    refine ContinuousAt.continuousWithinAt ?_
    unfold φ φ'
    fun_prop (disch := positivity)
  have hsplit : ∫ z in (0 : ℝ)..b, dF0 z
      = -((∫ z in (0 : ℝ)..b,
            (3 * z ^ 5 / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))))
          + y * Real.exp (y ^ 2 / 2)
              * ∫ z in (0 : ℝ)..b, Real.exp (-((φ z) ^ 2 / 2)) * φ' z) := by
    unfold dF0
    rw [intervalIntegral.integral_neg, intervalIntegral.integral_add hi1 hi2,
      intervalIntegral.integral_const_mul]
  rw [hsplit] at hftc
  change ∫ z in (0 : ℝ)..b, Real.exp (-((φ z) ^ 2 / 2)) * φ' z
    = ∫ t in y..φ b, Real.exp (-(t ^ 2 / 2)) at hcov
  rw [hcov] at hftc
  dsimp only [F0, φ] at hftc
  linarith only [hftc]

private lemma rcG0_deriv_eq_rcR_pos {y : ℝ} (hy : 0 < y) :
    y * rcG0 y + |y| - rcC = rcR y := by
  have hstep : ∀ {b : ℝ}, 0 < b → b < 1 →
      1 - √(1 - b ^ 6) * Real.exp (-(b ^ 6 * y ^ 2 / (2 * (1 - b ^ 6))))
        = (∫ z in (0 : ℝ)..b,
            (3 * z ^ 5 / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))))
          + y * Real.exp (y ^ 2 / 2)
              * ∫ t in y..(y / √(1 - b ^ 6)), Real.exp (-(t ^ 2 / 2)) :=
    fun hb0 hb1 ↦ rcG0_step_integral y hb0 hb1
  -- Pass `b_n = 1 - 1 / (n + 2) → 1-` along `n : ℕ`.
  let bn : ℕ → ℝ := fun n ↦ 1 - 1 / ((n : ℝ) + 2)
  have hbn_pos : ∀ n, 0 < bn n := fun n ↦ by
    simp only [bn]
    have : (1 : ℝ) / ((n : ℝ) + 2) < 1 :=
      (div_lt_one (by positivity)).mpr (by linarith [Nat.cast_nonneg (α := ℝ) n])
    linarith
  have hbn_lt1 : ∀ n, bn n < 1 := fun n ↦ by
    simp only [bn]
    have : 0 < (1 : ℝ) / ((n : ℝ) + 2) := by positivity
    linarith
  have hbn_mono : Monotone bn := fun m n hmn ↦ by
    simp only [bn]
    have hm2 : (0 : ℝ) < (m : ℝ) + 2 := by positivity
    have hle : (m : ℝ) + 2 ≤ (n : ℝ) + 2 := by exact_mod_cast Nat.add_le_add_right hmn 2
    linarith [one_div_le_one_div_of_le hm2 hle]
  have hbn_tendsto : Tendsto bn atTop (𝓝 1) := by
    have h1 : Tendsto (fun n : ℕ ↦ 1 / ((n : ℝ) + 2)) atTop (𝓝 0) :=
      (tendsto_one_div_add_atTop_nhds_zero_nat.comp (tendsto_add_atTop_nat 1)).congr fun n ↦ by
        dsimp; push_cast; ring
    have hsub := (tendsto_const_nhds (x := (1 : ℝ))).sub h1
    rw [sub_zero] at hsub
    exact hsub
  have hsqrt_bn : Tendsto (fun n : ℕ ↦ √(1 - (bn n) ^ 6)) atTop (𝓝 0) := by
    have hc : Continuous (fun z : ℝ ↦ √(1 - z ^ 6)) := by fun_prop
    have h := (hc.tendsto 1).comp hbn_tendsto
    simp only [one_pow, sub_self, Real.sqrt_zero] at h
    exact h
  have hlhs_tendsto : Tendsto
      (fun n : ℕ ↦ 1 - √(1 - (bn n) ^ 6)
        * Real.exp (-((bn n) ^ 6 * y ^ 2 / (2 * (1 - (bn n) ^ 6)))))
      atTop (𝓝 1) := by
    refine Metric.tendsto_nhds.mpr fun ε hε ↦ ?_
    filter_upwards [(tendsto_order.mp hsqrt_bn).2 ε hε] with n hn
    have hp : 0 < 1 - (bn n) ^ 6 := one_sub_z6_pos (hbn_pos n).le (hbn_lt1 n)
    have hbn0 : 0 < bn n := hbn_pos n
    have hexp_le : Real.exp (-((bn n) ^ 6 * y ^ 2 / (2 * (1 - (bn n) ^ 6)))) ≤ 1 :=
      Real.exp_le_one_iff.mpr (neg_nonpos.mpr (by positivity))
    have hprod_nn : 0 ≤ √(1 - (bn n) ^ 6)
        * Real.exp (-((bn n) ^ 6 * y ^ 2 / (2 * (1 - (bn n) ^ 6)))) := by positivity
    have hprod_le : √(1 - (bn n) ^ 6)
        * Real.exp (-((bn n) ^ 6 * y ^ 2 / (2 * (1 - (bn n) ^ 6))))
          ≤ √(1 - (bn n) ^ 6) := by nlinarith [Real.sqrt_nonneg (1 - (bn n) ^ 6)]
    rw [Real.dist_eq, show 1 - √(1 - (bn n) ^ 6)
        * Real.exp (-((bn n) ^ 6 * y ^ 2 / (2 * (1 - (bn n) ^ 6)))) - 1
          = -(√(1 - (bn n) ^ 6)
              * Real.exp (-((bn n) ^ 6 * y ^ 2 / (2 * (1 - (bn n) ^ 6))))) by ring,
      abs_neg, abs_of_nonneg hprod_nn]
    exact hprod_le.trans_lt hn
  have hunion : (⋃ n : ℕ, Ioc (0 : ℝ) (bn n)) = Ioo 0 1 := by
    ext z; simp only [mem_iUnion, mem_Ioc, mem_Ioo]
    constructor
    · rintro ⟨n, hz0, hzn⟩; exact ⟨hz0, hzn.trans_lt (hbn_lt1 n)⟩
    · rintro ⟨hz0, hz1⟩
      obtain ⟨n, hn⟩ := exists_nat_gt (1 / (1 - z))
      refine ⟨n, hz0, ?_⟩
      have h1z : 0 < 1 - z := sub_pos.mpr hz1
      have hlt : 1 / ((n : ℝ) + 2) < 1 - z := by
        have hn2 : 1 / (1 - z) < (n : ℝ) + 2 := by linarith
        exact (div_lt_iff₀ (by positivity)).mpr
          ((div_lt_iff₀ h1z).mp hn |>.trans (by linarith))
      simp only [bn]; linarith
  have hi_Ioo : IntegrableOn
      (fun z : ℝ ↦ (3 * z ^ 5 / √(1 - z ^ 6))
        * Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))) (Ioo 0 1) := by
    rw [← integrableOn_Ioc_iff_integrableOn_Ioo]
    exact (intervalIntegrable_iff_integrableOn_Ioc_of_le zero_le_one).mp
      (intervalIntegrable_rcR_integrand y le_rfl zero_le_one le_rfl)
  have ht1 : Tendsto (fun n : ℕ ↦ ∫ z in (0 : ℝ)..bn n,
      (3 * z ^ 5 / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))))
      atTop (𝓝 (∫ z in (0 : ℝ)..1,
        (3 * z ^ 5 / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))))) := by
    have hm := tendsto_setIntegral_of_monotone (fun n : ℕ ↦ measurableSet_Ioc)
      (fun m n hmn ↦ Ioc_subset_Ioc_right (hbn_mono hmn))
      (by rwa [hunion])
    rw [hunion, ← integral_Ioc_eq_integral_Ioo,
      ← intervalIntegral.integral_of_le zero_le_one] at hm
    refine hm.congr fun n ↦ ?_
    rw [intervalIntegral.integral_of_le (hbn_pos n).le]
  have htop : Tendsto (fun n : ℕ ↦ y / √(1 - (bn n) ^ 6)) atTop atTop := by
    rw [Filter.tendsto_atTop]
    intro B
    by_cases hB : B ≤ 0
    · filter_upwards with n
      have hp : 0 < 1 - (bn n) ^ 6 := one_sub_z6_pos (hbn_pos n).le (hbn_lt1 n)
      exact hB.trans (by positivity)
    · have hB_pos : 0 < B := lt_of_not_ge hB
      filter_upwards [(tendsto_order.mp hsqrt_bn).2 (y / B) (div_pos hy hB_pos)] with n hn
      have hp : 0 < √(1 - (bn n) ^ 6) :=
        Real.sqrt_pos.mpr (one_sub_z6_pos (hbn_pos n).le (hbn_lt1 n))
      rw [le_div_iff₀ hp]
      have := mul_lt_mul_of_pos_left hn hB_pos
      rw [mul_div_cancel₀ _ hB_pos.ne'] at this
      exact this.le
  have hgauss_int : IntegrableOn (fun t : ℝ ↦ Real.exp (-(t ^ 2 / 2))) (Ioi 0) := by
    have heq : (fun t : ℝ ↦ Real.exp (-(t ^ 2 / 2)))
        = fun t : ℝ ↦ Real.exp (-(1 / 2) * t ^ 2) := by funext t; ring_nf
    rw [heq, integrableOn_Ioi_exp_neg_mul_sq_iff]
    norm_num
  have ht2 : Tendsto
      (fun n : ℕ ↦ ∫ t in y..(y / √(1 - (bn n) ^ 6)), Real.exp (-(t ^ 2 / 2)))
      atTop (𝓝 (∫ t in Ioi y, Real.exp (-(t ^ 2 / 2)))) :=
    intervalIntegral_tendsto_integral_Ioi y
      (hgauss_int.mono_set (Ioi_subset_Ioi hy.le)) htop
  have hlim_eq : (1 : ℝ)
      = (∫ z in (0 : ℝ)..1,
          (3 * z ^ 5 / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))))
        + y * Real.exp (y ^ 2 / 2) * ∫ t in Ioi y, Real.exp (-(t ^ 2 / 2)) := by
    refine tendsto_nhds_unique hlhs_tendsto ?_
    refine (ht1.add (ht2.const_mul (y * Real.exp (y ^ 2 / 2)))).congr fun n ↦ ?_
    exact (hstep (hbn_pos n) (hbn_lt1 n)).symm
  -- Express `∫_{Ioi y} exp(-t²/2)` via `∫_{Ioi 0} - ∫_{0..y}` and `∫_{0..y} t exp(-t²/2)`.
  have hsplit_Ioi : (∫ t in (0 : ℝ)..y, Real.exp (-(t ^ 2 / 2)))
      + (∫ t in Ioi y, Real.exp (-(t ^ 2 / 2)))
      = ∫ t in Ioi (0 : ℝ), Real.exp (-(t ^ 2 / 2)) :=
    intervalIntegral.integral_interval_add_Ioi hgauss_int
      (hgauss_int.mono_set (Ioi_subset_Ioi hy.le))
  have ht_int : ∫ t in (0 : ℝ)..y, t * Real.exp (-(t ^ 2 / 2))
      = 1 - Real.exp (-(y ^ 2 / 2)) := by
    have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt
      (f := fun t : ℝ ↦ -Real.exp (-(t ^ 2 / 2)))
      (f' := fun t : ℝ ↦ t * Real.exp (-(t ^ 2 / 2))) (a := 0) (b := y)
      (fun t _ ↦ by
        have h1 := ((((hasDerivAt_pow 2 t).div_const 2).fun_neg).exp).fun_neg
        exact h1.congr_deriv (by push_cast; ring))
      ((by fun_prop : Continuous (fun t : ℝ ↦ t * Real.exp (-(t ^ 2 / 2)))).intervalIntegrable 0 y)
    rw [hftc]; simp; ring
  have hg0_pos : rcG0 y
      = Real.exp (y ^ 2 / 2) * ((1 - Real.exp (-(y ^ 2 / 2)))
          - rcC * ∫ t in (0 : ℝ)..y, Real.exp (-(t ^ 2 / 2))) := by
    unfold rcG0
    congr 1
    have hcongr : ∫ t in (0 : ℝ)..y, (|t| - rcC) * Real.exp (-(t ^ 2 / 2))
        = ∫ t in (0 : ℝ)..y, (t * Real.exp (-(t ^ 2 / 2))
            - rcC * Real.exp (-(t ^ 2 / 2))) := by
      refine intervalIntegral.integral_congr fun t ht ↦ ?_
      rw [uIcc_of_le hy.le] at ht
      rw [abs_of_nonneg ht.1]; ring
    have hi_t : IntervalIntegrable (fun t : ℝ ↦ t * Real.exp (-(t ^ 2 / 2))) volume 0 y :=
      (by fun_prop : Continuous _).intervalIntegrable 0 y
    have hi_c : IntervalIntegrable (fun t : ℝ ↦ rcC * Real.exp (-(t ^ 2 / 2))) volume 0 y :=
      (by fun_prop : Continuous _).intervalIntegrable 0 y
    rw [hcongr, intervalIntegral.integral_sub hi_t hi_c, intervalIntegral.integral_const_mul,
      ht_int]
  have hprod : Real.exp (y ^ 2 / 2) * Real.exp (-(y ^ 2 / 2)) = 1 := by
    rw [← Real.exp_add, add_neg_cancel, Real.exp_zero]
  have hg0_simp : rcG0 y
      = Real.exp (y ^ 2 / 2) * (1 - rcC * ∫ t in (0 : ℝ)..y, Real.exp (-(t ^ 2 / 2))) - 1 := by
    rw [hg0_pos]; linear_combination -hprod
  have hrc_Ioi : rcC * ∫ t in Ioi y, Real.exp (-(t ^ 2 / 2))
      = 1 - rcC * ∫ t in (0 : ℝ)..y, Real.exp (-(t ^ 2 / 2)) := by
    have hm := congr_arg (rcC * ·) hsplit_Ioi
    rw [mul_add, rcC_mul_gauss_half_Ioi] at hm
    linarith
  have hm_lim := congr_arg (rcC * ·) hlim_eq
  rw [mul_one, mul_add] at hm_lim
  have hmid : rcC * (y * Real.exp (y ^ 2 / 2) * ∫ t in Ioi y, Real.exp (-(t ^ 2 / 2)))
      = y * (rcG0 y + 1) := by
    calc
      rcC * (y * Real.exp (y ^ 2 / 2) * ∫ t in Ioi y, Real.exp (-(t ^ 2 / 2)))
        = y * (Real.exp (y ^ 2 / 2) * (rcC * ∫ t in Ioi y, Real.exp (-(t ^ 2 / 2)))) := by ring
      _ = y * (Real.exp (y ^ 2 / 2)
            * (1 - rcC * ∫ t in (0 : ℝ)..y, Real.exp (-(t ^ 2 / 2)))) := by rw [hrc_Ioi]
      _ = y * (rcG0 y + 1) := by rw [hg0_simp]; ring
  rw [hmid] at hm_lim
  unfold rcR
  rw [abs_of_pos hy]
  linarith

private lemma rcG0_neg (y : ℝ) : rcG0 (-y) = -rcG0 y := by
  unfold rcG0
  rw [neg_sq]
  have hcov := intervalIntegral.integral_comp_neg
    (f := fun t : ℝ ↦ (|t| - rcC) * Real.exp (-(t ^ 2 / 2))) (a := 0) (b := y)
  simp only [neg_zero, abs_neg, neg_sq] at hcov
  rw [intervalIntegral.integral_symm (-y) 0, ← hcov]
  ring

private lemma rcR_neg (y : ℝ) : rcR (-y) = rcR y := by
  unfold rcR; simp

private lemma rcG0_deriv_eq_rcR (y : ℝ) : y * rcG0 y + |y| - rcC = rcR y := by
  rcases lt_trichotomy y 0 with hy | rfl | hy
  · have hpos := rcG0_deriv_eq_rcR_pos (neg_pos.mpr hy)
    rw [rcG0_neg, rcR_neg, abs_neg] at hpos
    linarith
  · simp [rcR_at_zero]
  · exact rcG0_deriv_eq_rcR_pos hy

private lemma hasDerivAt_rcG0 (y : ℝ) : HasDerivAt rcG0 (rcR y) y :=
  rcG0_deriv_eq_rcR y ▸ hasDerivAt_rcG0_ode y

private lemma continuous_rcG0 : Continuous rcG0 :=
  continuous_iff_continuousAt.mpr fun y ↦ (hasDerivAt_rcG0_ode y).continuousAt

private lemma continuous_rcR : Continuous rcR := by
  have heq : rcR = fun y : ℝ ↦ y * rcG0 y + |y| - rcC := funext fun y ↦ (rcG0_deriv_eq_rcR y).symm
  rw [heq]
  have : Continuous (fun y : ℝ ↦ y * rcG0 y) := continuous_id.mul continuous_rcG0
  fun_prop

private lemma abs_rcR_le (y : ℝ) : |rcR y| ≤ rcC := by
  unfold rcR
  have hnn : 0 ≤ ∫ z in (0 : ℝ)..1,
      (3 * z ^ 5 / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))) :=
    intervalIntegral.integral_nonneg zero_le_one fun z hz ↦ by
      have hz0 : 0 ≤ z := hz.1
      rcases eq_or_lt_of_le hz.2 with rfl | hlt
      · simp
      · have hp : 0 < 1 - z ^ 6 := one_sub_z6_pos hz0 hlt
        positivity
  have hle1 : ∫ z in (0 : ℝ)..1,
      (3 * z ^ 5 / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))) ≤ 1 := by
    have hmono := intervalIntegral.integral_mono_on zero_le_one
      (intervalIntegrable_rcR_integrand y le_rfl zero_le_one le_rfl)
      (intervalIntegrable_rcR_integrand 0 le_rfl zero_le_one le_rfl)
      fun z hz ↦ by
        have hz0 : 0 ≤ z := hz.1
        rcases eq_or_lt_of_le hz.2 with rfl | hlt
        · simp
        · have hp : 0 < 1 - z ^ 6 := one_sub_z6_pos hz0 hlt
          have hexp : Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))) ≤ 1 :=
            Real.exp_le_one_iff.mpr (neg_nonpos.mpr (by positivity))
          calc
            (3 * z ^ 5 / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))
              ≤ (3 * z ^ 5 / √(1 - z ^ 6)) * 1 :=
                mul_le_mul_of_nonneg_left hexp (by positivity)
            _ = (3 * z ^ 5 / √(1 - z ^ 6))
                  * Real.exp (-(z ^ 6 * 0 ^ 2 / (2 * (1 - z ^ 6)))) := by simp
    have h0 := rcR_at_zero
    unfold rcR at h0
    have hc_ne : rcC ≠ 0 := rcC_pos.ne'
    have hint0 : ∫ z in (0 : ℝ)..1,
        (3 * z ^ 5 / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * 0 ^ 2 / (2 * (1 - z ^ 6)))) = 1 := by
      nlinarith [rcC_pos, h0]
    linarith
  rw [abs_mul, abs_neg, abs_of_pos rcC_pos, abs_of_nonneg hnn]
  nlinarith [rcC_pos]

private lemma abs_rcG0_le (y : ℝ) : |rcG0 y| ≤ rcC * |y| := by
  have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := y)
    (fun t _ ↦ hasDerivAt_rcG0 t) (continuous_rcR.intervalIntegrable 0 y)
  have hg0 : rcG0 0 = 0 := by simp [rcG0]
  rw [hg0, sub_zero] at hftc
  have hle : ‖∫ t in (0 : ℝ)..y, rcR t‖ ≤ rcC * |y - 0| :=
    intervalIntegral.norm_integral_le_of_norm_le_const fun t _ ↦ by
      rw [Real.norm_eq_abs]; exact abs_rcR_le t
  rw [Real.norm_eq_abs, sub_zero] at hle
  rwa [← hftc]

/-! ### Part 6: Mode-Subtracted Kernel `rcM3`, Derivatives, and Global Separable Bounds -/

private def rcM3 (z y : ℝ) : ℝ :=
  let w := z ^ 6;
  (√(1 - w))⁻¹ * Real.exp (-(w * y ^ 2 / (2 * (1 - w))))
    - 1 + (w / 2) * (y ^ 2 - 1) - (w ^ 2 / 8) * (y ^ 4 - 6 * y ^ 2 + 3)

private def rcM3_y (z y : ℝ) : ℝ :=
  let w := z ^ 6;
  -(w * y / √(1 - w) ^ 3) * Real.exp (-(w * y ^ 2 / (2 * (1 - w))))
    + w * y - (w ^ 2 / 2) * (y ^ 3 - 3 * y)

private def rcN2 (z y : ℝ) : ℝ :=
  let w := z ^ 6;
  (w / √(1 - w) ^ 3) * (w * y ^ 2 / (1 - w) - 1) * Real.exp (-(w * y ^ 2 / (2 * (1 - w))))
    + w - (3 * w ^ 2 / 2) * (y ^ 2 - 1)

private def rcN2_y (z y : ℝ) : ℝ :=
  let w := z ^ 6;
  (w ^ 2 * y / √(1 - w) ^ 5) * (3 - w * y ^ 2 / (1 - w))
      * Real.exp (-(w * y ^ 2 / (2 * (1 - w))))
    - 3 * w ^ 2 * y

private def rcM3_yyyy (z y : ℝ) : ℝ :=
  let w := z ^ 6;
  w ^ 2 * (((w * y ^ 2 / (1 - w)) ^ 2 - 6 * (w * y ^ 2 / (1 - w)) + 3)
      / √(1 - w) ^ 5 * Real.exp (-(w * y ^ 2 / (2 * (1 - w)))) - 3)

private lemma hasDerivAt_rcM3_y {z : ℝ} (hz0 : 0 ≤ z) (hz1 : z < 1) (y : ℝ) :
    HasDerivAt (rcM3 z) (rcM3_y z y) y ∧
    HasDerivAt (rcM3_y z) (rcN2 z y) y ∧
    HasDerivAt (rcN2 z) (rcN2_y z y) y ∧
    HasDerivAt (rcN2_y z) (rcM3_yyyy z y) y := by
  set w := z ^ 6
  have hw1 : 0 < 1 - w := one_sub_z6_pos hz0 hz1
  have hs : 0 < √(1 - w) := Real.sqrt_pos.mpr hw1
  have hs2 : √(1 - w) ^ 2 = 1 - w := Real.sq_sqrt hw1.le
  obtain ⟨hs3, _, hs5, _, _, _⟩ := sqrt_z6_pows hs2
  have hexp : ∀ y : ℝ, HasDerivAt (fun t : ℝ ↦ Real.exp (-(w * t ^ 2 / (2 * (1 - w)))))
      (-(w * y / (1 - w)) * Real.exp (-(w * y ^ 2 / (2 * (1 - w))))) y := fun y ↦ by
    have hq := ((((hasDerivAt_pow 2 y).const_mul w).div_const (2 * (1 - w))).fun_neg).exp
    refine hq.congr_deriv ?_
    set E := Real.exp (-(w * y ^ 2 / (2 * (1 - w))))
    push_cast; field_simp [hw1.ne']
  refine ⟨?_, ?_, ?_, ?_⟩
  · unfold rcM3 rcM3_y
    change HasDerivAt (fun t : ℝ ↦ (√(1 - w))⁻¹ * Real.exp (-(w * t ^ 2 / (2 * (1 - w))))
        - 1 + (w / 2) * (t ^ 2 - 1) - (w ^ 2 / 8) * (t ^ 4 - 6 * t ^ 2 + 3))
      (-(w * y / √(1 - w) ^ 3) * Real.exp (-(w * y ^ 2 / (2 * (1 - w))))
        + w * y - (w ^ 2 / 2) * (y ^ 3 - 3 * y)) y
    have h1 := (hexp y).const_mul (√(1 - w))⁻¹
    have h2 := ((hasDerivAt_pow 2 y).sub_const 1).const_mul (w / 2)
    have h3 := ((((hasDerivAt_pow 4 y).fun_sub
      ((hasDerivAt_pow 2 y).const_mul 6)).add_const 3).const_mul (w ^ 2 / 8))
    refine (((h1.sub_const 1).fun_add h2).fun_sub h3).congr_deriv ?_
    set E := Real.exp (-(w * y ^ 2 / (2 * (1 - w))))
    push_cast
    rw [hs3]
    field_simp [hs.ne', hw1.ne']
    ring
  · unfold rcM3_y rcN2
    change HasDerivAt (fun t : ℝ ↦ -(w * t / √(1 - w) ^ 3)
          * Real.exp (-(w * t ^ 2 / (2 * (1 - w))))
        + w * t - (w ^ 2 / 2) * (t ^ 3 - 3 * t))
      ((w / √(1 - w) ^ 3) * (w * y ^ 2 / (1 - w) - 1)
          * Real.exp (-(w * y ^ 2 / (2 * (1 - w))))
        + w - (3 * w ^ 2 / 2) * (y ^ 2 - 1)) y
    have hlin : HasDerivAt (fun t : ℝ ↦ -(w * t / √(1 - w) ^ 3)) (-(w / √(1 - w) ^ 3)) y := by
      have hd := (((hasDerivAt_id' y).const_mul w).div_const (√(1 - w) ^ 3)).fun_neg
      exact hd.congr_deriv (by ring)
    have h1 := hlin.fun_mul (hexp y)
    have h2 := (hasDerivAt_id' y).const_mul w
    have h3 := (((hasDerivAt_pow 3 y).fun_sub
      ((hasDerivAt_id' y).const_mul 3)).const_mul (w ^ 2 / 2))
    refine ((h1.fun_add h2).fun_sub h3).congr_deriv ?_
    set E := Real.exp (-(w * y ^ 2 / (2 * (1 - w))))
    push_cast; field_simp [hs.ne', hw1.ne']; ring
  · unfold rcN2 rcN2_y
    change HasDerivAt (fun t : ℝ ↦ (w / √(1 - w) ^ 3) * (w * t ^ 2 / (1 - w) - 1)
          * Real.exp (-(w * t ^ 2 / (2 * (1 - w))))
        + w - (3 * w ^ 2 / 2) * (t ^ 2 - 1))
      ((w ^ 2 * y / √(1 - w) ^ 5) * (3 - w * y ^ 2 / (1 - w))
          * Real.exp (-(w * y ^ 2 / (2 * (1 - w))))
        - 3 * w ^ 2 * y) y
    have hquad : HasDerivAt (fun t : ℝ ↦ (w / √(1 - w) ^ 3) * (w * t ^ 2 / (1 - w) - 1))
        ((w / √(1 - w) ^ 3) * (2 * w * y / (1 - w))) y := by
      have hd := ((((hasDerivAt_pow 2 y).const_mul w).div_const (1 - w)).sub_const 1).const_mul
        (w / √(1 - w) ^ 3)
      exact hd.congr_deriv (by push_cast; ring)
    have h1 := hquad.fun_mul (hexp y)
    have h3 := ((hasDerivAt_pow 2 y).sub_const 1).const_mul (3 * w ^ 2 / 2)
    refine ((h1.add_const w).fun_sub h3).congr_deriv ?_
    set E := Real.exp (-(w * y ^ 2 / (2 * (1 - w))))
    push_cast
    rw [hs3, hs5]
    field_simp [hs.ne', hw1.ne']
    ring
  · unfold rcN2_y rcM3_yyyy
    change HasDerivAt (fun t : ℝ ↦ (w ^ 2 * t / √(1 - w) ^ 5) * (3 - w * t ^ 2 / (1 - w))
          * Real.exp (-(w * t ^ 2 / (2 * (1 - w))))
        - 3 * w ^ 2 * t)
      (w ^ 2 * (((w * y ^ 2 / (1 - w)) ^ 2 - 6 * (w * y ^ 2 / (1 - w)) + 3)
          / √(1 - w) ^ 5 * Real.exp (-(w * y ^ 2 / (2 * (1 - w)))) - 3)) y
    have hcub : HasDerivAt
        (fun t : ℝ ↦ (w ^ 2 * t / √(1 - w) ^ 5) * (3 - w * t ^ 2 / (1 - w)))
        ((w ^ 2 / √(1 - w) ^ 5) * (3 - 3 * w * y ^ 2 / (1 - w))) y := by
      have ha : HasDerivAt (fun t : ℝ ↦ w ^ 2 * t / √(1 - w) ^ 5)
          (w ^ 2 / √(1 - w) ^ 5) y := by
        have hd := ((hasDerivAt_id' y).const_mul (w ^ 2)).div_const (√(1 - w) ^ 5)
        exact hd.congr_deriv (by ring)
      have hb : HasDerivAt (fun t : ℝ ↦ 3 - w * t ^ 2 / (1 - w))
          (-(2 * w * y / (1 - w))) y := by
        have hd := (((hasDerivAt_pow 2 y).const_mul w).div_const (1 - w)).const_sub 3
        exact hd.congr_deriv (by push_cast; ring)
      exact (ha.fun_mul hb).congr_deriv (by field_simp [hs.ne', hw1.ne']; ring)
    have h1 := hcub.fun_mul (hexp y)
    have h2 := (hasDerivAt_id' y).const_mul (3 * w ^ 2)
    refine (h1.fun_sub h2).congr_deriv ?_
    set E := Real.exp (-(w * y ^ 2 / (2 * (1 - w))))
    field_simp [hs.ne', hw1.ne']; ring

private lemma poly_abs_helper (y : ℝ) :
    |y| ≤ 1 + y ^ 6 ∧ y ^ 2 ≤ 1 + y ^ 6 ∧ |y| ^ 3 ≤ 2 * (1 + y ^ 6) ∧
      y ^ 4 ≤ 2 * (1 + y ^ 6) ∧ |y| ^ 5 ≤ 2 * (1 + y ^ 6) := by
  have hy2_nn : 0 ≤ y ^ 2 := sq_nonneg y
  have hy6_nn : 0 ≤ y ^ 6 := by positivity
  have h1 : |y| ≤ 1 + y ^ 2 := by nlinarith [sq_nonneg (|y| - 1), sq_abs y]
  have h2 : y ^ 2 ≤ 1 + y ^ 6 := by
    by_cases h : y ^ 2 ≤ 1
    · linarith
    · have hgt : 1 < y ^ 2 := lt_of_not_ge h
      have : y ^ 2 ≤ (y ^ 2) ^ 3 := by nlinarith [sq_nonneg (y ^ 2 - 1)]
      linarith [show (y ^ 2) ^ 3 = y ^ 6 by ring]
  have h0 : |y| ≤ 1 + y ^ 6 := by
    by_cases h : |y| ≤ 1
    · linarith
    · have hgt : 1 < |y| := lt_of_not_ge h
      have hpow : |y| ≤ |y| ^ 6 := le_self_pow₀ hgt.le (by decide)
      have habs6 : |y| ^ 6 = y ^ 6 := by
        calc |y| ^ 6 = (|y| ^ 2) ^ 3 := by ring
          _ = (y ^ 2) ^ 3 := by rw [sq_abs]
          _ = y ^ 6 := by ring
      linarith
  have h3 : |y| ^ 3 ≤ 1 + y ^ 6 := by
    have habs6 : (|y| ^ 3) ^ 2 = y ^ 6 := by
      calc (|y| ^ 3) ^ 2 = (|y| ^ 2) ^ 3 := by ring
        _ = y ^ 6 := by rw [sq_abs]; ring
    nlinarith [sq_nonneg (|y| ^ 3 - 1)]
  have h4 : y ^ 4 ≤ 1 + y ^ 6 := by
    by_cases h : y ^ 2 ≤ 1
    · have : y ^ 4 ≤ 1 := by nlinarith [sq_nonneg y]
      linarith
    · have hgt : 1 < y ^ 2 := lt_of_not_ge h
      have : y ^ 4 ≤ y ^ 6 := by
        nlinarith [mul_nonneg (sub_nonneg.mpr hgt.le) (pow_nonneg hy2_nn 2)]
      linarith
  have h5 : |y| ^ 5 ≤ 1 + y ^ 6 := by
    by_cases h : |y| ≤ 1
    · have : |y| ^ 5 ≤ 1 := pow_le_one₀ (abs_nonneg y) h
      linarith
    · have hgt : 1 < |y| := lt_of_not_ge h
      have hpow : |y| ^ 5 ≤ |y| ^ 6 := pow_le_pow_right₀ hgt.le (by decide)
      have habs6 : |y| ^ 6 = y ^ 6 := by
        calc |y| ^ 6 = (|y| ^ 2) ^ 3 := by ring
          _ = y ^ 6 := by rw [sq_abs]; ring
      linarith
  exact ⟨h0, h2, by linarith, by linarith, by linarith⟩

private lemma rcM3_le_near_zero_part1 {z : ℝ} (hz0 : 0 ≤ z) (hz_half : z ≤ 1 / 2) (y : ℝ) :
    |rcM3 z y| ≤ 20 * z ^ 18 * (1 + y ^ 6) ∧
    |rcM3_y z y| ≤ 40 * z ^ 18 * (1 + y ^ 6) ∧
    |rcN2 z y| ≤ 60 * z ^ 18 * (1 + y ^ 6) := by
  set w := z ^ 6
  have hw0 : 0 ≤ w := pow_nonneg hz0 6
  have hw_le : w ≤ 1 / 64 := (pow_le_pow_left₀ hz0 hz_half 6).trans_eq (by norm_num)
  have hw1 : 63 / 64 ≤ 1 - w := by linarith
  have hw1_pos : 0 < 1 - w := by linarith
  have hs_pos : 0 < √(1 - w) := Real.sqrt_pos.mpr hw1_pos
  set u := w * y ^ 2 / (2 * (1 - w))
  have hu0 : 0 ≤ u := by positivity
  have hu_le : u ≤ w * y ^ 2 := by
    dsimp only [u]; rw [div_le_iff₀ (by positivity)]
    nlinarith only [hw1, mul_nonneg hw0 (sq_nonneg y)]
  set E := Real.exp (-u)
  have hE0 : 0 < E := Real.exp_pos (-u)
  have hE1 : E ≤ 1 := Real.exp_le_one_iff.mpr (neg_nonpos.mpr hu0)
  obtain ⟨⟨hb0_0, hb0_1⟩, ⟨hb1_0, hb1_1⟩, ⟨hb2_0, hb2_1⟩⟩ := exp_neg_taylor_bounds hu0
  obtain ⟨ha0, ha1, ha2⟩ := inv_sqrt_taylor_bounds hw0 hw_le
  obtain ⟨hy1, hy2, hy3, hy4, hy5⟩ := poly_abs_helper y
  have hw3_eq : w ^ 3 = z ^ 18 := by dsimp only [w]; ring
  set a0 := (√(1 - w))⁻¹ - (1 + w / 2 + 3 * w ^ 2 / 8)
  set a1 := (√(1 - w) ^ 3)⁻¹ - (1 + 3 * w / 2)
  set a2 := (√(1 - w) ^ 5)⁻¹ - 1
  set b0 := E - 1
  set b1 := E - (1 - u)
  set b2 := E - (1 - u + u ^ 2 / 2)
  have hb0_abs : |b0| ≤ w * y ^ 2 := by
    rw [show |b0| = 1 - E by dsimp only [b0]; rw [abs_sub_comm, abs_of_nonneg hb0_0]]
    exact hb0_1.trans hu_le
  have hb1_abs : |b1| ≤ w ^ 2 * y ^ 4 / 2 := by
    rw [show |b1| = b1 from abs_of_nonneg hb1_0]
    have hu2 : u ^ 2 ≤ (w * y ^ 2) ^ 2 := pow_le_pow_left₀ hu0 hu_le 2
    linarith only [hb1_1, hu2, show (w * y ^ 2) ^ 2 = w ^ 2 * y ^ 4 by ring]
  have hb2_abs : |b2| ≤ w ^ 3 * y ^ 6 / 6 := by
    have hb2_eq : |b2| = (1 - u + u ^ 2 / 2) - E := by
      dsimp only [b2]; rw [abs_sub_comm, abs_of_nonneg hb2_0]
    rw [hb2_eq]
    have hu3 : u ^ 3 ≤ (w * y ^ 2) ^ 3 := pow_le_pow_left₀ hu0 hu_le 3
    linarith only [hb2_1, hu3, show (w * y ^ 2) ^ 3 = w ^ 3 * y ^ 6 by ring]
  refine ⟨?_, ?_, ?_⟩
  · have hid : rcM3 z y
        = a0 * E + (1 + w / 2 + 3 * w ^ 2 / 8) * b2
          + w ^ 3 * ((-60 * (1 - w) * y ^ 2
              + (20 - 5 * w) * y ^ 4) / (64 * (1 - w) ^ 2)) := by
      change (√(1 - w))⁻¹ * E - 1 + (w / 2) * (y ^ 2 - 1)
          - (w ^ 2 / 8) * (y ^ 4 - 6 * y ^ 2 + 3) = _
      dsimp only [a0, b2, u]
      field_simp [hw1_pos.ne']
      ring
    rw [hid, ← hw3_eq]
    have t1 : |a0 * E| ≤ w ^ 3 := by
      rw [abs_mul, abs_of_pos hE0]
      exact (mul_le_mul ha0 hE1 hE0.le (pow_nonneg hw0 3)).trans_eq (mul_one _)
    have t2 : |(1 + w / 2 + 3 * w ^ 2 / 8) * b2| ≤ w ^ 3 * y ^ 6 := by
      rw [abs_mul, abs_of_pos (a := 1 + w / 2 + 3 * w ^ 2 / 8) (by positivity)]
      have hc : 1 + w / 2 + 3 * w ^ 2 / 8 ≤ 2 := by nlinarith only [hw0, hw_le]
      have hm := mul_le_mul hc hb2_abs (abs_nonneg b2) zero_le_two
      have hw3y6 : 0 ≤ w ^ 3 * y ^ 6 := by positivity
      linarith only [hm, hw3y6]
    have t3 : |w ^ 3 * ((-60 * (1 - w) * y ^ 2
          + (20 - 5 * w) * y ^ 4) / (64 * (1 - w) ^ 2))|
        ≤ 4 * w ^ 3 * (1 + y ^ 6) := by
      rw [abs_mul, abs_div, abs_of_nonneg (pow_nonneg hw0 3),
        abs_of_pos (a := 64 * (1 - w) ^ 2) (by positivity)]
      have hnum : |-60 * (1 - w) * y ^ 2 + (20 - 5 * w) * y ^ 4|
          ≤ 100 * (1 + y ^ 6) := by
        have c1 : 0 ≤ 60 * (1 - w) ∧ 60 * (1 - w) ≤ 60 :=
          ⟨by positivity, by linarith only [hw0]⟩
        have c2 : 0 ≤ 20 - 5 * w ∧ 20 - 5 * w ≤ 20 :=
          ⟨by linarith only [hw_le], by linarith only [hw0]⟩
        have hab := abs_add_le (-60 * (1 - w) * y ^ 2) ((20 - 5 * w) * y ^ 4)
        rw [show |-60 * (1 - w) * y ^ 2| = (60 * (1 - w)) * y ^ 2 by
              rw [show -60 * (1 - w) * y ^ 2 = -((60 * (1 - w)) * y ^ 2) by ring,
                abs_neg, abs_of_nonneg (mul_nonneg c1.1 (sq_nonneg y))],
          abs_of_nonneg (a := (20 - 5 * w) * y ^ 4)
            (mul_nonneg c2.1 (by positivity))] at hab
        have m1 := mul_le_mul_of_nonneg_right c1.2 (sq_nonneg y)
        have m2 := mul_le_mul_of_nonneg_right c2.2 (by positivity : 0 ≤ y ^ 4)
        linarith only [hab, m1, m2, hy2, hy4]
      have hden : 32 ≤ 64 * (1 - w) ^ 2 := by nlinarith only [hw1]
      have hq : |-60 * (1 - w) * y ^ 2 + (20 - 5 * w) * y ^ 4|
          / (64 * (1 - w) ^ 2) ≤ 4 * (1 + y ^ 6) := by
        rw [div_le_iff₀ (by positivity)]
        have hm := mul_le_mul_of_nonneg_left hden (show (0 : ℝ) ≤ 4 * (1 + y ^ 6) by positivity)
        linarith only [hnum, hm, show (0 : ℝ) ≤ 1 + y ^ 6 by positivity]
      exact (mul_le_mul_of_nonneg_left hq (pow_nonneg hw0 3)).trans_eq (by ring)
    have hab1 := abs_add_le (a0 * E + (1 + w / 2 + 3 * w ^ 2 / 8) * b2)
      (w ^ 3 * ((-60 * (1 - w) * y ^ 2 + (20 - 5 * w) * y ^ 4) / (64 * (1 - w) ^ 2)))
    have hab2 := abs_add_le (a0 * E) ((1 + w / 2 + 3 * w ^ 2 / 8) * b2)
    have hw3_nn : 0 ≤ w ^ 3 := pow_nonneg hw0 3
    have hw3y6_nn : 0 ≤ w ^ 3 * y ^ 6 := by positivity
    linarith only [hab1, hab2, t1, t2, t3, hw3_nn, hw3y6_nn]
  · have hid : rcM3_y z y
        = -(w * y * a1 * E) - w * y * (1 + 3 * w / 2) * b1
          + w ^ 3 * (5 * y ^ 3 / (4 * (1 - w))) := by
      change -(w * y / √(1 - w) ^ 3) * E + w * y - (w ^ 2 / 2) * (y ^ 3 - 3 * y) = _
      rw [div_eq_mul_inv (w * y) (√(1 - w) ^ 3)]
      dsimp only [a1, b1, u]
      field_simp [hw1_pos.ne']
      ring
    rw [hid, ← hw3_eq]
    have t1 : |-(w * y * a1 * E)| ≤ 6 * w ^ 3 * (1 + y ^ 6) := by
      rw [abs_neg, abs_mul, abs_mul, abs_mul, abs_of_nonneg hw0, abs_of_pos hE0]
      have hm1 := mul_le_mul_of_nonneg_left ha1 (mul_nonneg hw0 (abs_nonneg y))
      have hm2 := mul_le_mul hm1 hE1 hE0.le (by positivity)
      have hrew : w * |y| * (6 * w ^ 2) * 1 = 6 * w ^ 3 * |y| := by ring
      rw [hrew] at hm2
      have hm3 := mul_le_mul_of_nonneg_left hy1 (by positivity : 0 ≤ 6 * w ^ 3)
      linarith only [hm2, hm3]
    have t2 : |w * y * (1 + 3 * w / 2) * b1| ≤ 2 * w ^ 3 * (1 + y ^ 6) := by
      rw [abs_mul, abs_mul, abs_mul, abs_of_nonneg hw0,
        abs_of_pos (a := 1 + 3 * w / 2) (by positivity)]
      have hc : 1 + 3 * w / 2 ≤ 2 := by linarith only [hw_le]
      have h1 : w * |y| * (1 + 3 * w / 2) * |b1| ≤ w * |y| * 2 * (w ^ 2 * y ^ 4 / 2) := by
        have hm1 := mul_le_mul hc hb1_abs (abs_nonneg b1) zero_le_two
        calc
          w * |y| * (1 + 3 * w / 2) * |b1|
            = w * |y| * ((1 + 3 * w / 2) * |b1|) := by ring
          _ ≤ w * |y| * (2 * (w ^ 2 * y ^ 4 / 2)) :=
              mul_le_mul_of_nonneg_left hm1 (mul_nonneg hw0 (abs_nonneg y))
          _ = w * |y| * 2 * (w ^ 2 * y ^ 4 / 2) := by ring
      have hy5_eq : |y| * y ^ 4 = |y| ^ 5 := by
        have : y ^ 4 = |y| ^ 4 := by
          calc y ^ 4 = (y ^ 2) ^ 2 := by ring
            _ = (|y| ^ 2) ^ 2 := by rw [sq_abs]
            _ = |y| ^ 4 := by ring
        rw [this]; ring
      have h2 : w * |y| * 2 * (w ^ 2 * y ^ 4 / 2) = w ^ 3 * |y| ^ 5 := by rw [← hy5_eq]; ring
      rw [h2] at h1
      have hm3 := mul_le_mul_of_nonneg_left hy5 (pow_nonneg hw0 3)
      linarith only [h1, hm3]
    have t3 : |w ^ 3 * (5 * y ^ 3 / (4 * (1 - w)))| ≤ 4 * w ^ 3 * (1 + y ^ 6) := by
      rw [abs_mul, abs_div, abs_of_nonneg (pow_nonneg hw0 3),
        abs_of_pos (a := 4 * (1 - w)) (by positivity), abs_mul,
        abs_of_pos (a := (5 : ℝ)) (by norm_num), abs_pow]
      have hden : 3 ≤ 4 * (1 - w) := by linarith only [hw1]
      have hq : 5 * |y| ^ 3 / (4 * (1 - w)) ≤ 4 * (1 + y ^ 6) := by
        rw [div_le_iff₀ (by positivity)]
        have hm := mul_le_mul_of_nonneg_left hden (show (0 : ℝ) ≤ 4 * (1 + y ^ 6) by positivity)
        linarith only [hy3, hm, show (0 : ℝ) ≤ 1 + y ^ 6 by positivity]
      exact (mul_le_mul_of_nonneg_left hq (pow_nonneg hw0 3)).trans_eq (by ring)
    have hab1 := abs_add_le (-(w * y * a1 * E) - w * y * (1 + 3 * w / 2) * b1)
      (w ^ 3 * (5 * y ^ 3 / (4 * (1 - w))))
    have hab2 := abs_sub_le_add (-(w * y * a1 * E)) (w * y * (1 + 3 * w / 2) * b1)
    have hw3_y : 0 ≤ w ^ 3 * (1 + y ^ 6) := by positivity
    linarith only [hab1, hab2, t1, t2, t3, hw3_y]
  · have hs5_eq : √(1 - w) ^ 3 * (1 - w) = √(1 - w) ^ 5 := by
      calc √(1 - w) ^ 3 * (1 - w) = √(1 - w) ^ 3 * √(1 - w) ^ 2 := by
            rw [Real.sq_sqrt hw1_pos.le]
        _ = √(1 - w) ^ 5 := by ring
    have hid : rcN2 z y
        = w ^ 2 * y ^ 2 * (a2 * E + b0) - w * a1 * E - w * (1 + 3 * w / 2) * b1
          + w ^ 3 * (5 * y ^ 2 / (4 * (1 - w))) := by
      have h1 : (w / √(1 - w) ^ 3) * (w * y ^ 2 / (1 - w) - 1)
          = w ^ 2 * y ^ 2 * (√(1 - w) ^ 5)⁻¹ - w * (√(1 - w) ^ 3)⁻¹ := by
        rw [← hs5_eq]; field_simp [hs_pos.ne', hw1_pos.ne']
      change (w / √(1 - w) ^ 3) * (w * y ^ 2 / (1 - w) - 1) * E
          + w - (3 * w ^ 2 / 2) * (y ^ 2 - 1) = _
      rw [h1]
      dsimp only [u, a1, a2, b0, b1]
      field_simp [hw1_pos.ne']
      ring
    rw [hid, ← hw3_eq]
    have t1 : |w ^ 2 * y ^ 2 * (a2 * E + b0)| ≤ 22 * w ^ 3 * (1 + y ^ 6) := by
      rw [abs_mul, abs_mul, abs_of_nonneg (sq_nonneg w), abs_of_nonneg (sq_nonneg y)]
      have hsum : |a2 * E + b0| ≤ 10 * w + w * y ^ 2 := by
        have hab := abs_add_le (a2 * E) b0
        have ha2E : |a2 * E| ≤ 10 * w := by
          rw [abs_mul, abs_of_pos hE0]
          have hm := mul_le_mul ha2 hE1 hE0.le (by positivity)
          linarith only [hm]
        linarith only [hab, ha2E, hb0_abs]
      have hm := mul_le_mul_of_nonneg_left hsum (mul_nonneg (sq_nonneg w) (sq_nonneg y))
      have hrew : w ^ 2 * y ^ 2 * (10 * w + w * y ^ 2)
          = 10 * (w ^ 3 * y ^ 2) + w ^ 3 * y ^ 4 := by ring
      rw [hrew] at hm
      have m_y2 := mul_le_mul_of_nonneg_left hy2 (pow_nonneg hw0 3)
      have m_y4 := mul_le_mul_of_nonneg_left hy4 (pow_nonneg hw0 3)
      have hw3_y : 0 ≤ w ^ 3 * (1 + y ^ 6) := by positivity
      linarith only [hm, m_y2, m_y4, hw3_y]
    have t2 : |w * a1 * E| ≤ 6 * w ^ 3 * (1 + y ^ 6) := by
      rw [abs_mul, abs_mul, abs_of_nonneg hw0, abs_of_pos hE0]
      have hm1 := mul_le_mul_of_nonneg_left ha1 hw0
      have hm2 := mul_le_mul hm1 hE1 hE0.le (by positivity)
      have hrew : w * (6 * w ^ 2) * 1 = 6 * w ^ 3 := by ring
      rw [hrew] at hm2
      have hw3y6 : 0 ≤ w ^ 3 * y ^ 6 := by positivity
      linarith only [hm2, hw3y6]
    have t3 : |w * (1 + 3 * w / 2) * b1| ≤ 2 * w ^ 3 * (1 + y ^ 6) := by
      rw [abs_mul, abs_mul, abs_of_nonneg hw0,
        abs_of_pos (a := 1 + 3 * w / 2) (by positivity)]
      have hc : 1 + 3 * w / 2 ≤ 2 := by linarith only [hw_le]
      have hm := mul_le_mul hc hb1_abs (abs_nonneg b1) zero_le_two
      have hm2 := mul_le_mul_of_nonneg_left hm hw0
      have hrew : w * (2 * (w ^ 2 * y ^ 4 / 2)) = w ^ 3 * y ^ 4 := by ring
      rw [hrew] at hm2
      have m_y4 := mul_le_mul_of_nonneg_left hy4 (pow_nonneg hw0 3)
      linarith only [hm2, m_y4]
    have t4 : |w ^ 3 * (5 * y ^ 2 / (4 * (1 - w)))| ≤ 2 * w ^ 3 * (1 + y ^ 6) := by
      rw [abs_mul, abs_div, abs_of_nonneg (pow_nonneg hw0 3),
        abs_of_nonneg (a := 5 * y ^ 2) (by positivity),
        abs_of_pos (a := 4 * (1 - w)) (by positivity)]
      have hq : 5 * y ^ 2 / (4 * (1 - w)) ≤ 2 * (1 + y ^ 6) := by
        rw [div_le_iff₀ (by positivity)]
        have hden : 3 ≤ 4 * (1 - w) := by linarith only [hw1]
        have hm := mul_le_mul_of_nonneg_left hden (show (0 : ℝ) ≤ 2 * (1 + y ^ 6) by positivity)
        linarith only [hm, hy2, show (0 : ℝ) ≤ 1 + y ^ 6 by positivity]
      exact (mul_le_mul_of_nonneg_left hq (pow_nonneg hw0 3)).trans_eq (by ring)
    have hab1 := abs_add_le
      (w ^ 2 * y ^ 2 * (a2 * E + b0) - w * a1 * E - w * (1 + 3 * w / 2) * b1)
      (w ^ 3 * (5 * y ^ 2 / (4 * (1 - w))))
    have hab2 := abs_sub_le_add (w ^ 2 * y ^ 2 * (a2 * E + b0) - w * a1 * E)
      (w * (1 + 3 * w / 2) * b1)
    have hab3 := abs_sub_le_add (w ^ 2 * y ^ 2 * (a2 * E + b0)) (w * a1 * E)
    have hw3_y : 0 ≤ w ^ 3 * (1 + y ^ 6) := by positivity
    linarith only [hab1, hab2, hab3, t1, t2, t3, t4, hw3_y]

private lemma rcM3_le_near_zero_part2 {z : ℝ} (hz0 : 0 ≤ z) (hz_half : z ≤ 1 / 2) (y : ℝ) :
    |rcN2_y z y| ≤ 120 * z ^ 18 * (1 + y ^ 6) ∧
    |rcM3_yyyy z y| ≤ 200 * z ^ 18 * (1 + y ^ 6) := by
  set w := z ^ 6
  have hw0 : 0 ≤ w := pow_nonneg hz0 6
  have hw_le : w ≤ 1 / 64 := (pow_le_pow_left₀ hz0 hz_half 6).trans_eq (by norm_num)
  have hw1 : 63 / 64 ≤ 1 - w := by linarith
  have hw1_pos : 0 < 1 - w := by linarith
  have hs_pos : 0 < √(1 - w) := Real.sqrt_pos.mpr hw1_pos
  obtain ⟨_, _, ha2⟩ := inv_sqrt_taylor_bounds hw0 hw_le
  have hs5_inv_le : (√(1 - w) ^ 5)⁻¹ ≤ 2 := by rw [abs_le] at ha2; linarith
  set u := w * y ^ 2 / (2 * (1 - w))
  have hu0 : 0 ≤ u := by positivity
  have hu_le : u ≤ w * y ^ 2 := by
    dsimp only [u]; rw [div_le_iff₀ (by positivity)]
    nlinarith only [hw1, mul_nonneg hw0 (sq_nonneg y)]
  set E := Real.exp (-u)
  have hE0 : 0 < E := Real.exp_pos (-u)
  have hE1 : E ≤ 1 := Real.exp_le_one_iff.mpr (neg_nonpos.mpr hu0)
  obtain ⟨⟨hb0_0, hb0_1⟩, _, _⟩ := exp_neg_taylor_bounds hu0
  obtain ⟨hy1, hy2, hy3, hy4, _⟩ := poly_abs_helper y
  have hw3_eq : w ^ 3 = z ^ 18 := by dsimp only [w]; ring
  set a2 := (√(1 - w) ^ 5)⁻¹ - 1
  set b0 := E - 1
  have hb0_abs : |b0| ≤ w * y ^ 2 := by
    rw [show |b0| = 1 - E by dsimp only [b0]; rw [abs_sub_comm, abs_of_nonneg hb0_0]]
    exact hb0_1.trans hu_le
  have hsum : |a2 * E + b0| ≤ 10 * w + w * y ^ 2 := by
    have hab := abs_add_le (a2 * E) b0
    have ha2E : |a2 * E| ≤ 10 * w := by
      rw [abs_mul, abs_of_pos hE0]
      have hm := mul_le_mul ha2 hE1 hE0.le (by positivity)
      linarith only [hm]
    linarith only [hab, ha2E, hb0_abs]
  have h1w_inv : (1 - w)⁻¹ ≤ 2 := by
    rw [inv_le_comm₀ hw1_pos zero_lt_two]; linarith only [hw1]
  refine ⟨?_, ?_⟩
  · have hid : rcN2_y z y
        = 3 * w ^ 2 * y * (a2 * E + b0)
          - w ^ 3 * (y ^ 3 / ((1 - w) * √(1 - w) ^ 5)) * E := by
      change (w ^ 2 * y / √(1 - w) ^ 5) * (3 - w * y ^ 2 / (1 - w)) * E - 3 * w ^ 2 * y = _
      dsimp only [a2, b0]
      simp only [inv_eq_one_div]
      field_simp [hs_pos.ne', hw1_pos.ne']
      ring
    rw [hid, ← hw3_eq]
    have t1 : |3 * w ^ 2 * y * (a2 * E + b0)| ≤ 40 * w ^ 3 * (1 + y ^ 6) := by
      rw [abs_mul, abs_mul, abs_of_nonneg (a := 3 * w ^ 2) (by positivity)]
      have hm := mul_le_mul_of_nonneg_left hsum
        (mul_nonneg (by positivity : 0 ≤ 3 * w ^ 2) (abs_nonneg y))
      have h3eq : 3 * w ^ 2 * |y| * (10 * w + w * y ^ 2)
          = 30 * (w ^ 3 * |y|) + 3 * (w ^ 3 * |y| ^ 3) := by rw [← sq_abs y]; ring
      rw [h3eq] at hm
      have m_y1 := mul_le_mul_of_nonneg_left hy1 (pow_nonneg hw0 3)
      have m_y3 := mul_le_mul_of_nonneg_left hy3 (pow_nonneg hw0 3)
      have hw3_y : 0 ≤ w ^ 3 * (1 + y ^ 6) := by positivity
      linarith only [hm, m_y1, m_y3, hw3_y]
    have t2 : |w ^ 3 * (y ^ 3 / ((1 - w) * √(1 - w) ^ 5)) * E| ≤ 8 * w ^ 3 * (1 + y ^ 6) := by
      rw [abs_mul, abs_mul, abs_div, abs_of_nonneg (pow_nonneg hw0 3), abs_pow,
        abs_of_pos (a := (1 - w) * √(1 - w) ^ 5) (by positivity), abs_of_pos hE0]
      have hinv : ((1 - w) * √(1 - w) ^ 5)⁻¹ ≤ 4 := by
        rw [mul_inv]
        exact (mul_le_mul h1w_inv hs5_inv_le (by positivity) zero_le_two).trans_eq (by norm_num)
      have hq : |y| ^ 3 / ((1 - w) * √(1 - w) ^ 5) ≤ 8 * (1 + y ^ 6) := by
        rw [div_eq_mul_inv]
        exact (mul_le_mul hy3 hinv (by positivity) (by positivity)).trans_eq (by ring)
      have hm := mul_le_mul_of_nonneg_left hq (pow_nonneg hw0 3)
      exact (mul_le_mul hm hE1 hE0.le (by positivity)).trans_eq (by ring)
    have hab := abs_sub_le_add (3 * w ^ 2 * y * (a2 * E + b0))
      (w ^ 3 * (y ^ 3 / ((1 - w) * √(1 - w) ^ 5)) * E)
    have hw3_y : 0 ≤ w ^ 3 * (1 + y ^ 6) := by positivity
    linarith only [hab, t1, t2, hw3_y]
  · have hid : rcM3_yyyy z y
        = 3 * w ^ 2 * (a2 * E + b0)
          + w ^ 3 * ((w * y ^ 4 / (1 - w) ^ 2 - 6 * y ^ 2 / (1 - w))
              * (√(1 - w) ^ 5)⁻¹ * E) := by
      change w ^ 2 * (((w * y ^ 2 / (1 - w)) ^ 2 - 6 * (w * y ^ 2 / (1 - w)) + 3)
          / √(1 - w) ^ 5 * E - 3) = _
      dsimp only [a2, b0]
      simp only [inv_eq_one_div]
      field_simp [hs_pos.ne', hw1_pos.ne']
      ring
    rw [hid, ← hw3_eq]
    have t1 : |3 * w ^ 2 * (a2 * E + b0)| ≤ 36 * w ^ 3 * (1 + y ^ 6) := by
      rw [abs_mul, abs_of_nonneg (a := 3 * w ^ 2) (by positivity)]
      have hm := mul_le_mul_of_nonneg_left hsum (by positivity : 0 ≤ 3 * w ^ 2)
      have hrew : 3 * w ^ 2 * (10 * w + w * y ^ 2) = 30 * w ^ 3 + 3 * (w ^ 3 * y ^ 2) := by ring
      rw [hrew] at hm
      have m_y2 := mul_le_mul_of_nonneg_left hy2 (pow_nonneg hw0 3)
      have hw3_nn : 0 ≤ w ^ 3 := pow_nonneg hw0 3
      have hw3y6 : 0 ≤ w ^ 3 * y ^ 6 := by positivity
      linarith only [hm, m_y2, hw3_nn, hw3y6]
    have t2 : |w ^ 3 * ((w * y ^ 4 / (1 - w) ^ 2 - 6 * y ^ 2 / (1 - w))
          * (√(1 - w) ^ 5)⁻¹ * E)| ≤ 50 * w ^ 3 * (1 + y ^ 6) := by
      rw [abs_mul, abs_mul, abs_mul, abs_of_nonneg (pow_nonneg hw0 3),
        abs_of_pos (a := (√(1 - w) ^ 5)⁻¹) (by positivity), abs_of_pos hE0]
      have h1w2_inv : ((1 - w) ^ 2)⁻¹ ≤ 4 := by
        rw [← inv_pow]
        exact (pow_le_pow_left₀ (by positivity) h1w_inv 2).trans_eq (by norm_num)
      have hsub : |w * y ^ 4 / (1 - w) ^ 2 - 6 * y ^ 2 / (1 - w)| ≤ 24 * (1 + y ^ 6) := by
        rw [div_eq_mul_inv, div_eq_mul_inv]
        have hab := abs_sub_le_add (w * y ^ 4 * ((1 - w) ^ 2)⁻¹) (6 * y ^ 2 * (1 - w)⁻¹)
        rw [abs_of_nonneg (a := w * y ^ 4 * ((1 - w) ^ 2)⁻¹) (by positivity),
          abs_of_nonneg (a := 6 * y ^ 2 * (1 - w)⁻¹) (by positivity)] at hab
        have m1 : w * y ^ 4 ≤ 1 * (2 * (1 + y ^ 6)) :=
          mul_le_mul (hw_le.trans (by norm_num)) hy4 (by positivity) zero_le_one
        have m1' := mul_le_mul m1 h1w2_inv (by positivity) (by positivity)
        have m2 := mul_le_mul (mul_le_mul_of_nonneg_left hy2 (by norm_num : (0 : ℝ) ≤ 6))
          h1w_inv (by positivity) (by positivity)
        have hy6 : 0 ≤ y ^ 6 := by positivity
        linarith only [hab, m1', m2, hy6]
      have hprod : |w * y ^ 4 / (1 - w) ^ 2 - 6 * y ^ 2 / (1 - w)|
          * (√(1 - w) ^ 5)⁻¹ * E ≤ 48 * (1 + y ^ 6) := by
        have hm1 := mul_le_mul hsub hs5_inv_le (by positivity) (by positivity)
        have hm2 := mul_le_mul hm1 hE1 hE0.le (by positivity)
        linarith only [hm2]
      have hm := mul_le_mul_of_nonneg_left hprod (pow_nonneg hw0 3)
      have hw3_y : 0 ≤ w ^ 3 * (1 + y ^ 6) := by positivity
      linarith only [hm, hw3_y]
    have hab := abs_add_le (3 * w ^ 2 * (a2 * E + b0))
      (w ^ 3 * ((w * y ^ 4 / (1 - w) ^ 2 - 6 * y ^ 2 / (1 - w)) * (√(1 - w) ^ 5)⁻¹ * E))
    have hw3_y : 0 ≤ w ^ 3 * (1 + y ^ 6) := by positivity
    linarith only [hab, t1, t2, hw3_y]

/-- Near-zero `O(z¹⁸)` bounds for `rcM3`, `rcM3_y`, `rcN2`, `rcN2_y`, `rcM3_yyyy` on `[0, 1/2]`. -/
private lemma rcM3_family_le_near_zero {z : ℝ} (hz0 : 0 ≤ z) (hz_half : z ≤ 1 / 2) (y : ℝ) :
    |rcM3 z y| ≤ 20 * z ^ 18 * (1 + y ^ 6) ∧
    |rcM3_y z y| ≤ 40 * z ^ 18 * (1 + y ^ 6) ∧
    |rcN2 z y| ≤ 60 * z ^ 18 * (1 + y ^ 6) ∧
    |rcN2_y z y| ≤ 120 * z ^ 18 * (1 + y ^ 6) ∧
    |rcM3_yyyy z y| ≤ 200 * z ^ 18 * (1 + y ^ 6) := by
  obtain ⟨h0, h1, h2⟩ := rcM3_le_near_zero_part1 hz0 hz_half y
  obtain ⟨h3, h4⟩ := rcM3_le_near_zero_part2 hz0 hz_half y
  exact ⟨h0, h1, h2, h3, h4⟩

/-- Near-one `O((1 - z)^{-p/2})` bounds uniformly in `y ∈ ℝ` for `z ∈ (0, 1)`. -/
private lemma rcM3_family_le_near_one {z : ℝ} (hz0 : 0 ≤ z) (hz1 : z < 1) (y : ℝ) :
    |rcM3 z y| ≤ 6 * (√(1 - z))⁻¹ * (1 + y ^ 6) ∧
    |y * rcM3_y z y| ≤ 6 * (√(1 - z))⁻¹ * (1 + y ^ 6) ∧
    |rcM3_y z y| ≤ 6 * (√(1 - z) ^ 3)⁻¹ * (1 + y ^ 6) ∧
    |rcN2 z y| ≤ 8 * (√(1 - z) ^ 3)⁻¹ * (1 + y ^ 6) ∧
    |y * rcN2_y z y| ≤ 16 * (√(1 - z) ^ 3)⁻¹ * (1 + y ^ 6) ∧
    |rcN2_y z y| ≤ 16 * (√(1 - z) ^ 5)⁻¹ * (1 + y ^ 6) ∧
    |rcM3_yyyy z y| ≤ 26 * (√(1 - z) ^ 5)⁻¹ := by
  set w := z ^ 6
  have hw0 : 0 ≤ w := pow_nonneg hz0 6
  have hw_le1 : w ≤ 1 := pow_le_one₀ hz0 hz1.le
  have h1z_pos : 0 < 1 - z := sub_pos.mpr hz1
  have h1w_pos : 0 < 1 - w := one_sub_z6_pos hz0 hz1
  have h1z_le_1w : 1 - z ≤ 1 - w := one_sub_z_le_one_sub_z6 hz0 hz1.le
  have hs_le : √(1 - z) ≤ √(1 - w) := Real.sqrt_le_sqrt h1z_le_1w
  have hsz_pos : 0 < √(1 - z) := Real.sqrt_pos.mpr h1z_pos
  have hsw_pos : 0 < √(1 - w) := Real.sqrt_pos.mpr h1w_pos
  have hsz_le1 : √(1 - z) ≤ 1 := by
    calc √(1 - z) ≤ √1 := Real.sqrt_le_sqrt (by linarith)
      _ = 1 := Real.sqrt_one
  have hinv1 : (√(1 - w))⁻¹ ≤ (√(1 - z))⁻¹ := inv_anti₀ hsz_pos hs_le
  have hinv3 : (√(1 - w) ^ 3)⁻¹ ≤ (√(1 - z) ^ 3)⁻¹ :=
    inv_anti₀ (pow_pos hsz_pos 3) (pow_le_pow_left₀ hsz_pos.le hs_le 3)
  have hinv5 : (√(1 - w) ^ 5)⁻¹ ≤ (√(1 - z) ^ 5)⁻¹ :=
    inv_anti₀ (pow_pos hsz_pos 5) (pow_le_pow_left₀ hsz_pos.le hs_le 5)
  have h1_le_inv1 : 1 ≤ (√(1 - z))⁻¹ := (one_le_inv₀ hsz_pos).mpr hsz_le1
  have h1_le_inv3 : 1 ≤ (√(1 - z) ^ 3)⁻¹ :=
    (one_le_inv₀ (pow_pos hsz_pos 3)).mpr (pow_le_one₀ hsz_pos.le hsz_le1)
  have h1_le_inv5 : 1 ≤ (√(1 - z) ^ 5)⁻¹ :=
    (one_le_inv₀ (pow_pos hsz_pos 5)).mpr (pow_le_one₀ hsz_pos.le hsz_le1)
  set u := w * y ^ 2 / (2 * (1 - w))
  have hu0 : 0 ≤ u := by positivity
  set E := Real.exp (-u)
  have hE0 : 0 < E := Real.exp_pos (-u)
  have hE1 : E ≤ 1 := Real.exp_le_one_iff.mpr (neg_nonpos.mpr hu0)
  obtain ⟨huE_raw, hu2E_raw⟩ := mul_exp_neg_bounds hu0
  have huE : u * E ≤ 1 := huE_raw
  have hu2E : u ^ 2 * E ≤ 2 := hu2E_raw
  obtain ⟨hy1, hy2, hy3, hy4, _⟩ := poly_abs_helper y
  have h2u : w * y ^ 2 / (1 - w) = 2 * u := by simp only [u]; field_simp [h1w_pos.ne']
  have hsw2 : √(1 - w) ^ 2 = 1 - w := Real.sq_sqrt h1w_pos.le
  obtain ⟨hs3, _, hs5, _, _, _⟩ := sqrt_z6_pows hsw2
  have hy6_nn : 0 ≤ y ^ 6 := by positivity
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · -- `|rcM3 z y|`
    change |(√(1 - w))⁻¹ * E - 1 + (w / 2) * (y ^ 2 - 1)
        - (w ^ 2 / 8) * (y ^ 4 - 6 * y ^ 2 + 3)| ≤ 6 * (√(1 - z))⁻¹ * (1 + y ^ 6)
    have t1 : |(√(1 - w))⁻¹ * E| ≤ (√(1 - z))⁻¹ := by
      rw [abs_mul, abs_of_pos (inv_pos.mpr hsw_pos), abs_of_pos hE0]
      exact (mul_le_of_le_one_right (inv_nonneg.mpr hsw_pos.le) hE1).trans hinv1
    have t2 : |-1 + (w / 2) * (y ^ 2 - 1) - (w ^ 2 / 8) * (y ^ 4 - 6 * y ^ 2 + 3)|
        ≤ 5 * (1 + y ^ 6) := by
      have hab1 := abs_sub_le_add (-1 + (w / 2) * (y ^ 2 - 1))
        ((w ^ 2 / 8) * (y ^ 4 - 6 * y ^ 2 + 3))
      have hab2 := abs_add_le (-1 : ℝ) ((w / 2) * (y ^ 2 - 1))
      have c1 : |(w / 2) * (y ^ 2 - 1)| ≤ (y ^ 2 + 1) / 2 := by
        rw [abs_mul, abs_of_nonneg (a := w / 2) (by positivity)]
        have hy21 : |y ^ 2 - 1| ≤ y ^ 2 + 1 := by
          have h := abs_sub_le_add (y ^ 2) 1
          rw [abs_of_nonneg (a := y ^ 2) (sq_nonneg y)] at h; norm_num at h; exact h
        have hm := mul_le_mul (by linarith : w / 2 ≤ 1 / 2) hy21 (abs_nonneg _) (by norm_num)
        linarith
      have c2 : |(w ^ 2 / 8) * (y ^ 4 - 6 * y ^ 2 + 3)| ≤ (y ^ 4 + 6 * y ^ 2 + 3) / 8 := by
        rw [abs_mul, abs_of_nonneg (a := w ^ 2 / 8) (by positivity)]
        have hw2 : w ^ 2 ≤ 1 := pow_le_one₀ hw0 hw_le1
        have hq : |y ^ 4 - 6 * y ^ 2 + 3| ≤ y ^ 4 + 6 * y ^ 2 + 3 := by
          have h_a := abs_add_le (y ^ 4 - 6 * y ^ 2) 3
          have h_b := abs_sub_le_add (y ^ 4) (6 * y ^ 2)
          rw [abs_of_nonneg (a := y ^ 4) (by positivity),
            abs_of_nonneg (a := 6 * y ^ 2) (by positivity)] at h_b
          norm_num at h_a; linarith
        have hm := mul_le_mul (by linarith : w ^ 2 / 8 ≤ 1 / 8) hq (abs_nonneg _) (by norm_num)
        linarith
      rw [show |(-1 : ℝ)| = 1 by norm_num] at hab2
      linarith
    have hab := abs_add_le ((√(1 - w))⁻¹ * E)
      (-1 + (w / 2) * (y ^ 2 - 1) - (w ^ 2 / 8) * (y ^ 4 - 6 * y ^ 2 + 3))
    have hrew : (√(1 - w))⁻¹ * E
        + (-1 + (w / 2) * (y ^ 2 - 1) - (w ^ 2 / 8) * (y ^ 4 - 6 * y ^ 2 + 3))
        = (√(1 - w))⁻¹ * E - 1 + (w / 2) * (y ^ 2 - 1)
            - (w ^ 2 / 8) * (y ^ 4 - 6 * y ^ 2 + 3) := by ring
    rw [hrew] at hab
    have hm5 := mul_le_mul_of_nonneg_right h1_le_inv1 (by positivity : 0 ≤ 5 * (1 + y ^ 6))
    have hnn := mul_nonneg (inv_nonneg.mpr hsz_pos.le) hy6_nn
    linarith
  · -- `|y * rcM3_y z y|`
    have heq : y * rcM3_y z y
        = -(2 * (√(1 - w))⁻¹ * (u * E)) + w * y ^ 2 - (w ^ 2 / 2) * (y ^ 4 - 3 * y ^ 2) := by
      change y * (-(w * y / √(1 - w) ^ 3) * E + w * y - (w ^ 2 / 2) * (y ^ 3 - 3 * y))
        = -(2 * (√(1 - w))⁻¹ * (u * E)) + w * y ^ 2 - (w ^ 2 / 2) * (y ^ 4 - 3 * y ^ 2)
      dsimp only [u]
      rw [hs3]
      field_simp [hsw_pos.ne', h1w_pos.ne']
    rw [heq]
    have t1 : |-(2 * (√(1 - w))⁻¹ * (u * E))| ≤ 2 * (√(1 - z))⁻¹ := by
      rw [abs_neg, abs_mul, abs_mul, abs_of_pos zero_lt_two,
        abs_of_pos (inv_pos.mpr hsw_pos), abs_of_nonneg (mul_nonneg hu0 hE0.le)]
      have hm := mul_le_mul hinv1 huE (mul_nonneg hu0 hE0.le) (inv_nonneg.mpr hsz_pos.le)
      linarith
    have t2 : |w * y ^ 2 - (w ^ 2 / 2) * (y ^ 4 - 3 * y ^ 2)| ≤ 4 * (1 + y ^ 6) := by
      have hab := abs_sub_le_add (w * y ^ 2) ((w ^ 2 / 2) * (y ^ 4 - 3 * y ^ 2))
      rw [abs_of_nonneg (a := w * y ^ 2) (by positivity), abs_mul,
        abs_of_nonneg (a := w ^ 2 / 2) (by positivity)] at hab
      have hw2 : w ^ 2 ≤ 1 := pow_le_one₀ hw0 hw_le1
      have hc : |y ^ 4 - 3 * y ^ 2| ≤ y ^ 4 + 3 * y ^ 2 := by
        have h := abs_sub_le_add (y ^ 4) (3 * y ^ 2)
        rw [abs_of_nonneg (a := y ^ 4) (by positivity),
          abs_of_nonneg (a := 3 * y ^ 2) (by positivity)] at h
        exact h
      have hwy2 : w * y ^ 2 ≤ y ^ 2 := mul_le_of_le_one_left (sq_nonneg y) hw_le1
      have hw2_le : (w ^ 2 / 2) * |y ^ 4 - 3 * y ^ 2| ≤ (1 / 2) * (y ^ 4 + 3 * y ^ 2) :=
        mul_le_mul (by linarith) hc (abs_nonneg _) (by norm_num)
      linarith
    have hab := abs_add_le (-(2 * (√(1 - w))⁻¹ * (u * E)))
      (w * y ^ 2 - (w ^ 2 / 2) * (y ^ 4 - 3 * y ^ 2))
    have hrew : -(2 * (√(1 - w))⁻¹ * (u * E)) + (w * y ^ 2 - (w ^ 2 / 2) * (y ^ 4 - 3 * y ^ 2))
        = -(2 * (√(1 - w))⁻¹ * (u * E)) + w * y ^ 2
            - (w ^ 2 / 2) * (y ^ 4 - 3 * y ^ 2) := by ring
    rw [hrew] at hab
    have hm4 := mul_le_mul_of_nonneg_right h1_le_inv1 (by positivity : 0 ≤ 4 * (1 + y ^ 6))
    have hnn := mul_nonneg (inv_nonneg.mpr hsz_pos.le) hy6_nn
    linarith
  · -- `|rcM3_y z y|`
    change |-(w * y / √(1 - w) ^ 3) * E + w * y - (w ^ 2 / 2) * (y ^ 3 - 3 * y)|
      ≤ 6 * (√(1 - z) ^ 3)⁻¹ * (1 + y ^ 6)
    have hab1 :=
      abs_sub_le_add (-(w * y / √(1 - w) ^ 3) * E + w * y) ((w ^ 2 / 2) * (y ^ 3 - 3 * y))
    have hab2 := abs_add_le (-(w * y / √(1 - w) ^ 3) * E) (w * y)
    have t1 : |-(w * y / √(1 - w) ^ 3) * E| ≤ (√(1 - z) ^ 3)⁻¹ * (1 + y ^ 6) := by
      rw [neg_mul, abs_neg, abs_mul, abs_div, abs_mul, abs_of_nonneg hw0,
        abs_of_pos (pow_pos hsw_pos 3), abs_of_pos hE0, div_eq_mul_inv]
      have hm1 : w * |y| ≤ 1 + y ^ 6 :=
        (mul_le_of_le_one_left (abs_nonneg y) hw_le1).trans hy1
      have hm2 : (√(1 - w) ^ 3)⁻¹ * E ≤ (√(1 - z) ^ 3)⁻¹ :=
        (mul_le_of_le_one_right (inv_nonneg.mpr (pow_pos hsw_pos 3).le) hE1).trans hinv3
      calc
        w * |y| * (√(1 - w) ^ 3)⁻¹ * E
          = (w * |y|) * ((√(1 - w) ^ 3)⁻¹ * E) := by ring
        _ ≤ (1 + y ^ 6) * (√(1 - z) ^ 3)⁻¹ := mul_le_mul hm1 hm2 (by positivity) (by positivity)
        _ = (√(1 - z) ^ 3)⁻¹ * (1 + y ^ 6) := mul_comm _ _
    have t2 : |w * y| + |(w ^ 2 / 2) * (y ^ 3 - 3 * y)| ≤ 5 * (1 + y ^ 6) := by
      rw [abs_mul, abs_of_nonneg hw0, abs_mul, abs_of_nonneg (a := w ^ 2 / 2) (by positivity)]
      have hw2 : w ^ 2 ≤ 1 := pow_le_one₀ hw0 hw_le1
      have hc : |y ^ 3 - 3 * y| ≤ |y| ^ 3 + 3 * |y| := by
        have h := abs_sub_le_add (y ^ 3) (3 * y)
        rw [abs_pow, abs_mul, abs_of_pos (a := (3 : ℝ)) (by norm_num)] at h; exact h
      have hwy : w * |y| ≤ |y| := mul_le_of_le_one_left (abs_nonneg y) hw_le1
      have hw2c : (w ^ 2 / 2) * |y ^ 3 - 3 * y| ≤ (1 / 2) * (|y| ^ 3 + 3 * |y|) :=
        mul_le_mul (by linarith) hc (abs_nonneg _) (by norm_num)
      linarith
    have hm5 := mul_le_mul_of_nonneg_right h1_le_inv3 (by positivity : 0 ≤ 5 * (1 + y ^ 6))
    have hnn := mul_nonneg (inv_nonneg.mpr (pow_pos hsz_pos 3).le) hy6_nn
    linarith
  · -- `|rcN2 z y|`
    change |(w / √(1 - w) ^ 3) * (w * y ^ 2 / (1 - w) - 1) * E
        + w - (3 * w ^ 2 / 2) * (y ^ 2 - 1)| ≤ 8 * (√(1 - z) ^ 3)⁻¹ * (1 + y ^ 6)
    rw [h2u]
    have hab1 := abs_sub_le_add ((w / √(1 - w) ^ 3) * (2 * u - 1) * E + w)
      ((3 * w ^ 2 / 2) * (y ^ 2 - 1))
    have hab2 := abs_add_le ((w / √(1 - w) ^ 3) * (2 * u - 1) * E) w
    have t1 : |(w / √(1 - w) ^ 3) * (2 * u - 1) * E| ≤ 3 * (√(1 - z) ^ 3)⁻¹ := by
      rw [abs_mul, abs_mul, abs_div, abs_of_nonneg hw0, abs_of_pos (pow_pos hsw_pos 3),
        abs_of_pos hE0, div_eq_mul_inv]
      have h2u1 : |2 * u - 1| * E ≤ 3 := by
        have h := abs_sub_le_add (2 * u) 1
        rw [abs_of_nonneg (a := 2 * u) (by positivity)] at h; norm_num at h
        have hm := mul_le_mul_of_nonneg_right h hE0.le
        linarith
      have hm1 : w * (√(1 - w) ^ 3)⁻¹ ≤ (√(1 - z) ^ 3)⁻¹ :=
        (mul_le_of_le_one_left (inv_nonneg.mpr (pow_pos hsw_pos 3).le) hw_le1).trans hinv3
      calc
        w * (√(1 - w) ^ 3)⁻¹ * |2 * u - 1| * E
          = (w * (√(1 - w) ^ 3)⁻¹) * (|2 * u - 1| * E) := by ring
        _ ≤ (√(1 - z) ^ 3)⁻¹ * 3 := mul_le_mul hm1 h2u1 (by positivity) (by positivity)
        _ = 3 * (√(1 - z) ^ 3)⁻¹ := mul_comm _ _
    have t2 : |w| + |(3 * w ^ 2 / 2) * (y ^ 2 - 1)| ≤ 5 * (1 + y ^ 6) := by
      rw [abs_of_nonneg hw0, abs_mul, abs_of_nonneg (a := 3 * w ^ 2 / 2) (by positivity)]
      have hw2 : w ^ 2 ≤ 1 := pow_le_one₀ hw0 hw_le1
      have hc : |y ^ 2 - 1| ≤ y ^ 2 + 1 := by
        have h := abs_sub_le_add (y ^ 2) 1
        rw [abs_of_nonneg (a := y ^ 2) (sq_nonneg y)] at h; norm_num at h; exact h
      have hw2c : (3 * w ^ 2 / 2) * |y ^ 2 - 1| ≤ (3 / 2) * (y ^ 2 + 1) :=
        mul_le_mul (by linarith) hc (abs_nonneg _) (by norm_num)
      linarith
    have hm5 := mul_le_mul_of_nonneg_right h1_le_inv3 (by positivity : 0 ≤ 5 * (1 + y ^ 6))
    have hnn := mul_nonneg (inv_nonneg.mpr (pow_pos hsz_pos 3).le) hy6_nn
    linarith
  · -- `|y * rcN2_y z y|`
    have heq : y * rcN2_y z y
        = 2 * w * (√(1 - w) ^ 3)⁻¹ * ((3 * u - 2 * u ^ 2) * E) - 3 * w ^ 2 * y ^ 2 := by
      change y * ((w ^ 2 * y / √(1 - w) ^ 5) * (3 - w * y ^ 2 / (1 - w)) * E
          - 3 * w ^ 2 * y)
        = 2 * w * (√(1 - w) ^ 3)⁻¹ * ((3 * u - 2 * u ^ 2) * E) - 3 * w ^ 2 * y ^ 2
      dsimp only [u]
      rw [hs3, hs5]
      field_simp [hsw_pos.ne', h1w_pos.ne']
    rw [heq]
    have hab := abs_sub_le_add (2 * w * (√(1 - w) ^ 3)⁻¹ * ((3 * u - 2 * u ^ 2) * E))
      (3 * w ^ 2 * y ^ 2)
    have t1 : |2 * w * (√(1 - w) ^ 3)⁻¹ * ((3 * u - 2 * u ^ 2) * E)|
        ≤ 8 * (√(1 - z) ^ 3)⁻¹ := by
      rw [abs_mul, abs_mul, abs_of_nonneg (a := 2 * w) (by positivity),
        abs_of_pos (a := (√(1 - w) ^ 3)⁻¹) (by positivity)]
      have hc : |(3 * u - 2 * u ^ 2) * E| ≤ 4 := by
        have hrew : (3 * u - 2 * u ^ 2) * E = 3 * (u * E) - 2 * (u ^ 2 * E) := by ring
        rw [hrew, abs_le]
        constructor <;> linarith [mul_nonneg hu0 hE0.le, mul_nonneg (sq_nonneg u) hE0.le]
      have hm1 : 2 * w * (√(1 - w) ^ 3)⁻¹ ≤ 2 * (√(1 - z) ^ 3)⁻¹ := by
        have hw1' : w * (√(1 - w) ^ 3)⁻¹ ≤ (√(1 - z) ^ 3)⁻¹ :=
          (mul_le_of_le_one_left (inv_nonneg.mpr (pow_pos hsw_pos 3).le) hw_le1).trans hinv3
        linarith
      exact (mul_le_mul hm1 hc (abs_nonneg _) (by positivity)).trans_eq (by ring)
    have t2 : |3 * w ^ 2 * y ^ 2| ≤ 3 * (1 + y ^ 6) := by
      rw [abs_of_nonneg (a := 3 * w ^ 2 * y ^ 2) (by positivity)]
      have hw2 : w ^ 2 ≤ 1 := pow_le_one₀ hw0 hw_le1
      have hw2y : w ^ 2 * y ^ 2 ≤ y ^ 2 := mul_le_of_le_one_left (sq_nonneg y) hw2
      linarith
    have hm2 := mul_le_mul_of_nonneg_right h1_le_inv3 (by positivity : 0 ≤ 3 * (1 + y ^ 6))
    have hnn := mul_nonneg (inv_nonneg.mpr (pow_pos hsz_pos 3).le) hy6_nn
    linarith
  · -- `|rcN2_y z y|`
    change |(w ^ 2 * y / √(1 - w) ^ 5) * (3 - w * y ^ 2 / (1 - w)) * E - 3 * w ^ 2 * y|
      ≤ 16 * (√(1 - z) ^ 5)⁻¹ * (1 + y ^ 6)
    rw [h2u]
    have hab := abs_sub_le_add ((w ^ 2 * y / √(1 - w) ^ 5) * (3 - 2 * u) * E) (3 * w ^ 2 * y)
    have t1 : |(w ^ 2 * y / √(1 - w) ^ 5) * (3 - 2 * u) * E|
        ≤ 5 * (√(1 - z) ^ 5)⁻¹ * (1 + y ^ 6) := by
      rw [abs_mul, abs_mul, abs_div, abs_mul, abs_of_nonneg (sq_nonneg w),
        abs_of_pos (pow_pos hsw_pos 5), abs_of_pos hE0, div_eq_mul_inv]
      have hw2 : w ^ 2 ≤ 1 := pow_le_one₀ hw0 hw_le1
      have hc : |3 - 2 * u| * E ≤ 5 := by
        have h := abs_sub_le_add 3 (2 * u)
        rw [abs_of_nonneg (a := 2 * u) (by positivity)] at h; norm_num at h
        have hm := mul_le_mul_of_nonneg_right h hE0.le
        linarith
      have hm1 : w ^ 2 * |y| * (√(1 - w) ^ 5)⁻¹ ≤ (√(1 - z) ^ 5)⁻¹ * (1 + y ^ 6) := by
        have hy_w : w ^ 2 * |y| ≤ 1 + y ^ 6 :=
          (mul_le_of_le_one_left (abs_nonneg y) hw2).trans hy1
        exact (mul_le_mul hy_w hinv5 (by positivity) (by positivity)).trans_eq (mul_comm _ _)
      calc
        w ^ 2 * |y| * (√(1 - w) ^ 5)⁻¹ * |3 - 2 * u| * E
          = (w ^ 2 * |y| * (√(1 - w) ^ 5)⁻¹) * (|3 - 2 * u| * E) := by ring
        _ ≤ ((√(1 - z) ^ 5)⁻¹ * (1 + y ^ 6)) * 5 :=
            mul_le_mul hm1 hc (by positivity) (by positivity)
        _ = 5 * (√(1 - z) ^ 5)⁻¹ * (1 + y ^ 6) := by ring
    have t2 : |3 * w ^ 2 * y| ≤ 3 * (1 + y ^ 6) := by
      rw [abs_mul, abs_of_nonneg (a := 3 * w ^ 2) (by positivity)]
      have hw2 : w ^ 2 ≤ 1 := pow_le_one₀ hw0 hw_le1
      have hwy : w ^ 2 * |y| ≤ |y| := mul_le_of_le_one_left (abs_nonneg y) hw2
      linarith
    have hm3 := mul_le_mul_of_nonneg_right h1_le_inv5 (by positivity : 0 ≤ 3 * (1 + y ^ 6))
    have hnn := mul_nonneg (inv_nonneg.mpr (pow_pos hsz_pos 5).le) hy6_nn
    linarith
  · -- `|rcM3_yyyy z y| ≤ 26 * (√(1 - z)^5)⁻¹`
    change |w ^ 2 * (((w * y ^ 2 / (1 - w)) ^ 2 - 6 * (w * y ^ 2 / (1 - w)) + 3)
        / √(1 - w) ^ 5 * E - 3)| ≤ 26 * (√(1 - z) ^ 5)⁻¹
    rw [h2u, abs_mul, abs_of_nonneg (sq_nonneg w)]
    have hw2 : w ^ 2 ≤ 1 := pow_le_one₀ hw0 hw_le1
    have hab := abs_sub_le_add (((2 * u) ^ 2 - 6 * (2 * u) + 3) / √(1 - w) ^ 5 * E) 3
    rw [show |(3 : ℝ)| = 3 by norm_num] at hab
    have t1 : |((2 * u) ^ 2 - 6 * (2 * u) + 3) / √(1 - w) ^ 5 * E| ≤ 23 * (√(1 - z) ^ 5)⁻¹ := by
      rw [abs_mul, abs_div, abs_of_pos (pow_pos hsw_pos 5), abs_of_pos hE0, div_eq_mul_inv]
      have hc : |(2 * u) ^ 2 - 6 * (2 * u) + 3| * E ≤ 23 := by
        have h_a := abs_add_le ((2 * u) ^ 2 - 6 * (2 * u)) 3
        have h_b := abs_sub_le_add ((2 * u) ^ 2) (6 * (2 * u))
        rw [abs_of_nonneg (a := (2 * u) ^ 2) (by positivity),
          abs_of_nonneg (a := 6 * (2 * u)) (by positivity)] at h_b
        norm_num at h_a
        have hsum : |(2 * u) ^ 2 - 6 * (2 * u) + 3| ≤ 4 * u ^ 2 + 12 * u + 3 := by linarith
        have hm := mul_le_mul_of_nonneg_right hsum hE0.le
        have hrew : (4 * u ^ 2 + 12 * u + 3) * E
            = 4 * (u ^ 2 * E) + 12 * (u * E) + 3 * E := by ring
        rw [hrew] at hm
        linarith
      calc
        |(2 * u) ^ 2 - 6 * (2 * u) + 3| * (√(1 - w) ^ 5)⁻¹ * E
          = (√(1 - w) ^ 5)⁻¹ * (|(2 * u) ^ 2 - 6 * (2 * u) + 3| * E) := by ring
        _ ≤ (√(1 - z) ^ 5)⁻¹ * 23 := mul_le_mul hinv5 hc (by positivity) (by positivity)
        _ = 23 * (√(1 - z) ^ 5)⁻¹ := mul_comm _ _
    have hsub_le : |((2 * u) ^ 2 - 6 * (2 * u) + 3) / √(1 - w) ^ 5 * E - 3|
        ≤ 26 * (√(1 - z) ^ 5)⁻¹ := by linarith [hab, t1, h1_le_inv5]
    exact (mul_le_of_le_one_left (abs_nonneg _) hw2).trans hsub_le

/-! ### Part 7: Step 0 Expansion for Unit-Variance `Chaos3 F` -/

private lemma Chaos3.gE_quartic_gam_sub_three {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1) :
    gaussE d ((F ^ 4 - 6 * F ^ 2 + C 3) * (gam F F - C 3))
      = (3 / 5 : ℝ) * (gaussE d (F ^ 6) - 15 - 15 * rcS (gaussE d) F) := by
  have hE := gaussE_isGaussianExpectation d
  have h5 := gE_mul_ouL hE (F ^ 5) F
  have hgam5 : gam (F ^ 5) F = 5 * (F ^ 4 * gam F F) := by
    have hp5 : F ^ 5 = F * (F * (F * (F * F))) := by ring
    rw [hp5, gam_mul_left, gam_mul_left, gam_mul_left, gam_mul_left]; ring
  rw [hF.eig, hgam5, show F ^ 5 * -(3 * F) = -(3 * F ^ 6) by ring,
    map_neg, ofNat_mul_apply, ofNat_mul_apply] at h5
  have hsq : gaussE d (F ^ 2) = 1 := by rw [sq]; exact hF2
  have h4 : gaussE d (F ^ 4) = 3 + rcS (gaussE d) F := by
    unfold rcS; rw [hsq]; ring
  have htau1 : gaussE d (gam F F - C 3) = 0 := by
    have h := hF.gE_rcTau hE hF2
    unfold rcTau at h; rw [C_mul_apply] at h
    rw [map_sub, gE_C hE]; linarith
  have h2U : gaussE d (F ^ 2 * (gam F F - C 3)) = rcS (gaussE d) F := by
    have h := hF.gE_sq_mul_rcTau_sub_one hE hF2
    have h3 : F ^ 2 * (gam F F - C 3) = 3 * (F ^ 2 * (rcTau F - C 1)) := by
      unfold rcTau
      have hc : (3 : MvPolynomial (Fin d) ℝ) * C (1 / 3 : ℝ) = 1 := by
        rw [show (3 : MvPolynomial (Fin d) ℝ) = C 3 from (map_ofNat C 3).symm, ← C_mul]; norm_num
      simp only [map_ofNat, map_one]
      linear_combination -(F ^ 2 * gam F F) * hc
    rw [h3, ofNat_mul_apply, h]; ring
  have h4U : gaussE d (F ^ 4 * (gam F F - C 3))
      = (3 / 5 : ℝ) * gaussE d (F ^ 6) - 3 * gaussE d (F ^ 4) := by
    rw [show F ^ 4 * (gam F F - C 3) = F ^ 4 * gam F F - 3 * F ^ 4 by
      simp only [map_ofNat]; ring, map_sub, ofNat_mul_apply]
    linarith
  rw [show (F ^ 4 - 6 * F ^ 2 + C 3) * (gam F F - C 3)
      = F ^ 4 * (gam F F - C 3) - 6 * (F ^ 2 * (gam F F - C 3)) + 3 * (gam F F - C 3) by
        simp only [map_ofNat]; ring,
    map_add, map_sub, ofNat_mul_apply, ofNat_mul_apply, h4U, h2U, htau1, h4]
  ring

private lemma prod_integrable_of_split {d : ℕ} {f : ℝ → (Fin d → ℝ) → ℝ}
    (hf_meas : Measurable (Function.uncurry f))
    {Mz : ℝ → ℝ} {Mx : (Fin d → ℝ) → ℝ}
    (hMz : IntegrableOn Mz (Ioc 0 1)) (hMx : Integrable Mx (stdGaussian d))
    (hbound : ∀ z ∈ Ioo (0 : ℝ) 1, ∀ x, |f z x| ≤ Mz z * Mx x) :
    Integrable (Function.uncurry f) ((volume.restrict (Ioc 0 1)).prod (stdGaussian d)) := by
  have hMz' : Integrable Mz (volume.restrict (Ioo 0 1)) := by
    rwa [IntegrableOn, ← Measure.restrict_congr_set Ioo_ae_eq_Ioc] at hMz
  rw [← Measure.restrict_congr_set Ioo_ae_eq_Ioc]
  refine (hMz'.mul_prod hMx).mono' hf_meas.aestronglyMeasurable ?_
  filter_upwards [Measure.quasiMeasurePreserving_fst.ae (ae_restrict_mem measurableSet_Ioo)]
    with p hp
  simpa [Function.uncurry, Real.norm_eq_abs] using hbound p.1 hp p.2

private lemma integrableOn_z_majorant :
    IntegrableOn (fun z : ℝ ↦ 1 + (√(1 - z))⁻¹) (Ioc 0 1) :=
  (integrableOn_const (hs := by simp)).add integrableOn_inv_sqrt_one_sub_z

private lemma step0_expansion {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1) :
    ∫ x, |eval x F| ∂(stdGaussian d)
      = rcC * (1 - rcS (gaussE d) F / 24
          + (gaussE d (F ^ 6) - 15 - 15 * rcS (gaussE d) F) / 240)
        + (rcC / 6) * ∫ z in (0 : ℝ)..1,
            6 * z ^ 5 * ∫ x, rcM3 z (eval x F) * eval x (gam F F - C 3) ∂(stdGaussian d) := by
  have hE := gaussE_isGaussianExpectation d
  set U := gam F F - C 3
  -- 1. Stein ODE identity against `Q = 1`.
  have hst := hF.stein_radial_mul 1 hasDerivAt_rcG0 continuous_rcR rcC_pos.le rcC_pos.le
    (fun y ↦ by linarith [abs_rcG0_le y, rcC_pos])
    (fun y ↦ by linarith [abs_rcR_le y, mul_nonneg rcC_pos.le (abs_nonneg y)])
  have hode_pt : ∀ x, 3 * eval x (rcTau F) * rcR (eval x F) * eval x (1 : MvPolynomial (Fin d) ℝ)
      - 3 * eval x F * rcG0 (eval x F) * eval x (1 : MvPolynomial (Fin d) ℝ)
      + rcG0 (eval x F) * eval x (gam F 1)
      = 3 * |eval x F| - 3 * rcC + rcR (eval x F) * eval x U := fun x ↦ by
    have hgam1 : gam F (1 : MvPolynomial (Fin d) ℝ) = 0 := by simp [gam]
    have hode := rcG0_deriv_eq_rcR (eval x F)
    simp only [U, rcTau, hgam1, map_one, map_zero, map_mul, map_sub, eval_C]
    linarith
  simp_rw [hode_pt] at hst
  have i_abs : Integrable (fun x ↦ |eval x F|) (stdGaussian d) :=
    (integrable_eval F).abs
  have i_rcRU : Integrable (fun x ↦ rcR (eval x F) * eval x U) (stdGaussian d) :=
    integrable_comp_mul_eval F U continuous_rcR rcC_pos.le zero_le_one
      fun y ↦ by linarith [abs_rcR_le y, abs_nonneg y]
  have i_3abs : Integrable (fun x ↦ 3 * |eval x F| - 3 * rcC) (stdGaussian d) :=
    (i_abs.const_mul 3).sub (integrable_const (3 * rcC))
  have hst2 : (∫ x, (3 * |eval x F| - 3 * rcC) ∂(stdGaussian d))
      + (∫ x, rcR (eval x F) * eval x U ∂(stdGaussian d)) = 0 := by
    rw [← integral_add i_3abs i_rcRU, ← hst]
  have hst3 : ∫ x, (3 * |eval x F| - 3 * rcC) ∂(stdGaussian d)
      = 3 * (∫ x, |eval x F| ∂(stdGaussian d)) - 3 * rcC := by
    rw [integral_sub (i_abs.const_mul 3) (integrable_const (3 * rcC)),
      integral_const_mul, integral_const]
    simp [probReal_univ]
  have hEF_rcR : ∫ x, |eval x F| ∂(stdGaussian d)
      = rcC - (1 / 3 : ℝ) * ∫ x, rcR (eval x F) * eval x U ∂(stdGaussian d) := by
    linarith
  -- 2. Swap `z ∈ (0..1)` and `x` in `∫ rcR(F) * U dγ` and subtract Hermite modes `0, 2, 4`.
  let K0 : ℝ → (Fin d → ℝ) → ℝ := fun z x ↦
    (3 * z ^ 5 / √(1 - z ^ 6))
      * Real.exp (-(z ^ 6 * eval x F ^ 2 / (2 * (1 - z ^ 6)))) * eval x U
  have hK0_prod : Integrable (Function.uncurry K0)
      ((volume.restrict (Ioc 0 1)).prod (stdGaussian d)) := by
    refine prod_integrable_of_split
      (by unfold K0 Function.uncurry; fun_prop)
      (integrableOn_z_majorant.const_mul 3)
      (integrable_eval U).abs fun z hz x ↦ ?_
    have hz0 : 0 < z := hz.1
    have hp : 0 < 1 - z ^ 6 := one_sub_z6_pos hz0.le hz.2
    have hexp : Real.exp (-(z ^ 6 * eval x F ^ 2 / (2 * (1 - z ^ 6)))) ≤ 1 :=
      Real.exp_le_one_iff.mpr (neg_nonpos.mpr (by positivity))
    have hz5 : z ^ 5 ≤ 1 := pow_le_one₀ hz0.le hz.2.le
    have hinv : (√(1 - z ^ 6))⁻¹ ≤ (√(1 - z))⁻¹ :=
      inv_anti₀ (Real.sqrt_pos.mpr (sub_pos.mpr hz.2))
        (Real.sqrt_le_sqrt (one_sub_z_le_one_sub_z6 hz0.le hz.2.le))
    dsimp only [K0]
    rw [abs_mul, abs_of_nonneg
      (a := (3 * z ^ 5 / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * eval x F ^ 2 / (2 * (1 - z ^ 6)))))
      (by positivity)]
    have h1 : (3 * z ^ 5 / √(1 - z ^ 6))
        * Real.exp (-(z ^ 6 * eval x F ^ 2 / (2 * (1 - z ^ 6))))
          ≤ 3 * (1 + (√(1 - z))⁻¹) := by
      calc
        (3 * z ^ 5 / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * eval x F ^ 2 / (2 * (1 - z ^ 6))))
          ≤ (3 * 1 / √(1 - z ^ 6)) * 1 := by gcongr
        _ = 3 * (√(1 - z ^ 6))⁻¹ := by ring
        _ ≤ 3 * (1 + (√(1 - z))⁻¹) := by linarith
    exact mul_le_mul_of_nonneg_right h1 (abs_nonneg _)
  have hK0_swap : ∫ z in (0 : ℝ)..1, ∫ x, K0 z x ∂(stdGaussian d)
      = ∫ x, (∫ z in (0 : ℝ)..1, K0 z x) ∂(stdGaussian d) := by
    apply intervalIntegral_integral_swap
    rwa [uIoc_of_le zero_le_one]
  have hrcR_int : ∫ x, rcR (eval x F) * eval x U ∂(stdGaussian d)
      = -rcC * ∫ z in (0 : ℝ)..1, ∫ x, K0 z x ∂(stdGaussian d) := by
    rw [hK0_swap, ← integral_const_mul]
    refine integral_congr_ae (Eventually.of_forall fun x ↦ ?_)
    dsimp only [K0]
    simp only [rcR, intervalIntegral.integral_mul_const]; ring
  -- Pointwise at `z ∈ (0, 1)`, decompose `K0 z x` into `rcM3` + modes `0, 2, 4`.
  have hK0_z : ∀ z ∈ Ioo (0 : ℝ) 1,
      ∫ x, K0 z x ∂(stdGaussian d)
        = 3 * z ^ 5 * (∫ x, rcM3 z (eval x F) * eval x U ∂(stdGaussian d))
          - (3 / 2 : ℝ) * z ^ 11 * rcS (gaussE d) F
          + (9 / 40 : ℝ) * z ^ 17 * (gaussE d (F ^ 6) - 15 - 15 * rcS (gaussE d) F) := by
    intro z hz
    have hpt : ∀ x, K0 z x
        = 3 * z ^ 5 * (rcM3 z (eval x F) * eval x U)
          + 3 * z ^ 5 * eval x U
          - (3 / 2 : ℝ) * z ^ 11 * eval x ((F ^ 2 - C 1) * U)
          + (3 / 8 : ℝ) * z ^ 17 * eval x ((F ^ 4 - 6 * F ^ 2 + C 3) * U) := fun x ↦ by
      dsimp only [K0]
      simp only [rcM3, map_mul, map_sub, map_add, map_pow, map_ofNat, eval_C]
      ring
    have hM3_cont : Continuous (rcM3 z) :=
      continuous_iff_continuousAt.mpr fun y ↦ (hasDerivAt_rcM3_y hz.1.le hz.2 y).1.continuousAt
    have hsz_pos : 0 < √(1 - z) := Real.sqrt_pos.mpr (sub_pos.mpr hz.2)
    have i_m3 : Integrable (fun x ↦ rcM3 z (eval x F) * eval x U) (stdGaussian d) :=
      integrable_comp_mul_eval_poly6 F U hM3_cont (by positivity) fun y ↦
        (rcM3_family_le_near_one hz.1.le hz.2 y).1
    have i_u : Integrable (fun x ↦ eval x U) (stdGaussian d) := integrable_eval U
    have i_2 : Integrable (fun x ↦ eval x ((F ^ 2 - C 1) * U)) (stdGaussian d) :=
      integrable_eval _
    have i_4 : Integrable (fun x ↦ eval x ((F ^ 4 - 6 * F ^ 2 + C 3) * U)) (stdGaussian d) :=
      integrable_eval _
    simp_rw [hpt]
    have hs1 := integral_add (((i_m3.const_mul (3 * z ^ 5)).add (i_u.const_mul (3 * z ^ 5))).sub
      (i_2.const_mul ((3 / 2 : ℝ) * z ^ 11))) (i_4.const_mul ((3 / 8 : ℝ) * z ^ 17))
    have hs2 := integral_sub ((i_m3.const_mul (3 * z ^ 5)).add (i_u.const_mul (3 * z ^ 5)))
      (i_2.const_mul ((3 / 2 : ℝ) * z ^ 11))
    have hs3 := integral_add (i_m3.const_mul (3 * z ^ 5)) (i_u.const_mul (3 * z ^ 5))
    dsimp only [Pi.add_apply, Pi.sub_apply] at hs1 hs2 hs3
    rw [hs1, hs2, hs3,
      integral_const_mul, integral_const_mul, integral_const_mul, integral_const_mul,
      ← gaussE_apply, ← gaussE_apply, ← gaussE_apply]
    have hEU : gaussE d U = 0 := by
      dsimp only [U]
      have h := hF.gE_rcTau hE hF2
      unfold rcTau at h; rw [C_mul_apply] at h
      rw [map_sub, gE_C hE]; linarith
    have hE2U : gaussE d ((F ^ 2 - C 1) * U) = rcS (gaussE d) F := by
      have h := hF.gE_sq_mul_rcTau_sub_one hE hF2
      have h3 : (F ^ 2 - C 1) * U = 3 * (F ^ 2 * (rcTau F - C 1)) - C 1 * U := by
        dsimp only [U]
        simp only [rcTau, map_ofNat, map_one]
        have hc : (3 : MvPolynomial (Fin d) ℝ) * C (1 / 3 : ℝ) = 1 := by
          rw [show (3 : MvPolynomial (Fin d) ℝ) = C 3 from (map_ofNat C 3).symm, ← C_mul]; norm_num
        linear_combination -(F ^ 2 * gam F F) * hc
      rw [h3, map_sub, ofNat_mul_apply, C_mul_apply, h, hEU]; ring
    have hE4U := hF.gE_quartic_gam_sub_three hF2
    rw [hEU, hE2U, hE4U]
    ring
  -- Integrate `hK0_z` over `z ∈ (0..1)`.
  let KM3 : ℝ → (Fin d → ℝ) → ℝ := fun z x ↦ 6 * z ^ 5 * (rcM3 z (eval x F) * eval x U)
  have hMx_U : Integrable (fun x ↦ (1 + eval x F ^ 6) * (1 + eval x U * eval x U))
      (stdGaussian d) :=
    (integrable_eval ((1 + F ^ 6) * (1 + U * U))).congr (Eventually.of_forall fun x ↦ by simp)
  have hKM3_prod : Integrable (Function.uncurry KM3)
      ((volume.restrict (Ioc 0 1)).prod (stdGaussian d)) := by
    refine prod_integrable_of_split
      (by unfold KM3 rcM3 Function.uncurry; fun_prop)
      (integrableOn_z_majorant.const_mul 36) hMx_U fun z hz x ↦ ?_
    have hz0 : 0 < z := hz.1
    have hz5 : z ^ 5 ≤ 1 := pow_le_one₀ hz0.le hz.2.le
    have hm3 := (rcM3_family_le_near_one hz0.le hz.2 (eval x F)).1
    have hu_le : |eval x U| ≤ 1 + eval x U * eval x U := by
      nlinarith [sq_nonneg (|eval x U| - 1), sq_abs (eval x U)]
    dsimp only [KM3]
    rw [← mul_assoc, abs_mul, abs_mul, abs_mul,
      abs_of_pos (a := (6 : ℝ)) (by norm_num), abs_of_pos (pow_pos hz0 5)]
    have h1 : 6 * z ^ 5 * |rcM3 z (eval x F)|
        ≤ 36 * (1 + (√(1 - z))⁻¹) * (1 + eval x F ^ 6) := by
      have hm := mul_le_mul (by linarith : 6 * z ^ 5 ≤ 6) hm3 (abs_nonneg _) (by positivity)
      have hsz_nn : 0 ≤ (√(1 - z))⁻¹ := by positivity
      nlinarith [show (0 : ℝ) ≤ 1 + eval x F ^ 6 by positivity,
        mul_nonneg hsz_nn (show (0 : ℝ) ≤ 1 + eval x F ^ 6 by positivity)]
    exact (mul_le_mul h1 hu_le (abs_nonneg _) (by positivity)).trans_eq (by ring)
  have hi_m3z : IntervalIntegrable
      (fun z : ℝ ↦ 6 * z ^ 5 * ∫ x, rcM3 z (eval x F) * eval x U ∂(stdGaussian d)) volume 0 1 := by
    rw [intervalIntegrable_iff_integrableOn_Ioc_of_le zero_le_one]
    refine hKM3_prod.integral_prod_left.congr (Eventually.of_forall fun z ↦ ?_)
    dsimp only [Function.uncurry, KM3]; exact integral_const_mul _ _
  have hcongr_z : ∫ z in (0 : ℝ)..1, ∫ x, K0 z x ∂(stdGaussian d)
      = ∫ z in (0 : ℝ)..1,
          ((1 / 2 : ℝ) * (6 * z ^ 5 * ∫ x, rcM3 z (eval x F) * eval x U ∂(stdGaussian d))
            - (3 / 2 : ℝ) * rcS (gaussE d) F * z ^ 11
            + (9 / 40 : ℝ) * (gaussE d (F ^ 6) - 15 - 15 * rcS (gaussE d) F) * z ^ 17) := by
    rw [intervalIntegral.integral_of_le zero_le_one, intervalIntegral.integral_of_le zero_le_one,
      integral_Ioc_eq_integral_Ioo, integral_Ioc_eq_integral_Ioo]
    refine setIntegral_congr_fun measurableSet_Ioo fun z hz ↦ ?_
    rw [hK0_z z hz]; ring
  have hi_z11 : IntervalIntegrable
      (fun z : ℝ ↦ (3 / 2 : ℝ) * rcS (gaussE d) F * z ^ 11) volume 0 1 :=
    (by fun_prop : Continuous _).intervalIntegrable 0 1
  have hi_z17 : IntervalIntegrable
      (fun z : ℝ ↦ (9 / 40 : ℝ) * (gaussE d (F ^ 6) - 15 - 15 * rcS (gaussE d) F) * z ^ 17)
      volume 0 1 :=
    (by fun_prop : Continuous _).intervalIntegrable 0 1
  rw [hcongr_z, intervalIntegral.integral_add ((hi_m3z.const_mul (1 / 2)).sub hi_z11) hi_z17,
    intervalIntegral.integral_sub (hi_m3z.const_mul (1 / 2)) hi_z11,
    intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul,
    intervalIntegral.integral_const_mul, integral_pow, integral_pow] at hrcR_int
  norm_num at hrcR_int
  rw [hEF_rcR, hrcR_int]
  ring

/-! ### Part 8: Step 1 & Step 2 — Two-Step `z`-ODE Integration by Parts -/

private lemma hasDerivAt_rcM3_z {z : ℝ} (hz0 : 0 < z) (hz1 : z < 1) (y : ℝ) :
    HasDerivAt (fun t ↦ rcM3 t y)
      (-(3 / z) * (rcN2 z y - y * rcM3_y z y)) z ∧
    HasDerivAt (fun t ↦ rcN2 t y)
      (-(3 / z) * (rcM3_yyyy z y - y * rcN2_y z y - 2 * rcN2 z y)) z := by
  have hp : 0 < 1 - z ^ 6 := one_sub_z6_pos hz0.le hz1
  have hs : 0 < √(1 - z ^ 6) := Real.sqrt_pos.mpr hp
  have hs2 : √(1 - z ^ 6) ^ 2 = 1 - z ^ 6 := Real.sq_sqrt hp.le
  obtain ⟨hs3, _, hs5, _, _, _⟩ := sqrt_z6_pows hs2
  have hs_d := hasDerivAt_sqrt_one_sub_z6 hz0.le hz1
  have hexp_d := hasDerivAt_exp_z6 hz0.le hz1 y
  constructor
  · unfold rcM3 rcN2 rcM3_y
    have h1 := (hs_d.fun_inv hs.ne').fun_mul hexp_d
    have h2 := ((hasDerivAt_pow 6 z).div_const 2).mul_const (y ^ 2 - 1)
    have h3 := (((hasDerivAt_pow 6 z).fun_pow 2).div_const 8).mul_const (y ^ 4 - 6 * y ^ 2 + 3)
    refine (((h1.sub_const 1).fun_add h2).fun_sub h3).congr_deriv ?_
    dsimp only
    set E := Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))
    push_cast
    rw [hs2, hs3]
    field_simp [hz0.ne', hs.ne', hp.ne']
    ring
  · unfold rcN2 rcM3_yyyy rcN2_y
    have hs3_d : HasDerivAt (fun t : ℝ ↦ √(1 - t ^ 6) ^ 3)
        (-(9 * z ^ 5 * √(1 - z ^ 6))) z :=
      (hs_d.fun_pow 3).congr_deriv (by push_cast; field_simp [hs.ne']; ring)
    have hf1 : HasDerivAt (fun t : ℝ ↦ t ^ 6 / √(1 - t ^ 6) ^ 3)
        ((6 * z ^ 5 * (1 - z ^ 6) + 9 * z ^ 11) / √(1 - z ^ 6) ^ 5) z := by
      refine ((hasDerivAt_pow 6 z).fun_div hs3_d (pow_pos hs 3).ne').congr_deriv ?_
      field_simp [hs.ne', hp.ne']
      rw [hs2]
      ring
    have hf2 : HasDerivAt (fun t : ℝ ↦ t ^ 6 * y ^ 2 / (1 - t ^ 6) - 1)
        (6 * z ^ 5 * y ^ 2 / (1 - z ^ 6) ^ 2) z := by
      have hq := ((hasDerivAt_pow 6 z).mul_const (y ^ 2)).fun_div
        ((hasDerivAt_pow 6 z).const_sub 1) hp.ne'
      exact (hq.sub_const 1).congr_deriv (by push_cast; field_simp [hp.ne']; ring)
    have hf3 := ((((hasDerivAt_pow 6 z).fun_pow 2).const_mul 3).div_const 2).mul_const (y ^ 2 - 1)
    have hmain := (((hf1.fun_mul hf2).fun_mul hexp_d).fun_add (hasDerivAt_pow 6 z)).fun_sub hf3
    refine hmain.congr_deriv ?_
    dsimp only
    set E := Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))
    push_cast
    rw [hs3, hs5]
    field_simp [hz0.ne', hs.ne', hp.ne']
    ring

private def rcW (k l : ℕ) (z : ℝ) : ℝ :=
  let al : ℝ := (k : ℝ) / 3
  let be : ℝ := (l : ℝ) / 3
  let d : ℝ := be + 2 - al
  ((1 / z ^ (l + 12) - 1) / (be + 4) - (1 / z ^ (k + 6) - 1) / (al + 2)) / d

private def rcA1 (k : ℕ) (z : ℝ) : ℝ :=
  (6 / ((k : ℝ) + 6)) * (z ^ 6 - 1 / z ^ k)

private def rcA2 (k l : ℕ) (z : ℝ) : ℝ :=
  (6 / ((k : ℝ) + 6)) * (1 / z ^ (l + 6))
    * ((z ^ (l + 6 - k) - 1) / ((l + 6 - k : ℕ) : ℝ) - (z ^ (l + 12) - 1) / ((l + 12 : ℕ) : ℝ))

private lemma pow_diff_le_mul_sub {z : ℝ} (hz0 : 0 ≤ z) (hz1 : z ≤ 1) :
    ∀ n : ℕ, 1 - z ^ n ≤ (n : ℝ) * (1 - z)
  | 0 => by simp
  | n + 1 => by
    have ih := pow_diff_le_mul_sub hz0 hz1 n
    have hrec : 1 - z ^ (n + 1) = (1 - z) + z * (1 - z ^ n) := by ring
    have hnn : 0 ≤ 1 - z ^ n := sub_nonneg.mpr (pow_le_one₀ hz0 hz1)
    have hm : z * (1 - z ^ n) ≤ 1 * ((n : ℝ) * (1 - z)) := mul_le_mul hz1 ih hnn zero_le_one
    rw [hrec]; push_cast; linarith

private lemma rcA1_bounds {k : ℕ} (hk : k = 2 ∨ k = 4) {z : ℝ} (hz0 : 0 < z) (hz1 : z < 1) :
    |rcA1 k z| ≤ 2 / z ^ 4 ∧
      |(1 / z ^ (k + 1) - z ^ 5)| ≤ 2 / z ^ 5 ∧
      (1 / 2 ≤ z → |rcA1 k z| ≤ 160 * (1 - z) ∧ |(1 / z ^ (k + 1) - z ^ 5)| ≤ 320 * (1 - z)) := by
  have hz_le1 : z ≤ 1 := hz1.le
  rcases hk with rfl | rfl
  · refine ⟨?_, ?_, fun hh ↦ ⟨?_, ?_⟩⟩
    · unfold rcA1
      have h1 : z ^ 6 - 1 / z ^ 2 = -(1 - z ^ 8) / z ^ 2 := by field_simp [hz0.ne']; ring
      have hz8 : 0 ≤ 1 - z ^ 8 ∧ 1 - z ^ 8 ≤ 1 :=
        ⟨sub_nonneg.mpr (pow_le_one₀ hz0.le hz_le1), by linarith [pow_nonneg hz0.le 8]⟩
      have hz24 : z ^ 4 ≤ z ^ 2 := pow_le_pow_of_le_one hz0.le hz_le1 (by decide)
      rw [abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 6 / ((2 : ℕ) + 6)), h1, abs_div, abs_neg,
        abs_of_nonneg hz8.1, abs_of_pos (pow_pos hz0 2)]
      have hdiv : (1 - z ^ 8) / z ^ 2 ≤ 1 / z ^ 4 :=
        (div_le_div_of_nonneg_right hz8.2 (sq_nonneg z)).trans
          (one_div_le_one_div_of_le (pow_pos hz0 4) hz24)
      have hc : (6 : ℝ) / ((2 : ℕ) + 6) ≤ 2 := by norm_num
      exact (mul_le_mul hc hdiv (div_nonneg hz8.1 (sq_nonneg z)) zero_le_two).trans_eq (by ring)
    · have h1 : 1 / z ^ 3 - z ^ 5 = (1 - z ^ 8) / z ^ 3 := by field_simp [hz0.ne']
      have hz8 : 0 ≤ 1 - z ^ 8 ∧ 1 - z ^ 8 ≤ 1 :=
        ⟨sub_nonneg.mpr (pow_le_one₀ hz0.le hz_le1), by linarith [pow_nonneg hz0.le 8]⟩
      have hz35 : z ^ 5 ≤ z ^ 3 := pow_le_pow_of_le_one hz0.le hz_le1 (by decide)
      rw [h1, abs_div, abs_of_nonneg hz8.1, abs_of_pos (pow_pos hz0 3)]
      have hdiv : (1 - z ^ 8) / z ^ 3 ≤ 1 / z ^ 5 :=
        (div_le_div_of_nonneg_right hz8.2 (pow_nonneg hz0.le 3)).trans
          (one_div_le_one_div_of_le (pow_pos hz0 5) hz35)
      exact hdiv.trans (by rw [div_le_div_iff_of_pos_right (pow_pos hz0 5)]; norm_num)
    · unfold rcA1
      have h1 : z ^ 6 - 1 / z ^ 2 = -(1 - z ^ 8) / z ^ 2 := by field_simp [hz0.ne']; ring
      have hz8 := pow_diff_le_mul_sub hz0.le hz_le1 8
      have hz2 : (1 / 4 : ℝ) ≤ z ^ 2 := by nlinarith
      rw [abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 6 / ((2 : ℕ) + 6)), h1, abs_div, abs_neg,
        abs_of_nonneg (sub_nonneg.mpr (pow_le_one₀ hz0.le hz_le1)), abs_of_pos (pow_pos hz0 2)]
      have hdiv : (1 - z ^ 8) / z ^ 2 ≤ 32 * (1 - z) := by
        rw [div_le_iff₀ (pow_pos hz0 2)]; norm_num at hz8; nlinarith [sub_nonneg.mpr hz_le1]
      norm_num
      linarith [sub_nonneg.mpr hz_le1]
    · have h1 : 1 / z ^ 3 - z ^ 5 = (1 - z ^ 8) / z ^ 3 := by field_simp [hz0.ne']
      have hz8 := pow_diff_le_mul_sub hz0.le hz_le1 8
      have hz3 : (1 / 8 : ℝ) ≤ z ^ 3 := by nlinarith [sq_nonneg (z - 1 / 2)]
      rw [h1, abs_div, abs_of_nonneg (sub_nonneg.mpr (pow_le_one₀ hz0.le hz_le1)),
        abs_of_pos (pow_pos hz0 3)]
      rw [div_le_iff₀ (pow_pos hz0 3)]; norm_num at hz8; nlinarith [sub_nonneg.mpr hz_le1]
  · refine ⟨?_, ?_, fun hh ↦ ⟨?_, ?_⟩⟩
    · unfold rcA1
      have h1 : z ^ 6 - 1 / z ^ 4 = -(1 - z ^ 10) / z ^ 4 := by field_simp [hz0.ne']; ring
      have hz10 : 0 ≤ 1 - z ^ 10 ∧ 1 - z ^ 10 ≤ 1 :=
        ⟨sub_nonneg.mpr (pow_le_one₀ hz0.le hz_le1), by linarith [pow_nonneg hz0.le 10]⟩
      rw [abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 6 / ((4 : ℕ) + 6)), h1, abs_div, abs_neg,
        abs_of_nonneg hz10.1, abs_of_pos (pow_pos hz0 4)]
      have hdiv : (1 - z ^ 10) / z ^ 4 ≤ 1 / z ^ 4 :=
        div_le_div_of_nonneg_right hz10.2 (pow_nonneg hz0.le 4)
      have hc : (6 : ℝ) / ((4 : ℕ) + 6) ≤ 2 := by norm_num
      exact (mul_le_mul hc hdiv
        (div_nonneg hz10.1 (pow_nonneg hz0.le 4)) zero_le_two).trans_eq (by ring)
    · have h1 : 1 / z ^ 5 - z ^ 5 = (1 - z ^ 10) / z ^ 5 := by field_simp [hz0.ne']
      have hz10 : 0 ≤ 1 - z ^ 10 ∧ 1 - z ^ 10 ≤ 1 :=
        ⟨sub_nonneg.mpr (pow_le_one₀ hz0.le hz_le1), by linarith [pow_nonneg hz0.le 10]⟩
      rw [h1, abs_div, abs_of_nonneg hz10.1, abs_of_pos (pow_pos hz0 5)]
      have hdiv : (1 - z ^ 10) / z ^ 5 ≤ 1 / z ^ 5 :=
        div_le_div_of_nonneg_right hz10.2 (pow_nonneg hz0.le 5)
      exact hdiv.trans (by rw [div_le_div_iff_of_pos_right (pow_pos hz0 5)]; norm_num)
    · unfold rcA1
      have h1 : z ^ 6 - 1 / z ^ 4 = -(1 - z ^ 10) / z ^ 4 := by field_simp [hz0.ne']; ring
      have hz10 := pow_diff_le_mul_sub hz0.le hz_le1 10
      have hz4 : (1 / 16 : ℝ) ≤ z ^ 4 := by
        calc (1 / 16 : ℝ) = (1 / 2) ^ 4 := by norm_num
          _ ≤ z ^ 4 := pow_le_pow_left₀ (by norm_num) hh 4
      rw [abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 6 / ((4 : ℕ) + 6)), h1, abs_div, abs_neg,
        abs_of_nonneg (sub_nonneg.mpr (pow_le_one₀ hz0.le hz_le1)), abs_of_pos (pow_pos hz0 4)]
      have hdiv : (1 - z ^ 10) / z ^ 4 ≤ 160 * (1 - z) := by
        rw [div_le_iff₀ (pow_pos hz0 4)]; norm_num at hz10; nlinarith [sub_nonneg.mpr hz_le1]
      norm_num
      linarith [sub_nonneg.mpr hz_le1]
    · have h1 : 1 / z ^ 5 - z ^ 5 = (1 - z ^ 10) / z ^ 5 := by field_simp [hz0.ne']
      have hz10 := pow_diff_le_mul_sub hz0.le hz_le1 10
      have hz5 : (1 / 32 : ℝ) ≤ z ^ 5 := by
        calc (1 / 32 : ℝ) = (1 / 2) ^ 5 := by norm_num
          _ ≤ z ^ 5 := pow_le_pow_left₀ (by norm_num) hh 5
      rw [h1, abs_div, abs_of_nonneg (sub_nonneg.mpr (pow_le_one₀ hz0.le hz_le1)),
        abs_of_pos (pow_pos hz0 5)]
      rw [div_le_iff₀ (pow_pos hz0 5)]; norm_num at hz10; nlinarith [sub_nonneg.mpr hz_le1]

private lemma rcA2_eq_neg_W {k l : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8) {z : ℝ} (hz0 : z ≠ 0) :
    -(3 * rcA2 k l z / z) = 2 * z ^ 5 * rcW k l z := by
  rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl
  all_goals
    unfold rcA2 rcW
    norm_num
    field_simp [hz0]
    ring

private lemma rcA2_bounds {k l : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8) {z : ℝ} (hz0 : 0 < z) (hz1 : z < 1) :
    |rcA2 k l z| ≤ 2 / z ^ 14 ∧
      |2 * z ^ 5 * rcW k l z| ≤ 6 / z ^ 15 ∧
      (1 / 2 ≤ z →
        |rcA2 k l z| ≤ 300000 * (1 - z) ^ 2 ∧
        |2 * z ^ 5 * rcW k l z| ≤ 2000000 * (1 - z) ^ 2) := by
  have hz_le1 : z ≤ 1 := hz1.le
  have hl_le8 : l ≤ 8 := by rcases hl with rfl | rfl | rfl | rfl | rfl <;> decide
  have hk_pos : 2 ≤ k ∧ k ≤ 4 := by rcases hk with rfl | rfl <;> decide
  set n1 := l + 6 - k
  set n2 := l + 12
  have hn1_pos : 1 ≤ n1 := by omega
  have hn2_pos : 1 ≤ n2 := by omega
  have hn1_le : n1 ≤ 12 := by omega
  have hn2_le : n2 ≤ 20 := by omega
  have hq_le1 : |(z ^ n1 - 1) / (n1 : ℝ) - (z ^ n2 - 1) / (n2 : ℝ)| ≤ 2 := by
    have h1 : |(z ^ n1 - 1) / (n1 : ℝ)| ≤ 1 := by
      rw [abs_div, abs_of_pos (a := (n1 : ℝ)) (Nat.cast_pos.mpr hn1_pos)]
      have hsub : |z ^ n1 - 1| ≤ 1 := by
        rw [abs_sub_comm, abs_of_nonneg (sub_nonneg.mpr (pow_le_one₀ hz0.le hz_le1))]
        linarith [pow_nonneg hz0.le n1]
      have hn1_ge : (1 : ℝ) ≤ n1 := by exact_mod_cast hn1_pos
      exact (div_le_one (Nat.cast_pos.mpr hn1_pos)).mpr (hsub.trans hn1_ge)
    have h2 : |(z ^ n2 - 1) / (n2 : ℝ)| ≤ 1 := by
      rw [abs_div, abs_of_pos (a := (n2 : ℝ)) (Nat.cast_pos.mpr hn2_pos)]
      have hsub : |z ^ n2 - 1| ≤ 1 := by
        rw [abs_sub_comm, abs_of_nonneg (sub_nonneg.mpr (pow_le_one₀ hz0.le hz_le1))]
        linarith [pow_nonneg hz0.le n2]
      have hn2_ge : (1 : ℝ) ≤ n2 := by exact_mod_cast hn2_pos
      exact (div_le_one (Nat.cast_pos.mpr hn2_pos)).mpr (hsub.trans hn2_ge)
    linarith [abs_sub_le_add ((z ^ n1 - 1) / (n1 : ℝ)) ((z ^ n2 - 1) / (n2 : ℝ))]
  have hq_sq : |(z ^ n1 - 1) / (n1 : ℝ) - (z ^ n2 - 1) / (n2 : ℝ)| ≤ 20 * (1 - z) ^ 2 := by
    obtain ⟨b10, b11⟩ := pow_sub_one_sub_linear_bounds n1 hz0.le hz_le1
    obtain ⟨b20, b21⟩ := pow_sub_one_sub_linear_bounds n2 hz0.le hz_le1
    have eq1 : (z ^ n1 - 1) / (n1 : ℝ) - (z - 1)
        = (z ^ n1 - 1 - (n1 : ℝ) * (z - 1)) / (n1 : ℝ) := by
      field_simp [(Nat.cast_pos.mpr hn1_pos).ne']
    have eq2 : (z ^ n2 - 1) / (n2 : ℝ) - (z - 1)
        = (z ^ n2 - 1 - (n2 : ℝ) * (z - 1)) / (n2 : ℝ) := by
      field_simp [(Nat.cast_pos.mpr hn2_pos).ne']
    have d1 : 0 ≤ (z ^ n1 - 1) / (n1 : ℝ) - (z - 1) ∧
        (z ^ n1 - 1) / (n1 : ℝ) - (z - 1) ≤ (n1 : ℝ) * (1 - z) ^ 2 := by
      rw [eq1]; refine ⟨div_nonneg b10 (by positivity), ?_⟩
      rw [div_le_iff₀ (Nat.cast_pos.mpr hn1_pos)]; nlinarith
    have d2 : 0 ≤ (z ^ n2 - 1) / (n2 : ℝ) - (z - 1) ∧
        (z ^ n2 - 1) / (n2 : ℝ) - (z - 1) ≤ (n2 : ℝ) * (1 - z) ^ 2 := by
      rw [eq2]; refine ⟨div_nonneg b20 (by positivity), ?_⟩
      rw [div_le_iff₀ (Nat.cast_pos.mpr hn2_pos)]; nlinarith
    have hn1_r : (n1 : ℝ) ≤ 12 := by exact_mod_cast hn1_le
    have hn2_r : (n2 : ℝ) ≤ 20 := by exact_mod_cast hn2_le
    rw [abs_le]
    constructor <;> nlinarith [sq_nonneg (1 - z)]
  have hfac_le1 : 6 / ((k : ℝ) + 6) ≤ 3 / 4 := by
    rcases hk with rfl | rfl <;> norm_num
  have hA2_1 : |rcA2 k l z| ≤ 2 / z ^ 14 := by
    unfold rcA2
    rw [abs_mul, abs_mul, abs_of_pos (a := 6 / ((k : ℝ) + 6)) (by positivity),
      abs_of_pos (a := 1 / z ^ (l + 6)) (by positivity)]
    have hz_pow : 1 / z ^ (l + 6) ≤ 1 / z ^ 14 :=
      one_div_le_one_div_of_le (pow_pos hz0 14)
        (pow_le_pow_of_le_one hz0.le hz_le1 (by omega))
    have hm := mul_le_mul (hfac_le1.trans (by norm_num : (3 / 4 : ℝ) ≤ 1))
      hz_pow (by positivity) zero_le_one
    have hm2 := mul_le_mul hm hq_le1 (abs_nonneg _) (by positivity)
    dsimp only [n1, n2] at hm2
    exact hm2.trans_eq (by ring)
  have hW_1 : |2 * z ^ 5 * rcW k l z| ≤ 6 / z ^ 15 := by
    rw [← rcA2_eq_neg_W hk hl hz0.ne', abs_neg, abs_div, abs_mul,
      abs_of_pos zero_lt_three, abs_of_pos hz0]
    calc 3 * |rcA2 k l z| / z ≤ 3 * (2 / z ^ 14) / z := by gcongr
      _ = 6 / z ^ 15 := by field_simp [hz0.ne']; ring
  refine ⟨hA2_1, hW_1, fun hh ↦ ?_⟩
  have hz_inv14 : 1 / z ^ (l + 6) ≤ 16384 := by
    have h14 : (1 / 16384 : ℝ) ≤ z ^ 14 := by
      calc (1 / 16384 : ℝ) = (1 / 2) ^ 14 := by norm_num
        _ ≤ z ^ 14 := pow_le_pow_left₀ (by norm_num) hh 14
    have hl14 : z ^ 14 ≤ z ^ (l + 6) := pow_le_pow_of_le_one hz0.le hz_le1 (by omega)
    rw [div_le_iff₀ (pow_pos hz0 (l + 6))]
    nlinarith
  have hA2_2 : |rcA2 k l z| ≤ 300000 * (1 - z) ^ 2 := by
    unfold rcA2
    rw [abs_mul, abs_mul, abs_of_pos (a := 6 / ((k : ℝ) + 6)) (by positivity),
      abs_of_pos (a := 1 / z ^ (l + 6)) (by positivity)]
    have hm := mul_le_mul hfac_le1 hz_inv14 (by positivity) (by norm_num)
    have hm2 := mul_le_mul hm hq_sq (abs_nonneg _) (by positivity)
    dsimp only [n1, n2] at hm2
    linarith [sq_nonneg (1 - z)]
  have hW_2 : |2 * z ^ 5 * rcW k l z| ≤ 2000000 * (1 - z) ^ 2 := by
    rw [← rcA2_eq_neg_W hk hl hz0.ne', abs_neg, abs_div, abs_mul,
      abs_of_pos zero_lt_three, abs_of_pos hz0]
    rw [div_le_iff₀ hz0]
    have hm_z : 1000000 * (1 - z) ^ 2 ≤ 2000000 * (1 - z) ^ 2 * z := by
      nlinarith [sq_nonneg (1 - z)]
    linarith [hA2_2, hm_z, sq_nonneg (1 - z)]
  exact ⟨hA2_2, hW_2⟩

private lemma hasDerivAt_S1 {k : ℕ} (hk : k = 2 ∨ k = 4) {z : ℝ} (hz0 : 0 < z) (hz1 : z < 1)
    (y : ℝ) :
    HasDerivAt (fun t ↦ rcA1 k t * rcM3 t y)
      (6 * z ^ 5 * rcM3 z y
        + (18 / ((k : ℝ) + 6)) * (1 / z ^ (k + 1) - z ^ 5)
            * (rcN2 z y - y * rcM3_y z y + ((k : ℝ) / 3) * rcM3 z y)) z := by
  have hdM3 := (hasDerivAt_rcM3_z hz0 hz1 y).1
  rcases hk with rfl | rfl
  · have hdA1 : HasDerivAt (rcA1 2)
        ((6 / ((2 : ℝ) + 6)) * (6 * z ^ 5 + 2 / z ^ 3)) z := by
      unfold rcA1
      have h1 := (hasDerivAt_pow 6 z).fun_sub ((hasDerivAt_const z (1 : ℝ)).fun_div
        (hasDerivAt_pow 2 z) (pow_pos hz0 2).ne')
      exact (h1.const_mul _).congr_deriv (by push_cast; field_simp [hz0.ne']; ring)
    refine (hdA1.fun_mul hdM3).congr_deriv ?_
    unfold rcA1; push_cast; field_simp [hz0.ne']; ring
  · have hdA1 : HasDerivAt (rcA1 4)
        ((6 / ((4 : ℝ) + 6)) * (6 * z ^ 5 + 4 / z ^ 5)) z := by
      unfold rcA1
      have h1 := (hasDerivAt_pow 6 z).fun_sub ((hasDerivAt_const z (1 : ℝ)).fun_div
        (hasDerivAt_pow 4 z) (pow_pos hz0 4).ne')
      exact (h1.const_mul _).congr_deriv (by push_cast; field_simp [hz0.ne']; ring)
    refine (hdA1.fun_mul hdM3).congr_deriv ?_
    unfold rcA1; push_cast; field_simp [hz0.ne']; ring

private lemma hasDerivAt_S2 {k l : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8) {z : ℝ} (hz0 : 0 < z) (hz1 : z < 1) (y : ℝ) :
    HasDerivAt (fun t ↦ rcA2 k l t * rcN2 t y)
      ((6 / ((k : ℝ) + 6)) * (1 / z ^ (k + 1) - z ^ 5) * rcN2 z y
        + 2 * z ^ 5 * rcW k l z
            * (rcM3_yyyy z y - y * rcN2_y z y + ((l : ℝ) / 3) * rcN2 z y)) z := by
  have hdN2 := (hasDerivAt_rcM3_z hz0 hz1 y).2
  have hdA2 : HasDerivAt (rcA2 k l)
      ((6 / ((k : ℝ) + 6)) * (1 / z ^ (k + 1) - z ^ 5)
        - (((l : ℝ) + 6) / z) * rcA2 k l z) z := by
    unfold rcA2
    have h1 := (hasDerivAt_const z (1 : ℝ)).fun_div
      (hasDerivAt_pow (l + 6) z) (pow_pos hz0 (l + 6)).ne'
    have h2 := (((hasDerivAt_pow (l + 6 - k) z).sub_const 1).div_const
      ((l + 6 - k : ℕ) : ℝ)).fun_sub
      (((hasDerivAt_pow (l + 12) z).sub_const 1).div_const ((l + 12 : ℕ) : ℝ))
    refine ((h1.const_mul (6 / ((k : ℝ) + 6))).fun_mul h2).congr_deriv ?_
    rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl
    all_goals
      norm_num; field_simp [hz0.ne']; ring
  refine (hdA2.fun_mul hdN2).congr_deriv ?_
  rw [← rcA2_eq_neg_W hk hl hz0.ne']
  field_simp [hz0.ne']; ring

private lemma step1_fR_bound {k : ℕ} (hk : k = 2 ∨ k = 4) {z : ℝ} (hz : z ∈ Ioo (0 : ℝ) 1)
    (y : ℝ) :
    |(18 / ((k : ℝ) + 6)) * (1 / z ^ (k + 1) - z ^ 5)
      * (rcN2 z y - y * rcM3_y z y + ((k : ℝ) / 3) * rcM3 z y)|
        ≤ 30000 * (1 + (√(1 - z))⁻¹) * (1 + y ^ 6) := by
  have hz0 : 0 < z := hz.1
  obtain ⟨_, hb_all, hb_hi⟩ := rcA1_bounds hk hz0 hz.2
  have hfac : 18 / ((k : ℝ) + 6) ≤ 3 := by
    rw [div_le_iff₀ (by positivity)]; linarith [Nat.cast_nonneg (α := ℝ) k]
  have hk3 : (k : ℝ) / 3 ≤ 2 := by rcases hk with rfl | rfl <;> norm_num
  by_cases hh : z ≤ 1 / 2
  · obtain ⟨m0, _, m2, _, _⟩ := rcM3_family_le_near_zero hz0.le hh y
    have hym1 : |y * rcM3_y z y| ≤ 80 * z ^ 18 * (1 + y ^ 6) := by
      set w := z ^ 6
      have hw0 : 0 ≤ w := pow_nonneg hz0.le 6
      have hw_le : w ≤ 1 / 64 := (pow_le_pow_left₀ hz0.le hh 6).trans_eq (by norm_num)
      have hw1 : 63 / 64 ≤ 1 - w := by linarith
      have hw1_pos : 0 < 1 - w := by linarith
      set u := w * y ^ 2 / (2 * (1 - w))
      have hu0 : 0 ≤ u := by positivity
      have hu_le : u ≤ w * y ^ 2 := by
        dsimp only [u]; rw [div_le_iff₀ (by positivity)]
        nlinarith only [hw1, mul_nonneg hw0 (sq_nonneg y)]
      set E := Real.exp (-u)
      have hE0 : 0 < E := Real.exp_pos (-u)
      have hE1 : E ≤ 1 := Real.exp_le_one_iff.mpr (neg_nonpos.mpr hu0)
      obtain ⟨_, ⟨hb1_0, hb1_1⟩, _⟩ := exp_neg_taylor_bounds hu0
      obtain ⟨_, ha1, _⟩ := inv_sqrt_taylor_bounds hw0 hw_le
      obtain ⟨_, hy2, _, hy4, _⟩ := poly_abs_helper y
      set a1 := (√(1 - w) ^ 3)⁻¹ - (1 + 3 * w / 2)
      set b1 := E - (1 - u)
      have hid : y * rcM3_y z y
          = -(w * y ^ 2 * a1 * E) - w * y ^ 2 * (1 + 3 * w / 2) * b1
            + w ^ 3 * (5 * y ^ 4 / (4 * (1 - w))) := by
        change y * (-(w * y / √(1 - w) ^ 3) * E + w * y - (w ^ 2 / 2) * (y ^ 3 - 3 * y)) = _
        rw [div_eq_mul_inv (w * y) (√(1 - w) ^ 3)]
        dsimp only [u, a1, b1]
        field_simp [hw1_pos.ne']
        ring
      have hw3_eq : w ^ 3 = z ^ 18 := by dsimp only [w]; ring
      rw [hid, ← hw3_eq]
      have hb1_le : b1 ≤ w ^ 2 * y ^ 4 / 2 := by
        have hu2 : u ^ 2 ≤ (w * y ^ 2) ^ 2 := pow_le_pow_left₀ hu0 hu_le 2
        linarith only [hb1_1, hu2, show (w * y ^ 2) ^ 2 = w ^ 2 * y ^ 4 by ring]
      have t1 : |-(w * y ^ 2 * a1 * E)| ≤ 6 * w ^ 3 * (1 + y ^ 6) := by
        rw [abs_neg, abs_mul, abs_mul, abs_mul, abs_of_nonneg hw0,
          abs_of_nonneg (sq_nonneg y), abs_of_pos hE0]
        have hm1 := mul_le_mul_of_nonneg_left ha1 (mul_nonneg hw0 (sq_nonneg y))
        have hm2 := mul_le_mul hm1 hE1 hE0.le (by positivity)
        have hrew : w * y ^ 2 * (6 * w ^ 2) * 1 = 6 * w ^ 3 * y ^ 2 := by ring
        rw [hrew] at hm2
        have hm3 := mul_le_mul_of_nonneg_left hy2 (by positivity : 0 ≤ 6 * w ^ 3)
        linarith only [hm2, hm3]
      have t2 : |w * y ^ 2 * (1 + 3 * w / 2) * b1| ≤ w ^ 3 * (1 + y ^ 6) := by
        rw [abs_mul, abs_mul, abs_mul, abs_of_nonneg hw0, abs_of_nonneg (sq_nonneg y),
          abs_of_pos (a := 1 + 3 * w / 2) (by positivity), abs_of_nonneg hb1_0]
        have hc : 1 + 3 * w / 2 ≤ 2 := by linarith only [hw_le]
        have hm := mul_le_mul hc hb1_le hb1_0 zero_le_two
        have hm2 := mul_le_mul_of_nonneg_left hm (mul_nonneg hw0 (sq_nonneg y))
        have hrew : w * y ^ 2 * (2 * (w ^ 2 * y ^ 4 / 2)) = w ^ 3 * y ^ 6 := by ring
        rw [hrew] at hm2
        linarith only [hm2, pow_nonneg hw0 3]
      have t3 : |w ^ 3 * (5 * y ^ 4 / (4 * (1 - w)))| ≤ 4 * w ^ 3 * (1 + y ^ 6) := by
        rw [abs_mul, abs_div, abs_of_nonneg (pow_nonneg hw0 3),
          abs_of_nonneg (a := 5 * y ^ 4) (by positivity),
          abs_of_pos (a := 4 * (1 - w)) (by positivity)]
        have hq : 5 * y ^ 4 / (4 * (1 - w)) ≤ 4 * (1 + y ^ 6) := by
          rw [div_le_iff₀ (by positivity)]
          have hden : 3 ≤ 4 * (1 - w) := by linarith only [hw1]
          have hm := mul_le_mul_of_nonneg_left hden (show (0 : ℝ) ≤ 4 * (1 + y ^ 6) by positivity)
          linarith only [hm, hy4, show (0 : ℝ) ≤ 1 + y ^ 6 by positivity]
        exact (mul_le_mul_of_nonneg_left hq (pow_nonneg hw0 3)).trans_eq (by ring)
      have hab1 := abs_add_le (-(w * y ^ 2 * a1 * E) - w * y ^ 2 * (1 + 3 * w / 2) * b1)
        (w ^ 3 * (5 * y ^ 4 / (4 * (1 - w))))
      have hab2 := abs_sub_le_add (-(w * y ^ 2 * a1 * E)) (w * y ^ 2 * (1 + 3 * w / 2) * b1)
      have hw3_y : 0 ≤ w ^ 3 * (1 + y ^ 6) := by positivity
      linarith only [hab1, hab2, t1, t2, t3, hw3_y]
    have hsum : |rcN2 z y - y * rcM3_y z y + ((k : ℝ) / 3) * rcM3 z y|
        ≤ 180 * z ^ 18 * (1 + y ^ 6) := by
      have ha := abs_add_le (rcN2 z y - y * rcM3_y z y) (((k : ℝ) / 3) * rcM3 z y)
      have hb := abs_sub_le_add (rcN2 z y) (y * rcM3_y z y)
      rw [abs_mul, abs_of_nonneg (a := (k : ℝ) / 3) (by positivity)] at ha
      have hm_k : ((k : ℝ) / 3) * |rcM3 z y| ≤ 2 * (20 * z ^ 18 * (1 + y ^ 6)) :=
        mul_le_mul hk3 m0 (abs_nonneg _) zero_le_two
      linarith only [ha, hb, m2, hym1, hm_k]
    rw [abs_mul, abs_mul, abs_of_pos (a := 18 / ((k : ℝ) + 6)) (by positivity)]
    have hm1 := mul_le_mul hfac hb_all (abs_nonneg _) zero_le_three
    have hm2 := mul_le_mul hm1 hsum (abs_nonneg _) (by positivity)
    have hcancel : 3 * (2 / z ^ 5) * (180 * z ^ 18 * (1 + y ^ 6))
        = 1080 * z ^ 13 * (1 + y ^ 6) := by field_simp [hz0.ne']; ring
    rw [hcancel] at hm2
    have hz13 : z ^ 13 ≤ 1 := pow_le_one₀ hz0.le hz.2.le
    have hy6_pos : 0 ≤ 1 + y ^ 6 := by positivity
    have h1 : 1080 * z ^ 13 * (1 + y ^ 6) ≤ 1080 * (1 + y ^ 6) := by
      nlinarith only [hz13, hy6_pos]
    have h2 : 0 ≤ (√(1 - z))⁻¹ * (1 + y ^ 6) := by positivity
    linarith only [hm2, h1, h2, hy6_pos]
  · have hh' : 1 / 2 ≤ z := (lt_of_not_ge hh).le
    obtain ⟨_, hb_1z⟩ := hb_hi hh'
    obtain ⟨n0, n1, _, n2, _, _, _⟩ := rcM3_family_le_near_one hz0.le hz.2 y
    have hsz_pos : 0 < √(1 - z) := Real.sqrt_pos.mpr (sub_pos.mpr hz.2)
    have hsz_le1 : √(1 - z) ≤ 1 := by
      calc √(1 - z) ≤ √1 := Real.sqrt_le_sqrt (by linarith)
        _ = 1 := Real.sqrt_one
    have h1_le3' : (√(1 - z))⁻¹ ≤ (√(1 - z) ^ 3)⁻¹ := by
      simpa using inv_anti₀ (pow_pos hsz_pos 3)
        (pow_le_pow_of_le_one hsz_pos.le hsz_le1 (by decide : 1 ≤ 3))
    have hsum : |rcN2 z y - y * rcM3_y z y + ((k : ℝ) / 3) * rcM3 z y|
        ≤ 26 * (√(1 - z) ^ 3)⁻¹ * (1 + y ^ 6) := by
      have ha := abs_add_le (rcN2 z y - y * rcM3_y z y) (((k : ℝ) / 3) * rcM3 z y)
      have hb := abs_sub_le_add (rcN2 z y) (y * rcM3_y z y)
      rw [abs_mul, abs_of_nonneg (a := (k : ℝ) / 3) (by positivity)] at ha
      have hi_y := mul_le_mul_of_nonneg_right h1_le3' (show (0 : ℝ) ≤ 1 + y ^ 6 by positivity)
      have hm_k : ((k : ℝ) / 3) * |rcM3 z y| ≤ 2 * (6 * (√(1 - z))⁻¹ * (1 + y ^ 6)) :=
        mul_le_mul hk3 n0 (abs_nonneg _) zero_le_two
      linarith only [ha, hb, n1, n2, hi_y, hm_k]
    have h1z_cancel : (1 - z) * (√(1 - z) ^ 3)⁻¹ = (√(1 - z))⁻¹ := by
      field_simp [hsz_pos.ne']
      exact (Real.sq_sqrt (sub_pos.mpr hz.2).le).symm
    rw [abs_mul, abs_mul, abs_of_pos (a := 18 / ((k : ℝ) + 6)) (by positivity)]
    have hm1 := mul_le_mul hfac hb_1z (abs_nonneg _) zero_le_three
    have hm2 := mul_le_mul hm1 hsum (abs_nonneg _) (by linarith [hz.2])
    have hsimp : 3 * (320 * (1 - z)) * (26 * (√(1 - z) ^ 3)⁻¹ * (1 + y ^ 6))
        = 24960 * (√(1 - z))⁻¹ * (1 + y ^ 6) := by
      calc 3 * (320 * (1 - z)) * (26 * (√(1 - z) ^ 3)⁻¹ * (1 + y ^ 6))
          = 24960 * ((1 - z) * (√(1 - z) ^ 3)⁻¹) * (1 + y ^ 6) := by ring
        _ = 24960 * (√(1 - z))⁻¹ * (1 + y ^ 6) := by rw [h1z_cancel]
    rw [hsimp] at hm2
    have hnn1 : 0 ≤ (√(1 - z))⁻¹ * (1 + y ^ 6) := by positivity
    have hnn2 : 0 ≤ 1 + y ^ 6 := by positivity
    linarith only [hm2, hnn1, hnn2]

private lemma step1_single_k {d k : ℕ} {F Q : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hk : k = 2 ∨ k = 4) (hQ : IsChaosOf k Q) :
    ∫ z in (0 : ℝ)..1,
        6 * z ^ 5 * ∫ x, rcM3 z (eval x F) * eval x Q ∂(stdGaussian d)
      = ∫ z in (0 : ℝ)..1,
          (6 / ((k : ℝ) + 6)) * (1 / z ^ (k + 1) - z ^ 5)
            * ∫ x, rcN2 z (eval x F) * eval x ((gam F F - C 3) * Q) ∂(stdGaussian d) := by
  let fL : ℝ → (Fin d → ℝ) → ℝ := fun z x ↦ 6 * z ^ 5 * (rcM3 z (eval x F) * eval x Q)
  let fR : ℝ → (Fin d → ℝ) → ℝ := fun z x ↦
    (18 / ((k : ℝ) + 6)) * (1 / z ^ (k + 1) - z ^ 5)
      * ((rcN2 z (eval x F) - eval x F * rcM3_y z (eval x F)
          + ((k : ℝ) / 3) * rcM3 z (eval x F)) * eval x Q)
  have hmaj_x : Integrable (fun x ↦ (1 + eval x F ^ 6) * (1 + eval x Q * eval x Q))
      (stdGaussian d) :=
    (integrable_eval ((1 + F ^ 6) * (1 + Q * Q))).congr (Eventually.of_forall fun x ↦ by simp)
  have hfL_prod : Integrable (Function.uncurry fL)
      ((volume.restrict (Ioc 0 1)).prod (stdGaussian d)) := by
    refine prod_integrable_of_split
      (by unfold fL rcM3 Function.uncurry; fun_prop)
      (integrableOn_z_majorant.const_mul 36) hmaj_x fun z hz x ↦ ?_
    have hz0 : 0 < z := hz.1
    have hz5 : z ^ 5 ≤ 1 := pow_le_one₀ hz0.le hz.2.le
    have hm3 := (rcM3_family_le_near_one hz0.le hz.2 (eval x F)).1
    have hq : |eval x Q| ≤ 1 + eval x Q * eval x Q := by
      nlinarith [sq_nonneg (|eval x Q| - 1), sq_abs (eval x Q)]
    dsimp only [fL]
    rw [← mul_assoc, abs_mul, abs_mul, abs_mul,
      abs_of_pos (a := (6 : ℝ)) (by norm_num), abs_of_pos (pow_pos hz0 5)]
    have h1 : 6 * z ^ 5 * |rcM3 z (eval x F)|
        ≤ 36 * (1 + (√(1 - z))⁻¹) * (1 + eval x F ^ 6) := by
      have hm := mul_le_mul (by linarith : 6 * z ^ 5 ≤ 6) hm3 (abs_nonneg _) (by positivity)
      have hsz_nn : 0 ≤ (√(1 - z))⁻¹ := by positivity
      nlinarith [show (0 : ℝ) ≤ 1 + eval x F ^ 6 by positivity,
        mul_nonneg hsz_nn (show (0 : ℝ) ≤ 1 + eval x F ^ 6 by positivity)]
    exact (mul_le_mul h1 hq (abs_nonneg _) (by positivity)).trans_eq (by ring)
  have hfR_prod : Integrable (Function.uncurry fR)
      ((volume.restrict (Ioc 0 1)).prod (stdGaussian d)) := by
    refine prod_integrable_of_split
      (by unfold fR rcN2 rcM3_y rcM3 Function.uncurry; fun_prop)
      (integrableOn_z_majorant.const_mul 30000) hmaj_x fun z hz x ↦ ?_
    have hq : |eval x Q| ≤ 1 + eval x Q * eval x Q := by
      nlinarith [sq_nonneg (|eval x Q| - 1), sq_abs (eval x Q)]
    dsimp only [fR]
    rw [← mul_assoc, abs_mul]
    exact (mul_le_mul (step1_fR_bound hk hz (eval x F)) hq (abs_nonneg _)
      (by positivity)).trans_eq (by ring)
  have hpt_zero : ∀ x, ∫ z in (0 : ℝ)..1, (fL z x + fR z x) = 0 := fun x ↦ by
    set y := eval x F
    let S1 : ℝ → ℝ := fun z ↦ rcA1 k z * rcM3 z y * eval x Q
    have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt_of_tendsto zero_lt_one
      (f := S1) (f' := fun z ↦ fL z x + fR z x) (fa := 0) (fb := 0)
      (fun z hz ↦ by
        have hd := (hasDerivAt_S1 hk hz.1 hz.2 y).mul_const (eval x Q)
        exact hd.congr_deriv (by dsimp only [fL, fR, y]; ring))
      (by
        rw [intervalIntegrable_iff_integrableOn_Ioc_of_le zero_le_one]
        have hmaj_z : Integrable (fun z : ℝ ↦
            ((36 + 30000) * (1 + y ^ 6) * |eval x Q|) * (1 + (√(1 - z))⁻¹))
            (volume.restrict (Ioo 0 1)) := by
          have h := integrableOn_z_majorant.const_mul
            ((36 + 30000) * (1 + y ^ 6) * |eval x Q|)
          rwa [← Measure.restrict_congr_set Ioo_ae_eq_Ioc] at h
        unfold IntegrableOn
        rw [← Measure.restrict_congr_set Ioo_ae_eq_Ioc]
        refine hmaj_z.mono'
          (Measurable.aestronglyMeasurable (by unfold fL fR rcN2 rcM3_y rcM3; fun_prop)) ?_
        filter_upwards [ae_restrict_mem measurableSet_Ioo] with z hz
        have hz0 : 0 < z := hz.1
        rw [Real.norm_eq_abs]
        have hab := abs_add_le (fL z x) (fR z x)
        have hz5 : z ^ 5 ≤ 1 := pow_le_one₀ hz0.le hz.2.le
        have hm3 := (rcM3_family_le_near_one hz0.le hz.2 y).1
        have hL_le : |fL z x| ≤ 36 * (1 + (√(1 - z))⁻¹) * (1 + y ^ 6) * |eval x Q| := by
          dsimp only [fL, y]
          rw [← mul_assoc, abs_mul, abs_mul, abs_mul,
            abs_of_pos (a := (6 : ℝ)) (by norm_num), abs_of_pos (pow_pos hz0 5)]
          have hm := mul_le_mul (by linarith : 6 * z ^ 5 ≤ 6) hm3 (abs_nonneg _) (by positivity)
          have hsz_nn : 0 ≤ (√(1 - z))⁻¹ := by positivity
          have h1 : 6 * z ^ 5 * |rcM3 z y| ≤ 36 * (1 + (√(1 - z))⁻¹) * (1 + y ^ 6) := by
            nlinarith [show (0 : ℝ) ≤ 1 + y ^ 6 by positivity,
              mul_nonneg hsz_nn (show (0 : ℝ) ≤ 1 + y ^ 6 by positivity)]
          exact mul_le_mul_of_nonneg_right h1 (abs_nonneg _)
        have hR_le : |fR z x| ≤ 30000 * (1 + (√(1 - z))⁻¹) * (1 + y ^ 6) * |eval x Q| := by
          dsimp only [fR, y]; rw [← mul_assoc, abs_mul]
          exact mul_le_mul_of_nonneg_right (step1_fR_bound hk hz y) (abs_nonneg _)
        linarith only [hab, hL_le, hR_le])
      (by
        refine Metric.tendsto_nhds.mpr fun ε hε ↦ ?_
        have hc : Tendsto (fun z : ℝ ↦ 40 * z ^ 14 * (1 + y ^ 6) * |eval x Q|)
            (𝓝[>] 0) (𝓝 0) := by
          have hcont : Continuous (fun z : ℝ ↦ 40 * z ^ 14 * (1 + y ^ 6) * |eval x Q|) :=
            by fun_prop
          have ht := (hcont.tendsto 0).mono_left (nhdsWithin_le_nhds (s := Ioi 0))
          simp only [zero_pow (by decide : 14 ≠ 0), mul_zero, zero_mul] at ht
          exact ht
        filter_upwards [Ioo_mem_nhdsGT (by norm_num : (0 : ℝ) < 1 / 2),
          (tendsto_order.mp hc).2 ε hε] with z hz hlt
        have hz0 : 0 < z := hz.1
        obtain ⟨ha1, _, _⟩ := rcA1_bounds hk hz0 (hz.2.trans (by norm_num))
        obtain ⟨hm0, _, _, _, _⟩ := rcM3_family_le_near_zero hz0.le hz.2.le y
        rw [Real.dist_eq, sub_zero]
        dsimp only [S1]
        rw [abs_mul, abs_mul]
        have hm := mul_le_mul ha1 hm0 (abs_nonneg _) (by positivity)
        have hsimp : (2 / z ^ 4) * (20 * z ^ 18 * (1 + y ^ 6))
            = 40 * z ^ 14 * (1 + y ^ 6) := by field_simp [hz0.ne']; ring
        rw [hsimp] at hm
        exact (mul_le_mul_of_nonneg_right hm (abs_nonneg _)).trans_lt hlt)
      (by
        refine Metric.tendsto_nhds.mpr fun ε hε ↦ ?_
        have hc : Tendsto (fun z : ℝ ↦ 960 * √(1 - z) * (1 + y ^ 6) * |eval x Q|)
            (𝓝[<] 1) (𝓝 0) := by
          have hcont : Continuous (fun z : ℝ ↦ 960 * √(1 - z) * (1 + y ^ 6) * |eval x Q|) :=
            by fun_prop
          have ht := (hcont.tendsto 1).mono_left (nhdsWithin_le_nhds (s := Iio 1))
          simp only [sub_self, Real.sqrt_zero, mul_zero, zero_mul] at ht
          exact ht
        filter_upwards [Ioo_mem_nhdsLT (by norm_num : (1 / 2 : ℝ) < 1),
          (tendsto_order.mp hc).2 ε hε] with z hz hlt
        have hz0 : 0 < z := by linarith [hz.1]
        obtain ⟨_, _, hb_hi⟩ := rcA1_bounds hk hz0 hz.2
        obtain ⟨ha1_1z, _⟩ := hb_hi hz.1.le
        obtain ⟨hm0, _, _, _, _, _, _⟩ := rcM3_family_le_near_one hz0.le hz.2 y
        rw [Real.dist_eq, sub_zero]
        dsimp only [S1]
        rw [abs_mul, abs_mul]
        have h1z_pos : 0 < 1 - z := sub_pos.mpr hz.2
        have hm := mul_le_mul ha1_1z hm0 (abs_nonneg _) (by positivity)
        have hsz : 0 < √(1 - z) := Real.sqrt_pos.mpr h1z_pos
        have hcancel : (160 * (1 - z)) * (6 * (√(1 - z))⁻¹ * (1 + y ^ 6))
            = 960 * √(1 - z) * (1 + y ^ 6) := by
          field_simp [hsz.ne']
          rw [Real.sq_sqrt h1z_pos.le]; ring
        rw [hcancel] at hm
        exact (mul_le_mul_of_nonneg_right hm (abs_nonneg _)).trans_lt hlt)
    rw [hftc, sub_zero]
  have hswapLR : ∫ z in (0 : ℝ)..1, ∫ x, (fL z x + fR z x) ∂(stdGaussian d)
      = ∫ x, (∫ z in (0 : ℝ)..1, (fL z x + fR z x)) ∂(stdGaussian d) := by
    apply intervalIntegral_integral_swap
    rw [uIoc_of_le zero_le_one]
    exact hfL_prod.add hfR_prod
  simp_rw [hpt_zero, integral_zero] at hswapLR
  have hiL_z : IntervalIntegrable (fun z ↦ ∫ x, fL z x ∂(stdGaussian d)) volume 0 1 := by
    rw [intervalIntegrable_iff_integrableOn_Ioc_of_le zero_le_one]
    exact hfL_prod.integral_prod_left
  have hiR_z : IntervalIntegrable (fun z ↦ ∫ x, fR z x ∂(stdGaussian d)) volume 0 1 := by
    rw [intervalIntegrable_iff_integrableOn_Ioc_of_le zero_le_one]
    exact hfR_prod.integral_prod_left
  have hsplit_LR : ∫ z in (0 : ℝ)..1, ∫ x, (fL z x + fR z x) ∂(stdGaussian d)
      = (∫ z in (0 : ℝ)..1, ∫ x, fL z x ∂(stdGaussian d))
        + (∫ z in (0 : ℝ)..1, ∫ x, fR z x ∂(stdGaussian d)) := by
    rw [← intervalIntegral.integral_add hiL_z hiR_z,
      intervalIntegral.integral_of_le zero_le_one, intervalIntegral.integral_of_le zero_le_one,
      integral_Ioc_eq_integral_Ioo, integral_Ioc_eq_integral_Ioo]
    refine setIntegral_congr_fun measurableSet_Ioo fun z hz ↦ ?_
    have hsz_pos : 0 < √(1 - z) := Real.sqrt_pos.mpr (sub_pos.mpr hz.2)
    have i1 : Integrable (fL z) (stdGaussian d) := by
      have hm3_c : Continuous (rcM3 z) :=
        continuous_iff_continuousAt.mpr fun y ↦ (hasDerivAt_rcM3_y hz.1.le hz.2 y).1.continuousAt
      exact (integrable_comp_mul_eval_poly6 F Q hm3_c (by positivity) fun y ↦
        (rcM3_family_le_near_one hz.1.le hz.2 y).1).const_mul (6 * z ^ 5)
    have i2 : Integrable (fR z) (stdGaussian d) := by
      have hc : Continuous (fun y ↦ rcN2 z y - y * rcM3_y z y + ((k : ℝ) / 3) * rcM3 z y) := by
        have c0 : Continuous (rcM3 z) := continuous_iff_continuousAt.mpr fun y ↦
          (hasDerivAt_rcM3_y hz.1.le hz.2 y).1.continuousAt
        have c1 : Continuous (rcM3_y z) := continuous_iff_continuousAt.mpr fun y ↦
          (hasDerivAt_rcM3_y hz.1.le hz.2 y).2.1.continuousAt
        have c2 : Continuous (rcN2 z) := continuous_iff_continuousAt.mpr fun y ↦
          (hasDerivAt_rcM3_y hz.1.le hz.2 y).2.2.1.continuousAt
        fun_prop
      have hsz_le1 : √(1 - z) ≤ 1 := by
        calc √(1 - z) ≤ √1 := Real.sqrt_le_sqrt (by linarith [hz.1])
          _ = 1 := Real.sqrt_one
      have h1_le3 : (√(1 - z))⁻¹ ≤ (√(1 - z) ^ 3)⁻¹ := by
        simpa using inv_anti₀ (pow_pos hsz_pos 3)
          (pow_le_pow_of_le_one hsz_pos.le hsz_le1 (by decide : 1 ≤ 3))
      have hk3 : (k : ℝ) / 3 ≤ 2 := by rcases hk with rfl | rfl <;> norm_num
      refine (integrable_comp_mul_eval_poly6 F Q hc (M := 26 * (√(1 - z) ^ 3)⁻¹)
        (by positivity) fun y ↦ ?_).const_mul ((18 / ((k : ℝ) + 6)) * (1 / z ^ (k + 1) - z ^ 5))
      obtain ⟨m0, m1, _, m2, _, _, _⟩ := rcM3_family_le_near_one hz.1.le hz.2 y
      have ha := abs_add_le (rcN2 z y - y * rcM3_y z y) (((k : ℝ) / 3) * rcM3 z y)
      have hb := abs_sub_le_add (rcN2 z y) (y * rcM3_y z y)
      rw [abs_mul, abs_of_nonneg (a := (k : ℝ) / 3) (by positivity)] at ha
      have hi_y := mul_le_mul_of_nonneg_right h1_le3 (show (0 : ℝ) ≤ 1 + y ^ 6 by positivity)
      have hm_k : ((k : ℝ) / 3) * |rcM3 z y| ≤ 2 * (6 * (√(1 - z))⁻¹ * (1 + y ^ 6)) :=
        mul_le_mul hk3 m0 (abs_nonneg _) zero_le_two
      linarith only [ha, hb, m1, m2, hi_y, hm_k]
    exact integral_add i1 i2
  rw [hsplit_LR] at hswapLR
  have hL_eq : ∫ z in (0 : ℝ)..1, ∫ x, fL z x ∂(stdGaussian d)
      = ∫ z in (0 : ℝ)..1,
          6 * z ^ 5 * ∫ x, rcM3 z (eval x F) * eval x Q ∂(stdGaussian d) := by
    refine intervalIntegral.integral_congr fun z _ ↦ ?_
    dsimp only [fL]; exact integral_const_mul _ _
  have hR_eq : ∫ z in (0 : ℝ)..1, ∫ x, fR z x ∂(stdGaussian d)
      = -(∫ z in (0 : ℝ)..1,
          (6 / ((k : ℝ) + 6)) * (1 / z ^ (k + 1) - z ^ 5)
            * ∫ x, rcN2 z (eval x F) * eval x ((gam F F - C 3) * Q) ∂(stdGaussian d)) := by
    rw [← intervalIntegral.integral_neg,
      intervalIntegral.integral_of_le zero_le_one, intervalIntegral.integral_of_le zero_le_one,
      integral_Ioc_eq_integral_Ioo, integral_Ioc_eq_integral_Ioo]
    refine setIntegral_congr_fun measurableSet_Ioo fun z hz ↦ ?_
    dsimp only [fR]; rw [integral_const_mul]
    have hd := fun y ↦ hasDerivAt_rcM3_y hz.1.le hz.2 y
    have hc2 : Continuous (rcN2 z) :=
      continuous_iff_continuousAt.mpr fun y ↦ (hd y).2.2.1.continuousAt
    have hsz_pos : 0 < √(1 - z) := Real.sqrt_pos.mpr (sub_pos.mpr hz.2)
    have hsz_le1 : √(1 - z) ≤ 1 := by
      calc √(1 - z) ≤ √1 := Real.sqrt_le_sqrt (by linarith [hz.1])
        _ = 1 := Real.sqrt_one
    have h1_le3 : (√(1 - z))⁻¹ ≤ (√(1 - z) ^ 3)⁻¹ := by
      simpa using inv_anti₀ (pow_pos hsz_pos 3)
        (pow_le_pow_of_le_one hsz_pos.le hsz_le1 (by decide : 1 ≤ 3))
    have hres := hF.stein_ouL_resolvent_poly6 hQ
      (fun y ↦ (hd y).1) (fun y ↦ (hd y).2.1) hc2
      (M := 8 * (√(1 - z) ^ 3)⁻¹) (by positivity)
      (fun y ↦ by
        have hm0 := (rcM3_family_le_near_one hz.1.le hz.2 y).1
        have hi_y := mul_le_mul_of_nonneg_right h1_le3 (show (0 : ℝ) ≤ 1 + y ^ 6 by positivity)
        have hnn : 0 ≤ (√(1 - z) ^ 3)⁻¹ * (1 + y ^ 6) := by positivity
        linarith only [hm0, hi_y, hnn])
      (fun y ↦ by
        have hm1 := (rcM3_family_le_near_one hz.1.le hz.2 y).2.2.1
        have hnn : 0 ≤ (√(1 - z) ^ 3)⁻¹ * (1 + y ^ 6) := by positivity
        linarith only [hm1, hnn])
      (fun y ↦ (rcM3_family_le_near_one hz.1.le hz.2 y).2.2.2.1)
    rw [hres]; ring
  rw [hL_eq, hR_eq] at hswapLR
  linarith only [hswapLR]

private lemma step2_gL_bound {k : ℕ} (hk : k = 2 ∨ k = 4) {z : ℝ} (hz : z ∈ Ioo (0 : ℝ) 1)
    (y : ℝ) :
    |(6 / ((k : ℝ) + 6)) * (1 / z ^ (k + 1) - z ^ 5) * rcN2 z y|
      ≤ 3000 * (1 + (√(1 - z))⁻¹) * (1 + y ^ 6) := by
  have hz0 : 0 < z := hz.1
  obtain ⟨_, hb_all, hb_hi⟩ := rcA1_bounds hk hz0 hz.2
  have hfac : 6 / ((k : ℝ) + 6) ≤ 1 := by
    rw [div_le_one (by positivity)]; linarith [Nat.cast_nonneg (α := ℝ) k]
  by_cases hh : z ≤ 1 / 2
  · obtain ⟨_, _, m2, _, _⟩ := rcM3_family_le_near_zero hz0.le hh y
    rw [abs_mul, abs_mul, abs_of_pos (a := 6 / ((k : ℝ) + 6)) (by positivity)]
    have hm1 := mul_le_mul hfac hb_all (abs_nonneg _) zero_le_one
    have hm2 := mul_le_mul hm1 m2 (abs_nonneg _) (by positivity)
    have hcancel : 1 * (2 / z ^ 5) * (60 * z ^ 18 * (1 + y ^ 6))
        = 120 * z ^ 13 * (1 + y ^ 6) := by field_simp [hz0.ne']; ring
    rw [hcancel] at hm2
    have hz13 : z ^ 13 ≤ 1 := pow_le_one₀ hz0.le hz.2.le
    have hy6_pos : 0 ≤ 1 + y ^ 6 := by positivity
    have h1 : 120 * z ^ 13 * (1 + y ^ 6) ≤ 120 * (1 + y ^ 6) := by nlinarith only [hz13, hy6_pos]
    have h2 : 0 ≤ (√(1 - z))⁻¹ * (1 + y ^ 6) := by positivity
    linarith only [hm2, h1, h2, hy6_pos]
  · obtain ⟨_, hb_1z⟩ := hb_hi (lt_of_not_ge hh).le
    obtain ⟨_, _, _, n2, _, _, _⟩ := rcM3_family_le_near_one hz0.le hz.2 y
    have h1z_pos : 0 < 1 - z := sub_pos.mpr hz.2
    have hsz : 0 < √(1 - z) := Real.sqrt_pos.mpr h1z_pos
    have h1z_cancel : (1 - z) * (√(1 - z) ^ 3)⁻¹ = (√(1 - z))⁻¹ := by
      field_simp [hsz.ne']
      exact (Real.sq_sqrt h1z_pos.le).symm
    rw [abs_mul, abs_mul, abs_of_pos (a := 6 / ((k : ℝ) + 6)) (by positivity)]
    have hm1 := mul_le_mul hfac hb_1z (abs_nonneg _) zero_le_one
    have hm2 := mul_le_mul hm1 n2 (abs_nonneg _) (by positivity)
    have hsimp : 1 * (320 * (1 - z)) * (8 * (√(1 - z) ^ 3)⁻¹ * (1 + y ^ 6))
        = 2560 * (√(1 - z))⁻¹ * (1 + y ^ 6) := by
      calc 1 * (320 * (1 - z)) * (8 * (√(1 - z) ^ 3)⁻¹ * (1 + y ^ 6))
          = 2560 * ((1 - z) * (√(1 - z) ^ 3)⁻¹) * (1 + y ^ 6) := by ring
        _ = 2560 * (√(1 - z))⁻¹ * (1 + y ^ 6) := by rw [h1z_cancel]
    rw [hsimp] at hm2
    have hnn1 : 0 ≤ (√(1 - z))⁻¹ * (1 + y ^ 6) := by positivity
    have hnn2 : 0 ≤ 1 + y ^ 6 := by positivity
    linarith only [hm2, hnn1, hnn2]

private lemma step2_gR_bound {k l : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8) {z : ℝ} (hz : z ∈ Ioo (0 : ℝ) 1) (y : ℝ) :
    |2 * z ^ 5 * rcW k l z
      * (rcM3_yyyy z y - y * rcN2_y z y + ((l : ℝ) / 3) * rcN2 z y)|
        ≤ 150000000 * (1 + (√(1 - z))⁻¹) * (1 + y ^ 6) := by
  have hz0 : 0 < z := hz.1
  obtain ⟨_, hw_all, hw_hi⟩ := rcA2_bounds hk hl hz0 hz.2
  have hl3 : (l : ℝ) / 3 ≤ 3 := by rcases hl with rfl | rfl | rfl | rfl | rfl <;> norm_num
  by_cases hh : z ≤ 1 / 2
  · obtain ⟨_, _, m2, _, m4⟩ := rcM3_family_le_near_zero hz0.le hh y
    have hym3 : |y * rcN2_y z y| ≤ 60 * z ^ 18 * (1 + y ^ 6) := by
      set w := z ^ 6
      have hw0 : 0 ≤ w := pow_nonneg hz0.le 6
      have hw_le : w ≤ 1 / 64 := (pow_le_pow_left₀ hz0.le hh 6).trans_eq (by norm_num)
      have hw1 : 63 / 64 ≤ 1 - w := by linarith
      have hw1_pos : 0 < 1 - w := by linarith
      have hs_pos : 0 < √(1 - w) := Real.sqrt_pos.mpr hw1_pos
      obtain ⟨_, _, ha2⟩ := inv_sqrt_taylor_bounds hw0 hw_le
      have hs5_inv_le : (√(1 - w) ^ 5)⁻¹ ≤ 2 := by rw [abs_le] at ha2; linarith
      set u := w * y ^ 2 / (2 * (1 - w))
      have hu0 : 0 ≤ u := by positivity
      have hu_le : u ≤ w * y ^ 2 := by
        dsimp only [u]; rw [div_le_iff₀ (by positivity)]
        nlinarith only [hw1, mul_nonneg hw0 (sq_nonneg y)]
      set E := Real.exp (-u)
      have hE0 : 0 < E := Real.exp_pos (-u)
      have hE1 : E ≤ 1 := Real.exp_le_one_iff.mpr (neg_nonpos.mpr hu0)
      obtain ⟨⟨hb0_0, hb0_1⟩, _, _⟩ := exp_neg_taylor_bounds hu0
      obtain ⟨_, hy2, _, hy4, _⟩ := poly_abs_helper y
      set a2 := (√(1 - w) ^ 5)⁻¹ - 1
      set b0 := E - 1
      have hb0_abs : |b0| ≤ w * y ^ 2 := by
        rw [show |b0| = 1 - E by dsimp only [b0]; rw [abs_sub_comm, abs_of_nonneg hb0_0]]
        exact hb0_1.trans hu_le
      have hid : y * rcN2_y z y
          = 3 * w ^ 2 * y ^ 2 * (a2 * E + b0)
            - w ^ 3 * (y ^ 4 / ((1 - w) * √(1 - w) ^ 5)) * E := by
        change y * ((w ^ 2 * y / √(1 - w) ^ 5) * (3 - w * y ^ 2 / (1 - w)) * E
            - 3 * w ^ 2 * y) = _
        dsimp only [a2, b0]
        simp only [inv_eq_one_div]
        field_simp [hs_pos.ne', hw1_pos.ne']
        ring
      have hw3_eq : w ^ 3 = z ^ 18 := by dsimp only [w]; ring
      rw [hid, ← hw3_eq]
      have t1 : |3 * w ^ 2 * y ^ 2 * (a2 * E + b0)| ≤ 36 * w ^ 3 * (1 + y ^ 6) := by
        rw [abs_mul, abs_mul, abs_of_nonneg (a := 3 * w ^ 2) (by positivity),
          abs_of_nonneg (sq_nonneg y)]
        have hsum : |a2 * E + b0| ≤ 10 * w + w * y ^ 2 := by
          have hab := abs_add_le (a2 * E) b0
          have ha2E : |a2 * E| ≤ 10 * w := by
            rw [abs_mul, abs_of_pos hE0]
            have hm := mul_le_mul ha2 hE1 hE0.le (by positivity)
            linarith only [hm]
          linarith only [hab, ha2E, hb0_abs]
        have hm := mul_le_mul_of_nonneg_left hsum
          (mul_nonneg (by positivity : 0 ≤ 3 * w ^ 2) (sq_nonneg y))
        have hrew : 3 * w ^ 2 * y ^ 2 * (10 * w + w * y ^ 2)
            = 30 * (w ^ 3 * y ^ 2) + 3 * (w ^ 3 * y ^ 4) := by ring
        rw [hrew] at hm
        have m_y2 := mul_le_mul_of_nonneg_left hy2 (pow_nonneg hw0 3)
        have m_y4 := mul_le_mul_of_nonneg_left hy4 (pow_nonneg hw0 3)
        linarith only [hm, m_y2, m_y4]
      have t2 : |w ^ 3 * (y ^ 4 / ((1 - w) * √(1 - w) ^ 5)) * E|
          ≤ 8 * w ^ 3 * (1 + y ^ 6) := by
        rw [abs_mul, abs_mul, abs_div, abs_of_nonneg (pow_nonneg hw0 3),
          abs_of_nonneg (a := y ^ 4) (by positivity),
          abs_of_pos (a := (1 - w) * √(1 - w) ^ 5) (by positivity), abs_of_pos hE0]
        have h1w_inv : (1 - w)⁻¹ ≤ 2 := by
          rw [inv_le_comm₀ hw1_pos zero_lt_two]; linarith only [hw1]
        have hinv : ((1 - w) * √(1 - w) ^ 5)⁻¹ ≤ 4 := by
          rw [mul_inv]
          exact (mul_le_mul h1w_inv hs5_inv_le (by positivity) zero_le_two).trans_eq (by norm_num)
        have hq : y ^ 4 / ((1 - w) * √(1 - w) ^ 5) ≤ 8 * (1 + y ^ 6) := by
          rw [div_eq_mul_inv]
          exact (mul_le_mul hy4 hinv (by positivity) (by positivity)).trans_eq (by ring)
        have hm := mul_le_mul_of_nonneg_left hq (pow_nonneg hw0 3)
        have hm2 := mul_le_mul hm hE1 hE0.le (by positivity)
        exact hm2.trans_eq (by ring)
      have hab := abs_sub_le_add (3 * w ^ 2 * y ^ 2 * (a2 * E + b0))
        (w ^ 3 * (y ^ 4 / ((1 - w) * √(1 - w) ^ 5)) * E)
      have hw3_y : 0 ≤ w ^ 3 * (1 + y ^ 6) := by positivity
      linarith only [hab, t1, t2, hw3_y]
    have hsum : |rcM3_yyyy z y - y * rcN2_y z y + ((l : ℝ) / 3) * rcN2 z y|
        ≤ 450 * z ^ 18 * (1 + y ^ 6) := by
      have ha := abs_add_le (rcM3_yyyy z y - y * rcN2_y z y) (((l : ℝ) / 3) * rcN2 z y)
      have hb := abs_sub_le_add (rcM3_yyyy z y) (y * rcN2_y z y)
      rw [abs_mul, abs_of_nonneg (a := (l : ℝ) / 3) (by positivity)] at ha
      have hm_l : ((l : ℝ) / 3) * |rcN2 z y| ≤ 3 * (60 * z ^ 18 * (1 + y ^ 6)) :=
        mul_le_mul hl3 m2 (abs_nonneg _) zero_le_three
      have hz18_y : 0 ≤ z ^ 18 * (1 + y ^ 6) := by positivity
      linarith only [ha, hb, m4, hym3, hm_l, hz18_y]
    rw [abs_mul]
    have hm := mul_le_mul hw_all hsum (abs_nonneg _) (by positivity)
    have hcancel : (6 / z ^ 15) * (450 * z ^ 18 * (1 + y ^ 6))
        = 2700 * z ^ 3 * (1 + y ^ 6) := by field_simp [hz0.ne']; ring
    rw [hcancel] at hm
    have hz3 : z ^ 3 ≤ 1 := pow_le_one₀ hz0.le hz.2.le
    have hy6_pos : 0 ≤ 1 + y ^ 6 := by positivity
    have h1 : 2700 * z ^ 3 * (1 + y ^ 6) ≤ 2700 * (1 + y ^ 6) := by nlinarith only [hz3, hy6_pos]
    have h2 : 0 ≤ (√(1 - z))⁻¹ * (1 + y ^ 6) := by positivity
    linarith only [hm, h1, h2, hy6_pos]
  · obtain ⟨_, hw_1z⟩ := hw_hi (lt_of_not_ge hh).le
    obtain ⟨_, _, _, n2, n3y, _, n4⟩ := rcM3_family_le_near_one hz0.le hz.2 y
    have h1z_pos : 0 < 1 - z := sub_pos.mpr hz.2
    have hsz : 0 < √(1 - z) := Real.sqrt_pos.mpr h1z_pos
    have hsz_le1 : √(1 - z) ≤ 1 := by
      calc √(1 - z) ≤ √1 := Real.sqrt_le_sqrt (by linarith)
        _ = 1 := Real.sqrt_one
    have h3_le5 : (√(1 - z) ^ 3)⁻¹ ≤ (√(1 - z) ^ 5)⁻¹ :=
      inv_anti₀ (pow_pos hsz 5) (pow_le_pow_of_le_one hsz.le hsz_le1 (by decide))
    have hsum : |rcM3_yyyy z y - y * rcN2_y z y + ((l : ℝ) / 3) * rcN2 z y|
        ≤ 66 * (√(1 - z) ^ 5)⁻¹ * (1 + y ^ 6) := by
      have ha := abs_add_le (rcM3_yyyy z y - y * rcN2_y z y) (((l : ℝ) / 3) * rcN2 z y)
      have hb := abs_sub_le_add (rcM3_yyyy z y) (y * rcN2_y z y)
      rw [abs_mul, abs_of_nonneg (a := (l : ℝ) / 3) (by positivity)] at ha
      have hn4' : |rcM3_yyyy z y| ≤ 26 * (√(1 - z) ^ 5)⁻¹ * (1 + y ^ 6) := by
        have hnn : 0 ≤ (√(1 - z) ^ 5)⁻¹ * y ^ 6 := by positivity
        linarith only [n4, hnn]
      have hi_y := mul_le_mul_of_nonneg_right h3_le5 (show (0 : ℝ) ≤ 1 + y ^ 6 by positivity)
      have hm_l : ((l : ℝ) / 3) * |rcN2 z y| ≤ 3 * (8 * (√(1 - z) ^ 3)⁻¹ * (1 + y ^ 6)) :=
        mul_le_mul hl3 n2 (abs_nonneg _) zero_le_three
      linarith only [ha, hb, hn4', n3y, hi_y, hm_l]
    have h1z2_cancel : (1 - z) ^ 2 * (√(1 - z) ^ 5)⁻¹ = (√(1 - z))⁻¹ := by
      have hs2 : √(1 - z) ^ 2 = 1 - z := Real.sq_sqrt h1z_pos.le
      have hs4 : √(1 - z) ^ 4 = (1 - z) ^ 2 := by
        calc √(1 - z) ^ 4 = (√(1 - z) ^ 2) ^ 2 := by ring
          _ = (1 - z) ^ 2 := by rw [hs2]
      rw [← hs4]; field_simp [hsz.ne']
    rw [abs_mul]
    have hm := mul_le_mul hw_1z hsum (abs_nonneg _) (by positivity)
    have hsimp : (2000000 * (1 - z) ^ 2) * (66 * (√(1 - z) ^ 5)⁻¹ * (1 + y ^ 6))
        = 132000000 * (√(1 - z))⁻¹ * (1 + y ^ 6) := by
      calc (2000000 * (1 - z) ^ 2) * (66 * (√(1 - z) ^ 5)⁻¹ * (1 + y ^ 6))
          = 132000000 * ((1 - z) ^ 2 * (√(1 - z) ^ 5)⁻¹) * (1 + y ^ 6) := by ring
        _ = 132000000 * (√(1 - z))⁻¹ * (1 + y ^ 6) := by rw [h1z2_cancel]
    rw [hsimp] at hm
    have hnn1 : 0 ≤ (√(1 - z))⁻¹ * (1 + y ^ 6) := by positivity
    have hnn2 : 0 ≤ 1 + y ^ 6 := by positivity
    linarith only [hm, hnn1, hnn2]

private lemma step2_single_kl {d k l : ℕ} {F Wkl : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hk : k = 2 ∨ k = 4) (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8)
    (hWkl_chaos : IsChaosOf l Wkl) :
    ∫ z in (0 : ℝ)..1,
        (6 / ((k : ℝ) + 6)) * (1 / z ^ (k + 1) - z ^ 5)
          * ∫ x, rcN2 z (eval x F) * eval x Wkl ∂(stdGaussian d)
      = (1 / 9 : ℝ) * ∫ x,
          (∫ z in (0 : ℝ)..1, 6 * z ^ 5 * rcW k l z * rcM3_yyyy z (eval x F))
            * eval x (gam F F - C 3) * eval x Wkl ∂(stdGaussian d) := by
  set U := gam F F - C 3
  let gL : ℝ → (Fin d → ℝ) → ℝ := fun z x ↦
    (6 / ((k : ℝ) + 6)) * (1 / z ^ (k + 1) - z ^ 5) * (rcN2 z (eval x F) * eval x Wkl)
  let gR : ℝ → (Fin d → ℝ) → ℝ := fun z x ↦
    2 * z ^ 5 * rcW k l z
      * ((rcM3_yyyy z (eval x F) - eval x F * rcN2_y z (eval x F)
          + ((l : ℝ) / 3) * rcN2 z (eval x F)) * eval x Wkl)
  have hmaj_x : ∀ Q : MvPolynomial (Fin d) ℝ,
      Integrable (fun x ↦ (1 + eval x F ^ 6) * (1 + eval x Q * eval x Q)) (stdGaussian d) :=
    fun Q ↦ (integrable_eval ((1 + F ^ 6) * (1 + Q * Q))).congr
      (Eventually.of_forall fun x ↦ by simp)
  have hgL_prod : Integrable (Function.uncurry gL)
      ((volume.restrict (Ioc 0 1)).prod (stdGaussian d)) := by
    refine prod_integrable_of_split
      (by unfold gL rcN2 Function.uncurry; fun_prop)
      (integrableOn_z_majorant.const_mul 3000) (hmaj_x Wkl) fun z hz x ↦ ?_
    have hq : |eval x Wkl| ≤ 1 + eval x Wkl * eval x Wkl := by
      nlinarith [sq_nonneg (|eval x Wkl| - 1), sq_abs (eval x Wkl)]
    dsimp only [gL]
    rw [← mul_assoc, abs_mul]
    exact (mul_le_mul (step2_gL_bound hk hz (eval x F)) hq (abs_nonneg _)
      (by positivity)).trans_eq (by ring)
  have hgR_prod : Integrable (Function.uncurry gR)
      ((volume.restrict (Ioc 0 1)).prod (stdGaussian d)) := by
    refine prod_integrable_of_split
      (by unfold gR rcW rcM3_yyyy rcN2_y rcN2 Function.uncurry; fun_prop)
      (integrableOn_z_majorant.const_mul 150000000) (hmaj_x Wkl) fun z hz x ↦ ?_
    have hq : |eval x Wkl| ≤ 1 + eval x Wkl * eval x Wkl := by
      nlinarith [sq_nonneg (|eval x Wkl| - 1), sq_abs (eval x Wkl)]
    dsimp only [gR]
    rw [← mul_assoc (2 * z ^ 5 * rcW k l z), abs_mul]
    exact (mul_le_mul (step2_gR_bound hk hl hz (eval x F)) hq (abs_nonneg _)
      (by positivity)).trans_eq (by ring)
  have hpt_zero2 : ∀ x, ∫ z in (0 : ℝ)..1, (gL z x + gR z x) = 0 := fun x ↦ by
    set y := eval x F
    let S2 : ℝ → ℝ := fun z ↦ rcA2 k l z * rcN2 z y * eval x Wkl
    have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt_of_tendsto zero_lt_one
      (f := S2) (f' := fun z ↦ gL z x + gR z x) (fa := 0) (fb := 0)
      (fun z hz ↦ by
        have hd := (hasDerivAt_S2 hk hl hz.1 hz.2 y).mul_const (eval x Wkl)
        exact hd.congr_deriv (by dsimp only [gL, gR, y]; ring))
      (by
        rw [intervalIntegrable_iff_integrableOn_Ioc_of_le zero_le_one]
        have hmaj_z : Integrable (fun z : ℝ ↦
            ((3000 + 150000000) * (1 + y ^ 6) * |eval x Wkl|) * (1 + (√(1 - z))⁻¹))
            (volume.restrict (Ioo 0 1)) := by
          have h := integrableOn_z_majorant.const_mul
            ((3000 + 150000000) * (1 + y ^ 6) * |eval x Wkl|)
          rwa [← Measure.restrict_congr_set Ioo_ae_eq_Ioc] at h
        unfold IntegrableOn
        rw [← Measure.restrict_congr_set Ioo_ae_eq_Ioc]
        refine hmaj_z.mono'
          (Measurable.aestronglyMeasurable
            (by unfold gL gR rcW rcM3_yyyy rcN2_y rcN2; fun_prop)) ?_
        filter_upwards [ae_restrict_mem measurableSet_Ioo] with z hz
        rw [Real.norm_eq_abs]
        have hab := abs_add_le (gL z x) (gR z x)
        have hL_le : |gL z x| ≤ 3000 * (1 + (√(1 - z))⁻¹) * (1 + y ^ 6) * |eval x Wkl| := by
          dsimp only [gL, y]; rw [← mul_assoc, abs_mul]
          exact mul_le_mul_of_nonneg_right (step2_gL_bound hk hz y) (abs_nonneg _)
        have hR_le : |gR z x|
            ≤ 150000000 * (1 + (√(1 - z))⁻¹) * (1 + y ^ 6) * |eval x Wkl| := by
          dsimp only [gR, y]; rw [← mul_assoc (2 * z ^ 5 * rcW k l z), abs_mul]
          exact mul_le_mul_of_nonneg_right (step2_gR_bound hk hl hz y) (abs_nonneg _)
        linarith only [hab, hL_le, hR_le])
      (by
        refine Metric.tendsto_nhds.mpr fun ε hε ↦ ?_
        have hc : Tendsto (fun z : ℝ ↦ 120 * z ^ 4 * (1 + y ^ 6) * |eval x Wkl|)
            (𝓝[>] 0) (𝓝 0) := by
          have hcont : Continuous (fun z : ℝ ↦ 120 * z ^ 4 * (1 + y ^ 6) * |eval x Wkl|) :=
            by fun_prop
          have ht := (hcont.tendsto 0).mono_left (nhdsWithin_le_nhds (s := Ioi 0))
          simp only [zero_pow (by decide : 4 ≠ 0), mul_zero, zero_mul] at ht
          exact ht
        filter_upwards [Ioo_mem_nhdsGT (by norm_num : (0 : ℝ) < 1 / 2),
          (tendsto_order.mp hc).2 ε hε] with z hz hlt
        have hz0 : 0 < z := hz.1
        obtain ⟨ha2, _, _⟩ := rcA2_bounds hk hl hz0 (hz.2.trans (by norm_num))
        obtain ⟨_, _, hm2, _, _⟩ := rcM3_family_le_near_zero hz0.le hz.2.le y
        rw [Real.dist_eq, sub_zero]
        dsimp only [S2]; rw [abs_mul, abs_mul]
        have hm := mul_le_mul ha2 hm2 (abs_nonneg _) (by positivity)
        have hsimp : (2 / z ^ 14) * (60 * z ^ 18 * (1 + y ^ 6))
            = 120 * z ^ 4 * (1 + y ^ 6) := by field_simp [hz0.ne']; ring
        rw [hsimp] at hm
        exact (mul_le_mul_of_nonneg_right hm (abs_nonneg _)).trans_lt hlt)
      (by
        refine Metric.tendsto_nhds.mpr fun ε hε ↦ ?_
        have hc : Tendsto (fun z : ℝ ↦ 2400000 * √(1 - z) * (1 + y ^ 6) * |eval x Wkl|)
            (𝓝[<] 1) (𝓝 0) := by
          have hcont : Continuous
              (fun z : ℝ ↦ 2400000 * √(1 - z) * (1 + y ^ 6) * |eval x Wkl|) := by fun_prop
          have ht := (hcont.tendsto 1).mono_left (nhdsWithin_le_nhds (s := Iio 1))
          simp only [sub_self, Real.sqrt_zero, mul_zero, zero_mul] at ht
          exact ht
        filter_upwards [Ioo_mem_nhdsLT (by norm_num : (1 / 2 : ℝ) < 1),
          (tendsto_order.mp hc).2 ε hε] with z hz hlt
        have hz0 : 0 < z := by linarith [hz.1]
        obtain ⟨_, _, hb_hi⟩ := rcA2_bounds hk hl hz0 hz.2
        obtain ⟨ha2_1z, _⟩ := hb_hi hz.1.le
        obtain ⟨_, _, _, hn2, _, _, _⟩ := rcM3_family_le_near_one hz0.le hz.2 y
        rw [Real.dist_eq, sub_zero]
        dsimp only [S2]; rw [abs_mul, abs_mul]
        have h1z_pos : 0 < 1 - z := sub_pos.mpr hz.2
        have hm := mul_le_mul ha2_1z hn2 (abs_nonneg _) (by positivity)
        have hsz : 0 < √(1 - z) := Real.sqrt_pos.mpr h1z_pos
        have hcancel : (300000 * (1 - z) ^ 2) * (8 * (√(1 - z) ^ 3)⁻¹ * (1 + y ^ 6))
            = 2400000 * √(1 - z) * (1 + y ^ 6) := by
          have hs2 : √(1 - z) ^ 2 = 1 - z := Real.sq_sqrt h1z_pos.le
          have hs4 : √(1 - z) ^ 4 = (1 - z) ^ 2 := by
            calc √(1 - z) ^ 4 = (√(1 - z) ^ 2) ^ 2 := by ring
              _ = (1 - z) ^ 2 := by rw [hs2]
          rw [← hs4]; field_simp [hsz.ne']; ring
        rw [hcancel] at hm
        exact (mul_le_mul_of_nonneg_right hm (abs_nonneg _)).trans_lt hlt)
    rw [hftc, sub_zero]
  have hswapLR : ∫ z in (0 : ℝ)..1, ∫ x, (gL z x + gR z x) ∂(stdGaussian d)
      = ∫ x, (∫ z in (0 : ℝ)..1, (gL z x + gR z x)) ∂(stdGaussian d) := by
    apply intervalIntegral_integral_swap
    rw [uIoc_of_le zero_le_one]
    exact hgL_prod.add hgR_prod
  simp_rw [hpt_zero2, integral_zero] at hswapLR
  have hiL_z : IntervalIntegrable (fun z ↦ ∫ x, gL z x ∂(stdGaussian d)) volume 0 1 := by
    rw [intervalIntegrable_iff_integrableOn_Ioc_of_le zero_le_one]
    exact hgL_prod.integral_prod_left
  have hiR_z : IntervalIntegrable (fun z ↦ ∫ x, gR z x ∂(stdGaussian d)) volume 0 1 := by
    rw [intervalIntegrable_iff_integrableOn_Ioc_of_le zero_le_one]
    exact hgR_prod.integral_prod_left
  have hsplit_LR : ∫ z in (0 : ℝ)..1, ∫ x, (gL z x + gR z x) ∂(stdGaussian d)
      = (∫ z in (0 : ℝ)..1, ∫ x, gL z x ∂(stdGaussian d))
        + (∫ z in (0 : ℝ)..1, ∫ x, gR z x ∂(stdGaussian d)) := by
    rw [← intervalIntegral.integral_add hiL_z hiR_z,
      intervalIntegral.integral_of_le zero_le_one, intervalIntegral.integral_of_le zero_le_one,
      integral_Ioc_eq_integral_Ioo, integral_Ioc_eq_integral_Ioo]
    refine setIntegral_congr_fun measurableSet_Ioo fun z hz ↦ ?_
    have hd := fun y ↦ hasDerivAt_rcM3_y hz.1.le hz.2 y
    have c2 : Continuous (rcN2 z) :=
      continuous_iff_continuousAt.mpr fun y ↦ (hd y).2.2.1.continuousAt
    have c3 : Continuous (rcN2_y z) :=
      continuous_iff_continuousAt.mpr fun y ↦ (hd y).2.2.2.continuousAt
    have c4 : Continuous (rcM3_yyyy z) := by
      unfold rcM3_yyyy
      have hpz : 0 < 1 - z ^ 6 := one_sub_z6_pos hz.1.le hz.2
      fun_prop (disch := positivity)
    have hsz : 0 < √(1 - z) := Real.sqrt_pos.mpr (sub_pos.mpr hz.2)
    have i1 : Integrable (gL z) (stdGaussian d) :=
      (integrable_comp_mul_eval_poly6 F Wkl c2 (by positivity) fun y ↦
        (rcM3_family_le_near_one hz.1.le hz.2 y).2.2.2.1).const_mul _
    have hc : Continuous (fun y ↦ rcM3_yyyy z y - y * rcN2_y z y + ((l : ℝ) / 3) * rcN2 z y) :=
      by fun_prop
    have hsz_le1 : √(1 - z) ≤ 1 := by
      calc √(1 - z) ≤ √1 := Real.sqrt_le_sqrt (by linarith [hz.1])
        _ = 1 := Real.sqrt_one
    have h3_le5 : (√(1 - z) ^ 3)⁻¹ ≤ (√(1 - z) ^ 5)⁻¹ :=
      inv_anti₀ (pow_pos hsz 5) (pow_le_pow_of_le_one hsz.le hsz_le1 (by decide))
    have hl3 : (l : ℝ) / 3 ≤ 3 := by
      rcases hl with rfl | rfl | rfl | rfl | rfl <;> norm_num
    have i2 : Integrable (gR z) (stdGaussian d) := by
      refine (integrable_comp_mul_eval_poly6 F Wkl hc (M := 66 * (√(1 - z) ^ 5)⁻¹)
        (by positivity) fun y ↦ ?_).const_mul (2 * z ^ 5 * rcW k l z)
      obtain ⟨_, _, _, n2, n3y, _, n4⟩ := rcM3_family_le_near_one hz.1.le hz.2 y
      have ha := abs_add_le (rcM3_yyyy z y - y * rcN2_y z y) (((l : ℝ) / 3) * rcN2 z y)
      have hb := abs_sub_le_add (rcM3_yyyy z y) (y * rcN2_y z y)
      rw [abs_mul, abs_of_nonneg (a := (l : ℝ) / 3) (by positivity)] at ha
      have hn4' : |rcM3_yyyy z y| ≤ 26 * (√(1 - z) ^ 5)⁻¹ * (1 + y ^ 6) := by
        have hnn : 0 ≤ (√(1 - z) ^ 5)⁻¹ * y ^ 6 := by positivity
        linarith only [n4, hnn]
      have hi_y := mul_le_mul_of_nonneg_right h3_le5 (show (0 : ℝ) ≤ 1 + y ^ 6 by positivity)
      have hm_l : ((l : ℝ) / 3) * |rcN2 z y| ≤ 3 * (8 * (√(1 - z) ^ 3)⁻¹ * (1 + y ^ 6)) :=
        mul_le_mul hl3 n2 (abs_nonneg _) zero_le_three
      linarith only [ha, hb, hn4', n3y, hi_y, hm_l]
    exact integral_add i1 i2
  rw [hsplit_LR] at hswapLR
  have hL_eq : ∫ z in (0 : ℝ)..1, ∫ x, gL z x ∂(stdGaussian d)
      = ∫ z in (0 : ℝ)..1,
          (6 / ((k : ℝ) + 6)) * (1 / z ^ (k + 1) - z ^ 5)
            * ∫ x, rcN2 z (eval x F) * eval x Wkl ∂(stdGaussian d) := by
    refine intervalIntegral.integral_congr fun z _ ↦ ?_
    dsimp only [gL]; exact integral_const_mul _ _
  let gFin : ℝ → (Fin d → ℝ) → ℝ := fun z x ↦
    6 * z ^ 5 * rcW k l z * rcM3_yyyy z (eval x F) * eval x U * eval x Wkl
  have hgFin_bound : ∀ z ∈ Ioo (0 : ℝ) 1, ∀ y : ℝ,
      |6 * z ^ 5 * rcW k l z * rcM3_yyyy z y|
        ≤ 200000000 * (1 + (√(1 - z))⁻¹) * (1 + y ^ 6) := by
    intro z hz y
    have hz0 : 0 < z := hz.1
    obtain ⟨_, hw_all, hw_hi⟩ := rcA2_bounds hk hl hz0 hz.2
    have h6w : |6 * z ^ 5 * rcW k l z| = 3 * |2 * z ^ 5 * rcW k l z| := by
      rw [show 6 * z ^ 5 * rcW k l z = 3 * (2 * z ^ 5 * rcW k l z) by ring,
        abs_mul, abs_of_pos zero_lt_three]
    by_cases hh : z ≤ 1 / 2
    · obtain ⟨_, _, _, _, m4⟩ := rcM3_family_le_near_zero hz0.le hh y
      rw [abs_mul, h6w]
      have h3w : 3 * |2 * z ^ 5 * rcW k l z| ≤ 18 / z ^ 15 :=
        (mul_le_mul_of_nonneg_left hw_all zero_le_three).trans_eq (by ring)
      have hm := mul_le_mul h3w m4 (abs_nonneg _) (by positivity)
      have hcancel : (18 / z ^ 15) * (200 * z ^ 18 * (1 + y ^ 6))
          = 3600 * z ^ 3 * (1 + y ^ 6) := by field_simp [hz0.ne']; ring
      rw [hcancel] at hm
      have hz3 : z ^ 3 ≤ 1 := pow_le_one₀ hz0.le hz.2.le
      have hy6_pos : 0 ≤ 1 + y ^ 6 := by positivity
      have h1 : 3600 * z ^ 3 * (1 + y ^ 6) ≤ 3600 * (1 + y ^ 6) := by nlinarith only [hz3, hy6_pos]
      have h2 : 0 ≤ (√(1 - z))⁻¹ * (1 + y ^ 6) := by positivity
      linarith only [hm, h1, h2, hy6_pos]
    · obtain ⟨_, hw_1z⟩ := hw_hi (lt_of_not_ge hh).le
      obtain ⟨_, _, _, _, _, _, n4⟩ := rcM3_family_le_near_one hz0.le hz.2 y
      have h1z_pos : 0 < 1 - z := sub_pos.mpr hz.2
      have hsz : 0 < √(1 - z) := Real.sqrt_pos.mpr h1z_pos
      have h1z2_cancel : (1 - z) ^ 2 * (√(1 - z) ^ 5)⁻¹ = (√(1 - z))⁻¹ := by
        have hs2 : √(1 - z) ^ 2 = 1 - z := Real.sq_sqrt h1z_pos.le
        have hs4 : √(1 - z) ^ 4 = (1 - z) ^ 2 := by
          calc √(1 - z) ^ 4 = (√(1 - z) ^ 2) ^ 2 := by ring
            _ = (1 - z) ^ 2 := by rw [hs2]
        rw [← hs4]; field_simp [hsz.ne']
      rw [abs_mul, h6w]
      have hm := mul_le_mul
        (by linarith : 3 * |2 * z ^ 5 * rcW k l z| ≤ 6000000 * (1 - z) ^ 2) n4
        (abs_nonneg _) (by positivity)
      have hsimp : (6000000 * (1 - z) ^ 2) * (26 * (√(1 - z) ^ 5)⁻¹)
          = 156000000 * (√(1 - z))⁻¹ := by
        calc (6000000 * (1 - z) ^ 2) * (26 * (√(1 - z) ^ 5)⁻¹)
            = 156000000 * ((1 - z) ^ 2 * (√(1 - z) ^ 5)⁻¹) := by ring
          _ = 156000000 * (√(1 - z))⁻¹ := by rw [h1z2_cancel]
      rw [hsimp] at hm
      have hnn1 : 0 ≤ (√(1 - z))⁻¹ * y ^ 6 := by positivity
      have hnn2 : 0 ≤ (√(1 - z))⁻¹ := by positivity
      have hnn3 : 0 ≤ 1 + y ^ 6 := by positivity
      linarith only [hm, hnn1, hnn2, hnn3]
  have hgFin_prod : Integrable (Function.uncurry gFin)
      ((volume.restrict (Ioc 0 1)).prod (stdGaussian d)) := by
    refine prod_integrable_of_split
      (by unfold gFin rcW rcM3_yyyy Function.uncurry; fun_prop)
      (integrableOn_z_majorant.const_mul 200000000) (hmaj_x (U * Wkl)) fun z hz x ↦ ?_
    have hq : |eval x (U * Wkl)| ≤ 1 + eval x (U * Wkl) * eval x (U * Wkl) := by
      nlinarith [sq_nonneg (|eval x (U * Wkl)| - 1), sq_abs (eval x (U * Wkl))]
    have heq_pt : gFin z x = (6 * z ^ 5 * rcW k l z * rcM3_yyyy z (eval x F))
        * eval x (U * Wkl) := by dsimp only [gFin]; simp only [map_mul]; ring
    rw [heq_pt, abs_mul]
    exact (mul_le_mul (hgFin_bound z hz (eval x F)) hq (abs_nonneg _) (by positivity)).trans_eq
      (by ring)
  have hR_eq : ∫ z in (0 : ℝ)..1, ∫ x, gR z x ∂(stdGaussian d)
      = -((1 / 9 : ℝ) * ∫ z in (0 : ℝ)..1, ∫ x, gFin z x ∂(stdGaussian d)) := by
    rw [← intervalIntegral.integral_const_mul, ← intervalIntegral.integral_neg,
      intervalIntegral.integral_of_le zero_le_one, intervalIntegral.integral_of_le zero_le_one,
      integral_Ioc_eq_integral_Ioo, integral_Ioc_eq_integral_Ioo]
    refine setIntegral_congr_fun measurableSet_Ioo fun z hz ↦ ?_
    dsimp only [gR]; rw [integral_const_mul]
    have hd := fun y ↦ hasDerivAt_rcM3_y hz.1.le hz.2 y
    have hc4 : Continuous (rcM3_yyyy z) := by
      unfold rcM3_yyyy
      have hpz : 0 < 1 - z ^ 6 := one_sub_z6_pos hz.1.le hz.2
      fun_prop (disch := positivity)
    have hsz : 0 < √(1 - z) := Real.sqrt_pos.mpr (sub_pos.mpr hz.2)
    have hsz_le1 : √(1 - z) ≤ 1 := by
      calc √(1 - z) ≤ √1 := Real.sqrt_le_sqrt (by linarith [hz.1])
        _ = 1 := Real.sqrt_one
    have h3_le5 : (√(1 - z) ^ 3)⁻¹ ≤ (√(1 - z) ^ 5)⁻¹ :=
      inv_anti₀ (pow_pos hsz 5) (pow_le_pow_of_le_one hsz.le hsz_le1 (by decide))
    have hres := hF.stein_ouL_resolvent_poly6 hWkl_chaos
      (fun y ↦ (hd y).2.2.1) (fun y ↦ (hd y).2.2.2) hc4
      (M := 26 * (√(1 - z) ^ 5)⁻¹) (by positivity)
      (fun y ↦ by
        have hn2 := (rcM3_family_le_near_one hz.1.le hz.2 y).2.2.2.1
        have hi_y := mul_le_mul_of_nonneg_right h3_le5 (show (0 : ℝ) ≤ 1 + y ^ 6 by positivity)
        have hnn : 0 ≤ (√(1 - z) ^ 5)⁻¹ * (1 + y ^ 6) := by positivity
        linarith only [hn2, hi_y, hnn])
      (fun y ↦ by
        have hn3 := (rcM3_family_le_near_one hz.1.le hz.2 y).2.2.2.2.2.1
        have hnn : 0 ≤ (√(1 - z) ^ 5)⁻¹ * (1 + y ^ 6) := by positivity
        linarith only [hn3, hnn])
      (fun y ↦ by
        have hn4 := (rcM3_family_le_near_one hz.1.le hz.2 y).2.2.2.2.2.2
        have hnn : 0 ≤ (√(1 - z) ^ 5)⁻¹ * y ^ 6 := by positivity
        linarith only [hn4, hnn])
    have hfin_int : ∫ x, gFin z x ∂(stdGaussian d)
        = 6 * z ^ 5 * rcW k l z
            * ∫ x, rcM3_yyyy z (eval x F) * eval x (U * Wkl) ∂(stdGaussian d) := by
      rw [← integral_const_mul]
      refine integral_congr_ae (Eventually.of_forall fun x ↦ ?_)
      dsimp only [gFin, U]; simp only [map_mul]; ring
    rw [hres, hfin_int]; ring
  have hswapFin : ∫ z in (0 : ℝ)..1, ∫ x, gFin z x ∂(stdGaussian d)
      = ∫ x, (∫ z in (0 : ℝ)..1, 6 * z ^ 5 * rcW k l z * rcM3_yyyy z (eval x F))
          * eval x U * eval x Wkl ∂(stdGaussian d) := by
    have hs := intervalIntegral_integral_swap (a := 0) (b := 1) (f := gFin)
      (by rwa [uIoc_of_le zero_le_one])
    rw [hs]
    refine integral_congr_ae (Eventually.of_forall fun x ↦ ?_)
    dsimp only [gFin]; simp only [intervalIntegral.integral_mul_const]
  rw [hL_eq, hR_eq, hswapFin] at hswapLR
  linarith only [hswapLR]

/-- Step 1 + Step 2 combined identity for unit-variance `Chaos3 F`. -/
private lemma step12_expansion {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1) :
    ∫ z in (0 : ℝ)..1,
        6 * z ^ 5 * ∫ x, rcM3 z (eval x F) * eval x (gam F F - C 3) ∂(stdGaussian d)
      = (1 / 9 : ℝ) * ∑ k ∈ ({2, 4} : Finset ℕ),
          ∑ l ∈ ({0, 2, 4, 6, 8} : Finset ℕ),
            ∫ x, (∫ z in (0 : ℝ)..1,
                6 * z ^ 5 * rcW k l z * rcM3_yyyy z (eval x F))
              * eval x (gam F F - C 3) * eval x (rcWkl (gaussE d) F k l) ∂(stdGaussian d) := by
  have hE := gaussE_isGaussianExpectation d
  set U := gam F F - C 3
  let Uk : ℕ → MvPolynomial (Fin d) ℝ := fun k ↦ if k = 2 then rcU2 F else rcU4 (gaussE d) F
  have hUk_chaos : ∀ k, k = 2 ∨ k = 4 → IsChaosOf k (Uk k) := by
    rintro k (rfl | rfl)
    · dsimp only [Uk]; simp only [↓reduceIte]; exact hF.isChaosOf_rcU2 hE hF2
    · dsimp only [Uk]; simp only [show (4 : ℕ) ≠ 2 by decide, ↓reduceIte]
      exact hF.isChaosOf_rcU4 hE hF2
  have hmaj_x : ∀ Q : MvPolynomial (Fin d) ℝ,
      Integrable (fun x ↦ (1 + eval x F ^ 6) * (1 + eval x Q * eval x Q)) (stdGaussian d) :=
    fun Q ↦ (integrable_eval ((1 + F ^ 6) * (1 + Q * Q))).congr
      (Eventually.of_forall fun x ↦ by simp)
  have hU_split : U = Uk 2 + Uk 4 := by
    dsimp only [U, Uk]; simp only [↓reduceIte, show (4 : ℕ) ≠ 2 by decide]
    exact hF.gam_sub_three_eq hF2
  have hUUk : ∀ k, k = 2 ∨ k = 4 →
      U * Uk k = ∑ l ∈ ({0, 2, 4, 6, 8} : Finset ℕ), rcWkl (gaussE d) F k l := by
    rintro k (rfl | rfl)
    · dsimp only [U, Uk]; simp only [↓reduceIte]
      have hd := hF.gam_sub_three_mul_rcU2_eq (E := gaussE d) hF2
      have hsum : (∑ l ∈ ({0, 2, 4, 6, 8} : Finset ℕ), rcWkl (gaussE d) F 2 l)
          = rcWkl (gaussE d) F 2 0 + rcWkl (gaussE d) F 2 2 + rcWkl (gaussE d) F 2 4
              + rcWkl (gaussE d) F 2 6 + rcWkl (gaussE d) F 2 8 := by
        simp [Finset.sum_insert, add_assoc]
      rw [hd, hsum]
    · dsimp only [U, Uk]; simp only [show (4 : ℕ) ≠ 2 by decide, ↓reduceIte]
      have hd := hF.gam_sub_three_mul_rcU4_eq (E := gaussE d) hF2
      have hsum : (∑ l ∈ ({0, 2, 4, 6, 8} : Finset ℕ), rcWkl (gaussE d) F 4 l)
          = rcWkl (gaussE d) F 4 0 + rcWkl (gaussE d) F 4 2 + rcWkl (gaussE d) F 4 4
              + rcWkl (gaussE d) F 4 6 + rcWkl (gaussE d) F 4 8 := by
        simp [Finset.sum_insert, add_assoc]
      rw [hd, hsum]
  have hi_Uk : ∀ k, k = 2 ∨ k = 4 →
      IntervalIntegrable
        (fun z ↦ 6 * z ^ 5 * ∫ x, rcM3 z (eval x F) * eval x (Uk k) ∂(stdGaussian d))
        volume 0 1 := by
    intro k _
    rw [intervalIntegrable_iff_integrableOn_Ioc_of_le zero_le_one]
    let fL : ℝ → (Fin d → ℝ) → ℝ := fun z x ↦ 6 * z ^ 5 * (rcM3 z (eval x F) * eval x (Uk k))
    have hfL_prod : Integrable (Function.uncurry fL)
        ((volume.restrict (Ioc 0 1)).prod (stdGaussian d)) := by
      refine prod_integrable_of_split
        (by unfold fL rcM3 Function.uncurry; fun_prop)
        (integrableOn_z_majorant.const_mul 36) (hmaj_x (Uk k)) fun z hz x ↦ ?_
      have hz0 : 0 < z := hz.1
      have hz5 : z ^ 5 ≤ 1 := pow_le_one₀ hz0.le hz.2.le
      have hm3 := (rcM3_family_le_near_one hz0.le hz.2 (eval x F)).1
      have hq : |eval x (Uk k)| ≤ 1 + eval x (Uk k) * eval x (Uk k) := by
        nlinarith [sq_nonneg (|eval x (Uk k)| - 1), sq_abs (eval x (Uk k))]
      dsimp only [fL]
      rw [← mul_assoc, abs_mul, abs_mul, abs_mul,
        abs_of_pos (a := (6 : ℝ)) (by norm_num), abs_of_pos (pow_pos hz0 5)]
      have h1 : 6 * z ^ 5 * |rcM3 z (eval x F)|
          ≤ 36 * (1 + (√(1 - z))⁻¹) * (1 + eval x F ^ 6) := by
        have hm := mul_le_mul (by linarith : 6 * z ^ 5 ≤ 6) hm3 (abs_nonneg _) (by positivity)
        have hsz_nn : 0 ≤ (√(1 - z))⁻¹ := by positivity
        nlinarith [show (0 : ℝ) ≤ 1 + eval x F ^ 6 by positivity,
          mul_nonneg hsz_nn (show (0 : ℝ) ≤ 1 + eval x F ^ 6 by positivity)]
      exact (mul_le_mul h1 hq (abs_nonneg _) (by positivity)).trans_eq (by ring)
    refine hfL_prod.integral_prod_left.congr (Eventually.of_forall fun z ↦ ?_)
    dsimp only [Function.uncurry, fL]; exact integral_const_mul _ _
  have hlhs_split : ∫ z in (0 : ℝ)..1,
        6 * z ^ 5 * ∫ x, rcM3 z (eval x F) * eval x U ∂(stdGaussian d)
      = (∫ z in (0 : ℝ)..1,
          6 * z ^ 5 * ∫ x, rcM3 z (eval x F) * eval x (Uk 2) ∂(stdGaussian d))
        + (∫ z in (0 : ℝ)..1,
            6 * z ^ 5 * ∫ x, rcM3 z (eval x F) * eval x (Uk 4) ∂(stdGaussian d)) := by
    rw [← intervalIntegral.integral_add (hi_Uk 2 (Or.inl rfl)) (hi_Uk 4 (Or.inr rfl)),
      intervalIntegral.integral_of_le zero_le_one, intervalIntegral.integral_of_le zero_le_one,
      integral_Ioc_eq_integral_Ioo, integral_Ioc_eq_integral_Ioo]
    refine setIntegral_congr_fun measurableSet_Ioo fun z hz ↦ ?_
    have hsz : 0 < √(1 - z) := Real.sqrt_pos.mpr (sub_pos.mpr hz.2)
    have hm3_c : Continuous (rcM3 z) :=
      continuous_iff_continuousAt.mpr fun y ↦ (hasDerivAt_rcM3_y hz.1.le hz.2 y).1.continuousAt
    have i2 : Integrable (fun x ↦ rcM3 z (eval x F) * eval x (Uk 2)) (stdGaussian d) :=
      integrable_comp_mul_eval_poly6 F (Uk 2) hm3_c (by positivity) fun y ↦
        (rcM3_family_le_near_one hz.1.le hz.2 y).1
    have i4 : Integrable (fun x ↦ rcM3 z (eval x F) * eval x (Uk 4)) (stdGaussian d) :=
      integrable_comp_mul_eval_poly6 F (Uk 4) hm3_c (by positivity) fun y ↦
        (rcM3_family_le_near_one hz.1.le hz.2 y).1
    rw [hU_split]
    have hpt : (fun x ↦ rcM3 z (eval x F) * eval x (Uk 2 + Uk 4))
        = fun x ↦ rcM3 z (eval x F) * eval x (Uk 2)
            + rcM3 z (eval x F) * eval x (Uk 4) := by
      funext x; simp only [map_add]; ring
    rw [hpt, integral_add i2 i4]; ring
  have hi_Wkl : ∀ k : ℕ, k = 2 ∨ k = 4 → ∀ l ∈ ({0, 2, 4, 6, 8} : Finset ℕ),
      IntervalIntegrable
        (fun z ↦ (6 / ((k : ℝ) + 6)) * (1 / z ^ (k + 1) - z ^ 5)
          * ∫ x, rcN2 z (eval x F) * eval x (rcWkl (gaussE d) F k l) ∂(stdGaussian d))
        volume 0 1 := by
    intro k hk l _
    rw [intervalIntegrable_iff_integrableOn_Ioc_of_le zero_le_one]
    let gL : ℝ → (Fin d → ℝ) → ℝ := fun z x ↦
      (6 / ((k : ℝ) + 6)) * (1 / z ^ (k + 1) - z ^ 5)
        * (rcN2 z (eval x F) * eval x (rcWkl (gaussE d) F k l))
    have hgL_prod : Integrable (Function.uncurry gL)
        ((volume.restrict (Ioc 0 1)).prod (stdGaussian d)) := by
      refine prod_integrable_of_split
        (by unfold gL rcN2 Function.uncurry; fun_prop)
        (integrableOn_z_majorant.const_mul 3000)
        (hmaj_x (rcWkl (gaussE d) F k l)) fun z hz x ↦ ?_
      have hq : |eval x (rcWkl (gaussE d) F k l)|
          ≤ 1 + eval x (rcWkl (gaussE d) F k l) * eval x (rcWkl (gaussE d) F k l) := by
        nlinarith [sq_nonneg (|eval x (rcWkl (gaussE d) F k l)| - 1),
          sq_abs (eval x (rcWkl (gaussE d) F k l))]
      dsimp only [gL]; rw [← mul_assoc, abs_mul]
      exact (mul_le_mul (step2_gL_bound hk hz (eval x F)) hq (abs_nonneg _)
        (by positivity)).trans_eq (by ring)
    refine hgL_prod.integral_prod_left.congr (Eventually.of_forall fun z ↦ ?_)
    dsimp only [Function.uncurry, gL]; exact integral_const_mul _ _
  have hk_sum : ∀ k : ℕ, k = 2 ∨ k = 4 →
      ∫ z in (0 : ℝ)..1,
          (6 / ((k : ℝ) + 6)) * (1 / z ^ (k + 1) - z ^ 5)
            * ∫ x, rcN2 z (eval x F) * eval x (U * Uk k) ∂(stdGaussian d)
        = ∑ l ∈ ({0, 2, 4, 6, 8} : Finset ℕ),
            (1 / 9 : ℝ) * ∫ x,
              (∫ z in (0 : ℝ)..1, 6 * z ^ 5 * rcW k l z * rcM3_yyyy z (eval x F))
                * eval x U * eval x (rcWkl (gaussE d) F k l) ∂(stdGaussian d) := by
    intro k hk
    have hsplit_l : ∫ z in (0 : ℝ)..1,
          (6 / ((k : ℝ) + 6)) * (1 / z ^ (k + 1) - z ^ 5)
            * ∫ x, rcN2 z (eval x F) * eval x (U * Uk k) ∂(stdGaussian d)
        = ∑ l ∈ ({0, 2, 4, 6, 8} : Finset ℕ),
            ∫ z in (0 : ℝ)..1,
              (6 / ((k : ℝ) + 6)) * (1 / z ^ (k + 1) - z ^ 5)
                * ∫ x, rcN2 z (eval x F) * eval x (rcWkl (gaussE d) F k l) ∂(stdGaussian d) := by
      rw [← intervalIntegral.integral_finsetSum (hi_Wkl k hk),
        intervalIntegral.integral_of_le zero_le_one, intervalIntegral.integral_of_le zero_le_one,
        integral_Ioc_eq_integral_Ioo, integral_Ioc_eq_integral_Ioo]
      refine setIntegral_congr_fun measurableSet_Ioo fun z hz ↦ ?_
      have hsz : 0 < √(1 - z) := Real.sqrt_pos.mpr (sub_pos.mpr hz.2)
      have c2 : Continuous (rcN2 z) :=
        continuous_iff_continuousAt.mpr fun y ↦
          (hasDerivAt_rcM3_y hz.1.le hz.2 y).2.2.1.continuousAt
      have hint_l : ∀ l ∈ ({0, 2, 4, 6, 8} : Finset ℕ),
          Integrable (fun x ↦ rcN2 z (eval x F) * eval x (rcWkl (gaussE d) F k l))
            (stdGaussian d) := fun l _ ↦
        integrable_comp_mul_eval_poly6 F _ c2 (by positivity) fun y ↦
          (rcM3_family_le_near_one hz.1.le hz.2 y).2.2.2.1
      rw [hUUk k hk, ← Finset.mul_sum, ← integral_finsetSum _ hint_l]
      congr 1; refine integral_congr_ae (Eventually.of_forall fun x ↦ ?_)
      simp only [map_sum, Finset.mul_sum]
    rw [hsplit_l]
    refine Finset.sum_congr rfl fun l hl_mem ↦ ?_
    have hl_or : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8 := by
      simpa [Finset.mem_insert] using hl_mem
    exact step2_single_kl hF hk hl_or (hF.isChaosOf_rcWkl hE hF2 k l)
  rw [hlhs_split, step1_single_k hF (Or.inl rfl) (hUk_chaos 2 (Or.inl rfl)),
    step1_single_k hF (Or.inr rfl) (hUk_chaos 4 (Or.inr rfl)),
    hk_sum 2 (Or.inl rfl), hk_sum 4 (Or.inr rfl)]
  have hsum24 : (∑ k ∈ ({2, 4} : Finset ℕ),
      ∑ l ∈ ({0, 2, 4, 6, 8} : Finset ℕ),
        ∫ x, (∫ z in (0 : ℝ)..1, 6 * z ^ 5 * rcW k l z * rcM3_yyyy z (eval x F))
          * eval x U * eval x (rcWkl (gaussE d) F k l) ∂(stdGaussian d))
      = (∑ l ∈ ({0, 2, 4, 6, 8} : Finset ℕ),
          ∫ x, (∫ z in (0 : ℝ)..1, 6 * z ^ 5 * rcW 2 l z * rcM3_yyyy z (eval x F))
            * eval x U * eval x (rcWkl (gaussE d) F 2 l) ∂(stdGaussian d))
        + (∑ l ∈ ({0, 2, 4, 6, 8} : Finset ℕ),
            ∫ x, (∫ z in (0 : ℝ)..1, 6 * z ^ 5 * rcW 4 l z * rcM3_yyyy z (eval x F))
              * eval x U * eval x (rcWkl (gaussE d) F 4 l) ∂(stdGaussian d)) := by
    simp [Finset.sum_pair (by decide : (2 : ℕ) ≠ 4)]
  rw [hsum24, mul_add, Finset.mul_sum, Finset.mul_sum]

/-! ### Part 9: Step 3 — Wronskian Primitives (`B_fn`, `P_0`) and Master Identity -/

private def hmScaled (n : ℕ) (z : ℝ) : ℝ :=
  z ^ n / (z ^ 5 * (1 - z ^ 6))

private def hrmScaled (n : ℕ) (z : ℝ) : ℝ :=
  z ^ n * ((((n : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6) / z ^ 11

private def rcPsi (k l : ℕ) (z : ℝ) : ℝ :=
  let al : ℝ := (k : ℝ) / 3
  let be : ℝ := (l : ℝ) / 3
  let d : ℝ := be + 2 - al
  (4 / d) * ((hmScaled (8 - l) z - hmScaled 20 z) / (be + 4)
    - (hmScaled (14 - k) z - hmScaled 20 z) / (al + 2))

private def rcPsiR (k l : ℕ) (z : ℝ) : ℝ :=
  let al : ℝ := (k : ℝ) / 3
  let be : ℝ := (l : ℝ) / 3
  let d : ℝ := be + 2 - al
  (4 / d) * ((hrmScaled (8 - l) z - hrmScaled 20 z) / (be + 4)
    - (hrmScaled (14 - k) z - hrmScaled 20 z) / (al + 2))

private lemma hasDerivAt_hm_hrm (n : ℕ) {z : ℝ} (hz0 : 0 < z) (hz1 : z < 1) :
    HasDerivAt (hmScaled n) ((6 * z ^ 5 / (1 - z ^ 6) ^ 2) * hrmScaled n z) z ∧
    HasDerivAt (hrmScaled n)
      (6 * (((n : ℝ) - 5) / 6) * (((n : ℝ) - 5) / 6 - 1)
        * (z ^ n / z ^ 12) * (1 - z ^ 6)) z := by
  have hp : 0 < 1 - z ^ 6 := one_sub_z6_pos hz0.le hz1
  constructor
  · unfold hmScaled hrmScaled
    have hd_num := hasDerivAt_pow n z
    have hd_den := (hasDerivAt_pow 5 z).fun_mul ((hasDerivAt_pow 6 z).const_sub 1)
    refine (hd_num.fun_div hd_den (by positivity)).congr_deriv ?_
    cases n with
    | zero => push_cast; field_simp [hz0.ne', hp.ne']; ring
    | succ m => push_cast; field_simp [hz0.ne', hp.ne']; ring
  · unfold hrmScaled
    have hd_in := (((hasDerivAt_pow 6 z).const_sub 1).const_mul
      (((n : ℝ) - 5) / 6)).fun_add (hasDerivAt_pow 6 z)
    have hd_num := (hasDerivAt_pow n z).fun_mul hd_in
    refine (hd_num.fun_div (hasDerivAt_pow 11 z) (pow_pos hz0 11).ne').congr_deriv ?_
    cases n with
    | zero => push_cast; field_simp [hz0.ne']; ring
    | succ m => push_cast; field_simp [hz0.ne']; ring

private lemma rcPsi_bounds {k l : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8) {z : ℝ} (hz0 : 0 < z) (hz1 : z < 1) :
    (z ≤ 1 / 2 → |rcPsi k l z| ≤ 40 / z ^ 5 ∧ |rcPsiR k l z| ≤ 40 / z ^ 11) ∧
      (1 / 2 ≤ z →
        |rcPsi k l z| ≤ 50000000 * (1 - z) ∧ |rcPsiR k l z| ≤ 50000000 * (1 - z) ^ 2) := by
  have hz_le1 : z ≤ 1 := hz1.le
  have hl_le8 : l ≤ 8 := by rcases hl with rfl | rfl | rfl | rfl | rfl <;> decide
  have hk_le : 2 ≤ k ∧ k ≤ 4 := by rcases hk with rfl | rfl <;> decide
  set al : ℝ := (k : ℝ) / 3
  set be : ℝ := (l : ℝ) / 3
  set d : ℝ := be + 2 - al
  have hd_ge : (2 / 3 : ℝ) ≤ d := by
    rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl <;>
      (dsimp only [d, al, be]; norm_num)
  have h4d_le : 4 / d ≤ 6 := by rw [div_le_iff₀ (by linarith)]; linarith
  have h4d_pos : 0 < 4 / d := div_pos (by norm_num) (by linarith)
  have hbe4_ge : 4 ≤ be + 4 := by
    dsimp only [be]; linarith [show (0 : ℝ) ≤ (l : ℝ) / 3 by positivity]
  have hbe4_pos : 0 < be + 4 := by linarith
  have hal2_ge : (8 / 3 : ℝ) ≤ al + 2 := by
    rcases hk with rfl | rfl <;> (dsimp only [al]; norm_num)
  have hal2_pos : 0 < al + 2 := by linarith
  have h1w_pos : 0 < 1 - z ^ 6 := one_sub_z6_pos hz0.le hz1
  have hPsi_eq : rcPsi k l z
      = (4 / d) * (1 / (z ^ 5 * (1 - z ^ 6)))
          * ((z ^ (8 - l) - z ^ 20) / (be + 4) - (z ^ (14 - k) - z ^ 20) / (al + 2)) := by
    unfold rcPsi hmScaled; dsimp only [al, be, d]
    field_simp [hz0.ne', h1w_pos.ne', hbe4_pos.ne', hal2_pos.ne']
  have hPsiR_eq : rcPsiR k l z
      = (4 / d) * (1 / z ^ 11)
          * (((z ^ (8 - l) * (((((8 - l : ℕ) : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6)
                - z ^ 20 * ((((20 : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6)) / (be + 4))
            - ((z ^ (14 - k) * (((((14 - k : ℕ) : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6)
                - z ^ 20 * ((((20 : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6)) / (al + 2))) := by
    unfold rcPsiR hrmScaled; dsimp only [al, be, d]
    field_simp [hz0.ne', hbe4_pos.ne', hal2_pos.ne']; push_cast; ring
  constructor
  · intro hh
    have h1w_ge : (63 / 64 : ℝ) ≤ 1 - z ^ 6 := by
      have : z ^ 6 ≤ 1 / 64 := (pow_le_pow_left₀ hz0.le hh 6).trans_eq (by norm_num)
      linarith
    refine ⟨?_, ?_⟩
    · rw [hPsi_eq, abs_mul, abs_mul, abs_of_pos h4d_pos,
        abs_of_pos (a := 1 / (z ^ 5 * (1 - z ^ 6))) (by positivity)]
      have t1 : |(z ^ (8 - l) - z ^ 20) / (be + 4)| ≤ 1 := by
        rw [abs_div, abs_of_pos hbe4_pos]
        have : |z ^ (8 - l) - z ^ 20| ≤ 1 := by
          rw [abs_le]
          constructor <;> linarith [pow_nonneg hz0.le (8 - l),
            pow_le_one₀ hz0.le hz_le1 (n := 8 - l),
            pow_nonneg hz0.le 20, pow_le_one₀ hz0.le hz_le1 (n := 20)]
        exact (div_le_one hbe4_pos).mpr (this.trans (by linarith))
      have t2 : |(z ^ (14 - k) - z ^ 20) / (al + 2)| ≤ 1 := by
        rw [abs_div, abs_of_pos hal2_pos]
        have : |z ^ (14 - k) - z ^ 20| ≤ 1 := by
          rw [abs_le]
          constructor <;> linarith [pow_nonneg hz0.le (14 - k),
            pow_le_one₀ hz0.le hz_le1 (n := 14 - k),
            pow_nonneg hz0.le 20, pow_le_one₀ hz0.le hz_le1 (n := 20)]
        exact (div_le_one hal2_pos).mpr (this.trans (by linarith))
      have hnum : |(z ^ (8 - l) - z ^ 20) / (be + 4) - (z ^ (14 - k) - z ^ 20) / (al + 2)| ≤ 2 :=
        (abs_sub_le_add _ _).trans (by linarith)
      have hden : 1 / (z ^ 5 * (1 - z ^ 6)) ≤ 2 / z ^ 5 := by
        rw [div_le_div_iff₀ (by positivity) (pow_pos hz0 5)]; nlinarith [pow_nonneg hz0.le 5]
      have hm1 := mul_le_mul h4d_le hden (by positivity) (by positivity)
      have hm2 := mul_le_mul hm1 hnum (abs_nonneg _) (by positivity)
      have h24 : 6 * (2 / z ^ 5) * 2 = 24 / z ^ 5 := by ring
      rw [h24] at hm2
      exact hm2.trans
        (by rw [div_le_div_iff_of_pos_right (pow_pos hz0 5)]; norm_num)
    · rw [hPsiR_eq, abs_mul, abs_mul, abs_of_pos h4d_pos,
        abs_of_pos (a := 1 / z ^ 11) (by positivity)]
      have hterm_bd : ∀ n : ℕ, n ≤ 20 →
          |z ^ n * ((((n : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6)| ≤ 4 := fun n hn ↦ by
        rw [abs_mul, abs_of_nonneg (pow_nonneg hz0.le n)]
        have hzn : z ^ n ≤ 1 := pow_le_one₀ hz0.le hz_le1
        have hnr : (n : ℝ) ≤ 20 := by exact_mod_cast hn
        have hc : |(((n : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6| ≤ 4 := by
          rw [abs_le]
          constructor <;> nlinarith [Nat.cast_nonneg (α := ℝ) n, pow_nonneg hz0.le 6]
        nlinarith [abs_nonneg ((((n : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6)]
      have b1 := hterm_bd (8 - l) (by omega)
      have b2 := hterm_bd (14 - k) (by omega)
      have b3 := hterm_bd 20 le_rfl
      have q1 : |(z ^ (8 - l) * (((((8 - l : ℕ) : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6)
            - z ^ 20 * ((((20 : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6)) / (be + 4)| ≤ 2 := by
        rw [abs_div, abs_of_pos hbe4_pos, div_le_iff₀ hbe4_pos]
        linarith [abs_sub_le_add
          (z ^ (8 - l) * (((((8 - l : ℕ) : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6))
          (z ^ 20 * ((((20 : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6))]
      have q2 : |(z ^ (14 - k) * (((((14 - k : ℕ) : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6)
            - z ^ 20 * ((((20 : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6)) / (al + 2)| ≤ 3 := by
        rw [abs_div, abs_of_pos hal2_pos, div_le_iff₀ hal2_pos]
        linarith [abs_sub_le_add
          (z ^ (14 - k) * (((((14 - k : ℕ) : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6))
          (z ^ 20 * ((((20 : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6))]
      have hnum := (abs_sub_le_add _ _).trans (add_le_add q1 q2)
      have hm := mul_le_mul_of_nonneg_left hnum
        (mul_nonneg h4d_pos.le (by positivity : 0 ≤ 1 / z ^ 11))
      have hm2 := mul_le_mul_of_nonneg_right
        (mul_le_mul_of_nonneg_right h4d_le (by positivity : 0 ≤ 1 / z ^ 11))
        (by norm_num : (0 : ℝ) ≤ 5)
      have hstep_le : (4 / d) * (1 / z ^ 11) *
          |(z ^ (8 - l) * (((((8 - l : ℕ) : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6)
              - z ^ 20 * ((((20 : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6)) / (be + 4)
            - (z ^ (14 - k) * (((((14 - k : ℕ) : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6)
                - z ^ 20 * ((((20 : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6)) / (al + 2)|
          ≤ 30 / z ^ 11 := by
        calc _ ≤ 6 * (1 / z ^ 11) * (2 + 3) := by linarith
          _ = 30 / z ^ 11 := by ring
      exact hstep_le.trans (by rw [div_le_div_iff_of_pos_right (pow_pos hz0 11)]; norm_num)
  · intro hh
    refine ⟨?_, ?_⟩
    · rw [hPsi_eq, abs_mul, abs_mul, abs_of_pos h4d_pos,
        abs_of_pos (a := 1 / (z ^ 5 * (1 - z ^ 6))) (by positivity)]
      have t1 : |(z ^ (8 - l) - z ^ 20) / (be + 4) + 3 * (z - 1)| ≤ 120 * (1 - z) ^ 2 := by
        obtain ⟨a0, a1⟩ := pow_sub_one_sub_linear_bounds (8 - l) hz0.le hz_le1
        obtain ⟨b0, b1⟩ := pow_sub_one_sub_linear_bounds 20 hz0.le hz_le1
        have hid : (z ^ (8 - l) - z ^ 20) / (be + 4) + 3 * (z - 1)
            = ((z ^ (8 - l) - 1 - ((8 - l : ℕ) : ℝ) * (z - 1))
                - (z ^ 20 - 1 - 20 * (z - 1))) / (be + 4) := by
          rcases hl with rfl | rfl | rfl | rfl | rfl <;>
            (dsimp only [be]; norm_num; field_simp; ring)
        rw [hid, abs_div, abs_of_pos hbe4_pos, div_le_iff₀ hbe4_pos]
        have h8l : ((8 - l : ℕ) : ℝ) ^ 2 ≤ 64 := by
          rcases hl with rfl | rfl | rfl | rfl | rfl <;> norm_num
        have ha_ub : z ^ (8 - l) - 1 - ((8 - l : ℕ) : ℝ) * (z - 1) ≤ 64 * (1 - z) ^ 2 :=
          a1.trans (mul_le_mul_of_nonneg_right h8l (sq_nonneg (1 - z)))
        have hb_ub : z ^ 20 - 1 - 20 * (z - 1) ≤ 400 * (1 - z) ^ 2 := by
          push_cast at b1; linarith only [b1]
        push_cast at b0
        have hrhs : 480 * (1 - z) ^ 2 ≤ 120 * (1 - z) ^ 2 * (be + 4) := by
          have hm := mul_le_mul_of_nonneg_left hbe4_ge
            (mul_nonneg (by norm_num : (0 : ℝ) ≤ 120) (sq_nonneg (1 - z)))
          linarith only [hm]
        rw [abs_le]
        constructor <;> linarith only [a0, ha_ub, b0, hb_ub, hrhs, sq_nonneg (1 - z)]
      have t2 : |(z ^ (14 - k) - z ^ 20) / (al + 2) + 3 * (z - 1)| ≤ 200 * (1 - z) ^ 2 := by
        obtain ⟨a0, a1⟩ := pow_sub_one_sub_linear_bounds (14 - k) hz0.le hz_le1
        obtain ⟨b0, b1⟩ := pow_sub_one_sub_linear_bounds 20 hz0.le hz_le1
        have hid : (z ^ (14 - k) - z ^ 20) / (al + 2) + 3 * (z - 1)
            = ((z ^ (14 - k) - 1 - ((14 - k : ℕ) : ℝ) * (z - 1))
                - (z ^ 20 - 1 - 20 * (z - 1))) / (al + 2) := by
          rcases hk with rfl | rfl <;> (dsimp only [al]; norm_num; field_simp; ring)
        rw [hid, abs_div, abs_of_pos hal2_pos, div_le_iff₀ hal2_pos]
        have h14k : ((14 - k : ℕ) : ℝ) ^ 2 ≤ 144 := by rcases hk with rfl | rfl <;> norm_num
        have ha_ub : z ^ (14 - k) - 1 - ((14 - k : ℕ) : ℝ) * (z - 1) ≤ 144 * (1 - z) ^ 2 :=
          a1.trans (mul_le_mul_of_nonneg_right h14k (sq_nonneg (1 - z)))
        have hb_ub : z ^ 20 - 1 - 20 * (z - 1) ≤ 400 * (1 - z) ^ 2 := by
          push_cast at b1; linarith only [b1]
        push_cast at b0
        have hrhs : 500 * (1 - z) ^ 2 ≤ 200 * (1 - z) ^ 2 * (al + 2) := by
          have hm := mul_le_mul_of_nonneg_left hal2_ge
            (mul_nonneg (by norm_num : (0 : ℝ) ≤ 200) (sq_nonneg (1 - z)))
          linarith only [hm, sq_nonneg (1 - z)]
        rw [abs_le]
        constructor <;> linarith only [a0, ha_ub, b0, hb_ub, hrhs, sq_nonneg (1 - z)]
      have hnum : |(z ^ (8 - l) - z ^ 20) / (be + 4) - (z ^ (14 - k) - z ^ 20) / (al + 2)|
          ≤ 320 * (1 - z) ^ 2 := by
        have hsub : (z ^ (8 - l) - z ^ 20) / (be + 4) - (z ^ (14 - k) - z ^ 20) / (al + 2)
            = ((z ^ (8 - l) - z ^ 20) / (be + 4) + 3 * (z - 1))
              - ((z ^ (14 - k) - z ^ 20) / (al + 2) + 3 * (z - 1)) := by ring
        rw [hsub]
        exact (abs_sub_le_add _ _).trans (add_le_add t1 t2) |>.trans_eq (by ring)
      have hz5 : (1 / 32 : ℝ) ≤ z ^ 5 := by
        calc (1 / 32 : ℝ) = (1 / 2) ^ 5 := by norm_num
          _ ≤ z ^ 5 := pow_le_pow_left₀ (by norm_num) hh 5
      have h1z_le : 1 - z ≤ 1 - z ^ 6 := one_sub_z_le_one_sub_z6 hz0.le hz_le1
      have hden : 1 / (z ^ 5 * (1 - z ^ 6)) ≤ 32 / (1 - z) := by
        rw [div_le_div_iff₀ (by positivity) (sub_pos.mpr hz1)]
        have hm := mul_le_mul hz5 h1z_le (sub_pos.mpr hz1).le (by positivity)
        linarith only [hm]
      have hm1 := mul_le_mul h4d_le hden (by positivity) (by positivity)
      have hm2 := mul_le_mul hm1 hnum (abs_nonneg _) (by positivity)
      have hcancel : 6 * (32 / (1 - z)) * (320 * (1 - z) ^ 2) = 61440 * (1 - z) := by
        field_simp [(sub_pos.mpr hz1).ne']; ring
      rw [hcancel] at hm2
      linarith only [hm2, sub_nonneg.mpr hz_le1]
    · rw [hPsiR_eq, abs_mul, abs_mul, abs_of_pos h4d_pos,
        abs_of_pos (a := 1 / z ^ 11) (by positivity)]
      have hterm_sq : ∀ n : ℕ, n ≤ 20 →
          |z ^ n * ((((n : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6) - 1 - 11 * (z - 1)|
            ≤ 2500 * (1 - z) ^ 2 := fun n hn ↦ by
        obtain ⟨p0, p1⟩ := pow_sub_one_sub_linear_bounds n hz0.le hz_le1
        obtain ⟨q0, q1⟩ := pow_sub_one_sub_linear_bounds (n + 6) hz0.le hz_le1
        have hid : z ^ n * ((((n : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6) - 1 - 11 * (z - 1)
            = (((n : ℝ) - 5) / 6) * (z ^ n - 1 - (n : ℝ) * (z - 1))
              + (1 - ((n : ℝ) - 5) / 6)
                  * (z ^ (n + 6) - 1 - ((n + 6 : ℕ) : ℝ) * (z - 1)) := by
          push_cast; ring
        rw [hid]
        have hnr : (n : ℝ) ≤ 20 := by exact_mod_cast hn
        have hn_nn : (0 : ℝ) ≤ n := Nat.cast_nonneg n
        have hc1 : |((n : ℝ) - 5) / 6| ≤ 5 / 2 := by
          rw [abs_le]; constructor <;> linarith only [hnr, hn_nn]
        have hc2 : |1 - ((n : ℝ) - 5) / 6| ≤ 2 := by
          rw [abs_le]; constructor <;> linarith only [hnr, hn_nn]
        have hn2 : (n : ℝ) ^ 2 ≤ 400 :=
          (pow_le_pow_left₀ hn_nn hnr 2).trans_eq (by norm_num)
        have hn6_le : ((n + 6 : ℕ) : ℝ) ≤ 26 := by push_cast; linarith only [hnr]
        have hn62 : ((n + 6 : ℕ) : ℝ) ^ 2 ≤ 676 :=
          (pow_le_pow_left₀ (Nat.cast_nonneg _) hn6_le 2).trans_eq (by norm_num)
        have hab := abs_add_le
          ((((n : ℝ) - 5) / 6) * (z ^ n - 1 - (n : ℝ) * (z - 1)))
          ((1 - ((n : ℝ) - 5) / 6) * (z ^ (n + 6) - 1 - ((n + 6 : ℕ) : ℝ) * (z - 1)))
        rw [abs_mul, abs_mul, abs_of_nonneg p0, abs_of_nonneg q0] at hab
        have m1 := mul_le_mul hc1 (p1.trans (mul_le_mul_of_nonneg_right hn2 (sq_nonneg (1 - z))))
          p0 (by positivity)
        have m2 := mul_le_mul hc2 (q1.trans (mul_le_mul_of_nonneg_right hn62 (sq_nonneg (1 - z))))
          q0 (by positivity)
        linarith only [hab, m1, m2, sq_nonneg (1 - z)]
      have b1 := hterm_sq (8 - l) (by omega)
      have b2 := hterm_sq (14 - k) (by omega)
      have b3 := hterm_sq 20 le_rfl
      have q1 : |(z ^ (8 - l) * (((((8 - l : ℕ) : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6)
            - z ^ 20 * ((((20 : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6)) / (be + 4)|
          ≤ 1250 * (1 - z) ^ 2 := by
        have hsub : z ^ (8 - l) * (((((8 - l : ℕ) : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6)
              - z ^ 20 * ((((20 : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6)
            = (z ^ (8 - l) * (((((8 - l : ℕ) : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6)
                - 1 - 11 * (z - 1))
              - (z ^ 20 * ((((20 : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6)
                  - 1 - 11 * (z - 1)) := by ring
        rw [hsub, abs_div, abs_of_pos hbe4_pos, div_le_iff₀ hbe4_pos]
        have hab := (abs_sub_le_add _ _).trans (add_le_add b1 b3)
        have hrhs : 5000 * (1 - z) ^ 2 ≤ 1250 * (1 - z) ^ 2 * (be + 4) := by
          have hm := mul_le_mul_of_nonneg_left hbe4_ge
            (mul_nonneg (by norm_num : (0 : ℝ) ≤ 1250) (sq_nonneg (1 - z)))
          linarith only [hm]
        linarith only [hab, hrhs, sq_nonneg (1 - z)]
      have q2 : |(z ^ (14 - k) * (((((14 - k : ℕ) : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6)
            - z ^ 20 * ((((20 : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6)) / (al + 2)|
          ≤ 2000 * (1 - z) ^ 2 := by
        have hsub : z ^ (14 - k) * (((((14 - k : ℕ) : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6)
              - z ^ 20 * ((((20 : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6)
            = (z ^ (14 - k) * (((((14 - k : ℕ) : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6)
                - 1 - 11 * (z - 1))
              - (z ^ 20 * ((((20 : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6)
                  - 1 - 11 * (z - 1)) := by ring
        rw [hsub, abs_div, abs_of_pos hal2_pos, div_le_iff₀ hal2_pos]
        have hab := (abs_sub_le_add _ _).trans (add_le_add b2 b3)
        have hrhs : 5000 * (1 - z) ^ 2 ≤ 2000 * (1 - z) ^ 2 * (al + 2) := by
          have hm := mul_le_mul_of_nonneg_left hal2_ge
            (mul_nonneg (by norm_num : (0 : ℝ) ≤ 2000) (sq_nonneg (1 - z)))
          linarith only [hm, sq_nonneg (1 - z)]
        linarith only [hab, hrhs, sq_nonneg (1 - z)]
      have hnum := (abs_sub_le_add _ _).trans (add_le_add q1 q2)
      have hz11 : (1 / 2048 : ℝ) ≤ z ^ 11 := by
        calc (1 / 2048 : ℝ) = (1 / 2) ^ 11 := by norm_num
          _ ≤ z ^ 11 := pow_le_pow_left₀ (by norm_num) hh 11
      have hden : 1 / z ^ 11 ≤ 2048 := by
        rw [div_le_iff₀ (pow_pos hz0 11)]; linarith only [hz11]
      have hm1 := mul_le_mul h4d_le hden (by positivity) (by positivity)
      have hm2 := mul_le_mul hm1 hnum (abs_nonneg _) (by positivity)
      linarith only [hm2, sq_nonneg (1 - z)]

private def rcUy (z y : ℝ) : ℝ :=
  (z ^ 9 / √(1 - z ^ 6) ^ 3) * (Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))) - 1)

private def rcUyR (z y : ℝ) : ℝ :=
  (z ^ 3 / √(1 - z ^ 6))
    * ((3 / 2 - z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))
        * Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))) - 3 / 2)

private lemma hasDerivAt_rcUy {z : ℝ} (hz0 : 0 < z) (hz1 : z < 1) (y : ℝ) :
    HasDerivAt (fun t ↦ rcUy t y) ((6 * z ^ 5 / (1 - z ^ 6) ^ 2) * rcUyR z y) z ∧
    HasDerivAt (fun t ↦ rcUyR t y)
      ((3 / 2 : ℝ) * ((1 - z ^ 6) / z ^ 10) * (rcM3_yyyy z y - rcM3_yyyy z 0)) z := by
  have hp : 0 < 1 - z ^ 6 := one_sub_z6_pos hz0.le hz1
  have hs : 0 < √(1 - z ^ 6) := Real.sqrt_pos.mpr hp
  have hs2 : √(1 - z ^ 6) ^ 2 = 1 - z ^ 6 := Real.sq_sqrt hp.le
  obtain ⟨_, hs4, hs5, _, _, _⟩ := sqrt_z6_pows hs2
  have hs_d := hasDerivAt_sqrt_one_sub_z6 hz0.le hz1
  have hexp_d := hasDerivAt_exp_z6 hz0.le hz1 y
  have hquot_pos : HasDerivAt (fun t : ℝ ↦ t ^ 6 * y ^ 2 / (2 * (1 - t ^ 6)))
      (3 * z ^ 5 * y ^ 2 / (1 - z ^ 6) ^ 2) z := by
    have hn : HasDerivAt (fun t : ℝ ↦ t ^ 6 * y ^ 2) (6 * z ^ 5 * y ^ 2) z :=
      ((hasDerivAt_pow 6 z).mul_const (y ^ 2)).congr_deriv (by push_cast; ring)
    have hd : HasDerivAt (fun t : ℝ ↦ 2 * (1 - t ^ 6)) (-(12 * z ^ 5)) z :=
      (((hasDerivAt_pow 6 z).const_sub 1).const_mul 2).congr_deriv (by push_cast; ring)
    exact (hn.fun_div hd (by positivity)).congr_deriv (by field_simp [hp.ne']; ring)
  constructor
  · unfold rcUy rcUyR
    have hs3_d : HasDerivAt (fun t : ℝ ↦ √(1 - t ^ 6) ^ 3)
        (-(9 * z ^ 5 * √(1 - z ^ 6))) z :=
      (hs_d.fun_pow 3).congr_deriv (by push_cast; field_simp [hs.ne']; ring)
    have hf1 := (hasDerivAt_pow 9 z).fun_div hs3_d (pow_pos hs 3).ne'
    refine (hf1.fun_mul (hexp_d.sub_const 1)).congr_deriv ?_
    set E := Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))
    push_cast
    field_simp [hs.ne', hp.ne']
    rw [hs4, hs2]
    ring
  · unfold rcUyR rcM3_yyyy
    have hf1 := (hasDerivAt_pow 3 z).fun_div hs_d hs.ne'
    have hf2 := ((hquot_pos.const_sub (3 / 2 : ℝ)).fun_mul hexp_d).sub_const (3 / 2)
    refine (hf1.fun_mul hf2).congr_deriv ?_
    dsimp only
    set E := Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))
    push_cast
    simp only [zero_pow (by decide : 2 ≠ 0), mul_zero, zero_div, neg_zero, Real.exp_zero,
      sub_zero, mul_one]
    rw [hs2, hs5]
    field_simp [hz0.ne', hs.ne', hp.ne']
    rw [hs2]
    ring

private lemma rcUy_bounds {z : ℝ} (hz0 : 0 ≤ z) (hz1 : z < 1) (y : ℝ) :
    (z ≤ 1 / 2 → |rcUy z y| ≤ 4 * z ^ 15 * y ^ 2 ∧ |rcUyR z y| ≤ 8 * z ^ 9 * y ^ 2) ∧
      |rcUy z y| ≤ (√(1 - z) ^ 3)⁻¹ ∧ |rcUyR z y| ≤ 4 * (√(1 - z))⁻¹ := by
  set w := z ^ 6
  have hw0 : 0 ≤ w := pow_nonneg hz0 6
  have hw1 : 0 < 1 - w := one_sub_z6_pos hz0 hz1
  have h1z_pos : 0 < 1 - z := sub_pos.mpr hz1
  have hsz_pos : 0 < √(1 - z) := Real.sqrt_pos.mpr h1z_pos
  have hsw_pos : 0 < √(1 - w) := Real.sqrt_pos.mpr hw1
  have hs_le : √(1 - z) ≤ √(1 - w) := Real.sqrt_le_sqrt (one_sub_z_le_one_sub_z6 hz0 hz1.le)
  set u := w * y ^ 2 / (2 * (1 - w))
  have hu0 : 0 ≤ u := by positivity
  set E := Real.exp (-u)
  have hE0 : 0 < E := Real.exp_pos (-u)
  have hE1 : E ≤ 1 := Real.exp_le_one_iff.mpr (neg_nonpos.mpr hu0)
  obtain ⟨⟨hb0_0_raw, hb0_1_raw⟩, _, _⟩ := exp_neg_taylor_bounds hu0
  have hb0_0 : 0 ≤ 1 - E := hb0_0_raw
  have hb0_1 : 1 - E ≤ u := hb0_1_raw
  obtain ⟨huE_raw, _⟩ := mul_exp_neg_bounds hu0
  have huE : u * E ≤ 1 := huE_raw
  refine ⟨fun hh ↦ ?_, ?_, ?_⟩
  · have hw_le : w ≤ 1 / 64 := (pow_le_pow_left₀ hz0 hh 6).trans_eq (by norm_num)
    have h1w_ge : (63 / 64 : ℝ) ≤ 1 - w := by linarith
    have hu_le : u ≤ w * y ^ 2 := by
      simp only [u]; rw [div_le_iff₀ (by positivity)]; nlinarith [mul_nonneg hw0 (sq_nonneg y)]
    obtain ⟨ha0, ha1, _⟩ := inv_sqrt_taylor_bounds hw0 hw_le
    have hs1_inv : (√(1 - w))⁻¹ ≤ 2 := by rw [abs_le] at ha0; nlinarith
    have hs3_inv : (√(1 - w) ^ 3)⁻¹ ≤ 2 := by rw [abs_le] at ha1; nlinarith
    constructor
    · change |(z ^ 9 / √(1 - w) ^ 3) * (E - 1)| ≤ 4 * z ^ 15 * y ^ 2
      rw [abs_mul, abs_div, abs_of_nonneg (pow_nonneg hz0 9),
        abs_of_pos (pow_pos hsw_pos 3), abs_sub_comm, abs_of_nonneg hb0_0, div_eq_mul_inv]
      have hm1 : z ^ 9 * (√(1 - w) ^ 3)⁻¹ ≤ 2 * z ^ 9 :=
        mul_le_mul_of_nonneg_left hs3_inv (pow_nonneg hz0 9) |>.trans_eq (mul_comm _ _)
      have hm2 := mul_le_mul hm1 (hb0_1.trans hu_le) (by positivity) (by positivity)
      simp only [w, show 2 * z ^ 9 * (z ^ 6 * y ^ 2) = 2 * z ^ 15 * y ^ 2 by ring] at hm2
      nlinarith [mul_nonneg (pow_nonneg hz0 15) (sq_nonneg y)]
    · change |(z ^ 3 / √(1 - w)) * ((3 / 2 - u) * E - 3 / 2)| ≤ 8 * z ^ 9 * y ^ 2
      rw [abs_mul, abs_div, abs_of_nonneg (pow_nonneg hz0 3), abs_of_pos hsw_pos, div_eq_mul_inv]
      have hmid : |(3 / 2 - u) * E - 3 / 2| ≤ 3 * u := by
        have hid : (3 / 2 - u) * E - 3 / 2 = -(3 / 2) * (1 - E) - u * E := by ring
        rw [hid]
        have hab := abs_sub_le_add (-(3 / 2) * (1 - E)) (u * E)
        rw [abs_mul, abs_neg, abs_of_pos (by norm_num : (0 : ℝ) < 3 / 2),
          abs_of_nonneg hb0_0, abs_of_nonneg (mul_nonneg hu0 hE0.le)] at hab
        nlinarith [mul_le_mul_of_nonneg_left hE1 hu0]
      have hm1 : z ^ 3 * (√(1 - w))⁻¹ ≤ 2 * z ^ 3 :=
        mul_le_mul_of_nonneg_left hs1_inv (pow_nonneg hz0 3) |>.trans_eq (mul_comm _ _)
      have hm2 := mul_le_mul hm1 (hmid.trans (mul_le_mul_of_nonneg_left hu_le zero_le_three))
        (by positivity) (by positivity)
      simp only [w, show 2 * z ^ 3 * (3 * (z ^ 6 * y ^ 2)) = 6 * z ^ 9 * y ^ 2 by ring] at hm2
      nlinarith [mul_nonneg (pow_nonneg hz0 9) (sq_nonneg y)]
  · change |(z ^ 9 / √(1 - w) ^ 3) * (E - 1)| ≤ (√(1 - z) ^ 3)⁻¹
    rw [abs_mul, abs_div, abs_of_nonneg (pow_nonneg hz0 9),
      abs_of_pos (pow_pos hsw_pos 3), abs_sub_comm, abs_of_nonneg hb0_0, div_eq_mul_inv]
    have hz9 : z ^ 9 ≤ 1 := pow_le_one₀ hz0 hz1.le
    have hinv3 : (√(1 - w) ^ 3)⁻¹ ≤ (√(1 - z) ^ 3)⁻¹ :=
      inv_anti₀ (pow_pos hsz_pos 3) (pow_le_pow_left₀ hsz_pos.le hs_le 3)
    have h1E : 1 - E ≤ 1 := by linarith
    have hm1 := mul_le_mul hz9 hinv3 (by positivity) zero_le_one
    have hm2 := mul_le_mul hm1 h1E (by positivity) (by positivity)
    linarith
  · change |(z ^ 3 / √(1 - w)) * ((3 / 2 - u) * E - 3 / 2)| ≤ 4 * (√(1 - z))⁻¹
    rw [abs_mul, abs_div, abs_of_nonneg (pow_nonneg hz0 3), abs_of_pos hsw_pos, div_eq_mul_inv]
    have hz3 : z ^ 3 ≤ 1 := pow_le_one₀ hz0 hz1.le
    have hinv1 : (√(1 - w))⁻¹ ≤ (√(1 - z))⁻¹ := inv_anti₀ hsz_pos hs_le
    have hmid : |(3 / 2 - u) * E - 3 / 2| ≤ 4 := by
      have hid : (3 / 2 - u) * E - 3 / 2 = (3 / 2) * E - u * E - 3 / 2 := by ring
      rw [hid]
      have hab1 := abs_sub_le_add ((3 / 2) * E - u * E) (3 / 2)
      have hab2 := abs_sub_le_add ((3 / 2) * E) (u * E)
      rw [abs_of_pos (a := (3 / 2 : ℝ) * E) (by positivity),
        abs_of_nonneg (a := u * E) (mul_nonneg hu0 hE0.le)] at hab2
      norm_num at hab1
      linarith
    have hm1 := mul_le_mul hz3 hinv1 (by positivity) zero_le_one
    have hm2 := mul_le_mul hm1 hmid (abs_nonneg _) (by positivity)
    linarith [inv_nonneg.mpr hsz_pos.le]

theorem intervalIntegrable_rcGklTilde_low {k l : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 0 ∨ l = 2 ∨ l = 4) (y : ℝ) {a b : ℝ} (ha : 0 ≤ a) (hab : a ≤ b) (hb : b ≤ 1) :
    IntervalIntegrable
      (fun z ↦ (rcKz5 k l z / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))))
      volume a b := by
  rw [intervalIntegrable_iff_integrableOn_Ioc_of_le hab]
  have hbase := (intervalIntegrable_iff_integrableOn_Ioc_of_le hab).mp
    ((intervalIntegrable_inv_sqrt_one_sub_z6 ha hab hb).const_mul 20)
  refine hbase.mono'
    (Measurable.aestronglyMeasurable
      (by unfold rcKz5; split_ifs <;> fun_prop)) ?_
  filter_upwards [ae_restrict_mem measurableSet_Ioc] with z hz
  have hz0 : 0 ≤ z := ha.trans hz.1.le
  have hz1 : z ≤ 1 := hz.2.trans hb
  rw [Real.norm_eq_abs]
  rcases eq_or_lt_of_le hz1 with rfl | hlt
  · simp
  · have hp : 0 < 1 - z ^ 6 := one_sub_z6_pos hz0 hlt
    have hexp : Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))) ≤ 1 :=
      Real.exp_le_one_iff.mpr (neg_nonpos.mpr (by positivity))
    have hK_le : |rcKz5 k l z| ≤ 20 := by
      rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl
      all_goals
        unfold rcKz5; norm_num
        have p1 : z ≤ 1 := hz1
        have p3 : z ^ 3 ≤ 1 := pow_le_one₀ hz0 hz1
        have p5 : z ^ 5 ≤ 1 := pow_le_one₀ hz0 hz1
        have p7 : z ^ 7 ≤ 1 := pow_le_one₀ hz0 hz1
        have p9 : z ^ 9 ≤ 1 := pow_le_one₀ hz0 hz1
        have p17 : z ^ 17 ≤ 1 := pow_le_one₀ hz0 hz1
        rw [abs_le]
        constructor <;> linarith [pow_nonneg hz0 3, pow_nonneg hz0 5,
          pow_nonneg hz0 7, pow_nonneg hz0 9, pow_nonneg hz0 17]
    rw [abs_mul, abs_div, abs_of_pos (Real.sqrt_pos.mpr hp),
      abs_of_pos (Real.exp_pos _), div_eq_mul_inv]
    have hm1 := mul_le_mul_of_nonneg_right hK_le (inv_nonneg.mpr (Real.sqrt_nonneg (1 - z ^ 6)))
    have hm2 := mul_le_mul hm1 hexp (by positivity) (by positivity)
    linarith

theorem intervalIntegrable_rcGklTilde_high {k l : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 6 ∨ l = 8) (y : ℝ) {a b : ℝ} (ha : 0 ≤ a) (hab : a ≤ b) (hb : b ≤ 1) :
    IntervalIntegrable
      (fun z ↦ (rcKz5 k l z / √(1 - z ^ 6))
        * (1 - Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))))
      volume a b := by
  rw [intervalIntegrable_iff_integrableOn_Ioc_of_le hab]
  have hsub : Ioc a b ⊆ Ioc 0 1 := fun z hz ↦ ⟨ha.trans_lt hz.1, hz.2.trans hb⟩
  refine ((integrableOn_z_majorant.mono_set hsub).const_mul (100 * (1 + y ^ 2))).mono'
    (Measurable.aestronglyMeasurable
      (by unfold rcKz5; split_ifs <;> fun_prop)) ?_
  filter_upwards [ae_restrict_mem measurableSet_Ioc] with z hz
  have hz0 : 0 < z := ha.trans_lt hz.1
  have hz1 : z ≤ 1 := hz.2.trans hb
  rw [Real.norm_eq_abs]
  rcases eq_or_lt_of_le hz1 with rfl | hlt
  · simp; positivity
  · have hp : 0 < 1 - z ^ 6 := one_sub_z6_pos hz0.le hlt
    have hK_nn : 0 ≤ rcKz5 k l z := rcKz5_nonneg hk
      (by rcases hl with rfl | rfl <;> simp) hz0 hz1
    obtain ⟨⟨hb0_0, hb0_1⟩, _, _⟩ := exp_neg_taylor_bounds
      (show 0 ≤ z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)) by positivity)
    rw [abs_of_nonneg (mul_nonneg (div_nonneg hK_nn (Real.sqrt_nonneg _)) hb0_0)]
    have hK_z3 : rcKz5 k l z * z ^ 3 ≤ 10 := by
      rcases hk with rfl | rfl <;> rcases hl with rfl | rfl
      all_goals
        unfold rcKz5; norm_num
        have p2 : z ^ 2 ≤ 1 := pow_le_one₀ hz0.le hz1
        have p10 : z ^ 10 ≤ 1 := pow_le_one₀ hz0.le hz1
        have p12 : z ^ 12 ≤ 1 := pow_le_one₀ hz0.le hz1
        have p20 : z ^ 20 ≤ 1 := pow_le_one₀ hz0.le hz1
        field_simp [hz0.ne']
        linarith [pow_nonneg hz0.le 12, pow_nonneg hz0.le 14]
    by_cases hh : z ≤ 1 / 2
    · have h1w_ge : (63 / 64 : ℝ) ≤ 1 - z ^ 6 := by
        have : z ^ 6 ≤ 1 / 64 := (pow_le_pow_left₀ hz0.le hh 6).trans_eq (by norm_num)
        linarith
      have hs_ge : (1 / 2 : ℝ) ≤ √(1 - z ^ 6) := by
        rw [← Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 1 / 2)]
        exact Real.sqrt_le_sqrt (by linarith)
      have h1E : 1 - Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))) ≤ z ^ 6 * y ^ 2 := by
        refine hb0_1.trans ?_
        rw [div_le_iff₀ (by positivity)]
        nlinarith [mul_nonneg (pow_nonneg hz0.le 6) (sq_nonneg y)]
      have hz3_le1 : z ^ 3 ≤ 1 := pow_le_one₀ hz0.le hz1
      have hprod : (rcKz5 k l z / √(1 - z ^ 6))
          * (1 - Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))))
            ≤ 20 * y ^ 2 := by
        rw [div_eq_mul_inv]
        have hinv_le : (√(1 - z ^ 6))⁻¹ ≤ 2 := by
          rw [inv_le_comm₀ (Real.sqrt_pos.mpr hp) zero_lt_two]; linarith [hs_ge]
        have hm1 := mul_le_mul_of_nonneg_left hinv_le hK_nn
        have hm2 := mul_le_mul hm1 h1E hb0_0 (by positivity)
        have hrew : rcKz5 k l z * 2 * (z ^ 6 * y ^ 2)
            = 2 * (rcKz5 k l z * z ^ 3) * z ^ 3 * y ^ 2 := by ring
        rw [hrew] at hm2
        have hm3 : (rcKz5 k l z * z ^ 3) * z ^ 3 ≤ 10 * 1 :=
          mul_le_mul hK_z3 hz3_le1 (pow_nonneg hz0.le 3) (by norm_num)
        nlinarith [sq_nonneg y]
      have hinv_nn : 0 ≤ (√(1 - z))⁻¹ := by positivity
      nlinarith [sq_nonneg y, mul_nonneg hinv_nn (sq_nonneg y)]
    · have hh' : 1 / 2 ≤ z := (lt_of_not_ge hh).le
      have hz3 : (1 / 8 : ℝ) ≤ z ^ 3 := by
        calc (1 / 8 : ℝ) = (1 / 2) ^ 3 := by norm_num
          _ ≤ z ^ 3 := pow_le_pow_left₀ (by norm_num) hh' 3
      have hK_le : rcKz5 k l z ≤ 80 := by nlinarith
      have h1E : 1 - Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))) ≤ 1 := by
        linarith [Real.exp_pos (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))]
      have hinv : (√(1 - z ^ 6))⁻¹ ≤ (√(1 - z))⁻¹ :=
        inv_anti₀ (Real.sqrt_pos.mpr (sub_pos.mpr hlt))
          (Real.sqrt_le_sqrt (one_sub_z_le_one_sub_z6 hz0.le hz1))
      rw [div_eq_mul_inv]
      have hm1 := mul_le_mul hK_le hinv (by positivity) (by positivity)
      have hm2 := mul_le_mul hm1 h1E hb0_0 (by positivity)
      have hinv_nn : 0 ≤ (√(1 - z))⁻¹ := inv_nonneg.mpr (Real.sqrt_nonneg (1 - z))
      nlinarith [sq_nonneg y, mul_nonneg hinv_nn (sq_nonneg y)]

private lemma integrableOn_rcW_rcM3_yyyy {k l : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8) (y0 : ℝ) :
    IntegrableOn (fun z ↦ 6 * z ^ 5 * rcW k l z * rcM3_yyyy z y0) (Ioc 0 1) ∧
      ∀ z ∈ Ioo (0 : ℝ) 1,
        |6 * z ^ 5 * rcW k l z * rcM3_yyyy z y0|
          ≤ 200000000 * (1 + y0 ^ 6) * (1 + (√(1 - z))⁻¹) := by
  have hbd : ∀ z ∈ Ioo (0 : ℝ) 1,
      |6 * z ^ 5 * rcW k l z * rcM3_yyyy z y0|
        ≤ 200000000 * (1 + y0 ^ 6) * (1 + (√(1 - z))⁻¹) := by
    intro z hz
    have hz0 : 0 < z := hz.1
    obtain ⟨_, hw_all, hw_hi⟩ := rcA2_bounds hk hl hz0 hz.2
    have h6w : |6 * z ^ 5 * rcW k l z| = 3 * |2 * z ^ 5 * rcW k l z| := by
      rw [show 6 * z ^ 5 * rcW k l z = 3 * (2 * z ^ 5 * rcW k l z) by ring,
        abs_mul, abs_of_pos zero_lt_three]
    by_cases hh : z ≤ 1 / 2
    · obtain ⟨_, _, _, _, m4⟩ := rcM3_family_le_near_zero hz0.le hh y0
      rw [abs_mul, h6w]
      have h3w : 3 * |2 * z ^ 5 * rcW k l z| ≤ 18 / z ^ 15 :=
        (mul_le_mul_of_nonneg_left hw_all zero_le_three).trans_eq (by ring)
      have hm := mul_le_mul h3w m4 (abs_nonneg _) (by positivity)
      have hcancel : (18 / z ^ 15) * (200 * z ^ 18 * (1 + y0 ^ 6))
          = 3600 * z ^ 3 * (1 + y0 ^ 6) := by field_simp [hz0.ne']; ring
      rw [hcancel] at hm
      have hz3 : z ^ 3 ≤ 1 := pow_le_one₀ hz0.le hz.2.le
      have hy6_pos : 0 ≤ 1 + y0 ^ 6 := by positivity
      have h1 : 3600 * z ^ 3 * (1 + y0 ^ 6) ≤ 3600 * (1 + y0 ^ 6) := by
        nlinarith only [hz3, hy6_pos]
      have h2 : 0 ≤ (√(1 - z))⁻¹ * (1 + y0 ^ 6) := by positivity
      linarith only [hm, h1, h2, hy6_pos]
    · obtain ⟨_, hw_1z⟩ := hw_hi (lt_of_not_ge hh).le
      obtain ⟨_, _, _, _, _, _, n4⟩ := rcM3_family_le_near_one hz0.le hz.2 y0
      have h1z_pos : 0 < 1 - z := sub_pos.mpr hz.2
      have hsz : 0 < √(1 - z) := Real.sqrt_pos.mpr h1z_pos
      have h1z2_cancel : (1 - z) ^ 2 * (√(1 - z) ^ 5)⁻¹ = (√(1 - z))⁻¹ := by
        have hs2 : √(1 - z) ^ 2 = 1 - z := Real.sq_sqrt h1z_pos.le
        have hs4 : √(1 - z) ^ 4 = (1 - z) ^ 2 := by
          calc √(1 - z) ^ 4 = (√(1 - z) ^ 2) ^ 2 := by ring
            _ = (1 - z) ^ 2 := by rw [hs2]
        rw [← hs4]; field_simp [hsz.ne']
      rw [abs_mul, h6w]
      have hm := mul_le_mul
        (by linarith : 3 * |2 * z ^ 5 * rcW k l z| ≤ 6000000 * (1 - z) ^ 2) n4
        (abs_nonneg _) (by positivity)
      have hsimp : (6000000 * (1 - z) ^ 2) * (26 * (√(1 - z) ^ 5)⁻¹)
          = 156000000 * (√(1 - z))⁻¹ := by
        calc (6000000 * (1 - z) ^ 2) * (26 * (√(1 - z) ^ 5)⁻¹)
            = 156000000 * ((1 - z) ^ 2 * (√(1 - z) ^ 5)⁻¹) := by ring
          _ = 156000000 * (√(1 - z))⁻¹ := by rw [h1z2_cancel]
      rw [hsimp] at hm
      have hnn1 : 0 ≤ (√(1 - z))⁻¹ * y0 ^ 6 := by positivity
      have hnn2 : 0 ≤ (√(1 - z))⁻¹ := by positivity
      have hnn3 : 0 ≤ 1 + y0 ^ 6 := by positivity
      linarith only [hm, hnn1, hnn2, hnn3]
  refine ⟨?_, hbd⟩
  have hmaj : Integrable (fun z : ℝ ↦ (200000000 * (1 + y0 ^ 6)) * (1 + (√(1 - z))⁻¹))
      (volume.restrict (Ioo 0 1)) := by
    have h := integrableOn_z_majorant.const_mul (200000000 * (1 + y0 ^ 6))
    rwa [← Measure.restrict_congr_set Ioo_ae_eq_Ioc] at h
  unfold IntegrableOn
  rw [← Measure.restrict_congr_set Ioo_ae_eq_Ioc]
  refine hmaj.mono'
    (Measurable.aestronglyMeasurable (by unfold rcW rcM3_yyyy; fun_prop)) ?_
  filter_upwards [ae_restrict_mem measurableSet_Ioo] with z hz
  rw [Real.norm_eq_abs]
  exact hbd z hz

private lemma step3_B_fn {k l : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8) (y : ℝ) :
    -(rcC / 2) * (∫ z in (0 : ℝ)..1,
        6 * z ^ 5 * rcW k l z * (rcM3_yyyy z y - rcM3_yyyy z 0))
      = (rcC / 2) * ∫ z in (0 : ℝ)..1,
          (rcKz5 k l z / √(1 - z ^ 6))
            * (1 - Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))) := by
  let Bfn : ℝ → ℝ := fun z ↦ -(rcC / 2) * (rcPsi k l z * rcUyR z y - rcPsiR k l z * rcUy z y)
  let fOrig : ℝ → ℝ := fun z ↦
    -(rcC / 2) * (6 * z ^ 5 * rcW k l z * (rcM3_yyyy z y - rcM3_yyyy z 0))
  let fMix : ℝ → ℝ := fun z ↦
    (rcC / 2) * ((rcKz5 k l z / √(1 - z ^ 6))
      * (1 - Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))))
  have hdB : ∀ z ∈ Ioo (0 : ℝ) 1, HasDerivAt Bfn (fOrig z - fMix z) z := by
    intro z hz
    have hp : 0 < 1 - z ^ 6 := one_sub_z6_pos hz.1.le hz.2
    have hs : 0 < √(1 - z ^ 6) := Real.sqrt_pos.mpr hp
    have hs2 : √(1 - z ^ 6) ^ 2 = 1 - z ^ 6 := Real.sq_sqrt hp.le
    obtain ⟨hm8, hrm8⟩ := hasDerivAt_hm_hrm (8 - l) hz.1 hz.2
    obtain ⟨hm14, hrm14⟩ := hasDerivAt_hm_hrm (14 - k) hz.1 hz.2
    obtain ⟨hm20, hrm20⟩ := hasDerivAt_hm_hrm 20 hz.1 hz.2
    obtain ⟨hduy, hduyr⟩ := hasDerivAt_rcUy hz.1 hz.2 y
    set al : ℝ := (k : ℝ) / 3
    set be : ℝ := (l : ℝ) / 3
    set d : ℝ := be + 2 - al
    have hdPsi : HasDerivAt (rcPsi k l) ((6 * z ^ 5 / (1 - z ^ 6) ^ 2) * rcPsiR k l z) z := by
      unfold rcPsi rcPsiR
      have h1 := ((hm8.fun_sub hm20).div_const (be + 4)).fun_sub
        ((hm14.fun_sub hm20).div_const (al + 2))
      exact (h1.const_mul (4 / d)).congr_deriv (by dsimp only [al, be, d]; ring)
    have hdPsiR : HasDerivAt (rcPsiR k l)
        ((1 - z ^ 6) / z ^ 9 * rcKz5 k l z) z := by
      unfold rcPsiR
      have h1 := ((hrm8.fun_sub hrm20).div_const (be + 4)).fun_sub
        ((hrm14.fun_sub hrm20).div_const (al + 2))
      refine (h1.const_mul (4 / d)).congr_deriv ?_
      rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl
      all_goals
        dsimp only [al, be, d]
        simp only [rcKz5]
        norm_num
        field_simp [hz.1.ne', hp.ne']
        ring
    have hwr := ((hdPsi.fun_mul hduyr).fun_sub (hdPsiR.fun_mul hduy)).const_mul (-(rcC / 2))
    refine hwr.congr_deriv ?_
    dsimp only [fOrig, fMix]
    simp only [rcUy]
    have hPsi_W : rcPsi k l z * ((3 / 2 : ℝ) * ((1 - z ^ 6) / z ^ 10))
        = 6 * z ^ 5 * rcW k l z := by
      (rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl <;>
        unfold rcPsi hmScaled rcW <;> norm_num <;> field_simp [hz.1.ne', hp.ne']) <;> ring
    have hs_cancel : ((1 - z ^ 6) / z ^ 9 * rcKz5 k l z) * (z ^ 9 / √(1 - z ^ 6) ^ 3)
        = rcKz5 k l z / √(1 - z ^ 6) := by
      field_simp [hz.1.ne', hs.ne']; rw [hs2]; ring
    calc
      -(rcC / 2) * ((6 * z ^ 5 / (1 - z ^ 6) ^ 2 * rcPsiR k l z * rcUyR z y
          + rcPsi k l z * ((3 / 2 : ℝ) * ((1 - z ^ 6) / z ^ 10)
              * (rcM3_yyyy z y - rcM3_yyyy z 0)))
        - ((1 - z ^ 6) / z ^ 9 * rcKz5 k l z * (z ^ 9 / √(1 - z ^ 6) ^ 3
              * (Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))) - 1))
            + rcPsiR k l z * (6 * z ^ 5 / (1 - z ^ 6) ^ 2 * rcUyR z y)))
        = -(rcC / 2) * ((rcPsi k l z * ((3 / 2 : ℝ) * ((1 - z ^ 6) / z ^ 10)))
            * (rcM3_yyyy z y - rcM3_yyyy z 0))
          + (rcC / 2) * ((((1 - z ^ 6) / z ^ 9 * rcKz5 k l z) * (z ^ 9 / √(1 - z ^ 6) ^ 3))
              * (Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))) - 1)) := by ring
      _ = -(rcC / 2) * (6 * z ^ 5 * rcW k l z * (rcM3_yyyy z y - rcM3_yyyy z 0))
          - (rcC / 2) * ((rcKz5 k l z / √(1 - z ^ 6))
              * (1 - Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))))) := by
        rw [hPsi_W, hs_cancel]; ring
  have hi_orig_y : ∀ y0 : ℝ, IntervalIntegrable
      (fun z ↦ 6 * z ^ 5 * rcW k l z * rcM3_yyyy z y0) volume 0 1 := fun y0 ↦
    (intervalIntegrable_iff_integrableOn_Ioc_of_le zero_le_one).mpr
      (integrableOn_rcW_rcM3_yyyy hk hl y0).1
  have hiOrig : IntervalIntegrable fOrig volume 0 1 := by
    have hsub := (hi_orig_y y).sub (hi_orig_y 0)
    refine (hsub.const_mul (-(rcC / 2))).congr fun z _ ↦ ?_
    dsimp only [fOrig]; ring
  have hiMix : IntervalIntegrable fMix volume 0 1 := by
    rcases hl with rfl | rfl | rfl | rfl | rfl
    · have h1 := intervalIntegrable_rcGklTilde_low hk (Or.inl rfl) 0 le_rfl zero_le_one le_rfl
      have h2 := intervalIntegrable_rcGklTilde_low hk (Or.inl rfl) y le_rfl zero_le_one le_rfl
      refine ((h1.sub h2).const_mul (rcC / 2)).congr fun z _ ↦ ?_
      dsimp only [fMix]
      simp only [zero_pow (by decide : 2 ≠ 0), mul_zero, zero_div, neg_zero, Real.exp_zero,
        mul_one]
      ring
    · have h1 := intervalIntegrable_rcGklTilde_low hk (Or.inr (Or.inl rfl)) 0
        le_rfl zero_le_one le_rfl
      have h2 := intervalIntegrable_rcGklTilde_low hk (Or.inr (Or.inl rfl)) y
        le_rfl zero_le_one le_rfl
      refine ((h1.sub h2).const_mul (rcC / 2)).congr fun z _ ↦ ?_
      dsimp only [fMix]
      simp only [zero_pow (by decide : 2 ≠ 0), mul_zero, zero_div, neg_zero, Real.exp_zero,
        mul_one]
      ring
    · have h1 := intervalIntegrable_rcGklTilde_low hk (Or.inr (Or.inr rfl)) 0
        le_rfl zero_le_one le_rfl
      have h2 := intervalIntegrable_rcGklTilde_low hk (Or.inr (Or.inr rfl)) y
        le_rfl zero_le_one le_rfl
      refine ((h1.sub h2).const_mul (rcC / 2)).congr fun z _ ↦ ?_
      dsimp only [fMix]
      simp only [zero_pow (by decide : 2 ≠ 0), mul_zero, zero_div, neg_zero, Real.exp_zero,
        mul_one]
      ring
    · exact (intervalIntegrable_rcGklTilde_high hk (Or.inl rfl) y
        le_rfl zero_le_one le_rfl).const_mul (rcC / 2)
    · exact (intervalIntegrable_rcGklTilde_high hk (Or.inr rfl) y
        le_rfl zero_le_one le_rfl).const_mul (rcC / 2)
  have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt_of_tendsto zero_lt_one
    (f := Bfn) (f' := fun z ↦ fOrig z - fMix z) (fa := 0) (fb := 0) hdB (hiOrig.sub hiMix)
    (by
      refine Metric.tendsto_nhds.mpr fun ε hε ↦ ?_
      have hc : Tendsto (fun z : ℝ ↦ (rcC / 2) * (480 * z ^ 4 * y ^ 2)) (𝓝[>] 0) (𝓝 0) := by
        have hcont : Continuous (fun z : ℝ ↦ (rcC / 2) * (480 * z ^ 4 * y ^ 2)) := by fun_prop
        have ht := (hcont.tendsto 0).mono_left (nhdsWithin_le_nhds (s := Ioi 0))
        simp only [zero_pow (by decide : 4 ≠ 0), mul_zero, zero_mul] at ht
        exact ht
      filter_upwards [Ioo_mem_nhdsGT (by norm_num : (0 : ℝ) < 1 / 2),
        (tendsto_order.mp hc).2 ε hε] with z hz hlt
      have hz0 : 0 < z := hz.1
      obtain ⟨hp0, _⟩ := rcPsi_bounds hk hl hz0 (hz.2.trans (by norm_num))
      obtain ⟨hpsi_le, hpsir_le⟩ := hp0 hz.2.le
      obtain ⟨hu0, _, _⟩ := rcUy_bounds hz0.le (hz.2.trans (by norm_num)) y
      obtain ⟨huy_le, huyr_le⟩ := hu0 hz.2.le
      rw [Real.dist_eq, sub_zero]
      dsimp only [Bfn]
      rw [abs_mul, abs_neg, abs_of_pos (half_pos rcC_pos)]
      have hab := abs_sub_le_add (rcPsi k l z * rcUyR z y) (rcPsiR k l z * rcUy z y)
      rw [abs_mul, abs_mul] at hab
      have m1 := mul_le_mul hpsi_le huyr_le (abs_nonneg _) (by positivity)
      have m2 := mul_le_mul hpsir_le huy_le (abs_nonneg _) (by positivity)
      have s1 : (40 / z ^ 5) * (8 * z ^ 9 * y ^ 2) = 320 * z ^ 4 * y ^ 2 := by
        field_simp [hz0.ne']; ring
      have s2 : (40 / z ^ 11) * (4 * z ^ 15 * y ^ 2) = 160 * z ^ 4 * y ^ 2 := by
        field_simp [hz0.ne']; ring
      rw [s1] at m1; rw [s2] at m2
      exact (mul_le_mul_of_nonneg_left (hab.trans (add_le_add m1 m2) |>.trans_eq (by ring))
        (half_pos rcC_pos).le).trans_lt hlt)
    (by
      refine Metric.tendsto_nhds.mpr fun ε hε ↦ ?_
      have hc : Tendsto (fun z : ℝ ↦ (rcC / 2) * (250000000 * √(1 - z))) (𝓝[<] 1) (𝓝 0) := by
        have hcont : Continuous (fun z : ℝ ↦ (rcC / 2) * (250000000 * √(1 - z))) := by fun_prop
        have ht := (hcont.tendsto 1).mono_left (nhdsWithin_le_nhds (s := Iio 1))
        simp only [sub_self, Real.sqrt_zero, mul_zero] at ht
        exact ht
      filter_upwards [Ioo_mem_nhdsLT (by norm_num : (1 / 2 : ℝ) < 1),
        (tendsto_order.mp hc).2 ε hε] with z hz hlt
      have hz0 : 0 < z := by linarith [hz.1]
      have h1z_pos : 0 < 1 - z := sub_pos.mpr hz.2
      obtain ⟨_, hp1⟩ := rcPsi_bounds hk hl hz0 hz.2
      obtain ⟨hpsi_le, hpsir_le⟩ := hp1 hz.1.le
      obtain ⟨_, huy_le, huyr_le⟩ := rcUy_bounds hz0.le hz.2 y
      rw [Real.dist_eq, sub_zero]
      dsimp only [Bfn]
      rw [abs_mul, abs_neg, abs_of_pos (half_pos rcC_pos)]
      have hab := abs_sub_le_add (rcPsi k l z * rcUyR z y) (rcPsiR k l z * rcUy z y)
      rw [abs_mul, abs_mul] at hab
      have hsz : 0 < √(1 - z) := Real.sqrt_pos.mpr h1z_pos
      have hs2 : √(1 - z) ^ 2 = 1 - z := Real.sq_sqrt h1z_pos.le
      have hs4 : √(1 - z) ^ 4 = (1 - z) ^ 2 := by
        calc √(1 - z) ^ 4 = (√(1 - z) ^ 2) ^ 2 := by ring
          _ = (1 - z) ^ 2 := by rw [hs2]
      have m1 := mul_le_mul hpsi_le huyr_le (abs_nonneg _) (by positivity)
      have m2 := mul_le_mul hpsir_le huy_le (abs_nonneg _) (by positivity)
      have s1 : (50000000 * (1 - z)) * (4 * (√(1 - z))⁻¹) = 200000000 * √(1 - z) := by
        field_simp [hsz.ne']; rw [hs2]; ring
      have s2 : (50000000 * (1 - z) ^ 2) * (√(1 - z) ^ 3)⁻¹ = 50000000 * √(1 - z) := by
        field_simp [hsz.ne']; rw [hs4]
      rw [s1] at m1; rw [s2] at m2
      exact (mul_le_mul_of_nonneg_left (hab.trans (add_le_add m1 m2) |>.trans_eq (by ring))
        (half_pos rcC_pos).le).trans_lt hlt)
  rw [intervalIntegral.integral_sub hiOrig hiMix, sub_zero] at hftc
  have hOrig_eq : ∫ z in (0 : ℝ)..1, fOrig z
      = -(rcC / 2) * ∫ z in (0 : ℝ)..1,
          6 * z ^ 5 * rcW k l z * (rcM3_yyyy z y - rcM3_yyyy z 0) := by
    dsimp only [fOrig]; exact intervalIntegral.integral_const_mul _ _
  have hMix_eq : ∫ z in (0 : ℝ)..1, fMix z
      = (rcC / 2) * ∫ z in (0 : ℝ)..1,
          (rcKz5 k l z / √(1 - z ^ 6))
            * (1 - Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))) := by
    dsimp only [fMix]; exact intervalIntegral.integral_const_mul _ _
  linarith

private lemma rcPsi_le_near_zero_low {k l : ℕ} (hk : k = 2 ∨ k = 4) (hl : l = 0 ∨ l = 2 ∨ l = 4)
    {z : ℝ} (hz0 : 0 < z) (hh : z ≤ 1 / 2) :
    |rcPsi k l z| ≤ 40 / z ∧ |rcPsiR k l z| ≤ 40 / z ^ 7 := by
  have hz_le1 : z ≤ 1 := hh.trans (by norm_num)
  have h1w_ge : (63 / 64 : ℝ) ≤ 1 - z ^ 6 := by
    have : z ^ 6 ≤ 1 / 64 := (pow_le_pow_left₀ hz0.le hh 6).trans_eq (by norm_num)
    linarith
  have h1w_pos : 0 < 1 - z ^ 6 := by linarith
  set al : ℝ := (k : ℝ) / 3
  set be : ℝ := (l : ℝ) / 3
  set d : ℝ := be + 2 - al
  have hd_ge : (2 / 3 : ℝ) ≤ d := by
    rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl <;>
      (dsimp only [d, al, be]; norm_num)
  have h4d_le : 4 / d ≤ 6 := by rw [div_le_iff₀ (by linarith)]; linarith
  have h4d_pos : 0 < 4 / d := div_pos (by norm_num) (by linarith)
  have hbe4_ge : 4 ≤ be + 4 := by
    dsimp only [be]; linarith [show (0 : ℝ) ≤ (l : ℝ) / 3 by positivity]
  have hbe4_pos : 0 < be + 4 := by linarith
  have hal2_ge : (8 / 3 : ℝ) ≤ al + 2 := by
    rcases hk with rfl | rfl <;> (dsimp only [al]; norm_num)
  have hal2_pos : 0 < al + 2 := by linarith
  have hhm : ∀ n : ℕ, 4 ≤ n → |hmScaled n z| ≤ 2 / z := fun n hn ↦ by
    unfold hmScaled
    rw [abs_div, abs_of_pos (pow_pos hz0 n), abs_of_pos (mul_pos (pow_pos hz0 5) h1w_pos),
      div_le_div_iff₀ (mul_pos (pow_pos hz0 5) h1w_pos) hz0]
    have hzn : z ^ n ≤ z ^ 4 := pow_le_pow_of_le_one hz0.le hz_le1 hn
    have hz5 : z ^ 4 * z = z ^ 5 := by ring
    have hm1 := mul_le_mul_of_nonneg_right hzn hz0.le
    rw [hz5] at hm1
    have hm2 := mul_le_mul_of_nonneg_left h1w_ge (pow_nonneg hz0.le 5)
    linarith only [hm1, hm2, pow_nonneg hz0.le 5]
  have hhrm : ∀ n : ℕ, 4 ≤ n → n ≤ 20 → |hrmScaled n z| ≤ 4 / z ^ 7 := fun n hn4 hn20 ↦ by
    unfold hrmScaled
    rw [abs_div, abs_mul, abs_of_pos (pow_pos hz0 n), abs_of_pos (pow_pos hz0 11),
      div_le_div_iff₀ (pow_pos hz0 11) (pow_pos hz0 7)]
    have hzn : z ^ n ≤ z ^ 4 := pow_le_pow_of_le_one hz0.le hz_le1 hn4
    have hnr : (n : ℝ) ≤ 20 := by exact_mod_cast hn20
    have hn_nn : (0 : ℝ) ≤ n := Nat.cast_nonneg n
    have hz6 : 0 ≤ z ^ 6 ∧ z ^ 6 ≤ 1 := ⟨pow_nonneg hz0.le 6, pow_le_one₀ hz0.le hz_le1⟩
    have hc : |(((n : ℝ) - 5) / 6) * (1 - z ^ 6) + z ^ 6| ≤ 4 := by
      rw [abs_le]
      have h1 : 0 ≤ 1 - z ^ 6 ∧ 1 - z ^ 6 ≤ 1 := ⟨by linarith, by linarith⟩
      have c_lo : -1 ≤ ((n : ℝ) - 5) / 6 := by linarith
      have c_hi : ((n : ℝ) - 5) / 6 ≤ 3 := by linarith
      have m_lo := mul_le_mul_of_nonneg_right c_lo h1.1
      have m_hi := mul_le_mul_of_nonneg_right c_hi h1.1
      constructor <;> linarith
    have hm := mul_le_mul hzn hc (abs_nonneg _) (pow_nonneg hz0.le 4)
    have hm2 := mul_le_mul_of_nonneg_right hm (pow_nonneg hz0.le 7)
    linarith [show z ^ 4 * 4 * z ^ 7 = 4 * z ^ 11 by ring]
  have h8l_4 : 4 ≤ 8 - l ∧ 8 - l ≤ 20 := by rcases hl with rfl | rfl | rfl <;> decide
  have h14k_4 : 4 ≤ 14 - k ∧ 14 - k ≤ 20 := by rcases hk with rfl | rfl <;> decide
  constructor
  · unfold rcPsi; dsimp only [al, be, d]
    rw [abs_mul, abs_of_pos h4d_pos]
    have a1 := hhm (8 - l) h8l_4.1
    have a2 := hhm (14 - k) h14k_4.1
    have a3 := hhm 20 (by decide)
    have q1 : |(hmScaled (8 - l) z - hmScaled 20 z) / (be + 4)| ≤ 1 / z := by
      rw [abs_div, abs_of_pos hbe4_pos, div_le_iff₀ hbe4_pos]
      have hab := (abs_sub_le_add _ _).trans (add_le_add a1 a3)
      have hrhs := mul_le_mul_of_nonneg_left hbe4_ge (div_nonneg zero_le_one hz0.le)
      linarith [show (2 / z + 2 / z) = 4 * (1 / z) by ring,
        show (1 / z) * 4 = 4 * (1 / z) by ring]
    have q2 : |(hmScaled (14 - k) z - hmScaled 20 z) / (al + 2)| ≤ 2 / z := by
      rw [abs_div, abs_of_pos hal2_pos, div_le_iff₀ hal2_pos]
      have hab := (abs_sub_le_add _ _).trans (add_le_add a2 a3)
      have hrhs := mul_le_mul_of_nonneg_left hal2_ge (by positivity : (0 : ℝ) ≤ 2 / z)
      linarith [show (2 / z + 2 / z) = 2 * (2 / z) by ring, div_nonneg zero_le_two hz0.le]
    have hsub := (abs_sub_le_add _ _).trans (add_le_add q1 q2)
    have hm := mul_le_mul h4d_le hsub (abs_nonneg _) (by norm_num)
    linarith [show 6 * (1 / z + 2 / z) = 18 * (1 / z) by ring,
      show 40 / z = 40 * (1 / z) by ring, div_nonneg zero_le_one hz0.le]
  · unfold rcPsiR; dsimp only [al, be, d]
    rw [abs_mul, abs_of_pos h4d_pos]
    have a1 := hhrm (8 - l) h8l_4.1 h8l_4.2
    have a2 := hhrm (14 - k) h14k_4.1 h14k_4.2
    have a3 := hhrm 20 (by decide) le_rfl
    have q1 : |(hrmScaled (8 - l) z - hrmScaled 20 z) / (be + 4)| ≤ 2 / z ^ 7 := by
      rw [abs_div, abs_of_pos hbe4_pos, div_le_iff₀ hbe4_pos]
      have hab := (abs_sub_le_add _ _).trans (add_le_add a1 a3)
      have hrhs := mul_le_mul_of_nonneg_left hbe4_ge (by positivity : (0 : ℝ) ≤ 2 / z ^ 7)
      linarith [show 4 / z ^ 7 + 4 / z ^ 7 = 4 * (2 / z ^ 7) by ring,
        show (2 / z ^ 7) * 4 = 4 * (2 / z ^ 7) by ring]
    have q2 : |(hrmScaled (14 - k) z - hrmScaled 20 z) / (al + 2)| ≤ 3 / z ^ 7 := by
      rw [abs_div, abs_of_pos hal2_pos, div_le_iff₀ hal2_pos]
      have hab := (abs_sub_le_add _ _).trans (add_le_add a2 a3)
      have hrhs := mul_le_mul_of_nonneg_left hal2_ge (by positivity : (0 : ℝ) ≤ 3 / z ^ 7)
      linarith [show 4 / z ^ 7 + 4 / z ^ 7 = (8 / 3) * (3 / z ^ 7) by ring,
        show (3 / z ^ 7) * (8 / 3) = (8 / 3) * (3 / z ^ 7) by ring]
    have hsub := (abs_sub_le_add _ _).trans (add_le_add q1 q2)
    have hm := mul_le_mul h4d_le hsub (abs_nonneg _) (by norm_num)
    linarith [show 6 * (2 / z ^ 7 + 3 / z ^ 7) = 30 * (1 / z ^ 7) by ring,
      show 40 / z ^ 7 = 40 * (1 / z ^ 7) by ring,
      div_nonneg zero_le_one (pow_nonneg hz0.le 7)]

/-- Pure-`z` Wronskian evaluation of `g_{k,l}(0)` for `l ∈ {0, 2, 4}`. -/
private lemma step3_P0 {k l : ℕ} (hk : k = 2 ∨ k = 4) (hl : l = 0 ∨ l = 2 ∨ l = 4) :
    -(rcC / 2) * (∫ z in (0 : ℝ)..1, 6 * z ^ 5 * rcW k l z * rcM3_yyyy z 0)
      = 9 * rcC / (2 * (6 - (l : ℝ)) * (12 - (k : ℝ)))
        - (rcC / 2) * ∫ z in (0 : ℝ)..1, rcKz5 k l z / √(1 - z ^ 6) := by
  let al : ℝ := (k : ℝ) / 3
  let be : ℝ := (l : ℝ) / 3
  let d : ℝ := be + 2 - al
  let Qpoly : ℝ → ℝ := fun z ↦
    (3 * rcC / 2) * (6 / d) *
      (((z ^ (6 - l) / ((6 - l : ℕ) : ℝ) - z ^ 18 / 18) / (be + 4))
        - ((z ^ (12 - k) / ((12 - k : ℕ) : ℝ) - z ^ 18 / 18) / (al + 2)))
  let u0 : ℝ → ℝ := fun z ↦ -(z ^ 9 / √(1 - z ^ 6) ^ 3)
  let u0R : ℝ → ℝ := fun z ↦ -((3 / 2 : ℝ) * (z ^ 3 / √(1 - z ^ 6)))
  let P0 : ℝ → ℝ := fun z ↦ Qpoly z + (rcC / 2) * (rcPsi k l z * u0R z - rcPsiR k l z * u0 z)
  let f0 : ℝ → ℝ := fun z ↦
    -(rcC / 2) * (6 * z ^ 5 * rcW k l z * rcM3_yyyy z 0)
      + (rcC / 2) * (rcKz5 k l z / √(1 - z ^ 6))
  have hdP0 : ∀ z ∈ Ioo (0 : ℝ) 1, HasDerivAt P0 (f0 z) z := by
    intro z hz
    have hz0 : 0 < z := hz.1
    have hp : 0 < 1 - z ^ 6 := one_sub_z6_pos hz0.le hz.2
    have hs : 0 < √(1 - z ^ 6) := Real.sqrt_pos.mpr hp
    have hs2 : √(1 - z ^ 6) ^ 2 = 1 - z ^ 6 := Real.sq_sqrt hp.le
    obtain ⟨hs3, hs4, _, _, _, _⟩ := sqrt_z6_pows hs2
    obtain ⟨hm8, hrm8⟩ := hasDerivAt_hm_hrm (8 - l) hz0 hz.2
    obtain ⟨hm14, hrm14⟩ := hasDerivAt_hm_hrm (14 - k) hz0 hz.2
    obtain ⟨hm20, hrm20⟩ := hasDerivAt_hm_hrm 20 hz0 hz.2
    have hs_d := hasDerivAt_sqrt_one_sub_z6 hz0.le hz.2
    have hs3_d : HasDerivAt (fun t : ℝ ↦ √(1 - t ^ 6) ^ 3)
        (-(9 * z ^ 5 * √(1 - z ^ 6))) z :=
      (hs_d.fun_pow 3).congr_deriv (by push_cast; field_simp [hs.ne']; ring)
    have hdu0 : HasDerivAt u0 ((6 * z ^ 5 / (1 - z ^ 6) ^ 2) * u0R z) z := by
      unfold u0 u0R
      refine (((hasDerivAt_pow 9 z).fun_div hs3_d (pow_pos hs 3).ne').fun_neg).congr_deriv ?_
      push_cast; field_simp [hs.ne', hp.ne']
      rw [hs4, hs2]
      ring
    have hdu0R : HasDerivAt u0R (-(9 / 2 : ℝ) * z ^ 2 / √(1 - z ^ 6) ^ 3) z := by
      unfold u0R
      refine ((((hasDerivAt_pow 3 z).fun_div hs_d hs.ne').const_mul
        (3 / 2)).fun_neg).congr_deriv ?_
      push_cast
      rw [hs2, hs3]
      field_simp [hs.ne', hp.ne']
      rw [hs2]
      ring
    have hdQ : HasDerivAt Qpoly ((3 * rcC / 2) * (6 * z ^ 17 * rcW k l z)) z := by
      unfold Qpoly
      have h1 := (((hasDerivAt_pow (6 - l) z).div_const ((6 - l : ℕ) : ℝ)).fun_sub
        ((hasDerivAt_pow 18 z).div_const 18)).div_const (be + 4)
      have h2 := (((hasDerivAt_pow (12 - k) z).div_const ((12 - k : ℕ) : ℝ)).fun_sub
        ((hasDerivAt_pow 18 z).div_const 18)).div_const (al + 2)
      refine ((h1.fun_sub h2).const_mul ((3 * rcC / 2) * (6 / d))).congr_deriv ?_
      rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl
      all_goals
        dsimp only [al, be, d]
        simp only [rcW]
        norm_num
        field_simp [hz0.ne']; ring
    have hdPsi : HasDerivAt (rcPsi k l) ((6 * z ^ 5 / (1 - z ^ 6) ^ 2) * rcPsiR k l z) z := by
      unfold rcPsi rcPsiR
      have h1 := ((hm8.fun_sub hm20).div_const (be + 4)).fun_sub
        ((hm14.fun_sub hm20).div_const (al + 2))
      exact (h1.const_mul (4 / d)).congr_deriv (by dsimp only [al, be, d]; ring)
    have hdPsiR : HasDerivAt (rcPsiR k l) ((1 - z ^ 6) / z ^ 9 * rcKz5 k l z) z := by
      unfold rcPsiR
      have h1 := ((hrm8.fun_sub hrm20).div_const (be + 4)).fun_sub
        ((hrm14.fun_sub hrm20).div_const (al + 2))
      refine (h1.const_mul (4 / d)).congr_deriv ?_
      rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl
      all_goals
        dsimp only [al, be, d]; simp only [rcKz5]; norm_num; field_simp [hz0.ne', hp.ne']; ring
    refine (hdQ.fun_add
      (((hdPsi.fun_mul hdu0R).fun_sub (hdPsiR.fun_mul hdu0)).const_mul (rcC / 2))).congr_deriv ?_
    have hPsi_W0 : rcPsi k l z * ((3 / 2 : ℝ) * ((1 - z ^ 6) / z ^ 10))
        = 6 * z ^ 5 * rcW k l z := by
      (rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl <;>
        unfold rcPsi hmScaled rcW <;> norm_num <;> field_simp [hz0.ne', hp.ne']) <;> ring
    have hPsi_W : rcPsi k l z * (-(9 / 2 : ℝ) * z ^ 2 / √(1 - z ^ 6) ^ 3)
        = -(6 * z ^ 5 * rcW k l z * (3 * z ^ 12 / √(1 - z ^ 6) ^ 5)) := by
      have hf : -(9 / 2 : ℝ) * z ^ 2 / √(1 - z ^ 6) ^ 3
          = -(((3 / 2 : ℝ) * ((1 - z ^ 6) / z ^ 10)) * (3 * z ^ 12 / √(1 - z ^ 6) ^ 5)) := by
        field_simp [hz0.ne', hs.ne']; rw [hs2]; ring
      rw [hf, ← neg_mul_eq_mul_neg, ← mul_assoc, hPsi_W0]
    have hs_cancel : ((1 - z ^ 6) / z ^ 9 * rcKz5 k l z) * (-(z ^ 9 / √(1 - z ^ 6) ^ 3))
        = -(rcKz5 k l z / √(1 - z ^ 6)) := by
      field_simp [hz0.ne', hs.ne']; rw [hs2]; ring
    have hM3_0 : rcM3_yyyy z 0 = 3 * z ^ 12 / √(1 - z ^ 6) ^ 5 - 3 * z ^ 12 := by
      unfold rcM3_yyyy; simp; ring
    dsimp only [f0, u0]
    rw [hM3_0]
    calc
      (3 * rcC / 2) * (6 * z ^ 17 * rcW k l z)
        + (rcC / 2) * ((6 * z ^ 5 / (1 - z ^ 6) ^ 2 * rcPsiR k l z * u0R z
            + rcPsi k l z * (-(9 / 2 : ℝ) * z ^ 2 / √(1 - z ^ 6) ^ 3))
          - ((1 - z ^ 6) / z ^ 9 * rcKz5 k l z * -(z ^ 9 / √(1 - z ^ 6) ^ 3)
              + rcPsiR k l z * (6 * z ^ 5 / (1 - z ^ 6) ^ 2 * u0R z)))
        = (3 * rcC / 2) * (6 * z ^ 17 * rcW k l z)
          + (rcC / 2) * (rcPsi k l z * (-(9 / 2 : ℝ) * z ^ 2 / √(1 - z ^ 6) ^ 3))
          - (rcC / 2) * (((1 - z ^ 6) / z ^ 9 * rcKz5 k l z) * -(z ^ 9 / √(1 - z ^ 6) ^ 3)) := by
            ring
      _ = -(rcC / 2) * (6 * z ^ 5 * rcW k l z * (3 * z ^ 12 / √(1 - z ^ 6) ^ 5 - 3 * z ^ 12))
          + (rcC / 2) * (rcKz5 k l z / √(1 - z ^ 6)) := by
            rw [hPsi_W, hs_cancel]; ring
  have hl5_all : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8 := by
    rcases hl with rfl | rfl | rfl <;> simp
  have hi_orig0 : IntervalIntegrable
      (fun z ↦ 6 * z ^ 5 * rcW k l z * rcM3_yyyy z 0) volume 0 1 :=
    (intervalIntegrable_iff_integrableOn_Ioc_of_le zero_le_one).mpr
      (integrableOn_rcW_rcM3_yyyy hk hl5_all 0).1
  have hi_k0 : IntervalIntegrable (fun z ↦ rcKz5 k l z / √(1 - z ^ 6)) volume 0 1 := by
    simpa using intervalIntegrable_rcGklTilde_low hk hl 0 le_rfl zero_le_one le_rfl
  have hi_f0 : IntervalIntegrable f0 volume 0 1 :=
    (hi_orig0.const_mul (-(rcC / 2))).add (hi_k0.const_mul (rcC / 2))
  -- For `l ∈ {0, 2, 4}`, `P0` tends to `0` at `0+` and `9*rcC / (2*(6-l)*(12-k))` at `1-`.
  have hQ0 : Qpoly 0 = 0 := by
    rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl <;>
      (dsimp only [Qpoly]; simp)
  have hQ1 : Qpoly 1 = 9 * rcC / (2 * (6 - (l : ℝ)) * (12 - (k : ℝ))) := by
    rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl <;>
      (dsimp only [Qpoly, al, be, d]; norm_num; ring)
  have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt_of_tendsto zero_lt_one
    (f := P0) (f' := f0) (fa := 0) (fb := 9 * rcC / (2 * (6 - (l : ℝ)) * (12 - (k : ℝ))))
    hdP0 hi_f0
    (by
      have hQ_t : Tendsto Qpoly (𝓝[>] 0) (𝓝 0) := by
        have hc : Continuous Qpoly := by unfold Qpoly; fun_prop
        have ht := (hc.tendsto 0).mono_left (nhdsWithin_le_nhds (s := Ioi 0))
        rwa [hQ0] at ht
      have hW_t : Tendsto (fun z : ℝ ↦ (rcC / 2) * (rcPsi k l z * u0R z - rcPsiR k l z * u0 z))
          (𝓝[>] 0) (𝓝 0) := by
        refine Metric.tendsto_nhds.mpr fun ε hε ↦ ?_
        have hc : Tendsto (fun z : ℝ ↦ (rcC / 2) * (500 * z ^ 2)) (𝓝[>] 0) (𝓝 0) := by
          have hcont : Continuous (fun z : ℝ ↦ (rcC / 2) * (500 * z ^ 2)) := by fun_prop
          have ht := (hcont.tendsto 0).mono_left (nhdsWithin_le_nhds (s := Ioi 0))
          simp only [zero_pow (by decide : 2 ≠ 0), mul_zero] at ht
          exact ht
        filter_upwards [Ioo_mem_nhdsGT (by norm_num : (0 : ℝ) < 1 / 2),
          (tendsto_order.mp hc).2 ε hε] with z hz hlt
        have hz0 : 0 < z := hz.1
        have hp : 0 < 1 - z ^ 6 := one_sub_z6_pos hz0.le (hz.2.trans (by norm_num))
        have h1w_ge : (63 / 64 : ℝ) ≤ 1 - z ^ 6 := by
          have : z ^ 6 ≤ 1 / 64 := (pow_le_pow_left₀ hz0.le hz.2.le 6).trans_eq (by norm_num)
          linarith
        have hs_ge : (1 / 2 : ℝ) ≤ √(1 - z ^ 6) := by
          rw [← Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 1 / 2)]
          exact Real.sqrt_le_sqrt (by linarith)
        have hs_pos : 0 < √(1 - z ^ 6) := Real.sqrt_pos.mpr hp
        obtain ⟨hpsi_z, hpsir_z⟩ := rcPsi_le_near_zero_low hk hl hz0 hz.2.le
        have hu0_z : |u0 z| ≤ 8 * z ^ 9 := by
          unfold u0
          rw [abs_neg, abs_div, abs_of_pos (pow_pos hz0 9), abs_of_pos (pow_pos hs_pos 3),
            div_le_iff₀ (pow_pos hs_pos 3)]
          have hs3 : (1 / 8 : ℝ) ≤ √(1 - z ^ 6) ^ 3 := by
            calc (1 / 8 : ℝ) = (1 / 2) ^ 3 := by norm_num
              _ ≤ √(1 - z ^ 6) ^ 3 := pow_le_pow_left₀ (by norm_num) hs_ge 3
          have hm := mul_le_mul_of_nonneg_left hs3 (by positivity : (0 : ℝ) ≤ 8 * z ^ 9)
          linarith only [hm]
        have hu0r_z : |u0R z| ≤ 3 * z ^ 3 := by
          unfold u0R
          rw [abs_neg, abs_mul, abs_of_pos (a := (3 / 2 : ℝ)) (by norm_num), abs_div,
            abs_of_pos (pow_pos hz0 3), abs_of_pos hs_pos, mul_div_assoc',
            div_le_iff₀ hs_pos]
          have hm := mul_le_mul_of_nonneg_left hs_ge (by positivity : (0 : ℝ) ≤ 3 * z ^ 3)
          linarith only [hm]
        rw [Real.dist_eq, sub_zero, abs_mul, abs_of_pos (half_pos rcC_pos)]
        have hab := abs_sub_le_add (rcPsi k l z * u0R z) (rcPsiR k l z * u0 z)
        rw [abs_mul, abs_mul] at hab
        have m1 := mul_le_mul hpsi_z hu0r_z (abs_nonneg _) (by positivity)
        have m2 := mul_le_mul hpsir_z hu0_z (abs_nonneg _) (by positivity)
        have s1 : (40 / z) * (3 * z ^ 3) = 120 * z ^ 2 := by field_simp [hz0.ne']; ring
        have s2 : (40 / z ^ 7) * (8 * z ^ 9) = 320 * z ^ 2 := by field_simp [hz0.ne']; ring
        rw [s1] at m1; rw [s2] at m2
        have htot : |rcPsi k l z * u0R z - rcPsiR k l z * u0 z| ≤ 500 * z ^ 2 := by
          linarith only [hab, m1, m2, sq_nonneg z]
        exact (mul_le_mul_of_nonneg_left htot (half_pos rcC_pos).le).trans_lt hlt
      simpa [P0] using hQ_t.add hW_t)
    (by
      have hQ_t : Tendsto Qpoly (𝓝[<] 1)
          (𝓝 (9 * rcC / (2 * (6 - (l : ℝ)) * (12 - (k : ℝ))))) := by
        have hc : Continuous Qpoly := by unfold Qpoly; fun_prop
        have ht := (hc.tendsto 1).mono_left (nhdsWithin_le_nhds (s := Iio 1))
        rwa [hQ1] at ht
      have hW_t : Tendsto (fun z : ℝ ↦ (rcC / 2) * (rcPsi k l z * u0R z - rcPsiR k l z * u0 z))
          (𝓝[<] 1) (𝓝 0) := by
        refine Metric.tendsto_nhds.mpr fun ε hε ↦ ?_
        have hc : Tendsto (fun z : ℝ ↦ (rcC / 2) * (150000000 * √(1 - z))) (𝓝[<] 1) (𝓝 0) := by
          have hcont : Continuous (fun z : ℝ ↦ (rcC / 2) * (150000000 * √(1 - z))) := by fun_prop
          have ht := (hcont.tendsto 1).mono_left (nhdsWithin_le_nhds (s := Iio 1))
          simp only [sub_self, Real.sqrt_zero, mul_zero] at ht
          exact ht
        filter_upwards [Ioo_mem_nhdsLT (by norm_num : (1 / 2 : ℝ) < 1),
          (tendsto_order.mp hc).2 ε hε] with z hz hlt
        have hz0 : 0 < z := by linarith [hz.1]
        have h1z_pos : 0 < 1 - z := sub_pos.mpr hz.2
        obtain ⟨_, hp1⟩ := rcPsi_bounds hk hl5_all hz0 hz.2
        obtain ⟨hpsi_le, hpsir_le⟩ := hp1 hz.1.le
        have hp : 0 < 1 - z ^ 6 := one_sub_z6_pos hz0.le hz.2
        have hsz : 0 < √(1 - z) := Real.sqrt_pos.mpr h1z_pos
        have hsw : 0 < √(1 - z ^ 6) := Real.sqrt_pos.mpr hp
        have hs_le : √(1 - z) ≤ √(1 - z ^ 6) :=
          Real.sqrt_le_sqrt (one_sub_z_le_one_sub_z6 hz0.le hz.2.le)
        have hu0_1 : |u0 z| ≤ (√(1 - z) ^ 3)⁻¹ := by
          unfold u0
          rw [abs_neg, abs_div, abs_of_pos (pow_pos hz0 9),
            abs_of_pos (pow_pos hsw 3), div_eq_mul_inv]
          have hz9 : z ^ 9 ≤ 1 := pow_le_one₀ hz0.le hz.2.le
          have hinv3 : (√(1 - z ^ 6) ^ 3)⁻¹ ≤ (√(1 - z) ^ 3)⁻¹ :=
            inv_anti₀ (pow_pos hsz 3) (pow_le_pow_left₀ hsz.le hs_le 3)
          exact (mul_le_mul hz9 hinv3 (by positivity) zero_le_one).trans_eq (one_mul _)
        have hu0r_1 : |u0R z| ≤ 2 * (√(1 - z))⁻¹ := by
          unfold u0R
          rw [abs_neg, abs_mul, abs_of_pos (a := (3 / 2 : ℝ)) (by norm_num), abs_div,
            abs_of_pos (pow_pos hz0 3), abs_of_pos hsw, div_eq_mul_inv (z ^ 3)]
          have hz3 : z ^ 3 ≤ 1 := pow_le_one₀ hz0.le hz.2.le
          have hinv1 : (√(1 - z ^ 6))⁻¹ ≤ (√(1 - z))⁻¹ := inv_anti₀ hsz hs_le
          have hm := mul_le_mul hz3 hinv1 (by positivity) zero_le_one
          linarith only [hm, inv_nonneg.mpr hsz.le]
        rw [Real.dist_eq, sub_zero, abs_mul, abs_of_pos (half_pos rcC_pos)]
        have hab := abs_sub_le_add (rcPsi k l z * u0R z) (rcPsiR k l z * u0 z)
        rw [abs_mul, abs_mul] at hab
        have hs2 : √(1 - z) ^ 2 = 1 - z := Real.sq_sqrt h1z_pos.le
        have hs4 : √(1 - z) ^ 4 = (1 - z) ^ 2 := by
          calc √(1 - z) ^ 4 = (√(1 - z) ^ 2) ^ 2 := by ring
            _ = (1 - z) ^ 2 := by rw [hs2]
        have m1 := mul_le_mul hpsi_le hu0r_1 (abs_nonneg _) (by positivity)
        have m2 := mul_le_mul hpsir_le hu0_1 (abs_nonneg _) (by positivity)
        have s1 : (50000000 * (1 - z)) * (2 * (√(1 - z))⁻¹) = 100000000 * √(1 - z) := by
          field_simp [hsz.ne']; rw [hs2]; ring
        have s2 : (50000000 * (1 - z) ^ 2) * (√(1 - z) ^ 3)⁻¹ = 50000000 * √(1 - z) := by
          field_simp [hsz.ne']; rw [hs4]
        rw [s1] at m1; rw [s2] at m2
        exact (mul_le_mul_of_nonneg_left (hab.trans (add_le_add m1 m2) |>.trans_eq (by ring))
          (half_pos rcC_pos).le).trans_lt hlt
      simpa [P0] using hQ_t.add hW_t)
  rw [intervalIntegral.integral_add (hi_orig0.const_mul (-(rcC / 2)))
    (hi_k0.const_mul (rcC / 2)), sub_zero] at hftc
  have h1 : ∫ z in (0 : ℝ)..1, -(rcC / 2) * (6 * z ^ 5 * rcW k l z * rcM3_yyyy z 0)
      = -(rcC / 2) * ∫ z in (0 : ℝ)..1, 6 * z ^ 5 * rcW k l z * rcM3_yyyy z 0 :=
    intervalIntegral.integral_const_mul _ _
  have h2 : ∫ z in (0 : ℝ)..1, (rcC / 2) * (rcKz5 k l z / √(1 - z ^ 6))
      = (rcC / 2) * ∫ z in (0 : ℝ)..1, rcKz5 k l z / √(1 - z ^ 6) :=
    intervalIntegral.integral_const_mul _ _
  change (∫ z in (0 : ℝ)..1, -(rcC / 2) * (6 * z ^ 5 * rcW k l z * rcM3_yyyy z 0))
    + (∫ z in (0 : ℝ)..1, (rcC / 2) * (rcKz5 k l z / √(1 - z ^ 6))) = _ at hftc
  linarith

/-- Pointwise evaluation of `-(rcC / 2) * ∫_0^1 6 z⁵ W_{k,l}(z⁶) rcM3_yyyy(z, y) dz`. -/
private lemma step3_pointwise {k l : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8) (y : ℝ) :
    -(rcC / 2) * (∫ z in (0 : ℝ)..1, 6 * z ^ 5 * rcW k l z * rcM3_yyyy z y)
      = rcGklTilde k l y
        + (if l ≤ 4 then 0
            else -(rcC / 2) * ∫ z in (0 : ℝ)..1, 6 * z ^ 5 * rcW k l z * rcM3_yyyy z 0) := by
  have hi_orig_y : ∀ y0 : ℝ, IntervalIntegrable
      (fun z ↦ 6 * z ^ 5 * rcW k l z * rcM3_yyyy z y0) volume 0 1 := fun y0 ↦
    (intervalIntegrable_iff_integrableOn_Ioc_of_le zero_le_one).mpr
      (integrableOn_rcW_rcM3_yyyy hk hl y0).1
  have hB := step3_B_fn hk hl y
  have hsplit_orig : ∫ z in (0 : ℝ)..1,
        6 * z ^ 5 * rcW k l z * (rcM3_yyyy z y - rcM3_yyyy z 0)
      = (∫ z in (0 : ℝ)..1, 6 * z ^ 5 * rcW k l z * rcM3_yyyy z y)
        - (∫ z in (0 : ℝ)..1, 6 * z ^ 5 * rcW k l z * rcM3_yyyy z 0) := by
    rw [← intervalIntegral.integral_sub (hi_orig_y y) (hi_orig_y 0)]
    refine intervalIntegral.integral_congr fun z _ ↦ by ring
  rw [hsplit_orig] at hB
  rcases hl with rfl | rfl | rfl | rfl | rfl
  · have hP0 := step3_P0 hk (Or.inl rfl)
    have hi0 := intervalIntegrable_rcGklTilde_low hk (Or.inl rfl) 0 le_rfl zero_le_one le_rfl
    have hiy := intervalIntegrable_rcGklTilde_low hk (Or.inl rfl) y le_rfl zero_le_one le_rfl
    have hsub_mix : ∫ z in (0 : ℝ)..1,
          (rcKz5 k 0 z / √(1 - z ^ 6)) * (1 - Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))))
        = (∫ z in (0 : ℝ)..1, rcKz5 k 0 z / √(1 - z ^ 6))
          - (∫ z in (0 : ℝ)..1,
              (rcKz5 k 0 z / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))) := by
      have hi0' : IntervalIntegrable (fun z ↦ rcKz5 k 0 z / √(1 - z ^ 6)) volume 0 1 := by
        simpa using hi0
      rw [← intervalIntegral.integral_sub hi0' hiy]
      exact intervalIntegral.integral_congr fun z _ ↦ by ring
    unfold rcGklTilde; simp only [Nat.zero_le, ↓reduceIte, add_zero]
    rw [hsub_mix] at hB; linarith
  · have hP0 := step3_P0 hk (Or.inr (Or.inl rfl))
    have hi0 := intervalIntegrable_rcGklTilde_low hk (Or.inr (Or.inl rfl)) 0
      le_rfl zero_le_one le_rfl
    have hiy := intervalIntegrable_rcGklTilde_low hk (Or.inr (Or.inl rfl)) y
      le_rfl zero_le_one le_rfl
    have hsub_mix : ∫ z in (0 : ℝ)..1,
          (rcKz5 k 2 z / √(1 - z ^ 6)) * (1 - Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))))
        = (∫ z in (0 : ℝ)..1, rcKz5 k 2 z / √(1 - z ^ 6))
          - (∫ z in (0 : ℝ)..1,
              (rcKz5 k 2 z / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))) := by
      have hi0' : IntervalIntegrable (fun z ↦ rcKz5 k 2 z / √(1 - z ^ 6)) volume 0 1 := by
        simpa using hi0
      rw [← intervalIntegral.integral_sub hi0' hiy]
      exact intervalIntegral.integral_congr fun z _ ↦ by ring
    unfold rcGklTilde; simp only [show (2 : ℕ) ≤ 4 by decide, ↓reduceIte, add_zero]
    rw [hsub_mix] at hB; linarith
  · have hP0 := step3_P0 hk (Or.inr (Or.inr rfl))
    have hi0 := intervalIntegrable_rcGklTilde_low hk (Or.inr (Or.inr rfl)) 0
      le_rfl zero_le_one le_rfl
    have hiy := intervalIntegrable_rcGklTilde_low hk (Or.inr (Or.inr rfl)) y
      le_rfl zero_le_one le_rfl
    have hsub_mix : ∫ z in (0 : ℝ)..1,
          (rcKz5 k 4 z / √(1 - z ^ 6)) * (1 - Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6)))))
        = (∫ z in (0 : ℝ)..1, rcKz5 k 4 z / √(1 - z ^ 6))
          - (∫ z in (0 : ℝ)..1,
              (rcKz5 k 4 z / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * y ^ 2 / (2 * (1 - z ^ 6))))) := by
      have hi0' : IntervalIntegrable (fun z ↦ rcKz5 k 4 z / √(1 - z ^ 6)) volume 0 1 := by
        simpa using hi0
      rw [← intervalIntegral.integral_sub hi0' hiy]
      exact intervalIntegral.integral_congr fun z _ ↦ by ring
    unfold rcGklTilde; simp only [le_rfl, ↓reduceIte, add_zero]
    rw [hsub_mix] at hB; linarith
  · unfold rcGklTilde; simp only [show ¬ (6 : ℕ) ≤ 4 by decide, ↓reduceIte]; linarith
  · unfold rcGklTilde; simp only [show ¬ (8 : ℕ) ≤ 4 by decide, ↓reduceIte]; linarith

/-- Measurability of `rcGklTilde k l`. -/
theorem measurable_rcGklTilde (k l : ℕ) : Measurable (rcGklTilde k l) := by
  unfold rcGklTilde
  split_ifs
  · simp_rw [intervalIntegral.integral_of_le zero_le_one]
    have hm : StronglyMeasurable (fun p : ℝ × ℝ ↦
        (rcKz5 k l p.1 / √(1 - p.1 ^ 6))
          * Real.exp (-(p.1 ^ 6 * p.2 ^ 2 / (2 * (1 - p.1 ^ 6))))) := by
      unfold rcKz5; split_ifs <;> exact Measurable.stronglyMeasurable (by fun_prop)
    have hint := (hm.integral_prod_left' (μ := volume.restrict (Ioc 0 1))).measurable
    fun_prop
  · simp_rw [intervalIntegral.integral_of_le zero_le_one]
    have hm : StronglyMeasurable (fun p : ℝ × ℝ ↦
        (rcKz5 k l p.1 / √(1 - p.1 ^ 6))
          * (1 - Real.exp (-(p.1 ^ 6 * p.2 ^ 2 / (2 * (1 - p.1 ^ 6)))))) := by
      unfold rcKz5; split_ifs <;> exact Measurable.stronglyMeasurable (by fun_prop)
    have hint := (hm.integral_prod_left' (μ := volume.restrict (Ioc 0 1))).measurable
    fun_prop

/-- Integrability of `rcGklTilde k l (eval x F) * eval x P` against `stdGaussian d`. -/
theorem integrable_rcGklTilde_mul {d k l : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8)
    (F P : MvPolynomial (Fin d) ℝ) :
    Integrable (fun x ↦ rcGklTilde k l (eval x F) * eval x P) (stdGaussian d) := by
  have hm : AEStronglyMeasurable (fun x ↦ rcGklTilde k l (eval x F) * eval x P)
      (stdGaussian d) :=
    (((measurable_rcGklTilde k l).comp (continuous_eval F).measurable).mul
      (continuous_eval P).measurable).aestronglyMeasurable
  set C0 : ℝ := ∫ z in (0 : ℝ)..1, (1 + (√(1 - z))⁻¹)
  have hC0_nn : 0 ≤ C0 := intervalIntegral.integral_nonneg zero_le_one fun z _ ↦ by positivity
  have hgrow : ∀ y : ℝ, |rcGklTilde k l y|
      ≤ (rcC * 200000000 * C0) * (2 + y ^ 6) := fun y ↦ by
    have hpt := step3_pointwise hk hl y
    have hbd_int : ∀ y0 : ℝ, |∫ z in (0 : ℝ)..1, 6 * z ^ 5 * rcW k l z * rcM3_yyyy z y0|
        ≤ 200000000 * (1 + y0 ^ 6) * C0 := fun y0 ↦ by
      obtain ⟨hi_y0, hbd_y0⟩ := integrableOn_rcW_rcM3_yyyy hk hl y0
      rw [intervalIntegral.integral_of_le zero_le_one, ← Real.norm_eq_abs]
      refine (norm_integral_le_integral_norm _).trans ?_
      have hmaj : IntegrableOn (fun z : ℝ ↦ 200000000 * (1 + y0 ^ 6) * (1 + (√(1 - z))⁻¹))
          (Ioc 0 1) :=
        integrableOn_z_majorant.const_mul (200000000 * (1 + y0 ^ 6))
      have hle : ∫ z in Ioc (0 : ℝ) 1, ‖6 * z ^ 5 * rcW k l z * rcM3_yyyy z y0‖
          ≤ ∫ z in Ioc (0 : ℝ) 1, 200000000 * (1 + y0 ^ 6) * (1 + (√(1 - z))⁻¹) := by
        rw [← Measure.restrict_congr_set Ioo_ae_eq_Ioc]
        have hi_oo : Integrable (fun z ↦ ‖6 * z ^ 5 * rcW k l z * rcM3_yyyy z y0‖)
            (volume.restrict (Ioo 0 1)) := by
          have hn := hi_y0.norm
          rwa [← Measure.restrict_congr_set Ioo_ae_eq_Ioc] at hn
        have hm_oo : Integrable (fun z : ℝ ↦ 200000000 * (1 + y0 ^ 6) * (1 + (√(1 - z))⁻¹))
            (volume.restrict (Ioo 0 1)) := by
          unfold IntegrableOn at hmaj
          rwa [← Measure.restrict_congr_set Ioo_ae_eq_Ioc] at hmaj
        refine integral_mono_ae hi_oo hm_oo ?_
        filter_upwards [ae_restrict_mem measurableSet_Ioo] with z hz
        rw [Real.norm_eq_abs]
        exact hbd_y0 z hz
      simpa [C0, intervalIntegral.integral_of_le zero_le_one, integral_const_mul] using hle
    have by_y := hbd_int y
    have by_0 := hbd_int 0
    simp only [zero_pow (by decide : 6 ≠ 0), add_zero, mul_one] at by_0
    have heq_g : rcGklTilde k l y
        = -(rcC / 2) * (∫ z in (0 : ℝ)..1, 6 * z ^ 5 * rcW k l z * rcM3_yyyy z y)
          - (if l ≤ 4 then 0
              else -(rcC / 2) * ∫ z in (0 : ℝ)..1, 6 * z ^ 5 * rcW k l z * rcM3_yyyy z 0) := by
      linarith
    rw [heq_g]
    have hcy6 : 0 ≤ rcC * C0 * y ^ 6 :=
      mul_nonneg (mul_nonneg rcC_pos.le hC0_nn) (by positivity : 0 ≤ y ^ 6)
    split_ifs
    · rw [sub_zero, abs_mul, abs_neg, abs_of_pos (half_pos rcC_pos)]
      nlinarith [rcC_pos, hC0_nn, hcy6]
    · have hab := abs_sub_le_add
        (-(rcC / 2) * ∫ z in (0 : ℝ)..1, 6 * z ^ 5 * rcW k l z * rcM3_yyyy z y)
        (-(rcC / 2) * ∫ z in (0 : ℝ)..1, 6 * z ^ 5 * rcW k l z * rcM3_yyyy z 0)
      rw [abs_mul, abs_mul, abs_neg, abs_of_pos (half_pos rcC_pos)] at hab
      nlinarith [rcC_pos, hC0_nn, hcy6]
  refine integrable_of_abs_le_eval hm
    (C (rcC * 200000000 * C0) * (C 2 + F ^ 6) * (1 + P * P)) fun x ↦ ?_
  have h1 := hgrow (eval x F)
  have h2 : |eval x P| ≤ 1 + eval x P ^ 2 := by
    nlinarith [sq_nonneg (|eval x P| - 1), sq_abs (eval x P)]
  rw [abs_mul]
  have hc_nn : 0 ≤ (rcC * 200000000 * C0) * (2 + eval x F ^ 6) :=
    mul_nonneg (mul_nonneg (mul_nonneg rcC_pos.le (by norm_num)) hC0_nn) (by positivity)
  have hmul := mul_le_mul h1 h2 (abs_nonneg _) hc_nn
  simpa only [map_mul, map_add, eval_C, map_one, map_pow, sq] using hmul

/-- **Master Two-Step Cumulant & Gaussian Scale-Mixture Expansion on `V₃(ℝᵈ)`:**
for every unit-variance `Chaos3 F` (`gaussE d (F * F) = 1`),
`∫ |F| dγ = rcC (1 - s/24 + κ₆/240) - (1/27) ∑_{k ∈ {2,4}} ∑_{l ∈ {0,2,4,6,8}}`
`E[g̃_{k,l}(F) U W_{k,l}]`. -/
theorem Chaos3.abs_first_moment_two_step_eq {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1) :
    ∫ x, |eval x F| ∂(stdGaussian d)
      = rcC * (1 - rcS (gaussE d) F / 24
          + (gaussE d (F ^ 6) - 15 - 15 * rcS (gaussE d) F) / 240)
        - (1 / 27 : ℝ) * ∑ k ∈ ({2, 4} : Finset ℕ),
            ∑ l ∈ ({0, 2, 4, 6, 8} : Finset ℕ),
              ∫ x, rcGklTilde k l (eval x F) * eval x (gam F F - C 3)
                * eval x (rcWkl (gaussE d) F k l) ∂(stdGaussian d) := by
  have hE := gaussE_isGaussianExpectation d
  rw [step0_expansion hF hF2, step12_expansion hF hF2]
  set U := gam F F - C 3
  -- Push `-(rcC / 2)` inside each `(k, l)` expectation via `(rcC / 6) * (1 / 9)`.
  suffices hterm : ∀ k ∈ ({2, 4} : Finset ℕ), ∀ l ∈ ({0, 2, 4, 6, 8} : Finset ℕ),
      -(rcC / 2) * (∫ x, (∫ z in (0 : ℝ)..1,
          6 * z ^ 5 * rcW k l z * rcM3_yyyy z (eval x F))
            * eval x U * eval x (rcWkl (gaussE d) F k l) ∂(stdGaussian d))
        = ∫ x, rcGklTilde k l (eval x F) * eval x U
            * eval x (rcWkl (gaussE d) F k l) ∂(stdGaussian d) by
    have hsum_eq : ∑ k ∈ ({2, 4} : Finset ℕ), ∑ l ∈ ({0, 2, 4, 6, 8} : Finset ℕ),
          ∫ x, rcGklTilde k l (eval x F) * eval x U
            * eval x (rcWkl (gaussE d) F k l) ∂(stdGaussian d)
        = -(rcC / 2) * ∑ k ∈ ({2, 4} : Finset ℕ), ∑ l ∈ ({0, 2, 4, 6, 8} : Finset ℕ),
            ∫ x, (∫ z in (0 : ℝ)..1,
                6 * z ^ 5 * rcW k l z * rcM3_yyyy z (eval x F))
              * eval x U * eval x (rcWkl (gaussE d) F k l) ∂(stdGaussian d) := by
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun k hk ↦ ?_
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun l hl ↦ (hterm k hk l hl).symm
    rw [hsum_eq]; ring
  intro k hk_mem l hl_mem
  have hk : k = 2 ∨ k = 4 := by simpa [Finset.mem_insert] using hk_mem
  have hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8 := by simpa [Finset.mem_insert] using hl_mem
  set Wkl := rcWkl (gaussE d) F k l
  rw [← integral_const_mul]
  have hpt : (fun x ↦ -(rcC / 2) * ((∫ z in (0 : ℝ)..1,
        6 * z ^ 5 * rcW k l z * rcM3_yyyy z (eval x F)) * eval x U * eval x Wkl))
      = fun x ↦ rcGklTilde k l (eval x F) * eval x U * eval x Wkl
          + (if l ≤ 4 then 0
              else -(rcC / 2) * ∫ z in (0 : ℝ)..1, 6 * z ^ 5 * rcW k l z * rcM3_yyyy z 0)
            * eval x (U * Wkl) := by
    funext x
    have h := step3_pointwise hk hl (eval x F)
    simp only [map_mul]
    linear_combination (eval x U * eval x Wkl) * h
  rw [hpt]
  have i_tilde : Integrable (fun x ↦ rcGklTilde k l (eval x F) * eval x U * eval x Wkl)
      (stdGaussian d) := by
    refine (integrable_rcGklTilde_mul hk hl F (U * Wkl)).congr (Eventually.of_forall fun x ↦ ?_)
    simp only [map_mul]; ring
  set c0 : ℝ := if l ≤ 4 then 0
    else -(rcC / 2) * ∫ z in (0 : ℝ)..1, 6 * z ^ 5 * rcW k l z * rcM3_yyyy z 0
  have i_const : Integrable (fun x ↦ c0 * eval x (U * Wkl)) (stdGaussian d) :=
    (integrable_eval (U * Wkl)).const_mul c0
  rw [integral_add i_tilde i_const, integral_const_mul, ← gaussE_apply]
  have hc0_zero : c0 * gaussE d (U * Wkl) = 0 := by
    simp only [c0]
    split_ifs with hl4
    · ring
    · have hl68 : l = 6 ∨ l = 8 := by
        rcases hl with rfl | rfl | rfl | rfl | rfl <;> omega
      have hU_eq := hF.gam_sub_three_eq (E := gaussE d) hF2
      have hW_ch := hF.isChaosOf_rcWkl hE hF2 k l
      have h2_ch := hF.isChaosOf_rcU2 hE hF2
      have h4_ch := hF.isChaosOf_rcU4 hE hF2
      have o2 : gaussE d (rcU2 F * Wkl) = 0 :=
        h2_ch.orth hE (by rcases hl68 with rfl | rfl <;> decide) hW_ch
      have o4 : gaussE d (rcU4 (gaussE d) F * Wkl) = 0 :=
        h4_ch.orth hE (by rcases hl68 with rfl | rfl <;> decide) hW_ch
      have hUW : gaussE d (U * Wkl) = 0 := by
        simp only [U]
        rw [hU_eq, add_mul, map_add, o2, o4, add_zero]
      rw [hUW, mul_zero]
  rw [hc0_zero, add_zero]

end

end Grothe.LowerAnalytic









