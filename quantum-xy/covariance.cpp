// Agent codex-c71e. Exact interval replay for the scalar covariance estimate.
// This diagnostic is independent of the kernel proofs in QuantumXY/.
// All quantities use signed fixed point with denominator U. Run with
// c++ -std=c++17 -O3 -ftrapv covariance.cpp -o covariance && ./covariance
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <utility>
using namespace std;
using I = long long;
constexpr I U=10000000, c=1500000, L=7800000, gamma0=7308100, alpha=9349000;
constexpr I J=4*(U-c), ell=1270000, theta=U-2*ell, rho=3100000;
constexpr I base=(U-c)*alpha/U;
static_assert((U-c)*alpha%U==0 && ell*(U+676000)>=2*676000*U);
static_assert(6366100LL*31416 < 2*U*10000); // pi < 3.1416.
static_assert(4*7853981LL <= 31415926 && 31415926 <= 4*7853982LL);

// Positive quadratic 8 L P(y) - B(y)^2. The factors of U cancel.
using Wide = __int128;
constexpr Wide b0=2*gamma0-2*c-L, b1=2*gamma0-2*c+L;
constexpr Wide a2=8*Wide(L)*base-b1*b1;
constexpr Wide a1=8*Wide(L)*(2*base-gamma0-L)-2*b0*b1;
constexpr Wide a0=8*Wide(L)*(base-gamma0)-b0*b0;
static_assert(a2>0 && a1*a1<4*a0*a2 && U/4<L);
static_assert(base>gamma0 && 2*base>gamma0+L && b0>0);
static_assert((2*base-gamma0-L)%2==0);

I down(I n, I d=U) {
    if (d<=0) abort();
    return n/d - (n<0 && n%d);
}
I up(I n, I d=U) { return -down(-n,d); }
I mul(I a,I b){return down(a*b);}
I top(I a,I b){return up(a*b);}
I divlo(I a,I b){return down(a*U,b);}
I divhi(I a,I b){return up(a*U,b);}
struct Range { I l,h; I len() const { return h-l; } };
struct Box { Range t,y,v,q,r; };
struct Star { I upper, lower, s; };

// B and P below are scaled by U squared. P rounds down by less than U.
I cost(I t){ return alpha-U+ell/4+mul(alpha-ell/4,t); }
I B(I y){ return (2*gamma0-2*c-L)*U+(2*gamma0-2*c+L)*y; }
I P(I a,I b){
    return (base-gamma0)*U+(2*base-gamma0-L)*(a+b)/2+base*mul(a,b);
}
// Degree-two Bernstein bounds for the vertex price, the minimum's location
// and the triangle cap. Use K >= 1/4 to avoid vanishing denominators.
Star star(Range y,I t,Range &q){
    I lo=U,hi=0,s=2*U;
    I cap=0;
    for (auto [a,b]: {pair{y.l,y.l}, pair{y.l,y.h}, pair{y.h,y.h}}){
        I p=down(P(a,b)), bb=down(B(a)), cc=down(B(b));
        if(p<=0 || bb<=0 || cc<=0) abort();
        lo=min(lo,divlo(mul(bb,cc),4*(p+2))-L);
        hi=max(hi,divhi(top(bb+1,cc+1),4*p)-L);
        s=min(s,divlo(4*p,bb+cc+2));
        // q(2-2yt) <= 1-y^2 + 1/U, allowing row error <= 10^-8.
        I den=2*U-down(t*(a+b))-1;
        cap=max(cap,den<=0 ? U : divhi(U-mul(a,b)+1,den));
    }
    hi=max(hi,U/4); lo=max(lo,U/4);
    hi=min(hi,L); // The discriminant checked above proves this global ceiling.
    s=min(s,divlo(down(B(y.l)),2*(L+U/4)));
    q.h=min({q.h,cap,(U+y.h+1)/2});
    return {divhi(2*hi,U+y.l),divlo(4*lo,U+y.h),s};
}
struct Phase { I kappa,ex; };
Phase phase(Range t){
    // Seven nonconstant positive terms in the absolute moment.
    I w=max({I(0),t.l,-t.h}), sq=mul(w,w);
    I k=6366100,a=k, pw=U;
    for (int j=0;j<7;j++){
        I inc=a/((2*j+1)*(2*j+3));
        pw=mul(pw,sq);
        k+=mul(inc,pw);
        a+=inc;
    }
    I e=mul(U-alpha,U+t.l);
    if (t.h>0){
        // Tangent to the truncated signed series at the point nearest 0.6171.
        // al and ah enclose pi0/4 * coeff(j) * r^(2j), pi0 = 3.1415926.
        I r=clamp<I>(6171000,max<I>(0,t.l),t.h);
        I e1=U-top(alpha,U+max<I>(0,t.l)), e2=U-top(alpha,U+t.h);
        I al=7853981,ah=7853982;
        for(int j=0;j<8;j++){
            auto term=[&](I x){ I h=(2*j+1)*x-2*j*r; return mul(h,h<0?ah:al); };
            e1+=term(max<I>(0,t.l));e2+=term(t.h);
            I den=4*(j+1)*(j+2), num=(2*j+1)*(2*j+1);
            al=down(mul(mul(al,r),r)*num,den);
            ah=up(top(top(ah,r),r)*num,den);
        }
        I ep=max<I>(0,min(e1,e2));
        e=t.l<0 ? min(e,ep) : ep;
    }
    return {k,e};
}
// The candidate amplitude is on a mesh of width 1/1000.
// Any mesh point giving a sufficient lower bound proves this box.
I score(I k, I C){
    if(C>2000*U) return 0;
    I l=0,h=260;
    while(l<h){
        I i=(l+h)/2;
        if(k*(1000000-i*i)>2*i*1000*C)l=i+1; else h=i;
    }
    auto gain=[&](I i){return down(2000*i*k-2*i*i*C,1000000+i*i);};
    return max({I(0),gain(l),gain(max<I>(0,l-1))});
}
I charge(I y,Range q){
    I f=cost(y)+1;
    return f<=0 ? 0 : divhi(f,q.l);
}

// Eliminate z and the matching marginal with tangent lines to two
// squared positive parts. A successful test is sufficient, never necessary.
bool pay(I D,I W,I S,const Star &a,const Star &b,I q,I r){
    if (D<=W) return true;
    // These are precisely the three affine tests in Refined.leaf.
    auto passes=[&](I f,I g){
        if(f<0 || g<0) abort();
        I bill=up(q*f+r*g);
        I fee=up(f*f,4*a.lower)+up(g*g,4*b.lower);
        I paid=D-mul(a.s,f)-mul(b.s,g)+fee;
        return up(bill,2)+fee<=W && paid<=W && paid+bill<=W+S;
    };
    I x=a.s+q/2, y=b.s+r/2;
    // Spend any excess over S at the rate z since 0 <= h <= z for z >= 0.
    if(b.s>r){
        I g=min(divlo(D,b.s-up(r,2)),2*mul(b.lower,b.s-r));
        if(passes(0,g)) return true;
    }
    // Other choices satisfy q f + r g <= S and xf + yg <= D by construction.
    for(int i:{0,4,2,1,3}){
        if(i*q+(4-i)*r==0) continue;
        if(i*x+(4-i)*y<=0) abort();
        I l=min(divlo(D,i*x+(4-i)*y),divlo(S,i*q+(4-i)*r));
        I f=i*l,g=(4-i)*l;
        if(passes(f,g)) return true;
    }
    return false;
}

unsigned long long nodes=0, leaves=0;
int depth=0;
void prove(Box b,int level){
    nodes++;
    auto &[t,y,v,q,r]=b;
    // By symmetry take q >= r. Tighten both upper bounds with q*r <= y*v.
    auto a=star(y,t.h,q), d=star(v,t.h,r);
    r.h=min(q.h,r.h);
    q.l=max(q.l,r.l);
    if(q.h<q.l || r.h<r.l || q.l*r.l>y.h*v.h)return;
    if(q.l>0) r.h=min(r.h,up(y.h*v.h,q.l));
    if(r.l>0) q.h=min(q.h,up(y.h*v.h,r.l));
    I D=top(q.h,a.upper)+top(r.h,d.upper)-4*c;
    if(D<=0){leaves++;return;}
    auto ph=phase(t);
    I W=mul(J,mul(theta,ph.ex));
    if(D<=W){leaves++;return;}
    I p=q.l>0 && r.l>0 ? down(q.l*r.l,q.l+r.l-mul(q.l,r.l)) : 0;
    // A box touching either zero-probability face receives no pair gain.
    I sc=q.l>0 && r.l>0
        ? score(ph.kappa,charge(y.h,q)+charge(v.h,r)-2*cost(t.l)) : 0;
    W+=mul(J,mul(U-rho,mul(p,sc)));
    I S=mul(J,mul(rho,sc));
    if(pay(D,W,S,a,d,q.h,r.h)){leaves++;return;}
    if(level>depth)depth=level;
    if(level>105){
        fprintf(stderr,"%llu depth=%d t=%lld:%lld y=%lld:%lld v=%lld:%lld q=%lld:%lld r=%lld:%lld D=%lld W=%lld S=%lld\n",
            (unsigned long long)nodes,level,t.l,t.h,y.l,y.h,v.l,v.h,q.l,q.h,r.l,r.h,D,W,S);
    }
    if(level>105)exit(1);
    Range *pick=&t;
    I wide=t.len()*6;
    auto use=[&](Range &x,I factor){
        if(x.len()*factor>wide){pick=&x;wide=x.len()*factor;}
    };
    use(y,9);use(v,4+10*r.h/U);use(q,14);use(r,12);
    if(pick->len()<2)exit(2);
    I end=pick->h,mid=(pick->l+end)/2;
    pick->h=mid; prove(b,level+1);
    pick->l=mid;pick->h=end;prove(b,level+1);
}
int main(){
    Range u{0,U};
    prove({{-U,U},u,u,u,u},0);
    printf("PASS %llu nodes %llu leaves max depth %d\n",(unsigned long long)nodes,(unsigned long long)leaves,depth);
}
