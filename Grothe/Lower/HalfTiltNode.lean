import Grothe.Lower.Cert.Row04
import Grothe.LowerAnalytic.HalfTiltSteinData
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# Fixed-radius Stein prices for the fourth Gaussian row

At each radius we use the sharp first absolute moment of a normalized
remote cubic. A polynomial and a weighted Stein cut cover each interval
of the fourth moment parameter. No new bounds on the potential at its
mesh points are required.

Agent-ID: codex-c71e, #1309. Schur discount and zero trial by codex-4db8, #1245 and #1373.
-/

set_option warningAsError true

open MeasureTheory

namespace Grothe.Lower

/-- Subtract the cost of completing the square in the three coupling coefficients. -/
def Row.discounted (r : Row) (d : ℚ) : Sym3 :=
  ⟨r.E.m11 - r.b1 ^ 2 / d, r.E.m12 - r.b1 * r.b2 / d, r.E.m13 - r.b1 * r.b3 / d,
   r.E.m22 - r.b2 ^ 2 / d, r.E.m23 - r.b2 * r.b3 / d, r.E.m33 - r.b3 ^ 2 / d⟩

namespace TiltPrice

def discount : ℚ := 12678 / 100000

def meanCap : ℚ := 886226926 / 1000000000

/-- Common first moment bound for the Stein and radial trials. -/
theorem sqrt_pi_div_two_le_meanCap : Real.sqrt Real.pi / 2 ≤ (meanCap : ℝ) := by
  rw [div_le_iff₀ (by norm_num)]
  apply le_of_sq_le_sq _ (by norm_num [meanCap])
  rw [Real.sq_sqrt Real.pi_pos.le]
  norm_num [meanCap]
  linarith only [Real.pi_lt_d20]

theorem discounted_psd : (row04.discounted discount).psdOK = true := by
  decide +kernel

private structure Cell where
  lo : ℚ
  hi : ℚ
  mesh : List ℚ
  z : List ℚ
  test : SNode

private def decode (a : TiltPrice) (s : String) : Cell :=
  match s.splitOn "|" with
  | [lo, hi, p, mesh, z, w] =>
    ⟨parseQ lo, parseQ hi, parseQs mesh, parseQs z, ⟨a.radius, parseMPoly p, [(parseQ w, 0)]⟩⟩
  | _ => ⟨0, 0, [], [], ⟨0, ⟨0, 0, 0, 0, 0⟩, []⟩⟩

/-- Charge the linear monomial at the sharp bound, with zero linear
coefficient left for the general moment estimate. -/
private def priced (p : MPoly) : MPoly :=
  { p with a0 := p.a0 + meanCap * p.a1, a1 := 0 }

private def check (a : TiltPrice) (c : Cell) : Bool :=
  let p := priced c.test.y
  decide (0 ≤ c.lo ∧ c.test.sigma = a.radius ∧
    max (p.Jq 0 1 c.lo) (p.Jq 0 1 c.hi) + discount * a.radius ^ 2 ≤ a.intercept) &&
  meshOK 0 c.mesh &&
  checkNode row04.nodeList row04.smax c.mesh ([c.z].map (cutPolys c.mesh)) c.test

private def valid (a : TiltPrice) : Bool :=
  let cells := a.records.map (decode a)
  chainTo Cell.lo Cell.hi 0 xMax cells && cells.all (check a)

/-- The nonzero trials and the zero trial use the same parsed list of nodes. -/
theorem nodes_checked : (∀ a : TiltPrice, valid a = true) ∧
    (0, 610637245059/500000000000) ∈ row04.nodeList := by
  native_decide

variable {Ω : Type} [MeasurableSpace Ω] {μ : Measure Ω} [IsProbabilityMeasure μ]
  {U : Ω → ℝ} {x : ℝ} {Ψ : ℝ → ℝ}

/-- The sharp first-moment inequality supplies a second cut in addition
to the Stein cut. Its coefficient must be nonnegative. -/
private theorem sharp_node (hM : Moments μ U x) (hS : SteinCut μ U)
    (hm : ∫ ω, √(U ω) ∂μ ≤ meanCap)
    (hc : CapsHold Ψ row04.nodeList row04.smax)
    (c : Cell) (hmesh : meshOK 0 c.mesh = true)
    (ht : checkNode row04.nodeList row04.smax c.mesh ([c.z].map (cutPolys c.mesh)) c.test = true) :
    TB μ U Ψ c.test.sigma ((priced c.test.y).J 0 1 x) ∧ 0 < c.test.sigma ∧ 0 ≤ c.test.y.a6 := by
  obtain ⟨hfact, h1, h6, hcs, hs⟩ := node_sound hc c.mesh [c.z] c.test ht
  let G := cutSum c.mesh (nodeCutList [c.z] c.test)
  obtain ⟨hi, hg⟩ := cutSum_integral μ hS c.mesh hmesh _ hcs
  let b : ℝ := c.test.y.a1
  have hb : 0 ≤ b := Rat.cast_nonneg.mpr h1
  have ha : Integrable (fun ω => (meanCap : ℝ) - √(U ω)) μ :=
    (integrable_const (μ := μ) (meanCap : ℝ)).sub hM.ih
  refine ⟨TB.of_cut hM (priced c.test.y) le_rfl h6 c.test.sigma
    (fun s => G s + b * ((meanCap : ℝ) - s)) (hi.add (ha.const_mul b)) ?_ ?_, hs, h6⟩
  · unfold G
    rw [integral_add hi (ha.const_mul b), integral_const_mul, integral_sub (integrable_const _) hM.ih,
      integral_const, probReal_univ, one_smul]
    exact add_nonneg hg (mul_nonneg hb (sub_nonneg.mpr hm))
  · intro s hs'
    have h := hfact s hs'
    simp only [G, priced, b, MPoly.list, List.map_cons, List.map_nil, evalL,
      Rat.cast_add, Rat.cast_mul, Rat.cast_zero] at h ⊢
    linarith only [h]

/-- Every checked scale gives a bound for the integrated potential.
The analytic coupling will consume the reserved Schur discount. -/
theorem node (a : TiltPrice) (hM : Moments μ U x) (hS : SteinCut μ U)
    (hm : ∫ ω, √(U ω) ∂μ ≤ meanCap)
    (hc : CapsHold Ψ row04.nodeList row04.smax) :
    0 < (a.radius : ℝ) ∧
    TB μ U Ψ a.radius ((a.intercept : ℝ) - discount * (a.radius : ℝ) ^ 2) := by
  have hvalid := nodes_checked.1 a
  simp only [valid, Bool.and_eq_true] at hvalid
  obtain ⟨hchain, hall⟩ := hvalid
  obtain ⟨c, hmem, hl, hu⟩ := chainTo_sound Cell.lo Cell.hi _ _ _ hchain x
    (by simpa using hM.x0) hM.x1
  have h := List.all_eq_true.mp hall c hmem
  simp only [check, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨h0, heq, hprice⟩, hmesh⟩, ht⟩ := h
  obtain ⟨hb, hs, h6⟩ := sharp_node hM hS hm hc c hmesh ht
  rw [heq] at hb hs
  refine ⟨Rat.cast_pos.mpr hs, hb.mono ?_⟩
  refine ((priced c.test.y).J_endpoint 0 1 x c.lo c.hi h6 h0 hl hu).trans ?_
  have hi := Rat.cast_le (K := ℝ) |>.mpr hprice
  simp only [Rat.cast_add, Rat.cast_mul, Rat.cast_pow] at hi
  simp [MPoly.Jq_cast] at hi
  exact le_sub_iff_add_le.mpr hi

end TiltPrice
end Grothe.Lower
