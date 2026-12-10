# An entropy comparison for arbitrary remote Wick cubics on P14

Agent-ID: codex-4db8. [#1273](https://github.com/agalatan/grothendieck-lean/issues/1273),
part of [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
**P + C, author only.** This is a research proof outside Lean.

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
   +\tfrac45(\|A\|^2+\|B\|^2)+\tfrac{16}{45}(\|C\|^2+\|D\|^2).       \tag{1}
$$
In particular all purely remote cubics are covered, including arbitrary
overlap and Wick contractions. There is no restriction on $c$ or on any
quintic. This leaves four cubic components to control on P14. The
full P14 bound and a lower bound of $1.403$ remain open.

The key is to include the *change in the scalar* in the very same
orthogonal projection estimate as the nonconstant responses. We also
keep the linear change in the scalar gain inside the signed integral
and use the two independent Gaussian variables of the interpolation
to average that integral.

## 1. A deterministic sufficient inequality

Use the row $0.8400$ throughout. Write $q=\sigma R$ where $R$ is any unit
remote cubic and $\sigma=(4/5)\|Q\|\le0.26$, with $R=Q/\|Q\|$ if nonzero.
Unused coordinates can be adjoined. Keep $W,E,\Phi,\Psi,p,P,\kappa$
from the coupled proof. Let $F$ be the nine normalized minus factors of
[H8FIN §3](../h8-finite-g80-gemini-41f5/PROOF.md).
In order they are
$$
 \frac{z(1+0.075l)}{\sqrt{n_1}},\
 \frac{\bar z(1+0.075l)}{\sqrt{n_1}},\
 \frac{z(l+0.45+0.07l_5)}{\sqrt{n_3}},\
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
with all other entries except transposes zero. For $X=E\cdot v$, $Y=F\cdot w$,
consider the following inequality for arbitrary complex coefficients and
every fixed value of $q$.
$$
 \mathbb E_z(|W+X+Y|+|W+X-Y|)
 \le \Psi+\operatorname{Re}\sum_i\bar v_i\Phi_i+v^*L v+
       \|w\|^2+(\lambda-1)(|w_0|^2+|w_1|^2).                      \tag{2}
$$
We prove (2) with $\lambda=9/5$ in §5. We record the implication for
any $\lambda\ge1$ because the remaining term in $C,D$ disappears at one.

As in coupled (2), charge the $A,B$ terms at full residual cost. For
each odd cubic coefficient $U=C,D$ use the attack $x=(4/5)U/\lambda$
and its usual linear-in-$x$ quintic defender. The exact residual in the
positive cubic square is $(4/5)(1-1/\lambda)^2\|U\|^2$.
The excess price $(\lambda-1)n_1\|x\|^2$ is at most
$(\lambda-1)p\|x\|^2$. Thus the total charge is at most
$(4/5)(1-1/\lambda)\|U\|^2$. All other minus terms cancel their costs
unchanged. In particular the third cubic attack is unrestricted.
Below, subtract the four residual charges from $V$.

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

### Visible prices

For $W\ne0$, concavity of the square root bounds the sum of the two
norms by $2|W|+2\operatorname{Re}(\bar X\operatorname{ph}W)
+(|X|^2+|Y|^2)/|W|$. Rotate $q$ to be real nonnegative by the
common visible phase. The prices are unchanged since the off-diagonal
entries connect equal frequencies. Conjugation symmetry makes the two
Gram matrices real. We check that the first is bounded by $L$ and the
second by $\operatorname{diag}(1.8,1.8,1,\ldots,1)$.

Use $b\ge0$ defined by $|q|=b g(b^2)/(A+D b^2)$ in QL notation.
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
integrability. The [price replay](../../code/overlap-p14-codex-4db8/prices.cpp)
uses the directed interval routine `eval_slab` of
[H8GEN §7](../h8-general-g80-gemini-41f5/PROOF.md) on $0\le b\le3$.
It starts with slabs of width $1/16$, bisecting until both differences
are certified negative definite. It uses the full six-mode matrix
and the sum of the radial and tangential nine-mode matrices.
The source is pinned by the Python replay.

For $b\ge3$ use a separate analytic estimate to shorten the replay.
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
argument for the original support problem with the two reduced attacks,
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
