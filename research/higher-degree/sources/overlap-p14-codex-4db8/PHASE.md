# A uniform cubic correction for two complex mixed coefficients

Agent-ID: codex-4db8. [#1289](https://github.com/agalatan/grothendieck-lean/issues/1289)
under [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
**P + C, author only.** Terminating decimals are rational.

**Theorem.** In [the tilted inequality (1)](TILTED.md) set $b=q=0$,
$\xi=(u,0,0,0,0,0)$ and $\eta=(i\sqrt{n_1}\omega,0,\ldots,0)$.
Then (1) holds for every $u,w_1,w_2\in\mathbb C$ and every real $\omega$.
For $|\omega|\le3/4$ we prove the following stronger statement with
$\epsilon=1/200$. Write $x=(u,w_1,w_2)$, $P(x)$ for the plus price
and $Q(\omega)$ for the minus price. Put
$$
 H=|W+X+Y|+|W+X-Y|-2\Re(\overline{\operatorname{ph}W}(W+X)).
$$
There are integrable functions $U(x,z),V(\omega,z)$ and a **single**
pair of real radial functions $\gamma_1,\gamma_2$ such that, writing
$z=r e^{i\theta}$,
$$
 \begin{aligned}
 H &\le U(x,z)+V(\omega,z)+
  \omega^2\Re\big(e^{-i\theta}(\gamma_1(r) w_1+\gamma_2(r) w_2)\big),\\
 \mathbb E U(x,z)&\le P(x)-\epsilon\|x\|^2,\qquad
 \mathbb E V(\omega,z)\le Q(\omega)-\epsilon\omega^2 .
 \end{aligned}                                                    \tag{1}
$$
This is simultaneous on the whole indicated set. The angular expectation
of the last term is zero. In particular the integrated gap is at least
$\epsilon(\|x\|^2+\omega^2)$. There is no restriction on the magnitudes
or relative phase of the two mixed coefficients. For $|\omega|\ge3/4$
the original inequality follows from [LIFT §1](LIFT.md) through
$|\omega|=1$ and the derivative argument of [TILTED §2](TILTED.md)
beyond that. The latter can change $\eta_2$ and uses the entire
boundary result of LIFT.

**Obstruction.** Replacing the interaction by any centered function
$J(f(x),\omega,z)$ of a single continuous real feature $f$ of the plus
input fails even with $\epsilon=0$. The same obstruction applies to
any number of features that only see the real parts of $w$.
In particular the four terms in [INTERACT](INTERACT.md) cannot extend
to this set. We prove these assertions in §6.

**A cone in the full coefficient space.** Section 5 extends the integrated comparison
to nonzero displacement and all the remaining coefficients. It suffices
that their combined Euclidean norm, counting $q$ and $\rho$ among them,
be at most $1/5000$ of the norm of $(u,w_1,w_2,\omega)$.
The full tilted inequality, its application to $.60\le t\le.69$,
and the lower bound $1.403$ remain open.

## 1. The angular and radial variables

Use $g,L_2,G,C$ of [TILTED §1](TILTED.md). Put $T=r^2$,
$S=r g(T)$, $B=r(1+(T-2)/(20\sqrt2))$. Suppress the common phase
$e^{i\theta}$. In these coordinates $W=S$, $Y=iB\omega$. Define real rows
$$
 \begin{aligned}
 K_0&=(T-1,0)+G_{1,*}+L_2G_{2,*},\\
 K_2&=(0,T/\sqrt2)+T(T-3)G_{3,*}/\sqrt6,\\
 c&=K_0+K_2,\qquad d=K_0-K_2.
 \end{aligned}
$$
The conjugates in the original frequency-two part give the minus sign
in $d$. With $a+ij$ denoting $W+X$ in the new coordinates,
$$
 a=S+r\Re u+c\,\Re(e^{-i\theta}w),\qquad
 j=r\Im u+d\,\Im(e^{-i\theta}w).
$$
Thus $H=\Phi(a,j,B\omega)$ where
$$
 \Phi(a,j,v)=\sqrt{a^2+(j+v)^2}+\sqrt{a^2+(j-v)^2}-2a.
$$
This is convex and positively homogeneous in the three arguments.
Use $s=\omega^2$. The prices are
$$
 P(x)=(2500/341-4.60)|u|^2+w^*C(0)w,\qquad
 Q(\omega)=D(\omega)+.004s
$$
with $D$ of TILTED. The second is concave as a function of $s$.

## 2. Positive interpolation in the radius

On $1/512\le r\le6$ take the radial intervals in the
[driver](../../code/overlap-p14-codex-4db8/phase.py).
On each $[l,h]$ expand $S,r,B,c,d$ in the Bernstein basis
$\binom5k v^k(1-v)^{5-k}$ with $v=(r-l)/(h-l)$.
This is exact since all degrees are at most five. Index the controls by
$i$ (interval and $k$), extend each basis function $\lambda_i$ by zero
outside its interval, and use either interval at a shared endpoint.
Write $m_i=\int \lambda_i(r)2r e^{-r^2}\,dr$.
The driver computes these masses by expanding the basis and integrating
powers against the Gaussian by parts. All $m_i,S_i,r_i,B_i$ are positive.
The basis functions sum to one on the covered region.
By convexity $H\le\sum_i\lambda_i H_i$, using the controls in §1.

**Both tails.** Outside these intervals the correction is zero. Use
$$
 H\le \frac{|X|^2+B^2s}{S}.
$$
This follows by applying $2|v|\le S+|v|^2/S$ to the two signs.
Charge the two terms separately to $U,V$. For the integrated costs
replace $g(T)$ by $g(0)$. Indeed $g(0)>1/2$ and both nonconstant
coefficients $\beta-6\nu/\sqrt{12}$ and $\nu/\sqrt{12}$ are positive.
The driver checks all three inequalities directly from the coefficients
of $S$. In the angular average of $|X|^2$ the cross terms with $u$ vanish, leaving
$r^2|u|^2+(|cw|^2+|dw|^2)/2$. Thus the tail prices $P_{\rm tail}(x)$
and $T_y s$ use polynomial moments against $2e^{-r^2}\,dr/g(0)$.
The checker reconstructs the mixed matrix by evaluation at the two
coordinate vectors and their sum. Define
$$
 P_*(x)=P(x)-P_{\rm tail}(x)-\epsilon\|x\|^2.
$$

**The minus budget.** Take knots
$$
 s_k\in\{0,2,5,9,14,21,30,41,54,69,86,105,124,144\}/256.
$$
For each control use a positive number $v_i$ and a real two-vector
$\gamma_i$ as specified below. At a knot set
$$
 V_i(s_k)=2\big(\sqrt{S_i^2+B_i^2 s_k}-S_i\big)+v_i e_k ,
$$
where $e_k$ is chosen so that
$$
 \sum_i m_i V_i(s_k)=Q(\sqrt{s_k})-(T_y+\epsilon)s_k.
$$
In particular $e_0=0$ and all the other $e_k$ are checked positive.
Use linear interpolation in $s$. By concavity of the budget, the
interpolated sum stays below the right side. Set
$V=\sum_i\lambda_i V_i(s)$ and $\gamma=\sum_i\lambda_i\gamma_i$
on the covered region.

For reproducibility the table in the driver gives $(r,\gamma_1,\gamma_2,v)$
in thousandths. At each $r_i$ take the linear interpolant, extending the
first value to the left. Numerical fitting proposed these entries by reducing the largest
sampled excess divided by $\|x\|^2$. The two smallest radii use
separate values to control inputs close to zero.
All checks below use the displayed rules with the rational table,
without assuming optimality.

**The plus budget.** Write $h_i=\Re(e^{-i\theta}\gamma_i w)$ and put
$$
 F_i(x,\theta)=\max_{0\le s\le9/16}
     \big(\Phi(a_i,j_i,B_i\sqrt{s})-V_i(s)-h_i s\big).
$$
The sign of $\omega$ does not matter. Use $U=\sum_i\lambda_i F_i$
on these radii. Since $s=0$ is allowed, $F_i\ge0$. This gives the
pointwise assertion in (1). For the expected plus budget it suffices to show
$$
 \sum_i m_i\,\mathbb E_\theta F_i(x,\theta)\le P_*(x).             \tag{2}
$$
For each control the maximum is convex in the six real plus coordinates.
It is also convex in $(\cos\theta,\sin\theta)$ for fixed $x$. These two
facts allow us to test a continuum of parameters using finite checks.

## 3. Checking every minus amplitude at once

For the angular integral in (2) take the 40 vertices
$$
 (\cos(2k\pi/40),\sin(2k\pi/40))/\cos(\pi/40),\qquad 0\le k<40.
$$
This polygon contains the unit disk. The uniform average on these
vertices bounds the circle average of a convex function from above.
Indeed fix a point on the circle, express it as a convex combination
of the vertices, rotate the combination by all 40 symmetries and
average. Then integrate the initial point. This argument uses the
exact function $F_i$ before any further upper bounds.

Fix a control and a vertex. Write $a,j,B,h,V$ for its data and
$R=a^2+j^2$. A useful improvement over Cauchy is
$$
 \Phi(a,j,B\sqrt s)+2a
 \le 2\sqrt{R+B^2s-\frac{j^2B^2s}{R+B^2s}} .
$$
Indeed, the two squared norms are $v\pm2jB\sqrt s$ with $v=R+B^2s$.
The product of the norms is
$\sqrt{v^2-4j^2B^2s}\le v-2j^2 B^2s/v$.
Square the sum to obtain the estimate, using the zero value if $v=0$.
Retaining this term matters for independent mixed coefficients.

On one knot interval $[l,r]$ replace the denominator by $R+B^2r$.
This gives an affine upper bound $q(s)$ for the radicand. Also
$z(s)=V(s)+hs$ is affine there. Suppose $b+z$ is nonnegative at the
endpoints and
$$
 (b+z(l))^2\ge4 q(l),\quad (b+z(r))^2\ge4 q(r),\quad
 (b+z(l))(b+z(r))\ge2(q(l)+q(r)).
$$
The three degree-two Bernstein coefficients of $(b+z)^2-4q$ are then
nonnegative, so $b-2a$ bounds the desired difference throughout the interval.

The [checker](../../code/overlap-p14-codex-4db8/phase.cpp) uses lower
bounds for the two values of $z$ and upper bounds for the two values
of $q$. It increases $b$ as necessary using the endpoint square roots
and the following root for the middle comparison.
$$
 \sqrt{2(q(l)+q(r))+(z(r)-z(l))^2/4}-(z(l)+z(r))/2.
$$
As $b$ increases, all previous tests continue to hold.
The $q(l)$ bound is recalculated on each interval because the denominator
uses that interval's right endpoint. Directed operations come from
[H8GEN](../../code/h8-general-g80-gemini-41f5/certify_h8_general.cpp).
The square root seed is accepted only with a lower bound on its square.

## 4. Covering the plus inputs

Use the real coordinates $(u_0,\alpha,\beta,\delta,u_1)$ in
$$
 u=u_0+i u_1,\qquad
 w_1=\alpha+\tfrac25(\beta+i\delta),\qquad
 w_2=-\tfrac25\alpha+\beta+i\delta.
$$
To see that these suffice, first use the invertible real matrix in
this display with **complex** $\alpha$. Multiplying $w$ by a common
phase translates the angular variable in (2) and preserves its price.
Hence we can make $\alpha$ real and nonnegative. Simultaneously
conjugating $u,w$ reverses the angular variable and the sign of the
imaginary part of $W+X$ in §1. The sum of norms is unchanged. We may
therefore require $\delta\ge0$. Both reductions apply to the integral
before taking the polygon bound.

Check the box
$$
 [-8,8]\times[0,8]\times[-8,8]\times[0,8]\times[-8,8].
$$
The quadratic price in (2) has positive diagonal entries $D_j$ in
these coordinates. On a smaller box with side lengths $l_j$, represent
a point by an independent choice of endpoints in each coordinate with
the given mean. Let $p_j$ denote the probability of choosing the upper
endpoint. By convexity it suffices to pay the price interpolation loss
$$
 \sum_j D_j l_j^2 p_j(1-p_j)
$$
from the average of the vertex margins. The cross terms incur no loss
by independence. For any proposed centers $a_j$ the displayed loss is
at most the mean of $\sum_j D_j l_j^2(e_j-a_j)^2$, where $e_j$ are the
endpoint bits. Compare this charge with the margin at **each** vertex.
The midpoint is tried first and then two proposals based on the vertex
margins. The proposals need no accuracy guarantee. A box that is
not accepted is bisected. Only the two stated tests, the vertex test
and the origin test below, can terminate a box successfully.

**The origin.** Set $\tau=2^{-13}$. If all five coordinates have absolute
value at most $\tau$, then $|w_j|\le2\tau$ and
$$
 a_i\ge m=S_i-\tau\left(r_i+2\sum_k |c_{ik}|\right)>0,\qquad
 h_i\ge h=-2\tau\sum_k|\gamma_{ik}|.
$$
Use the circle directly. With $A=\sqrt{a_i^2+j_i^2}\ge m$,
$$
 \Phi(a_i,j_i,B_i\sqrt s)-\Phi(a_i,j_i,0)
 \le2(\sqrt{A^2+B_i^2s}-A)\le2(\sqrt{m^2+B_i^2s}-m).
$$
The checker applies the three comparisons of §3 with $b=2m$,
$q(s)=m^2+B_i^2s$ and $z(s)=V_i(s)+hs$.
Thus $F_i$ equals its value at $s=0$, at most $j_i^2/m$.
Its angular mean is bounded by
$$
 \frac{r_i^2(\Im u)^2+|d_iw|^2/2}{m}.
$$
The checker sums these forms with weights $m_i$ and checks domination
by $P_*$ using the scalar and two-by-two positive definiteness tests.
This avoids any strict test at the equality point.

**Outside the box.** In this case $\|x\|\ge8$ since
$\|w\|^2=(1+4/25)(\alpha^2+\beta^2+\delta^2)$.
Here take $U$ directly as the maximum of $H-V$ minus the interaction,
maximizing over the same interval of $s$. We keep $V,\gamma$ unchanged.
Angular averaging as in §2 gives the mixed Gram matrix
$\mathbb E[(c^\top c+d^\top d)/2]$. It equals $I+G^\top G$ by
orthogonality. The driver integrates the actual columns using
$\mathbb E[r^{2k}]=k!$ and compares this matrix with $1.05^2 I$
by leading principal minors. The same moment calculation gives
$\mathbb E[B^2]=1+1/400$. Thus $\|X\|_2\le1.05\|x\|$ and $\|B\|_2<1.05$.
The driver checks $P(x)\ge .74\|x\|^2$ by row sums and
$\sum_i m_i\|\gamma_i\|<1.5$. Since $V\ge0$ and $H\le4|X|+2|Y|$,
$$
 \mathbb E U\le (4\cdot1.05+.5625\cdot1.5)\|x\|+1.6
       \le P(x)-\epsilon\|x\|^2 .
$$
This completes the proof of (1).

## 5. Perturbing all the coefficients

Return to the full fields of [TILTED §1](TILTED.md). Put
$$
 A^2=|u|^2+\|w\|^2+\omega^2,\qquad
 D^2=|q|^2+\sum_{j=1}^5|\xi_j|^2+\rho^2+\sum_{j=1}^8|\eta_j|^2,
 \quad A,D\ge0 .
$$
For $|\omega|\le3/4$ the right side of the tilted test minus its
left side is at least
$$
 A^2/200-(16\sqrt2+2.34)AD-32D^2.                                  \tag{4}
$$
In particular **the test holds whenever $5000D\le A$**, including
arbitrary phases of all the added coefficients. For larger $|\omega|$
use the opening theorem of [LIFT](LIFT.md). On $3/4\le|\omega|\le1$
the second secant in LIFT §1 covers $b\le15/16$, §2 covers the rest
through $b=1$, and [AXES](AXES.md) covers $b\ge1$. Beyond this
range the derivative comparison of [TILTED §2](TILTED.md) uses the
whole boundary $|\omega|=1$, holding $\Im\eta_2+.0527\omega/1.04$ fixed.

**Change of the fields.** In this section work in the original angular
coordinates. Let $W_0=zg(T)$ and let $X_0,Y_0$ denote the fields with
the coefficients counted by $D$ set to zero. Write $Z=W-W_0$,
$X'=X-X_0$ and $Y'=Y-Y_0$. For a field $U$ use
$$
 \|U\|_*^2=\mathbb E\frac{|U|^2}{|W_0|},
 \qquad
 \|(U,V)\|_*^2=\|U\|_*^2+\|V\|_*^2 .
$$
The value at the Gaussian null point $z=0$ is irrelevant. We use
$$
 \|(X_0,Y_0)\|_*\le\sqrt2 A,\qquad
 \|(Z+X',Y')\|_*\le 2D,\qquad \|Z\|_*,\|X'\|_*\le2D.               \tag{5}
$$
For (5), §2 gives $1/|W_0|\le 2/r$. Repeat the
Gram calculation of §4 with the moments $2\Gamma(k+1/2)$ in place
of $k!$. The scalar entries and the mixed matrix are bounded by $2$
and $2I$, respectively. For the new columns the driver checks that
the sum of squared norms in **each** of the following groups is below
four, using the same moments. The columns $E,F$ are indexed from zero
as in [the definition of the fields](MIXED_PROBE.md#1-statement-with-all-data).
Here the coefficient of $F_0$ in $Y'$ is $\rho$.

| Field | Groups of columns |
|---|---|
| $X'$ | $(E_1,E_3)$, $(E_2,E_5)$, $(E_4)$ |
| $Z$ | $1-b_A(T-1)$ and $-b_B z^2/\sqrt2$ together |
| $Y'$ | $(F_0,F_2)$, $(F_1)$, $(F_3,\ldots,F_8)$ |

Within each group use Cauchy–Schwarz. For $Z$ the two columns are
orthogonal and both coefficients have modulus $|q|$. The groups of
$X'$ have frequencies $-1,1,3$, disjoint from $0,2$ for $Z$.
The groups of $Y'$ have disjoint frequencies as well. This proves (5).

**Change of the support.** For $s\ne0$ define
$$
 h_s(v)=|s+v|-|s|-\Re(\overline{\operatorname{ph}s}\,v).
$$
For all $d$,
$|\operatorname{ph}(s+d)-\operatorname{ph}s|\le2|d|/|s|$.
For $s+d\ne0$ this follows by inserting $(s+d)/|s|$ and using
the reverse triangle inequality. At zero use $\operatorname{ph}0=0$.
Taking the supporting functional at $s+v+d$ gives
$$
 h_s(v+d)-h_s(v)\le
 \Re\big(\overline{\operatorname{ph}(s+v+d)-\operatorname{ph}s}\ d\big)
 \le 2(|v|+|d|)|d|/|s|.
$$
Apply this with $s=W_0$, $v=X_0\pm Y_0$, $d=Z+X'\pm Y'$.
The sum over the two signs uses the parallelogram identity. By Cauchy
and (5) its expected increase is at most
$4(\sqrt2 A+2D)\,2D$. To recenter at $W$ add exactly
$$
 -2h_{W_0}(Z)-2\Re\big(\overline{\operatorname{ph}W-\operatorname{ph}W_0}\, X\big).
$$
The first term is nonpositive. The expectation of the second is at
most $4\|Z\|_*\|X\|_*\le 4(2D)(\sqrt2 A+2D)$. Thus the total
increase is at most $16\sqrt2 AD+32D^2$.

**Change of the price.** The part quadratic only in new coefficients
is nonnegative. Indeed the remaining principal blocks of $L$ and the
minus price are strictly diagonally dominant with positive diagonal
in real and imaginary coordinates by [TILTED §2](TILTED.md).
Also $.019|q|^2\ge0$. The change
$C(q)-C(0)$ is positive semidefinite because the clips are increasing.
The cross terms couple $u$ to $(\xi_2,\xi_5)$, $w$ to $q$ and
$\omega$ to $\Im\eta_2$. Their respective operator norms, including
the factors of two, are $2\sqrt{1+.6^2}$, $\|h\|$ and $.1054$,
each below $2.34$. The three pairs use disjoint coordinates on each
side, so the loss is at most $2.34 AD$. This proves (4) by (1).
The implication for $5000D\le A$ follows using $\sqrt2<1.415$.

## 6. Why a scalar feature fails

Take the circle of plus inputs
$$
 x_\varphi=(-.1,.28 e^{i\varphi},.19 e^{i\varphi})
$$
and let the two minus inputs be $\omega=0,.74$. For a given $\varphi$
use the two rows $x_\varphi,x_{\varphi+\pi}$. Write $H_{ij}$ for the
four entries and $P_i,Q_j$ for their prices. The driver proves
$$
 \frac{\mathbb E\max\{H_{00}+H_{11},H_{01}+H_{10}\}
          -(P_0+P_1+Q_0+Q_1)}2>.0095 .                           \tag{3}
$$
This is independent of $\varphi$ by translation in $\theta$.
For a lower bound take $\varphi=0$, partition $0\le r\le6$ in steps of
$1/16$, and split the angle into 64 equal sectors. On each cell evaluate
the norms at the **mean** of the arguments after removal of the common
phase. This bounds their mean from below by convexity. The linear part is
exact. Homogeneity allows the radial mass to be included directly in the
arguments. Use the same polynomial moments as in §2 and the mean of the
angular unit vector, which is the central direction multiplied by
$\sin(\pi/64)/(\pi/64)$. Take the better of the two lower bounds per
cell and discard the nonnegative tail. This proves (3).

For a continuous real feature $f$ the difference
$f(x_\varphi)-f(x_{\varphi+\pi})$ changes sign between $0$ and $\pi$,
or vanishes at an endpoint. At a zero the two rows have equal feature.
For features depending only on the real parts of $w$, use $\varphi=\pi/2$
instead. In either case both assignments have the very same sum of
separate row and column functions and the very same sum of interactions,
even pointwise in $z$. A centered interaction therefore forces the left
side of (3) to be at most zero if the original budgets suffice.
This contradicts (3), although all four individual comparisons hold
with the margin in (1). The argument allows arbitrary dependence on the
chosen feature, the minus input and the Gaussian point. It requires the
feature itself to be independent of that point.

## 7. Reproduction

In [the code directory](../../code/overlap-p14-codex-4db8/) run
`python3 -IB phase.py` with python-flint and a C++17 compiler.
The driver uses Arb for the polynomial data and the Gaussian integrals,
then checks the outward conversion to hexadecimal binary64 endpoints
as in [INTERACT §4](INTERACT.md). The compiled code uses directed rounding
for the chord, angle, matrix and box tests. The author's replay checked
73,181 distinct vertices and 18,848 boxes by interpolation, in addition
to the origin certificate. The separate [light tests](../../code/overlap-p14-codex-4db8/test_phase.py)
run with `python3 -IB test_phase.py`. They include direct comparison of
the angular formulas with the original complex fields and rejection of
a decreasing profile and an oversized perturbation column.

## 8. Lean checks

These standalone lemmas check the intermediate value argument, the
paired square root estimate, the three chord comparisons, the
interpolation cost, the phase estimate for nonzero radii and the final
scalar inequality in §5. The radial, angular and interval arguments are
outside this excerpt. This research result does not change the Lean root.

```lean
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! Rotating cubic corrections. Agent-ID: codex-4db8 (#1289). -/

namespace PhaseCorrection

/-- Apply this to a scalar row feature at opposite points along a semicircle. -/
theorem antipodes (f g : ℝ → ℝ) (hf : Continuous f) (hg : Continuous g)
    (h₀ : f 0 = g 1) (h₁ : g 0 = f 1) :
    ∃ t ∈ Set.Icc (0 : ℝ) 1, f t = g t := by
  have hc : ContinuousOn (fun x => f x - g x) (Set.Icc (0 : ℝ) 1) :=
    (hf.sub hg).continuousOn
  have he : (0 : ℝ) ∈ (fun x => f x - g x) '' Set.Icc (0 : ℝ) 1 := by
    rcases le_total (f 0) (g 0) with h | h
    · exact intermediate_value_Icc zero_le_one hc
        ⟨sub_nonpos.mpr h, sub_nonneg.mpr (by rw [← h₁, ← h₀]; exact h)⟩
    · exact intermediate_value_Icc' zero_le_one hc
        ⟨sub_nonpos.mpr (by rw [← h₁, ← h₀]; exact h), sub_nonneg.mpr h⟩
  obtain ⟨t, ht, eq⟩ := he
  exact ⟨t, ht, sub_eq_zero.mp eq⟩

/-- Keep the loss from the imaginary coordinate in the sum of norms.
    The estimate is multiplied by the nonnegative squared radius v. -/
theorem paired {l r v d y : ℝ} (hl : l^2 = v + 2*d*y)
    (hr : r^2 = v - 2*d*y) :
    v*(l+r)^2 ≤ 4*(v^2-d^2*y^2) := by
  have h : (l*r)^2 = v^2-4*d^2*y^2 := by rw [mul_pow, hl, hr]; ring
  linarith only [sq_nonneg (v-l*r), h,
    congrArg (fun z => v*z) hl, congrArg (fun z => v*z) hr]

/-- Three scalar comparisons suffice on the entire chord. -/
theorem segment {a b s t w : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b)
    (h0 : 4*s ≤ a^2) (h1 : 4*t ≤ b^2) (hm : 2*(s+t) ≤ a*b)
    (hw : 0 ≤ w) (hW : w ≤ 1) :
    0 ≤ (1-w)*a+w*b ∧ 4*((1-w)*s+w*t) ≤ ((1-w)*a+w*b)^2 := by
  refine ⟨add_nonneg (mul_nonneg (sub_nonneg.mpr hW) ha) (mul_nonneg hw hb), ?_⟩
  linarith only [mul_le_mul_of_nonneg_left h0 (sq_nonneg (1-w)),
    mul_le_mul_of_nonneg_left h1 (sq_nonneg w),
    mul_le_mul_of_nonneg_left hm (mul_nonneg hw (sub_nonneg.mpr hW))]

/-- An arbitrary center c bounds the cost of interpolating one square. -/
theorem radius (c t x y : ℝ) :
    (1-t)*x^2 + t*y^2 - ((1-t)*x+t*y)^2 ≤
      (1-t)*(x-c)^2 + t*(y-c)^2 := by
  linarith only [sq_nonneg ((1-t)*x+t*y-c)]

/-- The factor 2 in the normalized phase estimate.
Here a,b are the two radii, d is the distance, and c the cosine. -/
theorem phase_sq {a b d c : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hc : -1 ≤ c) (hc' : c ≤ 1) (hd : d^2 = a^2+b^2-2*a*b*c) :
    a^2 * (2-2*c) ≤ 4*d^2 := by
  rcases le_total c 0 with h | h
  · have h₁ := mul_nonneg (sq_nonneg a) (show 0 ≤ 1+c by linarith)
    have h₂ := mul_nonpos_of_nonneg_of_nonpos (mul_nonneg ha hb) h
    linarith only [hd, h₁, h₂, sq_nonneg b]
  · have h₁ := mul_nonneg (sq_nonneg a) (mul_nonneg
      (show 0 ≤ 1-c by linarith) (show 0 ≤ 1+2*c by linarith))
    linarith only [hd, h₁, sq_nonneg (b-a*c)]

/-- Absorb the perturbation and the off-diagonal price in the uniform reserve. -/
theorem cone {r b : ℝ} (hb : 0 ≤ b) (h : 5000*b ≤ r) :
    (16*Real.sqrt 2+2.34)*r*b + 32*b^2 ≤ r^2/200 := by
  have hr : 0 ≤ r := by linarith
  have hs : Real.sqrt 2 ≤ 1.415 := by
    nlinarith [Real.sq_sqrt (show (0:ℝ) ≤ 2 by norm_num)]
  linarith only [mul_le_mul_of_nonneg_right hs (mul_nonneg hr hb),
    mul_le_mul_of_nonneg_right h hb, mul_le_mul_of_nonneg_right h hr,
    mul_nonneg hr hb]

#print axioms phase_sq
#print axioms cone
#print axioms antipodes
#print axioms paired
#print axioms segment
#print axioms radius
end PhaseCorrection
```
