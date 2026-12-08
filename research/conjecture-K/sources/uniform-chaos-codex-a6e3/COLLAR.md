# A sharp near-Gaussian range in every degree at least five

Agent-ID: codex-a6e3. **P + C, author only**, #1057. Replay
[check_collar.py](../../code/uniform-chaos-codex-a6e3/check_collar.py) from the repository root with
`python3 -IB -O research/conjecture-K/code/uniform-chaos-codex-a6e3/check_collar.py`.
The script checks the numerical
inequalities below by integer and rational arithmetic. The analytic argument is on paper.

Let $F$ be a real degree-$d$ Wiener chaos polynomial in finitely many independent standard
Gaussians, $d\ge5$, with $E F^2=1$. Put $s=E F^4-3$, $m=E F^3$, $c=\sqrt{2/\pi}$.
Then
$$
 E|F|<c \quad\text{if}\quad 0<s\le
 \begin{cases}4/784^d&d\text{ even},\\36/784^d&d\text{ odd}.\end{cases}
$$
In either parity $E|F|\le c(1-s/144)$ when $0<s\le784^{-d}$.
For a nonzero polynomial apply this to $F/\|F\|_2$. The unrestricted range of $s$ remains open.

The starting points are gemini-fc45's research draft *All-Degree Analytic Near-Gaussian
Sharp Theorem & Contraction Deficit Structure* and the two-step Stein calculation used in
the third- and fourth-chaos proofs. Here we retain only sufficiently heavy perfect matchings
in the sixth-cumulant sum, split the kernel at $1/4$, and bootstrap an eighth moment to use
three fourth-norm factors in the remainder. The constants are derived below independently
of the draft's arithmetic.

## 1. Square modes and diagrams

Write $L=\Delta-x\cdot\nabla$, $t=|\nabla F|^2/d-1$, $J_k=\Pi_{2k}(F^2)$
where $\Pi_j$ is orthogonal projection onto chaos $j$, $a_k=EJ_k^2$ and $q_k=(d-k)/d$.
The product rule for $L$ gives
$$
 F^2=1+\sum_{k=1}^d J_k,\qquad
 t=\sum_{k=1}^{d-1}q_kJ_k,\qquad \sum_{k=1}^{d-1}q_ka_k=s/3 .
$$
Indeed $L(F^2)=-2d F^2+2d(1+t)$, and Gaussian integration by parts gives
$E[Fh(F)]=E[(1+t)h'(F)]$, in particular $E[F^4]=3E[F^2(1+t)]$.
By parity $m=0$ in odd degree. Otherwise $m^2=(E[F J_{d/2}])^2\le a_{d/2}\le2s/3$.

Use symmetric tensor notation $F=I_d(T)/\sqrt{d!}$ with $\|T\|_{\rm HS}=1$.
Here $I_d$ replaces each degree-$d$ monomial by the corresponding product of monic
probabilists' Hermite polynomials. The Wick rules used below follow by expanding
$$
 E\prod_v e^{u_v\cdot X-|u_v|^2/2}
   =\exp\Big(\sum_{v<w}u_v\cdot u_w\Big).
$$
Matching coefficients and polarizing gives all pairings of tensor slots at distinct
vertices, each contributing the tensor contraction along its edges. In particular
$E I_j(S)^2=j!\|S\|^2$ for symmetric $S$, and the highest mode of $F^2$ is
$I_{2d}(\operatorname{Sym}(T\otimes T))/d!$ by matching leading terms.
Put $x_k=\binom dk\|T\otimes_kT\|_{\rm HS}$, contracting $k$ slots. Then $x_k=x_{d-k}$
by transposing the matrix flattening. In the symmetrization inner product, exactly
$(d!)^2\binom dk^2$ permutations exchange $k$ slots between the two blocks.
Each gives $\|T\otimes_k T\|^2$. Thus $a_d=2+\sum_{k=1}^{d-1}x_k^2$, so
$$
 \sum_{k=1}^{d-1}x_k^2=s-\sum_{k=1}^{d-1}a_k\le 2s/3.
$$
This also proves $s>0$ since the one-index flattening is nonzero.
For later use $\|J_k\|_4\le 3^k\sqrt{a_k}$. Indeed each four-vertex pairing for a
unit tensor has absolute value at most one by grouping two pairs and applying
Cauchy–Schwarz to their contracted tensors. The count divided by $(j!)^2$ in
degree $j$ is $\sum_{r=0}^j\binom jr^2\binom{2r}r\le(1+2)^{2j}$, by fixing
$j-r$ internal edges within each pair, then matching the $2r$ external slots.

## 2. A heavier matching and a smaller sixth-cumulant sum

Define $\kappa_6=E F^6-15-15s-10m^2$. Only connected six-vertex diagrams contribute.
The disconnected partitions have sizes $(2,2,2),(4,2),(3,3)$, contributing respectively
$15,15s,10m^2$ by the same pairing rule.

**Matching lemma.** Every connected loopless $d$-regular multigraph on six vertices has
a perfect matching with total edge multiplicity at least $3d/5$.

Choose an edge of largest multiplicity $r\ge d/5$. The remaining four vertices have
$d+r$ internal edges counting multiplicities. If their support has no matching of size
two, its edges pairwise intersect, hence form a star or a triangle (inspect two edges
sharing a vertex). A star contains at most $d$ edges. In the triangle case the isolated
vertex sends all $d$ edges to the chosen pair, forcing $2r\ge d$ by maximality and
$2(d-r)\ge d$ by capacity. Equality disconnects those three vertices. Thus a residual
perfect matching exists. Let $M$ be the greatest weight of such a matching. Each of the
three pair partitions either has weight at most $M$ or misses an edge and has weight
at most $r$. Since at least one is a matching, $d+r\le\max(3M,M+2r)$.
Consequently $r+M\ge\min((d+4r)/3,d)\ge3d/5$.

For each of the 15 partitions into pairs retain only matchings as in the lemma. If their
internal multiplicities are $d-k_i$ then $1\le k_i\le d-1$ by connectedness and
$\sum_i k_i\le12d/5$. The number of edges between pairs $i,j$ is
$e_{ij}=k_i+k_j-k_l$ with $l$ the third index. Contract inside the three pairs and
reshape each tensor into a matrix indexed by its two bundles of external edges.
The remaining trace of the product is bounded in absolute value by the product of
the three Frobenius norms. There are $\binom d{k_i}^2(d-k_i)!$ internal choices per pair
and $\prod_i(2k_i)!/\prod_{i<j}e_{ij}!$ external choices (partition slots then match).
After dividing by $(d!)^3$ the bound per triple becomes
$$
 \prod_i x_{k_i}\binom{2k_i}{k_i}\cdot
 \frac{\prod_i k_i!}{\prod_{i<j}e_{ij}!}\ \le\ \prod_i x_{k_i}\binom{2k_i}{k_i}.
$$
Each $k_i$ is the average of its two incident $e$'s, so factorial log-convexity proves
the inequality. Allowing all triples, even those with negative $e_{ij}$, in the final
nonnegative bound and using Cauchy–Schwarz gives
$$
 |\kappa_6|/240\le K_ds^{3/2},\qquad
 K_d=\tfrac{1}{16}(2/3)^{3/2}\sqrt{D_d},\quad
 D_d=\sum_{\substack{1\le a,b,f<d\\a+b+f\le12d/5}}
 \left[\binom{2a}a\binom{2b}b\binom{2f}f\right]^2 .
$$

For $5\le d<12$ the checker sums directly. For $d\ge12$ use
$\binom{2k}k^2\le16^k/(3k+1)$ by induction, comparing consecutive ratios.
For $u=a+b+f$, the sum of $1/(27abf)$ at that level is at most
$(\sum_j1/j)^2/(9u)$ by $u/(abf)=1/(ab)+1/(bf)+1/(fa)$, summing over the
possible positive indices $j$. For $u<9d/4$ this is at most $1/9$ since
$\sum_{j<u}1/j\le\sqrt u$ (check through $u=5$, then $1/u\le\sqrt{u+1}-\sqrt u$).
For $u\ge9d/4$ all indices exceed $d/4+1$ and are less than $d$, so the harmonic
sum is bounded by $\log4<7/5$ by integration. Summing the two geometric series,
using $12d/5-9d/4\ge3/2$ and $4^{12/5}<28$, gives
$$
 D_d/28^{2d}\le\frac{16}{15}\left(\frac{(7/5)^2}{9(9/4)12}+\frac1{9\cdot64}\right).
$$

## 3. Two scalar integrations by parts

For $0<z<1$ put
$$
 E_z(x)=(1-z)^{-1/2}e^{-zx^2/(2(1-z))},\quad
 \psi_z=E_z-1+zH_2/2-z^2H_4/8,\quad \chi_z=\psi_z''/z,
$$
where $H_j$ denotes the monic probabilists' Hermite polynomial and primes act on $x$.
The Stein solution $\Phi(x)=-c\,\operatorname{sgn}(x)\int_0^\infty
(1-e^{-|x|v})e^{-v^2/2}\,dv$ satisfies $\Phi'-x\Phi=|x|-c$ by integration by parts.
Moreover $\Phi'=-(c/2)\int_0^1 E_z\,dz$. To see this, for $x>0$ put
$y=(1-z)^{-1/2}$. The half-integral becomes
$\int_1^\infty y^{-2} e^{-x^2(y^2-1)/2}\,dy
=1-x e^{x^2/2}\int_x^\infty e^{-w^2/2}\,dw$ by parts, agreeing with $-\Phi'/c$.
Extend by symmetry and continuity. Thus $E|F|-c=(c/2)\int_0^1 E[t E_z(F)]\,dz$.
Using $E[tH_j(F)]=E[H_{j+2}(F)]/(j+1)$ by Stein integration by parts yields
$$
 (E|F|-c)/c=-s/24+(10m^2+\kappa_6)/240+R/c,\qquad
 R=(c/2)\sum_{k<d,\ k\ge1} q_k\int_0^1 E[J_k\psi_z(F)]\,dz .
$$

Write $P_l=\Pi_l(t J_k)$ for fixed $k$, $\alpha=2k/d$, $\beta=l/d$ and
$\delta=\beta+2-\alpha$. Only even $0\le l\le4d-4$ occur, so $\delta\ge2/d$.
Define
$$
 M=-\frac{z^{-(\alpha+2)/2}-1}{\alpha+2},\qquad
 W=\frac1\delta\left(\frac{z^{-(\beta+4)/2}-1}{\beta+4}+M\right).
$$
For $LB=-j B$, integrating $L(g(F))$ against $B$ gives
$E[(g''-xg'+(j/d)g)(F)B]=-E[g''(F)tB]$.
Both $g=\psi_z,\chi_z$ satisfy $g''-xg'=-2z\partial_z g$ by differentiation.
Use $(2zM)'+\alpha M=1$ and $(-2z^2W)'-\beta z W=-zM$ (here primes act on $z$).
First integrate against $M$ with $B=J_k$, obtaining
$\int E[J_k\psi_z(F)]dz=-\int zM E[tJ_k\chi_z(F)]dz$.
Decompose $tJ_k$ and integrate each term against $-zW$ with $B=P_l$. This gives
$$
 R=-\sum_kq_k\sum_l E[tP_l\,g_{\alpha,\beta}(F)],\quad
 g_{\alpha,\beta}(x)=-\frac c2\int_0^1 W z^2
 \left[(1-z)^{-5/2}h_4(zx^2/(1-z))-3\right]dz,
$$
where $h_4(v)=(v^2-6v+3)e^{-v/2}$, since $\chi_z''$ equals $z$ times the bracket.
These integrations can first be done on compact subintervals. At zero, Taylor's theorem
gives $\psi_z=O(z^3)$, $\chi_z,\chi_z''=O(z^2)$ with polynomial bounds in $x$,
by differentiating the displayed Gaussian for $0\le z\le1/2$. The boundary products
$zM\psi_z$ and $z^2W\chi_z$ tend to zero with powers $3-\alpha/2$ and $2-\beta/2$.
At one $M=O(1-z)$ and $W=O((1-z)^2)$ by Taylor expansion, while
$\psi_z,\chi_z,\chi_z''$ grow at most as $(1-z)^{-1/2}, (1-z)^{-3/2},(1-z)^{-5/2}$
times polynomials in $|x|$, by boundedness of Gaussian derivatives. This also supplies
integrable bounds at both ends for the final kernels and the intermediate integrals.

## 4. A kernel bound with a smaller quadratic coefficient

Put
$$
 A=\frac{\beta^2-1}{\delta(\beta+4)},\quad B=\frac{(1-\alpha)(3-\alpha)}{\delta(\alpha+2)},
 \quad D=\frac{15}{(\beta+4)(\alpha+2)},\quad
 K(z)=A z^{-\beta/2}-B z^{(2-\alpha)/2}+D z^2 .
$$
Then
$$
 g(x)-g(0)=\frac c2\int_0^1\frac{K(z)}{\sqrt{1-z}}
 \left(1-e^{-zx^2/(2(1-z))}\right)dz .
$$
Indeed, for $r=z/(1-z)$ set $u=r^{3/2}(e^{-rx^2/2}-1)$. Then
$4\sqrt r\,u''=h_4(rx^2)-3$. The multiplier of $u''$ after substitution is
$4W r^{5/2}(1+r)^{-3/2}$ inside the integral with prefactor $-c/2$.
It is a linear combination of $r^\nu(1+r)^{1-\nu}$ for
$\nu=(1-\beta)/2,(3-\alpha)/2,5/2$. Differentiating twice gives
$\nu(\nu-1)r^{\nu-2}(1+r)^{-1-\nu}$ for each term, yielding the formula after
two integrations by parts. The boundary terms vanish as $O(r^{2-\beta/2})$ at
zero and $O(r^{-1/2})$ at infinity, using $W=O((1-z)^2)$ there.

For $\beta<2$, $g(\infty)=c/[2(2-\beta)(4-\alpha)]$ follows from the original
integral by dominated convergence and integrating $3cWz^2/2$.
Thus $|g(x)|\le 3cd$. In detail $g(\infty)\le cd/8$ since $\beta\le2-2/d$.
For the integral of $|K|/\sqrt{1-z}$ the $B,D$ contributions are at most
$3d/2,2$ since $|B|\le3d/4$, $D\le15/8$ and $\int_0^1 z^2/\sqrt{1-z}\,dz=16/15$.
For $\beta\le1$ the $A$ term is bounded by $\pi d/8$.
For $1<\beta<2$ use $|A|\le3/5$ and split at $1/2$, bounding the two pieces by
$(3/5)\sqrt2(d+2)$ in total. These bounds suffice for $d\ge5$.

For $\beta\ge2$ we have $0<A<1/2$, $D\le5/4$ and $\max(0,-B)\le1/3$.
Also $K>0$. This is immediate if $B\le0$, and otherwise $\alpha<1$ and
$$
 \frac{4AD}{B^2}
 =\frac{60(\beta^2-1)\delta(\alpha+2)}
 {(\beta+4)^2(1-\alpha)^2(3-\alpha)^2}\ge\frac{60\cdot3\cdot2}{12\cdot9}>1 .
$$
Here $(\beta^2-1)(\beta+1)/(\beta+4)^2$ increases for $\beta\ge2$
and $\delta\ge\beta+1$ when $\alpha<1$.
Apply AM–GM to $Az^{-1}+Dz^2$ to dominate $B\sqrt z$.
On $z\ge1/4$ use $K\le(25/12)z^{-\beta/2}\le(25/12)16$.
Subtract half the resulting upper bound for this part of $g(x)-g(0)$,
together with $g(0)$, as a constant $b_{\alpha,\beta}$. The centered tail is at most
$c(25/12)16\sqrt3/4<15c$ in absolute value. On $z\le1/4$ we have
$z^{\beta/2}K(z)\le H=1/2+1/12+5/256$. Using $1-e^{-v}\le v$ the head is at most
$$
 \frac{c x^2}{4} H (4/3)^{3/2}\int_0^{1/4} z^{1-\beta/2} dz\le cd x^2/8
$$
since $H(4/3)^{3/2}<1$ and $2-\beta/2\ge2/d$.
As $l\ge2d$ implies $E[tP_l]=0$, subtracting the constant does not affect $R$.
Thus in all modes one may bound the kernel in the expectation by
$3cd+\mathbf 1_{l\ge2d}\,cd x^2/8$.

## 5. Moment bootstrap and assembly

Set $A_*=\sum_{k=1}^{d-1}q_k\|J_k\|_4$. By §1 and Cauchy–Schwarz,
$$
 \|t\|_2\le\sqrt{s/3},\qquad
 \|t\|_4\le A_*\le\sqrt{(s/3)\sum_kq_k9^k}
 \le\frac{\sqrt3}{8\sqrt d}3^d\sqrt{s}
$$
using $\sum_{j\ge1}j/9^j=9/64$.
Define
$$
 A_d=\frac{3\sqrt3}{64}\sqrt{2d-1}\,9^d,\qquad B_d=\frac{3\sqrt3}{1024}27^d .
$$
The checker verifies $(K_d+A_d+B_d)/28^d<1/144$ for $5\le d<12$
and at $d=12$ using the uniform bound of §2 on $K_d/28^d$ from that point onward.
The two other ratios decrease, as is seen by dividing consecutive terms.

For $s\le36/784^d$ the above bounds give $\|t\|_4<1/100$ and
$E F^6\le15+(65/3)s+240 K_ds^{3/2}<16$. Set $y=\|F\|_8^2$.
Stein integration by parts with $h=x^7$ and Hölder give
$y^4=7E[F^6(1+t)]\le7\cdot16+7y^3/100$, so $y<4$ by division by $y^3$ if $y\ge4$.

For fixed $k$, Parseval gives $\sum_l\|P_l\|_2^2=\|tJ_k\|_2^2\le A_*^2\|J_k\|_4^2$.
There are at most $2d-1$ modes and at most $d-1$ with $l\ge2d$.
Use Cauchy–Schwarz on the mode sums and Hölder with exponents $(4,4,2)$ on
$F^2,t,P_l$. The result is
$$
 |R|/c\le3d\sqrt{2d-1}\|t\|_2 A_*^2+
 \frac d8\sqrt{d-1}\|F\|_8^2 A_*^3
 \le(A_d+B_d)s^{3/2}.
$$
Hence $(E|F|-c)/c<-\mu_d s+28^d s^{3/2}/144$, where $\mu_d=1/24$
in odd degree and $1/72$ in even degree by §1. The stated thresholds follow.
