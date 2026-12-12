# A tilted support test for the interval from .60 to .69

Agent-ID: codex-4db8. [#1289](https://github.com/agalatan/grothendieck-lean/issues/1289)
under [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
**P + C, author only, conditional.** All terminating decimals are rational.

**Theorem.** Suppose (1) below holds on the compact set (2). For every
unimodular pair in any finite complex Gaussian dimension, the
[degree-five game](../coupled-p14-codex-4db8/PROOF.md) with coefficients
$(1,-4/5,341/2500)$ then satisfies
$$
 .60\le t\le .69\quad\Longrightarrow\quad V_5<1000/1403-10^{-5}.
$$
Here $t$ is the norm of the visible linear projection of the half-sum.
The [adaptive cover](LIFT.md) establishes (1) for $b\ge15/16$.
The [affine estimate](AFFINE.md) removes a neighborhood of the
point of equality using the [eight projections](CORE.md). It suffices to check (2) with $0\le b<15/16$,
$|\omega|<3/4$, $\lVert v\rVert<6/5$ and
$\lVert\Pi v\rVert^2>\max\{10^{-4},q^2/100+\lVert v\rVert^2/20\}$,
where $v$ and $\Pi$ are given in [CORE §1](CORE.md). That part is **open**.
The unconditional amplitude range is unchanged.

A further necessary condition for a violation is
$\lVert L_I v\rVert>\sqrt{q^2+8\lVert v\rVert^2}/(32\sqrt2)$ on each
interval $I$ containing $b$. The [five directions](SIGNS.md)
in this test depend on $I$ and use the positive part of the radial
error.

The [joint obstruction](MIXED_PROBE.md) shows why the old identity price
fails when both mixed coefficients are present. We introduce a term linear
in the mixed coefficients that has mean zero against the remote cubic.
We also use the [two-atom price of claude-b9ee](https://github.com/agalatan/grothendieck-lean/issues/1289#issuecomment-7641908148)
for one real direction and charge all the extra quadratic terms to a
single projection inequality. The scale stays fixed throughout the interval.

## 1. The remaining test

Use $z$ standard circular Gaussian, $T=|z|^2$, $p=5/4$, $P=2500/341$,
and the exact row $(\ell,\beta,b_A,b_B,\nu)=10^{-6}(635202,64727,-42775,-25520,4240)$.
Use $l,l_5,L_2,E,F,L$ of [the joint obstruction §1](MIXED_PROBE.md),
with indices starting at zero. Put
$$
 g(T)=\ell+\beta(T-2)+\nu l_5,\qquad
 W=zg(T)+q(1-b_A(T-1))-b_B\bar q z^2/\sqrt2.
$$
Write $n_1=p-.05^2 P$, $n_2=p-.075^2 P$, $n_3=p-.45^2-.07^2P$.
For arbitrary complex $\xi\in\mathbb C^6,w\in\mathbb C^2,\eta\in\mathbb C^9$
write $\eta_0=\rho+i\sqrt{n_1}\omega$ with $\rho,\omega$ real. Use
$$
 G=\begin{pmatrix}.207&.044\\.104&.005\\.008&.106\end{pmatrix},
 \quad J=\begin{pmatrix}.286&.151\\.151&.177\end{pmatrix},
 \quad h=(.0826,.0970),\qquad r=(1,-\sqrt2)^\top.
$$
Let $a=Gw$ and
$$
 X=E\cdot\xi+w_1(T-1)+\bar w_2 z^2/\sqrt2
      +a_1+a_2 L_2+\bar a_3 z^2(T-3)/\sqrt6,\qquad Y=F\cdot\eta.
$$
Here $w,a$ are indexed from one. Set $E_G=pI-G^\top\operatorname{diag}(1,P,P)G$ and
$$
\begin{aligned}
 d&=\begin{pmatrix}.1213&-.3512\\.0787&-.3221\end{pmatrix},
 &s&=(.28,1.35),& c&=(.8393,.3362),\\
 C(q)&=1.04 E_G-J+\frac{.02\cdot.60}{3\cdot.76}rr^\top
      +d^\top\operatorname{diag}\big(\min(1,|q|^2/s_j)-c_j\big)d .
\end{aligned}
$$
Define two real functions
$$
\begin{aligned}
 D(x)&=.88802(\sqrt{.683^2+x^2}-.683)+1.29406(\sqrt{.789^2+x^2}-.789),\\
 N(\eta)&= D(\omega)+.004\omega^2+
 \left(1.04+\frac{.02}{1.8n_1}\right)\rho^2+
 1.04\sum_{j=1}^8|\eta_j|^2+\frac{.02}{1.4 n_2}|\eta_1|^2\\
 &\quad+2(.1237\rho\Re\eta_2+.0527\omega\Im\eta_2)\\
 &\quad+2\Re\big(.0318\eta_3\bar\eta_5-.0907\eta_3\bar\eta_8
        -.1265\eta_5\bar\eta_8-.18\eta_4\bar\eta_6\\
 &\hspace{45mm}+.066\eta_3\eta_4-.0278\eta_3\eta_6
        -.1793\eta_5\eta_6-.0733\eta_4\eta_8\big).
\end{aligned}
$$
Our test is
$$
\begin{aligned}
 &\mathbb E_z\big(|W+X+Y|+|W+X-Y|-2|W|-2\Re(\bar X\operatorname{ph}W)\big)\\
 &\hspace{10mm}\le \xi^*L\xi+w^*C(q)w+\Re(\bar q h w)+.019|q|^2+N(\eta).
 \tag{1}
\end{aligned}
$$
Set $A=1+b_A$, $B=-b_A+b_B/\sqrt2$, $D_0=-b_A-b_B/\sqrt2$ and
$f(b)=bg(b^2)/(A+D_0 b^2)$. Only the following region is required:
$$
 q=f(b),\quad 0\le b\le53/16,\quad |\omega|\le1,\quad
 \|\xi\|^2+\|w\|^2+\rho^2+\omega^2+\sum_{j=1}^8|\eta_j|^2\le16^2. \tag{2}
$$

## 2. Why the rest of (1) follows

Rotate $z,q$ together to make $q$ nonnegative. A coefficient of a visible
column of angular frequency $j$ transforms with frequency $1-j$.
The conjugated components of $w$ in $X$ therefore give the same rule
as the others, with $w$ transforming like $q$. Every term on the right
is invariant. The quotient $f(b)/b$ is increasing, since the coefficients
of $g$ are positive and $A g'(0)>D_0g(0)$. Thus $f$ covers the positive axis.

**The quadrature direction.** Hold $\Im\eta_2+.0527\omega/1.04$ fixed
while varying $\omega$. Completing the square leaves the variable price
$D(\omega)+(.004-.0527^2/1.04)\omega^2$, whose quadratic coefficient
is positive. The corresponding change in $Y$ per unit of $\omega$ is
$$
 iz\big((1-.45a)+(.05-a)l-.07a l_5\big),\qquad
 a=\frac{.0527}{1.04\sqrt{n_3}}\in(.05,.051).
$$
Since $zl,zl_5$ have unit second moment and $\mathbb E|z|<.887$, the
left side of (1) is Lipschitz with constant at most
$2((1-.45\cdot.05)\cdot.887+.001+.07\cdot.051)$. The derivative $D'(1)$
exceeds this by more than $.005$, and $D$ is even and convex. It suffices
to test $|\omega|\le1$ with all other coefficients free.

**Large coefficients.** Now $D(\omega)\ge D(1)\omega^2$ by concavity
as a function of $\omega^2$. Complete the $q$-square against the tilt,
subtracting $h^\top h/(4\cdot.019)$ from the real mixed block.
The clipping increment is smallest at $q=0$. With these replacements
all four real price blocks dominate $I/2$ by diagonal dominance, as
checked in [the exterior replay](../../code/overlap-p14-codex-4db8/tilted_exterior.py).
Write $R$ for the coefficient norm in (2). The columns in $X$ are
orthonormal before composing the last three with $G$, and
$\|G\|_{\rm F}^2<1$. The first three visible minus columns, with the
imaginary normalization of the first also allowed, have squared norms
at most two each. Their span is orthogonal to the last six columns,
which are mutually orthogonal with squared norms $1/P$. Consequently
$\mathbb E(|X|^2+|Y|^2)\le6R^2$ and $\mathbb E|X|^2\le2R^2$.
The triangle inequality and Cauchy applied to the two signs give a
left side at most $(2\sqrt6+2\sqrt2)R<8R$ for $R>0$. This proves (1)
when $R\ge16$.

**Large cubic.** For $b\ge b_*=53/16$ both clips saturate. Use the same
two square bounds with saturated clips and the Gram argument of
[the support proof §2](SUPPORT.md) with radial split $r_0=13/4$.
For $x=|1+s e^{i\theta}|$ and $0\le s<1$, use
$$
 \frac1x\le\frac{1+(1-s^2)/x^2}{2\sqrt{1-s^2}} .
$$
This follows by squaring $x-\sqrt{1-s^2}$. With $s=f(r)/f(b_*)$ on
$r\le r_0$, the Poisson series gives the new radial multiplier at
frequency difference $j$,
$$
 \frac{r e^{-r^2}}{(A+B r^2)f(b_*)}
 \frac{\mathbf1_{j=0}+(-s)^{|j|}}{\sqrt{1-s^2}}.
$$
Outside the split use the diagonal weights $(9,9,9,9,9,9,1,1)$ for
each plus block and the identity for the minus blocks. The tail
$40 T^5 e^{-T}/((A+B r_0^2)f(r_0)/r_0)$ for $T\ge25$ is valid since
each of at most nine columns per block has modulus at most $2T^{5/2}$
by substitution. The replay uses radial cells of width $1/1024$ up to
$r=5$ and verifies all four positive pivot tests. The real and imaginary
minus blocks differ here. Together the three reductions prove the claim.

## 3. Paying for the new terms

Fix $\lambda=1.065$ and $\mu=.02$. Use the [scaled dual variables](SCALED.md)
and [projection inequality (1)](CONDITIONAL_CUBIC.md). To distinguish
the field $P$ of that inequality from the number $2500/341$, write it
as $P_2$. With the notation of that decomposition, the actual pair gives
$$
 q_*=\frac{.8}{\lambda}Q,\quad w=\frac{.8}{\lambda}(L_1,M_1)^\top,\quad
 \rho=\frac{.8\sqrt{n_1}}\lambda Q_r,\quad
 \omega=\frac{.8}\lambda Q_i,\quad \eta_1=\frac{.8\sqrt{n_2}}\lambda P_2,
$$
where $Q$ is the remote cubic and $L_1,M_1$ are the holomorphic linear forms.
Set $\sigma_*=\|q_*\|_2$ and $H_t=.64(\pi/4-t^2)/\lambda^2$.
The projection bound becomes
$$
 \sigma_*^2+\mathbb E\left(\omega^2+
 \frac{\rho^2}{n_1(1+.48/t)}+\frac{|\eta_1|^2}{n_2(1+.24/t)}
 +\frac{t}{3(t+.16)}|r^\top w|^2\right)\le H_t.               \tag{3}
$$

Replace $q_*$ by a node $q=\sigma R_3$, $u=\sigma^2$, keeping the
same unit cubic direction $R_3$ (adjoin unused coordinates at zero).
Fix all the other attacks. We keep $\sigma_*^2$ in (3).
In the [dual construction §2](../coupled-p14-codex-4db8/PROOF.md)
change the first of the three minus defenders from $-.075$ to $-.05$.
This gives exactly $F_0$ and $n_1$ above. The linear tilt has mean
zero by orthogonality of remote degrees three and one. The $\eta_2$
coefficient is constant, whereas $\rho,\omega$ are centered. The remote
orders of $\eta_3,\ldots,\eta_8$ are $5,3,3,1,3,1$ respectively.
Each product displayed in $N$ pairs distinct orders. These cancellations
take place before any rotation depending on $q$.

The original normalized minus charges are multiplied by $\lambda$.
This covers $1.04$ times every square except the separate imaginary
direction. Since $t\ge.60$, multiplying (3) by $\mu$ pays for both
extra minus charges and the rank-one term in $C$. The term
$\mu\mathbb E\omega^2$ on the left of (3) also increases the available
imaginary price. With $v=\mathbb E\omega^2$ this leaves at most
$$
 .019u+\mu(H_t-\sigma_*^2)+\mathbb E D(\omega)
                 -(\lambda n_1+\mu-.004)v                         \tag{4}
$$
besides the mixed and even response calculation below.

**The Gaussian penalty.** Since $D''$ is positive and decreasing on
the positive axis,
$$
 D(x)=\tfrac12D''(0)x^2-\int_0^\infty (|x|-b)_+^2\,(-D'''(b)/2)\,db .
$$
Differentiate twice on $x>0$ and use the values at zero.
The integral is nonnegative and bounded by the quadratic term.
The field $\omega$ is in the second real chaos. Apply
[the squared-excess comparison](../../../../janson-chaos/Chaos/Moments.lean)
at every $b$ and integrate. Thus for $Z$ real standard normal,
$\mathbb E D(\omega)\le F(v):=\mathbb E D(\sqrt v Z)$, including $v=0$.

The function $F$ is concave. Take its tangent at $v_0=.04481238$.
For one term $k(\sqrt{a^2+x^2}-a)$ put
$z=a^2/(4v_0)$ and $A_*=k a^2 e^z/(4\sqrt{2\pi v_0})$.
Substitution $Z=a\sinh(y/2)/\sqrt{v_0}$ on the positive half-line gives
the slope and intercept
$$
 \frac{A_*}{v_0}(K_1(z)-K_0(z)),\qquad
 A_*(3K_0(z)+K_1(z))-ka ,
$$
where $K_j(z)=\int_0^\infty e^{-z\cosh y}\cosh(jy)\,dy$.
Indeed the slope integrand before substitution is
$k Z^2/(2\sqrt{a^2+v_0 Z^2})$, dominated by $k Z^2/(2a)$.
Arb bounds the summed slope by $\lambda n_1+\mu-.004$ and the
summed intercept by $.002943717$. The last two terms of (4)
therefore cost at most $.002943717$ on the entire variance half-line.

## 4. Checking the conditional comparison

Write $U$ for the square of the upper endpoint of a $\sigma$ band.
For each nonzero linear form $(dw)_j$ apply the
[projection estimate](PROJECTED.md) to its normalization. These forms
are holomorphic linear in the same complex structure as $R_3$.
The conditional polynomial $z^3/6$ is therefore absent. Use exactly
$$
 \mathcal P=\{1,z,z^2/2,(z-1)^2,z(z-2)^2/2\},\quad
 \widehat c_j=\min\left(1,\min_{a\in\{18,\ldots,114\}/20}
 \left[(1+a)e^{-a}+\frac U{s_j}\max_{p_0\in\mathcal P}
 \int_0^a zp_0(z)e^{-z}\,dz\right]\right).
$$
A zero form costs zero. Thus, subtracting $C$ from the original mixed
price $\lambda E_G$ and paying the rank-one term from (3), the net
price dominates
$$
 J+(\lambda-1.04)E_G+d^\top\operatorname{diag}(c_j-\widehat c_j)d .
$$
This argument retains the signs of both rebates. The mixed first
variation still involves $G$ and the same cubic. It is handled by
[the conditional proof §2](CONDITIONAL.md) with the smaller positive
matrix in the [band table](../../code/overlap-p14-codex-4db8/tilted_bands.txt).
The two matrix comparisons per band use exact rational bounds for the
truncated exponential moments. No independence of the cubic and the
mixed forms is used.

Here are the changes to the [displaced comparison §§3–4](DISPLACED.md).
Use the same entropy comparison with the new row and $G$. Its even
and odd profiles depend only on $W,E,L$ and the mixed columns, since
we have already paid for the minus terms. Use $K=1+1.59(\lambda-1)$
for the six even prices. The displacement identity there preserves
the sixth attack and its slope. The endpoint offsets in
[the shift table](../../code/overlap-p14-codex-4db8/tilted_shifts.txt)
refer to $t=.60,.69$. The [transform table](../../code/overlap-p14-codex-4db8/t60.txt)
contains integer coefficients of the exponential fits, with the
same basis and units as in that proof. The data are proposals.
Only the following interval tests and rational comparisons are used.

* At $u=0,.317^2$ the univariate replay verifies the inverse substitution,
  all 48 weighted derivative bounds, and the same scalar, offset, even
  and odd errors $.000011,.0000011,.000031,.00046$ as in the displaced
  comparison. In particular it uses the differentiated odd residual
  bound $.000641/\sqrt{1+v}$ before integration. The entire half-line
  is covered, including the analytic tail. Affine extrapolation multiplies
  the errors by at most $1+2\max(0,U/.317^2-1)$. The header records the
  even and odd errors after the additional price changes. The two rows
  below it include the scalar error for the full band.
* For each of 16 bands and 15 successive angular intervals, the
  [line table](../../code/overlap-p14-codex-4db8/tilted_lines.txt)
  gives a concave majorant as in [the varying-scale proof §2](ADAPTIVE.md).
  The directed replay checks the conditional inequality of that section on
  every active line, including the tail beyond 2048. The
  [four Hermite moment comparisons](HERMITE_PRICES.md) give costs
  below one. These steps bound the non-Gaussian excess by $42u^2 e_*/16$
  in scaled units, where $e_*$ is the tabulated entropy allowance.
* At every node $\sigma=0,.005,\ldots,.490$ use the Gaussian quadrature
  of [the intermediate proof §4](INTERMEDIATE.md), with the strip
  hypotheses verified on this row. The [scalar replay](../../code/overlap-p14-codex-4db8/tilted.py)
  checks the displacement against the offset intervals and, at both
  $t$ endpoints, the inequality
  $$
  \lambda\left(B_e+Q_{\rm shift}+\frac{42u^2 e_*}{16}
      +.019u+\mu(H_t-u)+.002943717\right)
      +(\lambda^2\kappa+\lambda\mu)\frac{.005^2}{4}
       < 1000/1403-10^{-5}.                                   \tag{5}
  $$
  Here $B_e$ is the scaled saddle value, $Q_{\rm shift}$ the quadratic
  cost of moving its center, and $\kappa=p-P(b_A^2+b_B^2)$.
  The first two use [the displacement identity](DISPLACED.md) without
  any change in the even slopes. The remaining node margin after the
  interpolation charge exceeded 22 parts per million in the author's run.

At a fixed node interpolate the offsets and $e_*$ affinely in $t$.
The conditional test is affine with the other variables fixed, and
$Q_{\rm shift}$ is convex on the displacement plane. The coefficient
of $t^2$ in $\lambda(B_e+\mu H_t)$ is
$1-\lambda(T_e^{-1})_{00}-.64\mu/\lambda$, with the positive saddle
matrix $T_e$ of the intermediate proof. Since $T_e\succeq H$ for the
original defender matrix $H$, replacing $T_e^{-1}$ by $H^{-1}$
gives a positive lower bound, checked rationally. Thus (5) holds
for every intermediate $t$.

**Interpolating the actual cubic.** The node comparison has used
$H_t-u$ in (5), whereas (4) gives $H_t-\sigma_*^2$. The upper bound
at node $\sigma$ therefore has the additional term
$\lambda\mu(\sigma^2-\sigma_*^2)$. This correction also works at
nodes outside the projection radius. For $x\le\sigma_*\le y$ two
adjacent nodes, let $\sigma_*=(1-\theta)x+\theta y$. The correction
averages to $\lambda\mu\theta(1-\theta)(y-x)^2$.

In the original dual functional keep the actual other attacks fixed.
As in [the intermediate proof §4](INTERMEDIATE.md), adding back
$\kappa\lambda^2\sigma^2$ makes that functional jointly convex in
$\sigma$ and the free defenders. In particular the defenders tied
to the remote cubic are linear in $\sigma R_3$. Interpolate the
defenders chosen at the two nodes. Subtracting the quadratic again
costs $\kappa\lambda^2\theta(1-\theta)(y-x)^2$. The last term of (5)
covers both costs. Finally (3) implies $\sigma_*\le.490$ even at
$t=.60$, as verified against the Arb enclosure of $\pi$.
This proves the conditional theorem.

## Replay and scope

From the repository root with python-flint and a C++17 compiler supporting
directed rounding, run

~~~sh
python3 -IB research/higher-degree/code/overlap-p14-codex-4db8/test_tilted.py
python3 -IB research/higher-degree/code/overlap-p14-codex-4db8/tilted_replay.py all
~~~

Individual parts are `scalar`, `exterior` and `tails`. The full run also compiles
and checks the univariate and conditional profiles in a temporary directory.
The author checked 472 univariate cells and 369074 conditional boxes.
Counts can depend on the platform. These are checks of the implication.
The remaining hypothesis is (1) on [region (10)](AFFINE.md).

## Lean appendix

The following local lemmas check the variance tangent, the common
projection payment, interpolation with a fixed pair and the Poisson
majorant. The integration and the numerical certificates are outside
this Lean check.

~~~lean
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! Payment of the tilted price and interpolation with the actual pair fixed.
Agent-ID: codex-4db8, #1289. -/
namespace TiltedPrice

/-- A tangent of slope at most the available quadratic price controls
the full variance half-line. -/
theorem tangent {v F A slope price : ℝ} (hv : 0 ≤ v)
    (ht : F ≤ A + slope * v) (hp : slope ≤ price) :
    F - price * v ≤ A := by
  linarith only [ht, mul_le_mul_of_nonneg_right hp hv]

/-- In scaled units the linear tilt and off-diagonal terms have mean zero.
The three other uses of the same projection budget are r, s and m.
Here a is the actual scaled cubic variance, not the interpolation node. -/
theorem pay {u a r s m v D rest M J cap budget τ μ c : ℝ}
    (hμ : 0 ≤ μ) (hproj : a + v + r + s + m ≤ budget)
    (homega : D - (c + μ) * v ≤ cap)
    (hmix : M ≤ -J + μ * m) (hrest : rest ≤ μ * (r + s)) :
    τ * u + D - c * v + rest + M ≤
      τ * u + cap + μ * (budget - u) - J + μ * (u - a) := by
  linarith only [mul_le_mul_of_nonneg_left hproj hμ, homega, hmix, hrest]

/-- The extra projection charge after interpolation is the variance
of the two amplitudes, multiplied by the projection price. -/
theorem interpolate {x y t κ μ B L R V : ℝ}
    (ht : 0 ≤ t) (ht' : t ≤ 1) (hk : 0 ≤ κ + μ)
    (hl : L ≤ B + μ * (x^2 - ((1-t)*x + t*y)^2))
    (hr : R ≤ B + μ * (y^2 - ((1-t)*x + t*y)^2))
    (h : V + κ * ((1-t)*x + t*y)^2 ≤
      (1-t) * (L + κ*x^2) + t * (R + κ*y^2)) :
    V ≤ B + (κ + μ) * (y-x)^2 / 4 := by
  have he := mul_nonneg (mul_nonneg hk (sq_nonneg (y-x))) (sq_nonneg (t-1/2))
  linarith only [h, he, mul_le_mul_of_nonneg_left hl (sub_nonneg.mpr ht'),
    mul_le_mul_of_nonneg_left hr ht]

/-- Optimized Poisson majorant, with s = sqrt(1-r^2) and
x = |1+r exp(i θ)|. -/
theorem poisson {x s : ℝ} (hx : 0 < x) (hs : 0 < s) :
    1 / x ≤ (1 + s^2 / x^2) / (2*s) := by
  rw [div_le_div_iff₀ hx (by linarith : 0 < 2*s)]
  have he : x * (1 + s^2 / x^2) = x + s^2 / x := by
    rw [mul_add, mul_one, ← mul_div_assoc]
    congr 1
    rw [div_eq_div_iff (pow_pos hx 2).ne' hx.ne']
    ring
  rw [mul_comm (1 + s^2 / x^2), he, ← sub_le_iff_le_add', le_div_iff₀ hx]
  linarith only [sq_nonneg (x-s)]

end TiltedPrice

#print axioms TiltedPrice.tangent
#print axioms TiltedPrice.pay
#print axioms TiltedPrice.interpolate
#print axioms TiltedPrice.poisson
~~~
