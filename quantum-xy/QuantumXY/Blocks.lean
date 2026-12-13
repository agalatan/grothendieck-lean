import QuantumXY.Qubit
import QuantumXY.FixedPairs

/-! A planar product amplitude multiplied by one real factor per selected
pair. Squared factors integrate to one under independent uniform bits. -/
noncomputable section
namespace QuantumXY.Qubit
open Refined
variable {V : Type*} [DecidableEq V]

structure Shape (V : Type*) where
  low : V × V → ℝ
  high : V × V → ℝ
  unit : ∀ e, low e ^ 2 + high e ^ 2 = 2

def hit (i : V) (e : V × V) : Prop := e.1 = i ∨ e.2 = i

def flip (i j : V) (b : V → Bool) := toggle j (toggle i b)

namespace Shape

variable (s : Shape V)

def fac (e : V × V) (x : V → Bool) : ℝ :=
  if x e.1 = x e.2 then s.low e else s.high e

def amp (E : Finset (V × V)) (x : V → Bool) : ℝ :=
  ∏ e ∈ E, s.fac e x

lemma unchanged {e : V × V} {i : V} (h : ¬hit i e) (x : V → Bool) :
    s.fac e (toggle i x) = s.fac e x := by
  unfold hit at h
  push Not at h
  simp [fac,toggle,h.1,h.2]

lemma average {e : V × V} (h : e.1 ≠ e.2) (x : V → Bool) :
    s.fac e x ^ 2 + s.fac e (toggle e.1 x) ^ 2 = 2 := by
  simp only [fac,toggle,ite_eq_right h.symm]
  cases x e.1 <;> cases x e.2 <;> simpa [add_comm] using s.unit e

variable [Fintype V] {G : Graph V}

lemma reduce (m : Matching G) (loopless : ∀ i, G.q i i = 0)
    (E : Finset (V × V)) (sub : E ⊆ m.edges)
    (F : (V → Bool) → ℝ) (inv : ∀ e ∈ E, ∀ b, F (toggle e.1 b) = F b) :
    ∑ b, F b * s.amp E b ^ 2 = ∑ b, F b := by
  induction E using Finset.induction_on with
  | empty => simp [amp]
  | @insert e E hn ih =>
    have he := sub (Finset.mem_insert_self e E)
    have hE : E ⊆ m.edges := (Finset.subset_insert _ _).trans sub
    have hh : e.1 ≠ e.2 := by
      have hp := m.pos e he
      intro h
      simp [weight,h,loopless] at hp
    have ha : ∀ b, s.amp E (toggle e.1 b) = s.amp E b := by
      intro b
      refine Finset.prod_congr rfl fun f hf => s.unchanged ?_ b
      intro hf'
      have ht : touch e f := by unfold hit at hf'; unfold touch; tauto
      exact hn ((m.disjoint e he f (hE hf) ht).symm ▸ hf)
    let T := fun b => F b * s.amp (insert e E) b ^ 2
    have h : ∀ b, T b + T (toggle e.1 b) = 2 * (F b * s.amp E b ^ 2) := by
      intro b
      have hf : ∀ c, s.amp (insert e E) c = s.fac e c * s.amp E c :=
        fun _ => Finset.prod_insert hn
      unfold T
      rw [inv e (Finset.mem_insert_self e E),hf,hf,ha]
      linarith only [congrArg (fun z => z * (F b * s.amp E b ^ 2)) (s.average hh b)]
    have ht := Equiv.sum_comp (Function.Involutive.toPerm (toggle e.1) (twice e.1)) T
    change ∑ b, T (toggle e.1 b) = ∑ b, T b at ht
    have heq := Finset.sum_congr (s₁ := Finset.univ) rfl (fun b _ => h b)
    rw [Finset.sum_add_distrib,ht,← Finset.mul_sum,
      ih hE (fun f hf => inv f (Finset.mem_insert_of_mem hf))] at heq
    change ∑ b, T b = _
    linarith only [heq]

lemma norm_amp (m : Matching G) (loopless : ∀ i, G.q i i = 0) :
    ∑ b, s.amp m.edges b ^ 2 = (Fintype.card (V → Bool) : ℝ) := by
  simpa using s.reduce m loopless m.edges (Finset.Subset.refl _)
    (fun _ => 1) (fun _ _ _ => rfl)

end Shape
end QuantumXY.Qubit
