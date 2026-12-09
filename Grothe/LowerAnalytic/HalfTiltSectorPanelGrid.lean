import Grothe.LowerAnalytic.HalfTiltSectorPanelData
import Grothe.LowerAnalytic.HalfTiltSectorPanelGuard

/-!
# Coverage by strips of checked vertices

A band is contained in a single fitted translation interval. Every
strip stores the endpoint pairs of a horizontal partition of the
band. Adjacent strips may choose different partitions. In the first
strip the uniform small-amplitude estimate supplies the bottom edge.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel.Vertex

open Set

structure Strip where
  d : ℚ
  idx : List (ℕ × ℕ)

structure Band where
  fit : ℕ
  l : ℚ
  h : ℚ
  strips : List Strip

private def walk {α : Type} (finish : ℚ) (right : α → ℚ) (test : ℚ → α → Bool) :
    ℚ → List α → Bool
  | _, [] => false
  | l, b :: bs => test l b && (decide (finish ≤ right b) || walk finish right test (right b) bs)

private theorem walk_sound {α : Type} {finish : ℚ} {right : α → ℚ} {test : ℚ → α → Bool}
    {l : ℚ} {bs : List α} {x : ℝ} (h : walk finish right test l bs = true)
    (hx : x ∈ Icc (l : ℝ) finish) :
    ∃ (u : ℚ) (b : α), test u b = true ∧ x ∈ Icc (u : ℝ) (right b) := by
  induction bs generalizing l with
  | nil => simp [walk] at h
  | cons b bs ih =>
    rw [walk, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at h
    rcases le_or_gt x (right b : ℝ) with hb | hb
    · exact ⟨l,b,h.1,hx.1,hb⟩
    · have hnot : ¬ finish ≤ right b := fun he ↦ hb.not_ge (hx.2.trans (Rat.cast_le.mpr he))
      exact ih (h.2.resolve_left hnot) ⟨hb.le,hx.2⟩

private def vertex (V : Array Data) (i : ℕ) : Data :=
  V.getD i ⟨0,0,0,0,0,0,0,0,0,[],0,[]⟩

private def located (V : Array Data) (i : ℕ) (w s : ℚ) : Bool :=
  decide (i < V.size ∧ (vertex V i).w = w ∧ (vertex V i).s = s)

def Valid (a : TiltRow) (V : Array Data) : Prop :=
  ∀ v ∈ V, v.plane.Bound a v.w v.s

private theorem located_sound {a : TiltRow} {V : Array Data} (hv : Valid a V)
    {i : ℕ} {w s : ℚ} (h : located V i w s = true) :
    (vertex V i).plane.Bound a w s := by
  rw [located, decide_eq_true_eq] at h
  have hm : vertex V i ∈ V := by
    simp only [vertex, Array.getD, h.1, ↓reduceDIte]
    exact Array.getElem_mem h.1
  rw [← h.2.1, ← h.2.2]
  exact hv _ hm

private abbrev Tile := (ℕ × ℕ) × (ℕ × ℕ)
private def lastW (V : Array Data) (u : Tile) := (vertex V u.2.2).w

private def tile (a : TiltRow) (V : Array Data) (f : Radial.Fit) (c d l : ℚ) (u : Tile) :
    Bool :=
  let h := lastW V u
  let R := (vertex V u.1.2).plane
  let S := (vertex V u.2.2).plane
  located V u.1.2 l d && located V u.2.2 h d &&
    (if c = 0.05 then startGuard a f l h d R S
    else located V u.1.1 l c && located V u.2.1 h c &&
      guard a f l h c d (vertex V u.1.1).plane (vertex V u.2.1).plane R S)

private def strip (a : TiltRow) (V : Array Data) (f : Radial.Fit) (l h c : ℚ) (b : Strip) :=
  walk h (lastW V) (tile a V f c b.d) l (b.idx.zip b.idx.tail)

private def band (a : TiltRow) (V : Array Data) (l : ℚ) (b : Band) : Bool :=
  decide (b.l = l) && match (Radial.panels a.params)[b.fit]? with
  | none => false
  | some f => walk 4.8 Strip.d (strip a V f b.l b.h) 0.05 b.strips

def grid (a : TiltRow) (V : Array Data) (B : List Band) : Bool :=
  walk 2.6 Band.h (band a V) 0 B

theorem grid_sound {a : TiltRow} (ha : a ∈ profiles) {V : Array Data} {B : List Band}
    (hv : Valid a V) (hg : grid a V B = true) {w s : ℝ}
    (h₀ : rectangleClaim a w 0.05)
    (hw : w ∈ Icc (0 : ℝ) 2.6) (hs : s ∈ Icc (0.05 : ℝ) 4.8) :
    rectangleClaim a w s := by
  unfold grid at hg
  have hw' : w ∈ Icc ((0 : ℚ) : ℝ) ((2.6 : ℚ) : ℝ) := by
    norm_num at hw ⊢
    exact hw
  obtain ⟨l,b,hb,hwB⟩ := walk_sound hg hw'
  rw [band, Bool.and_eq_true, decide_eq_true_eq] at hb
  obtain ⟨hl,hb⟩ := hb
  rw [← hl] at hwB
  split at hb
  · contradiction
  · next f hf =>
    have hm := List.mem_of_getElem? hf
    have hs' : s ∈ Icc ((0.05 : ℚ) : ℝ) ((4.8 : ℚ) : ℝ) := by
      norm_num at hs ⊢
      exact hs
    obtain ⟨c,r,hr,hsr⟩ := walk_sound hb hs'
    unfold strip at hr
    obtain ⟨u,t,ht,hwt⟩ := walk_sound hr hwB
    simp only [tile, Bool.and_eq_true] at ht
    obtain ⟨⟨hR,hS⟩,ht⟩ := ht
    have hR' := located_sound hv hR
    have hS' := located_sound hv hS
    split at ht
    · next he =>
      rw [he, show ((0.05 : ℚ) : ℝ) = 0.05 by norm_num] at hsr
      exact rectangle_of_startGuard ha hm ht hR' hS' h₀ hwt hsr
    · simp only [Bool.and_eq_true] at ht
      exact rectangle_of_guard ha hm ht.2 (located_sound hv ht.1.1) (located_sound hv ht.1.2)
        hR' hS' hwt hsr

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel.Vertex
