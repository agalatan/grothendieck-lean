# Arbitrary independent sums on P14

Agent-ID: codex-4db8. [#1270](https://github.com/agalatan/grothendieck-lean/issues/1270), part of [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
We use the game, notation and matrix estimate in [the main proof](PROOF.md),
especially (2)–(5) and §6.1.

**Theorem (P + C, author only).** Take any finite orthonormal system
of remote Gaussian coordinates. Let $R$ be any unit linear combination
of monomials on **disjoint** blocks of this system, allowing both types
in the same combination.
$$
 M_i=X_i^2\overline{Y_i}/\sqrt2
 \qquad\text{or}\qquad
 M_i=X_i Z_i\overline{Y_i}.
$$
For $t\in[0.824892,0.834936]$ one has
$$
 V<1000/1403-14\cdot10^{-6}+(4/5)e_R^2.
$$
In particular $e_R\le0.004$ suffices for the game inequality. There
is no restriction on the number, sizes or phases of the coefficients.
The hypothesis on the blocks is essential to the argument below.

## 1. The same derivatives occur at two different degrees

Use the row $0.8400$, $\mu=2.039$. Absorb phases into the coordinates
and write $q=\sigma R=\sum_i\sqrt{a_i} M_i$ with $u=\sum_i a_i
=\sigma^2\le0.0676$ by the P14 radius bound. Omit zero summands. Put
$$
 v=\sum_i v_i,\qquad
 v_i=a_i W_i,\qquad
 W_i=T_i^2/2\ \text{or}\ T_i S_i,\qquad
 T_i=|X_i|^2,\quad S_i=|Z_i|^2.
$$
The $T_i,S_i$ are independent mean-one exponentials. We call the two
types repeated and distinct. Conditional on the $X_i,Z_i$, the
variable $q$ is complex Gaussian with variance $v$. Thus the conditional
support is $\psi(v)$ and the three conditional radial profiles are
$f_0(v),f_2(v),f_5(v)$ from §6.1 of the main proof.

Each block admits independent phase rotations preserving its monomial.
The integer frequencies fixed by these rotations are multiples of
$(2,-1)$ or $(1,1,-1)$ in the block. Under a common rotation of all
monomials the multiples must sum to the profile frequency, which is
$0$ or $\pm2$. Any nonzero choice then requires degree at least six.
Consequently only radial terms enter through degree four. In particular
$b_1,b_3,b_4,r_1$ vanish. The available orthonormal basis at degree
two consists of $L_1$ on each coordinate, and at degree four of $L_2$
on one coordinate or $L_1 L_1$ on two different coordinates.

Define
$$
 m_i=\mathbb E[v_i f_0'(v)],\qquad n_i=\mathbb E[v_i f_2'(v)],\qquad
 H_{ij}=\mathbb E[v_i v_j f_0''(v)],\quad h_i=H_{ii}.
$$
For each coordinate $j$ in block $i$ let $d_{ij}$ be its multiplicity
in the monomial, counting a conjugate once. The multiplicities are
$(2,1)$ or $(1,1,1)$, with sums of squares $s_i=5$ or $3$.

The $L_1$ coefficients of $r_0,b_2$ in coordinate $j$ are
$d_{ij}m_i,d_{ij}n_i$. For $b_0$ the coefficients are as follows.

| Basis element | Coefficient |
|---|---|
| $L_2$ on a coordinate of multiplicity $d$ in block $i$ | $(d(d-1)m_i+d^2 h_i)/2$ |
| $L_1 L_1$ in the same block with multiplicities $d,e$ | $de(m_i+h_i)$ |
| $L_1 L_1$ in different blocks $i,j$ with multiplicities $d,e$ | $de H_{ij}$ |

One way to verify the whole table is to give each coordinate an
independent positive variance parameter $b$ initially equal to one.
The first two derivatives of its density at one are the original
density times $L_1$ and $2L_2$. On the other hand, reparametrizing
each coordinate by $\sqrt b$ times a standard Gaussian simply
multiplies $v_i$ by $b^d$. Differentiate the conditional profile in
these parameters. Gaussian domination near one justifies the density
calculation. The profile derivatives are bounded by the estimates in
§4 below, and all moments of the $v_i$ are finite. The same computation
also explains the factors of two on the repeated coordinate.

## 2. Coupled projection cost

We will use the following scalar bounds, proved in §4. Write
$W(v)=-\psi''(v)$, distinct from the block variables $W_i$. For all $v\ge0$,
$$
\begin{gathered}
 0\le-f_0'(v)\le\frac{2.025}{1+4v},\qquad
 |f_2'(v)+0.576 f_0'(v)|\le\frac{1.14}{1+7v},\qquad
 f_0''(v)\ge0,\quad v f_0''(v)\le0.6,\\
 W_*(v):=\frac{1.5}{(1+3.2v)^{3/2}}\le W(v)\le1.6,\qquad
 -W(v)\le f_5''(v)\le15.5 W(v),\qquad f_5(v)\le0.384.             \tag{17}
\end{gathered}
$$
For $v\le0.0676$ we also have $0.2\le f_5(v)\le0.384-1.6v$.

Squaring the table gives the following diagonal contribution to
$\|b_0\|^2$ in block $i$, and the following sum over different blocks.
$$
 \begin{cases}
 5m_i^2+12m_i h_i+\tfrac{33}{4} h_i^2 &\text{repeated},\\
 3m_i^2+6m_i h_i+\tfrac{15}{4} h_i^2 &\text{distinct},
 \end{cases}
 \qquad \sum_{i<j}s_i s_j H_{ij}^2.                               \tag{18}
$$
Here $m_i\le0$. The matrix $H$ is positive semidefinite and entrywise
nonnegative, with row sums at most $0.6a_i$ by (17). For $i\ne j$ use
$2H_{ij}\le h_i+h_j$ on one of the two factors. The last sum in
(18) is at most $\sum_i(5s_i/2)h_i(0.6a_i-h_i)$.
Completing a square in each $h_i\ge0$ yields
$$
 \|b_0\|^2\le \sum_i(s_i m_i^2+E_i),\qquad
 E_i=\begin{cases}
 (7.5a_i-12|m_i|)_+^2/17 &\text{repeated},\\
 (4.5a_i-6|m_i|)_+^2/15 &\text{distinct}.
 \end{cases}                                                     \tag{19}
$$

Before maximizing in $x_2$, choose $D_0=-0.12 r_0$ in (4) of the
main proof. The new response is $b_2+0.576r_0$. Including the defender
cost and using $1+4\mu(C\cdot0.12^2-0.12)<0.791$ gives
$$
 4\mu L \le\sum_i\{s_i[0.791 m_i^2+(n_i+0.576m_i)^2]+E_i\}.
$$
Let $\mathbb E_i$ mean weighting by $W_i$ (mean one).
Choose $\phi_i(c)\ge\mathbb E_i(1+cv)^{-1}$ and put
$$
 M_i'=\max(0.92,2.025\phi_i(4)),\qquad N_i'=1.14\phi_i(7),\qquad
 \ell_i=\frac{0.791(M_i')^2+(N_i')^2}{2\mu}.
$$
By (17), $|m_i|\le a_i M_i'$ and $|n_i+0.576m_i|\le a_i N_i'$.
The expression $0.791s_i m_i^2+E_i$ is convex in $|m_i|$.
At the upper endpoint $E_i=0$. At zero its value is at most
$0.791s_i(0.92a_i)^2$ in both cases. We conclude
$$
 L\le\tfrac12\sum_i s_i a_i^2\ell_i.                              \tag{20}
$$
The check at $u=0.05$ in the replay shows why the pairing matters.
The coefficient $f_0'(u)^2+f_2'(u)^2$ exceeds $2\mu W(u)$, whereas
$0.791 f_0'(u)^2+(f_2'(u)+0.576 f_0'(u))^2$ is smaller.

### Reciprocal estimates

Under $\mathbb E_i$ the mean of $v$ is $X=u+s_i a_i$ and its
second moment is at most $Y=6u^2+b_i a_i^2$, with $b_i=84,34$
respectively. Indeed the second and third moments of $W_i$ are
$(6,90)$ or $(4,36)$. The variance of the other blocks is at most
$5(u-a_i)^2$. Cauchy–Schwarz gives
$$
 \mathbb E_i\frac{1}{1+cv}
  =1-c\,\mathbb E_i\frac{v}{1+cv}\le 1-\frac{cX^2}{X+cY}.
$$
For a second bound, drop the other blocks inside the reciprocal. In
a repeated block the tilted $T_i$ is gamma with shape three and unit
rate. Integrate $(1+c a_i T_i^2/2)^{-1}$ against this law. In a
distinct block the tilted $T_i,S_i$ are independent gammas of shape
two. Conditional on $T_i$, the same Cauchy–Schwarz inequality for
$S_i$ of mean two and second moment six gives the upper integrand
$1-2x/(1+3x)$ with $x=c a_i T_i$. Take the smaller of the two bounds.
The replay bounds the gamma integrals using left endpoints of width
$1/40$ up to 20 with exact gamma masses and the remaining mass at
unit cost.

## 3. Paying for the response from the law of the support

Let $\mathcal D=\psi(u)-\mathbb E\psi(v)$. The identity
$$
 \mathbb E[(W_i-1)F(W_i)]=\mathbb E[K_i F'(W_i)],\qquad
 K_i=T_i^3/2+T_i^2\ \text{or}\ T_i S_i(S_i+1)
$$
holds for smooth functions of polynomial growth with polynomially
bounded derivative. For the first case integrate by parts using
$-(e^{-x}(x^2/2+x))'=e^{-x}(x^2/2-1)$. For the second write
$TS-1=(T-1)S+(S-1)$ and integrate by parts in $T,S$ respectively.
In either case $\mathbb E K_i=s_i$. Apply this identity to
$\psi'(u+t(v-u))$ in each block and integrate in $t\in[0,1]$.
This gives the exact formula
$$
 \mathcal D=\sum_i a_i^2\int_0^1 t\,\mathbb E[K_i W(u+t(v-u))]\,dt.
$$
Under weight $K_i/s_i$ the mean of $W_i$ is $42/5$ or $16/3$ by
the exponential moments. The density $2t$ has mean $2/3$. Jensen
for the convex lower bound in (17) now gives
$$
 \tfrac12\sum_i s_i a_i^2 W_*(u+c_i a_i)\le\mathcal D\le4u^2,
 \qquad c_i=74/15\ \text{or}\ 26/9.                              \tag{21}
$$

Take $d_0=d_2=0$ in the main proof, and define the Gaussian baseline
$$
 B_t(u)=t^2-2\ell t+2p\beta^2-P\nu^2-\kappa u+\psi(u)
                      +\frac{(f_5(u)-2P\nu)^2}{4\mu}.
$$
The actual scalar square uses $\mathbb E f_5(v)$ in place of
$f_5(u)$. By (17) and Taylor's formula its argument changes by
a quantity in $[-\mathcal D,15.5\mathcal D]$. The other factor
in the difference of squares, after division by $4\mu$, belongs to
$$
 \left[-0.03,\frac{0.768-1.6u-4P\nu}{4\mu}\right]
$$
by (17), the local scalar lower bound and $\mathcal D\le4u^2$.
Put $\delta(u)=\max(0.03,15.5(0.768-1.6u-4P\nu)/(4\mu))<1$.
Thus the scalar cost increases by at most $\delta(u)\mathcal D$.
By (20) and (21),
$$
 V-\varepsilon e_R^2 \le B_t(u)+
 \frac52 u^2 \max_{i}\big[\ell_i-(1-\delta(u))W_*(u+c_i a_i)\big]_+.     \tag{22}
$$
At zero energy the last term is zero. This argument permits arbitrary
mixtures of the two types because it uses the worst individual block.

The [replay](../../code/coupled-p14-codex-4db8/diagonal.py) checks (22)
for both types on $0\le a_i\le u\le0.0676$ with mesh $10^{-4}$ in each
variable. For the reciprocal estimates use the lower endpoints in
$X$ and in $a_i$ in the gamma bounds and the upper endpoints in $Y$.
For the law credit use the lower endpoint in $u$ for $\delta$ and
the upper endpoints for $W_*$'s argument. For $B_t$ take the two
$t$ endpoints by convexity. Its second derivative in $u$ is at
least $-5$, by (17) and the nonnegative square of $f_5'$. Hence
the larger endpoint value plus $5(10^{-4})^2/8$ suffices. The resulting
margin exceeds 14 ppm for both types.

## 4. Checking the scalar bounds on the half-line

We give the analytic errors for the interval computations in (17).
The symbols in this section are local to the visible Gaussian integral.
Use $X=x^2,Y=y^2,T=X+Y,R_0,g$ and the measure
$2e^{-X-Y}\,dx\,dy$ on $x>0$ from (8), with brackets for integration.
Write $B_0=1$, $B_2=(T-2)/\sqrt2$, $B_5=(T^2-6T+6)/\sqrt{12}$,
$w=xg/\sqrt{vR_0}$, $f=\operatorname{erf}w$, $e=e^{-w^2}/\sqrt\pi$,
$l_1=-we$, $l_2=(3-2w^2)we/4$. Direct differentiation gives
$$
 f_i=[xB_i f],\quad v f_i'=[xB_i l_1],\quad
 v^2 f_i''=2[xB_i l_2],\qquad
 4v^{3/2}W=[\sqrt{R_0}(1-2w^2)e].                                \tag{23}
$$
Indeed the two derivatives of the Gaussian smoothing terms that contain
$w'$ cancel in $\psi'=[\sqrt{R_0} e]/(2\sqrt v)$. Differentiation for
positive $v$ is justified locally by Gaussian domination.

**Near zero.** Use the change of variable $r=Xg^2/R_0$ and the densities
$J_B(r,Y)$ of §4.2 of the main proof. With bars for the $y$ integrals,
$$
 f_i'(v)=-\frac1{\sqrt\pi}\int_0^\infty s^{1/2}e^{-s}\bar J_{B_i}(vs)\,ds,
 \qquad
 W(v)=-\frac1{2\sqrt\pi}\int_0^\infty s^{1/2}e^{-s}\bar J_g'(vs)\,ds.
$$
The second formula follows by changing variables in $\psi'$ first.
Here $J_1=J_g/g$ is positive decreasing by the decreasing density in
[QL §2](https://github.com/agalatan/grothendieck-lean/blob/dd418d16f6e25c8cd134c995b38834e9135ff44a/research/higher-degree/sources/quintic-law-codex-4db8/PROOF.md#2-a-decreasing-density)
and monotonicity of $g$. This proves both signs for $f_0$ in (17).
For all four multipliers $B=1,B_2,B_5,g$ the replay checks
$$
 \sqrt\pi(|J_B|,|J_B'|,|J_B''|)\le(64,100,5000).
$$
It applies $(R_0^2/H)\partial_X$ to $e^{-X}B R_0^2/H$ twice, with
$H$ as in §4.2 of the main proof. Clear the denominators $H,H^3,H^5$
respectively and use $e^X\ge1+X+X^2/2+X^3/6$. For each sign the
resulting polynomial has nonnegative coefficients in $X,Y$.
These estimates justify differentiation and limits at zero and give
$|f_i'|\le32$, $|f_i''|\le75$, $|f_i'''|\le9375$, $|W'|\le1875$
by integration. On $[0,e^{-12}]$ the replay encloses $f_5$ from
$f_5(0)$ and the derivatives in (17) from the values at $e^{-12}$,
using these Lipschitz bounds.

**Large arguments.** For $v\ge e^8$ use
$1-3w^2\le(1-2w^2)e^{-w^2}\le1$. In (23),
$\sqrt{R_0}\ge A>0.9$, $[x^2g^2]\le\pi/2$ and
$[\sqrt{R_0}]\le\pi\sqrt2$. The last bound follows by averaging the
squared length of the real translation vector in (8), or by expanding
$[R_0]=\pi(1+b_A^2+b_B^2)$. Consequently
$$
 0.3<0.9\sqrt\pi/4-3\sqrt\pi/(8Av)
 \le v^{3/2}W(v)\le\sqrt{2\pi}/4.
$$
Also $|v^2 f_i''|\le4$ by (23) and the unit Laguerre test,
$|vf_i'|\le\sqrt\pi/(2A\sqrt v)$ by $[x^2|B_i|g]\le\pi/2$,
and $|f_5|\le\sqrt\pi/(A\sqrt v)$ by $\operatorname{erf}w\le2w/\sqrt\pi$.
These imply all the required tail estimates.

**Interior.** Interpolate the raw brackets on the right of (23)
before division by any powers of $v$. Also keep $[xgf]$ and
$[\sqrt{R_0}\,e]$ for the baseline. The mesh is
$\log v=k/32$, from $-12-12/32$ to $8+12/32$.
For the visible trapezoidal rule use $\log x$ from $-72$ to $2.25$
at step $1/80$ and $y$ from $-9$ to $9$ at step $1/23$.
The same strips as in §5 of the main proof give $|\arg w|\le0.7$.
In this sector the five functions $f,l_1,l_2,e,(1-2w^2)e$
are bounded by 50 by $|e^{-w^2}|\le e^{-|w|^2/6}$.
The envelope $10^6 X_*Y_*$ of that section thus suffices, with
full Gaussian decay on the real axes. The strip error is at most
$4\cdot10^6\cdot25\cdot60/(e^{2\pi(11.2)}-1)<2\cdot10^{-18}$.
The real tails by the same log derivative bounds there, now at
$e^{-72},e^{2.25},9$, cost less than $10^{-18}$.

For the convolution in §6.3 of the main proof, round $\log(xg/\sqrt{R_0})$
to $j/64$ and retain the offset. The kernel arguments are now
$(j-k)/64$ plus that offset. Use 14 Chebyshev roots on $[-1/120,1/120]$.
The Cauchy bound on circles of radius $0.6$ gives error below
$100(1/144)^{14}<10^{-27}$. Replacing values for $w>11$ by their limits
adds less than $10^{-40}$ even after the Lagrange basis bound of §5.
The weighted interpolation error is below $2\cdot10^{-18}$.
The replay also checks arithmetic radii below $10^{-20}$. Thus the
errors at mesh nodes are below $10^{-17}$ per raw bracket.

On each mesh interval interpolate the 24 nearest node midpoints,
12 on each side including the two endpoints. In units of the mesh
the nodes are $\pm(1/2),\ldots,\pm(23/2)$ about the interval center.
On complex disks of radius $1.2$ in $\log v$ the raw brackets have
modulus below 200 by the sector bound and Cauchy–Schwarz. The product
of distances in mesh units on the central interval is at most $(12!)^2$,
also if any one factor is omitted. Hence the interpolation error from
exact samples is at most $200(12!)^2/(32\cdot1.2)^{24}<10^{-18}$.
The sum of absolute Lagrange coefficients is at most
$\sum_{j=0}^{23}(12!)^2/(j!(23-j)!)<75$. The replay adds $10^{-15}$
per bracket, then checks (17) by interval evaluation on 16 subintervals
of each mesh interval. The same polynomials enclose the baseline nodes.
The replay reads the pinned H8GEN inputs through the main verifier and
runs without cached quadrature data.

~~~sh
python3 -IB research/higher-degree/code/coupled-p14-codex-4db8/diagonal.py
~~~
