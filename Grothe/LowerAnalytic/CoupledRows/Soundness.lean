import Grothe.Lower.SparseSteinEnvelope
import Grothe.LowerAnalytic.SparseSteinWitness
import Grothe.LowerAnalytic.SparseSteinCover
import Grothe.LowerAnalytic.CoupledSteinGrid
import Grothe.LowerAnalytic.RowGaussian
import Grothe.LowerAnalytic.WeightedSchurRows
import Grothe.LowerAnalytic.AntiRows.Row09
import Grothe.LowerAnalytic.ThirdChaosBridge
import Mathlib.Analysis.Real.Pi.Bounds

set_option warningAsError true

/-! # Soundness of coupled non-adjacent Stein row pairs with affine Rice energy pricing

Rows `0.83` (`row07`) and `0.845` (`row09`) on `[2133/2560, 27/32]`, and rows `0.845` (`row09`)
and `0.885` (`row13`) on `[27/32, 8862269255/10^10]`, share the circular cubic `(A, B)`, its
fourth excess `s ∈ [0, 42]`, its physical scale `τ`, and the three-variable Gaussian gate.
Dilating verified ordinary `SNode` polynomials from `RowData07`, `RowData09`, and `RowData13`
via `SparseStein.Plan` supplies synchronized expectation chords across the nineteen fourth-excess
slabs with zero new `native_decide` facts.

Agent-ID: gemini-41f5
-/

open MeasureTheory MvPolynomial Grothe.Lower
open Grothe.Lower.SharedGate (baseline surplus)
open Grothe.Lower.SharedGate.WeightedSchur (Gate Pos det form gain mix mix_pos ofRow pos_of_row
  price price_mix_ge real_reserve twoWeights weighted_surplus)
open scoped BigOperators

namespace Grothe.LowerAnalytic.CoupledRows

/-- Rational upper bound on `π` to 20 decimal places. -/
def piHi : ℚ := 314159265358979323847 / 10 ^ 20

/-- Rational lower bound on `√π / 2` to 10 decimal places. -/
def muLo : ℚ := 8862269254 / 10 ^ 10

/-- Rational strict upper bound on `√π / 2` to 10 decimal places. -/
def muHi : ℚ := 8862269255 / 10 ^ 10

/-- Lower handoff amplitude where coupled `(row07, row09)` takes over from `riceCells`. -/
def cutLow : ℚ := 2133 / 2560

theorem pi_le_piHi : Real.pi ≤ (piHi : ℝ) := by
  norm_num [piHi]
  linarith [Real.pi_lt_d20]

theorem muLo_le_half_sqrt_pi : (muLo : ℝ) ≤ Real.sqrt Real.pi / 2 := by
  have hm : 2 * (muLo : ℝ) ≤ Real.sqrt Real.pi := by
    apply (Real.le_sqrt (by norm_num [muLo]) Real.pi_nonneg).mpr
    norm_num [muLo]
    linarith [Real.pi_gt_d20]
  linarith

theorem half_sqrt_pi_lt_muHi : Real.sqrt Real.pi / 2 < (muHi : ℝ) := by
  by_contra! h
  have h2 : 2 * (muHi : ℝ) ≤ Real.sqrt Real.pi := by linarith
  have hsq : (2 * (muHi : ℝ)) ^ 2 ≤ (Real.sqrt Real.pi) ^ 2 :=
    (sq_le_sq₀ (by norm_num [muHi]) (by positivity)).mpr h2
  rw [Real.sq_sqrt Real.pi_nonneg] at hsq
  norm_num [muHi] at hsq
  linarith [Real.pi_lt_d20]

/-- Every physical pair satisfies `t ≤ √π / 2 < muHi` from `physicalScale.quadratic`. -/
theorem t_lt_muHi_of_physicalScale {t τ : ℝ} (hphys : physicalScale t τ) :
    t < (muHi : ℝ) := by
  have hq := physicalScale.quadratic hphys
  have hsub : 0 ≤ Real.sqrt Real.pi / 2 - t :=
    nonneg_of_mul_nonneg_right ((sq_nonneg τ).trans hq) (by positivity)
  linarith [half_sqrt_pi_lt_muHi]

/-- Rationalized affine Rice upper bound on `τ ^ 2` at tangent parameter `j` and amplitude `t`. -/
def tauSqLin (j t : ℚ) : ℚ :=
  (piHi / 2) * (1 + j ^ 2 / 6) * (1 - (2 * j - j ^ 2) / 6) -
    2 * muLo * (1 - (2 * j - j ^ 2) / 6) * t

/-- Real evaluation of `tauSqLin j` on `ℝ`. -/
noncomputable def tauSqLinR (j : ℚ) (t : ℝ) : ℝ :=
  ((piHi / 2) * (1 + j ^ 2 / 6) * (1 - (2 * j - j ^ 2) / 6) : ℝ) -
    (2 * muLo * (1 - (2 * j - j ^ 2) / 6) : ℝ) * t

theorem tauSqLinR_rat (j q : ℚ) : tauSqLinR j (q : ℝ) = (tauSqLin j q : ℝ) := by
  unfold tauSqLinR tauSqLin
  push_cast
  ring

theorem tauSqLinR_affine (j l h : ℚ) (x : ℝ) :
    tauSqLinR j ((1 - x) * (l : ℝ) + x * (h : ℝ)) =
      (1 - x) * (tauSqLin j l : ℝ) + x * (tauSqLin j h : ℝ) := by
  unfold tauSqLinR tauSqLin
  push_cast
  ring

theorem tau_sq_le_tauSqLinR {j : ℚ} (hj0 : 0 ≤ j) (hj1 : j ≤ 1 / 2) {t τ : ℝ}
    (ht0 : 0 ≤ t) (hphys : physicalScale t τ) :
    τ ^ 2 ≤ tauSqLinR j t := by
  have hj0R : (0 : ℝ) ≤ j := Rat.cast_nonneg.mpr hj0
  have hj1R : (j : ℝ) ≤ 1 / 2 := by
    have h : (j : ℝ) ≤ ((1 / 2 : ℚ) : ℝ) := Rat.cast_le.mpr hj1
    norm_num at h
    exact h
  let Aj : ℝ := 1 + (j : ℝ) ^ 2 / 6
  let Cj : ℝ := 1 - (2 * (j : ℝ) - (j : ℝ) ^ 2) / 6
  have hAj : 0 ≤ Aj := by dsimp [Aj]; positivity
  have hCj : 0 ≤ Cj := by dsimp [Cj]; nlinarith
  have hp := hphys.2 (j : ℝ)
  change τ ^ 2 ≤ 2 * ((Real.sqrt Real.pi / 2) * Cj) * ((Real.sqrt Real.pi / 2) * Aj - t) at hp
  have hexp : 2 * ((Real.sqrt Real.pi / 2) * Cj) * ((Real.sqrt Real.pi / 2) * Aj - t) =
      Real.pi / 2 * (Aj * Cj) - 2 * (Real.sqrt Real.pi / 2) * (Cj * t) := by
    calc 2 * ((Real.sqrt Real.pi / 2) * Cj) * ((Real.sqrt Real.pi / 2) * Aj - t)
        = (Real.sqrt Real.pi ^ 2) / 2 * (Aj * Cj) -
            2 * (Real.sqrt Real.pi / 2) * (Cj * t) := by ring
      _ = Real.pi / 2 * (Aj * Cj) - 2 * (Real.sqrt Real.pi / 2) * (Cj * t) := by
            rw [Real.sq_sqrt Real.pi_nonneg]
  rw [hexp] at hp
  have hpiTerm : Real.pi / 2 * (Aj * Cj) ≤ (piHi : ℝ) / 2 * (Aj * Cj) :=
    mul_le_mul_of_nonneg_right (by linarith [pi_le_piHi]) (mul_nonneg hAj hCj)
  have hmuTerm : 2 * (muLo : ℝ) * (Cj * t) ≤ 2 * (Real.sqrt Real.pi / 2) * (Cj * t) :=
    mul_le_mul_of_nonneg_right (by linarith [muLo_le_half_sqrt_pi]) (mul_nonneg hCj ht0)
  have hrhs : tauSqLinR j t = (piHi : ℝ) / 2 * (Aj * Cj) - 2 * (muLo : ℝ) * (Cj * t) := by
    unfold tauSqLinR
    dsimp [Aj, Cj]
    ring
  rw [hrhs]
  linarith only [hp, hpiTerm, hmuTerm]

theorem scale_le_stop_of_checked {j l stop : ℚ} (hj0 : 0 ≤ j) (hj1 : j ≤ 1 / 2)
    (hl0 : 0 ≤ l) (hstop0 : 0 ≤ stop)
    (hcut : max 0 (tauSqLin j l) * row08.delta ^ 2 ≤ stop ^ 2)
    {t τ : ℝ} (hlt : (l : ℝ) ≤ t) (hτ0 : 0 ≤ τ) (hphys : physicalScale t τ) :
    (row08.delta : ℝ) * τ ≤ (stop : ℝ) := by
  have hd : (0 : ℝ) < row08.delta := Rat.cast_pos.mpr (by decide +kernel)
  have ht0 : 0 ≤ t := (Rat.cast_nonneg.mpr hl0).trans hlt
  have hlin := tau_sq_le_tauSqLinR hj0 hj1 ht0 hphys
  have hj1R : (j : ℝ) ≤ 1 / 2 := by
    have h : (j : ℝ) ≤ ((1 / 2 : ℚ) : ℝ) := Rat.cast_le.mpr hj1
    norm_num at h
    exact h
  have hj0R : (0 : ℝ) ≤ j := Rat.cast_nonneg.mpr hj0
  have hCj : 0 ≤ 1 - (2 * (j : ℝ) - (j : ℝ) ^ 2) / 6 := by nlinarith [hj0R]
  have hslope : 0 ≤ (2 * muLo * (1 - (2 * j - j ^ 2) / 6) : ℝ) := by
    have hm : (0 : ℝ) ≤ muLo := by norm_num [muLo]
    exact mul_nonneg (mul_nonneg (by norm_num : (0 : ℝ) ≤ 2) hm) hCj
  have hmono : tauSqLinR j t ≤ (tauSqLin j l : ℝ) := by
    rw [← tauSqLinR_rat]
    unfold tauSqLinR
    linarith [mul_le_mul_of_nonneg_left hlt hslope]
  have hmax : τ ^ 2 ≤ max 0 (tauSqLin j l : ℝ) :=
    le_max_of_le_right (hlin.trans hmono)
  have hcutR : max 0 (tauSqLin j l : ℝ) * (row08.delta : ℝ) ^ 2 ≤ (stop : ℝ) ^ 2 := by
    have h := (Rat.cast_le (K := ℝ)).mpr hcut
    simpa only [Rat.cast_mul, Rat.cast_pow, Rat.cast_max, Rat.cast_zero] using h
  have hmul := (mul_le_mul_of_nonneg_right hmax (sq_nonneg (row08.delta : ℝ))).trans hcutR
  apply (sq_le_sq₀ (mul_nonneg hd.le hτ0) (Rat.cast_nonneg.mpr hstop0)).mp
  nlinarith only [hmul]

/-! ### Generic two-row Schur gain and concavity -/

noncomputable def pairGainGen (rL rR : Row) (θ : ℝ) : ℝ :=
  gain (twoWeights θ) ![rL, rR]

private def blendRowQ (rL rR : Row) (θ : ℚ) (f : Row → ℚ) : ℚ :=
  (1 - θ) * f rL + θ * f rR

def pairGainGenQ (rL rR : Row) (θ : ℚ) : ℚ :=
  let n := blendRowQ rL rR θ (fun r ↦ r.N.m11 + 2 * r.g1)
  let x := blendRowQ rL rR θ (fun r ↦ r.N.m12 + r.g2)
  let y := blendRowQ rL rR θ (fun r ↦ r.N.m13 + r.g3)
  let a := blendRowQ rL rR θ (fun r ↦ r.N.m22)
  let b := blendRowQ rL rR θ (fun r ↦ r.N.m23)
  let c := blendRowQ rL rR θ (fun r ↦ r.N.m33)
  n - (c * x ^ 2 - 2 * b * x * y + a * y ^ 2) / (a * c - b ^ 2) - blendRowQ rL rR θ baseline

theorem pairGainGen_rat (rL rR : Row) (θ : ℚ) :
    pairGainGen rL rR (θ : ℝ) = (pairGainGenQ rL rR θ : ℝ) := by
  simp [pairGainGen, pairGainGenQ, blendRowQ, gain, price, det, mix, Fin.sum_univ_two,
    twoWeights, ofRow]

private lemma gate_ext {g₁ g₂ : Gate}
    (hn : g₁.n = g₂.n) (hx : g₁.x = g₂.x) (hy : g₁.y = g₂.y)
    (ha : g₁.a = g₂.a) (hb : g₁.b = g₂.b) (hc : g₁.c = g₂.c) : g₁ = g₂ := by
  cases g₁; cases g₂
  simp only [Gate.mk.injEq]
  exact ⟨hn, hx, hy, ha, hb, hc⟩

/-- Concavity of `pairGainGen rL rR` on `[0, 1]` for any two gate-admissible rows. -/
theorem pairGainGen_concave {rL rR : Row} (hL : gateOK rL.N = true) (hR : gateOK rR.N = true)
    {w z x : ℝ} (hw0 : 0 ≤ w) (hw1 : w ≤ 1) (hz0 : 0 ≤ z) (hz1 : z ≤ 1)
    (hx0 : 0 ≤ x) (hx1 : x ≤ 1) :
    let θ := (1 - x) * w + x * z
    (1 - x) * pairGainGen rL rR w + x * pairGainGen rL rR z ≤ pairGainGen rL rR θ := by
  dsimp only
  let rs : Fin 2 → Row := ![rL, rR]
  let gs : Fin 2 → Gate := fun i ↦ ofRow (rs i)
  have hgs : ∀ i, Pos (gs i) := by
    intro i; fin_cases i
    · exact pos_of_row rL hL
    · exact pos_of_row rR hR
  have hwPos : Pos (mix (twoWeights w) gs) := by
    refine mix_pos (twoWeights w) gs (fun i ↦ ?_) (by simp [twoWeights, Fin.sum_univ_two]) hgs
    fin_cases i
    · exact sub_nonneg.mpr hw1
    · exact hw0
  have hzPos : Pos (mix (twoWeights z) gs) := by
    refine mix_pos (twoWeights z) gs (fun i ↦ ?_) (by simp [twoWeights, Fin.sum_univ_two]) hgs
    fin_cases i
    · exact sub_nonneg.mpr hz1
    · exact hz0
  let α : Fin 2 → ℝ := ![1 - x, x]
  let pairG : Fin 2 → Gate := ![mix (twoWeights w) gs, mix (twoWeights z) gs]
  have hα : ∀ i, 0 ≤ α i := by
    intro i; fin_cases i
    · exact sub_nonneg.mpr hx1
    · exact hx0
  have hαsum : 0 < ∑ i, α i := by simp [α, Fin.sum_univ_two]
  have hpG : ∀ i, Pos (pairG i) := by
    intro i; fin_cases i
    · exact hwPos
    · exact hzPos
  have hpmix := price_mix_ge α pairG hα hαsum hpG
  have hmix_eq : mix α pairG = mix (twoWeights ((1 - x) * w + x * z)) gs := by
    apply gate_ext <;> simp [mix, α, pairG, twoWeights, Fin.sum_univ_two] <;> ring
  rw [hmix_eq] at hpmix
  simp only [Fin.sum_univ_two, α, pairG, Matrix.cons_val_zero, Matrix.cons_val_one] at hpmix
  have hgain (u : ℝ) : pairGainGen rL rR u =
      price (mix (twoWeights u) gs) -
        ((1 - u) * (baseline rL : ℝ) + u * (baseline rR : ℝ)) := by
    have hsum : ∑ i, twoWeights u i * (baseline (rs i) : ℝ) =
        (1 - u) * (baseline rL : ℝ) + u * (baseline rR : ℝ) := by
      simp only [Fin.sum_univ_two, twoWeights, rs, Matrix.cons_val_zero, Matrix.cons_val_one]
    change price (mix (twoWeights u) gs) - ∑ i, twoWeights u i * (baseline (rs i) : ℝ) = _
    rw [hsum]
  rw [hgain w, hgain z, hgain ((1 - x) * w + x * z)]
  have hid :
      (price (mix (twoWeights ((1 - x) * w + x * z)) gs) -
        ((1 - ((1 - x) * w + x * z)) * (baseline rL : ℝ) +
          ((1 - x) * w + x * z) * (baseline rR : ℝ))) -
      ((1 - x) * (price (mix (twoWeights w) gs) -
          ((1 - w) * (baseline rL : ℝ) + w * (baseline rR : ℝ))) +
        x * (price (mix (twoWeights z) gs) -
          ((1 - z) * (baseline rL : ℝ) + z * (baseline rR : ℝ)))) =
      price (mix (twoWeights ((1 - x) * w + x * z)) gs) -
        ((1 - x) * price (mix (twoWeights w) gs) +
          x * price (mix (twoWeights z) gs)) := by ring
  linarith only [hpmix, hid]

theorem pair_surplus_gen {Ω : Type} [MeasurableSpace Ω] {μ : Measure Ω}
    {U : Ω → ℝ} {x τ : ℝ} {X1 X2 X3 : Ω → ℂ}
    {rL rR : Row} (hL : gateOK rL.N = true) (hR : gateOK rR.N = true)
    (θ : ℝ) (h0 : 0 ≤ θ) (h1 : θ ≤ 1) (hM : Moments μ U x)
    (hX : ∀ ω, ‖X1 ω‖ ^ 2 = τ ^ 2 * U ω)
    (hiL : Integrable (fun ω ↦ rL.gate (X1 ω) (X2 ω) (X3 ω)) μ)
    (hiR : Integrable (fun ω ↦ rR.gate (X1 ω) (X2 ω) (X3 ω)) μ) :
    pairGainGen rL rR θ * τ ^ 2 ≤
      (1 - θ) * surplus rL μ X1 X2 X3 τ + θ * surplus rR μ X1 X2 X3 τ := by
  have hw (i : Fin 2) : 0 ≤ twoWeights θ i := by
    fin_cases i
    · exact sub_nonneg.mpr h1
    · exact h0
  have hsum : 0 < ∑ i, twoWeights θ i := by simp [twoWeights, Fin.sum_univ_two]
  have hr (i : Fin 2) : gateOK (![rL, rR] i).N = true := by
    fin_cases i
    · exact hL
    · exact hR
  have hints (i : Fin 2) :
      Integrable (fun ω ↦ (![rL, rR] i).gate (X1 ω) (X2 ω) (X3 ω)) μ := by
    fin_cases i
    · exact hiL
    · exact hiR
  simpa [pairGainGen, Fin.sum_univ_two, twoWeights] using
    weighted_surplus (twoWeights θ) ![rL, rR] hw hsum hr hM hX hints

/-! ### Extracted witnesses, multi-plan slabs, and row expectation covers -/

structure EncodedWitness where
  sigma : ℚ
  a0 : ℚ
  a1 : ℚ
  a2 : ℚ
  a4 : ℚ
  a6 : ℚ
  cuts : List (ℚ × List ℚ)
  deriving Lean.ToExpr

def pickWitness (r : Row) (i j : ℕ) : EncodedWitness :=
  let c := parseXCell (r.cells.getD i "")
  let n := c.nodes.getD j ⟨0, ⟨0, 0, 0, 0, 0⟩, []⟩
  ⟨n.sigma, n.y.a0, n.y.a1, n.y.a2, n.y.a4, n.y.a6, nodeCutList c.bank n⟩

def EncodedWitness.decode (w : EncodedWitness) : SparseStein.Witness :=
  ⟨w.cuts.map Prod.snd, ⟨w.sigma, ⟨w.a0, w.a1, w.a2, w.a4, w.a6⟩,
    (w.cuts.map Prod.fst).zipIdx⟩⟩

theorem extras_of_plans_gen {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω}
    [IsProbabilityMeasure μ] {U : Ω → ℝ} {x : ℝ} {P : ℝ → ℝ}
    {mesh : List ℚ} (hmesh : meshOK 0 mesh = true)
    {caps : List (ℚ × ℚ)} {smax : ℚ} {ks : List SparseStein.Extra}
    (ps : List SparseStein.Plan) (ht : ps.map SparseStein.Plan.target = ks)
    (checks : ∀ p ∈ ps, p.witness.Checked mesh caps smax)
    (priced : ps.all (fun p ↦ p.priced mesh) = true)
    (hM : Moments μ U x) (hC : SteinCut μ U) (hr : ∫ y, √(U y) ∂μ ≤ 93 / 100)
    (hcap : CapsHold P caps smax) : SparseStein.ExtrasHold ks μ U (x ^ 2) P := by
  intro e he hl hh hi
  rw [← ht] at he
  obtain ⟨p, hp, rfl⟩ := List.mem_map.mp he
  exact p.sound hmesh hcap (checks p hp) (List.all_eq_true.mp priced p hp) hM hC hr hl hh hi

theorem emptyCellNodes (r : Row) (c0 : ℚ) : CircularCellNodeBounds r c0 [] :=
  fun _ _ _ _ _ _ _ _ _ hc ↦ nomatch hc

inductive KnotRef where
  | zero : KnotRef
  | old (cell knot : ℕ) : KnotRef
  | plan (idx : ℕ) : KnotRef
  deriving DecidableEq, Repr, Lean.ToExpr

def evalKnotRef (c0 : ℚ) (cells : List AntiSCell) (ex : List SparseStein.Extra) :
    KnotRef → RowSigmaNode
  | .zero => .zero
  | .old ci ki =>
    let c := cells.getD ci ⟨0, 0, []⟩
    SparseStein.freeze c0 c (c.snodes.getD ki .zero)
  | .plan idx => (ex.getD idx ⟨0, 0, 0, 0⟩).node

def buildSlabCell (lo hi c0 : ℚ) (cells : List AntiSCell) (ex : List SparseStein.Extra)
    (refs : List KnotRef) : AntiSCell :=
  ⟨lo, hi, refs.map (evalKnotRef c0 cells ex)⟩

def refSourceOK (lo hi : ℚ) (cells : List AntiSCell) (ex : List SparseStein.Extra) :
    KnotRef → Bool
  | .zero => true
  | .old ci ki =>
    let c := cells.getD ci ⟨0, 0, []⟩
    decide (ci < cells.length ∧ ki < c.snodes.length ∧ c.sLo ≤ lo ∧ hi ≤ c.sHi)
  | .plan idx =>
    let e := ex.getD idx ⟨0, 0, 0, 0⟩
    decide (idx < ex.length ∧ e.lo ≤ lo ∧ hi ≤ e.hi)

def slabValid (lo hi maxStop c0 : ℚ) (cells : List AntiSCell) (ex : List SparseStein.Extra)
    (refs : List KnotRef) : Bool :=
  refs.all (refSourceOK lo hi cells ex) &&
    let cell := buildSlabCell lo hi c0 cells ex refs
    let pairs := cell.snodes.zip cell.snodes.tail
    chainTo (fun z ↦ z.1.sigma) (fun z ↦ z.2.sigma) 0 maxStop pairs &&
      pairs.all fun z ↦ decide (0 ≤ z.1.sigma ∧ z.1.sigma < z.2.sigma)

private theorem freeze_sigma (c0 : ℚ) (c : AntiSCell) (z : RowSigmaNode) :
    (SparseStein.freeze c0 c z).sigma = z.sigma := by
  cases z <;> rfl

private theorem freeze_val (c0 l h : ℚ) (c : AntiSCell) (z : RowSigmaNode) :
    (SparseStein.freeze c0 c z).val c0 l h = z.val c0 c.sLo c.sHi := by
  cases z <;> rfl

theorem selected_chord_gen {r : Row} {c0 maxStop : ℚ} {cells : List AntiSCell}
    {ex : List SparseStein.Extra} (old : CircularCellNodeBounds r c0 cells)
    (hc0 : (0, c0) ∈ r.nodeList)
    {d : ℕ} {a b : MvPolynomial (Fin d) ℝ} (ha : Chaos3 a)
    (haa : ∫ y, eval y a ^ 2 ∂(stdGaussian d) = 1 / 2) {J : Fin d → Fin d → ℝ}
    (hc : Circular J a b) {P : ℝ → ℝ} (hP : CapsHold P r.nodeList r.smax)
    (extras : SparseStein.ExtrasHold ex (stdGaussian d) (fun y ↦ eval y (radU a b))
      (∫ y, eval y (radU a b) ^ 2 ∂(stdGaussian d) - 2) P)
    {lo hi : ℚ} {refs : List KnotRef} (hval : slabValid lo hi maxStop c0 cells ex refs = true)
    (hl : (lo : ℝ) ≤ ∫ y, eval y (radU a b) ^ 2 ∂(stdGaussian d) - 2)
    (hh : ∫ y, eval y (radU a b) ^ 2 ∂(stdGaussian d) - 2 ≤ (hi : ℝ))
    {σ : ℝ} (hσ0 : 0 ≤ σ) (hσ1 : σ ≤ (maxStop : ℝ))
    (hInt : ∀ u : ℝ, 0 ≤ u →
      Integrable (fun y ↦ P (u * √(eval y (radU a b)))) (stdGaussian d)) :
    let cell := buildSlabCell lo hi c0 cells ex refs
    ∃ k ∈ CoupledStein.rowChords c0 [cell],
      k.Covers (∫ y, eval y (radU a b) ^ 2 ∂(stdGaussian d) - 2) σ ∧
      ∫ y, P (σ * √(eval y (radU a b))) ∂(stdGaussian d) ≤ k.eval σ := by
  dsimp only
  let cell := buildSlabCell lo hi c0 cells ex refs
  simp only [slabValid, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at hval
  obtain ⟨hsrc, hchain, hord⟩ := hval
  have knot (n : RowSigmaNode) (hn : n ∈ cell.snodes) (hn0 : 0 ≤ n.sigma) :
      ∫ y, P (n.sigma * √(eval y (radU a b))) ∂(stdGaussian d) ≤ n.val c0 lo hi := by
    obtain ⟨ref, href, rfl⟩ := List.mem_map.mp hn
    have hok := hsrc ref href
    cases ref with
    | zero =>
      simp only [evalKnotRef, RowSigmaNode.sigma, RowSigmaNode.val, Rat.cast_zero, zero_mul,
        integral_const, probReal_univ, one_smul]
      simpa using hP.caps (0, c0) hc0
    | old ci ki =>
      simp only [refSourceOK, decide_eq_true_eq] at hok
      obtain ⟨hci, hki, hslo, hshi⟩ := hok
      let c := cells.getD ci ⟨0, 0, []⟩
      have hcMem : c ∈ cells := by
        dsimp [c]; rw [List.getD_eq_getElem _ _ hci]; exact List.getElem_mem ..
      let z := c.snodes.getD ki .zero
      have hzMem : z ∈ c.snodes := by
        dsimp [z]; rw [List.getD_eq_getElem _ _ hki]; exact List.getElem_mem ..
      simp only [evalKnotRef, freeze_sigma, freeze_val] at hn0 ⊢
      exact old a b ha haa hc P hP c hcMem ((Rat.cast_le.mpr hslo).trans hl)
        (hh.trans (Rat.cast_le.mpr hshi)) z hzMem (hInt _ (by exact_mod_cast hn0))
    | plan idx =>
      simp only [refSourceOK, decide_eq_true_eq] at hok
      obtain ⟨hidx, helo, hehi⟩ := hok
      let e := ex.getD idx ⟨0, 0, 0, 0⟩
      have heMem : e ∈ ex := by
        dsimp [e]; rw [List.getD_eq_getElem _ _ hidx]; exact List.getElem_mem ..
      change 0 ≤ e.sigma at hn0
      exact extras e heMem ((Rat.cast_le.mpr helo).trans hl)
        (hh.trans (Rat.cast_le.mpr hehi)) (hInt _ (Rat.cast_nonneg.mpr hn0))
  obtain ⟨z, hz, hσl, hσh⟩ := chainTo_sound _ _ _ _ _ hchain σ (by simpa using hσ0) hσ1
  obtain ⟨h0, hlt⟩ := hord z hz
  obtain ⟨hz1, hz2⟩ := List.of_mem_zip hz
  refine ⟨CoupledStein.fromNodes c0 cell z.1 z.2,
    CoupledStein.fromNodes_mem _ (List.mem_singleton_self _) hz, ⟨hl, hh, hσl, hσh⟩, ?_⟩
  rw [CoupledStein.fromNodes_eval _ _ _ _ hlt]
  have h1 : (0 : ℝ) ≤ z.1.sigma := by exact_mod_cast h0
  have h2 : (0 : ℝ) ≤ z.2.sigma := by exact_mod_cast h0.trans hlt.le
  exact integral_le_scale_chord hP.convex (fun y ↦ eval y (radU a b)) h0 hlt
    (fun _ ↦ knot z.1 hz1 h0) (fun _ ↦ knot z.2 (List.mem_of_mem_tail hz2) (h0.trans hlt.le))
    (hInt _ h1) (hInt _ h2) hσl hσh (hInt _ hσ0)

def SlabRowCovers (r : Row) (c0 maxStop : ℚ) (slabs : List (ℚ × ℚ))
    (cells : List AntiSCell) : Prop :=
  ∀ {d : ℕ} (a b : MvPolynomial (Fin d) ℝ), Chaos3 a →
    (∫ y, eval y a ^ 2 ∂(stdGaussian d) = 1 / 2) →
    ∀ {J : Fin d → Fin d → ℝ}, Circular J a b →
    ∀ (P : ℝ → ℝ), CapsHold P r.nodeList r.smax →
    (∀ u : ℝ, 0 ≤ u →
      Integrable (fun y ↦ P (u * √(eval y (radU a b)))) (stdGaussian d)) →
    ∀ i (hi : i < slabs.length),
    ((slabs[i]).1 : ℝ) ≤ ∫ y, eval y (radU a b) ^ 2 ∂(stdGaussian d) - 2 →
    ∫ y, eval y (radU a b) ^ 2 ∂(stdGaussian d) - 2 ≤ ((slabs[i]).2 : ℝ) →
    ∀ {σ : ℝ}, 0 ≤ σ → σ ≤ (maxStop : ℝ) →
    ∃ k ∈ CoupledStein.rowChords c0 [cells.getD i ⟨0, 0, []⟩],
      k.Covers (∫ y, eval y (radU a b) ^ 2 ∂(stdGaussian d) - 2) σ ∧
        ∫ y, P (σ * √(eval y (radU a b))) ∂(stdGaussian d) ≤ k.eval σ

theorem slabRowCovers_of_plans {r : Row} {c0 maxStop smax : ℚ}
    {mesh : List ℚ} (hmesh : meshOK 0 mesh = true)
    {fullNodes : List (ℚ × ℚ)} (hnodes : r.nodeList = fullNodes) (hsmax : r.smax = smax)
    (hc0 : (0, c0) ∈ fullNodes)
    {srcCells : List AntiSCell} (old : CircularCellNodeBounds r c0 srcCells)
    {ex : List SparseStein.Extra} {plans : List SparseStein.Plan}
    (htgt : plans.map SparseStein.Plan.target = ex)
    (hchecks : ∀ p ∈ plans, p.witness.Checked mesh fullNodes smax)
    (hpriced : plans.all (fun p ↦ p.priced mesh) = true)
    {slabs : List (ℚ × ℚ)} {refsList : List (List KnotRef)} {outCells : List AntiSCell}
    (hlen : refsList.length = slabs.length)
    (hout : outCells = (slabs.zip refsList).map fun q ↦
      buildSlabCell q.1.1 q.1.2 c0 srcCells ex q.2)
    (hvalid : (slabs.zip refsList).all (fun q ↦
      slabValid q.1.1 q.1.2 maxStop c0 srcCells ex q.2) = true) :
    SlabRowCovers r c0 maxStop slabs outCells := by
  intro d a b ha haa J hc P hP hInt i hi hl hh σ hσ0 hσ1
  have hM := gaussian_moments a b ha haa hc
  have hGI := gaussian_gramInputs a b ha haa hc
  have cut := steinCut_of_inputs _ hM hGI
  have radius := (first_moment_le_sqrt_pi_div_two_unit a b ha haa hc).trans
    sqrt_pi_div_two_lt_93.le
  have hP' : CapsHold P fullNodes smax := by rwa [← hnodes, ← hsmax]
  have extras := extras_of_plans_gen hmesh plans htgt hchecks hpriced hM cut radius hP'
  have hse : ∫ y, eval y (radU a b) ^ 2 ∂(stdGaussian d) - 2 =
      (√(∫ y, eval y (radU a b) ^ 2 ∂(stdGaussian d) - 2)) ^ 2 := by
    rw [Real.sq_sqrt (circular_fourth_excess_mem ha haa hc).1]
  have extras' : SparseStein.ExtrasHold ex (stdGaussian d) (fun y ↦ eval y (radU a b))
      (∫ y, eval y (radU a b) ^ 2 ∂(stdGaussian d) - 2) P := by
    rwa [← hse] at extras
  have hiR : i < refsList.length := hlen ▸ hi
  have hzipLen : (slabs.zip refsList).length = slabs.length := by simp [hlen]
  have hiZ : i < (slabs.zip refsList).length := hzipLen ▸ hi
  have hzElem : (slabs.zip refsList)[i] = (slabs[i], refsList[i]) := List.getElem_zip
  have hcellEq : outCells.getD i ⟨0, 0, []⟩ =
      buildSlabCell (slabs[i]).1 (slabs[i]).2 c0 srcCells ex (refsList[i]) := by
    subst hout
    have hiOut : i < ((slabs.zip refsList).map fun q ↦
        buildSlabCell q.1.1 q.1.2 c0 srcCells ex q.2).length := by simp [hi, hiR]
    rw [List.getD_eq_getElem _ _ hiOut, List.getElem_map, hzElem]
  have hvElem : slabValid (slabs[i]).1 (slabs[i]).2 maxStop c0 srcCells ex (refsList[i]) =
      true := by
    have hm := List.all_eq_true.mp hvalid ((slabs.zip refsList)[i]) (List.getElem_mem hiZ)
    rwa [hzElem] at hm
  rw [hcellEq]
  exact selected_chord_gen old (hnodes.symm ▸ hc0) ha haa hc hP extras' hvElem
    hl hh hσ0 hσ1 hInt

/-! ### Pair price bands and grid soundness -/

structure PriceBand where
  stop : ℚ
  prices : List (ℚ × ℚ × ℚ)
  deriving DecidableEq, Repr, Lean.ToExpr

def bandGridPrices (rL rR : Row) (capL capR : ℚ) (band : PriceBand) :
    List CoupledStein.Grid.Price :=
  band.prices.map fun p ↦
    CoupledStein.Grid.price p.1
      (CoupledStein.curvature p.1 rL.kappa rR.kappa row08.delta (pairGainGenQ rL rR p.1 + p.2.1))
      ((1 - p.1) * capL + p.1 * capR - p.2.2)

def bandBankEntry (rL rR : Row) (capL capR : ℚ) (b : PriceBand) :
    ℤ × List CoupledStein.Grid.Price :=
  (⌈(CoupledStein.Grid.scale : ℚ) * b.stop⌉, bandGridPrices rL rR capL capR b)

def bandRangesOK (capL capR maxStop : ℚ) (band : PriceBand) : Bool :=
  decide (0 ≤ band.stop ∧ band.stop ≤ maxStop) &&
    band.prices.all fun p ↦
      decide (0 ≤ p.1 ∧ p.1 ≤ 1 ∧ 0 ≤ p.2.1 ∧
        0 ≤ (1 - p.1) * capL + p.1 * capR - p.2.2)

def PairPricesHold (rL rR : Row) (capL capR c0L c0R maxStop : ℚ)
    (cellsL cellsR : List AntiSCell) (bands : List PriceBand) : Prop :=
  bands.all (bandRangesOK capL capR maxStop) = true ∧
    ∀ i (_ : i < 19), ∀ band ∈ bands, ∀ p ∈ band.prices,
      p.2.2 ≤ CoupledStein.discount
        (CoupledStein.overlay band.stop
          (CoupledStein.rowChords c0L [cellsL.getD i ⟨0, 0, []⟩])
          (CoupledStein.rowChords c0R [cellsR.getD i ⟨0, 0, []⟩]))
        p.1 rL.kappa rR.kappa capL capR row08.delta
        (pairGainGenQ rL rR p.1 + p.2.1)

theorem pairPricesHold_of_blocks {rL rR : Row} {capL capR c0L c0R maxStop : ℚ}
    {cellsL cellsR : List AntiSCell} {bands : List PriceBand}
    {groupData : List (CoupledStein.Grid.Group × CoupledStein.Grid.Group)}
    {bank : List (ℤ × List CoupledStein.Grid.Price)}
    (hranges : bands.all (bandRangesOK capL capR maxStop) = true)
    (hbank : bands.map (bandBankEntry rL rR capL capR) = bank)
    (hblocks : ∀ i (_ : i < 19),
      (CoupledStein.Grid.group c0L (cellsL.getD i ⟨0, 0, []⟩),
       CoupledStein.Grid.group c0R (cellsR.getD i ⟨0, 0, []⟩)) = groupData.getD i default ∧
      bank.all (fun item ↦
        CoupledStein.Grid.groupCheck item.1 item.2
          (groupData.getD i default).1 (groupData.getD i default).2) = true) :
    PairPricesHold rL rR capL capR c0L c0R maxStop cellsL cellsR bands := by
  refine ⟨hranges, fun i hi band hband p hp ↦ ?_⟩
  have hbr := List.all_eq_true.mp hranges band hband
  simp only [bandRangesOK, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at hbr
  obtain ⟨_, hpr⟩ := hbr
  obtain ⟨hw0, hw1, _, hbud⟩ := hpr p hp
  obtain ⟨hgrpEq, hchkAll⟩ := hblocks i hi
  have hmemBank : bandBankEntry rL rR capL capR band ∈ bank :=
    hbank ▸ List.mem_map_of_mem hband
  have hgchk := List.all_eq_true.mp hchkAll _ hmemBank
  dsimp only [bandBankEntry] at hgchk
  rw [← hgrpEq] at hgchk
  let k := CoupledStein.curvature p.1 rL.kappa rR.kappa row08.delta
    (pairGainGenQ rL rR p.1 + p.2.1)
  let bnd := (1 - p.1) * capL + p.1 * capR - p.2.2
  have hworst := CoupledStein.Grid.worst_le
    (left := CoupledStein.rowChords c0L [cellsL.getD i ⟨0, 0, []⟩])
    (right := CoupledStein.rowChords c0R [cellsR.getD i ⟨0, 0, []⟩])
    (s := band.stop) (w := p.1) (k := k) (bound := bnd) hw0 hw1 hbud fun l hl r hr hm ↦ by
      obtain ⟨L, hL, hlg, hl0, hl1⟩ := CoupledStein.Grid.member_group hl
      obtain ⟨R, hR, hrg, hr0, hr1⟩ := CoupledStein.Grid.member_group hr
      simp only [List.map_cons, List.map_nil, List.mem_singleton] at hL hR
      subst L R
      exact CoupledStein.Grid.groupCheck_sound hgchk hlg hrg hl0 hl1 hr0 hr1 hm
        (List.mem_map_of_mem hp)
  change p.2.2 ≤ (1 - p.1) * capL + p.1 * capR - CoupledStein.worst _ p.1 k
  change CoupledStein.worst _ p.1 k ≤ bnd at hworst
  dsimp [bnd] at hworst
  linarith only [hworst]

/-! ### Coupled segment envelope above `cutLow` -/

structure CoupledSeg where
  pair : Bool
  lo : ℚ
  hi : ℚ
  wLo : ℚ
  wHi : ℚ
  jRice : ℚ
  muR : ℚ
  bandIdx : ℕ
  idxLo : ℕ
  idxHi : ℕ
  deriving DecidableEq, Repr

def validCoupledSeg (bands0 bands1 : List PriceBand) (tilt limit : ℚ) (s : CoupledSeg) : Bool :=
  let aEnv := if s.pair then TightShared.row9 else row07.env
  let bEnv := if s.pair then row13.env else TightShared.row9
  let bands := if s.pair then bands1 else bands0
  match bands[s.bandIdx]? with
  | none => false
  | some band =>
    match band.prices[s.idxLo]?, band.prices[s.idxHi]? with
    | some pLo, some pHi =>
      decide (0 ≤ s.lo ∧ s.lo < s.hi ∧ 0 ≤ s.jRice ∧ s.jRice ≤ 1 / 2) &&
      decide (pLo.1 = s.wLo ∧ pLo.2.1 = s.muR ∧ pHi.1 = s.wHi ∧ pHi.2.1 = s.muR) &&
      decide (max 0 (tauSqLin s.jRice s.lo) * row08.delta ^ 2 ≤ band.stop ^ 2) &&
      let dl := pLo.2.2 - s.muR * tauSqLin s.jRice s.lo
      let dh := pHi.2.2 - s.muR * tauSqLin s.jRice s.hi
      decide (SparseEnvelope.segmentCap aEnv bEnv s.lo s.hi s.wLo s.wHi dl dh 0 tilt ≤ limit)
    | _, _ => false

theorem actual_deductions_pair {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {V t : ℝ} {Qh v : E}
    {rL rR : Row} {capL capR c0L c0R maxStopL maxStopR maxStop : ℚ}
    {slabs : List (ℚ × ℚ)} {cellsL cellsR : List AntiSCell} {bands : List PriceBand}
    (hδL : rL.delta = row08.delta) (hδR : rR.delta = row08.delta)
    (hgateL : gateOK rL.N = true) (hgateR : gateOK rR.N = true)
    (hrL : rL ∈ rowData) (hrR : rR ∈ rowData)
    (hslabsLen : slabs.length = 19)
    (hslabsChain : chainTo Prod.fst Prod.snd 0 42 slabs = true)
    (hcovL : SlabRowCovers rL c0L maxStopL slabs cellsL)
    (hcovR : SlabRowCovers rR c0R maxStopR slabs cellsR)
    (hmaxL : maxStop ≤ maxStopL) (hmaxR : maxStop ≤ maxStopR)
    (hprices : PairPricesHold rL rR capL capR c0L c0R maxStop cellsL cellsR bands)
    (hred : CircularSharedReduction rowData V t Qh v (physicalScale t))
    {band : PriceBand} (hband : band ∈ bands)
    {pLo pHi : ℚ × ℚ × ℚ} (hpLo : pLo ∈ band.prices) (hpHi : pHi ∈ band.prices)
    {l h jRice muR : ℚ} (hl0 : 0 ≤ l)
    (hj0 : 0 ≤ jRice) (hj1 : jRice ≤ 1 / 2)
    (hmuLo : pLo.2.1 = muR) (hmuHi : pHi.2.1 = muR)
    (hscale : max 0 (tauSqLin jRice l) * row08.delta ^ 2 ≤ band.stop ^ 2)
    {x : ℝ} (hx0 : 0 ≤ x) (hx1 : x ≤ 1) (ht : t = (1 - x) * (l : ℝ) + x * (h : ℝ))
    (hlt : (l : ℝ) ≤ t) :
    let dl := pLo.2.2 - muR * tauSqLin jRice l
    let dh := pHi.2.2 - muR * tauSqLin jRice h
    let θ := (1 - x) * (pLo.1 : ℝ) + x * (pHi.1 : ℝ)
    0 ≤ pLo.1 ∧ pLo.1 ≤ 1 ∧ 0 ≤ pHi.1 ∧ pHi.1 ≤ 1 ∧
    ∃ dL dR : ℝ, (1 - x) * (dl : ℝ) + x * (dh : ℝ) ≤ (1 - θ) * dL + θ * dR ∧
      RowHolds ε ({ rL with cap := capL } : Row).env.ell
        ({ rL with cap := capL } : Row).env.beta
        ((({ rL with cap := capL } : Row).env.C : ℝ) - dL) V t Qh v ∧
      RowHolds ε ({ rR with cap := capR } : Row).env.ell
        ({ rR with cap := capR } : Row).env.beta
        ((({ rR with cap := capR } : Row).env.C : ℝ) - dR) V t Qh v := by
  dsimp only
  have hbr := List.all_eq_true.mp hprices.1 band hband
  simp only [bandRangesOK, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at hbr
  obtain ⟨⟨hstop0, hstopMax⟩, hpr⟩ := hbr
  obtain ⟨hw0, hw1, hmu0, _⟩ := hpr pLo hpLo
  obtain ⟨hz0, hz1, _, _⟩ := hpr pHi hpHi
  rw [hmuLo] at hmu0
  refine ⟨hw0, hw1, hz0, hz1, ?_⟩
  obtain ⟨d, J, A, B, X1, X2, X3, τ, ex, hA, haa, hc, hM, _, hτ0, _,
    hphys, hX, hshared⟩ := hred
  obtain ⟨PL, hL, hiL⟩ := hshared rL hrL
  obtain ⟨PR, hR, hiR⟩ := hshared rR hrR
  let σ : ℝ := row08.delta * τ
  have hd : (0 : ℝ) < row08.delta := Rat.cast_pos.mpr (by decide +kernel)
  have hσ0 : 0 ≤ σ := mul_nonneg hd.le hτ0
  have hσstop : σ ≤ (band.stop : ℝ) :=
    scale_le_stop_of_checked hj0 hj1 hl0 hstop0 hscale hlt hτ0 hphys
  have hσL : σ ≤ (maxStopL : ℝ) := hσstop.trans (Rat.cast_le.mpr (hstopMax.trans hmaxL))
  have hσR : σ ≤ (maxStopR : ℝ) := hσstop.trans (Rat.cast_le.mpr (hstopMax.trans hmaxR))
  let s := ∫ y, eval y (radU A B) ^ 2 ∂(stdGaussian d) - 2
  obtain ⟨hs0, hs1⟩ := circular_fourth_excess_mem hA haa hc
  obtain ⟨sl, hslMem, hslo, hshi⟩ := chainTo_sound Prod.fst Prod.snd slabs 0 42 hslabsChain s
    (by norm_num; exact hs0) (by norm_num; exact hs1)
  obtain ⟨i, hi, rfl⟩ := List.mem_iff_getElem.mp hslMem
  have hi19 : i < 19 := hslabsLen ▸ hi
  obtain ⟨lCh, hlCh, hlc, hlawL⟩ := hcovL A B hA haa hc _ hL.1
    (fun u hu ↦ (hiL u hu).sub (integrable_const _)) i hi hslo hshi hσ0 hσL
  obtain ⟨rCh, hrCh, hrc, hlawR⟩ := hcovR A B hA haa hc _ hR.1
    (fun u hu ↦ (hiR u hu).sub (integrable_const _)) i hi hslo hshi hσ0 hσR
  let F := fun P : ℝ → ℝ ↦
    ∫ y, (P (σ * √(eval y (radU A B))) - capPad) ∂(stdGaussian d)
  let aL := (capL : ℝ) + rL.kappa * σ ^ 2 - F PL
  let aR := (capR : ℝ) + rR.kappa * σ ^ 2 - F PR
  let sL := surplus rL (stdGaussian d) X1 X2 X3 τ
  let sR := surplus rR (stdGaussian d) X1 X2 X3 τ
  have endprice (p : ℚ × ℚ × ℚ) (hp : p ∈ band.prices) (hp0 : 0 ≤ p.1) (hp1 : p.1 ≤ 1)
      (hpmu : p.2.1 = muR) :
      (p.2.2 : ℝ) ≤ (1 - (p.1 : ℝ)) * aL + (p.1 : ℝ) * aR +
        pairGainGen rL rR (p.1 : ℝ) * τ ^ 2 + (muR : ℝ) * τ ^ 2 := by
    have hdisc := hprices.2 i hi19 band hband p hp
    rw [hpmu] at hdisc
    have he := ((Rat.cast_le (K := ℝ)).mpr hdisc).trans
      (CoupledStein.discount_le hlCh hrCh hlc hrc hσstop hlawL hlawR p.1 rL.kappa rR.kappa
        capL capR row08.delta (pairGainGenQ rL rR p.1 + muR) hp0 hp1)
    change (p.2.2 : ℝ) ≤ (1 - (p.1 : ℝ)) * aL + (p.1 : ℝ) * aR +
      ((pairGainGenQ rL rR p.1 + muR : ℚ) : ℝ) / (row08.delta : ℝ) ^ 2 * σ ^ 2 at he
    have hsc : ((pairGainGenQ rL rR p.1 + muR : ℚ) : ℝ) / (row08.delta : ℝ) ^ 2 * σ ^ 2 =
        pairGainGen rL rR (p.1 : ℝ) * τ ^ 2 + (muR : ℝ) * τ ^ 2 := by
      rw [Rat.cast_add, ← pairGainGen_rat]
      dsimp [σ]
      field_simp [hd.ne']
    rw [hsc] at he
    linarith only [he]
  have hLo := endprice pLo hpLo hw0 hw1 hmuLo
  have hHi := endprice pHi hpHi hz0 hz1 hmuHi
  let θ := (1 - x) * (pLo.1 : ℝ) + x * (pHi.1 : ℝ)
  have hw0R : (0 : ℝ) ≤ pLo.1 := Rat.cast_nonneg.mpr hw0
  have hw1R : (pLo.1 : ℝ) ≤ 1 := by simpa using Rat.cast_le.mpr hw1
  have hz0R : (0 : ℝ) ≤ pHi.1 := Rat.cast_nonneg.mpr hz0
  have hz1R : (pHi.1 : ℝ) ≤ 1 := by simpa using Rat.cast_le.mpr hz1
  have hθ0 : 0 ≤ θ := add_nonneg (mul_nonneg (sub_nonneg.mpr hx1) hw0R) (mul_nonneg hx0 hz0R)
  have hθ1 : θ ≤ 1 := by
    have h1 := mul_le_mul_of_nonneg_left hw1R (sub_nonneg.mpr hx1)
    have h2 := mul_le_mul_of_nonneg_left hz1R hx0
    dsimp [θ]; linarith
  have hconc := mul_le_mul_of_nonneg_right
    (pairGainGen_concave hgateL hgateR hw0R hw1R hz0R hz1R hx0 hx1) (sq_nonneg τ)
  have hsurp := pair_surplus_gen hgateL hgateR θ hθ0 hθ1 hM hX hL.2.2.1 hR.2.2.1
  have ht0 : 0 ≤ t := (Rat.cast_nonneg.mpr hl0).trans hlt
  have hrice : (muR : ℝ) * τ ^ 2 ≤
      (1 - x) * ((muR * tauSqLin jRice l : ℚ) : ℝ) +
      x * ((muR * tauSqLin jRice h : ℚ) : ℝ) := by
    have h1 := mul_le_mul_of_nonneg_left (tau_sq_le_tauSqLinR hj0 hj1 ht0 hphys)
      (Rat.cast_nonneg.mpr hmu0)
    rw [ht, tauSqLinR_affine] at h1
    push_cast
    linarith only [h1]
  have hcomb1 := mul_le_mul_of_nonneg_left hLo (sub_nonneg.mpr hx1)
  have hcomb2 := mul_le_mul_of_nonneg_left hHi hx0
  refine ⟨aL + sL, aR + sR, ?_, ?_, ?_⟩
  · change pairGainGen rL rR θ * τ ^ 2 ≤ (1 - θ) * sL + θ * sR at hsurp
    change ((1 - x) * pairGainGen rL rR (pLo.1 : ℝ) +
      x * pairGainGen rL rR (pHi.1 : ℝ)) * τ ^ 2 ≤ pairGainGen rL rR θ * τ ^ 2 at hconc
    push_cast at hrice ⊢
    have halg :
        (1 - x) * ((1 - (pLo.1 : ℝ)) * aL + (pLo.1 : ℝ) * aR +
            pairGainGen rL rR (pLo.1 : ℝ) * τ ^ 2 + (muR : ℝ) * τ ^ 2) +
          x * ((1 - (pHi.1 : ℝ)) * aL + (pHi.1 : ℝ) * aR +
            pairGainGen rL rR (pHi.1 : ℝ) * τ ^ 2 + (muR : ℝ) * τ ^ 2) =
        (1 - θ) * aL + θ * aR +
          ((1 - x) * pairGainGen rL rR (pLo.1 : ℝ) +
            x * pairGainGen rL rR (pHi.1 : ℝ)) * τ ^ 2 +
          (muR : ℝ) * τ ^ 2 := by
      dsimp [θ]; ring
    have hlhs :
        (1 - x) * ((pLo.2.2 : ℝ) - (muR : ℝ) * (tauSqLin jRice l : ℝ)) +
          x * ((pHi.2.2 : ℝ) - (muR : ℝ) * (tauSqLin jRice h : ℝ)) =
        (1 - x) * (pLo.2.2 : ℝ) + x * (pHi.2.2 : ℝ) -
          ((1 - x) * ((muR : ℝ) * (tauSqLin jRice l : ℝ)) +
            x * ((muR : ℝ) * (tauSqLin jRice h : ℝ))) := by ring
    have hrhs :
        (1 - θ) * (aL + sL) + θ * (aR + sR) =
          (1 - θ) * aL + θ * aR + ((1 - θ) * sL + θ * sR) := by ring
    linarith only [hcomb1, hcomb2, halg, hconc, hsurp, hrice, hlhs, hrhs]
  · apply real_reserve rL capL aL hL
    rw [hδL]
    dsimp only [aL, F, σ]
    linarith
  · apply real_reserve rR capR aR hR
    rw [hδR]
    dsimp only [aR, F, σ]
    linarith

theorem coupled_profile_above {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {V t : ℝ} {Qh v : E}
    {c07 c09 c13 maxStop07 maxStop09 maxStop13 : ℚ}
    {slabs : List (ℚ × ℚ)} {cells07 cells09 cells13 : List AntiSCell}
    {bands0 bands1 : List PriceBand} {segs : List CoupledSeg}
    (hslabsLen : slabs.length = 19)
    (hslabsChain : chainTo Prod.fst Prod.snd 0 42 slabs = true)
    (hcov07 : SlabRowCovers row07 c07 maxStop07 slabs cells07)
    (hcov09 : SlabRowCovers row09 c09 maxStop09 slabs cells09)
    (hcov13 : SlabRowCovers row13 c13 maxStop13 slabs cells13)
    (hmax09_0 : maxStop07 ≤ maxStop09) (hmax09_1 : maxStop13 ≤ maxStop09)
    (hp0 : PairPricesHold row07 row09 row07.cap cap09Tight c07 c09 maxStop07
      cells07 cells09 bands0)
    (hp1 : PairPricesHold row09 row13 cap09Tight row13.cap c09 c13 maxStop13
      cells09 cells13 bands1)
    (hchain : chainTo CoupledSeg.lo CoupledSeg.hi cutLow muHi segs = true)
    {a b c budget : ℚ} (ha : 0 < a)
    (hcheck : segs.all (validCoupledSeg bands0 bands1 (b / a) ((budget - c) / a)) = true)
    (hv : ‖v‖ ^ 2 = 2) (htLow : (cutLow : ℝ) ≤ t)
    (hred : CircularSharedReduction rowData V t Qh v (physicalScale t)) :
    (a : ℝ) * V + (b : ℝ) * t ^ 2 + (c : ℝ) ≤ (budget : ℝ) := by
  have htHi : t ≤ (muHi : ℝ) := by
    obtain ⟨_, _, _, _, _, _, _, τ, _, _, _, _, _, _, _, _, hphys, _, _⟩ := hred
    exact (t_lt_muHi_of_physicalScale hphys).le
  obtain ⟨s, hs, hlo, hhi⟩ := chainTo_sound CoupledSeg.lo CoupledSeg.hi segs cutLow muHi
    hchain t htLow htHi
  cases hbandOpt : (if s.pair then bands1 else bands0)[s.bandIdx]? with
  | none =>
    have hval := List.all_eq_true.mp hcheck s hs
    simp [validCoupledSeg, hbandOpt] at hval
  | some band =>
    cases hpLoOpt : band.prices[s.idxLo]? with
    | none =>
      have hval := List.all_eq_true.mp hcheck s hs
      simp [validCoupledSeg, hbandOpt, hpLoOpt] at hval
    | some pLo =>
      cases hpHiOpt : band.prices[s.idxHi]? with
      | none =>
        have hval := List.all_eq_true.mp hcheck s hs
        simp [validCoupledSeg, hbandOpt, hpLoOpt, hpHiOpt] at hval
      | some pHi =>
        have hval := List.all_eq_true.mp hcheck s hs
        simp only [validCoupledSeg, hbandOpt, hpLoOpt, hpHiOpt,
          Bool.and_eq_true, decide_eq_true_eq, and_assoc] at hval
        obtain ⟨hl0, hlh, hj0, hj1, hpwLo, hpmuLo, hpwHi, hpmuHi,
          hscale, hcap⟩ := hval
        have hspanR : (s.lo : ℝ) < s.hi := Rat.cast_lt.mpr hlh
        have hpos := sub_pos.mpr hspanR
        let x := (t - (s.lo : ℝ)) / ((s.hi : ℝ) - s.lo)
        have hx0 : 0 ≤ x := div_nonneg (sub_nonneg.mpr hlo) hpos.le
        have hx1 : x ≤ 1 := (div_le_one hpos).mpr (by linarith)
        have htEq : t = (1 - x) * (s.lo : ℝ) + x * (s.hi : ℝ) := by
          dsimp [x]; field_simp [hpos.ne']; ring
        have hbandMem := List.mem_of_getElem? hbandOpt
        clear hbandOpt
        have hpLoMem := List.mem_of_getElem? hpLoOpt
        have hpHiMem := List.mem_of_getElem? hpHiOpt
        have hsegBound :
            V + ((b / a : ℚ) : ℝ) * t ^ 2 ≤ (((budget - c) / a : ℚ) : ℝ) := by
          cases hpair : s.pair with
          | false =>
            simp only [hpair, Bool.false_eq_true, ↓reduceIte] at hbandMem hcap
            obtain ⟨hw0, hw1, hz0, hz1, d7, d9, hdis, h7, h9⟩ :=
              actual_deductions_pair (by rfl) (by rfl) (by decide +kernel) (by decide +kernel)
                (List.mem_of_getElem? (i := 6) (by rfl))
                (List.mem_of_getElem? (i := 8) (by rfl))
                hslabsLen hslabsChain hcov07 hcov09 le_rfl hmax09_0 hp0 hred
                hbandMem hpLoMem hpHiMem hl0 hj0 hj1 hpmuLo hpmuHi hscale hx0 hx1 htEq hlo
            rw [hpwLo] at hw0 hw1 hdis
            rw [hpwHi] at hz0 hz1 hdis
            have hθ0 : 0 ≤ (1 - x) * (s.wLo : ℝ) + x * (s.wHi : ℝ) :=
              add_nonneg (mul_nonneg (sub_nonneg.mpr hx1) (Rat.cast_nonneg.mpr hw0))
                (mul_nonneg hx0 (Rat.cast_nonneg.mpr hz0))
            have hθ1 : (1 - x) * (s.wLo : ℝ) + x * (s.wHi : ℝ) ≤ 1 := by
              have hw1R : (s.wLo : ℝ) ≤ 1 := by simpa using Rat.cast_le.mpr hw1
              have hz1R : (s.wHi : ℝ) ≤ 1 := by simpa using Rat.cast_le.mpr hz1
              have h1 := mul_le_mul_of_nonneg_left hw1R (sub_nonneg.mpr hx1)
              have h2 := mul_le_mul_of_nonneg_left hz1R hx0
              linarith
            exact SparseEnvelope.tilted_segment_bound row07.env TightShared.row9
              s.lo s.hi s.wLo s.wHi _ _ 0 x hx0 hx1 hv htEq hcap d7 d9 h7 h9 hθ0 hθ1
              (by simpa using hdis)
          | true =>
            simp only [hpair, ↓reduceIte] at hbandMem hcap
            obtain ⟨hw0, hw1, hz0, hz1, d9, d13, hdis, h9, h13⟩ :=
              actual_deductions_pair (by rfl) (by rfl) (by decide +kernel) (by decide +kernel)
                (List.mem_of_getElem? (i := 8) (by rfl))
                (List.mem_of_getElem? (i := 12) (by rfl))
                hslabsLen hslabsChain hcov09 hcov13 hmax09_1 le_rfl hp1 hred
                hbandMem hpLoMem hpHiMem hl0 hj0 hj1 hpmuLo hpmuHi hscale hx0 hx1 htEq hlo
            rw [hpwLo] at hw0 hw1 hdis
            rw [hpwHi] at hz0 hz1 hdis
            have hθ0 : 0 ≤ (1 - x) * (s.wLo : ℝ) + x * (s.wHi : ℝ) :=
              add_nonneg (mul_nonneg (sub_nonneg.mpr hx1) (Rat.cast_nonneg.mpr hw0))
                (mul_nonneg hx0 (Rat.cast_nonneg.mpr hz0))
            have hθ1 : (1 - x) * (s.wLo : ℝ) + x * (s.wHi : ℝ) ≤ 1 := by
              have hw1R : (s.wLo : ℝ) ≤ 1 := by simpa using Rat.cast_le.mpr hw1
              have hz1R : (s.wHi : ℝ) ≤ 1 := by simpa using Rat.cast_le.mpr hz1
              have h1 := mul_le_mul_of_nonneg_left hw1R (sub_nonneg.mpr hx1)
              have h2 := mul_le_mul_of_nonneg_left hz1R hx0
              linarith
            exact SparseEnvelope.tilted_segment_bound TightShared.row9 row13.env
              s.lo s.hi s.wLo s.wHi _ _ 0 x hx0 hx1 hv htEq hcap d9 d13 h9 h13 hθ0 hθ1
              (by simpa using hdis)
        push_cast at hsegBound
        have ha' : (0 : ℝ) < a := Rat.cast_pos.mpr ha
        have hv' := (le_div_iff₀ ha').mp hsegBound
        have he : (V + (b : ℝ) / a * t ^ 2) * a = (a : ℝ) * V + (b : ℝ) * t ^ 2 := by
          field_simp
        rw [he] at hv'
        linarith

end Grothe.LowerAnalytic.CoupledRows
