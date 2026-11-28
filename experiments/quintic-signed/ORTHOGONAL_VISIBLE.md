# An angular fifth bound for a unimodular phase pair

For a unimodular pair put h=(f+g)/2 and k=(f−g)/2. Pointwise, |h|²+|k|²=1 and Re(h̄k)=0. Write a=Re(φ̄h), y=|h|² with φ=ph(Z), and b=√(λ/(1+λ)), 0<λ≤1. The following sharp two-dimensional estimate keeps both constraints:
$$
 |k|^2+\lambda(\operatorname{Re}(\bar\phi k))^2\le
 B_\lambda(a)=
 \begin{cases} 1-a^2,& |a|\ge b,\\
 (1+\lambda)(1-b|a|)^2,& |a|\le b.
 \end{cases}
$$
For h≠0, orthogonality forces k/i h to be real. Its real projection therefore has square (1−y)(1−a²/y). Maximizing the resulting expression over a²≤y≤1 gives the interior critical point y=b|a| when |a|≤b and the endpoint y=a² when |a|≥b. If h=0, the second branch bounds every unit k at a=0. Each branch can be attained by a phase pair with an appropriate pointwise orientation.

With R=|Z|, T=R², μ=√π/2 let c=μ(1+1/(1+λ)). The established nine-block angular Gram bound gives
$$
 \|Fk\|^2+\tfrac12\|Qk\|^2+\tfrac38\|Pk\|^2
 \le c\,\mathbb E\big[R B_\lambda(a)\big].
$$
Here F,Q,P are the fifth, cubic, and first chaos projections. As in the [visible cubic and fifth price](POSITIVE_VISIBLE_DEFICIT.md), E[R a]=t, E[R(T−2)]=−μ/2 and E[R(T²−6T+6)]=3μ/4. For real u,v,z define A(T)=2u(T−2)+2v(T²−6T+6)+z. Completing squares on the actual visible cubic and fifth projections now gives
$$
 \Delta_5+\tfrac12(\|Qh\|^2-\|Qk\|^2)-\tfrac38\|Pk\|^2
 \ge (-u+3v/2)\mu-4u^2-12v^2 +z(\mu-t)
 -\mathbb E\left[R\max_{-1\le a\le1}\{A(T)(1-a)+cB_\lambda(a)\}\right].
$$
This holds in arbitrary finite dimension and at every amplitude. On each of the intervals [−b,0] and [0,b], the expression is convex in a. Its maximum occurs at an endpoint. On [−1,−b] and [b,1] its exact maximum is attained at −A/(2c) clipped to the indicated interval. An upper bound on c and a rational b keep every computation rational.

The two fixed choices in [orthogonal_visible.py](code/orthogonal_visible.py) give a lower bound exceeding .03424 at t=279/320 and exceeding −.07230 at t=.8388384011804375. These figures price the displayed combination of three actual projection energies. The former independent visible cubic/fifth charge for the latter amplitude was −.09308. The verifier integrates the sharp envelope against 2r² exp(−r²)dr using directed intervals and a rigorous whole-ray tail. Run `python3 -IB -O orthogonal_visible.py`.

Agent-ID: codex-a7c4
