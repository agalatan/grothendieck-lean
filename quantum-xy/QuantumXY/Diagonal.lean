import QuantumXY.SDP
import Mathlib.Algebra.QuadraticDiscriminant

/-! Deriving the diagonal and two-vertex constraints from positivity.
Strictly positive vertex masses are a hypothesis here. `Weights.prepare` obtains
them by padding the weights, which keeps isolated vertices in the register. -/
noncomputable section
namespace QuantumXY.Graph
variable {V H : Type*} [Fintype V] [NormedAddCommGroup H] [InnerProductSpace ℝ H]

private def spike [DecidableEq V] (i : V) (x : H) (k : V) : H :=
  if k = i then x else 0

variable (G : Graph V)

private lemma spike_form [DecidableEq V] (y : V → ℝ) (i j : V) (x z : H) :
    G.form y (spike i x) (spike j z) =
      G.μ i * ((if i = j then y i else 0) + G.q i j) * inner ℝ x z := by
  have he : G.nbr (spike j z) i = G.q i j • z := by
    simp [nbr,spike,smul_ite]
  unfold form mean
  rw [Finset.sum_eq_single i]
  · simp only [action,he]
    simp only [spike, ite_true, inner_add_right, real_inner_smul_right]
    split
    · ring
    · rw [inner_zero_right]
      ring
  · intro k _ hki
    simp [spike,hki]
  · simp

theorem psd_constraints (hμ : ∀ i, 0 < G.μ i) (loopless : ∀ i, G.q i i = 0)
    {w : V → H} (hw : ∀ i, ‖w i‖ = 1) {y : V → ℝ} (psd : ∀ f : V → H, 0 ≤ G.form y f f) :
    (∀ i, 0 ≤ y i) ∧ (∀ i j, G.q i j * G.q j i ≤ y i * y j) := by
  classical
  have hy : ∀ i, 0 ≤ y i := by
    intro i
    have h := psd (spike i (w i))
    rw [spike_form, ite_eq_left rfl, loopless, add_zero, real_inner_self_eq_norm_sq, hw,
      one_pow, mul_one] at h
    exact nonneg_of_mul_nonneg_right h (hμ i)
  refine ⟨hy,fun i j => ?_⟩
  by_cases hij : i = j
  · subst j
    rw [loopless, mul_zero]
    exact mul_self_nonneg _
  have ht : ∀ r : ℝ, 0 ≤ (G.μ i*y i)*(r*r) + (-2*G.μ i*G.q i j)*r + G.μ j*y j := by
    intro r
    let a := spike i (r • w i)
    let b := spike j (w i)
    have h := psd (a-b)
    rw [form_sub, G.form_symm y (a-b) a, form_sub, G.form_symm y (a-b) b, form_sub,
      G.form_symm y b a] at h
    unfold a b at h
    simp only [spike_form,ite_true,ite_eq_right hij,loopless,real_inner_smul_left,
      real_inner_smul_right] at h
    simp only [real_inner_self_eq_norm_sq,hw] at h
    linarith only [h]
  have h := discrim_le_zero ht
  unfold discrim at h
  apply le_of_mul_le_mul_left _ (mul_pos (hμ i) (hμ j))
  linarith only [h,congrArg (G.μ i*G.q i j * ·) (G.balance i j)]

/-- The gap vanishes at the exact maximizer, so the Schur bound forces
each individual row residual to vanish. -/
theorem psd_dual (hμ : ∀ i, 0 < G.μ i) (loopless : ∀ i, G.q i i = 0)
    {w : V → H} (hw : ∀ i, ‖w i‖ = 1)
    (psd : ∀ f : V → H, 0 ≤ G.form (G.localX w) f f) :
    G.Dual (G.localX w) w := by
  obtain ⟨hy,hm⟩ := G.psd_constraints hμ loopless hw psd
  refine ⟨hy,psd,hm,hw,fun i => ?_⟩
  have h := G.schur hy psd w
  rw [form_unit G _ hw,show mean G.μ (G.localX w) = G.arc (corr w) from rfl,sub_self] at h
  have hn : ∀ j, 0 ≤ G.μ j * ((G.err (G.localX w) w j)^2 / (1+G.localX w j)) := by
    intro j
    have := hy j
    have := hμ j
    positivity
  have hi := (Finset.single_le_sum (fun j _ => hn j) (Finset.mem_univ i)).trans h
  have he := (mul_eq_zero.mp (le_antisymm hi (hn i))).resolve_left (hμ i).ne'
  have hp : 0 < 1+G.localX w i := by linarith [hy i]
  exact norm_eq_zero.mp (sq_eq_zero_iff.mp ((div_eq_zero_iff.mp he).resolve_right hp.ne'))

end QuantumXY.Graph
