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
    let b : Box := ⟨750000,1000000,0,250000,0,500000,500000,1000000,250000,1000000⟩
    let f := 104791
    let g := 199485
    let bill := b.a*f + b.d*g
    let fee := 2 + f*f*U/(4*lower b.yl b.yh) + g*g*U/(4*lower b.vl b.vh)
    let paid := b.cash 123 + mid b.yl b.yh*f + mid b.vl b.vh*g
    b.a = 500001 ∧ b.d = 250001 ∧ b.value 123 = 78527 ∧
    b.owed = b.cash 123 + 43270727531 ∧
    2*b.cash 123 = 2*fee + bill + 192392817250 ∧
    paid = b.owed + fee + 9494444144 ∧
    paid + specLo (b.value 123) = b.owed + fee + bill + 9494672508 ∧
    leaf b (2+8*123+f*2^12+g*2^36) = true := by
  decide +kernel

end QuantumXY.Refined.Cert
