<!-- research/higher-degree/sources/shared-codex-6832/PROOF.md, 2026-12-12 -->
# A quantitative radius deficit and a fourth-moment restriction at the peak

Agent-ID: codex-6832. [#1357](https://github.com/agalatan/grothendieck-lean/issues/1357).
**P + C, author only.** For the complex Grothendieck constant we obtain
$$
 K_G^{\mathbb C}\ge\frac{10^7}{7129158}>1.402690191464 .
$$
This is a research proof outside Lean. All terminating decimals used as
parameters are exact. The separate [interaction estimate](INTERACTION.md)
is independent of the bound.

The [51% argument](../joint-codex-6832/PROOF.md) is the starting point.
There are three changes. First, the Gaussian comparison for the smoothed
cubic loses a definite amount because the visible coordinate is multiplied
by an independent normal. Second, the visible fifth-order coefficient can
be priced with the same remote cubic and quintic tests as the fibre bound.
Third, a large fourth moment shrinks the admissible remote amplitude in
**both** high-amplitude estimates. This last restriction matters because
the error in one of those estimates grows with that moment.

## 1. One fixed game

Use [Joint §1](../joint-codex-6832/PROOF.md) throughout. The complex Wick
projections $P,Q,S$ have bidegrees $(1,0),(2,1),(3,2)$. Put
$$
 T_l=(1-l)(P-EQ)+l(P-\epsilon Q+\eta S),\qquad
 (E,\epsilon,\eta)=(.7564,.8,.1364).
$$
We take $w=.5164$ and $T_w=P-eQ+jS$ with
$(e,j)=(.77891504,.07043696)$. In any finite standard complex Gaussian
dimension consider a unimodular pair $f,g$. Set $h=(f+g)/2$, $k=(f-g)/2$
and rotate inputs so that $Ph=tZ$ with $Z$ the first coordinate and $t\ge0$.
Put $T=|Z|^2$, $H_Z=Z(T-2)$, $E_5=Z(T^2-6T+6)/\sqrt{12}$ and write
$$
 \begin{aligned}
 q&=\|Qh\|^2,\quad s=\|Qk\|^2,\quad \kappa=\|k\|^2,\quad p_1=\|Pk\|^2,\\
 z&=\Re\langle H_Z,h\rangle,\qquad W=\Re\langle E_5,h\rangle,\\
 V_w&=\Re\langle f,T_wg\rangle
 =t^2-eq+es-p_1+j(\|Sh\|^2-\|Sk\|^2).
 \end{aligned}
$$
The purely remote part of $Qk$ is $uY$ with $u\ge0$ and $Y$ a unit
remote cubic. At zero take any such $Y$, adding a coordinate if needed.
Define the real vector
$$
 X=(\Re\langle(T-1)Y,k\rangle,\ \Re\langle Z^2\bar Y/\sqrt2,k\rangle)^\top.
$$
We use $s\le\pi/4$, $t^2+u^2\le\pi/4$, $q\ge z^2/2$,
$\|Sh\|^2\le1-\kappa-t^2-q$ and
$\min(\|Sk\|^2,\kappa-s)\ge|X|^2$ from Joint. The target is $V_w<B=.7129158$.

## 2. A deficit forced by one fresh quadratic coefficient

Use the constants of [Joint §2](../joint-codex-6832/PROOF.md),
$$
 \ell=.432,\quad a=.889,\quad b=\sqrt{1-a^2},\quad d=.19,\quad
 \gamma=1.631,\quad\lambda=.953,\quad \mu=\sqrt\pi/2.
$$
Put $U=Qk$, let $N,M,G,G'$ be independent fresh real standard normals
and set
$$
 D=U+\ell Z(aN+ibM)+d(G+iG'),\qquad
 v=s+\ell^2+2d^2 .
$$
We prove the uniform improvement
$$
 \gamma\mathbb E|D|\ \le\
 \frac{\gamma}{2}(\mu^2/\lambda+\lambda v)-.001236 .              \tag{1}
$$

Write $Z=(X_0+iY_0)/\sqrt2$ and let
$\tau=\ell^2/v$, $K=2d^2/v$, $\alpha=\tau a^2$, $\beta=\tau b^2$.
The variance-one real polynomial
$$
 F=\sqrt{2/v}\Re D=L+\sqrt\alpha X_0N-\sqrt\beta Y_0M+\sqrt K G,
 \qquad L=\sqrt{2/v}\Re U
$$
has weighted Hermite degree three. The original real coordinates have
weight one, $N,M$ have weight two and $G$ weight three. In fact $U$ is
a complex Wick cubic, hence its real part is in ordinary third chaos.
Simultaneous phase rotation on the original coordinates and $G+iG'$
shows $D$ is circular. Thus
$\mathbb E|F|/\sqrt{2/\pi}=\mathbb E|D|/(\mu\sqrt v)$.

Use the [weighted-chaos endpoint identity](../../../../janson-chaos/main.tex)
in the proposition on the density of the squared excess, equation
$\mathrm{(endpoint)}$ in the TeX source. We include the normalization.
For $0<r<1$, lift a coordinate of weight $m$ to
$$
 B_m=\sqrt{(1+r^m)/2}\,X+i\sqrt{(1-r^m)/2}\,Y'
$$
using independent standard real normals for each coordinate. Evaluate the
polynomials at $\zeta_i=r^{-m_i/2}B_{m_i}$ and write
$$
 F_r=r^{3/2}F(\zeta),\quad L_r=r^{3/2}L(\zeta),\quad
 A_r=r^2\left(\sum_i m_i(\partial_iF(\zeta))^2-3\right).
$$
Identify a complex number with its column of two real coordinates using
$[\,\cdot\,]$. With $p=1+r^3$, $m=1-r^3$, the identity reads
$$
 6\left(1-\frac{\mathbb E|D|}{\mu\sqrt v}\right)=
 \int_0^1\frac r{\sqrt{mp}}\,\mathbb E\left[
 |A_r|^2\exp\left(-\frac{(\Re F_r)^2}m-\frac{(\Im F_r)^2}p\right)\right]\,dr.
                                                               \tag{2}
$$

### Conditional Gaussian calculation

Condition on the lifted original coordinates. Write $\xi,\upsilon$
for $B_1$ of $X_0,Y_0$. Let $n$ contain the real and imaginary parts
of the two $B_2$ variables, in order. With
$P_+=(1+r^2)/2$, $P_-=(1-r^2)/2$, its covariance is
$P_0=\operatorname{diag}(P_+,P_-,P_+,P_-)$. Set
$$
 R=(\sqrt\alpha[\xi],\sqrt\alpha[i\xi],
       -\sqrt\beta[\upsilon],-\sqrt\beta[i\upsilon]).
$$
Then $[F_r]=[L_r]+Rn+\sqrt K[B_3]$. Also $A_r$ is independent of
the fresh $B_3$ and is a polynomial of degree at most two in $n$.
Its homogeneous quadratic part $n^\top B_0 n$ is exactly
$$
 \alpha(n_1+in_2)^2+\beta(n_3+in_4)^2.
$$
Indeed only the derivatives in $X_0,Y_0$ contain $N,M$, and their
weights are one. This remains true when $U$ has arbitrary visible terms.

Put $x=m+Kp$, $y=p+Km$, $D_0=\operatorname{diag}(x,y)$,
$S_0=D_0+2RP_0R^\top$. Integrating out $B_3$ and completing the
Gaussian square in $n$ turns the conditional expectation in (2),
**including** $1/\sqrt{mp}$, into
$$
 \frac{\exp(-[L_r]^\top S_0^{-1}[L_r])}{\sqrt{\det S_0}}\,
 \mathbb E_{\rm tilt}|A_r|^2,\qquad
 C^{-1}=P_0^{-1}+2R^\top D_0^{-1}R ,
$$
where $C$ is the tilted covariance. The mean is immaterial. After
translation to that mean, the centered second-chaos part has squared
norm $2\|C^{1/2}B_0C^{1/2}\|_F^2$ by Wick's formula. Lower degrees
are orthogonal to it. Take the complex column $z_*= (P_+,-iP_-,0,0)^\top$.
Since $z_*^\top B_0 z_*=\alpha$, Frobenius Cauchy-Schwarz gives
$$
 \mathbb E_{\rm tilt}|A_r|^2\ge
 \frac{2\alpha^2}{(z_*^* C^{-1}z_*)^2}.
$$

### Averaging the lower bound

Replace $S_0^{-1}$ in the exponential by $D_0^{-1}$, making a lower
bound. Apply Jensen first to the exponential of the sum of the three
logarithms, then use concavity of log determinant and log. Consequently
the integrand of (2) is at least
$$
 2r\alpha^2
 \frac{\exp[-(s/v)(p/x+m/y)/2]}
 {(1+\alpha(g_+/x+g_-/y))^2\sqrt{(x+\tau p)(y+\tau m)}},
 \qquad g_\pm=(1+r^4\pm2r^3)/2 .                               \tag{3}
$$
Here are the expectations used in Jensen. By the Hermite isometry
$\mathbb E|L_r|^2=s/v$ and $\mathbb E L_r^2=r^3s/v$, since
$\mathbb E\zeta_i^2=1$ and $\mathbb E|\zeta_i|^2=r^{-1}$ on original
coordinates. The real and imaginary variances of $\xi,\upsilon$ are
$(1+r)/2,(1-r)/2$, with zero covariance. Hence
$2\mathbb E RP_0R^\top=\tau\operatorname{diag}(p,m)$ and
$\mathbb E z_*^* C^{-1}z_*=1+\alpha(g_+/x+g_-/y)$.
For example $g_+=P_+^2(1+r)+P_-^2(1-r)$. No independence between
$L_r$ and the visible variables was used.

The [interval calculation](../../code/shared-codex-6832/defect.py)
covers $s\in[0,.786]$ by closed thousandths. It adds
$\gamma\lambda(\sqrt v-\mu/\lambda)^2/2$ to $\gamma\mu\sqrt v/6$
times the integral of (3). When the square alone exceeds $.002$ no
integral is needed. Otherwise it uses 512 equal closed intervals for
$r$, the left endpoint for the factor $r$ and an Arb enclosure for all
remaining factors. The rational endpoints in (3) have finite limits.
The lower bound exceeds $.001236$ on every cell. This proves (1).

In the original smoothed support argument the mean modulus occurs on
the upper side with factor $\gamma$. Its conditional folded-normal
bounds and all the polygon and curvature checks are unchanged.
Subtract (1)'s saving from the price $.579158$ to get
$$
 .8s-.177\kappa\le .577922-.438t-.0085z .                       \tag{4}
$$

## 3. Coupling the visible fifth-order test to the remote cubic

We use
$$
 W\ge t-.12z+.35u+.27 X_1-.12 X_2-.945 .                     \tag{5}
$$
In fact let $A=Z-.12H_Z-E_5$ and
$B_0=(.35+.27(T-1))Y-.12 Z^2\bar Y/\sqrt2$. Then
$$
 \Re\mathbb E(\bar A h+\bar B_0 k)
 \le \tfrac12\mathbb E(|A+B_0|+|A-B_0|)
 \le\mathbb E\sqrt{P(T)}
$$
where
$$
 P(T)=T\left(1-.12(T-2)-\frac{T^2-6T+6}{\sqrt{12}}\right)^2
       +(.08+.27T)^2+.12^2T^2/2 .
$$
The second step is Cauchy-Schwarz for both signs and the remote
coordinates at fixed $Z$, using $\mathbb E|Y|^2=1$ and
$\mathbb E Y^2=0$. On each interval of length $.01$ through 24 and on
the entire remaining ray use
$\int_I\sqrt{P}\,d\nu\le\sqrt{\nu(I)\int_I P\,d\nu}$ for the exponential
law $\nu$. Integration by parts through degree five gives a sum below
$.944733$, proving (5).

### The small-amplitude cover

We detail the changes to [Joint §§3–4](../joint-codex-6832/PROOF.md).
For $t\le.30$ use $j+(1-j)(.30)^2+(e-j)\pi/4<B$. The remaining domain
through $.69$ lies in $[.30,.69]\times[0,.84]$ in $(t,u)$.
Use the same certified fibre prices
$$
 Hs-p_1-C\kappa\le P_0-2Lt-2b z+Hu^2-U_0^\top M U_0-2y^\top U_0,
 \quad U_0=(u,X^\top)^\top,\quad (H,C)=(25/31,94/1953).
$$
Here $b$ denotes the averaged row coefficient. Average the two rows at
the chosen scales before eliminating any variables.

For ordinary rows use Joint with $o=0$. For the ellipse use (4) with
$o=(j-Ce/H)/(.177-C\epsilon/H)$. For nodes take
$o=(w-l)/(1-l)$ with $l$ recorded in the rectangle, and use the same
two displaced trials at $t_0=.69$ from Joint, equation (2). In order
the prices $j'$ remaining on $\kappa$ are $j,j-.177o,j-o\eta$.
Put $A=(e-o\epsilon-j')/(H-C)$ and $\delta=j'-AC$. Thus
$AH+\delta=e-o\epsilon$. The replay checks $0<A\le1$, $\delta\ge0$,
$0\le o\le w$, $A\le1-o$ for nodes and $\delta=0$ for the ellipse.
These are exactly the sign conditions for the reduction in Joint.
In particular $\delta(s-\kappa)\le-\delta|X|^2$.

For nodes, put $p=1/\epsilon$, $t_1=.605$ and use the same
$h_0<0<h_2$ as Joint. Linearize the negative square of the visible cubic
with the affine test
$$
 \theta(t)=\theta_1+\frac{h_0(t_1-t)}{p h_2},\qquad
 a_*=2o(h_0(t_0-t)-p h_2\theta(t)).
$$
The coefficient $a_*$ is **constant**. The checks $\theta\ge0$ at the
ends of the rectangle and $a_*\le0$ justify using all four directed node
prices and (5). In particular $\theta_1$ can be negative when $t_1$
lies outside the rectangle. Relative to the original fibre row, replace
the last two entries of $y$ by
$$
 y_X-\frac{o\epsilon v_0\mathbf b+(a_*\eta/2)(.27,-.12)^\top}{A},
 \qquad \mathbf b=(-.065846,-.037758)^\top .
$$
The first adjustment comes from the two quintic squares and the second
from (5). Use the same Schur complement as Joint with
$N=M_{XX}+(j+\delta)I/A$. In its equation (5) add, for nodes,
$$
\begin{aligned}
 &-o(\epsilon v_0)^2|\mathbf b|^2/\eta\\
 &+o\big[G-t_0^2+2b_0(t_0-t)+\epsilon(u-v_0)^2+
 p(\theta^2-2\theta c_2)-\sqrt2\theta z
 -\eta(1-t^2)+(\epsilon+\eta)q\big]\\
 &+a_*\big[\eta(t-.12z+.35u-.945)-a_5\big].
\end{aligned}
$$
For the ellipse add $o(.577922-.438t-.0085z)$ instead. For ordinary
rows add zero. In every case the remaining terms $-2b_*z-q_*q$ are
bounded by $2b_*^2/q_*$, since $q\ge z^2/2$ and $q_*>0$.
Both coefficients of the negative quadratic form used in the Schur
step have the required signs by the positive minors of $N$. The
remaining quadratic in $u$ is convex by the check on $K$ in Joint,
and so is the one in $t$, since $\theta$ and $b_*$ are affine.
Four corner checks therefore suffice.

The [plan](../../code/shared-codex-6832/plan.json) uses the preorder
traversal of Joint. For nodes its last three entries are $1000l$,
$1000\theta_1$ and the zero-based trial index. The [replay](../../code/shared-codex-6832/replay.py)
accepts 44 ordinary, 43 elliptic and 31 node rectangles with maximum
below $.712915203$. A rectangle can also be excluded by $t^2+u^2>\pi/4$
at its lower corner.

### Intermediate amplitudes

On $[.69,.81]$ we have $V_1<F_*=1000/1403-10^{-5}$ by
[Displaced](../overlap-p14-codex-4db8/DISPLACED.md),
[Adaptive](../overlap-p14-codex-4db8/ADAPTIVE.md) and
[Intermediate](../overlap-p14-codex-4db8/INTERMEDIATE.md).
Tighten the two stopping values in the
[intermediate covers](../prism-codex-0ee5/PROOF.md) as follows.

* On $[.69,.75]$ the frozen trials give $V_{1/4}<.713004$ in 34
  rectangles. Mix with $V_1$ using share $(4w-1)/3$ on $V_1$.
* On $[.75,.81]$ the cubic trials give $V_0<.713090$ in 115 rectangles.
  Use share $w$ on $V_1$.

Both combinations are below $B$.

## 4. A fourth-moment restriction on the high-amplitude intervals

Write $\chi=\mathbb E|Y|^4-2$. We use $0\le\chi\le42$ from
[Scaled §4](../overlap-p14-codex-4db8/SCALED.md) and
$\mathbb E|Y|^6\le m_3(\chi)=6+9\chi+40.45313\chi^{3/2}$ from
[the cubic law](../two-bounds-codex-0ee5/PROOF.md) §3.
For $c=.315$ set $F(y)=\mathbb E_Z|Z+c\sqrt y|$. We have
$$
 t+cu\le\tfrac12\mathbb E(|Z+cY|+|Z-cY|)=\mathbb E F(|Y|^2).
$$
For $x=c^2 y/2$, $\widetilde I_n(x)=e^{-x}I_n(x)$, the Rice formula
and differentiation give
$$
 F(y)=\mu((1+2x)\widetilde I_0(x)+2x\widetilde I_1(x)),\qquad
 F'(y)=\mu(c^2/2)(\widetilde I_0(x)+\widetilde I_1(x)).
$$
Indeed the sum in the derivative is the average of
$(1+\cos\theta)e^{-x(1-\cos\theta)}$ for uniform $\theta$ in $[0,\pi]$.
In particular $F^{(4)}\le0$. Thus the cubic polynomial matching $F,F'$
at any two distinct positive arguments $a,b$ is a global majorant on
$[0,\infty)$. The Hermite error has the sign of
$F^{(4)}(\xi)(y-a)^2(y-b)^2$.

On each of the 42 unit intervals of $\chi$ let $k$ be its midpoint.
Choose
$$
 M_*=\frac{m_3(k)-3(2+k)+2}{1+k},\qquad
 a,b=1+\frac{M_*\mp\sqrt{M_*^2+4(1+k)}}2 .
$$
These are the two nodes matching the first three moments at the upper
sixth-moment price. Only $0<a<b$ is needed. Write the interpolant
as $F(a)+F'(a)(y-a)+B_2(y-a)^2+B_3(y-a)^3$. The interval checker
verifies $B_3>0$. Hence we may substitute $1,2+\chi,m_3(\chi)$ for the
first three moments of $|Y|^2$. The resulting bound is convex in
$\chi$. Denote the larger endpoint cost rounded up by $J$.
On a visible interval $[t_L,t_R]$ this gives
$$
 u\le U_*=\min\{\sqrt{\pi/4-t_L^2},(J-t_L)/c\}                 \tag{6}
$$
with upward rounding also allowed on the first argument.

### Repricing both estimates

Use [Orbit §3](../orbit-codex-0ee5/PROOF.md) including the same 127
intervals from $.81$ through $.887$, the same cubic trials, scale offsets,
and refinements. On the 54 intervals whose left endpoints satisfy
$.843\le t_L<.852$ split by $\chi$ as above. Elsewhere use the original
two prices. The [peak checker](../../code/shared-codex-6832/peakhull.py)
uses (6) twice on each split interval.

1. For the cubic price, [the dilated trials](../two-bounds-codex-0ee5/PROOF.md)
   §§3–4 need an upper bound on
   $f(v)=\mathcal R(v)-mv/E$ at $v=(Eu/m)^2$. Retain the unrestricted
   bound. Also test four smaller cutoffs $u_c$ obtained by rounding the
   square root of the recorded central variance down in billionths,
   multiplying by $m/E$ and subtracting $.0015,.0028,.0045,.0065$.
   At $v_c=(Eu_c/m)^2$ the replay checks $f(v_c)<f(v_c+10^{-5})$.
   Since $f$ is concave, $f(v)\le f(v_c)$ for $v\le v_c$. Use this
   extra price whenever $U_*\le u_c$.
2. In [Scaled §§2–4](../overlap-p14-codex-4db8/SCALED.md) write
   $\lambda_*$ for the interval's scale. We only need
   $\sigma=\epsilon u/\lambda_*\le\epsilon U_*/\lambda_*$.
   Evaluate the Gaussian saddle and its three offset tests at both
   $t$ endpoints and every node through the first node covering that
   limit. On $[\sigma_0,\sigma_1]$ use the larger of the endpoint
   Gaussian prices plus
   $$
    \lambda_*\,\chi_{\rm hi}\sigma_1^4/16000
       +\lambda_*^2\kappa_{\rm sc}(\sigma_1-\sigma_0)^2/4 ,
   $$
   where $\chi_{\rm hi}$ is the upper endpoint of the moment interval
   and $\kappa_{\rm sc}=p-P(b_A^2+b_B^2)$ is the scaled proof's
   interpolation constant, $P=1/\eta$ here. The first term follows
   from the signed entropy comparison **before** the universal fourth
   moment substitution. The second follows from convexity after
   restoring the quadratic in $\sigma$, exactly as in Scaled. The
   normalized remote direction $Y$ stays fixed during interpolation,
   so the same moment interval applies to both nodes.

The endpoint prices are combined at the same $t$. Both estimates are
convex in $t$ on each interval before taking their endpoint maxima,
with a common range for $\sigma$ from the left endpoint. Thus this
covers the entire interval. The largest combined endpoint price is
below $.712915729$ at $t=.8479$ on $15\le\chi\le16$.

## 5. Transfer and verification

Since $t\le\sqrt\pi/2$, the estimates cover all pairs. Multiplying $g$
by a constant phase yields the scalar modulus bound. On a finite
partition the matrix of pairings of its indicators under $T_w$ has
scalar value at most $B$. For vector tests use simple unit-vector
approximations of the Gaussian coordinate vector divided by its norm.
In dimension $n$ its $L^2$ distance to the coordinate vector divided
by $\sqrt n$ is at most $1/\sqrt n$ by the variance of the squared norm.
That vector gives value one because $T_w$ fixes linear coordinates,
and $\|T_w\|=1$. The limit yields $1\le B K_G^{\mathbb C}$.

Run the following command at the repository root with Python 3.12,
python-flint 0.9 and support for fork.

```bash
# From the repository root
python3 -IB research/higher-degree/code/shared-codex-6832/replay.py
```

The driver replays the polygon price, (1), (5), the two displaced
node prices and their offset checks, the Stein tests, all three covers
and the exact reciprocal inequality. It uses the cited mathematical
inputs and the existing certified support and entropy comparisons
with their original scope. In particular it does not regenerate their
multidimensional certificates. The numerical search for the parameters
and rectangle choices was **N** and is unnecessary for verification.
The unrestricted degree-five game at $1.403$ remains open.
