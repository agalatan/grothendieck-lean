/-
Copyright (c) 2026 Alin Galatan. Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alin Galatan
-/
import Haagerup.TigerModes
import Haagerup.GammaChecks
import Haagerup.ChiExpected
import Haagerup.ChiDegrees
import Haagerup.ChiTable
import Haagerup.ChiGamma

/-!
# Certification of both interval tables

The reflected table matches the integer interval algorithm exactly. For
the smoothed map the head bound uses only parity and containment of each
true energy in the corresponding interval.
-/
set_option warningAsError true

namespace Haagerup.Data
open HaagerupKernel HaagerupKernel.Cell

set_option maxRecDepth 8192 in
/-- All 251 intervals match the original reflected-pair evaluator. -/
theorem tig_mu_ok : tigMuCheck tigCreArr tigCimArr tigMuList = true :=
  TigerBatch.sufficient TigerBatch.rows TigerBatch.rows_ok (by decide +kernel)

open ChiPacked SmoothCoeffs in
/-- All the smoothed energies required by the head certificate. -/
theorem tcell_rows_ok :
    let ct := ((23187 : ℕ) : ℝ) / (24245 : ℕ)
    let st := ((7084 : ℕ) : ℝ) / (24245 : ℕ)
    let se := ((87841 : ℕ) : ℝ) / (98209 : ℕ)
    let ce := ((43920 : ℕ) : ℝ) / (98209 : ℕ)
    let G := (memLp_smoothMap ct st se ce (measurable_cellFn tcellCreArr tcellCimArr)
      (norm_cellFn_le tcell_sos_ok)).toLp (smoothMap ct st se ce (cellFn tcellCreArr tcellCimArr))
    (∀ p : ℕ × ℕ, (p.1+p.2)%2 = 0 → energy G p = 0) ∧
    ∀ row ∈ tcellRows, ∀ e ∈ row.2, mem (energy G (e.1,row.1)) e.2 := by
  have he : Matches tcellCreArr tcellCimArr (SmoothPacking.E Lag.W Cr Ci) :=
    SmoothPacking.matches_of_stripes Lag.W Lag.hw _ _ Cr Ci hCr hCi hr hi
  have hs := samples_of_stripes Lag.W Lag.hw he SmoothGamma.gamma_ok
  simp only [Nat.cast_ofNat]
  exact table_sound tcell_sos_ok hs degrees_ok rows_ok

end Haagerup.Data
