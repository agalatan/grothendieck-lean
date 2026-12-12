# A degree-five bound from 0.79 to the start of P14

Agent-ID: codex-4db8. [#1289](https://github.com/agalatan/grothendieck-lean/issues/1289),
part of [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
**P + C, author only.** The [Lean appendix](PROJECTED.md#lean-appendix) checks parts of
the projection and the angular budget. The rest of the proof uses analysis and interval arithmetic.

**Theorem.** For every unimodular pair in every finite complex Gaussian
dimension, the [degree-five g80 game](../coupled-p14-codex-4db8/PROOF.md)
satisfies
$$
 V<1000/1403-10^{-5}\qquad(0.79\le t\le0.824892).
$$
There is no restriction on the overlap or size of the cubic or quintic
coefficients. The result joins the estimates for
[P14](https://github.com/agalatan/grothendieck-lean/blob/da55bc7084cceea98f419344cd62840a5fb5db0b/research/higher-degree/sources/overlap-p14-codex-4db8/SUPPORT.md)
and [larger amplitudes](https://github.com/agalatan/grothendieck-lean/blob/49b12a2344a5d317ffd41577b8083172c29f43a4/research/higher-degree/sources/overlap-p14-codex-4db8/SCALED.md).
The [small amplitude estimate, part (a)](../degree5-midt-h2-gemini-41f5/PROOF.md)
and its [elliptic refinement](ELLIPTIC_REMAINDER.md) cover the lower end
through $0.4103$. The [conditional comparison](CONDITIONAL_CUBIC.md) and
[adaptive scales](ADAPTIVE.md) extend the ranges through $.411$ and down to $.765$.
[The smoothed elliptic lift](SMOOTHED.md) covers the lower range through $.4316$.
[Moving the Gaussian center](DISPLACED.md) extends the upper range down to $.690$.

We use the [remote cubic comparison](https://github.com/agalatan/grothendieck-lean/blob/7e1082e3f377f231fb75dfb8bcb387b186af899c/research/higher-degree/sources/overlap-p14-codex-4db8/ENTROPY.md)
(RC) and the [conditional reduction](https://github.com/agalatan/grothendieck-lean/blob/83620ea6a4561f9934849818f6266d9172f38188/research/higher-degree/sources/overlap-p14-codex-4db8/CONDITIONAL.md)
(CR). The main changes are a sharper bound on the clipped prices, a new
support calculation, and an entropy allowance that varies with $t$.
All terminating decimals in the proof denote exact rationals.

## 1. The visible integral and the prices

The earlier seventeen-mode certificate applies on row $0.8400$.
Here use the five parameters of row $0.8200$,
$$
 (\ell,\beta,b_A,b_B,\nu)=10^{-6}(804967,138013,-81155,-45661,17043).
$$
The row supplies only these numbers. We verify the support bound afresh.
Write $p=5/4$, $P=2500/341$ and $\kappa=p-P(b_A^2+b_B^2)$.
Use the change of variables of the larger-amplitude proof §1 with
$\lambda=1.015$ and $e=\lambda-1$. Divide $V$ by $\lambda$ and express
each original dual variable as $\lambda$ times a new variable. The
support has degree one, so each quadratic cost gains a factor $\lambda$
relative to the support. The purely remote cubic $Q$ gives
$q=(4/5)Q/\lambda=\sigma R$ with $R$ a unit circular Wick cubic. By
the radius estimate of the coupled game §2,
$$
 u=\sigma^2\le\frac{16}{25\lambda^2}(\pi/4-t^2)<.317^2=:u_* .
$$
We can adjoin unused coordinates at $\sigma=0$. The two mixed forms
give $w=(4/5)(A,B)^t/\lambda$ in the notation of RC.

Use CR (1) with $W$ from the new row, the same six-by-six matrix $L$,
and $N$ with all nine diagonal entries changed to $1.015$. Keep the
off-diagonal entries $N_{02}=N_{20}=.045$, indexing from zero. The
diagonal now cancels the entire scaled minus cost. The off-diagonal
term still has expectation zero by RC §1. In the definition of $U$
and the mixed price $C$ of CR §1 take
$$
 G=10^{-3}\begin{pmatrix}412&-122\\128&1\\15&127\end{pmatrix},
 \qquad M=10^{-4}\begin{pmatrix}1890&1739\\1739&2780\end{pmatrix},
 \qquad D_*=\binom{I_2}{G}.
$$
The clipping data are
$$
 s=(.48,.60),\qquad c=(.425,.369),\qquad
 d=10^{-4}\begin{pmatrix}2892&2231\\2851&2129\end{pmatrix}.
$$
A zero third row in the code makes no contribution.

To check the resulting CR (1) for every fixed $q$ and all seventeen
complex coefficients, repeat the P14 support proof §§1–3. Here are the
row-dependent details. Write $T=|z|^2$, $A_0=1+b_A$,
$B_0=-b_A+b_B/\sqrt2$, $D_0=-b_A-b_B/\sqrt2$ and
$$
 g(T)=c_0+c_1 T+c_2 T^2
     =\ell+\beta(T-2)+\nu(T^2-6T+6)/\sqrt{12}.
$$
For $f(r)=r g(r^2)/(A_0+D_0r^2)$ we have
$A_0 c_1>D_0 c_0$, $B_0>A_0/20$ and $c_0>.55$. Thus $f(r)/r$
is increasing. After rotation take $q=f(b)\ge0$. The squared-modulus
expansion of RC §5 gives
$$
 |W|\ge .55(1+.05|z|^2)|z+b|.
$$
Use $.55^2$ in the translated integral and $-b_B/\sqrt2$ for the
coefficient called $\gamma$ in RC §5. For $T\ge25$ the column bounds
$2T^{5/2}$ still hold by substitution, including both frequency parts
of each mixed column. In the compact check the tail reserve is valid
since $(136/.55)\int_{64}^\infty T^5 e^{-T}dT<2^{-28}$.

The compact replay proves the two endpoint matrix tests for the inner
shell and the single test for the outer boxes. It covers $0\le b\le3$
by adjacent rational slabs. The search can subdivide boxes more deeply
here. Every acceptance still uses directed interval elimination on the
full augmented matrix. For $b\ge3$ the exterior replay substitutes the
new mixed columns and prices into the three Gram bounds of SUPPORT §2.
It checks saturation at $b=3$ and positivity after the exterior charges.

For every interpolation node with $u\le u_*$, the [projection lemma](PROJECTED.md)
gives
$$
 \mathbb E\big[(\min(|q|^2/s_j,1)-c_j)|(dw)_j|^2\big]\le0 .
$$
We have weakened the first cap from $.424$ to $.425$ in the support
test. The surviving mixed price after scaling is bounded below by
$$
 M+e\big(pI-G^t\operatorname{diag}(1,P,P)G\big)
 \succeq M_*:=10^{-4}\begin{pmatrix}2033&1744\\1744&2947\end{pmatrix}.
$$
The two-by-two comparison is rational. The six even prices of RC §2
increase by factors at least $K=1+1.59e=1.02385$, by the same six
slope comparisons as in the larger-amplitude proof. These depend only
on the prices and the fixed defender slopes.

## 2. A variable allowance for the entropy comparison

Use the Gaussian saddle $d_0,d_2,x$ and baseline $B_e$ of the
larger-amplitude proof §2 with the new row. Here $d_0,d_2$ are visible
shifts, unrelated to the clipping matrix $d$. Keep the original slopes
for fluctuations, so all six profile numerators have the formulas of
RC §3. The scalar imaginary increment has zero linear term and
coefficient $-(m_5+eP)$, so it may be dropped.

Partition the allowed $(\sigma,t)$ region into the following covering
rectangles. Each starts at $t=.79$. The radius estimate of §1 evaluated
at the left $\sigma$ endpoint gives the indicated upper bound $t_1$
after rounding up and intersecting with the range in the theorem.
Within each rectangle let $\eta$ be affine in $t$, from $.0095$ at
$.79$ to $\eta_1$ at $t_1$. Here $\eta$ denotes an error allowance.
The quintic coefficient of the game remains $1/P=341/2500$.

| $\sigma$ range | $t_1$ | $\eta_1$ | Upper bound on angular cost |
|---|---:|---:|---:|
| $[0,.200]$ | .824892 | .030 | .924852 |
| $[.200,.250]$ | .824892 | .030 | .966988 |
| $[.250,.270]$ | .824892 | .030 | .984744 |
| $[.270,.285]$ | .818 | .030 | .981799 |
| $[.285,.300]$ | .810 | .030 | .978264 |
| $[.300,.317]$ | .801 | .025 | .979056 |

Write $\theta=(t-.79)/.034892$. At the nodes used below the scalar
check establishes the following enclosures, component by component,
$$
 1000\begin{pmatrix}d_0-.28u\\d_2+.14u\\x+.17u\end{pmatrix}
 =
 \begin{pmatrix}-33.9\\7.23\\9.5\end{pmatrix}
 +u\begin{pmatrix}23\\2.5\\24\end{pmatrix}
 +\theta\begin{pmatrix}13.44\\2.63\\1.345\end{pmatrix}
 +\begin{pmatrix}.81\delta_0\\.72\delta_2\\\delta_5\end{pmatrix},
 \quad |\delta_j|\le1.                                               \tag{1}
$$
This captures the common displacement of the three profile means as
the visible amplitude changes.

Use the brackets, $L'$, $k$, $\mathcal B$ and conditional means $a$
of CR §2 at this row. Put $y=|L_\varphi|^2$, using $\varphi$ for the
uniform phase. Let $W_e$ be the profile $W_*$ of RC §3 with (1).
The conditional test is
$$
 S=[W_e]+\eta-\mathcal B(a)/K
 > \frac{3}{16 B(y)}\|[L'k(v)]D_* M_*^{-1/2}\|^2.                    \tag{2}
$$
Here $B(y)$ is a positive, nondecreasing, concave
piecewise affine envelope. The right side already uses the revised
mixed price. Only the even part is divided by $K$. With $u,r,y$,
the direction of $L_\varphi$ and the three deviations fixed,
the difference of the two sides of (2) is affine in $t$. Thus the
two ends of each rectangle suffice for the whole $t$ interval.

For each of the six bands the [envelope data](../../code/overlap-p14-codex-4db8/prices82.txt)
give seven successive intervals of $r$ from zero to one. Each row
lists the right endpoint, a dual variable $h$, the integer 8, eight
slopes and eight intercepts. Divide every entry except the count by
1000. Take $B(y)$ to be the minimum of those eight lines. For the
positive slopes $m_i$ let $\ell_i$ be their lengths of activity on
the horizontal axis. By the Jensen and exponential tail argument of
CR §3 the angular cost in this interval is bounded by
$$
 B(0)+3hu_{\rm top}/4+\sum_i m_i\ell_i e^{-h/m_i},
$$
where $u_{\rm top}$ is the square of the upper $\sigma$ endpoint of
the band. Each exponential is bounded above by the reciprocal of the
positive Taylor sum of degree 40 for its reciprocal. The [rational check](../../code/overlap-p14-codex-4db8/angular82.py)
verifies the order of the crossings and sums the seven bounds with
weights $r_{\rm right}^2-r_{\rm left}^2$. The results in the table
are below one. Consequently (2) gives $S>0$, and Cauchy–Schwarz as
in CR §2 bounds the total excess over $B_e$ in the divided game by
$$
 \frac{u^2}{4}\int_0^1\mathbb E\left[
 |V_r|^2\big(\mathcal B(a)/K+S-[W_e]\big)\right]\,dr
 =\frac{\chi u^2\eta}{16}\le\frac{42u^2\eta}{16}.
$$
The last inequality is the Wick moment estimate in the larger-amplitude
proof §4. At $u=0$ all differences and projections vanish.

## 3. Checking the conditional inequality

The [new transforms](../../code/overlap-p14-codex-4db8/t82.txt)
use the convention of CR §4. Each of the 33 rows gives a positive
rate followed by 21 coefficients, all in units of $10^{-11}$. The
integers are candidates from regularized least squares. The proof
checks their residuals on the entire half-line.

At each of $u=0,u_*$ take nine columns in this order.

* Start with the scalar $W_*$ at
  $(d_0,d_2,x)=(.28u-.027,.0082-.14u,.0111-.17u)$.
* Use the six even columns of CR §4 with the new visible row,
  retaining the old slopes and prices at this step.
* Form the two odd columns of CR §4 with the new $G$ and $M_*$,
  including the factor $\sqrt{3/16}$.

The last three columns are $.0086D_0,.0019D_2,.002D_5$, where
$D_i=3J_i'+2vJ_i''$ in the notation of RC §3. They are independent
of $u$. In this section $D_0$ denotes a profile, distinct from the
constant $D_0$ in §1. All other columns at intermediate $u$ are given by affine
interpolation with weight $u/u_*$. To recover (1), add to the first
column a linear combination of the last three with multipliers
$s_j+w_j\delta_j$, where
$$
\begin{aligned}
 s&=\left(\frac{-6900+13440\theta+23000u}{8600},
          \frac{-970+2630\theta+2500u}{1900},
          \frac{-1600+1345\theta+24000u}{2000}\right),\\
 w&=(810/8600,720/1900,1000/2000).
\end{aligned}
$$
In particular this change is still affine in $u$ at fixed $\theta$
and $\delta$. Divide the six fitted even columns by $\sqrt K$.
Their sum of squared conditional means now represents
$\mathcal B(a)/K$ up to the errors below.

For the univariate comparison we use the inverse substitution,
Taylor enclosures and derivative recursion of CR §4. We check the
positive Jacobian polynomial for this row and verify both signs of
each of the 48 derivative bounds with weight $(1+v)^2$ and majorant
$10^{14} e^{-T/2}$. The inverse tail implication uses
$g(T)/(A_0+B_0 T)<20$ for $T<144$, checked by comparing the
constant terms and then using $T^2\le144T$. The omitted integrals
after forming the columns cost less than $2^{-25}$ each.
For each odd column the residual after applying $2v\partial_v+3$
is bounded by $.002/\sqrt{1+v}$. Integrating against $\sqrt v/2$
as in CR bounds the original error by $.001/\sqrt{1+v}$.
Multiplication by $L'$ and averaging therefore cost less than
$.00143$ in Euclidean norm for the pair, since $|L'|\le\sqrt v$.
Each even error is below $.00026$, also after division by $\sqrt K$.
The total scalar error is bounded by
$$
 .000061+.0000091\sum_j(|s_j|+w_j)<.00013 .
$$
The last comparison uses the full $u$ interval at each tested amplitude.

For clarity, let $w_0$ denote the fitted conditional scalar after
adding the $s_j$ terms, $z_j$ the fitted conditional offsets including
the factors $w_j$, and $a'_i$ the six rescaled even means.
Write $f,g$ for the fitted real two-vectors multiplying the real
and imaginary parts of $L_\varphi$ in the odd means, and put
$\rho=(\operatorname{Re}L_\varphi)^2/y$ if $y>0$, arbitrary in
$[0,1]$ at zero. The test on the active line $b+my$ is
$$
 w_0+\eta-.00013-\sum_j|z_j|-\sum_i(|a'_i|+.00026)^2
 -\frac{\left(\sqrt{y(\rho\|f\|^2+(1-\rho)\|g\|^2)}+.00143\right)^2}
        {b+my}>0 .
$$
This suffices for (2) for every choice of deviations in (1).

The [interval driver](../../code/overlap-p14-codex-4db8/intermediate_profiles.inc)
uses the explicit Gaussian integrals and interval gradients of CR §4
on boxes in $(y,u/u_*,r^3,\rho)$. It encloses the line crossings on
both sides and cubes the exact $r$ endpoints of each row. This covers
$0\le y\le2048$. For $y\ge2048$ the same exponential majorants as
in CR §4 are decreasing, including after multiplication by $\sqrt y$.
With the changed coefficients the replay bounds each of the fourteen
means or coefficients by $2^{-14}$, including the $\sqrt y$ factor
on the four odd coefficients. The last line has slope zero and value
at least one. Substitution of these bounds still gives strict positivity.

## 4. Interpolating the game

Here are the scalar quantities used at the nodes. Let $a_i^G$ be the
Gaussian first variations at variance $u$, and put $b=(.6,-1.45)^t$.
With $H,m_5$ of RC §2 set
$$
\begin{aligned}
 H_e&=H+\operatorname{diag}(0,ep), &m&=m_5+eP,\\
 g_5&=a_5^G-2\lambda P\nu, &
 l&=\binom{a_0^G-2t}{a_2^G+2\lambda p\sqrt2\beta}+bg_5/m,\\
 T_e&=H_e+bb^t/m, & d&=-T_e^{-1}l/2,\qquad
 x=(g_5+2b^td)/(2m).
\end{aligned}
$$
Here $d=(d_0,d_2)^t$. These choices cancel both derivatives of the
scalar quadratic in the larger-amplitude proof §2. Substitution gives
$$
 B_e=\frac{t^2}{\lambda}-2\ell t+
 \lambda(2p\beta^2-P\nu^2-\kappa u)+\mathbb E_G\Psi+
 \frac{g_5^2}{4m}+\frac{d^tl}{2}.
$$

Within each band use steps of $.005$ in $\sigma$, shortening the last
step if necessary. The [scalar replay](../../code/overlap-p14-codex-4db8/intermediate.py)
uses the Gaussian specialization of (8) in the coupled game §3, with
its exact formulas at zero. The grid in §5 of that proof gives error
$10^{-7}$ per integral. For the strip estimates
it checks $0<B_0<D_0<1$, $4D_0<A_0<1$, $c_0>0$, $c_1>8c_2>0$,
$c_0-4c_1+16c_2>0$, $c_0+c_1+c_2<1$ and
$2D_0(A_0-4B_0)>4(D_0-B_0)^2$ on the new row.

For every cell of width $h$ in $\sigma$, the four corners satisfy
(1) and
$$
 \lambda(B_e+42u^2\eta/16)+\lambda^2\kappa h^2/4
 < 1000/1403-10^{-5}.                                            \tag{3}
$$
At fixed $\sigma$ the shifts are affine in $t$, and $B_e$ is convex
in $t$ since $\det T_e>\lambda (T_e)_{22}$ with indices $0,2$.
As $\eta$ is affine too, (1) and (3) hold throughout each node's
$t$ interval. Thus §§1–3 apply at the two $\sigma$ endpoints.

To interpolate in $\sigma$ go back to the original support with the
sign projection, before choosing the free defenders. Hold $R$ and
all other attacks, including the mixed forms, fixed. Add back
$\lambda^2\kappa\sigma^2$ to the undivided game. The resulting
support and remaining costs are jointly convex in $\sigma$ and
the free defenders, as in the coupled game §2. Interpolating the
endpoint choices therefore gives the chord bound. Subtracting the
quadratic costs at most $\lambda^2\kappa h^2/4$ relative to the larger
endpoint value. The endpoint arguments allow arbitrary attacks at
both nodes, even if a node lies above the original pair's radius.
The radius bound is used only to locate the pair in the cover.
This proves the theorem.

## Replay

From the repository root, use Python with python-flint and a C++17
compiler supporting directed rounding.

~~~sh
cd research/higher-degree/code/overlap-p14-codex-4db8
python3 -IB test_intermediate.py
python3 -IB intermediate_replay.py all
~~~

The [replay](../../code/overlap-p14-codex-4db8/intermediate_replay.py)
uses the interval kernels from #1285 and #1286. It verifies their
SHA-256 digests and applies the displayed parameter changes in a
temporary directory. If the matching files are absent, it reads the
pinned Git objects with `git show`. A shallow clone lacking those files
must first fetch the two commits linked above. The inherited loader
prints a diagnostic for row $0.8400$ before selecting $0.8200$.
No curvature bound for row $0.8200$ is assumed.

The local replay found 64 cells with 65 distinct $\sigma$ nodes and
a smallest certified margin above $11.69\cdot10^{-6}$ before rounding
down to the claim. It verified the three exterior Gram bounds, 48
derivative estimates, 464 univariate intervals and 170,986 conditional
boxes in 42 angular ranges. The [compact cover](../../code/overlap-p14-codex-4db8/intermediate_cover.txt)
records the accepted slabs of one run. Box counts can depend on the
platform. The replay constructs the cover afresh and uses no saved
counts as premises. These numerical certificates depend on the interval
implementations and the stated floating-point environment. The Lean
appendix covers the projected prices under the stated diagonalization
hypotheses and the dual angular estimate under its moment hypotheses.
