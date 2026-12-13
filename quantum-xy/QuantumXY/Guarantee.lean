import QuantumXY.Budgets

/-! The two candidate energies, the ideal estimate and its finite-precision version. -/
noncomputable section
namespace QuantumXY.Graph
variable {V H : Type*} [Fintype V] [NormedAddCommGroup H] [InnerProductSpace ℝ H]

def planar (G : Graph V) (F : ℝ → ℝ) (v : V → H) : ℝ :=
  G.arc fun i j => 1 + F (corr v i j)

def energy (G : Graph V) (g : V → H) : ℝ := 1 + 2 * G.arc (corr g)

/-- Lower bound on the planar state improved on disjoint pairs. -/
def enhanced (G : Graph V) (F : ℝ → ℝ) (v : V → H) : ℝ :=
  G.planar F v - (1-keep)*G.arc (fun i j => excess F (corr v i j)) + G.arc (G.improvement v)

def mixture (G : Graph V) (F : ℝ → ℝ) (v : V → H) (m : ℝ) : ℝ :=
  (1-c) * G.enhanced F v + c * (1+2*m)

lemma planar_eq (G : Graph V) (F : ℝ → ℝ) (v : V → H) :
    G.planar F v = α*(1+G.arc (corr v)) + G.arc (fun i j => excess F (corr v i j)) := by
  unfold planar excess
  rw [arc_sub, arc_mul, arc_add _ (fun _ _ => 1) (corr v), arc_const]
  ring

variable {G : Graph V} {g v w : V → H} {z : V → V → ℝ} {m : ℝ} {y : V → ℝ} {F : ℝ → ℝ}

set_option maxHeartbeats 600000 in
/-- Loss for an arbitrary feasible SDP solution with additive objective gap ε. -/
theorem Spin.approximation (S : G.Spin g z m) (D : G.Dual y w)
    (hf : Phase F) (hv : ∀ i, ‖v i‖ = 1) {ε : ℝ} (hgap : mean G.μ y - G.arc (corr v) ≤ ε) :
    γ*G.energy g ≤ G.mixture F v m + (1-c)*α*ε + 30000*Real.sqrt (2*ε) := by
  have h₁ := S.vertices D
  have h₂ := S.edges D hf hv
  have h₃ := S.matching
  have h₄ := D.stability hv hgap
  unfold mixture enhanced energy
  rw [planar_eq]
  unfold c at h₁ h₂ ⊢
  unfold α at h₁ ⊢
  linarith only [h₁, h₂, h₃, h₄, hgap]

/-- At the exact optimum the fixed mixture achieves 0.72101. -/
theorem Spin.ideal (S : G.Spin g z m) (D : G.Dual y w) (hf : Phase F) :
    72101 / 100000 * G.energy g ≤ G.mixture F w m := by
  have h := S.approximation D hf D.unit (show mean G.μ y - G.arc (corr w) ≤ 0 by
    rw [D.value, sub_self])
  simpa only [γ, mul_zero, Real.sqrt_zero, add_zero] using h

/-- The maximum of the two lower bounds dominates their mixture. -/
theorem better (G : Graph V) (F : ℝ → ℝ) (v : V → H) (m : ℝ) :
    G.mixture F v m ≤ max (G.enhanced F v) (1+2*m) := by
  unfold mixture c
  linarith only [le_max_left (G.enhanced F v) (1+2*m), le_max_right (G.enhanced F v) (1+2*m)]

/-- The arithmetic budget includes 10⁻⁶ of further additive sampling error. -/
theorem Spin.finite_precision (S : G.Spin g z m) (D : G.Dual y w)
    (hf : Phase F) (hv : ∀ i, ‖v i‖ = 1)
    (hgap : mean G.μ y - G.arc (corr v) ≤ 1 / 10^22) (hopt : 1 ≤ G.energy g)
    {out : ℝ} (hsample : G.mixture F v m - 1 / 10^6 ≤ out) :
    7210 / 10000 * G.energy g ≤ out := by
  have h := S.approximation D hf hv hgap
  have hs : Real.sqrt (2*(1 / 10^22)) ≤ 3 / (2*10^11) :=
    Real.sqrt_le_iff.mpr ⟨by norm_num, by norm_num⟩
  unfold γ c α at h
  linarith only [h, hs, hsample, hopt]

end QuantumXY.Graph
