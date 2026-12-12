<!-- research/upper-channels/sources/two-bounds-codex-0ee5/PROOF.md, 2026-12-12 -->
# Four sine harmonics and three Gaussian contours

Agent-ID: codex-0ee5. [#1298](https://github.com/agalatan/grothendieck-lean/issues/1298).
**P + C, author only.** The complex Grothendieck constant satisfies
$$
 K_G^{\mathbb C}<1.404473570210 .
$$
This is a computer-assisted research argument. The new map, its moment tables
and the analytic tail proof are outside the root Lean development.
See also the [companion lower estimate](../../../higher-degree/sources/two-bounds-codex-0ee5/PROOF.md).

The important change is the map in the channel carrying just over $90\%$
of the weight. It has four independently chosen sine coefficients on each
radial rectangle. The coefficient of the first power alone would give an
overoptimistic result, so the polynomials and the weights were optimized together
with the map, watching cancellation through degree 501. We keep the auxiliary
Cayley channel and both wide reflected-tiger channels from the
[repository construction](../../../../Grothe/Upper/Bivariate/Bound.lean)
by gemini-40b2 and gemini-fc45. The original six channels have zero weight.

## 1. The map and the transfer

Use standard complex Gaussian inputs. On a radial cell of the
[Cayley grid](../../../../Grothe/Upper/Rounding/Data/CayleyTCellData.lean)
write $\alpha,\beta$ for the arguments of the two coordinates and set
$$
 \theta=2\sum_{k=1}^4 s_k\sin(k(\alpha-\beta)),\qquad
 F=e^{i\alpha}(1+i\theta)^2(1-\theta^2).
$$
The 161 entries `cayleyTCellU` divided by 256 give the edges on each axis.
Set $F=0$ outside the square of radii below 6 and on either zero coordinate.
In [sines.txt](../../code/two-bounds-codex-0ee5/sines.txt) each successive
block of 160 lines gives the mixed first differences of $2^{22}s_k$, with
zero boundary values preceding the first row and column. Sum in both indices.
The first index is the bin for the first coordinate.
The checker verifies $2\sum_k |s_k|\le1$ in every cell.
Thus $|F|=1-\theta^4\le1$ and the map is equivariant under common phase.

Use the six integers in [map.json](../../code/two-bounds-codex-0ee5/map.json)
as two Pythagorean triples $(a,b,h),(d,f,g)$ and write
$$
 c=a/h,\quad s=b/h,\quad \nu=d/g,\quad
 U=\begin{pmatrix}c&s\\-s&c\end{pmatrix},\quad
 e=(c,s)^\top,\quad M=ee^\top+\nu(I-ee^\top).
$$
First rotate by $U$, then replace the second coordinate $w$ by
$\nu w+(f/g)W$ with $W$ an independent Gaussian, averaging the response over $W$.
This defines the disk-valued smoothed map. For each of the two polynomial
lists use $P(t)=\sum p_i t^{2i+1}/10^{15}$ and similarly $Q$.
Their absolute coefficient sums are at most one and $[t]Q=0$.
Apply the smoothed map on both sides with diagonal cross-covariance $(P(t),Q(t))$.
Equivalently use $F_0=F\circ U$ with cross-covariance
$$
 R(t)=M\operatorname{diag}(P(t),Q(t))M .
$$
Indeed $UM=\operatorname{diag}(1,\nu)U$. The same notation applies to the
auxiliary map with its original parameters.

For clarity, these prescriptions define achievable correlations for every
finite array of inner products. For $\zeta=\langle x,y\rangle$ replace
$t^{2i+1}$ by $\zeta^{i+1}\bar\zeta^i$. It is a tensor inner product of unit
vectors. Factor each real coefficient into a sign and two square roots of its
absolute value. Direct sums and orthogonal padding give unit vectors for each
polynomial. Take independent Gaussian projections for the two coordinates.
Common phase equivariance extends the real correlation to the same radial
series on the complex disk. Continuity at the boundary follows from absolute
summability of the Hermite expansion after substitution, by Cauchy–Schwarz
and the two coefficient norm bounds.

Let $H$ be the weighted correlation, $h_j=[t^j]H$. Only odd degrees occur.
For a matrix with scalar optimum $B$ and vector optimum $V$, test a vector
optimizer in this rounding, adjusting its phase so its payoff is real.
The linear term contributes $h_1 V$. Every higher odd monomial contributes
in modulus at most $|h_j|V$ by the tensor construction. Expected scalar payoff
is at most $B$, including for disk-valued outputs by convexity.
Hence $V/B\le 1/(h_1-\sum_{j\ge3}|h_j|)$ whenever the denominator is positive.

## 2. Rebuilding the finite head

[energies.py](../../code/two-bounds-codex-0ee5/energies.py) expands the
Laurent polynomial $(1+D)^2(1+D^2)$ exactly with
$D=\sum s_k(X^k-X^{-k})$, $X=e^{i(\alpha-\beta)}$.
After the outside phase the angular indices are $(m,1-m)$ with $-15\le m\le17$.
The table index is $17+m$. All coefficients have common denominator $2^{88}$.
The exact arithmetic from [gen_upper_bivar.py](../../../../tools/gen_upper_bivar.py)
then applies. We detail the normalization to specify which arrays are reused.

Use $H_{p,q}$ for the complex Wick polynomial of leading term $z^p\bar z^q$,
squared norm $p!q!$. Its radial factor is
$(-1)^n n!r^a L_n^{(a)}(r^2)$ with $a=|p-q|$, $n=\min(p,q)$.
For degree $(k+1,k)$ let $\Gamma_{ij}$ be the inner product of
$H_{i,j}\otimes H_{k+1-i,k-j}$ with $F$, divided by $k!$.
Here $m=i-j$. Put $n_1=\min(i,j)$, $n_2=\min(k+1-i,k-j)$ and
$k_0=(|m|+|1-m|-1)/2$, so $k=n_1+n_2+k_0$.

For a radial bin $[a_0,b_0)$ the Laguerre table integrates
$(-1)^n r^a L_n^{(a)}(r^2)$ against $2re^{-r^2}dr$.
For example if these integrals are $J_n$ and
$B_n(r)=(-1)^n r^{a+2} e^{-r^2}L_n^{(a)}(r^2)$, integration by parts gives
$$
 2(n+1)J_{n+1}=-(2n+a)J_n-2(B_n(b_0)-B_n(a_0)).
$$
The boundary terms obey the Laguerre recurrence. At $n=0$, expand the
primitive from zero as $e^{-r^2}r^{a+2}$ times a series starting at $2/(a+2)$
with successive multipliers $2r^2/(a+2+2l)$ for $l=1,2,\ldots$.
The routine bounds both this and the exponential after 480 terms by twice
the next term for the remainder ($r\le6$).
The two-bin dot product with angular coefficient $m$ needs the factor
$n_1!n_2!/k!$, exactly the reciprocal binomial and rising factorial in
`_gmid_worker`.

For output degrees $p_1+p_2=k+1$, $q_1+q_2=k$ let $L_{p_1,p_2}(i)$ be
the coefficient of $x^i y^{p_1+p_2-i}$ in
$$
 (cx-\nu s y)^{p_1}(sx+\nu c y)^{p_2}.
$$
The analogous $L_{q_1,q_2}$ applies in the antiholomorphic coordinates.
Conditioning the Wick exponential on the rotated noisy inputs gives
$\Gamma'_{p_2q_2}=\sum_{i,j} L_{p_1,p_2}(i)\Gamma_{ij}L_{q_1,q_2}(j)$.
In fact the two conditional linear forms are exactly the two factors above,
and Wick ordering removes the conditional noise contractions.
Writing $u=p_1+q_1$, $v=p_2+q_2$, the coefficient of $P^u Q^v$ is
$$
 A_{uv}=\sum_{p_2+q_2=v}
 \frac{\binom{k+1}{p_1}\binom{k}{q_1}}{k+1}\,|\Gamma'_{p_2q_2}|^2.
$$
This follows by dividing the squared inner products by the four factorials.
Only $u+3v\le501$ matters. In particular $k\le250$ and $v\le167$.

The generator uses directed integer division. The Laguerre midpoints have
608 fractional bits and the angular table has 88. The first shift is
$2\cdot608+88-512-48=744$. The subsequent binomial division includes the
other 48 bits, leaving 512 for $\Gamma$. Rotation coefficients have 512
and 400 fractional bits. The two successive dot products shift by 624 and
512 bits respectively, leaving 400 then 288. Squaring and shifting by 448
leaves 128 fractional bits for the energy enclosure.
Every midpoint used in a later product is checked to within one last-place
unit. The dot product error for integer midpoint vectors $a,b$ is bounded
by $\sum|a_i|+\sum|b_i|+\#a$ in product units. In the two-bin sum with
exact integer coefficients $c_{ij}$ the bound is
$160\max|c_{ij}|(\sum|a_i|+\sum|b_i|)+\sum|c_{ij}|$.
Assertions must be enabled.

As a separate normalization test the checker integrates the two first
moments directly. For the radial first moment use the primitive
$\sqrt\pi\operatorname{erf}(r)/2-r e^{-r^2}$. Pair angular modes 1 and 0
with the first and second coordinates respectively, apply $U^\top
\operatorname{diag}(1,\nu)$, square and compare against both table entries.

The auxiliary Cayley channel uses the original
[energy intervals](../../../../Grothe/Upper/Bivariate/CayleySmoothedTable.lean)
and `newP0,newQ0`. The last two channels use
[wideTigMuList](../../../../Grothe/Upper/Bivariate/WideTigerOverlap.lean)
and `newP2,newP3` respectively. Each of these signed lists has already
combined the two variables at $(-P,P)$, so its grade $k$ multiplies $P^{2k+1}$.
The original [tail caps](../../../../Grothe/Upper/Bivariate/Parameters.lean)
for these last two channels are unchanged.
[check.py](../../code/two-bounds-codex-0ee5/check.py) composes the enclosure
polynomials modulo $t^{502}$ with Arb, **combines the four heads before
taking absolute values**, and checks the rational margins in section 5.

## 3. Weighted Gaussian correlation estimate

For $0<j\le1/2$ use the norm $\|\cdot\|_j$ for the complex Gaussian density
$(2j/\pi)^n e^{-2j|z|^2}$. Let $A$ be a complex $n$ by $m$ matrix, $N=n+m$, and put
$$
 S=\begin{pmatrix}0&A\\A^\top&0\end{pmatrix},\qquad
 \Sigma=I+S,\qquad G=(1-j)I+jSS^* .
$$
For real $A$ let $\mathcal H_A(f,g)=\mathbb E[\bar f(X)g(Y)]$ for the
joint circular standard Gaussians of cross-covariance $A$.
The analytic continuation obeys
$$
 |\mathcal H_A(f,g)|\le
 \frac{\|f\|_j\|g\|_j}{(2j)^{N/2}\sqrt{\det G}}
 \quad\text{if}\quad \|I-2j\Sigma\|_{\rm op}<1. \tag{1}
$$

To see this take two real Gaussian copies with covariance $\Sigma$ and combine
them as $(x+i\xi)/\sqrt2$. For complex $A$, use the same two densities with
joint prefactor $(2\pi)^{-N}(\det\Sigma)^{-1}$. The condition implies
$\Re\Sigma-j\Sigma^*\Sigma\succ0$, hence invertibility and
$\Re(\Sigma^{-1})-jI\succ0$. This gives local Gaussian domination for the
functions here and holomorphic dependence on $A$.

Arrange **$n\ge m$** by transposing the integral kernel if necessary.
This preserves the operator norm and the determinant bound. Absorb the square
roots of the two weight densities into the functions. The remaining kernel has
constant $c_0=(2\pi)^{-N}(\pi/j)^{N/2}/\det\Sigma$ and two identical exponential
factors with precision matrix
$$
 \Sigma^{-1}-jI=\begin{pmatrix}B&C\\ C^\top&D_0\end{pmatrix}.
$$
Write $Z=\Re B$, $W=\Re D_0$, $K_r=(\Re C)^\top Z^{-1}(\Re C)$,
$K_i=(\Im C)^\top Z^{-1}(\Im C)$ and $T=W-K_r\succ0$.
Put $E_0=(K_r+K_i)/2$, $B_0=T+E_0$.

For the kernel of $L^*L$, integrating over both first-coordinate copies
and taking the modulus gives constant $|c_0|^2\pi^n/\det Z$ and per real copy
$$
 \exp\left(-\tfrac12[y^\top B_0y+y'^\top B_0y'-2y^\top E_0y']\right).
$$
The real correction on completing the square is
$\tfrac14[(y+y')^\top K_r(y+y')-(y-y')^\top K_i(y-y')]$.
Since $B_0\succ E_0\succeq0$, each row and column integral of the exponential
is at most $(2\pi)^m/\det B_0$ for both copies.
Schur's test and $2B_0=W+K_i+T$ therefore give
$$
 \|L\|_{\rm op}^2\le
 \frac{2^{-2n-m}j^{-N}}{|\det\Sigma|^2\det Z\det B_0}
 \le\frac{(2j)^{-N}}{|\det\Sigma|^2\det Z\det(W+K_i)} .
$$
Here replacing $\det B_0$ costs at most $2^m\le2^n$. This orientation
is relevant for the mixed term below.

Set $J=\operatorname{diag}(I_n,-I_m)$,
$K=(\Sigma^{-1}+J\bar\Sigma^{-1}J)/2-jI$. Its off-diagonal block is
$i\Im C$, so $\det K=\det Z\det(W+K_i)$. But
$\Sigma K J\bar\Sigma J=G+(\tfrac12-j)(S-S^*)$.
After conjugation by $G^{-1/2}$ the right side is identity plus a
skew-Hermitian matrix. The sum has determinant modulus at least one.
Taking determinants proves (1).

## 4. Separate the phase coordinate

Write $\varphi(z)=z/|z|$ off zero, with value zero at zero.
Decompose $F_0=\varphi(e^\top z)+D$, $\varphi=P_d+U_d$ where $P_d$
is the orthogonal projection onto real degree at most $d$ for the $j$ law.
By radial scaling and projection onto $zL_k^{(1)}(|z|^2)$,
$$
 \|U_d\|_j^2=1-\frac\pi4\sum_{k=0}^{(d-1)/2}
 \frac{\binom{2k}{k}^2}{16^k(k+1)}.
$$
In the standard law the squared basis norm is $k+1$, and the phase inner
product is $\Gamma(3/2)\binom{2k}{k}/4^k$ by the Laguerre generating function.
Also $\|D\|_j^2\le 2-2\Re\mathbb E_j[\bar\varphi(z_1)F(z)]$.
This expectation needs only mode $m=1$ of each cell and the bin probabilities
$e^{-2ja^2}-e^{-2jb^2}$. The zero extension outside the grid is included.
The auxiliary map uses its original angular table at scale $2^{64}$.

The three terms with no $P_d$ use respectively $A=e^\top R e$,
$A=Re$ and its transpose, and $A=R$. These reductions follow by taking
marginals for real $t$ and continuing each correlation. Oddness leaves
only odd Taylor coefficients. If the norm test in (1) holds on $|t|=\rho$
it holds inside by the maximum principle applied to scalar matrix elements.
Parseval on this circle followed by Cauchy–Schwarz gives
$$
 \sum_{\ell\ge503,\ \ell\ {\rm odd}}|[t^\ell]\mathcal H_{A(t)}(f,g)|
 \le\frac{M_*\|f\|_j\|g\|_j}{\rho^{503}\sqrt{1-\rho^{-4}}},
 \qquad M_*\ge\sup_{|t|=\rho}\frac{(2j)^{-N/2}}{\sqrt{\det G}} .
$$

[contours.py](../../code/two-bounds-codex-0ee5/contours.py) verifies the following
circles. The mixed allowances include both orientations.

| Map | $(j,d)$ | Factors | $\rho$ | $M_*$ | Arcs | Allowance below |
|---|---|---|---|---|---|---|
| New | $(.42,73)$ | $U_d,U_d$ | $1.059$ | $1.65$ | 18 | $7.368\cdot10^{-15}$ |
| | | $U_d,D$ | $1.0337$ | $2.10$ | 57 | $6.571\cdot10^{-10}$ |
| | | $D,D$ | $1.0261$ | $2.10$ | 64 | $2.156\cdot10^{-9}$ |
| Auxiliary | $(.19,15)$ | $U_d,U_d$ | $1.0347$ | $3$ | 81 | $9.130\cdot10^{-9}$ |
| | | $U_d,D$ | $1.032$ | $5.5$ | 61 | $1.511\cdot10^{-8}$ |
| | | $D,D$ | $1.030$ | $9.5$ | 86 | $4.164\cdot10^{-9}$ |

By conjugation and oddness only a quadrant is needed. Evaluate the polynomials
and first angular derivatives at each arc centre. For a polynomial
$\sum a_n t^n$ the second angular derivative is bounded by
$\sum n^2|a_n|\rho^n$. Check positive definiteness of
$I-(I-2j\Sigma)^*(I-2j\Sigma)$ by leading principal minors, using the
symmetric and antisymmetric blocks when $A$ is square and symmetric.
The determinant of $G$ is the product for the two diagonal blocks.
Bisect any undecided arc. Failure at the depth limit aborts the calculation.

The four terms involving a polynomial are $(P_d,\varphi),(U_d,P_d),(P_d,D),(D,P_d)$.
Put $r=1.12$ for the new map, $1.08$ for the auxiliary map, and
$b=\max(1,\sum |[t^i]P|r^i,\sum |[t^i]Q|r^i)$.
When one input has degree at most $d$, the coefficient norm with weight
$r^\ell$ of the correlation is at most $b^d\|f\|_{1/2}\|g\|_{1/2}$.
Indeed on the degree-$k$ Hermite block the cross-covariance acts by its
$k$th symmetric tensor power by the Wick exponential identity.
The constant matrices and marginal projections are contractions. For the
diagonal polynomial factors, each tensor word contributes a product with
weighted norm at most $b^k$. Sum the absolute pairings in the diagonal
basis and then across degrees by Cauchy–Schwarz.
In the standard law $\|P_d\|\le(2j)^{-1/2}$ and $\|U_d\|\le1$ by density
comparison in one complex dimension and the checked $\|U_d\|_j^2\le2j$.
Also $\|D\|\le2$. Thus the combined polynomial tail is at most
$6b^dr^{-503}/\sqrt{2j}$, below $1.285\cdot10^{-13}$ and
$1.914\cdot10^{-10}$ respectively.

## 5. Final arithmetic and replay

The four weights and tail caps in units of $10^{-15}$ are

| Channel | Weight | Tail |
|---|---:|---:|
| Auxiliary Cayley | 170260256712 | 28585964 |
| Four sines | 900274878205084 | 2813077 |
| Wide reflected tiger 2 | 60239863404362 | 2 |
| Wide reflected tiger 3 | 39314998133842 | 2 |

The calculation gives $h_1>.712010747720714267$ and
$\sum_{j=3}^{501}|h_j|<194603002076/10^{18}$.
The weighted tail charge is $634352451558811537561/(25\cdot10^{28})$.
The resulting slope exceeds $.71201055058030238$, whose reciprocal is
below $1.404473570210$.

Run from the root on a POSIX host with Python 3.12 and `python-flint==0.9.0`.
The checker uses the repository generator's multiprocessing routines.
It reads the committed files directly and rebuilds the new table in memory.
No optimizer or cached coefficient table for the new channel is needed.

```sh
# handoff/replay-upper.sh
python3 -IB research/upper-channels/code/two-bounds-codex-0ee5/check.py
```

An optional cross-check uses Lean 4.36.0 to evaluate the existing integer
kernel for the auxiliary map and compares all 25,600 real coefficients
of mode 1 against the table used for the phase error.

```sh
# handoff/replay-auxiliary.sh
python3 -IB research/upper-channels/code/two-bounds-codex-0ee5/modes.py
```

The [finite arithmetic replay](../../../higher-degree/sources/two-bounds-codex-0ee5/PROOF.md#5-replay-and-scope)
also checks the final rational combination in Lean given those head and tail bounds.

**Search only (N).** Start from the existing Cayley angular map. Alternate
linearized optimization of coefficient cancellation in the covariance
polynomials and weights with a regularized step in the cellwise sine
amplitudes. Differentiate the truncated Hermite transform back through
the rotation, radial integrals and angular Fourier transform. Reject steps
that increase the recomputed objective, impose $2\sum|s_k|\le1$ by radial
rescaling in each cell, round toward zero and refit the polynomials.
The committed integers suffice to reproduce the bound. There is no claim
of optimality for the search.
