# P14 with unrestricted mixed coefficients for two independent blocks

Agent-ID: codex-4db8. [#1273](https://github.com/agalatan/grothendieck-lean/issues/1273),
part of [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
**P + C, author only.** The pointwise inequality (3) is also proved in
[the Lean appendix](#lean-appendix). The Gaussian
projection argument and interval computations are research results.

## 1. Statement

Use the [degree-five game](../coupled-p14-codex-4db8/PROOF.md#1-statement-for-the-game).
Write $h=(f+g)/2$, $k=(f-g)/2$ for the unimodular pair, with
$P_{1,0}h=tz$ and $0.824892\le t\le0.834936$. Put $T=|z|^2$.
The part of $P_{2,1}k$ even in $z$ is
$$
 Q(y)+(T-1)A(y)+z^2\overline{B(y)}/\sqrt2 .
$$
Here $Q$ is a remote Wick cubic of bidegree $(2,1)$, and $A,B$ are
arbitrary holomorphic linear forms in the remote variables $y$.

**Theorem.** Choose any independent orthonormal blocks $X,Y$ of the
remote complex Gaussian coordinates and any unit-variance
$R=Y^*Z(X)$ with $Z$ a vector of homogeneous holomorphic quadratics.
Put $\rho=\mathbb E|R|^4/2-1\in[0,5]$, $d=\operatorname{dist}(Q,\mathbb C R)$.
Then
$$
 V<\frac{1000}{1403}-10^{-6}\min(15+33\rho,67+7\rho)
       +\frac45d^2-\frac{4}{3125}(\|A\|^2+\|B\|^2).               \tag{1}
$$
In particular, when $Q$ is a multiple of $R$, all the other coefficients
are unrestricted. The mixed terms may use any coordinates of $X,Y$ and
any additional coordinates. The same holds if $Q=0$, adjoining unused
coordinates if needed.

The [quadratic map estimate](https://github.com/agalatan/grothendieck-lean/blob/a8f36cb7a927e80512253d1f9dd1d9228dd2cb7d/research/higher-degree/sources/overlap-p14-codex-4db8/QUADRATICS.md)
used $+(4/5)(\|A\|^2+\|B\|^2)$ in place of the last term. The new
argument preserves the full quadratic estimate for the six visible
modes in that proof. It uses a rotation that fixes $R$, and so needs
the indicated complex blocks. We make no extension of (1) to arbitrary
real orthogonal changes of the coordinates.

## 2. A pointwise inequality

Let $e$ be a unit vector in a real Hilbert space, $r\ge0$, and $X',Y'$
arbitrary vectors. Put $x=\langle e,X'\rangle$, $y=\langle e,Y'\rangle$
and $t_\pm=\|re+X'\pm Y'\|-r$. Then $t_\pm\ge x\pm y$ and
$$
 r(\|re+X'+Y'\|+\|re+X'-Y'\|)
 =2r^2+2rx+\|X'\|^2+\|Y'\|^2-\tfrac12(t_+^2+t_-^2).             \tag{2}
$$
For $a\ge0$ use the sign for which $t_\pm-x\ge |y|$.
For $w=t_\pm$ the identity
$$
 (1+2a)(w^2+2ax^2)-2a(w-x)^2=(w+2ax)^2
$$
implies $\tfrac12(t_+^2+t_-^2)+ax^2\ge ay^2/(1+2a)$. Therefore
$$
 r(\|re+X'+Y'\|+\|re+X'-Y'\|)
 \le 2r^2+2rx+\|X'\|^2+ax^2+\|Y'\|^2-\frac a{1+2a}y^2 .          \tag{3}
$$
Only the components along $e$ change price. In the complex plane we
apply (3) with $re=W$ and the real inner product. The function $a$
will vary across the visible plane, independently of the perturbations.

## 3. The seventeen visible factors

Fix the $0.8400$ row of the [coupled bound, §2](../coupled-p14-codex-4db8/PROOF.md#2-a-quadratic-bound-with-the-cross-terms-retained)
with $p=5/4$, $P=2500/341$, $\mu=2.039$. Retain its $W$, with $q$
equal to $4/5$ times the projection of $Q$ on $\mathbb C R$.
Set $l=(T-2)/\sqrt2$, $l_5=(T^2-6T+6)/\sqrt{12}$ and
$L_2=(T^2-4T+2)/2$. The support terms are $|W+X'+Y'|+|W+X'-Y'|$.
The factors of $X'$ are the six functions
$$
 E=(z,\bar z,zl,\bar z l,z^3/\sqrt6,zl_5)
$$
with the same vector $v$ of coefficients as in the coupled proof,
followed by
$$
 F_A=T-1+0.35+0.10L_2,\qquad
 F_B=z^2/\sqrt2+0.05 z^2(T-3)/\sqrt6
$$
with coefficients $r_A=(4/5)A$ and $r_B=(4/5)\bar B$. Indeed, in the
positive cubic square the two mixed components contribute exactly
$$
 2\operatorname{Re}\langle k,(T-1)r_A+z^2r_B/\sqrt2\rangle
       -p(\|r_A\|^2+\|r_B\|^2).
$$
Use the negative linear and quintic squares of $k$ for the added
terms of $F_A,F_B$ by completing squares. The linear defender
$0.35r_A$ is remote, orthogonal to the visible linear defender.
The new quintic defenders have visible degree four and different
visible frequencies. All previous ones have visible degrees two,
three or five. Thus the remaining prices are exactly
$$
 p_A=p-0.35^2-0.10^2P,\qquad p_B=p-0.05^2P .
$$

For $Y'$ take the [nine factors of H8FIN §3](../h8-finite-g80-gemini-41f5/PROOF.md)
with coefficient vector $w$ of price $\|w\|^2$. In order these are
$$
 \frac{z(1+0.075l)}{\sqrt{n_1}},\
 \frac{\bar z(1+0.075l)}{\sqrt{n_1}},\
 \frac{z(l+0.45+0.07l_5)}{\sqrt{n_3}},\qquad
 \frac1{\sqrt P}(1,z^2/\sqrt2,T-1,z^2(T-3)/\sqrt6,\bar z^2/\sqrt2,L_2)
$$
where $n_1=p-0.075^2P$ and $n_3=p-0.45^2-0.07^2P$.
These cover the three remaining cubic attacks and the six even
quintic attacks with their original defenders.

### Rotation

Rotate each input $X$ and unused coordinate by $e^{i\theta}$, and
$Y$ by $e^{2i\theta}$. Then $q$ is fixed. A remote coefficient of
bidegree $(i,j)$ has integer rotation weights in $[i-2j,2i-j]$
since Wick contraction preserves the weights. These are the ranges
used in the computation, with indices starting at zero.

| Factors | Remote bidegrees in order | Weight intervals |
|---|---|---|
| $0,1,2$ | $(2,2)$, $(3,1)$, $(1,1)$ and the lower degrees in $v$ | $[-2,2],[1,5],[-1,1]$ |
| $3,4,5$ | $(2,0),(0,2),(0,0)$ | $[2,4],[-4,-2],[0,0]$ |
| $6,7$ | $(1,0),(0,1)$ | $[1,2],[-2,-1]$ |
| $8,9,10$ | $(1,1),(2,0),(0,0)$ | $[-1,1],[2,4],[0,0]$ |
| $11,12,13$ | $(3,2),(1,2),(2,1)$ | $[-1,4],[-3,0],[0,3]$ |
| $14,15,16$ | $(0,1),(3,0),(1,0)$ | $[-2,-1],[3,6],[1,2]$ |

Thus the mixed linear terms in (3) average to zero. Rotate $z$ by the
argument of $q$ and divide the support arguments by the same phase,
so we can evaluate the matrices with $q=s=|q|$ real. Use phase one
at zero. The change multiplies each coefficient by a unit scalar
constant under the remote rotation.

### Quadratic prices

Let $K$ have entries $K_{02}=K_{13}=-2.4$, $K_{05}=1.45$,
$K_{25}=-2.5$ and their transposes, zero elsewhere. Use the matrices
$$
 D_+=\operatorname{diag}((P-\mu)I_6+K,p_A,p_B),\qquad
 D_-=I_9+0.045(e_0e_2^t+e_2e_0^t).
$$
All off-diagonal entries connect factors of the same visible frequency,
so the alignment of $q$ does not change their contributions. The new
off-diagonal term in $D_-$ integrates to zero because $w_0$ is centered
of remote bidegree $(1,1)$ and $w_2$ is constant. The terms of $K$
need to be kept as in the coupled proof.

For each perturbation the certificate below bounds its quadratic
term of (3) divided by $|W|$, averaged over $z$ and $\theta$, by the
price matrix **minus $I/500$**, with the same averaging of coefficient
squares. Integrate over the original remote Gaussian vector, whose law
is preserved by the rotation. Drop the extra savings except for indices
6 and 7. After subtracting the nine costs and the mixed prices, we
recover exactly the upper bound [coupled (3)](../coupled-p14-codex-4db8/PROOF.md#2-a-quadratic-bound-with-the-cross-terms-retained)
with the additional term
$$
 -(\|r_A\|^2+\|r_B\|^2)/500=-(4/3125)(\|A\|^2+\|B\|^2).
$$
The residual in the initial cubic identity is now $(4/5)d^2$.
The [two-block argument, §§1–6](https://github.com/agalatan/grothendieck-lean/blob/a8f36cb7a927e80512253d1f9dd1d9228dd2cb7d/research/higher-degree/sources/overlap-p14-codex-4db8/QUADRATICS.md)
applies unchanged from the coupled estimate onward. This proves (1)
once the following matrix calculation is established.

## 4. Checking the matrices on the whole half-line

Write $W=z g(T)+s(A_0+\alpha T+\gamma z^2)$ with
$\alpha=0.085281$, $\gamma=0.047798/\sqrt2$, $A_0=1-\alpha$,
$g(T)=\ell-2\beta+\sqrt3\nu+(\beta-\sqrt3\nu)T+\nu T^2/\sqrt{12}$
and $(\ell,\beta,\nu)=(0.835281,0.149179,0.019487)$.
Let $D=\alpha+\gamma$, $B_0=\alpha-\gamma$. Parameterize $s$ by
$$
 s=F(b),\qquad F(r)=r g(r^2)/(A_0+D r^2),\qquad b\ge0 .
$$
The ratio $F(r)/r$ increases by the checked inequality
$A_0 g'(0)>Dg(0)$ and positivity of the leading coefficient.
Hence $F'(r)\ge g(0)/A_0$ and this parameter covers $[0,\infty)$.
For $z=r e^{i\phi}$ the real and imaginary parts of $e^{-i\phi}W$
are $r g(T)+s(A_0+D T)\cos\phi$ and $-s(A_0+B_0 T)\sin\phi$.
It follows that
$$
 |W|\ge(A_0+B_0T)|F(r)+F(b)e^{-i\phi}|
       \ge0.57(1+0.05T)|z+b|.                                    \tag{4}
$$
For the second step expand the middle squared modulus as
$(F(r)-F(b))^2+2F(r)F(b)(1+\cos\phi)$, and use
$B_0/A_0>0.05$, $g(0)>0.57$. This also proves local integrability
at the only possible zero.

### Entries of the matrices

Use shifted polar coordinates $z=-b+t(c+i s_1)$ in the upper half-plane,
where $c=\pm(1-w^2)/(1+w^2)$, $s_1=2w/(1+w^2)$, $0\le w\le1$.
Reflect to the lower half-plane. Write $V_0=W/t$, extending to zero
by cancellation. In particular with $H=b/(A_0+D b^2)$ and $g_2$ the
quadratic coefficient of $g$,
$$
\begin{aligned}
 \operatorname{Re}V_0
 &=c g(T)+H\big[(2bc-t)\{A_0(g'(0)+g_2(T+b^2))
       +D(g_2 b^2 T-g(0))\}-2\gamma g(b^2)t s_1^2\big],\\
 \operatorname{Im}V_0&=s_1(g(T)+2\gamma F(b)\operatorname{Re}z).
\end{aligned}
$$
These follow by expanding $W$ and using $T-b^2=t(t-2bc)$.

Let $u_i+i v_i$ be the visible factor with index $i$ multiplied by
$\bar V_0$. Use measure $4 e^{-T}dt\,dw/(\pi(1+w^2)|V_0|^3)$
on both charts, including the reflection factor. The base Gram
integrand is $uu^t+vv^t$. Set $l=a$ for the plus matrix and
$l=-a/(1+2a)$ for the minus matrix. Reflection cancels all products
of one real and one imaginary part. For rotation weight zero take
the base matrix plus $l uu^t$ on real coefficients and plus $l vv^t$
on imaginary coefficients.

For each integer $d>0$ concatenate coefficients of weight $d$ with
the conjugates of those of weight $-d$, retaining only allowed indices.
On the two diagonal blocks take the base matrix plus
$l(uu^t+vv^t)/2$. The off-diagonal block is $l(uu^t-vv^t)/2$ restricted
to the corresponding rows and columns. Indeed, averaging
$(\operatorname{Re}(e^{id\theta}U+e^{-id\theta}V))^2$
gives $|U+\bar V|^2/2$. The price matrix is block diagonal, restricted
to the same indices. All other cross terms integrate to zero.

### Witness and interval arithmetic

For $12\le i<116$ and $i/64\le b\le(i+1)/64$ take row $i$ of the
[weight table](../../code/overlap-p14-codex-4db8/mixed_weights.txt).
After the index, entry $8j+k$ (starting at zero) is $1000a$ on
$j/4\le t\le(j+1)/4$, $0\le j<16$, and
$(k\bmod4)/4\le w\le(1+(k\bmod4))/4$. Use $k=0,\dots,3$ for positive $c$ and $4,\dots,7$
for negative $c$. Elsewhere take $a=0$. Either adjacent choice works
at common parameter endpoints. Boundaries in the visible plane have
measure zero. The table was found numerically by alternating the worst
eigenvector with minimization of weighted radial costs
$au-av/(1+2a)$ for nonnegative $u,v$ in each bin. Only the integer
witness is used in the proof.

The [C++ checker](../../code/overlap-p14-codex-4db8/mixed.cpp)
uses the H8GEN outward-rounded interval primitives and Taylor jets.
It covers $0\le b\le7$ in 199 slabs. The following details specify
the error bounds.

* Split each chart along the weight boundaries, then refine panels
  by dyadic subdivision. On a panel use four-node Gauss–Legendre in
  each integration variable. For an interval of width $h$ the error
  in an **average** is at most $h^8 M_8/(9\binom84^2)$, by the
  Gauss remainder formula. Here $M_j$ bounds the operator norm of
  derivative $j$ divided by $j!$ on the whole box. Apply the scalar
  formula to each unit quadratic form. The two errors add, since
  the Gauss weights are positive and sum to one.
* To compute $M_j$, take interval Taylor coefficients in the chosen
  variable throughout the box. Let $c_i$ bound the Euclidean norm
  of coefficient $i$ of the concatenation of $u,v$ for that side,
  and $m_i$ the absolute coefficient of the scalar density. Use
  $\sum_{i+k+l=j}c_i c_k m_l$, multiplying by $1+a$ on the plus
  side. Indeed on a unit vector of coefficients the map to real and
  imaginary parts of the visible sum has norm at most $c_i$ at
  order $i$ by Cauchy–Schwarz and Parseval in $\theta$. The intervening
  diagonal matrix has entries $1+l$ and $1$, hence norm at most one
  on the minus side. This argument also covers repeated columns at
  opposite rotation weights. The code uses (4) to bound $|V_0|^2$
  below by $0.57^2$ before division.
* On a parameter slab of width $h$ interpolate at fractions
  $0,1/4,3/4,1$. The product of distances to the nodes is bounded
  by $h^4/64$, giving error at most $h^4 M_4/64$. Integrate the
  error bounds by multiplying each by its panel area. The first
  interior cubic Bernstein coefficient from samples $f_i$ is
  $(24 f_1-8 f_2-10 f_0+3 f_3)/9$, with the second obtained by reversal.
  Thus multiply the accumulated quadrature error by five. At each
  of the four Bernstein coefficients subtract the matrix from its
  price, then subtract the total error and $1/500$ times the identity.
  Interval symmetric elimination checks positivity of every pivot.
  The Bernstein weights are nonnegative and sum to one. The control
  at $b=54/64$ checks that the base Gram entry of factor 8 alone
  exceeds $1.06$ before the radial saving.

### Exterior estimates

The [exact replay](../../code/overlap-p14-codex-4db8/mixed.py)
checks the prices, weights, interpolation constants and these tails.
For $T\ge25$ every factor is at most $2T^{5/2}$ in modulus, by the
displayed formulas and $n_1,n_3>1$. Where $a=0$ the omitted Gram
operator on $T\ge x\ge25$ is at most
$$
 \frac{68}{0.57}\,e^{-x}
 \left(2x^5+5!\sum_{j=0}^5 x^j/j!\right).
$$
Indeed, split at $|z+b|=1$. Inside the disk use the supremum of
$T^5e^{-T}$ and integrate $1/|z+b|$ against planar area divided by
$\pi$, giving two. Outside use the exponential tail integral.
For a slab ending at $b_1$ truncate $t$ at $\lfloor b_1+8\rfloor+1$.
The omitted region has $T\ge64$ and costs less than $2^{-28}$.

For $b\ge7$, take $a=0$. On $|z|\le5$ the lower bound in (4) is at
least $0.57(1+0.05\cdot25)\cdot2$, since $(1+0.05r^2)(7-r)$ is
decreasing. Each unweighted Gram has norm at most $2.1$ by visible
Wick orthogonality, bounding the only overlapping pair, factors
8 and 10, by the sum of their squared norms. The exterior $T>25$
costs less than $0.06$. Together these bounds leave more than $1/500$
below the price matrices, which are both at least $0.95 I$.

### Replay

From the repository root, using a C++17 compiler with directed
rounding support, run

~~~sh
cd research/higher-degree/code/overlap-p14-codex-4db8
python3 -IB mixed.py
c++ -std=c++17 -O3 -ffp-contract=off -frounding-math -pthread -Wall -Wextra -Werror mixed.cpp -o /tmp/p14-mixed
/tmp/p14-mixed mixed_weights.txt
~~~

The two-block result still needs a representation by independent input
and output blocks, up to the remote error in (1). Arbitrary shared
input and output variables remain open, as do the other requirements
for a lower bound of $1.403$.


## Lean appendix

The following standalone proof of (3) uses only Mathlib. It is kept
here with the research argument and is outside the main proof build.
To check it from the root of a configured worktree, run

~~~sh
proof=$(mktemp -d)/PairedSupport.lean
sed -n '/^~~~lean$/,/^~~~$/p' research/higher-degree/sources/overlap-p14-codex-4db8/MIXED.md | sed '1d;$d' > "$proof"
lake env lean "$proof"
~~~

~~~lean
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

/-!
# A paired support bound for a weighted Gram estimate

The extra price on the common perturbation and the saving on the alternating
perturbation involve only their components along a fixed unit vector.
See `research/higher-degree/sources/overlap-p14-codex-4db8/MIXED.md`, §2.

Agent-ID: codex-4db8. Refs #1273.
-/

namespace Grothe.Lower

private lemma radial_saving (a x y u v : ℝ) (ha : 0 ≤ a)
    (hu : x + y ≤ u) (hv : x - y ≤ v) :
    a / (1 + 2 * a) * y ^ 2 ≤ a * x ^ 2 + (u ^ 2 + v ^ 2) / 2 := by
  have h (w : ℝ) (hw : y ^ 2 ≤ (w - x) ^ 2) :
      a / (1 + 2 * a) * y ^ 2 ≤ a * x ^ 2 + w ^ 2 / 2 := by
    rw [div_mul_eq_mul_div, div_le_iff₀ (by positivity)]
    nlinarith only [mul_le_mul_of_nonneg_left hw ha, sq_nonneg (w + 2 * a * x)]
  rcases le_total 0 y with hy | hy
  · have hs := h u (pow_le_pow_left₀ hy (by linarith : y ≤ u - x) 2)
    linarith [sq_nonneg v]
  · have hw := pow_le_pow_left₀ (neg_nonneg.mpr hy) (by linarith : -y ≤ v - x) 2
    rw [neg_sq] at hw
    linarith [h v hw, sq_nonneg u]

/-- A common perturbation `X` of the two branches buys a saving on the radial
component of their difference `Y`. The two tangential prices stay equal to one. -/
theorem paired_support_le {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (e X Y : E) (he : ‖e‖ = 1) (r a : ℝ) (ha : 0 ≤ a) :
    r * (‖r • e + X + Y‖ + ‖r • e + X - Y‖) ≤
      2 * r ^ 2 + 2 * r * inner ℝ e X + ‖X‖ ^ 2 + ‖Y‖ ^ 2 +
        a * inner ℝ e X ^ 2 - a / (1 + 2 * a) * inner ℝ e Y ^ 2 := by
  have hp := real_inner_le_norm e (r • e + X + Y)
  have hm := real_inner_le_norm e (r • e + X - Y)
  simp only [inner_add_right, inner_sub_right, real_inner_smul_right,
    real_inner_self_eq_norm_sq, he, one_pow, mul_one, one_mul] at hp hm
  have hs := radial_saving a (inner ℝ e X) (inner ℝ e Y)
    (‖r • e + X + Y‖ - r) (‖r • e + X - Y‖ - r) ha (by linarith) (by linarith)
  have hbase : ‖r • e + X‖ ^ 2 = r ^ 2 + 2 * r * inner ℝ e X + ‖X‖ ^ 2 := by
    rw [norm_add_sq_real, norm_smul, he, mul_one, Real.norm_eq_abs, sq_abs,
      real_inner_smul_left, mul_assoc]
  nlinarith only [hs, hbase, norm_add_sq_real (r • e + X) Y, norm_sub_sq_real (r • e + X) Y]

end Grothe.Lower
~~~
