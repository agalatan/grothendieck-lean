import QuantumXY.EnhancedBlocksSum

/-! A computational-basis state with complex two-site amplitudes. The
XY operator is evaluated by contracting a single oriented transition
01 → 10. Its reverse contributes the same real part. -/
noncomputable section
namespace QuantumXY.Qubit
open scoped ComplexConjugate
variable {V : Type*} [Fintype V] [DecidableEq V] {G : Graph V}
  (m : Matching G) (z : V → ℂ) (A : V × V → Bool → Bool → ℂ)
  (loopless : ∀ i, G.q i i = 0) (hz : ∀ i, ‖z i‖ = 1)
  (hA : ∀ e ∈ m.edges, ‖A e false false‖^2 + ‖A e false true‖^2 +
    ‖A e true false‖^2 + ‖A e true true‖^2 = 1)

/-- The singletons carry the given phases. Each matching edge carries
its own normalized array, in the order fixed by the matching. -/
def enhancedState : State V :=
  WithLp.toLp 2 fun x => (∏ i ∈ singles m.edges, localOne z i (x i)) *
    ∏ e ∈ m.edges, A e (x e.1) (x e.2)

include loopless hz hA in
theorem enhanced_blocks : BlockProduct (enhancedState m z A) := by
  refine ⟨m.edges,localOne z,A,sep m loopless,?_,hA,fun _ => rfl⟩
  intro i _
  rw [local_one_sq hz,local_one_sq hz]
  norm_num

namespace Tensor

lemma square (a : ℂ) : conj a * a = ((‖a‖^2 : ℝ) : ℂ) := by
  rw [← Complex.normSq_eq_conj_mul_self,Complex.normSq_eq_norm_sq]

/-- Every tensor product of normalized blocks is a unit vector. -/
theorem unit {ψ : State V} (h : BlockProduct ψ) : ‖ψ‖ = 1 := by
  obtain ⟨E,g,a,he,hg,ha,hψ⟩ := h
  have hn : (∑ x, conj (ψ x) * ψ x) = 1 := by
    let G (i : V) (b : Bool) := conj (g i b) * g i b
    let H (e : V × V) (b c : Bool) := conj (a e b c) * a e b c
    have hg' (i : V) (hi : i ∈ singles E) : G i false + G i true = 1 := by
      simp only [G,square,← Complex.ofReal_add,hg i hi,Complex.ofReal_one]
    have ha' (e : V × V) (hae : e ∈ E) :
        H e false false + H e false true + H e true false + H e true true = 1 := by
      simp only [H,square,← Complex.ofReal_add,ha e hae,Complex.ofReal_one]
    calc
      _ = ∑ x : V → Bool, (∏ i ∈ singles E, G i (x i)) * ∏ e ∈ E, H e (x e.1) (x e.2) := by
        refine Finset.sum_congr rfl fun x _ => ?_
        simp only [hψ,map_mul,map_prod,G,H,Finset.prod_mul_distrib]
        ring
      _ = 1 := by
        rw [sum_blocks E he G H, Finset.prod_eq_one hg', Finset.prod_eq_one ha',one_mul]
  have hw : inner ℝ ψ ψ = 1 := by
    rw [PiLp.inner_apply]
    simpa only [Complex.re_sum,Complex.one_re,Complex.inner,mul_comm] using congrArg Complex.re hn
  rw [real_inner_self_eq_norm_sq] at hw
  nlinarith [norm_nonneg ψ]

def shift (i j k : V) (b : Bool) : Bool :=
  if k = j then !(if k = i then !b else b) else if k = i then !b else b

def mask (i j k : V) (b : Bool) : ℂ :=
  if k = i then (if b then 0 else 1) else if k = j then (if b then 1 else 0) else 1

def transition (i j : V) (ψ : State V) (x : V → Bool) : ℂ :=
  if x i = false ∧ x j = true then conj (ψ x) * ψ (flip i j x) else 0

omit [Fintype V] in
private lemma reverse (i j : V) : Function.Involutive (flip i j) := by
  intro x
  unfold flip
  rw [commute _ _ (toggle i x),twice j,twice i]

lemma pair_transition (ψ : State V) {i j : V} (hij : i ≠ j) :
    inner ℝ ψ ((operators V).pair ψ i j) = 4 * (∑ x, transition i j ψ x).re := by
  let T (x : V → Bool) := (transition i j ψ x).re
  have hr := Equiv.sum_comp (Function.Involutive.toPerm (flip i j) (reverse i j)) T
  change (∑ x, T (flip i j x)) = ∑ x, T x at hr
  have h (x : V → Bool) : inner ℝ (ψ x) ((operators V).pair ψ i j x) =
      2 * (T x + T (flip i j x)) := by
    rw [pair_bits ψ hij,real_inner_smul_right]
    unfold T transition
    rw [reverse i j x,show flip i j x i = !(x i) by simp [flip,toggle,hij],
      show flip i j x j = !(x j) by simp [flip,toggle,hij.symm]]
    cases hi : x i <;> cases hj : x j <;>
      simp [Shape.diff,hi,hj,Complex.inner,Complex.mul_re,Complex.conj_im]
    ring
  rw [PiLp.inner_apply,Finset.sum_congr (s₁ := Finset.univ) rfl (fun x _ => h x),
    ← Finset.mul_sum,Finset.sum_add_distrib,hr,Complex.re_sum]
  change 2 * ((∑ x, T x) + ∑ x, T x) = 4 * ∑ x, T x
  ring

private lemma split_mask {i j : V} (hij : i ≠ j) (x : V → Bool) :
    (∏ k, mask i j k (x k)) = if x i = false ∧ x j = true then 1 else 0 := by
  by_cases hi : x i = false
  · by_cases hj : x j = true
    · rw [ite_eq_left ⟨hi,hj⟩]
      refine Finset.prod_eq_one fun k _ => ?_
      by_cases h : k = i
      · simp [mask,h,hi]
      by_cases h' : k = j <;> simp [mask,h,h',hj,hij.symm]
    rw [ite_eq_right (fun h => hj h.2)]
    exact Finset.prod_eq_zero (Finset.mem_univ j) (by simp [mask,hij.symm,hj])
  rw [ite_eq_right (fun h => hi h.1)]
  exact Finset.prod_eq_zero (Finset.mem_univ i) (by simp [mask,hi])

def singleTerm (i j : V) (z : V → ℂ) (k : V) (b : Bool) :=
  mask i j k b * (conj (localOne z k b) * localOne z k (shift i j k b))

def pairTerm (i j : V) (A : V × V → Bool → Bool → ℂ) (e : V × V) (b c : Bool) :=
  (mask i j e.1 b * mask i j e.2 c) *
    (conj (A e b c) * A e (shift i j e.1 b) (shift i j e.2 c))

def singleVal (i j : V) (z : V → ℂ) (k : V) :=
  singleTerm i j z k false + singleTerm i j z k true

def pairVal (i j : V) (A : V × V → Bool → Bool → ℂ) (e : V × V) :=
  pairTerm i j A e false false + pairTerm i j A e false true +
    pairTerm i j A e true false + pairTerm i j A e true true

include loopless in
lemma contract {i j : V} (hij : i ≠ j) :
    inner ℝ (enhancedState m z A) ((operators V).pair (enhancedState m z A) i j) =
      4 * ((∏ k ∈ singles m.edges, singleVal i j z k) *
        ∏ e ∈ m.edges, pairVal i j A e).re := by
  rw [pair_transition _ hij]
  unfold singleVal pairVal
  rw [← sum_blocks _ (sep m loopless) (singleTerm i j z) (pairTerm i j A)]
  congr 2
  refine Finset.sum_congr rfl fun x _ => ?_
  have hw : transition i j (enhancedState m z A) x = (∏ k, mask i j k (x k)) *
      (conj (enhancedState m z A x) * enhancedState m z A (flip i j x)) := by
    rw [split_mask hij]
    unfold transition
    split <;> simp
  rw [hw, split_prod (fun k => mask i j k (x k)) (sep m loopless)]
  have he (y : V → Bool) : enhancedState m z A y =
      (∏ k ∈ singles m.edges, localOne z k (y k)) * ∏ e ∈ m.edges, A e (y e.1) (y e.2) := rfl
  have hs (k : V) : flip i j x k = shift i j k (x k) := rfl
  simp only [he,hs,singleTerm,pairTerm,map_mul,map_prod,Finset.prod_mul_distrib]
  ring

end Tensor

include loopless hz hA in
theorem enhanced_unit : ‖enhancedState m z A‖ = 1 :=
  Tensor.unit (enhanced_blocks m z A loopless hz hA)

end QuantumXY.Qubit
