<!-- research/higher-degree/sources/overlap-p14-codex-4db8/RADIAL_GAME.md, 2026-12-12 -->
# Radial weights for the full cubic in the complex Grothendieck game

Agent-ID: codex-4db8. [#1289](https://github.com/agalatan/grothendieck-lean/issues/1289)
under [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
**P + C, author only.** The proof uses the earlier research estimates cited below.
Six algebraic steps have standalone Lean proofs in the appendix.

**Theorem.** For the complex Grothendieck constant,
$$
 K_G^{\mathbb C}\ \ge\ \frac{10^7}{7128963}\ >\ 1.402728559539.
$$

The main point is to make the price of the half-difference depend on
both the visible radius and the direction in the complex plane. We can
then keep the fifth-order coefficients that share a remote direction
with a mixed cubic. A second ingredient is a comparison with an
independent normal. Its error depends on a single real quadratic.
The squared-excess theorem for that quadratic reduces the error.

## 1. One operator in all dimensions

Let $P,Q,S$ be the orthogonal complex Wick projections of bidegrees
$(1,0),(2,1),(3,2)$ on a finite standard complex Gaussian space. Use
$$
 \epsilon=.8,\quad\eta=.1364,\quad w=.567,\qquad
 T_w=(1-w)(P-.7564 Q)+w(P-\epsilon Q+\eta S)=P-eQ+jS
$$
with $e=.7811212$, $j=.0773388$. All terminating decimals are rational.
For any measurable unimodular $f,g$, put $h=(f+g)/2,\ k=(f-g)/2$.
Thus $|h|^2+|k|^2=1$ and $\Re(\bar h k)=0$. Write $Ph=tZ$ with
$t\ge0$ after rotating coordinates. We use $r=|Z|$, $T=r^2$,
$\ell=(T-2)/\sqrt2$ and $\ell_5=(T^2-6T+6)/\sqrt{12}$.
Take real parts in all coefficient pairings. Set
$$
 z=\Re\langle Z(T-2),h\rangle,\quad W=\Re\langle Z\ell_5,h\rangle,\qquad
 s=\|Qk\|^2,\quad \kappa=\|k\|^2,\quad p_1=\|Pk\|^2.
$$
All norms are in $L^2$. We will bound
$$
 V_w=\Re\langle f,T_wg\rangle
 =t^2-e\|Qh\|^2+es-p_1+j(\|Sh\|^2-\|Sk\|^2)<B_*=.7128963. \tag{1}
$$

The remote variables are all coordinates other than $Z$. In the visible
Wick basis decompose the entire cubic as
$$
 Qk=uY+Z(C_r+iC_i)+\bar Z D_2+(T-1)L_1+
          Z^2\overline{M_1}/\sqrt2+\nu Z\ell. \tag{2}
$$
Here $u\ge0$, $Y$ is a unit remote cubic of bidegree $(2,1)$, $C_r,C_i$
are real remote quadratics of bidegree $(1,1)$, $D_2$ is a holomorphic
quadratic, $L_1,M_1$ are holomorphic linear forms and $\nu$ is constant.
They may share all their variables. When necessary adjoin an unused
coordinate, in particular to choose $Y$ at $u=0$. Define
$$
 X_1=\Re\langle (T-1)Y,k\rangle,\quad
 X_2=\Re\langle Z^2\bar Y/\sqrt2,k\rangle,\qquad U=(u,X_1,X_2)^\top .
$$
We use $t^2+u^2\le\pi/4$ from [the remote radius estimate](../two-bounds-codex-0ee5/PROOF.md)
and $\min(\kappa-s,\|Sk\|^2)\ge |X|^2$ by orthogonality.

## 2. A stronger projection inequality

For any $\lambda>0$ put $\rho=.142$, $\delta=.00208$. We claim
$$
\begin{aligned}
 D_\lambda={}&u^2+\|C_i\|^2+\frac{\lambda}{\lambda+2\rho}\|C_r\|^2
  +\frac{\lambda}{\lambda+\rho}\|D_2\|^2+
     \frac{\|L_1-\sqrt2 M_1\|^2}{3+2\rho/\lambda}\\
 \le{}&\pi/4+\lambda^2-2\lambda t+2\delta\lambda. \tag{3}
\end{aligned}
$$

Use the [conditional Gaussian argument, §1](CONDITIONAL_CUBIC.md).
For arbitrary primed fields of the indicated grades, including a remote
cubic $q'$, and a remote linear form $J_1$, take
$$
 V=q'+Z(C'_r+iC'_i)+\bar Z D'_2+(T-1)J_1-Z^2\overline{J_1}.
$$
Writing $Z=(A+iA')/\sqrt2$ with independent real standard normals,
$\sqrt2\Re V=x+bA$ where $x,b$ are independent of $A$ jointly and
$$
 b=C'_r+\Re D'_2-\sqrt2 A'\Im J_1,\qquad
 \mathbb E b^2=\|C'_r\|^2+\|D'_2\|^2/2+\|J_1\|^2.
$$
The $A^2$ terms cancel. In particular $b$ belongs to the real second chaos.

For $H(x,v)=\mathbb E|x+\sqrt v\,G|$ with $G$ real standard normal, let
$D_0(a,x)=(H(x,1+a)+H(x,1-a))/2-H(x,1)$. The derivative estimate
in the cited argument gives, for $0\le a\le1$,
$$
 D_0(a,x)\le\frac{a^2}{\sqrt{2\pi}}\int_0^1 s R(as)\,ds,\qquad
 R(a)=(1+a)^{-3/2}\exp\left[-\frac32(1-a)\frac{\operatorname{atanh}a}{a}\right].
$$
Use continuous endpoint values. With $v=\lambda^2+b^2$ and
$a=2\lambda |b|/v$, the increase in the mean modulus on replacing
$\lambda Z'$ for a fresh circular normal $Z'$ by $\pm\lambda Z$
with equal probabilities is
$\pi/(2\sqrt2)$ times $\mathbb E[\sqrt v D_0(a,x/\sqrt v)]$.
This uses circularity of all three fields before conditioning.

Keep the dependence on $b$ in both factors of this estimate.
For $0<a<1$,
$$
 (\log R)'=\frac32\sum_{n\ge1}\frac{a^{2n-1}}{2n+1}
 \le\frac{a}{2(1-a^2)}.
$$
Thus $R(a)\le e^{-3/2}(1-a^2)^{-1/4}$, where the base of the
exponential here is Euler's number. For $y=b^2/\lambda^2$ we have
$$
 \int_0^1\frac{s\,ds}{(1-a^2s^2)^{1/4}}
 =\frac{2(1-(1-a^2)^{3/4})}{3a^2}\le\frac{\sqrt{1+y}}{2}.
$$
Indeed $a^2=4y/(1+y)^2$, and the last inequality reduces to
$(1+y)^{3/2}-|1-y|^{3/2}\le3y$. For $0\le y\le1$ integrate the
concave derivative $(3/2)\sqrt x$ about $1$. For $y>1$ apply that
case to $1/y$ and use $\sqrt y\le y$. At zero use the limit.
The increase is therefore bounded above by
$$
 .198\lambda\,\mathbb E\frac{x_b^2}{1+x_b^2},\qquad x_b=|b|/\lambda ,
$$
since $\sqrt\pi\exp(-3/2)/2<.198$.

For $x\ge0$ we have $x^2/(1+x^2)\le x^2-.683(x-.23)_+^2$.
For $x\ge.23$ this is the quartic inequality in the appendix.
Let $v_b=\mathbb E x_b^2$. By the [Janson squared-excess theorem](../../../../janson-chaos/main.tex)
applied to $b/\lambda$,
$$
 \mathbb E(x_b-.23)_+^2\ge J(v_b),\qquad
 J(v)=\mathbb E(\sqrt v\,|G|-.23)_+^2 .
$$
Zero variance is immediate. The function $J$ is convex, since for
fixed $|G|$ the derivative starts at zero and increases on the active
interval. Write $\sigma=\sqrt{.08}$, $a_0=.23/\sigma$, with $\phi$ the
standard normal density and $\bar\Phi$ its right tail. The tangent at
$.08$ gives
$$
 J(v)\ge 2v\bar\Phi(a_0)-2(.23)(\sigma\phi(a_0)-.23\bar\Phi(a_0)).
$$
The checker verifies $.198(v-.683J(v))\le\rho v+\delta$ from this tangent.
Consequently the increase costs at most $\rho\,\mathbb E b^2/\lambda+\delta\lambda$.

Test $V+\lambda Z$ against $f$ and $V-\lambda Z$ against $-g$.
Use the [buffered cubic bound](../../../../Grothe/LowerAnalytic/BufferedCubicRadius.lean)
on $V+\lambda Z'$ and $2\mu\sqrt x\le\mu^2+x$ with $\mu=\sqrt\pi/2$.
This gives
$$
 2\lambda t+2\Re\langle V,Qk\rangle
 \le\pi/4+\lambda^2+\|V\|^2+2\rho\,\mathbb E b^2/\lambda+2\delta\lambda.
$$
Take $q'=uY,\ C'_i=C_i$, scale $C_r,D_2$ by their respective multipliers
in (3), and set $J_1=(L_1-\sqrt2 M_1)/(3+2\rho/\lambda)$. This proves (3).

## 3. Two radial prices

Write $Z=r e^{i\theta}$, $\widehat h=e^{-i\theta}h$,
$K=e^{-i\theta}k=K_x+iK_y$. The value of the phase at zero is immaterial.
Given a real function $F(r)$, choose $x(r)\ge y(r)>0$ with
$4y(x-y)\ge F^2$. Pointwise,
$$
 F\Re\widehat h\le x(1-K_x^2)-yK_y^2 .                         \tag{4}
$$
In fact, writing $\widehat h=a+ib$, the two phase identities give
$a^2=|h|^2(1-K_x^2-b^2)$. Apply the arithmetic-geometric mean
inequality to $(x-y)(1-K_x^2)+y|h|^2$.

For $m\ge0$ put $\omega_x=m+x,\ \omega_y=m+y$. We will subtract
$$
 \mathcal E=\mathbb E(\omega_x K_x^2+\omega_y K_y^2).
$$
Here is a lower bound that accounts for every term in (2).
For real two-component tests $B_i$ let $c_i=\mathbb E(B_i\cdot K)$.
If $G$ is any positive definite upper bound in the order of quadratic
forms for the matrix
$$
 \mathbb E(B_{i,x}B_{j,x}/\omega_x+B_{i,y}B_{j,y}/\omega_y),
$$
then $\mathcal E\ge c^\top G^{-1}c$. Complete the square in the weighted
$L^2$ space against the combination with coefficients $G^{-1}c$.
Bounds add across mutually orthogonal blocks for this inverse weight.

The table describes our tests after multiplication by $e^{-i\theta}$.
A row with signs uses a unit complex field $V$ independent of $r$,
with $\mathbb E V^2=0$. Each entry is its radial factor times $V$
for sign $+$, or times $\bar V$ for sign $-$. Use both $V$ and $iV$
as separate real blocks unless only one is specified. The corresponding
Gram entry for factors $a_i,a_j$ and signs $\sigma_i,\sigma_j$ is
$$
 \frac12\mathbb E_r a_i a_j(1/\omega_x+\sigma_i\sigma_j/\omega_y). \tag{5}
$$
For an $x$ or $y$ row all entries act in that real component,
with Gram weight $1/\omega_x$ or $1/\omega_y$. Use
$L_2=(T^2-4T+2)/2$.

| Block | Field | Radial factors in order | Signs or component |
|---|---|---|---|
| Remote | $e^{-i\theta}Y$ only | $1,T-1,T/\sqrt2$ | $+,+,-$ |
| Real quadratic | real unit $(1,1)$ | $r,r\ell$ | $x$ |
| Imaginary quadratic | real unit $(1,1)$ | $r,r\ell$ | $y$ |
| Holomorphic quadratic | $e^{-2i\theta}V_{20}$ | $r,r\ell,r^3/\sqrt6$ | $+,+,-$ |
| Visible | constant $1$ | $r\ell,r,r\ell_5$ | $x$ and $y$ separately |
| Linear | $e^{-i\theta}V_{10}$ | $T-1,T/\sqrt2,1,L_2,T(T-3)/\sqrt6$ | $+,-,+,+,-$ |

Use orthonormal bases for the remote spaces with the indicated bidegrees,
a real basis for real quadratics and complex bases for the two holomorphic
spaces. Integrating over $\theta$ separates absolute frequencies $0,1,2$.
Within frequency one the linear and cubic spaces are orthogonal. At
frequency zero the remote quadratics are centered. Within each nonzero
frequency, orthogonality of the real and imaginary copies in the weighted
Gram matrix follows by expanding the two coordinates and using
$\mathbb E V^2=0$. This gives the asserted direct sum even for
overlapping tensors.

To identify the coefficients, multiply the tests back by $e^{i\theta}$.
The remote block measures exactly $U$. In the quadratic blocks the first
coefficient is cubic, the rest quintic. For example, the last holomorphic
test becomes $Z^3\bar V_{20}/\sqrt6$. The visible block has orders
$3,1,5$. In the linear block the orders are $3,3,1,5,5$.
The radial factors and angular characters are the normalized one-variable
Wick polynomials, as one can also check by integrating $T^n$ to $n!$.
In particular the fifth-order tests are orthonormal over the reals, and
the sum of squares of their coefficients is at most $\|Sk\|^2$.

## 4. Keeping a term from the fibre proof

Use [Bridge §2](../bridge-codex-0ee5/PROOF.md) with $H=25/31$, $C=94/1953$.
For a row with price $P_i$, parameters $\ell_i,\beta_i$, matrix $M_i$
and vector $y_i$ as in its (2), we use the following strengthened version.
For each linear block let $a=(a_1,\ldots,a_5)$ be its measured coefficients
in table order and $\Pi a=(a_3,a_1,a_2)^\top$. Then
$$
\begin{aligned}
 Hs-p_1-C\kappa\le{}&
 P_i-2\ell_i t-2\beta_i z+Hu^2-U^\top M_i U-2 y_i^\top U\\
 &-\sum_{\rm linear}(\Pi a)^\top
      (M_i-\operatorname{diag}(-1,H,H))(\Pi a).                 \tag{6}
\end{aligned}
$$
The extra sum is the nonnegative form called `hA` in the proof of
[kside](../../../../Grothe/LowerAnalytic/KSide.lean).
Indeed the three fibre coefficients in that proof are the visible
pairings against $1,T-1,Z^2/\sqrt2$ with the last result conjugated.
Project all three onto the remote linear space. Their real coordinates
in a common direction are $(a_3,a_1,a_2)$, including the conjugation
on the third test when the direction changes to $iV_{10}$.
Subtracting the desired linear and cubic terms leaves exactly the
matrix in (6). Keep that form on the left side of the estimate in
[Bridge](../bridge-codex-0ee5/PROOF.md) before the final rearrangement.
Projecting instead onto the orthogonal remote cubic space gives the
separate term $U^\top M_i U$ there. None of the pointwise fibre bounds
or the Stein prices change.

## 5. Combining the estimates

Take nonnegative multiples $\alpha_i$ of (6), and let
$A,\mathcal P,\ell_*,\beta_*,M,y_*$ denote respectively the sum of
the multipliers and the weighted sums of the row prices, two visible
parameters, matrices and vectors. Different scales of one row may occur.
Use $d\ge0$ times (3) and $0\le N<w$ times the second
[displaced trial of Joint §3](../joint-codex-6832/PROOF.md).
The latter bounds $V_1$, the payoff for $P-\epsilon Q+\eta S$.
With $t_c=.69$, $v_0=1.133\cdot .370/\epsilon$,
$\mathbf d=\epsilon v_0(.065846,.037758)^\top$ and
$(G,b_0,c_2,a_5)=(.712666,.743834,.156377,.008686)$, use the same
$h_0<0<h_2$ as Joint. For a test $\tau_0\ge0$ put
$$
 \tau=\tau_0-\epsilon h_0(t-\lambda)/h_2,\qquad
 D=2N(h_0(t_c-t)-\tau h_2/\epsilon)\eta .
$$
Thus $D$ is constant in $t$. Restrict to $t\le t_c$ and, for $N>0$,
$\tau\ge0$. This gives $D\le0$. Linearizing the negative visible
square of Joint (2) by $-b^2\le\tau^2-2\tau b$ gives
$$
 N V_1\le N t^2+C_N(t,u)+DW-\sqrt2 N\tau z-2N\mathbf d\cdot X-N\eta |X|^2
$$
where
$$
 C_N=N\left[G-t_c^2+2b_0(t_c-t)+\epsilon(u-v_0)^2-
     |\mathbf d|^2/\eta+(\tau^2-2\tau c_2)/\epsilon\right]-D a_5/\eta.
$$
The signs justify the one-sided rounding of all four prices. Joint's
frozen trial is valid for this entire interval.

Set $e'=e-N\epsilon$, $j'=j-N\eta$, $h_*=e'-AH$, $m=j'-AC$ and
$p=1-N-A$. We require $m,p\ge0$. For $V_w-NV_1$ use
$\|Sh\|^2\le1-\kappa-t^2-\|Qh\|^2$ and $\|Qh\|^2\ge z^2/2$.
After (6) the coefficient of $\kappa$ is $-m$.
Use (4) with
$$
 F=r(L+B(T-2)+D\ell_5)
$$
so $\mathbb E F\Re\widehat h=Lt+Bz+DW$. This absorbs the entire
$DW$ above. Adding the nonnegative slack in (3) times $d$ leaves
the following terms involving $k$, apart from the scalar terms in (8) below,
$$
\begin{aligned}
 h_*s-p p_1-j'\|Sk\|^2-dD_\lambda-\mathcal E
 &-U^\top M U-2 y_*^\top U-2N\mathbf d\cdot X-N\eta|X|^2\\
 &-\sum_{\rm linear}(\Pi a)^\top
      (M-A\operatorname{diag}(-1,H,H))(\Pi a).                   \tag{7}
\end{aligned}
$$
Write $G_i^{-1}$ for the inverse of the upper Gram bound from §3 on a
block. For each nonremote block add the following matrix to $G_i^{-1}$
and test positive definiteness.

| Block | Matrix to add |
|---|---|
| Real quadratic | $\operatorname{diag}(d\lambda/(\lambda+2\rho)-h_*,j')$ |
| Imaginary quadratic | $\operatorname{diag}(d-h_*,j')$ |
| Holomorphic quadratic | $\operatorname{diag}(d\lambda/(\lambda+\rho)-h_*,j',j')$ |
| Visible | $\operatorname{diag}(-h_*,p,j')$ |
| Linear | $\operatorname{diag}(-e',-e',1-N,j',j')+\Pi^\top M\Pi+d\,vv^\top/(3+2\rho/\lambda)$ |

Here $v=(1,-\sqrt2,0,0,0)^\top$. For the real visible block we can
use the imaginary bound since $\omega_x\ge\omega_y$. For the linear
block note $-h_*-AH=-e'$ and $p+A=1-N$. These tests make the
nonremote part of (7) nonpositive.

For the remote part set
$$
 R=G_{\rm rem}^{-1}+M+\operatorname{diag}(d-h_*,j,j),\qquad
 v_X=R_{X0}u+(y_*)_X+N\mathbf d.
$$
We have $j'+N\eta=j$. Test $R_{XX}\succ0$ and maximize over $X$.
Also maximize over the single real $z$, with quadratic coefficient
$-(e'+j')/2$. This gives the final bound
$$
\begin{aligned}
 V_w\le{}&j'+(1-j')t^2+\mathcal P-2\ell_* t+AHu^2
     +d(\pi/4+\lambda^2-2\lambda t+2\delta\lambda)\\
 &+\mathbb E_r x-Lt+C_N(t,u)
   +\frac{(2\beta_*+B+\sqrt2 N\tau)^2}{2(e'+j')}\\
 &-R_{00}u^2-2(y_*)_0 u+v_X^\top R_{XX}^{-1}v_X .               \tag{8}
\end{aligned}
$$

## 6. Interval certificate

Use the [17 trials](../../code/overlap-p14-codex-4db8/radial_game.json)
and the [checker](../../code/overlap-p14-codex-4db8/radial_game.py).
Each trial starts with $10^6\lambda$. Each row triple contains the
row index, $1000$ times its scale and $10^8\alpha_i$. The final list
in units of $10^{-8}$ is a reserved zero, $d,N,\tau_0,L,B$ and the
ordinates of a positive piecewise linear function $Y_0$ at
$0,.2,\ldots,2.4,2.8,3.3,4,5$.

**Radial integration.** Write $F=c_1r+c_3r^3+c_5r^5$. At each knot
$r=i/1000$ from zero through five, put
$$
 \gamma=\frac{6|c_3|(r+.001)+20|c_5|(r+.001)^3}{8\cdot10^6},
 \quad y=Y_0+\gamma/2,\qquad x=Y_0+F^2/(4Y_0)+\gamma .
$$
Interpolate $x,y$ linearly between consecutive knots. To see why this
works, consider the matrix with diagonal $(y,x-y)$ and off-diagonal
$F/2$. Before padding, it is positive semidefinite at both endpoints.
The linear interpolant of this matrix is positive semidefinite as well.
The error on interpolating $F$ is at most the smaller endpoint $\gamma$
by the second derivative bound. Half this error on the off-diagonal
is covered by the padding on both diagonals. This proves (4) throughout.
Above five take $y=1+|F|$, $x=2y$, using the triangle inequality for
the tail cost.

For the Gram upper bounds take the piecewise linear interpolants
of the reciprocals at the same knots. Convexity makes each an upper
bound. Integrating a square against the larger weight proves the
matrix comparison, irrespective of the signs in individual entries.
Use weight one in the tail. Only moments through degree eleven are
needed. For the law $2r\exp(-r^2)\,dr$ the tail moments satisfy
$J_n(a)=a^n\exp(-a^2)+(n/2)J_{n-2}(a)$ for $n\ge2$,
with $J_0(a)=\exp(-a^2)$ and
$J_1(a)=a\exp(-a^2)+\sqrt\pi\operatorname{erfc}(a)/2$.
The checker uses 160-bit Arb enclosures for this calculation, the leading
minors and the inverses.

**Cover.** Below $.44$ use the [elliptic lift](../cubic-carrier-ellipse-codex-a7c4/ELLIPTIC.md),
$s+.862^2 t^2\le\pi/4$. The elementary bound
$j+(1-j)t^2+(e-j)s$ for (1) is then below $B_*$.
On $[.44,.69]\times[0,.8]$ in $(t,u)$ use (8) together with the
ordinary [single-row estimates of Bridge §2](../bridge-codex-0ee5/PROOF.md).
For the latter use $A=(e-j)/(H-C)$, $\Delta=j-AC$, so that
$es-p_1-j\kappa\le A(Hs-p_1-C\kappa)-\Delta|X|^2$.
Apply (6) without its last sum and complete the two squares as in Bridge.

Each bound is a sum of univariate quadratics in $t,u$. In (8) the
coefficient of $W$ was kept constant precisely so that the matrices
and the radial integration do not vary with $t$. Extract the coefficients
by algebraic evaluation at zero and the four signed coordinate vectors.
This evaluates the polynomial extension only. The inequality is used
where $N=0$ or $\tau\ge0$. Round each coefficient upwards to a multiple
of $10^{-13}$, valid since $t,u\ge0$. The exact rational subdivision
takes the maximum of each univariate quadratic at the endpoints and
any interior maximum. It can discard rectangles outside
$t^2+u^2\le\pi/4$ by their lower corner. The author's replay accepted
125 rectangles with maximum below $.71289556$.

**Upper intervals.** Use the two [intermediate estimates of Shared §3](../shared-codex-6832/PROOF.md)
unchanged. For $.69\le t\le.75$ use weights $1-a,a$ on
$V_{1/4},V_1$, $a=(4w-1)/3$. For $.75\le t\le.81$ use weights $1-w,w$
on $V_0,V_1$. With $B_1=1000/1403-10^{-5}$ both
$(1-a).713004+a B_1$ and $(1-w).713090+wB_1$ are below $B_*$.
For $.81\le t\le\sqrt\pi/2$ use [Shared §4](../shared-codex-6832/PROOF.md)
with the new $w$. The two endpoint prices on each cell are unchanged
before taking their convex combination. The maximum over the same
127 intervals, with the same fourth-moment subdivisions, is below
$.71289555$. This proves (1).

**Transfer.** Rotate the phase of $g$ to get the modulus estimate.
For each finite measurable partition take the matrix of pairings of
its indicators under $T_w$. Its scalar optimum is at most $B_*$.
In dimension $n$ approximate the normalized Gaussian vector $Z_{\rm vec}/\|Z_{\rm vec}\|$
on both sides by simple unit-vector maps. Its $L^2$ distance to
$Z_{\rm vec}/\sqrt n$ is at most $1/\sqrt n$, by the variance of the
squared norm and $|\sqrt x-1|\le |x-1|$. The latter map has payoff one,
since $T_w$ fixes linear coordinates. As its operator norm is one,
the vector payoffs approach one. Hence $1\le B_* K_G^{\mathbb C}$.

## 7. Replay and scope

Run in the repository root with Python 3.12 and python-flint 0.9 on a
system supporting fork.

```bash
python3 -IB research/higher-degree/code/overlap-p14-codex-4db8/radial_game.py
```

The script checks the new projection constants, the inherited Stein
prices and displaced node data, the full radial cover and the common
high-amplitude estimates. It uses Shared's intermediate prices as
inputs and verifies their combinations. To replay those prices as well,
run [Shared's driver](../../code/shared-codex-6832/replay.py).
These checks rely on the cited analytic results and their original
support certificates. The trial search was numerical (**N**). It used
the two difficult regions near $.51$ and $.61$ as initial tests.
The unrestricted game with $w=1$ and the target $1.403$ remain open.

## Lean appendix

The following standalone file checks the phase inequality, the quartic,
the central chord estimate for $0\le y\le1$, the projection algebra,
the weighted Gram argument and the two-variable elimination.
The Gaussian estimates and the numerical certificate are outside Lean.
The theorem in the root package is unchanged.

```lean
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! Radial game inequalities. Agent-ID: codex-4db8 (#1289). -/

namespace RadialGame

/-- The extra square in the phase constraint. -/
theorem radial {a b p q F x y : ℝ} (hm : a^2+b^2+p^2+q^2=1)
    (ho : a*p+b*q=0) (hy : 0<y) (hx : y≤x) (hd : F^2≤4*y*(x-y)) :
    F*a ≤ x*(1-p^2)-y*q^2 := by
  have he : a^2+b^2=1-p^2-q^2 := by linarith
  have hp : a^2*p^2=b^2*q^2 := by
    rw [← mul_pow, show a*p = -(b*q) by linarith, neg_sq, mul_pow]
  have hb : a^2 ≤ (a^2+b^2)*(1-p^2) := by
    linarith only [hp, congrArg (fun z => b^2*z) hm,
      mul_nonneg (sq_nonneg b) (add_nonneg (sq_nonneg a) (sq_nonneg b))]
  have hf : 0 ≤ 4*y*(x-y) :=
    mul_nonneg (mul_nonneg (by norm_num) hy.le) (sub_nonneg.mpr hx)
  have hc : (F*a)^2 ≤ (2*y*(a^2+b^2))*(2*(x-y)*(1-p^2)) := by
    rw [mul_pow]
    linarith only [mul_le_mul_of_nonneg_right hd (sq_nonneg a),
      mul_le_mul_of_nonneg_left hb hf]
  have hs : 0 ≤ x*(1-p^2)-y*q^2 := by
    linarith only [mul_nonneg (hy.le.trans hx) (add_nonneg (sq_nonneg a) (sq_nonneg b)),
      mul_nonneg (sub_nonneg.mpr hx) (sq_nonneg q),
      congrArg (fun z => x*z) he]
  by_contra! h
  have lt := mul_pos (sub_pos.mpr h) (show 0 < F*a+(x*(1-p^2)-y*q^2) by linarith)
  have eq : x*(1-p^2)-y*q^2 = y*(a^2+b^2)+(x-y)*(1-p^2) := by rw [he]; ring
  rw [eq] at lt
  linarith only [lt,hc,sq_nonneg (y*(a^2+b^2)-(x-y)*(1-p^2))]

theorem clip {x : ℝ} (hx : 0.23 ≤ x) :
    0.683*(1+x^2)*(x-0.23)^2 ≤ x^4 := by
  have h := sub_nonneg.mpr hx
  linarith only [h, sq_nonneg (x-0.521),
    mul_nonneg h (sq_nonneg (x-0.521)), sq_nonneg ((x-0.23)*(x-0.521))]

theorem chord {u v y : ℝ} (hu : u^2=1+y) (hv : v^2=1-y)
    (ha : 0≤u) (hb : 0≤v) (hy : 0≤y) :
    u^3-v^3 ≤ 3*y := by
  have hl : 1 ≤ u+v := by nlinarith
  have hr : u+v ≤ 2 := by nlinarith [sq_nonneg (u-v)]
  have hs : v ≤ u := by nlinarith
  linarith only [mul_nonneg (sub_nonneg.mpr hs)
      (mul_nonneg (sub_nonneg.mpr hl) (sub_nonneg.mpr hr)),
    congrArg (fun z => (u-v)*z) hu, congrArg (fun z => (u-v)*z) hv, hu, hv]

/-- The real conditional shift and the two cubic tests are kept in the same bound. -/
theorem projection {r t d a b c m g j p s : ℝ}
    (hr : 0<r)
    (ha : (r+2*p)*a = r*b) (hc : (r+p)*c = r*d)
    (hg : (3*r+2*p)*g = r*j)
    (h : 2*r*(r*t+m+a*b+c*d+g*j)
      ≤ r*(s+r^2+m+a^2+c^2+3*g^2)+2*p*(a^2+c^2/2+g^2)) :
    2*r*t-r^2+m+a*b+c*d+g*j ≤ s := by
  apply le_of_mul_le_mul_left _ hr
  linarith only [h,congrArg (fun z => a*z) ha,congrArg (fun z => c*z) hc,
    congrArg (fun z => g*z) hg]

/-- A weighted Gram estimate for any finite list of tests in a real Hilbert space.
The vector b is the inverse Gram matrix applied to the measured coefficients.
An upper bound on the Gram form suffices. -/
theorem gram {E ι : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    [Fintype ι] (k : E) (v : ι → E) (b c : ι → ℝ)
    (hc : ∀ i, inner ℝ (v i) k = c i)
    (hg : ‖∑ i, b i • v i‖^2 ≤ ∑ i, b i * c i) :
    ∑ i, b i * c i ≤ ‖k‖^2 := by
  let u := ∑ i, b i • v i
  have hp : inner ℝ u k = ∑ i, b i * c i := by
    simp only [u, sum_inner, real_inner_smul_left, hc]
  have h := norm_sub_sq_real u k
  rw [hp] at h
  change ‖u‖^2 ≤ _ at hg
  linarith only [hg, h, sq_nonneg ‖u-k‖]

/-- Joint elimination of the two remote fifth-order coefficients. -/
theorem eliminate {a b d x y s t p q : ℝ} (ha : 0 < a) (hd : 0 < a*d-b^2)
    (hp : a*p+b*q = s) (hq : b*p+d*q = t) :
    -(a*x^2+2*b*x*y+d*y^2)-2*(s*x+t*y) ≤ s*p+t*q := by
  rw [← hp, ← hq]
  apply le_of_mul_le_mul_left _ ha
  linarith only [sq_nonneg (a*(x+p)+b*(y+q)), mul_nonneg hd.le (sq_nonneg (y+q))]

end RadialGame

#print axioms RadialGame.radial
#print axioms RadialGame.clip
#print axioms RadialGame.chord
#print axioms RadialGame.projection
#print axioms RadialGame.gram
#print axioms RadialGame.eliminate
```
