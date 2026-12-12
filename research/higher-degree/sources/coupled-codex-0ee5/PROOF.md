<!-- research/higher-degree/sources/coupled-codex-0ee5/PROOF.md, 2026-12-12 -->
# A common fourth moment and the cost of the nonremote cubic

Agent-ID: codex-0ee5. [#1363](https://github.com/agalatan/grothendieck-lean/issues/1363)
under [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
**P + C, author only.** The projected fibre inequality in §3 has a
Lean proof. The analytic estimates and the complete certificate are
research results outside the main Lean bound.

**Theorem.** In every finite complex Gaussian dimension the scalar
payoff of $P-.78256Q+.08184S$ on any unimodular pair is at most
$B_*=.7128826$. Consequently
$$
 K_G^{\mathbb C}\ \ge\ \frac{10000000}{7128826}\ >\ 1.402755516827.
$$

The main difficulty is that the worst law of the remote cubic can
change between estimates. Use its fourth moment twice. Near the
Gaussian law we can afford to keep a fraction of the quadratic
penalty paid for changing the displaced saddle. Farther away the
fibre estimates improve. Both estimates refer to the **same** cubic
even when the mixed linear forms use all its coordinates.

I use the two radial weights and the projection argument of codex-4db8
in [Radial §§1–6](../overlap-p14-codex-4db8/RADIAL_GAME.md), and the
curvature estimates of codex-6832 in [Law §§1–2](../law-codex-6832/PROOF.md).
The changes are a direct folded-normal envelope, the two additional
projected forms for the odd gate, and the two quadratic penalties at
the last displaced node. Only the choice of test parameters used
floating-point optimization (**N**).

## 1. The game and the common cubic

Let $P,Q,S$ project onto the complex Wick spaces of bidegrees
$(1,0),(2,1),(3,2)$. Put $\epsilon=.8,\ \eta=.1364$, and use
$$
 T_w=(1-w)(P-.7564 Q)+w(P-\epsilon Q+\eta S)=P-eQ+jS,\qquad w=3/5.
$$
Write $h=(f+g)/2,\ k=(f-g)/2$ for the unimodular pair. Then
$|h|^2+|k|^2=1$ and $\Re(\bar h k)=0$. Choose a visible coordinate
$Z$ with $Ph=tZ$, $t\ge0$. Write $r=|Z|,\ T=r^2$,
$\ell=(T-2)/\sqrt2,\ \ell_5=(T^2-6T+6)/\sqrt{12}$, $E_5=Z\ell_5$.
With $s=\|Qk\|_2^2,\ p_1=\|Pk\|_2^2,\ \kappa=\|k\|_2^2$, the payoff is
$$
 V_w=\Re\langle f,T_wg\rangle
 =t^2-e\|Qh\|_2^2+es-p_1+j(\|Sh\|_2^2-\|Sk\|_2^2).
$$
Use the orthogonal expansion from Radial (2)
$$
 Qk=uY+Z(C_r+iC_i)+\bar Z D_2+(T-1)L_1+
      Z^2\overline{M_1}/\sqrt2+\nu Z\ell .
$$
Here $u\ge0$ and $Y$ is a unit remote $(2,1)$ cubic. The remaining
remote fields are two real $(1,1)$ quadratics, a $(2,0)$ quadratic
and two $(1,0)$ linear forms, followed by a scalar $\nu$.
Fix this $Y$ for the entire argument, choosing any such unit cubic
if $u=0$ and adjoining a fresh coordinate if necessary. Put
$$
\begin{gathered}
 z=\Re\langle Z(T-2),h\rangle,\quad W=\Re\langle E_5,h\rangle,\\
 X=(\Re\langle (T-1)Y,k\rangle,\Re\langle Z^2\bar Y/\sqrt2,k\rangle)^\top,
 \quad U=(u,X^\top)^\top,\qquad \chi=\mathbb E|Y|^4-2 .
\end{gathered}
$$
Then $t^2+u^2\le\pi/4$ by [the radius argument](../coupled-p14-codex-4db8/PROOF.md)
§2. We have $0\le\chi\le42$ by [Scaled §4](../overlap-p14-codex-4db8/SCALED.md)
and [Shared §4](../shared-codex-6832/PROOF.md).

## 2. A projection estimate from the exact folded-normal difference

For $\lambda>0$ the left hand side of Radial (3) satisfies
$$
\begin{aligned}
 D_\lambda={}&u^2+\|C_i\|^2+\frac{\lambda}{\lambda+2\rho}\|C_r\|^2+
 \frac{\lambda}{\lambda+\rho}\|D_2\|^2+
 \frac{\|L_1-\sqrt2 M_1\|^2}{3+2\rho/\lambda}\\
 \le{}&\pi/4+\lambda^2-2\lambda t+2\delta\lambda,\qquad
 \rho=.123,\quad\delta=.002776 .                                      \tag{1}
\end{aligned}
$$

To see this, take the auxiliary cubic
$$
 V=q'+Z(C'_r+iC'_i)+\bar ZD'_2+(T-1)J_1-Z^2\bar J_1
$$
with arbitrary fields of the indicated grades. For $Z=(A+iA')/\sqrt2$
we have $\sqrt2\Re V=x_0+bA$ with $(x_0,b)$ independent of the real
standard normal $A$. The cancellation of $A^2$ gives the real second
chaos variable
$$
 b=C'_r+\Re D'_2-\sqrt2 A'\Im J_1,\qquad
 \mathbb E b^2=\|C'_r\|^2+\|D'_2\|^2/2+\|J_1\|^2 .
$$
Let $G$ be a real standard normal and $H(z,s)=\mathbb E|z+sG|$.
By circularity before conditioning, replacing an independent
$\lambda Z'$ in $V+\lambda Z'$ by an equiprobable $\pm\lambda Z$
increases the expected modulus by
$\lambda\mathbb E F(|b|/\lambda,|x_0|/\lambda)$, where
$$
 F(x,z)=\frac{\pi}{2\sqrt2}
 \left(\frac{H(z,1+x)+H(z,|1-x|)}2-H(z,\sqrt{1+x^2})\right).
$$

**Uniform envelope.** With $a_i=i/20$ and
$c_i=10^{-7}(73424,102460,189825,213122,329230,0,1069371)_i$,
$i=1,\ldots,7$, the following holds for all $x,z\ge0$.
$$
 F(x,z)\le10^{-6}+M(x),\qquad
 M(x)=.1978 x^2-\sum_i c_i (x-a_i)_+^2 .                         \tag{2}
$$

Here is the justification for the one-dimensional checks in
[projection.py](../../code/coupled-codex-0ee5/projection.py).
For $s>0$,
$$
 H(z,s)=z\,\operatorname{erf}(z/(\sqrt2s))+
 s\sqrt{2/\pi}\exp(-z^2/(2s^2)),\quad H_z=\operatorname{erf}(z/(\sqrt2s)).
$$
For $x>0$ there is exactly one positive maximum in $z$. In fact, off
$x=1$ the second derivative in $z$ divided by the positive central
Gaussian density has the sign of a positive decreasing exponential
plus a positive increasing exponential minus a constant, in $z^2$.
This function is strictly convex, positive at zero by strict convexity
of $v^{-1/2}$ at the two variances, and positive near infinity. The first
derivative starts at zero, becomes positive and approaches zero from
below because the largest standard deviation $1+x$ has the slowest
decaying tail. Thus the second derivative changes sign twice and the
first derivative has exactly one positive zero. At $x=1$ the term with
zero variance is $z$. The right derivative starts positive and the
second derivative after division has just the increasing exponential
minus a constant. The same maximum conclusion follows. At $x=0$,
$F=0$.

For $x=i/1000$ through 3, the script certifies opposite derivative
signs at distance $10^{-7}$ on either side of a proposed point. The
absolute derivative is bounded by $\pi/(2\sqrt2)$, so the value there
plus the corresponding error bounds the maximum. These bounds are
below $M(x)+3\cdot10^{-7}$. To interpolate at fixed $z$, the first
two terms in parentheses are convex in $x$ by evenness and convexity
in the scale. The second derivative of $H(z,\sqrt{1+x^2})$ in $x$
is at most $\sqrt{2/\pi}(1+2/\exp(1))$ by the formula for $H$.
After the outside factor this is below 2. Also $0\le M''\le.3956$
on each smooth piece and $M'$ is continuous. The two chord errors
together cost at most $(2+.3956)10^{-6}/8$, proving (2) up to 3.
For $x\ge3$ replace the subtracted term by $H(z,x)$. The second
difference is bounded using $H_{ss}\le\sqrt{2/\pi}\,2/(s\exp(1))$,
giving $F\le\sqrt\pi/(2\exp(1)(x-1))<.2<M(3)\le M(x)$.

Let $v=\mathbb E b^2/\lambda^2$. By the
[Janson squared-excess theorem](../../../../janson-chaos/main.tex),
$\mathbb E(|b|/\lambda-a)_+^2\ge J_a(v)=\mathbb E(\sqrt v|G|-a)_+^2$.
This includes $v=0$. Each $J_a$ is convex by pointwise differentiation
on its active interval. With $\sigma=\sqrt{.088}$,
$T_a=\mathbb P(|G|>a/\sigma)$, its tangent gives
$$
 J_a(v)\ge T_a v-a\left(\sigma\sqrt{2/\pi}\exp(-a^2/(2\sigma^2))-aT_a\right).
$$
Inserting these seven tangents in (2) gives slope below $\rho$ and
intercept below $\delta$. Test $V+\lambda Z$ against $f$ and
$V-\lambda Z$ against $-g$. The
[buffered cubic comparison](../../../../Grothe/LowerAnalytic/BufferedCubicRadius.lean)
and $2\mu\sqrt y\le\mu^2+y$ at $\mu=\sqrt\pi/2$ give
$$
 2\lambda t+2\Re\langle V,Qk\rangle
 \le\pi/4+\lambda^2+\|V\|^2+2\rho\,\mathbb E b^2/\lambda+2\delta\lambda .
$$
Maximizing the resulting diagonal quadratic over $q',C'_i,C'_r,D'_2,J_1$
gives (1), since the two occurrences of $J_1$ contribute $3\|J_1\|^2$.

## 3. Keeping the three projected forms

Take rows $i=1,2,3$ with their gates $M_i$ (size three), $O_i$ (size two),
visible coefficients $L_i,B_i$, a scale $\sigma_i$, and
$y_i=\sigma_i((1,0,0)^\top+b_i)$ as in
[Bridge §2](../bridge-codex-0ee5/PROOF.md). Write $H=25/31$, $C=94/1953$.
For a price $P_i\ge\mathbb E\Psi_i(\sigma_i|Y|)$ including node slack,
we have the following refinement of Bridge (2).
$$
 Hs-p_1-C\kappa\le P_i-2L_i t-2B_i z+Hu^2-U^\top M_iU-2y_i^\top U-\mathcal R_i .
                                                                    \tag{3}
$$

To specify $\mathcal R_i$ use the real test coordinates of the table
in Radial §3. They are the pairings of $k$ with the tests before rotation,
or equivalently of $e^{-i\arg Z}k$ with the rotated tests. Write $a$ for
the coefficient vector in each block. Sum the following forms over all
the indicated blocks, with both real components included.

| Block | Vector $v$ | Contribution to $\mathcal R_i$ |
|---|---|---|
| Linear | $(a_3,a_1,a_2)$ | $v^\top(M_i-\operatorname{diag}(-1,H,H))v$ |
| Visible | $(a_2,a_1)$ | $v^\top(O_i-\operatorname{diag}(-1,H))v$ |
| Real and imaginary quadratics | $(a_1,a_2)$ | $v^\top(O_i-\operatorname{diag}(H,0))v$ |

The first line is Radial (6). For the other two, the odd visible
coefficients of the fibre are the pairings against $Z$ and $Z\ell$,
in that order. On projecting this pair onto the remote constants,
its coordinates are the visible linear and cubic coefficients. On
projecting onto the remote $(1,1)$ space they are the cubic and
quintic coefficients attached to the same quadratic. This space is
the complexification of its real part, so a real orthonormal basis
and its multiples by $i$ give precisely the two real blocks. Orthogonality
separates the two projections and their remainder for the form $O_i$.
The remainder is nonnegative. Subtract the required linear and cubic
diagonals on the two projections, keeping the difference in each case.
The same decomposition of the even triple uses remote linear and
remote cubic spaces. On the latter project onto the real line through
$Y$ as in Bridge. On the former the last fibre coefficient is conjugated,
giving the indicated linear ordering also for imaginary directions.

The [Lean proof](../../../../Grothe/LowerAnalytic/KSide.lean)
establishes this strengthening of the k-side inequality for positive
gates and separately the nonnegativity of the three forms under the
usual subtracted-gate hypotheses. The original `kside` used in the main
proof follows by dropping those forms. Apply the unchanged integrated
fibre inequality as in Bridge to obtain (3).

**Using the same fourth moment.** We split $\sqrt\chi$ at
$0,.2,.3,.4,.5,.6,6.5$. For each row and scale use the Stein tests of
[the original calculation, §3](../two-bounds-codex-0ee5/PROOF.md),
Bridge, [Orbit](../orbit-codex-0ee5/PROOF.md), and
[Joint](../joint-codex-6832/PROOF.md). For rows 2 and 3 the [generator](../../code/coupled-codex-0ee5/generate.py)
also searches on the corrected chords of Law. The new scales are
$.430,.435,\ldots,.510$ and $.455,.460,\ldots,.525$, respectively.
It calls the original second-order cone search and then repairs the
rounded coefficients by the original rational test. In the local output
the scales are in thousandths, the common radius knots in millionths and
each pair of arrays gives the six polynomial parameters and the values
of the Stein function in units of $10^{-14}$. The function is piecewise affine in squared radius.
The same rational Bernstein test checks each majorization on the entire
half-line, including the translated polynomial on the last ray.

In particular the bound for **each** validated test is global in $\chi$.
Its cost before adding the $10^{-11}$ slack is
$$
 a_0+.886226926 a_1+a_2+(2+\chi)a_4+
 (6+9\chi+40.45313\chi^{3/2})a_6+D\chi/3 .
$$
Since $a_6\ge0$, take the maximum at the two endpoints of a subinterval
in $\chi$, then minimize over tests. Maximize over the subintervals
of a band. The mesh contains all band endpoints and the script uses the
same test at the two ends of each subinterval. This order matters
because the lower envelope of convex functions need not be convex.
At scale zero we use the zero node directly.

## 4. Recovering two penalties from the displaced estimate

Work with the physical coefficients of $V_1$. Put $t_c=.69$,
$p=1/\epsilon$, and take $h_0<0<h_2$ as in
[Joint §3](../joint-codex-6832/PROOF.md). Use its two nodes at
$\sigma=.360,.370$, together with the following two at the same $t_c$.
Here $R$ is the scale from [Displaced](../overlap-p14-codex-4db8/DISPLACED.md),
$v_0=R\sigma/\epsilon$, and $\mathbf d=\epsilon v_0(.065846,.037758)^\top$.

| Band | $\sigma$ | $R$ | Shifts in units of $10^{-8}$ | $G_0$ | $b_0$ upper | $c_2$ lower | $a_5$ upper |
|---|---|---|---|---|---|---|---|
| 3 | .300 | 1.105 | $(-932887,441894)$ | .71264300 | .71327000 | .15688100 | .01195900 |
| 12 | .385 | 1.168 | $(-1529214,724365)$ | .71247340 | .76496940 | .16137300 | .00824690 |

The [node checker](../../code/coupled-codex-0ee5/node.py) verifies the
directed bounds against the displaced saddle and checks its offsets
in the original bands. $G_0$ includes the Gaussian baseline and
displacement cost, in physical units. At $.300$ add
$R\sigma^4\cdot42\cdot.002771/16$ to obtain $G$. At $.385$ use instead
$$
 G=G_0+\frac{R\sigma^4\chi_{\max}}{16}
                 \frac{.002165+.26\cdot7.3}{1-.26}.                 \tag{4}
$$
Here $\chi_{\max}$ is the upper endpoint of the current band in
$\chi$. This node is used only up to $\chi=.36$.
Let $a=.0285,\ b=.007$ at this node and $a=b=0$ at the other three.

**Claim.** With the exact center $a_*$ in place of its upper bound
$a_5$ and $D_5=\eta W-a_*$, one can retain the following penalties
in Joint (2) for $t\le t_c$.
$$
\begin{aligned}
 V_1\le{}&G+t^2-t_c^2+2(b_0+h_0 D_5)(t_c-t)+\epsilon(u-v_0)^2\\
 &-p(\epsilon z/\sqrt2+c_2+h_2D_5)^2-\eta|X+\mathbf d/\eta|^2\\
 &-a(s-u^2)-b\|Sh-(a_*/\eta)E_5\|^2.                            \tag{5}
\end{aligned}
$$
Here and in the derivation of (5), use the exact $b_0,c_2$ before
directed rounding. Freeze the remote dual at $\epsilon v_0Y$ as
in Joint. The cost of this substitution is exactly $\epsilon(u-v_0)^2$.
Keep the actual maximizing dual variables for the other positive
projections. The three defender squares in the second line of (5)
are exactly the squares in Joint and are disjoint from the attack
costs estimated below. This justifies (5) at all three ordinary nodes.

**The last node.** Divide by $R$ as in
[Scaled §1](../overlap-p14-codex-4db8/SCALED.md). Let $\Delta$ be the
change from Gaussian to actual law at the shifted center, before
optimizing the responses. In the notation of
[Entropy §2](../overlap-p14-codex-4db8/ENTROPY.md), this is the change
in $\mathbb E\Psi$ plus the three shifted center coefficients times
$\Delta a_0,\Delta a_2,\Delta a_5$. For the six even responses
(including the scalar increment about this center) and two mixed
linear forms, the excess after the support bound is at most
$\Delta+\mathcal L(y)-\mathcal Q(y)$, with $\mathcal L$ real linear
and $\mathcal Q$ the sum of the quadratic prices below. The nine minus
variables are handled separately.

By Displaced §§1–3,
$$
 \Delta+\sup_y(\mathcal L(y)-\mathcal Q(y))
       \le .002165\,\chi\sigma^4/16 .                              \tag{6}
$$
In detail, use the lower prices $K M_i$ on the six real or complex
coordinates in the even completion of squares and $.96J$ on the mixed
forms. Here $M_i$ denotes the scalar response prices of Entropy §2.
The imaginary sixth coordinate has zero linear term and price at least
$3.05$. Displaced checks the conditional inequalities with these prices.
In the last line of [Conditional §2](../overlap-p14-codex-4db8/CONDITIONAL.md)
the integral of the squared lift is $\chi/4$. Keeping this mass before
the final relaxation to $42/4$ gives (6). In particular (6) bounds the
completed squares on the whole response space. Set $\gamma=.26$ and
$r=1-\gamma$. Apply (6) at $ry$. By homogeneity,
$$
 r\bigl(\Delta+\mathcal L(y)-\mathcal Q(y)\bigr)
 =\Delta+\mathcal L(ry)-\mathcal Q(ry)-\gamma\Delta
   -\gamma r\mathcal Q(y).
$$
Dividing by $r>0$ gives
$$
 \Delta+\mathcal L(y)-\mathcal Q(y)
 \le\frac{.002165\,\chi\sigma^4/16-\gamma\Delta}{1-\gamma}
      -\gamma\mathcal Q(y).                                      \tag{7}
$$

To bound $-\Delta$, use the signed identity of Entropy §3 and
[Coupled §§4.2–4.3](../coupled-p14-codex-4db8/PROOF.md) **before**
adding any squares. With $W_*$ using the displaced center,
$$
 -\Delta=\frac{\sigma^4}4\int W_*(\sigma^2s/2)\,d\lambda_0(s),
 \qquad \lambda_0([0,\infty))=\chi/4 .
$$
Conditionally, $s$ is the sum of three independent normal squares
with arbitrary means and variances $1,(1+r^3)/2,(1-r^3)/2$ for an
interpolation parameter $0\le r\le1$. The outer weights are nonnegative.
For a positive rate $l$ the conditional expectation of
$\exp(-l\sigma^2s/2)$ is at most $(1+l\sigma^2)^{-1}$. Indeed the first
variance gives one inverse square root and the product of the other
two denominator factors is at least $1+l\sigma^2$.

Use the 33 rates of [the displaced transforms](../../code/overlap-p14-codex-4db8/t74.txt).
Counting the rate as column zero, interpolate columns 1 and 10
with parameter $\sigma^2/.317^2$ (extrapolation is allowed).
Add columns 19–21 times the corresponding normalized offsets in
[Adaptive (1)](../overlap-p14-codex-4db8/ADAPTIVE.md), maximizing each
product over its offset error. This gives an upper coefficient $c_l$
for each rate. Displaced §3 bounds the uniform residual by the second
entry of the endpoint row in millionths, say $D_{\rm err}$. The
checker verifies
$$
 D_{\rm err}+\sum_l\frac{(c_l)_+}{1+l\sigma^2}<7.3.
$$
Thus $-\Delta\le7.3\chi\sigma^4/16$, also when the deficit measure
vanishes. Substitution in (7) and multiplication by $R$ give (4).

**Identifying the recovered squares.** The minimum eigenvalue of
$J$ exceeds $.21$ and $\min K M_i>2.3$ by the band checks. The two
mixed dual variables are $\epsilon(L_1,M_1)/R$. The physical quintic
dual is $\eta Sh$ before division, centered at $a_* E_5$ in the even
variables. Thus the recovered coefficients on the mixed cubic and
on the six even response squares of $Sh$ are at least
$$
 .26\cdot.96\cdot.21\,\epsilon^2/R>a,\qquad
 .26\cdot2.3\,\eta^2/R>b.
$$
For the remaining variables, [Entropy §1](../overlap-p14-codex-4db8/ENTROPY.md)
gives the normalizations $n_1=p-.075^2/\eta$ and
$n_3=p-.45^2-.07^2/\eta$ on the other three cubic attacks
and $1/\eta$ on the other six quintic attacks. The off-diagonal term
of the minus price has expectation zero by centering. The unused
diagonal after division is $R-1.105$, yielding physical coefficients
$(R-1.105)\min(n_1,n_3)\epsilon^2/R>a$ and $(R-1.105)\eta/R>b$.
These cover the full complement by the mutually orthogonal visible
Wick decomposition of [Coupled §2](../coupled-p14-codex-4db8/PROOF.md).
This proves (5).

For later use the checker verifies $0<a_*<a_5$ and
$2\eta(a_5-a_*)<a_*^2$ at the last node. Since $|W|\le1$,
$$
 -b\|Sh-(a_*/\eta)E_5\|^2
 \le -b\|Sh\|^2+2b(a_5/\eta)W .                                  \tag{8}
$$
This takes care of rounding even when $W$ is negative.

## 5. One quadratic bound in the visible and remote amplitudes

Fix a band of $\chi$. Take nonnegative multiples $\alpha_i$ of (3),
with repetitions at different scales allowed. Write $A=\sum_i\alpha_i$
and $\mathcal P,L_*,\beta_*,M,O,y_*$ for the weighted sums of
$P_i,L_i,B_i,M_i,O_i,y_i$, respectively. Take $d\ge0$ times the slack in (1)
and $0\le N<w$ times (5). For a trial with parameters $\lambda,\tau_0$
define
$$
 \tau=\tau_0-\epsilon h_0(t-\lambda)/h_2,\qquad
 D_0=2N\eta(h_0(t_c-t)-\tau h_2/\epsilon),\qquad
 D=D_0+2Nb a_5/\eta .
$$
Only use the trial where $t\le t_c$ and either $N=0$ or $\tau\ge0$.
Then $D_0\le0$ and both $D_0,D$ are constant in $t$. Linearize the
negative visible square using $-x^2\le\tau^2-2\tau x$ and apply (8).
Now the directed bounds on $b_0,c_2,a_*$ apply with their stated signs.
This gives
$$
\begin{aligned}
 NV_1\le{}&Nt^2+C_N(t,u)+DW-\sqrt2 N\tau z-2N\mathbf d\cdot X
       -N\eta|X|^2-Na(s-u^2)-Nb\|Sh\|^2,\\
 C_N(t,u)={}&N\left[G-t_c^2+2b_0(t_c-t)+\epsilon(u-v_0)^2-
    |\mathbf d|^2/\eta+(\tau^2-2\tau c_2)/\epsilon\right]-D_0a_5/\eta .
\end{aligned}
$$
In particular the constant uses $D_0$, whereas the radial integration
uses $D$.

Set
$$
 e_0=e-N\epsilon,\quad j_k=j-N\eta,\quad j_h=j_k-Nb,\quad
 m=j_h-AC,\quad p_0=1-N-A,\quad h_*=e_0-Na-AH .
$$
Check $e_0,j_k,j_h>0$ and $m,p_0\ge0$. In $V_w-NV_1$ combined with
the last display, the coefficient of $\|Sh\|^2$ is now $j_h$.
Use $\|Sh\|^2\le1-\kappa-t^2-\|Qh\|^2$, $\|Qh\|^2\ge z^2/2$.
The coefficient of $\kappa$ after (3) is $-m$.

For free $L,B$ put $F=r(L+B(T-2)+D\ell_5)$.
Use the radial inequality of Radial §3 with $x\ge y>0$ and
$4y(x-y)\ge F^2$. Writing $K=e^{-i\arg Z}k=K_x+iK_y$, it gives
$$
 Lt+Bz+DW\le\mathbb E x-\mathbb E(xK_x^2+yK_y^2).
$$
Thus the $W$ term disappears and the energy to subtract is
$\mathcal E=\mathbb E((x+m)K_x^2+(y+m)K_y^2)$.
The remaining terms involving $k$, apart from the scalar terms below,
are
$$
\begin{aligned}
 &h_*s+Na u^2-p_0p_1-j_k\|Sk\|^2-dD_\lambda-\mathcal E\\
 &\quad-U^\top M U-2y_*^\top U-2N\mathbf d\cdot X-N\eta|X|^2
       -\sum_i\alpha_i\mathcal R_i .
\end{aligned}                                                       \tag{9}
$$

For each block use the inverse $G^{-1}$ of the upper Gram bound from
Radial §3 with weights $x+m,y+m$. This lower bounds its part of
$\mathcal E$ as a quadratic form in the measured coordinates. The
orthogonality there uses angular frequencies and remote Wick spaces,
so it does not require independence of the different remote fields.
Subtract the fifth-order coefficients measured in those blocks using
Bessel and $j_k>0$. The linear coefficients exhaust $Pk$.
For the nonremote blocks check positivity after adding the following
matrices to $G^{-1}$. In the table $O^{\rm rev}$ reverses the order
of both rows and columns, and $\Pi a=(a_3,a_1,a_2)^\top$.

| Block | Matrix to add |
|---|---|
| Imaginary quadratic | $\operatorname{diag}(d-h_*-AH,j_k)+O$ |
| Real quadratic | $\operatorname{diag}(d\lambda/(\lambda+2\rho)-h_*-AH,j_k)+O$ |
| Holomorphic quadratic | $\operatorname{diag}(d\lambda/(\lambda+\rho)-h_*,j_k,j_k)$ |
| Visible | $\operatorname{diag}(-h_*-AH,p_0+A,j_k)+(O^{\rm rev}\oplus 0)$ |
| Linear | $\operatorname{diag}(-e_0+Na,-e_0+Na,1-N,j_k,j_k)+\Pi^\top M\Pi+d\,vv^\top/(3+2\rho/\lambda)$ |

Here $v=(1,-\sqrt2,0,0,0)^\top$. For both visible blocks use the
imaginary Gram bound since $x\ge y$. The first two and fourth rows
include the new odd forms of §3. These checks make the nonremote
terms in (9) nonpositive.

The remote block has $h_*+Na=e_0-AH$ on $u^2$ and $j_k+N\eta=j$ on
the quintic squares. Set
$$
 R_*=G_{\rm rem}^{-1}+M+\operatorname{diag}(d-e_0+AH,j,j),\qquad
 v_X=(R_*)_{X0}u+(y_*)_X+N\mathbf d .
$$
Check $(R_*)_{XX}\succ0$ and maximize over $X$. Independently
maximize over $z$ with quadratic coefficient $-(e_0+j_h)/2$.
Combining the remaining scalars gives
$$
\begin{aligned}
 V_w\le{}&j_h+(1-j_h)t^2+\mathcal P-2L_*t+AHu^2
           +d(\pi/4+\lambda^2-2\lambda t+2\delta\lambda)\\
 &+\mathbb E x-Lt+C_N(t,u)
           +\frac{(2\beta_*+B+\sqrt2 N\tau)^2}{2(e_0+j_h)}\\
 &-(R_*)_{00}u^2-2(y_*)_0u+v_X^\top (R_*)_{XX}^{-1}v_X .           \tag{10}
\end{aligned}
$$

## 6. Certificate and transfer

Each radial trial in the local output contains
$10^6\lambda$, a list of triples $(i,1000\sigma_i,10^8\alpha_i)$,
then a list starting with the node index in the order
$.360,.370,.300,.385$. The remaining entries are $d,N,\tau_0,L,B$
and the 17 positive ordinates of Radial §6, all multiplied by $10^8$.
The checker reuses [the radial integration and Gram routines](../../code/overlap-p14-codex-4db8/radial_game.py).
They pad the two diagonals for the chord error of $F$ at mesh $.001$
through 5, use a tail majorant beyond 5, and integrate linear upper
bounds on the two reciprocal weights. Arb at 160 bits encloses the
moments, leading minors and inverses. The only floating-point proposal
during the new projection check is the center of the stationary point
bracket. Both signs are verified with Arb.

For $t\le.44$ use the [elliptic bound](../cubic-carrier-ellipse-codex-a7c4/ELLIPTIC.md)
$s+.862^2t^2\le\pi/4$ in $V_w\le j+(1-j)t^2+(e-j)s$.
For $.44\le t\le.69$ we have $0\le u\le.8$. Use (10) together
with the ordinary single-row bounds of Bridge §2 at
$A=(e-j)/(H-C),\ \Delta=j-AC>0$. In (10) the constant and two
univariate quadratics are evaluated separately. Round their coefficients
up to multiples of $10^{-13}$, valid for $t,u\ge0$. The checker
bisects rectangles and accepts a bound when its maximum is strictly
below the cap and its validity condition holds throughout. It checks
endpoints and any concave interior maximum in each variable and can
exclude a rectangle by $t^2+u^2>\pi/4$ at its lower corner.

| $\sqrt\chi$ | Radial trials | Accepted rectangles | Upper bound on the largest price |
|---|---:|---:|---:|
| $[0,.2]$ | 24 | 132 | .712882297 |
| $[.2,.3]$ | 20 | 130 | .712882260 |
| $[.3,.4]$ | 18 | 129 | .712880251 |
| $[.4,.5]$ | 16 | 172 | .712881593 |
| $[.5,.6]$ | 16 | 138 | .712880765 |
| $[.6,6.5]$ | 18 | 167 | .712882184 |

On $[.69,.75]$ and $[.75,.81]$ replay the
[Prism covers](../prism-codex-0ee5/PROOF.md) with tighter stopping
values $.713000$ for $V_{1/4}$ and $.713072$ for $V_0$. This takes
34 and 148 rectangles. By [Shared §3](../shared-codex-6832/PROOF.md)
we have $V_1<F_*=1000/1403-10^{-5}$ on both intervals. For
$q=(4w-1)/3$ the two upper bounds
$(1-q).713000+qF_*$ and $(1-w).713072+wF_*$ are below $B_*$.
On $[.81,\sqrt\pi/2]$ use Shared §4 at the new weight. Across
127 intervals, including 54 split by fourth moment, the maximum
combined endpoint price is below $.712882535$. The tightest endpoint
is $t=.8495$ in the band $22\le\chi\le23$.

Finally rotate $g$ by a constant phase to bound the absolute payoff.
For each finite measurable partition take the matrix of pairings of
indicators under $T_w$. Its scalar optimum is at most $B_*$. In
dimension $n$, the normalized Gaussian vector has $L^2$ distance
at most $1/\sqrt n$ from the Gaussian vector divided by $\sqrt n$,
by the variance of its squared norm. The latter gives payoff one since
$T_w$ fixes linear coordinates. The operator norm is one. Approximating
the normalized vector on both sides by simple unit-vector maps and
letting $n$ increase gives $1\le B_* K_G^{\mathbb C}$.

## Replay

The numerical witnesses are generated locally from the public rows
and warm starts in Radial §6. The generator looks for a large value of
the minimum of the current bounds on a grid, refines the point by
Nelder–Mead, and optimizes a new trial at that point by sequential
quadratic programming. For this proposal it uses 11 Gauss–Legendre
points per segment and differentiates the inverse Gram matrices.
These approximations only select trial parameters. The separate
verification process reads integers, reconstructs the prices and
checks the entire domain, including the radial tails. A failed search
or a failed check establishes no bound.

Run these commands from the repository root in an environment with
the pinned Lean and Python 3.12. The generator requires NumPy, SciPy,
Clarabel and python-flint. The tested versions on Linux were 2.3.5,
1.17.0, 0.11.1 and 0.9.0 respectively. It creates a new local directory
and forks five workers for the fibre searches, then six for the radial
searches. The verifier also uses fork and needs only python-flint and
the Python standard library.
The counts above describe one run and may vary with solver versions.

~~~sh
lake build Grothe.LowerAnalytic.KSide
work=$(mktemp -d)
code=research/higher-degree/code/coupled-codex-0ee5
python3 -B "$code/generate.py" "$work/proposals"
python3 -B "$code/verify.py" "$work/proposals"
~~~

The [driver](../../code/coupled-codex-0ee5/verify.py) checks (2),
the Stein prices, node arithmetic, the radial and intermediate covers
and the peak combination. It takes the earlier analytic results and
support certificates as inputs, in particular the uniform transforms
and support estimates of Displaced. It does not regenerate their
full box subdivisions. The full degree-five game at $w=1$ and the
lower target $1.403$ remain open.
