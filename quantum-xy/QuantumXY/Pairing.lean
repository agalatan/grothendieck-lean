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
  rw [mul_comm q q', add_comm q q', add_comm ((1+r)*q')]

private lemma payment (t q q' r r' : ℝ) :
    bonus t q q' r r' = (q * rate t q q' r r') * reward t -
      loss/2*(rate t q q' r r'*(1+r)+rate t q' q r' r*(1+r')) := by
  unfold rate
  rw [← bonus_swap t q q' r r']
  by_cases h : 0 < bonus t q q' r r'
  · simp only [h, ↓reduceIte]
    unfold bonus at h ⊢
    rw [max_eq_left (le_of_lt (by simpa using h :
      0 < (q*q'*reward t - loss/2*((1+r)*q'+(1+r')*q)) / (q+q'-q*q')))]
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
  G.density v i j * (1 + G.localX v i) - G.cover v i * (1 + corr v i j)

private lemma transfer_zero : G.arc (G.transfer v) = 0 := by
  have hh : ∀ i, mean (G.q i) (G.transfer v i) = 0 := by
    intro i
    unfold transfer
    rw [mean_sub, mean_mul _ _ (G.cover v i), mean_add, mean_const (G.row i)]
    have hh : mean (G.q i) (fun j => G.density v i j * (1 + G.localX v i)) =
        G.cover v i * (1 + G.localX v i) := by
      simp only [cover, mean, ← mul_assoc, Finset.sum_mul]
    rw [hh]
    exact sub_self _
  unfold arc
  simp only [hh, mean_const G.total]


private lemma pairwise {F H : ℝ → ℝ} (hf : Phase F) (ha : AbsPhase H)
    (hv : ∀ i, ‖v i‖ = 1) {both : V → V → ℝ} (hj : G.Joint v both) (i j : V) :
    1 + F (corr v i j) + G.improvement v i j +
      loss/2*(G.transfer v i j + G.transfer v j i) ≤
    1 + F (corr v i j) + G.win v i j * boost * H (corr v i j) -
      (loss*(G.cover v i + G.cover v j - 2*G.win v i j) - loss^2*both i j) * F (corr v i j) := by
  have hc : corr v j i = corr v i j := by unfold corr; rw [real_inner_comm]
  have hp : G.improvement v i j = G.win v i j * reward (corr v i j) -
      loss/2*(G.density v i j*(1+G.localX v i)+G.density v j i*(1+G.localX v j)) := by
    unfold improvement win density
    rw [hc, payment]
  obtain ⟨hl, hu⟩ := corr_bounds hv i j
  have hgain := mul_le_mul_of_nonneg_left (ha.lower hl hu) (G.win_nonneg v i j)
  have hβ : 0 ≤ beta (corr v i j) := by unfold beta; linarith
  have hat : 0 ≤ loss*(G.cover v i + G.cover v j - 2*G.win v i j) - loss^2*both i j := by
    unfold loss
    linarith only [hj.bound i j, hj.nonneg i j]
  have h₁ := mul_le_mul_of_nonneg_left (hf.upper hl hu) hat
  have h₂ := mul_nonneg (hj.nonneg i j) hβ
  rw [hp]
  unfold transfer
  rw [hc]
  unfold reward boost loss
  unfold loss beta at h₁
  unfold beta at h₂
  linarith only [hgain, h₁, h₂]

/-- Marginal probabilities suffice to charge all attenuated edges. -/
theorem enhanced_le_paired {F H : ℝ → ℝ} (hf : Phase F) (ha : AbsPhase H)
    (hv : ∀ i, ‖v i‖ = 1) {both : V → V → ℝ} (hj : G.Joint v both) :
    G.enhanced F v ≤ G.paired v F H both := by
  have h := G.arc_mono (G.pairwise v hf ha hv hj)
  rw [arc_add, arc_add _ (fun i j => 1 + F (corr v i j)) (G.improvement v), arc_mul,
    arc_add _ (G.transfer v), G.swap (G.transfer v), G.transfer_zero v] at h
  simpa only [enhanced, planar, paired, add_zero, mul_zero] using h

end Graph
end QuantumXY
