import QuantumXY.GlobalGain
import QuantumXY.LeafSound
import QuantumXY.TreeSound
import QuantumXY.FullCover

namespace QuantumXY.Refined

/-- The triplet witnesses exist throughout the real domain, in either orientation. -/
theorem uniform : Uniform := by
  have h : Cert.Valid Cert.root := Cert.Cover.valid Cert.leaf_sound Cert.full_cover
  intro t y v q r ht ht' hy hy' hv hv' hq hr hm hb hb' hc hc'
  rcases le_total r q with hq' | hr'
  · exact Cert.ordered h ht ht' hy hy' hv hv' hq hr hq' hm hb hb' hc hc'
  · apply Clears.symm
    exact Cert.ordered h ht ht' hv hv' hy hy' hr hq hr'
      (by rwa [mul_comm r q, mul_comm v y]) hb' hb hc' hc

end QuantumXY.Refined

namespace QuantumXY.Refined.Cert

/-- A point test for the triplet payment, with the triangle parameters of the paper. -/
theorem worked_leaf :
    let b : Box := ⟨1500000,1500000,500000,500000,500000,500000,500000,500000,500000,500000⟩
    let code := 2+8*269+350000*2^54+350000*2^74
    b.value 269 = 234863 ∧ b.owed = 629979000000 ∧ b.cut 269 = 97249142563 ∧
    b.cash 269 = 109962142563 ∧ b.reserve = 61610000000 ∧
    specLo (b.value 269) = 485158847730 ∧ leaf b code = true := by
  decide +kernel

end QuantumXY.Refined.Cert
