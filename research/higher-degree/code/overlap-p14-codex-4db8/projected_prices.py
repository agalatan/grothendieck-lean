"""Exact radial price bounds for cubic chaos. Agent-ID: codex-4db8 (#1289)."""
from fractions import Fraction as Q
from math import factorial


def exp_negative(a, n=24):
    """Enclose exp(-a) by inverting a positive Taylor series with bounded tail."""
    assert 0 < a < n + 2
    partial = sum(a**j / factorial(j) for j in range(n + 1))
    error = a**(n + 1) / factorial(n + 1) / (1 - a / (n + 2))
    return 1 / (partial + error), 1 / partial


def truncated(a, p, el, eh):
    """Upper bound on the integral of z p(z) exp(-z) from 0 to a."""
    mass = tail = Q(0)
    for k, c in enumerate(p, 1):
        mass += c * factorial(k)
        tail += c * factorial(k) * sum(a**j / factorial(j) for j in range(k + 1))
    return mass - min(el * tail, eh * tail)


def main():
    a, u = Q(423, 125), Q(317, 1000)**2
    el, eh = exp_negative(a)
    assert Q(33911, 10**6) < el <= eh < Q(33912, 10**6)
    polynomials = [(1,), (0, 1), (0, 0, Q(1, 2)), (1, -2, 1),
                   (0, 2, -2, Q(1, 2)), (0, 0, 0, Q(1, 6))]
    m = max(truncated(a, p, el, eh) for p in polynomials)
    assert m < Q(13145, 10000)
    for s, cap in [(Q(48, 100), Q(424, 1000)), (Q(60, 100), Q(369, 1000))]:
        assert (1 + a) * eh + (u / s) * m < cap
        assert (1 + a) * Q(33912, 10**6) + (u / s) * Q(13145, 10000) < cap
        print(f"s={s}, cap < {cap}")


if __name__ == "__main__":
    main()
