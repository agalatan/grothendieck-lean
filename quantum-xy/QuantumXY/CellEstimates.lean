import QuantumXY.FiniteLaw

/-! Computing ticket estimates from one-dimensional Gaussian interval probabilities.
The boundary of the grid and the overflow mass are treated exactly. -/
noncomputable section
namespace QuantumXY.Grid
open Gaussian MeasureTheory ProbabilityTheory Set Real

variable (K : ℕ)

def window : Set ℝ := {x | |x / √2| ≤ K}

def slice (i : Axis K) : Set ℝ := {x | x ∈ window K ∧ bin K (x / √2) = i}

def center : Cell K := (clamp K (K*K), clamp K (K*K))

/-- The last slice includes the upper boundary point. No null-set convention is needed. -/
theorem mem_slice (i : Axis K) (x : ℝ) :
    x ∈ slice K i ↔ x ∈ window K ∧
      (x / √2 + K) * K ∈ Ico (i.val : ℝ) (i.val + 1 : ℝ) := by
  refine and_congr_right fun hx => ?_
  obtain ⟨hl,hu⟩ := abs_le.mp (show |x / √2| ≤ K from hx)
  have ha : 0 ≤ (x / √2 + K) * K := mul_nonneg (by linarith) (by positivity)
  have hb : ⌊(x / √2 + K) * K⌋₊ ≤ 2*K*K :=
    Nat.floor_le_of_le (by push_cast; nlinarith)
  rw [Fin.ext_iff]
  simp only [bin, clamp, min_eq_left hb, Nat.floor_eq_iff ha, mem_Ico]

private lemma window_meas : MeasurableSet (window K) :=
  measurableSet_le (by fun_prop : Measurable (fun x : ℝ => |x / √2|)) measurable_const

private lemma cell_preimage (a : Cell K) :
    toC' ⁻¹' (encode K ⁻¹' {a}) = slice K a.1 ×ˢ slice K a.2 ∪
      (if center K = a then (window K ×ˢ window K)ᶜ else ∅) := by
  ext p
  have hr : (toC' p).re = p.1 / √2 := by simp [toC']
  have hi : (toC' p).im = p.2 / √2 := by simp [toC']
  change (if max |(toC' p).re| |(toC' p).im| ≤ K then
    (bin K (toC' p).re, bin K (toC' p).im) else center K) = a ↔ _
  simp only [hr,hi,max_le_iff]
  split_ifs <;> simp only [slice,window,mem_union,mem_prod,mem_ofPred_eq,mem_compl_iff,
    notMem_empty,or_false,Prod.ext_iff] <;> grind

/-- An exact formula for each quantized Gaussian mass, including overflow at zero. -/
theorem cell_mass (a : Cell K) :
    (gaussC.map (encode K)).real {a} =
      (gaussianReal 0 1).real (slice K a.1) * (gaussianReal 0 1).real (slice K a.2) +
      (if center K = a then 1 - (gaussianReal 0 1).real (window K) ^ 2 else 0) := by
  have hs := (encode_meas K) (measurableSet_singleton a)
  rw [map_measureReal_apply (encode_meas K) (measurableSet_singleton a),
    gaussC_eq_map_gauss2, map_measureReal_apply measurable_toC' hs, cell_preimage]
  have hw := (window_meas K).prod (window_meas K)
  have hd : Disjoint (slice K a.1 ×ˢ slice K a.2) (window K ×ˢ window K)ᶜ :=
    Set.disjoint_left.mpr fun _ h hn => hn ⟨h.1.1,h.2.1⟩
  unfold gauss2
  split
  · rw [measureReal_union hd hw.compl,probReal_compl_eq_one_sub hw,
      measureReal_prod_prod,measureReal_prod_prod,sq]
  · rw [union_empty,measureReal_prod_prod,add_zero]

private lemma product_error {x y u v ε : ℝ} (hx : x ∈ Icc (0:ℝ) 1) (hv : v ∈ Icc (0:ℝ) 1)
    (hu : |u-x| ≤ ε) (hw : |v-y| ≤ ε) : |u*v-x*y| ≤ 2*ε := by
  rw [show u*v-x*y = (u-x)*v+x*(v-y) by ring]
  refine (abs_add_le _ _).trans ?_
  rw [abs_mul,abs_mul,abs_of_nonneg hx.1,abs_of_nonneg hv.1,two_mul]
  exact add_le_add ((mul_le_of_le_one_right (abs_nonneg _) hv.2).trans hu)
    ((mul_le_of_le_one_left (abs_nonneg _) hx.2).trans hw)

private lemma combine_error {p q w z ε : ℝ} (hp : |p-q| ≤ 2*ε)
    (hw : |w*w-z*z| ≤ 2*ε) (b : Prop) [Decidable b] :
    |(p + if b then 1-w^2 else 0) - (q + if b then 1-z^2 else 0)| ≤ 4*ε := by
  have he : 0 ≤ 2*ε := (abs_nonneg _).trans hp
  split <;> rw [abs_le] <;> constructor <;>
    linarith only [(abs_le.mp hp).1,(abs_le.mp hp).2,(abs_le.mp hw).1,(abs_le.mp hw).2,he]

variable {K}

/-- The rational ticket input, computed entirely before the sampler runs. -/
def ticket (k : ℕ) (u : Axis K → ℚ) (w : ℚ) (a : Cell K) : ℚ :=
  2^k * (u a.1 * u a.2 + if center K = a then 1 - w^2 else 0)

private theorem ticket_bound (k : ℕ) (u : Axis K → ℚ) (w : ℚ)
    (hu : ∀ i, (u i:ℝ) ∈ Icc (0:ℝ) 1) (hw : (w:ℝ) ∈ Icc (0:ℝ) 1)
    (he : ∀ i, |(u i:ℝ) - (gaussianReal 0 1).real (slice K i)| ≤ 1/(8*2^k))
    (hf : |(w:ℝ) - (gaussianReal 0 1).real (window K)| ≤ 1/(8*2^k)) :
    ∀ a, |(ticket k u w a : ℝ) - 2^k * (gaussC.map (encode K)).real {a}| ≤ 1/2 := by
  intro a
  have hp := product_error ⟨measureReal_nonneg,measureReal_le_one⟩ (hu a.2) (he a.1) (he a.2)
  have hq := product_error ⟨measureReal_nonneg,measureReal_le_one⟩ hw hf hf
  unfold ticket
  rw [cell_mass]
  rw [Rat.cast_mul,Rat.cast_add,apply_ite (fun x : ℚ => (x : ℝ))]
  push_cast
  rw [← mul_sub,abs_mul,abs_of_pos (by positivity : 0 < (2:ℝ)^k)]
  have heq : (1/2:ℝ) = 2^k * (4 * (1/(8*2^k))) := by field_simp; ring
  rw [heq]
  apply mul_le_mul_of_nonneg_left _ (by positivity)
  exact combine_error hp hq (center K = a)

/-- The four one-dimensional errors at the central cell fit the half-ticket budget.
This has exactly the tolerance used by the rational-input theorem. -/
theorem ticket_error (V : Type*) [Fintype V] (u : Axis (size V) → ℚ) (w : ℚ)
    (hu : ∀ i, (u i:ℝ) ∈ Icc (0:ℝ) 1) (hw : (w:ℝ) ∈ Icc (0:ℝ) 1)
    (he : ∀ i, |(u i:ℝ) - (gaussianReal 0 1).real (slice (size V) i)| ≤ 1/(8*2^depth V))
    (hf : |(w:ℝ) - (gaussianReal 0 1).real (window (size V))| ≤ 1/(8*2^depth V)) :
    ∀ a, |(ticket (depth V) u w a : ℝ) - 2^depth V * (bins V).real {a}| ≤ 1/2 := by
  exact ticket_bound (depth V) u w hu hw he hf

end QuantumXY.Grid
