import Grothe.LowerAnalytic.Mixed.Witness
import Grothe.LowerAnalytic.KSide

/-!
# Two quintic directions of a remote cubic

Split `ℂ^{n+1}` into the visible coordinate `z` (normalised, `E|z|² = 1`) and the remote
coordinates `y`. For a remote cubic `Y ∈ H₂,₁(n)` the research notes
(`research/higher-degree/sources/two-bounds-codex-0ee5/PROOF.md` §2,
`bridge-codex-0ee5/PROOF.md` §2) use the two directions

  `dirA Y = (|z|² − 1) ⊗ Y = T 1 Y`,   `dirB Y = (z²/√2) ⊗ Ȳ = T 2 (conj Y)`

(in the unnormalised first coordinate `Z = √2 z` these are `(|Z|²/2 − 1)Y` and `Z²Ȳ/(2√2)`).
This module proves that both lie in the fifth chaos `H₃,₂(n+1)` (`dirA_mem_H32`, `dirB_mem_H32`),
that they are orthogonal with the norm of `Y` (`inner_dirA_dirB`, `norm_dirA`, `norm_dirB`), and
the two Bessel inequalities of bridge §2: for orthonormal `W₁, W₂ ∈ H₃,₂`, both `‖P₃,₂u‖²` and
`‖u‖² − ‖P₂,₁u‖²` dominate `|⟪W₁,u⟫|² + |⟪W₂,u⟫|²` (`sq_inner_le_H32`, `sq_inner_le_sub_H21`).

Membership in `chargeOne5` expands the products into monomials; orthogonality to `chargeOne3`
uses the six-piece decomposition of `H₂,₁(n+1)` (`exists_piece_repr`) and the pieces of `H₁,₀(n+1)`.

Agent-ID: claude-b9ee, #1338 (epic #1329).
-/

namespace Grothe.LowerAnalytic

open MeasureTheory Grothe.Lower
open scoped ComplexConjugate

noncomputable section

variable {n : ℕ}

/-! ### Conjugation in `L²` -/

lemma conjL_eq_of_ae {u : L2G n} {F : (Fin (n + n) → ℝ) → ℂ}
    (h : ⇑u =ᵐ[stdGaussian (n + n)] F) :
    ⇑(conjL u) =ᵐ[stdGaussian (n + n)] fun y => conj (F y) := by
  filter_upwards [conjL_ae u, h] with y h1 h2
  rw [h1, h2]

lemma conjL_add (u v : L2G n) : conjL (u + v) = conjL u + conjL v := by
  refine Lp.ext ?_
  filter_upwards [conjL_ae (u + v), Lp.coeFn_add u v, Lp.coeFn_add (conjL u) (conjL v),
    conjL_ae u, conjL_ae v] with y h1 h2 h3 h4 h5
  rw [h1, h2, h3, Pi.add_apply, Pi.add_apply, h4, h5, map_add]

lemma conjL_smul (c : ℂ) (u : L2G n) : conjL (c • u) = conj c • conjL u := by
  refine Lp.ext ?_
  filter_upwards [conjL_ae (c • u), Lp.coeFn_smul c u, Lp.coeFn_smul (conj c) (conjL u),
    conjL_ae u] with y h1 h2 h3 h4
  rw [h1, h2, h3, Pi.smul_apply, Pi.smul_apply, h4, smul_eq_mul, smul_eq_mul, map_mul]

lemma conjL_zero : conjL (0 : L2G n) = 0 := by
  simpa using conjL_smul (n := n) 0 0

lemma conjL_conjL (u : L2G n) : conjL (conjL u) = u := by
  refine Lp.ext ?_
  filter_upwards [conjL_ae (conjL u), conjL_ae u] with y h1 h2
  rw [h1, h2, Complex.conj_conj]

lemma inner_conjL_conjL (u v : L2G n) : inner ℂ (conjL u) (conjL v) = conj (inner ℂ u v) := by
  rw [inner_L2, inner_L2, ← integral_conj]
  refine integral_congr_ae ?_
  filter_upwards [conjL_ae u, conjL_ae v] with y h1 h2
  rw [h1, h2, map_mul, Complex.conj_conj]

lemma norm_conjL (u : L2G n) : ‖conjL u‖ = ‖u‖ := by
  have h := inner_conjL_conjL u u
  rw [inner_self_eq_norm_sq_to_K, inner_self_eq_norm_sq_to_K, map_pow, RCLike.conj_ofReal] at h
  have h' : ‖conjL u‖ ^ 2 = ‖u‖ ^ 2 := by exact_mod_cast h
  nlinarith [norm_nonneg (conjL u), norm_nonneg u, sq_nonneg (‖conjL u‖ - ‖u‖),
    sq_nonneg (‖conjL u‖ + ‖u‖)]

/-! ### Orthogonality to a span, and the first chaos of `ℂ^{n+1}` in pieces -/

lemma mem_orthogonal_span_of {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E]
    {S : Set E} {w : E} (h : ∀ s ∈ S, inner ℂ s w = 0) : w ∈ (Submodule.span ℂ S)ᗮ := by
  rw [Submodule.mem_orthogonal]
  intro u hu
  induction hu using Submodule.span_induction with
  | mem x hx => exact h x hx
  | zero => simp
  | add x y _ _ hx hy => rw [inner_add_left, hx, hy, add_zero]
  | smul a x _ hx => rw [inner_smul_left, hx, mul_zero]

lemma zL_zero_eq : zL (n + 1) 0 = ((√2 : ℝ) : ℂ) • T n 3 (oneL n) := by
  refine lp_eq_of_joinR (zL_ae (n + 1) 0) (smul_T_ae _ 3 _ (oneL_ae n)) fun z y => ?_
  simp [tensorFn_joinR, joinR_zc0, fibreB]

lemma zL_succ_eq (l : Fin n) : zL (n + 1) l.succ = T n 0 (zL n l) := by
  refine lp_eq_of_joinR (zL_ae (n + 1) l.succ) (T_ae 0 _ (zL_ae n l)) fun z y => ?_
  simp [tensorFn_joinR, joinR_zc_succ, fibreB]

/-- A piece `T j r` with `j ∉ {0, 3}` is orthogonal to `H₁,₀(n+1)`. -/
lemma T_mem_orthogonal_H10 {j : Fin 6} (h0 : j ≠ 0) (h3 : j ≠ 3) (r : L2G n) :
    T n j r ∈ (H10 (n + 1))ᗮ := by
  refine mem_orthogonal_span_of ?_
  rintro _ ⟨l, rfl⟩
  induction l using Fin.cases with
  | zero =>
    rw [zL_zero_eq, inner_smul_left, inner_T]
    simp [Ne.symm h3]
  | succ l =>
    rw [zL_succ_eq, inner_T]
    simp [Ne.symm h0]

/-- `chargeOne3 = H₁,₀ ⊔ H₂,₁`. -/
lemma H10_sup_H21 (m : ℕ) : H10 m ⊔ H21 m = chargeOne3 m := by
  have h := Submodule.sup_orthogonal_inf_of_hasOrthogonalProjection (H10_le_chargeOne3 m)
  rwa [inf_comm] at h

lemma mem_orthogonal_chargeOne3 {m : ℕ} {w : L2G m} (h1 : w ∈ (H10 m)ᗮ) (h2 : w ∈ (H21 m)ᗮ) :
    w ∈ (chargeOne3 m)ᗮ := by
  rw [Submodule.mem_orthogonal]
  intro u hu
  rw [← H10_sup_H21] at hu
  obtain ⟨a, ha, b, hb, rfl⟩ := Submodule.mem_sup.1 hu
  rw [inner_add_left, Submodule.inner_right_of_mem_orthogonal ha h1,
    Submodule.inner_right_of_mem_orthogonal hb h2, add_zero]

/-- A piece `T j r` is orthogonal to `H₂,₁(n+1)` as soon as `r ⊥ K_j`. -/
lemma T_mem_orthogonal_H21 {j : Fin 6} {r : L2G n} (hr : r ∈ (Kspace n j)ᗮ) :
    T n j r ∈ (H21 (n + 1))ᗮ := by
  rw [Submodule.mem_orthogonal]
  intro u hu
  obtain ⟨R, hR, rfl⟩ := exists_piece_repr hu
  rw [sum_inner]
  refine Finset.sum_eq_zero fun i _ => ?_
  rw [inner_T]
  split_ifs with hij
  · subst hij
    rw [Submodule.inner_right_of_mem_orthogonal (hR i) hr, zero_mul]
  · rw [mul_zero]

/-! ### The two directions -/

/-- `(|z|² − 1) ⊗ Y`. -/
def dirA (Y : L2G n) : L2G (n + 1) := T n 1 Y

/-- `(z²/√2) ⊗ Ȳ`. -/
def dirB (Y : L2G n) : L2G (n + 1) := T n 2 (conjL Y)

lemma inner_dirA_dirB (Y : L2G n) : inner ℂ (dirA Y) (dirB Y) = 0 := by
  rw [dirA, dirB, inner_T]
  simp

lemma inner_dirB_dirA (Y : L2G n) : inner ℂ (dirB Y) (dirA Y) = 0 := by
  rw [dirA, dirB, inner_T]
  simp

lemma norm_T (j : Fin 6) (r : L2G n) : ‖T n j r‖ = ‖r‖ := by
  have h := inner_T j j r r
  simp only [↓reduceIte, mul_one] at h
  rw [inner_self_eq_norm_sq_to_K, inner_self_eq_norm_sq_to_K] at h
  have h' : ‖T n j r‖ ^ 2 = ‖r‖ ^ 2 := by exact_mod_cast h
  nlinarith [norm_nonneg (T n j r), norm_nonneg r, sq_nonneg (‖T n j r‖ - ‖r‖),
    sq_nonneg (‖T n j r‖ + ‖r‖)]

lemma norm_dirA (Y : L2G n) : ‖dirA Y‖ = ‖Y‖ := norm_T 1 Y

lemma norm_dirB (Y : L2G n) : ‖dirB Y‖ = ‖Y‖ := by
  rw [dirB, norm_T, norm_conjL]

lemma dirA_mem_orthogonal_chargeOne3 {Y : L2G n} (hY : Y ∈ H21 n) :
    dirA Y ∈ (chargeOne3 (n + 1))ᗮ := by
  refine mem_orthogonal_chargeOne3 (T_mem_orthogonal_H10 (by decide) (by decide) Y)
    (T_mem_orthogonal_H21 ?_)
  show Y ∈ (H10 n)ᗮ
  exact H21_le_orthogonal n hY

lemma conjL_mem_orthogonal_K2 {Y : L2G n} (hY : Y ∈ H21 n) : conjL Y ∈ (Kspace n 2)ᗮ := by
  show conjL Y ∈ (Submodule.span ℂ (Set.range (zbL n)))ᗮ
  refine mem_orthogonal_span_of ?_
  rintro _ ⟨c, rfl⟩
  rw [inner_zbL_eq, conjL_conjL,
    Submodule.inner_right_of_mem_orthogonal (zL_mem_H10 n c) (H21_le_orthogonal n hY), map_zero]

lemma dirB_mem_orthogonal_chargeOne3 {Y : L2G n} (hY : Y ∈ H21 n) :
    dirB Y ∈ (chargeOne3 (n + 1))ᗮ :=
  mem_orthogonal_chargeOne3 (T_mem_orthogonal_H10 (by decide) (by decide) _)
    (T_mem_orthogonal_H21 (conjL_mem_orthogonal_K2 hY))

/-! ### Membership in the charge-one polynomials of degree `≤ 5` -/

lemma wL_ae (m : ℕ) (a b c : Fin m) : ⇑(wL m a b c) =ᵐ[stdGaussian (m + m)] wc m a b c :=
  MemLp.coeFn_toLp _

lemma quinL_ae (m : ℕ) (a b c d e : Fin m) :
    ⇑(quinL m a b c d e) =ᵐ[stdGaussian (m + m)] quinc m a b c d e :=
  MemLp.coeFn_toLp _

lemma zL_mem_chargeOne5 (m : ℕ) (l : Fin m) : zL m l ∈ chargeOne5 m :=
  Submodule.subset_span (Or.inl (Or.inl ⟨l, rfl⟩))

lemma wL_mem_chargeOne5 (m : ℕ) (a b c : Fin m) : wL m a b c ∈ chargeOne5 m :=
  Submodule.subset_span (Or.inl (Or.inr ⟨(a, b, c), rfl⟩))

lemma quinL_mem_chargeOne5 (m : ℕ) (a b c d e : Fin m) : quinL m a b c d e ∈ chargeOne5 m :=
  Submodule.subset_span (Or.inr ⟨(a, b, c, d, e), rfl⟩)

lemma sqrt2C_sq : ((√2 : ℝ) : ℂ) * ((√2 : ℝ) : ℂ) = 2 := by
  rw [← sq]; exact sqrt2_sq_C

lemma sqrt2C_ne : ((√2 : ℝ) : ℂ) ≠ 0 := by
  exact_mod_cast (Real.sqrt_pos.2 (by norm_num : (0 : ℝ) < 2)).ne'

lemma normSq_eq_mul_conj (z : ℂ) : ((Complex.normSq z : ℝ) : ℂ) = z * conj z :=
  (Complex.mul_conj z).symm

lemma T1_zL (l : Fin n) :
    T n 1 (zL n l) = (1 / 2 : ℂ) • wL (n + 1) 0 l.succ 0 - zL (n + 1) l.succ := by
  refine lp_eq_of_joinR (T_ae 1 _ (zL_ae n l))
    ((Lp.coeFn_sub _ _).trans
      (((Lp.coeFn_smul _ _).trans ((wL_ae _ _ _ _).const_smul _)).sub (zL_ae _ _))) fun z y => ?_
  simp only [tensorFn_joinR, Pi.sub_apply, Pi.smul_apply, smul_eq_mul, wc, joinR_zc0,
    joinR_zc_succ, fibreB, Matrix.cons_val_one, Matrix.cons_val_zero, fB1, map_mul,
    Complex.conj_ofReal]
  rw [Complex.ofReal_sub, Complex.ofReal_one, normSq_eq_mul_conj]
  linear_combination (-(1 / 2 : ℂ) * z * conj z * zc n l y) * sqrt2C_sq

lemma T1_wL (a b c : Fin n) :
    T n 1 (wL n a b c) = (1 / 2 : ℂ) • quinL (n + 1) 0 a.succ b.succ 0 c.succ
      - wL (n + 1) a.succ b.succ c.succ := by
  refine lp_eq_of_joinR (T_ae 1 _ (wL_ae n a b c))
    ((Lp.coeFn_sub _ _).trans
      (((Lp.coeFn_smul _ _).trans ((quinL_ae _ _ _ _ _ _).const_smul _)).sub
        (wL_ae _ _ _ _))) fun z y => ?_
  simp only [tensorFn_joinR, Pi.sub_apply, Pi.smul_apply, smul_eq_mul, wc, quinc, joinR_zc0,
    joinR_zc_succ, fibreB, Matrix.cons_val_one, Matrix.cons_val_zero, fB1, map_mul,
    Complex.conj_ofReal]
  rw [Complex.ofReal_sub, Complex.ofReal_one, normSq_eq_mul_conj]
  linear_combination
    (-(1 / 2 : ℂ) * z * conj z * zc n a y * zc n b y * conj (zc n c y)) * sqrt2C_sq

lemma T2_conjL_zL (l : Fin n) :
    T n 2 (conjL (zL n l)) = (1 / (2 * ((√2 : ℝ) : ℂ))) • wL (n + 1) 0 0 l.succ := by
  refine lp_eq_of_joinR (T_ae 2 _ (conjL_eq_of_ae (zL_ae n l)))
    ((Lp.coeFn_smul _ _).trans ((wL_ae _ _ _ _).const_smul _)) fun z y => ?_
  simp only [tensorFn_joinR, Pi.smul_apply, smul_eq_mul, wc, joinR_zc0, joinR_zc_succ, fibreB,
    fB2, Matrix.cons_val_two, Matrix.tail_cons, Matrix.head_cons]
  have hs := sqrt2C_sq
  have hne := sqrt2C_ne
  generalize ((√2 : ℝ) : ℂ) = s at hs hne ⊢
  have e : s * z * (s * z) * conj (zc n l y) = 2 * (z ^ 2 * conj (zc n l y)) := by
    linear_combination (z ^ 2 * conj (zc n l y)) * hs
  rw [e]
  field_simp

lemma T2_conjL_wL (a b c : Fin n) :
    T n 2 (conjL (wL n a b c))
      = (1 / (2 * ((√2 : ℝ) : ℂ))) • quinL (n + 1) 0 0 c.succ a.succ b.succ := by
  refine lp_eq_of_joinR (T_ae 2 _ (conjL_eq_of_ae (wL_ae n a b c)))
    ((Lp.coeFn_smul _ _).trans ((quinL_ae _ _ _ _ _ _).const_smul _)) fun z y => ?_
  simp only [tensorFn_joinR, Pi.smul_apply, smul_eq_mul, wc, quinc, joinR_zc0, joinR_zc_succ,
    fibreB, fB2, Matrix.cons_val_two, Matrix.tail_cons, Matrix.head_cons, map_mul,
    Complex.conj_conj]
  have hs := sqrt2C_sq
  have hne := sqrt2C_ne
  generalize ((√2 : ℝ) : ℂ) = s at hs hne ⊢
  have e : s * z * (s * z) * zc n c y * conj (zc n a y) * conj (zc n b y)
      = 2 * (z ^ 2 * (conj (zc n a y) * conj (zc n b y) * zc n c y)) := by
    linear_combination (z ^ 2 * (conj (zc n a y) * conj (zc n b y) * zc n c y)) * hs
  rw [e]
  field_simp

lemma T1_mem_chargeOne5 {Y : L2G n} (hY : Y ∈ chargeOne3 n) : T n 1 Y ∈ chargeOne5 (n + 1) := by
  induction hY using Submodule.span_induction with
  | mem x hx =>
    rcases hx with ⟨l, rfl⟩ | ⟨⟨a, b, c⟩, rfl⟩
    · rw [T1_zL]
      exact Submodule.sub_mem _ (Submodule.smul_mem _ _ (wL_mem_chargeOne5 _ _ _ _))
        (zL_mem_chargeOne5 _ _)
    · rw [T1_wL]
      exact Submodule.sub_mem _ (Submodule.smul_mem _ _ (quinL_mem_chargeOne5 _ _ _ _ _ _))
        (wL_mem_chargeOne5 _ _ _ _)
  | zero => rw [map_zero]; exact Submodule.zero_mem _
  | add x y _ _ hx hy => rw [map_add]; exact Submodule.add_mem _ hx hy
  | smul a x _ hx => rw [map_smul]; exact Submodule.smul_mem _ _ hx

lemma T2_conjL_mem_chargeOne5 {Y : L2G n} (hY : Y ∈ chargeOne3 n) :
    T n 2 (conjL Y) ∈ chargeOne5 (n + 1) := by
  induction hY using Submodule.span_induction with
  | mem x hx =>
    rcases hx with ⟨l, rfl⟩ | ⟨⟨a, b, c⟩, rfl⟩
    · rw [T2_conjL_zL]
      exact Submodule.smul_mem _ _ (wL_mem_chargeOne5 _ _ _ _)
    · rw [T2_conjL_wL]
      exact Submodule.smul_mem _ _ (quinL_mem_chargeOne5 _ _ _ _ _ _)
  | zero => rw [conjL_zero, map_zero]; exact Submodule.zero_mem _
  | add x y _ _ hx hy => rw [conjL_add, map_add]; exact Submodule.add_mem _ hx hy
  | smul a x _ hx => rw [conjL_smul, map_smul]; exact Submodule.smul_mem _ _ hx

/-- **`(|z|² − 1) ⊗ Y` lies in the fifth chaos** for every `Y ∈ H₂,₁(n)`. -/
theorem dirA_mem_H32 {Y : L2G n} (hY : Y ∈ H21 n) : dirA Y ∈ H32 (n + 1) :=
  Submodule.mem_inf.2 ⟨T1_mem_chargeOne5 (Submodule.mem_inf.1 hY).1,
    dirA_mem_orthogonal_chargeOne3 hY⟩

/-- **`(z²/√2) ⊗ Ȳ` lies in the fifth chaos** for every `Y ∈ H₂,₁(n)`. -/
theorem dirB_mem_H32 {Y : L2G n} (hY : Y ∈ H21 n) : dirB Y ∈ H32 (n + 1) :=
  Submodule.mem_inf.2 ⟨T2_conjL_mem_chargeOne5 (Submodule.mem_inf.1 hY).1,
    dirB_mem_orthogonal_chargeOne3 hY⟩

/-! ### Bessel for two orthonormal quintic directions -/

section bessel2

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E]

/-- Bessel for an orthonormal pair. -/
lemma sq_inner_add_sq_inner_le {W₁ W₂ : E} (h₁ : ‖W₁‖ = 1) (h₂ : ‖W₂‖ = 1)
    (h₁₂ : inner ℂ W₁ W₂ = 0) (v : E) :
    ‖inner ℂ W₁ v‖ ^ 2 + ‖inner ℂ W₂ v‖ ^ 2 ≤ ‖v‖ ^ 2 := by
  have h₂₁ : inner ℂ W₂ W₁ = 0 := by rw [← inner_conj_symm, h₁₂, map_zero]
  have hon : Orthonormal ℂ ![W₁, W₂] := by
    rw [orthonormal_iff_ite]
    intro i j
    fin_cases i <;> fin_cases j <;>
      simp [h₁₂, h₂₁, inner_self_eq_norm_sq_to_K, h₁, h₂]
  have h := hon.sum_inner_products_le (s := Finset.univ) v
  simpa [Fin.sum_univ_two] using h

end bessel2

/-- Two orthonormal directions in `H₃,₂`: `|⟪W₁,u⟫|² + |⟪W₂,u⟫|² ≤ ‖P₃,₂u‖²`. -/
theorem sq_inner_le_H32 {m : ℕ} {W₁ W₂ : L2G m} (hW₁ : W₁ ∈ H32 m) (hW₂ : W₂ ∈ H32 m)
    (h₁ : ‖W₁‖ = 1) (h₂ : ‖W₂‖ = 1) (h₁₂ : inner ℂ W₁ W₂ = 0) (u : L2G m) :
    ‖inner ℂ W₁ u‖ ^ 2 + ‖inner ℂ W₂ u‖ ^ 2 ≤ ‖(H32 m).starProjection u‖ ^ 2 := by
  have e : ∀ W ∈ H32 m, inner ℂ W u = inner ℂ W ((H32 m).starProjection u) := fun W hW => by
    rw [← Submodule.inner_starProjection_left_eq_right, Submodule.starProjection_eq_self_iff.2 hW]
  rw [e W₁ hW₁, e W₂ hW₂]
  exact sq_inner_add_sq_inner_le h₁ h₂ h₁₂ _

/-- Two orthonormal directions orthogonal to `H₂,₁`:
`|⟪W₁,u⟫|² + |⟪W₂,u⟫|² ≤ ‖u‖² − ‖P₂,₁u‖²`. -/
theorem sq_inner_le_sub_H21 {m : ℕ} {W₁ W₂ : L2G m} (hW₁ : W₁ ∈ H32 m) (hW₂ : W₂ ∈ H32 m)
    (h₁ : ‖W₁‖ = 1) (h₂ : ‖W₂‖ = 1) (h₁₂ : inner ℂ W₁ W₂ = 0) (u : L2G m) :
    ‖inner ℂ W₁ u‖ ^ 2 + ‖inner ℂ W₂ u‖ ^ 2 ≤ ‖u‖ ^ 2 - ‖(H21 m).starProjection u‖ ^ 2 := by
  have e : ∀ W ∈ H32 m, inner ℂ W u = inner ℂ W (u - (H21 m).starProjection u) := fun W hW => by
    rw [inner_sub_right, Submodule.inner_left_of_mem_orthogonal
      (Submodule.starProjection_apply_mem _ _) (H32_le_orthogonal_H21 m hW), sub_zero]
  have hp : ‖u - (H21 m).starProjection u‖ ^ 2 = ‖u‖ ^ 2 - ‖(H21 m).starProjection u‖ ^ 2 := by
    have h0 : inner ℂ ((H21 m).starProjection u) (u - (H21 m).starProjection u) = 0 :=
      Submodule.inner_right_of_mem_orthogonal (Submodule.starProjection_apply_mem _ _)
        (Submodule.sub_starProjection_mem_orthogonal u)
    have h := norm_add_sq_eq_norm_sq_add_norm_sq_of_inner_eq_zero _ _ h0
    rw [add_sub_cancel] at h
    linarith
  rw [e W₁ hW₁, e W₂ hW₂, ← hp]
  exact sq_inner_add_sq_inner_le h₁ h₂ h₁₂ _

end

end Grothe.LowerAnalytic
