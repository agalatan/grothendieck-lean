import QuantumXY.TiltBound
import QuantumXY.TripletTest
import QuantumXY.ScoreTransfer

/-! The vertex square gives a credit on each incident edge. We split
the mass-matching budget between the full-modulus spectral inequality
and the positive singlet excess, retaining the latter in the edge test. -/
noncomputable section
namespace QuantumXY.Refined

def Uniform : Prop :=
  ∀ t y v q r : ℝ, -1 ≤ t → t ≤ 1 → 0 ≤ y → y ≤ 1 → 0 ≤ v → v ≤ 1 →
    0 ≤ q → 0 ≤ r → q*r ≤ y*v → 2*q ≤ 1+y → 2*r ≤ 1+v →
    2*q*(1-y*t) ≤ 1-y^2 + 4/100000 → 2*r*(1-v*t) ≤ 1-v^2 + 4/100000 →
    Clears t y v q r

/-- The two row means and the variance bounds reverse with the edge. -/
theorem Clears.symm {t y v q r : ℝ} (h : Clears t y v q r) : Clears t v y r q := by
  intro b a hb ha hb' ha' x z W V hz hz' hx hw hv
  have hs : score t r q v y = score t q r y v := by
    unfold score
    congr 1
    funext k
    unfold bid
    rw [add_comm (charge (lossK k) v / r)]
  have ht : tiltShare t b a r q = tiltShare t a b q r := by
    unfold tiltShare
    rw [min_comm]
  have he := h a b ha hb ha' hb' x z V W hz hz' hx hv hw
  unfold pot at he ⊢
  rw [hs, ht]
  linarith only [he]

private lemma triangle_slack {y q t e : ℝ} (h : EndPoint y q t e) (he : e ≤ 1/100000) :
    2*q*(1-y*t) ≤ 1-y^2 + 4/100000 := by
  linarith only [h.triangle, mul_le_mul_of_nonneg_right h.e2 h.e0, mul_nonneg h.q0 h.e0, he]

private lemma price_bound {y q t e : ℝ} (h : EndPoint y q t e) : price y q ≤ 2 := by
  have hy := h.y0
  have hq : q ≤ 1 := by linarith only [h.cap,h.y1]
  unfold price L
  rw [div_mul_eq_mul_div, div_le_iff₀ (by positivity)]
  linarith only [hq, hy]

/-- Keep the entire shifted variance before projecting onto a triplet. -/
def reserve (y s b T : ℝ) : ℝ := (2*b+2*T-4*s^2)/4+(s-center y)^2

/-- With constant scale numerator, the shifted variance and credit
use the entire quadratic remainder. -/
private lemma reserve_vertex {y s b T : ℝ} (hy : 0 ≤ y) :
    γ*(1+2*s) + (scale y*reserve y s b T + credit y)/2 =
      (1-c)*α*(1+y) + (c-c0) + 2*c0*s + L*residual y s b - L*(y-s) + L/(1+y)*T := by
  have hp : 0 < 1+y := by linarith
  have hl : 0 < L := by norm_num [L]
  unfold reserve scale residual center credit B P
  field_simp
  ring

/-- Nonpositive ZZ correlations need no certificate. For a large primal
residual, charge the two endpoint prices to the error budget instead. -/
private lemma local_gain (cert : Uniform) {t y v q r e d a b x z A B : ℝ}
    (ht : -1 ≤ t) (ht' : t ≤ 1) (hy : EndPoint y q t e) (hv : EndPoint v r t d)
    (hm : q*r ≤ y*v) (ha : a ≤ 1) (hb : b ≤ 1) (ha' : y-e ≤ a) (hb' : v-d ≤ b)
    (htr : 0 ≤ tiltShare t a b q r) (hz0 : -1 ≤ z) (hz : z ≤ 1) (hx : 2*x ≤ 1+z)
    (hA : Project y q x z A) (hB : Project v r x z B) :
    (price y q + price v r)*z - scale y*A - scale v*B - credit y - credit v ≤
      4*c0*|z| +
      pot t a b q r (score t q r y v) z + S (score t q r y v)*singlet x z + 400000*(e+d) := by
  have hsc := score_nonneg t q r y v
  have hp : 0 ≤ pot t a b q r (score t q r y v) z := by
    have := excess_nonneg signed_phase ht ht'
    have hz' : 0 ≤ 1+z := by linarith only [hz0]
    unfold pot J θ δ ρ c
    norm_num
    positivity
  have hs : 0 ≤ S (score t q r y v)*singlet x z := by
    refine mul_nonneg ?_ (singlet_bounds hx).1
    unfold S J c c0 ρ
    norm_num
    positivity
  have hν {l p s : ℝ} (hl : 0 ≤ l) (h : Project l p x z s) : 0 ≤ scale l*s := by
    apply mul_nonneg (scale_pos hl).le
    simpa using h 0 0 le_rfl zero_lt_one
  have hq0 := hy.q0
  have hr0 := hv.q0
  have hy0 := hy.y0
  have hv0 := hv.y0
  have hcy := credit_nonneg hy0
  have hcv := credit_nonneg hv0
  have he : 0 ≤ 400000*(e+d) := mul_nonneg (by norm_num) (add_nonneg hy.e0 hv.e0)
  have hc : 0 ≤ 4*c0*|z| := mul_nonneg (by norm_num [c0]) (abs_nonneg z)
  rcases le_total z 0 with hz' | hz'
  · have hpr : 0 ≤ price y q + price v r := by
      unfold price L
      positivity
    linarith only [hν hy.y0 hA, hν hv.y0 hB, hcy, hcv, hp, hs, he, hc,
      mul_nonpos_of_nonneg_of_nonpos hpr hz']
  rw [abs_of_nonneg hz'] at hc ⊢
  rcases le_total (e+d) (1/100000) with h | h
  · have hc := cert t y v q r ht ht' hy.y0 hy.y1 hv.y0 hv.y1 hy.q0 hv.q0 hm
      (by linarith only [hy.cap]) (by linarith only [hv.cap])
      (triangle_slack hy (by linarith only [h,hv.e0]))
      (triangle_slack hv (by linarith only [h,hy.e0]))
    have hl := hc a b ha hb (by linarith only [ha', h, hv.e0]) (by linarith only [hb', h, hy.e0])
      x z A B hz' hz hx hA hB
    linarith only [hl, he]
  linarith only [hν hy.y0 hA, hν hv.y0 hB, hcy, hcv, hp, hs, h, hc, hz,
    mul_le_mul_of_nonneg_right (add_le_add (price_bound hy) (price_bound hv)) hz']

variable {V H R : Type*} [Fintype V] [NormedAddCommGroup H] [InnerProductSpace ℝ H]
  [NormedAddCommGroup R] [InnerProductSpace ℝ R] (G : Graph V)

def starReserve (y : V → ℝ) (g : V → R) (z : V → V → ℝ) (i : V) : ℝ :=
  reserve (y i) (G.localX g i) (G.localB g i) (G.localT z i)

private def ledger (y : V → ℝ) (g : V → R) (z : V → V → ℝ) (i j : V) : ℝ :=
  price (y i) (G.q i j)*z i j-scale (y i)*starReserve G y g z i-credit (y i)

private def tiltedCash (v : V → R) (z σ : V → V → ℝ) (i j : V) : ℝ :=
  pot (corr v i j) (G.localX v i) (G.localX v j) (G.q i j) (G.q j i) (σ i j) (z i j)

variable {G} {g v w : V → R} {m M ε : ℝ} {y : V → ℝ} {z : V → V → ℝ}

private lemma triplet_vertices (spin : G.Spin g z m) (D : G.Dual y w) :
    γ*(1+2*G.arc (corr g)) ≤ (1-c)*α*(1+mean G.μ y) + (c-c0) + 2*c0*G.arc (corr g) +
      (1/2)*G.arc (ledger G y g z) := by
  have one (i : V) :
      γ*(1+2*G.localX g i) ≤ (1-c)*α*(1+y i) + (c-c0) + 2*c0*G.localX g i +
        L*residual (y i) (G.localX g i) (G.localB g i) - L*(y i-G.localX g i) +
        (1/2)*mean (G.q i) (ledger G y g z i) := by
    have hb : mean (G.q i) (ledger G y g z i) =
        (2*(L/(1+y i)))*G.localT z i - scale (y i)*starReserve G y g z i - credit (y i) := by
      unfold ledger price Graph.localT
      rw [← mul_div_assoc]
      simp only [mul_assoc, mean_sub, mean_mul, mean_const (G.row i)]
    rw [hb]
    unfold starReserve
    linarith only [reserve_vertex (s := G.localX g i) (b := G.localB g i)
      (T := G.localT z i) (D.nonneg i)]
  have h := mean_mono G.μ0 one
  simp only [mean_add, mean_sub, mean_mul, mean_const G.total] at h
  have ht := G.trace_bound D.nonneg D.psd spin.unit
  have hx : mean G.μ (G.localX g) = G.arc (corr g) := rfl
  rw [hx] at h
  change _ ≤ _ + (1/2)*mean G.μ (fun i => mean (G.q i) (ledger G y g z i))
  linarith only [h, mul_le_mul_of_nonneg_left ht (by norm_num [L] : 0 ≤ L)]

private lemma triplet_edges (cert : Uniform) (loopless : ∀ i, G.q i i = 0)
    (spin : G.Spin g z m) (hz : ∀ i j, -1 ≤ z i j) (D : G.Dual y w) (hv : ∀ i, ‖v i‖ = 1)
    (hp : ∀ i j, i ≠ j →
      Project (y i) (G.q i j) (corr g i j) (z i j) (starReserve G y g z i)) :
    2*G.arc (ledger G y g z) ≤
      4*c0*G.arc (fun i j => |z i j|) +
      G.arc (tiltedCash G v z (dualScore G y v)) +
      G.arc (fun i j => S (dualScore G y v i j)*singlet (corr g i j) (z i j)) +
      800000*mean G.μ (G.err y v) := by
  have ha (i : V) : G.localX v i ≤ 1 := by
    have h := mean_mono (G.q0 i) (f := corr v i) (g := fun _ => 1)
      (fun j => (corr_bounds hv i j).2)
    rw [mean_const (G.row i)] at h
    exact h
  have h : G.arc (fun i j => ledger G y g z i j + ledger G y g z j i) ≤
      G.arc (fun i j => 4*c0*|z i j| +
        tiltedCash G v z (dualScore G y v) i j +
        S (dualScore G y v i j)*singlet (corr g i j) (z i j) +
        400000*(G.err y v i + G.err y v j)) := by
    rw [arc_sum, arc_sum]
    refine Finset.sum_le_sum ?_
    rintro ⟨i,j⟩ _
    by_cases hij : i = j
    · subst j
      simp [weight, loopless]
    apply mul_le_mul_of_nonneg_left _ (weight_nonneg G (i,j))
    have ht : corr v j i = corr v i j := by unfold corr; rw [real_inner_comm]
    have hx : corr g j i = corr g i j := by unfold corr; rw [real_inner_comm]
    have hrev := D.endpoint hv j i
    have hproj := hp j i (Ne.symm hij)
    rw [ht] at hrev
    rw [hx, spin.symm j i] at hproj
    have he := local_gain cert (corr_bounds hv i j).1 (corr_bounds hv i j).2
      (D.endpoint hv i j) hrev (D.minor i j) (ha i) (ha j)
      (Cert.tilt_row_lower G y hv i) (Cert.tilt_row_lower G y hv j)
      (tiltShare_nonneg G hv i j) (hz i j) (spin.upper i j) (spin.bell i j) (hp i j hij) hproj
    dsimp only [ledger, tiltedCash, dualScore]
    rw [spin.symm j i]
    linarith only [he]
  simp only [Graph.arc_add, Graph.arc_mul, G.swap (ledger G y g z),
    G.left (G.err y v), G.right (G.err y v)] at h
  linarith only [h]

/-- The selected subgraph in the mass bound pays for the positive singlet
excess before any Bell relaxation. -/
theorem singlet_mass (spin : G.Spin g z m) :
    G.arc (fun i j => singlet (corr g i j) (z i j)) ≤ m := by
  let keep := fun i j => if 0 < 2*corr g i j + z i j - 1 then (1 : ℝ) else 0
  have h := spin.spectral keep (by
    intro i j
    unfold keep corr
    rw [real_inner_comm (g j) (g i), spin.symm i j]) (by
    intro i j
    unfold keep
    split <;> simp)
  have he (i j : V) : keep i j * (2*corr g i j + z i j - 1) =
      2 * singlet (corr g i j) (z i j) := by
    unfold keep singlet
    split
    · rename_i hpos
      rw [max_eq_right (by linarith : 0 ≤ (2*corr g i j + z i j - 1)/2)]
      ring
    · rename_i hneg
      rw [max_eq_left (by linarith : (2*corr g i j + z i j - 1)/2 ≤ 0)]
      ring
  simp only [he, Graph.arc_mul] at h
  exact le_of_mul_le_mul_left h (by norm_num : (0 : ℝ) < 2)

/-- Both matching certificates transfer to a single maximum-score matching.
The tolerance loss includes the contribution of every large-error endpoint. -/
theorem triplet_gain_bound (cert : Uniform) (P : Pauli V H) {ψ : H}
    (hψ : ‖ψ‖ = 1) (loopless : ∀ i, G.q i i = 0)
    (spin : G.Spin g (P.z ψ) m) (D : G.Dual y w)
    (hv : ∀ i, ‖v i‖ = 1) (hgap : mean G.μ y - G.arc (corr v) ≤ ε)
    (hp : ∀ i j, i ≠ j →
      Project (y i) (G.q i j) (corr g i j) (P.z ψ i j) (starReserve G y g (P.z ψ) i))
    (hcut : G.arc (fun i j => tiltShare (corr v i j) (G.localX v i) (G.localX v j)
      (G.q i j) (G.q j i)*((1+P.z ψ i j)/2)*dualScore G y v i j) ≤ M)
    (hsing : G.arc (fun i j => dualScore G y v i j*singlet (corr g i j) (P.z ψ i j)) ≤ M) :
    γ*G.energy g ≤ lower G v m M + (1-c)*α*ε + 200000*mean G.μ (G.err y v) := by
  have hver := triplet_vertices spin D
  have hz (i j : V) : -1 ≤ P.z ψ i j := by
    have h := (le_abs_self _).trans (abs_real_inner_le_norm (P.J i ψ) (P.J j ψ))
    rw [P.normJ, P.normJ, hψ, one_mul] at h
    exact neg_le_neg h
  have hedge := triplet_edges cert loopless spin hz D hv hp
  have hm := spin.matching_abs
  have hmass := singlet_mass spin
  have he : G.arc (tiltedCash G v (P.z ψ) (dualScore G y v)) =
      J*(θ*G.arc (fun i j => excess signedMoment (corr v i j)) +
      (1-ρ)*G.arc (fun i j => tiltShare (corr v i j) (G.localX v i) (G.localX v j)
        (G.q i j) (G.q j i)*((1+P.z ψ i j)/2)*dualScore G y v i j)) := by
    unfold tiltedCash pot
    simp only [mul_assoc, Graph.arc_mul, Graph.arc_add]
  have hs : G.arc (fun i j => S (dualScore G y v i j)*singlet (corr g i j) (P.z ψ i j)) =
      (J*ρ)*G.arc (fun i j => dualScore G y v i j*singlet (corr g i j) (P.z ψ i j)) +
      8*(c-c0)*G.arc (fun i j => singlet (corr g i j) (P.z ψ i j)) := by
    simp only [S, add_mul, mul_assoc, Graph.arc_mul, Graph.arc_add]
  rw [he, hs] at hedge
  unfold J ρ c c0 at hedge
  unfold c c0 α at hver
  unfold lower Graph.energy c α
  linarith only [hver, hedge, hm, hmass, hgap, hcut, hsing]

end QuantumXY.Refined
