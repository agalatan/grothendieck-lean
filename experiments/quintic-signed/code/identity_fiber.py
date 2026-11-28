"""Identity-tail support as additional half-planes on each closed physical shape and scale interval."""
from fractions import Fraction as Q
from cubic_radius import RADIUS
from functools import cache
from central_shape_rice import checked,setup,sqrt_up
from shape_identity_reserve import A,ALPHA,BETA,NU,RATE,L,C,LIMIT,EPS,shape_data,cut
from physical_fiber_schedule import value,branch

@cache
def planes(l,h,a,b,sl,sh,target=LIMIT):
    delta=setup()[2];u,ep=shape_data(sl,sh);y,z=a/delta,b/delta
    # sqrt(D) <= (D/v+v)/2 for every positive v; proposals only choose v.
    vals={Q('.0001'),Q('.0002'),Q('.0005'),Q('.001'),Q('.002'),Q('.004'),Q('.007'),Q('.012'),Q('.02')}
    for t in (l,(l+h)/2,h):
        rr=cut(t,sl,sh,z)
        vals.add(sqrt_up(max(Q(0),u-t-L*rr)))
    out=[]
    for v in vals:
        if not v:continue
        g=RATE+A/(2*v)
        st=g-ALPHA*(l+h);sr=g*L-BETA*(y+z)
        checked(st>0 and sr>0,'unexpected slope of same-response payoff')
        c=NU+ep+RATE*C + A*(u/(2*v)+v/2)-ALPHA*l*h-BETA*y*z-target
        out.append((delta*(c-st*l)/sr,-delta*st*(h-l)/sr))
        debit=RATE-BETA*(1+1/EPS)*Q('5.657')
        checked(debit>0,'invalid support-loss debit')
        if A/(2*v)>=debit and st>debit and sr>debit*L:
            st1,sr1=st-debit,sr-debit*L
            out.append((delta*(c-debit*u-st1*l)/sr1,-delta*st1*(h-l)/sr1))
    return tuple(out)


@cache
def polygon_edges(low,high,planes):
    from fiber_rows import upper_lines
    top=Q(1)
    for a,b in planes:
        checked(b<0,'wrong scale orientation')
        top=min(top,(a-low)/(-b))
    if top<0:return ()
    caps=((high,Q(0)),*planes)
    if top==0:return ((Q(0),Q(0),(min(a for a,_ in caps),)),)
    # The negative of the lower envelope is the upper envelope of the negatives.
    edges=[]
    for lo,hi,neg_a,neg_b in upper_lines([(-a,-a-b) for a,b in caps]):
        if lo>=top:break
        edges.append((lo,min(hi,top),(-neg_a,-neg_b)))
    checked(edges and edges[0][0]==0 and edges[-1][1]==top and
            all(a[1]==b[0] for a,b in zip(edges,edges[1:])), 'incomplete clipped polygon')
    return tuple(edges)


def multi_fiber(low,high,planes,k,m,c):
    return all(branch(l,h,low,q,k,m,c,30) for l,h,q in polygon_edges(low,high,tuple(planes)))


@cache
def reverse_support(lo,hi):
    from reverse_fifth_planes import LAM
    from central_shape_rice import PI_HI
    from gaussian_quadrature_rice import MU_UP,polynomial,majorant
    checked(6*LAM**2<=1,'support from buffered Rice')
    u=sqrt_up(PI_HI*(1+LAM**2)/4)
    if hi<=2:
        pol=polynomial(LAM,(lo+hi)/2)
        u=min(u,MU_UP*max(majorant(pol,x) for x in (lo,hi)))
    return u


def reverse_test(w,d,cap,p,left,right,kw,kz,shape,planes):
    from physical_fiber_schedule import line,add,sub,scale,raw_coefficients
    from reverse_fifth_planes import ROWS,LAM
    a,base=raw_coefficients(p,w,0);delta=setup()[2];u=reverse_support(*shape)
    basic=sub((cap,),add(base,scale(a,line(left[2],right[2]))))
    slope=scale(a,line(left[3],right[3]));k=scale(a,line(kw,kz))
    for eta,c,e,f,g in ROWS:
        checked(min(eta,e,g)>0,'unsigned fifth row')
        rate=Q(692821,100000)*(1+1/eta)
        # -d Delta <= d[ c+.93e+f+(2+excess)g+rate(U-t-LAM*tau)].
        intercept=c+RADIUS*e+f+(2+shape[1])*g+rate*(u-p.low)
        margin=sub(basic,(d*intercept,-d*rate*(p.high-p.low)))
        m=sub(slope,(d*rate*LAM/delta,))
        if multi_fiber(*left[:2],planes,k,m,margin):return True
    from reverse_joint_price import prices,shape_price
    for lam,rate,reference,polynomial in prices():
        intercept=shape_price(polynomial,*shape)+rate*(reference-p.low)
        margin=sub(basic,(d*intercept,-d*rate*(p.high-p.low)))
        m=sub(slope,(d*rate*lam/delta,))
        if multi_fiber(*left[:2],planes,k,m,margin):return True
    return False


def direct_planes(w,d,cap,l,h,a,b,lo,hi):
    """Half-planes necessary if the full signed payoff can meet cap on this shape.

    Unlike a constant cutoff on V0, this uses the actual first weight times t² and
    the full fifth-energy floor of the same phase pair when available.
    """
    from reverse_fifth_planes import LAM,ROWS
    delta=setup()[2];u,ep=shape_data(lo,hi);y,z=a/delta,b/delta;u5=reverse_support(lo,hi)
    alpha=(1-w)*ALPHA+w;beta=(1-w)*BETA
    # Each tuple bounds -Delta by e0-et*t-er*tau.
    fifth=[(Q(1),Q(0),Q(0))]
    if d:
        for eta,q0,q1,q2,q4 in ROWS:
            price=Q(692821,100000)*(1+1/eta)
            fifth.append((q0+RADIUS*q1+q2+q4*(2+hi)+price*u5,price,price*LAM))
    vals={Q('.0002'),Q('.0005'),Q('.001'),Q('.002'),Q('.004'),Q('.008'),Q('.016')}
    for t in (l,(l+h)/2,h):
        tau=cut(t,lo,hi,z);vals.add(sqrt_up(max(Q(0),u-t-L*tau)))
    result=[]
    for v in vals:
        if not v:continue
        g=(1-w)*(RATE+A/(2*v));st0=g-alpha*(l+h);sr0=g*L-beta*(y+z)
        c0=(1-w)*(NU+ep+RATE*C+A*(u/(2*v)+v/2))-alpha*l*h-beta*y*z-cap
        for q0,qt,qr in fifth:
            st=st0+d*qt;sr=sr0+d*qr;c=c0+d*q0
            checked(st>0 and sr>0,'incorrect signed direct-plane slope')
            result.append((delta*(c-st*l)/sr,-delta*st*(h-l)/sr))
            loss=RATE-BETA*(1+1/EPS)*Q('5.657')
            debit=(1-w)*loss
            if A/(2*v)>=loss and st>debit and sr>debit*L:
                st1,sr1=st-debit,sr-debit*L
                result.append((delta*(c-debit*u-st1*l)/sr1,-delta*st1*(h-l)/sr1))
    return result
