import Grothe.LowerAnalytic.HalfTiltSectorPanelAffine
import Grothe.LowerAnalytic.HalfTiltSectorPanelSkew

/-!
# Shifted Schur certificates at a rational vertex

The powers of the translation are shared by all entries in both
blocks. The two diagonal adjustments encode the constant and linear
parts of the price on the unit sphere.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel.Vertex

open GrotheKernel Grothe.Interval Finset

variable {n : ℕ}

structure Adjustment (n : ℕ) where
  H : Skew.Tensor n ℚ
  η : Option ℚ

structure Proof where
  even : Adjustment 4
  odd : Adjustment 6

private def powers (w : ℚ) : Cache 10 Ival := keep fun d ↦ ofRatI (w^d.val)

private def matrix (W : Fin 10 → Ival) (u v : Ival) (B : Mat n (Fin 10 → Ival)) :
    Stored n Ival :=
  storeMat fun i j ↦ addI (mulI u (controlI (B i j) W)) (if i = j then v else zeroI)

private def tensor (W : Fin 10 → Ival) (u : Ival) (v : Fin 4 → Ival)
    (B : Fin 4 → Mat n (Fin 10 → Ival)) : Cache 4 (Stored n Ival) :=
  keep fun k ↦ matrix W u (v k) (B k)

private def linear (s : ℚ) (L : Fin 4 → Ival) (q r : ℚ) : Cache 4 Ival :=
  let t := ofRatI s
  keep fun k ↦ addI (mulI t (L k)) (negI (ofRatI (![q,r,0,0] k)))

def check (Be : Matrices 4 Ival) (Bo : Matrices 6 Ival) (w s : ℚ) (G : Ival)
    (L : Fin 4 → Ival) (p q r : ℚ) (cert : Proof) : Bool :=
  let W := powers w
  let u := ofRatI (s^2)
  let t := ofRatI (s^3)
  let v := addI G (negI (ofRatI p))
  let l := linear s L q r
  Skew.testEven 0 (matrix W.fn u v Be.M).fn (tensor W.fn t l.fn Be.C).mats cert.even.H cert.even.η &&
    Skew.testOdd 0 (matrix W.fn u v Bo.M).fn (tensor W.fn t l.fn Bo.C).mats cert.odd.H cert.odd.η

private theorem pow_mem (w : ℚ) (m : ℕ) : mem ((w : ℝ)^m) (ofRatI (w^m)) := by
  simpa only [Rat.cast_pow] using mem_ofRatI (w^m)

private theorem matrix_mem {B : Mat n (Fin 10 → Ival)} {A : Mat n (Fin 10 → ℝ)}
    {u v : Ival} {a b : ℝ} (h : ∀ i j d, mem (A i j d) (B i j d)) (w : ℚ)
    (hu : mem a u) (hv : mem b v) (i j : Fin n) :
    mem (a * eval (A i j) w + if i = j then b else 0) ((matrix (powers w).fn u v B).fn i j) := by
  rw [matrix, storeMat_apply]
  refine mem_add (mem_mul hu ?_) ?_
  · simp only [eval, controlI, powers, keep_apply]
    exact mem_sumBand fun d ↦ mem_mul (h i j d) (pow_mem w d.val)
  · split_ifs
    · exact hv
    · exact mem_zero

private theorem linear_mem {h : Fin 4 → ℝ} {L : Fin 4 → Ival}
    (hh : ∀ k, mem (h k) (L k)) (s q r : ℚ) (k : Fin 4) :
    mem ((s : ℝ)*h k - ![(q : ℝ),(r : ℝ),0,0] k) ((linear s L q r).fn k) := by
  simp only [linear, keep_apply, sub_eq_add_neg]
  refine mem_add (mem_mul (mem_ofRatI s) (hh k)) (mem_neg ?_)
  have he : ![(q : ℝ),(r : ℝ),0,0] k = ((![q,r,0,0] k : ℚ) : ℝ) := by
    fin_cases k <;> simp
  rw [he]
  exact mem_ofRatI _

private noncomputable def quad (A : Matrices n ℝ) (w s g p : ℝ) : Mat n ℝ :=
  fun i j ↦ s^2*eval (A.M i j) w + if i = j then g-p else 0

private noncomputable def cubic (A : Matrices n ℝ) (w s : ℝ) (h : Fin 4 → ℝ)
    (q r : ℝ) : Skew.Tensor n ℝ :=
  fun k i j ↦ s^3*eval (A.C k i j) w + if i = j then s*h k - ![q,r,0,0] k else 0

private theorem enclose {B : Matrices n Ival} {A : Matrices n ℝ} {G : Ival}
    {L : Fin 4 → Ival} {g : ℝ} {h : Fin 4 → ℝ}
    (hA : Encloses B A) (hg : mem g G) (hh : ∀ k, mem (h k) (L k)) (w s p q r : ℚ) :
    (∀ i j, mem (quad A w s g p i j)
      ((matrix (powers w).fn (ofRatI (s^2)) (addI G (negI (ofRatI p))) B.M).fn i j)) ∧
    (∀ k i j, mem (cubic A w s h q r k i j)
      ((tensor (powers w).fn (ofRatI (s^3)) (linear s L q r).fn B.C).mats k i j)) := by
  constructor
  · have hv : mem (g - (p : ℝ)) (addI G (negI (ofRatI p))) := by
      rw [sub_eq_add_neg]
      exact mem_add hg (mem_neg (mem_ofRatI p))
    exact matrix_mem hA.1 w (pow_mem s 2) hv
  · intro k i j
    rw [Cache.mats, tensor, keep_apply]
    exact matrix_mem (hA.2 k) w (pow_mem s 3) (linear_mem hh s q r k) i j

variable {Be : Matrices 4 Ival} {Bo : Matrices 6 Ival} {Ae : Matrices 4 ℝ} {Ao : Matrices 6 ℝ}
  {w s p q r : ℚ} {G : Ival} {L : Fin 4 → Ival} {g : ℝ} {h : Fin 4 → ℝ} {cert : Proof}

theorem blocks_nonpos (hc : check Be Bo w s G L p q r cert = true)
    (he : Encloses Be Ae) (ho : Encloses Bo Ao) (hg : mem g G) (hh : ∀ k, mem (h k) (L k))
    (x : Fin 4 → ℝ) (hx : ∑ i, x i^2 ≤ 1) (y : Fin 6 → ℝ) :
    adjusted Ae w s g h p q r x x ≤ 0 ∧ adjusted Ao w s g h p q r x y ≤ 0 := by
  simp only [check, Bool.and_eq_true] at hc
  obtain ⟨hMe,hCe⟩ := enclose he hg hh w s p q r
  obtain ⟨hMo,hCo⟩ := enclose ho hg hh w s p q r
  constructor
  · have ht := Skew.testEven_sound (M := quad Ae w s g p) (C := cubic Ae w s h q r)
      hc.1 hMe hCe x hx
    rw [Rat.cast_zero, zero_mul] at ht
    exact ht
  · have ht := Skew.testOdd_sound (M := quad Ao w s g p) (C := cubic Ao w s h q r)
      hc.2 hMo hCo x hx y
    rw [Rat.cast_zero, zero_mul] at ht
    exact ht

theorem check_sound (hc : check Be Bo w s G L p q r cert = true)
    (he : Encloses Be Ae) (ho : Encloses Bo Ao) (hg : mem g G) (hh : ∀ k, mem (h k) (L k))
    (x : Fin 4 → ℝ) (y : Fin 6 → ℝ) (hxy : (∑ i, x i^2) + (∑ i, y i^2) = 1) :
    adjusted Ae w s g h p q r x x + adjusted Ao w s g h p q r x y ≤ 0 := by
  have hx : ∑ i, x i^2 ≤ 1 :=
    (le_add_of_nonneg_right (sum_nonneg fun i _ ↦ sq_nonneg (y i))).trans_eq hxy
  obtain ⟨h₁,h₂⟩ := blocks_nonpos hc he ho hg hh x hx y
  exact add_nonpos h₁ h₂

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel.Vertex
