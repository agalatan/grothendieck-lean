"""Rational checks for ANGLE_RANGES.md. Agent-ID: codex-4db8, #1162.

Run python3 -IB -O research/conjecture-K/code/projection-codex-4db8/ranges.py.
Only the standard library is needed.
"""
from fractions import Fraction as Q
from math import factorial


def check(ok, label):
    if not ok:
        raise ArithmeticError(label)


def atan_inv(q, n):
    return sum(Q((-1)**i, (2*i+1)*q**(2*i+1)) for i in range(n))


def exp_lo(x):
    check(x > 0, "positive exponential argument")
    return sum(x**i/factorial(i) for i in range(15))


# Alternating bounds in Machin's identity.
lo = 16*atan_inv(5, 10) - 4*atan_inv(239, 5)
hi = 16*atan_inv(5, 11) - 4*atan_inv(239, 4)
g = Q(".04438")
delta = Q(".087")
cost = Q(".241565")
check(3 < lo < hi < 4 and lo*exp_lo(cost) > 4, "log(4/pi)")
check((12-hi**2)/48 > g and 2*g > delta*(1+g/5)**2, "curvature")
check(8 < lo**2*Q(".900317")**2, "uniform comparison")
check(1+1/exp_lo(1/Q("1.7834")) < lo/2, "limiting subspace range")
check(1/(2*cost) > Q("2.0698"), "limiting harmonic range")

for d, h in [(5, ".281"), (7, ".268"), (10, ".259"), (15, ".253"),
             (20, ".25"), (30, ".247"), (50, ".245"), (100, ".244"),
             (500, ".242"), (2500, ".24165")]:
    check(Q(h)*(1-Q(1, d))+delta/d > cost, ("tilt", d))
print("PASS tilt costs")

check(1/(2*Q("2.27")**2) > delta, "harmonic monotonicity")
for d, t in [(5, "2"), (6, "2.01"), (7, "2.02"), (8, "2.03"),
             (10, "2.039"), (15, "2.05"), (30, "2.06"), (50, "2.064"),
             (100, "2.067"), (500, "2.069"), (1000, "2.0695")]:
    check(Q("1.94") <= Q(t) <= Q("2.07") and d >= 5, "padding")
    check(1/(2*(Q(t)+Q(1, d)))+delta/(d+1) > cost, ("harmonic", d))
print("PASS harmonic dimensions")


def row(d, t, energy):
    s = Q(t)-Q(1, d*d)
    b = 1/(3*s*s)+1/(2*s)-delta
    check(s > 0 and b > 0 and 0 <= Q(energy) <= 1, "row domain")
    u = 1/(Q(t)+Q(4, 3*d))
    ratio = (1+(1-Q(energy))/s+b/d)*(1+1/exp_lo(u))*2/lo
    check(ratio < 1, (d, t, energy, ratio))


for d, t in [(20, "1.55"), (25, "1.60"), (30, "1.63"), (40, "1.67"),
             (50, "1.69"), (100, "1.74"), (200, "1.76"),
             (500, "1.774"), (2500, "1.781"), (15000, "1.783")]:
    row(d, t, "1")
print("PASS unrestricted coefficients and dimensions in the table")
for d, t, energy, slope in [
        (20, "1", ".864", "1.34"), (50, "1", ".843", "1.41"),
        (200, "1", ".832", "1.45"), (1000, "1", ".829", "1.46"),
        (30, "1.2", ".899", "1.28"), (100, "1.2", ".882", "1.33"),
        (500, "1.2", ".876", "1.35"), (30, "1.5", ".967", "1.16"),
        (100, "1.5", ".949", "1.20"), (500, "1.5", ".943", "1.22")]:
    t, energy, b = map(Q, (t, energy, slope))
    z = b-t*b*b/4-t*b**3/(6*(d-b))
    u = 1+b*(1-energy)/2
    v = b*energy/4+t*b**3/24+b**3/(12*d)
    check(0 < b < d and v > delta*u and 0 < energy <= 1, "subspace monotonicity")
    value = (u+(v-delta*u)/d)*(1+1/exp_lo(z))
    check(value < lo/2, ("subspace", d, t, energy))
print("PASS subspace thresholds")
