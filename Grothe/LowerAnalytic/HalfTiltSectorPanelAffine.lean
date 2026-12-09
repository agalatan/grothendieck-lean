import Grothe.LowerAnalytic.HalfTiltSectorPanelAssembly
import Grothe.LowerAnalytic.HalfTiltSectorPanelBasis
import Grothe.LowerAnalytic.HalfTiltSectorPanelMatrices

/-!
# Absorbing the affine part of a vertex price

Multiplication by the total squared norm leaves a constant or linear
term unchanged on the unit sphere. This places the same two diagonal
corrections in each block. No division by the amplitude is required.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel

open MeasureTheory Finset

noncomputable section

variable {n : ℕ}

def adjusted (A : Matrices n ℝ) (w s g : ℝ) (h : Fin 4 → ℝ) (p q r : ℝ)
    (x : Fin 4 → ℝ) (y : Fin n → ℝ) : ℝ :=
  form2 (fun i j ↦ s^2*eval (A.M i j) w + if i = j then g-p else 0) y +
    ∑ k, x k * form2 (fun i j ↦ s^3*eval (A.C k i j) w +
      if i = j then s*h k - ![q,r,0,0] k else 0) y

private theorem form_add_diag (A : Mat n ℝ) (t b : ℝ) (y : Fin n → ℝ) :
    form2 (fun i j ↦ t*A i j + if i = j then b else 0) y =
      t*form2 A y + b*∑ i, y i^2 := by
  rw [← form_scale]
  simp only [form2, add_mul, ite_mul, zero_mul, sum_add_distrib, sum_ite_eq, mem_univ,
    ite_true, mul_add]
  congr 1
  rw [mul_sum _ _ b]
  refine sum_congr rfl fun i _ ↦ ?_
  ring

theorem adjusted_eq (A : Matrices n ℝ) (w s g : ℝ) (h : Fin 4 → ℝ) (p q r : ℝ)
    (x : Fin 4 → ℝ) (y : Fin n → ℝ) :
    adjusted A w s g h p q r x y = s^2*raw A w s x y +
      (g-p+s*(∑ k, x k*h k)-(q*x 0+r*x 1)) * ∑ i, y i^2 := by
  simp [adjusted, raw, form_add_diag, Fin.sum_univ_four]
  ring

theorem affine_bound {A₁ : Matrices 4 ℝ} {A₂ : Matrices 6 ℝ} {K : ℂ → Kernels}
    {e : Fin 4 → ℂ → ℂ} {o : Fin 6 → ℂ → ℂ} {w s g p q r : ℝ} {h : Fin 4 → ℝ}
    {G : ℂ → ℝ} {H : Fin 4 → ℂ → ℝ}
    (hr₁ : Represents K e e 1 w A₁) (hr₂ : Represents K e o 3 w A₂)
    (hG : Integrable G gaussC ∧ (∫ z, G z ∂gaussC) = g)
    (hH : ∀ k, Integrable (H k) gaussC ∧ (∫ z, H k z ∂gaussC) = h k)
    (x : Fin 4 → ℝ) (y : Fin 6 → ℝ) (hxy : (∑ i, x i^2) + (∑ i, y i^2) = 1)
    (hb : adjusted A₁ w s g h p q r x x + adjusted A₂ w s g h p q r x y ≤ 0) :
    Integrable (fun z ↦ G z + s*(∑ k, x k*H k z) + paired K e o s x y z) gaussC ∧
      (∫ z, G z + s*(∑ k, x k*H k z) + paired K e o s x y z ∂gaussC) ≤
        p + q*x 0 + r*x 1 := by
  obtain ⟨hi,hp⟩ := paired_integral hr₁ hr₂ s x y
  have hL : Integrable (fun z ↦ ∑ k, x k*H k z) gaussC :=
    integrable_finsetSum _ fun k _ ↦ (hH k).1.const_mul (x k)
  have hA : Integrable (fun z ↦ G z + s*(∑ k, x k*H k z)) gaussC :=
    hG.1.add (hL.const_mul s)
  refine ⟨hA.add hi, ?_⟩
  rw [integral_add hA hi, hp, integral_add hG.1 (hL.const_mul s), hG.2, integral_const_mul,
    integral_finsetSum _ (fun k _ ↦ (hH k).1.const_mul (x k))]
  simp_rw [integral_const_mul, fun k ↦ (hH k).2]
  rw [adjusted_eq, adjusted_eq] at hb
  have he := congrArg (fun v ↦ (g-p+s*(∑ k, x k*h k)-(q*x 0+r*x 1))*v) hxy
  linarith only [hb,he]

end

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel
