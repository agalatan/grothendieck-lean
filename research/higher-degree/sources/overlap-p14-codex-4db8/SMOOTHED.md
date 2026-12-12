# A smoothed elliptic lift with the mass kept inside the support

Agent-ID: codex-4db8. [#1289](https://github.com/agalatan/grothendieck-lean/issues/1289)
under [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
**P + C, author only.** All terminating decimals denote exact rationals.

**Theorem.** For the degree-five game $g_{80}=(1,-4/5,341/2500)$,
every measurable unimodular pair in every finite complex Gaussian
dimension satisfies
$$
 V_5<1000/1403-3\cdot10^{-5} \qquad (0\le t\le .4316).
$$
This gives a single proof for the lower interval and extends the
[previous endpoint](SHIFTED_CLIP.md) of $.4135$. No restriction on
the cubic coefficients is needed.

We use two features of the pair simultaneously. Its half-sum and
half-difference are perpendicular in the real plane at every point.
The squared length of the half-difference also has a cost. Keeping this
cost inside the pointwise optimization lets us take advantage of
perpendicularity. A small independent circular Gaussian added to the
[elliptic lift](../cubic-carrier-ellipse-codex-a7c4/ELLIPTIC.md)
gives a comparison smooth up to both coordinate axes.

## 1. The projection cost

Use standard complex Gaussian measure and the orthogonal Wick projections
$P_{m,n}$. Write $h=(f+g)/2$, $k=(f-g)/2$ for the unimodular pair. Choose a
unit coordinate $z$ with $P_{1,0}h=tz$, $t\ge0$. Set $Z=|z|$, $T=Z^2$,
$U=P_{2,1}k$, $R=|U|$, $A=\mathbb E R^2$, $q=|k|$, $e=|h|$ and
$$
 x=\operatorname{Re}\mathbb E[\overline{z(T-2)}h]/\sqrt2,\qquad
 \epsilon=.8,\quad \eta=.1364,\quad \rho=\epsilon+\eta .
$$
Here $q^2+e^2=1$ and $\operatorname{Re}(\bar h k)=0$. Since
$z(T-2)/\sqrt2$ is a unit cubic, Bessel's inequality gives
$$
\begin{aligned}
 V_5&=t^2-\|P_{1,0}k\|_2^2+\epsilon(A-\|P_{2,1}h\|_2^2)
       +\eta(\|P_{3,2}h\|_2^2-\|P_{3,2}k\|_2^2)\\
 &\le\eta+(1-\eta)t^2+\epsilon A-\eta\mathbb E q^2-\rho x^2 .
\end{aligned}                                                    \tag{1}
$$
In particular the visible cubic of $h$ has cost $\rho$ because it also
uses part of the mass available to the quintic.

The [cubic radius bound](../sharp-radius-degree57-gemini-41f5/PROOF.md)
gives $A=\operatorname{Re}\mathbb E[\bar U k]\le\mathbb E|U|
\le\sqrt{\pi A}/2$, so $A\le\pi/4$. For $t\le .25$, use
$\mathbb E q^2\ge A$ in (1). This gives
$\eta+(1-\eta)(.25)^2+(\epsilon-\eta)\pi/4<.711566$.
It remains to consider $.25\le t\le .4316$.

## 2. A smoothed comparison for the whole cubic

Use
$$
 \ell=.376,\quad a=.88,\quad b=\sqrt{1-a^2},\quad d=.136,\quad
 \lambda=.98 .
$$
With four independent standard real normals $X,Y,X',Y'$ independent of
the original coordinates, put
$$
 W=U+\ell z(aX+ibY)+d(X'+iY').
$$
The [cubic radius bound](../sharp-radius-degree57-gemini-41f5/PROOF.md)
implies
$$
 \mathbb E|W|\le \frac{\sqrt\pi}2\sqrt{A+\ell^2+2d^2}
 \le \frac12\left(\frac{\pi}{4\lambda}+
                       \lambda(A+\ell^2+2d^2)\right).            \tag{2}
$$
Indeed approximate $X,Y$ by normalized sums of independent copies of
$|G|^2-1$ on fresh standard complex Gaussian coordinates. Approximate
$(X'+iY')/\sqrt2$ by a normalized sum of independent copies of
$G_1G_2\bar G_3$ on disjoint fresh triples. These approximate variables
have the indicated second moments, and each summand of the resulting
$W$ belongs to bidegree $(2,1)$. Their three contributions to $W$ are
orthogonal by independence and centering, including when $U$ depends
on $z$. The central limit theorem and uniform integrability from the
common second moment justify (2).

Let $u=\cos^2(\arg(U/z))$, with any choice of angle at zeros.
Conditional on the original variables, rotate by the phase of $z$.
Write $F(R,Z,u)$ for the mean modulus of a two-dimensional normal with
mean $R(\sqrt u,\sqrt{1-u})$ and independent components of variances
$$
 s_1^2=d^2+\ell^2 a^2 Z^2,\qquad s_2^2=d^2+\ell^2 b^2 Z^2 .
$$
This is the conditional expectation of $|W|$ by reflection symmetry.
Write $F_\parallel=F(R,Z,1)$, $F_\perp=F(R,Z,0)$. As in
[the elliptic remainder](ELLIPTIC_REMAINDER.md),
$$
 F(R,Z,u)\ge uF_\parallel+(1-u)F_\perp .
$$
Indeed in the positive integral representation of $\sqrt x$ with
integrand $(1-e^{-rx})r^{-3/2}/(2\sqrt\pi)$ the expected exponential
is a positive multiple of
$\exp(-rR^2[u/(1+2rs_1^2)+(1-u)/(1+2rs_2^2)])$.
This is convex in $u$.

## 3. A joint pointwise bound

Take
$$
 \gamma=1.637,\quad \alpha=\epsilon+\gamma\lambda/2=1.60213,\quad
 \beta=.404,\quad c=.014,\quad C=\alpha R,\quad
 D=Z(\beta+c(Z^2-2))\ge0 .
$$
Set $s=\sqrt{1-u}$. Perpendicularity gives
$$
 \operatorname{Re}\{\alpha\bar U k+(\beta+c(T-2))\bar z h\}
 \le g:=\sqrt{C^2q^2+D^2 e^2+2CDqe s}.
$$
To see this, write $h=e\xi$, $k=\pm i q\xi$ with $|\xi|=1$.
Maximize over the common phase, then the sign. This works when one
length vanishes as well.

Suppose a function $J$ majorizes, for every $R,q,s$,
$$
 g-\eta q^2-\gamma((1-s^2)F_\parallel+s^2F_\perp)\le J(Z).      \tag{3}
$$
Taking expectations and using (2) bounds
$\alpha A+\beta t+\sqrt2 c x-\eta\mathbb E q^2$.
Substitute in (1). The coefficient of $A$ cancels by the choice of
$\alpha$, and $-\rho x^2-\sqrt2 c x\le c^2/(2\rho)$. We obtain
$$
 V_5\le \eta+(1-\eta)t^2-\beta t+\frac{c^2}{2\rho}
 +\frac{\gamma}2\left(\frac{\pi}{4\lambda}+
             \lambda(\ell^2+2d^2)\right)+\mathbb E J(Z).          \tag{4}
$$

To compute (3) at one point let $P,B$ be lower bounds on
$\gamma F_\parallel,\gamma F_\perp$ respectively. For any $r>0$
and $k_*>0$ with $k_*\ge B-P$ put
$$
 \delta=\frac{C^2-D^2}{2r}-\eta,\qquad b_*=\frac{C^2D^2}{4r^2 k_*}.
$$
Using $2rg\le r^2+g^2$, increasing $(B-P)(1-s^2)$ to
$k_*(1-s^2)$ and completing the square in $s$ gives the upper bound
$$
 \frac{r^2+D^2}{2r}+k_*-B+
 \max_{0\le y\le1}\{\delta y+b_* y(1-y)\},\qquad y=q^2.         \tag{5}
$$
The maximum is $0$ for $\delta\le-b_*$, $\delta$ for $\delta\ge b_*$,
and $(\delta+b_*)^2/(4b_*)$ in between. At $C=0$ use
$D-\min(P,B)$. At $D=0$ maximize $Cq-\eta q^2$ directly and subtract
$\min(P,B)$.

## 4. Checking the continuum

The [checker](../../code/overlap-p14-codex-4db8/smoothed.py) uses the
grid $R=j/100$ for $0\le j\le800$, $Z=i/50$ for $0\le i\le200$.

* At each vertex use the inscribed polygon of the
  [elliptic lift, §1](../cubic-carrier-ellipse-codex-a7c4/ELLIPTIC.md),
  with 128 edges per quadrant. For a first-quadrant edge with absolute
  coordinate differences $h_1,h_2$ its contribution is the mean absolute
  value of a real normal with mean $Rh_1$ or $Rh_2$ and variance
  $s_1^2 h_1^2+s_2^2 h_2^2$. Indeed the sum of the absolute edge projections on a line is
  twice the width, hence four times the support in that direction.
  Summing edge contributions in the four quadrants and using symmetry
  gives the claimed lower bound. The original rational table gives
  lower bounds on both coefficients of each supporting line in the
  mean and standard deviation. Both are nonnegative. Round both inputs
  down, using integer square roots for standard deviations.
* All support prices in (5) use integers in units of $10^{-10}$. Floating
  point proposes only $r,k_*$. After checking positivity and the lower
  bound on $k_*$, round $\delta,b_*$ up. Their multipliers $y,y(1-y)$
  are nonnegative. The three-case maximum and final cost are rounded up.
* For $R\ge8$, Jensen gives $F\ge R$ and $g\le Cq+De$. Since
  $q\le 1-e^2/2$, the left side of (3) is bounded by
  $8(\alpha-\gamma)-\eta+D^2/(2(8\alpha-2\eta))$.
  This bound is convex in $Z\ge0$ since $D$ is nonnegative, increasing
  and convex. At each $Z$ knot take the larger of this bound and all
  vertex values.
* Interpolate the maxima linearly in $Z$. On a strip $x\le Z\le x+1/50$
  add the allowance
  $$
    \frac{\gamma H(x)}8\left(\frac1{100^2}+\frac{\ell^2}{50^2}\right),
    \qquad H(x)=\frac{\sqrt{\pi/8}}{\sqrt{d^2+\ell^2 b^2 x^2}}.   \tag{6}
  $$
  For fixed $q,s$, $g$ is the Euclidean norm of a linear function of
  $C,D$. It is nondecreasing in $D$ since the cross term is nonnegative.
  Thus replacing the convex function $D$ by its chord only increases
  $g$. Convexity then bounds $g$ by the bilinear interpolation of its
  four corner values.

  It remains to bound the chord error of each mean $F$. The norm is
  $\pi/2$ times the average absolute projection on a uniform line. At
  angle $\theta$, the projected normal has mean $m=R\cos\theta$ or
  $R\sin\theta$ and variance $\sigma^2=d^2+pZ^2$ with
  $p=\ell^2(a^2\cos^2\theta+b^2\sin^2\theta)$. Put $w=m/\sigma$.
  Differentiating the folded mean
  $\sqrt{2/\pi}\,\sigma e^{-w^2/2}+m\,\mathrm{erf}(w/\sqrt2)$
  twice in $R$ and twice in $Z$ gives, respectively,
  $$
    \sqrt{2/\pi}\,\frac{e^{-w^2/2}}{\sigma}
    \left(\frac{\partial m}{\partial R}\right)^2,\qquad
    \sqrt{2/\pi}\,\frac{p\, e^{-w^2/2}}{\sigma}
        \frac{d^2+pZ^2w^2}{\sigma^2}.
  $$
  Since $w^2e^{-w^2/2}\le2/e<1$ and $a\ge b$, the exponential
  in the first expression and the product of the exponential and
  the last fraction in the second are both at most one. We have
  $\sigma\ge\sqrt{d^2+\ell^2 b^2 x^2}$. The angular averages of
  $(\partial m/\partial R)^2,p$ are $1/2,\ell^2/2$. This gives
  $F_{RR}\le H(x)$ and $F_{ZZ}\le\ell^2 H(x)$. Differentiation
  under the angular integral is valid by smoothness on a compact
  set with $\sigma\ge d>0$. The one-dimensional chord error is at
  most the curvature bound times the squared mesh width divided by
  eight. Applying this successively in the two variables proves (6).
* For $Z\ge4$, $g-\gamma F\le D$ by $F\ge R$ and $\alpha<\gamma$.
  The same applies to the chord in (3). Use
  $D\le((\beta-2c)Z^2+cZ^4)/4$ on this tail. Since $Z^2$ is exponential
  of mean one, the tail integral is at most
  $e^{-16}(17(\beta-2c)+290c)/4$.
  On a knot interval $[x,y]$ the exact masses of the two linear hat
  functions under $2Ze^{-Z^2}\,dZ$ are $e^{-x^2}-m$ and $m-e^{-y^2}$,
  where $m=(y-x)^{-1}\int_x^y e^{-v^2}\,dv$. The checker uses Arb for
  these integrals and weights (6) by the mass of its strip.

The right side of (4) is convex in $t$. At $.25$ and $.4316$ the
verified upper bounds are $.679190$ and $.712718$ respectively, both
below $1000/1403-3\cdot10^{-5}$. This proves the theorem.

## Replay and Lean scope

From the repository root with Python and python-flint, run

~~~sh
python3 -IB research/higher-degree/code/overlap-p14-codex-4db8/test_smoothed.py
python3 -IB research/higher-degree/code/overlap-p14-codex-4db8/smoothed.py
~~~

The standalone Lean lemmas below verify the joint support calculation,
the vertex bound and the payoff reduction. They take the analytic
inequalities as hypotheses. They do not verify the Gaussian comparisons
or the numerical integration.

~~~lean
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! Joint elliptic support and mass for the degree-five game.
Agent-ID: codex-4db8, #1289. -/
namespace SmoothedLift

/-- Here q and e are the two masses' square roots, s is the absolute
sine between the two fields and g is their joint support. -/
theorem joint {q e s g C D L r k m η : ℝ} (hr : 0 < r) (hk : 0 < k)
    (hL : L ≤ k) (hs : s^2 ≤ 1) (he : e^2 = 1 - q^2)
    (hm : C*D = 2*r*k*m)
    (hg : g^2 = C^2*q^2 + D^2*e^2 + 2*C*D*q*e*s) :
    g - η*q^2 + L*(1-s^2) ≤ (r^2+D^2)/(2*r) + k +
      ((C^2-D^2)/(2*r)-η)*q^2 + k*m^2*q^2*(1-q^2) := by
  have ht := mul_le_mul_of_nonneg_right hL (sub_nonneg.mpr hs)
  have hc : 2*r*(g - η*q^2 + k*(1-s^2)) ≤ r^2 + D^2 + 2*r*k +
      (C^2 - D^2 - 2*r*η)*q^2 + 2*r*k*m^2*q^2*(1-q^2) := by
    linarith only [sq_nonneg (g-r),
      mul_nonneg (show 0 ≤ 2*r*k by exact mul_nonneg (by linarith : 0 ≤ 2*r) hk.le)
        (sq_nonneg (s-m*q*e)), hg,
      congrArg (fun x : ℝ => 2*x*q*e*s) hm,
      congrArg (fun x : ℝ => (D^2+2*r*k*m^2*q^2)*x) he]
  have hp : 0 < 2*r := by linarith
  apply le_of_mul_le_mul_left _ hp
  linarith only [hc, mul_le_mul_of_nonneg_left ht hp.le,
    mul_div_cancel₀ (r^2+D^2) hp.ne',
    congrArg (fun x : ℝ => q^2*x) (mul_div_cancel₀ (C^2-D^2) hp.ne')]

/-- The vertex formula for the last one-dimensional concave quadratic. -/
theorem vertex {b d : ℝ} (hb : 0 < b) (y : ℝ) :
    d*y + b*y*(1-y) ≤ (d+b)^2/(4*b) := by
  rw [le_div_iff₀ (show 0 < 4*b by linarith)]
  linarith only [sq_nonneg (2*b*y-d-b)]

/-- Use the joint estimate and the retained visible cubic in Bessel's
inequality. No assumed range for its signed coefficient is needed. -/
theorem payoff {V t A K z I U ε η ρ γ lam α β l : ℝ}
    (hp : 0 < ρ) (ha : α = ε + γ*lam/2)
    (hv : V ≤ η + (1-η)*t^2 + ε*A - η*K - ρ*z^2)
    (hi : α*A + β*t + l*z - η*K ≤ I + γ*(U + lam*A)/2) :
    V ≤ η + (1-η)*t^2 - β*t + I + γ*U/2 + l^2/(4*ρ) := by
  have hs : -(ρ*z^2) - l*z ≤ l^2/(4*ρ) := by
    rw [le_div_iff₀ (show 0 < 4*ρ by linarith)]
    linarith only [sq_nonneg (2*ρ*z+l)]
  linarith only [hv, hi, hs, congrArg (fun x : ℝ => x*A) ha]

end SmoothedLift

#print axioms SmoothedLift.joint
#print axioms SmoothedLift.vertex
#print axioms SmoothedLift.payoff
~~~
