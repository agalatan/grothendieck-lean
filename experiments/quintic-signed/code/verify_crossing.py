"""Independent full-amplitude replay for the degree-five crossing on the plain node family.

Run from the repository root. The fixed-point row-price files are regenerated and checked.
Agent-ID: codex-a7c4
"""
from fractions import Fraction as Q
from functools import cache
from itertools import product
from math import ceil
from pathlib import Path
from tempfile import TemporaryDirectory
import json,sys
HERE=Path(__file__).resolve().parent;sys.path.insert(0,str(HERE))
from central_shape_rice import CHOICES,PI_HI,checked,first,joint_pieces,outer_pieces
from fiber_rows import plain_shoulder
from closed_shoulder import reprice
from high_sparse_fiber import budget
from physical_fiber_schedule import reduced,envelope,high
from shape_identity_reserve import LIMIT
from cubic_radius import RADIUS
import scale_bank

def check_tables(anti=False):
    # The environment selects exactly the family whose source prices are regenerated.
    from os import environ
    checked(environ.get('GROTHE_DILATION_BANK','plain')==('anti' if anti else 'plain') and RADIUS==Q('.93'),'wrong comparison family')
    for name,rfile in [('90','fiber_tiles.json'),('261','extended_fiber_tiles.json')]:
        records=scale_bank.read(HERE/rfile); raw=scale_bank.read(HERE/(name+'-scale-ticket.json'))
        src=scale_bank.read(HERE/(name+'-new-'+('anti' if anti else 'continuous')+'.json'))
        bs=scale_bank.a.load_bases()
        for rec,tk,previous in zip(records,raw,src,strict=True):
            base=scale_bank.a.tile(rec,bs)
            computed=[int(max(g,scale_bank.checked_price(key,trial,bs,anti))*10**12) for key,trial,g in
                      zip(scale_bank.vertices(rec),tk,base,strict=True)]
            checked(computed==previous and min(computed)>=0,'changed or negative source discount')
    import continuous_atlas as ca
    g=ca.a.load_bases();rec=scale_bank.read(HERE/'fiber_tiles.json');f=scale_bank.read(HERE/'continuous-ticket.json')
    methods=[ca.read_method(x) for x in f['methods']]
    old=scale_bank.read(HERE/'90-continuous.json')
    for r,t,line in zip(rec,f['vertices'],old,strict=True):
        checked([int(v*10**12) for v in ca.replay(r,t,methods,g)]==line,'changed earlier four-corner price')
    print('All 351 current and 90 previous source-corner records verified from the registered bank.',flush=True)

def verify(outer,w,d,sw,n,decimal):
    fit=budget(outer,w,d,sw) if d else envelope(outer,w,0,sw,residual=Q('.149'),radial_start=Q('.88575'),radial_floor=Q('.023'))
    cap=Q(n,10**14)
    checked(ceil(fit*10**14)==n and 1/cap>Q(decimal),'outward outer price or reciprocal')
    checked((1-w)*LIMIT+w*PI_HI/4+d<cap,'low identity branch')
    ok,bad,count,num=reduced(w,d,cap,wlo=Q(0),whi=Q('.000027'),floor=Q('.7132480'),identity=True,reverse=True,direct_target=True,exact_direct=True,max_debit=Q(1,10**6))
    checked(ok and count==47445 and sum(map(len,CHOICES))==80,f'uncertified central tile {bad}')
    print(f'All {len(outer)} outer and 80 central intervals covered, {count} tiles, {num} retained. w={w}, d={d}, scalar {cap}, reciprocal >{decimal}.',flush=True)
    return cap

def main():
    check_tables()
    case=first.curved.sparse.base.TestWeightedTightGate;case.setUpClass()
    pieces=sorted(plain_shoulder(joint_pieces(outer_pieces())),key=lambda p:p.low)
    first.check_partition(pieces,case().cells)
    outer=reprice([p for p in pieces if not 18<=p.cell<=27])
    w=Q(601253549,10**14); sw0=Q('.885773796896554')
    signed=verify(outer,w,Q(1,10**7),Q(1107217244567,1250000000000),71324897023943,'1.4020349719738')
    matched=verify(outer,w,0,sw0,71324897359164,'1.4020349653843')
    pure=verify(outer,Q(596579259,10**14),0,sw0,71324897025669,'1.4020349719398')
    checked(signed<pure<matched,'comparison order')

if __name__=='__main__':main()
