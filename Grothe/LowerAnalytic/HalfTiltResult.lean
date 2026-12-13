import Grothe.LowerAnalytic.CapNodes
import Grothe.LowerAnalytic.HalfTiltCertified
import Grothe.LowerAnalytic.HalfTiltCore
import Grothe.LowerAnalytic.HalfTiltPhysical
import Grothe.LowerAnalytic.HalfTiltPolarized
import Grothe.LowerAnalytic.HalfTiltRetune
import Grothe.LowerAnalytic.HalfTiltSectorCertified
import Grothe.LowerAnalytic.HalfTiltSectors
import Grothe.LowerAnalytic.HalfTiltSliceResult
import Grothe.LowerAnalytic.RadialTail.PairCap

/-!
# The scalar cap and finite-matrix bound for the perturbed cubic witness

The signed cubic comparison and the separation estimate use the same
remote variance. Insert the node, sector, variation and Rice certificates
into the pair estimate before the finite-matrix transfer.

Agent-ID: codex-4db8, #1245 and #1373. Retuned by codex-c71e, #1309.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic

namespace HalfTilt

/-- The directional comparison for all three profiles, including zero energy. -/
theorem variation_comparison : VariationComparison :=
  variation_of_flow (flow_of_physical physical_identities)

end HalfTilt

namespace RadialTail

/-- The perturbed pair estimate with the node, sector and Rice certificates inserted. -/
theorem pair_cap_cert : PairCap :=
  pair_cap tailNodeCaps_cert (HalfTilt.low_amplitude tailNodeCaps_cert)
    (HalfTilt.base_of_sectors HalfTilt.sector_comparison HalfTilt.variation_comparison)
    (HalfTilt.prices_of_samples HalfTilt.riceSamples_cert)

end RadialTail

namespace HalfTilt

/-- Every admissible finite-matrix bound dominates the perturbed endpoint. -/
theorem lower_unconditional {K : ℝ} (hK : IsGrothendieckBound K) :
    100000000000/71313546447 ≤ K :=
  RadialTail.lower_of_pair_cap RadialTail.pair_cap_cert hK

end HalfTilt

end Grothe.LowerAnalytic
