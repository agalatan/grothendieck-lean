import Grothe.LowerAnalytic.HalfTiltSectorFields
import Grothe.LowerAnalytic.HalfTiltSectorTransform

/-!
# The polynomial upper bound in normalized sector coordinates

The table with the two positive nodes is used for the whole rectangle.
Consequently translation and amplitude occur only as the powers stored
on the individual terms, independently of the scalar moment evaluations.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector

open Grothe.Lower MeasureTheory

namespace Fourier

def components (j : ℕ) (u v h l : Fourier) : Fourier :=
  match j with
  | 0 => oneF
  | 1 => add u v
  | 2 => sub (add (add (add (square u) (scale 2 (product u v))) (scale 4 h)) (product l v))
      (scale (1/4) (square l))
  | 3 => add (add (add (add (add (product (square u) u) (scale 3 (product (square u) v)))
      (scale 12 (product u h))) (scale 3 (product (product u l) v))) (product (square l) v))
      (scale 12 (product l h))
  | _ => []

def row (a : TiltRow) (j : ℕ) : Fourier :=
  let X := evenF a
  let Y := oddF a
  collect (components j (energy X) (energy Y) (square (pairing X Y)) (cap a))

theorem eval_components (j : ℕ) (u v h l : Fourier) (x : Fin 10 → ℝ) (w s : ℝ) (z : ℂ)
    {U V H L : ℝ} (hu : eval u x w s z = (U : ℂ)) (hv : eval v x w s z = (V : ℂ))
    (hh : eval h x w s z = (H : ℂ)) (hl : eval l x w s z = (L : ℂ)) :
    eval (components j u v h l) x w s z = (part j U V H L : ℂ) := by
  match j with
  | 0 | 1 | 2 | 3 | _+4 =>
    simp only [components, part, eval_oneF, eval_add, eval_scale, eval_product, eval_sub,
      eval_square, eval_nil, hu, hv, hh, hl]
    push_cast
    ring

theorem eval_row (a : TiltRow) (j : ℕ) (x : Fin 10 → ℝ) (w s : ℝ) (z : ℂ) :
    let d := rebuild a w s x
    let X := evenPart a d z
    let Y := oddPart a d z
    (eval (row a j) x w s z).re =
      part j (‖X‖^2) (‖Y‖^2) ((hre X Y)^2) (capValue a x w s z) := by
  dsimp only [row]
  rw [eval_collect]
  have hp := eval_components j (energy (evenF a)) (energy (oddF a))
    (square (pairing (evenF a) (oddF a))) (cap a) x w s z
    (eval_energy x w s z _) (eval_energy x w s z _)
    (H := (hre (eval (evenF a) x w s z) (eval (oddF a) x w s z))^2)
    (by rw [eval_square, eval_pairing, Complex.ofReal_pow]) (eval_cap x w s z a)
  rw [hp, Complex.ofReal_re, eval_evenF, eval_oddF]

end Fourier

def priceTerms (a : TiltRow) : List Weighted :=
  (Fourier.row a 0).map (Weighted.mk 0) ++ (Fourier.row a 1).map (Weighted.mk 1) ++
    (Fourier.row a 2).map (Weighted.mk 2) ++ (Fourier.row a 3).map (Weighted.mk 3)

theorem sectionCost_le_total (a : TiltRow) (m n : Price) (hm : m.Pos) (hn : n.Pos)
    (x : Fin 10 → ℝ) (hx : ∑ i, x i^2 = 1) (w s : ℝ) :
    sectionCost a (rebuild a w s x) ≤ total (priceTerms a) m n x w s := by
  let F (j : ℕ) (z : ℂ) := W j (m.eval z) (n.eval z) *
    (Fourier.eval (Fourier.row a j) x w s z).re
  have hh (j : ℕ) : Integrable (F j) gaussC ∧ (∫ z, F j z ∂gaussC) =
      total ((Fourier.row a j).map (Weighted.mk j)) m n x w s :=
    integral_fourier j (Fourier.row a j) m n x w s
  have he : priceField a (rebuild a w s x) m.eval n.eval (Fourier.capValue a x w s) =
      fun z ↦ F 0 z + F 1 z + F 2 z + F 3 z := by
    funext z
    simp only [F, Fourier.eval_row, priceField, price]
  have h0 := (hh 0).1
  have h1 := (hh 1).1
  have h2 := (hh 2).1
  have h3 := (hh 3).1
  have hi : Integrable (fun z ↦ F 0 z + F 1 z + F 2 z + F 3 z) gaussC :=
    ((h0.add h1).add h2).add h3
  rw [← he] at hi
  refine (sectionCost_le_price (Price.pos hm) (Price.pos hn)
    (fun z ↦ Fourier.cap_bound x w s z a hx) hi).trans_eq ?_
  have h01 : Integrable (fun z ↦ F 0 z + F 1 z) gaussC := h0.add h1
  have h012 : Integrable (fun z ↦ F 0 z + F 1 z + F 2 z) gaussC := h01.add h2
  rw [he, integral_add h012 h3, integral_add h01 h2,
    integral_add h0 h1, (hh 0).2, (hh 1).2, (hh 2).2, (hh 3).2]
  simp only [total, priceTerms, List.map_append, List.sum_append]

end Grothe.LowerAnalytic.HalfTilt.Sector
