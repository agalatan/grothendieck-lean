import Grothe.LowerAnalytic.HalfTiltSectorPanelTree

/-!
# Exact integrals of the adaptive panel weights

The mirrored cell prices annihilate every sine moment. Each cosine
moment is a finite sum of normalized angular and radial integrals.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel

open Real MeasureTheory GrotheKernel

noncomputable section

def Tree.moment (t : Tree) (i p : ℕ) (k : ℤ) : ℝ :=
  t.fold Cell.root (fun c q ↦ (q.wt i : ℝ) * (radI c.lo c.hi p * (2 * angC c.a c.b k))) +
    (if i = 0 ∧ k = 0 then tailI 6 p else 0)

private def angular (g : ℝ → ℝ) (c : Cell) : ℝ :=
  1/(2*π) * ((∫ x in c.a..c.b, g x) + ∫ x in c.a..c.b, g (-x))

private def Test (g : ℝ → ℝ) (p : ℕ) : Prop :=
  ∀ f : ℂ → ℝ, Measurable f → (∀ z, |f z| ≤ 1) →
    Integrable (fun z ↦ f z * (‖z‖^p * g z.arg)) gaussC

private theorem cell_integral (g : ℝ → ℝ) (hg : Measurable g) (p : ℕ) (ht : Test g p)
    (c : Cell) (hc : c.Valid) :
    Integrable (fun z ↦ c.ind z * (‖z‖^p * g z.arg)) gaussC ∧
    (∫ z, c.ind z * (‖z‖^p * g z.arg) ∂gaussC) = radI c.lo c.hi p * angular g c := by
  obtain ⟨hl,hm,hu⟩ := hc.angles
  have ha : 0 ≤ (c.lo : ℝ) := by exact_mod_cast hc.1
  have hb : (c.lo : ℝ) ≤ c.hi := by exact_mod_cast hc.2.1
  have h₁ := ht _ (measurable_cellInd c.lo c.hi c.a c.b) (abs_cellInd_le _ _ _ _)
  have h₂ := ht _ (measurable_cellInd c.lo c.hi (-c.b) (-c.a)) (abs_cellInd_le _ _ _ _)
  simp only [Cell.ind, add_mul]
  refine ⟨h₁.add h₂, ?_⟩
  rw [integral_add h₁ h₂, integral_cell g hg p ha hb hl hm (hu.trans pi_pos.le),
    integral_cell g hg p ha hb (neg_le_neg (hu.trans pi_pos.le))
      (neg_le_neg hm) (by linarith only [hl]), radI_eq, angular, intervalIntegral.integral_comp_neg]
  ring

private def localWeight (t : Tree) (c : Cell) (i : ℕ) (z : ℂ) : ℝ :=
  t.fold c (fun d q ↦ d.ind z * (q.wt i : ℝ))

private theorem local_integral (g : ℝ → ℝ) (hg : Measurable g) (p : ℕ) (ht : Test g p)
    (i : ℕ) (t : Tree) (c : Cell) (hc : c.Valid) :
    Integrable (fun z ↦ localWeight t c i z * (‖z‖^p * g z.arg)) gaussC ∧
    (∫ z, localWeight t c i z * (‖z‖^p * g z.arg) ∂gaussC) =
      t.fold c (fun d q ↦ (q.wt i : ℝ) * (radI d.lo d.hi p * angular g d)) := by
  induction t generalizing c with
  | leaf q =>
    obtain ⟨h₁,h₂⟩ := cell_integral g hg p ht c hc
    have e (z : ℂ) : localWeight (.leaf q) c i z * (‖z‖^p * g z.arg) =
        (q.wt i : ℝ) * (c.ind z * (‖z‖^p * g z.arg)) := by
      rw [localWeight, Tree.fold, mul_comm (c.ind z), mul_assoc]
    simp_rw [e]
    refine ⟨h₁.const_mul _, ?_⟩
    rw [integral_const_mul, h₂, Tree.fold]
  | split r x y ihx ihy =>
    obtain ⟨hl,hr⟩ := hc.children r
    obtain ⟨xl,xr⟩ := ihx _ hl
    obtain ⟨yl,yr⟩ := ihy _ hr
    have e (z : ℂ) : localWeight (.split r x y) c i z =
        localWeight x (c.left r) i z + localWeight y (c.right r) i z := by
      simp only [localWeight, Tree.fold]
    simp only [e, add_mul]
    refine ⟨xl.add yl, ?_⟩
    rw [integral_add xl yl, xr, yr, Tree.fold]

private theorem weighted (g : ℝ → ℝ) (hg : Measurable g) (p : ℕ) (ht : Test g p)
    (i : ℕ) (t : Tree) :
    Integrable (fun z ↦ t.weight i z * (‖z‖^p * g z.arg)) gaussC ∧
    (∫ z, t.weight i z * (‖z‖^p * g z.arg) ∂gaussC) =
      t.fold Cell.root (fun c q ↦ (q.wt i : ℝ) * (radI c.lo c.hi p * angular g c)) +
      (if i = 0 then tailI 6 p * (1/(2*π)) * ∫ x in (-π)..π, g x else 0) := by
  obtain ⟨h₁,h₂⟩ := local_integral g hg p ht i t Cell.root Cell.root_valid
  have h₃ := ht _ (measurable_tailInd 6) (abs_tailInd_le _)
  have e (z : ℂ) : t.weight i z =
      localWeight t Cell.root i z + (if i = 0 then tailInd 6 z else 0) := rfl
  by_cases hi : i = 0
  · simp only [e, ite_eq_left hi, add_mul]
    refine ⟨h₁.add h₃, ?_⟩
    rw [integral_add h₁ h₃, h₂, integral_tail g hg p (by norm_num : (0 : ℝ) < 6), tailI_eq]
    ring
  · simpa only [e, ite_eq_right hi, add_zero] using And.intro h₁ h₂

private theorem cos_test (p : ℕ) (k : ℤ) : Test (fun x ↦ cos (k*x)) p := by
  intro f hf hb
  simpa [ptVal] using integrable_ind_mul_ptVal hf hb ⟨p, k, KQ.ofRat 1, KQ.zero⟩

private theorem sin_test (p : ℕ) (k : ℤ) : Test (fun x ↦ sin (k*x)) p := by
  intro f hf hb
  simpa [ptVal] using integrable_ind_mul_ptVal hf hb ⟨p, k, KQ.zero, KQ.ofRat 1⟩

theorem Tree.integrable_cos (t : Tree) (i p : ℕ) (k : ℤ) :
    Integrable (fun z : ℂ ↦ t.weight i z * (‖z‖^p * cos (k*z.arg))) gaussC :=
  (weighted (fun x ↦ cos (k*x)) (by fun_prop) p (cos_test p k) i t).1

theorem Tree.integrable_sin (t : Tree) (i p : ℕ) (k : ℤ) :
    Integrable (fun z : ℂ ↦ t.weight i z * (‖z‖^p * sin (k*z.arg))) gaussC :=
  (weighted (fun x ↦ sin (k*x)) (by fun_prop) p (sin_test p k) i t).1

private theorem fold_zero (t : Tree) (c : Cell) : t.fold c (fun _ _ ↦ (0 : ℝ)) = 0 := by
  induction t generalizing c with
  | leaf => rw [Tree.fold]
  | split _ _ _ ihx ihy => rw [Tree.fold, ihx, ihy, zero_add]

theorem Tree.integral_sin_eq_zero (t : Tree) (i p : ℕ) (k : ℤ) :
    (∫ z, t.weight i z * (‖z‖^p * sin (k*z.arg)) ∂gaussC) = 0 := by
  rw [(weighted (fun x ↦ sin (k*x)) (by fun_prop) p (sin_test p k) i t).2]
  simp only [angular, mul_neg, sin_neg, intervalIntegral.integral_neg, add_neg_cancel,
    integral_sin_int_mul, mul_zero, fold_zero, ite_self, zero_add]

theorem Tree.integral_cos (t : Tree) (i p : ℕ) (k : ℤ) :
    (∫ z, t.weight i z * (‖z‖^p * cos (k*z.arg)) ∂gaussC) = t.moment i p k := by
  rw [(weighted (fun x ↦ cos (k*x)) (by fun_prop) p (cos_test p k) i t).2, Tree.moment]
  have h (c : Cell) : angular (fun x ↦ cos (k*x)) c = 2 * angC c.a c.b k := by
    simp only [angular, angC, mul_neg, cos_neg]
    ring
  simp only [h, integral_cos_int_mul]
  congr 1
  have hp := pi_ne_zero
  by_cases hi : i = 0
  · by_cases hk : k = 0
    · simp only [hi, hk, and_self, ↓reduceIte]
      field_simp
    · simp [hi, hk]
  · simp [hi]

end

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel
