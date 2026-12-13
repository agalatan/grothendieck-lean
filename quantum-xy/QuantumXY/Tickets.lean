import Mathlib.MeasureTheory.Integral.Bochner.SumMeasure
import Mathlib.Data.Nat.Log
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith

/-! Rounding a finite law to a table addressed by fair bits. Round every
discounted mass upwards. The discount pays for at most one extra word
per symbol. -/
noncomputable section
namespace QuantumXY.Dyadic
open MeasureTheory
open scoped ENNReal

abbrev Word (k : ℕ) := Fin (2^k)

def fair (k : ℕ) : Measure (Word k) :=
  (((2^k : ℕ) : ℝ≥0∞))⁻¹ • Measure.count

instance (k : ℕ) : IsProbabilityMeasure (fair k) where
  measure_univ := by
    have hu : Measure.count (Set.univ : Set (Word k)) = ((2^k : ℕ) : ℝ≥0∞) := by
      simpa only [Finset.coe_univ,Finset.card_univ,Fintype.card_fin] using
        Measure.count_apply_finset (Finset.univ : Finset (Word k))
    rw [fair,smul_apply,smul_eq_mul,hu,ENNReal.inv_mul_cancel (by positivity) (by finiteness)]

lemma fair_mass {k : ℕ} (s : Finset (Word k)) :
    (fair k).real (s : Set (Word k)) = (s.card:ℝ) / (2:ℝ)^k := by
  simp only [Measure.real,fair,smul_apply,smul_eq_mul,Measure.count_apply_finset,
    ENNReal.toReal_mul,ENNReal.toReal_inv,ENNReal.toReal_natCast,Nat.cast_pow,Nat.cast_ofNat,
    ENNReal.toReal_pow,ENNReal.toReal_ofNat]
  ring

variable {α : Type*} [Fintype α] [Nonempty α] [MeasurableSpace α] [MeasurableSingletonClass α]

def bits (α : Type*) [Fintype α] (K : ℕ) := Nat.log 2 (4 * K * Fintype.card α) + 1

omit [Nonempty α] in
lemma total (μ : Measure α) [IsProbabilityMeasure μ] : ∑ a, μ.real {a} = 1 := by
  have he := integral_fintype (μ := μ) (f := fun _ => (1:ℝ)) Integrable.of_finite
  simp only [smul_eq_mul,mul_one,integral_const,probReal_univ] at he
  exact he.symm

def request (K : ℕ) (u : α → ℕ) (a : α) := ⌈(1-1/(K:ℝ)) * u a⌉₊

def Covers (μ : Measure α) (K : ℕ) (u : α → ℕ) : Prop :=
  ∀ a, (2:ℝ)^bits α K * μ.real {a} ≤ u a ∧
    (u a:ℝ) ≤ (2:ℝ)^bits α K * μ.real {a} + 2

omit [MeasurableSpace α] [MeasurableSingletonClass α] in
lemma word_bounds (K : ℕ) (hK : 0 < K) :
    4*K*Fintype.card α < 2^bits α K ∧ 2^bits α K ≤ 8*K*Fintype.card α := by
  refine ⟨Nat.lt_pow_succ_log_self (by decide : 1 < 2) _,?_⟩
  rw [bits,pow_succ]
  have hc : 0 < Fintype.card α := Fintype.card_pos
  have h := Nat.pow_log_le_self 2 (by positivity : 4*K*Fintype.card α ≠ 0)
  linarith

omit [Nonempty α] [MeasurableSingletonClass α] in
theorem covers_exist (μ : Measure α) (K : ℕ) : ∃ u, Covers μ K u := by
  refine ⟨fun a => ⌈(2:ℝ)^bits α K * μ.real {a}⌉₊, fun a => ⟨Nat.le_ceil _,?_⟩⟩
  exact (Nat.ceil_lt_add_one (by positivity)).le.trans (by linarith)

theorem enough (μ : Measure α) [IsProbabilityMeasure μ] {K : ℕ} (hK : 0 < K)
    {u : α → ℕ} (hu : Covers μ K u) : ∑ a, request K u a ≤ 2^(bits α K) := by
  have hp : (1:ℝ) ≤ K := by exact_mod_cast hK
  have hq : 0 ≤ 1 - 1/(K:ℝ) := by rw [sub_nonneg]; exact div_le_one_of_le₀ hp (by linarith)
  have he : 4 * (K:ℝ) * (Fintype.card α : ℝ) ≤ (2:ℝ)^(bits α K) := by
    exact_mod_cast (word_bounds (α := α) K hK).1.le
  apply Nat.cast_le (α := ℝ) |>.mp
  rw [Nat.cast_sum,Nat.cast_pow,Nat.cast_ofNat]
  have hreq (a : α) : (request K u a : ℝ) ≤
      ((1-1/(K:ℝ)) * 2^bits α K) * μ.real {a} + 3 := by
    unfold request
    refine (Nat.ceil_lt_add_one (by positivity)).le.trans ?_
    have hl := mul_le_mul_of_nonneg_left (hu a).2 hq
    linarith only [hl,show 0 ≤ 1/(K:ℝ) by positivity]
  refine (Finset.sum_le_sum (fun a _ => hreq a)).trans ?_
  rw [Finset.sum_add_distrib,← Finset.mul_sum,total,mul_one,Finset.sum_const,
    Finset.card_univ,nsmul_eq_mul]
  field_simp
  nlinarith [show 0 ≤ (K:ℝ)*Fintype.card α by positivity]

private lemma allocate {k : ℕ} (n : α → ℕ) (hn : ∑ a, n a ≤ 2^k) :
    ∃ c : Word k → α, ∀ a, (n a : ℝ)/(2:ℝ)^k ≤ ((fair k).map c).real {a} := by
  classical
  have hcard : Fintype.card (Σ a, Fin (n a)) ≤ Fintype.card (Word k) := by simpa using hn
  obtain ⟨e⟩ := Function.Embedding.nonempty_of_card_le hcard
  let c : Word k → α := fun w =>
    if h : ∃ t, e t = w then (Classical.choose h).1 else Classical.arbitrary α
  have hc (t) : c (e t) = t.1 := by
    have h : ∃ s, e s = e t := ⟨t,rfl⟩
    rw [show c (e t) = (Classical.choose h).1 by simp only [c,dite_eq_left h]]
    exact congrArg Sigma.fst (e.injective (Classical.choose_spec h))
  refine ⟨c,fun a => ?_⟩
  let m : Fin (n a) ↪ Word k := ⟨fun i => e ⟨a,i⟩,fun i j h => by
    have he : (⟨a,i⟩ : Σ x, Fin (n x)) = ⟨a,j⟩ := e.injective h
    simpa using he⟩
  have hsub : (↑(Finset.univ.map m) : Set (Word k)) ⊆ c ⁻¹' {a} := by
    intro w hw
    obtain ⟨i,_,rfl⟩ := Finset.mem_map.mp hw
    exact hc ⟨a,i⟩
  rw [measureReal_def,Measure.map_apply (measurable_of_countable c) (measurableSet_singleton a)]
  refine le_trans ?_ (measureReal_mono (μ := fair k) hsub)
  rw [fair_mass,Finset.card_map,Finset.card_univ,Fintype.card_fin]

omit [Nonempty α] [MeasurableSingletonClass α] in
theorem any_assignment (μ : Measure α) {K : ℕ} (hK : 0 < K) {u : α → ℕ}
    (hu : Covers μ K u) (c : Word (bits α K) → α)
    (hc : ∀ a, (request K u a : ℝ)/(2:ℝ)^bits α K ≤ ((fair (bits α K)).map c).real {a}) :
    ∀ a, (1-1/(K:ℝ))*μ.real {a} ≤ ((fair (bits α K)).map c).real {a} := by
  have hp : (1:ℝ) ≤ K := by exact_mod_cast hK
  have hq : 0 ≤ 1 - 1/(K:ℝ) := by rw [sub_nonneg]; exact div_le_one_of_le₀ hp (by linarith)
  intro a
  refine le_trans ?_ (hc a)
  rw [le_div_iff₀ (by positivity),mul_assoc,mul_comm (μ.real {a})]
  exact (mul_le_mul_of_nonneg_left (hu a).1 hq).trans (Nat.le_ceil _)

/-- One-sided counts can be obtained from absolute approximations. The
ceilings need only be taken on the supplied rational numbers. -/
def estimate (t : α → ℚ) (a : α) : ℕ := ⌈t a + 1/2⌉₊

omit [Nonempty α] [MeasurableSingletonClass α] in
theorem covers_of_estimate (μ : Measure α) (K : ℕ) (t : α → ℚ)
    (ht : ∀ a, |(t a : ℝ) - 2^bits α K * μ.real {a}| ≤ 1/2) :
    Covers μ K (estimate t) := by
  intro a
  obtain ⟨hl,hu⟩ := abs_le.mp (ht a)
  have he : 0 ≤ (t a : ℝ) + 1/2 := by
    linarith only [hl,show 0 ≤ (2:ℝ)^bits α K * μ.real {a} by positivity]
  have hp : (0:ℚ) ≤ t a + 1/2 := by
    rw [← Rat.cast_le (K := ℝ)]
    push_cast
    exact he
  have hh : (t a:ℝ) + 1/2 ≤ estimate t a := by
    have h := (Rat.cast_le (K := ℝ)).mpr (Nat.le_ceil (t a + 1/2))
    push_cast at h
    exact h
  have hk : (estimate t a:ℝ) < (t a:ℝ) + 1/2 + 1 := by
    have h := (Rat.cast_lt (K := ℝ)).mpr (Nat.ceil_lt_add_one hp)
    push_cast at h
    exact h
  constructor <;> linarith

theorem from_counts (μ : Measure α) [IsProbabilityMeasure μ] {K : ℕ} (hK : 0 < K)
    {u : α → ℕ} (hu : Covers μ K u) :
    ∃ c : Word (bits α K) → α, ∀ a, (1-1/(K:ℝ))*μ.real {a} ≤
      ((fair (bits α K)).map c).real {a} := by
  obtain ⟨c,hc⟩ := allocate _ (enough μ hK hu)
  exact ⟨c,any_assignment μ hK hu c hc⟩

theorem table (μ : Measure α) [IsProbabilityMeasure μ] {K : ℕ} (hK : 0 < K) :
    ∃ c : Word (bits α K) → α, ∀ a, (1-1/(K:ℝ))*μ.real {a} ≤
      ((fair (bits α K)).map c).real {a} := by
  obtain ⟨u,hu⟩ := covers_exist μ K
  exact from_counts μ hK hu

end QuantumXY.Dyadic
