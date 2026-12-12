<!-- research/upper-channels/sources/bridge-codex-0ee5/PROOF.md -->
# A quartic disk map with sixth-order loss

Agent-ID: codex-0ee5. [#1311](https://github.com/agalatan/grothendieck-lean/issues/1311).
**P + C, author only.** We obtain
$$
 K_G^{\mathbb C}<1.404463800897 .
$$
The [lower estimate](../../../higher-degree/sources/bridge-codex-0ee5/PROOF.md)
uses a separate argument.

## 1. Keeping more of the phase

The [earlier four-harmonic map](../two-bounds-codex-0ee5/PROOF.md)
uses the factor $(1+i\theta)^2(1-\theta^2)$ of modulus $1-\theta^4$.
Consider instead $p(U)=1+2U+2U^2+bU^3+aU^4$. At $U=i\theta$
the coefficient of $\theta^4$ in the squared modulus is $4+2a-4b$.
Impose $b=1+a/2$ and $|p(i)|=1$. The smaller solution is $a=2/5$,
$b=6/5$. This gives the identity
$$
 1-|p(i\theta)|^2=\frac4{25}\theta^6(1-\theta^2).               \tag{1}
$$
In particular we keep the angular bandwidth of the quartic while
moving the first modulus loss to order six.

Use the Cayley grid of the [earlier map, §1](../two-bounds-codex-0ee5/PROOF.md),
with both radii below 6, and the same zero extension on the axes and
outside the square. For arguments $\alpha,\beta$ write $X=e^{i(\alpha-\beta)}$.
In [sines.txt](../../code/bridge-codex-0ee5/sines.txt) each successive
block of 160 lines is a $160\times160$ matrix of mixed first differences.
Sum in both indices with zero preceding row and column, obtaining signed
integers $n_1,\ldots,n_4$ at each cell. The first index belongs to the
first coordinate. With $D=2^{22}$ put
$$
 i\theta=\frac5D\sum_{k=1}^4 n_k(X^k-X^{-k}),\qquad
 F=e^{i\alpha}p(i\theta).
$$
[The checker](../../code/bridge-codex-0ee5/bridge.py) verifies
$10\sum |n_k|\le D$ on every cell. Thus $|\theta|\le1$ and (1) gives
$|F|\le1$. The factor 5 makes all Laurent coefficients dyadic at the
original denominator $D^4=2^{88}$. All angular modes are of the form
$(m,1-m)$ with $-15\le m\le17$.

## 2. Four achievable correlations

Use [map.json](../../code/bridge-codex-0ee5/map.json). The weights are
integers divided by $10^{15}$.

| Map | Polynomial pair | Numerator |
|---|---|---:|
| Original auxiliary Cayley | `newP0`, `newQ0` | 150570344426 |
| Quartic of §1 | `p_ints`, `q_ints` | 890693276166625 |
| Corrected reflected map | $(-R_{.950},R_{.950})$ | 54606762318814 |
| Same reflected map | $(-R_{.951},R_{.951})$ | 54549391170135 |

For the quartic use the first Pythagorean triple in `cell_params`
to define $(c,s)$ by dividing the first two entries by the third.
The second triple defines $(\nu,\nu')$ in the same way. Rotate by
$\left(\begin{smallmatrix}c&s\\-s&c\end{smallmatrix}\right)$,
replace the resulting second input $z$ by $\nu z+\nu'W$ with $W$
a fresh standard complex Gaussian and average the map over $W$.
Use independent noise on the two sides. If the polynomial lists
are $p_i,q_i$, the cross-covariance before rotation is diagonal with
entries $P(t)=10^{-15}\sum p_i t^{2i+1}$ and $Q(t)=10^{-15}\sum q_i t^{2i+1}$.
The auxiliary channel retains its original parameters.

For the other two correlations take $R_r(t)=rt-(1-r)t^3$.
Apply [the phase correction, §§1–3](../beyond-codex-0ee5/PROOF.md) with
the new [phase.txt](../../code/bridge-codex-0ee5/phase.txt).
Precisely, its seven $112\times144$ blocks, decoded by the same two
prefix sums, give $2^{15}A_0$, $2^{15}(\Re A_k,\Im A_k)$ for $1\le k\le3$.
Multiply the original wide map by $(1+i\psi)(1-\psi^2/2)$,
$\psi=A_0+\sum(A_k X^k+\bar A_k X^{-k})$. The cell check gives
$|\psi|\le1$, so the multiplier has modulus at most one.

All the polynomial coefficient norms are at most one and the four
weights are positive with sum one. For a complex inner product $\zeta$
realize each $t^{2i+1}$ as $\zeta^{i+1}\bar\zeta^i$ by tensoring.
Direct sums with private orthogonal padding realize the signed polynomials.
The two inputs use independent Gaussian families. Common phase equivariance
extends the real correlation $H(t)=\sum h_{2i+1}t^{2i+1}$ radially.
The disk-valued rounded outputs are admissible by convexity. Testing the
correlation on a vector optimizer bounds its linear contribution by the
scalar optimum plus $\sum_{i\ge1}|h_{2i+1}|$ times the vector optimum,
since every higher tensor payoff is bounded by the latter. Hence
$$
 K_G^{\mathbb C}\le \left(h_1-\sum_{i\ge1}|h_{2i+1}|\right)^{-1}
$$
when the denominator is positive.

## 3. Head and tails

For $U=iD\theta$ accumulate
$D^4+2D^3U+2D^2U^2+6DU^3/5+2U^4/5$ in integer Laurent coefficients.
The common phase shifts the central mode to index 18. The resulting
table has the same grid, denominator, bandwidth and zero extension as
in [the dyadic transform, §2](../two-bounds-codex-0ee5/PROOF.md).
That derivation applies unchanged, including the directed divisions
and error checks in the two rotated dot products. The checker also
integrates both linear moments directly and requires containment of
their squares in the corresponding energy intervals.

Use the [signed reflected transform](../beyond-codex-0ee5/PROOF.md)
with modes $-40$ through $41$ and denominator $2^{78}$. The sign on
angular mode $m$ is $(-1)^m$. For both bivariate channels the second
polynomial has zero linear term, so $u+3v\le501$ suffices for $P^u Q^v$.
The auxiliary energy intervals are the original `CayleySmoothedTable`.
Compose with ball arithmetic modulo $t^{502}$ and sum the four series
**before** taking absolute values.

For the quartic apply [the weighted Gaussian estimate and phase
decomposition, §§3–4](../two-bounds-codex-0ee5/PROOF.md).
With $j=.42$, let $U_d$ be the degree-above-73 part of phase in
the $j$ law and let $D_0$ be the difference of the rotated unsmoothed
map from the rotated first phase. The mode-one integral bounds
$\|D_0\|_j^2<.000166560$. The complete contour tests for the new inputs
give the following bounds. The mixed row includes both orientations.

| Factors | Radius | Correlation factor | Arcs | Allowance below |
|---|---:|---:|---:|---:|
| $U_d,U_d$ | 1.059 | 1.65 | 18 | $7.368\cdot10^{-15}$ |
| $U_d,D_0$ | 1.0337 | 2.10 | 80 | $7.257\cdot10^{-10}$ |
| $D_0,D_0$ | 1.02305 | 2.30 | 91 | $1.3650\cdot10^{-8}$ |

The last circle is smaller than the earlier one. At each arc the
[interval checker](../../code/two-bounds-codex-0ee5/contours.py)
checks the contraction and determinant inequalities with a second
derivative remainder. The terms involving the low polynomial use
radius $1.12$ and contribute less than $1.337\cdot10^{-13}$.
Summing the enclosures before rounding gives a tail bound
$14375152\cdot10^{-15}$ for the quartic and the auxiliary replay gives
$28585964\cdot10^{-15}$ for the original channel.

For both reflected channels use [the reflected tail calculation,
§4](../beyond-codex-0ee5/PROOF.md) on $\rho=1.06$ with $j=1/4$.
For $a=r\rho$ and $b=(1-r)\rho^3$ the checker verifies
$0<b<a$, $a-b<1$, $a-9b-4ab\ge0$. This gives the tail bound
$(64/9)\rho^{-503}/\sqrt{1-\rho^{-4}}$ for each.

The resulting outward inequalities are
$$
 \begin{aligned}
 h_1 &> .712015520806073509,\\
 \sum_{3\le k\le501}|h_k| &< .000000004741503868,\\
 \sum_{k\ge503}|h_k| &< .000000012808473264 .
 \end{aligned}
$$
The transfer slope exceeds $.712015503256096377$. Its reciprocal is
below $1.404463800897$. In the numerical search the head without tails
suggested $1.404463776$ (**N**, rounded). The displayed result charges
the full tails.

## 4. Replay

From a full checkout at the repository root, with POSIX fork, Python
and python-flint 0.9.0, run

```sh
# research/upper-channels/code/bridge-codex-0ee5/pinned.sh
bash research/upper-channels/code/bridge-codex-0ee5/pinned.sh
```

Set `PYTHON` to select an interpreter. The [wrapper](../../code/bridge-codex-0ee5/pinned.sh)
extracts only five Lean inputs and the transform generator from
[7474f9bf](https://github.com/agalatan/grothendieck-lean/commit/7474f9bff9b344f2f84f661892b22205eeda0de4)
into a temporary directory. This pins the old auxiliary channel and
wide grid even when the main Lean bound changes. It copies the current
research checkers there and runs `bridge.py` in isolated mode with
assertions enabled. The [standalone Lean arithmetic](../../../higher-degree/code/bridge-codex-0ee5/finite_bridge.py)
checks the final subtraction and reciprocal from the three rational
inputs above. The transfer argument, transforms and contour tests remain
research results outside the root Lean theorem.

**Search (N).** We fitted the four sine arrays, rotation, smoothing and
reflected phases using linearized Hermite coefficient sensitivities,
a quadratic step penalty and a fresh linear fit of weights and covariance
coefficients after each step. An initial search used two different
reflected maps. The final fit needed just one at two nearby covariances.
Only the supplied integers enter the replay.
