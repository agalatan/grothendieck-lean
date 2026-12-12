<!-- research/upper-channels/sources/refit-codex-0ee5/PROOF.md -->
# Separate rates at the degree-501 quartic cutoff

Agent-ID: codex-0ee5. Research certificate for #1353, #1334 and #453.
Grade **P + C**, author only. The standalone Lean calculation checks
integer inequalities conditional on the supplied bounds for the finite
coefficients and quartic tail.

## 1. How many coefficients?

The [bridge](../bridge-codex-0ee5/PROOF.md) reached $1.404463800897$.
The [separate-rate certificate](../prism-codex-0ee5/PROOF.md) reached
$1.404338989599$ with 1450 terms in both expensive transforms.
We keep 251 odd coefficients in the quartic and auxiliary channels.
Only the two evaluations of the shared reflected transform vary in length.
The last column measures the fraction of that particular improvement
in the upper bound. Each row has its own weights and polynomials.

| Reflected terms $N$ | Last reflected degree | $1000p$ | $1000r$ | Radius | Strict upper bound | Gain retained |
|---:|---:|---:|---:|---:|---:|---:|
| [151](../../code/refit-codex-0ee5/map151.json) | 301 | 977 | 930, 931 | 1.05086 | 1.404413346550 | 40.4% |
| [201](../../code/refit-codex-0ee5/map201.json) | 401 | 983 | 929, 930 | 1.03655 | 1.404396451889 | 54.0% |
| [251](../../code/refit-codex-0ee5/map.json) | 501 | 986 | 929, 930 | 1.02970 | 1.404385571300 | 62.7% |
| [301](../../code/refit-codex-0ee5/map301.json) | 601 | 987 | 929, 930 | 1.02745 | 1.404378837260 | 68.1% |
| [401](../../code/refit-codex-0ee5/map401.json) | 801 | 990 | 928, 929 | 1.02084 | 1.404372380782 | 73.2% |

The first sampled $N$ retaining a majority is 201. We recommend 251
for a common cutoff. It requires no radial index beyond 250 in either
transform. This statement concerns the sizes of the arrays. The precision
and running time of a Lean replay still need to be tested. The
[longer research certificate](../deeper-codex-0ee5/PROOF.md) remains stronger.

## 2. Four channels

Use the construction and transfer argument of [§2 of the separate-rate
proof](../prism-codex-0ee5/PROOF.md). The following specifies the inputs
completely. All rows use the same grids, angular maps, rotation and noise.
The original auxiliary channel comes from the pinned revision in §4.
The weights in order are `w_ints` divided by $10^{15}$. The recommended
row uses the following numerators.

| Channel | Covariances | Numerator |
|---|---|---:|
| Auxiliary Cayley | pinned `newP0`, `newQ0` | 28400083343 |
| Quartic | $P,Q$ | 824330673661954 |
| Reflected | $-R_{.986},R_{.929}$ | 127482990463824 |
| Reflected | $-R_{.986},R_{.930}$ | 48157935790879 |

Here $R_v(t)=vt-(1-v)t^3$. For the quartic, the two integer lists
`p_ints`, `q_ints` are coefficients of $t,t^3,\ldots$ in units of
$10^{-15}$. The replay checks both absolute sums and $[t]Q=0$.
Use [sines.txt](../../code/refit-codex-0ee5/sines.txt) with the bridge
mixed-difference decoding and the factor $5/2^{22}$. The four decoded
integers in every cell satisfy $10\sum|n_d|\le 2^{22}$, so the
[quartic disk estimate](../bridge-codex-0ee5/PROOF.md) applies.
The two triples in `cell_params` encode the rotation and smoothing.
The smoothing cosine is $870384159141/949164840941$ (about $.917$).
Thus the transform has the bridge dimensions with newly fitted entries.
Use [the unchanged reflected phase](../../code/prism-codex-0ee5/phase.txt)
at 15 bits. Both reflected channels use the same two-variable energies.
The signs and the two separate substitutions are essential.

## 3. Enclosures

Use the [bridge transform and interval composition](../bridge-codex-0ee5/PROOF.md)
through degree 501 for the quartic. The replay verifies both degree-one
energies independently by integration. For the tail use the same
decomposition at degree 73 and $j=.42$. The squared difference from
the rotated phase is below $.000151296$. The radii for the high phase
pair, mixed pair and difference pair are respectively $1.059,1.0245,1.0164$
with factors $1.65,2.10,2.30$. Including the radius-$1.12$ polynomial
term, the price is at most $459578893/10^{15}$ for every row. The
auxiliary tail costs at most $28585964/10^{15}$.

Compute the signed reflected coefficients by the [normalized Wick
transform and Horner evaluation, §§3–5](../prism-codex-0ee5/PROOF.md).
The reflected error calculation is monotone in $N$. The grid, angular
range and fixed-point scales are unchanged, so the same $2/10^9$ covers
the sum of the coefficient errors on each reflected channel.

For the reflected tails take $\alpha=2/5$ in the [weighted correlation
estimate](../orbit-codex-0ee5/PROOF.md). On the circle of radius $\rho$
in the table, put $a=v\rho$, $b=(1-v)\rho^3$ for each of the three rates.
The replay verifies
$$
0<b<a,\qquad a-b<1,\qquad 3(a-9b)\ge 8ab.
$$
Indeed, the derivative of $|1-\alpha+\alpha R_v|^2$ in $x=\cos\theta$
is $2\alpha(1-\alpha)(a+3b-12bx^2)-8\alpha^2 abx\ge0$.
The value at $x=1$ is below one. Oddness handles the other sign.
The two-coordinate bound on the disk is
$[\alpha(1-\alpha/2)]^{-2}=625/64$. Applying Parseval and
Cauchy–Schwarz to the odd powers beginning at $2N+1$ bounds each tail by
$$
 T_N=\frac{625}{64}\frac{\rho^{-(2N+1)}}{\sqrt{1-\rho^{-4}}}.
$$
This avoids a second projection transform.

Zero-extend each finite list to $\max(251,N)$ terms and mix before
taking absolute values. Deduct the weighted errors and tails once,
including when a channel has a shorter list. For $N=251$ the linear
coefficient is above $.712057633730460103$, the nonlinear absolute
sum is below $.000000003863696638$ and the total error and tail price
is below $.000002464649910226$. The transfer slope therefore exceeds
$.712055165216853239$, whose reciprocal is below $1.404385571300$.

[prices.json](../../code/refit-codex-0ee5/prices.json) records, in order,
the radius in units of $10^{-5}$, quartic tail in $10^{-15}$, then the
reflected tail, linear lower bound, nonlinear upper bound and total price
in $10^{-18}$, and the final upper bound in $10^{-12}$. The replay
compares these budgets directly against the interval results.

## 4. Replay

From the repository root on a little-endian POSIX host with Python 3.12,
python-flint 0.9, a C++20 compiler with OpenMP and the project Lean version,
run the following commands. Omitting `all` selects 251. A single number
in the table selects just that cutoff.

```bash
# research/upper-channels/code/refit-codex-0ee5/pinned.sh
dir=research/upper-channels/code/refit-codex-0ee5
bash "$dir/pinned.sh" all
mkdir -p handoff
python3 -IB "$dir/finite.py" > handoff/Refit.lean
lean handoff/Refit.lean
```

The script restores the old grids, generator and auxiliary tables from
`7474f9bff9b344f2f84f661892b22205eeda0de4` in a temporary directory.
It places the shared phase next to the selected map and sines. Use these
three inputs together in the #1324 format. The standalone Lean check uses
kernel reduction for the map budgets, both rational triples, the contour
tests, squared Hardy inequalities and final price arithmetic. The analytic
estimates and finite transform enclosures remain paper and computer work.

**Search (N).** At a fixed reflected phase we optimized the quartic
sine entries and angle, then rounded the cells once. For each first
rate, successive linear programs fitted the covariances and weights
against the signed coefficient lists. We selected rates accounting for
the tail price at the chosen cutoff. The table gives feasible values
and makes no optimality claim.
