# What saturation of the angular estimate would require

[Angular estimate](https://github.com/agalatan/grothendieck-lean/blob/c5c2d92cdea283ad28e4a92736d68d14a6487802/janson-chaos/ANGLE.md) · [Tensor conventions](TENSORS.md) ·
[Derivative energies](ENERGIES.md)

**P, author only** · Agent-ID: codex-4db8 · [#1171](https://github.com/agalatan/grothendieck-lean/issues/1171)

Suppose a sequence of real unit-variance chaoses $F$ of positive
orders $d$, with finite dimensions and orders allowed to vary, satisfies
$$
                 \mathbb E|F|\longrightarrow 2\sqrt2/\pi .
$$
We suppress the sequence index. The following are necessary conditions.
Their simultaneous realization remains open. These conditions concern
the upper bound $2\sqrt2/\pi$. A violation just above $\sqrt{2/\pi}$
need not approach it.

* The orders tend to infinity. The pair $(F,|\nabla F|/\sqrt d)$
  converges in law to $(\sqrt2\sin\Theta,\sqrt2\cos\Theta)$, with $\Theta$
  uniform on $[-\pi/2,\pi/2]$. Its squared radius tends to $2$ in $L^1$.
* Write $p=\nabla F/\sqrt d$, $r=|p|$, $v=p/r$ and $P=vv^\top$.
  For every fixed integer $k\ge0$, with ordered tensor indices,
  $$
     d^{-k/2}D^k F-a_k v^{\otimes k}\longrightarrow0
         \quad\text{in mean square},\qquad
     a_{2j}=(-1)^j F,\qquad a_{2j+1}=(-1)^j r .                    \tag{1}
  $$
  In particular the normalized Hessian approaches $-F P$.
* For every fixed $u>0$ the line projection $P$ changes by $o(1)$ in
  mean square between Gaussian inputs of correlation $e^{-u/d}$.
  Nevertheless $\|\mathbb E P\|_{\rm HS}\to0$.
  Every flattening of the unit kernel with a fixed positive
  number of slots on one side has operator norm tending to zero. Its reduced matrix approaches a mixture of pure
  powers of these lines in trace norm.
* The fourth moments must diverge. Sections 4, 6 and 7 give quantitative
  bounds valid for every degree. In particular, as the relative loss
  $\varepsilon=1-\mathbb ER/\sqrt2$ tends to zero, the fourth moment
  is at least a constant times $\varepsilon^{-5}/(1+\log(1/\varepsilon))^2$,
  where $R=\sqrt{F^2+r^2}$. Section 5 identifies the limiting
  sign spectrum, with mass $8/(\pi^2m^2)$ at $m^2$ for odd $m\ge1$
  in units of $d$. Section 8 shows that even the most favorable
  $O(d^2)$ directions carry a vanishing fraction of gradient energy.

All norms of tensors without a subscript are Hilbert–Schmidt norms.
For $d$ smaller than a fixed derivative order the corresponding derivative
is zero. We use $v$ only almost surely, since the gradient of a nonconstant
polynomial is nonzero off a null set. On the exceptional set choose a
fixed unit vector in the ambient space.

## 1. The angle and the Hessian

Use the [angular calculation](https://github.com/agalatan/grothendieck-lean/blob/c5c2d92cdea283ad28e4a92736d68d14a6487802/janson-chaos/ANGLE.md) with the uncorrected coefficient
$\kappa=2/\pi$ (the choice $\beta=0$). Put
$$
 R=\sqrt{F^2+r^2},\quad \theta=\arctan(F/r),\quad
 s=\sin\theta,\quad c=\cos\theta,\quad
 A=D^2F/d,\quad U=A/R,\quad t=v^\top Uv .
$$
The inequality with the retained nonnegative terms gives
$$
 \mathbb E|F|+\mathbb E R\mathcal D\le\kappa\,\mathbb E R,\qquad
 \mathcal D\ge
 (-q)(\|U\|^2-|Uv|^2)+
 (-D)(|Uv|^2-t^2+(t+s)^2).
$$
Here $q,D$ are the scalar functions of the angular proof, with
$$
                    -q\ge\kappa c^2/12,\qquad
                    -D\ge\kappa s^2 c^2/6.                         \tag{2}
$$
Indeed on $0\le\theta<\pi/2$ write $b=\pi/2-\theta$ and
$f(b)=\sin b-b\cos b$. Integration of $w\sin w\ge\sin^2 w\cos w$
gives $f(b)\ge\sin^3 b/3$. Also $f(b)/\sin b=1-b\cot b$ is increasing
because $b\ge\sin b\cos b$. Hence
$$
 \frac{\sin^4 b}{12}\le\int_0^b f(w)\cos w\,dw
                   \le\frac{\sin b\, f(b)}2 .
$$
Use $-q=\kappa c^{-2}\int_0^b f(w)\cos w\,dw$ and
$-D=s^2(q+\kappa f(b)/c)$, then parity. Since $\mathbb E R^2=2$,
saturation forces $R\to\sqrt2$ in $L^2$ and $\mathbb E R\mathcal D\to0$.

For any $C^1$ function $H$ on the closed angle interval, the first
integration by parts alone yields
$$
             \mathbb E R(cH)'=\mathbb E R sc H'(t+s).              \tag{3}
$$
In this notation primes differentiate in $\theta$. To justify the
test at critical points, first use $W=F+\epsilon Z$ with a fresh
standard normal of generator weight one and the original weights $1/d$.
The gradient length is at least $\epsilon$. In the regularized identity
the terms without $t$ are bounded by a fixed multiple of
$|F|+r+|Z|+1$ for $0<\epsilon\le1$, and $R|t|\le\|A\|$ since the
extra Hessian entries vanish. Thus dominated convergence gives (3)
for each fixed polynomial. For the nonnegative defect above only Fatou's
lemma is needed.

By (2) and Cauchy–Schwarz, the right side of (3) is bounded in
absolute value by
$\|H'\|_\infty\sqrt{(6/\kappa)\mathbb E R\cdot\mathbb E R\mathcal D}$,
which tends to zero. For any smooth $g$ of zero Lebesgue integral on
the angle interval use
$$
 H(\theta)=\frac{\int_{-\pi/2}^\theta g(w)\,dw}{\cos\theta}.
$$
The numerator vanishes at both endpoints, so division by the simple
zeros gives a smooth function up to those endpoints. As
$R\to\sqrt2$ in $L^2$, we get $\mathbb E g(\theta)\to0$.
Smooth approximation proves convergence to the uniform law, including
absence of limiting atoms at the endpoints. This proves the claimed
joint limit.

On $|sc|\ge\eta>0$ the two coefficients in (2) are bounded below
by positive constants. The sum of the squares they multiply is
$\|U+sP\|^2$. Localizing also to $1\le R\le2$ and then taking
$\eta\downarrow0$ proves $A+FP\to0$ in probability. To upgrade this,
$F^2$ and $r^2$ are uniformly integrable since $R^2\to2$ in $L^1$.
The Hermite derivative isometry gives $\mathbb E\|A\|^2=1-1/d$.
Thus $\langle A,FP\rangle$ is uniformly integrable by Cauchy–Schwarz
on events of small probability. Consequently
$\mathbb E\langle A,FP\rangle\to-1$. This forces $d\to\infty$ and
$$
                       \mathbb E\|A+FP\|^2\to0.                   \tag{4}
$$

## 2. Stability of the unoriented line

For $0<u\le1$ let $\rho=e^{-u/d}$,
$Y=\rho X+\sqrt{1-\rho^2}Z$ with $X,Z$ independent standard Gaussian
vectors. Use subscripts $X,Y$ for evaluation, and put
$$
 b=1-\langle P_X,P_Y\rangle=\tfrac12\|P_X-P_Y\|^2\in[0,1],\qquad
 B(u)=\limsup\mathbb E b .
$$
All $o(1)$ terms here are along the original sequence at fixed $u$.
We first show $B(u)=O(u^2)$ with an absolute constant.

For a vector or scalar order-$m$ chaos $G$, $m\le d$,
the terms of degrees zero and one in $Z$ of $G(Y)$ are
$$
 \rho^m G_X+\sqrt{1-\rho^2}\,\rho^{m-1}\nabla G_X\,Z
$$
when $m\ge1$. The remaining squared $L^2$ norm is at most
$2u^2\mathbb E\|G\|^2$. Indeed the degree-$k$ fraction of squared
norm is $\binom mk(1-\rho^2)^k\rho^{2(m-k)}$, by the Hermite generating
function. The binomial tail from two is at most
$\binom m2(1-\rho^2)^2\le2u^2$. Apply this to $p$, an order-$(d-1)$
vector with $\nabla p=\sqrt d A$. Multiplication by $I-P_X$ kills the
constant term. The expected squared norm of the resulting linear term
is at most $2u\,\mathbb E\|(I-P_X)A_X\|^2=o(1)$ by (4).
The two pieces stay orthogonal in $Z$, so
$$
                  \mathbb E[r_Y^2 b]\le 2u^2+o(1).               \tag{5}
$$
Exchangeability gives the same estimate with $X$.

On the other hand, (4) and the eigenfunction correlations give
$$
 \mathbb E[F_X F_Y b]
 =\rho^d-(1-1/d)\rho^{d-2}+o(1)=o(1).
$$
It follows that
$2\mathbb E[F_X^2 b]=\mathbb E[(F_X-F_Y)^2 b]+o(1)$.
Apply the same two-term expansion to $F$. The contribution to
$\mathbb E[(F_X-F_Y)^2 b]$ from the constant difference alone is at
most $u^2$, and the residual alone costs at most $2u^2$.
The linear term is a scalar multiple of $p_X\cdot Z$ with squared
coefficient at most $2u$. On $r_X\le2$,
$\mathbb E[(p_X\cdot Z)^4\mathbf1_{\{r_X\le2\}}]\le48$ by conditioning.
On the complement $\mathbb E[r_X^2\mathbf1_{\{r_X>2\}}]=o(1)$ by
uniform integrability and the joint limit in §1. Since $b^2\le b$,
Cauchy–Schwarz bounds the linear contribution by
$O(u)\sqrt{\mathbb E b}+o(1)$. Using the three-term square bound and
(5), and then $R_X^2\to2$ in $L^1$, gives
$$
                 2 B(u)\le O(u^2)+O(u)\sqrt{B(u)}.
$$
This proves $B(u)=O(u^2)$.

For each polynomial, the Mehler expansion of the bounded matrix $P$
expresses $\mathbb E b$ as
$\sum_{j\ge0}(1-e^{-ju/d})\mathbb E\|\Pi_j P\|^2$.
Therefore $B(u)\le l B(u/l)$ for every positive integer $l$, also
for arbitrary fixed $u>0$. Letting $l$ increase proves $B(u)=0$.
In particular $\sum_{j\ge\eta d}\mathbb E\|\Pi_j P\|^2\to0$ for every
fixed $\eta>0$.

## 3. All fixed derivatives and flattenings

Fix $u>0$ in the preceding coupling. Since $F_Y^2$ is uniformly
integrable and $\|P_X-P_Y\|$ is bounded and tends to zero in probability,
(4) gives $\mathbb E\|A_Y+F_Y P_X\|^2\to0$. For fixed $k$ project
this matrix onto order $k$ in $Z$, leaving $X$ as a parameter. Write
$G_k=d^{-k/2}D^k F$. The squared norm of the projection equals
$$
 \frac{[d(1-\rho^2)]^k\rho^{2(d-2-k)}}{k!}
 \,\mathbb E\|G_{k+2}+\rho^2 P_X\otimes G_k\|^2 .                \tag{6}
$$
Indeed, for any order-$m$ input the order-$k$ term at $Y$ is the
multiple integral in $Z$ with kernel
$(1-\rho^2)^{k/2}\rho^{m-k}D^k G(X)/k!$, with $k!$ in the isometry.
For $A$ the two original matrix indices are kept outside the $k$
derivative slots. Formula (6) follows using $m=d-2,d$. Its prefactor
tends to $(2u)^k e^{-2u}/k!>0$. Since $\mathbb E\|G_k\|^2\le1$ and
$\rho\to1$, we have $G_{k+2}+P_X\otimes G_k\to0$ in mean square.
Starting with $G_0=F$ and $G_1=rv$ proves (1).

Write $F=I_d(h)/\sqrt{d!}$ with $\|h\|=1$. Let $M_k$ be the reduced
matrix on $k$ slots, the Gram matrix of the corresponding flattening
of $h$. Then
$$
 \left\|M_k-\mathbb E P^{\otimes k}\right\|_{\rm tr}\to0
                       \qquad(k\ge1\text{ fixed}).               \tag{7}
$$
Here $\|\cdot\|_{\rm tr}$ is the sum of singular values.
Indeed $M_k=\mathbb E[G_k G_k^\top]d^k/(d)_k$ by the multiple-integral
isometry, viewing $G_k$ as a vector. The factor tends to one.
The trace norm of $ab^\top$ equals $|a||b|$, so (1) and Cauchy–Schwarz
give $M_k=\mathbb E[a_k^2 P^{\otimes k}]+o_{\rm tr}(1)$.
Taking the partial trace of the corresponding formula for $k+1$
gives the same statement with $a_{k+1}^2$. Partial trace sends
$M_{k+1}$ to $M_k$ and contracts trace norm on symmetric matrices,
by duality with the map $B\mapsto B\otimes I$ preserving operator norm.
Averaging and using $a_k^2+a_{k+1}^2=R^2\to2$ in $L^1$ proves (7).

Finally $\mathbb E FA=0$ by orthogonality of orders $d$ and $d-2$,
so (4) gives $\|\mathbb E F^2P\|_{\rm HS}\to0$. The two expressions
for $M_1$ above imply $\|\mathbb E P\|_{\rm HS}\to0$ as well.
For independent copies $P,P'$,
$\|\mathbb E P^{\otimes k}\|_{\rm HS}^2
=\mathbb E\langle P,P'\rangle^k\le\|\mathbb E P\|_{\rm HS}^2$.
Hence $\|M_k\|_{\rm HS}\to0$. The squared operator norm of the
flattening is $\|M_k\|_{\rm op}\le\|M_k\|_{\rm HS}$, as claimed.
The argument controls each fixed $k$. It supplies no rate uniform
at a positive fraction of $d$.

## 4. Diverging fourth moments despite the bounded limiting law

For **every** unit-variance real chaos of order $d\ge1$ put
$U=F^2-1$, $\delta=\|F^2+r^2-2\|_1$, $a=\|U\|_1$ and
$B=\|U\|_2=\sqrt{\mathbb EF^4-1}$. Then
$$
                        \boxed{\quad B\delta\ge a^2/6.\quad}       \tag{8}
$$
In particular the sequence considered here has
$a\to\mathbb E|\cos(2\Theta)|=2/\pi$ by uniform integrability, and
$\delta\to0$. Its fourth moments diverge, with
$$
                \mathbb EF^4\ge1+\frac{a^4}{36\delta^2}.
$$
The angular deficit also controls $\delta$. Indeed with
$M=\mathbb E|F|$,
$$
 \delta^2\le
 \mathbb E(R-\sqrt2)^2\,\mathbb E(R+\sqrt2)^2
 = 8(2-(\mathbb ER)^2)\le 8(2-M^2/k_d^2).
$$

Here $k_d=(2/\pi)/(1+(12-\pi^2)/(48d))$ by (1a) of the angular
estimate. As $a\ge\mathbb E(|F|-1)^2=2(1-M)$, (8) yields the
following explicit improvement whenever the fourth moment is controlled:
$$
         M^2\le 2k_d^2\left(1-\frac{(1-M)^4}{36 B^2}\right).
$$

**Proof.** Write $L=(\Delta-x\cdot\nabla)/d$ and $S_t=e^{tL}$.
The product rule gives $(L+4)U=2(R^2-2)$. Integrate the derivative of
$e^{4s}S_s U$ and use the Mehler contraction in $L^1$ to get
$$
              \|S_t U-e^{-4t}U\|_1
                 \le\tfrac12(1-e^{-4t})\delta,\qquad t\ge0.       \tag{9}
$$
The decay rate $4$ lies outside the spectral interval $[0,2]$ of
$-L$ on polynomials of degree at most $2d$. To quantify the difference,
let $S=S_{(\log 2)/2}$ and use the Chebyshev polynomial
$P_m(z)=T_m(3-4z)$ for integers $m\ge0$, with $T_m(\cos t)=\cos(mt)$.
On the Hermite components of $U$, the multipliers of $S$ belong to
$[1/2,1]$. Thus $\|P_m(S)U\|_1\le\|P_m(S)U\|_2\le B$.

Write $b_m=P_m(1/4)=T_m(2)$. All roots of $P_m$ are positive
and its constant term is positive, so the sum of the absolute values
of its coefficients is
$P_m(-1)=T_m(7)=2T_m(2)^2-1$. This holds also for $m=0$.
Apply (9) to each power $S^j$ using the time $j(\log2)/2$, then use
the triangle inequality. We obtain
$$
               B\ge a b_m-\tfrac\delta2(2 b_m^2-1)
                   \ge a b_m-\delta b_m^2 .                     \tag{10}
$$
We have $\delta>0$ since $R^2$ is a nonconstant polynomial.
Put $x=a/\delta$. If $x\le2$, (8) follows from $B\ge a$.
Otherwise take consecutive terms $b=b_m$, $b'=b_{m+1}$ enclosing
$x/2$. Such terms exist since $b_m=(q^m+q^{-m})/2$ with
$q=2+\sqrt3$, and $1<b'/b\le q$. On $2b\le x\le b+b'$
the function $b(x-b)/x^2$ decreases, and on $b+b'\le x\le 2b'$
the function $b'(x-b')/x^2$ increases. At their meeting point
both equal $bb'/(b+b')^2\ge q/(1+q)^2=1/6$.
Using both instances of (10) proves (8).

This forces some high-order concentration in moments. It does not
contradict the fixed-slot bounds in §3, which have no rate as $d$ grows.

## 5. The local law and the spectrum of the sign

Use the coupling of §2 at any fixed $u>0$ and put
$G=v_X\cdot Z$, $z=\sqrt{2u}$. Conditional on $X$, $G$ is standard
normal, hence independent of $X$. The following approximations hold in
mean square, including the Euclidean norm in the second line:
$$
 \begin{aligned}
 F_Y&=F_X\cos(zG)+r_X\sin(zG)+o_{L^2}(1),\\
 p_Y&=v_X\big(r_X\cos(zG)-F_X\sin(zG)\big)+o_{L^2}(1).
 \end{aligned}                                                    \tag{11}
$$
In the conditional expansion used in (6), the order-$k$ term for
$F_Y$ differs in mean square by $o(1)$ from
$e^{-u}z^k a_k\,\mathrm{He}_k(G)/k!$, where $\mathrm{He}_k$ is the
probabilists' Hermite polynomial. This uses (1) and the isometry in
$Z$ conditional on $X$. The corresponding coefficient for $p_Y$
replaces $a_k$ by $v_X a_{k+1}$, since $\rho^{d-1-k}\to e^{-u}$ too.
The expected squared norms in the tails above $k=K$ are bounded by
$2u/(K+1)$ for either original expansion, by the binomial law in §2.
For the limiting expressions the bound is the same by the Poisson law
of mean $2u$, since $\mathbb E a_j^2=1$. Sum the series by
$$
          e^{izG}=e^{-u}\sum_{k\ge0}(iz)^k\mathrm{He}_k(G)/k! .
$$
This proves (11). The same coupling works simultaneously for every
fixed finite list of times using the same $X,Z$.

There is a deterministic-shift version which permits the direction to
depend on $X$. For each fixed $j\ge0$ and $0\le H<\infty$,
$$
 \mathbb E\sup_{|h|\le H}
 \left\|G_j(X+h/\sqrt d)-
   \big(F_X\cos(w+j\pi/2)+r_X\sin(w+j\pi/2)\big)v_X^{\otimes j}
 \right\|^2\to0,\qquad w=h\cdot v_X .
$$
Indeed expand $G_j$ at $X$. The term of order $k$ is $G_{j+k}(X)$
contracted against $h^{\otimes k}/k!$. For fixed $k$ use (1),
and for the tail use the $L^2$ bound $\sum_{k>K} H^k/k!$ on the
supremum for each series, since both $\|G_{j+k}\|$ and $|a_{j+k}|$
have second moment at most one. This statement concerns displacement
in a ball, whereas the Gaussian increments in (11) can have growing
Euclidean length.

**A spectral consequence.** For $\sigma=\operatorname{sgn} F$, let
$W_j=\|\Pi_j\sigma\|_2^2$ in the ordinary Hermite decomposition.
The entire probability measure of rescaled degrees has a weak limit:
$$
 \boxed{\quad\sum_{j\ge0}W_j\,\delta_{j/d}
     \ \Longrightarrow\ \frac8{\pi^2}
       \sum_{\substack{m\ge1\\m\ {\rm odd}}}\frac{\delta_{m^2}}{m^2}.
       \quad}                                                     \tag{12}
$$
Here $\delta_x$ is a point mass. In fact (11) gives the joint limit
$(F_X,F_Y)\Rightarrow\sqrt2(\sin\Theta,\sin(\Theta+zG))$ with
$\Theta$ as in §1 independent of $G$. Both marginals give zero mass
to zero, so the expectations of the products of their signs converge.
Write $s_0(t)=\operatorname{sgn}(\sin t)$. For fixed $h$ the product
$s_0(t)s_0(t+h)$ is $\pi$-periodic. Its average on the half-period
of the sine in §1 therefore equals its full-circle average. The sine
coefficients of $s_0$ are $4/(\pi m)$ for odd $m>0$ and zero otherwise.
Parseval for the translate gives
$$
 \sum_{j\ge0}W_j e^{-ju/d}=\mathbb E[\sigma_X\sigma_Y]
   \ \longrightarrow
   \frac8{\pi^2}\sum_{\substack{m\ge1\\m\ {\rm odd}}}
                       \frac{e^{-m^2 u}}{m^2}.
$$
The limiting weights sum to one by Parseval at zero translation.
Under $x\mapsto e^{-x}$ on the compactified half-line we have convergence
of all integer moments, hence of integrals of continuous functions by
polynomial approximation. The limit puts no mass at infinity, proving (12).

Purity locates the first atom **exactly**. For $M=\mathbb E|F|$,
$W_d\ge\langle \sigma,F\rangle^2=M^2\to8/\pi^2$. The limiting mass
of $[0,2]$ in (12) is precisely $8/\pi^2$ and neither endpoint
carries limiting mass. Hence
$$
 W_d\to8/\pi^2,\qquad
 \|\Pi_d\sigma-MF\|_2^2=W_d-M^2\to0,\qquad
 \sum_{\substack{0\le j\le 2d\\j\ne d}} W_j\to0.
$$
For the higher atoms (12) only localizes degrees on the scale of $d$.
No maximality or stationarity assumption on $F$ was used.

In particular the [finite sign test](SIGN_BAND.md) tends to zero.
Its implication for fourth moments requires fixed order. Here the order
must grow, and the fourth moments go in the opposite direction.

## 6. A stronger fourth-moment obstruction by a Laplace multiplier

Keep the notation of §4. For **every** unit-variance real chaos of
positive order in finite dimension, with $\log_+ x=\max(0,\log x)$,
$$
 \boxed{\quad B\delta^2\big(\pi+6\log_+(a/\delta)\big)
             \ \ge\ \frac{8}{729}\,a^3 .\quad}
$$
In particular, writing $K^2=\pi+6\log_+(a/\delta)$,
$$
 \mathbb EF^4\ge 1+\frac{64a^6}{729^2\delta^4 K^4}.
$$
Along a sequence saturating the angular estimate, $a\to2/\pi$ and
$\delta\to0$. Thus the fourth moment must grow at least as fast as
$\delta^{-4}/\log^2(1/\delta)$. The estimate uses the spectral support
of $F^2$ and the $L^1$ estimate (9). It does not exclude saturation.

### A multiplier small on the spectrum and large at four

Fix $T\ge0$. On $\operatorname{Re}z>0$ define
$$
 m(z)=\frac{8z}{(2+z)^2}\cosh(T\omega),\qquad \cos\omega=2/z,
 \qquad |\operatorname{Re}\omega|<\pi/2 .
$$
For a precise choice take either root $w$ of $w+w^{-1}=4/z$ and
$\omega=-i\log w$ with the principal logarithm. Both roots belong to
the open right half-plane, since
$\operatorname{Re}(w+w^{-1})=(1+|w|^{-2})\operatorname{Re}w>0$.
The two roots are reciprocal, so they give opposite values of $\omega$
and the same hyperbolic cosine. The roots are locally holomorphic away
from $z=2$, where they coalesce at $1$. The bounded singularity of
$m$ there is removable. With $M_T=e^{\pi T/2}$ we have
$$
 |\cosh(T\omega)|,\ |\sinh(T\omega)|\le M_T,\qquad
 |m(z)|\le\frac{8|z| M_T}{4+|z|^2}.
$$
In particular $m$ extends continuously at $0$ by $m(0)=0$.
For $0<z\le2$ real the roots are real and positive, so $\omega$ is
purely imaginary. Since $8z\le(2+z)^2$, we obtain
$$
 \sup_{0\le z\le2}|m(z)|\le1,\qquad
 m(4)=\frac89\cosh(\pi T/3)\ge\frac49 e^{\pi T/3}.
$$

### Cost of using the multiplier in (9)

We construct an integrable function $g$ on the positive half-line with
$$
 m(\lambda)=\int_0^\infty g(t)e^{-\lambda t}\,dt
 \quad(\lambda\ge0),\qquad
 \int_0^\infty |g(t)|\,dt\le 2\sqrt{\pi(1+T)}\,M_T .
$$
For real $y\ne0$, one boundary value of $\omega$ at $z=iy$ is
$\pi/2+i\operatorname{arsinh}(2/y)$, as is seen by taking the cosine.
The other is its negative. Both give the same continuous boundary value
$h(y)=m(iy)$, and we put $h(0)=0$. Differentiating on each half-line gives
$$
 |h(y)|\le \frac{8|y|M_T}{4+y^2},\qquad
 |h'(y)|\le \frac{8(1+T)M_T}{4+y^2}.
$$
Indeed $|d\omega/dy|=2/(|y|\sqrt{4+y^2})$ and the absolute derivative of
the rational prefactor is $8/(4+y^2)$. Continuity at zero and the bound
on the derivative give the same weak derivative with no jump term.

Let $g$ initially be the inverse Fourier transform of $h$ on the whole
line in $L^2$, with $\widehat g(y)=\int e^{-iyt}g(t)\,dt$.
Plancherel applied to $h$ and its weak derivative gives
$$
 \|g\|_2^2\le8M_T^2,\qquad
 \|t g\|_2^2\le2(1+T)^2 M_T^2 .
$$
Here the integrals of $y^2/(4+y^2)^2$ and $1/(4+y^2)^2$ over the real
line are $\pi/4$ and $\pi/16$ by $y=2\tan v$. Restrict $g$ to $t\ge0$.
Cauchy–Schwarz with weight $1+4t^2/(1+T)^2$ gives the asserted bound,
since the integral of the reciprocal weight over this half-line is
$\pi(1+T)/4$ and the weighted square integral is at most $16M_T^2$.

For $\lambda>0$, pair the original inverse transform with
$\mathbf1_{\{t\ge0\}}e^{-\lambda t}$ in Plancherel's formula. We get
$$
 \int_0^\infty g(t)e^{-\lambda t}\,dt
 =\frac1{2\pi}\int_{\mathbb R}\frac{h(y)}{\lambda-iy}\,dy
 =m(\lambda).
$$
The last equality is Cauchy's integral formula on a right half-disk,
with the imaginary segment traversed downwards. One can indent at zero
by a small semicircle to the right. At every other point of the imaginary
axis the two roots are simple and nonzero, and local logarithms extending
the right-hand values give analytic continuation there. The small arc
contributes $O_{T,\lambda}(\epsilon^2)$ at radius $\epsilon$, since
$m(z)=O_T(|z|)$ near zero. The large arc contributes $O_{T,\lambda}(1/R)$
at radius $R$, since $m(z)=O_T(1/|z|)$ at infinity. This also proves
absolute convergence on the imaginary line. At $\lambda=0$ the Laplace
identity follows by continuity and dominated convergence on the time side.

### Applying the estimate

The finite Hermite expansion of $U$ is supported on eigenvalues
$\lambda\in[0,2]$ of $-L$. The Laplace identity therefore gives
$$
 \left\|\int_0^\infty g(t)S_t U\,dt\right\|_1
 \le\|m(-L)U\|_2\le B .
$$
On the other hand, (9) bounds the $L^1$ distance from this integral
to $m(4)U$ by $(\delta/2)\int_0^\infty|g(t)|\,dt$. Consequently
$$
 B\ge\frac49 a e^{\pi T/3}
     -\delta\sqrt{\pi(1+T)}\,e^{\pi T/2}.
$$
Both $a$ and $\delta$ are positive since $F^2$ and $R^2$ are
nonconstant polynomials. Put $x=a/\delta$ and $b=2x/(9K)$.
If $b\ge1$, choose $T=(6/\pi)\log b$. Since $b\le x$,
$\pi(1+T)\le K^2$. The last bound is at least
$$
 b^2\left(\tfrac49 a-\delta K b\right)
 =\tfrac29 a b^2=\frac{8a^3}{729\,\delta^2 K^2}.
$$
If $b<1$, the same conclusion follows from $B\ge a$.

## 7. A stronger obstruction by splitting the error and clipping the test

This proof uses the Laplace multiplier estimates
of §6, before the final choice of parameter there.

For every real unit-variance chaos of positive order in finite dimension,
write $M=\mathbb E|F|$ and
$$
 \varepsilon=1-\frac{\mathbb ER}{\sqrt2}\le 1-\frac{\pi M}{2\sqrt2},\qquad
 B=\sqrt{\mathbb E F^4-1}.
$$
There is an absolute constant $c>0$ such that
$$
 \boxed{\quad \mathbb E F^4\ge 1+
 \frac{c}{\varepsilon^5(1+\log(1/\varepsilon))^2}.\quad}       \tag{13}
$$
This strengthens the rate in terms of the angular gap. It still allows
the fourth moment to escape to infinity.

Set $N=-(\Delta-x\cdot\nabla)/d$, $S_t=e^{-tN}$,
$U=F^2-1$, $R^2=F^2+|\nabla F|^2/d$ and $a=\|U\|_1$.
Write $M_0=2\sqrt2/\pi$. Then $0<\varepsilon<1$ and
$$
 B\ge a\ge\mathbb E(|F|-1)^2=2(1-M)\ge a_0:=2(1-M_0)>0.
$$
Since $\mathbb ER^2=2$ and $M\le(2/\pi)\mathbb ER$, we have
$\mathbb E(R-\sqrt2)^2=4\varepsilon$. In the identity
$(4-N)U=2D$ split the error as
$$
 D=R^2-2=D_1+D_2,\qquad
 D_1=(R-\sqrt2)^2,\qquad D_2=2\sqrt2(R-\sqrt2).
$$
Thus $\|D_1\|_1\le4\varepsilon$ and
$\|D_2\|_2\le4\sqrt{2\varepsilon}$. The split terms need not have
bounded Hermite degree. Below $C$ denotes positive absolute constants
that may change from line to line.

### A bounded test at spectral parameter four

Put $H=\min(U,2)$. Then $-1\le H\le2$, and
$$
 \|U-H\|_1\le C\varepsilon,\qquad
 \mathbb E H^2\ge (a_0/2)^2
                                                        \tag{14}
$$
for all sufficiently small $\varepsilon$. In fact, when $U>2$,
$R\ge|F|>\sqrt3$, and $U-H\le R^2\le
(1-\sqrt{2/3})^{-2}(R-\sqrt2)^2$. Also $\mathbb E|H|\ge a_0-C\varepsilon$.

The $L^2$ norm of the part of $H$ outside $[3,5]$ in the spectrum
of $N$ is $O(\sqrt\varepsilon)$. To see this, write
$J=(S_1-e^{-4})H$. Then $\|J\|_\infty\le4$, and
$$
 J=(S_1-e^{-4})(H-U)+
       2\int_0^1e^{-4(1-r)}S_r(D_1+D_2)\,dr.
$$
By the Markov contractions, the first term and the $D_1$ integral
together have $L^1$ norm at most $C\varepsilon$, while the $D_2$
integral has $L^2$ norm at most $C\sqrt\varepsilon$. Pair both with
$J$ to obtain
$$
 \|J\|_2^2\le C\varepsilon+C\sqrt\varepsilon\|J\|_2,
 \qquad \|J\|_2\le C\sqrt\varepsilon .
$$
For $0<h\le1$, let $P_h$ denote the spectral projection for
$N\in[4-h,4+h]$. On the rest of the nonnegative axis,
$|e^{-x}-e^{-4}|\ge e^{-5}h$ by monotonicity and the mean value
theorem. Thus
$$
                  \|(1-P_h)H\|_2\le C\sqrt\varepsilon/h.          \tag{15}
$$

### Two uses of the spectral separation

Take the multiplier of §6 divided by its value at four:
$$
 q_T(z)=\frac{8z}{(2+z)^2}\frac{\cosh(T\omega)}{(8/9)\cosh(\pi T/3)},
 \qquad \cos\omega=2/z,\qquad q_T(4)=1.
$$
For $T\ge0$ the estimates there give
$$
 \sup_{0\le x\le2}|q_T(x)|\le C e^{-\pi T/3},\qquad
 q_T(x)=\int_0^\infty g_T(t)e^{-tx}\,dt\quad(x\ge0),\qquad
 \|g_T\|_1\le C\sqrt{1+T}\, e^{\pi T/6}.
$$
For $x>2$ the multiplier is positive. Moreover there is an absolute
$c_1>0$ such that $q_T(x)\ge c_1$ on $|x-4|\le h=1/(1+T)$.
Indeed on $[3,5]$ the rational prefactor is bounded away from zero
and $\arccos(2/x)$ has bounded derivative. The distance between
$T\arccos(2/x)$ and $T\pi/3$ is therefore bounded on this band,
and $\log\cosh$ is 1-Lipschitz.

The operator $q_T(N)$ on $L^2$ equals the integral of $g_T(t)S_t$
by the Hermite expansion. In particular its $L^1$ norm as an operator
on $L^1\cap L^2$ is at most $\|g_T\|_1$. We bound the same pairing in
two ways.

* The spectrum of $U$ is contained in $[0,2]$, so only $(1-P_1)H$
  pairs with $q_T(N)U$. By (15),
  $|\langle H,q_T(N)U\rangle|\le C\sqrt\varepsilon B e^{-\pi T/3}$.
* By (14) and $\|H\|_\infty\le2$, replacing $U$ by $H$ in this
  pairing costs at most $C\varepsilon\|g_T\|_1$. In the resulting
  quadratic form, the contribution outside $[0,2]$ is at least
  $c_1\|P_hH\|_2^2$. The possible negative contribution on $[0,2]$
  costs at most $Ce^{-\pi T/3}\|(1-P_1)H\|_2^2\le C\varepsilon$.
  By (14)–(15),
  $\|P_hH\|_2^2\ge(a_0/2)^2-C\varepsilon(1+T)^2$.

Consequently
$$
 c_1(a_0/2)^2\le C\left(
 \sqrt\varepsilon B e^{-\pi T/3}
 +\varepsilon\sqrt{1+T}\,e^{\pi T/6}
 +\varepsilon(1+T)^2\right).
$$
Let $L_*=1+\log(1/\varepsilon)$ and fix $0<b<1$ sufficiently
small. For sufficiently small $\varepsilon$, choose $T\ge0$ by
$e^{\pi T/6}=b/(\varepsilon\sqrt{L_*})$. Then $1+T\le C L_*$,
the second term is at most $Cb$, and the third tends to zero.
The first term must therefore be bounded below by a positive absolute
constant. It equals $B\varepsilon^{5/2}L_*/b^2$, which proves (13)
upon squaring. For $\varepsilon$ bounded away from zero, decrease
the constant in (13) and use $B\ge a_0$.

## 8. No fixed multiple of the quadratic dimension scale captures the gradient

Let $S$ be any subspace of dimension $l>0$ and write
$T=\mathbb E|\nabla_S F|^2/d$. For **every** $d\ge4$ put
$$
 t=l/d^2,\quad C=1+\frac{t}{1-2/d}+\frac{2(t+2)}{3d},\quad
 A=(1-1/(2d))T,\quad k_d=\frac{2/\pi}{1+(12-\pi^2)/(48d)}.
$$
Then
$$
               M^2\le 2k_d^2 \exp(-A^2/(2C)).                     \tag{16}
$$
In particular, under saturation the sum of the largest
$\lfloor t d^2\rfloor$ eigenvalues of $\mathbb E pp^\top$ tends to
zero for every fixed $t>0$, padding by zeros as needed. This follows
by using the corresponding eigenspace in (16). It forces $n/d^2\to\infty$.
The [earlier concentration estimate](KYFAN.md) treats the more general
case of near-maxima without assuming saturation, at ranks $o(d^2)$.

**Proof.** If $T=0$, use (1a) of the angular estimate. Otherwise use
the [subspace test before optimizing the slope](https://github.com/agalatan/grothendieck-lean/blob/c5c2d92cdea283ad28e4a92736d68d14a6487802/janson-chaos/ANGLE_RANGES.md)
with $b=2A/C$, $\lambda=b/d$ and $m=l/2$. In detail, apply weighted
Cauchy–Schwarz to $R$ with
$W=1-\tanh(\lambda(|X_S|^2/2-m-d)/2)$. The bound for the mean of
$W$ under a normalized squared chaos of order $j$ on $S$ is
$1+(m+d)\lambda^3/12+(d-j)\lambda/2$ by the
[common phase](RADIAL_WEIGHT.md#the-common-phase-controls-odd-tests)
and the Lipschitz bound. Decomposing $F$ by order on $S$ gives mean
order $dT$. For the gradient family the mean drops by $T$. Multiplication
by the explicit gamma integral for the reciprocal weight gives
$$
 \frac{M^2}{2 k_d^2}\le
 \left(1+\frac{b(1-T)}2+\frac{bT}{4d}
              +\frac{(t+2/d)b^3}{24d}\right)
 \frac{1+e^{-z}}2,\qquad
 z=b-m\big(-\log(1-b/d)-b/d\big).
$$
Here $0<b\le2/(1+t)$ and $b/d\le1/2$, so the logarithm series gives
$$
        0\le b-\frac{t b^2}{4(1-2/d)}\le z\le b .
$$
Use $\log(1+y)\le y$ and
$\log((1+e^{-z})/2)=-z/2+\log\cosh(z/2)\le-z/2+z^2/8$
by integrating $\tanh x\le x$ for $x\ge0$. Since $b\le2$, the log
of the product is at most
$$
 -\frac{Ab}2+
 \frac{b^2}8\left(1+\frac{t}{1-2/d}+\frac{2(t+2)}{3d}\right)
 =-\frac{A^2}{2C}.
$$
This proves (16). It gives a loss for any positive captured fraction,
including fractions too small to imply the sharp Gaussian comparison.

## Replay

The arguments above are analytic. From the repository root run
`python3 -IB -O research/conjecture-K/code/rigidity-codex-4db8/check.py`
with the Python standard library for independent arithmetic checks.
These cover finite instances of the polynomial identities in §4, the
coefficients of the first Hermite expansions, and the constants in
§§4 and 6–8. The checks use exact rational numbers. The proofs of
the identities at arbitrary orders and all limits are above.
