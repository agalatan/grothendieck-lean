import Grothe.LowerAnalytic.HalfTiltSliceIntegral
import Grothe.LowerAnalytic.HalfTiltSliceMajorant
import Grothe.LowerAnalytic.HalfTiltSliceContinuous
import Grothe.LowerAnalytic.HalfTiltSlab

/-!
# The two signed kernels as functions of the squared radius and energy

Both probe columns use the same positive density. Their dependence
on the energy is affine before integration. The endpoint integrability
bounds therefore give an identity on the whole real line.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Real Set MeasureTheory

variable {P : SliceParam} {v u : ℝ}

noncomputable section

def Good.density (h : P.Good) (v : ℝ) : ℝ :=
  ∫ y in Ioi 0, (P.values 0 (h.radius v y)).density

def Good.first (h : P.Good) (v u : ℝ) : ℝ :=
  (∫ y in Ioi 0, (P.values u (h.radius v y)).first) / π

def Good.second (h : P.Good) (v u : ℝ) : ℝ :=
  (∫ y in Ioi 0, (P.values u (h.radius v y)).second) / π

theorem Good.density_pos (h : P.Good) (hv : 0 ≤ v) : 0 ≤ h.density v :=
  integral_nonneg (fun y => h.density_nonneg (h.radius_nonneg hv y) 0)

theorem Good.density_integrable (h : P.Good) (hv : 0 ≤ v) :
    IntegrableOn (fun y => (P.values 0 (h.radius v y)).density) (Ioi 0) := by
  apply h.integrable (f := fun t => (P.values 0 t).density) hv (h.continuous_values hv 0).1
  intro t ht
  have he := h.values_large (u := 0) (by norm_num [mem_Icc]) ht
  rw [abs_of_nonneg he.1]
  exact he.2.1

theorem Good.probes_integrable (h : P.Good) (hv : 0 ≤ v) (hu : u ∈ Icc 0 0.098) :
    IntegrableOn (fun y => (P.values u (h.radius v y)).first) (Ioi 0) ∧
    IntegrableOn (fun y => (P.values u (h.radius v y)).second) (Ioi 0) :=
  ⟨h.integrable (f := fun t => (P.values u t).first) hv (h.continuous_values hv u).2.1
    (fun _ ht => (h.values_large hu ht).2.2.1),
   h.integrable (f := fun t => (P.values u t).second) hv (h.continuous_values hv u).2.2
    (fun _ ht => (h.values_large hu ht).2.2.2)⟩

private theorem affine_first (a b c d e f g p : ℝ) :
    EnergyAffine (fun u => a * (b + u*c*d - e*(f + u*c*g)) - p) := by
  refine ⟨a * (b - e*f) - p, a * (c*d - e*c*g), ?_⟩
  intro u
  ring

private theorem affine_second (a b c d e f g j k p : ℝ) :
    EnergyAffine (fun u => a * (b + u*c*d - e*(f + u*c*g)) -
      j * (k*(f + u*c*g) + p)) := by
  refine ⟨a * (b - e*f) - j * (k*f + p), a * (c*d - e*c*g) - j*k*c*g, ?_⟩
  intro u
  ring

private theorem int_affine {F : ℝ → ℝ → ℝ} (h : ∀ y, EnergyAffine (fun u => F u y))
    (h₀ : IntegrableOn (F 0) (Ioi 0)) (h₁ : IntegrableOn (F 0.098) (Ioi 0)) :
    EnergyAffine (fun u => (∫ y in Ioi 0, F u y) / π) := by
  let I := fun u => ∫ y in Ioi 0, F u y
  refine ⟨I 0 / π, (I 0.098 - I 0) / 0.098 / π, ?_⟩
  intro u
  have he : F u = fun y => (1-u/0.098)*F 0 y + (u/0.098)*F 0.098 y := by
    funext y
    exact (h y).mix (a := 0) (b := 0.098) (t := u/0.098) (by ring)
  dsimp only [I]
  rw [he, integral_add (h₀.const_mul _) (h₁.const_mul _), integral_const_mul, integral_const_mul]
  ring

theorem Good.affine (h : P.Good) (hv : 0 ≤ v) :
    EnergyAffine (h.first v) ∧ EnergyAffine (h.second v) := by
  have h₀ := h.probes_integrable hv (u := 0) (by norm_num [mem_Icc])
  have h₁ := h.probes_integrable hv (u := 0.098) (by norm_num [mem_Icc])
  constructor
  · refine int_affine (F := fun u y => (P.values u (h.radius v y)).first) ?_ h₀.1 h₁.1
    intro y
    dsimp only [values, formula]
    apply affine_first
  · refine int_affine (F := fun u y => (P.values u (h.radius v y)).second) ?_ h₀.2 h₁.2
    intro y
    dsimp only [values, formula]
    apply affine_second

theorem Good.far_bounds (h : P.Good) (hv : 32 ≤ v) (hu : u ∈ Icc 0 0.098) :
    |h.first v u| ≤ 0.006 ∧ |h.second v u| ≤ 0.006 ∧ 0 ≤ h.density v := by
  have hv' : 0 ≤ v := by linarith
  have hs : 5 ≤ √v := Real.le_sqrt_of_sq_le (by linarith)
  have he : 2 / (v*√v) ≤ 0.006 * π := by
    have hh : (2 : ℝ) / (v*√v) ≤ 2/(32*5) := by gcongr
    linarith only [hh, pi_gt_three]
  have aux {x : ℝ} (hx : |x| ≤ 2/(v*√v)) : |x/π| ≤ 0.006 := by
    rw [abs_div, abs_of_pos pi_pos, div_le_iff₀ pi_pos]
    exact hx.trans he
  have hv₀ : 18 ≤ v := by linarith
  exact ⟨aux (h.far (f := fun t => (P.values u t).first) hv₀
    (h.continuous_values hv' u).2.1 (fun _ ht => (h.values_seven hu ht).2.2.1)),
    aux (h.far (f := fun t => (P.values u t).second) hv₀
    (h.continuous_values hv' u).2.2 (fun _ ht => (h.values_seven hu ht).2.2.2)),
    h.density_pos hv'⟩

end

end Grothe.LowerAnalytic.HalfTilt.SliceParam
