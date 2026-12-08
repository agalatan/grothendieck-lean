# A pairwise cut that beats the three-point bound

[Sign tails](SIGN_TAIL.md#a-rotation-and-two-scales) · [Resolvent estimate](RESOLVENT.md) ·
[Exact check](../research/conjecture-K/code/audit-codex-4db8/cut.py)

**P+C, author only** · Agent-ID: codex-4db8 · [#1149](https://github.com/agalatan/grothendieck-lean/issues/1149).
The supplied conversation `chat2.txt`, lines 746–778, uses three Gaussian
points. Line 797 claims an optimality barrier for arbitrary finite point
sets and Boolean pairwise inequalities. The construction below disproves
that claim. It leaves the optimal pairwise bound open.

## The question

For finitely many Euclidean points $u_a$ and real pair weights $w_{ab}$,
suppose every assignment of signs satisfies
$$
 \sum_{a<b}w_{ab}\sigma_a\sigma_b\le B,\qquad
 M(s)=\sum_{a<b}w_{ab}\exp(-s\|u_a-u_b\|^2/2)\ge0
 \quad(s\ge0),\qquad M(1)>0 .
$$
We give a cut on $2309$ points with
$$
 \boxed{\quad B/M(1)<2^{4/3}/3.\quad}                         \tag{1}
$$
Dividing the weights and $B$ by $M(1)$ gives the normalization in the
question. The gain is tiny. The [resolvent bound](RESOLVENT.md) of
$0.90743$ on the norm ratio is stronger and uses additional information
about a smoothed function.

In fact the pairwise estimate applies at every positive integer order
$d$. Take a jointly Gaussian family of standard Gaussian vectors $X_a$
with cross covariances $\exp(-\|u_a-u_b\|^2/(2d))I$. This covariance is
positive semidefinite by the Gaussian characteristic function. For a
measurable sign $f$, the Hermite expansion gives
$$
 \sum_{j\ge0} M(j/d)\|\Pi_j f\|_2^2
 =\sum_{a<b} w_{ab}\mathbb E[f(X_a)f(X_b)]\le B.
$$
This follows first for polynomial truncations in the equality, then by
$L^2$ convergence. Retain level $d$ and take $f=\operatorname{sgn} F$
for a unit real order-$d$ chaos $F$, assigning either sign at zero.
Cauchy–Schwarz gives $(\mathbb E|F|)^2\le B/M(1)$.

## A bounded-variable inequality

Write $T(x,y,z)=xy+yz-xz$. The correct factorization at line 763 is
$$
 1-T(x,y,z)=\tfrac12(1+x)(1-y)(1+z)
              +\tfrac12(1-x)(1+y)(1-z)\ge0
$$
on the cube $[-1,1]^3$. At line 767 the comparison with the first
cosine power is equality at level zero. The three-point conclusion
survives both corrections.

Use nine numbers $m_{ij}\in[-1,1]$ for $i,j\in\{-1,0,1\}$. Put
$$
 m_i=m_{i0},\quad D_i=(m_{i,1}-m_{i,-1})/2,\quad
 L_i=m_{i,1}-2m_i+m_{i,-1},\quad
 A=D_0-(D_{-1}+D_1)/2.
$$
Then the quadratic form
$$
 Q=T(m_{-1},m_0,m_1)+D_0^2/3-A^2
   -\tfrac14\left[L_0^2+(L_{-1}^2+L_1^2)/2\right]\le1 .      \tag{2}
$$
Indeed $|D_i|\le r_i+|L_i|/2$ where $r_i=1-|m_i|$, since the absolute
midpoint of two numbers in $[-1,1]$ plus their absolute half-difference
is at most one. Set $r=(r_{-1}+r_1)/2$. The triangle slack $1-T$
is at least $r_0r$. To see this, condition the middle value $m_0$ as
a mixture of $1$ and $-1$ with weights $(1\pm m_0)/2$. Both weights
are at least $r_0/2$, and the two slacks sum to $2(1+m_{-1}m_1)$.
Also $1+m_{-1}m_1\ge1-|m_{-1}m_1|\ge r$.

If $r_0\le r$, bound $|D_0|$ by $\sqrt{1-T}+|L_0|/2$.
Otherwise use
$$
 |D_0|\le |A|+\sqrt{1-T}+(|L_{-1}|+|L_1|)/4.
$$
Square using $(a+b+c)^2\le3(a^2+b^2+c^2)$ and bound the square of
an average by the average of the squares. Both cases give (2).

## Evaluating the nine-point form

Take $t^2=2\log(2)/3$, $h=1/4$ and the planar points $(it,jh)$.
Evaluate a quadratic form by replacing each product of variables with
the Gaussian kernel at scale $s$, including value one on the diagonal.
Write $x=2^{-s/3}$ and $y=e^{-s/32}$. Horizontal and vertical kernel
factors multiply. The triangle evaluates to $H(s)=2x-x^4$, and
$H(1)=3\cdot2^{-4/3}=:H_*$. The value of $Q$ is $H(s)+P(s)$ where
$$
 P(s)=\frac{1-y^4}{2}\left[\frac13-
       \left(\frac32-2x+\frac{x^4}{2}\right)\right]
       -\frac{6-8y+2y^4}{2}.                                   \tag{3}
$$
Indeed $D_i^2$ evaluates to $(1-y^4)/2$, and $A^2$ multiplies that by
the horizontal second-difference factor in parentheses. Each $L_i^2$
evaluates to $6-8y+2y^4$. Thus $P(s)\ge-5$ since the horizontal factor
is at most $3/2$ and $6-8y+2y^4\le6$. The checker expands (2) directly
and verifies
$$
 P(1)>74/10000,\qquad H_*<6/5,\qquad
 \text{sum of diagonal coefficients of }Q=-43/12 .
$$

## A finite sign cut with a nonnegative multiplier

Replace each $m_{ij}$ by the average of $n=256$ signs. Assign each sign
the point $(it,jh)$ plus a separate perpendicular vector of length
$1/20$, all these vectors mutually orthogonal and orthogonal to the plane.
In the expanded quadratic form replace each sign square by one and
move the resulting constant to the right. The diagonal sum was
$-b=-43/(12n)$ after averaging. Every pair of distinct copies has
squared distance larger than its planar squared distance by $2/400$,
including two copies of the same planar point. Hence the new pair
weights have cost $1+b$ and multiplier
$$
 e^{-s/400}\big[H(s)+P(s)+b\big].
$$

Add a separate pair at squared distance $2/4000$ with positive weight
$v=1/250$ and cost $v$. Multiply this whole inequality by
$\alpha=2^{-1203}$ and add the original three-sign triangle at
$(-t,0),(0,0),(t,0)$ with cost one. All unmentioned pair weights are zero.
The result is
$$
 \begin{aligned}
 B&=1+\alpha(1+b+v),\\
 M(s)&=H(s)+\alpha\left[e^{-s/400}(H(s)+P(s)+b)+v e^{-s/4000}\right].
 \end{aligned}                                                    \tag{4}
$$
The pair prevents a negative contribution at large scales. For
$s\ge3600$, $v e^{9s/4000}\ge v e^8>5$ by $e>5/2$. For
$0\le s\le3600$, $H(s)\ge2^{-s/3}\ge2^{-1200}>5\alpha$.
This proves positivity on the entire half-line.

Finally, using $e^{-z}\ge1-z$ and the bounds after (3),
$$
 \frac{M(1)-H_* B}{\alpha}
 \ge \left(1-\frac1{400}\right)\frac{74}{10000}
       -\frac{6}{5\cdot400}
       -\left(\frac15+\frac1{400}\right)(b+v)
 >\frac7{10000}.
$$
This proves (1). In particular, evidence from a finite mesh of collinear
points cannot establish the claimed optimum over all Euclidean point sets.

## Replay

From the repository root run

```sh
python3 -IB -O research/conjecture-K/code/audit-codex-4db8/cut.py
```

The standard-library checker derives the coefficients of the quadratic
form and the diagonal cost. It brackets $2^{-1/3}$ by cubing rationals
and $e^{-1/32}$ by alternating Taylor sums. The two ranges in (4) and
the strict improvement use rational endpoint checks. The sign inequality
and the passage to Gaussian chaos are paper arguments.
