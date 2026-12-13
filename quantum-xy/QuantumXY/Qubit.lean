import QuantumXY.Variance
import Mathlib.Analysis.InnerProductSpace.PiL2

/-! The physical representation on complex amplitudes indexed by bit strings.
The real inner product on this space sums the real parts of the Hermitian
products at each computational basis vector. -/
noncomputable section
namespace QuantumXY.Qubit

abbrev State (V : Type*) [Fintype V] [DecidableEq V] :=
  EuclideanSpace ℂ (V → Bool)

variable {V : Type*} [DecidableEq V]

def toggle (i : V) (b : V → Bool) : V → Bool :=
  fun j => if j = i then !(b j) else b j

lemma twice (i : V) : Function.Involutive (toggle i) := by
  intro b
  funext j
  by_cases h : j = i <;> simp [toggle,h]

lemma commute (i j : V) (b : V → Bool) :
    toggle j (toggle i b) = toggle i (toggle j b) := by
  funext k
  unfold toggle
  split_ifs <;> rfl

def phase (a : Bool) : ℂ := if a then Complex.I else -Complex.I

lemma phase_flip (a : Bool) : phase (!a) = -phase a := by
  cases a <;> simp [phase]

lemma phase_sq (a : Bool) : phase a * phase a = -1 := by
  cases a <;> simp [phase,Complex.I_mul_I]

lemma phase_iso (a : Bool) (x y : ℂ) :
    inner ℝ (phase a*x) (phase a*y) = inner ℝ x y := by
  cases a <;> simp [phase, Complex.inner, Complex.mul_re, Complex.mul_im]

variable [Fintype V]

def gate (i : V) (f : Bool → ℂ) : State V →ₗ[ℝ] State V where
  toFun x := WithLp.toLp 2 fun b => f (b i) * x (toggle i b)
  map_add' x y := by
    apply PiLp.ext
    intro b
    exact mul_add (f (b i)) (x (toggle i b)) (y (toggle i b))
  map_smul' r x := by
    apply PiLp.ext
    intro b
    change f (b i) * (r • x (toggle i b)) = r • (f (b i) * x (toggle i b))
    rw [mul_smul_comm]

def X (i : V) := gate i (fun _ => 1)
def Y (i : V) := gate i phase

lemma X_apply (i : V) (x : State V) (b : V → Bool) :
    X i x b = x (toggle i b) := one_mul _
lemma Y_apply (i : V) (x : State V) (b : V → Bool) :
    Y i x b = phase (b i) * x (toggle i b) := rfl

lemma X_sq (i : V) (x : State V) : X i (X i x) = x := by
  apply PiLp.ext
  intro b
  rw [X_apply,X_apply,twice i b]

lemma Y_sq (i : V) (x : State V) : Y i (Y i x) = x := by
  apply PiLp.ext
  intro b
  rw [Y_apply,Y_apply,twice i b,show toggle i b i = !(b i) by simp [toggle],
    phase_flip,← mul_assoc,mul_neg,phase_sq,neg_neg,one_mul]

private lemma iso (i : V) (x y : State V) :
    (∑ b, inner ℝ (x (toggle i b)) (y (toggle i b))) = inner ℝ x y :=
  Equiv.sum_comp (Function.Involutive.toPerm (toggle i) (twice i))
    (fun b => inner ℝ (x b) (y b))

/-- The Pauli representation on a register of |V| qubits. -/
def operators (V : Type*) [Fintype V] [DecidableEq V] : Pauli V (State V) where
  X := X
  Y := Y
  adjX i a b := by
    have h : ∀ x y, inner ℝ (X i x) (X i y) = inner ℝ x y := by
      intro x y
      rw [PiLp.inner_apply]
      simp only [X_apply]
      exact iso i x y
    simpa only [X_sq] using h a (X i b)
  adjY i a b := by
    have h : ∀ x y, inner ℝ (Y i x) (Y i y) = inner ℝ x y := by
      intro x y
      rw [PiLp.inner_apply]
      simp only [Y_apply,phase_iso]
      exact iso i x y
    simpa only [Y_sq] using h a (Y i b)
  sqX := X_sq
  sqY := Y_sq
  anti i x := by
    apply PiLp.ext
    intro b
    simp only [Y_apply,X_apply,PiLp.neg_apply,show toggle i b i = !(b i) by simp [toggle],
      phase_flip,neg_mul,neg_neg]
  xx _ x := by
    apply PiLp.ext
    intro b
    simp only [X_apply, commute]
  yy := by
    intro i j hij x
    apply PiLp.ext
    intro b
    simp only [Y_apply,show toggle i b j = b j by simp [toggle,hij.symm],
      show toggle j b i = b i by simp [toggle,hij], commute i j]
    ring
  xy := by
    intro i j hij x
    apply PiLp.ext
    intro b
    simp only [Y_apply,X_apply,show toggle i b j = b j by simp [toggle,hij.symm],commute i j]

end QuantumXY.Qubit
