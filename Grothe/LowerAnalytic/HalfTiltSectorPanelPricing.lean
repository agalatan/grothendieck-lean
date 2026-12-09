import Grothe.LowerAnalytic.HalfTiltSectorPanelAlgebra
import Grothe.LowerAnalytic.HalfTiltSectorPanelGeometry

/-!
# Reconstructing the price from twelve scalar weights

A common leaf supplies all four powers of the reciprocal parameter.
Outside the bounded tree only the constant weight survives.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel

open Grothe.Lower

noncomputable section

def Tree.param (t : Tree) (i : ℕ) (u : ℝ) (z : ℂ) : ℝ :=
  t.weight (3*i) z + t.weight (3*i+1) z * u + t.weight (3*i+2) z * u^2

def Tree.price (t : Tree) (B : Slab) (x d e z : ℂ) : ℝ :=
  let u := ‖x‖^2
  let V := (B.S : ℝ)^2*radiusCap (Complex.normSq z)
  let A := t.param 0 u z
  let G := t.param 1 u z
  let H := t.param 2 u z
  let L := t.param 3 u z
  let P := fun y ↦ panelForm A (-2*G+(u+V)*H) (-G) (2*H-u*L) x y
  (P d+P e)/2

private theorem param_leaf {t : Tree} {q : Quote} {z : ℂ}
    (h : ∀ i, t.weight i z = (q.panelWt i : ℝ)) (hm : 0 < (q.m : ℝ)) (u : ℝ) (i : ℕ) :
    t.param i u z = panelInv q.l q.m u * (q.g : ℝ)^i := by
  rw [Tree.param, h, h, h, panelInv_coeff _ _ _ hm]
  simp only [Quote.panelWt, show 3*i%3 = 0 by omega, show 3*i/3 = i by omega,
    show (3*i+1)%3 = 1 by omega, show (3*i+1)/3 = i by omega,
    show (3*i+2)%3 = 2 by omega, show (3*i+2)/3 = i by omega, Quote.coeff]
  push_cast
  ring

private theorem price_leaf {t : Tree} {q : Quote} {z : ℂ}
    (h : ∀ i, t.weight i z = (q.panelWt i : ℝ)) (hm : 0 < (q.m : ℝ))
    (B : Slab) (x d e : ℂ) :
    let V := (B.S : ℝ)^2*radiusCap (Complex.normSq z)
    panelInv q.l q.m (‖x‖^2) *
      (panelPrice q.g (‖x‖^2) (hre x d) (‖d‖^2) V +
       panelPrice q.g (‖x‖^2) (hre x e) (‖e‖^2) V) = 2*t.price B x d e z := by
  dsimp only [Tree.price]
  rw [mul_add, panel_form, panel_form]
  simp only [param_leaf h hm, pow_zero, pow_one, mul_one]
  ring_nf

theorem Tree.priced {a : TiltRow} (ha : a ∈ profiles) {B : Slab} {t : Tree}
    (ht : t.check Cell.root (B.test a) = true)
    (hlo : 0 ≤ (B.lo : ℝ)) (hhi : (B.hi : ℝ) ≤ 10) {w s : ℝ}
    (hw : w ∈ Set.Icc (B.lo : ℝ) B.hi) (hs : s^2 ≤ (B.S : ℝ)^2) (z d e : ℂ) :
    Priced B.δ (s^2*radiusCap (Complex.normSq z)) (translated a w z) d e
      (t.price B (translated a w z) d e z) := by
  obtain ⟨hout,hin⟩ := t.select Cell.root Cell.root_valid z _ ht
  rcases lt_or_ge ‖z‖ 6 with hz | hz
  · obtain ⟨c,q,hc,hz',hf,hq⟩ := hin (by rw [Cell.ind_root, ite_eq_left hz])
    obtain ⟨hcol,hl,hm,hg,hg',hr⟩ := Slab.test_sound ha hlo hw hc hz' hf
    have hh (i : ℕ) : t.weight i z = (q.panelWt i : ℝ) := by
      rw [Tree.weight, hq (fun r ↦ (r.wt i : ℝ))]
      simp [tailInd, not_le.mpr hz, Quote.wt, hcol]
    have hR : 0 ≤ radiusCap (Complex.normSq z) := by
      have := Complex.normSq_nonneg z
      unfold radiusCap
      positivity
    right
    exact ⟨q.l,q.m,q.g,(B.S : ℝ)^2*radiusCap (Complex.normSq z),
      hl,hm,hg,mul_le_mul_of_nonneg_right hs hR,hg',hr,
      (price_leaf hh (hl.trans_le hm) B (translated a w z) d e).le⟩
  · have hh (i : ℕ) : t.weight i z = if i = 0 then 1 else 0 := by
      rw [Tree.weight, hout (by rw [Cell.ind_root, ite_eq_right (not_lt.mpr hz)])
        (fun r ↦ (r.wt i : ℝ))]
      simp [tailInd, hz]
    have hw' : ‖(w : ℂ)‖ ≤ 10 := by
      rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (hlo.trans hw.1)]
      exact hw.2.trans hhi
    simpa [Tree.price, Tree.param, hh, panelForm] using
      panel_tail ha hw' hz (B.δ : ℝ) (s^2*radiusCap (Complex.normSq z)) d e

end

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel
