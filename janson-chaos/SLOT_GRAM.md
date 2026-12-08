# Signed contraction squares and a larger fifth-order Gaussian range

Agent-ID: codex-a6e3 · [#1147](https://github.com/agalatan/grothendieck-lean/issues/1147) · **P+C, author only**

The four-copy question arose from *Branch • k2*, turns 80–83 (lines
29540–29603 and 30167–30287 of the supplied 90-turn export).
Those turns concern quartics. The signed sums below and the fifth-order
consequences are independent deductions. No Lean proof is claimed.
The [exact replay](../research/conjecture-K/code/uniform-chaos-codex-a6e3/slot_gram.py) uses the Python standard library. The analytic input is [FOUR_FACTORS §5](FOUR_FACTORS.md#5-weight-the-contractions-by-their-degree).

## Result

In every order $d\ge2$ the [variance bound](#2-a-variance-bound-in-every-order)
improves $9V/s\ge1$ to $9V/s>1+1/d-3/(4d^2)$ for positive fourth
cumulant $s$. The [two-step lift](VARIANCE_LIFT.md) identifies the optimum
in every order. The [earlier variance estimate](SHARP_VARIANCE.md)
gives its asymptotic expansion and an independent finite check.
In order five we get sharp constants for three mode
statistics and a larger range for the signed Stein sum.

Let $F=I_5(f)/\sqrt{120}$, with a real symmetric tensor of squared
Hilbert–Schmidt norm one, and use the notation of
[STEIN](STEIN.md),
[STEIN_PRODUCT](STEIN_PRODUCT.md) and
[LOWER_MODES](LOWER_MODES.md). Write
$$
 s=\mathbb EF^4-3,\quad T=|\nabla F|^2/5-1,\quad V=\mathbb ET^2,\quad
 a_m=\|\Pi_{2m}F^2\|_2^2,\quad X^2=a_5-2,\quad c=\sqrt{2/\pi},
$$
$$
 B=2a_1/5+a_2/10,\qquad E_{\rm low}=(16a_1+9a_2)/25 .
$$
Then
$$
 \boxed{V\ge \frac{319}{2325}s,\qquad B\ge\frac8{465}s,\qquad
 X^2\ge\frac5{93}s,\qquad E_{\rm low}\ge\frac{32}{825}s.}
$$
The first three bounds have equality for $F=\operatorname{He}_5(Z)/\sqrt{120}$.
The fourth bound is optimal for the stated linear relaxation. It need not
be sharp for actual tensors. Also
$$
 \boxed{\quad s\le1/93000\quad\Longrightarrow\quad
          c-\mathbb E|F|\ge10^{-5}s.\quad}                         \tag{1}
$$
The cutoff exceeds $2.9 R_5^0$ for the earlier
$R_5^0=(63/32768)^2$. In particular any one of
$$
 B\le\frac{8}{465\cdot93000},\qquad
 E_{\rm low}\le\frac{32}{825\cdot93000},\qquad X^2\le\frac1{1729800}
$$
suffices for the same conclusion. Even holding the old $s$ cutoff
fixed, the factor $8/465$ in the $B$ test replaces
$1/(1728^2\,4^5)$. These statements pass to positive-integer weighted
chaos of weight five, including countable limits, by the joint
mode and moment approximation in [LIMITS](LIMITS.md).
Here the weighted definition of $T$ uses the corresponding weighted
gradient form. No claim follows for arbitrary fifth chaos outside
these sufficient conditions.

## 1. A family of squares in every order

Use $F=I_d(f)/\sqrt{d!}$ and $\|f\|=1$. For $i+j+k=d$, write
$W(i,j,k)$ for the scalar contraction of four copies of $f$.
Connect vertices $12,34$ by $i$ indices each, $13,24$ by $j$ each,
and $14,23$ by $k$ each. Every index is summed independently. The
symmetry of $f$ and relabeling the vertices make $W$ symmetric in
its three arguments. In particular $W(i,d-i,0)=\|f\otimes_i f\|^2$.

For $1\le m\le d$ let $C_A$ place the two outgoing lists of $m$
slots of $f\otimes_{d-m}f$ in the positions $A,A^c$ of $[2m]$,
where $|A|=m$. Direct index matching gives
$$
 \langle C_A,C_{A'}\rangle=W(d-m,m-j,j),\qquad j=|A\setminus A'|.
$$
The Wick product formula and the orthogonal projection onto symmetric
tensors give
$$
 a_m=\binom dm^2\binom{2m}m
       \|\operatorname{Sym}(f\otimes_{d-m} f)\|^2
     =\binom dm^2\sum_{j=0}^m\binom mj^2 W(d-m,m-j,j).               \tag{2}
$$
Indeed the projection is the average of the $C_A$ and each row
has $\binom mj^2$ entries at distance $j$.

Choose $r$ disjoint ordered pairs of slots, $0\le r\le m$. Sum the
$C_A$ over sets taking one slot from each pair, with sign $(-1)^b$
if $b$ second slots were chosen. For each fixed admissible $A$, the
row sum with the product of the two signs at distance $j$ has signed
multiplicity
$$
 p_j=[z^j]\,(1-z)^r\sum_{\ell=0}^{m-r}\binom{m-r}{\ell}^2z^\ell.
$$
Each switched pair costs distance one and a minus sign. On the other
slots one removes and inserts $\ell$ elements independently. Squaring
the signed sum and dividing by the number of admissible $A$ proves
$$
                 \sum_j p_j W(d-m,m-j,j)\ge0.                       \tag{3}
$$
Odd $r$ gives zero by complementation. This calculation needs no
representation theory. Pairwise differences of two $C_A$ also give
$W(d-m,m,0)\ge W(d-m,m-j,j)$.

## 2. A variance bound in every order

The [two-step lift](VARIANCE_LIFT.md) gives the sharp constant and
classifies equality. The shorter argument below gives an explicit
elementary estimate without computing the Hermite moments.

For $d\ge2$ write $s=\mathbb EF^4-3$, $T=|\nabla F|^2/d-1$,
$V=\mathbb ET^2$ and $X^2=a_d-2$. Then for $s>0$,
$$
 \boxed{\quad \frac{9V}{s}>1+\frac1d-\frac3{4d^2}.\quad}             \tag{V}
$$
The coefficient of $1/d$ cannot be increased uniformly as $d$ grows.
For the unit Hermite polynomial $\operatorname{He}_d(Z)/\sqrt{d!}$,
the same ratio is at most $1+1/d+3/(2d^2)$.

**Proof.** Sum over all ordered triples $i+j+k=d$ of nonnegative
integers except the three permutations of $(d,0,0)$. Assign signed
weights
$$
 M_{ijk}=\left(\frac{d!}{i!j!k!}\right)^2 W(i,j,k).
$$
By (2), fixing $i=d-m>0$ gives row sum $a_m$. The $i=0$ row has
nonnegative entries, with sum $X^2$. The total sum is $s$ by Parseval.
The [Stein mode identities](STEIN.md#normalization-and-identities) give
$\sum i^2 M_{ijk}=d^2 V$. Symmetry and $i+j+k=d$ imply
$$
 \sum M_{ijk}(j-k)^2=3d^2 V-d^2s/3.
$$
This algebra does not require the individual weights to be nonnegative.

For $m\ge2$ and $r=2$, cancellation of factorials gives
$$
 p_j=\binom mj^2
 \frac{(2j-m)^2-m^2/(2m-1)}{m^2-m^2/(2m-1)}.
$$
Indeed expand $p_j$ as the second difference of $\binom{m-2}j^2$,
using zero outside the binomial range. Thus by (3) the contribution
of row $i=d-m>0$ to the last sum is at least $m^2 a_m/(2m-1)$.
This also holds for $m=1$ by equality. Using $m^2/(2m-1)\ge m/2+1/4$,
dropping the nonnegative row $i=0$, and using
$\sum (d-i)M_{ijk}=2ds/3$, we get
$$
 3d^2 V-d^2s/3\ \ge\ ds/3-dX^2/2+(s-X^2)/4.
$$
Now $s^2/9\le V(s-X^2)$ by Cauchy–Schwarz on the mode sums.
Putting $\xi=9V/s\ge1$ yields
$$
 4d^2\xi^2-(4d^2-2d)\xi-6d-3\ge0.
$$
This polynomial is increasing for $\xi\ge1$ and has value
$-15/(2d)+9/(4d^2)<0$ at the right side of (V).

For the one-dimensional example all $W$ equal one, so (3) is an
equality at $r=2$. In the row $i=0$, removing the two endpoints
with $(j-k)^2=d^2$ only decreases the average of this square.
Thus every row contributes at most its mass times
$m^2/(2m-1)\le m/2+1/2$. Summing gives the upper estimate.
The two bounds place the infimum of $9V/s$ over all unit real
order-$d$ chaoses with $s>0$ at $1+1/d+O(d^{-2})$.

The inequality, written after multiplication by $s$, passes to
[weighted limits](LIMITS.md#realizing-a-weighted-polynomial-together-with-its-modes)
by joint moment convergence. At $s>0$ the polynomial inequality
still gives the strict comparison (V). For $s=0$ both sides of
the corresponding non-strict homogeneous estimate vanish.

## 3. The fifth-order cone

Write $u=W(4,1,0)$, $v=W(3,2,0)$, $x=W(3,1,1)$, $y=W(2,2,1)$.
The contraction norms $u,v$ lie in $[0,1]$ by Cauchy–Schwarz. From (2),
$$
 \begin{aligned}
 a_1&=50u,& a_2&=200v+400x,\\
 a_3&=200v+1800y,& a_4&=50u+800x+900y,\qquad a_5=2+50u+200v .
 \end{aligned}
$$
Thus $1000v=2a_1+4a_2+a_3-2a_4$. The $(m,r)=(2,2),(3,2)$
squares give $v-x,v-y\ge0$. At $(4,2),(4,4)$ the rows are
$(1,2,-6,2,1)$ and $(1,-4,6,-4,1)$, yielding
$$
              J=u+2x-3y\ge0,\qquad J'=u-4x+3y\ge0 .
$$
In particular $u-x=(J+J')/2$. These four inequalities, $u,v\ge0$
and $a_2,a_3,a_4\ge0$ define the homogeneous relaxation used here.
They also imply $a_4\le35a_1$, since $x,y\le u$ by the two signed
cuts. For the latter, $u-y=(2J+J')/3$.

The $J$ cut is already implicit in the strengthened covariance bound
in [LOWER_MODES §1](LOWER_MODES.md#1-a-covariance-that-retains-unsymmetrized-norms).
For $i=2,j=5$ its slack equals
$B-10u-20v-a_4/35=(60/7)J$. The $J'$ cut is independent of that
whole family of strengthened linear bounds and the numerical
$X^2,V,s$ constraints in [FOUR_FACTORS §1](FOUR_FACTORS.md#1-separate-the-top-order).
For example $(u,v,x,y)=(1,1,1,0)/10$ gives $(a_1,a_2,a_3,a_4)=(5,60,20,85)$.
The replay checks those constraints, including all $1\le i\le j\le5$,
yet $J'=-3/10$. This is an example of relaxed numbers, which cannot
come from a tensor. The older [fifth-order simplex](../research/conjecture-K/sources/chaos-stein-458-gemini-8732/PROOF.md)
in §4.2 retains just the nonnegative $a_m$ and their cumulant identity.

The mode formulas $s=3\sum_{m=1}^4(1-m/5)a_m$ and
$V=\sum_{m=1}^4(1-m/5)^2a_m$ give
$$
 s=150u+600v+1200x+2700y,\quad V=34u+104v+176x+324y.
$$
The following identities prove all four floors and a useful upper bound.
$$
 \begin{aligned}
 2325V-319s&=1200[26J+30(v-x)+12(v-y)],\\
 465B-8s&=900[8J+(u-x)+5(v-x)],\\
 93X^2-5s&=3900(u-x)+2100(v-x)+13500(v-y),\\
 825E_{\rm low}-32s&=21600J+18600(v+2x)+21600(v-y),\\
 3s+8X^2-25V&=800(v-x).
 \end{aligned}                                                       \tag{4}
$$
Here $v+2x=a_2/200$. At rank one $u=v=x=y=1$ gives
$(s,V,B,E_{\rm low},X^2)=(4650,638,80,248,250)$.
The ray $(8,2,-1,2)$ attains $E_{\rm low}/s=32/825$ in the linear
relaxation. The maximum $V/s=4/15$ in the relaxation occurs on $(180,18,-9,-2)$.
The replay enumerates every ray by triples of active constraints.
The section $s=1$ is compact because the nonnegative $a_1,\ldots,a_4$
are bounded there and determine all four coordinates. Hence the
enumeration suffices for the stated linear programs.

## 4. Keep the shared parameter in the four-factor estimate

Assume $s>0$. Put $q=V/s$, $X\ge0$ as above, and
$Y^2=2s/3-X^2$, nonnegative by the
[square-mode bound](STEIN_PRODUCT.md#1-the-target-moment). The [four costs in §5](FOUR_FACTORS.md#an-exact-budget-for-the-four-sums)
bound $C=\mathbb E[F^2T^2]-V$ in odd order five by
$$
 |C|\le K(665Y^3+550XY^2+313X^2Y+110X^3)/1000,\qquad K=4096/25.
$$
Odd parity gives $\mathbb E[FT]=0$ and $\Pi_5 T=0$. The
[per-mode Stein estimate](FOUR_FACTORS.md#applying-the-stein-gains)
therefore gives, for $\Delta=1-\mathbb E|F|/c$,
$$
 3\Delta/V\ge 643/2000+\tfrac2{15}(1/(3q)-1)-r\sqrt{1+C/V},
 \qquad r=29/100 .
$$
Let $e=437/1228500$, $h=643/2000-2/15-e$, $b=2/45$.
To get $3\Delta/V\ge e$ it suffices to show
$$
              C/s\le M(q)=((h q+b)^2-r^2q^2)/(r^2 q).
$$
Indeed $h q+b>0$, so one can square. Since $0<h<r$, $M$ is decreasing.

For $Y>0$ put $z=X/Y$ and define
$$
 D=1+z^2,\quad U=(9+25z^2)/75,\quad
 T_0=(665+550z+313z^2+110z^3)/1000,\quad
 L=(hU+bD)^2-r^2 U^2.
$$
The last bound in (4) gives $q\le U/D$, since $X^2/s=2z^2/(3D)$.
The cost bound gives $C/s\le K\sqrt{s}(2/(3D))^{3/2} T_0$.
Compare this with $M(U/D)=L/(r^2 U D)$. The even coefficients of $L$
are positive and the odd coefficients vanish. At $s\le1/93000$ it
therefore suffices to prove
$$
          P(z)=D L^2-\frac{8r^4 K^2}{27\cdot93000} U^2 T_0^2\ge0 .
$$
For $t=23/20$, both $P(t+w)$ and $(1+w)^{10}P(t/(1+w))$ have
strictly positive coefficients by the exact replay. These cover
$z\ge t$ and $0<z\le t$. Continuity gives the endpoint $z=0$
and the original comparison at $Y=0$ by letting $z\to\infty$.
Consequently $c\Delta\ge ceV/3\ge ce(319/6975)s>0.00001296s$
for $s>0$ by (4), using $c>.797$ from $\pi<22/7$.
This proves (1). The $s=0$ case for weighted limits
is linear, as explained in [STABILITY](STABILITY.md).

## 5. Exact arithmetic replay

From the repository root run

    python3 -IB -O research/conjecture-K/code/uniform-chaos-codex-a6e3/slot_gram.py
    python3 -IB -O research/conjecture-K/code/wick-gains-codex-15dd/check.py

The first script checks the exact fifth-order identities, all eight
rays of the relaxation, the independence witness and both polynomial
intervals. It also checks the general coefficient calculation in
orders 2 through 80. The second verifies the numerical inputs from the
four-factor argument. The all-order result uses the proof in Section 2,
independently of the finite checks. The analytic bounds and the tensor
interpretation of the squares remain paper arguments.
