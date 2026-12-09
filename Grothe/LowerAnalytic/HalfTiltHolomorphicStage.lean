import Grothe.LowerAnalytic.HalfTiltHolomorphicIntegral

/-!
# The product law for the normalized Gaussian flow

Use Lebesgue measure on (0,1] times the independent Gaussian pair.
Absorbing √r into the multiplier and the gradient square supplies the
same factor r in the cost, the deficit and the inserted response.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

open MeasureTheory MvPolynomial
open scoped ComplexConjugate

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic

abbrev Stage (n : ℕ) := ℝ × Sample n

def unitLaw : Measure ℝ := volume.restrict (Set.Ioc 0 1)

instance : IsProbabilityMeasure unitLaw where
  measure_univ := by simp [unitLaw]

def stageLaw (n : ℕ) := unitLaw.prod (law n)

instance (n : ℕ) : IsProbabilityMeasure (stageLaw n) := by
  unfold stageLaw
  infer_instance

variable {n : ℕ}

/-- A measurable observable admitting a polynomial majorant independent of r. -/
structure Controlled (f : Stage n → ℂ) : Prop where
  meas : Measurable f
  bound : Bound (Set.Ioc 0 1) (fun r x ↦ f (r, x))

namespace Controlled

variable {f g : Stage n → ℂ}

theorem integrable (h : Controlled f) : Integrable f (stageLaw n) := by
  obtain ⟨b, hb, hle⟩ := h.bound.envelope
  refine (hb.comp_snd unitLaw).mono' h.meas.aestronglyMeasurable ?_
  have hi : ∀ᵐ r ∂unitLaw, r ∈ Set.Ioc (0 : ℝ) 1 := ae_restrict_mem measurableSet_Ioc
  filter_upwards [Measure.quasiMeasurePreserving_fst.ae hi] with z hz
  exact hle z.1 hz z.2

theorem mul (h : Controlled f) (k : Controlled g) :
    Controlled (fun z ↦ f z * g z) := ⟨h.meas.mul k.meas, h.bound.mul k.bound⟩

theorem «conj» (h : Controlled f) : Controlled (fun z ↦ conj (f z)) :=
  ⟨Complex.continuous_conj.measurable.comp h.meas, h.bound.conj⟩

theorem norm_sq (h : Controlled f) : Controlled (fun z ↦ (‖f z‖^2 : ℝ)) := by
  simpa only [Complex.ofReal_pow, ← Complex.mul_conj'] using h.mul h.conj

theorem sqrt_mul (h : Controlled f) :
    Controlled (fun z ↦ Real.sqrt z.1 * f z) := by
  refine ⟨(by have := h.meas; fun_prop), h.bound.mono fun r hr x ↦ ?_⟩
  rw [norm_mul, Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (Real.sqrt_nonneg _)]
  exact mul_le_of_le_one_left (norm_nonneg _) (Real.sqrt_le_one.mpr hr.2)

end Controlled

namespace Flow

variable (f : Flow n)

def stageP (z : Stage n) := f.liftedP z.1 z.2
def stageH (z : Stage n) := (Real.sqrt z.1 : ℂ) * f.liftedH z.1 z.2
def stageA (z : Stage n) := (Real.sqrt z.1 : ℂ) * f.liftedA z.1 z.2

private theorem measurable_val (P : MvPolynomial (Fin n) ℂ) :
    Measurable (fun z : Stage n ↦ f.val P z.1⁻¹ z.2) := by
  refine (MvPolynomial.continuous_eval P).measurable.comp (Measurable.of_eval fun i ↦ ?_)
  unfold Z ellipse major minor
  fun_prop

theorem controlled_P : Controlled f.stageP := by
  have hm := f.measurable_val f.P
  refine ⟨by unfold stageP liftedP p; fun_prop, ?_⟩
  have hb := f.scaled f.degree_P
  obtain ⟨P, Q, hP, hQ, hle⟩ := hb
  refine ⟨P, Q, hP, hQ, fun r hr x ↦ ?_⟩
  have he := hle r⁻¹ ((one_le_inv₀ hr.1).mpr hr.2) x
  simpa only [stageP, liftedP, p, Real.sqrt_inv, Complex.ofReal_inv, inv_pow, div_inv_eq_mul,
    mul_comm (f.val f.P _ _)] using he

theorem controlled_H (hd : WDeg f.w 1 f.H) : Controlled f.stageH := by
  have hm := f.measurable_val f.H
  refine Controlled.sqrt_mul (f := fun z ↦ f.liftedH z.1 z.2) ⟨?_, ?_⟩
  · unfold liftedH Flow.h
    fun_prop
  obtain ⟨P, Q, hP, hQ, hle⟩ := f.scaled hd
  refine ⟨P, Q, hP, hQ, fun r hr x ↦ ?_⟩
  have he := hle r⁻¹ ((one_le_inv₀ hr.1).mpr hr.2) x
  simpa only [liftedH, Flow.h, Real.sqrt_inv, Complex.ofReal_inv, pow_one, div_inv_eq_mul,
    mul_comm (f.val f.H _ _)] using he

theorem controlled_A : Controlled f.stageA := by
  refine Controlled.sqrt_mul (f := fun z ↦ f.liftedA z.1 z.2) ⟨?_, ?_⟩
  · have hm (i : Fin n) := f.measurable_val (pderiv i f.P)
    unfold liftedA A u
    fun_prop
  obtain ⟨P, Q, hP, hQ, hle⟩ := f.scaled_A
  refine ⟨P, Q, hP, hQ, fun r hr x ↦ ?_⟩
  have he := hle r⁻¹ ((one_le_inv₀ hr.1).mpr hr.2) x
  simpa only [liftedA, Complex.ofReal_inv, inv_pow, div_inv_eq_mul,
    mul_comm (f.A _ _)] using he

def pair (z : Stage n) := f.stageH z * conj (f.stageA z) * f.stageP z

theorem controlled_pair (hd : WDeg f.w 1 f.H) : Controlled f.pair :=
  ((f.controlled_H hd).mul f.controlled_A.conj).mul f.controlled_P

theorem pair_eq {r : ℝ} (hr : 0 ≤ r) (x : Sample n) :
    f.pair (r, x) = (r : ℂ) * (f.liftedH r x * conj (f.liftedA r x) * f.liftedP r x) := by
  simp only [pair, stageH, stageP, stageA, map_mul, Complex.conj_ofReal]
  have hs : (Real.sqrt r : ℂ)^2 = (r : ℂ) := by
    rw [← Complex.ofReal_pow, Real.sq_sqrt hr]
  linear_combination (f.liftedH r x * conj (f.liftedA r x) * f.liftedP r x) * hs

end Flow

end Grothe.LowerAnalytic.HalfTilt.Holomorphic
