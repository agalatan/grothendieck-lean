import Grothe.Lower.Basic
import Grothe.Lower.RowDataTypes
import Grothe.LowerAnalytic.Rows

/-!
# Scalar rows for the low-amplitude estimate

Each certified row gives `V ≤ t² − 2ℓt + C − ε‖Qh + (β/ε)v‖²` with
`C = 2β²/ε + cap + capPad` (`Row.env`, `rowOf_of_shared`). The mass estimate gives
a row of the same form at every tangent point `m` by adding `(t − m)² / 2`
(`rowOf_massTangent`). The low-amplitude proof uses the retained square.
-/

namespace Grothe.Lower

open LowerAnalytic

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- A scalar row `(ℓ, β, C)`. -/
structure EnvRow where
  ell : ℚ
  beta : ℚ
  C : ℚ

/-- The scalar row of a certified row: `C = 2β²/ε + cap + capPad`. -/
def Row.env (r : Row) : EnvRow := ⟨r.ell, r.beta, 2 * r.beta ^ 2 / ε + r.cap + capPad⟩

/-- The tangent at `m` of the mass row `λ = 1/2` with the bound `S`: the scalar row `(λm, 0, λ + S + λm²)`. -/
def massTangent (S m : ℚ) : EnvRow := ⟨m / 2, 0, 1 / 2 + S + m ^ 2 / 2⟩

/-- The retained-square inequality of a scalar row at `ε`. -/
def RowOf (row : EnvRow) (V t : ℝ) (Qh v : E) : Prop :=
  RowHolds (ε : ℝ) row.ell row.beta row.C V t Qh v

/-- **The mass row as scalar rows**: `V ≤ (1 − λ)t² + λ + S − ε‖Qh‖²` with `λ = 1/2` gives the scalar row
`(λm, 0, λ + S + λm²)` for every `m`. -/
lemma rowOf_massTangent {S : ℚ} {V t : ℝ} {Qh : E}
    (h : V ≤ (1 - 1 / 2) * t ^ 2 + 1 / 2 + (S : ℝ) - (ε : ℝ) * ‖Qh‖ ^ 2) (m : ℚ) (v : E) :
    RowOf (massTangent S m) V t Qh v := by
  unfold RowOf RowHolds massTangent
  simp only [Rat.cast_zero, zero_div, zero_smul, add_zero, Rat.cast_add, Rat.cast_div, Rat.cast_pow,
    Rat.cast_one, Rat.cast_ofNat]
  nlinarith [sq_nonneg (t - m)]

end Grothe.Lower
