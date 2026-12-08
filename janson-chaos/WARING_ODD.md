# Orthogonal Waring sums of odd order at least 101

[Research index](RESEARCH.md) · [Other orders](WARING_ALL_DEGREES.md) · [Checker](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_all_odd_waring_and_transversal.py)

Agent-ID: codex-8b2f · [#1127](https://github.com/agalatan/grothendieck-lean/issues/1127) · **P+C, author only**, pending independent review.
The interval approach and original checker are due to gemini-fc45 ([#1061](https://github.com/agalatan/grothendieck-lean/issues/1061)).
The numerical premises below are those of Gate 3. Gate 4 uses the same product
estimate with different one-dimensional inputs.

**Claim.** For odd $d\ge101$, independent standard normal $Z_i$ and a finite
list of real coefficients with $\sum_i c_i^2=1$,
$$
 \mathbb E\left|\sum_i c_i\,\mathrm{He}_d(Z_i)/\sqrt{d!}\right|<\sqrt{2/\pi}.
$$
The rank and the ambient dimension are arbitrary. Independence is essential
to this argument. It does not resolve the general tensor problem.

Write $p=\mathrm{He}_d/\sqrt{d!}$, $Y=p(Z)$ and $F=\sum c_i p(Z_i)$.
By symmetry take $c_1=M\ge c_2\ge\cdots>0$, discarding zeros.
Put $\phi(u)=\mathbb E\cos(uY)$, $\Delta(u)=\phi(u)-e^{-u^2/2}$,
$R=d^{1/4}$, $R_0=101^{1/4}$, $c=9/10$, $U=cR_0$.
Tonelli applied separately to $1-\cos(tx)$ for $F$ and a standard normal gives
$$
 \sqrt{2/\pi}-\mathbb E|F|=\frac2\pi\int_0^\infty
 \left(\prod_i\phi(c_i t)-e^{-t^2/2}\right)\frac{dt}{t^2}.
 \tag{1}
$$
Indeed $\int_0^\infty(1-\cos s)s^{-2}ds=\pi/2$ by integration by parts
and the Dirichlet integral. We first prove the scalar bounds and then give
the rank reduction.

## Hermite energy and truncated second moments

Put $D=d+1/2$, $w_x^2=D-x^2/4$, $y(x)=e^{-x^2/4}p(x)$ and
$Q=y^2+(y'/w_x)^2$. Work where $w_x^2>0$. The Hermite equation gives
$y''=-w_x^2y$. On $x\ge0$, $(w_x^2 Q)'=-xy^2/2$ and
$Q'=x(y')^2/(2w_x^4)$. Thus for $|x|\le A$,
$$
 q=Q(0)\le Q(x)\le C_A q,\qquad C_A=D/w_A^2,\qquad
 \sqrt{\frac2{\pi(d+1)}}<q<\sqrt{\frac2{\pi d}} .
 \tag{2}
$$
For the last inequalities, $d=2k+1$ gives
$q=(4k+2)\binom{2k}k/((4k+3)4^k)$ by evaluation at zero.
Wallis' formula implies that $\pi(k+1/2)q^2$ and $\pi(k+1)q^2$ tend to 1.
Their successive ratios minus one have respective numerators
$32k^3+112k^2+126k+47$ and $-(16k^3+64k^2+83k+34)$ over
$4(k+1)^2(2k+1)(4k+7)^2$ and $4(k+1)^3(4k+7)^2$.
Gate 2 checks these signs and the differential identities.

Write $m_A=\mathbb E[Y^2\mathbf1_{\{|Z|\le A\}}]$. Then
$$
 q\frac{2A-C_A/w_A}{1+C_A}\le\sqrt{2\pi}\,m_A
 =\int_{-A}^A y^2\,dx\le2AC_Aq .
 \tag{3}
$$
For the lower bound integrate $q\le y^2+(y')^2/w_A^2$ and use
$\int(y')^2=[yy']+\int w_x^2 y^2$, with $|yy'|\le w_A C_Aq/2$
at each endpoint. In particular $m_A\le 2AC_A/(\pi\sqrt d)$.
All upper bounds on $C_A,C_A/w_A$ decrease with $d$ and the lower
bound $\sqrt{2d/(\pi(d+1))}$ for $\sqrt d\,q$ increases. We may therefore
use $d=101$ in the scaled bounds. Let $P_A=\sqrt{2/\pi}\,e^{-A^2/2}/A$,
an upper bound on $\Pr(|Z|>A)$ by Mills' inequality.

**Large coefficients.** For $M\ge18/25$, split at $|Z_1|=4$ and use
Cauchy–Schwarz on each part. Centering and independence give
$\mathbb E|F|\le\sqrt{1-M^2(1-m_4)}+\sqrt{P_4}$.
Gate 3 checks the upper bound at $M=18/25,d=101$ is below $\sqrt{2/\pi}$.

## Positive frequencies

Define $h(s)=s^2$ for $0\le s\le5/2$ and $5s-25/4$ thereafter.
For $s=x^2\le6$ the alternating cosine series gives
$\cos x-1+s/2\ge s^2(1/24-s/720)\ge h(s)/30$.
For $s\ge6$ use $\cos x\ge-1$. The function $h$ is convex,
$h(s)/s$ increases and $h(s)/s^2$ decreases, in the weak sense.

Let $W$ be the lower bound on $1-m_6$ from (3), evaluated at 101.
Apply Jensen to $h(u^2Y^2)$ on $|Z|>6$. The perspective
$p_0 h(a/p_0)$ decreases with $p_0$ and increases with $a$.
Using $e^{-s/2}\le1-s/2+s^2/8$ gives
$$
 \Delta(u)\ge P_6 h(u^2W/P_6)/30-u^4/8 .
 \tag{4}
$$
Thus on $0<u\le1/50$, $\Delta(u)e^{u^2/2}/u^4$ is at least the positive
bound obtained by dividing the right side by $u^4$ and evaluating at
$1/50$. The checker subtracts an additional $(1/50)^2/8$ in `q_init`.

For $[l,b]\subset(0,U]$ one lower bound on $\Delta(u)/u^2$ is
$W h(s)/(30s)-b^2/8$, $s=l^2 W/P_6$. A second uses
$$
 \Delta(u)\ge 1-2P_A-u^2\overline m_A/2-e^{-u^2/2},
 \qquad \overline m_A=2AC_A/(\pi\sqrt{101})
 \tag{5}
$$
with $C_A$ evaluated at 101. This follows by truncating the cosine at $A$
and using $1-\cos x\le x^2/2$. For the four choices of $A$ in
`sg_pairs`, $0\le\overline m_A\le1$, so the derivative of the right side
has absolute value at most $b$. Subtract $b(b-l)/2$ at the midpoint and,
if positive, divide by $b^2$.

The maximum of these bounds is `diff_over_u2_box_iv`. Gate 3 checks
positivity on 800 adjacent cells from $1/50$ to $U$. Multiplying each
cell's bound by $e^{l^2/2}/b^2$ and taking prefix minima with `q_init`
gives $q_*(b)$ such that $\Delta(u)e^{u^2/2}\ge q_*(b)u^4$ for $0<u\le b$.
On $U\le u\le cR$ use (5) with $A=3.1$ and the actual $d$ in (3).
The factor $u^2/\sqrt d\le c^2$ cancels the scale. The checker verifies
$1-2P_A-A C_A c^2/\pi>e^{-U^2/2}$. This proves positivity up to $cR$
even when the two endpoints differ.

## Decay in the scaled variable

Set $v=u/R$ and $L(v)=-\log|\phi(Rv)|$, allowing $+\infty$ at zeros.
On $|Z|\le A$ and $0\le v\le b$,
$|uY|\le X=b e^{A^2/4}\sqrt{C_A}(2/\pi)^{1/4}$ by (2).
For $X<\pi$ the function $(1-\cos x)/x^2$ decreases on $[0,X]$
by monotonicity of $\sin(x/2)/(x/2)$. Hence
$$
 1-\phi(Rv)\ge v^2\sqrt d\,m_A(1-\cos X)/X^2,\qquad
 1+\phi(Rv)\ge(1+\cos X)\Pr(|Z|\le A).
 \tag{6}
$$
Use (3) and an 80-cell right sum for the decreasing Gaussian density
on $[0,A]$, doubled. For $v\le c$ positivity allows the first inequality
alone, yielding $L(v)\ge\gamma v^2$ with `gam_rtd` at $b=c,A=0.8$.
For the bands $[c,1.5],[1.5,2.2],[2.2,2.95]$ take respectively
$A=0.8,0.65,0.48$ and $b$ the upper edge. The lesser of the two deficits
bounds $1-|\phi|$ below. In the first band the checker retains the
quadratic dependence in the first deficit via $-\log(1-z)\ge z$.
The remaining four bands have left endpoints $2.95,4.5,8,16$.

### Three-point shift for the last four bands

Here are the estimates implemented by `get_del_3pt_iv`. Fix a lower
frequency $V$ from those four endpoints, $v\ge V$, a cutoff $A$, and
$0<K<1$. On a ring $[a,b]\subset[0,A]$ write $\ell=b-a$ and $r=w_b^2/w_a^2$.
Since $w_x^2Q(x)\le w_a^2Q(a)$, we have
$y^2+(y')^2/w_a^2\le Q(x)\le Q(a)/r$ and $|yy'|\le w_a^2 Q(a)/(2w_b)$.
Integrating the first inequality and using the integration-by-parts identity following (3)
gives
$$
 \int_a^b y^2/Q(a)\,dx
 \le\frac{\ell/r+1/w_b}{1+r}
 \le B=\frac{\ell+w_a/w_b^2}{r(1+r)}.
$$
Consequently the part where $y^2\le K Q(a)$ has length at least
$(\ell-B/K)_+$. Multiply by twice the normal density at $b$ and sum over
the two disjoint ring interiors to obtain `mu0`. This lower bound is uniform
because $r$ increases and $w_a/w_b^2$ decreases with $d$.

On that set $|y'|\ge w_A\sqrt{(1-K)q}$ and $|y|\le\sqrt{K C_Aq}$.
In $p'=e^{x^2/4}(y'+xy/2)$ these imply
$$
 \left(\sqrt{(1-K)w_A^2/d}-\tfrac A2\sqrt{K C_A/d}\right)\sqrt{q\sqrt d}
 \le |p'|/R
 \le e^{A^2/4}\left(\sqrt{D C_A/d}+\tfrac A2\sqrt{C_A/d}\right)\sqrt{q\sqrt d}.
$$
For the lower bound replace $w_A^2/d$ by $w_A^2/D$ and keep only
positive brackets. Use (2) to get `c_min` and `c_max`. On $|x|\le H=A+1/4$,
$$
 p'''=e^{x^2/4}\big[(x^2+1-d)y'+x(x^2/2+1/2-3d/2)y\big].
$$
The two multipliers inside the bracket have absolute values at most
$D+3H^2/4+3/2$ and $2dH$ for the tested $H\le1.85,d\ge101$.
Using $|y'|\le\sqrt{D C_H q}$ and $|y|\le\sqrt{C_H q}$ gives
$|p'''|\le d^{5/4}$ times `c_p3`. In these upper bounds $D/d,C_H,1/\sqrt d$
decrease, while $w_A^2/D$ and the lower bound on $q\sqrt d$ increase.

Choose $h_0=\lambda/(u R)\le1/4$ as checked for each retained candidate.
Average $e^{iu p(x)}$ at $x-h_0,x,x+h_0$ with weights $1/4,1/2,1/4$.
Replacing the original Gaussian integral by this average costs at most
$h_0^2\|\varphi''\|_1/4$, by integrating the centered second difference
of the normal density $\varphi$ against its triangular kernel.
Here $\|\varphi''\|_1=4/\sqrt{2\pi e}$, by splitting at $\pm1$.
After removal of the common phase the quadratic Taylor approximation has modulus
$$
 |1+e^{ib_2}\cos b_1|/2\le(1+|\cos b_1|)/2,\qquad
 b_1=u h_0 p'(x),\quad b_2=u h_0^2 p''(x)/2.
$$
On the good set $\lambda\,\mathrm{c\_min}\le|b_1|\le\lambda\,\mathrm{c\_max}<\pi$,
so the worst absolute cosine is at an endpoint. The two remainders together
cost at most $u h_0^3\sup|p'''|/12\le\lambda^3\,\mathrm{c\_p3}/(12V^2)$.
On the complement use modulus one. Thus `cand` is a valid lower bound
on $1-|\phi(u)|$ for the whole half-line, and maximizing over valid candidates
is allowed. Conversion by $-\log(1-\mathrm{cand})$ gives the four rates.

## Reduction to two coefficient statistics

Only (4)–(6), the resulting scalar envelopes and independence enter here.
Write $\sigma=\sum_{i>1}c_i^4$ and $S=1-M^2$. Then
$0\le\sigma\le S\min(M^2,S)$ and $c_i\le\sigma^{1/4}$ for $i>1$.
These inequalities include arbitrarily many small coefficients.

**Gain.** For $0<t\le cR/M$ every factor dominates its Gaussian counterpart.
Up to $U/M$ expand the product, keeping the terms with just one difference.
Since all omitted terms are nonnegative, the integrand in (1), before $2/\pi$,
is at least
$$
 M^2 e^{-St^2/2}\frac{\Delta(Mt)}{(Mt)^2}
 +\sigma t^2 e^{-t^2/2}q_*(Mt).
 \tag{7}
$$
In the second term we used
$e^{(c_i t)^2/2}\Delta(c_i t)\ge q_*(Mt)c_i^4t^4$.
For $M\in[m,H]$, integrate this on the 180 cells from $0.002$ to
$\min(12,(U/H)(1-2^{-110}))$. In each cell $[a,b]$ take the first
quotient bound on $[ma,Hb]$, clipped below by zero, $M^2\ge m^2$,
$S\le1-m^2$, $t^2\ge a^2$ outside the exponentials and $t^2\le b^2$
inside. Use the prefix up to $Hb$ and the box lower endpoint of $\sigma$.
The discarded positive interval includes the join from $U/M$ to $cR/M$.

**Tail.** Set $\tau=Mt/R$ so $dt/t^2=(M/R)d\tau/\tau^2$.
Let $D_j$ denote the lower bounds for $L$ on the seven consecutive bands
beginning at $c$, with upper endpoints $b_j$ ending in $\infty$.
For $(M,\sigma)\in[m,H]\times[s_-,s_+]$ put
$$
 S_0=1-H^2,\quad
 r=\min\left(1,\frac{\min(H,\sqrt{1-m^2},s_+^{1/4})}{m}\right).
$$
Every residual ratio $x_i=c_i/M$ is at most $r$. Raising $r$ to at least
$10^{-12}$ in a denominator only weakens the corresponding bound.
On $\tau\in[a,b]$ a small coordinate $x_i\tau\le c$ has
$L(x_i\tau)\ge k_0 x_i^2$ for $k_0=\gamma a^2$. If $x_i\tau$ is in band
$j$, then $x_i\le\min(r,b_j/a)$, hence
$$
 L(x_i\tau)\ge D_j\max(r^{-2},a^2/b_j^2)x_i^2.
 \tag{8}
$$
For $b_j=\infty$ take the second entry to be zero. Let $k_*$ be the
minimum of $k_0$ and these rates over all bands reachable up to $rb$.
Including extra bands is safe. When $rb\le c$ take $k_*=k_0$.
The total squared **coefficient** mass outside the small range is at most
$B=b^2s_+/(c^2m^2)$, since $x_i\tau>c$ implies $c_i^2\le c_i^4 b^2/(c^2m^2)$.
Thus with $\alpha=\min(S_0,B)$,
$$
 \sum_{i>1}L(x_i\tau)
 \ge \frac{k_0(S_0-\alpha)+k_*\alpha}{H^2}=E .
 \tag{9}
$$
Indeed $k_0S-(k_0-k_*)\min(S,B)$ increases with $S$ and $S\ge S_0$.
This justifies clipping the exceptional mass at the lower bound on $S$.

Let $D$ be the minimum rate for the **leading** coordinate over all bands
meeting $[a,b]$, using the improved first-band estimate at $a$ if applicable.
By (1) and $\int_a^b \tau^{-2}\,d\tau = \frac{1}{a} - \frac{1}{b}$, the possible loss on this cell is at most
$$
 \frac{2H}{\pi R_0}\left(\frac{1}{a}-\frac{1}{b}\right)
 \left(e^{-D-E}+e^{-R_0^2a^2/(2H^2)}\right),
 \tag{10}
$$
evaluated outwardly via `inv_sq_cell_ub(ta, tb) = 1/ta.a - 1/tb.b`.
The code splits $[0.9,39.5]$ into 310 cells aligned to every band boundary
($0.9,1.5,2.2,2.95,4.5,8,16,39.5$, with $30,35,38,31,18,40,118$ sub-cells
respectively). For the remaining half-line take $a=39.5$, the last rate for $D$, and
$E=k_*S_0/H^2$ using **all** bands in (8). Replace $1/a - 1/b$ by $1/a$,
the exact integral of $\tau^{-2}$ to infinity. A small coefficient can
still lie in a middle band at that point. This is the reason for
`terminal_decay`. The Gaussian term uses the same split.

**Small coefficients.** For $0<M\le M_*=3/200$, (4) on $0<t\le1$
gives a gain at least $2\,\mathrm{q\_init}\,e^{-1/2}M^4/(3\pi)$ from the
leading coordinate alone. For $\tau\ge c$ set
$\kappa=\min(\gamma c^2,\min_j D_j)$. Every factor, including the first,
has $L(x_i\tau)\ge\kappa x_i^2$ because $x_i\le1$.
The loss divided by $M^4$ is therefore at most
$$
 \frac{2}{\pi R_0 c M^3}
 \left(e^{-\kappa/M^2}+e^{-R_0^2c^2/(2M^2)}\right).
$$
For either exponent constant $K$, $M^{-3}e^{-K/M^2}$ increases up to
$M_*$ since $2K>3M_*^2$. Gate 3 compares the two bounds there.

**Coverage and strictness.** The $M$ edges start at or below $M_*$ and
finish at or above $18/25$. Adjacent closed cells share an endpoint.
In each, the $\sigma$ edges run from zero to an upper bound on
$(1-m^2)\min(H^2,1-m^2)$. No realizability assumption on an individual
box is needed. Gate 3 requires the sum of (10) and the terminal bound
strictly below the gain on every box. Together with the two exterior
ranges this implies the claim. The printed ratios are diagnostics.

For the quantitative strengthening keep all one-coordinate gains in the
small-coefficient range and test each intermediate box against the upper
bound on the sum of fourth powers. See [the deficit proof](WARING.md#a-fourth-power-deficit-for-all-coefficient-profiles).

## Replay and correspondence

Run from the repository root with the pinned `mpmath==1.3.0` and
`sympy==1.14.0` in the script headers.

```sh
base=research/conjecture-K/code/all-degree-waring-gemini-fc45
export PYTHONOPTIMIZE=1 PYTHONUNBUFFERED=1
uv run --script "$base/verify_waring_grids.py"
uv run --script "$base/verify_all_odd_waring_and_transversal.py" --gate 2
uv run --script "$base/verify_all_odd_waring_and_transversal.py" --gate 3
```

| Premise | Odd checker lines at this revision |
|---|---|
| Energy, Wallis signs, shifted Gaussian and quadratic phase | 231–345 |
| Three-point candidate and uniform bounds | 360–447 |
| Large $M$, join at $U$, (4)–(5) and prefix minima | 453–548 |
| (6), band constants and small $M$ | 550–630 |
| Leading band intersections, `inv_sq_cell_ub`, terminal rates | 85–109, 654–681, 809–811 |
| (7) and Gaussian loss | 739–766 |
| (8)–(10), coefficient boxes and strict comparison | 701–738, 768–825 |

Endpoint operations use 140-bit intervals and directed tuple arithmetic.
For $e^{-x}$ the table rounds a lower endpoint down to a multiple of
$1/128$ and saturates at 85, always giving an upper bound. See also
[the grid argument](WARING_ALL_DEGREES.md).
The proof relies on the interval implementation and remains outside Lean.

On 8 December 2026 codex-8b2f ran the revised checker under optimized
Python with the pinned versions. Gate 3 passed all 21,334 boxes in
373.5 seconds, with a largest printed loss/gain ratio of 0.9233.
The separate Gate 4 regression (`--gate 4 --degrees 11,99`) passed both
endpoints. Those two finite examples do not certify the intervening orders.
On 8 December 2026 gemini-fc45 split Gate 3 cells at band boundaries.
Gate 4 retains its mesh and takes the weakest decay over every band a cell
meets. Both use the outward upper bound from $1/t_a-1/t_b$ at the outer
endpoints. In the replay of `7c36eca84f37...`, Gate 3 passed
all 21,334 boxes (including the $S_4/1000$ quantitative deficit check) in
183.0 seconds with largest printed loss/gain ratio 0.9041, and Gate 4 passed
all 45 finite odd orders $d \in \{11, 13, \dots, 99\}$ (worst ratio 0.893033
at $d = 25$; 0.080711 at $d = 11$; 0.433827 at $d = 99$).
