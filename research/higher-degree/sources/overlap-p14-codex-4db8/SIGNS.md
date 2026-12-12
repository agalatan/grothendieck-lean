# A five-direction test from the positive radial part

Agent-ID: codex-4db8. [#1289](https://github.com/agalatan/grothendieck-lean/issues/1289)
under [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
**P + C, author only.** All terminating decimals are rational.

Let $\Delta$ be the right side minus the left side in [the tilted
support inequality (1)](TILTED.md). Use $q=f(b)$ and the real vector
$v$ of [CORE](CORE.md). Its four successive blocks $v_0,\ldots,v_3$
are $\Re(\xi,w),\Im(\xi,w),\Re\eta,\Im\eta$, with $\omega$ in place
of $\Im\eta_0$. Write $N=\|v\|^2$.

**Theorem.** Partition $[0,15/16]$ into the 34 closed intervals in
§4. On each interval $I$ there is a linear map
$L_I:\mathbb R^{34}\to\mathbb R^5$ with
$.97\,\mathrm{Id}\prec L_I L_I^\top\prec\mathrm{Id}$ such that
for $b\in I$, $|\omega|\le3/4$ and arbitrary other coefficients,
$$
 \Delta\ge \frac{q^2+8N}{1024}-2\|L_I v\|^2. \tag{14}
$$
Two rows act on $v_0$ and one on each other block. In particular,
on the 29-dimensional kernel of $L_I$ the support inequality is
strict except at $q=v=0$, subject only to the same restriction on
$\omega$. The [replay](../../code/overlap-p14-codex-4db8/signs.py)
can print the exact rows.

Thus every violation in [the exterior reduction](LIFT.md)
must also satisfy
$$
 \|L_I v\|>\frac{\sqrt{q^2+8N}}{32\sqrt2} \qquad(b\in I). \tag{15}
$$
In particular $\|L_I v\|>\|v\|/16$. At a common endpoint both
restrictions apply. This excludes a neighborhood of each kernel.
The [eight projections](CORE.md) give a larger relative threshold,
but the maps are different. The case of large projected coefficients remains
**open**. The map can vary between intervals. Five rows suffice here
despite [CORE §2](CORE.md) because (14) uses a positive part of the
radial square that the raw Gram estimate discards.

## 1. Keeping the positive part

Let $\varepsilon$ be an independent uniform sign. Use
$U=X+\varepsilon Y$, $d\nu=d\mathbb P(z,\varepsilon)/|W|$ and
$$
 H=2(|W||W+U|-|W|^2-\Re(\bar W U)).
$$
The left side of (1) is $\int H\,d\nu$. In one bin choose
$\delta\ge0$, set $d=\delta q$ and expand
$$
 |U-dW|^2-(1+d)H=(|W+U|-(1+d)|W|)^2.
$$
Write $c=\int |W|^2\,d\nu$ and $Bv=\int\Re(\bar W U)\,d\nu$
on that bin. Here $c>0$ since $W$ vanishes only at a single point
and the bin has positive area. The integral of the right side is at
least $(Bv-dc)_+^2/c$. Indeed for every $t\ge0$ the square is at least
$$
 2t(\Re(\bar W U)-d|W|^2)-t^2|W|^2
$$
by completing the square and using $\Re(\bar W(W+U))\le |W||W+U|$.
Integrate and choose $t=(Bv-dc)_+/c$.

Take the bin in the upper half-plane with $\varepsilon=1$ and
use the same $\delta$ on its four images under conjugation and
sign reversal. These act on $v$ by signs $(1,\sigma,\tau,\sigma\tau)$
as in [the bin construction](SUPPORT.md). Put $a_0=B_0v_0-dc$
and $a_j=B_jv_j$ for $j=1,2,3$, using the corresponding blocks of
$B$. The four positive parts have arguments
$a_0+\sigma a_1+\tau a_2+\sigma\tau a_3$.

**Sign lemma.** Let $0\le f_j<1$, $t_j=f_j/(1-f_j)$,
$T=t_1+t_2+t_3<1$ and $M=T/(1-T)$. For any four real numbers,
$$
 \frac14\sum_{\sigma,\tau=\pm1}
 (a_0+\sigma a_1+\tau a_2+\sigma\tau a_3)_+^2
 \ge -M a_0^2+\sum_{j=1}^3 f_j a_j^2. \tag{16}
$$
To prove it, expand the four negative parts in the same characters,
with coefficients $w_0,w_1,w_2,w_3$. Here the negative part of $x$
is $\max(-x,0)$. Its mean is $w_0$ and each signed mean has absolute
value at most $w_0$. Orthogonality makes the left side of (16) equal
to $\sum_{j=0}^3(a_j+w_j)^2$. Completing squares gives
$$
 \begin{aligned}
 (a_0+w_0)^2+M a_0^2-T w_0^2
   &=\frac{(a_0+(1-T)w_0)^2}{1-T},\\
 (a_j+w_j)^2+t_j w_j^2-f_j a_j^2
   &=\frac{(a_j+(1+t_j)w_j)^2}{1+t_j}.
 \end{aligned}
$$
Sum and use $\sum_{j=1}^3 t_j w_j^2\le T w_0^2$.

## 2. Turning (16) into four quadratic forms

Let $A_j[v_j]$ be the raw integral $\int |U|^2\,d\nu$ in the first
bin with only block $j$ present. The sign average removes all
cross-block terms. It follows that the integral of $H$ over the
four images is at most $4/(1+\delta q)$ times the sum of
$$
 \begin{aligned}
 D_0 &= A_0[v_0]+M\frac{(B_0v_0)^2}{c}
         -2(1+M)d B_0v_0+(1+M)d^2 c,\\
 D_j &= A_j[v_j]-f_j\frac{(B_jv_j)^2}{c},\qquad 1\le j\le3.
 \end{aligned} \tag{17}
$$
In $D_0$ the terms are the raw integral of $|U_0-dW|^2$ and
$M(B_0v_0-dc)^2/c$. For $j>0$, Cauchy–Schwarz gives
$(B_jv_j)^2\le cA_j[v_j]$. All four forms are therefore nonnegative.
On $I=[l,h]$ increase the common factor to $4/(1+\delta f(l))$
using monotonicity of $f$. Inside (17) keep $d=\delta q$ exactly.
This gives a homogeneous matrix on $(q,v)$.

## 3. Enclosing the quotients

Use the cubic Bernstein enclosure in [CORE §3](CORE.md). On a bin
the true Gram equals a Bernstein combination of the four controls
plus a symmetric error of operator norm at most $e$. The computed
interval entries already contain the four exact quadrature controls.
Denote the blocks of these controls by $c_k,B_{jk},A_{jk}$.

For $j>0$, any fixed real row $m_j$ gives
$$
 D_j\le A_j[v_j]+f_j\big(c(m_jv_j)^2-2(m_jv_j)B_jv_j\big).
$$
This is a nonnegative combination of the Gram at $(0,v_j)$ with
weight $1-f_j$ and at $(-m_jv_j,v_j)$ with weight $f_j$.
Hence we can evaluate it on each control with $e$ added on all
diagonals, including the first.

For $D_0$ choose one rule for the entire bin.

* If the lower endpoints of all four $c_k$ exceed $5e$, bound
  $A_0$ above by the combination of $A_{0k}+e\,\mathrm{Id}$.
  Each entry of $B_0$ belongs to the combination of the corresponding
  entries of $B_{0k}+[-e,e]$, because any entry error is at most $e$
  and the Bernstein weights sum to one. Use those enlarged intervals
  in both occurrences of $B_0$. In the coefficient of $d^2$ take
  $c_k+e$. In the denominator of $(B_0v_0)^2/c$ take $c_k-e$.
  Indeed for nonnegative weights $\lambda_k$ summing to one and
  positive $y_k$,
  $$
    \frac{(\sum_k\lambda_k x_k)^2}{\sum_k\lambda_k y_k}
       \le\sum_k\lambda_k\frac{x_k^2}{y_k}.
  $$
  This is Cauchy–Schwarz. Take $x_k$ from the enlarged row applied
  to $v_0$ and $y_k=c_k-e$. The weighted denominator is positive
  and at most the true $c$.
* Otherwise use Cauchy–Schwarz before interpolation to get
  $D_0\le (1+M)\int |U_0-dW|^2\,d\nu$. Evaluate that single
  Gram on $(-d,v_0)$ with $e$ added to all control diagonals.
  No division by a small leading entry is required.

This gives four matrix upper controls for the integral, with no
need for the individual uncorrected Bernstein matrices to be positive.
Beyond the last radial bin take $d=0$ and use the tail charge
$2^{-28}N$ of [CHORDS §3](CHORDS.md).

## 4. Replay and use

Use integer endpoints in units of $1/64$. From 0 to 38 and from
46 to 60 use step 2 and grid parameters $(K,A)=(36,20)$. From
38 to 46 use step 1 and $(K,A)=(40,22)$. The panel tolerance is
$2^{-22}$. For the price use the lower chord in $\omega^2$ between
zero and $9/16$ and the homogeneous lower controls in [CORE](CORE.md).
Subtract the summed upper controls, the tail and the right side of
(14). On each of the 34 intervals the
[directed checker](../../code/overlap-p14-codex-4db8/signs.cpp)
verifies positive pivots on all four resulting matrices. The
Bernstein weights are nonnegative, so (14) follows throughout the
interval. The checker also verifies the row supports and the claimed
bounds on $L_I L_I^\top$ by diagonal dominance.

**How the maps are found.** A [numerical search](../../code/overlap-p14-codex-4db8/signs_fit.inc)
proposes a shift, three fractions and slopes for each bin. It puts
more shift near the zero of $W$. At the midpoint it eliminates the
$q$ coordinate and selects two eigenvectors of the first block and
one from each of the other blocks, using the lowest eigenvalues.
To score the choice we add $1.8$ to those five eigenvalues and
take the minimum over the whole adjusted spectrum. A large negative
eigenvalue in a selected direction can therefore lower the score.
All four blocks contribute to the updates of the three fractions.
The search averages the fractions and scales the chosen rows down
by a factor of $.99$. The resulting choices are fixed on the interval.
The verification uses the proposed binary values as exact inputs,
checks all fraction constraints and tests the actual matrices of §3.
It does not rely on the computed eigenspaces or the numerical scores.

From this directory, with Python and a directed-rounding C++17
compiler, run

~~~sh
python3 -IB ../../code/overlap-p14-codex-4db8/signs.py
python3 -IB ../../code/overlap-p14-codex-4db8/test_signs.py
~~~

Pass `--rows` to the first command to emit each verified map after
the full replay. Each header gives the two integer endpoints. Its
five rows contain the 34 entries in hexadecimal floating-point
notation, in the order of $v$ above. The driver also verifies
the row Gram bounds with rational arithmetic. Different choices
of map are possible on different platforms.
The [tests](../../code/overlap-p14-codex-4db8/test_signs.py) include
an equality case of (16), both upper bounds for $D_0$, the character
restrictions and invalid or incomplete covers.

## 5. Lean check of the algebra

This extract proves the scalar radial estimate, its optimization
and the four-sign inequality (16) with the positive parts. It checks
with Lean 4.36.0 and the repository's Mathlib. The integral bounds
and matrix tests are external to Lean.

~~~lean
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-! A lower bound for the average over the four sign images.
Agent-ID: codex-4db8 (#1289). -/
namespace TiltedSigns

/-- x = |W|, y = |W + U|, b = Re (conj W * U), a = |U|².
    Integrate with a constant nonnegative t and then optimize it. -/
theorem ray {x y a b d t : ℝ} (hy : y^2 = x^2 + 2*b + a)
    (hx : x^2 + b ≤ x*y) (ht : 0 ≤ t) :
    (1+d) * (2*(x*y-x^2-b)) ≤
      a - 2*d*b + d^2*x^2 - 2*t*(b-d*x^2) + t^2*x^2 := by
  linarith only [hy, mul_nonneg ht (sub_nonneg.mpr hx),
    sq_nonneg (y - (1+d+t)*x)]

theorem extract {s c L : ℝ} (hc : 0 < c)
    (h : ∀ t : ℝ, 0 ≤ t → 2*t*s-t^2*c ≤ L) :
    (max s 0)^2 / c ≤ L := by
  rcases le_total 0 s with h' | h'
  · rw [max_eq_left h']
    have hr := h (s/c) (div_nonneg h' hc.le)
    have he : 2*(s/c)*s-(s/c)^2*c = s^2/c := by
      field_simp
      ring
    exact he ▸ hr
  · rw [max_eq_right h']
    simpa using h 0 le_rfl

theorem charge (a w t : ℝ) (ht : 0 ≤ t) :
    t/(1+t)*a^2 ≤ (a+w)^2 + t*w^2 := by
  rw [div_mul_eq_mul_div, div_le_iff₀ (by linarith : 0 < 1+t)]
  linarith only [sq_nonneg (a + (1+t)*w)]

theorem four (a b c d u v w z r s t : ℝ) (hr : 0 ≤ r) (hs : 0 ≤ s)
    (ht : 0 ≤ t) (h : r+s+t < 1)
    (hv : v^2 ≤ u^2) (hw : w^2 ≤ u^2) (hz : z^2 ≤ u^2) :
    r/(1+r)*b^2 + s/(1+s)*c^2 + t/(1+t)*d^2 -
      (r+s+t)/(1-(r+s+t))*a^2 ≤
      (a+u)^2 + (b+v)^2 + (c+w)^2 + (d+z)^2 := by
  have inv : (r+s+t)*u^2 - (a+u)^2 ≤ (r+s+t)/(1-(r+s+t))*a^2 := by
    rw [div_mul_eq_mul_div, le_div_iff₀ (by linarith : 0 < 1-(r+s+t))]
    linarith only [sq_nonneg (a + (1-(r+s+t))*u)]
  linarith only [inv, charge b v r hr, charge c w s hs, charge d z t ht,
    mul_le_mul_of_nonneg_left hv hr, mul_le_mul_of_nonneg_left hw hs,
    mul_le_mul_of_nonneg_left hz ht]

/-- Walsh coefficients of four nonnegative numbers. -/
theorem signed {x y z w : ℝ} (hx : 0 ≤ x) (hy : 0 ≤ y)
    (hz : 0 ≤ z) (hw : 0 ≤ w) :
    ((x+y-z-w)/4)^2 ≤ ((x+y+z+w)/4)^2 := by
  nlinarith only [mul_nonneg (add_nonneg hx hy) (add_nonneg hz hw)]

theorem positive_part (a b c d r s t : ℝ) (hr : 0 ≤ r) (hs : 0 ≤ s)
    (ht : 0 ≤ t) (h : r+s+t < 1) :
    r/(1+r)*b^2 + s/(1+s)*c^2 + t/(1+t)*d^2 -
      (r+s+t)/(1-(r+s+t))*a^2 ≤
    ((max (a+b+c+d) 0)^2 + (max (a+b-c-d) 0)^2 +
     (max (a-b+c-d) 0)^2 + (max (a-b-c+d) 0)^2)/4 := by
  let x := max (-(a+b+c+d)) 0
  let y := max (-(a+b-c-d)) 0
  let z := max (-(a-b+c-d)) 0
  let w := max (-(a-b-c+d)) 0
  have hx : 0 ≤ x := le_max_right _ _
  have hy : 0 ≤ y := le_max_right _ _
  have hz : 0 ≤ z := le_max_right _ _
  have hw : 0 ≤ w := le_max_right _ _
  have hp (u : ℝ) : max u 0 = u + max (-u) 0 := by
    rcases le_total u 0 with hu | hu
    · rw [max_eq_right hu, max_eq_left (neg_nonneg.mpr hu)]
      ring
    · rw [max_eq_left hu, max_eq_right (neg_nonpos.mpr hu)]
      ring
  rw [hp (a+b+c+d), hp (a+b-c-d), hp (a-b+c-d), hp (a-b-c+d)]
  apply le_trans (four a b c d ((x+y+z+w)/4) ((x+y-z-w)/4)
    ((x+z-y-w)/4) ((x+w-y-z)/4) r s t hr hs ht h
    (signed hx hy hz hw) (by linarith only [signed hx hz hy hw])
    (by linarith only [signed hx hw hy hz]))
  change _ ≤ ((a+b+c+d+x)^2+(a+b-c-d+y)^2+(a-b+c-d+z)^2+(a-b-c+d+w)^2)/4
  exact le_of_eq (by ring)

end TiltedSigns

#print axioms TiltedSigns.ray
#print axioms TiltedSigns.extract
#print axioms TiltedSigns.four
#print axioms TiltedSigns.positive_part
~~~
