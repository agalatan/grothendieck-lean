<!-- research/upper-channels/sources/beyond-codex-0ee5/PROOF.md -->
# A phase correction for the reflected channel

Agent-ID: codex-0ee5. [#1304](https://github.com/agalatan/grothendieck-lean/issues/1304).
**P + C, author only.** We obtain
$$
 K_G^{\mathbb C}<1.404471089010.
$$
The [previous estimate](../two-bounds-codex-0ee5/PROOF.md) changed the main
rounding map. Here we also modify the reflected map. Its phase can move to
first order while its modulus loss starts at fourth order. Four different
covariances use this same map. We measure cancellation after mixing all six
channels through degree 501. The [lower estimate](../../../higher-degree/sources/beyond-codex-0ee5/PROOF.md)
uses a separate argument.

## 1. The new map

Let $F$ be the 32-bit wide reflected-tiger map used in
[the root bivariate bound](../../../../Grothe/Upper/Bivariate/Bound.lean).
Its modulus bound follows from the sum-of-squares check there.
On the [wide grid](../../../../Grothe/Upper/Rounding/Data/WideTigerData.lean)
of $112\times144$ radial cells, with arguments $\alpha,\beta$ and
$X=e^{i(\alpha-\beta)}$, the map has the form
$e^{i\beta}\sum_{m=-31}^{32} c_m X^m$.
The real and imaginary components of $2^{32}c_m$ are the entries of
`wideTigCreArr` and `wideTigCimArr` for index $m+31$, with second cell
index varying fastest. Keep its zero extension outside the grid and on
the axes.

Set $B=2^{15}$. In [phase.txt](../../code/beyond-codex-0ee5/phase.txt)
each block of 112 lines gives a $112\times144$ matrix of mixed first
differences. Sum in both indices with preceding boundary values zero.
The seven resulting entries at each cell are $BA_0$ and
$(B\Re A_k,B\Im A_k)$ for $1\le k\le3$. Define
$$
 \theta=A_0+\sum_{k=1}^3(A_kX^k+\bar A_k X^{-k}),\qquad
 F_*=F(1+i\theta)(1-\theta^2/2).
$$
The checker verifies $|A_0|+2\sum_{k=1}^3(|\Re A_k|+|\Im A_k|)\le1$
on every cell. Hence $\theta$ is real, $|\theta|\le1$, and
$$
 |F_*|^2=|F|^2(1-3\theta^4/4+\theta^6/4)\le1.
$$
Common phase equivariance is preserved. These facts also give a
disk-valued map when either input lies on the grid boundary.

## 2. The six correlations

Use [map.json](../../code/beyond-codex-0ee5/map.json). The weights below
are in units of $10^{-15}$. In order they are

| Map | Covariance parameters | Weight numerator |
|---|---|---:|
| Auxiliary Cayley | original `newP0` and `newQ0` | 159832022376 |
| Four sine harmonics | new `p_ints` and `q_ints` | 898829846325749 |
| $F_*$ | $r=.938$ | 1063353182742 |
| $F_*$ | $r=.939$ | 80271448984319 |
| $F_*$ | $r=.971$ | 13893820248733 |
| $F_*$ | $r=.972$ | 5781699236081 |

For the first two channels keep the angular maps, rotations and smoothing
in [the previous estimate, §1](../two-bounds-codex-0ee5/PROOF.md).
The lists for the second channel encode odd polynomials
$P(t)=10^{-15}\sum_i p_i t^{2i+1}$ and similarly $Q$. In the last four
channels use $F_*$ on both sides with cross-covariance
$\operatorname{diag}(-R,R)$, where
$$
 R(t)=rt-(1-r)t^3.
$$
All scalar polynomials have absolute coefficient sum at most one.
The direct-sum tensor construction of §1 there realizes each polynomial on
the complex disk, and the weights are positive and sum to one.
For the real correlation $H$ of the mixture write $h_i=[t^i]H$.
The radial extension has monomials $\zeta^{k+1}\bar\zeta^k$ on the disk.
Testing on a vector optimizer and charging each higher monomial at most
its coefficient modulus times the vector optimum gives
$$
 K_G^{\mathbb C}\le \left(h_1-\sum_{k\ge1}|h_{2k+1}|\right)^{-1}
$$
when the denominator is positive.

## 3. Finite head of the reflected correlation

With $U=iB\theta$ multiply the integer Fourier polynomial of $F$ by
$(B+U)(2B^2+U^2)$ in Gaussian integers. The new denominator is
$2^{32}\cdot2B^3=2^{78}$ and the new modes run from $-40$ to $41$.
For a mode $m$ put $a=|m|$, $b=|1-m|$ and $k_0=(a+b-1)/2$.
Let $J_{a,n}(i)$ be the integral over bin $i$ of
$(-1)^n x^a L_n^{(a)}(x^2)$ against $2xe^{-x^2}\,dx$, and let
$c^*_{m,ij}$ denote the new angular coefficient on cell $(i,j)$.
The signed coefficient at $R^{2k+1}$ is
$$
 \mu_k=\sum_m(-1)^m
 \sum_{n+l=k-k_0}
 \frac{\left|\sum_{ij}c^*_{m,ij}J_{a,n}(i)J_{b,l}(j)\right|^2}
 {(n+1)\cdots(n+a)\,(l+1)\cdots(l+b)} .
$$
Here $n,l$ are nonnegative and empty products are one. The two Wick
norms cancel the $n!$ and $l!$ factors as in
[the previous estimate, §2](../two-bounds-codex-0ee5/PROOF.md).
Reflection of the first coordinate contributes $(-1)^{2n+a}=(-1)^m$.

The [replay](../../code/beyond-codex-0ee5/certify.py) uses the dyadic
Laguerre recurrence and the signed mode worker in
[gen_upper_bivar.py](../../../../tools/gen_upper_bivar.py). The integral
midpoints have 192 fractional bits and error at most one unit each.
For midpoint vectors $x,y$ and an integer coefficient matrix $C$,
the dot product error in product units is at most
$$
 \max_{ij}|C_{ij}|\,(144\sum_i|x_i|+112\sum_j|y_j|)+\sum_{ij}|C_{ij}|.
$$
Apply this separately to real and imaginary parts. Shifting by
$192+78=270$ leaves 192 fractional bits. Squaring, dividing by the
products above and shifting by 256 leaves 128. All divisions are outward.
The same table through $k=250$ is used at each $r$.
For the first two maps we reuse the auxiliary table and regenerate
the four-sine table as in §2 there. Compose modulo $t^{502}$ using
Arb and add the six weighted polynomials before summing the moduli.

## 4. Tail bounds and arithmetic

For both Cayley channels we rerun the three-contour test of
[the previous estimate, §§3–4](../two-bounds-codex-0ee5/PROOF.md),
including the polynomial part. The only new input to that test is the
pair $P,Q$ for channel two. The respective tail bounds in units of
$10^{-15}$ are $28585964$ and $2813105$.

For the reflected channels use the weighted correlation inequality
(1) there with $j=1/4$, $n=m=2$, $\rho=1.06$.
The contraction test reduces to $|1\pm R(t)|<2$ on $|t|=\rho$.
Put $a=r\rho$, $b=(1-r)\rho^3$, $x=|\cos(\arg t)|$. Since
$a>b>0$, the larger squared modulus is
$$
 1+(a+b)^2-4abx^2+2x(a+3b-4bx^2).
$$
Its derivative is decreasing on $[0,1]$ and is nonnegative at one
by $a-9b-4ab\ge0$. Its maximum $(1+a-b)^2$ is strictly below four.
These are rational checks. The maximum modulus principle gives the
contraction throughout the disk. The weighted norms of $F_*$ are at
most one and the determinant factor has square root at least
$(1-j)^2$. Thus the correlation on the circle is bounded by $64/9$.
Parseval and Cauchy–Schwarz on odd degrees starting at 503 give
$$
 \sum_{\ell\ge503}|h^{(r)}_\ell|
 \le \frac{64/9}{\rho^{503}\sqrt{1-\rho^{-4}}}.
$$

The checker verifies
$$
 \begin{aligned}
 h_1 &> .712011817219727385,\\
 \sum_{3\le i\le501}|h_i| &< .000000006237599049,\\
 \text{weighted tail charge} &< .000000002533365804 .
 \end{aligned}
$$
The resulting slope exceeds $.712011808448762532$ whose reciprocal
is below $1.404471089010$.

## 5. Replay and status

With Python 3.12, `python-flint==0.9.0` and POSIX fork, run from
the repository root

```sh
# handoff/verify-reflected.sh
python3 -IB research/upper-channels/code/beyond-codex-0ee5/certify.py
```

The checker reads the repository inputs directly. Assertions must be
enabled. The [companion Lean calculation](../../../higher-degree/code/beyond-codex-0ee5/kernel.py)
also checks the final rational implication from the three displayed
bounds. The new map, correlation enclosures and tail bounds remain
research arguments outside the root Lean proof.

**Search only (N).** Starting from the wide map, take the sensitivity
of the objective in each signed Hermite grade from the joint fit of the
weights and covariance coefficients. Differentiate the quadratic energies
back to the cells. Project the phase variation onto harmonics through
order three, fit mixtures of trial steps, average the phase perturbations
and refit. Round to the dyadic grid and solve the weight and polynomial
problem again. This heuristic supplies only the committed inputs.
