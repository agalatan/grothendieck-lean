// P14 with both mixed coefficients. Agent-ID: codex-4db8, #1273.
// Use the same outward-rounded primitives, Taylor jets and exact row as H8GEN.
#define main h8gen_original_main
#include "../h8-general-g80-gemini-41f5/certify_h8_general.cpp"
#undef main

using namespace h8gen;
namespace {
constexpr int N = 17;
using Mat = std::array<std::array<I,N>,N>;
// base = full Gram, real/imag = signed adjustments for radial projections.
struct Grams { Mat base{}, real{}, imag{}; };
using Table = std::array<std::array<int,128>,104>;
// Root parameter, shifted radius, angular parameter, half-plane and multiplier.
struct Box { double r, R, t, T, w, W; int sign; I a; };
struct Error { double rad=0, ang=0, par=0; int panels=0; };
struct Rule {
  std::array<I,4> v, w;
  Rule() {
    for (int i=0;i<4;i++) {
      I b(i%2 ? 1 : -1);
      I x=sqrti((I(3)+b*I(2)*sqrti(rat_i(6,5)))/I(7));
      v[i]=(I(1)+(i<2 ? x : -x))/I(2);
      w[i]=(I(18)-b*sqrti(I(30)))/I(72);
    }
  }
};
struct Proof {
  RowCtx q{G80_ROWS[8]};
  Rule rule;
  Table bank{};
  int count=0;
  explicit Proof(const char* path) {
    require(q.spec.t_num==8400 && q.c0.l>rat_i(57,100).h &&
            (q.c1*q.a0-q.a2*q.c0).l>0 && (q.d2-rat_i(1,20)*q.a0).l>0, "row");
    std::ifstream in(path);
    for (int i=12;i<116;i++) {
      int id=-1;
      require(bool(in>>id) && id==i, "bad row index");
      for (int& v:bank[i-12]) require(bool(in>>v) && v>=0 && v<=2000, "bad weight");
    }
    in>>std::ws;
    require(in.eof(), "extra weights");
  }

  template<int D> struct Node {
    using J=Jet<D>;
    J mass;
    std::array<J,N> u,v;
  };

  template<int D>
  Node<D> node(Jet<D> R, Jet<D> t, Jet<D> w, int sign) const {
    using J=Jet<D>;
    J one(I(1)), r2=sq_j(R), w2=sq_j(w), j=inv_j(one+w2);
    J c=I(sign)*((one-w2)*j), s=I(2)*(w*j);
    J X=t*c-R, Y=t*s, Y2=sq_j(Y), T=sq_j(X)+Y2;
    J g=J(q.c0)+T*(J(q.c1)+T*q.c2);
    J g0=J(q.c0)+r2*(J(q.c1)+r2*q.c2);
    J h=R*inv_j(J(q.a0)+q.a2*r2);
    // W / t, evaluated without a removable singularity at t=0.
    J U=c*g+h*((I(2)*(R*c)-t)*(q.a0*(J(q.c1)+q.c2*(T+r2))
         +q.a2*(q.c2*(r2*T)-J(q.c0)))-I(2)*q.gamB*(g0*t*sq_j(s)));
    J V=s*(g+I(2)*q.gamB*(h*g0*X));
    J norm=sq_j(U)+sq_j(V);
    norm.c[0].l=std::max(norm.c[0].l,rat_i(3249,10000).l);
    require(norm.c[0].h>=norm.c[0].l, "visible lower bound");
    J inv=inv_j(norm);
    Node<D> n;
    n.mass=(I(4)/q.pi_v)*(j*expneg_j(T)*inv*sqrt_j(inv));
    // Visible modes 0..5, mixed 6..7, odd cubic 8..10, even quintic 11..16.
    J x2=T-I(2)*Y2, y2=I(2)*(X*Y), f=(T-J(I(2)))*q.inv_sqrt2;
    J l2=(sq_j(T)-I(4)*T+J(I(2)))*I(0.5);
    J f5=(sq_j(T)-I(6)*T+J(I(6)))*q.inv_sqrt12;
    auto put=[&](int i,const J& a,const J& b) {
      n.u[i]=U*a+V*b; n.v[i]=U*b-V*a;
    };
    put(0,X,Y); put(1,X,-Y); put(2,X*f,Y*f); put(3,X*f,-(Y*f));
    put(4,(X*x2-Y*y2)*q.inv_sqrt6,(Y*x2+X*y2)*q.inv_sqrt6);
    put(5,X*f5,Y*f5);
    put(6,T-J(rat_i(13,20))+rat_i(1,10)*l2,J());
    J fB=J(q.inv_sqrt2)+rat_i(1,20)*q.inv_sqrt6*(T-J(I(3)));
    put(7,x2*fB,y2*fB);
    J k1=(one-q.c11_k*f)*q.inv_norm_k1;
    J k3=(f-J(q.c0_xi)-q.c32_k*f5)*q.inv_norm_k3;
    put(8,X*k1,Y*k1); put(9,X*k1,-(Y*k1)); put(10,X*k3,Y*k3);
    I k=q.inv_sqrt_p2, k2=k*q.inv_sqrt2;
    put(11,J(k),J()); put(12,x2*k2,y2*k2); put(13,k*(T-one),J());
    J tmp=k*q.inv_sqrt6*(T-J(I(3)));
    put(14,x2*tmp,y2*tmp); put(15,x2*k2,-(y2*k2)); put(16,l2*k,J());
    return n;
  }

  // Norm bound on the D-th Taylor coefficient of every charged Gram block.
  template<int D> double deriv(const Box& b, int axis) const {
    using J=Jet<D>;
    auto coord=[&](int i,I x) { return axis==i ? J::var(x) : J(x); };
    auto n=node(coord(0,I(b.r,b.R)),coord(1,I(b.t,b.T)),coord(2,I(b.w,b.W)),b.sign);
    double bound=0;
    for (int side=0;side<2;side++) {
      std::array<double,D+1> a{};
      for (int d=0;d<=D;d++) {
        double f=0;
        for (int i=(side?8:0);i<(side?N:8);i++) {
          double x=n.u[i].c[d].abs_hi(),y=n.v[i].c[d].abs_hi();
          f=add_up(f,add_up(mul_up(x,x),mul_up(y,y)));
        }
        a[d]=sqrti(I(f)).h;
      }
      double e=0;
      for (int i=0;i<=D;i++) for (int j=0;j<=D-i;j++)
        e=add_up(e,mul_up(mul_up(a[i],a[j]),n.mass.c[D-i-j].abs_hi()));
      bound=std::max(bound,side?e:mul_up(e,add_up(1,b.a.h)));
    }
    return bound;
  }

  void eval(const Box& b, std::array<Grams,4>& out) const {
    I dt(b.T-b.t), dw(b.W-b.w), h(b.R-b.r);
    I a=b.a, loss=-a/(I(1)+I(2)*a);
    for (int z=0;z<4;z++) {
      I r=I(b.r)+h*I(z==0?0.0:(z==1?0.25:(z==2?0.75:1.0)));
      auto& g=out[z];
      for(int l=0;l<4;l++) for(int m=0;m<4;m++) {
        I t=I(b.t)+dt*rule.v[l],w=I(b.w)+dw*rule.v[m];
        auto n=node(Jet<0>(r),Jet<0>(t),Jet<0>(w),b.sign);
        I mass=dt*dw*rule.w[l]*rule.w[m]*n.mass.c[0];
        for(int i=0;i<N;i++) {
          I x=n.u[i].c[0]*mass,y=n.v[i].c[0]*mass;
          I c=i<8?a:loss;
          for(int j=i<8?0:8;j<=i;j++) {
            I xx=x*n.u[j].c[0],yy=y*n.v[j].c[0];
            g.base[i][j]=g.base[i][j]+(xx+yy);
            if(a.h>0) {
              g.real[i][j]=g.real[i][j]+xx*c;
              g.imag[i][j]=g.imag[i][j]+yy*c;
            }
          }
        }
      }
    }
  }

  static double pow4(double v) {
    double b=mul_up(v,v); return mul_up(b,b);
  }
  static double gl(double v,double d) {
    return div_up(mul_up(pow4(mul_up(v,v)),d),44100);
  }
  void panel(Box b,std::array<Grams,4>& out,Error& err,double tol,int depth=0) const {
    require(depth<24,"refinement depth");
    double ht=b.T-b.t,hw=b.W-b.w,hr=b.R-b.r;
    double er=gl(ht,deriv<8>(b,1)), ew=gl(hw,deriv<8>(b,2));
    if (std::max(er,ew)>tol) {
      Box z=b;
      if (er>ew) { z.T=b.t=(b.t+b.T)/2; }
      else { z.W=b.w=(b.w+b.W)/2; }
      panel(z,out,err,tol,depth+1);
      panel(b,out,err,tol,depth+1);
      return;
    }
    double ep=div_up(mul_up(pow4(hr),deriv<4>(b,0)),64);
    err.rad=add_up(err.rad,mul_up(ht*hw,er));
    err.ang=add_up(err.ang,mul_up(ht*hw,ew));
    err.par=add_up(err.par,mul_up(ht*hw,ep));
    err.panels++;
    eval(b,out);
  }

  // Cubic Bernstein coefficients from samples at 0, 1/4, 3/4, 1.
  static I bern(const std::array<Grams,4>& z,Mat Grams::*p,int i,int j,int k) {
    if(i<j) std::swap(i,j);
    auto at=[&](int n){return (z[n].*p)[i][j];};
    if(k==0||k==3) return at(k);
    return (I(24)*at(k)-I(8)*at(3-k)-I(10)*at(k==1?0:3)+I(3)*at(k==1?3:0))/I(9);
  }
  I price(int i,int j) const {
    if(i==j) {
      if(i<6) return q.p2-rat_i(2039,1000);
      if(i==6) return q.p1-rat_i(49,400)-q.p2*rat_i(1,100);
      if(i==7) return q.p1-q.p2*rat_i(1,400);
      return I(1);
    }
    if(i>j) std::swap(i,j);
    if(i==8 && j==10) return rat_i(9,200);
    for(int k=0;k<4;k++) if(K_INV_PAIRS[k]==std::make_pair(i,j))
      return rat_i(K_INV_WEIGHTS[k].first,K_INV_WEIGHTS[k].second);
    return I();
  }

  bool check(const std::array<Grams,4>& z,double delta) const {
    // Ranges of the remote rotation weight. d=-1 and d=0 split the
    // imaginary and real coefficients at zero weight. For d>0 concatenate
    // the +d coefficients with the complex conjugates of the -d ones.
    constexpr int lo[N]={-2,1,-1,2,-4,0,1,-2, -1,2,0,-1,-3,0,-2,3,1};
    constexpr int hi[N]={2,5,1,4,-2,0,2,-1, 1,4,0,4,0,3,-1,6,2};
    for(int k=0;k<4;k++) for(int d=-1;d<=6;d++) for(int side=0;side<2;side++) {
      int id[2*N],sg[2*N],n=0;
      for(int sign: {1,-1}) {
        if(d<=0 && sign<0) continue;
        int target=d<=0?0:sign*d;
        for(int i=side?8:0;i<(side?N:8);i++)
          if(lo[i]<=target && target<=hi[i]) { id[n]=i; sg[n++]=sign; }
      }
      I m[2*N][2*N];
      for(int u=0;u<n;u++) for(int v=0;v<=u;v++) {
        int i=id[u], j=id[v];
        I x=bern(z,&Grams::real,i,j,k), y=bern(z,&Grams::imag,i,j,k);
        bool same=sg[u]==sg[v];
        I h=same?price(i,j)-bern(z,&Grams::base,i,j,k):I(0);
        h=h-(d<=0?(d==0?x:y):I(0.5)*(same?x+y:x-y));
        if(u==v) h=h-I(delta);
        m[u][v]=h;
      }
      // Interval LDL, using only the lower triangle.
      for(int i=0;i<n;i++) {
        if(!(m[i][i].l>0)) return false;
        I inv=inv_pos(m[i][i]);
        for(int j=i+1;j<n;j++) for(int l=i+1;l<=j;l++)
          m[j][l]=m[j][l]-m[j][i]*m[l][i]*inv;
      }
    }
    return true;
  }
  void slab(int i,double r,double R,int level=0) {
    std::array<Grams,4> z{};
    Error err;
    double tol=R<=2.0?0x1p-16:0x1p-11;
    for(int j=0;j<int(R+8)*4+4;j++) for(int k=0;k<8;k++) {
      int a=(i>=12 && i<116 && j<16)?bank[i-12][8*j+k]:0;
      Box b{r,R,j*0.25,(j+1)*0.25,(k%4)*0.25,(k%4+1)*0.25,k<4?1:-1,rat_i(a,1000)};
      panel(b,z,err,tol);
    }
    double delta=add_up(0x1p-28,add_up(err.par,mul_up(5,add_up(err.rad,err.ang))));
    // At this endpoint the unmodified Gram fails even on one odd cubic.
    if(i==54 && r==54.0/64)
      require(z[0].base[8][8].l>add_up(rat_i(53,50).h,delta), "radial control");
    bool ok=check(z,add_up(delta,rat_i(1,500).h));
    std::cout << i << " [" << r << "," << R << "] " << err.panels << " panels, "
              << "quadrature " << 5*(err.rad+err.ang) << ", parameter " << err.par
              << ", " << (ok?"pass":"refine") << std::endl;
    if(ok) { count++; return; }
    require(level<6,"failed slab");
    double c=(r+R)*0.5;
    slab(i,r,c,level+1);
    slab(i,c,R,level+1);
  }
};
}
int main(int argc,char** argv) {
  enforce_fe_upward();
  require(argc==2,"usage: mixed mixed_weights.txt");
  Proof p(argv[1]);
  constexpr int first=0, last=448;
  for(int i=first;i<last;) {
    int jump=i<116?1:std::min(4,last-i);
    p.slab(i,i/64.0,(i+jump)/64.0);
    i+=jump;
  }
  std::cout << "Checked [" << first << "/64, " << last << "/64] in "
            << p.count << " slabs." << std::endl;
}
