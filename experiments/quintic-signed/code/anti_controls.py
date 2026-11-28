"""Normalizations and centering controls for positive scaling; rational values only."""
from fractions import Fraction as Q
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
import anti_dilation as anti

p = anti.p


def test():
    count = 0
    positive_drift = 0
    for row in (8, 9):
        for j, n in enumerate(p.bank(row, False)["bank"]):
            s0 = Q(n["sigma"])
            for shape in (Q(0), Q(3,25), Q(6,5)):
                ref = ("base", {"kind":"anti", "idx":j})
                off, coeff, mass = p.summary(row, s0, None, ref, shape)
                value, obj = anti.anti_raw(row, j, s0, shape)
                p.checked(value == off, "unit dilation changed constant")
                p.checked(obj == (*coeff, mass*p.sparse.sqrt_upper(shape)), "unit dilation changed common costs")
                count += 1
            # Synthetic centered costs at v=(7/6)^2; this tests the four means
            # independently of the production expression for the drift.
            v = Q(49,36)
            means = (1,1,3,2)
            prices = [Q(n["mu"+str(k)], 2**50) for k in range(1,5)]
            direct = sum(mu*((v*(c-Q(1,3))-c)**2 + (v*(c+Q(1,3))-c)**2)/2
                         for mu,c in zip(prices,means,strict=True))
            undilated = sum(prices)*Q(1,9)
            change = direct-v**2*undilated
            sum_drift = (v-1)**2*sum(mu*c*c for mu,c in zip(prices,means,strict=True))
            p.checked(change == sum_drift,"incorrect centering of the scaled squares")
            off, _ = anti.anti_raw(row, j, s0*Q(7,6), Q(0))
            lam = [Q(n[k],2**62) for k in ("lam0","lam1","lam2")]
            mass = sum(Q(n[k],2**62) for k in ("l3s","l3a","l3b"))
            core = lam[0]+v*lam[1]+v**2*lam[2]*2+v**3*mass*6
            p.checked(off == core + change,"scaled node lost a centering cost")
            if change > 0:
                p.checked(off > core,"missing centering drift was accepted")
                positive_drift += 1
    p.checked(positive_drift > 0,"vacuous negative control")
    print(count, "unit-scale identities;", positive_drift, "nonzero-cost omission controls")

if __name__ == "__main__":
    test()
