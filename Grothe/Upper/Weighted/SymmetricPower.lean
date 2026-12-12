import Grothe.Upper.Weighted.ProjectionTail

set_option warningAsError true

/-!
# Symmetric-power Frobenius error analysis and dyadic polynomial compositions

Formalizes the finite-precision Frobenius error propagation and truncated polynomial composition
bounds (`prism §§3–5`, `fine-reflected §2`, `joint-cells §2`) for the dyadic Wick transforms:

1. Fixed-point rounding (`roundFixed`, `mulFixed`), clamping non-expansiveness toward `[-1, 1]`,
   finite rectangular Frobenius norms (`frobSq`, `frobNorm`), and operator-norm contractions
   (`OpNormLe`), yielding the two-step radial bin contraction error bound
   `M = L_err * 160 + 2 * 160 + L_err + 161 * L_err + N` (`6 M` stacked over `33` quartic modes
   and `13 L_ref` stacked over `164` reflected slices);
2. Orthonormal symmetric-power matrices `uSym ct st n = Sym^n((-st, ct; ct, st))` via `bCoeff`,
   generating-function symmetry and orthogonality (`uSym_symm`, `sum_uSym_mul_uSym`,
   `opNormLe_uSym`), the particle-splitting recursion `uSym_particle_split`, the Frobenius
   amplification inequality
   `frobSq (n + 1) (n + 1) (splitLin ct st n D₀) ≤ (1 + 1 / n) frobSq n n D₀`,
   and the 18-ULP `advance` recursion bound `d_n ≤ 18 (n + 1)²`;
3. Stacked quartic attenuation, two-sided symmetric-power rotation, entry-rounding Frobenius budget
   `(6 M + 4 N + 4 R + 4 N²) / B`, Cauchy–Schwarz squared-energy `ℓ¹` perturbation `≤ 3 ε`, and
   order-`h` (`h = 13`) binomial perturbation truncation `≤ 4 β^{h + 1} / (h + 1)!`;
4. Reflected energy flooring (`≤ 82 N² / 2^{90}`) and pre-contracted descending Horner evaluation
   with truncation toward zero (`Int.tdiv`, `≤ 8 N³ / 2^{90}`), giving total reflected `ℓ¹` head
   error `≤ 3 * 13 * L_ref / B + (82 N² + 8 N³) / 2^{90}`.
-/

namespace Grothe.Upper.Weighted

open Finset Polynomial Real

noncomputable section

/-! ### 1. Fixed-point rounding, clamping, Frobenius norm, and bin-matrix contractions -/

/-- Clamp an integer `q` to `[-B, B]`. -/
def clampInt (B q : ℤ) : ℤ :=
  max (-B) (min B q)

/-- Fixed-point nearest-integer rounding + saturation `clamp([-B, B], ⌊(x + B / 2) / B⌋)`
matching `round_fixed(x)` in `rotate.cpp` (`B = 2 ^ 58`). -/
def roundFixed (B x : ℤ) : ℤ :=
  clampInt B ((x + B / 2) / B)

/-- Fixed-point multiplication `roundFixed B (a * b)` matching `mul(a, b)` in `rotate.cpp`. -/
def mulFixed (B a b : ℤ) : ℤ :=
  roundFixed B (a * b)

lemma abs_clampInt_le {B : ℤ} (hB : 0 ≤ B) (q : ℤ) : |clampInt B q| ≤ B := by
  unfold clampInt
  rw [abs_le]
  refine ⟨le_max_left _ _, max_le (by linarith) (min_le_left _ _)⟩

lemma abs_roundFixed_le {B : ℤ} (hB : 0 ≤ B) (x : ℤ) : |roundFixed B x| ≤ B :=
  abs_clampInt_le hB _

lemma abs_roundFixed_div_le_one {B : ℤ} (hB : 0 < B) (x : ℤ) :
    |((roundFixed B x : ℤ) : ℝ) / (B : ℝ)| ≤ 1 := by
  have hBR : (0 : ℝ) < (B : ℝ) := Int.cast_pos.2 hB
  rw [abs_div, abs_of_pos hBR, div_le_one hBR, ← Int.cast_abs]
  exact Int.cast_le.2 (abs_roundFixed_le hB.le x)

lemma abs_mulFixed_le {B : ℤ} (hB : 0 ≤ B) (a b : ℤ) : |mulFixed B a b| ≤ B :=
  abs_roundFixed_le hB _

lemma abs_mulFixed_div_le_one {B : ℤ} (hB : 0 < B) (a b : ℤ) :
    |((mulFixed B a b : ℤ) : ℝ) / (B : ℝ)| ≤ 1 :=
  abs_roundFixed_div_le_one hB (a * b)

/-- Clamping a real number `u` to `[-1, 1]` does not increase its distance to any `t ∈ [-1, 1]`. -/
lemma abs_clamp_real_sub_le {u t : ℝ} (ht1 : -1 ≤ t) (ht2 : t ≤ 1) :
    |max (-1) (min 1 u) - t| ≤ |u - t| := by
  rcases lt_trichotomy u (-1) with hu | rfl | hu
  · have hmin : min 1 u = u := min_eq_right (by linarith)
    have hmax : max (-1) u = -1 := max_eq_left hu.le
    rw [hmin, hmax, abs_of_nonpos (by linarith), abs_of_neg (by linarith)]
    linarith
  · simp
  · rcases le_or_gt u 1 with hu1 | hu1
    · rw [min_eq_right hu1, max_eq_right hu.le]
    · rw [min_eq_left hu1.le, max_eq_right (by norm_num),
        abs_of_nonneg (by linarith), abs_of_pos (by linarith)]
      linarith

lemma clampInt_div_eq {B : ℤ} (hB : 0 < B) (q : ℤ) :
    ((clampInt B q : ℤ) : ℝ) / (B : ℝ) = max (-1) (min 1 ((q : ℝ) / (B : ℝ))) := by
  have hBR : (0 : ℝ) < (B : ℝ) := Int.cast_pos.2 hB
  unfold clampInt
  rcases le_or_gt B q with hBq | hBq
  · have h1 : (1 : ℝ) ≤ (q : ℝ) / (B : ℝ) := (one_le_div hBR).2 (Int.cast_le.2 hBq)
    rw [min_eq_left hBq, max_eq_right (by omega), min_eq_left h1, max_eq_right (by norm_num),
      div_self hBR.ne']
  · rcases le_or_gt (-B) q with hmB | hmB
    · have h1 : (q : ℝ) / (B : ℝ) ≤ 1 := (div_le_one hBR).2 (Int.cast_le.2 hBq.le)
      have h2 : (-1 : ℝ) ≤ (q : ℝ) / (B : ℝ) := by
        rw [le_div_iff₀ hBR]
        have hqB : ((-B : ℤ) : ℝ) ≤ (q : ℝ) := Int.cast_le.2 hmB
        push_cast at hqB; linarith
      rw [min_eq_right hBq.le, max_eq_right hmB, min_eq_right h1, max_eq_right h2]
    · have h1 : (q : ℝ) / (B : ℝ) ≤ -1 := by
        rw [div_le_iff₀ hBR]
        have hqB : (q : ℝ) ≤ ((-B : ℤ) : ℝ) := Int.cast_le.2 hmB.le
        push_cast at hqB; linarith
      rw [min_eq_right (by omega), max_eq_left hmB.le, min_eq_right (by linarith),
        max_eq_left h1]
      push_cast; field_simp

/-- Unclipped nearest-integer division `⌊(x + B / 2) / B⌋ / B` approximates `x / B²` within
`1 / (2 B)` for any positive even scale `B = 2 * H`. -/
lemma abs_unclipped_round_sub_le {B H : ℤ} (hH : 0 < H) (hB : B = 2 * H) (x : ℤ) :
    |((((x + B / 2) / B : ℤ) : ℝ) / (B : ℝ)) - (x : ℝ) / ((B : ℝ) ^ 2)| ≤
      1 / (2 * (B : ℝ)) := by
  have hBp : 0 < B := by omega
  have hBR : (0 : ℝ) < (B : ℝ) := Int.cast_pos.2 hBp
  have hhalf : B / 2 = H := by omega
  rw [hhalf]
  set q : ℤ := (x + H) / B
  have hmod0 : 0 ≤ (x + H) % B := Int.emod_nonneg _ hBp.ne'
  have hmod1 : (x + H) % B < B := Int.emod_lt_of_pos _ hBp
  have hdiv := Int.mul_ediv_add_emod (x + H) B
  change B * q + (x + H) % B = x + H at hdiv
  have hlo : -H ≤ B * q - x := by omega
  have hhi : B * q - x ≤ H := by omega
  have habs_int : |B * q - x| ≤ H := abs_le.2 ⟨hlo, hhi⟩
  have habsR : |(B : ℝ) * (q : ℝ) - (x : ℝ)| ≤ (H : ℝ) := by exact_mod_cast habs_int
  have hdiff : (q : ℝ) / (B : ℝ) - (x : ℝ) / ((B : ℝ) ^ 2) =
      ((B : ℝ) * (q : ℝ) - (x : ℝ)) / ((B : ℝ) ^ 2) := by
    field_simp
  rw [hdiff, abs_div, abs_of_pos (sq_pos_of_pos hBR)]
  have hHB : (H : ℝ) / ((B : ℝ) ^ 2) = 1 / (2 * (B : ℝ)) := by
    have hBR2 : (B : ℝ) = 2 * (H : ℝ) := by exact_mod_cast hB
    have hHR : (0 : ℝ) < (H : ℝ) := Int.cast_pos.2 hH
    rw [hBR2]; field_simp
  exact (div_le_div_of_nonneg_right habsR (sq_nonneg _)).trans_eq hHB

/-- `roundFixed B x / B` differs from any exact target `t ∈ [-1, 1]` by at most
`|x / B² - t| + 1 / (2 B)` for even `B = 2 * H > 0`. -/
lemma abs_roundFixed_sub_target_le {B H : ℤ} (hH : 0 < H) (hB : B = 2 * H) (x : ℤ)
    {t : ℝ} (ht1 : -1 ≤ t) (ht2 : t ≤ 1) :
    |((roundFixed B x : ℤ) : ℝ) / (B : ℝ) - t| ≤
      |(x : ℝ) / ((B : ℝ) ^ 2) - t| + 1 / (2 * (B : ℝ)) := by
  have hBp : 0 < B := by omega
  unfold roundFixed
  rw [clampInt_div_eq hBp]
  refine (abs_clamp_real_sub_le ht1 ht2).trans ?_
  set qR : ℝ := (((x + B / 2) / B : ℤ) : ℝ) / (B : ℝ)
  set xR : ℝ := (x : ℝ) / ((B : ℝ) ^ 2)
  calc |qR - t| = |(qR - xR) + (xR - t)| := by ring_nf
    _ ≤ |qR - xR| + |xR - t| := abs_add_le _ _
    _ ≤ 1 / (2 * (B : ℝ)) + |xR - t| :=
        add_le_add (abs_unclipped_round_sub_le hH hB x) le_rfl
    _ = |xR - t| + 1 / (2 * (B : ℝ)) := add_comm _ _

/-- When `|x| ≤ B²`, `roundFixed B x / B` differs from `x / B²` itself by at most `1 / (2 B)`. -/
lemma abs_roundFixed_sub_self_le {B H : ℤ} (hH : 0 < H) (hB : B = 2 * H) {x : ℤ}
    (hx : |x| ≤ B ^ 2) :
    |((roundFixed B x : ℤ) : ℝ) / (B : ℝ) - (x : ℝ) / ((B : ℝ) ^ 2)| ≤
      1 / (2 * (B : ℝ)) := by
  have hBp : 0 < B := by omega
  have hBR2 : (0 : ℝ) < (B : ℝ) ^ 2 := sq_pos_of_pos (Int.cast_pos.2 hBp)
  have hxR : |(x : ℝ)| ≤ (B : ℝ) ^ 2 := by exact_mod_cast hx
  have ht : |(x : ℝ) / ((B : ℝ) ^ 2)| ≤ 1 := by
    rw [abs_div, abs_of_pos hBR2, div_le_one hBR2]; exact hxR
  have h1 := abs_roundFixed_sub_target_le hH hB x (abs_le.1 ht).1 (abs_le.1 ht).2
  simpa using h1

/-- Squared Frobenius norm of an `m × n` real array `A : ℕ → ℕ → ℝ`. -/
def frobSq (m n : ℕ) (A : ℕ → ℕ → ℝ) : ℝ :=
  ∑ i ∈ range m, ∑ j ∈ range n, A i j ^ 2

/-- Frobenius norm `√(frobSq m n A)` of an `m × n` real array `A`. -/
def frobNorm (m n : ℕ) (A : ℕ → ℕ → ℝ) : ℝ :=
  √(frobSq m n A)

lemma frobSq_nonneg (m n : ℕ) (A : ℕ → ℕ → ℝ) : 0 ≤ frobSq m n A :=
  sum_nonneg fun _ _ ↦ sum_nonneg fun _ _ ↦ sq_nonneg _

lemma frobNorm_nonneg (m n : ℕ) (A : ℕ → ℕ → ℝ) : 0 ≤ frobNorm m n A :=
  Real.sqrt_nonneg _

lemma sq_frobNorm (m n : ℕ) (A : ℕ → ℕ → ℝ) : frobNorm m n A ^ 2 = frobSq m n A :=
  Real.sq_sqrt (frobSq_nonneg m n A)

lemma frobNorm_le_iff {m n : ℕ} {A : ℕ → ℕ → ℝ} {c : ℝ} (hc : 0 ≤ c) :
    frobNorm m n A ≤ c ↔ frobSq m n A ≤ c ^ 2 :=
  Real.sqrt_le_left hc

lemma frobNorm_pointwise_le {m n : ℕ} {A B : ℕ → ℕ → ℝ}
    (h : ∀ i < m, ∀ j < n, |A i j| ≤ |B i j|) :
    frobNorm m n A ≤ frobNorm m n B := by
  refine Real.sqrt_le_sqrt (sum_le_sum fun i hi ↦ sum_le_sum fun j hj ↦ ?_)
  rw [← sq_abs (A i j), ← sq_abs (B i j)]
  exact pow_le_pow_left₀ (abs_nonneg _) (h i (mem_range.1 hi) j (mem_range.1 hj)) 2

lemma frobNorm_entry_bound {m n : ℕ} {A : ℕ → ℕ → ℝ} {c : ℝ} (hc : 0 ≤ c)
    (h : ∀ i < m, ∀ j < n, |A i j| ≤ c) :
    frobNorm m n A ≤ c * √((m * n : ℕ) : ℝ) := by
  rw [frobNorm_le_iff (by positivity), mul_pow, Real.sq_sqrt (Nat.cast_nonneg _)]
  calc frobSq m n A
      ≤ ∑ _i ∈ range m, ∑ _j ∈ range n, c ^ 2 := by
        refine sum_le_sum fun i hi ↦ sum_le_sum fun j hj ↦ ?_
        rw [← sq_abs]
        exact pow_le_pow_left₀ (abs_nonneg _) (h i (mem_range.1 hi) j (mem_range.1 hj)) 2
    _ = c ^ 2 * ((m * n : ℕ) : ℝ) := by
        simp only [sum_const, card_range, nsmul_eq_mul, Nat.cast_mul]; ring

lemma frobSq_eq_sum_product (m n : ℕ) (A : ℕ → ℕ → ℝ) :
    frobSq m n A = ∑ p ∈ range m ×ˢ range n, A p.1 p.2 ^ 2 := by
  rw [frobSq, sum_product]

lemma sum_inner_frob_le (m n : ℕ) (A B : ℕ → ℕ → ℝ) :
    (∑ i ∈ range m, ∑ j ∈ range n, A i j * B i j) ≤ frobNorm m n A * frobNorm m n B := by
  set S := range m ×ˢ range n
  have hcs := sum_mul_sq_le_sq_mul_sq S (fun p ↦ A p.1 p.2) (fun p ↦ B p.1 p.2)
  rw [← frobSq_eq_sum_product, ← frobSq_eq_sum_product] at hcs
  have hsum : ∑ i ∈ range m, ∑ j ∈ range n, A i j * B i j =
      ∑ p ∈ S, A p.1 p.2 * B p.1 p.2 := by
    dsimp only [S]; rw [sum_product]
  rw [hsum]
  refine le_of_sq_le_sq ?_ (mul_nonneg (frobNorm_nonneg ..) (frobNorm_nonneg ..))
  rwa [mul_pow, sq_frobNorm, sq_frobNorm]

lemma frobNorm_add_le (m n : ℕ) (A B : ℕ → ℕ → ℝ) :
    frobNorm m n (fun i j ↦ A i j + B i j) ≤ frobNorm m n A + frobNorm m n B := by
  rw [frobNorm_le_iff (add_nonneg (frobNorm_nonneg ..) (frobNorm_nonneg ..))]
  have hexp : frobSq m n (fun i j ↦ A i j + B i j) =
      frobSq m n A + frobSq m n B +
        2 * ∑ i ∈ range m, ∑ j ∈ range n, A i j * B i j := by
    unfold frobSq
    calc ∑ i ∈ range m, ∑ j ∈ range n, (A i j + B i j) ^ 2
        = ∑ i ∈ range m, ((∑ j ∈ range n, A i j ^ 2) + (∑ j ∈ range n, B i j ^ 2) +
            2 * ∑ j ∈ range n, A i j * B i j) := by
          refine sum_congr rfl fun i _ ↦ ?_
          rw [mul_sum, ← sum_add_distrib, ← sum_add_distrib]
          exact sum_congr rfl fun j _ ↦ by ring
      _ = _ := by rw [sum_add_distrib, sum_add_distrib, ← mul_sum]
  rw [hexp, add_sq, sq_frobNorm, sq_frobNorm]
  linarith [sum_inner_frob_le m n A B]

lemma frobNorm_neg (m n : ℕ) (A : ℕ → ℕ → ℝ) :
    frobNorm m n (fun i j ↦ -A i j) = frobNorm m n A := by
  simp only [frobNorm, frobSq, neg_sq]

lemma frobNorm_sub_le (m n : ℕ) (A B : ℕ → ℕ → ℝ) :
    frobNorm m n (fun i j ↦ A i j - B i j) ≤ frobNorm m n A + frobNorm m n B := by
  simpa only [sub_eq_add_neg, frobNorm_neg] using frobNorm_add_le m n A (fun i j ↦ -B i j)

/-- `ℓ² → ℓ²` operator-norm bound `‖L v‖₂ ≤ c ‖v‖₂` for an `m × k` array `L`. -/
def OpNormLe (m k : ℕ) (L : ℕ → ℕ → ℝ) (c : ℝ) : Prop :=
  0 ≤ c ∧ ∀ v : ℕ → ℝ,
    ∑ i ∈ range m, (∑ l ∈ range k, L i l * v l) ^ 2 ≤ c ^ 2 * ∑ l ∈ range k, v l ^ 2

lemma opNormLe_mono {m k : ℕ} {L : ℕ → ℕ → ℝ} {c₁ c₂ : ℝ}
    (h : OpNormLe m k L c₁) (hle : c₁ ≤ c₂) : OpNormLe m k L c₂ := by
  refine ⟨h.1.trans hle, fun v ↦ (h.2 v).trans ?_⟩
  exact mul_le_mul_of_nonneg_right (pow_le_pow_left₀ h.1 hle 2)
    (sum_nonneg fun _ _ ↦ sq_nonneg _)

lemma opNormLe_of_frobNorm_le {m k : ℕ} {L : ℕ → ℕ → ℝ} {c : ℝ} (hc : 0 ≤ c)
    (hF : frobNorm m k L ≤ c) : OpNormLe m k L c := by
  refine ⟨hc, fun v ↦ ?_⟩
  have hFsq : frobSq m k L ≤ c ^ 2 := (frobNorm_le_iff hc).1 hF
  calc ∑ i ∈ range m, (∑ l ∈ range k, L i l * v l) ^ 2
      ≤ ∑ i ∈ range m, (∑ l ∈ range k, L i l ^ 2) * (∑ l ∈ range k, v l ^ 2) :=
        sum_le_sum fun i _ ↦ sum_mul_sq_le_sq_mul_sq (range k) (L i) v
    _ = frobSq m k L * ∑ l ∈ range k, v l ^ 2 := (sum_mul ..).symm
    _ ≤ c ^ 2 * ∑ l ∈ range k, v l ^ 2 :=
        mul_le_mul_of_nonneg_right hFsq (sum_nonneg fun _ _ ↦ sq_nonneg _)

lemma opNormLe_add {m k : ℕ} {A B : ℕ → ℕ → ℝ} {c₁ c₂ : ℝ}
    (hA : OpNormLe m k A c₁) (hB : OpNormLe m k B c₂) :
    OpNormLe m k (fun i l ↦ A i l + B i l) (c₁ + c₂) := by
  refine ⟨add_nonneg hA.1 hB.1, fun v ↦ ?_⟩
  let uA : ℕ → ℝ := fun i ↦ ∑ l ∈ range k, A i l * v l
  let uB : ℕ → ℝ := fun i ↦ ∑ l ∈ range k, B i l * v l
  have h1 := frobNorm_add_le m 1 (fun i _ ↦ uA i) (fun i _ ↦ uB i)
  have hsq1 : ∀ f : ℕ → ℝ, frobSq m 1 (fun i _ ↦ f i) = ∑ i ∈ range m, f i ^ 2 := fun f ↦ by
    simp [frobSq]
  have hNA : frobNorm m 1 (fun i _ ↦ uA i) ≤ c₁ * √(∑ l ∈ range k, v l ^ 2) := by
    rw [frobNorm_le_iff (mul_nonneg hA.1 (Real.sqrt_nonneg _)), mul_pow,
      Real.sq_sqrt (sum_nonneg fun _ _ ↦ sq_nonneg _), hsq1]
    exact hA.2 v
  have hNB : frobNorm m 1 (fun i _ ↦ uB i) ≤ c₂ * √(∑ l ∈ range k, v l ^ 2) := by
    rw [frobNorm_le_iff (mul_nonneg hB.1 (Real.sqrt_nonneg _)), mul_pow,
      Real.sq_sqrt (sum_nonneg fun _ _ ↦ sq_nonneg _), hsq1]
    exact hB.2 v
  have hsum_le : frobNorm m 1 (fun i _ ↦ uA i + uB i) ≤
      (c₁ + c₂) * √(∑ l ∈ range k, v l ^ 2) := by
    calc frobNorm m 1 (fun i _ ↦ uA i + uB i)
        ≤ c₁ * √(∑ l ∈ range k, v l ^ 2) + c₂ * √(∑ l ∈ range k, v l ^ 2) :=
          h1.trans (add_le_add hNA hNB)
      _ = (c₁ + c₂) * √(∑ l ∈ range k, v l ^ 2) := by ring
  have hsq := (frobNorm_le_iff (mul_nonneg (add_nonneg hA.1 hB.1) (Real.sqrt_nonneg _))).1 hsum_le
  rw [mul_pow, Real.sq_sqrt (sum_nonneg fun _ _ ↦ sq_nonneg _), hsq1] at hsq
  refine (le_of_eq ?_).trans hsq
  refine sum_congr rfl fun i _ ↦ ?_
  dsimp only [uA, uB]
  rw [← sum_add_distrib]
  congr 1; exact sum_congr rfl fun l _ ↦ by ring

/-- Left multiplication by an operator-bounded matrix `L` (`m × k`) bounds Frobenius norm:
`‖L B‖_F ≤ c ‖B‖_F`. -/
lemma frobNorm_mul_left_le {m k p : ℕ} {L : ℕ → ℕ → ℝ} {c : ℝ}
    (hL : OpNormLe m k L c) (B : ℕ → ℕ → ℝ) :
    frobNorm m p (fun i j ↦ ∑ l ∈ range k, L i l * B l j) ≤ c * frobNorm k p B := by
  rw [frobNorm_le_iff (mul_nonneg hL.1 (frobNorm_nonneg ..)), mul_pow, sq_frobNorm]
  unfold frobSq
  rw [sum_comm]
  calc ∑ j ∈ range p, ∑ i ∈ range m, (∑ l ∈ range k, L i l * B l j) ^ 2
      ≤ ∑ j ∈ range p, c ^ 2 * ∑ l ∈ range k, B l j ^ 2 :=
        sum_le_sum fun j _ ↦ hL.2 (fun l ↦ B l j)
    _ = c ^ 2 * ∑ l ∈ range k, ∑ j ∈ range p, B l j ^ 2 := by
        rw [← mul_sum, sum_comm]

/-- Right transpose multiplication `A R^T` (`(i, j) ↦ ∑_{l < k} A_{i, l} R_{j, l}`) by an
operator-bounded `p × k` matrix `R` satisfies `‖A R^T‖_F ≤ c ‖A‖_F`. -/
lemma frobNorm_mul_rightT_le {m k p : ℕ} (A : ℕ → ℕ → ℝ) {R : ℕ → ℕ → ℝ} {c : ℝ}
    (hR : OpNormLe p k R c) :
    frobNorm m p (fun i j ↦ ∑ l ∈ range k, A i l * R j l) ≤ c * frobNorm m k A := by
  rw [frobNorm_le_iff (mul_nonneg hR.1 (frobNorm_nonneg ..)), mul_pow, sq_frobNorm]
  unfold frobSq
  calc ∑ i ∈ range m, ∑ j ∈ range p, (∑ l ∈ range k, A i l * R j l) ^ 2
      = ∑ i ∈ range m, ∑ j ∈ range p, (∑ l ∈ range k, R j l * A i l) ^ 2 :=
        sum_congr rfl fun i _ ↦ sum_congr rfl fun j _ ↦ by
          congr 1; exact sum_congr rfl fun l _ ↦ mul_comm _ _
    _ ≤ ∑ i ∈ range m, c ^ 2 * ∑ l ∈ range k, A i l ^ 2 :=
        sum_le_sum fun i _ ↦ hR.2 (A i)
    _ = c ^ 2 * ∑ i ∈ range m, ∑ l ∈ range k, A i l ^ 2 := (mul_sum ..).symm

/-- Submultiplicativity `‖A E^T‖_F ≤ ‖A‖_F ‖E‖_F`. -/
lemma frobNorm_mul_rightT_frob (m k p : ℕ) (A E : ℕ → ℕ → ℝ) :
    frobNorm m p (fun i j ↦ ∑ l ∈ range k, A i l * E j l) ≤
      frobNorm m k A * frobNorm p k E := by
  rw [mul_comm]
  exact frobNorm_mul_rightT_le A (opNormLe_of_frobNorm_le (frobNorm_nonneg p k E) le_rfl)

/-- Executable fixed-point mode matrix contraction matching `mode` in `rotate.cpp`:
first `temp[i, j] = roundFixed B (∑_{l < 160} L_int[i, l] * C_int[l, j])`, then on the upper
triangle `i + j < N`, `result[i, j] = roundFixed B (∑_{l < 160} temp[i, l] * R_int[j, l])`
(and `0` for `i + j ≥ N`). -/
def dyadicMode (B : ℤ) (N : ℕ) (L_int C_int R_int : ℕ → ℕ → ℤ) (i j : ℕ) : ℤ :=
  if i + j < N then
    roundFixed B (∑ l ∈ range 160,
      roundFixed B (∑ p ∈ range 160, L_int i p * C_int p l) * R_int j l)
  else 0

/-- Exact real upper-triangular mode contraction `(L_true * C_true * R_true^T)_{i, j}` on
`i + j < N` (and `0` for `i + j ≥ N`). -/
def exactMode (N : ℕ) (L_true C_true R_true : ℕ → ℕ → ℝ) (i j : ℕ) : ℝ :=
  if i + j < N then
    ∑ l ∈ range 160, (∑ p ∈ range 160, L_true i p * C_true p l) * R_true j l
  else 0

/-- **Per-mode Frobenius error theorem** (`prism §5`, `check.py` `check_errors`):
for Bessel-contractive radial bin matrices `L_true, R_true` (`OpNormLe N 160 _ 1`, row `ℓ¹ ≤ 1`)
enclosed within `1 / B` by `L_int, R_int`, and a cell mode matrix `C_true` (`|C_true p q| ≤ 1`)
enclosed within `1 / B` by `C_int`, if `N * 160 ≤ L_err ^ 2` and
`L_err * 160 + 2 * 160 + L_err ≤ B`, then `dyadicMode / B` differs from `exactMode` in Frobenius
norm by at most `(L_err * 160 + 2 * 160 + L_err + 161 * L_err + N) / B`. -/
theorem frobNorm_dyadicMode_sub_le {B H : ℤ} (hH : 0 < H) (hB : B = 2 * H)
    {N L_err : ℕ} (hNL : N * 160 ≤ L_err ^ 2)
    (hB_large : ((L_err * 160 + 2 * 160 + L_err : ℕ) : ℝ) ≤ (B : ℝ))
    {L_true C_true R_true : ℕ → ℕ → ℝ} {L_int C_int R_int : ℕ → ℕ → ℤ}
    (hLop : OpNormLe N 160 L_true 1) (hRop : OpNormLe N 160 R_true 1)
    (hLrow : ∀ i < N, ∑ p ∈ range 160, |L_true i p| ≤ 1)
    (hRrow : ∀ j < N, ∑ l ∈ range 160, |R_true j l| ≤ 1)
    (hC1 : ∀ p < 160, ∀ l < 160, |C_true p l| ≤ 1)
    (hL_enc : ∀ i < N, ∀ p < 160, |((L_int i p : ℤ) : ℝ) / (B : ℝ) - L_true i p| ≤ 1 / (B : ℝ))
    (hR_enc : ∀ j < N, ∀ l < 160, |((R_int j l : ℤ) : ℝ) / (B : ℝ) - R_true j l| ≤ 1 / (B : ℝ))
    (hC_enc : ∀ p < 160, ∀ l < 160, |((C_int p l : ℤ) : ℝ) / (B : ℝ) - C_true p l| ≤ 1 / (B : ℝ)) :
    frobNorm N N (fun i j ↦
        ((dyadicMode B N L_int C_int R_int i j : ℤ) : ℝ) / (B : ℝ) -
          exactMode N L_true C_true R_true i j) ≤
      ((L_err * 160 + 2 * 160 + L_err + 161 * L_err + N : ℕ) : ℝ) / (B : ℝ) := by
  have hBp : 0 < B := by omega
  have hBR : (0 : ℝ) < (B : ℝ) := Int.cast_pos.2 hBp
  have hBinv0 : (0 : ℝ) ≤ 1 / (B : ℝ) := by positivity
  have hsqrt_NL : √((N * 160 : ℕ) : ℝ) ≤ (L_err : ℝ) := by
    rw [Real.sqrt_le_left (Nat.cast_nonneg _)]
    exact_mod_cast hNL
  let L_hat : ℕ → ℕ → ℝ := fun i p ↦ ((L_int i p : ℤ) : ℝ) / (B : ℝ)
  let C_hat : ℕ → ℕ → ℝ := fun p l ↦ ((C_int p l : ℤ) : ℝ) / (B : ℝ)
  let R_hat : ℕ → ℕ → ℝ := fun j l ↦ ((R_int j l : ℤ) : ℝ) / (B : ℝ)
  have hL_err : frobNorm N 160 (fun i p ↦ L_hat i p - L_true i p) ≤ (L_err : ℝ) / (B : ℝ) := by
    refine (frobNorm_entry_bound hBinv0 hL_enc).trans ?_
    rw [one_div_mul_eq_div]
    exact div_le_div_of_nonneg_right hsqrt_NL hBR.le
  have hR_err : frobNorm N 160 (fun j l ↦ R_hat j l - R_true j l) ≤ (L_err : ℝ) / (B : ℝ) := by
    refine (frobNorm_entry_bound hBinv0 hR_enc).trans ?_
    rw [one_div_mul_eq_div]
    exact div_le_div_of_nonneg_right hsqrt_NL hBR.le
  have hsqrt_160 : √((160 * 160 : ℕ) : ℝ) = 160 := by
    rw [show ((160 * 160 : ℕ) : ℝ) = (160 : ℝ) ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]
  have hC_frob : frobNorm 160 160 C_true ≤ 160 :=
    (frobNorm_entry_bound zero_le_one hC1).trans_eq (by rw [one_mul, hsqrt_160])
  have hC_err : frobNorm 160 160 (fun p l ↦ C_hat p l - C_true p l) ≤ 160 / (B : ℝ) :=
    (frobNorm_entry_bound hBinv0 hC_enc).trans_eq (by rw [hsqrt_160, one_div_mul_eq_div])
  have hL_err_le_B : (L_err : ℝ) ≤ (B : ℝ) := by
    have : (L_err : ℝ) ≤ ((L_err * 160 + 2 * 160 + L_err : ℕ) : ℝ) := by
      push_cast; linarith
    exact this.trans hB_large
  have hLhat_op : OpNormLe N 160 L_hat 2 := by
    have heq : L_hat = fun i p ↦ L_true i p + (L_hat i p - L_true i p) := by
      funext i p; ring
    rw [heq]
    have h1 := opNormLe_add hLop
      (opNormLe_of_frobNorm_le (div_nonneg (Nat.cast_nonneg _) hBR.le) hL_err)
    refine opNormLe_mono h1 ?_
    have : (L_err : ℝ) / (B : ℝ) ≤ 1 := (div_le_one hBR).2 hL_err_le_B
    linarith
  -- Step 1: First product `temp` (`N × 160`)
  let T_exact : ℕ → ℕ → ℝ := fun i l ↦ ∑ p ∈ range 160, L_true i p * C_true p l
  let T_dyad : ℕ → ℕ → ℝ := fun i l ↦ ∑ p ∈ range 160, L_hat i p * C_hat p l
  let temp_int : ℕ → ℕ → ℤ := fun i l ↦ roundFixed B (∑ p ∈ range 160, L_int i p * C_int p l)
  let T_comp : ℕ → ℕ → ℝ := fun i l ↦ ((temp_int i l : ℤ) : ℝ) / (B : ℝ)
  have hTexact_1 : ∀ i < N, ∀ l < 160, |T_exact i l| ≤ 1 := fun i hi l hl ↦ by
    calc |∑ p ∈ range 160, L_true i p * C_true p l|
        ≤ ∑ p ∈ range 160, |L_true i p * C_true p l| := abs_sum_le_sum_abs _ _
      _ = ∑ p ∈ range 160, |L_true i p| * |C_true p l| :=
          sum_congr rfl fun _ _ ↦ abs_mul _ _
      _ ≤ ∑ p ∈ range 160, |L_true i p| * 1 :=
          sum_le_sum fun p hp ↦ mul_le_mul_of_nonneg_left
            (hC1 p (mem_range.1 hp) l hl) (abs_nonneg _)
      _ ≤ 1 := by simpa only [mul_one] using hLrow i hi
  have hTexact_frob : frobNorm N 160 T_exact ≤ 160 := by
    simpa only [one_mul] using (frobNorm_mul_left_le hLop C_true).trans (mul_le_mul_of_nonneg_left
      hC_frob zero_le_one)
  have hTdyad_err : frobNorm N 160 (fun i l ↦ T_dyad i l - T_exact i l) ≤
      ((L_err * 160 + 2 * 160 : ℕ) : ℝ) / (B : ℝ) := by
    have hsplit : (fun i l ↦ T_dyad i l - T_exact i l) =
        fun i l ↦ (∑ p ∈ range 160, (L_hat i p - L_true i p) * C_true p l) +
          (∑ p ∈ range 160, L_hat i p * (C_hat p l - C_true p l)) := by
      funext i l; dsimp only [T_dyad, T_exact]
      rw [← sum_sub_distrib, ← sum_add_distrib]
      exact sum_congr rfl fun p _ ↦ by ring
    rw [hsplit]
    have hb1 : frobNorm N 160 (fun i l ↦ ∑ p ∈ range 160, (L_hat i p - L_true i p) * C_true p l) ≤
        ((L_err : ℝ) / (B : ℝ)) * 160 := by
      have hC_T_frob : frobNorm 160 160 (fun l p ↦ C_true p l) ≤ 160 :=
        (frobNorm_entry_bound zero_le_one fun l hl p hp ↦ hC1 p hp l hl).trans_eq
          (by rw [one_mul, hsqrt_160])
      have := frobNorm_mul_rightT_frob N 160 160 (fun i p ↦ L_hat i p - L_true i p)
        (fun l p ↦ C_true p l)
      exact this.trans (mul_le_mul hL_err hC_T_frob (frobNorm_nonneg ..)
        (div_nonneg (Nat.cast_nonneg _) hBR.le))
    have hb2 : frobNorm N 160 (fun i l ↦ ∑ p ∈ range 160, L_hat i p * (C_hat p l - C_true p l)) ≤
        2 * (160 / (B : ℝ)) :=
      (frobNorm_mul_left_le hLhat_op _).trans (mul_le_mul_of_nonneg_left hC_err (by norm_num))
    refine (frobNorm_add_le N 160 _ _).trans ((add_le_add hb1 hb2).trans_eq ?_)
    push_cast; ring
  have hTcomp_pt : ∀ i < N, ∀ l < 160,
      |T_comp i l - T_exact i l| ≤ |T_dyad i l - T_exact i l| + 1 / (2 * (B : ℝ)) := by
    intro i hi l hl
    have hcast : (((∑ p ∈ range 160, L_int i p * C_int p l : ℤ) : ℝ) / ((B : ℝ) ^ 2)) =
        T_dyad i l := by
      dsimp only [T_dyad, L_hat, C_hat]
      rw [Int.cast_sum, sum_div]
      refine sum_congr rfl fun p _ ↦ ?_
      rw [Int.cast_mul]; ring
    have h1 := abs_roundFixed_sub_target_le hH hB (∑ p ∈ range 160, L_int i p * C_int p l)
      (abs_le.1 (hTexact_1 i hi l hl)).1 (abs_le.1 (hTexact_1 i hi l hl)).2
    rwa [hcast] at h1
  have hTcomp_err : frobNorm N 160 (fun i l ↦ T_comp i l - T_exact i l) ≤
      ((L_err * 160 + 2 * 160 + L_err : ℕ) : ℝ) / (B : ℝ) := by
    let E1 : ℕ → ℕ → ℝ := fun i l ↦ |T_dyad i l - T_exact i l|
    let E2 : ℕ → ℕ → ℝ := fun _ _ ↦ 1 / (2 * (B : ℝ))
    have hpt : frobNorm N 160 (fun i l ↦ T_comp i l - T_exact i l) ≤
        frobNorm N 160 (fun i l ↦ E1 i l + E2 i l) :=
      frobNorm_pointwise_le fun i hi l hl ↦ by
        have hnn : 0 ≤ E1 i l + E2 i l := add_nonneg (abs_nonneg _) (by positivity)
        rw [abs_of_nonneg hnn]
        exact hTcomp_pt i hi l hl
    have hE1 : frobNorm N 160 E1 = frobNorm N 160 (fun i l ↦ T_dyad i l - T_exact i l) := by
      simp only [frobNorm, frobSq, E1, sq_abs]
    have hE2 : frobNorm N 160 E2 ≤ (L_err : ℝ) / (B : ℝ) := by
      have h0 := frobNorm_entry_bound (m := N) (n := 160) (c := 1 / (2 * (B : ℝ))) (by positivity)
        (A := E2) fun _ _ _ _ ↦ by
          simp only [E2, abs_of_pos (by positivity : 0 < 1 / (2 * (B : ℝ)))]; exact le_rfl
      refine h0.trans ?_
      calc 1 / (2 * (B : ℝ)) * √((N * 160 : ℕ) : ℝ)
          ≤ 1 / (2 * (B : ℝ)) * (L_err : ℝ) :=
            mul_le_mul_of_nonneg_left hsqrt_NL (by positivity)
        _ ≤ (L_err : ℝ) / (B : ℝ) := by
            have : (0 : ℝ) ≤ (L_err : ℝ) / (B : ℝ) := by positivity
            linarith [show 1 / (2 * (B : ℝ)) * (L_err : ℝ) = ((L_err : ℝ) / (B : ℝ)) / 2 by ring]
    refine hpt.trans ((frobNorm_add_le N 160 E1 E2).trans ?_)
    rw [hE1]
    refine (add_le_add hTdyad_err hE2).trans_eq ?_
    push_cast; ring
  have hTcomp_frob : frobNorm N 160 T_comp ≤ 161 := by
    have heq : T_comp = fun i l ↦ T_exact i l + (T_comp i l - T_exact i l) := by
      funext i l; ring
    rw [heq]
    refine (frobNorm_add_le N 160 _ _).trans ?_
    have ha1 : ((L_err * 160 + 2 * 160 + L_err : ℕ) : ℝ) / (B : ℝ) ≤ 1 :=
      (div_le_one hBR).2 hB_large
    linarith [hTexact_frob, hTcomp_err]
  -- Step 2: Second product on upper triangle `i + j < N`
  let M_exact_full : ℕ → ℕ → ℝ := fun i j ↦ ∑ l ∈ range 160, T_exact i l * R_true j l
  let M_dyad_full : ℕ → ℕ → ℝ := fun i j ↦ ∑ l ∈ range 160, T_comp i l * R_hat j l
  have hMexact_1 : ∀ i < N, ∀ j < N, |M_exact_full i j| ≤ 1 := fun i hi j hj ↦ by
    calc |∑ l ∈ range 160, T_exact i l * R_true j l|
        ≤ ∑ l ∈ range 160, |T_exact i l * R_true j l| := abs_sum_le_sum_abs _ _
      _ = ∑ l ∈ range 160, |T_exact i l| * |R_true j l| :=
          sum_congr rfl fun _ _ ↦ abs_mul _ _
      _ ≤ ∑ l ∈ range 160, 1 * |R_true j l| :=
          sum_le_sum fun l hl ↦ mul_le_mul_of_nonneg_right
            (hTexact_1 i hi l (mem_range.1 hl)) (abs_nonneg _)
      _ ≤ 1 := by simpa only [one_mul] using hRrow j hj
  have hMdyad_err : frobNorm N N (fun i j ↦ M_dyad_full i j - M_exact_full i j) ≤
      ((L_err * 160 + 2 * 160 + L_err + 161 * L_err : ℕ) : ℝ) / (B : ℝ) := by
    have hsplit : (fun i j ↦ M_dyad_full i j - M_exact_full i j) =
        fun i j ↦ (∑ l ∈ range 160, (T_comp i l - T_exact i l) * R_true j l) +
          (∑ l ∈ range 160, T_comp i l * (R_hat j l - R_true j l)) := by
      funext i j; dsimp only [M_dyad_full, M_exact_full]
      rw [← sum_sub_distrib, ← sum_add_distrib]
      exact sum_congr rfl fun l _ ↦ by ring
    rw [hsplit]
    have hb1 : frobNorm N N (fun i j ↦ ∑ l ∈ range 160, (T_comp i l - T_exact i l) * R_true j l) ≤
        ((L_err * 160 + 2 * 160 + L_err : ℕ) : ℝ) / (B : ℝ) := by
      simpa only [one_mul] using (frobNorm_mul_rightT_le _ hRop).trans
        (mul_le_mul_of_nonneg_left hTcomp_err zero_le_one)
    have hb2 : frobNorm N N (fun i j ↦ ∑ l ∈ range 160, T_comp i l * (R_hat j l - R_true j l)) ≤
        161 * ((L_err : ℝ) / (B : ℝ)) :=
      (frobNorm_mul_rightT_frob N 160 N T_comp (fun j l ↦ R_hat j l - R_true j l)).trans
        (mul_le_mul hTcomp_frob hR_err (frobNorm_nonneg ..) (by norm_num))
    refine (frobNorm_add_le N N _ _).trans ((add_le_add hb1 hb2).trans_eq ?_)
    push_cast; ring
  -- Mask to `i + j < N` and add final rounding `≤ N / (2 B) ≤ N / B`
  let E_mid : ℕ → ℕ → ℝ := fun i j ↦ |M_dyad_full i j - M_exact_full i j|
  let E_rnd : ℕ → ℕ → ℝ := fun _ _ ↦ 1 / (2 * (B : ℝ))
  have hpt2 : frobNorm N N (fun i j ↦
      ((dyadicMode B N L_int C_int R_int i j : ℤ) : ℝ) / (B : ℝ) -
        exactMode N L_true C_true R_true i j) ≤
      frobNorm N N (fun i j ↦ E_mid i j + E_rnd i j) := by
    refine frobNorm_pointwise_le fun i hi j hj ↦ ?_
    have hnn : 0 ≤ E_mid i j + E_rnd i j := add_nonneg (abs_nonneg _) (by positivity)
    rw [abs_of_nonneg hnn]
    unfold dyadicMode exactMode
    split_ifs with hij
    · have hcast : (((∑ l ∈ range 160, temp_int i l * R_int j l : ℤ) : ℝ) / ((B : ℝ) ^ 2)) =
          M_dyad_full i j := by
        dsimp only [M_dyad_full, T_comp, R_hat]
        rw [Int.cast_sum, sum_div]
        refine sum_congr rfl fun l _ ↦ ?_
        rw [Int.cast_mul]; ring
      have h1 := abs_roundFixed_sub_target_le hH hB (∑ l ∈ range 160, temp_int i l * R_int j l)
        (abs_le.1 (hMexact_1 i hi j hj)).1 (abs_le.1 (hMexact_1 i hi j hj)).2
      rwa [hcast] at h1
    · simp only [Int.cast_zero, zero_div, sub_zero, abs_zero]
      exact hnn
  have hEmid : frobNorm N N E_mid =
      frobNorm N N (fun i j ↦ M_dyad_full i j - M_exact_full i j) := by
    simp only [frobNorm, frobSq, E_mid, sq_abs]
  have hsqrt_NN : √((N * N : ℕ) : ℝ) = (N : ℝ) := by
    rw [Nat.cast_mul, ← sq, Real.sqrt_sq (Nat.cast_nonneg N)]
  have hErnd : frobNorm N N E_rnd ≤ (N : ℝ) / (B : ℝ) := by
    have h0 := frobNorm_entry_bound (m := N) (n := N) (c := 1 / (2 * (B : ℝ))) (by positivity)
      (A := E_rnd) fun _ _ _ _ ↦ by
        simp only [E_rnd, abs_of_pos (by positivity : 0 < 1 / (2 * (B : ℝ)))]; exact le_rfl
    refine h0.trans ?_
    rw [hsqrt_NN]
    have : (0 : ℝ) ≤ (N : ℝ) / (B : ℝ) := by positivity
    linarith [show 1 / (2 * (B : ℝ)) * (N : ℝ) = ((N : ℝ) / (B : ℝ)) / 2 by ring]
  refine hpt2.trans ((frobNorm_add_le N N E_mid E_rnd).trans ?_)
  rw [hEmid]
  refine (add_le_add hMdyad_err hErnd).trans_eq ?_
  push_cast; ring

/-! ### 2. Symmetric-power matrices `uSym`, particle splitting, and `d_n ≤ 18 (n + 1)²` -/

/-- Generating polynomial `(ct X - st)^a (st X + ct)^b` for `bCoeff ct (-st) st ct a b`. -/
def bPoly (ct st : ℝ) (a b : ℕ) : ℝ[X] :=
  (C ct * X - C st) ^ a * (C st * X + C ct) ^ b

lemma coeff_bPoly_eq_bCoeff (ct st : ℝ) :
    ∀ a b j, (bPoly ct st a b).coeff j = bCoeff ct (-st) st ct a b j
  | 0, 0, j => by
    unfold bPoly bCoeff
    simp only [pow_zero, one_mul, coeff_one]
  | 0, b + 1, j => by
    have hstep : bPoly ct st 0 (b + 1) = C st * (X * bPoly ct st 0 b) + C ct * bPoly ct st 0 b := by
      unfold bPoly; rw [pow_zero, one_mul, one_mul, pow_succ']; ring
    cases j with
    | zero =>
      rw [hstep, coeff_add, coeff_C_mul, coeff_X_mul_zero, coeff_C_mul, bCoeff]
      simp [coeff_bPoly_eq_bCoeff ct st 0 b 0]
    | succ j =>
      rw [hstep, coeff_add, coeff_C_mul, coeff_X_mul, coeff_C_mul, bCoeff]
      simp [coeff_bPoly_eq_bCoeff ct st 0 b j, coeff_bPoly_eq_bCoeff ct st 0 b (j + 1)]
  | a + 1, b, j => by
    have hstep : bPoly ct st (a + 1) b =
        C ct * (X * bPoly ct st a b) + C (-st) * bPoly ct st a b := by
      unfold bPoly; rw [pow_succ', map_neg]; ring
    cases j with
    | zero =>
      rw [hstep, coeff_add, coeff_C_mul, coeff_X_mul_zero, coeff_C_mul, bCoeff]
      simp [coeff_bPoly_eq_bCoeff ct st a b 0]
    | succ j =>
      rw [hstep, coeff_add, coeff_C_mul, coeff_X_mul, coeff_C_mul, bCoeff]
      simp [coeff_bPoly_eq_bCoeff ct st a b j, coeff_bPoly_eq_bCoeff ct st a b (j + 1)]

/-- Polynomial identity
`∑_{i=0}^n choose(n, i) Y^i [X^j](bPoly (n-i) i) = choose(n, j) bPoly (n-j) j`
encoding symmetry of `(i, j) ↦ choose(n, i) bCoeff ct (-st) st ct (n - i) i j`. -/
lemma choose_mul_bCoeff_symm (ct st : ℝ) (n i j : ℕ) (hi : i ≤ n) (hj : j ≤ n) :
    (n.choose i : ℝ) * bCoeff ct (-st) st ct (n - i) i j =
      (n.choose j : ℝ) * bCoeff ct (-st) st ct (n - j) j i := by
  -- Evaluate the bivariate polynomial `(s u x + c x + c u - s)^n` at arbitrary `u : ℝ` via `ℝ[X]`
  have hpoly : ∑ k ∈ range (n + 1),
      monomial k ((n.choose k : ℝ) * (bPoly ct st (n - k) k).coeff j) =
      C (n.choose j : ℝ) * bPoly ct st (n - j) j := by
    apply Polynomial.funext
    intro u
    rw [eval_finsetSum]
    simp only [eval_monomial]
    have hlhs : ∑ k ∈ range (n + 1),
        (n.choose k : ℝ) * (bPoly ct st (n - k) k).coeff j * u ^ k =
        (∑ k ∈ range (n + 1), C ((n.choose k : ℝ) * u ^ k) * bPoly ct st (n - k) k).coeff j := by
      rw [finsetSum_coeff]
      refine sum_congr rfl fun k _ ↦ ?_
      rw [coeff_C_mul]; ring
    rw [hlhs]
    have hbinom : ∑ k ∈ range (n + 1), C ((n.choose k : ℝ) * u ^ k) * bPoly ct st (n - k) k =
        (C (ct + u * st) * X + C (u * ct - st)) ^ n := by
      have hcomm : Commute (C u * (C st * X + C ct)) (C ct * X - C st) := Commute.all _ _
      rw [show C (ct + u * st) * X + C (u * ct - st) =
        C u * (C st * X + C ct) + (C ct * X - C st) by simp only [map_add, map_sub, map_mul]; ring]
      rw [hcomm.add_pow]
      refine sum_congr rfl fun k hk ↦ ?_
      unfold bPoly
      rw [mul_pow, ← C_pow, ← map_natCast C (n.choose k), map_mul]
      ring
    rw [hbinom]
    have hcomm2 : Commute (C (ct + u * st) * X) (C (u * ct - st)) := Commute.all _ _
    rw [hcomm2.add_pow, finsetSum_coeff]
    have hterm : ∀ m ∈ range (n + 1),
        ((C (ct + u * st) * X) ^ m * C (u * ct - st) ^ (n - m) *
          (n.choose m : ℝ[X])).coeff j =
        if m = j then (n.choose j : ℝ) * (ct + u * st) ^ j * (u * ct - st) ^ (n - j) else 0 := by
      intro m _
      rw [mul_pow, ← C_pow, ← C_pow, ← map_natCast C (n.choose m)]
      have heq : C ((ct + u * st) ^ m) * X ^ m * C ((u * ct - st) ^ (n - m)) *
          C (n.choose m : ℝ) =
          monomial m ((n.choose m : ℝ) * (ct + u * st) ^ m * (u * ct - st) ^ (n - m)) := by
        rw [← C_mul_X_pow_eq_monomial]; simp only [map_mul]; ring
      rw [heq, coeff_monomial, Finsupp.single_apply]
      split_ifs with hmj
      · subst hmj; rfl
      · rfl
    rw [sum_congr rfl hterm, sum_ite_eq' (range (n + 1)) j]
    rw [ite_eq_left (mem_range.2 (Nat.lt_succ_of_le hj))]
    unfold bPoly
    simp only [eval_mul, eval_pow, eval_add, eval_sub, eval_C, eval_X]
    ring
  have hc := congrArg (fun P : ℝ[X] ↦ P.coeff i) hpoly
  rw [finsetSum_coeff] at hc
  simp only [coeff_monomial, Finsupp.single_apply, coeff_C_mul] at hc
  rw [sum_ite_eq' (range (n + 1)) i, ite_eq_left (mem_range.2 (Nat.lt_succ_of_le hi)),
    coeff_bPoly_eq_bCoeff, coeff_bPoly_eq_bCoeff] at hc
  exact hc

/-- Orthonormal symmetric-power matrix `U_n = Sym^n((-st, ct; ct, st))` on `{0, …, n}²`. -/
def uSym (ct st : ℝ) (n i j : ℕ) : ℝ :=
  if i ≤ n ∧ j ≤ n then
    √((n.choose i : ℝ) / (n.choose j : ℝ)) * bCoeff ct (-st) st ct (n - i) i j
  else 0

lemma uSym_symm (ct st : ℝ) (n i j : ℕ) : uSym ct st n i j = uSym ct st n j i := by
  unfold uSym
  by_cases hij : i ≤ n ∧ j ≤ n
  · obtain ⟨hi, hj⟩ := hij
    rw [ite_eq_left ⟨hi, hj⟩, ite_eq_left ⟨hj, hi⟩]
    have hci_pos : (0 : ℝ) < (n.choose i : ℝ) := Nat.cast_pos.2 (Nat.choose_pos hi)
    have hcj_pos : (0 : ℝ) < (n.choose j : ℝ) := Nat.cast_pos.2 (Nat.choose_pos hj)
    have hsym := choose_mul_bCoeff_symm ct st n i j hi hj
    rw [Real.sqrt_div hci_pos.le, Real.sqrt_div hcj_pos.le]
    have hsi : √(n.choose i : ℝ) ≠ 0 := (Real.sqrt_pos.2 hci_pos).ne'
    have hsj : √(n.choose j : ℝ) ≠ 0 := (Real.sqrt_pos.2 hcj_pos).ne'
    rw [div_mul_eq_mul_div, div_mul_eq_mul_div, div_eq_div_iff hsj hsi]
    calc √(n.choose i : ℝ) * bCoeff ct (-st) st ct (n - i) i j * √(n.choose i : ℝ)
        = (√(n.choose i : ℝ) * √(n.choose i : ℝ)) * bCoeff ct (-st) st ct (n - i) i j := by ring
      _ = (n.choose j : ℝ) * bCoeff ct (-st) st ct (n - j) j i := by
          rw [Real.mul_self_sqrt hci_pos.le, hsym]
      _ = (√(n.choose j : ℝ) * √(n.choose j : ℝ)) * bCoeff ct (-st) st ct (n - j) j i := by
          rw [Real.mul_self_sqrt hcj_pos.le]
      _ = √(n.choose j : ℝ) * bCoeff ct (-st) st ct (n - j) j i * √(n.choose j : ℝ) := by ring
  · have hji : ¬(j ≤ n ∧ i ≤ n) := fun ⟨h1, h2⟩ ↦ hij ⟨h2, h1⟩
    rw [ite_eq_right hij, ite_eq_right hji]

lemma homSum_bCoeff (u0 u1 v0 v1 β α : ℝ) :
    ∀ a b : ℕ,
      ∑ j ∈ range (a + b + 1), bCoeff u0 u1 v0 v1 a b j * β ^ j * α ^ (a + b - j) =
        (u0 * β + u1 * α) ^ a * (v0 * β + v1 * α) ^ b
  | 0, 0 => by simp [bCoeff]
  | 0, b + 1 => by
    have ih := homSum_bCoeff u0 u1 v0 v1 β α 0 b
    simp only [zero_add, pow_zero, one_mul] at ih ⊢
    have hsplit : ∑ j ∈ range (b + 1 + 1),
        bCoeff u0 u1 v0 v1 0 (b + 1) j * β ^ j * α ^ (b + 1 - j) =
        (∑ j ∈ range (b + 1 + 1),
          v0 * (if j = 0 then 0 else bCoeff u0 u1 v0 v1 0 b (j - 1)) *
            β ^ j * α ^ (b + 1 - j)) +
        (∑ j ∈ range (b + 1 + 1),
          v1 * bCoeff u0 u1 v0 v1 0 b j * β ^ j * α ^ (b + 1 - j)) := by
      rw [← sum_add_distrib]
      exact sum_congr rfl fun j _ ↦ by rw [bCoeff]; ring
    rw [hsplit]
    have hs1 : ∑ j ∈ range (b + 1 + 1),
        v0 * (if j = 0 then 0 else bCoeff u0 u1 v0 v1 0 b (j - 1)) *
          β ^ j * α ^ (b + 1 - j) =
        (v0 * β) * ∑ j ∈ range (b + 1), bCoeff u0 u1 v0 v1 0 b j * β ^ j * α ^ (b - j) := by
      rw [sum_range_succ' _ (b + 1)]
      simp only [↓reduceIte, mul_zero, zero_mul, add_zero, Nat.add_eq_zero_iff, one_ne_zero,
        and_false, Nat.succ_sub_succ_eq_sub, Nat.sub_zero, mul_sum]
      exact sum_congr rfl fun j _ ↦ by rw [pow_succ]; ring
    have hs2 : ∑ j ∈ range (b + 1 + 1),
        v1 * bCoeff u0 u1 v0 v1 0 b j * β ^ j * α ^ (b + 1 - j) =
        (v1 * α) * ∑ j ∈ range (b + 1), bCoeff u0 u1 v0 v1 0 b j * β ^ j * α ^ (b - j) := by
      rw [sum_range_succ _ (b + 1),
        bCoeff_eq_zero_of_gt u0 u1 v0 v1 0 b (b + 1) (by omega),
        mul_zero, zero_mul, zero_mul, add_zero, mul_sum]
      refine sum_congr rfl fun j hj ↦ ?_
      have hjb : j ≤ b := Nat.lt_succ_iff.1 (mem_range.1 hj)
      rw [show b + 1 - j = (b - j) + 1 by omega, pow_succ]; ring
    rw [hs1, hs2, ih, pow_succ']; ring
  | a + 1, b => by
    have ih := homSum_bCoeff u0 u1 v0 v1 β α a b
    have hsplit : ∑ j ∈ range (a + 1 + b + 1),
        bCoeff u0 u1 v0 v1 (a + 1) b j * β ^ j * α ^ (a + 1 + b - j) =
        (∑ j ∈ range (a + b + 1 + 1),
          u0 * (if j = 0 then 0 else bCoeff u0 u1 v0 v1 a b (j - 1)) *
            β ^ j * α ^ (a + b + 1 - j)) +
        (∑ j ∈ range (a + b + 1 + 1),
          u1 * bCoeff u0 u1 v0 v1 a b j * β ^ j * α ^ (a + b + 1 - j)) := by
      rw [show a + 1 + b = a + b + 1 by omega, ← sum_add_distrib]
      exact sum_congr rfl fun j _ ↦ by
        rw [show a + b + 1 = a + 1 + b by omega, bCoeff]; ring
    rw [hsplit]
    have hs1 : ∑ j ∈ range (a + b + 1 + 1),
        u0 * (if j = 0 then 0 else bCoeff u0 u1 v0 v1 a b (j - 1)) *
          β ^ j * α ^ (a + b + 1 - j) =
        (u0 * β) * ∑ j ∈ range (a + b + 1), bCoeff u0 u1 v0 v1 a b j * β ^ j * α ^ (a + b - j) := by
      rw [sum_range_succ' _ (a + b + 1)]
      simp only [↓reduceIte, mul_zero, zero_mul, add_zero, Nat.add_eq_zero_iff, one_ne_zero,
        and_false, Nat.succ_sub_succ_eq_sub, Nat.sub_zero, mul_sum]
      exact sum_congr rfl fun j _ ↦ by rw [pow_succ]; ring
    have hs2 : ∑ j ∈ range (a + b + 1 + 1),
        u1 * bCoeff u0 u1 v0 v1 a b j * β ^ j * α ^ (a + b + 1 - j) =
        (u1 * α) * ∑ j ∈ range (a + b + 1), bCoeff u0 u1 v0 v1 a b j * β ^ j * α ^ (a + b - j) := by
      rw [sum_range_succ _ (a + b + 1),
        bCoeff_eq_zero_of_gt u0 u1 v0 v1 a b (a + b + 1) (by omega),
        mul_zero, zero_mul, zero_mul, add_zero, mul_sum]
      refine sum_congr rfl fun j hj ↦ ?_
      have hjab : j ≤ a + b := Nat.lt_succ_iff.1 (mem_range.1 hj)
      rw [show a + b + 1 - j = (a + b - j) + 1 by omega, pow_succ]; ring
    rw [hs1, hs2, ih, pow_succ']; ring

/-- Row orthogonality `∑_{j=0}^n U_n(i, j) U_n(i', j) = δ_{i, i'}` when `ct² + st² = 1`. -/
theorem sum_uSym_mul_uSym {ct st : ℝ} (hcs : ct ^ 2 + st ^ 2 = 1)
    (n : ℕ) {i i' : ℕ} (hi : i ≤ n) (hi' : i' ≤ n) :
    ∑ j ∈ range (n + 1), uSym ct st n i j * uSym ct st n i' j = if i = i' then 1 else 0 := by
  have hpoly : ∑ j ∈ range (n + 1),
      C (bCoeff ct (-st) st ct (n - i) i j) * bPoly ct st (n - j) j =
      monomial i 1 := by
    apply Polynomial.funext
    intro u
    rw [eval_finsetSum, eval_monomial, one_mul]
    have hterm : ∀ j ∈ range (n + 1),
        (C (bCoeff ct (-st) st ct (n - i) i j) * bPoly ct st (n - j) j).eval u =
        bCoeff ct (-st) st ct (n - i) i j *
          (st * u + ct) ^ j * (ct * u - st) ^ (n - j) := by
      intro j _
      unfold bPoly
      simp only [eval_mul, eval_pow, eval_add, eval_sub, eval_C, eval_X]
      ring
    rw [sum_congr rfl hterm]
    have hhom := homSum_bCoeff ct (-st) st ct (st * u + ct) (ct * u - st) (n - i) i
    rw [Nat.sub_add_cancel hi] at hhom
    rw [hhom]
    have h1 : ct * (st * u + ct) + -st * (ct * u - st) = 1 := by linear_combination hcs
    have h2 : st * (st * u + ct) + ct * (ct * u - st) = u := by linear_combination u * hcs
    rw [h1, h2, one_pow, one_mul]
  have hc := congrArg (fun P : ℝ[X] ↦ P.coeff i') hpoly
  rw [finsetSum_coeff, coeff_monomial, Finsupp.single_apply] at hc
  simp only [coeff_C_mul, coeff_bPoly_eq_bCoeff] at hc
  have hci_pos : (0 : ℝ) < (n.choose i : ℝ) := Nat.cast_pos.2 (Nat.choose_pos hi)
  have hci'_pos : (0 : ℝ) < (n.choose i' : ℝ) := Nat.cast_pos.2 (Nat.choose_pos hi')
  have hsum_eq : ∑ j ∈ range (n + 1), uSym ct st n i j * uSym ct st n i' j =
      √((n.choose i : ℝ) / (n.choose i' : ℝ)) *
        ∑ j ∈ range (n + 1),
          bCoeff ct (-st) st ct (n - i) i j * bCoeff ct (-st) st ct (n - j) j i' := by
    rw [mul_sum]
    refine sum_congr rfl fun j hj ↦ ?_
    have hjn : j ≤ n := Nat.lt_succ_iff.1 (mem_range.1 hj)
    have hcj_pos : (0 : ℝ) < (n.choose j : ℝ) := Nat.cast_pos.2 (Nat.choose_pos hjn)
    unfold uSym
    rw [ite_eq_left ⟨hi, hjn⟩, ite_eq_left ⟨hi', hjn⟩]
    have hsym := choose_mul_bCoeff_symm ct st n i' j hi' hjn
    have hb_eq : bCoeff ct (-st) st ct (n - i') i' j =
        ((n.choose j : ℝ) / (n.choose i' : ℝ)) * bCoeff ct (-st) st ct (n - j) j i' := by
      rw [div_mul_eq_mul_div, eq_div_iff hci'_pos.ne']
      linarith
    rw [hb_eq, Real.sqrt_div hci_pos.le, Real.sqrt_div hci'_pos.le, Real.sqrt_div hci_pos.le]
    have hsj_ne : √(n.choose j : ℝ) ≠ 0 := (Real.sqrt_pos.2 hcj_pos).ne'
    have hsi'_ne : √(n.choose i' : ℝ) ≠ 0 := (Real.sqrt_pos.2 hci'_pos).ne'
    have hsc : (√(n.choose i : ℝ) / √(n.choose j : ℝ)) *
        (√(n.choose i' : ℝ) / √(n.choose j : ℝ)) *
        ((n.choose j : ℝ) / (n.choose i' : ℝ)) =
        √(n.choose i : ℝ) / √(n.choose i' : ℝ) := by
      have hsj2 : √(n.choose j : ℝ) ^ 2 = (n.choose j : ℝ) := Real.sq_sqrt hcj_pos.le
      have hsi'2 : √(n.choose i' : ℝ) ^ 2 = (n.choose i' : ℝ) := Real.sq_sqrt hci'_pos.le
      field_simp
      rw [hsj2, hsi'2]
      ring
    calc √(n.choose i : ℝ) / √(n.choose j : ℝ) * bCoeff ct (-st) st ct (n - i) i j *
            (√(n.choose i' : ℝ) / √(n.choose j : ℝ) *
              ((n.choose j : ℝ) / (n.choose i' : ℝ) * bCoeff ct (-st) st ct (n - j) j i'))
        = ((√(n.choose i : ℝ) / √(n.choose j : ℝ)) *
            (√(n.choose i' : ℝ) / √(n.choose j : ℝ)) *
            ((n.choose j : ℝ) / (n.choose i' : ℝ))) *
            (bCoeff ct (-st) st ct (n - i) i j * bCoeff ct (-st) st ct (n - j) j i') := by ring
      _ = _ := by rw [hsc]
  rw [hsum_eq, hc]
  split_ifs with hii'
  · subst hii'
    rw [div_self hci_pos.ne', Real.sqrt_one, mul_one]
  · rw [mul_zero]

lemma abs_uSym_le_one {ct st : ℝ} (hcs : ct ^ 2 + st ^ 2 = 1) (n i j : ℕ) :
    |uSym ct st n i j| ≤ 1 := by
  by_cases hij : i ≤ n ∧ j ≤ n
  · have hrow := sum_uSym_mul_uSym hcs n hij.1 hij.1
    rw [ite_eq_left rfl] at hrow
    have hsq : uSym ct st n i j ^ 2 ≤ 1 := by
      have hle := single_le_sum (f := fun k ↦ uSym ct st n i k * uSym ct st n i k)
        (fun k _ ↦ mul_self_nonneg _) (mem_range.2 (Nat.lt_succ_of_le hij.2))
      simpa only [sq] using hle.trans_eq hrow
    exact abs_le_one_iff_mul_self_le_one.2 (by simpa only [sq] using hsq)
  · unfold uSym; rw [ite_eq_right hij, abs_zero]; exact zero_le_one

/-- `uSym ct st n` is an `ℓ²` isometry (`OpNormLe (n + 1) (n + 1) (uSym ct st n) 1`). -/
theorem opNormLe_uSym {ct st : ℝ} (hcs : ct ^ 2 + st ^ 2 = 1) (n : ℕ) :
    OpNormLe (n + 1) (n + 1) (uSym ct st n) 1 := by
  refine ⟨zero_le_one, fun v ↦ ?_⟩
  rw [one_pow, one_mul]
  have hcol : ∀ k ∈ range (n + 1), ∀ l ∈ range (n + 1),
      ∑ i ∈ range (n + 1), uSym ct st n i k * uSym ct st n i l = if k = l then 1 else 0 := by
    intro k hk l hl
    have hkn : k ≤ n := Nat.lt_succ_iff.1 (mem_range.1 hk)
    have hln : l ≤ n := Nat.lt_succ_iff.1 (mem_range.1 hl)
    have := sum_uSym_mul_uSym hcs n hkn hln
    simpa only [uSym_symm ct st n _ k, uSym_symm ct st n _ l] using this
  have hexp : ∑ i ∈ range (n + 1), (∑ k ∈ range (n + 1), uSym ct st n i k * v k) ^ 2 =
      ∑ k ∈ range (n + 1), ∑ l ∈ range (n + 1),
        (v k * v l) * ∑ i ∈ range (n + 1), uSym ct st n i k * uSym ct st n i l := by
    calc ∑ i ∈ range (n + 1), (∑ k ∈ range (n + 1), uSym ct st n i k * v k) ^ 2
        = ∑ i ∈ range (n + 1), ∑ k ∈ range (n + 1), ∑ l ∈ range (n + 1),
            (v k * v l) * (uSym ct st n i k * uSym ct st n i l) := by
          refine sum_congr rfl fun i _ ↦ ?_
          rw [sq, sum_mul]
          refine sum_congr rfl fun k _ ↦ ?_
          rw [mul_sum]
          exact sum_congr rfl fun l _ ↦ by ring
      _ = ∑ k ∈ range (n + 1), ∑ i ∈ range (n + 1), ∑ l ∈ range (n + 1),
            (v k * v l) * (uSym ct st n i k * uSym ct st n i l) := sum_comm
      _ = _ := by
          refine sum_congr rfl fun k _ ↦ ?_
          rw [sum_comm]
          exact sum_congr rfl fun l _ ↦ (mul_sum ..).symm
  rw [hexp]
  refine le_of_eq ?_
  calc ∑ k ∈ range (n + 1), ∑ l ∈ range (n + 1),
          (v k * v l) * ∑ i ∈ range (n + 1), uSym ct st n i k * uSym ct st n i l
      = ∑ k ∈ range (n + 1), v k * v k := by
        refine sum_congr rfl fun k hk ↦ ?_
        have hinner : ∀ l ∈ range (n + 1),
            (v k * v l) * ∑ i ∈ range (n + 1), uSym ct st n i k * uSym ct st n i l =
            if k = l then v k * v k else 0 := fun l hl ↦ by
          rw [hcol k hk l hl]
          split_ifs with hkl
          · subst hkl; ring
          · ring
        rw [sum_congr rfl hinner, sum_ite_eq (range (n + 1)) k, ite_eq_left hk]
    _ = ∑ l ∈ range (n + 1), v l ^ 2 := sum_congr rfl fun _ _ ↦ (sq _).symm

/-- Particle-splitting amplitude `rSplit n k = √(k / n)` for `0 < n` and `k ≤ n` (`0` otherwise). -/
def rSplit (n k : ℕ) : ℝ :=
  if 0 < n ∧ k ≤ n then √((k : ℝ) / (n : ℝ)) else 0

lemma rSplit_nonneg (n k : ℕ) : 0 ≤ rSplit n k := by
  unfold rSplit; split_ifs <;> positivity

lemma rSplit_le_one (n k : ℕ) : rSplit n k ≤ 1 := by
  unfold rSplit
  split_ifs with h
  · rw [Real.sqrt_le_one]
    exact (div_le_one (Nat.cast_pos.2 h.1)).2 (Nat.cast_le.2 h.2)
  · exact zero_le_one

lemma rSplit_zero (n : ℕ) : rSplit n 0 = 0 := by
  unfold rSplit; simp

lemma rSplit_sq_add {n i : ℕ} (hn : 0 < n) (hi : i ≤ n) :
    rSplit n (n - i) ^ 2 + rSplit n i ^ 2 = 1 := by
  have hnR : (0 : ℝ) < (n : ℝ) := Nat.cast_pos.2 hn
  unfold rSplit
  rw [ite_eq_left ⟨hn, Nat.sub_le n i⟩, ite_eq_left ⟨hn, hi⟩,
    Real.sq_sqrt (by positivity), Real.sq_sqrt (by positivity), ← add_div,
    Nat.cast_sub hi]
  field_simp; ring

/-- Linear particle-splitting map `𝒯_n(D₀) = V_n^* (D₀ ⊗ U₁) V_n` sending an `n × n` matrix `D₀`
to an `(n + 1) × (n + 1)` matrix (`n ≥ 1`), matching `advance` in `rotate.cpp`. -/
def splitLin (ct st : ℝ) (n : ℕ) (D₀ : ℕ → ℕ → ℝ) (i j : ℕ) : ℝ :=
  if i ≤ n ∧ j ≤ n then
    let x_hi := if 0 < j ∧ i < n then D₀ i (j - 1) else 0
    let y_hi := if 0 < j ∧ 0 < i then D₀ (i - 1) (j - 1) else 0
    let x_lo := if j < n ∧ i < n then D₀ i j else 0
    let y_lo := if j < n ∧ 0 < i then D₀ (i - 1) j else 0
    rSplit n j * (rSplit n (n - i) * ct * x_hi + rSplit n i * st * y_hi) +
      rSplit n (n - j) * (-(rSplit n (n - i) * st) * x_lo + rSplit n i * ct * y_lo)
  else 0

/-- Exact particle-splitting recursion `uSym ct st n = splitLin ct st n (uSym ct st (n - 1))`
for `n ≥ 1`. -/
theorem uSym_particle_split (ct st : ℝ) {n : ℕ} (hn : 0 < n) (i j : ℕ) :
    uSym ct st n i j = splitLin ct st n (uSym ct st (n - 1)) i j := by
  by_cases hij : i ≤ n ∧ j ≤ n
  · obtain ⟨hi, hj⟩ := hij
    obtain ⟨m, rfl⟩ := Nat.exists_eq_succ_of_ne_zero hn.ne'
    have hm1 : m + 1 - 1 = m := rfl
    rw [hm1]
    -- Polynomial splitting `(m + 1) bPoly (m + 1 - i) i` into `(ct X - st)` and `(st X + ct)` terms
    have hpoly_split :
        ((m + 1 : ℕ) : ℝ) * bCoeff ct (-st) st ct (m + 1 - i) i j =
        (if i < m + 1 then
          ((m + 1 - i : ℕ) : ℝ) *
            (ct * (if 0 < j then bCoeff ct (-st) st ct (m - i) i (j - 1) else 0) -
              st * (if j < m + 1 then bCoeff ct (-st) st ct (m - i) i j else 0))
        else 0) +
        (if 0 < i then
          (i : ℝ) *
            (st * (if 0 < j then bCoeff ct (-st) st ct (m + 1 - i) (i - 1) (j - 1) else 0) +
              ct * (if j < m + 1 then bCoeff ct (-st) st ct (m + 1 - i) (i - 1) j else 0))
        else 0) := by
      have hp1 : (if i < m + 1 then
          ((m + 1 - i : ℕ) : ℝ) *
            (ct * (if 0 < j then bCoeff ct (-st) st ct (m - i) i (j - 1) else 0) -
              st * (if j < m + 1 then bCoeff ct (-st) st ct (m - i) i j else 0))
        else 0) = ((m + 1 - i : ℕ) : ℝ) * bCoeff ct (-st) st ct (m + 1 - i) i j := by
        by_cases hlt : i < m + 1
        · rw [ite_eq_left hlt]
          have hsub : m + 1 - i = (m - i) + 1 := by omega
          conv_rhs => rhs; rw [hsub, bCoeff]
          congr 1
          have hj1 : (if 0 < j then bCoeff ct (-st) st ct (m - i) i (j - 1) else 0) =
              (if j = 0 then 0 else bCoeff ct (-st) st ct (m - i) i (j - 1)) := by
            cases j <;> simp
          have hj2 : (if j < m + 1 then bCoeff ct (-st) st ct (m - i) i j else 0) =
              bCoeff ct (-st) st ct (m - i) i j := by
            split_ifs with hjm
            · rfl
            · symm; exact bCoeff_eq_zero_of_gt _ _ _ _ (m - i) i j (by omega)
          rw [hj1, hj2]; ring
        · have hi_eq : i = m + 1 := by omega
          subst hi_eq; simp
      have hp2 : (if 0 < i then
          (i : ℝ) *
            (st * (if 0 < j then bCoeff ct (-st) st ct (m + 1 - i) (i - 1) (j - 1) else 0) +
              ct * (if j < m + 1 then bCoeff ct (-st) st ct (m + 1 - i) (i - 1) j else 0))
        else 0) = (i : ℝ) * bCoeff ct (-st) st ct (m + 1 - i) i j := by
        by_cases hpos : 0 < i
        · rw [ite_eq_left hpos]
          obtain ⟨i0, rfl⟩ : ∃ i0, i = i0 + 1 := ⟨i - 1, by omega⟩
          have hb_step : bCoeff ct (-st) st ct (m + 1 - (i0 + 1)) (i0 + 1) j =
              st * (if j = 0 then 0 else bCoeff ct (-st) st ct (m + 1 - (i0 + 1)) i0 (j - 1)) +
                ct * bCoeff ct (-st) st ct (m + 1 - (i0 + 1)) i0 j := by
            rw [← coeff_bPoly_eq_bCoeff]
            have hp : bPoly ct st (m + 1 - (i0 + 1)) (i0 + 1) =
                C st * (X * bPoly ct st (m + 1 - (i0 + 1)) i0) +
                  C ct * bPoly ct st (m + 1 - (i0 + 1)) i0 := by
              unfold bPoly; rw [pow_succ']; ring
            cases j with
            | zero =>
              rw [hp, coeff_add, coeff_C_mul, coeff_X_mul_zero, coeff_C_mul,
                coeff_bPoly_eq_bCoeff]
              simp
            | succ j =>
              rw [hp, coeff_add, coeff_C_mul, coeff_X_mul, coeff_C_mul,
                coeff_bPoly_eq_bCoeff, coeff_bPoly_eq_bCoeff]
              simp
          rw [hb_step]
          congr 1
          have hj1 : (if 0 < j then bCoeff ct (-st) st ct (m + 1 - (i0 + 1)) i0 (j - 1) else 0) =
              (if j = 0 then 0 else bCoeff ct (-st) st ct (m + 1 - (i0 + 1)) i0 (j - 1)) := by
            cases j <;> simp
          have hj2 : (if j < m + 1 then bCoeff ct (-st) st ct (m + 1 - (i0 + 1)) i0 j else 0) =
              bCoeff ct (-st) st ct (m + 1 - (i0 + 1)) i0 j := by
            split_ifs with hjm
            · rfl
            · symm; exact bCoeff_eq_zero_of_gt _ _ _ _ _ i0 j (by omega)
          change st * (if 0 < j then bCoeff ct (-st) st ct (m + 1 - (i0 + 1)) i0 (j - 1) else 0) +
            ct * (if j < m + 1 then bCoeff ct (-st) st ct (m + 1 - (i0 + 1)) i0 j else 0) = _
          rw [hj1, hj2]
        · have hi0 : i = 0 := by omega
          subst hi0; simp
      rw [hp1, hp2, ← add_mul, Nat.cast_sub hi]; ring
    -- Convert combinatorial ratios to `rSplit (m + 1) _`
    unfold splitLin
    rw [ite_eq_left ⟨hi, hj⟩]
    unfold uSym
    rw [ite_eq_left ⟨hi, hj⟩]
    have hci_pos : (0 : ℝ) < ((m + 1).choose i : ℝ) := Nat.cast_pos.2 (Nat.choose_pos hi)
    have hcj_pos : (0 : ℝ) < ((m + 1).choose j : ℝ) := Nat.cast_pos.2 (Nat.choose_pos hj)
    have hm1_pos : (0 : ℝ) < ((m + 1 : ℕ) : ℝ) := by positivity
    -- Binomial absorption identities
    have h_abs_row0 : ∀ (h_i : i < m + 1),
        rSplit (m + 1) (m + 1 - i) * √((m.choose i : ℝ)) =
        (((m + 1 - i : ℕ) : ℝ) / ((m + 1 : ℕ) : ℝ)) * √(((m + 1).choose i : ℝ)) := by
      intro h_i
      unfold rSplit
      rw [ite_eq_left ⟨Nat.succ_pos m, Nat.sub_le _ _⟩, ← Real.sqrt_mul (by positivity)]
      have hch_id : (m + 1 - i) * (m + 1).choose i = (m + 1) * m.choose i := by
        have h1 := Nat.choose_mul_succ_eq m i
        -- `(m + 1).choose (i + 1) * (i + 1)` isn't this; use factorial identity!
        have hf1 := Nat.choose_mul_factorial_mul_factorial (Nat.le_of_lt_succ h_i)
        have hf2 := Nat.choose_mul_factorial_mul_factorial hi
        have hsub_fac : (m + 1 - i).factorial = (m + 1 - i) * (m - i).factorial := by
          rw [show m + 1 - i = (m - i) + 1 by omega, Nat.factorial_succ]
        have hm1_fac : (m + 1).factorial = (m + 1) * m.factorial := Nat.factorial_succ m
        have hmul : ((m + 1 - i) * (m + 1).choose i) * (i.factorial * (m - i).factorial) =
            ((m + 1) * m.choose i) * (i.factorial * (m - i).factorial) := by
          calc ((m + 1 - i) * (m + 1).choose i) * (i.factorial * (m - i).factorial)
              = (m + 1).choose i * i.factorial * ((m + 1 - i) * (m - i).factorial) := by ring
            _ = (m + 1).factorial := by rw [← hsub_fac, hf2]
            _ = (m + 1) * (m.choose i * i.factorial * (m - i).factorial) := by rw [hm1_fac, ← hf1]
            _ = ((m + 1) * m.choose i) * (i.factorial * (m - i).factorial) := by ring
        exact Nat.eq_of_mul_eq_mul_right
          (Nat.mul_pos (Nat.factorial_pos _) (Nat.factorial_pos _)) hmul
      have hchR : ((m + 1 - i : ℕ) : ℝ) / ((m + 1 : ℕ) : ℝ) * (m.choose i : ℝ) =
          (((m + 1 - i : ℕ) : ℝ) / ((m + 1 : ℕ) : ℝ)) ^ 2 * ((m + 1).choose i : ℝ) := by
        have hR : ((m + 1 - i : ℕ) : ℝ) * ((m + 1).choose i : ℝ) =
            ((m + 1 : ℕ) : ℝ) * (m.choose i : ℝ) := by exact_mod_cast hch_id
        field_simp
        linear_combination ((m + 1 - i : ℕ) : ℝ) * hR.symm
      rw [hchR, Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq (by positivity)]
    have hsucc_ch : ∀ {k : ℕ}, k ≤ m →
        (k + 1) * (m + 1).choose (k + 1) = (m + 1) * m.choose k := fun {k} hk ↦ by
      have hf1 := Nat.choose_mul_factorial_mul_factorial hk
      have hf2 := Nat.choose_mul_factorial_mul_factorial (Nat.succ_le_succ hk)
      have hsub : m + 1 - (k + 1) = m - k := Nat.succ_sub_succ m k
      rw [hsub] at hf2
      have hmul : ((k + 1) * (m + 1).choose (k + 1)) * (k.factorial * (m - k).factorial) =
          ((m + 1) * m.choose k) * (k.factorial * (m - k).factorial) := by
        calc ((k + 1) * (m + 1).choose (k + 1)) * (k.factorial * (m - k).factorial)
            = (m + 1).choose (k + 1) * ((k + 1) * k.factorial) * (m - k).factorial := by ring
          _ = (m + 1).factorial := by rw [← Nat.factorial_succ, hf2]
          _ = (m + 1) * (m.choose k * k.factorial * (m - k).factorial) := by
              rw [Nat.factorial_succ, ← hf1]
          _ = ((m + 1) * m.choose k) * (k.factorial * (m - k).factorial) := by ring
      exact Nat.eq_of_mul_eq_mul_right
        (Nat.mul_pos (Nat.factorial_pos _) (Nat.factorial_pos _)) hmul
    have h_abs_row1 : ∀ (h_i : 0 < i),
        rSplit (m + 1) i * √((m.choose (i - 1) : ℝ)) =
        ((i : ℝ) / ((m + 1 : ℕ) : ℝ)) * √(((m + 1).choose i : ℝ)) := by
      intro h_i
      obtain ⟨i0, rfl⟩ : ∃ i0, i = i0 + 1 := ⟨i - 1, by omega⟩
      unfold rSplit
      rw [ite_eq_left ⟨Nat.succ_pos m, hi⟩, ← Real.sqrt_mul (by positivity)]
      have hch_id : (i0 + 1) * (m + 1).choose (i0 + 1) = (m + 1) * m.choose i0 :=
        hsucc_ch (by omega)
      have hchR : ((i0 + 1 : ℕ) : ℝ) / ((m + 1 : ℕ) : ℝ) * (m.choose i0 : ℝ) =
          (((i0 + 1 : ℕ) : ℝ) / ((m + 1 : ℕ) : ℝ)) ^ 2 * ((m + 1).choose (i0 + 1) : ℝ) := by
        have hR : ((i0 + 1 : ℕ) : ℝ) * ((m + 1).choose (i0 + 1) : ℝ) =
            ((m + 1 : ℕ) : ℝ) * (m.choose i0 : ℝ) := by exact_mod_cast hch_id
        field_simp
        linarith [hR]
      change √(((i0 + 1 : ℕ) : ℝ) / ((m + 1 : ℕ) : ℝ) * (m.choose i0 : ℝ)) = _
      rw [hchR, Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq (by positivity)]
    have h_abs_col1 : ∀ (h_j : 0 < j),
        rSplit (m + 1) j / √((m.choose (j - 1) : ℝ)) =
        1 / √(((m + 1).choose j : ℝ)) := by
      intro h_j
      obtain ⟨j0, rfl⟩ : ∃ j0, j = j0 + 1 := ⟨j - 1, by omega⟩
      unfold rSplit
      rw [ite_eq_left ⟨Nat.succ_pos m, hj⟩]
      have hcj0 : (0 : ℝ) < (m.choose j0 : ℝ) :=
        Nat.cast_pos.2 (Nat.choose_pos (by omega))
      change √(((j0 + 1 : ℕ) : ℝ) / ((m + 1 : ℕ) : ℝ)) / √((m.choose j0 : ℝ)) = _
      rw [div_eq_div_iff (Real.sqrt_pos.2 hcj0).ne' (Real.sqrt_pos.2 hcj_pos).ne', one_mul,
        ← Real.sqrt_mul (by positivity)]
      congr 1
      have hch_id : (j0 + 1) * (m + 1).choose (j0 + 1) = (m + 1) * m.choose j0 :=
        hsucc_ch (by omega)
      have hR : ((j0 + 1 : ℕ) : ℝ) * ((m + 1).choose (j0 + 1) : ℝ) =
          ((m + 1 : ℕ) : ℝ) * (m.choose j0 : ℝ) := by exact_mod_cast hch_id
      field_simp; linarith
    have h_abs_col0 : ∀ (h_j : j < m + 1),
        rSplit (m + 1) (m + 1 - j) / √((m.choose j : ℝ)) =
        1 / √(((m + 1).choose j : ℝ)) := by
      intro h_j
      unfold rSplit
      rw [ite_eq_left ⟨Nat.succ_pos m, Nat.sub_le _ _⟩]
      have hcj0 : (0 : ℝ) < (m.choose j : ℝ) :=
        Nat.cast_pos.2 (Nat.choose_pos (Nat.le_of_lt_succ h_j))
      rw [div_eq_div_iff (Real.sqrt_pos.2 hcj0).ne' (Real.sqrt_pos.2 hcj_pos).ne', one_mul,
        ← Real.sqrt_mul (by positivity)]
      congr 1
      have hf1 := Nat.choose_mul_factorial_mul_factorial (Nat.le_of_lt_succ h_j)
      have hf2 := Nat.choose_mul_factorial_mul_factorial hj
      have hsub_fac : (m + 1 - j).factorial = (m + 1 - j) * (m - j).factorial := by
        rw [show m + 1 - j = (m - j) + 1 by omega, Nat.factorial_succ]
      have hmul : ((m + 1 - j) * (m + 1).choose j) * (j.factorial * (m - j).factorial) =
          ((m + 1) * m.choose j) * (j.factorial * (m - j).factorial) := by
        calc ((m + 1 - j) * (m + 1).choose j) * (j.factorial * (m - j).factorial)
            = (m + 1).choose j * j.factorial * ((m + 1 - j) * (m - j).factorial) := by ring
          _ = (m + 1).factorial := by rw [← hsub_fac, hf2]
          _ = (m + 1) * (m.choose j * j.factorial * (m - j).factorial) := by
              rw [Nat.factorial_succ, ← hf1]
          _ = ((m + 1) * m.choose j) * (j.factorial * (m - j).factorial) := by ring
      have hch_id := Nat.eq_of_mul_eq_mul_right
        (Nat.mul_pos (Nat.factorial_pos _) (Nat.factorial_pos _)) hmul
      have hR : ((m + 1 - j : ℕ) : ℝ) * ((m + 1).choose j : ℝ) =
          ((m + 1 : ℕ) : ℝ) * (m.choose j : ℝ) := by exact_mod_cast hch_id
      field_simp; linarith
    -- Evaluate each of the 4 branches
    have hb_xhi :
        rSplit (m + 1) j * (rSplit (m + 1) (m + 1 - i) * ct *
          (if 0 < j ∧ i < m + 1 then
            if i ≤ m ∧ j - 1 ≤ m then
              √((m.choose i : ℝ) / (m.choose (j - 1) : ℝ)) *
                bCoeff ct (-st) st ct (m - i) i (j - 1)
            else 0
          else 0)) =
        (√(((m + 1).choose i : ℝ)) / √(((m + 1).choose j : ℝ))) / ((m + 1 : ℕ) : ℝ) *
          (if i < m + 1 then
            ((m + 1 - i : ℕ) : ℝ) * (ct *
              (if 0 < j then bCoeff ct (-st) st ct (m - i) i (j - 1) else 0))
          else 0) := by
      by_cases h1 : i < m + 1
      · by_cases h2 : 0 < j
        · rw [ite_eq_left ⟨h2, h1⟩, ite_eq_left ⟨by omega, by omega⟩, ite_eq_left h1,
            ite_eq_left h2, Real.sqrt_div (Nat.cast_nonneg _)]
          have hr := h_abs_row0 h1
          have hc := h_abs_col1 h2
          calc rSplit (m + 1) j * (rSplit (m + 1) (m + 1 - i) * ct *
                  (√(m.choose i : ℝ) / √(m.choose (j - 1) : ℝ) *
                    bCoeff ct (-st) st ct (m - i) i (j - 1)))
              = (rSplit (m + 1) (m + 1 - i) * √(m.choose i : ℝ)) *
                  (rSplit (m + 1) j / √(m.choose (j - 1) : ℝ)) *
                  (ct * bCoeff ct (-st) st ct (m - i) i (j - 1)) := by ring
            _ = _ := by rw [hr, hc]; ring
        · rw [ite_eq_right (fun h ↦ h2 h.1), ite_eq_left h1, ite_eq_right h2]; ring
      · rw [ite_eq_right (fun h ↦ h1 h.2), ite_eq_right h1]; ring
    have hb_yhi :
        rSplit (m + 1) j * (rSplit (m + 1) i * st *
          (if 0 < j ∧ 0 < i then
            if i - 1 ≤ m ∧ j - 1 ≤ m then
              √((m.choose (i - 1) : ℝ) / (m.choose (j - 1) : ℝ)) *
                bCoeff ct (-st) st ct (m - (i - 1)) (i - 1) (j - 1)
            else 0
          else 0)) =
        (√(((m + 1).choose i : ℝ)) / √(((m + 1).choose j : ℝ))) / ((m + 1 : ℕ) : ℝ) *
          (if 0 < i then
            (i : ℝ) * (st *
              (if 0 < j then bCoeff ct (-st) st ct (m + 1 - i) (i - 1) (j - 1) else 0))
          else 0) := by
      by_cases h1 : 0 < i
      · have hsub_i : m - (i - 1) = m + 1 - i := by omega
        by_cases h2 : 0 < j
        · rw [ite_eq_left ⟨h2, h1⟩, ite_eq_left ⟨by omega, by omega⟩, ite_eq_left h1,
            ite_eq_left h2, hsub_i, Real.sqrt_div (Nat.cast_nonneg _)]
          have hr := h_abs_row1 h1
          have hc := h_abs_col1 h2
          calc rSplit (m + 1) j * (rSplit (m + 1) i * st *
                  (√(m.choose (i - 1) : ℝ) / √(m.choose (j - 1) : ℝ) *
                    bCoeff ct (-st) st ct (m + 1 - i) (i - 1) (j - 1)))
              = (rSplit (m + 1) i * √(m.choose (i - 1) : ℝ)) *
                  (rSplit (m + 1) j / √(m.choose (j - 1) : ℝ)) *
                  (st * bCoeff ct (-st) st ct (m + 1 - i) (i - 1) (j - 1)) := by ring
            _ = _ := by rw [hr, hc]; ring
        · rw [ite_eq_right (fun h ↦ h2 h.1), ite_eq_left h1, ite_eq_right h2]; ring
      · rw [ite_eq_right (fun h ↦ h1 h.2), ite_eq_right h1]; ring
    have hb_xlo :
        rSplit (m + 1) (m + 1 - j) * (-(rSplit (m + 1) (m + 1 - i) * st) *
          (if j < m + 1 ∧ i < m + 1 then
            if i ≤ m ∧ j ≤ m then
              √((m.choose i : ℝ) / (m.choose j : ℝ)) *
                bCoeff ct (-st) st ct (m - i) i j
            else 0
          else 0)) =
        (√(((m + 1).choose i : ℝ)) / √(((m + 1).choose j : ℝ))) / ((m + 1 : ℕ) : ℝ) *
          (if i < m + 1 then
            ((m + 1 - i : ℕ) : ℝ) * (-(st *
              (if j < m + 1 then bCoeff ct (-st) st ct (m - i) i j else 0)))
          else 0) := by
      by_cases h1 : i < m + 1
      · by_cases h2 : j < m + 1
        · rw [ite_eq_left ⟨h2, h1⟩, ite_eq_left ⟨by omega, by omega⟩, ite_eq_left h1,
            ite_eq_left h2, Real.sqrt_div (Nat.cast_nonneg _)]
          have hr := h_abs_row0 h1
          have hc := h_abs_col0 h2
          calc rSplit (m + 1) (m + 1 - j) * (-(rSplit (m + 1) (m + 1 - i) * st) *
                  (√(m.choose i : ℝ) / √(m.choose j : ℝ) *
                    bCoeff ct (-st) st ct (m - i) i j))
              = (rSplit (m + 1) (m + 1 - i) * √(m.choose i : ℝ)) *
                  (rSplit (m + 1) (m + 1 - j) / √(m.choose j : ℝ)) *
                  (-(st * bCoeff ct (-st) st ct (m - i) i j)) := by ring
            _ = _ := by rw [hr, hc]; ring
        · rw [ite_eq_right (fun h ↦ h2 h.1), ite_eq_left h1, ite_eq_right h2]; ring
      · rw [ite_eq_right (fun h ↦ h1 h.2), ite_eq_right h1]; ring
    have hb_ylo :
        rSplit (m + 1) (m + 1 - j) * (rSplit (m + 1) i * ct *
          (if j < m + 1 ∧ 0 < i then
            if i - 1 ≤ m ∧ j ≤ m then
              √((m.choose (i - 1) : ℝ) / (m.choose j : ℝ)) *
                bCoeff ct (-st) st ct (m - (i - 1)) (i - 1) j
            else 0
          else 0)) =
        (√(((m + 1).choose i : ℝ)) / √(((m + 1).choose j : ℝ))) / ((m + 1 : ℕ) : ℝ) *
          (if 0 < i then
            (i : ℝ) * (ct *
              (if j < m + 1 then bCoeff ct (-st) st ct (m + 1 - i) (i - 1) j else 0))
          else 0) := by
      by_cases h1 : 0 < i
      · have hsub_i : m - (i - 1) = m + 1 - i := by omega
        by_cases h2 : j < m + 1
        · rw [ite_eq_left ⟨h2, h1⟩, ite_eq_left ⟨by omega, by omega⟩, ite_eq_left h1,
            ite_eq_left h2, hsub_i, Real.sqrt_div (Nat.cast_nonneg _)]
          have hr := h_abs_row1 h1
          have hc := h_abs_col0 h2
          calc rSplit (m + 1) (m + 1 - j) * (rSplit (m + 1) i * ct *
                  (√(m.choose (i - 1) : ℝ) / √(m.choose j : ℝ) *
                    bCoeff ct (-st) st ct (m + 1 - i) (i - 1) j))
              = (rSplit (m + 1) i * √(m.choose (i - 1) : ℝ)) *
                  (rSplit (m + 1) (m + 1 - j) / √(m.choose j : ℝ)) *
                  (ct * bCoeff ct (-st) st ct (m + 1 - i) (i - 1) j) := by ring
            _ = _ := by rw [hr, hc]; ring
        · rw [ite_eq_right (fun h ↦ h2 h.1), ite_eq_left h1, ite_eq_right h2]; ring
      · rw [ite_eq_right (fun h ↦ h1 h.2), ite_eq_right h1]; ring
    dsimp only
    rw [mul_add, mul_add, hb_xhi, hb_yhi, hb_xlo, hb_ylo, Real.sqrt_div hci_pos.le]
    have hcomb :
        (if i < m + 1 then
          ((m + 1 - i : ℕ) : ℝ) * (ct *
            (if 0 < j then bCoeff ct (-st) st ct (m - i) i (j - 1) else 0))
        else 0) +
        (if i < m + 1 then
          ((m + 1 - i : ℕ) : ℝ) * (-(st *
            (if j < m + 1 then bCoeff ct (-st) st ct (m - i) i j else 0)))
        else 0) =
        (if i < m + 1 then
          ((m + 1 - i : ℕ) : ℝ) *
            (ct * (if 0 < j then bCoeff ct (-st) st ct (m - i) i (j - 1) else 0) -
              st * (if j < m + 1 then bCoeff ct (-st) st ct (m - i) i j else 0))
        else 0) := by split_ifs <;> ring
    have hcomb2 :
        (if 0 < i then
          (i : ℝ) * (st *
            (if 0 < j then bCoeff ct (-st) st ct (m + 1 - i) (i - 1) (j - 1) else 0))
        else 0) +
        (if 0 < i then
          (i : ℝ) * (ct *
            (if j < m + 1 then bCoeff ct (-st) st ct (m + 1 - i) (i - 1) j else 0))
        else 0) =
        (if 0 < i then
          (i : ℝ) *
            (st * (if 0 < j then bCoeff ct (-st) st ct (m + 1 - i) (i - 1) (j - 1) else 0) +
              ct * (if j < m + 1 then bCoeff ct (-st) st ct (m + 1 - i) (i - 1) j else 0))
        else 0) := by split_ifs <;> ring
    set pref := (√(((m + 1).choose i : ℝ)) / √(((m + 1).choose j : ℝ))) / ((m + 1 : ℕ) : ℝ)
    set A1 := if i < m + 1 then
      ((m + 1 - i : ℕ) : ℝ) * (ct *
        (if 0 < j then bCoeff ct (-st) st ct (m - i) i (j - 1) else 0))
      else 0
    set B1 := if 0 < i then
      (i : ℝ) * (st *
        (if 0 < j then bCoeff ct (-st) st ct (m + 1 - i) (i - 1) (j - 1) else 0))
      else 0
    set A2 := if i < m + 1 then
      ((m + 1 - i : ℕ) : ℝ) * (-(st *
        (if j < m + 1 then bCoeff ct (-st) st ct (m - i) i j else 0)))
      else 0
    set B2 := if 0 < i then
      (i : ℝ) * (ct *
        (if j < m + 1 then bCoeff ct (-st) st ct (m + 1 - i) (i - 1) j else 0))
      else 0
    symm
    calc (pref * A1 + pref * B1) + (pref * A2 + pref * B2)
        = pref * ((A1 + A2) + (B1 + B2)) := by ring
      _ = pref * (((m + 1 : ℕ) : ℝ) * bCoeff ct (-st) st ct (m + 1 - i) i j) := by
          rw [hcomb, hcomb2, ← hpoly_split]
      _ = √(((m + 1).choose i : ℝ)) / √(((m + 1).choose j : ℝ)) *
            bCoeff ct (-st) st ct (m + 1 - i) i j := by
          dsimp only [pref]; field_simp
  · unfold uSym splitLin
    rw [ite_eq_right hij, ite_eq_right hij]

/-- **Particle-splitting Frobenius amplification theorem** (`prism §5`,
`‖(D₀ ⊗ U₁) V_n‖_F² = (1 + 1/n) ‖D₀‖_F²`):
for `ct² + st² = 1` and `n ≥ 1`, `frobSq (n + 1) (n + 1) (splitLin ct st n D₀) ≤
((n + 1 : ℝ) / n) * frobSq n n D₀`. -/
theorem frobSq_splitLin_le {ct st : ℝ} (hcs : ct ^ 2 + st ^ 2 = 1)
    {n : ℕ} (hn : 0 < n) (D₀ : ℕ → ℕ → ℝ) :
    frobSq (n + 1) (n + 1) (splitLin ct st n D₀) ≤
      (((n + 1 : ℕ) : ℝ) / (n : ℝ)) * frobSq n n D₀ := by
  -- For fixed `(i, j) ∈ {0..n}²`, write `splitLin` as `r_{n-i} * Y₀(i, j) + r_i * Y₁(i - 1, j)`
  let X₀ : ℕ → ℕ → ℝ := fun i' j ↦ rSplit n (n - j) * (if j < n then D₀ i' j else 0)
  let X₁ : ℕ → ℕ → ℝ := fun i' j ↦ rSplit n j * (if 0 < j then D₀ i' (j - 1) else 0)
  let Y₀ : ℕ → ℕ → ℝ := fun i' j ↦ -st * X₀ i' j + ct * X₁ i' j
  let Y₁ : ℕ → ℕ → ℝ := fun i' j ↦ ct * X₀ i' j + st * X₁ i' j
  have hY_iso : ∀ i' j, Y₀ i' j ^ 2 + Y₁ i' j ^ 2 = X₀ i' j ^ 2 + X₁ i' j ^ 2 := fun i' j ↦ by
    dsimp only [Y₀, Y₁]
    linear_combination (X₀ i' j ^ 2 + X₁ i' j ^ 2) * hcs
  have hpt : ∀ i ∈ range (n + 1), ∀ j ∈ range (n + 1),
      splitLin ct st n D₀ i j ^ 2 ≤
        (if i < n then Y₀ i j ^ 2 else 0) + (if 0 < i then Y₁ (i - 1) j ^ 2 else 0) := by
    intro i hi j hj
    have hin : i ≤ n := Nat.lt_succ_iff.1 (mem_range.1 hi)
    have hjn : j ≤ n := Nat.lt_succ_iff.1 (mem_range.1 hj)
    have hval : splitLin ct st n D₀ i j =
        rSplit n (n - i) * (if i < n then Y₀ i j else 0) +
          rSplit n i * (if 0 < i then Y₁ (i - 1) j else 0) := by
      unfold splitLin
      rw [ite_eq_left ⟨hin, hjn⟩]
      dsimp only [Y₀, Y₁, X₀, X₁]
      by_cases hi1 : i < n <;> by_cases hi2 : 0 < i <;>
        by_cases hj1 : j < n <;> by_cases hj2 : 0 < j <;>
        simp [hi1, hi2, hj1, hj2] <;> ring
    rw [hval]
    set a := rSplit n (n - i)
    set b := rSplit n i
    set u := if i < n then Y₀ i j else 0
    set v := if 0 < i then Y₁ (i - 1) j else 0
    have hab : a ^ 2 + b ^ 2 = 1 := rSplit_sq_add hn hin
    have hcs2 : (a * u + b * v) ^ 2 ≤ (a ^ 2 + b ^ 2) * (u ^ 2 + v ^ 2) := by
      nlinarith [sq_nonneg (a * v - b * u)]
    rw [hab, one_mul] at hcs2
    refine hcs2.trans_eq ?_
    dsimp only [u, v]
    congr 1 <;> (split_ifs <;> ring)
  unfold frobSq
  calc ∑ i ∈ range (n + 1), ∑ j ∈ range (n + 1), splitLin ct st n D₀ i j ^ 2
      ≤ ∑ i ∈ range (n + 1), ∑ j ∈ range (n + 1),
          ((if i < n then Y₀ i j ^ 2 else 0) + (if 0 < i then Y₁ (i - 1) j ^ 2 else 0)) :=
        sum_le_sum fun i hi ↦ sum_le_sum fun j hj ↦ hpt i hi j hj
    _ = ∑ j ∈ range (n + 1),
          ((∑ i ∈ range (n + 1), if i < n then Y₀ i j ^ 2 else 0) +
            (∑ i ∈ range (n + 1), if 0 < i then Y₁ (i - 1) j ^ 2 else 0)) := by
        rw [sum_comm]
        exact sum_congr rfl fun j _ ↦ sum_add_distrib
    _ = ∑ j ∈ range (n + 1), ∑ i' ∈ range n, (X₀ i' j ^ 2 + X₁ i' j ^ 2) := by
        refine sum_congr rfl fun j _ ↦ ?_
        have hs0 : (∑ i ∈ range (n + 1), if i < n then Y₀ i j ^ 2 else 0) =
            ∑ i' ∈ range n, Y₀ i' j ^ 2 := by
          rw [sum_range_succ, ite_eq_right (lt_irrefl n), add_zero]
          exact sum_congr rfl fun i' hi' ↦ ite_eq_left (mem_range.1 hi')
        have hs1 : (∑ i ∈ range (n + 1), if 0 < i then Y₁ (i - 1) j ^ 2 else 0) =
            ∑ i' ∈ range n, Y₁ i' j ^ 2 := by
          rw [sum_range_succ' _ n, ite_eq_right (lt_irrefl 0), add_zero]
          exact sum_congr rfl fun i' _ ↦ by
            simp only [Nat.succ_pos, ↓reduceIte, Nat.add_sub_cancel]
        rw [hs0, hs1, ← sum_add_distrib]
        exact sum_congr rfl fun i' _ ↦ hY_iso i' j
    _ = ∑ i' ∈ range n,
          ((∑ j ∈ range (n + 1), X₀ i' j ^ 2) + (∑ j ∈ range (n + 1), X₁ i' j ^ 2)) := by
        rw [sum_comm]
        exact sum_congr rfl fun i' _ ↦ sum_add_distrib
    _ = (((n + 1 : ℕ) : ℝ) / (n : ℝ)) * ∑ i' ∈ range n, ∑ j' ∈ range n, D₀ i' j' ^ 2 := by
        rw [mul_sum]
        refine sum_congr rfl fun i' _ ↦ ?_
        have hnR : (0 : ℝ) < (n : ℝ) := Nat.cast_pos.2 hn
        have hx0 : ∑ j ∈ range (n + 1), X₀ i' j ^ 2 =
            ∑ j' ∈ range n, (((n - j' : ℕ) : ℝ) / (n : ℝ)) * D₀ i' j' ^ 2 := by
          dsimp only [X₀]
          rw [sum_range_succ]
          have htop : (rSplit n (n - n) * if n < n then D₀ i' n else 0) ^ 2 = 0 := by simp
          rw [htop, add_zero]
          refine sum_congr rfl fun j' hj' ↦ ?_
          have hlt : j' < n := mem_range.1 hj'
          rw [ite_eq_left hlt, mul_pow]
          unfold rSplit
          rw [ite_eq_left ⟨hn, Nat.sub_le n j'⟩, Real.sq_sqrt (by positivity)]
        have hx1 : ∑ j ∈ range (n + 1), X₁ i' j ^ 2 =
            ∑ j' ∈ range n, (((j' + 1 : ℕ) : ℝ) / (n : ℝ)) * D₀ i' j' ^ 2 := by
          dsimp only [X₁]
          rw [sum_range_succ' _ n]
          have hbot : (rSplit n 0 * if 0 < 0 then D₀ i' (0 - 1) else 0) ^ 2 = 0 := by simp
          rw [hbot, add_zero]
          refine sum_congr rfl fun j' hj' ↦ ?_
          have hlt : j' < n := mem_range.1 hj'
          simp only [Nat.succ_pos, ↓reduceIte, Nat.add_sub_cancel, mul_pow]
          unfold rSplit
          rw [ite_eq_left ⟨hn, hlt⟩, Real.sq_sqrt (by positivity)]
        rw [hx0, hx1, ← sum_add_distrib, mul_sum]
        refine sum_congr rfl fun j' hj' ↦ ?_
        have hjn : j' ≤ n := (mem_range.1 hj').le
        rw [← add_mul, ← add_div, Nat.cast_sub hjn]
        push_cast; field_simp; ring

lemma frobNorm_splitLin_le {ct st : ℝ} (hcs : ct ^ 2 + st ^ 2 = 1)
    {n : ℕ} (hn : 0 < n) (D₀ : ℕ → ℕ → ℝ) :
    frobNorm (n + 1) (n + 1) (splitLin ct st n D₀) ≤
      √(((n + 1 : ℕ) : ℝ) / (n : ℝ)) * frobNorm n n D₀ := by
  have hnR : (0 : ℝ) < (n : ℝ) := Nat.cast_pos.2 hn
  have hc0 : 0 ≤ √(((n + 1 : ℕ) : ℝ) / (n : ℝ)) * frobNorm n n D₀ :=
    mul_nonneg (Real.sqrt_nonneg _) (frobNorm_nonneg ..)
  rw [frobNorm_le_iff hc0, mul_pow, Real.sq_sqrt (by positivity), sq_frobNorm]
  exact frobSq_splitLin_le hcs hn D₀

lemma splitLin_add (ct st : ℝ) (n : ℕ) (A B : ℕ → ℕ → ℝ) (i j : ℕ) :
    splitLin ct st n (fun p q ↦ A p q + B p q) i j =
      splitLin ct st n A i j + splitLin ct st n B i j := by
  unfold splitLin
  by_cases hij : i ≤ n ∧ j ≤ n
  · rw [ite_eq_left hij, ite_eq_left hij, ite_eq_left hij]
    dsimp only
    by_cases hj0 : 0 < j <;> by_cases hjn : j < n <;>
      by_cases hi0 : 0 < i <;> by_cases hin : i < n <;>
      simp [hj0, hjn, hi0, hin] <;> ring
  · rw [ite_eq_right hij, ite_eq_right hij, ite_eq_right hij, add_zero]

/-- Executable fixed-point `advance` step matching `advance(n, i, roots, prev, next, c, s)`
in `rotate.cpp` (`0 ≤ i ≤ n`, `0 ≤ j ≤ n`). -/
def dyadicAdvance (B c_int s_int : ℤ) (n : ℕ) (roots : ℕ → ℤ) (prev : ℕ → ℕ → ℤ)
    (i j : ℕ) : ℤ :=
  if i ≤ n ∧ j ≤ n then
    let a := mulFixed B (roots (n - i)) (-s_int)
    let b := mulFixed B (roots i) c_int
    let d := mulFixed B (roots (n - i)) c_int
    let e := mulFixed B (roots i) s_int
    let hi_prev : ℤ :=
      if 0 < j then
        let x := if i < n then prev i (j - 1) else 0
        let y := if 0 < i then prev (i - 1) (j - 1) else 0
        mulFixed B d x + mulFixed B e y
      else 0
    let lo_cur : ℤ :=
      if j < n then
        let x := if i < n then prev i j else 0
        let y := if 0 < i then prev (i - 1) j else 0
        mulFixed B a x + mulFixed B b y
      else 0
    roundFixed B (hi_prev * roots j + lo_cur * roots (n - j))
  else 0

/-- **18-ULP single-step Frobenius error bound for `dyadicAdvance`** (`prism §5`):
if `ct² + st² = 1`, `|c_int / B - ct| ≤ 1 / B`, `|s_int / B - st| ≤ 1 / B`,
`|c_int| ≤ B`, `|s_int| ≤ B`, `0 ≤ roots k ≤ B`, `|roots k / B - rSplit n k| ≤ 1 / B`,
and `|prev p q| ≤ B`, then `dyadicAdvance / B` satisfies
`frobNorm (n+1) (n+1) (dyadicAdvance / B - uSym n) ≤
√((n+1)/n) * frobNorm n n (prev / B - uSym (n-1)) + 18 * (n + 1) / B`. -/
theorem frobNorm_dyadicAdvance_sub_le {B H : ℤ} (hH : 0 < H) (hB : B = 2 * H)
    {ct st : ℝ} (hcs : ct ^ 2 + st ^ 2 = 1) {c_int s_int : ℤ}
    (hc_abs : |c_int| ≤ B) (hs_abs : |s_int| ≤ B)
    (hc_err : |((c_int : ℤ) : ℝ) / (B : ℝ) - ct| ≤ 1 / (B : ℝ))
    (hs_err : |((s_int : ℤ) : ℝ) / (B : ℝ) - st| ≤ 1 / (B : ℝ))
    {n : ℕ} (hn : 0 < n) {roots : ℕ → ℤ} {prev : ℕ → ℕ → ℤ}
    (hr_bdd : ∀ k ≤ n, 0 ≤ roots k ∧ roots k ≤ B)
    (hr_err : ∀ k ≤ n, |((roots k : ℤ) : ℝ) / (B : ℝ) - rSplit n k| ≤ 1 / (B : ℝ))
    (hprev_bdd : ∀ p < n, ∀ q < n, |prev p q| ≤ B) :
    frobNorm (n + 1) (n + 1) (fun i j ↦
        ((dyadicAdvance B c_int s_int n roots prev i j : ℤ) : ℝ) / (B : ℝ) -
          uSym ct st n i j) ≤
      √(((n + 1 : ℕ) : ℝ) / (n : ℝ)) *
          frobNorm n n (fun p q ↦ ((prev p q : ℤ) : ℝ) / (B : ℝ) - uSym ct st (n - 1) p q) +
        18 * ((n + 1 : ℕ) : ℝ) / (B : ℝ) := by
  have hBp : 0 < B := by omega
  have hBR : (0 : ℝ) < (B : ℝ) := Int.cast_pos.2 hBp
  have hct1 : |ct| ≤ 1 := abs_le_one_iff_mul_self_le_one.2 (by nlinarith)
  have hst1 : |st| ≤ 1 := abs_le_one_iff_mul_self_le_one.2 (by nlinarith)
  let P : ℕ → ℕ → ℝ := fun p q ↦ ((prev p q : ℤ) : ℝ) / (B : ℝ)
  have hP1 : ∀ p < n, ∀ q < n, |P p q| ≤ 1 := fun p hp q hq ↦ by
    dsimp only [P]
    rw [abs_div, abs_of_pos hBR, div_le_one hBR, ← Int.cast_abs]
    exact Int.cast_le.2 (hprev_bdd p hp q hq)
  -- Helper: `mulFixed` error `≤ 2.5 / B` on root × angle, and `≤ 3 / B` times `x` (`|x| ≤ B`)
  have hmul_ra : ∀ {k : ℕ} (hk : k ≤ n) {ang_int : ℤ} {ang : ℝ},
      |ang_int| ≤ B → |ang| ≤ 1 → |((ang_int : ℤ) : ℝ) / (B : ℝ) - ang| ≤ 1 / (B : ℝ) →
      |((mulFixed B (roots k) ang_int : ℤ) : ℝ) / (B : ℝ) - rSplit n k * ang| ≤
        5 / (2 * (B : ℝ)) := by
    intro k hk ang_int ang hang_int hang hang_err
    have hrk_abs : |roots k| ≤ B := abs_le.2 ⟨by linarith [(hr_bdd k hk).1], (hr_bdd k hk).2⟩
    have ht_abs : |rSplit n k * ang| ≤ 1 := by
      rw [abs_mul, abs_of_nonneg (rSplit_nonneg n k)]
      exact (mul_le_mul (rSplit_le_one n k) hang (abs_nonneg _) zero_le_one).trans_eq (one_mul 1)
    have h1 := abs_roundFixed_sub_target_le hH hB (roots k * ang_int)
      (abs_le.1 ht_abs).1 (abs_le.1 ht_abs).2
    have hprod : (((roots k * ang_int : ℤ) : ℝ) / ((B : ℝ) ^ 2)) - rSplit n k * ang =
        (((roots k : ℤ) : ℝ) / (B : ℝ) - rSplit n k) * (((ang_int : ℤ) : ℝ) / (B : ℝ)) +
          rSplit n k * (((ang_int : ℤ) : ℝ) / (B : ℝ) - ang) := by
      push_cast; field_simp; ring
    have hang_div1 : |((ang_int : ℤ) : ℝ) / (B : ℝ)| ≤ 1 := by
      rw [abs_div, abs_of_pos hBR, div_le_one hBR, ← Int.cast_abs]; exact Int.cast_le.2 hang_int
    have h2 : |(((roots k * ang_int : ℤ) : ℝ) / ((B : ℝ) ^ 2)) - rSplit n k * ang| ≤
        2 / (B : ℝ) := by
      rw [hprod]
      refine (abs_add_le _ _).trans ?_
      rw [abs_mul, abs_mul, abs_of_nonneg (rSplit_nonneg n k)]
      have p1 : |((roots k : ℤ) : ℝ) / (B : ℝ) - rSplit n k| *
          |((ang_int : ℤ) : ℝ) / (B : ℝ)| ≤ (1 / (B : ℝ)) * 1 :=
        mul_le_mul (hr_err k hk) hang_div1 (abs_nonneg _) (by positivity)
      have p2 : rSplit n k * |((ang_int : ℤ) : ℝ) / (B : ℝ) - ang| ≤ 1 * (1 / (B : ℝ)) :=
        mul_le_mul (rSplit_le_one n k) hang_err (abs_nonneg _) zero_le_one
      exact (add_le_add p1 p2).trans_eq (by ring)
    unfold mulFixed
    exact (h1.trans (add_le_add h2 le_rfl)).trans_eq (by ring)
  have hmul_3 : ∀ {c_hat : ℤ} {c_true : ℝ} {x_int : ℤ},
      |c_true| ≤ 1 → |x_int| ≤ B →
      |((c_hat : ℤ) : ℝ) / (B : ℝ) - c_true| ≤ 5 / (2 * (B : ℝ)) →
      |((mulFixed B c_hat x_int : ℤ) : ℝ) / (B : ℝ) -
          c_true * (((x_int : ℤ) : ℝ) / (B : ℝ))| ≤
        3 / (B : ℝ) := by
    intro c_hat c_true x_int hc_true hx_int hc_hat_err
    set xR : ℝ := ((x_int : ℤ) : ℝ) / (B : ℝ)
    have hxR1 : |xR| ≤ 1 := by
      dsimp only [xR]
      rw [abs_div, abs_of_pos hBR, div_le_one hBR, ← Int.cast_abs]; exact Int.cast_le.2 hx_int
    have ht1 : |c_true * xR| ≤ 1 := by
      rw [abs_mul]; exact (mul_le_mul hc_true hxR1 (abs_nonneg _) zero_le_one).trans_eq (one_mul 1)
    have h1 := abs_roundFixed_sub_target_le hH hB (c_hat * x_int)
      (abs_le.1 ht1).1 (abs_le.1 ht1).2
    have hprod : (((c_hat * x_int : ℤ) : ℝ) / ((B : ℝ) ^ 2)) - c_true * xR =
        (((c_hat : ℤ) : ℝ) / (B : ℝ) - c_true) * xR := by
      dsimp only [xR]; push_cast; field_simp
    have h2 : |(((c_hat * x_int : ℤ) : ℝ) / ((B : ℝ) ^ 2)) - c_true * xR| ≤
        5 / (2 * (B : ℝ)) := by
      rw [hprod, abs_mul]
      exact (mul_le_mul hc_hat_err hxR1 (abs_nonneg _) (by positivity)).trans_eq (mul_one _)
    unfold mulFixed
    exact (h1.trans (add_le_add h2 le_rfl)).trans_eq (by ring)
  -- Pointwise bound `|dyadicAdvance / B - uSym| ≤ |splitLin (P - uSym (n-1))| + 18 / B`
  have hpt : ∀ i < n + 1, ∀ j < n + 1,
      |((dyadicAdvance B c_int s_int n roots prev i j : ℤ) : ℝ) / (B : ℝ) -
          uSym ct st n i j| ≤
        |splitLin ct st n (fun p q ↦ P p q - uSym ct st (n - 1) p q) i j| +
          18 / (B : ℝ) := by
    intro i hi_lt j hj_lt
    have hi : i ≤ n := Nat.lt_succ_iff.1 hi_lt
    have hj : j ≤ n := Nat.lt_succ_iff.1 hj_lt
    have hu1 : |uSym ct st n i j| ≤ 1 := abs_uSym_le_one hcs n i j
    set a := mulFixed B (roots (n - i)) (-s_int)
    set b := mulFixed B (roots i) c_int
    set d := mulFixed B (roots (n - i)) c_int
    set e := mulFixed B (roots i) s_int
    have ha_err : |((a : ℤ) : ℝ) / (B : ℝ) - (-(rSplit n (n - i) * st))| ≤ 5 / (2 * (B : ℝ)) := by
      have hneg_err : |(((-s_int : ℤ) : ℝ) / (B : ℝ)) - (-st)| ≤ 1 / (B : ℝ) := by
        have : (((-s_int : ℤ) : ℝ) / (B : ℝ)) - (-st) = -(((s_int : ℤ) : ℝ) / (B : ℝ) - st) := by
          push_cast; ring
        rw [this, abs_neg]; exact hs_err
      simpa only [mul_neg] using hmul_ra (Nat.sub_le n i) (by simpa using hs_abs)
        (by simpa using hst1) hneg_err
    have hb_err : |((b : ℤ) : ℝ) / (B : ℝ) - rSplit n i * ct| ≤ 5 / (2 * (B : ℝ)) :=
      hmul_ra hi hc_abs hct1 hc_err
    have hd_err : |((d : ℤ) : ℝ) / (B : ℝ) - rSplit n (n - i) * ct| ≤ 5 / (2 * (B : ℝ)) :=
      hmul_ra (Nat.sub_le n i) hc_abs hct1 hc_err
    have he_err : |((e : ℤ) : ℝ) / (B : ℝ) - rSplit n i * st| ≤ 5 / (2 * (B : ℝ)) :=
      hmul_ra hi hs_abs hst1 hs_err
    set hi_prev : ℤ :=
      if 0 < j then
        let x := if i < n then prev i (j - 1) else 0
        let y := if 0 < i then prev (i - 1) (j - 1) else 0
        mulFixed B d x + mulFixed B e y
      else 0
    set lo_cur : ℤ :=
      if j < n then
        let x := if i < n then prev i j else 0
        let y := if 0 < i then prev (i - 1) j else 0
        mulFixed B a x + mulFixed B b y
      else 0
    have hadv_eq : dyadicAdvance B c_int s_int n roots prev i j =
        roundFixed B (hi_prev * roots j + lo_cur * roots (n - j)) := by
      unfold dyadicAdvance; rw [ite_eq_left ⟨hi, hj⟩]
    rw [hadv_eq]
    have hround := abs_roundFixed_sub_target_le hH hB (hi_prev * roots j + lo_cur * roots (n - j))
      (abs_le.1 hu1).1 (abs_le.1 hu1).2
    -- Decompose `uSym ct st n = splitLin P - splitLin (P - uSym (n - 1))`
    have hu_decomp : uSym ct st n i j =
        splitLin ct st n P i j -
          splitLin ct st n (fun p q ↦ P p q - uSym ct st (n - 1) p q) i j := by
      rw [uSym_particle_split ct st hn i j]
      have hadd := splitLin_add ct st n (uSym ct st (n - 1))
        (fun p q ↦ P p q - uSym ct st (n - 1) p q) i j
      have hpeq : (fun p q ↦ uSym ct st (n - 1) p q + (P p q - uSym ct st (n - 1) p q)) = P := by
        funext p q; ring
      rw [hpeq] at hadd; linarith
    -- Bound `|(hi_prev * roots j + lo_cur * roots (n - j)) / B² - splitLin P i j| ≤ 16 / B`
    set H_exact : ℝ :=
      rSplit n (n - i) * ct * (if 0 < j ∧ i < n then P i (j - 1) else 0) +
        rSplit n i * st * (if 0 < j ∧ 0 < i then P (i - 1) (j - 1) else 0)
    set L_exact : ℝ :=
      -(rSplit n (n - i) * st) * (if j < n ∧ i < n then P i j else 0) +
        rSplit n i * ct * (if j < n ∧ 0 < i then P (i - 1) j else 0)
    have hsplit_P : splitLin ct st n P i j =
        rSplit n j * H_exact + rSplit n (n - j) * L_exact := by
      unfold splitLin; rw [ite_eq_left ⟨hi, hj⟩]
    have hH_bdd : |H_exact| ≤ 2 := by
      dsimp only [H_exact]
      refine (abs_add_le _ _).trans ?_
      have b1 : |rSplit n (n - i) * ct * (if 0 < j ∧ i < n then P i (j - 1) else 0)| ≤ 1 := by
        split_ifs with h
        · rw [abs_mul, abs_mul, abs_of_nonneg (rSplit_nonneg ..)]
          have h1 := mul_le_mul (rSplit_le_one n (n - i)) hct1 (abs_nonneg _) zero_le_one
          have h2 := hP1 i h.2 (j - 1) (by omega)
          nlinarith [abs_nonneg (P i (j - 1))]
        · simp
      have b2 : |rSplit n i * st * (if 0 < j ∧ 0 < i then P (i - 1) (j - 1) else 0)| ≤ 1 := by
        split_ifs with h
        · rw [abs_mul, abs_mul, abs_of_nonneg (rSplit_nonneg ..)]
          have h1 := mul_le_mul (rSplit_le_one n i) hst1 (abs_nonneg _) zero_le_one
          have h2 := hP1 (i - 1) (by omega) (j - 1) (by omega)
          nlinarith [abs_nonneg (P (i - 1) (j - 1))]
        · simp
      linarith
    have hL_bdd : |L_exact| ≤ 2 := by
      dsimp only [L_exact]
      refine (abs_add_le _ _).trans ?_
      have b1 : |-(rSplit n (n - i) * st) * (if j < n ∧ i < n then P i j else 0)| ≤ 1 := by
        split_ifs with h
        · rw [abs_mul, abs_neg, abs_mul, abs_of_nonneg (rSplit_nonneg ..)]
          have h1 := mul_le_mul (rSplit_le_one n (n - i)) hst1 (abs_nonneg _) zero_le_one
          have h2 := hP1 i h.2 j h.1
          nlinarith [abs_nonneg (P i j)]
        · simp
      have b2 : |rSplit n i * ct * (if j < n ∧ 0 < i then P (i - 1) j else 0)| ≤ 1 := by
        split_ifs with h
        · rw [abs_mul, abs_mul, abs_of_nonneg (rSplit_nonneg ..)]
          have h1 := mul_le_mul (rSplit_le_one n i) hct1 (abs_nonneg _) zero_le_one
          have h2 := hP1 (i - 1) (by omega) j h.1
          nlinarith [abs_nonneg (P (i - 1) j)]
        · simp
      linarith
    have hhi_err : |((hi_prev : ℤ) : ℝ) / (B : ℝ) - H_exact| ≤ 6 / (B : ℝ) := by
      dsimp only [hi_prev, H_exact]
      by_cases hj0 : 0 < j
      · rw [ite_eq_left hj0]
        set x_i : ℤ := if i < n then prev i (j - 1) else 0
        set y_i : ℤ := if 0 < i then prev (i - 1) (j - 1) else 0
        have hx_b : |x_i| ≤ B := by
          dsimp only [x_i]; split_ifs with h
          · exact hprev_bdd i h (j - 1) (by omega)
          · simp [hBp.le]
        have hy_b : |y_i| ≤ B := by
          dsimp only [y_i]; split_ifs with h
          · exact hprev_bdd (i - 1) (by omega) (j - 1) (by omega)
          · simp [hBp.le]
        have hxR : ((x_i : ℤ) : ℝ) / (B : ℝ) = if 0 < j ∧ i < n then P i (j - 1) else 0 := by
          dsimp only [x_i, P]; split_ifs with h1 h2 <;> simp
          all_goals exfalso; omega
        have hyR : ((y_i : ℤ) : ℝ) / (B : ℝ) = if 0 < j ∧ 0 < i then P (i - 1) (j - 1) else 0 := by
          dsimp only [y_i, P]; split_ifs with h1 h2 <;> simp
          all_goals exfalso; omega
        have hc1 : |rSplit n (n - i) * ct| ≤ 1 := by
          rw [abs_mul, abs_of_nonneg (rSplit_nonneg ..)]
          exact (mul_le_mul (rSplit_le_one ..) hct1 (abs_nonneg _) zero_le_one).trans_eq (one_mul 1)
        have hc2 : |rSplit n i * st| ≤ 1 := by
          rw [abs_mul, abs_of_nonneg (rSplit_nonneg ..)]
          exact (mul_le_mul (rSplit_le_one ..) hst1 (abs_nonneg _) zero_le_one).trans_eq (one_mul 1)
        have e1 := hmul_3 hc1 hx_b hd_err
        have e2 := hmul_3 hc2 hy_b he_err
        rw [hxR] at e1; rw [hyR] at e2
        have hsum : (((mulFixed B d x_i + mulFixed B e y_i : ℤ) : ℝ) / (B : ℝ)) -
            (rSplit n (n - i) * ct * (if 0 < j ∧ i < n then P i (j - 1) else 0) +
              rSplit n i * st * (if 0 < j ∧ 0 < i then P (i - 1) (j - 1) else 0)) =
            (((mulFixed B d x_i : ℤ) : ℝ) / (B : ℝ) -
              rSplit n (n - i) * ct * (if 0 < j ∧ i < n then P i (j - 1) else 0)) +
            (((mulFixed B e y_i : ℤ) : ℝ) / (B : ℝ) -
              rSplit n i * st * (if 0 < j ∧ 0 < i then P (i - 1) (j - 1) else 0)) := by
          push_cast; ring
        rw [hsum]
        exact ((abs_add_le _ _).trans (add_le_add e1 e2)).trans_eq (by ring)
      · have h1 : ¬(0 < j ∧ i < n) := fun h ↦ hj0 h.1
        have h2 : ¬(0 < j ∧ 0 < i) := fun h ↦ hj0 h.1
        rw [ite_eq_right hj0, ite_eq_right h1, ite_eq_right h2]
        simp; positivity
    have hlo_err : |((lo_cur : ℤ) : ℝ) / (B : ℝ) - L_exact| ≤ 6 / (B : ℝ) := by
      dsimp only [lo_cur, L_exact]
      by_cases hjn : j < n
      · rw [ite_eq_left hjn]
        set x_i : ℤ := if i < n then prev i j else 0
        set y_i : ℤ := if 0 < i then prev (i - 1) j else 0
        have hx_b : |x_i| ≤ B := by
          dsimp only [x_i]; split_ifs with h
          · exact hprev_bdd i h j hjn
          · simp [hBp.le]
        have hy_b : |y_i| ≤ B := by
          dsimp only [y_i]; split_ifs with h
          · exact hprev_bdd (i - 1) (by omega) j hjn
          · simp [hBp.le]
        have hxR : ((x_i : ℤ) : ℝ) / (B : ℝ) = if j < n ∧ i < n then P i j else 0 := by
          dsimp only [x_i, P]; split_ifs with h1 h2 <;> simp
          all_goals exfalso; omega
        have hyR : ((y_i : ℤ) : ℝ) / (B : ℝ) = if j < n ∧ 0 < i then P (i - 1) j else 0 := by
          dsimp only [y_i, P]; split_ifs with h1 h2 <;> simp
          all_goals exfalso; omega
        have hc1 : |-(rSplit n (n - i) * st)| ≤ 1 := by
          rw [abs_neg, abs_mul, abs_of_nonneg (rSplit_nonneg ..)]
          exact (mul_le_mul (rSplit_le_one ..) hst1 (abs_nonneg _) zero_le_one).trans_eq (one_mul 1)
        have hc2 : |rSplit n i * ct| ≤ 1 := by
          rw [abs_mul, abs_of_nonneg (rSplit_nonneg ..)]
          exact (mul_le_mul (rSplit_le_one ..) hct1 (abs_nonneg _) zero_le_one).trans_eq (one_mul 1)
        have e1 := hmul_3 hc1 hx_b ha_err
        have e2 := hmul_3 hc2 hy_b hb_err
        rw [hxR] at e1; rw [hyR] at e2
        have hsum : (((mulFixed B a x_i + mulFixed B b y_i : ℤ) : ℝ) / (B : ℝ)) -
            (-(rSplit n (n - i) * st) * (if j < n ∧ i < n then P i j else 0) +
              rSplit n i * ct * (if j < n ∧ 0 < i then P (i - 1) j else 0)) =
            (((mulFixed B a x_i : ℤ) : ℝ) / (B : ℝ) -
              -(rSplit n (n - i) * st) * (if j < n ∧ i < n then P i j else 0)) +
            (((mulFixed B b y_i : ℤ) : ℝ) / (B : ℝ) -
              rSplit n i * ct * (if j < n ∧ 0 < i then P (i - 1) j else 0)) := by
          push_cast; ring
        rw [hsum]
        exact ((abs_add_le _ _).trans (add_le_add e1 e2)).trans_eq (by ring)
      · have h1 : ¬(j < n ∧ i < n) := fun h ↦ hjn h.1
        have h2 : ¬(j < n ∧ 0 < i) := fun h ↦ hjn h.1
        rw [ite_eq_right hjn, ite_eq_right h1, ite_eq_right h2]
        simp; positivity
    have hrj_1 : |((roots j : ℤ) : ℝ) / (B : ℝ)| ≤ 1 := by
      rw [abs_div, abs_of_pos hBR, div_le_one hBR, ← Int.cast_abs,
        abs_of_nonneg (hr_bdd j hj).1]
      exact Int.cast_le.2 (hr_bdd j hj).2
    have hrnj_1 : |((roots (n - j) : ℤ) : ℝ) / (B : ℝ)| ≤ 1 := by
      rw [abs_div, abs_of_pos hBR, div_le_one hBR, ← Int.cast_abs,
        abs_of_nonneg (hr_bdd (n - j) (Nat.sub_le n j)).1]
      exact Int.cast_le.2 (hr_bdd (n - j) (Nat.sub_le n j)).2
    have hcomb_16 :
        |(((hi_prev * roots j + lo_cur * roots (n - j) : ℤ) : ℝ) / ((B : ℝ) ^ 2)) -
          splitLin ct st n P i j| ≤ 16 / (B : ℝ) := by
      rw [hsplit_P]
      have hrew : (((hi_prev * roots j + lo_cur * roots (n - j) : ℤ) : ℝ) / ((B : ℝ) ^ 2)) -
          (rSplit n j * H_exact + rSplit n (n - j) * L_exact) =
          ((((hi_prev : ℤ) : ℝ) / (B : ℝ) - H_exact) * (((roots j : ℤ) : ℝ) / (B : ℝ)) +
            H_exact * (((roots j : ℤ) : ℝ) / (B : ℝ) - rSplit n j)) +
          ((((lo_cur : ℤ) : ℝ) / (B : ℝ) - L_exact) * (((roots (n - j) : ℤ) : ℝ) / (B : ℝ)) +
            L_exact * (((roots (n - j) : ℤ) : ℝ) / (B : ℝ) - rSplit n (n - j))) := by
        push_cast; field_simp; ring
      rw [hrew]
      refine (abs_add_le _ _).trans ?_
      have p1 : |(((hi_prev : ℤ) : ℝ) / (B : ℝ) - H_exact) * (((roots j : ℤ) : ℝ) / (B : ℝ)) +
          H_exact * (((roots j : ℤ) : ℝ) / (B : ℝ) - rSplit n j)| ≤ 8 / (B : ℝ) := by
        refine (abs_add_le _ _).trans ?_
        rw [abs_mul, abs_mul]
        have q1 := mul_le_mul hhi_err hrj_1 (abs_nonneg _) (by positivity)
        have q2 := mul_le_mul hH_bdd (hr_err j hj) (abs_nonneg _) (by norm_num)
        exact (add_le_add q1 q2).trans_eq (by ring)
      have p2 : |(((lo_cur : ℤ) : ℝ) / (B : ℝ) - L_exact) *
          (((roots (n - j) : ℤ) : ℝ) / (B : ℝ)) +
          L_exact * (((roots (n - j) : ℤ) : ℝ) / (B : ℝ) - rSplit n (n - j))| ≤ 8 / (B : ℝ) := by
        refine (abs_add_le _ _).trans ?_
        rw [abs_mul, abs_mul]
        have q1 := mul_le_mul hlo_err hrnj_1 (abs_nonneg _) (by positivity)
        have q2 := mul_le_mul hL_bdd (hr_err (n - j) (Nat.sub_le n j)) (abs_nonneg _) (by norm_num)
        exact (add_le_add q1 q2).trans_eq (by ring)
      exact (add_le_add p1 p2).trans_eq (by ring)
    refine hround.trans ?_
    have htri : |(((hi_prev * roots j + lo_cur * roots (n - j) : ℤ) : ℝ) / ((B : ℝ) ^ 2)) -
        uSym ct st n i j| ≤
        |(((hi_prev * roots j + lo_cur * roots (n - j) : ℤ) : ℝ) / ((B : ℝ) ^ 2)) -
          splitLin ct st n P i j| +
        |splitLin ct st n (fun p q ↦ P p q - uSym ct st (n - 1) p q) i j| := by
      rw [hu_decomp]
      set A := (((hi_prev * roots j + lo_cur * roots (n - j) : ℤ) : ℝ) / ((B : ℝ) ^ 2))
      set S1 := splitLin ct st n P i j
      set S2 := splitLin ct st n (fun p q ↦ P p q - uSym ct st (n - 1) p q) i j
      calc |A - (S1 - S2)| = |(A - S1) + S2| := by ring_nf
        _ ≤ |A - S1| + |S2| := abs_add_le _ _
    have h18 : 16 / (B : ℝ) + 1 / (2 * (B : ℝ)) ≤ 18 / (B : ℝ) := by
      have : (0 : ℝ) ≤ 1 / (B : ℝ) := by positivity
      linarith [show 16 / (B : ℝ) + 1 / (2 * (B : ℝ)) = (33 / 2) * (1 / (B : ℝ)) by ring,
        show 18 / (B : ℝ) = 18 * (1 / (B : ℝ)) by ring]
    linarith
  -- Sum over `(n + 1) × (n + 1)` using `frobNorm_pointwise_le` + `frobNorm_add_le`
  let E_prop : ℕ → ℕ → ℝ := fun i j ↦
    |splitLin ct st n (fun p q ↦ P p q - uSym ct st (n - 1) p q) i j|
  let E_loc : ℕ → ℕ → ℝ := fun _ _ ↦ 18 / (B : ℝ)
  have h1 : frobNorm (n + 1) (n + 1) (fun i j ↦
      ((dyadicAdvance B c_int s_int n roots prev i j : ℤ) : ℝ) / (B : ℝ) -
        uSym ct st n i j) ≤
      frobNorm (n + 1) (n + 1) (fun i j ↦ E_prop i j + E_loc i j) :=
    frobNorm_pointwise_le fun i hi j hj ↦ by
      have hnn : 0 ≤ E_prop i j + E_loc i j := add_nonneg (abs_nonneg _) (by positivity)
      rw [abs_of_nonneg hnn]
      exact hpt i hi j hj
  have hEprop : frobNorm (n + 1) (n + 1) E_prop =
      frobNorm (n + 1) (n + 1)
        (splitLin ct st n (fun p q ↦ P p q - uSym ct st (n - 1) p q)) := by
    simp only [frobNorm, frobSq, E_prop, sq_abs]
  have hsqrt_nn : √(((n + 1) * (n + 1) : ℕ) : ℝ) = ((n + 1 : ℕ) : ℝ) := by
    rw [Nat.cast_mul, ← sq, Real.sqrt_sq (Nat.cast_nonneg _)]
  have hEloc : frobNorm (n + 1) (n + 1) E_loc ≤ 18 * ((n + 1 : ℕ) : ℝ) / (B : ℝ) := by
    have h0 := frobNorm_entry_bound (m := n + 1) (n := n + 1) (c := 18 / (B : ℝ)) (by positivity)
      (A := E_loc) fun _ _ _ _ ↦ by
        simp only [E_loc, abs_of_pos (by positivity : 0 < 18 / (B : ℝ))]; exact le_rfl
    refine h0.trans_eq ?_
    rw [hsqrt_nn]; ring
  refine h1.trans ((frobNorm_add_le (n + 1) (n + 1) E_prop E_loc).trans ?_)
  rw [hEprop]
  exact add_le_add (frobNorm_splitLin_le hcs hn _) hEloc

/-- **Closed-form solution of the symmetric-power error recurrence** (`prism §5`):
if `d 0 = 0` and `d n ≤ √((n + 1) / n) * d (n - 1) + 18 * (n + 1)` for `n ≥ 1`,
then `d n ≤ 18 * (n + 1) ^ 2` for all `n`. -/
theorem symPower_err_recursion {d : ℕ → ℝ} (hd0 : d 0 ≤ 0)
    (hstep : ∀ n : ℕ, 0 < n →
      d n ≤ √(((n + 1 : ℕ) : ℝ) / (n : ℝ)) * d (n - 1) + 18 * ((n + 1 : ℕ) : ℝ))
    (n : ℕ) :
    d n ≤ 18 * ((n + 1 : ℕ) : ℝ) ^ 2 := by
  induction n with
  | zero =>
    refine hd0.trans ?_; norm_num
  | succ m ih =>
    have hm_pos : 0 < m + 1 := Nat.succ_pos m
    have hs := hstep (m + 1) hm_pos
    simp only [Nat.add_sub_cancel] at hs
    refine hs.trans ?_
    have hmul : √(((m + 1 + 1 : ℕ) : ℝ) / ((m + 1 : ℕ) : ℝ)) * d m ≤
        √(((m + 1 + 1 : ℕ) : ℝ) / ((m + 1 : ℕ) : ℝ)) * (18 * ((m + 1 : ℕ) : ℝ) ^ 2) :=
      mul_le_mul_of_nonneg_left ih (Real.sqrt_nonneg _)
    have hm1R : (0 : ℝ) < ((m + 1 : ℕ) : ℝ) := Nat.cast_pos.2 hm_pos
    have hsqrt_le : √(((m + 1 + 1 : ℕ) : ℝ) / ((m + 1 : ℕ) : ℝ)) * ((m + 1 : ℕ) : ℝ) ≤
        ((m + 1 + 1 : ℕ) : ℝ) := by
      have hm2R : (0 : ℝ) ≤ ((m + 1 + 1 : ℕ) : ℝ) := by positivity
      conv_lhs => rhs; rw [← Real.sqrt_sq hm1R.le]
      rw [← Real.sqrt_mul (by positivity), Real.sqrt_le_left hm2R]
      have hsimp : (((m + 1 + 1 : ℕ) : ℝ) / ((m + 1 : ℕ) : ℝ)) * ((m + 1 : ℕ) : ℝ) ^ 2 =
          ((m + 1 + 1 : ℕ) : ℝ) * ((m + 1 : ℕ) : ℝ) := by field_simp
      rw [hsimp]
      push_cast; nlinarith
    calc √(((m + 1 + 1 : ℕ) : ℝ) / ((m + 1 : ℕ) : ℝ)) * d m + 18 * ((m + 1 + 1 : ℕ) : ℝ)
        ≤ √(((m + 1 + 1 : ℕ) : ℝ) / ((m + 1 : ℕ) : ℝ)) * (18 * ((m + 1 : ℕ) : ℝ) ^ 2) +
            18 * ((m + 1 + 1 : ℕ) : ℝ) := add_le_add hmul le_rfl
      _ = 18 * ((m + 1 : ℕ) : ℝ) *
            (√(((m + 1 + 1 : ℕ) : ℝ) / ((m + 1 : ℕ) : ℝ)) * ((m + 1 : ℕ) : ℝ)) +
          18 * ((m + 1 + 1 : ℕ) : ℝ) := by ring
      _ ≤ 18 * ((m + 1 : ℕ) : ℝ) * ((m + 1 + 1 : ℕ) : ℝ) +
            18 * ((m + 1 + 1 : ℕ) : ℝ) :=
          add_le_add
            (mul_le_mul_of_nonneg_left hsqrt_le (mul_nonneg (by norm_num : (0 : ℝ) ≤ 18) hm1R.le))
            le_rfl
      _ = 18 * ((m + 1 + 1 : ℕ) : ℝ) ^ 2 := by push_cast; ring

/-! ### 3. Stacked quartic Frobenius error, `3 ε` energy perturbation, and order-`h` truncation -/

/-- **Cauchy–Schwarz squared-energy `ℓ¹` perturbation bound** (`prism §5`):
if `∑_{a ∈ S} z_a² ≤ 1` and `∑_{a ∈ S} (ẑ_a - z_a)² ≤ ε²` with `0 ≤ ε ≤ 1`,
then `∑_{a ∈ S} |ẑ_a² - z_a²| ≤ 3 ε`. -/
theorem sum_abs_sq_sub_sq_le_three_mul {α : Type*} (S : Finset α)
    (z_hat z : α → ℝ) {ε : ℝ} (hε0 : 0 ≤ ε) (hε1 : ε ≤ 1)
    (hz : ∑ a ∈ S, z a ^ 2 ≤ 1)
    (herr : ∑ a ∈ S, (z_hat a - z a) ^ 2 ≤ ε ^ 2) :
    ∑ a ∈ S, |z_hat a ^ 2 - z a ^ 2| ≤ 3 * ε := by
  let δ : α → ℝ := fun a ↦ z_hat a - z a
  have hcross : ∑ a ∈ S, z a * δ a ≤ ε := by
    refine le_of_sq_le_sq ?_ hε0
    calc (∑ a ∈ S, z a * δ a) ^ 2
        ≤ (∑ a ∈ S, z a ^ 2) * (∑ a ∈ S, δ a ^ 2) := sum_mul_sq_le_sq_mul_sq S z δ
      _ ≤ 1 * ε ^ 2 := mul_le_mul hz herr (sum_nonneg fun _ _ ↦ sq_nonneg _) zero_le_one
      _ = ε ^ 2 := one_mul _
  have hplus : ∑ a ∈ S, (z_hat a + z a) ^ 2 ≤ 9 := by
    have hexp : ∑ a ∈ S, (z_hat a + z a) ^ 2 =
        4 * (∑ a ∈ S, z a ^ 2) + 4 * (∑ a ∈ S, z a * δ a) + ∑ a ∈ S, δ a ^ 2 := by
      rw [mul_sum, mul_sum, ← sum_add_distrib, ← sum_add_distrib]
      exact sum_congr rfl fun a _ ↦ by dsimp only [δ]; ring
    rw [hexp]
    nlinarith [hε0, hε1]
  refine le_of_sq_le_sq ?_ (by positivity)
  have hrew : ∑ a ∈ S, |z_hat a ^ 2 - z a ^ 2| =
      ∑ a ∈ S, |δ a| * |z_hat a + z a| := by
    refine sum_congr rfl fun a _ ↦ ?_
    dsimp only [δ]; rw [← abs_mul]; congr 1; ring
  rw [hrew]
  calc (∑ a ∈ S, |δ a| * |z_hat a + z a|) ^ 2
      ≤ (∑ a ∈ S, |δ a| ^ 2) * (∑ a ∈ S, |z_hat a + z a| ^ 2) :=
        sum_mul_sq_le_sq_mul_sq S (fun a ↦ |δ a|) (fun a ↦ |z_hat a + z a|)
    _ = (∑ a ∈ S, δ a ^ 2) * (∑ a ∈ S, (z_hat a + z a) ^ 2) := by simp only [sq_abs]
    _ ≤ ε ^ 2 * 9 := mul_le_mul herr hplus (sum_nonneg fun _ _ ↦ sq_nonneg _) (sq_nonneg ε)
    _ = (3 * ε) ^ 2 := by ring

/-- Fiberwise / bucketed corollary of `sum_abs_sq_sub_sq_le_three_mul`: grouping indices `a ∈ S`
by any map `proj : α → β` preserves the `3 ε` `ℓ¹` bound across buckets `b ∈ T`. -/
theorem sum_fiber_abs_sq_sub_sq_le_three_mul {α β : Type*} [DecidableEq β]
    (S : Finset α) (T : Finset β) (proj : α → β)
    (z_hat z : α → ℝ) {ε : ℝ} (hε0 : 0 ≤ ε) (hε1 : ε ≤ 1)
    (hz : ∑ a ∈ S, z a ^ 2 ≤ 1)
    (herr : ∑ a ∈ S, (z_hat a - z a) ^ 2 ≤ ε ^ 2) :
    ∑ b ∈ T,
      |(∑ a ∈ S.filter (fun a ↦ proj a = b), z_hat a ^ 2) -
        (∑ a ∈ S.filter (fun a ↦ proj a = b), z a ^ 2)| ≤ 3 * ε := by
  have hfib : ∑ b ∈ T, ∑ a ∈ S.filter (fun a ↦ proj a = b), |z_hat a ^ 2 - z a ^ 2| ≤
      ∑ a ∈ S, |z_hat a ^ 2 - z a ^ 2| := by
    have heq : ∀ b ∈ T,
        S.filter (fun a ↦ proj a = b) =
          (S.filter (fun a ↦ proj a ∈ T)).filter (fun a ↦ proj a = b) := by
      intro b hb
      ext a
      simp only [mem_filter]
      exact ⟨fun ⟨h1, h2⟩ ↦ ⟨⟨h1, h2.symm ▸ hb⟩, h2⟩, fun ⟨⟨h1, _⟩, h2⟩ ↦ ⟨h1, h2⟩⟩
    rw [sum_congr rfl fun b hb ↦ by rw [heq b hb]]
    rw [sum_fiberwise_of_maps_to (fun a ha ↦ (mem_filter.1 ha).2)]
    exact sum_le_sum_of_subset_of_nonneg (filter_subset _ S) fun _ _ _ ↦ abs_nonneg _
  refine (sum_le_sum fun b _ ↦ ?_).trans
    (hfib.trans (sum_abs_sq_sub_sq_le_three_mul S z_hat z hε0 hε1 hz herr))
  rw [← sum_sub_distrib]
  exact abs_sum_le_sum_abs _ _

/-- Executable attenuation power table `atten[0] = B`, `atten[d + 1] = mulFixed B atten[d] nu_int`
matching lines 244–245 of `rotate.cpp`. -/
def dyadicAtten (B nu_int : ℤ) : ℕ → ℤ
  | 0 => B
  | d + 1 => mulFixed B (dyadicAtten B nu_int d) nu_int

lemma abs_dyadicAtten_le {B : ℤ} (hB : 0 ≤ B) (nu_int : ℤ) :
    ∀ d : ℕ, |dyadicAtten B nu_int d| ≤ B
  | 0 => by simp [dyadicAtten, abs_of_nonneg hB]
  | d + 1 => abs_mulFixed_le hB _ _

lemma abs_dyadicAtten_sub_pow_le {B H : ℤ} (hH : 0 < H) (hB : B = 2 * H)
    {nu₀ : ℝ} (hnu1 : |nu₀| ≤ 1) {nu_int : ℤ} (hnu_abs : |nu_int| ≤ B)
    (hnu_err : |((nu_int : ℤ) : ℝ) / (B : ℝ) - nu₀| ≤ 1 / (B : ℝ)) :
    ∀ d : ℕ, |((dyadicAtten B nu_int d : ℤ) : ℝ) / (B : ℝ) - nu₀ ^ d| ≤
      (2 * (d : ℝ)) / (B : ℝ)
  | 0 => by
    have hBR : (0 : ℝ) < (B : ℝ) := Int.cast_pos.2 (by omega)
    simp [dyadicAtten, div_self hBR.ne']
  | d + 1 => by
    have hBp : 0 < B := by omega
    have hBR : (0 : ℝ) < (B : ℝ) := Int.cast_pos.2 hBp
    have ih := abs_dyadicAtten_sub_pow_le hH hB hnu1 hnu_abs hnu_err d
    set a_d := dyadicAtten B nu_int d
    have hpow_d : |nu₀ ^ d| ≤ 1 := by
      rw [abs_pow]; exact pow_le_one₀ (abs_nonneg _) hnu1
    have hpow_succ : |nu₀ ^ (d + 1)| ≤ 1 := by
      rw [abs_pow]; exact pow_le_one₀ (abs_nonneg _) hnu1
    have h1 := abs_roundFixed_sub_target_le hH hB (a_d * nu_int)
      (abs_le.1 hpow_succ).1 (abs_le.1 hpow_succ).2
    have hnu_div1 : |((nu_int : ℤ) : ℝ) / (B : ℝ)| ≤ 1 := by
      rw [abs_div, abs_of_pos hBR, div_le_one hBR, ← Int.cast_abs]; exact Int.cast_le.2 hnu_abs
    have hrew : (((a_d * nu_int : ℤ) : ℝ) / ((B : ℝ) ^ 2)) - nu₀ ^ (d + 1) =
        (((a_d : ℤ) : ℝ) / (B : ℝ) - nu₀ ^ d) * (((nu_int : ℤ) : ℝ) / (B : ℝ)) +
          nu₀ ^ d * (((nu_int : ℤ) : ℝ) / (B : ℝ) - nu₀) := by
      rw [pow_succ]; push_cast; field_simp; ring
    have h2 : |(((a_d * nu_int : ℤ) : ℝ) / ((B : ℝ) ^ 2)) - nu₀ ^ (d + 1)| ≤
        (2 * (d : ℝ) + 1) / (B : ℝ) := by
      rw [hrew]
      refine (abs_add_le _ _).trans ?_
      rw [abs_mul, abs_mul]
      have p1 := mul_le_mul ih hnu_div1 (abs_nonneg _) (by positivity)
      have p2 := mul_le_mul hpow_d hnu_err (abs_nonneg _) zero_le_one
      exact (add_le_add p1 p2).trans_eq (by ring)
    change |((roundFixed B (a_d * nu_int) : ℤ) : ℝ) / (B : ℝ) - nu₀ ^ (d + 1)| ≤ _
    refine (h1.trans (add_le_add h2 le_rfl)).trans ?_
    have hinv : (0 : ℝ) ≤ 1 / (B : ℝ) := by positivity
    push_cast
    linarith [show (2 * (d : ℝ) + 1) / (B : ℝ) + 1 / (2 * (B : ℝ)) =
        (2 * (d : ℝ) + 3 / 2) * (1 / (B : ℝ)) by ring,
      show 2 * ((d : ℝ) + 1) / (B : ℝ) = (2 * (d : ℝ) + 2) * (1 / (B : ℝ)) by ring]

/-- Executable grade-`k` attenuated Wick matrix matching lines 252–257 of `rotate.cpp`. -/
def dyadicQuarticWick (B : ℤ) (band : ℕ → ℕ → ℕ → ℤ) (atten : ℕ → ℤ) (k i j : ℕ) : ℤ :=
  if i ≤ k + 1 ∧ j ≤ k ∧ j ≤ i + 15 ∧ i ≤ j + 17 then
    mulFixed B (band (i + 15 - j) (min i j) (min (k + 1 - i) (k - j)))
      (atten (2 * k + 1 - i - j))
  else 0

/-- Exact grade-`k` attenuated Wick matrix `M_true(i - j + 15, min i j, min (k+1-i) (k-j)) ν₀^d`. -/
def exactQuarticWick (M_true : ℕ → ℕ → ℕ → ℝ) (nu₀ : ℝ) (k i j : ℕ) : ℝ :=
  if i ≤ k + 1 ∧ j ≤ k ∧ j ≤ i + 15 ∧ i ≤ j + 17 then
    M_true (i + 15 - j) (min i j) (min (k + 1 - i) (k - j)) * nu₀ ^ (2 * k + 1 - i - j)
  else 0

/-- Executable two-sided symmetric-power rotation at grade `k < N` on retained coordinates
`p₂ ≤ k + 1`, `q₂ ≤ k`, `k + p₂ + q₂ < N`, matching lines 265–275 of `rotate.cpp`. -/
def dyadicQuarticRot (B : ℤ) (N : ℕ) (U_int W_int : ℕ → ℕ → ℕ → ℤ) (k p₂ q₂ : ℕ) : ℤ :=
  if k < N ∧ p₂ ≤ k + 1 ∧ q₂ ≤ k ∧ k + p₂ + q₂ < N then
    roundFixed B (∑ j ∈ range (k + 1),
      roundFixed B (∑ i ∈ range (k + 2), W_int k i j * U_int (k + 1) p₂ i) * U_int k q₂ j)
  else 0

/-- Exact two-sided symmetric-power rotation `(U_{k+1} G^{(k)} U_k^T)_{p₂, q₂}` on retained
coordinates `k < N`, `p₂ ≤ k + 1`, `q₂ ≤ k`, `k + p₂ + q₂ < N`. -/
def exactQuarticRot (N : ℕ) (ct st : ℝ) (G_true : ℕ → ℕ → ℕ → ℝ) (k p₂ q₂ : ℕ) : ℝ :=
  if k < N ∧ p₂ ≤ k + 1 ∧ q₂ ≤ k ∧ k + p₂ + q₂ < N then
    ∑ j ∈ range (k + 1),
      (∑ i ∈ range (k + 2), G_true k i j * uSym ct st (k + 1) p₂ i) * uSym ct st k q₂ j
  else 0

/-- Injectivity of the `(k, i, j) ↦ (i + 15 - j, min i j, min (k + 1 - i) (k - j))` band lookup
embeds any nonnegative grade-stacked sum into the 33 upper-triangular mode tables. -/
private lemma sum_quartic_band_le {N : ℕ} (F : ℕ → ℕ → ℕ → ℝ)
    (hF0 : ∀ m < 33, ∀ p < N, ∀ q < N, 0 ≤ F m p q) :
    ∑ k ∈ range N, ∑ i ∈ range (k + 2), ∑ j ∈ range (k + 1),
        (if j ≤ i + 15 ∧ i ≤ j + 17 then
          F (i + 15 - j) (min i j) (min (k + 1 - i) (k - j))
        else 0) ≤
      ∑ m ∈ range 33, ∑ p ∈ range N, ∑ q ∈ range N, F m p q := by
  let Dom : Finset (ℕ × ℕ × ℕ) :=
    (range N ×ˢ (range (N + 2) ×ˢ range (N + 1))).filter fun t ↦
      t.2.1 ≤ t.1 + 1 ∧ t.2.2 ≤ t.1 ∧ t.2.2 ≤ t.2.1 + 15 ∧ t.2.1 ≤ t.2.2 + 17
  let Cod : Finset (ℕ × ℕ × ℕ) := range 33 ×ˢ (range N ×ˢ range N)
  let φ : ℕ × ℕ × ℕ → ℕ × ℕ × ℕ := fun t ↦
    (t.2.1 + 15 - t.2.2, min t.2.1 t.2.2, min (t.1 + 1 - t.2.1) (t.1 - t.2.2))
  let F_tup : ℕ × ℕ × ℕ → ℝ := fun y ↦ F y.1 y.2.1 y.2.2
  have hlhs : ∑ k ∈ range N, ∑ i ∈ range (k + 2), ∑ j ∈ range (k + 1),
        (if j ≤ i + 15 ∧ i ≤ j + 17 then
          F (i + 15 - j) (min i j) (min (k + 1 - i) (k - j))
        else 0) =
      ∑ t ∈ Dom, F_tup (φ t) := by
    have h1 : ∑ k ∈ range N, ∑ i ∈ range (k + 2), ∑ j ∈ range (k + 1),
          (if j ≤ i + 15 ∧ i ≤ j + 17 then
            F (i + 15 - j) (min i j) (min (k + 1 - i) (k - j))
          else 0) =
        ∑ k ∈ range N, ∑ i ∈ range (N + 2), ∑ j ∈ range (N + 1),
          (if i ≤ k + 1 ∧ j ≤ k ∧ j ≤ i + 15 ∧ i ≤ j + 17 then
            F (i + 15 - j) (min i j) (min (k + 1 - i) (k - j))
          else 0) := by
      refine sum_congr rfl fun k hk ↦ ?_
      have hkN : k < N := mem_range.1 hk
      have hi_ext : ∑ i ∈ range (k + 2), ∑ j ∈ range (k + 1),
            (if j ≤ i + 15 ∧ i ≤ j + 17 then
              F (i + 15 - j) (min i j) (min (k + 1 - i) (k - j))
            else 0) =
          ∑ i ∈ range (k + 2), ∑ j ∈ range (N + 1),
            (if i ≤ k + 1 ∧ j ≤ k ∧ j ≤ i + 15 ∧ i ≤ j + 17 then
              F (i + 15 - j) (min i j) (min (k + 1 - i) (k - j))
            else 0) := by
        refine sum_congr rfl fun i hi ↦ ?_
        have hik : i ≤ k + 1 := Nat.lt_succ_iff.1 (mem_range.1 hi)
        refine (sum_congr rfl fun j hj ↦ ?_).trans
          (sum_subset (range_subset_range.2 (by omega)) fun j _ hjnot ↦ ?_)
        · have hjk : j ≤ k := Nat.lt_succ_iff.1 (mem_range.1 hj)
          split_ifs with h1 h2 <;> first | rfl | omega
        · have hjk : ¬(j ≤ k) := by rw [mem_range] at hjnot; omega
          simp [hjk]
      rw [hi_ext]
      refine sum_subset (range_subset_range.2 (by omega)) fun i _ hinot ↦ ?_
      have hik : ¬(i ≤ k + 1) := by rw [mem_range] at hinot; omega
      simp [hik]
    rw [h1]
    dsimp only [Dom, F_tup, φ]
    rw [sum_filter]
    simp_rw [sum_product]
  have hrhs : ∑ m ∈ range 33, ∑ p ∈ range N, ∑ q ∈ range N, F m p q =
      ∑ y ∈ Cod, F_tup y := by
    dsimp only [Cod, F_tup]; simp_rw [sum_product]
  rw [hlhs, hrhs]
  have hmaps : ∀ t ∈ Dom, φ t ∈ Cod := fun t ht ↦ by
    simp only [Dom, mem_filter, mem_product, mem_range] at ht
    obtain ⟨⟨hk, _, _⟩, hik, hjk, h1, h2⟩ := ht
    simp only [Cod, φ, mem_product, mem_range]
    exact ⟨by omega, by omega, by omega⟩
  have hinj : Set.InjOn φ (Dom : Set (ℕ × ℕ × ℕ)) := by
    intro ⟨k₁, i₁, j₁⟩ h₁ ⟨k₂, i₂, j₂⟩ h₂ heq
    simp only [Dom, Finset.mem_coe, mem_filter, mem_product, mem_range] at h₁ h₂
    obtain ⟨⟨_, _, _⟩, hi₁, hj₁, h1a, h1b⟩ := h₁
    obtain ⟨⟨_, _, _⟩, hi₂, hj₂, h2a, h2b⟩ := h₂
    simp only [φ, Prod.mk.injEq] at heq
    obtain ⟨hm, hp, hq⟩ := heq
    have hkk : k₁ = k₂ ∧ i₁ = i₂ ∧ j₁ = j₂ := by omega
    simp [hkk.1, hkk.2.1, hkk.2.2]
  rw [← sum_image hinj]
  refine sum_le_sum_of_subset_of_nonneg (image_subset_iff.2 hmaps) fun y hy _ ↦ ?_
  simp only [Cod, mem_product, mem_range] at hy
  exact hF0 y.1 hy.1 y.2.1 hy.2.1 y.2.2 hy.2.2

/-- Total entries `∑_{k < N} (k + 2) * (k + 1)` across grades `0 ≤ k < N` satisfies
`9 * ∑_{k < N} (k + 2) * (k + 1) ≤ 4 * (4 * N ^ 2) ^ 2` (`(3 / 2) √S_N ≤ 4 N²`). -/
private lemma nine_mul_sum_grade_entries_le (N : ℕ) :
    9 * ∑ k ∈ range N, (k + 2) * (k + 1) ≤ 4 * (4 * N ^ 2) ^ 2 := by
  induction N with
  | zero => simp
  | succ m ih =>
    rw [sum_range_succ, mul_add]
    have hle : 4 * (4 * m ^ 2) ^ 2 + 9 * ((m + 2) * (m + 1)) ≤
        4 * (4 * (m + 1) ^ 2) ^ 2 := by
      nlinarith [sq_nonneg m]
    exact (Nat.add_le_add_right ih _).trans hle

/-- **Master stacked quartic Frobenius & squared-energy `ℓ¹` error theorem**
(`prism §5`, `check.py` `check_errors`):
bounds the stacked Frobenius error of `dyadicQuarticRot` by
`(6 * M_err + 4 * N + 4 * R_err + 4 * N ^ 2) / B` and the resulting bucketed grade-antidiagonal
squared-energy `ℓ¹` error by `3 * ((6 * M_err + 4 * N + 4 * R_err + 4 * N ^ 2) / B)`. -/
theorem quartic_energy_l1_err_le {B H : ℤ} (hH : 0 < H) (hB : B = 2 * H)
    {N M_err R_err : ℕ}
    (hB_large : ((6 * M_err + 4 * N + 4 * R_err + 4 * N ^ 2 : ℕ) : ℝ) ≤ (B : ℝ))
    {ct st nu₀ : ℝ} (hcs : ct ^ 2 + st ^ 2 = 1) (hnu1 : |nu₀| ≤ 1)
    {nu_int : ℤ} (hnu_abs : |nu_int| ≤ B)
    (hnu_err : |((nu_int : ℤ) : ℝ) / (B : ℝ) - nu₀| ≤ 1 / (B : ℝ))
    {M_true : ℕ → ℕ → ℕ → ℝ} {band : ℕ → ℕ → ℕ → ℤ}
    (hM_norm : ∑ m ∈ range 33, frobSq N N (M_true m) ≤ 1)
    (hband_err : ∀ m < 33,
      frobNorm N N (fun p q ↦ ((band m p q : ℤ) : ℝ) / (B : ℝ) - M_true m p q) ≤
        (M_err : ℝ) / (B : ℝ))
    {U_int : ℕ → ℕ → ℕ → ℤ}
    (hU_err : ∀ n ≤ N,
      frobNorm (n + 1) (n + 1) (fun i j ↦ ((U_int n i j : ℤ) : ℝ) / (B : ℝ) - uSym ct st n i j) ≤
        (R_err : ℝ) / (B : ℝ)) :
    let W_int := dyadicQuarticWick B band (dyadicAtten B nu_int)
    let G_true := exactQuarticWick M_true nu₀
    let Z_dyad := fun k p₂ q₂ ↦ ((dyadicQuarticRot B N U_int W_int k p₂ q₂ : ℤ) : ℝ) / (B : ℝ)
    let Z_true := exactQuarticRot N ct st G_true
    (∑ k ∈ range N, frobSq (k + 2) (k + 1) (fun p₂ q₂ ↦ Z_dyad k p₂ q₂ - Z_true k p₂ q₂) ≤
      (((6 * M_err + 4 * N + 4 * R_err + 4 * N ^ 2 : ℕ) : ℝ) / (B : ℝ)) ^ 2) ∧
    (∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)),
      |(∑ p₂ ∈ range (k + 2), ∑ q₂ ∈ range (k + 1),
          if p₂ + q₂ = v then Z_dyad k p₂ q₂ ^ 2 else 0) -
        (∑ p₂ ∈ range (k + 2), ∑ q₂ ∈ range (k + 1),
          if p₂ + q₂ = v then Z_true k p₂ q₂ ^ 2 else 0)| ≤
      3 * (((6 * M_err + 4 * N + 4 * R_err + 4 * N ^ 2 : ℕ) : ℝ) / (B : ℝ))) := by
  intro W_int G_true Z_dyad Z_true
  have hBp : 0 < B := by omega
  have hBR : (0 : ℝ) < (B : ℝ) := Int.cast_pos.2 hBp
  -- Stack index set `S_all` of `(k, i, j)` with `k < N`, `i < k + 2`, `j < k + 1`
  let S_all : Finset (ℕ × ℕ × ℕ) :=
    (range N ×ˢ (range (N + 2) ×ˢ range (N + 1))).filter fun t ↦
      t.2.1 < t.1 + 2 ∧ t.2.2 < t.1 + 1
  have hsum_S : ∀ f : ℕ → ℕ → ℕ → ℝ,
      ∑ k ∈ range N, ∑ i ∈ range (k + 2), ∑ j ∈ range (k + 1), f k i j =
        ∑ t ∈ S_all, f t.1 t.2.1 t.2.2 := fun f ↦ by
    have h1 : ∑ k ∈ range N, ∑ i ∈ range (k + 2), ∑ j ∈ range (k + 1), f k i j =
        ∑ k ∈ range N, ∑ i ∈ range (N + 2), ∑ j ∈ range (N + 1),
          if i < k + 2 ∧ j < k + 1 then f k i j else 0 := by
      refine sum_congr rfl fun k hk ↦ ?_
      have hkN : k < N := mem_range.1 hk
      have hj_ext : ∀ i < k + 2, ∑ j ∈ range (k + 1), f k i j =
          ∑ j ∈ range (N + 1), if i < k + 2 ∧ j < k + 1 then f k i j else 0 := fun i hi ↦ by
        refine (sum_congr rfl fun j hj ↦ ?_).trans
          (sum_subset (range_subset_range.2 (by omega)) fun j _ hjnot ↦ ?_)
        · rw [ite_eq_left ⟨hi, mem_range.1 hj⟩]
        · rw [mem_range] at hjnot
          exact ite_eq_right fun h ↦ hjnot h.2
      rw [sum_congr rfl fun i hi ↦ hj_ext i (mem_range.1 hi)]
      refine sum_subset (range_subset_range.2 (by omega)) fun i _ hinot ↦ ?_
      rw [mem_range] at hinot
      exact sum_eq_zero fun j _ ↦ ite_eq_right fun h ↦ hinot h.1
    rw [h1]
    dsimp only [S_all]
    rw [sum_filter]
    simp_rw [sum_product]
  -- Stack norm helper `stackNorm A = √(∑_{k < N} frobSq (k + 2) (k + 1) (A k))`
  let stackSq : (ℕ → ℕ → ℕ → ℝ) → ℝ := fun A ↦
    ∑ k ∈ range N, frobSq (k + 2) (k + 1) (A k)
  let stackNorm : (ℕ → ℕ → ℕ → ℝ) → ℝ := fun A ↦ √(stackSq A)
  have hstackSq_nonneg : ∀ A, 0 ≤ stackSq A := fun A ↦
    sum_nonneg fun k _ ↦ frobSq_nonneg (k + 2) (k + 1) (A k)
  have hstackNorm_nonneg : ∀ A, 0 ≤ stackNorm A := fun _ ↦ Real.sqrt_nonneg _
  have hstackNorm_le_iff : ∀ {A c}, 0 ≤ c → (stackNorm A ≤ c ↔ stackSq A ≤ c ^ 2) :=
    fun {_ _} hc ↦ Real.sqrt_le_left hc
  have hstack_add : ∀ A B,
      stackNorm (fun k i j ↦ A k i j + B k i j) ≤ stackNorm A + stackNorm B := fun A B ↦ by
    rw [hstackNorm_le_iff (add_nonneg (hstackNorm_nonneg A) (hstackNorm_nonneg B))]
    have hA_eq : stackSq A = ∑ t ∈ S_all, A t.1 t.2.1 t.2.2 ^ 2 := hsum_S _
    have hB_eq : stackSq B = ∑ t ∈ S_all, B t.1 t.2.1 t.2.2 ^ 2 := hsum_S _
    have hAB_eq : stackSq (fun k i j ↦ A k i j + B k i j) =
        ∑ t ∈ S_all, (A t.1 t.2.1 t.2.2 + B t.1 t.2.1 t.2.2) ^ 2 := hsum_S _
    have hcs_S : ∑ t ∈ S_all, A t.1 t.2.1 t.2.2 * B t.1 t.2.1 t.2.2 ≤
        stackNorm A * stackNorm B := by
      refine le_of_sq_le_sq ?_ (mul_nonneg (hstackNorm_nonneg A) (hstackNorm_nonneg B))
      rw [mul_pow, Real.sq_sqrt (hstackSq_nonneg A), Real.sq_sqrt (hstackSq_nonneg B), hA_eq, hB_eq]
      exact sum_mul_sq_le_sq_mul_sq S_all (fun t ↦ A t.1 t.2.1 t.2.2) (fun t ↦ B t.1 t.2.1 t.2.2)
    have hexp : ∑ t ∈ S_all, (A t.1 t.2.1 t.2.2 + B t.1 t.2.1 t.2.2) ^ 2 =
        (∑ t ∈ S_all, A t.1 t.2.1 t.2.2 ^ 2) + (∑ t ∈ S_all, B t.1 t.2.1 t.2.2 ^ 2) +
          2 * ∑ t ∈ S_all, A t.1 t.2.1 t.2.2 * B t.1 t.2.1 t.2.2 := by
      rw [mul_sum, ← sum_add_distrib, ← sum_add_distrib]
      exact sum_congr rfl fun t _ ↦ by ring
    rw [hAB_eq, hexp, ← hA_eq, ← hB_eq, add_sq,
      Real.sq_sqrt (hstackSq_nonneg A), Real.sq_sqrt (hstackSq_nonneg B)]
    linarith
  have hstack_pt : ∀ {A B},
      (∀ k < N, ∀ i < k + 2, ∀ j < k + 1, |A k i j| ≤ |B k i j|) →
      stackNorm A ≤ stackNorm B := fun {A B} hpt ↦ by
    refine Real.sqrt_le_sqrt (sum_le_sum fun k hk ↦ sum_le_sum fun i hi ↦ sum_le_sum fun j hj ↦ ?_)
    rw [← sq_abs (A k i j), ← sq_abs (B k i j)]
    exact pow_le_pow_left₀ (abs_nonneg _)
      (hpt k (mem_range.1 hk) i (mem_range.1 hi) j (mem_range.1 hj)) 2
  -- Half-ULP constant stack norm `r_half = √(∑_{k < N} (k+2)(k+1)) / (2 B)`, `3 r_half ≤ 4 N² / B`
  let S_cnt : ℕ := ∑ k ∈ range N, (k + 2) * (k + 1)
  let r_half : ℝ := √(S_cnt : ℝ) / (2 * (B : ℝ))
  have hr_half_nonneg : 0 ≤ r_half := by positivity
  have hthree_rhalf : 3 * r_half ≤ ((4 * N ^ 2 : ℕ) : ℝ) / (B : ℝ) := by
    dsimp only [r_half]
    have h1 : 3 * (√(S_cnt : ℝ) / (2 * (B : ℝ))) = (3 * √(S_cnt : ℝ) / 2) / (B : ℝ) := by ring
    rw [h1]
    refine div_le_div_of_nonneg_right ?_ hBR.le
    rw [div_le_iff₀ (by norm_num : (0 : ℝ) < 2)]
    have hsq : (3 * √(S_cnt : ℝ)) ^ 2 ≤ (((4 * N ^ 2 : ℕ) : ℝ) * 2) ^ 2 := by
      rw [mul_pow, Real.sq_sqrt (Nat.cast_nonneg _)]
      have h9 := nine_mul_sum_grade_entries_le N
      have h9R : (9 : ℝ) * (S_cnt : ℝ) ≤ 4 * ((4 * N ^ 2 : ℕ) : ℝ) ^ 2 := by exact_mod_cast h9
      linarith
    exact le_of_sq_le_sq hsq (by positivity)
  have hstack_const_half : stackNorm (fun _ _ _ ↦ 1 / (2 * (B : ℝ))) = r_half := by
    dsimp only [stackNorm, stackSq, frobSq, r_half, S_cnt]
    have hsum_c : ∑ k ∈ range N, ∑ _i ∈ range (k + 2), ∑ _j ∈ range (k + 1),
        (1 / (2 * (B : ℝ))) ^ 2 = (S_cnt : ℝ) / (2 * (B : ℝ)) ^ 2 := by
      dsimp only [S_cnt]
      rw [Nat.cast_sum, sum_div]
      refine sum_congr rfl fun k _ ↦ ?_
      simp only [sum_const, card_range, nsmul_eq_mul, Nat.cast_mul]; ring
    rw [hsum_c, Real.sqrt_div (Nat.cast_nonneg _), Real.sqrt_sq (by positivity)]
  -- Step 1: Unattenuated & attenuated exact norms `≤ 1`, and `|G_true k i j| ≤ 1`
  let G₀ : ℕ → ℕ → ℕ → ℝ := fun k i j ↦
    if i ≤ k + 1 ∧ j ≤ k ∧ j ≤ i + 15 ∧ i ≤ j + 17 then
      M_true (i + 15 - j) (min i j) (min (k + 1 - i) (k - j))
    else 0
  have hG0_sq : stackSq G₀ ≤ 1 := by
    refine (le_trans ?_ (sum_quartic_band_le (fun m p q ↦ M_true m p q ^ 2)
      (fun _ _ _ _ _ _ ↦ sq_nonneg _))).trans hM_norm
    refine sum_le_sum fun k _ ↦ sum_le_sum fun i hi ↦ sum_le_sum fun j hj ↦ ?_
    have hik : i ≤ k + 1 := Nat.lt_succ_iff.1 (mem_range.1 hi)
    have hjk : j ≤ k := Nat.lt_succ_iff.1 (mem_range.1 hj)
    dsimp only [G₀]
    split_ifs with h1 h2
    · exact le_rfl
    · exfalso; exact h2 ⟨h1.2.2.1, h1.2.2.2⟩
    · rw [zero_pow (by norm_num)]; exact sq_nonneg _
    · rw [zero_pow (by norm_num)]
  have hGtrue_sq : stackSq G_true ≤ 1 := by
    refine (sum_le_sum fun k _ ↦ sum_le_sum fun i _ ↦ sum_le_sum fun j _ ↦ ?_).trans hG0_sq
    dsimp only [G_true, exactQuarticWick, G₀]
    split_ifs with h
    · rw [mul_pow, ← sq_abs (nu₀ ^ _), abs_pow]
      have hp1 : |nu₀| ^ (2 * k + 1 - i - j) ≤ 1 := pow_le_one₀ (abs_nonneg _) hnu1
      have hp2 : (|nu₀| ^ (2 * k + 1 - i - j)) ^ 2 ≤ 1 := pow_le_one₀ (by positivity) hp1
      exact (mul_le_mul_of_nonneg_left hp2 (sq_nonneg _)).trans_eq (mul_one _)
    · exact le_rfl
  have hGtrue_norm : stackNorm G_true ≤ 1 := by
    rwa [hstackNorm_le_iff zero_le_one, one_pow]
  have hGtrue_entry1 : ∀ k < N, ∀ i < k + 2, ∀ j < k + 1, |G_true k i j| ≤ 1 := by
    intro k hk i hi j hj
    have hsq_le : G_true k i j ^ 2 ≤ stackSq G_true := by
      have h1 : G_true k i j ^ 2 ≤ ∑ j' ∈ range (k + 1), G_true k i j' ^ 2 :=
        single_le_sum (fun _ _ ↦ sq_nonneg _) (mem_range.2 hj)
      have h2 : ∑ j' ∈ range (k + 1), G_true k i j' ^ 2 ≤ frobSq (k + 2) (k + 1) (G_true k) :=
        single_le_sum (fun _ _ ↦ sum_nonneg fun _ _ ↦ sq_nonneg _) (mem_range.2 hi)
      have h3 : frobSq (k + 2) (k + 1) (G_true k) ≤ stackSq G_true :=
        single_le_sum (fun k' _ ↦ frobSq_nonneg (k' + 2) (k' + 1) (G_true k')) (mem_range.2 hk)
      exact h1.trans (h2.trans h3)
    exact abs_le_one_iff_mul_self_le_one.2 (by simpa only [sq] using hsq_le.trans hGtrue_sq)
  -- Step 2: `W_comp = W_int / B` error `≤ (6 * M_err + 4 * N) / B + r_half`
  let W_comp : ℕ → ℕ → ℕ → ℝ := fun k i j ↦ ((W_int k i j : ℤ) : ℝ) / (B : ℝ)
  let E_mode : ℕ → ℕ → ℕ → ℝ := fun k i j ↦
    if i ≤ k + 1 ∧ j ≤ k ∧ j ≤ i + 15 ∧ i ≤ j + 17 then
      |((band (i + 15 - j) (min i j) (min (k + 1 - i) (k - j)) : ℤ) : ℝ) / (B : ℝ) -
        M_true (i + 15 - j) (min i j) (min (k + 1 - i) (k - j))|
    else 0
  let E_att : ℕ → ℕ → ℕ → ℝ := fun k i j ↦ ((4 * N : ℕ) : ℝ) / (B : ℝ) * |G₀ k i j|
  have hEmode_norm : stackNorm E_mode ≤ ((6 * M_err : ℕ) : ℝ) / (B : ℝ) := by
    rw [hstackNorm_le_iff (by positivity)]
    have hle1 : stackSq E_mode ≤
        ∑ m ∈ range 33, frobSq N N
          (fun p q ↦ ((band m p q : ℤ) : ℝ) / (B : ℝ) - M_true m p q) := by
      refine le_trans ?_ (sum_quartic_band_le
        (fun m p q ↦ (((band m p q : ℤ) : ℝ) / (B : ℝ) - M_true m p q) ^ 2)
        (fun _ _ _ _ _ _ ↦ sq_nonneg _))
      refine sum_le_sum fun k _ ↦ sum_le_sum fun i hi ↦ sum_le_sum fun j hj ↦ ?_
      have hik : i ≤ k + 1 := Nat.lt_succ_iff.1 (mem_range.1 hi)
      have hjk : j ≤ k := Nat.lt_succ_iff.1 (mem_range.1 hj)
      dsimp only [E_mode]
      split_ifs with h1 h2
      · rw [sq_abs]
      · exfalso; exact h2 ⟨h1.2.2.1, h1.2.2.2⟩
      · rw [zero_pow (by norm_num)]; exact sq_nonneg _
      · rw [zero_pow (by norm_num)]
    refine hle1.trans ?_
    calc ∑ m ∈ range 33, frobSq N N
            (fun p q ↦ ((band m p q : ℤ) : ℝ) / (B : ℝ) - M_true m p q)
        ≤ ∑ _m ∈ range 33, ((M_err : ℝ) / (B : ℝ)) ^ 2 :=
          sum_le_sum fun m hm ↦
            (frobNorm_le_iff (by positivity)).1 (hband_err m (mem_range.1 hm))
      _ = 33 * ((M_err : ℝ) / (B : ℝ)) ^ 2 := by simp [nsmul_eq_mul]
      _ ≤ 36 * ((M_err : ℝ) / (B : ℝ)) ^ 2 :=
          mul_le_mul_of_nonneg_right (by norm_num) (sq_nonneg _)
      _ = (((6 * M_err : ℕ) : ℝ) / (B : ℝ)) ^ 2 := by push_cast; ring
  have hEatt_norm : stackNorm E_att ≤ ((4 * N : ℕ) : ℝ) / (B : ℝ) := by
    rw [hstackNorm_le_iff (by positivity)]
    have heq : stackSq E_att = (((4 * N : ℕ) : ℝ) / (B : ℝ)) ^ 2 * stackSq G₀ := by
      dsimp only [stackSq, frobSq, E_att]
      rw [mul_sum]
      refine sum_congr rfl fun k _ ↦ ?_
      rw [mul_sum]
      refine sum_congr rfl fun i _ ↦ ?_
      rw [mul_sum]
      exact sum_congr rfl fun j _ ↦ by rw [mul_pow, sq_abs]
    rw [heq]
    exact (mul_le_mul_of_nonneg_left hG0_sq (sq_nonneg _)).trans_eq (mul_one _)
  have hW_err : stackNorm (fun k i j ↦ W_comp k i j - G_true k i j) ≤
      ((6 * M_err + 4 * N : ℕ) : ℝ) / (B : ℝ) + r_half := by
    have hpt : stackNorm (fun k i j ↦ W_comp k i j - G_true k i j) ≤
        stackNorm (fun k i j ↦ (E_mode k i j + E_att k i j) + 1 / (2 * (B : ℝ))) := by
      refine hstack_pt fun k hk i hi j hj ↦ ?_
      have hnn : 0 ≤ (E_mode k i j + E_att k i j) + 1 / (2 * (B : ℝ)) :=
        add_nonneg (add_nonneg (by dsimp only [E_mode]; split_ifs <;> positivity)
          (by dsimp only [E_att]; positivity)) (by positivity)
      rw [abs_of_nonneg hnn]
      dsimp only [W_comp, W_int, dyadicQuarticWick, G_true, exactQuarticWick]
      split_ifs with hband
      · set m := i + 15 - j
        set p := min i j
        set q := min (k + 1 - i) (k - j)
        set d := 2 * k + 1 - i - j
        have hd_le : d ≤ 2 * N := by omega
        have hgt_1 : |M_true m p q * nu₀ ^ d| ≤ 1 := by
          have := hGtrue_entry1 k hk i hi j hj
          dsimp only [G_true, exactQuarticWick] at this
          rwa [ite_eq_left hband] at this
        have h1 := abs_roundFixed_sub_target_le hH hB
          (band m p q * dyadicAtten B nu_int d) (abs_le.1 hgt_1).1 (abs_le.1 hgt_1).2
        have hatt_1 : |((dyadicAtten B nu_int d : ℤ) : ℝ) / (B : ℝ)| ≤ 1 := by
          rw [abs_div, abs_of_pos hBR, div_le_one hBR, ← Int.cast_abs]
          exact Int.cast_le.2 (abs_dyadicAtten_le hBp.le nu_int d)
        have hatt_err : |((dyadicAtten B nu_int d : ℤ) : ℝ) / (B : ℝ) - nu₀ ^ d| ≤
            ((4 * N : ℕ) : ℝ) / (B : ℝ) := by
          refine (abs_dyadicAtten_sub_pow_le hH hB hnu1 hnu_abs hnu_err d).trans ?_
          refine div_le_div_of_nonneg_right ?_ hBR.le
          have hdR : (d : ℝ) ≤ 2 * (N : ℝ) := by exact_mod_cast hd_le
          push_cast; linarith
        have hrew : (((band m p q * dyadicAtten B nu_int d : ℤ) : ℝ) / ((B : ℝ) ^ 2)) -
            M_true m p q * nu₀ ^ d =
            (((band m p q : ℤ) : ℝ) / (B : ℝ) - M_true m p q) *
              (((dyadicAtten B nu_int d : ℤ) : ℝ) / (B : ℝ)) +
            M_true m p q * (((dyadicAtten B nu_int d : ℤ) : ℝ) / (B : ℝ) - nu₀ ^ d) := by
          push_cast; field_simp; ring
        have h2 : |(((band m p q * dyadicAtten B nu_int d : ℤ) : ℝ) / ((B : ℝ) ^ 2)) -
            M_true m p q * nu₀ ^ d| ≤ E_mode k i j + E_att k i j := by
          rw [hrew]
          refine (abs_add_le _ _).trans ?_
          rw [abs_mul, abs_mul]
          dsimp only [E_mode, E_att, G₀]
          rw [ite_eq_left hband, ite_eq_left hband]
          have p1 : |((band m p q : ℤ) : ℝ) / (B : ℝ) - M_true m p q| *
              |((dyadicAtten B nu_int d : ℤ) : ℝ) / (B : ℝ)| ≤
              |((band m p q : ℤ) : ℝ) / (B : ℝ) - M_true m p q| :=
            (mul_le_mul_of_nonneg_left hatt_1 (abs_nonneg _)).trans_eq (mul_one _)
          have p2 : |M_true m p q| *
              |((dyadicAtten B nu_int d : ℤ) : ℝ) / (B : ℝ) - nu₀ ^ d| ≤
              ((4 * N : ℕ) : ℝ) / (B : ℝ) * |M_true m p q| := by
            rw [mul_comm (((4 * N : ℕ) : ℝ) / (B : ℝ))]
            exact mul_le_mul_of_nonneg_left hatt_err (abs_nonneg _)
          exact add_le_add p1 p2
        exact h1.trans (add_le_add h2 le_rfl)
      · simp only [Int.cast_zero, zero_div, sub_zero, abs_zero]
        exact hnn
    refine hpt.trans ((hstack_add _ _).trans ?_)
    rw [hstack_const_half]
    refine add_le_add ((hstack_add _ _).trans ?_) le_rfl
    refine (add_le_add hEmode_norm hEatt_norm).trans_eq ?_
    push_cast; ring
  have hW_norm2 : stackNorm W_comp ≤ 2 := by
    have heq : W_comp = fun k i j ↦ G_true k i j + (W_comp k i j - G_true k i j) := by
      funext k i j; ring
    rw [heq]
    refine (hstack_add _ _).trans ?_
    have herr_1 : ((6 * M_err + 4 * N : ℕ) : ℝ) / (B : ℝ) + r_half ≤ 1 := by
      have h1 : r_half ≤ ((4 * N ^ 2 : ℕ) : ℝ) / (B : ℝ) := by
        linarith [hthree_rhalf, hr_half_nonneg]
      have h2 : ((6 * M_err + 4 * N : ℕ) : ℝ) / (B : ℝ) + ((4 * N ^ 2 : ℕ) : ℝ) / (B : ℝ) ≤
          ((6 * M_err + 4 * N + 4 * R_err + 4 * N ^ 2 : ℕ) : ℝ) / (B : ℝ) := by
        rw [← add_div]
        refine div_le_div_of_nonneg_right ?_ hBR.le
        push_cast; linarith
      exact (add_le_add le_rfl h1).trans (h2.trans ((div_le_one hBR).2 hB_large))
    linarith [hGtrue_norm, hW_err]
  -- Step 3: Intermediate product `T_comp k p₂ j = roundFixed B (∑_i W_int k i j * U_int ...) / B`
  let U_hat : ℕ → ℕ → ℕ → ℝ := fun n p i ↦ ((U_int n p i : ℤ) : ℝ) / (B : ℝ)
  let T_true : ℕ → ℕ → ℕ → ℝ := fun k p₂ j ↦
    ∑ i ∈ range (k + 2), uSym ct st (k + 1) p₂ i * G_true k i j
  let T_unrnd : ℕ → ℕ → ℕ → ℝ := fun k p₂ j ↦
    ∑ i ∈ range (k + 2), U_hat (k + 1) p₂ i * W_comp k i j
  let T_int : ℕ → ℕ → ℕ → ℤ := fun k p₂ j ↦
    roundFixed B (∑ i ∈ range (k + 2), W_int k i j * U_int (k + 1) p₂ i)
  let T_comp : ℕ → ℕ → ℕ → ℝ := fun k p₂ j ↦ ((T_int k p₂ j : ℤ) : ℝ) / (B : ℝ)
  have hTtrue_sq : stackSq T_true ≤ 1 := by
    refine (sum_le_sum fun k _ ↦ ?_).trans hGtrue_sq
    have h1 := frobNorm_mul_left_le (p := k + 1) (opNormLe_uSym hcs (k + 1)) (G_true k)
    rw [one_mul] at h1
    exact (frobNorm_le_iff (frobNorm_nonneg ..)).1 h1 |>.trans_eq (sq_frobNorm ..)
  have hTtrue_norm : stackNorm T_true ≤ 1 := by
    rwa [hstackNorm_le_iff zero_le_one, one_pow]
  have hTtrue_entry1 : ∀ k < N, ∀ p₂ < k + 2, ∀ j < k + 1, |T_true k p₂ j| ≤ 1 := by
    intro k hk p₂ hp₂ j hj
    have hsq_le : T_true k p₂ j ^ 2 ≤ stackSq T_true := by
      have h1 : T_true k p₂ j ^ 2 ≤ ∑ j' ∈ range (k + 1), T_true k p₂ j' ^ 2 :=
        single_le_sum (fun _ _ ↦ sq_nonneg _) (mem_range.2 hj)
      have h2 : ∑ j' ∈ range (k + 1), T_true k p₂ j' ^ 2 ≤ frobSq (k + 2) (k + 1) (T_true k) :=
        single_le_sum (fun _ _ ↦ sum_nonneg fun _ _ ↦ sq_nonneg _) (mem_range.2 hp₂)
      have h3 : frobSq (k + 2) (k + 1) (T_true k) ≤ stackSq T_true :=
        single_le_sum (fun k' _ ↦ frobSq_nonneg (k' + 2) (k' + 1) (T_true k')) (mem_range.2 hk)
      exact h1.trans (h2.trans h3)
    exact abs_le_one_iff_mul_self_le_one.2 (by simpa only [sq] using hsq_le.trans hTtrue_sq)
  have hTunrnd_err : stackNorm (fun k p₂ j ↦ T_unrnd k p₂ j - T_true k p₂ j) ≤
      ((6 * M_err + 4 * N + 2 * R_err : ℕ) : ℝ) / (B : ℝ) + r_half := by
    let D1 : ℕ → ℕ → ℕ → ℝ := fun k p₂ j ↦
      ∑ i ∈ range (k + 2), uSym ct st (k + 1) p₂ i * (W_comp k i j - G_true k i j)
    let D2 : ℕ → ℕ → ℕ → ℝ := fun k p₂ j ↦
      ∑ i ∈ range (k + 2), (U_hat (k + 1) p₂ i - uSym ct st (k + 1) p₂ i) * W_comp k i j
    have hsplit : (fun k p₂ j ↦ T_unrnd k p₂ j - T_true k p₂ j) =
        fun k p₂ j ↦ D1 k p₂ j + D2 k p₂ j := by
      funext k p₂ j; dsimp only [T_unrnd, T_true, D1, D2]
      rw [← sum_sub_distrib, ← sum_add_distrib]
      exact sum_congr rfl fun i _ ↦ by ring
    rw [hsplit]
    have hD1 : stackNorm D1 ≤ stackNorm (fun k i j ↦ W_comp k i j - G_true k i j) := by
      refine Real.sqrt_le_sqrt (sum_le_sum fun k _ ↦ ?_)
      have h1 := frobNorm_mul_left_le (p := k + 1) (opNormLe_uSym hcs (k + 1))
        (fun i j ↦ W_comp k i j - G_true k i j)
      rw [one_mul] at h1
      exact (frobNorm_le_iff (frobNorm_nonneg ..)).1 h1 |>.trans_eq (sq_frobNorm ..)
    have hD2 : stackNorm D2 ≤ ((2 * R_err : ℕ) : ℝ) / (B : ℝ) := by
      rw [hstackNorm_le_iff (by positivity)]
      have hle : stackSq D2 ≤ ((R_err : ℝ) / (B : ℝ)) ^ 2 * stackSq W_comp := by
        dsimp only [stackSq]
        rw [mul_sum]
        refine sum_le_sum fun k hk ↦ ?_
        have hk1 : k + 1 ≤ N := mem_range.1 hk
        have hUk := hU_err (k + 1) hk1
        have h1 := frobNorm_mul_left_le (p := k + 1)
          (opNormLe_of_frobNorm_le (by positivity) hUk) (W_comp k)
        have hc0 : 0 ≤ ((R_err : ℝ) / (B : ℝ)) * frobNorm (k + 2) (k + 1) (W_comp k) :=
          mul_nonneg (by positivity) (frobNorm_nonneg ..)
        exact (frobNorm_le_iff hc0).1 h1 |>.trans_eq (by rw [mul_pow, sq_frobNorm])
      refine hle.trans ?_
      have hWsq4 : stackSq W_comp ≤ 4 := by
        have := (hstackNorm_le_iff (by norm_num : (0 : ℝ) ≤ 2)).1 hW_norm2
        linarith
      calc ((R_err : ℝ) / (B : ℝ)) ^ 2 * stackSq W_comp
          ≤ ((R_err : ℝ) / (B : ℝ)) ^ 2 * 4 :=
            mul_le_mul_of_nonneg_left hWsq4 (sq_nonneg _)
        _ = (((2 * R_err : ℕ) : ℝ) / (B : ℝ)) ^ 2 := by push_cast; ring
    refine (hstack_add D1 D2).trans ((add_le_add (hD1.trans hW_err) hD2).trans_eq ?_)
    push_cast; ring
  have hTcomp_err : stackNorm (fun k p₂ j ↦ T_comp k p₂ j - T_true k p₂ j) ≤
      ((6 * M_err + 4 * N + 2 * R_err : ℕ) : ℝ) / (B : ℝ) + 2 * r_half := by
    have hpt : stackNorm (fun k p₂ j ↦ T_comp k p₂ j - T_true k p₂ j) ≤
        stackNorm (fun k p₂ j ↦ |T_unrnd k p₂ j - T_true k p₂ j| + 1 / (2 * (B : ℝ))) := by
      refine hstack_pt fun k hk p₂ hp₂ j hj ↦ ?_
      have hnn : 0 ≤ |T_unrnd k p₂ j - T_true k p₂ j| + 1 / (2 * (B : ℝ)) :=
        add_nonneg (abs_nonneg _) (by positivity)
      rw [abs_of_nonneg hnn]
      have ht1 := hTtrue_entry1 k hk p₂ hp₂ j hj
      have h1 := abs_roundFixed_sub_target_le hH hB
        (∑ i ∈ range (k + 2), W_int k i j * U_int (k + 1) p₂ i) (abs_le.1 ht1).1 (abs_le.1 ht1).2
      have hcast : (((∑ i ∈ range (k + 2), W_int k i j * U_int (k + 1) p₂ i : ℤ) : ℝ) /
          ((B : ℝ) ^ 2)) = T_unrnd k p₂ j := by
        dsimp only [T_unrnd, U_hat, W_comp]
        rw [Int.cast_sum, sum_div]
        exact sum_congr rfl fun i _ ↦ by rw [Int.cast_mul]; ring
      rwa [hcast] at h1
    refine hpt.trans ((hstack_add _ _).trans ?_)
    have habs_eq : stackNorm (fun k p₂ j ↦ |T_unrnd k p₂ j - T_true k p₂ j|) =
        stackNorm (fun k p₂ j ↦ T_unrnd k p₂ j - T_true k p₂ j) := by
      simp only [stackNorm, stackSq, frobSq, sq_abs]
    rw [habs_eq, hstack_const_half]
    linarith [hTunrnd_err]
  have hTcomp_norm2 : stackNorm T_comp ≤ 2 := by
    have heq : T_comp = fun k p₂ j ↦ T_true k p₂ j + (T_comp k p₂ j - T_true k p₂ j) := by
      funext k p₂ j; ring
    rw [heq]
    refine (hstack_add _ _).trans ?_
    have herr_1 : ((6 * M_err + 4 * N + 2 * R_err : ℕ) : ℝ) / (B : ℝ) + 2 * r_half ≤ 1 := by
      have h1 : 2 * r_half ≤ ((4 * N ^ 2 : ℕ) : ℝ) / (B : ℝ) := by
        linarith [hthree_rhalf, hr_half_nonneg]
      have h2 : ((6 * M_err + 4 * N + 2 * R_err : ℕ) : ℝ) / (B : ℝ) +
          ((4 * N ^ 2 : ℕ) : ℝ) / (B : ℝ) ≤
          ((6 * M_err + 4 * N + 4 * R_err + 4 * N ^ 2 : ℕ) : ℝ) / (B : ℝ) := by
        rw [← add_div]
        refine div_le_div_of_nonneg_right ?_ hBR.le
        push_cast; linarith
      exact (add_le_add le_rfl h1).trans (h2.trans ((div_le_one hBR).2 hB_large))
    linarith [hTtrue_norm, hTcomp_err]
  -- Step 4: Second rotation product `Z_full_true` and `Z_dyad - Z_true`
  let Z_full_true : ℕ → ℕ → ℕ → ℝ := fun k p₂ q₂ ↦
    ∑ j ∈ range (k + 1), T_true k p₂ j * uSym ct st k q₂ j
  let Z_unrnd : ℕ → ℕ → ℕ → ℝ := fun k p₂ q₂ ↦
    ∑ j ∈ range (k + 1), T_comp k p₂ j * U_hat k q₂ j
  have hZfull_sq : stackSq Z_full_true ≤ 1 := by
    refine (sum_le_sum fun k _ ↦ ?_).trans hTtrue_sq
    have h1 := frobNorm_mul_rightT_le (m := k + 2) (T_true k) (opNormLe_uSym hcs k)
    rw [one_mul] at h1
    exact (frobNorm_le_iff (frobNorm_nonneg ..)).1 h1 |>.trans_eq (sq_frobNorm ..)
  have hZtrue_sq : stackSq Z_true ≤ 1 := by
    refine (sum_le_sum fun k hk ↦ sum_le_sum fun p₂ hp₂ ↦ sum_le_sum fun q₂ hq₂ ↦ ?_).trans
      hZfull_sq
    dsimp only [Z_true, exactQuarticRot, Z_full_true, T_true]
    split_ifs with h
    · refine le_of_eq (congrArg (· ^ 2) (sum_congr rfl fun j _ ↦ ?_))
      congr 1; exact sum_congr rfl fun i _ ↦ mul_comm _ _
    · rw [zero_pow (by norm_num)]; exact sq_nonneg _
  have hZfull_entry1 : ∀ k < N, ∀ p₂ < k + 2, ∀ q₂ < k + 1, |Z_full_true k p₂ q₂| ≤ 1 := by
    intro k hk p₂ hp₂ q₂ hq₂
    have hsq_le : Z_full_true k p₂ q₂ ^ 2 ≤ stackSq Z_full_true := by
      have h1 : Z_full_true k p₂ q₂ ^ 2 ≤ ∑ q' ∈ range (k + 1), Z_full_true k p₂ q' ^ 2 :=
        single_le_sum (fun _ _ ↦ sq_nonneg _) (mem_range.2 hq₂)
      have h2 : ∑ q' ∈ range (k + 1), Z_full_true k p₂ q' ^ 2 ≤
          frobSq (k + 2) (k + 1) (Z_full_true k) :=
        single_le_sum (fun _ _ ↦ sum_nonneg fun _ _ ↦ sq_nonneg _) (mem_range.2 hp₂)
      have h3 : frobSq (k + 2) (k + 1) (Z_full_true k) ≤ stackSq Z_full_true :=
        single_le_sum (fun k' _ ↦ frobSq_nonneg (k' + 2) (k' + 1) (Z_full_true k'))
          (mem_range.2 hk)
      exact h1.trans (h2.trans h3)
    exact abs_le_one_iff_mul_self_le_one.2 (by simpa only [sq] using hsq_le.trans hZfull_sq)
  have hZunrnd_err : stackNorm (fun k p₂ q₂ ↦ Z_unrnd k p₂ q₂ - Z_full_true k p₂ q₂) ≤
      ((6 * M_err + 4 * N + 4 * R_err : ℕ) : ℝ) / (B : ℝ) + 2 * r_half := by
    let D1 : ℕ → ℕ → ℕ → ℝ := fun k p₂ q₂ ↦
      ∑ j ∈ range (k + 1), (T_comp k p₂ j - T_true k p₂ j) * uSym ct st k q₂ j
    let D2 : ℕ → ℕ → ℕ → ℝ := fun k p₂ q₂ ↦
      ∑ j ∈ range (k + 1), T_comp k p₂ j * (U_hat k q₂ j - uSym ct st k q₂ j)
    have hsplit : (fun k p₂ q₂ ↦ Z_unrnd k p₂ q₂ - Z_full_true k p₂ q₂) =
        fun k p₂ q₂ ↦ D1 k p₂ q₂ + D2 k p₂ q₂ := by
      funext k p₂ q₂; dsimp only [Z_unrnd, Z_full_true, D1, D2]
      rw [← sum_sub_distrib, ← sum_add_distrib]
      exact sum_congr rfl fun j _ ↦ by ring
    rw [hsplit]
    have hD1 : stackNorm D1 ≤ stackNorm (fun k p₂ j ↦ T_comp k p₂ j - T_true k p₂ j) := by
      refine Real.sqrt_le_sqrt (sum_le_sum fun k _ ↦ ?_)
      have h1 := frobNorm_mul_rightT_le (m := k + 2) (fun p₂ j ↦ T_comp k p₂ j - T_true k p₂ j)
        (opNormLe_uSym hcs k)
      rw [one_mul] at h1
      exact (frobNorm_le_iff (frobNorm_nonneg ..)).1 h1 |>.trans_eq (sq_frobNorm ..)
    have hD2 : stackNorm D2 ≤ ((2 * R_err : ℕ) : ℝ) / (B : ℝ) := by
      rw [hstackNorm_le_iff (by positivity)]
      have hle : stackSq D2 ≤ stackSq T_comp * ((R_err : ℝ) / (B : ℝ)) ^ 2 := by
        dsimp only [stackSq]
        rw [sum_mul]
        refine sum_le_sum fun k hk ↦ ?_
        have hk_le : k ≤ N := (mem_range.1 hk).le
        have hUk := hU_err k hk_le
        have h1 := frobNorm_mul_rightT_frob (k + 2) (k + 1) (k + 1) (T_comp k)
          (fun q₂ j ↦ U_hat k q₂ j - uSym ct st k q₂ j)
        have h2 := h1.trans (mul_le_mul_of_nonneg_left hUk (frobNorm_nonneg ..))
        have hc0 : 0 ≤ frobNorm (k + 2) (k + 1) (T_comp k) * ((R_err : ℝ) / (B : ℝ)) :=
          mul_nonneg (frobNorm_nonneg ..) (by positivity)
        exact (frobNorm_le_iff hc0).1 h2 |>.trans_eq (by rw [mul_pow, sq_frobNorm])
      refine hle.trans ?_
      have hTsq4 : stackSq T_comp ≤ 4 := by
        have := (hstackNorm_le_iff (by norm_num : (0 : ℝ) ≤ 2)).1 hTcomp_norm2
        linarith
      calc stackSq T_comp * ((R_err : ℝ) / (B : ℝ)) ^ 2
          ≤ 4 * ((R_err : ℝ) / (B : ℝ)) ^ 2 :=
            mul_le_mul_of_nonneg_right hTsq4 (sq_nonneg _)
        _ = (((2 * R_err : ℕ) : ℝ) / (B : ℝ)) ^ 2 := by push_cast; ring
    refine (hstack_add D1 D2).trans ((add_le_add (hD1.trans hTcomp_err) hD2).trans_eq ?_)
    push_cast; ring
  set ε_main : ℝ := ((6 * M_err + 4 * N + 4 * R_err + 4 * N ^ 2 : ℕ) : ℝ) / (B : ℝ)
  have hε0 : 0 ≤ ε_main := by positivity
  have hε1 : ε_main ≤ 1 := (div_le_one hBR).2 hB_large
  have hZ_err : stackNorm (fun k p₂ q₂ ↦ Z_dyad k p₂ q₂ - Z_true k p₂ q₂) ≤ ε_main := by
    have hpt : stackNorm (fun k p₂ q₂ ↦ Z_dyad k p₂ q₂ - Z_true k p₂ q₂) ≤
        stackNorm (fun k p₂ q₂ ↦ |Z_unrnd k p₂ q₂ - Z_full_true k p₂ q₂| + 1 / (2 * (B : ℝ))) := by
      refine hstack_pt fun k hk p₂ hp₂ q₂ hq₂ ↦ ?_
      have hnn : 0 ≤ |Z_unrnd k p₂ q₂ - Z_full_true k p₂ q₂| + 1 / (2 * (B : ℝ)) :=
        add_nonneg (abs_nonneg _) (by positivity)
      rw [abs_of_nonneg hnn]
      dsimp only [Z_dyad, dyadicQuarticRot, Z_true, exactQuarticRot]
      split_ifs with hret
      · have heq_full : ∑ j ∈ range (k + 1),
            (∑ i ∈ range (k + 2), G_true k i j * uSym ct st (k + 1) p₂ i) * uSym ct st k q₂ j =
            Z_full_true k p₂ q₂ := by
          dsimp only [Z_full_true, T_true]
          refine sum_congr rfl fun j _ ↦ ?_
          congr 1; exact sum_congr rfl fun i _ ↦ mul_comm _ _
        rw [heq_full]
        have hz1 := hZfull_entry1 k hk p₂ hp₂ q₂ hq₂
        have h1 := abs_roundFixed_sub_target_le hH hB
          (∑ j ∈ range (k + 1), T_int k p₂ j * U_int k q₂ j) (abs_le.1 hz1).1 (abs_le.1 hz1).2
        have hcast : (((∑ j ∈ range (k + 1), T_int k p₂ j * U_int k q₂ j : ℤ) : ℝ) /
            ((B : ℝ) ^ 2)) = Z_unrnd k p₂ q₂ := by
          dsimp only [Z_unrnd, T_comp, U_hat]
          rw [Int.cast_sum, sum_div]
          exact sum_congr rfl fun j _ ↦ by rw [Int.cast_mul]; ring
        rwa [hcast] at h1
      · simp only [Int.cast_zero, zero_div, sub_zero, abs_zero]
        exact hnn
    refine hpt.trans ((hstack_add _ _).trans ?_)
    have habs_eq : stackNorm (fun k p₂ q₂ ↦ |Z_unrnd k p₂ q₂ - Z_full_true k p₂ q₂|) =
        stackNorm (fun k p₂ q₂ ↦ Z_unrnd k p₂ q₂ - Z_full_true k p₂ q₂) := by
      simp only [stackNorm, stackSq, frobSq, sq_abs]
    rw [habs_eq, hstack_const_half]
    have hsum_3 : ((6 * M_err + 4 * N + 4 * R_err : ℕ) : ℝ) / (B : ℝ) +
        ((4 * N ^ 2 : ℕ) : ℝ) / (B : ℝ) = ε_main := by
      dsimp only [ε_main]; push_cast; ring
    linarith [hZunrnd_err, hthree_rhalf]
  have hZ_sq_err : stackSq (fun k p₂ q₂ ↦ Z_dyad k p₂ q₂ - Z_true k p₂ q₂) ≤ ε_main ^ 2 :=
    (hstackNorm_le_iff hε0).1 hZ_err
  refine ⟨hZ_sq_err, ?_⟩
  -- Part 2: Apply `sum_fiber_abs_sq_sub_sq_le_three_mul` on `S_all` grouped by `(k, p₂ + q₂)`
  let T_buck : Finset (ℕ × ℕ) :=
    (range N ×ˢ range (2 * N + 2)).filter fun kv ↦ kv.2 < min (2 * kv.1 + 2) (N - kv.1)
  have hT_eq : ∀ f : ℕ → ℕ → ℝ,
      ∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)), f k v =
        ∑ kv ∈ T_buck, f kv.1 kv.2 := fun f ↦ by
    have h1 : ∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)), f k v =
        ∑ k ∈ range N, ∑ v ∈ range (2 * N + 2),
          if v < min (2 * k + 2) (N - k) then f k v else 0 := by
      refine sum_congr rfl fun k hk ↦ ?_
      have hkN : k < N := mem_range.1 hk
      refine (sum_congr rfl fun v hv ↦ ?_).trans
        (sum_subset (range_subset_range.2 (by omega)) fun v _ hvnot ↦ ?_)
      · rw [ite_eq_left (mem_range.1 hv)]
      · rw [mem_range] at hvnot; exact ite_eq_right hvnot
    rw [h1, ← sum_product', sum_filter]
  rw [hT_eq]
  have hz_S1 : ∑ t ∈ S_all, Z_true t.1 t.2.1 t.2.2 ^ 2 ≤ 1 := by
    rw [← hsum_S (fun k p₂ q₂ ↦ Z_true k p₂ q₂ ^ 2)]
    exact hZtrue_sq
  have hz_Serr : ∑ t ∈ S_all, (Z_dyad t.1 t.2.1 t.2.2 - Z_true t.1 t.2.1 t.2.2) ^ 2 ≤
      ε_main ^ 2 := by
    rw [← hsum_S (fun k p₂ q₂ ↦ (Z_dyad k p₂ q₂ - Z_true k p₂ q₂) ^ 2)]
    exact hZ_sq_err
  have hfib_apply := sum_fiber_abs_sq_sub_sq_le_three_mul S_all T_buck
    (fun t ↦ (t.1, t.2.1 + t.2.2))
    (fun t ↦ Z_dyad t.1 t.2.1 t.2.2) (fun t ↦ Z_true t.1 t.2.1 t.2.2)
    hε0 hε1 hz_S1 hz_Serr
  refine (le_of_eq ?_).trans hfib_apply
  refine sum_congr rfl fun ⟨k, v⟩ hkv ↦ ?_
  simp only [T_buck, mem_filter, mem_product, mem_range] at hkv
  obtain ⟨⟨hkN, _⟩, _⟩ := hkv
  have hslice : ∀ g : ℕ → ℕ → ℕ → ℝ,
      (∑ p₂ ∈ range (k + 2), ∑ q₂ ∈ range (k + 1), if p₂ + q₂ = v then g k p₂ q₂ else 0) =
        ∑ a ∈ S_all.filter (fun t ↦ (t.1, t.2.1 + t.2.2) = (k, v)), g a.1 a.2.1 a.2.2 := by
    intro g
    let emb : ℕ × ℕ ↪ ℕ × ℕ × ℕ :=
      ⟨fun pq ↦ (k, pq.1, pq.2), fun ⟨a1, a2⟩ ⟨b1, b2⟩ h ↦ by
        simp only [Prod.mk.injEq] at h; ext <;> simp [h.2.1, h.2.2]⟩
    have hmap : S_all.filter (fun t ↦ (t.1, t.2.1 + t.2.2) = (k, v)) =
        ((range (k + 2) ×ˢ range (k + 1)).filter (fun pq ↦ pq.1 + pq.2 = v)).map emb := by
      ext ⟨k', p', q'⟩
      rw [mem_filter, mem_map]
      constructor
      · rintro ⟨ht, hkv_eq⟩
        simp only [S_all, mem_filter, mem_product, mem_range] at ht
        simp only [Prod.mk.injEq] at hkv_eq
        rcases hkv_eq with ⟨rfl, hpq_v⟩
        refine ⟨(p', q'), ?_, rfl⟩
        simp only [mem_filter, mem_product, mem_range]
        exact ⟨⟨ht.2.1, ht.2.2⟩, hpq_v⟩
      · rintro ⟨⟨p0, q0⟩, hpq_mem, hemb_eq⟩
        simp only [mem_filter, mem_product, mem_range] at hpq_mem
        change (k, p0, q0) = (k', p', q') at hemb_eq
        simp only [Prod.mk.injEq] at hemb_eq
        rcases hemb_eq with ⟨rfl, rfl, rfl⟩
        refine ⟨?_, congrArg (Prod.mk k) hpq_mem.2⟩
        simp only [S_all, mem_filter, mem_product, mem_range]
        exact ⟨⟨hkN, by omega, by omega⟩, hpq_mem.1.1, hpq_mem.1.2⟩
    conv_rhs => rw [hmap, sum_map, sum_filter, sum_product]
    rfl
  rw [hslice (fun k' p' q' ↦ Z_dyad k' p' q' ^ 2), hslice (fun k' p' q' ↦ Z_true k' p' q' ^ 2)]

/-- Order-`h` polynomial approximation to `bivarKernel (1 + ΔP) (-X * (1 + ΔQ))` matching
`main_head` in `check.py` (lines 403–418). -/
def quarticHeadApprox (N h : ℕ) (ΔP ΔQ : ℝ[X]) (E_hat : ℕ → ℕ → ℝ) : ℝ[X] :=
  ∑ i ∈ range (h + 1), ∑ j ∈ range (h + 1 - i),
    ΔP ^ i * ΔQ ^ j *
      ∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)),
        monomial (k + v)
          ((-1 : ℝ) ^ v * E_hat k v *
            (((2 * k + 1 - v).choose i : ℕ) : ℝ) * ((v.choose j : ℕ) : ℝ))

private lemma factorial_mul_choose_le_pow (u : ℕ) :
    ∀ i : ℕ, i.factorial * u.choose i ≤ u ^ i
  | 0 => by simp
  | i + 1 => by
    have ih := factorial_mul_choose_le_pow u i
    have hch : u.choose (i + 1) * (i + 1) = u.choose i * (u - i) :=
      Nat.choose_succ_right_eq u i
    calc (i + 1).factorial * u.choose (i + 1)
        = i.factorial * (u.choose (i + 1) * (i + 1)) := by rw [Nat.factorial_succ]; ring
      _ = (u - i) * (i.factorial * u.choose i) := by rw [hch]; ring
      _ ≤ u * u ^ i := Nat.mul_le_mul (Nat.sub_le u i) ih
      _ = u ^ (i + 1) := by rw [pow_succ']

private lemma sum_half_pow_le_two :
    ∀ M : ℕ, ∑ r ∈ range M, ((1 : ℝ) / 2) ^ r ≤ 2 := by
  have h_id : ∀ M : ℕ, ∑ r ∈ range M, ((1 : ℝ) / 2) ^ r = 2 - 2 * ((1 : ℝ) / 2) ^ M := by
    intro M
    induction M with
    | zero => simp
    | succ M ih => rw [sum_range_succ, ih, pow_succ]; ring
  intro M
  rw [h_id M]
  have : (0 : ℝ) ≤ 2 * ((1 : ℝ) / 2) ^ M := by positivity
  linarith

/-- **Order-`h` quartic binomial perturbation truncation theorem**
(`prism §4`, `check.py` `main_head`):
truncating `(1 + ΔP)^{2k+1-v} (1 + ΔQ)^v` to total order `i + j ≤ h` across `k < N`,
`v < min (2k + 2) (N - k)` incurs `ℓ¹` coefficient error over `n < N` at most
`4 * β ^ (h + 1) / (h + 1)!` when `∑ E_hat ≤ 2`, `2 N · l1 ΔP ≤ β`, `2 N · (l1 ΔQ / 3) ≤ β`,
and `0 ≤ β ≤ 1 / 2`. -/
theorem quartic_binom_trunc_l1_err_le {N h : ℕ} {ΔP ΔQ : ℝ[X]} {β : ℝ}
    (hβ0 : 0 ≤ β) (hβ_half : β ≤ 1 / 2)
    (hΔP : (2 * (N : ℝ)) * l1 ΔP ≤ β)
    (hΔQ : (2 * (N : ℝ)) * (l1 ΔQ / 3) ≤ β)
    {E_hat : ℕ → ℕ → ℝ}
    (hE0 : ∀ k < N, ∀ v < min (2 * k + 2) (N - k), 0 ≤ E_hat k v)
    (hmass : ∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)), E_hat k v ≤ 2) :
    ∑ n ∈ range N,
      |(quarticHeadApprox N h ΔP ΔQ E_hat).coeff n -
        ∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)),
          E_hat k v * (termOf (1 + ΔP) (-X * (1 + ΔQ)) (2 * k + 1 - v, v)).coeff n| ≤
      4 * β ^ (h + 1) / ((h + 1).factorial : ℝ) := by
  by_cases hN0 : N = 0
  · subst hN0; simp; positivity
  have hN_pos : (0 : ℝ) < (N : ℝ) := Nat.cast_pos.2 (Nat.pos_of_ne_zero hN0)
  -- Express `quarticHeadApprox` as the `k, v` sum of `i + j ≤ h` binomial terms
  have hhead_swap : quarticHeadApprox N h ΔP ΔQ E_hat =
      ∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)),
        C (E_hat k v) *
          ∑ i ∈ range (h + 1), ∑ j ∈ range (h + 1 - i),
            C ((-1 : ℝ) ^ v * (((2 * k + 1 - v).choose i : ℕ) : ℝ) * ((v.choose j : ℕ) : ℝ)) *
              (X ^ (k + v) * ΔP ^ i * ΔQ ^ j) := by
    unfold quarticHeadApprox
    calc ∑ i ∈ range (h + 1), ∑ j ∈ range (h + 1 - i),
            ΔP ^ i * ΔQ ^ j *
              ∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)),
                monomial (k + v)
                  ((-1 : ℝ) ^ v * E_hat k v *
                    (((2 * k + 1 - v).choose i : ℕ) : ℝ) * ((v.choose j : ℕ) : ℝ))
        = ∑ i ∈ range (h + 1), ∑ j ∈ range (h + 1 - i),
            ∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)),
              C (E_hat k v) *
                (C ((-1 : ℝ) ^ v * (((2 * k + 1 - v).choose i : ℕ) : ℝ) *
                    ((v.choose j : ℕ) : ℝ)) *
                  (X ^ (k + v) * ΔP ^ i * ΔQ ^ j)) := by
          refine sum_congr rfl fun i _ ↦ sum_congr rfl fun j _ ↦ ?_
          rw [mul_sum]
          refine sum_congr rfl fun k _ ↦ ?_
          rw [mul_sum]
          refine sum_congr rfl fun v _ ↦ ?_
          rw [← C_mul_X_pow_eq_monomial]
          simp only [map_mul]; ring
      _ = ∑ k ∈ range N, ∑ i ∈ range (h + 1), ∑ j ∈ range (h + 1 - i),
            ∑ v ∈ range (min (2 * k + 2) (N - k)),
              C (E_hat k v) *
                (C ((-1 : ℝ) ^ v * (((2 * k + 1 - v).choose i : ℕ) : ℝ) *
                    ((v.choose j : ℕ) : ℝ)) *
                  (X ^ (k + v) * ΔP ^ i * ΔQ ^ j)) := by
          rw [sum_comm]
          exact sum_congr rfl fun i _ ↦ sum_comm
      _ = _ := by
          refine sum_congr rfl fun k _ ↦ ?_
          refine (sum_congr rfl fun i _ ↦ sum_comm).trans ?_
          rw [sum_comm]
          refine sum_congr rfl fun v _ ↦ ?_
          rw [mul_sum]
          exact sum_congr rfl fun i _ ↦ (mul_sum ..).symm
  -- Single-pair tail polynomial bound `≤ 2 * β ^ (h + 1) / (h + 1)!`
  have hpair_tail : ∀ k < N, ∀ v < min (2 * k + 2) (N - k),
      l1 ((∑ i ∈ range (h + 1), ∑ j ∈ range (h + 1 - i),
            C ((-1 : ℝ) ^ v * (((2 * k + 1 - v).choose i : ℕ) : ℝ) * ((v.choose j : ℕ) : ℝ)) *
              (X ^ (k + v) * ΔP ^ i * ΔQ ^ j)) -
          termOf (1 + ΔP) (-X * (1 + ΔQ)) (2 * k + 1 - v, v)) ≤
        2 * β ^ (h + 1) / ((h + 1).factorial : ℝ) := by
    intro k hkN v hv
    set u := 2 * k + 1 - v
    have hv_le : v ≤ 2 * k + 1 := by omega
    have huv : u + v = 2 * k + 1 := by omega
    have hshift : shiftOf (u, v) = k := by unfold shiftOf; omega
    have hterm_expand : termOf (1 + ΔP) (-X * (1 + ΔQ)) (u, v) =
        ∑ i ∈ range (u + 1), ∑ j ∈ range (v + 1),
          C ((-1 : ℝ) ^ v * ((u.choose i : ℕ) : ℝ) * ((v.choose j : ℕ) : ℝ)) *
            (X ^ (k + v) * ΔP ^ i * ΔQ ^ j) := by
      unfold termOf
      dsimp only
      rw [hshift]
      have hnegX : (-X * (1 + ΔQ)) ^ v = C ((-1 : ℝ) ^ v) * X ^ v * (1 + ΔQ) ^ v := by
        have : -X * (1 + ΔQ) = C (-1 : ℝ) * X * (1 + ΔQ) := by simp
        rw [this, mul_pow, mul_pow, ← C_pow]
      rw [hnegX]
      have hc1 : Commute ΔP 1 := Commute.all _ _
      have hc2 : Commute ΔQ 1 := Commute.all _ _
      have hp1 : (1 + ΔP) ^ u = ∑ i ∈ range (u + 1), C ((u.choose i : ℕ) : ℝ) * ΔP ^ i := by
        rw [add_comm (1 : ℝ[X]) ΔP, hc1.add_pow]
        refine sum_congr rfl fun i _ ↦ ?_
        rw [one_pow, mul_one, ← map_natCast C (u.choose i), mul_comm]
      have hq1 : (1 + ΔQ) ^ v = ∑ j ∈ range (v + 1), C ((v.choose j : ℕ) : ℝ) * ΔQ ^ j := by
        rw [add_comm (1 : ℝ[X]) ΔQ, hc2.add_pow]
        refine sum_congr rfl fun j _ ↦ ?_
        rw [one_pow, mul_one, ← map_natCast C (v.choose j), mul_comm]
      rw [hp1, hq1]
      have hdist : X ^ k * ((∑ i ∈ range (u + 1), C ((u.choose i : ℕ) : ℝ) * ΔP ^ i) *
          (C ((-1 : ℝ) ^ v) * X ^ v *
            ∑ j ∈ range (v + 1), C ((v.choose j : ℕ) : ℝ) * ΔQ ^ j)) =
          ∑ i ∈ range (u + 1), ∑ j ∈ range (v + 1),
            C ((-1 : ℝ) ^ v * ((u.choose i : ℕ) : ℝ) * ((v.choose j : ℕ) : ℝ)) *
              (X ^ (k + v) * ΔP ^ i * ΔQ ^ j) := by
        calc X ^ k * ((∑ i ∈ range (u + 1), C ((u.choose i : ℕ) : ℝ) * ΔP ^ i) *
                (C ((-1 : ℝ) ^ v) * X ^ v *
                  ∑ j ∈ range (v + 1), C ((v.choose j : ℕ) : ℝ) * ΔQ ^ j))
            = (∑ i ∈ range (u + 1), C ((u.choose i : ℕ) : ℝ) * ΔP ^ i) *
                (∑ j ∈ range (v + 1),
                  X ^ k * (C ((-1 : ℝ) ^ v) * X ^ v * (C ((v.choose j : ℕ) : ℝ) * ΔQ ^ j))) := by
              rw [mul_sum, ← mul_assoc, mul_comm (X ^ k), mul_assoc, mul_sum]
          _ = _ := by
              rw [sum_mul]
              refine sum_congr rfl fun i _ ↦ ?_
              rw [mul_sum]
              refine sum_congr rfl fun j _ ↦ ?_
              rw [pow_add]; simp only [map_mul]; ring
      exact hdist
    -- Extend both sums to `M_deg = max (u + v) h + 1` where `u.choose i = 0` for `i > u`
    let M_deg : ℕ := max (u + v) h + 1
    let g_ij : ℕ → ℕ → ℝ[X] := fun i j ↦
      C ((-1 : ℝ) ^ v * ((u.choose i : ℕ) : ℝ) * ((v.choose j : ℕ) : ℝ)) *
        (X ^ (k + v) * ΔP ^ i * ΔQ ^ j)
    have hg_zero : ∀ i j, (u < i ∨ v < j) → g_ij i j = 0 := by
      intro i j hij
      dsimp only [g_ij]
      rcases hij with hi | hj
      · rw [Nat.choose_eq_zero_of_lt hi, Nat.cast_zero, mul_zero, zero_mul, map_zero, zero_mul]
      · rw [Nat.choose_eq_zero_of_lt hj, Nat.cast_zero, mul_zero, map_zero, zero_mul]
    have hS_trunc : ∑ i ∈ range (h + 1), ∑ j ∈ range (h + 1 - i), g_ij i j =
        ∑ p ∈ (range M_deg ×ˢ range M_deg).filter (fun p ↦ p.1 + p.2 ≤ h), g_ij p.1 p.2 := by
      have h1 : ∑ i ∈ range (h + 1), ∑ j ∈ range (h + 1 - i), g_ij i j =
          ∑ i ∈ range M_deg, ∑ j ∈ range M_deg, if i + j ≤ h then g_ij i j else 0 := by
        have hi_sub : range (h + 1) ⊆ range M_deg := range_subset_range.2 (by dsimp [M_deg]; omega)
        refine (sum_congr rfl fun i hi ↦ ?_).trans (sum_subset hi_sub fun i _ hinot ↦ ?_)
        · have hih : i ≤ h := Nat.lt_succ_iff.1 (mem_range.1 hi)
          have hj_sub : range (h + 1 - i) ⊆ range M_deg :=
            range_subset_range.2 (by dsimp [M_deg]; omega)
          refine (sum_congr rfl fun j hj ↦ ?_).trans (sum_subset hj_sub fun j _ hjnot ↦ ?_)
          · rw [ite_eq_left (by have := mem_range.1 hj; omega)]
          · rw [mem_range] at hjnot; exact ite_eq_right (by omega)
        · rw [mem_range] at hinot
          exact sum_eq_zero fun j _ ↦ ite_eq_right (by omega)
      rw [h1, ← sum_product', sum_filter]
    have hS_full : ∑ i ∈ range (u + 1), ∑ j ∈ range (v + 1), g_ij i j =
        ∑ p ∈ range M_deg ×ˢ range M_deg, g_ij p.1 p.2 := by
      rw [← sum_product']
      refine sum_subset (product_subset_product
        (range_subset_range.2 (by dsimp [M_deg]; omega))
        (range_subset_range.2 (by dsimp [M_deg]; omega))) fun ⟨i, j⟩ _ hnot ↦ ?_
      simp only [mem_product, mem_range] at hnot
      exact hg_zero i j (by omega)
    rw [hterm_expand]
    change l1 ((∑ i ∈ range (h + 1), ∑ j ∈ range (h + 1 - i), g_ij i j) -
        ∑ i ∈ range (u + 1), ∑ j ∈ range (v + 1), g_ij i j) ≤ _
    rw [hS_trunc, hS_full]
    have hdiff_eq : (∑ p ∈ (range M_deg ×ˢ range M_deg).filter (fun p ↦ p.1 + p.2 ≤ h),
          g_ij p.1 p.2) -
        ∑ p ∈ range M_deg ×ˢ range M_deg, g_ij p.1 p.2 =
        -(∑ p ∈ (range M_deg ×ˢ range M_deg).filter (fun p ↦ ¬(p.1 + p.2 ≤ h)),
          g_ij p.1 p.2) := by
      have hsplit := sum_filter_add_sum_filter_not (range M_deg ×ˢ range M_deg)
        (fun p : ℕ × ℕ ↦ p.1 + p.2 ≤ h) (fun p ↦ g_ij p.1 p.2)
      rw [← hsplit]; abel
    have hl1_neg : ∀ P : ℝ[X], l1 (-P) = l1 P := fun P ↦ by
      rw [l1_eq_sum_range (-P) (N := P.natDegree + (-P).natDegree + 1) (by omega),
        l1_eq_sum_range P (N := P.natDegree + (-P).natDegree + 1) (by omega)]
      exact sum_congr rfl fun n _ ↦ by rw [coeff_neg, abs_neg]
    rw [hdiff_eq, hl1_neg]
    set a := l1 ΔP
    set b := l1 ΔQ
    have ha0 : 0 ≤ a := l1_nonneg ΔP
    have hb0 : 0 ≤ b := l1_nonneg ΔQ
    have huab : (u : ℝ) * a + (v : ℝ) * b ≤ β := by
      have hu3v : (u : ℝ) + 3 * (v : ℝ) ≤ 2 * (N : ℝ) := by
        have : u + 3 * v ≤ 2 * N := by omega
        exact_mod_cast this
      have ha_le : a ≤ β / (2 * (N : ℝ)) := (le_div_iff₀' (by positivity)).2 hΔP
      have hb_le : b ≤ 3 * (β / (2 * (N : ℝ))) := by
        have h3eq : 3 * (β / (2 * (N : ℝ))) = (3 * β) / (2 * (N : ℝ)) := by ring
        rw [h3eq, le_div_iff₀' (by positivity)]
        linarith [hΔQ]
      calc (u : ℝ) * a + (v : ℝ) * b
          ≤ (u : ℝ) * (β / (2 * (N : ℝ))) + (v : ℝ) * (3 * (β / (2 * (N : ℝ)))) :=
            add_le_add (mul_le_mul_of_nonneg_left ha_le (Nat.cast_nonneg u))
              (mul_le_mul_of_nonneg_left hb_le (Nat.cast_nonneg v))
        _ = ((u : ℝ) + 3 * (v : ℝ)) * (β / (2 * (N : ℝ))) := by ring
        _ ≤ (2 * (N : ℝ)) * (β / (2 * (N : ℝ))) :=
            mul_le_mul_of_nonneg_right hu3v (div_nonneg hβ0 (by positivity))
        _ = β := by field_simp
    -- Bound `l1 (g_ij i j) ≤ ((u * a)^i / i!) * ((v * b)^j / j!)`
    have hl1_g : ∀ i j,
        l1 (g_ij i j) ≤
          ((u : ℝ) * a) ^ i / (i.factorial : ℝ) * (((v : ℝ) * b) ^ j / (j.factorial : ℝ)) := by
      intro i j
      dsimp only [g_ij]
      have h1 : l1 (C ((-1 : ℝ) ^ v * ((u.choose i : ℕ) : ℝ) * ((v.choose j : ℕ) : ℝ)) *
          (X ^ (k + v) * ΔP ^ i * ΔQ ^ j)) ≤
          ((u.choose i : ℕ) : ℝ) * ((v.choose j : ℕ) : ℝ) * (a ^ i * b ^ j) := by
        refine (l1_mul_le _ _).trans ?_
        rw [l1_C, abs_mul, abs_mul, abs_pow, abs_neg, abs_one, one_pow, one_mul,
          abs_of_nonneg (Nat.cast_nonneg _), abs_of_nonneg (Nat.cast_nonneg _)]
        refine mul_le_mul_of_nonneg_left ?_ (by positivity)
        have hx1 : l1 (X ^ (k + v) : ℝ[X]) ≤ 1 :=
          (l1_pow_le X _).trans (by rw [l1_X, one_pow])
        have hp_i : l1 (ΔP ^ i) ≤ a ^ i := l1_pow_le ΔP i
        have hq_j : l1 (ΔQ ^ j) ≤ b ^ j := l1_pow_le ΔQ j
        calc l1 (X ^ (k + v) * ΔP ^ i * ΔQ ^ j)
            ≤ l1 (X ^ (k + v) * ΔP ^ i) * l1 (ΔQ ^ j) := l1_mul_le _ _
          _ ≤ (l1 (X ^ (k + v) : ℝ[X]) * l1 (ΔP ^ i)) * l1 (ΔQ ^ j) :=
              mul_le_mul_of_nonneg_right (l1_mul_le _ _) (l1_nonneg _)
          _ ≤ (1 * a ^ i) * b ^ j :=
              mul_le_mul (mul_le_mul hx1 hp_i (l1_nonneg _) zero_le_one)
                hq_j (l1_nonneg _) (by positivity)
          _ = a ^ i * b ^ j := by ring
      refine h1.trans ?_
      have hci : ((u.choose i : ℕ) : ℝ) ≤ (u : ℝ) ^ i / (i.factorial : ℝ) := by
        rw [le_div_iff₀' (Nat.cast_pos.2 (Nat.factorial_pos i))]
        exact_mod_cast factorial_mul_choose_le_pow u i
      have hcj : ((v.choose j : ℕ) : ℝ) ≤ (v : ℝ) ^ j / (j.factorial : ℝ) := by
        rw [le_div_iff₀' (Nat.cast_pos.2 (Nat.factorial_pos j))]
        exact_mod_cast factorial_mul_choose_le_pow v j
      calc ((u.choose i : ℕ) : ℝ) * ((v.choose j : ℕ) : ℝ) * (a ^ i * b ^ j)
          ≤ ((u : ℝ) ^ i / (i.factorial : ℝ)) * ((v : ℝ) ^ j / (j.factorial : ℝ)) *
              (a ^ i * b ^ j) :=
            mul_le_mul_of_nonneg_right
              (mul_le_mul hci hcj (Nat.cast_nonneg _) (by positivity)) (by positivity)
        _ = ((u : ℝ) * a) ^ i / (i.factorial : ℝ) *
              (((v : ℝ) * b) ^ j / (j.factorial : ℝ)) := by
            rw [mul_pow, mul_pow]; ring
    -- Group tail `(i, j)` with `h + 1 ≤ i + j < 2 * M_deg` by `d = i + j`
    let Tail := (range M_deg ×ˢ range M_deg).filter (fun p : ℕ × ℕ ↦ ¬(p.1 + p.2 ≤ h))
    refine (l1_sum_le Tail (fun p ↦ g_ij p.1 p.2)).trans ?_
    refine (sum_le_sum fun p _ ↦ hl1_g p.1 p.2).trans ?_
    let D_max : ℕ := 2 * M_deg
    have hmaps_d : ∀ p ∈ Tail, p.1 + p.2 - (h + 1) ∈ range D_max := fun p hp ↦ by
      simp only [Tail, mem_filter, mem_product, mem_range] at hp
      rw [mem_range]; omega
    rw [← sum_fiberwise_of_maps_to hmaps_d]
    have hslice_d : ∀ r ∈ range D_max,
        ∑ p ∈ Tail.filter (fun p ↦ p.1 + p.2 - (h + 1) = r),
          ((u : ℝ) * a) ^ p.1 / (p.1.factorial : ℝ) *
            (((v : ℝ) * b) ^ p.2 / (p.2.factorial : ℝ)) ≤
        (β ^ (h + 1) / ((h + 1).factorial : ℝ)) * ((1 : ℝ) / 2) ^ r := by
      intro r _
      set d := h + 1 + r
      have hsub_antidiag :
          ∑ p ∈ Tail.filter (fun p ↦ p.1 + p.2 - (h + 1) = r),
            ((u : ℝ) * a) ^ p.1 / (p.1.factorial : ℝ) *
              (((v : ℝ) * b) ^ p.2 / (p.2.factorial : ℝ)) ≤
          ∑ i ∈ range (d + 1),
            ((u : ℝ) * a) ^ i / (i.factorial : ℝ) *
              (((v : ℝ) * b) ^ (d - i) / ((d - i).factorial : ℝ)) := by
        let emb_d : ℕ ↪ ℕ × ℕ :=
          ⟨fun i ↦ (i, d - i), fun i₁ i₂ h_eq ↦ (Prod.mk.inj h_eq).1⟩
        have hsub_map : Tail.filter (fun p ↦ p.1 + p.2 - (h + 1) = r) ⊆
            (range (d + 1)).map emb_d := by
          intro ⟨i, j⟩ hp
          simp only [Tail, mem_filter, mem_product, mem_range] at hp
          rw [mem_map]
          have hd_eq : i + j = d := by dsimp [d]; omega
          have hsub : d - i = j := by omega
          exact ⟨i, mem_range.2 (by omega), show emb_d i = (i, j) from Prod.ext rfl hsub⟩
        refine (sum_le_sum_of_subset_of_nonneg hsub_map fun _ _ _ ↦ by positivity).trans_eq ?_
        rw [sum_map]; rfl
      refine hsub_antidiag.trans ?_
      have hbinom_d : ∑ i ∈ range (d + 1),
            ((u : ℝ) * a) ^ i / (i.factorial : ℝ) *
              (((v : ℝ) * b) ^ (d - i) / ((d - i).factorial : ℝ)) =
          ((u : ℝ) * a + (v : ℝ) * b) ^ d / (d.factorial : ℝ) := by
        rw [add_pow, sum_div]
        refine sum_congr rfl fun i hi ↦ ?_
        have hid : i ≤ d := Nat.lt_succ_iff.1 (mem_range.1 hi)
        have hfac : ((d.choose i : ℕ) : ℝ) * ((i.factorial : ℝ) * ((d - i).factorial : ℝ)) =
            (d.factorial : ℝ) := by
          have := Nat.choose_mul_factorial_mul_factorial hid
          have hR : ((d.choose i : ℕ) : ℝ) * (i.factorial : ℝ) * ((d - i).factorial : ℝ) =
              (d.factorial : ℝ) := by exact_mod_cast this
          linarith
        have hif : (i.factorial : ℝ) ≠ 0 := Nat.cast_ne_zero.2 (Nat.factorial_ne_zero i)
        have hdf : ((d - i).factorial : ℝ) ≠ 0 := Nat.cast_ne_zero.2 (Nat.factorial_ne_zero _)
        have hDf : (d.factorial : ℝ) ≠ 0 := Nat.cast_ne_zero.2 (Nat.factorial_ne_zero d)
        field_simp
        linear_combination -((u : ℝ) * a) ^ i * ((v : ℝ) * b) ^ (d - i) * hfac
      rw [hbinom_d]
      have hpow_le : ((u : ℝ) * a + (v : ℝ) * b) ^ d ≤ β ^ d :=
        pow_le_pow_left₀ (by positivity) huab d
      have hfac_le : ((h + 1).factorial : ℝ) ≤ (d.factorial : ℝ) :=
        Nat.cast_le.2 (Nat.factorial_le (by dsimp [d]; omega))
      calc ((u : ℝ) * a + (v : ℝ) * b) ^ d / (d.factorial : ℝ)
          ≤ β ^ d / (d.factorial : ℝ) :=
            div_le_div_of_nonneg_right hpow_le (Nat.cast_nonneg _)
        _ ≤ β ^ d / ((h + 1).factorial : ℝ) :=
            div_le_div_of_nonneg_left (pow_nonneg hβ0 d)
              (Nat.cast_pos.2 (Nat.factorial_pos (h + 1))) hfac_le
        _ = (β ^ (h + 1) / ((h + 1).factorial : ℝ)) * β ^ r := by
            dsimp only [d]; rw [pow_add]; ring
        _ ≤ (β ^ (h + 1) / ((h + 1).factorial : ℝ)) * ((1 : ℝ) / 2) ^ r :=
            mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hβ0 hβ_half r) (by positivity)
    refine (sum_le_sum hslice_d).trans ?_
    rw [← mul_sum]
    calc (β ^ (h + 1) / ((h + 1).factorial : ℝ)) * ∑ r ∈ range D_max, ((1 : ℝ) / 2) ^ r
        ≤ (β ^ (h + 1) / ((h + 1).factorial : ℝ)) * 2 :=
          mul_le_mul_of_nonneg_left (sum_half_pow_le_two D_max) (by positivity)
      _ = 2 * β ^ (h + 1) / ((h + 1).factorial : ℝ) := by ring
  -- Combine over all `(k, v)` weighted by `E_hat k v` (`∑ E_hat ≤ 2`)
  let diffPoly : ℝ[X] :=
    quarticHeadApprox N h ΔP ΔQ E_hat -
      ∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)),
        C (E_hat k v) * termOf (1 + ΔP) (-X * (1 + ΔQ)) (2 * k + 1 - v, v)
  have hcoeff_diff : ∀ n, diffPoly.coeff n =
      (quarticHeadApprox N h ΔP ΔQ E_hat).coeff n -
        ∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)),
          E_hat k v * (termOf (1 + ΔP) (-X * (1 + ΔQ)) (2 * k + 1 - v, v)).coeff n := by
    intro n
    dsimp only [diffPoly]
    rw [coeff_sub, finsetSum_coeff]
    congr 1
    refine sum_congr rfl fun k _ ↦ ?_
    rw [finsetSum_coeff]
    exact sum_congr rfl fun v _ ↦ coeff_C_mul _
  simp_rw [← hcoeff_diff]
  refine (sum_abs_coeff_le_l1 diffPoly N).trans ?_
  have hdiff_sum : diffPoly =
      ∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)),
        C (E_hat k v) *
          ((∑ i ∈ range (h + 1), ∑ j ∈ range (h + 1 - i),
              C ((-1 : ℝ) ^ v * (((2 * k + 1 - v).choose i : ℕ) : ℝ) * ((v.choose j : ℕ) : ℝ)) *
                (X ^ (k + v) * ΔP ^ i * ΔQ ^ j)) -
            termOf (1 + ΔP) (-X * (1 + ΔQ)) (2 * k + 1 - v, v)) := by
    dsimp only [diffPoly]
    rw [hhead_swap, ← sum_sub_distrib]
    refine sum_congr rfl fun k _ ↦ ?_
    rw [← sum_sub_distrib]
    exact sum_congr rfl fun v _ ↦ (mul_sub _ _ _).symm
  rw [hdiff_sum]
  calc l1 (∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)),
          C (E_hat k v) *
            ((∑ i ∈ range (h + 1), ∑ j ∈ range (h + 1 - i),
                C ((-1 : ℝ) ^ v * (((2 * k + 1 - v).choose i : ℕ) : ℝ) *
                    ((v.choose j : ℕ) : ℝ)) *
                  (X ^ (k + v) * ΔP ^ i * ΔQ ^ j)) -
              termOf (1 + ΔP) (-X * (1 + ΔQ)) (2 * k + 1 - v, v)))
      ≤ ∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)),
          E_hat k v * (2 * β ^ (h + 1) / ((h + 1).factorial : ℝ)) := by
        refine (l1_sum_le _ _).trans (sum_le_sum fun k hk ↦ ?_)
        refine (l1_sum_le _ _).trans (sum_le_sum fun v hv ↦ ?_)
        refine (l1_mul_le _ _).trans ?_
        rw [l1_C, abs_of_nonneg (hE0 k (mem_range.1 hk) v (mem_range.1 hv))]
        exact mul_le_mul_of_nonneg_left
          (hpair_tail k (mem_range.1 hk) v (mem_range.1 hv))
          (hE0 k (mem_range.1 hk) v (mem_range.1 hv))
    _ = (∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)), E_hat k v) *
          (2 * β ^ (h + 1) / ((h + 1).factorial : ℝ)) := by
        simp_rw [← sum_mul]
    _ ≤ 2 * (2 * β ^ (h + 1) / ((h + 1).factorial : ℝ)) :=
        mul_le_mul_of_nonneg_right hmass (by positivity)
    _ = 4 * β ^ (h + 1) / ((h + 1).factorial : ℝ) := by ring

/-- Exact finite-cutoff reduction of `bivarKernel P Q μ n` for `n < N` when `Q.coeff 0 = 0` and
`μ` is supported on odd total degrees `(p.1 + p.2) % 2 = 1`. -/
lemma bivarKernel_odd_eq_grade_sum (P Q : ℝ[X]) (hQ : Q.coeff 0 = 0)
    (μ : ℕ × ℕ → ℝ) (hpar : ∀ p : ℕ × ℕ, (p.1 + p.2) % 2 = 0 → μ p = 0)
    {N n : ℕ} (hn : n < N) :
    bivarKernel P Q μ n =
      ∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)),
        μ (2 * k + 1 - v, v) * (termOf P Q (2 * k + 1 - v, v)).coeff n := by
  let S_kv : Finset (ℕ × ℕ) :=
    (range N ×ˢ range (2 * N + 2)).filter fun kv ↦ kv.2 < min (2 * kv.1 + 2) (N - kv.1)
  let φ : ℕ × ℕ → ℕ × ℕ := fun kv ↦ (2 * kv.1 + 1 - kv.2, kv.2)
  have hinj : Set.InjOn φ (S_kv : Set (ℕ × ℕ)) := by
    intro ⟨k₁, v₁⟩ h₁ ⟨k₂, v₂⟩ h₂ heq
    simp only [S_kv, Finset.mem_coe, mem_filter, mem_product, mem_range] at h₁ h₂
    simp only [φ, Prod.mk.injEq] at heq
    have hk_eq : k₁ = k₂ := by omega
    ext <;> simp [hk_eq, heq.2]
  unfold bivarKernel
  have hsupp : ∀ p : ℕ × ℕ, p ∉ S_kv.image φ → μ p * (termOf P Q p).coeff n = 0 := by
    intro ⟨u, v⟩ hp
    by_cases hp2 : (u + v) % 2 = 0
    · rw [hpar (u, v) hp2, zero_mul]
    · have hodd : (u + v) % 2 = 1 := by omega
      set k := (u + v) / 2
      have huv : u + v = 2 * k + 1 := by omega
      have hshift : shiftOf (u, v) = k := by unfold shiftOf; omega
      by_cases hkv : k + v < N
      · exfalso
        refine hp (mem_image.2 ⟨(k, v), ?_, ?_⟩)
        · simp only [S_kv, mem_filter, mem_product, mem_range]
          exact ⟨⟨by omega, by omega⟩, by omega⟩
        · have hu : 2 * k + 1 - v = u := by omega
          exact show φ (k, v) = (u, v) from Prod.ext hu rfl
      · rw [coeff_termOf_eq_zero P Q hQ (u, v) (by rw [hshift]; omega), mul_zero]
  rw [tsum_eq_sum hsupp, sum_image hinj]
  have hS_eq : ∑ x ∈ S_kv, μ (φ x) * (termOf P Q (φ x)).coeff n =
      ∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)),
        μ (2 * k + 1 - v, v) * (termOf P Q (2 * k + 1 - v, v)).coeff n := by
    have h1 : ∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)),
          μ (2 * k + 1 - v, v) * (termOf P Q (2 * k + 1 - v, v)).coeff n =
        ∑ k ∈ range N, ∑ v ∈ range (2 * N + 2),
          if v < min (2 * k + 2) (N - k) then
            μ (2 * k + 1 - v, v) * (termOf P Q (2 * k + 1 - v, v)).coeff n
          else 0 := by
      refine sum_congr rfl fun k hk ↦ ?_
      have hkN : k < N := mem_range.1 hk
      refine (sum_congr rfl fun v hv ↦ ?_).trans
        (sum_subset (range_subset_range.2 (by omega)) fun v _ hvnot ↦ ?_)
      · rw [ite_eq_left (mem_range.1 hv)]
      · rw [mem_range] at hvnot; exact ite_eq_right hvnot
    rw [h1, ← sum_product', sum_filter]
  exact hS_eq

/-- **Combined quartic finite-head `ℓ¹` error bound** (`check.py` `ERR_MAIN`):
combines the `3 ε_main` dyadic energy perturbation and the `4 β^{h + 1} / (h + 1)!` order-`h`
binomial truncation against `bivarKernel (1 + ΔP) (-X * (1 + ΔQ)) μ n` over `n < N`. -/
theorem quartic_head_total_l1_err_le {N h : ℕ} {ΔP ΔQ : ℝ[X]}
    (hP1 : l1 (1 + ΔP) ≤ 1) (hQ1 : l1 (-X * (1 + ΔQ)) ≤ 1)
    {β ε_three : ℝ} (hβ0 : 0 ≤ β) (hβ_half : β ≤ 1 / 2)
    (hΔP : (2 * (N : ℝ)) * l1 ΔP ≤ β)
    (hΔQ : (2 * (N : ℝ)) * (l1 ΔQ / 3) ≤ β)
    {E_hat : ℕ → ℕ → ℝ} {μ : ℕ × ℕ → ℝ}
    (hpar : ∀ p : ℕ × ℕ, (p.1 + p.2) % 2 = 0 → μ p = 0)
    (hE0 : ∀ k < N, ∀ v < min (2 * k + 2) (N - k), 0 ≤ E_hat k v)
    (hmass : ∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)), E_hat k v ≤ 2)
    (hE_err : ∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)),
      |E_hat k v - μ (2 * k + 1 - v, v)| ≤ ε_three) :
    ∑ n ∈ range N,
      |(quarticHeadApprox N h ΔP ΔQ E_hat).coeff n -
        bivarKernel (1 + ΔP) (-X * (1 + ΔQ)) μ n| ≤
      ε_three + 4 * β ^ (h + 1) / ((h + 1).factorial : ℝ) := by
  have hQ0 : (-X * (1 + ΔQ)).coeff 0 = 0 := by
    have : -X * (1 + ΔQ) = X * (-(1 + ΔQ)) := by ring
    rw [this, coeff_X_mul_zero]
  have htrunc := quartic_binom_trunc_l1_err_le (h := h) hβ0 hβ_half hΔP hΔQ hE0 hmass
  have hweight : ∑ n ∈ range N,
      |(∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)),
          E_hat k v * (termOf (1 + ΔP) (-X * (1 + ΔQ)) (2 * k + 1 - v, v)).coeff n) -
        (∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)),
          μ (2 * k + 1 - v, v) *
            (termOf (1 + ΔP) (-X * (1 + ΔQ)) (2 * k + 1 - v, v)).coeff n)| ≤
      ε_three := by
    let wPoly : ℝ[X] :=
      ∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)),
        C (E_hat k v - μ (2 * k + 1 - v, v)) *
          termOf (1 + ΔP) (-X * (1 + ΔQ)) (2 * k + 1 - v, v)
    have hcoeff : ∀ n, wPoly.coeff n =
        (∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)),
          E_hat k v * (termOf (1 + ΔP) (-X * (1 + ΔQ)) (2 * k + 1 - v, v)).coeff n) -
        (∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)),
          μ (2 * k + 1 - v, v) *
            (termOf (1 + ΔP) (-X * (1 + ΔQ)) (2 * k + 1 - v, v)).coeff n) := by
      intro n; dsimp only [wPoly]
      rw [finsetSum_coeff, ← sum_sub_distrib]
      refine sum_congr rfl fun k _ ↦ ?_
      rw [finsetSum_coeff, ← sum_sub_distrib]
      exact sum_congr rfl fun v _ ↦ by rw [coeff_C_mul]; ring
    simp_rw [← hcoeff]
    refine (sum_abs_coeff_le_l1 wPoly N).trans ?_
    refine (l1_sum_le _ _).trans ((sum_le_sum fun k _ ↦ (l1_sum_le _ _).trans
      (sum_le_sum fun v _ ↦ ?_)).trans hE_err)
    refine (l1_mul_le _ _).trans ?_
    rw [l1_C]
    exact (mul_le_mul_of_nonneg_left (l1_termOf_le_one hP1 hQ1 _) (abs_nonneg _)).trans_eq
      (mul_one _)
  calc ∑ n ∈ range N,
          |(quarticHeadApprox N h ΔP ΔQ E_hat).coeff n -
            bivarKernel (1 + ΔP) (-X * (1 + ΔQ)) μ n|
      = ∑ n ∈ range N,
          |(quarticHeadApprox N h ΔP ΔQ E_hat).coeff n -
            ∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)),
              μ (2 * k + 1 - v, v) *
                (termOf (1 + ΔP) (-X * (1 + ΔQ)) (2 * k + 1 - v, v)).coeff n| := by
        refine sum_congr rfl fun n hn ↦ ?_
        rw [bivarKernel_odd_eq_grade_sum _ _ hQ0 μ hpar (mem_range.1 hn)]
    _ ≤ (∑ n ∈ range N,
          |(quarticHeadApprox N h ΔP ΔQ E_hat).coeff n -
            ∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)),
              E_hat k v * (termOf (1 + ΔP) (-X * (1 + ΔQ)) (2 * k + 1 - v, v)).coeff n|) +
        (∑ n ∈ range N,
          |(∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)),
              E_hat k v * (termOf (1 + ΔP) (-X * (1 + ΔQ)) (2 * k + 1 - v, v)).coeff n) -
            (∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)),
              μ (2 * k + 1 - v, v) *
                (termOf (1 + ΔP) (-X * (1 + ΔQ)) (2 * k + 1 - v, v)).coeff n)|) := by
        rw [← sum_add_distrib]
        refine sum_le_sum fun n _ ↦ ?_
        set x := (quarticHeadApprox N h ΔP ΔQ E_hat).coeff n
        set y := ∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)),
          E_hat k v * (termOf (1 + ΔP) (-X * (1 + ΔQ)) (2 * k + 1 - v, v)).coeff n
        set z := ∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)),
          μ (2 * k + 1 - v, v) * (termOf (1 + ΔP) (-X * (1 + ΔQ)) (2 * k + 1 - v, v)).coeff n
        calc |x - z| = |(x - y) + (y - z)| := by ring_nf
          _ ≤ |x - y| + |y - z| := abs_add_le _ _
    _ ≤ 4 * β ^ (h + 1) / ((h + 1).factorial : ℝ) + ε_three := add_le_add htrunc hweight
    _ = ε_three + 4 * β ^ (h + 1) / ((h + 1).factorial : ℝ) := add_comm _ _

/-! ### 4. Reflected energy flooring and pre-contracted descending Horner evaluation -/

/-- Truncated signed division `Int.tdiv z D` differs from `z / D` by at most `1` (`D > 0`). -/
lemma abs_tdiv_sub_div_le_one {D : ℤ} (hD : 0 < D) (z : ℤ) :
    |((Int.tdiv z D : ℤ) : ℝ) - (z : ℝ) / (D : ℝ)| ≤ 1 := by
  have hDR : (0 : ℝ) < (D : ℝ) := Int.cast_pos.2 hD
  have hint : |D * Int.tdiv z D - z| ≤ D := by
    rcases le_or_gt 0 z with hz | hz
    · rw [Int.tdiv_eq_ediv_of_nonneg hz]
      have hdiv := Int.mul_ediv_add_emod z D
      have hm0 : 0 ≤ z % D := Int.emod_nonneg z hD.ne'
      have hm1 : z % D < D := Int.emod_lt_of_pos z hD
      exact abs_le.2 ⟨by omega, by omega⟩
    · have hnz : 0 ≤ -z := by omega
      have hneg : Int.tdiv z D = -Int.tdiv (-z) D := by
        have := Int.neg_tdiv (-z) D
        rwa [neg_neg] at this
      rw [hneg, Int.tdiv_eq_ediv_of_nonneg hnz, Int.mul_neg]
      set q := (-z) / D
      have hdiv := Int.mul_ediv_add_emod (-z) D
      change D * q + (-z) % D = -z at hdiv
      have hm0 : 0 ≤ (-z) % D := Int.emod_nonneg (-z) hD.ne'
      have hm1 : (-z) % D < D := Int.emod_lt_of_pos (-z) hD
      exact abs_le.2 ⟨by omega, by omega⟩
  have hR : |(D : ℝ) * ((Int.tdiv z D : ℤ) : ℝ) - (z : ℝ)| ≤ (D : ℝ) := by
    exact_mod_cast hint
  have hrew : ((Int.tdiv z D : ℤ) : ℝ) - (z : ℝ) / (D : ℝ) =
      ((D : ℝ) * ((Int.tdiv z D : ℤ) : ℝ) - (z : ℝ)) / (D : ℝ) := by
    field_simp
  rw [hrew, abs_div, abs_of_pos hDR, div_le_one hDR]
  exact hR

/-- Executable reflected energy table (`>> 26` = `/ 2 ^ 26`) at scale `2 ^ 90`, matching
lines 178–191 of `rotate.cpp`: `m_idx ∈ range 82` represents `m = m_idx - 40 ∈ [-40, 41]`,
`a = |m|`, `b = |1 - m|`, `δ = a % 2`, `i = u + a / 2`, `j = v + b / 2`. -/
def dyadicReflEnergy (N : ℕ) (re_int im_int : ℕ → ℕ → ℕ → ℤ) (δ i j : ℕ) : ℤ :=
  if δ < 2 ∧ i + j < N then
    ∑ m_idx ∈ range 82,
      let a := Int.natAbs ((m_idx : ℤ) - 40)
      let b := Int.natAbs (41 - (m_idx : ℤ))
      if a % 2 = δ ∧ a / 2 ≤ i ∧ b / 2 ≤ j then
        let u := i - a / 2
        let v := j - b / 2
        (re_int m_idx u v ^ 2 + im_int m_idx u v ^ 2) / (2 ^ 26 : ℤ)
      else 0
  else 0

/-- Exact reflected bidegree energy `∑_{m} (re_true_m(u, v)² + im_true_m(u, v)²)` at
bidegree `(2 i + δ, 2 j + 1 - δ)` for `δ < 2` and `i + j < N`. -/
def exactReflEnergy (N : ℕ) (re_true im_true : ℕ → ℕ → ℕ → ℝ) (δ i j : ℕ) : ℝ :=
  if δ < 2 ∧ i + j < N then
    ∑ m_idx ∈ range 82,
      let a := Int.natAbs ((m_idx : ℤ) - 40)
      let b := Int.natAbs (41 - (m_idx : ℤ))
      if a % 2 = δ ∧ a / 2 ≤ i ∧ b / 2 ≤ j then
        re_true m_idx (i - a / 2) (j - b / 2) ^ 2 +
          im_true m_idx (i - a / 2) (j - b / 2) ^ 2
      else 0
  else 0

/-- **Reflected `164`-slice mode error + `2 ^ 26` flooring theorem**
(`prism §§4–5`, `check.py` `check_errors`):
when `B = 2 ^ 58` (so `B ^ 2 = 2 ^ 26 * 2 ^ 90`), the floored reflected energy table
`dyadicReflEnergy / 2 ^ 90` differs in `ℓ¹` across `δ < 2`, `i + j < N` from `exactReflEnergy`
by at most `3 * (13 * L_ref / B) + (82 * N ^ 2) / 2 ^ 90`. -/
theorem refl_energy_floor_l1_err_le {B : ℤ} (hB58 : B = 2 ^ 58)
    {N L_ref : ℕ} (hB_large : ((13 * L_ref : ℕ) : ℝ) ≤ (B : ℝ))
    {re_true im_true : ℕ → ℕ → ℕ → ℝ} {re_int im_int : ℕ → ℕ → ℕ → ℤ}
    (hnorm : ∑ m_idx ∈ range 82,
      (frobSq N N (re_true m_idx) + frobSq N N (im_true m_idx)) ≤ 1)
    (hre_err : ∀ m_idx < 82,
      frobNorm N N (fun u v ↦ ((re_int m_idx u v : ℤ) : ℝ) / (B : ℝ) - re_true m_idx u v) ≤
        (L_ref : ℝ) / (B : ℝ))
    (him_err : ∀ m_idx < 82,
      frobNorm N N (fun u v ↦ ((im_int m_idx u v : ℤ) : ℝ) / (B : ℝ) - im_true m_idx u v) ≤
        (L_ref : ℝ) / (B : ℝ)) :
    ∑ δ ∈ range 2, ∑ j ∈ range N, ∑ i ∈ range (N - j),
      |((dyadicReflEnergy N re_int im_int δ i j : ℤ) : ℝ) / ((2 : ℝ) ^ 90) -
        exactReflEnergy N re_true im_true δ i j| ≤
      3 * (((13 * L_ref : ℕ) : ℝ) / (B : ℝ)) + ((82 * N ^ 2 : ℕ) : ℝ) / ((2 : ℝ) ^ 90) := by
  have hBp : 0 < B := by rw [hB58]; positivity
  have hBR : (0 : ℝ) < (B : ℝ) := Int.cast_pos.2 hBp
  have hBsq_eq : (B : ℝ) ^ 2 = ((2 : ℝ) ^ 26) * ((2 : ℝ) ^ 90) := by
    rw [hB58]; push_cast; norm_num
  -- Unfloored dyadic energy at scale `B ^ 2`
  let unfloored : ℕ → ℕ → ℕ → ℝ := fun δ i j ↦
    if δ < 2 ∧ i + j < N then
      ∑ m_idx ∈ range 82,
        let a := Int.natAbs ((m_idx : ℤ) - 40)
        let b := Int.natAbs (41 - (m_idx : ℤ))
        if a % 2 = δ ∧ a / 2 ≤ i ∧ b / 2 ≤ j then
          (((re_int m_idx (i - a / 2) (j - b / 2) : ℤ) : ℝ) / (B : ℝ)) ^ 2 +
            (((im_int m_idx (i - a / 2) (j - b / 2) : ℤ) : ℝ) / (B : ℝ)) ^ 2
        else 0
    else 0
  -- Part A: Flooring cost `|dyadicReflEnergy / 2^90 - unfloored| ≤ (82 * N^2) / 2^90`
  have hfloor_err : ∑ δ ∈ range 2, ∑ j ∈ range N, ∑ i ∈ range (N - j),
      |((dyadicReflEnergy N re_int im_int δ i j : ℤ) : ℝ) / ((2 : ℝ) ^ 90) -
        unfloored δ i j| ≤
      ((82 * N ^ 2 : ℕ) : ℝ) / ((2 : ℝ) ^ 90) := by
    have hpt_m : ∀ (m_idx u v : ℕ),
        |((((re_int m_idx u v ^ 2 + im_int m_idx u v ^ 2) / (2 ^ 26 : ℤ) : ℤ) : ℝ) /
            ((2 : ℝ) ^ 90)) -
          ((((re_int m_idx u v : ℤ) : ℝ) / (B : ℝ)) ^ 2 +
            (((im_int m_idx u v : ℤ) : ℝ) / (B : ℝ)) ^ 2)| ≤
        1 / ((2 : ℝ) ^ 90) := by
      intro m_idx u v
      set z : ℤ := re_int m_idx u v ^ 2 + im_int m_idx u v ^ 2
      have h26 : (0 : ℤ) < 2 ^ 26 := by positivity
      have hdiv := Int.mul_ediv_add_emod z (2 ^ 26)
      have hm0 : 0 ≤ z % (2 ^ 26) := Int.emod_nonneg z h26.ne'
      have hm1 : z % (2 ^ 26) < 2 ^ 26 := Int.emod_lt_of_pos z h26
      have habs_int : |(2 ^ 26 : ℤ) * (z / (2 ^ 26)) - z| ≤ 2 ^ 26 :=
        abs_le.2 ⟨by omega, by omega⟩
      have habsR : |((2 : ℝ) ^ 26) * ((z / (2 ^ 26 : ℤ) : ℤ) : ℝ) - (z : ℝ)| ≤ (2 : ℝ) ^ 26 := by
        exact_mod_cast habs_int
      have hrew : (((z / (2 ^ 26 : ℤ) : ℤ) : ℝ) / ((2 : ℝ) ^ 90)) -
          ((((re_int m_idx u v : ℤ) : ℝ) / (B : ℝ)) ^ 2 +
            (((im_int m_idx u v : ℤ) : ℝ) / (B : ℝ)) ^ 2) =
          (((2 : ℝ) ^ 26) * ((z / (2 ^ 26 : ℤ) : ℤ) : ℝ) - (z : ℝ)) /
            (((2 : ℝ) ^ 26) * ((2 : ℝ) ^ 90)) := by
        have hzR : (z : ℝ) = ((re_int m_idx u v : ℤ) : ℝ) ^ 2 +
            ((im_int m_idx u v : ℤ) : ℝ) ^ 2 := by dsimp only [z]; push_cast; ring
        rw [div_pow, div_pow, ← add_div, ← hzR, hBsq_eq]
        field_simp
      rw [hrew, abs_div, abs_of_pos (by positivity : (0 : ℝ) < ((2 : ℝ) ^ 26) * ((2 : ℝ) ^ 90))]
      calc |((2 : ℝ) ^ 26) * ((z / (2 ^ 26 : ℤ) : ℤ) : ℝ) - (z : ℝ)| /
              (((2 : ℝ) ^ 26) * ((2 : ℝ) ^ 90))
          ≤ ((2 : ℝ) ^ 26) / (((2 : ℝ) ^ 26) * ((2 : ℝ) ^ 90)) :=
            div_le_div_of_nonneg_right habsR (by positivity)
        _ = 1 / ((2 : ℝ) ^ 90) := by field_simp
    -- Sum over `δ < 2, j < N, i < N - j`, commute `m_idx < 82` outside, count `≤ N^2` pairs
    calc ∑ δ ∈ range 2, ∑ j ∈ range N, ∑ i ∈ range (N - j),
            |((dyadicReflEnergy N re_int im_int δ i j : ℤ) : ℝ) / ((2 : ℝ) ^ 90) -
              unfloored δ i j|
        ≤ ∑ δ ∈ range 2, ∑ j ∈ range N, ∑ i ∈ range (N - j),
            ∑ m_idx ∈ range 82,
              (if Int.natAbs ((m_idx : ℤ) - 40) % 2 = δ then (1 : ℝ) / ((2 : ℝ) ^ 90) else 0) := by
          refine sum_le_sum fun δ hδ ↦ sum_le_sum fun j hj ↦ sum_le_sum fun i hi ↦ ?_
          have hδ2 : δ < 2 := mem_range.1 hδ
          have hijN : i + j < N := by have := mem_range.1 hj; have := mem_range.1 hi; omega
          dsimp only [dyadicReflEnergy, unfloored]
          rw [ite_eq_left ⟨hδ2, hijN⟩, ite_eq_left ⟨hδ2, hijN⟩,
            Int.cast_sum, sum_div, ← sum_sub_distrib]
          refine (abs_sum_le_sum_abs _ _).trans (sum_le_sum fun m_idx _ ↦ ?_)
          by_cases h1 : Int.natAbs ((m_idx : ℤ) - 40) % 2 = δ ∧
              Int.natAbs ((m_idx : ℤ) - 40) / 2 ≤ i ∧ Int.natAbs (41 - (m_idx : ℤ)) / 2 ≤ j
          · rw [ite_eq_left h1, ite_eq_left h1, ite_eq_left h1.1]
            exact hpt_m m_idx (i - Int.natAbs ((m_idx : ℤ) - 40) / 2)
              (j - Int.natAbs (41 - (m_idx : ℤ)) / 2)
          · rw [ite_eq_right h1, ite_eq_right h1, Int.cast_zero, zero_div, sub_zero, abs_zero]
            split_ifs <;> positivity
      _ = ∑ j ∈ range N, ∑ i ∈ range (N - j), ∑ _m_idx ∈ range 82, (1 : ℝ) / ((2 : ℝ) ^ 90) := by
          rw [sum_comm]
          refine sum_congr rfl fun j _ ↦ ?_
          rw [sum_comm]
          refine sum_congr rfl fun i _ ↦ ?_
          rw [sum_comm]
          refine sum_congr rfl fun m_idx _ ↦ ?_
          have hpar_m : Int.natAbs ((m_idx : ℤ) - 40) % 2 ∈ range 2 :=
            mem_range.2 (Nat.mod_lt _ (by norm_num))
          rw [sum_ite_eq (range 2), ite_eq_left hpar_m]
      _ ≤ ∑ _j ∈ range N, ∑ _i ∈ range N, ((82 : ℝ) / ((2 : ℝ) ^ 90)) := by
          refine sum_le_sum fun j _ ↦ ?_
          refine (sum_le_sum_of_subset_of_nonneg (range_subset_range.2 (Nat.sub_le N j))
            fun _ _ _ ↦ by positivity).trans ?_
          refine sum_le_sum fun _ _ ↦ ?_
          simp [nsmul_eq_mul]; linarith
      _ = ((82 * N ^ 2 : ℕ) : ℝ) / ((2 : ℝ) ^ 90) := by
          simp only [sum_const, card_range, nsmul_eq_mul]; push_cast; ring
  -- Part B: Squared-energy perturbation `|unfloored - exactReflEnergy| ≤ 3 * (13 * L_ref / B)`
  -- Index `164` real/imag slices `s ∈ range 164` (`m_idx = s / 2`, `c = s % 2`) on `N × N`
  let S_refl : Finset (ℕ × ℕ × ℕ) := range 164 ×ˢ (range N ×ˢ range N)
  let T_refl : Finset (ℕ × ℕ × ℕ) :=
    (range 2 ×ˢ (range N ×ˢ range N)).filter fun t ↦ t.2.1 + t.2.2 < N
  let z_hat : ℕ × ℕ × ℕ → ℝ := fun suv ↦
    if suv.1 % 2 = 0 then
      ((re_int (suv.1 / 2) suv.2.1 suv.2.2 : ℤ) : ℝ) / (B : ℝ)
    else
      ((im_int (suv.1 / 2) suv.2.1 suv.2.2 : ℤ) : ℝ) / (B : ℝ)
  let z_true : ℕ × ℕ × ℕ → ℝ := fun suv ↦
    if suv.1 % 2 = 0 then
      re_true (suv.1 / 2) suv.2.1 suv.2.2
    else
      im_true (suv.1 / 2) suv.2.1 suv.2.2
  let proj_refl : ℕ × ℕ × ℕ → ℕ × ℕ × ℕ := fun suv ↦
    let m_idx := suv.1 / 2
    let a := Int.natAbs ((m_idx : ℤ) - 40)
    let b := Int.natAbs (41 - (m_idx : ℤ))
    (a % 2, suv.2.1 + a / 2, suv.2.2 + b / 2)
  have h164_split : ∀ g : ℕ → ℝ,
      ∑ s ∈ range 164, g s = ∑ m_idx ∈ range 82, (g (2 * m_idx) + g (2 * m_idx + 1)) := by
    intro g
    have : ∀ K : ℕ, ∑ s ∈ range (2 * K), g s =
        ∑ m ∈ range K, (g (2 * m) + g (2 * m + 1)) := by
      intro K; induction K with
      | zero => simp
      | succ K ih =>
        rw [show 2 * (K + 1) = 2 * K + 1 + 1 by omega, sum_range_succ, sum_range_succ, ih,
          sum_range_succ]; ring
    exact this 82
  have hz_norm : ∑ x ∈ S_refl, z_true x ^ 2 ≤ 1 := by
    dsimp only [S_refl]
    rw [sum_product, h164_split]
    refine (le_of_eq ?_).trans hnorm
    refine sum_congr rfl fun m_idx _ ↦ ?_
    have hev : ∑ uv ∈ range N ×ˢ range N, z_true (2 * m_idx, uv) ^ 2 =
        frobSq N N (re_true m_idx) := by
      rw [frobSq_eq_sum_product]
      refine sum_congr rfl fun uv _ ↦ ?_
      dsimp only [z_true]
      have h0 : (2 * m_idx) % 2 = 0 := by omega
      have h1 : (2 * m_idx) / 2 = m_idx := by omega
      rw [ite_eq_left h0, h1]
    have hodd : ∑ uv ∈ range N ×ˢ range N, z_true (2 * m_idx + 1, uv) ^ 2 =
        frobSq N N (im_true m_idx) := by
      rw [frobSq_eq_sum_product]
      refine sum_congr rfl fun uv _ ↦ ?_
      dsimp only [z_true]
      have h0 : ¬((2 * m_idx + 1) % 2 = 0) := by omega
      have h1 : (2 * m_idx + 1) / 2 = m_idx := by omega
      rw [ite_eq_right h0, h1]
    rw [hev, hodd]
  set ε_r : ℝ := ((13 * L_ref : ℕ) : ℝ) / (B : ℝ)
  have hεr0 : 0 ≤ ε_r := by positivity
  have hεr1 : ε_r ≤ 1 := (div_le_one hBR).2 hB_large
  have hz_err : ∑ x ∈ S_refl, (z_hat x - z_true x) ^ 2 ≤ ε_r ^ 2 := by
    dsimp only [S_refl]
    rw [sum_product, h164_split]
    have hper_m : ∀ m_idx ∈ range 82,
        (∑ uv ∈ range N ×ˢ range N, (z_hat (2 * m_idx, uv) - z_true (2 * m_idx, uv)) ^ 2) +
        (∑ uv ∈ range N ×ˢ range N, (z_hat (2 * m_idx + 1, uv) - z_true (2 * m_idx + 1, uv)) ^ 2) ≤
        2 * ((L_ref : ℝ) / (B : ℝ)) ^ 2 := by
      intro m_idx hm
      have hm82 : m_idx < 82 := mem_range.1 hm
      have hev : ∑ uv ∈ range N ×ˢ range N, (z_hat (2 * m_idx, uv) - z_true (2 * m_idx, uv)) ^ 2 =
          frobSq N N (fun u v ↦ ((re_int m_idx u v : ℤ) : ℝ) / (B : ℝ) - re_true m_idx u v) := by
        rw [frobSq_eq_sum_product]
        refine sum_congr rfl fun uv _ ↦ ?_
        dsimp only [z_hat, z_true]
        have h0 : (2 * m_idx) % 2 = 0 := by omega
        have h1 : (2 * m_idx) / 2 = m_idx := by omega
        rw [ite_eq_left h0, ite_eq_left h0, h1]
      have hodd : ∑ uv ∈ range N ×ˢ range N,
            (z_hat (2 * m_idx + 1, uv) - z_true (2 * m_idx + 1, uv)) ^ 2 =
          frobSq N N (fun u v ↦ ((im_int m_idx u v : ℤ) : ℝ) / (B : ℝ) - im_true m_idx u v) := by
        rw [frobSq_eq_sum_product]
        refine sum_congr rfl fun uv _ ↦ ?_
        dsimp only [z_hat, z_true]
        have h0 : ¬((2 * m_idx + 1) % 2 = 0) := by omega
        have h1 : (2 * m_idx + 1) / 2 = m_idx := by omega
        rw [ite_eq_right h0, ite_eq_right h0, h1]
      rw [hev, hodd]
      have b1 := (frobNorm_le_iff (by positivity)).1 (hre_err m_idx hm82)
      have b2 := (frobNorm_le_iff (by positivity)).1 (him_err m_idx hm82)
      linarith
    calc ∑ m_idx ∈ range 82,
            ((∑ uv ∈ range N ×ˢ range N, (z_hat (2 * m_idx, uv) - z_true (2 * m_idx, uv)) ^ 2) +
              (∑ uv ∈ range N ×ˢ range N,
                (z_hat (2 * m_idx + 1, uv) - z_true (2 * m_idx + 1, uv)) ^ 2))
        ≤ ∑ _m_idx ∈ range 82, 2 * ((L_ref : ℝ) / (B : ℝ)) ^ 2 := sum_le_sum hper_m
      _ = 164 * ((L_ref : ℝ) / (B : ℝ)) ^ 2 := by simp [nsmul_eq_mul]; ring
      _ ≤ 169 * ((L_ref : ℝ) / (B : ℝ)) ^ 2 :=
          mul_le_mul_of_nonneg_right (by norm_num) (sq_nonneg _)
      _ = ε_r ^ 2 := by dsimp only [ε_r]; push_cast; ring
  have hmode_err : ∑ δ ∈ range 2, ∑ j ∈ range N, ∑ i ∈ range (N - j),
      |unfloored δ i j - exactReflEnergy N re_true im_true δ i j| ≤ 3 * ε_r := by
    have hT_eq : ∀ f : ℕ → ℕ → ℕ → ℝ,
        ∑ δ ∈ range 2, ∑ j ∈ range N, ∑ i ∈ range (N - j), f δ i j =
          ∑ t ∈ T_refl, f t.1 t.2.1 t.2.2 := fun f ↦ by
      have h1 : ∑ δ ∈ range 2, ∑ j ∈ range N, ∑ i ∈ range (N - j), f δ i j =
          ∑ δ ∈ range 2, ∑ i ∈ range N, ∑ j ∈ range N,
            if i + j < N then f δ i j else 0 := by
        refine sum_congr rfl fun δ _ ↦ ?_
        calc ∑ j ∈ range N, ∑ i ∈ range (N - j), f δ i j
            = ∑ j ∈ range N, ∑ i ∈ range N, if i + j < N then f δ i j else 0 := by
              refine sum_congr rfl fun j hj ↦ ?_
              refine (sum_congr rfl fun i hi ↦ ?_).trans
                (sum_subset (range_subset_range.2 (Nat.sub_le N j)) fun i _ hinot ↦ ?_)
              · have := mem_range.1 hi; have := mem_range.1 hj
                rw [ite_eq_left (by omega)]
              · rw [mem_range] at hinot
                exact ite_eq_right (by omega)
          _ = ∑ i ∈ range N, ∑ j ∈ range N, if i + j < N then f δ i j else 0 := sum_comm
      rw [h1]
      dsimp only [T_refl]
      rw [sum_filter]
      simp_rw [sum_product]
    rw [hT_eq]
    have hfib := sum_fiber_abs_sq_sub_sq_le_three_mul S_refl T_refl proj_refl z_hat z_true
      hεr0 hεr1 hz_norm hz_err
    refine (le_of_eq ?_).trans hfib
    refine sum_congr rfl fun ⟨δ, i, j⟩ ht ↦ ?_
    simp only [T_refl, mem_filter, mem_product, mem_range] at ht
    obtain ⟨⟨hδ2, hiN, hjN⟩, hijN⟩ := ht
    have hbucket_eq : ∀ (r_fn i_fn : ℕ → ℕ → ℕ → ℝ),
        (∑ m_idx ∈ range 82,
          let a := Int.natAbs ((m_idx : ℤ) - 40)
          let b := Int.natAbs (41 - (m_idx : ℤ))
          if a % 2 = δ ∧ a / 2 ≤ i ∧ b / 2 ≤ j then
            r_fn m_idx (i - a / 2) (j - b / 2) ^ 2 + i_fn m_idx (i - a / 2) (j - b / 2) ^ 2
          else 0) =
        ∑ suv ∈ S_refl.filter (fun suv ↦ proj_refl suv = (δ, i, j)),
          (if suv.1 % 2 = 0 then r_fn (suv.1 / 2) suv.2.1 suv.2.2
            else i_fn (suv.1 / 2) suv.2.1 suv.2.2) ^ 2 := by
      intro r_fn i_fn
      -- Rewrite RHS by filtering `range 164 × range N × range N`
      dsimp only [S_refl]
      conv_rhs => rw [sum_filter, sum_product, h164_split]
      refine sum_congr rfl fun m_idx _ ↦ ?_
      set a := Int.natAbs ((m_idx : ℤ) - 40)
      set b := Int.natAbs (41 - (m_idx : ℤ))
      have hev0 : (2 * m_idx) % 2 = 0 := by omega
      have hev1 : (2 * m_idx) / 2 = m_idx := by omega
      have hod0 : ¬((2 * m_idx + 1) % 2 = 0) := by omega
      have hod1 : (2 * m_idx + 1) / 2 = m_idx := by omega
      by_cases hc : a % 2 = δ ∧ a / 2 ≤ i ∧ b / 2 ≤ j
      · rw [ite_eq_left hc]
        have huv_mem : (i - a / 2, j - b / 2) ∈ range N ×ˢ range N := by
          simp only [mem_product, mem_range]; omega
        have hsum_single : ∀ val : ℕ → ℕ → ℝ,
            ∑ uv ∈ range N ×ˢ range N,
              (if (a % 2, uv.1 + a / 2, uv.2 + b / 2) = (δ, i, j) then val uv.1 uv.2 else 0) =
            val (i - a / 2) (j - b / 2) := fun val ↦ by
          rw [sum_eq_single (i - a / 2, j - b / 2)]
          · rw [ite_eq_left (by simp only [Prod.mk.injEq]; exact ⟨hc.1, by omega, by omega⟩)]
          · intro ⟨u', v'⟩ _ hne
            refine ite_eq_right fun heq ↦ hne ?_
            simp only [Prod.mk.injEq] at heq ⊢
            omega
          · intro hnot; exfalso; exact hnot huv_mem
        have hs_r : ∑ uv ∈ range N ×ˢ range N,
            (if proj_refl (2 * m_idx, uv) = (δ, i, j) then
              (if (2 * m_idx) % 2 = 0 then r_fn ((2 * m_idx) / 2) uv.1 uv.2
                else i_fn ((2 * m_idx) / 2) uv.1 uv.2) ^ 2
            else 0) = r_fn m_idx (i - a / 2) (j - b / 2) ^ 2 := by
          simpa only [proj_refl, hev0, hev1, ↓reduceIte] using
            hsum_single (fun u' v' ↦ r_fn m_idx u' v' ^ 2)
        have hs_i : ∑ uv ∈ range N ×ˢ range N,
            (if proj_refl (2 * m_idx + 1, uv) = (δ, i, j) then
              (if (2 * m_idx + 1) % 2 = 0 then r_fn ((2 * m_idx + 1) / 2) uv.1 uv.2
                else i_fn ((2 * m_idx + 1) / 2) uv.1 uv.2) ^ 2
            else 0) = i_fn m_idx (i - a / 2) (j - b / 2) ^ 2 := by
          simpa only [proj_refl, hod0, hod1, ↓reduceIte] using
            hsum_single (fun u' v' ↦ i_fn m_idx u' v' ^ 2)
        rw [hs_r, hs_i]
      · rw [ite_eq_right hc]
        have hzero : ∀ s : ℕ, s / 2 = m_idx →
            ∑ uv ∈ range N ×ˢ range N,
              (if proj_refl (s, uv) = (δ, i, j) then
                (if s % 2 = 0 then r_fn (s / 2) uv.1 uv.2
                  else i_fn (s / 2) uv.1 uv.2) ^ 2
              else 0) = 0 := fun s hs ↦ by
          refine sum_eq_zero fun ⟨u', v'⟩ _ ↦ ite_eq_right fun heq ↦ hc ?_
          dsimp only [proj_refl] at heq
          rw [hs] at heq
          simp only [Prod.mk.injEq] at heq
          exact ⟨heq.1, by omega, by omega⟩
        rw [hzero (2 * m_idx) hev1, hzero (2 * m_idx + 1) hod1, add_zero]
    dsimp only [unfloored, exactReflEnergy]
    rw [ite_eq_left ⟨hδ2, hijN⟩, ite_eq_left ⟨hδ2, hijN⟩,
      hbucket_eq (fun m u v ↦ ((re_int m u v : ℤ) : ℝ) / (B : ℝ))
        (fun m u v ↦ ((im_int m u v : ℤ) : ℝ) / (B : ℝ)),
      hbucket_eq re_true im_true]
  -- Combine Part A and Part B
  calc ∑ δ ∈ range 2, ∑ j ∈ range N, ∑ i ∈ range (N - j),
          |((dyadicReflEnergy N re_int im_int δ i j : ℤ) : ℝ) / ((2 : ℝ) ^ 90) -
            exactReflEnergy N re_true im_true δ i j|
      ≤ (∑ δ ∈ range 2, ∑ j ∈ range N, ∑ i ∈ range (N - j),
          |unfloored δ i j - exactReflEnergy N re_true im_true δ i j|) +
        (∑ δ ∈ range 2, ∑ j ∈ range N, ∑ i ∈ range (N - j),
          |((dyadicReflEnergy N re_int im_int δ i j : ℤ) : ℝ) / ((2 : ℝ) ^ 90) -
            unfloored δ i j|) := by
        rw [← sum_add_distrib]
        refine sum_le_sum fun δ _ ↦ ?_
        rw [← sum_add_distrib]
        refine sum_le_sum fun j _ ↦ ?_
        rw [← sum_add_distrib]
        refine sum_le_sum fun i _ ↦ ?_
        set x := ((dyadicReflEnergy N re_int im_int δ i j : ℤ) : ℝ) / ((2 : ℝ) ^ 90)
        set y := unfloored δ i j
        set z := exactReflEnergy N re_true im_true δ i j
        calc |x - z| = |(y - z) + (x - y)| := by ring_nf
          _ ≤ |y - z| + |x - y| := abs_add_le _ _
    _ ≤ 3 * ε_r + ((82 * N ^ 2 : ℕ) : ℝ) / ((2 : ℝ) ^ 90) := add_le_add hmode_err hfloor_err

/-- Executable degree-3 shift step `p ↦ (X * (r / R_DEN - (1 - r / R_DEN) X)^2 * p) mod X^len`
with signed truncation toward zero (`Int.tdiv`), matching `shift` in `rotate.cpp` (126–136). -/
def hornerShift (R_DEN : ℤ) (len : ℕ) (r : ℤ) (p : ℕ → ℤ) (k : ℕ) : ℤ :=
  if k < len then
    if k = 0 then 0
    else if k = 1 then Int.tdiv (p 0 * (r * r)) (R_DEN * R_DEN)
    else if k = 2 then
      Int.tdiv (p 1 * (r * r) + p 0 * (2 * r * (r - R_DEN))) (R_DEN * R_DEN)
    else
      Int.tdiv (p (k - 1) * (r * r) + p (k - 2) * (2 * r * (r - R_DEN)) +
        p (k - 3) * ((r - R_DEN) * (r - R_DEN))) (R_DEN * R_DEN)
  else 0

/-- Descending fast-coordinate Horner accumulator for column `j`, matching lines 143–147 of
`rotate.cpp`. -/
def precontractAux (R_DEN a : ℤ) (E : ℕ → ℕ → ℤ) (M j : ℕ) : ℕ → ℕ → ℤ
  | 0, _ => 0
  | s + 1, k =>
    if k = 0 then
      if s < M then E (M - 1 - s) j else 0
    else
      hornerShift R_DEN (s + 1) a (precontractAux R_DEN a E M j s) k

/-- Pre-contracted fast-coordinate column `j < N` (`cols[j * N + k]` in `rotate.cpp`). -/
def precontractCol (R_DEN a : ℤ) (N : ℕ) (E : ℕ → ℕ → ℤ) (j k : ℕ) : ℤ :=
  if j < N then precontractAux R_DEN a E (N - j) j (N - j) k else 0

/-- Descending slow-coordinate Horner loop across `j = N - 1, …, 0`, matching lines 155–158 of
`rotate.cpp`. -/
def evalSlowLoop (R_DEN b : ℤ) (cols : ℕ → ℕ → ℤ) (N : ℕ) : ℕ → ℕ → ℤ
  | 0, _ => 0
  | s + 1, k =>
    if k < s + 1 then
      hornerShift R_DEN (s + 1) b (evalSlowLoop R_DEN b cols N s) k +
        (if s < N then cols (N - 1 - s) k else 0)
    else 0

/-- Final linear multiplier `(r / R_DEN - (1 - r / R_DEN) X) * p mod X^N` with `Int.tdiv`,
matching lines 159–161 of `rotate.cpp`. -/
def hornerLinear (R_DEN r : ℤ) (N : ℕ) (p : ℕ → ℤ) (k : ℕ) : ℤ :=
  if k < N then
    Int.tdiv (r * p k + (if 0 < k then (r - R_DEN) * p (k - 1) else 0)) R_DEN
  else 0

/-- Full single-parity Horner evaluation matching `eval_slow` in `rotate.cpp` (lines 153–163). -/
def evalSlow (R_DEN : ℤ) (N : ℕ) (a b : ℤ) (parity : Bool) (cols : ℕ → ℕ → ℤ) (k : ℕ) : ℤ :=
  let r := if parity then a else b
  hornerLinear R_DEN r N (evalSlowLoop R_DEN b cols N N) k

/-- Signed reflected Horner output `even[k] - odd[k]` (`0 ≤ k < N`) matching lines 205–208 of
`rotate.cpp`. -/
def dyadicReflHorner (R_DEN : ℤ) (N : ℕ) (a b : ℤ) (E_int : ℕ → ℕ → ℕ → ℤ) (k : ℕ) : ℤ :=
  evalSlow R_DEN N a b false (precontractCol R_DEN a N (E_int 0)) k -
    evalSlow R_DEN N a b true (precontractCol R_DEN a N (E_int 1)) k

private def vecPoly (len : ℕ) (p : ℕ → ℝ) : ℝ[X] :=
  ∑ k ∈ range len, monomial k (p k)

private lemma coeff_vecPoly (len : ℕ) (p : ℕ → ℝ) (k : ℕ) :
    (vecPoly len p).coeff k = if k < len then p k else 0 := by
  unfold vecPoly
  rw [finsetSum_coeff]
  simp only [coeff_monomial, Finsupp.single_apply]
  rw [sum_ite_eq' (range len) k]
  by_cases hk : k < len
  · rw [ite_eq_left (mem_range.2 hk), ite_eq_left hk]
  · rw [ite_eq_right (by rwa [mem_range]), ite_eq_right hk]

private lemma tri_step (s : ℕ) : s * (s - 1) / 2 + s = (s + 1) * s / 2 := by
  cases s with
  | zero => simp
  | succ t =>
    have heq : (t + 1 + 1) * (t + 1) = (t + 1) * t + 2 * (t + 1) := by ring
    rw [heq, Nat.add_mul_div_left _ _ (by norm_num : 0 < 2)]
    rfl

private lemma l1_vecPoly_le (len : ℕ) (p : ℕ → ℝ) :
    l1 (vecPoly len p) ≤ ∑ k ∈ range len, |p k| := by
  unfold vecPoly
  refine (l1_sum_le _ _).trans (le_of_eq ?_)
  exact sum_congr rfl fun k _ ↦ l1_monomial k (p k)

private lemma l1_X_mul_reflPoly_sq_le_one {q : ℝ} (hq0 : 0 ≤ q) (hq1 : q ≤ 1) :
    l1 (X * reflPoly q ^ 2) ≤ 1 := by
  have hr : l1 (reflPoly q) ≤ 1 := l1_reflPoly_le_one hq0 hq1
  calc l1 (X * reflPoly q ^ 2)
      ≤ l1 (X : ℝ[X]) * l1 (reflPoly q ^ 2) := l1_mul_le _ _
    _ ≤ 1 * (l1 (reflPoly q) ^ 2) := by
        rw [l1_X]; exact mul_le_mul_of_nonneg_left (l1_pow_le _ 2) zero_le_one
    _ ≤ 1 := by rw [one_mul]; exact pow_le_one₀ (l1_nonneg _) hr

/-- Single-step `ℓ¹` contraction + rounding bound for `hornerShift` against
`(X * reflPoly q ^ 2) * P`. -/
private lemma hornerShift_l1_err_le {R_DEN r : ℤ} (hRD : 0 < R_DEN)
    (hr0 : 0 ≤ r) (hr1 : r ≤ R_DEN)
    (s : ℕ) (p : ℕ → ℤ) (P : ℝ[X]) :
    let q := (r : ℝ) / (R_DEN : ℝ)
    ∑ k ∈ range (s + 1),
      |((hornerShift R_DEN (s + 1) r p k : ℤ) : ℝ) - ((X * reflPoly q ^ 2) * P).coeff k| ≤
      (s : ℝ) + ∑ m ∈ range s, |((p m : ℤ) : ℝ) - P.coeff m| := by
  intro q
  have hRDR : (0 : ℝ) < (R_DEN : ℝ) := Int.cast_pos.2 hRD
  have hq0 : 0 ≤ q := div_nonneg (by exact_mod_cast hr0) hRDR.le
  have hq1 : q ≤ 1 := (div_le_one hRDR).2 (Int.cast_le.2 hr1)
  have hRD2 : 0 < R_DEN * R_DEN := Int.mul_pos hRD hRD
  let unrnd : ℕ → ℝ := fun k ↦ ((X * reflPoly q ^ 2) * vecPoly s (fun m ↦ (p m : ℝ))).coeff k
  -- First, for `k < s + 1`, `((X * reflPoly q ^ 2) * P).coeff k` only uses `P.coeff m` for `m < s`
  have hexact_trunc : ∀ k < s + 1,
      ((X * reflPoly q ^ 2) * P).coeff k =
        ((X * reflPoly q ^ 2) * vecPoly s (fun m ↦ P.coeff m)).coeff k := by
    intro k hk
    rw [mul_assoc, mul_assoc]
    cases k with
    | zero => rw [coeff_X_mul_zero, coeff_X_mul_zero]
    | succ k' =>
      rw [coeff_X_mul, coeff_X_mul, coeff_mul, coeff_mul]
      refine sum_congr rfl fun ij hij ↦ ?_
      have h2 : ij.2 < s := by
        have := Finset.mem_antidiagonal.1 hij
        omega
      rw [coeff_vecPoly, ite_eq_left h2]
  -- Exact expansion of `reflPoly q ^ 2`
  have hrp_sq : reflPoly q ^ 2 =
      C (q ^ 2) + C (2 * q * (q - 1)) * X + C ((q - 1) ^ 2) * (X * X) := by
    simp only [reflPoly, map_pow, map_mul, map_sub, map_ofNat, map_one]
    ring
  -- Coefficient formula for `(X * reflPoly q ^ 2) * Q`
  have hshift_coeff : ∀ (Q : ℝ[X]) (k : ℕ),
      ((X * reflPoly q ^ 2) * Q).coeff k =
        if k = 0 then 0
        else if k = 1 then Q.coeff 0 * q ^ 2
        else if k = 2 then Q.coeff 1 * q ^ 2 + Q.coeff 0 * (2 * q * (q - 1))
        else Q.coeff (k - 1) * q ^ 2 + Q.coeff (k - 2) * (2 * q * (q - 1)) +
          Q.coeff (k - 3) * (q - 1) ^ 2 := by
    intro Q k
    rw [mul_assoc, hrp_sq]
    cases k with
    | zero => simp
    | succ k1 =>
      rw [coeff_X_mul]
      have hexpQ : (C (q ^ 2) + C (2 * q * (q - 1)) * X + C ((q - 1) ^ 2) * (X * X)) * Q =
          C (q ^ 2) * Q + C (2 * q * (q - 1)) * (X * Q) +
            C ((q - 1) ^ 2) * (X * (X * Q)) := by ring
      rw [hexpQ, coeff_add, coeff_add, coeff_C_mul, coeff_C_mul, coeff_C_mul]
      cases k1 with
      | zero =>
        simp; ring
      | succ k2 =>
        cases k2 with
        | zero =>
          simp [coeff_X_mul]; ring
        | succ k3 =>
          have h1 : ¬(k3 + 1 + 1 + 1 = 0) := by omega
          have h2 : ¬(k3 + 1 + 1 + 1 = 1) := by omega
          have h3 : ¬(k3 + 1 + 1 + 1 = 2) := by omega
          rw [ite_eq_right h1, ite_eq_right h2, ite_eq_right h3,
            coeff_X_mul, coeff_X_mul, coeff_X_mul]
          have s1 : k3 + 1 + 1 + 1 - 1 = k3 + 2 := by omega
          have s2 : k3 + 1 + 1 + 1 - 2 = k3 + 1 := by omega
          have s3 : k3 + 1 + 1 + 1 - 3 = k3 := by omega
          rw [s1, s2, s3]; ring
  -- Part A: Rounding error `∑_{k < s + 1} |hornerShift k - unrnd k| ≤ s`
  have hrnd : ∑ k ∈ range (s + 1),
      |((hornerShift R_DEN (s + 1) r p k : ℤ) : ℝ) - unrnd k| ≤ (s : ℝ) := by
    rw [sum_range_succ' _ s]
    have hk0 : |((hornerShift R_DEN (s + 1) r p 0 : ℤ) : ℝ) - unrnd 0| = 0 := by
      dsimp only [unrnd]
      rw [hshift_coeff]
      unfold hornerShift
      simp
    rw [hk0, add_zero]
    have hcoeff_m : ∀ k < s, (vecPoly s (fun m ↦ (p m : ℝ))).coeff k = (p k : ℝ) :=
      fun k hk ↦ by rw [coeff_vecPoly, ite_eq_left hk]
    have hpt1 : ∀ m ∈ range s,
        |((hornerShift R_DEN (s + 1) r p (m + 1) : ℤ) : ℝ) - unrnd (m + 1)| ≤ 1 := by
      intro m hm
      have hms : m < s := mem_range.1 hm
      have hms1 : m + 1 < s + 1 := by omega
      dsimp only [unrnd]
      rw [hshift_coeff]
      unfold hornerShift
      rw [ite_eq_left hms1]
      cases m with
      | zero =>
        simp only [Nat.reduceAdd, one_ne_zero, ↓reduceIte]
        rw [hcoeff_m 0 hms]
        have hq_eq : (p 0 : ℝ) * q ^ 2 =
            ((p 0 * (r * r) : ℤ) : ℝ) / ((R_DEN * R_DEN : ℤ) : ℝ) := by
          dsimp only [q]; push_cast; field_simp
        rw [hq_eq]
        exact abs_tdiv_sub_div_le_one hRD2 _
      | succ m1 =>
        cases m1 with
        | zero =>
          have ne0 : ¬(0 + 1 + 1 = 0) := by omega
          have ne1 : ¬(0 + 1 + 1 = 1) := by omega
          have eq2 : 0 + 1 + 1 = 2 := rfl
          rw [ite_eq_right ne0, ite_eq_right ne1, ite_eq_left eq2]
          rw [hcoeff_m 1 hms, hcoeff_m 0 (by omega)]
          have hq_eq : (p 1 : ℝ) * q ^ 2 + (p 0 : ℝ) * (2 * q * (q - 1)) =
              ((p 1 * (r * r) + p 0 * (2 * r * (r - R_DEN)) : ℤ) : ℝ) /
                ((R_DEN * R_DEN : ℤ) : ℝ) := by
            dsimp only [q]; push_cast; field_simp
          rw [hq_eq]
          exact abs_tdiv_sub_div_le_one hRD2 _
        | succ m2 =>
          have ne0 : ¬(m2 + 1 + 1 + 1 = 0) := by omega
          have ne1 : ¬(m2 + 1 + 1 + 1 = 1) := by omega
          have ne2 : ¬(m2 + 1 + 1 + 1 = 2) := by omega
          rw [ite_eq_right ne0, ite_eq_right ne1, ite_eq_right ne2]
          have s1 : m2 + 1 + 1 + 1 - 1 = m2 + 2 := by omega
          have s2 : m2 + 1 + 1 + 1 - 2 = m2 + 1 := by omega
          have s3 : m2 + 1 + 1 + 1 - 3 = m2 := by omega
          rw [s1, s2, s3,
            hcoeff_m (m2 + 2) (by omega),
            hcoeff_m (m2 + 1) (by omega),
            hcoeff_m m2 (by omega)]
          have hq_eq : (p (m2 + 2) : ℝ) * q ^ 2 + (p (m2 + 1) : ℝ) * (2 * q * (q - 1)) +
                (p m2 : ℝ) * (q - 1) ^ 2 =
              ((p (m2 + 2) * (r * r) + p (m2 + 1) * (2 * r * (r - R_DEN)) +
                p m2 * ((r - R_DEN) * (r - R_DEN)) : ℤ) : ℝ) /
                ((R_DEN * R_DEN : ℤ) : ℝ) := by
            dsimp only [q]; push_cast; field_simp
          rw [hq_eq]
          exact abs_tdiv_sub_div_le_one hRD2 _
    calc ∑ m ∈ range s, |((hornerShift R_DEN (s + 1) r p (m + 1) : ℤ) : ℝ) - unrnd (m + 1)|
        ≤ ∑ _m ∈ range s, (1 : ℝ) := sum_le_sum hpt1
      _ = (s : ℝ) := by simp
  -- Part B: Propagated `ℓ¹` contraction `∑ |unrnd k - ((X * reflPoly q^2) * P).coeff k|`
  have hprop : ∑ k ∈ range (s + 1),
      |unrnd k - ((X * reflPoly q ^ 2) * P).coeff k| ≤
      ∑ m ∈ range s, |((p m : ℤ) : ℝ) - P.coeff m| := by
    let Δ : ℝ[X] := vecPoly s (fun m ↦ ((p m : ℝ) - P.coeff m))
    have hrew_k : ∀ k ∈ range (s + 1),
        unrnd k - ((X * reflPoly q ^ 2) * P).coeff k =
          ((X * reflPoly q ^ 2) * Δ).coeff k := by
      intro k hk
      dsimp only [unrnd]
      rw [hexact_trunc k (mem_range.1 hk), ← coeff_sub, ← mul_sub]
      refine congrArg (fun Z : ℝ[X] ↦ ((X * reflPoly q ^ 2) * Z).coeff k) ?_
      unfold vecPoly Δ
      rw [← sum_sub_distrib]
      exact sum_congr rfl fun m _ ↦ (map_sub (monomial m) _ _).symm
    rw [sum_congr rfl fun k hk ↦ by rw [hrew_k k hk]]
    calc ∑ k ∈ range (s + 1), |((X * reflPoly q ^ 2) * Δ).coeff k|
        ≤ l1 ((X * reflPoly q ^ 2) * Δ) := sum_abs_coeff_le_l1 _ _
      _ ≤ l1 (X * reflPoly q ^ 2) * l1 Δ := l1_mul_le _ _
      _ ≤ 1 * l1 Δ := mul_le_mul_of_nonneg_right (l1_X_mul_reflPoly_sq_le_one hq0 hq1) (l1_nonneg _)
      _ ≤ ∑ m ∈ range s, |((p m : ℤ) : ℝ) - P.coeff m| := by
          rw [one_mul]; exact l1_vecPoly_le s _
  -- Combine Part A and Part B
  calc ∑ k ∈ range (s + 1),
          |((hornerShift R_DEN (s + 1) r p k : ℤ) : ℝ) - ((X * reflPoly q ^ 2) * P).coeff k|
      ≤ (∑ k ∈ range (s + 1), |((hornerShift R_DEN (s + 1) r p k : ℤ) : ℝ) - unrnd k|) +
        (∑ k ∈ range (s + 1), |unrnd k - ((X * reflPoly q ^ 2) * P).coeff k|) := by
        rw [← sum_add_distrib]
        refine sum_le_sum fun k _ ↦ ?_
        set x := ((hornerShift R_DEN (s + 1) r p k : ℤ) : ℝ)
        set y := unrnd k
        set z := ((X * reflPoly q ^ 2) * P).coeff k
        calc |x - z| = |(x - y) + (y - z)| := by ring_nf
          _ ≤ |x - y| + |y - z| := abs_add_le _ _
    _ ≤ (s : ℝ) + ∑ m ∈ range s, |((p m : ℤ) : ℝ) - P.coeff m| := add_le_add hrnd hprop

/-- Error bound for `precontractCol` on column `j < N`:
`∑_{k < N - j} |precontractCol j k - exactCol.coeff k|`
`≤ (N - j)(N - j - 1)/2 + ∑_{i < N - j} |E_int i j - E_true i j|`. -/
private lemma precontractCol_l1_err_le {R_DEN a : ℤ} (hRD : 0 < R_DEN)
    (ha0 : 0 ≤ a) (ha1 : a ≤ R_DEN)
    {N j : ℕ} (hj : j < N) (E_int : ℕ → ℕ → ℤ) (E_true : ℕ → ℕ → ℝ) :
    let a_q := (a : ℝ) / (R_DEN : ℝ)
    let P_col : ℝ[X] := ∑ i ∈ range (N - j), C (E_true i j) * (X * reflPoly a_q ^ 2) ^ i
    ∑ k ∈ range (N - j),
      |((precontractCol R_DEN a N E_int j k : ℤ) : ℝ) - P_col.coeff k| ≤
      (((N - j) * (N - j - 1) / 2 : ℕ) : ℝ) +
        ∑ i ∈ range (N - j), |((E_int i j : ℤ) : ℝ) - E_true i j| := by
  intro a_q P_col
  unfold precontractCol
  simp_rw [ite_eq_left hj]
  set M := N - j
  -- Inductive invariant for `s ≤ M`
  have haux : ∀ (s : ℕ) (hs : s ≤ M),
      let P_s : ℝ[X] := ∑ r ∈ range s, C (E_true (M - s + r) j) * (X * reflPoly a_q ^ 2) ^ r
      ∑ k ∈ range s,
        |((precontractAux R_DEN a E_int M j s k : ℤ) : ℝ) - P_s.coeff k| ≤
        ((s * (s - 1) / 2 : ℕ) : ℝ) +
          ∑ r ∈ range s, |((E_int (M - s + r) j : ℤ) : ℝ) - E_true (M - s + r) j| := by
    intro s
    induction s with
    | zero =>
      intro _; simp
    | succ s ih =>
      intro hs1
      have hsM : s < M := Nat.lt_of_succ_le hs1
      have ih_s := ih hsM.le
      set P_prev : ℝ[X] := ∑ r ∈ range s, C (E_true (M - s + r) j) * (X * reflPoly a_q ^ 2) ^ r
      set P_next : ℝ[X] :=
        ∑ r ∈ range (s + 1), C (E_true (M - (s + 1) + r) j) * (X * reflPoly a_q ^ 2) ^ r
      have hP_step : P_next = C (E_true (M - 1 - s) j) + (X * reflPoly a_q ^ 2) * P_prev := by
        dsimp only [P_next, P_prev]
        rw [sum_range_succ' _ s]
        simp only [add_zero, pow_zero, mul_one]
        have hidx0 : M - (s + 1) = M - 1 - s := by omega
        rw [hidx0, add_comm, mul_sum]
        congr 1
        refine sum_congr rfl fun r _ ↦ ?_
        have hidx_r : M - 1 - s + (r + 1) = M - s + r := by omega
        rw [hidx_r, pow_succ']; ring
      have hshift_s := hornerShift_l1_err_le hRD ha0 ha1 s
        (precontractAux R_DEN a E_int M j s) P_prev
      dsimp only at hshift_s ⊢
      -- Split `range (s + 1)` at `k = 0` and `k = m + 1` (`m < s`)
      rw [sum_range_succ' _ s]
      have hk0 : |((precontractAux R_DEN a E_int M j (s + 1) 0 : ℤ) : ℝ) - P_next.coeff 0| =
          |((E_int (M - 1 - s) j : ℤ) : ℝ) - E_true (M - 1 - s) j| := by
        have hp0 : P_next.coeff 0 = E_true (M - 1 - s) j := by
          rw [hP_step, coeff_add, coeff_C_zero, mul_assoc, coeff_X_mul_zero, add_zero]
        rw [hp0]
        simp only [precontractAux, ↓reduceIte, hsM]
      have hks : ∑ m ∈ range s,
            |((precontractAux R_DEN a E_int M j (s + 1) (m + 1) : ℤ) : ℝ) -
              P_next.coeff (m + 1)| =
          ∑ m ∈ range s,
            |((hornerShift R_DEN (s + 1) a (precontractAux R_DEN a E_int M j s) (m + 1) : ℤ) : ℝ) -
              ((X * reflPoly a_q ^ 2) * P_prev).coeff (m + 1)| := by
        refine sum_congr rfl fun m _ ↦ ?_
        have hp_m : P_next.coeff (m + 1) = ((X * reflPoly a_q ^ 2) * P_prev).coeff (m + 1) := by
          rw [hP_step, coeff_add, coeff_C_succ, zero_add]
        rw [hp_m]
        simp only [precontractAux, Nat.add_eq_zero_iff, one_ne_zero, and_false, ↓reduceIte]
      have hks_le : ∑ m ∈ range s,
            |((hornerShift R_DEN (s + 1) a (precontractAux R_DEN a E_int M j s) (m + 1) : ℤ) : ℝ) -
              ((X * reflPoly a_q ^ 2) * P_prev).coeff (m + 1)| ≤
          (s : ℝ) + ∑ m ∈ range s,
            |((precontractAux R_DEN a E_int M j s m : ℤ) : ℝ) - P_prev.coeff m| := by
        have h0_zero :
            |((hornerShift R_DEN (s + 1) a (precontractAux R_DEN a E_int M j s) 0 : ℤ) : ℝ) -
              ((X * reflPoly a_q ^ 2) * P_prev).coeff 0| = 0 := by
          rw [mul_assoc, coeff_X_mul_zero]; unfold hornerShift; simp
        change ∑ k ∈ range (s + 1),
            |((hornerShift R_DEN (s + 1) a (precontractAux R_DEN a E_int M j s) k : ℤ) : ℝ) -
              ((X * reflPoly a_q ^ 2) * P_prev).coeff k| ≤ _ at hshift_s
        rw [sum_range_succ' _ s, h0_zero, add_zero] at hshift_s
        exact hshift_s
      change (∑ m ∈ range s,
          |((precontractAux R_DEN a E_int M j (s + 1) (m + 1) : ℤ) : ℝ) - P_next.coeff (m + 1)|) +
        |((precontractAux R_DEN a E_int M j (s + 1) 0 : ℤ) : ℝ) - P_next.coeff 0| ≤ _
      rw [hk0, hks]
      have hsum_E : |((E_int (M - 1 - s) j : ℤ) : ℝ) - E_true (M - 1 - s) j| +
            ∑ r ∈ range s, |((E_int (M - s + r) j : ℤ) : ℝ) - E_true (M - s + r) j| =
          ∑ r ∈ range (s + 1),
            |((E_int (M - (s + 1) + r) j : ℤ) : ℝ) - E_true (M - (s + 1) + r) j| := by
        rw [sum_range_succ' _ s, add_comm]
        have h0 : M - (s + 1) + 0 = M - 1 - s := by omega
        rw [h0]
        congr 1
        refine sum_congr rfl fun r _ ↦ ?_
        have hr : M - (s + 1) + (r + 1) = M - s + r := by omega
        rw [hr]
      have htri_R : ((s * (s - 1) / 2 : ℕ) : ℝ) + (s : ℝ) = (((s + 1) * s / 2 : ℕ) : ℝ) := by
        exact_mod_cast tri_step s
      dsimp only at ih_s
      have hsub1 : s + 1 - 1 = s := rfl
      rw [hsub1]
      linarith [hks_le, ih_s, hsum_E, htri_R]
  have hM := haux M le_rfl
  simpa only [Nat.sub_self, zero_add] using hM

/-- Error bound for `evalSlow`:
`∑_{k < N} |evalSlow k - (reflPoly r_q * ∑_{j < N} P_col j * (X * reflPoly b_q ^ 2)^j).coeff k|`
is bounded by `N * (N + 1) / 2 + ∑_{j < N} ∑_{k < N - j} |cols j k - (P_col j).coeff k|`. -/
private lemma evalSlow_l1_err_le {R_DEN a b : ℤ} (hRD : 0 < R_DEN)
    (ha0 : 0 ≤ a) (ha1 : a ≤ R_DEN) (hb0 : 0 ≤ b) (hb1 : b ≤ R_DEN)
    (N : ℕ) (parity : Bool) (cols : ℕ → ℕ → ℤ) (P_col : ℕ → ℝ[X]) :
    let a_q := (a : ℝ) / (R_DEN : ℝ)
    let b_q := (b : ℝ) / (R_DEN : ℝ)
    let r_q := if parity then a_q else b_q
    let P_slow : ℝ[X] :=
      reflPoly r_q * ∑ j ∈ range N, P_col j * (X * reflPoly b_q ^ 2) ^ j
    ∑ k ∈ range N,
      |((evalSlow R_DEN N a b parity cols k : ℤ) : ℝ) - P_slow.coeff k| ≤
      ((N * (N + 1) / 2 : ℕ) : ℝ) +
        ∑ j ∈ range N, ∑ k ∈ range (N - j), |((cols j k : ℤ) : ℝ) - (P_col j).coeff k| := by
  intro a_q b_q r_q P_slow
  have hRDR : (0 : ℝ) < (R_DEN : ℝ) := Int.cast_pos.2 hRD
  -- Step 1: Inductive bound for `evalSlowLoop` across `s ≤ N`
  have hloop : ∀ (s : ℕ) (hs : s ≤ N),
      let Q_s : ℝ[X] := ∑ t ∈ range s, P_col (N - s + t) * (X * reflPoly b_q ^ 2) ^ t
      ∑ k ∈ range s,
        |((evalSlowLoop R_DEN b cols N s k : ℤ) : ℝ) - Q_s.coeff k| ≤
        ((s * (s - 1) / 2 : ℕ) : ℝ) +
          ∑ t ∈ range s, ∑ k ∈ range (s - t),
            |((cols (N - s + t) k : ℤ) : ℝ) - (P_col (N - s + t)).coeff k| := by
    intro s
    induction s with
    | zero => intro _; simp
    | succ s ih =>
      intro hs1
      have hsN : s < N := Nat.lt_of_succ_le hs1
      have ih_s := ih hsN.le
      set Q_prev : ℝ[X] := ∑ t ∈ range s, P_col (N - s + t) * (X * reflPoly b_q ^ 2) ^ t
      set Q_next : ℝ[X] :=
        ∑ t ∈ range (s + 1), P_col (N - (s + 1) + t) * (X * reflPoly b_q ^ 2) ^ t
      have hQ_step : Q_next = P_col (N - 1 - s) + (X * reflPoly b_q ^ 2) * Q_prev := by
        dsimp only [Q_next, Q_prev]
        rw [sum_range_succ' _ s]
        simp only [add_zero, pow_zero, mul_one]
        have h0 : N - (s + 1) = N - 1 - s := by omega
        rw [h0, add_comm, mul_sum]
        congr 1
        refine sum_congr rfl fun t _ ↦ ?_
        have ht : N - 1 - s + (t + 1) = N - s + t := by omega
        rw [ht, pow_succ']; ring
      have hshift_s := hornerShift_l1_err_le hRD hb0 hb1 s
        (evalSlowLoop R_DEN b cols N s) Q_prev
      dsimp only at hshift_s ih_s ⊢
      have hstep_sum : ∑ k ∈ range (s + 1),
            |((evalSlowLoop R_DEN b cols N (s + 1) k : ℤ) : ℝ) - Q_next.coeff k| ≤
          (∑ k ∈ range (s + 1),
            |((hornerShift R_DEN (s + 1) b (evalSlowLoop R_DEN b cols N s) k : ℤ) : ℝ) -
              ((X * reflPoly b_q ^ 2) * Q_prev).coeff k|) +
          (∑ k ∈ range (s + 1),
            |((cols (N - 1 - s) k : ℤ) : ℝ) - (P_col (N - 1 - s)).coeff k|) := by
        rw [← sum_add_distrib]
        refine sum_le_sum fun k hk ↦ ?_
        have hk1 : k < s + 1 := mem_range.1 hk
        unfold evalSlowLoop
        rw [ite_eq_left hk1, ite_eq_left hsN, hQ_step, coeff_add, Int.cast_add]
        set x1 := ((hornerShift R_DEN (s + 1) b (evalSlowLoop R_DEN b cols N s) k : ℤ) : ℝ)
        set x2 := ((cols (N - 1 - s) k : ℤ) : ℝ)
        set y1 := ((X * reflPoly b_q ^ 2) * Q_prev).coeff k
        set y2 := (P_col (N - 1 - s)).coeff k
        calc |(x1 + x2) - (y2 + y1)| = |(x1 - y1) + (x2 - y2)| := by ring_nf
          _ ≤ |x1 - y1| + |x2 - y2| := abs_add_le _ _
      have htri_R : ((s * (s - 1) / 2 : ℕ) : ℝ) + (s : ℝ) = (((s + 1) * s / 2 : ℕ) : ℝ) := by
        exact_mod_cast tri_step s
      have hcol_sum :
          (∑ k ∈ range (s + 1),
            |((cols (N - 1 - s) k : ℤ) : ℝ) - (P_col (N - 1 - s)).coeff k|) +
          (∑ t ∈ range s, ∑ k ∈ range (s - t),
            |((cols (N - s + t) k : ℤ) : ℝ) - (P_col (N - s + t)).coeff k|) =
          ∑ t ∈ range (s + 1), ∑ k ∈ range (s + 1 - t),
            |((cols (N - (s + 1) + t) k : ℤ) : ℝ) - (P_col (N - (s + 1) + t)).coeff k| := by
        conv_rhs => rw [sum_range_succ' _ s, add_comm]
        have hs0 : s + 1 - 0 = s + 1 := rfl
        have h0 : N - (s + 1) + 0 = N - 1 - s := by omega
        rw [hs0, h0]
        congr 1
        refine sum_congr rfl fun t _ ↦ ?_
        have ht1 : s + 1 - (t + 1) = s - t := by omega
        have ht2 : N - (s + 1) + (t + 1) = N - s + t := by omega
        rw [ht1, ht2]
      have hsub1 : s + 1 - 1 = s := rfl
      rw [hsub1]
      linarith [hstep_sum, hshift_s, ih_s, htri_R, hcol_sum]
  have hloopN := hloop N le_rfl
  dsimp only at hloopN
  simp only [Nat.sub_self, zero_add] at hloopN
  -- Step 2: Final `hornerLinear` multiplication by `reflPoly r_q`
  set Q_N : ℝ[X] := ∑ j ∈ range N, P_col j * (X * reflPoly b_q ^ 2) ^ j
  set pN : ℕ → ℤ := evalSlowLoop R_DEN b cols N N
  set r : ℤ := if parity then a else b
  have hr_bdd : 0 ≤ r ∧ r ≤ R_DEN := by dsimp only [r]; split_ifs <;> exact ⟨by omega, by omega⟩
  have hr_eq : (r : ℝ) / (R_DEN : ℝ) = r_q := by
    dsimp only [r, r_q, a_q, b_q]; split_ifs <;> rfl
  have hrq_bdd : 0 ≤ r_q ∧ r_q ≤ 1 := by
    rw [← hr_eq]
    exact ⟨div_nonneg (by exact_mod_cast hr_bdd.1) hRDR.le,
      (div_le_one hRDR).2 (Int.cast_le.2 hr_bdd.2)⟩
  let unrndL : ℕ → ℝ := fun k ↦ (reflPoly r_q * vecPoly N (fun m ↦ (pN m : ℝ))).coeff k
  have hlin_trunc : ∀ k < N,
      (reflPoly r_q * Q_N).coeff k =
        (reflPoly r_q * vecPoly N (fun m ↦ Q_N.coeff m)).coeff k := by
    intro k hk
    rw [coeff_mul, coeff_mul]
    refine sum_congr rfl fun ij hij ↦ ?_
    have h2 : ij.2 < N := by have := Finset.mem_antidiagonal.1 hij; omega
    rw [coeff_vecPoly, ite_eq_left h2]
  have hlin_rnd : ∑ k ∈ range N,
      |((hornerLinear R_DEN r N pN k : ℤ) : ℝ) - unrndL k| ≤ (N : ℝ) := by
    have hpt : ∀ k ∈ range N,
        |((hornerLinear R_DEN r N pN k : ℤ) : ℝ) - unrndL k| ≤ 1 := by
      intro k hk
      have hkN : k < N := mem_range.1 hk
      unfold hornerLinear
      rw [ite_eq_left hkN]
      dsimp only [unrndL]
      have hcoeff_L : (reflPoly r_q * vecPoly N (fun m ↦ (pN m : ℝ))).coeff k =
          ((r * pN k + (if 0 < k then (r - R_DEN) * pN (k - 1) else 0) : ℤ) : ℝ) /
            (R_DEN : ℝ) := by
        unfold reflPoly
        rw [sub_mul, coeff_sub, coeff_C_mul, mul_assoc, coeff_C_mul]
        cases k with
        | zero =>
          simp only [coeff_X_mul_zero, mul_zero, sub_zero, lt_irrefl, ↓reduceIte, add_zero]
          rw [coeff_vecPoly, ite_eq_left hkN, ← hr_eq]
          push_cast; field_simp
        | succ k' =>
          simp only [coeff_X_mul, Nat.succ_pos, ↓reduceIte, Nat.add_sub_cancel]
          rw [coeff_vecPoly, ite_eq_left hkN, coeff_vecPoly, ite_eq_left (by omega), ← hr_eq]
          push_cast; field_simp; ring
      rw [hcoeff_L]
      exact abs_tdiv_sub_div_le_one hRD _
    calc ∑ k ∈ range N, |((hornerLinear R_DEN r N pN k : ℤ) : ℝ) - unrndL k|
        ≤ ∑ _k ∈ range N, (1 : ℝ) := sum_le_sum hpt
      _ = (N : ℝ) := by simp
  have hlin_prop : ∑ k ∈ range N, |unrndL k - (reflPoly r_q * Q_N).coeff k| ≤
      ∑ m ∈ range N, |((pN m : ℤ) : ℝ) - Q_N.coeff m| := by
    let Δ : ℝ[X] := vecPoly N (fun m ↦ ((pN m : ℝ) - Q_N.coeff m))
    have hrew_k : ∀ k ∈ range N,
        unrndL k - (reflPoly r_q * Q_N).coeff k = (reflPoly r_q * Δ).coeff k := by
      intro k hk
      dsimp only [unrndL]
      rw [hlin_trunc k (mem_range.1 hk), ← coeff_sub, ← mul_sub]
      refine congrArg (fun Z : ℝ[X] ↦ (reflPoly r_q * Z).coeff k) ?_
      unfold vecPoly Δ
      rw [← sum_sub_distrib]
      exact sum_congr rfl fun m _ ↦ (map_sub (monomial m) _ _).symm
    rw [sum_congr rfl fun k hk ↦ by rw [hrew_k k hk]]
    calc ∑ k ∈ range N, |(reflPoly r_q * Δ).coeff k|
        ≤ l1 (reflPoly r_q * Δ) := sum_abs_coeff_le_l1 _ _
      _ ≤ l1 (reflPoly r_q) * l1 Δ := l1_mul_le _ _
      _ ≤ 1 * l1 Δ :=
          mul_le_mul_of_nonneg_right (l1_reflPoly_le_one hrq_bdd.1 hrq_bdd.2) (l1_nonneg _)
      _ ≤ ∑ m ∈ range N, |((pN m : ℝ) - Q_N.coeff m)| := by
          rw [one_mul]; exact l1_vecPoly_le N _
  have htri_NR : ((N * (N - 1) / 2 : ℕ) : ℝ) + (N : ℝ) = ((N * (N + 1) / 2 : ℕ) : ℝ) := by
    have : N * (N - 1) / 2 + N = N * (N + 1) / 2 := by
      simpa only [mul_comm (N + 1) N] using tri_step N
    exact_mod_cast this
  calc ∑ k ∈ range N, |((evalSlow R_DEN N a b parity cols k : ℤ) : ℝ) - P_slow.coeff k|
      ≤ (∑ k ∈ range N, |((hornerLinear R_DEN r N pN k : ℤ) : ℝ) - unrndL k|) +
        (∑ k ∈ range N, |unrndL k - (reflPoly r_q * Q_N).coeff k|) := by
        rw [← sum_add_distrib]
        refine sum_le_sum fun k _ ↦ ?_
        change |((hornerLinear R_DEN r N pN k : ℤ) : ℝ) - (reflPoly r_q * Q_N).coeff k| ≤ _
        set x := ((hornerLinear R_DEN r N pN k : ℤ) : ℝ)
        set y := unrndL k
        set z := (reflPoly r_q * Q_N).coeff k
        calc |x - z| = |(x - y) + (y - z)| := by ring_nf
          _ ≤ |x - y| + |y - z| := abs_add_le _ _
    _ ≤ (N : ℝ) + (((N * (N - 1) / 2 : ℕ) : ℝ) +
          ∑ j ∈ range N, ∑ k ∈ range (N - j), |((cols j k : ℤ) : ℝ) - (P_col j).coeff k|) :=
        add_le_add hlin_rnd (hlin_prop.trans hloopN)
    _ = ((N * (N + 1) / 2 : ℕ) : ℝ) +
          ∑ j ∈ range N, ∑ k ∈ range (N - j), |((cols j k : ℤ) : ℝ) - (P_col j).coeff k| := by
        linarith

private lemma sum_tri_plus_eval_le_four_cube (N : ℕ) :
    (∑ j ∈ range N, (N - j) * (N - j - 1) / 2) + N * (N + 1) / 2 ≤ 4 * N ^ 3 := by
  have h1 : ∑ j ∈ range N, (N - j) * (N - j - 1) / 2 ≤ ∑ _j ∈ range N, N * N := by
    refine sum_le_sum fun j _ ↦ ?_
    have a1 : N - j ≤ N := Nat.sub_le N j
    have a2 : N - j - 1 ≤ N := Nat.le_trans (Nat.sub_le _ _) a1
    exact Nat.le_trans (Nat.div_le_self _ 2) (Nat.mul_le_mul a1 a2)
  have h2 : ∑ _j ∈ range N, N * N = N ^ 3 := by
    simp only [sum_const, card_range, smul_eq_mul]; ring
  have h3 : N * (N + 1) / 2 ≤ 3 * N ^ 3 := by
    cases N with
    | zero => simp
    | succ m =>
      have : (m + 1) * (m + 2) ≤ 3 * (m + 1) ^ 3 := by nlinarith [sq_nonneg m]
      exact Nat.le_trans (Nat.div_le_self _ 2) this
  omega

/-- Exact finite-cutoff reduction of `bivarKernel (-reflPoly a_q) (reflPoly b_q) μ k` for `k < N`
when `μ` is supported on odd total degrees `(p.1 + p.2) % 2 = 1`. -/
lemma bivarKernel_neg_reflPoly_eq_horner_poly {a_q b_q : ℝ}
    (μ : ℕ × ℕ → ℝ) (hpar : ∀ p : ℕ × ℕ, (p.1 + p.2) % 2 = 0 → μ p = 0)
    {N k : ℕ} (hk : k < N) :
    bivarKernel (-reflPoly a_q) (reflPoly b_q) μ k =
      ((reflPoly b_q * ∑ j ∈ range N,
          (∑ i ∈ range (N - j),
            C (μ (2 * i, 2 * j + 1)) * (X * reflPoly a_q ^ 2) ^ i) *
          (X * reflPoly b_q ^ 2) ^ j) -
        (reflPoly a_q * ∑ j ∈ range N,
          (∑ i ∈ range (N - j),
            C (μ (2 * i + 1, 2 * j)) * (X * reflPoly a_q ^ 2) ^ i) *
          (X * reflPoly b_q ^ 2) ^ j)).coeff k := by
  let S_refl_idx : Finset (ℕ × ℕ × ℕ) :=
    (range 2 ×ˢ (range N ×ˢ range N)).filter fun t ↦ t.2.1 + t.2.2 < N
  let ψ : ℕ × ℕ × ℕ → ℕ × ℕ := fun t ↦ (2 * t.2.1 + t.1, 2 * t.2.2 + 1 - t.1)
  have hinj : Set.InjOn ψ (S_refl_idx : Set (ℕ × ℕ × ℕ)) := by
    intro ⟨δ₁, i₁, j₁⟩ h₁ ⟨δ₂, i₂, j₂⟩ h₂ heq
    simp only [S_refl_idx, Finset.mem_coe, mem_filter, mem_product, mem_range] at h₁ h₂
    simp only [ψ, Prod.mk.injEq] at heq
    have h_eq : δ₁ = δ₂ ∧ i₁ = i₂ ∧ j₁ = j₂ := by omega
    ext <;> simp [h_eq.1, h_eq.2.1, h_eq.2.2]
  unfold bivarKernel
  have hsupp : ∀ p : ℕ × ℕ, p ∉ S_refl_idx.image ψ →
      μ p * (termOf (-reflPoly a_q) (reflPoly b_q) p).coeff k = 0 := by
    intro ⟨u, v⟩ hp
    by_cases hp2 : (u + v) % 2 = 0
    · rw [hpar (u, v) hp2, zero_mul]
    · set δ := u % 2
      set i := u / 2
      set j := v / 2
      have hshift : shiftOf (u, v) = i + j := rfl
      by_cases hij : i + j < N
      · exfalso
        refine hp (mem_image.2 ⟨(δ, i, j), ?_, ?_⟩)
        · simp only [S_refl_idx, mem_filter, mem_product, mem_range]
          exact ⟨⟨by omega, by omega, by omega⟩, hij⟩
        · simp only [ψ, Prod.mk.injEq]; exact ⟨by omega, by omega⟩
      · have hzero : (termOf (-reflPoly a_q) (reflPoly b_q) (u, v)).coeff k = 0 := by
          unfold termOf
          rw [hshift, coeff_X_pow_mul', ite_eq_right (by omega)]
        rw [hzero, mul_zero]
  rw [tsum_eq_sum hsupp, sum_image hinj]
  -- Split `S_refl_idx` into `δ = 0` and `δ = 1`
  have hsplit_δ : ∑ t ∈ S_refl_idx,
        μ (ψ t) * (termOf (-reflPoly a_q) (reflPoly b_q) (ψ t)).coeff k =
      (∑ j ∈ range N, ∑ i ∈ range (N - j),
        μ (2 * i, 2 * j + 1) *
          (termOf (-reflPoly a_q) (reflPoly b_q) (2 * i, 2 * j + 1)).coeff k) +
      (∑ j ∈ range N, ∑ i ∈ range (N - j),
        μ (2 * i + 1, 2 * j) *
          (termOf (-reflPoly a_q) (reflPoly b_q) (2 * i + 1, 2 * j)).coeff k) := by
    let g : ℕ → ℕ → ℕ → ℝ := fun δ i j ↦
      μ (2 * i + δ, 2 * j + 1 - δ) *
        (termOf (-reflPoly a_q) (reflPoly b_q) (2 * i + δ, 2 * j + 1 - δ)).coeff k
    have h1 : ∑ t ∈ S_refl_idx, g t.1 t.2.1 t.2.2 =
        ∑ δ ∈ range 2, ∑ j ∈ range N, ∑ i ∈ range (N - j), g δ i j := by
      dsimp only [S_refl_idx]
      rw [sum_filter]
      simp_rw [sum_product]
      refine sum_congr rfl fun δ _ ↦ ?_
      rw [sum_comm]
      refine sum_congr rfl fun j hj ↦ ?_
      refine (sum_subset (range_subset_range.2 (Nat.sub_le N j)) fun i _ hinot ↦ ?_).symm.trans
        (sum_congr rfl fun i hi ↦ ?_)
      · rw [mem_range] at hinot; exact ite_eq_right (by omega)
      · have hij : i + j < N := by have := mem_range.1 hi; have := mem_range.1 hj; omega
        exact ite_eq_left hij
    change ∑ t ∈ S_refl_idx, g t.1 t.2.1 t.2.2 = _
    rw [h1, sum_range_succ, sum_range_one]
    rfl
  rw [hsplit_δ, coeff_sub]
  have hev_eq : (reflPoly b_q * ∑ j ∈ range N,
        (∑ i ∈ range (N - j),
          C (μ (2 * i, 2 * j + 1)) * (X * reflPoly a_q ^ 2) ^ i) *
        (X * reflPoly b_q ^ 2) ^ j).coeff k =
      ∑ j ∈ range N, ∑ i ∈ range (N - j),
        μ (2 * i, 2 * j + 1) *
          (termOf (-reflPoly a_q) (reflPoly b_q) (2 * i, 2 * j + 1)).coeff k := by
    rw [mul_sum, finsetSum_coeff]
    refine sum_congr rfl fun j _ ↦ ?_
    rw [sum_mul, mul_sum, finsetSum_coeff]
    refine sum_congr rfl fun i _ ↦ ?_
    have hpoly_ij : reflPoly b_q *
          (C (μ (2 * i, 2 * j + 1)) * (X * reflPoly a_q ^ 2) ^ i * (X * reflPoly b_q ^ 2) ^ j) =
        C (μ (2 * i, 2 * j + 1)) *
          termOf (-reflPoly a_q) (reflPoly b_q) (2 * i, 2 * j + 1) := by
      unfold termOf
      have hs : shiftOf (2 * i, 2 * j + 1) = i + j := by unfold shiftOf; omega
      dsimp only
      rw [hs, pow_add, mul_pow, mul_pow, pow_succ (reflPoly b_q) (2 * j),
        pow_mul (-reflPoly a_q) 2 i, pow_mul (reflPoly b_q) 2 j, neg_sq]
      ring
    rw [hpoly_ij, coeff_C_mul]
  have hodd_eq : -(reflPoly a_q * ∑ j ∈ range N,
        (∑ i ∈ range (N - j),
          C (μ (2 * i + 1, 2 * j)) * (X * reflPoly a_q ^ 2) ^ i) *
        (X * reflPoly b_q ^ 2) ^ j).coeff k =
      ∑ j ∈ range N, ∑ i ∈ range (N - j),
        μ (2 * i + 1, 2 * j) *
          (termOf (-reflPoly a_q) (reflPoly b_q) (2 * i + 1, 2 * j)).coeff k := by
    rw [← coeff_neg, ← neg_mul, mul_sum, finsetSum_coeff]
    refine sum_congr rfl fun j _ ↦ ?_
    rw [sum_mul, mul_sum, finsetSum_coeff]
    refine sum_congr rfl fun i _ ↦ ?_
    have hpoly_ij : (-reflPoly a_q) *
          (C (μ (2 * i + 1, 2 * j)) * (X * reflPoly a_q ^ 2) ^ i * (X * reflPoly b_q ^ 2) ^ j) =
        C (μ (2 * i + 1, 2 * j)) *
          termOf (-reflPoly a_q) (reflPoly b_q) (2 * i + 1, 2 * j) := by
      unfold termOf
      have hs : shiftOf (2 * i + 1, 2 * j) = i + j := by unfold shiftOf; omega
      dsimp only
      rw [hs, pow_add, mul_pow, mul_pow, pow_succ' (-reflPoly a_q) (2 * i),
        pow_mul (-reflPoly a_q) 2 i, pow_mul (reflPoly b_q) 2 j, neg_sq]
      ring
    rw [hpoly_ij, coeff_C_mul]
  linarith

/-- **Master reflected finite-head `ℓ¹` error theorem**
(`prism §§4–5`, `check.py` `ERR_REFL`):
combining the `164`-slice mode contraction (`3 * 13 * L_ref / B`), the `2 ^ 26` flooring
(`82 * N ^ 2 / 2 ^ 90`), and the two-parity pre-contracted descending Horner evaluation
(`8 * N ^ 3 / 2 ^ 90`), `dyadicReflHorner / 2 ^ 90` approximates
`bivarKernel (-reflPoly a_q) (reflPoly b_q) μ` across `k < N` within
`3 * (13 * L_ref / B) + (82 * N ^ 2 + 8 * N ^ 3) / 2 ^ 90`. -/
theorem refl_head_total_l1_err_le {B R_DEN a b : ℤ} (hB58 : B = 2 ^ 58)
    (hRD : 0 < R_DEN) (ha0 : 0 ≤ a) (ha1 : a ≤ R_DEN) (hb0 : 0 ≤ b) (hb1 : b ≤ R_DEN)
    {N L_ref : ℕ} (hB_large : ((13 * L_ref : ℕ) : ℝ) ≤ (B : ℝ))
    {re_true im_true : ℕ → ℕ → ℕ → ℝ} {re_int im_int : ℕ → ℕ → ℕ → ℤ}
    (hnorm : ∑ m_idx ∈ range 82,
      (frobSq N N (re_true m_idx) + frobSq N N (im_true m_idx)) ≤ 1)
    (hre_err : ∀ m_idx < 82,
      frobNorm N N (fun u v ↦ ((re_int m_idx u v : ℤ) : ℝ) / (B : ℝ) - re_true m_idx u v) ≤
        (L_ref : ℝ) / (B : ℝ))
    (him_err : ∀ m_idx < 82,
      frobNorm N N (fun u v ↦ ((im_int m_idx u v : ℤ) : ℝ) / (B : ℝ) - im_true m_idx u v) ≤
        (L_ref : ℝ) / (B : ℝ))
    {μ : ℕ × ℕ → ℝ} (hpar : ∀ p : ℕ × ℕ, (p.1 + p.2) % 2 = 0 → μ p = 0)
    (hμ_eq : ∀ δ < 2, ∀ i j, i + j < N →
      μ (2 * i + δ, 2 * j + 1 - δ) = exactReflEnergy N re_true im_true δ i j) :
    let a_q := (a : ℝ) / (R_DEN : ℝ)
    let b_q := (b : ℝ) / (R_DEN : ℝ)
    let E_int := dyadicReflEnergy N re_int im_int
    ∑ k ∈ range N,
      |((dyadicReflHorner R_DEN N a b E_int k : ℤ) : ℝ) / ((2 : ℝ) ^ 90) -
        bivarKernel (-reflPoly a_q) (reflPoly b_q) μ k| ≤
      3 * (((13 * L_ref : ℕ) : ℝ) / (B : ℝ)) +
        ((82 * N ^ 2 + 8 * N ^ 3 : ℕ) : ℝ) / ((2 : ℝ) ^ 90) := by
  intro a_q b_q E_int
  let S90 : ℝ := (2 : ℝ) ^ 90
  have hS90 : 0 < S90 := by dsimp only [S90]; positivity
  -- Scale `exactReflEnergy` by `S90` to compare unscaled integer Horner outputs
  let E_scaled : ℕ → ℕ → ℕ → ℝ := fun δ i j ↦ S90 * exactReflEnergy N re_true im_true δ i j
  let P_col0 : ℕ → ℝ[X] := fun j ↦
    ∑ i ∈ range (N - j), C (E_scaled 0 i j) * (X * reflPoly a_q ^ 2) ^ i
  let P_col1 : ℕ → ℝ[X] := fun j ↦
    ∑ i ∈ range (N - j), C (E_scaled 1 i j) * (X * reflPoly a_q ^ 2) ^ i
  let P_ev : ℝ[X] := reflPoly b_q * ∑ j ∈ range N, P_col0 j * (X * reflPoly b_q ^ 2) ^ j
  let P_od : ℝ[X] := reflPoly a_q * ∑ j ∈ range N, P_col1 j * (X * reflPoly b_q ^ 2) ^ j
  have hev_err : ∑ k ∈ range N,
      |((evalSlow R_DEN N a b false (precontractCol R_DEN a N (E_int 0)) k : ℤ) : ℝ) -
        P_ev.coeff k| ≤
      ((4 * N ^ 3 : ℕ) : ℝ) +
        ∑ j ∈ range N, ∑ i ∈ range (N - j), |((E_int 0 i j : ℤ) : ℝ) - E_scaled 0 i j| := by
    have h1 := evalSlow_l1_err_le hRD ha0 ha1 hb0 hb1 N false
      (precontractCol R_DEN a N (E_int 0)) P_col0
    change ∑ k ∈ range N,
        |((evalSlow R_DEN N a b false (precontractCol R_DEN a N (E_int 0)) k : ℤ) : ℝ) -
          P_ev.coeff k| ≤
        ((N * (N + 1) / 2 : ℕ) : ℝ) +
          ∑ j ∈ range N, ∑ k ∈ range (N - j),
            |((precontractCol R_DEN a N (E_int 0) j k : ℤ) : ℝ) - (P_col0 j).coeff k| at h1
    have h2 : ∑ j ∈ range N, ∑ k ∈ range (N - j),
          |((precontractCol R_DEN a N (E_int 0) j k : ℤ) : ℝ) - (P_col0 j).coeff k| ≤
        (∑ j ∈ range N, (((N - j) * (N - j - 1) / 2 : ℕ) : ℝ)) +
          ∑ j ∈ range N, ∑ i ∈ range (N - j), |((E_int 0 i j : ℤ) : ℝ) - E_scaled 0 i j| := by
      rw [← sum_add_distrib]
      exact sum_le_sum fun j hj ↦
        precontractCol_l1_err_le hRD ha0 ha1 (mem_range.1 hj) (E_int 0) (E_scaled 0)
    have h3 : (∑ j ∈ range N, (((N - j) * (N - j - 1) / 2 : ℕ) : ℝ)) +
          ((N * (N + 1) / 2 : ℕ) : ℝ) ≤ ((4 * N ^ 3 : ℕ) : ℝ) := by
      rw [← Nat.cast_sum, ← Nat.cast_add]
      exact Nat.cast_le.2 (sum_tri_plus_eval_le_four_cube N)
    linarith [h1, h2, h3]
  have hod_err : ∑ k ∈ range N,
      |((evalSlow R_DEN N a b true (precontractCol R_DEN a N (E_int 1)) k : ℤ) : ℝ) -
        P_od.coeff k| ≤
      ((4 * N ^ 3 : ℕ) : ℝ) +
        ∑ j ∈ range N, ∑ i ∈ range (N - j), |((E_int 1 i j : ℤ) : ℝ) - E_scaled 1 i j| := by
    have h1 := evalSlow_l1_err_le hRD ha0 ha1 hb0 hb1 N true
      (precontractCol R_DEN a N (E_int 1)) P_col1
    change ∑ k ∈ range N,
        |((evalSlow R_DEN N a b true (precontractCol R_DEN a N (E_int 1)) k : ℤ) : ℝ) -
          P_od.coeff k| ≤
        ((N * (N + 1) / 2 : ℕ) : ℝ) +
          ∑ j ∈ range N, ∑ k ∈ range (N - j),
            |((precontractCol R_DEN a N (E_int 1) j k : ℤ) : ℝ) - (P_col1 j).coeff k| at h1
    have h2 : ∑ j ∈ range N, ∑ k ∈ range (N - j),
          |((precontractCol R_DEN a N (E_int 1) j k : ℤ) : ℝ) - (P_col1 j).coeff k| ≤
        (∑ j ∈ range N, (((N - j) * (N - j - 1) / 2 : ℕ) : ℝ)) +
          ∑ j ∈ range N, ∑ i ∈ range (N - j), |((E_int 1 i j : ℤ) : ℝ) - E_scaled 1 i j| := by
      rw [← sum_add_distrib]
      exact sum_le_sum fun j hj ↦
        precontractCol_l1_err_le hRD ha0 ha1 (mem_range.1 hj) (E_int 1) (E_scaled 1)
    have h3 : (∑ j ∈ range N, (((N - j) * (N - j - 1) / 2 : ℕ) : ℝ)) +
          ((N * (N + 1) / 2 : ℕ) : ℝ) ≤ ((4 * N ^ 3 : ℕ) : ℝ) := by
      rw [← Nat.cast_sum, ← Nat.cast_add]
      exact Nat.cast_le.2 (sum_tri_plus_eval_le_four_cube N)
    linarith [h1, h2, h3]
  -- Relate `(P_ev - P_od).coeff k / S90` to `bivarKernel (-reflPoly a_q) (reflPoly b_q) μ k`
  have hbk_eq : ∀ k ∈ range N,
      (P_ev.coeff k - P_od.coeff k) / S90 =
        bivarKernel (-reflPoly a_q) (reflPoly b_q) μ k := by
    intro k hk
    have hkN : k < N := mem_range.1 hk
    rw [bivarKernel_neg_reflPoly_eq_horner_poly μ hpar hkN, coeff_sub]
    have h0_sc : P_ev = C S90 * (reflPoly b_q * ∑ j ∈ range N,
        (∑ i ∈ range (N - j), C (μ (2 * i, 2 * j + 1)) * (X * reflPoly a_q ^ 2) ^ i) *
        (X * reflPoly b_q ^ 2) ^ j) := by
      dsimp only [P_ev, P_col0, E_scaled]
      have hsum_sc : ∑ j ∈ range N,
            (∑ i ∈ range (N - j),
              C (S90 * exactReflEnergy N re_true im_true 0 i j) * (X * reflPoly a_q ^ 2) ^ i) *
            (X * reflPoly b_q ^ 2) ^ j =
          C S90 * ∑ j ∈ range N,
            (∑ i ∈ range (N - j), C (μ (2 * i, 2 * j + 1)) * (X * reflPoly a_q ^ 2) ^ i) *
            (X * reflPoly b_q ^ 2) ^ j := by
        rw [mul_sum]
        refine sum_congr rfl fun j hj ↦ ?_
        rw [← mul_assoc]
        refine congrArg (· * (X * reflPoly b_q ^ 2) ^ j) ?_
        rw [mul_sum]
        refine sum_congr rfl fun i hi ↦ ?_
        have hij : i + j < N := by have := mem_range.1 hj; have := mem_range.1 hi; omega
        have hμ0 := hμ_eq 0 (by norm_num) i j hij
        rw [Nat.add_zero, Nat.sub_zero] at hμ0
        rw [← hμ0, map_mul, mul_assoc]
      rw [hsum_sc]; ring
    have h1_sc : P_od = C S90 * (reflPoly a_q * ∑ j ∈ range N,
        (∑ i ∈ range (N - j), C (μ (2 * i + 1, 2 * j)) * (X * reflPoly a_q ^ 2) ^ i) *
        (X * reflPoly b_q ^ 2) ^ j) := by
      dsimp only [P_od, P_col1, E_scaled]
      have hsum_sc : ∑ j ∈ range N,
            (∑ i ∈ range (N - j),
              C (S90 * exactReflEnergy N re_true im_true 1 i j) * (X * reflPoly a_q ^ 2) ^ i) *
            (X * reflPoly b_q ^ 2) ^ j =
          C S90 * ∑ j ∈ range N,
            (∑ i ∈ range (N - j), C (μ (2 * i + 1, 2 * j)) * (X * reflPoly a_q ^ 2) ^ i) *
            (X * reflPoly b_q ^ 2) ^ j := by
        rw [mul_sum]
        refine sum_congr rfl fun j hj ↦ ?_
        rw [← mul_assoc]
        refine congrArg (· * (X * reflPoly b_q ^ 2) ^ j) ?_
        rw [mul_sum]
        refine sum_congr rfl fun i hi ↦ ?_
        have hij : i + j < N := by have := mem_range.1 hj; have := mem_range.1 hi; omega
        have hμ1 := hμ_eq 1 (by norm_num) i j hij
        rw [Nat.add_sub_cancel] at hμ1
        rw [← hμ1, map_mul, mul_assoc]
      rw [hsum_sc]; ring
    rw [h0_sc, h1_sc, coeff_C_mul, coeff_C_mul]
    field_simp
  -- Divide unscaled Horner error by `S90` and combine with `refl_energy_floor_l1_err_le`
  have hfloor := refl_energy_floor_l1_err_le hB58 hB_large hnorm hre_err him_err
  have habs_div_S90 : ∀ x y : ℝ, |x - S90 * y| / S90 = |x / S90 - y| := fun x y ↦ by
    conv_lhs => rhs; rw [← abs_of_pos hS90]
    rw [← abs_div]
    congr 1; field_simp
  have hunscaled_sum :
      (∑ j ∈ range N, ∑ i ∈ range (N - j), |((E_int 0 i j : ℤ) : ℝ) - E_scaled 0 i j| +
        ∑ j ∈ range N, ∑ i ∈ range (N - j), |((E_int 1 i j : ℤ) : ℝ) - E_scaled 1 i j|) / S90 =
      ∑ δ ∈ range 2, ∑ j ∈ range N, ∑ i ∈ range (N - j),
        |((E_int δ i j : ℤ) : ℝ) / S90 - exactReflEnergy N re_true im_true δ i j| := by
    rw [sum_range_succ, sum_range_one, add_comm (∑ j ∈ range N, _), add_div]
    have hdiv_δ : ∀ δ : ℕ,
        (∑ j ∈ range N, ∑ i ∈ range (N - j), |((E_int δ i j : ℤ) : ℝ) - E_scaled δ i j|) / S90 =
          ∑ j ∈ range N, ∑ i ∈ range (N - j),
            |((E_int δ i j : ℤ) : ℝ) / S90 - exactReflEnergy N re_true im_true δ i j| := by
      intro δ
      rw [sum_div]
      refine sum_congr rfl fun j _ ↦ ?_
      rw [sum_div]
      refine sum_congr rfl fun i _ ↦ ?_
      exact habs_div_S90 _ _
    rw [hdiv_δ 0, hdiv_δ 1, add_comm]
  have hhorner_comb : ∑ k ∈ range N,
      |((dyadicReflHorner R_DEN N a b E_int k : ℤ) : ℝ) / S90 -
        bivarKernel (-reflPoly a_q) (reflPoly b_q) μ k| ≤
      ((8 * N ^ 3 : ℕ) : ℝ) / S90 +
        ∑ δ ∈ range 2, ∑ j ∈ range N, ∑ i ∈ range (N - j),
          |((E_int δ i j : ℤ) : ℝ) / S90 - exactReflEnergy N re_true im_true δ i j| := by
    have hpt : ∀ k ∈ range N,
        |((dyadicReflHorner R_DEN N a b E_int k : ℤ) : ℝ) / S90 -
          bivarKernel (-reflPoly a_q) (reflPoly b_q) μ k| ≤
        (|((evalSlow R_DEN N a b false (precontractCol R_DEN a N (E_int 0)) k : ℤ) : ℝ) -
            P_ev.coeff k| +
          |((evalSlow R_DEN N a b true (precontractCol R_DEN a N (E_int 1)) k : ℤ) : ℝ) -
            P_od.coeff k|) / S90 := by
      intro k hk
      rw [← hbk_eq k hk]
      unfold dyadicReflHorner
      rw [Int.cast_sub, ← sub_div, abs_div, abs_of_pos hS90]
      refine div_le_div_of_nonneg_right ?_ hS90.le
      set e0 := ((evalSlow R_DEN N a b false (precontractCol R_DEN a N (E_int 0)) k : ℤ) : ℝ)
      set e1 := ((evalSlow R_DEN N a b true (precontractCol R_DEN a N (E_int 1)) k : ℤ) : ℝ)
      calc |(e0 - e1) - (P_ev.coeff k - P_od.coeff k)|
          = |(e0 - P_ev.coeff k) + (-(e1 - P_od.coeff k))| := by ring_nf
        _ ≤ |e0 - P_ev.coeff k| + |-(e1 - P_od.coeff k)| := abs_add_le _ _
        _ = |e0 - P_ev.coeff k| + |e1 - P_od.coeff k| := by rw [abs_neg]
    calc ∑ k ∈ range N,
            |((dyadicReflHorner R_DEN N a b E_int k : ℤ) : ℝ) / S90 -
              bivarKernel (-reflPoly a_q) (reflPoly b_q) μ k|
        ≤ (∑ k ∈ range N,
            (|((evalSlow R_DEN N a b false (precontractCol R_DEN a N (E_int 0)) k : ℤ) : ℝ) -
                P_ev.coeff k| +
              |((evalSlow R_DEN N a b true (precontractCol R_DEN a N (E_int 1)) k : ℤ) : ℝ) -
                P_od.coeff k|)) / S90 := by
          rw [sum_div]; exact sum_le_sum hpt
      _ ≤ ((((4 * N ^ 3 : ℕ) : ℝ) +
            ∑ j ∈ range N, ∑ i ∈ range (N - j), |((E_int 0 i j : ℤ) : ℝ) - E_scaled 0 i j|) +
          (((4 * N ^ 3 : ℕ) : ℝ) +
            ∑ j ∈ range N, ∑ i ∈ range (N - j), |((E_int 1 i j : ℤ) : ℝ) - E_scaled 1 i j|)) /
            S90 := by
          rw [sum_add_distrib]
          exact div_le_div_of_nonneg_right (add_le_add hev_err hod_err) hS90.le
      _ = ((8 * N ^ 3 : ℕ) : ℝ) / S90 +
            ∑ δ ∈ range 2, ∑ j ∈ range N, ∑ i ∈ range (N - j),
              |((E_int δ i j : ℤ) : ℝ) / S90 - exactReflEnergy N re_true im_true δ i j| := by
          rw [← hunscaled_sum]; push_cast; ring
  refine hhorner_comb.trans ?_
  dsimp only [S90, E_int] at hhorner_comb ⊢
  have h82_8 : ((8 * N ^ 3 : ℕ) : ℝ) / ((2 : ℝ) ^ 90) +
      (3 * (((13 * L_ref : ℕ) : ℝ) / (B : ℝ)) + ((82 * N ^ 2 : ℕ) : ℝ) / ((2 : ℝ) ^ 90)) =
      3 * (((13 * L_ref : ℕ) : ℝ) / (B : ℝ)) +
        ((82 * N ^ 2 + 8 * N ^ 3 : ℕ) : ℝ) / ((2 : ℝ) ^ 90) := by
    push_cast; ring
  linarith [hfloor, h82_8]

end

end Grothe.Upper.Weighted
