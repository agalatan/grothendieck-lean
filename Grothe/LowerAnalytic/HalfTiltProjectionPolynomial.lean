import Grothe.LowerAnalytic.Frame
import Grothe.LowerAnalytic.HalfTiltCorrection
import Grothe.LowerAnalytic.HalfTiltHolomorphicUnit

/-!
# Real polynomial representatives for the polarized flow

Normalize the real part of each complex field. A zero test still admits a unit
direction because there is at least one remote coordinate. Its coefficient in
the final pairing is then zero.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory MvPolynomial Real Grothe.Lower

variable {n : ℕ}

theorem projection_cubic (hn : 0 < n) {q : L2G n} (hq : q ∈ H21 n)
    {c : ℝ} (hc : 0 < c) (hu : ‖q‖^2 = 2*c^2) :
    ∃ F : MvPolynomial (Fin (n+n)) ℝ, ouL F = -(3 * F) ∧
      (∫ x, eval x F ^ 2 ∂stdGaussian (n+n)) = 1 ∧
      (fun x ↦ (q x).re / c) =ᵐ[stdGaussian (n+n)] fun x ↦ eval x F := by
  obtain ⟨A, B, hA, _, ha, he⟩ := poly_rep_H21 n hn hq
  refine ⟨C (‖q‖ / c) * A, ?_, ?_, ?_⟩
  · rw [ouL_C_mul, hA.eig]
    ring
  · simp only [map_mul, eval_C, mul_pow, integral_const_mul, ha]
    rw [div_pow, hu, mul_div_cancel_right₀ _ (by positivity)]
    norm_num
  · filter_upwards [he] with x hx
    simp only [hx, Complex.re_ofReal_mul, map_mul, eval_C]
    ring

theorem projection_linear (hn : 0 < n) {u : L2G n} (hu : u ∈ H10 n) :
    ∃ α : Fin (n+n) → ℝ, ∑ i, α i ^ 2 = 1 ∧
      ∀ᵐ x ∂stdGaussian (n+n), (u x).re = ‖u‖ / √2 * eval x (Holomorphic.form α) := by
  by_cases h : u = 0
  · subst u
    let j : Fin (n+n) := ⟨0, by omega⟩
    refine ⟨fun i ↦ if i = j then 1 else 0, by simp, ?_⟩
    filter_upwards with x
    simp
  obtain ⟨r, hr⟩ := (Submodule.mem_span_range_iff_exists_fun ℂ).mp hu
  let d := ‖u‖ / √2
  have hd : 0 < d := div_pos (norm_pos_iff.mpr h) (by positivity)
  have he : d^2 = ∑ i, aVec n r i ^ 2 := by
    dsimp only [d]
    rw [div_pow, sq_sqrt (by norm_num : (0 : ℝ) ≤ 2), sum_aVec_sq, ← hr, norm_sq_sum_zL]
    ring
  refine ⟨fun i ↦ aVec n r i / d, ?_, ?_⟩
  · simp only [div_pow, ← Finset.sum_div, ← he]
    exact div_self (by positivity)
  · have hh : ⇑u =ᵐ[stdGaussian (n+n)] linC n r := hr ▸ linL_ae n r
    filter_upwards [hh] with x hx
    rw [hx, linC_re]
    change _ = d * eval x (Holomorphic.form _)
    simp only [Holomorphic.form, map_sum, map_mul, eval_C, eval_X, Finset.mul_sum]
    exact Finset.sum_congr rfl fun i _ ↦ by rw [← mul_assoc, mul_div_cancel₀ _ hd.ne']

theorem projection_conjugate (hn : 0 < n) {v : L2G n} (hv : v ∈ Kspace n 2) :
    ∃ α : Fin (n+n) → ℝ, ∑ i, α i ^ 2 = 1 ∧
      ∀ᵐ x ∂stdGaussian (n+n), (v x).re = ‖v‖ / √2 * eval x (Holomorphic.form α) := by
  obtain ⟨α, ha, he⟩ := projection_linear hn (conj_mem hv)
  refine ⟨α, ha, ?_⟩
  filter_upwards [he, conjL_ae v] with x hx hy
  rwa [hy, Complex.conj_re, norm_conjL] at hx

end Grothe.LowerAnalytic.HalfTilt
