import Grothe.Lower.Basic
import Mathlib.Analysis.SpecialFunctions.ImproperIntegrals

/-!
# Comparing the two kernels of the Gaussian deficit identity

The squared radius of the visible cubic is t (A + B t)². Lower sums on just
five intervals suffice for small radii. One interval suffices on the rest of
the positive part of the test kernel.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail

open Real Set MeasureTheory

def kernel (a s : ℝ) : ℝ := 6*a*(a-s)/(a+s)^4

def combined (s : ℝ) : ℝ := 0.095*kernel 0.01 s + 0.895*kernel 0.126025 s

private theorem peak {a s : ℝ} (ha : 0 < a) (hs : 0 ≤ s) :
    kernel a s ≤ 6/a^2 := by
  calc
    _ ≤ 6*a*a/a^4 := by
      unfold kernel
      apply div_le_div₀
      · positivity
      · exact mul_le_mul_of_nonneg_left (sub_le_self _ hs) (by positivity)
      · positivity
      · exact pow_le_pow_left₀ ha.le (le_add_of_nonneg_right hs) 4
    _ = _ := by field_simp

private theorem far {a s : ℝ} (ha : a ≤ s) (h : 0 ≤ a) : kernel a s ≤ 0 :=
  div_nonpos_of_nonpos_of_nonneg
    (mul_nonpos_of_nonneg_of_nonpos (by positivity) (sub_nonpos.mpr ha)) (by positivity)

theorem kernel_comparison {s p : ℝ} (hs : 0 ≤ s) (hp : 0 ≤ p)
    (h₁ : s ≤ 0.01 → 8.9 ≤ p) (h₂ : s ≤ 0.127 → 1.21 ≤ p) :
    combined s ≤ 690*p := by
  unfold combined
  rcases le_total s 0.01 with h | h
  · linarith only [h₁ h, peak (a := 0.01) (by norm_num) hs,
      peak (a := 0.126025) (by norm_num) hs]
  have h₃ := far h (by norm_num)
  rcases le_total s 0.127 with k | k
  · linarith only [h₂ k, h₃, peak (a := 0.126025) (by norm_num) hs]
  linarith only [hp, h₃, far (a := 0.126025) (by linarith) (by norm_num) (s := s)]

namespace Density

def a (t : ℝ) := 0.5585678 + 0.1428161*t
def b (t : ℝ) := 0.5585678 + 3*0.1428161*t
def factor (t : ℝ) := (1 + 0.1428161/a t + 3*0.1428161/b t)/(a t*b t)^2
def integrand (t : ℝ) := 2*exp (-t)*factor t

private theorem apos {t : ℝ} (ht : 0 ≤ t) : 0 < a t := by unfold a; positivity
private theorem bpos {t : ℝ} (ht : 0 ≤ t) : 0 < b t := by unfold b; positivity

theorem nonneg {t : ℝ} (ht : 0 ≤ t) : 0 ≤ integrand t := by
  unfold integrand factor
  have ha := apos ht
  have hb := bpos ht
  positivity

private theorem factor_le {t u : ℝ} (ht : 0 ≤ t) (hu : t ≤ u) : factor u ≤ factor t := by
  have ht' := ht.trans hu
  have ha := apos ht
  have hb := bpos ht
  have ha' := apos ht'
  have hb' := bpos ht'
  have h₁ : a t ≤ a u := by unfold a; linarith
  have h₂ : b t ≤ b u := by unfold b; linarith
  unfold factor
  gcongr

private theorem upto {t u : ℝ} (ht : 0 ≤ t) (hu : 0 ≤ u) (h : t*(a t)^2 ≤ u*(a u)^2) :
    t ≤ u := by
  by_contra! h'
  have h₀ : a u ≤ a t := by unfold a; linarith
  have ha := apos hu
  have hh := mul_lt_mul_of_pos_right h' (sq_pos_of_pos ha)
  exact (not_lt_of_ge h) (hh.trans_le (mul_le_mul_of_nonneg_left
    (pow_le_pow_left₀ ha.le h₀ 2) ht))

private theorem lower {t u : ℝ} (ht : 0 ≤ t) (hu : 0 ≤ u) (h : t*(a t)^2 ≤ u*(a u)^2) :
    2*(1-u)*factor u ≤ integrand t := by
  have htu := upto ht hu h
  have h₁ : 1-u ≤ exp (-t) := by linarith only [htu, Real.add_one_le_exp (-t)]
  have h₂ : 0 ≤ factor u := by
    have ha := apos hu
    have hb := bpos hu
    unfold factor
    positivity
  unfold integrand
  exact mul_le_mul (mul_le_mul_of_nonneg_left h₁ (by norm_num)) (factor_le ht htu) h₂ (by positivity)

variable {s : ℝ} {r : ℝ → ℝ}

structure Radius (s : ℝ) (r : ℝ → ℝ) : Prop where
  pos : ∀ y, 0 ≤ r y
  eq : ∀ y, r y*(a (r y))^2 = s+y^2
  int : IntegrableOn (fun y ↦ integrand (r y)) (Ioi 0)

def tail (r : ℝ → ℝ) (x : ℝ) := ∫ y in Ioi x, integrand (r y)

private theorem tail_pos (hr : Radius s r) (x : ℝ) : 0 ≤ tail r x :=
  setIntegral_nonneg measurableSet_Ioi (fun y _ ↦ nonneg (hr.pos y))

private theorem step (hr : Radius s r) {x z u w v : ℝ}
    (hs : s ≤ v) (hx : 0 ≤ x) (hz : x ≤ z) (hu : 0 ≤ u)
    (h : v+z^2 ≤ u*(a u)^2) (hw : w ≤ (z-x)*(2*(1-u)*factor u)) :
    w + tail r z ≤ tail r x := by
  have ih := hr.int.mono_set (Ioi_subset_Ioi hx)
  have i₁ := ih.mono_set (Ioc_subset_Ioi_self : Ioc x z ⊆ Ioi x)
  have i₂ := ih.mono_set (Ioi_subset_Ioi hz)
  have hc : IntegrableOn (fun _ : ℝ ↦ 2*(1-u)*factor u) (Ioc x z) :=
    integrableOn_const (by simp : volume (Ioc x z) ≠ ⊤)
  have he := setIntegral_mono_on hc i₁ measurableSet_Ioc (fun y hy ↦
    lower (hr.pos y) hu (by
      rw [hr.eq]
      exact (add_le_add hs (pow_le_pow_left₀ (hx.trans hy.1.le) hy.2 2)).trans h))
  rw [setIntegral_const, volume_real_Ioc_of_le hz, smul_eq_mul] at he
  unfold tail
  rw [← Ioc_union_Ioi_eq_Ioi hz, setIntegral_union Ioc_disjoint_Ioi_same measurableSet_Ioi i₁ i₂]
  exact add_le_add (hw.trans he) le_rfl

/-- All six rectangles use only the global tangent 1-t to exp(-t). -/
theorem bound (hs : 0 ≤ s) (hr : Radius s r) : combined s ≤ 690*tail r 0 := by
  refine kernel_comparison hs (tail_pos hr _) ?_ ?_
  · intro h
    have h₁ := step hr (x := 0) (z := 0.1) (u := 0.063) (w := 3.36) h
      (by norm_num) (by norm_num) (by norm_num) (by norm_num [a]) (by norm_num [factor,a,b])
    have h₂ := step hr (x := 0.1) (z := 0.2) (u := 0.149) (w := 2.52) h
      (by norm_num) (by norm_num) (by norm_num) (by norm_num [a]) (by norm_num [factor,a,b])
    have h₃ := step hr (x := 0.2) (z := 0.3) (u := 0.28) (w := 1.63) h
      (by norm_num) (by norm_num) (by norm_num) (by norm_num [a]) (by norm_num [factor,a,b])
    have h₄ := step hr (x := 0.3) (z := 0.4) (u := 0.441) (w := 0.93) h
      (by norm_num) (by norm_num) (by norm_num) (by norm_num [a]) (by norm_num [factor,a,b])
    have h₅ := step hr (x := 0.4) (z := 0.5) (u := 0.621) (w := 0.46) h
      (by norm_num) (by norm_num) (by norm_num) (by norm_num [a]) (by norm_num [factor,a,b])
    linarith only [h₁,h₂,h₃,h₄,h₅,tail_pos hr 0.5]
  · intro h
    have h₁ := step hr (x := 0) (z := 0.1) (u := 0.367) (w := 1.21) h
      (by norm_num) (by norm_num) (by norm_num) (by norm_num [a]) (by norm_num [factor,a,b])
    linarith only [h₁,tail_pos hr 0.1]

end Density

end Grothe.LowerAnalytic.RadialTail
