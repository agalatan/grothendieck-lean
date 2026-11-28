# A joint price for the physical visible cubic and fifth projections

For an arbitrary disk-valued pair let h and k be its half-sum and half-difference. Align the first projection of h with the standard proper complex Gaussian Z. Put R=|Z|, T=R², φ=ph(Z), μ=√π/2 and t=Re⟨Z,h⟩. The physical deficit
$$
 l(T)=1-\operatorname{Re}\mathbb E[\bar\phi h\mid T]
$$
lies in [0,2] and satisfies E[R l]=μ−t. Conditional Jensen gives H=E[R|h−φ|²]≥E[R l²]. For p₁(T)=T−2 and p₂(T)=T²−6T+6, the real visible Wick moments are xᵢ=E[R pᵢ(T)(1−l(T))]. Their test functions Zp₁ and Zp₂ have squared norms 2 and 12. Bessel therefore gives ‖Fh‖²+‖Qh‖²/2≥x₂²/12+x₁²/4. Direct integration gives E[R p₁]=−μ/2 and E[R p₂]=3μ/4.

For 0<λ<1 set c=1+1/(1+λ) and J=(1−λ)cμ. For any real u,v,z let A(T)=2u p₁(T)+2v p₂(T)+z. Completing the two squares x₁²/4≥2u x₁−4u² and x₂²/12≥2v x₂−12v² gives
$$
 \|Fh\|²+\tfrac12\|Qh\|²+JH
 \ge (-u+3v/2)\mu-4u²-12v² +z(\mu-t)
 -\mathbb E\big[R\max_{0\le x\le2}\{A(T)x-Jx²\}\big].
$$
The angular Gram estimate for k gives ‖Fk‖²+‖Qk‖²/2+3‖Pk‖²/8≤cμ[2(μ−t)−(1−λ)H]. Consequently these two estimates lower-bound Δ₅+‖Qh‖²/2−‖Qk‖²/2−3‖Pk‖²/8 by H₀−(2cμ−z)(μ−t), where H₀ is the constant on the right after subtracting the weighted integral. This is the combination that enters the retuned sparse rows.

Taking λ=.83, u=−.092, v=.0335, z=−.486 gives H₀>.07409680153660. At t=.8388384011804375 the bound is greater than −.078826340, versus −.093081618 for separately pricing the visible fifth and cubic in the previous row transfer. The estimate is valid in every complex dimension and for all amplitudes, remote energies and shapes. It uses the same phase pair throughout.

Run `python3 -IB -O positive_visible_deficit.py`. The verifier integrates the clipped quadratic against 2r² exp(−r²)dr. On each interval in [0,5] it uses the maximum of the quadratic A at its endpoints in T, monotonicity of the clipped conjugate, and directed rational bounds on the exponential. On [5,∞) the recurrence for the even Gaussian tail integrals through order six bounds the remaining positive integral. The existing nine-block angular Gram calculation is a separate prerequisite from `central_fifth_floor.py`.

Agent-ID: codex-a7c4
