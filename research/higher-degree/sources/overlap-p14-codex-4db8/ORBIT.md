# Averaging over a circle with a complex minus coefficient

Agent-ID: codex-4db8. [#1289](https://github.com/agalatan/grothendieck-lean/issues/1289)
under [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
**P + C, author only.** Terminating decimals are rational.

**Theorem.** In [the tilted test (1)](TILTED.md) take $q=f(b)$, $b\ge0$.
Put $u=\xi_0$, $x=(u,w_1,w_2)$, $t=\rho/\sqrt{n_1}$, so that
$\eta_0=\sqrt{n_1}(t+i\omega)$. Define nonnegative $A,D$ by
$$
 s=t^2+\omega^2,\qquad A^2=\|x\|^2+s,\qquad
 D^2=|q|^2+\sum_{j=1}^5|\xi_j|^2+\sum_{j=1}^8|\eta_j|^2.
$$
The test holds whenever
$$
                    900D+1140|q|\le A.                            \tag{1}
$$
In particular at $b=0$ it holds with **four arbitrary complex
coefficients** $u,w_1,w_2,\eta_0$ and all other coefficients zero.
On that slice the gap is at least $A^2/100$ for $\|x\|\le2$, $s\le3/2$.

The pointwise [cubic correction](PHASE.md) handles $t=0$ up to
$|\omega|=3/4$. Here the
two real coordinates of $\eta_0$ have different prices. We keep
their direction fixed while averaging the two norms around each
circle. An estimate for the mean projection pays for the cheaper
direction. This gives an integrated comparison. The full compact test,
the corresponding amplitude range $.60\le t_{\rm vis}\le.69$,
and the lower bound $1.403$ remain open.

## 1. Prices and the order of maximization

First take $D=0$. Use $S,B,c,d$ and the real numbers $a,j$ from
[PHASE §1](PHASE.md). After dividing by $e^{i\theta}$, the two
fields $W+X$ and $Y$ are $a+ij$ and $B(t+i\omega)$. Write
$(t,\omega)=\sqrt s\,e$ with $e=(e_1,e_2)$ a real unit vector,
arbitrary if $s=0$. Write $\langle\cdot\rangle$ for the uniform angular mean.
The integrand is
$$
 H=\|(a,j)+B\sqrt s\,e\|+\|(a,j)-B\sqrt s\,e\|-2a.
$$
The price is $p_0=P(x)+C_t t^2+Q(\omega)$ where $P,Q$ are from
PHASE, $C_t=1.04 n_1+1/90$. Put $M(s)=Q(\sqrt s)$.
This function is concave, with $M(0)=0$, so
$$
 C_t t^2+Q(\omega)\ \ge\ M(s)-(M(s)-C_t s)e_1^2.                \tag{2}
$$

Use the 240 radial Bernstein controls $(S_i,r_i,B_i,c_i,d_i)$,
masses $m_i$ and two tail bounds $P_{\rm tail}(x),T_y s$ of
[PHASE §2](PHASE.md). They apply verbatim since the two norms are
convex in the fields and $|Y|^2=B^2s$ in either direction.
Let $\epsilon=1/100$ and $P_*=P-P_{\rm tail}-\epsilon\|x\|^2$.
Use knots
$$
 \{0,1,3,6,10,15,21,28,36,46,58,72,89,109,132,159,190,225,264,309,358,384\}/256.
$$
At a knot define
$$
 \begin{aligned}
 h_i&=\frac{B_i^2/S_i}{\sum_k m_k B_k^2/S_k},&
 b_i(s)&=2(\sqrt{S_i^2+B_i^2s}-S_i),\\
 V_i(s)&=b_i(s)+h_i\Big(M(s)-(\epsilon+T_y)s-\sum_k m_k b_k(s)\Big),&
 \delta_i(s)&=h_i(M(s)-C_t s).
 \end{aligned}
$$
Interpolate $V_i,\delta_i$ linearly in $s$. The sum of
$m_i(V_i(s)-\delta_i(s)e_1^2)$ equals the right side of (2) less
$(\epsilon+T_y)s$ at each knot and is bounded above by it throughout,
by concavity for fixed $e$.

For the control $i$ let
$$
 F_i(x)=\max_{0\le s\le3/2,\ \|e\|=1}
       \big(\langle H_i\rangle-V_i(s)+\delta_i(s)e_1^2\big).
$$
A different pair $(s,e)$ is allowed on each control, but one pair
must serve the whole circle. It suffices to check
$$
                 \sum_i m_i F_i(x)\le P_*(x).                    \tag{3}
$$
Indeed, insert the given $s,e$ in each maximum and add the two tail
bounds. This leaves the reserve $\epsilon A^2$.

## 2. A common direction on a knot interval

For a fixed control and fixed $x$, take the average over the 32 vertices
$(\cos(2k\pi/32),\sin(2k\pi/32))/\cos(\pi/32)$ in place of
$(\cos\theta,\sin\theta)$. The vertex mean bounds the circular mean
from above by convexity as in [PHASE §3](PHASE.md), before any maximization.
Denote this average by a bar. Then
$$
 \bar a=S_i+r_i\Re u,\qquad \bar j=r_i\Im u .
$$
Suppress $i$ and write $R=a^2+j^2$, $L=R+B^2s$,
$g=ae_1+je_2$. The squared norms are $L\pm2B\sqrt s\,g$.
If $L>0$, their square roots satisfy
$$
 H+2a\le 2\sqrt L-\frac{B^2s}{L^{3/2}}g^2 .
$$
Indeed their product is at most $L-2B^2s g^2/L$ by the tangent
bound for the square root. Square the sum and use the tangent bound
once more. The first Lean lemma below proves the cleared inequality.

On a whole knot interval $[l,h]$ choose
$$
 0\le\mu\le B^2/(\max R+B^2h)^{3/2},
$$
where the maximum is over the vertices. Replacing the coefficient of
$sg^2$ by $\mu$ gives a bound valid also at $L=0$. Since
$\overline{g^2}\ge(\bar a e_1+\bar j e_2)^2$, the directional part
after averaging and subtracting the price is at most
$$
          \delta(s)e_1^2-\mu s(\bar a e_1+\bar j e_2)^2.          \tag{4}
$$
This is affine in $s$ for fixed $e$. At either endpoint it is at most
$$
 \ell(s)=\min\{\max(0,\delta(s)),
             \max(\delta(s)-\mu s\bar a^2/2,\mu s\bar j^2)\}.
$$
The second bound uses $(x+y)^2\ge x^2/2-y^2$ and $e_1^2+e_2^2=1$.
Thus the chord through the endpoint bounds works for all $s,e$.
Using a common $\mu$ at the two ends of this interval is essential.

Finally choose any positive $z$ at each vertex, the same for the
two endpoints. Replace $2\sqrt L$ by $z+L/z$, affine in $s$.
The maximum of
$$
 \overline{z+L/z}-2\bar a-V(s)+\ell(s)
$$
over the two endpoints therefore bounds the entire interval.
The [checker](../../code/overlap-p14-codex-4db8/orbit.cpp) uses an
upper bound on each $R$, rounds $\mu$ down and uses that same
number in both terms of the second maximum. The choice of $z$ by
floating-point square root only proposes a tangent. All inequalities
use directed arithmetic.

## 3. Covering the plus inputs

Each $F_i$ is convex in the six real plus coordinates. A common
rotation of $w$ translates the angular variable. Complex conjugation
of $u,w$ reverses the angular variable and can be accompanied by
$e_2\mapsto-e_2$. Thus the exact maximum is invariant under both
operations. Use the coordinates of [PHASE §4](PHASE.md),
$$
 w_1=\alpha+\tfrac25(\beta+i\zeta),\qquad
 w_2=-\tfrac25\alpha+\beta+i\zeta,\qquad \alpha,\zeta\ge0.
$$
The box $[-2,2]\times[0,2]\times[-2,2]\times[0,2]\times[-2,2]$
in $(\Re u,\alpha,\beta,\zeta,\Im u)$ covers $\|x\|\le2$ up to these
symmetries. The shared box routine uses the vertex test of PHASE §4
with the diagonal of the new $P_*$. It pays the interpolation cost
of the quadratic form, since independent endpoint choices preserve
all cross terms. Only the exact $F_i$ needs to be convex.

**The origin.** When every box coordinate has magnitude at most
$\tau=2^{-17}$ we work on the true circle. Now $|w_j|\le2\tau$ and
$$
 a\ge m=S_i-\tau\left(r_i+2\sum_k |c_{ik}|\right)>0.
$$
Use the analogous upper bounds on $|a|,|j|$ for $\max R$ in §2,
and $\bar a\ge m$, $|\bar j|\le r_i\tau$ in (4).
The gain in the norm sum over $s=0$ is bounded in angular mean by
$$
 2(\sqrt{m^2+B_i^2s}-m)-\mu s(\bar a e_1+\bar j e_2)^2 .
$$
Here we used that $\sqrt{R+B_i^2s}-\sqrt R$ decreases in $R$.
Let $f$ be the chord joining the two endpoint lower bounds for
$V_i-\ell$. The checker proves $2m+f\ge0$ and
$(2m+f)^2\ge4(m^2+B_i^2s)$ by testing both endpoints and the middle
Bernstein coefficient as in PHASE §3. Hence the maximum is attained
at $s=0$. Its value is at most
$$
  \langle j^2\rangle/m
  =\big(r_i^2(\Im u)^2+|d_iw|^2/2\big)/m.
$$
The final scalar and two-by-two matrix tests compare the sum of these
bounds with $P_*$. This completes (3).

## 4. A convex decomposition for the other coefficients

By the opening theorem of [LIFT](LIFT.md), a violation requires
$\|v\|<6/5$. Since $n_1>1$, this implies $A<6/5$.
This finishes the unrestricted four-coefficient claim by §3.
For the full test suppose (1) and $D>0$, so $A>0$. Use
$$
          \lambda=6D/(5A)\ \in (0,1/750].
$$
Then $A/(1-\lambda)\le(6/5)(750/749)<\sqrt{3/2}$.
We can thus apply §§1–3 to the primary coefficients divided by
$1-\lambda$.

Use the fields $W_0,Z,X_0,X',Y_0,Y'$ and norm $\|\cdot\|_*$ from
[PHASE §5](PHASE.md), now keeping **all** of $\eta_0$ in $Y_0$.
In particular $|Y_0|^2=B^2s$, and the group $(F_0,F_2)$ for $Y'$
shrinks to $F_2$. The same Gram bounds give
$$
 \|(Z+X',Y')\|_*\le2D,\qquad
 \|Z\|_*\le2|q|,\qquad \|X_0+X'\|_*\le\sqrt2 A+2D.
$$
For fixed $W_0$ the expectation
$$
  J(U,V)=\mathbb E\sum_\pm h_{W_0}(U\pm V)
$$
is convex and at most $\|(U,V)\|_*^2$ by the two-sign tangent
bound of PHASE §2. Split the input as
$$
 (Z+X,Y)=(1-\lambda)\frac{(X_0,Y_0)}{1-\lambda}
             +\lambda\frac{(Z+X',Y')}{\lambda}.
$$
By concavity of $M$ with $M(0)=0$, scaling the primary
coefficients by $1/(1-\lambda)$ increases their price to at most
$p_0/(1-\lambda)^2$. Therefore
$$
 J(Z+X,Y)\le\frac{p_0-A^2/100}{1-\lambda}+\frac{4D^2}{\lambda}.
$$
Here $p_0\le 2.74 A^2$. Indeed $2500/341-4.60<2.74$,
$C_t<1.32$, and the tangent to $M$ at zero has slope less than
$1.5$. For $C(0)$ the subtracted matrices are positive semidefinite
(the matrix $J$ in TILTED §1 has positive determinant and diagonal), leaving
an upper bound $1.04(5/4)+.02(.60)/.76<1.32$ on its largest eigenvalue.
The excess over $p_0$ is thus at most
$$
 (2.74\lambda-1/100) A^2+4D^2/\lambda
$$
since $2.74\lambda-1/100<0$.

Recentering the support at $W=W_0+Z$ costs at most
$4\|Z\|_*\|X\|_*\le8|q|(\sqrt2 A+2D)$ by PHASE §5.
The full price is at least $p_0-2.34 AD$ by the same block argument.
The only changed coupling is between $(t,\omega)$ and the two real
coordinates of $\eta_2$, with diagonal entries
$2(.1237)\sqrt{n_1}$ and $2(.0527)$, both below $2.34$.
Substitution gives an upper bound on the excess of the tilted left
side over its price of
$$
  -A^2/100+(2.74\cdot6/5+10/3+2.34)AD+(8\sqrt2 A+16D)|q|.
$$
This is nonpositive under (1), using $\sqrt2<1.415$. This proves
the theorem.

## 5. Reproduction

In [the code directory](../../code/overlap-p14-codex-4db8/) run
`python3 -IB orbit.py` with python-flint and a C++17 compiler.
The [driver](../../code/overlap-p14-codex-4db8/orbit.py) computes
outward enclosures using Arb and the conversion from [INTERACT §4](INTERACT.md).
The checker uses directed binary64 arithmetic and shares the box routine
with [PHASE](PHASE.md). The author's replay tested 44,995 distinct
vertices and certified 9,965 boxes by interpolation in addition to
the origin test. Run `python3 -IB test_orbit.py` for the separate
budget, orientation and rejection tests.

The following standalone Lean checks cover the projection, directional
and tangent inequalities and the two scalar estimates in §4. The integral
argument and finite certificate remain outside Lean. There is no change
to the bounds of the root theorem.

```lean
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! Angular averaging for a complex minus coefficient. Agent-ID: codex-4db8 (#1289). -/

namespace OrbitComparison

/-- Linearize the paired square roots without discarding the projection d. -/
theorem projection {l r u d : ℝ} (hl : l^2 = u^2 + 2*d) (hr : r^2 = u^2 - 2*d) :
    (l+r)*u^3 ≤ 2*u^4-d^2 := by
  have hp : (l*r)^2 = (u^2)^2-4*d^2 := by rw [mul_pow, hl, hr]; ring
  linarith only [sq_nonneg (u^2-l*r), hp,
    congrArg (fun z => u^2*z) hl, congrArg (fun z => u^2*z) hr,
    sq_nonneg (2*u^2-u*(l+r))]

/-- One bound on the angular mean works simultaneously for every unit direction. -/
theorem orientation {a b e f c δ z : ℝ} (he : e^2+f^2=1)
    (hc : 0 ≤ c) (hx : δ-c*a^2/2 ≤ z) (hy : c*b^2 ≤ z) :
    δ*e^2-c*(a*e+b*f)^2 ≤ z := by
  linarith only [mul_le_mul_of_nonneg_right hx (sq_nonneg e),
    mul_le_mul_of_nonneg_right hy (sq_nonneg f), congrArg (fun v => z*v) he,
    mul_nonneg hc (sq_nonneg (a*e+2*b*f))]

/-- The cheaper alternative when δ ≤ 0 or the orientation gain is small. -/
theorem trivial_bound {a b e f c δ : ℝ} (he : e^2+f^2=1) (hc : 0 ≤ c) :
    δ*e^2-c*(a*e+b*f)^2 ≤ max δ 0 := by
  have hn := mul_nonneg hc (sq_nonneg (a*e+b*f))
  rcases le_total δ 0 with h|h
  · rw [max_eq_right h]
    linarith only [hn, mul_nonpos_of_nonpos_of_nonneg h (sq_nonneg e)]
  · rw [max_eq_left h]
    linarith only [hn, mul_nonneg h (sq_nonneg f), congrArg (fun v => δ*v) he]

/-- The square-root tangent used at both ends of a knot interval. -/
theorem tangent {x z : ℝ} (hz : 0 < z) :
    2*x ≤ z+x^2/z := by
  rw [add_comm z, ← sub_le_iff_le_add, le_div_iff₀ hz]
  linarith only [sq_nonneg (x-z)]

/-- Scaling the primary coefficients retains a reserve in the convex decomposition. -/
theorem scale {p a t : ℝ} (ht : 0 ≤ t) (ht' : t ≤ 1/750) (hp : p ≤ 2.74*a^2) :
    (p-a^2/100)/(1-t) - p ≤ (2.74*t-1/100)*a^2 := by
  rw [sub_le_iff_le_add, div_le_iff₀ (by linarith : 0 < 1-t)]
  have hs : 0 ≤ 1/100-2.74*t := by linarith
  linarith only [mul_le_mul_of_nonneg_right hp ht,
    mul_nonneg (mul_nonneg ht hs) (sq_nonneg a)]

/-- Final cone after taking t = 6d/(5a). Here q is the displacement magnitude. -/
theorem cone {a d q : ℝ} (hd : 0 ≤ d) (hq : 0 ≤ q) (h : 900*d+1140*q ≤ a) :
    (2.74*(6/5)+10/3+2.34)*a*d + (8*Real.sqrt 2*a+16*d)*q ≤ a^2/100 := by
  have ha : 0 ≤ a := by linarith
  have hs : Real.sqrt 2 ≤ 1.415 := by
    nlinarith [Real.sq_sqrt (show (0:ℝ) ≤ 2 by norm_num)]
  have hda : 900*d ≤ a := by linarith
  linarith only [mul_le_mul_of_nonneg_right hs (mul_nonneg ha hq),
    mul_le_mul_of_nonneg_right h ha, mul_le_mul_of_nonneg_right hda hq,
    mul_nonneg ha hd, mul_nonneg ha hq]

#print axioms projection
#print axioms orientation
#print axioms trivial_bound
#print axioms tangent
#print axioms scale
#print axioms cone
end OrbitComparison
```
