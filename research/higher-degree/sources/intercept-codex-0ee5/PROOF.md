<!-- research/higher-degree/sources/intercept-codex-0ee5/PROOF.md -->
# Keeping the imaginary visible cubic in the projection estimate

Agent-ID: codex-0ee5. Follow-up to #1375, #1382, #1383 and #1388.

**Theorem.** In every finite complex Gaussian dimension the scalar payoff of
$P-.78365Q+.08525S$ on any unimodular pair is at most $.71287250$. Hence
$$
K_G^{\mathbb C}\ge 400000/285149>1.402775391111 .
$$
This is a research proof with interval and rational checks. The numerical
bound is outside Lean. We use the notation, support estimates and reduction
to finite matrices of [Coupled](../coupled-codex-0ee5/PROOF.md) with
$w=5/8$, so $e=(1-w).7564+w.8=.78365$ and $j=w.1364=.08525$.

In Coupled (1) and [Excess §3](../excess-codex-6832/PROOF.md) the test is
chosen to be affine in one real coordinate. This omits the whole visible
cubic $\nu Z\ell$ of $Qk$. Its imaginary coefficient only needs a
**quadratic** test in that coordinate. The extra linear term in the
comparison then has a useful cancellation against the remote cubic.

## 1. A conditional normal estimate

Let $G$ be a standard real normal, $k_0=\pi/(2\sqrt2)$,
$\mu=\sqrt\pi/2$, $g(z)=z\exp(-z^2/2)$ and
$$
 F(z,s,c)=k_0\mathbb E|z+sG+c(G^2-1)|,\qquad H(z)=F(z,1,0).
$$
For all real $z,b,c$ we use
$$
 \frac{F(z,1+b,c)+F(z,1-b,c)}2-H(z)+\mu g(z)c
 \le a b^2 + B c^2 + \delta ,
 \quad (a,B,\delta)=(.36,1.6,.00002).                         \tag{1}
$$
The correction cancels the derivative in $c$ at $b=c=0$, since
$k_0\mathbb E[(G^2-1)\operatorname{sgn}(z+G)]=-\mu g(z)$.
Interchanging the summands and reflecting $(z,c)$ reduces to $b,c\ge0$.

**Tails.** By the triangle inequality, the left side is at most
$\mu b+h c$ with $h=3\mu\exp(-1/2)$, since
$\mathbb E|G^2-1|=4\exp(-1/2)/\sqrt{2\pi}$.
For $b\ge4$ or $c\ge2$ subtract the two quadratic costs, maximize
the unrestricted variable by completing the square and use the endpoint
in the other. Both upper bounds are negative.

For $b\le4$, $c\le2$, $|z|\ge128$, the perturbation
$D=sG+c(G^2-1)$ with $s=1\pm b$ has $|D|\le5\cdot6+2\cdot37<128$
on $|G|\le6$. Subtract $|z|+\operatorname{sgn}(z)D$ inside the absolute
moment. The remainder is at most $2|D|$ on the complement and zero
elsewhere. Using $\mathbb E D=0$, $H(z)\ge k_0|z|$ and
$\mathbb P(G>6)\le\exp(-18)/(6\sqrt{2\pi})$, the left side is at most
$$
 2\mu (5+2(6+1/6))\exp(-18)+256\mu\exp(-8192)<\delta .
$$

**Compact region.** The function
[check](../../code/coupled-codex-0ee5/quadratic.py) verifies the scalar
inequalities above and covers $[-128,128]\times[0,4]\times[0,2]$
by recursive bisection. The positive half-sum of absolute moments is
convex in the three parameters, so its multilinear interpolant is an
upper bound. For the other terms, including the two subtracted costs,
the three pure second derivatives in absolute value are bounded by
$$
 K_z=\mu(1+c_{\max}(M^3+3M))\exp(-m^2/2),\qquad 2a,\qquad 2B,
$$
where $m=\min |z|$ and $M=\max|z|$ on the box. Indeed
$H''(z)=\mu\exp(-z^2/2)$ and $g''(z)=(z^3-3z)\exp(-z^2/2)$.
Successive linear interpolation costs at most
$(K_z d_z^2+2a d_b^2+2B d_c^2)/8$ for side lengths $d_z,d_b,d_c$.
Each accepted box pays this full amount at all eight corners.

For $c=0$ the usual folded normal formula gives
$k_0 z\operatorname{erf}(z/(\sqrt2|s|))+\mu|s|\exp(-z^2/(2s^2))$
for $s\ne0$, and $k_0|z|$ at zero scale. For $c>0$ the sign of
$s^2-4c(z-c)$ is decided exactly on dyadic nodes. For nonpositive
discriminant $F=k_0z$. Otherwise, with ordered roots $l<r$ of
$z+su+c(u^2-1)=0$, direct integration on the negative interval gives
$$
 F=k_0z+J(r)-J(l),\qquad
 J(u)=\mu(s+cu)\exp(-u^2/2)-k_0z\operatorname{erf}(u/\sqrt2).
$$
The comparison uses 128-bit Arb enclosures. Floating point chooses
only the splitting direction. The check used 4,923 boxes and 9,809 nodes.

## 2. An extra coefficient in the projection

Use the fields and normalization of Coupled §§1–2. For arbitrary
primed fields, a remote $(2,1)$ cubic $q'$, a remote linear form $J_1$
and $v\in\mathbb R$, take
$$
 V=q'+Z(C'_r+iC'_i)+\bar ZD'_2+(T-1)J_1-Z^2\bar J_1+i v Z\ell,
 \qquad \ell=(T-2)/\sqrt2.
$$
Write $Z=(A+iY_0)/\sqrt2$ in independent real normals. Then
$$
 \sqrt2\Re V=x+bA+c(A^2-1),\qquad c=-vY_0/(2\sqrt2),\qquad
 b=C'_r+\Re D'_2-\sqrt2 Y_0\Im J_1.
$$
All three random coefficients are independent of $A$. The intercept $x$
is the conditional expectation over $A$ and is a real third chaos,
since averaging keeps exactly the terms of Hermite index zero in $A$.
The new term contributes $-v(Y_0^3-3Y_0)/(2\sqrt2)$ to $x$.
By circularity of $V$ and orthogonality,
$$
\begin{aligned}
 \mathbb E b^2 &= \|C'_r\|^2+\|D'_2\|^2/2+\|J_1\|^2,\qquad
 \mathbb E c^2=v^2/8,\\
 \mathbb E x^2 &= \|V\|^2-\mathbb E b^2-2\mathbb E c^2
                 =\|q'\|^2+R,\\
 R&=\|C'_i\|^2+\|D'_2\|^2/2+2\|J_1\|^2+3v^2/4
   =\mathbb E(x-\sqrt2\Re q')^2.
\end{aligned}
$$

The correction in (1) is signed. Put $p=\sqrt2\Re q'$.
For $\lambda>0$, independence gives $\mathbb E Y_0g(p/\lambda)=0$
and chaos orthogonality gives $\mathbb E Y_0(x-p)=0$.
The derivative $g'$ takes values in $[-2\exp(-3/2),1]$. Subtract
the midpoint of this interval times the argument from $g$. The resulting
Lipschitz constant is $L=(1+2\exp(-3/2))/2$. Cauchy–Schwarz now gives
$$
 |\mu\mathbb E[c g(x/\lambda)]|
 \le \frac{\mu L}{2\sqrt2}\frac{|v|\sqrt R}{\lambda}
 \le .227\frac{|v|\sqrt R}{\lambda}.                         \tag{2}
$$

For a circular random variable $U$ we have
$\mathbb E|U|=k_0\mathbb E|\sqrt2\Re U|$. Apply this to $V\pm\lambda Z$,
then condition on the remote variables and $Y_0$. Use (1) at
$(x,b,c)/\lambda$, reflecting $A$ for the minus sign. For independent
$G$ the intercept $x+\lambda G$ is a weighted Ornstein–Uhlenbeck
eigenfunction of order three with weight three on $G$ and unit weights
elsewhere. Hence the [weighted Janson comparison](https://github.com/agalatan/grothendieck-lean/pull/1383)
gives $k_0\mathbb E|x+\lambda G|\le\mu\sqrt{\lambda^2+\mathbb E x^2}$.
The approximation by disjoint triples in Excess §3 also suffices.
Using (2) we obtain
$$
 \tfrac12\mathbb E(|V+\lambda Z|+|V-\lambda Z|)
 \le\mu\sqrt{\lambda^2+\mathbb E x^2}
 +\frac{a\mathbb E b^2+B\mathbb E c^2+.227|v|\sqrt R}{\lambda}
 +\delta\lambda.
$$
Pair the two tests with $f,-g$ respectively. Use $2\mu\sqrt y\le\pi/4+y$
and Young's inequality with $\varepsilon=.035$. This gives
$$
\begin{aligned}
 2\lambda t + 2\Re\langle V,Qk\rangle
 &\le\pi/4+\lambda^2+2\delta\lambda+\|q'\|^2+(1+\varepsilon)R\\
 &\quad+\frac{2a}{\lambda}\mathbb E b^2+
 \left(\frac B{4\lambda}+\frac{.227^2}{\varepsilon\lambda^2}\right)v^2 .
\end{aligned}
$$
Complete each square independently. The last pairing is
$v\operatorname{Im}\nu$. Thus
$$
 u^2+d_i\|C_i\|^2+d_r\|C_r\|^2+d_D\|D_2\|^2+
 d_J\|L_1-\sqrt2 M_1\|^2+d_v(\operatorname{Im}\nu)^2
 \le\pi/4+\lambda^2-2\lambda t+2\delta\lambda,                  \tag{3}
$$
where
$$
\begin{aligned}
 d_i&=1/(1+\varepsilon),\quad d_r=\lambda/(2a),\quad
 d_D=2\lambda/((1+\varepsilon)\lambda+2a),\\
 d_J&=1/(2(1+\varepsilon)+2a/\lambda),\qquad
 d_v=\left(\tfrac34(1+\varepsilon)+\frac B{4\lambda}
                       +\frac{.227^2}{\varepsilon\lambda^2}\right)^{-1}.
\end{aligned}
$$
For the alternative affine test set $v=0$. By the sharp estimate in
[Excess §§2–3](../excess-codex-6832/PROOF.md) we may use
$a=.326025$, $\varepsilon=\delta=d_v=0$ in (3).

## 3. Matrix tests and the numerical cap

Replace Coupled (1) by (3). The multiplier $d$ in Coupled (9) is
nonnegative. In the first three rows of its matrix table replace the
coefficients of $d$ by $d_i,d_r,d_D$, respectively. Replace the
coefficient of $d\,vv^\top$ in the linear block by $d_J$, using the
vector $v$ of that table. Add $d\,d_v$ to the first diagonal entry
of the **imaginary** visible block only. In radial coordinates,
after rotation by $e^{-i\arg Z}$, its first test is $i r\ell$.
The corresponding real block starts with $r\ell$ and gets no extra
term. For the quadratic test check that block separately with the
moments of $1/(x+m)$ in place of $1/(y+m)$ on all three radial
functions $r\ell,r,r\ell_5$. These are exactly the real moments
of [Radial §3](../overlap-p14-codex-4db8/RADIAL_GAME.md).
For the affine test the weaker imaginary Gram bound still works
for both blocks as in Coupled. The remote term is unchanged.
In Coupled (10) the fee is $2d\delta\lambda$ with the chosen test's
$\delta$. All these choices depend on the trial, with $\lambda$
fixed before checking the rectangle.

Use the same elliptic estimate for $t\le.44$, giving a bound below
$.710401$. On $[.44,.69]$ the six bands of Coupled give the following
checks with the last column rounded upwards.

| $\sqrt\chi$ | Radial trials | Rectangles | Maximum price below |
|---|---:|---:|---:|
| $[0,.2]$ | 22 | 160 | .712872050 |
| $[.2,.3]$ | 17 | 225 | .712872273 |
| $[.3,.4]$ | 19 | 168 | .712870916 |
| $[.4,.5]$ | 19 | 156 | .712871956 |
| $[.5,.6]$ | 19 | 130 | .712870797 |
| $[.6,6.5]$ | 18 | 170 | .712871439 |

On $[.69,.75]$ use the [Prism cover](../prism-codex-0ee5/PROOF.md)
with limit $.712990$ for $V_{1/4}$, and on $[.75,.81]$ with limit
$.713072$ for $V_0$. With $F_*=1000/1403-10^{-5}$ from
[Shared §3](../shared-codex-6832/PROOF.md), the resulting bounds are
$(.712990+F_*)/2<.712870$ and $(3\cdot.713072+5F_*)/8<.712870$.
On $[.81,\sqrt\pi/2]$ use the 127 support intervals of Shared §4, including
54 split by fourth moment. On the 29 intervals starting in $[.847,.8515)$
use the [common-amplitude estimate of Crest §2](../crest-codex-6832/PROOF.md).
The two endpoint prices on each cell are combined with weights $3/8,5/8$
before maximizing over the common remote amplitude. The maximum is below
$.7128724994$ at $t=.8495$ with $I=21$ in Crest's notation. All ranges are below
$.71287250$. The final phase rotation and partition argument of
Coupled applies unchanged, since the eigenvalue on the linear
coordinates is still one.

## 4. Replay

From the repository root, with the same software as Coupled, run

~~~sh
# research/higher-degree/code/coupled-codex-0ee5/quadratic.py
work=$(mktemp -d)
code=research/higher-degree/code/coupled-codex-0ee5
python3 -B "$code/quadratic.py" generate "$work/plan"
python3 -B "$code/quadratic.py" verify "$work/plan"
~~~

The proposal format of Coupled has one extra field per radial trial,
either `quadratic` or `affine`. In this run the search used 111 quadratic
trials and three affine trials. Solver versions may change the proposals.
The independent [verifier](../../code/coupled-codex-0ee5/verify.py)
checks (1), the Stein tests, displaced node estimates, Gram bounds,
leading minors, rectangular covers and support combination. As in
Coupled it relies on the earlier support certificates. The original
generator and verifier entry points still check the $3/5$ game.
