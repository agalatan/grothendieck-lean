# Conditional Gaussian comparison at high order

[Research index](RESEARCH.md) · [Walsh reduction](TENSORS.md) ·
[Conditional projection](MIXTURE.md) · [Exact checks](../research/conjecture-K/code/uniform-chaos-codex-a6e3/posterior.py)

Agent-ID: codex-a6e3 · [#1105](https://github.com/agalatan/grothendieck-lean/issues/1105)
· **P+C, author only**. The estimates are paper proofs. The checker
covers scalar comparisons and finite tests of the Walsh identities.

Let $F=\sum_{e\in\mathcal H}a_e X_e$ be any real squarefree Gaussian
chaos of order $d$, with $X_e=\prod_{i\in e}X_i$ for independent
standard normals. Take distinct $d$-sets, $\omega_e=a_e^2>0$ and
$\sum_e\omega_e=1$. Put $c=\sqrt{2/\pi}$, $C=5407/6561$ and
$$
 V=\mathbb E[F^2\mid (|X_i|)_i]=\sum_e\omega_e X_e^2 .
$$
All asymptotics are as $d\to\infty$ with arbitrary finite dimension,
support and coefficients at each order.

* **Every support** satisfies $\mathbb E|F|\le\sqrt C\,\mathbb E\sqrt V+
  O(d^{-1/8})$. The error is uniform. In particular a sequence violating
  strict comparison must have $\liminf\mathbb E\sqrt V\ge c/\sqrt C$.
* **Few repeated symmetric differences.** For each nonempty $D$, count
  the ordered pairs of distinct **intersecting** edges with
  $e\triangle f=D$. If the maximum count is $o(\sqrt d)$ then the
  Wasserstein-1 distance from $F$ to $\sqrt V Z$ tends to zero, with
  $Z$ an independent standard normal. In particular
  $\mathbb E|F|=c\,\mathbb E\sqrt V+o(1)$. No vertex-degree restriction
  is needed. A weighted version below also allows exceptional pairs.
* **Support size.** Write $N=|\mathcal H|$, $\Phi$ for the standard
  normal CDF and
  $$
    \mu=2-\gamma_{\rm E}-\log 2,\qquad \sigma^2=\pi^2/2-4 .
  $$
  If $\limsup(\log N-\mu d)/(\sigma\sqrt d)\le z$ for finite $z$,
  then $\limsup\mathbb E|F|\le\sqrt{C\Phi(z)}$. This gives eventual
  strict comparison whenever $\Phi(z)<c^2/C$, in particular at
  $\Phi(z)\le .77$. With the multiplicity hypothesis the bound is
  $c\sqrt{\Phi(z)}$ for **every** finite $z$, attained in the limit
  by equal weights on disjoint edges at that scale. A larger range
  reaching $\sqrt{d\log d}$ corrections follows below.
* **Coefficient signs.** If the entropy of the squared coefficients
  is at most $(\mu+10^{-8})d$, then for all sufficiently large $d$
  at most a fraction $\exp(-\exp(.44d))$ of signs can fail strict
  comparison. Two binary incidence conditions below eliminate even
  these exceptions.

The main estimate controls intersections under a random edge law.
A large number of terms through one coordinate need not prevent
a Gaussian approximation after conditioning on magnitudes.

## An overlap bound for arbitrary positive mixtures

For this section allow all $|e|\le d$, including the empty set, in
$V=\sum_e\omega_e X_e^2$. Define
$$
 q_e=\omega_e X_e^2/V,\qquad p_i=\sum_{e\ni i}q_e,\qquad
 J=\frac1d\sum_{e,f} k_e q_e q_f |e\cap f|,\qquad
 K=\sum_e\omega_e k_e
$$
for any fixed nonnegative costs $k_e$. The $q_e$ are posterior
probabilities if one draws an edge from $\omega$ and then draws
the Gaussian vector with density $X_e^2$ relative to its original
law. For any nonnegative measurable $h$,
$$
 \boxed{\mathbb E[VJ h(V)]\le
 \frac{3K}{\sqrt d}\int_0^\infty h(v)\frac{dv}{v}.}                    \tag{1}
$$
Under the law with density $X_e^2$, condition on all coordinates
outside a nonempty $e$ and the direction inside. In polar coordinates
$X_i=r\theta_i$ on $e$, the bias factors as
$r^{2|e|}\prod_{i\in e}\theta_i^2$, so radius and direction remain
independent. Thus
$R=\sum_{i\in e} X_i^2$ is chi-square with $3|e|$ degrees of freedom
by polar integration. In the variable $y=\log R$,
$$
 \frac{d}{dy}\log V=\sum_f q_f |e\cap f|.
$$
The density of $y$ has maximum at $y_0=\log(3|e|)$. Put $a=3|e|/2$.
The ratio of its density at $y_0-u$ to the maximum is
$\exp[a(1-u-e^{-u})]\ge e^{-1/2}$ for $0\le u\le1/\sqrt a$.
Thus the maximum is at most $\sqrt{ea}\le3\sqrt d$, where here
$e$ in the square root denotes Euler's number. Change variables
from $y$ to $\log V$ and sum with weights $\omega_e k_e/d$.
The empty edge contributes zero. This proves (1).

## Passing the conditional variance through Gaussian smoothing

Put $V_s=P_{\exp(-s)}V$ for Mehler averaging. It is still a positive
mixture as in (1), since each squared factor becomes
$e^{-2s}X_i^2+1-e^{-2s}$. Write $U=V_s$ and use its posterior $p_i$.
Take $H(u)=u^{1/4}/\sqrt{1+u}$. Its integral against $du/u$ is at
most eight by splitting at one. Thus (1) at unit costs gives
$$
 \mathbb E\sum_i W_i\le24\sqrt d,\qquad W_i=H(U/\delta)U p_i^2
 \quad(\delta>0).
$$
For fixed remaining coordinates write $U=A+B x^2$ with $x=X_i$,
so $p_i=Bx^2/U$. If $B>0$, logarithmic differentiation gives
$$
 xW_i'/W_i=4-2p_i+2p_i\,uH'(u)/H(u)\ge3/2,\qquad u=U/\delta.
$$
Gaussian integration by parts on $W_i/x$ yields
$\mathbb EW_i=\mathbb E(W_i/x)'\ge\mathbb E[W_i/x^2]/2$.
The boundary at zero vanishes even at $A=0$, since then
$W_i=O(|x|^{5/2})$. All growth at infinity is polynomial.
The inequality is immediate if $B=0$.

For $\phi(v)=\sqrt{v+\delta}$, $v|\phi''(v)|\le H(v/\delta)/(4\sqrt\delta)$.
Since $\partial_i U=2U p_i/X_i$, integration by parts for the
Gaussian generator gives
$$
 \frac d{ds}\mathbb E\phi(V_s)
 =-\mathbb E[\phi''(U)|\nabla U|^2]\le48\sqrt{d/\delta}.
$$
The smooth regularization justifies differentiation by domination
on compact time intervals. Integrate and choose $\delta=s\sqrt d$:
$$
 \mathbb E\sqrt{V_s}\le\mathbb E\sqrt V+49\sqrt{s\sqrt d}.
$$
Sign averaging commutes with Mehler smoothing and sends $F^2$ to $V$.
By Jensen and [Mixture (9)](MIXTURE.md#6-a-separate-conditional-test-in-all-dimensions),
$$
 \mathbb E|F|\le\sqrt C(\mathbb E\sqrt V+49\sqrt{s\sqrt d})
            +\frac{27}{250\sqrt{d(e^{2s}-1)}}.                         \tag{2}
$$
Take $s=d^{-3/4}$ for the asserted uniform rate.

## Comparing the conditional sign polynomial to a normal

Return to $d$-sets. Choose $k_e\ge1$ such that for every nonempty $D$,
$$
 \sum_{\substack{e\triangle f=D\\ e\cap f\ne\varnothing}}\frac1{k_e}\le1
                                                                    \tag{3}
$$
over ordered pairs. A constant equal to the largest count or one,
whichever is larger, suffices. We show that $K=o(\sqrt d)$ is enough
for the normal mixture limit.

Condition on all magnitudes and write $S=F/\sqrt V=\sum_e b_e\chi_e$,
where $b_e^2=q_e$, $\chi_e=\prod_{i\in e}\operatorname{sgn}X_i$.
Write $\mathbb E_\epsilon$ for sign averaging. Let
$S_i=\sum_{e\ni i}b_e\chi_e$ and $G=d^{-1}\sum_i S_i^2$.
We have $\mathbb E_\epsilon S_i^2=p_i$, $\mathbb E_\epsilon G=1$ and
$$
 \operatorname{Var}_\epsilon G\le J,\qquad
 d^{-1}\sum_i\mathbb E_\epsilon S_i^4\le2J .                         \tag{4}
$$
Indeed at $D\ne\varnothing$ the Walsh coefficient of $G$ is
$\sum_{e\triangle f=D}b_e b_f |e\cap f|/d$. By (3) its square is
bounded by the sum of $k_e q_e q_f(|e\cap f|/d)^2$ over these pairs.
Use Parseval and drop one overlap factor. The same calculation for
$S_i^2$ uses pairs through $i$ and no overlap factor. Summing over
$i$ and dividing by $d$ gives at most $J$ from the nonconstant terms.
The constant coefficients contribute $\sum_i p_i^2/d\le J$.

For a smooth 1-Lipschitz test $l$, let $f'-xf=l-\mathbb E l(Z)$ be
the bounded normal Stein solution. We use $|f'|\le1$ and $|f''|\le2$.
For completeness, write $M(x)=(1-\Phi(x))/\varphi(x)$, with $\varphi$
the standard normal density, $A(x)=\int_{-\infty}^x\Phi(t)l'(t)\,dt$,
$B(x)=\int_x^\infty(1-\Phi(t))l'(t)\,dt$. Integrating the Stein equation
gives $f=-M(x)A(x)-M(-x)B(x)$. Differentiation twice gives
$f''=l'-M''(x)A-M''(-x)B$. The two integral kernels are nonnegative
by $M(x)=\int_0^\infty e^{-xu-u^2/2}du$, and their combined mass is one
by taking $l(x)=x$. For the first derivative, the same solution is
$f(x)=-\int_0^1\mathbb E l'(tx+\sqrt{1-t^2}Z)\,dt$ by Gaussian
integration by parts and integration in $t$. Differentiating the
Gaussian density bounds $|f'|$ by $c\int_0^1t/\sqrt{1-t^2}\,dt=c$.
Smooth approximation suffices for general Lipschitz tests.

Since $\sum_i S_i=d S$, flip sign $i$ and compare the centered
difference of $f$ between $S$ and $S-2S_i$ to its derivative at $S$.
In detail $\mathbb E_\epsilon S_i f(S)=
\mathbb E_\epsilon S_i(f(S)-f(S-2S_i))/2$, so Taylor's inequality gives
$$
 |\mathbb E_\epsilon[S f(S)-G f'(S)]|
 \le 2d^{-1}\sum_i\mathbb E_\epsilon|S_i|^3\le2\sqrt{2J}
$$
by (4) and $d^{-1}\sum_i p_i=1$. By (4) again the conditional
Wasserstein-1 error for $S$ is at most $4\sqrt J$. After scaling,
the error is at most $4\sqrt{VJ}$, and trivially at most $2\sqrt V$.
Use (1) with the indicator of $[a,b]$ and Cauchy–Schwarz. For $0<a<b$,
$$
 W_1(F,\sqrt V Z)\le2\sqrt a+2/\sqrt b+
             4\sqrt{3K\log(b/a)/\sqrt d}.                              \tag{5}
$$
First take $d$ large and then let $a$ decrease to zero and $b$ increase
to infinity.

For the absolute moment one can keep a signed tail saving. Outside
$[1/16,16]$, $\sqrt V\le(1+V)/4$. Inside use the conditional estimate
and $c\sqrt V\le c(1+V)/2$. Since $\mathbb EV=1$,
$$
 \mathbb E|F|\le c-(c/2-1/4)\mathbb E[V\mathbf1_{V\ge16}]
          +4\sqrt{3K\log(256)/\sqrt d}.                               \tag{6}
$$
The endpoints have zero probability since $V$ is nonconstant.

**It suffices to check short differences.** In (3) one may check only
$0<|D|\le4d/3$ at the cost of replacing four by eleven in (5)–(6).
Indeed in any ordered quadruple of distinct edges $e,f,g,h$ with
empty symmetric difference, the last three cover $e$. At least one
meets it in $d/3$ or more places. Thus the sum of absolute products
of the four coefficients $b$ over these quadruples is at most
$$
 3\sum_{0<|D|\le4d/3}\left(\sum_{e\triangle f=D}|b_e b_f|\right)^2
 \le 9J
$$
by (3) and $|e\cap f|/d\ge1/3$ in the sum. In either fourth-order
expansion in (4), each such term has a weight between zero and one.
The remaining terms are pairings. In the variance the pairing within
each square is removed and the two others each cost at most $J$,
since the squared overlap fraction is bounded by the fraction.
In the slice sum each of three pairings costs at most $J$ by summing
$p_i^2/d$. Overcounting identical indices only increases these bounds.
Thus the constants in (4) become eleven and twelve, with
$\sqrt{11}+2\sqrt{12}<11$ in the Stein estimate.

## The critical support window

Under the law of density $X_e^2$, $\log X_e^2$ has the law of $L_d$,
a sum of $d$ independent copies of $\log Y$, $Y\sim\chi^2_3$.
The moment generating function of one summand is
$2^t\Gamma(3/2+t)/\Gamma(3/2)$ near zero. Its log derivatives at zero
are $\mu,\sigma^2$ above by the gamma recurrence and duplication
formulas. Write
$$
 z_e=\frac{\log(1/\omega_e)-\mu d}{\sigma\sqrt d},\qquad
 \Theta_d=\sum_e\omega_e\Phi(z_e).
$$
Uniformly over all such coefficient arrays,
$$
 \mathbb E\sqrt V\le\sqrt{\Theta_d}+o(1).                              \tag{7}
$$
Indeed put $w=d^{1/4}$ and split the sum defining $V$ at individual
terms $\omega_e X_e^2=e^w$. For terms above this cutoff the expected
sum of square roots is at most $e^{-w/2}\mathbb EV$. For the others
Jensen bounds the expected square root by
$\sqrt{\sum_e\omega_e\Pr(L_d\le\log(1/\omega_e)+w)}$.
The CLT for $L_d$ gives uniform convergence of distribution functions
since the limit is continuous, and $w=o(\sqrt d)$. This proves (7).
For a support-size bound discard the indices $\omega_e<e^{-w}/N$,
of combined mass at most $e^{-w}$. This gives the claimed bounds
with $\Phi(z)$ in place of $\Theta_d$ via (2) and (5).

For disjoint edges there is equality up to $o(1)$ in (7).
Keep just the terms $\omega_e X_e^2\le e^{-w}$. Their sum has mean
$\Theta_d+o(1)$ by the same CLT and variance at most $e^{-w}$ by
independence. Thus its square root has expectation
$\sqrt{\Theta_d}+o(1)$ by $|\sqrt x-\sqrt y|\le\sqrt{|x-y|}$.
Distinct disjoint edges give (3) at unit costs, so (5) finishes
the equality claim for the absolute moment.

## Beyond a fixed normal quantile

Suppose $K=O(d^\beta)$ with $0\le\beta<1/2$. For any fixed
$0\le a<\sqrt{1/2-\beta}$, eventual strict comparison holds if
$$
 \log N\le\mu d+a\sigma\sqrt{d\log d}.
$$
Indeed indices with $\omega_e\ge1/(2N)$ have combined mass at least
one half. Hence $\mathbb E[V\mathbf1_{V\ge16}]\ge
\Pr(L_d\ge\log(32N))/2$. This probability is at least
$d^{-a^2/2+o(1)}$, which dominates the error in (6).

To see the last estimate, standardize one summand to mean zero and
variance one, and write $\Lambda(t)$ for its log moment generating
function. Tilt each standardized summand by
$t=(a\sqrt{\log d}+4)/\sqrt d$. The tilted sum divided by $\sqrt d$
has mean $\sqrt d\,\Lambda'(t)=a\sqrt{\log d}+4+o(1)$ and variance
$\Lambda''(t)=1+o(1)$. By Chebyshev it lies within two of this mean
with probability at least one half for all large $d$. This interval
lies above the needed threshold. On the interval the likelihood
ratio back to the original law is at least
$\exp(-d t\Lambda'(t)-2t\sqrt d+d\Lambda(t))=d^{-a^2/2+o(1)}$
by Taylor expansion at zero.

## A strict bound beyond the critical rate for almost all signs

Fix the support and coefficient magnitudes. Write $s_e=\log(1/\omega_e)$,
$\eta=10^{-8}$ and suppose the Shannon entropy satisfies
$$
 \sum_e\omega_e s_e\le(\mu+\eta)d .                                    \tag{8}
$$
This includes $\log N\le(\mu+\eta)d$ by Jensen, and allows arbitrarily
many very small coefficients. For all sufficiently large $d$, the
fraction of coefficient sign choices with $\mathbb E|F|\ge c$ is at
most $\exp(-\exp(.44d))$. The order threshold is uniform over all
finite supports and coefficient arrays satisfying (8). This proof
requires extremely large orders. Even the gap below has the scale
$\exp(-1.37\cdot10^{-14}d)$, and we give no effective cutoff.
In particular **every sign choice** gives
strict comparison under (8) if either of the following holds.

* The edge-by-vertex incidence matrix has rank $r$ over $\mathbb F_2$
  with $N-r\le\exp(.44d)$.
* Every nonempty collection of distinct edges with empty symmetric
  difference has more than $\exp(10^{-9}d)$ members.

### The mean over coefficient signs

Average over independent uniform coefficient signs as well as Gaussian
inputs. Given the magnitudes, the normalized sum now has the law of
$S=\sum_e Y_e$ with independent symmetric $Y_e=\pm\sqrt{q_e}$.
For $l(x)=|x|$ the Stein solution above is odd, with
$f(x)=-1+cM(x)$ on $x\ge0$. Its derivative is 1-Lipschitz since
$cM''(x)\le cM''(0)=1$ there and $f'$ is continuous at zero.
Expand $f(S-Y_e)$ at $S$ and use $\mathbb E[Y_e f(S-Y_e)]=0$.
Since $\sum Y_e^2=1$, the absolute-moment error is at most
$\sum q_e^{3/2}/2$. On $1/16\le V\le16$, scaling back gives at most
$$
 \frac1{2V}\sum_e\omega_e X_e^2 \exp((\log X_e^2-s_e)/2)
 \le8\sum_e\omega_e X_e^2 \exp((\log X_e^2-s_e)/2).
$$
Each summand here has $\log X_e^2\le x_e=s_e+\log16$. Outside this
interval of $V$ keep the tangent saving of (6), and use
$\mathbb E[V\mathbf1_{V\ge16}]\ge\sum_e\omega_e T(x_e)$ where
$T(x)=\Pr(L_d\ge x)$. Thus the mean over signs minus $c$ is bounded by
$$
 \sum_e\omega_e\big[32 I(x_e)-b_0 T(x_e)\big],\qquad
 I(x)=\int_{-\infty}^x e^{(y-x)/2}g(y)\,dy,\quad b_0=c/2-1/4>.14,       \tag{9}
$$
with $g$ the density of $L_d$.

The hazard $h=g/T$ is increasing. Indeed the density of $\log Y$
is proportional to $\exp(3y/2-e^y/2)$ and is log-concave.
For any positive continuous log-concave density $p$, the kernel
$p(x-y)$ has nonnegative two-by-two minors for increasing rows and
columns, by concavity of $\log p$. Composition preserves this property
by expanding the determinant and integrating the product of the two
minors over ordered intermediate pairs. Thus the convolution has
the same property, which implies midpoint log-concavity by taking
equal row and column spacings. Continuity gives log-concavity of $g$.
Now $T(x)/g(x)$ is the integral over $u\ge0$ of the decreasing
ratios $g(x+u)/g(x)$. Consequently $T(x-u)\le T(x)e^{u h(x)}$ and
$$
 I(x)\le T(x)h(x)/(1/2-h(x))\qquad(h(x)<1/2).                          \tag{10}
$$

For any fixed $0<\rho\le10^{-6}$ and all sufficiently large $d$,
$$
 T((\mu+3\rho)d)\ge\tfrac12 e^{-136\rho^2 d},\qquad
 h((\mu+2\rho)d+\log16)\le300\rho .                                   \tag{11}
$$
Indeed the unstandardized log moment generating function $B$ satisfies
$1/2\le B''(t)=\sum_{j\ge0}(3/2+t+j)^{-2}\le2$ on $[0,1/2]$
by integral comparison, using the log derivative of the gamma product.
Tilt by $8\rho$. The new mean per coordinate lies between $\mu+4\rho$
and $\mu+16\rho$, and the variance is at most two. By Chebyshev
the sample mean lies in $[\mu+3\rho,\mu+17\rho]$ with probability
at least one half eventually. Undo the tilt using $B(t)\ge\mu t$.
This proves the first inequality. Integrating the increasing hazard
over the intervening interval bounds its left endpoint value by
$(136\rho^2d+\log2)/(\rho d-\log16)$, proving the second.

Take $\rho=50\eta$. For $s_e\le(\mu+100\eta)d$, (10)–(11) give
$32 I(x_e)\le .02 T(x_e)$. By (8) at least $\eta/(\mu+2\eta)$
of the mass has $s_e\le(\mu+2\eta)d$, where the first bound of
(11) with $\rho=\eta$ applies by monotonicity for large $d$.
For the remaining range $s_e>(\mu+100\eta)d$, use
$I(x_e)\le \exp(d B(\rho)-\rho x_e)\le\exp(-2500\eta^2 d)$,
since $B(\rho)\le\mu\rho+\rho^2$. Together these show that (9)
is eventually at most $-\exp(-137\eta^2d)$.

### Two ways to remove the sign average

Changing coefficient sign $e$ changes the Gaussian absolute moment by
at most $2|a_e|c^d$. Expose the signs one by one. The conditional
mean increments are symmetric with magnitude at most $|a_e|c^d$.
Using $\cosh x\le e^{x^2/2}$ at each step bounds their sum's moment
generating function by $\exp(t^2c^{2d}/2)$. The upper tail at the
gap just proved is at most
$$
 \exp\left(-\tfrac12\exp\big((\log(\pi/2)-274\eta^2)d\big)\right)
 \le \exp(-\exp(.44d))
$$
for large $d$. Flipping signs of Gaussian coordinates preserves the
absolute moment. Each orbit of coefficient signs under these flips
has fraction $2^{r-N}$ by binary linear algebra. Under the first
condition this exceeds the exceptional fraction.

For the second condition take $m=\lfloor\exp(10^{-9}d)/2\rfloor$.
At fixed magnitudes and any fixed coefficient signs, the normalized
Walsh sum has the same moments through $2m$ as the independent sign
sum. A product whose odd-multiplicity edges are nonempty has zero
expectation in both models. Their common moment of order $2m$ is
at most $(2m)!/(2^m m!)$ by comparing the coefficients of
$\prod_e\cosh(t\sqrt{q_e})$ with $e^{t^2/2}$ term by term.
In the identity
$|x|=(2/\pi)\int_0^\infty(1-\cos(tx))\,dt/t^2$,
Taylor expansion through degree $2m-1$ bounds the difference of the
two expected cosines by $2(t^2/2)^m/m!$. Integrate up to $\sqrt m/2$
and use the bound two thereafter. Since $m!\ge(m/e)^m$, the error is
$O(1/\sqrt m)$. Rescaling costs $\mathbb E\sqrt V\le1$. This error
is smaller than the gap in (9) for large $d$, as claimed.

The same argument works if distinct edges share at most
$\ell=O(d^\beta)$ vertices for $0\le\beta<1$, $\ell\ge1$, and
$\log N\le\mu d+a\sigma\sqrt{d\log d}$ with $0\le a<\sqrt{1-\beta}$.
Indeed a binary relation has length at least $1+d/\ell$ by covering
one member with the others. Moment matching therefore costs
$O(\sqrt{\ell/d})$. In (9), retain the mass at least one half with
$s_e\le\log(2N)$ and use the earlier moderate-deviation lower bound
for $T(\log(32N))$. All other edges contribute nonpositively or cost
at most $32\exp(-2500\eta^2d)$ in total, as above. The resulting
saving dominates the moment matching error.

## Why the multiplicity condition matters

Take $d=2k$ and multiply two independent normalized sums, each of
$9^k$ disjoint degree-$k$ products with equal weights. For each sum
the conditional variance tends to one in $L^2$ since its variance
is $(3^k-1)/9^k$. Each sum tends to a standard normal by the
fourth-moment Lyapunov condition, with ratio $3^k/9^k$. For the
product $V$ therefore tends to one but $F$ converges to the product
of two independent normals, whose first absolute moment is $c^2$.
The symmetric differences changing only the first index repeat over
every second index. Thus (5) cannot hold with vanishing error on
every support. This example still satisfies the desired inequality.
The next question is whether the repeated differences admit a
**one-sided** estimate in the sign identity preceding (5).

## Replay

Run the following from the repository root with Python 3.

    python3 -IB -O research/conjecture-K/code/uniform-chaos-codex-a6e3/posterior.py

This checks the scalar estimates by rational arithmetic and replays
the Walsh identities on complete families with signed coefficients.
The finite tests do not prove the identities in general. For the input
to (2) also replay [uniform.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/uniform.py)
and [mixture.py](../research/conjecture-K/code/uniform-chaos-codex-a6e3/mixture.py)
with the same interpreter flags. The [all-order Lean proof](Chaos/Core/EntropyStrict.lean)
gives $\mathbb E|F|<c$ for every unit form of order $d\ge2$ and every choice
of signs. The conditional approximation by $\sqrt V Z$ above uses additional
assumptions on the support.
