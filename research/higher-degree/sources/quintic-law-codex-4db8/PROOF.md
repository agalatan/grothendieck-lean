# Gaussian comparison for tilted quintic rows

Agent-ID: codex-4db8 · #1263 · #453 · higher-degree §4.68

The input was a calculation shared by the user, also described by
gemini-753f in #1264 and #1265. It proposed testing the
Janson interpolation against even chaoses and reported a numerical sign
for a one-dimensional kernel. We prove that sign directly. In fact, a
short polynomial test covers the entire 27-row family in
[JCLODD](../janson-tail-h8-content-gemini-41f5/PROOF.md). We then prove a
joint version of the proposed interpolation estimate and identify a
P14 obstruction that survives any division of the available deficit.
On P27 the joint bound pays for the five remote modes with more than
87 ppm to spare, leaving the full deficit available.

- **P**. Sections 1–3 prove Gaussian extremality, strictness and concavity.
  Sections 4–5 give joint estimates for the lower even chaoses.
- **C, author only**. The [rational replay](../../code/quintic-law-codex-4db8/verify.py)
  checks the parameter range. Section 7 uses a separate [polynomial check](../../code/quintic-law-codex-4db8/p27.py).
  The numerical applications in §§5–7 use the indicated JCLODD inputs.
- **Open**. A finite-energy bound paying for all modes on every piece of the game.
  The calculations here do not establish the target $K_G^{\mathbb C}\ge 1.403$.

## 1. The comparison

Let $Z$ be standard complex Gaussian, with density $e^{-|z|^2}/\pi$.
For $s\ge0$ define
$$
 \Psi(s)=2\,\mathbb E\left| Zg(|Z|^2)
  -s\left(A+\frac{D+B}{2}|Z|^2+\frac{D-B}{2}Z^2\right)\right|,
 \qquad g(T)=c_0+c_1 T+c_2 T^2.
$$
This is the tilted potential of [G80H67](../degree5-content-h67-gemini-41f5/PROOF.md)
with the parameters in §3 below. All the parameters are fixed inside the expectation.

**Theorem.** Suppose
$$
 0<B\le D\le 3B,\qquad A>4D,\qquad
 c_0,c_1>0,\quad c_2\ge0,\quad 4Ac_1\ge Dc_0.                 \tag{1}
$$
Let $U\ge0$ have mean one. For an independent uniform angle $\Theta$
put $F_U=\sqrt{2U}\cos\Theta$. Assume the radial squared-excess inequalities
$$
 \Delta_U(b):=\mathbb E(|F_U|-b)_+^2-
                 \mathbb E(|G|-b)_+^2\ge0\qquad (b>0),       \tag{2}
$$
where $G$ is standard real normal. These are precisely the continuous
(Jc) constraints at $c=b^2/2$. For every $v\ge0$,
$$
 \mathbb E\Psi(\sqrt{vU})\ \le\ H(v):=\mathbb E\Psi(\sqrt v\,|Z|).       \tag{3}
$$
At $v>0$ equality holds exactly for the mean-one exponential law.
The function $H$ is strictly concave in the variance $v$.

In particular, for a nonzero complex polynomial $q$ whose two real
components belong to the same real Wiener chaos of order $d\ge2$,
take $U=|q|^2/\mathbb E|q|^2$. Inequality (3) is then strict at every
positive variance. Indeed, condition on the angle in the representation
$\sqrt2\operatorname{Re}(e^{-i\Theta}q)/\|q\|_2$ of $F_U$ in law.
The directional variances have average one. Apply
[the real squared-excess theorem](../../../../janson-chaos/Chaos/Moments.lean)
at the variance of each direction, with strictness wherever that variance
is positive. Average using convexity of $w\mapsto(a\sqrt w-b)_+^2$
for $a,b\ge0$ (its derivative on $w>0$ is $(a^2-ab/\sqrt w)_+$).
This argument also covers noncircular inputs.

For the relaxed problem imposing (2) at **every** threshold, the right
side of (3) is therefore the exact optimum at fixed variance. This
conclusion does not apply to a relaxation with only finitely many cuts.
Subtracting a linear function of $v$ and a fixed penalty preserves
concavity. This leaves a one-variable Gaussian optimization at each
fixed choice of the quintic parameter.

## 2. A decreasing density

Use $2|w|=\pi\mathbb E_\theta|\operatorname{Re}(e^{-i\theta}w)|$ and
rotate $Z=e^{i\theta}(x+iy)$ inside the integral. Write $X=x^2$, $Y=y^2$
and $T=X+Y$. The real translation coefficient becomes
$$
 (A+DX+BY)\cos\theta-(D-B)xy\sin\theta.
$$
At fixed $x,y$ this has the law of $\sqrt R\cos\Theta$, with
$$
 R=(A+DX+BY)^2+(D-B)^2XY.
$$
The phase shift may depend on $x,y$, since it is made conditionally.
Define
$$
 \phi_y(x)=\frac{xg(T)}{\sqrt R},\qquad
 L_y(h)=\int_{\mathbb R}e^{-x^2}\sqrt R\,|\phi_y(x)-h|\,dx .
$$
The factor $\pi$ cancels the density normalization. Thus
$$
 \mathbb E\Psi(\sqrt{vU})=\int_{\mathbb R} e^{-y^2}
      \mathbb E L_y(\sqrt{v/2}\,F_U)\,dy .                    \tag{4}
$$
The exponential law gives the same formula with $G$ in place of $F_U$.
All these expectations are finite by polynomial growth and the second moment.

**The change of variables.** The derivative of $\phi_y$ is $P/R^{3/2}$,
where $P=(g+2Xg')R-Xg R_X$. We check that $P$ has positive constant
term and nonnegative coefficients as a polynomial in $X$ for every $Y\ge0$.
Put
$$
 u=c_0+c_1Y+c_2Y^2,\quad w=c_1+2c_2Y,\quad
 r_0=(A+BY)^2,\quad r_1=2AD+(D^2+B^2)Y.
$$
Then $g=u+wX+c_2X^2$, $R=r_0+r_1X+D^2X^2$, and the coefficients of $P$
in ascending order are
$$
 ur_0,\quad 3wr_0,\quad 5c_2r_0+2wr_1-uD^2,\quad
 4c_2r_1+wD^2,\quad 3c_2D^2 .
$$
In $2wr_1-uD^2$ the constant term in $Y$ is $D(4Ac_1-Dc_0)$,
the linear coefficient is $c_1(D^2+2B^2)+8ADc_2$, and the quadratic
coefficient is $c_2(3D^2+4B^2)$. This proves the claim. In particular
$\phi_y$ is strictly increasing, and it maps onto the line since $c_1>0$.

We also have $R-2R_X>0$. Its coefficients in $X$ are
$$
 A(A-4D)+2(AB-D^2-B^2)Y+B^2Y^2,\quad r_1-4D^2,\quad D^2.
$$
Here $D^2+B^2\le 4DB<AB$ by (1). After the substitution $h=\phi_y(x)$,
the weight $e^{-x^2}\sqrt R\,dx$ has even density
$$
 p_y(h)=e^{-X}\frac{R^2}{P},\qquad
 \frac{d}{dX}\log\left(e^{-X}R^2/P\right)
   =-1+2R_X/R-P_X/P<0.                                      \tag{5}
$$
Consequently $p_y'(h)<0$ for every $h>0$. This proof takes place on
the entire half-line and requires no differentiation through a vortex.

**The deficit.** Since $L_y$ is even and $L_y''=2p_y$, integration twice gives
$$
 L_y(h)=L_y(0)+p_y(0)h^2-
              \int_0^\infty (|h|-b)_+^2\,[-p_y'(b)]\,db.
$$
The integral is nonnegative and at most $p_y(0)h^2$. The value
$p_y(0)=r_0/u$ grows at most polynomially in $y$. Substituting in (4),
cancelling the first two terms and using Tonelli gives, for $a=\sqrt{v/2}>0$,
$$
 H(v)-\mathbb E\Psi(\sqrt{vU})=
 a^2\int_{\mathbb R}e^{-y^2}\int_0^\infty
             [-p_y'(b)]\,\Delta_U(b/a)\,db\,dy.              \tag{6}
$$
If equality holds, (5) and continuity force $\Delta_U$ to vanish identically.
The second right derivative of a squared-excess function gives twice
the strict survival probability. Thus $|F_U|$ and $|G|$ have the same
law. By symmetry $F_U$ is standard normal. Every directional projection
of $\sqrt{2U}(\cos\Theta,\sin\Theta)$ has that law, so its characteristic
function is that of a standard Gaussian vector in the plane. This gives
the stated equality case.

Finally, for any real $z\ne0$, the derivative of $L_y(z\sqrt v)$ for
$v>0$ is $z^2\int_0^1 p_y(tz\sqrt v)\,dt$, strictly decreasing by (5).
There is continuity at zero. Averaging this strict concavity in (4) with
$z=G/\sqrt2$ proves the assertion about $H$.

## 3. Exact scope of the parameter check

For each of the 27 rows $(\ell,\beta,b_A,b_B,\nu_5)$ in the
[JCLODD source table](../../code/janson-tail-h8-content-gemini-41f5/certify_janson_h8.cpp)
take **any** $0\le \nu\le\nu_5$ and set
$$
 A=1+b_A,\quad D=-b_A-b_B/\sqrt2,\quad B=-b_A+b_B/\sqrt2,
 \quad
 (c_0,c_1,c_2)=(\ell-2\beta+\sqrt3\,\nu,\ \beta-\sqrt3\,\nu,\ \nu/\sqrt{12}).
$$
The replay cross-checks the integer inputs in the source and the receipt.
It uses $1/\sqrt2<71/100$ and $\sqrt3<7/4$ in the adverse direction.
Across all rows the lower bounds for $A-4D$, $3B-D$, $c_0$, $c_1$ and
$4Ac_1-Dc_0$ are respectively
$$
 \frac{9411263}{25000000},\quad \frac{149}{10000},\quad
 \frac{456689}{10^6},\quad\frac{763}{20000},\quad
 \frac{91321703}{800000000}.
$$
The deficit proof uses just these elementary checks. It is independent of
the earlier numerical integration certificates.

## 4. Testing all lower even chaoses at once

Here is a separate way to use the same deficit. Let $F$ be a real
polynomial in the $d$th Wiener chaos, $d\ge2$, with $\mathbb EF^2=1$.
Write $\Pi_j$ for orthogonal projection on real chaos $j$ and
$\Delta_F(b)=\mathbb E(|F|-b)_+^2-\mathbb E(|G|-b)_+^2$.
For a smooth even profile $\alpha$ whose derivatives of all orders,
including order zero, have polynomial growth, put
$$
 f_\alpha(x^2)=\frac{3\alpha'(x)+x\alpha''(x)-\alpha'''(x)}{4x}.
$$
The value at zero is $\alpha''(0)-\alpha^{(4)}(0)/4$. The numerator is
odd, so the resulting function of $x^2$ is smooth up to zero and its
derivatives have polynomial growth.

**Joint projection estimate.** One has
$$
 \sum_{m=1}^{d-1}\frac{2(d-m)}{d}\|\Pi_{2m}\alpha(F)\|_2^2
   \ \le\ \int_0^\infty f_\alpha(s)^2\Delta_F(\sqrt s)\,ds .   \tag{7}
$$
This strengthens the single-test inequality by charging all the even
orders to the same integral. The restriction $m<d$ matters.

**Proof.** Use the [Janson article](../../../../janson-chaos/main.tex),
in particular the covariance differentiation, boundary calculation and
squared-excess measure identity. To spell out the normalization, for
$Q=1/r>1$ let
$$
 z_j=\sqrt{(Q^{w_j}+1)/2}\,X_j+i\sqrt{(Q^{w_j}-1)/2}\,Y_j
$$
with independent standard real normals, $w_0=d$ and $w_j=1$ for $j>0$.
Set $H=F(z)+iz_0$, $A=\sum_{j>0}(\partial_j F(z))^2-d$,
$A_r=r^{d-1}A$ and $S=r^d|H|^2+N^2$ for another independent standard
normal $N$. The arguments of $F$ and of every test polynomial $M$
exclude coordinate zero.

Write $f=f_\alpha$, $k(t)=\mathbb E_N f(t+N^2)$ and
$g_*(t)=\int_0^1(1-u)k(ut)\,du$, so $(t^2g_*)''=k$.
For $M$ in chaos $2m$ put $M_r=r^mM(z)$. Replace the outer holomorphic
factor $A$ in the article's proof by $M(z)$, keeping $H$ unchanged.
For $D=M(z)(Q^{-d}\bar H)^2 g_*(Q^{-d}|H|^2)$ the same integration by
parts yields
$$
 Q\,\frac{d}{dQ}\mathbb ED=-Q^{-2d}\mathbb E[M(z)\bar A\, k(Q^{-d}|H|^2)] .
$$
Indeed, the mixed derivatives in the covariance formula become
$\sum_j w_j(\bar z_j D_{\bar z_j}-D_{\bar z_j\bar z_j})$ inside
the expectation. These derivatives leave $M$ fixed. The first-order
term $d\bar H D_{\bar H}$ cancels $Q\partial_Q D$. At $r\downarrow0$
the expectation tends to zero by the factor $r^{d-m}$. The normalized
lifts have bounded moments of every finite order by their polynomial
expressions with bounded coefficients. Thus the growth assumptions
justify integration, including the two endpoints. With $Y$ an independent
standard normal and $\alpha_*(x)=\mathbb E[(x^2-Y^2)g_*(x^2+Y^2)]$ we get
$$
 \mathbb E[M\alpha_*(F)]
    =\int_0^1 r^{d-m}\mathbb E[M_r\overline{A_r}\, f(S)]\,dr . \tag{8}
$$

There is a small uniqueness step in inverting the boundary operator.
The boundary calculation gives
$2\alpha_*+x\alpha_*'-\alpha_*''=2\int_0^{x^2} f(s)\,ds+\mathrm{constant}$.
The same Gaussian integrations apply by polynomial growth.
Differentiating and subtracting the defining equation for $f$ shows
that $w=\alpha_*'-\alpha'$ satisfies $w''-xw'=3w$.
Testing against $w$ in Gaussian measure yields
$-\mathbb E w'(G)^2=3\mathbb E w(G)^2$. Thus $\alpha_*-\alpha$ is
constant and drops out against every $M$ under consideration.

Regard the complex $L^2$ space of $dr$ times all the Gaussian variables
as a real Hilbert space, with the real part of its usual inner product.
The maps
$$
 T_m M=\sqrt{2(d-m)}\,r^{d-m-1/2}M_r
$$
are isometries with mutually orthogonal ranges. Indeed the Wick generating
functions $\exp(t\cdot z-|t|^2/2)$ and their conjugates at parameter $s$
have expected product $\exp(Q t\cdot s)$ for real parameters, since the
original coordinates have $\mathbb E z_i^2=1$ and $\mathbb E|z_i|^2=Q$.
Comparing coefficients cancels the normalizing powers of $r$.
Integration of the remaining power of $r$ gives the isometry.

For $V=\sqrt{r/d}\,A_r$, equation (8) identifies
$T_m^*(V f(S))=\sqrt{2(d-m)/d}\,\Pi_{2m}\alpha(F)$.
The article's measure identity gives
$\|V f(S)\|^2=\int_0^\infty f(s)^2\Delta_F(\sqrt s)\,ds$.
One may first use smooth cutoffs supported away from zero and infinity.
Both sides converge by polynomial moment bounds, and $N$ excludes an
atom at zero. Bessel's inequality proves (7).

As a normalization check, equality holds for $\alpha(x)=x^2$.
Then $f=2$, and the right side equals $2(\mathbb EF^4-3)/3$.
For the left side use
$\|\nabla F\|^2=(L+2d)F^2/2$ with $L$ the Ornstein–Uhlenbeck generator,
and $\mathbb E F^2\|\nabla F\|^2=d\,\mathbb EF^4/3$ by integration by
parts. The top projection of $F^2$ has weight zero in the resulting sum.

## 5. Keeping the common part of five kernels

For the five modes of [JCLODD §4.1](../janson-tail-h8-content-gemini-41f5/PROOF.md)
let $q$ have bidegree $(2,1)$, $u=\mathbb E|q|^2>0$,
$F_\theta=\sqrt{2/u}\operatorname{Re}(e^{-i\theta}q)$ and
$U=|q|^2/u$. The $F_\theta$ have the same unit-variance law.
Suppose the five functions to project are
$$
 \Phi_i(q)=\mathbb E_\theta e^{ik_i\theta}\alpha_i(F_\theta),
 \quad (k_i)=(0,2,0,2,-2),
$$
with real profiles satisfying the hypotheses of §4. Their target
bidegrees are respectively $(2,2),(3,1),(1,1),(2,0),(0,2)$.
Write $P_i$ for these complex projections.

For clarity, the one-dimensional inverse for a radial coefficient
$H(R)$, $R=\sqrt{2/u}|q|$, is
$$
 \alpha(x)=H(0)+x\int_0^{\pi/2}H'(x\sin t)\,dt
$$
for charge zero, using a smooth even extension of $H$ with polynomially bounded derivatives. For charge two in
absolute value take $H(0)=0$ and replace $H'$ by $H'+2H/R$.
Indeed the zero-frequency average of $x\int_0^{\pi/2}h(x\sin t)\,dt$
at $x=R\cos\theta$ is $\int_0^R h(s)\,ds$ for odd $h$.
By symmetry this reduces to the positive quadrant, where substituting
$s=R\cos\theta\sin t$ leaves the inner integral
$\int_0^{\arccos(s/R)} \cos\theta/\sqrt{\cos^2\theta-(s/R)^2}\,d\theta=\pi/2$.
If the zero-frequency average is $J(R)$, its second Fourier coefficient
is $J(R)-2R^{-2}\int_0^R tJ(t)\,dt$ by integration over the disk.
For $J(R)=H(R)+2\int_0^R H(t)/t\,dt$ this equals $H(R)$.

Include the normalized angle in the Hilbert space of §4. Use $V,S$
at $F_\theta$ and put
$$
 a_i=\sqrt{\gamma_i}\,f_{\alpha_i},\qquad
 (\gamma_i)=(3/2,3/4,3/4,3/8,3/8).
$$
There are orthogonal projections $E_0,E_1,E_2,E_3$ onto mutually orthogonal
subspaces of that real Hilbert space such that
$$
 \|P_i\Phi_i\|_2=\|E_i(Va_i(S))\|\quad(0\le i\le4),\qquad E_4=E_3. \tag{9}
$$
For charge zero, restrict $T_m$ to real-valued tests of bidegree $(m,m)$.
For nonzero charge first send a complex test $M$ to
$\sqrt2\operatorname{Re}(e^{-ik_i\theta}M)$ and then apply $T_m$ at
each angle. Angular integration makes the first map an isometry over
the reals. The factor $\sqrt2$ halves the squared response constant in
(8). Distinct orders are orthogonal by the Wick calculation, and the
angle separates charge zero from charge two at fixed order. The two
opposite charges in order two give the same space by conjugation.
Taking the adjoint gives (9).

The following bound for distinct profiles recovers the largest joint
block coefficient in the quadratic approximation.
Take real $\rho_1,\dots,\rho_4$ with $|\rho_i|<1$ for $i=1,2$ and
$\rho_3^2+\rho_4^2<1$. Set $h_i=a_i-\rho_i a_0$. Then
$$
 \sum_{i=0}^4\|P_i\Phi_i\|_2^2\le
 \int_0^\infty\left(a_0^2+\frac{h_1^2}{1-\rho_1^2}
       +\frac{h_2^2}{1-\rho_2^2}
       +\frac{h_3^2+h_4^2}{1-\rho_3^2-\rho_4^2}\right)(s)
       \Delta_U(\sqrt s)\,ds .                               \tag{10}
$$
Indeed in each block use
$\sum_j\|\rho_j x+y_j\|^2\le\|x\|^2+\sum_j\|y_j\|^2/(1-\sum_j\rho_j^2)$
by Cauchy–Schwarz. Here $x=E_i(Va_0(S))$ and $y_j=E_i(Vh_j(S))$.
The sum of the four squared norms of $x$ is bounded by $\|Va_0(S)\|^2$.
Drop the projections on the residual terms and apply the measure identity.

For the quadratic parts $g_i|q|^2 e^{ik_i\arg q}$, the directional
profiles are $g_i u x^2$ for charge zero and $2g_i u x^2$ otherwise.
The kernels $a_i$ are constants. The replay verifies from the stored
origin intervals for all 14 high rows that
$$
 (3/2)g_0^2>\max\{3g_1^2,\ (3/4)g_2^2,\ (3/2)(g_3^2+g_4^2)\}.
$$
Thus $\rho_i=a_i/a_0$ is admissible for these parts and the residuals vanish.
As $\int_0^\infty\Delta_U(\sqrt s)\,ds=(\mathbb EU^2-2)/4$ by direct
integration, (10) recovers the joint leading ellipsoid bound.
For the full profiles these choices leave integrals of squared differences.
Bounding those integrals uniformly in energy is a separate problem.

## 6. Why changing the deficit split cannot settle P14

This calculation uses the particular row, uniform curvature and
unrestricted quadratic optimization in
[JCLODD §4.3](../janson-tail-h8-content-gemini-41f5/PROOF.md). It is
conditional on the existing outward intervals for that example.

Take the P14 witness $R=y_1^2\overline{y_2}/\sqrt2$ and the unimodular
pair given by the phases of $z_1\pm(454/1024)R$. In the notation of that
certificate let $C$ be the row intercept, $\ell$ its slope parameter,
$[a,b]$ the piece and $\tau=1000/1403$. Write
$$
 R_t=\tau+\ell^2-C-(t-\ell)^2,\quad R_*=\min_{t\in[a,b]} R_t,\quad
 D_*=C-2\beta^2/(4/5)-F_{\rm row}.
$$
Here $F_{\rm row}=\mathbb E\Psi(|q|)-\kappa_q u-\nu_5^2/\eta$,
$u=\mathbb E|q|^2$, $\kappa_q=5/4-(b_A^2+b_B^2)/\eta$ and
$\eta=341/2500$. The receipt gives an upper bound $B_{35}$ for the
piece room plus the allocated share of the positive part of $D_*$,
and a lower bound $L$ for the gain of the two charge-zero modes alone
at the prescribed uniform curvature $\mu$. In the C++ routine
`certify_c3_monomial_witnesses` the share is a binary floating-point
literal. We use $p=349999/10^6$, safely below both adjacent binary64
values of $7/20$. Thus $R_*+p(D_*)_+\le B_{35}$.

The stored visible interval $[t_-,t_+]$ lies in $(a,b)$ with $\ell<a$.
The replay also checks $u<(4/5)^2(\pi/4-t_+^2)$ using just $\pi>3.14$.
For any allocation $0\le\lambda\le1$ at the actual visible amplitude,
$$
 R_t+\lambda D_*
 \ \le\ R_*+(b-\ell)^2-(t_--\ell)^2+(B_{35}-R_*)/p
 =: B_{\rm full}.
$$
The exact dyadic inputs give
$$
 B_{\rm full}<6829/10^6,\qquad
 L-B_{\rm full}>3229/10^6,\qquad L>(147/100)B_{\rm full}.
$$
In particular this failure persists if the law intercept is improved
while the row is fixed. At full allocation $R_t+D_*$ is independent of
$C$. A smaller valid intercept can only reduce the nonnegative deficit,
and $R_t+\lambda D_*\le R_t+D_*$ for any valid intercept.
The quadratic gain scales as $1/\mu$, so a repair changing only this
curvature would require a multiplier greater than $147/100$.

The example rules out that sufficient inequality, even after giving
these modes the entire deficit. The [coupled estimate in row 4.67a](../coupled-p14-codex-4db8/PROOF.md)
retains the radial cubic defender and covers this very example on the
original row, with over 390 ppm to spare throughout P14.

## 7. P27 with the full deficit left over

We now apply (10) at finite energy. For the last row, the following
polynomial certificate controls all five remote modes together.
It needs no lower bound for (6). In particular all the deficit remains
available for the other terms of the game.

**Claim (P + C, author only).** Use the P27 parameters of §3 with
$\nu=\nu_5$ and the five remote odd-quintic modes of
[H8GEN, equations (2.1), (2.2), (4.1)](../h8-general-g80-gemini-41f5/PROOF.md).
For every remote $(2,1)$ cubic $q$ of energy $0<u\le3666/10^6$,
$$
 \sum_{i=0}^4\|P_i\Phi_i\|_2^2
 \le \frac{49\pi}{16}\,\chi u^2,\qquad
 \chi=\mathbb E|q|^4/u^2-2.                                  \tag{11}
$$
This suffices for the remote odd-quintic quadratic estimate on the
entire P27 piece, with more than $87/10^6$ to spare. The case $q=0$
has zero response after projection. This is one part of the proof
required for the degree-five game.

### 7.1. Computing the five profiles in the same coordinates

Use $A,B,D,g,X,Y,R,P$ from §§1–3. Write $h=D-B$,
$a=A+DX+BY$, $m=a^2-h^2XY$, $T=X+Y$ and $z=x+iy$. The visible functions are
$$
 (E_0,E_1,E_2,E_3,E_4)=
 \left(z,\bar z,\frac{z(T-2)}{\sqrt2},
         \frac{\bar z(T-2)}{\sqrt2},\frac{z^3}{\sqrt6}\right).
$$
Here $E_i$ denotes a visible polynomial, distinct from the Hilbert-space
projections in (9). With $W(z;s)$ the complex quantity inside the modulus
in §1, put $G_i(s)=2\mathbb E_z\operatorname{Re}(\overline{E_i(z)}
\operatorname{ph}W(z;s))$, where $\operatorname{ph}(w)=w/|w|$ off zero.
One may switch the sign of the translation by $z\mapsto-z$.
The target is $\Phi_i(q)=e^{ik_i\arg q}G_i(|q|)$, with the frequencies
of §5. Constants in the charge-zero functions vanish after projection.
The nonzero frequencies have $G_i(0)=0$.

Set $c=\sqrt{u/2}$ and $e^{i\delta}=(a+ihxy)/\sqrt R$.
Apply the same real projection and rotation as in (4), now to the
directional derivative in direction $E_i$. This differentiation is
justified by domination by $2|E_i|$ and the zero set of the nonzero
polynomial $W$ having measure zero. After shifting the angle by $\delta$
the sign depends on the cosine alone. The visible multiplier is
$\operatorname{Re}(e^{-ik_i(\theta-\delta)}E_i(z))$, because $E_i$ has
charge $1-k_i$. Integrating the sine part gives zero. Consequently
$$
 G_i(s)=\mathbb E_\theta\cos(k_i\theta)\,\alpha_i(s\cos\theta/c),
 \quad
 \alpha_i(w)=\int_{\mathbb R^2} e^{-X-Y}\,x C_i(X,Y)
               \operatorname{sgn}(\phi_y(x)-cw)\,dx\,dy ,
$$
where $x C_i=\operatorname{Re}(e^{ik_i\delta}E_i(z))$. In particular
$$
 \begin{split}
 C_0&=1,\quad C_1=(m+2hYa)/R,\quad C_2=(T-2)/\sqrt2,\\
 C_3&=C_1C_2,\qquad
 C_4=((X-3Y)m+2hY(3X-Y)a)/(\sqrt6 R).
 \end{split}
$$
Shifting the angle by $\arg q$ now gives exactly the profiles of §5.

At fixed $Y$ the variable $t=\phi_y(x)^2=Xg^2/R$ has derivative
$dt/dX=gP/R^2>0$. Put $H_0=gP$ and evaluate all functions of $X,Y$
below at the inverse $X=X(t,Y)$. The sign integral differentiated at
its moving boundary $xg=cw\sqrt R$ yields
$$
 \alpha_i'(w)=-u w J_i(c^2w^2),\qquad
 J_i(t)=\int_{\mathbb R} e^{-Y-X} C_i R^2/H_0\,dy .
$$
Indeed, the boundary factor is $-2c x C_i/\phi_y'(x)$ and
$\phi_y'=P/R^{3/2}$. These even profiles meet the smoothness and growth
hypotheses of §4. To see this, $\sqrt R\le A+DT$ by the triangle
inequality, so $X\le C t$ since $g\ge c_0+c_1T$. Both $R$ and $H_0$
are bounded below by positive constants from §2. Repeated applications
of $(R^2/H_0)\partial_X$ to the integrands therefore have bounds of the
form $e^{-Y}$ times a polynomial in $t,Y$, including at $t=0$.
This also justifies differentiating under the integral.

Substitution into §4 gives, at $t=c^2 w^2$,
$$
 -f_{\alpha_i}(w^2)/u=J_i(t)+(t/2-3u/4)J_i'(t)-(ut/2)J_i''(t). \tag{12}
$$

### 7.2. Two polynomial inequalities on the whole quadrant

Fix $\rho=(3/4,-4/5,-293/500,-253/1000)$ in (10). For a real
five-vector $z$ use the norm
$$
 |z|_\rho^2=z_0^2+\sum_{i=1}^4\frac{(z_i-\rho_i z_0)^2}{d_i},
 \quad d_i=1-\rho_i^2\ (i=1,2),\quad d_3=d_4=1-\rho_3^2-\rho_4^2.
$$
Write $\lambda_i=\sqrt{\gamma_i/\gamma_0}$, so
$\lambda=(1,1/\sqrt2,1/\sqrt2,1/2,1/2)$.
To check (12) with the exponential removed, define polynomials separately
for each $i$ by
$$
 \begin{split}
 N&=\lambda_i C_i R^2,\\
 L_1&=(N_X-N)H_0-N(H_0)_X,\qquad N_1=R^2 L_1,\\
 L_2&=((N_1)_X-N_1)H_0-3N_1(H_0)_X,\\
 W_i&=NH_0^4-\frac{3u}{4}N_1H_0^2
            +\frac{Xg^2 R}{2}(L_1H_0^2-uL_2).
 \end{split}
$$
In fact the first and second $t$ derivatives of $e^{-X}N/H_0$
are $e^{-X}N_1/H_0^3$ and $e^{-X}R^2L_2/H_0^5$.
After dividing by $H_0^5$, the last line represents the combination
in (12) multiplied by $\lambda_i$ under the integral.

The [polynomial replay](../../code/quintic-law-codex-4db8/p27.py)
checks that at **each** of $u=0$ and $u=3666/10^6$ every coefficient in
$X,Y$ of the following polynomial is nonnegative,
$$
 \left(\frac85+\frac3{10}Y\right)^2
    (1+X+X^2/2)^2 H_0^{10} -\frac38 |W|_\rho^2.                \tag{13}
$$
It represents each coefficient by two integers in units of $2^{-512}$.
Integer square root encloses the radicals. Products use all four
interval corners unless both factors are nonnegative. After exact
accumulation at each monomial the two endpoints round outwards.
The exponents have separate integer keys, so there is no truncation
of degrees. As a negative control the replay replaces $8/5$ by $3/2$
and checks that the constant coefficient becomes strictly negative at
both endpoints. Since $W$ is affine in $u$ at fixed $X,Y$, convexity of
its squared norm gives (13) throughout the interval. Varying $u$
may change the inverse $X$, which is harmless since the check is on
the entire quadrant.

Now $e^X\ge1+X+X^2/2$. Apply the triangle inequality for $|\cdot|_\rho$
to (12) and use $\sqrt{\gamma_0}/2=\sqrt{3/8}$ in (13). At every $s\ge0$,
$$
 \frac{|(a_i(s))_{i=0}^4|_\rho}{2u}
 \le\int_{\mathbb R} e^{-y^2}\left(\frac85+\frac3{10}y^2\right)\,dy
 =\frac74\sqrt\pi .
$$
Using $\int_0^\infty\Delta_U(\sqrt s)\,ds=\chi/4$ in (10) proves (11).

### 7.3. Paying for the quadratic response

Use the P27 interval $[882990,886227]/10^6$ from
[the JCLODD verifier](../../code/janson-tail-h8-content-gemini-41f5/verify.py).
The remote radius gives $u\le(4/5)^2(\pi/4-t^2)<3666/10^6$.
The [circular fourth-moment bound](../../../../Grothe/LowerAnalytic/CircularFourth.lean)
gives $\chi\le42$. Use the actual P27 curvature in the dyadic receipt,
$\mu=2491153132398589/1125899906842624$, in agreement with the
[H8GEN table](../h8-general-g80-gemini-41f5/PROOF.md).
The prose of JCLODD §4.2 quotes a larger number, $2.4327$. The estimate here uses the smaller value in the data.

By completing the square over the five remote modes the gain is
$\sum_i\|P_i\Phi_i\|_2^2/(4\mu)$. Using the stored row intercept to
compute $R_*$ as in §6, the replay verifies
$$
 R_*-\frac{42}{4\mu}\,\frac{49\pi}{16}
                       \left(\frac{3666}{10^6}\right)^2
 >\frac{87}{10^6}.
$$
For the last arithmetic it uses $\pi<31415927/10^7$.
This avoids the earlier two-dimensional cover for this particular
estimate. No sixth moment, numerical integration of the five new
kernels, or deduction from the deficit is needed. The input intercept
and the uniform curvature still come from the earlier certificates.

## Replay

From the repository root, run

~~~sh
python3 -IB research/higher-degree/code/quintic-law-codex-4db8/verify.py
python3 -IB -O research/higher-degree/code/quintic-law-codex-4db8/verify.py
python3 -IB research/higher-degree/code/quintic-law-codex-4db8/p27.py
~~~

The standard-library verifier pins both the C++ source and JSON data of
[JCLODD](../../code/janson-tail-h8-content-gemini-41f5/) by SHA-256.
It reads the 27 integer rows directly, and takes the intervals for the
origin coefficients, the P14 monomial and the P27 row data from that receipt. The replay
checks the consequences of those intervals. Reproducing the intervals
themselves requires the separate JCLODD quadrature.
