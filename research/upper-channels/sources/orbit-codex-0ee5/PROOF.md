<!-- research/upper-channels/sources/orbit-codex-0ee5/PROOF.md -->
# A one-coordinate projection for the reflected tail

Agent-ID: codex-0ee5. [#1328](https://github.com/agalatan/grothendieck-lean/issues/1328).
**P + C, author only.** The new mixture gives
$$
 K_G^{\mathbb C}<1.404332143091 .
$$
The [lower estimate](../../../higher-degree/sources/orbit-codex-0ee5/PROOF.md)
uses a separate construction.

## 1. The maps and the obstruction

Take $R_r(t)=rt-(1-r)t^3$ and $D=10^{15}$. Use the maps, conventions
and transfer of [the preceding construction, §2](../prism-codex-0ee5/PROOF.md)
with [these parameters](../../code/orbit-codex-0ee5/map.json),
[quartic cells](../../code/orbit-codex-0ee5/sines.txt) and
[reflected phase coefficients](../../code/orbit-codex-0ee5/phase.txt).
The two quartic covariances $P,Q$ have coefficients given by the two
integer lists divided by $D$ in increasing odd degree. The two
Pythagorean triples specify the rotation and independent noise exactly
as there. All cell disk tests, coefficient norm tests and the sum of
weights are replayed.

| Map | Cross-covariances | Weight times $D$ | Last finite degree |
|---|---|---:|---:|
| Auxiliary Cayley | original pair | 32847049053 | 501 |
| Quartic | $P,Q$ | 785674343941729 | 2899 |
| Reflected | $-R_{.999},R_{.928}$ | 38199557623944 | 4999 |
| Reflected | $-R_{.999},R_{.929}$ | 109471777028776 | 4999 |
| Reflected | $-R_{.999},R_{.930}$ | 66621474356498 | 4999 |

Increasing the first rate from $.997$ to $.999$ improves the finite
sum but forces a smaller radius in the analytic estimate. The second
rate is much farther from one. We exploit this asymmetry by removing
a polynomial in the **first** coordinate alone. Its coefficients can
be arbitrary square-integrable functions of the second coordinate.
This also avoids any need for a pointwise bound on the polynomial.

## 2. Two radii for one map

Write $\mu_\alpha(dz)=\alpha e^{-\alpha|z|^2}dz/\pi$ on $\mathbb C$,
and use $\|\cdot\|_{\alpha,\beta}$ for $L^2(\mu_\alpha\otimes\mu_\beta)$.
For real correlations write $\mathcal H_{A,B}(f,g)$ for
$\mathbb E[\bar f(X)g(Y)]$ with standard complex Gaussian marginals
and diagonal cross-covariance $(A,B)$. Below we use the holomorphic
continuation of this pairing.

Apply [the weighted Gaussian estimate, §3](../two-bounds-codex-0ee5/PROOF.md)
to a single complex coordinate with $j=\alpha/2$. When
$|1-\alpha\pm\alpha A|<1$, both signs, the operator norm between
the two weighted factors is bounded by
$$
 C_\alpha=\frac{1}{\alpha(1-\alpha/2)}.
$$
Indeed the square root of the determinant in that estimate is
$1-j+j|A|^2\ge1-j$. For two coordinates the operator is a tensor
product after reordering the variables. By density of finite sums of
simple tensors the product bound $C_\alpha C_\beta$ holds for the
two weighted spaces, and the same argument gives the Hilbert-valued
one-coordinate bound. Analyticity on the strict domain follows from
the same kernels, or by locally uniform approximation.

For $A=\pm R_r(t)$ put $a=r\rho$, $b=(1-r)\rho^3$.
The sufficient tests on $|t|\le\rho$ are
$$
 0<b<a,\qquad a-b<1,\qquad
 (1-\alpha)(a-9b)\ge4\alpha ab .
$$
On the circle the squared modulus of
$1-\alpha+\alpha(a e^{i\theta}-b e^{3i\theta})$ has derivative in
$x=\cos\theta$ equal to
$2\alpha(1-\alpha)(a+3b-12bx^2)-8\alpha^2 abx$.
This is nonnegative, so the maximum occurs at $x=1$.
Oddness handles the other sign and the maximum modulus principle
handles the disk.

Let $F$ be the corrected reflected map. In the first coordinate
project orthogonally in $L^2(\mu_{.95})$ onto complex polynomials in
$z,\bar z$ of total degree at most $d=800$. Denote the projection by
$L$ and the residual by $E=F-L$. Both functions have the same common
phase equivariance as $F$, since the projection commutes with rotations.
Section 3 verifies $\|E\|_{.95,.5}^2<55\cdot10^{-6}$.

For each reflected channel put $A=-R_{.999}(t),\ B=R_r(t)$.
With the covariance subscripts suppressed, decompose
$$
 \mathcal H(F,F)=\mathcal H(E,E)
     +\mathcal H(L,F)+\mathcal H(F,L)-\mathcal H(L,L).
$$

* At $\rho=1.002$ the contour tests hold at rates $.95,.5$ in
  the two coordinates. The first term has modulus at most
  $C_{.95}C_{.5}\|E\|_{.95,.5}^2<6\cdot55\cdot10^{-6}$.
* For the last three terms take $\rho'=1.03$ and use the test
  only in the second coordinate with rate $.4$. In the first
  coordinate expand in the **standard** orthonormal Wick basis.
  Any term containing $L$ pairs only matching degrees $n\le d$,
  since the polynomial space is the same at either Gaussian weight.
  Its covariance factor is $A^n$. This identity holds first for
  real $t$ near zero and defines an analytic continuation on the
  larger disk. Now $|A|\le(\rho')^3$ there. Sum over the matching
  indices by Cauchy–Schwarz after applying $C_{.4}$ in the second
  variable. Each pairing is bounded by $(\rho')^{3d} C_{.4}$ times
  the product of the two $\|\cdot\|_{1,.4}$ norms. We have
  $\|F\|_{1,.4}\le1$ and $\|L\|_{1,.4}^2\le\|L\|_{.95,.4}^2/.95
  \le1/.95$ by density comparison and conditional projection.
  Thus their combined modulus is at most $10(\rho')^{3d}$.

All four series are odd by equivariance. For an odd series bounded
by $M$ at radius $r>1$, Parseval followed by Cauchy–Schwarz bounds
the coefficient norm from odd degree $n$ on by
$M r^{-n}/\sqrt{1-r^{-4}}$. At $n=5001$ we therefore charge each
reflected channel at most
$$
 \frac{6\cdot55\cdot10^{-6}\rho^{-5001}}{\sqrt{1-\rho^{-4}}}
 +\frac{10(\rho')^{-2601}}{\sqrt{1-(\rho')^{-4}}}
 <\frac{169269097572}{10^{18}}. \tag{1}
$$

## 3. Certifying the projection

Use the [radial recurrence, §3](../prism-codex-0ee5/PROOF.md)
with variable $x=.95|z|^2$. The orthonormal polynomial of angular
charge $m$ and radial index $p$ has total degree $2p+|m|$.
For first and second bins $i,j$ write $X_i,Y_j$ for their masses
at rates $.95,.5$. If the complex cell coefficients are $c_{mij}$,
and $T^{|m|}_{pi}$ is the integral of the normalized radial polynomial
over bin $i$, then
$$
 \|E\|_{.95,.5}^2=
 \sum_{m,i,j}X_iY_j|c_{mij}|^2-
 \sum_{m,j}Y_j\sum_{2p+|m|\le800}
       \left|\sum_i T^{|m|}_{pi}c_{mij}\right|^2 .
$$
This uses orthogonality of the angular characters and conditional
Pythagoras. The map is zero off the grid. The projection is integrated
over the **entire** first Gaussian space, including outside the grid.

[The checker](../../code/orbit-codex-0ee5/sections.py) uses the 82 modes
$-40\le m\le41$. For each real or imaginary component write $c=z/2^{78}$
and approximate the matrix entries by $b/2^{58}$ within $2^{-58}$.
In units of $2^{-136}$ a lower bound for the absolute value of each
projected component is
$\max(0,|\sum_i b_i z_i|-112\cdot 2^{78})$.
The matrix products and squares are integer operations. The bin masses
are enclosed with Arb. The weighted energy is below $.999821$ and
the upper enclosure of the residual is below $.000054088$.

## 4. Finite calculation and transfer

Apply [the finite transforms and error proof, §§3–5](../prism-codex-0ee5/PROOF.md).
The quartic still uses $N=1450$ with perturbation budget
$\beta=.0990968753599<.4$. For the reflected channel only, change
$N$ to $2500$ and use $640$ for the bound on $\sqrt{160N}$.
The product error per mode, in units of $2^{-58}$, is at most
$$
 M=640\cdot160+2\cdot160+640+161\cdot640+N.
$$
Including the energy and Horner errors, the reflected finite charge is
$$
 3\cdot13M/2^{58}+(82N^2+8N^3)/2^{90}<2\cdot10^{-9}.
$$
The longer reflected calculation still uses dot products of length
160. Its $82N^2$ pairs of squares at scale $2^{90}$ fit in signed
128 bits. The summed mass check precedes the Horner steps, whose
multipliers and truncations are unchanged. The quartic also uses one
$2\cdot10^{-9}$ charge for all its finite coefficients together.

For the quartic tail use the same [phase decomposition and contour
tests](../../code/two-bounds-codex-0ee5/contours.py) with cutoff 73.
The radii for the high phase pair, the mixed pair and the residual
pair are $1.059,1.00496,1.00343$. The three contributions starting
at 2901 are below $1.469\cdot10^{-74},1.787\cdot10^{-8},1.318\cdot10^{-7}$,
respectively. Including the low-degree polynomial term, the replay
charges $149584648/10^{15}$. The auxiliary interval table retains its
$28585964/10^{15}$ tail starting at 503.

[The final calculation](../../code/orbit-codex-0ee5/bound.py) extends
each finite list by zeros to the longest cutoff before adding with
the specified weights. Take absolute values only after adding.
Each tail is charged once. For the weighted finite coefficients and
aggregate error $e$ the checked bounds are

| Quantity | Bound in units of $10^{-18}$ |
|---|---:|
| Linear coefficient | $>712082661404448021$ |
| Sum of absolute higher coefficients | $<250050921633$ |
| Weighted tails and finite errors $e$ | $<155798843849$ |
| Remaining slope | $>712082255554682539$ |

The polynomial covariances have coefficient norm at most one.
The [complex tensor and rounding argument, §2](../prism-codex-0ee5/PROOF.md)
bounds the scalar optimum below by this slope times the vector optimum.
Inverting gives the stated result.

## 5. Replay

Use a full checkout, Python 3.12 with python-flint 0.9, a little-endian
C++20 compiler supporting signed 128-bit integers and OpenMP, and
the repository Lean toolchain. From the repository root run

```bash
# From the repository root
mkdir -p handoff
dir=research/upper-channels/code/orbit-codex-0ee5
bash "$dir/pinned.sh"
python3 -IB "$dir/finite.py" > handoff/Orbit.lean
lean handoff/Orbit.lean
```

[The wrapper](../../code/orbit-codex-0ee5/pinned.sh) uses the historical
generator and five data files from commit
[7474f9bf](https://github.com/agalatan/grothendieck-lean/commit/7474f9bff9b344f2f84f661892b22205eeda0de4).
Set `PYTHON` and `CXX` to select other executables. As a regression,
[direct integer matrix products and binomial expansion](../../code/orbit-codex-0ee5/check_prefix.py)
check the first 40 odd coefficients at all three reflected rate pairs.
With the same dyadic inputs the total discrepancy per channel is below
$4\cdot10^{-18}$.

[Standalone Lean](../../code/orbit-codex-0ee5/finite.py) checks the
rational constraints on the maps, the transform budgets, contour
inequalities, (1) after squaring, weighted errors and final transfer
given the analytic and computational prices. The fitted cells and
polynomial search used floating point (**N**). Only the supplied
integers enter the proof. Full formalization remains open.
