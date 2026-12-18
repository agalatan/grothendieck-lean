import QuantumXY.Projected

/-! Test a recentered star along the triplet with XX = YY = +1.
On another edge incident to the center, the XX and YY images of this
triplet are orthogonal. Both lie in the opposite ZZ sector. -/
noncomputable section
namespace QuantumXY.Pauli
variable {V H R : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]
  [NormedAddCommGroup R] [InnerProductSpace ℝ R] (P : Pauli V H)
  {i j k : V} {ψ : H} {g : V → R}

private def exx (i j : V) (x : H) := P.X i (P.X j x)
private def eyy (i j : V) (x : H) := P.Y i (P.Y j x)

private lemma exx_adj (hij : i ≠ j) (x y : H) :
    inner ℝ x (P.exx i j y) = inner ℝ (P.exx i j x) y := by
  unfold exx
  rw [← P.adjX, ← P.adjX, P.xx hij.symm]

private lemma eyy_adj (hij : i ≠ j) (x y : H) :
    inner ℝ x (P.eyy i j y) = inner ℝ (P.eyy i j x) y := by
  unfold eyy
  rw [← P.adjY, ← P.adjY, P.yy hij.symm]

private lemma exx_eyy (hij : i ≠ j) (x : H) :
    P.exx i j (P.eyy i j x) = P.J i (P.J j x) := by
  unfold exx eyy J
  rw [P.xy hij.symm]

private lemma eyy_exx (hij : i ≠ j) (x : H) :
    P.eyy i j (P.exx i j x) = P.J i (P.J j x) := by
  unfold exx eyy J
  rw [← P.xy hij, P.anti, P.anti, map_neg, map_neg, neg_neg]

private lemma exx_comm (hij : i ≠ j) (hik : i ≠ k) (hjk : j ≠ k) (x : H) :
    P.exx i j (P.exx i k x) = P.exx i k (P.exx i j x) := by
  unfold exx
  rw [P.xx hij.symm, P.sqX, P.xx hik.symm, P.sqX, P.xx hjk]

private lemma eyy_comm (hij : i ≠ j) (hik : i ≠ k) (hjk : j ≠ k) (x : H) :
    P.eyy i j (P.eyy i k x) = P.eyy i k (P.eyy i j x) := by
  unfold eyy
  rw [P.yy hij.symm, P.sqY, P.yy hik.symm, P.sqY, P.yy hjk]

private lemma exx_anti (hij : i ≠ j) (hik : i ≠ k) (hjk : j ≠ k) (x : H) :
    P.exx i j (P.eyy i k x) = -P.eyy i k (P.exx i j x) := by
  unfold exx eyy
  rw [P.xy hij.symm, P.xy hjk, ← P.xy hik, P.anti, neg_neg]

/-- Four times the projection onto the common +1 eigenspace. -/
private def tri (i j : V) (x : H) := x + P.J i (P.J j x) + P.pair x i j

private lemma tri_exx (hij : i ≠ j) (x : H) :
    P.exx i j (P.tri i j x) = P.tri i j x := by
  have he : P.tri i j x = (x + P.eyy i j x) + P.exx i j (x + P.eyy i j x) := by
    unfold tri
    rw [← P.exx_eyy hij]
    simp only [exx, eyy, pair, map_add]
    abel
  rw [he]
  generalize x + P.eyy i j x = b
  unfold exx
  rw [map_add, map_add, P.xx hij.symm, P.sqX, P.sqX, add_comm]

private lemma tri_eyy (hij : i ≠ j) (x : H) :
    P.eyy i j (P.tri i j x) = P.tri i j x := by
  have he : P.tri i j x = (x + P.exx i j x) + P.eyy i j (x + P.exx i j x) := by
    unfold tri
    rw [← P.eyy_exx hij]
    simp only [exx, eyy, pair, map_add]
    abel
  rw [he]
  generalize x + P.exx i j x = b
  unfold eyy
  rw [map_add, map_add, P.yy hij.symm, P.sqY, P.sqY, add_comm]

private lemma tri_inner (hij : i ≠ j) (x : H) :
    inner ℝ (P.tri i j ψ) (P.J i (P.J j x)) = inner ℝ (P.tri i j ψ) x := by
  rw [← P.exx_eyy hij, P.exx_adj hij, P.tri_exx hij, P.eyy_adj hij, P.tri_eyy hij]

private lemma tri_pair (hij : i ≠ j) (x : H) :
    inner ℝ (P.tri i j ψ) (P.pair x i j) = 2*inner ℝ (P.tri i j ψ) x := by
  change inner ℝ _ (P.exx i j x + P.eyy i j x) = _
  rw [inner_add_right, P.exx_adj hij, P.eyy_adj hij, P.tri_exx hij, P.tri_eyy hij, two_mul]

private lemma tri_sq (hij : i ≠ j) (x : H) :
    ‖P.tri i j x‖^2 = 4*inner ℝ (P.tri i j x) x := by
  rw [← real_inner_self_eq_norm_sq]
  conv => lhs; rhs; unfold tri
  rw [inner_add_right, inner_add_right, P.tri_inner hij, P.tri_pair hij]
  ring

private lemma tri_overlap (hψ : ‖ψ‖ = 1) (hg : P.Gram ψ g) :
    inner ℝ (P.tri i j ψ) ψ = 1 + P.z ψ i j - 2*corr g i j := by
  rw [real_inner_comm, tri, inner_add_right, inner_add_right,
    real_inner_self_eq_norm_sq, hψ, P.skew, P.expectation hg]
  unfold z
  ring

private lemma tri_mixed (hij : i ≠ j) (hik : i ≠ k) (hjk : j ≠ k) (hψ : ‖ψ‖ = 1) :
    |inner ℝ (P.tri i j ψ) (P.pair ψ i k)| ≤ ‖P.tri i j ψ‖ * Real.sqrt (1-P.z ψ i j) := by
  let b := P.tri i j ψ
  let a := P.exx i k b
  let d := P.eyy i k b
  have ha : P.exx i j a = a := by
    unfold a b
    rw [P.exx_comm hij hik hjk, P.tri_exx hij]
  have ha' : P.eyy i j a = -a := by
    unfold a b
    rw [← neg_eq_iff_eq_neg, ← P.exx_anti hik hij hjk.symm, P.tri_eyy hij]
  have hd : P.exx i j d = -d := by
    unfold d b
    rw [P.exx_anti hij hik hjk, P.tri_exx hij]
  have hd' : P.eyy i j d = d := by
    unfold d b
    rw [P.eyy_comm hij hik hjk, P.tri_eyy hij]
  have hzero : inner ℝ a d = 0 := by
    have hh := P.exx_adj hij a d
    rw [ha, hd, inner_neg_right] at hh
    linarith only [hh]
  have hn : ‖a+d‖^2 = 2*‖b‖^2 := by
    rw [norm_add_sq_real, hzero, ← real_inner_self_eq_norm_sq, ← real_inner_self_eq_norm_sq]
    unfold a d exx eyy
    rw [P.isoX, P.isoX, P.isoY, P.isoY, real_inner_self_eq_norm_sq]
    ring
  have hsum : inner ℝ (a+d) (ψ-P.J i (P.J j ψ)) = 2*inner ℝ b (P.pair ψ i k) := by
    rw [inner_sub_right, inner_add_left, inner_add_left, ← P.exx_eyy hij, P.exx_adj hij,
      P.exx_adj hij d, ha, hd, inner_neg_left, P.eyy_adj hij, P.eyy_adj hij d, ha', hd',
      inner_neg_left]
    change _ = 2*inner ℝ b (P.exx i k ψ + P.eyy i k ψ)
    rw [inner_add_right, P.exx_adj hik, P.eyy_adj hik]
    change _ = 2*(inner ℝ a ψ + inner ℝ d ψ)
    ring
  have hm : ‖ψ-P.J i (P.J j ψ)‖^2 = 2*(1-P.z ψ i j) := by
    rw [norm_sub_sq_real, P.normJ, P.normJ, hψ, P.skew]
    unfold z
    ring
  have hz : 0 ≤ 1-P.z ψ i j := by linarith only [hm, sq_nonneg ‖ψ-P.J i (P.J j ψ)‖]
  have hh := pow_le_pow_left₀ (abs_nonneg _)
    (abs_real_inner_le_norm (a+d) (ψ-P.J i (P.J j ψ))) 2
  rw [sq_abs, hsum, mul_pow ‖a+d‖, hn, hm] at hh
  apply le_of_sq_le_sq _ (by positivity)
  rw [sq_abs, mul_pow, Real.sq_sqrt hz]
  unfold b at hh
  linarith only [hh]

variable [Fintype V] (G : Graph V)

private lemma tri_star (hψ : ‖ψ‖ = 1) (loopless : ∀ i, G.q i i = 0) (hij : i ≠ j) :
    |inner ℝ (P.tri i j ψ) (P.star G ψ i) - 2*G.q i j*inner ℝ (P.tri i j ψ) ψ| ≤
      (1-G.q i j)*(‖P.tri i j ψ‖ * Real.sqrt (1-P.z ψ i j)) := by
  classical
  let f := fun k => G.q i k * inner ℝ (P.tri i j ψ) (P.pair ψ i k)
  have he : inner ℝ (P.tri i j ψ) (P.star G ψ i) - 2*G.q i j*inner ℝ (P.tri i j ψ) ψ =
      ∑ k ∈ Finset.univ.erase j, f k := by
    have hu : inner ℝ (P.tri i j ψ) (P.star G ψ i) = ∑ k, f k := by
      simp only [star, inner_sum, real_inner_smul_right, f]
    rw [hu, ← Finset.sum_erase_add _ f (Finset.mem_univ j)]
    have hf : f j = 2*G.q i j*inner ℝ (P.tri i j ψ) ψ := by
      unfold f
      rw [P.tri_pair hij]
      ring
    rw [hf, add_sub_cancel_right]
  have hw : 1-G.q i j = ∑ k ∈ Finset.univ.erase j, G.q i k := by
    have hh := Finset.sum_erase_add _ (G.q i) (Finset.mem_univ j)
    rw [G.row] at hh
    exact (eq_sub_of_add_eq hh).symm
  rw [he, hw, Finset.sum_mul]
  refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum ?_)
  intro k hk
  by_cases hik : i = k
  · subst k
    simp [f, loopless]
  unfold f
  rw [abs_mul, abs_of_nonneg (G.q0 i k)]
  exact mul_le_mul_of_nonneg_left (P.tri_mixed hij hik (Finset.mem_erase.mp hk).1.symm hψ)
    (G.q0 i k)

private lemma triplet_scalar {B X r t v u l : ℝ} (hl : 0 ≤ l) (hl' : l < 1)
    (hu : 0 ≤ u) (hv : 0 ≤ v) (hb : 0 ≤ B)
    (hx : X^2 ≤ B*u) (hr : r^2 ≤ B*v) (he : X = t*B/2 + r) :
    l*t^2*B/4 - l/(1-l)*v ≤ u := by
  have hd : 0 ≤ l/(1-l) := div_nonneg hl (sub_pos.mpr hl').le
  rcases hb.eq_or_lt with h | h
  · rw [← h]
    linarith only [hu, mul_nonneg hd hv]
  have hw := projected_reverse (A := t*B/2) (B := r) hl hl'
  rw [Real.norm_eq_abs, Real.norm_eq_abs, Real.norm_eq_abs, sq_abs, sq_abs, sq_abs, ← he] at hw
  apply le_of_mul_le_mul_left _ h
  linarith only [hw, hx, mul_le_mul_of_nonneg_left hr hd]

/-- Covariance and triplet estimates can be used simultaneously. The
resulting charge is affine in the two edge correlations. -/
theorem triplet (hψ : ‖ψ‖ = 1) (hg : P.Gram ψ g) (loopless : ∀ i, G.q i i = 0)
    (hij : i ≠ j) (m κ l : ℝ) (hl : 0 ≤ l) (hl' : l < 1) :
    2*κ*(m*P.z ψ i j - G.q i j*corr g i j) - κ^2 +
      l*(G.q i j+m-κ)^2*((1+P.z ψ i j-2*corr g i j)/4) -
      l/(1-l)*((1-G.q i j)^2/2)*((1-P.z ψ i j)/2) ≤
    (2*G.localB g i + 2*G.localT (P.z ψ) i - 4*(G.localX g i)^2)/4 + (G.localX g i-m)^2 := by
  let U := P.star G ψ i + (2*m) • ψ - (2*κ) • P.J i (P.J j ψ)
  let b := P.tri i j ψ
  let r := inner ℝ b (P.star G ψ i) - 2*G.q i j*inner ℝ b ψ
  have hb : ‖b‖^2 = 4*inner ℝ b ψ := P.tri_sq hij ψ
  have he : inner ℝ b U = (G.q i j+m-κ)*‖b‖^2/2 + r := by
    unfold r U
    rw [hb, inner_sub_right, inner_add_right, real_inner_smul_right,
      real_inner_smul_right, P.tri_inner hij]
    ring
  have hx := pow_le_pow_left₀ (abs_nonneg _) (abs_real_inner_le_norm b U) 2
  rw [sq_abs, mul_pow] at hx
  have hz : 0 ≤ 1 - P.z ψ i j := by
    have hh := abs_real_inner_le_norm (P.J i ψ) (P.J j ψ)
    rw [P.normJ, P.normJ, hψ, abs_le] at hh
    unfold z
    linarith only [hh.1]
  have hr : r^2 ≤ ‖b‖^2*((1-G.q i j)^2*(1-P.z ψ i j)) := by
    have hh := pow_le_pow_left₀ (abs_nonneg _) (P.tri_star G hψ loopless hij) 2
    rw [sq_abs, mul_pow, mul_pow ‖P.tri i j ψ‖, Real.sq_sqrt hz] at hh
    unfold r b
    linarith only [hh]
  have ht := triplet_scalar hl hl' (sq_nonneg ‖U‖) (by positivity) (sq_nonneg ‖b‖) hx hr he
  have hu : ‖U‖^2 = _ := P.recentered_sq G hψ hg loopless hij m κ
  have ho : inner ℝ b ψ = _ := P.tri_overlap (i := i) (j := j) hψ hg
  rw [hb, ho, hu] at ht
  linarith only [ht]

end QuantumXY.Pauli
