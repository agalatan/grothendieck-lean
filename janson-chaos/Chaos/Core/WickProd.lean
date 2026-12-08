import Chaos.Core.Gaussian

/-!
# Hermite raising and Wiener–Itô products in arbitrary orders

For a real kernel on words of length `k`, `wickSum` applies the raising operators
`X i - ∂ᵢ` and sums over the coordinate indices. The result is an eigenfunction of
`ouL` with eigenvalue `-k`. Its squared Gaussian norm is at most `k!` times the
squared kernel norm, with equality for permutation-invariant kernels.

For two such symmetric kernels, `wickSum_mul_symm` expands their product into
contractions. The term pairing `r` slots has order `j + k - 2r` and coefficient
`r! * choose j r * choose k r`. The cubic and quartic proofs both use this expansion.

Agent-ID: codex-15dd · #1099
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open Finset MeasureTheory MvPolynomial

namespace Chaos.Core

noncomputable section

section raising

variable {ι : Type*} [Fintype ι]

omit [Fintype ι] in
lemma pderiv_X_ite [DecidableEq ι] (i j : ι) :
    pderiv i (X j : MvPolynomial ι ℝ) = C (if j = i then 1 else 0) := by
  rw [pderiv_X, Pi.single_apply]; split_ifs <;> simp

/-- Single-variable Hermite raising operator `(X_a - ∂_a) P`. -/
def raise (a : ι) (P : MvPolynomial ι ℝ) : MvPolynomial ι ℝ :=
  X a * P - pderiv a P

omit [Fintype ι] in
lemma raise_zero (a : ι) : raise a (0 : MvPolynomial ι ℝ) = 0 := by
  simp [raise]

omit [Fintype ι] in
lemma raise_add (a : ι) (P Q : MvPolynomial ι ℝ) :
    raise a (P + Q) = raise a P + raise a Q := by
  unfold raise; rw [map_add]; ring

omit [Fintype ι] in
lemma raise_C_mul (a : ι) (c : ℝ) (P : MvPolynomial ι ℝ) :
    raise a (C c * P) = C c * raise a P := by
  unfold raise; rw [pderiv_C_mul]; ring

omit [Fintype ι] in
lemma raise_sum {κ : Type*} (a : ι) (s : Finset κ) (f : κ → MvPolynomial ι ℝ) :
    raise a (∑ x ∈ s, f x) = ∑ x ∈ s, raise a (f x) := by
  unfold raise; rw [Finset.mul_sum, map_sum, ← Finset.sum_sub_distrib]

omit [Fintype ι] in
lemma raise_comm [DecidableEq ι] (a b : ι) (P : MvPolynomial ι ℝ) :
    raise a (raise b P) = raise b (raise a P) := by
  unfold raise
  simp only [map_sub, pderiv_mul, pderiv_X_ite, pderiv_pderiv_comm a b P]
  by_cases hab : a = b
  · subst hab; simp
  · have hba : b ≠ a := Ne.symm hab
    simp only [hab, hba, ↓reduceIte, map_zero, zero_mul]
    ring

omit [Fintype ι] in
/-- Leibniz product step `(X_a - ∂_a) Q · R = (X_a - ∂_a)(Q R) + Q · ∂_a R`. -/
lemma raise_mul_eq (a : ι) (Q R : MvPolynomial ι ℝ) :
    raise a Q * R = raise a (Q * R) + Q * pderiv a R := by
  unfold raise; rw [pderiv_mul]; ring

omit [Fintype ι] in
lemma pderiv_raise [DecidableEq ι] (c a : ι) (P : MvPolynomial ι ℝ) :
    pderiv c (raise a P) = raise a (pderiv c P) + (if a = c then P else 0) := by
  unfold raise
  rw [map_sub, pderiv_mul, pderiv_X_ite, pderiv_pderiv_comm c a P]
  by_cases hac : a = c
  · subst hac; simp; ring
  · simp [hac]

lemma ouL_raise [DecidableEq ι] (a : ι) (P : MvPolynomial ι ℝ) :
    ouL (raise a P) = raise a (ouL P) - raise a P := by
  have hX : ouL (X a : MvPolynomial ι ℝ) = -X a := by
    rw [ouL_apply]
    have h1 : ∀ i, pderiv i (pderiv i (X a : MvPolynomial ι ℝ)) - X i * pderiv i (X a)
        = if a = i then -X a else 0 := fun i ↦ by
      rw [pderiv_X_ite, pderiv_C]
      by_cases hai : a = i
      · subst hai; simp
      · simp [hai]
    simp_rw [h1]
    simp
  have hgam : gam (X a) P = pderiv a P := by
    unfold gam
    have h1 : ∀ i, pderiv i (X a : MvPolynomial ι ℝ) * pderiv i P
        = if a = i then pderiv a P else 0 := fun i ↦ by
      rw [pderiv_X_ite]
      by_cases hai : a = i
      · subst hai; simp
      · simp [hai]
    simp_rw [h1]
    simp
  unfold raise
  rw [map_sub, ouL_mul, hX, hgam, ouL_pderiv]
  ring

/-- Iterated Hermite polynomial along a word `l : List ι`. -/
def wick : List ι → MvPolynomial ι ℝ
  | [] => 1
  | a :: l => raise a (wick l)

omit [Fintype ι] in
lemma wick_perm [DecidableEq ι] {l₁ l₂ : List ι} (h : l₁.Perm l₂) : wick l₁ = wick l₂ := by
  induction h with
  | nil => rfl
  | cons a _ ih => simp [wick, ih]
  | swap a b l => simp only [wick]; exact raise_comm b a (wick l)
  | trans _ _ ih1 ih2 => exact ih1.trans ih2

/-- `k`-fold Hermite polynomial sum `∑_{a₁,…,a_k} T [a₁,…,a_k] · wick [a₁,…,a_k]`. -/
def wickSum : ℕ → (List ι → ℝ) → MvPolynomial ι ℝ
  | 0, T => C (T [])
  | k + 1, T => ∑ a : ι, raise a (wickSum k (fun l ↦ T (a :: l)))

/-- Linear sum over all words of length `k`. -/
def sumWords : ℕ → (List ι → ℝ) → ℝ
  | 0, f => f []
  | k + 1, f => ∑ a : ι, sumWords k (fun l ↦ f (a :: l))

/-- Squared `ℓ²` norm `∑_{|l|=k} (T l)²`. -/
def normSqSum : ℕ → (List ι → ℝ) → ℝ
  | 0, T => (T []) ^ 2
  | k + 1, T => ∑ a : ι, normSqSum k (fun l ↦ T (a :: l))

lemma normSqSum_eq_sumWords : ∀ (k : ℕ) (T : List ι → ℝ),
    normSqSum k T = sumWords k (fun l ↦ (T l) ^ 2)
  | 0, _ => rfl
  | k + 1, T => Finset.sum_congr rfl fun a _ ↦ normSqSum_eq_sumWords k (fun l ↦ T (a :: l))

lemma sumWords_mono : ∀ (k : ℕ) {f g : List ι → ℝ},
    (∀ l, l.length = k → f l ≤ g l) → sumWords k f ≤ sumWords k g
  | 0, _, _, h => h [] rfl
  | k + 1, _, _, h => Finset.sum_le_sum fun a _ ↦
      sumWords_mono k fun l hl ↦ h (a :: l) (by simp [hl])

lemma sumWords_mul_split : ∀ (p q : ℕ) (f g : List ι → ℝ),
    sumWords (p + q) (fun l ↦ f (l.take p) * g (l.drop p)) = sumWords p f * sumWords q g
  | 0, q, f, g => by
    have hsmul : ∀ (m : ℕ) (c : ℝ) (h : List ι → ℝ),
        sumWords m (fun l ↦ c * h l) = c * sumWords m h := by
      intro m c h; induction m generalizing h with
      | zero => rfl
      | succ m ih => simp only [sumWords, ih, ← Finset.mul_sum]
    simp only [zero_add, List.take_zero, List.drop_zero, hsmul q (f []), sumWords]
  | p + 1, q, f, g => by
    rw [Nat.succ_add, sumWords]
    simp only [List.take_succ_cons, List.drop_succ_cons]
    have h1 : ∀ a : ι, sumWords (p + q) (fun l ↦ f (a :: l.take p) * g (l.drop p))
        = sumWords p (fun u ↦ f (a :: u)) * sumWords q g :=
      fun a ↦ sumWords_mul_split p q (fun u ↦ f (a :: u)) g
    simp only [h1, ← Finset.sum_mul, sumWords]

lemma sumWords_append : ∀ (p r : ℕ) (f : List ι → ℝ),
    sumWords p (fun u ↦ sumWords r (fun w ↦ f (u ++ w))) = sumWords (p + r) f
  | 0, r, f => by simp [sumWords]
  | p + 1, r, f => by
    rw [Nat.succ_add, sumWords, sumWords]
    exact Finset.sum_congr rfl fun a _ ↦ sumWords_append p r (fun u ↦ f (a :: u))

lemma wickSum_congr : ∀ (k : ℕ) {T₁ T₂ : List ι → ℝ},
    (∀ l, l.length = k → T₁ l = T₂ l) → wickSum k T₁ = wickSum k T₂
  | 0, _, _, h => by simp [wickSum, h [] rfl]
  | k + 1, _, _, h => by
    simp only [wickSum]
    exact Finset.sum_congr rfl fun a _ ↦ congrArg (raise a)
      (wickSum_congr k fun l hl ↦ h (a :: l) (by simp [hl]))

lemma wickSum_eq_of_eq {m₁ m₂ : ℕ} (hm : m₁ = m₂) {T₁ T₂ : List ι → ℝ}
    (hT : ∀ l, l.length = m₁ → T₁ l = T₂ l) : wickSum m₁ T₁ = wickSum m₂ T₂ := by
  subst hm; exact wickSum_congr m₁ hT

lemma normSqSum_nonneg : ∀ (k : ℕ) (T : List ι → ℝ), 0 ≤ normSqSum k T
  | 0, _ => sq_nonneg _
  | k + 1, T => Finset.sum_nonneg fun a _ ↦ normSqSum_nonneg k (fun l ↦ T (a :: l))

lemma wickSum_zero : ∀ (k : ℕ), wickSum k (fun _ : List ι ↦ 0) = 0
  | 0 => by simp [wickSum]
  | k + 1 => by simp [wickSum, wickSum_zero k, raise_zero]

lemma wickSum_add : ∀ (k : ℕ) (T₁ T₂ : List ι → ℝ),
    wickSum k (fun l ↦ T₁ l + T₂ l) = wickSum k T₁ + wickSum k T₂
  | 0, _, _ => by simp [wickSum, map_add]
  | k + 1, T₁, T₂ => by
    simp only [wickSum, wickSum_add k, raise_add, Finset.sum_add_distrib]

lemma wickSum_finset_sum {κ : Type*} (s : Finset κ) : ∀ (k : ℕ) (F : κ → List ι → ℝ),
    wickSum k (fun l ↦ ∑ x ∈ s, F x l) = ∑ x ∈ s, wickSum k (F x)
  | 0, F => by simp [wickSum, map_sum]
  | k + 1, F => by
    simp only [wickSum, wickSum_finset_sum s k, raise_sum]
    exact Finset.sum_comm

lemma wickSum_smul : ∀ (k : ℕ) (c : ℝ) (T : List ι → ℝ),
    wickSum k (fun l ↦ c * T l) = C c * wickSum k T
  | 0, c, T => by simp [wickSum]
  | k + 1, c, T => by
    simp only [wickSum, wickSum_smul k c, raise_C_mul, ← Finset.mul_sum]

lemma wickSum_eq_sum_ofFn : ∀ (k : ℕ) (T : List ι → ℝ),
    wickSum k T = ∑ f : Fin k → ι, C (T (List.ofFn f)) * wick (List.ofFn f)
  | 0, T => by
    have huniq : (Finset.univ : Finset (Fin 0 → ι)) = {Fin.elim0} := by
      ext f
      simp only [Finset.mem_univ, Finset.mem_singleton, true_iff]
      exact Subsingleton.elim f Fin.elim0
    rw [huniq, Finset.sum_singleton]; simp [wickSum, wick]
  | k + 1, T => by
    rw [wickSum]
    simp only [wickSum_eq_sum_ofFn k, raise_sum, raise_C_mul]
    let e : ι × (Fin k → ι) ≃ (Fin (k + 1) → ι) :=
      { toFun := fun p ↦ Fin.cons p.1 p.2
        invFun := fun f ↦ (f 0, Fin.tail f)
        left_inv := fun ⟨x, f⟩ ↦ by ext <;> simp
        right_inv := fun f ↦ Fin.cons_self_tail f }
    rw [← e.sum_comp, Fintype.sum_prod_type]
    refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun g _ ↦ ?_
    simp [e, List.ofFn_succ, wick]

/-- `wickSum k T` is an `ouL`-eigenfunction with eigenvalue `-k`. -/
lemma ouL_wickSum [DecidableEq ι] : ∀ (k : ℕ) (T : List ι → ℝ),
    ouL (wickSum k T) = -(C (k : ℝ) * wickSum k T)
  | 0, T => by simp [wickSum, ouL_C]
  | k + 1, T => by
    simp only [wickSum, map_sum, ouL_raise, ouL_wickSum k, Nat.cast_add, Nat.cast_one, map_add,
      map_one]
    have hneg : ∀ a : ι, raise a (-(C (k : ℝ) * wickSum k (fun l ↦ T (a :: l))))
        = -(C (k : ℝ) * raise a (wickSum k (fun l ↦ T (a :: l)))) := fun a ↦ by
      have h1 : -(C (k : ℝ) * wickSum k (fun l ↦ T (a :: l)))
          = C (-(k : ℝ)) * wickSum k (fun l ↦ T (a :: l)) := by simp
      rw [h1, raise_C_mul]; simp
    simp only [hneg, Finset.mul_sum, ← Finset.sum_neg_distrib]
    exact Finset.sum_congr rfl fun a _ ↦ by ring

/-- Distinct `ouL` eigenspaces are orthogonal under any Gaussian expectation. -/
lemma ouL_eigen_orthog {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ} (hE : IsGaussianExpectation E)
    {P Q : MvPolynomial ι ℝ} {a b : ℝ}
    (hP : ouL P = -(C a * P)) (hQ : ouL Q = -(C b * Q)) (hne : a ≠ b) :
    E (P * Q) = 0 := by
  exact hE.ortho_eigen (a := -a) (b := -b) (by simpa using hne) (by simpa using hP) (by simpa using hQ)

/-- Slot insertion `insertAt p c T [a₁,…,a_k] = T [a₁,…,a_p, c, a_{p+1},…,a_k]`. -/
def insertAt : ℕ → ι → (List ι → ℝ) → List ι → ℝ
  | 0, c, T, l => T (c :: l)
  | _ + 1, _, _, [] => 0
  | p + 1, c, T, a :: l => insertAt p c (fun u ↦ T (a :: u)) l

lemma pderiv_wickSum [DecidableEq ι] : ∀ (k : ℕ) (c : ι) (T : List ι → ℝ),
    pderiv c (wickSum (k + 1) T) = ∑ p ∈ Finset.range (k + 1), wickSum k (insertAt p c T)
  | 0, c, T => by
    simp only [wickSum, map_sum, pderiv_C, raise, sub_zero]
    have h1 : ∀ a : ι, pderiv c (X a * C (T [a]))
        = if a = c then C (T [a]) else 0 := fun a ↦ by
      rw [pderiv_mul, pderiv_X_ite, pderiv_C, mul_zero, add_zero]
      by_cases hac : a = c
      · subst hac; simp
      · simp [hac]
    simp_rw [h1]
    simp [insertAt]
  | k + 1, c, T => by
    conv_lhs => rw [wickSum]
    simp only [map_sum, pderiv_raise, pderiv_wickSum k c]
    rw [Finset.sum_add_distrib, Finset.sum_range_succ']
    have h0 : (∑ a : ι, if a = c then wickSum (k + 1) (fun l ↦ T (a :: l)) else 0)
        = wickSum (k + 1) (insertAt 0 c T) := by
      rw [Finset.sum_eq_single c]
      · simp [insertAt]
      · intro a _ hac; simp [hac]
      · simp
    have hrest : (∑ a : ι, raise a (∑ p ∈ Finset.range (k + 1),
          wickSum k (insertAt p c (fun l ↦ T (a :: l)))))
        = ∑ p ∈ Finset.range (k + 1), wickSum (k + 1) (insertAt (p + 1) c T) := by
      simp only [raise_sum]
      rw [Finset.sum_comm]
      exact Finset.sum_congr rfl fun p _ ↦ rfl
    rw [h0, hrest]

lemma sum_normSqSum_insertAt : ∀ (k p : ℕ) (_hp : p < k + 1) (T : List ι → ℝ),
    (∑ c : ι, normSqSum k (insertAt p c T)) = normSqSum (k + 1) T
  | 0, 0, _, _ => rfl
  | 0, _ + 1, hp, _ => by omega
  | _ + 1, 0, _, _ => rfl
  | k + 1, p + 1, hp, T => by
    conv_rhs => rw [normSqSum]
    conv_lhs => enter [2, c]; rw [show insertAt (p + 1) c T = _ from rfl, normSqSum]
    rw [Finset.sum_comm]
    exact Finset.sum_congr rfl fun a _ ↦
      sum_normSqSum_insertAt k p (by omega) (fun u ↦ T (a :: u))

/-- Permutation invariance on `List ι`. -/
def IsPermInv (T : List ι → ℝ) : Prop :=
  ∀ {l₁ l₂ : List ι}, l₁.Perm l₂ → T l₁ = T l₂

omit [Fintype ι] in
lemma IsPermInv.cons {T : List ι → ℝ} (hT : IsPermInv T) (a : ι) :
    IsPermInv (fun l ↦ T (a :: l)) :=
  fun h ↦ hT (h.cons a)

omit [Fintype ι] in
lemma insertAt_eq_of_permInv {T : List ι → ℝ} (hT : IsPermInv T) :
    ∀ (p : ℕ) (c : ι) (l : List ι), p ≤ l.length → insertAt p c T l = T (c :: l)
  | 0, _, _, _ => rfl
  | _ + 1, _, [], hp => by simp at hp
  | p + 1, c, a :: l, hp => by
    simp only [List.length_cons] at hp
    rw [insertAt, insertAt_eq_of_permInv (hT.cons a) p c l (by omega)]
    exact hT (List.Perm.swap c a l)

lemma pderiv_wickSum_permInv [DecidableEq ι] {k : ℕ} {B : List ι → ℝ} (hB : IsPermInv B) (c : ι) :
    pderiv c (wickSum (k + 1) B) = C ((k + 1 : ℕ) : ℝ) * wickSum k (fun l ↦ B (c :: l)) := by
  rw [pderiv_wickSum k c B]
  have h1 : ∀ p ∈ Finset.range (k + 1),
      wickSum k (insertAt p c B) = wickSum k (fun l ↦ B (c :: l)) := fun p hp ↦
    wickSum_congr k fun l hl ↦
      insertAt_eq_of_permInv hB p c l (by have := Finset.mem_range.1 hp; omega)
  rw [Finset.sum_congr rfl h1, Finset.sum_const, Finset.card_range, nsmul_eq_mul, map_natCast]

end raising

/-! ### `L²` norm bound and symmetric isometry -/

section l2_bound

lemma gE_wickSum_sq_le (d : ℕ) : ∀ (k : ℕ) (T : List (Fin d) → ℝ),
    gaussE d (wickSum k T ^ 2) ≤ (Nat.factorial k : ℝ) * normSqSum k T
  | 0, T => by
    have hE := gaussE_isGaussianExpectation d
    rw [wickSum, sq, ← C_mul, hE.const, normSqSum, Nat.factorial_zero, Nat.cast_one, one_mul, sq]
  | k + 1, T => by
    have hE := gaussE_isGaussianExpectation d
    set I := wickSum (k + 1) T
    have hou := hE.ibp_ouL I I
    rw [ouL_wickSum (k + 1) T,
      show I * -(C ((k + 1 : ℕ) : ℝ) * I) = C (-((k + 1 : ℕ) : ℝ)) * I ^ 2 by simp [sq]; ring,
      C_mul_apply] at hou
    have hgam_eq : gaussE d (gam I I) = ∑ c : Fin d, gaussE d (pderiv c I ^ 2) := by
      unfold gam; simp only [map_sum, sq]
    have hI_eq : ((k + 1 : ℕ) : ℝ) * gaussE d (I ^ 2)
        = ∑ c : Fin d, gaussE d (pderiv c I ^ 2) := by linarith only [hou, hgam_eq]
    have hpd_le : ∀ c : Fin d, gaussE d (pderiv c I ^ 2)
        ≤ ((k + 1 : ℕ) : ℝ) * ∑ p ∈ Finset.range (k + 1),
            gaussE d (wickSum k (insertAt p c T) ^ 2) := fun c ↦ by
      rw [pderiv_wickSum k c T]
      set S_p := ∑ p ∈ Finset.range (k + 1), wickSum k (insertAt p c T)
      set R_p := C ((k + 1 : ℕ) : ℝ) * ∑ p ∈ Finset.range (k + 1),
        wickSum k (insertAt p c T) ^ 2
      have hpt : ∀ x : Fin d → ℝ, eval x (S_p ^ 2) ≤ eval x R_p := fun x ↦ by
        simp only [S_p, R_p, map_pow, map_mul, eval_C, map_sum]
        have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.range (k + 1)) (fun _ ↦ (1 : ℝ))
          (fun p ↦ eval x (wickSum k (insertAt p c T)))
        simpa using hcs
      have hle := integral_mono (integrable_eval (S_p ^ 2)) (integrable_eval R_p) hpt
      simp only [← gaussE_apply, R_p, C_mul_apply, map_sum] at hle
      exact hle
    have hsum_le : ((k + 1 : ℕ) : ℝ) * gaussE d (I ^ 2)
        ≤ ((k + 1 : ℕ) : ℝ) * (((k + 1 : ℕ) : ℝ) * ((Nat.factorial k : ℝ)
            * normSqSum (k + 1) T)) := by
      rw [hI_eq]
      calc ∑ c : Fin d, gaussE d (pderiv c I ^ 2)
          ≤ ∑ c : Fin d, ((k + 1 : ℕ) : ℝ) * ∑ p ∈ Finset.range (k + 1),
              gaussE d (wickSum k (insertAt p c T) ^ 2) :=
            Finset.sum_le_sum fun c _ ↦ hpd_le c
        _ = ((k + 1 : ℕ) : ℝ) * ∑ p ∈ Finset.range (k + 1),
              ∑ c : Fin d, gaussE d (wickSum k (insertAt p c T) ^ 2) := by
            rw [← Finset.mul_sum, Finset.sum_comm]
        _ ≤ ((k + 1 : ℕ) : ℝ) * ∑ p ∈ Finset.range (k + 1),
              ∑ c : Fin d, (Nat.factorial k : ℝ) * normSqSum k (insertAt p c T) := by
            refine mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun p _ ↦
              Finset.sum_le_sum fun c _ ↦ gE_wickSum_sq_le d k _) (Nat.cast_nonneg _)
        _ = ((k + 1 : ℕ) : ℝ) * ∑ p ∈ Finset.range (k + 1),
              (Nat.factorial k : ℝ) * normSqSum (k + 1) T := by
            congr 1
            refine Finset.sum_congr rfl fun p hp ↦ ?_
            rw [← Finset.mul_sum, sum_normSqSum_insertAt k p (Finset.mem_range.1 hp) T]
        _ = ((k + 1 : ℕ) : ℝ) * (((k + 1 : ℕ) : ℝ) * ((Nat.factorial k : ℝ)
              * normSqSum (k + 1) T)) := by
            simp [Finset.sum_const, Finset.card_range, nsmul_eq_mul]
    have hpos : (0 : ℝ) < ((k + 1 : ℕ) : ℝ) := by positivity
    have hdiv := le_of_mul_le_mul_left hsum_le hpos
    simpa only [Nat.factorial_succ, Nat.cast_mul, mul_assoc] using hdiv

lemma gE_wickSum_symm_sq {ι : Type*} [Fintype ι] [DecidableEq ι]
    {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ} (hE : IsGaussianExpectation E) :
    ∀ (k : ℕ) {S : List ι → ℝ}, IsPermInv S →
    E (wickSum k S ^ 2) = (Nat.factorial k : ℝ) * normSqSum k S
  | 0, S, _ => by rw [wickSum, sq, ← C_mul, hE.const, normSqSum]; ring
  | k + 1, S, hS => by
    set I := wickSum (k + 1) S
    have hou := hE.ibp_ouL I I
    rw [ouL_wickSum (k + 1) S,
      show I * -(C ((k + 1 : ℕ) : ℝ) * I) = C (-((k + 1 : ℕ) : ℝ)) * I ^ 2 by simp [sq]; ring,
      C_mul_apply] at hou
    have hgam_eq : E (gam I I) = ∑ c : ι, E (pderiv c I ^ 2) := by
      unfold gam; simp only [map_sum, sq]
    have hI_eq : ((k + 1 : ℕ) : ℝ) * E (I ^ 2) = ∑ c : ι, E (pderiv c I ^ 2) := by
      linarith only [hou, hgam_eq]
    have hpd : ∀ c : ι, E (pderiv c I ^ 2) = ((k + 1 : ℕ) : ℝ) ^ 2
        * ((Nat.factorial k : ℝ) * normSqSum k (fun l ↦ S (c :: l))) := fun c ↦ by
      rw [pderiv_wickSum_permInv hS c, mul_pow, ← C_pow, C_mul_apply,
        gE_wickSum_symm_sq hE k (hS.cons c)]
    simp only [hpd, ← Finset.mul_sum] at hI_eq
    have hpos : ((k + 1 : ℕ) : ℝ) ≠ 0 := Nat.cast_ne_zero.2 (Nat.succ_ne_zero k)
    have hmul : ((k + 1 : ℕ) : ℝ) * E (I ^ 2)
        = ((k + 1 : ℕ) : ℝ) * ((Nat.factorial (k + 1) : ℝ) * normSqSum (k + 1) S) := by
      rw [hI_eq, Nat.factorial_succ, Nat.cast_mul, normSqSum]; ring
    exact mul_left_cancel₀ hpos hmul

end l2_bound

/-! ### Contractions and Pascal Wiener–Itô product formula -/

section product

variable {ι : Type*} [Fintype ι]

/-- `r`-fold Euclidean inner product on words of length `r`. -/
def innerR : ℕ → (List ι → ℝ) → (List ι → ℝ) → ℝ
  | 0, f, g => f [] * g []
  | r + 1, f, g => ∑ c : ι, innerR r (fun w ↦ f (c :: w)) (fun w ↦ g (c :: w))

lemma innerR_congr : ∀ (r : ℕ) {f₁ f₂ g₁ g₂ : List ι → ℝ},
    (∀ w, w.length = r → f₁ w = f₂ w) → (∀ w, w.length = r → g₁ w = g₂ w) →
    innerR r f₁ g₁ = innerR r f₂ g₂
  | 0, _, _, _, _, hf, hg => by simp [innerR, hf [] rfl, hg [] rfl]
  | r + 1, _, _, _, _, hf, hg => Finset.sum_congr rfl fun c _ ↦
      innerR_congr r (fun w hw ↦ hf (c :: w) (by simp [hw]))
        (fun w hw ↦ hg (c :: w) (by simp [hw]))

lemma innerR_sq_le : ∀ (r : ℕ) (f g : List ι → ℝ),
    (innerR r f g) ^ 2 ≤ normSqSum r f * normSqSum r g
  | 0, f, g => by simp [innerR, normSqSum, mul_pow]
  | r + 1, f, g => by
    simp only [innerR, normSqSum]
    have h1 : (∑ c : ι, innerR r (fun w ↦ f (c :: w)) (fun w ↦ g (c :: w))) ^ 2
        ≤ (∑ c : ι, |innerR r (fun w ↦ f (c :: w)) (fun w ↦ g (c :: w))|) ^ 2 := by
      have habs := Finset.abs_sum_le_sum_abs
        (fun c : ι ↦ innerR r (fun w ↦ f (c :: w)) (fun w ↦ g (c :: w))) Finset.univ
      rw [← sq_abs]
      exact pow_le_pow_left₀ (abs_nonneg _) habs 2
    have h2 : ∑ c : ι, |innerR r (fun w ↦ f (c :: w)) (fun w ↦ g (c :: w))|
        ≤ ∑ c : ι, √(normSqSum r (fun w ↦ f (c :: w)))
            * √(normSqSum r (fun w ↦ g (c :: w))) := by
      refine Finset.sum_le_sum fun c _ ↦ ?_
      have hi := innerR_sq_le r (fun w ↦ f (c :: w)) (fun w ↦ g (c :: w))
      rw [← Real.sqrt_sq_eq_abs]
      exact (Real.sqrt_le_sqrt hi).trans_eq (Real.sqrt_mul (normSqSum_nonneg r _) _)
    have h2_sq : (∑ c : ι, |innerR r (fun w ↦ f (c :: w)) (fun w ↦ g (c :: w))|) ^ 2
        ≤ (∑ c : ι, √(normSqSum r (fun w ↦ f (c :: w)))
            * √(normSqSum r (fun w ↦ g (c :: w)))) ^ 2 :=
      pow_le_pow_left₀ (Finset.sum_nonneg fun _ _ ↦ abs_nonneg _) h2 2
    have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset ι)
      (fun c ↦ √(normSqSum r (fun w ↦ f (c :: w))))
      (fun c ↦ √(normSqSum r (fun w ↦ g (c :: w))))
    have hsq_f : (∑ c : ι, √(normSqSum r (fun w ↦ f (c :: w))) ^ 2)
        = ∑ c : ι, normSqSum r (fun w ↦ f (c :: w)) :=
      Finset.sum_congr rfl fun c _ ↦ Real.sq_sqrt (normSqSum_nonneg r _)
    have hsq_g : (∑ c : ι, √(normSqSum r (fun w ↦ g (c :: w))) ^ 2)
        = ∑ c : ι, normSqSum r (fun w ↦ g (c :: w)) :=
      Finset.sum_congr rfl fun c _ ↦ Real.sq_sqrt (normSqSum_nonneg r _)
    rw [hsq_f, hsq_g] at hcs
    exact (h1.trans h2_sq).trans hcs

/-- Contraction kernel `(A ⊗_r B)` with `p` free slots from `A` and `q` free slots from `B`. -/
def conPQ (p r : ℕ) (A B : List ι → ℝ) (l : List ι) : ℝ :=
  innerR r (fun w ↦ A (l.take p ++ w)) (fun w ↦ B (l.drop p ++ w))

lemma normSqSum_conPQ_le (p q r : ℕ) (A B : List ι → ℝ) :
    normSqSum (p + q) (conPQ p r A B) ≤ normSqSum (p + r) A * normSqSum (q + r) B := by
  have h1 : normSqSum (p + q) (conPQ p r A B)
      ≤ sumWords (p + q) (fun l ↦
          normSqSum r (fun w ↦ A (l.take p ++ w)) * normSqSum r (fun w ↦ B (l.drop p ++ w))) := by
    rw [normSqSum_eq_sumWords]
    exact sumWords_mono _ fun _ _ ↦ innerR_sq_le r _ _
  have h2 : sumWords (p + q) (fun l ↦
        normSqSum r (fun w ↦ A (l.take p ++ w)) * normSqSum r (fun w ↦ B (l.drop p ++ w)))
      = sumWords p (fun u ↦ normSqSum r (fun w ↦ A (u ++ w)))
        * sumWords q (fun v ↦ normSqSum r (fun w ↦ B (v ++ w))) :=
    sumWords_mul_split p q (fun u ↦ normSqSum r (fun w ↦ A (u ++ w)))
      (fun v ↦ normSqSum r (fun w ↦ B (v ++ w)))
  have h3 : sumWords p (fun u ↦ normSqSum r (fun w ↦ A (u ++ w))) = normSqSum (p + r) A := by
    simp_rw [normSqSum_eq_sumWords]
    exact sumWords_append p r (fun w ↦ (A w) ^ 2)
  have h4 : sumWords q (fun v ↦ normSqSum r (fun w ↦ B (v ++ w))) = normSqSum (q + r) B := by
    simp_rw [normSqSum_eq_sumWords]
    exact sumWords_append q r (fun w ↦ (B w) ^ 2)
  rw [h2, h3, h4] at h1
  exact h1

/-- Wiener–Itô contraction coefficient `r! C(j, r) C(k, r)`. -/
def prodCoeff (j k r : ℕ) : ℝ :=
  ((Nat.factorial r * Nat.choose j r * Nat.choose k r : ℕ) : ℝ)

/-- `r`-contraction summand in `wickSum j A * wickSum k B`. -/
def wickProdTerm (j k r : ℕ) (A B : List ι → ℝ) : MvPolynomial ι ℝ :=
  if r ≤ j ∧ r ≤ k then
    C (prodCoeff j k r) * wickSum ((j - r) + (k - r)) (conPQ (j - r) r A B)
  else 0

private lemma prodCoeff_pascal (j k' r' : ℕ) :
    prodCoeff j (k' + 1) (r' + 1) + ((k' + 1 : ℕ) : ℝ) * prodCoeff j k' r'
      = prodCoeff (j + 1) (k' + 1) (r' + 1) := by
  unfold prodCoeff
  have h1 : (r' + 1) * (k' + 1).choose (r' + 1) = (k' + 1) * k'.choose r' := by
    rw [Nat.add_one_mul_choose_eq, Nat.mul_comm]
  have hnat : Nat.factorial (r' + 1) * Nat.choose j (r' + 1) * Nat.choose (k' + 1) (r' + 1)
        + (k' + 1) * (Nat.factorial r' * Nat.choose j r' * Nat.choose k' r')
      = Nat.factorial (r' + 1) * Nat.choose (j + 1) (r' + 1) * Nat.choose (k' + 1) (r' + 1) := by
    rw [Nat.choose_succ_succ j r', Nat.factorial_succ]
    calc (r' + 1) * Nat.factorial r' * Nat.choose j (r' + 1) * Nat.choose (k' + 1) (r' + 1)
          + (k' + 1) * (Nat.factorial r' * Nat.choose j r' * Nat.choose k' r')
        = Nat.factorial r' * Nat.choose j (r' + 1) * ((r' + 1) * Nat.choose (k' + 1) (r' + 1))
          + Nat.factorial r' * Nat.choose j r' * ((k' + 1) * Nat.choose k' r') := by ring
      _ = Nat.factorial r' * Nat.choose j (r' + 1) * ((r' + 1) * Nat.choose (k' + 1) (r' + 1))
          + Nat.factorial r' * Nat.choose j r' * ((r' + 1) * Nat.choose (k' + 1) (r' + 1)) := by
          rw [h1]
      _ = (r' + 1) * Nat.factorial r' * (Nat.choose j r' + Nat.choose j (r' + 1))
          * Nat.choose (k' + 1) (r' + 1) := by ring
  exact_mod_cast hnat

/-- **Nourdin–Peccati Wiener–Itô product formula**: for permutation-invariant `A, B`,
`wickSum j A * wickSum k B = ∑_{r = 0}^j wickProdTerm j k r A B`. -/
theorem wickSum_mul_symm [DecidableEq ι] : ∀ (j k : ℕ) {A B : List ι → ℝ},
    IsPermInv A → IsPermInv B →
    wickSum j A * wickSum k B = ∑ r ∈ Finset.range (j + 1), wickProdTerm j k r A B
  | 0, k, A, B, _, _ => by
    simp only [Finset.range_one, Finset.sum_singleton, wickProdTerm, le_refl, Nat.zero_le,
      and_self, ↓reduceIte, prodCoeff, Nat.factorial_zero, Nat.choose_zero_right, mul_one,
      Nat.cast_one, map_one, one_mul, Nat.sub_zero, zero_add]
    conv_lhs => rw [wickSum]
    rw [← wickSum_smul]
    exact wickSum_congr k fun l _ ↦ by simp [conPQ, innerR]
  | j + 1, 0, A, B, _, _ => by
    rw [Finset.sum_range_succ']
    have htail : ∑ r' ∈ Finset.range (j + 1), wickProdTerm (j + 1) 0 (r' + 1) A B = 0 :=
      Finset.sum_eq_zero fun r' _ ↦ by simp [wickProdTerm]
    rw [htail, zero_add]
    simp only [wickProdTerm, Nat.zero_le, and_self, ↓reduceIte, prodCoeff, Nat.factorial_zero,
      Nat.choose_zero_right, mul_one, Nat.cast_one, map_one, one_mul, Nat.sub_zero, add_zero]
    conv_lhs => rw [show wickSum 0 B = C (B []) from rfl]
    rw [mul_comm, ← wickSum_smul]
    refine wickSum_congr (j + 1) fun l hl ↦ ?_
    simp [conPQ, innerR, List.take_of_length_le (le_of_eq hl),
      List.drop_eq_nil_of_le (le_of_eq hl), mul_comm]
  | j + 1, k' + 1, A, B, hA, hB => by
    conv_lhs => rw [wickSum]
    rw [Finset.sum_mul]
    simp only [raise_mul_eq]
    rw [Finset.sum_add_distrib]
    have hsum1 : (∑ a : ι, raise a (wickSum j (fun l ↦ A (a :: l)) * wickSum (k' + 1) B))
        = ∑ r ∈ Finset.range (j + 1),
            if r ≤ k' + 1 then
              C (prodCoeff j (k' + 1) r)
                * wickSum ((j + 1 - r) + (k' + 1 - r)) (conPQ (j + 1 - r) r A B)
            else 0 := by
      have hih : ∀ a : ι, wickSum j (fun l ↦ A (a :: l)) * wickSum (k' + 1) B
          = ∑ r ∈ Finset.range (j + 1), wickProdTerm j (k' + 1) r (fun l ↦ A (a :: l)) B :=
        fun a ↦ wickSum_mul_symm j (k' + 1) (hA.cons a) hB
      simp only [hih, raise_sum]
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun r hr ↦ ?_
      have hrj : r ≤ j := Nat.lt_succ_iff.1 (Finset.mem_range.1 hr)
      simp only [wickProdTerm, hrj, true_and]
      by_cases hrk : r ≤ k' + 1
      · simp only [hrk, ↓reduceIte, raise_C_mul, ← Finset.mul_sum]
        congr 1
        have hm : ((j - r) + (k' + 1 - r)) + 1 = (j + 1 - r) + (k' + 1 - r) := by omega
        let Tnext : List ι → ℝ := fun l' ↦ match l' with
          | [] => 0
          | a :: l => conPQ (j - r) r (fun u ↦ A (a :: u)) B l
        change (∑ a : ι, raise a (wickSum ((j - r) + (k' + 1 - r)) (fun l ↦ Tnext (a :: l)))) = _
        rw [show (∑ a : ι, raise a (wickSum ((j - r) + (k' + 1 - r)) (fun l ↦ Tnext (a :: l))))
          = wickSum (((j - r) + (k' + 1 - r)) + 1) Tnext from rfl]
        refine wickSum_eq_of_eq hm fun l' hl' ↦ ?_
        cases l' with
        | nil => simp at hl'
        | cons a l =>
          have hsub : j + 1 - r = (j - r) + 1 := by omega
          simp [Tnext, conPQ, hsub]
      · simp [hrk, raise_zero]
    have hsum2 : (∑ a : ι, wickSum j (fun l ↦ A (a :: l)) * pderiv a (wickSum (k' + 1) B))
        = ∑ r' ∈ Finset.range (j + 1),
            if r' ≤ k' then
              C (((k' + 1 : ℕ) : ℝ) * prodCoeff j k' r')
                * wickSum ((j - r') + (k' - r')) (conPQ (j - r') (r' + 1) A B)
            else 0 := by
      simp only [pderiv_wickSum_permInv hB]
      have hmul : ∀ a : ι, wickSum j (fun l ↦ A (a :: l))
            * (C ((k' + 1 : ℕ) : ℝ) * wickSum k' (fun l ↦ B (a :: l)))
          = C ((k' + 1 : ℕ) : ℝ)
            * ∑ r' ∈ Finset.range (j + 1),
                wickProdTerm j k' r' (fun l ↦ A (a :: l)) (fun l ↦ B (a :: l)) := fun a ↦ by
        rw [← mul_assoc, mul_comm (wickSum j _) (C _), mul_assoc,
          wickSum_mul_symm j k' (hA.cons a) (hB.cons a)]
      simp only [hmul, Finset.mul_sum]
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun r' hr' ↦ ?_
      have hrj : r' ≤ j := Nat.lt_succ_iff.1 (Finset.mem_range.1 hr')
      simp only [wickProdTerm, hrj, true_and]
      by_cases hrk : r' ≤ k'
      · simp only [hrk, ↓reduceIte, ← mul_assoc, ← C_mul, ← Finset.mul_sum]
        congr 1
        rw [← wickSum_finset_sum]
        refine wickSum_congr ((j - r') + (k' - r')) fun l _ ↦ ?_
        unfold conPQ
        change (∑ a : ι, innerR r'
            (fun w ↦ A (a :: (l.take (j - r') ++ w)))
            (fun w ↦ B (a :: (l.drop (j - r') ++ w))))
          = ∑ a : ι, innerR r'
            (fun w ↦ A (l.take (j - r') ++ (a :: w)))
            (fun w ↦ B (l.drop (j - r') ++ (a :: w)))
        exact Finset.sum_congr rfl fun a _ ↦ innerR_congr r'
          (fun w _ ↦ hA List.perm_middle.symm)
          (fun w _ ↦ hB List.perm_middle.symm)
      · simp [hrk]
    rw [hsum1, hsum2, Finset.sum_range_succ' _ (j + 1), Finset.sum_range_succ']
    have hr0 : (if 0 ≤ k' + 1 then
          C (prodCoeff j (k' + 1) 0)
            * wickSum ((j + 1 - 0) + (k' + 1 - 0)) (conPQ (j + 1 - 0) 0 A B)
        else 0) = wickProdTerm (j + 1) (k' + 1) 0 A B := by
      simp [wickProdTerm, prodCoeff]
    rw [hr0]
    have hcomb : (∑ k ∈ Finset.range j,
            if k + 1 ≤ k' + 1 then
              C (prodCoeff j (k' + 1) (k + 1))
                * wickSum ((j + 1 - (k + 1)) + (k' + 1 - (k + 1)))
                    (conPQ (j + 1 - (k + 1)) (k + 1) A B)
            else 0)
          + (∑ r' ∈ Finset.range (j + 1),
              if r' ≤ k' then
                C (((k' + 1 : ℕ) : ℝ) * prodCoeff j k' r')
                  * wickSum ((j - r') + (k' - r')) (conPQ (j - r') (r' + 1) A B)
              else 0)
        = ∑ r' ∈ Finset.range (j + 1), wickProdTerm (j + 1) (k' + 1) (r' + 1) A B := by
      -- Extend the first sum from `range j` to `range (j + 1)` (`choose j (j + 1) = 0`):
      have hext : (∑ r' ∈ Finset.range j,
            if r' + 1 ≤ k' + 1 then
              C (prodCoeff j (k' + 1) (r' + 1))
                * wickSum ((j + 1 - (r' + 1)) + (k' + 1 - (r' + 1)))
                    (conPQ (j + 1 - (r' + 1)) (r' + 1) A B)
            else 0)
          = ∑ r' ∈ Finset.range (j + 1),
            if r' + 1 ≤ k' + 1 then
              C (prodCoeff j (k' + 1) (r' + 1))
                * wickSum ((j + 1 - (r' + 1)) + (k' + 1 - (r' + 1)))
                    (conPQ (j + 1 - (r' + 1)) (r' + 1) A B)
            else 0 := by
        rw [Finset.sum_range_succ]
        have hz : prodCoeff j (k' + 1) (j + 1) = 0 := by
          unfold prodCoeff
          rw [Nat.choose_eq_zero_of_lt (Nat.lt_succ_self j)]
          simp
        simp [hz]
      rw [hext, ← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl fun r' hr' ↦ ?_
      have hrj : r' + 1 ≤ j + 1 := Nat.succ_le_succ (Nat.lt_succ_iff.1 (Finset.mem_range.1 hr'))
      simp only [wickProdTerm, hrj, true_and, Nat.succ_sub_succ_eq_sub]
      by_cases hrk : r' ≤ k'
      · have hrk1 : r' + 1 ≤ k' + 1 := Nat.succ_le_succ hrk
        simp only [hrk, hrk1, ↓reduceIte, ← add_mul, ← C_add, prodCoeff_pascal]
      · have hrk1 : ¬ (r' + 1 ≤ k' + 1) := by omega
        simp [hrk, hrk1]
    linear_combination hcomb

end product

end

end Chaos.Core
