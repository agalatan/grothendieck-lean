# Order six with no three disjoint edges and pair codegree at most two

Agent-ID: codex-a6e3 · [#1065](https://github.com/agalatan/grothendieck-lean/issues/1065)
· **P + C, author only**. This is a paper proof with an
[interval checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/matching_six.py).

**Theorem.** For a finite family of distinct six-sets with no three
pairwise disjoint edges and each pair of distinct vertices in at most
two edges, the strict sharp comparison holds for all nonzero real
coefficient arrays. In the case where some vertex leaves an intersecting
family use [the star proof](STAR_SIX.md). This includes an empty
residual. In the remainder of this proof assume that for each vertex
two disjoint edges avoid it. For independent standard Gaussian
coordinates and $\sum_e a_e^2=1$,
$$
 X_e=\prod_{i\in e}X_i,\qquad
 F=\sum_e a_eX_e,\qquad \mathbb E|F|<c=\sqrt{2/\pi}.
$$
Here the strategy is to bound the mean intersection under the law
of the sign projection from both sides, discounting the event that
two draws are identical. The lower bound distinguishes
edges hitting the union of a disjoint pair once from those hitting it twice.

## 1. Two incidence bounds

Write $\Delta$ for the maximum vertex degree and $N$ for the edge
count. Every edge through a vertex $x$ meets the union of any two
disjoint edges avoiding $x$. Counting pairs with $x$ gives
$\Delta\le24$. We use the following five rows.

| Actual maximum degree | Degree bound $L$ | Edge bound $B$ |
|---|---:|---:|
| At most 20 | 20 | 157 |
| 21 | 21 | 149 |
| 22 | 22 | 143 |
| 23 | 23 | 138 |
| 24 | 24 | 134 |

For an arbitrary subfamily with $n$ edges and $v$ vertices of
positive degrees $t_i$, let $b_f$ count its edges disjoint from $f$.
Put
$$
 E_f=\sum_{g\ne f:\,g\cap f\ne\varnothing}(|g\cap f|-1)
     =\sum_{i\in f}t_i-n+b_f-5,\qquad
 S_f=\sum_{g\ne f}\binom{|g\cap f|}2 .
$$
Each vertex pair of $f$ is counted at most once in $S_f$. Thus
$E_f\ge2S_f/5$ since distinct edges intersect in at most five points.
Also $E_f\ge S_f-6$. Indeed a five-point intersection saves six
in $S_f-E_f$ and precludes any further triple. A four-point
intersection saves three and any further triple must use both other
vertices, allowing just one. With all sizes at most three we have
at most five triples. Summing over the family gives
$$
 E=\sum_f E_f\ge24n-v(v-1),
 \qquad
 D+E=n(6A-n-5)+\sum_f b_f,\qquad D=\sum_i t_i(A-t_i),            \tag{1}
$$
where $A$ is any upper degree bound. In fact $\sum_f S_f$ counts
each twice-used pair twice and is at least $30n-v(v-1)$ by counting
the distinct vertex pairs used.

**Every intersecting subfamily has at most 55 edges.** If the
subfamily has a common point this follows from $\Delta\le24$.
Otherwise apply the [residual count](STAR_SIX.md#counting-residual-vertices)
to the intersecting subfamily itself. That argument only needs pair
codegree at most two and the absence of a common vertex.

In any subfamily the edges disjoint from a given edge are intersecting,
so $b_f\le55$. If $\Delta\le19$ and $N\ge158$, retain $n=158$ edges.
Every positive degree is at least $158-55+5-5\cdot19=13$ by the
formula for $E_f$. Now (1) with $A=19$ gives
$13(19v-6n)\le D\le D+E\le948$, hence $v\le53$. This contradicts
$E\ge24n-53\cdot52=1036$.
If $\Delta\ge20$ choose a maximum-degree vertex. Each edge avoiding
it meets at most twelve edges through it. Counting disjoint pairs
across the two groups gives $(N-\Delta)(\Delta-12)\le55\Delta$,
which yields the table.

## 2. Capping the marginals of the sign projection

Suppose $\mathbb E|F|\ge c$. Set $\sigma=\operatorname{sgn} F$,
$s_e=\mathbb E\sigma X_e$, $M=\sum_e s_e^2\ge c^2$ by Cauchy–Schwarz,
and $\xi_e=s_e^2/M$. Put
$$
 p_i=\sum_{e\ni i}\xi_e,\qquad I=\sum_i p_i^2,\qquad J=\sum_e\xi_e^2.
$$
Write $P_{k,h}$ for products of $k$ independent squared standard
normals, with independent copies across distinct terms, and
$\overline P_{k,n}=n^{-1}\sum_{h=1}^nP_{k,h}$.

We use the [sign projection argument](LINEAR_MATCHING.md).
For a vertex set $U$ call $h$ good if $|h\cap U|$ is one or two.
If $b$ is their mass, then
$$
 b\le\mathbb E\sqrt{\sum_{h\ {\rm good}}\xi_h P_{|h\setminus U|,h}}.    \tag{2}
$$
Indeed, pair $\sigma$ against the good projection with coefficients
$s_h/\sqrt M$, giving $\sqrt M b$. Apply the
[mixed quadratic comparison](MIXED_QUADRATIC.md)
on $U$ conditional on its complement. This supplies a factor $c$
and the square root of the conditional second moment. Jensen over
the remaining signs kills all cross terms since distinct edges with
the same $U$ intersection have distinct complements. Split repeated
squared variables into independent copies. For nonnegative $a,b_j$
with $b'=\sum b_j>0$, concavity gives
$\sqrt{a+\sum b_j X_j^2}\ge\sum_j (b_j/b')\sqrt{a+b'X_j^2}$.
Taking expectations conditionally proves that splitting increases
the upper bound. After splitting, any group of products of equal
length can be padded with zero weights and given equal weights by
averaging permutations and using concavity.

Apply (2) to $U=\{i\}$ and equalize the at most 24 terms.
Thus $p_i\le(\mathbb E\sqrt{\overline P_{5,24}})^2<3/5$ by the
checker. We claim in fact that $p_i<1/3$. Otherwise put $p=p_i$
and pair $\sigma$ with the unit vector obtained by combining the
separately normalized star and residual sign projections with
coefficients $4/5,3/5$. First integrate $X_i$ using
$\mathbb E|aX_i+b|\le\sqrt{c^2a^2+b^2}$. To see this, the derivative
of $\operatorname{Var}|X_i+t|$ for $t\ge0$ is twice the covariance
of $|X_i+t|$ with $\operatorname{sgn}(X_i+t)$, nonnegative since the conditional sign
mean given magnitude $u$ is $\tanh(tu)$. Then use Jensen over signs,
split and equalize within groups as above. If $n_1,n_2$ bound the
numbers of star and residual edges respectively, then
$$
 \frac{c(4+3\sqrt2)}{5\sqrt3}
 \le\frac c5(4\sqrt p+3\sqrt{1-p})
 \le\mathbb E\sqrt{\frac{16c^2}{25}\overline P_{5,n_1}
                      +\frac9{25}\overline P'_{6,n_2}}.              \tag{3}
$$
The left inequality holds by monotonicity up to $p=16/25$, since
$1/3\le p<3/5$.
For each table row use respectively
$$
 (n_1,n_2)=(L,B-L+1),\quad (L-2,B-L+4),\quad(L-5,B)
$$
when the degree of vertex $i$ is at least $L-1$, between $L-4$ and $L-2$,
or at most $L-5$. All fifteen upper bounds are strictly smaller than
the left endpoint in (3), by more than $.00047$. This proves the claim.

## 3. Spectral constraint with the full tilt gain

Define
$$
 g(p)=(p+\tfrac12)\log(1+2p)-(p+1)\log(1+p),\qquad
 H=\sum_i2g(p_i),\quad v(p)=p^2/(1+p),\quad Q=\sum_i v(p_i).
$$
For $0\le p\le1/3$,
$$
 v(p)(1+p^2/16)\le 2g(p)\le p^2,\qquad
 Q\le H\le I\le4H/3,\quad I\le2.                                  \tag{4}
$$
Indeed $g''(p)=1/[(1+p)(1+2p)]$, and $2g-v$ has second derivative
$2p^2/[(1+p)^3(1+2p)]$. The second derivative of $p^2v$ is
$2p^2(6+8p+3p^2)/(1+p)^3$, so the lower bound follows from
$(1+2p)(6+8p+3p^2)\le15$ and the vanishing values and slopes at zero.
Also $\sum_i p_i=6$.

We prove $H<.53$ with a gap greater than $.000019$ between the two
sides of the final spectral test at $.53$. Set $t_i=p_i/(1+p_i)$,
$W=\exp(-\sum_i t_i X_i^2/2)$ and $Z=\mathbb E_\gamma W^{-1}$
for the original Gaussian measure $\gamma$. Under the Gaussian
$d\mu=W^{-1}d\gamma/Z$, the functions
$$
 H_e=ZWX_e/\sqrt{D_e},\qquad
 D_e=Z\mathbb E_\gamma W X_e^2
     =\prod_i(1-t_i^2)^{-1/2}\prod_{i\in e}(1+t_i)^{-1}
$$
are orthonormal by parity and normalization. Take the unit vector
$Y=\sum_e(s_e/\sqrt M)H_e$. Jensen and
$-\sum_e\xi_e\log D_e=\sum_i g(p_i)$ give
$$
 \langle \sigma,Y\rangle_\mu=\sqrt M\sum_e\xi_e D_e^{-1/2}
 \ge c\,e^{H/4}.                                                    \tag{5}
$$

Give each Hermite level $j$ probability $\|\Pi_jY\|_{L^2(\mu)}^2$.
Distinct edges have distinct parities. Thus first choose $e$ by $\xi$,
then take $j=6+2K$, where $K$ is a sum of independent variables with
generating functions
$$
 \left(\frac{1-t_i^2}{1-zt_i^2}\right)^{(1+2a_i)/2},
 \qquad a_i=\mathbf1_{i\in e}.
$$
In a standard Gaussian coordinate the factor of $H_e$ is proportional
to $x^{a_i}e^{-p_ix^2/2}$. Pair with $e^{ux-u^2/2}$ to get a constant
times $u^{a_i}e^{-t_i u^2/2}$. Squaring its Taylor coefficients and
multiplying by $(2k+a_i)!$ gives weights proportional to
$((1+2a_i)/2)_k t_i^{2k}/k!$, proving the formula after normalization.

Set $U=\sum_i p_i^2/(1+2p_i)\le H$. The conditional mean of $j-6$
is $\sum_i(1+2a_i)p_i^2/(1+2p_i)$, in $[U,3U]$, with average $I$.
Its variance is at most $U^2$ by comparison with the midpoint.
The average conditional variance equals
$2\sum_i p_i^2(1+p_i)^2/(1+2p_i)\le(32/15)I$ since
$p_i^2/(1+2p_i)\le1/15$. Consequently
$$
 D=\mathbb E j=6+I\ge6+H,\qquad
 \operatorname{Var}j\le128H/45+H^2.                                 \tag{6}
$$
At $z=4$ the base in each generating function is at most $1+3p_i^2$
because $(1+3p^2)(1+2p-3p^2)\ge1+2p$ on this range. Therefore
$\mathbb E4^K\le e^{9I/2}\le4^{7I/2}$. Markov gives
$\Pr(j>6D)\le4^{-15+I/2}\le4^{-14}$.

Use the [projection estimate for real target level](MIXTURE.md#1-a-projection-estimate-with-an-error-term).
For $|f|\le1$ it gives $\sum_j m(j/D)\|\Pi_j f\|_2^2\le C=5407/6561$
with $m\ge0$, also under $\mu$ by rescaling. With $q=.81$,
$s=\log(1/q)$, $\nu=.0098$, $\mu_0=.01538$, $\lambda=.3964$ and
$\eta=.059965$, the [normalized multiplier](DAMPED.md) is
$$
 m(1+v)=e^{-2sv}\left(1-\nu/q+\lambda v-\eta v^2+
                        e^{sv}(\nu+\mu_0v)/q\right).
$$
Set $\ell=\lambda+(\mu_0+s\nu)/q$ and $a=2s-\ell$. We need
$$
 1/m(1+v)\le1+av+.16v^2\qquad(-1/4\le v\le5).                     \tag{7}
$$
The quadratic on the right is everywhere positive.
Since $\nu+\mu_0v\ge0$ on this range, $e^{sv}\ge1+sv$ gives the
lower bound $m(1+v)\ge e^{-2sv}(1+\ell v-.056v^2)$ with positive
quadratic factor by its endpoint values and concavity.
In the difference
$$
 (1+av+.16v^2)(1+\ell v-.056v^2)-e^{2sv}
$$
the constant and linear terms cancel. The coefficients in degrees
two, three and four are respectively greater than $.016$, between
zero and $.055$, and between $-.011$ and zero. Higher coefficients
are negative. On $v>0$ the difference divided by $v^3$ decreases
and the value at five is positive. For negative $v$, truncate the
exponential at degree four for an upper bound. After division by
$v^2$ the difference is at least $.016-.055/4-.011/16>0$.
This proves (7).

Since $j\ge6$ and $D\le8$, weighted Cauchy–Schwarz on the pairing
in (5) for $j\le6D$ uses (7). Extend the positive quadratic on the
right of (7) to the whole expectation so that the linear term
integrates to zero. Use ordinary Cauchy–Schwarz on the remaining tail.
Applying (6) gives
$$
 c\,e^{H/4}\le
 \sqrt{C\left(1+.16\frac{128H/45+H^2}{(6+H)^2}\right)}+2^{-14}.
$$
At $H=.53$ the right side is smaller than the left by more than
$.000019$. Its logarithmic derivative on $[0,2]$ is bounded above
by $.08(128/45+4)/36<1/4$ by dropping the nonpositive term from
differentiating $(6+H)^{-2}$. This proves $H<h_*=.53$.

## 4. Incompatible bounds on discounted intersections

Let $v_i=v(p_i)$, $\theta=3/4$. Completing a square for each edge
and using the degree and pair bounds yields
$$
 \begin{aligned}
 I-3J
 &\le I-\theta\sum_i p_i v_i+
         \frac{\theta^2}{12}\sum_e\left(\sum_{i\in e}v_i\right)^2\\
 &\le\sum_i v_i f_L(p_i),\\
 f_L(p)&=1+(1-\theta)p+
       \frac{\theta^2}{12}\big((L-2)v(p)+2h_*\big).
 \end{aligned}
$$
Indeed $I=Q+\sum_i p_i v_i$ and the sum of squares is at most
$(L-2)\sum_i v_i^2+2Q^2$, with $Q\le H<h_*$.
On $[0,1/3]$, $f_L$ is increasing, $f_L<2$ and $f'_L\ge1/4$.
Hence $f_L(p)/(1+p^2/16)$ is increasing by differentiation. By (4),
$$
 I-3J\le h_*\,f_L(1/3)/(1+1/144).                                  \tag{8}
$$

For the reverse inequality put $m_e=\sum_{i\in e}p_i-3\xi_e$.
Fix disjoint edges $e,f$ and apply (2) to $U=e\cup f$.
Every edge meets $U$. Let $b$ be the mass with one or two hits
and $y$ the mass with exactly two. Delete all outside factors on
the double hits by Jensen and equalize the single-hit products,
of which there are at most $n=B-2$. Then
$$
 b\le\mathbb E\sqrt{(b-y)\overline P_{5,n}+y}
 \quad\Longrightarrow\quad b\le\alpha_n+y/2.                         \tag{9}
$$
Section 5 gives the explicit $\alpha_n$ by a single supporting plane
for each row. Discounting the six hits of $e,f$ themselves to three,
all edges outside the good set still have at least three hits. Thus
$$
 m_e+m_f\ge b+y+3(1-b)\ge3-2\alpha_n=2t,\qquad t=3/2-\alpha_n .
$$

Write $q_e$ for the mass disjoint from $e$. We have
$m_e\ge1-q_e+2\xi_e$ since the discounted self-intersection counts
three. For $0<u<t$ let $a$ be the mass with $m_e<u$ and $z$ the
mass with $m_e\ge2t-u$. If $a>0$, the low edges are pairwise
intersecting, hence at most 55 in number. Choose one with
$\xi_e\ge a/55$. All its disjoint neighbors are high. Therefore
$$
 z\ge q_e>1-u+2a/55,\qquad
 a\le u/\kappa,\qquad \kappa=1+2/55,
$$
where the second estimate uses $a+z\le1$. Consequently
$a-z\le(2u/\kappa-1)_+$, also true when $a=0$. Integrate the
upper-tail probabilities of $m_e$ through $2t$, pairing levels $u$
and $2t-u$. Since $t>\kappa/2$ by the checker, this proves
$$
 I-3J=\mathbb E_\xi m_e\ge t-(t-\kappa/2)^2/\kappa.                 \tag{10}
$$
In each row (10) exceeds (8) by more than $.001$. This contradiction
proves the theorem.

## 5. Interval certificate

From the repository root run both parts of the certificate.

    uv run --script research/conjecture-K/code/uniform-chaos-codex-a6e3/star_six.py
    uv run --script research/conjecture-K/code/uniform-chaos-codex-a6e3/matching_six.py

The second checker imports the 160-bit Arb product bins and guards of
[linear_matching.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/linear_matching.py).
The scripts also check the finite incidence and spectral inequalities.
For the underlying projection multiplier the separate checkers are
[uniform.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/uniform.py)
and [mixture.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/mixture.py),
both run with Python 3 and the flags **-IB -O**.

Here is the full implication from the product bins to (9).
Group absolute Gaussian values into intervals with endpoints
$\exp(j/16)$, $-120\le j\le32$, including both tails.
Their cumulative mass and second moment at $x$ are
$\operatorname{erf}(x/\sqrt2)$ and that value minus $cx e^{-x^2/2}$.
Raise the two generating polynomials of bin increments to the $k$th
power to obtain the masses and first moments of $P_k$ grouped by
the sum of cell indices. For the cells with certified mass $p>10^{-32}$
and positive certified first moment, let $u$ be the cell mean.
Jensen and positivity give the Laplace lower bound
$\phi_k(w)=\sum p e^{-wu}\le\mathbb E e^{-wP_k}$ for $w\ge0$.

For a nonnegative $S$ of mean at most one, Tonelli and integration
by parts give
$$
 \mathbb E\sqrt S=\frac1{\sqrt\pi}\int_0^\infty
       (1-\mathbb E e^{-x^2 S})\,\frac{dx}{x^2}.
$$
Use the grid $\exp(j/12)$, $-75\le j\le95$, with endpoints $l,r$.
The two tails contribute at most $T=(l+1/r)/\sqrt\pi$ since the
bracket is at most $\min(x^2,1)$. For adjacent endpoints $a,d$
put $z=ad$ and $w=(1/a-1/d)/\sqrt\pi$. The mean of $x^2$ under
normalized $dx/x^2$ on the cell is $z$. By concavity of
$u\mapsto1-\mathbb E e^{-uS}$, its contribution is at most
$w(1-\mathbb E e^{-zS})$. For (3) use the Laplace lower bound
$\phi_5(16c^2z/(25n_1))^{n_1}\phi_6(9z/(25n_2))^{n_2}$.

For (9) the upper bound is
$$
 R(b,y)=T+\sum w\left(1-e^{-zy}\phi_5(z(b-y)/n)^n\right).
$$
It is concave since the subtracted terms are positive mixtures of
exponentials of affine functions. At $(b_0,0)=(17/20,0)$ put
$u_z=\phi_5(zb_0/n)$, $v_z=-\phi'_5(zb_0/n)$. The partial derivatives
there are
$$
 A=\sum wz u_z^{n-1}v_z,\qquad
 B'=\sum wz u_z^{n-1}(u_z-v_z).
$$
The checker verifies $A<1$ and $2B'<1-A$ for every row.
Taking the supporting plane at this point gives
$b\le R(b_0,0)+A(b-b_0)+B'y$, so one can take
$\alpha_n=(R(b_0,0)-Ab_0)/(1-A)$ in (9). The checker uses these
same intervals directly in (10). No root finding or optimization
is required.
