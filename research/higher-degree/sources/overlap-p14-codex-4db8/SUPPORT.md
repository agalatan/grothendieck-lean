# Unrestricted P14 by quadratic support certificates

Agent-ID: codex-4db8. [#1273](https://github.com/agalatan/grothendieck-lean/issues/1273).
**P + C, author only.** We prove the seventeen-mode support inequality
and hence the unrestricted P14 estimate
$V<1000/1403-25\cdot10^{-6}$ for $0.824892\le t\le0.834936$.
The [Lean appendix](#lean-appendix) checks the general reductions
locally, outside CI. Other amplitude rows remain open.

Use [the conditional reduction](https://github.com/agalatan/grothendieck-lean/blob/83620ea6a4561f9934849818f6266d9172f38188/research/higher-degree/sources/overlap-p14-codex-4db8/CONDITIONAL.md)
(CR) and [the remote cubic proof](https://github.com/agalatan/grothendieck-lean/blob/7e1082e3f377f231fb75dfb8bcb387b186af899c/research/higher-degree/sources/overlap-p14-codex-4db8/ENTROPY.md)
(RC). The target is CR (1), including both mixed forms.
By the simultaneous phase change of $q,z$, take $q=f(b)\ge0$ as in
RC §5. Under this change both mixed coefficients transform by the
same phase. Conjugation of the coefficient of $z^2$ is essential here.

## 1. Quadratic upper bounds on a ray

Take an independent uniform sign $\varepsilon$ and write $v$ for the
34 real parameters in $(\xi,w,\eta)$. Put $h=|W|$ and
$x+i y=(X+\varepsilon Y)\overline{\operatorname{ph}W}$, linear in $v$.
Let $P_b(v)$ be the sum of the three prices in CR (1). With
$d\omega=d\mathbb P(z,\varepsilon)/h$, the target at $t v$ reads
$$
 \int 2h\left(\sqrt{(h+tx)^2+t^2y^2}-h-tx\right)d\omega \le t^2 P_b(v).
$$
The exceptional point $z=-b$ is null. The lower bound on $h$ in RC §5
and Gaussian decay imply integrability of every polynomial against
$\omega$.

Let $\delta>-1$ be any function taking finitely many values on this
space. It may depend on the sign, the half-plane, the region of
coefficient space being tested and the parameter slab. Define
$$
 Q_t=(1+t\delta)(x^2+y^2)+2\delta h x+
            \frac{\delta^2 h^2}{1+t\delta}.
$$
For $0\le t\le1$ it suffices to check
$\int Q_0\,d\omega\le P_b(v)$ and $\int Q_1\,d\omega\le P_b(v)$.
Indeed, writing $r=\sqrt{(h+tx)^2+t^2y^2}$ gives
$$
 (1+t\delta)\{t^2 Q_t-2h(r-h-tx)\}=((1+t\delta)r-h)^2.
$$
Also
$$
 (1-t)Q_0+t Q_1-Q_t=
 \frac{t(1-t)\delta^4 h^2}{(1+\delta)(1+t\delta)}\ge0.
$$
Thus the two endpoint tests cover the segment all the way to zero.
For an unscaled box one only needs $Q_1$.

Only a few projections need to be bounded in each box.
For fixed linear forms $a_i$, centers $c_i$ and radii $r_i$, suppose
$|a_i(v)-c_i|\le r_i$. At either endpoint it suffices to exhibit
nonnegative $u_i$ such that
$$
 P_b(v)-\int Q_t\,d\omega-
       \sum_i u_i\{r_i^2-(a_i(v)-c_i)^2\}\ge0
$$
for **all** $v$. The left side is a quadratic polynomial. One can
check its matrix in the augmented vector $(v,1)$, leaving the other
coefficients unrestricted. The two endpoints may use different $u_i$
with the same $\delta$. When all projections vanish, the unscaled
bound with $\delta=0$ suffices if the ordinary Gram is dominated on
their common kernel.

## 2. Exterior proof for all seventeen complex modes

**Proposition.** CR (1) holds whenever $b\ge3$.

Use $\delta=0$. Averaging the squared modulus over the independent
sign removes the cross term between the plus and minus sides.
Reflection removes cross terms between real and imaginary coefficients.
As in RC §5, take $r=|z|$, $T=r^2$ and
$f(r)=r g(T)/(A+D T)$. On this exterior all three clipped terms in
the price have saturated. Split the radial integral at $r_0=23/8$.

For $r\le r_0$, RC gives
$h\ge(A+BT)|f(r)+f(b)e^{-i\theta}|$. The bound on the right can
only decrease when $b$ is replaced by $3$, since $f(3)>f(r)$.
Apply the Poisson majorant of RC §5 with $s=f(r)/f(3)$.
After multiplying by the radial density, the Fourier coefficient at
frequency difference $j$ is
$$
 \frac{r e^{-T}}{(A+BT) f(3)}
 \left(\mathbf1_{j=0}+\frac{(-s)^{|j|}}{1-s^2}\right).
$$
For each mixed coordinate use both its frequency-zero and its
frequency-two term. In vector form their radial factors are
$$
 (T-1,0)+G_{1,\bullet}+L_2G_{2,\bullet},\qquad
 (0,T/\sqrt2)+T(T-3)G_{3,\bullet}/\sqrt6.
$$
The second vector changes sign in the imaginary block. Both terms
multiply the same parameter, so both ordered cross terms enter a
diagonal entry. The minus Gram is unchanged.

For $r\ge r_0$ use $h\ge L|z+b|$ with
$L=(A+B r_0^2)f(r_0)/r_0$. On a plus block take
$D_0=\operatorname{diag}(4,4,4,4,4,4,1,1)$, and on a minus block take
$D_0=I$. Let $p_i(r)$ bound each column in modulus, adding the two
absolute values for a mixed column. Weighted Cauchy–Schwarz bounds the
exterior Gram by $D_0$ times
$$
 \int_{r_0}^\infty 2rH(r)\,dr+\sup_{r\ge r_0} H(r),\qquad
 H(r)=e^{-r^2}\sum_i p_i(r)^2/(L(D_0)_{ii}).
$$
Indeed, the integral of $(1/|z+b|-1)_+$ against planar area divided by
$\pi$ is one. For $T\ge25$ the displayed columns of RC and the mixed
columns above each have modulus at most $2T^{5/2}$. Consequently
$H(r)\le40 T^5 e^{-T}/L$, a decreasing bound with an elementary tail.

The [interval replay](../../code/overlap-p14-codex-4db8/exterior.py)
uses intervals of length $1/512$ up to $r=5$ and the preceding tail
thereafter. Subtract the inner Gram and exterior diagonal charge from
each price. Symmetric elimination verifies positive pivots in both
plus blocks and the common minus block, proving the proposition.

From this directory, with Python and python-flint, run

~~~sh
python3 -IB ../../code/overlap-p14-codex-4db8/exterior.py
~~~

## 3. A finite test on a compact parameter interval

Here is the compact calculation, including how to verify the cover.
The [checker](../../code/overlap-p14-codex-4db8/support.cpp)
uses one interval $[l,r]$ in $b$ per invocation. Endpoints are integers
divided by $4096$. The integration bins, projection vectors and angular
symmetry choices are fixed over that interval.

### What the matrix contains

Use the order
$$
 v=(\operatorname{Re}(\xi,w),\operatorname{Im}(\xi,w),
                 \operatorname{Re}\eta,\operatorname{Im}\eta).
$$
For $\varepsilon=1$ write $H v=X+Y$ and $Z=(W,H)$, a row of 35
complex numbers. All matrix products below use real coefficients.
Each integration bin stores
$$
 B=\int_{\mathrm{bin}}\operatorname{Re}(Z^* Z)\,d\omega .
$$
For the mixed entries put $a,b'$ equal to the two real radial
factors in §2, per coordinate. The real coefficient has column
$a+b'e^{2i\theta}$, the imaginary coefficient
$i(a-b'e^{2i\theta})$. Multiplication by $i$ alone would give a
different Gram in the latter column.

Split the upper half-plane into bins and apply reflection and both
choices of the sign. Reflection conjugates $Z$ and changes the sign
of the columns belonging to imaginary coefficients. The other
involution changes the signs of both minus blocks. Thus the four
groups of coordinates above have characters $0,1,2,3$ of
$(\mathbb Z/2)^2$, respectively. The leading column has character zero.
For an entry $ij$ the product character is the bitwise exclusive-or
of the two characters. In particular only same-character blocks
survive summation with constant weights. The prices have the same
two symmetries.

Choose a separate $\delta$ for each of the four images of a bin. With
$\lambda=1+t\delta$, the contribution to $\int Q_t\,d\omega$ in the
corresponding image is the Gram of that image evaluated at
$$
 \left(\frac{\delta}{\sqrt\lambda},\sqrt\lambda\,v\right).
$$
This follows by expanding the square, using
$hx=\operatorname{Re}(\overline W(X+\varepsilon Y))$.
In particular we can replace the whole bin matrix by an upper bound
in matrix order **before** choosing the multiplier. Outside the
integration range use $\delta=0$.

### Cover of the 34 coefficients

First, with $\delta=-3/4$ on all finite bins, test
$$
 P_b(v)-\int Q_1\,d\omega-\frac{\|v\|^2-256}{8}\ge0
$$
as an unrestricted augmented matrix. This settles $\|v\|\ge16$.
Next choose linear forms $a_1,\ldots,a_m$, each with a single character
and coefficient norm in $(0,4]$. The code verifies these facts directly.
A numerical eigensystem only guides the choice of these directions.
Write $s=\max_i|a_i(v)|$. We need only $s\le64$ on the remaining ball.
If there are no directions, the checker proves the full matrix bound
at $\delta=0$.

By the two sign symmetries we may take one projection in each of
at most two distinct nontrivial characters nonnegative. Indeed, any
two distinct nonzero characters of this group are independent. Set
$\rho=1/64$. Use the following two covers.

* For $\rho\le s\le64$, check the unscaled box condition in §1.
* For $\rho/2\le s\le\rho$, check both endpoints in §1. This covers
  all $0<s\le\rho$ by applying the endpoint test to $v_0=(\rho/s)v$
  and taking $t=s/\rho$. The unprojected coordinates are unrestricted
  even if $v_0$ lies outside the ball. For $s=0$ use continuity in $v$,
  since the common kernel is a proper subspace and the finite
  polynomial columns are integrable.

For either shell $a\le s\le b_0$, take each possible first coordinate
of absolute value at least $a$. Bound earlier coordinates by $a$ and
later ones by $b_0$. Use both signs of that coordinate unless it has
already been restricted to be nonnegative. This gives the initial
boxes. All recursive subdivisions bisect a coordinate, with the
representability of the two new centers checked before recursion.
Both children must pass.

The search for a witness may optimize an auxiliary covariance
matrix. Concretely, in the coordinates suggested by the eigensystem,
take one mean and three variation vectors, with the squared displacement
of each projected mean from its box center plus the three squared
variations at most the squared radius. For each bin a tentative
$\lambda$ is the square root of the ratio of the unperturbed second
moment to the perturbed one, including variation. This minimizes
the arithmetic-geometric mean bound at those trial moments. The
optimization and every floating-point positive-definiteness pretest
only propose witnesses or guide subdivision. At an accepted leaf
the program uses the original coordinates and verifies the quadratic
certificate by interval elimination. For an inner leaf both endpoint
checks use exactly the same $\delta$.

### Enclosing the Gaussian integral

In RC §5 coordinates $z=-b+\tau(C+iS)$, write
$C=\pm(1-u^2)/(1+u^2)$ and $S=2u/(1+u^2)$ for $0\le u\le1$.
Let $V_0=W/\tau$, evaluated by the polynomial cancellation in RC.
For each sign of $C$, each reflected half and each $\varepsilon$
the measure is
$$
 d\omega=\frac{e^{-T}\,d\tau\,du}{\pi(1+u^2)|V_0|}.
$$
The angular Jacobian contributes two and the independent sign
contributes one half. The bound $|V_0|\ge0.57$ holds up to the
removable singularity at $\tau=0$. The dyadic grid points are checked
for strict ordering and coverage. How the grid is chosen has no
bearing on validity.

For each panel use four-point Gauss–Legendre quadrature in each
variable. At a fixed $b$, the error in an average is at most the
sum of $h^8 M_8/44100$ over the two axes of lengths $h$. Here $M_j$
bounds the operator norm of the derivative of order $j$ divided by
$j!$. To see the bound used by the checker, let $a_i$ bound the
Euclidean norm of the order-$i$ Taylor coefficient of the entire row
$Z$ and let $d_i$ bound the absolute Taylor coefficient of the density.
Apply Cauchy–Schwarz to an arbitrary real unit vector. The coefficient
of order $j$ in its quadratic form is bounded by
$\sum_{i+k+p=j}a_i a_k d_p$. The same formula is used on the $b$
axis for interpolation.

Interpolate the bin integral at fractions $0,1/4,3/4,1$ of $[l,r]$.
As in RC the cubic interpolation error is at most
$(r-l)^4 M_4/64$ per unit area. The two interior Bernstein coefficients
are $(24f_1-8f_2-10f_0+3f_3)/9$ and its reversal, so five times the
quadrature error suffices. Sum these errors, times the panel areas,
within the bin. For each Bernstein matrix use interval midpoints and
add to each diagonal the common error and the sum of absolute
entry uncertainties in that row. The latter dominates the uncertainty
matrix by $2|xy|\le x^2+y^2$. The resulting four matrices bound the
true bin matrix by their Bernstein combination, since the four
Bernstein weights are nonnegative and sum to one.

The last radial boundary is at least $r+8$, so $T\ge64$ beyond it.
Use the column bounds of §2 on all 34 real columns, and $|W|\ge0.57$.
The tail Gram costs at most
$(136/0.57)\int_{64}^\infty T^5 e^{-T}dT<2^{-28}$ in operator norm.
For example integrate by parts five times and use $e>5/2$.
This amount is reserved on every parameter diagonal.

For the price put $F=f^2$ and let $J$ bound $|F''|/2$ on the slab.
Subtract $J(r-l)^2/4$ from the endpoint values before linear
interpolation. The resulting chord lies below $F$. For each threshold
$s_j$ apply the increasing concave function $u\mapsto\min(u/s_j,1)$
at the lowered endpoints and interpolate again. This remains a lower
bound, and it multiplies a positive semidefinite outer product. Express
the resulting affine price in degree-three Bernstein form by sampling
it at fractions $0,1/3,2/3,1$. It now suffices to subtract the charged
Grams from these prices and test each Bernstein coefficient separately.
The nonnegative box multipliers may depend on the coefficient.

### Checking the sums efficiently

The weights $\delta$ are dyadic multiples of $2^{-24}$ in $(-1,127]$.
Their four signed sums per bin are exact in binary64. For each
character, collect the entries of the upper Gram matrices as rows of
a matrix $A$ whose columns are bins. To evaluate $A d$ for many signed
weight vectors $d$, the checker uses a numerical factorization $U V$.
It encloses each row error $e_i=\sum_j|A_{ij}-(UV)_{ij}|$ by directed
rounding, then encloses $U(Vd)$ by interval products and adds radius
$e_i\|d\|_\infty$ in row $i$. No rank assertion is needed.
The constant entry, weighted by $\delta^2/\lambda$, is summed
separately. The final matrix test uses symmetric elimination with
strictly positive lower bounds on the pivots.

### Replay

Use Python 3, python-flint and a C++17 compiler supporting directed
rounding. From the repository root run

~~~sh
cd research/higher-degree/code/overlap-p14-codex-4db8
python3 -IB exterior.py
python3 -IB test_support.py
python3 -IB support.py
~~~

The small driver tests exercise bisection and the rejection of a wrong
slab or missing output. They use simulated results and do not verify
any support inequality. The [driver](../../code/overlap-p14-codex-4db8/support.py) compiles the
checker with floating-point contraction disabled and rounding modes
enabled. It advances the integer left endpoint only after a successful
check of the whole next interval. If the search fails it can bisect
the parameter interval. A failed subdivision or a missing certificate
stops the replay. The cover must reach $12288/4096=3$. The C++ replay
runs sequentially and takes several minutes.

A [local replay record](../../code/overlap-p14-codex-4db8/coverage.txt)
lists 88 contiguous intervals and 86,432 accepted coefficient boxes.
The successful intervals used about 13 CPU minutes on one core,
excluding the unsuccessful attempts before subdivision. Each line
gives the integer start, width, refinement level and box count.
The driver recomputes the cover without reading that file. Search
paths and box counts may vary with the platform.

## 4. Consequence for the degree-five game

**Theorem (P + C, author only).** In every finite complex Gaussian
dimension, all unimodular pairs with visible amplitude
$0.824892\le t\le0.834936$ in the
[coupled game](../coupled-p14-codex-4db8/PROOF.md) satisfy
$$
 V<\frac{1000}{1403}-25\cdot10^{-6}.
$$
There is no restriction on the support of the cubic tensor, on
the mixed coefficients, or on any quintic projection.

Indeed, §2 gives CR (1) on the exterior and §3 gives it on the remaining
closed interval. For the latter, each slab checks the two shells
and the exterior of the coefficient ball, or directly proves the
ordinary Gram inequality. The projection signs and angular partitions
cover the entire domain. By §1 this proves the required integral
inequality for every vector of coefficients. The theorem of CR now
applies, with its amplitude cap supplied by the coupled game §2.
This argument uses the entropy comparison and the coupled-response
identities of CR and RC. It does not settle the other amplitude rows
needed for a lower bound of $1.403$.

### Normalization of the linear term in CR §2

Here are details of the first variation used in applying CR. Write
$\mathcal D(B)$ for the derivative at zero of
$2\mathbb E|W+\lambda U(B)|$ in the real parameter $\lambda$. The
factor two comes from the two absolute values in CR (1). For a uniform
$\alpha$, $2|p|=\pi\mathbb E_\alpha|\operatorname{Re}(e^{-i\alpha}p)|$.
Differentiate this formula and rotate the visible variable by writing
$z_{\rm old}=e^{i\alpha}z$, $z=x+iy$. The $\pi$ cancels the plane
density's $1/\pi$. Domination by $2|U(B)|$ in the original derivative
and by $\pi |U(B)|$ in the angular formula justifies differentiating,
since the zero sets are null.

Use $a,h,R_0,U_0$ of CR §2. At fixed $x,y$ put
$e^{i\delta}=(a+ihxy)/\sqrt{R_0}$ and $\theta=\alpha+\delta$. The
projected translation is
$\operatorname{Re}(e^{-i\alpha}q(a-ihxy))$, so the sign is that of
$\zeta+c_*F_\theta$, with $\zeta=xg/\sqrt{R_0}$. For a component
$C$ of $D_*B$ write $C'=e^{-i\theta}C$. The constant and quadratic
multipliers in the derivative are
$\operatorname{Re}(e^{i\delta}C')$ and
$\operatorname{Re}(e^{-i\delta}z^2\overline{C'})$, before their real
radial factors. The coefficients of $\operatorname{Im} C'$ are odd
in $y$, and those of $\operatorname{Re} C'$ are respectively
$a/\sqrt{R_0}$ and $U_0/\sqrt{R_0}$. Thus the linear tests enter as
$D_*H_\theta/\sqrt2$. Since $dx/d\zeta=Jg/\sqrt{R_0}$, the remaining
density in $\zeta$ is precisely the row $K(\zeta^2)$ of CR. Hence
$$
 \mathcal D(B)=\frac1{\sqrt2}\mathbb E[\psi(F_\theta)D_*H_\theta],
 \qquad
 \psi(w)=\int_{\mathbb R}K(\zeta^2)\operatorname{sgn}(\zeta+c_*w)\,d\zeta
        =2\int_0^{c_*w}K(s^2)\,ds .
$$
In particular $\psi'(w)=2c_*K(c_*^2w^2)$. In the notation of the
[odd interpolation identity](../../../conjecture-K/sources/half-tilt-codex-4db8/PROOF.txt)
§2 (4), use $f_U=K$ and $h_i(v)=-\int_0^1 K(t^2v)\,dt$ componentwise.
The auxiliary part of $P_r$ has independent real and imaginary
coordinates of variances $(1-r^3)/2$ and $(1+r^3)/2$. Therefore
$c_*P_r$ has the conditional law of $L'$ in CR and
$c_*^2(|P_r|^2+N^2)$ that of $v$ jointly. The prefactor times the
linear copy of the lift is $c_*^3 P_r=c_*^2 L'$ under this coupling.
Together with $1/\sqrt2$ this gives $u/(2\sqrt2)$ in CR (4).

## Lean appendix

The standalone file below proves the integral endpoint bound, the
box implication and the reduction to shells in §3. It uses Mathlib
and is checked locally, outside CI. The interval calculation and
its application to the specific Gaussian columns remain outside Lean.

From the root of a Lean worktree with Mathlib available, run

~~~sh
proof=$(mktemp -d)/P14Support.lean
sed -n '/^~~~lean$/,/^~~~$/p' research/higher-degree/sources/overlap-p14-codex-4db8/SUPPORT.md | sed '1d;$d' > "$proof"
lake env lean "$proof"
~~~

~~~lean
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

/-! A projective support certificate for P14. Agent-ID: codex-4db8, #1273. -/
namespace P14
open MeasureTheory

/-- The two endpoint charges have no singularity at zero amplitude. -/
noncomputable def charge (w x y d t : ℝ) : ℝ :=
  (1 + t*d) * (x^2 + y^2) + 2*d*w*x + (d*w)^2 / (1 + t*d)

theorem chord_charge {w x y d t : ℝ} (hd : 0 < 1+d) (ht : 0 ≤ t) (hu : t ≤ 1) :
    charge w x y d t ≤ (1-t) * charge w x y d 0 + t * charge w x y d 1 := by
  have hp : 0 < 1 + t*d := by
    rcases eq_or_lt_of_le ht with h | h
    · simp [← h]
    nlinarith [mul_pos h hd]
  have hid : (1-t) * charge w x y d 0 + t * charge w x y d 1 - charge w x y d t =
      t*(1-t)*(d^2*w)^2 / ((1+d)*(1+t*d)) := by
    unfold charge
    simp only [zero_mul, add_zero, div_one, one_mul]
    field_simp
    ring
  apply sub_nonneg.mp
  rw [hid]
  exact div_nonneg
    (mul_nonneg (mul_nonneg ht (sub_nonneg.mpr hu)) (sq_nonneg _)) (mul_pos hd hp).le

/-- A single affine multiplier controls a full segment down to its vertex.
The measure for integration includes the factor 1 / w. -/
theorem radial_chord {w x y d t r : ℝ} (hd : 0 < 1+d) (ht : 0 ≤ t) (hu : t ≤ 1)
    (hr : r^2 = (w+t*x)^2 + (t*y)^2) :
    2*w*(r-w-t*x) ≤ t^2 * ((1-t) * charge w x y d 0 + t * charge w x y d 1) := by
  have hp : 0 < 1 + t*d := by
    rcases eq_or_lt_of_le ht with h | h
    · simp [← h]
    nlinarith [mul_pos h hd]
  refine le_trans ?_ (mul_le_mul_of_nonneg_left (chord_charge hd ht hu) (sq_nonneg _))
  apply sub_nonneg.mp
  apply nonneg_of_mul_nonneg_left _ hp
  have hid : (t^2 * charge w x y d t - 2*w*(r-w-t*x)) * (1+t*d) =
      ((1+t*d)*r-w)^2 + (1+t*d)^2 * ((w+t*x)^2+(t*y)^2-r^2) := by
    unfold charge
    field_simp
    ring
  rw [hid, hr, sub_self, mul_zero, add_zero]
  exact sq_nonneg _

/-- Reduction of a continuum of nonlinear integral inequalities to two quadratic bounds. -/
theorem integrated_chord {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω}
    {w x y d r : Ω → ℝ} {t P : ℝ} (ht : 0 ≤ t) (hu : t ≤ 1)
    (hd : ∀ᵐ a ∂μ, 0 < 1 + d a)
    (hr : ∀ᵐ a ∂μ, (r a)^2 = (w a + t*x a)^2 + (t*y a)^2)
    (hi : Integrable (fun a ↦ 2*w a*(r a - w a - t*x a)) μ)
    (h₀ : Integrable (fun a ↦ charge (w a) (x a) (y a) (d a) 0) μ)
    (h₁ : Integrable (fun a ↦ charge (w a) (x a) (y a) (d a) 1) μ)
    (b₀ : (∫ a, charge (w a) (x a) (y a) (d a) 0 ∂μ) ≤ P)
    (b₁ : (∫ a, charge (w a) (x a) (y a) (d a) 1 ∂μ) ≤ P) :
    (∫ a, 2*w a*(r a - w a - t*x a) ∂μ) ≤ t^2 * P := by
  have h := integral_mono_ae hi
    (((h₀.const_mul (1-t)).add (h₁.const_mul t)).const_mul (t^2))
    (by filter_upwards [hd, hr] with a ha hb using radial_chord ha ht hu hb)
  simp only [Pi.add_apply, integral_const_mul, integral_add (h₀.const_mul (1-t))
    (h₁.const_mul t)] at h
  refine h.trans (mul_le_mul_of_nonneg_left ?_ (sq_nonneg _))
  nlinarith [mul_le_mul_of_nonneg_left b₀ (sub_nonneg.mpr hu),
    mul_le_mul_of_nonneg_left b₁ ht]

/-- A nonnegative combination of the box slacks can be charged by a
single quadratic upper bound, with no bound assumed on the other coordinates. -/
theorem projection_box {ι : Type*} [Fintype ι] {Q P : ℝ} {a c r u : ι → ℝ}
    (hu : ∀ i, 0 ≤ u i) (hbox : ∀ i, |a i - c i| ≤ r i)
    (hcert : Q + ∑ i, u i * (r i ^ 2 - (a i - c i)^2) ≤ P) :
    Q ≤ P := by
  refine le_trans (le_add_of_nonneg_right (Finset.sum_nonneg ?_)) hcert
  intro i _
  exact mul_nonneg (hu i) (sub_nonneg.mpr (sq_le_sq.mpr
    ((hbox i).trans (le_abs_self _))))

/-- Only one projected annulus and two exterior tests are needed.
The line argument also includes vectors invisible to all projections. -/
theorem projected_cover {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {s F : E → ℝ} (hc : Continuous F)
    (hs : ∀ (t : ℝ) (v : E), 0 < t → s (t • v) = t * s v)
    (hb : ∀ v, s v ≤ 4 * ‖v‖)
    (a : E →ₗ[ℝ] ℝ) (ha : ∀ v, |a v| ≤ s v) (u : E) (hu : a u ≠ 0)
    (hout : ∀ v, 16 ≤ ‖v‖ → F v ≤ 0)
    (hbox : ∀ v, 1/64 ≤ s v → s v ≤ 64 → F v ≤ 0)
    (hray : ∀ v, 1/128 ≤ s v → s v ≤ 1/64 →
      ∀ t : ℝ, 0 ≤ t → t ≤ 1 → F (t • v) ≤ 0) :
    ∀ v, F v ≤ 0 := by
  have main : ∀ v, 0 < s v → F v ≤ 0 := by
    intro v hv
    by_cases h : 16 ≤ ‖v‖
    · exact hout v h
    by_cases hb' : 1/64 ≤ s v
    · exact hbox v hb' (by linarith [hb v])
    let r := (1/64) / s v
    have hr : 0 < r := div_pos (by norm_num) hv
    have eq : s (r • v) = 1/64 := (hs r v hr).trans (div_mul_cancel₀ _ hv.ne')
    have hl : 1 ≤ r := (le_div_iff₀ hv).mpr (by linarith)
    have h' := hray (r • v) (by linarith) eq.le r⁻¹ (inv_pos.mpr hr).le
      (inv_le_one_of_one_le₀ hl)
    simpa only [inv_smul_smul₀ hr.ne'] using h'
  intro v
  rcases lt_or_ge 0 (s v) with h | h
  · exact main v h
  have hz : a v = 0 := abs_nonpos_iff.mp ((ha v).trans h)
  have he : Continuous (fun t : ℝ ↦ F (v + t • u)) :=
    hc.comp (continuous_const.add (continuous_id.smul continuous_const))
  have claim : ∀ t : ℝ, 0 < t → F (v + t • u) ≤ 0 := by
    intro t ht
    apply main
    apply lt_of_lt_of_le _ (ha _)
    apply abs_pos.mpr
    rw [map_add, hz, zero_add, map_smul, smul_eq_mul]
    exact mul_ne_zero ht.ne' hu
  have hlim := isClosed_le he (continuous_const (y := (0 : ℝ)))
  have ht := closure_minimal (s := Set.Ioi (0 : ℝ))
    (t := {t : ℝ | F (v + t • u) ≤ 0}) (fun t ht ↦ claim t ht) hlim
  rw [closure_Ioi] at ht
  have hh : F (v + (0 : ℝ) • u) ≤ 0 := ht (show (0 : ℝ) ∈ Set.Ici 0 by simp)
  simpa using hh

end P14
#print axioms P14.integrated_chord
#print axioms P14.projection_box
#print axioms P14.projected_cover
~~~
