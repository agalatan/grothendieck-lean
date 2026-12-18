import QuantumXY.Weights
import QuantumXY.RationalPrimal
import QuantumXY.FixedPairs

/-! Rational objectives for both maximum-weight matching calls. The
weights need no comparison of Gaussian moments or algebraic numbers. -/
namespace QuantumXY.Rational
variable {V : Type*} [Fintype V] [DecidableEq V] (w : V → V → ℚ)

def pad (i j : V) : ℚ :=
  w i j + if i = j then 0 else
    (∑ e : V × V, w e.1 e.2) / ((Fintype.card (V × V) : ℚ)+1) / 10^8

def transition (i j : V) : ℚ := pad w i j / ∑ k, pad w i k

variable (m : V → V → ℤ)

def angle (i j : V) : ℚ := -∑ k, Chord.decode i (m i) k * Chord.decode j (m j) k
def localMean (i : V) := ∑ j, transition w i j * angle m i j

def unitCost (s t : ℚ) := 9349/10000*(1+t)-1+s*(1-t)/4
def charge (s t : ℚ) := s * unitCost s t

def curve (t : ℚ) :=
  6366197/10000000*(1+t^2/3+4*t^4/45+64*t^6/1575+256*t^8/11025+16384*t^10/1091475)

def lossK (k : Fin 270) : ℚ := 2*(k.val:ℚ)^2 / (1000000+(k.val:ℚ)^2)
def boostK (k : Fin 270) : ℚ := 2000*(k.val:ℚ) / (1000000+(k.val:ℚ)^2)

def offer (i j : V) (k : Fin 270) : ℚ :=
  boostK k * (curve (angle m i j) + 7/10 * lossK k * (1-(angle m i j)^2)) -
    (charge (lossK k) (localMean w m i)/transition w i j +
      charge (lossK k) (localMean w m j)/transition w j i -
      2*charge (lossK k) (angle m i j))

def score (i j : V) := Finset.univ.sup' Finset.univ_nonempty (offer w m i j)
def chosen (i j : V) := Matching.firstBest (offer w m i j)

variable {w} {W : Weights V} {G : Graph V}

theorem pad_eq (hw : ∀ i j, (w i j : ℝ) = W.w i j) (i j : V) :
    (pad w i j : ℝ) = W.padded.w i j := by
  by_cases he : i = j <;> simp [pad,Weights.padded,Weights.extra,Weights.epsilon,
    Weights.total,hw,he]

theorem transition_eq (hw : ∀ i j, (w i j : ℝ) = W.w i j) (h : 0 < W.total)
    (hs : ∀ e : V × V, W.padded.total * Refined.weight G e = W.padded.w e.1 e.2)
    (i j : V) : (transition w i j : ℝ) = G.q i j := by
  have he (k : V) : W.padded.w i k = W.padded.total * G.μ i * G.q i k := by
    rw [mul_assoc]
    exact (hs (i,k)).symm
  have hd : W.padded.degree i = W.padded.total * G.μ i := by
    simp only [Weights.degree,he,← Finset.mul_sum,G.row,mul_one]
  unfold transition
  push_cast
  simp only [pad_eq hw]
  change W.padded.w i j / W.padded.degree i = _
  rw [div_eq_iff (W.padded_positive h i).ne',hd,he,mul_comm (G.q i j)]

theorem angle_eq (i j : V) : (angle m i j : ℝ) = corr (Chord.rows m) i j := by
  simp only [angle,corr,Chord.rows,PiLp.inner_apply,Real.inner_apply,Chord.realRow_apply]
  push_cast
  rfl

lemma offer_eq (hw : ∀ i j, (w i j : ℝ) = W.w i j) (h : 0 < W.total)
    (hs : ∀ e : V × V, W.padded.total * Refined.weight G e = W.padded.w e.1 e.2)
    (i j : V) (k : Fin 270) :
    (offer w m i j k : ℝ) = Matching.offer G (Chord.rows m) i j k := by
  have he (l : V) : (localMean w m l : ℝ) = G.localX (Chord.rows m) l := by
    simp only [localMean,Rat.cast_sum,Rat.cast_mul,transition_eq hw h hs,angle_eq,
      Graph.localX,mean]
  simp only [offer,charge,unitCost,curve,lossK,boostK,Rat.cast_sub,Rat.cast_mul,Rat.cast_div,
    Rat.cast_add,Rat.cast_pow,angle_eq,he,transition_eq hw h hs,Matching.offer,Refined.bid,
    Refined.charge,Refined.unitCost,Refined.Cert.curve,Refined.lossK,Refined.boostK,Refined.α]
  push_cast
  rfl

theorem score_eq (hw : ∀ i j, (w i j : ℝ) = W.w i j) (h : 0 < W.total)
    (hs : ∀ e : V × V, W.padded.total * Refined.weight G e = W.padded.w e.1 e.2)
    (i j : V) : (score w m i j : ℝ) = Matching.net G (Chord.rows m) i j := by
  have he : ((↑) : ℚ → ℝ) ∘ offer w m i j = Matching.offer G (Chord.rows m) i j :=
    funext (offer_eq m hw h hs i j)
  rw [score,Finset.apply_sup'_eq_sup'_comp Finset.univ_nonempty ((↑) : ℚ → ℝ)
    Rat.cast_mono.map_sup,he]
  rfl

/-- Rational comparison chooses the same amplitudes, including exact ties. -/
theorem chosen_eq (hw : ∀ i j, (w i j : ℝ) = W.w i j) (h : 0 < W.total)
    (hs : ∀ e : V × V, W.padded.total * Refined.weight G e = W.padded.w e.1 e.2)
    (i j : V) : chosen w m i j = Matching.chosen G (Chord.rows m) i j := by
  have min_congr {s t : Finset (Fin 270)} {hs : s.Nonempty} {ht : t.Nonempty}
      (he : s = t) : s.min' hs = t.min' ht := by
    subst t
    rfl
  unfold chosen Matching.chosen Matching.firstBest
  apply min_congr
  ext k
  simp only [Matching.winners,Finset.mem_filter,Finset.mem_univ,true_and]
  change offer w m i j k = score w m i j ↔ Matching.offer G (Chord.rows m) i j k =
    Matching.net G (Chord.rows m) i j
  rw [← offer_eq m hw h hs i j k,← score_eq m hw h hs i j]
  exact Rat.cast_inj.symm

def objective (w : V → V → ℚ) (d : Matching G) (f : V → V → ℚ) : ℚ :=
  ∑ e ∈ d.edges, pad w e.1 e.2 * f e.1 e.2

theorem objective_eq (hw : ∀ i j, (w i j : ℝ) = W.w i j)
    (hs : ∀ e : V × V, W.padded.total * Refined.weight G e = W.padded.w e.1 e.2)
    (d : Matching G) {f : V → V → ℚ} {g : V → V → ℝ} (hf : ∀ i j, (f i j : ℝ) = g i j) :
    W.padded.total * d.profit g = 2 * (objective w d f : ℝ) := by
  unfold Matching.profit objective
  rw [Rat.cast_sum,Finset.mul_sum,Finset.mul_sum]
  refine Finset.sum_congr rfl fun e _ => ?_
  rw [Rat.cast_mul,pad_eq hw,hf,← hs e]
  ring

theorem optimal (hw : ∀ i j, (w i j : ℝ) = W.w i j) (h : 0 < W.total)
    (hs : ∀ e : V × V, W.padded.total * Refined.weight G e = W.padded.w e.1 e.2)
    {f : V → V → ℚ} {g : V → V → ℝ} (hf : ∀ i j, (f i j : ℝ) = g i j)
    {a : Matching G} (ha : ∀ d : Matching G, objective w d f ≤ objective w a f)
    (d : Matching G) : d.profit g ≤ a.profit g := by
  apply le_of_mul_le_mul_left _ (h.trans_le W.total_le)
  rw [objective_eq hw hs d hf,objective_eq hw hs a hf]
  exact mul_le_mul_of_nonneg_left (Rat.cast_le.mpr (ha d)) (by norm_num)

end QuantumXY.Rational
