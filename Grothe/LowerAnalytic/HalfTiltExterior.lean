import Grothe.LowerAnalytic.HalfTiltExcess
import Grothe.LowerAnalytic.HalfTiltGram
import Grothe.LowerAnalytic.HalfTiltRadial
import Grothe.LowerAnalytic.HalfTiltSingular

/-!
# Exterior estimates for an arbitrary six-term perturbation

Either a large perturbation norm or a large translation suffices.
In the latter case the inverse distance to a single pole majorizes
the singular weight on the outer part of the Gaussian plane.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Real

theorem energy_excess {X : ℂ → ℂ} (hi : Integrable X gaussC) (c : Fin 6 → ℂ) :
    (∫ z, excess (X z) (expansion c z) ∂gaussC) ≤ (∑ j, ‖c j‖^2) / 4 + 16 := by
  have hd := (expansion_sq_int c).div_const 4
  have hk := integrable_const (μ := gaussC) (16 : ℝ)
  have he := integral_mono (excess_int hi (expansion_int c)) (hd.add hk)
    (fun z => excess_global (X z) (expansion c z))
  rw [integral_add' hd hk, integral_div, expansion_sq, integral_const, probReal_univ,
    one_smul] at he
  exact he

private lemma tail_step {x d z u : ℂ} {S : ℝ} (ht : 10 ≤ Complex.normSq z)
    (hu : z ≠ u) (hx : ‖z-u‖ ≤ ‖x‖) (hd : ‖d‖^2 ≤ S * Complex.normSq z ^ 3) :
    excess x d ≤ S * farWeight u z := by
  have hp := norm_sub_pos_iff.mpr hu
  rw [farWeight, ite_eq_left ht, ← mul_div_assoc]
  exact (excess_local (hp.trans_le hx) d).trans
    ((div_le_div_of_nonneg_left (sq_nonneg _) hp hx).trans (div_le_div_of_nonneg_right hd hp.le))

private lemma large_shift {a : TiltRow} (ha : a ∈ profiles) {q : ℂ} (hq : 10 ≤ ‖q‖)
    (c : Fin 6 → ℂ) :
    (∫ z, excess (Lf a.l a.β z + q) (expansion c z) ∂gaussC) ≤ (∑ j, ‖c j‖^2) / 2 := by
  obtain ⟨u, hu⟩ := shift_root ha q
  let S := ∑ j, ‖c j‖^2
  have hs : 0 ≤ S := Finset.sum_nonneg fun _ _ => sq_nonneg _
  have hx : Integrable (fun z => Lf a.l a.β z + q) gaussC :=
    (integrable_Lf a.l a.β).add (integrable_const q)
  have hi := (expansion_sq_int c).const_mul (3/10 : ℝ)
  have hj := (farWeight_int u).const_mul S
  have h : (∫ z, excess (Lf a.l a.β z + q) (expansion c z) ∂gaussC) ≤
      ∫ z, 3/10 * ‖expansion c z‖^2 + S * farWeight u z ∂gaussC := by
    refine integral_mono_ae (excess_int hx (expansion_int c)) (hi.add hj) ?_
    filter_upwards [gaussC_ne u] with z hz
    change excess (Lf a.l a.β z + q) (expansion c z) ≤
      3/10 * ‖expansion c z‖^2 + S * farWeight u z
    rcases le_or_gt 10 (Complex.normSq z) with ht | ht
    · exact (tail_step ht hz (hu z ht) (expansion_tail c ht)).trans
        (le_add_of_nonneg_left (by positivity))
    · have hnear := shift_near ha hq ht.le
      have hp : (0:ℝ) < 10/3 := by norm_num
      rw [farWeight, ite_eq_right ht.not_ge, mul_zero, add_zero]
      exact (excess_local (hp.trans_le hnear) _).trans
        ((div_le_div_of_nonneg_left (sq_nonneg _) hp hnear).trans_eq (by ring))
  rw [integral_add hi hj, integral_const_mul, integral_const_mul, expansion_sq] at h
  have htail := mul_le_mul_of_nonneg_left (farWeight_bound u) hs
  unfold S at *
  linarith only [h, htail]

theorem exterior_excess {a : TiltRow} (ha : a ∈ profiles) (q : ℂ) (c : Fin 6 → ℂ)
    (h : 10 ≤ ‖q‖ ∨ 64 ≤ ∑ j, ‖c j‖^2) :
    (∫ z, excess (Lf a.l a.β z + q) (expansion c z) ∂gaussC) ≤ (∑ j, ‖c j‖^2) / 2 := by
  rcases h with h | h
  · exact large_shift ha h c
  · exact (energy_excess ((integrable_Lf a.l a.β).add (integrable_const q)) c).trans
      (by linarith only [h])

end Grothe.LowerAnalytic.HalfTilt
