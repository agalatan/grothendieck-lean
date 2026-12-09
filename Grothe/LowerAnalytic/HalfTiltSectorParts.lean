import Grothe.LowerAnalytic.HalfTiltSectorOdd
import Grothe.LowerAnalytic.HalfTiltSectorWeights

/-!
# Four polynomial integrands for the reflected comparison

With the odd cap L taken quadratic, the jth coefficient has degree
at most 2j in the perturbation coordinates. The only dependence on
the two interpolation nodes is in the scalar weights W.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector

open Grothe.Lower MeasureTheory

noncomputable section

def part (j : ℕ) (u v h l : ℝ) : ℝ :=
  match j with
  | 0 => 1
  | 1 => u + v
  | 2 => u^2 + 2*u*v + 4*h + l*v - l^2/4
  | 3 => u^3 + 3*u^2*v + 12*u*h + 3*u*l*v + l^2*v + 12*l*h
  | _ => 0

def price (m n u v h l : ℝ) : ℝ :=
  W 0 m n * part 0 u v h l + W 1 m n * part 1 u v h l +
    W 2 m n * part 2 u v h l + W 3 m n * part 3 u v h l

set_option maxHeartbeats 800000 in
theorem price_eq (m n u v h l : ℝ) :
    price m n u v h l = reducedCubic m n u v h l 0 (l/2) := by
  simp only [price, W, part, reducedCubic, normCubic, oddTailPrice, div_eq_mul_inv]
  ring

theorem price_upper {m n l : ℝ} (hm : 0 < m) (hn : 0 < n) (x y : ℂ)
    (hl : ‖y‖^2 ≤ l) :
    ‖x+y‖ + ‖x-y‖ ≤ price m n (‖x‖^2) (‖y‖^2) ((hre x y)^2) l := by
  rw [price_eq]
  exact reducedCubic_upper hm hn x y _ hl ((sq_nonneg _).trans hl) (by positivity)

/-- The three complex odd coefficients can use the sum of the three
squared basis moduli as a common pointwise cap. -/
theorem linear_cap {ι : Type*} [Fintype ι] (u f : ι → ℂ) :
    ‖∑ i, u i * f i‖^2 ≤ (∑ i, ‖u i‖^2) * ∑ i, ‖f i‖^2 := by
  have hh : ‖∑ i, u i * f i‖ ≤ ∑ i, ‖u i‖ * ‖f i‖ := by
    simpa only [norm_mul] using norm_sum_le Finset.univ (fun i ↦ u i * f i)
  exact (pow_le_pow_left₀ (norm_nonneg _) hh 2).trans
    (Finset.sum_mul_sq_le_sq_mul_sq Finset.univ (fun i ↦ ‖u i‖) (fun i ↦ ‖f i‖))

def evenPart (a : TiltRow) (d : Fin 6 → ℂ) (z : ℂ) : ℂ :=
  translated a (d 0) z + expansion (evenCoeffs a d) z

def oddPart (a : TiltRow) (d : Fin 6 → ℂ) (z : ℂ) : ℂ :=
  expansion (perturb a d 1) z - expansion (evenCoeffs a d) z

def priceField (a : TiltRow) (d : Fin 6 → ℂ) (m n l : ℂ → ℝ) (z : ℂ) : ℝ :=
  let x := evenPart a d z
  let y := oddPart a d z
  price (m z) (n z) (‖x‖^2) (‖y‖^2) ((hre x y)^2) (l z)

theorem sectionCost_le_price {a : TiltRow} {d : Fin 6 → ℂ} {m n l : ℂ → ℝ}
    (hm : ∀ z, 0 < m z) (hn : ∀ z, 0 < n z)
    (hl : ∀ z, ‖oddPart a d z‖^2 ≤ l z)
    (hi : Integrable (priceField a d m n l) gaussC) :
    sectionCost a d ≤ ∫ z, priceField a d m n l z ∂gaussC := by
  have hk (s : ℂ) : Integrable
      (fun z ↦ ‖translated a (d 0) z + expansion (perturb a d s) z‖) gaussC :=
    ((translated_int a (d 0)).add (expansion_int (perturb a d s))).norm
  rw [← signedCost_sum, signedCost, signedCost, ← integral_add (hk 1) (hk (-1))]
  refine integral_mono_ae ((hk 1).add (hk (-1))) hi (Filter.Eventually.of_forall fun z ↦ ?_)
  have h : expansion (perturb a d 1) z + expansion (perturb a d (-1)) z =
      2 * expansion (evenCoeffs a d) z := by
    simp [expansion, evenCoeffs, perturb, Fin.sum_univ_six]
    ring
  have hh := price_upper (hm z) (hn z) (evenPart a d z) (oddPart a d z) (hl z)
  rw [show evenPart a d z + oddPart a d z =
        translated a (d 0) z + expansion (perturb a d 1) z by unfold evenPart oddPart; ring,
    show evenPart a d z - oddPart a d z =
        translated a (d 0) z + expansion (perturb a d (-1)) z by
      unfold evenPart oddPart
      linear_combination -h] at hh
  exact hh

end

end Grothe.LowerAnalytic.HalfTilt.Sector
