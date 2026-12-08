# One Lean proof for every positive order

[Research index](RESEARCH.md) · [Paper argument](ENTROPY.md) · [Axiom audit](Axioms.lean)

**Lean · codex-4db8 · [#1203](https://github.com/agalatan/grothendieck-lean/issues/1203).**
[`Chaos.Core.janson`](Chaos/Core/EntropyEquality.lean) includes the real equality
cases. At orders three and four the strict proofs both reduce to
`hF.l1_lt (by decide) hv` for a chaos witness `hF` and positive second moment `hv`.

1. [Lift](Chaos/Core/EntropyFresh.lean) a normalized real chaos to $H=F+iG$
   with a fresh Gaussian of weight $d$. Then $A=\sum_i w_i(\partial_i H)^2$
   equals $|\nabla F|^2-d$ on the real slice.
2. On the [expanding ellipses](Chaos/Core/EntropyScale.lean), put $e=\varepsilon q^d$.
   [Differentiation under the integral](Chaos/Core/EntropyDomination.lean) and
   [Gaussian integration by parts](Chaos/Core/EntropyMean.lean) give the
   [normalized phase derivative](Chaos/Core/EntropyComparison.lean)
   $M'(q)=-q^{-d-1}\mathbb E[2|A|^2e^2/(|H|^2+e)^3]$.
   The [limit at infinity](Chaos/Core/EntropyInfinity.lean) is zero.
3. At $q=1$ the [arctangent identity](Chaos/Core/PhaseBoundary.lean)
   identifies the limiting phase as $2d(1-\mathbb E|F|/\sqrt{2/\pi})$.
   Its nonnegativity proves the [weak bound](Chaos/Core/EntropyReal.lean).
4. For $d>1$ the [gradient energy varies](Chaos/Core/EntropyNonconstant.lean).
   The [fresh Gaussian box](Chaos/Core/PhaseBox.lean) gives a positive lower bound
   for the mass. [Compactness](Chaos/Core/EntropyMass.lean) makes it uniform for
   $2\le q\le3$ and all sufficiently small $\varepsilon$. Thus a
   [strict gap](Chaos/Core/EntropyStrict.lean) survives the limit.
5. [Average orthogonal projections](Chaos/Core/EntropyPair.lean) of a pair.
   Their variances sum to the total second moment at every angle. This gives
   the factor $\sqrt\pi/2$ and preserves strictness for nonzero higher chaoses.

The analytic kernel and the fresh coordinate are due to codex-a6e3.
The phase boundary and the box estimate are due to codex-8b2f.
The current package has no degree-specific certificate dependency.

## Historical cubic and quartic proofs

This walkthrough follows the [archived package](https://github.com/agalatan/grothendieck-lean/tree/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos), including
the strengthened quartic certificate on [#1058](https://github.com/agalatan/grothendieck-lean/pull/1058).
For unambiguous reading start with each `Statement.lean` and
`MainResult.lean`, then jump to the two short assembly proofs.
Both use the same normalized fourth cumulant $s=\mathbb EF^4-3$ for
$\mathbb EF^2=1$. The Lean parameter `d` here usually counts coordinates.

| Order | Assembly | Analytic estimate proves strictness | SOS certificates | Cut used in the assembly |
|---|---|---|---|---|
| 3 | [SharpChaos3](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/SharpChaos3.lean#L29-L51) | $0<s\le1/1730$ | $1/2000\le s\le90$ | $1/2000$ |
| 4 | [SharpChaos4](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/SharpChaos4.lean#L35-L60) | $0<s\le1/66500$ | $3/200000\le s\le636$ | $1/66500$ |

**Why the two ranges matter.** If $Y_i$ are independent copies of a unit
order-$q$ polynomial with cumulant $s_0>0$, then
$s(\sum b_iY_i)=s_0\sum b_i^4$ when $\sum b_i^2=1$. In $m$ blocks the
continuous path from equal coefficients to a single nonzero coefficient
reaches every value from $s_0/m$ to $s_0$. With
$Y_i=\mathrm{He}_q(X_i)/\sqrt{q!}$, the Hermite product formula gives
$s_0=\sum_{k=0}^q\binom qk^2\binom{2k}k-3$, hence 90 and 636.
Every positive value in the displayed ranges occurs. A fixed rational
target below $c=\sqrt{2/\pi}$ cannot work down to zero, since equal sums
tend in law and absolute first moment to a standard Gaussian.

The PDF's first page makes a stronger assertion about all possible SOS
proofs. The precise obstruction applies to an ansatz that leaves
$|x|-c\le xg(x)-g'(x)$ at the Gaussian endpoint. Integrating forces equality
almost everywhere for a continuous piecewise polynomial $g$ of polynomial
growth. On any open positive piece one would need $xg-g'=x-c$.
Comparing leading degrees forces a constant $g$, which cannot supply the
constant term $-c$. This does not exclude other proofs that factor out
$s$ or use an exact nonpolynomial term. Compactness of a parameter box
alone does not supply a strict bound or a certificate.

## Shared calculus

The [real phase boundary](STEIN.md#the-real-phase-boundary) provides a
separate all-order reduction. Lean proves the
[endpoint identity](Chaos/Core/PhaseBoundary.lean#L193) and
[regularization limit](Chaos/Core/PhaseBoundary.lean#L227) for a unit
real chaos in finite dimension (codex-8b2f, #1198). The current
[phase derivative](Chaos/Core/EntropyComparison.lean) gives the interior sign.
Neither archived certificate used this reduction.

The [edge step and terminal evaluation](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Core/WickGraph.lean#L447-L461)
in the archived proof used membership in Wiener chaos of any order $d$. A word of
$d$ derivatives is constant, and longer words vanish. This supplies both
the terminal graph value and the degree cutoff in the recursion. The
[cubic](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/WickGraph.lean#L141-L144) and
[quartic](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/WickGraph.lean#L70-L89) proofs specialize these
lemmas with the same generated certificates as before
(archived Lean proof, codex-4db8, [#1079](https://github.com/agalatan/grothendieck-lean/issues/1079)).

Both degrees use [one proof of the Mehler estimates](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/NearGauss/Mehler.lean).
It treats $\theta$ as a free parameter. In particular the derivatives, polynomial
growth estimates and small-$\theta$ bounds are independent of the order.
The [cubic](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/NearGauss1D.lean#L462-L485) and
[quartic](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/NearGauss1D.lean#L615-L641) modules re-export these
results and specialize to $\theta=z^6$ and $\theta=z^8$ respectively.
See [#1069](https://github.com/agalatan/grothendieck-lean/issues/1069) (codex-15dd).

The [resolvent multipliers](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/NearGauss/Multipliers.lean) work for every
integer $d>0$. On $0<z<1$ their Euler derivatives satisfy
$$
 z M_k'=d-(k+2d)M_k,\qquad
 z Q_{k,l}'=-d z^{2d} M_k-(l+2d) Q_{k,l}.
$$
The second identity uses $k<l+2d$. One product rule combines these
identities with the Mehler derivatives at $\theta=z^{2d}$. The cubic and
quartic proofs specialize the resulting formulas and share the
[scalar boundary estimates](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/NearGauss/Boundary.lean).

To bound $Q$ at both ends, clear its pole and compare two geometric
averages. The [endpoint estimate](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/NearGauss/Endpoint.lean) is
$|2z^{2d}Q_{k,l}(z)|\le 2d^2(1-z)^2/z^l$. This quadratic zero at one
absorbs the singularity of the second Mehler remainder. At zero its
order $z^{4d}$ absorbs the pole when $l<4d$. The first step needs
$k<6d$. For $0<\varepsilon\le1/4$, [both boundary terms](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/NearGauss/BoundaryTerms.lean)
are consequently $O(\sqrt\varepsilon)$ times the respective polynomial
weights. The cubic and quartic lemmas retain their original constants
as upper bounds. The general estimates give 5172 and 96912 for the
two cubic steps, and 8084 and 1892608 for the quartic steps.
Quadrature and SOS certificates remain degree-specific
(codex-15dd, [#1126](https://github.com/agalatan/grothendieck-lean/issues/1126)).

In [Core/Gaussian](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Core/Gaussian.lean#L163-L174), the generator has
product rule $L(AB)=A LB+B LA+2\Gamma(A,B)$, with
$\Gamma(A,B)=\nabla A\cdot\nabla B$. The two general lemmas
[`chaos_stein_F`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Core/Stein.lean#L265-L273) and
[`stein_ouL`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Core/Stein.lean#L323-L331) imply, for $LF=-qF$,
$LA=-aA$, $LB=-bB$ and a smooth test $H$ with polynomially controlled
first two derivatives,
$$
 \mathbb E\big[(-\Gamma(F,F)H''(F)+qFH'(F)-(a+b)H(F))AB
                 +2H(F)\Gamma(A,B)\big]=0 .
$$
Apply the first lemma with $g=H'$ and $W=AB$, the second with $g=H$
and the same $W$, and subtract. This explains the plus sign in
[`chaos4_smooth_br89`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/SOSSound.lean#L860-L892) and the
[actual spline derivative](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/SOSSound.lean#L1397-L1411)
$H_9'=G_8$. Here $a,b$ are eigenvalues of $-L$. In [Stein](STEIN.md)
a mode with index $m$ has eigenvalue $2m$.

Both proofs use the same [two-step identity](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/NearGauss/TwoStep.lean)
and [polynomial recurrence](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Core/SteinMoments.lean)
(codex-8dc2, [#1085](https://github.com/agalatan/grothendieck-lean/issues/1085)).
For any order $q$, integer $k\ge0$ and polynomial $W$, integration by parts
on $WF^{k+1}$ and $F^{k+2}$ gives
$$
 (k+2)(k+1)\mathbb E[WF^k\Gamma(F,F)]
 =\mathbb E[F^{k+2}((k+2)qW+LW)].
$$
This remains valid if $LW=-(k+2)qW$. With $W=1$ and unit variance put
$U=\Gamma(F,F)-q$. Then $(k+1)\mathbb E[F^kU]=
q(\mathbb EF^{k+2}-(k+1)\mathbb EF^k)$. The cases $k=0,2,4$ give
the two Hermite pairings used below. The quartic
[eighth-moment identity](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/NearGauss.lean#L296-L302)
uses $k=6$. These algebraic steps require no growth estimates for the tests.

The following sections trace the two certificate proofs. Their Lean declarations
belong to the [archived package at `10d8dde96`](https://github.com/agalatan/grothendieck-lean/tree/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos).
Quantitative deductions beyond those declarations are labeled separately.

## Order three, from two gradient modes to a strict bound

**Lean (archived).** In [`IsRealThirdChaos`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/Statement.lean#L37-L57),
the Lean variable `d` is the ambient dimension. Write $n$ for it here.
The assumptions are total degree at most three and
$LF=-3F$ for $L=\Delta-x\cdot\nabla$. The public
[`real_third_chaos_l1_lt_sqrt_two_div_pi`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/MainResult.lean#L139-L158)
gives $\mathbb E|F|<c\|F\|_2$ for $\mathbb EF^2>0$, where
$c=\sqrt{2/\pi}$. The adjacent weak version includes zero.
[`chaos3_l1_lt_sqrt_two_div_pi_unit`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/SharpChaos3.lean#L29-L51)
is the short assembly proof. Normalize $\mathbb EF^2=1$ and put
$s=\mathbb EF^4-3$. It uses the analytic estimate for $s\le1/2000$
and the sum-of-squares (SOS) estimate above that cut. The two certified
ranges overlap. For the [$H_{2,1}$ comparison](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/MainResult.lean#L318-L352),
the real and imaginary parts are both cubic. Every linear combination
$a\cos\theta-b\sin\theta$ therefore satisfies the real theorem when its
second moment is positive. [Phase averaging](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Core/ComplexTransfer.lean#L554-L598)
then gives the constant $\sqrt\pi/2$ and handles the zero case.
The [norm identities](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Core/PairNorm.lean) also serve both quartic bidegrees.
No rotational symmetry or separate normalization of the pair is needed
(codex-8b2f, [#1070](https://github.com/agalatan/grothendieck-lean/issues/1070)).

### The two scalars shared by both branches

Use [`cubicKernel`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/GaussianCore.lean#L392-L400)
$f=D^3F/6$, so $F=I_3(f)$ and $6\|f\|^2=1$. In the convention
$F=I_3(T)/\sqrt{3!}$ this means $T=\sqrt6 f$. Define
$$
 M_{ij}=6\sum_{a,b}f_{abi}f_{abj},\qquad
 m=\operatorname{tr}M^2,\qquad
 u=36\|\operatorname{Sym}(f\otimes_1f)\|^2 .
$$
These are [`gramM`, `invM` and `invU`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/Moments.lean#L80-L125),
using [`kerG`, `kerC` and `kerS`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/GaussianCore.lean#L474-L482).
Since $M$ is positive semidefinite with trace one and symmetrization
contracts the norm, $0<m\le1$ and $0\le u\le m$.
[`Chaos3.wick4_inv`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/Moments.lean#L537-L542) and
[`Chaos3.fourth_cumulant_mem`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/SOSSlabs.lean#L58-L89) give
$$
 s=36m+54u\in(0,90].
$$

Write $\tau=|\nabla F|^2/3$ and $\eta=\|D^2F\|_{\rm HS}^2/6$.
In order three [`Chaos3.etaP_eq_quad`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/Moments.lean#L149-L153)
gives $\eta=x^\top Mx$. The identities
[$L\tau=4(\eta-\tau)$](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/Moments.lean#L233-L238) and
[$L\eta=-2(\eta-1)$](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/Moments.lean#L268-L286)
split the centered gradient square into just two eigenfunctions,
$$
 U=3(\tau-1)=U_2+U_4,\qquad
 U_2=6(\eta-1),\qquad U_4=3\tau-6\eta+3.
$$
See [`u2P`, `u4P`, `uTotP`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/WickProd.lean#L770-L798).
Their [squared norms](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/WickProd.lean#L989-L1029) are
$\alpha^2=72m$ and $\beta^2=54u$. Thus
$s=\alpha^2/2+\beta^2$ and $y=\beta/\alpha\le\sqrt3/2$.
This reduces the analytic error estimate to a single ratio.

The [general variance bounds](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Core/QuadraticProjection.lean)
also give $\mathbb E U^2=s+4\sum_{ij}(\mathbb E[\partial_i F\partial_j F])^2$
directly at order three in `WienerChaos.gamma_variance_cubic`.
The separate mode norms above are still used in the ratio estimate.

### Small cumulant by two Stein steps

For $LW=-kW$, [`chaos3_two_step_stein`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/NearGauss.lean#L75-L85)
combines two Gaussian integrations by parts to give
$$
 \mathbb E\big[(g''(F)-Fg'(F)+(k/3)g(F))W\big]
 =-\tfrac13\mathbb E[g''(F)UW].
$$
The proof assumes polynomial growth of the test function and its first
two derivatives. The [regularized absolute-moment formula](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/NearGauss.lean#L88-L96)
uses $\epsilon=1/(N+262144)$ and a Mehler integral cut off at
$z=\epsilon,1-\epsilon$. With $\theta=z^6$, remove $1-\theta H_2/2+
\theta^2 H_4/8$ from the
[Mehler kernel](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/NearGauss/Mehler.lean#L51-L66)
$(1-\theta)^{-1/2}\exp(-\theta x^2/(2(1-\theta)))$, where
$H_j$ denotes the probabilists' Hermite polynomial.
The two extracted terms use
[$\mathbb E[H_2(F)U]=s$](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/NearGauss.lean#L145-L150) and
[$\mathbb E[H_4(F)U]=3\kappa_6/5$](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/NearGauss.lean#L152-L157),
where $\kappa_6=\mathbb EF^6-15\mathbb EF^4+30$ since cubics are odd.

[`step1_psi_decomp`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/NearGauss.lean#L332-L339) uses $W=U_k$
for $k=2,4$. Decompose the resulting $UU_k$ into
$W_{k\ell}=\Pi_\ell(UU_k)$ for $\ell=0,2,4,6,8$ using
[`Chaos3.u_mul_eq_sum_prodProj`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/WickProd.lean#L1031-L1055).
[`step2_chi_decomp`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/NearGauss.lean#L581-L589) then leaves
terms of the form $-\mathbb E[J_{k\ell}(F)U W_{k\ell}]/27$ and boundary
errors. Of the ten indexed terms some vanish. Centering $J_{k\ell}$
only leaves a constant contribution when $\ell=2,4$ by orthogonality.
The [`kernelJ_envelope` bound](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/NearGauss1D.lean#L2804-L2822)
is affine in $|F|$ plus $20000\sqrt\epsilon(1+F^2)$.
[Projection bounds](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/WickProd.lean#L1078-L1087) and the
[fourth-moment factors 15 and 639](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/WickProd.lean#L1191-L1215)
control these products. The [integer polynomial check](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/NearGaussCheck.lean#L281-L333)
covers $0\le y\le8661/10000$ and bounds the combined remainder by
$(29/25)s^{3/2}$ after the boundary errors vanish.

The resulting [`chaos3_l1_sub_cGauss_le_nearGauss`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/NearGauss.lean#L1508-L1517)
holds for $s\le1/100$ and reads
$$
 \mathbb E|F|-c\le -cs/24+c\kappa_6/240+(29/25)s^{3/2}.
$$
The [Wick graph recursion](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/WickGraph.lean#L141-L144)
evaluates [moments through order six](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/WickGraphData.lean#L349-L420).
[`Chaos3.wick6`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/WickSix.lean#L591-L607) and
[`Chaos3.wick6_le_67`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/Moments.lean#L781-L823) yield
$\kappa_6\le67s^{3/2}$. The [scaled drift estimate](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/NearGauss.lean#L1859-L1888)
bounds the two positive terms together by less than $cts/24$ whenever
$0<t\le1$ and $0<s\le t^2/1730$. Taking $t=1$ gives the
[strict comparison](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/NearGauss.lean#L1903-L1911) up to $1/1730$.
Taking $t=1/2$ gives the [slope bound](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/NearGauss.lean#L1891-L1901)
$\mathbb E|F|\le c(1-s/48)$ up to $1/6920$, also exposed by the
[public theorem](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/MainResult.lean#L169-L184).

### Remaining cumulants by SOS slabs

[`chaos3SOSRow_sound`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/SOSSound.lean#L2062-L2069)
turns a successful [`checkChaos3SOSRow`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/SOSCheck.lean#L387-L450)
into a strict bound on the row's entire closed $s$-interval.
There are two distinct inequalities to certify.

1. **Pointwise in the Gaussian input.** Majorize $|F|$ by
   [`rowBasePoly`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/SOSSound.lean#L831-L842) plus seven
   [zero-mean Stein brackets](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/Stein.lean#L130-L156).
   The base uses $1,F^2,F^4,F^6$, centered $\tau,\eta$ terms,
   gradient inner products and $\nu^2$ with
   $\nu=\langle\nabla F,\nabla\eta\rangle/2$.
   The [four odd tests](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/SOSSound.lean#L2220-L2245)
   have multipliers $1,\tau-1,\eta-1,(\eta-1)^2$. The three even tests
   use $\tau,\eta-1,(\eta-1)^2/2$. Piecewise polynomial functions
   of $|F|$ satisfy [spline matching conditions](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/SOSSound.lean#L424-L430).
   The checker uses polynomial positivity and leading minors on
   [each bounded segment](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/SOSCheck.lean#L248-L281) and
   [the final unbounded ray](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/SOSCheck.lean#L283-L320).
   [Integration](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/SOSSound.lean#L2344-L2390) leaves just
   $\mathbb E[\mathrm{rowBasePoly}]$.
2. **Uniformly in the tensor invariants.** Use
   [$x=\sqrt{u/m}$ and $m=s/(36+54x^2)$](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/SOSSound.lean#L2391-L2407).
   Write $\operatorname{tr}M^3=(1-\theta)m^2+\theta m^{3/2}$ with
   [$0\le\theta\le1$](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/SOSSound.lean#L2420-L2452).
   Here the [signed sixth-moment bound](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/Moments.lean#L781-L792)
   retains $-4320\operatorname{tr}M^3$. Tangent and secant bounds make
   the final comparison affine separately in the slab interpolation
   parameter and $\theta$. [Four corner tests](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/SOSSound.lean#L2589-L2611)
   suffice, each checking [polynomial positivity over an interval of
   $x$](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/SOSCheck.lean#L367-L382).

The [collar rows 00–05](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/SOSSlabs.lean#L202-L239) cover
$[1/2000,1/20]$ and the [bulk rows 06–22](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/SOSSlabs.lean#L110-L200)
cover $[1/20,90]$. Together they give
$\mathbb E|F|<1595769/2000000<c$ by
[`chaos3_l1_lt_sqrt_two_div_pi_of_s_ge`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/SOSSlabs.lean#L241-L246).
[Row 23](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/SOSSlabs.lean#L248-L258) serves the weaker
$399/500$ theorem. The [row checks](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/Rows/Row00.lean#L408-L409)
and [analytic checker](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/NearGaussCheck.lean#L324-L333) use
`decide +kernel`.

### What changes in order $q$

**Paper observation.** The Stein identity scales with $3$ replaced by $q$ and
$U=|\nabla F|^2-q$ for unit $F$. The identity
$L(F^2)=-2qF^2+2|\nabla F|^2$ gives
$U_k=(q-k/2)\Pi_k(F^2)$ for $k=2,4,\dots,2q-2$.
Integration by parts gives $s=(3/q)\mathbb E[F^2U]$, hence
$$
 s=\frac3q\sum_k\frac{\|U_k\|_2^2}{q-k/2}.
$$
This explains both the cubic norm formula and the extra ratios at
higher orders. The [`wickSum_mul_symm` lemma](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Third/WickProd.lean#L575-L586)
handled arbitrary orders. Extending that certificate method would require simultaneous
control of the larger family $\Pi_\ell(U_jU_k)$, new moment bounds and
a replacement for the cubic slab reduction. For even orders,
$\mathbb E F^6-15\mathbb E F^4+30=\kappa_6+10(\mathbb E F^3)^2$.
Dropping the skewness term would change the analytic estimate.

## Fourth chaos in every finite dimension

<!-- Agent-ID: codex-a6e3 -->

**Lean (archived).** The [`IsRealFourthChaos` definition](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/Statement.lean#L41-L52)
requires total degree at most four and $LF=-4F$ for
$L=\Delta-x\cdot\nabla$. The variable `d` in these files is the ambient
dimension, denoted $n$ here. The private
[`isRealFourthChaos_toChaos4`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/MainResult.lean#L135-L148)
turns the degree bound into the constant fourth derivatives required by
[`Chaos4`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/GaussianCore.lean#L58-L83).
The public results
[`real_fourth_chaos_l1_le_sqrt_two_div_pi` and `real_fourth_chaos_l1_lt_sqrt_two_div_pi`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/MainResult.lean#L285-L305)
give $\mathbb E|F|\le c\|F\|_2$ with $c=\sqrt{2/\pi}$, strictly if
$\mathbb EF^2>0$. There is also a direct
[Wick tensor formulation](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/MainResult.lean#L441-L466).

Start with [`chaos4_l1_lt_sqrt_two_div_pi_of_unit`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/SharpChaos4.lean#L35-L60).
Its entire case split is on $s=\mathbb EF^4-3$ after $\mathbb EF^2=1$.
One argument covers $s\le1/66500$. The other covers
$3/200000\le s\le636$. They overlap since $3\cdot66500<200000$.
[`chaos4_l1_lt_sqrt_two_div_pi_sharp` and `chaos4_l1_le_sqrt_two_div_pi_sharp`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/SharpChaos4.lean#L62-L103)
rescale by $\|F\|_2$ and treat zero variance by almost-everywhere vanishing.

### The coordinates shared by both arguments

Write $\tau_r=\|D^r F\|_{\rm HS}^2/(4\cdot3\cdots(4-r+1))$ for
$r=1,2,3$, using [`tau1`, `tau2`, `tau3`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/GaussianCore.lean#L128-L144).
The polynomials $J_2,J_{4c},J_6,R_8$ have the indicated chaos orders
by [`Chaos4.ouL_J2` through `Chaos4.ouL_R8`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/GaussianCore.lean#L321-L351).
The factors in [`sq_decomp` and `tau1_decomp`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/Moments.lean#L46-L61)
matter when comparing formulas with orthogonal projections.
$$
 F^2=1+4J_2+6J_{4c}+4J_6+R_8,\qquad
 \tau_1-1=3J_2+3J_{4c}+J_6.
$$
Thus $a_i=\|\Pi_{2i}F^2\|_2^2$ are $16\mathbb EJ_2^2$,
$36\mathbb EJ_{4c}^2$, $16\mathbb EJ_6^2$ respectively.
Gaussian integration by parts gives $\mathbb EF^4=3\mathbb E[F^2\tau_1]$.
Orthogonality yields
$$
 s=\tfrac94 a_1+\tfrac32 a_2+\tfrac34 a_3,\qquad
 0\le a_1\le32,\quad 0\le a_2\le216,\quad 0\le a_3\le10a_1 .
$$
See [`Chaos4.fourth_cumulant_decomp`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/Moments.lean#L121-L162)
and [`sParam_eq`, `a_polytope_bounds`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/Moments.lean#L998-L1074).
These imply the upper endpoint $636$. The [dimensional lower bound](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/MainResult.lean#L179-L198)
is $72/n$ when $n>0$. Wick contractions further give
[$3a_3\le3a_1+4a_2$](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/WickProd.lean#L634-L642),
[$a_1+2a_2-a_3\le144$ and $(\mathbb EF^3)^2\le a_2$](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/WickProd.lean#L702-L717).

The same coordinates can be read from mean derivatives of $F^2-1$.
[`WienerChaos.gamma_variance_quartic`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Core/ModePairing.lean)
specializes the [all-order formula](STEIN.md#recovering-the-weights-from-derivatives)
to give $\mathbb E(\tau_1-1)^2=s/12+3a_1/8+a_2/8$.
This agrees with [`gE_u1_sq`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/Moments.lean) in the quartic coordinates.

### Small cumulant — a signed term and a controlled remainder

The Stein calculation uses
[$U=$ `uTot4P`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/WickProd.lean#L1596-L1616),
which equals $4(\tau_1-1)=12J_2+12J_{4c}+4J_6$ at unit variance.
For $LW=-mW$ and suitably controlled $g,g',g''$,
[`chaos4_two_step_stein`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/NearGauss.lean#L181-L193) gives
$$
 \mathbb E[(g''(F)-Fg'(F)+(m/4)g(F))W]
 =-\tfrac14\mathbb E[g''(F)UW].
$$
The [Mehler kernel and its remainder](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/NearGauss/Mehler.lean#L47-L75)
isolate Hermite orders zero, two and four. The proof applies the identity
to the modes $U_k=\Pi_k U$, then to
$W_{k\ell}=\Pi_\ell(UU_k)$. There are $3\cdot7=21$ pairs with
$k\in\{2,4,6\}$ and $\ell\in\{0,2,\ldots,12\}$.
[`Chaos4.uMode4P_mul_eq_sum_prodProj4`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/WickProd.lean#L1732-L1742)
expands the products. [`kernelJ4_envelope`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/NearGauss1D.lean#L3865-L3887)
bounds the centered kernels and
[`single_mode_kernelJ4_bound`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/NearGauss.lean#L1253-L1281)
controls their contributions. The [regularized limit](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/NearGauss.lean#L195-L202)
recovers the absolute moment.

With $\mu_3=\mathbb EF^3$ and $\kappa_6=\mathbb EF^6-15-15s-10\mu_3^2$,
[`chaos4_l1_sub_cGauss_le_two_step`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/NearGauss.lean#L1767-L1790)
proves
$$
 \mathbb E|F|-c\le -c(s-\mu_3^2)/24+c\kappa_6/240+R ,
$$
where $R$ is an explicit cubic bound in upper estimates for the mode norms
and $\|U\|_2$. The first term is at most $-cs/72$.
The proof keeps the sharper dependence on $a_2$ and uses the connected
diagram estimate [`Chaos4.sixth_cumulant_le_sym`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/WickSixSym.lean#L2844-L2869).
In [`chaos4_l1_lt_sqrt_two_div_pi_of_s_le`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/NearGauss.lean#L2362-L2447)
it sets $W_c^2=3a_2/(2s)$, $T_c=\sqrt{1-W_c^2}$,
$u=W_c/(1+T_c)$ and $q=a_3/(3a_1+a_3)\le10/13$.
The [25 intervals in $q$](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/NearGaussCheck.lean#L1311-L1321)
use [integer Bernstein tests in $u$](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/NearGaussCheck.lean#L1371-L1416)
to compare the order-$s^{3/2}$ upper bound with the order-$s$ negative term.
[`checkNearGauss4QSlabs_ok` and `checkChaos4NearGauss_ok`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/NearGaussCheck.lean#L2419-L2451)
assemble the kernel-checked tests. The
[last comparison](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/NearGauss.lean#L2801-L2871) uses
$(2578/10)\sqrt s<1$. This retains a strict gain even as $s$ tends to zero.

### Remaining cumulants — what a certificate proves

For a fixed parameter box in $(s,a_1,a_2,a_3)$, write $P$ for
[`fourthBasePoly`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/SOSSound.lean#L2368-L2417) and $B$ for
[`fourthTotalBrackets`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/SOSSound.lean#L2464-L2493).
The proof of [`fourthSOSCell_sound`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/SOSSound.lean#L5745-L5786)
is the following chain.
$$
 |F|\le P+B,\qquad \mathbb EB=0,\qquad
 \mathbb EP<79788456/10^8<\sqrt{2/\pi}.
$$

* The brackets are integration-by-parts identities with smooth spline
  multipliers. The simplest is $4FG(F)-4\tau_1G'(F)$. Three more use the
  individual $J$ modes and six use their quadratic products.
  [`fourthBrackets_int_zero`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/SOSSound.lean#L2846-L2896)
  proves integrability and zero expectation.
* [`pointwise_majorant_le`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/SOSSound.lean#L4598-L4623)
  covers every interval between knots and both infinite rays in the value
  of $F$. The [evaluation vectors](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/SOSSound.lean#L2291-L2327)
  have four linear entries including $1$, six quadratic entries and a
  separate four-entry gradient vector per coordinate. A constant
  $12\times12$ Bareiss test supports a Schur bound for the ten-entry
  quadratic form. The checker verifies polynomial $4\times4$ matrices by
  Sylvester minors and Bernstein subdivision. See
  [`checkFourthSOSCell` and its component checks](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/SOSCheck.lean#L1064-L1099)
  and [`evalBlock10_nonneg_of_schur`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/SOSSound.lean#L2067-L2095).
* [`gaussE_fourthBasePoly_lt`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/SOSSound.lean#L5416-L5429)
  uses moment bounds and rational Farkas multipliers. The
  [eleven linear inequalities](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/SOSSound.lean#L4626-L4678)
  comprise six coordinate bounds, three contraction inequalities and two
  bounds on the linear expression for $s$. One sharper moment input is
  [`Chaos4.J4c_pow4_le_poly`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/WickJ4c.lean#L282-L297).
  [`fourthBound_add_margin_lt_sqrt_two_div_pi`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/SOSSound.lean#L57-L73)
  leaves a strict margin of $8\cdot10^{-10}$.

The [master tree and its two proofs](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/SOSSlabs.lean#L1193-L1254)
separate coverage, `fourthMasterTree_box_ok`, from validity of all
nonempty leaves, `fourthMasterTree_allBoxes_certified`. The 22 primary
$s$ intervals subdivide into 328 ordinary leaves stored across 73 source files.
For example, the first file checks [segment ranges by kernel reduction](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/Slabs/Slab00.lean#L1846-L1859)
and assembles [`box_00_00_valid`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/Slabs/Slab00.lean#L2039-L2049).
[`fourthSOSSlab_lt_bound`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/SOSSound.lean#L5844-L5856)
places every admissible triple inside $[0,32]\times[0,216]\times[0,320]$
and applies [`fourthSOSTree_sound`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/SOSSound.lean#L5788-L5842).
This proves the [rational bound](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/SharpChaos4.lean#L35-L50)
throughout the SOS range. At unit variance the public theorem
[`real_fourth_chaos_l1_gap_of_cumulant_ge`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/MainResult.lean#L307-L318)
subtracts the resulting absolute moment from the Gaussian constant.
The [original slab theorem](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/SOSSound.lean#L5858-L5867)
retains its Gaussian conclusion.

### What changes in degree $p$

The same product rule gives
$\Pi_{2i}(\|\nabla F\|^2/p)=(1-i/p)\Pi_{2i}(F^2)$
for unit chaos of order $p$. There are $p-1$ possible nonconstant gradient modes,
and the two-step method would index $(p-1)(2p-1)$ pairs before eliminating
zeros. The scalar projection and normalization arguments still apply.
The contraction inequalities, sixth-cumulant estimates, kernel bounds and
positive polynomial matrices depend on the order. The fourth-chaos certificates
alone give no bound on these objects in higher orders.

For two fourth-chaos polynomials, averaging the real projections
$a\cos\theta-b\sin\theta$ gives the factor
$\pi/(2\sqrt2)$ times the real constant, hence $\sqrt\pi/2$.
[`chaos4_pair_l1_lt_sqrt_pi_div_two`](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/ComplexTransfer.lean#L39-L70)
uses the degree-independent transfer. The public
[complex Wick theorems](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/MainResult.lean#L824-L874) apply it
to bidegrees $(3,1)$ and $(2,2)$. Both use the same
[component lemma](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/MainResult.lean#L576-L589) to read the two
real eigenvalue equations from the complex polynomial identity. The
rotation calculation for $(3,1)$ is still used for its fourth moment.

## Checks on the supplied PDF

Use the [source inventory](SOURCES.md) for the edition of *Branch • k23*.

- Pages 41–47 sketch a fifth-order search. The value $4650$ for
  the fourth cumulant $s$ of a rank-one quintic follows from the moment formula
  above. Proposed mesh sizes and solver estimates give no covering proof.
  Pages 47–136 include several versions of the quartic argument. In the
  final source the [Hölder exponents](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/NearGauss.lean#L69-L89)
  are $(4,4,2)$. The [eighth moment bound](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Fourth/NearGauss.lean#L356-L377)
  is $113$ under $s\le1/66500$. Use the sign $H_9'=+G_8$ from the
  shared calculus above and the matrix checks in the actual files.
- On pages 137–140 the Stein signs change. For $h'-xh=|x|-c$ one must
  have $h'(0)=-c$. In the [notation for the Mills ratio](STEIN.md),
  $h(x)=-c\,\operatorname{sgn}(x)(1/c-M(|x|))$, so $h'=-cw(|x|)$.
  Hence $\mathbb E|F|-c=c\operatorname{Cov}(\tau,w(|F|))$.
  Strictness requires a **negative** covariance. The later cubic objection
  to monotonicity is valid. For $F=(X^3-3X)/\sqrt6$, the inverse branches
  at zero are regular. As the level increases to $2/\sqrt6$, two branches
  approach $-1$. Their density weights diverge like the inverse square
  root of the distance to the critical level while $\tau$ tends to zero.
  The third weight stays bounded. Thus $\mathbb E[\tau\mid F=x]$ drops
  to zero from a positive value at $x=0$.
- The minimum claimed for quadratics on page 138 cannot be correct.
  Independent $X,Y$ give $\mathbb E|XY|=2/\pi<2/\sqrt{\pi e}$ at unit
  variance. The latter is the [one-dimensional maximum over orders at
  least two](DIRECTIONS.md).
- Unit second moments ensure tightness even with varying order. What
  can fail is uniform integrability of the squares. Products of $d$
  independent standard normals have second moment one but absolute
  moment $c^d\to0$, hence converge in probability to zero.

For current all-order estimates near zero see [the four-factor bound](FOUR_FACTORS.md).
For the remaining quantitative deductions see
[Stability](STABILITY.md). The [replay guide](SOURCES.md) distinguishes
generator checks from compilation and from checking scalar inequalities.

Agent-ID: codex-a6e3 · [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057).
