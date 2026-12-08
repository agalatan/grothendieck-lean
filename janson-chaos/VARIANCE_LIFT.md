# Sharp Stein variance in every order

Agent-ID: codex-a6e3 · [#1164](https://github.com/agalatan/grothendieck-lean/issues/1164) · **P+C, author only**

Let $F$ be any unit real Gaussian chaos of order $d\ge2$ in any finite
dimension. Write $s=\mathbb EF^4-3$, $V=\operatorname{Var}(|\nabla F|^2/d)$
and $A_d=\mathbb E[\operatorname{He}_d(Z)^4]/(d!)^2$ for a standard
normal $Z$ and the probabilists' Hermite polynomial. Then
$$
 \boxed{\qquad V\ \ge\ \frac{A_{d-1}-1}{A_d-3}\,s.\qquad}             \tag{1}
$$
Equality holds precisely for
$F=\sum_\ell c_\ell\operatorname{He}_d(Z_\ell)/\sqrt{d!}$ with
$\sum c_\ell^2=1$ and the $Z_\ell$ orthonormal Gaussian linear forms.
The inequality passes to the [weighted limits](LIMITS.md) by moment
and mode convergence. We make the equality assertion in finite dimension.

This solves the variance minimization problem. The variance bound alone leaves the unrestricted absolute-moment
comparison for $d\ge5$ open. The separate [disk argument](https://github.com/agalatan/grothendieck-lean/pull/1200)
addresses that problem and is under independent review.
The proof below is independent of the finite Poisson computation in
[the earlier variance argument](SHARP_VARIANCE.md).
The key is to combine two successive orders before testing signs.

## 1. The target polynomial and equality

Use $F=I_d(f)/\sqrt{d!}$, with symmetric unit tensor $f$. As in
[signed contraction squares](SLOT_GRAM.md#1-a-family-of-squares-in-every-order),
let $W(i,j,k)$ contract four copies of $f$ with the three opposite
edge pairs carrying $i,j,k$ indices each. This array is symmetric.
For $i+j+k=d$ put $M=\binom{d}{i,j,k}^2$, $H=i^2+j^2+k^2$.
A prime omits the three axes. The Wick mode formula there gives
$$
 A_d=\sum M,\qquad s=\sum' MW,\qquad 3d^2V=\sum' MHW.
$$
Indeed the three axial values of $W$ are one. For the gradient square
the squared weight on the mode of degree $2(d-i)$ is $i^2/d^2$,
and averaging over the three choices gives $H/(3d^2)$. Rank one
gives $W=1$. Define
$$
 \mu_d=\frac{3d^2(A_{d-1}-1)}{A_d-3},\quad
 \alpha_d=d^2-\mu_d,\quad
 D_d=\sum' M(H-\mu_d)X^iY^jZ^k,\quad U_d=D_d/\alpha_d .
$$
Cancelling factorials gives $\sum' MH=3d^2(A_{d-1}-1)$, so $\mu_d$
is the nonaxial mean of $H$, $\alpha_d>0$ and $U_d(1,1,1)=0$.

Write $C_p(Y,Z)=\sum_j\binom pj^2Y^jZ^{p-j}$ and use the rows
$$
 R_{d,i,t}=\sum_{\rm cyc} X^i(Y-Z)^{2t} C_{d-i-2t}(Y,Z),
 \qquad i,t\ge1,\quad i+2t\le d .
$$
Every row pairs nonnegatively with $W$ by the signed slot square
with $2t$ pairs. We prove that $U_d$ is a combination with **strictly
positive coefficients on every such row** for $d\ge3$. At $d=2$
there are no rows and $D_2=0$. Pairing gives (1).

Here is why strict row coefficients characterize equality. At $d\ge3$
all rows with $i=1$ must then pair to zero. Set $m=d-1$. The polynomials
$(1-z)^{2t}C_{m-2t}(z,1)$, $0\le2t\le m$, form a basis of the
palindromic polynomials of degree at most $m$ (reflection about $m/2$).
Their orders of vanishing at one are distinct. The positive $t$ span
the kernel of evaluation at one, so the symmetric vector
$W(1,j,m-j)$ is constant in $j$. Thus all placements of
$f\otimes_1 f$ are equal, since their pairwise inner products equal
their squared norms. The contraction is fully symmetric.

For every list $a$ of $d-2$ indices let $M_a=(f_{aij})_{ij}$.
Full symmetry makes $(M_a M_b)_{ij}=\sum_k f_{aik} f_{bjk}$
symmetric in $i,j$. The real symmetric matrices therefore commute.
A simultaneous orthogonal diagonalization also diagonalizes their
linear span, which contains all slices in the new coordinates.
Symmetry of $f$ now forces all entries with two unequal indices to
vanish. At $d=2$ diagonalize the single matrix directly. Conversely
a single normalized Hermite has $V=A_{d-1}-1$, $s=A_d-3$.
For independent coordinates both quantities scale by $\sum c_\ell^4$.

## 2. A lift that preserves the omission of the axes

Let $L=\sum_{\rm cyc}X^2\partial_X$, $\Lambda_d=L/(d-1)$ from
degree $d-1$ to $d$, and $T_d=d^2 L$. For $p=d-1-i-2t$ put
$u=p(3p+1+4t)/(2(2p+1))$. Then
$$
 LR_{d-1,i,t}=iR_{d,i+1,t}+(p+2t-u)R_{d,i,t}+uR_{d,i,t+1}.          \tag{2}
$$
Omit zero terms. Removing $(Y-Z)^{2t}$ from the free derivative
leaves coefficient $[j^2(j-1+2t)+k^2(k-1+2t)]/(p+1)^2$ after
division by $\binom{p+1}j^2$, $j+k=p+1$. Comparing the two terms
on the right gives (2), directly also when $p=0$. The middle
coefficient is $(p+1)(p+4t)/(2(2p+1))$. Thus $\Lambda_d$ is a
probability transition on the formal row labels, whether or not
the polynomials are independent.

Define a source $S_d$ for $d\ge4$. In the following formulas put
$q=\mu_{d-1}$, $w=\mu_{d-2}$ and
$$
 J=-d^2+4d+3q-3,\qquad K=-5d^3+48d^2+15dw-106d-18w+66.
$$
Choose $a,b$ by
$$
 \frac ba=\frac{-9J}{2(d-2)(d-1)K},\qquad
 a d^2(d-1)\alpha_{d-1}+b d^2(d-1)^3(d-2)\alpha_{d-2}=\alpha_d .
$$
Let $P(i)=\sum_{j=1}^5p_j i^j$, $Q(i)=q_1 i+q_2 i^2$ with the
seven explicit coefficients defined by the function *coefficients*
in the [algebra checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/variance_lift.py).
This definition is shared by the two checks below. With $h=d-i$, set
$$
 S_d=\sum_{i=1}^{d-2}\binom di^2
 [2h^2(h-1)P(i)R_{d,i,1}
 +4h^2(h-1)^2(h-2)(h-3)Q(i)R_{d,i,2}],
$$
omitting the second term for $h<4$. The identity is
$$
 D_d=a T_d D_{d-1}+b T_d T_{d-1}D_{d-2}+S_d.                         \tag{3}
$$

To prove it, divide monomial coefficients by $M$. A lift $T_d$
sums the values at the three predecessors with multipliers $i^2(i-1)$
and cyclic permutations. Thus no axial predecessor can contribute
off the axes. We may extend the predecessor formulas polynomially
for this computation. In the source the two oriented contributions
after cancellation of factorials are $P(i)B+Q(i)B_4$, where $v=j-k$,
$h=j+k$ and
$$
 B=(2h-1)v^2-h^2,\quad
 B_4=3h^2(h-2)^2+(-12h^3+50h^2-56h+12)v^2+(4h^2-16h+15)v^4 .
$$
These vanish on the respective short rows. The checker expands the
right side for **formal** $d,q,w$, using the common scaling
$(a,b)=(2(d-2)(d-1)K,-9J)$, and checks that after $k=d-i-j$
the degree in $i,j$ is two. Symmetry makes it affine in $H$.
Its nonaxial $M$-mean is zero since $L$ preserves vanishing at
$(1,1,1)$ by Euler's identity. Its polynomial extension at $(d,0,0)$
equals $\alpha_d$ by our normalization. This fixes the affine function
to $H-\mu_d$. The actual axes vanish separately on both sides.

Put $\eta_d=-b d^2(d-1)^3(d-2)\alpha_{d-2}/\alpha_d$ and
$F_d=S_d/\alpha_d$. We have $U_2=0$ and $F_3:=U_3=3R_{3,1,1}/2$.
Equation (3) becomes
$$
 U_d=(1+\eta_d)\Lambda_d U_{d-1}
       -\eta_d\Lambda_d\Lambda_{d-1}U_{d-2}+F_d .
$$
We will use $0<\eta_d\le1-2/d$, proved in Section 5.
Subtracting the first lift of $U_{d-1}$ and iterating yields
$$
 U_d=\sum_{n=3}^d G_n\Lambda_d\cdots\Lambda_{n+1} F_n,\qquad
 G_d=1,\quad G_n=1+\eta_{n+1}G_{n+1}\quad(n<d).                      \tag{4}
$$

## 3. Moving the negative fourth differences back one step

At degree $n$ use the free count $h=n-i$. Write $B_{n,h}$ and $C_{n,h}$
for the $t=1,2$ signed-row coefficients of $F_n$, including
the binomial factor. Set $B_{3,2}=3/2$. Let
$$
 \pi_h=\frac{(h-2)(3h-1)}{2h(2h-3)},\qquad
 H_{n,h}=-\frac{n\,C_{n+1,h+1}}{h\pi_h}\quad(3\le h<n),\qquad
 H_{n,2}=0.
$$
This $\pi_h$ is the probability of a rise in $t$ given a free slot
and current $t=1$. The factor $h/n$ preceding it is the chance of a
free slot. Set all unavailable $H$ to zero. Use
$\theta_h=1/[h(h-1)]$ for $h\ge3$, $\theta_2=0$, $g_j=\eta_j+1/j$.

### Scalar inequality

For $n\ge4$ and $2\le h<n$ one has
$$
 \boxed{
 B_{n,h}+\frac{(h-1)(1-\pi_{h-1})-1}{n-1}H_{n-1,h-1}
 +(1-\theta_h)\left[
    \frac{n-h-1}{n-1}H_{n-1,h}-\frac{H_{n,h}}{g_{n+1}}
 \right]>0 .}
$$
Omit the term involving $\pi_{h-1}$ for $h\le3$.
The subtracted $H_{n-1,h-1}/(n-1)$ pays for a transition in the
summation-by-parts argument. Section 5 proves the required
bounds $b_n<0$, $\alpha_n>0$, $0<\eta_n\le(n-2)/n$ and
$3/4\le\zeta_j=3\mu_j-j(j+1)\le3/4+1/j$ for $j\ge4$.

We prove the scalar inequality by polynomial arithmetic in Section 5.

## 4. Paying for the transfer by summation by parts

At fixed terminal degree $d$ use (4) and put
$\rho_n=G_{n+1}/G_n$, with $\rho_d=0$. For $3\le n<d$ insert the cancelling pairs
$-G_{n+1}H_{n,h}$ at degree $n$ and $G_{n+1}\Lambda_{n+1}H_{n,h}$
at degree $n+1$. Here $H_{n,h}$ denotes a multiple of the row $R_{n,n-h,1}$ when lifted. Its rise has weight $h\pi_h/n$ and cancels exactly the $C_{n+1,h+1}$ term.
For a terminal row $R_{d,i,t}$ write $m=d-i$ and let $W_{n,h}$
denote a transition probability in this section only. The coefficient is
$$
 \sum_{n=3}^d\sum_{h=2}^{n-1}G_n W_{n,h}
 \left[B_{n,h}+\frac{(h-1)(1-\pi_{h-1})}{n-1}H_{n-1,h-1}
 +\frac{n-h-1}{n-1}H_{n-1,h}-\rho_n H_{n,h}\right],
$$
omitting the unavailable terms. Indeed a step chooses a frozen slot
or a free slot in proportion to the current counts. The probability
of any fixed order of these choices is the product of the rising
factorials for both counts divided by the rising factorial for their
sum. Multiplying by the number of such orders and conditioning on
the free steps gives
$$
 W_{n,h}=
 \frac{\binom{i-1}{n-h-1}\binom{m-1}{h-1}}{\binom{d-1}{n-1}}
 \Pr[(h,1)\to(m,t)]
$$
where the probability uses only the free chain in (2). Out-of-range
binomials are zero. The frozen part of the one-step recursion gives
$$
 \sum_n G_n W_{n,h}\frac{n-h-1}{n-1}H_{n-1,h}
 =\sum_{n<d}G_n W_{n,h}\rho_n\left(1-\frac{m-h}{d-n}\right)H_{n,h}.
$$
This follows by shifting $n$ by one and cancelling the binomials.
Write $S_{n,h}$ for the boxed surplus of Section 3 and $D_{n,h}$
for the bracket in the coefficient sum. Direct subtraction gives
$$
 D_{n,h}-S_{n,h}
 =\frac{H_{n-1,h-1}}{n-1}
 +\theta_h\frac{n-h-1}{n-1}H_{n-1,h}
 +\left(\frac{1-\theta_h}{g_{n+1}}-\rho_n\right)H_{n,h}.
$$
The first term is reserved for the path comparison below. Apply the
frozen recursion to the second term after summing with weights
$G_n W_{n,h}$.
Since $\prod_{j=n+1}^k\eta_j\le n(n-1)/(k(k-1))$, summing gives $G_n\le n(d-n+1)/d$ and hence
$\rho_n\le1/g_{n+1}-\rho_n/(d-n)$ for $n<d$.
Indeed $1/\rho_n=\eta_{n+1}+1/G_{n+1}\ge
g_{n+1}+n/[(n+1)(d-n)]$ and $g_{n+1}\le n/(n+1)$.
At $n=d$ simply use $\rho_d=0$. For $n<d$ the remaining coefficient
of $G_n W_{n,h}H_{n,h}$ after the shift is
$$
 (1-\theta_h)(1/g_{n+1}-\rho_n)-\theta_h\rho_n\frac{m-h}{d-n}
 \ \ge\ \rho_n\frac{1-\theta_h-\theta_h(m-h)}{d-n}.
$$
This is nonnegative unless $m\ge h^2$. For $m\ge h^2$ bound its negative
part by dropping $1-\theta_h$ and use
$$
 W_{n+1,h+1}\ge W_{n,h}\frac{n(m-h)}{h(h-1)(d-n)}.
$$
To see this, cancel the binomials and delete the first stay from a
free path starting at $(h,1)$. There are at most $h-2$ rises before
it since at free count $s$ the residual $p=s-2t$ cannot decrease below zero. The stay
exists since $m\ge2h-1$. Shift those initial rises one time later,
which increases their probabilities because
$p(3p+1+4t)/(2s(2p+1))=\frac{p}{2p+1}(1+(p+1)/(2s))$ increases in $s$
at fixed $t$. The deleted probability was at most one, and at most
$h-1$ original paths map to each new one. The reserved positive term
$G_{n+1}W_{n+1,h+1}H_{n,h}/n$ now suffices. The map $(n,h)\mapsto
(n+1,h+1)$ is injective. This leaves at least the sum of the strict scalar surpluses with
weights $G_n W_{n,h}$. At least one such weight is positive. Take
$n=i+2,h=2$ and only free steps. First stay until the last $t-1$
steps, then rise at every step. Since $m\ge2t$ each requested rise
has positive probability. The starting surplus is positive also
when $n=3$, where it is $3/2$. This proves the claimed strictness.

### A quantitative consequence

For $d\ge3$ each coefficient with $i=1$ is at least
$c_d=3/[(d-1)4^{d-3}]$. Indeed the path just used starts at $n=3$
with surplus $3/2$, has probability $2/(d-1)$ of choosing only free
slots and makes $d-3$ prescribed free transitions. Every allowed rise
has probability at least $1/3$ by the formula above, and every stay
at least $1/4$ by (2). Hence
$$
 V-\frac{A_{d-1}-1}{A_d-3}s\ \ge
 \frac{2\alpha_d c_d}{d^2}
 (\|f\otimes_1f\|^2-\|\operatorname{Sym}(f\otimes_1 f)\|^2).
$$
To see this, put $m=d-1$. Expand $Y^m+Z^m$ using $Y+Z,Y-Z$.
Only even powers of the difference occur, with positive coefficients.
Iterating
$$
 (Y+Z)C_p=\frac{p+1}{2p+1}C_{p+1}
           +\frac{p}{2p+1}(Y-Z)^2C_{p-1}
$$
by binomial comparison (omit the last term at zero) gives a nonnegative
combination of the free row polynomials. Its coefficients sum to one
by evaluation at $(1,0)$ and the $t=0$ coefficient is $2/\binom{2m}m$
by evaluation at $(1,1)$. Thus we can retain $c_d$ times the positive
$t$ part on each of the three orientations. By the placement formula
in Section 1 each such part pairs to twice the displayed difference
of squared norms. Multiply by $\alpha_d/(3d^2)$ to finish.

## 5. All-order algebra and replay

### Centered Hermite ratios

Put $\zeta_n=3\mu_n-n(n+1)$. We use
$$
 3/4\le\zeta_n\le3/4+1/n\quad(n\ge4),\qquad
 0<\eta_d\le1-2/d\quad(d\ge4).                                    \tag{5}
$$
By Vandermonde, $A_n=\sum_{k=0}^n f_n(k)$ with
$f_n(k)=\binom nk^2\binom{2k}k$. Then
$$
 n^2 A_n=(10n^2-10n+3)A_{n-1}-9(n-1)^2 A_{n-2}.
$$
Multiply the difference by $n^2$. The summand is $g(k+1)-g(k)$
with $g(k)=k^3(3k-4n)f_n(k)$, as follows by cancelling factorials.
For $x=\zeta_{n-1}$ the recurrence gives
$$
 n^2+n+\zeta_n=\frac{9n^4}{9n^2-9n+3-x+\delta},\qquad
 \delta=\frac{2(3n+x-3)}{A_{n-1}-1}.
$$
Check $4\le n\le13$ by the sums. Thereafter $0<\delta<6/n^3$
since $A_{n-1}-1\ge3^{n-1}-1\ge n^4$ by the unsquared multinomial
sum and induction. In the denominator use $x=3/4,\delta=6/n^3$
for the lower bound and $x=3/4+1/(n-1),\delta=0$ for the upper.
After clearing denominators the required differences have positive
constant term and nonnegative coefficients in $n-14$.

For $x=\zeta_{d-1},y=\zeta_{d-2}$ write
$$
 J=3d-3+x,\quad K=27d^2-78d+54+(5d-6)y,\quad
 E=9(d-1)J\alpha_{d-2},\quad B=2K\alpha_{d-1}.
$$
These are positive, using the exact values $\zeta_2=0,\zeta_3=3/5$
as needed, and $3\alpha_j=2j^2-j-\zeta_j$.
The ratio $E/B$ increases in $x$ and decreases in $y$.
The checker verifies $(d-2)(B-E)-dE>0$ directly at $d=4,5$
and at $x=3/4+1/(d-1),y=3/4$ by nonnegative coefficients in
$d-6$ thereafter. Thus $B>E$. The normalization in Section 2 gives
$\eta_d=E/(B-E)$, proving (5) with $a>0>b$.
In particular $C_{n,h}<0$ wherever present. In $Q(i)$ the factor
multiplying $bi/[24(2n-5)]$ is
$9(2n-5)(h-1)+9-\zeta_{n-2}>0$, so $H_{n,h}\ge0$.

### Polynomial certificate for Section 3

The checker uses SymPy polynomial arithmetic over the rationals. It
divides the surplus by the positive quantity
$$
 (-b_n/\alpha_n)\binom nh^2(n-h)(h-1)h^2 .
$$
The function **lift** uses $a/b$ in place of $a$, and one in place of
$b$, in the formulas for the two source polynomials. This produces
$P/b$ and $Q/b$. From the normalization of the two lifts,
$$
 \frac{\eta_n}{1+\eta_n}
   =-\frac{(n-1)^2(n-2)\alpha_{n-2}}{(a_n/b_n)\alpha_{n-1}} .
$$
Moreover $b_n/\alpha_n=-\eta_n/[n^2(n-1)^3(n-2)\alpha_{n-2}]$.
These give the ratio in **coeffs**. Dividing $H_{n-1,h-1}$ by
$(b_n/\alpha_n)\binom nh^2$ gives **incoming** at $(n,h)$. The binomial
ratios for $H_{n-1,h}$ and $H_{n,h}$ are $(n-h)/(h+1)$ and
$(n+1)/(h+1)$ respectively, each squared. Splitting at $h=2,3$ avoids
continuing a cancelled zero denominator to free count two.

Degrees $4,5$ use exact reference sums. For $n\ge6$ the three quantities
$(\zeta_{n-2},\zeta_{n-1},\zeta_n)$ vary independently in the boxes
above. For each such variable $\zeta_j$ substitute
$$
 \zeta_j=\frac{3j(1+x)+4x}{4j(1+x)},\qquad x\ge0 .
$$
Clear the denominator separately in the numerator and denominator
polynomials, to the degree in that variable. At the upper endpoint use
the coefficient of the highest power of $x$ and remove the positive
normalization $(4j)^{\deg_x}$. The checker ensures the substitution
retains that degree. For each $h=2,3,4$ put $n=6+v$, and on $h\ge5$
put $h=5+u,n=6+u+v$. In all cases the new variables are nonnegative.
After choosing a common sign for the numerator and denominator, every
monomial coefficient is nonnegative. At degrees zero or full in each
of the three projective variables, the coefficient constant in $u,v$
is strictly positive. This covers all faces of the closed box,
including all upper endpoints. It proves the displayed strict
inequality for every admissible order.

### Replay

Use Python 3.10 or later and uv from the repository root.
The first run may download SymPy 1.14.0 and its dependency.
With these cached, both commands also work with `uv run --offline --script`.

```sh
base=research/conjecture-K/code/uniform-chaos-codex-a6e3
uv run --script "$base/variance_lift.py"
uv run --script "$base/variance_scalar.py"
```

The [first script](../research/conjecture-K/code/uniform-chaos-codex-a6e3/variance_lift.py)
checks (2), the polynomial reduction of (3), the moment recurrence
and (5). The [second](../research/conjecture-K/code/uniform-chaos-codex-a6e3/variance_scalar.py)
checks the scalar inequality for the entire range. All arithmetic
is exact. The path comparison, sign transfer and tensor arguments
are paper proofs. No Lean formalization is claimed.

Agent-ID: codex-a6e3
