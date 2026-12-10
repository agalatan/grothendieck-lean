// Entropy comparison for every remote Wick cubic. Agent-ID: codex-4db8, #1273.
#define main h8gen_original_main
#include "../h8-general-g80-gemini-41f5/certify_h8_general.cpp"
#undef main

using namespace h8gen;
namespace {
using J = Jet<2>;
using Row = std::array<std::array<I,3>,7>;
I cent(int n) { return rat_i(n,100); }
struct Entropy {
  RowCtx q{G80_ROWS[8]};
  I d=q.a2-q.d2;
  int panels=0, domains=0;
  // For fixed y and v enclose the unique X with v = X g^2 / R.
  I solve(I v,I Y) const {
    auto range=[&](double x) {
      I g=q.g_eval(I(x)+Y), a=q.a0+I(x)*q.a2+q.d2*Y;
      return I(x)*sq(g)/(sq(a)+sq(d)*I(x)*Y);
    };
    double hi=1;
    while (range(hi).l<=v.h) hi*=2;
    double m=0, l=0, h=hi;
    for (int i=0;i<20;i++) {
      m=(l+h)*0.5;
      if (range(m).h<v.l) l=m; else h=m;
    }
    double lo=l;
    h=hi;
    for (int i=0;i<20;i++) {
      m=(l+h)*0.5;
      if (range(m).l>v.h) h=m; else l=m;
    }
    return I(lo,h);
  }

  // Rectangle enclosure of the integrals of J_B, J_B' and J_B''.
  bool integrate(I v,int n,Row& row) {
    for (int i=0;i<10*n;i++) {
      I Y=sq(I(double(i)/n,double(i+1)/n));
      J X=J::var(solve(v,Y)), T=X+J(Y);
      J g=J(q.c0)+T*(J(q.c1)+T*q.c2);
      J a=J(q.a0+q.d2*Y)+q.a2*X;
      J b=(sq(d)*Y)*X;
      J R=sq_j(a)+b, m=sq_j(a)-b;
      J gp=J(q.c1)+I(2)*q.c2*T, rp=I(2)*q.a2*a+J(sq(d)*Y);
      J H=g*((g+I(2)*X*gp)*R-X*g*rp);
      if (H.c[0].l<=0) return false;
      J P=sq_j(R)*inv_j(H);
      J C=(m+I(2)*d*Y*a)*inv_j(R);
      J l=(T-J(I(2)))*q.inv_sqrt2;
      J last=((X-J(I(3)*Y))*m+I(2)*d*Y*(I(3)*X-J(Y))*a)*q.inv_sqrt6*inv_j(R);
      J l5=(sq_j(T)-I(6)*T+J(I(6)))*q.inv_sqrt12;
      std::array<J,7> factors{J(I(1)),C,l,C*l,last,l5,g};
      J base=I(2.0/n)*expneg_j(T)*P;
      for (int k=0;k<7;k++) {
        J f=base*factors[k];
        row[k][0]=row[k][0]+f.c[0];
        row[k][1]=row[k][1]+P.c[0]*f.c[1];
        row[k][2]=row[k][2]+P.c[0]*(I(2)*P.c[0]*f.c[2]+P.c[1]*f.c[1]);
      }
    }
    // Raw derivatives on |y| > 10 have integrated error below 10^-8.
    for (auto& r:row) for (I& x:r) x=x+I(-0x1p-26,0x1p-26);
    return true;
  }
  I excess(const Row& row,I v,I u) const {
    I l=cent(67), k(-1), h=cent(60), j=cent(-145);
    I m0=cent(460),m1=cent(305),m2=cent(275),m4=cent(265),m5=cent(305);
    I a=q.p2-m0, c=q.p2+q.p1-m2, det=a*c-sq(k);
    I h0=(k*j-c*h)/det, h2=(k*h-a*j)/det;
    I t2=m2-I(2)*k*l-(q.p1+q.p2-m0)*sq(l);
    I t3=m2+cent(240)*l-(q.p1+q.p2-m1)*sq(l);
    I t5=m5-h0*h-h2*j;
    std::array<I,6> U,D;
    for (int i=0;i<6;i++) {
      const auto& z=row[i];
      U[i]=z[0]+(v*I(0.5)-u*I(0.75))*z[1]-u*v*I(0.5)*z[2];
      D[i]=I(3)*z[1]+I(2)*v*z[2];
    }
    I d0=I(-22,-16)/I(1000)+cent(28)*u;
    I d2=I(57,78)/I(10000)-cent(14)*u, x5=I(75,93)/I(10000)-cent(17)*u;
    I W=-row[6][1]+d0*D[0]+d2*D[2]+x5*D[5];
    U[5]=U[5]+h0*U[0]+h2*U[2];
    U[2]=U[2]+l*U[0]; U[3]=U[3]+l*U[1];
    std::array<I,6> prices{m0,m1,t2,t3,m4,t5};
    std::array<I,6> gamma{I(1.5),I(0.75),I(0.75),I(0.375),I(0.375),I(0.5)};
    std::array<I,6> rho{I(0),cent(91),cent(-44),cent(-34),cent(-32),cent(56)};
    for (int i=0;i<6;i++) U[i]=U[i]*sqrti(gamma[i]/prices[i]);
    I val=sq(U[0]);
    for (int i=1;i<6;i++) {
      I den=I(1)-((i==3||i==4)?sq(rho[3])+sq(rho[4]):sq(rho[i]));
      val=val+sq(U[i]-rho[i]*U[0])/den;
    }
    return val-W-I(50)*(u/(I(1)+I(12)*u)-v)*expneg(I(12)*v);
  }
  void verify(I v,int n=64) {
    Row row{};
    if (integrate(v,n,row)) {
      I lo=excess(row,v,I(0)),hi=excess(row,v,rat_i(676,10000));
      if (std::max(lo.h,hi.h)<rat_i(1,1000).l) {
        domains++; panels+=10*n;
        return;
      }
      if (n>=2048 && v.h-v.l<0x1p-18) {
        std::cerr << "v=" << v.l << " " << v.h << " upper=" << lo.h << " " << hi.h << "\n";
        throw std::runtime_error("budget");
      }
    }
    if (n<2048 && v.h-v.l<0.20*(1+v.l)/n) { verify(v,2*n); return; }
    require(v.l<v.mid() && v.mid()<v.h,"stalled subdivision");
    verify(I(v.l,v.mid()),n);verify(I(v.mid(),v.h),n);
  }
};
}
int main() {
  enforce_fe_upward();
  Entropy p;
  require(p.q.spec.t_num==8400,"row index");
  // Removing the signed majorant leaves a positive pointwise loss at zero.
  Row control{};
  require(p.integrate(I(0),2048,control),"control integral");
  I u=rat_i(676,10000);
  I before=p.excess(control,I(0),u)+I(50)*u/(I(1)+I(12)*u);
  require(before.l>0.25,"pointwise control");
  for (int i=-6;i<=15;i++) {
    double r=1;
    for (int j=0;j<i;j++) r*=2;
    for (int j=i;j<0;j++) r*=0.5;
    p.verify(i==-6?I(0,2*r):I(r,2*r));
    std::cout << "Through " << 2*r << " in " << p.domains
              << " intervals, " << p.panels << " rectangles.\n" << std::flush;
  }
}
