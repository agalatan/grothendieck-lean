import Grothe.LowerAnalytic.CapTablesMk
import Grothe.LowerAnalytic.HalfTiltSectorPanelCircle
import Grothe.LowerAnalytic.HalfTiltSectorPanelMoment
import Grothe.LowerAnalytic.HalfTiltSectorRadial

/-!
# Certified Fourier moments for an adaptive polar partition

A single traversal of the partition provides twelve weights at each leaf.
After sorting by the two radial endpoints, sum the angular integrals on each
annulus before multiplying by its radial moments. The common dyadic grids
use shared tables. Every lookup has a direct fallback with the same value.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel

open GrotheKernel Grothe.Interval

/-- All terminal angular grids lie in the range of the certified angular tables. -/
def Tree.momentOK (t : Tree) : Bool :=
  t.check Cell.root (fun c _ ↦ decide (2 ≤ c.N ∧ c.N ≤ 2048))

namespace Moment

private def tab {α : Type} (n : ℕ) (f : ℕ → α) : Array α :=
  ((List.range n).map f).toArray

private theorem tab_at {α : Type} {n i : ℕ} (f : ℕ → α) (a : α) (hi : i < n) :
    (tab n f).getD i a = f i := toArray_map_range_getD _ _ _ hi

private def sumOver {α : Type} (l : List α) (f : α → Ival) : Ival :=
  l.foldl (fun acc a ↦ addI acc (f a)) zeroI

private theorem sumOver_mem {α β : Type} (l : List α) (g : α → β) (f : β → Ival)
    (x : α → ℝ) (h : ∀ a ∈ l, mem (x a) (f (g a))) :
    mem ((l.map x).sum) (sumOver (l.map g) f) := by
  rw [sumOver, List.foldl_map]
  exact mem_foldl0 l (fun a ↦ f (g a)) x h

/-! ## Radial moments -/

/-- The two endpoint exponentials and the first seventeen moments are shared. -/
private def climb (a b : ℚ) (L H : ℚ × ℚ) (R : List (ℚ × ℚ)) : ℕ → ℕ → ℚ × ℚ
  | 0, p => R.getD p (0,0)
  | n+1, p =>
    if p ≤ 16 then R.getD p (0,0) else
      let q := p-2
      let I := climb a b L H R n q
      (a^(q+2)*L.1 - b^(q+2)*H.2 + ((q : ℚ)+2)/2*I.1,
       a^(q+2)*L.2 - b^(q+2)*H.1 + ((q : ℚ)+2)/2*I.2)

private def radPair (a b : ℚ) : ℕ → ℕ → ℚ × ℚ :=
  climb a b (CapTab.expNegEnc (a^2)) (CapTab.expNegEnc (b^2)) (CapTab.radEncList a b)

private theorem radPair_sound {a b : ℚ} (ha : 0 ≤ a) (hab : a ≤ b) (hb : b ≤ 6)
    (n p : ℕ) (hp : p ≤ 16+2*n) :
    ((radPair a b n p).1 : ℝ) ≤ radI a b p ∧ radI a b p ≤ (radPair a b n p).2 := by
  have hb' : b ≤ 8 := by linarith
  induction n generalizing p with
  | zero =>
    unfold radPair
    rw [climb]
    exact radEnc_sound ha hab hb' (m := p) (by omega)
  | succ n ih =>
    unfold radPair
    rw [climb]
    split
    · exact radEnc_sound ha hab hb' (m := p) (by omega)
    · have h := raiseRadial_sound ha hab hb' (p-2) (ih (p-2) (by omega))
      rw [Nat.sub_add_cancel (by omega : 2 ≤ p)] at h
      exact h

private def radialRow (a b : ℚ) : Array Ival :=
  let L := CapTab.expNegEnc (a^2)
  let H := CapTab.expNegEnc (b^2)
  let R := CapTab.radEncList a b
  tab 37 fun p ↦ toIv (climb a b L H R 10 p)

private def delayRows {α : Type} (n : ℕ) (f : ℕ → α) : Array (Thunk α) :=
  tab n fun i ↦ Thunk.mk fun _ ↦ f i

private theorem delayRows_at {α : Type} {n i : ℕ} (f : ℕ → α) (a : α) (hi : i < n) :
    ((delayRows n f).getD i (Thunk.pure a)).get = f i :=
  congrArg Thunk.get (tab_at (fun j ↦ Thunk.mk fun _ ↦ f j) (Thunk.pure a) hi)

private def radialLevel (N : ℕ) : Array (Thunk (Array Ival)) :=
  delayRows N fun i ↦ radialRow ((i : ℚ)*6/N) (((i : ℚ)+1)*6/N)

/-- Every dyadic level and annulus is memoized on first use. -/
private def radialCache : Array (Thunk (Array (Thunk (Array Ival)))) :=
  delayRows 9 fun d ↦ radialLevel (64*2^d)

private def cachedRadial (a b : ℚ) (d i : ℕ) : Array Ival :=
  let N := 64*2^d
  if d < 9 ∧ i < N ∧ (i : ℚ)*6/N = a ∧ ((i : ℚ)+1)*6/N = b then
    ((radialCache.getD d (Thunk.pure #[])).get.getD i (Thunk.pure #[])).get
  else radialRow a b

private theorem cachedRadial_eq (a b : ℚ) (d i : ℕ) :
    cachedRadial a b d i = radialRow a b := by
  unfold cachedRadial
  dsimp only
  split
  · next h =>
      rw [radialCache, delayRows_at _ _ h.1, radialLevel, delayRows_at _ _ h.2.1,
        h.2.2.1, h.2.2.2]
  · rfl

private def radialFine (a b : ℚ) : Array Ival :=
  let N : ℕ := ⌊6/(b-a)⌋₊
  cachedRadial a b (N.log2-6) ⌊a*N/6⌋₊

private theorem radialFine_mem {a b : ℚ} (ha : 0 ≤ a) (hab : a ≤ b) (hb : b ≤ 6)
    {p : ℕ} (hp : p ≤ 36) :
    mem (radI a b p) ((radialFine a b).getD p zeroI) := by
  simp only [radialFine, cachedRadial_eq, radialRow]
  rw [tab_at _ _ (by omega : p < 37)]
  have h := radPair_sound ha hab hb 10 p (by omega)
  exact mem_toIv h.1 h.2

/-- Coarse cells reuse finer moment rows. This avoids the large-interval
fallback of the radial Taylor estimate near the outer boundary. -/
private def refineRadial : ℕ → ℚ → ℚ → Array Ival
  | 0, a, b => radialFine a b
  | n+1, a, b =>
    if b-a ≤ 6/64 then radialFine a b else
      let c := (a+b)/2
      let L := refineRadial n a c
      let H := refineRadial n c b
      tab 37 fun p ↦ addI (L.getD p zeroI) (H.getD p zeroI)

private theorem rad_add (a b c : ℚ) (p : ℕ) :
    radI a c p + radI c b p = radI a b p := by
  have h : Continuous (fun r : ℝ ↦ 2 * r^(p+1) * Real.exp (-r^2)) := by fun_prop
  exact intervalIntegral.integral_add_adjacent_intervals
    (h.intervalIntegrable _ _) (h.intervalIntegrable _ _)

private theorem refineRadial_mem {a b : ℚ} (ha : 0 ≤ a) (hab : a ≤ b) (hb : b ≤ 6)
    {p : ℕ} (hp : p ≤ 36) (n : ℕ) :
    mem (radI a b p) ((refineRadial n a b).getD p zeroI) := by
  induction n generalizing a b with
  | zero => exact radialFine_mem ha hab hb hp
  | succ n ih =>
    rw [refineRadial]
    split
    · exact radialFine_mem ha hab hb hp
    · dsimp only
      rw [tab_at _ _ (by omega : p < 37), ← rad_add a b ((a+b)/2) p]
      exact mem_add (ih ha (by linarith) (by linarith)) (ih (by linarith) (by linarith) hb)

private def radial := refineRadial 3

private theorem radial_mem {a b : ℚ} (ha : 0 ≤ a) (hab : a ≤ b) (hb : b ≤ 6)
    {p : ℕ} (hp : p ≤ 36) :
    mem (radI a b p) ((radial a b).getD p zeroI) :=
  refineRadial_mem ha hab hb hp 3

/-! ## Angular moments -/

private def angularRow (N j : ℕ) : Array Ival :=
  tab 13 fun k ↦ toIv (Circle.cosInterval (2*N) j k)

private def angularLevel (N : ℕ) : Array (Thunk (Array Ival)) :=
  delayRows N fun j ↦ angularRow N j

private def angularCache : Array (Array (Thunk (Array Ival))) :=
  tab 10 fun d ↦ angularLevel (2*2^d)

private def cachedAngles (N j d : ℕ) : Array Ival :=
  if d < 10 ∧ j < N ∧ 2*2^d = N then
    ((angularCache.getD d #[]).getD j (Thunk.pure #[])).get
  else angularRow N j

private theorem cachedAngles_eq (N j d : ℕ) :
    cachedAngles N j d = angularRow N j := by
  unfold cachedAngles
  split
  · next h =>
      rw [angularCache, tab_at _ _ h.1, h.2.2, angularLevel, delayRows_at _ _ h.2.1]
  · rfl

private def angles (c : Cell) : Array Ival := cachedAngles c.N c.j (c.N.log2-1)

private theorem angles_mem {c : Cell} (hj : c.j < c.N) (hN : 2 ≤ c.N ∧ c.N ≤ 2048)
    {k : ℤ} (hk : |k| ≤ 12) :
    mem (angC c.a c.b k) ((angles c).getD k.natAbs zeroI) := by
  have hk' : (k.natAbs : ℤ) ≤ 12 := by rw [Int.natCast_natAbs]; exact hk
  rw [angles, cachedAngles_eq, angularRow, tab_at _ _ (by omega : k.natAbs < 13),
    Circle.cosInterval_eq, angC_natAbs]
  have h := angEnc_sound (N := 2*c.N) (j := c.j) (n := (k.natAbs : ℤ))
    (by omega) (by omega) (by omega) (by rw [abs_of_nonneg (by positivity)]; omega)
  exact mem_toIv h.1 h.2.1

/-! ## Grouping adjacent sectors of one annulus -/

private abbrev Leaf := Cell × Quote

private def leaves (t : Tree) (c : Cell) : List Leaf :=
  match t with
  | .leaf q => [(c,q)]
  | .split b x y => leaves x (c.left b) ++ leaves y (c.right b)

private def inGrid (s : Leaf) : Prop := s.1.Valid ∧ 2 ≤ s.1.N ∧ s.1.N ≤ 2048

private theorem leaves_valid (t : Tree) (c : Cell) (hc : c.Valid)
    (ht : t.check c (fun u _ ↦ decide (2 ≤ u.N ∧ u.N ≤ 2048)) = true) :
    ∀ s ∈ leaves t c, inGrid s := by
  induction t generalizing c with
  | leaf q =>
    simp only [Tree.check, decide_eq_true_eq] at ht
    simpa only [leaves, List.mem_singleton, forall_eq] using
      (show inGrid (c,q) from ⟨hc, ht⟩)
  | split b x y ihx ihy =>
    rw [Tree.check, Bool.and_eq_true] at ht
    intro s hs
    rw [leaves, List.mem_append] at hs
    exact hs.elim (ihx _ (hc.children b).1 ht.1 s) (ihy _ (hc.children b).2 ht.2 s)

private noncomputable def angularValue (i : ℕ) (k : ℤ) (s : Leaf) : ℝ :=
  (s.2.wt i : ℝ) * (2 * angC s.1.a s.1.b k)

private noncomputable def value (i p : ℕ) (k : ℤ) (s : Leaf) : ℝ :=
  (s.2.wt i : ℝ) * (radI s.1.lo s.1.hi p * (2 * angC s.1.a s.1.b k))

private theorem sum_leaves (i p : ℕ) (k : ℤ) (t : Tree) (c : Cell) :
    ((leaves t c).map (value i p k)).sum =
      t.fold c (fun u q ↦ (q.wt i : ℝ) * (radI u.lo u.hi p * (2 * angC u.a u.b k))) := by
  induction t generalizing c with
  | leaf q => simp [leaves, Tree.fold, value]
  | split b x y ihx ihy =>
    rw [leaves, List.map_append, List.sum_append, ihx, ihy, Tree.fold]

private structure Band where
  a : ℚ
  b : ℚ
  cells : List Leaf

private def Band.Valid (B : Band) : Prop :=
  0 ≤ B.a ∧ B.a ≤ B.b ∧ B.b ≤ 6 ∧ ∀ s ∈ B.cells, inGrid s

private def singletonBand (s : Leaf) : Band := ⟨s.1.lo,s.1.hi,[s]⟩

private theorem singleton_valid {s : Leaf} (h : inGrid s) : (singletonBand s).Valid := by
  refine ⟨h.1.1, h.1.2.1, h.1.2.2.1, ?_⟩
  simpa only [singletonBand, List.mem_singleton, forall_eq] using h

private def joinBand (s : Leaf) : List Band → List Band
  | [] => [singletonBand s]
  | B :: l =>
    if s.1.lo = B.a ∧ s.1.hi = B.b then { B with cells := s :: B.cells } :: l
    else singletonBand s :: B :: l

private theorem join_valid {s : Leaf} (hs : inGrid s) (l : List Band)
    (hl : ∀ B ∈ l, B.Valid) : ∀ B ∈ joinBand s l, B.Valid := by
  cases l with
  | nil => simpa only [joinBand, List.mem_singleton, forall_eq] using singleton_valid hs
  | cons B l =>
    rw [joinBand]
    split
    · have hB := hl B List.mem_cons_self
      intro A hA
      rcases List.mem_cons.mp hA with rfl | hA
      · refine ⟨hB.1, hB.2.1, hB.2.2.1, ?_⟩
        intro u hu
        rcases List.mem_cons.mp hu with rfl | hu
        · exact hs
        · exact hB.2.2.2 u hu
      · exact hl A (List.mem_cons_of_mem _ hA)
    · intro A hA
      rcases List.mem_cons.mp hA with rfl | hA
      · exact singleton_valid hs
      · exact hl A hA

private theorem group_valid (l : List Leaf) (h : ∀ s ∈ l, inGrid s) :
    ∀ B ∈ l.foldr joinBand [], B.Valid := by
  induction l with
  | nil => simp
  | cons s l ih =>
    rw [List.foldr_cons]
    exact join_valid (h _ List.mem_cons_self) _ (ih fun u hu ↦ h u (List.mem_cons_of_mem _ hu))

private noncomputable def bandValue (i p : ℕ) (k : ℤ) (B : Band) : ℝ :=
  radI B.a B.b p * (B.cells.map (angularValue i k)).sum

private theorem sum_join (i p : ℕ) (k : ℤ) (s : Leaf) (l : List Band) :
    ((joinBand s l).map (bandValue i p k)).sum =
      value i p k s + (l.map (bandValue i p k)).sum := by
  cases l with
  | nil =>
    simp only [joinBand, singletonBand, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,
      bandValue, value, angularValue]
    ring
  | cons B l =>
    rw [joinBand]
    split
    · next h =>
        simp only [List.map_cons, List.sum_cons, bandValue, value, angularValue, h.1, h.2]
        ring
    · simp only [singletonBand, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,
        bandValue, value, angularValue]
      ring

private theorem sum_group (i p : ℕ) (k : ℤ) (l : List Leaf) :
    ((l.foldr joinBand []).map (bandValue i p k)).sum = (l.map (value i p k)).sum := by
  induction l with
  | nil => rfl
  | cons s l ih => rw [List.foldr_cons, sum_join, ih, List.map_cons, List.sum_cons]

private def ordered (t : Tree) : List Leaf :=
  (leaves t Cell.root).mergeSort fun x y ↦
    decide (x.1.lo < y.1.lo ∨ (x.1.lo = y.1.lo ∧ x.1.hi ≤ y.1.hi))

private theorem ordered_perm (t : Tree) : (ordered t).Perm (leaves t Cell.root) :=
  List.mergeSort_perm _ _

private def bands (t : Tree) := (ordered t).foldr joinBand []

private theorem bands_valid (t : Tree) (ht : t.momentOK = true) :
    ∀ B ∈ bands t, B.Valid :=
  group_valid _ fun s hs ↦
    leaves_valid t Cell.root Cell.root_valid ht s ((ordered_perm t).mem_iff.mp hs)

/-! ## Shared transforms -/

private structure Atom where
  weights : Array (Thunk Ival)
  angular : Array Ival

private def prepareLeaf (s : Leaf) : Atom :=
  ⟨delayRows 12 (fun i ↦ ofRatI (s.2.wt i)), angles s.1⟩

private def Atom.term (i m : ℕ) (u : Atom) : Ival :=
  let v := u.angular.getD m zeroI
  mulI (u.weights.getD i (Thunk.pure zeroI)).get (addI v v)

private theorem term_mem (s : Leaf) (h : inGrid s) {i : ℕ} (hi : i < 12)
    {k : ℤ} (hk : |k| ≤ 12) :
    mem (angularValue i k s) (Atom.term i k.natAbs (prepareLeaf s)) := by
  have ha := angles_mem h.1.2.2.2 h.2 hk
  simp only [angularValue, Atom.term, prepareLeaf, two_mul]
  rw [delayRows_at _ _ hi]
  exact mem_mul (mem_ofRatI _) (mem_add ha ha)

private structure Ready where
  radial : Array Ival
  angular : Array (Array (Thunk Ival))

private def prepareBand (B : Band) : Ready :=
  let A := B.cells.map prepareLeaf
  ⟨radial B.a B.b, tab 12 fun i ↦ delayRows 13 fun k ↦ sumOver A (Atom.term i k)⟩

private def Ready.term (i p m : ℕ) (R : Ready) : Ival :=
  mulI (R.radial.getD p zeroI) ((R.angular.getD i #[]).getD m (Thunk.pure zeroI)).get

private theorem band_mem (B : Band) (hB : B.Valid) {i p : ℕ} {k : ℤ}
    (hi : i < 12) (hp : p ≤ 36) (hk : |k| ≤ 12) :
    mem (bandValue i p k B) (Ready.term i p k.natAbs (prepareBand B)) := by
  have hk' : (k.natAbs : ℤ) ≤ 12 := by rw [Int.natCast_natAbs]; exact hk
  have h₀ : k.natAbs < 13 := by omega
  simp only [bandValue, Ready.term, prepareBand]
  rw [tab_at _ _ hi, delayRows_at _ _ h₀]
  exact mem_mul (radial_mem hB.1 hB.2.1 hB.2.2.1 hp)
    (sumOver_mem B.cells prepareLeaf (Atom.term i k.natAbs) (angularValue i k)
      (fun s hs ↦ term_mem s (hB.2.2.2 s hs) hi hk))

private def tailRow : Array (Thunk Ival) := delayRows 37 fun p ↦ toIv (tailEnc 6 p)

private def assemble (R : List Ready) (i p m : ℕ) : Ival :=
  addI (sumOver R (Ready.term i p m))
    (if i = 0 ∧ m = 0 then (tailRow.getD p (Thunk.pure zeroI)).get else zeroI)

private theorem assemble_mem (t : Tree) (ht : t.momentOK = true)
    (i p : ℕ) (k : ℤ) (hi : i < 12) (hp : p ≤ 36) (hk : |k| ≤ 12) :
    mem (t.moment i p k) (assemble ((bands t).map prepareBand) i p k.natAbs) := by
  have h := sumOver_mem (bands t) prepareBand (Ready.term i p k.natAbs) (bandValue i p k)
    (fun B hB ↦ band_mem B (bands_valid t ht B hB) hi hp hk)
  rw [bands, sum_group, ((ordered_perm t).map _).sum_eq, sum_leaves] at h
  rw [Tree.moment, assemble]
  refine mem_add h ?_
  simp only [Int.natAbs_eq_zero]
  split_ifs
  · rw [tailRow, delayRows_at _ _ (by omega : p < 37)]
    have hh := tailEnc_any (R := 6) (by norm_num) (by norm_num) p
    push_cast at hh
    exact mem_toIv hh.1 hh.2
  · exact mem_zero

end Moment

/-- Keep a concrete array so that accessing a moment cannot rebuild
the table by expanding a function-valued field. -/
structure MomentTable where
  data : Array (Array (Array (Thunk Ival)))

def MomentTable.get (T : MomentTable) (i p m : ℕ) : Ival :=
  (((T.data.getD i #[]).getD m #[]).getD p (Thunk.pure zeroI)).get

def MomentTable.at (T : MomentTable) (i p : ℕ) (k : ℤ) : Ival := T.get i p k.natAbs

namespace Moment

/-- Compute each requested moment at most once. In particular a price using
six columns does not pay for the other six or for unused frequencies. -/
private def cache (f : ℕ → ℕ → ℕ → Ival) : MomentTable :=
  ⟨tab 12 fun i ↦ tab 13 fun m ↦ delayRows 37 fun p ↦ f i p m⟩

private theorem cache_eq (f : ℕ → ℕ → ℕ → Ival) (i p m : ℕ)
    (hi : i < 12) (hp : p ≤ 36) (hm : m < 13) : (cache f).get i p m = f i p m := by
  simp only [MomentTable.get, cache]
  rw [tab_at _ _ hi, tab_at _ _ hm, delayRows_at _ _ (by omega : p < 37)]

end Moment

open Moment in
/-- Memoize the adaptive Fourier moments of the twelve leaf weights. -/
def Tree.moments (t : Tree) : MomentTable :=
  let rows := (bands t).map prepareBand
  cache (assemble rows)

open Moment in
theorem Tree.moment_mem (t : Tree) (ht : t.momentOK = true) (i p : ℕ) (k : ℤ)
    (hi : i < 12) (hp : p ≤ 36) (hk : |k| ≤ 12) :
    mem (t.moment i p k) (t.moments.at i p k) := by
  have hk' : (k.natAbs : ℤ) ≤ 12 := by rw [Int.natCast_natAbs]; exact hk
  simp only [Tree.moments, MomentTable.at]
  rw [cache_eq _ _ _ _ hi hp (by omega : k.natAbs < 13)]
  exact assemble_mem t ht i p k hi hp hk

theorem Tree.moment_bounds (t : Tree) (ht : t.momentOK = true) (i p : ℕ) (k : ℤ)
    (hi : i < 12) (hp : p ≤ 36) (hk : |k| ≤ 12) :
    let I := t.moments.at i p k
    ((I.lo / (D : ℚ) : ℚ) : ℝ) ≤ t.moment i p k ∧
      t.moment i p k ≤ ((I.hi / (D : ℚ) : ℚ) : ℝ) :=
  bounds_of_mem (t.moment_mem ht i p k hi hp hk)

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel
