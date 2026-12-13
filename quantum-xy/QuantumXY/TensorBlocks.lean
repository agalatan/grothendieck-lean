import QuantumXY.Partition

/-! Local unit vectors and exact factorization of the full amplitude. -/
noncomputable section
namespace QuantumXY.Qubit
variable {V : Type*}

def localOne (z : V → ℂ) (i : V) (b : Bool) : ℂ :=
  (Real.sqrt 2 : ℂ)⁻¹ * (if b then z i else 1)

def localTwo (s : Shape V) (z : V → ℂ) (e : V × V) (b c : Bool) : ℂ :=
  ((if b = c then s.low e else s.high e : ℝ) : ℂ) *
    (localOne z e.1 b * localOne z e.2 c)

lemma local_one_sq {z : V → ℂ} (hz : ∀ i, ‖z i‖ = 1) (i : V) (b : Bool) :
    ‖localOne z i b‖^2 = (2:ℝ)⁻¹ := by
  have he : ‖if b then z i else 1‖ = 1 := by split <;> simp [hz]
  rw [localOne,norm_mul,he,mul_one,norm_inv,Complex.norm_real,Real.norm_eq_abs,
    abs_of_nonneg (Real.sqrt_nonneg _),inv_pow,Real.sq_sqrt (by norm_num : (0:ℝ) ≤ 2)]

lemma local_two_sq (s : Shape V) {z : V → ℂ} (hz : ∀ i, ‖z i‖ = 1)
    (e : V × V) (b c : Bool) :
    ‖localTwo s z e b c‖^2 = (if b = c then s.low e else s.high e)^2 / 4 := by
  rw [localTwo,norm_mul,norm_mul,mul_pow,mul_pow,local_one_sq hz,local_one_sq hz,
    Complex.norm_real,Real.norm_eq_abs,sq_abs]
  ring

variable [Fintype V] [DecidableEq V] {G : Graph V}

lemma local_prod (z : V → ℂ) (x : V → Bool) :
    (∏ i, localOne z i (x i)) =
      ((Real.sqrt (Fintype.card (V → Bool) : ℝ) : ℂ))⁻¹ * azimuth z x := by
  have he : Real.sqrt (Fintype.card (V → Bool) : ℝ) = Real.sqrt 2 ^ Fintype.card V := by
    apply (Real.sqrt_eq_iff_eq_sq (by positivity) (by positivity)).mpr
    rw [Fintype.card_fun,Fintype.card_bool,Nat.cast_pow,Nat.cast_ofNat,
      ← pow_mul,mul_comm (Fintype.card V),pow_mul,Real.sq_sqrt (by norm_num : (0:ℝ) ≤ 2)]
  simp only [localOne,Finset.prod_mul_distrib,Finset.prod_const,Finset.card_univ,
    inv_pow,he,Complex.ofReal_pow,azimuth]

theorem Shape.blocks (s : Shape V) (m : Matching G) (loopless : ∀ i, G.q i i = 0)
    {z : V → ℂ} (hz : ∀ i, ‖z i‖ = 1) : BlockProduct (s.state m z) := by
  refine ⟨m.edges,localOne z,localTwo s z,sep m loopless,?_,?_,?_⟩
  · intro i _
    rw [local_one_sq hz,local_one_sq hz]
    norm_num
  · intro e _
    simp only [local_two_sq s hz]
    norm_num
    linarith only [s.unit e]
  intro x
  have hp := split_prod (fun i => localOne z i (x i)) (sep m loopless)
  rw [local_prod] at hp
  change (Real.sqrt (Fintype.card (V → Bool) : ℝ))⁻¹ • (s.amp m.edges x • azimuth z x) = _
  rw [Complex.real_smul,Complex.real_smul,Complex.ofReal_inv,
    mul_left_comm, hp, Shape.amp, Complex.ofReal_prod]
  simp only [localTwo,Shape.fac,Finset.prod_mul_distrib]
  ring

theorem zero_blocks :
    BlockProduct (EuclideanSpace.single (fun _ : V => false) (1 : ℂ)) := by
  refine ⟨∅,fun _ b => if b then 0 else 1,fun _ _ _ => 0,by simp [Separated],
    fun _ _ => by norm_num,by simp,?_⟩
  intro x
  by_cases he : x = fun _ => false
  · subst x
    simp [EuclideanSpace.single]
  have hx : ∃ i, x i ≠ false := by simpa [funext_iff] using he
  obtain ⟨i,hi⟩ := hx
  have h : x i = true := by simpa using hi
  rw [EuclideanSpace.single,PiLp.single_apply,ite_eq_right he]
  rw [show singles (∅ : Finset (V × V)) = Finset.univ by simp [singles],Finset.prod_empty,mul_one]
  exact (Finset.prod_eq_zero (Finset.mem_univ i) (by simp [h])).symm

end QuantumXY.Qubit
