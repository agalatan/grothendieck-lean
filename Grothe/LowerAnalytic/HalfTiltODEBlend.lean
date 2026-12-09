import Grothe.LowerAnalytic.HalfTiltODEVertical
import Grothe.LowerAnalytic.HalfTiltHorner

/-!
# Integrating the vertical profile with its error

The same argument covers the mass, the two inverse factors and the
transverse moment. The error is integrated against the first basis
function. It is independent of any cancellation between coefficients.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Radial

open MeasureTheory Set Real

noncomputable section

def blend (F : ℕ → ℝ) : Coeff → ℕ → ℝ
  | [], _ => 0
  | a :: p, k => a * F k + blend F p (k+1)

theorem blend_integral {μ : Measure ℝ} (F : ℕ → ℝ → ℝ) (A : ℕ → ℝ)
    (h : ∀ k, Integrable (F k) μ ∧ (∫ y, F k y ∂μ) = A k) (p : Coeff) (k : ℕ) :
    Integrable (fun y ↦ blend (fun i ↦ F i y) p k) μ ∧
    (∫ y, blend (fun i ↦ F i y) p k ∂μ) = blend A p k := by
  induction p generalizing k with
  | nil => simp [blend]
  | cons a p ih =>
    obtain ⟨hi,he⟩ := ih (k+1)
    have hm := (h k).1.const_mul (a : ℝ)
    simp only [blend]
    refine ⟨hm.add hi, ?_⟩
    rw [integral_add hm hi, integral_const_mul, (h k).2, he]

theorem blend_error {μ : Measure ℝ} (F : ℕ → ℝ → ℝ) (A : ℕ → ℝ)
    (h : ∀ k, Integrable (F k) μ ∧ (∫ y, F k y ∂μ) = A k)
    {p : Coeff} {ε : ℝ} {f : ℝ → ℝ} (hf : Integrable f μ)
    (he : ∀ y, |f y - blend (fun i ↦ F i y) p 0| ≤ ε * F 0 y) :
    |(∫ y, f y ∂μ) - blend A p 0| ≤ ε * A 0 := by
  obtain ⟨hi,hb⟩ := blend_integral F A h p 0
  rw [← hb, ← integral_sub hf hi, ← (h 0).2, ← integral_const_mul, ← Real.norm_eq_abs]
  exact norm_integral_le_of_norm_le ((h 0).1.const_mul ε)
    (Filter.Eventually.of_forall fun y ↦ by rw [Real.norm_eq_abs]; exact he y)

theorem blend_basis (p : Coeff) (v y : ℝ) (k : ℕ) :
    blend (fun i ↦ basis v i y) p k = val p (ratio (v+y^2)) * basis v k y := by
  induction p generalizing k with
  | nil => simp [blend]
  | cons a p ih =>
    rw [blend, ih, val_cons]
    simp only [basis, pow_succ]
    ring

theorem blend_transverse (p : Coeff) (v y : ℝ) (k : ℕ) :
    blend (fun i ↦ y^2 * basis v (i+1) y) p k =
      y^2 * (val p (ratio (v+y^2)) * basis v (k+1) y) := by
  induction p generalizing k with
  | nil => simp [blend]
  | cons a p ih =>
    rw [blend, ih, val_cons]
    simp only [basis, pow_succ]
    ring

def column (v : ℝ) (k : ℕ) : ℝ := 2 * beta k * ratio v^(k+1)
def secondColumn (v : ℝ) (k : ℕ) : ℝ := 8 * beta k * ratio v^(k+1) / (2*(k : ℝ)+3)

theorem column_error {v ε : ℝ} (hv : 0 ≤ v) {p : Coeff} {f : ℝ → ℝ}
    (hi : IntegrableOn f (Ioi 0))
    (h : ∀ y, |f y - val p (ratio (v+y^2)) * basis v 0 y| ≤ ε * basis v 0 y) :
    |(∫ y in Ioi (0 : ℝ), f y) - blend (column v) p 0| ≤ ε * column v 0 := by
  apply blend_error (basis v) (column v) (vertical hv) hi
  intro y
  rw [blend_basis]
  exact h y

theorem secondColumn_error {v ε : ℝ} (hv : 0 ≤ v) {p : Coeff} {f : ℝ → ℝ}
    (hi : IntegrableOn (fun y ↦ y^2 * f y) (Ioi 0))
    (h : ∀ y, |f y - val p (ratio (v+y^2)) * basis v 1 y| ≤ ε * basis v 1 y) :
    |(∫ y in Ioi (0 : ℝ), y^2 * f y) - blend (secondColumn v) p 0| ≤ ε * secondColumn v 0 := by
  apply blend_error (fun k y ↦ y^2 * basis v (k+1) y) (secondColumn v) (vertical_sq hv) hi
  intro y
  rw [blend_transverse, ← mul_sub, abs_mul, abs_of_nonneg (sq_nonneg _), mul_left_comm ε]
  exact mul_le_mul_of_nonneg_left (h y) (sq_nonneg _)

end

end Grothe.LowerAnalytic.HalfTilt.Sector.Radial
