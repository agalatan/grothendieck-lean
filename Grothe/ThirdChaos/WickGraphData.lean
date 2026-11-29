import Grothe.ThirdChaos.WickGraph

/-!
# The second, fourth and sixth moments of a cubic chaos as multigraph sums

Kernel-verified edge-step certificates (`gval_step_cert`) for the Gaussian
moments `E F²`, `E F⁴`, `E F⁶` of a cubic chaos, ending in the closed (cubic) multigraphs.
Each partial graph is stored in a canonical form (normalised sorted edge list).
-/

namespace Grothe.ThirdChaos

noncomputable section

/-- A partial graph on 2 vertices. -/
def wg2_0 : List (Fin 2 × Fin 2) := []

/-- A partial graph on 2 vertices. -/
def wg2_1 : List (Fin 2 × Fin 2) := [(0, 1)]

/-- A partial graph on 2 vertices. -/
def wg2_2 : List (Fin 2 × Fin 2) := [(0, 1), (0, 1)]

/-- A partial graph on 2 vertices. -/
def wg2_3 : List (Fin 2 × Fin 2) := [(0, 1), (0, 1), (0, 1)]

/-- A partial graph on 4 vertices. -/
def wg4_0 : List (Fin 4 × Fin 4) := []

/-- A partial graph on 4 vertices. -/
def wg4_1 : List (Fin 4 × Fin 4) := [(0, 1)]

/-- A partial graph on 4 vertices. -/
def wg4_2 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1)]

/-- A partial graph on 4 vertices. -/
def wg4_3 : List (Fin 4 × Fin 4) := [(0, 1), (0, 2)]

/-- A partial graph on 4 vertices. -/
def wg4_4 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1), (0, 1)]

/-- A partial graph on 4 vertices. -/
def wg4_5 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1), (0, 2)]

/-- A partial graph on 4 vertices. -/
def wg4_6 : List (Fin 4 × Fin 4) := [(0, 1), (0, 2), (0, 3)]

/-- A partial graph on 4 vertices. -/
def wg4_7 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1), (0, 1), (2, 3)]

/-- A partial graph on 4 vertices. -/
def wg4_8 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1), (0, 2), (1, 2)]

/-- A partial graph on 4 vertices. -/
def wg4_9 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1), (0, 2), (1, 3)]

/-- A partial graph on 4 vertices. -/
def wg4_10 : List (Fin 4 × Fin 4) := [(0, 1), (0, 2), (0, 3), (1, 2)]

/-- A partial graph on 4 vertices. -/
def wg4_11 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1), (0, 1), (2, 3), (2, 3)]

/-- A partial graph on 4 vertices. -/
def wg4_12 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1), (0, 2), (1, 2), (2, 3)]

/-- A partial graph on 4 vertices. -/
def wg4_13 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1), (0, 2), (1, 3), (2, 3)]

/-- A partial graph on 4 vertices. -/
def wg4_14 : List (Fin 4 × Fin 4) := [(0, 1), (0, 2), (0, 3), (1, 2), (1, 3)]

/-- A partial graph on 4 vertices. -/
def wg4_15 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1), (0, 1), (2, 3), (2, 3), (2, 3)]

/-- A partial graph on 4 vertices. -/
def wg4_16 : List (Fin 4 × Fin 4) := [(0, 1), (0, 1), (0, 2), (1, 3), (2, 3), (2, 3)]

/-- A partial graph on 4 vertices. -/
def wg4_17 : List (Fin 4 × Fin 4) := [(0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]

/-- A partial graph on 6 vertices. -/
def wg6_0 : List (Fin 6 × Fin 6) := []

/-- A partial graph on 6 vertices. -/
def wg6_1 : List (Fin 6 × Fin 6) := [(0, 1)]

/-- A partial graph on 6 vertices. -/
def wg6_2 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1)]

/-- A partial graph on 6 vertices. -/
def wg6_3 : List (Fin 6 × Fin 6) := [(0, 1), (0, 2)]

/-- A partial graph on 6 vertices. -/
def wg6_4 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 1)]

/-- A partial graph on 6 vertices. -/
def wg6_5 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 2)]

/-- A partial graph on 6 vertices. -/
def wg6_6 : List (Fin 6 × Fin 6) := [(0, 1), (0, 2), (0, 3)]

/-- A partial graph on 6 vertices. -/
def wg6_7 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 1), (2, 3)]

/-- A partial graph on 6 vertices. -/
def wg6_8 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 2), (1, 2)]

/-- A partial graph on 6 vertices. -/
def wg6_9 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 2), (1, 3)]

/-- A partial graph on 6 vertices. -/
def wg6_10 : List (Fin 6 × Fin 6) := [(0, 1), (0, 2), (0, 3), (1, 2)]

/-- A partial graph on 6 vertices. -/
def wg6_11 : List (Fin 6 × Fin 6) := [(0, 1), (0, 2), (0, 3), (1, 4)]

/-- A partial graph on 6 vertices. -/
def wg6_12 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 1), (2, 3), (2, 3)]

/-- A partial graph on 6 vertices. -/
def wg6_13 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 1), (2, 3), (2, 4)]

/-- A partial graph on 6 vertices. -/
def wg6_14 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 2), (1, 2), (2, 3)]

/-- A partial graph on 6 vertices. -/
def wg6_15 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 2), (1, 3), (2, 3)]

/-- A partial graph on 6 vertices. -/
def wg6_16 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 2), (1, 3), (2, 4)]

/-- A partial graph on 6 vertices. -/
def wg6_17 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 2), (2, 3), (2, 4)]

/-- A partial graph on 6 vertices. -/
def wg6_18 : List (Fin 6 × Fin 6) := [(0, 1), (0, 2), (0, 3), (1, 2), (1, 3)]

/-- A partial graph on 6 vertices. -/
def wg6_19 : List (Fin 6 × Fin 6) := [(0, 1), (0, 2), (0, 3), (1, 2), (1, 4)]

/-- A partial graph on 6 vertices. -/
def wg6_20 : List (Fin 6 × Fin 6) := [(0, 1), (0, 2), (0, 3), (1, 4), (1, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_21 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 1), (2, 3), (2, 3), (2, 3)]

/-- A partial graph on 6 vertices. -/
def wg6_22 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 1), (2, 3), (2, 3), (2, 4)]

/-- A partial graph on 6 vertices. -/
def wg6_23 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 1), (2, 3), (2, 4), (2, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_24 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 2), (1, 2), (2, 3), (3, 4)]

/-- A partial graph on 6 vertices. -/
def wg6_25 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 2), (1, 3), (2, 3), (2, 3)]

/-- A partial graph on 6 vertices. -/
def wg6_26 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 2), (1, 3), (2, 3), (2, 4)]

/-- A partial graph on 6 vertices. -/
def wg6_27 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 2), (1, 3), (2, 4), (2, 4)]

/-- A partial graph on 6 vertices. -/
def wg6_28 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 2), (1, 3), (2, 4), (2, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_29 : List (Fin 6 × Fin 6) := [(0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]

/-- A partial graph on 6 vertices. -/
def wg6_30 : List (Fin 6 × Fin 6) := [(0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 4)]

/-- A partial graph on 6 vertices. -/
def wg6_31 : List (Fin 6 × Fin 6) := [(0, 1), (0, 2), (0, 3), (1, 2), (1, 4), (2, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_32 : List (Fin 6 × Fin 6) := [(0, 1), (0, 2), (0, 3), (1, 2), (3, 4), (3, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_33 : List (Fin 6 × Fin 6) := [(0, 1), (0, 2), (0, 3), (1, 4), (1, 5), (2, 4)]

/-- A partial graph on 6 vertices. -/
def wg6_34 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 1), (2, 3), (2, 3), (2, 3), (4, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_35 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 1), (2, 3), (2, 3), (2, 4), (3, 4)]

/-- A partial graph on 6 vertices. -/
def wg6_36 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 1), (2, 3), (2, 3), (2, 4), (3, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_37 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 1), (2, 3), (2, 4), (2, 5), (3, 4)]

/-- A partial graph on 6 vertices. -/
def wg6_38 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 2), (1, 2), (2, 3), (3, 4), (3, 4)]

/-- A partial graph on 6 vertices. -/
def wg6_39 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 2), (1, 2), (2, 3), (3, 4), (3, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_40 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 2), (1, 3), (2, 3), (2, 3), (4, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_41 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 2), (1, 3), (2, 3), (2, 4), (3, 4)]

/-- A partial graph on 6 vertices. -/
def wg6_42 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 2), (1, 3), (2, 3), (2, 4), (3, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_43 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 2), (1, 3), (2, 4), (2, 4), (3, 4)]

/-- A partial graph on 6 vertices. -/
def wg6_44 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 2), (1, 3), (2, 4), (2, 4), (4, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_45 : List (Fin 6 × Fin 6) := [(0, 1), (0, 1), (0, 2), (1, 3), (2, 4), (2, 5), (3, 4)]

/-- A partial graph on 6 vertices. -/
def wg6_46 : List (Fin 6 × Fin 6) := [(0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 3), (4, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_47 : List (Fin 6 × Fin 6) := [(0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 4), (3, 4)]

/-- A partial graph on 6 vertices. -/
def wg6_48 : List (Fin 6 × Fin 6) := [(0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 4), (3, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_49 : List (Fin 6 × Fin 6) := [(0, 1), (0, 2), (0, 3), (1, 2), (1, 4), (2, 5), (3, 4)]

/-- A partial graph on 6 vertices. -/
def wg6_50 : List (Fin 6 × Fin 6) := [(0, 1), (0, 2), (0, 3), (1, 2), (1, 4), (3, 4), (3, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_51 : List (Fin 6 × Fin 6) := [(0, 1), (0, 2), (0, 3), (1, 4), (1, 5), (2, 4), (2, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_52 : List (Fin 6 × Fin 6) := 
  [(0, 1), (0, 1), (0, 1), (2, 3), (2, 3), (2, 3), (4, 5), (4, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_53 : List (Fin 6 × Fin 6) := 
  [(0, 1), (0, 1), (0, 1), (2, 3), (2, 3), (2, 4), (3, 4), (4, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_54 : List (Fin 6 × Fin 6) := 
  [(0, 1), (0, 1), (0, 1), (2, 3), (2, 3), (2, 4), (3, 5), (4, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_55 : List (Fin 6 × Fin 6) := 
  [(0, 1), (0, 1), (0, 1), (2, 3), (2, 4), (2, 5), (3, 4), (3, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_56 : List (Fin 6 × Fin 6) := 
  [(0, 1), (0, 1), (0, 2), (1, 2), (2, 3), (3, 4), (3, 4), (4, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_57 : List (Fin 6 × Fin 6) := 
  [(0, 1), (0, 1), (0, 2), (1, 2), (2, 3), (3, 4), (3, 5), (4, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_58 : List (Fin 6 × Fin 6) := 
  [(0, 1), (0, 1), (0, 2), (1, 3), (2, 3), (2, 3), (4, 5), (4, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_59 : List (Fin 6 × Fin 6) := 
  [(0, 1), (0, 1), (0, 2), (1, 3), (2, 3), (2, 4), (3, 4), (4, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_60 : List (Fin 6 × Fin 6) := 
  [(0, 1), (0, 1), (0, 2), (1, 3), (2, 3), (2, 4), (3, 5), (4, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_61 : List (Fin 6 × Fin 6) := 
  [(0, 1), (0, 1), (0, 2), (1, 3), (2, 4), (2, 4), (3, 4), (3, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_62 : List (Fin 6 × Fin 6) := 
  [(0, 1), (0, 1), (0, 2), (1, 3), (2, 4), (2, 4), (3, 5), (4, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_63 : List (Fin 6 × Fin 6) := 
  [(0, 1), (0, 1), (0, 2), (1, 3), (2, 4), (2, 5), (3, 4), (3, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_64 : List (Fin 6 × Fin 6) := 
  [(0, 1), (0, 1), (2, 3), (2, 4), (2, 5), (3, 4), (3, 5), (4, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_65 : List (Fin 6 × Fin 6) := 
  [(0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 4), (3, 4), (4, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_66 : List (Fin 6 × Fin 6) := 
  [(0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 4), (3, 5), (4, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_67 : List (Fin 6 × Fin 6) := 
  [(0, 1), (0, 2), (0, 3), (1, 2), (1, 4), (2, 5), (3, 4), (3, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_68 : List (Fin 6 × Fin 6) := 
  [(0, 1), (0, 2), (0, 3), (1, 4), (1, 5), (2, 4), (2, 5), (3, 4)]

/-- A partial graph on 6 vertices. -/
def wg6_69 : List (Fin 6 × Fin 6) := 
  [(0, 1), (0, 1), (0, 1), (2, 3), (2, 3), (2, 3), (4, 5), (4, 5), (4, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_70 : List (Fin 6 × Fin 6) := 
  [(0, 1), (0, 1), (0, 1), (2, 3), (2, 3), (2, 4), (3, 5), (4, 5), (4, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_71 : List (Fin 6 × Fin 6) := 
  [(0, 1), (0, 1), (0, 1), (2, 3), (2, 4), (2, 5), (3, 4), (3, 5), (4, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_72 : List (Fin 6 × Fin 6) := 
  [(0, 1), (0, 1), (0, 2), (1, 2), (2, 3), (3, 4), (3, 5), (4, 5), (4, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_73 : List (Fin 6 × Fin 6) := 
  [(0, 1), (0, 1), (0, 2), (1, 3), (2, 3), (2, 4), (3, 5), (4, 5), (4, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_74 : List (Fin 6 × Fin 6) := 
  [(0, 1), (0, 1), (0, 2), (1, 3), (2, 4), (2, 4), (3, 5), (3, 5), (4, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_75 : List (Fin 6 × Fin 6) := 
  [(0, 1), (0, 1), (0, 2), (1, 3), (2, 4), (2, 5), (3, 4), (3, 5), (4, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_76 : List (Fin 6 × Fin 6) := 
  [(0, 1), (0, 2), (0, 3), (1, 2), (1, 4), (2, 5), (3, 4), (3, 5), (4, 5)]

/-- A partial graph on 6 vertices. -/
def wg6_77 : List (Fin 6 × Fin 6) := 
  [(0, 1), (0, 2), (0, 3), (1, 4), (1, 5), (2, 4), (2, 5), (3, 4), (3, 5)]

section moments

variable {ι : Type*} [Fintype ι] [DecidableEq ι] {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ}
  (hE : IsGaussianExpectation E) {F : MvPolynomial ι ℝ} (hF : Chaos3 F)
include hE hF

theorem wg2_moment : E (F ^ 2) = (1 / 6 : ℝ) * gval E F wg2_3 := by
  rw [← gval_empty E F (N := 2)]
  change gval E F wg2_0 = _
  have h0 : ((3 : ℕ) : ℝ) * gval E F wg2_0 = _ :=
    gval_step_cert hE hF (v₀ := 0) (succ := [(1, ![0, 1], wg2_1)]) (by decide +kernel)
  have h1 : ((2 : ℕ) : ℝ) * gval E F wg2_1 = _ :=
    gval_step_cert hE hF (v₀ := 0) (succ := [(1, ![0, 1], wg2_2)]) (by decide +kernel)
  have h2 : ((1 : ℕ) : ℝ) * gval E F wg2_2 = _ :=
    gval_step_cert hE hF (v₀ := 0) (succ := [(1, ![0, 1], wg2_3)]) (by decide +kernel)
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,
    Nat.cast_ofNat, Nat.cast_one] at *
  linear_combination (1 / 3 : ℝ) * h0 + (1 / 6 : ℝ) * h1 + (1 / 6 : ℝ) * h2

theorem wg4_moment : E (F ^ 4) = (1 / 12 : ℝ) * gval E F wg4_15 + (3 / 2 : ℝ) * gval E F wg4_16
    + (1 : ℝ) * gval E F wg4_17 := by
  rw [← gval_empty E F (N := 4)]
  change gval E F wg4_0 = _
  have h0 : ((3 : ℕ) : ℝ) * gval E F wg4_0 = _ :=
    gval_step_cert hE hF (v₀ := 0)
      (succ := [(1, ![0, 1, 2, 3], wg4_1), (2, ![0, 2, 1, 3], wg4_1),
        (3, ![0, 2, 3, 1], wg4_1)]) (by decide +kernel)
  have h1 : ((2 : ℕ) : ℝ) * gval E F wg4_1 = _ :=
    gval_step_cert hE hF (v₀ := 0)
      (succ := [(1, ![0, 1, 2, 3], wg4_2), (2, ![0, 1, 2, 3], wg4_3),
        (3, ![0, 1, 3, 2], wg4_3)]) (by decide +kernel)
  have h2 : ((1 : ℕ) : ℝ) * gval E F wg4_2 = _ :=
    gval_step_cert hE hF (v₀ := 0)
      (succ := [(1, ![0, 1, 2, 3], wg4_4), (2, ![0, 1, 2, 3], wg4_5),
        (3, ![0, 1, 3, 2], wg4_5)]) (by decide +kernel)
  have h3 : ((1 : ℕ) : ℝ) * gval E F wg4_3 = _ :=
    gval_step_cert hE hF (v₀ := 0)
      (succ := [(1, ![0, 1, 2, 3], wg4_5), (2, ![0, 2, 1, 3], wg4_5),
        (3, ![0, 1, 2, 3], wg4_6)]) (by decide +kernel)
  have h4 : ((3 : ℕ) : ℝ) * gval E F wg4_4 = _ :=
    gval_step_cert hE hF (v₀ := 2) (succ := [(3, ![0, 1, 2, 3], wg4_7)]) (by decide +kernel)
  have h5 : ((1 : ℕ) : ℝ) * gval E F wg4_5 = _ :=
    gval_step_cert hE hF (v₀ := 1)
      (succ := [(2, ![0, 1, 2, 3], wg4_8), (3, ![0, 1, 2, 3], wg4_9)]) (by decide +kernel)
  have h6 : ((2 : ℕ) : ℝ) * gval E F wg4_6 = _ :=
    gval_step_cert hE hF (v₀ := 1)
      (succ := [(2, ![0, 1, 2, 3], wg4_10), (3, ![0, 1, 3, 2], wg4_10)]) (by decide +kernel)
  have h7 : ((2 : ℕ) : ℝ) * gval E F wg4_7 = _ :=
    gval_step_cert hE hF (v₀ := 2) (succ := [(3, ![0, 1, 2, 3], wg4_11)]) (by decide +kernel)
  have h8 : ((1 : ℕ) : ℝ) * gval E F wg4_8 = _ :=
    gval_step_cert hE hF (v₀ := 2) (succ := [(3, ![0, 1, 2, 3], wg4_12)]) (by decide +kernel)
  have h9 : ((2 : ℕ) : ℝ) * gval E F wg4_9 = _ :=
    gval_step_cert hE hF (v₀ := 2) (succ := [(3, ![0, 1, 2, 3], wg4_13)]) (by decide +kernel)
  have h10 : ((1 : ℕ) : ℝ) * gval E F wg4_10 = _ :=
    gval_step_cert hE hF (v₀ := 1)
      (succ := [(2, ![2, 0, 1, 3], wg4_12), (3, ![0, 1, 2, 3], wg4_14)]) (by decide +kernel)
  have h11 : ((1 : ℕ) : ℝ) * gval E F wg4_11 = _ :=
    gval_step_cert hE hF (v₀ := 2) (succ := [(3, ![0, 1, 2, 3], wg4_15)]) (by decide +kernel)
  have h12 : ((2 : ℕ) : ℝ) * gval E F wg4_12 = _ :=
    gval_step_cert hE hF (v₀ := 3) (succ := []) (by decide +kernel)
  have h13 : ((1 : ℕ) : ℝ) * gval E F wg4_13 = _ :=
    gval_step_cert hE hF (v₀ := 2) (succ := [(3, ![0, 1, 2, 3], wg4_16)]) (by decide +kernel)
  have h14 : ((1 : ℕ) : ℝ) * gval E F wg4_14 = _ :=
    gval_step_cert hE hF (v₀ := 2) (succ := [(3, ![0, 1, 2, 3], wg4_17)]) (by decide +kernel)
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,
    Nat.cast_ofNat, Nat.cast_one] at *
  linear_combination (1 / 3 : ℝ) * h0 + (1 / 2 : ℝ) * h1 + (1 / 2 : ℝ) * h2 + (1 : ℝ) * h3
      + (1 / 6 : ℝ) * h4 + (3 : ℝ) * h5 + (1 / 2 : ℝ) * h6 + (1 / 12 : ℝ) * h7 + (3 : ℝ) * h8
      + (3 / 2 : ℝ) * h9 + (1 : ℝ) * h10 + (1 / 12 : ℝ) * h11 + (2 : ℝ) * h12 + (3 / 2 : ℝ) * h13
      + (1 : ℝ) * h14

theorem wg6_moment : E (F ^ 6) = (5 / 72 : ℝ) * gval E F wg6_69 + (15 / 4 : ℝ) * gval E F wg6_70
    + (5 / 2 : ℝ) * gval E F wg6_71 + (45 / 2 : ℝ) * gval E F wg6_72 + (45 : ℝ) * gval E F wg6_73
    + (15 : ℝ) * gval E F wg6_74 + (90 : ℝ) * gval E F wg6_75 + (60 : ℝ) * gval E F wg6_76
    + (10 : ℝ) * gval E F wg6_77 := by
  rw [← gval_empty E F (N := 6)]
  change gval E F wg6_0 = _
  have h0 : ((3 : ℕ) : ℝ) * gval E F wg6_0 = _ :=
    gval_step_cert hE hF (v₀ := 0)
      (succ := [(1, ![0, 1, 2, 3, 4, 5], wg6_1), (2, ![0, 2, 1, 3, 4, 5], wg6_1),
        (3, ![0, 2, 3, 1, 4, 5], wg6_1), (4, ![0, 2, 3, 4, 1, 5], wg6_1),
        (5, ![0, 2, 3, 4, 5, 1], wg6_1)]) (by decide +kernel)
  have h1 : ((2 : ℕ) : ℝ) * gval E F wg6_1 = _ :=
    gval_step_cert hE hF (v₀ := 0)
      (succ := [(1, ![0, 1, 2, 3, 4, 5], wg6_2), (2, ![0, 1, 2, 3, 4, 5], wg6_3),
        (3, ![0, 1, 3, 2, 4, 5], wg6_3), (4, ![0, 1, 3, 4, 2, 5], wg6_3),
        (5, ![0, 1, 3, 4, 5, 2], wg6_3)]) (by decide +kernel)
  have h2 : ((1 : ℕ) : ℝ) * gval E F wg6_2 = _ :=
    gval_step_cert hE hF (v₀ := 0)
      (succ := [(1, ![0, 1, 2, 3, 4, 5], wg6_4), (2, ![0, 1, 2, 3, 4, 5], wg6_5),
        (3, ![0, 1, 3, 2, 4, 5], wg6_5), (4, ![0, 1, 3, 4, 2, 5], wg6_5),
        (5, ![0, 1, 3, 4, 5, 2], wg6_5)]) (by decide +kernel)
  have h3 : ((1 : ℕ) : ℝ) * gval E F wg6_3 = _ :=
    gval_step_cert hE hF (v₀ := 0)
      (succ := [(1, ![0, 1, 2, 3, 4, 5], wg6_5), (2, ![0, 2, 1, 3, 4, 5], wg6_5),
        (3, ![0, 1, 2, 3, 4, 5], wg6_6), (4, ![0, 1, 2, 4, 3, 5], wg6_6),
        (5, ![0, 1, 2, 4, 5, 3], wg6_6)]) (by decide +kernel)
  have h4 : ((3 : ℕ) : ℝ) * gval E F wg6_4 = _ :=
    gval_step_cert hE hF (v₀ := 2)
      (succ := [(3, ![0, 1, 2, 3, 4, 5], wg6_7), (4, ![0, 1, 2, 4, 3, 5], wg6_7),
        (5, ![0, 1, 2, 4, 5, 3], wg6_7)]) (by decide +kernel)
  have h5 : ((1 : ℕ) : ℝ) * gval E F wg6_5 = _ :=
    gval_step_cert hE hF (v₀ := 1)
      (succ := [(2, ![0, 1, 2, 3, 4, 5], wg6_8), (3, ![0, 1, 2, 3, 4, 5], wg6_9),
        (4, ![0, 1, 2, 4, 3, 5], wg6_9), (5, ![0, 1, 2, 4, 5, 3], wg6_9)]) (by decide +kernel)
  have h6 : ((2 : ℕ) : ℝ) * gval E F wg6_6 = _ :=
    gval_step_cert hE hF (v₀ := 1)
      (succ := [(2, ![0, 1, 2, 3, 4, 5], wg6_10), (3, ![0, 1, 3, 2, 4, 5], wg6_10),
        (4, ![0, 1, 2, 3, 4, 5], wg6_11), (5, ![0, 1, 2, 3, 5, 4], wg6_11)]) (by decide +kernel)
  have h7 : ((2 : ℕ) : ℝ) * gval E F wg6_7 = _ :=
    gval_step_cert hE hF (v₀ := 2)
      (succ := [(3, ![0, 1, 2, 3, 4, 5], wg6_12), (4, ![0, 1, 2, 3, 4, 5], wg6_13),
        (5, ![0, 1, 2, 3, 5, 4], wg6_13)]) (by decide +kernel)
  have h8 : ((1 : ℕ) : ℝ) * gval E F wg6_8 = _ :=
    gval_step_cert hE hF (v₀ := 2)
      (succ := [(3, ![0, 1, 2, 3, 4, 5], wg6_14), (4, ![0, 1, 2, 4, 3, 5], wg6_14),
        (5, ![0, 1, 2, 4, 5, 3], wg6_14)]) (by decide +kernel)
  have h9 : ((2 : ℕ) : ℝ) * gval E F wg6_9 = _ :=
    gval_step_cert hE hF (v₀ := 2)
      (succ := [(3, ![0, 1, 2, 3, 4, 5], wg6_15), (4, ![0, 1, 2, 3, 4, 5], wg6_16),
        (5, ![0, 1, 2, 3, 5, 4], wg6_16)]) (by decide +kernel)
  have h10 : ((1 : ℕ) : ℝ) * gval E F wg6_10 = _ :=
    gval_step_cert hE hF (v₀ := 1)
      (succ := [(2, ![2, 0, 1, 3, 4, 5], wg6_14), (3, ![0, 1, 2, 3, 4, 5], wg6_18),
        (4, ![0, 1, 2, 3, 4, 5], wg6_19), (5, ![0, 1, 2, 3, 5, 4], wg6_19)]) (by decide +kernel)
  have h11 : ((1 : ℕ) : ℝ) * gval E F wg6_11 = _ :=
    gval_step_cert hE hF (v₀ := 1)
      (succ := [(2, ![0, 1, 2, 3, 4, 5], wg6_19), (3, ![0, 1, 3, 2, 4, 5], wg6_19),
        (4, ![2, 0, 3, 4, 1, 5], wg6_17), (5, ![0, 1, 2, 3, 4, 5], wg6_20)]) (by decide +kernel)
  have h12 : ((1 : ℕ) : ℝ) * gval E F wg6_12 = _ :=
    gval_step_cert hE hF (v₀ := 2)
      (succ := [(3, ![0, 1, 2, 3, 4, 5], wg6_21), (4, ![0, 1, 2, 3, 4, 5], wg6_22),
        (5, ![0, 1, 2, 3, 5, 4], wg6_22)]) (by decide +kernel)
  have h13 : ((1 : ℕ) : ℝ) * gval E F wg6_13 = _ :=
    gval_step_cert hE hF (v₀ := 2)
      (succ := [(3, ![0, 1, 2, 3, 4, 5], wg6_22), (4, ![0, 1, 2, 4, 3, 5], wg6_22),
        (5, ![0, 1, 2, 3, 4, 5], wg6_23)]) (by decide +kernel)
  have h14 : ((2 : ℕ) : ℝ) * gval E F wg6_14 = _ :=
    gval_step_cert hE hF (v₀ := 3)
      (succ := [(4, ![0, 1, 2, 3, 4, 5], wg6_24),
        (5, ![0, 1, 2, 3, 5, 4], wg6_24)]) (by decide +kernel)
  have h15 : ((1 : ℕ) : ℝ) * gval E F wg6_15 = _ :=
    gval_step_cert hE hF (v₀ := 2)
      (succ := [(3, ![0, 1, 2, 3, 4, 5], wg6_25), (4, ![0, 1, 2, 3, 4, 5], wg6_26),
        (5, ![0, 1, 2, 3, 5, 4], wg6_26)]) (by decide +kernel)
  have h16 : ((1 : ℕ) : ℝ) * gval E F wg6_16 = _ :=
    gval_step_cert hE hF (v₀ := 2)
      (succ := [(3, ![0, 1, 2, 3, 4, 5], wg6_26), (4, ![0, 1, 2, 3, 4, 5], wg6_27),
        (5, ![0, 1, 2, 3, 4, 5], wg6_28)]) (by decide +kernel)
  have h17 : ((1 : ℕ) : ℝ) * gval E F wg6_17 = _ :=
    gval_step_cert hE hF (v₀ := 1)
      (succ := [(3, ![0, 1, 2, 3, 4, 5], wg6_26), (4, ![0, 1, 2, 4, 3, 5], wg6_26),
        (5, ![0, 1, 2, 4, 5, 3], wg6_28)]) (by decide +kernel)
  have h18 : ((1 : ℕ) : ℝ) * gval E F wg6_18 = _ :=
    gval_step_cert hE hF (v₀ := 2)
      (succ := [(3, ![0, 1, 2, 3, 4, 5], wg6_29), (4, ![0, 1, 2, 3, 4, 5], wg6_30),
        (5, ![0, 1, 2, 3, 5, 4], wg6_30)]) (by decide +kernel)
  have h19 : ((1 : ℕ) : ℝ) * gval E F wg6_19 = _ :=
    gval_step_cert hE hF (v₀ := 2)
      (succ := [(3, ![0, 2, 1, 3, 4, 5], wg6_30), (4, ![2, 0, 1, 4, 3, 5], wg6_30),
        (5, ![0, 1, 2, 3, 4, 5], wg6_31)]) (by decide +kernel)
  have h20 : ((2 : ℕ) : ℝ) * gval E F wg6_20 = _ :=
    gval_step_cert hE hF (v₀ := 2)
      (succ := [(3, ![0, 3, 1, 2, 4, 5], wg6_32), (4, ![0, 1, 2, 3, 4, 5], wg6_33),
        (5, ![0, 1, 2, 3, 5, 4], wg6_33)]) (by decide +kernel)
  have h21 : ((3 : ℕ) : ℝ) * gval E F wg6_21 = _ :=
    gval_step_cert hE hF (v₀ := 4) (succ := [(5, ![0, 1, 2, 3, 4, 5], wg6_34)]) (by decide +kernel)
  have h22 : ((1 : ℕ) : ℝ) * gval E F wg6_22 = _ :=
    gval_step_cert hE hF (v₀ := 3)
      (succ := [(4, ![0, 1, 2, 3, 4, 5], wg6_35),
        (5, ![0, 1, 2, 3, 4, 5], wg6_36)]) (by decide +kernel)
  have h23 : ((2 : ℕ) : ℝ) * gval E F wg6_23 = _ :=
    gval_step_cert hE hF (v₀ := 3)
      (succ := [(4, ![0, 1, 2, 3, 4, 5], wg6_37),
        (5, ![0, 1, 2, 3, 5, 4], wg6_37)]) (by decide +kernel)
  have h24 : ((1 : ℕ) : ℝ) * gval E F wg6_24 = _ :=
    gval_step_cert hE hF (v₀ := 3)
      (succ := [(4, ![0, 1, 2, 3, 4, 5], wg6_38),
        (5, ![0, 1, 2, 3, 4, 5], wg6_39)]) (by decide +kernel)
  have h25 : ((3 : ℕ) : ℝ) * gval E F wg6_25 = _ :=
    gval_step_cert hE hF (v₀ := 4) (succ := [(5, ![0, 1, 2, 3, 4, 5], wg6_40)]) (by decide +kernel)
  have h26 : ((1 : ℕ) : ℝ) * gval E F wg6_26 = _ :=
    gval_step_cert hE hF (v₀ := 3)
      (succ := [(4, ![0, 1, 2, 3, 4, 5], wg6_41),
        (5, ![0, 1, 2, 3, 4, 5], wg6_42)]) (by decide +kernel)
  have h27 : ((1 : ℕ) : ℝ) * gval E F wg6_27 = _ :=
    gval_step_cert hE hF (v₀ := 4)
      (succ := [(3, ![0, 1, 2, 3, 4, 5], wg6_43),
        (5, ![0, 1, 2, 3, 4, 5], wg6_44)]) (by decide +kernel)
  have h28 : ((2 : ℕ) : ℝ) * gval E F wg6_28 = _ :=
    gval_step_cert hE hF (v₀ := 3)
      (succ := [(4, ![0, 1, 2, 3, 4, 5], wg6_45),
        (5, ![0, 1, 2, 3, 5, 4], wg6_45)]) (by decide +kernel)
  have h29 : ((3 : ℕ) : ℝ) * gval E F wg6_29 = _ :=
    gval_step_cert hE hF (v₀ := 4) (succ := [(5, ![0, 1, 2, 3, 4, 5], wg6_46)]) (by decide +kernel)
  have h30 : ((1 : ℕ) : ℝ) * gval E F wg6_30 = _ :=
    gval_step_cert hE hF (v₀ := 3)
      (succ := [(4, ![0, 1, 2, 3, 4, 5], wg6_47),
        (5, ![0, 1, 2, 3, 4, 5], wg6_48)]) (by decide +kernel)
  have h31 : ((2 : ℕ) : ℝ) * gval E F wg6_31 = _ :=
    gval_step_cert hE hF (v₀ := 3)
      (succ := [(4, ![0, 1, 2, 3, 4, 5], wg6_49),
        (5, ![0, 2, 1, 3, 5, 4], wg6_49)]) (by decide +kernel)
  have h32 : ((1 : ℕ) : ℝ) * gval E F wg6_32 = _ :=
    gval_step_cert hE hF (v₀ := 1)
      (succ := [(2, ![2, 0, 1, 3, 4, 5], wg6_39), (4, ![0, 1, 2, 3, 4, 5], wg6_50),
        (5, ![0, 1, 2, 3, 5, 4], wg6_50)]) (by decide +kernel)
  have h33 : ((1 : ℕ) : ℝ) * gval E F wg6_33 = _ :=
    gval_step_cert hE hF (v₀ := 2)
      (succ := [(3, ![0, 3, 1, 2, 4, 5], wg6_50), (4, ![2, 3, 0, 4, 1, 5], wg6_42),
        (5, ![0, 1, 2, 3, 4, 5], wg6_51)]) (by decide +kernel)
  have h34 : ((2 : ℕ) : ℝ) * gval E F wg6_34 = _ :=
    gval_step_cert hE hF (v₀ := 4) (succ := [(5, ![0, 1, 2, 3, 4, 5], wg6_52)]) (by decide +kernel)
  have h35 : ((1 : ℕ) : ℝ) * gval E F wg6_35 = _ :=
    gval_step_cert hE hF (v₀ := 4) (succ := [(5, ![0, 1, 2, 3, 4, 5], wg6_53)]) (by decide +kernel)
  have h36 : ((2 : ℕ) : ℝ) * gval E F wg6_36 = _ :=
    gval_step_cert hE hF (v₀ := 4) (succ := [(5, ![0, 1, 2, 3, 4, 5], wg6_54)]) (by decide +kernel)
  have h37 : ((1 : ℕ) : ℝ) * gval E F wg6_37 = _ :=
    gval_step_cert hE hF (v₀ := 3)
      (succ := [(4, ![0, 1, 4, 2, 3, 5], wg6_53),
        (5, ![0, 1, 2, 3, 4, 5], wg6_55)]) (by decide +kernel)
  have h38 : ((1 : ℕ) : ℝ) * gval E F wg6_38 = _ :=
    gval_step_cert hE hF (v₀ := 4) (succ := [(5, ![0, 1, 2, 3, 4, 5], wg6_56)]) (by decide +kernel)
  have h39 : ((2 : ℕ) : ℝ) * gval E F wg6_39 = _ :=
    gval_step_cert hE hF (v₀ := 4) (succ := [(5, ![0, 1, 2, 3, 4, 5], wg6_57)]) (by decide +kernel)
  have h40 : ((2 : ℕ) : ℝ) * gval E F wg6_40 = _ :=
    gval_step_cert hE hF (v₀ := 4) (succ := [(5, ![0, 1, 2, 3, 4, 5], wg6_58)]) (by decide +kernel)
  have h41 : ((1 : ℕ) : ℝ) * gval E F wg6_41 = _ :=
    gval_step_cert hE hF (v₀ := 4) (succ := [(5, ![0, 1, 2, 3, 4, 5], wg6_59)]) (by decide +kernel)
  have h42 : ((2 : ℕ) : ℝ) * gval E F wg6_42 = _ :=
    gval_step_cert hE hF (v₀ := 4) (succ := [(5, ![0, 1, 2, 3, 4, 5], wg6_60)]) (by decide +kernel)
  have h43 : ((1 : ℕ) : ℝ) * gval E F wg6_43 = _ :=
    gval_step_cert hE hF (v₀ := 3) (succ := [(5, ![0, 1, 2, 3, 4, 5], wg6_61)]) (by decide +kernel)
  have h44 : ((2 : ℕ) : ℝ) * gval E F wg6_44 = _ :=
    gval_step_cert hE hF (v₀ := 3) (succ := [(5, ![0, 1, 2, 3, 4, 5], wg6_62)]) (by decide +kernel)
  have h45 : ((1 : ℕ) : ℝ) * gval E F wg6_45 = _ :=
    gval_step_cert hE hF (v₀ := 3)
      (succ := [(4, ![1, 0, 3, 2, 4, 5], wg6_61),
        (5, ![0, 1, 2, 3, 4, 5], wg6_63)]) (by decide +kernel)
  have h46 : ((2 : ℕ) : ℝ) * gval E F wg6_46 = _ :=
    gval_step_cert hE hF (v₀ := 4) (succ := [(5, ![2, 3, 4, 5, 0, 1], wg6_64)]) (by decide +kernel)
  have h47 : ((1 : ℕ) : ℝ) * gval E F wg6_47 = _ :=
    gval_step_cert hE hF (v₀ := 4) (succ := [(5, ![0, 1, 2, 3, 4, 5], wg6_65)]) (by decide +kernel)
  have h48 : ((2 : ℕ) : ℝ) * gval E F wg6_48 = _ :=
    gval_step_cert hE hF (v₀ := 4) (succ := [(5, ![0, 1, 2, 3, 4, 5], wg6_66)]) (by decide +kernel)
  have h49 : ((1 : ℕ) : ℝ) * gval E F wg6_49 = _ :=
    gval_step_cert hE hF (v₀ := 3)
      (succ := [(4, ![2, 3, 4, 0, 1, 5], wg6_59),
        (5, ![0, 1, 2, 3, 4, 5], wg6_67)]) (by decide +kernel)
  have h50 : ((1 : ℕ) : ℝ) * gval E F wg6_50 = _ :=
    gval_step_cert hE hF (v₀ := 2)
      (succ := [(4, ![2, 0, 1, 4, 3, 5], wg6_65),
        (5, ![0, 1, 2, 3, 4, 5], wg6_67)]) (by decide +kernel)
  have h51 : ((1 : ℕ) : ℝ) * gval E F wg6_51 = _ :=
    gval_step_cert hE hF (v₀ := 4)
      (succ := [(3, ![0, 1, 2, 3, 4, 5], wg6_68),
        (5, ![4, 2, 3, 5, 0, 1], wg6_65)]) (by decide +kernel)
  have h52 : ((1 : ℕ) : ℝ) * gval E F wg6_52 = _ :=
    gval_step_cert hE hF (v₀ := 4) (succ := [(5, ![0, 1, 2, 3, 4, 5], wg6_69)]) (by decide +kernel)
  have h53 : ((2 : ℕ) : ℝ) * gval E F wg6_53 = _ :=
    gval_step_cert hE hF (v₀ := 5) (succ := []) (by decide +kernel)
  have h54 : ((1 : ℕ) : ℝ) * gval E F wg6_54 = _ :=
    gval_step_cert hE hF (v₀ := 4) (succ := [(5, ![0, 1, 2, 3, 4, 5], wg6_70)]) (by decide +kernel)
  have h55 : ((1 : ℕ) : ℝ) * gval E F wg6_55 = _ :=
    gval_step_cert hE hF (v₀ := 4) (succ := [(5, ![0, 1, 2, 3, 4, 5], wg6_71)]) (by decide +kernel)
  have h56 : ((2 : ℕ) : ℝ) * gval E F wg6_56 = _ :=
    gval_step_cert hE hF (v₀ := 5) (succ := []) (by decide +kernel)
  have h57 : ((1 : ℕ) : ℝ) * gval E F wg6_57 = _ :=
    gval_step_cert hE hF (v₀ := 4) (succ := [(5, ![0, 1, 2, 3, 4, 5], wg6_72)]) (by decide +kernel)
  have h58 : ((1 : ℕ) : ℝ) * gval E F wg6_58 = _ :=
    gval_step_cert hE hF (v₀ := 4) (succ := [(5, ![2, 3, 4, 5, 0, 1], wg6_70)]) (by decide +kernel)
  have h59 : ((2 : ℕ) : ℝ) * gval E F wg6_59 = _ :=
    gval_step_cert hE hF (v₀ := 5) (succ := []) (by decide +kernel)
  have h60 : ((1 : ℕ) : ℝ) * gval E F wg6_60 = _ :=
    gval_step_cert hE hF (v₀ := 4) (succ := [(5, ![0, 1, 2, 3, 4, 5], wg6_73)]) (by decide +kernel)
  have h61 : ((2 : ℕ) : ℝ) * gval E F wg6_61 = _ :=
    gval_step_cert hE hF (v₀ := 5) (succ := []) (by decide +kernel)
  have h62 : ((1 : ℕ) : ℝ) * gval E F wg6_62 = _ :=
    gval_step_cert hE hF (v₀ := 3) (succ := [(5, ![0, 1, 2, 3, 4, 5], wg6_74)]) (by decide +kernel)
  have h63 : ((1 : ℕ) : ℝ) * gval E F wg6_63 = _ :=
    gval_step_cert hE hF (v₀ := 4) (succ := [(5, ![0, 1, 2, 3, 4, 5], wg6_75)]) (by decide +kernel)
  have h64 : ((1 : ℕ) : ℝ) * gval E F wg6_64 = _ :=
    gval_step_cert hE hF (v₀ := 0) (succ := [(1, ![0, 1, 2, 3, 4, 5], wg6_71)]) (by decide +kernel)
  have h65 : ((2 : ℕ) : ℝ) * gval E F wg6_65 = _ :=
    gval_step_cert hE hF (v₀ := 5) (succ := []) (by decide +kernel)
  have h66 : ((1 : ℕ) : ℝ) * gval E F wg6_66 = _ :=
    gval_step_cert hE hF (v₀ := 4) (succ := [(5, ![4, 5, 2, 3, 0, 1], wg6_75)]) (by decide +kernel)
  have h67 : ((1 : ℕ) : ℝ) * gval E F wg6_67 = _ :=
    gval_step_cert hE hF (v₀ := 4) (succ := [(5, ![0, 1, 2, 3, 4, 5], wg6_76)]) (by decide +kernel)
  have h68 : ((1 : ℕ) : ℝ) * gval E F wg6_68 = _ :=
    gval_step_cert hE hF (v₀ := 3) (succ := [(5, ![0, 1, 2, 3, 4, 5], wg6_77)]) (by decide +kernel)
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,
    Nat.cast_ofNat, Nat.cast_one] at *
  linear_combination (1 / 3 : ℝ) * h0 + (5 / 6 : ℝ) * h1 + (5 / 6 : ℝ) * h2 + (10 / 3 : ℝ) * h3
      + (5 / 18 : ℝ) * h4 + (10 : ℝ) * h5 + (5 : ℝ) * h6 + (5 / 12 : ℝ) * h7 + (10 : ℝ) * h8
      + (15 : ℝ) * h9 + (10 : ℝ) * h10 + (10 : ℝ) * h11 + (5 / 12 : ℝ) * h12 + (5 / 6 : ℝ) * h13
      + (20 : ℝ) * h14 + (15 : ℝ) * h15 + (30 : ℝ) * h16 + (10 : ℝ) * h17 + (10 : ℝ) * h18
      + (40 : ℝ) * h19 + (5 : ℝ) * h20 + (5 / 36 : ℝ) * h21 + (5 / 2 : ℝ) * h22 + (5 / 12 : ℝ) * h23
      + (40 : ℝ) * h24 + (5 : ℝ) * h25 + (80 : ℝ) * h26 + (30 : ℝ) * h27 + (20 : ℝ) * h28
      + (10 / 3 : ℝ) * h29 + (100 : ℝ) * h30 + (20 : ℝ) * h31 + (5 : ℝ) * h32 + (10 : ℝ) * h33
      + (5 / 72 : ℝ) * h34 + (5 / 2 : ℝ) * h35 + (5 / 4 : ℝ) * h36 + (5 / 6 : ℝ) * h37
      + (40 : ℝ) * h38 + (45 / 2 : ℝ) * h39 + (5 / 2 : ℝ) * h40 + (80 : ℝ) * h41 + (45 : ℝ) * h42
      + (30 : ℝ) * h43 + (15 : ℝ) * h44 + (40 : ℝ) * h45 + (5 / 3 : ℝ) * h46 + (100 : ℝ) * h47
      + (50 : ℝ) * h48 + (40 : ℝ) * h49 + (20 : ℝ) * h50 + (10 : ℝ) * h51 + (5 / 72 : ℝ) * h52
      + (5 / 3 : ℝ) * h53 + (5 / 4 : ℝ) * h54 + (5 / 6 : ℝ) * h55 + (20 : ℝ) * h56
      + (45 / 2 : ℝ) * h57 + (5 / 2 : ℝ) * h58 + (60 : ℝ) * h59 + (45 : ℝ) * h60 + (35 : ℝ) * h61
      + (15 : ℝ) * h62 + (40 : ℝ) * h63 + (5 / 3 : ℝ) * h64 + (65 : ℝ) * h65 + (50 : ℝ) * h66
      + (60 : ℝ) * h67 + (10 : ℝ) * h68

end moments

end

end Grothe.ThirdChaos
