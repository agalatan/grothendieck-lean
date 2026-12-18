import QuantumXY.CovarianceBudget
import QuantumXY.Series

/-! The matching gain comparison. The error term is computed from graph
and SDP data alone. It vanishes when all edge certificates pass. -/
noncomputable section
namespace QuantumXY.Refined

def W (q r t σ : ℝ) : ℝ :=
  J*(θ*excess signedMoment t + (1-ρ)*race q r*σ)

def S (σ : ℝ) : ℝ := J*ρ*σ

lemma race_bounds {q r : ℝ} (hq : 0 ≤ q) (hr : 0 ≤ r) (hr' : r ≤ 1) :
    0 ≤ race q r ∧ race q r ≤ q := by
  have hd : r ≤ q+r-q*r := by nlinarith
  unfold race
  rcases (hr.trans hd).eq_or_lt with h | h
  · rw [← h, div_zero]
    exact ⟨le_rfl, hq⟩
  exact ⟨by positivity, (div_le_iff₀ h).mpr (mul_le_mul_of_nonneg_left hd hq)⟩

variable {V R H : Type*} [Fintype V] [NormedAddCommGroup R] [InnerProductSpace ℝ R]
  [NormedAddCommGroup H] [InnerProductSpace ℝ H] (G : Graph V)

def cash (v : V → R) (σ : V → V → ℝ) (i j : V) : ℝ :=
  W (G.q i j) (G.q j i) (corr v i j) (σ i j)

def remainder (y : V → ℝ) (v : V → R) (σ f : V → V → ℝ) : ℝ :=
  G.arc fun i j => deficit (y i) (y j) (G.q i j) (G.q j i) (cash G v σ i j)
    (S (σ i j)) (f i j) (f j i)

lemma cash_nonneg {v : V → R} (hv : ∀ i, ‖v i‖ = 1) {σ : V → V → ℝ}
    (hσ : ∀ i j, 0 ≤ σ i j) (i j : V) : 0 ≤ cash G v σ i j := by
  have he := excess_nonneg signed_phase (corr_bounds hv i j).1 (corr_bounds hv i j).2
  have hr : G.q j i ≤ 1 := by
    rw [← G.row j]
    exact Finset.single_le_sum (fun k _ => G.q0 j k) (Finset.mem_univ i)
  have hp := (race_bounds (G.q0 i j) (G.q0 j i) hr).1
  unfold cash W J θ δ ρ c
  have := hσ i j
  norm_num
  positivity

def lower (v : V → R) (m M : ℝ) : ℝ :=
  (1-c)*(α*(1+G.arc (corr v))+θ*G.arc (fun i j => excess signedMoment (corr v i j))+M)
    +c*(1+2*m)

variable {G} (P : Pauli V H) {ψ : H} {g v w u : V → R} {m M ε : ℝ} {y : V → ℝ}

/-- The two lower bounds for the same maximum-weight score matching enter
with weights 1-ρ and ρ. The multipliers f can be chosen after the SDP. -/
theorem gain_bound (hψ : ‖ψ‖ = 1) (hg : P.Gram ψ g) (loopless : ∀ i, G.q i i = 0)
    (spin : G.Spin g (P.z ψ) m) (D : G.Dual y w)
    (hu : ∀ i, ‖u i‖ = 1) (hzu : corr u = P.z ψ)
    (hv : ∀ i, ‖v i‖ = 1) (hgap : mean G.μ y - G.arc (corr v) ≤ ε)
    {σ f : V → V → ℝ} (hσ : ∀ i j, 0 ≤ σ i j)
    (hf : ∀ i j, 0 ≤ f i j * G.q i j + f j i * G.q j i)
    (hclock : G.arc (fun i j => race (G.q i j) (G.q j i)*σ i j) ≤ M)
    (hsing : G.arc (fun i j => σ i j*singlet (corr g i j) (P.z ψ i j)) ≤ M) :
    γ*G.energy g ≤ lower G v m M + (1-c)*α*ε + remainder G y v σ f/4 := by
  have h := comparison P hψ hg loopless spin D hu hzu (cash G v σ) (fun i j => S (σ i j)) f
    (cash_nonneg G hv hσ) hf
  have he : G.arc (cash G v σ) =
      J*(θ*G.arc (fun i j => excess signedMoment (corr v i j)) +
      (1-ρ)*G.arc (fun i j => race (G.q i j) (G.q j i)*σ i j)) := by
    unfold cash W
    simp only [mul_assoc,Graph.arc_mul,Graph.arc_add]
  have hs : G.arc (fun i j => S (σ i j)*singlet (corr g i j) (P.z ψ i j)) =
      (J*ρ)*G.arc (fun i j => σ i j*singlet (corr g i j) (P.z ψ i j)) := by
    simp only [S,mul_assoc,Graph.arc_mul]
  rw [he,hs] at h
  unfold lower remainder
  unfold J ρ at h
  unfold c α at h ⊢
  linarith only [h,hgap,hclock,hsing]

end QuantumXY.Refined
