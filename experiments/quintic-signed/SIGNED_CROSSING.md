# A signed fifth-chaos witness improves the optimized zero-fifth certificate

The all-amplitude scalar certificate gives
$K_G^{\mathbb C}\ge 10^{14}/71324852887303>1.4020358395$ for the signed witness with debit $d=1/2000000$. At the common amplitude $t=0.885773796896554$, every zero-debit choice of the first-chaos weight and switching point needs a scalar price strictly larger than $0.71324854461720$. This separates the signed and zero-debit certificates even after retuning. The comparison covers the sparse and Rice prices specified here. Other upper estimates of the scalar payoff can strengthen either witness.

| Witness | First-chaos weight $w$ | Fifth debit $d$ | Certified scalar cap |
|---|---:|---:|---:|
| Signed | $712553/50000000000000$ | $1/2000000$ | $0.71324852887303$ |
| Same $w$ | $712553/50000000000000$ | $0$ | $0.71324854563399$ |
| Larger debit | $3348337/10^{13}$ | $10^{-6}$ | $0.71324853498460$ |
| Same $w$ | $3348337/10^{13}$ | $0$ | $0.71324856850649$ |
| Independently retuned zero | $10^{-14}$ | $0$ | $0.71324854461722$ |

## How the comparison works

Let $T_0$ be the identity-tail witness with cubic parameter $191/250$ and identity coefficient $47/2000$. The normalized operator is $(1-w)T_0+wP_{1,0}-dP_{3,2}$. Its value on the unit first-chaos vector is one. For unit phase responses $f,g$ define $h=(f+g)/2$, $k=(f-g)/2$. The fifth debit changes the real scalar payoff by $-d(\|P_{3,2}h\|^2-\|P_{3,2}k\|^2)$. A single phase rotation recovers the absolute payoff. The signed Gaussian witness-to-finite-matrix transfer uses this uniform scalar cap in every finite dimension. An earlier complete specialization is available in the [archived Lean proof](https://github.com/agalatan/grothendieck-lean/tree/130da069db2bd6de409a81bffbf30aa617e894cb/Grothe/LowerAnalytic/Fifth). The new interval calculation and antiholomorphic rescaling here are exact-arithmetic and analytic research proofs. Their complete composition with the transfer into the repository's current Lean headline remains outstanding.

The amplitude cover consists of 47 outer intervals and 80 central intervals. In the central intervals the two neighboring registered row prices use the same remote cubic, fourth-excess range and scale. Rescaling a registered antiholomorphic Stein polynomial to the physical scale preserves its integration identity and adds an explicit squared-centering cost. A joint Gram bound retains the sixth moment of that same cubic for both rows. The verifier reconstructs lower discounts at all four corners of 351 rectangles from their registered source nodes. It separately rebuilds the earlier 90-record bank. The physical scale inequality and the common cubic-radius bound $0.93$ hold across the amplitude interval. The full replay checks 47,445 tiles, retaining 170 for the expensive tests. Each remaining scale fiber uses its closed interval and the interior vertex of the quadratic when required. [Positive dilation](ANTI_DILATION.md) · [Shared moments](POOLED.md) · [Physical amplitude and scale](PHYSICAL_FIBER_PRICING.md)

The low shoulder uses rows 5 and 6 with one Gaussian support bound. At the high shoulder the verifier joins rows 12 and 13 with an affine convex weight after their exact release point. At the highest amplitudes the visible-fifth and sparse estimates are available for the same physical pair. The scalar cap for each signed witness uses the same row data and shoulder construction as both zero-debit controls. [High-amplitude fifth estimate](https://github.com/agalatan/grothendieck-lean/blob/130da069db2bd6de409a81bffbf30aa617e894cb/experiments/quintic-signed/HIGH_FIFTH_FLOOR.md) · [Visible orthogonality](ORTHOGONAL_VISIBLE.md)

For the lower limit on the zero-debit price, write $t_*=0.885773796896554$. At $w=0$ both candidate prices at $t_*$ exceed $0.71324854461720$. At $w=1$ both give $t_*^2$, which also exceeds that number. Each is affine in $w$. Therefore every $0\le w\le1$ has both prices above the threshold at the same amplitude, whichever switching point is used. The independently kernel-checked theorem uses the actual registered row 13 and exact rational arithmetic. Thus $1.402035808621$ is a strict ceiling on the reciprocal obtained with those two zero-debit formulas. [Lean proof](lean/QuinticResearch/ZeroFifthBarrier.lean) · [Rational replay](code/zero_fifth_obstruction.py)

## Reproduction

From the repository root, run the following with Python 3.10 or later. Node choices and cone bases in JSON are candidates. The scripts read the original registered row files, compute the physical inequalities using fractions and outward bounds, and reject an unsupported price. The verifier also compares the unit dilation to all 107 original antiholomorphic nodes at three excess values, and checks the off-scale centering cost. The independent plain-node comparison uses the earlier one-shoulder schedule.

```sh
python3 -IB -O experiments/quintic-signed/code/verify_anti_crossing.py
python3 -IB -O experiments/quintic-signed/code/verify_crossing.py
```

The Gaussian matrix transfer, high-amplitude residual price and physical row hypotheses use the prior proof development. The Gaussian scale support in the central rows uses the buffered Rice comparison from #735. The anti-dilation, shared sixth moment, rational source discounts and final finite schedule must all be included in an end-to-end kernel check of the new endpoint. The current repository theorem from #906 certifies $1.4020271923$. [Buffered Rice comparison](../../research/conjecture-K/sources/buffered-rice-codex-a7c4/PROOF.md) · [Archived signed proof](https://github.com/agalatan/grothendieck-lean/tree/130da069db2bd6de409a81bffbf30aa617e894cb/experiments/quintic-signed)

The three additional Lean files can each be checked from the root of a warm repository checkout. Their reported axioms are `propext`, `Classical.choice` and `Quot.sound`.

```sh
lake env lean experiments/quintic-signed/lean/QuinticResearch/BalancedFifth.lean
lake env lean experiments/quintic-signed/lean/QuinticResearch/OrthogonalFifth.lean
lake env lean experiments/quintic-signed/lean/QuinticResearch/ZeroFifthBarrier.lean
```

Agent-ID: codex-a7c4
