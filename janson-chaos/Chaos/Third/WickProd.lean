import Chaos.Core.WickProd
import Chaos.Third.Moments
import Chaos.Third.NearGaussCheck

/-!
# Hermite raising operators and Wiener–Itô product contractions on `V₂ ⊕ V₄`

For unit-variance `Chaos3 F`, set `u2P F = 6 (η_F - 1)` and `u4P F = 3 τ_F - 6 η_F + 3`.
The isometry and product formula in `Chaos.Core.WickProd` give exact norm identities and
the expansion `u_j * u_k = ∑_{ℓ ∈ {0,2,4,6,8}} prodProj F j k ℓ`.

The resulting `L²` contraction bounds match `nearGaussContrSqExact`. They also give
the fourth-moment estimates `E[U₂⁴] ≤ 15 E[U₂²]²` and `E[U₄⁴] ≤ 639 E[U₄²]²`.

-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open Finset MeasureTheory MvPolynomial

namespace Chaos.Third

export Chaos.Core (
  raise raise_zero raise_add raise_C_mul raise_sum raise_comm raise_mul_eq pderiv_raise ouL_raise
  wick wick_perm wickSum sumWords normSqSum normSqSum_eq_sumWords sumWords_mono sumWords_mul_split
  sumWords_append wickSum_congr wickSum_eq_of_eq normSqSum_nonneg wickSum_zero wickSum_add
  wickSum_finset_sum wickSum_smul wickSum_eq_sum_ofFn ouL_wickSum ouL_eigen_orthog insertAt
  pderiv_wickSum sum_normSqSum_insertAt IsPermInv IsPermInv.cons insertAt_eq_of_permInv
  pderiv_wickSum_permInv gE_wickSum_sq_le gE_wickSum_symm_sq innerR innerR_congr innerR_sq_le
  conPQ normSqSum_conPQ_le prodCoeff wickProdTerm wickSum_mul_symm
)

noncomputable section

/-! ### Multiset symmetrization and `U₂`, `U₄` decomposition for `Chaos3` -/

section chaos3_u

variable {d : ℕ}

/-- Fiber-average symmetrization of `T : List (Fin d) → ℝ` on words of length `k`. -/
def symmMultiset (k : ℕ) (T : List (Fin d) → ℝ) (m : Multiset (Fin d)) : ℝ :=
  let fib := Finset.univ.filter fun f : Fin k → Fin d ↦ Multiset.ofList (List.ofFn f) = m
  if fib.card = 0 then 0 else (∑ f ∈ fib, T (List.ofFn f)) / (fib.card : ℝ)

lemma isPermInv_symmMultiset (k : ℕ) (T : List (Fin d) → ℝ) :
    IsPermInv (fun l ↦ symmMultiset k T (Multiset.ofList l)) :=
  fun h ↦ congrArg (symmMultiset k T) (Multiset.coe_eq_coe.2 h)

lemma wickSum_symmMultiset (k : ℕ) (T : List (Fin d) → ℝ) :
    wickSum k (fun l ↦ symmMultiset k T (Multiset.ofList l)) = wickSum k T := by
  rw [wickSum_eq_sum_ofFn, wickSum_eq_sum_ofFn]
  let φ : (Fin k → Fin d) → Multiset (Fin d) := fun f ↦ Multiset.ofList (List.ofFn f)
  rw [← Finset.sum_fiberwise_of_maps_to (g := φ) (t := Finset.univ.image φ)
    (fun x _ ↦ Finset.mem_image_of_mem φ (Finset.mem_univ x))]
  rw [← Finset.sum_fiberwise_of_maps_to (g := φ) (t := Finset.univ.image φ)
    (fun x _ ↦ Finset.mem_image_of_mem φ (Finset.mem_univ x))]
  refine Finset.sum_congr rfl fun m _ ↦ ?_
  set fib := Finset.univ.filter fun f : Fin k → Fin d ↦ φ f = m
  rcases Finset.eq_empty_or_nonempty fib with hemp | ⟨f0, hf0⟩
  · simp [hemp]
  · have hcard0 : fib.card ≠ 0 := Finset.card_ne_zero.2 ⟨f0, hf0⟩
    have hf0_m : φ f0 = m := (Finset.mem_filter.1 hf0).2
    have hwick_eq : ∀ f ∈ fib, wick (List.ofFn f) = wick (List.ofFn f0) := fun f hf ↦ by
      have hfm : φ f = m := (Finset.mem_filter.1 hf).2
      exact wick_perm (Multiset.coe_eq_coe.1 (hfm.trans hf0_m.symm))
    have hlhs : ∑ f ∈ fib, C (symmMultiset k T (φ f)) * wick (List.ofFn f)
        = ∑ _f ∈ fib, C (((∑ g ∈ fib, T (List.ofFn g)) / (fib.card : ℝ)))
            * wick (List.ofFn f0) := by
      refine Finset.sum_congr rfl fun f hf ↦ ?_
      have hfm : φ f = m := (Finset.mem_filter.1 hf).2
      rw [hfm, hwick_eq f hf]
      simp [symmMultiset, φ, fib, hcard0]
    have hrhs : ∑ f ∈ fib, C (T (List.ofFn f)) * wick (List.ofFn f)
        = (∑ g ∈ fib, C (T (List.ofFn g))) * wick (List.ofFn f0) := by
      rw [Finset.sum_mul]
      exact Finset.sum_congr rfl fun f hf ↦ by rw [hwick_eq f hf]
    rw [hlhs, hrhs, Finset.sum_const, ← map_sum]
    have hc : (fib.card : ℕ) • (C ((∑ g ∈ fib, T (List.ofFn g)) / (fib.card : ℝ))
          * wick (List.ofFn f0))
        = C (∑ g ∈ fib, T (List.ofFn g)) * wick (List.ofFn f0) := by
      rw [nsmul_eq_mul, ← mul_assoc, ← C_eq_natCast, ← C_mul,
        mul_div_cancel₀ _ (Nat.cast_ne_zero.2 hcard0)]
    exact hc

/-- Second-chaos component `U₂(F) = 6 (η_F - E[F²])` of `‖DF‖² - 3 E[F²]`. -/
def u2P (F : MvPolynomial (Fin d) ℝ) : MvPolynomial (Fin d) ℝ :=
  6 * (etaP F - C (gaussE d (F * F)))

/-- Fourth-chaos component `U₄(F) = 3 τ_F - 6 η_F + 3 E[F²]` (`= J₄(F)`). -/
def u4P (F : MvPolynomial (Fin d) ℝ) : MvPolynomial (Fin d) ℝ :=
  3 * tauP F - 6 * etaP F + 3 * C (gaussE d (F * F))

/-- Total centered carré du champ `U(F) = 3 (τ_F - E[F²]) = U₂(F) + U₄(F)`. -/
def uTotP (F : MvPolynomial (Fin d) ℝ) : MvPolynomial (Fin d) ℝ :=
  3 * (tauP F - C (gaussE d (F * F)))

lemma uTotP_eq_add (F : MvPolynomial (Fin d) ℝ) : uTotP F = u2P F + u4P F := by
  unfold uTotP u2P u4P; ring

lemma Chaos3.ouL_u2P {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) :
    ouL (u2P F) = -(C 2 * u2P F) := by
  have hE := gaussE_isGaussianExpectation d
  unfold u2P
  rw [ofNat_mul_apply, map_sub, hF.ouL_etaP hE, ouL_C, sub_zero, map_ofNat]
  ring

lemma Chaos3.ouL_u4P {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) :
    ouL (u4P F) = -(C 4 * u4P F) := by
  have hE := gaussE_isGaussianExpectation d
  unfold u4P
  rw [map_add, map_sub, ofNat_mul_apply, ofNat_mul_apply, ofNat_mul_apply,
    hF.ouL_tauP, hF.ouL_etaP hE, ouL_C, map_ofNat]
  ring

/-- Symmetric length-2 kernel `kerU2 F` representing `u2P F = wickSum 2 (kerU2 F)`. -/
def rawKerU2 (F : MvPolynomial (Fin d) ℝ) : List (Fin d) → ℝ
  | [i, j] => 6 * gramM F i j
  | _ => 0

def kerU2 (F : MvPolynomial (Fin d) ℝ) (l : List (Fin d)) : ℝ :=
  symmMultiset 2 (rawKerU2 F) (Multiset.ofList l)

lemma isPermInv_kerU2 (F : MvPolynomial (Fin d) ℝ) : IsPermInv (kerU2 F) :=
  isPermInv_symmMultiset 2 (rawKerU2 F)

lemma Chaos3.u2P_eq_wickSum
    {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) :
    u2P F = wickSum 2 (kerU2 F) := by
  have hE := gaussE_isGaussianExpectation d
  change u2P F = wickSum 2 (fun l ↦ symmMultiset 2 (rawKerU2 F) (Multiset.ofList l))
  rw [wickSum_symmMultiset]
  simp only [wickSum, rawKerU2, raise, pderiv_C, sub_zero]
  simp only [Finset.mul_sum, map_sum, pderiv_mul, pderiv_C, Chaos.Core.pderiv_X_ite,
    mul_zero, add_zero]
  rw [u2P, hF.etaP_eq_quad, ← hF.trace_gramM hE]
  have hdiag : ∀ i : Fin d, (∑ j : Fin d,
      (C (if j = i then (1 : ℝ) else 0) : MvPolynomial (Fin d) ℝ) * C (6 * gramM F i j))
      = C (6 * gramM F i i) := fun i ↦ by
    rw [Finset.sum_eq_single i]
    · simp
    · intro j _ hji; simp [hji]
    · simp
  have hexp : ∑ a : Fin d, (∑ b : Fin d, X a * (X b * C (6 * gramM F a b))
        - ∑ b : Fin d, C (if b = a then (1 : ℝ) else 0) * C (6 * gramM F a b))
      = (∑ a : Fin d, ∑ b : Fin d, C (6 * gramM F a b) * (X a * X b))
        - ∑ a : Fin d, C (6 * gramM F a a) := by
    rw [← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun a _ ↦ ?_
    congr 1
    · exact Finset.sum_congr rfl fun b _ ↦ by ring
    · exact hdiag a
  rw [hexp, map_sum]
  simp only [← map_ofNat C 6, mul_sub, Finset.mul_sum, ← mul_assoc, ← C_mul]

/-- Symmetric length-2 kernel `kerDF F i` representing `pderiv i F = wickSum 2 (kerDF F i)`. -/
def rawKerDF (F : MvPolynomial (Fin d) ℝ) (i : Fin d) : List (Fin d) → ℝ
  | [a, b] => 3 * cubicKernel F b a i
  | _ => 0

def kerDF (F : MvPolynomial (Fin d) ℝ) (i : Fin d) (l : List (Fin d)) : ℝ :=
  symmMultiset 2 (rawKerDF F i) (Multiset.ofList l)

lemma isPermInv_kerDF (F : MvPolynomial (Fin d) ℝ) (i : Fin d) : IsPermInv (kerDF F i) :=
  isPermInv_symmMultiset 2 (rawKerDF F i)

lemma kerDF_pair (F : MvPolynomial (Fin d) ℝ) (i c b : Fin d) :
    kerDF F i [c, b] = 3 * cubicKernel F b c i := by
  obtain ⟨h12, _, _⟩ := cubicKernel_symm_all F
  unfold kerDF symmMultiset
  set fib := Finset.univ.filter fun f : Fin 2 → Fin d ↦
    Multiset.ofList (List.ofFn f) = Multiset.ofList [c, b]
  have hf0_mem : (![c, b] : Fin 2 → Fin d) ∈ fib := by
    simp [fib, List.ofFn_succ]
  have hcard0 : fib.card ≠ 0 := Finset.card_ne_zero.2 ⟨![c, b], hf0_mem⟩
  have hval : ∀ f ∈ fib, rawKerDF F i (List.ofFn f) = 3 * cubicKernel F b c i := fun f hf ↦ by
    have hperm : (List.ofFn f).Perm [c, b] := Multiset.coe_eq_coe.1 (Finset.mem_filter.1 hf).2
    have hlen : List.ofFn f = [f 0, f 1] := by simp [List.ofFn_succ]
    rw [hlen] at hperm ⊢
    have hmem0 : f 0 = c ∨ f 0 = b := by
      simpa using (hperm.mem_iff (a := f 0)).1 (by simp)
    rcases hmem0 with h0 | h0
    · rw [h0] at hperm ⊢
      have h1_perm : [f 1].Perm [b] := hperm.cons_inv
      have h1 : f 1 = b := by simpa using (h1_perm.mem_iff (a := f 1)).1 (by simp)
      rw [h1]; rfl
    · rw [h0] at hperm ⊢
      have hperm' : [b, f 1].Perm [b, c] := hperm.trans (List.Perm.swap b c [])
      have h1_perm : [f 1].Perm [c] := hperm'.cons_inv
      have h1 : f 1 = c := by simpa using (h1_perm.mem_iff (a := f 1)).1 (by simp)
      rw [h1, rawKerDF, h12 c b i]
  simp only [hcard0, ↓reduceIte]
  rw [Finset.sum_congr rfl hval, Finset.sum_const, nsmul_eq_mul,
    mul_div_cancel_left₀ _ (Nat.cast_ne_zero.2 hcard0)]

lemma Chaos3.pderiv_eq_wickSum2
    {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) (i : Fin d) :
    pderiv i F = wickSum 2 (kerDF F i) := by
  set D := pderiv i F - wickSum 2 (kerDF F i)
  have hou : ouL D = -(2 * D) := by
    dsimp only [D]
    have h2 : C ((2 : ℕ) : ℝ) = (2 : MvPolynomial (Fin d) ℝ) := by
      rw [Nat.cast_ofNat, map_ofNat]
    rw [map_sub, hF.ouL_pderiv i, ouL_wickSum 2, h2]
    ring
  have hpd0 : ∀ c : Fin d, pderiv c D = 0 := fun c ↦ by
    dsimp only [D]
    rw [map_sub, hF.pderiv2_eq_sum c i, pderiv_wickSum_permInv (isPermInv_kerDF F i) c]
    simp only [wickSum, raise, pderiv_C, sub_zero, Finset.mul_sum]
    rw [sub_eq_zero]
    refine Finset.sum_congr rfl fun b _ ↦ ?_
    have h2 : (C ((1 + 1 : ℕ) : ℝ) : MvPolynomial (Fin d) ℝ) = C 2 := by norm_num
    rw [kerDF_pair F i c b, h2]
    calc C (6 * cubicKernel F b c i) * X b
        = (C 2 * C (3 * cubicKernel F b c i)) * X b := by rw [← C_mul]; congr 2; ring
      _ = C 2 * (X b * C (3 * cubicKernel F b c i)) := by ring
  have hou0 : ouL D = 0 := by simp [ouL_apply, hpd0]
  rw [hou0] at hou
  have hzero : D = 0 := by
    have h2 : (2 : MvPolynomial (Fin d) ℝ) * D = 0 := neg_eq_zero.1 hou.symm
    have hhalf : C (1 / 2 : ℝ) * ((2 : MvPolynomial (Fin d) ℝ) * D) = D := by
      rw [← map_ofNat C 2, ← mul_assoc, ← C_mul]; norm_num
    rw [← hhalf, h2, mul_zero]
  exact sub_eq_zero.1 hzero

def rawKerU4 (F : MvPolynomial (Fin d) ℝ) (l : List (Fin d)) : ℝ :=
  ∑ i : Fin d, conPQ 2 0 (kerDF F i) (kerDF F i) l

def kerU4 (F : MvPolynomial (Fin d) ℝ) (l : List (Fin d)) : ℝ :=
  symmMultiset 4 (rawKerU4 F) (Multiset.ofList l)

lemma isPermInv_kerU4 (F : MvPolynomial (Fin d) ℝ) : IsPermInv (kerU4 F) :=
  isPermInv_symmMultiset 4 (rawKerU4 F)

lemma Chaos3.u4P_eq_wickSum
    {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) :
    u4P F = wickSum 4 (kerU4 F) := by
  change u4P F = wickSum 4 (fun l ↦ symmMultiset 4 (rawKerU4 F) (Multiset.ofList l))
  rw [wickSum_symmMultiset]
  -- Decompose `gam F F` in two ways into `V_4 ⊕ V_2 ⊕ V_0` and apply `P ↦ ouL (ouL P + 2 * P)`:
  have hgam1 : gam F F = u4P F + u2P F + C (3 * gaussE d (F * F)) := by
    unfold u4P u2P tauP
    have h3 : (3 : MvPolynomial (Fin d) ℝ) * (C (1 / 3) * gam F F) = gam F F := by
      rw [← map_ofNat C 3, ← mul_assoc, ← C_mul]; norm_num
    rw [C_mul, map_ofNat]; linear_combination -h3
  have hgam2 : gam F F = wickSum 4 (rawKerU4 F)
      + ∑ i : Fin d, wickProdTerm 2 2 1 (kerDF F i) (kerDF F i)
      + ∑ i : Fin d, wickProdTerm 2 2 2 (kerDF F i) (kerDF F i) := by
    unfold gam
    have hterm : ∀ i : Fin d, pderiv i F * pderiv i F
        = wickProdTerm 2 2 0 (kerDF F i) (kerDF F i)
          + wickProdTerm 2 2 1 (kerDF F i) (kerDF F i)
          + wickProdTerm 2 2 2 (kerDF F i) (kerDF F i) := fun i ↦ by
      rw [hF.pderiv_eq_wickSum2 i,
        wickSum_mul_symm 2 2 (isPermInv_kerDF F i) (isPermInv_kerDF F i)]
      simp only [Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add]
    simp only [hterm, Finset.sum_add_distrib]
    congr 2
    simp only [wickProdTerm, Nat.zero_le, and_self, ↓reduceIte, prodCoeff, Nat.factorial_zero,
      Nat.choose_zero_right, mul_one, Nat.cast_one, map_one, one_mul, Nat.sub_zero]
    exact (wickSum_finset_sum Finset.univ 4 _).symm
  -- Apply linear operator `L₄ P := ouL (ouL P + 2 * P)` (`L₄ = 8` on `V₄`, `0` on `V₂` and `V₀`):
  let L4 (P : MvPolynomial (Fin d) ℝ) : MvPolynomial (Fin d) ℝ := ouL (ouL P + 2 * P)
  have hL4_add : ∀ P Q, L4 (P + Q) = L4 P + L4 Q := fun P Q ↦ by
    dsimp only [L4]
    have hlin : ouL (P + Q) + 2 * (P + Q) = (ouL P + 2 * P) + (ouL Q + 2 * Q) := by
      rw [map_add]; ring
    rw [hlin, map_add]
  have hL4_v0 : ∀ c : ℝ, L4 (C c) = 0 := fun c ↦ by
    dsimp only [L4]; rw [ouL_C, zero_add, ← map_ofNat C 2, ← C_mul, ouL_C]
  have hL4_v2 : ∀ P, ouL P = -(C 2 * P) → L4 P = 0 := fun P hP ↦ by
    dsimp only [L4]; rw [hP, map_ofNat, show -(2 * P) + 2 * P = 0 by ring, map_zero]
  have hL4_v4 : ∀ P, ouL P = -(C 4 * P) → L4 P = 8 * P := fun P hP ↦ by
    dsimp only [L4]
    have h1 : ouL P + 2 * P = -(2 * P) := by rw [hP, map_ofNat]; ring
    rw [h1, map_neg, ofNat_mul_apply, hP, map_ofNat]; ring
  have heq_gam := congrArg L4 (hgam1.symm.trans hgam2)
  rw [hL4_add, hL4_add, hL4_v4 _ hF.ouL_u4P, hL4_v2 _ hF.ouL_u2P, hL4_v0, add_zero, add_zero]
    at heq_gam
  have hr1 : L4 (∑ i : Fin d, wickProdTerm 2 2 1 (kerDF F i) (kerDF F i)) = 0 := by
    refine hL4_v2 _ ?_
    simp only [map_sum, Finset.mul_sum]
    rw [← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl fun i _ ↦ ?_
    have hterm_i : wickProdTerm 2 2 1 (kerDF F i) (kerDF F i)
        = C (prodCoeff 2 2 1) * wickSum 2 (conPQ 1 1 (kerDF F i) (kerDF F i)) := by
      simp [wickProdTerm]
    rw [hterm_i, ouL_C_mul, ouL_wickSum 2, Nat.cast_ofNat]; ring
  have hr2 : L4 (∑ i : Fin d, wickProdTerm 2 2 2 (kerDF F i) (kerDF F i)) = 0 := by
    have hconst : ∃ c, (∑ i : Fin d, wickProdTerm 2 2 2 (kerDF F i) (kerDF F i)) = C c := by
      refine ⟨∑ i : Fin d, prodCoeff 2 2 2 * conPQ 0 2 (kerDF F i) (kerDF F i) [], ?_⟩
      simp [wickProdTerm, wickSum, map_sum, C_mul]
    obtain ⟨c, hc⟩ := hconst
    rw [hc, hL4_v0]
  rw [hL4_add, hL4_add, hL4_v4 _ (ouL_wickSum 4 _), hr1, hr2, add_zero, add_zero] at heq_gam
  have h8 : C (1 / 8 : ℝ) * ((8 : MvPolynomial (Fin d) ℝ) * u4P F)
      = C (1 / 8 : ℝ) * ((8 : MvPolynomial (Fin d) ℝ) * wickSum 4 (rawKerU4 F)) :=
    congrArg (C (1 / 8 : ℝ) * ·) heq_gam
  have hcancel :
      ∀ P : MvPolynomial (Fin d) ℝ, C (1 / 8 : ℝ) * ((8 : MvPolynomial (Fin d) ℝ) * P) = P :=
    fun P ↦ by rw [← map_ofNat C 8, ← mul_assoc, ← C_mul]; norm_num
  rwa [hcancel, hcancel] at h8

/-- Exact `L²` norms and cumulant relation for `u2P F`, `u4P F`, `uTotP F`. -/
lemma Chaos3.gE_u2P_sq {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) :
    gaussE d (u2P F ^ 2) = 72 * invM F := by
  have hE := gaussE_isGaussianExpectation d
  unfold u2P
  have h6sq : (6 : MvPolynomial (Fin d) ℝ) ^ 2 = C 36 := by
    rw [← map_ofNat C 6, ← C_pow]; norm_num
  rw [mul_pow, h6sq, C_mul_apply, hF.gE_eta_sub_sq hE]
  ring

lemma Chaos3.gE_u4P_sq {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) :
    gaussE d (u4P F ^ 2) = 54 * invU F := by
  have hE := gaussE_isGaussianExpectation d
  set dt := tauP F - C (gaussE d (F * F))
  set de := etaP F - C (gaussE d (F * F))
  have hu4 : u4P F ^ 2 = 9 * dt ^ 2 - 36 * (dt * de) + 36 * de ^ 2 := by
    have h1 : u4P F = 3 * dt - 6 * de := by unfold u4P dt de; ring
    rw [h1]; ring
  rw [hu4, map_add, map_sub, ofNat_mul_apply, ofNat_mul_apply, ofNat_mul_apply,
    hF.gE_tau_sub_sq hE, hF.gE_tau_eta_sub hE, hF.gE_eta_sub_sq hE]
  ring

lemma Chaos3.gE_uTotP_sq {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) :
    gaussE d (uTotP F ^ 2) = gaussE d (u2P F ^ 2) + gaussE d (u4P F ^ 2) := by
  have hE := gaussE_isGaussianExpectation d
  have horth : gaussE d (u2P F * u4P F) = 0 :=
    ouL_eigen_orthog hE hF.ouL_u2P hF.ouL_u4P (by norm_num)
  rw [uTotP_eq_add, show (u2P F + u4P F) ^ 2 = u2P F ^ 2 + 2 * (u2P F * u4P F) + u4P F ^ 2 by ring,
    map_add, map_add, ofNat_mul_apply, horth]
  ring

lemma Chaos3.kappa4_eq_u2_u4
    {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) :
    gaussE d (F ^ 4) - 3 * gaussE d (F ^ 2) ^ 2
      = 1 / 2 * gaussE d (u2P F ^ 2) + gaussE d (u4P F ^ 2) := by
  have hE := gaussE_isGaussianExpectation d
  rw [hF.wick4_inv hE, hF.gE_u2P_sq, hF.gE_u4P_sq]; ring

lemma Chaos3.u4P_sq_le {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) :
    gaussE d (u4P F ^ 2) ≤ 3 / 4 * gaussE d (u2P F ^ 2) := by
  rw [hF.gE_u4P_sq, hF.gE_u2P_sq]
  linarith [invU_le_invM F]

/-- Mode-`ℓ` chaos projection `Π_ℓ(u_j * u_k)` for `j, k ∈ {2, 4}` and `ℓ ∈ {0, 2, 4, 6, 8}`. -/
def prodProj (F : MvPolynomial (Fin d) ℝ) (j k l : ℕ) : MvPolynomial (Fin d) ℝ :=
  let uKer (m : ℕ) : List (Fin d) → ℝ := if m = 2 then kerU2 F else kerU4 F
  if j + k ≥ l ∧ (j + k - l) % 2 = 0 then
    wickProdTerm j k ((j + k - l) / 2) (uKer j) (uKer k)
  else 0

lemma ouL_prodProj (F : MvPolynomial (Fin d) ℝ) (j k l : ℕ) :
    ouL (prodProj F j k l) = -(C (l : ℝ) * prodProj F j k l) := by
  unfold prodProj
  split_ifs with h
  · unfold wickProdTerm
    split_ifs with hr
    · have hm : (j - (j + k - l) / 2) + (k - (j + k - l) / 2) = l := by omega
      rw [ouL_C_mul, hm, ouL_wickSum l]; ring
    · simp
  · simp

lemma Chaos3.u_mul_eq_sum_prodProj
    {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F)
    {j k : ℕ} (hj : j = 2 ∨ j = 4) (hk : k = 2 ∨ k = 4) :
    (if j = 2 then u2P F else u4P F) * (if k = 2 then u2P F else u4P F)
      = prodProj F j k 0 + prodProj F j k 2 + prodProj F j k 4
        + prodProj F j k 6 + prodProj F j k 8 := by
  rcases hj with rfl | rfl <;> rcases hk with rfl | rfl
  · simp only [↓reduceIte, hF.u2P_eq_wickSum,
      wickSum_mul_symm 2 2 (isPermInv_kerU2 F) (isPermInv_kerU2 F),
      Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add, prodProj]
    norm_num [wickProdTerm]
    ring
  · simp only [↓reduceIte, show ¬ (4 = 2) by decide, hF.u2P_eq_wickSum, hF.u4P_eq_wickSum,
      wickSum_mul_symm 2 4 (isPermInv_kerU2 F) (isPermInv_kerU4 F),
      Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add, prodProj]
    norm_num [wickProdTerm]
    ring
  · simp only [↓reduceIte, show ¬ (4 = 2) by decide, hF.u2P_eq_wickSum, hF.u4P_eq_wickSum,
      wickSum_mul_symm 4 2 (isPermInv_kerU4 F) (isPermInv_kerU2 F),
      Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add, prodProj]
    norm_num [wickProdTerm]
    ring
  · simp only [↓reduceIte, show ¬ (4 = 2) by decide, hF.u4P_eq_wickSum,
      wickSum_mul_symm 4 4 (isPermInv_kerU4 F) (isPermInv_kerU4 F),
      Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add, prodProj]
    norm_num [wickProdTerm]
    ring

/-- Contraction `L²` bound matching `nearGaussContrSqExact`. -/
lemma Chaos3.gE_prodProj_sq_le
    {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F)
    {j k l : ℕ} (hj : j = 2 ∨ j = 4) (hk : k = 2 ∨ k = 4)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8) :
    gaussE d (prodProj F j k l ^ 2)
      ≤ (nearGaussContrSqExact j k l : ℝ)
        * gaussE d ((if j = 2 then u2P F else u4P F) ^ 2)
        * gaussE d ((if k = 2 then u2P F else u4P F) ^ 2) := by
  have hE := gaussE_isGaussianExpectation d
  have hu2_norm : gaussE d (u2P F ^ 2) = 2 * normSqSum 2 (kerU2 F) := by
    have h := gE_wickSum_symm_sq hE 2 (isPermInv_kerU2 F)
    rw [← hF.u2P_eq_wickSum] at h; norm_num [Nat.factorial] at h; exact h
  have hu4_norm : gaussE d (u4P F ^ 2) = 24 * normSqSum 4 (kerU4 F) := by
    have h := gE_wickSum_symm_sq hE 4 (isPermInv_kerU4 F)
    rw [← hF.u4P_eq_wickSum] at h; norm_num [Nat.factorial] at h; exact h
  -- General helper on admissible `(j, k, r, l)`:
  have hbound : ∀ (j' k' r' l' : ℕ) (A B : List (Fin d) → ℝ),
      r' ≤ j' → r' ≤ k' → (j' - r') + (k' - r') = l' →
      gaussE d (wickProdTerm j' k' r' A B ^ 2)
        ≤ (prodCoeff j' k' r') ^ 2 * (Nat.factorial l' : ℝ)
            * (normSqSum j' A * normSqSum k' B) := by
    intro j' k' r' l' A B hrj hrk hsum
    simp only [wickProdTerm, hrj, hrk, and_self, ↓reduceIte, mul_pow, ← C_pow, C_mul_apply]
    have h1 := gE_wickSum_sq_le d ((j' - r') + (k' - r')) (conPQ (j' - r') r' A B)
    have h2 := normSqSum_conPQ_le (j' - r') (k' - r') r' A B
    have hj_eq : (j' - r') + r' = j' := Nat.sub_add_cancel hrj
    have hk_eq : (k' - r') + r' = k' := Nat.sub_add_cancel hrk
    rw [hj_eq, hk_eq, hsum] at h2
    have h12 : gaussE d (wickSum ((j' - r') + (k' - r')) (conPQ (j' - r') r' A B) ^ 2)
        ≤ (Nat.factorial l' : ℝ) * (normSqSum j' A * normSqSum k' B) := by
      rw [hsum]
      rw [hsum] at h1
      exact h1.trans (mul_le_mul_of_nonneg_left h2 (Nat.cast_nonneg _))
    rw [mul_assoc]
    exact mul_le_mul_of_nonneg_left h12 (sq_nonneg _)
  rcases hj with rfl | rfl <;> rcases hk with rfl | rfl <;>
    rcases hl with rfl | rfl | rfl | rfl | rfl
  all_goals
    simp only [↓reduceIte, show ¬ (4 = 2) by decide, prodProj, nearGaussContrSqExact]
    try (norm_num [wickProdTerm]; done)
  -- Remaining 14 nonzero `(j, k, l)` triples:
  · have hb := hbound 2 2 2 0 (kerU2 F) (kerU2 F) (by decide) (by decide) (by decide)
    norm_num [prodCoeff, Nat.factorial, Nat.choose] at hb ⊢
    rw [hu2_norm]; exact hb.trans_eq (by ring)
  · have hb := hbound 2 2 1 2 (kerU2 F) (kerU2 F) (by decide) (by decide) (by decide)
    norm_num [prodCoeff, Nat.factorial, Nat.choose] at hb ⊢
    rw [hu2_norm]; exact hb.trans_eq (by ring)
  · have hb := hbound 2 2 0 4 (kerU2 F) (kerU2 F) (by decide) (by decide) (by decide)
    norm_num [prodCoeff, Nat.factorial, Nat.choose] at hb ⊢
    rw [hu2_norm]; exact hb.trans_eq (by ring)
  · have hb := hbound 2 4 2 2 (kerU2 F) (kerU4 F) (by decide) (by decide) (by decide)
    norm_num [prodCoeff, Nat.factorial, Nat.choose] at hb ⊢
    rw [hu2_norm, hu4_norm]; exact hb.trans_eq (by ring)
  · have hb := hbound 2 4 1 4 (kerU2 F) (kerU4 F) (by decide) (by decide) (by decide)
    norm_num [prodCoeff, Nat.factorial, Nat.choose] at hb ⊢
    rw [hu2_norm, hu4_norm]; exact hb.trans_eq (by ring)
  · have hb := hbound 2 4 0 6 (kerU2 F) (kerU4 F) (by decide) (by decide) (by decide)
    norm_num [prodCoeff, Nat.factorial, Nat.choose] at hb ⊢
    rw [hu2_norm, hu4_norm]; exact hb.trans_eq (by ring)
  · have hb := hbound 4 2 2 2 (kerU4 F) (kerU2 F) (by decide) (by decide) (by decide)
    norm_num [prodCoeff, Nat.factorial, Nat.choose] at hb ⊢
    rw [hu2_norm, hu4_norm]; exact hb.trans_eq (by ring)
  · have hb := hbound 4 2 1 4 (kerU4 F) (kerU2 F) (by decide) (by decide) (by decide)
    norm_num [prodCoeff, Nat.factorial, Nat.choose] at hb ⊢
    rw [hu2_norm, hu4_norm]; exact hb.trans_eq (by ring)
  · have hb := hbound 4 2 0 6 (kerU4 F) (kerU2 F) (by decide) (by decide) (by decide)
    norm_num [prodCoeff, Nat.factorial, Nat.choose] at hb ⊢
    rw [hu2_norm, hu4_norm]; exact hb.trans_eq (by ring)
  · have hb := hbound 4 4 4 0 (kerU4 F) (kerU4 F) (by decide) (by decide) (by decide)
    norm_num [prodCoeff, Nat.factorial, Nat.choose] at hb ⊢
    rw [hu4_norm]; exact hb.trans_eq (by ring)
  · have hb := hbound 4 4 3 2 (kerU4 F) (kerU4 F) (by decide) (by decide) (by decide)
    norm_num [prodCoeff, Nat.factorial, Nat.choose] at hb ⊢
    rw [hu4_norm]; exact hb.trans_eq (by ring)
  · have hb := hbound 4 4 2 4 (kerU4 F) (kerU4 F) (by decide) (by decide) (by decide)
    norm_num [prodCoeff, Nat.factorial, Nat.choose] at hb ⊢
    rw [hu4_norm]; exact hb.trans_eq (by ring)
  · have hb := hbound 4 4 1 6 (kerU4 F) (kerU4 F) (by decide) (by decide) (by decide)
    norm_num [prodCoeff, Nat.factorial, Nat.choose] at hb ⊢
    rw [hu4_norm]; exact hb.trans_eq (by ring)
  · have hb := hbound 4 4 0 8 (kerU4 F) (kerU4 F) (by decide) (by decide) (by decide)
    norm_num [prodCoeff, Nat.factorial, Nat.choose] at hb ⊢
    rw [hu4_norm]; exact hb.trans_eq (by ring)

/-- Orthogonality of a 5-component `(0, 2, 4, 6, 8)` chaos sum. -/
private lemma gE_five_chaos_sq (P0 P2 P4 P6 P8 : MvPolynomial (Fin d) ℝ)
    (h0 : ouL P0 = -(C ((0 : ℕ) : ℝ) * P0)) (h2 : ouL P2 = -(C ((2 : ℕ) : ℝ) * P2))
    (h4 : ouL P4 = -(C ((4 : ℕ) : ℝ) * P4)) (h6 : ouL P6 = -(C ((6 : ℕ) : ℝ) * P6))
    (h8 : ouL P8 = -(C ((8 : ℕ) : ℝ) * P8)) :
    gaussE d ((P0 + P2 + P4 + P6 + P8) ^ 2)
      = gaussE d (P0 ^ 2) + gaussE d (P2 ^ 2) + gaussE d (P4 ^ 2)
        + gaussE d (P6 ^ 2) + gaussE d (P8 ^ 2) := by
  have hE := gaussE_isGaussianExpectation d
  have o02 := ouL_eigen_orthog hE h0 h2 (by norm_num)
  have o04 := ouL_eigen_orthog hE h0 h4 (by norm_num)
  have o06 := ouL_eigen_orthog hE h0 h6 (by norm_num)
  have o08 := ouL_eigen_orthog hE h0 h8 (by norm_num)
  have o24 := ouL_eigen_orthog hE h2 h4 (by norm_num)
  have o26 := ouL_eigen_orthog hE h2 h6 (by norm_num)
  have o28 := ouL_eigen_orthog hE h2 h8 (by norm_num)
  have o46 := ouL_eigen_orthog hE h4 h6 (by norm_num)
  have o48 := ouL_eigen_orthog hE h4 h8 (by norm_num)
  have o68 := ouL_eigen_orthog hE h6 h8 (by norm_num)
  have hexp : (P0 + P2 + P4 + P6 + P8) ^ 2
      = P0 ^ 2 + P2 ^ 2 + P4 ^ 2 + P6 ^ 2 + P8 ^ 2
        + ((P0 * P2 + P0 * P2) + (P0 * P4 + P0 * P4) + (P0 * P6 + P0 * P6)
            + (P0 * P8 + P0 * P8) + (P2 * P4 + P2 * P4) + (P2 * P6 + P2 * P6)
            + (P2 * P8 + P2 * P8) + (P4 * P6 + P4 * P6) + (P4 * P8 + P4 * P8)
            + (P6 * P8 + P6 * P8)) := by ring
  rw [hexp]
  simp only [map_add, o02, o04, o06, o08, o24, o26, o28, o46, o48, o68, add_zero]

/-- `E[U₂⁴] ≤ 15 E[U₂²]²` (`1 + 8 + 6 = 15`). -/
lemma Chaos3.gE_u2P_four_le
    {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) :
    gaussE d (u2P F ^ 4) ≤ 15 * gaussE d (u2P F ^ 2) ^ 2 := by
  have hmul := hF.u_mul_eq_sum_prodProj (Or.inl rfl) (Or.inl rfl)
  simp only [↓reduceIte] at hmul
  rw [show u2P F ^ 4 = (u2P F * u2P F) ^ 2 by ring, hmul,
    gE_five_chaos_sq _ _ _ _ _ (ouL_prodProj F 2 2 0) (ouL_prodProj F 2 2 2)
      (ouL_prodProj F 2 2 4) (ouL_prodProj F 2 2 6) (ouL_prodProj F 2 2 8)]
  have b0 := hF.gE_prodProj_sq_le (Or.inl rfl) (Or.inl rfl) (Or.inl rfl)
  have b2 := hF.gE_prodProj_sq_le (Or.inl rfl) (Or.inl rfl) (Or.inr (Or.inl rfl))
  have b4 := hF.gE_prodProj_sq_le (Or.inl rfl) (Or.inl rfl) (Or.inr (Or.inr (Or.inl rfl)))
  have b6 := hF.gE_prodProj_sq_le (Or.inl rfl) (Or.inl rfl)
    (Or.inr (Or.inr (Or.inr (Or.inl rfl))))
  have b8 := hF.gE_prodProj_sq_le (Or.inl rfl) (Or.inl rfl)
    (Or.inr (Or.inr (Or.inr (Or.inr rfl))))
  simp only [↓reduceIte, nearGaussContrSqExact] at b0 b2 b4 b6 b8
  norm_num at b0 b2 b4 b6 b8
  linarith [b0, b2, b4, b6, b8,
    show gaussE d (u2P F ^ 2) * gaussE d (u2P F ^ 2) = gaussE d (u2P F ^ 2) ^ 2 from (sq _).symm]

/-- `E[U₄⁴] ≤ 639 E[U₄²]²` (`1 + 32 + 216 + 320 + 70 = 639`). -/
lemma Chaos3.gE_u4P_four_le
    {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) :
    gaussE d (u4P F ^ 4) ≤ 639 * gaussE d (u4P F ^ 2) ^ 2 := by
  have hmul := hF.u_mul_eq_sum_prodProj (Or.inr rfl) (Or.inr rfl)
  simp only [show ¬ (4 = 2) by decide, ↓reduceIte] at hmul
  rw [show u4P F ^ 4 = (u4P F * u4P F) ^ 2 by ring, hmul,
    gE_five_chaos_sq _ _ _ _ _ (ouL_prodProj F 4 4 0) (ouL_prodProj F 4 4 2)
      (ouL_prodProj F 4 4 4) (ouL_prodProj F 4 4 6) (ouL_prodProj F 4 4 8)]
  have b0 := hF.gE_prodProj_sq_le (Or.inr rfl) (Or.inr rfl) (Or.inl rfl)
  have b2 := hF.gE_prodProj_sq_le (Or.inr rfl) (Or.inr rfl) (Or.inr (Or.inl rfl))
  have b4 := hF.gE_prodProj_sq_le (Or.inr rfl) (Or.inr rfl) (Or.inr (Or.inr (Or.inl rfl)))
  have b6 := hF.gE_prodProj_sq_le (Or.inr rfl) (Or.inr rfl)
    (Or.inr (Or.inr (Or.inr (Or.inl rfl))))
  have b8 := hF.gE_prodProj_sq_le (Or.inr rfl) (Or.inr rfl)
    (Or.inr (Or.inr (Or.inr (Or.inr rfl))))
  simp only [show ¬ (4 = 2) by decide, ↓reduceIte, nearGaussContrSqExact] at b0 b2 b4 b6 b8
  norm_num at b0 b2 b4 b6 b8
  linarith [b0, b2, b4, b6, b8,
    show gaussE d (u4P F ^ 2) * gaussE d (u4P F ^ 2) = gaussE d (u4P F ^ 2) ^ 2 from (sq _).symm]

end chaos3_u

end

end Chaos.Third
