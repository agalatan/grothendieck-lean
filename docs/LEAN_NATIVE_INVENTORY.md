# Native source inventory

This inventory describes the native facts (`native_decide`) allowed for the single `Grothe` target: those of the lower
bound by family and module pattern, and those of the upper bound. The complete allowlist is
`data/axioms/native.txt`, read by `scripts/check_axioms.py`. The default report is `scratch/Axioms.lean`, with its
required declarations in `data/axioms/required.txt`; CI checks it on every pushed branch, and on the merged tree before
a pull request lands.

The proof-check workflow also audits `scratch/UpperAxioms.lean` against the allowlist of the upper proof
alone. It covers the 4-sine Cayley harmonic bound and wide reflected-tiger base SOS witness in
`Grothe/Upper/Rounding/Data/`, the sharded smoothed Cayley overlap table and sharded 82-mode wide-tiger overlap table in
`Grothe/Upper/Bivariate/`, and the mixed head check with the Parseval energy floors. Every disk-positivity check,
sub-arc circle-mean contour, and rational tail comparison reduces in the kernel.
[Run the upper-only audit](../README.md#building) · [Upper allowlist](../data/axioms/modes/upper.native.txt).

## Lower bound

Every native fact of the lower bound is one sequential exact computation; most of them sit in modules of their own, so
that Lake checks them in separate processes. The low-amplitude proof uses the native scalar certificates for
rows 01–07 and 10–14. Rows 08 and 09 use kernel-checked antiholomorphic Stein bounds. The low-amplitude proof
also uses the node-cap facts below. The exact dependencies are reported in `scratch/Axioms.lean`. Below, `KK` is the index of a cap row in `rowData` (`00`–`13`), `SS = KK + 1` the
number of its Stein row (`01`–`14`), `i` a node of its cap table and `J` a block of consecutive nodes or pieces.

| family | facts | module | what is checked | used by |
|---|---|---|---|---|
| row checks | `Grothe.Lower.certRowSS` | `Grothe/Lower/Cert/RowSS.lean` | `checkRow rowSS` (Stein nodes) or, for the rows 0.4 and 0.6, `checkSpecRow rowSS` (spectral nodes); `SS` is `01`–`07` or `10`–`14` | `tight_scalar_rows` (`Grothe/LowerAnalytic/LowerBoundTight.lean`), `Grothe/LowerAnalytic/SparseOuterRows.lean` |
| node caps: range facts | `Grothe.LowerAnalytic.rowKKAnchorRangeJJ` | `Grothe/LowerAnalytic/CapRowKK/AnchorRangeJJ.lean` | `rangeOKNu` over consecutive whole-fibre nodes (anchored and global) | `vertexCapsRowKK`, through `nodeCapNu_of_rangeOK` |
| node caps: coverage facts | `Grothe.LowerAnalytic.pieceCover_KKx<i>` | `Grothe/LowerAnalytic/CapPieces/CKKx<i>.lean` | `pieceCoverFastOK`: the pieces of a localised node cover the fibre space up to the symmetries of the potential | `nodeCap_KKx<i>`, through `pieceCoverOK_of_fast` |
| node caps: piece facts | `Grothe.LowerAnalytic.pieceRange_KKx<i>_<J>` | `Grothe/LowerAnalytic/CapPieces/RKKx<i>_<J>.lean` | `pieceRangeOKNu` over consecutive pieces of a localised node, on one grid | `nodeCap_KKx<i>`, through `pieceOneOKNu_of_range` |
| node caps: chord facts | `Grothe.LowerAnalytic.chordsOKRowKK` | `Grothe/LowerAnalytic/CapRowKK/Assembly.lean` | `chordOKLow`: the cap of every chord node of the row is above the chord of its two vertex nodes, at the vertex caps lowered by `10⁻¹²` | `capsRowKK`, through `nodeCaps_of_vertexCapsNu` |

The [perturbed cubic bound](../Grothe/LowerAnalytic/HalfTiltResult.lean) uses
[`Grothe.Lower.TiltPrice.nodes_checked`](../Grothe/Lower/HalfTiltNode.lean).
The same check verifies that the parsed row includes the node
$(0,610637245059/500000000000)$ for the zero trial.
For each of fourteen scales, this checks a full cover in the fourth-moment parameter,
the polynomial majorant over each chord and the tail, and the integrated price
at the endpoints of every cell. The [input](../data/half-tilt/README.md) contains
one quadratic and 39 weighted Stein tests. `TiltPrice.node` justifies the use
of the sharp first moment bound on the nonnegative linear coefficient.
The rectangle checks in
[`grid_bound`](../Grothe/Lower/HalfTiltGrid.lean) run in the Lean kernel.

The two [radial estimates](../Grothe/LowerAnalytic/RadialGame/Prices.lean)
use `Grothe.LowerAnalytic.RadialGame.schedules_checked`. Each estimate uses 1,680 consecutive
intervals of width $1/240$ in the squared radius. On each interval 24 rational bisection
steps propose a constant trial. If the squared visible modulus has lower bound $0<s\le1$,
a second bisection proposes a trial scaled by the perpendicular component of the remote cubic.
The [checker](../Grothe/LowerAnalytic/RadialGame/Checker.lean) needs only the price of
the selected trial. It bounds the signed sum with outward-rounded exponential differences and adds the tail
from $7$ to infinity. The pointwise, integration and energy inequalities use
only the standard Lean axioms.

The prescribed-radius comparisons use
[`Grothe.LowerAnalytic.HalfTilt.riceSamples_checked`](../Grothe/LowerAnalytic/HalfTiltCertified.lean).
It checks the rational intervals for 26 radii and fifteen triples.
The [integer rule](../Grothe/LowerAnalytic/HalfTiltInteger.lean) evaluates a
polynomial times a rounded exponential at rational nodes. Lean proves the
truncation, quadrature and rounding estimates separately. The fifteen nodes,
their weights and the bound on their moment errors are checked by the kernel
in [HalfTiltMoments](../Grothe/LowerAnalytic/HalfTiltMoments.lean).

The extended Row 6 comparison uses
[`Grothe.LowerAnalytic.HalfTilt.radial_checked`](../Grothe/LowerAnalytic/HalfTiltMesh.lean).
For each of five energy slabs it checks that the 861 intervals form a continuous
chain from zero to 32 ending at height zero. It checks the slope inequality
and both endpoint prices in every cell. The
[input data](../Grothe/LowerAnalytic/HalfTiltRadialData.lean) include signed
kernel enclosures. The [cross-section certificate](../Grothe/LowerAnalytic/HalfTiltSliceVerified.lean)
`Grothe.LowerAnalytic.HalfTilt.SliceParam.verified` verifies these enclosures
and the two standard endpoint tests for all three profiles. It uses a common
mesh of 3,265 radial cells, rational interval arithmetic, and integer square
roots. Lean proves the error bounds and the passage to integrals in
[HalfTiltSliceEnclose](../Grothe/LowerAnalytic/HalfTiltSliceEnclose.lean).
The sector reference calculation also uses
[`Sector.Radial.verified`](../Grothe/LowerAnalytic/HalfTiltRadialFits.lean)
for the initial values, damping signs and differential residuals of the radial fits.
[`Sector.Radial.panels_verified`](../Grothe/LowerAnalytic/HalfTiltODEPanels.lean)
checks the three angular polynomials on each panel and the coverage of $[0,10]$.
The [integer replay](../research/conjecture-K/code/half-tilt-codex-4db8/ode_data.py)
checks the numerical proposals independently of Lean.

The [sector comparison](../Grothe/LowerAnalytic/HalfTiltSectorCertified.lean)
uses three profiles, `six`, `seven` and `peak`. Each profile has three kinds of checks.

- The `_slabs` theorem checks the [small-amplitude and exterior slabs](../Grothe/LowerAnalytic/HalfTiltSectorPanelCheck.lean)
  by bounding two matrix polynomials on each slab.
- The `BlockJJ_checked` theorems check [affine bounds at rational vertices](../Grothe/LowerAnalytic/HalfTiltSectorPanelVertexCheck.lean).
  Lean regenerates a polar partition at each vertex, encloses the Fourier moments
  and checks both matrix inequalities after the symmetry adjustments.
- The `_grid` theorem checks the harmonic indices, the [strip partitions](../Grothe/LowerAnalytic/HalfTiltSectorPanelGrid.lean)
  and the interpolation inequalities. Lean proves the passage to the whole
  rectangle by convexity, including the first strip adjacent to the small-amplitude slabs.

The [proposal search](../research/conjecture-K/code/half-tilt-codex-4db8/generate_vertices.py)
uses floating-point optimization. The [Lean generator](../tools/gen_half_tilt.py)
renders the [stored inputs](../data/half-tilt/README.md) with integer and rational arithmetic.
CI compares its output byte for byte with the committed files. The independent replays for the
[slabs](../research/conjecture-K/code/half-tilt-codex-4db8/verify_panels.py),
[vertices](../research/conjecture-K/code/half-tilt-codex-4db8/verify_vertices.py)
and [grid](../research/conjecture-K/code/half-tilt-codex-4db8/verify_vertex_grid.py)
use integer and rational arithmetic. The Lean proofs check the committed proposals directly.

The lower bound also uses the [angular comparison](../Grothe/LowerAnalytic/RadialTail/Angular.lean)
verified by [`RadialTail.Angle.Table.checked`](../Grothe/LowerAnalytic/RadialTail/Verified.lean).
The [table](../Grothe/LowerAnalytic/RadialTail/Table.lean) generates and checks 2001 pairs
of bounds from the truncated series, 20000 radial bins with upward-rounded survival
probabilities and 389 nodes for the squared shift. The polynomial uses the first 12
terms of the diagonal series. The computation is sequential. The kernel checks the
direction of each rounding step, the interpolation argument and both tails.

Lean kernel-checks the spectral polynomial majorants and scale chords for `Grothe.Lower.certMassRow`.
The witness module took about four minutes to build on Linux with two CPUs available. The axiom
audit restricts both the mass certificate and `mass_law_bound` to Lean's three standard axioms.
`tools/gen_lower_data.py` generates the row certificates. `tools/gen_tail_caps.py` generates the node-cap facts and lists them in
`data/tail-caps/native.txt` ([CAPS.md](CAPS.md)). The node-cap facts take about 340 CPU-hours in all, dominated by the
piece facts; CI replays them from a verified build cache. No per-fact timing is recorded here.

## Upper bound

The upper bound of `main_bounds`, `K ≤ 1.4044638369`, comes from the bivariate mixture on the 22-bit 4-sine
sixth-order-loss quartic unit-disk Cayley cell map (`K_cut = 402`) and the 15-bit 3-harmonic phase-corrected 82-mode
wide dyadic reflected-tiger vortex map.
It uses the native checks `Grothe.Upper.Data.cayley_harm_ok`
(`Grothe/Upper/Rounding/Data/CayleyTCellData.lean`), `Grothe.Upper.Bivariate.cayley_tcell_rows_part0_ok`–`cayley_tcell_rows_part3_ok`
(`Grothe/Upper/Bivariate/CayleyShards/Table0Part0.lean`–`Table0Part3.lean`, assembled in `CayleySmoothedTable.lean`), `Grothe.Upper.Data.wide_tig_sos_ok`
(`Grothe/Upper/Rounding/Data/WideTigerData.lean`),
`Grothe.Upper.Bivariate.wide_tig_mu_part0_ok`–`wide_tig_mu_part3_ok` (`Grothe/Upper/Bivariate/WideTigerShards/Part0.lean`–`Part3.lean`, assembled in `WideTigerOverlap.lean`), and
`Grothe.Upper.Bivariate.budgets_ok` (`Grothe/Upper/Bivariate/Head.lean`) (`data/axioms/modes/upper.native.txt`).
