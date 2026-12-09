import Grothe.LowerAnalytic.HalfTiltSectorPanelGeometry
import Grothe.LowerAnalytic.HalfTiltSectorPanelShiftPair
import Grothe.LowerAnalytic.HalfTiltSectorFrameCap

/-!
# A shifted price at a parameter vertex

On each cell the two signs use the same reciprocal slope and interpolation
node. The six weights pay respectively for the quadratic tangent, its
constant correction, the new linear term, the slope and the two highest
powers of the real projection. Off the tree only the first weight remains.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel.Vertex

open Grothe.Lower

def ceiling (a : TiltRow) (w s : ℚ) (c : Cell) : ℚ :=
  (Slab.mk w w s 0).upper a c * (s^2*capQ (c.hi^2))

def columns (L g h V : ℚ) : List ℚ :=
  let K := L*g^4/((1-g^2*V)*(1-g*h)^2)
  let A := L+K*V*h^2
  let B := g*A-2*K*V*h
  let C := g*B+K*(V-h^2)
  let D := g*C+2*K*h
  [1/L,A-1/L,B,g/L,C,D]

def testCell (a : TiltRow) (w s : ℚ) (c : Cell) (q : Quote) : Bool :=
  let V := ceiling a w s c
  decide (0 < q.m ∧ q.g^2*V < 1 ∧ q.g*q.l ≠ 1 ∧ q.columns = columns q.m q.g q.l V)

noncomputable section

def base (f : ℕ → ℝ) (X : ℂ) : ℝ := f 0*(‖X‖^2+1)+f 1

def slope (f : ℕ → ℝ) (X : ℂ) : ℝ := 2*f 0+f 2-‖X‖^2*f 3

def higher (f : ℕ → ℝ) (X d : ℂ) : ℝ :=
  panelForm (f 0) (f 4-2*f 3) (-(f 3)) (f 5) X d

def major (f : ℕ → ℝ) (X d : ℂ) : ℝ :=
  base f X + slope f X * hre X d + higher f X d

private theorem scale_bound {L g V A B C D : ℝ} (hL : 0 < L)
    (hb : ShiftBound L g V A B C D) (X d : ℂ) (hc : (hre X d)^2 ≤ V)
    (f : ℕ → ℝ) (h0 : f 0 = 1/L) (h1 : f 1 = A-1/L) (h2 : f 2 = B)
    (h3 : f 3 = g/L) (h4 : f 4 = C) (h5 : f 5 = D) :
    2*‖X+d‖ ≤ major f X d := by
  apply le_of_mul_le_mul_left _ hL
  refine (shift_panel hb X d hc).trans_eq ?_
  rw [major, base, slope, higher, form_identity, form_identity, h0, h1, h2, h3, h4, h5]
  field_simp
  ring

private theorem cell_bound (q : Quote) (V : ℚ) (hL : 0 < q.m)
    (hV : q.g^2*V < 1) (hh : q.g*q.l ≠ 1) (he : q.columns = columns q.m q.g q.l V)
    (X d : ℂ) (hc : (hre X d)^2 ≤ (V : ℝ)) :
    2*‖X+d‖ ≤ major (fun i ↦ (q.wt i : ℝ)) X d := by
  let L : ℝ := q.m
  let g : ℝ := q.g
  let h : ℝ := q.l
  have hm : 0 < L := by dsimp [L]; exact_mod_cast hL
  have ht : g^2*(V : ℝ) < 1 := by dsimp [g]; exact_mod_cast hV
  have hn : g*h ≠ 1 := by dsimp [g, h]; exact_mod_cast hh
  have hD : 0 < (1-g^2*(V : ℝ))*(1-g*h)^2 :=
    mul_pos (sub_pos.mpr ht) (sq_pos_of_ne_zero (sub_ne_zero.mpr (Ne.symm hn)))
  let K := L*g^4/((1-g^2*(V : ℝ))*(1-g*h)^2)
  have hk : 0 ≤ K := div_nonneg (by positivity) hD.le
  have hu := shiftBound_of_K hm ht hk (le_of_eq (div_mul_cancel₀ _ hD.ne').symm)
  refine scale_bound hm hu X d hc _ ?_ ?_ ?_ ?_ ?_ ?_ <;>
    simp [Quote.wt, he, columns, K, L, g, h]

private theorem tail_bound (X d : ℂ) :
    2*‖X+d‖ ≤ major (fun i ↦ if i = 0 then 1 else 0) X d := by
  have hb : ShiftBound 1 0 (hre X d ^ 2) 1 0 0 0 := by
    intro c y _
    nlinarith only [sq_nonneg (y-1)]
  exact scale_bound one_pos hb X d le_rfl _ (by norm_num) (by norm_num)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num)

theorem major_bound {a : TiltRow} (ha : a ∈ profiles) {w s : ℚ} (hw : 0 ≤ w)
    {t : Tree} (ht : t.check Cell.root (testCell a w s) = true) (z d : ℂ)
    (hd : ‖d‖^2 ≤ (s : ℝ)^2*radiusCap (Complex.normSq z)) :
    2*‖translated a (w : ℝ) z+d‖ ≤
      major (fun i ↦ t.weight i z) (translated a (w : ℝ) z) d := by
  obtain ⟨hout,hin⟩ := t.select Cell.root Cell.root_valid z _ ht
  rcases lt_or_ge ‖z‖ 6 with hz | hz
  · obtain ⟨c,q,hc,hz',hf,hq⟩ := hin (by rw [Cell.ind_root, ite_eq_left hz])
    have he : (fun i ↦ t.weight i z) = fun i ↦ (q.wt i : ℝ) := by
      funext i
      rw [Tree.weight, hq (fun r ↦ (r.wt i : ℝ))]
      simp [tailInd, not_le.mpr hz]
    simp only [testCell, decide_eq_true_eq] at hf
    rw [he]
    apply cell_bound q _ hf.1 hf.2.1 hf.2.2.1 hf.2.2.2
    have hu := (Slab.bounds (B := ⟨w,w,s,0⟩) ha (by exact_mod_cast hw)
      (w := (w : ℝ)) ⟨le_rfl,le_rfl⟩ hc hz').2
    have hv := hd.trans (mul_le_mul_of_nonneg_left (cap_upper hc hz') (sq_nonneg _))
    rw [ceiling, Rat.cast_mul, Rat.cast_mul, Rat.cast_pow, ← sq_abs]
    refine (pow_le_pow_left₀ (abs_nonneg _) (abs_hre_le _ _) 2).trans ?_
    rw [mul_pow]
    exact mul_le_mul hu hv (sq_nonneg _) ((sq_nonneg _).trans hu)
  · have he : (fun i ↦ t.weight i z) = fun i ↦ if i = 0 then 1 else 0 := by
      funext i
      rw [Tree.weight, hout (by rw [Cell.ind_root, ite_eq_right (not_lt.mpr hz)])
        (fun r ↦ (r.wt i : ℝ))]
      simp [tailInd, hz]
    rw [he]
    exact tail_bound _ _

end

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel.Vertex
