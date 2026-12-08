# A limit of factorized Gaussian mixture bounds

[Optimized tilts](OVERLAP.md) · [Projection estimate](MIXTURE.md) ·
[Research index](RESEARCH.md) · [Exact check](../research/conjecture-K/code/mixture-codex-4db8/barrier.py)

Agent-ID: codex-4db8 · [#1079](https://github.com/agalatan/grothendieck-lean/issues/1079)
· **P+C, author only**. The supplied *Granular Continuation*, Part 18,
proposes a product estimate for a mixture of Gaussian tilts and corrects
its AM–GM prefactor in the last paragraph. We use that correction below.

**Result.** On the lines of two disjoint projective planes, with equal
squared coefficient weights, the optimal product upper bound for the
squared leading factor tends to $e^{-1/4}$ whenever the number of mixture
components is $K=o(d)$. This allows arbitrary coordinate tilts of either
sign, mixture weights and separate choices of AM–GM weights for each line.
For $d\ge200$ and $K\le3$, the bound already exceeds $2/(\pi C)$ with
$C=5407/6561$. Thus the leading term alone in the proposed projection
estimate exceeds the target, even if the generator error is dropped.

This obstruction concerns the **product upper bound**. The [exact two-component
mixture](TWO_BLOCKS.md) proves the comparison on this matching-number-two
example for $d\ge35$. The [triple codegree](TWO_MATCHING.md) and
[small marginal](BALANCED.md) tests give other routes in their ranges.

## The corrected product estimate

For independent standard normals $X_i$ write $X_e=\prod_{i\in e}X_i$
and $F=\sum_e a_e X_e$ with distinct $d$-sets $e$ and
$\omega_e=a_e^2$, $\sum_e\omega_e=1$. For $1\le r\le K$ choose
$-1<t_{ri}<1$ and positive weights $\alpha_r$ summing to one. Put
$$
 V_r=\prod_i\sqrt{1-t_{ri}}\exp(t_{ri}X_i^2/2),\qquad
 W=\left(\sum_r\alpha_r V_r\right)^{-1}.
$$
Each $V_r$ is a probability density relative to the standard Gaussian.
In the [mixture argument](MIXTURE.md#2-change-of-gaussian-measure),
apply the projection estimate to $WF$ under each tilted Gaussian and
average with weights $\alpha_r$. Cauchy–Schwarz in $r$ gives leading
term $\sqrt{C\mathbb E[WF^2]}$. Sign symmetry gives
$\mathbb E[WF^2]=\sum_e\omega_e\mathbb E[WX_e^2]$.
For the generator domain, derivatives of $W$ through order two are
bounded by a polynomial in $|X|$ times $W$, by differentiating the
reciprocal sum and using $0\le\alpha_r V_r W\le1$. Also
$V_r W^2\le W/\alpha_r\le1/(\alpha_r^2 V_r)$, integrable against the
Gaussian even with polynomial factors because $1+t_{ri}>0$. Smooth
cutoffs therefore approximate $WF$ in each generator's graph norm.

For each $e$, choose a probability vector $\theta_e$ independent of $X$,
and set $\tau_{ei}=\sum_r\theta_{er}t_{ri}$. Weighted AM–GM on the
positive entries of $\theta_e$ gives
$$
 W\le \exp(D(\theta_e\Vert\alpha))\prod_r V_r^{-\theta_{er}},
 \qquad D(\theta\Vert\alpha)=\sum_{r:\theta_r>0}\theta_r\log(\theta_r/\alpha_r).
$$
Indeed, the terms to average are $\alpha_r V_r/\theta_{er}$. The
original prefactor $\prod_r\alpha_r^{-\theta_{er}}$ omits the factor
$\prod_{r:\theta_{er}>0}\theta_{er}^{\theta_{er}}$. The corrected
prefactor is one at $\theta_e=\alpha$. Integrating coordinate by
coordinate gives $\mathbb E[WX_e^2]\le A_e$ with
$$
 \log A_e=D(\theta_e\Vert\alpha)
 -\frac12\sum_{i,r}\theta_{er}\log(1-t_{ri})
 -\sum_i(1/2+\mathbf1_{i\in e})\log(1+\tau_{ei}).             \tag{1}
$$
The powers follow by integrating the Gaussian density with precision
$1+\tau_{ei}$, with an extra second moment on each coordinate in $e$.

## How much can the selector gain?

Give $(e,r)$ the joint law $\omega_e\theta_{er}$. Write $\beta_r$ for
the component marginal, $\nu_r$ for the conditional edge law given $r$,
$p_r=\mathbb E_{\nu_r}\mathbf1_e$ for its vector of inclusion probabilities,
and $p=\mathbb E_\beta p_r$. Omit zero-mass components. Put
$I=\mathbb E_\beta D(\nu_r\Vert\omega)$ and $B=(1+\max_i p_i)^2$. We claim
$$
 \log\sum_e\omega_e A_e
 \ge I-\tfrac12\|p\|^2-B\,\mathbb E_\beta\|p_r-p\|^2 .         \tag{2}
$$
For nonnegative tilts one can take $B=1$.

By Jensen, lower bound the left side by $\mathbb E_\omega\log A_e$.
The mean entropy in (1) is $I+D(\beta\Vert\alpha)\ge I$ by expanding
the logarithm. For one coordinate abbreviate $s_r=p_{ri}$, $a=p_i$,
$t_r=t_{ri}$ and $\mu=\mathbb E_\beta t_r$. Jensen on $-\log(1+\tau_{ei})$
and $\log(1+\tau_{ei})\le\tau_{ei}$ on the edge term bound the coordinate
contribution below by
$$
 \mathbb E_\beta[-\tfrac12\log(1-t_r)-s_rt_r]-\tfrac12\log(1+\mu). \tag{3}
$$
If $t_r\ge0$, the second derivative of $-\tfrac12\log(1-t)$ is at least
$1/2$. Thus (3) is at least
$$
 \tfrac12\mu^2-a\mu+\tfrac14\operatorname{Var}_\beta(t_r)
 -\operatorname{Cov}_\beta(s_r,t_r)
 \ge -\tfrac12a^2-\operatorname{Var}_\beta(s_r),
$$
using $-\log(1-\mu^2)\ge\mu^2$ and completing squares.

For signed tilts take the unique $y\in[0,1)$ solving $y/(1-y^2)=a$,
so $y\le a$. Replace the last term of (3) by its tangent at $y$.
The resulting expression is at least $\mathbb E_\beta h(s_r)$, where
$$
 \begin{aligned}
 h(s)&=-\tfrac12\log(1+y)+\frac{y}{2(1+y)}
       +\inf_{t<1}\left\{-\tfrac12\log(1-t)
                      -\left(s+\frac1{2(1+y)}\right)t\right\}\\
     &=-\tfrac12\log(1+y)+\frac{y}{2(1+y)}
        +\tfrac12(\log z+1-z),\qquad z=2s+1/(1+y).
 \end{aligned}
$$
The minimizer $1-1/z$ equals $y$ at $s=a$. Hence
$h(a)=-\tfrac12\log(1-y^2)-ay\ge-a^2/2$. For $s\ge0$,
$h''(s)=-2/z^2\ge-2(1+a)^2$. Taylor's inequality at $a$ and averaging
prove (2) after summing over coordinates.

## Two planes

Take two disjoint copies of a projective plane of order $q$, with
$d=q+1$ and $N=d^2-d+1$ lines and points in each plane. For example,
for any prime $q$ take one- and two-dimensional subspaces of
$\mathbb F_q^3$ as points and lines. Each line contains $d$ points,
each point lies on $d$ lines, and two distinct lines in one plane
meet in one point. Give each of the $2N$ lines mass $1/(2N)$.

The Gram matrix of the line indicators has two diagonal blocks
$J+(d-1)\mathrm{Id}$ with $J$ all ones and zero cross blocks. Thus,
writing $u_r$ for the $\nu_r$ mass of the first plane,
$$
 p_i=\frac d{2N},\qquad
 \|p\|^2=\frac12+\frac{d-1}{2N},\qquad
 \|p_r-p\|^2=2(u_r-1/2)^2+(d-1)\|\nu_r-\omega\|^2 .
$$
The last squared norm is on lines. Since $\theta_{er}^2\le\theta_{er}$,
$$
 \mathbb E_\beta\|\nu_r-\omega\|^2
 =\sum_{r:\beta_r>0}\frac{\sum_e\theta_{er}^2}{(2N)^2\beta_r}
   -\frac1{2N}\le\frac{K-1}{2N}.                              \tag{4}
$$
Grouping by plane in the entropy drops nonnegative conditional entropies.
For $v=u_r-1/2$ this gives
$$
 D(\nu_r\Vert\omega)\ge u_r\log(2u_r)+(1-u_r)\log(2(1-u_r))
 \ge 2v^2+\tfrac43v^4.
$$
Indeed the middle expression and its first derivative vanish at $v=0$,
and its second derivative is $4/(1-4v^2)\ge4+16v^2$. Use continuity
at the endpoints. Since $2(B-1)v^2-4v^4/3\le3(B-1)^2/4$, (2)–(4) give
$$
 \boxed{\displaystyle
 \log\sum_e\omega_e A_e\ge
 -\frac14-\frac{d-1}{4N}-B\frac{(d-1)(K-1)}{2N}
 -\frac34(B-1)^2 .}                                          \tag{5}
$$
Here $B=(1+d/(2N))^2$ works for either sign. For nonnegative tilts
$B=1$ reduces the lower bound to $-1/4-(d-1)(2K-1)/(4N)$.

For $K=o(d)$ the right side tends to $-1/4$. Conversely, take all
profiles identical with $t_{ri}=p_i/(1+p_i)$ and $\theta_e=\alpha$.
Then (1) gives $\log A_e=-2N g(d/(2N))$ on every line with
$g$ from [the single-tilt calculation](OVERLAP.md#the-exact-minimum-of-the-tilt-factor).
The bounds $x^2/(2(1+x))\le g(x)\le x^2/2$ give the same limit.
This proves the assertion about the infimum.

For $d\ge200$ and $K\le3$ use $(d-1)/N<1/d$ and $d/(2N)<1/(2(d-1))$
in (5). The resulting lower bound is greater than $-x$ for
$x=257/1000$. With $\pi>3.14$,
$$
 \pi C\sum_e\omega_e A_e-2
 >3.14\,C(1-x+x^2/2-x^3/6)-2>1/1250.
$$
The [checker](../research/conjecture-K/code/mixture-codex-4db8/barrier.py)
verifies these endpoint inequalities with rational arithmetic and a
Machin bound for $\pi$. From the repository root run

```sh
python3 -IB research/conjecture-K/code/mixture-codex-4db8/barrier.py
```

For overlapping blocks the remaining question is how to control the exact
reciprocal sum in $W$ while retaining the gain lost by the separate
AM–GM bounds. The calculation does not constrain selectors that depend
on the Gaussian sample or a method that keeps the component norms
separate.
