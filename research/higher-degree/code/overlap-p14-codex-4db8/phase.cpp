// Agent-ID: codex-4db8 (#1289). Phase-uniform radial certificate.
#define main archived_h8gen_main
#include "../h8-general-g80-gemini-41f5/certify_h8_general.cpp"
#undef main
#include <map>
#include <cmath>

namespace phase {
using namespace h8gen;
using namespace std;
constexpr int K=14;
using Knots=array<I,K>;
Knots p;
I U,P,Q,R;
I read_iv() {
  double l,h;
  require(scanf("%la%la",&l,&h)==2 && is_finite_d(l) && is_finite_d(h),"input interval");
  return I(l,h);
}

struct Angle { I mass,x,y; };

// Get a binary64 upper bound with a directed postcondition.
inline double root(double x) {
  double z=std::sqrt(x);
  if (!(mul_dn(z,z)>=x)) z=ulp_up_pos(z);
  if (!(mul_dn(z,z)>=x)) return sqrti(I(x)).h;
  return z;
}
inline double cost_dn(double j,double h,I s) {
  return add_dn(j,mul_dn(h,h<0?s.h:s.l));
}
struct Bin {
  I mass,W,r,B,C,D,E,F,g,h,v;
  Knots fee,bs;
  double envelope(I x,I y,I g0) const {
    // Upper-bound both endpoints of each chord with the denominator at its right end.
    I ss=sq(x)+sq(y);
    double yy=sq(y).l,S=ss.h;
    double best=2*root(S),last=0;
    for (int j=1;j<K;j++) {
      double z=cost_dn(fee[j].l,g0.l,p[j]);
      double rad=add_up(S,bs[j].h);
      double factor=sub_up(1.,div_dn(yy,rad));
      double q=add_up(S,mul_up(factor,bs[j].h));
      double s=add_dn(best,z);
      if (s<=0 || mul_dn(s,s)<4*q) best=max(best,sub_up(2*root(q),z));
      double q0=add_up(S,mul_up(factor,bs[j-1].h));
      s=add_dn(best,last);
      if (s<=0 || mul_dn(s,s)<4*q0) best=max(best,sub_up(2*root(q0),last));
      // Test the middle Bernstein coefficient of the squared comparison.
      if (mul_dn(add_dn(best,z),add_dn(best,last)) < 2*add_up(q0,q)) {
        I delta=I(z)-I(last);
        double h2=add_up(2*add_up(q0,q),0.25*sq(delta).h);
        best=max(best,sub_up(root(h2),mul_dn(0.5,add_dn(z,last))));
      }
      last=z;
    }
    return sub_up(best,mul_dn(2,x.l));
  }
};
vector<Angle> angles;
vector<Bin> bins;
void read() {
  int n,k,m;
  require(scanf("%d%d%d",&n,&k,&m)==3 && n==240 && k==K && m==40,"sizes");
  U=read_iv(); P=read_iv(); Q=read_iv(); R=read_iv();
  require(U.l>0 && P.l>0 && Q.l>0 && (P*Q-sq(R)).l>0,"prices");
  for (auto& s:p) s=read_iv();
  require(p[0].l==0 && p[0].h==0 && p[K-1].h>=0.5625,"knots");
  for (int j=0;j<K-1;j++) require(p[j].h<p[j+1].l,"order");
  for (int i=0;i<m;i++) {
    Angle a{read_iv(),read_iv(),read_iv()};
    require(a.mass.l>0,"angular mass");
    angles.push_back(a);
  }
  for (int i=0;i<n;i++) {
    Bin b{};
    b.mass=read_iv(); b.W=read_iv(); b.r=read_iv(); b.B=read_iv();
    b.C=read_iv(); b.D=read_iv(); b.E=read_iv(); b.F=read_iv();
    b.g=read_iv(); b.h=read_iv();b.v=read_iv();
    require(b.W.l>0 && b.r.l>0 && b.B.l>0 && b.mass.l>0,"bin data");
    for (int j=0;j<K;j++) {
      b.fee[j]=read_iv();
      b.bs[j]=sq(b.B)*p[j];
    }
    require(b.fee[0].l==0 && b.fee[0].h==0,"zero price");
    bins.push_back(b);
  }
  require(getchar()=='\n' && getchar()==EOF,"trailing data");
}

constexpr double small=0x1p-13;
void center() {
  I a=P,b=Q,c=R,u=U;
  for (const auto& w:bins) {
    I m=w.W-I(small)*(w.r+I(2)*abs_iv(w.C)+I(2)*abs_iv(w.E));
    I h=-I(small)*I(2)*(abs_iv(w.g)+abs_iv(w.h));
    require(m.l>0,"origin");
    for (int j=0;j<K-1;j++) {
      I s=w.fee[j]+h*p[j],t=w.fee[j+1]+h*p[j+1];
      I l=I(2)*m+s,r=I(2)*m+t;
      if (!((sq(r)-I(4)*(sq(m)+w.bs[j+1])).l>0 &&
           (l*r-I(2)*(I(2)*sq(m)+w.bs[j]+w.bs[j+1])).l>0 && t.l>0)) {
         fprintf(stderr,"center fail r=%g j=%d\n",w.r.l,j);
         throw runtime_error("origin secants");
      }
    }
    I d=w.mass/(I(2)*m);
    u=u-I(2)*d*sq(w.r);
    a=a-d*sq(w.D);
    b=b-d*sq(w.F);
    c=c-d*w.D*w.F;
  }
  printf("center determinant >= %s\n", fmt_outward_dec((a*b-sq(c)).l,9,false).c_str());
  require(u.l>0 && a.l>0 && (a*b-sq(c)).l>0,"origin charge");
}

using Vec=array<double,5>;
map<Vec,double> seen;
double margin(Vec z) {
  auto it=seen.find(z);
  if (it!=seen.end()) return it->second;
  I k=rat_i(2,5),u(z[0]),s=I(z[1])+k*I(z[2]),a=I(z[2])-k*I(z[1]),d(z[3]),f=k*d;
  I ans=(sq(u)+sq(I(z[4])))*U+(sq(s)+sq(f))*P+(sq(a)+sq(d))*Q+I(2)*(s*a+f*d)*R;
  for (const auto& b:bins) {
    I acc;
    I x0=b.W+b.r*u, x1=b.C*s+b.E*a, x2=b.E*d+b.C*f;
    I y1=b.F*d+b.D*f, y2=b.D*s+b.F*a;
    I g1=b.g*s+b.h*a,g2=b.h*d+b.g*f;
    for (const auto& t:angles) {
      I x=x0+x1*t.x+x2*t.y, y=b.r*I(z[4])+y1*t.x-y2*t.y;
      double h=b.envelope(x,y,g1*t.x+g2*t.y);
      acc=acc+t.mass*I(h);
    }
    ans=ans-b.mass*acc;
  }
  if (!(ans.l>0))
    fprintf(stderr,"inconclusive %.9g %.9g %.9g %.9g margin %.12g\n",u.l,s.l,a.l,d.l,ans.l);
  return seen[z]=ans.l;
}
size_t leaves=0;
array<I,5> diag;
template<auto vertex> void box(Vec lo, Vec hi,int depth=0,double threshold=small) {
  require(depth<135,"depth exceeded");
  bool near=true;
  double longest=0;
  int axis=0;
  array<I,5> cost;
  I total;
  for (int j=0;j<5;j++) {
    if (max(-lo[j],hi[j])>threshold) near=false;
    cost[j]=diag[j]*sq(I(hi[j])-I(lo[j]));
    total=total+cost[j];
    if (cost[j].h>longest) {longest=cost[j].h;axis=j;}
  }
  if (near) return;
  array<double,32> m;
  int n=0;
  for (int i=0;i<32;i++) {
    Vec z;
    for (int k=0;k<5;k++) z[k]=((i>>k)&1)?hi[k]:lo[k];
    if (z==Vec{}) break;
    m[i]=vertex(z);
    require(m[i]>0,"vertex");
    // A very small margin suggests subdividing immediately.
    if (m[i]*4<total.l/16) break;
    n++;
  }
  if (n==32) {
    if (*min_element(m.begin(),m.end())>(total/I(4)).h) {leaves++;return;}
    // Affine upper bounds on the five Bernoulli variances.
    for (double alpha:{0.5,1.}) {
      double rho[5];
      for (int k=0;k<5;k++) {
        double g[2]={1.e100,1.e100};
        for (int i=0;i<32;i++) {
          int id=(i>>k)&1;
          g[id]=min(g[id],m[i]);
        }
        rho[k]=clamp(.5-alpha*(g[1]-g[0])/(2*cost[k].h),.0625,.9375);
      }
      bool pass=true;
      for (int i=0;i<32;i++) {
        I c;
        for (int j=0;j<5;j++) c=c+cost[j]*sq(I(double((i>>j)&1))-I(rho[j]));
        if (m[i]<=c.h) {pass=false;break;}
      }
      if (pass) {leaves++;return;}
    }
  }
  Vec l=lo,h=hi;
  h[axis]=l[axis]=.5*(lo[axis]+hi[axis]);
  require(lo[axis]<h[axis] && h[axis]<hi[axis],"stalled");
  box<vertex>(lo,h,depth+1,threshold);
  box<vertex>(l,hi,depth+1,threshold);
}
void check() {
  enforce_fe_upward();
  read();
  center();
  I c=rat_i(2,5);
  I a=P-I(2)*R*c+Q*sq(c),d=Q+I(2)*R*c+P*sq(c);
  diag={U,a,d,d,U};
  box<margin>(Vec{-8.,0.,-8.,0.,-8.},Vec{8.,8.,8.,8.,8.});
  printf("%zu nodes, %zu boxes\n",seen.size(),leaves);
}
}
#ifndef PHASE_LIBRARY
int main() {phase::check();}
#endif
