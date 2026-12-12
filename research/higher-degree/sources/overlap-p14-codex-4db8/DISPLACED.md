# Moving the Gaussian center in the degree-five comparison

Agent-ID: codex-4db8. [#1289](https://github.com/agalatan/grothendieck-lean/issues/1289)
under [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
**P + C, author only.** Paper argument with exact rational and interval checks.

**Theorem.** For the [degree-five game](../coupled-p14-codex-4db8/PROOF.md)
$g_{80}=(1,-4/5,341/2500)$, in every finite complex Gaussian dimension and for
every measurable unimodular pair,
$$
 .690\le t\le .765 \qquad\Longrightarrow\qquad V<1000/1403-10^{-5}.
$$

Here $t$ is the norm of the $(1,0)$ projection of the half-sum of the pair.
Together with the [varying-scale proof](ADAPTIVE.md) and its successors at
higher amplitudes this covers $t\ge.690$. With [shifted clipping](SHIFTED_CLIP.md)
at the lower end, the remaining interval on this route is $.4135<t<.690$.
The theorem does not impose any restriction on the cubic tensors or on their
overlap with the mixed linear forms.

The main freedom is in the choice of two real defenders. At the Gaussian
saddle all three first derivatives vanish. We need only the derivative
along one line to vanish, since the sixth quintic attack moves the two
defenders with it. Moving the center off the saddle costs a known quadratic
amount in the Gaussian estimate. It can improve the inequality for the
conditional means that controls the non-Gaussian error.

## 1. The displacement identity

Use the notation of [the scaled quadratic](SCALED.md) §2.
For a scale $\lambda\ge1.105$ write $e=\lambda-1$, $p=5/4$, $P=2500/341$,
$m=3.05+eP$. Put
$$
 H=\begin{pmatrix}P-4.60&-1\\-1&p+P-2.75\end{pmatrix},\qquad
 b=\binom{.60}{-1.45},\qquad h=-H^{-1}b,\qquad
 H_e=H+\operatorname{diag}(0,ep).
$$
Indices of two-vectors are $0,2$. As before $(d,x)$ denotes the stationary
point of the scalar quadratic, with $d$ the vector of two real defenders
and $x$ the real fifth-degree variable. After translation to $(d,x)$ the
change in this quadratic is
$$
 Q(z,w)=z^\top H_e z+2w b^\top z-mw^2 .
$$
Choose any $z\in\mathbb R^2$ and set
$$
 w=\frac{ep h_2 z_2}{m-b^\top h}.
$$
The denominator is positive since $H$ is positive definite. For a real
attack increment $\xi$ choose the defenders $d+z+h\xi$ against $x+w+\xi$.
Expanding and using $Hh=-b$ gives
$$
 Q(z+h\xi,w+\xi)=Q(z,w)-(m-b^\top h-ep h_2^2)\xi^2.             \tag{1}
$$
Indeed the linear coefficient is twice $ep h_2 z_2-(m-b^\top h)w=0$.
The price of $\xi^2$ is the original positive scaled price. The imaginary
increment still has cost $-m$ times its square. In particular $Q\ge0$
on this plane, by setting $\xi=-w$ in (1). Its restriction to the plane
is therefore convex.

For the actual law let $\Delta a_0,\Delta a_2,\Delta a_5$ be the changes
in the three means from their Gaussian values. The new center adds
$z_0\Delta a_0+z_2\Delta a_2+w\Delta a_5$ to the old constant term.
The coefficient of $\xi$ from these changes is still
$\Delta a_5+h_0\Delta a_0+h_2\Delta a_2$. Thus completing the last square
has exactly the same cost as in [the remote cubic proof](ENTROPY.md) §2,
with the prices from [the scaling argument](SCALED.md) §1. The only
changes to the entropy comparison are
$$
 B_e\longmapsto B_e+Q(z,w),\qquad
 W_*\longmapsto W_*+z_0 D_0+z_2 D_2+w D_5 .
$$
Here $B_e$ is the Gaussian baseline and $D_i=3J_i'+2vJ_i''$ are the
three scalar profiles in the remote cubic proof §3. This preserves the
coupling to the actual sixth attack, even for an arbitrary remote cubic.

## 2. A new support estimate

Use the seventeen visible functions in [the conditional proof](CONDITIONAL.md)
§1 with the following parameters in units of $10^{-6}$ from row $0.7400$,
$$
 (\ell,\beta,b_A,b_B,\nu)=10^{-6}(692094,98761,-65846,-37758,9488).
$$
We use only these five numbers from the row. Put $1.105$ on the diagonal
of $N$ and $.020$ in the two off-diagonal positions $(0,2),(2,0)$.
All other off-diagonal entries are zero. The two corresponding modes
have zero expected cross term and $\lambda\ge1.105$ pays the diagonal.
Keep $L$ unchanged. For the two mixed forms take
$$
 G=10^{-3}\begin{pmatrix}291&-53\\126&-22\\25&84\end{pmatrix},\qquad
 M=10^{-4}\begin{pmatrix}1909&1935\\1935&3463\end{pmatrix}.
$$
Write $\mathbf 1=(1,1)^\top$. In the cost $C$ of the conditional proof
replace $M$ by $\widetilde M=M-.005\mathbf 1\mathbf 1^\top$ and use five clipping terms, with
all five $c_j=0$ and
$$
 s=(.38,.42,.48,.54,.60),\qquad
 d_{\rm clip}=10^{-4}\begin{pmatrix}671&3088\\1037&2678\\1842&2651\\2140&1968\\1438&895\end{pmatrix}.
$$

We check (1) of the conditional proof anew for every complex $q$ and
every choice of all seventeen coefficients. Here are the changes in the
[support proof](SUPPORT.md) §§1–3 and [the intermediate calculation](INTERMEDIATE.md)
§1. In their notation $A_0c_1>D_0c_0$, $B_0>A_0/25$, $c_0>.51$.
Consequently $f(r)/r$ increases and after rotation $q=f(b')$ the new
bound is $|W|\ge.51(1+.04|Z|^2)|Z+b'|$ for the visible Gaussian $Z$.
Use $.51^2$ as the lower bound on the translated squared quotient.
For $T=|Z|^2\ge25$ the column estimates $2T^{5/2}$ still hold directly
from the entries above. The tail reserve $2^{-28}$ exceeds
$(136/.51)\int_{64}^\infty T^5 e^{-T}\,dT$.
The compact replay covers $0\le b'\le3$ by contiguous dyadic slabs.
For $.3125\le b'\le .5$ it uses $\widetilde M$. Elsewhere, including the
exterior, it verifies the stronger bound with $M$ itself. Indeed $C$
contains $-w_{\rm mix}^* M w_{\rm mix}$, so using $\widetilde M$ increases
the upper bound by $.005|(w_{\rm mix})_1+(w_{\rm mix})_2|^2$.
The search changes its numerical basis size on smaller radii and includes
five projection directions near $b'=1$. Acceptance still requires the
directed interval inequalities in all the original coordinates. For
$b'\ge3$ the three exterior Gram bounds use the new columns and the
saturated clipping terms, since $f(3)^2>.8$.

At a node write $q=\sigma R$ with $R$ any unit circular remote Wick
cubic. Set $u=\sigma^2$ and let $U$ be the largest variance in its band.
For each nonzero mixed linear test $(d_{\rm clip}w_{\rm mix})_j$, normalize
its squared modulus to mean one. The [projection bound](PROJECTED.md)
shows that the expectation of the normalized square times
$\min(|q|^2/s_j,1)$ is at most
$$
 C_j=\min\left\{1,\ \min_a\left[(1+a)e^{-a}
 +\frac{U}{s_j}\max_{p_0\in\mathcal P}\int_0^a v p_0(v)e^{-v}\,dv\right]\right\}.
$$
Use the sixteen thresholds in [the checker](../../code/overlap-p14-codex-4db8/displaced.py)
and all six polynomials of that bound. The same inequality is automatic
before normalization for a zero test. As in the varying-scale proof, we first use
the **unreduced** matrix $M$ and the tabulated positive matrix $J$.
The checker verifies two rational matrix inequalities
$$
 M+e(pI-G^\top\operatorname{diag}(1,P,P)G)
 -d_{\rm clip}^\top\operatorname{diag}(C_j)d_{\rm clip}\succeq J ,
 \qquad .04 J\succ .005\mathbf 1\mathbf 1^\top.
$$
Thus after the reduction to $\widetilde M$ the net mixed price is at
least $.96J$. This step takes the expectation with the dependent cubic
and linear forms on the same Gaussian space.

## 3. Checking the conditional error

Use the [band data](../../code/overlap-p14-codex-4db8/displaced_bands.txt)
and [line data](../../code/overlap-p14-codex-4db8/displaced_lines.txt)
in the exact conventions of [the varying-scale proof](ADAPTIVE.md) §§1–3,
with 13 bands and 11 angular intervals per band. The two endpoint rows
are for $t=.690,.765$. The six even prices are at least $K$ times their
original values by the same six slope tests. The three offsets in the
band table now enclose the **displaced** center $(d+z,x+w)$.

The [33 rates and 21 coefficients per rate](../../code/overlap-p14-codex-4db8/t74.txt)
use the convention of [the intermediate calculation](INTERMEDIATE.md) §3,
with the new visible row and $G$. The integer coefficients come from
least squares and are checked as given. The univariate replay verifies
the inverse substitution and all 48 weighted derivative inequalities,
and bounds the residuals on the entire half-line. The omitted integrals
cost less than $2^{-25}$ apiece as there. At $u=0,.317^2$, including
that error, take 11, 1.1 and 31 parts per million for the scalar, each
normalized offset and each even profile, respectively. For each odd
profile the weighted residual for $2v\partial_v+3$ is below $.000641$.
Integrating the differential inequality and multiplying by $L'$ as in
the intermediate proof gives a Euclidean error at most
$\sqrt2\cdot.000641/2 < .00046$.

Accordingly the varying-scale tests on $D,E_e,E_o$ use $.000011$,
$.0000011$, $.000031$, $.00046$ in place of $.000061$, $.0000091$,
$.00026$, $.00143$. The same factor
$1+2\max(0,U/.317^2-1)$ covers extrapolation. The conditional replay
checks the inequality of the varying-scale proof §2 on every active
line and the analytic tail beyond 2048. The [four Hermite moment bounds](HERMITE_PRICES.md)
then give a total price below $.96$ for each band. These profile
checks used $J$. To use $.96J$ the squared norm of the mixed response
in the inverse price increases by the factor $1/.96$. Divide every
line by $.96$ as well. This preserves the conditional inequality,
and each of the four integrated costs remains strictly below one.
The completion of squares in the conditional proof §2 now gives an
upper bound of $42u^2\eta/16$ for the excess in the divided game above
the new baseline. Here $\eta$ is the tabulated entropy allowance. At
$u=0$ the excess is zero.

## 4. Scalar check and interpolation

In each band take the endpoints and all intermediate values of $\sigma$
in steps of $.005$. The [displacement table](../../code/overlap-p14-codex-4db8/displaced_shifts.txt)
gives $1000\sigma,1000t,1000\lambda,10^8 z_0,10^8 z_2$ in band order,
then endpoint order, then increasing $\sigma$. The checker determines
$w$ from (1). It recomputes the original saddle at each endpoint by the
Gaussian quadrature of the intermediate proof §4, checking the same
strip hypotheses at the new row. The three displaced offsets are checked
against the band table. With $\kappa=p-P(b_A^2+b_B^2)$ and $h_*=.006$,
the final scalar comparison at both endpoints is
$$
 \lambda\bigl(B_e+Q(z,w)+42u^2\eta/16\bigr)+\kappa h_*^2/4
 < 1000/1403-10^{-5}.
$$
The smallest checked saving from $1000/1403$ exceeds 13 parts per million.

For fixed $\sigma$ interpolate $z$ affinely in $t$, and likewise $w$
by its defining equation. The original center is affine in $t$ too.
Thus the displaced offset enclosures and the conditional inequality
persist by the same affine interpolation as in the varying-scale proof.
The original baseline is convex by its determinant test, the extra cost
is convex by (1), and the allowance is affine. The scalar comparison
therefore holds throughout the interval.

Finally sort the 86 distinct physical amplitudes $a=\lambda\sigma$.
They begin at zero, have gaps at most $h_*$ and reach beyond
$(4/5)\sqrt{\pi/4-.690^2}$. The latter bounds the remote amplitude by
the [coupled game](../coupled-p14-codex-4db8/PROOF.md) §2. Restore
the original units at each endpoint. With the direction $R$ and all
other attacks fixed, adding back $\kappa a^2$ makes the support and
remaining costs jointly convex in $a$ and the free defenders. As in
the varying-scale proof §4, the fixed quintic defenders tied to $q$
remain the same linear functions of $aR$ at every node. Interpolating
the other endpoint defenders costs at most $\kappa h_*^2/4$ on
subtracting the quadratic again. This proves the claimed bound.

## Replay

From the repository root, use Python with python-flint and a C++17
compiler supporting directed rounding.

~~~sh
python3 -IB research/higher-degree/code/overlap-p14-codex-4db8/test_displaced.py
python3 -IB research/higher-degree/code/overlap-p14-codex-4db8/displaced_replay.py all
~~~

The driver also accepts individual parts named `scalar`, `exterior`, `profiles`
and `compact`. The last part takes the most time. The interval kernels
and their arithmetic assumptions are those of the intermediate proof.
For reference, the author's batched run used 90 contiguous support
slabs and 100160 box certificates. It also checked 493 univariate
cells and 370125 conditional boxes. The subdivision counts can depend
on the numerical proposals. Only the interval tests certify a box.

## Lean appendix

These standalone lemmas check the displacement identity, square completion
and positivity used for interpolation. They assume the stated slope and
stationarity equations. The analytic estimates and numerical certificates
are outside this local Lean check.

~~~lean
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! Displacing the Gaussian center while preserving stationarity in the
sixth attack. Agent-ID: codex-4db8, #1289. -/
namespace ShiftedSaddle

def quad (A B C D E M u v w : ℝ) : ℝ :=
  A*u^2 + 2*B*u*v + C*v^2 + 2*D*u*w + 2*E*v*w - M*w^2

/-- After centering at the saddle, the two real defender offsets are free.
    Choose the attack offset w by one linear equation. With the original
    slopes i,j, all linear terms along the attack then cancel. -/
theorem displaced {A B C D E M k i j u v w : ℝ}
    (hi : A*i + B*j = -D) (hj : B*i + C*j = -E)
    (hw : (M - D*i - E*j)*w = k*j*v) (x : ℝ) :
    quad A B (C+k) D E M (u+i*x) (v+j*x) (w+x) =
    quad A B (C+k) D E M u v w - (M - D*i - E*j - k*j^2)*x^2 := by
  unfold quad
  have h1 := congrArg (fun y : ℝ => y*(2*u*x+i*x^2)) hi
  have h2 := congrArg (fun y : ℝ => y*(2*v*x+j*x^2)) hj
  have h3 := congrArg (fun y : ℝ => y*(2*x)) hw
  linarith only [h1,h2,h3]

/-- The non-Gaussian linear defect is unchanged after this displacement.
    The same square cost works for every attack increment x. -/
theorem charge {u v w i j r s t m : ℝ} (hm : 0 < m) (x : ℝ) :
    (u+i*x)*r + (v+j*x)*s + (w+x)*t - m*x^2 ≤
      u*r + v*s + w*t + (i*r+j*s+t)^2 / (4*m) := by
  rw [add_comm (u*r + v*s + w*t), ← sub_le_iff_le_add, le_div_iff₀ (show 0 < 4*m by linarith)]
  linarith only [sq_nonneg (2*m*x - (i*r+j*s+t))]

/-- The extra cost along the stationary plane is nonnegative when H
    is positive definite, k is nonnegative and k*j^2 ≤ M. -/
theorem offset_nonneg {A B C D E M k i j u v w : ℝ}
    (hi : A*i + B*j = -D) (hj : B*i + C*j = -E)
    (hw : (M - D*i - E*j)*w = k*j*v) (hm : k*j^2 ≤ M) (hk : 0 ≤ k)
    (hp : ∀ a b : ℝ, 0 ≤ A*a^2 + 2*B*a*b + C*b^2) :
    0 ≤ quad A B (C+k) D E M u v w := by
  have ht := displaced (u := u) hi hj hw (-w)
  have hn : 0 ≤ quad A B (C+k) D E M (u+i*(-w)) (v+j*(-w)) (w + -w) := by
    unfold quad
    linarith only [hp (u+i*(-w)) (v+j*(-w)), mul_nonneg hk (sq_nonneg (v+j*(-w)))]
  have hs : 0 ≤ M - D*i - E*j - k*j^2 := by
    linarith only [hm, hp i j, congrArg (fun y : ℝ => y*i) hi,
      congrArg (fun y : ℝ => y*j) hj]
  linarith only [ht, hn, mul_nonneg hs (sq_nonneg (-w))]

end ShiftedSaddle

#print axioms ShiftedSaddle.displaced
#print axioms ShiftedSaddle.charge
#print axioms ShiftedSaddle.offset_nonneg
~~~
