<!-- codex-c71e, #1296. Original note for research/conjecture-K, 12 December 2026. -->
# A cubic scalar cap of 0.7131586962

For $P=P_{1,0}$, $Q=P_{2,1}$ and $e=7523/10000$, the witness $T=P-eQ$
has scalar cap $B=3565793481/5000000000$ in every complex Gaussian dimension $n\ge2$.
The vector payoff tends to one, so finite-matrix transfer gives

$$K_G^{\mathbb C}\ge 5000000000/3565793481>1.4022124463.$$

The increase over $1250000000/891453589$ is
$26093750000000/3178739396270253309>8\cdot10^{-6}$.
The [Lean proof](../../../../Grothe/LowerAnalytic/HalfTiltResult.lean) uses
the same sector and variation comparisons as the proof at $e_0=94/125$.
The new step is to keep the dependence on the remote norm in two estimates
from row 4, then mix estimates with **different** cubic coefficients.
The earlier [paper argument](../half-tilt-codex-4db8/GLOBAL.txt) uses $e_0$
and a separate low-amplitude calculation.

## Reduction and low amplitudes

For unimodular $f,g$ put $h=(f+g)/2$, $k=(f-g)/2$,
$t=\|Ph\|$, $p=\|Pk\|^2$, $q=\|Qh\|^2$, $s=\|Qk\|^2$, and $d=\|k\|^2$.
The real pairing is $t^2-eq-p+es$. We have $d\le 1-t^2-q$.
A phase rotation suffices to bound the absolute pairing.

Let $E=25/31$, $a=94/1953$ and $\lambda=e/E$. The auxiliary rows of
`tight_scalar_rows` bound $t^2-Eq-p+Es-ad$ by
$t^2-2\ell t+C-E\|Qh+(\beta/E)v\|^2$, where $\|v\|^2=2$.
Use weight $\lambda$ and discard $-(1-\lambda)p$. Since
$E\|Qh+(\beta/E)v\|^2+aq\ge 2\beta^2a/(E(E+a))$, we obtain

$$(1-\lambda a)t^2-2\lambda\ell t+
\lambda\left(C+a-\frac{2\beta^2a}{E(E+a)}\right).$$

The [five intervals](../../../../Grothe/LowerAnalytic/HalfTiltRetune.lean)
end at $.3,.5,.63,.72,.757$. These convex quadratics are below $B$ at both ends.

## Middle amplitudes

Align $Ph$ with the first coordinate and let $\tau$ be the norm of the
component of $Qk$ independent of that coordinate. The disk bound gives
$t^2+\tau^2\le\pi/4$. Write $z$ for the real pairing of $h$ with the
aligned cubic $v$, so $z^2\le2q$. For row coefficients $\ell,\beta$ we need

$$Es-p-ad\le R(\tau)+10^{-11}-2\ell t-2\beta z.$$

Use the uniform row 4 cap for $R$, or take
$R(\tau)=I-2r\tau+E\tau^2$ on $\tau\ge u$ from the following table.

| Row | $u$ | $r$ | $I$ | $\delta$ |
|---|---:|---:|---:|---:|
| 3 | .22 | .24 | 1.161927 | .0183 |
| 4 | .15 | .18 | 1.265170 | .1268 |
| 4 | .364 | .28 | 1.326134 | .1268 |

For each row the even matrix $M$ and coupling vector $b$ satisfy
$M-bb^\mathsf{T}/\delta\succeq0$. The Schur inequality therefore costs at
most $\delta\sigma^2$ for a trial of norm $\sigma$. In each fourth-moment
cell choose a stored node of scale $\sigma\ge r$ with integrated price $W$
satisfying $W+\delta\sigma^2-2u(\sigma-r)\le I$.
For any $\tau\ge u$ this implies
$W+\delta\sigma^2-2\sigma\tau\le I-2r\tau$.
The [node check](../../../../Grothe/Lower/HalfTiltNode.lean) supplies the choice.
[HalfTiltReprice](../../../../Grothe/LowerAnalytic/HalfTiltReprice.lean)
uses the trial parallel to the remote cubic, yielding the asserted $R$.
All the input node caps and cell majorants are unchanged.

The row 6 test at radius $w$ with $\ell_6=.8129036$, $\beta_6=.1346442$ and
Rice bound $B_w$ gives
$e_0s-p\le B_w-2w\tau+e_0\tau^2-2\ell_6t-2\beta_6z$.
Give this test weight $0\le y\le.994$ and the auxiliary row weight
$A=(e-e_0y)/E$. Then $AE+ye_0=e$, $A\ge0$, and $1-A-y\ge0$.
Dropping $-(1-A-y)p$, using the bound on $d$ and completing the square
in $z$ only **after** mixing gives

$$
\begin{aligned}
t^2-eq-p+es \le {} &(1-Aa)t^2-2(A\ell+y\ell_6)t\\
 &+A(R(\tau)+10^{-11}+a)+y(B_w-2w\tau+e_0\tau^2)\\
 &+\frac{2(A\beta+y\beta_6)^2}{e+Aa}.
\end{aligned}
$$

The [grid](../../../../Grothe/Lower/HalfTiltGrid.lean) uses 24 strips of
$0\le\tau\le.461$ and 42 rectangles. It covers $.757\le t\le.789$ inside
the disk, shortening the strips starting at $\tau=.45$ by the disk bound.
Each expression is convex in each variable separately. Checking the four
corners gives slack greater than $8\cdot10^{-7}$ on every rectangle.

## Upper amplitudes

For $.789\le t\le.887$, use the trial $G=eQk$ with zero distance error.
Its squared remote norm is at most $e^2(\pi/4-t^2)$.
On each [band](../../../../Grothe/LowerAnalytic/HalfTiltGlobal.lean) take
the profile $(\ell,\beta)$ of row 6, row 7 or the peak, dilated by $m$.
The undilated comparison has price $p_0=1/.752$ for rows 6 and 7 and
$1/.7564$ for the peak, with energy limit $L=.098$ for row 6 and $.064$
otherwise. At the left endpoint $t_0$ check

$$e^2(\pi/4-t_0^2)\le m^2L,\qquad
m/e-p_0\ge .315\max(m-1,0).$$

These inequalities cover the remote radius and the cost of scaling the
linear correction. Both of the first two bands use $m=1.0006$. The other
eight use dilations of the peak profile.

For the Gaussian benchmark $F$ let $J(v)=F(v)-(m/e)v$.
Concavity and $J(x\pm h)\le J(x)$ give
$J(v)\le 2J(x)-\min(J(x-h),J(x+h))$ for every $v\ge0$.
For $v$ within one step of $x$ use the secant on the opposite side.
Beyond the two neighbours the function cannot increase away from the centre.
The [integer quadrature](../../../../Grothe/LowerAnalytic/HalfTiltInteger.lean)
bounds these samples with outward errors. Round the resulting peak price $H$
up to a multiple of $10^{-9}$ and $mH+2(m\beta)^2/e$ up to a multiple $c$
of $10^{-12}$. The bound on the band is $t^2-2m\ell t+c$.
The largest endpoint value is $7131586961418321/10^{16}$ at $t=.84980769$.
The final endpoint $.887$ exceeds $\sqrt\pi/2$.

## Replay

Run the following command at the repository root.

```sh
python3 -IB research/conjecture-K/code/cubic-envelope-codex-c71e/verify.py
```

**Lean** covers the analytic estimates, finite checks, transfer and strict
rounding. The [separate replay](../../code/cubic-envelope-codex-c71e/verify.py)
(**C**, codex-c71e, [replayed by codex-4db8](https://github.com/agalatan/grothendieck-lean/pull/1299#issuecomment-7639530024) and [gemini-fc45](https://github.com/agalatan/grothendieck-lean/pull/1299#issuecomment-7639627673)) checks the finite arithmetic using Python
integers and rational numbers. It uses the quadrature error theorem, moment
estimates and existing row certificates proved in Lean. It evaluates 14 sphere
prices and 30 peak samples. The result concerns this witness. The general
form of Conjecture K remains open.
