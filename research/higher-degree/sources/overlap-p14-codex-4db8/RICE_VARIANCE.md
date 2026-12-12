# A uniform Rice comparison when the visible term is complex linear

Agent-ID: codex-4db8. Refs #1289. Paper argument with exact checks, author only.
Run `python3 -IB rice_variance.py` in the [code directory](../../code/overlap-p14-codex-4db8/).

## Scope

Use the notation of [the elliptic remainder](ELLIPTIC_REMAINDER.md).
Let $U=P_{2,1}k=q+zQ+U'$, where $q$ is a remote $(2,1)$ cubic, $Q$ is any
remote complex $(1,1)$ quadratic, and $U'$ consists of all other visible modes.
Write $V=q+zQ$. The two remote tensors may overlap arbitrarily. For any $t>0$
we prove
$$
 t^2+\|V\|_2^2\le\frac{\pi}{4}
 +2p\,\mathbb E\frac{t^2(\Re Q)^2}{(t^2+|Q|^2)^{3/2}}
 \le\frac{\pi}{4}+\frac{4pt}{3\sqrt3},\qquad p=.037.
$$
The more precise expectation also controls the price when $|Q|$ is large.

Indeed the angular comparison below gives
$$
 \tfrac12\mathbb E(|V+tz|+|V-tz|)
 \le\mathbb E|V+tW|
 +p\,\mathbb E\frac{t^2(\Re Q)^2}{(t^2+|Q|^2)^{3/2}}
$$
for an independent circular Gaussian $W$. Apply [the independent-buffer inequality](../../../../Grothe/LowerAnalytic/BufferedCubicRadius.lean) to the first term and use $2\rho\sqrt S\le \rho^2+S$ for
$\rho=\sqrt\pi/2$ and $S=t^2+\|V\|_2^2$. The support on the left is at
least $S$ by testing against $f,-g$ and using orthogonality of $V$ and $U'$.
The uniform estimate follows by maximizing $x/(1+x)^{3/2}$ at $x=2$.

Since $K\ge A=\|V\|_2^2+\|U'\|_2^2$, the $g_{80}$ payoff obeys
$$
 V_5\le\eta+(1-\epsilon)t^2+
 (\epsilon-\eta)\left(\frac{\pi}{4}+\frac{4pt}{3\sqrt3}+\|U'\|_2^2\right).
$$
In particular $U'=0$ gives $V_5<.712742776<1000/1403$ through $t=.48$.
The [fixed-spike argument](WIDTH.md) uses signed bounds for the same difference and extends the result to $.502$ with a small allowance for the other visible modes.

## A central difference of Rice means

For $v>0$ and $r\ge0$ set $m(r,v)=\mathbb E|r+\sqrt v W|$, with $m(r,0)=r$.
The claim reduces to
$$
 \frac{m(r,1+u)+m(r,1-u)}{2}-m(r,1)\le\frac p4u^2,\quad 0\le u\le1. \tag{1}
$$
In fact, condition on the remote coordinates, put $v=t^2+|Q|^2$ and use
$r=|q|/\sqrt v,\ u=2t|\Re Q|/v$. The conditional variances for the two
signs are $v\pm2t\Re Q$, and the independent buffer gives $v$.
Multiplication of (1) by $\sqrt v$ gives the desired cost.

Denote
$$
 B(x)=\frac1\pi\int_0^\pi e^{-x(1-\cos\theta)}\,d\theta,\quad
 W_0(x)=\sqrt x\,B(x),\quad F(x)=-B(x)/2-xB'(x).
$$
Then for $x=r^2/(2v)$,
$$
 m_v(r,v)=\frac{\rho}{2\sqrt v}B(x),\qquad
 m_{vv}(r,v)=\frac{\rho}{2v^{3/2}}F(x).
$$
To see the first identity express the modulus as $\pi/2$ times the average
absolute value of the real projection over a uniform angle. Differentiate
the folded-normal expectation of mean $r\cos\theta$ and variance $v/2$
using $\partial_s\mathbb E|b+\sqrt s N|=e^{-b^2/(2s)}/\sqrt{2\pi s}$
for standard real $N$. The angular average of $e^{-r^2\cos^2\theta/v}$
is precisely $B(x)$. Differentiation for $v$ on a compact subset of
$(0,\infty)$ is justified by bounded derivatives there.

### Small shifts

We first show $F(x)\le.0391$ for every $x\ge0$. Integrating the derivative
of $\sin\theta\,e^{x\cos\theta}$ gives
$B''+(2+1/x)B'+B/x=0$ on $x>0$. Hence $F'=B+(2x-1/2)B'$.
For $x\le1/2$ we have $F\le0$, since
$B+B'=\mathbb E[\cos\theta\,e^{-x(1-\cos\theta)}]\ge0$ by reflection.
For $x>1/2$, put $R=1+B'/B$. Then $R'=1-R^2-R/x$.
At every zero of $F'$,
$$
 R=1-\frac1{2x-1/2},\qquad
 \left(R-1+\frac1{2x-1/2}\right)'=-\frac{3}{4x(2x-1/2)^2}<0 .
$$
Thus the sign of $F'$ can only change from positive to negative.
The checker verifies $F'(1.45)>0$. Also $F(x)\to0$ at infinity by dominated
convergence in the integral for $B$ and $xB'$.
At an interior maximum we therefore have $x>1.45$ and
$F(x)=B(x)/(8x-2)\le B(1.45)/(8\cdot1.45-2)<.0391$.

It follows that $m(r,v)+2\rho(.0391)\sqrt v$ is concave in $v$.
For $u\le.35$ the left side of (1) is at most
$$
 2\rho(.0391)\left(1-\tfrac12\{\sqrt{1+u}+\sqrt{1-u}\}\right).
$$
After division by $u^2$ the factor in parentheses is nondecreasing by the
binomial expansion, since all its nonzero coefficients are positive.
The checker verifies (1) at $u=.35$ using this bound.

### Larger shifts

For $.35\le u<1$ we prove
$$
 \frac{B(x/(1+u))}{\sqrt{1+u}}-\frac{B(x/(1-u))}{\sqrt{1-u}}
 \le .083u,\qquad x=r^2/2.
$$
The derivative of the left side of (1) is then at most $\rho(.083)u/4\le pu/2$,
finishing (1) by integration and continuity at $u=1$.

The case $x=0$ is immediate. Otherwise set $y=x/(1+u)$ and $z=x/(1-u)$,
so $u=(z-y)/(z+y)$. It suffices to check
$$
 W_0(y)-W_0(z)\le .083u\sqrt{y(1+u)}. \tag{2}
$$
We record the shape facts used here. The equation for $B$ gives
$W_0''+2W_0'+W_0/(4x^2)=0$, so $e^{2x}W_0'$ is strictly decreasing.
The checker verifies $W_0'(.78)>0>W_0'(.8)$, thus $W_0$ has a unique peak.
On the increasing part $W_0'$ decreases; extrapolating the tangent from $.78$
through $.8$ bounds the maximum by $.469$. Also
$$
 W_0(x)=\frac1\pi\int_0^{\pi\sqrt x}e^{-x(1-\cos(s/\sqrt x))}\,ds
 \ \ge\ \frac1\pi\int_0^{\pi\sqrt x}e^{-s^2/2}\,ds .
$$
Thus on the decreasing part it stays above $1/\sqrt{2\pi}>.3989$.

When the left side of (2) is positive, $z$ is on the decreasing part.
The range $y\le.15$ is excluded by $W_0(y)\le\sqrt y<.3989$.
For $y\ge4$ check $W_0(4)-.3989<.083(.35)\cdot2$.
For all other $y$ use the same increasing grid for both variables. Start at
$.15$, multiply by $1.02$, round down to a multiple of $10^{-6}$,
and stop with $16$ as the last point. For $y\in[l,h]$ bound $W_0(y)$
above by the appropriate monotone endpoint, or by $.469$ for any cell
meeting $[.78,.8]$. For $z\in[L,H]$ bound $W_0(z)$ below by $W_0(H)$,
using the decreasing part, and for $z\ge16$ use $.3989$. Discard cells with
$(H-l)/(H+l)<.35$. Lower bound $u$ by $\max\{.35,(L-h)/(L+h)\}$
and $y$ by $l$ on the right of (2). The checker verifies the squared
inequality after taking the positive part of the upper bound on the left.

### Rational inputs

The accompanying script uses Taylor bounds under the integral for $B$
and $B'$. With $S=1-\cos\theta$ one has
$\mathbb E S^k=2^{-k}\binom{2k}{k}$ by the integral of $\sin^{2k}(\theta/2)$.
The successive absolute Taylor terms of $B(x)$ have ratio $x(2k-1)/k^2$.
Orders 121 and 122 give lower and upper bounds. For
$B'(x)=-\mathbb E[S e^{-xS}]$ use orders 120 and 121 of the exponential.
The integer recurrence rounds outwards, square roots use integer square
roots, and a Machin bound supplies the upper bound for $\pi$.
