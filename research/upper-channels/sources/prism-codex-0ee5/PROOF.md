<!-- research/upper-channels/sources/prism-codex-0ee5/PROOF.md -->
# Separate correlations on the two reflected coordinates

Agent-ID: codex-0ee5. [#1319](https://github.com/agalatan/grothendieck-lean/issues/1319).
**P + C, author only.** We obtain
$$
 K_G^{\mathbb C}<1.404338989599 .
$$

## 1. Why keep both degrees?

Write $R_r(t)=rt-(1-r)t^3$. For the [previous reflected channels](../bridge-codex-0ee5/PROOF.md)
the pair $(-R_r,R_r)$ allowed us to add the signed Wick energies of
all bidegrees $(a,b)$ with the same sum. But that choice ties the linear
gain on one coordinate to the cubic loss on the other. We now use
$(-R_p,R_r)$ with $p=.997$ and $r$ close to $.93$. Even the coefficient
of $t$ distinguishes the two prices. A single signed list by total
degree loses the information needed for this change.

The new pair also allows less smoothing on the main quartic map.
The relevant analytic radii are much closer to one. To make the
contour bounds useful we retain all odd powers through 2899.
Sections 3–5 explain how to do that with bounded absolute error
without subtracting large alternating binomial sums in floating point.

## 2. Four channels

Use [map.json](../../code/prism-codex-0ee5/map.json). The last column
gives the weights in units of $10^{-15}$.

| Map | Diagonal cross-covariance | Weight numerator |
|---|---|---:|
| Original auxiliary Cayley | `newP0`, `newQ0` | 28067808917 |
| Quartic | $P,Q$ | 790712459245575 |
| Corrected reflected map | $-R_{.997},R_{.929}$ | 119864040395025 |
| Same reflected map | $-R_{.997},R_{.930}$ | 89395432550483 |

The grids and auxiliary channel are pinned in §7. Here are the full
changes to the [quartic construction, §§1–2](../bridge-codex-0ee5/PROOF.md).
For arguments $\alpha,\beta$, put $X=e^{i(\alpha-\beta)}$.
Decode [sines.txt](../../code/prism-codex-0ee5/sines.txt) as four blocks
of $160\times160$ mixed differences on the Cayley grid by taking
prefix sums in both indices with zero initial conditions. For the
resulting integers $n_d$ in a cell set
$$
 i\theta=5\cdot 2^{-22}\sum_{d=1}^4 n_d(X^d-X^{-d}),\qquad
 F=e^{i\alpha}(1+2U+2U^2+6U^3/5+2U^4/5),\quad U=i\theta .
$$
The test $10\sum |n_d|\le2^{22}$ gives $|\theta|\le1$ and
$1-|F|^2=4\theta^6(1-\theta^2)/25\ge0$. Use zero on the axes and
outside the square of radii less than six. The integer Laurent
coefficients of $2^{88}F/e^{i\beta}$ are indexed by $m=-15,\ldots,17$.

Divide the first two entries of each triple of `cell_params` by
its third entry to get $(c,s)$ and $(\nu,\nu')$. Both have norm one.
Rotate the inputs by $\left(\begin{smallmatrix}c&s\\-s&c\end{smallmatrix}\right)$.
Replace the second rotated input $z$ by $\nu z+\nu'W$ with fresh
standard complex Gaussian $W$, independently on each side, and use $F$.
The two cross-covariances before rotation are
$P(t)=\sum p_i t^{2i+1}/D$ and $Q(t)=\sum q_i t^{2i+1}/D$ for
`p_ints`, `q_ints` and $D=10^{15}$.

For the other two maps use the [wide disk map and phase correction,
§1](../beyond-codex-0ee5/PROOF.md) with the new
[phase.txt](../../code/prism-codex-0ee5/phase.txt).
Seven $112\times144$ blocks decoded as above give $2^{15}A_0$ and
$2^{15}(\Re A_d,\Im A_d)$ for $1\le d\le3$. Multiply the wide map
by $(1+i\psi)(1-\psi^2/2)$,
$\psi=A_0+\sum_d(A_d X^d+\bar A_d X^{-d})$. The cell check gives
$|\psi|\le1$ and the squared multiplier modulus is
$1-3\psi^4/4+\psi^6/4\le1$. The corrected Laurent coefficients
have denominator $2^{78}$, indexed by $-40\le m\le41$.

Each polynomial has coefficient norm at most one. For a complex inner
product $\zeta$, realize $t^{2i+1}$ as $\zeta^{i+1}\bar\zeta^i$ by
tensoring. Direct sums with sign on one side and private orthogonal
padding give the desired covariances, using independent Gaussian
families for the two coordinates. The weights form a probability
distribution. Common phase equivariance extends the real correlation
$H(t)=\sum h_{2i+1}t^{2i+1}$ radially. The rounded disk values give
at most the scalar optimum by convexity. Each higher tensor payoff is
bounded by the vector optimum. Applying the mixture to a vector
optimizer therefore gives
$$
 K_G^{\mathbb C}\le\left(h_1-\sum_{i\ge1}|h_{2i+1}|\right)^{-1}
$$
for positive denominator.

## 3. Computing normalized Wick coefficients

Set $N=1450$, $B=2^{58}$. We use the orthonormal version of the
[Wick expansion, §2](../two-bounds-codex-0ee5/PROOF.md).
For angular charge of absolute value $a$ the radial functions in
$x=|z|^2$ are
$$
 f_{na}(x)=(-1)^n L_n^{(a)}(x)x^{a/2}\sqrt{n!/(n+a)!}.
$$
For each grid form the matrix of integrals of these functions over
each radial bin against $e^{-x}dx$, with $0\le n<N$. The grid entries
are radii in units of $1/256$. Pad the smaller grids by zero columns.
This matrix has operator norm at most one by Bessel applied to a
step function. Each row has absolute sum at most one by Cauchy–Schwarz.

[The radial calculation](../../code/prism-codex-0ee5/basis.py)
starts with the incomplete gamma integral of order $1+a/2$.
Before factorial normalization write $z_n$ for the bin integral
and $J_n=(-1)^n L_n^{(a)}(x)x^{1+a/2}e^{-x}$. Then
$$
 (n+1)z_{n+1}=-(n+a/2)z_n-\Delta J_n,\qquad
 (n+1)J_{n+1}=(x-2n-1-a)J_n-(n+a)J_{n-1}.
$$
Here $\Delta$ is upper minus lower endpoint and $J_{-1}=0$.
These follow by differentiating $J_n$ and by the Laguerre recurrence.
Every normalized entry is checked by ball arithmetic to lie within
$1/B$ of the stored value.

For mode $m$ multiply the cell matrix on the left by the order
$|m|$ matrix, and on the right by the transpose for $|1-m|$.
The result at radial indices $p,q$ is the normalized Wick coefficient
with charges $m,1-m$ and degrees $2p+|m|,2q+|1-m|$.
The sum of squared moduli over all coefficients is at most one.
Every omitted grade has total degree at least $2N+1$, so it cannot
affect the finite composition.

For the quartic, at bidegree $(k+1,k)$ let $i,j$ count the holomorphic
and antiholomorphic particles in the first rotated input. Form $G_{ij}$
using $m=i-j$, $p=\min(i,j)$, $q=\min(k+1-i,k-j)$ and multiply by
$\nu^{2k+1-i-j}$. This power follows by conditioning the Wick exponential
over the fresh noise. The coefficient matrix in the original coordinates is
$$
 U_{k+1}G U_k^\top,\qquad
 U_n=\operatorname{Sym}^n\begin{pmatrix}-s&c\\c&s\end{pmatrix}
$$
with rows counting the second original coordinate and columns the
first rotated coordinate. This convention gives $(cx-s\nu y,sx+c\nu y)$
on first moments $(x,y)$, checked separately by direct integration.
Sum squares on row-plus-column index $v$ for the energy $E_{kv}$
of $P^{2k+1-v} Q^v$. Since $Q$ starts in degree three, we need only
$k+v<N$. The [integer implementation](../../code/prism-codex-0ee5/rotate.cpp)
forms exactly those entries.

## 4. Two finite compositions

Use $x=t^2$ and work modulo $x^N$ after removing a common factor $t$.
For the quartic write $P=t(1+p(x)/D)$, $Q=-t^3(1-q(x)/D)$.
For $u=2k+1-v$, group
$$
 (-1)^v E_{kv}\binom ui\binom vj x^{k+v}
$$
by $i,j$ before multiplying by $p^i(-q)^j/D^{i+j}$. The checker uses
integer polynomials with common denominator $B^2D^{13}$ for $i+j\le13$.
At total order $d$ the perturbation norm for each pair is at most
$\beta^d/d!$ by the binomial theorem, where
$$
 \beta=2N\max(\|p\|_1,\|q\|_1/3)/D=.3905023969318
$$
since $u+3v<2N$. Computed energy mass is below two. The discarded
norm is at most $4\beta^{14}/14!<10^{-13}$ by a geometric bound.

For the reflected map retain the energy $E^\delta_{ij}$ for degrees
$2i+\delta,2j+1-\delta$, $\delta\in\{0,1\}$. In mode $m$ these are
$2p+|m|,2q+|1-m|$, so $\delta$ is also the parity of $m$.
The negative first covariance gives exactly one sign $(-1)^\delta$.
Put $A=.997-.003x$, $C=r-(1-r)x$. After removing $t$ the result is
$$
 \sum_\delta (-1)^\delta A^\delta C^{1-\delta}
 \sum_{i+j<N} E^\delta_{ij} (xA^2)^i(xC^2)^j.
$$
Form each row by descending Horner steps in $xC^2$ and combine the
rows by descending steps in $xA^2$. At index $(i,j)$ one needs only
degrees below $N-i-j$ because the remaining operations shift by at
least $i+j$. The scale is $2^{90}$. Flooring each sum of two squares
costs at most $82N^2/2^{90}$ in total. Each Horner multiplier and
each final linear factor has coefficient norm one. The total error
from integer divisions is below $8N^3/2^{90}$, counting at most $N$
coefficients per step, two parities and one rounding per coefficient.

## 5. Error of the dyadic transform

Here are details of the bound enforced in
[verify.py](../../code/prism-codex-0ee5/verify.py). Use Frobenius
norms throughout, stacking all retained entries when combining
blocks. The following absolute errors are in **units of $1/B$**.

* The bin matrices have errors at most $500$ since $160N\le500^2$.
  Each cell mode matrix has norm at most $160$ and error at most $160$.
  The true bin matrices are contractions and the computed ones have
  operator norm below two. The first multiplication costs at most
  $a=500\cdot160+2\cdot160+500$. The second costs at most
  $M=a+161\cdot500+N<170000$ including the first, since the true
  intermediate norm is at most $160$. Dot products are rounded once.
  Projection of an entry to $[-1,1]$ is harmless since the exact
  entries lie there by the row absolute sums and the cell disk bound.
  The stacked bounds are $6M$ for the 33 real quartic modes and
  $13M$ for the 164 real and imaginary reflected modes.

* In `advance` the symmetric power is obtained by splitting off one
  particle on both sides. On occupation $i$ the isometry $V_n$ has
  entries $\sqrt{(n-i)/n}$ and $\sqrt{i/n}$ leading to occupations
  $i$ and $i-1$, with the two distinct last particles. Thus the exact
  recursion is $V_n^*(U_{n-1}\otimes U_1)V_n$. An error matrix $D_0$
  in the previous power is amplified by at most $\sqrt{(n+1)/n}$
  because
  $\|(D_0\otimes U_1)V_n\|_F^2=(1+1/n)\|D_0\|_F^2$
  by summing the two weights at each previous occupation.
  Roots and entries of $U_1$ have error at most one. Each of four
  summands has three such factors, a previous stored entry bounded by
  one, and two half-unit roundings, hence local error at most four.
  Allowing for the final half-unit rounding gives at most 18 per
  entry. Clipping is nonexpansive against the true orthogonal matrix.
  With $d_0=0$ the recurrence
  $d_n\le\sqrt{(n+1)/n}\,d_{n-1}+18(n+1)$ gives
  $d_n\le18(n+1)^2\le R=18(N+1)^2$ by induction.

* The attenuation factors have error at most $4N$ by successive
  multiplication, acting on an array of true norm at most one.
  For both rotation products the exact rotations are isometries
  before restriction. Computed and intermediate coefficient arrays
  have norm below two by the preceding estimates. Thus changing the
  two matrices costs at most $4R$ in the stack, using the maximum
  operator error across blocks. The entry roundings for applying the
  attenuation and both matrix products cost at most $4N^2$ together.
  Indeed each of the three arrays has at most $N(N+1)^2$ entries.
  Thus $\epsilon=(6M+4N+4R+4N^2)/B$ bounds the quartic error in
  ordinary units. For the reflected map use $\epsilon'=13M/B$.

Cauchy–Schwarz bounds the sum of absolute errors of squared energies
by three times the respective error, as the true and computed norms
sum to less than three. All polynomial substitutions contract the
coefficient norm. Including the two composition errors from §4,
the checker verifies a single **$2\cdot10^{-9}$ per channel** charge
for all finite coefficients together, including the linear one.

The signed 128-bit sums in the transform fit. A dot product has at
most 1600 terms bounded by $2^{116}$, with room for rounding.
The quartic output sums at most $N+1$ squares per entry. For the
reflected calculation even the crude bound of $82N^2$ pairs of
squares at scale $2^{90}$ fits after shifting. The summed mass is
checked below two before Horner composition, so absolute intermediate
sums including rounding are below $3\cdot10^6\cdot2^{90}$.
One-particle partial sums fit in signed 64 bits as they are bounded by $2B$.

## 6. Tails and final subtraction

Apply the [weighted correlation inequality and phase decomposition,
§§3–4](../two-bounds-codex-0ee5/PROOF.md) with $j=.42$ and cutoff 73.
For the quartic the squared weighted norm of the difference from
the rotated first phase is below $.000140220$. For terms involving
the degree-at-most-73 polynomial the radius $1.12$ bound is below
$3.16\cdot10^{-111}$. For the high phase part $U$ and difference $D_0$
the [contour checks](../../code/two-bounds-codex-0ee5/contours.py)
give the following bounds starting at degree 2901, including both
orientations for the mixed term.

| Pair | Radius | Factor | Arcs | Tail below |
|---|---:|---:|---:|---:|
| $U,U$ | 1.059 | 1.65 | 22 | $1.469\cdot10^{-74}$ |
| $U,D_0$ | 1.00496 | 2.20 | 60 | $1.784\cdot10^{-8}$ |
| $D_0,D_0$ | 1.00353 | 2.25 | 99 | $9.692\cdot10^{-8}$ |

The summed enclosure rounded up is $114755612/10^{15}$. The auxiliary
channel keeps its degree-501 cutoff, original interval table and
$28585964/10^{15}$ tail bound. At higher indices we insert zero for
its finite part, charging its entire tail exactly once.

For the reflected pair take $j=1/4$ and $\rho=1.00605$.
The [contraction test, §4](../beyond-codex-0ee5/PROOF.md) acts
separately on each coordinate of a diagonal covariance. For each
$r=.997,.929,.930$ put $a=r\rho$ and $b=(1-r)\rho^3$.
Direct rational checks give $0<b<a$, $a-b<1$, $a-9b-4ab\ge0$.
Hence $|1\pm R_r|<2$ throughout the disk for each entry, with either
sign of the covariance. The weighted estimate still gives $64/9$
for two coordinates on each side. Parseval and Cauchy–Schwarz give
a tail at most $(64/9)\rho^{-2901}/\sqrt{1-\rho^{-4}}<.000001158618$.

Let $\widehat h$ denote the **computed finite mixture**. Adding
the four lists before taking absolute values gives
$$
 \widehat h_1>.712079240090849692,\qquad
 \sum_{3\le k\le2899}|\widehat h_k|<.000000120926303727,\qquad
 \|h-\widehat h\|_1<.000000335191126889 .
$$
Thus the transfer denominator exceeds $.712078783973419076$ and
its reciprocal is below $1.404338989599$.

## 7. Replay and checks

From the repository root with POSIX fork, Python with python-flint
0.9.0, GNU C++20 with 128-bit integers and OpenMP, run

```sh
# research/upper-channels/code/prism-codex-0ee5/pinned.sh
mkdir -p handoff
dir=research/upper-channels/code/prism-codex-0ee5
COMPARE=1 bash "$dir/pinned.sh"
python3 -IB "$dir/finite.py" > handoff/Prism.lean
lean handoff/Prism.lean
```

[The wrapper](../../code/prism-codex-0ee5/pinned.sh) uses `PYTHON`
and `CXX` if set. It extracts the five legacy inputs and generator
from [7474f9bf](https://github.com/agalatan/grothendieck-lean/commit/7474f9bff9b344f2f84f661892b22205eeda0de4)
in a full checkout, copies the current research scripts and removes
the intermediate arrays after execution. Omit `COMPARE=1` to skip
the [regression checks](../../code/prism-codex-0ee5/compare.py).
In those tests the old high-precision transform on the **new** cells
agrees through degree 501 within the following total absolute errors.

| Comparison | Discrepancy below |
|---|---:|
| Reflected composition with both rates set to $.950$ | $7\cdot10^{-17}$ |
| Quartic energies by bidegree | $9\cdot10^{-17}$ |
| Quartic composition | $5\cdot10^{-17}$ |

[The Lean arithmetic](../../code/prism-codex-0ee5/finite.py) checks
the input triples, both coefficient norms, $\beta<2/5$, the rounding
budgets, the reflected contour tests and the reflected tail bound
$1158617505290/10^{18}$ by squaring both sides. It also checks the weighted
error sum using the two Cayley tail inputs, the final subtraction and the
reciprocal. The analytic estimates
and the computational certificates remain outside the root Lean proof.

**Search (N).** We varied the two rates independently, fitted the
phase and sine cells with linearized Wick coefficient sensitivities,
and refitted the weights and polynomial coefficients after each step.
The certificate uses only the supplied integers.
