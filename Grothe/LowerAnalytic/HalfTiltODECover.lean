import Grothe.LowerAnalytic.HalfTiltODEFit
import Grothe.LowerAnalytic.HalfTiltODEColumns

/-!
# Coverage of the reference panels

A row shares a single polynomial model. Every accepted fit is checked
against it, including at the endpoints shared by consecutive panels.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Radial

open Set

def joins : ℚ → List Fit → Bool
  | _, [] => false
  | a, f :: fs => decide (f.lo ≤ a) && (decide (10 ≤ f.hi) || joins f.hi fs)

def panelsOK (d : Data) (ρ : ℚ) (fs : List Fit) : Bool :=
  let m := model ρ d.coeff
  aligned d.coeff && joins 0 fs && fs.all (fun f ↦ f.check m)

private theorem joins_cover {a : ℚ} {w : ℝ} {fs : List Fit} (hj : joins a fs = true)
    (hl : (a : ℝ) ≤ w) (hh : w ≤ 10) : ∃ f ∈ fs, w ∈ Icc (f.lo : ℝ) f.hi := by
  induction fs generalizing a with
  | nil => simp [joins] at hj
  | cons f fs ih =>
    simp only [joins, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at hj
    have hu : (f.lo : ℝ) ≤ w := le_trans (by exact_mod_cast hj.1 : (f.lo : ℝ) ≤ a) hl
    rcases le_total w (f.hi : ℝ) with hf | hf
    · exact ⟨f, List.mem_cons_self, hu, hf⟩
    rcases hj.2 with he | he
    · exact ⟨f, List.mem_cons_self, hu, hh.trans (by exact_mod_cast he)⟩
    obtain ⟨g,hg,hg'⟩ := ih he hf
    exact ⟨g, List.mem_cons_of_mem _ hg, hg'⟩

theorem panels_cover {d : Data} {ρ : ℚ} {fs : List Fit} {w : ℝ}
    (hc : panelsOK d ρ fs = true) (hw : w ∈ Icc (0 : ℝ) 10) :
    aligned d.coeff = true ∧
    ∃ f ∈ fs, w ∈ Icc (f.lo : ℝ) f.hi ∧ f.check (model ρ d.coeff) = true := by
  simp only [panelsOK, Bool.and_eq_true, List.all_eq_true] at hc
  obtain ⟨f,hf,hw'⟩ := joins_cover hc.1.2 (by simpa using hw.1) hw.2
  exact ⟨hc.1.1,f,hf,hw',hc.2 f hf⟩

end Grothe.LowerAnalytic.HalfTilt.Sector.Radial
