import QuantumXY.Guarantee

/-! The angular moments and the edgewise energy model for the partially
entangled candidate. The law of the clocks enters only through marginals. -/
noncomputable section
namespace QuantumXY

/-- Mean absolute cosine under the density proportional to cos^(2k). -/
def absCoeff : ℕ → ℝ
  | 0 => 2/Real.pi
  | k+1 => absCoeff k * (1 + 1/((2*(k : ℝ)+1)*(2*(k : ℝ)+3)))

private lemma coeff_step (k : ℕ) : 0 < absCoeff k ∧ absCoeff k ≤ absCoeff (k+1) := by
  have hp : 0 < absCoeff k := by
    induction k with
    | zero => rw [absCoeff]; positivity
    | succ k ih => rw [absCoeff]; positivity
  refine ⟨hp, ?_⟩
  rw [absCoeff, mul_add, mul_one]
  exact le_add_of_nonneg_right (by positivity)

/-- Absolute phase identity from the polar integral in the paper. -/
def AbsPhase (H : ℝ → ℝ) : Prop :=
  ∀ t : ℝ, -1 ≤ t → t ≤ 1 →
    HasSum (fun k : ℕ => (absCoeff (k+1)-absCoeff k) * t^(2*(k+1))) (H t - 2/Real.pi)

theorem AbsPhase.lower {H : ℝ → ℝ} (h : AbsPhase H) {t : ℝ} (ht : -1 ≤ t) (ht' : t ≤ 1) :
    phaseFloor t ≤ H t := by
  have hs := sum_le_hasSum ({0} : Finset ℕ) (fun k _ =>
    mul_nonneg (sub_nonneg.mpr (coeff_step k).2)
      (by rw [pow_mul]; positivity : 0 ≤ t^(2*(k+1)))) (h t ht ht')
  simp only [Finset.sum_singleton] at hs
  norm_num [absCoeff] at hs
  refine (phase_floor t).trans ?_
  linarith only [hs]

theorem Phase.upper {F : ℝ → ℝ} (h : Phase F) {t : ℝ} (ht : -1 ≤ t) (ht' : t ≤ 1) :
    F t ≤ beta t := by
  rcases le_total t 0 with ht0 | ht0
  · have hn : F t ≤ 0 := by
      refine hasSum_le (fun k => ?_) (h.series t ht ht') (hasSum_zero (α := ℝ))
      have hc := coeff_pos k
      rw [pow_succ, pow_mul]
      exact mul_nonpos_of_nonneg_of_nonpos (by positivity)
        (mul_nonpos_of_nonneg_of_nonpos (by positivity) ht0)
    unfold beta
    linarith
  have hs := h.series 1 (by norm_num) le_rfl
  simp only [one_pow, mul_one, h.one] at hs
  have hs' := hs.mul_right t
  rw [one_mul] at hs'
  refine le_trans (hasSum_le (fun k => ?_) (h.series t ht ht') hs') (by unfold beta; linarith)
  have hc := coeff_pos k
  apply mul_le_mul_of_nonneg_left _ (by positivity)
  rw [pow_succ]
  exact mul_le_of_le_one_left ht0 (pow_le_one₀ ht0 ht')

/-- Selection probability divided by the directed transition probability.
Writing it this way also handles zero-weight edges. -/
def rate (t q q' r r' : ℝ) : ℝ :=
  if 0 < bonus t q q' r r' then q'/(q+q'-q*q') else 0

lemma bonus_swap (t q q' r r' : ℝ) : bonus t q q' r r' = bonus t q' q r' r := by
  unfold bonus
  rw [mul_comm q q', add_comm q q', add_comm (charge r*q')]

private lemma payment (t q q' r r' : ℝ) :
    bonus t q q' r r' = (q * rate t q q' r r') * reward t -
      loss*(rate t q q' r r'*charge r+rate t q' q r' r*charge r') := by
  unfold rate
  rw [← bonus_swap t q q' r r']
  by_cases h : 0 < bonus t q q' r r'
  · simp only [h, ↓reduceIte]
    unfold bonus at h ⊢
    rw [max_eq_left (le_of_lt (by simpa using h :
      0 < (q*q'*reward t - loss*(charge r*q'+charge r'*q)) / (q+q'-q*q')))]
    ring
  · simp only [h, ↓reduceIte, mul_zero, zero_mul, add_zero, sub_zero]
    exact le_antisymm (le_of_not_gt h) (le_max_right _ _)

namespace Graph
variable {V R : Type*} [Fintype V] [NormedAddCommGroup R] [InnerProductSpace ℝ R]
  (G : Graph V) (v : V → R)

def density (i j : V) : ℝ :=
  rate (corr v i j) (G.q i j) (G.q j i) (G.localX v i) (G.localX v j)
def win (i j : V) : ℝ := G.q i j * G.density v i j
def cover (i : V) : ℝ := mean (G.q i) (G.density v i)

lemma win_nonneg (i j : V) : 0 ≤ G.win v i j := by
  have h := G.q0 i j
  have h' := G.q0 j i
  have hq : G.q i j ≤ 1 := by
    rw [← G.row i]
    exact Finset.single_le_sum (fun k _ => G.q0 i k) (Finset.mem_univ j)
  have hd : 0 ≤ G.q i j + G.q j i - G.q i j * G.q j i := by nlinarith
  unfold win density rate
  split <;> positivity

lemma cover_le (i : V) : G.cover v i ≤ 1 := by
  have hh : ∀ j, G.density v i j ≤ 1 := by
    intro j
    have h := G.q0 i j
    have h' := G.q0 j i
    have hq : G.q j i ≤ 1 := by
      rw [← G.row j]
      exact Finset.single_le_sum (fun k _ => G.q0 j k) (Finset.mem_univ i)
    have hd : G.q j i ≤ G.q i j + G.q j i - G.q i j * G.q j i := by nlinarith
    unfold density rate
    split
    · rcases (h'.trans hd).eq_or_lt with he | he
      · rw [← he, div_zero]
        norm_num
      · exact (div_le_iff₀ he).mpr (by simpa using hd)
    · norm_num
  exact (mean_mono (G.q0 i) (g := fun _ => 1) hh).trans (mean_const (G.row i) 1).le

/-- Joint probability that both endpoints are paired, but with other vertices.
No independence between decisions on adjacent edges is assumed. -/
structure Joint (both : V → V → ℝ) : Prop where
  nonneg : ∀ i j, 0 ≤ both i j
  bound : ∀ i j, 2 * both i j ≤ G.cover v i + G.cover v j - 2 * G.win v i j

/-- Expected energy including attenuation from the two reduced qubits. -/
def paired (F H : ℝ → ℝ) (both : V → V → ℝ) : ℝ :=
  G.arc fun i j => 1 + F (corr v i j) + G.win v i j * boost * H (corr v i j) -
    (loss*(G.cover v i + G.cover v j - 2*G.win v i j) - loss^2*both i j) * F (corr v i j)

private def transfer (i j : V) : ℝ :=
  G.density v i j * charge (G.localX v i) - G.cover v i * charge (corr v i j)

private lemma transfer_zero : G.arc (G.transfer v) = 0 := by
  have hh : ∀ i, mean (G.q i) (G.transfer v i) = 0 := by
    intro i
    unfold transfer
    have hq : mean (G.q i) (fun j => charge (corr v i j)) = charge (G.localX v i) := by
      unfold charge localX
      simp only [mean_add, mean_sub, mean_mul, mean_const (G.row i),
        show ∀ x : ℝ, loss*(1-x)/4 = (loss/4)*(1-x) from fun x => by ring]
    rw [mean_sub, mean_mul _ _ (G.cover v i), hq]
    have hh : mean (G.q i) (fun j => G.density v i j * charge (G.localX v i)) =
        G.cover v i * charge (G.localX v i) := by
      simp only [cover, mean, ← mul_assoc, Finset.sum_mul]
    rw [hh]
    exact sub_self _
  unfold arc
  simp only [hh, mean_const G.total]

/-- Charge the affine part of the signed phase. At least 1−2ℓ of
the nonnegative remainder survives even with only marginal information. -/
theorem signed_loss {F : ℝ → ℝ} (hf : Phase F) {t z b : ℝ}
    (ht : -1 ≤ t) (ht' : t ≤ 1) (hz : z ≤ 2) (hb : 0 ≤ b) (hb' : 2*b ≤ z) :
    (loss*z-loss^2*b)*F t ≤ loss*z*charge t+(1-keep)*excess F t := by
  have he := excess_nonneg hf ht ht'
  have h₁ := mul_nonneg (sub_nonneg.mpr hz) he
  have h₂ := mul_nonneg hb he
  have h₃ := mul_nonneg (sub_nonneg.mpr hb') (sub_nonneg.mpr ht')
  have h₄ := mul_nonneg hb (sub_nonneg.mpr ht)
  unfold excess α at h₁ h₂
  unfold keep charge excess α loss
  linarith only [h₁, h₂, h₃, h₄]

private lemma pairwise {F H : ℝ → ℝ} (hf : Phase F) (ha : AbsPhase H)
    (hv : ∀ i, ‖v i‖ = 1) {both : V → V → ℝ} (hj : G.Joint v both) (i j : V) :
    1 + F (corr v i j) - (1-keep)*excess F (corr v i j) + G.improvement v i j +
      loss*(G.transfer v i j + G.transfer v j i) ≤
    1 + F (corr v i j) + G.win v i j * boost * H (corr v i j) -
      (loss*(G.cover v i + G.cover v j - 2*G.win v i j) - loss^2*both i j) * F (corr v i j) := by
  have hc : corr v j i = corr v i j := by unfold corr; rw [real_inner_comm]
  have hp : G.improvement v i j = G.win v i j * reward (corr v i j) -
      loss*(G.density v i j*charge (G.localX v i)+G.density v j i*charge (G.localX v j)) := by
    unfold improvement win density
    rw [hc, payment]
  obtain ⟨hl, hu⟩ := corr_bounds hv i j
  have hgain := mul_le_mul_of_nonneg_left (ha.lower hl hu) (G.win_nonneg v i j)
  have hloss := signed_loss hf hl hu
    (by linarith only [G.cover_le v i, G.cover_le v j, G.win_nonneg v i j] :
      G.cover v i + G.cover v j - 2*G.win v i j ≤ 2)
    (hj.nonneg i j) (hj.bound i j)
  rw [hp]
  unfold transfer
  rw [hc]
  unfold reward boost loss
  unfold loss at hloss
  linarith only [hgain, hloss]

/-- Marginal probabilities suffice to charge all attenuated edges. -/
theorem enhanced_le_paired {F H : ℝ → ℝ} (hf : Phase F) (ha : AbsPhase H)
    (hv : ∀ i, ‖v i‖ = 1) {both : V → V → ℝ} (hj : G.Joint v both) :
    G.enhanced F v ≤ G.paired v F H both := by
  have h := G.arc_mono (G.pairwise v hf ha hv hj)
  rw [arc_add, arc_add _ _ (G.improvement v), arc_sub,
    arc_mul _ _ (1-keep), arc_mul _ _ loss, arc_add _ (G.transfer v),
    G.swap (G.transfer v), G.transfer_zero v] at h
  simpa only [enhanced, planar, paired, add_zero, mul_zero] using h

end Graph
end QuantumXY
