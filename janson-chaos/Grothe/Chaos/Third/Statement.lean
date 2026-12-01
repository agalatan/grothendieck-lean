-- Grothe/Chaos/Third/Statement.lean
import Mathlib

/-!
# Standalone statement: sharp `L¹`–`L²` inequalities on third Wiener chaos

This file holds the definitions for the standalone third-chaos formalization in
`Grothe/Chaos/Third/`.
Like `Grothe/Statement.lean`, it imports **only `Mathlib`** and contains **only definitions, no
proofs**: reading this file and `Grothe/Chaos/Third/MainResult.lean` suffices to inspect the exact
mathematical statements verified in CI alongside `Grothe/MainResult.lean`, without reading any
internal modules of the repository.

Let `γ_d` (`gaussianMeasure d`) be the standard Gaussian probability measure `𝒩(0, I_d)` on `ℝ^d`
(`Fin d → ℝ`, the product of `d` independent copies of `ProbabilityTheory.gaussianReal 0 1`):

* **Real third Wiener chaos `V₃(ℝ^d)` — Ornstein–Uhlenbeck presentation (`IsRealThirdChaos F`)**:
  a real multivariate polynomial `F : MvPolynomial (Fin d) ℝ` of total degree at most `3` satisfying
  `ornsteinUhlenbeck F = -(3 * F)` for `L = ∑ᵢ (∂ᵢ² - xᵢ ∂ᵢ)`.
* **Real third Wiener chaos `V₃(ℝ^d)` — explicit Wick-cubic presentation (`wickCubic T`)**:
  for any real 3-tensor `T : Fin d → Fin d → Fin d → ℝ`,
  `wickCubic T x = ∑_{i,j,k} T_{ijk} (x_i x_j x_k - δ_{ij} x_k - δ_{ik} x_j - δ_{jk} x_i)`.
* **Complex bi-chaos `H_{2,1}(ℂ^n)` — explicit Wick presentation (`complexWick21 c`)**:
  in normalized standard complex Gaussian coordinates `z_ℓ(x) = (x_ℓ + i x_{n+ℓ}) / √2` on `ℝ^{2n}`
  (`E|z_ℓ|² = 1`), for any complex 3-tensor `c : Fin n → Fin n → Fin n → ℂ`,
  `complexWick21 c x =`
  `∑_{a,b,k} c_{abk} (z_a(x) z_b(x) conj(z_k(x)) - δ_{ak} z_b(x) - δ_{bk} z_a(x))`.
-/

namespace Grothe.Chaos.Third.Statement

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

/-- `F` belongs to real third Wiener chaos `V₃(ℝ^d)`: total degree `≤ 3` and `L F = -3 F`. -/
def IsRealThirdChaos {d : ℕ} (F : MvPolynomial (Fin d) ℝ) : Prop :=
  F.totalDegree ≤ 3 ∧ ornsteinUhlenbeck F = -(3 * F)

/-- Explicit real third-chaos Wick polynomial `I₃(T)(x)` of a 3-tensor
`T : Fin d → Fin d → Fin d → ℝ`. -/
def wickCubic {d : ℕ} (T : Fin d → Fin d → Fin d → ℝ) (x : Fin d → ℝ) : ℝ :=
  ∑ i : Fin d, ∑ j : Fin d, ∑ k : Fin d,
    T i j k * (x i * x j * x k
      - (if i = j then x k else 0)
      - (if i = k then x j else 0)
      - (if j = k then x i else 0))

/-- Normalized standard complex Gaussian coordinate `z_ℓ(x) = (x_ℓ + i x_{n+ℓ}) / √2`
on `ℝ^{2n}`. -/
def stdComplexCoord (n : ℕ) (l : Fin n) (x : Fin (n + n) → ℝ) : ℂ :=
  ⟨x (Fin.castAdd n l) / √2, x (Fin.natAdd n l) / √2⟩

/-- Explicit complex `(2, 1)`-Wick cubic in `H_{2,1}(ℂ^n)` for `c : Fin n → Fin n → Fin n → ℂ`. -/
def complexWick21 {n : ℕ} (c : Fin n → Fin n → Fin n → ℂ) (x : Fin (n + n) → ℝ) : ℂ :=
  ∑ a : Fin n, ∑ b : Fin n, ∑ k : Fin n,
    c a b k * (stdComplexCoord n a x * stdComplexCoord n b x * conj (stdComplexCoord n k x)
      - (if a = k then stdComplexCoord n b x else 0)
      - (if b = k then stdComplexCoord n a x else 0))

end

end Grothe.Chaos.Third.Statement
