import Grothe.LowerAnalytic.HalfTiltSectorPanelOps
import Grothe.LowerAnalytic.HalfTiltSectorPanelAssembly
import Grothe.LowerAnalytic.HalfTiltSectorPanelLookup

/-!
# Matrix entries from the four panel operators

The quadratic probe conjugates its second input in the first kernel.
The cubic probe averages over the three choices of the conjugated input.
Both block tests reuse a single table of moments and four response tables.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel

open GrotheKernel Grothe.Interval MeasureTheory
open scoped ComplexConjugate

variable {n : ℕ}

structure Responses where
  a : Lookup
  b : Lookup
  c : Lookup
  d : Lookup

def Ops.prepare (p : Ops) (T : MomentTable) : Responses :=
  ⟨build T p.a, build T p.b, build T p.c, build T p.d⟩

namespace Probes

def qa (u v : Fourier) : Fourier := Fourier.mul u (Fourier.bar v)
def qb (u v : Fourier) : Fourier := Fourier.mul u v
def td (e u v : Fourier) : Fourier := Fourier.mul (Fourier.mul e u) v
def tc (e u v : Fourier) : Fourier :=
  Fourier.scale (1/3) (Fourier.add
    (Fourier.add (td (Fourier.bar e) u v) (td e (Fourier.bar u) v))
    (td e u (Fourier.bar v)))

def operatorOK (p : Op) : Bool :=
  plain p && p.all fun a ↦ decide (a.1 < 12 ∧ a.2.radial ≤ 27 ∧ |a.2.freq| ≤ 6)

def inputOK (f : Fourier) : Bool :=
  fixed f && f.all fun v ↦ decide (v.radial ≤ 9 ∧ |v.freq| ≤ 6 ∧ v.freq.natAbs ≤ v.radial ∧
    (v.radial-v.freq.natAbs) % 2 = 0)

private theorem allowed {p : Op} {f : Fourier} (hp : operatorOK p = true)
    (hf : inputOK f = true) : admissible p f = true := by
  rw [operatorOK, Bool.and_eq_true] at hp
  rw [inputOK, Bool.and_eq_true] at hf
  rw [admissible, Bool.and_eq_true, Bool.or_eq_true]
  exact ⟨hf.2, Or.inl hp.2⟩

private noncomputable def combined (t : Tree) (a b : Op) (f g : Fourier) (w : ℝ) (z : ℂ) : ℝ :=
  (kernel t a w z * probe f z).re + (kernel t b w z * probe g z).re

private theorem combined_integral (t : Tree) (a b : Op) (f g : Fourier) (w : ℝ)
    (ha : operatorOK a = true) (hb : operatorOK b = true)
    (hf : inputOK f = true) (hg : inputOK g = true) :
    Integrable (combined t a b f g w) gaussC ∧
      (∫ z, combined t a b f g w z ∂gaussC) =
        eval (fun j ↦ action t a f j + action t b g j) w := by
  rw [operatorOK, Bool.and_eq_true] at ha hb
  rw [inputOK, Bool.and_eq_true] at hf hg
  obtain ⟨hi,h₁⟩ := action_integral t a f w ha.1 hf.1
  obtain ⟨hj,h₂⟩ := action_integral t b g w hb.1 hg.1
  refine ⟨hi.add hj, ?_⟩
  unfold combined
  rw [integral_add hi hj, h₁, h₂]
  simp only [eval, add_mul, Finset.sum_add_distrib]

private theorem quad_eq (p : Ops) (t : Tree) (w : ℝ) (u v : Fourier) :
    (fun z ↦ (p.apply t w z).quad (probe u z) (probe v z)) =
      combined t p.a p.b (qa u v) (qb u v) w := by
  funext z
  simp only [Ops.apply, Kernels.quad, combined, probe, qa, qb, Fourier.eval_mul,
    Fourier.eval_bar, Complex.add_re, mul_assoc]

private theorem tri_eq (p : Ops) (t : Tree) (w : ℝ) (e u v : Fourier) :
    (fun z ↦ (p.apply t w z).tri (probe e z) (probe u z) (probe v z)) =
      combined t p.c p.d (tc e u v) (td e u v) w := by
  funext z
  rw [Kernels.tri, combined, ← Complex.add_re]
  congr 1
  simp only [Ops.apply, probe, tc, td, Fourier.eval_mul, Fourier.eval_bar, Fourier.eval_scale,
    Fourier.eval_add]
  push_cast
  ring

end Probes

open Probes

/-- All four operators have a uniform moment range, independent of the tree. -/
def Ops.valid (p : Ops) (e : Fin 4 → Fourier) (v : Fin n → Fourier) : Bool :=
  decide ((operatorOK p.a = true ∧ operatorOK p.b = true ∧
    operatorOK p.c = true ∧ operatorOK p.d = true) ∧
    (∀ i j, inputOK (qa (v i) (v j)) = true ∧ inputOK (qb (v i) (v j)) = true) ∧
    (∀ k i j, inputOK (tc (e k) (v i) (v j)) = true ∧ inputOK (td (e k) (v i) (v j)) = true))

noncomputable def Ops.entries (p : Ops) (t : Tree) (e : Fin 4 → Fourier) (v : Fin n → Fourier)
    (fac : ℚ) : Matrices n ℝ :=
  ⟨fun i j r ↦ action t p.a (qa (v i) (v j)) r + action t p.b (qb (v i) (v j)) r,
    fun k i j r ↦ (fac : ℝ) * (action t p.c (tc (e k) (v i) (v j)) r +
      action t p.d (td (e k) (v i) (v j)) r)⟩

/-- The basis polynomials and their interval scalars are independent of the tree. -/
structure Plan (n : ℕ) where
  quad : Stored n (List Lookup.Factor × List Lookup.Factor)
  cubic : Cache 4 (Stored n (List Lookup.Factor × List Lookup.Factor))

def plan (e : Fin 4 → Fourier) (v : Fin n → Fourier) : Plan n :=
  ⟨storeMat fun i j ↦
    (Lookup.compile (qa (v i) (v j)), Lookup.compile (qb (v i) (v j))),
    keep fun k ↦ storeMat fun i j ↦
      (Lookup.compile (tc (e k) (v i) (v j)), Lookup.compile (td (e k) (v i) (v j)))⟩

def Responses.withPlan (L : Responses) (P : Plan n) (fac : ℚ) : Matrices n Ival :=
  let c := ofRatI fac
  ⟨fun i j r ↦
    let x := P.quad.fn i j
    addI (L.a.applyFactors x.1 r) (L.b.applyFactors x.2 r),
    fun k i j r ↦
      let x := P.cubic.mats k i j
      mulI c (addI (L.c.applyFactors x.1 r) (L.d.applyFactors x.2 r))⟩

def Responses.entries (L : Responses) (e : Fin 4 → Fourier) (v : Fin n → Fourier)
    (fac : ℚ) : Matrices n Ival :=
  L.withPlan (plan e v) fac

theorem Ops.represents (p : Ops) (t : Tree) (e : Fin 4 → Fourier) (v : Fin n → Fourier)
    (fac : ℚ) (w : ℝ) (h : p.valid e v = true) :
    Represents (p.apply t w) (fun i ↦ probe (e i)) (fun i ↦ probe (v i))
      (fac : ℝ) w (p.entries t e v fac) := by
  rw [Ops.valid, decide_eq_true_eq] at h
  obtain ⟨⟨ha,hb,hc,hd⟩,hQ,hT⟩ := h
  constructor
  · intro i j
    rw [quad_eq]
    exact combined_integral t p.a p.b _ _ w ha hb (hQ i j).1 (hQ i j).2
  · intro k i j
    rw [tri_eq]
    obtain ⟨hi,he⟩ := combined_integral t p.c p.d _ _ w hc hd (hT k i j).1 (hT k i j).2
    refine ⟨hi, ?_⟩
    rw [he]
    simp only [Ops.entries, eval, Finset.mul_sum, mul_assoc]

theorem Ops.encloses (p : Ops) (t : Tree) (e : Fin 4 → Fourier) (v : Fin n → Fourier)
    (fac : ℚ) (h : p.valid e v = true) (ht : t.momentOK = true) :
    Encloses ((p.prepare t.moments).entries e v fac) (p.entries t e v fac) := by
  rw [Ops.valid, decide_eq_true_eq] at h
  obtain ⟨⟨ha,hb,hc,hd⟩,hQ,hT⟩ := h
  constructor
  · intro i j r
    simp only [Responses.entries, Responses.withPlan, plan, storeMat_apply]
    exact mem_add (act_mem t ht p.a _ (allowed ha (hQ i j).1) r)
      (act_mem t ht p.b _ (allowed hb (hQ i j).2) r)
  · intro k i j r
    simp only [Responses.entries, Responses.withPlan, plan, Cache.mats, keep_apply, storeMat_apply]
    exact mem_mul (mem_ofRatI fac) (mem_add
      (act_mem t ht p.c _ (allowed hc (hT k i j).1) r)
      (act_mem t ht p.d _ (allowed hd (hT k i j).2) r))

/-- The two Bernstein tests share all moment and response tables. -/
def Ops.checked (p : Ops) (t : Tree) (e : Fin 4 → Fourier) (o : Fin 6 → Fourier)
    (a b S R : ℚ) : Bool :=
  let L := p.prepare t.moments
  check a b S R (L.entries e e 1) && check a b S R (L.entries e o 3)

theorem Ops.checked_sound (p : Ops) (t : Tree) (e : Fin 4 → Fourier) (o : Fin 6 → Fourier)
    {a b S R : ℚ} {w s : ℝ} (hc : p.checked t e o a b S R = true)
    (h₁ : p.valid e e = true) (h₂ : p.valid e o = true) (ht : t.momentOK = true)
    (hw : w ∈ Set.Icc (a : ℝ) b) (hs : s ∈ Set.Icc (0 : ℝ) S)
    (x : Fin 4 → ℝ) (y : Fin 6 → ℝ) (hxy : (∑ i, x i^2) + (∑ i, y i^2) = 1) :
    Integrable (paired (p.apply t w) (fun i ↦ probe (e i)) (fun i ↦ probe (o i)) s x y)
      gaussC ∧
    (∫ z, paired (p.apply t w) (fun i ↦ probe (e i)) (fun i ↦ probe (o i)) s x y z ∂gaussC)
      ≤ (R : ℝ)*s^2 := by
  simp only [Ops.checked, Bool.and_eq_true] at hc
  have he := p.represents t e e 1 w h₁
  have ho := p.represents t e o 3 w h₂
  rw [Rat.cast_one] at he
  rw [Rat.cast_ofNat] at ho
  exact paired_bound hc.1 hc.2 (p.encloses t e e 1 h₁ ht) (p.encloses t e o 3 h₂ ht)
    he ho hw hs x y hxy

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel
