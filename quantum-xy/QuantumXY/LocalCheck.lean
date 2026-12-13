import QuantumXY.Adaptive
import QuantumXY.Leaf

/-! A finite-precision comparison for a graph supplied with per-edge
certificates. The estimate for the mean SDP residual handles bad edges. -/
noncomputable section
namespace QuantumXY.Refined

def Local (y v q r W S f g : ℝ) : Prop :=
  Pass (price y q+price v r-4*c) (f^2/(4*scale y)+g^2/(4*scale v))
    (f*center y+g*center v) (q*f+r*g) W S

lemma Local.valid {y v q r W S f g : ℝ} (h : Local y v q r W S f g) :
    deficit y v q r W S f g = 0 :=
  leaf le_rfl le_rfl le_rfl le_rfl le_rfl le_rfl h

variable {V R H : Type*} [Fintype V] [NormedAddCommGroup R] [InnerProductSpace ℝ R]
  [NormedAddCommGroup H] [InnerProductSpace ℝ H] (G : Graph V)

/-- Per-edge, state-independent witnesses for the scalar comparison.
A bad edge is any edge whose combined row residual exceeds the cutoff. -/
structure Certificate (y : V → ℝ) (v : V → R) (σ f : V → V → ℝ) : Prop where
  score : ∀ i j, 0 ≤ σ i j
  pos : ∀ i j, 0 ≤ f i j
  small : ∀ i j, G.err y v i + G.err y v j ≤ 1/10^8 →
    Local (y i) (y j) (G.q i j) (G.q j i) (cash G v σ i j)
      (S (σ i j)) (f i j) (f j i)
  large : ∀ i j, 1/10^8 < G.err y v i + G.err y v j → f i j = 0

variable {G} {g v w : V → R} {m : ℝ} {y : V → ℝ} {σ f : V → V → ℝ}

private lemma unit_price {y q : ℝ} (hy : 0 ≤ y) (hq : 0 ≤ q) (hq' : q ≤ 1) :
    price y q ≤ 2 := by
  have hh : 2*K y/(1+y) ≤ 2 := by
    apply (div_le_iff₀ (by positivity)).mpr
    have := K_upper y hy
    unfold L at this
    linarith
  exact (mul_le_mul_of_nonneg_right hh hq).trans (by linarith)

lemma Certificate.error (h : Certificate G y v σ f) (hy : ∀ i, 0 ≤ y i)
    (hv : ∀ i, ‖v i‖ = 1) :
    remainder G y v σ f ≤ 8*10^8*mean G.μ (G.err y v) := by
  have hq : ∀ i j, G.q i j ≤ 1 := fun i j => by
    rw [← G.row i]
    exact Finset.single_le_sum (fun k _ => G.q0 i k) (Finset.mem_univ j)
  have he : G.arc (fun i j => 4*10^8*(G.err y v i+G.err y v j)) =
      8*10^8*mean G.μ (G.err y v) := by
    rw [Graph.arc_mul,Graph.arc_add,G.left,G.right]
    ring
  rw [← he]
  unfold remainder
  refine G.arc_mono (fun i j => ?_)
  rcases le_or_gt (G.err y v i + G.err y v j) (1/10^8) with hl | hl
  · rw [(h.small i j hl).valid]
    unfold Graph.err
    positivity
  have hS : 0 ≤ S (σ i j) := by
    have hh := h.score i j
    unfold S J c ρ
    linarith
  have hW := cash_nonneg G hv h.score i j
  rw [h.large i j hl, h.large j i (by linarith)]
  simp only [deficit,fee,zero_mul,mul_zero,zero_pow (by decide : (2 : ℕ) ≠ 0),zero_div,
    add_zero,sub_zero,max_eq_left (sub_nonpos.mpr hS)]
  rw [max_le_iff]
  constructor
  · linarith
  rw [sub_le_iff_le_add, max_le_iff]
  unfold c
  constructor <;> linarith only [hW,hl,unit_price (hy i) (G.q0 i j) (hq i j),
    unit_price (hy j) (G.q0 j i) (hq j i)]

/-- Finite precision transfer from local checks, the clock and spectral
matching bounds and the comparison of matching scores at the computed rows. -/
theorem finite (P : Pauli V H) {ψ : H} (hψ : ‖ψ‖ = 1) (hg : P.Gram ψ g)
    (loopless : ∀ i, G.q i i = 0) (spin : G.Spin g (P.z ψ) m)
    (D : G.Dual y w) (hv : ∀ i, ‖v i‖ = 1)
    (hgap : mean G.μ y - G.arc (corr v) ≤ 1/10^32)
    (hopt : 1 ≤ G.energy g) (p p' : Plan G)
    (cert : Certificate G y v σ f)
    (best : G.arc (p'.net v (G.localX v)) ≤ G.arc (p.net v (G.localX v)))
    (clock : G.arc (fun i j => race (G.q i j) (G.q j i)*σ i j) ≤ G.arc (p'.net v y))
    (spectral : G.arc (fun i j => σ i j*singlet (corr g i j) (P.z ψ i j)) ≤ G.arc (p'.net v y)) :
    7308/10000 * G.energy g ≤ (1-c)*p.paired v+c*(1+2*m)-1/10^6 := by
  have h := gain_bound P hψ hg loopless spin D hv hgap cert.score cert.pos clock spectral
  have hr := cert.error D.nonneg hv
  have hp := p.paired_bound v y hv p' best
  have he := D.stability hv hgap
  have hs : Real.sqrt (2*(1/10^32)) ≤ 2/10^16 :=
    Real.sqrt_le_iff.mpr ⟨by norm_num, by norm_num⟩
  unfold lower γ at h
  unfold c α at h
  unfold α δ at hp
  unfold c
  linarith only [h,hr,hp,he,hs,hopt]

end QuantumXY.Refined
