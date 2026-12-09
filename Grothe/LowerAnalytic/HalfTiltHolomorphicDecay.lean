import Grothe.LowerAnalytic.HalfTiltHolomorphicRegular
import Grothe.LowerAnalytic.HalfTiltHolomorphicDegree

/-!
# Decay at the infinite end of the polarized flow

Weighted degrees at most one for H and three for P imply uniform
polynomial majorants for Q G and Q² source. In the reciprocal variable
the expectation and its derivative therefore both vanish at zero.
The radius estimate adapts `janson-chaos/Chaos/Core/EntropyInfinity.lean`.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

open Filter MeasureTheory MvPolynomial
open scoped ComplexConjugate Topology

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic.Flow

variable {n : ℕ} (f : Flow n)

private noncomputable def radius (x : Sample n) (i : Fin n) : ℝ := |x.1 i| + |x.2 i|

private theorem norm_Z_le {q : ℝ} (hq : 1 ≤ q) (x : Sample n) (i : Fin n) :
    ‖f.Z q x i‖ ≤ √(q ^ f.w i) * radius x i := by
  have hp := one_le_pow₀ hq (n := f.w i)
  have hmaj : major (f.w i) q ≤ √(q ^ f.w i) := Real.sqrt_le_sqrt (by linarith)
  have hmin : minor (f.w i) q ≤ √(q ^ f.w i) := Real.sqrt_le_sqrt (by linarith)
  unfold Z ellipse radius
  refine (norm_add_le _ _).trans ?_
  simp only [norm_mul, Complex.norm_I, one_mul, Complex.norm_real, Real.norm_eq_abs,
    abs_of_pos (major_pos _ hq), abs_of_nonneg (show 0 ≤ minor (f.w i) q from
      Real.sqrt_nonneg _), mul_add]
  exact add_le_add (mul_le_mul_of_nonneg_right hmaj (abs_nonneg _))
    (mul_le_mul_of_nonneg_right hmin (abs_nonneg _))

private theorem bound_radius (i : Fin n) :
    Bound (Set.Ici 1) (fun _ (x : Sample n) ↦ (radius x i : ℂ)) := by
  have h₁ : Bound (Set.Ici 1) (fun _ (x : Sample n) ↦ Complex.ofReal |x.1 i|) :=
    (Bound.fst i).mono fun _ _ _ ↦ by simp
  have h₂ : Bound (Set.Ici 1) (fun _ (x : Sample n) ↦ Complex.ofReal |x.2 i|) :=
    (Bound.snd i).mono fun _ _ _ ↦ by simp
  simpa only [radius, Complex.ofReal_add] using h₁.add h₂

private theorem bound_eval_radius (P : MvPolynomial (Fin n) ℝ) :
    Bound (Set.Ici 1) (fun _ (x : Sample n) ↦ (eval (radius x) P : ℂ)) := by
  induction P using MvPolynomial.induction_on with
  | C a => simpa only [eval_C] using (Bound.const (n := n) (s := Set.Ici 1) (a : ℂ))
  | add p q hp hq => simpa only [map_add, Complex.ofReal_add] using hp.add hq
  | mul_X p i hp => simpa only [map_mul, eval_X, Complex.ofReal_mul] using hp.mul (bound_radius i)

theorem degree_P : WDeg f.w 3 f.P :=
  wDeg_of_eigen f.hw (by simpa using f.eigen)

theorem scaled {d : ℕ} {P : MvPolynomial (Fin n) ℂ} (hd : WDeg f.w d P) :
    Bound (Set.Ici 1) (fun q x ↦ f.val P q x / (Real.sqrt q : ℂ)^d) := by
  obtain ⟨Q, hQ⟩ := hd.exists_eval_bound
  refine (bound_eval_radius Q).mono fun q hq x ↦ ?_
  have hpos : 0 < q := zero_lt_one.trans_le hq
  have he := hQ q hq (f.Z q x) (radius x) (f.norm_Z_le hq x)
  rw [norm_div, norm_pow, Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (Real.sqrt_nonneg _),
    Complex.norm_real, Real.norm_eq_abs, div_le_iff₀ (pow_pos (Real.sqrt_pos.mpr hpos) _)]
  have hs : √(q ^ d) = (√q) ^ d := by
    have e : ((√q) ^ d) ^ 2 = q ^ d := by
      rw [← pow_mul, Nat.mul_comm, pow_mul, Real.sq_sqrt hpos.le]
    rw [← e, Real.sqrt_sq (pow_nonneg (Real.sqrt_nonneg q) d)]
  rw [hs, mul_comm] at he
  exact he.trans (mul_le_mul_of_nonneg_right (le_abs_self _) (by positivity))

theorem scaled_A :
    Bound (Set.Ici 1) (fun q x ↦ f.A q x / (q : ℂ)^2) := by
  simp only [A, Finset.sum_div, mul_div_assoc]
  refine Bound.sum _ fun i _ ↦ (Bound.const _).mul ?_
  have hd : WDeg f.w 2 (pderiv i f.P) := fun m hm ↦
    (f.degree_P.pderiv i m hm).trans (by have := f.hw i; omega)
  refine ((f.scaled hd).pow 2).mono fun q hq x ↦ ?_
  have hs : (Real.sqrt q : ℂ)^2 = (q : ℂ) := by
    rw [← Complex.ofReal_pow, Real.sq_sqrt (zero_le_one.trans hq)]
  rw [div_pow, hs]
  exact le_rfl

private theorem bounded_test {u : ℝ → ℝ} (hb : ∃ M : ℝ, ∀ t, 0 ≤ t → |u t| ≤ M) :
    Bound (Set.Ici 1) (fun q x ↦ (u (factor q * ‖f.p q x‖^2) : ℂ)) := by
  obtain ⟨M, hM⟩ := hb
  refine Bound.of_le M fun q hq x ↦ ?_
  have : 0 < q := zero_lt_one.trans_le hq
  rw [Complex.norm_real, Real.norm_eq_abs]
  exact hM _ (by unfold factor; positivity)

theorem scaled_square :
    Bound (Set.Ici 1) (fun q x ↦ ((factor q * ‖f.p q x‖^2 : ℝ) : ℂ)) := by
  have hp := f.scaled f.degree_P
  have hs : Bound (Set.Ici 1) (fun q x ↦ ((factor q * ‖f.p q x‖^2 : ℝ) : ℂ)) := by
    refine (hp.pow 2).mono fun q hq x ↦ ?_
    have hpos : 0 < q := zero_lt_one.trans_le hq
    rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (by unfold factor; positivity),
      norm_pow, norm_div, norm_pow, Complex.norm_real, Real.norm_eq_abs,
      abs_of_nonneg (Real.sqrt_nonneg _), div_pow, ← pow_mul, Nat.mul_comm 3 2,
      pow_mul, Real.sq_sqrt hpos.le]
    exact le_of_eq (by unfold factor p; ring)
  exact hs

theorem scaled_g (h : f.test.Bounded) :
    Bound (Set.Ici 1) (fun q x ↦ (f.test.g (factor q * ‖f.p q x‖^2) : ℂ)) :=
  f.bound_g h (fun _ ht ↦ ht) f.scaled_square

theorem scaled_psi (h : f.test.Bounded) :
    Bound (Set.Ici 1) (fun q x ↦ (f.test.psi (factor q * ‖f.p q x‖^2) : ℂ)) := by
  have hs := f.scaled_square
  simp only [Test.psi, Complex.ofReal_add, Complex.ofReal_mul]
  simp only [Complex.ofReal_mul] at hs
  exact (f.scaled_g h).add (hs.mul (f.bounded_test h.first))

theorem scaled_kernel (h : f.test.Bounded) :
    Bound (Set.Ici 1) (fun q x ↦ (f.test.kernel (factor q * ‖f.p q x‖^2) : ℂ)) := by
  have hs := f.scaled_square
  simp only [Test.kernel, Complex.ofReal_add, Complex.ofReal_mul, Complex.ofReal_ofNat]
  simp only [Complex.ofReal_mul] at hs
  exact ((Bound.const 2).mul (f.bounded_test h.first)).add (hs.mul (f.bounded_test h.second))

variable (h : f.test.Bounded) (hd : WDeg f.w 1 f.H)

include h hd

theorem scaled_G :
    Bound (Set.Ici 1) (fun q x ↦ (q : ℂ) * f.G q x) := by
  refine (((f.scaled hd).mul (f.scaled f.degree_P).conj).mul
    (f.scaled_g h)).mono fun q hq x ↦ ?_
  have hpos : 0 < q := zero_lt_one.trans_le hq
  have he : (Real.sqrt q : ℂ)^2 = (q : ℂ) := by
    rw [← Complex.ofReal_pow, Real.sq_sqrt hpos.le]
  have hq' := Complex.ofReal_ne_zero.mpr hpos.ne'
  simp only [G, Test.value, factor, Flow.h, p, Complex.ofReal_inv, Complex.ofReal_pow,
    map_div₀, map_pow, Complex.conj_ofReal, pow_one]
  refine le_of_eq (congrArg norm ?_)
  rw [div_mul_div_comm, ← pow_succ', show 3 + 1 = 2 * 2 by rfl, pow_mul, he]
  field_simp

theorem scaled_source :
    Bound (Set.Ici 1) (fun q x ↦ (q : ℂ)^2 * f.source q x) := by
  refine ((((f.scaled hd).mul (f.scaled f.degree_P)).mul f.scaled_A.conj).mul
    (f.scaled_kernel h)).mono fun q hq x ↦ ?_
  have hpos : 0 < q := zero_lt_one.trans_le hq
  have he : (Real.sqrt q : ℂ)^2 = (q : ℂ) := by
    rw [← Complex.ofReal_pow, Real.sq_sqrt hpos.le]
  have hq' := Complex.ofReal_ne_zero.mpr hpos.ne'
  simp only [source, factor, Flow.h, p, Complex.ofReal_inv, Complex.ofReal_pow,
    map_div₀, map_pow, Complex.conj_ofReal, pow_one]
  refine le_of_eq (congrArg norm ?_)
  rw [div_mul_div_comm, ← pow_succ', show 3 + 1 = 2 * 2 by rfl, pow_mul, he]
  field_simp

end Grothe.LowerAnalytic.HalfTilt.Holomorphic.Flow
