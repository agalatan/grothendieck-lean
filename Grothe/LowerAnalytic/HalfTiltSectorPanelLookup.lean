import Grothe.LowerAnalytic.HalfTiltSectorPanelInterval
import Grothe.LowerAnalytic.HalfTiltSectorPanelAction
import Grothe.LowerAnalytic.HalfTiltSectorMomentCheck

/-!
# Shared interval responses for the panel operators

Filter by translation degree before applying an operator. Its shifted
moments depend only on the radial degree and signed frequency of an input
term. The ten response tables can therefore serve every matrix entry.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel

open GrotheKernel Grothe.Interval

/-- Translation degree first, then radial degree and frequency offset by six. -/
structure Lookup where
  data : Array (Array (Array (Thunk Ival)))

namespace Lookup

private def active (r : ℕ) (k : ℤ) : Bool :=
  decide (r ≤ 9 ∧ |k| ≤ 6 ∧ k.natAbs ≤ r ∧ (r-k.natAbs) % 2 = 0)

private def uniform (a : ℕ × Term) : Bool :=
  decide (a.1 < 12 ∧ a.2.radial ≤ 27 ∧ |a.2.freq| ≤ 6)

private def fits (v : Term) (a : ℕ × Term) : Bool :=
  decide (a.1 < 12 ∧ a.2.radial+v.radial ≤ 36 ∧ |a.2.freq+v.freq| ≤ 12)

end Lookup

/-- Uniform operator bounds avoid checking every pair of terms in the common case. -/
def admissible (p : Op) (f : Fourier) : Bool :=
  f.all (fun v ↦ Lookup.active v.radial v.freq) &&
    (p.all Lookup.uniform || f.all fun v ↦ p.all (Lookup.fits v))

namespace Lookup

private theorem indices {p : Op} {f : Fourier} (h : admissible p f = true)
    {v : Term} (hv : v ∈ f) :
    active v.radial v.freq = true ∧
      ∀ a ∈ p, a.1 < 12 ∧ a.2.radial + v.radial ≤ 36 ∧ |a.2.freq + v.freq| ≤ 12 := by
  simp only [admissible, Bool.and_eq_true, Bool.or_eq_true, List.all_eq_true] at h
  have ha := h.1 v hv
  refine ⟨ha, ?_⟩
  simp only [active, decide_eq_true_eq] at ha
  intro a hu
  rcases h.2 with he | he
  · have hb := he a hu
    simp only [uniform, decide_eq_true_eq] at hb
    exact ⟨hb.1, by omega, (abs_add_le _ _).trans (by omega)⟩
  · simpa only [fits, decide_eq_true_eq] using he v hv a hu

private def select (p : Op) (j : ℕ) : Op :=
  p.filter fun a ↦ decide (a.2.shift = j)

private theorem selected (t : Tree) (p : Op) (r : ℕ) (k : ℤ) (j : Fin 10) :
    response t p r k j = ((select p j.val).map fun a ↦
      (a.2.q : ℝ) * t.moment a.1 (a.2.radial+r) (a.2.freq+k)).sum := by
  induction p with
  | nil => rfl
  | cons a p ih =>
    unfold response select at ih ⊢
    by_cases h : a.2.shift = j.val <;> simp [h, ih]

private structure Piece where
  i : ℕ
  radial : ℕ
  freq : ℤ
  coeff : Ival

private def pack (a : ℕ × Term) : Piece :=
  ⟨a.1, a.2.radial, a.2.freq, ofRatI a.2.q⟩

private def pieceValue (T : MomentTable) (r : ℕ) (k : ℤ) (a : Piece) : Ival :=
  mulI a.coeff (T.at a.i (a.radial+r) (a.freq+k))

private def evaluate (T : MomentTable) (P : List Piece) (r : ℕ) (k : ℤ) : Ival :=
  P.foldl (fun u a ↦ addI u (pieceValue T r k a)) zeroI

private theorem evaluate_mem (t : Tree) (ht : t.momentOK = true)
    (p : Op) (r : ℕ) (k : ℤ) (j : Fin 10)
    (h : ∀ a ∈ p, a.1 < 12 ∧ a.2.radial+r ≤ 36 ∧ |a.2.freq+k| ≤ 12) :
    mem (response t p r k j) (evaluate t.moments ((select p j.val).map pack) r k) := by
  rw [selected, evaluate, List.foldl_map]
  refine mem_foldl0 _ (fun a ↦ pieceValue t.moments r k (pack a)) _ ?_
  intro a ha
  obtain ⟨hi,hp,hk⟩ := h a (List.mem_filter.mp ha).1
  exact mem_mul (mem_ofRatI a.2.q) (t.moment_mem ht _ _ _ hi hp hk)

private def tab {α : Type} (n : ℕ) (f : ℕ → α) : Array α :=
  ((List.range n).map f).toArray

private theorem tab_at {α : Type} {n i : ℕ} (f : ℕ → α) (a : α) (hi : i < n) :
    (tab n f).getD i a = f i := toArray_map_range_getD _ _ _ hi

private def get (L : Lookup) (j : Fin 10) (r : ℕ) (k : ℤ) : Ival :=
  (((L.data.getD j.val #[]).getD r #[]).getD (k+6).toNat (Thunk.pure zeroI)).get

end Lookup

open Lookup in
/-- Each translation coefficient has one shared list of exact moment indices. -/
def build (T : MomentTable) (p : Op) : Lookup :=
  ⟨tab 10 fun j ↦
    let P := (select p j).map pack
    tab 10 fun r ↦ tab 13 fun m ↦
      let k := (m : ℤ)-6
      if active r k then Thunk.mk fun _ ↦ evaluate T P r k else Thunk.pure zeroI⟩

namespace Lookup

private theorem get_build (T : MomentTable) (p : Op) (j : Fin 10)
    (r : ℕ) (k : ℤ) (h : active r k = true) :
    (build T p).get j r k = evaluate T ((select p j.val).map pack) r k := by
  have hh := h
  simp only [active, decide_eq_true_eq] at hh
  have hk := abs_le.mp hh.2.1
  have he : ((k+6).toNat : ℤ)-6 = k := by omega
  simp only [build, get]
  rw [tab_at _ _ j.isLt, tab_at _ _ (by omega : r < 10),
    tab_at _ _ (by omega : (k+6).toNat < 13), he, ite_eq_left h]
  rfl

private def scalarI (v : Term) : Ival :=
  mulI (mulI (ofRatI v.q) (Weighted.rootPow v.half)) (ofRatI (Weighted.realPhase v.imag))

private theorem scalar_mem (v : Term) : mem (scalar v) (scalarI v) := by
  rw [scalar, ← Weighted.realPhase_cast]
  exact mem_mul (mem_mul (mem_ofRatI _) (Weighted.mem_rootPow _)) (mem_ofRatI _)

/-- The factor and indices of one fixed input monomial, shared by every translation degree. -/
structure Factor where
  radial : ℕ
  freq : ℤ
  scale : Ival

def compile (f : Fourier) : List Factor :=
  f.map fun v ↦ ⟨v.radial, v.freq, scalarI v⟩

def applyFactors (L : Lookup) (f : List Factor) (j : Fin 10) : Ival :=
  f.foldl (fun u v ↦ addI u (mulI v.scale (L.get j v.radial v.freq))) zeroI

/-- Apply a precomputed table to one short Fourier expansion. -/
def act (L : Lookup) (f : Fourier) (j : Fin 10) : Ival :=
  L.applyFactors (compile f) j

end Lookup

open Lookup in
theorem act_mem (t : Tree) (ht : t.momentOK = true) (p : Op) (f : Fourier)
    (h : admissible p f = true) (j : Fin 10) :
    mem (action t p f j) ((build t.moments p).act f j) := by
  rw [action, act, applyFactors, compile, List.foldl_map]
  refine mem_foldl0 f (fun v ↦ mulI (scalarI v)
    ((build t.moments p).get j v.radial v.freq)) _ ?_
  intro v hv
  obtain ⟨ha,hr⟩ := indices h hv
  rw [get_build _ _ _ _ _ ha]
  exact mem_mul (scalar_mem v) (evaluate_mem t ht p _ _ j hr)

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel
