import Mathlib

/-!
# Janson's first-moment problem for Gaussian polynomials

Fix n independent standard real Gaussian coordinates. Their Ornstein–Uhlenbeck
generator is the Laplacian minus the radial derivative. A real polynomial is in
order k if it has degree at most k and generator eigenvalue −k.

The sharp constant comparing the first absolute moment to the root second moment
is √(2/π) for one component and √π/2 for two components of the same positive order.
The companion file `Chaos.MainResult` proves both comparisons, strictness in higher
orders, and the real equality cases. The definitions here depend only on Mathlib.

Agent-ID: codex-4db8 · #1203
-/

open MeasureTheory ProbabilityTheory MvPolynomial

noncomputable section
namespace Chaos

/-- The joint law of n independent standard normal variables. -/
def gaussianMeasure (n : ℕ) : Measure (Fin n → ℝ) :=
  Measure.pi fun _ ↦ gaussianReal 0 1

variable {n : ℕ}

/-- The Ornstein–Uhlenbeck generator Δ − x · ∇ on real polynomials. -/
def ornsteinUhlenbeck (F : MvPolynomial (Fin n) ℝ) : MvPolynomial (Fin n) ℝ :=
  ∑ i, (pderiv i (pderiv i F) - X i * pderiv i F)

/-- Real homogeneous Wiener chaos of order k. The zero polynomial belongs to every order. -/
def IsRealChaos (k : ℕ) (F : MvPolynomial (Fin n) ℝ) : Prop :=
  F.totalDegree ≤ k ∧ ornsteinUhlenbeck F = -((k : MvPolynomial (Fin n) ℝ) * F)

variable {k p q : ℕ}

/-! ## Wick presentations

Multiplication by a coordinate followed by subtraction of the corresponding
derivative is the Gaussian creation operator. Repeated indices are allowed.
The two coefficient arrays below need no symmetry assumption.
-/

/-- Append one real Gaussian to a Wick product. -/
def create (i : Fin n) (P : MvPolynomial (Fin n) ℝ) :=
  X i * P - pderiv i P

/-- The order of the list is the order of the Wick product. -/
def wickWord : List (Fin n) → MvPolynomial (Fin n) ℝ
  | [] => 1
  | i :: is => create i (wickWord is)

/-- Real multiple Wiener integral of a tensor, in polynomial form. -/
def wickPolynomial (T : (Fin k → Fin n) → ℝ) : MvPolynomial (Fin n) ℝ :=
  ∑ a, C (T a) * wickWord (List.ofFn a)

def realWick (T : (Fin k → Fin n) → ℝ) (x : Fin n → ℝ) : ℝ :=
  eval x (wickPolynomial T)

/-- A standard complex Gaussian uses two independent standard real coordinates. -/
def stdComplexCoord (n : ℕ) (i : Fin n) (x : Fin (n + n) → ℝ) : ℂ :=
  ⟨x (Fin.castAdd n i) / √2, x (Fin.natAdd n i) / √2⟩

/-- Real and imaginary polynomials on the same realification. -/
abbrev ComplexPair (n : ℕ) := MvPolynomial (Fin (n+n)) ℝ × MvPolynomial (Fin (n+n)) ℝ

def evalPair (P : ComplexPair n) (x : Fin (n+n) → ℝ) : ℂ :=
  ⟨eval x P.1, eval x P.2⟩

/-- For a standard coordinate Z, apply (createₓ + i createᵧ)/√2.
For its conjugate, change the sign of the imaginary term. -/
def createComplex (i : Fin n) (bar : Bool) (P : ComplexPair n) : ComplexPair n :=
  let a := Fin.castAdd n i
  let b := Fin.natAdd n i
  let s : ℝ := if bar then -1 else 1
  (C (√2)⁻¹ * (create a P.1 - C s * create b P.2),
   C (√2)⁻¹ * (create a P.2 + C s * create b P.1))

def complexWord : List (Fin n × Bool) → ComplexPair n
  | [] => (1, 0)
  | (i, bar) :: is => createComplex i bar (complexWord is)

/-- Multiply a polynomial pair by a complex scalar. -/
def scalePair (z : ℂ) (P : ComplexPair n) : ComplexPair n :=
  (C z.re * P.1 - C z.im * P.2, C z.re * P.2 + C z.im * P.1)

/-- The first p slots use Z and the last q slots use its conjugate. -/
def complexWickPolynomial (c : (Fin p → Fin n) → (Fin q → Fin n) → ℂ) : ComplexPair n :=
  ∑ a, ∑ b, scalePair (c a b) (complexWord
    ((List.ofFn a).map (fun i ↦ (i, false)) ++ (List.ofFn b).map (fun i ↦ (i, true))))

def complexWick (c : (Fin p → Fin n) → (Fin q → Fin n) → ℂ) (x : Fin (n+n) → ℝ) : ℂ :=
  evalPair (complexWickPolynomial c) x

end Chaos
