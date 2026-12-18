import QuantumXY.Refined
import QuantumXY.Compact

/-! Keeping the part of the ZZ Schur square forced by individual edge weights.
For fixed i the vectors (Jᵢψ + Jⱼψ)/2 have nonnegative pairwise inner products.
This gives a direct proof in the real Pauli model without diagonalizing any operator. -/
noncomputable section
namespace QuantumXY.Refined

def zzCredit (y q : ℝ) : ℝ :=
  (max 0 (2*h0*q-h0*(1-y)+tau y))^2 / (q*(1+y))

/-- The selected affine correction cancels the shift for every vertex.
The identity also holds for a zero transition probability. -/
theorem zzCredit_eq (y q : ℝ) (hq : 0 ≤ q) :
    zzCredit y q = 97344/1000000*q/(1+y) := by
  have he : 2*h0*q-h0*(1-y)+tau y = 312/1000*q := by
    unfold h0 tau t0 t1
    ring
  unfold zzCredit
  rw [he, max_eq_right (by positivity), ← div_div]
  congr 1
  rcases hq.eq_or_lt with rfl | hp
  · norm_num
  field_simp
  ring

variable {V H R : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]
  [NormedAddCommGroup R] [InnerProductSpace ℝ R] (P : Pauli V H) {ψ : H}

private lemma commute_J (i j : V) (x : H) : P.J i (P.J j x) = P.J j (P.J i x) := by
  by_cases hij : i = j
  · rw [hij]
  unfold Pauli.J
  rw [← P.xy (Ne.symm hij), P.xx hij, P.yy hij, P.xy hij]

private lemma zz_triangle (hψ : ‖ψ‖ = 1) (i j k : V) :
    0 ≤ 1 - P.z ψ i j - P.z ψ i k - P.z ψ j k := by
  let d := P.J i (P.J j (P.J k ψ))
  have hi : inner ℝ (P.J i ψ) d = P.z ψ j k := by
    unfold d
    rw [P.isoJ, P.skew]
    rfl
  have hj : inner ℝ (P.J j ψ) d = P.z ψ i k := by
    unfold d
    rw [commute_J P i j, P.isoJ, P.skew]
    rfl
  have hk : inner ℝ (P.J k ψ) d = P.z ψ i j := by
    unfold d
    rw [commute_J P j k, commute_J P i k, P.isoJ, P.skew]
    rfl
  have hd : ‖d‖ = 1 := by simp only [d, P.normJ, hψ]
  have hs := sq_nonneg ‖P.J i ψ + P.J j ψ + P.J k ψ - d‖
  simp only [norm_sub_sq_real, norm_add_sq_real, inner_add_left, hi, hj, hk, hd, P.normJ, hψ] at hs
  unfold Pauli.z at *
  linarith only [hs]

variable [Fintype V]

/-- A lower bound for a shifted squared norm. Separate each coefficient
into the part up to the threshold and its excess above the threshold. -/
private lemma shifted_square (v : V → R) (u : R) (w : V → ℝ) {b : ℝ}
    (hw : ∀ j, 0 ≤ w j) (hb : 0 ≤ b)
    (hu : ∀ j, inner ℝ (v j) u = inner ℝ (v j) (v j))
    (hv : ∀ j k, 0 ≤ inner ℝ (v j) (v k)) :
    ∑ j, (max 0 (w j - b))^2 * inner ℝ (v j) (v j) ≤
      ‖(∑ j, w j • v j) - b • u‖^2 := by
  let m := fun j => max 0 (w j - b)
  let S := ∑ j, m j • v j
  let T := (∑ j, w j • v j) - b • u
  have hm (j : V) : 0 ≤ m j := le_max_left _ _
  have hn (j : V) : 0 ≤ w j - m j := sub_nonneg.mpr (max_le (hw j) (sub_le_self _ hb))
  have one (j : V) (a : V → ℝ) (ha : ∀ k, 0 ≤ a k) :
      a j * inner ℝ (v j) (v j) ≤ ∑ k, a k * inner ℝ (v j) (v k) :=
    Finset.single_le_sum (f := fun k => a k * inner ℝ (v j) (v k))
      (fun k _ => mul_nonneg (ha k) (hv j k)) (Finset.mem_univ j)
  have hs : ∑ j, (max 0 (w j - b))^2 * inner ℝ (v j) (v j) ≤ inner ℝ S S := by
    unfold S
    rw [sum_inner]
    refine Finset.sum_le_sum fun j _ => ?_
    rw [real_inner_smul_left, inner_sum, sq, mul_assoc]
    simp only [real_inner_smul_right]
    exact mul_le_mul_of_nonneg_left (one j m hm) (hm j)
  have ht : inner ℝ S S ≤ inner ℝ S T := by
    unfold S T
    rw [sum_inner, sum_inner]
    refine Finset.sum_le_sum fun j _ => ?_
    rw [real_inner_smul_left, real_inner_smul_left, inner_sub_right, real_inner_smul_right,
      hu, inner_sum, inner_sum]
    simp only [real_inner_smul_right]
    rcases le_total (w j) b with h | h
    · simp [m, max_eq_left (sub_nonpos.mpr h)]
    apply mul_le_mul_of_nonneg_left _ (hm j)
    have h' := one j (fun k => w k - m k) hn
    simp only [sub_mul, Finset.sum_sub_distrib] at h'
    rw [show m j = w j - b from max_eq_right (sub_nonneg.mpr h)] at h'
    linarith only [h']
  have hh := sq_nonneg ‖S - T‖
  rw [norm_sub_sq_real] at hh
  rw [real_inner_self_eq_norm_sq] at hs ht
  change _ ≤ ‖T‖^2
  linarith only [hs, ht, hh]

variable (G : Graph V) {u : V → R} {y : V → ℝ} {w : V → R}

private lemma credit_row (hu : ∀ i, ‖u i‖ = 1) (i : V) {a : ℝ} (ha : 0 ≤ a)
    (hh : 0 < h0) (hb : 0 ≤ h0*(1-a)-tau a)
    (ht : ∀ j k, 0 ≤ 1 - corr u i j - corr u i k - corr u j k) :
    (1+a) * mean (G.q i) (fun j => zzCredit a (G.q i j)*(1-corr u i j)/2) ≤
      ‖(h0*a + tau a) • u i + h0 • G.nbr u i‖^2 := by
  let v := fun j => (1/2 : ℝ) • (u i + u j)
  let b := h0*(1-a)-tau a
  have hv (j : V) : inner ℝ (v j) (v j) = (1 - corr u i j)/2 := by
    unfold v corr
    rw [real_inner_smul_left, real_inner_smul_right, inner_add_left, inner_add_right,
      inner_add_right, real_inner_self_eq_norm_sq, real_inner_self_eq_norm_sq, hu, hu,
      real_inner_comm (u j)]
    ring
  have he (j : V) : inner ℝ (v j) (u i) = inner ℝ (v j) (v j) := by
    rw [hv]
    unfold v corr
    rw [real_inner_smul_left, inner_add_left, real_inner_self_eq_norm_sq, hu, real_inner_comm (u j)]
    ring
  have hpos (j k : V) : 0 ≤ inner ℝ (v j) (v k) := by
    unfold v
    rw [real_inner_smul_left, real_inner_smul_right, inner_add_left, inner_add_right,
      inner_add_right, real_inner_self_eq_norm_sq, hu, real_inner_comm (u i) (u j)]
    have h := ht j k
    unfold corr at h
    linarith only [h]
  have hs := shifted_square v (u i) (fun j => 2*h0*G.q i j) (b := b)
    (fun j => mul_nonneg (by positivity) (G.q0 i j)) hb he hpos
  have heq : (∑ j, (2*h0*G.q i j) • v j) - b • u i =
      (h0*a + tau a) • u i + h0 • G.nbr u i := by
    have hterm (j : V) : (2*h0*G.q i j) • v j =
        G.q i j • (h0 • u i) + h0 • (G.q i j • u j) := by
      unfold v
      rw [smul_smul, smul_add, smul_smul, smul_smul,
        show 2*h0*G.q i j*(1/2) = h0*G.q i j by ring, mul_comm (G.q i j)]
    simp only [hterm, Finset.sum_add_distrib, ← Finset.sum_smul, G.row, one_smul,
      ← Finset.smul_sum, Graph.nbr]
    rw [add_sub_right_comm, ← sub_smul, show h0-b = h0*a + tau a by unfold b; ring]
  rw [← heq]
  refine le_trans ?_ hs
  rw [mean, Finset.mul_sum]
  refine Finset.sum_le_sum fun j _ => ?_
  rw [hv]
  unfold zzCredit b
  rw [show 2*h0*G.q i j - (h0*(1-a)-tau a) = 2*h0*G.q i j - h0*(1-a)+tau a by ring]
  rcases (G.q0 i j).eq_or_lt with hq | hq
  · have hz : 2*h0*G.q i j - h0*(1-a)+tau a ≤ 0 := by rw [← hq, mul_zero]; linarith only [hb]
    simp only [max_eq_left hz, ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true,
      zero_pow, zero_div, zero_mul, mul_zero, le_refl]
  · have hp : 0 < 1+a := by linarith
    apply le_of_eq
    field_simp

/-- The extra contribution of individual incident edges in the ZZ Schur bound.
Here the dual certificate and the vectors realizing the ZZ correlations live
in the same auxiliary Hilbert space. -/
theorem zz_credit_of_corr (hψ : ‖ψ‖ = 1) (D : G.Dual y w) (hu : ∀ i, ‖u i‖ = 1)
    (hzu : corr u = P.z ψ) (hh : 0 < h0)
    (hb : ∀ a : ℝ, 0 ≤ a → a ≤ 1 → 0 ≤ h0*(1-a)-tau a) :
    G.arc (fun i j => (zeta (y i) + zeta (y j))*P.z ψ i j +
      zzCredit (y i) (G.q i j)*(1-P.z ψ i j)/2) ≤
      mean G.μ (fun i => zzCost (y i)/(1+y i)) := by
  rw [← hzu]
  let a := fun i => h0 * tau (y i) / (1+y i)
  let r := fun i j => zzCredit (y i) (G.q i j)*(1-corr u i j)/2
  have hpt (i : V) :
      h0^2 * y i + 2 * a i * G.localX u i + mean (G.q i) (r i) ≤
        h0^2 * residual (y i) (G.localX u i) (G.localB u i) + zzCost (y i)/(1+y i) := by
    have hp : 0 < 1+y i := by linarith [D.nonneg i]
    have hs := credit_row G hu i (D.nonneg i) hh (hb (y i) (D.nonneg i) (D.upper i))
      (by rw [hzu]; exact zz_triangle P hψ i)
    rw [norm_add_sq_real, norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs,
      hu, mul_one, sq_abs, mul_pow, sq_abs, real_inner_smul_left, real_inner_smul_right,
      G.inner_nbr] at hs
    unfold a r residual zzCost Graph.localB
    field_simp
    linarith only [hs]
  have hm := mean_mono G.μ0 hpt
  simp only [mean_add, mean_mul] at hm
  have ht := mul_le_mul_of_nonneg_left (G.trace_bound D.nonneg D.psd hu) (sq_nonneg h0)
  have hlin : mean G.μ (fun i => 2 * a i * G.localX u i) =
      2 * G.arc (fun i j => a i * corr u i j) := by
    rw [show (fun i => 2 * a i * G.localX u i) = (fun i => 2 * (a i * G.localX u i)) by
      funext i; ring, mean_mul]
    congr 1
    unfold Graph.arc Graph.localX
    congr 1
    funext i
    rw [← mean_mul]
  let f := fun i j => a i * corr u i j
  have hsym : G.arc (fun i j => (zeta (y i) + zeta (y j)) * corr u i j) =
      h0^2 * G.arc (corr u) + 2 * G.arc f := by
    have hrew : (fun i j => (zeta (y i) + zeta (y j)) * corr u i j) =
        fun i j => h0^2 * corr u i j + (f i j + f j i) := by
      funext i j
      unfold zeta f a
      have hc : corr u j i = corr u i j := by unfold corr; rw [real_inner_comm]
      rw [hc]
      ring
    rw [hrew, Graph.arc_add, Graph.arc_mul, Graph.arc_add, G.swap f, two_mul]
  rw [hlin] at hm
  rw [Graph.arc_add, hsym]
  change _ + G.arc r ≤ _
  unfold Graph.arc at *
  linarith only [hm, ht]

/-- The Pauli model is arbitrary. Compression realizes its ZZ Gram matrix
in the space of the dual vectors. -/
theorem zz_credit (hψ : ‖ψ‖ = 1) {w : V → EuclideanSpace ℝ V} (D : G.Dual y w)
    (_loopless : ∀ i, G.q i i = 0) (hh : 0 < h0)
    (hb : ∀ a : ℝ, 0 ≤ a → a ≤ 1 → 0 ≤ h0*(1-a)-tau a) :
    G.arc (fun i j => (zeta (y i) + zeta (y j))*P.z ψ i j +
      zzCredit (y i) (G.q i j)*(1-P.z ψ i j)/2) ≤
      mean G.μ (fun i => zzCost (y i)/(1+y i)) := by
  obtain ⟨u,hn,hi⟩ := Graph.compress (fun i => P.J i ψ)
  have hu : ∀ i, ‖u i‖ = 1 := fun i => (hn i).trans ((P.normJ i ψ).trans hψ)
  exact zz_credit_of_corr P G hψ D hu (by ext i j; simp only [corr, Pauli.z, hi]) hh hb

end QuantumXY.Refined
