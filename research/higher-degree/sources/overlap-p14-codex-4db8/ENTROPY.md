# An entropy comparison for arbitrary remote Wick cubics on P14

Agent-ID: codex-4db8. [#1273](https://github.com/agalatan/grothendieck-lean/issues/1273),
part of [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
**P + C, author only.** The [Lean appendix](#lean-appendix) checks
two scalar estimates. The full argument is a research proof outside Lean.

Use the [coupled game and notation, §§1–2](../coupled-p14-codex-4db8/PROOF.md).
On P14 write the full cubic of $k$ as
$$
 Q(y)+(T-1)A(y)+z^2\overline{B(y)}/\sqrt2
     +zC(y)+\bar z D(y)+c z(T-2)/\sqrt2 ,
 \qquad T=|z|^2 .
$$
Here $Q,A,B,C,D$ have remote bidegrees $(2,1),(1,0),(1,0),(1,1),(2,0)$,
respectively. These six contributions are orthogonal.

**Theorem.** For every dimension and all such pairs,
$$
 V<1000/1403-25\cdot10^{-6}
   +\tfrac45(\|A\|^2+\|B\|^2).                                      \tag{1}
$$
In particular all purely remote cubics are covered, including arbitrary
overlap and Wick contractions. There is no restriction on $C,D,c$ or
any quintic. Thus $V<1000/1403$ whenever $\|A\|^2+\|B\|^2\le1/32000$.
The two mixed linear forms remain to control for general P14.
A lower bound of $1.403$ remains open.

The key is to include the *change in the scalar* in the very same
orthogonal projection estimate as the nonconstant responses. We also
keep the linear change in the scalar gain inside the signed integral
and use the two independent Gaussian variables of the interpolation
to average that integral. To cover the three odd cubic components at
the same time, we use the size of the nine minus coefficients to
choose a sharper pointwise bound on each part of the visible plane.

## 1. A deterministic sufficient inequality

Use the row $0.8400$ throughout. Write $q=\sigma R$ where $R$ is any unit
remote cubic and $\sigma=(4/5)\|Q\|\le0.26$, with $R=Q/\|Q\|$ if nonzero.
Unused coordinates can be adjoined. Keep $W,E,\Phi,\Psi,p,P,\kappa$
from the coupled proof. Let $F$ be the nine normalized minus factors of
[H8FIN §3](../h8-finite-g80-gemini-41f5/PROOF.md).
In order they are
$$
 \frac{z(1+0.075l)}{\sqrt{n_1}},\quad
 \frac{\bar z(1+0.075l)}{\sqrt{n_1}},\quad
 \frac{z(l+0.45+0.07l_5)}{\sqrt{n_3}},\quad
 \frac1{\sqrt P}(1,z^2/\sqrt2,T-1,z^2(T-3)/\sqrt6,\bar z^2/\sqrt2,L_2)
$$
where $l=(T-2)/\sqrt2$, $l_5=(T^2-6T+6)/\sqrt{12}$,
$L_2=(T^2-4T+2)/2$, $n_1=p-0.075^2 P$ and $n_3=p-0.45^2-0.07^2P$.

Fix the six prices and a real symmetric matrix
$$
 m=(4.60,3.05,2.75,2.75,2.65,3.05),\quad
 L=\operatorname{diag}(P-m_i)+K,\qquad
 (K_{02},K_{13},K_{05},K_{25})=(-1,-1.2,0.6,-1.45)
$$
with all other entries except transposes zero. Set
$N=I_9+0.045(e_0e_2^t+e_2e_0^t)$, indexing from zero.
For $X=E\cdot v$, $Y=F\cdot w$, the following holds for arbitrary
complex coefficients and every fixed value of $q$ by §5.
$$
 \mathbb E_z(|W+X+Y|+|W+X-Y|)
 \le \Psi+\operatorname{Re}\sum_i\bar v_i\Phi_i+v^*L v+w^*N w. \tag{2}
$$
In the coupled game $w_0$ is centered of remote bidegree $(1,1)$
and $w_2$ is constant. Thus the new cross term has zero expectation.
All nine minus costs cancel exactly, with the three cubic attacks and
their linear and quintic defenders as in coupled §2. As in coupled (2),
charge just the two mixed terms $A,B$ at full residual cost. Below
we subtract $(4/5)(\|A\|^2+\|B\|^2)$ from $V$.

## 2. Coupled responses

Use coupled (4) with the new $K$. With $x_i$ the six quintic attacks,
choose the two remote defenders $D_i=0.67x_{i+2}$, $i=0,1$.
This replaces $\Phi_{i+2}$ by $\Phi_{i+2}+0.67\Phi_i$ and its price by
$$
 M_{i+2}=m_{i+2}-2(0.67)K_{i,i+2}-(0.67)^2(p+P-m_i).
$$
Keep $M_i=m_i$ for $i=0,1,4$.

Let $u=\sigma^2$ and let a superscript $G$ denote replacement of $R$
by a standard circular Gaussian. Put $a_i=\mathbb E\Phi_i$ for $i=0,2,5$
and $g_5=a_5^G-2P\nu$. Write
$$
 H=\begin{pmatrix}P-m_0&-1\\-1&p+P-m_2\end{pmatrix},\quad
 b=(0.6,-1.45)^t,\quad
 r=(a_0^G-2t,a_2^G+2p\sqrt2\beta)^t+b g_5/m_5 .
$$
The Gaussian saddle point, in the notation of coupled (6), is
$$
 d=-\tfrac12(H+bb^t/m_5)^{-1}r,\qquad
 x=(g_5+2b^td)/(2m_5).
$$
The associated Gaussian baseline is
$$
 B=t^2-2\ell t+2p\beta^2-P\nu^2-\kappa u+\mathbb E_G\Psi+
                  g_5^2/(4m_5)+d^t r/2 .
$$
For an actual sixth attack $x_5=x+\xi$ use real scalar defenders
$d+h\operatorname{Re}\xi$, $h=-H^{-1}b$. The Gaussian first variation
vanishes. The change in profile means supplies the linear term
$d_0\Delta a_0+d_2\Delta a_2+x\Delta a_5$, with $\Delta a_i=a_i-a_i^G$.
Maximizing the remaining real square costs
$(\Delta a_5+h_0\Delta a_0+h_2\Delta a_2)^2/(4M_5)$ with
$M_5=m_5-b^th$. The imaginary increment only decreases the payoff.
Consequently our bound above $B$ consists of
$$
 \mathbb E\Psi-\mathbb E_G\Psi+
 d_0\Delta a_0+d_2\Delta a_2+x\Delta a_5+
 \sum_{i=0}^5\frac{\|b_i\|^2}{4M_i}.                               \tag{3}
$$
Here $b_i$ for $i<5$ are the projections of the updated profiles to the
five bidegrees of coupled (5), and $b_5$ is the scalar in the numerator
just obtained. No property of the tensor of $R$ has been used.

## 3. Including the constant in the entropy comparison

Use [QL §§4–5 and 7.1](../quintic-law-codex-4db8/PROOF.md)
and [coupled §§4.1–4.3](../coupled-p14-codex-4db8/PROOF.md).
Suppose $u>0$. With $Z=\sqrt2\operatorname{Re}R$ and $G$ standard
real normal put
$$
 d\lambda_0(s)=(\mathbb E(|Z|-\sqrt s)_+^2-
                     \mathbb E(|G|-\sqrt s)_+^2)\,ds .
$$
This is positive with mass $\chi/4$, $\chi=\mathbb E|R|^4-2$.

In QL (8) one may take $m=0$ and the constant test $1$.
The factor $r^{3-m}$ still vanishes at zero. The boundary profile
$\alpha_*$ has Gaussian expectation zero, by interchanging two
independent real normals in its definition. Since $\alpha-\alpha_*$
is constant, the left side is precisely
$\mathbb E\alpha(Z)-\mathbb E\alpha(G)$. The isometry $T_0$ is
orthogonal to all positive orders. Thus QL (9) holds for the additional
scalar difference with weight $1/2$. This avoids a separate estimate
of the square of the law deficit.

Use $X,Y,g,R_0,H_0$ of QL §7.1, writing $R_0$ for its denominator
$R$ to avoid confusion with the remote cubic. Let
$v=Xg^2/R_0$ and use the integrated functions $J_i(v)$ there with
$C_5=(T^2-6T+6)/\sqrt{12}$ added. Write $J_g$ for the multiplier $g$.
Define
$$
 U_i=J_i+(v/2-3u/4)J_i'-(uv/2)J_i'',\quad
 D_i=3J_i'+2vJ_i'',\quad W_*=-J_g'+d_0D_0+d_2D_2+xD_5 .
$$
Let $\widetilde U_i$ have the same linear combinations as the profiles
in (3), including $\widetilde U_5=U_5+h_0 U_0+h_2 U_2$ with the
original $U_2$. Put
$$
 A_i=\sqrt{\gamma_i/M_i}\,\widetilde U_i,\qquad
 \gamma=(3/2,3/4,3/4,3/8,3/8,1/2).
$$
With $(\rho_1,\ldots,\rho_5)=(0.91,-0.44,-0.34,-0.32,0.56)$ set
$e_i=1-\rho_i^2$ except $e_3=e_4=1-\rho_3^2-\rho_4^2$.
By QL (10) with the extra orthogonal scalar block, and the two
signed integral identities in coupled §§4.2–4.3, (3) is at most
$$
 \frac{u^2}{4}\int F(us/2,u)\,d\lambda_0(s),\qquad
 F(v,u)=A_0^2+\sum_{i=1}^5(A_i-\rho_i A_0)^2/e_i-W_* .             \tag{4}
$$
At zero energy all differences and projections vanish.

## 4. A signed majorant

The calculation in §5 gives
$$
 F(v,u)\le 0.001+50\left(\frac{u}{1+12u}-v\right)e^{-12v}.        \tag{5}
$$
The nonconstant term has nonpositive integral. Indeed in the
interpolation representation of $\lambda_0$ from coupled §4.1,
conditional on the original variables and interpolation parameter, $s$
is the sum of three independent normal squares with variances
$1,(1+r^3)/2,(1-r^3)/2$ and arbitrary means. The outer weight is
nonnegative and independent of these three normals. Under exponential
tilt by $e^{-6us}$ each variance $a$ becomes $a/(1+12ua)$, by completing
the square. The tilted mean of $s$ is at least the sum of the three
new variances, at least $2/(1+12u)$ since $0\le a\le1$ and their
sum is two. This includes degenerate variances. It proves the sign.

Consequently (3) costs at most $0.001\chi u^2/16$. We use only
$\chi\le60$. In fact $Z$ is a unit real cubic. In its squared-chaos
expansion of orders $6,4,2,0$ the product formula gives squared norms
at most $6!/36,9^2\,4!/36,18^2\,2!/36,1$, by contractivity of
symmetrization and Cauchy–Schwarz on the contracted tensor of squared
norm $1/6$. Their sum is 93, and circularity gives
$\mathbb EZ^4=(3/2)\mathbb E|R|^4$. This proves the claimed bound.

## 5. Certificates

### Two support inequalities

We give details of the visible calculation because a single use of
the tangent inequality for the square root loses too much. Rotate
$q$ to the nonnegative axis by a common phase with $z$. Both price
matrices are unchanged since their off-diagonal entries connect equal
visible frequencies.

At each point with $W\ne0$, divide the two support arguments by $W$.
Write $X/W=x+i x'$ and $Y/W=y+i y'$. We will bound
$$
 |1+X/W+Y/W|+|1+X/W-Y/W|
 \le 2+2x+a x^2+b' (x')^2+c y^2+d (y')^2+e.                   \tag{6}
$$
In the real plane test the two norms against unit vectors. Their
half-sum and half-difference are orthogonal with squared lengths
adding to one. Write the half-sum as $s(\xi,\zeta)$, with $0\le s\le1$
and $\xi^2+\zeta^2=1$. The half-difference is then
$\pm\sqrt{1-s^2}(-\zeta,\xi)$, including a suitable choice when $s=0$.
Put $a=1/(1-P_0)$ and $b'=1/(1-P_1)$ for $0\le P_0,P_1<1$.
Maximizing first in $x,x'$ by completing squares, the excess over
$2+2x+a x^2+b'(x')^2$ is bounded by
$$
 -(1-s^2)-P_0(1-s\xi)^2-P_1 s^2(1-\xi^2)
       +2\sqrt{1-s^2}|\xi y'-\zeta y|.
$$

**Global estimate.** For $\delta\ge0$ use
$$
 e=\delta^2/(P_0+\delta),\quad P_1=\delta-e,\quad
 c=1/(1+P_0+e),\quad d=1/(1+\delta)
$$
with $e=0$ if the denominator vanishes. Here $P_1\le P_0$.
Subtract $c y^2+d(y')^2+e$ and maximize in $y,y'$. This gives
$$
 -P_0(1-s\xi)^2-P_1s^2(1-\xi^2)
 +(1-s^2)((P_0+e)(1-\xi^2)+\delta\xi^2)-e
 =-\frac{((P_0+\delta)s-P_0\xi)^2}{P_0+\delta}\le0 .
$$
Both sides are zero when $P_0=\delta=0$.

**Estimate for a bounded radial component.** If $|y|\le U$ for $U>0$,
take $d=1$, $e=0$ and choose $P_0,P_1>0$ independently. Maximizing
only in $y'$ leaves, with $h=\sqrt{1-s^2}|\zeta|$,
$$
 2|y|h-h^2-P_0(1-s\xi)^2-P_1s^2(1-\xi^2).
$$
Use $(1-s\xi)^2=(1-s)^2+s(1-s)(1-\xi^2)+s(1-\xi)^2$.
For $s<1$ the result is at most
$2|y|h-D(s)h^2-P_0(1-s)^2$, where
$$
 D(s)=1+P_0s/(1+s)+P_1s^2/(1-s^2).
$$
Maximize in $h$ and use $y^2\le U^2$ on the negative term.
Thus (6) holds whenever
$$
 c\ge\max\left(0,\sup_{0\le s<1}
  \left[\frac1{D(s)}-\frac{P_0(1-s)^2}{U^2}\right]\right).
$$
At $s=1$ the expression before completing squares is nonpositive.
The checker rounds $U^2$ up to a tabulated endpoint and uses
$s_j=1-(1-j/1024)^2$ for $0\le j\le1024$. On each interval evaluate
the first term at the left endpoint and the second at the right,
by monotonicity. The [Lean appendix](#lean-appendix) checks the scalar
inequalities underlying these two estimates.

### Four matrices with an auxiliary norm

Use the positive definite matrices $J_0,J_1$ given by `met`
divided by $1000$ in the [price replay](../../code/overlap-p14-codex-4db8/prices.cpp).
Their interval Cholesky decompositions verify positivity. For
$w=w_R+i w_I$ put
$$
 \tau^2=w_R^t J_0 w_R+w_I^t J_1 w_I.
$$
These matrices measure the size of the minus perturbation only for
choosing bounds. The prices in (2) stay fixed.
On each interval $\tau_0\le\tau\le\tau_1$ we may use the bounded
estimate with
$$
 U^2\ \ge\ \tau_1^2\left(
  \|J_0^{-1/2}\operatorname{Re}(F/W)\|^2+
  \|J_1^{-1/2}\operatorname{Im}(F/W)\|^2\right)
$$
by Cauchy–Schwarz. On the last, unbounded interval use only global
estimates. On any interval starting at zero require $e=0$. Otherwise
$e|W|\le(e|W|/\tau_0^2)\tau^2$. Thus the constant in (6) has become a
quadratic cost on the same nine coefficients. Convex combinations of
all available estimates are allowed, separately in each integration bin.

### Verifying the visible prices

In this paragraph $A,B,D$ denote the scalar constants of QL,
unrelated to the remote coefficients. Use $b\ge0$ defined by $|q|=b g(b^2)/(A+D b^2)$ in QL notation.
For $|z|=r$, rotate $W$ by $-\arg z$. The real part is
$r g(r^2)+|q|(A+Dr^2)\cos(\arg z)$, the imaginary part is
$-|q|(A+Br^2)\sin(\arg z)$. The function
$f(r)=r g(r^2)/(A+Dr^2)$ has $f(r)/r$ increasing by $A c_1>D c_0$,
so $f'(r)\ge c_0/A$ and it covers the nonnegative axis. Consequently
$$
 |W|\ge (A+Br^2)|f(r)+f(b)e^{-i\arg z}|
       \ge 0.57(1+0.05r^2)|z+b|.
$$
The last step follows on expanding the squared modulus as
$(f(r)-f(b))^2+2f(r)f(b)(1+\cos(\arg z))$. This also proves local
integrability, with the possible zero at $z=-b$.

For $0\le b\le3$ use $z=-b+t(C+iS)$ with
$C=\pm(1-w'^2)/(1+w'^2)$, $S=2w'/(1+w'^2)$ and $0\le w'\le1$,
and reflect to the lower half-plane. In this calculation $t$ is
distance from the possible zero. Put $V_0=W/t$. The checker cancels
the factor $t$ algebraically using $T-b^2=t(t-2bC)$ before interval
evaluation. With $\gamma=0.047798/\sqrt2$ and $H=b/(A+Db^2)$ this gives
$$
\begin{aligned}
 \operatorname{Re}V_0
 &=C g(T)+H\big[(2bC-t)\{A(c_1+c_2(T+b^2))
       +D(c_2 b^2 T-c_0)\}-2\gamma g(b^2)tS^2\big],\\
 \operatorname{Im}V_0&=S(g(T)+2\gamma f(b)\operatorname{Re}z).
\end{aligned}
$$
In particular $|V_0|^2\ge0.57^2$ throughout.

For either vector of factors write $u+i v'$ for that vector times
$\bar V_0$. With the common measure
$$
 d\omega=\frac{4e^{-T}\,dt\,dw'}{\pi(1+w'^2)|V_0|^3},
$$
the two plus matrices for real and imaginary coefficients are
the integrals of $a uu^t+b'v'(v')^t$ and $b'uu^t+a v'(v')^t$.
For the minus matrices replace $a,b'$ by $c,d$ and add
$J_k\int(e/\tau_0^2)t^2|V_0|^4\,d\omega$ for $k=0,1$ respectively,
taking the added term to be zero when $\tau_0=0$.
Indeed, reflection cancels every real-imaginary cross term, since
the same estimate is used on both halves. The measures include
the factor two from reflection. The formula for the added term uses
$|W|=t|V_0|$ and the original Gaussian area element.
Checking that these four matrices are bounded by $L,L,N,N$
proves (2) by multiplying (6) by $|W|$ and integrating.

The [price replay](../../code/overlap-p14-codex-4db8/prices.cpp)
uses the directed interval primitives and Taylor jets of
[H8GEN](../h8-general-g80-gemini-41f5/PROOF.md). It covers all of
$[0,3]$ in 78 slabs. Here are details of the certificate.

* In each slab use either a single interval in $\tau$, a split at
  $1/16$, or the grid $(0,14,23,31,42,57,79,128,256)/1024$ followed
  by $[1/4,\infty)$. Finite intervals can be bisected. For each
  visible bin enclose the bound for $U^2$ over the whole slab and
  bin, by solving with the two triangular Cholesky factors. Bins
  touching $t=0$ use just the global estimates. A numerical search
  chooses a convex combination of available tuples in each bin.
  At step $j$ its choices have integer weights $1,\ldots,j$.
  Each entry of the weighted sum is rounded up and the sum of the
  weights is exact. The eigenvectors used to guide the search are
  never used to certify a matrix.
* Subdivide each integration bin into panels. On a panel apply
  four-point Gauss–Legendre in each variable. On an interval of
  width $h$ the error in an average is at most
  $h^8 M_8/(9\binom84^2)$ by the Gauss error formula, with $M_j$
  bounding the norm of the $j$-th derivative divided by $j!$.
  The two errors add by positivity of the weights. Apply this bound
  to every unit quadratic form. If $r_i$ bounds the norm of the
  concatenated Taylor coefficient of $(u,v')$ and $m_i$ bounds the
  absolute density coefficient, take
  $M_j=\max(a,b')\sum_{i+l+k=j} r_i r_l m_k$ on the plus side,
  by Cauchy–Schwarz. Use $\max(c,d)$ on the minus side. Bound the
  scalar integrand of the added term separately by its Taylor
  coefficients, and use the upper bound multiplying $J_k\succeq0$.
* For a slab of width $h$ in $b$, interpolate at fractions
  $0,1/4,3/4,1$. The product of distances to the nodes is bounded
  by $h^4/64$, giving error at most $h^4 M_4/64$ times panel area.
  For sample values $f_i$ the first interior Bernstein coefficient
  is $(24f_1-8f_2-10f_0+3f_3)/9$ and the second is obtained by
  reversal. Thus multiply the accumulated quadrature error by five.
  At each Bernstein coefficient subtract the resulting matrices and
  all errors from the prices. Interval symmetric elimination checks
  positive pivots. Bernstein weights are nonnegative and sum to one.
* Stop at $t=\lfloor b_{\rm right}+8\rfloor+1$. Beyond this, $T\ge64$,
  $|W|\ge0.57$ and each factor is at most $2T^{5/2}$ in modulus.
  Use $a=b'=c=d=1$, $e=0$ there. The omitted operator costs at most
  $(36/0.57)\int_{64}^\infty T^5 e^{-T}dT<2^{-28}$, reserved in
  every matrix. As a control, the uncorrected first minus entry at
  $b=54/64$ exceeds $1.06$ even before adding this tail.

### Exterior

For $b\ge3$ use the global estimate $a=b'=c=d=1$, $e=0$.
It suffices to bound the two ordinary Grams by $L,N$.
Put $r_0=11/4$. For $r\le r_0$ the lower bound above can only decrease
if $f(b)$ is replaced by $f(3)$, since $f(3)>f(r)$. Put $t=f(r)/f(3)$.
By the arithmetic-geometric mean inequality
$
 \frac1{|1+t e^{i\theta}|}
   \le \frac12\left(1+\frac1{|1+t e^{i\theta}|^2}\right).
$
The Fourier coefficient of the right side at difference $d$ is
$(\mathbf1_{d=0}+(-t)^{|d|}/(1-t^2))/2$ by two geometric series.
Multiplying this angular majorant by each squared visible sum and
integrating gives an upper bound in matrix order, with these Fourier
coefficients multiplying the products of the radial factors.
The remaining density is $2r e^{-r^2}/((A+Br^2)f(3))$.

For $r\ge r_0$, the same squared-modulus expansion and monotonicity of
$f(r)/r$ give $|W|\ge L_0|z+b|$ with $L_0=(A+B r_0^2)f(r_0)/r_0$.
On either side let $p(r)$ denote the vector of radial factors and
$H(r)=e^{-r^2}\|p(r)\|^2/L_0$. Bounding the operator norm by trace,
the exterior contribution is at most
$
 \int_{r_0}^\infty 2rH(r)\,dr+\sup_{r\ge r_0}H(r).
$
Indeed the integral of $(1/|z+b|-1)_+$ against planar area divided by
$\pi$ is one. The Python check uses intervals of width $1/256$ for
$r\in[0,5]$. For $T=r^2\ge25$ the displayed factors have modulus at
most $2T^{5/2}$, so $H(r)\le36T^5e^{-T}/L_0$. This bound decreases
and its tail integral in $T$ is elementary. Subtract the inner
matrices and the two corresponding exterior scalar bounds from the
prices. Interval symmetric elimination checks positivity of every pivot.

### Entropy kernels

The [scalar replay](../../code/overlap-p14-codex-4db8/entropy.py)
uses the Gaussian quadrature of coupled §§4–5 with its $10^{-7}$
error bound, including the exact zero-amplitude values. At each
listed amplitude node and both endpoints of P14 it checks
$$
 d_0-0.28u\in[-0.022,-0.016],\quad
 d_2+0.14u\in[0.0057,0.0078],\quad
 x+0.17u\in[0.0075,0.0093].
$$
For fixed offsets in these intervals the left side of (5) minus the
right side is convex in $u$, being a sum of squares of affine functions,
an affine function and a nonpositive multiple of $u/(1+12u)$.
Thus it suffices to check $u=0,0.0676$ with interval offsets.
The [kernel replay](../../code/overlap-p14-codex-4db8/entropy.cpp)
checks both endpoints simultaneously. For $0\le v\le65536$ it uses
adaptive intervals in $v$ and a rectangular sum on $0\le y\le10$,
doubled by symmetry. As a control, the upper endpoint in $u$ at
$v=0$ gives $F>0.25$ even with interval offsets, so discarding
the signed term pointwise would fail. For each rectangle the two bisections retain
lower and upper bounds on the monotone inverse $X(v,Y)$. With
$P_0=R_0^2/H_0$, the derivatives of an integrand $f$ are
$P_0 f_X$ and $P_0(2P_0[f]_{X,2}+(P_0)_X f_X)$, where the second
Taylor coefficient is half the second derivative. Interval Taylor
arithmetic encloses the functions throughout each rectangle.

For each of the seven integrands, the scalar replay bounds its value,
first and second derivatives in $v$, and those derivatives multiplied
by $v$, by $10^7 e^{-(X+Y)/2}$. Indeed after removal of the Gaussian,
clear $H_0^5$ and check both signs coefficientwise against the
degree-twelve Taylor polynomial of $e^{(X+Y)/2}$. When $|y|\ge10$
or $v\ge65536$ we have $X+Y\ge100$, since otherwise
$g/(A+BT)<20$ and $v<40000$. Integration costs at most
$10^7e^{-40}\sqrt{10\pi}<10^{-8}$ per quantity. In the first case
the C++ code adds $2^{-26}$ per raw integral. In the second the
Python check uses the bounds also for the multiplied derivatives and
the monotonicity of $v e^{-12v}$ to prove (5) directly.

Finally the scalar replay adds $60u^2/16000$ to $B$ and checks a
strict margin of 25 parts per million after the amplitude interpolation
cost $\kappa(\Delta\sigma)^2/4$ of coupled §2. Use that convexity
argument for the original support problem with the odd attacks fixed,
before inserting the test defenders. At the nodes the optimized scalar
bound is convex in $t$, since $H>\operatorname{diag}(1,0)$ implies
$(H+bb^t/m_5)^{-1}_{00}<1$. Thus the endpoints suffice. This proves (1).

### Replay

From the repository root with Python, python-flint and a C++17 compiler
supporting directed rounding, run

~~~sh
cd research/higher-degree/code/overlap-p14-codex-4db8
python3 -IB entropy.py
for src in entropy prices; do
  c++ -std=c++17 -O3 -ffp-contract=off -frounding-math -pthread -Wall -Wextra -Werror "$src.cpp" -o "/tmp/p14-$src"
  "/tmp/p14-$src"
done
~~~

## Lean appendix

The two scalar steps of §5 are standalone Mathlib results. To check
the following block in a configured worktree, run from its root

~~~sh
proof=$(mktemp -d)/Support.lean
sed -n '/^~~~lean$/,/^~~~$/p' research/higher-degree/sources/overlap-p14-codex-4db8/ENTROPY.md | sed '1d;$d' > "$proof"
lake env lean "$proof"
~~~

~~~lean
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! Scalar estimates for the P14 support comparison. Agent-ID: codex-4db8, #1273. -/
namespace P14

theorem globalAction (p δ s x : ℝ) (hp : 0 ≤ p) (hd : 0 ≤ δ) :
    let e := δ ^ 2 / (p + δ);
    -p * (1 - s * x) ^ 2 - (δ - e) * s ^ 2 * (1 - x ^ 2) +
      (1 - s ^ 2) * ((p + e) * (1 - x ^ 2) + δ * x ^ 2) ≤ e := by
  dsimp only
  rcases (add_nonneg hp hd).eq_or_lt with h | h
  · have hp0 : p = 0 := by linarith
    have hd0 : δ = 0 := by linarith
    simp [hp0, hd0]
  have hid :
      -p * (1 - s * x) ^ 2 - (δ - δ ^ 2 / (p + δ)) * s ^ 2 * (1 - x ^ 2) +
        (1 - s ^ 2) * ((p + δ ^ 2 / (p + δ)) * (1 - x ^ 2) + δ * x ^ 2) =
      δ ^ 2 / (p + δ) - ((p + δ) * s - p * x) ^ 2 / (p + δ) := by
    field_simp
    ring
  exact hid.trans_le (sub_le_self _ (div_nonneg (sq_nonneg _) h.le))

theorem cappedAction (p q s x y h U D c : ℝ) (hp : 0 ≤ p) (hs : 0 ≤ s)
    (hu : 0 < U) (hy : y ^ 2 ≤ U ^ 2) (hh : h ^ 2 = (1 - s ^ 2) * (1 - x ^ 2))
    (hd : 0 < D) (he : D * (1 - s ^ 2) = 1 - s ^ 2 + p * s * (1 - s) + q * s ^ 2)
    (hc : 1 / D - p * (1 - s) ^ 2 / U ^ 2 ≤ c) :
    2 * y * h - h ^ 2 - p * (1 - s * x) ^ 2 - q * s ^ 2 * (1 - x ^ 2) ≤ c * y ^ 2 := by
  have ha := mul_nonneg (mul_nonneg hp hs) (sq_nonneg (1 - x))
  have hb : 2 * y * h - D * h ^ 2 ≤ 1 / D * y ^ 2 := by
    rw [div_mul_eq_mul_div, le_div_iff₀ hd]
    nlinarith only [sq_nonneg (D * h - y)]
  have hw : p * (1 - s) ^ 2 / U ^ 2 * y ^ 2 ≤ p * (1 - s) ^ 2 := by
    rw [div_mul_eq_mul_div, div_le_iff₀ (pow_pos hu 2)]
    exact mul_le_mul_of_nonneg_left hy (mul_nonneg hp (sq_nonneg _))
  have hx : D * h ^ 2 = (1 - s ^ 2 + p * s * (1 - s) + q * s ^ 2) * (1 - x ^ 2) := by
    rw [hh, ← mul_assoc, he]
  nlinarith only [ha, hb, hw, hx, hh, mul_le_mul_of_nonneg_right hc (sq_nonneg y)]

end P14
~~~
