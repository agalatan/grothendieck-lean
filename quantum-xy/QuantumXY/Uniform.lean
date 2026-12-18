import QuantumXY.GlobalGain
import QuantumXY.LeafSound
import QuantumXY.TreeSound
import QuantumXY.FullCover

namespace QuantumXY.Refined

/-- The covariance witnesses exist throughout the real domain, in either orientation. -/
theorem uniform : Uniform := by
  have h : Cert.Valid Cert.root := Cert.Cover.valid Cert.leaf_sound Cert.full_cover
  intro t y v q r ht ht' hy hy' hv hv' hq hr hm hb hb' hc hc'
  rcases le_total r q with hq' | hr'
  · exact Cert.ordered h ht ht' hy hy' hv hv' hq hr hq' hm hb hb' hc hc'
  · apply Paid.symm
    exact Cert.ordered h ht ht' hv hv' hy hy' hr hq hr'
      (by rwa [mul_comm r q, mul_comm v y]) hb' hb hc' hc

end QuantumXY.Refined

namespace QuantumXY.Refined.Cert

/-- All scaled values and slacks in the worked example of the paper. -/
theorem worked_leaf :
    let b : Box := ⟨375000,500000,125000,250000,0,250000,375000,500000,83333,250000⟩
    let f := 65019
    let g := 195057
    let bill := b.a*f + b.d*g
    let fee := 2 + f*f*U/(4*lower b.yl b.yh) + g*g*U/(4*lower b.vl b.vh)
    let paid := b.cash 86 + mid b.yl b.yh*f + mid b.vl b.vh*g
    b.a = 463255 ∧ b.d = 166667 ∧ b.value 86 = 59422 ∧
    b.owed = b.cash 86 + 41171801880 ∧
    2*b.cash 86 = 2*fee + bill + 55863154398 ∧
    paid = b.owed + fee + 98046335 ∧
    paid + specLo (b.value 86) = b.owed + fee + bill + 98892471 ∧
    leaf b (2+8*86+f*2^12+g*2^36) = true := by
  decide +kernel

end QuantumXY.Refined.Cert
