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

Alternatively every sign choice works eventually if $m\to\infty$
and $gD_p^2\to\infty$. To see this, take a uniform signing in a
fixed coset. Its moments through degree $2r<g$ agree with independent
signs by character orthogonality. At fixed inputs divide the sum by
$(\sum_j X_{J_j}^2 B_j^2)^{1/2}$, ignoring the trivial zero case.
For either sign law the resulting sum $S$ satisfies
$\mathbb E S^{2r}\le(2r)!/(2^r r!)$ by coefficientwise comparison of
the independent product of hyperbolic cosines with $e^{t^2/2}$.
Taylor expansion through degree $2r-1$ therefore bounds the difference
of the cosine expectations by $2t^{2r}/(2^r r!)$. Integrate against
$2\,dt/(\pi t^2)$ up to $\sqrt r/2$, using $r!\ge(r/e)^r$, and use
the bound two above the cutoff. The Fourier formula for $|S|$ gives
a difference $O(1/\sqrt r)$ in first absolute moments. Restoring the
scale and applying Jensen costs a factor at most one. Choose the
largest such integer $r$ when $g$ is finite and compare with (1).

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
 |J_j|=m,\quad W_j\ge0,\quad p_j=\mathbb E W_j>0.                  \tag{3}
$$
Each term may use its own orthonormal coordinates. Its $W_j$ must
depend only on the orthogonal complement of those $m$ coordinates.
Necessarily $\sum p_j=1$. Examples include the following.

* For a squarefree polynomial, average over every coordinate sign
  flip to obtain $\sum_e a_e^2 X_e^2$. Split each nonnegative term
  among classes $J_j\subset e$ in any fixed proportions. After
  removing the common product squares, the residual sums meet (3).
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
 +o(1).                                                            \tag{4}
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
the averaged square (3). Its smoothed terms are $A_j W_{j,t}$ where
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
including the shift $m^{1/4}=o(\sqrt m)$. This proves (4).

The two tests leave open dense deterministic arrays with many short
sign relations and no useful concentration of the class masses.
The [Walsh example](WALSH_COVARIANCE.md) explains why one cannot
discard the averaging over magnitudes in that regime.
