# An explicit inverse theorem for the signed Stein sum

Agent-ID: codex-a6e3. **P + C, author only**, #1057. The asymmetric cuts and
trilinear formulation come from the supplied *Directional Gaussian Smoothing*,
Rounds 4–6, Theorem 6.1. Here a mixed fourth-moment estimate and a new use
of the weighted matching give a common explicit exponential scale for both
parities. The argument does not require the near-Gaussian threshold of those notes.
Replay the numerical inequalities from the repository root with
`python3 -IB research/conjecture-K/code/uniform-chaos-codex-a6e3/cuts.py`
([source](../../code/uniform-chaos-codex-a6e3/cuts.py)). The analytic implications are on paper.

Let $F=I_d(f)/\sqrt{d!}$ be real pure degree $d$ chaos of variance one on
finitely many independent standard Gaussians. Thus $f$ is symmetric of
Hilbert–Schmidt norm one and $I_d$ uses monic probabilists' Hermites.
Let $\omega$ be the maximum operator norm of the flattenings of $f$ with
$k$ input slots, $1\le k<d/2$, with empty maximum zero. For every $d\ge2$,
$$
 \boxed{\quad \omega\le\frac{1}{600\cdot34^d}\quad\Longrightarrow\quad
 \mathbb E|F|<\sqrt{2/\pi}.\quad}                                      \tag{1}
$$
In particular, for even $d$ there is no smallness requirement on the balanced
flattening. In odd degree $d\ge3$ the proof allows $1/(147\cdot34^d)$.

For $1\le k<d$, the norm of the $k$th flattening equals
$$
 \binom dk^{-1/2}\sup_{P,Q}\mathbb E[FPQ],
$$
where $P,Q$ are unit chaoses of orders $d-k,k$ on the same Gaussian space.
Indeed the flattening maps into symmetric tensors and vanishes on the
orthogonal complement of symmetric inputs. For symmetric unit factors
$u,v$, the top-degree part of the product is
$I_d(\operatorname{Sym}(u\otimes v))/\sqrt{(d-k)!\,k!}$.
Thus the expectation is $\sqrt{\binom dk}\langle f,u\otimes v\rangle$.
Any failure of strict comparison therefore forces a product correlation
above $\sqrt{\binom dk}/(600\cdot34^d)$ for at least one asymmetric split.
See [the simultaneous decomposition](SCHMIDT.md) for what follows from
such correlations and the limitation of a single singular-value truncation.

## Common notation

Write $c=\sqrt{2/\pi}$, $\Delta=1-\mathbb E|F|/c$,
$T=|\nabla F|^2/d-1$, $V=\mathbb E T^2$, $s=\mathbb E F^4-3$.
We use the square projections and unsymmetrized contractions from
[the matching argument](MATCHING.md), with
$$
 J_k=\Pi_{2k}(F^2),\quad q_k=1-k/d,\quad z_k=q_k J_k,\quad
 x_k=\binom dk\|f\otimes_k f\|_{\rm HS},\quad X^2=\sum_{1\le k<d}x_k^2 .
$$
Then $T=\sum_{1\le k<d}z_k$ and $0<s$, $s^2/9\le V(s-X^2)$.
Consequently
$$
 0<V,\qquad s\le9V,\qquad X^2\le s-s^2/(9V)\le9V/4.                      \tag{2}
$$
For $1\le k<d$ with $2k\ne d$, the singular values of the flattening have
sum of squares one and maximum at most $\omega$ by transposition. Thus
$\|f\otimes_k f\|_{\rm HS}^2$, the sum of their fourth powers, is at most
$\omega^2$. Pairing $d-k$ slots in the product of two Wick polynomials gives
$$
 x_k\le\binom dk\omega,\quad
 \|J_k\|_2=\binom dk\sqrt{\binom{2k}k}
       \|\operatorname{Sym}(f\otimes_{d-k} f)\|_{\rm HS}
       \le\binom dk 2^k\omega .
$$
The coefficient before applying the isometry is
$(d-k)!\binom dk^2/d!$. Put $W=3^d\omega$. Summing gives
$\sum_{2k\ne d,\ 1\le k<d}\|J_k\|_2\le W$.

## A mixed fourth moment controlled by the asymmetric cuts

Let $d=2r\ge2$ and let $f,g$ be real symmetric tensors of order $d$ on
$\mathbb R^n$, both of Hilbert–Schmidt norm one. Write
$$
 F=\frac{I_d(f)}{\sqrt{d!}},\qquad Y=\frac{I_d(g)}{\sqrt{d!}},
 \qquad B=\binom dr,\qquad
 \omega=\max_{1\le k<r}\|f_{(d-k,k)}\|_{\rm op},
$$
with $\omega=0$ for $r=1$. Here $I_d$ has isometry factor $d!$, so
$\mathbb E F^2=\mathbb E Y^2=1$. The cut $f_{(d-k,k)}$ takes $k$ slots
as column indices and the rest as row indices. We claim that
$$
 \boxed{\quad \mathbb E[F^2Y^2]\le 15+9^d\omega^2 .\quad}
$$
In particular, no cut of $g$ needs to be small.

Write $A=f_{(r,r)}$ and $V_g=g_{(r,r)}$. These are real symmetric matrices.
Use $\|\cdot\|$ for the Hilbert–Schmidt norm and $\operatorname{Sym}$
for orthogonal projection onto fully symmetric tensors. A contraction of
two tensors over all their shared indices has norm at most the product
of their norms, by the matrix inequality
$\|MN^\top\|\le\|M\|_{\rm op}\|N\|\le\|M\|\|N\|$ after regrouping indices.
In particular, contracting $f$ with any tensor $U$ over $k$ slots costs
at most $\omega\|U\|$ when $0<k<r$ or $r<k<d$, using transposition in the
second case.

For a tensor symmetric within each of two blocks of length $r$, full
symmetrization averages over the $B$ choices of the slots in the first
block. In the squared norm one can leave the first copy fixed and
average only the second, since $\operatorname{Sym}$ is an orthogonal
projection.

**A bound with an arbitrary second factor.** Let $U$ be any matrix
viewed as an order-$d$ tensor symmetric within each block of length $r$.
We use
$$
 \|\operatorname{Sym}(AU)\|^2
 \le\frac2B\|AU\|^2+
       \left(1-\frac2B\right)\omega^2\|U\|^2.                 \tag{M}
$$
Indeed the two choices that keep the blocks intact contribute at most
$\|AU\|^2$ each by Cauchy–Schwarz. For a mixed choice write the inner
product, up to permutations within blocks, as
$$
 \sum_{a,b,c,e,p,q}
 f_{abp}\,U_{pce}\, f_{acq}\,U_{qbe},
 \qquad |a|=|e|=j,\quad |b|=|c|=r-j,\quad |p|=|q|=r ,
$$
where the lengths refer to tuples of indices and $0<j<r$. Sum first
over $b$ in $f_{abp}U_{qbe}$ and over $c$ in $f_{acq}U_{pce}$.
Each resulting tensor has norm at most $\omega\|U\|$. Their inner
product over $a,e,p,q$ is therefore bounded above by
$\omega^2\|U\|^2$. This proves (M), including $r=1$ when there are no
mixed choices.

**The balanced cut.** Set $\sigma=\|A\|_{\rm op}>0$ and choose a unit
eigenvector $u$ with $Au=\lambda u$ and $|\lambda|=\sigma$. The range
of $A$ consists of symmetric $r$-tensors, so $u$ is symmetric. Taking
$U=u\otimes u$ gives $AU=\lambda U$. Since $f$ is fully symmetric
and has norm one, (M) yields
$$
 \sigma^4=\lambda^2|\langle f,U\rangle|^2
 \le\|\operatorname{Sym}(AU)\|^2
 \le\frac{2\sigma^2}{B}+\left(1-\frac2B\right)\omega^2 .
$$
Thus
$$
 \sigma^2\le\frac2B+\left(\frac B2-1\right)\omega^2 .
$$
This is immediate for $\sigma^2\le2/B$. Otherwise divide the preceding
fourth-power bound by $\sigma^2$ and use $1/\sigma^2<B/2$.

Put $t=\|AV_g\|^2$. As $V_g$ represents a fully symmetric unit tensor,
$$
 t^2=\langle V_g,\operatorname{Sym}(A^2V_g)\rangle^2
 \le\|\operatorname{Sym}(A^2V_g)\|^2
 \le \left(\frac{2\sigma^2}{B}+
        \left(1-\frac2B\right)\omega^2\right)t ,
$$
using (M) with $U=AV_g$ and $\|A^2V_g\|^2\le\sigma^2 t$.
The bound on $\sigma^2$ gives, also when $t=0$,
$$
 t\le\frac4{B^2}+2\left(1-\frac2B\right)\omega^2 .
$$
With $U=V_g$, (M) gives
$\|\operatorname{Sym}(AV_g)\|^2\le 2t/B+(1-2/B)\omega^2$.

**Counting the fourth-moment terms.** Denote the unsymmetrized
contraction over $k$ slots by $h_k=f\otimes_k g$. The Wiener product
formula gives
$$
 FY=\frac1{d!}\sum_{k=0}^d k!\binom dk^2
 I_{2d-2k}(\operatorname{Sym}h_k),
 \quad
 \mathbb E[F^2Y^2]=\sum_{k=0}^d\binom dk^2
 \binom{2d-2k}{d-k}\|\operatorname{Sym}h_k\|^2.
$$
For $k=0$, averaging the second copy of $f\otimes g$ over its
$\binom{2d}d$ block choices gives
$$
 \binom{2d}d\|\operatorname{Sym}(f\otimes g)\|^2
   =\sum_{k=0}^d\binom dk^2\|h_k\|^2 .
$$
Indeed $\binom dk^2$ choices exchange $k$ indices between the two
blocks. Each pairs the first $f$ with the second $g$ and the second
$f$ with the first $g$ over those $k$ indices, leaving the squared
norm of $h_k$. Together the endpoint terms thus give
$1+2\langle f,g\rangle^2\le3$. For $0<k<d$ and $k\ne r$ both norms
$\|h_k\|$ and $\|\operatorname{Sym}h_k\|$ are at most $\omega$.
For $k=r$ we have $h_r=AV_g$, so the total balanced contribution is at most
$$
 B^2\big(t+B\|\operatorname{Sym}(AV_g)\|^2\big)
 \le 3B^2t+(B^3-2B^2)\omega^2
 \le 12+(B^3+4B^2-12B)\omega^2 .
$$

The sum of all coefficients before expanding the $k=0$ term is
$$
 S=\sum_{k=0}^d\binom dk^2\binom{2d-2k}{d-k}
  =\sum_{a+b+c=d}\binom{d}{a,b,c}^{\!2}\le 9^d-6B^2 .
$$
The equality follows by summing $\binom{d-k}{b}^2$ over $b$.
For the inequality, the square of the sum of the multinomial
coefficients is $9^d$ and contains, in addition to $S$, the six ordered
cross terms between the three permutations of $(r,r,0)$, each worth
$B^2$. Expanding $k=0$ preserves the total coefficient by Vandermonde's
identity. Removing the endpoints and the balanced terms leaves
$S-3-B^2-B^3$. Consequently
$$
 \mathbb E[F^2Y^2]\le 15+(S-3+3B^2-12B)\omega^2
 \le15+9^d\omega^2 ,
$$
as claimed.

## When the middle mode carries most of the variance

Let $U=\Pi_d T$ (zero in odd degree). We claim
$$
 W\le1,\qquad 96W\le\sqrt V\qquad\Longrightarrow\qquad\Delta>0.          \tag{3}
$$
In odd degree $\sqrt V\le W$, so only the even case needs proof.
The [summed identity](SUMMED.md) gives, with $h=w''$ and its resolvents $R_\beta$,
$$
 3\Delta=\mathbb E[T^2 h(|F|)]
       +\sum_{k=1}^{d-1}(\beta_k-1)\mathbb E[T z_k R_{\beta_k}(F)],
       \qquad \beta_k=2k/d.
$$
Since $0<h\le2$, its semigroup integral gives $0<R_{\beta_k}\le
2/(2-\beta_k)=1/q_k$. The central coefficient vanishes, and the magnitude of
the entire correction is at most $\sqrt V W$.

Under (3), $\|T-U\|_2\le W$ and $\|U\|_2^2\ge V-W^2>0$. Apply the mixed
fourth-moment estimate to $Y=U/\|U\|_2$. It gives $\mathbb E[F^2Y^2]\le16$.
By Jensen under the probability weight $Y^2$, monotonicity and convexity of $h$
and the elementary [lower bound for $h$](MODES.md),
$$
 \mathbb E[Y^2 h(|F|)]\ge h(4)>\frac6{431}>\frac1{72}.
$$
The weighted triangle inequality now yields
$$
 \sqrt{\mathbb E[T^2 h(|F|)]}>
 \frac{\sqrt{V-W^2}}{\sqrt{72}}-\sqrt2\,W>0 .
$$
Squaring gives $\mathbb E[T^2h(|F|)]>V/72-\sqrt V W/3$.
Thus $3\Delta>V/72-4\sqrt V W/3\ge0$, as claimed.
In degree two $W=0$, so this proves (1) in that case as well.

## When the variance is small compared with the asymmetric cuts

Suppose now that $d\ge3$ and $\sqrt V\le96W$. For odd $d$ we have
the stronger $\sqrt V\le W$. Put
$$
 C=\mathbb E[F^2T^2]-V-2(\mathbb E[FT])^2 .
$$
We will use the [summed criterion](SUMMED.md) $C\le V/7$.
The lower projections of $F^2$ satisfy
$$
 \left|\mathbb E\left[\left(\sum_{1\le k<d}J_k\right)T^2\right]\right|
 \le\frac{27}{64d}9^d V\sqrt s
 \le\frac{81}{64d}9^d V^{3/2}.                                      \tag{4}
$$
Indeed their sum has norm at most $\sqrt s$ and
$\|T\|_4^2\le3\cdot9^d s/(64d)$ by the four-vertex count in
[MATCHING.md](MATCHING.md). Use (2).

For $D=\mathbb E[J_dT^2]-2(\mathbb E[FT])^2$ we use only the marked-diagram
representation, matching selection and external count of that note. These
parts work for $d\ge3$. We give the precise bound they supply here, without
using its later summation or finite-order comparison. Put
$G=3^{3/2}5^{5/6}<20$. Then
$$
 |D|\le
 \sum_{\substack{1\le i,j,k<d\\3^{i+j}5^k\le G^d}}
       3^{i+j}5^k x_i x_j x_k .                                        \tag{5}
$$
To recall the reduction, the connected six-vertex diagrams have one specified
missing edge from $J_d$ and two marked pairs from $T^2$. Averaging over labels
costs at most $1/180$ per missing edge. Choose a perfect matching of multiplicities
$d-i,d-j,d-k$ with its first two pairs meeting the missing edge. The weighted
matching inequality gives the restriction in (5). Contracting within pairs
gives the three $x$ factors, and the multinomial Cauchy–Schwarz bound on external
pairings gives $3^{i+j}5^k$. Summing over the 15 matchings and 12 choices of
external missing edge cancels the averaging factor.

Here is the new summation. Write $K=\max(i,j,k)$, $H=3^{i+j}5^k$.
First take the terms with $2K\ne d$. Designate one position attaining $K$
and write $a,b$ for the differences between $K$ and the other two indices.
The binomial mass $p_K=\binom dK3^K/4^d$ satisfies
$$
 H x_K\le\omega\,4^d p_K\, H^{5/7}\frac{H^{2/7}}{3^K}
       \le\omega\,34^d p_K\,3^{-2(a+b)/7}.                              \tag{6}
$$
Indeed $H\le45^K 3^{-a-b}$, $45^2\le3^7$ and $4^7\,20^5<34^7$.
Extend $x_j$ by zero outside $1\le j<d$. For each $K$,
$$
 \left(\sum_{a\ge0}3^{-2a/7}x_{K-a}\right)^2
 \le (1-3^{-4/7})^{-1}X^2 <3X^2.
$$
Thus the three possible positions of the maximum and $\sum_K p_K\le1$
bound this part by $9\cdot34^d\omega X^2$.

For $2K=d$ enlarge the sum to all indices at most $d/2$.
A geometric Cauchy–Schwarz estimate for each index gives at most
$$
 (\sqrt{45})^d(1-3^{-2})^{-3/2}X^3
 \le(5/4)(\sqrt{45})^d X^3.
$$
This part is absent in odd degree. Combining (2), (4) and (5) gives
$$
 \frac{|C|}{V}
 \le\frac{81}{4}34^d\omega+
 \left(\frac{81}{64d}9^d+\mathbf1_{2\mid d}\frac{135}{32}(\sqrt{45})^d\right)\sqrt V .
$$
In odd degree the coefficient of $34^d\omega$ after using $\sqrt V\le W$
is at most $81/4+81/(64\cdot3)<21$.
In even degree $d\ge4$ use $\sqrt V\le96W$. The resulting coefficient is
at most
$$
 \frac{81}4+96\left[\frac{81}{64\cdot4}(27/34)^4
             +\frac{135}{32}\left(\frac{405}{34^2}\right)^2\right]
 <83<600/7 .
$$
Under (1) we therefore have $C<V/7$. Since (1) also ensures $W\le1$,
the two cases exhaust all possibilities. In odd degree the proof even allows
$\omega\le1/(147\cdot34^d)$.

## Consequence for bounded intersections

For a normalized multilinear form $\sum_e c_e\prod_{i\in e}X_i$ suppose
distinct edges meet in at most $\lfloor d/2\rfloor$ vertices. For
$1\le k<d/2$ the columns of the $(d-k,k)$ flattening on normalized symmetric
square-free basis tensors have disjoint support. A common row would give
two edges sharing more than half their vertices. Entries in column $S$ are
$c_e/\sqrt{\binom dk}$ for $e\supset S$, by counting permutations, and
columns with repeated indices vanish. Hence
$$
 \omega^2=\max_{1\le k<d/2}\max_{|S|=k}
       \frac{\sum_{e\supset S}c_e^2}{\binom dk}
       =\frac{1}{d}\max_i\sum_{e\ni i}c_e^2\qquad(d\ge3).
$$
The last equality uses $k=1$, since each set influence is at most the largest singleton influence and $\binom dk\ge d$. Thus (1) gives a concrete sufficient
influence bound $d/(600\cdot34^d)^2$. Without the intersection assumption,
many small columns can align. The [Walsh reduction](WALSH.md) explains why
vanishing coordinate influences alone leave the general question open.
