import QuantumXY.Deficit

/-! Averaging the ZZ-Schur inequality, the star covariance inequality and
the per-edge certificates. -/
noncomputable section
namespace QuantumXY.Refined

variable {V H R : Type*} [Fintype V] [NormedAddCommGroup H] [InnerProductSpace ℝ H]
  [NormedAddCommGroup R] [InnerProductSpace ℝ R] (G : Graph V)
  (P : Pauli V H) {ψ : H} {g : V → R} {m : ℝ} {y : V → ℝ} {w : V → R}

def balance (y : V → ℝ) (g : V → R) (z : V → V → ℝ) (i j : V) : ℝ :=
  price (y i) (G.q i j)*z i j-penalty (y i) (G.q i j) (corr g i j) (z i j)

/-- Apply the SDP Schur residual inequality to a unit vector family realizing z = -⟨ZZ⟩. -/
theorem zz_schur {u : V → R} (hu : ∀ i, ‖u i‖ = 1) (D : G.Dual y w) :
    G.arc (fun i j => (zeta (y i) + zeta (y j)) * corr u i j) ≤
      mean G.μ (fun i => zzCost (y i) / (1+y i)) := by
  let a := fun i => h0 * tau (y i) / (1+y i)
  have hpt (i : V) :
      h0^2 * y i + 2 * a i * G.localX u i ≤
        h0^2 * residual (y i) (G.localX u i) (G.localB u i) + zzCost (y i) / (1+y i) := by
    have hp : 0 < 1+y i := by linarith [D.nonneg i]
    have hg := G.local_gram hu i
    have hsq := sq_nonneg (h0*(y i - G.localX u i) + tau (y i))
    unfold a residual zzCost
    field_simp
    linarith only [hsq, mul_nonneg (sq_nonneg h0) (sub_nonneg.mpr hg)]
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
  rw [hsym]
  linarith only [hm, ht]

private lemma one_row (hψ : ‖ψ‖ = 1) (hg : P.Gram ψ g) (loopless : ∀ i, G.q i i = 0)
    (hy : ∀ i, 0 ≤ y i) (i : V) :
    γ*(1+2*G.localX g i) ≤ (1-c)*α*(1+y i) - zzCost (y i)/(1+y i) + 2*c*G.localX g i +
      L*residual (y i) (G.localX g i) (G.localB g i) - L*(y i-G.localX g i) +
      (1/2)*mean (G.q i) (balance G y g (P.z ψ) i) := by
  let rhs := (1-c)*α*(1+y i) - zzCost (y i)/(1+y i) + 2*c*G.localX g i +
    L*residual (y i) (G.localX g i) (G.localB g i) - L*(y i-G.localX g i)
  let d := K (y i)/(1+y i)
  let f := fun j => penalty (y i) (G.q i j) (corr g i j) (P.z ψ i j)
  have he : γ*(1+2*G.localX g i)+(1/2)*mean (G.q i) f ≤ rhs+d*G.localT (P.z ψ) i := by
    rw [← mean_mul]
    conv_lhs => lhs; rw [← mean_const (G.row i) (γ*_)]
    conv_rhs => rw [← mean_const (G.row i) (rhs+_)]
    rw [← mean_add]
    unfold mean
    refine Finset.sum_le_sum fun j _ => ?_
    by_cases hij : i = j
    · subst j
      rw [loopless, zero_mul, zero_mul]
    apply mul_le_mul_of_nonneg_left _ (G.q0 i j)
    have hvar := P.variance G hψ hg loopless i
    have hz : (P.z ψ i j)^2 ≤ 1 := by
      have hh := abs_real_inner_le_norm (P.J i ψ) (P.J j ψ)
      rw [P.normJ, P.normJ, hψ, one_mul, abs_le] at hh
      unfold Pauli.z
      nlinarith
    have h := vertex (hy i) (G.local_gram (P.gram_unit hψ hg) i)
      (by linarith only [hvar]) hz (P.covariance G hψ hg loopless hij)
    unfold f d rhs
    linarith only [h]
  have hb : mean (G.q i) (balance G y g (P.z ψ) i) =
      (2*d)*G.localT (P.z ψ) i-mean (G.q i) f := by
    unfold Graph.localT
    rw [← mean_mul, ← mean_sub]
    congr 1
    funext j
    unfold balance price d f
    ring
  rw [hb]
  unfold rhs at he
  linarith only [he]

theorem vertices (hψ : ‖ψ‖ = 1) (hg : P.Gram ψ g) (loopless : ∀ i, G.q i i = 0)
    (D : G.Dual y w) :
    γ*(1+2*G.arc (corr g)) ≤ (1-c)*α*(1+mean G.μ y) -
      mean G.μ (fun i => zzCost (y i)/(1+y i)) + 2*c*G.arc (corr g) +
      (1/2)*G.arc (balance G y g (P.z ψ)) := by
  have h := mean_mono G.μ0 (one_row G P hψ hg loopless D.nonneg)
  simp only [mean_add, mean_sub, mean_mul, mean_const G.total] at h
  have ht := G.trace_bound D.nonneg D.psd (P.gram_unit hψ hg)
  have hx : mean G.μ (G.localX g) = G.arc (corr g) := rfl
  rw [hx] at h
  change _ ≤ _ + (1/2)*mean G.μ (fun i => mean (G.q i) (balance G y g (P.z ψ) i))
  linarith only [h, mul_le_mul_of_nonneg_left ht (by norm_num [L] : 0 ≤ L)]

variable {G}

theorem edges {z : V → V → ℝ} (S : G.Spin g z m) (hy : ∀ i, 0 ≤ y i ∧ y i ≤ 1)
    (W T f : V → V → ℝ) (hW : ∀ i j, 0 ≤ W i j)
    (hf : ∀ i j, 0 ≤ f i j * G.q i j + f j i * G.q j i) :
    2*G.arc (balance G y g z) ≤
      4*c*G.arc (fun i j => |z i j|) +
      4*G.arc (fun i j => (zeta (y i) + zeta (y j))*z i j) + G.arc W +
      G.arc (fun i j => T i j*singlet (corr g i j) (z i j)) +
      G.arc (fun i j => deficit (y i) (y j) (G.q i j) (G.q j i) (W i j) (T i j) (f i j) (f j i)) := by
  have h := G.arc_mono (f := fun i j => balance G y g z i j + balance G y g z j i)
    (g := fun i j => 4*c*|z i j| + 4*((zeta (y i) + zeta (y j))*z i j) + W i j +
      T i j*singlet (corr g i j) (z i j) +
      deficit (y i) (y j) (G.q i j) (G.q j i) (W i j) (T i j) (f i j) (f j i)) (by
        intro i j
        have h := edge (S := T i j) (hy i).1 (hy i).2 (hy j).1 (hy j).2
          (G.q0 i j) (G.q0 j i) (hf i j) (hW i j) (S.bell i j) (S.upper i j)
        unfold balance
        rw [S.symm j i, show corr g j i = corr g i j by unfold corr; rw [real_inner_comm]]
        linarith only [h])
  rw [Graph.arc_add, G.swap (balance G y g z), Graph.arc_add, Graph.arc_add, Graph.arc_add,
    Graph.arc_add, Graph.arc_mul, Graph.arc_mul] at h
  rwa [two_mul]

/-- The state-dependent singlet term is available via the spectral
inequality with reweighted edges. Both the |z| singlet credit and the
ZZ-Schur dual term cancel, leaving an explicit state-free deficit. -/
theorem comparison (hψ : ‖ψ‖ = 1) (hg : P.Gram ψ g) (loopless : ∀ i, G.q i i = 0)
    (spin : G.Spin g (P.z ψ) m) (D : G.Dual y w)
    {u : V → R} (hu : ∀ i, ‖u i‖ = 1) (hzu : corr u = P.z ψ)
    (W T f : V → V → ℝ) (hW : ∀ i j, 0 ≤ W i j)
    (hf : ∀ i j, 0 ≤ f i j * G.q i j + f j i * G.q j i) :
    γ*G.energy g ≤ (1-c)*α*(1+mean G.μ y)+c*(1+2*m)+
      (G.arc W + G.arc (fun i j => T i j*singlet (corr g i j) (P.z ψ i j)) +
      G.arc (fun i j => deficit (y i) (y j) (G.q i j) (G.q j i) (W i j) (T i j)
        (f i j) (f j i)))/4 := by
  have hv := vertices G P hψ hg loopless D
  have he := edges spin (fun i => ⟨D.nonneg i, D.upper i⟩) W T f hW hf
  have hm := spin.matching_abs
  have hzz := zz_schur G hu D
  rw [hzu] at hzz
  unfold Graph.energy
  unfold c at hv he ⊢
  linarith only [hv, he, hm, hzz]

end QuantumXY.Refined
