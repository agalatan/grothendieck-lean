import QuantumXY.Phase
import Mathlib.Analysis.InnerProductSpace.Basic

/-! A normalized undirected weighted graph as a reversible transition matrix.
Zero-weight edges are harmless. For a graph with positive degrees d i = ∑ j, w i j
take μ i = d i / T and q i j = w i j / d i, where T = ∑ i, d i is the sum of the
weights over ordered pairs (`Weights.normalize`). -/
noncomputable section
namespace QuantumXY

variable {V : Type*} [Fintype V]

def mean (p f : V → ℝ) : ℝ := ∑ i, p i * f i

lemma mean_add (p f g : V → ℝ) :
    mean p (fun i => f i + g i) = mean p f + mean p g := by
  simp only [mean, mul_add, Finset.sum_add_distrib]

lemma mean_sub (p f g : V → ℝ) :
    mean p (fun i => f i - g i) = mean p f - mean p g := by
  simp only [mean, mul_sub, Finset.sum_sub_distrib]

lemma mean_mul (p f : V → ℝ) (a : ℝ) :
    mean p (fun i => a * f i) = a * mean p f := by
  simp only [mean, Finset.mul_sum, mul_left_comm a]

lemma mean_const {p : V → ℝ} (hp : ∑ i, p i = 1) (a : ℝ) :
    mean p (fun _ => a) = a := by
  simp only [mean, ← Finset.sum_mul, hp, one_mul]

lemma mean_mono {p f g : V → ℝ} (hp : ∀ i, 0 ≤ p i) (h : ∀ i, f i ≤ g i) :
    mean p f ≤ mean p g :=
  Finset.sum_le_sum fun i _ => mul_le_mul_of_nonneg_left (h i) (hp i)

structure Graph (V : Type*) [Fintype V] where
  μ : V → ℝ
  q : V → V → ℝ
  μ0 : ∀ i, 0 ≤ μ i
  q0 : ∀ i j, 0 ≤ q i j
  total : ∑ i, μ i = 1
  row : ∀ i, ∑ j, q i j = 1
  balance : ∀ i j, μ i * q i j = μ j * q j i

namespace Graph

variable (G : Graph V)

/-- Average over oriented edges, each counted with half the undirected weight. -/
def arc (f : V → V → ℝ) : ℝ := mean G.μ fun i => mean (G.q i) (f i)

lemma swap (f : V → V → ℝ) : G.arc (fun i j => f j i) = G.arc f := by
  unfold arc mean
  simp only [Finset.mul_sum, ← mul_assoc]
  rw [Finset.sum_comm]
  exact Finset.sum_congr rfl fun i _ =>
    Finset.sum_congr rfl fun j _ => by rw [G.balance j i]

lemma left (f : V → ℝ) : G.arc (fun i _ => f i) = mean G.μ f := by
  unfold arc
  simp only [mean_const (G.row _)]

lemma right (f : V → ℝ) : G.arc (fun _ j => f j) = mean G.μ f :=
  (G.swap (fun i _ => f i)).trans (G.left f)

lemma arc_const (a : ℝ) : G.arc (fun _ _ => a) = a :=
  (G.left (fun _ => a)).trans (mean_const G.total a)

lemma arc_add (f g : V → V → ℝ) :
    G.arc (fun i j => f i j + g i j) = G.arc f + G.arc g := by
  simp only [arc, mean_add]

lemma arc_sub (f g : V → V → ℝ) :
    G.arc (fun i j => f i j - g i j) = G.arc f - G.arc g := by
  simp only [arc, mean_sub]

lemma arc_mul (f : V → V → ℝ) (a : ℝ) :
    G.arc (fun i j => a * f i j) = a * G.arc f := by
  simp only [arc, mean_mul]

lemma arc_mono {f g : V → V → ℝ} (h : ∀ i j, f i j ≤ g i j) : G.arc f ≤ G.arc g :=
  mean_mono G.μ0 fun i => mean_mono (G.q0 i) (h i)

/-- Cauchy–Schwarz for the vertex distribution, by nonnegativity of variance. -/
lemma square_mean (f : V → ℝ) : (mean G.μ f)^2 ≤ mean G.μ (fun i => (f i)^2) := by
  have h := mean_mono G.μ0 (f := fun i => (2 * mean G.μ f) * f i)
    (g := fun i => (f i)^2 + (mean G.μ f)^2)
    (fun i => by nlinarith [sq_nonneg (f i - mean G.μ f)])
  rw [mean_mul, mean_add, mean_const G.total] at h
  linarith

end Graph
end QuantumXY
