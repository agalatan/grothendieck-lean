"""Witness a lower limit for the zero-fifth price of THIS sparse/Rice schedule.

For every first-chaos weight, both zero-fifth prices at the chosen amplitude
are convex combinations of their values at weight zero and the same t².
Thus switching there, or on either side, cannot lower the scalar cap below
our rational threshold. This is a statement about these certificate prices.
Agent-ID: codex-a7c4
"""
from fractions import Fraction as Q
from tilted_signed_schedule import high,first

TEST=Q('.885773796896554')
FLOOR=Q(71324854461720,10**14)

def replay(pieces):
    touch=[p for p in pieces if p.low<=TEST<=p.high]
    if len(touch)!=1 or touch[0].cell!=33:
        raise ValueError('expected a unique high sparse interval')
    p=touch[0]
    sparse0=p.at(TEST,first.physical_scales(Q(0)))
    rice0=high(0,0,TEST,residual=Q('.149'))
    if not min(sparse0,rice0,TEST**2)>FLOOR:
        raise ValueError('claimed lower limit exceeds a zero-fifth price')
    # Both functions are affine in w by construction; compare at both endpoints.
    if p.at(TEST,first.physical_scales(Q(1)))!=TEST**2 or high(1,0,TEST,residual=Q('.149'))!=TEST**2:
        raise ValueError('unexpected weight-one response')
    return sparse0,rice0,TEST**2
