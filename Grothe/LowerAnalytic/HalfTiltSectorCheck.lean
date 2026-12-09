import Grothe.LowerAnalytic.HalfTiltODEEntries
import Grothe.LowerAnalytic.HalfTiltODEProjected
import Grothe.LowerAnalytic.HalfTiltSectorAngles
import Grothe.LowerAnalytic.HalfTiltSectorCharges
import Grothe.LowerAnalytic.HalfTiltSectorPrice
import Grothe.LowerAnalytic.HalfTiltSectorRectangle
import Grothe.LowerAnalytic.HalfTiltSliceSigned

/-!
# Certifying the six-coefficient comparison on a rectangle

The signed response and the absolute-value integral give the same four
projections as the reference polynomial. Subtract the cost enclosure and
reserve one thousandth of the squared amplitude for the fit error.
The remaining rational calculation is on the unit sphere.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector

open Grothe.Lower Set Radial SectorSOS
open scoped ComplexConjugate

theorem supported {a : TiltRow} (ha : a ∈ profiles) : Supported a.params := by
  simp only [profiles, List.mem_cons, List.not_mem_nil, or_false] at ha
  rcases ha with rfl | rfl | rfl <;> unfold Supported <;> decide +kernel

theorem reference_value {a : TiltRow} (h : a.params.Good) (w : ℝ) (u v : ℂ) :
    reference a w + 2 * variation a w u v = referenceValue h w u.re v.re := by
  obtain ⟨p,q,j,hj⟩ := h.signed_profiles
  have hp := h.projection₁ p (fun t ht ↦ (hj t ht).1.1)
  have hq := h.projection₂ q (fun t ht ↦ (hj t ht).1.2.1)
  rw [reference_angle, variation_angle a w u v p q hp hq]
  simp_rw [hp,hq]
  exact projected_value h a.coord_int w u.re v.re p q j
    (fun t ht ↦ (hj t ht).2.1) (fun t ht ↦ (hj t ht).2.2.1) (fun t ht ↦ (hj t ht).2.2.2)

private theorem small_coords {a : TiltRow} (ha : a ∈ profiles) :
    |(frame a).ea| + |(frame a).eb| ≤ 2 ∧ |(frame a).ec| ≤ 2 := by
  simp only [profiles, List.mem_cons, List.not_mem_nil, or_false] at ha
  rcases ha with rfl | rfl | rfl <;> decide +kernel

private theorem unit_coord {x : Fin 10 → ℝ} (hx : ∑ i, x i^2 = 1) (i : Fin 10) :
    |x i| ≤ 1 := by
  have he : x i^2 ≤ 1 := hx ▸ Finset.single_le_sum (f := fun j ↦ x j^2)
    (fun _ _ ↦ sq_nonneg _) (Finset.mem_univ i)
  nlinarith only [he, sq_abs (x i)]

def terms (a : TiltRow) (f : Fit) (m n : Price) : List Entry :=
  referenceEntries (frame a).ea (frame a).eb (frame a).ec f ++ charges (priceTerms a) m n

theorem lower_reference {a : TiltRow} (ha : a ∈ profiles) {w s : ℝ}
    (hw : w ∈ Icc (0 : ℝ) 10) (hs : 0.05 ≤ s)
    (x : Fin 10 → ℝ) (hx : ∑ i, x i^2 = 1)
    {f : Fit} (hf : f ∈ panels a.params) (hwf : w ∈ Icc (f.lo : ℝ) f.hi) :
    let d := rebuild a w s x
    Entry.value (referenceEntries (frame a).ea (frame a).eb (frame a).ec f) x w s ≤
      reference a w + 2 * variation a w (d 1) (d 2) + s^2 := by
  intro d
  let h := SliceParam.good_params ha
  have hs' : 0 ≤ s := le_trans (by norm_num) hs
  have hu : (d 1).re = s*((frame a).ea*x 0 + (frame a).eb*x 1) := by
    simp [d, rebuild_one, pair, Complex.mul_re]
  have hv : (d 2).re = s*(frame a).ec*x 1 := by
    simp [d, rebuild_two, pair, Complex.mul_re, mul_assoc]
  have hb (r : ℚ) (i : Fin 10) : |(r : ℝ) * x i| ≤ |(r : ℝ)| := by
    rw [abs_mul]
    exact mul_le_of_le_one_right (abs_nonneg _) (unit_coord hx i)
  obtain ⟨h₁,h₂⟩ := small_coords ha
  have hu' : |(d 1).re| ≤ 2*s := by
    rw [hu, abs_mul, abs_of_nonneg hs', mul_comm (2:ℝ)]
    exact mul_le_mul_of_nonneg_left ((abs_add_le _ _).trans
      ((add_le_add (hb _ _) (hb _ _)).trans (by exact_mod_cast h₁))) hs'
  have hv' : |(d 2).re| ≤ 2*s := by
    rw [hv, mul_assoc, abs_mul, abs_of_nonneg hs', mul_comm (2:ℝ)]
    exact mul_le_mul_of_nonneg_left ((hb _ _).trans (by exact_mod_cast h₂)) hs'
  have he := (abs_le.mp (panel_error h (supported ha) hf hw hwf hs hu' hv')).1
  rw [← reference_value h, hu, hv] at he
  rw [value_referenceEntries]
  linarith only [he]

theorem rectangle_of_check {a : TiltRow} (ha : a ∈ profiles) {f : Fit}
    (hf : f ∈ panels a.params) {m n : Price} (hm : m.Pos) (hn : n.Pos)
    (hr : (priceTerms a).all Weighted.inRange = true)
    (B : Window) (g : Fin 7 → Fin 7 → Entry.Proof)
    (hc : Entry.check (terms a f m n) B g = true)
    {w s : ℝ} (hw : w ∈ Icc (0 : ℝ) 10) (hs : 0.05 ≤ s)
    (hwf : w ∈ Icc (f.lo : ℝ) f.hi)
    (hwB : w ∈ Icc (B.a : ℝ) B.b) (hsB : s ∈ Icc (B.c : ℝ) B.d) :
    rectangleClaim a w s := by
  intro x hx d
  have ht := Entry.sound _ B g hc x hx hwB hsB
  rw [terms, Entry.value_append] at ht
  have hu := charges_le _ m n hr x hw.1 (le_trans (by norm_num) hs)
  have hl := lower_reference ha hw hs x hx hf hwf
  dsimp only at hl
  exact (sectionCost_le_total a m n hm hn x hx w s).trans (by linarith only [hl, hu, ht])

end Grothe.LowerAnalytic.HalfTilt.Sector
