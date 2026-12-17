#!/usr/bin/env python3
"""Replay the eleven intervals for the 0.7224 theorem using only Fraction.

Lean checks the same numbers with norm_num and cubic witnesses. This
independent verifier uses interval subdivision for the univariate bounds.
"""
from fractions import Fraction as Q
from verify import (
    A, B2, J, L, P, abs_scale, add, alpha, boost, c, charge, check, fixed,
    gradient, intercept, loss, mul, pad, require, retain, rho, roof, series,
    small_boost, small_gradient, small_loss, target,
)

# p, q in hundredths, H(p), H(q) in ten-thousandths, supporting center in
# thousandths (-1000 = negative-angle line, 0 = nonnegative surplus),
# intercept and slope in hundred-thousandths, tangent in fifths,
# lambda(p), lambda(q), mu(p), mu(q) in hundredths.
ROWS = (
    (-100, 0, 4100, 4100, -1000, 18992, 18992, -3, 180, 380, 240, 400),
    (0, 30, 4450, 4450, 265, 17866, -37303, 0, 280, 280, 290, 290),
    (30, 39, 4450, 4592, 350, 16286, -32205, 3, 354, 320, 373, 339),
    (39, 46, 4592, 4713, 425, 13900, -26074, 3, 320, 306, 339, 315),
    (46, 51, 4713, 4806, 480, 11319, -20382, 3, 306, 295, 315, 299),
    (51, 56, 4806, 4904, 535, 7786, -13434, 3, 295, 284, 299, 286),
    (56, 64, 4904, 5076, 594, 2576, -4222, 3, 286, 269, 286, 269),
    (64, 69, 5076, 5195, 672, -7573, 11760, 3, 269, 255, 269, 262),
    (69, 76, 5195, 5379, 705, -13447, 20286, 3, 255, 238, 262, 245),
    (76, 98, 5379, 6337, 800, -38837, 53859, 3, 238, 179, 245, 220),
    (98, 100, 6337, 6337, 800, -38837, 53859, 3, 179, 175, 220, 220),
)

F = loss*gradient
F_small = small_loss*small_gradient
I = loss*intercept
E = F/2
T = I+F
half = Q(1, 2)

def cap(t, h, shift=0):
    require(0 <= shift <= Q(3, 10) and shift < h)
    if t >= Q(98, 100):
        require(A+shift <= h)
        return
    bracket = add(mul(h, [1, -1-t]), mul(L-shift, [1, -2]))
    check("Endpoint cap", add(mul(P, bracket), mul(-1, [1, -2], B2)),
          Q(0), half, Q(0), quiet=True)

def tangent(r, t):
    return abs_scale*(1+r*(2*t-r)/3 + 4*r**3*(4*t-3*r)/45 + 64*r**5*(6*t-5*r)/1575)

def first(x, y):
    # The first factor and the affine remainder use x. The second uses y.
    z = x.w-(A+x.h)/2
    d = (A*x.u+x.d)/2
    return (2*z-J*I, z*(2*y.u-3)-2*d+J*(x.r-F-I*x.u), d*(3-2*y.u))

class Node:
    def __init__(self, t, h, w, v, r, l, j, low):
        self.t, self.h, self.w, self.v, self.l, self.j = t, h, w, v, l, j
        self.r = boost*tangent(r, t)+2*loss*charge(t)
        self.r_small = small_boost*tangent(r, t)+2*small_loss*charge(t, small_loss)
        self.d = A*A/h
        self.u = (1+t)/2+pad
        self.slope = self.r+E-T*self.u
        self.n = self.r_small+F_small*(1-t)/2-fixed*self.u
        cap(t, h)
        require(0 <= l <= j <= 5)
        cost, rate = ((A+h)/2, (A*self.u+self.d)/2) if low else (h, self.d)
        require(cost+j*T <= w+J*E and rate <= j*self.slope)
        if low:
            require(cost+l*fixed <= w and rate <= l*self.n)
        else:
            require(0 < v <= w)
            cap(t, v, l*fixed)
            for u in (Q(0), half):
                require((roof[0]+roof[1]*u+l*fixed)**2 <= self.factor(u)*v*l)

    def factor(self, u):
        return self.r_small+F_small*(1-(1+self.t)*u)

def verify_refinement():
    require(0 < E < Q(1, 5) and 0 < T and 0 < fixed)
    require(5*max(T, F_small+fixed) <= 1 and 3*J+1 <= 12)
    require(2*A <= 4*c+J/5 and 2*A <= 4*c+Q(12, 8))
    require(12*4000+J <= 60000)
    last = -1
    for p, q, h, k, center, a, b, r, l, ll, j, jj in ROWS:
        p, q, h, k = Q(p, 100), Q(q, 100), Q(h, 10000), Q(k, 10000)
        a, b, r = Q(a, 100000), Q(b, 100000), Q(r, 5)
        require(last == p < q <= 1 and 0 < h <= k)
        require(r in (-Q(3, 5), Q(0), Q(3, 5)))
        if center < 0:
            require(q <= 0 and a == b <= J*retain*(1-alpha))
        else:
            require(p >= 0)
            # Directly check the line against the degree-15 polynomial.
            poly = add(mul(J*retain, series()), [-a, -b])
            check("Angular line", poly, p, q, Q(0), quiet=True)
            if center:
                z = Q(center, 1000)
                for t in (p, q):
                    bound = sum(v*z**i for i, v in enumerate(series()))
                    bound += (t-z)*sum(i*v*z**(i-1) for i, v in enumerate(series()) if i)
                    require(a+b*t <= J*retain*bound)
        low = q <= Q(3, 10)
        w, ww = 4*c+a+b*p, 4*c+a+b*q
        x = Node(p, h, w, min(w, ww), r, Q(l, 100), Q(j, 100), low)
        y = Node(q, k, ww, ww, r, Q(ll, 100), Q(jj, 100), low)
        require((x.j-y.j)*(y.slope-x.slope) >= 0)
        if low:
            require((x.l-y.l)*(y.n-x.n) >= 0)
        else:
            require(x.v <= y.v and x.l >= y.l and x.v*x.l >= y.v*y.l)
            for u in (Q(0), half):
                require(0 <= x.factor(u) <= y.factor(u))
            require(q <= Q(98, 100) or A+x.l*fixed <= x.v)
        for i, k in ((x, x), (x, y), (y, y)):
            a0, a1, a2 = (b+d for b, d in zip(first(i, k), first(k, i)))
            require(a2 > 0 and a1*a1 <= 4*a0*a2)
        last = q
    require(last == 1)
    print(f"PASS  {len(ROWS)} strips, ideal ratio {rho}, finite ratio {target}")

if __name__ == "__main__":
    verify_refinement()
