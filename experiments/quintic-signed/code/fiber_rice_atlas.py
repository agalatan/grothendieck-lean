"""Use a physical Rice price with the same normalized sixth moment as both original rows.

Each sheet fixes the Rice multiplier across the full amplitude and scale rectangle.
Its four raw prices are computed outside the physical t term and combined bilinearly.
Agent-ID: codex-a7c4
"""
from fractions import Fraction as Q
from functools import cache
from itertools import product
from pathlib import Path
import json
from physical_fiber_schedule import CHOICES, add, scale, sub, line, raw_coefficients, checked
from identity_fiber import multi_fiber
from rice_atlas import signed_corner
from pool_atlas import load_bases, costs
from bulk_rice import slope

@cache
def records():
    rows = json.loads(Path(__file__).with_name("fiber_tiles.json").read_text())
    proposals = json.loads(Path(__file__).with_name("90-rice.json").read_text())
    out = {}
    for r, proposal in zip(rows, proposals, strict=True):
        key = r["source_cell"], r["piece_index"], tuple(map(Q, r["shape"]))
        sr = tuple(map(Q,r["scaled_sigma"]))
        tm = tuple(map(Q,r["t_interval"]))
        wr = tuple(map(Q,r["row09_share"]))
        checked(wr==tuple(Q(s,10000) for s in CHOICES[key[0]-18][key[1]]),"wrong original row shares")
        gs = tuple(Q(s) for s,_ in proposal["add"])
        out.setdefault(key,[]).append((sr,tm,wr,slope(sr),gs))
    return out

@cache
def surfaces(shape,sr,t0,t1,wr,lam,gamma):
    bases = load_bases()
    # Each original weighted source price and the signed deduction use the same chords.
    vals=[]
    for w,s in product(wr,sr):
        old=costs(shape,s,w,shape[0])[0]
        v=old-signed_corner(shape,s,w,t0,lam,gamma,bases)
        vals.append(v)
    def boundary(vlo,vhi):
        if sr[0]==sr[1]:
            checked(vlo==vhi,"inconsistent singleton price")
            return (vlo,Q(0))
        m=(vhi-vlo)/(sr[1]-sr[0])
        return vlo-m*sr[0],m
    # The exact global correction over the tile is -gamma*(t-t0). Applying
    # it at the right end and interpolating constants gives precisely this term.
    a,m=boundary(vals[0],vals[1]); b,n=boundary(vals[2],vals[3])
    return (a,m),(b-gamma*(t1-t0),n)

def closes(n,j,p,w,d,cap,left,right,shape,kw,kz,planes):
    a,base=raw_coefficients(p,w,d)
    k=scale(a,line(kw,kz))
    for sr,(t0,t1),wr,lam,gs in records().get((n,j,shape),[]):
        if not sr[0]<=left[0]<=left[1]<=sr[1]:continue
        checked((t0,t1)==(p.low,p.high),"mismatched t interval")
        for gamma in gs:
            (v,m),(y,z)=surfaces(shape,sr,t0,t1,wr,lam,gamma)
            margin=sub((cap,), add(base,scale(a,line(v,y))))
            if multi_fiber(*left[:2],planes,k,scale(a,line(m,z)),margin):
                return True
    return False
