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

def fee (s t : ℚ) := 9349/10000*(1+t)-1+s*(1-t)/4
def line (r t : ℚ) := 6366/10000*(1+r*(2*t-r)/3 + 4/45*r^3*(4*t-3*r) + 64/1575*r^5*(6*t-5*r))
def floor (t : ℚ) := max (line 0 t) (max (line (-3/5) t) (line (3/5) t))

def net (s d : ℚ) (i j : V) : ℚ :=
  d * floor (angle m i j) + 2*s*fee s (angle m i j) - s *
    (fee s (localMean w m i)/transition w i j + fee s (localMean w m j)/transition w j i)

def largeScore := net w m (18/265) (96/265)
def smallScore := net w m (25/433) (145/433)
def score (i j : V) := max (largeScore w m i j) (smallScore w m i j)
def chooseSmall (i j : V) : Bool := decide (largeScore w m i j < smallScore w m i j)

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

lemma line_eq (r t : ℚ) : (line r t : ℝ) = tangent r t := by
  unfold line tangent
  push_cast
  rfl

lemma floor_eq (t : ℚ) : (floor t : ℝ) = phaseFloor t := by
  simp only [floor,phaseFloor,Rat.cast_max,line_eq]
  push_cast
  rfl

private lemma net_eq (hw : ∀ i j, (w i j : ℝ) = W.w i j) (h : 0 < W.total)
    (hs : ∀ e : V × V, W.padded.total * Refined.weight G e = W.padded.w e.1 e.2)
    (i j : V) :
    (largeScore w m i j : ℝ) = Matching.largeNet G (Chord.rows m) i j ∧
    (smallScore w m i j : ℝ) = Matching.smallNet G (Chord.rows m) i j := by
  have he (k : V) : (localMean w m k : ℝ) = G.localX (Chord.rows m) k := by
    simp only [localMean,Rat.cast_sum,Rat.cast_mul,transition_eq hw h hs,angle_eq,
      Graph.localX,mean]
  simp only [largeScore,smallScore,net,fee,Rat.cast_sub,Rat.cast_mul,Rat.cast_div,Rat.cast_add,
    floor_eq,angle_eq,he,transition_eq hw h hs,Matching.largeNet,Matching.smallNet,
    reward,smallReward,charge,smallCharge,loss,smallLoss,boost,smallBoost,α]
  push_cast
  exact ⟨rfl,rfl⟩

theorem score_eq (hw : ∀ i j, (w i j : ℝ) = W.w i j) (h : 0 < W.total)
    (hs : ∀ e : V × V, W.padded.total * Refined.weight G e = W.padded.w e.1 e.2)
    (i j : V) : (score w m i j : ℝ) = Matching.net G (Chord.rows m) i j := by
  obtain ⟨hl,hs'⟩ := net_eq m hw h hs i j
  rw [score,Rat.cast_max,Matching.net,hl,hs']

/-- Rational comparison chooses the same amplitudes, including exact ties. -/
theorem chooseSmall_eq (hw : ∀ i j, (w i j : ℝ) = W.w i j) (h : 0 < W.total)
    (hs : ∀ e : V × V, W.padded.total * Refined.weight G e = W.padded.w e.1 e.2)
    (i j : V) : chooseSmall w m i j = Matching.chooseSmall G (Chord.rows m) i j := by
  obtain ⟨hl,hs'⟩ := net_eq m hw h hs i j
  simp only [chooseSmall,Matching.chooseSmall,← hl,← hs',Rat.cast_lt]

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
