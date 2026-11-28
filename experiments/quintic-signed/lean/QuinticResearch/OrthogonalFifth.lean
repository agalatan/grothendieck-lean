import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
import Mathlib.Analysis.Complex.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Basic

/-! Exact angular cost of the two coordinates of an orthogonal phase pair.
Agent-ID: codex-a7c4 -/
namespace Grothe.LowerAnalytic.ShiftedFifth

theorem orthogonal_angular_price {a i u v b lam : ℝ}
    (hp : a*u+i*v=0) (hn : a^2+i^2+u^2+v^2=1)
    (hlam : 0 ≤ lam) (hb : 0 ≤ b) (hrel : (1+lam)*b^2=lam) :
    u^2+v^2+lam*u^2 ≤ if b ≤ |a| then 1-a^2 else (1+lam)*(1-b*|a|)^2 := by
  let y := a^2+i^2
  have hy : 0 ≤ y := add_nonneg (sq_nonneg _) (sq_nonneg _)
  have hr : 0 < 1+lam := by linarith
  have henergy : u^2+v^2=1-y := by dsimp [y]; linarith
  have hprod : (a*u)^2=(i*v)^2 := by rw [show a*u = -(i*v) by linarith]; ring
  have hprice : y*(u^2+v^2+lam*u^2)= y*(1-y)+lam*(1-y)*(y-a^2) := by
    have h : y*u^2=(1-y)*(y-a^2) := by
      rw [← henergy]
      dsimp [y]
      linear_combination hprod
    rw [mul_add, ← mul_assoc, mul_comm y lam, mul_assoc, h, henergy]
    ring
  have ha : |a|^2=a^2 := sq_abs a
  by_cases hy₀ : y=0
  · have h₁ : a=0 := by dsimp [y] at hy₀; nlinarith [sq_nonneg i, sq_nonneg a]
    rw [h₁,abs_zero]
    by_cases h : b≤0
    · have hb₀ : b=0 := le_antisymm h hb
      have hzero : lam=0 := by simpa [hb₀] using hrel.symm
      simpa [hzero, hb₀, hy₀] using henergy.le
    · simp [h]
      have hu : u^2≤1 := by nlinarith [sq_nonneg v]
      nlinarith [mul_nonneg hlam (sub_nonneg.mpr hu)]
  have hyp : 0<y := lt_of_le_of_ne hy (Ne.symm hy₀)
  split
  next h =>
    have ha₂ : b^2 ≤ a^2 := by rw [← ha]; exact pow_le_pow_left₀ hb h 2
    have he : b^2≤y := le_trans ha₂ (by dsimp [y]; nlinarith [sq_nonneg i])
    have hmul : lam≤(1+lam)*y := hrel.symm.le.trans (mul_le_mul_of_nonneg_left he hr.le)
    apply (le_of_mul_le_mul_left _ hyp)
    rw [hprice]
    have pos : 0 ≤ y-a^2 := by dsimp [y]; nlinarith [sq_nonneg i]
    nlinarith only [mul_nonneg pos (sub_nonneg.mpr hmul)]
  next _ =>
    apply (le_of_mul_le_mul_left _ hyp)
    rw [hprice]
    have ident : y*((1+lam)*(1-b*|a|)^2) - (y*(1-y)+lam*(1-y)*(y-a^2)) =
        (1+lam)*(y-b*|a|)^2 := by
      linear_combination (y-1)*a^2*hrel + (y-1)*(1+lam)*b^2*ha
    exact sub_nonneg.mp (ident ▸ mul_nonneg hr.le (sq_nonneg _))

/-- An actual pair of unimodular complex responses, expressed after a common
phase rotation. The two branch prices are attained pointwise. -/
theorem unimodular_angular_price (f g : ℂ) (hf : ‖f‖ = 1) (hg : ‖g‖ = 1)
    {b lam : ℝ} (hlam : 0 ≤ lam) (hb : 0 ≤ b) (hrel : (1+lam)*b^2=lam) :
    let a := (f.re+g.re)/2
    let u := (f.re-g.re)/2
    let v := (f.im-g.im)/2
    u^2+v^2+lam*u^2 ≤ if b ≤ |a| then 1-a^2 else (1+lam)*(1-b*|a|)^2 := by
  have one (z : ℂ) (hz : ‖z‖ = 1) : z.re^2+z.im^2=1 := by
    have h : Complex.normSq z=1 := by rw [Complex.normSq_eq_norm_sq,hz]; norm_num
    simpa [Complex.normSq_apply,pow_two] using h
  apply orthogonal_angular_price (i := (f.im+g.im)/2) _ _ hlam hb hrel
  · nlinarith only [one f hf, one g hg]
  · nlinarith only [one f hf, one g hg]

open MeasureTheory

/-- The sharp price holds almost everywhere for actual unimodular responses
under an arbitrary common unit phase depending on the Gaussian sample. -/
theorem phase_pair_angular_price_ae {X : Type*} [MeasurableSpace X] {μ : Measure X}
    {f g φ : X → ℂ} (hf : ∀ᵐ x ∂μ, ‖f x‖=1) (hg : ∀ᵐ x ∂μ, ‖g x‖=1)
    (hφ : ∀ᵐ x ∂μ, ‖φ x‖=1) {b lam : ℝ}
    (hlam : 0 ≤ lam) (hb : 0 ≤ b) (hrel : (1+lam)*b^2=lam) :
    ∀ᵐ x ∂μ, let a := ((φ x*f x).re+(φ x*g x).re)/2
              let u := ((φ x*f x).re-(φ x*g x).re)/2
              let v := ((φ x*f x).im-(φ x*g x).im)/2
              u^2+v^2+lam*u^2 ≤ if b ≤ |a| then 1-a^2 else (1+lam)*(1-b*|a|)^2 := by
  filter_upwards [hf,hg,hφ] with x hf₁ hg₁ hp
  exact unimodular_angular_price (φ x*f x) (φ x*g x)
    (by simp [hp,hf₁]) (by simp [hp,hg₁]) hlam hb hrel

end Grothe.LowerAnalytic.ShiftedFifth
#print axioms Grothe.LowerAnalytic.ShiftedFifth.orthogonal_angular_price
#print axioms Grothe.LowerAnalytic.ShiftedFifth.unimodular_angular_price
#print axioms Grothe.LowerAnalytic.ShiftedFifth.phase_pair_angular_price_ae
