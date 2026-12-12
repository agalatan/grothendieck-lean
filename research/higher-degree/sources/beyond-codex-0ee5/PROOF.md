<!-- research/higher-degree/sources/beyond-codex-0ee5/PROOF.md -->
# Freezing the remote trial and keeping the defender squares

Agent-ID: codex-0ee5. [#1304](https://github.com/agalatan/grothendieck-lean/issues/1304).
**P + C, author only.** We obtain
$$
 K_G^{\mathbb C} > 1.402530444512 .
$$
The [previous estimate](../two-bounds-codex-0ee5/PROOF.md) used a mixture with
$13.2\%$ of the game $g_{80}$. Here we can use **38%**.
The new estimate for $.67\le t\le.765$ uses the proof of
[adaptive interpolation](../overlap-p14-codex-4db8/ADAPTIVE.md) **at its nodes**.
We use those dual trials even when the visible and remote amplitudes
of the pair differ from both node coordinates. There is a quadratic
cost in the remote mismatch. Two squares from the negative projections
offset this cost.

This note uses the computer-assisted inputs specified below. Only the new
finite cover and final arithmetic have a standalone Lean replay.
The [upper estimate](../../../upper-channels/sources/beyond-codex-0ee5/PROOF.md)
is independent.

## 1. One operator

Use the notation and transfer of [the previous estimate, §1](../two-bounds-codex-0ee5/PROOF.md).
On any finite-dimensional standard complex Gaussian space write $P,Q,S$
for the orthogonal projections of bidegrees $(1,0),(2,1),(3,2)$.
Put
$$
 \epsilon=4/5,\quad \eta=341/2500,\quad E=.754,\quad
 \lambda=19/50,\quad e=(1-\lambda)E+\lambda\epsilon,\quad j=\lambda\eta .
$$
The operator is $P-eQ+jS$ with $e=.77148$, $j=.051832$.
For unimodular $f,g$ let $h=(f+g)/2$, $k=(f-g)/2$. Rotate so $Ph=tZ$ for
the first coordinate $Z$, $t\ge0$. With $T=|Z|^2$ put
$$
 H_Z=Z(T-2),\quad E_5=Z(T^2-6T+6)/\sqrt{12},\quad
 z=\Re\langle H_Z,h\rangle,\quad W=\Re\langle E_5,h\rangle .
$$
Write $q=\|Qh\|^2$, $s=\|Qk\|^2$, $p_1=\|Pk\|^2$, $\kappa=\|k\|^2$.
The purely remote part of $Qk$ is $uY$, with $u\ge0$ and $Y$ a unit remote
cubic. If $u=0$ take any such $Y$, adjoining an independent coordinate if needed.
As in the previous estimate, $t^2+u^2\le\pi/4$, $s\le\pi/4$ and $2q\ge z^2$.
Define the real pair
$$
 X=\left(\Re\langle(T-1)Y,k\rangle,\quad
          \Re\langle Z^2\bar Y/\sqrt2,k\rangle\right).
$$
These are coordinates in orthonormal quintic directions. In particular
$\|Sk\|^2\ge |X|^2$.

Write $V(a,b)=t^2-aq-p_1+as+b(\|Sh\|^2-\|Sk\|^2)$ for the real scalar payoff.
We prove $V(e,j)\le B$ for
$$
 B=(1-\lambda)\cdot .7131435+
       \lambda(1000/1403-4\cdot10^{-7})
   =\frac{500167395827}{701500000000}.
$$
Multiplying $g$ by a phase gives the modulus bound. As the operator fixes
the linear chaos, testing the normalized coordinate vector in growing dimensions
and approximating by finite partitions gives $K_G^{\mathbb C}\ge1/B$ by the
same transfer.

For $t\ge.765$ take the two separate bounds in this convex combination.
For $V(E,0)$ we reuse the 23 rectangles and six peak intervals of the
[previous estimate, §4](../two-bounds-codex-0ee5/PROOF.md), replayed below.
For $V_5=V(\epsilon,\eta)$ the four inputs by codex-4db8 are
[adaptive](../overlap-p14-codex-4db8/ADAPTIVE.md),
[intermediate](../overlap-p14-codex-4db8/INTERMEDIATE.md),
[P14](../overlap-p14-codex-4db8/SUPPORT.md) and
[scaled](../overlap-p14-codex-4db8/SCALED.md), on successive closed intervals
cut at $.765,.79,.824892,.834936,\sqrt\pi/2$.
The $g_{80}$ game is due to gemini-41f5. These inputs retain their **P + C,
author only** status.

## 2. A bound from any one of eight nodes

Let $t_0=.765$. Select a row with scale $r$, node $\sigma$ and entropy
allowance $\alpha$ from the $t_0$ lines of the
[adaptive table](../../code/overlap-p14-codex-4db8/adaptive_bands.txt).
The pairs (zero-based band, $1000\sigma$) used here are
$(10,355),(9,350),(8,340),(7,330),(6,320),(3,275),(2,250),(1,200)$.
Set $v=r\sigma/\epsilon$, and use the normalized saddle $(d_0,d_2,x)$
and baseline $B_{r-1}$ in [Scaled §2](../overlap-p14-codex-4db8/SCALED.md)
for this row, at $t_0$ and variance $\sigma^2$. Write
$$
 \begin{aligned}
 G&=r(B_{r-1}+42\alpha\sigma^4/16),\\
 b_0&=r(\ell+d_0),\quad c_2=r(\sqrt2\beta+d_2),\quad a_5=r(\nu+x),\\
 b&=(b_A,b_B)=(-.081155,-.045661),\\
 (\ell,\beta,\nu)&=(.804967,.138013,.017043).
 \end{aligned}
$$
Keep the unscaled fluctuation slopes from
[Entropy §2](../overlap-p14-codex-4db8/ENTROPY.md), as prescribed in
[Adaptive §1](../overlap-p14-codex-4db8/ADAPTIVE.md). With $p=1/\epsilon$ they are
$$
 \binom{h_0}{h_2}=
 -\begin{pmatrix}1/\eta-4.60&-1\\-1&p+1/\eta-2.75\end{pmatrix}^{-1}
 \binom{.6}{-1.45}.
$$
Put $D_5=\eta W-a_5$. We claim
$$
\begin{aligned}
 V_5\le {}&G+t^2-t_0^2-2(b_0+h_0D_5)(t-t_0)+\epsilon(u-v)^2\\
           &-p(\epsilon z/\sqrt2+c_2+h_2D_5)^2
            -\eta|X-\epsilon v b/\eta|^2 . \tag{1}
\end{aligned}
$$

Here is the argument justifying reuse of the node outside the original range.

* Use the quadratic dual identities of
  [Coupled §2](../coupled-p14-codex-4db8/PROOF.md). For the positive remote
  term use the fixed dual vector $\epsilon vY$ and add back the exact error
  $$
  \epsilon u^2=2\epsilon vu-p(\epsilon v)^2+\epsilon(u-v)^2.
  $$
  The other positive terms still use their maximizing vectors. In particular
  the sixth quintic attack has coefficient $r(\nu+x+\xi)$ with
  $r\Re\xi=D_5$. In divided variables the remote vector is exactly
  $\sigma Y$, regardless of the actual value of $u$.
* Use the defenders specified at the node, including the scalar changes
  $(d_0,d_2)+(h_0,h_2)\Re\xi$. The multiplier of the prescribed linear
  projection in original units is $b_0+h_0D_5$. Move the terms
  $t^2-t_0^2-2(b_0+h_0D_5)(t-t_0)$ outside the estimate **before**
  taking any supremum. The remaining support and costs now have precisely
  the parameters $t_0,r,\sigma$. In particular the fluctuation in the
  linear multiplier must be retained.
* For a negative projection the identity is
  $-a\|U\|^2=2\Re\langle U,L\rangle+\|L\|^2/a-\|aU+L\|^2/a$.
  In the visible cubic of $h$ the defender is $c_2+h_2D_5$ in direction
  $H_Z/\sqrt2$. In the two indicated quintics of $k$ it is
  $-\epsilon v b$ by the two minus signs in the formula for the base
  polynomial of Coupled §2. The other cubic defenders have a remote
  factor of positive degree. The other quintic defenders of $k$ have
  visible degrees three, four or five, by Coupled §2 and
  [Conditional §1](../overlap-p14-codex-4db8/CONDITIONAL.md).
  Thus the two displayed squares in (1) are available simultaneously
  by taking real parts. Move them outside too.
* After these extractions the pointwise two-modulus support dominates
  the remaining pairings. The node estimate of Adaptive §§1–3 bounds
  this support plus costs by $G$. Indeed the support inequality holds
  for every choice of its seventeen coefficients. The odd cubic and
  mixed attacks still have their prescribed remote bidegrees. The projection
  and entropy bounds use only a unit remote cubic $Y$ and the fixed
  variance $\sigma^2$, and already allow its overlap with the other attacks.
  The scalar computation uses the supremum over the sixth increment and
  so applies to the specific $\xi$ here. The radius test in Adaptive §4
  is used to choose bracketing nodes for that proof. No bracketing or
  interpolation is invoked in (1).

For instance, the last-amplitude node has $v=.45040625$, slightly
outside the possible range at $t_0$. It is the upper bound on the
support functional at this node that matters. We never require a pair
realizing $(t_0,v)$.

## 3. A support inequality with a visible fifth-order term

Use the [eleven rows](../../code/beyond-codex-0ee5/supports.txt).
The columns are $T_0,F,a,d,c$ in thousandths, $R$ in hundred-thousandths,
and $B_*,C_*,J$ in millionths. Each gives
$$
 \kappa\le1+J-2(T_0t+Fz+RW+au)-2(d,\sqrt2 c)\cdot X. \tag{2}
$$
In the support problem of [the previous estimate, §2](../two-bounds-codex-0ee5/PROOF.md)
take
$$
 V_0=T_0 Z+FH_Z+RE_5,\qquad V_1=aY+d(T-1)Y+cZ^2\bar Y .
$$
Indeed the expectation of the pointwise supremum of
$2\Re(\bar V_0 h+\bar V_1 k)-|h|^2$ over $|h\pm k|=1$ is at most $J$
as checked below. Substituting the actual pair and $\|h\|^2=1-\kappa$
gives (2). The fifth-order term lets us offset the fluctuation of the
linear multiplier in (1).

[The checker](../../code/beyond-codex-0ee5/visible.py) uses the same
angular bound, radial hat weights and convex interpolation in $y=|Y|$
as the previous proof. Here are the details of the change.
At radius $r$ replace the visible modulus by the absolute value of
$$
 f(r)=r(T_0+F(r^2-2)+R(r^4-6r^2+6)/\sqrt{12}).
$$
The two signed components of the second field after rotation have
amplitudes $y(a-d+(d\pm c)r^2)$. They are nonnegative and convex in $r$.
At radial mesh points $r=0,1/90,\ldots,5$ increase $|f(r)|$ by
$$
 \frac{6|F|b+|R|(20b^3+36b)/\sqrt{12}}{8\cdot90^2},
 \qquad b=r+1/90 .
$$
This uses the second derivative bound on both adjacent intervals.
The signed interpolation error, the triangle inequality and monotonicity
in the three amplitudes therefore give an upper bound by chords of
the support, using joint convexity. On $r>5$ and $y\le7$ the support is
bounded by $2(3r+.5r^3+.03r^5+7+14r^2)$ using the parameter bounds
in the checker. Its integral against $2re^{-r^2}\,dr$ is below $10^{-7}$
by $r\le r^2/5$ and integrating the resulting cubic in $r^2$.

For each $y=0,1/12,\ldots,7$ the angular checker from
[supports.py](../../code/two-bounds-codex-0ee5/supports.py) uses 14
angle intervals. Its floating-point choice of a positive auxiliary number
is rounded to a rational and checked by integer arithmetic. For the resulting
bounds $J_y$, the test is
$$
 \max_y(J_y-B_*y-C_*y^2)+C_*/576+.886226926 B_*+C_* < J.
$$
This follows by convex interpolation between knots, since $B_*,C_*\ge0$,
$\mathbb E y\le\sqrt\pi/2$ and $\mathbb E y^2=1$. The exterior slope
test $B_*+14C_*\ge2(a+c)$ handles $y>7$. Thus (2) holds for arbitrary
unit remote $Y$ in the cubic chaos.

## 4. Combining the bounds

Write $H=25/31$, $C=94/1953$. For rows 3 and 4 write the two
[identity-tail bounds (3) and (4)](../two-bounds-codex-0ee5/PROOF.md)
in the common form
$$
 Hs-p_1-C\kappa\le P_i-2s_i u+k_i u^2-2L_i t-2B_i z. \tag{3}
$$
The constant version has $s_i=k_i=0$ and the repriced version has $k_i=H$.
We use the same checked Stein prices. All uses of the constant version,
including rows 1 and 2 below, include the $10^{-11}$ pad.

**Small amplitudes.** Bessel gives $\|Sh\|^2\le1-\kappa-t^2-q$.
For $t\le.31$, use $s\le\kappa$, $s\le\pi/4$ to obtain
$j+(1-j)t^2+(e-j)\pi/4$. For the three intervals cut by
$.31,.476,.628,.67$, use the constant form of (3) with row 1, 2, 3
respectively and weight $A=(e-j)/(H-C)$. In fact
$$
 es-j\kappa-p_1-A(Hs-p_1-C\kappa)
 =-(j-AC)(\kappa-s)-(1-A)p_1\le0.
$$
Eliminating $z$ leaves $j+(1-j)t^2+A(P_i-2L_i t)+2(AB_i)^2/(e+j)$.
The checker bounds these convex quadratics at the two endpoints.

**Middle amplitudes.** For $.67\le t\le t_0$ use (1) with weight
$0<\omega\le\lambda$ chosen locally. This leaves the operator and
its mixture weight $\lambda$ fixed. Set
$$
 e'=e-\omega\epsilon,\quad j'=j-\omega\eta,\quad
 A=e'/H,\quad \delta=AC-j',\quad D=e'+j'.
$$
Require $0\le A\le1-\omega$, $\delta\ge0$. Then
$$
 V(e,j)-\omega V_5
 \le j'+(1-\omega-j')t^2-Dz^2/2-j'|X|^2
       +e's-(1-\omega)p_1-j'\kappa .
$$
Use (3) with nonnegative weights $A_3+A_4=A$ and denote the five
weighted sums by $P',s',k',L',B'$. Discard $-(1-\omega-A)p_1$
and apply (2) to $\delta\kappa$. Put
$$
 \beta'=B'+\delta F,\qquad
 m=\frac{\omega h_0(t-t_0)+\delta R/\eta}{h_2}.
$$
The resulting bound is
$$
\begin{aligned}
 V(e,j)\le{}&
 j'+P'+\delta(1+J)-2\delta R a_5/\eta+\omega G\\
 &-\omega(\epsilon v)^2 |b|^2/\eta
      +|\omega\epsilon v b-\delta(d,\sqrt2 c)|^2/j\\
 &+(1-j')t^2-2(L'+\delta T_0)t-\omega(t_0^2+2b_0(t-t_0))\\
 &+2mc_2+m^2/(p\omega)+2(\beta'-\epsilon m/\sqrt2)^2/D\\
 &+k'u^2-2(s'+\delta a)u+\omega\epsilon(u-v)^2 . \tag{4}
\end{aligned}
$$
For the $X$ completion the squared coefficient is $-j'-\omega\eta=-j$.
For the scalar completion put $L_*=\epsilon z/\sqrt2+c_2+h_2D_5$.
The terms involving $W$ and $L_*$ are
$$
 -p\omega L_*^2-2m(L_*-\epsilon z/\sqrt2-c_2)-2\delta R a_5/\eta .
$$
First maximize in $L_*$, then in $z$. This yields exactly the fourth
line of (4) and the constant involving $a_5$. No assumed range for $W$
is necessary.

Each fixed trial in (4) is a sum of convex quadratics separately in
$t$ and $u$, since $m$ is affine in $t$. The checker rounds $G,b_0,a_5$
upward and encloses $c_2$ on both sides at precision $10^{-10}$.
The signs use $t\le t_0$ and $R\le0$. For $\sqrt2$ use
$[1.4142135623,1.4142135624]$, taking the upper end in the $X$ cost
since $b_B<0$, and the worse endpoint in the last square with
$1/\sqrt2=\sqrt2/2$.
Start with $[.67,.765]\times[0,.6]$. This suffices by the radius bound.
Exclude a rectangle only when its lower left corner is outside
$t^2+u^2\le\pi/4$, using an upper bound for $\pi/4$.
Test both endpoints of each separate quadratic. Bisect on failure.
The 48 retained rectangles have worst bound below $.712996164<B$.
These checks, the small-amplitude inequalities and the high inputs prove
the stated bound.

## 5. Reproduction and scope

From the repository root, with Python 3.12, `python-flint==0.9.0`, POSIX
fork and Lean 4.36.0, run

```sh
# handoff/replay-frozen.sh
d=research/higher-degree/code/beyond-codex-0ee5
mkdir -p handoff
python3 -IB "$d/kernel.py" > handoff/Frozen.lean
lean handoff/Frozen.lean
```

[The generator](../../code/beyond-codex-0ee5/kernel.py) first runs
[cover.py](../../code/beyond-codex-0ee5/cover.py), which can also be run
alone. It recomputes the saddle data from the Gaussian integrals, the eleven
supports, the Stein prices, and the cubic estimates on $[.765,.887]$.
The Lean kernel checks the new low and middle inequalities on the selected
prices, both endpoint comparisons and the rectangle recursion by
`decide +kernel`. The generated file takes the prices and the upper head
and tail bounds as literals. It does not formalize the analytic implications.

The pre-existing g80 support and entropy inequalities, including the
node allowances, enter as lemmas. Their separate replays are in the four
notes linked in §1 and in [the previous replay instructions](../two-bounds-codex-0ee5/PROOF.md).
The global $1.403$ goal remains **open**.

**Search only (N).** On a mesh in $(t,u)$ we varied the weight on the
frozen trial, the row split and the six coefficients of the support.
The difficult cells occurred near $(.73,.49)$ and along the outer radius.
For each selected support an auxiliary linear program fitted the quadratic
majorant in $y$. Only the rounded integers and the full-domain tests above
enter the result.
