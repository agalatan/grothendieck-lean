import Grothe.LowerAnalytic.HalfTiltCells
import Grothe.LowerAnalytic.HalfTiltExtended
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# Scalar certificates for the extended Row 6 slabs

The interval inputs are signed bounds on π times each affine kernel.
For the lower estimate we square only positive lower bounds common to
both energy endpoints. For the upper estimate we use convexity of the
squared norm in the energy. The rational tests follow `extended.py`,
Appendix A.2 of the half-tilt GLOBAL.txt.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Real Set

/-- Scaled signed endpoints, in the order returned by `extended.py`. -/
structure KernelBox where
  lo₁ : ℚ
  hi₁ : ℚ
  lo₂ : ℚ
  hi₂ : ℚ

namespace KernelBox

def Encloses (B : KernelBox) (x y : ℝ) : Prop :=
  π * x ∈ Icc (B.lo₁ : ℝ) B.hi₁ ∧ π * y ∈ Icc (B.lo₂ : ℝ) B.hi₂

/-- Recenter the signed enclosure from energies 0 and .098 to energy u. -/
def atEnergy (B C : KernelBox) (u : ℚ) : KernelBox :=
  let mix := fun x y => (1 - u / 0.098) * x + (u / 0.098) * y
  ⟨mix B.lo₁ C.lo₁, mix B.hi₁ C.hi₁, mix B.lo₂ C.lo₂, mix B.hi₂ C.hi₂⟩

def lowerSq (B C : KernelBox) : ℚ :=
  max 0 (min B.lo₁ C.lo₁) ^ 2 + max 0 (min B.lo₂ C.lo₂) ^ 2

def upperSq (B : KernelBox) : ℚ :=
  max |B.lo₁| |B.hi₁| ^ 2 + max |B.lo₂| |B.hi₂| ^ 2

def weighted (v q : ℚ) : ℚ := 3 * q / (16 * (0.9412 + 0.16 * v))

private theorem weighted_cast (v q : ℚ) :
    (weighted v q : ℝ) = 3 * (q : ℝ) / (16 * Budget.extended.weight v) := by
  norm_num [weighted, Budget.weight, Budget.extended]

private theorem denominator_mono {a v : ℝ} (h : a ≤ v) :
    16 * Budget.extended.weight a ≤ 16 * Budget.extended.weight v :=
  mul_le_mul_of_nonneg_left (add_le_add_right
    (mul_le_mul_of_nonneg_left h Budget.extended.slope_nonneg) _) (by norm_num)

private theorem component_upper {a b x : ℝ} (h : x ∈ Icc a b) :
    x ^ 2 ≤ max |a| |b| ^ 2 := by
  have hh : |x| ≤ max |a| |b| := by
    refine abs_le.mpr ⟨?_, h.2.trans ((le_abs_self b).trans (le_max_right _ _))⟩
    exact (neg_le_neg (le_max_left _ _)).trans ((neg_abs_le a).trans h.1)
  simpa only [sq_abs] using pow_le_pow_left₀ (abs_nonneg x) hh 2

private theorem component_lower {a b x y t : ℝ} (hx : a ≤ x) (hy : b ≤ y)
    (ht : t ∈ Icc (0 : ℝ) 1) :
    max 0 (min a b) ^ 2 ≤ ((1 - t) * x + t * y) ^ 2 := by
  rcases le_total (min a b) 0 with h | h
  · rw [max_eq_left h, zero_pow (by decide : 2 ≠ 0)]
    exact sq_nonneg _
  rw [max_eq_right h]
  apply pow_le_pow_left₀ h
  linarith only [mul_le_mul_of_nonneg_left ((min_le_left a b).trans hx) (sub_nonneg.mpr ht.2),
    mul_le_mul_of_nonneg_left ((min_le_right a b).trans hy) ht.1]

theorem Encloses.upper {B : KernelBox} {x y v : ℝ} {a : ℚ}
    (h : B.Encloses x y) (ha : 0 ≤ a) (hv : (a : ℝ) ≤ v) :
    extendedKernel v x y ≤ weighted a B.upperSq := by
  rw [weighted_cast]
  have hw := Budget.extended.weight_pos (show (0 : ℝ) ≤ a by exact_mod_cast ha)
  have he : (π * x) ^ 2 + (π * y) ^ 2 ≤ (B.upperSq : ℝ) := by
    simpa only [upperSq, Rat.cast_add, Rat.cast_pow, Rat.cast_max, Rat.cast_abs] using
      add_le_add (component_upper h.1) (component_upper h.2)
  exact div_le_div₀ (mul_nonneg (by norm_num) ((by positivity : 0 ≤
    (π * x) ^ 2 + (π * y) ^ 2).trans he)) (mul_le_mul_of_nonneg_left he (by norm_num))
      (by positivity) (denominator_mono hv)

theorem Encloses.lower {B C : KernelBox} {x y X Y v t : ℝ} {b : ℚ}
    (h : B.Encloses x y) (h' : C.Encloses X Y)
    (ht : t ∈ Icc (0 : ℝ) 1) (hv : 0 ≤ v) (hb : v ≤ b) :
    (weighted b (B.lowerSq C) : ℝ) ≤
      extendedKernel v ((1-t)*x + t*X) ((1-t)*y + t*Y) := by
  rw [weighted_cast]
  have hw := Budget.extended.weight_pos hv
  have he := add_le_add (component_lower h.1.1 h'.1.1 ht) (component_lower h.2.1 h'.2.1 ht)
  unfold extendedKernel
  refine div_le_div₀ (by positivity) (mul_le_mul_of_nonneg_left ?_ (by norm_num))
    (by positivity) (denominator_mono hb)
  simpa only [lowerSq, Rat.cast_add, Rat.cast_pow, Rat.cast_max, Rat.cast_min,
    Rat.cast_zero, mul_add, mul_left_comm π (1 - t), mul_left_comm π t] using he

end KernelBox

private theorem sq_interpolate {t : ℝ} (ht : t ∈ Icc (0 : ℝ) 1) (x y : ℝ) :
    ((1-t)*x + t*y)^2 ≤ (1-t)*x^2 + t*y^2 := by
  linarith only [mul_nonneg (mul_nonneg (sub_nonneg.mpr ht.2) ht.1) (sq_nonneg (x-y))]

theorem extendedKernel_interpolate {v t : ℝ} (hv : 0 ≤ v) (ht : t ∈ Icc (0 : ℝ) 1)
    (x y X Y : ℝ) :
    extendedKernel v ((1-t)*x + t*X) ((1-t)*y + t*Y) ≤
      (1-t) * extendedKernel v x y + t * extendedKernel v X Y := by
  have hw := Budget.extended.weight_pos hv
  unfold extendedKernel
  rw [← mul_div_assoc, ← mul_div_assoc, ← add_div]
  apply div_le_div_of_nonneg_right _ (by positivity)
  linarith only [sq_interpolate ht (π*x) (π*X), sq_interpolate ht (π*y) (π*Y)]

/-- Right side of the upper test, rounded down at the left radial endpoint. -/
def slabRhs (a p : ℚ) : ℚ :=
  0.274 * p + 0.000035 * (if 0 ≤ a - 4.459 then 3 else 22/7) * (a - 4.459)

theorem slabRhs_le {a p : ℚ} {v P : ℝ} (hv : (a : ℝ) ≤ v) (hp : (p : ℝ) ≤ P) :
    (slabRhs a p : ℝ) ≤ 0.274 * P + 0.000035 * π * (v - 4.459) := by
  have hd := mul_le_mul_of_nonneg_left hv pi_pos.le
  unfold slabRhs
  split
  · rename_i h
    have hs : (0 : ℝ) ≤ (a : ℝ) - 4.459 := by
      simpa only [Rat.cast_sub, Rat.cast_ofScientific] using (Rat.cast_nonneg (K := ℝ)).mpr h
    norm_num
    linarith only [hp, hd, mul_le_mul_of_nonneg_right pi_gt_three.le hs]
  · rename_i h
    have hs : (a : ℝ) - 4.459 ≤ 0 := by
      simpa only [Rat.cast_sub, Rat.cast_ofScientific] using
        (Rat.cast_nonpos (K := ℝ)).mpr (le_of_not_ge h)
    norm_num
    linarith only [hp, hd, mul_le_mul_of_nonpos_right
      (show π ≤ 22 / 7 by linarith only [pi_lt_d4]) hs]

/-- The backward recurrence can be rounded down by any amount preserving
monotonicity. Only this one-sided comparison enters the lower test. -/
theorem backward_slab_le {d u L y z : ℚ} (hd : 0 < d) (hu : 0 ≤ u)
    (hy : y ≤ (d * L + u * z) / (d + u)) :
    y - u * ((z - y) / d) ≤ L := by
  rw [le_div_iff₀ (by positivity : 0 < d + u)] at hy
  rw [← mul_div_assoc, sub_le_iff_le_add, ← sub_le_iff_le_add', le_div_iff₀ hd]
  linarith only [hy]

/-- The script stores twelve decimal places in the left height. -/
def backwardHeight (d u L z : ℚ) : ℚ :=
  (⌊((d * L + u * z) / (d + u)) * 10^12⌋ : ℚ) / 10^12

theorem backwardHeight_le {d u L z : ℚ} (hd : 0 < d) (hu : 0 ≤ u) :
    backwardHeight d u L z - u * ((z - backwardHeight d u L z) / d) ≤ L := by
  apply backward_slab_le hd hu
  exact (div_le_iff₀ (by norm_num : (0 : ℚ) < 10^12)).mpr (Int.floor_le _)

/-- A signed kernel depends affinely on the slab parameter. -/
def EnergyAffine (f : ℝ → ℝ) : Prop := ∃ x y : ℝ, ∀ u, f u = x + u * y

theorem EnergyAffine.mix {f : ℝ → ℝ} (hf : EnergyAffine f) {u a b t : ℝ}
    (hu : u = (1-t)*a + t*b) : f u = (1-t)*f a + t*f b := by
  obtain ⟨x, y, h⟩ := hf
  rw [h, h, h, hu]
  ring

private theorem mix_mem {a b c d x y t : ℝ}
    (hx : x ∈ Icc a b) (hy : y ∈ Icc c d) (ht : t ∈ Icc (0 : ℝ) 1) :
    (1-t)*x + t*y ∈ Icc ((1-t)*a + t*c) ((1-t)*b + t*d) := by
  have ht' := sub_nonneg.mpr ht.2
  exact ⟨add_le_add (mul_le_mul_of_nonneg_left hx.1 ht') (mul_le_mul_of_nonneg_left hy.1 ht.1),
    add_le_add (mul_le_mul_of_nonneg_left hx.2 ht') (mul_le_mul_of_nonneg_left hy.2 ht.1)⟩

theorem KernelBox.Encloses.atEnergy {B C : KernelBox} {f g : ℝ → ℝ}
    (h : B.Encloses (f 0) (g 0)) (h' : C.Encloses (f 0.098) (g 0.098))
    (hf : EnergyAffine f) (hg : EnergyAffine g) {u : ℚ} (hu : u ∈ Icc (0 : ℚ) 0.098) :
    (B.atEnergy C u).Encloses (f u) (g u) := by
  have ht : (u : ℝ) / 0.098 ∈ Icc (0 : ℝ) 1 := by
    have hu' : (u : ℝ) ≤ 0.098 := by
      simpa only [Rat.cast_ofScientific] using (Rat.cast_le (K := ℝ)).mpr hu.2
    exact ⟨div_nonneg (by exact_mod_cast hu.1) (by norm_num),
      (div_le_one (by norm_num : (0 : ℝ) < 0.098)).mpr hu'⟩
  have he : (u : ℝ) = (1 - (u : ℝ) / 0.098)*0 + ((u : ℝ) / 0.098)*0.098 := by ring
  unfold KernelBox.Encloses
  rw [hf.mix he, hg.mix he]
  simp only [KernelBox.atEnergy, Rat.cast_add, Rat.cast_mul, Rat.cast_sub, Rat.cast_one,
    Rat.cast_div, Rat.cast_ofScientific, mul_add, mul_left_comm π (1 - (u : ℝ) / 0.098),
    mul_left_comm π ((u : ℝ) / 0.098)]
  exact ⟨mix_mem h.1 h'.1 ht, mix_mem h.2 h'.2 ht⟩

/-- All tests on one radial cell and one energy slab. The minimum over
previous cells in the script is only used to construct the heights. The
local inequality against the current cell's lower bound suffices. -/
def SlabTest (c : AffineCell) (u₀ u₁ : ℚ) (B C : KernelBox) (pL : ℚ) : Prop :=
  0 ≤ c.a ∧ c.a < c.b ∧ 0 ≤ c.z ∧ c.z ≤ c.y ∧ 0 ≤ u₀ ∧ u₀ < u₁ ∧
  c.y - u₁ * c.slope ≤ KernelBox.weighted c.b (B.lowerSq C) ∧
  c.b * KernelBox.weighted c.a B.upperSq - u₀ / 2 * c.z ≤ slabRhs c.a pL ∧
  c.b * KernelBox.weighted c.a C.upperSq - u₁ / 2 * c.z ≤ slabRhs c.a pL

instance (c : AffineCell) (u₀ u₁ : ℚ) (B C : KernelBox) (pL : ℚ) :
    Decidable (SlabTest c u₀ u₁ B C pL) := by unfold SlabTest; infer_instance

private theorem endpoint_upper {c : AffineCell} {B : KernelBox} {u pL : ℚ} {v p x y : ℝ}
    (ha : 0 ≤ c.a) (hv : v ∈ Icc (c.a : ℝ) c.b)
    (hu : 0 ≤ u) (hz : (c.z : ℝ) ≤ c.line v)
    (h : B.Encloses x y) (hp : (pL : ℝ) ≤ p)
    (ht : c.b * KernelBox.weighted c.a B.upperSq - u / 2 * c.z ≤ slabRhs c.a pL) :
    v * extendedKernel v x y - (u : ℝ) / 2 * c.line v ≤
      0.274 * p + 0.000035 * π * (v - 4.459) := by
  have hv' : 0 ≤ v := le_trans (by exact_mod_cast ha : (0 : ℝ) ≤ c.a) hv.1
  have hn : 0 ≤ extendedKernel v x y := by
    have hw := Budget.extended.weight_pos hv'
    unfold extendedKernel
    positivity
  apply le_trans _ (slabRhs_le hv.1 hp)
  have ht' : (c.b : ℝ) * (KernelBox.weighted c.a B.upperSq : ℝ) - (u : ℝ) / 2 * c.z ≤
      (slabRhs c.a pL : ℝ) := by exact_mod_cast ht
  have hu' : (0 : ℝ) ≤ u := by exact_mod_cast hu
  exact le_trans (sub_le_sub (mul_le_mul hv.2 (h.upper ha hv.1) hn (hv'.trans hv.2))
    (mul_le_mul_of_nonneg_left hz (by positivity))) ht'

/-- The two inequalities needed by `Correction.joint`, throughout the
closed cell and slab, from rational tests at their endpoints. -/
theorem SlabTest.bounds {c : AffineCell} {u₀ u₁ pL : ℚ} {B C : KernelBox}
    (h : SlabTest c u₀ u₁ B C pL)
    {u v p : ℝ} (hu : u ∈ Icc (u₀ : ℝ) u₁) (hv : v ∈ Icc (c.a : ℝ) c.b)
    {f g : ℝ → ℝ} (hf : EnergyAffine f) (hg : EnergyAffine g)
    (hB : B.Encloses (f u₀) (g u₀)) (hC : C.Encloses (f u₁) (g u₁))
    (hp : (pL : ℝ) ≤ p) :
    c.line v - u * c.slope ≤ extendedKernel v (f u) (g u) ∧
    v * extendedKernel v (f u) (g u) - u / 2 * c.line v ≤
      0.274 * p + 0.000035 * π * (v - 4.459) := by
  obtain ⟨ha, hab, _, hzy, hu₀, hu₁, hlo, hb, hc⟩ := h
  have hv' : 0 ≤ v := le_trans (by exact_mod_cast ha : (0 : ℝ) ≤ c.a) hv.1
  have hz := c.line_mem hab hzy hv
  have hd : (0 : ℝ) < (u₁ : ℝ) - u₀ := sub_pos.mpr (by exact_mod_cast hu₁)
  let t := (u - (u₀ : ℝ)) / ((u₁ : ℝ) - u₀)
  have ht : t ∈ Icc (0 : ℝ) 1 :=
    ⟨div_nonneg (sub_nonneg.mpr hu.1) hd.le, (div_le_one hd).mpr (by linarith only [hu.2])⟩
  have he : u = (1-t)*(u₀ : ℝ) + t*(u₁ : ℝ) := by
    unfold t
    field_simp
    ring
  rw [hf.mix he, hg.mix he]
  constructor
  · have hs : (c.slope : ℝ) ≤ 0 := by
      have hh : c.slope ≤ 0 := div_nonpos_of_nonpos_of_nonneg (sub_nonpos.mpr hzy)
        (sub_nonneg.mpr hab.le)
      exact_mod_cast hh
    apply le_trans (sub_le_sub hz.2 (mul_le_mul_of_nonpos_right hu.2 hs))
    apply le_trans _ (hB.lower hC ht hv' hv.2)
    exact_mod_cast hlo
  · have h₀ := endpoint_upper ha hv hu₀ hz.1 hB hp hb
    have h₁ := endpoint_upper ha hv (hu₀.trans hu₁.le) hz.1 hC hp hc
    have hm := mul_le_mul_of_nonneg_left
      (extendedKernel_interpolate hv' ht (f u₀) (g u₀) (f u₁) (g u₁)) hv'
    rw [he]
    linarith only [hm, mul_le_mul_of_nonneg_left h₀ (sub_nonneg.mpr ht.2),
      mul_le_mul_of_nonneg_left h₁ ht.1]

/-- It suffices to enclose the pair at energies 0 and .098 once for
the entire radial cell. All five slab tests can use the same two boxes. -/
theorem SlabTest.global_bounds {c : AffineCell} {u₀ u₁ pL : ℚ} {B C : KernelBox}
    (h : SlabTest c u₀ u₁ (B.atEnergy C u₀) (B.atEnergy C u₁) pL)
    (hmax : u₁ ≤ 0.098) {u v p : ℝ} (hu : u ∈ Icc (u₀ : ℝ) u₁)
    (hv : v ∈ Icc (c.a : ℝ) c.b)
    {f g : ℝ → ℝ} (hf : EnergyAffine f) (hg : EnergyAffine g)
    (hB : B.Encloses (f 0) (g 0)) (hC : C.Encloses (f 0.098) (g 0.098))
    (hp : (pL : ℝ) ≤ p) :
    c.line v - u * c.slope ≤ extendedKernel v (f u) (g u) ∧
    v * extendedKernel v (f u) (g u) - u / 2 * c.line v ≤
      0.274 * p + 0.000035 * π * (v - 4.459) := by
  have h₀ : 0 ≤ u₀ := h.2.2.2.2.1
  have h₁ : u₀ < u₁ := h.2.2.2.2.2.1
  exact h.bounds hu hv hf hg (hB.atEnergy hC hf hg ⟨h₀, h₁.le.trans hmax⟩)
    (hB.atEnergy hC hf hg ⟨h₀.trans h₁.le, hmax⟩) hp

end Grothe.LowerAnalytic.HalfTilt
