import Grothe.LowerAnalytic.HalfTiltSectorPanelConvex
import Grothe.LowerAnalytic.HalfTiltSectorCheck

/-!
# Certifying a rectangle from four vertex estimates

Convexity bounds the section cost by the bilinear interpolation of its
vertex planes. Along each horizontal edge the fitted reference is a
polynomial. We compare it with the chord at the four corners of the
square of possible real coordinates. Along a vertical segment the only
loss is the interpolation error of the quadratic allowance.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel

open Grothe.Lower Set Radial

private def Plane.atQ (P : Plane) (i j : ℚ) : ℚ := P.p + P.q*i + P.r*j

private def gap (a : TiltRow) (f : Fit) (l h s m : ℚ) (P Q : Plane) (i j : ℚ) : Coeff :=
  let z := frame a
  let p := addLq f.P (addLq (scaleL (s*(z.ea*i+z.eb*j)) f.Q)
    (addLq (scaleL (s*z.ec*j) f.R) [999/1000*s^2-m]))
  addLq (scaleL (h-l) p) [l*Q.atQ i j-h*P.atQ i j, P.atQ i j-Q.atQ i j]

private def edge (a : TiltRow) (f : Fit) (l h s m : ℚ) (P Q : Plane) : Bool :=
  let test := fun i j ↦ posCert (gap a f l h s m P Q i j) l h
  test (-1) (-1) && test 1 (-1) && test (-1) 1 && test 1 1

def guard (a : TiltRow) (f : Fit) (l h c d : ℚ) (P Q R S : Plane) : Bool :=
  let m := (d-c)^2/4
  decide (0 ≤ l ∧ l < h ∧ h ≤ 10 ∧ 0.05 ≤ c ∧ c < d ∧ f.lo ≤ l ∧ h ≤ f.hi) &&
    edge a f l h c m P Q && edge a f l h d m R S

noncomputable section

private theorem unit {x : Fin 10 → ℝ} (hx : ∑ i, x i^2 = 1) (i : Fin 10) :
    |x i| ≤ 1 := by
  have he : x i^2 ≤ 1 := hx ▸ Finset.single_le_sum (f := fun j ↦ x j^2)
    (fun _ _ ↦ sq_nonneg _) (Finset.mem_univ i)
  nlinarith only [he, sq_abs (x i)]

private theorem affine {x A B : ℝ} (hx : |x| ≤ 1)
    (hl : 0 ≤ A+B*(-1)) (hr : 0 ≤ A+B*1) : 0 ≤ A+B*x := by
  obtain ⟨hlx, hrx⟩ := abs_le.mp hx
  linarith only [mul_nonneg (sub_nonneg.mpr hrx) hl, mul_nonneg (sub_nonneg.mpr hlx) hr]

private theorem square {x y A B C : ℝ} (hx : |x| ≤ 1) (hy : |y| ≤ 1)
    (h₁ : 0 ≤ A+B*(-1)+C*(-1)) (h₂ : 0 ≤ A+B*1+C*(-1))
    (h₃ : 0 ≤ A+B*(-1)+C*1) (h₄ : 0 ≤ A+B*1+C*1) : 0 ≤ A+B*x+C*y := by
  apply affine hy
  · rw [add_right_comm]
    apply affine hx <;> rw [add_right_comm] <;> assumption
  · rw [add_right_comm]
    apply affine hx <;> rw [add_right_comm] <;> assumption

private def fitVal (a : TiltRow) (f : Fit) (x : Fin 10 → ℝ) (w s : ℝ) : ℝ :=
  val f.P w + (s*((frame a).ea*x 0 + (frame a).eb*x 1))*val f.Q w +
    (s*(frame a).ec*x 1)*val f.R w + 0.999*s^2

set_option maxHeartbeats 600000 in
private theorem edge_sound {a : TiltRow} {f : Fit} {l h s m : ℚ} {P Q : Plane}
    (he : edge a f l h s m P Q = true)
    {w : ℝ} (hw : w ∈ Icc (l : ℝ) h) (x : Fin 10 → ℝ) (hx : ∑ i, x i^2 = 1) :
    ((h : ℝ)-w)*P.eval x + (w-l)*Q.eval x ≤
      ((h : ℝ)-l)*(fitVal a f x w s-m) := by
  let A : ℝ := ((h : ℝ)-l)*(val f.P w+0.999*(s : ℝ)^2-m) - (h-w)*P.p - (w-l)*Q.p
  let B : ℝ := ((h : ℝ)-l)*s*(frame a).ea*val f.Q w - (h-w)*P.q - (w-l)*Q.q
  let C : ℝ := ((h : ℝ)-l)*s*((frame a).eb*val f.Q w+(frame a).ec*val f.R w) -
    (h-w)*P.r - (w-l)*Q.r
  have H (i j : ℚ) (ht : posCert (gap a f l h s m P Q i j) l h = true) :
      0 ≤ A+B*i+C*j := by
    have hh : 0 ≤ val (gap a f l h s m P Q i j) w := posCert_sound _ _ _ ht w hw.1 hw.2
    simp only [gap, Plane.atQ, val_add, val_scale, val_cons, val_nil] at hh
    push_cast at hh
    dsimp only [A, B, C]
    linarith only [hh]
  simp only [edge, Bool.and_eq_true] at he
  obtain ⟨⟨⟨h₁,h₂⟩,h₃⟩,h₄⟩ := he
  have h₁' := H _ _ h₁
  have h₂' := H _ _ h₂
  have h₃' := H _ _ h₃
  have h₄' := H _ _ h₄
  norm_num only [Rat.cast_neg, Rat.cast_one] at h₁' h₂' h₃' h₄'
  have H' := square (unit hx 0) (unit hx 1) h₁' h₂' h₃' h₄'
  dsimp only [A, B, C] at H'
  unfold fitVal Plane.eval
  linarith only [H']

private theorem interpolate {l h w : ℝ} (hlh : l < h) (hw : w ∈ Icc l h) :
    ∃ t : ℝ, 0 ≤ t ∧ t ≤ 1 ∧ w = (1-t)*l + t*h := by
  have hh := sub_pos.mpr hlh
  refine ⟨(w-l)/(h-l), div_nonneg (sub_nonneg.mpr hw.1) hh.le,
    (div_le_one hh).mpr (by linarith only [hw.2]), ?_⟩
  field_simp
  ring

private theorem edge_cost {a : TiltRow} {f : Fit} {l h s m : ℚ} {P Q : Plane}
    (he : edge a f l h s m P Q = true) (hp : P.Bound a l s) (hq : Q.Bound a h s)
    (hlh : (l : ℝ) < h) {w : ℝ} (hw : w ∈ Icc (l : ℝ) h)
    (x : Fin 10 → ℝ) (hx : ∑ i, x i^2 = 1) :
    sectionCost a (rebuild a w s x) ≤ fitVal a f x w s-m := by
  have hb := edge_sound he hw x hx
  obtain ⟨t,ht,ht',hw'⟩ := interpolate hlh hw
  have hc := convex_cost a x ht ht' l s h s
  rw [← hw', show (1-t)*(s : ℝ)+t*s=s by ring] at hc
  refine hc.trans ((add_le_add (mul_le_mul_of_nonneg_left (hp x hx) (sub_nonneg.mpr ht'))
    (mul_le_mul_of_nonneg_left (hq x hx) ht)).trans ?_)
  apply le_of_mul_le_mul_left _ (sub_pos.mpr hlh)
  rw [hw'] at hb ⊢
  linarith only [hb]

private theorem quad {c d t : ℝ} (ht : 0 ≤ t) (ht' : t ≤ 1) :
    (1-t)*(0.999*c^2) + t*(0.999*d^2) - (d-c)^2/4 ≤
      0.999*((1-t)*c+t*d)^2 := by
  linarith only [sq_nonneg ((t-1/2)*(d-c)),
    mul_nonneg (mul_nonneg ht (sub_nonneg.mpr ht')) (sq_nonneg (d-c))]

theorem rectangle_of_guard {a : TiltRow} (ha : a ∈ profiles) {f : Fit}
    (hf : f ∈ panels a.params) {l h c d : ℚ} {P Q R S : Plane}
    (hg : guard a f l h c d P Q R S = true)
    (hp : P.Bound a l c) (hq : Q.Bound a h c) (hr : R.Bound a l d) (hs : S.Bound a h d)
    {w s : ℝ} (hw : w ∈ Icc (l : ℝ) h) (hv : s ∈ Icc (c : ℝ) d) :
    rectangleClaim a w s := by
  simp only [guard, Bool.and_eq_true, decide_eq_true_eq] at hg
  obtain ⟨⟨hB,hc⟩,hd⟩ := hg
  have hB' : 0 ≤ (l : ℝ) ∧ (l : ℝ) < h ∧ (h : ℝ) ≤ 10 ∧
      0.05 ≤ (c : ℝ) ∧ (c : ℝ) < d ∧ (f.lo : ℝ) ≤ l ∧ (h : ℝ) ≤ f.hi := by
    rw [show (0.05 : ℝ) = ((0.05 : ℚ) : ℝ) by norm_num]
    exact_mod_cast hB
  obtain ⟨hl,hlh,hh,hc',hcd,hlf,hhf⟩ := hB'
  intro x hx D
  have H := lower_reference ha ⟨hl.trans hw.1,hw.2.trans hh⟩ (hc'.trans hv.1) x hx hf
    ⟨hlf.trans hw.1,hw.2.trans hhf⟩
  dsimp only at H
  rw [value_referenceEntries] at H
  refine le_trans ?_ H
  have h₁ := edge_cost hc hp hq hlh hw x hx
  have h₂ := edge_cost hd hr hs hlh hw x hx
  obtain ⟨t,ht,ht',hsv⟩ := interpolate hcd hv
  have hcost := convex_cost a x ht ht' w c w d
  rw [← hsv, show (1-t)*w+t*w=w by ring] at hcost
  refine hcost.trans ((add_le_add (mul_le_mul_of_nonneg_left h₁ (sub_nonneg.mpr ht'))
    (mul_le_mul_of_nonneg_left h₂ ht)).trans ?_)
  unfold fitVal
  rw [hsv]
  push_cast
  linarith only [quad (c := c) (d := d) ht ht']

/-- In the first strip the small-amplitude proof provides the whole lower edge. -/
def startGuard (a : TiltRow) (f : Fit) (l h d : ℚ) (R S : Plane) : Bool :=
  decide (0 ≤ l ∧ l < h ∧ h ≤ 10 ∧ 0.05 < d ∧ f.lo ≤ l ∧ h ≤ f.hi) &&
    edge a f l h d ((d-0.05)^2) R S

private def targetAt (a : TiltRow) (w : ℝ) (x : Fin 10 → ℝ) (s : ℝ) : ℝ :=
  let D := rebuild a w s x
  reference a w + 2 * variation a w (D 1) (D 2) + s^2

private theorem target_interp {a : TiltRow} (ha : a ∈ profiles) (w : ℝ)
    (x : Fin 10 → ℝ) (c d t : ℝ) :
    (1-t)*targetAt a w x c + t*(targetAt a w x d-(d-c)^2) ≤
      targetAt a w x ((1-t)*c+t*d) := by
  have hr := reference_value (SliceParam.good_params ha) w
  simp only [targetAt, hr, rebuild_one, rebuild_two, Complex.mul_re,
    Complex.ofReal_re, Complex.ofReal_im, zero_mul, sub_zero, referenceValue]
  linarith only [sq_nonneg (t*(d-c))]

theorem rectangle_of_startGuard {a : TiltRow} (ha : a ∈ profiles) {f : Fit}
    (hf : f ∈ panels a.params) {l h d : ℚ} {R S : Plane}
    (hg : startGuard a f l h d R S = true)
    (hr : R.Bound a l d) (hs : S.Bound a h d)
    {w s : ℝ} (h₀ : rectangleClaim a w 0.05)
    (hw : w ∈ Icc (l : ℝ) h) (hv : s ∈ Icc (0.05 : ℝ) d) :
    rectangleClaim a w s := by
  simp only [startGuard, Bool.and_eq_true, decide_eq_true_eq] at hg
  obtain ⟨hB,hd⟩ := hg
  have hB' : 0 ≤ (l : ℝ) ∧ (l : ℝ) < h ∧ (h : ℝ) ≤ 10 ∧
      0.05 < (d : ℝ) ∧ (f.lo : ℝ) ≤ l ∧ (h : ℝ) ≤ f.hi := by
    rw [show (0.05 : ℝ) = ((0.05 : ℚ) : ℝ) by norm_num]
    exact_mod_cast hB
  obtain ⟨hl,hlh,hh,hcd,hlf,hhf⟩ := hB'
  intro x hx D
  have H := lower_reference ha ⟨hl.trans hw.1,hw.2.trans hh⟩ hcd.le x hx hf
    ⟨hlf.trans hw.1,hw.2.trans hhf⟩
  dsimp only at H
  rw [value_referenceEntries] at H
  have hu : sectionCost a (rebuild a w d x) ≤ targetAt a w x d - ((d : ℝ)-0.05)^2 := by
    have he := edge_cost hd hr hs hlh hw x hx
    unfold fitVal at he
    norm_num at he
    unfold targetAt
    dsimp only
    linarith only [he,H]
  obtain ⟨t,ht,ht',hsv⟩ := interpolate hcd hv
  have hc := convex_cost a x ht ht' w 0.05 w d
  rw [← hsv, show (1-t)*w+t*w=w by ring] at hc
  have htgt := target_interp ha w x 0.05 d t
  rw [← hsv] at htgt
  exact hc.trans ((add_le_add (mul_le_mul_of_nonneg_left (h₀ x hx) (sub_nonneg.mpr ht'))
    (mul_le_mul_of_nonneg_left hu ht)).trans htgt)

end

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel
