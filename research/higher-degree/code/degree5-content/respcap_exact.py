# Degree-5 response-energy caps for the capped game (analogue of ledger 2.12a/2.12b), exact rational arithmetic.  C.
#   Inputs (inherited, certified in the cubic record: A15R FOUNDATIONS.md section 2, foundations_exact.py):
#     rho(u) = E|Z + sqrt(u)| <= A + B u  for all u >= 0,  A = 886762780/10^9,  B = 432306903/10^9.
#   For an actual response with P10 h = t Z (t >= 0), G3 = e1 P21 k, remote part q, u = ||q||^2  (P, section 1 of the note):
#     remote cap      u <= 4 e1^2 B (A - t)
#     total cap       ||G3||^2 <= e1^2 [ (3/2)(pi/4 - t^2) + B (A - t) ]          (pi < 355/113 used)
#   Both decrease in t, so a row active on [t_lo, t_hi] uses t_lo.  Each t_lo below is the stage-2 endpoint rounded DOWN
#   by 10^-4 more (safe: the caps decrease in t).
from fractions import Fraction as F

A = F(886762780, 10 ** 9); B = F(432306903, 10 ** 9); E1 = F(39, 50); PI_UP = F(355, 113)
ROWS = [  # (row t, stage-2 active interval lower end, sigma*^2 of the row (N, for comparison only))
    ('0.800', '0.7850', 0.08786), ('0.810', '0.7988', 0.07813), ('0.820', '0.8117', 0.06826), ('0.830', '0.8247', 0.05825),
    ('0.840', '0.8348', 0.04815), ('0.845', '0.8424', 0.04305), ('0.850', '0.8476', 0.03794), ('0.855', '0.8523', 0.03280),
    ('0.860', '0.8574', 0.02760), ('0.865', '0.8625', 0.02240), ('0.870', '0.8675', 0.01717), ('0.875', '0.8725', 0.01191),
    ('0.880', '0.8777', 0.00662), ('0.886', '0.8826', 0.00149)]

def up(x, d=6):
    """smallest decimal with d digits that is > x (strict upper bound), as a string."""
    n = (x * 10 ** d).__ceil__()
    if F(n, 10 ** d) == x: n += 1
    return '%d.%0*d' % (n // 10 ** d, d, n % 10 ** d)

if __name__ == '__main__':
    print('| row t | t_lo used | remote cap u < | total cubic energy < | sigma*^2 (N) | cap / sigma*^2 |')
    for t, tlo, s2 in ROWS:
        tl = F(tlo) - F(1, 10 ** 4)
        rem = 4 * E1 ** 2 * B * (A - tl)
        tot = E1 ** 2 * (F(3, 2) * (PI_UP / 4 - tl * tl) + B * (A - tl))
        assert rem > 0 and tot > rem
        print('| %s | %s | %s | %s | %.5f | %.3f |' % (t, str(float(tl)), up(rem), up(tot), s2, float(rem) / s2))
