import Grothe.Lower.Cert.Row06

/-!
# Row 06 with a second quadratic price above scale 0.225

The existing row certificate supplies the entire cover and both endpoint estimates
on each chord. We keep the original affine interpolant even on a chord crossing
the cutoff. Only the interval on which its quadratic remainder is maximized changes.

Agent-ID: codex-a6e3 · #1251
-/

open MeasureTheory

namespace Grothe.Lower

variable {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω} [IsProbabilityMeasure μ]
  {U : Ω → ℝ} {x σ : ℝ} {Ψ : ℝ → ℝ}

namespace Row06Reserve

def start : ℚ := 225 / 1000
def coeff : ℚ := 10825 / 10000
def ceiling : ℚ := 1308946 / 1000000

def restrictedMax (v0 v1 D s0 s1 : ℚ) : ℚ :=
  let m := (v1 - v0) / (s1 - s0)
  quadMax (v0 - m * s0) m (-D) (max s0 start) s1

def pieceOK (l h : ℚ) (pc : Piece) : Bool :=
  decide (pc.hi < start) ||
    match pc with
    | .rect _ => false
    | .chord p n =>
      decide (restrictedMax (nodeW p l h) (nodeW n l h) coeff p.sigma n.sigma ≤ ceiling)

def cellOK (c : XCell) : Bool := c.pieces.all (pieceOK c.xlo c.xhi)

/-- All rectangles are below the cutoff. Every chord meeting the reserve interval
passes the second price test on its intersection with that interval. -/
theorem checked : row06.cellList.all cellOK = true := by native_decide

private theorem restricted_bound (v0 v1 D s0 s1 : ℚ) (h : s0 < s1) (s : ℝ)
    (h0 : (s0 : ℝ) ≤ s) (h1 : s ≤ s1) (hcut : (start : ℝ) ≤ s) :
    ((s1 : ℝ) - s) / (s1 - s0) * v0 + (s - s0) / (s1 - s0) * v1 - D * s ^ 2
      ≤ (restrictedMax v0 v1 D s0 s1 : ℚ) := by
  have hd : (s1 : ℝ) - s0 ≠ 0 := sub_ne_zero.2 (by exact_mod_cast h.ne')
  have hlo : ((max s0 start : ℚ) : ℝ) ≤ s := by simpa using max_le h0 hcut
  have hq := quadVal_le_quadMax (v0 - (v1 - v0) / (s1 - s0) * s0) ((v1 - v0) / (s1 - s0)) (-D)
    (max s0 start) s1 s hlo h1
  have e : ((v0 - (v1 - v0) / (s1 - s0) * s0 : ℚ) : ℝ) + ((v1 - v0) / (s1 - s0) : ℚ) * s
      + ((-D : ℚ) : ℝ) * s ^ 2
      = ((s1 : ℝ) - s) / (s1 - s0) * v0 + (s - s0) / (s1 - s0) * v1 - D * s ^ 2 := by
    push_cast
    field_simp
    ring
  rw [e] at hq
  exact hq

private theorem bound {r : Row} (hr : checkRow r = true) (hcheck : r.cellList.all cellOK = true)
    (hM : Moments μ U x) (hS : SteinCut μ U) (hΨ : CapsHold Ψ r.nodeList r.smax)
    (h0 : (start : ℝ) ≤ σ) (h1 : σ ≤ (r.delta : ℝ) * ρ)
    (hf : Integrable (fun ω => Ψ (σ * √(U ω))) μ) :
    (∫ ω, Ψ (σ * √(U ω)) ∂μ) - (coeff : ℝ) * σ ^ 2 ≤ ceiling := by
  simp only [checkRow, allPar_eq, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true] at hr
  obtain ⟨⟨⟨-, hmesh⟩, hchain⟩, hcells⟩ := hr
  obtain ⟨c, hc, hc1, hc2⟩ :=
    chainTo_sound XCell.xlo XCell.xhi r.cellList 0 xMax hchain x (by simpa using hM.x0) hM.x1
  have hcell := hcells c hc
  simp only [checkCell, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true] at hcell
  obtain ⟨⟨⟨hx0, hcover⟩, hpieces⟩, hnodes⟩ := hcell
  have hzero : 0 ≤ σ := le_trans (by norm_num [start]) h0
  obtain ⟨pc, hpc, hlo, hhi⟩ :=
    chainTo_sound Piece.lo Piece.hi c.pieces 0 (r.delta * ρ) hcover σ
      (by simpa using hzero) (by push_cast; exact h1)
  have hc' : c.pieces.all (pieceOK c.xlo c.xhi) = true := List.all_eq_true.mp hcheck c hc
  have hok := List.all_eq_true.mp hc' pc hpc
  have hold := hpieces pc hpc
  have hncut : ¬pc.hi < start := not_lt.mpr (Rat.cast_le.mp (h0.trans hhi))
  simp only [pieceOK, Bool.or_eq_true, decide_eq_true_eq] at hok
  have htest := hok.resolve_left hncut
  simp only [XCell.pieces, List.mem_append, List.mem_map] at hpc
  rcases hpc with ⟨r', -, rfl⟩ | ⟨⟨p, n⟩, hpn, rfl⟩
  · exact Bool.false_ne_true htest |>.elim
  · simp only [checkPiece, chordOK, Bool.and_eq_true, decide_eq_true_eq] at hold
    have hlt : p.sigma < n.sigma := hold.1
    have hq : restrictedMax (nodeW p c.xlo c.xhi) (nodeW n c.xlo c.xhi) coeff
        p.sigma n.sigma ≤ ceiling := of_decide_eq_true htest
    obtain ⟨hp, hn⟩ := List.of_mem_zip hpn
    obtain ⟨hTp, hpσ⟩ := node_tb μ hM hS hΨ r.vs hmesh c.bank p (hnodes p hp)
      c.xlo c.xhi hx0 hc1 hc2
    obtain ⟨hTn, -⟩ := node_tb μ hM hS hΨ r.vs hmesh c.bank n
      (hnodes n (List.mem_of_mem_tail hn)) c.xlo c.xhi hx0 hc1 hc2
    change (p.sigma : ℝ) ≤ σ at hlo
    change σ ≤ (n.sigma : ℝ) at hhi
    have hI := (TB.chord hΨ.convex _ _ σ _ _ (by exact_mod_cast hpσ.le) (by exact_mod_cast hlt)
      hlo hhi hTp hTn).integral hf
    have hlim := restricted_bound (nodeW p c.xlo c.xhi) (nodeW n c.xlo c.xhi) coeff
      p.sigma n.sigma hlt σ hlo hhi h0
    exact (sub_le_sub hI le_rfl).trans (hlim.trans (Rat.cast_le.mpr hq))

end Row06Reserve

/-- The second row-06 cap at every scale from 0.225 through the end of the row. -/
theorem row06_reserve (hM : Moments μ U x) (hS : SteinCut μ U)
    (hΨ : CapsHold Ψ row06.nodeList row06.smax) (h0 : 225 / 1000 ≤ σ)
    (h1 : σ ≤ (row06.delta : ℝ) * ρ) (hf : Integrable (fun ω => Ψ (σ * √(U ω))) μ) :
    (∫ ω, Ψ (σ * √(U ω)) ∂μ) ≤ 1308946 / 1000000 + (10825 / 10000) * σ ^ 2 := by
  have h := Row06Reserve.bound certRow06 Row06Reserve.checked hM hS hΨ
    (by simpa [Row06Reserve.start] using h0) h1 hf
  simpa only [Row06Reserve.coeff, Row06Reserve.ceiling, Rat.cast_div, Rat.cast_ofNat]
    using sub_le_iff_le_add.mp h

end Grothe.Lower
