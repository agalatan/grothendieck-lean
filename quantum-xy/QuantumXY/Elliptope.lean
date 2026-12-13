import QuantumXY.FactorRepair
import Mathlib.Analysis.InnerProductSpace.Positive
import Mathlib.Analysis.InnerProductSpace.GramMatrix

/-! The matrix formulation of the SDP and explicit inner and outer
Frobenius radii on the symmetric unit-diagonal slice. -/
noncomputable section
namespace QuantumXY.Elliptope
variable {V : Type*} [Fintype V] {X : Matrix V V ℝ}

def Feasible (X : Matrix V V ℝ) : Prop := X.PosSemidef ∧ ∀ i, X i i = 1

theorem gram {v : V → EuclideanSpace ℝ V} (hv : ∀ i, ‖v i‖ = 1) :
    Feasible (Matrix.gram ℝ v) :=
  ⟨Matrix.posSemidef_gram ℝ v,fun i => by
    rw [Matrix.gram_apply,real_inner_self_eq_norm_sq,hv,one_pow]⟩

theorem realize (h : Feasible X) :
    ∃ v : V → EuclideanSpace ℝ V, (∀ i, ‖v i‖ = 1) ∧ Matrix.gram ℝ v = X := by
  obtain ⟨n,a,he⟩ := Matrix.posSemidef_iff_eq_sum_vecMulVec.mp h.1
  let f : V → EuclideanSpace ℝ (Fin n) := fun i => WithLp.toLp 2 fun k => a k i
  have hh (i j : V) : inner ℝ (f i) (f j) = X i j := by
    rw [he,Matrix.sum_apply]
    simp [f,PiLp.inner_apply,Matrix.vecMulVec_apply,mul_comm]
  obtain ⟨v,hv,hi⟩ := Graph.compress f
  refine ⟨v,fun i => ?_,Matrix.ext fun i j => (hi i j).trans (hh i j)⟩
  have hq := hh i i
  rw [real_inner_self_eq_norm_sq,h.2] at hq
  rw [hv]
  nlinarith [norm_nonneg (f i)]

variable [DecidableEq V]

def distanceSq (X : Matrix V V ℝ) : ℝ :=
  ∑ e : V × V, (X e.1 e.2 - (1 : Matrix V V ℝ) e.1 e.2)^2

theorem outer (h : Feasible X) : distanceSq X ≤ (Fintype.card V:ℝ)^2 := by
  obtain ⟨v,hv,he⟩ := realize h
  have hb (i j : V) : (X i j - (1 : Matrix V V ℝ) i j)^2 ≤ 1 := by
    by_cases hij : i = j
    · subst j
      rw [h.2,Matrix.one_apply_eq,sub_self]
      norm_num
    have hp := abs_real_inner_le_norm (v i) (v j)
    rw [hv,hv,one_mul] at hp
    rw [Matrix.one_apply_ne hij,sub_zero,← he,Matrix.gram_apply]
    nlinarith [sq_abs (inner ℝ (v i) (v j)),abs_nonneg (inner ℝ (v i) (v j))]
  unfold distanceSq
  refine (Finset.sum_le_sum (fun e _ => hb e.1 e.2)).trans ?_
  simp [Fintype.card_prod,sq]

theorem inner_ball (hs : X.IsHermitian) (hd : ∀ i, X i i = 1)
    (hx : distanceSq X ≤ 1) : Feasible X := by
  refine ⟨Matrix.PosSemidef.of_dotProduct_mulVec_nonneg hs (fun z => ?_),hd⟩
  let p : V × V → ℝ := fun e => (X - 1) e.1 e.2
  let q : V × V → ℝ := fun e => z e.1 * z e.2
  have hc := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ p q
  have hp : (∑ e, p e ^ 2) ≤ 1 := hx
  have hq : (∑ e, q e ^ 2) = (∑ i, z i ^ 2)^2 := by
    rw [Fintype.sum_prod_type, pow_two (∑ i, z i ^ 2), Finset.sum_mul]
    simp only [q,mul_pow,Finset.mul_sum]
  have he : (∑ e, p e * q e) = star z ⬝ᵥ ((X - 1).mulVec z) := by
    rw [Fintype.sum_prod_type]
    simp only [p,q,dotProduct,Matrix.mulVec,Pi.star_apply,star_trivial,Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
    ring
  rw [he,hq,Matrix.sub_mulVec,Matrix.one_mulVec,dotProduct_sub] at hc
  have hz : star z ⬝ᵥ z = ∑ i, z i ^ 2 := by simp [dotProduct,sq]
  rw [hz] at hc
  have hr := hc.trans (mul_le_mul_of_nonneg_right hp (sq_nonneg _))
  have hn : 0 ≤ ∑ i, z i ^ 2 := Finset.sum_nonneg fun _ _ => sq_nonneg _
  by_contra! h
  nlinarith [mul_nonpos_of_nonpos_of_nonneg h.le hn]

end QuantumXY.Elliptope
