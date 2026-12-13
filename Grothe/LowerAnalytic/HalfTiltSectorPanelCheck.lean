import Grothe.LowerAnalytic.HalfTiltSectorPanelBasis
import Grothe.LowerAnalytic.HalfTiltSectorPanelCover
import Grothe.LowerAnalytic.HalfTiltSectorPanelMatrices
import Grothe.LowerAnalytic.HalfTiltSectorPanelMeasurable
import Grothe.LowerAnalytic.HalfTiltSectorPanelOperators
import Grothe.LowerAnalytic.HalfTiltSectorRectangle

/-!
# Certifying the small-amplitude and exterior parts of the sector

A slab has a common tree of pointwise majorants and a pair of finite
matrix tests. The geometry and the integrated price use exactly the same
weights. In the exterior slabs the reciprocal correction is zero, so
the test covers the full range of amplitudes.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel

open MeasureTheory GrotheKernel

def Slab.verify (B : Slab) (a : TiltRow) (t : Tree) : Bool :=
  let p := ops a B
  let e := evenBasis a
  let o := oddBasis a
  decide (0 ≤ B.S) && t.check Cell.root (B.test a) && t.momentOK &&
    p.valid e e && p.valid e o && p.checked t e o B.lo B.hi B.S (1-2*B.δ)

def run (a : TiltRow) (r : Slab × ℚ) : Bool := r.1.verify a (r.1.tree a r.2)

noncomputable section

private theorem price_paired (t : Tree) (a : TiltRow) (B : Slab) (w s : ℝ) (x : Fin 10 → ℝ) :
    let d := rebuild a w s x
    (fun z ↦ t.price B (translated a w z)
      (HalfTilt.expansion (perturb a d 1) z) (HalfTilt.expansion (perturb a d (-1)) z) z) =
    paired ((ops a B).apply t w) (fun i ↦ probe (evenBasis a i))
      (fun i ↦ probe (oddBasis a i)) s (evenX x) (oddX x) := by
  dsimp only
  funext z
  rw [price_ops, perturb_eq, perturb_eq, one_mul, neg_one_mul, ← sub_eq_add_neg]
  rfl

theorem Slab.sound {a : TiltRow} (ha : a ∈ profiles) {B : Slab} {t : Tree}
    (hc : B.verify a t = true) (hlo : 0 ≤ (B.lo : ℝ)) (hhi : (B.hi : ℝ) ≤ 10)
    (hδ : 1/125 ≤ (B.δ : ℝ)) {w s : ℝ} (hw : w ∈ Set.Icc (B.lo : ℝ) B.hi)
    (hs : 0 ≤ s) (hS : s^2 ≤ (B.S : ℝ)^2) : rectangleClaim a w s := by
  intro x hx
  simp only [Slab.verify, Bool.and_eq_true, decide_eq_true_eq] at hc
  obtain ⟨⟨⟨⟨⟨h0,ht⟩,hm⟩,he⟩,ho⟩,hp⟩ := hc
  have h0' : 0 ≤ (B.S : ℝ) := by exact_mod_cast h0
  have hs' : s ∈ Set.Icc (0 : ℝ) B.S := ⟨hs, by nlinarith only [h0',hS]⟩
  obtain ⟨hi,hb⟩ := (ops a B).checked_sound t (evenBasis a) (oddBasis a)
    hp he ho hm hw hs' (evenX x) (oddX x) (split_norm x hx)
  rw [← price_paired] at hi hb
  push_cast at hb
  exact sector_of_panel ha w s x hx hδ _ (t.price_measurable B a w (rebuild a w s x))
    hi (fun z ↦ Tree.priced ha ht hlo hhi hw hS z _ _) hb

theorem outer_of_check {a : TiltRow} (ha : a ∈ profiles)
    (hc : slabs.all (run a) = true) {w s : ℝ}
    (hw : w ∈ Set.Icc (0 : ℝ) 10) (hs : s ∈ Set.Icc (0 : ℝ) 4.8)
    (h : s ≤ 0.05 ∨ 2.6 ≤ w) : rectangleClaim a w s := by
  obtain ⟨r,hr,hlo,hhi,hδ,hw',hs'⟩ := slabs_cover hw hs h
  exact Slab.sound ha (B := r.1) (t := r.1.tree a r.2)
    (List.all_eq_true.mp hc r hr) hlo hhi hδ hw' hs.1 hs'

end

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel
