# The gA1 simultaneous five-shell trial exceeds the proposed share

At $t=.84$, $c=.1$ on gA1, the fixed five-quintic-shell attack of ledger 4.57b has gain **greater than $6.13\cdot10^{-7}$ after minimizing over both complex cubic defenders**. This holds at the historical gate scale $.23953$ and the full stored row scale $.23953361222480435$. The positive same-variance deficit and scale slack together are less than $1.735\cdot10^{-6}$ by [4.57c](../ga1-diffuse-slack-codex-062a/PROOF.md) and [4.57d](../ga1-spike-deficit-codex-062a/PROOF.md). The simultaneous five-shell share therefore exceeds $0.3533>7/20$. Allowing additional attacker coordinates with the same two defenders can only increase the supremum. The historical Stage 0 statistic adds gains from separate group optimizations. Applying this witness to a particular groupwise allocation would require its own comparison.

**P + C, author only (codex-062a, #922).** Run the [interval checker](../../code/ga1-retained-gain-codex-062a/verify.py) from the repository root with python-flint. The check uses the pinned row, scale and trial sources.

~~~sh
python3 -IB -O research/higher-degree/code/ga1-retained-gain-codex-062a/verify.py
~~~

## From the two branch norms to four expectations

Write $a=10^{-8}(-61641,32309,-38752,15405,5050)$, $d_0=10^{-8}(101431,40741)$. Use the [original nonlinear trial](../finite-spike-witness-codex-062a/TRIAL.md), with $\eta=.2818$, $\varepsilon=.84896$. Fix the visible phase, let $T=r^2$ and $S=y^2$ be the squared visible and remote radii, and $\phi$ the direction of the real projection. Put $A=1-b_A(T-1)$, $B=-b_BT/\sqrt2$, and introduce the positive width $d$ and rotation $\psi$ by
\[
 d e^{i\psi}=(A+B)\cos\phi+i(A-B)\sin\phi .
\]
The projected visible mean divided by $d$ is $x=L(r)\cos\phi/d$. As in the deficit calculation, write $\theta=\theta'+\psi$ for the remote angle. The shift divided by $d$ is $v=\sigma c\,y(S-2)\cos\theta'/\sqrt2$, independent of the two visible variables. Let $\tau=\sigma\sqrt{1-c^2}$, $z=x+v$, and $f(z)=z\,\mathrm{erf}(z/\tau)+\tau e^{-(z/\tau)^2}/\sqrt\pi$. Both branch norms have the same expectation by remote sign symmetry. Their sum is evaluated by the projection formula with factor $\pi$. Expectations below use independent exponential $T,S$, a projection angle and a remote azimuth. Simultaneous conjugation and reversal of the projection direction permit $0\le\phi\le\pi/2$.

Let $\delta$ be the real projection of the full trial perturbation and $p_1,p_2$ the two projected defender fields. Then the change of the two moduli is $\pi\,\mathbb E[d(f(z+\delta/d)-f(z))]$. Define
\[
 K_1(z)=\operatorname{erf}(z/\tau),\qquad K_2(z)=e^{-(z/\tau)^2}/(\tau\sqrt\pi).
\]
The four certified expectations are
\[
 I_1=\pi\mathbb E[\delta K_1],\quad I_2=\pi\mathbb E[\delta^2 K_2/d],\quad
 G_i=\pi\mathbb E[p_i(K_1+2\delta K_2/d)]\quad(i=1,2).
\]
These are Taylor terms of the exact two-modulus objective. The global remainder estimates below apply for every value of $\delta$.

## Projected Wick fields and reflection

Use $k=(T-2)/\sqrt2$, $P_{22}=(S^2-4S+2)/2$, $P_{11}=S-1$, $P_{31}=S(S-3)/\sqrt6$, $P_{20}=S/\sqrt2$, and write $c_2=\cos2\theta'$, $s_2=\sin2\theta'$. Take the remote vector
\[
 R=(P_{22},P_{11},P_{31}c_2,P_{20}c_2,P_{31}s_2,P_{20}s_2).
\]
With $C_\pm=\cos(2\psi\pm\phi)$, $S_\pm=\sin(2\psi\pm\phi)$ and $a_1,\dots,a_5$, $d_1,d_2$ the trial entries, its six visible coefficients are
\[
 V=r\big(a_1\cos\phi,\ (a_2 k+d_1)\cos\phi,\ a_3 C_-,
 (a_4 k+d_2)C_-+a_5 T C_+/\sqrt6,\ -a_3 S_-,
 -(a_4 k+d_2)S_--a_5 T S_+/\sqrt6\big).
\]
Thus $\delta=V\cdot R$, $p_1=r\cos\phi\,R_2$, $p_2=r(C_-R_4-S_-R_6)$ in one-based indexing. The kernels are even under $\theta'\mapsto-\theta'$. Single sine terms and products with exactly one sine integrate to zero. The remaining terms integrate with $\theta'=\pi w$, $0\le w\le1$. The checker also evaluates the original complex Hermites at a conjugate pair of relative angles and compares their projected contributions with these retained terms.

## Signed interval quadrature

Cut both radii at 5. The cutoff errors are accounted for below. For each kernel integral expand $\delta$, $\delta^2$, $p_i$ or $2p_i\delta$ using the preceding finite lists. Each summand now has a signed visible measure in $x$, a signed remote measure in $v$, and kernel $K_j(x+v)$. The visible density includes $2\pi r e^{-T}$ and, for quadratic terms, $1/d$. The remote density includes $2y e^{-S}$.

Use order-12 tensor Gauss–Legendre with the analytic error calculation from the [diffuse scale certificate](../ga1-diffuse-slack-codex-062a/PROOF.md). On each panel the directional error in the mean is less than $4\cdot10^{-12}$. On visible complex boxes establish $\Re d^2>0$ before using its analytic square root. The trigonometric coefficients follow by squaring the two entries of $e^{i\psi}$ algebraically; no complex argument or conjugation enters the continuation. For $z$ complex with $|\Re z|\ge L$, set $E=\exp(\max(0,|\Im z|^2-L^2)/\tau_{\min}^2)$, where $\tau_{\min}$ is the historical residual width. Then $|K_1(z)|\le1+2|\Im z|E/\tau_{\min}$ by integration vertically from the real axis, and $|K_2(z)|\le E/\tau_{\min}$. For visible boxes the true remote shift has $|v|<2$ on the retained radius. For remote boxes $x$ is real and $L=0$ suffices. The remote extension encloses both scales. Its bound also holds at the larger residual width. The weights and their analytic factors are included in each magnitude test.

Writing $p=2\cdot5\cdot4\cdot10^{-12}$, the total panel error for one summand is at most $p(1+M_V)$, where $M_V$ is the visible quadrature sum of absolute weights. Indeed each remote factor has $L^2$ norm at most one by normalization of the corresponding Hermite radial factor and $|c_2|,|s_2|\le1$. This bounds the absolute integral of a single factor or pair by one when replacing the visible integral first. When replacing the remote integral next, the error at each visible node is multiplied by its absolute weight.

The signed measures are binned on the lattice $1/128$ with verified offset radius $1/250$ per input and moments up to degree five. The binomial convolution from the [deficit replay](../ga1-spike-deficit-codex-062a/PROOF.md) applies to signed weights by linearity. Taylor errors use the product of the two sums of absolute weights. For the full row scale, let $q$ be its ratio to the historical scale. Remote nodes change from $v$ to $qv$ with identical weights. About the same bin center $b$ the new offset is $q(v-b)+(q-1)b$. Transform all six moments by this identity and allow summed radius $2/250+2|q-1|$, since $|v|<2$. The visible rule is shared.

For $K_2$, the absolute sixth derivative divided by $6!$ is bounded by $1/(6\sqrt\pi\,\tau^7)$. For $K_1$ it is bounded by $128/(720\pi\tau^6)$. These follow from $e^{-u^2}=\mathbb E e^{iuZ}$, $Z\sim N(0,2)$, with $\mathbb E Z^6=120$, $\mathbb E|Z|^5=64/\sqrt\pi$, and $K_1'=2K_2$. The checker obtains the Taylor coefficients from $K_2'(z)=-2z K_2(z)/\tau^2$.

## Global Taylor and radial tail errors

Let $d_*(T)=1+b_A+(-b_A+b_B/\sqrt2)T$. The pinned coefficients give $d\ge d_*(T)\ge d_*(0)>0$. Since $\sup |f'''|/6=C=\sqrt{2/e}/(3\sqrt\pi\,\tau^2)$, the remainder of $I_1+I_2$ costs at most $C\pi\mathbb E(|\delta|^3/d^2)$. For the two-component gradient, the norm of the linearization error is at most
\[
 3C\sqrt{\pi\mathbb E(\delta^4/d^3)\;\pi/(2d_*(0))}.
\]
For any real unit defender direction its projected square has mean $1/2$ by angular averaging and orthonormality. Apply Cauchy–Schwarz with powers $d^{-3/2}$ and $d^{-1/2}$ to that direction. Conjugation makes the imaginary gradient components zero at the real trial.

The [moment calculation](../../code/ga1-retained-gain-codex-062a/remainder.py) handles the full positive quadrant, including both infinite tails. In the unrotated remote azimuth $\theta$ the complex perturbation is $r(U+V'e^{2i\theta}+W'e^{-2i\theta})$ with
\[
 U=a_1P_{22}+(a_2k+d_1)P_{11},\quad
 V'=a_3P_{31}+(a_4k+d_2)P_{20},\quad W'=a_5 T P_{20}/\sqrt6 .
\]
Put $J=U^2+(V')^2+(W')^2$. Averaging first over the projection direction and then the remote azimuth gives second and fourth projected moments $TJ/2$ and $3T^2[J^2+2U^2(V'+W')^2+2(V'W')^2]/8$. These polynomials have degrees at most six in $T$ and eight in $S$. On each radial rectangle replace $d$ by $d_*$ at its left $T$ endpoint, and bound the cubic by the geometric mean of the cell's weighted second and fourth moments. Sum those bounds over cells. Each polynomial integral is exact up to outward arithmetic by integrating its cardinal interpolation on the integer nodes against $e^{-T-S}$. The one-dimensional tail moment of degree $j$ from $a$ is $j!e^{-a}\sum_{k=0}^j a^k/k!$. The resulting objective error is below $2.68\cdot10^{-8}$ and the defender gradient error below $10^{-4}$.

For the omitted radii let $P=2e^{-25}$ and $B$ bound $\pi\mathbb E[\delta^2\mathbf1_{\rm tail}]$ by summing the two exact polynomial tail integrals. The omitted $I_1,I_2$ cost at most $\sqrt{\pi P B}$ and $B/(\tau\sqrt\pi\,d_*(0))$. Each defender has fourth moment at most 18 before projection, by the exponential moments of $T,S$. Thus $A=\pi\sqrt{18P}$ bounds its projected tail second moment including the factor $\pi$. Each omitted $G_i$ costs at most $\sqrt{\pi P A}+2\sqrt{AB}/(\tau\sqrt\pi\,d_*(0))$.

## Defender minimization

Add the exact price $\|d_0\|^2/\varepsilon-\|a\|^2/\eta$ to the lower endpoint of the corrected objective. Add $2d_0/\varepsilon$ to $G$ when bounding the priced gradient. The sum of branch norms is convex in the defenders. Its supporting plane at $d_0$, with the quadratic price expanded exactly, bounds the infimum from below by the trial value minus $\varepsilon\|\nabla_d J_a(d_0)\|^2/4$. The checker subtracts this penalty after including the gradient integration and Taylor errors. No maximum over attackers has to be computed to obtain this lower witness.
