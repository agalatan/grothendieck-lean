import QuantumXY.Graph

/-! The dual quadratic form and its residual estimate (3), directly for vector
inputs. The proof tests positivity on f minus the scaled residual. -/
noncomputable section
namespace QuantumXY
variable {V H : Type*} [Fintype V] [NormedAddCommGroup H] [InnerProductSpace ℝ H]

def corr (f : V → H) (i j : V) : ℝ := -inner ℝ (f i) (f j)

omit [Fintype V] in
lemma corr_bounds {f : V → H} (hf : ∀ i, ‖f i‖ = 1) (i j : V) :
    -1 ≤ corr f i j ∧ corr f i j ≤ 1 := by
  have h := abs_real_inner_le_norm (f i) (f j)
  rw [hf, hf, one_mul, abs_le] at h
  unfold corr
  constructor <;> linarith

namespace Graph
variable (G : Graph V)

def nbr (f : V → H) (i : V) : H := ∑ j, G.q i j • f j
def action (y : V → ℝ) (f : V → H) (i : V) : H := y i • f i + G.nbr f i
def err (y : V → ℝ) (f : V → H) (i : V) : ℝ := ‖G.action y f i‖
def form (y : V → ℝ) (f g : V → H) : ℝ :=
  mean G.μ fun i => inner ℝ (f i) (G.action y g i)

lemma form_expand (y : V → ℝ) (f g : V → H) :
    G.form y f g = mean G.μ (fun i => y i * inner ℝ (f i) (g i)) +
      G.arc (fun i j => inner ℝ (f i) (g j)) := by
  simp only [form, action, inner_add_right, real_inner_smul_right, mean_add, arc]
  simp only [nbr, inner_sum, real_inner_smul_right, mean]

lemma form_symm (y : V → ℝ) (f g : V → H) : G.form y f g = G.form y g f := by
  rw [form_expand, form_expand, ← G.swap (fun i j => inner ℝ (g i) (f j))]
  simp only [real_inner_comm (g _) (f _)]

lemma form_sub (y : V → ℝ) (f g h : V → H) :
    G.form y f (g-h) = G.form y f g - G.form y f h := by
  have hs : ∀ i, G.action y (g-h) i = G.action y g i - G.action y h i := by
    intro i
    simp only [action, Pi.sub_apply, nbr, smul_sub, Finset.sum_sub_distrib, sub_add_sub_comm]
  simp only [form, hs, inner_sub_right, mean_sub]

lemma form_upper (y : V → ℝ) (f : V → H) :
    G.form y f f ≤ mean G.μ (fun i => (1+y i)*‖f i‖^2) := by
  have h := G.arc_mono (f := fun i j => 2 * inner ℝ (f i) (f j))
    (g := fun i j => ‖f i‖^2 + ‖f j‖^2) (fun i j => by
      have hh := sq_nonneg ‖f i - f j‖
      rw [norm_sub_sq_real] at hh
      linarith)
  rw [arc_mul, arc_add, left, right] at h
  rw [form_expand]
  simp only [real_inner_self_eq_norm_sq, add_mul, one_mul, mean_add]
  linarith

lemma form_unit {f : V → H} (y : V → ℝ) (hf : ∀ i, ‖f i‖ = 1) :
    G.form y f f = mean G.μ y - G.arc (corr f) := by
  rw [form_expand]
  simp only [real_inner_self_eq_norm_sq, hf, one_pow, mul_one, arc, corr, mean,
    mul_neg, Finset.sum_neg_distrib, sub_neg_eq_add]

/-- Schur estimate for the weighted SDP dual. -/
theorem schur {y : V → ℝ} (hy : ∀ i, 0 ≤ y i)
    (psd : ∀ f : V → H, 0 ≤ G.form y f f) (f : V → H) :
    mean G.μ (fun i => (G.err y f i)^2 / (1+y i)) ≤ G.form y f f := by
  let h := fun i => (1+y i)⁻¹ • G.action y f i
  have id₁ : ∀ i, inner ℝ (h i) (G.action y f i) = (G.err y f i)^2 / (1+y i) := by
    intro i
    simp only [h, real_inner_smul_left, real_inner_self_eq_norm_sq, err]
    ring
  have id₂ : ∀ i, (1+y i)*‖h i‖^2 = (G.err y f i)^2 / (1+y i) := by
    intro i
    have hp : 0 < 1+y i := by linarith [hy i]
    simp only [h, norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hp), err]
    field_simp
  have hp := psd (f-h)
  rw [form_sub, G.form_symm y (f-h) f, form_sub,
    G.form_symm y (f-h) h, form_sub, G.form_symm y f h] at hp
  have he : G.form y h f = mean G.μ (fun i => (G.err y f i)^2 / (1+y i)) := by
    simp only [form, id₁]
  have hb := G.form_upper y h
  simp only [id₂] at hb
  linarith only [hp, hb, he]

def localX (g : V → H) (i : V) : ℝ := mean (G.q i) (corr g i)
def localB (g : V → H) (i : V) : ℝ := ‖G.nbr g i‖^2

lemma inner_nbr (g : V → H) (i : V) :
    inner ℝ (g i) (G.nbr g i) = -G.localX g i := by
  simp only [localX, corr, mean, nbr, inner_sum, real_inner_smul_right, mul_neg,
    Finset.sum_neg_distrib, neg_neg]

lemma local_gram {g : V → H} (hg : ∀ i, ‖g i‖ = 1) (i : V) :
    (G.localX g i)^2 ≤ G.localB g i := by
  have h := abs_real_inner_le_norm (g i) (G.nbr g i)
  rw [inner_nbr, abs_neg, hg, one_mul] at h
  unfold localB
  nlinarith [sq_abs (G.localX g i), abs_nonneg (G.localX g i)]

/-- Inequality (3), including the exact loss of the quantum Gram vectors. -/
theorem trace_bound {y : V → ℝ} (hy : ∀ i, 0 ≤ y i)
    (psd : ∀ f : V → H, 0 ≤ G.form y f f) {g : V → H} (hg : ∀ i, ‖g i‖ = 1) :
    mean G.μ (fun i => residual (y i) (G.localX g i) (G.localB g i)) ≤
      mean G.μ y - G.arc (corr g) := by
  have h := G.schur hy psd g
  rw [form_unit G y hg] at h
  have he : ∀ i, residual (y i) (G.localX g i) (G.localB g i) =
      (G.err y g i)^2 / (1+y i) := by
    intro i
    unfold residual err action localB
    rw [norm_add_sq_real, norm_smul, Real.norm_eq_abs, abs_of_nonneg (hy i), hg,
      real_inner_smul_left, inner_nbr]
    ring
  simp only [he]
  exact h

end Graph
end QuantumXY
