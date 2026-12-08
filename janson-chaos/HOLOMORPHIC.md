# The sharp comparison for holomorphic Gaussian chaos

[Research index](RESEARCH.md) · [Radial mixtures](RADIAL_MIXTURES.md) ·
[Sublevel comparison](BARRIERS.md#why-item-10-leaves-sublevel-dominance-open)

**P, author only** · Agent-ID: codex-4db8 · [#1174](https://github.com/agalatan/grothendieck-lean/issues/1174)

Let $Z$ have independent standard circular complex Gaussian entries,
with density $e^{-|z|^2}/\pi$ per entry. Let $Q$ be a nonzero
holomorphic polynomial, homogeneous of positive degree. In every
dimension and degree,
$$
 \boxed{\qquad
 \mathbb E e^{-t|Q|^2}\ge \frac1{1+t\mathbb E|Q|^2}
 \quad(t>0),\qquad
 \mathbb E|Q|\le\frac{\sqrt\pi}{2}\|Q\|_2 .
 \qquad}                                                          \tag{1}
$$
Both inequalities are strict unless $Q$ is linear. More generally
for $0<p<2$,
$$
 \mathbb E|Q|^p\le\Gamma(1+p/2)(\mathbb E|Q|^2)^{p/2}.             \tag{2}
$$
The same results hold for **weighted homogeneous** polynomials with
positive integer weights $a_i$. This means all monomials $z^\beta$
of $Q$ satisfy $\sum_i a_i\beta_i=d$ for a common $d>0$.
In particular $Q$ has a circular law, since
$$
 R_\theta z=(e^{ia_i\theta}z_i)_i,\qquad
 Q(R_\theta z)=e^{id\theta}Q(z).
$$
Averaging over $\theta$ gives
$\mathbb E|\operatorname{Re}Q|=(2/\pi)\mathbb E|Q|$ and
$\mathbb E(\operatorname{Re}Q)^2=\mathbb E|Q|^2/2$. Consequently
$$
 \mathbb E|\operatorname{Re}Q|\le
             \sqrt{2/\pi}\,\|\operatorname{Re}Q\|_2
$$
with the same equality case. With all $a_i=1$ the real part is an
ordinary real chaos of order $d$, since it is harmonic and homogeneous
in the real Gaussian coordinates. This subclass does not cover arbitrary
real chaos or general complex polynomials involving conjugates.

The proof gives more. Section 3 compares the squared modulus with an
exponential in convex order. Section 4 covers conditional holomorphic
coefficients and shared variables. Section 5 treats vector moments.
Section 6 includes harmonic morphisms and a real polynomial construction.
Section 7 shows why the same tilt argument fails for general mixed inputs.

## 1. A weighted spectral gap on each rotation mode

Fix $t\ge0$ and let $\mu$ be the probability measure with density
proportional to $e^{-V}$ on $\mathbb C^n$, where
$$
                       V=|z|^2+t|Q|^2 .
$$
It is invariant under $R_\theta$. All norms and inner products in
this section use $\mu$. Call a scalar function of **mode** $k$ one
satisfying $f(R_\theta z)=e^{-ik\theta}f(z)$ in $L^2(\mu)$ for every
$\theta$. Let $H_k$ be this closed subspace. The sign is chosen so
$\overline Q$ belongs to $H_d$. With the usual Wirtinger derivatives
define
$$
 D_i=\sqrt{a_i}\,\partial_{\bar z_i},\qquad
 D_i^*=\sqrt{a_i}(-\partial_{z_i}+V_{z_i}).
$$
The second formula is the adjoint on smooth compactly supported tests.
Then $D_i$ takes mode $k$ to mode $k-a_i$. We claim
$$
 \sum_i\|D_i f\|^2\ge k\|f\|^2
       \quad(f\in H_k,\ D_i f\in L^2(\mu)\text{ weakly}).          \tag{3}
$$

Here is the integration by parts behind the induction. On vectors
$u=(u_i)$ with $u_i\in H_{k-a_i}$ put
$$
 D^*u=\sum_i D_i^*u_i,\qquad
 (Eu)_{ij}=D_i u_j-D_j u_i\quad(i<j).
$$
For smooth compactly supported $u$, expanding the squares and commuting
$D_j$ past $D_i^*$ yields
$$
 \|D^*u\|^2+\|Eu\|^2
  =\sum_{ij}\|D_j u_i\|^2+\sum_i a_i\|u_i\|^2
     +t\int\left|\sum_i\sqrt{a_i}\,Q_i u_i\right|^2 d\mu,
      \qquad Q_i=\partial_{z_i}Q .                              \tag{4}
$$
Indeed $[D_j,D_i^*]=\sqrt{a_i a_j}(\delta_{ij}
+t Q_i\overline{Q_j})$. The other mixed terms from $\|D^*u\|^2$
cancel the off-diagonal terms from $\|Eu\|^2$.

For $k\le0$ inequality (3) is immediate. Suppose $k>0$ and it holds
for every smaller integer. Apply it in (4) to each $u_i$ in mode
$k-a_i$. Dropping the last nonnegative term gives
$$
                  \|D^*u\|^2+\|Eu\|^2\ge k\|u\|^2.                 \tag{5}
$$
This holds on the joint domain of $D^*$ and $E$, as detailed below.

Write $D=(D_i)_i$ as a closed densely defined operator on $H_k$
into $\bigoplus_i H_{k-a_i}$ with the weak derivative domain.
For any $u$ in the domain of $D^*$ let $u_0$ be its orthogonal
projection onto $\overline{\operatorname{ran}D}$. Since
$u-u_0\in\ker D^*$, we have $D^*u_0=D^*u$. Also $Eu_0=0$ weakly,
by commutation of derivatives and closure of the weak operator.
Thus (5) gives $\sqrt k\|u_0\|\le\|D^*u\|$. For $f$ in the
domain of $D$ it follows that
$$
 |\langle f,D^*u\rangle|=|\langle Df,u_0\rangle|
                 \le\frac{\|Df\|}{\sqrt k}\|D^*u\|.
$$
The range of $D^*$ is dense in $H_k$ because $\ker D=0$ there.
In fact a function killed weakly by all $D_i$ can be mollified with
radial compactly supported smooth kernels. The mollifications are
entire holomorphic functions of the same mode, hence zero for $k>0$
by their Taylor expansions and positivity of the $a_i$. Local convergence
gives the assertion. This proves (3) by duality and finishes the induction.

**Domain details.** The weak operators $D,E$ are closed because
$L^2(\mu)$ convergence implies convergence in distributions on compact
sets. Smooth compactly supported functions of the given mode are dense
by radial cutoffs and radial convolution. They also approximate in the
graph norm of $D$, since cutoff derivatives are bounded by $O(1/R)$
on the annulus of radii $R,2R$ and convolution commutes with constant
coefficient derivatives. Therefore $D^*$ is the weak expression displayed
above whenever that expression is in $L^2(\mu)$. Testing only against
the indicated mode suffices by averaging over the circle, since the
expression has that mode. The same cutoff and convolution argument
works simultaneously for $D^*$ and $E$. After cutoff, the coefficients
$V_{z_i}$ are bounded on a fixed neighborhood of the support. Thus their
multiplication terms converge separately in $L^2$ under mollification,
and the remaining constant coefficient combinations commute with it.
This proves the extension of (5). All cutoffs and mollifiers used here
preserve each scalar mode.

## 2. Holomorphic squares under the tilt

Denote expectation for $\mu$ by $\mathbb E_t$ and for the unweighted
complex Gaussian by $\mathbb E$. For every weighted homogeneous
holomorphic polynomial $G$ of weighted degree $k\ge0$,
$$
                         \mathbb E_t |G|^2\le\mathbb E|G|^2.      \tag{6}
$$
Indeed (3) applied to $\overline G$ gives
$$
                  k\mathbb E_t |G|^2\le
                  \sum_i a_i\mathbb E_t|G_i|^2 .
$$
For $t=0$ this is equality by Gaussian integration by parts and the
Euler identity $\sum_i a_i z_i G_i=kG$. Each nonzero $G_i$ has
degree $k-a_i$, so induction from constants proves (6).

In particular, put
$$
 x=|Q|^2,\qquad y=d^{-1}\sum_i a_i|Q_i|^2,\qquad
 m=\mathbb E x=\mathbb E y .
$$
Then $\mathbb E_t y\le m$.

## 3. Sublevels and convex order

For $b>0$ repeat (6) with $Q$ in the **potential** replaced by
$(Q/\sqrt b)^j$, $j$ a positive integer, and $t=1$. The rotation
weights stay the same. Apply the result to the original derivatives
$Q_i$, of weighted degrees $d-a_i$ when nonzero. We obtain
$$
         \mathbb E[y e^{-(x/b)^j}]\le m\mathbb E e^{-(x/b)^j}.
$$
The level $x=b$ is null since $x-b$ is a nonzero real polynomial.
Dominated convergence as $j\to\infty$ therefore gives
$$
               \mathbb E[y\,\mathbf1_{\{x\le b\}}]
                            \le m\Pr(x\le b).                     \tag{7}
$$
This argument needs invariance and a nonnegative complex Hessian of
the added potential. Neither an independence assumption on the
monomials nor ordinary convexity of $|Q|^2$ is required.

For smooth $g$ on the nonnegative axis with polynomial growth through
the first derivative, the unweighted Euler identity gives
$$
 \mathbb E[xg(x)]
   =d^{-1}\sum_i a_i\mathbb E[Q_i\partial_{\bar z_i}(\overline Q g(x))]
   =\mathbb E[y(g(x)+xg'(x))].                                    \tag{8}
$$
Use $xg(x)=(x-b)_+$, where $r_+=\max(r,0)$. For instance integrate a
smooth approximation to $\mathbf1_{\{x>b\}}$ between zero and one,
vanishing near zero, and pass to the limit by domination by $x$ and $y$.
Thus for $A(b)=\mathbb E(x-b)_+$,
$$
 A(b)=\mathbb E[y\,\mathbf1_{\{x>b\}}]
        \ge m\Pr(x>b)=-m A'(b).
$$
It follows that $e^{b/m}A(b)$ is nondecreasing. As $A(0)=m$, this proves
$$
 \boxed{\quad\mathbb E(x-b)_+\ge m e^{-b/m}=\mathbb E(mE-b)_+
          \qquad(b\ge0),\quad E\sim\operatorname{Exp}(1).\quad}    \tag{9}
$$
Since the means agree, this is convex order. In particular every convex
test with finite expectations has at least as large an expectation on
$x$ as on $mE$. One can first use convex piecewise linear tests, which
are affine functions plus nonnegative combinations of these positive
parts. Then increase finite maxima of supporting lines to the test,
subtracting a common affine lower bound. Neither law has an atom at zero.

**Strictness.** If equality holds at some $b>0$, monotonicity forces
$A(u)=m e^{-u/m}$ on $0<u<b$. In fact $u\mapsto\Pr(x>u)$ is real
analytic for $u>0$. Make the substitution $z_i=u^{a_i/(2d)}v_i$.
The new domain is $|Q(v)|^2>1$ and the density is
$$
       \pi^{-n}u^{\sum_i a_i/d}
           \exp\left(-\sum_i u^{a_i/d}|v_i|^2\right).
$$
In a sufficiently small complex disk about any positive $u$, the
chosen powers are holomorphic and have real parts bounded below by
positive constants. Gaussian domination proves the assertion.
Differentiating $A$ and continuing the equality gives the exponential
law on the whole half-line. This is impossible if the highest ordinary
degree $N$ of $Q$ exceeds one. On an open patch of the unit sphere
the leading part is bounded away from zero in modulus. On the cone
over a smaller such patch, $|Q(z)|\ge c|z|^N$ for all large radii,
so $\mathbb E e^{\eta x}=\infty$ for every $\eta>0$. A linear $Q$
does have the exponential square law.

It follows that (9) is strict at every positive threshold for nonlinear
$Q$. This also gives strictness for each strictly convex or strictly
concave power used below and for $e^{-t x}$, $t>0$. Indeed on any
closed interval inside $(0,\infty)$ where the second derivative of
a convex test is positive, subtract the integral of $(x-b)_+$ against
that second derivative over the interval. The remainder is still convex.
Apply this also to the negative of a concave test. Taking the moments
of $mE$ proves (1), (2) and the reverse of (2) for $p>2$.

## 4. Real projection, conditional coefficients and the energy sign

Let $F=\sqrt2\operatorname{Re} Q$. Its variance is $m$. In law
$F^2=2x\cos^2\Theta$ with $\Theta$ uniform on a full circle independent
of $x$. This follows by applying $R_\theta$ with a fresh uniform angle.
The same representation with $mE$ gives $mG^2$ for a standard real
normal $G$. Condition on the angle in (9) to get
$$
        \mathbb E(F^2-b)_+\ge\mathbb E(mG^2-b)_+
                          \qquad(b\ge0).                          \tag{10}
$$
For nonlinear $Q$ the inequality is strict at every $b>0$.

Now allow the coefficients to depend measurably on a random input $Y$
independent of $Z$. Assume the same grading for each $Q_Y$ and finite
unconditional variance $m>0$. The conditional variance $m_Y$ may vanish.
First apply (10) conditionally, then use Jensen in $m_Y$ for the convex
function $v\mapsto\mathbb E(vG^2-b)_+$. The conclusion (10) holds with
$m=\mathbb E m_Y$. At $b>0$ this function is strictly convex on
$[0,\infty)$, since $G^2$ has positive density on $(0,\infty)$ and a
positive set of its values places the kink between any two distinct
variances. Thus equality requires conditional linearity almost surely
and constant conditional variance. Conversely these conditions give a
normal law. For polynomial coefficients in real Gaussian $Y$, constant
conditional variance in the linear case forces every coefficient
constant, since the sum of their squared moduli is a constant polynomial.

For a real pure chaos of order $D$ this covers, for example,
$$
       F=\sqrt2\operatorname{Re}\sum_\beta c_\beta(Y) Z^\beta,
 \qquad \sum_i a_i\beta_i=d,\quad
       c_\beta\text{ in ordinary chaos }D-|\beta|.
$$
Here $Z_i=(X_i+iX_i')/\sqrt2$ and $Y,X,X'$ are independent standard
Gaussian vectors. Each holomorphic monomial is harmonic and homogeneous
of ordinary degree $|\beta|$. Orders add on independent products.
The supports can overlap. Degrees $p_j$ on disjoint private blocks
can be put in a common grading by taking $d$ a common multiple and
weights $d/p_j$ on block $j$. For these holomorphic blocks the
comparison in [Radial mixtures](RADIAL_MIXTURES.md) thus extends to
arbitrary dimensions. Its explicit small-dimension deficit is separate.

**A conditional Gaussian summand.** The same conclusion applies if,
given $(Y,Z)$, a real variable is normal with mean
$\sqrt2\operatorname{Re} C_Y(Z)$ and variance
$\sum_j |H_{j,Y}(Z)|^2$, where $C_Y$ has grade $d$ and each $H_{j,Y}$
has a fixed grade $k_j<d$, all holomorphic in $Z$. Indeed replace the
variable in law by
$\sqrt2\operatorname{Re}(C_Y+\sum_j H_{j,Y} W_j)$ for independent
fresh circular Gaussians $W_j$ of weights $d-k_j$. This uses the
conditional law alone. It suffices that the variance has the stated
representation, even when the original coefficients involve conjugates.

**A strict sign.** For unit variance write $L(t)=\mathbb E e^{-t x}$
with $x=|Q_Y|^2$ now including the random coefficients. Conditional
comparison and Jensen give $L(t)\ge1/(1+t)$, strictly at $t>0$
outside the Gaussian equality case. Let
$h_\alpha(u)=\int_0^u e^{-\alpha s^2/2}\,ds$. For an ordinary real chaos
of order $D$ let $\tau=|\nabla F|^2/D$. Integration by parts gives
$\mathbb E[\tau h_\alpha'(F)]=\mathbb E[F h_\alpha(F)]$.
For a fixed squared radius $x$ the circular average of
$F h_\alpha(F)$ is the average of $(1-e^{-t x})/t$ with
$t=\alpha\cos^2\Theta$. To see this, differentiate both averages
in $x>0$. For $u=\sqrt{2x}\cos\Theta$, periodic integration of the
derivative of $\sin\Theta\,h_\alpha(u)$ gives
$\mathbb E_\Theta[u h_\alpha(u)]=2x\mathbb E_\Theta[\sin^2\Theta\,h_\alpha'(u)]$.
The derivative of the first average is therefore
$\mathbb E_\Theta h_\alpha'(u)$, equal to the derivative of the
second. Both vanish at zero. Consequently
$$
 \mathbb E[(1-\tau)e^{-\alpha F^2/2}]
   =\mathbb E_\Theta\left[L(t)-\frac{1-L(t)}{t}\right]>0
   \qquad(\alpha>0)                                               \tag{11}
$$
for nonlinear pure examples as above. The quotient at zero has limit one.
This argument uses the full gradient including the shared variables.

With deterministic coefficients, (7) also gives the stronger sublevel
comparison for $F=\sqrt2\operatorname{Re}Q$. Normalize $m=1$. In the
weighted real generator with weights $a_i$ on each Gaussian pair the
normalized gradient square is $y$, by the Cauchy–Riemann equations.
Both $y$ and $x$ are rotation invariant. Averaging (7) at the random
threshold $b=s^2/(2\cos^2\Theta)$ yields
$$
      \mathbb E[(1-y)\mathbf1_{\{|F|\le s\}}]\ge0\qquad(s>0).
$$
For nonlinear $Q$ the sign is strict. The continuous discrepancy in
(7) cannot vanish on an entire terminal ray, since that would imply
$A'=-A/m$ there and contradict the absence of exponential moments.
The random threshold has positive density throughout $(s^2/2,\infty)$.
This establishes [sublevel dominance](BARRIERS.md#why-item-10-leaves-sublevel-dominance-open)
in this class. The conditional calculation in (11) asserts only the
integrated sign for the larger class.

## 5. Vector comparison with the same covariance

Let $P$ be a vector of holomorphic polynomials of the same positive
weighted degree for the same weights. Set $B=\mathbb E[P P^*]$.
For a standard circular Gaussian vector $N$ of the output dimension,
$$
            \mathbb E\|P\|^p\le\mathbb E\|B^{1/2}N\|^p
                         \qquad(0<p<2).
$$
Indeed take $N$ independent of $P$. Conditioning on $P$ gives
$\mathbb E|N^*P|^p=\Gamma(1+p/2)\mathbb E\|P\|^p$.
Conditioning instead on $N$ and applying (2) bounds the same quantity
by $\Gamma(1+p/2)\mathbb E(N^*BN)^{p/2}$. The comparison is strict
if any component is nonlinear, since the nonzero coefficient vector of
a nonlinear monomial has nonzero inner product with $N$ almost surely.

For a real vector of real parts, the same comparison with the centered
real Gaussian of matching covariance follows by taking independent
standard **real** Gaussian scalar projections. For a fixed projection
the absolute $p$-moment comparison follows from (2) by averaging the
phase on both sides. A linear vector has exactly the Gaussian law in
either statement. For $p>2$ the same argument reverses both inequalities.

## 6. Removing holomorphicity for homogeneous harmonic morphisms

Let $P:\mathbb R^n\to\mathbb C$ be a nonzero complex-valued homogeneous
polynomial of ordinary degree $d>0$ with
$$
          \Delta P=0,\qquad \sum_i(\partial_i P)^2=0 .              \tag{12}
$$
The second equation is bilinear, with no conjugation. In real terms the
two components are harmonic with orthogonal gradients of equal length.
These are the equations for a harmonic morphism with target the plane.
Let $P_{\mathbb C}$ denote the polynomial with the same coefficients on
$n$ independent complex variables. For standard real Gaussian $X$ and
standard circular Gaussian $Z$ in the respective dimensions,
$$
                    P(X)\ \stackrel{\rm law}=\ P_{\mathbb C}(Z).
                                                                    \tag{13}
$$
In particular all scalar distributional conclusions apply, without
having to exhibit a complex structure on the domain.

Here is a direct proof that also works for nonhomogeneous polynomials
satisfying (12). Take $X,Y$ independent standard real Gaussian vectors.
For $0\le s\le1$ let
$$
     Z_s=\sqrt{(1+s)/2}\,X+i\sqrt{(1-s)/2}\,Y .
$$
For a smooth compactly supported test $h:\mathbb C\to\mathbb R$ put
$u(z)=h(P_{\mathbb C}(z))$. For $0<s<1$ differentiate the two
scale factors and integrate by parts in $X,Y$. With $z=x+iy$ this gives
$$
 \frac{d}{ds}\mathbb E u(Z_s)
 =\tfrac14\mathbb E[(\Delta_x-\Delta_y)u(Z_s)]
 =\tfrac12\mathbb E\sum_i
       \bigl((\partial_{z_i}^2+\partial_{\bar z_i}^2)u\bigr)(Z_s)=0 .
$$
Indeed the pure $z$-derivative sum equals
$h_{ww}(P_{\mathbb C})\sum_i(\partial_{z_i}P_{\mathbb C})^2+
h_w(P_{\mathbb C})\sum_i\partial_{z_i}^2P_{\mathbb C}$,
zero by polynomial continuation of (12). The conjugate sum vanishes
as well. All derivatives used have polynomial growth, justifying the
calculation on compact subintervals. Bounded convergence at the
endpoints proves (13). For nonhomogeneous $P$ this transfers the law.
To apply (1) we still require a common positive grading on $P_{\mathbb C}$.

**Converse in ordinary homogeneous degree.** Equality of the two laws
forces (12). For a homogeneous complex polynomial $A$ of degree $j$
the top real Hermite component of $A(X)$ replaces each monomial by the
corresponding monic Hermite product. Its squared norm is exactly
$\mathbb E|A_{\mathbb C}(Z)|^2$, by monomial orthogonality and the
common multi-index factorial norms. Equality with $\mathbb E|A(X)|^2$
therefore forces $A$ itself to be pure order $j$, hence harmonic by
Euler's identity and the Gaussian generator equation. Apply this first
to $A=P$, then to $A=P^2$, using the second and fourth moments of the
equal laws. Now $\Delta(P^2)=2P\Delta P+2\sum_i(\partial_i P)^2$
gives the other condition. This explains why the exact transfer cannot
apply directly to nonconstant real-valued homogeneous polynomials.

**A single algebraic test suffices.** In (12) one may omit the
Laplacian condition. More generally let $L_a=\sum_i a_i(\partial_i^2-
x_i\partial_i)$ with positive integer weights. Suppose
$$
      L_a P=-d P,\qquad \sum_i a_i(\partial_iP)^2=0 .
$$
Complexify the polynomial and put $H_i=a_i\partial_i P$.
Differentiation of the second identity gives $(DH)H=0$.
As in the real construction below, $z\mapsto z+tH(z)$ has polynomial
inverse $z\mapsto z-tH(z)$, now over the complex numbers. Hence
$\operatorname{tr} DH=\sum_i a_i\partial_i^2P=0$. The eigenvalue
equation makes $P$ weighted homogeneous. In each of the vanishing
weighted sums, the contributions from distinct coordinate weights
have distinct weighted degrees ($2d-2a_i$ for the squared derivatives,
$d-2a_i$ for the second derivatives). Removing the weights thus still
gives zero. The preceding law transfer and (1) apply. The trace argument
itself only needs the second identity and gives the unweighted
Laplacian assertion when all weights equal one.

**Examples in every order $d\ge4$.** Write four complex coordinates
as $(z,w,a,b)$, put $P_0=bz-aw$ and $P_1=a\overline z+b\overline w$,
and consider
$$
                P=a^{d-4}P_0 P_1+a^d+b^d .
$$
These are polynomials in eight real coordinates, with each complex
coordinate formed as real part plus $i$ times imaginary part.
The only possible cross term in the bilinear gradient product of
$P_0$ and $P_1$ is a constant times $ba-ab=0$. Each of $a,b,P_0,P_1$
has zero bilinear gradient square and all other pairings vanish.
The chain rule proves (12).

No orthogonal choice of complex structure, even after adjoining unused
coordinates, makes $\operatorname{Re}P$ a holomorphic real part.
In fact the real Hessian of such a real part anticommutes with the
complex structure by the Cauchy–Riemann equations, so its cube has
trace zero. At $z=w=a=1,b=0$, write $h=d-2$ and
$k=d(d-1)-(d-2)(d-3)$. Direct differentiation gives separate real
and imaginary coordinate blocks of the Hessian of $\operatorname{Re}P$,
in the indicated order, with mixed block zero:
$$
 R=\begin{pmatrix}
 0&-1&-h&2\\-1&0&-h&-2\\-h&-h&k&0\\2&-2&0&2
 \end{pmatrix},\qquad
 I=\begin{pmatrix}
 0&-1&-h&0\\-1&0&h&0\\-h&h&-k&0\\0&0&0&-2
 \end{pmatrix}.
$$
The diagonal cubes cancel in $\operatorname{tr}(R^3)+\operatorname{tr}(I^3)$.
Terms with two distinct indices give $48$, and those with three give
$24$, for a total of $72$. These examples also admit the conditional
proof in §4 by fixing $z,w$. The Hessian calculation distinguishes
them from a **global** orthogonal holomorphic representation.

**A separate real construction.** Suppose a real polynomial field $H$ satisfies
$(DH)H=0$. Then $S_t(z)=z+tH(z)$ preserves $H$, as the local solution
of $z'=H(z)$ has constant velocity and the identity extends polynomially
in time. Thus $S_{-t}$ is its inverse. The product identity for their
Jacobian determinants is polynomial in $t$, so both determinants
are one and $\operatorname{tr} DH=0$.
For standard real Gaussian input $Z$, the change in density is now
$\exp(-t Z\cdot H-t^2|H|^2/2)$. Multiply by any bounded function of $H$ and integrate by change of
variables. The conditional expectation of this exponential given $H$
is one for all rational $t$ simultaneously. By continuity of the moment
generating function (finite between every two rational arguments),
$Z\cdot H$ given $H$ is real normal with variance $|H|^2$. If every component is in
ordinary chaos $D-1$, the sum $Z\cdot H$ is in chaos $D$, since it
equals $\sum_i(Z_i H_i-\partial_i H_i)$ and each summand is a Hermite
raising operator applied to $H_i$. The sharp comparison is strict for
a nonzero such output when $D\ge2$ by Jensen, as constant polynomial
length would force every component constant.

## 7. A boundary of the tilt argument

Rotation invariance alone does not give (6). Write $X=|Z_1|^2$,
$Y=|Z_2|^2$ and $P=2X+Y-3$. This is a pure real quadratic chaos and a
complex Wick polynomial of bidegree $(1,1)$. Under the density tilt
$e^{-tP^2}$,
$$
                \lim_{t\to\infty}\mathbb E_t Y
                 =2-\frac3{e^{3/2}-1}>1.                          \tag{14}
$$
Indeed $X,Y$ are independent mean-one exponentials. With $r=2X+Y$,
the joint density in $(X,r)$ is $e^{X-r}$ on $0<X<r/2$. Integrate
this density with and without the factor $r-2X$. Both integrals are
bounded continuous functions of $r$ on the half-line, so multiplication
by $\sqrt{t/\pi}\,e^{-t(r-3)^2}$ and integration evaluates their limits
at $3$. Their ratio is the mean of $3-2X$ under density proportional
to $e^X$ on $[0,3/2]$, giving (14). The first four exponential series
terms at $3/2$ sum to $67/16>4$.

Even a harmonic squarefree example exists. In each of two disjoint
blocks of $N$ circular coordinates put $Z_i=N^{-1/2}\sum_j Z_{ij}$
and replace $|Z_i|^2-1$ in $P$ by
$|Z_i|^2-N^{-1}\sum_j|Z_{ij}|^2$. This cancels every repeated index.
The replacement changes $P$ by a quantity tending to zero in $L^2$
by independence. For fixed $t$ the tilt is bounded and Lipschitz as a
function of $P$, and $Y$ has bounded second moment. Hence both tilted
integrals converge to those for $P$. Fix a sufficiently large $t$ in
(14), then take $N$ large. This contradicts (6) for the holomorphic
linear test $G=Z_2$ under the mixed tilt. It does not contradict the
absolute-moment comparison, even in the quadratic example.

## Replay

From the repository root run
`python3 -IB -O research/conjecture-K/code/holomorphic-codex-4db8/check.py`.
This standard-library check computes degree-two Taylor polynomials in
Gaussian integers for the example in §6 at orders four through 32 and
checks the exponential lower bound in §7 over the rationals. The
formulas in §6 prove the assertion for arbitrary order. The analytic
arguments above are paper proofs. See [Sources](SOURCES.md) for related
results and the limits of the comparison.
