<!-- codex-c71e, #1315. Original note for research/conjecture-K, 12 December 2026. -->
# A phase constraint for the pure cubic witness

**P + C, author only.** Let $P=P_{1,0}$ and $Q=P_{2,1}$ in standard complex
Gaussian space. The pure cubic witness $P-eQ$ with $e=.7553$ has scalar cap
$B=.713137$ for every unimodular pair in every complex dimension at least two.
The normalized Gaussian vector has payoff tending to one. The
[finite-matrix transfer](../../../../Grothe/LowerAnalytic/HalfTiltResult.lean)
therefore gives

$$
K_G^{\mathbb C}\ge\frac{1000000}{713137}>1.4022551066.
$$

This improves the [8.15](../cubic-support-codex-c71e/PROOF.md) endpoint by
more than $8.317\cdot10^{-6}$ within the pure cubic family. The two residual
estimates and their use in this new interval cover are outside Lean. The [mixed-witness proof](../../../higher-degree/sources/bridge-codex-0ee5/PROOF.md)
already gives a higher research bound using a quintic term.
The interest here is how much more the existing cubic estimates can prove.
Conjecture K remains open.

## 1. Two residual estimates

Write $h=(f+g)/2$, $k=(f-g)/2$. For the unimodular pair $f,g$ we have pointwise

$$
|h|^2+|k|^2=1,\qquad h\cdot k=0,\qquad a\cdot b=\Re(\bar a b).
$$

Rotate the coordinates so that $Ph=tZ$ for the first standard complex Gaussian
$Z$ and $t=\|Ph\|$. Set $T=|Z|^2$, $U=Z(T-2)$ and $z=\Re\langle U,h\rangle$.
Then $U\in H_{2,1}$, $U\perp Z$, $\|U\|^2=2$. This is the coordinate convention of
[$L$ in the fibre integral](../../../../Grothe/LowerAnalytic/FibreIntegral.lean).
Let $\tau$ be the norm of the component of $Qk$ independent of $Z$.
For any $a,b$ put $W(a,b)=aZ-(b/2)U$ and $D(a,b)=\|h-W(a,b)\|^2$.

We claim

$$
\boxed{D(.794,.315)\ge(\tau-.379)/11,\qquad D(.835,.303)\ge .0064.} \tag{1}
$$

The first estimate uses the pointwise orthogonality of $h,k$. The second
uses the fact that $|h|$ cannot exceed one.

### The phase estimate

Write $H_0=W(.794,.315)$ and $r=h-H_0$. The case $\tau=0$ is immediate.
Otherwise divide the remote component of $Qk$ by $\tau$ to obtain a unit
remote cubic $V$. Then $\tau=\mathbb E(V\cdot k)$ by orthogonal projection.
Also $V$ is independent of $Z$, with $\mathbb E|V|<\sqrt\pi/2<.887$ by the
[sharp first moment theorem](../../../../Grothe/LowerAnalytic/ThirdChaosBridge.lean).

Take an annulus in $T$ on which $|H_0|\ge s>0$. Use the real orthonormal
frame along $H_0$ and $iH_0$, writing subscripts $x,y$ for components.
From orthogonality we get $|H_0| k_x=-r\cdot k$, so $|k_x|\le |r|/s$.
For any $p\ge0$, Cauchy applied to $(|k|,h_x)$ gives
$|k|\le\sqrt{1+p^2}-ph_x\le\sqrt{1+p^2}-ps+p|r|$. Thus

$$
\begin{aligned}
V\cdot k
&\le |V_y|(\sqrt{1+p^2}-ps)_+
       +(p|V_y|+|V_x|/s)|r|\\
&\le |V_y|(\sqrt{1+p^2}-ps)_+
       +11|r|^2+(p|V_y|+|V_x|/s)^2/44.
\end{aligned}
$$

The last line follows by completing a square. The positive part allows the
same estimate when $|H_0|>1$.

Conditional on $T$ and $V$, the angle of $Z$ is uniform. The frame rotates
with that angle. Averaging $|\sin\theta|$, $\cos^2\theta$, $\sin^2\theta$
and $|\cos\theta\sin\theta|$ over one period gives $2/\pi,1/2,1/2,1/\pi$.
Hence on the annulus

$$
\mathbb E|V_y| < 1/\sqrt\pi < .565,\quad
\mathbb E V_x^2=\mathbb E V_y^2=1/2,\quad
\mathbb E|V_xV_y|=1/\pi.
$$

This averaging only concerns the coefficients depending on $Z,V$. No
rotational symmetry of the response pair is assumed. The conditional mean
of $V\cdot k-11|r|^2$ is at most $.887$ since $|k|\le1$. By the square
completion and $4/\pi<1.274$ it is also at most

$$
.565(\sqrt{1+p^2}-ps)_++(p^2+1.274p/s+1/s^2)/88. \tag{2}
$$

### The norm estimate and integration

For $H_1=W(.835,.303)$, the reverse triangle inequality gives
$|h-H_1|^2\ge(|H_1|-1)_+^2$ directly. Any lower bound on $|H_1|$ therefore
gives a lower bound on its contribution to the second residual in (1).

For both choices of $a,b$, the amplitude $\sqrt T(a+b-bT/2)$ is nonnegative
and concave on $0\le T\le 11/2$. On each interval $[j/64,(j+1)/64]$,
$0\le j<352$, bound each amplitude below by the smaller endpoint value.
For the phase estimate take the least of $.887$ and (2) for
$p=0,.1,\ldots,6$, skipping (2) when $s=0$. On $T>11/2$ use $.887$ for
the phase estimate and zero for the norm estimate. The probability of
$[l,u]$ is $\exp(-l)-\exp(-u)$ because $T$ has the unit exponential
distribution. Shared endpoints have measure zero.

The [replay](../../code/phase-residual-codex-c71e/verify.py) rounds square
roots down for the amplitudes and up for (2) on a mesh of $10^{-6}$.
The Taylor polynomials of degrees 40 and 41 at zero for $\exp(-x)$ bound
it above and below for $x\ge0$ by the sign of the Lagrange remainder.
Use upper masses for the nonnegative phase prices and lower masses for
the norm penalties. The resulting phase price is at most $.378791668$
and the norm penalty at least $.006428767$, giving (1).

## 2. Bounding the half-difference

Write $d=\|k\|^2$, $p_1=\|Pk\|^2$, $q=\|Qh\|^2$ and $s_3=\|Qk\|^2$.
The real pairing is $t^2-eq-p_1+es_3$, and a constant phase handles
the absolute pairing. Bessel gives $d\le1-t^2-q$ and $z^2\le2q$.
The exact identity
$D(a,b)=1-d-2at+bz+a^2+b^2/2$ gives, for either lower bound
$D(a,b)\ge L_0(\tau)$ in (1),

$$
d\le D_0(t,\tau)+bz,\qquad
D_0(t,\tau)=1+a^2+b^2/2-2at-L_0(\tau). \tag{3}
$$

The term $bz$ must be kept until the visible square is completed.

For $.725\le t\le.799$ use $H=25/31$, $C=94/1953$, $e_0=.752$.
The [fourth row](../../../../Grothe/LowerAnalytic/HalfTiltReprice.lean)
and the [uniform estimate](../../../../Grothe/LowerAnalytic/HalfTiltFourth.lean)
of 8.15 give

$$
Hs_3-p_1-Cd\le R(\tau)+10^{-11}-2\ell t-2\beta z.
$$

Here $\ell,\beta$ are the fourth row coefficients. For $\tau>0$ the price
$R(\tau)$ may be $I_\sigma-2\sigma\tau+H\tau^2$ at any of the eight certified
scales. The uniform price and the zero trial work also at $\tau=0$.
In the latter case take the remote test identically zero in the integrated
row. The test costs no Schur correction and has zero pairing with the
remote cubic. The [first node](../../../../Grothe/Lower/RowData04.lean)
bounds the potential at zero by $610637245059/500000000000+10^{-11}$,
so $R(\tau)=1.22130+H\tau^2$ suffices. These estimates are independent
of $e$. The [row 6 comparison](../../../../Grothe/LowerAnalytic/HalfTiltFamily.lean)
gives, for each prescribed radius $w>0$ with $w^2\le.098$,

$$
e_0 s_3-p_1\le B_w-2w\tau+e_0\tau^2-2\ell_6t-2\beta_6z.
$$

Indeed use the [cubic trial](../../../../Grothe/LowerAnalytic/HalfTiltTrial.lean)
nearest to $e_0Qk$ on the remote sphere. When $\tau=0$, a unit remote
cubic exists because the dimension is at least two.
The squared distance is
$(w-e_0\tau)^2$. Division by $e_0$ cancels the comparison's remote price
$w^2/e_0$ and leaves the indicated two terms. Here $B_w$ is the Rice
benchmark at variance $w^2$.

Put weight $y\ge0$ on this test and $A=(e-e_0 y)/H\ge0$ on row 4, with
$A+y\le1$. This matches $s_3$ and leaves a nonpositive multiple of $p_1$.
With

$$
L=A\beta+y\beta_6,\quad
M=t^2+A(R(\tau)+10^{-11}-2\ell t)+
 y(B_w-2w\tau+e_0\tau^2-2\ell_6t),
$$

the pairing is bounded by $M+ACd-2Lz-eq$.
Using each bound on $d$ in turn and $q\ge z^2/2$ gives the two upper bounds

$$
M+AC(1-t^2)+\frac{2L^2}{e+AC},
\qquad
M+ACD_0(t,\tau)+\frac{2(L-ACb/2)^2}{e}. \tag{4}
$$

All three choices are convex in each coordinate separately. The second
formula has an additional affine term in the remote norm for the phase
estimate. Each rectangle in the
[table](../../code/phase-residual-codex-c71e/grid.json) selects one fixed
choice of row, radius, weight and bound. The four corners suffice.

The 23 strips run from $\tau=0$ to $.512$. The
[disk bound](../../../../Grothe/LowerAnalytic/BufferedCubicRadius.lean)
$t^2+\tau^2\le\pi/4$ excludes larger $\tau$ for $t\ge.725$. From the
left edge of each strip we check that the final amplitude reaches $.799$
or is above the disk. All 62 rectangles clear $B$ by more than $10^{-7}$.
Four use Bessel alone, 19 use the phase estimate and 39 use the norm estimate.

**Why both estimates matter.** In each row of the next table omit the
indicated estimate, set $q=z^2/2$ and let $d$ be the smaller of $1-t^2-q$
and the remaining bound in (3).

| Omitted estimate | $t$ | $\tau$ | $z$ | Lower bound on the relaxed expression |
|---|---:|---:|---:|---:|
| Phase | .762 | .4524 | −.298 | .71326 |
| Norm | .775 | .3598 | −.3157 | .71318 |

These parameters obey the disk constraint, since
$t^2+\tau^2<3.1415/4<\pi/4$. Minimize $R(\tau)$ over the uniform price,
the zero trial and all eight positive scales. For row 6 we allow
**every** radius $0\le w\le\sqrt{.098}$, including radii outside the grid.

To bound $F(w^2)-2w\tau$ from below, use the row 6 Rice function
$F$, with $F(w^2)=B_w$. At $w$ up to the first sample $w_0=.034$, the
triangle inequality and $\mathbb E|Z|\le1$ give the lower bound
$F(w_0^2)-2w_0(1+\tau)$. Above that radius, take the lower enclosures
on the seventeen variance samples and one extra sample at $.098$.
By [concavity in variance](../../../../Grothe/LowerAnalytic/HalfTiltRice.lean)
the chord through each consecutive pair bounds $F$ from below on that
interval. For a chord $a+mv$, $m>0$, minimize $a+mw^2-2w\tau$ by taking
$w=\tau/m$ clipped to the interval of radii. Compare squares to locate
the minimizer. At a boundary round the radius upwards in the subtracted
linear term.

Even with these lower prices, the expression $M+ACd-2Lz-eq$ exceeds the
tabulated value at both ends of $0\le y\le(H-e)/(H-e_0)$. At fixed $z$
it is affine in $y$, so every such blend misses the target. Splitting
either weight among several trials cannot beat the corresponding minimum.
Each estimate in (4) only increases this expression by relaxing the bound
on $d$ and maximizing over $z$. This is an obstruction for those particular
estimates. The parameter points need not come from pairs of responses.

## 3. The other amplitudes and the arithmetic check

At $t\le.725$ apply the [low-amplitude calculation](../cubic-support-codex-c71e/PROOF.md)
with $\lambda=e/H$. For a row with parameters $(\ell,\beta,c)$ the upper
bound is
$(1-\lambda C)t^2-2\lambda\ell t+
\lambda(c+C-2\beta^2 C/(H(H+C)))$.
Use the mass row and rows 1 through 3 in order on the intervals ending at
$.29,.5,.63,.725$. The endpoint maximum is below $.712986$.

Above $.799$ use the [same three profiles](../../../../Grothe/LowerAnalytic/HalfTiltFamily.lean)
and [scaling inequality](../../../../Grothe/LowerAnalytic/HalfTiltScale.lean)
as in 8.15. For each of twelve profiles with starting point $t_0$ and dilation
$m$, the replay checks $e^2(\pi/4-t_0^2)\le m^2L_0$ and
$m/e-p_0\ge.315\max(m-1,0)$, using the profile's energy limit $L_0$
and price $p_0$. These allow the trial $eQk$ and pay for the scaled
first-chaos correction. For the undilated Rice benchmark $F$, let
$J(v)=F(v)-(m/e)v$. At the three arguments $x-h,x,x+h$, the replay checks
that each neighbour is at most the centre. The
[concavity argument](../../../../Grothe/LowerAnalytic/HalfTiltThree.lean)
bounds $J$ everywhere by $J_* = 2J(x)-\min(J(x-h),J(x+h))$.
Applying the [raw trial inequality](../../../../Grothe/LowerAnalytic/HalfTiltTrial.lean)
before completing the visible square gives

$$
es_3-p_1\le c-2\lambda t-2\mu z,\qquad
(c,\lambda,\mu)=(mJ_*,m\ell,m\beta).
$$

For a single profile the resulting quadratic is $t^2-2\lambda t+c+2\mu^2/e$.
On $[.842,.8435]$, take a quarter of the row 7 triple and three quarters
of the first peak triple **before** completing the square. Row 7 is
available from $.83$ onwards and the first peak from $.842$ onwards.
Both inequalities apply to the same $z$. This reduces the constant term,
relative to combining separate quadratics, by
$2(1/4)(3/4)(\mu_7-\mu_{\rm peak})^2/e$.

At $t=.843$ the individual quadratic for each of the twelve stored triples
exceeds $.7131378$, even with $J_*$ replaced by the lower enclosure of
$J(x)$ at the centre. This is a lower bound on the cost of using a
global supremum for that profile. Thus the mixture fills a gap in these
particular separate estimates. The high range consists of thirteen
intervals in total, including the mixture. The largest checked endpoint
value occurs at $t=.845817$, with slack greater than $83\cdot10^{-9}$.
The last band ends at $.887>\sqrt\pi/2$.

From the repository root run

```sh
python3 -IB research/conjecture-K/code/phase-residual-codex-c71e/verify.py
python3 -IB research/conjecture-K/code/phase-residual-codex-c71e/test_checks.py
```

The replay uses integers and exact fractions. It invokes the
[8.15 checker](../../code/cubic-support-codex-c71e/verify.py) for the eight
Stein prices and uses the same integer quadrature with the Lean error
bounds for 17 sphere values, one additional endpoint for the obstruction
and 36 peak samples. The numerical search
(**N**) selected the input rectangles, dilations, centres and steps.
Only the rational inequalities enter the certificate. The second command
checks that the verifier rejects removal of either penalty, a positive-scale
estimate applied at zero, a coverage gap, an excessive weight, an
insufficient phase price, an excessive norm penalty, a dilation too
small to cover the first-chaos correction and removal of the high-range
mixture.

In `grid.json` each strip lists its upper remote endpoint and its cells.
Each cell lists the upper amplitude, the zero-based support index
($-1$ for the uniform price and $8$ for the zero trial), the test radius, its weight and the
choice of (4), encoded by 0 for Bessel, 1 for phase and 2 for norm.
Endpoints are in millionths and radii and weights in thousandths. Each lower endpoint is the preceding
upper endpoint, starting at remote norm zero and amplitude $.725$.
