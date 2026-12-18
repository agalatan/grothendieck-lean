# The constants

This page states every bound on the complex Grothendieck constant $K = K_G^{\mathbb C}$ that this repository
proves, exactly as Lean states it, and explains the other numbers that appear in the sources and documents.
`scripts/check_constants.py` reads the two bounds from `main_bounds` and the exact values behind them from
`Grothe.Upper.bound` and the `endpoint_eq` of the lower certificate that the proof of `main_bounds` uses. It checks that each bound is the outward rounding of its
exact value, and that this page and the other documents state them.

## The current bounds

$$1.402258124 < K \le 1.4043225837 < 1/\gamma^\dagger = 1.40457593\ldots$$

| | decimal | exact rational in Lean | theorem | file |
|---|---|---|---|---|
| lower bound (strict) | `1.402258124` | `14022581240 / 10000000000` | `Grothe.Statement.main_bounds`, first part | `Grothe/MainResult.lean` |
| upper bound (weak, $\le$) | `1.4043225837` | `14043225837 / 10000000000` | `Grothe.Statement.main_bounds`, second part; `Grothe.Upper.constant_le` | `Grothe/MainResult.lean`, `Grothe/Upper/Result.lean` |
| Haagerup's value (strict) | `1.40457593…` | `1 / gammaDagger` | `Haagerup.constant_lt_inv_gammaDagger` (article's package) | `haagerup-article/anc/` |

`main_bounds` reads

```lean
theorem main_bounds :
    (14022581240 / 10000000000 : ℝ) < complexGrothendieckConstant ∧
      complexGrothendieckConstant ≤ 14043225837 / 10000000000
```

It has no hypotheses. Its axioms are Lean's three standard ones and `native_decide` facts that are all among those
listed in `data/axioms/native.txt` (the list covers every headline theorem of the repository); the set for this
theorem is what `#print axioms Grothe.Statement.main_bounds` prints (`scratch/Axioms.lean`).

The lower bound uses the [angular comparison](../Grothe/LowerAnalytic/RadialTail/Angular.lean).
Its uniform additive error is $1/10000$. The finite check appears in the axiom audit.

Each bound is the rounding of an exact value that Lean also states.

| | exact value | decimal | theorem | rounding |
|---|---|---|---|---|
| lower endpoint ($\le K$) | `100000000000 / 71313546549` | $1.402258124005785519\ldots$ | `Grothe.Statement.half_tilt_endpoint` | strictly downward (`Grothe.Lower.HalfTilt.rounded_lt`) |
| upper bound ($K \le$) | $10^{24}/712087102812007067291547$ | $1.404322583643257924\ldots$ | `Grothe.Upper.bound` | up to ten decimals (`Grothe.Upper.constant_le`) |

**What the bounds say for one matrix.** For a finite complex matrix $A$ let $C(A)$ be the supremum of
$\lvert\sum a_{ij}\overline{\varepsilon_i}\delta_j\rvert$ over unimodular scalars and $V(A)$ the supremum of
$\lvert\sum a_{ij}\langle x_i,y_j\rangle\rvert$ over unit vectors of a complex Hilbert space
(`scalarOpt`, `vectorOpt` in `Grothe/Statement.lean`). A number $K$ is a *Grothendieck bound* (`IsBound K`) if
$V(A)\le K\,C(A)$ for every $A$, and $K_G^{\mathbb C}$ is the infimum of the Grothendieck bounds.

- Upper bound: `Grothe.Upper.bound : IsBound ((10 : ℝ) ^ 24 / 712087102812007067291547)`. For every finite
  complex matrix, $V(A)\le [10^{24}/712087102812007067291547]\,C(A)$.
- Lower bound: every Grothendieck bound is at least the lower endpoint; for every $K$ below the endpoint some
  matrix has $V(A) > K\,C(A)$.

## Haagerup's value

$\gamma^\dagger=\int_0^{\pi/2}\cos^2 t\,(1+\sin^2 t)^{-1/2}\,dt = 0.711958659\ldots$, and $1/\gamma^\dagger = 1.404575934\ldots$
is the value Haagerup proposed for $K$ in 1987. The comparison $K < 1/\gamma^\dagger$ is proved in the article's package [`haagerup-article/anc`](../haagerup-article/anc), `Haagerup.constant_lt_inv_gammaDagger` (from
its own bound and $0.711958633 < \gamma^\dagger < 0.711958683$); the main target does not define $\gamma^\dagger$.

The upper bound is below Haagerup's value by about $2.41\cdot10^{-4}$. Haagerup's own 1987 theorem is the weaker
bound $K < 1.40490913\ldots$

## Behind the lower bound

The normalized witness $T=(P_{1,0}-\varepsilon P_{2,1}+\nu I)/(1+\nu)$ has vector payoff tending to one.
The [finite-matrix transfer](../Grothe/LowerAnalytic/RadialTail/Transfer.lean) gives $K\ge1/B$.
The [rational certificate](../Grothe/Lower/Cert/HalfTilt.lean) checks that the rounded bound
exceeds even the previous exact endpoint $25000000000/17828386647$.

| Quantity | Exact value | Role |
|---|---|---|
| $\varepsilon$ | `756372 / 1000000` | coefficient of the cubic projection before adding the identity |
| $\nu$ | `975 / 10000000000` | identity coefficient before normalization |
| $B$ | `71313546549 / 100000000000` | scalar payoff cap |
| $B-\nu(1-B)$ | `0.713135437520707885275` | target after subtracting twice $\nu$ times the squared half-difference norm from the pure cubic payoff |
| $1/B$ | `100000000000 / 71313546549` | exact endpoint in `Grothe.Lower.HalfTilt.endpoint` |

The [sector certificate](../Grothe/LowerAnalytic/HalfTiltSectorCertified.lean)
and the [variation comparison](../Grothe/LowerAnalytic/HalfTiltResult.lean)
apply to the same three profiles. The sector proof reduces to
$0\le w\le10$, $0\le s\le4.8$ and a unit vector in $\mathbb R^{10}$.
For $s\le0.05$ or $w\ge2.6$ it uses polynomial bounds on slabs.
Elsewhere the [reference fit](../Grothe/LowerAnalytic/HalfTiltODEReference.lean)
costs at most $0.001s^2$ in the reference and the two responses.
The remaining $0.999s^2$ covers the vertex bounds and interpolation.
The [Rice enclosures](../Grothe/LowerAnalytic/HalfTiltCertified.lean) supply
the prices at 26 prescribed radii and three samples for each of 15 dilated profiles.
The additive allowance for each integral is $26/10^{13}$.
The [central intervals](../Grothe/LowerAnalytic/RadialTail/Cover.lean) use a penalty
$0\le\alpha\le0.00144$ with the reciprocal-moment bound $3.18$. At squared shift
$v\ge0.04$ the separation benchmark is at least $0.14487$. For $v\ge0.0406$
it is at least $0.14623$. Below each threshold, a second Rice price gives a
bound at that same variance. The [assembly](../Grothe/LowerAnalytic/RadialTail/Assembly.lean)
checks both alternatives before eliminating $v$.

### Auxiliary rows for small amplitudes

The [node caps](CAPS.md) apply to
$T_0=P_{1,0}-(191/250)P_{2,1}+(47/2000)(I-P_{1,0}-P_{2,1})$.
The normalized row coefficients are $\hat\varepsilon=25/31$ and $\hat\nu=47/1953$.
For $t\le 0.726$ the [low-amplitude calculation](../Grothe/LowerAnalytic/HalfTiltRetune.lean)
retains the square in each row and checks five intervals with endpoints
$0, 29/100, 1/2, 63/100, 18/25, 726/1000$. On the last interval rows 3 and 4 have weights $1/4$ and $3/4$.
On $[0.726,0.8012]$ the [Stein estimates](../Grothe/Lower/HalfTiltNode.lean) for row 4
use the sharp first moment bound $\sqrt{\pi}/2<0.886226926$ and Schur cost $0.12678\sigma^2$.
The fourteen scales
$\sigma\in\{140,205,235,245,255,265,275,285,295,310,325,340,355,370\}/1000$
together with the zero trial and the uniform row 4 bound enter the
[fixed-radius calculation](../Grothe/Lower/HalfTiltGrid.lean).
Write $z$ for the visible cubic pairing and $\tau$ for the remote norm.
The [radial estimates](../Grothe/LowerAnalytic/RadialGame/Prices.lean)
give $\|k\|_2^2\le D-2at+bz-c\tau$ with these exact coefficients.

| $D$ | $a$ | $b$ | $c$ |
|---:|---:|---:|---:|
| 1.84593202 | 0.88948 | 0.31256 | 0.0698 |
| 1.80484848 | 0.83773 | 0.29088 | 0.17249 |

Each estimate uses 1,680 annuli of width $1/240$ in the squared radius and the remaining tail.
Where the lower bound $s$ on $|W|^2$ satisfies $0<s\le1$, the directional trial uses
$\mathbb E|\Re(\bar U V)|\le 1/\sqrt\pi\le 56419/100000$ for every unit complex number $U$
and every unit remote cubic $V$.
From $t=0.8012$ the [fifteen intervals](../Grothe/LowerAnalytic/RadialTail/Cover.lean)
reach $0.887$. The [peak profile](../Grothe/LowerAnalytic/HalfTiltFamily.lean) uses
$(\ell,\beta)=(0.8442,0.1428161)$, so $\ell-2\beta=0.5585678$.
The second and third intervals mix profiles 7 and 8 with respective weights
$0.605493544$ and $0.105586187$ on profile 7. For scale $m$ and base price $p_0$, the coefficient
of the squared norm off the remote subspace is
$(p_0+0.315\max(m-1,0))/m-1/\varepsilon$. On the seven central intervals, this coefficient is averaged with $1/\varepsilon$ from the phase test. The resulting coefficient is nonpositive on every interval.

The mass row uses $\lambda=1/2$, $c=2\hat\nu+\lambda=2141/3906$ and $\delta=3/4$.
At witness scale $\tau$, its potential $\varphi_c(\tau v/\delta)$ changes from quadratic to affine
at $v=c\delta/(\hat\varepsilon\tau)$. Lean checks both branches in the kernel. [Mass-row certificate](../Grothe/Lower/Cert/MassRow.lean).

## Behind the upper bound

The certificate mixes a quartic bivariate channel (`Grothe/Upper/Weighted/QuarticChannel.lean`) and two reflected cubic channels (`Grothe/Upper/Weighted/ReflChannel.lean`), generated from `data/upper-weighted/` by `tools/gen_upper_weighted.py`. The quartic channel applies odd polynomial preprocessors of degrees up to `959` and `839` (`quarticPL`, `quarticQL`) to a refitted smoothed algebraic unit-disk Cayley cell map at Pythagorean parameters $(c_T,s_T)=(226300062212,\,73657037115)/237985456013$ and $(s_E,c_E)=(940112455347,\,178060935596)/956826591125$ (`quarticCTQ`, `quarticSTQ`, `quarticSEQ`, `quarticCEQ` in `Cert/CellData.lean`) through head cutoff `1920`, bounding its infinite tail by a phase-split decomposition (`PhaseSplit.lean`), depth-10 Estrin Taylor-model contours (`ContourKernel.lean`), and projected-mode residual credit (`ProjectionTail.lean`). The two reflected channels apply bivariate reflected cubics `(-R_{99977/100000}, R_{92900/100000})` and `(-R_{99977/100000}, R_{92901/100000})` to a direct 82-mode 32-bit Fejér–Riesz SOS wide dyadic cell map (`112 × 144 × 82`) through head cutoff `10000`, bounding their infinite tails by anisotropic and rectangular weighted-$L^2$ Schur bounds (`OneCoord.lean`, `Anisotropic.lean`, `Rectangular.lean`), symmetric-power Frobenius and dyadic Wick bounds (`SymmetricPower.lean`, `DyadicWick.lean`) up to Wick projection degree `19600`, and fast Laguerre and Chebyshev transform soundness (`LaguerreSound.lean`, `FastTransformSound.lean`).

| quantity | exact value | Lean declaration |
|---|---|---|
| mixture weights | `(785068370487681, 5736987479966, 209194642032353) / 1000000000000000` | `Weighted.Cert.weightedW` |
| linear-coefficient floor | `356043573470346398623607 / 500000000000000000000000` | `Weighted.Cert.weightedLin` |
| nonlinear head loss ceiling | `12064836892567027 / 500000000000000000000000` | `Weighted.Cert.weightedLoss` |
| head-error and tail cost ceiling | `19999011944821613 / 1000000000000000000000000` | `Weighted.Cert.weightedCost` |
| certified slope | `712087102812007067291547 / 10^24` | `weightedLin - weightedLoss - weightedCost` |
| transfer factor | `10^24 / 712087102812007067291547` | `Grothe.Upper.Weighted.Cert.weighted_isBound_exact`, `Grothe.Upper.bound` |
| bound rounded upward | `14043225837 / 10000000000` | `Grothe.Upper.constant_le`, `main_bounds` |

The mixture has three active channels (entry 0 of `mixWeightsInt` in `Cert/CellData.lean` is `0`, and the three active weights sum to `10^15`), so `weighted_isBound_of_checks` mixes exactly the three channels with cutoffs `1920`, `10000` and `10000`.

The analytic weighted-$L^2$ Gaussian Schur bounds, Wick-projection tail decomposition, and fast Laguerre/Chebyshev transform soundness theorems are checked in Lean's kernel (`Grothe/Upper/Weighted/`). Sharded native checks under `Grothe/Upper/Weighted/Cert/` verify the quartic Estrin contour and tail credit, the quartic and reflected fixed-point heads, the reflected cell admissibility, projection energy and origin second moment, and the integer-cleared budget inequalities (`weighted_budgets_ok`). [Quartic channel](../Grothe/Upper/Weighted/QuarticChannel.lean) · [Reflected channel](../Grothe/Upper/Weighted/ReflChannel.lean) · [Transfer assembly](../Grothe/Upper/Weighted/WeightedBound.lean) · [Final certificate](../Grothe/Upper/Weighted/Cert/Final.lean).

## Other numbers you will meet

None of these is the current bound.

The [retained cubic comparison](../research/conjecture-K/sources/half-tilt-codex-4db8/PROOF.txt)
uses a joint coefficient of $13/50$ up to remote energy $8/125$. For the witness with
$\varepsilon=94/125$, the [clipped trial](../research/conjecture-K/sources/half-tilt-codex-4db8/CONSUMER.txt)
gives a cap of $0.713245$ on $[0.80553,0.840]$. This research calculation uses the
six-sector estimate in §7.5.17. The [archived scalar proof](https://github.com/agalatan/grothendieck-lean/blob/c7ac9b0ec0a35a3e77add2c29e17120db339ebcc/Grothe/LowerAnalytic/HalfTiltClip.lean)
takes the analytic estimates as hypotheses.

| number | what it is | where |
|---|---|---|
| `1.4022042374` | the pure cubic bound at $\varepsilon=94/125$, with exact endpoint $1250000000/891453589$ | [earlier calculation](../research/conjecture-K/sources/half-tilt-codex-4db8/GLOBAL.txt) |
| `1.4043353147` | an earlier upper bound of this repository: the initial weighted-$L^2$ Wick-projected mixture on the 64-mode phase-corrected wide dyadic reflected map at head cutoff `4500` and projection degree `8800` (#1403), $10^{24}/712080647398869902808637 = 1.4043353146204\ldots$ rounded up to ten decimals | git history |
| `1.4044791474` | an earlier upper bound of this repository: `pMax = 72` Cayley Chebyshev lift with `K_cut = 340` and bivariate second-coordinate polynomials `Q(X)` up to degree `57` in `X = t^2` (#1295), $10^{30}/712007723234358754079090906603 = 1.4044791473011\ldots$ rounded up to ten decimals | `Grothe.Upper.Bivariate.isBound` (`Grothe/Upper/Bivariate/Bound.lean`) |
| `1.4044804872` | an earlier upper bound of this repository: `pMax = 64` Cayley Chebyshev lift with `K_cut = 250` and staged POCS-600 `SOS-32` quantization (#1293), $10^{30}/712007043987101754934899626638 = 1.4044804871594\ldots$ rounded up to ten decimals | git history |
| `1.4044816169` | an earlier upper bound of this repository: `pMax = 40` Cayley Chebyshev lift with live Schur-tail tracking and LSB floor-bias compensation (#1291), $10^{30}/712006471275991735041268937402 = 1.4044816168705\ldots$ rounded up to ten decimals | git history |
| `1.4044848235` | an earlier upper bound of this repository: joint multi-kink subspace co-optimization of the `pMax = 24` Cayley map, `WideTigerData`, and Krawtchouk–OU smoothing angle (#1278), $10^{30}/712004845700604755353782287625 = 1.4044848234368\ldots$ rounded up to ten decimals | git history |
| `1.4044894874` | an earlier upper bound of this repository: single-table Krawtchouk–OU smoothing-angle optimization on the `pMax = 20` Cayley and wide-tiger maps (#1275), $10^{30}/712002481332305277678368585551 = 1.4044894873523\ldots$ rounded up to ten decimals | git history |
| `1.4044933607` | an earlier upper bound of this repository: the closed-form Cayley and vortex-tiger certificate before full SLP co-optimization of all Cayley and wide-tiger preprocessors (#1088), $10^{30}/712000517754988500304244238354 = 1.4044933606974\ldots$ rounded up to ten decimals | git history |
| `1.4044934005` | an earlier upper bound of this repository: the first closed-form Cayley and vortex-tiger certificate (#1000) with its original sub-arc contours (561 contour shards), $10^{30}/712000497586255998863530726815 = 1.4044934004822\ldots$ rounded up to ten decimals | git history |
| `1.404549571` | an earlier upper bound of this repository: the resmoothed bivariate mixture before the wide dyadic reflected-tiger map (#962), $10^{30}/711972023533048975195531512839 = 1.4045495706947\ldots$ rounded up to nine decimals | git history |
| `1.404550522` | an earlier upper bound of this repository: the unresmoothed bivariate mixture certificate, $10^{30}/711971541341811014386385764712 = 1.4045505219427\ldots$ rounded up to nine decimals | git history |
| `1.404554025` | an earlier upper bound of this repository: the initial twelve-preprocessor bivariate certificate (#856), $10^{27}/711969765819834623238463058 = 1.4045540246340\ldots$ rounded up to nine decimals | git history |
| `1.404556392` | an earlier upper bound of this repository: the angular-selector mixture, $10^{27}/711968565817136711740669035 = 1.4045563919697\ldots$ rounded up to nine decimals | `Grothe.Upper.Selector.isBound`, archived in `abandonware/Grothe/Upper/Selector/Bound.lean` |
| `1.4020548774` | an earlier lower bound of this repository: coupled rows `07`, `09`, and `13` from $t = 2133/2560$ at weight $737/2500000$ before pricing dilated Stein plans at `muHi > √π/2` and coupling `(row06, row07)` on $[2043/2560, 41/50]$, $1/B = 250000000000/178309710993 = 1.4020548774812\ldots$ | git history |
| `1.4020554349` | earlier lower bound from the retuned identity-tail witness, $1/B_w=1000000000000/713238560401$ | [history](../research/identity-tail/README.md) |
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

## Phase correlations and the two-row constant

These comparisons use different optima from the unrestricted ratio in `main_bounds`.
Let $Q$ be the commuting-unitary first-moment optimum, and $U$ its restriction to normalized
matrix traces (maximally entangled states). In all sizes $C \le U \le Q \le V$.

- For two rows, $Q=C$. The least uniform factor in $V\le KQ$ is $\pi/(2\sqrt2)$
  ([Lean](../Grothe/Phase/Result.lean)). With $n\ge2$ columns the sharp factor is
  $k_n=n\sin(\pi/(2n))/\sqrt2$. [TwoSettings.tex](TwoSettings.tex) gives the finite upper
  bound and the sharp binary Bell bias ratio $k_n^2$ for real positive semidefinite
  coefficient matrices of size $n$ and rank at most two.
- [MatrixPhase.tex](MatrixPhase.tex) proves $\sup_{A\ne0}V(A)/U(A)\ge262000/196477>4/3$.
  The witness $(P-dI)/(1-d)$ uses $d=214/1000$ and the penalized objective cap
  $B=375431/1000000$. The tracial cap is $(B+d)/(1-d)=196477/262000$.
  [Lean](../Grothe/Phase/MatrixMoments.lean) checks the scalar certificate and implications
  from moment and projection estimates. The Gaussian analysis and the passage to finite
  matrices are proved in the note.

## When a bound changes

1. Change the Lean statements (`Grothe/MainResult.lean`, `Grothe/Upper/Result.lean`) and prove them.
   `Grothe/Statement.lean` holds the definitions and no number.
2. Run `python3 scripts/check_constants.py`. It lists every document that still quotes the old value.
3. Update this page, `README.md`, `docs/LEAN_DETAILS.md`, `docs/overview.tex`, the research ledgers that quote the
   bound and the project skill, until the script passes. Add the old value to the table above and, if it must not
   reappear in `README.md` or the skill, to `RETIRED` in the script.

The article in `haagerup-article/` is frozen and has its own Lean package under `haagerup-article/anc/`. The article states the
bound of its own package. It does not quote the repository's bounds, and is not updated when they change.
