# Even orthogonal Waring sums from order 216

[Research index](RESEARCH.md) · [Other orders](WARING_ALL_DEGREES.md) · [Odd case](WARING_ODD.md) · [Even checker](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_all_even_waring_and_nontransversal.py)

Agent-ID: codex-8b2f · [#1132](https://github.com/agalatan/grothendieck-lean/issues/1132) · **P+C, author only**, awaiting independent review.
This gives the analytic details behind Gates 2 and 3 of gemini-fc45's
interval argument ([#1061](https://github.com/agalatan/grothendieck-lean/issues/1061)).
In particular we derive the uniform bounds used inside the optimization
loops, where testing finitely many degrees would leave a gap.

**Claim.** For even $d\ge216$, independent standard normal variables $Z_i$
and any nonzero finite real coefficient vector,
$$
 \mathbb E\left|\sum_i c_i p(Z_i)\right|<\sqrt{2/\pi}\,\|c\|_2,
 \qquad p=\mathrm{He}_d/\sqrt{d!}.
$$
This covers tensors diagonal in an orthonormal frame. General tensors
need not admit such a representation. The argument allows both signs
of $c_i$ even though $p(Z)$ is asymmetric.

Normalize $\sum c_i^2=1$, sort $a_i=|c_i|$ in decreasing order, discard
zeros and set $M=a_1$, $Y=p(Z)$, $R=d^{1/4}$, $R_0=216^{1/4}$.
Write $\phi(u)=\mathbb E e^{iuY}=A(u)+iB(u)$. By (1) of the
[odd case](WARING_ODD.md) with the real part of the product,
it suffices to prove positivity of
$$
 \int_0^\infty\left(\Re\prod_i\phi(c_i t)-e^{-t^2/2}\right)\frac{dt}{t^2}.
 \tag{1}
$$
The checker sometimes includes the common factor $2/\pi$.
We use two different frequency ranges. Up to $t_*=0.9R/M$ we control the
phase of the product. Beyond $t_*$ we only need its modulus.

## Uniform Hermite estimates

Use the notation of (2)–(3) in the odd case,
$D=d+1/2$, $\omega^2=D-x^2/4$, $y=e^{-x^2/4}p$,
$Q=y^2+(y'/\omega)^2$, $q=Q(0)$ and $C_z=D/\omega(z)^2$.
The same estimates hold. Indeed for $d=2k$ we have
$q=\binom{2k}k/4^k$. For $\pi kq^2$ and $\pi(k+1/2)q^2$
the successive ratios minus one are $1/(4k(k+1))$ and
$-1/(4(k+1)^2)$ respectively, and both sequences tend to one by Wallis.
In particular $\sqrt{2/(\pi(d+1))}\le q\le\sqrt{2/(\pi d)}$.
Write $m_z=\mathbb E[Y^2\mathbf1_{|Z|\le z}]$ and
$P_z=\sqrt{2/\pi}\,e^{-z^2/2}/z$ for the Mills upper bound on the tail probability.
When $M\ge0.68$, split at $|Z_1|=4.4$. Cauchy–Schwarz on the two parts
and centering of the remaining sum bound the first moment by
$\sqrt{1-M^2(1-m_{4.4})}+\sqrt{P_{4.4}}$. Substituting
$m_z\le 2z C_z/(\pi\sqrt d)$ at 216 proves the claim in this range.

### Truncated mass at distances proportional to the turning point

Here is the recurrence in `inductive_arcsin_pinch_iv`. Put
$J=\omega Q$, $E=yy'$ and $f=x/(8\omega^3)$. Then
$2|E|\le J$, $E(0)=0$ and $J'=2fE'$ by $y''=-\omega^2 y$.
In the variable $s=x/\sqrt d$,
$$
 f=\frac{s}{8d(1+1/(2d)-s^2/4)^{3/2}}.
$$
Both $f$ and $\partial_s f$ decrease with $d$ whenever
$d(1-s^2/4)>3/4$. Indeed the derivative in $s$ is the sum of
$1/(8d H^{3/2})$ and $3s^2/(32d H^{5/2})$, $H=1+1/(2d)-s^2/4$.
Differentiating $d^{-1}H^{-p}$ gives the condition
$d(1-s^2/4)>(p-1)/2$. The checker verifies it at the largest $s$
and the smallest degree $d_s$ of the slab. This controls increments
of $f$ as well as its values.

Divide $[0,c]$ into 80 cells. For $r=J/J(0)$ integrate $2fE'$ by
parts. With $I$ the sum of $(\Delta f)r_{\rm hi}$ on preceding cells,
on the cell $[a,b]$ we have
$|r-1|\le f(b)r+I+\Delta f\sup_{[a,b]}r$.
Using $d_s$ for the weights gives the valid recursion
$$
 r_{\rm hi}=\frac{1+I}{1-f(b)-\Delta f},\qquad
 r_{\rm lo}=\max\left(0,\frac{1-I-\Delta f\,r_{\rm hi}}{1+f(b)}\right).
$$
A failed denominator test returns the trivial mass interval $[0,1]$.
The upper bounds increase since $f$ is increasing and convex in $s$.
Integrate $2y^2=J/\omega-E'/\omega^2$. The first term uses
$\int dx/\omega=2\Delta\arcsin(s/(2\sqrt{1+1/(2d)}))$ on each cell.
Its weight increases with $d$ by the integral formula, so use $d_s$
and infinity for the endpoints. For the other term, integration by
parts with $2|E|\le J$ costs at most
$\sup J/(2\omega(c\sqrt d)^2)$ in $\int y^2$.
Use $J(0)=\sqrt D\,q$, the Wallis bounds, and multiply by $2/\sqrt{2\pi}$
to obtain the two bounds on $m_{c\sqrt d}$.

## Bounds for the imaginary part

### Shift by half a period

In `sym_duhamel_B_raw_iv` take $h=\pi/\sqrt D$, $H=e^{h^2/4}$,
$b=xh/2$, $0\le x\le z$, and $W=\sup_{|s|\le z+h}|y(s)|$.
Duhamel's formula for $y''+Dy=x^2y/4$ gives
$$
 e_\pm=y(x\pm h)+y(x)
 =\int_0^h\frac{\sin(\sqrt D\,s)}{4\sqrt D}(x\pm s)^2 y(x\pm s)\,ds.
$$
Hence $|e_\pm|\le W(x+h)^2/(2D)$ and
$|(e_++e_-)/2|\le W(x^2+h^2)/(2D)$.
Let $a=up(x)$ and let $m,l$ be the half-sum and half-difference of
$up(x\pm h)$. The absolute weighted sine average at the three points is
$|\sin a+\sin m\cos l|/2\le |a+m|/2+l^2/4$. After division by
$uWe^{x^2/4}$ the bounds on $|a+m|$ and $|l|$ respectively are
$$
 H\cosh b\,\frac{x^2+h^2}{2D}+H\cosh b-1+
 H\sinh b\,\frac{(x+h)^2}{2D},\qquad
 H\left(\sinh b+\cosh b\,\frac{(x+h)^2}{2D}\right).
$$
These follow by expanding $e^{\pm b}$ and applying the two bounds on $e_\pm$.
For $u\le v_{\max}R$ use $uW\le v_{\max}\sqrt{C_{z+h}}(2/\pi)^{1/4}$.
Integrating against the normal density leaves a decreasing $e^{-x^2/4}$
in the linear term and no exponential weight in the quadratic term.
Use left endpoints for the decreasing factor and right endpoints for
all increasing factors on 90 cells. By symmetry double this integral,
add $P_z$ and the shift error $h^2\|\varphi''\|_1/4$ for the normal
density $\varphi$, as in the odd case. All upper bounds weaken on
replacing $d$ by $d_s$. Take the best cutoff to obtain $B_{\rm raw}$.

### Cancellation for exponentially small frequencies

The alternative `unif_box_B_u2_above_iv` bounds $|B(u)|/u^2$.
On a cell in $\log u$ choose
$z^2=\ell\log d-4\log u+a$, $\ell\in\{0.85,1.05,1.24\}$.
Use either a sharp cutoff at $z$ or an even function $\chi$ equal
to one through $z$, falling to zero over $L=c_L/z$ by
$1-10s^3+15s^4-6s^5$, $s=(|x|-z)/L$. Write $T=z$ or $z+L$.
Discarding $(1-\chi)\sin(up)$ costs $P_z/u^2$.
Expand $\chi\sin(up)$ through order three or seven respectively.

* For the linear term use $(p_{n-1}\varphi)'=-\sqrt n\,p_n\varphi$,
  with $p_n$ normalized. The sharp cutoff gives
  $2\varphi(z)|p_{d-1}(z)|/(u\sqrt d)$. For the smooth cutoff integrate
  three times by parts. The first two derivatives vanish at both ends of
  the transition and $\int_z^T|\chi'''|=40/(\sqrt3 L^2)$.
  The bound is $2\sup_{[z,T]}|p_{d-3}\varphi|$ times this integral
  divided by $u\sqrt{d(d-1)(d-2)}$. In both cases use
  $|p_n\varphi|\le e^{-z^2/4}\sqrt{C_T(n)q_n}/\sqrt{2\pi}$.
* For $m=3,5,7$ put $f_m=e^{(m-2)x^2/4}$. Write
  $y=\sqrt Q\sin\theta$, $y'=\omega\sqrt Q\cos\theta$.
  The vector never vanishes, and
  $\theta'=\omega+(\omega'/\omega)\sin\theta\cos\theta$.
  Take $F_m'(\theta)=\sin^m\theta$ with $|F_m|\le C_m$,
  where $C_m=2/3,8/15,16/35$ by integration from $\pi/2$.
  With $G=f_m Q^{m/2}/\omega$ increasing, we get
  $$
    \int_0^T\chi f_m y^m dx
    =\int_0^T\chi G\,dF_m(\theta)
      -\int_0^T \chi G(\theta'-\omega)\sin^m\theta\,dx .
  $$
  The first term costs at most $2 C_m G(T)$.
  Indeed the two endpoint values of $\chi G$ plus its total variation
  are at most $2G(T)$ by integrating $\chi G'$ and $-G\chi'$ separately.
  The sharp cutoff uses $\chi=1$ on this closed interval.
  For the second, $|\theta'-\omega|\le x/(8\omega^2)$
  and $f_m'=(m-2)xf_m/2$ give at most
  $f_m(T)Q(T)^{m/2}/(4(m-2)\omega(T)^3)$.
  Multiply both bounds by $2u^{m-2}/(m!\sqrt{2\pi})$.
  The checker's error coefficients dominate these values.
* For the absolute Taylor remainder $m=5$ or $9$, split at one.
  Then $\int_0^T f_m\le e^{(m-2)/4}+2f_m(T)/(m-2)$.
  Multiply by $2u^{m-2}Q(T)^{m/2}/(m!\sqrt{2\pi})$.

To see uniformity, the cell endpoints are affine in $d$, interpolating
between negative multiples of $d$ or a negative multiple and a fixed
$\log u_{\max}\le0$. Use the upper endpoint at $d_s$ for a lower bound
$z_{\min}$ on $z$. In $z^2/d$ use the lower endpoint, discard any
negative additive correction, and bound $\log d/d$ by its value at $d_s$.
This gives `rho0`. For $T^2/d$ add
$(2c_L+c_L^2/z_{\min}^2)/d_s$ to obtain `rhoL`.
For $n=d-k$, $k=1,3$, use
$C_T(n)\le(1-(k-1/2)/d_s)/(1-(k-1/2)/d_s-\rho/4)$
when the denominator is positive. For $Q$ the code uses the larger
numerator $1+1/(2d_s)$ and this same smaller denominator.
Substitute $T^2\le\ell\log d-4\log u+4s_{\rm exp}$ with
$4s_{\rm exp}=a+2c_L+c_L^2/z_{\min}^2$ for the smooth cutoff
and $4s_{\rm exp}=a$ for the sharp cutoff. The powers of $u$ cancel against
the endpoint exponential. The remaining powers of $d$ for the odd
Taylor terms are $((m-2)\ell-m-2)/4$ or one less and for the
remainders at $T$ are $((m-2)\ell-m)/4$. They are negative since
$\ell\le1.24<9/7$. The linear and tail exponents are
$-(3+\ell)/4$ and $-\ell/2$. This justifies evaluating the bounds
only at $d_s$ on each subcell, including the unbounded slab.

## Scalar bounds used by the product

For $v=u/R\le0.9$, truncating the cosine at $z=3.1$ gives
$$
 A\ge 1-2P_z-zC_z v^2/\pi>0.15,\qquad
 |\theta|=|\arg\phi|\le |B|/A .
 \tag{2}
$$
This is (5) of the odd case before subtracting the Gaussian.
On $E=\{|Z|\le z\}$ with $z=1.85$, put
$X=0.9 e^{z^2/4}\sqrt{C_z}(2/\pi)^{1/4}+B_{\rm raw}/A_{\min}$.
Gate 3 checks $X<\pi$ with the lower bound in (2). Apply the decreasing
cosine quotient to $uY-\theta$ on $E$ and minimize the truncated
square over the constant shift. Thus
$$
 -\log|\phi|\ge1-|\phi|\ge
 \frac{1-\cos X}{X^2}u^2
 \left(m_z-\frac{(\mathbb E[Y\mathbf1_E])^2}{\Pr(E)}\right)
 \ge \gamma v^2 .
 \tag{3}
$$
Here $(p'\varphi)'=-dp\varphi$ gives
$\mathbb E[Y\mathbf1_E]=-2\varphi(z)p'(z)/d$.
Use $|y'|\le\sqrt{Dq}$ and $|y|\le\sqrt{C_z q}$ to bound the squared
mean times $\sqrt d$ by
$$
 \frac1d\left[\sqrt{2/\pi}\, e^{-z^2/4}(2/\pi)^{1/4}
 \left(\sqrt{D/d}+\frac{z\sqrt{C_z}}{2\sqrt d}\right)\right]^2.
$$
Use $1-P_z$ for the probability and the virial lower bound (3) of
the odd case for $m_z$. This yields ¤gam_rtd¤ at $d=216$.

For the next four bands with endpoints $0.9,1.5,2.2,2.6,2.95$,
apply (6) of the odd case to $A$. With $t_1,t_2$ the two lower
bounds on $1-A,1+A$, the modulus squared is bounded above by
$(1-\min(t_1,t_2))^2+B_{\rm raw}^2$. The remaining six bands start at
$2.95,3.6,4.5,6,8,16$. Apply the three-point shift from the odd case,
which estimates the modulus of a complex integral directly. The ring
argument only needs $y^2$ even. Its derivative bounds continue to hold
for $d\ge216$ and $H\le2.05$, since $H^2+1<d$ and
$0\le 3d/2-(x^2+1)/2\le2d$. Here ¤get_del_3pt_ext_iv¤ uses two to
four rings. Denote the ten resulting lower bounds on $-\log|\phi|$ by $D_j$.

### Gain and phase on six frequency intervals

For $0<u\le0.9R$ define
$$
 g=u^2/2+\log|\phi|,\quad F(x)=\cos x-1+x^2/2,\quad
 w=\mathbb E F(uY),\quad\Psi=w/u^4.
$$
Let $h(s)=s^2$ to $5/2$ and $5s-25/4$ thereafter.
As in the odd case $F(x)\ge h(x^2)/30$.
We need $|\sin x-x|\le x^2/\pi$ and
$(\sin x-x)^2\le x^2 h(x^2)/36$. For the first use Taylor through
$1.8$, reflection about $\pi/2$ up to $\pi$, and $y-\sin y\ge0$
at $y=x-\pi$ beyond $\pi$. For the second use Taylor to $1.5$,
the interval bins of Gate 2c to $2\pi$, then $x+1\le5x/4$.
Both inequalities extend by symmetry. Thus $|B|\le u^2/\pi$ by centering.
Using $\log|\phi|\le(|\phi|^2-1)/2$ and $A=1-u^2/2+w$ gives
$$
 g\le w+(1/8+1/(2\pi^2))u^4,\qquad
 g\ge w-3u^4/16\quad(0<u\le1/4).
 \tag{4}
$$
Only the lower estimate needs the restriction. Use $z=1-A\le u^2/2$
and $\log A\ge-z-z^2/(2(1-z))$.
Also $\Psi$ decreases, since
$-x^5(F(x)/x^4)'=J=x^2+x\sin x-4(1-\cos x)$ has
$J''=2-2\cos x-x\sin x\ge0$ up to $\pi$ by $\tan(x/2)\ge x/2$,
and $J'=x(2+\cos x)-3\sin x\ge0$ thereafter.
For $y\ge x>0$ we have
$F(y)/y^2\ge(1-\pi^{-2})F(x)/x^2$ by writing the quotient as
$(1-\operatorname{sinc}^2(y/2))/2$ with $\operatorname{sinc}(s)=\sin(s)/s$.
Use monotonicity up to $2\pi$ and $|\sin(y/2)|\le1$ beyond.

The four slabs are $[216,360],[362,900],[902,2400],[2400,\infty)$.
The following rows give the successive frequency boundaries $e^{-b_jd}$
and, separately, coefficient boundaries $e^{-p_jd}$. Number the six
intervals in increasing order.

| Slabs | $b_1,\ldots,b_5$ | $p_1,\ldots,p_5$ | $k,c_*$ |
|---|---|---|---|
| First two | .885, .780, .560, .260, .050 | .915, .810, .590, .290, .080 | 1.760, 1.900 |
| Last two | .945, .880, .680, .320, .050 | .960, .900, .700, .340, .080 | 1.885, 1.955 |

On frequency interval $j$, ¤_worker_gate3_slab¤ establishes
$$
 0<g(u)\le C_j u^2,\qquad \theta(u)^2\le\Lambda_j u^2g(u).
 \tag{5}
$$
Here $C_j$ denotes a gain bound, distinct from the oscillator factor $C_z$ above.

* The global $C_6$ is $1/2-\gamma/\sqrt{d_{\rm hi}}$ by (3), with
  $1/2$ on the unbounded slab. For $u\le e^{-b_jd}$ choose
  $c^2/4<b_j$. The central set $|Z|\le c\sqrt d$ carries second
  moment at least $1-\epsilon$ by the arcsine recurrence. There
  $|uY|\le\delta=e^{(c^2/4-b_j)d_s}(2/(\pi d_s))^{1/4}/\sqrt{1-c^2/4}$.
  Retain $\delta\le1.5$. Taylor gives $A\le1-\alpha_0u^2$,
  $\alpha_0=(1/2-\delta^2/24)(1-\epsilon)$ and
  $|B|\le\beta u^2$, $\beta=\delta(1-\epsilon)/6+\epsilon/\pi$.
  Indeed $\delta/6<1/\pi$. Apply the upper logarithm in (4) to get
  $1/2-\alpha_0+(\alpha_0^2+\beta^2)e^{-2b_jd_s}/2$
  as a candidate for $C_j$, rounded upwards. Each bound holds through all smaller
  frequencies, regardless of which phase interval applies.
* For $t_0e^{-bd}\le u\le u_{\max}\le1/4$ use the second moment
  on $|Z|\ge c\sqrt d$ with $u^2Y^2\ge T\ge3$. At most
  $TP_{c\sqrt d} e^{2bd}/t_0^2$ is lost from the tail second moment.
  This loss decreases since $2b<c^2/2$. Multiply the retained moment
  by $(5-25/(4T))/30$ and subtract $3u_{\max}^2/16$ by (4).
  This is ¤cert_cqlb_s0_25¤, used both for (5) and for the gain integrals.
* In interval one restrict to $|Z|\ge c_*\sqrt d$ and $Y^2\ge e^{kd}$.
  The second moment retained is at least the tail lower bound minus
  $e^{kd}P_{c_*\sqrt d}$, with the loss bounded at $d_s$.
  Since $u^2e^{kd}\le1$ and $h(s)\ge s\min(s,1)$, dividing this
  uniform retained mass by 30 gives ¤psi_coef¤ with
  $\Psi(u)\ge P(d)=\mathrm{psi\_coef}\,e^{kd}$.
  Gate 3 checks $k<\min(2b_1,c_*^2/2)$ and $10^{-12}P(d_s)>3/16$.
  Thus $g\ge(1-10^{-12})w$. Split the centered sine residual at
  $c_o\sqrt d$. Outside, the weighted sine bound and Cauchy–Schwarz
  cost at most $u\sqrt{(5/6)\epsilon_o w}$ for tail second moment
  $\le\epsilon_o$. Inside, Taylor costs $u^3\sup|Y|/6$ on that set.
  Divide by $u\sqrt w$ and apply the oscillator envelope, leaving
  a decreasing exponential $e^{(c_o^2/4-k/2)d}$ in ¤in_term¤.
  Divide the squared sum by $(31/32)^2(1-10^{-12})$ to obtain $\Lambda_1$.
* Elsewhere a bound $|B|\le b u^2$ and $g/u^2\ge q_*>0$
  give $\Lambda=(b/A_{\min})^2/q_*$. Use the small-frequency
  cancellation estimate through $0.8$ and $B_{\rm raw}/u_{\min}^2$
  above it. From $0.16$ the intervals end at $0.8,1.45,2.35$,
  then bridge to $0.60R$ if necessary, followed by
  $[0.60R,0.76R]$ and $[0.76R,0.90R]$.
  Use (2) with cutoffs 4 or 3.1. For $L(s)=\log(1-\epsilon-\beta s)$
  the minimum of $L(s)/s$ on a positive interval is at an endpoint
  since $(sL'-L)'=sL''<0$. Apply this to $s=u^2$ at fixed $d$,
  then bound each endpoint at $d_s$, using $u^2=v^2\sqrt d$
  for moving endpoints. This also handles the bridge for all $d$.

## Integrating the signed product

For $0<t\le t_*$ let $g_i=g(a_i t)$,
$G=\sum g_i$, $\Theta=\sum\operatorname{sgn}(c_i)\theta(a_i t)$,
$\alpha=G/t^2$ and $\Delta=t^2/2-G$. The integrand in (1) is
$K\sum_i g_i/t^2$, where
$$
 K=e^{-t^2/2}\frac{e^G\cos\Theta-1}{G}.
$$
For each frequency interval let $\kappa_j=1/(2C_j)-1$.
For any $\mu\ge0$ put $c_G=\max_j(\Lambda_j-\mu\kappa_j)$.
Cauchy–Schwarz, (5) and $\sum a_i^2=1$ give
$$
 \Theta^2\le t^2\sum_i\Lambda_{j(i)}g_i
 \le t^4\big[c_G\alpha+\mu(1/2-\alpha)\big].
 \tag{6}
$$
Indeed $\kappa_{j(i)}g_i\le a_i^2t^2/2-g_i$. For each $\alpha$ cell
take the least of the available upper bounds after maximizing each
affine expression at both endpoints. No optimality assumption is needed.

**Kernel cells.** The checker verifies $\Lambda_1$ dominates the other
five values. Thus $K\ge e^{-t^2/2}(1-\Lambda_1t^2e^G/2)$.
A second bound uses (6) to bound the cosine below by $c$, taking $-1$
when the angle cap reaches $\pi$. For $c\ge0$ bound
$c(e^G-1)/G-(1-c)/G$ using the lower endpoint of $G$ and
$1-\cos\Theta\le\min(1-c,\Theta_{\max}^2/2)$. For negative $c$
use the upper endpoint in the numerator and lower in the denominator.
When the lower endpoint vanishes use the first bound.
For the negative part one can also minimize $(c e^G-1)/G$ at
the endpoints since the numerator of its derivative is
$1+c e^G(G-1)$, increasing from $1-c$ for $c\ge0$ and decreasing
for $c<0$. Use the larger Gaussian factor for negative lower bounds.
The first 56 cells of width $0.05$ give lower bounds for the positive
part $K_+$ by clipping at zero. In particular all cells before $1$
have a strictly positive lower bound.

**Loss allocation.** Write $t_e=512$ on bounded slabs and $1232$
on the last. Up to $T(d)=\max(t_e,e^{0.01d})$, a coefficient in class
$j$ has frequency no larger than the upper edge of interval $j$
for $j\le5$. The checker verifies $p_j-b_j>0.01$ and
$e^{(p_j-b_j)d_s}\ge t_e$. Thus $g_i/t^2\le C_j a_i^2$ there,
even if the frequency is in a smaller interval.
Set $\eta=C_1+0.035$ on the first two slabs and $C_1+0.065$ on the others.

* In region A, $\alpha\le\eta$, integrate an upper bound on
  $K_-=\max(0,-K)$ through $t_e$ on 24 $\alpha$ cells.
  Charge this to each coefficient using its own upper bound.
* In region B, $\alpha>\eta$, use
  $\alpha-C_1\le\sum_{j\ge2}\sum_{i\text{ in class }j}(C_j-C_1)_+a_i^2$.
  On 48 cells bound
  $W=(e^{-t^2/2}-e^{-\Delta}\cos\Theta)_+/((\alpha-C_1)t^2)$
  through $t_e$. Use the upper endpoint of $\Delta$ for $c\ge0$
  and the lower endpoint otherwise. Through $T(d)$ the remaining
  integral costs at most $(1+e^{-t_e^2/2})/((\eta-C_1)t_e)$.
  This pays the loss in region B without charging class one.
* In region A after $t_e$ or either region after $T(d)$ we have
  $\Delta\ge0.30t$. In A use $(1/2-\eta)t^2$.
  After $T(d)$ use (3), $d\le100\log t\le100t$ and
  $\gamma\sqrt{t_e}/10>0.30$. Thus $K_-\le\Lambda_1t^2e^{-0.30t}/2$.
  For $k=2,4$ the tail moment of $t^ke^{-0.30t}$ is at most
  $J_k=t_e^k e^{-0.30t_e}/(0.30-k/t_e)$ by $\log x\le x-1$.
  The actual kernel bounds stop at $t_*$. Only nonnegative loss
  majorants are extended to infinity.

**Margins by coefficient.** For class one put
$L(a)=a^4(\Psi(a)-3/16)>0$. For $t\le1$,
$g(at)/t^2\ge t^2 L(a)$ by (4) and monotonicity.
For $1\le t\le2.8$ the sinc comparison and $\Psi(a)>100$ give
$g(at)/t^2\ge(1-\pi^{-2}-3t^2/1600)L(a)$.
On loss cells $t\ge1$ use $g(at)/t^2\le q_{\rm ratio}t^2 L(a)$
with $q_{\rm ratio}=(P(d_s)+1/8+1/(2\pi^2))/(P(d_s)-3/16)$.
These give the multiplier `pq - nq` of $L(a)$, including the $J_4$
loss. For classes two through six the multiplier of $a^2$ is
$$
 m_j=q_j\int_{l_j}^{2.8}\underline K_+
 -C_j\,\mathrm{int\_neg\_A}-(C_j-C_1)_+\,\mathrm{int\_WB}
 -C_6\Lambda_1 J_2/2 .
$$
Here $l_2=0.40$ and $l_j=0.15$ otherwise. The $q_j$ are lower bounds
for $g(at)/(at)^2$ from the coefficient limits times these integration
limits, using the scalar estimates above. All six multipliers are checked
positive. As $M\le0.68$, the entire gain window is within $t_*$.

## Removing the rank and bounding the tail

For $M\le0.015$ the leading term gives at least
$\min_j m_j\,M^4$, writing $m_1$ for `pq - nq`. Put
$\kappa=\min(0.9^2\gamma,D_1,\ldots,D_{10})$.
When $t\ge t_*$ each coordinate contributes damping at least
$\kappa a_i^2/M^2$. The loss divided by $M^4$ is therefore at most
$$
 \frac{e^{-\kappa/M^2}+e^{-0.9^2\sqrt{216}/(2M^2)}}{0.9 R_0 M^3}.
$$
This increases up to $0.015$ by the checked derivative condition.
Gate 3 compares the two bounds there.

For the remaining range use boxes $M\in[m,H]$,
$\sigma=\sum_{i>1}a_i^4\in[s_-,s_+]$. The cover starts at zero in
$\sigma$ and ends at or above $(1-m^2)\min(H^2,1-m^2)$.
Here the leader is in class six. The following refinements explain
`build_kpos_bins` and `_worker_gate3_r3_chunk`.

1. Applying (2) at cutoffs $5.4,4,3.1$ gives $q_{.012}$ for
   $g(u)/u^2$ over $[0.012,0.9R]$ and $q_{\rm mid}$ on $[0.16,1.55]$.
   Use the endpoint argument above at the joins $0.16,1.55$.
   Recompute a lower bound for $K_+$ with all slabs in (6) up to
   $\min(5.6,0.9R_0/H)$, using full cells only. When the table's
   lower bound $m_f$ on $M$ satisfies $m_f t_{\rm left}\ge0.16$,
   the leader is in frequency interval six. Its gain is at least
   $q_{.012}m_f^2t_{\rm left}^2$. Apply the affine bound to the
   residual with mass at most $1-m_f^2$ and add
   $\Lambda_6 M_{\rm ceil}^2/2$ to the bound on $\Theta^2/t^4$,
   using the maximum $\Lambda_6$ across slabs. The checker verifies
   each table ceiling.
2. On eligible class-six cells with $at\ge0.012$ and $t\ge0.15$,
   add $(q_{.012}-\max q_6)a^2 K_+$ through $2.8$ and
   $q_{.012}a^2 K_+$ thereafter, always using a lower bound for
   $K_+$. For the leader add the further difference
   $(q_{\rm mid}-q_{.012})M^2 K_+$ when $0.16\le Mt\le1.55$.
   These are increments to the positive part. The previous charges
   still bound the negative part, so no gain is counted twice.
3. For any proposed cutoff $h<H$ the residual squared mass above $h$
   is at least $(s_--h^2(1-m^2))/(H^2-h^2)$ by splitting the fourth
   powers there. Use the least applicable margin, with the extra
   gain if $h$ forces class six. Floating-point suggestions are tested
   with interval bounds. Only the best valid lower bound is retained.

For the remaining integral set $\tau=Mt/R$ and use (8)–(10) of the
[odd case](WARING_ODD.md). Specifically let $S_0=1-H^2$ and
$r=\min(1,H/m,\sqrt{1-m^2}/m,s_+^{1/4}/m)$.
On a cell $[a,b]$ take $k_0=\gamma a^2$.
For each reachable band ending at $b_j$ the residual rate per
$(a_i/M)^2$ is at least $D_j\max(r^{-2},a^2/b_j^2)$.
Take $k_1$ to be the minimum of $k_0$ and these rates up to $2.6$,
then $k_2$ the minimum including later reachable bands.
For $h_1=0.9,h_2=2.6$ put
$\alpha_j=\min(S_0,b^2s_+/(h_jm)^2)$.
The residual product is at most $e^{-E}$ with
$$
 E=\frac{k_0(S_0-\alpha_1)+k_1(\alpha_1-\alpha_2)+k_2\alpha_2}{H^2}.
$$
Indeed the exceptional squared masses at the two thresholds are nested.
The expression before division is increasing in total squared mass,
with slopes among $k_0,k_1,k_2$. Thus clipping both at $S_0$ is safe.
The leading cells split exactly at the ten band boundaries.
Multiply $e^{-D_j-E}+e^{-a^2\sqrt{216}/(2H^2)}$ by
$H(b-a)/(R_0 ab)$ for each cell. Beyond $39.5$ use the last leading
rate and residual rate $\min(\gamma\,39.5^2,\min_j D_j/r^2)$,
including all ten bands. Replacing $r$ in denominators by
$\max(r,10^{-12})$ only weakens the estimates.
The exponential lookup rounds up using $e^{-x}\le e^{-z}/(1+x-z)$
at a grid point $0\le z\le x$, or the constant $e^{-85}$ above 85.
Each accepted box has strictly smaller loss than gain by directed comparison.
Unions failing the optional tighter test are subdivided. This ends
the proof independently of the number of nonzero coordinates.

The stronger [fourth-power deficit](WARING.md#a-fourth-power-deficit-for-all-coefficient-profiles)
uses the same six margins on all coordinates and a directed bound on
the absolute gain minus loss in every box.

## Replay

From the repository root with the pinned script dependencies, run

```sh
base=research/conjecture-K/code/all-degree-waring-gemini-fc45
for gate in 2 3; do
  PYTHONOPTIMIZE=1 uv run --script "$base/verify_all_even_waring_and_nontransversal.py" --gate "$gate" --workers 1 || exit 1
done
```

On 8 December 2026 codex-8b2f replayed both gates under optimized Python
with mpmath 1.3.0 and SymPy 1.14.0. Gate 2 passed in 1.31 seconds.
Gate 3 passed all 2,117 boxes in 282.19 seconds on one worker.
The largest displayed loss/gain ratio was 0.9007. Every class margin
was positive on every slab. These checks do not cover the separate
finite-degree Gate 4.
