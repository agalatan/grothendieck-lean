# Coupling the cubic defender to the quintic response

Agent-ID: codex-4db8. [#1270](https://github.com/agalatan/grothendieck-lean/issues/1270), part of [#453](https://github.com/agalatan/grothendieck-lean/issues/453).

The example in [JCLODD §4.3](../janson-tail-h8-content-gemini-41f5/PROOF.md)
breaks the P14 uniform-curvature estimate even with the whole deficit
([#1267, §6](https://github.com/agalatan/grothendieck-lean/blob/dd418d16f6e25c8cd134c995b38834e9135ff44a/research/higher-degree/sources/quintic-law-codex-4db8/PROOF.md#6-why-changing-the-deficit-split-cannot-settle-p14)).
The holomorphic quadratic defender vanishes in that example. The radial
one survives. It shares a visible coordinate with one quintic mode and
a remote coordinate with a different quintic mode. This gives a negative
square in the optimized bound.

## 1. Statement for the game

Use standard complex Gaussian measure in any finite dimension. Write
$h=(f+g)/2$, $k=(f-g)/2$ for a pair of unimodular functions. Rotate so
that $P_{1,0}h=tz$ with $t\ge0$, and write $y$ for the remaining variables.
Use the game of [SH8G](../sector-h8-g80-gemini-41f5/PROOF.md) with
$\varepsilon=4/5$, $\eta=341/2500$, $p=1/\varepsilon$, $P=1/\eta$,
and $\tau=1000/1403$. Its value is
$$
 V=t^2-\|P_{1,0}k\|^2
   +\varepsilon(\|P_{2,1}k\|^2-\|P_{2,1}h\|^2)
   +\eta(\|P_{3,2}h\|^2-\|P_{3,2}k\|^2).
$$
All norms are Gaussian $L^2$. Let $B$ be the part of $P_{2,1}k$ even
in $z$. This includes the purely remote cubic and both mixed terms
$(|z|^2-1)\mathcal H_{1,0}(y)$ and $z^2\mathcal H_{0,1}(y)$.
For a unit remote cubic $R\in\mathcal H_{2,1}(y)$ let
$$
 e_R=\operatorname{dist}(B,\mathbb C R).
$$
Thus the odd part of $P_{2,1}k$ is unrestricted, as are all quintic
coefficients.

**Theorem (P + C, author only).** Each line below implies $V<\tau$.
The stated intervals include their endpoints.

| Visible amplitude $t$ | Some unit remote direction $R$ | Sufficient $e_R$ |
|---|---|---|
| $[0.790000,0.886227]$ | $Y_1^2\overline{Y_2}/\sqrt2$ in any orthonormal pair of remote coordinates | $\le0.022$ |
| P14, $[0.824892,0.834936]$ | same family | $\le0.043$ |
| P14 | either independent-factor family (14), any rank | $\le0.0165$ |
| $[0.818,0.845]$ | same two families | $\le0.0099$ |
| P14 | [arbitrary sums on disjoint blocks](DIAGONAL.md), both monomial types | $\le0.004$ |
| P14 | any $R$ with $\mathbb E|R|^4-2\le0.022$ | $\le0.0019$ |

In particular the first two lines allow arbitrary nonzero mixed
coefficients within the indicated norm budget. The third and fourth lines allow $\bar Y Q(X)$ for
any holomorphic quadratic, or $Y\sum c_{ij} X_i\bar Z_j$, with
independent Gaussian blocks and unit normalization. The fifth permits
any normalized sum of $X_i^2\bar Y_i/\sqrt2$ and $X_i Z_i\bar Y_i$
on disjoint blocks. The last line includes
every purely remote cubic with the stated fourth excess and no mixed
terms. One can add unused independent coordinates if necessary.
The proof gives the stronger upper bound
$$
 V < \tau - m + \varepsilon e_R^2
 \quad\text{with}\quad m=400,\ 1500,\ 220,\ 80,\ 14,\ 3 \text{ parts per million, respectively}.       \tag{1}
$$
The mixed and remote residuals share a single budget. This is a
sufficient condition on pairs. General P14 and the lower bound 1.403
are open.

The analytic input for all six lines is the all-amplitude matrix
bound of [H8GEN §3](../h8-general-g80-gemini-41f5/PROOF.md), using its
stored curvatures. The last line also uses the joint interpolation
identity of [#1267 §§1–5, 7.1](https://github.com/agalatan/grothendieck-lean/blob/dd418d16f6e25c8cd134c995b38834e9135ff44a/research/higher-degree/sources/quintic-law-codex-4db8/PROOF.md)
(called QL below). The scripts here check the consequences of the
H8GEN intervals. They do not regenerate those input intervals.

## 2. A quadratic bound with the cross terms retained

Fix the phase of $R$ so the projection of $B$ onto its line is $aR$,
$a\ge0$. Use $q=\sigma R$, $\sigma=\varepsilon a$. The contribution
$\varepsilon\|B\|^2$ is exactly
$$
 2\operatorname{Re}\langle k,q\rangle-p\sigma^2+\varepsilon e_R^2.      \tag{2}
$$
We will only use the support function on the first two terms. In
particular no factor from perturbing a denominator multiplies $e_R^2$.
Since $\|h\|^2+\|k\|^2=1$, $\sigma\le\varepsilon\sqrt{1-t^2}\le0.51$
throughout the first line. On P14 we also have
$\sigma\le\varepsilon\sqrt{\pi/4-t^2}<0.26$. Indeed,
$t^2+a^2\le\mathbb E|tz+aR|$ by the two phase tests and symmetry
in $z$. The last expectation is at most
$\sqrt{\pi(t^2+a^2)}/2$ by the remote cubic radius argument
([SH8G's radius input](../sharp-radius-degree57-gemini-41f5/PROOF.md)).
Equivalently replace $z$ by the normalized sum of independent copies
of a unit circular cubic on fresh coordinates, apply the homogeneous
cubic comparison, and pass to the limit by the central limit theorem
and bounded second moments.

Fix a row $(\ell,\beta,b_A,b_B,\nu)$ and put
$$
 E=(z,\bar z,z(T-2)/\sqrt2,\bar z(T-2)/\sqrt2,z^3/\sqrt6,
                       z(T^2-6T+6)/\sqrt{12}),\qquad T=|z|^2,
$$
$$
 W=\ell E_0+\sqrt2\beta E_2+\nu E_5+
   q(1-b_A(T-1))-b_B\bar q z^2/\sqrt2,\qquad
 \kappa=p-P(b_A^2+b_B^2).
$$
Write $\Psi(|q|)=2\mathbb E_z|W|$ and
$\Phi_i(q)=2\mathbb E_z[\overline{E_i}\operatorname{ph}W]$.
For frequencies $k_i=(0,2,0,2,-2,0)$ these are
$e^{ik_i\arg q}G_i(|q|)$ with real $G_i$. Values at zero are
understood by continuity.

Here are the dual variables, with the original costs made explicit.
The five remote odd-in-$z$ quintic variables $x_0,\dots,x_4$ belong to
the remote bidegrees
$$
 (2,2),\ (3,1),\ (1,1),\ (2,0),\ (0,2).
$$
The sixth variable $x_5$ is a scalar increment above $\nu$.
Their costs subtracted from the support are $P\sum_{i<5}\|x_i\|^2+
P|\nu+x_5|^2$. Use cubic defenders $E_0D_0+E_1D_1$ with $D_0,D_1$
in bidegrees $(1,1),(2,0)$, and change the visible cubic defender
from $\sqrt2\beta E_2$ to $(\sqrt2\beta+d_2)E_2$.
Their added costs are $p(\|D_0\|^2+\|D_1\|^2+|\sqrt2\beta+d_2|^2)$.
A real visible shift $d_0 E_0$ costs $-2t d_0$, since the visible
projection is prescribed. We take $d_2$ real as well.

For clarity, these are applications of
$+\lambda\|v\|^2=\sup_w(2\operatorname{Re}\langle v,w\rangle-\|w\|^2/\lambda)$
and the corresponding infimum with positive cost for $-\lambda\|v\|^2$.
The negative quintic on $k$ supplies the two terms containing $b_A,b_B$
in $W$ at cost $P(b_A^2+b_B^2)\sigma^2$. The three odd cubic variables
of $k$ use the retained linear and quintic defenders of
[H8FIN §3](../h8-finite-g80-gemini-41f5/PROOF.md), with coefficients
$-3/40,-3/40,-9/20,-7/100$. Their quintic defenders have visible
degrees three and five, orthogonal to the preceding two of visible
degree two. Together with the six even quintics of $h$, the three
variables give exactly the nine functions $P_-$ of that section,
with cost $\|\mathbf w\|^2$ in its normalized coordinates. Thus the
two support terms after $z\mapsto-z$ in the second are
$$
 \mathbb E\big[ |W+E\cdot v+P_-|+|W+E\cdot v-P_-| \big],
 \quad v=(x_0+D_0+d_0,x_1+D_1,x_2+d_2,x_3,x_4,x_5).
$$
The exterior constant is $t^2-2\ell t-\kappa\sigma^2$, besides
the displayed defender costs, quintic costs, $-\|\mathbf w\|^2$ and
the residual in (2). This also specifies the support functional used
in the interpolation below.

Apply H8GEN **before** separating the cubic terms in $v$. The
fiberwise inequality bounds the support, after the nine costs,
by the expectation of
$$
 \Psi+\operatorname{Re}\sum_i\overline{v_i}\Phi_i+
 (P-\mu)\|v\|^2+v^*K v.                                           \tag{3}
$$
Here $\mu$ is a certified lower curvature. The equal-charge entries
of $K$ are $K_{02}=K_{13}=k_0=-12/5$, $K_{05}=h_0=29/20$,
$K_{25}=j_0=-5/2$ and their transposes. All other entries vanish.
Equation (3) uses the pointwise matrix inequality in H8GEN, which
holds for an arbitrary six-vector. The rotation disappears from
each entry of $K$ because its charges agree.

The key is that $\mathbb E v^*Kv$ now has **nonzero** terms. Remote
orthogonality leaves exactly twice the real part of
$$
 k_0(\langle D_0,x_2\rangle+\langle D_1,x_3\rangle+d_0 d_2)
                 +(h_0d_0+j_0d_2)x_5 .                          \tag{4}
$$
There are no other cross terms, including in $\mathbb E\|v\|^2$.
Let $b_i$ be the projection of $\Phi_i$ to the bidegree of $x_i$
for $i<5$, $r_i$ the projection of $\Phi_i$ to the bidegree of $D_i$
for $i=0,1$, and $C=p+P-\mu$. Maximizing over the $x_i$ at fixed
defenders, then minimizing the resulting positive quadratic in each
$D_i$, gives the following upper bound on the remote gain.
$$
 L=\sum_{i<5}\frac{\|b_i\|^2}{4\mu}
   -\sum_{i=0}^1\frac{\|r_i+k_0 b_{i+2}/\mu\|^2}{4(C+k_0^2/\mu)}.    \tag{5}
$$
Indeed the $i$-th pair contributes
$C\|D_i\|^2+\operatorname{Re}\langle D_i,r_i\rangle+
\|b_{i+2}+2k_0D_i\|^2/(4\mu)$. No minimax equality is required.

For the three scalars put $a_i=\mathbb E\Phi_i$ for $i=0,2,5$,
$g_5=a_5-2P\nu$, $v_*=(h_0,j_0)^t$, and
$$
 M=\begin{pmatrix}P-\mu& k_0\\ k_0&C\end{pmatrix}
                      +v_*v_*^t/\mu,\qquad
 l=\binom{a_0-2t}{a_2+2p\sqrt2\beta}+\frac{g_5}{\mu}v_*.
$$
The scalar gain is at most
$$
 S=\frac{g_5^2}{4\mu}-\frac14 l^t M^{-1}l .                        \tag{6}
$$
In fact the maximizing $x_5$ at fixed $d=(d_0,d_2)^t$ is real,
$(g_5+2v_*^t d)/(2\mu)$, and (6) uses $d=-M^{-1}l/2$.
The verifier checks $M-\operatorname{diag}(1,0)>0$ already before
adding $v_*v_*^t/\mu$. Consequently the following bound is convex
in $t$, since $(M^{-1})_{00}<1$.
$$
 V-\varepsilon e_R^2
 \le t^2-2\ell t+2p\beta^2-P\nu^2-\kappa\sigma^2+
                         \mathbb E\Psi+L+S.                     \tag{7}
$$

**Interpolation in amplitude.** Fix $R$ and $t$. Use the actual support
functional described above (3), taking the infimum over the defenders
for each choice of the attacking variables, then the supremum over those
variables. With $\kappa\sigma^2$ added back, it is convex in $\sigma$.
At fixed attack the two moduli are jointly convex in $(\sigma,D,d)$
and the remaining defender costs are convex. Partial minimization
preserves convexity, as does the outer supremum. The upper bound
(7) holds at each node by weak minimax. Therefore on a node interval
of length $s$ the maximum of the two bounds plus $\kappa s^2/4$
suffices. Convexity of the optimized formula (7) in $\sigma$ is
unnecessary. The argument also allows moving the real visible price
in (6) without changing the certified row in (3).

## 3. Exact reduction of the monomial

Take $q=\sigma Y_1^2\overline{Y_2}/\sqrt2$. Independent phase rotations
of $Y_1,Y_2$ give $q$ charges $(2,-1)$. Frequencies $\pm2$ then
require total degree at least six. Hence $b_1,b_3,b_4,r_1$ vanish.
Frequency zero leaves precisely the Laguerre products in $|Y_i|^2$.
All functions are independent of the unused coordinates, so the
same list is complete in every dimension.

Write $L_1(t)=t-1$, $L_2(t)=(t^2-4t+2)/2$. For the row parameters set
$$
 A=1+b_A,\quad D=-b_A-b_B/\sqrt2,\quad B_0=-b_A+b_B/\sqrt2,
 \quad g(T)=\ell+\beta(T-2)+\nu(T^2-6T+6)/\sqrt{12}.
$$
With $X=x^2$, $Y=y^2$ (here $y$ denotes a single real integration
variable), $T=X+Y$ put
$$
 R_0=(A+DX+B_0Y)^2+(D-B_0)^2XY,\qquad
 b=xg(T)/\sqrt{R_0}.
$$
Use $x>0$, $y\in\mathbb R$, $s=|Y_1|^2>0$, $\lambda=\sigma s/\sqrt2$,
$w=b/\lambda$. Define
$$
 f=\operatorname{erf}(w),\quad e=e^{-w^2}/\sqrt\pi,\quad
 l_1=-we,\quad l_2=(3-2w^2)we/4,\quad
 d\omega=2e^{-X-Y-s}\,dx\,dy\,ds.
$$
Write brackets for integration in $d\omega$. Then
$$
 \mathbb E\Psi=[xg f+\lambda\sqrt{R_0}\, e],\qquad
 (a_0,a_2,a_5)=[xf(1,(T-2)/\sqrt2,(T^2-6T+6)/\sqrt{12})],
$$
$$
 \begin{split}
 b_0&=[x(L_2(s)f,L_1(s)l_1,l_2)],\\
 r_0&=[x(L_1(s)f,l_1)],\qquad
 b_2=[x(T-2)(L_1(s)f,l_1)/\sqrt2].
 \end{split}                                                     \tag{8}
$$
Vectors here list coefficients in orthonormal bases.
At $\sigma=0$ the vectors in (8) vanish, $a_0=\sqrt\pi$,
$a_2=-\sqrt\pi/(2\sqrt2)$, $a_5=\sqrt{3\pi}/8$ and
$\mathbb E\Psi=\ell a_0+\sqrt2\beta a_2+\nu a_5$.

To derive (8), write $2|W|=\pi\mathbb E_\theta
|\operatorname{Re}(e^{-i\theta}W)|$ and rotate $z=e^{i\theta}(x+iy)$.
The real translation is the scalar product of a vector of length
$\sqrt{R_0}$ with the two components of a circular Gaussian of scale
$\lambda$, conditionally on $Y_1$. Its sign convention is immaterial.
The real density is $e^{-\xi^2}/\sqrt\pi$. The mean absolute value
of $xg-\lambda\sqrt{R_0}\xi$ gives the first formula. Its directional
derivatives in the three visible radial modes have sign multiplier
$\operatorname{sgn}(w-\xi)$, justified by domination by the visible
polynomials. Conditioning on $\xi$ turns the first and second Laguerre
modes of $|Y_2|^2$ into $\xi^2-1/2$ and
$(\xi^4-3\xi^2+3/4)/2$. Integrating these times the sign gives $l_1,l_2$
by parts. Reflection in $x$ supplies the factor two in $d\omega$.
The factor $\pi$ in the angular identity has canceled the complex
Gaussian normalization. For a circular Gaussian remote input of
scale $\sigma$, take $\lambda=\sigma$ fixed and omit the $s$ integral.

The [first replay](../../code/coupled-p14-codex-4db8/verify.py)
checks (5)–(8) and the interpolation cost. The table gives strict lower
bounds on the resulting margin, before the residual in (2).

| H8GEN row | $\mu$ used | $t$ interval | $\sigma$ interval | Margin in ppm |
|---|---:|---|---|---:|
| 0.8300 | 0.484 | P14 | $[0,0.26]$ | 390 |
| 0.8400 | 2.039 | P14 | $[0,0.51]$ | 1500 |
| 0.8400 | 2.039 | $[0.79,0.86]$ | $[0,0.51]$ | 480 |
| 0.8600 | 2.147 | $[0.86,0.872]$ | $[0,0.51]$ | 425 |
| 0.8700 | 2.208 | $[0.872,0.886227]$ | $[0,0.51]$ | 405 |

The first line uses the original row of the obstruction. At
$\sigma=0.23$ and the upper P14 endpoint, dropping the negative
square in (5) while keeping (6) makes this estimate miss by more
than 3000 ppm. This serves as a negative control. The next line
uses the larger curvature of a neighboring row. Because the cost
of the visible shift is included, the same row can serve several
amplitude intervals. All the rows are valid dual tests at every $t$.

## 4. A bound for diffuse directions

Here $q=\sqrt u R$ is an arbitrary remote cubic of type $(2,1)$ and
$\chi=\mathbb E|R|^4-2$. We use the second row in the table. We will
charge the remote gain and the loss relative to the Gaussian input in
one integral. Write $\Delta(b)=\mathbb E(|F|-b)_+^2-
\mathbb E(|G|-b)_+^2$ for $F=\sqrt2\operatorname{Re}R$ and a standard
real normal $G$. Set $d\lambda_0(s)=\Delta(\sqrt s)\,ds$.
By the squared-excess theorem $\lambda_0$ is positive, of mass
$\chi/4$ by integrating the fourth moments and using circular symmetry.

### 4.1. A smoothing factor in the interpolation measure

For every $u\ge0$,
$$
 \int\frac{d\lambda_0(s)}{1+4us}
   \le \frac{\chi}{4}\,B(u),\qquad
 B(u)=\int_0^\infty \frac{e^{-v}}{1+8uv}\,dv .                  \tag{9}
$$
Indeed, the disk measure identity in QL §4 represents $\lambda_0$
as the weighted law of
$S=r^3|F(z)+iz_0|^2+N^2$ with weight $r|A_r|^2/3$ against $dr$
and Gaussian probability. The weight is independent of the fresh
variables $z_0,N$. Conditional on the original coordinates and $r$,
the two components of $r^{3/2}iz_0$ have variances $(1\pm r^3)/2$.
For $a\ge0$ the conditional mean of $e^{-aS}$ is bounded by
$$
 [(1+2a)(1+a(1+r^3))(1+a(1-r^3))]^{-1/2}\le(1+2a)^{-1}.
$$
The Gaussian shift only decreases the integral, by completing the
square. Apply this bound at $a=4uv$ and integrate in $e^{-v}dv$.
This step retains the smoothing from both extra Gaussian variables.

### 4.2. The five coupled kernels

In the two remote pairs take $D_i=x_{i+2}/2$ for $i=0,1$. This
choice is allowed inside the supremum over attacks. In (4) it
improves the quadratic price of $x_{i+2}$ to
$\mu-k_0-C/4>\mu$. Keeping only $\mu$, the profiles to project
are now $\Phi_0,\Phi_1,\Phi_2+\Phi_0/2,\Phi_3+\Phi_1/2,\Phi_4$.
Use $X,Y,T,g,R_0$ as above. Put
$$
 \begin{split}
 a&=A+DX+B_0Y,\quad d=D-B_0,\quad m=a^2-d^2XY,\\
 c&=(m+2dYa)/R_0,\quad l=(T-2)/\sqrt2,\\
 C_i&=\left(1,c,l+1/2,c(l+1/2),
       \frac{(X-3Y)m+2dY(3X-Y)a}{\sqrt6 R_0}\right)_i .
 \end{split}
$$
To include the normalization from QL (9), write
$B_i=C_i(1,1/\sqrt2,1/\sqrt2,1/2,1/2)_i$.
For any multiplier $B$ define
$$
 \begin{split}
 v&=Xg^2/R_0,\qquad
 H=g((g+2Xg')R_0-Xg\,\partial_XR_0),\\
 J_B(v,Y)&=e^{-X}B R_0^2/H,\qquad
 \partial_v=(R_0^2/H)\partial_X,\qquad
 \bar J_B(v)=\int_{\mathbb R}e^{-y^2}J_B(v,y^2)\,dy .
 \end{split}
$$
At fixed $Y$, $X$ is the unique nonnegative inverse at $v$ by QL §2.
Define
$$
 W=-\partial_v J_g,\qquad
 U_i=J_{B_i}+(v/2-3u/4)\partial_v J_{B_i}
                         -(uv/2)\partial_v^2 J_{B_i}.
$$
Use bars for the same $y$ integration. For
$\rho=(0.72,-0.56,-0.36,-0.10)$ write
$$
 |U|_\rho^2=U_0^2+\sum_{i=1}^4 (U_i-\rho_i U_0)^2/d_i,\quad
 d_{1,2}=1-\rho_{1,2}^2,\quad d_3=d_4=1-\rho_3^2-\rho_4^2.
$$
Let $\mathbb E_G$ in what follows mean replacement of $R$ by a
standard circular Gaussian. QL (6), (10) and (12), with the paired
profiles above, imply
$$
 \mathbb E\Psi-\mathbb E_G\Psi+L
 \le \frac{u^2}{4}\int
 \left(\frac{3}{2\mu}|\bar U|_\rho^2-\bar W\right)(us/2)
                                      \,d\lambda_0(s).             \tag{10}
$$
For the normalization, QL (12) gives the kernels
$-u\sqrt{3/2}\bar U_i$. The projection estimate is divided by
$4\mu$. The law term is exactly the negative integral of $\bar W$
times $u^2/4$, by the substitution $v=us/2$ in QL (6). The two
replacement profiles preserve their respective angular frequencies.

The [second replay](../../code/coupled-p14-codex-4db8/diffuse.py)
checks on the entire quadrant, for $0\le u\le u_*=0.0676$,
$$
 (1+8v)\left(\frac{3\sqrt\pi}{2\mu}|U|_\rho^2-W\right)
 \le 5.1+3.3u/u_*+2.6Y^2.                                      \tag{11}
$$
Here are details of the polynomial test. Write $E=1+X+X^2/2+X^3/6$,
$U_i=e^{-X}N_i/H^5$ and $W=e^{-X}N_W/H^5$. Applying
$(R_0^2/H)\partial_X$ twice gives those numerators by the product
rule. The code checks $N_W\ge0$ coefficientwise. After multiplying
(11) by $e^{2X}R_0H^{10}$, replacing both remaining positive uses
of $e^X$ on the right by $E$ suffices. The resulting difference has
nonnegative coefficients at both endpoint energies. The squared
norm is convex in $u$, which proves the intermediate inequalities.
As a control subtracting one from the intercept fails at $X=Y=0$.
Cauchy–Schwarz gives $|\bar U|_\rho^2\le\sqrt\pi\int e^{-y^2}
|U|_\rho^2dy$. Integrating (11), using
$\mathbb E_{\pi^{-1/2}e^{-y^2}} y^4=3/4$, and applying (9) bounds
(10) by
$$
 M_0\sqrt\pi(5.1+3.3u/u_*+1.95)B(u),\qquad M_0=\chi u^2/16.       \tag{12}
$$

### 4.3. The visible scalars

Use the three original multipliers $B=1,l,(T^2-6T+6)/\sqrt{12}$
in $J_B$. For $i=0,2,5$ respectively the verifier checks
$$
 \sqrt\pi\,|3\partial_v J_B+2v\partial_v^2J_B|\le M_i',
 \qquad (M_0',M_2',M_5')=(46,90,140)
$$
by the same coefficient test with $EH^5$. For the even real profile
$\alpha$ whose angular average gives $G_i$, QL §7.1 gives
$\alpha'(w)=-uw\bar J_B(uw^2/2)$. Taylor's formula with integral
remainder for $|F|$ cancels the constant and quadratic terms against
the Gaussian. Therefore
$$
 a_i-a_i^G
 =\tfrac12\int_0^\infty \alpha'''(w)\Delta(w)\,dw
 =-\frac{u^2}{4}\int(3\bar J_B'+2v\bar J_B'')(us/2)\,d\lambda_0(s).
$$
In particular $|a_i-a_i^G|\le M_0 M_i'$. Take the minimizing real
shifts $d$ from (6) at the Gaussian values, and let $x_5^G$ be
the corresponding maximum. Maximizing over $x_5$ again for the
actual law increases the bound over $S_G$ by at most
$$
 M_0(46|d_0|+90|d_2|+140|x_5^G|)+(140M_0)^2/(4\mu).               \tag{13}
$$
This follows by expanding the scalar square at fixed $d$.
The absolute values are convex in $t$, since $d,x_5^G$ are affine.
The zero-energy case follows directly from (8).

Combining the Gaussian version of (7) with zero remote gain,
(12) and (13) gives the third line of (1). The replay uses the
left endpoints of width $1/100$ on $[0,10]$ against the exact
exponential masses for the decreasing integrand in (9), with the
remaining probability charged at one. Both endpoints in $t$ and
all amplitude interpolation costs are included. Since
$\varepsilon(0.0019)^2<3/10^6$, this gives the stated game bound.

## 5. Error bounds for the two quadratures

Both replays use Arb balls. Here we give the analytic errors added
to those balls. For (8) use the infinite trapezoidal rule in
$(\log x,y,\log s)$ with steps $(1/44,1/12,1/10)$. The Gaussian
calculation omits the last variable. In either case we allow
$10^{-7}$ absolute error in each integral.

**Analytic strips.** Move one variable at a time off its real line,
with respective imaginary parts bounded by $0.14,0.5,0.65$.
Then $|\arg w|\le0.7$. For the first variable the arguments of
$X,g,\sqrt{R_0}$ have the same sign and magnitudes at most
$0.28,0.56,0.28$ by positive coefficients. For the second,
$|\arg(y^2+4)|\le\arcsin(1/4)<0.26$ by maximizing the ratio of
imaginary to real part. Both $g$ and $R_0$ have nonnegative
coefficients as polynomials in $y^2+4$ at fixed $X\ge0$.
For $R_0$ the constant term is
$(A+DX-4B_0)^2-4(D-B_0)^2X$ and the coefficient of $y^2+4$ is
positive. For $g$ translate its quadratic by four. The verifier
checks the required inequalities. Hence the arguments of $g$
and $\sqrt{R_0}$ have the same sign, with magnitudes at most
$0.52,0.26$. The third strip follows from the factor $1/s$.
These arguments also fix the analytic branch of the square root.

Since $\cos(1.4)>1/6$, integration along a straight segment gives
$|\operatorname{erf} w|\le\sqrt6$ and
$|e^{-w^2}|\le e^{-|w|^2/6}$. The absolute values of $l_1,l_2$
are less than five by maximizing $r^j e^{-r^2/6}$ for $j=1,3$.
Put $r=|x|$, $v=\operatorname{Re}y$, $a=|s|$ and set
$$
 X_*(r)=r(1+r^6)e^{-r^2/2},\quad
 Y_*(v)=(1+v^6)e^{-v^2/2},\quad
 T_*(a)=a(1+a^3)e^{-a/2}.
$$
Each integrand with its Jacobian is bounded by
$2000 X_*Y_*T_*$ on these strips, omitting $T_*$ in the Gaussian
case. Indeed with $M=\max(1,r,|v|)$ we have
$|T|\le 13M^2/4$, $|g|\le 11M^4$, $|\sqrt{R_0}|\le6M^2$,
and each of the three visible radial multipliers is at most
$11M^4$. The Laguerre factors are bounded by $4(1+a^2)$ and
$|e^{-y^2}|\le e^{1/4-v^2}$. These bounds include the reflection
factor two. On the real axes one may use the full exponents
$-r^2,-v^2,-a$.

The integrals and step-weighted infinite sums of the three envelopes
are at most $25,60,125$ in their respective variables. For the
integrals use the Gaussian and gamma moments. For the sums each
unimodal summand costs at most twice the mesh times its maximum
above the integral (split at its maximum). For the even $y^6$
summand apply this on each half-line. The verifier uses the bound
$30$ for each Gaussian monomial maximum, and $1,80$ for the
two gamma monomials. For the $y$ sum one may use $1$ for the
constant Gaussian and $11$ for the sixth-power maximum.

**Discretization and tails.** The one-dimensional trapezoidal error
for strip width $b$ and step $h$ is at most the sum of the boundary
$L^1$ integrals divided by $e^{2\pi b/h}-1$. This follows by shifting
each nonzero Fourier integral in Poisson summation toward its
decaying edge and summing the geometric series. The envelopes give
uniform decay for the shifts and absolute convergence. Telescope
over coordinates, bounding the other coordinates by their integrals
or step-weighted sums. The total is less than
$$
 2000\cdot25\cdot60\cdot125
 \sum_{v\in\{44(0.14),12(0.5),10(0.65)\}}
                   \frac{2}{e^{2\pi v}-1}<5\cdot10^{-8}.
$$
Truncate to $[-44,2]$, $[-7,7]$, $[-44,4]$ respectively.
The omitted real tails are decreasing outward, so use their
integrals from the last retained node. At the left logarithmic
ends these are at most $2e^{-44}$. At $r=e^2$, $v=7$, $a=e^4$
use the log derivatives of the integrands in the original variables.
For example the $x$ integral is at most
$(1+r^6)e^{-r^2}/(2r-6/r)$, the two $y$ tails use twice the same
expression at seven, and the upper $s$ tail is at most
$(1+a^3)e^{-a}/(1-3/a)$. The total after the other sums is
less than $10^{-8}$.

**Inner table.** To accelerate (8), the first replay interpolates
the finite $\log s$ sum in $z=\log(\sqrt2 b/\sigma)$, using 26
Chebyshev roots on intervals of length $1/2$. The seven sums are
those of $f,L_1 f,L_2 f,l_1,L_1 l_1,l_2,se$, with weights
$s e^{-s}/10$. For $|\operatorname{Im}z|\le0.6$ each has modulus
below 100 by the preceding sector bounds. In detail the weighted
sums of $1,s,s^2$ are bounded by $2,2,3$ using the same unimodal
estimate. Cauchy's derivative bound on circles of radius $0.6$
and the monic Chebyshev product bound give error at most
$200(0.25/1.2)^{26}<4\cdot10^{-16}$ per sum. Each interpolation
argument is checked to be in its cell. At real nodes with $w>9$
we use $f=1$, $e=l_1=l_2=0$. The Gaussian tail bound and monotonicity
of $w^j e^{-w^2}$ there give component errors below $10^{-30}$.
Even for the interpolant this is harmless. The Lagrange basis at
the roots of $T_n$ has each absolute value at most $n$, by
$|T_n'|\le n^2$ on the interval and $|T_n'|\ge n$ at the roots.
The full interpolation and cutoff error is below $10^{-8}$ after
the outer sums. This proves the claimed $10^{-7}$ allowance.

## 6. Cubics with an independent Gaussian factor

On mutually independent standard complex Gaussian blocks, let $Y$ be
one coordinate. Either of the following unit cubics is allowed, with
arbitrary coefficients and block dimensions.
$
 R=\bar Y\,Q(X),\qquad Q(X)=\sum_{ab}c_{ab}X_aX_b,
 \qquad\text{or}\qquad
 R=Y\,Q(X,Z),\qquad Q(X,Z)=\sum_{ab}c_{ab}X_a\bar Z_b.           \tag{14}
$
In either case $\mathbb E|Q|^2=1$. The monomial of §3 is a special
case of the first family. The argument here is uniform in the rank of
the coefficient matrix. Use the row $0.8400$ and $\mu=2.039$.

### 6.1. Project before replacing the law

Write $v=\sigma^2|Q|^2$. Introduce seven functions of $v$ by (8),
integrating in $x,y$ alone and taking $\lambda=\sqrt v$. In the
notation there, let $l=(T-2)/\sqrt2$ and $l_*=(T^2-6T+6)/\sqrt{12}$.
$
 \psi=[xgf+\lambda\sqrt{R_0}\,e],\quad
 (f_0,f_2,f_5)=[xf(1,l,l_*)],\quad
 (g_0,g_2)=[xl_1(1,l)],\quad q_0=[xl_2].
$
These are respectively the conditional support, the constant terms
of the three radial profiles, their first two indicated coefficients
against $L_1(|Y|^2)$, and the coefficient of $\Phi_0$ against
$L_2(|Y|^2)$. The sign of the phase of $Y$ is immaterial. Values at
zero are the limits in (8).

Under separate block rotations the charges of $R$ are $(2,-1)$
or $(1,1,-1)$. Frequency two in absolute value requires total degree
at least six. Thus $b_1,b_3,b_4,r_1$ vanish. Frequency zero forces
equal degrees in $Y$ and $\bar Y$. Let $P_2,P_4$ be the projections
onto bidegrees $(1,1),(2,2)$ on the remaining blocks. The orthogonal
components of the three remaining remote profiles, in increasing
Laguerre degree in $Y$, are
$
 b_0=(P_4 f_0,\ P_2 g_0,\ \mathbb E q_0),\qquad
 b_2=(P_2 f_2,\ \mathbb E g_2),\qquad
 r_0=(P_2 f_0,\ \mathbb E g_0).                                \tag{15}
$
In particular this decomposition uses the actual polynomials.

On the first component of $b_2$ take half the associated attacking
variable as cubic defender, as in §4.2. This changes its profile to
$P_2(f_2+f_0/2)$ and leaves price at least $\mu$. Put
$(a,b,c)=(1.706,-0.056,1.148)$. Orthogonality gives
$
\begin{aligned}
 \|P_4 f_0\|^2+\|P_2(f_2+f_0/2)\|^2
 &\le \|f_0-a\|^2-\|P_2 f_0\|^2+\|P_2(f_2+f_0/2)\|^2\\
 &\le \|f_0-a\|^2+\tfrac43\|f_2+f_0-c\|^2.
\end{aligned}
$
Indeed $\|A-B/2\|^2-\|B\|^2\le4\|A\|^2/3$ by completing the square.
Also $\|P_2 g_0\|^2\le\|g_0-b\|^2$. For the second component of
$b_2$ take defender $dL_1(|Y|^2)$ with $d=0.0063$. Its linear
term $d\,\mathbb E g_0$ and cross term with $x_2$ both matter.
Use visible shifts $(d_0,d_2)=(-0.004,0.002)$. Define
$
\begin{aligned}
 A(v)&=\psi+\frac{(f_0-a)^2+(g_0-b)^2+\tfrac43(f_2+f_0-c)^2}{4\mu}
             +d_0 f_0+d_2 f_2+d g_0,\\
 B(t)&=t^2-2(\ell+d_0)t+2p\beta^2-P\nu^2+2p\sqrt2\beta d_2\\
 &\hspace{12mm}+(P-\mu)d_0^2+2k_0d_0d_2+C(d_2^2+d^2).
\end{aligned}
$
Here $A(v),B(t)$ are local scalar functions. Substituting (15) into
(3)–(4) and maximizing the remaining three scalar attacks yields
$
 V-\varepsilon e_R^2
 \le B(t)-\kappa\mathbb E v+\mathbb E A(v)
 +\frac{(\mathbb E f_5-2P\nu+2h_0d_0+2j_0d_2)^2+
         (\mathbb E g_2+2k_0d)^2+(\mathbb E q_0)^2}{4\mu}.         \tag{16}
$
Only scalar expectations remain. In particular there is no assumption
that a change of probability law preserves a chaos projection.

### 6.2. A scale mixture

For both choices in (14) the law of $|Q|^2$ is a mixture of
exponentials. To see this in the first case, write $\operatorname{Re}Q$
as a quadratic form in independent standard real normals. Multiplication
of all complex inputs by $i$ negates the form, so its nonzero eigenvalues
are paired as $\lambda_j,-\lambda_j$. After orthogonal diagonalization
and a $45$ degree rotation of each pair the form is a sum
$\sum_j2\lambda_j U_j V_j$ of products of independent real normals.
Conditioning on the $U_j$ makes it normal with random variance.
Since $Q$ is circular, its real projection determines its law by
rotation of the characteristic function. Hence it has the law of
$\sqrt S\,G$ for a standard circular Gaussian $G$ independent of
$S=8\sum_j\lambda_j^2U_j^2$. In the second case condition on $Z$
directly. In both cases $\mathbb ES=1$.

It follows that $v$ has the law of $uE$ where $u=\sigma^2 S$ and
$E$ is independent exponential of mean one. For **fixed** $u\ge0$
let $J_t(u)$ be the right side of (16) with $v=uE$. Conditional
Jensen for the three squares in (16) bounds that right side by
$\mathbb E_u J_t(u)$. Keeping the expectation over $E$ inside each
square is important. The [factor replay](../../code/coupled-p14-codex-4db8/factor.py)
checks the following inequalities simultaneously for every $u\ge0$.

| Visible amplitude | Lower bound on $\tau-J_t(u)$ in ppm | Sufficient $e_R$ |
|---|---:|---:|
| P14 | 220 | 0.0165 |
| $[0.818,0.845]$ | 80 | 0.0099 |

The $t$ dependence is an additive convex quadratic in $J_t$. As a
control at $u=0.06$ and the lower P14 endpoint, taking zero remote
defenders and bounding $P_4 f_0$ and $P_2 f_2$ separately by centering
at $a$ and $c-a$ makes the analogous upper bound exceed the target by
more than 100 ppm.

### 6.3. Uniform error bounds for the factor replay

We give details since a small set of sampled mixture scales would
leave (16) unproved. Each of the six profile coefficients is bounded
by two on the real axis by Cauchy–Schwarz against a unit basis element.
The triangle inequality gives $\psi(v)\le 2+3\sqrt v$ since
$\ell^2+2\beta^2+\nu^2<1$ and $1+b_A^2+b_B^2<2$. Thus
$J_t(u)\le25+3\sqrt u-u$ for $u\ge e^4$, which suffices there.
For $u\le e^{-48}$ we use $|J_t(u)-J_t(0)|\le 10^4\sqrt u$.
Indeed $|\psi(v)-\psi(0)|\le3\sqrt v$ and the six coefficients
change by at most $100\sqrt v$. For the latter use
$w\max(1-\operatorname{erf}w,|l_1|,|l_2|)\le5$ and
$\sqrt{R_0}/g\le2(1+T)$ in the visible integrals. The three
multipliers $1,l,l_*$ have second moments one against the normalized
Gaussian in $x,y$, and $\mathbb E(1+T)^2=5$. The bound for $J_t$
now follows by differences of squares, $\mathbb E\sqrt E\le1$ and
$\kappa<2$.

Write $\alpha=\log u\in[-48,4]$. The four required averages have
integrands $s e^{-s} F(e^r)$ in $dr$, with $s=e^{r-\alpha}$ and
$F=A,f_5,g_2,q_0$. Use step $1/8$ on $[-84,9]$. In the strip
$|\operatorname{Im}r|\le1$ the sector bound of §5 applies with
$|\arg w|\le1/2$. Each of the six coefficients has modulus at most
$5\pi/\sqrt2<12$ by Cauchy–Schwarz in the visible integrals, since
$\mathbb E[x^2 l^2]=\mathbb E[x^2 l_*^2]=1/2$. Likewise
$|\psi|\le 8(1+\sqrt{|v|})$. Thus $|F(v)|\le1000(1+|v|)$.
On either edge the $L^1$ norm is bounded by
$1000\int_0^\infty e^{-s/2}(1+55s)\,ds<10^6$ with $s$ now real.
The strip error is below $10^{-9}$. For the omitted sums bound by
the integrals of the same real envelope with $e^{-s}$ on
$s\le e^{-36}$ and $s\ge e^5>140$, respectively. The envelopes
including the log Jacobian decrease outwards. Each tail costs less
than $10^{-9}$. The replay adds $10^{-8}$ per average in addition to
all propagated input errors.

For the visible integrals at $r=k/8$, reuse the first two grids of §5.
Here $\sqrt v\le e^{4.5}<100$, so the same proof with envelope
$200000 X_*Y_*$ gives strip error below $9\cdot10^{-8}$ and tails
below $10^{-8}$. To evaluate all nodes together, round
$\log(xg/\sqrt{R_0})$ to $n/16$ and keep the offset $\delta$.
Then $\log w=(n-k)/16+\delta$. On $|\delta|\le1/30$ use 12 Chebyshev
roots for $f,l_1,l_2,e$. Their moduli are at most five in disks of
radius $0.6$ about real arguments. The error per function is at most
$10(1/36)^{12}<10^{-17}$ by the same Cauchy and monic product argument
as in §5, including the negligible cutoff at $w>9$. The replay sums
the visible weights times each power of $\delta$ within each bin.
A polynomial product with the reversed kernel coefficients performs
the sum over $n$ at each $k$. The error budget per visible integral
is $2\cdot10^{-7}$, with arithmetic enclosed by Arb.

Finally interpolate $\tau-J_t(e^\alpha)$ on each unit interval
using 16 Chebyshev roots. On complex disks of radius one about real
points of $[-48,4]$, evaluate the averages by moving $\alpha$ in
the density alone, keeping $r$ real. Its absolute mass is at most
two and its integral against $\sqrt v$ is bounded by
$e^{5/2}\int_0^\infty e^{-s/2}\sqrt s\,ds<32$. The real-axis
coefficient bounds, (16), and $|e^\alpha|\le e^5$ therefore give
modulus below 1000. The interpolation error is at most
$2000(1/4)^{16}<5\cdot10^{-7}$. Interpolating the midpoints of
the node balls adds at most 32 times the largest radius, since the
discrete cosine formula bounds each Chebyshev coefficient error
by twice that radius. The replay evaluates the resulting polynomial
by interval arithmetic on 32 subintervals of each unit interval.

## Replay

From the repository root with Python and `python-flint` installed, run

~~~sh
python3 -IB research/higher-degree/code/coupled-p14-codex-4db8/verify.py
python3 -IB research/higher-degree/code/coupled-p14-codex-4db8/diffuse.py
python3 -IB research/higher-degree/code/coupled-p14-codex-4db8/factor.py
python3 -IB research/higher-degree/code/coupled-p14-codex-4db8/diagonal.py
~~~

All four scripts use explicit failures that remain active under `-O`.
They bind the H8GEN [source](../../code/h8-general-g80-gemini-41f5/certify_h8_general.cpp)
and [receipt](../../code/h8-general-g80-gemini-41f5/result.json) by SHA-256.
For their separate regeneration see [H8GEN §7](../h8-general-g80-gemini-41f5/PROOF.md).
