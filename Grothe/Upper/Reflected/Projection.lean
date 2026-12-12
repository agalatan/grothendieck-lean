-- Grothe/Upper/Reflected/Projection.lean
import Mathlib.Analysis.InnerProductSpace.Projection.Basic
import Mathlib.Analysis.InnerProductSpace.Orthonormal
import Mathlib.Tactic.LinearCombination

/-!
# Certified lower bounds on the energy captured by a projection

The radial entries are rounded before the dot product. The coefficients
are exact integers divided by D. The proof loses one unit times D per
input bin before squaring either real component, including when a rounded
component straddles zero.
Agent-ID: codex-0ee5, #1346.
-/

set_option warningAsError true

open Finset
namespace Grothe.Upper.Reflected

variable {ι J : Type*} [Fintype ι] [Fintype J]

/-- Computed entirely in integers, before dividing by B D. -/
def floorDot (D : ℕ) (b z : ι → ℤ) : ℕ :=
  (∑ i, b i * z i).natAbs - Fintype.card ι * D

noncomputable def radialDot (D : ℕ) (T : ι → ℝ) (z : ι → ℤ) : ℝ :=
  ∑ i, T i * ((z i : ℝ) / D)

theorem floorDot_le {B D : ℕ} (hB : 0 < B) (hD : 0 < D)
    {T : ι → ℝ} {b z : ι → ℤ} (hb : ∀ i, |(b i : ℝ) - B*T i| ≤ 1)
    (hz : ∀ i, (z i).natAbs ≤ D) :
    (floorDot D b z : ℝ) / (B*D : ℝ) ≤ |radialDot D T z| := by
  have hd : (D : ℝ) ≠ 0 := by positivity
  have herr : |((∑ i, b i*z i : ℤ) : ℝ) - (B*D : ℝ)*radialDot D T z| ≤
      (Fintype.card ι : ℝ)*D := by
    unfold radialDot
    rw [Int.cast_sum, mul_sum, ← sum_sub_distrib]
    refine (abs_sum_le_sum_abs _ _).trans ?_
    have he (i : ι) : |((b i*z i : ℤ) : ℝ) - (B*D : ℝ)*(T i*((z i : ℝ)/D))| ≤ D := by
      have hh : |(z i : ℝ)| ≤ D := by
        rw [← Int.cast_abs, ← Nat.cast_natAbs]
        exact_mod_cast hz i
      rw [show ((b i*z i : ℤ) : ℝ) - (B*D : ℝ)*(T i*((z i : ℝ)/D)) =
        ((b i : ℝ)-B*T i)*z i by push_cast; field_simp, abs_mul]
      exact (mul_le_of_le_one_left (abs_nonneg _) (hb i)).trans hh
    simpa using sum_le_sum (s := univ) (fun i _ => he i)
  rw [div_le_iff₀ (by positivity : 0 < (B*D : ℝ))]
  unfold floorDot
  rcases le_total (∑ i, b i*z i).natAbs (Fintype.card ι * D) with h | h
  · rw [Nat.sub_eq_zero_of_le h, Nat.cast_zero]
    positivity
  rw [Nat.cast_sub h, Nat.cast_mul, Nat.cast_natAbs, Int.cast_abs]
  have h := abs_sub_abs_le_abs_sub ((∑ i, b i*z i : ℤ) : ℝ) ((B*D : ℝ)*radialDot D T z)
  rw [abs_mul, abs_of_nonneg (by positivity : 0 ≤ (B*D : ℝ))] at h
  linarith only [h,herr]

def floorEnergy (D : ℕ) (b x y : ι → ℤ) : ℕ :=
  floorDot D b x ^ 2 + floorDot D b y ^ 2

/-- Each basis vector can carry its own second-coordinate bin mass.
Only containment in S is needed, so omitted modes cannot hurt the bound. -/
theorem projection_residual {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E]
    (S : Submodule ℂ E) [S.HasOrthogonalProjection] (F : E) {v : J → E}
    (ho : Orthonormal ℂ v) (hv : ∀ j, v j ∈ S)
    {B D : ℕ} (hB : 0 < B) (hD : 0 < D)
    (mass : J → ℝ) (hm : ∀ j, 0 ≤ mass j)
    (T : J → ι → ℝ) (b x y : J → ι → ℤ)
    (hb : ∀ j i, |(b j i : ℝ) - B*T j i| ≤ 1)
    (hx : ∀ j i, (x j i).natAbs ≤ D) (hy : ∀ j i, (y j i).natAbs ≤ D)
    (hcoeff : ∀ j, inner ℂ (v j) F = (Real.sqrt (mass j) : ℂ) *
      (⟨radialDot D (T j) (x j), radialDot D (T j) (y j)⟩ : ℂ)) :
    ‖F - S.starProjection F‖^2 ≤ ‖F‖^2 -
      (∑ j, mass j * (floorEnergy D (b j) (x j) (y j) : ℝ)) / (B*D : ℝ)^2 := by
  have hcap : (∑ j, mass j * (floorEnergy D (b j) (x j) (y j) : ℝ)) / (B*D : ℝ)^2 ≤
      ‖S.starProjection F‖^2 := by
    rw [sum_div]
    refine le_trans (sum_le_sum ?_) (ho.sum_inner_products_le (S.starProjection F))
    intro j _
    rw [← Submodule.inner_starProjection_left_eq_right,
      Submodule.starProjection_eq_self_iff.mpr (hv j), hcoeff j, norm_mul, mul_pow ‖_‖ ‖_‖,
      Complex.norm_real, Real.norm_eq_abs, sq_abs, Real.sq_sqrt (hm j), Complex.sq_norm, Complex.normSq_mk,
      mul_div_assoc]
    apply mul_le_mul_of_nonneg_left _ (hm j)
    have h₁ := pow_le_pow_left₀ (by positivity) (floorDot_le hB hD (hb j) (hx j)) 2
    have h₂ := pow_le_pow_left₀ (by positivity) (floorDot_le hB hD (hb j) (hy j)) 2
    rw [div_pow, sq_abs] at h₁ h₂
    unfold floorEnergy
    push_cast
    rw [add_div, ← sq, ← sq]
    exact add_le_add h₁ h₂
  have hpy := Submodule.norm_sq_eq_add_norm_sq_starProjection F S
  rw [Submodule.starProjection_orthogonal_val] at hpy
  linarith only [hcap,hpy]

end Grothe.Upper.Reflected
