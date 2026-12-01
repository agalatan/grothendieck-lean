-- Grothe/Chaos/Fourth/Statement.lean
import Mathlib

/-!
# Standalone statement: `L¹`–`L²` and cumulant inequalities on fourth Wiener chaos

This file holds the definitions for the standalone fourth-chaos formalization in
`Grothe/Chaos/Fourth/`.
Like `Grothe/Statement.lean`, it imports **only `Mathlib`** and contains **only definitions, no
proofs**: reading this file and `Grothe/Chaos/Fourth/MainResult.lean` suffices to inspect the exact
mathematical statements verified in CI alongside `Grothe/MainResult.lean`, without reading any
internal modules of the repository.

Let `γ_d` (`gaussianMeasure d`) be the standard Gaussian probability measure `𝒩(0, I_d)` on `ℝ^d`
(`Fin d → ℝ`, the product of `d` independent copies of `ProbabilityTheory.gaussianReal 0 1`):

* **Real fourth Wiener chaos `V₄(ℝ^d)` — Ornstein–Uhlenbeck presentation (`IsRealFourthChaos F`)**:
  a real multivariate polynomial `F : MvPolynomial (Fin d) ℝ` of total degree at most `4` satisfying
  `ornsteinUhlenbeck F = -(4 * F)` for `L = ∑ᵢ (∂ᵢ² - xᵢ ∂ᵢ)`.
* **Real fourth Wiener chaos `V₄(ℝ^d)` — explicit Wick-quartic presentation (`wickQuartic T`)**:
  for any real 4-tensor `T : Fin d → Fin d → Fin d → Fin d → ℝ`,
  `wickQuartic T x = ∑_{i,j,k,l} T_{ijkl} He₄(x; i, j, k, l)`.
* **Complex `(3, 1)`-chaos `H_{3,1}(ℂ^n)` — explicit Wick presentation (`complexWick31 c`)**:
  in normalized standard complex Gaussian coordinates `z_ℓ(x) = (x_ℓ + i x_{n+ℓ}) / √2` on `ℝ^{2n}`
  (`E|z_ℓ|² = 1`), for any complex 4-tensor `c : Fin n → Fin n → Fin n → Fin n → ℂ`,
  `complexWick31 c x = ∑_{a,b,q,k} c_{abqk} (z_a z_b z_q conj(z_k) - δ_{ak} z_b z_q`
  `- δ_{bk} z_a z_q - δ_{qk} z_a z_b)`.
* **Complex `(2, 2)`-chaos `H_{2,2}(ℂ^n)` — explicit Wick presentation (`complexWick22 c`)**:
  `complexWick22 c x = ∑_{a,b,j,k} c_{abjk} (z_a z_b conj(z_j) conj(z_k) - δ_{aj} z_b conj(z_k)`
  `- δ_{ak} z_b conj(z_j) - δ_{bj} z_a conj(z_k) - δ_{bk} z_a conj(z_j) + δ_{aj} δ_{bk} +`
  `δ_{ak} δ_{bj})`.
-/

namespace Grothe.Chaos.Fourth.Statement

open MeasureTheory MvPolynomial
open scoped ComplexConjugate

noncomputable section

/-- The standard `d`-dimensional Gaussian measure `𝒩(0, I_d)` on `Fin d → ℝ`. -/
def gaussianMeasure (d : ℕ) : Measure (Fin d → ℝ) :=
  Measure.pi fun _ : Fin d ↦ ProbabilityTheory.gaussianReal 0 1

/-- The polynomial Ornstein–Uhlenbeck generator `L = ∑ᵢ (∂ᵢ² - xᵢ ∂ᵢ)` on
`MvPolynomial (Fin d) ℝ`. -/
def ornsteinUhlenbeck {d : ℕ} (F : MvPolynomial (Fin d) ℝ) : MvPolynomial (Fin d) ℝ :=
  ∑ i : Fin d, (pderiv i (pderiv i F) - X i * pderiv i F)

/-- `F` belongs to real fourth Wiener chaos `V₄(ℝ^d)`: total degree `≤ 4` and `L F = -4 F`. -/
def IsRealFourthChaos {d : ℕ} (F : MvPolynomial (Fin d) ℝ) : Prop :=
  F.totalDegree ≤ 4 ∧ ornsteinUhlenbeck F = -(4 * F)

/-- Explicit real fourth-chaos Wick polynomial `I₄(T)(x)` of a 4-tensor
`T : Fin d → Fin d → Fin d → Fin d → ℝ`. -/
def wickQuartic {d : ℕ} (T : Fin d → Fin d → Fin d → Fin d → ℝ) (x : Fin d → ℝ) : ℝ :=
  ∑ i : Fin d, ∑ j : Fin d, ∑ k : Fin d, ∑ l : Fin d,
    T i j k l * (x i * x j * x k * x l
      - (if i = j then x k * x l else 0)
      - (if i = k then x j * x l else 0)
      - (if i = l then x j * x k else 0)
      - (if j = k then x i * x l else 0)
      - (if j = l then x i * x k else 0)
      - (if k = l then x i * x j else 0)
      + (if i = j ∧ k = l then 1 else 0)
      + (if i = k ∧ j = l then 1 else 0)
      + (if i = l ∧ j = k then 1 else 0))

/-- Normalized standard complex Gaussian coordinate `z_ℓ(x) = (x_ℓ + i x_{n+ℓ}) / √2`
on `ℝ^{2n}`. -/
def stdComplexCoord (n : ℕ) (l : Fin n) (x : Fin (n + n) → ℝ) : ℂ :=
  ⟨x (Fin.castAdd n l) / √2, x (Fin.natAdd n l) / √2⟩

/-- Explicit complex `(3, 1)`-Wick quartic in `H_{3,1}(ℂ^n)` for
`c : Fin n → Fin n → Fin n → Fin n → ℂ`. -/
def complexWick31 {n : ℕ} (c : Fin n → Fin n → Fin n → Fin n → ℂ) (x : Fin (n + n) → ℝ) : ℂ :=
  ∑ a : Fin n, ∑ b : Fin n, ∑ q : Fin n, ∑ k : Fin n,
    c a b q k * (stdComplexCoord n a x * stdComplexCoord n b x * stdComplexCoord n q x
        * conj (stdComplexCoord n k x)
      - (if a = k then stdComplexCoord n b x * stdComplexCoord n q x else 0)
      - (if b = k then stdComplexCoord n a x * stdComplexCoord n q x else 0)
      - (if q = k then stdComplexCoord n a x * stdComplexCoord n b x else 0))

/-- Explicit complex `(2, 2)`-Wick quartic in `H_{2,2}(ℂ^n)` for
`c : Fin n → Fin n → Fin n → Fin n → ℂ`. -/
def complexWick22 {n : ℕ} (c : Fin n → Fin n → Fin n → Fin n → ℂ) (x : Fin (n + n) → ℝ) : ℂ :=
  ∑ a : Fin n, ∑ b : Fin n, ∑ j : Fin n, ∑ k : Fin n,
    c a b j k * (stdComplexCoord n a x * stdComplexCoord n b x
        * conj (stdComplexCoord n j x) * conj (stdComplexCoord n k x)
      - (if a = j then stdComplexCoord n b x * conj (stdComplexCoord n k x) else 0)
      - (if a = k then stdComplexCoord n b x * conj (stdComplexCoord n j x) else 0)
      - (if b = j then stdComplexCoord n a x * conj (stdComplexCoord n k x) else 0)
      - (if b = k then stdComplexCoord n a x * conj (stdComplexCoord n j x) else 0)
      + (if a = j ∧ b = k then (1 : ℂ) else 0)
      + (if a = k ∧ b = j then (1 : ℂ) else 0))

end

end Grothe.Chaos.Fourth.Statement
