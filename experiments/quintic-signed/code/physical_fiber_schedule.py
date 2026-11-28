"""Certify the joint (amplitude, remote scale) polynomial on each actual response tile.

Agent-ID: codex-a7c4
"""
from fractions import Fraction as Q
from functools import cache
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from central_shape_rice import CHOICES,setup,bank,coeffs,checked,first,segment,PI_HI
from fiber_tickets import bank as ticket_bank, both as paired_lines
from central_shape_rice import LAMBDAS,sqrt_up
from sixth_angular_profile import ALPHA,BETA,NU,PI_LO,MU_UP,price as signed_price
from tilted_signed_schedule import envelope,quadratic_maximum,high


@cache
def planes():
    universal={lam:sqrt_up(PI_HI*(1+lam*lam)/4) for lam in LAMBDAS if 6*lam*lam<=1}
    universal[Q(0)]=sqrt_up(PI_HI/4)
    result={}
    for lo,hi,_,bounds in setup()[3]:
        shell=universal.copy()
        for lam,u in bounds:shell[lam]=min(u,shell.get(lam,u))
        result[lo,hi]=tuple(shell.items())
    return result


def maximum(a,b,c,d,k):
    x=max(a,min(b,d/(2*k)))
    return c+(d-k*x)*x

def add(p,q):
    return tuple((p[i] if i<len(p) else 0)+(q[i] if i<len(q) else 0) for i in range(max(len(p),len(q))))


def scale(s,p):return tuple(s*a for a in p)


def sub(p,q):return add(p,scale(-1,q))


def mul(p,q):
    s=[Q(0)]*(len(p)+len(q)-1)
    for i,a in enumerate(p):
        for j,b in enumerate(q):s[i+j]+=a*b
    return tuple(s)


def line(a,b):return (a,b-a)


def value(p,x):
    out=0
    for t in reversed(p):out=out*x+t
    return out


def positive(p,l,h):
    """Nonnegative cubic (or lower) on a closed interval, using its Bernstein coefficients."""
    checked(len(p)<=4,'Bernstein basis degree')
    a,b=value(p,l),value(p,h)
    if min(a,b)<0:return False
    g=tuple(i*v for i,v in enumerate(p) if i)
    return min(3*a+(h-l)*value(g,l),3*b-(h-l)*value(g,h))>=0


def margin(u,k,m,c):return add(sub(c,mul(m,u)),mul(k,mul(u,u)))


def branch(l,h,slo,sup,k,m,c,depth):
    vertex=sub(scale(4,mul(k,c)),mul(m,m))
    if positive(vertex,l,h):return True
    low=(slo,)
    if positive(sub(scale(2,mul(k,low)),m),l,h) and positive(margin(low,k,m,c),l,h):return True
    if positive(sub(m,scale(2,mul(k,sup))),l,h) and positive(margin(sup,k,m,c),l,h):return True
    mid=(l+h)/2
    x=max(slo,min(value(sup,mid),value(m,mid)/(2*value(k,mid))))
    if value(c,mid)-value(m,mid)*x+value(k,mid)*x*x<0:return False
    if depth==0:return False
    return branch(l,mid,slo,sup,k,m,c,depth-1) and branch(mid,h,slo,sup,k,m,c,depth-1)


def fiber(slo,shi,st,sd,k,m,c):
    """slo≤σ≤min(shi,st−sd*x), with x in [0,1] and sd>0."""
    if st<slo:return True
    top=min(Q(1),(st-slo)/sd)
    cross=max(Q(0),min(top,(st-shi)/sd))
    return (branch(Q(0),cross,slo,(shi,),k,m,c,30) if st>=shi else True) and (branch(cross,top,slo,(st,-sd),k,m,c,30) if cross<top or st<shi else True)


def scales(w,d,l):
    if not d:return first.physical_scales(w),0
    s=d/(2*BETA);lam=Q(4,5) if l<Q('.83') else Q(1,2)
    c=1+1/(1+lam);j=(1-lam)*c
    p=j/(Q(51,64)+j)*3*PI_LO/256;v=2*c*MU_UP
    if Q('.825')<=l<=Q('.846'):
        from positive_visible_deficit import physical_plane
        h,cost=physical_plane()
        from orthogonal_visible import angular_planes
        h,z=max(((h,-cost),*angular_planes()),key=lambda v:v[0]+v[1]*(MU_UP-l))
        cost=-z
        return (ALPHA*(1-w-s),w+s*ALPHA,(1-w)*NU-d*h+d*cost*MU_UP), -d*cost
    return (ALPHA*(1-w-s),w+s*ALPHA,(1-w)*NU-d*p+d*v*MU_UP-d/2*(PI_LO/32-MU_UP**2)), -d*(v+MU_UP/2)


@cache
def cell(n,j):
    s,_,delta,_=setup();choices=CHOICES[n-18];lo,hi=s.cells[n][:2];w,z=[Q(i,10000) for i in choices[j]]
    l,h=lo+(hi-lo)*j/len(choices),lo+(hi-lo)*(j+1)/len(choices);kw,bw=coeffs(w);kz,bz=coeffs(z)
    base=segment(s,n,l,h,8,9,w,z,bw,bz)
    result=[]
    from fiber_atlas import apply
    from mean_rice_support import support_rows
    for sl,sh,*tile in bank(l,True,include_shape=True):
        ticket=ticket_bank().get(((sl,sh),tuple(tile[2:])))
        # Each λ is a valid global support on this one shape. Choose any λ that
        # gives a tight right endpoint, retaining its full slope across amplitudes.
        options=list(planes()[sl,sh])+[(lam,U) for lam,s0,s1,U in support_rows() if s0<=sl<=sh<=s1]
        lam,u=min(((r/delta,v) for r,v in options if r>0),key=lambda t:(t[1]-h)/t[0])
        st,sd=(u-l)/lam,(h-l)/lam
        for a,b in (pair for left,right in paired_lines(tile,ticket,w,z) for pair in apply(n,j,(sl,sh),w,z,left,right,tile)):
            checked(a[:2]==b[:2] and a[0]<=a[1] and min(kw,kz,sd)>0,'invalid physical tile')
            L,H=maximum(*a,kw),maximum(*b,kz)
            result.append((a,b,st,sd,(sl,sh),L,H))
    return base,kw,kz,result


def certify(w,d,cap,*,failures=5):
    bad=[];count=0;tested=0
    for n,choices in enumerate(CHOICES,18):
        for j in range(len(choices)):
            p,kw,kz,tiles=cell(n,j);s,tilt=scales(w,d,p.low);a,b,c=p.transformed(s)
            base=(c+tilt*p.low,b+tilt*(p.high-p.low),a);k=scale(s[0],line(kw,kz));checked(s[0]>0,'nonpositive hat term')
            for left,right,st,sd,_shape,L,H in tiles:
                count+=1
                crude=add(base,scale(s[0],line(L,H)))
                if quadratic_maximum(tuple(reversed(crude)),Q(0),Q(1),True)[0]<=cap:continue
                tested+=1
                margin0=sub((cap,),add(base,scale(s[0],line(left[2],right[2]))));m=scale(s[0],line(left[3],right[3]))
                if not fiber(*left[:2],st,sd,k,m,margin0):
                    bad.append((n,j,*(float(x) for x in left[:2])))
                    if len(bad)>=failures:return False,bad,count,tested
    return not bad,bad,count,tested


def raw_coefficients(p,w,d):
    s,tilt=scales(w,d,p.low);a,b,c=p.transformed(s)
    return s[0],(c+tilt*p.low,b+tilt*(p.high-p.low),a)


@cache
def difficult(wlo,whi,d,price_floor):
    """Eliminate uniform low-cost cells on an interval of first-chaos weights."""
    remaining=[];nn=0
    for n,choices in enumerate(CHOICES,18):
        for j in range(len(choices)):
            p,kw,kz,tiles=cell(n,j)
            ends=[raw_coefficients(p,W,d) for W in (wlo,whi)]
            for tile in tiles:
                *_,L,H=tile;nn+=1
                for a,base in ends:
                    checked(a>0,'nonpositive hat multiplier')
                    crude=add(base,scale(a,line(L,H)))
                    if quadratic_maximum(tuple(reversed(crude)),Q(0),Q(1),True)[0]>price_floor:
                        remaining.append((n,j,p,kw,kz,tile));break
    return nn,remaining


@cache
def difficult_debit_rectangle(wlo,whi,dmax,price_floor):
    # On each fixed response row all original majorants are affine in (w,d).
    n0,l=difficult(wlo,whi,Q(0),price_floor);n1,h=difficult(wlo,whi,dmax,price_floor)
    checked(n0==n1,"different shape/scale rectangle at debit endpoints")
    return n0,list(dict.fromkeys(l+h))


def reduced(w,d,cap,wlo=Q('.000022'),whi=Q('.000025'),floor=Q('.7132499'),*,identity=False,reverse=False,direct_target=False,exact_direct=False,max_debit=None):
    checked(wlo<=w<=whi and floor<=cap,'unvalidated cutoff')
    if max_debit is not None:
        checked(0<=d<=max_debit,"debit outside uniform rectangle")
        nn,rows=difficult_debit_rectangle(wlo,whi,max_debit,floor)
    else:nn,rows=difficult(wlo,whi,d,floor)
    for n,j,p,kw,kz,tile in rows:
        left,right,st,sd,shape,L,H=tile;a,base=raw_coefficients(p,w,d)
        crude=add(base,scale(a,line(L,H)))
        if quadratic_maximum(tuple(reversed(crude)),Q(0),Q(1),True)[0]<=cap:continue
        margin0=sub((cap,),add(base,scale(a,line(left[2],right[2]))));m=scale(a,line(left[3],right[3]));k=scale(a,line(kw,kz))
        if fiber(*left[:2],st,sd,k,m,margin0):continue
        if identity:
            from identity_fiber import multi_fiber, planes as identity_planes, LIMIT
            target=(cap-w*p.high**2-d)/(1-w) if direct_target else LIMIT
            checked(0<=d and w<1 and target>=LIMIT, 'insufficient direct reserve')
            planes=[(st,-sd),*identity_planes(p.low,p.high,*left[:2],*shape,target)]
            if exact_direct:
                from identity_fiber import direct_planes
                planes+=direct_planes(w,d,cap,p.low,p.high,*left[:2],*shape)
            if multi_fiber(*left[:2],planes,k,m,margin0):continue
            if reverse and d:
                from identity_fiber import reverse_test
                if reverse_test(w,d,cap,p,left,right,kw,kz,shape,planes):continue
            from fiber_rice_atlas import closes
            if closes(n,j,p,w,d,cap,left,right,shape,kw,kz,planes):continue
        return False,(n,j,str(shape),str(left[0]),str(left[1])),nn,len(rows)
    return True,None,nn,len(rows)
