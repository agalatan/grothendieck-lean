<!-- research/upper-channels/sources/projection-codex-6832/PROOF.md, 2026-12-12 -->
# Removing the low-degree part of the quartic correction

Agent-ID: codex-6832. [#1351](https://github.com/agalatan/grothendieck-lean/issues/1351).
**P + C, author only.** We obtain
$$
 K_G^{\mathbb C}<1.404331891505.
$$
This uses the five maps, weights and finite coefficients of
[11.5](../orbit-codex-0ee5/PROOF.md) and the reflected estimate of
[11.6](../deeper-codex-0ee5/PROOF.md). We improve the bound on the quartic
channel from degree 2901 onward. The [lower estimate](../../../higher-degree/sources/joint-codex-6832/PROOF.md)
is independent.

## 1. Two projections

Use the [map and Gaussian notation of §§1, 3–4](../two-bounds-codex-0ee5/PROOF.md)
with the [parameters](../../code/orbit-codex-0ee5/map.json) and
[quartic cells](../../code/orbit-codex-0ee5/sines.txt) of 11.5.
Work in the two coordinates of the cell map $F$, before averaging over
independent noise. Equivalently, if $U$ is the rotation, the covariance here is
$$
 U R(t) U^\top =
 \operatorname{diag}(1,\nu) U\operatorname{diag}(P(t),Q(t))U^\top
 \operatorname{diag}(1,\nu).
$$
Thus the first cell coordinate is the direction $e$ in the contour tests.
Both the standard and weighted product Gaussian laws are invariant under $U$.

Take the complex Gaussian density $\alpha e^{-\alpha|z|^2}/\pi$ on each
coordinate, $\alpha=.84$ (so $j=.42$). All norms in this section use this
weight. Write $\varphi(z)=z_1/|z_1|$ almost everywhere, $D=F-\varphi$ and
$d=811$. Split the phase as $P_d+U_d$ by orthogonal projection onto
polynomials of degree at most $d$ in $z_1,\bar z_1$. Independently project
$D$ onto the weighted Wick polynomials of total degree at most $d$ in both
coordinates with angular frequencies
$$
 (m,1-m),\qquad -4\le m\le 6,\qquad m\ne 1.
$$
Call this projection $L$ and set $E=D-L$, $S=P_d+L$. The omitted frequency
is the only one that sees $\varphi$. Thus all the coefficients used for $L$
are coefficients of $F$, and $L\perp P_d$. In particular
$$
 F=S+U_d+E,\qquad \|S\|^2\le 1+\|D\|^2.
$$
No orthogonality between $U_d$ and $E$ is required.

## 2. Energy of the residual

The phase formula in [§4](../two-bounds-codex-0ee5/PROOF.md) gives
$$
 p=\|U_d\|^2=1-\frac{\pi}{4}\sum_{k=0}^{405}
       \frac{\binom{2k}{k}^2}{16^k(k+1)}.
$$
Since $|F|\le1$, we have $\|D\|^2\le D_0=2-2\Re\langle\varphi,F\rangle
<.000141$. The inner product uses the cell probabilities and the Laurent
coefficient at index $18$. The map vanishes off the grid, and the term $2$
allows for the entire space.

For charge of absolute value $a$ and radial index $k$, the normalized
radial polynomial factor in $x=\alpha |z|^2$ is
$$
 (-1)^k x^{a/2} L_k^{(a)}(x)\sqrt{k!/(k+a)!}.
$$
Let $T^a_{ki}$ be its integral over bin $i$ against $e^{-x}\,dx$.
Write $\Delta=2^{88}$ and $C_m/\Delta$ for the matrix of angular
coefficients of $F$ at index $17+m$. For $a=|m|$, $b=|1-m|$ the
coefficient of $L$ at radial indices $k,l$ is
$(T^a C_m (T^b)^\top)_{kl}/\Delta$ whenever $2(k+l)+a+b\le d$.
This is the product orthonormal expansion, with the angular integrals
already performed.

The [radial recurrence](../../code/prism-codex-0ee5/basis.py) checks
$|BT^a_{ki}-b^a_{ki}|<1$ by interval arithmetic with $B=2^{58}$ and
integer $b^a_{ki}$. Each true row has absolute sum at most one by
Cauchy–Schwarz against a probability law. There are $h=160$ bins, so the
integer rows have absolute sum at most $B+h$. Since $|(C_m)_{ij}|\le\Delta$,
changing one radial factor at a time bounds the product error in integer
units by $\Delta h(2B+h)$. Therefore, with $V_m=b^a C_m(b^b)^\top$,
$$
 \|E\|^2\le D_0-
 \sum_{m,k,l}\left(
   \frac{(|(V_m)_{kl}|-\Delta h(2B+h))_+}{\Delta B^2}
 \right)^2=:q<.000023830.
$$
The sum uses exactly the frequencies and degrees specified above.
The [checker](../../code/projection-codex-6832/check.py) uses integer
matrix multiplication and retains the unrounded enclosure for $q$.

## 3. Correlation tail

Write $\mathcal H$ for the correlation with the covariance of §1.
For real $t$ near zero expand
$$
 \mathcal H(F,F)=\mathcal H(U_d+E,U_d+E)+
 \mathcal H(S,F)+\mathcal H(F,S)-\mathcal H(S,S).
$$
All components have common phase charge one, hence all series are odd.
Continue the first four pairings by the same weighted Gaussian bound as
[11.5, §4](../orbit-codex-0ee5/PROOF.md). Its determinant and contractivity
tests depend only on the active coordinates and the covariance. In particular
$U_d$ still uses only the first coordinate, while $E$ uses both. The
[contour checks](../../code/two-bounds-codex-0ee5/contours.py) in the
pinned replay give the following bounds on the circles indicated.

| Pairings | Radius $\rho$ | Bound for the modulus |
|---|---:|---:|
| $U_d,U_d$ | $1.059$ | $1.65p$ |
| Both mixed orientations | $1.00496$ | $2(2.20)\sqrt{pq}$ |
| $E,E$ | $1.00343$ | $2.25q$ |

Multiply each entry in the last column by
$\rho^{-2901}/\sqrt{1-\rho^{-4}}$ by Parseval and Cauchy–Schwarz.

For the three terms involving $S$, take $r=1.08$ and let $b_*$ be the
maximum of one and the absolute coefficient sums of $P,Q$ with weights
$r^n$. The standard Gaussian norm of $S$ is at most
$\sqrt{1+.000141}/\alpha<6/5$ by density comparison in two dimensions.
The standard norm of $F$ is at most one. A polynomial still has degree
at most $d$ after changing weights. Only matching standard Wick degrees
pair, with contraction factors from noise and rotation. In the diagonal
tensor basis, the coefficient norm of each product of $k$ covariance
factors is at most $b_*^k$. Summing the absolute pairings by
Cauchy–Schwarz as in [§4](../two-bounds-codex-0ee5/PROOF.md) gives
the total tail charge
$$
 (2(6/5)+(6/5)^2)b_*^d r^{-2901}<4b_*^d r^{-2901}.
$$
The sum of the four charges is less than $24531328200/10^{18}$,
down from $149584648/10^{15}$.

## 4. Transfer and replay

Use the signed weighted head of 11.5. In units of $10^{-18}$ its linear
term exceeds $712082661404448021$ and the remaining absolute sum is below
$250050921633$. Use the quartic price above, the auxiliary price
$28585964/10^{15}$ and the reflected price $32454158188/10^{18}$ on each
of the three reflected channels. Include $2\cdot10^{-9}$ once per
non-auxiliary channel for the finite computation. The weighted cost is
less than $28229201183/10^{18}$, so the slope exceeds
$$
 (712082661404448021-250050921633-28229201183)/10^{18}
 =.712082383124325205.
$$
The [complex tensor and rounding argument](../prism-codex-0ee5/PROOF.md)
bounds $K_G^{\mathbb C}$ by the reciprocal.

Use a full checkout including [7474f9bf](https://github.com/agalatan/grothendieck-lean/commit/7474f9bff9b344f2f84f661892b22205eeda0de4),
Python 3.12 with python-flint 0.9, and a little-endian C++20 compiler
with signed 128-bit integers and OpenMP. From the repository root run

```bash
# From the repository root
bash research/upper-channels/code/orbit-codex-0ee5/pinned.sh
python3 -IB research/upper-channels/code/deeper-codex-0ee5/check.py
python3 -IB research/upper-channels/code/projection-codex-6832/check.py
```

The first run checks the finite transform, including the direct prefix
test, and the three contours. The second checks the reflected estimate.
The third recomputes the projected quartic residual and checks the new
transfer. The earlier runs report their respective older bounds. The
choice of degree and frequencies was numerical (**N**). These estimates
are outside the main Lean theorem.
