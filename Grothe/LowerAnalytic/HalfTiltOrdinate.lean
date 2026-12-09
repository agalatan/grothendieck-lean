import Mathlib.Analysis.Real.Sqrt
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.GCongr

/-!
# Inverting the visible radial cubic

The square of the output radius is t(a+bt)². Extending by a straight
line at zero gives an order isomorphism of the real line. The inverse
sends the horizontal slice (√v,y) to a squared input radius. A cut
at t in the latter coordinate occurs at √(t(a+bt)²−v) on the slice,
including the case where the slice misses the disk.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Real Set

structure SliceParam where
  a : ℚ
  b : ℚ
  rho : ℚ
  deriving DecidableEq

namespace SliceParam

def Good (P : SliceParam) : Prop :=
  0.54 ≤ P.a ∧ P.a ≤ 0.56 ∧ 0.134 ≤ P.b ∧ P.b ≤ 0.144 ∧ 0 ≤ P.rho ∧ P.rho ≤ 0.51

instance (P : SliceParam) : Decidable P.Good := by unfold Good; infer_instance

variable {P : SliceParam}

theorem Good.a_pos (h : P.Good) : 0 < (P.a : ℝ) := by
  exact_mod_cast (lt_of_lt_of_le (by norm_num : (0 : ℚ) < 0.54) h.1)

theorem Good.b_pos (h : P.Good) : 0 < (P.b : ℝ) := by
  exact_mod_cast (lt_of_lt_of_le (by norm_num : (0 : ℚ) < 0.134) h.2.2.1)

noncomputable section

def level (P : SliceParam) (t : ℝ) : ℝ := t * (P.a + P.b * max t 0)^2

@[simp] theorem level_zero (P : SliceParam) : P.level 0 = 0 := by simp [level]

theorem Good.level_strict (h : P.Good) : StrictMono P.level := by
  intro t u htu
  have ha := h.a_pos
  have hb := h.b_pos
  unfold level
  by_cases hu : u ≤ 0
  · rw [max_eq_right hu, max_eq_right (htu.le.trans hu)]
    exact mul_lt_mul_of_pos_right htu (by simp; positivity)
  have hu' := lt_of_not_ge hu
  have ht : 0 ≤ max t 0 := le_max_right _ _
  refine (mul_lt_mul_of_pos_right htu (by positivity :
    0 < ((P.a : ℝ) + P.b * max t 0)^2)).trans_le ?_
  gcongr

def Good.order (h : P.Good) : ℝ ≃o ℝ :=
  StrictMono.orderIsoOfSurjective P.level h.level_strict (by
    intro x
    have ha := h.a_pos
    have hb := h.b_pos
    rcases le_total x 0 with hx | hx
    · refine ⟨x / (P.a : ℝ)^2, ?_⟩
      rw [level, max_eq_right (div_nonpos_of_nonpos_of_nonneg hx (sq_nonneg _)),
        mul_zero, add_zero, div_mul_cancel₀ _ (by positivity)]
    · have hcont : Continuous P.level := by unfold level; fun_prop
      have hupper : x ≤ P.level (x / (P.a : ℝ)^2) := by
        have h0 := div_nonneg hx (sq_nonneg (P.a : ℝ))
        calc
          x = x / (P.a : ℝ)^2 * (P.a : ℝ)^2 := (div_mul_cancel₀ _ (by positivity)).symm
          _ ≤ _ := by unfold level; rw [max_eq_left h0]; gcongr; exact le_add_of_nonneg_right (by positivity)
      obtain ⟨t, _, ht⟩ := intermediate_value_Icc (div_nonneg hx (sq_nonneg (P.a : ℝ)))
        hcont.continuousOn ⟨by simpa only [level_zero] using hx, hupper⟩
      exact ⟨t, ht⟩)

def Good.radius (h : P.Good) (v y : ℝ) : ℝ := h.order.symm (v + y^2)

theorem Good.level_radius (h : P.Good) (v y : ℝ) : P.level (h.radius v y) = v + y^2 :=
  h.order.apply_symm_apply _

theorem Good.radius_nonneg (h : P.Good) {v : ℝ} (hv : 0 ≤ v) (y : ℝ) :
    0 ≤ h.radius v y := by
  rw [← h.level_strict.le_iff_le, h.level_radius, level_zero]
  positivity

theorem Good.radius_continuous (h : P.Good) (v : ℝ) : Continuous (h.radius v) :=
  h.order.symm.continuous.comp (by fun_prop : Continuous (fun y : ℝ => v + y^2))

def edge (P : SliceParam) (v t : ℝ) : ℝ := √(P.level t - v)

theorem Good.edge_mono (h : P.Good) (v : ℝ) : Monotone (P.edge v) :=
  fun _ _ ht => Real.sqrt_le_sqrt (sub_le_sub (h.level_strict.monotone ht) le_rfl)

theorem Good.slice_mem (h : P.Good) {v l r y : ℝ}
    (hy : y ∈ Ioc (P.edge v l) (P.edge v r)) : h.radius v y ∈ Ioc l r := by
  have hy' : 0 < y := lt_of_le_of_lt (sqrt_nonneg _) hy.1
  have hl := (Real.sqrt_lt' hy').mp hy.1
  have hr := (Real.le_sqrt' hy').mp hy.2
  exact ⟨h.level_strict.lt_iff_lt.mp (by rw [h.level_radius]; linarith),
    h.level_strict.le_iff_le.mp (by rw [h.level_radius]; linarith)⟩

end

end SliceParam

end Grothe.LowerAnalytic.HalfTilt
