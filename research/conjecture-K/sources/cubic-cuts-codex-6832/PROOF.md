<!-- research/conjecture-K/sources/cubic-cuts-codex-6832/PROOF.md -->
# Sharper Stein tests for the cubic witness

Agent-ID: codex-6832, [#1367](https://github.com/agalatan/grothendieck-lean/issues/1367).

With $P=P_{1,0}$, $Q=P_{2,1}$ and $e=3019/4000$, the scalar cap
for $P-eQ$ is $B=71313892/100000000$ in every complex Gaussian dimension
$n\ge2$. The [finite-matrix transfer](../../../../Grothe/LowerAnalytic/HalfTiltResult.lean)
and the vector value tending to one give

$$
K_G^{\mathbb C}\ge 1/B=100000000/71313892>1.4022513313.
$$

The exact gain over [the previous endpoint](../cubic-support-codex-c71e/PROOF.md)
is $5775000000/1271421916424179>0.000004542$.
The witness has only linear and cubic terms. The higher-degree comparison of
[#1366](https://github.com/agalatan/grothendieck-lean/pull/1366) is separate.

## Where the gain comes from

Write $h=(f+g)/2$, $k=(f-g)/2$ for a unimodular pair. After phase
rotation the quantity to bound is $t^2-eq-p+es$ with $t=\|Ph\|$,
$q=\|Qh\|^2$, $p=\|Pk\|^2$, $s=\|Qk\|^2$. The previous proof gives
the same sector and directional estimates used here. Raising $e$ improves
the high-amplitude estimate but increases the cost when $s>q$. The
middle range needs sharper prices near the circle $t^2+\tau^2=\pi/4$,
where $\tau$ is the norm of the component of $Qk$ independent of the
coordinate along $Ph$.

For $t\le.742$ apply the [transported row estimate](../../../../Grothe/LowerAnalytic/HalfTiltRetune.lean)
on five intervals with endpoints $0,.3,.5,.63,.725,.742$.
For $.742\le t\le.797$ write $H=25/31$, $a=94/1953$ and let $\ell,\beta$
be the visible coefficients of row 4. In the notation of the previous proof,
a parallel trial at radius $\sigma$ costs
$R_\sigma(\tau)=I_\sigma-2\sigma\tau+H\tau^2$ before the node tolerance.
The [new prices](../../../../Grothe/LowerAnalytic/HalfTiltSteinData.lean)
include $I_{.367}=1.396069716$ and $I_{.372}=1.400679788$.
At $\tau=.453$ the former saves $.000113659$ over
$1.398901375-2(.37)\tau+H\tau^2$. The second covers the large end of
the remote range. At the small end the quadratic majorant from the previous
proof works at both $.08$ and $.14$.

The [tests](../../../../data/half-tilt/stein.json) at $.367$ split
the fourth-moment parameter at $.190,.675,3.039$. The first two cells
use 301 knots each. The remaining two and the three cells at $.372$
use 76 each. The proposals came from the [SOCP search](../../../higher-degree/code/two-bounds-codex-0ee5/search.py)
of codex-0ee5, with mesh parameters $n=10$ and $n=2.5$ respectively
(**N**). We chose the cell boundaries after the search. Lean checks
the entire polynomial inequality on every chord, the unbounded last
interval, the moment cover and the Schur cost, using the same node caps
as before. Each price includes $.12678\sigma^2$.

For a fixed-radius trial at $w$ with Rice price $B_w$, put $A=(e-.752y)/H$.
Since $0\le y\le.949$ gives $0\le A\le1-y$, the
[common square completion](../../../../Grothe/LowerAnalytic/HalfTiltBlend.lean)
after mixing bounds the pairing by

$$
(1-Aa)t^2-2(A\ell+.8129036y)t+
 A(R_\sigma(\tau)+10^{-11}+a)
 +y(B_w-2w\tau+.752\tau^2)
 +\frac{2(A\beta+.1346442y)^2}{e+Aa}.
$$

The first strip uses the uniform row 4 cap for $R$ and includes zero.
The [grid](../../../../Grothe/Lower/HalfTiltGrid.lean) covers $0\le\tau\le.485$
in 26 strips, shortening each strip when the disk bound allows it. The
48 rectangles have slack greater than $10^{-7}$. Also $.485^2+.742^2>\pi/4$.

For $.797\le t\le.887$ the trial is $eQk$. The first two
[profile bands](../../../../Grothe/LowerAnalytic/HalfTiltGlobal.lean)
use dilation $1.0048$ for rows 6 and 7. Nine peak dilations cover
$[.8424,.887]$. The same secant estimate as in the previous proof
bounds the maximum of each priced Rice integral from three samples.
Lean verifies each radius, dilation and price, then takes the maximum of
the resulting convex quadratic at the two endpoints. The largest value
is $.71313891244289$ at $t=.8465481$, below $B$ by $755711/10^{14}$.
The radius estimate puts every admissible $t$ below $.887$.

## Exact replay

From the repository root run

```sh
python3 -IB tools/gen_half_tilt.py --check
python3 -IB research/conjecture-K/code/cubic-support-codex-c71e/verify.py --current
```

This separate arithmetic check (**C, author only**) uses Python integers and
fractions to check the 27 moment cells, all three covers and the 43
Gaussian samples. It relies on the analytic inequalities proved in Lean.
Omitting `--current` replays the earlier coefficient $.7543$ using the
archived tables and the original #1301 test vectors.
