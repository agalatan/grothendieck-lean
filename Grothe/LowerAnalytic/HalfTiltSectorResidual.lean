import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.Ring.Abs
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith

/-!
# Weighted residuals for a sextic on the unit sphere

Homogenize the terms of each parity to degrees five and six with the
squared norm. Ordered monomials of either degree have squared sum one.
After collecting identical monomials the squared coefficient errors are
therefore divided by their multiplicities. This allows rounded squares
and integration errors to share a single positive reserve.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sextic

noncomputable section

variable {ι J : Type*} [Fintype ι] [Fintype J] [DecidableEq J]

abbrev Word (ι : Type*) := (Fin 5 → ι) ⊕ (Fin 6 → ι)

def monomial (x : ι → ℝ) : Word ι → ℝ :=
  Sum.elim (fun t ↦ ∏ j, x (t j)) (fun t ↦ ∏ j, x (t j))

private theorem frame (k : ℕ) {x : ι → ℝ} (hx : ∑ i, x i ^ 2 = 1) :
    (∑ t : Fin k → ι, (∏ j, x (t j))^2) = 1 := by
  simp only [← Finset.prod_pow]
  rw [← Fintype.prod_sum (fun (_ : Fin k) (i : ι) ↦ x i ^ 2)]
  simp [hx]

theorem monomial_sq_sum {x : ι → ℝ} (hx : ∑ i, x i ^ 2 = 1) :
    (∑ i, monomial x i ^ 2) = 2 := by
  rw [Fintype.sum_sum_type]
  change (∑ t : Fin 5 → ι, (∏ j, x (t j))^2) + (∑ t : Fin 6 → ι, (∏ j, x (t j))^2) = 2
  rw [frame 5 hx, frame 6 hx, one_add_one_eq_two]

/-- Words with the same tag are collected into a single coefficient. -/
def multiplicity (tag : Word ι → J) (j : J) : ℝ :=
  ((Finset.univ.filter fun i ↦ tag i = j).card : ℝ)

private theorem regroup (tag : Word ι → J) (f : J → ℝ) :
    (∑ i, f (tag i)) = ∑ j, multiplicity tag j * f j := by
  rw [← Finset.sum_fiberwise_of_maps_to (g := tag) (t := Finset.univ)
    (fun i _ ↦ Finset.mem_univ (tag i))]
  refine Finset.sum_congr rfl fun j _ ↦ ?_
  calc
    _ = ∑ i ∈ Finset.univ.filter (fun i ↦ tag i = j), f j :=
      Finset.sum_congr rfl fun i hi ↦ congrArg f (Finset.mem_filter.mp hi).2
    _ = _ := by rw [Finset.sum_const, nsmul_eq_mul, multiplicity]

/-- An exact positivity criterion using only sums, products and divisions
by the positive integers counting ordered words. -/
theorem residual_bound (tag : Word ι → J)
    (hpos : ∀ j, 0 < multiplicity tag j) {x : ι → ℝ} (hx : ∑ i, x i ^ 2 = 1)
    (m e : J → ℝ) (hm : ∀ i, m (tag i) = monomial x i)
    {r : ℝ} (hr : 0 ≤ r)
    (he : 2 * (∑ j, (e j)^2 / multiplicity tag j) ≤ r^2) :
    |∑ j, e j * m j| ≤ r := by
  let f (j : J) := e j / multiplicity tag j
  have ha : (∑ i, f (tag i) * monomial x i) = ∑ j, e j * m j := by
    simp_rw [← hm]
    rw [regroup tag (fun j ↦ f j * m j)]
    refine Finset.sum_congr rfl fun j _ ↦ ?_
    dsimp only [f]
    rw [← mul_assoc, mul_div_cancel₀ _ (hpos j).ne']
  have hb : (∑ i, f (tag i)^2) = ∑ j, (e j)^2 / multiplicity tag j := by
    rw [regroup tag (fun j ↦ f j^2)]
    refine Finset.sum_congr rfl fun j _ ↦ ?_
    dsimp only [f]
    have hj := hpos j
    field_simp
  have h := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ
    (fun i ↦ f (tag i)) (monomial x)
  rw [ha, hb, monomial_sq_sum hx, mul_comm] at h
  apply le_of_sq_le_sq _ hr
  rw [sq_abs]
  exact h.trans he

/-- Interpolation between amplitudes costs only a relative quadratic
margin. This is the endpoint criterion for any convex remainder. -/
theorem secant {a b θ c A u v : ℝ} (hθ : 0 ≤ θ) (hθ' : θ ≤ 1) (hc : 0 ≤ c)
    (hA : 0 ≤ A) (hspan : c * (a+b)^2 ≤ 4*a*b)
    (hu : u ≤ c * a^2 * A) (hv : v ≤ c * b^2 * A) :
    (1-θ)*u + θ*v ≤ ((1-θ)*a + θ*b)^2 * A := by
  refine (add_le_add (mul_le_mul_of_nonneg_left hu (sub_nonneg.mpr hθ'))
    (mul_le_mul_of_nonneg_left hv hθ)).trans ?_
  rw [← mul_assoc, ← mul_assoc θ, ← add_mul]
  apply mul_le_mul_of_nonneg_right _ hA
  linarith only [mul_le_mul_of_nonneg_left hspan hc,
    sq_nonneg (2*((1-θ)*a + θ*b) - c*(a+b))]

end

end Grothe.LowerAnalytic.HalfTilt.Sextic
