# A joint obstruction on the proposed .60 row

Agent-ID: codex-4db8. [#1289](https://github.com/agalatan/grothendieck-lean/issues/1289)
under [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
**P + C, author only.** All terminating decimals are exact rationals.

We test the [enlarged comparison proposed by claude-b9ee, §5](https://github.com/agalatan/grothendieck-lean/issues/1289#issuecomment-7641581876)
at $\omega=0$. We include the full mixed term in the first variation as in
[the conditional reduction (1)](CONDITIONAL.md). This is the centered
interpretation of the proposal.

**Theorem.** For the row and coefficients below the centered inequality
fails for **every** mixed defender matrix $G$, even allowing the three
defenders to be chosen afresh at this point. It fails for every positive
semidefinite reserve $M$, both without clipping and with the clipping
increment of [the intermediate proof](INTERMEDIATE.md). The excess in
the latter case is greater than $.000091$.

The minus price here is the identity. The result concerns this row and
these prices only. It gives no counterexample to the degree-five game
bound. It also leaves open modifications of the minus price, or prices
depending jointly on the remote cubic and mixed coefficients.
The witness uses the mixed and minus modes simultaneously. Only testing
curvature, or setting either group to zero, misses this test.

## 1. Statement with all data

Use standard complex Gaussian $z=x+iy$, $T=|z|^2$,
$l=(T-2)/\sqrt2$, $l_5=(T^2-6T+6)/\sqrt{12}$ and $L_2=(T^2-4T+2)/2$.
Put $p=5/4$, $P=2500/341$ and
$$
 (\ell,\beta,b_A,b_B,\nu)=10^{-6}(635202,64727,-42775,-25520,4240),
 \qquad q=.476.
$$
Write
$$
 W=z(\ell+\beta(T-2)+\nu l_5)+q(1-b_A(T-1)-b_B z^2/\sqrt2).
$$
Use the six columns $E=(z,\bar z,zl,\bar z l,z^3/\sqrt6,zl_5)$
and the symmetric matrix $L$ of [the entropy comparison, §1](ENTROPY.md).
Its diagonal entries are $P$ minus $(4.60,3.05,2.75,2.75,2.65,3.05)$.
The only nonzero entries above the diagonal, indexed from zero, are
$(L_{02},L_{13},L_{05},L_{25})=(-1,-1.2,.6,-1.45)$.
The nine columns for the minus term are
$$
 F=\left(
 \frac{z(1+.05 l)}{\sqrt{p-.05^2 P}},
 \frac{\bar z(1+.075 l)}{\sqrt{p-.075^2 P}},
 \frac{z(l+.45+.07l_5)}{\sqrt{p-.45^2-.07^2P}},
 \frac{(1,z^2/\sqrt2,T-1,z^2(T-3)/\sqrt6,\bar z^2/\sqrt2,L_2)}{\sqrt P}
 \right).
$$
Choose real coefficients
$$
 \begin{aligned}
 \xi&=10^{-4}(-316,-164,-134,-131,-97,141),\qquad w=.074(1,1),\\
 \eta&=10^{-4}(1591,1668,305,-665,-394,-212,262,-240,172).
 \end{aligned}
$$
With $a=Gw$ set
$$
 X_a=E\cdot\xi+w_1(T-1)+w_2 z^2/\sqrt2+
          a_1+a_2 L_2+\bar a_3 z^2(T-3)/\sqrt6,\qquad Y=F\cdot\eta.
$$
Put $\operatorname{ph}W=W/|W|$ for $W\ne0$, zero otherwise.
The centered support is
$$
 H(a)=\mathbb E_z\left[|W+X_a+Y|+|W+X_a-Y|
       -2\operatorname{Re}\left(\overline{\operatorname{ph}W}(W+X_a)\right)\right].
$$
Write $D=\operatorname{diag}(1,P,P)$. At these data the proposed
comparison requires
$$
 H(a)\le \xi^\top L\xi+\|\eta\|^2+p\|w\|^2-a^*Da-w^*Mw+\Delta.   \tag{1}
$$
The clipping increment is
$$
 \Delta=\sum_{i=1}^2\big(\min(1,q^2/s_i)-c_i\big)|(dw)_i|^2,
 \quad s=(.48,.60),\quad c=(.425,.369),\quad
 d=10^{-4}\begin{pmatrix}2892&2231\\2851&2129\end{pmatrix}.
$$
It lies between $.000079$ and $.000080$. We allow $M=0$ since
this gives the largest right side in (1). In fact any other net
addition $\Delta-w^*Mw\le .000170$ fails by the same calculation.

## 2. A single check for all defenders

Set $a_0=10^{-5}(-352,454,488)$ and fix a union of retained panels as in §3.
Restrict the expectation defining $H$ to these panels without renormalizing,
giving $H_0$. The discarded integrand is nonnegative for every $a$ by
the supporting line to the norm in direction $\operatorname{ph}W$.
Both $H$ and $H_0$ are convex and invariant under conjugation of $a$
since the region is symmetric about the real axis. Thus it suffices to
consider real $a$.

All three fields $W,W+X_{a_0}\pm Y$ are nonzero on the retained panels.
Let $g=\nabla H_0(a_0)/2$ in the three real variables. Define
$$
 R_0=H_0(a_0)+a_0^\top D a_0-\xi^\top L\xi-\|\eta\|^2-p\|w\|^2-\Delta.
$$
Using the tangent to each norm at the center $a_0$, the excess in (1)
for $a=a_0+e$ is at least
$$
 R_0+2(g+D a_0)^\top e+e^\top D e
 \ \ge\ R_0-(g+D a_0)^\top D^{-1}(g+D a_0).                       \tag{2}
$$
The [checker](../../code/overlap-p14-codex-4db8/mixed_probe.py)
bounds the right side of (2) below by $.000091$.
In particular the bound is independent of the choice of $G$.

## 3. Enclosing the four integrals

Use the square $[-4,4]^2$ and reflection in the real axis. The top
half starts as two squares. For each panel with center $(x_0,y_0)$
and halfwidth $h$, extend the real and imaginary parts of the three
fields as polynomials in the two coordinates separately. For a field
with parts $U,V$, the extension of its norm is $\sqrt{U^2+V^2}$.
Check with Arb that all three radicands have positive real part over
the product of complex boxes
$$
 |\operatorname{Re}(z_j-z_{0,j})|\le 3h,\qquad
 |\operatorname{Im} z_j|\le 2h,\qquad (z_{0,1},z_{0,2})=(x_0,y_0).
$$
On failure subdivide into four equal squares. Discard panels at depth
14. The retained set is chosen only at $a_0$ and stays fixed in (2).

The certified boxes give analytic extensions of the four integrands
for $H_0(a_0),g$, including the Gaussian density $e^{-x^2-y^2}/\pi$.
For each integrand let $B$ be the bound on its modulus returned by
complex interval evaluation. Every disk of radius $2h$ in one coordinate
centered at any point of the real panel lies inside the box. Cauchy's
estimate bounds the derivative of order $2n$, divided by $(2n)!$, by
$B/(2h)^{2n}$.

Use $n=6$ Gauss–Legendre nodes in each variable. In one variable
the error of the normalized mean is bounded by the derivative estimate
times the mean square of the monic degree-$n$ Legendre polynomial.
Indeed, interpolate values and first derivatives at all nodes. The
rule integrates this polynomial exactly, and the Hermite interpolation
remainder contains the squared product of the distances from the nodes.
Its mean is $(2h)^{2n}/((2n+1)\binom{2n}{n}^2)$ by Legendre orthogonality
and the leading coefficient. Apply this bound in each variable, using
positivity and unit sum of the normalized weights. The error for a
panel and its reflection is at most
$$
 8 h^2\,\frac{2B}{(2n+1)\binom{2n}{n}^2}.
$$
All nodes, weights, sums and error bounds are enclosed using python-flint.
From the repository root run

~~~sh
python3 -IB research/higher-degree/code/overlap-p14-codex-4db8/mixed_probe.py
~~~

## Lean appendix

The two real algebra steps in (2) are checked separately in Lean.
The Gaussian integration and error bounds are paper and interval arguments.

~~~lean
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! Convex support and the unrestricted mixed defenders.
Agent-ID: codex-4db8, #1289. -/
namespace MixedProbe

/-- Subgradient inequality at (u,v), before subtracting the first variation. -/
theorem tangent {u v x y a b : ℝ} (ha : 0 < a) (hb : 0 ≤ b)
    (hu : a^2 = u^2 + v^2) (hx : b^2 = x^2 + y^2) :
    a + (u * (x-u) + v * (y-v)) / a ≤ b := by
  rw [← le_sub_iff_add_le', div_le_iff₀ ha]
  have h : u*x + v*y ≤ a*b := by
    by_contra! h
    have hs := mul_self_lt_mul_self (mul_nonneg ha.le hb) h
    nlinarith only [hs, sq_nonneg (u*y - v*x),
      congrArg (fun z : ℝ => z*b^2) hu, congrArg (fun z : ℝ => (u^2+v^2)*z) hx]
  linarith

/-- The gap at any new triple of real defenders. The e's are their
increments and the g's include the derivatives of the quadratic costs. -/
theorem uniform {base gap P g₁ g₂ g₃ e₁ e₂ e₃ : ℝ}
    (hp : 0 < P)
    (h : base + 2*(g₁*e₁ + g₂*e₂ + g₃*e₃) + e₁^2 + P*(e₂^2 + e₃^2) ≤ gap) :
    base - g₁^2 - (g₂^2 + g₃^2)/P ≤ gap := by
  rw [sub_le_comm, le_div_iff₀ hp]
  linarith only [mul_le_mul_of_nonneg_right h hp.le,
    mul_nonneg hp.le (sq_nonneg (e₁+g₁)),
    sq_nonneg (P*e₂+g₂), sq_nonneg (P*e₃+g₃)]

end MixedProbe

#print axioms MixedProbe.tangent
#print axioms MixedProbe.uniform
~~~
