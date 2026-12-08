import Chaos.Core.WickProd
import Chaos.Fourth.Moments

/-!
# Contraction polytope, sharp `J₂`/`J₆` moments, Wiener–Itô products, and sixth cumulant on `V₄`

This module applies `Chaos.Core.WickProd` to the fourth chaos. It proves the contraction polytope,
moment bounds and sixth-cumulant inequalities used by the near-Gaussian resolvent (`NearGauss`)
and the signed `10 × 10` SOS hierarchy (`SharpSOSSound`).
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open Finset MeasureTheory MvPolynomial

namespace Chaos.Fourth

noncomputable section

/-! ### Section 1: Contraction invariants `invH3`, `invH2`, `invH1` and polytope facets -/

/-- Normalized `3`-contraction `M_{ij} = (1 / 24) ∑_{a,b,c} cw F [i,a,b,c] cw F [j,a,b,c]`. -/
def matM {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (i j : Fin d) : ℝ :=
  (1 / 24 : ℝ) * ∑ c : Fin d, ∑ b : Fin d, ∑ a : Fin d, cw F [i, a, b, c] * cw F [j, a, b, c]

/-- Normalized `2`-contraction `4`-tensor
`B_{abce} = (1 / 24) ∑_{u,v} cw F [a,b,u,v] cw F [c,e,u,v]`. -/
def tenB {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (a b c e : Fin d) : ℝ :=
  (1 / 24 : ℝ) * ∑ u : Fin d, ∑ v : Fin d, cw F [a, b, u, v] * cw F [c, e, u, v]

/-- Quartic contraction invariant `H₃(F) = ∑_{i,j} M_{ij}²`. -/
def invH3 {d : ℕ} (F : MvPolynomial (Fin d) ℝ) : ℝ :=
  ∑ i : Fin d, ∑ j : Fin d, (matM F i j) ^ 2

/-- Quartic contraction invariant `H₂(F) = ∑_{a,b,c,e} B_{abce}²`. -/
def invH2 {d : ℕ} (F : MvPolynomial (Fin d) ℝ) : ℝ :=
  ∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, ∑ e : Fin d, (tenB F a b c e) ^ 2

/-- Quartic cross-contraction invariant `H₁(F) = ∑_{a,b,c,e} B_{abce} B_{acbe}`. -/
def invH1 {d : ℕ} (F : MvPolynomial (Fin d) ℝ) : ℝ :=
  ∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, ∑ e : Fin d, tenB F a b c e * tenB F a c b e

/-- Scaled `3`-contraction norm `N₃(F) = 18 a₁(F) = 576 H₃(F)`. -/
def n3Param {d : ℕ} (F : MvPolynomial (Fin d) ℝ) : ℝ :=
  18 * a1Param F

/-- Scaled `2`-contraction norm `N₂(F) = 4 a₁(F) + 8 a₂(F) - 4 a₃(F) = 576 H₂(F)`. -/
def n2Param {d : ℕ} (F : MvPolynomial (Fin d) ℝ) : ℝ :=
  4 * a1Param F + 8 * a2Param F - 4 * a3Param F

private def wg4_4_0 : List (Fin 4 × Fin 4) := []
private def wg4_4_1 : List (Fin 4 × Fin 4) := [(0, 1)]
private def wg4_4_2 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1)]
private def wg4_4_3 : List (Fin 4 × Fin 4) := [(0, 1), (0, 2)]
private def wg4_4_4 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1), (0, 1)]
private def wg4_4_5 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1), (0, 2)]
private def wg4_4_6 : List (Fin 4 × Fin 4) := [(0, 1), (0, 2), (0, 3)]
private def wg4_4_7 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1), (0, 1), (0, 1)]
private def wg4_4_8 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1), (0, 1), (0, 2)]
private def wg4_4_9 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1), (0, 2), (0, 2)]
private def wg4_4_10 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1), (0, 2), (0, 3)]
private def wg4_4_11 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1), (0, 1), (0, 1), (2, 3)]
private def wg4_4_12 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1), (0, 1), (0, 2), (1, 2)]
private def wg4_4_13 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1), (0, 1), (0, 2), (1, 3)]
private def wg4_4_14 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1), (0, 2), (0, 2), (1, 2)]
private def wg4_4_15 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1), (0, 2), (0, 2), (1, 3)]
private def wg4_4_16 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1), (0, 2), (0, 3), (1, 2)]
private def wg4_4_17 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1), (0, 1), (0, 1), (2, 3), (2, 3)]
private def wg4_4_18 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1), (0, 1), (0, 2), (1, 2), (2, 3)]
private def wg4_4_19 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1), (0, 1), (0, 2), (1, 3), (2, 3)]
private def wg4_4_20 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1), (0, 2), (0, 2), (1, 2), (1, 2)]
private def wg4_4_21 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1), (0, 2), (0, 2), (1, 2), (1, 3)]
private def wg4_4_22 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1), (0, 2), (0, 2), (1, 3), (1, 3)]
private def wg4_4_23 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1), (0, 2), (0, 3), (1, 2), (1, 3)]
private def wg4_4_24 : List (Fin 4 × Fin 4) :=
  [(0, 1), (0, 1), (0, 1), (0, 1), (2, 3), (2, 3), (2, 3)]
private def wg4_4_25 : List (Fin 4 × Fin 4) :=
  [(0, 1), (0, 1), (0, 1), (0, 2), (1, 2), (2, 3), (2, 3)]
private def wg4_4_26 : List (Fin 4 × Fin 4) :=
  [(0, 1), (0, 1), (0, 1), (0, 2), (1, 3), (2, 3), (2, 3)]
private def wg4_4_27 : List (Fin 4 × Fin 4) :=
  [(0, 1), (0, 1), (0, 2), (0, 2), (1, 2), (1, 3), (2, 3)]
private def wg4_4_28 : List (Fin 4 × Fin 4) :=
  [(0, 1), (0, 1), (0, 2), (0, 2), (1, 3), (1, 3), (2, 3)]
private def wg4_4_29 : List (Fin 4 × Fin 4) :=
  [(0, 1), (0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]
private def wg4_4_30 : List (Fin 4 × Fin 4) :=
  [(0, 1), (0, 1), (0, 1), (0, 1), (2, 3), (2, 3), (2, 3), (2, 3)]
private def wg4_4_31 : List (Fin 4 × Fin 4) :=
  [(0, 1), (0, 1), (0, 1), (0, 2), (1, 3), (2, 3), (2, 3), (2, 3)]
private def wg4_4_32 : List (Fin 4 × Fin 4) :=
  [(0, 1), (0, 1), (0, 2), (0, 2), (1, 3), (1, 3), (2, 3), (2, 3)]
private def wg4_4_33 : List (Fin 4 × Fin 4) :=
  [(0, 1), (0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]

section wg4_4_sec
attribute [local irreducible] gval
variable {ι : Type*} [Fintype ι] [DecidableEq ι] {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ}
  (hE : IsGaussianExpectation E) {F : MvPolynomial ι ℝ} (hF : Chaos4 F)
include hE hF

private lemma wg4_4_moment : E (F ^ 4) = (1 / 192 : ℝ) * gval E F wg4_4_30
    + (1 / 6 : ℝ) * gval E F wg4_4_31 + (3 / 16 : ℝ) * gval E F wg4_4_32
    + (3 / 4 : ℝ) * gval E F wg4_4_33 := by
  rw [← gval_empty E F (N := 4)]
  change gval E F wg4_4_0 = _
  have h0 : ((4 : ℕ) : ℝ) * gval E F wg4_4_0 = _ :=
    gval_step_cert4 hE hF (v₀ := 3)
      (succ := [
        (0, ![0, 2, 3, 1], wg4_4_1),
        (1, ![2, 0, 3, 1], wg4_4_1),
        (2, ![2, 3, 0, 1], wg4_4_1)]) (by decide +kernel)
  have h1 : ((3 : ℕ) : ℝ) * gval E F wg4_4_1 = _ :=
    gval_step_cert4 hE hF (v₀ := 1)
      (succ := [
        (0, ![0, 1, 2, 3], wg4_4_2),
        (2, ![1, 0, 2, 3], wg4_4_3),
        (3, ![1, 0, 3, 2], wg4_4_3)]) (by decide +kernel)
  have h2 : ((2 : ℕ) : ℝ) * gval E F wg4_4_2 = _ :=
    gval_step_cert4 hE hF (v₀ := 1)
      (succ := [
        (0, ![0, 1, 2, 3], wg4_4_4),
        (2, ![1, 0, 2, 3], wg4_4_5),
        (3, ![1, 0, 3, 2], wg4_4_5)]) (by decide +kernel)
  have h3 : ((2 : ℕ) : ℝ) * gval E F wg4_4_3 = _ :=
    gval_step_cert4 hE hF (v₀ := 0)
      (succ := [
        (1, ![0, 1, 2, 3], wg4_4_5),
        (2, ![0, 2, 1, 3], wg4_4_5),
        (3, ![0, 1, 2, 3], wg4_4_6)]) (by decide +kernel)
  have h4 : ((1 : ℕ) : ℝ) * gval E F wg4_4_4 = _ :=
    gval_step_cert4 hE hF (v₀ := 1)
      (succ := [
        (0, ![0, 1, 2, 3], wg4_4_7),
        (2, ![1, 0, 2, 3], wg4_4_8),
        (3, ![1, 0, 3, 2], wg4_4_8)]) (by decide +kernel)
  have h5 : ((1 : ℕ) : ℝ) * gval E F wg4_4_5 = _ :=
    gval_step_cert4 hE hF (v₀ := 0)
      (succ := [
        (1, ![0, 1, 2, 3], wg4_4_8),
        (2, ![0, 1, 2, 3], wg4_4_9),
        (3, ![0, 1, 2, 3], wg4_4_10)]) (by decide +kernel)
  have h6 : ((1 : ℕ) : ℝ) * gval E F wg4_4_6 = _ :=
    gval_step_cert4 hE hF (v₀ := 0)
      (succ := [
        (1, ![0, 1, 2, 3], wg4_4_10),
        (2, ![0, 2, 1, 3], wg4_4_10),
        (3, ![0, 2, 3, 1], wg4_4_10)]) (by decide +kernel)
  have h7 : ((4 : ℕ) : ℝ) * gval E F wg4_4_7 = _ :=
    gval_step_cert4 hE hF (v₀ := 3) (succ := [(2, ![0, 1, 2, 3], wg4_4_11)]) (by decide +kernel)
  have h8 : ((1 : ℕ) : ℝ) * gval E F wg4_4_8 = _ :=
    gval_step_cert4 hE hF (v₀ := 1)
      (succ := [(2, ![0, 1, 2, 3], wg4_4_12), (3, ![0, 1, 2, 3], wg4_4_13)]) (by decide +kernel)
  have h9 : ((2 : ℕ) : ℝ) * gval E F wg4_4_9 = _ :=
    gval_step_cert4 hE hF (v₀ := 2)
      (succ := [(1, ![0, 1, 2, 3], wg4_4_14), (3, ![0, 2, 1, 3], wg4_4_15)]) (by decide +kernel)
  have h10 : ((2 : ℕ) : ℝ) * gval E F wg4_4_10 = _ :=
    gval_step_cert4 hE hF (v₀ := 1)
      (succ := [(2, ![0, 1, 2, 3], wg4_4_16), (3, ![0, 1, 3, 2], wg4_4_16)]) (by decide +kernel)
  have h11 : ((3 : ℕ) : ℝ) * gval E F wg4_4_11 = _ :=
    gval_step_cert4 hE hF (v₀ := 3) (succ := [(2, ![0, 1, 2, 3], wg4_4_17)]) (by decide +kernel)
  have h12 : ((2 : ℕ) : ℝ) * gval E F wg4_4_12 = _ :=
    gval_step_cert4 hE hF (v₀ := 2) (succ := [(3, ![0, 1, 2, 3], wg4_4_18)]) (by decide +kernel)
  have h13 : ((3 : ℕ) : ℝ) * gval E F wg4_4_13 = _ :=
    gval_step_cert4 hE hF (v₀ := 3) (succ := [(2, ![0, 1, 2, 3], wg4_4_19)]) (by decide +kernel)
  have h14 : ((1 : ℕ) : ℝ) * gval E F wg4_4_14 = _ :=
    gval_step_cert4 hE hF (v₀ := 2)
      (succ := [(1, ![0, 1, 2, 3], wg4_4_20), (3, ![0, 2, 1, 3], wg4_4_21)]) (by decide +kernel)
  have h15 : ((1 : ℕ) : ℝ) * gval E F wg4_4_15 = _ :=
    gval_step_cert4 hE hF (v₀ := 1)
      (succ := [(2, ![0, 1, 2, 3], wg4_4_21), (3, ![0, 1, 2, 3], wg4_4_22)]) (by decide +kernel)
  have h16 : ((1 : ℕ) : ℝ) * gval E F wg4_4_16 = _ :=
    gval_step_cert4 hE hF (v₀ := 1)
      (succ := [(2, ![1, 0, 2, 3], wg4_4_21), (3, ![0, 1, 2, 3], wg4_4_23)]) (by decide +kernel)
  have h17 : ((2 : ℕ) : ℝ) * gval E F wg4_4_17 = _ :=
    gval_step_cert4 hE hF (v₀ := 3) (succ := [(2, ![0, 1, 2, 3], wg4_4_24)]) (by decide +kernel)
  have h18 : ((1 : ℕ) : ℝ) * gval E F wg4_4_18 = _ :=
    gval_step_cert4 hE hF (v₀ := 2) (succ := [(3, ![0, 1, 2, 3], wg4_4_25)]) (by decide +kernel)
  have h19 : ((2 : ℕ) : ℝ) * gval E F wg4_4_19 = _ :=
    gval_step_cert4 hE hF (v₀ := 3) (succ := [(2, ![0, 1, 2, 3], wg4_4_26)]) (by decide +kernel)
  have h20 : ((4 : ℕ) : ℝ) * gval E F wg4_4_20 = _ :=
    gval_step_cert4 hE hF (v₀ := 3) (succ := []) (by decide +kernel)
  have h21 : ((1 : ℕ) : ℝ) * gval E F wg4_4_21 = _ :=
    gval_step_cert4 hE hF (v₀ := 2) (succ := [(3, ![0, 1, 2, 3], wg4_4_27)]) (by decide +kernel)
  have h22 : ((2 : ℕ) : ℝ) * gval E F wg4_4_22 = _ :=
    gval_step_cert4 hE hF (v₀ := 3) (succ := [(2, ![0, 1, 2, 3], wg4_4_28)]) (by decide +kernel)
  have h23 : ((2 : ℕ) : ℝ) * gval E F wg4_4_23 = _ :=
    gval_step_cert4 hE hF (v₀ := 3) (succ := [(2, ![0, 1, 2, 3], wg4_4_29)]) (by decide +kernel)
  have h24 : ((1 : ℕ) : ℝ) * gval E F wg4_4_24 = _ :=
    gval_step_cert4 hE hF (v₀ := 3) (succ := [(2, ![0, 1, 2, 3], wg4_4_30)]) (by decide +kernel)
  have h25 : ((2 : ℕ) : ℝ) * gval E F wg4_4_25 = _ :=
    gval_step_cert4 hE hF (v₀ := 3) (succ := []) (by decide +kernel)
  have h26 : ((1 : ℕ) : ℝ) * gval E F wg4_4_26 = _ :=
    gval_step_cert4 hE hF (v₀ := 3) (succ := [(2, ![0, 1, 2, 3], wg4_4_31)]) (by decide +kernel)
  have h27 : ((2 : ℕ) : ℝ) * gval E F wg4_4_27 = _ :=
    gval_step_cert4 hE hF (v₀ := 3) (succ := []) (by decide +kernel)
  have h28 : ((1 : ℕ) : ℝ) * gval E F wg4_4_28 = _ :=
    gval_step_cert4 hE hF (v₀ := 3) (succ := [(2, ![0, 1, 2, 3], wg4_4_32)]) (by decide +kernel)
  have h29 : ((1 : ℕ) : ℝ) * gval E F wg4_4_29 = _ :=
    gval_step_cert4 hE hF (v₀ := 3) (succ := [(2, ![0, 1, 2, 3], wg4_4_33)]) (by decide +kernel)
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,
    Nat.cast_ofNat, Nat.cast_one] at *
  linear_combination (1 / 4 : ℝ) * h0 + (1 / 4 : ℝ) * h1 + (1 / 8 : ℝ) * h2 + (1 / 4 : ℝ) * h3
      + (1 / 8 : ℝ) * h4 + (3 / 4 : ℝ) * h5 + (1 / 4 : ℝ) * h6 + (1 / 32 : ℝ) * h7 + (1 : ℝ) * h8
      + (3 / 8 : ℝ) * h9 + (3 / 4 : ℝ) * h10 + (1 / 96 : ℝ) * h11 + (1 / 2 : ℝ) * h12
      + (1 / 3 : ℝ) * h13 + (3 / 8 : ℝ) * h14 + (3 / 8 : ℝ) * h15 + (3 / 2 : ℝ) * h16
      + (1 / 192 : ℝ) * h17 + (1 / 2 : ℝ) * h18 + (1 / 6 : ℝ) * h19 + (3 / 32 : ℝ) * h20
      + (9 / 4 : ℝ) * h21 + (3 / 16 : ℝ) * h22 + (3 / 4 : ℝ) * h23 + (1 / 192 : ℝ) * h24
      + (1 / 4 : ℝ) * h25 + (1 / 6 : ℝ) * h26 + (9 / 8 : ℝ) * h27 + (3 / 16 : ℝ) * h28
      + (3 / 4 : ℝ) * h29
end wg4_4_sec

section polytope_facets

variable {d : ℕ} {F : MvPolynomial (Fin d) ℝ}

private lemma cw_rev4 {ι : Type*} (P : MvPolynomial ι ℝ) (a b c e : ι) :
    cw P [e, c, b, a] = cw P [a, b, c, e] :=
  cw_perm P (List.reverse_perm [a, b, c, e] : ([e, c, b, a] : List ι).Perm [a, b, c, e])

private lemma gsum_two {ι : Type*} [Fintype ι] {N : ℕ} (φ : (Fin N → List ι) → ℝ)
    (e₁ e₂ : Fin N × Fin N) (w : Fin N → List ι) :
    gsum φ [e₁, e₂] w = ∑ a, ∑ b, φ (addE e₂.1 e₂.2 b (addE e₁.1 e₁.2 a w)) := rfl

private lemma gsum_three {ι : Type*} [Fintype ι] {N : ℕ} (φ : (Fin N → List ι) → ℝ)
    (e₁ e₂ e₃ : Fin N × Fin N) (w : Fin N → List ι) :
    gsum φ [e₁, e₂, e₃] w
      = ∑ a, ∑ b, ∑ c, φ (addE e₃.1 e₃.2 c (addE e₂.1 e₂.2 b (addE e₁.1 e₁.2 a w))) := rfl

private lemma gsum_four {ι : Type*} [Fintype ι] {N : ℕ} (φ : (Fin N → List ι) → ℝ)
    (e₁ e₂ e₃ e₄ : Fin N × Fin N) (w : Fin N → List ι) :
    gsum φ [e₁, e₂, e₃, e₄] w = ∑ a, ∑ b, ∑ c, ∑ e,
      φ (addE e₄.1 e₄.2 e (addE e₃.1 e₃.2 c (addE e₂.1 e₂.2 b (addE e₁.1 e₁.2 a w)))) := rfl

lemma matM_symm (i j : Fin d) : matM F i j = matM F j i := by
  unfold matM
  apply congrArg ((1 / 24 : ℝ) * ·)
  exact Finset.sum_congr rfl fun c _ ↦ Finset.sum_congr rfl fun b _ ↦
    Finset.sum_congr rfl fun a _ ↦ mul_comm _ _

lemma tenB_symm12 (a b c e : Fin d) : tenB F b a c e = tenB F a b c e := by
  unfold tenB
  apply congrArg ((1 / 24 : ℝ) * ·)
  refine Finset.sum_congr rfl fun u _ ↦ Finset.sum_congr rfl fun v _ ↦ ?_
  rw [cw_perm F (List.Perm.swap a b [u, v])]

lemma tenB_symm34 (a b c e : Fin d) : tenB F a b e c = tenB F a b c e := by
  unfold tenB
  apply congrArg ((1 / 24 : ℝ) * ·)
  refine Finset.sum_congr rfl fun u _ ↦ Finset.sum_congr rfl fun v _ ↦ ?_
  rw [cw_perm F (List.Perm.swap c e [u, v])]

lemma tenB_symm_pair (a b c e : Fin d) : tenB F c e a b = tenB F a b c e := by
  unfold tenB
  apply congrArg ((1 / 24 : ℝ) * ·)
  exact Finset.sum_congr rfl fun u _ ↦ Finset.sum_congr rfl fun v _ ↦ mul_comm _ _

lemma invH3_nonneg : 0 ≤ invH3 F :=
  Finset.sum_nonneg fun _ _ ↦ Finset.sum_nonneg fun _ _ ↦ sq_nonneg _

lemma invH2_nonneg : 0 ≤ invH2 F :=
  Finset.sum_nonneg fun _ _ ↦ Finset.sum_nonneg fun _ _ ↦
    Finset.sum_nonneg fun _ _ ↦ Finset.sum_nonneg fun _ _ ↦ sq_nonneg _

lemma invH2_sub_invH1_nonneg : 0 ≤ invH2 F - invH1 F := by
  have hnn : 0 ≤ ∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, ∑ e : Fin d,
      (tenB F a b c e - tenB F a c b e) ^ 2 :=
    Finset.sum_nonneg fun _ _ ↦ Finset.sum_nonneg fun _ _ ↦
      Finset.sum_nonneg fun _ _ ↦ Finset.sum_nonneg fun _ _ ↦ sq_nonneg _
  have hswap : (∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, ∑ e : Fin d, (tenB F a c b e) ^ 2)
      = invH2 F := by
    unfold invH2
    refine Finset.sum_congr rfl fun a _ ↦ ?_
    exact Finset.sum_comm
  have hexp : (∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, ∑ e : Fin d,
        (tenB F a b c e - tenB F a c b e) ^ 2)
      = 2 * (invH2 F - invH1 F) := by
    have h1 : ∀ a b c e : Fin d, (tenB F a b c e - tenB F a c b e) ^ 2
        = (tenB F a b c e) ^ 2 - 2 * (tenB F a b c e * tenB F a c b e) + (tenB F a c b e) ^ 2 :=
      fun _ _ _ _ ↦ by ring
    simp_rw [h1, Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.mul_sum]
    rw [hswap]
    unfold invH2 invH1
    ring
  linarith

lemma Chaos4.cw_J2_eq_two_matM (hF : Chaos4 F) (i j : Fin d) :
    cw (J2 (gaussE d) F) [i, j] = 2 * matM F i j := by
  rw [hF.cw_J2_eq i j]
  unfold matM
  ring

lemma Chaos4.a1Param_eq_invH3 (hF : Chaos4 F) : a1Param F = 32 * invH3 F := by
  have hE := gaussE_isGaussianExpectation d
  unfold a1Param invH3
  rw [(hF.J2_chaos2 hE).second_moment_eq hE]
  simp_rw [hF.cw_J2_eq_two_matM, mul_pow, ← Finset.mul_sum]
  ring

lemma Chaos4.cw_J4c_eq_tenB (hF : Chaos4 F) (a b c e : Fin d) :
    cw (J4c (gaussE d) F) [a, b, c, e]
      = 4 * (tenB F a b c e + tenB F a c b e + tenB F a e b c) := by
  have hE := gaussE_isGaussianExpectation d
  have hdw := hF.J4c_dw_four hE [a, b, c, e] rfl
  change constantCoeff (dw (J4c (gaussE d) F) [a, b, c, e]) = _
  rw [hdw, constantCoeff_C]
  dsimp only [splits, List.flatMap, List.filter, List.length, beq_self_eq_true,
    Bool.false_eq_true, ↓reduceIte, List.map, List.sum_cons, List.sum_nil, List.cons_append,
    List.nil_append]
  norm_num
  unfold tenB
  simp only [Finset.mul_sum, ← Finset.sum_add_distrib]
  rw [Finset.sum_comm]
  exact Finset.sum_congr rfl fun u _ ↦ Finset.sum_congr rfl fun v _ ↦ by ring

lemma Chaos4.a2Param_eq_invH2_invH1 (hF : Chaos4 F) :
    a2Param F = 72 * invH2 F + 144 * invH1 F := by
  have hE := gaussE_isGaussianExpectation d
  have hJ4c := hF.J4c_chaos4 hE
  have hn := normSqList_four_eq hE hJ4c
  simp only [normSqList_succ, normSqList_zero] at hn
  have hrew : (∑ j₁ : Fin d, ∑ j₂ : Fin d, ∑ j₃ : Fin d, ∑ j₄ : Fin d,
        (cw (J4c (gaussE d) F) [j₄, j₃, j₂, j₁]) ^ 2)
      = ∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, ∑ e : Fin d,
        (cw (J4c (gaussE d) F) [a, b, c, e]) ^ 2 :=
    Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
      Finset.sum_congr rfl fun c _ ↦ Finset.sum_congr rfl fun e _ ↦ by
        rw [cw_rev4]
  rw [hrew] at hn
  simp_rw [hF.cw_J4c_eq_tenB] at hn
  have hexp : ∀ a b c e : Fin d,
      (4 * (tenB F a b c e + tenB F a c b e + tenB F a e b c)) ^ 2
        = 16 * (tenB F a b c e) ^ 2 + 16 * (tenB F a c b e) ^ 2 + 16 * (tenB F a e b c) ^ 2
          + 32 * (tenB F a b c e * tenB F a c b e)
          + 32 * (tenB F a b c e * tenB F a e b c)
          + 32 * (tenB F a c b e * tenB F a e b c) := fun _ _ _ _ ↦ by ring
  simp_rw [hexp, Finset.sum_add_distrib, ← Finset.mul_sum] at hn
  have hs2 : (∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, ∑ e : Fin d, (tenB F a c b e) ^ 2)
      = invH2 F := by
    unfold invH2; exact Finset.sum_congr rfl fun a _ ↦ Finset.sum_comm
  have hs3 : (∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, ∑ e : Fin d, (tenB F a e b c) ^ 2)
      = invH2 F := by
    trans ∑ a : Fin d, ∑ b : Fin d, ∑ e : Fin d, ∑ c : Fin d, (tenB F a e b c) ^ 2
    · exact Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦ Finset.sum_comm
    · unfold invH2; exact Finset.sum_congr rfl fun a _ ↦ Finset.sum_comm
  have hc2 : (∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, ∑ e : Fin d,
        tenB F a b c e * tenB F a e b c) = invH1 F := by
    trans ∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, ∑ e : Fin d, tenB F a b e c * tenB F a c b e
    · refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦ ?_
      exact Finset.sum_comm
    · refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
        Finset.sum_congr rfl fun c _ ↦ Finset.sum_congr rfl fun e _ ↦ ?_
      rw [tenB_symm34 a b c e]
  have hc3 : (∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, ∑ e : Fin d,
        tenB F a c b e * tenB F a e b c) = invH1 F := by
    trans ∑ a : Fin d, ∑ c : Fin d, ∑ b : Fin d, ∑ e : Fin d, tenB F a c b e * tenB F a e b c
    · exact Finset.sum_congr rfl fun a _ ↦ Finset.sum_comm
    · rw [← hc2]
      exact Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun c _ ↦
        Finset.sum_congr rfl fun b _ ↦ Finset.sum_congr rfl fun e _ ↦ by
          rw [tenB_symm34 a e b c]
  rw [hs2, hs3, hc2, hc3] at hn
  unfold invH2 invH1 at hn ⊢
  unfold a2Param
  linarith

private lemma gsum_pair23_4 {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (w : Fin 4 → List (Fin d))
    (hw2 : w 2 = []) (hw3 : w 3 = []) :
    gsum (phiC F) [(2, 3), (2, 3), (2, 3), (2, 3)] w
      = (cw F (w 0) * cw F (w 1)) * normSqList F 4 [] := by
  simp only [gsum_cons, gsum_nil, phiC, Fin.prod_univ_four, normSqList_succ, normSqList_zero]
  have hleaf : ∀ b₁ b₂ b₃ b₄ : Fin d,
      (let u := addE (2 : Fin 4) 3 b₄ (addE 2 3 b₃ (addE 2 3 b₂ (addE 2 3 b₁ w)))
       cw F (u 0) * cw F (u 1) * cw F (u 2) * cw F (u 3))
      = (cw F (w 0) * cw F (w 1)) * (cw F [b₄, b₃, b₂, b₁]) ^ 2 := fun b₁ b₂ b₃ b₄ ↦ by
    have h0 : addE (2 : Fin 4) 3 b₄ (addE 2 3 b₃ (addE 2 3 b₂ (addE 2 3 b₁ w))) 0 = w 0 := rfl
    have h1 : addE (2 : Fin 4) 3 b₄ (addE 2 3 b₃ (addE 2 3 b₂ (addE 2 3 b₁ w))) 1 = w 1 := rfl
    have h2 : addE (2 : Fin 4) 3 b₄ (addE 2 3 b₃ (addE 2 3 b₂ (addE 2 3 b₁ w))) 2
        = [b₄, b₃, b₂, b₁] := by simp [addE, hw2]
    have h3 : addE (2 : Fin 4) 3 b₄ (addE 2 3 b₃ (addE 2 3 b₂ (addE 2 3 b₁ w))) 3
        = [b₄, b₃, b₂, b₁] := by simp [addE, hw3]
    dsimp only; rw [h0, h1, h2, h3]; ring
  simp_rw [hleaf, ← Finset.mul_sum]

private lemma gsum_pair23_3 {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (w : Fin 4 → List (Fin d))
    (i j : Fin d) (hw2 : w 2 = [i]) (hw3 : w 3 = [j]) :
    gsum (phiC F) [(2, 3), (2, 3), (2, 3)] w = (cw F (w 0) * cw F (w 1)) * (24 * matM F i j) := by
  simp only [gsum_cons, gsum_nil, phiC, Fin.prod_univ_four]
  have hleaf : ∀ b₁ b₂ b₃ : Fin d,
      (let u := addE (2 : Fin 4) 3 b₃ (addE 2 3 b₂ (addE 2 3 b₁ w))
       cw F (u 0) * cw F (u 1) * cw F (u 2) * cw F (u 3))
      = (cw F (w 0) * cw F (w 1)) * (cw F [i, b₁, b₂, b₃] * cw F [j, b₁, b₂, b₃]) := by
    intro b₁ b₂ b₃
    have h0 : addE (2 : Fin 4) 3 b₃ (addE 2 3 b₂ (addE 2 3 b₁ w)) 0 = w 0 := rfl
    have h1 : addE (2 : Fin 4) 3 b₃ (addE 2 3 b₂ (addE 2 3 b₁ w)) 1 = w 1 := rfl
    have h2 : addE (2 : Fin 4) 3 b₃ (addE 2 3 b₂ (addE 2 3 b₁ w)) 2 = [b₃, b₂, b₁, i] := by
      simp [addE, hw2]
    have h3 : addE (2 : Fin 4) 3 b₃ (addE 2 3 b₂ (addE 2 3 b₁ w)) 3 = [b₃, b₂, b₁, j] := by
      simp [addE, hw3]
    dsimp only; rw [h0, h1, h2, h3, cw_rev4 F i b₁ b₂ b₃, cw_rev4 F j b₁ b₂ b₃]; ring
  simp_rw [hleaf, ← Finset.mul_sum]
  apply congrArg ((cw F (w 0) * cw F (w 1)) * ·)
  unfold matM
  have h2 : (∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, cw F [i, a, b, c] * cw F [j, a, b, c])
      = ∑ c : Fin d, ∑ b : Fin d, ∑ a : Fin d, cw F [i, a, b, c] * cw F [j, a, b, c] := by
    trans ∑ b : Fin d, ∑ c : Fin d, ∑ a : Fin d, cw F [i, a, b, c] * cw F [j, a, b, c]
    · rw [Finset.sum_comm]; exact Finset.sum_congr rfl fun b _ ↦ Finset.sum_comm
    · exact Finset.sum_comm
  rw [h2]; ring

private lemma gsum_pair23_2 {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (w : Fin 4 → List (Fin d))
    (x₁ x₂ y₁ y₂ : Fin d) (hw2 : w 2 = [x₂, x₁]) (hw3 : w 3 = [y₂, y₁]) :
    gsum (phiC F) [(2, 3), (2, 3)] w
      = (cw F (w 0) * cw F (w 1)) * (24 * tenB F x₁ x₂ y₁ y₂) := by
  simp only [gsum_cons, gsum_nil, phiC, Fin.prod_univ_four]
  have hleaf : ∀ v₁ v₂ : Fin d,
      (let u := addE (2 : Fin 4) 3 v₂ (addE 2 3 v₁ w)
       cw F (u 0) * cw F (u 1) * cw F (u 2) * cw F (u 3))
      = (cw F (w 0) * cw F (w 1)) * (cw F [x₁, x₂, v₁, v₂] * cw F [y₁, y₂, v₁, v₂]) := by
    intro v₁ v₂
    have h0 : addE (2 : Fin 4) 3 v₂ (addE 2 3 v₁ w) 0 = w 0 := rfl
    have h1 : addE (2 : Fin 4) 3 v₂ (addE 2 3 v₁ w) 1 = w 1 := rfl
    have h2 : addE (2 : Fin 4) 3 v₂ (addE 2 3 v₁ w) 2 = [v₂, v₁, x₂, x₁] := by simp [addE, hw2]
    have h3 : addE (2 : Fin 4) 3 v₂ (addE 2 3 v₁ w) 3 = [v₂, v₁, y₂, y₁] := by simp [addE, hw3]
    dsimp only; rw [h0, h1, h2, h3, cw_rev4 F x₁ x₂ v₁ v₂, cw_rev4 F y₁ y₂ v₁ v₂]; ring
  simp_rw [hleaf, ← Finset.mul_sum]
  apply congrArg ((cw F (w 0) * cw F (w 1)) * ·)
  unfold tenB; ring

private lemma gval_wg4_4_30_eq (hF : Chaos4 F) :
    gval (gaussE d) F wg4_4_30 = 576 * (gaussE d (F ^ 2)) ^ 2 := by
  have hE := gaussE_isGaussianExpectation d
  rw [gval_full4 hE hF wg4_4_30 (by decide)]
  have hn := normSqList_four_eq hE hF
  have hsplit : wg4_4_30 = [(0, 1), (0, 1), (0, 1), (0, 1)]
      ++ [(2, 3), (2, 3), (2, 3), (2, 3)] := rfl
  rw [hsplit, gsum_append, gsum_four]
  have hleaf : ∀ a₁ a₂ a₃ a₄ : Fin d,
      gsum (phiC F) [(2, 3), (2, 3), (2, 3), (2, 3)]
        (addE (0 : Fin 4) 1 a₄ (addE 0 1 a₃ (addE 0 1 a₂ (addE 0 1 a₁ fun _ ↦ []))))
      = (cw F [a₄, a₃, a₂, a₁]) ^ 2 * normSqList F 4 [] := fun a₁ a₂ a₃ a₄ ↦ by
    rw [gsum_pair23_4 F _ rfl rfl]
    have h0 : addE (0 : Fin 4) 1 a₄ (addE 0 1 a₃ (addE 0 1 a₂ (addE 0 1 a₁ fun _ ↦ []))) 0
        = [a₄, a₃, a₂, a₁] := rfl
    have h1 : addE (0 : Fin 4) 1 a₄ (addE 0 1 a₃ (addE 0 1 a₂ (addE 0 1 a₁ fun _ ↦ []))) 1
        = [a₄, a₃, a₂, a₁] := rfl
    rw [h0, h1, sq]
  simp_rw [hleaf, ← Finset.sum_mul]
  have hn' := hn
  simp only [normSqList_succ, normSqList_zero] at hn'
  rw [hn', hn]; ring

private lemma gval_wg4_4_31_eq (hF : Chaos4 F) :
    gval (gaussE d) F wg4_4_31 = 576 * invH3 F := by
  have hE := gaussE_isGaussianExpectation d
  rw [gval_full4 hE hF wg4_4_31 (by decide)]
  have hsplit : wg4_4_31 = ([(0, 1), (0, 1), (0, 1)] ++ [(0, 2), (1, 3)])
      ++ [(2, 3), (2, 3), (2, 3)] := rfl
  rw [hsplit, gsum_append, gsum_append]
  have hmid : ∀ w : Fin 4 → List (Fin d), w 2 = [] → w 3 = [] →
      gsum (fun w' ↦ gsum (phiC F) [(2, 3), (2, 3), (2, 3)] w') [(0, 2), (1, 3)] w
        = ∑ i : Fin d, ∑ j : Fin d,
            (cw F (i :: w 0) * cw F (j :: w 1)) * (24 * matM F i j) := by
    intro w hw2 hw3
    rw [gsum_two]
    refine Finset.sum_congr rfl fun i _ ↦ Finset.sum_congr rfl fun j _ ↦ ?_
    have u0 : addE (1 : Fin 4) 3 j (addE 0 2 i w) 0 = i :: w 0 := rfl
    have u1 : addE (1 : Fin 4) 3 j (addE 0 2 i w) 1 = j :: w 1 := rfl
    have u2 : addE (1 : Fin 4) 3 j (addE 0 2 i w) 2 = [i] := by simp [addE, hw2]
    have u3 : addE (1 : Fin 4) 3 j (addE 0 2 i w) 3 = [j] := by simp [addE, hw3]
    rw [gsum_pair23_3 F _ i j u2 u3, u0, u1]
  rw [gsum_three]
  have hleaf : ∀ a₁ a₂ a₃ : Fin d,
      gsum (fun w' ↦ gsum (phiC F) [(2, 3), (2, 3), (2, 3)] w') [(0, 2), (1, 3)]
        (addE (0 : Fin 4) 1 a₃ (addE 0 1 a₂ (addE 0 1 a₁ fun _ ↦ [])))
      = ∑ i : Fin d, ∑ j : Fin d,
          (cw F [i, a₃, a₂, a₁] * cw F [j, a₃, a₂, a₁]) * (24 * matM F i j) := by
    intro a₁ a₂ a₃
    rw [hmid _ rfl rfl]
    rfl
  simp_rw [hleaf]
  trans ∑ i : Fin d, ∑ j : Fin d,
      (∑ a₁ : Fin d, ∑ a₂ : Fin d, ∑ a₃ : Fin d, cw F [i, a₃, a₂, a₁] * cw F [j, a₃, a₂, a₁])
        * (24 * matM F i j)
  · trans ∑ a₁ : Fin d, ∑ a₂ : Fin d, ∑ i : Fin d, ∑ j : Fin d, ∑ a₃ : Fin d,
        (cw F [i, a₃, a₂, a₁] * cw F [j, a₃, a₂, a₁]) * (24 * matM F i j)
    · refine Finset.sum_congr rfl fun a₁ _ ↦ Finset.sum_congr rfl fun a₂ _ ↦ ?_
      rw [Finset.sum_comm]; exact Finset.sum_congr rfl fun i _ ↦ Finset.sum_comm
    · trans ∑ a₁ : Fin d, ∑ i : Fin d, ∑ j : Fin d, ∑ a₂ : Fin d, ∑ a₃ : Fin d,
          (cw F [i, a₃, a₂, a₁] * cw F [j, a₃, a₂, a₁]) * (24 * matM F i j)
      · refine Finset.sum_congr rfl fun a₁ _ ↦ ?_
        rw [Finset.sum_comm]; exact Finset.sum_congr rfl fun i _ ↦ Finset.sum_comm
      · rw [Finset.sum_comm]
        refine Finset.sum_congr rfl fun i _ ↦ ?_
        rw [Finset.sum_comm]
        refine Finset.sum_congr rfl fun j _ ↦ ?_
        simp_rw [← Finset.sum_mul]
  · have h24 : ∀ i j : Fin d,
        (∑ a₁ : Fin d, ∑ a₂ : Fin d, ∑ a₃ : Fin d, cw F [i, a₃, a₂, a₁] * cw F [j, a₃, a₂, a₁])
          = 24 * matM F i j := fun _ _ ↦ by unfold matM; ring
    simp_rw [h24]
    unfold invH3; rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun i _ ↦ by
      rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun j _ ↦ by ring

private lemma gval_wg4_4_32_eq (hF : Chaos4 F) :
    gval (gaussE d) F wg4_4_32 = 576 * invH2 F := by
  have hE := gaussE_isGaussianExpectation d
  rw [gval_full4 hE hF wg4_4_32 (by decide)]
  have hsplit : wg4_4_32 = ([(0, 1), (0, 1)] ++ [(0, 2), (0, 2), (1, 3), (1, 3)])
      ++ [(2, 3), (2, 3)] := rfl
  rw [hsplit, gsum_append, gsum_append]
  have hmid : ∀ w : Fin 4 → List (Fin d), w 2 = [] → w 3 = [] →
      gsum (fun w' ↦ gsum (phiC F) [(2, 3), (2, 3)] w') [(0, 2), (0, 2), (1, 3), (1, 3)] w
        = ∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, ∑ e : Fin d,
            (cw F (b :: a :: w 0) * cw F (e :: c :: w 1)) * (24 * tenB F a b c e) := by
    intro w hw2 hw3
    rw [gsum_four]
    refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
      Finset.sum_congr rfl fun c _ ↦ Finset.sum_congr rfl fun e _ ↦ ?_
    set u := addE (1 : Fin 4) 3 e (addE 1 3 c (addE 0 2 b (addE 0 2 a w)))
    have u0 : u 0 = b :: a :: w 0 := rfl
    have u1 : u 1 = e :: c :: w 1 := rfl
    have u2 : u 2 = [b, a] := by simp [u, addE, hw2]
    have u3 : u 3 = [e, c] := by simp [u, addE, hw3]
    rw [gsum_pair23_2 F u a b c e u2 u3, u0, u1]
  rw [gsum_two]
  have hleaf : ∀ u₁ u₂ : Fin d,
      gsum (fun w' ↦ gsum (phiC F) [(2, 3), (2, 3)] w') [(0, 2), (0, 2), (1, 3), (1, 3)]
        (addE (0 : Fin 4) 1 u₂ (addE 0 1 u₁ fun _ ↦ []))
      = ∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, ∑ e : Fin d,
          (cw F [a, b, u₁, u₂] * cw F [c, e, u₁, u₂]) * (24 * tenB F a b c e) := by
    intro u₁ u₂
    rw [hmid _ rfl rfl]
    refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
      Finset.sum_congr rfl fun c _ ↦ Finset.sum_congr rfl fun e _ ↦ ?_
    have hp : ∀ x y : Fin d, ([y, x, u₂, u₁] : List (Fin d)).Perm [x, y, u₁, u₂] := fun x y ↦
      (List.Perm.swap x y [u₂, u₁]).trans ((List.Perm.swap u₁ u₂ []).cons y |>.cons x)
    change (cw F [b, a, u₂, u₁] * cw F [e, c, u₂, u₁]) * _ = _
    rw [cw_perm F (hp a b), cw_perm F (hp c e)]
  simp_rw [hleaf]
  have hstep : ∀ g : Fin d → Fin d → Fin d → Fin d → Fin d → ℝ,
      (∑ u, ∑ a, ∑ b, ∑ c, ∑ e, g u a b c e) = ∑ a, ∑ b, ∑ c, ∑ e, ∑ u, g u a b c e := fun g ↦ by
    rw [Finset.sum_comm]; refine Finset.sum_congr rfl fun a _ ↦ ?_
    rw [Finset.sum_comm]; refine Finset.sum_congr rfl fun b _ ↦ ?_
    rw [Finset.sum_comm]; exact Finset.sum_congr rfl fun c _ ↦ Finset.sum_comm
  rw [Finset.sum_congr rfl fun u₁ _ ↦ hstep _, hstep]
  simp_rw [← Finset.sum_mul]
  have h24 : ∀ a b c e : Fin d,
      (∑ u₁ : Fin d, ∑ u₂ : Fin d, cw F [a, b, u₁, u₂] * cw F [c, e, u₁, u₂])
        = 24 * tenB F a b c e := fun _ _ _ _ ↦ by unfold tenB; ring
  simp_rw [h24]
  unfold invH2
  simp_rw [Finset.mul_sum]
  exact Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
    Finset.sum_congr rfl fun c _ ↦ Finset.sum_congr rfl fun e _ ↦ by ring

private lemma gval_wg4_4_33_eq (hF : Chaos4 F) :
    gval (gaussE d) F wg4_4_33 = 576 * invH1 F := by
  have hE := gaussE_isGaussianExpectation d
  rw [gval_full4 hE hF wg4_4_33 (by decide)]
  have hsplit : wg4_4_33 = ([(0, 1), (0, 1)] ++ [(0, 2), (0, 3), (1, 2), (1, 3)])
      ++ [(2, 3), (2, 3)] := rfl
  rw [hsplit, gsum_append, gsum_append]
  have hmid : ∀ w : Fin 4 → List (Fin d), w 2 = [] → w 3 = [] →
      gsum (fun w' ↦ gsum (phiC F) [(2, 3), (2, 3)] w') [(0, 2), (0, 3), (1, 2), (1, 3)] w
        = ∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, ∑ e : Fin d,
            (cw F (b :: a :: w 0) * cw F (e :: c :: w 1)) * (24 * tenB F a c b e) := by
    intro w hw2 hw3
    rw [gsum_four]
    refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
      Finset.sum_congr rfl fun c _ ↦ Finset.sum_congr rfl fun e _ ↦ ?_
    set u := addE (1 : Fin 4) 3 e (addE 1 2 c (addE 0 3 b (addE 0 2 a w)))
    have u0 : u 0 = b :: a :: w 0 := rfl
    have u1 : u 1 = e :: c :: w 1 := rfl
    have u2 : u 2 = [c, a] := by simp [u, addE, hw2]
    have u3 : u 3 = [e, b] := by simp [u, addE, hw3]
    rw [gsum_pair23_2 F u a c b e u2 u3, u0, u1]
  rw [gsum_two]
  have hleaf : ∀ u₁ u₂ : Fin d,
      gsum (fun w' ↦ gsum (phiC F) [(2, 3), (2, 3)] w') [(0, 2), (0, 3), (1, 2), (1, 3)]
        (addE (0 : Fin 4) 1 u₂ (addE 0 1 u₁ fun _ ↦ []))
      = ∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, ∑ e : Fin d,
          (cw F [a, b, u₁, u₂] * cw F [c, e, u₁, u₂]) * (24 * tenB F a c b e) := by
    intro u₁ u₂
    rw [hmid _ rfl rfl]
    refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
      Finset.sum_congr rfl fun c _ ↦ Finset.sum_congr rfl fun e _ ↦ ?_
    have hp : ∀ x y : Fin d, ([y, x, u₂, u₁] : List (Fin d)).Perm [x, y, u₁, u₂] := fun x y ↦
      (List.Perm.swap x y [u₂, u₁]).trans ((List.Perm.swap u₁ u₂ []).cons y |>.cons x)
    change (cw F [b, a, u₂, u₁] * cw F [e, c, u₂, u₁]) * _ = _
    rw [cw_perm F (hp a b), cw_perm F (hp c e)]
  simp_rw [hleaf]
  have hstep : ∀ g : Fin d → Fin d → Fin d → Fin d → Fin d → ℝ,
      (∑ u, ∑ a, ∑ b, ∑ c, ∑ e, g u a b c e) = ∑ a, ∑ b, ∑ c, ∑ e, ∑ u, g u a b c e := fun g ↦ by
    rw [Finset.sum_comm]; refine Finset.sum_congr rfl fun a _ ↦ ?_
    rw [Finset.sum_comm]; refine Finset.sum_congr rfl fun b _ ↦ ?_
    rw [Finset.sum_comm]; exact Finset.sum_congr rfl fun c _ ↦ Finset.sum_comm
  rw [Finset.sum_congr rfl fun u₁ _ ↦ hstep _, hstep]
  simp_rw [← Finset.sum_mul]
  have h24 : ∀ a b c e : Fin d,
      (∑ u₁ : Fin d, ∑ u₂ : Fin d, cw F [a, b, u₁, u₂] * cw F [c, e, u₁, u₂])
        = 24 * tenB F a b c e := fun _ _ _ _ ↦ by unfold tenB; ring
  simp_rw [h24]
  unfold invH1
  simp_rw [Finset.mul_sum]
  exact Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
    Finset.sum_congr rfl fun c _ ↦ Finset.sum_congr rfl fun e _ ↦ by ring

lemma Chaos4.fourth_cumulant_eq_invH (hF : Chaos4 F) :
    gaussE d (F ^ 4) - 3 * (gaussE d (F ^ 2)) ^ 2
      = 96 * invH3 F + 108 * invH2 F + 432 * invH1 F := by
  have hE := gaussE_isGaussianExpectation d
  have hm := wg4_4_moment hE hF
  rw [gval_wg4_4_30_eq hF, gval_wg4_4_31_eq hF, gval_wg4_4_32_eq hF, gval_wg4_4_33_eq hF] at hm
  linarith

lemma Chaos4.a3Param_eq_invH3_invH1 (hF : Chaos4 F) :
    a3Param F = 32 * invH3 F + 288 * invH1 F := by
  have hd := hF.fourth_cumulant_decomp (gaussE_isGaussianExpectation d)
  have hi := hF.fourth_cumulant_eq_invH
  have ha1 := hF.a1Param_eq_invH3
  have ha2 := hF.a2Param_eq_invH2_invH1
  unfold a1Param at ha1
  unfold a2Param at ha2
  unfold a3Param
  linarith

/-- **Polytope facet `3 a₃ ≤ 3 a₁ + 4 a₂`** (`= 288 (H₂ - H₁)`). -/
theorem Chaos4.three_a3_le (hF : Chaos4 F) :
    3 * a3Param F ≤ 3 * a1Param F + 4 * a2Param F := by
  rw [hF.a1Param_eq_invH3, hF.a2Param_eq_invH2_invH1, hF.a3Param_eq_invH3_invH1]
  linarith [invH2_sub_invH1_nonneg (F := F)]

lemma Chaos4.a1_add_two_a2_sub_a3_eq_invH2 (hF : Chaos4 F) :
    a1Param F + 2 * a2Param F - a3Param F = 144 * invH2 F := by
  rw [hF.a1Param_eq_invH3, hF.a2Param_eq_invH2_invH1, hF.a3Param_eq_invH3_invH1]
  ring

theorem Chaos4.a1_add_two_a2_sub_a3_nonneg (hF : Chaos4 F) :
    0 ≤ a1Param F + 2 * a2Param F - a3Param F := by
  rw [hF.a1_add_two_a2_sub_a3_eq_invH2]
  exact mul_nonneg (by norm_num) invH2_nonneg

lemma Chaos4.n3Param_eq_invH3 (hF : Chaos4 F) : n3Param F = 576 * invH3 F := by
  unfold n3Param; rw [hF.a1Param_eq_invH3]; ring

lemma Chaos4.n2Param_eq_invH2 (hF : Chaos4 F) : n2Param F = 576 * invH2 F := by
  unfold n2Param
  have h := hF.a1_add_two_a2_sub_a3_eq_invH2
  linarith

lemma Chaos4.n3Param_nonneg (hF : Chaos4 F) : 0 ≤ n3Param F := by
  rw [hF.n3Param_eq_invH3]; exact mul_nonneg (by norm_num) invH3_nonneg

lemma Chaos4.n2Param_nonneg (hF : Chaos4 F) : 0 ≤ n2Param F := by
  rw [hF.n2Param_eq_invH2]; exact mul_nonneg (by norm_num) invH2_nonneg

lemma Chaos4.invH2_le (hF : Chaos4 F) : invH2 F ≤ (gaussE d (F ^ 2)) ^ 2 := by
  have hE := gaussE_isGaussianExpectation d
  set Q2 : Fin d × Fin d → Fin d × Fin d → ℝ := fun q r ↦ cw F [q.1, q.2, r.1, r.2]
  have hrew : invH2 F = (1 / 576 : ℝ) * ∑ q₁ : Fin d × Fin d, ∑ q₂ : Fin d × Fin d,
      (∑ r : Fin d × Fin d, Q2 q₁ r * Q2 q₂ r) ^ 2 := by
    unfold invH2 tenB
    simp_rw [Fintype.sum_prod_type]
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun a _ ↦ ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun b _ ↦ ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun c _ ↦ ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun e _ ↦ ?_
    dsimp only [Q2]
    ring
  rw [hrew]
  have hcs_qq : ∀ q₁ q₂ : Fin d × Fin d,
      (∑ r : Fin d × Fin d, Q2 q₁ r * Q2 q₂ r) ^ 2
        ≤ (∑ r : Fin d × Fin d, (Q2 q₁ r) ^ 2) * ∑ r : Fin d × Fin d, (Q2 q₂ r) ^ 2 :=
    fun _ _ ↦ Finset.sum_mul_sq_le_sq_mul_sq Finset.univ _ _
  have h1 : (∑ q₁ : Fin d × Fin d, ∑ q₂ : Fin d × Fin d,
        (∑ r : Fin d × Fin d, Q2 q₁ r * Q2 q₂ r) ^ 2)
      ≤ (∑ q : Fin d × Fin d, ∑ r : Fin d × Fin d, (Q2 q r) ^ 2) ^ 2 := by
    refine (Finset.sum_le_sum fun q₁ _ ↦ Finset.sum_le_sum fun q₂ _ ↦ hcs_qq q₁ q₂).trans_eq ?_
    rw [sq, Finset.sum_mul]
    exact Finset.sum_congr rfl fun q₁ _ ↦ (Finset.mul_sum _ _ _).symm
  have htot : ∑ q : Fin d × Fin d, ∑ r : Fin d × Fin d, (Q2 q r) ^ 2 = 24 * gaussE d (F ^ 2) := by
    have hs4 := hF.sum_cw4_sq hE
    dsimp only [Q2]
    rw [Fintype.sum_prod_type] at hs4
    simp_rw [Fintype.sum_prod_type] at hs4 ⊢
    exact hs4
  rw [htot] at h1
  linarith

/-- **Polytope facet `a₁ + 2 a₂ - a₃ ≤ 144 (E[F²])²`**. -/
theorem Chaos4.a1_add_two_a2_sub_a3_le (hF : Chaos4 F) :
    a1Param F + 2 * a2Param F - a3Param F ≤ 144 * (gaussE d (F ^ 2)) ^ 2 := by
  rw [hF.a1_add_two_a2_sub_a3_eq_invH2]
  linarith [hF.invH2_le]

/-- **Sharp third-moment bound `(E[F³])² ≤ a₂(F) · E[F²]`**. -/
theorem Chaos4.third_moment_sq_le_a2 (hF : Chaos4 F) :
    (gaussE d (F ^ 3)) ^ 2 ≤ a2Param F * gaussE d (F ^ 2) := by
  have hE := gaussE_isGaussianExpectation d
  rw [hF.third_moment_eq_six_J4c hE, mul_pow]
  have hcs := gaussE_mul_sq_le F (J4c (gaussE d) F)
  unfold a2Param
  linarith

end polytope_facets

/-! ### Section 2: Sharp `J₂` third- and fourth-moment envelope (`trM3Param`) -/

/-- Normalized trace invariant `tr(M³) = (1 / 8) E[J₂³]`. -/
def trM3Param {d : ℕ} (F : MvPolynomial (Fin d) ℝ) : ℝ :=
  (1 / 8 : ℝ) * gaussE d ((J2 (gaussE d) F) ^ 3)

section j2_envelope

variable {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
include hF

theorem Chaos4.trM3Param_nonneg : 0 ≤ trM3Param F := by
  unfold trM3Param
  exact mul_nonneg (by norm_num) (hF.J2_third_moment_nonneg (gaussE_isGaussianExpectation d))

theorem Chaos4.trM3Param_eq_sum_matM :
    trM3Param F = ∑ i : Fin d, ∑ j : Fin d, ∑ k : Fin d, matM F i j * matM F i k * matM F j k := by
  have hE := gaussE_isGaussianExpectation d
  unfold trM3Param
  rw [(hF.J2_chaos2 hE).third_moment_eq hE]
  simp_rw [hF.cw_J2_eq_two_matM]
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun j _ ↦ ?_
  rw [Finset.mul_sum]
  exact Finset.sum_congr rfl fun k _ ↦ by ring

theorem Chaos4.trM3Param_le_m_three_halves :
    trM3Param F ≤ (a1Param F / 32) * √(a1Param F / 32) := by
  have hE := gaussE_isGaussianExpectation d
  have hJ2 := hF.J2_chaos2 hE
  have h3 := hJ2.third_moment_sq_le hE
  have hm_nn : 0 ≤ a1Param F / 32 := by
    unfold a1Param; exact div_nonneg (mul_nonneg (by norm_num) (gaussE_sq_nonneg _)) (by norm_num)
  have hrhs_nn : 0 ≤ (a1Param F / 32) * √(a1Param F / 32) := by positivity
  have hsq : (trM3Param F) ^ 2 ≤ ((a1Param F / 32) * √(a1Param F / 32)) ^ 2 := by
    rw [mul_pow, Real.sq_sqrt hm_nn]
    unfold trM3Param a1Param
    linarith
  rw [← Real.sqrt_sq hF.trM3Param_nonneg, ← Real.sqrt_sq hrhs_nn]
  exact Real.sqrt_le_sqrt hsq

/-- **Sharp lower bound `(a₁ / 32)² ≤ tr(M³)`** under `gaussE d (F ^ 2) = 1` (pure `Finset`
Cauchy–Schwarz on `⟨T, M T⟩`, zero spectral theory). -/
theorem Chaos4.m_sq_le_trM3Param (hunit : gaussE d (F ^ 2) = 1) :
    (a1Param F / 32) ^ 2 ≤ trM3Param F := by
  have hE := gaussE_isGaussianExpectation d
  set T : Fin d → Fin d × Fin d × Fin d → ℝ := fun i q ↦ cw F [i, q.2.2, q.2.1, q.1]
  set U : Fin d → Fin d × Fin d × Fin d → ℝ := fun i q ↦ ∑ j : Fin d, matM F i j * T j q
  have h24M : ∀ i j : Fin d, 24 * matM F i j = ∑ q : Fin d × Fin d × Fin d, T i q * T j q := by
    intro i j
    unfold matM T
    rw [Fintype.sum_prod_type]
    simp_rw [Fintype.sum_prod_type]
    ring
  have hT_sq : ∑ p : Fin d × (Fin d × Fin d × Fin d), (T p.1 p.2) ^ 2 = 24 := by
    rw [Fintype.sum_prod_type]
    have hn := normSqList_four_eq hE hF
    rw [hunit] at hn
    simp only [normSqList_succ, normSqList_zero] at hn
    simp_rw [Fintype.sum_prod_type]
    have hrew : (∑ i : Fin d, ∑ c : Fin d, ∑ b : Fin d, ∑ a : Fin d, (cw F [i, a, b, c]) ^ 2)
        = ∑ i : Fin d, ∑ c : Fin d, ∑ b : Fin d, ∑ a : Fin d, (cw F [a, b, c, i]) ^ 2 :=
      Finset.sum_congr rfl fun i _ ↦ Finset.sum_congr rfl fun c _ ↦
        Finset.sum_congr rfl fun b _ ↦ Finset.sum_congr rfl fun a _ ↦ by
          have hp : ([i, a, b, c] : List (Fin d)).Perm [a, b, c, i] :=
            (List.perm_append_singleton i [a, b, c]).symm
          rw [cw_perm F hp]
    dsimp only [T]
    linarith
  have hU_sq : ∑ p : Fin d × (Fin d × Fin d × Fin d), (U p.1 p.2) ^ 2 = 24 * trM3Param F := by
    rw [Fintype.sum_prod_type, hF.trM3Param_eq_sum_matM]
    have hin : ∀ i : Fin d, ∑ q, (U i q) ^ 2
        = 24 * ∑ j : Fin d, ∑ k : Fin d, matM F i j * matM F i k * matM F j k := fun i ↦ by
      have h1 : ∀ q, (U i q) ^ 2
          = ∑ j : Fin d, ∑ k : Fin d, matM F i j * matM F i k * (T j q * T k q) := fun q ↦ by
        dsimp only [U]
        rw [sq, Finset.sum_mul]
        refine Finset.sum_congr rfl fun j _ ↦ ?_
        rw [Finset.mul_sum]
        exact Finset.sum_congr rfl fun k _ ↦ by ring
      simp_rw [h1]
      rw [Finset.sum_comm]
      simp_rw [Finset.sum_comm (s := Finset.univ) (t := Finset.univ)
        (f := fun q k ↦ matM F i _ * matM F i k * (T _ q * T k q)), ← Finset.mul_sum, ← h24M]
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun j _ ↦ by
        rw [Finset.mul_sum]
        exact Finset.sum_congr rfl fun k _ ↦ by ring
    simp_rw [hin, ← Finset.mul_sum]
  have hTU : ∑ p : Fin d × (Fin d × Fin d × Fin d), T p.1 p.2 * U p.1 p.2
      = 24 * (a1Param F / 32) := by
    rw [Fintype.sum_prod_type, hF.a1Param_eq_invH3]
    have hin : ∀ i : Fin d, ∑ q, T i q * U i q = 24 * ∑ j : Fin d, (matM F i j) ^ 2 := fun i ↦ by
      dsimp only [U]
      simp_rw [Finset.mul_sum]
      rw [Finset.sum_comm]
      simp_rw [show ∀ (j : Fin d) q, T i q * (matM F i j * T j q)
        = matM F i j * (T i q * T j q) from fun _ _ ↦ by ring, ← Finset.mul_sum, ← h24M]
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun j _ ↦ by ring
    simp_rw [hin, ← Finset.mul_sum]
    unfold invH3; ring
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ
    (fun p : Fin d × (Fin d × Fin d × Fin d) ↦ T p.1 p.2)
    (fun p : Fin d × (Fin d × Fin d × Fin d) ↦ U p.1 p.2)
  rw [hTU, hT_sq, hU_sq] at hcs
  linarith

/-- **Sharp `J₂` fourth-moment inequality**:
`E[J₂⁴] ≤ 12 m² + 48 √m · tr(M³)` (`m = a₁ / 32`). -/
theorem Chaos4.J2_pow4_le_trM3 :
    gaussE d ((J2 (gaussE d) F) ^ 4)
      ≤ 12 * (a1Param F / 32) ^ 2 + 48 * √(a1Param F / 32) * trM3Param F := by
  have hE := gaussE_isGaussianExpectation d
  have hJ2 := hF.J2_chaos2 hE
  set m : ℝ := a1Param F / 32
  have hm_eq : m = invH3 F := by dsimp only [m]; rw [hF.a1Param_eq_invH3]; ring
  have hm_nn : 0 ≤ m := hm_eq ▸ invH3_nonneg
  set M3 : Fin d → Fin d → ℝ := fun i j ↦ ∑ k : Fin d, ∑ l : Fin d,
    matM F i k * matM F k l * matM F l j
  have hwg4 := wg2_4_moment hE hJ2
  rw [gval_full2 hE hJ2 wg2_4_7 (by decide), gval_full2 hE hJ2 wg2_4_8 (by decide)] at hwg4
  have h7 : gsum (phiC (J2 (gaussE d) F)) wg2_4_7 (fun _ ↦ []) = 16 * m ^ 2 := by
    unfold wg2_4_7
    simp only [gsum_cons, gsum_nil, phiC, Fin.prod_univ_four]
    have hin : ∀ i₁ i₂ j₁ j₂ : Fin d,
        (let u := addE (2 : Fin 4) 3 j₂ (addE 2 3 j₁ (addE 0 1 i₂ (addE 0 1 i₁ fun _ ↦ [])))
         cw (J2 (gaussE d) F) (u 0) * cw (J2 (gaussE d) F) (u 1)
           * cw (J2 (gaussE d) F) (u 2) * cw (J2 (gaussE d) F) (u 3))
        = (2 * matM F i₂ i₁) ^ 2 * (2 * matM F j₂ j₁) ^ 2 := fun i₁ i₂ j₁ j₂ ↦ by
      have u0 : addE (2 : Fin 4) 3 j₂ (addE 2 3 j₁ (addE 0 1 i₂ (addE 0 1 i₁ fun _ ↦ []))) 0
          = [i₂, i₁] := rfl
      have u1 : addE (2 : Fin 4) 3 j₂ (addE 2 3 j₁ (addE 0 1 i₂ (addE 0 1 i₁ fun _ ↦ []))) 1
          = [i₂, i₁] := rfl
      have u2 : addE (2 : Fin 4) 3 j₂ (addE 2 3 j₁ (addE 0 1 i₂ (addE 0 1 i₁ fun _ ↦ []))) 2
          = [j₂, j₁] := rfl
      have u3 : addE (2 : Fin 4) 3 j₂ (addE 2 3 j₁ (addE 0 1 i₂ (addE 0 1 i₁ fun _ ↦ []))) 3
          = [j₂, j₁] := rfl
      dsimp only; rw [u0, u1, u2, u3]; simp_rw [hF.cw_J2_eq_two_matM]; ring
    simp_rw [hin, ← Finset.mul_sum, ← Finset.sum_mul]
    have hsumM : (∑ i₁ : Fin d, ∑ i₂ : Fin d, (2 * matM F i₂ i₁) ^ 2) = 4 * m := by
      rw [hm_eq, Finset.sum_comm]
      unfold invH3
      simp_rw [mul_pow, ← Finset.mul_sum]; ring
    rw [hsumM]; ring
  have h8 : gsum (phiC (J2 (gaussE d) F)) wg2_4_8 (fun _ ↦ [])
      = 16 * ∑ i : Fin d, ∑ j : Fin d, matM F i j * M3 i j := by
    unfold wg2_4_8
    simp only [gsum_cons, gsum_nil, phiC, Fin.prod_univ_four]
    have hin : ∀ i₁ i₂ j₁ j₂ : Fin d,
        (let u := addE (2 : Fin 4) 3 j₂ (addE 1 3 j₁ (addE 0 2 i₂ (addE 0 1 i₁ fun _ ↦ [])))
         cw (J2 (gaussE d) F) (u 0) * cw (J2 (gaussE d) F) (u 1)
           * cw (J2 (gaussE d) F) (u 2) * cw (J2 (gaussE d) F) (u 3))
        = (2 * matM F i₂ i₁) * (2 * matM F j₁ i₁) * (2 * matM F j₂ i₂) * (2 * matM F j₂ j₁) := by
      intro i₁ i₂ j₁ j₂
      have u0 : addE (2 : Fin 4) 3 j₂ (addE 1 3 j₁ (addE 0 2 i₂ (addE 0 1 i₁ fun _ ↦ []))) 0
          = [i₂, i₁] := rfl
      have u1 : addE (2 : Fin 4) 3 j₂ (addE 1 3 j₁ (addE 0 2 i₂ (addE 0 1 i₁ fun _ ↦ []))) 1
          = [j₁, i₁] := rfl
      have u2 : addE (2 : Fin 4) 3 j₂ (addE 1 3 j₁ (addE 0 2 i₂ (addE 0 1 i₁ fun _ ↦ []))) 2
          = [j₂, i₂] := rfl
      have u3 : addE (2 : Fin 4) 3 j₂ (addE 1 3 j₁ (addE 0 2 i₂ (addE 0 1 i₁ fun _ ↦ []))) 3
          = [j₂, j₁] := rfl
      dsimp only; rw [u0, u1, u2, u3]; simp_rw [hF.cw_J2_eq_two_matM]
    simp_rw [hin]
    have hsym : ∀ a b : Fin d, matM F b a = matM F a b := fun a b ↦ matM_symm b a
    dsimp only [M3]
    simp_rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun i₁ _ ↦ Finset.sum_congr rfl fun i₂ _ ↦
      Finset.sum_congr rfl fun j₁ _ ↦ Finset.sum_congr rfl fun j₂ _ ↦ by
        rw [hsym i₁ i₂, hsym i₁ j₁, hsym j₁ j₂]; ring
  -- Bound `∑_{i,j} matM i j * M3 i j ≤ √m * trM3Param F`:
  set T : Fin d → Fin d × Fin d × Fin d → ℝ := fun i q ↦ cw F [i, q.2.2, q.2.1, q.1]
  set U : Fin d → Fin d × Fin d × Fin d → ℝ := fun i q ↦ ∑ k : Fin d, matM F i k * T k q
  have h24M : ∀ k l : Fin d, 24 * matM F k l = ∑ q : Fin d × Fin d × Fin d, T k q * T l q := by
    intro k l; unfold matM T; rw [Fintype.sum_prod_type]; simp_rw [Fintype.sum_prod_type]; ring
  have h24M3 : ∀ i j : Fin d, 24 * M3 i j = ∑ q, U i q * U j q := fun i j ↦ by
    have hq : ∀ q, U i q * U j q = ∑ k : Fin d, ∑ l : Fin d,
        matM F i k * matM F j l * (T k q * T l q) := fun q ↦ by
      dsimp only [U]; rw [Finset.sum_mul]
      refine Finset.sum_congr rfl fun k _ ↦ ?_
      rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun l _ ↦ by ring
    simp_rw [hq]; rw [Finset.sum_comm]
    simp_rw [Finset.sum_comm (s := Finset.univ) (t := Finset.univ)
      (f := fun q l ↦ matM F i _ * matM F j l * (T _ q * T l q)), ← Finset.mul_sum, ← h24M]
    dsimp only [M3]
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun k _ ↦ by
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun l _ ↦ by rw [matM_symm j l]; ring
  have htrU : ∑ i : Fin d, ∑ q, (U i q) ^ 2 = 24 * trM3Param F := by
    have hd_ii : ∀ i : Fin d, ∑ q, (U i q) ^ 2 = 24 * M3 i i := fun i ↦ by
      simpa [sq] using (h24M3 i i).symm
    simp_rw [hd_ii, ← Finset.mul_sum]
    apply congrArg (24 * ·)
    rw [hF.trM3Param_eq_sum_matM]
    exact Finset.sum_congr rfl fun i _ ↦ Finset.sum_congr rfl fun k _ ↦
      Finset.sum_congr rfl fun l _ ↦ by rw [matM_symm l i]; ring
  have hM3_sq : ∑ p : Fin d × Fin d, (M3 p.1 p.2) ^ 2 ≤ (trM3Param F) ^ 2 := by
    rw [Fintype.sum_prod_type]
    have hij : ∀ i j : Fin d, (24 * M3 i j) ^ 2 ≤ (∑ q, (U i q) ^ 2) * ∑ q, (U j q) ^ 2 :=
      fun i j ↦ by rw [h24M3 i j]; exact Finset.sum_mul_sq_le_sq_mul_sq Finset.univ _ _
    have hsum : ∑ i : Fin d, ∑ j : Fin d, (24 * M3 i j) ^ 2 ≤ (24 * trM3Param F) ^ 2 :=
      (Finset.sum_le_sum fun i _ ↦ Finset.sum_le_sum fun j _ ↦ hij i j).trans_eq (by
        simp_rw [← Finset.mul_sum]; rw [← Finset.sum_mul, htrU]; ring)
    have hlhs : ∑ i : Fin d, ∑ j : Fin d, (24 * M3 i j) ^ 2
        = 576 * ∑ i : Fin d, ∑ j : Fin d, (M3 i j) ^ 2 := by
      simp_rw [mul_pow, ← Finset.mul_sum]; ring
    linarith
  have htr4_sq : (∑ i : Fin d, ∑ j : Fin d, matM F i j * M3 i j) ^ 2
      ≤ (√m * trM3Param F) ^ 2 := by
    rw [mul_pow, Real.sq_sqrt hm_nn, ← Fintype.sum_prod_type (fun p : Fin d × Fin d ↦
      matM F p.1 p.2 * M3 p.1 p.2)]
    have hcs := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ
      (fun p : Fin d × Fin d ↦ matM F p.1 p.2) (fun p : Fin d × Fin d ↦ M3 p.1 p.2)
    have hM_sq : ∑ p : Fin d × Fin d, (matM F p.1 p.2) ^ 2 = m := by
      rw [Fintype.sum_prod_type, hm_eq]; rfl
    rw [hM_sq] at hcs
    exact hcs.trans (mul_le_mul_of_nonneg_left hM3_sq hm_nn)
  have hrhs_nn : 0 ≤ √m * trM3Param F := mul_nonneg (Real.sqrt_nonneg m) hF.trM3Param_nonneg
  have htr4_le : ∑ i : Fin d, ∑ j : Fin d, matM F i j * M3 i j ≤ √m * trM3Param F := by
    refine (le_abs_self _).trans ?_
    rw [← Real.sqrt_sq_eq_abs, ← Real.sqrt_sq hrhs_nn]
    exact Real.sqrt_le_sqrt htr4_sq
  rw [h7, h8] at hwg4
  linarith

end j2_envelope

/-! ### Section 3: Universal `eq_wickSum_cw`, `prodProj4`, and `J₆⁴` -/

export Chaos.Core (
  raise raise_zero raise_add raise_C_mul raise_sum raise_mul_eq pderiv_raise ouL_raise wickSum
  sumWords normSqSum normSqSum_eq_sumWords sumWords_mono sumWords_mul_split sumWords_append
  wickSum_congr wickSum_eq_of_eq normSqSum_nonneg wickSum_finset_sum wickSum_smul ouL_wickSum
  insertAt pderiv_wickSum sum_normSqSum_insertAt IsPermInv IsPermInv.cons insertAt_eq_of_permInv
  pderiv_wickSum_permInv gE_wickSum_sq_le gE_wickSum_symm_sq innerR innerR_congr innerR_sq_le
  conPQ normSqSum_conPQ_le prodCoeff wickProdTerm wickSum_mul_symm
)

section raising

variable {ι : Type*} [Fintype ι]

omit [Fintype ι] in
private lemma dw_append' {P : MvPolynomial ι ℝ} (u : List ι) : ∀ w : List ι,
    dw (dw P u) w = dw P (w ++ u)
  | [] => rfl
  | j :: w => by simp only [dw_cons, List.cons_append, dw_append' u w]

/-- **Universal Hermite expansion**: any `ouL`-eigenfunction `P` of degree `k` whose `k`-th
derivatives are constants equals `wickSum k (fun l ↦ (1 / k!) * cw P l)`. -/
theorem eq_wickSum_cw [DecidableEq ι] : ∀ (k : ℕ) {P : MvPolynomial ι ℝ},
    (∀ w : List ι, ouL (dw P w) = -(C ((k : ℝ) - (w.length : ℝ)) * dw P w)) →
    (∀ w : List ι, w.length = k → dw P w = C (cw P w)) →
    P = wickSum k (fun l ↦ (1 / (Nat.factorial k : ℝ)) * cw P l)
  | 0, P, _, htop => by
    simpa [wickSum, Nat.factorial_zero] using htop [] rfl
  | k + 1, P, heig, htop => by
    set S : List ι → ℝ := fun l ↦ (1 / (Nat.factorial (k + 1) : ℝ)) * cw P l
    have hS : IsPermInv S := fun h ↦ congrArg ((1 / (Nat.factorial (k + 1) : ℝ)) * ·) (cw_perm P h)
    set D : MvPolynomial ι ℝ := P - wickSum (k + 1) S
    have hpd0 : ∀ c : ι, pderiv c D = 0 := fun c ↦ by
      have heig_c : ∀ w : List ι,
          ouL (dw (pderiv c P) w) = -(C ((k : ℝ) - (w.length : ℝ)) * dw (pderiv c P) w) := by
        intro w
        have hdw_eq : dw (pderiv c P) w = dw P (w ++ [c]) := by
          simpa using dw_append' [c] w
        rw [hdw_eq, heig (w ++ [c]), List.length_append, List.length_singleton, Nat.cast_add,
          Nat.cast_one, Nat.cast_add, Nat.cast_one]
        ring_nf
      have htop_c : ∀ w : List ι, w.length = k → dw (pderiv c P) w = C (cw (pderiv c P) w) := by
        intro w hw
        have hdw_eq : dw (pderiv c P) w = dw P (w ++ [c]) := by
          simpa using dw_append' [c] w
        have hlen : (w ++ [c]).length = k + 1 := by simp [hw]
        change dw (pderiv c P) w = C (constantCoeff (dw (pderiv c P) w))
        rw [hdw_eq, htop (w ++ [c]) hlen, constantCoeff_C]
      have ih := eq_wickSum_cw k heig_c htop_c
      dsimp only [D]
      rw [map_sub, ih, pderiv_wickSum_permInv hS c, ← wickSum_smul, sub_eq_zero]
      refine wickSum_congr k fun l _ ↦ ?_
      dsimp only [S]
      have hcw_eq : cw (pderiv c P) l = cw P (c :: l) := by
        unfold cw
        have hdw_eq : dw (pderiv c P) l = dw P (l ++ [c]) := by simpa using dw_append' [c] l
        rw [hdw_eq, dw_perm P (List.perm_append_singleton c l)]
      rw [hcw_eq, Nat.factorial_succ, Nat.cast_mul]
      have hk1 : ((k + 1 : ℕ) : ℝ) ≠ 0 := by positivity
      have hfk : (Nat.factorial k : ℝ) ≠ 0 := by exact_mod_cast Nat.factorial_ne_zero k
      field_simp [hk1, hfk]
    have hou0 : ouL D = 0 := by simp [ouL_apply, hpd0]
    have hou_eig : ouL D = -(C ((k + 1 : ℕ) : ℝ) * D) := by
      dsimp only [D]
      have hP0 := heig []
      simp only [List.length_nil, Nat.cast_zero, sub_zero, dw_nil] at hP0
      rw [map_sub, hP0, ouL_wickSum (k + 1) S]
      ring
    rw [hou0] at hou_eig
    have hzero : C ((k + 1 : ℕ) : ℝ) * D = 0 := neg_eq_zero.1 hou_eig.symm
    have hcancel : D = C (1 / ((k + 1 : ℕ) : ℝ)) * (C ((k + 1 : ℕ) : ℝ) * D) := by
      rw [← mul_assoc, ← C_mul, one_div_mul_cancel (by positivity), map_one, one_mul]
    rw [hzero, mul_zero] at hcancel
    exact sub_eq_zero.1 hcancel

end raising

section wick_products

/-! ### Chaos components `u2cP`, `u4cP`, `u6cP`, `uTot4P`, `prodProj4`, and `J₆⁴` -/

/-- Second-chaos part `12 J₂` of `4 (τ₁ - E[F²])`. -/
def u2cP {d : ℕ} (F : MvPolynomial (Fin d) ℝ) : MvPolynomial (Fin d) ℝ :=
  C 12 * J2 (gaussE d) F

/-- Fourth-chaos part `12 J₄_c` of `4 (τ₁ - E[F²])`. -/
def u4cP {d : ℕ} (F : MvPolynomial (Fin d) ℝ) : MvPolynomial (Fin d) ℝ :=
  C 12 * J4c (gaussE d) F

/-- Sixth-chaos part `4 J₆` of `4 (τ₁ - E[F²])`. -/
def u6cP {d : ℕ} (F : MvPolynomial (Fin d) ℝ) : MvPolynomial (Fin d) ℝ :=
  C 4 * J6 (gaussE d) F

/-- Total centered carré-du-champ `4 (τ₁ - E[F²]) = u2cP + u4cP + u6cP`. -/
def uTot4P {d : ℕ} (F : MvPolynomial (Fin d) ℝ) : MvPolynomial (Fin d) ℝ :=
  4 * (tau1 F - C (gaussE d (F * F)))

/-- Mode selector for `k ∈ {2, 4, 6}`. -/
def uMode4P {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (k : ℕ) : MvPolynomial (Fin d) ℝ :=
  if k = 2 then u2cP F else if k = 4 then u4cP F else if k = 6 then u6cP F else 0

/-- Exact integer contraction ratio `C(j, r) C(k, r) C(l, j - r)` (`2 r = j + k - l`). -/
def contrSqExact4 (j k l : ℕ) : ℕ :=
  if j + k ≥ l ∧ (j + k - l) % 2 = 0 ∧ (j + k - l) / 2 ≤ j ∧ (j + k - l) / 2 ≤ k then
    let r := (j + k - l) / 2
    j.choose r * k.choose r * l.choose (j - r)
  else 0

def kerU2c {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (l : List (Fin d)) : ℝ :=
  (1 / 2 : ℝ) * cw (u2cP F) l

def kerU4c {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (l : List (Fin d)) : ℝ :=
  (1 / 24 : ℝ) * cw (u4cP F) l

def kerU6c {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (l : List (Fin d)) : ℝ :=
  (1 / 720 : ℝ) * cw (u6cP F) l

def kerUMode4 {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (k : ℕ) : List (Fin d) → ℝ :=
  if k = 2 then kerU2c F else if k = 4 then kerU4c F else if k = 6 then kerU6c F else fun _ ↦ 0

/-- Mode-`ℓ` Wiener–Itô projection `Π_ℓ(u_j * u_k)` for `j, k ∈ {2, 4, 6}`. -/
def prodProj4 {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (j k l : ℕ) : MvPolynomial (Fin d) ℝ :=
  if j + k ≥ l ∧ (j + k - l) % 2 = 0 then
    wickProdTerm j k ((j + k - l) / 2) (kerUMode4 F j) (kerUMode4 F k)
  else 0

lemma uTot4P_eq_sum {d : ℕ} (F : MvPolynomial (Fin d) ℝ) :
    uTot4P F = u2cP F + u4cP F + u6cP F := by
  unfold uTot4P u2cP u4cP u6cP
  rw [tau1_decomp (gaussE d) F]
  simp only [map_ofNat]
  ring

lemma isPermInv_kerU2c {d : ℕ} (F : MvPolynomial (Fin d) ℝ) : IsPermInv (kerU2c F) :=
  fun h ↦ congrArg ((1 / 2 : ℝ) * ·) (cw_perm _ h)

lemma isPermInv_kerU4c {d : ℕ} (F : MvPolynomial (Fin d) ℝ) : IsPermInv (kerU4c F) :=
  fun h ↦ congrArg ((1 / 24 : ℝ) * ·) (cw_perm _ h)

lemma isPermInv_kerU6c {d : ℕ} (F : MvPolynomial (Fin d) ℝ) : IsPermInv (kerU6c F) :=
  fun h ↦ congrArg ((1 / 720 : ℝ) * ·) (cw_perm _ h)

lemma ouL_prodProj4 {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (j k l : ℕ) :
    ouL (prodProj4 F j k l) = -(C (l : ℝ) * prodProj4 F j k l) := by
  unfold prodProj4
  split_ifs with h
  · unfold wickProdTerm
    split_ifs with hr
    · have hm : (j - (j + k - l) / 2) + (k - (j + k - l) / 2) = l := by omega
      rw [ouL_C_mul, hm, ouL_wickSum l]; ring
    · simp
  · simp

private lemma dw_C_mul' {d : ℕ} (c : ℝ) (P : MvPolynomial (Fin d) ℝ) : ∀ w : List (Fin d),
    dw (C c * P) w = C c * dw P w
  | [] => rfl
  | j :: w => by simp only [dw_cons, dw_C_mul' c P w, pderiv_C_mul]

section chaos4_wick_modes

variable {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)

lemma gE_u2cP_sq : gaussE d (u2cP F ^ 2) = 9 * a1Param F := by
  unfold u2cP a1Param; rw [mul_pow, ← C_pow, C_mul_apply]; norm_num; ring_nf

lemma gE_u4cP_sq : gaussE d (u4cP F ^ 2) = 4 * a2Param F := by
  unfold u4cP a2Param; rw [mul_pow, ← C_pow, C_mul_apply]; norm_num; ring_nf

lemma gE_u6cP_sq : gaussE d (u6cP F ^ 2) = a3Param F := by
  unfold u6cP a3Param; rw [mul_pow, ← C_pow, C_mul_apply]; norm_num

include hF

lemma Chaos4.ouL_uMode4P (k : ℕ) : ouL (uMode4P F k) = -(C (k : ℝ) * uMode4P F k) := by
  have hE := gaussE_isGaussianExpectation d
  unfold uMode4P
  split_ifs with h2 h4 h6
  · subst h2; unfold u2cP; rw [ouL_C_mul, hF.ouL_J2 hE]; simp only [Nat.cast_ofNat, map_ofNat]; ring
  · subst h4; unfold u4cP; rw [ouL_C_mul, hF.ouL_J4c hE]
    simp only [Nat.cast_ofNat, map_ofNat]; ring
  · subst h6; unfold u6cP; rw [ouL_C_mul, hF.ouL_J6 hE]; simp only [Nat.cast_ofNat, map_ofNat]; ring
  · simp

lemma Chaos4.u2cP_eq_wickSum : u2cP F = wickSum 2 (kerU2c F) := by
  have hE := gaussE_isGaussianExpectation d
  have hJ2 := hF.J2_chaos2 hE
  have h := eq_wickSum_cw 2 (P := u2cP F)
    (fun w ↦ by
      unfold u2cP; rw [dw_C_mul', ouL_C_mul, hJ2.ouL_dw w]; simp only [Nat.cast_ofNat]; ring)
    (fun w hw ↦ by
      change dw (u2cP F) w = C (constantCoeff (dw (u2cP F) w))
      unfold u2cP; rw [dw_C_mul', hJ2.dw_two hw, ← C_mul, constantCoeff_C])
  exact h.trans (wickSum_congr 2 fun l _ ↦ by unfold kerU2c; norm_num [Nat.factorial])

lemma Chaos4.u4cP_eq_wickSum : u4cP F = wickSum 4 (kerU4c F) := by
  have hE := gaussE_isGaussianExpectation d
  have hJ4c := hF.J4c_chaos4 hE
  have h := eq_wickSum_cw 4 (P := u4cP F)
    (fun w ↦ by
      unfold u4cP; rw [dw_C_mul', ouL_C_mul, hJ4c.ouL_dw w]; simp only [Nat.cast_ofNat]; ring)
    (fun w hw ↦ by
      change dw (u4cP F) w = C (constantCoeff (dw (u4cP F) w))
      unfold u4cP; rw [dw_C_mul', hJ4c.dw_four hw, ← C_mul, constantCoeff_C])
  exact h.trans (wickSum_congr 4 fun l _ ↦ by unfold kerU4c; norm_num [Nat.factorial])

lemma Chaos4.u6cP_eq_wickSum : u6cP F = wickSum 6 (kerU6c F) := by
  have hE := gaussE_isGaussianExpectation d
  have h := eq_wickSum_cw 6 (P := u6cP F)
    (fun w ↦ by
      unfold u6cP; rw [dw_C_mul', ouL_C_mul, hF.J6_ouL_dw hE w]; simp only [Nat.cast_ofNat]; ring)
    (fun w hw ↦ by
      change dw (u6cP F) w = C (constantCoeff (dw (u6cP F) w))
      unfold u6cP; rw [dw_C_mul', hF.J6_dw_six hE w hw, ← C_mul, constantCoeff_C])
  exact h.trans (wickSum_congr 6 fun l _ ↦ by unfold kerU6c; norm_num [Nat.factorial])

/-- **Wiener–Itô product expansion** of `uMode4P F j * uMode4P F k` (`j, k ∈ {2, 4, 6}`). -/
theorem Chaos4.uMode4P_mul_eq_sum_prodProj4 {j k : ℕ}
    (hj : j = 2 ∨ j = 4 ∨ j = 6) (hk : k = 2 ∨ k = 4 ∨ k = 6) :
    uMode4P F j * uMode4P F k
      = prodProj4 F j k 0 + prodProj4 F j k 2 + prodProj4 F j k 4 + prodProj4 F j k 6
        + prodProj4 F j k 8 + prodProj4 F j k 10 + prodProj4 F j k 12 := by
  have hp2 : IsPermInv (kerU2c F) := isPermInv_kerU2c F
  have hp4 : IsPermInv (kerU4c F) := isPermInv_kerU4c F
  have hp6 : IsPermInv (kerU6c F) := isPermInv_kerU6c F
  rcases hj with rfl | rfl | rfl <;> rcases hk with rfl | rfl | rfl
  all_goals
    simp only [uMode4P, ↓reduceIte, show ¬(4 = 2) by decide, show ¬(6 = 2) by decide,
      show ¬(6 = 4) by decide, hF.u2cP_eq_wickSum, hF.u4cP_eq_wickSum, hF.u6cP_eq_wickSum]
    rw [wickSum_mul_symm _ _ (by assumption) (by assumption)]
    simp only [Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add, prodProj4,
      kerUMode4, ↓reduceIte, show ¬(4 = 2) by decide, show ¬(6 = 2) by decide,
      show ¬(6 = 4) by decide]
    norm_num [wickProdTerm]
    ring

omit hF in
private lemma gE_seven_chaos_sq (P0 P2 P4 P6 P8 P10 P12 : MvPolynomial (Fin d) ℝ)
    (h0 : ouL P0 = -(C ((0 : ℕ) : ℝ) * P0)) (h2 : ouL P2 = -(C ((2 : ℕ) : ℝ) * P2))
    (h4 : ouL P4 = -(C ((4 : ℕ) : ℝ) * P4)) (h6 : ouL P6 = -(C ((6 : ℕ) : ℝ) * P6))
    (h8 : ouL P8 = -(C ((8 : ℕ) : ℝ) * P8)) (h10 : ouL P10 = -(C ((10 : ℕ) : ℝ) * P10))
    (h12 : ouL P12 = -(C ((12 : ℕ) : ℝ) * P12)) :
    gaussE d ((P0 + P2 + P4 + P6 + P8 + P10 + P12) ^ 2)
      = gaussE d (P0 ^ 2) + gaussE d (P2 ^ 2) + gaussE d (P4 ^ 2) + gaussE d (P6 ^ 2)
        + gaussE d (P8 ^ 2) + gaussE d (P10 ^ 2) + gaussE d (P12 ^ 2) := by
  have hE := gaussE_isGaussianExpectation d
  have o02 := gE_orthog_of_ouL hE h0 h2 (by norm_num)
  have o04 := gE_orthog_of_ouL hE h0 h4 (by norm_num)
  have o06 := gE_orthog_of_ouL hE h0 h6 (by norm_num)
  have o08 := gE_orthog_of_ouL hE h0 h8 (by norm_num)
  have o010 := gE_orthog_of_ouL hE h0 h10 (by norm_num)
  have o012 := gE_orthog_of_ouL hE h0 h12 (by norm_num)
  have o24 := gE_orthog_of_ouL hE h2 h4 (by norm_num)
  have o26 := gE_orthog_of_ouL hE h2 h6 (by norm_num)
  have o28 := gE_orthog_of_ouL hE h2 h8 (by norm_num)
  have o210 := gE_orthog_of_ouL hE h2 h10 (by norm_num)
  have o212 := gE_orthog_of_ouL hE h2 h12 (by norm_num)
  have o46 := gE_orthog_of_ouL hE h4 h6 (by norm_num)
  have o48 := gE_orthog_of_ouL hE h4 h8 (by norm_num)
  have o410 := gE_orthog_of_ouL hE h4 h10 (by norm_num)
  have o412 := gE_orthog_of_ouL hE h4 h12 (by norm_num)
  have o68 := gE_orthog_of_ouL hE h6 h8 (by norm_num)
  have o610 := gE_orthog_of_ouL hE h6 h10 (by norm_num)
  have o612 := gE_orthog_of_ouL hE h6 h12 (by norm_num)
  have o810 := gE_orthog_of_ouL hE h8 h10 (by norm_num)
  have o812 := gE_orthog_of_ouL hE h8 h12 (by norm_num)
  have o1012 := gE_orthog_of_ouL hE h10 h12 (by norm_num)
  have hexp : (P0 + P2 + P4 + P6 + P8 + P10 + P12) ^ 2
      = P0 ^ 2 + P2 ^ 2 + P4 ^ 2 + P6 ^ 2 + P8 ^ 2 + P10 ^ 2 + P12 ^ 2
        + C 2 * (P0 * P2 + P0 * P4 + P0 * P6 + P0 * P8 + P0 * P10 + P0 * P12
          + P2 * P4 + P2 * P6 + P2 * P8 + P2 * P10 + P2 * P12
          + P4 * P6 + P4 * P8 + P4 * P10 + P4 * P12
          + P6 * P8 + P6 * P10 + P6 * P12 + P8 * P10 + P8 * P12 + P10 * P12) := by
    simp only [map_ofNat]; ring
  rw [hexp]
  simp only [map_add, C_mul_apply, o02, o04, o06, o08, o010, o012, o24, o26, o28, o210, o212,
    o46, o48, o410, o412, o68, o610, o612, o810, o812, o1012, add_zero, mul_zero]

/-- **Exact Parseval identity** across `ℓ ∈ {0, 2, 4, 6, 8, 10, 12}` for `u_j * u_k`. -/
theorem Chaos4.gE_prodProj4_parseval {j k : ℕ}
    (hj : j = 2 ∨ j = 4 ∨ j = 6) (hk : k = 2 ∨ k = 4 ∨ k = 6) :
    gaussE d (prodProj4 F j k 0 ^ 2) + gaussE d (prodProj4 F j k 2 ^ 2)
      + gaussE d (prodProj4 F j k 4 ^ 2) + gaussE d (prodProj4 F j k 6 ^ 2)
      + gaussE d (prodProj4 F j k 8 ^ 2) + gaussE d (prodProj4 F j k 10 ^ 2)
      + gaussE d (prodProj4 F j k 12 ^ 2)
      = gaussE d ((uMode4P F j * uMode4P F k) ^ 2) := by
  rw [hF.uMode4P_mul_eq_sum_prodProj4 hj hk,
    gE_seven_chaos_sq _ _ _ _ _ _ _
      (ouL_prodProj4 F j k 0) (ouL_prodProj4 F j k 2) (ouL_prodProj4 F j k 4)
      (ouL_prodProj4 F j k 6) (ouL_prodProj4 F j k 8) (ouL_prodProj4 F j k 10)
      (ouL_prodProj4 F j k 12)]

omit hF in
private lemma contr_coeff_id : ∀ j ∈ ([2, 4, 6] : List ℕ), ∀ k ∈ ([2, 4, 6] : List ℕ),
    ∀ l ∈ ([0, 2, 4, 6, 8, 10, 12] : List ℕ),
    j + k ≥ l → (j + k - l) % 2 = 0 → (j + k - l) / 2 ≤ j → (j + k - l) / 2 ≤ k →
    let r := (j + k - l) / 2
    (Nat.factorial r * j.choose r * k.choose r) ^ 2 * Nat.factorial l
      = Nat.factorial j * Nat.factorial k * contrSqExact4 j k l := by
  decide +kernel

/-- **Mode-`ℓ` contraction `L²` bound** for `j, k ∈ {2, 4, 6}`. -/
theorem Chaos4.gE_prodProj4_sq_le {j k l : ℕ}
    (hj : j = 2 ∨ j = 4 ∨ j = 6) (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8 ∨ l = 10 ∨ l = 12) :
    gaussE d (prodProj4 F j k l ^ 2)
      ≤ (contrSqExact4 j k l : ℝ) * gaussE d (uMode4P F j ^ 2) * gaussE d (uMode4P F k ^ 2) := by
  have hE := gaussE_isGaussianExpectation d
  have hj_mem : j ∈ ([2, 4, 6] : List ℕ) := by rcases hj with rfl | rfl | rfl <;> decide
  have hk_mem : k ∈ ([2, 4, 6] : List ℕ) := by rcases hk with rfl | rfl | rfl <;> decide
  have hl_mem : l ∈ ([0, 2, 4, 6, 8, 10, 12] : List ℕ) := by
    rcases hl with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> decide
  have hnorm : ∀ m : ℕ, m = 2 ∨ m = 4 ∨ m = 6 →
      gaussE d (uMode4P F m ^ 2) = (Nat.factorial m : ℝ) * normSqSum m (kerUMode4 F m) := by
    intro m hm
    rcases hm with rfl | rfl | rfl
    · simp only [uMode4P, kerUMode4, ↓reduceIte]
      rw [hF.u2cP_eq_wickSum]; exact gE_wickSum_symm_sq hE 2 (isPermInv_kerU2c F)
    · simp only [uMode4P, kerUMode4, show ¬(4 = 2) by decide, ↓reduceIte]
      rw [hF.u4cP_eq_wickSum]; exact gE_wickSum_symm_sq hE 4 (isPermInv_kerU4c F)
    · simp only [uMode4P, kerUMode4, show ¬(6 = 2) by decide, show ¬(6 = 4) by decide, ↓reduceIte]
      rw [hF.u6cP_eq_wickSum]; exact gE_wickSum_symm_sq hE 6 (isPermInv_kerU6c F)
  unfold prodProj4
  split_ifs with hcond
  · set r := (j + k - l) / 2
    unfold wickProdTerm
    split_ifs with hr
    · have hsum : (j - r) + (k - r) = l := by omega
      rw [mul_pow, ← C_pow, C_mul_apply]
      have h1 := gE_wickSum_sq_le d ((j - r) + (k - r)) (conPQ (j - r) r (kerUMode4 F j)
        (kerUMode4 F k))
      have h2 := normSqSum_conPQ_le (j - r) (k - r) r (kerUMode4 F j) (kerUMode4 F k)
      rw [Nat.sub_add_cancel hr.1, Nat.sub_add_cancel hr.2, hsum] at h2
      rw [hsum] at h1 ⊢
      have h12 : gaussE d (wickSum l (conPQ (j - r) r (kerUMode4 F j) (kerUMode4 F k)) ^ 2)
          ≤ (Nat.factorial l : ℝ) * (normSqSum j (kerUMode4 F j) * normSqSum k (kerUMode4 F k)) :=
        h1.trans (mul_le_mul_of_nonneg_left h2 (Nat.cast_nonneg _))
      have hmul := mul_le_mul_of_nonneg_left h12 (sq_nonneg (prodCoeff j k r))
      have hid := contr_coeff_id j hj_mem k hk_mem l hl_mem hcond.1 hcond.2 hr.1 hr.2
      have hidR : (prodCoeff j k r) ^ 2 * (Nat.factorial l : ℝ)
          = (Nat.factorial j : ℝ) * (Nat.factorial k : ℝ) * (contrSqExact4 j k l : ℝ) := by
        unfold prodCoeff; exact_mod_cast hid
      rw [hnorm j hj, hnorm k hk]
      calc (prodCoeff j k r) ^ 2
            * gaussE d (wickSum l (conPQ (j - r) r (kerUMode4 F j) (kerUMode4 F k)) ^ 2)
          ≤ ((prodCoeff j k r) ^ 2 * (Nat.factorial l : ℝ))
              * (normSqSum j (kerUMode4 F j) * normSqSum k (kerUMode4 F k)) := by linarith
        _ = (contrSqExact4 j k l : ℝ)
              * ((Nat.factorial j : ℝ) * normSqSum j (kerUMode4 F j))
              * ((Nat.factorial k : ℝ) * normSqSum k (kerUMode4 F k)) := by rw [hidR]; ring
    · simp only [zero_pow two_ne_zero, map_zero]
      exact mul_nonneg (mul_nonneg (Nat.cast_nonneg _) (gaussE_sq_nonneg _)) (gaussE_sq_nonneg _)
  · simp only [zero_pow two_ne_zero, map_zero]
    exact mul_nonneg (mul_nonneg (Nat.cast_nonneg _) (gaussE_sq_nonneg _)) (gaussE_sq_nonneg _)

/-- **Sharp hypercontractive fourth-moment bounds (`15`, `639`, `35169`)** on `u2cP, u4cP, u6cP`. -/
theorem Chaos4.uMode4P_pow4_le :
    gaussE d (u2cP F ^ 4) ≤ 15 * (gaussE d (u2cP F ^ 2)) ^ 2 ∧
    gaussE d (u4cP F ^ 4) ≤ 639 * (gaussE d (u4cP F ^ 2)) ^ 2 ∧
    gaussE d (u6cP F ^ 4) ≤ 35169 * (gaussE d (u6cP F ^ 2)) ^ 2 := by
  have hgen : ∀ (k : ℕ) (hk : k = 2 ∨ k = 4 ∨ k = 6),
      gaussE d (uMode4P F k ^ 4)
        ≤ ((contrSqExact4 k k 0 + contrSqExact4 k k 2 + contrSqExact4 k k 4 + contrSqExact4 k k 6
            + contrSqExact4 k k 8 + contrSqExact4 k k 10 + contrSqExact4 k k 12 : ℕ) : ℝ)
          * (gaussE d (uMode4P F k ^ 2)) ^ 2 := fun k hk ↦ by
    rw [show uMode4P F k ^ 4 = (uMode4P F k * uMode4P F k) ^ 2 by ring,
      ← hF.gE_prodProj4_parseval hk hk]
    have b0 := hF.gE_prodProj4_sq_le hk hk (Or.inl rfl)
    have b2 := hF.gE_prodProj4_sq_le hk hk (Or.inr (Or.inl rfl))
    have b4 := hF.gE_prodProj4_sq_le hk hk (Or.inr (Or.inr (Or.inl rfl)))
    have b6 := hF.gE_prodProj4_sq_le hk hk (Or.inr (Or.inr (Or.inr (Or.inl rfl))))
    have b8 := hF.gE_prodProj4_sq_le hk hk (Or.inr (Or.inr (Or.inr (Or.inr (Or.inl rfl)))))
    have b10 := hF.gE_prodProj4_sq_le hk hk
      (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inl rfl))))))
    have b12 := hF.gE_prodProj4_sq_le hk hk
      (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr rfl))))))
    push_cast
    linarith [show gaussE d (uMode4P F k ^ 2) * gaussE d (uMode4P F k ^ 2)
      = (gaussE d (uMode4P F k ^ 2)) ^ 2 from (sq _).symm]
  have h2 := hgen 2 (Or.inl rfl)
  have h4 := hgen 4 (Or.inr (Or.inl rfl))
  have h6 := hgen 6 (Or.inr (Or.inr rfl))
  have c2 : contrSqExact4 2 2 0 + contrSqExact4 2 2 2 + contrSqExact4 2 2 4 + contrSqExact4 2 2 6
      + contrSqExact4 2 2 8 + contrSqExact4 2 2 10 + contrSqExact4 2 2 12 = 15 := by decide +kernel
  have c4 : contrSqExact4 4 4 0 + contrSqExact4 4 4 2 + contrSqExact4 4 4 4 + contrSqExact4 4 4 6
      + contrSqExact4 4 4 8 + contrSqExact4 4 4 10 + contrSqExact4 4 4 12 = 639 := by decide +kernel
  have c6 : contrSqExact4 6 6 0 + contrSqExact4 6 6 2 + contrSqExact4 6 6 4 + contrSqExact4 6 6 6
      + contrSqExact4 6 6 8 + contrSqExact4 6 6 10 + contrSqExact4 6 6 12 = 35169 := by
    decide +kernel
  rw [c2] at h2; rw [c4] at h4; rw [c6] at h6
  simp only [uMode4P, ↓reduceIte, show ¬(4 = 2) by decide, show ¬(6 = 2) by decide,
    show ¬(6 = 4) by decide, Nat.cast_ofNat] at h2 h4 h6
  exact ⟨h2, h4, h6⟩

/-- **Sharp `J4c` fourth-moment bound**: `E[J4c⁴] ≤ (639 / 1296) a₂²`. -/
theorem Chaos4.J4c_pow4_le :
    gaussE d ((J4c (gaussE d) F) ^ 4) ≤ (639 / 1296 : ℝ) * (a2Param F) ^ 2 := by
  have h4 := hF.uMode4P_pow4_le.2.1
  rw [gE_u4cP_sq] at h4
  have hlhs : gaussE d (u4cP F ^ 4) = 20736 * gaussE d ((J4c (gaussE d) F) ^ 4) := by
    unfold u4cP; rw [mul_pow, ← C_pow, C_mul_apply]; norm_num
  linarith

/-- **Sharp `J6` fourth-moment bound**: `E[J6⁴] ≤ (35169 / 256) a₃²`. -/
theorem Chaos4.J6_pow4_le :
    gaussE d ((J6 (gaussE d) F) ^ 4) ≤ (35169 / 256 : ℝ) * (a3Param F) ^ 2 := by
  have h6 := hF.uMode4P_pow4_le.2.2
  rw [gE_u6cP_sq] at h6
  have hlhs : gaussE d (u6cP F ^ 4) = 256 * gaussE d ((J6 (gaussE d) F) ^ 4) := by
    unfold u6cP; rw [mul_pow, ← C_pow, C_mul_apply]; norm_num
  linarith

end chaos4_wick_modes

end wick_products


alias n3Param_nonneg := Chaos4.n3Param_nonneg
alias n2Param_nonneg := Chaos4.n2Param_nonneg
alias ouL_uMode4P := Chaos4.ouL_uMode4P

/-! ### Section 4: Connected sixth-cumulant bounds (`sixth_cumulant_le_cell` & `neargauss`) -/

section sixth_cumulant

private lemma phiC_relabel {ι : Type*} {N : ℕ} (F : MvPolynomial ι ℝ) (π : Fin N ≃ Fin N)
    (w : Fin N → List ι) : phiC F (w ∘ π) = phiC F w := by
  unfold phiC
  exact Equiv.prod_comp π (fun v ↦ cw F (w v))

private def contrCw {ι : Type*} [Fintype ι] (F : MvPolynomial ι ℝ) : ℕ → List ι → List ι → ℝ
  | 0, u, v => cw F u * cw F v
  | k + 1, u, v => ∑ j : ι, contrCw F k (j :: u) (j :: v)

private lemma degE_inPair_eq (r : Fin 3) (es : List (Fin 6 × Fin 6))
    (hin : ∀ e ∈ es, inPairAll e = true) (hloop : ∀ e ∈ es, e.1 ≠ e.2) :
    degE es (pairV1 r) = degE es (pairV0 r) := by
  induction es with
  | nil => rfl
  | cons e es ih =>
    have he_in : pairIdx e.1 = pairIdx e.2 := by
      simpa [inPairAll] using hin e List.mem_cons_self
    have hes_in : ∀ x ∈ es, inPairAll x = true := fun x hx ↦ hin x (List.mem_cons_of_mem e hx)
    have hes_lp : ∀ x ∈ es, x.1 ≠ x.2 := fun x hx ↦ hloop x (List.mem_cons_of_mem e hx)
    have hp0 := pairIdx_pairV0 r
    have hp1 := pairIdx_pairV1 r
    have hv01 := pairV0_ne_pairV1 r
    by_cases hr : pairIdx e.1 = r
    · have hcases := pair_internal_cases hr (he_in ▸ hr) (hloop e List.mem_cons_self)
      rw [degE_cons, degE_cons, ih hes_in hes_lp]
      rcases hcases with ⟨ha, hb⟩ | ⟨ha, hb⟩
      · simp [ha, hb, hv01, hv01.symm]
      · simp [ha, hb, hv01, hv01.symm]
    · have hr2 : pairIdx e.2 ≠ r := he_in ▸ hr
      have h0a : e.1 ≠ pairV0 r := fun h ↦ hr (h ▸ hp0)
      have h0b : e.2 ≠ pairV0 r := fun h ↦ hr2 (h ▸ hp0)
      have h1a : e.1 ≠ pairV1 r := fun h ↦ hr (h ▸ hp1)
      have h1b : e.2 ≠ pairV1 r := fun h ↦ hr2 (h ▸ hp1)
      rw [degE_cons, degE_cons, ih hes_in hes_lp]
      simp [h0a, h0b, h1a, h1b]

private lemma pairFactor_eq_contrCw {ι : Type*} [Fintype ι] (F : MvPolynomial ι ℝ) (r : Fin 3)
    (es : List (Fin 6 × Fin 6)) (hin : ∀ e ∈ es, inPairAll e = true)
    (hloop : ∀ e ∈ es, e.1 ≠ e.2) (w : Fin 6 → List ι) :
    pairFactor F r es w = contrCw F (degE es (pairV0 r)) (w (pairV0 r)) (w (pairV1 r)) := by
  induction es generalizing w with
  | nil => rfl
  | cons e es ih =>
    have he_in : pairIdx e.1 = pairIdx e.2 := by
      simpa [inPairAll] using hin e List.mem_cons_self
    have hes_in : ∀ x ∈ es, inPairAll x = true := fun x hx ↦ hin x (List.mem_cons_of_mem e hx)
    have hes_lp : ∀ x ∈ es, x.1 ≠ x.2 := fun x hx ↦ hloop x (List.mem_cons_of_mem e hx)
    have hp0 := pairIdx_pairV0 r
    have hv01 := pairV0_ne_pairV1 r
    simp only [pairFactor]
    split_ifs with hr
    · have hcases := pair_internal_cases hr (he_in ▸ hr) (hloop e List.mem_cons_self)
      have hd0 : degE (e :: es) (pairV0 r) = degE es (pairV0 r) + 1 := by
        rw [degE_cons]
        rcases hcases with ⟨ha, hb⟩ | ⟨ha, hb⟩
        · simp [ha, hb, hv01.symm]
        · simp [ha, hb, hv01.symm]
      rw [hd0, contrCw]
      refine Finset.sum_congr rfl fun j _ ↦ ?_
      rw [ih hes_in hes_lp (addE e.1 e.2 j w)]
      rcases hcases with ⟨ha, hb⟩ | ⟨ha, hb⟩ <;> simp [addE, ha, hb, hv01, hv01.symm]
    · have hr2 : pairIdx e.2 ≠ r := he_in ▸ hr
      have h0a : e.1 ≠ pairV0 r := fun h ↦ hr (h ▸ hp0)
      have h0b : e.2 ≠ pairV0 r := fun h ↦ hr2 (h ▸ hp0)
      have hd0 : degE (e :: es) (pairV0 r) = degE es (pairV0 r) := by
        rw [degE_cons]; simp [h0a, h0b]
      rw [hd0]
      exact ih hes_in hes_lp w

private def sumU {ι : Type*} [Fintype ι] : ℕ → (List ι → ℝ) → List ι → ℝ
  | 0, f, u => f u
  | m + 1, f, u => ∑ j : ι, sumU m f (j :: u)

private def sumUV {ι : Type*} [Fintype ι] (m n : ℕ) (ψ : List ι → List ι → ℝ)
    (u v : List ι) : ℝ :=
  sumU m (fun u' ↦ sumU n (fun v' ↦ ψ u' v') v) u

private lemma sumUV_succ_left {ι : Type*} [Fintype ι] (m n : ℕ) (ψ : List ι → List ι → ℝ)
    (u v : List ι) : sumUV (m + 1) n ψ u v = ∑ j : ι, sumUV m n ψ (j :: u) v := rfl

private lemma sumUV_succ_right {ι : Type*} [Fintype ι] (m n : ℕ) (ψ : List ι → List ι → ℝ)
    (u v : List ι) : sumUV m (n + 1) ψ u v = ∑ j : ι, sumUV m n ψ u (j :: v) := by
  induction m generalizing u with
  | zero => rfl
  | succ m ih =>
    simp only [sumUV, sumU] at ih ⊢
    simp_rw [ih]
    exact Finset.sum_comm

private lemma gsum_pair_hit_once {ι : Type*} [Fintype ι] (ψ : List ι → List ι → ℝ) (r : Fin 3)
    (L : List (Fin 6 × Fin 6))
    (hhit : ∀ e ∈ L, (pairIdx e.1 = r ∧ pairIdx e.2 ≠ r) ∨ (pairIdx e.1 ≠ r ∧ pairIdx e.2 = r))
    (w : Fin 6 → List ι) :
    gsum (fun w' ↦ ψ (w' (pairV0 r)) (w' (pairV1 r))) L w
      = sumUV (degE L (pairV0 r)) (degE L (pairV1 r)) ψ (w (pairV0 r)) (w (pairV1 r)) := by
  induction L generalizing w with
  | nil => rfl
  | cons e L ih =>
    have he := hit_once_cases (hhit e List.mem_cons_self)
    have hL : ∀ x ∈ L, (pairIdx x.1 = r ∧ pairIdx x.2 ≠ r) ∨ (pairIdx x.1 ≠ r ∧ pairIdx x.2 = r) :=
      fun x hx ↦ hhit x (List.mem_cons_of_mem e hx)
    simp only [gsum_cons, Finset.sum_congr rfl fun j _ ↦ ih hL (addE e.1 e.2 j w)]
    rcases he with ⟨hv0, hne1a, hne1b, hcnt0⟩ | ⟨hv1, hne0a, hne0b, hcnt1⟩
    · have hd0 : degE (e :: L) (pairV0 r) = degE L (pairV0 r) + 1 := by
        rw [degE_cons]; omega
      have hd1 : degE (e :: L) (pairV1 r) = degE L (pairV1 r) := by
        rw [degE_cons]; simp [hne1a, hne1b]
      rw [hd0, hd1, sumUV_succ_left]
      refine Finset.sum_congr rfl fun j _ ↦ ?_
      have hw1 : addE e.1 e.2 j w (pairV1 r) = w (pairV1 r) := by
        simp [addE, hne1a.symm, hne1b.symm]
      have hw0 : addE e.1 e.2 j w (pairV0 r) = j :: w (pairV0 r) := by
        rcases hv0 with ha | hb
        · have hb' : pairV0 r ≠ e.2 := fun h ↦ by simp [ha, ← h] at hcnt0
          simp [addE, ha, hb']
        · have ha' : pairV0 r ≠ e.1 := fun h ↦ by simp [hb, ← h] at hcnt0
          simp [addE, hb, ha']
      rw [hw0, hw1]
    · have hd1 : degE (e :: L) (pairV1 r) = degE L (pairV1 r) + 1 := by
        rw [degE_cons]; omega
      have hd0 : degE (e :: L) (pairV0 r) = degE L (pairV0 r) := by
        rw [degE_cons]; simp [hne0a, hne0b]
      rw [hd0, hd1, sumUV_succ_right]
      refine Finset.sum_congr rfl fun j _ ↦ ?_
      have hw0 : addE e.1 e.2 j w (pairV0 r) = w (pairV0 r) := by
        simp [addE, hne0a.symm, hne0b.symm]
      have hw1 : addE e.1 e.2 j w (pairV1 r) = j :: w (pairV1 r) := by
        rcases hv1 with ha | hb
        · have hb' : pairV1 r ≠ e.2 := fun h ↦ by simp [ha, ← h] at hcnt1
          simp [addE, ha, hb']
        · have ha' : pairV1 r ≠ e.1 := fun h ↦ by simp [hb, ← h] at hcnt1
          simp [addE, hb, ha']
      rw [hw0, hw1]

private lemma sumUV_contrCw_sq_three {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) :
    sumUV 1 1 (fun u v ↦ (contrCw F 3 u v) ^ 2) [] [] = n3Param F := by
  rw [hF.n3Param_eq_invH3]
  simp only [sumUV, sumU, contrCw]
  have h24 : ∀ i j : Fin d,
      (∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, cw F [c, b, a, i] * cw F [c, b, a, j])
        = 24 * matM F i j := fun i j ↦ by
    unfold matM
    have h1 : (∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, cw F [c, b, a, i] * cw F [c, b, a, j])
        = ∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, cw F [i, a, b, c] * cw F [j, a, b, c] :=
      Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
        Finset.sum_congr rfl fun c _ ↦ by rw [cw_rev4 F i a b c, cw_rev4 F j a b c]
    have h2 : (∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, cw F [i, a, b, c] * cw F [j, a, b, c])
        = ∑ c : Fin d, ∑ b : Fin d, ∑ a : Fin d, cw F [i, a, b, c] * cw F [j, a, b, c] := by
      trans ∑ b : Fin d, ∑ c : Fin d, ∑ a : Fin d, cw F [i, a, b, c] * cw F [j, a, b, c]
      · rw [Finset.sum_comm]; exact Finset.sum_congr rfl fun b _ ↦ Finset.sum_comm
      · exact Finset.sum_comm
    rw [h1, h2]; ring
  simp_rw [h24, mul_pow, ← Finset.mul_sum]
  unfold invH3; ring

private lemma sumUV_contrCw_sq_two {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) :
    sumUV 2 2 (fun u v ↦ (contrCw F 2 u v) ^ 2) [] [] = n2Param F := by
  rw [hF.n2Param_eq_invH2]
  simp only [sumUV, sumU, contrCw]
  have h24 : ∀ a b c e : Fin d,
      (∑ u : Fin d, ∑ v : Fin d, cw F [v, u, b, a] * cw F [v, u, e, c])
        = 24 * tenB F a b c e := fun a b c e ↦ by
    unfold tenB
    have h1 : (∑ u : Fin d, ∑ v : Fin d, cw F [v, u, b, a] * cw F [v, u, e, c])
        = ∑ u : Fin d, ∑ v : Fin d, cw F [a, b, u, v] * cw F [c, e, u, v] :=
      Finset.sum_congr rfl fun u _ ↦ Finset.sum_congr rfl fun v _ ↦ by
        rw [cw_rev4 F a b u v, cw_rev4 F c e u v]
    rw [h1]; ring
  simp_rw [h24, mul_pow, ← Finset.mul_sum]
  unfold invH2; ring

private lemma sumUV_contrCw_sq_one {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) :
    sumUV 3 3 (fun u v ↦ (contrCw F 1 u v) ^ 2) [] [] = n3Param F := by
  rw [hF.n3Param_eq_invH3]
  set T : Fin d → Fin d × Fin d × Fin d → ℝ := fun i q ↦ cw F [i, q.2.2, q.2.1, q.1]
  have hlhs : sumUV 3 3 (fun u v ↦ (contrCw F 1 u v) ^ 2) [] []
      = ∑ q₁ : Fin d × Fin d × Fin d, ∑ q₂ : Fin d × Fin d × Fin d,
          (∑ i : Fin d, T i q₁ * T i q₂) ^ 2 := by
    simp only [sumUV, sumU, contrCw, T]
    simp_rw [Fintype.sum_prod_type]
  rw [hlhs]
  have h24 : ∀ i j : Fin d, ∑ q, T i q * T j q = 24 * matM F i j := fun i j ↦ by
    unfold matM T; simp_rw [Fintype.sum_prod_type]; ring
  trans ∑ i : Fin d, ∑ j : Fin d, (∑ q, T i q * T j q) ^ 2
  · trans ∑ q₁, ∑ q₂, ∑ i : Fin d, ∑ j : Fin d, (T i q₁ * T i q₂) * (T j q₁ * T j q₂)
    · refine Finset.sum_congr rfl fun q₁ _ ↦ Finset.sum_congr rfl fun q₂ _ ↦ ?_
      rw [sq, Finset.sum_mul]; exact Finset.sum_congr rfl fun i _ ↦ Finset.mul_sum _ _ _
    · symm
      trans ∑ i : Fin d, ∑ j : Fin d, ∑ q₁, ∑ q₂, (T i q₁ * T i q₂) * (T j q₁ * T j q₂)
      · refine Finset.sum_congr rfl fun i _ ↦ Finset.sum_congr rfl fun j _ ↦ ?_
        rw [sq, Finset.sum_mul]
        refine Finset.sum_congr rfl fun q₁ _ ↦ ?_
        rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun q₂ _ ↦ by ring
      · trans ∑ i, ∑ q₁, ∑ q₂, ∑ j, (T i q₁ * T i q₂) * (T j q₁ * T j q₂)
        · refine Finset.sum_congr rfl fun i _ ↦ ?_
          rw [Finset.sum_comm]; exact Finset.sum_congr rfl fun q₁ _ ↦ Finset.sum_comm
        · rw [Finset.sum_comm]; exact Finset.sum_congr rfl fun q₁ _ ↦ Finset.sum_comm
  · simp_rw [h24, mul_pow, ← Finset.mul_sum]; unfold invH3; ring

private def pairBound {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (k : ℕ) : ℝ :=
  if k = 2 then √(n2Param F) else √(n3Param F)

private lemma pairBound_nonneg {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (k : ℕ) :
    0 ≤ pairBound F k := by
  unfold pairBound; split_ifs <;> exact Real.sqrt_nonneg _

private lemma sumUV_contrCw_sq_eq {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
    {k : ℕ} (hk : k = 1 ∨ k = 2 ∨ k = 3) :
    sumUV (4 - k) (4 - k) (fun u v ↦ (contrCw F k u v) ^ 2) [] [] = (pairBound F k) ^ 2 := by
  rcases hk with rfl | rfl | rfl
  · simp only [pairBound, show ¬(1 = 2) by decide, ↓reduceIte, Real.sq_sqrt hF.n3Param_nonneg]
    exact sumUV_contrCw_sq_one hF
  · simp only [pairBound, ↓reduceIte, Real.sq_sqrt hF.n2Param_nonneg]
    exact sumUV_contrCw_sq_two hF
  · simp only [pairBound, show ¬(3 = 2) by decide, ↓reduceIte, Real.sq_sqrt hF.n3Param_nonneg]
    exact sumUV_contrCw_sq_three hF

private def pairMatchCert (π : Fin 6 → Fin 6) (es : List (Fin 6 × Fin 6)) (k0 k1 k2 : ℕ) : Prop :=
  (∀ a b : Fin 6, π a = π b → a = b) ∧
  closed4Loopless es ∧
  let es' := relabelSort π es
  closed4Loopless es' ∧
  let esIn := es'.filter inPairAll
  degE esIn (pairV0 0) = k0 ∧ degE esIn (pairV0 1) = k1 ∧ degE esIn (pairV0 2) = k2 ∧
  (k0 = 1 ∨ k0 = 2 ∨ k0 = 3) ∧ (k1 = 1 ∨ k1 = 2 ∨ k1 = 3) ∧ (k2 = 1 ∨ k2 = 2 ∨ k2 = 3)

private instance (π : Fin 6 → Fin 6) (es : List (Fin 6 × Fin 6)) (k0 k1 k2 : ℕ) :
    Decidable (pairMatchCert π es k0 k1 k2) := by
  unfold pairMatchCert; infer_instance

private lemma gsum_phiC_six_sq_le_three_pairs {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (es : List (Fin 6 × Fin 6)) (hdeg : ∀ v : Fin 6, degE es v = 4)
    (hloop : ∀ e ∈ es, e.1 ≠ e.2) :
    let esIn := es.filter inPairAll
    let k0 := degE esIn (pairV0 0)
    let k1 := degE esIn (pairV0 1)
    let k2 := degE esIn (pairV0 2)
    (gsum (phiC F) es (fun _ ↦ [])) ^ 2
      ≤ sumUV (4 - k0) (4 - k0) (fun u v ↦ (contrCw F k0 u v) ^ 2) [] []
        * sumUV (4 - k1) (4 - k1) (fun u v ↦ (contrCw F k1 u v) ^ 2) [] []
        * sumUV (4 - k2) (4 - k2) (fun u v ↦ (contrCw F k2 u v) ^ 2) [] [] := by
  intro esIn k0 k1 k2
  set es12 := es.filter (btwPair 1 2)
  set es02 := es.filter (btwPair 0 2)
  set es01 := es.filter (btwPair 0 1)
  have hperm : es.Perm ((es12 ++ es02) ++ (es01 ++ esIn)) := by
    simpa only [es12, es02, es01, esIn, List.append_assoc] using perm_four_partition es
  rw [gsum_perm (phiC_permInv F) hperm, gsum_append _ (es12 ++ es02) (es01 ++ esIn)]
  have hin : ∀ e ∈ esIn, inPairAll e = true := fun _ h ↦ (List.mem_filter.mp h).2
  have hin_lp : ∀ e ∈ esIn, e.1 ≠ e.2 := fun e h ↦ hloop e (List.mem_of_mem_filter h)
  have hdisj01_2 : ∀ e ∈ es01, pairIdx e.1 ≠ 2 ∧ pairIdx e.2 ≠ 2 :=
    fun _ he ↦ btwPair_disj (by decide) (by decide) (List.mem_filter.mp he).2
  have hdisj02_1 : ∀ e ∈ es02, pairIdx e.1 ≠ 1 ∧ pairIdx e.2 ≠ 1 :=
    fun _ he ↦ btwPair_disj (by decide) (by decide) (List.mem_filter.mp he).2
  have hdisj12_0 : ∀ e ∈ es12, pairIdx e.1 ≠ 0 ∧ pairIdx e.2 ≠ 0 :=
    fun _ he ↦ btwPair_disj (by decide) (by decide) (List.mem_filter.mp he).2
  have hhit2 : ∀ e ∈ es12 ++ es02,
      (pairIdx e.1 = 2 ∧ pairIdx e.2 ≠ 2) ∨ (pairIdx e.1 ≠ 2 ∧ pairIdx e.2 = 2) := fun e he ↦ by
    rcases List.mem_append.mp he with h | h
    · exact btwPair_hit_right (by decide) (List.mem_filter.mp h).2
    · exact btwPair_hit_right (by decide) (List.mem_filter.mp h).2
  have hhit0 : ∀ e ∈ es02 ++ es01,
      (pairIdx e.1 = 0 ∧ pairIdx e.2 ≠ 0) ∨ (pairIdx e.1 ≠ 0 ∧ pairIdx e.2 = 0) := fun e he ↦ by
    rcases List.mem_append.mp he with h | h
    · exact btwPair_hit_left (by decide) (List.mem_filter.mp h).2
    · exact btwPair_hit_left (by decide) (List.mem_filter.mp h).2
  have hhit1 : ∀ e ∈ es12 ++ es01,
      (pairIdx e.1 = 1 ∧ pairIdx e.2 ≠ 1) ∨ (pairIdx e.1 ≠ 1 ∧ pairIdx e.2 = 1) := fun e he ↦ by
    rcases List.mem_append.mp he with h | h
    · exact btwPair_hit_left (by decide) (List.mem_filter.mp h).2
    · exact btwPair_hit_right (by decide) (List.mem_filter.mp h).2
  set P0 : (Fin 6 → List (Fin d)) → ℝ := pairFactor F 0 esIn
  set P1 : (Fin 6 → List (Fin d)) → ℝ := pairFactor F 1 esIn
  set P2 : (Fin 6 → List (Fin d)) → ℝ := pairFactor F 2 esIn
  have hinner : ∀ w' : Fin 6 → List (Fin d),
      gsum (phiC F) (es01 ++ esIn) w' = P2 w' * gsum (fun w'' ↦ P0 w'' * P1 w'') es01 w' := by
    intro w'
    rw [gsum_append]
    have h1 : gsum (fun w'' ↦ gsum (phiC F) esIn w'') es01 w'
        = gsum (fun w'' ↦ P2 w'' * (P0 w'' * P1 w'')) es01 w' := by
      refine gsum_congr es01 w' fun u _ ↦ ?_
      rw [gsum_inPair_eq_prod F esIn hin u]; ring
    rw [h1]
    exact gsum_pull_pair 2 (fun _ _ h0 h1 ↦ pairFactor_congr_pair F 2 esIn h0 h1) es01 hdisj01_2 w'
  simp_rw [hinner]
  have hcs_top := gsum_prod_sq_le P2 (fun w' ↦ gsum (fun w'' ↦ P0 w'' * P1 w'') es01 w')
    (es12 ++ es02) (fun _ ↦ [])
  have hm_cs := gsum_mono (fun w' ↦ gsum_prod_sq_le P0 P1 es01 w') (es12 ++ es02) (fun _ ↦ [])
  rw [gsum_append, gsum_append] at hm_cs
  have hpull02 : ∀ w1 : Fin 6 → List (Fin d),
      gsum (fun w' ↦ gsum (fun w'' ↦ (P0 w'') ^ 2) es01 w'
          * gsum (fun w'' ↦ (P1 w'') ^ 2) es01 w') es02 w1
      = gsum (fun w'' ↦ (P1 w'') ^ 2) es01 w1
          * gsum (fun w'' ↦ (P0 w'') ^ 2) (es02 ++ es01) w1 := fun w1 ↦ by
    rw [gsum_append]
    conv_lhs => arg 1; ext w'; rw [mul_comm]
    exact gsum_pull_pair 1 (fun _ _ h2 h3 ↦ gsum_pairFactor_sq_congr F 1 esIn es01 h2 h3)
      es02 hdisj02_1 w1
  rw [gsum_congr es12 _ fun w1 _ ↦ hpull02 w1] at hm_cs
  have hpull12 : gsum (fun w1 ↦ gsum (fun w'' ↦ (P1 w'') ^ 2) es01 w1
        * gsum (fun w'' ↦ (P0 w'') ^ 2) (es02 ++ es01) w1) es12 (fun _ ↦ [])
      = gsum (fun w'' ↦ (P0 w'') ^ 2) (es02 ++ es01) (fun _ ↦ [])
        * gsum (fun w'' ↦ (P1 w'') ^ 2) (es12 ++ es01) (fun _ ↦ []) := by
    rw [gsum_append _ es12 es01]
    conv_lhs => arg 1; ext w1; rw [mul_comm]
    exact gsum_pull_pair 0
      (fun _ _ h0 h1 ↦ gsum_pairFactor_sq_congr F 0 esIn (es02 ++ es01) h0 h1)
      es12 hdisj12_0 (fun _ ↦ [])
  rw [hpull12, ← gsum_append] at hm_cs
  have hdeg_tot : ∀ v : Fin 6,
      degE es12 v + degE es02 v + degE es01 v + degE esIn v = 4 := fun v ↦ by
    have hp := degE_perm hperm v
    rw [degE_append, degE_append, degE_append] at hp
    linarith [hdeg v]
  have heval_pair : ∀ (r : Fin 3) (L : List (Fin 6 × Fin 6))
      (hhit : ∀ e ∈ L, (pairIdx e.1 = r ∧ pairIdx e.2 ≠ r) ∨ (pairIdx e.1 ≠ r ∧ pairIdx e.2 = r))
      (hd0 : degE esIn (pairV0 r) + degE L (pairV0 r) = 4)
      (hd1 : degE esIn (pairV1 r) + degE L (pairV1 r) = 4),
      gsum (fun w' ↦ (pairFactor F r esIn w') ^ 2) L (fun _ ↦ [])
        = sumUV (4 - degE esIn (pairV0 r)) (4 - degE esIn (pairV0 r))
            (fun u v ↦ (contrCw F (degE esIn (pairV0 r)) u v) ^ 2) [] [] := by
    intro r L hhit hd0 hd1
    have h1 : degE L (pairV0 r) = 4 - degE esIn (pairV0 r) := by omega
    have h2 : degE L (pairV1 r) = 4 - degE esIn (pairV0 r) := by
      have heq := degE_inPair_eq r esIn hin hin_lp; omega
    simp_rw [pairFactor_eq_contrCw F r esIn hin hin_lp]
    rw [gsum_pair_hit_once (fun u v ↦ (contrCw F (degE esIn (pairV0 r)) u v) ^ 2) r L hhit,
      h1, h2]
  have ⟨hz0_2, hz1_2⟩ := degE_eq_zero_of_disj hdisj01_2
  have ⟨hz0_0, hz1_0⟩ := degE_eq_zero_of_disj hdisj12_0
  have ⟨hz0_1, hz1_1⟩ := degE_eq_zero_of_disj hdisj02_1
  have e2 := heval_pair 2 (es12 ++ es02) hhit2
    (by rw [degE_append]; linarith [hdeg_tot (pairV0 2)])
    (by rw [degE_append]; linarith [hdeg_tot (pairV1 2)])
  have e0 := heval_pair 0 (es02 ++ es01) hhit0
    (by rw [degE_append]; linarith [hdeg_tot (pairV0 0)])
    (by rw [degE_append]; linarith [hdeg_tot (pairV1 0)])
  have e1 := heval_pair 1 (es12 ++ es01) hhit1
    (by rw [degE_append]; linarith [hdeg_tot (pairV0 1)])
    (by rw [degE_append]; linarith [hdeg_tot (pairV1 1)])
  have hnn2 := gsum_nonneg (fun w' ↦ sq_nonneg (P2 w')) (es12 ++ es02) (fun _ ↦ [])
  have hcomb := hcs_top.trans (mul_le_mul_of_nonneg_left hm_cs hnn2)
  dsimp only [P0, P1, P2, k0, k1, k2] at hcomb e0 e1 e2 ⊢
  rw [e2, e0, e1] at hcomb
  linarith

private lemma gval_six_le_of_pairMatchCert {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
    {π : Fin 6 → Fin 6} {es : List (Fin 6 × Fin 6)} {k0 k1 k2 : ℕ}
    (hc : pairMatchCert π es k0 k1 k2) :
    gval (gaussE d) F es ≤ pairBound F k0 * pairBound F k1 * pairBound F k2 := by
  have hE := gaussE_isGaussianExpectation d
  obtain ⟨hinj, hc_es, hc_es', hk0_eq, hk1_eq, hk2_eq, hk0, hk1, hk2⟩ := hc
  set es' := relabelSort π es
  rw [gval_full4 hE hF es hc_es.1, gsum_iso (phiC_permInv F) (phiC_relabel F) ⟨hinj, rfl⟩]
  have hsq := gsum_phiC_six_sq_le_three_pairs F es' hc_es'.1 hc_es'.2
  dsimp only at hsq
  rw [hk0_eq, hk1_eq, hk2_eq, sumUV_contrCw_sq_eq hF hk0, sumUV_contrCw_sq_eq hF hk1,
    sumUV_contrCw_sq_eq hF hk2] at hsq
  have hrhs_nn : 0 ≤ pairBound F k0 * pairBound F k1 * pairBound F k2 :=
    mul_nonneg (mul_nonneg (pairBound_nonneg F k0) (pairBound_nonneg F k1)) (pairBound_nonneg F k2)
  refine (le_abs_self _).trans ?_
  rw [← Real.sqrt_sq_eq_abs, ← Real.sqrt_sq hrhs_nn]
  exact Real.sqrt_le_sqrt (hsq.trans_eq (by ring))

private def lift2 (v : Fin 4) : Fin 6 := ⟨v.1 + 2, by omega⟩

private lemma gsum_lift2 {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (es4 : List (Fin 4 × Fin 4)) (w : Fin 6 → List (Fin d)) :
    gsum (phiC F) (es4.map fun e ↦ (lift2 e.1, lift2 e.2)) w
      = (cw F (w 0) * cw F (w 1)) * gsum (phiC F) es4 (fun v ↦ w (lift2 v)) := by
  induction es4 generalizing w with
  | nil =>
    simp only [List.map_nil, gsum_nil, phiC, Fin.prod_univ_six, Fin.prod_univ_four]
    change cw F (w 0) * cw F (w 1) * cw F (w 2) * cw F (w 3) * cw F (w 4) * cw F (w 5)
      = (cw F (w 0) * cw F (w 1)) * (cw F (w 2) * cw F (w 3) * cw F (w 4) * cw F (w 5))
    ring
  | cons e es4 ih =>
    simp only [List.map_cons, gsum_cons]
    have h0 : ∀ j, addE (lift2 e.1) (lift2 e.2) j w 0 = w 0 := fun j ↦ by
      have ha : (0 : Fin 6) ≠ lift2 e.1 := fun h ↦
        absurd (congrArg Fin.val h) (by simp [lift2])
      have hb : (0 : Fin 6) ≠ lift2 e.2 := fun h ↦
        absurd (congrArg Fin.val h) (by simp [lift2])
      simp [addE, ha, hb]
    have h1 : ∀ j, addE (lift2 e.1) (lift2 e.2) j w 1 = w 1 := fun j ↦ by
      have ha : (1 : Fin 6) ≠ lift2 e.1 := fun h ↦
        absurd (congrArg Fin.val h) (by simp [lift2])
      have hb : (1 : Fin 6) ≠ lift2 e.2 := fun h ↦
        absurd (congrArg Fin.val h) (by simp [lift2])
      simp [addE, ha, hb]
    have hsub : ∀ j, (fun v ↦ addE (lift2 e.1) (lift2 e.2) j w (lift2 v))
        = addE e.1 e.2 j (fun v ↦ w (lift2 v)) := fun j ↦ by
      funext v
      have hinj : ∀ a b : Fin 4, lift2 a = lift2 b ↔ a = b := fun a b ↦ by
        simp [lift2, Fin.ext_iff]
      simp only [addE, hinj]
    calc ∑ j, gsum (phiC F) (es4.map fun x ↦ (lift2 x.1, lift2 x.2))
            (addE (lift2 e.1) (lift2 e.2) j w)
        = ∑ j, (cw F (w 0) * cw F (w 1))
            * gsum (phiC F) es4 (addE e.1 e.2 j (fun v ↦ w (lift2 v))) :=
          Finset.sum_congr rfl fun j _ ↦ by rw [ih, h0 j, h1 j, hsub j]
      _ = (cw F (w 0) * cw F (w 1))
            * ∑ j, gsum (phiC F) es4 (addE e.1 e.2 j (fun v ↦ w (lift2 v))) :=
          (Finset.mul_sum _ _ _).symm

private lemma gval_lift2_eq {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
    {es6 : List (Fin 6 × Fin 6)} {es4 : List (Fin 4 × Fin 4)}
    (heq : es6 = [(0, 1), (0, 1), (0, 1), (0, 1)] ++ es4.map fun e ↦ (lift2 e.1, lift2 e.2))
    (hd6 : ∀ v : Fin 6, degE es6 v = 4) (hd4 : ∀ v : Fin 4, degE es4 v = 4) :
    gval (gaussE d) F es6 = 24 * gaussE d (F ^ 2) * gval (gaussE d) F es4 := by
  have hE := gaussE_isGaussianExpectation d
  rw [gval_full4 hE hF es6 hd6, gval_full4 hE hF es4 hd4, heq, gsum_append]
  simp_rw [gsum_lift2 F es4]
  have hn := normSqList_four_eq hE hF
  simp only [normSqList_succ, normSqList_zero] at hn
  simp only [gsum_cons, gsum_nil]
  have hleaf : ∀ a₁ a₂ a₃ a₄ : Fin d,
      (cw F (addE (0 : Fin 6) 1 a₄ (addE 0 1 a₃ (addE 0 1 a₂ (addE 0 1 a₁ fun _ ↦ []))) 0)
        * cw F (addE (0 : Fin 6) 1 a₄ (addE 0 1 a₃ (addE 0 1 a₂ (addE 0 1 a₁ fun _ ↦ []))) 1))
        * gsum (phiC F) es4 (fun v ↦
            addE (0 : Fin 6) 1 a₄ (addE 0 1 a₃ (addE 0 1 a₂ (addE 0 1 a₁ fun _ ↦ []))) (lift2 v))
      = (cw F [a₄, a₃, a₂, a₁]) ^ 2 * gsum (phiC F) es4 (fun _ ↦ []) := by
    intro a₁ a₂ a₃ a₄
    have hw0 : addE (0 : Fin 6) 1 a₄ (addE 0 1 a₃ (addE 0 1 a₂ (addE 0 1 a₁ fun _ ↦ []))) 0
        = [a₄, a₃, a₂, a₁] := rfl
    have hw1 : addE (0 : Fin 6) 1 a₄ (addE 0 1 a₃ (addE 0 1 a₂ (addE 0 1 a₁ fun _ ↦ []))) 1
        = [a₄, a₃, a₂, a₁] := rfl
    have hwL : (fun v ↦ addE (0 : Fin 6) 1 a₄
        (addE 0 1 a₃ (addE 0 1 a₂ (addE 0 1 a₁ fun _ ↦ []))) (lift2 v)) = (fun _ ↦ []) := by
      funext v; rcases v with ⟨v, hv⟩; interval_cases v <;> rfl
    rw [hw0, hw1, hwL, sq]
  simp_rw [hleaf, ← Finset.sum_mul, hn]

private def wg4_3_0 : List (Fin 3 × Fin 3) := []
private def wg4_3_1 : List (Fin 3 × Fin 3) := [(0, 1)]
private def wg4_3_2 : List (Fin 3 × Fin 3) := [(0, 1), (0, 1)]
private def wg4_3_3 : List (Fin 3 × Fin 3) := [(0, 1), (0, 2)]
private def wg4_3_4 : List (Fin 3 × Fin 3) := [(0, 1), (0, 1), (0, 1)]
private def wg4_3_5 : List (Fin 3 × Fin 3) := [(0, 1), (0, 1), (0, 2)]
private def wg4_3_6 : List (Fin 3 × Fin 3) := [(0, 1), (0, 1), (0, 1), (0, 1)]
private def wg4_3_7 : List (Fin 3 × Fin 3) := [(0, 1), (0, 1), (0, 1), (0, 2)]
private def wg4_3_8 : List (Fin 3 × Fin 3) := [(0, 1), (0, 1), (0, 2), (0, 2)]
private def wg4_3_9 : List (Fin 3 × Fin 3) := [(0, 1), (0, 1), (0, 1), (0, 2), (1, 2)]
private def wg4_3_10 : List (Fin 3 × Fin 3) := [(0, 1), (0, 1), (0, 2), (0, 2), (1, 2)]
private def wg4_3_11 : List (Fin 3 × Fin 3) := [(0, 1), (0, 1), (0, 2), (0, 2), (1, 2), (1, 2)]

section wg4_3_sec
attribute [local irreducible] gval
variable {ι : Type*} [Fintype ι] [DecidableEq ι] {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ}
  (hE : IsGaussianExpectation E) {F : MvPolynomial ι ℝ} (hF : Chaos4 F)
include hE hF

private lemma wg4_3_moment : E (F ^ 3) = (1 / 8 : ℝ) * gval E F wg4_3_11 := by
  rw [← gval_empty E F (N := 3)]
  change gval E F wg4_3_0 = _
  have h0 : ((4 : ℕ) : ℝ) * gval E F wg4_3_0 = _ :=
    gval_step_cert4 hE hF (v₀ := 2)
      (succ := [(0, ![0, 2, 1], wg4_3_1), (1, ![2, 0, 1], wg4_3_1)]) (by decide +kernel)
  have h1 : ((3 : ℕ) : ℝ) * gval E F wg4_3_1 = _ :=
    gval_step_cert4 hE hF (v₀ := 1)
      (succ := [(0, ![0, 1, 2], wg4_3_2), (2, ![1, 0, 2], wg4_3_3)]) (by decide +kernel)
  have h2 : ((2 : ℕ) : ℝ) * gval E F wg4_3_2 = _ :=
    gval_step_cert4 hE hF (v₀ := 1)
      (succ := [(0, ![0, 1, 2], wg4_3_4), (2, ![1, 0, 2], wg4_3_5)]) (by decide +kernel)
  have h3 : ((2 : ℕ) : ℝ) * gval E F wg4_3_3 = _ :=
    gval_step_cert4 hE hF (v₀ := 0)
      (succ := [(1, ![0, 1, 2], wg4_3_5), (2, ![0, 2, 1], wg4_3_5)]) (by decide +kernel)
  have h4 : ((1 : ℕ) : ℝ) * gval E F wg4_3_4 = _ :=
    gval_step_cert4 hE hF (v₀ := 1)
      (succ := [(0, ![0, 1, 2], wg4_3_6), (2, ![1, 0, 2], wg4_3_7)]) (by decide +kernel)
  have h5 : ((1 : ℕ) : ℝ) * gval E F wg4_3_5 = _ :=
    gval_step_cert4 hE hF (v₀ := 0)
      (succ := [(1, ![0, 1, 2], wg4_3_7), (2, ![0, 1, 2], wg4_3_8)]) (by decide +kernel)
  have h6 : ((4 : ℕ) : ℝ) * gval E F wg4_3_6 = _ :=
    gval_step_cert4 hE hF (v₀ := 2) (succ := []) (by decide +kernel)
  have h7 : ((1 : ℕ) : ℝ) * gval E F wg4_3_7 = _ :=
    gval_step_cert4 hE hF (v₀ := 1) (succ := [(2, ![0, 1, 2], wg4_3_9)]) (by decide +kernel)
  have h8 : ((2 : ℕ) : ℝ) * gval E F wg4_3_8 = _ :=
    gval_step_cert4 hE hF (v₀ := 2) (succ := [(1, ![0, 1, 2], wg4_3_10)]) (by decide +kernel)
  have h9 : ((2 : ℕ) : ℝ) * gval E F wg4_3_9 = _ :=
    gval_step_cert4 hE hF (v₀ := 2) (succ := []) (by decide +kernel)
  have h10 : ((1 : ℕ) : ℝ) * gval E F wg4_3_10 = _ :=
    gval_step_cert4 hE hF (v₀ := 2) (succ := [(1, ![0, 1, 2], wg4_3_11)]) (by decide +kernel)
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,
    Nat.cast_ofNat, Nat.cast_one] at *
  linear_combination (1 / 4 : ℝ) * h0 + (1 / 6 : ℝ) * h1 + (1 / 12 : ℝ) * h2 + (1 / 12 : ℝ) * h3
      + (1 / 12 : ℝ) * h4 + (1 / 4 : ℝ) * h5 + (1 / 48 : ℝ) * h6 + (1 / 3 : ℝ) * h7
      + (1 / 8 : ℝ) * h8 + (1 / 6 : ℝ) * h9 + (1 / 8 : ℝ) * h10
end wg4_3_sec

private def lift3L (v : Fin 3) : Fin 6 := ⟨v.1, by omega⟩
private def lift3R (v : Fin 3) : Fin 6 := ⟨v.1 + 3, by omega⟩

private lemma gsum_lift3R {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (es3 : List (Fin 3 × Fin 3)) (w : Fin 6 → List (Fin d)) :
    gsum (phiC F) (es3.map fun e ↦ (lift3R e.1, lift3R e.2)) w
      = (cw F (w 0) * cw F (w 1) * cw F (w 2))
        * gsum (phiC F) es3 (fun v ↦ w (lift3R v)) := by
  induction es3 generalizing w with
  | nil =>
    simp only [List.map_nil, gsum_nil, phiC, Fin.prod_univ_six, Fin.prod_univ_three]
    change cw F (w 0) * cw F (w 1) * cw F (w 2) * cw F (w 3) * cw F (w 4) * cw F (w 5)
      = (cw F (w 0) * cw F (w 1) * cw F (w 2)) * (cw F (w 3) * cw F (w 4) * cw F (w 5))
    ring
  | cons e es3 ih =>
    simp only [List.map_cons, gsum_cons]
    have h0 : ∀ j, addE (lift3R e.1) (lift3R e.2) j w 0 = w 0 := fun j ↦ by
      have ha : (0 : Fin 6) ≠ lift3R e.1 := fun h ↦
        absurd (congrArg Fin.val h) (by simp [lift3R])
      have hb : (0 : Fin 6) ≠ lift3R e.2 := fun h ↦
        absurd (congrArg Fin.val h) (by simp [lift3R])
      simp [addE, ha, hb]
    have h1 : ∀ j, addE (lift3R e.1) (lift3R e.2) j w 1 = w 1 := fun j ↦ by
      have ha : (1 : Fin 6) ≠ lift3R e.1 := fun h ↦
        absurd (congrArg Fin.val h) (by simp [lift3R])
      have hb : (1 : Fin 6) ≠ lift3R e.2 := fun h ↦
        absurd (congrArg Fin.val h) (by simp [lift3R])
      simp [addE, ha, hb]
    have h2 : ∀ j, addE (lift3R e.1) (lift3R e.2) j w 2 = w 2 := fun j ↦ by
      have ha : (2 : Fin 6) ≠ lift3R e.1 := fun h ↦
        absurd (congrArg Fin.val h) (by simp [lift3R])
      have hb : (2 : Fin 6) ≠ lift3R e.2 := fun h ↦
        absurd (congrArg Fin.val h) (by simp [lift3R])
      simp [addE, ha, hb]
    have hsub : ∀ j, (fun v ↦ addE (lift3R e.1) (lift3R e.2) j w (lift3R v))
        = addE e.1 e.2 j (fun v ↦ w (lift3R v)) := fun j ↦ by
      funext v
      have hinj : ∀ a b : Fin 3, lift3R a = lift3R b ↔ a = b := fun a b ↦ by
        simp [lift3R, Fin.ext_iff]
      simp only [addE, hinj]
    calc ∑ j, gsum (phiC F) (es3.map fun x ↦ (lift3R x.1, lift3R x.2))
            (addE (lift3R e.1) (lift3R e.2) j w)
        = ∑ j, (cw F (w 0) * cw F (w 1) * cw F (w 2))
            * gsum (phiC F) es3 (addE e.1 e.2 j (fun v ↦ w (lift3R v))) :=
          Finset.sum_congr rfl fun j _ ↦ by rw [ih, h0 j, h1 j, h2 j, hsub j]
      _ = (cw F (w 0) * cw F (w 1) * cw F (w 2))
            * ∑ j, gsum (phiC F) es3 (addE e.1 e.2 j (fun v ↦ w (lift3R v))) :=
          (Finset.mul_sum _ _ _).symm

private lemma gsum_lift3L {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (es3 : List (Fin 3 × Fin 3)) (w : Fin 6 → List (Fin d))
    (hwR : ∀ v : Fin 3, w (lift3R v) = []) :
    gsum (fun w' ↦ (cw F (w' 0) * cw F (w' 1) * cw F (w' 2))
        * gsum (phiC F) wg4_3_11 (fun v ↦ w' (lift3R v)))
      (es3.map fun e ↦ (lift3L e.1, lift3L e.2)) w
      = gsum (phiC F) es3 (fun v ↦ w (lift3L v)) * gsum (phiC F) wg4_3_11 (fun _ ↦ []) := by
  induction es3 generalizing w with
  | nil =>
    have hfun : (fun v ↦ w (lift3R v)) = (fun _ ↦ []) := funext hwR
    simp only [List.map_nil, gsum_nil, hfun, phiC, Fin.prod_univ_three]
    rfl
  | cons e es3 ih =>
    simp only [List.map_cons, gsum_cons]
    have hwR' : ∀ j (v : Fin 3), addE (lift3L e.1) (lift3L e.2) j w (lift3R v) = [] := by
      intro j v
      have ha : lift3R v ≠ lift3L e.1 := fun h ↦ by
        have := congrArg Fin.val h; simp [lift3R, lift3L] at this; omega
      have hb : lift3R v ≠ lift3L e.2 := fun h ↦ by
        have := congrArg Fin.val h; simp [lift3R, lift3L] at this; omega
      simp [addE, ha, hb, hwR v]
    have hsub : ∀ j, (fun v ↦ addE (lift3L e.1) (lift3L e.2) j w (lift3L v))
        = addE e.1 e.2 j (fun v ↦ w (lift3L v)) := fun j ↦ by
      funext v
      have hinj : ∀ a b : Fin 3, lift3L a = lift3L b ↔ a = b := fun a b ↦ by
        simp [lift3L, Fin.ext_iff]
      simp only [addE, hinj]
    calc ∑ j, gsum (fun w' ↦ (cw F (w' 0) * cw F (w' 1) * cw F (w' 2))
              * gsum (phiC F) wg4_3_11 (fun v ↦ w' (lift3R v)))
            (es3.map fun x ↦ (lift3L x.1, lift3L x.2)) (addE (lift3L e.1) (lift3L e.2) j w)
        = ∑ j, gsum (phiC F) es3 (addE e.1 e.2 j (fun v ↦ w (lift3L v)))
            * gsum (phiC F) wg4_3_11 (fun _ ↦ []) :=
          Finset.sum_congr rfl fun j _ ↦ by rw [ih _ (hwR' j), hsub j]
      _ = (∑ j, gsum (phiC F) es3 (addE e.1 e.2 j (fun v ↦ w (lift3L v))))
            * gsum (phiC F) wg4_3_11 (fun _ ↦ []) := (Finset.sum_mul _ _ _).symm

private lemma gval_wg4_6_307_eq {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) :
    gval (gaussE d) F wg4_6_307 = 64 * (gaussE d (F ^ 3)) ^ 2 := by
  have hE := gaussE_isGaussianExpectation d
  have hm3 := wg4_3_moment hE hF
  rw [gval_full4 hE hF wg4_3_11 (by decide)] at hm3
  rw [gval_full4 hE hF wg4_6_307 (by decide)]
  have hsplit : wg4_6_307 = (wg4_3_11.map fun e ↦ (lift3L e.1, lift3L e.2))
      ++ (wg4_3_11.map fun e ↦ (lift3R e.1, lift3R e.2)) := by decide +kernel
  rw [hsplit, gsum_append]
  simp_rw [gsum_lift3R F wg4_3_11]
  rw [gsum_lift3L F wg4_3_11 (fun _ ↦ []) (fun _ ↦ rfl)]
  change gsum (phiC F) wg4_3_11 (fun _ ↦ []) * gsum (phiC F) wg4_3_11 (fun _ ↦ []) = _
  rw [hm3]; ring

private lemma disconnected_six_eq {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
    (hunit : gaussE d (F ^ 2) = 1) :
    (5 / 4608 : ℝ) * gval (gaussE d) F wg4_6_296
      + (5 / 48 : ℝ) * gval (gaussE d) F wg4_6_297
      + (15 / 128 : ℝ) * gval (gaussE d) F wg4_6_298
      + (15 / 32 : ℝ) * gval (gaussE d) F wg4_6_299
      + (5 / 32 : ℝ) * gval (gaussE d) F wg4_6_307
      = 15 + 15 * sParam F + 10 * (gaussE d (F ^ 3)) ^ 2 := by
  have e296 := gval_lift2_eq hF (es6 := wg4_6_296) (es4 := wg4_4_30) (by decide +kernel)
    (by decide) (by decide)
  have e297 := gval_lift2_eq hF (es6 := wg4_6_297) (es4 := wg4_4_31) (by decide +kernel)
    (by decide) (by decide)
  have e298 := gval_lift2_eq hF (es6 := wg4_6_298) (es4 := wg4_4_32) (by decide +kernel)
    (by decide) (by decide)
  have e299 := gval_lift2_eq hF (es6 := wg4_6_299) (es4 := wg4_4_33) (by decide +kernel)
    (by decide) (by decide)
  have e307 := gval_wg4_6_307_eq hF
  rw [gval_wg4_4_30_eq hF, hunit] at e296
  rw [gval_wg4_4_31_eq hF, hunit] at e297
  rw [gval_wg4_4_32_eq hF, hunit] at e298
  rw [gval_wg4_4_33_eq hF, hunit] at e299
  have hs : sParam F = 96 * invH3 F + 108 * invH2 F + 432 * invH1 F := by
    have h4 := hF.fourth_cumulant_eq_invH
    rw [hunit] at h4
    unfold sParam; linarith
  linarith

private lemma pairBound_prod_eq {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) :
    pairBound F 3 * pairBound F 3 * pairBound F 3 = n3Param F * √(n3Param F) ∧
    pairBound F 1 * pairBound F 1 * pairBound F 1 = n3Param F * √(n3Param F) ∧
    pairBound F 3 * pairBound F 1 * pairBound F 1 = n3Param F * √(n3Param F) ∧
    pairBound F 3 * pairBound F 2 * pairBound F 3 = n3Param F * √(n2Param F) ∧
    pairBound F 3 * pairBound F 1 * pairBound F 2 = n3Param F * √(n2Param F) ∧
    pairBound F 2 * pairBound F 1 * pairBound F 1 = n3Param F * √(n2Param F) ∧
    pairBound F 3 * pairBound F 2 * pairBound F 2 = √(n3Param F) * n2Param F ∧
    pairBound F 2 * pairBound F 1 * pairBound F 2 = √(n3Param F) * n2Param F ∧
    pairBound F 2 * pairBound F 2 * pairBound F 2 = n2Param F * √(n2Param F) := by
  have h3 : √(n3Param F) * √(n3Param F) = n3Param F := Real.mul_self_sqrt hF.n3Param_nonneg
  have h2 : √(n2Param F) * √(n2Param F) = n2Param F := Real.mul_self_sqrt hF.n2Param_nonneg
  simp only [pairBound, ↓reduceIte, show ¬(1 = 2) by decide, show ¬(3 = 2) by decide]
  exact ⟨by linear_combination √(n3Param F) * h3, by linear_combination √(n3Param F) * h3,
    by linear_combination √(n3Param F) * h3, by linear_combination √(n2Param F) * h3,
    by linear_combination √(n2Param F) * h3, by linear_combination √(n2Param F) * h3,
    by linear_combination √(n3Param F) * h2, by linear_combination √(n3Param F) * h2,
    by linear_combination √(n2Param F) * h2⟩

/-- **Connected sixth-cumulant bound (`cell` matching: `140/9, 165/2, 1395/8, 795/16`)**. -/
theorem Chaos4.sixth_cumulant_le_cell {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
    (hunit : gaussE d (F ^ 2) = 1) :
    gaussE d (F ^ 6) - 15 - 15 * sParam F - 10 * (gaussE d (F ^ 3)) ^ 2
      ≤ (140 / 9 : ℝ) * n3Param F * √(n3Param F)
        + (165 / 2 : ℝ) * n3Param F * √(n2Param F)
        + (1395 / 8 : ℝ) * √(n3Param F) * n2Param F
        + (795 / 16 : ℝ) * n2Param F * √(n2Param F) := by
  have hm6 := wg4_6_moment (gaussE_isGaussianExpectation d) hF
  have hdisc := disconnected_six_eq hF hunit
  obtain ⟨p333, p111, _, p323, p312, p211, p322, p212, p222⟩ := pairBound_prod_eq hF
  have b300 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 3, 4, 5])
    (es := wg4_6_300) (k0 := 3) (k1 := 2) (k2 := 3) (by decide +kernel)
  have b301 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 3, 4, 5])
    (es := wg4_6_301) (k0 := 3) (k1 := 1) (k2 := 2) (by decide +kernel)
  have b302 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 3, 4, 5])
    (es := wg4_6_302) (k0 := 3) (k1 := 2) (k2 := 3) (by decide +kernel)
  have b303 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 4, 3, 5])
    (es := wg4_6_303) (k0 := 3) (k1 := 2) (k2 := 2) (by decide +kernel)
  have b304 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 3, 4, 5])
    (es := wg4_6_304) (k0 := 3) (k1 := 1) (k2 := 2) (by decide +kernel)
  have b305 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 4, 3, 5])
    (es := wg4_6_305) (k0 := 3) (k1 := 3) (k2 := 3) (by decide +kernel)
  have b306 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 4, 3, 5])
    (es := wg4_6_306) (k0 := 3) (k1 := 2) (k2 := 2) (by decide +kernel)
  have b308 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 4, 3, 5])
    (es := wg4_6_308) (k0 := 2) (k1 := 1) (k2 := 2) (by decide +kernel)
  have b309 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 4, 3, 5])
    (es := wg4_6_309) (k0 := 2) (k1 := 2) (k2 := 2) (by decide +kernel)
  have b310 := gval_six_le_of_pairMatchCert hF (π := ![0, 2, 1, 3, 4, 5])
    (es := wg4_6_310) (k0 := 2) (k1 := 2) (k2 := 2) (by decide +kernel)
  have b311 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 3, 4, 5])
    (es := wg4_6_311) (k0 := 2) (k1 := 1) (k2 := 2) (by decide +kernel)
  have b312 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 3, 4, 5])
    (es := wg4_6_312) (k0 := 2) (k1 := 1) (k2 := 2) (by decide +kernel)
  have b313 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 4, 3, 5])
    (es := wg4_6_313) (k0 := 2) (k1 := 1) (k2 := 1) (by decide +kernel)
  have b314 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 3, 4, 5])
    (es := wg4_6_314) (k0 := 2) (k1 := 1) (k2 := 2) (by decide +kernel)
  have b315 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 4, 5, 3])
    (es := wg4_6_315) (k0 := 2) (k1 := 2) (k2 := 2) (by decide +kernel)
  have b316 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 4, 3, 5])
    (es := wg4_6_316) (k0 := 2) (k1 := 2) (k2 := 2) (by decide +kernel)
  have b317 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 3, 4, 5])
    (es := wg4_6_317) (k0 := 2) (k1 := 1) (k2 := 1) (by decide +kernel)
  have b318 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 4, 3, 5])
    (es := wg4_6_318) (k0 := 2) (k1 := 2) (k2 := 2) (by decide +kernel)
  have b319 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 4, 3, 5])
    (es := wg4_6_319) (k0 := 1) (k1 := 1) (k2 := 1) (by decide +kernel)
  rw [p323] at b300 b302
  rw [p312] at b301 b304
  rw [p322] at b303 b306
  rw [p333] at b305
  rw [p212] at b308 b311 b312 b314
  rw [p222] at b309 b310 b315 b316 b318
  rw [p211] at b313 b317
  rw [p111] at b319
  linarith

/-- **Near-Gaussian sixth-cumulant bound (`max-{1,3}` matching: `3835/18, 365/4, 135/8, 15/16`)**.
Slashes the `N₂^{3/2}` coefficient by `53 ×` (`795/16 → 15/16`) near `a₁ = 0`. -/
theorem Chaos4.sixth_cumulant_le_neargauss {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
    (hunit : gaussE d (F ^ 2) = 1) :
    gaussE d (F ^ 6) - 15 - 15 * sParam F - 10 * (gaussE d (F ^ 3)) ^ 2
      ≤ (3835 / 18 : ℝ) * n3Param F * √(n3Param F)
        + (365 / 4 : ℝ) * n3Param F * √(n2Param F)
        + (135 / 8 : ℝ) * √(n3Param F) * n2Param F
        + (15 / 16 : ℝ) * n2Param F * √(n2Param F) := by
  have hm6 := wg4_6_moment (gaussE_isGaussianExpectation d) hF
  have hdisc := disconnected_six_eq hF hunit
  obtain ⟨p333, p111, p311, p323, p312, p211, _, p212, p222⟩ := pairBound_prod_eq hF
  have b300 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 3, 4, 5])
    (es := wg4_6_300) (k0 := 3) (k1 := 2) (k2 := 3) (by decide +kernel)
  have b301 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 3, 4, 5])
    (es := wg4_6_301) (k0 := 3) (k1 := 1) (k2 := 2) (by decide +kernel)
  have b302 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 4, 3, 5])
    (es := wg4_6_302) (k0 := 3) (k1 := 1) (k2 := 1) (by decide +kernel)
  have b303 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 3, 4, 5])
    (es := wg4_6_303) (k0 := 3) (k1 := 1) (k2 := 2) (by decide +kernel)
  have b304 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 4, 3, 5])
    (es := wg4_6_304) (k0 := 3) (k1 := 1) (k2 := 1) (by decide +kernel)
  have b305 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 4, 3, 5])
    (es := wg4_6_305) (k0 := 3) (k1 := 3) (k2 := 3) (by decide +kernel)
  have b306 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 4, 5, 3])
    (es := wg4_6_306) (k0 := 3) (k1 := 1) (k2 := 1) (by decide +kernel)
  have b308 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 4, 3, 5])
    (es := wg4_6_308) (k0 := 2) (k1 := 1) (k2 := 2) (by decide +kernel)
  have b309 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 4, 3, 5])
    (es := wg4_6_309) (k0 := 2) (k1 := 2) (k2 := 2) (by decide +kernel)
  have b310 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 4, 3, 5])
    (es := wg4_6_310) (k0 := 2) (k1 := 1) (k2 := 1) (by decide +kernel)
  have b311 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 3, 4, 5])
    (es := wg4_6_311) (k0 := 2) (k1 := 1) (k2 := 2) (by decide +kernel)
  have b312 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 4, 5, 3])
    (es := wg4_6_312) (k0 := 2) (k1 := 1) (k2 := 1) (by decide +kernel)
  have b313 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 4, 3, 5])
    (es := wg4_6_313) (k0 := 2) (k1 := 1) (k2 := 1) (by decide +kernel)
  have b314 := gval_six_le_of_pairMatchCert hF (π := ![0, 2, 1, 4, 3, 5])
    (es := wg4_6_314) (k0 := 1) (k1 := 1) (k2 := 1) (by decide +kernel)
  have b315 := gval_six_le_of_pairMatchCert hF (π := ![0, 2, 1, 4, 3, 5])
    (es := wg4_6_315) (k0 := 1) (k1 := 1) (k2 := 1) (by decide +kernel)
  have b316 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 3, 4, 5])
    (es := wg4_6_316) (k0 := 2) (k1 := 1) (k2 := 1) (by decide +kernel)
  have b317 := gval_six_le_of_pairMatchCert hF (π := ![0, 2, 1, 4, 3, 5])
    (es := wg4_6_317) (k0 := 1) (k1 := 1) (k2 := 1) (by decide +kernel)
  have b318 := gval_six_le_of_pairMatchCert hF (π := ![0, 2, 1, 4, 5, 3])
    (es := wg4_6_318) (k0 := 1) (k1 := 1) (k2 := 1) (by decide +kernel)
  have b319 := gval_six_le_of_pairMatchCert hF (π := ![0, 1, 2, 4, 3, 5])
    (es := wg4_6_319) (k0 := 1) (k1 := 1) (k2 := 1) (by decide +kernel)
  rw [p323] at b300
  rw [p312] at b301 b303
  rw [p311] at b302 b304 b306
  rw [p333] at b305
  rw [p212] at b308 b311
  rw [p222] at b309
  rw [p211] at b310 b312 b313 b316
  rw [p111] at b314 b315 b317 b318 b319
  linarith

end sixth_cumulant

end

end Chaos.Fourth
