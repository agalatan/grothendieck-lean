"""Retain each of the four validated prices at the endpoints of its own rectangular tile."""
from fractions import Fraction as Q
from functools import cache
from pathlib import Path
import json
from central_shape_rice import checked
from pool_atlas import tile as checked_tile,load_bases

@cache
def prices():
    basis=load_bases();out={}
    for r in json.loads(Path(__file__).with_name('fiber_tiles.json').read_text()):
        shape=tuple(map(Q,r['shape']));share=tuple(map(Q,r['row09_share']));lo,hi=map(Q,r['scaled_sigma'])
        key=(r['source_cell'],r['piece_index'],shape,share,lo,hi)
        checked(key not in out,'duplicate raw tile')
        out[key]=checked_tile(r,basis)
    return out


def basic(n,j,shape,w,z,left,right,raw):
    a,b=left[:2];key=(n,j,shape,(w,z),a,b)
    ds=prices().get(key)
    # These candidate polynomial sources prove an upper bound at every
    # law shape; their original training shapes select only the source.
    # Both actual shape endpoints are priced with the SAME chosen source.
    if ds is not None and shape in ((Q('.5'),Q('.75')),(Q('.75'),Q('1.2'))) and Q('.212')<=a<=b<=Q('.223'):
        from seam_cover import probe
        cross=tuple(probe(shape,shape,(w,z),(a,b)))
        ds=tuple(max(g,h) for g,h in zip(ds or (Q(0),)*4,cross,strict=True))
    if ds is not None:
        for option in joint_source_discounts(n,j,shape,(w,z),(a,b)):
            ds=tuple(max(g,h) for g,h in zip(ds,option,strict=True))
    if ds is None:
        yield left,right
        return
    q=[]
    for sh,g,h,orig in [(w,ds[0],ds[1],left),(z,ds[2],ds[3],right)]:
        c=(1-sh)*raw[2]+sh*raw[4];m=(1-sh)*raw[3]+sh*raw[5]
        if a==b:
            q.append((c-g,m));continue
        slope=(h-g)/(b-a);q.append((c-g+a*slope,m-slope))
    cuts={a,b}
    for old,new in zip([left,right],q):
        c,m=old[2:];v,k=new
        if m!=k:
            x=(v-c)/(m-k)
            if a<x<b:cuts.add(x)
    cuts=sorted(cuts)
    for l,h in zip(cuts,cuts[1:]) if a<b else [(a,b)]:
        yield tuple((l,h,*min([old[2:],new],key=lambda p:2*p[0]+p[1]*(l+h))) for old,new in zip([left,right],q))


@cache
def source_records():
    rows=json.loads(Path(__file__).with_name("fiber_tiles.json").read_text())
    tickets=json.loads(Path(__file__).with_name("source-ticket.json").read_text())
    cont=json.loads(Path(__file__).with_name("90-continuous.json").read_text())
    out={}
    for r,choice,extra in zip(rows,tickets["vertices"],cont,strict=True):
        key=r["source_cell"],r["piece_index"],tuple(map(Q,r["shape"])),tuple(map(Q,r["row09_share"])),tuple(map(Q,r["scaled_sigma"]))
        out[key]=(r,tuple((tickets["shapes"][a],tickets["shapes"][b]) for a,b in choice),tuple(Q(g,10**12) for g in extra))
    return out

@cache
def joint_source_discounts(n,j,shape,wr,sr):
    key=(n,j,shape,wr,sr)
    if key not in source_records():return ()
    from shape_atlas import price_tile
    r,choices,continuous=source_records()[key]
    return (tuple(price_tile(r,choices,load_bases())),continuous)

@cache
def extended():
    from os import environ
    name=environ.get('GROTHE_DILATION_BANK','plain')
    if name not in ('plain','anti'):raise ValueError('unregistered dilation family')
    out={}
    for records,tag in [('fiber_tiles.json','90'),('extended_fiber_tiles.json','261')]:
        ids=json.loads(Path(__file__).with_name(records).read_text())
        source='anti' if name=='anti' else 'continuous'
        vals=json.loads(Path(__file__).with_name(tag+'-new-'+source+'.json').read_text())
        for r,pr in zip(ids,vals,strict=True):
            key=(r['source_cell'],r['piece_index'],tuple(map(Q,r['shape'])),tuple(map(Q,r['row09_share'])))
            limits=tuple(map(Q,r['scaled_sigma']));out.setdefault(key,[]).append((limits,tuple(Q(v,10**12) for v in pr)))
    return out

def apply(n,j,shape,w,z,left,right,raw):
    opts=extended().get((n,j,shape,(w,z)),())
    for a,b in basic(n,j,shape,w,z,left,right,raw):
        if not opts:
            yield a,b
            continue
        low,high=a[:2];cuts={low,high};eligible=[]
        for (l,h),ds in opts:
            if high<l or h<low:continue
            if low<l<high:cuts.add(l)
            if low<h<high:cuts.add(h)
            qs=[]
            for sh,da,db in [(w,*ds[:2]),(z,*ds[2:])]:
                c=(1-sh)*raw[2]+sh*raw[4];m=(1-sh)*raw[3]+sh*raw[5]
                if l==h:qs.append((c-da,m))
                else:
                    v=(db-da)/(h-l);qs.append((c-da+l*v,m-v))
            eligible.append((l,h,qs))
        cuts=sorted(cuts)
        for l,h in zip(cuts,cuts[1:]) if low<high else [(low,high)]:
            pl=[[a[2:]],[b[2:]]]
            for u,v,q in eligible:
                if u<=l<=h<=v:
                    for o,line in zip(pl,q):o.append(line)
            cross={l,h}
            from itertools import combinations
            for ss in pl:
                for (c,m),(v,k) in combinations(ss,2):
                    if m!=k:
                        x=(v-c)/(m-k)
                        if l<x<h:cross.add(x)
            cross=sorted(cross)
            for x,y in zip(cross,cross[1:]) if l<h else [(l,h)]:
                yield tuple((x,y,*min(env,key=lambda pair:2*pair[0]+pair[1]*(x+y))) for env in pl)
