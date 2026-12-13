import QuantumXY.Matching

/-! Commutation rules for the two involutions XX and YY attached to each
edge. They anticommute exactly when the two edges meet at a single site. -/
noncomputable section
namespace QuantumXY.Pauli
open Refined
variable {V H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H] (P : Pauli V H)

def XX (e : V × V) := (P.X e.1).comp (P.X e.2)
def YY (e : V × V) := (P.Y e.1).comp (P.Y e.2)

private lemma xc (i j : V) (x : H) : P.X i (P.X j x) = P.X j (P.X i x) := by
  by_cases h : i = j
  · rw [h]
  exact P.xx h x

private lemma yc (i j : V) (x : H) : P.Y i (P.Y j x) = P.Y j (P.Y i x) := by
  by_cases h : i = j
  · rw [h]
  exact P.yy h x

lemma XX_adj (e : V × V) (x y : H) : inner ℝ (P.XX e x) y = inner ℝ x (P.XX e y) := by
  simp only [XX,LinearMap.comp_apply,P.adjX]
  rw [P.xc e.1 e.2]

lemma YY_adj (e : V × V) (x y : H) : inner ℝ (P.YY e x) y = inner ℝ x (P.YY e y) := by
  simp only [YY,LinearMap.comp_apply,P.adjY]
  rw [P.yc e.1 e.2]

lemma XX_sq (e : V × V) (x : H) : P.XX e (P.XX e x) = x := by
  simp only [XX,LinearMap.comp_apply]
  rw [P.xc e.2 e.1,P.sqX,P.sqX]

lemma YY_sq (e : V × V) (x : H) : P.YY e (P.YY e x) = x := by
  simp only [YY,LinearMap.comp_apply]
  rw [P.yc e.2 e.1,P.sqY,P.sqY]

lemma XX_comm (e f : V × V) (x : H) : P.XX e (P.XX f x) = P.XX f (P.XX e x) := by
  simp only [XX,LinearMap.comp_apply]
  rw [P.xc e.2 f.1,P.xc e.1 f.1,P.xc e.2 f.2,P.xc e.1 f.2]

lemma YY_comm (e f : V × V) (x : H) : P.YY e (P.YY f x) = P.YY f (P.YY e x) := by
  simp only [YY,LinearMap.comp_apply]
  rw [P.yc e.2 f.1,P.yc e.1 f.1,P.yc e.2 f.2,P.yc e.1 f.2]

lemma axis_same {e : V × V} (he : e.1 ≠ e.2) (x : H) :
    P.XX e (P.YY e x) = P.YY e (P.XX e x) := by
  simp only [XX,YY,LinearMap.comp_apply]
  rw [P.xy he.symm,← P.xy he]
  simp only [P.anti,map_neg,neg_neg]

lemma axis_apart {e f : V × V} (h : ¬ touch e f) (x : H) :
    P.XX e (P.YY f x) = P.YY f (P.XX e x) := by
  unfold touch at h
  push Not at h
  simp only [XX,YY,LinearMap.comp_apply]
  rw [P.xy h.2.1.symm,P.xy h.1.symm,P.xy h.2.2.2.symm,P.xy h.2.2.1.symm]

private lemma axis_first {i j k : V} (hij : i ≠ j) (hik : i ≠ k) (hjk : j ≠ k) (x : H) :
    P.XX (i,j) (P.YY (i,k) x) = -P.YY (i,k) (P.XX (i,j) x) := by
  change P.X i (P.X j (P.Y i (P.Y k x))) = -P.Y i (P.Y k (P.X i (P.X j x)))
  rw [P.xy hij.symm,P.xy hjk,← P.xy hik,P.anti,neg_neg]

lemma axis_near {e f : V × V} (he : e.1 ≠ e.2) (hf : f.1 ≠ f.2)
    (ht : touch e f) (hne : e ≠ f) (hr : e ≠ f.swap) (x : H) :
    P.XX e (P.YY f x) = -P.YY f (P.XX e x) := by
  obtain ⟨i,j⟩ := e
  obtain ⟨k,l⟩ := f
  simp only [touch,Prod.swap_prod_mk,ne_eq,Prod.mk.injEq] at he hf ht hne hr
  have xs : ∀ a b, P.XX (a,b) = P.XX (b,a) := fun a b => LinearMap.ext (P.xc a b)
  have ys : ∀ a b, P.YY (a,b) = P.YY (b,a) := fun a b => LinearMap.ext (P.yc a b)
  rcases ht with h | h | h | h
  · subst k
    exact P.axis_first he hf (by grind) x
  · subst k
    rw [xs i j]
    exact P.axis_first (Ne.symm he) hf (by grind) x
  · subst l
    rw [ys k i]
    exact P.axis_first he (Ne.symm hf) (by grind) x
  · subst l
    rw [xs i j,ys k j]
    exact P.axis_first (Ne.symm he) (Ne.symm hf) (by grind) x

end QuantumXY.Pauli
