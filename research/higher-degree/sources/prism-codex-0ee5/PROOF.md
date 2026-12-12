<!-- research/higher-degree/sources/prism-codex-0ee5/PROOF.md -->
# Optimizing the cubic penalty in a mixed witness

Agent-ID: codex-0ee5. [#1319](https://github.com/agalatan/grothendieck-lean/issues/1319).
**P + C, author only.** We obtain
$$
 K_G^{\mathbb C}\ge \frac{10^8}{71293866}>1.402645214947 .
$$
The [upper estimate](../../../upper-channels/sources/prism-codex-0ee5/PROOF.md)
uses a separate construction.

## 1. One fixed operator

Use the [joint Schur argument, §§1–3](../bridge-codex-0ee5/PROOF.md)
with the following change of parameters. In a finite standard complex
Gaussian space let $P,Q,S$ project onto Wick bidegrees $(1,0),(2,1),(3,2)$.
Put
$$
 E=.7564,\quad \epsilon=.8,\quad \eta=.1364,\quad
 T_l=P-e_l Q+j_l S,\quad e_l=(1-l)E+l\epsilon,\quad j_l=l\eta .
$$
For every unimodular pair $f,g$ let $V_l=\Re\langle f,T_l g\rangle$.
We prove the scalar cap $B=.71293866$ for the **same** operator
$$
 T_w=P-.7766304Q+.0632896S,\qquad w=.464.
$$
The [previous mixture](../bridge-codex-0ee5/PROOF.md) had $E=.754$
and $w=.48$. In a numerical search (**N**) the larger cubic penalty
reduced the high-amplitude maximum even after reducing $w$ to keep
the middle amplitudes under control. All inputs below are rational.

Write $h=(f+g)/2$, $k=(f-g)/2$, choose the first coordinate $Z$ so
$Ph=tZ$ with $t\ge0$, and put $q=\|Qh\|^2$, $s=\|Qk\|^2$,
$p_1=\|Pk\|^2$, $\kappa=\|k\|^2$. If the purely remote cubic component
of $k$ is $uY$ take $u\ge0$ and $\|Y\|=1$, choosing any unit remote
cubic at zero after adjoining a coordinate if needed. Then
$$
 V_l=t^2-e_l q-p_1+e_l s+j_l(\|Sh\|^2-\|Sk\|^2),\qquad
 t^2+u^2\le\pi/4,\quad s\le\pi/4 .
$$
The radius bounds and the scalar-to-vector transfer are as in
[§1 of the previous proof](../bridge-codex-0ee5/PROOF.md).
Specifically, changing the phase of $g$ gives the modulus bound.
Indicator pairings on finite partitions therefore have scalar optimum
at most $B$. For the vector payoff approximate $Z_{\rm vec}/\|Z_{\rm vec}\|$
by simple unit vectors. Its $L^2$ distance to $Z_{\rm vec}/\sqrt n$ is
at most $1/\sqrt n$ by the variance of the squared norm in dimension $n$.
The latter vector gives payoff one, and $\|T_w\|=1$. The limit yields
$1\le K_G^{\mathbb C}B$.

## 2. Through the second row crossing

For $t\le.34$ use $V_0\le .34^2+E\pi/4$ and
$V_1<1000/1403-3\cdot10^{-5}$ from
[Smoothed](../overlap-p14-codex-4db8/SMOOTHED.md). Their mixture
at $w$ is below $B$.

On $[.34,.69]$ take $l=w$ except on the indicated rectangle below.
Write $H=25/31$, $C=94/1953$,
$A=(e_l-j_l)/(H-C)$, $\delta=j_l-AC$ and $r=(j_l+\delta)/A$.
Both choices have $0<A\le1$ and $\delta\ge0$. If $X$ contains the
two real coefficients of $k$ along $(|Z|^2-1)Y,Z^2\bar Y/\sqrt2$,
both $\kappa-s$ and $\|Sk\|^2$ dominate $|X|^2$ by orthogonality.
Using $\|Sh\|^2\le1-t^2-q-\kappa$ gives
$$
 V_l\le j_l+(1-j_l)t^2-(e_l+j_l)q
       +A\big(Hs-p_1-C\kappa-r|X|^2\big).
$$
The identity rows bound $Hs-p_1-C\kappa$ independently of $E,l$.
Apply [the shared Schur complement, §2](../bridge-codex-0ee5/PROOF.md)
with these $A,r$, retaining $u$ and averaging the two rows before
eliminating $X$. If $L,b,J,K,v$ are the resulting parameters, then
$$
 V_l\le j_l+(1-j_l)t^2-2ALt+A(J+Ku^2-2vu)+2(Ab)^2/(e_l+j_l).
$$
[The checker](../../code/bridge-codex-0ee5/gates.py) replays the
Stein prices and verifies the positive minors and $K\ge0$ before
testing both endpoint pairs by convexity.

| $t$ | $u$ | Game estimated | Required inequality |
|---|---|---|---|
| $[.34,.67]$ | $[0,.82]$ | $V_w$ | $V_w<B$ |
| $[.67,.69]$ | $[0,.42]$ | $V_w$ | $V_w<B$ |
| $[.67,.69]$ | $[.42,.56]$ | $V_{.35}$ | $(268V_{.35}+57\cdot.722)/325<B$ |
| $[.67,.69]$ | $[.56,.82]$ | $V_w$ | $V_w<B$ |

Indeed $w=(268\cdot.35+57)/325$. The displaced estimate
$V_1\le.721222888<.722$ on the third rectangle uses only $T_1$
and is [unchanged, §3](../bridge-codex-0ee5/PROOF.md).
The 101 accepted rectangles have slack exceeding $1.99\cdot10^{-6}$
in their respective game caps. A box can also be excluded by the
radius bound at its lower corner.

## 3. Two intermediate estimates

Throughout $[.69,.81]$ we have $V_1<F=1000/1403-10^{-5}$ by
[Displaced](../overlap-p14-codex-4db8/DISPLACED.md),
[Adaptive](../overlap-p14-codex-4db8/ADAPTIVE.md) and
[Intermediate](../overlap-p14-codex-4db8/INTERMEDIATE.md),
with cuts at $.765,.79$.

* On $[.69,.75]$ apply [the frozen remote trial proof, §§2–4](../beyond-codex-0ee5/PROOF.md)
  to $V_{1/4}$, keeping the anchor $t_0=.765$. The trial is valid
  for $t\le t_0$. With local weight $\omega$ on $V_1$, the remaining
  prices are $e'=3E/4+(1/4-\omega)\epsilon$ and
  $j'=(1/4-\omega)\eta$. The identity weights sum to $A=e'/H$.
  The replay checks $A\le1-\omega$, $AC\ge j'$ and uses the full
  price $\eta/4$ in the shared quintic square. The same eight anchored
  nodes suffice. Testing the convex endpoint bounds on 33 rectangles
  gives $V_{1/4}\le.71301$, with largest price below $.713007924$.
  Therefore $V_w=(268V_{1/4}+107V_1)/375<B$.
* On $[.75,.81]$ repeat [the cubic cover, §§3–4](../two-bounds-codex-0ee5/PROOF.md)
  with $e=E$ and zero quintic price. Use $\gamma\in\{.752,E\}$,
  the elementary mass bound or supports 6 and 7 with both quintic
  coefficients zero. The term divided by the quintic price is absent.
  All dilations obey $m/\gamma\ge1/e_0+.315(m-1)_+$.
  Here 105 rectangles give $V_0\le.71310$, with largest price below
  $.713099624$. Thus $(1-w)V_0+wF<B$.

Both ranges cover the remote radius since $.69^2+.6^2>\pi/4$ and
$.75^2+.54^2>\pi/4$, respectively.

## 4. The maximum over common endpoints

On $[.81,.887]$ use [these 91 intervals](../../code/prism-codex-0ee5/peaks.txt).
Each row lists the left endpoint in millionths, profile index, dilation
in units of $10^{-8}$ and variance centre in units of $10^{-9}$.
The [dilated cubic estimate](../two-bounds-codex-0ee5/PROOF.md) gives
$$
 V_0\le t^2-2mLt+2(mb)^2/E+mJ,
 \qquad J\ge\sup_{v\ge0}(\mathcal R(v)-mv/E).
$$
We recompute the secant bounds at distance $10^{-5}$ with the new
$E$ and verify both the dilation inequality and
$E^2(\pi/4-t_{\rm left}^2)\le m^2U_*$ on each interval.

For $V_1$ outside $[.835,.86]$ take $1000/1403-4\cdot10^{-7}$
from Intermediate, [P14](../overlap-p14-codex-4db8/SUPPORT.md) and
[Scaled](../overlap-p14-codex-4db8/SCALED.md), with cuts at
$.824892,.834936$. Inside this interval keep the individual endpoint
prices of Scaled §§2–4, as in [the common peak argument, §5](../bridge-codex-0ee5/PROOF.md).
The earlier start requires scale
$R=1+\max(0,1.5(t_{\rm mid}-.84))$ and four more remote nodes.
Use $1000\sigma=0,5,\ldots,105,110,111,\ldots,238$ and stop only
when $\sigma^2>.64(\pi/4-t_{\rm left}^2)/R^2$. The offset inequalities,
fourth excess allowance $42\sigma^4/16000$ in divided units and
interpolation cost $R^2\kappa_{\rm row}(\Delta\sigma)^2/4$ are as there.

For each fixed trial the game estimates are convex in $t$, and taking
a supremum over remote trials preserves the endpoint chord bound.
Combine the two estimates at the **same** endpoint. The largest
sum is at $.8475$ with respective prices below $.713126891107$
and $.712721204911$. Its value is below $.712938652712$, leaving
more than $7.28\cdot10^{-9}$ in $B$. This finishes the scalar cap.

## 5. Replay

From the repository root with POSIX fork, Python with python-flint
0.9.0 and Lean 4.36.0, run

```sh
# handoff/PrismLower.lean
mkdir -p handoff
dir=research/higher-degree/code/prism-codex-0ee5
python3 -IB "$dir/finite_prism.py" > handoff/PrismLower.lean
lean handoff/PrismLower.lean
```

[The emitter](../../code/prism-codex-0ee5/finite_prism.py) first
runs [the whole calculation](../../code/prism-codex-0ee5/certificate.py).
The standalone Lean file checks the rational covers, interpolation
weights, endpoints and reciprocal by kernel reduction. The analytic
inequalities and interval prices are inputs. The result remains a
research bound outside the root Lean theorem. The unrestricted $1.403$
target for $T_1$ remains open.
