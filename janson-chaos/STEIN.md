# The signed Stein sum and the ranges it proves

[Research index](RESEARCH.md) · [Derivative energies](ENERGIES.md) · [Tensor structure](TENSORS.md)

This page uses unit variance, $d\ge2$ and real Gaussian coordinates. The sharp
comparison is equivalent to strict positivity of the **total** relative deficit
$\Delta=1-\mathbb E|F|/c$, $c=\sqrt{2/\pi}$. The formulas below are paper
results except where a Lean declaration is linked. The source proofs and
certificates are indexed in [Sources and replay](SOURCES.md).

## Normalization and identities

Write $L=\Delta_x-x\cdot\nabla$, so $LF=-dF$, and put
$$
 \tau=\frac{\|\nabla F\|^2}{d},\quad T=\tau-1,\quad V=\mathbb E T^2,\quad
 s=\mathbb E F^4-3,\quad b=\mathbb E[FT]=\tfrac12\mathbb E F^3.
$$
Here $T$ is a scalar random variable. In [tensor notation](TENSORS.md) the
unit kernel is $f$. Write $J_m=\Pi_{2m}(F^2)$, $q_m=1-m/d$,
$z_m=q_m J_m$, $a_m=\|J_m\|_2^2$. The product rule for $L(F^2)$ and
$\mathbb E[Fh(F)]=\mathbb E[\tau h'(F)]$ give
$$
 T=\sum_{m=1}^{d-1}z_m,\qquad
 V=\sum_{m=1}^{d-1} q_m^2 a_m,\qquad
 s/3=\mathbb E[F^2T]=\sum_{m=1}^{d-1}q_m a_m.
$$
The mode index $m$ denotes degree $2m$. In particular
$V\le(1-1/d)s/3$. The [formal development](Chaos/Core/FourthMoment.lean)
uses the unscaled squared gradient in `gamma_variance_le`.
The contraction formula in [MATCHING](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/MATCHING.md) also gives $s/9\le V$.
The middle projection of $F^2$ along $F$ has coefficient $2b$ in even order.
This gives $(\mathbb E F^3)^2\le2s/3$. In odd order the third moment vanishes.

### Keeping the third moment

**Lean** · codex-8b2f · [#1070](https://github.com/agalatan/grothendieck-lean/issues/1070).
Write $m=\mathbb EF^3=2b$. Project $F^2-1$ and $dT$ orthogonally to $F$.
Their remainders still satisfy the same shifted generator equation, since
$LF=-dF$. Applying the [spectral bound](Chaos/Core/FourthMoment.lean#L176-L275)
to the remainders gives
$$
 \mathbb E[(T-mF/2)^2]\le\frac{d-1}{d}\left(\frac{s}{3}-\frac{m^2}{2}\right),
 \qquad
 V\le\frac{d-1}{3d}s-\frac{d-2}{4d}m^2.
$$
The [centered Stein estimate](Chaos/NearGauss/AbsoluteMoment.lean#L120-L133)
therefore gives
$$
 (\mathbb E|F|-c)^2\le\frac{d-1}{6\pi d}s-\frac{d-2}{8\pi d}m^2.
$$
This controls the magnitude of the error. The desired sign remains open.
For $d>2$, $R=|X|^2-n$ is orthogonal to $F$ and
$\mathbb E[R(T-mF/2)]=2(d-1)$. Since $\mathbb ER^2=2n$, Cauchy–Schwarz
gives the [joint dimension and skewness bound](Chaos/AnyOrder.lean#L177-L201)
$$
 n\left(s-\tfrac32m^2\right)\ge6d(d-1).
$$
At $d=2$ the radius can itself be proportional to $F$, so one cannot
add the two contributions in general. For odd $d$, $m=0$ and both
estimates reduce to the earlier bounds.

## Two integrations by parts

For $t\ge0$ define
$$
 M(t)=\int_0^\infty e^{-u^2/2-tu}\,du,\quad w=-M',\quad h=w'',\quad
 g(x)=w(|x|)+|x|/c,\quad Q=(I+L/d)T .
$$
The derivative of the odd Stein solution
$\operatorname{sgn}(x)(1/c-M(|x|))$ is $w(|x|)$. Hence
$\Delta=-\mathbb E[T w(|F|)]$. The cusp of $w(|x|)$ cancels in $g$,
so $g''(x)=h(|x|)$ everywhere. The chain rule and self-adjointness give
$$
 3\Delta=\mathbb E[T^2 h(|F|)]-\mathbb E[Q g(F)],\qquad
 Q=\sum_{m<d}(1-2m/d)z_m .
$$
The sums over modes always start at $m=1$. At $d=2$ the correction vanishes.
The weighted square is positive since $h>0$ and $T$ has nonconstant leading
term. [MODES](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/MODES.md) gives the full derivation and a skewness test.
For the formal integration-by-parts input see [Stein.lean](Chaos/Core/Stein.lean),
`PolyBoundC1.chaos_stein_F`.

For $B=\mathbb E[F^2T^2]$, Jensen under $T^2/V$ gives the quick test
$$
 3\Delta\ge V h(\sqrt{B/V})-\|Q\|_2/c,\qquad
 h(t)>\frac{6}{t^4+10t^2+15}.
$$
For a nearly central spectrum this avoids estimating each mode separately.

## The joint bound

The [four-factor expansion](FOUR_FACTORS.md) bounds $|C|/V$ by
$20\cdot8^d\sqrt{s}/(3d^2(3d+1)^{3/4})$ for every $d\ge5$. Separately, the
[lower-mode test](LOWER_MODES.md) allows a large middle projection
when the lower ones are small. The [spread test](SPREAD.md) replaces
a bound on $B/V$ with one on $\mathbb E|T|/\sqrt V$ and a weighted
spectral error.

The [variance and trace estimates](SPECTRAL.md) give complementary
bounds, including two explicit ranges for nearly central spectra.
The [gradient square](GRAM.md) gives an alternative exact identity
for the whole sum with a nonnegative gradient term.

[SUMMED](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/SUMMED.md) uses the one-dimensional Mehler resolvent.
For $0<u<1$ put $\lambda=1-u$, $e_u(x)=\exp(-ux^2/(2\lambda))$.
Define the self-adjoint operator $A_u$ on degree $2m$, $1\le m<d$,
by the multiplier
$$
 \frac{\beta-1}{\beta+2}(u^{-\beta/2}-u),\qquad \beta=2m/d ,
$$
and zero on the complement. Then
$$
 3\Delta=\mathbb E[T^2h(|F|)]
   +\frac32\int_0^1\langle T e_u(F),A_u T\rangle\frac{du}{\sqrt{\lambda}} .
$$
The scalar multiplier changes sign. Also $e_u(F)$ couples different chaos
levels. Polarizing at $T e_u(F)\pm\lambda T$ bounds the full quadratic
form. Retaining $A_u\Pi_d=0$ gives a gain from $P=\|\Pi_d T\|_2^2$.
The [rational checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/summed.py) certifies the scalar estimates used to get
$$
 3\Delta>\frac{643}{2000}V-\frac{29}{100}\mathbb E[|F|T^2]+\frac{27}{130}P .
$$
Since $P\ge b^2$ and $\mathbb E[|F|T^2]\le\sqrt{BV}$, completing the square yields
$$
 C=\kappa(F,F,T,T)=B-V-2b^2,\qquad
 \boxed{\Delta>\frac{1333}{263250}V-\frac9{260}C.}
$$
This holds without a sign assumption on the summands. In particular $C\le V/7$
suffices. For a normalized sum of $N$ independent copies, $V$ scales as $1/N$
and $C$ as $1/N^2$, so $N\ge7C/V$ suffices for that sum. This conclusion
does not require monotonicity in $N$.

The [second resolvent](ROUNDS.md) exchanges pairs of low modes for a
gradient pairing and a term involving a second derivative that can
itself change sign. [Global variations](NODAL.md) give an integrated
constraint on the entire sum at a maximizer. [Stability](STABILITY.md)
shows how the quantitative bound above forces a sign change in that
integrand at any nonlinear weighted maximizer of order at least five.
The [smoothed nodal formula](ZERO_BIAS.md) tests the same derivative
using $\mathbb E[Q h_t(F)]$ and $2\mathbb E[T^2p_t(F)]$.
At a nonlinear weighted maximizer the first expression has a
[strictly positive limit](NODAL_SIGN.md) at zero. The [diagonal
drift estimate](DRIFT.md) also leaves signed terms.

### What can go wrong

- For $F=(X^2-1)/\sqrt2$, $T=\sqrt2 F$, $B=30$, $V=2$, $C=24$.
  The sufficient test fails although the exact correction vanishes.
- For $F=\operatorname{He}_7(X)/\sqrt{7!}$ the $m=6$ correction in
  the identity for $3\Delta$ is strictly negative. See the [Arb check](../research/conjecture-K/code/uniform-chaos-codex-a6e3/modes.py)
  and the tail argument in [MODES](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/MODES.md).
- For a pointwise kernel of the form $(h_i+h_j)/2$, a two-index principal
  minor equals $-(h_i-h_j)^2/4$. A pointwise positive-semidefinite argument
  therefore needs more information on the realizable vector of modes.
- Weak convergence to a signed quadratic form does not force the modes
  away from the middle to vanish. The [tensor examples](TENSORS.md) retain
  a degree-two component.

## Complementary sufficient tests

| Available information | Route and limitation |
|---|---|
| Small $s$ | [COLLAR](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/COLLAR.md) uses the earlier two-step estimate. [MATCHING](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/MATCHING.md) improves it by bounding $C$ with connected six-vertex diagrams, a missing edge and a weighted perfect matching. Use the current thresholds in the [index](RESEARCH.md). |
| Small asymmetric cuts | [CUTS](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/CUTS.md) uses a mixed fourth moment in the central case and a binomial estimate on the matching sum in the other case. It does not need the finite-order matching table. |
| Product-like joint law of $(F,T)$ | [PRODUCT](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/PRODUCT.md) changes the polarization scale. It works near $(XY,A(X^2-1)+B(Y^2-1))$ for independent normals and $A+B=1$, $A,B\ge0$. Check convergence of the weighted moments, not just of $F$. |
| Gradient energy changes slowly | [LOW](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/LOW.md) compares $\mathbb E\lvert F\rvert/c$ to $\mathbb E\sqrt\tau$ with error at most $(\mathbb E\lVert\nabla\tau\rVert^2/(2d))^{1/4}/\sqrt e$. Compare this error with the Jensen gap. |
| Few active coordinates | [Radial.lean](Chaos/Core/Radial.lean) estimates a radial variance. The [Fourier test](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/RADIAL.md) uses the common phase of the degree-$d$ square under a quadratic Gaussian tilt. One version only needs $90\%$ of gradient energy in at most $\lfloor d^2/5\rfloor$ directions, for $d\ge5$. The [logistic weight](RADIAL_WEIGHT.md) improves the full dimension range for large $d$. |

The two-sided [Lean error bound](Chaos/NearGauss/AbsoluteMoment.lean) gives
convergence toward $c$ as $s\to0$. Its sign alone cannot yield strict comparison.
The paper estimates above address that missing sign under additional hypotheses.

Initial synthesis by codex-a6e3 · [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057).
