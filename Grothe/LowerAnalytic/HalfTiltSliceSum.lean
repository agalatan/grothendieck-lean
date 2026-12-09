import Grothe.LowerAnalytic.HalfTiltSliceEdge
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic

/-!
# Summation by parts on a radial mesh

An upper bound h on a cell with endpoints r and s contributes h(s−r).
Collect the coefficients of each endpoint before applying interval bounds.
The errors now depend on differences of adjacent heights. No monotonicity
of the signed integrand or of the table is needed.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Real Set MeasureTheory

variable {α : Type}

def startHeight (H : α → ℤ) : List (Width × α) → ℤ
  | [] => 0
  | (_,z) :: _ => H z

def charge (H : α → ℤ) : List (Width × α) → ℤ
  | [] => 0
  | (w,z) :: zs => w.charge (H z - startHeight H zs) + charge H zs

def encodeCuts (P : SliceParam) (cs : List (ℚ × α)) : List (ℤ × α) :=
  cs.map fun c => (scale24 (P.levelQ c.1), c.2)

def crossSections (l r : ℚ) (cs : List (ℤ × α)) : List (Width × α) :=
  let L := scale24 l
  let R := scale24 r
  cs.map fun c => (width L R c.1, c.2)

/-- Heights have scale 10¹². The next cell begins exactly where this one ends. -/
def Majorizes (H : α → ℤ) (f : ℝ → ℝ) (b : ℚ) : ℚ → List (ℚ × α) → Prop
  | a, [] => a = b
  | a, (t,z) :: cs => a ≤ t ∧ (∀ s ∈ Ioc (a : ℝ) t, f s * 10^12 ≤ H z) ∧
      Majorizes H f b t cs

variable {P : SliceParam} {a b l r : ℚ} {v : ℝ} {H : α → ℤ} {f : ℝ → ℝ}
    {cs : List (ℚ × α)}

theorem Majorizes.ordered (h : Majorizes H f b a cs) : a ≤ b := by
  induction cs generalizing a with
  | nil => exact le_of_eq h
  | cons c cs ih =>
    obtain ⟨t,z⟩ := c
    exact h.1.trans (ih h.2.2)

private theorem cell_integral {t : ℚ} {z : α}
    (h : P.Good) (hat : a ≤ t) (hcell : ∀ s ∈ Ioc (a : ℝ) t, f s * 10^12 ≤ H z)
    (hi : IntegrableOn (fun y => f (h.radius v y)) (Ioc (P.edge v a) (P.edge v t))) :
    (∫ y in Ioc (P.edge v a) (P.edge v t), f (h.radius v y)) * 10^12 ≤
      (P.edge v t - P.edge v a) * (H z : ℝ) := by
  have he := h.edge_mono v (show (a : ℝ) ≤ t by exact_mod_cast hat)
  have hc : IntegrableOn (fun _ : ℝ => (H z : ℝ)) (Ioc (P.edge v a) (P.edge v t)) :=
    integrableOn_const (by simp : volume (Ioc (P.edge v a) (P.edge v t)) ≠ ⊤)
  have hle := setIntegral_mono_on (hi.mul_const (10^12 : ℝ)) hc measurableSet_Ioc
    (fun y hy => hcell _ (h.slice_mem hy))
  rwa [integral_mul_const, setIntegral_const, volume_real_Ioc_of_le he, smul_eq_mul] at hle

private theorem sum_bound (h : P.Good) (hv : v ∈ Icc (l : ℝ) r)
    (hm : Majorizes H f b a cs)
    (hi : IntegrableOn (fun y => f (h.radius v y)) (Ioc (P.edge v a) (P.edge v b))) :
    let zs := crossSections l r (P.encodeCuts cs)
    (∫ y in Ioc (P.edge v a) (P.edge v b), f (h.radius v y)) * 10^24 +
      (startHeight H zs : ℝ) * (P.edge v a * 10^12) ≤ (charge H zs : ℝ) := by
  induction cs generalizing a with
  | nil =>
    have he : a = b := hm
    simp [he, crossSections, encodeCuts, startHeight, charge]
  | cons c cs ih =>
    obtain ⟨t,z⟩ := c
    obtain ⟨hat, hc, hcs⟩ := hm
    have e₁ := h.edge_mono v (show (a : ℝ) ≤ t by exact_mod_cast hat)
    have e₂ := h.edge_mono v (show (t : ℝ) ≤ b by exact_mod_cast hcs.ordered)
    have i₁ := hi.mono_set (Ioc_subset_Ioc le_rfl e₂)
    have i₂ := hi.mono_set (Ioc_subset_Ioc e₁ le_rfl)
    have hf := cell_integral h hat hc i₁
    have he := setIntegral_union (Ioc_disjoint_Ioc_of_le le_rfl) measurableSet_Ioc i₁ i₂
    rw [Ioc_union_Ioc_eq_Ioc e₁ e₂] at he
    let zs := crossSections l r (P.encodeCuts cs)
    let w := width (scale24 l) (scale24 r) (scale24 (P.levelQ t))
    have hw := Width.charge_le (P.width_ok l r t hv) (H z - startHeight H zs)
    rw [Int.cast_sub] at hw
    have hs := ih hcs i₂
    change (∫ y in Ioc (P.edge v a) (P.edge v b), f (h.radius v y)) * 10^24 +
      (H z : ℝ) * (P.edge v a * 10^12) ≤
      ((w.charge (H z - startHeight H zs) + charge H zs : ℤ) : ℝ)
    rw [he, Int.cast_add]
    linarith only [hf, hw, hs]

theorem Majorizes.bound (h : P.Good) (hv : v ∈ Icc (l : ℝ) r) (hv0 : 0 ≤ v)
    (hm : Majorizes H f b 0 cs)
    (hi : IntegrableOn (fun y => f (h.radius v y)) (Ioc 0 (P.edge v b))) :
    (∫ y in Ioc (0 : ℝ) (P.edge v b), f (h.radius v y)) ≤
      (charge H (crossSections l r (P.encodeCuts cs)) : ℝ) / 10^24 := by
  have hz : P.edge v (0 : ℚ) = 0 := by
    rw [Rat.cast_zero, edge, level_zero, zero_sub, sqrt_eq_zero_of_nonpos (neg_nonpos.mpr hv0)]
  have he := sum_bound h hv hm (by rwa [hz])
  simp only [hz, zero_mul, mul_zero, add_zero] at he
  exact (le_div_iff₀ (by norm_num : (0 : ℝ) < 10^24)).mpr he

end Grothe.LowerAnalytic.HalfTilt.SliceParam
