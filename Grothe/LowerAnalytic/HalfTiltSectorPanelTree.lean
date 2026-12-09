import Grothe.LowerAnalytic.CapGridT

/-!
# Adaptive polar partition for a polynomial price

A leaf represents a sector and its reflection. The half-open convention
partitions rays, circles and the origin pointwise. Only the splitting
decisions and the three rational parameters at a leaf are stored.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel

open Real MeasureTheory

structure Cell where
  lo : ℚ
  hi : ℚ
  j : ℕ
  N : ℕ
  deriving DecidableEq, Repr

structure Quote where
  l : ℚ
  m : ℚ
  g : ℚ
  columns : List ℚ := []
  deriving DecidableEq, Repr

structure Slab where
  lo : ℚ
  hi : ℚ
  S : ℚ
  δ : ℚ
  deriving DecidableEq, Repr

def Quote.coeff (q : Quote) (k : ℕ) : ℚ :=
  let c := (2*q.m+q.l)/(2*q.l*q.m^3*(q.l+q.m)^2)
  match k with
  | 0 => 3/(2*q.m) + c*q.m^4
  | 1 => -1/(2*q.m^3) - 2*c*q.m^2
  | _ => c

def Quote.panelWt (q : Quote) (i : ℕ) : ℚ := q.coeff (i%3) * q.g^(i/3)

/-- The clipped price uses three parameters. Vertex prices supply their
six coefficients explicitly, checked against the shifted cubic. -/
def Quote.wt (q : Quote) (i : ℕ) : ℚ :=
  if q.columns = [] then q.panelWt i else q.columns[i]?.getD 0

def Cell.root : Cell := ⟨0,6,0,1⟩

def Cell.left (c : Cell) (radial : Bool) : Cell :=
  if radial then { c with hi := (c.lo+c.hi)/2 }
  else { c with j := 2*c.j, N := 2*c.N }

def Cell.right (c : Cell) (radial : Bool) : Cell :=
  if radial then { c with lo := (c.lo+c.hi)/2 }
  else { c with j := 2*c.j+1, N := 2*c.N }

def Cell.Valid (c : Cell) : Prop := 0 ≤ c.lo ∧ c.lo ≤ c.hi ∧ c.hi ≤ 6 ∧ c.j < c.N

theorem Cell.root_valid : Cell.root.Valid := by norm_num [Cell.Valid, Cell.root]

theorem Cell.Valid.children {c : Cell} (hc : c.Valid) (b : Bool) :
    (c.left b).Valid ∧ (c.right b).Valid := by
  obtain ⟨h0,h1,h2,h3⟩ := hc
  cases b
  · simp only [Cell.Valid, Cell.left, Cell.right, Bool.false_eq_true, ↓reduceIte]
    exact ⟨⟨h0,h1,h2,by omega⟩,⟨h0,h1,h2,by omega⟩⟩
  · simp only [Cell.Valid, Cell.left, Cell.right, ↓reduceIte]
    exact ⟨⟨h0,by linarith, by linarith,h3⟩,⟨by linarith,by linarith,h2,h3⟩⟩

inductive Tree where
  | leaf (q : Quote)
  | split (radial : Bool) (x y : Tree)
  deriving Repr

def Tree.check (t : Tree) (c : Cell) (f : Cell → Quote → Bool) : Bool :=
  match t with
  | .leaf q => f c q
  | .split b x y => x.check (c.left b) f && y.check (c.right b) f

def Tree.fold {α : Type*} [Add α] (t : Tree) (c : Cell) (F : Cell → Quote → α) : α :=
  match t with
  | .leaf q => F c q
  | .split b x y => x.fold (c.left b) F + y.fold (c.right b) F

noncomputable section

def Cell.a (c : Cell) := thN (2*c.N) c.j
def Cell.b (c : Cell) := thN (2*c.N) (c.j+1)

theorem Cell.Valid.angles {c : Cell} (hc : c.Valid) :
    -π ≤ c.a ∧ c.a ≤ c.b ∧ c.b ≤ 0 := by
  have hj := hc.2.2.2
  obtain ⟨ha,hb,-⟩ := thN_bounds (by omega : 0 < 2*c.N) (by omega : c.j < 2*c.N)
  refine ⟨ha,hb,?_⟩
  have hj' : (c.j : ℝ)+1 ≤ c.N := by exact_mod_cast hj
  have hN : 0 < (c.N : ℝ) := by exact_mod_cast (by omega : 0 < c.N)
  unfold Cell.b thN
  push_cast
  rw [← sub_eq_neg_add, sub_nonpos, div_le_iff₀ (by positivity)]
  nlinarith only [mul_le_mul_of_nonneg_left hj' pi_pos.le]

def Cell.ind (c : Cell) (z : ℂ) : ℝ :=
  cellInd c.lo c.hi c.a c.b z + cellInd c.lo c.hi (-c.b) (-c.a) z

theorem Cell.ind_root (z : ℂ) : Cell.root.ind z = if ‖z‖ < 6 then 1 else 0 := by
  have ha : Cell.root.a = -π := by norm_num [Cell.root, Cell.a, thN]
  have hb : Cell.root.b = 0 := by norm_num [Cell.root, Cell.b, thN]
  rw [Cell.ind, ha, hb]
  have h₁ := Complex.neg_pi_lt_arg z
  have h₂ := Complex.arg_le_pi z
  simp only [Cell.root, Rat.cast_zero, Rat.cast_ofNat, cellInd, neg_neg, neg_zero]
  have h₀ := norm_nonneg z
  split_ifs <;> grind

private theorem bisect_radial {l m h : ℝ} (hl : l ≤ m) (hh : m ≤ h) (a b : ℝ) (z : ℂ) :
    cellInd l m a b z + cellInd m h a b z = cellInd l h a b z := by
  unfold cellInd
  split_ifs <;> grind

private theorem bisect_angle {a m b : ℝ} (ha : a ≤ m) (hb : m ≤ b) (l h : ℝ) (z : ℂ) :
    cellInd l h a m z + cellInd l h m b z = cellInd l h a b z := by
  unfold cellInd
  split_ifs <;> grind

theorem Cell.Valid.ind_sum {c : Cell} (hc : c.Valid) (r : Bool) (z : ℂ) :
    (c.left r).ind z + (c.right r).ind z = c.ind z := by
  cases r
  · have hh (j : ℕ) : thN (2*(2*c.N)) (2*j) = thN (2*c.N) j := by
      unfold thN
      push_cast
      ring
    have hl : (c.left false).a = c.a := hh c.j
    have hm : (c.left false).b = (c.right false).a := rfl
    have hr : (c.right false).b = c.b := by
      change thN (2*(2*c.N)) (2*c.j+1+1) = thN (2*c.N) (c.j+1)
      rw [show 2*c.j+1+1 = 2*(c.j+1) by omega, hh]
    have h₁ := (hc.children false).1.angles.2.1
    have h₂ := (hc.children false).2.angles.2.1
    rw [hl, hm] at h₁
    rw [hr] at h₂
    unfold Cell.ind
    rw [hl, hm, hr, add_add_add_comm, add_comm (cellInd _ _ (-((c.right false).a)) _ _)]
    exact congrArg₂ (· + ·) (bisect_angle h₁ h₂ c.lo c.hi z)
      (bisect_angle (neg_le_neg h₂) (neg_le_neg h₁) c.lo c.hi z)
  · have h₁ : (c.lo : ℝ) ≤ ((c.lo+c.hi)/2 : ℚ) := by
      exact_mod_cast (show c.lo ≤ (c.lo+c.hi)/2 by linarith [hc.2.1])
    have h₂ : (((c.lo+c.hi)/2 : ℚ) : ℝ) ≤ c.hi := by
      exact_mod_cast (show (c.lo+c.hi)/2 ≤ c.hi by linarith [hc.2.1])
    unfold Cell.ind
    rw [add_add_add_comm]
    exact congrArg₂ (· + ·) (bisect_radial h₁ h₂ c.a c.b z)
      (bisect_radial h₁ h₂ (-c.b) (-c.a) z)

theorem Cell.ind_nonneg (c : Cell) (z : ℂ) : 0 ≤ c.ind z := by
  unfold Cell.ind cellInd
  split_ifs <;> norm_num

theorem Cell.Valid.ind_cases {c : Cell} (hc : c.Valid) (z : ℂ) :
    c.ind z = 0 ∨ c.ind z = 1 := by
  have h := hc.angles.2.2
  unfold Cell.ind cellInd
  split_ifs <;> grind

/-- All functions of the leaf parameters select the same leaf at a given point. -/
theorem Tree.select (t : Tree) (c : Cell) (hc : c.Valid) (z : ℂ) (f : Cell → Quote → Bool)
    (ht : t.check c f = true) :
    (c.ind z = 0 → ∀ F : Quote → ℝ, t.fold c (fun d q ↦ d.ind z * F q) = 0) ∧
    (c.ind z = 1 → ∃ (d : Cell) (q : Quote), d.Valid ∧ d.ind z = 1 ∧ f d q = true ∧
      ∀ F : Quote → ℝ, t.fold c (fun e u ↦ e.ind z * F u) = F q) := by
  induction t generalizing c with
  | leaf q =>
    refine ⟨fun h F ↦ ?_, fun h ↦ ⟨c,q,hc,h,ht,fun F ↦ ?_⟩⟩ <;> simp [Tree.fold, h]
  | split r x y ihx ihy =>
    rw [Tree.check, Bool.and_eq_true] at ht
    obtain ⟨hl,hr⟩ := hc.children r
    obtain ⟨xl,xr⟩ := ihx _ hl ht.1
    obtain ⟨yl,yr⟩ := ihy _ hr ht.2
    have h := hc.ind_sum r z
    constructor
    · intro hz F
      have hx := (c.left r).ind_nonneg z
      have hy := (c.right r).ind_nonneg z
      rw [Tree.fold, xl (by linarith) F, yl (by linarith) F, add_zero]
    · intro hz
      rcases hl.ind_cases z with h₁ | h₁
      · obtain ⟨d,q,hd,hd',hf,hq⟩ := yr (by linarith)
        exact ⟨d,q,hd,hd',hf,fun F ↦ by rw [Tree.fold, xl h₁ F, hq F, zero_add]⟩
      · obtain ⟨d,q,hd,hd',hf,hq⟩ := xr h₁
        exact ⟨d,q,hd,hd',hf,fun F ↦ by rw [Tree.fold, hq F, yl (by linarith) F, add_zero]⟩

def Tree.weight (t : Tree) (i : ℕ) (z : ℂ) : ℝ :=
  t.fold Cell.root (fun c q ↦ c.ind z * (q.wt i : ℝ)) + (if i = 0 then tailInd 6 z else 0)

end

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel
