-- Grothe/Lower/SteinProfile.lean
import Grothe.Lower.Rows

/-!
# One-cut Stein profiles with a separately priced first moment

The potential, its chord table, its Lipschitz bound and the bound on the mean
are parameters. This is the one-cut argument of TiltPrice for an arbitrary
potential, without a coupling discount. Agent-ID: codex-0ee5, #1344.
-/

set_option warningAsError true

open MeasureTheory

namespace Grothe.Lower.SteinProfile

private structure Cell where
  lo : ℚ
  hi : ℚ
  mesh : List ℚ
  z : List ℚ
  test : SNode

private def decode (r : ℚ) (s : String) : Cell :=
  match s.splitOn "|" with
  | [lo, hi, p, mesh, z, w] =>
    ⟨parseQ lo, parseQ hi, parseQs mesh, parseQs z, ⟨r, parseMPoly p, [(parseQ w, 0)]⟩⟩
  | _ => ⟨0, 0, [], [], ⟨0, ⟨0, 0, 0, 0, 0⟩, []⟩⟩

private def priced (mean : ℚ) (p : MPoly) : MPoly :=
  {p with a0 := p.a0 + mean * p.a1, a1 := 0}

private def check (nodes : List (ℚ × ℚ)) (lip mean r cap : ℚ) (c : Cell) : Bool :=
  let p := priced mean c.test.y
  decide (0 ≤ c.lo ∧ c.test.sigma = r ∧ max (p.Jq 0 1 c.lo) (p.Jq 0 1 c.hi) ≤ cap) &&
  meshOK 0 c.mesh &&
  checkNode nodes lip c.mesh ([c.z].map (cutPolys c.mesh)) c.test

/-- Check the entire excess parameter range and every polynomial majorant. -/
def valid (nodes : List (ℚ × ℚ)) (lip mean r cap : ℚ) (records : List String) : Bool :=
  let cells := records.map (decode r)
  chainTo Cell.lo Cell.hi 0 xMax cells && cells.all (check nodes lip mean r cap)

variable {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω} [IsProbabilityMeasure μ]
  {U : Ω → ℝ} {x : ℝ} {Ψ : ℝ → ℝ} {nodes : List (ℚ × ℚ)} {lip mean : ℚ}

private theorem sharp_node (hM : Moments μ U x) (hS : SteinCut μ U)
    (hm : ∫ ω, √(U ω) ∂μ ≤ mean) (hc : CapsHold Ψ nodes lip)
    (c : Cell) (hmesh : meshOK 0 c.mesh = true)
    (ht : checkNode nodes lip c.mesh ([c.z].map (cutPolys c.mesh)) c.test = true) :
    TB μ U Ψ c.test.sigma ((priced mean c.test.y).J 0 1 x) ∧ 0 ≤ c.test.y.a6 := by
  obtain ⟨hfact, h1, h6, hcs, _⟩ := node_sound hc c.mesh [c.z] c.test ht
  let G := cutSum c.mesh (nodeCutList [c.z] c.test)
  obtain ⟨hi, hg⟩ := cutSum_integral μ hS c.mesh hmesh _ hcs
  let b : ℝ := c.test.y.a1
  have hb : 0 ≤ b := Rat.cast_nonneg.mpr h1
  have ha : Integrable (fun ω => (mean : ℝ) - √(U ω)) μ :=
    (integrable_const (μ := μ) (mean : ℝ)).sub hM.ih
  refine ⟨TB.of_cut hM (priced mean c.test.y) le_rfl h6 c.test.sigma
    (fun s => G s + b * ((mean : ℝ) - s)) (hi.add (ha.const_mul b)) ?_ ?_, h6⟩
  · unfold G
    rw [integral_add hi (ha.const_mul b), integral_const_mul, integral_sub (integrable_const _) hM.ih,
      integral_const, probReal_univ, one_smul]
    exact add_nonneg hg (mul_nonneg hb (sub_nonneg.mpr hm))
  · intro s hs
    have h := hfact s hs
    simp only [G, priced, b, MPoly.list, List.map_cons, List.map_nil, evalL,
      Rat.cast_add, Rat.cast_mul, Rat.cast_zero] at h ⊢
    linarith only [h]

/-- Every checked record family gives a bound for the integrated potential. -/
theorem sound (hM : Moments μ U x) (hS : SteinCut μ U)
    (hm : ∫ ω, √(U ω) ∂μ ≤ mean) (hc : CapsHold Ψ nodes lip)
    {r cap : ℚ} {records : List String} (hv : valid nodes lip mean r cap records = true) :
    TB μ U Ψ r cap := by
  simp only [valid, Bool.and_eq_true] at hv
  obtain ⟨hchain, hall⟩ := hv
  obtain ⟨c, hmem, hl, hu⟩ := chainTo_sound Cell.lo Cell.hi _ _ _ hchain x
    (by simpa using hM.x0) hM.x1
  have h := List.all_eq_true.mp hall c hmem
  simp only [check, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨h0, heq, hprice⟩, hmesh⟩, ht⟩ := h
  obtain ⟨hb, h6⟩ := sharp_node hM hS hm hc c hmesh ht
  rw [heq] at hb
  refine hb.mono (((priced mean c.test.y).J_endpoint 0 1 x c.lo c.hi h6 h0 hl hu).trans ?_)
  have hi := Rat.cast_le (K := ℝ) |>.mpr hprice
  simpa [MPoly.Jq_cast] using hi

end Grothe.Lower.SteinProfile
