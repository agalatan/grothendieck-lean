# The constants

This page states every bound on the complex Grothendieck constant $K = K_G^{\mathbb C}$ that this repository
proves, exactly as Lean states it, and explains the other numbers that appear in the sources and documents.
`scripts/check_constants.py` reads the two bounds from `main_bounds` and the exact values behind them from
`Grothe.Upper.bound` and the `endpoint_eq` of the lower certificate that the proof of `main_bounds` uses. It checks that each bound is the outward rounding of its
exact value, and that this page and the other documents state them.

## The current bounds

$$1.4020554349 < K \le 1.4044916624 < 1/\gamma^\dagger = 1.40457593\ldots$$

| | decimal | exact rational in Lean | theorem | file |
|---|---|---|---|---|
| lower bound (strict) | `1.4020554349` | `14020554349 / 10000000000` | `Grothe.Statement.main_bounds`, first part | `Grothe/MainResult.lean` |
| upper bound (weak, $\le$) | `1.4044916624` | `14044916624 / 10000000000` | `Grothe.Statement.main_bounds`, second part; `Grothe.Upper.constant_le` | `Grothe/MainResult.lean`, `Grothe/Upper/Result.lean` |
| Haagerup's value (strict) | `1.40457593…` | `1 / gammaDagger` | `Haagerup.constant_lt_inv_gammaDagger` (article's package) | `haagerup-article/anc/` |

`main_bounds` reads

```lean
theorem main_bounds :
    (14020554349 / 10000000000 : ℝ) < complexGrothendieckConstant ∧
      complexGrothendieckConstant ≤ 14044916624 / 10000000000
```

It has no hypotheses. Its axioms are Lean's three standard ones and `native_decide` facts that are all among those
listed in `data/axioms/native.txt` (the list covers every headline theorem of the repository); the set for this
theorem is what `#print axioms Grothe.Statement.main_bounds` prints (`scratch/Axioms.lean`).

Each bound is the rounding of an exact value that Lean also states.

| | exact value | decimal | theorem | rounding |
|---|---|---|---|---|
| lower endpoint ($\le K$) | `1000000000000 / 713238560401` | $1.402055434913356017\ldots$ | `Grothe.Statement.first_chaos_endpoint` | strictly downward (`Grothe.Lower.FirstChaos.rounded_lt`) |
| upper bound ($K \le$) | $10^{30}/712001378723155619425487648057$ | $1.404491662352279832\ldots$ | `Grothe.Upper.bound` | up to ten decimals (`Grothe.Upper.constant_le`) |

**What the bounds say for one matrix.** For a finite complex matrix $A$ let $C(A)$ be the supremum of
$\lvert\sum a_{ij}\overline{\varepsilon_i}\delta_j\rvert$ over unimodular scalars and $V(A)$ the supremum of
$\lvert\sum a_{ij}\langle x_i,y_j\rangle\rvert$ over unit vectors of a complex Hilbert space
(`scalarOpt`, `vectorOpt` in `Grothe/Statement.lean`). A number $K$ is a *Grothendieck bound* (`IsBound K`) if
$V(A)\le K\,C(A)$ for every $A$, and $K_G^{\mathbb C}$ is the infimum of the Grothendieck bounds.

- Upper bound: `Grothe.Upper.bound : IsBound ((10 : ℝ) ^ 30 / 712001378723155619425487648057)`. For every finite
  complex matrix, $V(A)\le [10^{30}/712001378723155619425487648057]\,C(A)$.
- Lower bound: every Grothendieck bound is at least the lower endpoint; for every $K$ below the endpoint some
  matrix has $V(A) > K\,C(A)$.

## Haagerup's value

$\gamma^\dagger=\int_0^{\pi/2}\cos^2 t\,(1+\sin^2 t)^{-1/2}\,dt = 0.711958659\ldots$, and $1/\gamma^\dagger = 1.404575934\ldots$
is the value Haagerup proposed for $K$ in 1987. The comparison $K < 1/\gamma^\dagger$ is proved in the article's package [`haagerup-article/anc`](../haagerup-article/anc), `Haagerup.constant_lt_inv_gammaDagger` (from
its own bound and $0.711958633 < \gamma^\dagger < 0.711958683$); the main target does not define $\gamma^\dagger$.

The upper bound is below Haagerup's value by about $8.43\cdot10^{-5}$. Haagerup's own 1987 theorem is the weaker
bound $K < 1.40490913\ldots$

## Behind the lower bound

Let $T_0=P_{1,0}-(191/250)P_{2,1}+(47/2000)(I-P_{1,0}-P_{2,1})$. The witness is
$T=(1-w)T_0+wP_{1,0}$. Its vector payoff tends to one, so its scalar cap $B$ gives $K\ge 1/B$.
[Payoff and transfer](../Grothe/LowerAnalytic/FirstChaosProfile.lean) · [Exact endpoint](../Grothe/Lower/Cert/FirstChaos.lean).

| Quantity | Exact value | Role |
|---|---|---|
| $w$ | $2639/10000000$ | weight on the first-chaos projector |
| $\hat\varepsilon,\hat\nu$ | $25/31,\ 47/1953$ | normalized coefficients of the original identity-tail rows |
| $B$ | `713238560401 / 1000000000000` | physical scalar cap |
| $1/B$ | `1000000000000 / 713238560401` | exact lower endpoint in `Grothe.Lower.FirstChaos.endpoint` |

For $h=(f+g)/2$, $k=(f-g)/2$ and $t=\|P_{1,0}h\|$, the first-chaos payoff is $t^2-\|P_{1,0}k\|^2$.
The certificate bounds the sum of the original normalized row payoff and the $t^2$ term with their retuned coefficients.
Below $t=2043/2560$, the original amplitude segments cover the range. On $[2043/2560, 41/50]$, rows `0.82` (`row06`) and `0.83` (`row07`) are coupled on the nineteen common fourth-excess intervals; on $[41/50, 27/32]$, rows `0.83` (`row07`) and `0.845` (`row09`) are coupled; and on $[27/32, 8862269255/10^{10}]$, rows `0.845` (`row09`) and `0.885` (`row13`) are coupled in the same way, with the sharp remote cubic energy cap $\tau^2 + t^2 \le \pi/4$ (`BufferedCubicRadius.pres_sq_add_tOf_sq_le_pi_div_four`) bounding both the residual-scale cutoffs and the tangent Rice energy gains up to $\sqrt\pi/2 < 8862269255/10^{10}$.

Across the nineteen synchronized shape intervals, dilating verified plain Stein polynomials from `RowData06`, `RowData07`, `RowData09`, and `RowData13` and pricing their linear first-moment term at the sharp cubic radius upper bound `muHi = 8862269255 / 10^{10}` (`SparseStein.Plan.pricedAt`) supplies dense expectation chords, combined on `row09` with its tightened antiholomorphic Stein knots. The outward integer grid checker verifies every stop band and endpoint weight, while $\tau^2 \le \pi/4 - t^2$ certifies both the scale cutoffs (`tauSqSharp`) and tangent energy pricing (`tauSqTang`) on peak segments. Concavity of the two-row Schur complement (`pairGainGen_concave`) interpolates the gate surplus between segment endpoints. [Buffered PVD and sharp Rice cap](../Grothe/LowerAnalytic/BufferedCubicRadius.lean) · [Coupled soundness](../Grothe/LowerAnalytic/CoupledRows/Soundness.lean) · [Coupled envelope](../Grothe/LowerAnalytic/CoupledRows/Envelope.lean) · [Mixed amplitude profile](../Grothe/LowerAnalytic/FirstChaosProfile.lean).

The mass row uses $\lambda=1/2$, $c=2\hat\nu+\lambda=2141/3906$ and $\delta=3/4$.
At witness scale $\tau$, its potential $\varphi_c(\tau v/\delta)$ changes from quadratic to affine
at $v=c\delta/(\hat\varepsilon\tau)$. Lean checks both branches in the kernel. [Mass-row certificate](../Grothe/Lower/Cert/MassRow.lean).

## Behind the upper bound

The certificate mixes bivariate closed-form rational-Chebyshev algebraic unit-disk Cayley cell channels (`cayleyTCellRows` at Pythagorean parameters `(924825/968633, 288008/968633)` and `(145435/165037, 78012/165037)`, and `cayleyTCellRows2` at `(23187/24245, 7084/24245)` and `(87841/98209, 43920/98209)`, 251 head terms each, from `2,800` integer harmonic coefficients on a `160 × 160` dyadic mesh in `Grothe/Upper/Rounding/Data/CayleyTCellData.lean` with second-coordinate polynomials `Q(X)` of degree up to `40` in `X = t^2` and `Q(0) = 0`), extended multi-term phase rounding (`phaseMuList 881`, 881 head terms), and three wide non-uniform dyadic 32-bit reflected-tiger vortex channels (`wideTigMuList` on `112 × 144 × 64`, `mCenter = 31`, `aMax = 33`, 251 head terms) in `Grothe/Upper/Bivariate/`. Taking absolute values after mixing all interval heads preserves signed cancellation, and every disk positivity check, piecewise-`j` sub-arc Hardy circle budget, and rational tail comparison after Parseval head-energy subtraction (`headParsevalLo`) reduces in Lean's kernel.

| quantity | exact value | Lean declaration |
|---|---|---|
| target slope | `1` | `Bivariate.center` |
| weighted head deviation | at most `287998562460740 / 10^15` | `Bivariate.head_ok` |
| weighted sum of the tail caps | `58816104380574512351943 / 10^30` | weighted error in `Bivariate.residual` |
| total residual | `287998621276844380574512351943 / 10^30` | `Bivariate.residual_eq` |
| transfer factor | `10^30 / 712001378723155619425487648057` | `Grothe.Upper.Bivariate.isBound`, `Grothe.Upper.bound` |
| bound rounded upward | `14044916624 / 10000000000` | `Grothe.Upper.constant_le`, `main_bounds` |

The analytic realization, algebraic unit-disk Cayley identity, kernel-checked Taylor-model sub-arc contour budgets, Parseval tail subtraction, and variable-cutoff transfer use Lean's kernel. The native checks `Grothe.Upper.Data.cayley_harm_ok`, `Grothe.Upper.Bivariate.cayley_tcell_rows_ok`, `Grothe.Upper.Bivariate.cayley_tcell_rows2_ok`, `Grothe.Upper.Data.wide_tig_sos_ok`, `Grothe.Upper.Bivariate.wide_tig_mu_ok`, and `Grothe.Upper.Bivariate.budgets_ok` verify the closed-form Cayley harmonic bound, both smoothed Cayley cell overlap tables, the 32-bit wide reflected-tiger SOS and overlap tables, and the weighted interval head, Parseval energy floors, and head lengths from their definitions. [Parameters](../Grothe/Upper/Bivariate/Parameters.lean) · [Cayley cell data](../Grothe/Upper/Rounding/Data/CayleyTCellData.lean) · [Cayley smoothed table](../Grothe/Upper/Bivariate/CayleySmoothedTable.lean) · [Wide tiger overlap](../Grothe/Upper/Bivariate/WideTigerOverlap.lean) · [Contour checks](../Grothe/Upper/Bivariate/ContourChecks.lean) · [Head comparison](../Grothe/Upper/Bivariate/Head.lean) · [Transfer theorem](../Grothe/Upper/Bivariate/Bound.lean).

## Other numbers you will meet

None of these is the current bound.

The [retained cubic comparison](../research/conjecture-K/sources/half-tilt-codex-4db8/PROOF.txt)
uses a joint coefficient of $13/50$ up to remote energy $8/125$. For the witness with
$\varepsilon=94/125$, the [clipped trial](../research/conjecture-K/sources/half-tilt-codex-4db8/CONSUMER.txt)
gives a cap of $0.713245$ on $[0.80553,0.840]$. This research calculation uses the
six-sector estimate in §7.5.17. Its Lean reduction takes the analytic estimates as hypotheses.

At $\varepsilon=7519/10000$ the [global cubic comparison](../research/conjecture-K/sources/half-tilt-codex-4db8/GLOBAL.txt)
gives the cap $142633/200000$ and reciprocal $200000/142633>1.4022$.
The [Lean reduction](../Grothe/LowerAnalytic/HalfTiltResult.lean) `HalfTilt.lower_of_comparisons`
assumes [`SphereComparison`](../Grothe/LowerAnalytic/HalfTiltAligned.lean) at 14 fixed
remote radii and [`ProfileComparison`](../Grothe/LowerAnalytic/HalfTiltFixed.lean)
for nine profile bands. The further reduction `HalfTilt.lower_of_sectors` proves both
from two analytic estimates on [six coefficients and a first variation](../Grothe/LowerAnalytic/HalfTiltSectors.lean).
The [Rice certificate](../Grothe/LowerAnalytic/HalfTiltCertified.lean) supplies all the Gaussian prices.
For the sector inequality, [`sector_iff_core`](../Grothe/LowerAnalytic/HalfTiltCore.lean)
restricts the translation to $[0,10]$ and the squared perturbation norm to $[0,64]$.
For the first variation, [`RadialEnclosures.joint`](../Grothe/LowerAnalytic/HalfTiltProduct.lean)
proves the Row 6 probe estimate with factor $0.274$ on $[0.064,0.098]$.
[`SliceParam.kernel_estimates`](../Grothe/LowerAnalytic/HalfTiltSliceResult.lean)
supplies the signed enclosures and the standard comparison with factor $0.26$
up to $0.064$. [`physical_identities`](../Grothe/LowerAnalytic/HalfTiltPhysical.lean)
proves the Gaussian identities for these kernels. The only outstanding
comparison for `HalfTilt.lower_of_sector` is the six-sector inequality.
The [normalized domain](../Grothe/LowerAnalytic/HalfTiltSectorRectangle.lean) is
$0\le w\le 10$, $0\le s\le 4.8$ and a unit vector in $\mathbb R^{10}$.
For $s\ge 0.05$, the [reference fit](../Grothe/LowerAnalytic/HalfTiltODEReference.lean)
uses radial error $2^{-27}$ times the specified weight and angular error $2^{-25}$
per fitted polynomial. Together these cost at most $0.001s^2$ in the reference and
its two responses, leaving $0.999s^2$ for the comparison with the cost.
`HalfTilt.exterior_bound` proves the cap unconditionally for $t\le 0.75881$ and $t\ge 0.88175$.

| number | what it is | where |
|---|---|---|
| `1.4044933607` | an earlier upper bound of this repository: the closed-form Cayley and vortex-tiger certificate before full SLP co-optimization of all Cayley and wide-tiger preprocessors (#1088), $10^{30}/712000517754988500304244238354 = 1.4044933606974\ldots$ rounded up to ten decimals | git history |
| `1.4044934005` | an earlier upper bound of this repository: the first closed-form Cayley and vortex-tiger certificate (#1000) with its original sub-arc contours (561 contour shards), $10^{30}/712000497586255998863530726815 = 1.4044934004822\ldots$ rounded up to ten decimals | git history |
| `1.404549571` | an earlier upper bound of this repository: the resmoothed bivariate mixture before the wide dyadic reflected-tiger map (#962), $10^{30}/711972023533048975195531512839 = 1.4045495706947\ldots$ rounded up to nine decimals | git history |
| `1.404550522` | an earlier upper bound of this repository: the unresmoothed bivariate mixture certificate, $10^{30}/711971541341811014386385764712 = 1.4045505219427\ldots$ rounded up to nine decimals | git history |
| `1.404554025` | an earlier upper bound of this repository: the initial twelve-preprocessor bivariate certificate (#856), $10^{27}/711969765819834623238463058 = 1.4045540246340\ldots$ rounded up to nine decimals | git history |
| `1.404556392` | an earlier upper bound of this repository: the angular-selector mixture, $10^{27}/711968565817136711740669035 = 1.4045563919697\ldots$ rounded up to nine decimals | `Grothe.Upper.Selector.isBound`, archived in `abandonware/Grothe/Upper/Selector/Bound.lean` |
| `1.4020548774` | an earlier lower bound of this repository: coupled rows `07`, `09`, and `13` from $t = 2133/2560$ at weight $737/2500000$ before pricing dilated Stein plans at `muHi > √π/2` and coupling `(row06, row07)` on $[2043/2560, 41/50]$, $1/B = 250000000000/178309710993 = 1.4020548774812\ldots$ | git history |
| `1.4020514547` | an earlier lower bound of this repository: coupled rows `07`, `09`, and `13` at weight $3947/10000000$ before the all-buffer PVD sharp remote cubic energy cap $\tau^2 + t^2 \le \pi/4$, $1/B = 1000000000000/713240585153 = 1.4020514547492\ldots$ | git history |
| `1.4020271923` | an earlier lower bound: the first-chaos retuning at weight $9856587/200000000000$ before coupling rows `07`, `09`, and `13`, $1/B = 1000000000000/713252927947$ | [earlier retuned Rice replay](../research/identity-tail/PRICED_RICE.md) |
| `1.4020253021` | an earlier lower bound: the first-chaos retuning at weight $391473741/6250000000000$, $1/B = 500000000000/356626944773$, before the retuned row shares of #906 | git history |
| `1.4020238808` | an earlier lower bound: the first-chaos retuning before it used both physical prices (#886) | git history |
| `1.4020221627` | an earlier lower bound of this repository: the identity-tail witness with transported Stein cuts and the amplitude envelope, $1/B = 25000000000000/17831387166289$ | `Grothe.Lower.SparseEnvelope.endpoint_eq` |
| `1.4020110501` | earlier endpoint of the identity-tail witness with the original two Stein chord tables and their common gate, $1/B=4000000000000/2853044560237$ | [original profile and replay](../research/identity-tail/COUPLED_STEIN.md) |
| `1.4019156097` | an earlier lower bound of this repository: the sharp envelope of the scalar rows with the common Gaussian gate of rows `0.835` and `0.845` (gain $243/10^8$, $1/B = 1.401915609708473171\ldots$) | [archived Lean certificate](https://github.com/agalatan/grothendieck-lean/blob/8c08cc4285123b688dbc5f6a796c0fe78a0509b1/Grothe/Lower/Cert/SharedGate.lean) |
| `1.40191478` | an earlier lower bound of this repository: the shared gate with its first parameters (gain $2/10^6$) | git history |
| `1.4019109461` | an earlier lower bound of this repository: the sharp envelope alone, $1/((1-\nu)\hat B_*+\nu) = 1.401910946113565640\ldots$ | [archived Lean certificate](https://github.com/agalatan/grothendieck-lean/blob/8c08cc4285123b688dbc5f6a796c0fe78a0509b1/Grothe/Lower/Cert/SharpEnvelope.lean) |
| `1.40191` | an earlier lower bound of this repository, $1.40191 < K$: the same witness and rows with an envelope of fixed mixtures, $B_{\mathrm{env}} = 7064131/10^7$ and $1/B = 1.4019103\ldots$ | [archived Lean certificate](https://github.com/agalatan/grothendieck-lean/blob/9c82551ea8d4c744be71ff29999d547cb2adcb84/Grothe/LowerAnalytic/LowerBound.lean) |
| `1.4018` | the design target of the lower certificate | `research/identity-tail/` |
| `1.401700322371` | an earlier lower bound, from the witness $\varepsilon = 1891/2500$ without identity tail | history in `research/` |
| `1.40455741` | an earlier upper bound of this repository: the older certificate's value $1/(c-\delta) = 1.4045574031\ldots$ rounded up to eight decimals | [archived Lean certificate](https://github.com/agalatan/grothendieck-lean/blob/9c82551ea8d4c744be71ff29999d547cb2adcb84/Grothe/UpperSix/Haagerup/CertCheck.lean) |
| `1.40456` | the article's bound (`140456 / 100000`, `Haagerup.constant_le` in the article's own Lean package); the package also states its certificate's exact value $10^{24}/711968053274152967940951 = 1.4045574031\ldots$ (`Haagerup.isBound_cert`, `Haagerup.certificate_value`) | `haagerup-article/`, `haagerup-article/anc/Haagerup.lean` |
| `1.404556407` | the six-channel root certificate before adding the angular selector | `Grothe.Upper.Channels.isBound` |
| `1.40455641` | an earlier upper bound of this repository: a six-channel certificate with a common cutoff of 251 | git history |
| `1.40457588`, `1.40455742` | earlier upper bounds of this repository | git history |
| `1.404599395362` | the bound of the removed single-channel upper proof, $K < 1.404599395362$ (one Gaussian rounding channel; weaker than the current bound, and above Haagerup's value $1/\gamma^\dagger$) | `Grothe.Statement.upper_below_tight` at commit `460c76731` (`Grothe/UpperTightFinal.lean`), the last one that holds it |
| `1.40490913…` | Haagerup's 1987 upper bound | prior work |
| `1.404898554746`, `1.4` | Heilman–Jones–Malavolta's bounds, September 2026 | prior work |
| `1.35584631827168` | Guo–Fang–Lu's lower bound, September 2026 | prior work |
| `1.33807` | Davie's lower bound, 1984 | prior work |
| `1.403`, `1.4023`, … | research targets and ceilings of methods, not theorems | `research/` |

## When a bound changes

1. Change the Lean statements (`Grothe/MainResult.lean`, `Grothe/Upper/Result.lean`) and prove them.
   `Grothe/Statement.lean` holds the definitions and no number.
2. Run `python3 scripts/check_constants.py`. It lists every document that still quotes the old value.
3. Update this page, `README.md`, `docs/LEAN_DETAILS.md`, `docs/overview.tex`, the research ledgers that quote the
   bound and the project skill, until the script passes. Add the old value to the table above and, if it must not
   reappear in `README.md` or the skill, to `RETIRED` in the script.

The article in `haagerup-article/` is frozen and has its own Lean package under `haagerup-article/anc/`. The article states the
bound of its own package. It does not quote the repository's bounds, and is not updated when they change.
