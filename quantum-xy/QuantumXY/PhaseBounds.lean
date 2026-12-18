import QuantumXY.MatchingGain
import QuantumXY.CertBase

/-! Integer lower bounds for the two phase functions on a cell. Endpoints
encode 1+t in units of 1/U. The absolute bound is even and increasing in
|t|. For the signed bound the same supporting line is used at both endpoints
of the positive part of the interval. -/

namespace QuantumXY.Refined.Cert

/-- The even degree-10 polynomial at the point nearest zero, rounded down. -/
def ph (l h : ℕ) : ℕ :=
  let x := max (l-U) (U-h)
  6366197 * (1091475*U^10 + 363825*x^2*U^8 + 97020*x^4*U^6 +
    44352*x^6*U^4 + 25344*x^8*U^2 + 16384*x^10) / (10914750000000*U^9)

/- For k = 0,...,7 multiply (31415926/40000000)*coeff k by the
common denominator 671088640000000. The (2k+1) and 2k factors give
the slope and minus the intercept of the tangent to t^(2k+1). -/
private def slopeNum (r : ℕ) : ℕ :=
  527071776342016*U^14 + 197651916128256*r^2*U^12 +
  123532447580160*r^4*U^10 + 90075743027200*r^6*U^8 +
  70934647633920*r^8*U^6 + 58521084297984*r^10*U^4 +
  49812589610784*r^12*U^2 + 43363638277245*r^14

private def dropNum (r : ℕ) : ℕ :=
  131767944085504*r^3*U^12 + 98825958064128*r^5*U^10 +
  77207779737600*r^7*U^8 + 63053020119040*r^9*U^6 +
  53200985725440*r^11*U^4 + 45980851948416*r^13*U^2 +
  40472729058762*r^15

private def endpoint (r x : ℕ) : ℕ :=
  321953 * ((43687870464000*U^15 + slopeNum r*x) -
    (dropNum r + 627400769536000*U^14*x)) / (100000*671088640000000*U^14)

private def positive (a b : ℕ) : ℕ :=
  let r := max a (min 616400 b)
  min (endpoint r a) (endpoint r b)

private def negative (l : ℕ) : ℕ := 209591403*l / 1000000000

/-- Lower bound for J θ times the phase excess. -/
def ex (l h : ℕ) : ℕ :=
  if h ≤ U then negative l else if U ≤ l then positive (l-U) (h-U)
  else min (negative l) (positive (l-U) (h-U))

noncomputable section

private lemma floor_val (n d : ℕ) (hd : 0 < d) :
    val (n / d) ≤ (n : ℝ) / d / U := by
  apply div_le_div_of_nonneg_right _ (by positivity)
  apply (le_div_iff₀ (by positivity : 0 < (d : ℝ))).mpr
  exact_mod_cast Nat.div_mul_le_self n d

private lemma val_sub {n m : ℕ} (h : m ≤ n) : val (n-m) = val n - val m := by
  rw [val, val, val, Nat.cast_sub h, sub_div]

private lemma ph_le {l h : ℕ} {t : ℝ} (hl : val l ≤ 1+t) (hh : 1+t ≤ val h) :
    val (ph l h) ≤ curve t := by
  have ha : val (l-U) ≤ |t| := by
    rcases le_total U l with hp | hp
    · rw [val_sub hp, val_one]
      exact (by linarith : val l - 1 ≤ t).trans (le_abs_self _)
    · rw [Nat.sub_eq_zero_of_le hp, val_zero]
      exact abs_nonneg _
  have hb : val (U-h) ≤ |t| := by
    rcases le_total h U with hp | hp
    · rw [val_sub hp, val_one]
      exact (by linarith : 1 - val h ≤ -t).trans (neg_le_abs _)
    · rw [Nat.sub_eq_zero_of_le hp, val_zero]
      exact abs_nonneg _
  have hx : val (max (l-U) (U-h)) ≤ |t| := by
    rcases le_total (l-U) (U-h) with hp | hp
    · rw [max_eq_right hp]
      exact hb
    · rw [max_eq_left hp]
      exact ha
  unfold ph
  dsimp only
  generalize max (l-U) (U-h) = y at hx ⊢
  refine (floor_val _ _ (by norm_num [U])).trans ?_
  have h2 := pow_le_pow_left₀ (val_nonneg y) hx 2
  have h4 := pow_le_pow_left₀ (val_nonneg y) hx 4
  have h6 := pow_le_pow_left₀ (val_nonneg y) hx 6
  have h8 := pow_le_pow_left₀ (val_nonneg y) hx 8
  have h10 := pow_le_pow_left₀ (val_nonneg y) hx 10
  rw [Even.pow_abs (by decide : Even 2)] at h2
  rw [Even.pow_abs (by decide : Even 4)] at h4
  rw [Even.pow_abs (by decide : Even 6)] at h6
  rw [Even.pow_abs (by decide : Even 8)] at h8
  rw [Even.pow_abs (by decide : Even 10)] at h10
  norm_num [curve, val_eq, U] at h2 h4 h6 h8 h10 ⊢
  linarith only [h2, h4, h6, h8, h10]

private lemma tangent_pow (n : ℕ) {x r : ℝ} (hx : 0 ≤ x) (hr : 0 ≤ r) :
    r^n * (((n : ℝ)+1)*x - n*r) ≤ x^(n+1) := by
  induction n with
  | zero => simp
  | succ n ih =>
    have h : 0 ≤ (x-r)*(x^(n+1)-r^(n+1)) := by
      rcases le_total r x with h | h
      · exact mul_nonneg (sub_nonneg.mpr h) (sub_nonneg.mpr (pow_le_pow_left₀ hr h _))
      · exact mul_nonneg_of_nonpos_of_nonpos (sub_nonpos.mpr h)
          (sub_nonpos.mpr (pow_le_pow_left₀ hx h _))
    push_cast
    rw [pow_succ x (n+1)]
    rw [pow_succ r n] at h ⊢
    linarith only [h, mul_le_mul_of_nonneg_left ih hr]

private def support (r t : ℝ) : ℝ :=
  1 - α*(1+t) + ∑ k ∈ Finset.range 8,
    31415926/40000000 * coeff k * (r^(2*k)*((2*(k : ℝ)+1)*t - 2*k*r))

private lemma support_le {F : ℝ → ℝ} (hf : Phase F) {r t : ℝ} (hr : 0 ≤ r)
    (ht : 0 ≤ t) (ht' : t ≤ 1) : support r t ≤ excess F t := by
  have h := hf.series t (by linarith) ht'
  have hle : F t ≤ t := by
    have hu := hf.series 1 (by norm_num) le_rfl
    simp only [one_pow, mul_one, hf.one] at hu
    have hmul := hu.mul_right t
    rw [one_mul] at hmul
    refine hasSum_le (fun k => ?_) h hmul
    have hc := coeff_pos k
    apply mul_le_mul_of_nonneg_left _ (by positivity)
    rw [pow_succ]
    exact mul_le_of_le_one_left ht (pow_le_one₀ ht ht')
  unfold support excess
  rw [min_eq_left hle, show 1 + F t - α*(1+t) = 1 - α*(1+t) + F t by ring]
  apply add_le_add_right
  have hp : (31415926 : ℝ)/40000000 ≤ Real.pi/4 := by linarith [Real.pi_gt_d20]
  refine le_trans (Finset.sum_le_sum fun k _ => ?_) (sum_le_hasSum _ ?_ h)
  · have hc := coeff_pos k
    have hm := tangent_pow (2*k) ht hr
    push_cast at hm
    exact (mul_le_mul_of_nonneg_left hm (by positivity : 0 ≤ 31415926/40000000*coeff k)).trans
      (mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right hp hc.le) (by positivity))
  · intro k _
    have hc := coeff_pos k
    positivity

private def slope (r : ℕ) : ℝ :=
  321953 * ((slopeNum r : ℝ) - 627400769536000*U^14) / (100000*671088640000000*U^14)

private def intercept (r : ℕ) : ℝ :=
  321953 * (43687870464000*(U : ℝ)^15 - dropNum r) / (100000*671088640000000*U^15)

set_option maxHeartbeats 1500000 in
private lemma line_eq (r : ℕ) (x : ℝ) :
    J*θ*support (val r) x = intercept r + slope r*x := by
  norm_num [J, c, θ, δ, support, α, val_eq, Finset.sum_range_succ, coeff,
    intercept, slope, dropNum, slopeNum, U]
  ring

private lemma endpoint_le (r x : ℕ) :
    val (endpoint r x) ≤ max 0 (intercept r + slope r * val x) := by
  unfold endpoint
  rcases le_total (43687870464000*U^15 + slopeNum r*x)
    (dropNum r + 627400769536000*U^14*x) with h | h
  · rw [Nat.sub_eq_zero_of_le h, mul_zero, Nat.zero_div, val_zero]
    exact le_max_left _ _
  refine (floor_val _ _ (by norm_num [U])).trans (le_trans ?_ (le_max_right _ _))
  rw [Nat.cast_mul, Nat.cast_sub h]
  norm_num [intercept, slope, val_eq, U]
  exact le_of_eq (by ring)

private lemma positive_le {a b : ℕ} {t : ℝ} (ha : val a ≤ t) (hb : t ≤ val b)
    (ht : 0 ≤ t) (ht' : t ≤ 1) :
    val (positive a b) ≤ J*θ*excess signedMoment t := by
  let r := max a (min 616400 b)
  have hc : 0 ≤ J*θ := by norm_num [J, c, θ, δ]
  have he := mul_le_mul_of_nonneg_left (support_le signed_phase (val_nonneg r) ht ht') hc
  rw [line_eq] at he
  have hn := mul_nonneg hc (excess_nonneg signed_phase (by linarith : -1 ≤ t) ht')
  rcases le_total 0 (slope r) with hm | hm
  · refine (val_mono (min_le_left (endpoint r a) (endpoint r b))).trans
      ((endpoint_le r a).trans (max_le hn ?_))
    exact (add_le_add le_rfl (mul_le_mul_of_nonneg_left ha hm)).trans he
  · refine (val_mono (min_le_right (endpoint r a) (endpoint r b))).trans
      ((endpoint_le r b).trans (max_le hn ?_))
    exact (add_le_add le_rfl (mul_le_mul_of_nonpos_left hb hm)).trans he

private lemma negative_le {l : ℕ} {t : ℝ} (hl : val l ≤ 1+t)
    (ht : -1 ≤ t) (ht' : t ≤ 0) :
    val (negative l) ≤ J*θ*excess signedMoment t := by
  unfold negative
  refine (floor_val _ _ (by norm_num)).trans ?_
  unfold excess
  rw [min_eq_right (negative_phase signed_phase ht ht')]
  norm_num [J, c, θ, δ, α, val_eq, U] at hl ⊢
  linarith only [hl]

/-- Both integer phase bounds hold everywhere on a closed cell, including
the zero crossing and the limiting correlations ±1. -/
theorem phase_bounds {l h : ℕ} {t : ℝ} (hl : val l ≤ 1+t) (hh : 1+t ≤ val h)
    (hh' : h ≤ 2*U) :
    val (ph l h) ≤ curve t ∧ val (ex l h) ≤ J*θ*excess signedMoment t := by
  refine ⟨ph_le hl hh, ?_⟩
  have ht : -1 ≤ t := by linarith only [hl, val_nonneg l]
  have ht' : t ≤ 1 := by
    have hu := val_mono hh'
    norm_num [val_eq, U] at hu hh
    linarith
  unfold ex
  by_cases hn : h ≤ U
  · rw [ite_eq_left hn]
    exact negative_le hl ht (by linarith only [hh, val_mono hn, val_one])
  rw [ite_eq_right hn]
  have hb : t ≤ val (h-U) := by
    rw [val_sub (le_of_not_ge hn), val_one]
    linarith only [hh]
  by_cases hp : U ≤ l
  · rw [ite_eq_left hp]
    have ha : val (l-U) ≤ t := by
      rw [val_sub hp, val_one]
      linarith only [hl]
    exact positive_le ha hb ((val_nonneg _).trans ha) ht'
  rw [ite_eq_right hp, Nat.sub_eq_zero_of_le (le_of_not_ge hp)]
  rcases le_total t 0 with hz | hz
  · exact (val_mono (min_le_left _ _)).trans (negative_le hl ht hz)
  · exact (val_mono (min_le_right _ _)).trans (positive_le (by rwa [val_zero]) hb hz ht')

end
end QuantumXY.Refined.Cert
