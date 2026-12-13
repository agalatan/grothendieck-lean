import QuantumXY.MatchingGain

/-! A matching of pairs with edge-dependent polarization loss. The gain
is compared with a score that depends on the dual vertex coordinates. -/
noncomputable section
namespace QuantumXY.Refined

def cost (t : ℝ) : ℝ := α*(1+t)-1+δ*(1-t)/4

lemma loss_bound {a b t : ℝ} (ha : 0 ≤ a) (ha' : a ≤ δ) (hb : 0 ≤ b) (hb' : b ≤ δ)
    (ht : -1 ≤ t) (ht' : t ≤ 1) :
    (a+b-a*b)*signedMoment t ≤ (a+b)*cost t+(1-θ)*excess signedMoment t := by
  have he := excess_nonneg signed_phase ht ht'
  have hu : a+b ≤ 2*δ := by linarith
  have hv : 2*(a*b) ≤ δ*(a+b) := by
    linarith only [mul_le_mul_of_nonneg_right ha' hb, mul_le_mul_of_nonneg_left hb' ha]
  have h₁ := mul_nonneg (sub_nonneg.mpr hu) he
  have h₂ := mul_nonneg (mul_nonneg ha hb) he
  have h₃ := mul_nonneg (sub_nonneg.mpr hv) (sub_nonneg.mpr ht')
  have h₄ := mul_nonneg (mul_nonneg ha hb) (sub_nonneg.mpr ht)
  unfold excess α at h₁ h₂
  unfold cost excess θ α
  linarith only [h₁,h₂,h₃,h₄]

lemma schmidt {k : ℝ} (hk : 0 ≤ k) (hk' : k ≤ 26/100) :
    0 ≤ 2*k^2/(1+k^2) ∧ 2*k^2/(1+k^2) ≤ δ := by
  refine ⟨by positivity, (div_le_iff₀ (by positivity)).mpr ?_⟩
  unfold δ
  nlinarith

variable {V R : Type*} [Fintype V] [NormedAddCommGroup R] [InnerProductSpace ℝ R]
  (G : Graph V)

/-- In an actual matching, d_ij is the loss of the selected pair divided
by q_ij and is zero if ij is absent. Thus w_ij = q_ij d_ij is symmetric.
The scalar u_ij is the internal gain, zero on unselected edges. -/
structure Plan (G : Graph V) where
  d : V → V → ℝ
  u : V → V → ℝ
  pos : ∀ i j, 0 ≤ d i j
  symm : ∀ i j, G.q i j*d i j = G.q j i*d j i
  cap : ∀ i, mean (G.q i) (d i) ≤ δ

namespace Plan
variable {G} (p : Plan G)

def load (i : V) := mean (G.q i) (p.d i)
def own (i j : V) := G.q i j*p.d i j
def other (i j : V) := p.load i-p.own i j

lemma other_bounds (i j : V) : 0 ≤ p.other i j ∧ p.other i j ≤ δ := by
  have hh : p.own i j ≤ p.load i :=
    Finset.single_le_sum (f := fun k => G.q i k*p.d i k)
      (fun k _ => mul_nonneg (G.q0 i k) (p.pos i k)) (Finset.mem_univ j)
  have hn := mul_nonneg (G.q0 i j) (p.pos i j)
  refine ⟨sub_nonneg.mpr hh, ?_⟩
  unfold other load own
  linarith only [p.cap i,hn]

variable (v : V → R)

def paired : ℝ := G.arc fun i j =>
  1+signedMoment (corr v i j)+p.u i j-
    (p.other i j+p.other j i-p.other i j*p.other j i)*signedMoment (corr v i j)

def net (y : V → ℝ) (i j : V) : ℝ :=
  p.u i j + 2*p.own i j*cost (corr v i j) - p.d i j*cost (y i) - p.d j i*cost (y j)

private def transfer (y : V → ℝ) (i j : V) : ℝ :=
  p.d i j*cost (y i)-p.load i*cost (corr v i j)

private lemma transfer_sum (y : V → ℝ) :
    G.arc (p.transfer v y) =
      mean G.μ (fun i => p.load i * (cost (y i) - cost (G.localX v i))) := by
  unfold Graph.arc
  congr 1
  funext i
  unfold transfer
  have hh : mean (G.q i) (fun j => cost (corr v i j)) = cost (G.localX v i) := by
    unfold cost Graph.localX
    simp only [mean_add, mean_sub, mean_mul, mean_const (G.row i),
      show ∀ x : ℝ, δ*(1-x)/4 = (δ/4)*(1-x) from fun x => by ring]
  simp only [mean_sub,mean_mul _ _ (p.load i),hh]
  rw [mul_sub]
  congr 1
  unfold load mean
  simp only [Finset.sum_mul,mul_assoc]

private lemma transfer_le (y : V → ℝ) (hv : ∀ i, ‖v i‖ = 1) :
    -(δ*mean G.μ (G.err y v)) ≤ G.arc (p.transfer v y) := by
  rw [p.transfer_sum, ← mean_mul, ← neg_one_mul, ← mean_mul]
  apply mean_mono G.μ0
  intro i
  have he : 0 ≤ G.err y v i := norm_nonneg _
  have hx : 0 ≤ p.load i :=
    Finset.sum_nonneg fun j _ => mul_nonneg (G.q0 i j) (p.pos i j)
  have hh : -G.err y v i ≤ cost (y i)-cost (G.localX v i) := by
    unfold cost α δ
    linarith only [he,G.row_le y hv i]
  have hk : p.load i ≤ δ := p.cap i
  linarith only [mul_le_mul_of_nonneg_left hh hx,mul_le_mul_of_nonneg_right hk he]

private lemma change_cost (y : V → ℝ) :
    G.arc (p.net v y) + 2*G.arc (p.transfer v y) = G.arc (p.net v (G.localX v)) := by
  let t := fun i j => p.d i j*(cost (y i)-cost (G.localX v i))
  have ht : G.arc t = G.arc (p.transfer v y) := by
    rw [p.transfer_sum]
    unfold Graph.arc
    congr 1
    funext i
    simp only [t, load, mean, Finset.sum_mul, mul_assoc]
  have he : p.net v (G.localX v) = fun i j => p.net v y i j + t i j + t j i := by
    funext i j
    unfold net t
    ring
  rw [he, Graph.arc_add, Graph.arc_add, G.swap t, ht]
  ring

theorem paired_bound (y : V → ℝ) (hv : ∀ i, ‖v i‖ = 1) (p' : Plan G)
    (best : G.arc (p'.net v (G.localX v)) ≤ G.arc (p.net v (G.localX v))) :
    α*(1+G.arc (corr v))+θ*G.arc (fun i j => excess signedMoment (corr v i j))+
      G.arc (p'.net v y)-2*δ*mean G.μ (G.err y v) ≤ p.paired v := by
  have h : G.planar signedMoment v -
      (1-θ)*G.arc (fun i j => excess signedMoment (corr v i j)) + G.arc (p.net v y) +
      (G.arc (p.transfer v y) + G.arc (p.transfer v y)) ≤ p.paired v := by
    unfold Graph.planar paired
    conv_lhs => rhs; rhs; rw [← G.swap (p.transfer v y)]
    rw [← Graph.arc_mul, ← Graph.arc_sub, ← Graph.arc_add, ← Graph.arc_add, ← Graph.arc_add]
    refine G.arc_mono (fun i j => ?_)
    have hl := loss_bound (p.other_bounds i j).1 (p.other_bounds i j).2
      (p.other_bounds j i).1 (p.other_bounds j i).2 (corr_bounds hv i j).1 (corr_bounds hv i j).2
    have hc : corr v j i = corr v i j := by unfold corr; rw [real_inner_comm]
    unfold net transfer
    rw [hc]
    unfold other own at hl ⊢
    rw [← p.symm i j] at hl ⊢
    linarith only [hl]
  rw [Graph.planar_eq] at h
  linarith only [h, p.change_cost v y, p'.change_cost v y, best, p'.transfer_le v y hv]

end Plan
end QuantumXY.Refined
