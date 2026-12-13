import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-! The two discriminants in (8) and the vertex inequality. All constants are exact. -/
noncomputable section
namespace QuantumXY

def α : ℝ := 9349 / 10000
def c : ℝ := 201 / 1000
def L : ℝ := 65 / 100
def A : ℝ := 7952 / 10000
def B : ℝ := 645 / 1000
def γ : ℝ := 709005 / 1000000
def K (u : ℝ) : ℝ := min L (A - B*u)
def U (y : ℝ) : ℝ := y / (1+y)

lemma unit_bounds {y : ℝ} (hy : 0 ≤ y) (hy' : y ≤ 1) :
    0 ≤ U y ∧ U y ≤ 1/2 := by
  unfold U
  exact ⟨by positivity, (div_le_iff₀ (by linarith : 0 < 1+y)).mpr (by linarith)⟩

lemma K_bounds {u : ℝ} (hu : u ≤ 1/2) : 0 ≤ K u ∧ K u ≤ L := by
  refine ⟨le_min (by norm_num [L]) ?_, min_le_left _ _⟩
  unfold A B
  linarith

/-- Two square decompositions, one for each branch of the minimum. -/
theorem discriminant {u : ℝ} (hu : 0 ≤ u) (hu' : u ≤ 1/2) :
    (2*c - 2*γ + L*(1-2*u))^2 ≤
      4*(L + K u)*((1-c)*α - γ*(1-u) - L*u*(1-u)) := by
  unfold K
  rcases min_choice L (A - B*u) with h | h <;> rw [h] <;> unfold L γ c α
  · linarith only [sq_nonneg (13/10*u - 31/125)]
  · unfold A B
    have hc : 0 ≤ 32212033/100000000 - 1677/1000*(u - 31667/100000) := by
      linarith
    linarith only [hu, mul_nonneg hc (sq_nonneg (u - 31667/100000))]

private theorem quadratic (u v : ℝ) (hu : 0 ≤ u) (hu' : u ≤ 1/2) :
    0 ≤ (L+K u)*v^2 + (2*c-2*γ+L*(1-2*u))*v +
      ((1-c)*α-γ*(1-u)-L*u*(1-u)) := by
  have hp : 0 < 4*(L+K u) :=
    mul_pos (by norm_num) (add_pos_of_pos_of_nonneg (by norm_num [L]) (K_bounds hu').1)
  apply nonneg_of_mul_nonneg_right _ hp
  linarith only [discriminant hu hu',
    sq_nonneg (2*(L+K u)*v+(2*c-2*γ+L*(1-2*u)))]

/-- Completing the square at an arbitrary real local correlation s. -/
theorem vertex_scalar (y s : ℝ) (hy : 0 ≤ y) (hy' : y ≤ 1) :
    γ*(1+2*s) ≤ (1-c)*α*(1+y)+2*c*s+
      (L*(y-s)^2+K (U y)*s^2)/(1+y)-L*(y-s) := by
  obtain ⟨hu, hu'⟩ := unit_bounds hy hy'
  have h := quadratic (U y) (s/(1+y)) hu hu'
  have hp : 0 < 1+y := by linarith
  generalize K (U y) = k at h ⊢
  unfold U at h
  field_simp at h ⊢
  linarith only [h]

/-- Inequality (2), using Cauchy–Schwarz and nonnegative variance of the local spin sum. -/
theorem local_variance {s T b k : ℝ} (hk : 0 ≤ k) (hk' : k ≤ L)
    (hgram : s^2 ≤ b) (hvar : (-2*s)^2 ≤ 2*b + 2*T) :
    k*(s^2-T) ≤ L*(b-s^2) := by
  have h : s^2-T ≤ b-s^2 := by linarith
  exact (mul_le_mul_of_nonneg_left h hk).trans
    (mul_le_mul_of_nonneg_right hk' (sub_nonneg.mpr hgram))

def residual (y s b : ℝ) : ℝ := ((y-s)^2 + b - s^2)/(1+y)

/-- Vertex contribution to the energy comparison, before averaging. -/
theorem vertex (y s b T : ℝ) (hy : 0 ≤ y) (hy' : y ≤ 1)
    (hgram : s^2 ≤ b) (hvar : (-2*s)^2 ≤ 2*b + 2*T) :
    γ*(1+2*s) ≤ (1-c)*α*(1+y) + 2*c*s + L*residual y s b - L*(y-s) +
      (K (U y)/(1+y))*T := by
  obtain ⟨hk, hk'⟩ := K_bounds (unit_bounds hy hy').2
  have h := local_variance hk hk' hgram hvar
  refine (vertex_scalar y s hy hy').trans ?_
  have hp : 0 < 1+y := by linarith
  unfold residual
  field_simp
  linarith only [h]

end QuantumXY
