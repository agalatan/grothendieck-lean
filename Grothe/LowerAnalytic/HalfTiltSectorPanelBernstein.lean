import Grothe.LowerAnalytic.HalfTiltSectorPanelControl

/-!
# Bernstein controls for the degree-nine panel polynomial

Normalize the coefficients by the binomial factors. The weights on a
closed translation interval then sum to one, so the common quadratic
bound on the ten controls survives interpolation.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel

open GrotheKernel Grothe.Interval Finset

def basisQ (a b : ℚ) (j k : Fin 10) : ℚ :=
  (∑ r ∈ range (k.val+1), ∑ l ∈ range (9-k.val+1),
    if r+l = j.val then b^r * a^(k.val-r) * (k.val.choose r : ℚ) *
      ((9-k.val).choose l : ℚ) else 0) / ((9 : ℕ).choose j.val : ℚ)

private theorem basisQ_cast (a b : ℚ) (j k : Fin 10) :
    (basisQ a b j k : ℝ) = Sextic.control 9 k.val j.val a b /
      ((9 : ℕ).choose j.val : ℝ) := by
  unfold basisQ Sextic.control
  rw [Rat.cast_div, Rat.cast_natCast, Rat.cast_sum]
  congr 1
  refine sum_congr rfl fun r _ ↦ ?_
  rw [Rat.cast_sum]
  refine sum_congr rfl fun l _ ↦ ?_
  split_ifs <;> simp only [Rat.cast_mul, Rat.cast_pow, Rat.cast_natCast, Rat.cast_zero]

noncomputable def weight (t : ℝ) (j : Fin 10) : ℝ :=
  t^j.val * (1-t)^(9-j.val) * ((9 : ℕ).choose j.val : ℝ)

theorem weight_nonneg {t : ℝ} (ht : 0 ≤ t) (ht' : t ≤ 1) (j : Fin 10) :
    0 ≤ weight t j :=
  mul_nonneg (mul_nonneg (pow_nonneg ht _) (pow_nonneg (sub_nonneg.mpr ht') _))
    (Nat.cast_nonneg _)

theorem weight_sum (t : ℝ) : ∑ j, weight t j = 1 := by
  have he := add_pow t (1-t) 9
  rw [← Fin.sum_univ_eq_sum_range, show t+(1-t) = 1 by ring, one_pow] at he
  exact he.symm

private theorem weighted_basis (a b : ℚ) (t : ℝ) (k : Fin 10) :
    (∑ j, weight t j * (basisQ a b j k : ℝ)) = ((1-t)*a+t*b)^k.val := by
  have he := Sextic.control_sum (n := 9) (k := k.val) (by omega) a b t
  rw [← Fin.sum_univ_eq_sum_range] at he
  refine Eq.trans ?_ he
  refine sum_congr rfl fun j _ ↦ ?_
  have hn : ((9 : ℕ).choose j.val : ℝ) ≠ 0 := by
    exact_mod_cast (Nat.choose_pos (show j.val ≤ 9 by omega)).ne'
  rw [weight, basisQ_cast, mul_assoc _ _ (_ / _), mul_div_cancel₀ _ hn]

noncomputable def coeff (a b : ℚ) (j : Fin 10) (p : Fin 10 → ℝ) : ℝ :=
  ∑ k, (basisQ a b j k : ℝ) * p k

noncomputable def eval (p : Fin 10 → ℝ) (w : ℝ) : ℝ := ∑ k, p k * w^k.val

theorem eval_eq (p : Fin 10 → ℝ) (a b : ℚ) (t : ℝ) :
    eval p ((1-t)*a+t*b) = ∑ j, weight t j * coeff a b j p := by
  simp only [eval, coeff, mul_sum]
  rw [sum_comm (f := fun j k ↦ weight t j * ((basisQ a b j k : ℝ) * p k))]
  refine sum_congr rfl fun k _ ↦ ?_
  rw [← weighted_basis a b t k, mul_sum]
  refine sum_congr rfl fun j _ ↦ ?_
  ring

theorem form_eval {n : ℕ} (A : Mat n (Fin 10 → ℝ)) (y : Fin n → ℝ) (a b : ℚ) (t : ℝ) :
    form2 (fun i l ↦ eval (A i l) ((1-t)*a+t*b)) y =
      ∑ j, weight t j * form2 (fun i l ↦ coeff a b j (A i l)) y := by
  simp_rw [eval_eq _ a b t]
  rw [form_sum (fun j i l ↦ weight t j * coeff a b j (A i l))]
  exact sum_congr rfl fun j _ ↦ form_scale (weight t j) (fun i l ↦ coeff a b j (A i l)) y

def weightsI (a b : ℚ) : Fin 10 → Fin 10 → Ival :=
  keep fun j ↦ keep fun k ↦ ofRatI (basisQ a b j k)

def controlI (u p : Fin 10 → Ival) : Ival :=
  sumBand fun k ↦ mulI (u k) (p k)

theorem coeff_mem {p : Fin 10 → ℝ} {q : Fin 10 → Ival} (h : ∀ k, mem (p k) (q k))
    (a b : ℚ) (j : Fin 10) :
    mem (coeff a b j p) (controlI (weightsI a b j) q) := by
  simp only [coeff, controlI, weightsI, keep_apply]
  exact mem_sumBand fun k ↦ mem_mul (mem_ofRatI (basisQ a b j k)) (h k)

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel
