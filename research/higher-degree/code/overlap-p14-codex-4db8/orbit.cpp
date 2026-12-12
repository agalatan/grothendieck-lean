// Agent-ID: codex-4db8 (#1289). A two-dimensional minus input on each circle.
#define PHASE_LIBRARY
#include "phase.cpp"

namespace orbit {
using namespace std;
using namespace h8gen;
using phase::Vec;
using phase::read_iv;
using phase::root;
using phase::U;
using phase::P;
using phase::Q;
using phase::R;
constexpr int K=22, N=32;
constexpr double tau=0x1p-17;
using Table=array<I,K>;
Table s;
array<pair<I,I>,N> poly;
struct Row {
  I mass,W,r,B,C,D,E,F;
  Table fee,delta,bs;
  // Orientation penalty from the angular mean. Use the same lower bound
  // on the matrix coefficient over the whole chord.
  // δ e₁² − μ s (a₀ e₁ + j₀ e₂)² ≤ max(δ − s ca, s cj).
  double loss(int k, double ca, double cj) const {
    double d=delta[k].h;
    if (d<=0) return 0;
    return min(d,max(sub_up(d,mul_dn(s[k].l,ca)),mul_up(s[k].h,cj)));
  }
  pair<double,double> prices(int k,double maxR,double amin,double jmax) const {
    double den=add_up(maxR,bs[k+1].h);
    double mu=div_dn(sq(B).l,mul_up(den,root(den)));
    require(mu>=0 && isfinite(mu),"projection coefficient");
    double ca=mul_dn(.5,mul_dn(mu,amin)),cj=mul_up(mu,jmax);
    return {sub_dn(fee[k].l,loss(k,ca,cj)),sub_dn(fee[k+1].l,loss(k+1,ca,cj))};
  }
};
vector<Row> bins;

void read() {
  int n,k,m;
  require(scanf("%d%d%d",&n,&k,&m)==3 && n==240 && k==K && m==N,"sizes");
  U=read_iv(); P=read_iv(); Q=read_iv(); R=read_iv();
  require(U.l>0 && P.l>0 && Q.l>0 && (P*Q-sq(R)).l>0,"prices");
  for (auto& t:s) t=read_iv();
  require(s[0].l==0 && s[0].h==0 && s.back().l>1.49,"knots");
  for(int j=1;j<K;++j) require(s[j].l>s[j-1].h,"order");
  for(auto& t:poly) { t.first=read_iv(); t.second=read_iv(); }
  for(int i=0;i<n;++i) {
    Row b{};
    b.mass=read_iv(); b.W=read_iv(); b.r=read_iv(); b.B=read_iv();
    b.C=read_iv(); b.D=read_iv(); b.E=read_iv(); b.F=read_iv();
    require(b.W.l>0 && b.r.l>0 && b.B.l>0 && b.mass.l>0,"bin data");
    for(auto& t:b.fee) t=read_iv();
    for(auto& t:b.delta) t=read_iv();
    for(int k=0;k<K;k++) b.bs[k]=sq(b.B)*s[k];
    require(b.fee[0].l==0 && b.fee[0].h==0 && b.delta[0].l==0 &&
            b.delta[0].h==0,"zero price");
    bins.push_back(b);
  }
  require(getchar()=='\n' && getchar()==EOF,"trailing data");
}
void center() {
  I a=P,b=Q,c=R,u=U;
  for(const auto& w:bins) {
    I e(tau);
    // On the true circle |w_j| ≤ 2 tau, and the mean of j is r Im u.
    I da=e*(w.r+I(2)*abs_iv(w.C)+I(2)*abs_iv(w.E));
    I dj=e*(w.r+I(2)*abs_iv(w.D)+I(2)*abs_iv(w.F));
    I m=w.W-da;
    require(m.l>0,"origin");
    double rmax=(sq(w.W+da)+sq(dj)).h;
    for(int k=0;k<K-1;k++) {
      auto [t0,t1]=w.prices(k,rmax,sq(m).l,sq(e*w.r).h);
      // Test both endpoints again, since mu may change at a knot.
      I l=I(2)*m+I(t0),r=I(2)*m+I(t1);
      if(!((k==0 ? t0==0 : t0>0 && (sq(l)-I(4)*(sq(m)+w.bs[k])).l>0) &&
           (sq(r)-I(4)*(sq(m)+w.bs[k+1])).l>0 &&
           (l*r-I(2)*(I(2)*sq(m)+w.bs[k]+w.bs[k+1])).l>0 && t1>0)) {
        fprintf(stderr,"center fail r=%.10g j=%d price=%.10g vs slope=%.10g\n",w.r.l,k,t1,w.bs[k+1].h/m.l);
        throw runtime_error("origin secants");
      }
    }
    I d=w.mass/(I(2)*m);
    u=u-I(2)*d*sq(w.r);
    a=a-d*sq(w.D);
    b=b-d*sq(w.F);
    c=c-d*w.D*w.F;
  }
  printf("center determinant >= %s\n",fmt_outward_dec((a*b-sq(c)).l,9,false).c_str());
  require(u.l>0 && a.l>0 && (a*b-sq(c)).l>0,"origin charge");
}

double circle(const Row& b, I x0,I x1,I x2,I y0,I y1,I y2) {
  array<double,N> norm;
  double maxR=0;
  for(int n=0;n<N;++n) {
    auto [c,d]=poly[n];
    norm[n]=(sq(x0+x1*c+x2*d)+sq(y0+y1*c-y2*d)).h;
    maxR=max(maxR,norm[n]);
  }
  double best=0;
  for(int k=0;k<K-1;++k) {
    auto [lo,hi]=b.prices(k,maxR,sq(x0).l,sq(y0).h);
    double l=b.bs[k].h,h=b.bs[k+1].h;
    // Use one positive tangent parameter for both endpoints. On the first
    // segment favor the left endpoint and keep the parameter away from zero.
    double left=0,right=0;
    for(double r:norm) {
      double z=std::sqrt(k?r+.5*(l+h):max(r,.125*h));
      if (!(z>0 && isfinite(z))) z=1;
      double a=add_up(z,div_up(add_up(r,l),z)),c=add_up(z,div_up(add_up(r,h),z));
      left=add_up(left,a); right=add_up(right,c);
    }
    best=max({best,sub_up(div_up(left,N),lo),sub_up(div_up(right,N),hi)});
  }
  return sub_up(best,mul_dn(2,x0.l));
}
double margin(Vec z) {
  auto it=phase::seen.find(z);
  if (it!=phase::seen.end()) return it->second;
  I k=rat_i(2,5),u(z[0]),s0=I(z[1])+k*I(z[2]),a=I(z[2])-k*I(z[1]),d(z[3]),f=k*d;
  I ans=(sq(u)+sq(I(z[4])))*U+(sq(s0)+sq(f))*P+(sq(a)+sq(d))*Q+I(2)*(s0*a+f*d)*R;
  for(const auto& b:bins) {
    double h=circle(b,b.W+b.r*u,b.C*s0+b.E*a,b.E*d+b.C*f,
                       b.r*I(z[4]),b.F*d+b.D*f,b.D*s0+b.F*a);
    ans=ans-b.mass*I(h);
  }
  if (!(ans.l>0)) fprintf(stderr,"inconclusive %.9g %.9g %.9g %.9g %.9g margin %.12g\n",z[0],z[1],z[2],z[3],z[4],ans.l);
  return phase::seen[z]=ans.l;
}
void check() {
  enforce_fe_upward();
  read();
  center();
  I c=rat_i(2,5);
  I a=P-I(2)*R*c+Q*sq(c),d=Q+I(2)*R*c+P*sq(c);
  phase::diag={U,a,d,d,U};
  phase::box<margin>(Vec{-2.,0.,-2.,0.,-2.},Vec{2.,2.,2.,2.,2.},0,tau);
  printf("%zu nodes, %zu boxes\n",phase::seen.size(),phase::leaves);
}
}
int main() {orbit::check();}
