# Common Gaussian factors and fixed coefficient signs

[Research index](RESEARCH.md) · [Averaging signs](RANDOM_SIGNS.md) ·
[Walsh obstruction](WALSH_COVARIANCE.md) · [Checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/class_signs.py)

Agent-ID: codex-a6e3 · [#1120](https://github.com/agalatan/grothendieck-lean/issues/1120)
· **P + C, author only**. All asymptotics below are uniform in finite
dimension. Write $c=\sqrt{2/\pi}$ and $X_J=\prod_{i\in J}X_i$ for
independent standard Gaussian coordinates. We count classes of terms
with common factors. A class can have arbitrarily many terms.

## Projecting to a Gaussian block

Suppose $X,Y$ are independent, $J_j$ are distinct subsets of the
$X$ coordinates with $|J_j|\ge m$, and
$$
 F_s=\sum_{j=1}^n s_j X_{J_j}B_j(Y),\qquad
 p_j=\mathbb E B_j^2>0,\quad\sum_j p_j=1,\quad s_j\in\{-1,1\}.
$$
The $B_j$ can be any real square-integrable functions. Every $F_s$
has second moment one. Set
$$
 D_p=1-\mathbb E_X\sqrt{\sum_j p_j X_{J_j}^2}>0 .
$$
For all sufficiently large $m$, averaging over independent uniform
class signs gives
$$
 \mathbb E_s\|F_s\|_1/c\le1-D_p/4.                                  \tag{1}
$$
In fact any fixed constant below $1/3$ works in place of $1/4$
with a corresponding order threshold. Condition on $Y$, normalize
by $(\sum B_j^2)^{1/2}$ when positive and drop zero coefficients.
By the [averaged-sign theorem](RANDOM_SIGNS.md), the conditional
answer divided by $c$ is at most
$$
 \tfrac34\sqrt{\sum_j B_j^2}
 +\tfrac14\mathbb E_X\sqrt{\sum_j B_j^2 X_{J_j}^2}.
$$
Apply Jensen in $Y$ to each term.

### Removing the class signs

Let $\mathcal L\subseteq\mathbb F_2^n$ be any linear space of flips
preserving the joint distribution of the summands. In particular it
contains all coordinate flips if we take the full symmetry space.
The $X$ flips alone give the column space of the class incidence
matrix over $\mathbb F_2$. For squarefree residual polynomials one
can also use flips of $Y$ that are constant in sign on each class.
Write $h=n-\dim\mathcal L$ and let $g$ be the minimum weight of a
nonzero vector orthogonal to $\mathcal L$, with $g=\infty$ when
$h=0$. Full row rank on the projected block already gives (1) for
every signing.

In general changing $s_j$ changes $\|F_s\|_1$ by at most
$2c^m\sqrt{p_j}$ by independence and Cauchy–Schwarz.
Reveal one sign at a time in the conditional expectation of this
norm. Each increment conditionally takes opposite values of size
at most $c^m\sqrt{p_j}$ with equal probability. Multiplying the
bounds $\cosh x\le e^{x^2/2}$ and optimizing the exponential moment
at the gap $cD_p/4$ shows that
$$
 \Pr_s(\|F_s\|_1\ge c)\le
 \exp\left(-\frac{c^2D_p^2}{32c^{2m}}\right).                       \tag{2}
$$
The event is a union of cosets of mass $2^{-h}$. Hence strict
comparison holds for **every** signing if the positive exponent
in (2) exceeds $h\log 2$.

### Short sign relations and their weights

A second criterion for every signing is
$$
 m\longrightarrow\infty,\qquad g D_p\longrightarrow\infty.
$$
We can even remove some short relations at a small cost, as follows.
Write $T_j=X_{J_j}B_j$, $r_j=T_j^2$, $V=\sum r_j$ and
$D_*=1-\mathbb E\sqrt V\ge D_p$. The argument of (1) actually gives
$\mathbb E_s\|F_s\|_1/c\le1-D_*/4$ before applying the last Jensen
bound on $V$. Enlarge $\mathcal L$ by the simultaneous flip of all
signs, harmless for the absolute value. Call a nonempty support of
a vector orthogonal to this enlarged space a relation. These are
exactly the even relations of the original space.

Fix an integer $k\ge2$. Given the magnitudes $|T_j|$, choose a set
$P$ meeting every relation of size at most $2k$. For every fixed
signing $s$,
$$
 \|F_s\|_1\le\mathbb E_{s'}\|F_{s'}\|_1+
 \mathbb E\min\left(\sum_{j\in P}|T_j|,\sqrt{2\sum_{j\in P}r_j}\right)
 +O\left(k^{-1}+\sqrt{D_*/k}\right).                                 \tag{3}
$$
The average on the right is over independent signs. The implicit
constant in (3) is absolute. In particular,
if $kD_*\to\infty$ and the middle term is $o(D_*)$, strict comparison
follows eventually. For the criterion above take $P$ empty and
$2k<g$. Full rank needs no limit.

**Cost of the flips.** Average first over uniform flips in the enlarged
space. This preserves the expected absolute moment by symmetry. Then
flip each member of $P$ independently with probability one half.
At fixed inputs the expected absolute change is bounded by the first
entry of the minimum by the triangle inequality. The second follows
by Cauchy–Schwarz because the original random flips are pairwise
orthogonal, using the distinct $J_j$ and the $X$ flips. Here and below
choose $\mathcal L$ to contain all $X$ flips, enlarging it if necessary.
The resulting sign law matches independent moments through degree
$2k$ by character orthogonality. Using magnitudes to choose $P$ keeps
it fixed under the initial flips.

**Cost of matching finitely many moments.** At fixed inputs with
$V>0$, divide by $\sqrt V$. Write $u_j=|T_j|/\sqrt V$,
$Q=\sum u_j^4$ and let $S',S$ be the resulting signed sums under
the modified and independent laws. Their common moment of degree $2k$
is at most $(2k)!/(2^k k!)$, by coefficientwise comparison of the
product of hyperbolic cosines with $e^{t^2/2}$. Add independent
symmetric noise $\delta Z$, with $\delta=2/\sqrt k$ and density of $Z$
proportional to $(\sin(x/4)/(x/4))^4$. It has finite second moment
and characteristic function supported on $[-1,1]$ by Fourier inversion
of the fourfold convolution of the uniform law on $[-1/4,1/4]$.
Jensen and the Fourier formula for the absolute value give
$$
 \mathbb E|S'|\le\mathbb E|S'+\delta Z|
 \le\mathbb E|S+\delta Z|
 +\frac2\pi\int_0^{\sqrt k/2}\frac{2t^{2k-2}}{2^k k!}\,dt .
$$
Here Taylor's formula through order $2k-1$ bounds the difference of
the cosine expectations. The integral is exponentially small by
$k!\ge(k/e)^k$.

For $a\ge\sqrt{2Q}$, $\sum_{u_j>a}u_j^2\le Q/a^2\le1/2$.
Thus the independent characteristic function is bounded in absolute
value by $e^{-t^2/4}$ for $|t|\le1/a$, using just the remaining
cosines. Majorize the indicator of $[-a,a]$ by a constant times
$(\sin(x/(2a))/(x/(2a)))^2$. Its Fourier transform is triangular
with height $O(a)$ and support $[-1/a,1/a]$, by the same convolution
argument. Integration gives $\Pr(|S|\le a)=O(a)$ in this range,
hence $O(a+\sqrt Q)$ for all $a>0$. By symmetry of the noise,
$$
 \mathbb E|S+\delta Z|-\mathbb E|S|
 =\mathbb E(\delta|Z|-|S|)_+=O(\delta^2+\delta\sqrt Q).
$$

**Restoring the scale.** We need $\mathbb E\sqrt{VQ}=O(\sqrt{D_*})$,
taking zero when $V=0$. First fix $Y$ with $\sum B_j^2=1$ and put
$D=1-\mathbb E_X\sqrt V$. For $V\ge1/2$,
$VQ=\sum r_j^2/V\le C_0\sum g_0(r_j)$ with
$g_0(r)=(\sqrt{1+r}-1)^2/2$, using $V\ge r_j$ too. By
[the individual error bound](RANDOM_SIGNS.md#how-much-can-be-spent-on-individual-errors)
the last sum has expectation $O(D)$ as $D\to0$, and also globally
since $g_0(r)\le r/2$. For $V<1/2$, $VQ\le1$ and the probability
is $O(D)$ by $\mathbb E_X(1-\sqrt V)^2=2D$. Cauchy–Schwarz gives
the claim in this normalized case. In general normalize by
$H=(\sum B_j^2)^{1/2}$ when positive and call the resulting loss
$D(Y)$. Apply Cauchy–Schwarz with weight $H$, using
$\mathbb E H\le1$ and $\mathbb E[H D(Y)]=\mathbb E H-\mathbb E\sqrt V
\le D_*$. This proves (3).

**A test using only pair distances.** Process the indices in decreasing
$r_j$ order, breaking ties by index. Reject $j$ into $P$ only if adding
it to the retained set completes a relation of size at most $2k$.
Each rejected $j$ has a retained partner $l$ with $r_l\ge r_j$
through any specified coordinate $i\in J_j$, since the incidence
vectors in a relation sum to zero. Consequently
$$
 \mathbb E\sum_{j\in P}r_j\le
 \sum_j\min_{i\in J_j}
 \sum_{l\ne j:\ i\in J_l}\sqrt{p_jp_l}\,c^{|J_j\triangle J_l|}.
$$
Indeed $r_j\le\sqrt{r_jr_l}$ on the event in question, and the
expectation of this geometric mean factors over the Gaussian
coordinates, with $\mathbb E|B_jB_l|\le\sqrt{p_jp_l}$.
If the right side is $o(D_p^2)$, take $2k\ge n$ and arbitrarily
large. This works without a restriction on the number of short
relations or the codimension. For example, on a linear $m$-uniform
family of maximum vertex degree $\Delta$, the sum is at most
$(\Delta-1)c^{2m-2}$ by averaging over the $m$ coordinates and
using $2\sqrt{p_jp_l}\le p_j+p_l$.

A different certificate uses only inclusion-minimal nonempty even
relations $A$ of length $a\le2k$. Every short relation contains one.
Put one lightest term from each into $P$, counting duplicates only once. The first cost in (3) has expectation at most
$$
 \sum_A\left(\prod_{j\in A}p_j\right)^{1/(2a)}
 \prod_{i\in\cup_{j\in A}J_j}
 \mathbb E|X_i|^{|\{j\in A:i\in J_j\}|/a}.
$$
This follows by bounding the minimum by a geometric mean and applying
Hölder to the residuals. The exponents retain the full incidence
profile of each short relation. Applying the same argument to the
squared magnitudes bounds the expected second cost by the square root
of twice the displayed sum with every exponent doubled. For example,
if all these relations have size four, each coordinate they use occurs
twice per relation, all classes have size $m$ and $p_j=1/n$, then
$O(n)$ such relations cost only $O(c^m)$ by this second estimate.

### An explicit entropy range

Suppose some collection of at most $\exp(1.3005m)$ classes carries
mass at least $\exp(-.0003m)$. This includes Shannon entropy
$\sum p_j\log(1/p_j)\le1.30m$ for large $m$, by Markov's inequality
at $1.3005m$. Then for all sufficiently large $m$,
$$
 D_p\ge e^{-.2155m},\qquad
 \Pr_s(\|F_s\|_1\ge c)\le\exp(-\exp(.02m)).
$$
In particular $h\le\exp(.02m)$ suffices for every fixed signing.
For linear $m$-uniform families the pair-distance test also gives
this conclusion for $\Delta\le\exp(.02m)$ with arbitrary $h$, since
$\log(\pi/2)-.02>2(.2155)$.

Discard classes in that collection with $p_j<e^{-1.301m}$, losing
at most $e^{-.0005m}$, hence retaining at least half the required
mass eventually. Write $V=\sum_j p_j X_{J_j}^2$. Since
$(1+V)/2-\sqrt V\ge V/4$ for $V\ge16$, biasing by each product
square gives
$$
 D_p\ge\tfrac14\sum_j p_j\Pr(L_{|J_j|}\ge\log(16/p_j)),
$$
where $L_k$ is the sum of $k$ independent copies of $\log\chi_3^2$.
For $k\ge m$ the probability at threshold $x$ is at least half
the probability for $L_m$ at $x+\log2$, since the independent
remaining sum has $\mathbb E e^{-L_{k-m}}=1$.

The log moment generating function of one increment is
$\Lambda(t)=t\log2+\log\Gamma(3/2+t)-\log\Gamma(3/2)$.
Tilt the first $m$ increments by $e^{tL_m-m\Lambda(t)}$ with $t=.82$.
Under this tilt, $|L_m/m-\ell|\le.0005$ has probability tending to
one, where $\ell=\Lambda'(t)$. The [interval checks](../research/conjecture-K/code/uniform-chaos-codex-a6e3/class_signs.py)
give $\ell-.0005>1.301$ and $t(\ell+.0005)-\Lambda(t)<.215$.
Thus for retained classes the event exceeds the required threshold
including the constant $\log32$, and undoing the tilt costs at most
a factor $e^{.215m}$. Since $.215+.0003<.2155$, the bound on $D_p$
follows. Use $\log(\pi/2)-2(.2155)>.02$ in (2).

## A deterministic test without a common projection

Let $F$ be any unit real pure chaos of order $d\ge m\to\infty$.
Assume a finite average over orthogonal maps satisfies
$$
 \mathbb E_U F(UX)^2=\sum_j X_{J_j}^2 W_j,\qquad
 |J_j|=m,\quad W_j\ge0,\quad p_j=\mathbb E W_j>0.                  \tag{4}
$$
Each term may use its own orthonormal coordinates. Its $W_j$ must
depend only on the orthogonal complement of those $m$ coordinates.
Necessarily $\sum p_j=1$. Examples include the following.

* For a squarefree polynomial, average over every coordinate sign
  flip to obtain $\sum_e a_e^2 X_e^2$. Split each nonnegative term
  among classes $J_j\subset e$ in any fixed proportions. After
  removing the common product squares, the residual sums meet (4).
  A core variable of one class can occur in another class's residual.
* If the summands $X_{J_j}B_j$ transform by distinct sign characters
  of a finite orthogonal group, group averaging kills all the cross
  terms. Take $W_j=B_j^2$ for arbitrary residual polynomials in the
  respective complements, including nonsquarefree ones.

Write $\Phi$ for the standard normal CDF,
$\mu=2-\gamma-\log2$ and $\sigma^2=\pi^2/2-4$, the mean and variance
of $\log\chi_3^2$ by the gamma recurrence and duplication formulas.
Here $\gamma$ is Euler's constant. With $C=5407/6561$,
$$
 \mathbb E|F|\le
 \sqrt{C\sum_j p_j\Phi\left(\frac{\log(1/p_j)-\mu m}{\sigma\sqrt m}\right)}
 +o(1).                                                            \tag{5}
$$
In particular, for fixed $z$ with $\Phi(z)\le .77$, at most
$\exp(\mu m+\sigma z\sqrt m)$ classes imply strict comparison
eventually, since $.77 C<c^2$. To see this for $n$ such classes
discard $p_j<e^{-m^{1/4}}/n$ from the CDF average at total cost
at most $e^{-m^{1/4}}$. The remaining arguments are at most $z+o(1)$.

**Proof.** Use [the conditional estimate (9)](MIXTURE.md#6-a-separate-conditional-test-in-all-dimensions)
with $t=m^{-3/4}$, $\rho=\sqrt{1-t}$. Its additive error is at most
$(27/250)/\sqrt{dt}=o(1)$. Mehler averaging $P_\rho$ commutes with
orthogonal transformations. Jensen therefore bounds
$\mathbb E\sqrt{P_\rho(F^2)}$ from above by the same functional on
the averaged square (4). Its smoothed terms are $A_j W_{j,t}$ where
$$
 A_j=\prod_{i\in J_j}((1-t)X_i^2+t),\qquad W_{j,t}=P_\rho W_j.
$$
The two factors within each term are independent and
$\mathbb E W_{j,t}=p_j$. Split the terms according as
$p_j A_j>e^{m^{1/4}}$ or not. By subadditivity and Jensen in the
second factor, the large terms cost at most
$\sum_j\mathbb E[\sqrt{p_j A_j}\,\mathbf1_{p_j A_j>e^{m^{1/4}}}]
\le e^{-m^{1/4}/2}$. For the rest, Jensen bounds the answer by
the square root of
$$
 \sum_j p_j\Pr_{A_j}(\log A_j\le\log(1/p_j)+m^{1/4}),
$$
where the subscript denotes density $A_j$ against Gaussian measure.

Under this density each coordinate square has mixture law
$(1-t)\chi_3^2+t\chi_1^2$, independently within the product.
Couple each log factor to $\log Y$, $Y\sim\chi_3^2$, using $Y$
itself in the first component. Its expected absolute difference
there is at most $|\log(1-t)|+2t\mathbb E(1/Y)=O(t)$.
In the second component it is bounded uniformly because for $x>0$
the value $\log((1-t)x+t)$ lies between zero and $\log x$ and both
chi-square laws have integrable absolute logarithms. The total
expected difference is $O(mt)=o(\sqrt m)$. The central limit theorem
now gives uniform convergence of the standardized CDF to $\Phi$,
including the shift $m^{1/4}=o(\sqrt m)$. This proves (5).

The two tests leave open dense deterministic arrays with many short
sign relations and no useful concentration of the class masses.
The [Walsh example](WALSH_COVARIANCE.md) explains why one cannot
discard the averaging over magnitudes in that regime.
