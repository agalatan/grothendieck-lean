import Grothe.LowerAnalytic.CircularTensor

/-!
# Moments, Contractions, and Pointwise Cones for Real Third Wiener Chaos

For any real third-chaos polynomial `F : MvPolynomial ι ℝ` (`Chaos3 F`, i.e., `ouL F = -3 F` and
constant third partial derivatives `6 * cubicKernel F`), this module establishes:

* pure contraction inequalities (`tenT4_le_tenH_sq`, `tenT3_le`, `tenQ_le`, `tenV_le_tenS`,
  `tenDU_le_tenS_tenH`, `tenS_sq_le_tenV`, `kerG_quad_le`, `tenG4_le`);
* first-chaos representation of `∂ᵢ∂ⱼF`, `Chaos3.eq_zero_of_cubicKernel_zero`, and explicit formula
  for `rcEta F = (1/6) gam2 F = 6 Σ_{k,l} kerG_{k,l} X_k X_l`;
* Ornstein–Uhlenbeck generator rules for `rcTau`, `rcEta`, `(rcEta - 1)²`, and `rcWE`;
* exact moment identities and real sixth-moment / `ν_r²` / `(η - 1)⁴` upper bounds;
* pointwise Cauchy–Schwarz and `3 × 3` gradient Gram completion cones.

Agent-ID: gemini-fc45
-/

set_option warningAsError true

open MvPolynomial

namespace Grothe.LowerAnalytic

noncomputable section

section contractions

variable {ι : Type*} [Fintype ι] (f : ι → ι → ι → ℝ)

/-- `kerS2 f` is the pair-operator square `comp (kerS f) (kerS f)`. -/
lemma kerS2_eq_comp : kerS2 f = comp (kerS f) (kerS f) := rfl

/-- `T₄ = ‖S²‖² ≤ ‖S‖⁴ = h²`. -/
lemma tenT4_le_tenH_sq : tenT4 f ≤ tenH f ^ 2 := by
  have h := ip4_comp_le (kerS f) (kerS f)
  simpa only [tenT4, ip4, sq, kerS2_eq_comp, tenH_eq_ip4] using h

/-- `T₃ = tr(S³) ≤ h √h` for symmetric first pair. -/
lemma tenT3_le (hf : ∀ a b c, f a b c = f b a c) :
    tenT3 f ≤ tenH f * √(tenH f) := by
  have heq : tenT3 f = ip4 (kerS2 f) (kerS f) := by
    unfold tenT3 ip4
    refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
      Finset.sum_congr rfl fun c _ ↦ Finset.sum_congr rfl fun d _ ↦ ?_
    rw [kerS_swap f hf c d a b]
  rw [heq]
  have hcs := ip4_sq_le (kerS2 f) (kerS f)
  have h1 : ip4 (kerS2 f) (kerS2 f) = tenT4 f := by simp only [tenT4, ip4, sq]
  have h2 : ip4 (kerS f) (kerS f) = tenH f := (tenH_eq_ip4 f).symm
  rw [h1, h2] at hcs
  have h3 : ip4 (kerS2 f) (kerS f) ^ 2 ≤ tenH f ^ 2 * tenH f :=
    hcs.trans (mul_le_mul_of_nonneg_right (tenT4_le_tenH_sq f) (tenH_nonneg f))
  have hs := le_sqrt_mul_sqrt_of_sq_le (sq_nonneg (tenH f)) h3
  rwa [Real.sqrt_sq (tenH_nonneg f)] at hs

/-- `Q = ⟨vec G, S vec G⟩ ≤ s √h`. -/
lemma tenQ_le : tenQ f ≤ tenS f * √(tenH f) := by
  rw [tenQ_eq_ip2]
  have hcs := ip2_ap4_self_sq_le (kerS f) (kerG f)
  rw [← tenS_eq_ip2, ← tenH_eq_ip4] at hcs
  have h3 : ip2 (kerG f) (ap4 (kerS f) (kerG f)) ^ 2 ≤ tenS f ^ 2 * tenH f := by
    nlinarith
  have hs := le_sqrt_mul_sqrt_of_sq_le (sq_nonneg (tenS f)) h3
  rwa [Real.sqrt_sq (tenS_nonneg f)] at hs

/-- `‖G²‖² = Σ_{a,c} (Σ_b G_{ab} G_{bc})² ≤ s²`. -/
lemma sum_kerG2_sq_le :
    (∑ a, ∑ c, (∑ b, kerG f a b * kerG f b c) ^ 2) ≤ tenS f ^ 2 := by
  calc
    (∑ a, ∑ c, (∑ b, kerG f a b * kerG f b c) ^ 2)
      ≤ ∑ a, ∑ c, (∑ b, kerG f a b ^ 2) * (∑ b, kerG f b c ^ 2) := by
        refine Finset.sum_le_sum fun a _ ↦ Finset.sum_le_sum fun c _ ↦ ?_
        exact Finset.sum_mul_sq_le_sq_mul_sq _ _ _
    _ = (∑ a, ∑ b, kerG f a b ^ 2) * (∑ c, ∑ b, kerG f b c ^ 2) := by
        rw [Finset.sum_mul]
        refine Finset.sum_congr rfl fun a _ ↦ (Finset.mul_sum _ _ _).symm
    _ = tenS f ^ 2 := by
        have hswap : (∑ c, ∑ b, kerG f b c ^ 2) = tenS f := Finset.sum_comm
        rw [hswap]; unfold tenS; ring

/-- `V = tr(G³) ≤ s √s`. -/
lemma tenV_le_tenS : tenV f ≤ tenS f * √(tenS f) := by
  have heq : tenV f = ∑ p : ι × ι, kerG f p.2 p.1 * (∑ b, kerG f p.1 b * kerG f b p.2) := by
    rw [Fintype.sum_prod_type]
    unfold tenV
    refine Finset.sum_congr rfl fun a _ ↦ ?_
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun c _ ↦ ?_
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun b _ ↦ by ring
  have h1 : (∑ p : ι × ι, kerG f p.2 p.1 ^ 2) = tenS f := by
    rw [Fintype.sum_prod_type, Finset.sum_comm]; rfl
  have h2 : (∑ p : ι × ι, (∑ b, kerG f p.1 b * kerG f b p.2) ^ 2) ≤ tenS f ^ 2 := by
    rw [Fintype.sum_prod_type]; exact sum_kerG2_sq_le f
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset (ι × ι))
    (fun p ↦ kerG f p.2 p.1) (fun p ↦ ∑ b, kerG f p.1 b * kerG f b p.2)
  rw [← heq, h1] at hcs
  have h3 : tenV f ^ 2 ≤ tenS f ^ 2 * tenS f := by
    have := mul_le_mul_of_nonneg_left h2 (tenS_nonneg f)
    nlinarith
  have hs := le_sqrt_mul_sqrt_of_sq_le (sq_nonneg (tenS f)) h3
  rwa [Real.sqrt_sq (tenS_nonneg f)] at hs

/-- `⟨D, U⟩ ≤ s √h` for symmetric first pair. -/
lemma tenDU_le_tenS_tenH (hf : ∀ a b c, f a b c = f b a c) :
    tenDU f ≤ tenS f * √(tenH f) := by
  have hdu := tenDU_le f
  have hu2 : tenU2 f ≤ √(tenS f) * tenH f := by
    have h1 := tenU2_le f hf
    have h2 : √(tenT4 f) ≤ tenH f := by
      rw [← Real.sqrt_sq (tenH_nonneg f)]
      exact Real.sqrt_le_sqrt (tenT4_le_tenH_sq f)
    exact h1.trans (mul_le_mul_of_nonneg_left h2 (Real.sqrt_nonneg _))
  have hprod : tenV f * tenU2 f ≤ tenS f ^ 2 * tenH f := by
    have hmul := mul_le_mul (tenV_le_tenS f) hu2 (tenU2_nonneg f)
      (mul_nonneg (tenS_nonneg f) (Real.sqrt_nonneg _))
    have hsq : √(tenS f) * √(tenS f) = tenS f := Real.mul_self_sqrt (tenS_nonneg f)
    calc
      tenV f * tenU2 f ≤ (tenS f * √(tenS f)) * (√(tenS f) * tenH f) := hmul
      _ = tenS f * (√(tenS f) * √(tenS f)) * tenH f := by ring
      _ = tenS f ^ 2 * tenH f := by rw [hsq]; ring
  calc
    tenDU f ≤ √(tenV f) * √(tenU2 f) := hdu
    _ = √(tenV f * tenU2 f) := (Real.sqrt_mul (tenV_nonneg f) _).symm
    _ ≤ √(tenS f ^ 2 * tenH f) := Real.sqrt_le_sqrt hprod
    _ = tenS f * √(tenH f) := by
        rw [Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq (tenS_nonneg f)]

/-- `(tr G²)² ≤ (tr G)(tr G³)`: `tenS f ^ 2 ≤ (∑ f²) * tenV f`. -/
lemma tenS_sq_le_tenV :
    tenS f ^ 2 ≤ (∑ a, ∑ b, ∑ c, f a b c ^ 2) * tenV f := by
  have heq : ∑ a, ∑ b, ∑ c, f a b c * kerD f a b c = tenS f := by
    calc
      (∑ a, ∑ b, ∑ c, f a b c * kerD f a b c)
        = ∑ a, ∑ b, ∑ c, ∑ e, (f a b c * f a b e) * kerG f e c := by
            refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
              Finset.sum_congr rfl fun c _ ↦ ?_
            rw [kerD, Finset.mul_sum]
            exact Finset.sum_congr rfl fun e _ ↦ by ring
      _ = ∑ c, ∑ a, ∑ b, ∑ e, (f a b c * f a b e) * kerG f e c :=
            sum3_rot (fun a b c ↦ ∑ e, (f a b c * f a b e) * kerG f e c)
      _ = ∑ c, ∑ e, ∑ a, ∑ b, (f a b c * f a b e) * kerG f e c :=
            Finset.sum_congr rfl fun c _ ↦ sum3_rot (fun a b e ↦ (f a b c * f a b e) * kerG f e c)
      _ = ∑ c, ∑ e, kerG f c e ^ 2 := by
            refine Finset.sum_congr rfl fun c _ ↦ Finset.sum_congr rfl fun e _ ↦ ?_
            simp only [← Finset.sum_mul]
            rw [show (∑ a, ∑ b, f a b c * f a b e) = kerG f c e from rfl,
              kerG_symm f e c, sq]
      _ = tenS f := rfl
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset (ι × ι × ι))
    (fun p ↦ f p.1 p.2.1 p.2.2) (fun p ↦ kerD f p.1 p.2.1 p.2.2)
  simp only [Fintype.sum_prod_type] at hcs
  rwa [heq, ← tenV_eq_sum_sq] at hcs

/-- Quadratic-form operator-norm bound `‖G v‖² ≤ √s ⟨v, G v⟩` without eigenvalues. -/
lemma kerG_quad_le (v : ι → ℝ) :
    (∑ e, (∑ d, kerG f e d * v d) ^ 2) ≤ √(tenS f) * (∑ c, ∑ d, v c * kerG f c d * v d) := by
  obtain ⟨u, hu⟩ : ∃ u : T2 ι, u = fun a b ↦ ∑ d, f a b d * v d := ⟨_, rfl⟩
  have huu : ip2 u u = ∑ c, ∑ d, v c * kerG f c d * v d := by
    calc
      ip2 u u = ∑ a, ∑ b, ∑ c, ∑ d, (f a b c * f a b d) * (v c * v d) := by
        rw [hu]; unfold ip2
        refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦ ?_
        rw [Finset.sum_mul_sum]
        exact Finset.sum_congr rfl fun c _ ↦ Finset.sum_congr rfl fun d _ ↦ by ring
      _ = ∑ c, ∑ d, ∑ a, ∑ b, (f a b c * f a b d) * (v c * v d) :=
        swap4 (fun a b c d ↦ (f a b c * f a b d) * (v c * v d))
      _ = ∑ c, ∑ d, v c * kerG f c d * v d := by
        refine Finset.sum_congr rfl fun c _ ↦ Finset.sum_congr rfl fun d _ ↦ ?_
        simp only [← Finset.sum_mul]
        rw [show (∑ a, ∑ b, f a b c * f a b d) = kerG f c d from rfl]; ring
  have hGv : ∀ e, ∑ d, kerG f e d * v d = ∑ a, ∑ b, f a b e * u a b := fun e ↦ by
    calc
      (∑ d, kerG f e d * v d)
        = ∑ d, ∑ a, ∑ b, f a b e * (f a b d * v d) := by
            refine Finset.sum_congr rfl fun d _ ↦ ?_
            rw [kerG, Finset.sum_mul]
            exact Finset.sum_congr rfl fun a _ ↦ by
              rw [Finset.sum_mul]
              exact Finset.sum_congr rfl fun b _ ↦ by ring
      _ = ∑ a, ∑ d, ∑ b, f a b e * (f a b d * v d) := Finset.sum_comm
      _ = ∑ a, ∑ b, ∑ d, f a b e * (f a b d * v d) :=
            Finset.sum_congr rfl fun a _ ↦ Finset.sum_comm
      _ = ∑ a, ∑ b, f a b e * u a b := by
            rw [hu]
            refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦ ?_
            rw [← Finset.mul_sum]
  have hCu : ip2 u (ap4 (kerC f) u) = ∑ e, (∑ d, kerG f e d * v d) ^ 2 := by
    simp only [hGv]
    calc
      ip2 u (ap4 (kerC f) u)
        = ∑ a, ∑ b, ∑ c, ∑ d, ∑ e, (u a b * u c d) * (f a b e * f c d e) := by
            unfold ip2 ap4 kerC
            refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦ ?_
            rw [Finset.mul_sum]
            refine Finset.sum_congr rfl fun c _ ↦ ?_
            rw [Finset.mul_sum]
            refine Finset.sum_congr rfl fun d _ ↦ ?_
            rw [Finset.sum_mul, Finset.mul_sum]
            exact Finset.sum_congr rfl fun e _ ↦ by ring
      _ = ∑ a, ∑ b, ∑ e, ∑ c, ∑ d, (u a b * u c d) * (f a b e * f c d e) :=
            Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
              sum3_rot (fun c d e ↦ (u a b * u c d) * (f a b e * f c d e))
      _ = ∑ e, ∑ a, ∑ b, ∑ c, ∑ d, (u a b * u c d) * (f a b e * f c d e) :=
            sum3_rot (fun a b e ↦ ∑ c, ∑ d, (u a b * u c d) * (f a b e * f c d e))
      _ = ∑ e, (∑ a, ∑ b, f a b e * u a b) ^ 2 := by
            refine Finset.sum_congr rfl fun e _ ↦ ?_
            rw [sq, Finset.sum_mul_sum]
            refine Finset.sum_congr rfl fun a _ ↦ ?_
            simp only [Finset.sum_mul_sum]
            rw [Finset.sum_comm]
            exact Finset.sum_congr rfl fun b _ ↦ Finset.sum_congr rfl fun c _ ↦
              Finset.sum_congr rfl fun d _ ↦ by ring
  have hCnorm : ip4 (kerC f) (kerC f) = tenS f := by
    rw [tenS_eq_sum_kerC_sq]; simp only [ip4, sq]
  have hcs := ip2_ap4_self_sq_le (kerC f) u
  rw [hCnorm, hCu] at hcs
  have h3 : (∑ e, (∑ d, kerG f e d * v d) ^ 2) ^ 2 ≤ tenS f * ip2 u u ^ 2 := by nlinarith
  have hs := le_sqrt_mul_sqrt_of_sq_le (tenS_nonneg f) h3
  rwa [Real.sqrt_sq (ip2_self_nonneg u), huu] at hs

/-- `tr(G⁴) ≤ √s tr(G³)` without eigenvalues. -/
lemma tenG4_le :
    (∑ a, ∑ c, (∑ d, kerG f c d * kerG f a d) ^ 2) ≤ √(tenS f) * tenV f := by
  calc
    (∑ a, ∑ c, (∑ d, kerG f c d * kerG f a d) ^ 2)
      ≤ ∑ a, √(tenS f) * (∑ c, ∑ d, kerG f a c * kerG f c d * kerG f a d) :=
        Finset.sum_le_sum fun a _ ↦ kerG_quad_le f (fun d ↦ kerG f a d)
    _ = √(tenS f) * tenV f := by
        rw [← Finset.mul_sum]
        congr 1
        unfold tenV
        refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun c _ ↦
          Finset.sum_congr rfl fun d _ ↦ ?_
        rw [kerG_symm f a d]

end contractions

/-! ### Polynomial Observables, First-Chaos Representation, and OU Rules -/

section observables

variable {ι : Type*} [Fintype ι]

/-- Signed unit step `sgn(y) ∈ {-1, 0, 1}` with `sgn(0) = 0`. -/
def realSign (y : ℝ) : ℝ :=
  if 0 < y then 1 else if y < 0 then -1 else 0

omit [Fintype ι] in
lemma realSign_sq_le_one (y : ℝ) : realSign y ^ 2 ≤ 1 := by
  unfold realSign
  split_ifs <;> norm_num

omit [Fintype ι] in
lemma realSign_mul_self_eq_abs (y : ℝ) : realSign y * y = |y| := by
  unfold realSign
  rcases lt_trichotomy y 0 with hy | rfl | hy
  · have hpos : ¬ (0 < y) := not_lt.2 hy.le
    simp only [hpos, hy, ↓reduceIte, abs_of_neg hy]; ring
  · simp
  · simp only [hy, ↓reduceIte, abs_of_pos hy, one_mul]

/-- Slice contraction trace `m = tr(M²) = 36 tenS(f)`. -/
def rcM (F : MvPolynomial ι ℝ) : ℝ := 36 * tenS (cubicKernel F)

/-- Symmetrized 4-contraction norm `u = ‖U_sym‖² = 36 tenH(f)`. -/
def rcU (F : MvPolynomial ι ℝ) : ℝ := 36 * tenH (cubicKernel F)

/-- Cubic slice trace `t₃ = tr(M³) = 216 tenV(f)`. -/
def rcT3 (F : MvPolynomial ι ℝ) : ℝ := 216 * tenV (cubicKernel F)

/-- Fourth cumulant `s = E(F⁴) - 3 (E(F²))²`. -/
def rcS (E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ) (F : MvPolynomial ι ℝ) : ℝ :=
  E (F ^ 4) - 3 * E (F ^ 2) ^ 2

/-- Normalized gradient norm squared `τ = (1/3) Γ(F, F)`. -/
def rcTau (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ :=
  C (1 / 3 : ℝ) * gam F F

/-- Normalized Hessian norm squared `η = (1/6) Σⱼ Γ(∂ⱼF, ∂ⱼF)`. -/
def rcEta (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ :=
  C (1 / 6 : ℝ) * gam2 F

/-- Unsigned polynomial part `(1/2) Γ(F, τ)` of `σ_r = sgn(F) * (1/2) ⟨∇F, ∇τ⟩`. -/
def rcSigPoly (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ :=
  C (1 / 2 : ℝ) * gam F (rcTau F)

/-- Unsigned polynomial part `(1/2) Γ(F, η)` of `ν_r = sgn(F) * (1/2) ⟨∇F, ∇η⟩`. -/
def rcNuPoly (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ :=
  C (1 / 2 : ℝ) * gam F (rcEta F)

/-- `w_τ = Γ(τ, τ)`. -/
def rcWT (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ :=
  gam (rcTau F) (rcTau F)

/-- `w_{τη} = Γ(τ, η)`. -/
def rcWTE (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ :=
  gam (rcTau F) (rcEta F)

/-- `w_η = Γ(η, η)`. -/
def rcWE (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ :=
  gam (rcEta F) (rcEta F)

/-- Signed radial projection `σ_r(x) = sgn(F(x)) * eval x (rcSigPoly F)`. -/
def rcSigR (F : MvPolynomial ι ℝ) (x : ι → ℝ) : ℝ :=
  realSign (eval x F) * eval x (rcSigPoly F)

/-- Signed radial Hessian projection `ν_r(x) = sgn(F(x)) * eval x (rcNuPoly F)`. -/
def rcNuR (F : MvPolynomial ι ℝ) (x : ι → ℝ) : ℝ :=
  realSign (eval x F) * eval x (rcNuPoly F)

omit [Fintype ι] in
lemma cubicKernel_cyc (F : MvPolynomial ι ℝ) (i j k : ι) :
    cubicKernel F k i j = cubicKernel F i j k := by
  have hrev : cubicKernel F k i j = cubicKernel F j i k := by
    unfold cubicKernel; rw [kern_rev]
  rw [hrev, cubicKernel_symm12]

/-- Any first-chaos polynomial with constant first derivatives is a linear form. -/
lemma chaos1_eq_sum {Y : MvPolynomial ι ℝ} {u : ι → ℝ} (hY : ouL Y = -Y)
    (hu : ∀ k, pderiv k Y = C (u k)) :
    Y = ∑ k, C (u k) * X k := by
  have hL : ouL Y = -(∑ k, C (u k) * X k) := by
    rw [ouL_apply, ← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl fun k _ ↦ ?_
    rw [hu k, pderiv_C, zero_sub, mul_comm]
  rw [hY] at hL
  exact neg_inj.mp hL

lemma pderiv_linear [DecidableEq ι] (u : ι → ℝ) (i : ι) :
    pderiv i (∑ l, C (u l) * X l) = C (u i) := by
  rw [map_sum]
  have hterm : ∀ l, pderiv i (C (u l) * X l) = if l = i then C (u l) else 0 := fun l ↦ by
    rw [pderiv_C_mul, pderiv_X, Pi.single_apply]
    split_ifs <;> simp
  simp only [hterm, Finset.sum_ite_eq', Finset.mem_univ, ↓reduceIte]

lemma ouL_linear [DecidableEq ι] (u : ι → ℝ) :
    ouL (∑ l, C (u l) * X l) = -(∑ l, C (u l) * X l) := by
  rw [ouL_apply, ← Finset.sum_neg_distrib]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  rw [pderiv_linear, pderiv_C, zero_sub, mul_comm]

lemma Chaos3.pderiv2_eq_sum [DecidableEq ι] {F : MvPolynomial ι ℝ} (hF : Chaos3 F) (i j : ι) :
    pderiv i (pderiv j F) = ∑ k, C (6 * cubicKernel F i j k) * X k := by
  refine chaos1_eq_sum (hF.ouL_pderiv2 i j) fun k ↦ ?_
  rw [hF.pderiv3_eq, ← cubicKernel_cyc F i j k, cubicKernel]
  congr 1; ring

/-- A third-chaos polynomial whose third-derivative kernel vanishes is identically zero. -/
theorem Chaos3.eq_zero_of_cubicKernel_zero [DecidableEq ι] {F : MvPolynomial ι ℝ}
    (hF : Chaos3 F) (hf : ∀ i j k, cubicKernel F i j k = 0) :
    F = 0 := by
  have hp2 : ∀ i j, pderiv i (pderiv j F) = 0 := fun i j ↦ by
    rw [hF.pderiv2_eq_sum]
    simp [hf]
  have hp1 : ∀ j, pderiv j F = 0 := fun j ↦ by
    have hL := hF.ouL_pderiv j
    rw [ouL_apply] at hL
    have h0 : (∑ i, (pderiv i (pderiv i (pderiv j F)) - X i * pderiv i (pderiv j F))) = 0 := by
      simp [hp2]
    rw [h0] at hL
    have hmul : C (1 / 2 : ℝ) * -(2 * pderiv j F) = 0 := by rw [← hL, mul_zero]
    have hc : C (1 / 2 : ℝ) * -(2 * pderiv j F) = -pderiv j F := by
      rw [show (2 : MvPolynomial ι ℝ) = C 2 from (map_ofNat C 2).symm, mul_neg, ← mul_assoc,
        ← C_mul]
      norm_num
    rw [hc, neg_eq_zero] at hmul
    exact hmul
  have hL := hF.eig
  rw [ouL_apply] at hL
  have h0 : (∑ i, (pderiv i (pderiv i F) - X i * pderiv i F)) = 0 := by simp [hp1]
  rw [h0] at hL
  have hmul : C (1 / 3 : ℝ) * -(3 * F) = 0 := by rw [← hL, mul_zero]
  have hc : C (1 / 3 : ℝ) * -(3 * F) = -F := by
    rw [show (3 : MvPolynomial ι ℝ) = C 3 from (map_ofNat C 3).symm, mul_neg, ← mul_assoc, ← C_mul]
    norm_num
  rw [hc, neg_eq_zero] at hmul
  exact hmul

/-- Explicit quadratic-form identity `rcEta F = 6 Σ_{k,l} kerG_{k,l} X_k X_l`. -/
lemma Chaos3.rcEta_eq [DecidableEq ι] {F : MvPolynomial ι ℝ} (hF : Chaos3 F) :
    rcEta F = ∑ k, ∑ l, C (6 * kerG (cubicKernel F) k l) * (X k * X l) := by
  unfold rcEta gam2 gam
  simp only [hF.pderiv2_eq_sum]
  calc
    C (1 / 6 : ℝ) * (∑ j, ∑ i, (∑ k, C (6 * cubicKernel F i j k) * X k)
        * (∑ l, C (6 * cubicKernel F i j l) * X l))
      = ∑ j, ∑ i, ∑ k, ∑ l,
          C (6 * (cubicKernel F j i k * cubicKernel F j i l)) * (X k * X l) := by
          rw [Finset.mul_sum]
          refine Finset.sum_congr rfl fun j _ ↦ ?_
          rw [Finset.mul_sum]
          refine Finset.sum_congr rfl fun i _ ↦ ?_
          rw [Finset.sum_mul_sum, Finset.mul_sum]
          refine Finset.sum_congr rfl fun k _ ↦ ?_
          rw [Finset.mul_sum]
          refine Finset.sum_congr rfl fun l _ ↦ ?_
          rw [cubicKernel_symm12 F i j k, cubicKernel_symm12 F i j l]
          have hc : (C (1 / 6 : ℝ) : MvPolynomial ι ℝ)
              * (C (6 * cubicKernel F j i k) * C (6 * cubicKernel F j i l))
              = C (6 * (cubicKernel F j i k * cubicKernel F j i l)) := by
            rw [← C_mul, ← C_mul]; congr 1; ring
          linear_combination (X k * X l) * hc
    _ = ∑ k, ∑ l, ∑ j, ∑ i,
          C (6 * (cubicKernel F j i k * cubicKernel F j i l)) * (X k * X l) :=
        swap4 (fun j i k l ↦ C (6 * (cubicKernel F j i k * cubicKernel F j i l)) * (X k * X l))
    _ = ∑ k, ∑ l, C (6 * kerG (cubicKernel F) k l) * (X k * X l) := by
        refine Finset.sum_congr rfl fun k _ ↦ Finset.sum_congr rfl fun l _ ↦ ?_
        simp only [← Finset.sum_mul, ← map_sum]
        congr 2
        unfold kerG
        rw [Finset.mul_sum]
        exact Finset.sum_congr rfl fun j _ ↦ (Finset.mul_sum _ _ _).symm

/-- `∂ₐ(rcEta F) = Σ_l C(12 kerG_{a,l}) X_l`. -/
lemma Chaos3.pderiv_rcEta [DecidableEq ι] {F : MvPolynomial ι ℝ} (hF : Chaos3 F) (a : ι) :
    pderiv a (rcEta F) = ∑ l, C (12 * kerG (cubicKernel F) a l) * X l := by
  rw [hF.rcEta_eq, map_sum]
  have h1 : ∀ k, pderiv a (∑ l, C (6 * kerG (cubicKernel F) k l) * (X k * X l))
      = (if k = a then ∑ l, C (6 * kerG (cubicKernel F) a l) * X l else 0)
        + C (6 * kerG (cubicKernel F) k a) * X k := fun k ↦ by
    rw [map_sum]
    have hkl : ∀ l, pderiv a (C (6 * kerG (cubicKernel F) k l) * (X k * X l))
        = (if k = a then C (6 * kerG (cubicKernel F) a l) * X l else 0)
          + (if l = a then C (6 * kerG (cubicKernel F) k a) * X k else 0) := fun l ↦ by
      rw [pderiv_C_mul, pderiv_mul, pderiv_X, pderiv_X, Pi.single_apply, Pi.single_apply]
      by_cases hka : k = a <;> by_cases hla : l = a
      · subst hka; subst hla; simp; ring
      · subst hka; simp [hla]
      · subst hla; simp [hka]
      · simp [hka, hla]
    simp only [hkl, Finset.sum_add_distrib, Finset.sum_ite_eq', Finset.mem_univ, ↓reduceIte]
    by_cases hka : k = a
    · subst hka; simp
    · simp [hka]
  simp only [h1, Finset.sum_add_distrib, Finset.sum_ite_eq', Finset.mem_univ, ↓reduceIte]
  rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun l _ ↦ ?_
  rw [kerG_symm (cubicKernel F) l a, ← add_mul, ← map_add]
  congr 2; ring

lemma Chaos3.ouL_pderiv_rcEta [DecidableEq ι] {F : MvPolynomial ι ℝ} (hF : Chaos3 F) (a : ι) :
    ouL (pderiv a (rcEta F)) = -pderiv a (rcEta F) := by
  rw [hF.pderiv_rcEta]
  exact ouL_linear _

/-- `ouL τ = 4 (η - τ)`. -/
lemma Chaos3.ouL_rcTau [DecidableEq ι] {F : MvPolynomial ι ℝ} (hF : Chaos3 F) :
    ouL (rcTau F) = 4 * (rcEta F - rcTau F) := by
  unfold rcTau rcEta
  rw [ouL_C_mul, hF.ouL_gam]
  have hc1 : C (1 / 3 : ℝ) * (2 : MvPolynomial ι ℝ) = 4 * C (1 / 6 : ℝ) := by
    rw [show (2 : MvPolynomial ι ℝ) = C 2 from (map_ofNat C 2).symm,
      show (4 : MvPolynomial ι ℝ) = C 4 from (map_ofNat C 4).symm, ← C_mul, ← C_mul]
    norm_num
  linear_combination gam2 F * hc1

/-- `ouL η = -2 (η - 1)` when `E (F * F) = 1`. -/
lemma Chaos3.ouL_rcEta [DecidableEq ι] {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ}
    (hE : IsGaussianExpectation E) {F : MvPolynomial ι ℝ} (hF : Chaos3 F)
    (hF2 : E (F * F) = 1) :
    ouL (rcEta F) = -(2 * (rcEta F - C 1)) := by
  unfold rcEta
  rw [ouL_C_mul, hF.ouL_gam2, hF.gam3_eq hE, hF2]
  have hc : (C (1 / 6 : ℝ) : MvPolynomial ι ℝ) * (2 * C (6 * (1 : ℝ))) = 2 * C 1 := by
    rw [show (2 : MvPolynomial ι ℝ) = C 2 from (map_ofNat C 2).symm, ← C_mul, ← C_mul, ← C_mul]
    norm_num
  linear_combination hc

/-- `ouL ((η - 1)²) = 2 w_η - 4 (η - 1)²` when `E (F * F) = 1`. -/
lemma Chaos3.ouL_rcEta_sub_one_sq [DecidableEq ι] {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ}
    (hE : IsGaussianExpectation E) {F : MvPolynomial ι ℝ} (hF : Chaos3 F)
    (hF2 : E (F * F) = 1) :
    ouL ((rcEta F - C 1) ^ 2) = 2 * rcWE F - 4 * (rcEta F - C 1) ^ 2 := by
  have hd : ouL (rcEta F - C 1) = -(2 * (rcEta F - C 1)) := by
    rw [map_sub, hF.ouL_rcEta hE hF2, ouL_C, sub_zero]
  have hg : gam (rcEta F - C 1) (rcEta F - C 1) = rcWE F := by
    unfold gam rcWE
    refine Finset.sum_congr rfl fun i _ ↦ ?_
    simp [map_sub]
  rw [sq, ouL_mul, hd, hg]
  ring

/-- Generator action on any quadratic form `Σ_{a,b} A_{ab} (∂ₐη)(∂_bη)`. -/
lemma Chaos3.ouL_quad_pderiv_rcEta [DecidableEq ι] {F : MvPolynomial ι ℝ} (hF : Chaos3 F)
    (A : ι → ι → ℝ) :
    ouL (∑ a, ∑ b, C (A a b) * (pderiv a (rcEta F) * pderiv b (rcEta F)))
      = C (288 * ∑ a, ∑ b, A a b * (∑ l, kerG (cubicKernel F) a l * kerG (cubicKernel F) b l))
        - 2 * (∑ a, ∑ b, C (A a b) * (pderiv a (rcEta F) * pderiv b (rcEta F))) := by
  have hgam : ∀ a b, gam (pderiv a (rcEta F)) (pderiv b (rcEta F))
      = C (144 * ∑ l, kerG (cubicKernel F) a l * kerG (cubicKernel F) b l) := fun a b ↦ by
    unfold gam
    have hp : ∀ k x, pderiv k (pderiv x (rcEta F)) = C (12 * kerG (cubicKernel F) x k) :=
      fun k x ↦ by rw [hF.pderiv_rcEta, pderiv_linear]
    simp only [hp, ← map_mul, ← map_sum]
    congr 1
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun l _ ↦ by ring
  have hLHS : ouL (∑ a, ∑ b, C (A a b) * (pderiv a (rcEta F) * pderiv b (rcEta F)))
      = ∑ a, ∑ b, (C (288 * (A a b * ∑ l, kerG (cubicKernel F) a l * kerG (cubicKernel F) b l))
          - 2 * (C (A a b) * (pderiv a (rcEta F) * pderiv b (rcEta F)))) := by
    rw [map_sum]
    refine Finset.sum_congr rfl fun a _ ↦ ?_
    rw [map_sum]
    refine Finset.sum_congr rfl fun b _ ↦ ?_
    rw [ouL_C_mul, ouL_mul, hF.ouL_pderiv_rcEta, hF.ouL_pderiv_rcEta, hgam]
    have hc : (C (A a b) : MvPolynomial ι ℝ)
        * (2 * C (144 * ∑ l, kerG (cubicKernel F) a l * kerG (cubicKernel F) b l))
        = C (288 * (A a b * ∑ l, kerG (cubicKernel F) a l * kerG (cubicKernel F) b l)) := by
      rw [show (2 : MvPolynomial ι ℝ) = C 2 from (map_ofNat C 2).symm, ← C_mul, ← C_mul]
      congr 1; ring
    linear_combination hc
  rw [hLHS]
  simp only [Finset.sum_sub_distrib, ← Finset.mul_sum, ← map_sum]

/-- `ouL (rcWE F) = C (8 * rcM F) - 2 * rcWE F`. -/
lemma Chaos3.ouL_rcWE [DecidableEq ι] {F : MvPolynomial ι ℝ} (hF : Chaos3 F) :
    ouL (rcWE F) = C (8 * rcM F) - 2 * rcWE F := by
  have hrew : rcWE F = ∑ a, ∑ b, C (if a = b then (1 : ℝ) else 0)
      * (pderiv a (rcEta F) * pderiv b (rcEta F)) := by
    unfold rcWE gam
    refine Finset.sum_congr rfl fun a _ ↦ ?_
    rw [Finset.sum_eq_single a]
    · simp
    · intro b _ hba; simp [Ne.symm hba]
    · intro ha; exact absurd (Finset.mem_univ a) ha
  rw [hrew, hF.ouL_quad_pderiv_rcEta]
  congr 2
  unfold rcM tenS
  have hsum : (∑ a, ∑ b, (if a = b then (1 : ℝ) else 0)
      * ∑ l, kerG (cubicKernel F) a l * kerG (cubicKernel F) b l)
      = ∑ a, ∑ l, kerG (cubicKernel F) a l ^ 2 := by
    refine Finset.sum_congr rfl fun a _ ↦ ?_
    rw [Finset.sum_eq_single a]
    · simp [sq]
    · intro b _ hba; simp [Ne.symm hba]
    · intro ha; exact absurd (Finset.mem_univ a) ha
  rw [hsum]; ring

end observables

/-! ### Pointwise Inequalities and `3 × 3` Gradient Gram Completion -/

section pointwise

variable {ι : Type*} [Fintype ι]

lemma eval_gam_self_nonneg (P : MvPolynomial ι ℝ) (x : ι → ℝ) :
    0 ≤ eval x (gam P P) := by
  simp only [gam, map_sum, map_mul]
  exact Finset.sum_nonneg fun _ _ ↦ mul_self_nonneg _

lemma eval_rcTau_nonneg (F : MvPolynomial ι ℝ) (x : ι → ℝ) :
    0 ≤ eval x (rcTau F) := by
  simp only [rcTau, map_mul, eval_C]
  exact mul_nonneg (by norm_num) (eval_gam_self_nonneg F x)

lemma eval_rcEta_nonneg (F : MvPolynomial ι ℝ) (x : ι → ℝ) :
    0 ≤ eval x (rcEta F) := by
  simp only [rcEta, gam2, map_mul, eval_C, map_sum]
  exact mul_nonneg (by norm_num) (Finset.sum_nonneg fun j _ ↦ eval_gam_self_nonneg _ x)

lemma eval_rcWT_nonneg (F : MvPolynomial ι ℝ) (x : ι → ℝ) :
    0 ≤ eval x (rcWT F) := eval_gam_self_nonneg _ x

lemma eval_rcWE_nonneg (F : MvPolynomial ι ℝ) (x : ι → ℝ) :
    0 ≤ eval x (rcWE F) := eval_gam_self_nonneg _ x

/-- Pointwise operator-norm bound `w_η(x) ≤ 4 √m η(x)`. -/
theorem Chaos3.eval_rcWE_le [DecidableEq ι] {F : MvPolynomial ι ℝ} (hF : Chaos3 F) (x : ι → ℝ) :
    eval x (rcWE F) ≤ 4 * √(rcM F) * eval x (rcEta F) := by
  have heta : eval x (rcEta F) = 6 * ∑ c, ∑ d, x c * kerG (cubicKernel F) c d * x d := by
    rw [hF.rcEta_eq]
    simp only [map_sum, map_mul, eval_C, eval_X, Finset.mul_sum]
    exact Finset.sum_congr rfl fun c _ ↦ Finset.sum_congr rfl fun d _ ↦ by ring
  have hwe : eval x (rcWE F) = 144 * ∑ e, (∑ d, kerG (cubicKernel F) e d * x d) ^ 2 := by
    unfold rcWE gam
    rw [map_sum, Finset.mul_sum]
    refine Finset.sum_congr rfl fun e _ ↦ ?_
    simp only [hF.pderiv_rcEta, map_mul, map_sum, eval_C, eval_X]
    have hlin : (∑ d, 12 * kerG (cubicKernel F) e d * x d)
        = 12 * ∑ d, kerG (cubicKernel F) e d * x d := by
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun d _ ↦ by ring
    rw [hlin]; ring
  have hsqrt : √(rcM F) = 6 * √(tenS (cubicKernel F)) := by
    unfold rcM
    rw [Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 36), show √(36 : ℝ) = 6 by
      rw [show (36 : ℝ) = 6 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]]
  have hq := kerG_quad_le (cubicKernel F) x
  rw [hwe, heta, hsqrt]
  linarith

/-- Pointwise Hessian-gradient Cauchy–Schwarz `rcSigPoly(x)² ≤ 6 τ(x)² η(x)`. -/
theorem rcSigPoly_sq_le (F : MvPolynomial ι ℝ) (x : ι → ℝ) :
    eval x (rcSigPoly F) ^ 2 ≤ 6 * eval x (rcTau F) ^ 2 * eval x (rcEta F) := by
  have hp : ∀ a, pderiv a (rcTau F) = C (2 / 3 : ℝ) * ∑ b, pderiv a (pderiv b F) * pderiv b F :=
    fun a ↦ by
    unfold rcTau gam
    rw [pderiv_C_mul, map_sum, Finset.mul_sum, Finset.mul_sum]
    refine Finset.sum_congr rfl fun b _ ↦ ?_
    rw [pderiv_mul]
    have hc : (C (1 / 3 : ℝ) : MvPolynomial ι ℝ) * 2 = C (2 / 3 : ℝ) := by
      rw [show (2 : MvPolynomial ι ℝ) = C 2 from (map_ofNat C 2).symm, ← C_mul]; norm_num
    linear_combination (pderiv a (pderiv b F) * pderiv b F) * hc
  have hsig : eval x (rcSigPoly F)
      = (1 / 3 : ℝ) * ∑ p : ι × ι,
          (eval x (pderiv p.1 F) * eval x (pderiv p.2 F))
          * eval x (pderiv p.1 (pderiv p.2 F)) := by
    rw [Fintype.sum_prod_type]
    unfold rcSigPoly gam
    simp only [hp, map_mul, eval_C, map_sum, Finset.mul_sum]
    refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦ by ring
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset (ι × ι))
    (fun p ↦ eval x (pderiv p.1 F) * eval x (pderiv p.2 F))
    (fun p ↦ eval x (pderiv p.1 (pderiv p.2 F)))
  have h1 : (∑ p : ι × ι, (eval x (pderiv p.1 F) * eval x (pderiv p.2 F)) ^ 2)
      = 9 * eval x (rcTau F) ^ 2 := by
    rw [Fintype.sum_prod_type]
    have htau : 3 * eval x (rcTau F) = ∑ a, eval x (pderiv a F) ^ 2 := by
      simp only [rcTau, gam, map_mul, eval_C, map_sum, sq]; ring
    calc
      (∑ a, ∑ b, (eval x (pderiv a F) * eval x (pderiv b F)) ^ 2)
        = (∑ a, eval x (pderiv a F) ^ 2) * (∑ b, eval x (pderiv b F) ^ 2) := by
            rw [Finset.sum_mul]
            refine Finset.sum_congr rfl fun a _ ↦ ?_
            rw [Finset.mul_sum]
            exact Finset.sum_congr rfl fun b _ ↦ by ring
      _ = (3 * eval x (rcTau F)) * (3 * eval x (rcTau F)) := by rw [← htau]
      _ = 9 * eval x (rcTau F) ^ 2 := by ring
  have h2 : (∑ p : ι × ι, eval x (pderiv p.1 (pderiv p.2 F)) ^ 2) = 6 * eval x (rcEta F) := by
    rw [Fintype.sum_prod_type, Finset.sum_comm]
    simp only [rcEta, gam2, gam, map_mul, eval_C, map_sum, sq]
    ring
  rw [h1, h2] at hcs
  rw [hsig]
  nlinarith

theorem rcSigR_sq_le (F : MvPolynomial ι ℝ) (x : ι → ℝ) :
    rcSigR F x ^ 2 ≤ 6 * eval x (rcTau F) ^ 2 * eval x (rcEta F) := by
  unfold rcSigR
  have hs := realSign_sq_le_one (eval x F)
  have hp := rcSigPoly_sq_le F x
  calc
    (realSign (eval x F) * eval x (rcSigPoly F)) ^ 2
      = realSign (eval x F) ^ 2 * eval x (rcSigPoly F) ^ 2 := by ring
    _ ≤ 1 * eval x (rcSigPoly F) ^ 2 :=
        mul_le_mul_of_nonneg_right hs (sq_nonneg _)
    _ ≤ 6 * eval x (rcTau F) ^ 2 * eval x (rcEta F) := by linarith

lemma rcNuR_sq_le_poly (F : MvPolynomial ι ℝ) (x : ι → ℝ) :
    rcNuR F x ^ 2 ≤ eval x (rcNuPoly F) ^ 2 := by
  unfold rcNuR
  have hs := realSign_sq_le_one (eval x F)
  calc
    (realSign (eval x F) * eval x (rcNuPoly F)) ^ 2
      = realSign (eval x F) ^ 2 * eval x (rcNuPoly F) ^ 2 := by ring
    _ ≤ 1 * eval x (rcNuPoly F) ^ 2 := mul_le_mul_of_nonneg_right hs (sq_nonneg _)
    _ = eval x (rcNuPoly F) ^ 2 := one_mul _

/-- Pointwise operator-norm radial Hessian bound `rcNuPoly(x)² ≤ 3 √m τ(x) η(x)`. -/
theorem Chaos3.rcNuPoly_sq_le_op [DecidableEq ι] {F : MvPolynomial ι ℝ} (hF : Chaos3 F)
    (x : ι → ℝ) :
    eval x (rcNuPoly F) ^ 2 ≤ 3 * √(rcM F) * eval x (rcTau F) * eval x (rcEta F) := by
  have hcs : (eval x (gam F (rcEta F))) ^ 2
      ≤ eval x (gam F F) * eval x (rcWE F) := by
    have h := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset ι)
      (fun i ↦ eval x (pderiv i F)) (fun i ↦ eval x (pderiv i (rcEta F)))
    simpa only [gam, rcWE, map_sum, map_mul, sq] using h
  have hnu : eval x (rcNuPoly F) ^ 2 = (1 / 4 : ℝ) * eval x (gam F (rcEta F)) ^ 2 := by
    simp only [rcNuPoly, map_mul, eval_C]; ring
  have htau : eval x (gam F F) = 3 * eval x (rcTau F) := by
    simp only [rcTau, map_mul, eval_C]; ring
  have hwe := hF.eval_rcWE_le x
  have hprod : eval x (gam F F) * eval x (rcWE F)
      ≤ (3 * eval x (rcTau F)) * (4 * √(rcM F) * eval x (rcEta F)) := by
    rw [htau]
    exact mul_le_mul_of_nonneg_left hwe (by linarith [eval_rcTau_nonneg F x])
  rw [hnu]
  linarith

theorem Chaos3.rcNuR_sq_le_op [DecidableEq ι] {F : MvPolynomial ι ℝ} (hF : Chaos3 F)
    (x : ι → ℝ) :
    rcNuR F x ^ 2 ≤ 3 * √(rcM F) * eval x (rcTau F) * eval x (rcEta F) :=
  (rcNuR_sq_le_poly F x).trans (hF.rcNuPoly_sq_le_op x)

lemma rcNuR_eq_zero_of_rcTau_zero (F : MvPolynomial ι ℝ) (x : ι → ℝ)
    (h0 : eval x (rcTau F) = 0) :
    rcNuR F x = 0 := by
  have hgam : eval x (gam F F) = 0 := by
    simp only [rcTau, map_mul, eval_C] at h0; linarith
  have hcs : eval x (gam F (rcEta F)) ^ 2 ≤ eval x (gam F F) * eval x (rcWE F) := by
    have h := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset ι)
      (fun i ↦ eval x (pderiv i F)) (fun i ↦ eval x (pderiv i (rcEta F)))
    simpa only [gam, rcWE, map_sum, map_mul, sq] using h
  rw [hgam, zero_mul] at hcs
  have hnu0 : eval x (gam F (rcEta F)) = 0 := sq_eq_zero_iff.mp (le_antisymm hcs (sq_nonneg _))
  unfold rcNuR rcNuPoly
  simp [hnu0]

/-- Pointwise `3 × 3` gradient Gram completion cone `C_gram ≥ 0`. -/
theorem rcGram3_nonneg (F : MvPolynomial ι ℝ) (x : ι → ℝ)
    {mu00 mu01 mu11t lA lNu T3 : ℝ}
    (hmu00 : 0 < mu00)
    (hDw : 0 < mu00 * mu11t - mu01 ^ 2)
    (hDg : 0 ≤ (mu00 * mu11t - mu01 ^ 2) * T3
      - (3 / 16 : ℝ) * (mu11t * lA ^ 2 - 2 * mu01 * lA * lNu + mu00 * lNu ^ 2)) :
    0 ≤ mu00 * eval x (rcWT F) + 2 * mu01 * eval x (rcWTE F) + mu11t * eval x (rcWE F)
      + lA * rcSigR F x + lNu * rcNuR F x + T3 * eval x (rcTau F) := by
  let Dw := mu00 * mu11t - mu01 ^ 2
  let Dg := Dw * T3 - (3 / 16 : ℝ) * (mu11t * lA ^ 2 - 2 * mu01 * lA * lNu + mu00 * lNu ^ 2)
  have hT3_nn : 0 ≤ T3 := by
    have hq_nn : 0 ≤ mu00 * (mu11t * lA ^ 2 - 2 * mu01 * lA * lNu + mu00 * lNu ^ 2) := by
      have hid : mu00 * (mu11t * lA ^ 2 - 2 * mu01 * lA * lNu + mu00 * lNu ^ 2)
          = Dw * lA ^ 2 + (mu00 * lNu - mu01 * lA) ^ 2 := by unfold Dw; ring
      rw [hid]; positivity
    have hq_nn' : 0 ≤ mu11t * lA ^ 2 - 2 * mu01 * lA * lNu + mu00 * lNu ^ 2 :=
      nonneg_of_mul_nonneg_right hq_nn hmu00
    have hDT : 0 ≤ Dw * T3 := by linarith
    exact nonneg_of_mul_nonneg_right hDT hDw
  let u : ι → ℝ := fun i ↦ (1 / 2 : ℝ) * realSign (eval x F) * eval x (pderiv i F)
  let v : ι → ℝ := fun i ↦ eval x (pderiv i (rcTau F))
  let w : ι → ℝ := fun i ↦ eval x (pderiv i (rcEta F))
  have hcoord : ∀ i : ι, 0 ≤ mu00 * v i ^ 2 + 2 * mu01 * v i * w i + mu11t * w i ^ 2
      + lA * u i * v i + lNu * u i * w i + (4 / 3 : ℝ) * T3 * u i ^ 2 := fun i ↦ by
    have hpos : 0 < 4 * mu00 * Dw := by positivity
    have hid : (4 * mu00 * Dw) * (mu00 * v i ^ 2 + 2 * mu01 * v i * w i + mu11t * w i ^ 2
        + lA * u i * v i + lNu * u i * w i + (4 / 3 : ℝ) * T3 * u i ^ 2)
        = Dw * (2 * mu00 * v i + 2 * mu01 * w i + lA * u i) ^ 2
          + (2 * Dw * w i + (mu00 * lNu - mu01 * lA) * u i) ^ 2
          + (16 / 3 : ℝ) * mu00 * Dg * u i ^ 2 := by
      unfold Dg Dw; ring
    have hrhs : 0 ≤ Dw * (2 * mu00 * v i + 2 * mu01 * w i + lA * u i) ^ 2
        + (2 * Dw * w i + (mu00 * lNu - mu01 * lA) * u i) ^ 2
        + (16 / 3 : ℝ) * mu00 * Dg * u i ^ 2 := by
      have : 0 ≤ (16 / 3 : ℝ) * mu00 * Dg * u i ^ 2 := by
        have : 0 ≤ Dg := hDg
        positivity
      positivity
    rw [← hid] at hrhs
    exact nonneg_of_mul_nonneg_right hrhs hpos
  have hsum := Finset.sum_nonneg fun i (_ : i ∈ Finset.univ) ↦ hcoord i
  have hwt : (∑ i, v i ^ 2) = eval x (rcWT F) := by
    simp only [v, rcWT, gam, map_sum, map_mul, sq]
  have hwte : (∑ i, v i * w i) = eval x (rcWTE F) := by
    simp only [v, w, rcWTE, gam, map_sum, map_mul]
  have hwe : (∑ i, w i ^ 2) = eval x (rcWE F) := by
    simp only [w, rcWE, gam, map_sum, map_mul, sq]
  have hsig : (∑ i, u i * v i) = rcSigR F x := by
    simp only [u, v, rcSigR, rcSigPoly, gam, map_mul, eval_C, map_sum, Finset.mul_sum]
    exact Finset.sum_congr rfl fun i _ ↦ by ring
  have hnu : (∑ i, u i * w i) = rcNuR F x := by
    simp only [u, w, rcNuR, rcNuPoly, gam, map_mul, eval_C, map_sum, Finset.mul_sum]
    exact Finset.sum_congr rfl fun i _ ↦ by ring
  have hu2 : (4 / 3 : ℝ) * T3 * (∑ i, u i ^ 2) ≤ T3 * eval x (rcTau F) := by
    have h1 : (∑ i, u i ^ 2) ≤ (3 / 4 : ℝ) * eval x (rcTau F) := by
      have hs := realSign_sq_le_one (eval x F)
      have heq : (∑ i, u i ^ 2) = realSign (eval x F) ^ 2 * ((3 / 4 : ℝ) * eval x (rcTau F)) := by
        simp only [u, rcTau, gam, map_mul, eval_C, map_sum, Finset.mul_sum]
        exact Finset.sum_congr rfl fun i _ ↦ by ring
      rw [heq]
      calc
        realSign (eval x F) ^ 2 * ((3 / 4 : ℝ) * eval x (rcTau F))
          ≤ 1 * ((3 / 4 : ℝ) * eval x (rcTau F)) :=
            mul_le_mul_of_nonneg_right hs (by linarith [eval_rcTau_nonneg F x])
        _ = (3 / 4 : ℝ) * eval x (rcTau F) := one_mul _
    nlinarith
  have hlin : (∑ i, (mu00 * v i ^ 2 + 2 * mu01 * v i * w i + mu11t * w i ^ 2
      + lA * u i * v i + lNu * u i * w i + (4 / 3 : ℝ) * T3 * u i ^ 2))
      = mu00 * eval x (rcWT F) + 2 * mu01 * eval x (rcWTE F) + mu11t * eval x (rcWE F)
        + lA * rcSigR F x + lNu * rcNuR F x + (4 / 3 : ℝ) * T3 * (∑ i, u i ^ 2) := by
    simp only [Finset.sum_add_distrib, ← Finset.mul_sum, mul_assoc, hwt, hwte, hwe, hsig, hnu]
  linarith

end pointwise

/-! ### Exact Moment Table and Sixth-Moment / `ν_r²` / `(η - 1)⁴` Bounds -/

section moments

variable {ι : Type*} [Fintype ι] [DecidableEq ι]
variable {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ} (hE : IsGaussianExpectation E)
variable {F : MvPolynomial ι ℝ} (hF : Chaos3 F)

omit [DecidableEq ι] in
lemma rcM_nonneg : 0 ≤ rcM F := by
  unfold rcM; exact mul_nonneg (by norm_num) (tenS_nonneg _)

omit [DecidableEq ι] in
lemma rcU_nonneg : 0 ≤ rcU F := by
  unfold rcU; exact mul_nonneg (by norm_num) (tenH_nonneg _)

omit [DecidableEq ι] in
lemma rcU_le_rcM : rcU F ≤ rcM F := by
  unfold rcU rcM; linarith [tenH_le_tenS (cubicKernel F)]

omit [DecidableEq ι] in
lemma rcT3_nonneg : 0 ≤ rcT3 F := by
  unfold rcT3; exact mul_nonneg (by norm_num) (tenV_nonneg _)

omit [DecidableEq ι] in
lemma rcT3_upper : rcT3 F ≤ rcM F * √(rcM F) := by
  unfold rcT3 rcM
  have hv := tenV_le_tenS (cubicKernel F)
  have hsqrt : √(36 * tenS (cubicKernel F)) = 6 * √(tenS (cubicKernel F)) := by
    rw [Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 36),
      show √(36 : ℝ) = 6 by rw [show (36 : ℝ) = 6 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]]
  rw [hsqrt]
  linarith

include hE hF

lemma Chaos3.rcS_eq : rcS E F = 36 * rcM F + 54 * rcU F := by
  unfold rcS rcM rcU
  rw [hF.wick4 hE]
  ring

lemma Chaos3.rcS_nonneg : 0 ≤ rcS E F := by
  rw [hF.rcS_eq hE]
  linarith [rcM_nonneg (F := F), rcU_nonneg (F := F)]

/-- Any real third-chaos polynomial with `rcS E F = 0` vanishes identically. -/
theorem Chaos3.eq_zero_of_rcS_zero (hs0 : rcS E F = 0) : F = 0 := by
  have hm0 : rcM F = 0 := by
    have heq := hF.rcS_eq hE
    linarith [rcM_nonneg (F := F), rcU_nonneg (F := F)]
  have hS0 : tenS (cubicKernel F) = 0 := by unfold rcM at hm0; linarith
  have hf0 : ∀ a b c, cubicKernel F a b c = 0 := fun a b c ↦ by
    by_contra hne
    have hpos : 0 < ∑ i, ∑ j, ∑ k, cubicKernel F i j k ^ 2 := by
      have hterm : 0 < cubicKernel F a b c ^ 2 := sq_pos_of_ne_zero hne
      have h1 : cubicKernel F a b c ^ 2 ≤ ∑ k, cubicKernel F a b k ^ 2 :=
        Finset.single_le_sum (fun k _ ↦ sq_nonneg _) (Finset.mem_univ c)
      have h2 : (∑ k, cubicKernel F a b k ^ 2) ≤ ∑ j, ∑ k, cubicKernel F a j k ^ 2 :=
        Finset.single_le_sum (fun j _ ↦ Finset.sum_nonneg fun k _ ↦ sq_nonneg _)
          (Finset.mem_univ b)
      have h3 : (∑ j, ∑ k, cubicKernel F a j k ^ 2) ≤ ∑ i, ∑ j, ∑ k, cubicKernel F i j k ^ 2 :=
        Finset.single_le_sum
          (fun i _ ↦ Finset.sum_nonneg fun j _ ↦ Finset.sum_nonneg fun k _ ↦ sq_nonneg _)
          (Finset.mem_univ a)
      linarith
    linarith [tenS_pos (cubicKernel F) hpos]
  exact hF.eq_zero_of_cubicKernel_zero hf0

theorem Chaos3.rcS_pos_of_ne_zero (hne : F ≠ 0) : 0 < rcS E F := by
  rcases (hF.rcS_nonneg hE).eq_or_lt with h0 | hpos
  · exact absurd (hF.eq_zero_of_rcS_zero hE h0.symm) hne
  · exact hpos

lemma Chaos3.rcM_le_one (hF2 : E (F * F) = 1) : rcM F ≤ 1 := by
  have hker := hF.gE_sq_eq_kernel hE
  rw [hF2] at hker
  have hf2 : (∑ i, ∑ j, ∑ k, cubicKernel F i j k ^ 2) = 1 / 6 := by linarith
  have hle := tenS_le_sq_sum (cubicKernel F)
  rw [hf2] at hle
  unfold rcM; linarith

lemma Chaos3.rcS_le_90 (hF2 : E (F * F) = 1) : rcS E F ≤ 90 := by
  rw [hF.rcS_eq hE]
  linarith [hF.rcM_le_one hE hF2, rcU_le_rcM (F := F)]

lemma Chaos3.rcT3_lower (hF2 : E (F * F) = 1) : rcM F ^ 2 ≤ rcT3 F := by
  have hker := hF.gE_sq_eq_kernel hE
  rw [hF2] at hker
  have hf2 : (∑ i, ∑ j, ∑ k, cubicKernel F i j k ^ 2) = 1 / 6 := by linarith
  have hle := tenS_sq_le_tenV (cubicKernel F)
  rw [hf2] at hle
  unfold rcM rcT3; linarith

/-- **Real third-chaos sixth-moment contraction inequality**:
`E(F⁶) - 15 - 15 s ≤ -4320 t₃ + 32400 m √u + 9720 u √m + 14580 u √u` for `E(F²) = 1`. -/
theorem Chaos3.real_wick6_le (hF2 : E (F * F) = 1) :
    E (F ^ 6) - 15 - 15 * rcS E F
      ≤ -4320 * rcT3 F + 32400 * rcM F * √(rcU F)
        + 9720 * rcU F * √(rcM F) + 14580 * rcU F * √(rcU F) := by
  have hsq : E (F ^ 2) = 1 := by rw [sq]; exact hF2
  have hw6 := hF.wick6 hE
  have hlhs : E (F ^ 6) - 15 * E (F ^ 4) * E (F ^ 2) + 30 * E (F ^ 2) ^ 3
      = E (F ^ 6) - 15 - 15 * rcS E F := by
    unfold rcS; rw [hsq]; ring
  rw [hlhs] at hw6
  have hf12 := cubicKernel_symm12 F
  have ht3 := tenT3_le (cubicKernel F) hf12
  have hq := tenQ_le (cubicKernel F)
  have hdu := tenDU_le_tenS_tenH (cubicKernel F) hf12
  have hu2 : tenU2 (cubicKernel F) ≤ √(tenS (cubicKernel F)) * tenH (cubicKernel F) := by
    have h1 := tenU2_le (cubicKernel F) hf12
    have h2 : √(tenT4 (cubicKernel F)) ≤ tenH (cubicKernel F) := by
      rw [← Real.sqrt_sq (tenH_nonneg _)]
      exact Real.sqrt_le_sqrt (tenT4_le_tenH_sq _)
    exact h1.trans (mul_le_mul_of_nonneg_left h2 (Real.sqrt_nonneg _))
  have hsm : √(rcM F) = 6 * √(tenS (cubicKernel F)) := by
    unfold rcM
    rw [Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 36),
      show √(36 : ℝ) = 6 by rw [show (36 : ℝ) = 6 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]]
  have hsu : √(rcU F) = 6 * √(tenH (cubicKernel F)) := by
    unfold rcU
    rw [Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 36),
      show √(36 : ℝ) = 6 by rw [show (36 : ℝ) = 6 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]]
  rw [hsm, hsu]
  unfold rcT3 rcM rcU
  linarith

omit [DecidableEq ι] in
lemma Chaos3.gE_rcTau (hF2 : E (F * F) = 1) : E (rcTau F) = 1 := by
  rw [rcTau, C_mul_apply, hF.gE_gam hE, hF2]; ring

lemma Chaos3.gE_rcEta (hF2 : E (F * F) = 1) : E (rcEta F) = 1 := by
  rw [rcEta, C_mul_apply, hF.gE_gam2 hE, hF2]; ring

/-- `E[Q_A] = 144 Σ_{a,b} A_{ab} (G²)_{ab}` for `Q_A = Σ_{a,b} A_{ab} (∂ₐη)(∂_bη)`. -/
lemma Chaos3.gE_quad_pderiv_rcEta (A : ι → ι → ℝ) :
    E (∑ a, ∑ b, C (A a b) * (pderiv a (rcEta F) * pderiv b (rcEta F)))
      = 144 * ∑ a, ∑ b, A a b * (∑ l, kerG (cubicKernel F) a l * kerG (cubicKernel F) b l) := by
  have h := gE_ouL hE (∑ a, ∑ b, C (A a b) * (pderiv a (rcEta F) * pderiv b (rcEta F)))
  rw [hF.ouL_quad_pderiv_rcEta, map_sub, gE_C hE, ofNat_mul_apply] at h
  linarith

lemma Chaos3.gE_rcWE : E (rcWE F) = 4 * rcM F := by
  have h := gE_ouL hE (rcWE F)
  rw [hF.ouL_rcWE, map_sub, gE_C hE, ofNat_mul_apply] at h
  linarith

lemma Chaos3.gE_rcEta_sub_one_sq (hF2 : E (F * F) = 1) :
    E ((rcEta F - C 1) ^ 2) = 2 * rcM F := by
  have h := gE_ouL hE ((rcEta F - C 1) ^ 2)
  rw [hF.ouL_rcEta_sub_one_sq hE hF2, map_sub, ofNat_mul_apply, ofNat_mul_apply,
    hF.gE_rcWE hE] at h
  linarith

lemma Chaos3.gE_rcTau_rcEta_sub_one (hF2 : E (F * F) = 1) :
    E ((rcTau F - C 1) * (rcEta F - C 1)) = 4 * rcM F := by
  have hcomm := gE_mul_ouL_comm hE (rcTau F - C 1) (rcEta F - C 1)
  have hL1 : ouL (rcTau F - C 1) = 4 * ((rcEta F - C 1) - (rcTau F - C 1)) := by
    rw [map_sub, hF.ouL_rcTau, ouL_C]; ring
  have hL2 : ouL (rcEta F - C 1) = -(2 * (rcEta F - C 1)) := by
    rw [map_sub, hF.ouL_rcEta hE hF2, ouL_C, sub_zero]
  rw [hL2, hL1,
    show (rcTau F - C 1) * -(2 * (rcEta F - C 1))
      = -(2 * ((rcTau F - C 1) * (rcEta F - C 1))) by ring,
    show (rcEta F - C 1) * (4 * ((rcEta F - C 1) - (rcTau F - C 1)))
      = 4 * (rcEta F - C 1) ^ 2 - 4 * ((rcTau F - C 1) * (rcEta F - C 1)) by ring,
    map_neg, map_sub, ofNat_mul_apply, ofNat_mul_apply, ofNat_mul_apply,
    hF.gE_rcEta_sub_one_sq hE hF2] at hcomm
  linarith

lemma Chaos3.gE_rcWTE (hF2 : E (F * F) = 1) : E (rcWTE F) = 8 * rcM F := by
  have h := gE_mul_ouL hE (rcTau F - C 1) (rcEta F - C 1)
  have hL2 : ouL (rcEta F - C 1) = -(2 * (rcEta F - C 1)) := by
    rw [map_sub, hF.ouL_rcEta hE hF2, ouL_C, sub_zero]
  have hg : gam (rcTau F - C 1) (rcEta F - C 1) = rcWTE F := by
    unfold gam rcWTE
    refine Finset.sum_congr rfl fun i _ ↦ ?_
    simp [map_sub]
  rw [hL2, hg,
    show (rcTau F - C 1) * -(2 * (rcEta F - C 1))
      = -(2 * ((rcTau F - C 1) * (rcEta F - C 1))) by ring,
    map_neg, ofNat_mul_apply, hF.gE_rcTau_rcEta_sub_one hE hF2] at h
  linarith

omit [DecidableEq ι] in
lemma Chaos3.gE_sq_mul_rcTau_sub_one (hF2 : E (F * F) = 1) :
    E (F ^ 2 * (rcTau F - C 1)) = rcS E F / 3 := by
  have h := gE_mul_ouL hE (F * F * F) F
  have hgam3 : F * F * gam F F + F * (F * gam F F + F * gam F F) = 9 * (F ^ 2 * rcTau F) := by
    unfold rcTau
    have hc : (9 : MvPolynomial ι ℝ) * C (1 / 3 : ℝ) = 3 := by
      rw [show (9 : MvPolynomial ι ℝ) = C 9 from (map_ofNat C 9).symm,
        show (3 : MvPolynomial ι ℝ) = C 3 from (map_ofNat C 3).symm, ← C_mul]
      norm_num
    linear_combination -(F * F * gam F F) * hc
  rw [hF.eig, gam_mul_left, gam_mul_left,
    show F * F * F * -(3 * F) = -(3 * F ^ 4) by ring, map_neg, ofNat_mul_apply,
    hgam3, ofNat_mul_apply] at h
  have hsq : E (F ^ 2) = 1 := by rw [sq]; exact hF2
  have hexp : E (F ^ 2 * (rcTau F - C 1)) = E (F ^ 2 * rcTau F) - E (F ^ 2) := by
    rw [map_one, mul_sub, mul_one, map_sub]
  unfold rcS
  rw [hexp, hsq]
  linarith

lemma Chaos3.gE_sq_mul_rcEta_sub_one (hF2 : E (F * F) = 1) :
    E (F ^ 2 * (rcEta F - C 1)) = 6 * rcM F := by
  have hcomm := gE_mul_ouL_comm hE (F * F) (rcEta F - C 1)
  have hL2 : ouL (rcEta F - C 1) = -(2 * (rcEta F - C 1)) := by
    rw [map_sub, hF.ouL_rcEta hE hF2, ouL_C, sub_zero]
  have hLsq : ouL (F * F) = 6 * (rcTau F - C 1) - 6 * (F ^ 2 - C 1) := by
    rw [hF.ouL_sq]
    unfold rcTau
    have h6 : (6 : MvPolynomial ι ℝ) * (C (1 / 3 : ℝ) * gam F F) = 2 * gam F F := by
      rw [show (6 : MvPolynomial ι ℝ) = C 6 from (map_ofNat C 6).symm,
        show (2 : MvPolynomial ι ℝ) = C 2 from (map_ofNat C 2).symm, ← mul_assoc, ← C_mul]
      norm_num
    have hsq2 : (6 : MvPolynomial ι ℝ) * (F ^ 2) = 6 * (F * F) := by ring
    linear_combination -h6 + hsq2
  have hm0 : E (rcEta F - C 1) = 0 := by rw [map_sub, hF.gE_rcEta hE hF2, gE_C hE, sub_self]
  rw [hL2, hLsq,
    show F * F * -(2 * (rcEta F - C 1)) = -(2 * (F ^ 2 * (rcEta F - C 1))) by ring,
    show (rcEta F - C 1) * (6 * (rcTau F - C 1) - 6 * (F ^ 2 - C 1))
      = 6 * ((rcTau F - C 1) * (rcEta F - C 1)) - 6 * (F ^ 2 * (rcEta F - C 1))
        + 6 * (C 1 * (rcEta F - C 1)) by ring,
    map_neg, map_add, map_sub, ofNat_mul_apply, ofNat_mul_apply, ofNat_mul_apply, ofNat_mul_apply,
    C_mul_apply, hm0, hF.gE_rcTau_rcEta_sub_one hE hF2] at hcomm
  linarith

lemma Chaos3.gE_rcTau_sub_one_sq (hF2 : E (F * F) = 1) :
    E ((rcTau F - C 1) ^ 2) = 8 * rcM F + 6 * rcU F := by
  have hrem := chaos3_remainder hE hF
  rw [hF2] at hrem
  have hsq : F * F * (F * F) = F ^ 4 := by ring
  have hF2' : E (F ^ 2) = 1 := by rw [sq]; exact hF2
  have hgam : (gam F F - C (3 * (1 : ℝ))) * (gam F F - C (3 * 1))
      = 9 * (rcTau F - C 1) ^ 2 := by
    have hc : gam F F = 3 * rcTau F := by
      unfold rcTau
      rw [show (3 : MvPolynomial ι ℝ) = C 3 from (map_ofNat C 3).symm, ← mul_assoc, ← C_mul]
      norm_num
    have hc3 : (C (3 * (1 : ℝ)) : MvPolynomial ι ℝ) = 3 * C 1 := by
      rw [mul_one, map_ofNat, map_one, mul_one]
    rw [hc, hc3]; ring
  have hJ4 : J4 E F = 3 * (rcTau F - C 1) - 6 * (rcEta F - C 1) := by
    unfold J4 rcTau rcEta
    rw [hF2, mul_one, map_ofNat, map_one]
    have hc1 : (3 : MvPolynomial ι ℝ) * (C (1 / 3 : ℝ) * gam F F) = gam F F := by
      rw [show (3 : MvPolynomial ι ℝ) = C 3 from (map_ofNat C 3).symm, ← mul_assoc, ← C_mul]
      norm_num
    have hc2 : (6 : MvPolynomial ι ℝ) * (C (1 / 6 : ℝ) * gam2 F) = gam2 F := by
      rw [show (6 : MvPolynomial ι ℝ) = C 6 from (map_ofNat C 6).symm, ← mul_assoc, ← C_mul]
      norm_num
    linear_combination -hc1 + hc2
  have hJ4sq : E (J4 E F * J4 E F)
      = 9 * E ((rcTau F - C 1) ^ 2) - 36 * E ((rcTau F - C 1) * (rcEta F - C 1))
        + 36 * E ((rcEta F - C 1) ^ 2) := by
    rw [hJ4, show (3 * (rcTau F - C 1) - 6 * (rcEta F - C 1))
        * (3 * (rcTau F - C 1) - 6 * (rcEta F - C 1))
      = 9 * (rcTau F - C 1) ^ 2 - 36 * ((rcTau F - C 1) * (rcEta F - C 1))
        + 36 * (rcEta F - C 1) ^ 2 by ring,
      map_add, map_sub, ofNat_mul_apply, ofNat_mul_apply, ofNat_mul_apply]
  have hs := hF.rcS_eq hE
  unfold rcS at hs
  rw [hF2'] at hs
  rw [hsq, hgam, ofNat_mul_apply, hJ4sq, hF.gE_rcTau_rcEta_sub_one hE hF2,
    hF.gE_rcEta_sub_one_sq hE hF2] at hrem
  linarith

lemma Chaos3.gE_rcWT (hF2 : E (F * F) = 1) :
    E (rcWT F) = 16 * rcM F + 24 * rcU F := by
  have h := gE_mul_ouL hE (rcTau F - C 1) (rcTau F - C 1)
  have hg : gam (rcTau F - C 1) (rcTau F - C 1) = rcWT F := by
    unfold gam rcWT
    refine Finset.sum_congr rfl fun i _ ↦ ?_
    simp [map_sub]
  have hL1 : ouL (rcTau F - C 1) = 4 * ((rcEta F - C 1) - (rcTau F - C 1)) := by
    rw [map_sub, hF.ouL_rcTau, ouL_C]; ring
  rw [hg, hL1,
    show (rcTau F - C 1) * (4 * ((rcEta F - C 1) - (rcTau F - C 1)))
      = 4 * ((rcTau F - C 1) * (rcEta F - C 1)) - 4 * (rcTau F - C 1) ^ 2 by ring,
    map_sub, ofNat_mul_apply, ofNat_mul_apply, hF.gE_rcTau_rcEta_sub_one hE hF2,
    hF.gE_rcTau_sub_one_sq hE hF2] at h
  linarith

/-- `E[(η - 1)³] = 8 t₃` for `E(F²) = 1`. -/
theorem Chaos3.gE_rcEta_sub_one_cube (hF2 : E (F * F) = 1) :
    E ((rcEta F - C 1) ^ 3) = 8 * rcT3 F := by
  have hL : ouL (rcEta F - C 1) = -(2 * (rcEta F - C 1)) := by
    rw [map_sub, hF.ouL_rcEta hE hF2, ouL_C, sub_zero]
  have hp_we : ∀ c, pderiv c (rcWE F)
      = ∑ a, C (24 * kerG (cubicKernel F) a c) * pderiv a (rcEta F) := fun c ↦ by
    unfold rcWE gam
    rw [map_sum]
    refine Finset.sum_congr rfl fun a _ ↦ ?_
    rw [pderiv_mul]
    have hp : pderiv c (pderiv a (rcEta F)) = C (12 * kerG (cubicKernel F) a c) := by
      rw [hF.pderiv_rcEta, pderiv_linear]
    rw [hp]
    have hc : (2 : MvPolynomial ι ℝ) * C (12 * kerG (cubicKernel F) a c)
        = C (24 * kerG (cubicKernel F) a c) := by
      rw [show (2 : MvPolynomial ι ℝ) = C 2 from (map_ofNat C 2).symm, ← C_mul]; congr 1; ring
    linear_combination pderiv a (rcEta F) * hc
  have hgam_we : gam (rcWE F) (rcEta F - C 1)
      = ∑ a, ∑ c, C (24 * kerG (cubicKernel F) a c)
          * (pderiv a (rcEta F) * pderiv c (rcEta F)) := by
    unfold gam
    simp only [hp_we, map_sub, pderiv_C, sub_zero, Finset.sum_mul]
    rw [Finset.sum_comm]
    exact Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun c _ ↦ by ring
  have hE_gam_we : E (gam (rcWE F) (rcEta F - C 1)) = 16 * rcT3 F := by
    rw [hgam_we, hF.gE_quad_pderiv_rcEta hE]
    unfold rcT3 tenV
    have hsum : (∑ a, ∑ c, 24 * kerG (cubicKernel F) a c
        * ∑ l, kerG (cubicKernel F) a l * kerG (cubicKernel F) c l)
        = 24 * ∑ a, ∑ l, ∑ c, kerG (cubicKernel F) a l * kerG (cubicKernel F) l c
            * kerG (cubicKernel F) c a := by
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun a _ ↦ ?_
      simp only [Finset.mul_sum]
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun l _ ↦ Finset.sum_congr rfl fun c _ ↦ ?_
      rw [kerG_symm (cubicKernel F) c l, kerG_symm (cubicKernel F) c a]
      ring
    rw [hsum]; ring
  have hHW : E (rcWE F * (rcEta F - C 1)) = 8 * rcT3 F := by
    have h1 := gE_mul_ouL hE (rcWE F) (rcEta F - C 1)
    rw [hL, show rcWE F * -(2 * (rcEta F - C 1)) = -(2 * (rcWE F * (rcEta F - C 1))) by ring,
      map_neg, ofNat_mul_apply, hE_gam_we] at h1
    linarith
  have hcube := gE_mul_ouL hE ((rcEta F - C 1) ^ 2) (rcEta F - C 1)
  have hg2 : gam ((rcEta F - C 1) ^ 2) (rcEta F - C 1) = 2 * (rcWE F * (rcEta F - C 1)) := by
    rw [sq, gam_mul_left]
    have hg : gam (rcEta F - C 1) (rcEta F - C 1) = rcWE F := by
      unfold gam rcWE
      refine Finset.sum_congr rfl fun i _ ↦ ?_
      simp [map_sub]
    rw [hg]; ring
  rw [hL, hg2,
    show (rcEta F - C 1) ^ 2 * -(2 * (rcEta F - C 1)) = -(2 * (rcEta F - C 1) ^ 3) by ring,
    map_neg, ofNat_mul_apply, ofNat_mul_apply, hHW] at hcube
  linarith

/-- `E[(η - 1)⁴] ≤ 12 m² + 48 √m t₃` for `E(F²) = 1`. -/
theorem Chaos3.gE_rcEta_sub_one_pow_four_le (hF2 : E (F * F) = 1) :
    E ((rcEta F - C 1) ^ 4) ≤ 12 * rcM F ^ 2 + 48 * √(rcM F) * rcT3 F := by
  have hL : ouL (rcEta F - C 1) = -(2 * (rcEta F - C 1)) := by
    rw [map_sub, hF.ouL_rcEta hE hF2, ouL_C, sub_zero]
  have hp_we : ∀ c, pderiv c (rcWE F)
      = ∑ a, C (24 * kerG (cubicKernel F) a c) * pderiv a (rcEta F) := fun c ↦ by
    unfold rcWE gam
    rw [map_sum]
    refine Finset.sum_congr rfl fun a _ ↦ ?_
    rw [pderiv_mul]
    have hp : pderiv c (pderiv a (rcEta F)) = C (12 * kerG (cubicKernel F) a c) := by
      rw [hF.pderiv_rcEta, pderiv_linear]
    rw [hp]
    have hc : (2 : MvPolynomial ι ℝ) * C (12 * kerG (cubicKernel F) a c)
        = C (24 * kerG (cubicKernel F) a c) := by
      rw [show (2 : MvPolynomial ι ℝ) = C 2 from (map_ofNat C 2).symm, ← C_mul]; congr 1; ring
    linear_combination pderiv a (rcEta F) * hc
  have hgam_we2 : gam (rcWE F) (rcWE F)
      = ∑ a, ∑ b, C (576 * ∑ c, kerG (cubicKernel F) a c * kerG (cubicKernel F) b c)
          * (pderiv a (rcEta F) * pderiv b (rcEta F)) := by
    unfold gam
    simp only [hp_we]
    calc
      (∑ c, (∑ a, C (24 * kerG (cubicKernel F) a c) * pderiv a (rcEta F))
          * (∑ b, C (24 * kerG (cubicKernel F) b c) * pderiv b (rcEta F)))
        = ∑ c, ∑ a, ∑ b, C (576 * (kerG (cubicKernel F) a c * kerG (cubicKernel F) b c))
            * (pderiv a (rcEta F) * pderiv b (rcEta F)) := by
            refine Finset.sum_congr rfl fun c _ ↦ ?_
            rw [Finset.sum_mul_sum]
            refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦ ?_
            have hc : (C (24 * kerG (cubicKernel F) a c) : MvPolynomial ι ℝ)
                * C (24 * kerG (cubicKernel F) b c)
                = C (576 * (kerG (cubicKernel F) a c * kerG (cubicKernel F) b c)) := by
              rw [← C_mul]; congr 1; ring
            linear_combination (pderiv a (rcEta F) * pderiv b (rcEta F)) * hc
      _ = ∑ a, ∑ b, ∑ c, C (576 * (kerG (cubicKernel F) a c * kerG (cubicKernel F) b c))
            * (pderiv a (rcEta F) * pderiv b (rcEta F)) := by
            rw [Finset.sum_comm]
            exact Finset.sum_congr rfl fun a _ ↦ Finset.sum_comm
      _ = _ := by
            refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦ ?_
            simp only [← Finset.sum_mul, ← map_sum, ← Finset.mul_sum]
  have hE_gam_we2 : E (gam (rcWE F) (rcWE F)) ≤ 64 * √(rcM F) * rcT3 F := by
    rw [hgam_we2, hF.gE_quad_pderiv_rcEta hE]
    have heq : 144 * (∑ a, ∑ b, (576 * ∑ c, kerG (cubicKernel F) a c * kerG (cubicKernel F) b c)
        * ∑ l, kerG (cubicKernel F) a l * kerG (cubicKernel F) b l)
        = 82944 * ∑ a, ∑ b, (∑ d, kerG (cubicKernel F) b d * kerG (cubicKernel F) a d) ^ 2 := by
      rw [Finset.mul_sum, Finset.mul_sum]
      refine Finset.sum_congr rfl fun a _ ↦ ?_
      rw [Finset.mul_sum, Finset.mul_sum]
      refine Finset.sum_congr rfl fun b _ ↦ ?_
      have hcomm : (∑ d, kerG (cubicKernel F) b d * kerG (cubicKernel F) a d)
          = ∑ d, kerG (cubicKernel F) a d * kerG (cubicKernel F) b d :=
        Finset.sum_congr rfl fun d _ ↦ mul_comm _ _
      rw [hcomm, sq]; ring
    rw [heq]
    have hg4 := tenG4_le (cubicKernel F)
    have hsm : √(rcM F) = 6 * √(tenS (cubicKernel F)) := by
      unfold rcM
      rw [Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 36),
        show √(36 : ℝ) = 6 by rw [show (36 : ℝ) = 6 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]]
    unfold rcT3
    rw [hsm]; linarith
  have hWE2 : E (rcWE F * rcWE F) ≤ 16 * rcM F ^ 2 + 32 * √(rcM F) * rcT3 F := by
    have h1 := gE_mul_ouL hE (rcWE F) (rcWE F)
    rw [hF.ouL_rcWE, mul_sub, mul_comm (rcWE F) (C _), map_sub, C_mul_apply,
      show rcWE F * (2 * rcWE F) = 2 * (rcWE F * rcWE F) by ring, ofNat_mul_apply,
      hF.gE_rcWE hE] at h1
    linarith
  have hH2W : E ((rcEta F - C 1) ^ 2 * rcWE F) ≤ 8 * rcM F ^ 2 + 32 * √(rcM F) * rcT3 F := by
    have hcomm := gE_mul_ouL_comm hE (rcWE F) ((rcEta F - C 1) ^ 2)
    rw [hF.ouL_rcEta_sub_one_sq hE hF2, hF.ouL_rcWE,
      show rcWE F * (2 * rcWE F - 4 * (rcEta F - C 1) ^ 2)
        = 2 * (rcWE F * rcWE F) - 4 * ((rcEta F - C 1) ^ 2 * rcWE F) by ring,
      show (rcEta F - C 1) ^ 2 * (C (8 * rcM F) - 2 * rcWE F)
        = C (8 * rcM F) * (rcEta F - C 1) ^ 2 - 2 * ((rcEta F - C 1) ^ 2 * rcWE F) by ring,
      map_sub, map_sub, C_mul_apply, ofNat_mul_apply, ofNat_mul_apply, ofNat_mul_apply,
      hF.gE_rcEta_sub_one_sq hE hF2] at hcomm
    linarith
  have hpow4 := gE_mul_ouL hE ((rcEta F - C 1) ^ 3) (rcEta F - C 1)
  have hg3 : gam ((rcEta F - C 1) ^ 3) (rcEta F - C 1)
      = 3 * ((rcEta F - C 1) ^ 2 * rcWE F) := by
    have h3 : (rcEta F - C 1) ^ 3 = (rcEta F - C 1) * ((rcEta F - C 1) * (rcEta F - C 1)) := by ring
    rw [h3, gam_mul_left, gam_mul_left]
    have hg : gam (rcEta F - C 1) (rcEta F - C 1) = rcWE F := by
      unfold gam rcWE
      refine Finset.sum_congr rfl fun i _ ↦ ?_
      simp [map_sub]
    rw [hg]; ring
  rw [hL, hg3,
    show (rcEta F - C 1) ^ 3 * -(2 * (rcEta F - C 1)) = -(2 * (rcEta F - C 1) ^ 4) by ring,
    map_neg, ofNat_mul_apply, ofNat_mul_apply] at hpow4
  linarith

/-- **Radial Hessian second-moment bound**: `E[rcNuPoly²] ≤ 9 t₃ + 6 m √m`. -/
theorem Chaos3.gE_rcNuPoly_sq_le :
    E (rcNuPoly F ^ 2) ≤ 9 * rcT3 F + 6 * rcM F * √(rcM F) := by
  obtain ⟨R, hR_def⟩ : ∃ R : ι → MvPolynomial ι ℝ, R = fun i ↦ C (1 / 2 : ℝ) * pderiv i (rcEta F) :=
    ⟨_, rfl⟩
  have hR_eig : ∀ i, ouL (R i) = -R i := fun i ↦ by
    rw [hR_def]; dsimp only; rw [ouL_C_mul, hF.ouL_pderiv_rcEta]; ring
  have hR_p : ∀ i k, pderiv k (R i) = C (6 * kerG (cubicKernel F) i k) := fun i k ↦ by
    rw [hR_def]; dsimp only
    rw [pderiv_C_mul, hF.pderiv_rcEta, pderiv_linear, ← C_mul]
    congr 1; ring
  have hnu_eq : rcNuPoly F = ∑ i, pderiv i F * R i := by
    unfold rcNuPoly gam
    rw [hR_def, Finset.mul_sum]
    exact Finset.sum_congr rfl fun i _ ↦ by ring
  have hF1_mean : ∀ j, E (pderiv j F) = 0 := fun j ↦
    gE_eigen_mean hE 2 (by norm_num) (hF.ouL_pderiv j)
  have hF2_pair : ∀ k i l j,
      E (pderiv k (pderiv i F) * pderiv l (pderiv j F))
        = 36 * kerC (cubicKernel F) k i l j := fun k i l j ↦ by
    have hu : ∀ p q m, pderiv m (pderiv p (pderiv q F)) = C (6 * cubicKernel F m p q) :=
      fun p q m ↦ by rw [hF.pderiv3_eq, cubicKernel]; congr 1; ring
    rw [gE_pair_chaos1 hE (hF.ouL_pderiv2 l j) (hu k i) (hu l j)]
    unfold kerC
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun m _ ↦ ?_
    rw [cubicKernel_cyc F k i m, cubicKernel_cyc F l j m]; ring
  have hF1_pair : ∀ i j, E (pderiv i F * pderiv j F) = 18 * kerG (cubicKernel F) i j := fun i j ↦ by
    rw [(hF.quad j).gE_mul hE]
    have hsum : E (gam (pderiv i F) (pderiv j F)) = 36 * kerG (cubicKernel F) i j := by
      unfold gam kerG
      rw [map_sum, Finset.mul_sum]
      refine Finset.sum_congr rfl fun k _ ↦ ?_
      rw [hF2_pair]
      unfold kerC
      rw [Finset.mul_sum, Finset.mul_sum]
      refine Finset.sum_congr rfl fun e _ ↦ ?_
      rw [cubicKernel_symm12 F k i e, cubicKernel_symm12 F k j e,
        cubicKernel_cyc F k e i, cubicKernel_cyc F k e j]
    rw [hsum]; ring
  have hcross_gen : ∀ k q p r,
      E (pderiv k (pderiv q F) * pderiv p F * R r)
        = 216 * ∑ l, kerG (cubicKernel F) r l * kerC (cubicKernel F) k q l p := fun k q p r ↦ by
    rw [gE_mul_chaos1 hE (hR_eig r), gam_mul_left]
    have hg1 : gam (pderiv p F) (R r)
        = ∑ l, C (6 * kerG (cubicKernel F) r l) * pderiv l (pderiv p F) := by
      unfold gam; simp only [hR_p]; exact Finset.sum_congr rfl fun l _ ↦ mul_comm _ _
    have hg2 : gam (pderiv k (pderiv q F)) (R r)
        = C (∑ l, 36 * cubicKernel F l k q * kerG (cubicKernel F) r l) := by
      unfold gam
      have hu : ∀ l, pderiv l (pderiv k (pderiv q F)) = C (6 * cubicKernel F l k q) :=
        fun l ↦ by rw [hF.pderiv3_eq, cubicKernel]; congr 1; ring
      simp only [hu, hR_p, ← map_mul, ← map_sum]
      congr 1; exact Finset.sum_congr rfl fun l _ ↦ by ring
    rw [hg1, hg2, Finset.mul_sum, map_add, map_sum, mul_comm (pderiv p F) (C _), C_mul_apply,
      hF1_mean p, mul_zero, add_zero, Finset.mul_sum]
    refine Finset.sum_congr rfl fun l _ ↦ ?_
    rw [show pderiv k (pderiv q F) * (C (6 * kerG (cubicKernel F) r l) * pderiv l (pderiv p F))
      = C (6 * kerG (cubicKernel F) r l) * (pderiv k (pderiv q F) * pderiv l (pderiv p F)) by ring,
      C_mul_apply, hF2_pair]; ring
  have hterm : ∀ i j,
      E ((pderiv i F * R i) * (pderiv j F * R j))
        = 648 * ∑ k, kerG (cubicKernel F) j k * kerG (cubicKernel F) i k * kerG (cubicKernel F) i j
          + 1296 * ∑ k, ∑ l, kerG (cubicKernel F) j k * kerG (cubicKernel F) i l
              * kerC (cubicKernel F) k i l j
          + 1296 * ∑ k, ∑ l, kerG (cubicKernel F) j k * kerG (cubicKernel F) i l
              * kerC (cubicKernel F) k j l i := fun i j ↦ by
    rw [show (pderiv i F * R i) * (pderiv j F * R j)
      = (pderiv i F * R i * pderiv j F) * R j by ring,
      gE_mul_chaos1 hE (hR_eig j), gam_mul_left, gam_mul_left, mul_add, map_add, map_add]
    have hg_j : gam (pderiv j F) (R j)
        = ∑ k, C (6 * kerG (cubicKernel F) j k) * pderiv k (pderiv j F) := by
      unfold gam; simp only [hR_p]; exact Finset.sum_congr rfl fun k _ ↦ mul_comm _ _
    have hg_i : gam (pderiv i F) (R j)
        = ∑ k, C (6 * kerG (cubicKernel F) j k) * pderiv k (pderiv i F) := by
      unfold gam; simp only [hR_p]; exact Finset.sum_congr rfl fun k _ ↦ mul_comm _ _
    have hg_R : gam (R i) (R j)
        = C (36 * ∑ k, kerG (cubicKernel F) i k * kerG (cubicKernel F) j k) := by
      unfold gam; simp only [hR_p, ← map_mul, ← map_sum]
      congr 1; rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun k _ ↦ by ring
    have ha : E (pderiv i F * R i * gam (pderiv j F) (R j))
        = 1296 * ∑ k, ∑ l, kerG (cubicKernel F) j k * kerG (cubicKernel F) i l
            * kerC (cubicKernel F) k j l i := by
      rw [hg_j, Finset.mul_sum, map_sum, Finset.mul_sum]
      refine Finset.sum_congr rfl fun k _ ↦ ?_
      rw [show pderiv i F * R i * (C (6 * kerG (cubicKernel F) j k) * pderiv k (pderiv j F))
        = C (6 * kerG (cubicKernel F) j k) * (pderiv k (pderiv j F) * pderiv i F * R i) by ring,
        C_mul_apply, hcross_gen k j i i]
      simp only [Finset.mul_sum, mul_assoc, mul_left_comm]
      exact Finset.sum_congr rfl fun l _ ↦ by ring
    have hm : E (pderiv j F * (pderiv i F * gam (R i) (R j)))
        = 648 * ∑ k, kerG (cubicKernel F) j k * kerG (cubicKernel F) i k
            * kerG (cubicKernel F) i j := by
      rw [hg_R, show pderiv j F * (pderiv i F * C (36 * ∑ k,
          kerG (cubicKernel F) i k * kerG (cubicKernel F) j k))
        = C (36 * ∑ k, kerG (cubicKernel F) i k * kerG (cubicKernel F) j k)
          * (pderiv i F * pderiv j F) by ring, C_mul_apply, hF1_pair]
      simp only [Finset.mul_sum, Finset.sum_mul]
      exact Finset.sum_congr rfl fun k _ ↦ by ring
    have hb : E (pderiv j F * (R i * gam (pderiv i F) (R j)))
        = 1296 * ∑ k, ∑ l, kerG (cubicKernel F) j k * kerG (cubicKernel F) i l
            * kerC (cubicKernel F) k i l j := by
      rw [hg_i, Finset.mul_sum, Finset.mul_sum, map_sum, Finset.mul_sum]
      refine Finset.sum_congr rfl fun k _ ↦ ?_
      rw [show pderiv j F * (R i * (C (6 * kerG (cubicKernel F) j k) * pderiv k (pderiv i F)))
        = C (6 * kerG (cubicKernel F) j k) * (pderiv k (pderiv i F) * pderiv j F * R i) by ring,
        C_mul_apply, hcross_gen k i j i]
      simp only [Finset.mul_sum]
      exact Finset.sum_congr rfl fun l _ ↦ by ring
    rw [ha, hm, hb]; ring
  have hexp : E (rcNuPoly F ^ 2)
      = 648 * (∑ i, ∑ j, ∑ k, kerG (cubicKernel F) j k * kerG (cubicKernel F) i k
          * kerG (cubicKernel F) i j)
        + 1296 * (∑ i, ∑ j, ∑ k, ∑ l, kerG (cubicKernel F) j k * kerG (cubicKernel F) i l
          * kerC (cubicKernel F) k i l j)
        + 1296 * (∑ i, ∑ j, ∑ k, ∑ l, kerG (cubicKernel F) j k * kerG (cubicKernel F) i l
          * kerC (cubicKernel F) k j l i) := by
    rw [sq, hnu_eq, Finset.sum_mul_sum, map_sum]
    have h1 : (∑ i, E (∑ j, pderiv i F * R i * (pderiv j F * R j)))
        = ∑ i, ∑ j, E ((pderiv i F * R i) * (pderiv j F * R j)) :=
      Finset.sum_congr rfl fun i _ ↦ map_sum E _ _
    rw [h1]
    simp only [hterm, Finset.sum_add_distrib, ← Finset.mul_sum]
  have hB1 : 648 * (∑ i, ∑ j, ∑ k, kerG (cubicKernel F) j k * kerG (cubicKernel F) i k
      * kerG (cubicKernel F) i j) = 3 * rcT3 F := by
    unfold rcT3 tenV
    have hrot : (∑ i, ∑ j, ∑ k, kerG (cubicKernel F) j k * kerG (cubicKernel F) i k
        * kerG (cubicKernel F) i j)
        = ∑ i, ∑ j, ∑ k, kerG (cubicKernel F) i j * kerG (cubicKernel F) j k
            * kerG (cubicKernel F) k i := by
      refine Finset.sum_congr rfl fun i _ ↦ Finset.sum_congr rfl fun j _ ↦
        Finset.sum_congr rfl fun k _ ↦ ?_
      rw [kerG_symm (cubicKernel F) i k]; ring
    rw [hrot]; ring
  have hB2 : 1296 * (∑ i, ∑ j, ∑ k, ∑ l, kerG (cubicKernel F) j k * kerG (cubicKernel F) i l
      * kerC (cubicKernel F) k i l j) ≤ 6 * rcT3 F := by
    have hid : (∑ i, ∑ j, ∑ k, ∑ l, kerG (cubicKernel F) j k * kerG (cubicKernel F) i l
        * kerC (cubicKernel F) k i l j)
        = ∑ e, ∑ k, ∑ l, kerD (cubicKernel F) e k l * kerD (cubicKernel F) e l k := by
      calc
        (∑ i, ∑ j, ∑ k, ∑ l, kerG (cubicKernel F) j k * kerG (cubicKernel F) i l
            * kerC (cubicKernel F) k i l j)
          = ∑ k, ∑ l, ∑ i, ∑ j, ∑ e,
              (cubicKernel F e k i * kerG (cubicKernel F) i l)
                * (cubicKernel F e l j * kerG (cubicKernel F) j k) := by
              rw [swap4 (fun i j k l ↦ kerG (cubicKernel F) j k * kerG (cubicKernel F) i l
                * kerC (cubicKernel F) k i l j)]
              refine Finset.sum_congr rfl fun k _ ↦ Finset.sum_congr rfl fun l _ ↦
                Finset.sum_congr rfl fun i _ ↦ Finset.sum_congr rfl fun j _ ↦ ?_
              unfold kerC
              rw [Finset.mul_sum]
              refine Finset.sum_congr rfl fun e _ ↦ ?_
              rw [← cubicKernel_cyc F k i e, ← cubicKernel_cyc F l j e]; ring
        _ = ∑ k, ∑ l, ∑ e, ∑ i, ∑ j,
              (cubicKernel F e k i * kerG (cubicKernel F) i l)
                * (cubicKernel F e l j * kerG (cubicKernel F) j k) :=
              Finset.sum_congr rfl fun k _ ↦ Finset.sum_congr rfl fun l _ ↦
                sum3_rot (fun i j e ↦ (cubicKernel F e k i * kerG (cubicKernel F) i l)
                  * (cubicKernel F e l j * kerG (cubicKernel F) j k))
        _ = ∑ e, ∑ k, ∑ l, ∑ i, ∑ j,
              (cubicKernel F e k i * kerG (cubicKernel F) i l)
                * (cubicKernel F e l j * kerG (cubicKernel F) j k) :=
              sum3_rot (fun k l e ↦ ∑ i, ∑ j,
                (cubicKernel F e k i * kerG (cubicKernel F) i l)
                  * (cubicKernel F e l j * kerG (cubicKernel F) j k))
        _ = ∑ e, ∑ k, ∑ l, kerD (cubicKernel F) e k l * kerD (cubicKernel F) e l k := by
              refine Finset.sum_congr rfl fun e _ ↦ Finset.sum_congr rfl fun k _ ↦
                Finset.sum_congr rfl fun l _ ↦ ?_
              rw [← Finset.sum_mul_sum]; rfl
    have hcs : (∑ e, ∑ k, ∑ l, kerD (cubicKernel F) e k l * kerD (cubicKernel F) e l k)
        ≤ tenV (cubicKernel F) := by
      have hsq_le : 2 * (∑ e, ∑ k, ∑ l, kerD (cubicKernel F) e k l * kerD (cubicKernel F) e l k)
          ≤ (∑ e, ∑ k, ∑ l, kerD (cubicKernel F) e k l ^ 2)
            + (∑ e, ∑ k, ∑ l, kerD (cubicKernel F) e l k ^ 2) := by
        rw [Finset.mul_sum, ← Finset.sum_add_distrib]
        refine Finset.sum_le_sum fun e _ ↦ ?_
        rw [Finset.mul_sum, ← Finset.sum_add_distrib]
        refine Finset.sum_le_sum fun k _ ↦ ?_
        rw [Finset.mul_sum, ← Finset.sum_add_distrib]
        refine Finset.sum_le_sum fun l _ ↦ ?_
        nlinarith [sq_nonneg (kerD (cubicKernel F) e k l - kerD (cubicKernel F) e l k)]
      have hswap : (∑ e, ∑ k, ∑ l, kerD (cubicKernel F) e l k ^ 2)
          = ∑ e, ∑ k, ∑ l, kerD (cubicKernel F) e k l ^ 2 :=
        Finset.sum_congr rfl fun e _ ↦ Finset.sum_comm
      rw [hswap, ← tenV_eq_sum_sq] at hsq_le
      linarith
    rw [hid]; unfold rcT3; linarith
  have hB3 : 1296 * (∑ i, ∑ j, ∑ k, ∑ l, kerG (cubicKernel F) j k * kerG (cubicKernel F) i l
      * kerC (cubicKernel F) k j l i) ≤ 6 * rcM F * √(rcM F) := by
    have hid : (∑ i, ∑ j, ∑ k, ∑ l, kerG (cubicKernel F) j k * kerG (cubicKernel F) i l
        * kerC (cubicKernel F) k j l i)
        = ip2 (kerG (cubicKernel F)) (ap4 (kerC (cubicKernel F)) (kerG (cubicKernel F))) := by
      unfold ip2 ap4
      calc
        (∑ i, ∑ j, ∑ k, ∑ l, kerG (cubicKernel F) j k * kerG (cubicKernel F) i l
            * kerC (cubicKernel F) k j l i)
          = ∑ k, ∑ j, ∑ l, ∑ i, kerG (cubicKernel F) k j * kerC (cubicKernel F) k j l i
              * kerG (cubicKernel F) l i := by
              calc
                _ = ∑ k, ∑ l, ∑ i, ∑ j, kerG (cubicKernel F) j k * kerG (cubicKernel F) i l
                      * kerC (cubicKernel F) k j l i :=
                    swap4 (fun i j k l ↦ kerG (cubicKernel F) j k * kerG (cubicKernel F) i l
                      * kerC (cubicKernel F) k j l i)
                _ = ∑ k, ∑ l, ∑ j, ∑ i, kerG (cubicKernel F) j k * kerG (cubicKernel F) i l
                      * kerC (cubicKernel F) k j l i :=
                    Finset.sum_congr rfl fun k _ ↦ Finset.sum_congr rfl fun l _ ↦ Finset.sum_comm
                _ = ∑ k, ∑ j, ∑ l, ∑ i, kerG (cubicKernel F) j k * kerG (cubicKernel F) i l
                      * kerC (cubicKernel F) k j l i :=
                    Finset.sum_congr rfl fun k _ ↦ Finset.sum_comm
                _ = _ := Finset.sum_congr rfl fun k _ ↦ Finset.sum_congr rfl fun j _ ↦
                    Finset.sum_congr rfl fun l _ ↦ Finset.sum_congr rfl fun i _ ↦ by
                      rw [kerG_symm (cubicKernel F) j k, kerG_symm (cubicKernel F) i l]; ring
        _ = _ := by
              refine Finset.sum_congr rfl fun k _ ↦ Finset.sum_congr rfl fun j _ ↦ ?_
              simp only [Finset.mul_sum, mul_assoc]
    have hcs := ip2_ap4_self_sq_le (kerC (cubicKernel F)) (kerG (cubicKernel F))
    have hCnorm : ip4 (kerC (cubicKernel F)) (kerC (cubicKernel F)) = tenS (cubicKernel F) := by
      rw [tenS_eq_sum_kerC_sq]; simp only [ip4, sq]
    rw [← tenS_eq_ip2, hCnorm] at hcs
    have h3 : ip2 (kerG (cubicKernel F)) (ap4 (kerC (cubicKernel F)) (kerG (cubicKernel F))) ^ 2
        ≤ tenS (cubicKernel F) ^ 2 * tenS (cubicKernel F) := by nlinarith
    have hs := le_sqrt_mul_sqrt_of_sq_le (sq_nonneg (tenS (cubicKernel F))) h3
    rw [Real.sqrt_sq (tenS_nonneg _), ← hid] at hs
    have hsm : √(rcM F) = 6 * √(tenS (cubicKernel F)) := by
      unfold rcM
      rw [Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 36),
        show √(36 : ℝ) = 6 by rw [show (36 : ℝ) = 6 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]]
    rw [hsm]; unfold rcM; linarith
  rw [hexp]; linarith

end moments

end

end Grothe.LowerAnalytic
