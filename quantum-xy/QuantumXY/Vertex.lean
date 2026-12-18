import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-! The vertex discriminant and the vertex inequality. All constants are exact. -/
noncomputable section
namespace QuantumXY

def α : ℝ := 9349 / 10000
def c : ℝ := 156 / 1000
def L : ℝ := 746 / 1000
def A : ℝ := 6337 / 10000
def γ : ℝ := 72241 / 100000
def J : ℝ := 4*(1-c)
def base (u : ℝ) : ℝ := (1-c)*α-γ*(1-u)-L*u*(1-u)
def price (u : ℝ) : ℝ := max 0 ((2*c-2*γ+L*(1-2*u))^2/(4*base u)-L)

lemma base_pos (u : ℝ) : 0 < 4*base u := by
  unfold base c γ α L
  linarith only [sq_nonneg (u-1581/100000), sq_nonneg (u-1582/100000)]

lemma price_nonneg (u : ℝ) : 0 ≤ price u := le_max_left _ _

def U (y : ℝ) : ℝ := y / (1+y)

lemma unit_bounds {y : ℝ} (hy : 0 ≤ y) (hy' : y ≤ 1) :
    0 ≤ U y ∧ U y ≤ 1/2 := by
  unfold U
  exact ⟨by positivity, (div_le_iff₀ (by linarith : 0 < 1+y)).mpr (by linarith)⟩

/-- A uniform ceiling for the variable vertex price. -/
theorem discriminant (u : ℝ) :
    (2*c - 2*γ + L*(1-2*u))^2 ≤
      4*(L + A)*((1-c)*α - γ*(1-u) - L*u*(1-u)) := by
  unfold c γ L A α
  linarith only [sq_nonneg (u-3396/10000), sq_nonneg (u-3397/10000)]

theorem price_le (u : ℝ) : price u ≤ A := by
  refine max_le (by norm_num [A]) (sub_le_iff_le_add.mpr ((div_le_iff₀ (base_pos u)).mpr ?_))
  have h := discriminant u
  unfold base
  linarith only [h]

private theorem quadratic (u v : ℝ) :
    0 ≤ (L+price u)*v^2 + (2*c-2*γ+L*(1-2*u))*v +
      ((1-c)*α-γ*(1-u)-L*u*(1-u)) := by
  have hp : 0 < 4*(L+price u) := by
    unfold L
    linarith [price_nonneg u]
  have h := (div_le_iff₀ (base_pos u)).mp (sub_le_iff_le_add.mp
    (show (2*c-2*γ+L*(1-2*u))^2/(4*base u)-L ≤ price u from le_max_right _ _))
  apply nonneg_of_mul_nonneg_right _ hp
  unfold base at h
  linarith only [h, sq_nonneg (2*(L+price u)*v+(2*c-2*γ+L*(1-2*u)))]

/-- Completing the square at an arbitrary real local correlation s. -/
theorem vertex_scalar (y s : ℝ) (hy : 0 ≤ y) :
    γ*(1+2*s) ≤ (1-c)*α*(1+y)+2*c*s+
      (L*(y-s)^2+price (U y)*s^2)/(1+y)-L*(y-s) := by
  have h := quadratic (U y) (s/(1+y))
  have hp : 0 < 1+y := by linarith
  unfold U at h ⊢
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
theorem vertex (y s b T : ℝ) (hy : 0 ≤ y)
    (hgram : s^2 ≤ b) (hvar : (-2*s)^2 ≤ 2*b + 2*T) :
    γ*(1+2*s) ≤ (1-c)*α*(1+y) + 2*c*s + L*residual y s b - L*(y-s) +
      (price (U y)/(1+y))*T := by
  have h := local_variance (price_nonneg (U y)) ((price_le _).trans (by norm_num [A,L])) hgram hvar
  refine (vertex_scalar y s hy).trans ?_
  have hp : 0 < 1+y := by linarith
  unfold residual
  generalize price (U y) = k at h ⊢
  field_simp
  linarith only [h]

end QuantumXY
