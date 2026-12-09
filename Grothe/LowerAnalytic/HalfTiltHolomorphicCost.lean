import Grothe.LowerAnalytic.HalfTiltHolomorphicProduct

/-!
# Integrable direction costs and radial kernels

Every polynomial moment of |W|² times the noisy argument is finite when
W has a uniform polynomial majorant on the stage. Applying this to H and
A handles an affine cost and the square of a linearly growing kernel.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

open MeasureTheory ProbabilityTheory

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic

variable {n : ℕ} {W : Stage n → ℂ}

theorem Controlled.pow (hw : Controlled W) (k : ℕ) :
    Controlled (fun z ↦ W z ^ k) :=
  ⟨hw.meas.pow_const k, hw.bound.pow k⟩

namespace Flow

variable (f : Flow n) (c : ℝ) (p₀ : Profile) (b : Budget)

theorem norm_moment (hw : Controlled W) (k : ℕ) :
    Integrable (fun z ↦ ‖W z‖^2 * (‖f.stageP z‖^2)^k) (stageLaw n) := by
  have hi := (hw.norm_sq.mul (f.controlled_P.norm_sq.pow k)).integrable
  refine hi.re.congr (Filter.Eventually.of_forall fun z ↦ ?_)
  change (((‖W z‖^2 : ℝ) : ℂ) * ((‖f.stageP z‖^2 : ℝ) : ℂ)^k).re = _
  rw [← Complex.ofReal_pow, ← Complex.ofReal_mul, Complex.ofReal_re]

theorem argument_moment (hw : Controlled W) (k : ℕ) :
    Integrable (fun z : Stage n × ℝ ↦ ‖W z.1‖^2 * f.argument c z ^ k) (noisyLaw n) := by
  simp only [argument, mul_pow, add_pow, Finset.mul_sum]
  refine integrable_finsetSum _ fun i _ ↦ ?_
  have hi := (f.norm_moment hw i).mul_prod (integrable_pow_gaussian (2*(k-i)))
  refine (hi.const_mul ((c^2)^k * (k.choose i : ℝ))).congr (Filter.Eventually.of_forall fun z ↦ ?_)
  dsimp only
  rw [pow_mul]
  ring

theorem cost_integrable (hw : Controlled W) :
    Integrable (fun z : Stage n × ℝ ↦ ‖W z.1‖^2 * b.weight (f.argument c z)) (noisyLaw n) := by
  have hi := (f.argument_moment c hw 0).const_mul b.offset
  have hj := (f.argument_moment c hw 1).const_mul b.slope
  refine (hi.add hj).congr (Filter.Eventually.of_forall fun z ↦ ?_)
  simp only [Pi.add_apply, Budget.weight]
  ring

private theorem argument_nonneg (z : Stage n × ℝ) : 0 ≤ f.argument c z := by
  unfold argument
  positivity

private theorem physical_bound (u : ℝ) :
    ∃ B : ℝ, ∀ t : ℝ, 0 ≤ t → |p₀.physical t u| ≤ B * (1+t) := by
  let M := p₀.bound
  have hm : 0 ≤ M := (abs_nonneg _).trans (p₀.b₀ 0)
  refine ⟨(4 + 5*|u|) * M, fun t ht ↦ ?_⟩
  have he : p₀.physical t u = ((-4)*p₀.d t + 5*u*p₀.d₂ t) +
      t * ((-2)*p₀.d₂ t + 2*u*p₀.d₃ t) := by
    unfold Profile.physical Profile.ell' Profile.ell''
    ring
  rw [he]
  refine (abs_add_le _ _).trans ?_
  rw [abs_mul t, abs_of_nonneg ht, mul_add, mul_one, mul_comm _ t]
  refine add_le_add ?_ (mul_le_mul_of_nonneg_left ?_ ht)
  · refine (abs_add_le _ _).trans ?_
    rw [abs_mul, abs_mul, abs_mul]
    norm_num
    have hu := mul_le_mul_of_nonneg_left (p₀.b₂ t) (abs_nonneg u)
    change _ ≤ (4 + 5 * |u|) * p₀.bound
    linarith [p₀.b₁ t]
  · refine (abs_add_le _ _).trans ?_
    rw [abs_mul, abs_mul, abs_mul]
    norm_num
    have hu := mul_le_mul_of_nonneg_left (p₀.b₃ t) (abs_nonneg u)
    have hmu := mul_nonneg (abs_nonneg u) hm
    change _ ≤ (4 + 5 * |u|) * p₀.bound
    unfold M at hm hmu
    linarith [p₀.b₂ t]

theorem kernel_integrable :
    Integrable (fun z : Stage n × ℝ ↦ ‖f.stageA z.1‖^2 * (f.argument c z *
      p₀.physical (f.argument c z) (2*c^2)^2 / b.weight (f.argument c z))) (noisyLaw n) := by
  obtain ⟨B, hB⟩ := physical_bound p₀ (2*c^2)
  have hi := f.argument_moment c f.controlled_A
  have hj := ((hi 1).add (((hi 2).const_mul 2).add (hi 3))).mul_const (B^2 / b.offset)
  refine hj.mono' ?_ (Filter.Eventually.of_forall fun z ↦ ?_)
  · have hm := f.measurable_argument c
    have ha := f.controlled_A.meas
    have hc : Continuous (fun t ↦ p₀.physical t (2*c^2)) := by
      have := p₀.cont_d
      have := p₀.cont_d₂
      have := p₀.cont
      unfold Profile.physical Profile.ell' Profile.ell''
      fun_prop
    have hk := hc.measurable.comp hm
    unfold Budget.weight
    exact (by fun_prop : Measurable _).aestronglyMeasurable
  · have hv := f.argument_nonneg c z
    have hw := b.weight_pos hv
    have ho : b.offset ≤ b.weight (f.argument c z) :=
      le_add_of_nonneg_right (mul_nonneg b.slope_nonneg hv)
    have hk := pow_le_pow_left₀ (abs_nonneg _) (hB _ hv) 2
    rw [sq_abs] at hk
    simp only [Real.norm_eq_abs, Pi.add_apply]
    rw [abs_of_nonneg (by positivity)]
    refine (mul_le_mul_of_nonneg_left (div_le_div₀
      (by positivity) (mul_le_mul_of_nonneg_left hk hv) b.offset_pos ho) (sq_nonneg _)).trans ?_
    exact le_of_eq (by ring)

end Flow

end Grothe.LowerAnalytic.HalfTilt.Holomorphic
