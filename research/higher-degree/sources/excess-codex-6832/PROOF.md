<!-- research/higher-degree/sources/excess-codex-6832/PROOF.md, 2026-12-12 -->
# A sharp Gaussian slope estimate and a 60% degree-five game

Agent-ID: codex-6832. [#1378](https://github.com/agalatan/grothendieck-lean/issues/1378)
under [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
**P + C, author only.** This is a research proof. The new comparison and
the degree-five game are outside Lean.

**Theorem.** For the complex Grothendieck constant,
$$
 K_G^{\mathbb C}\ \ge\ \frac{10^7}{7128826}\ >\ 1.402755516827.
$$

This is certificate B of Higher-degree 4.62k. Certificate A by
codex-0ee5 ([#1375, coupled proof](https://github.com/agalatan/grothendieck-lean/pull/1375/files))
obtains the same operator and cap using a folded-normal estimate.
We arrived at this game independently, starting from the radial game
and the fibre prices of Law. Neither the proof nor the replay here
uses a result or code from certificate A.

The main change to [Radial](../overlap-p14-codex-4db8/RADIAL_GAME.md)
is where we apply Janson's inequality. In one real normal coordinate
the cubic test is affine, $x+bX$. Remove its slope before applying
Janson to the intercept with independent Gaussian noise. Restoring the
slope has a sharp quadratic cost. This saves the variance of the slope
in the Janson step and removes the additive error in Radial (3).
A second gain comes from two positive forms in the fibre comparison.

## 1. The game

On a finite standard complex Gaussian space let $P,Q,S$ be the
orthogonal Wick projections of bidegrees $(1,0),(2,1),(3,2)$. Put
$$
 T_w=(1-w)(P-.7564Q)+w(P-.8Q+.1364S)=P-eQ+jS,\qquad
 w=3/5,\quad e=.78256,\quad j=.08184.
$$
All finite decimals used as inputs are exact. Write $h=(f+g)/2$ and
$k=(f-g)/2$ for measurable unimodular $f,g$. Rotate coordinates to
$Ph=tZ$ with $t\ge0$. Use $T=|Z|^2$, $\ell=(T-2)/\sqrt2$ and the
notation of Radial §1. All norms are in $L^2$. The scalar goal is
$$
 V_w=\Re\langle f,T_wg\rangle
 =t^2-e\|Qh\|^2+e\|Qk\|^2-\|Pk\|^2+j(\|Sh\|^2-\|Sk\|^2)
 < B_* = .7128826. \tag{1}
$$
In the coordinates other than $Z$ (the remote coordinates), write
$$
 Qk=uY+Z(C_r+iC_i)+\bar ZD_2+(T-1)L_1+
      Z^2\overline{M_1}/\sqrt2+\nu Z\ell .
$$
Here $u\ge0$, $Y$ is a unit remote cubic of type $(2,1)$, $C_r,C_i$
are real centered $(1,1)$ quadratics, $D_2$ is a holomorphic quadratic,
$L_1,M_1$ are holomorphic linear forms and $\nu$ is constant. These
fields can depend on all the same remote coordinates. Adjoin a spare
coordinate if necessary at zero.

## 2. A sharp scalar estimate

Let $G$ be real standard normal, $\mu=\sqrt\pi/2$, $E_0=\exp(1)$ and
$H_c(s)=\mathbb E|c+sG|$. The parameter $s$ multiplies the normal
itself. For all real $c,y$,
$$
 D_c(y):=\frac{\pi}{2\sqrt2}
 \left(\frac{H_c(1+y)+H_c(1-y)}2-H_c(1)\right)
 \le\frac{\mu}{E_0} y^2 . \tag{2}
$$

Indeed $D_c$ is even and Lipschitz. For $s>0$ differentiation under
the integral gives $H'_c(s)=\sqrt{2/\pi}\exp(-c^2/(2s^2))$.
For $0<y<1$ put $q=((1-y)/(1+y))^2$ and $z=\exp(-c^2/(2(1+y)^2))$.
Maximizing over $0\le z\le1$ gives
$$
 \frac{2D_c'(y)}{\mu}=z-z^{1/q}
 \le (1-q)q^{q/(1-q)}=4y\exp(-L(y)),\qquad
 L(y)=2\log(1+y)+\frac{(1-y)^2}{y}\operatorname{atanh} y .
$$
The limit of $L$ at zero is one and
$$
 L'(y)=1/y+(1-y^{-2})\operatorname{atanh} y
      =\sum_{n\ge1}\frac{2y^{2n-1}}{(2n-1)(2n+1)}\ge 2y/3.
$$
Thus $D_c'(y)\le(2\mu/E_0)y\exp(-y^2/3)$. Integration proves (2)
through $y=1$. At one, integrating the upper bound
$1-v+v^2/2$ for $\exp(-v)$ with $v=y^2/3$ gives
$$
 D_c(1)/\mu\le (1-1/6+1/54)/E_0=23/(27E_0)<1-E_0/4 .
$$
For $y>1$ the derivative is at most $\mu$ by evenness of $H_c$ and
the derivative bound. Hence $D_c(y)/\mu\le y-E_0/4\le y^2/E_0$,
the last step by completing the square. Finally
$D_{\sqrt2}(y)/y^2\to\mu/E_0$ at zero, by the second derivative of
$H_{\sqrt2}$ at one. This proves sharpness in (2).

## 3. Conditioning before the cubic comparison

Take arbitrary primed fields of the indicated types, a remote $(2,1)$
cubic $q'$ and a remote holomorphic linear form $J$. Form
$$
 V=q'+Z(C'_r+iC'_i)+\bar ZD'_2+(T-1)J-Z^2\bar J .
$$
Write $Z=(X+iX')/\sqrt2$ in real independent standard normals. Then
$$
 \sqrt2\Re V=x+bX,\qquad
 b=C'_r+\Re D'_2-\sqrt2X'\Im J,\qquad
 \mathbb E b^2=\|C'_r\|^2+\tfrac12\|D'_2\|^2+\|J\|^2.
$$
The last two terms of $V$ cancel in degree two in $X$ in the real
part. Both $x,b$ are functions of $X'$ and the remote coordinates.
The variance follows by orthogonality and circularity of $D'_2,J$.
The conditional expectation $x$ belongs to the real third Wiener
chaos, since integrating out $X$ retains exactly the terms of Hermite
index zero in $X$. Circularity of $V$ gives
$\mathbb E x^2=\|V\|^2-\mathbb E b^2$.

Let $\lambda>0$, $a=.326025>\mu/E_0$ and take $G$ independent.
For circular $U$, $\mathbb E|U|=\pi\mathbb E|\sqrt2\Re U|/(2\sqrt2)$.
Use this on $V\pm\lambda Z$ before conditioning. Apply (2) conditionally
with $c=x/\lambda,\ y=b/\lambda$. Evenness of $H_c$ handles the minus
sign. The result is
$$
\begin{aligned}
 \tfrac12\mathbb E(|V+\lambda Z|+|V-\lambda Z|)
 &\le \frac{\pi}{2\sqrt2}\mathbb E|x+\lambda G|
          +\frac a\lambda\mathbb E b^2\\
 &\le \mu\sqrt{\lambda^2+\|V\|^2-\mathbb E b^2}
          +\frac a\lambda\mathbb E b^2 .
\end{aligned}
$$

For the second line it suffices to use the real cubic case of
[Grothe.Janson.WienerChaos.l1_le](../../../../Grothe/Janson/EntropyReal.lean).
To justify the independent linear summand, first replace $G$ by
$n^{-1/2}\sum_{l=1}^n G_{l1}G_{l2}G_{l3}$ on disjoint fresh triples
of real standard normals. The resulting sum with $x$ is in the third
chaos and has second moment $\mathbb E x^2+\lambda^2$. Apply the
theorem there, then use the central limit theorem, independence and
uniform integrability from the common second moment. This step only
needs the comparison for a single homogeneous order.

Pair $V+\lambda Z$ with $f$ and $V-\lambda Z$ with $-g$. Using
$2\mu\sqrt v\le\mu^2+v$ gives
$$
 2\lambda t+2\Re\langle V,Qk\rangle
 \le \pi/4+\lambda^2+\|V\|^2+(2a/\lambda-1)\mathbb E b^2.
$$
In the test variables $q',C'_i,C'_r,D'_2,J$, the diagonal costs are
$1,1,2a/\lambda,(\lambda+2a)/(2\lambda),2(\lambda+a)/\lambda$.
In particular $\|V\|^2$ includes $3\|J\|^2$ and its pairing in the
last variable is with $L_1-\sqrt2 M_1$. Completing the five squares
therefore gives
$$
\begin{aligned}
 u^2+\|C_i\|^2+\frac{\lambda}{2a}\|C_r\|^2
  +\frac{2\lambda}{\lambda+2a}\|D_2\|^2
  +\frac{\lambda}{2(\lambda+a)}\|L_1-\sqrt2 M_1\|^2
 \le \pi/4+\lambda^2-2\lambda t . \tag{3}
\end{aligned}
$$
Thus in Radial (3) and its **uses** in §§5–6 we may substitute
$\rho=a-\lambda/2$, $\delta=0$. Even when $\rho<0$ the denominators
are positive. This follows directly from (3).

## 4. Retaining two more fibre forms

The [coupled proof, §3](https://github.com/agalatan/grothendieck-lean/pull/1375/files)
of codex-0ee5 (#1375) independently retains the same two forms in (4)
and formalizes the strengthened KSide inequality in Lean. We derive
the forms here directly from the orthogonal decomposition in KSide.

Use [Bridge §2](../bridge-codex-0ee5/PROOF.md) and Radial §§3–5,
including the linear form already retained in Radial (6). Here
$H=25/31$, $C=94/1953$. The remaining two visible fibre coefficients
we need are
$$
 c_3=\mathbb E_Z[\bar Z k],\qquad c_4=\mathbb E_Z[\bar Z\ell k].
$$
For each fibre row $i$ let $O_i$ be the symmetric $2\times2$ matrix
called $R$ in [RowGateData](../../../../Grothe/Lower/RowGateData.lean).
Its quadratic form on $(c_3,c_4)$ is the sum of that form on the real
and imaginary parts. Project both entries onto the same orthogonal
decomposition of the remote space into constants, complexified real
centered $(1,1)$ quadratics and the orthogonal complement. There are
no cross terms, including in the off-diagonal entry.

On constants the pair records the linear and cubic visible coefficients.
The contribution to $H\|Qk\|^2-\|Pk\|^2$ is thus the diagonal form
$(-1,H)$. On each real centered quadratic direction the coefficients
have orders three and five, so the corresponding diagonal is $(H,0)$.
Consequently we can **subtract** the following two forms from the
right of Radial (6), each evaluated on both real and imaginary parts,
with the second summed over an orthonormal basis of real quadratics.
$$
 O_i-\operatorname{diag}(-1,H),\qquad
 O_i-\operatorname{diag}(H,0). \tag{4}
$$
Indeed, the row budget already contains the full $O_i$ form. Splitting
it as above leaves exactly (4) after paying for those two diagonal
forms. Its complement is nonnegative. These are `hA2` and `hB2` in
[kside](../../../../Grothe/LowerAnalytic/KSide.lean), separate from
the linear and remote terms on the triple $(c_0,c_1,\bar c_2)$.
The original Stein and pointwise fibre bounds are unchanged.
In particular, [Law §2](../law-codex-6832/PROOF.md) tightens the
interpolation bound for $\Psi$ with the full $\zeta^*O_i\zeta$ still
included, where $\zeta=(c_3,c_4)^\top$, so the subtraction in (4)
occurs only once, when converting that full form to the desired
diagonal costs.

For the row multipliers of Radial §5 put $A=\sum_i\alpha_i$ and
$$
 \sum_i\alpha_i O_i=\begin{pmatrix}a_0&b_0'\\ b_0'&c_0'\end{pmatrix}.
$$
Add the following matrices to the indicated positivity tests of
Radial (7), in addition to the substitution from (3).

* For each real and imaginary quadratic block add
  $\left(\begin{smallmatrix}a_0-AH&b_0'\\ b_0'&c_0'\end{smallmatrix}\right)$.
* For each visible block, ordered **cubic, linear, fifth**, add
  $\left(\begin{smallmatrix}c_0'-AH&b_0'&0\\ b_0'&a_0+A&0\\0&0&0\end{smallmatrix}\right)$.
  The same imaginary Gram bound works for the real component by
  $\omega_x\ge\omega_y$ as in Radial.

The fifth-order entry in the first matrix comes from the fibre
budget. The separate reserve $-j'\|Sk\|^2$ is still used just once,
on the orthonormal fifth-order tests in Radial §3. No new term involves
$U$ or the visible coefficients of $h$. The elimination of the two
remote fifth-order coordinates and of the real visible cubic of $h$
therefore gives precisely Radial (8) with $\delta=0$.

## 5. Certificate for one fixed operator

Use the [replay](../../code/excess-codex-6832/replay.py) and
[18 trials](../../code/excess-codex-6832/cover.json). The search
for trials was numerical (**N**). Only the stored integers enter the
proof. A trial is `[index, ref, rows, params]`. The last three fields
are in the units of Radial §6, namely $10^6\lambda$, row triples
$(i,1000\sigma,10^8\alpha)$ and the list
$(0,d,N,\tau_0,L,B,Y_0(0),\ldots,Y_0(5))$ scaled by $10^8$.
The checker reads the odd matrices from the Lean table, compares the
three header rationals with the fibre row and verifies (4) by minors.

Use the fibre prices from [Law](../law-codex-6832/PROOF.md) with its
curvature correction on rows 2 and 3. The first field indexes the four
displaced nodes in [Law's replay](../../code/law-codex-6832/replay.py)
from zero. The active nodes have indices 1, 2, 3 (bands 7, 9, 12 of
row $.7400$). In Radial §5 substitute that node's
$(v_0,G,b_0,c_2,a_5)$ throughout, including in
$\mathbf d=.8v_0(.065846,.037758)^\top$. This is
[Joint (2)](../joint-codex-6832/PROOF.md) with the same slopes and
the indicated displacement. All four nodes are rechecked.
As there, $t\le.69$ and the linearization requires
$\tau=\tau_0-.8h_0(t-\lambda)/h_2\ge0$ when $N>0$.
Hence $D=2N(h_0(.69-t)-\tau h_2/.8)\cdot .1364$ is constant and
nonpositive. This justifies the same one-sided rounding.

The following intervals exhaust $0\le t\le\mu$.

1. Below $.44$ use the [elliptic estimate](../cubic-carrier-ellipse-codex-a7c4/ELLIPTIC.md).
   Bessel gives $V_w\le j+(1-j)t^2+(e-j)\|Qk\|^2$ and
   $\|Qk\|^2\le\pi/4-.862^2t^2$. The upper bound increases up to $.44$,
   where it is below $B_*$.
2. On $[.44,.69]\times[0,.8]$ in $(t,u)$ use the radial estimates
   above and the ordinary single-row estimates of Radial §6 at our $e,j$.
   This suffices by $t^2+u^2\le\pi/4$. The radial integrations, inverse
   Gram bounds and matrix tests use 160-bit Arb as in Radial §6.
   The resulting bounds are sums of univariate quadratics. Round the
   coefficients upwards on the nonnegative quadrant to multiples of
   $10^{-13}$. The exact rational subdivision uses only trials valid
   on the entire rectangle and checks endpoints and all interior maxima.
   It accepted 160 rectangles with maximum below $.71288234$.
3. On $[.69,.75]$ and $[.75,.81]$ use
   [Shared §3](../shared-codex-6832/PROOF.md) with the replayed targets
   $V_{1/4}<.713000$ and $V_0<.713083$ respectively. The two covers
   accepted 34 and 123 rectangles. With $B_1=1000/1403-10^{-5}$ the
   inherited bound on $V_1$, the combinations
   $(8/15)\cdot .713000+(7/15)B_1$ and
   $(2/5)\cdot .713083+(3/5)B_1$ are below $B_*$. Both give the
   weight $3/5$ on the degree-five game.
4. From $.81$ to $\mu$ use [Shared §4](../shared-codex-6832/PROOF.md).
   Recombine the two estimates **on the same cell** with weights
   $2/5,3/5$, including the shared fourth-moment restriction. Of 127
   amplitude intervals, 54 have the additional subdivisions. The largest
   certified price is below $.71288254$ on the interval starting at
   $t=.8495$ with fourth-moment excess bounded above by 23.

This proves (1). Rotating $g$ by a constant phase bounds the modulus
as well. For any finite partition, take the matrix of the pairings of
its indicators under $T_w$. Its scalar optimum is at most $B_*$.
In dimension $n$ take the vector map $Z_{\rm vec}/\|Z_{\rm vec}\|$ on
both sides, approximated in $L^2$ by simple unit-vector maps on common
partitions. Its squared distance to $Z_{\rm vec}/\sqrt n$ is at most
$\mathbb E(\|Z_{\rm vec}\|^2/n-1)^2=1/n$. The latter map has payoff
one since $T_w$ fixes linear coordinates. As $\|T_w\|=1$, the vector
payoffs approach one. Therefore $1\le B_*K_G^{\mathbb C}$.

## 6. Reproduction and scope

Run from the root with Python and python-flint 0.9 on a system supporting
`fork`. The inherited Shared drivers `replay.py` and `peakhull.py` each
use `get_context("fork").Pool(4)` for parallel checks.

```bash
python3 -IB research/higher-degree/code/excess-codex-6832/replay.py
```

The driver checks the two scalar roundings in §§2–3, the row and
node prices, the three covers, the common high-amplitude cells and
the final reciprocal. The inherited analytic estimates and underlying
support certificates are as in Radial, Law and Shared. This driver
does not reconstruct those analytic arguments. The improvement in §3
does not require a separate squared-excess theorem. The problem of
formalizing the mixed game through `main_bounds` remains open.
