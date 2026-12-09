import Grothe.LowerAnalytic.HalfTiltHolomorphicDilate

/-!
# Extending a bounded radial profile across zero

Four reflected copies with coefficients 10, −20, 15, −4 reproduce every
derivative through order three at the origin. This allows all physical
hypotheses to be checked on the nonnegative half-line only.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

open Set Filter
open scoped Topology

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic

structure RightProfile where
  h : ℝ → ℝ
  d : ℝ → ℝ
  d₂ : ℝ → ℝ
  d₃ : ℝ → ℝ
  first : ∀ s, 0 ≤ s → HasDerivWithinAt h (d s) (Ici 0) s
  second : ∀ s, 0 ≤ s → HasDerivWithinAt d (d₂ s) (Ici 0) s
  third : ∀ s, 0 ≤ s → HasDerivWithinAt d₂ (d₃ s) (Ici 0) s
  cont : ContinuousOn d₃ (Ici 0)
  bound : ℝ
  b₀ : ∀ s, 0 ≤ s → |h s| ≤ bound
  b₁ : ∀ s, 0 ≤ s → |d s| ≤ bound
  b₂ : ∀ s, 0 ≤ s → |d₂ s| ≤ bound
  b₃ : ∀ s, 0 ≤ s → |d₃ s| ≤ bound

namespace RightProfile

private def left (a b c d : ℝ) (u : ℝ → ℝ) (x : ℝ) :=
  a * u (-1*x) + b * u (-2*x) + c * u (-3*x) + d * u (-4*x)

private def extFn (a b c d : ℝ) (u : ℝ → ℝ) (x : ℝ) :=
  if 0 ≤ x then u x else left a b c d u x

variable {a b c d : ℝ} {u v : ℝ → ℝ}

private lemma right_eq (a b c d : ℝ) (u : ℝ → ℝ) :
    EqOn (extFn a b c d u) u (Ici 0) :=
  fun x hx ↦ ite_eq_left (show 0 ≤ x from hx)

private lemma left_eq (hc : a + b + c + d = 1) (u : ℝ → ℝ) :
    EqOn (extFn a b c d u) (left a b c d u) (Iic 0) := by
  intro x hx
  rcases (show x ≤ 0 from hx).eq_or_lt with he|he
  · subst x
    simp only [extFn, le_refl, ite_true, left, mul_zero, ← add_mul, hc, one_mul]
  · exact ite_eq_right he.not_ge

private lemma mapsLeft {k : ℝ} (hk : k ≤ 0) : MapsTo (fun x ↦ k*x) (Iic 0) (Ici 0) :=
  fun _ hx ↦ mul_nonneg_of_nonpos_of_nonpos hk hx

private theorem ext_deriv (hc : a+b+c+d = 1) (hd : -a + -2*b + -3*c + -4*d = 1)
    (hu : ∀ s, 0 ≤ s → HasDerivWithinAt u (v s) (Ici 0) s) (x : ℝ) :
    HasDerivAt (extFn a b c d u) (extFn (-a) (-2*b) (-3*c) (-4*d) v x) x := by
  have hr (hx : 0 ≤ x) : HasDerivWithinAt (extFn a b c d u)
      (extFn (-a) (-2*b) (-3*c) (-4*d) v x) (Ici 0) x := by
    rw [right_eq _ _ _ _ v (show x ∈ Ici 0 from hx)]
    exact (hu x hx).congr (right_eq _ _ _ _ u) (right_eq _ _ _ _ u hx)
  have hl (hx : x ≤ 0) : HasDerivWithinAt (extFn a b c d u)
      (extFn (-a) (-2*b) (-3*c) (-4*d) v x) (Iic 0) x := by
    have hh (k : ℝ) (hk : k ≤ 0) : HasDerivWithinAt (fun t ↦ u (k*t))
        (v (k*x) * k) (Iic 0) x := by
      have h := (hu (k*x) (mapsLeft hk hx)).comp x
        ((hasDerivAt_id' x).const_mul k).hasDerivWithinAt (mapsLeft hk)
      simpa only [mul_one] using! h
    rw [left_eq hd v (show x ∈ Iic 0 from hx)]
    have hl := (((((hh (-1) (by norm_num)).const_mul a).add
      ((hh (-2) (by norm_num)).const_mul b)).add ((hh (-3) (by norm_num)).const_mul c)).add
        ((hh (-4) (by norm_num)).const_mul d))
    refine (hl.congr_deriv ?_).congr (left_eq hc u) (left_eq hc u hx)
    unfold left
    ring
  rcases lt_trichotomy x 0 with hx|hx|hx
  · exact (hl hx.le).hasDerivAt (Iic_mem_nhds hx)
  · exact ((hl hx.le).union (hr hx.ge)).hasDerivAt (by rw [Iic_union_Ici]; exact univ_mem)
  · exact (hr hx.le).hasDerivAt (Ici_mem_nhds hx)

private theorem ext_cont (hc : a+b+c+d = 1) (hu : ContinuousOn u (Ici 0)) :
    Continuous (extFn a b c d u) := by
  have hr := hu.congr (right_eq a b c d u)
  have hl : ContinuousOn (left a b c d u) (Iic 0) := by
    have hh (k : ℝ) (hk : k ≤ 0) : ContinuousOn (fun t ↦ u (k*t)) (Iic 0) :=
      hu.comp (by fun_prop) (mapsLeft hk)
    exact ((((continuousOn_const.mul (hh (-1) (by norm_num))).add
      (continuousOn_const.mul (hh (-2) (by norm_num)))).add
      (continuousOn_const.mul (hh (-3) (by norm_num)))).add
      (continuousOn_const.mul (hh (-4) (by norm_num))))
  have he := (hl.congr (left_eq hc u)).union_of_isClosed hr isClosed_Iic isClosed_Ici
  rwa [Iic_union_Ici, continuousOn_univ] at he

private theorem ext_bound {M : ℝ} (hc : |a| + |b| + |c| + |d| ≤ 1000)
    (hu : ∀ s, 0 ≤ s → |u s| ≤ M) (x : ℝ) : |extFn a b c d u x| ≤ 1000 * M := by
  have hm := (abs_nonneg _).trans (hu 0 le_rfl)
  by_cases hx : 0 ≤ x
  · rw [extFn, ite_eq_left hx]
    linarith [hu x hx]
  rw [extFn, ite_eq_right hx, left]
  have hb (t k : ℝ) (hk : k ≤ 0) : |t * u (k*x)| ≤ |t| * M := by
    rw [abs_mul]
    exact mul_le_mul_of_nonneg_left (hu _ (mapsLeft hk (le_of_not_ge hx))) (abs_nonneg _)
  refine (abs_add_le _ _).trans ((add_le_add
    ((abs_add_le _ _).trans (add_le_add
      ((abs_add_le _ _).trans (add_le_add (hb a (-1) (by norm_num)) (hb b (-2) (by norm_num))))
      (hb c (-3) (by norm_num)))) (hb d (-4) (by norm_num))).trans ?_)
  simp only [← add_mul]
  exact mul_le_mul_of_nonneg_right hc hm

variable (p : RightProfile)

def extend : Profile where
  h := extFn 10 (-20) 15 (-4) p.h
  d := extFn (-10) 40 (-45) 16 p.d
  d₂ := extFn 10 (-80) 135 (-64) p.d₂
  d₃ := extFn (-10) 160 (-405) 256 p.d₃
  first x := by
    convert ext_deriv (a := 10) (b := -20) (c := 15) (d := -4)
      (by norm_num) (by norm_num) p.first x using 1; norm_num
  second x := by
    convert ext_deriv (a := -10) (b := 40) (c := -45) (d := 16)
      (by norm_num) (by norm_num) p.second x using 1; norm_num
  third x := by
    convert ext_deriv (a := 10) (b := -80) (c := 135) (d := -64)
      (by norm_num) (by norm_num) p.third x using 1; norm_num
  cont := ext_cont (by norm_num) p.cont
  bound := 1000 * p.bound
  b₀ := ext_bound (by norm_num) p.b₀
  b₁ := ext_bound (by norm_num) p.b₁
  b₂ := ext_bound (by norm_num) p.b₂
  b₃ := ext_bound (by norm_num) p.b₃

theorem extend_h {v : ℝ} (hv : 0 ≤ v) : p.extend.h v = p.h v := ite_eq_left hv

theorem extend_physical {v : ℝ} (hv : 0 ≤ v) (u : ℝ) :
    p.extend.physical v u = (-3 * p.d v - 2 * v * p.d₂ v) -
      u * (-5 * p.d₂ v - 2 * v * p.d₃ v) - p.d v := by
  simp only [Profile.physical, Profile.ell', Profile.ell'', extend, extFn, ite_eq_left hv]

end RightProfile

end Grothe.LowerAnalytic.HalfTilt.Holomorphic
