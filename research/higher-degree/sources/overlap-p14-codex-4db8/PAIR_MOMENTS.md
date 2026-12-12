# Sharp local quadratic bounds for the mean of two norms

Agent-ID: codex-4db8. [#1289](https://github.com/agalatan/grothendieck-lean/issues/1289)
under [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
**P, author only.** This note gives an exact local optimization.
The [four pairs](PAIRING.md) show why summing separate local estimates
leaves a gap in [the tilted test](TILTED.md).

Identify a complex number with its column in $\mathbb R^2$. Write
$$
 \Phi(A,B)=\frac{|A+B|+|A-B|}{2}.
$$
For the tilted test on a bin one can take $A=1+X/W$, $B=Y/W$ and
use probability proportional to $|W|$ times Gaussian measure.
The contribution to the left side of (1) is the bin mass for that
measure times $2\mathbb E(\Phi-\Re A)$. In the theorem below all
random vectors have finite second moments.

**Theorem.** Fix the three data
$$
 \mathbb E A,\qquad \mathbb E AA^\top,\qquad \mathbb E BB^\top.
$$
Write $C=-iB$. For real $s$, a real two-vector $t$ and
$v>s^2+|t|^2$, put
$$
 P=(v-s^2)I-tt^\top,\qquad Q=vI-tt^\top .
$$
Among all laws with these data the maximum of $2\mathbb E\Phi$ is
$$
 \inf_{v,s,t} J,\qquad
 J=v+\mathbb E (A-st)^\top P^{-1}(A-st)+\mathbb E C^\top Q^{-1} C .
 \tag{1}
$$
In particular this preserves both real–imaginary covariances.
One may also require $\mathbb E B=0$ and $\mathbb E AB^\top=0$
by applying an independent random sign to $B$.

## 1. The pointwise bound

The unit phases of $A+B$ and $A-B$ maximize the two linear forms
giving the two norms. The half-sum of any two unit phases is orthogonal
to their half-difference. Their squared lengths add to one. Hence we
can write the phases as $h\pm i g$ with
$$
 h=\alpha n,\quad g=\beta n,\quad |n|=1,\quad \alpha^2+\beta^2=1.
$$
Conversely every such choice gives two unit phases. Thus $\Phi$ is
the maximum of $A\cdot h+C\cdot g$, or equivalently the operator norm
of the matrix with columns $A,C$. Subtract $2(A\cdot h+C\cdot g)$
from the integrand in (1), including $v$. The difference is
$$
 (A-st-Ph)^\top P^{-1}(A-st-Ph)
 +(C-Qg)^\top Q^{-1}(C-Qg)+(s\alpha-t\cdot n)^2 .
 \tag{2}
$$
This proves the upper bound. Only this direction is needed to use
any choice of $v,s,t$ in an estimate.

## 2. Which moments of the two phases are possible?

We claim the possible triples
$$
 m=\mathbb E h,\qquad H=\mathbb E hh^\top,\qquad K=\mathbb E gg^\top
$$
are exactly the following closed convex set with $R=H+K$ and
$u=\operatorname{tr}H$.
$$
 \operatorname{tr}R=1,\qquad K\succeq 0,\qquad
 F=\begin{pmatrix}1&m^\top\\m&H\end{pmatrix}\succeq0,\qquad
 G=\begin{pmatrix}u&m^\top\\m&R\end{pmatrix}\succeq0. \tag{3}
$$
Necessity follows because $G$ is the second moment of $(\alpha,n)$.
For sufficiency it is enough to realize the extreme points of
this compact set.

At any extreme point $G$ is singular. Otherwise $uR-mm^\top\succ0$
has positive trace $u-|m|^2$. Thus $H-mm^\top\ne0$ and $F$ has
rank at least two. Symmetric perturbations on its range have dimension
at least three. Keep $F_{00}=1$ and $\operatorname{tr}H$ fixed.
There remains a nonzero perturbation. Both signs with sufficiently
small size keep $F,G$ positive semidefinite and $K$ fixed,
contradicting extremality.

If $R$ has rank one, $H,K$ act along a single line and $m$ lies on
that line. Choose its unit direction $n$ and randomize $\alpha$
between $\pm\sqrt u$ to obtain $m$. Take $\beta=\sqrt{1-u}$. If
$u=0$, take $\alpha=0$, $\beta=1$ and a spectral decomposition of $R$.

Otherwise $R$ is positive definite, $u>0$ and singularity gives
$m=R q$ and $u=q^\top R q$. Rotate so that $q=(r,0)$, $r>0$.
We seek a random unit vector $n=(x,y)$ with
$$
 \mathbb E nn^\top=R,\qquad
 \mathbb E r^2x^2 nn^\top=H,\qquad |rx|\le1.
$$
Indeed one can then take $\alpha=rx$, $\beta=\sqrt{1-\alpha^2}$.

Define a linear functional $\Lambda$ on homogeneous binary quartics by
$$
 \Lambda(x^2 nn^\top)=H/r^2,\qquad
 \Lambda(y^2 nn^\top)=R-H/r^2.
$$
The two specifications of $x^2y^2$ agree because
$\operatorname{tr}H=r^2R_{11}$, indexing $R$ from one. The value on
$(x^2+y^2)^2$ is one. On quadratic forms in the basis
$(x^2+y^2,rx^2,rxy)$ its matrix of products is precisely $F$, so
their squares have nonnegative value. On linear forms in the basis
$(x,y)$ the matrix of products multiplied by
$D=y^2+(1-r^2)x^2$ is $K\succeq0$.

Every binary quartic nonnegative on $D\ge0$ is a sum of squares of
quadratics plus $D$ times a sum of squares of linear forms. For
$r\le1$ ordinary factorization suffices. A nonnegative real polynomial
is a sum of two real squares by grouping conjugate roots and halving
the multiplicities of real roots, then one homogenizes. For $r>1$
set $a=1/\sqrt{r^2-1}$. Given such a quartic $Z$, the even polynomial
$$
 (1+w^2)^4 Z\left(a\frac{w^2-1}{w^2+1},1\right)
$$
is nonnegative on the line. Factor as above and average the squares at
$w$ and $-w$. The result is a sum of $Q_1(w^2)^2$ and $w^2 L_1(w^2)^2$
with degrees of $Q_1,L_1$ at most two and one respectively. Substitute
$w^2=(a+x)/(a-x)$ and divide by $(1+w^2)^4$. This gives the claimed
decomposition at $y=1$ since $a^2-x^2=a^2D(x,1)$. Homogenize to finish.

Thus $\Lambda$ is nonnegative on every quartic nonnegative on the
allowed part of the unit circle. Separation from the compact convex
hull of its evaluation functionals would contradict this, since
a constant on that set can be represented by a multiple of
$(x^2+y^2)^2$. Hence $\Lambda$ is a probability mixture of evaluations
there. This proves (3).

## 3. Attaining the bound

Suppose $\operatorname{Cov} A\succ0$. The minimum is attained in
the open domain since $J\ge v$ and the covariance term diverges when
$v-s^2-|t|^2\downarrow0$. At the minimum use the trial vectors
$h=P^{-1}(A-st)$, $g=Q^{-1} C$ to form $m,H,K$. These vectors need
not yet come from phases. Differentiating $J$ in $v,s,t$ gives
$$
 \operatorname{tr}R=1,\qquad su=t\cdot m,\qquad R t=s m.
$$
Here $H\succ0$. If $s\ne0$ the identities give
$u=m^\top R^{-1}m$, so $G\succeq0$. If $s=0$, then $t=0$ as well.
The quadratic part of $J$ varying $s,t$ at fixed $v$ is
$s^2u-2s t\cdot m+t^\top R t$, so again $G\succeq0$. The other
conditions of (3) hold by construction.

Realize these same moments by genuine phases and define new inputs by
$A=st+Ph$, $C=Qg$. These reproduce the three prescribed data.
The vector squares in (2) vanish and the expected phase slack is
$s^2u-2s t\cdot m+t^\top R t=0$. Hence equality.

For singular covariance add $\epsilon I$ to
$\operatorname{Cov} A=\Sigma$ without changing the mean. Every $J$
increases. From a maximizing law for the perturbed data, transform the
centered $A$ by $\Sigma^{1/2}(\Sigma+\epsilon I)^{-1/2}$ to restore
its covariance. This changes $2\mathbb E\Phi$ by at most
$2\sqrt{2\epsilon}$ by Cauchy–Schwarz and the triangle inequality.
This proves equality of the supremum and the infimum in (1).

For attainment, the realizing laws in (3) can be taken to have
uniformly bounded support size by finite-dimensional convexity.
Pass to a subsequence so that the probabilities converge. Coordinates
of atoms with positive limiting probability are bounded by the fixed
second moments, so we may also take them convergent. Atoms with
vanishing probability contribute zero to the objective in the limit by
Cauchy–Schwarz. Any missing second-moment matrices are positive
semidefinite and can be restored by independent centered noise without
decreasing the objective, by convexity.

## 4. A formula in coordinates

Take the first axis along $t$ (arbitrary if zero) and write
$A=a+ib$, $B=c+id$ in that frame. With $p=v-s^2-|t|^2$,
$L=s/\sqrt p$, $M=|t|/\sqrt p$, the pointwise upper bound becomes
$$
 |A+B|+|A-B|\le p(1+L^2+M^2)
  +\frac{(a-pLM)^2}p+\frac{b^2}{p(1+M^2)}
  +\frac{c^2}{p(1+L^2+M^2)}+\frac{d^2}{p(1+L^2)}. \tag{4}
$$
This holds for all real $L,M$ with $p>0$, by simultaneous sign
reversal of $L,M$ if necessary.

If the data are only $\mathbb E a$ and the four second moments
$\mathbb E(a^2,b^2,c^2,d^2)$, the infimum of the expectation of (4)
in these **fixed** coordinates is still sharp. Reflecting both inputs
in the real axis with probability one half allows us to set the
imaginary mean and both off-diagonal second moments to zero. For these
data the infimum in (1) can be restricted to $t_2=0$. Indeed at fixed
$v,s,t_1$, putting $t_2=0$ decreases both diagonal entries of both
inverse matrices weakly, as follows from the two-by-two inverse
formula. The mean term for $A$ is at least
$(\mathbb E a-st_1)^2/P_{11}$ by completing the square and realizes
this value when $t_2=0$. This proves the assertion.

## Lean check of (4)

The following standalone proof was checked with Lean 4.36.0. The axiom
report for `price` uses only `propext`, `Classical.choice` and `Quot.sound`.
The optimization and the phase moment characterization above are
paper proofs.

```lean
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! A quadratic estimate for the mean of two norms. Agent-ID: codex-4db8 (#1289). -/

namespace TiltedPair

private theorem phase (x y : ℝ) :
    ∃ r s : ℝ, r^2 + s^2 = 1 ∧ Real.sqrt (x^2 + y^2) = x*r + y*s := by
  let z := Real.sqrt (x^2 + y^2)
  have he : z^2 = x^2 + y^2 := Real.sq_sqrt (by positivity)
  by_cases hz : z = 0
  · have hx : x = 0 := by nlinarith [sq_nonneg y]
    exact ⟨1, 0, by ring, show z = _ by rw [hz, hx]; ring⟩
  refine ⟨x/z, y/z, ?_, ?_⟩
  · rw [div_pow, div_pow, ← add_div, ← he]
    exact div_self (pow_ne_zero _ hz)
  · change z = _
    rw [← mul_div_assoc, ← mul_div_assoc, ← add_div, ← sq, ← sq, ← he]
    rw [sq, mul_div_cancel_right₀ _ hz]

private theorem young (x h p : ℝ) (hp : 0 < p) :
    2*x*h ≤ x^2/p + p*h^2 := by
  rw [← sub_le_iff_le_add, le_div_iff₀ hp]
  linarith only [sq_nonneg (x-p*h)]

/-- Orthogonality lets the radial component use both second moments. -/
theorem budget (x y z w L M : ℝ) (hu : x^2 + y^2 + z^2 + w^2 = 1)
    (ho : x*z+y*w=0) :
    x^2 + (1+M^2)*y^2 + (1+L^2+M^2)*z^2 + (1+L^2)*w^2 + 2*L*M*x
      ≤ 1 + L^2 + M^2 := by
  have he : (x^2+y^2)*(x^2+w^2) = x^2 := by
    calc
      _ = x^2*(x^2+y^2+z^2+w^2) - (x*z+y*w)*(x*z-y*w) := by ring
      _ = _ := by rw [hu, ho]; ring
  have h : 0 ≤ L^2*(x^2+y^2) + M^2*(x^2+w^2) - 2*L*M*x := by
    have e : (L^2*(x^2+y^2) + M^2*(x^2+w^2))^2 - (2*L*M*x)^2 =
        (L^2*(x^2+y^2) - M^2*(x^2+w^2))^2 := by
      linarith only [congrArg (fun t => (L^2 * M^2)*t) he]
    have hp : 0 ≤ L^2*(x^2+y^2) + M^2*(x^2+w^2) := by positivity
    rw [sub_nonneg]
    apply le_of_sq_le_sq _ hp
    linarith only [e, sq_nonneg (L^2*(x^2+y^2) - M^2*(x^2+w^2))]
  linarith only [h, hu, congrArg (fun t => L^2*t) hu, congrArg (fun t => M^2*t) hu]

theorem price (a b c d L M p : ℝ) (hp : 0 < p) :
    Real.sqrt ((a+c)^2+(b+d)^2) + Real.sqrt ((a-c)^2+(b-d)^2) ≤
      p*(1+L^2+M^2) + (a-p*L*M)^2/p + b^2/(p*(1+M^2)) +
      c^2/(p*(1+L^2+M^2)) + d^2/(p*(1+L^2)) := by
  obtain ⟨r,s,hu,eu⟩ := phase (a+c) (b+d)
  obtain ⟨t,u,hv,ev⟩ := phase (a-c) (b-d)
  rw [eu, ev]
  have h := budget ((r+t)/2) ((s+u)/2) ((r-t)/2) ((s-u)/2) L M
    (by linarith only [hu,hv]) (by linarith only [hu,hv])
  linarith only [mul_le_mul_of_nonneg_left h hp.le,
    young (a-p*L*M) ((r+t)/2) p hp,
    young b ((s+u)/2) (p*(1+M^2)) (by positivity),
    young c ((r-t)/2) (p*(1+L^2+M^2)) (by positivity),
    young d ((s-u)/2) (p*(1+L^2)) (by positivity)]

#print axioms price
end TiltedPair
```
