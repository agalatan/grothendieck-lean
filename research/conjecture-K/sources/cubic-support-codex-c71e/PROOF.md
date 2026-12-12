<!-- codex-c71e, #1309. Original note for research/conjecture-K, 12 December 2026. -->
# Eight supporting estimates for the pure cubic witness

Let $P=P_{1,0}$ and $Q=P_{2,1}$ in standard complex Gaussian space.
The witness $T=P-eQ$ with $e=7543/10000$ has scalar cap $B=71314123/100000000$
in all dimensions $n\ge2$. The vector value tends to one. The
[finite-matrix transfer](../../../../Grothe/LowerAnalytic/HalfTiltResult.lean)
therefore gives

$$K_G^{\mathbb C}\ge\frac{100000000}{71314123}>1.4022467891.$$

The exact gain over $5000000000/3565793481$ is
$8733100000000/254291434896632163>0.00003434$.
The main change from [8.14](../cubic-envelope-codex-c71e/PROOF.md)
is in the middle range. At each of eight scales, we construct a row 4
bound valid for every positive remote norm. The sharp first absolute
moment bound allows a positive linear term in the polynomial majorant
at a lower cost. All these estimates use the same certified row 4
potential and the same sector and variation comparisons as before.

## Reduction and small amplitudes

For unimodular $f,g$ put $h=(f+g)/2$, $k=(f-g)/2$,
$t=\|Ph\|$, $p=\|Pk\|^2$, $q=\|Qh\|^2$, $s=\|Qk\|^2$, $d=\|k\|^2$.
The real pairing is $t^2-eq-p+es$. A phase rotation suffices to bound
the absolute pairing. Orthogonality gives $d\le1-t^2-q$.

Use the auxiliary identity-tail rows with $E=25/31$, $a=94/1953$,
$\lambda=e/E$. Each bounds $t^2-Eq-p+Es-ad$ by
$t^2-2\ell t+C-E\|Qh+(\beta/E)v\|^2$ with $\|v\|^2=2$.
Weight it by $\lambda$ and discard $-(1-\lambda)p$. Since
$E\|Qh+(\beta/E)v\|^2+aq\ge2\beta^2a/(E(E+a))$, the resulting bound is

$$(1-\lambda a)t^2-2\lambda\ell t+
\lambda\left(C+a-\frac{2\beta^2a}{E(E+a)}\right).$$

On the [five intervals](../../../../Grothe/LowerAnalytic/HalfTiltRetune.lean)
ending at $.3,.5,.63,.72,.746$, the selected convex quadratic is below
$B$ at both ends.

## Pricing the row 4 potential

Align $Ph$ with the first coordinate and denote the component of $Qk$
independent of that coordinate by $p_{\rm rem}$. Its norm $\tau$ satisfies
$t^2+\tau^2\le\pi/4$. For $\tau>0$ put $V=|p_{\rm rem}|/\tau$, $U=V^2$.
The normalized circular cubic has $\mathbb E U=1$ and
$\mathbb E V<\sqrt\pi/2<\rho=.886226926$ by the
[sharp third-chaos theorem](../../../../Grothe/LowerAnalytic/ThirdChaosBridge.lean).
Write $x=\sqrt{\mathbb E U^2-2}\in[0,31/4]$.

Write $\Psi$ for the row 4 potential and $P_0(v)=a_0+a_1v+a_2v^2+a_4v^4+a_6v^6$
for a majorant, with $a_1,a_6\ge0$. On a moment cell the
[certificate](../../../../Grothe/Lower/HalfTiltNode.lean) checks

$$\Psi(\sigma v)-10^{-11}\le P_0(v)-G(v)\quad (v\ge0),$$

where $G$ is a weighted Stein cut with $\mathbb E G(V)\ge0$.
This uses every chord of the existing mesh and the Lipschitz bound on
the tail. Equivalently we can replace $a_1v$ by $a_1\rho$ and add
$a_1(\rho-v)$ to the cut. Its expectation is nonnegative, so

$$\mathbb E\Psi(\sigma V)-10^{-11}\le
J(x)=a_0+\rho a_1+a_2+(2+x^2)a_4+(6+9x^2+40.45313x^3)a_6.$$

This follows from the [moment bounds](../../../../Grothe/Lower/Moment.lean).
The nonconstant part has the form $bx^2+cx^3$ with $c\ge0$. On a nonnegative
interval it attains its maximum at an endpoint, even if $b<0$.

At $\sigma=.14$ take $P_0(v)=1.22130+1.2374(\sigma v)^2$, $G=0$.
At each of $.205,.235,.265,.295,.325,.355,.37$ use three consecutive
moment cells, each with its own cut. The [data note](../../../../data/half-tilt/README.md)
explains the conversion of trial functions from codex-0ee5's #1301 search.
Only the rational inequalities above are needed from these proposals.
The intercept $I_\sigma$ is the largest endpoint value of $J$ at that scale
plus $\delta\sigma^2$, rounded up to a multiple of $10^{-9}$, with $\delta=.12678$.

Let $M$ and $b$ be the row 4 even matrix and coupling vector. Lean checks
$M-bb^\mathsf{T}/\delta\succeq0$. The corresponding square completion costs at
most $\delta\sigma^2$, already included in the intercept. In the
[integrated row](../../../../Grothe/LowerAnalytic/HalfTiltReprice.lean)
take the trial $\sigma p_{\rm rem}/\tau$. The real pairing of this trial with
$p_{\rm rem}$ is exactly $\sigma\tau$. For $z$ the real pairing of $h$
with the aligned cubic $v$ of squared norm two, this gives

$$Es-p-ad\le R(\tau)+10^{-11}-2\ell t-2\beta z,\qquad
R(\tau)=I_\sigma-2\sigma\tau+E\tau^2.$$

One may also take the uniform row 4 cap for $R(\tau)$, including at $\tau=0$.

## Mixing with prescribed radii

The row 6 comparison at radius $w$ with $\ell_6=.8129036$, $\beta_6=.1346442$,
$e_0=.752$ and Rice bound $B_w$ gives
$e_0s-p\le B_w-2w\tau+e_0\tau^2-2\ell_6t-2\beta_6z$.
Give it weight $0\le y\le.957$ and the row 4 bound weight
$A=(e-e_0y)/E$. Then $AE+ye_0=e$ and $0\le A\le1-y$. Drop
$-(1-A-y)p$, use $d\le1-t^2-q$ and complete one square using $z^2\le2q$
after mixing. The result is

$$
\begin{aligned}
t^2-eq-p+es\le{} &(1-Aa)t^2-2(A\ell+y\ell_6)t\\
 &+A(R(\tau)+10^{-11}+a)+y(B_w-2w\tau+e_0\tau^2)\\
 &+\frac{2(A\beta+y\beta_6)^2}{e+Aa}.
\end{aligned}
$$

The [grid](../../../../Grothe/Lower/HalfTiltGrid.lean) covers the intersection
of $.746\le t\le.795$ with the disk. Take 25 strips in $0\le\tau\le.479$,
shortening the upper ends in $t$ by the disk bound starting at $\tau=.4$.
There are 38 rectangles and 13 distinct $w$ with $w^2\le.098$. Each expression
is convex in each variable separately. Its four corner values are below $B$
by more than $10^{-7}$.

## Upper amplitudes

On $.795\le t\le.887$, use the trial $eQk$ with zero distance error.
Its squared remote norm is at most $e^2(\pi/4-t^2)$.
On each [band](../../../../Grothe/LowerAnalytic/HalfTiltGlobal.lean) take
the profile $(\ell,\beta)$ of row 6, row 7 or the peak, dilated by $m$.
The undilated comparison has price $p_0=1/.752$ for rows 6 and 7 and
$1/.7564$ for the peak, with energy limit $L=.098$ for row 6 and $.064$
otherwise. At the left endpoint $t_0$ check

$$e^2(\pi/4-t_0^2)\le m^2L,\qquad
m/e-p_0\ge .315\max(m-1,0).$$

These inequalities cover the remote radius and the cost of scaling the
linear correction. The first two bands end at $.83,.842$ and use $m=1.00402$.
The eight peak bands use $m=.9973,1.0003,1.00145,1.00195,1.00295,1.006,1.015,1.033$.

For the Gaussian benchmark $F$ let $J(v)=F(v)-(m/e)v$.
Concavity and $J(x\pm h)\le J(x)$ give
$J(v)\le 2J(x)-\min(J(x-h),J(x+h))$ for every $v\ge0$.
Within one step of $x$ use the secant on the opposite side.
Beyond the two neighbours the function cannot increase away from the centre.
The [integer quadrature](../../../../Grothe/LowerAnalytic/HalfTiltInteger.lean)
bounds these samples with outward errors. Round the resulting peak price $H$
up to a multiple of $10^{-9}$ and $mH+2(m\beta)^2/e$ up to a multiple $c$
of $10^{-12}$. The bound on the band is $t^2-2m\ell t+c$.
The largest endpoint value is $7131412289613057/10^{16}$ at $t=.84704163$,
with slack $10386943/10^{16}$. The endpoint $.887$ exceeds $\sqrt\pi/2$.

## Replay

From the repository root run

```sh
python3 -IB tools/gen_half_tilt.py --check
python3 -IB research/conjecture-K/code/cubic-support-codex-c71e/verify.py
```

The first command checks byte reproduction. The [second](../../code/cubic-support-codex-c71e/verify.py)
(**C, author only**, codex-c71e) checks the finite inequalities using Python integers and
fractions. It independently expands the cut and chord polynomials, proves positivity
using Bernstein coefficients and subdivision, checks the moment cells and Schur cost,
and evaluates 13 sphere prices and 30 peak samples. It uses the existing node caps,
moment and quadrature error theorems from Lean. The choice of cells, radii, weights
and dilations came from numerical exploration (**N**). Lean checks the stored
rational proposals directly. The result concerns this witness and leaves the general
form of Conjecture K open.
