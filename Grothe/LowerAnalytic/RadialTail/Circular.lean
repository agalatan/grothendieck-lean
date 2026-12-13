import Grothe.LowerAnalytic.RadialTail.Fibre
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic

/-!
# Separating a rotation-invariant visible coordinate into radius and angle

Take the phase of a second copy, with an arbitrary unit value at zero.
Rotation invariance gives its orthogonality relations and allows this
independent phase to replace the original one in a bounded integral.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail.Angle

open MeasureTheory Real
open scoped ComplexConjugate

def phase (z : ℂ) : ℂ := if z = 0 then 1 else ph z

lemma phase_unit (z : ℂ) : ‖phase z‖ = 1 := by
  unfold phase
  split
  · exact norm_one
  · exact ph_unit ‹_›

lemma phase_meas : Measurable phase := by
  unfold phase
  exact Measurable.ite (measurableSet_singleton _) measurable_const
    (by unfold ph; fun_prop)

lemma phase_mul {c z : ℂ} (hc : ‖c‖ = 1) (hz : z ≠ 0) :
    phase (c*z) = c*phase z := by
  have hc' : c ≠ 0 := norm_ne_zero_iff.mp (by rw [hc]; exact one_ne_zero)
  rw [phase, ite_eq_right (mul_ne_zero hc' hz), phase, ite_eq_right hz,
    ph,ph,norm_mul,hc,one_mul,mul_div_assoc]

lemma norm_phase (z : ℂ) : (↑‖z‖ : ℂ)*phase z = z := by
  by_cases hz : z = 0
  · simp [hz]
  have hn : (↑‖z‖ : ℂ) ≠ 0 := by exact_mod_cast norm_ne_zero_iff.mpr hz
  rw [phase,ite_eq_right hz,ph]
  field_simp

private theorem flip {i j : ℕ} (h : i ≠ j) :
    ∃ c : ℂ, ‖c‖ = 1 ∧ c^i * conj (c^j) = -1 := by
  let t := π/((i:ℝ)-j)
  have he : (i:ℂ)-(j:ℂ) ≠ 0 := sub_ne_zero.mpr (by exact_mod_cast h)
  refine ⟨Complex.exp (t*Complex.I), Complex.norm_exp_ofReal_mul_I t, ?_⟩
  rw [← Complex.exp_nat_mul, ← Complex.exp_nat_mul, ← Complex.exp_conj, map_mul, map_mul,
    Complex.conj_natCast, Complex.conj_ofReal, Complex.conj_I, ← Complex.exp_add,
    ← Complex.exp_pi_mul_I]
  congr 1
  unfold t
  push_cast
  field_simp
  ring

structure Circular (μ : Measure ℂ) : Prop where
  ne : ∀ᵐ z ∂μ, z ≠ 0
  rot : ∀ c : ℂ, ‖c‖ = 1 → ∀ f : ℂ → ℝ, (∫ z, f (c*z) ∂μ) = ∫ z, f z ∂μ
  rotC : ∀ c : ℂ, ‖c‖ = 1 → ∀ f : ℂ → ℂ, (∫ z, f (c*z) ∂μ) = ∫ z, f z ∂μ

variable {μ : Measure ℂ} [IsProbabilityMeasure μ]

theorem Circular.uniform (h : Circular μ) : Uniform μ phase := by
  refine ⟨phase_unit,phase_meas,?_⟩
  intro i j
  split
  · rename_i he
    subst j
    simp only [Complex.mul_conj',norm_pow,phase_unit,one_pow]
    simp
  rename_i hne
  obtain ⟨c,hc,he⟩ := flip hne
  let f (z : ℂ) := phase z^i * conj (phase z^j)
  have ha : (fun z ↦ f (c*z)) =ᵐ[μ] fun z ↦ -f z := by
    filter_upwards [h.ne] with z hz
    unfold f
    rw [phase_mul hc hz,mul_pow,mul_pow,map_mul]
    linear_combination (phase z ^ i * conj (phase z ^ j)) * he
  have hb := h.rotC c hc f
  rw [integral_congr_ae ha,integral_neg] at hb
  have : (2:ℂ) * (∫ z, f z ∂μ) = 0 := by linear_combination -hb
  exact (mul_eq_zero.mp this).resolve_left (by norm_num)

private lemma bounded {Ω : Type*} [MeasurableSpace Ω] {ν : Measure Ω}
    [IsFiniteMeasure ν] {f : Ω → ℝ} (hm : Measurable f) (hb : ∀ x, f x ∈ Set.Icc (0:ℝ) 1) :
    Integrable f ν := by
  refine (integrable_const (1:ℝ)).mono' hm.aestronglyMeasurable ?_
  filter_upwards with x
  rw [Real.norm_eq_abs,abs_of_nonneg (hb x).1]
  exact (hb x).2

theorem Circular.mean (h : Circular μ) {f : ℂ → ℝ}
    (hm : Measurable f) (hb : ∀ x, f x ∈ Set.Icc (0:ℝ) 1) :
    (∫ z, ∫ w, f (↑‖z‖*phase w) ∂μ ∂μ) = ∫ z, f z ∂μ := by
  have he (z : ℂ) : (∫ w, f (↑‖z‖*phase w) ∂μ) = ∫ w, f (phase w*z) ∂μ := by
    rw [← h.rot _ (phase_unit z) (fun w ↦ f (↑‖z‖*phase w))]
    apply integral_congr_ae
    filter_upwards [h.ne] with w hw
    rw [phase_mul (phase_unit z) hw, ← mul_assoc, norm_phase, mul_comm z]
  have hi : Integrable (Function.uncurry (fun z w ↦ f (phase w*z))) (μ.prod μ) :=
    bounded (hm.comp ((phase_meas.comp measurable_snd).mul measurable_fst)) (fun _ ↦ hb _)
  simp_rw [he, integral_integral_swap hi, h.rot _ (phase_unit _) f]
  simp

def field (z : ℂ) : ℂ := z*↑(0.5585678+0.1428161*‖z‖^2 : ℝ)

lemma field_eq (z : ℂ) {u : ℂ} (hu : ‖u‖ = 1) :
    field (↑‖z‖*u) = visible (‖z‖^2) u := by
  unfold field visible Table.radial radius
  rw [norm_mul,hu,mul_one,Complex.norm_real,Real.norm_eq_abs,abs_of_nonneg (norm_nonneg _),
    ← mul_pow,sqrt_sq (by positivity)]
  push_cast
  ring

lemma cost_range (z d : ℂ) : cost z d ∈ Set.Icc (0:ℝ) 1 := by
  have hn (w : ℂ) : ‖ph w‖ ≤ 1 := by
    by_cases hw : w = 0
    · simp [hw,ph]
    exact (ph_unit hw).le
  have hu := (norm_sub_le (ph (z+d)) (ph (z-d))).trans (add_le_add (hn _) (hn _))
  unfold cost separation
  exact ⟨by positivity,by linarith only [pow_le_pow_left₀ (norm_nonneg _) hu 2]⟩

theorem Circular.comparison (h : Circular μ)
    (hd : ∀ t, 0 ≤ t → mass μ (fun z ↦ ‖z‖^2) t = 1-exp (-t))
    (hn : ∀ y, ∀ᵐ z ∂μ, ‖z‖^2 ≠ y) (d : ℂ) :
    (∫ u, score (d*phase u).re ∂μ) - 0.0001 ≤ ∫ z, cost (field z) d ∂μ := by
  have ht := h.ne.mono fun _ hz ↦ sq_pos_of_ne_zero (norm_ne_zero_iff.mpr hz)
  have hm : Measurable (fun z ↦ cost (field z) d) := by
    unfold cost field separation ph
    fun_prop
  rw [← h.mean hm (fun z ↦ cost_range (field z) d)]
  simp_rw [field_eq _ (phase_unit _)]
  exact fibre h.uniform ht (by fun_prop) hd hn d

/-- The remote coordinate is independent of the visible one. Only the rotated
real test must have the same expectation in all directions. -/
theorem Circular.remote (h : Circular μ)
    (hd : ∀ t, 0 ≤ t → mass μ (fun z ↦ ‖z‖^2) t = 1-exp (-t))
    (hn : ∀ y, ∀ᵐ z ∂μ, ‖z‖^2 ≠ y)
    {Ω : Type*} [MeasurableSpace Ω] {ν : Measure Ω} [IsProbabilityMeasure ν]
    {U : Ω → ℂ} (hm : Measurable U)
    (hr : ∀ c : ℂ, ‖c‖ = 1 → (∫ y, score (U y*c).re ∂ν) = ∫ y, score (U y).re ∂ν) :
    (∫ y, score (U y).re ∂ν) - 0.0001 ≤ ∫ y, ∫ z, cost (field z) (U y) ∂μ ∂ν := by
  let f (y : Ω) (z : ℂ) := score (U y*phase z).re
  let g (y : Ω) (z : ℂ) := cost (field z) (U y)
  have hi : Integrable (Function.uncurry f) (ν.prod μ) := by
    refine bounded ?_ (fun _ ↦ score_range _)
    have hp := phase_meas
    unfold Function.uncurry f score fraction
    fun_prop
  have hj : Integrable (Function.uncurry g) (ν.prod μ) := by
    refine bounded ?_ (fun _ ↦ cost_range _ _)
    unfold Function.uncurry g cost field separation ph
    fun_prop
  have he : (∫ y, ∫ z, f y z ∂μ ∂ν) = ∫ y, score (U y).re ∂ν := by
    rw [integral_integral_swap hi]
    simp_rw [f,hr _ (phase_unit _)]
    simp
  have hh : Integrable (fun y ↦ ∫ z, f y z ∂μ) ν := hi.integral_prod_left
  have hk : Integrable (fun y ↦ ∫ z, g y z ∂μ) ν := hj.integral_prod_left
  have hb := integral_mono (hh.sub (integrable_const (0.0001:ℝ))) hk
    (fun y ↦ h.comparison hd hn (U y))
  erw [integral_sub hh (integrable_const (0.0001:ℝ)), he] at hb
  simpa only [integral_const,probReal_univ,one_smul] using hb

end Grothe.LowerAnalytic.RadialTail.Angle
