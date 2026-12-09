import Grothe.LowerAnalytic.HalfTiltSectorPanelVertex
import Grothe.LowerAnalytic.HalfTiltSectorPanelVertexBound

/-!
# Certifying one affine plane

For a fixed translation and amplitude the absolute value admits a
pointwise shifted price. Integrate its constant and linear terms, and
test the quadratic and cubic terms in the two reflection blocks.
The validity of the six sets of harmonic indices depends only on the row.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel.Vertex

open GrotheKernel Grothe.Interval MeasureTheory

def valid (a : TiltRow) : Bool :=
  let e := evenBasis a
  let o := oddBasis a
  let p := higherOps a
  p.valid e e && p.valid e o && plain (constantOp a) && plain (linearOp a) &&
    fixed Fourier.oneF && admissible (constantOp a) Fourier.oneF &&
    decide (∀ k, fixed (e k) = true ∧ admissible (linearOp a) (e k) = true)

def atPoint (w : ℚ) (L : Lookup) (f : Fourier) : Ival :=
  sumBand fun j ↦ mulI (L.act f j) (ofRatI (w^j.val))

private def rowPlans (a : TiltRow) : Plan 4 × Plan 6 :=
  (plan (evenBasis a) (evenBasis a), plan (evenBasis a) (oddBasis a))

private def sixPlans : Thunk (Plan 4 × Plan 6) := Thunk.mk fun _ ↦ rowPlans .six
private def sevenPlans : Thunk (Plan 4 × Plan 6) := Thunk.mk fun _ ↦ rowPlans .seven
private def peakPlans : Thunk (Plan 4 × Plan 6) := Thunk.mk fun _ ↦ rowPlans .peak

private def plans (a : TiltRow) : Plan 4 × Plan 6 :=
  if a = .six then sixPlans.get else if a = .seven then sevenPlans.get
  else if a = .peak then peakPlans.get else rowPlans a

private theorem plans_eq (a : TiltRow) : plans a = rowPlans a := by
  unfold plans
  split_ifs with h₁ h₂ h₃
  · subst a
    rfl
  · subst a
    rfl
  · subst a
    rfl
  · rfl

def verify (a : TiltRow) (t : Tree) (w s : ℚ) (P : Plane) (cert : Proof) : Bool :=
  let e := evenBasis a
  let Q := plans a
  t.check Cell.root (testCell a w s) && t.momentOK &&
    (let T := t.moments
     let R := (higherOps a).prepare T
     let C := build T (constantOp a)
     let L := build T (linearOp a)
     check (R.withPlan Q.1 1) (R.withPlan Q.2 3) w s (atPoint w C Fourier.oneF)
       (fun k ↦ atPoint w L (e k)) P.p P.q P.r cert)

private theorem atPoint_mem (t : Tree) (ht : t.momentOK = true) (w : ℚ)
    (p : Op) (f : Fourier) (h : admissible p f = true) :
    mem (eval (action t p f) w) (atPoint w (build t.moments p) f) := by
  apply mem_sumBand
  intro j
  refine mem_mul (act_mem t ht p f h j) ?_
  simpa only [Rat.cast_pow] using mem_ofRatI (w^j.val)

set_option maxHeartbeats 800000 in
theorem verify_sound {a : TiltRow} (ha : a ∈ profiles) (hv : valid a = true)
    {t : Tree} {w s : ℚ} (hw : 0 ≤ w) {P : Plane} {cert : Proof}
    (hc : verify a t w s P cert = true) : P.Bound a w s := by
  simp only [verify, plans_eq, rowPlans, Bool.and_eq_true] at hc
  obtain ⟨⟨ht,hm⟩,hb⟩ := hc
  simp only [valid, Bool.and_eq_true, decide_eq_true_eq] at hv
  obtain ⟨⟨⟨⟨⟨⟨he,ho⟩,hp⟩,hq⟩,hf⟩,hg⟩,hl⟩ := hv
  apply bound ha hw ht
  intro x hx
  let e := evenBasis a
  let o := oddBasis a
  let p := higherOps a
  let G := fun z ↦ (kernel t (constantOp a) w z * probe Fourier.oneF z).re
  let H := fun k z ↦ (kernel t (linearOp a) w z * probe (e k) z).re
  let g := eval (action t (constantOp a) Fourier.oneF) w
  let h := fun k ↦ eval (action t (linearOp a) (e k)) w
  have hr₁ := p.represents t e e 1 w he
  have hr₂ := p.represents t e o 3 w ho
  rw [Rat.cast_one] at hr₁
  rw [Rat.cast_ofNat] at hr₂
  have hG : Integrable G gaussC ∧ (∫ z, G z ∂gaussC) = g :=
    action_integral t (constantOp a) Fourier.oneF w hp hf
  have hH : ∀ k, Integrable (H k) gaussC ∧ (∫ z, H k z ∂gaussC) = h k :=
    fun k ↦ action_integral t (linearOp a) (e k) w hq (hl k).1
  have hxy := split_norm x hx
  have hu := check_sound hb (p.encloses t e e 1 he hm) (p.encloses t e o 3 ho hm)
    (atPoint_mem t hm w (constantOp a) Fourier.oneF hg)
    (fun k ↦ atPoint_mem t hm w (linearOp a) (e k) (hl k).2) (evenX x) (oddX x) hxy
  exact affine_bound hr₁ hr₂ hG hH (evenX x) (oddX x) hxy hu

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel.Vertex
