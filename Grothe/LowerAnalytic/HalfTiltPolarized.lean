import Grothe.LowerAnalytic.HalfTiltProduct
import Grothe.LowerAnalytic.HalfTiltStandard
import Grothe.LowerAnalytic.HalfTiltZero

/-!
# From the polarized identities to the directional comparison

Fix the kernels once for each profile. For a nonzero remote cubic take
c = ‖q‖/√2. The two directions share a measure, the same polynomial P,
the same derivative A and the same radial variable. The interpolation
identities determine the deficit and the two linear responses. The
calculation below charges both to one deficit, using the five-slab
estimate only above energy .064 in Row 6.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory ProbabilityTheory Real Grothe.Lower

noncomputable section

/-- Scalar estimates for one fixed pair of kernels, with p = −π f′.
The two kernels take the radial variable first and the energy second. -/
structure KernelEstimates (a : TiltRow) (f g : ℝ → ℝ → ℝ) (p : ℝ → ℝ) : Prop where
  small : ∀ u, 0 < u → u ≤ 0.064 → ∀ s, 0 ≤ s →
    KernelBound Budget.standard s (f s u) (g s u) (p s / π)
  large : a = .six → RadialEnclosures f g p

def probeBudget (u : ℝ) : Budget :=
  if u ≤ 0.064 then Budget.standard else Budget.extended

variable {n : ℕ}

/-- The tail identity, the deficit formula (3) and the two polarized
identities (4) after angular averaging. Directional data are only
needed for the budget at the energy of q. -/
def Polarized (a : TiltRow) (f g : ℝ → ℝ → ℝ) (p : ℝ → ℝ)
    (q : L2G n) (c : ℝ) : Prop :=
  ∃ (Ω : Type) (_mΩ : MeasurableSpace Ω) (ν μ : Measure Ω) (A P : Ω → ℂ),
    IsFiniteMeasure μ ∧ Measurable A ∧ Measurable P ∧
    μ = ν.withDensity (fun x => ENNReal.ofReal (‖A x‖ ^ 2)) ∧
    let e := 2 * c ^ 2
    let t := fun x => c ^ 2 * ‖P x‖ ^ 2
    let v := noiseArg e t
    let γ := gaussianReal 0 1
    let σ := μ.prod γ
    Integrable (p ∘ v) σ ∧ Integrable v σ ∧ TailIdentity σ v q c ∧
    (0.064 < e → Integrable (fun z => t z.1 *
      extendedKernel (v z) (f (v z) e) (g (v z) e)) σ) ∧
    deficit a q = c ^ 4 / 3 * (∫ z, p (v z) ∂σ) ∧
    ∀ x ∈ H10 n, ∀ y ∈ Kspace n 2,
      ∃ (h₁ : Direction (probeBudget e) (ν.prod γ) c (A ∘ Prod.fst) (P ∘ Prod.fst)
          v (fun z => f (v z) e))
        (h₂ : Direction (probeBudget e) (ν.prod γ) c (A ∘ Prod.fst) (P ∘ Prod.fst)
          v (fun z => g (v z) e)),
      response a q x y = π * c^2 / (2 * √2) * (‖x‖ * h₁.response + ‖y‖ * h₂.response)

/-- No moment inequalities, integration by parts or integrated kernel
comparisons are required of the input. -/
def FlowInputs : Prop :=
  ∀ a ∈ profiles, ∃ (f g : ℝ → ℝ → ℝ) (p : ℝ → ℝ), KernelEstimates a f g p ∧
    ∀ n : ℕ, 0 < n → ∀ q ∈ H21 n, ∀ c : ℝ, 0 < c → ‖q‖^2 = 2*c^2 →
      2*c^2 ≤ a.limit → Polarized a f g p q c

private theorem combine {r c x y u v d k b : ℝ} (hb : 0 < b) (hk : b ≤ k)
    (hr : r = π * c^2 / (2 * √2) * (x * u + y * v))
    (h : π ^ 2 * c ^ 4 / 8 * (u ^ 2 + v ^ 2) ≤ b * d) :
    r ^ 2 ≤ d * (k * (x ^ 2 + y ^ 2)) := by
  have hd : 0 ≤ d := nonneg_of_mul_nonneg_right ((by positivity : 0 ≤
    π ^ 2 * c ^ 4 / 8 * (u ^ 2 + v ^ 2)).trans h) hb
  have hsq : (π * c^2 / (2 * √2))^2 = π^2 * c^4 / 8 := by
    rw [div_pow, mul_pow (2 : ℝ) (√2), Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)]
    ring
  rw [hr, mul_pow, hsq]
  have hcs : (x * u + y * v)^2 ≤ (u ^ 2 + v ^ 2) * (x ^ 2 + y ^ 2) := by
    linarith only [sq_nonneg (x*v-y*u)]
  refine (mul_le_mul_of_nonneg_left hcs (by positivity)).trans ?_
  rw [← mul_assoc, ← mul_assoc, mul_comm d k]
  exact mul_le_mul_of_nonneg_right (h.trans (mul_le_mul_of_nonneg_right hk hd)) (by positivity)

theorem variation_of_flow (h : FlowInputs) : VariationComparison := by
  intro a ha n hn q hq hlimit x hx y hy
  by_cases hzero : q = 0
  · subst q
    rw [response_zero, deficit_zero, zero_pow (by decide : 2 ≠ 0), zero_mul]
  let c := ‖q‖ / √2
  have hc : 0 < c := div_pos (norm_pos_iff.mpr hzero) (by positivity)
  have he : ‖q‖^2 = 2*c^2 := by
    unfold c
    rw [div_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)]
    ring
  rw [he] at hlimit
  obtain ⟨f, g, p, hb, hrep⟩ := h a ha
  obtain ⟨Ω, mΩ, ν, μ, A, P, hμ, hA, hP, hd, hp, hi, hflow, hF, hdef, hdir⟩ :=
    hrep n hn q hq c hc he hlimit
  specialize hdir x hx y hy
  rcases le_or_gt (2*c^2) 0.064 with hu | hu
  · have hk : 0.26 ≤ a.penalty := by
      simp only [profiles, List.mem_cons, List.not_mem_nil, or_false] at ha
      rcases ha with rfl | rfl | rfl <;>
        norm_num [TiltRow.penalty, TiltRow.six, TiltRow.seven, TiltRow.peak]
    have hstep : probeBudget (2*c^2) = Budget.standard := by
      unfold probeBudget
      rw [ite_eq_left hu]
    rw [hstep] at hdir
    obtain ⟨h₁, h₂, hr⟩ := hdir
    apply combine (by norm_num : (0 : ℝ) < 0.26) hk hr
    rw [hdef]
    exact standard_joint (f := fun s => f s (2*c^2)) (g := fun s => g s (2*c^2))
      (p := p) (hb.small _ (by positivity) hu) hu hA hP hd hn hq hc he h₁ h₂ hp hi hflow
  · have hs : a = .six := by
      simp only [profiles, List.mem_cons, List.not_mem_nil, or_false] at ha
      rcases ha with rfl | rfl | rfl
      · rfl
      · norm_num [TiltRow.seven] at hlimit
        linarith
      · norm_num [TiltRow.peak] at hlimit
        linarith
    have hk : 0.274 ≤ a.penalty := by rw [hs]; norm_num [TiltRow.penalty, TiltRow.six]
    have hmax : 2*c^2 ≤ Budget.extended.limit := by
      rw [hs] at hlimit
      norm_num [TiltRow.six, Budget.extended] at hlimit ⊢
      exact hlimit
    have hstep : probeBudget (2*c^2) = Budget.extended := by
      unfold probeBudget
      rw [ite_eq_right hu.not_ge]
    rw [hstep] at hdir
    obtain ⟨h₁, h₂, hr⟩ := hdir
    apply combine (by norm_num : (0 : ℝ) < 0.274) hk hr
    rw [hdef]
    exact (hb.large hs).joint hu.le hmax hA hP hd hn hq hc he h₁ h₂ (hF hu) hp hi hflow

end

end Grothe.LowerAnalytic.HalfTilt
