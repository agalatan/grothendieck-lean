// P14 without mixed coefficients, all 15 other modes. Agent-ID: codex-4db8, #1273.
// Use the same outward-rounded primitives, Taylor jets and exact row as H8GEN.
#define main h8gen_original_main
#include "../h8-general-g80-gemini-41f5/certify_h8_general.cpp"
#undef main

using namespace h8gen;
namespace {
constexpr int N=15, D=66; // 21 + 45 lower triangle entries
using Vec=std::array<I,D>;
struct Gram { Vec u{},v{}; I ea; };
struct Box { double r,R,t,T,w,W; int sign; };
struct Bin {
  std::array<Gram,4> g{};
  double cap=0,eg=0,ee=0;
};
// J_0, J_1 in the original coordinates, with denominator 1000.
constexpr int met[2][9][9]={
{{425,-195,136,192,49,-11,-64,43,-45},
  {-195,353,21,114,81,12,-80,76,-44},
  {136,21,787,-60,-22,59,21,1,-8},
  {192,114,-60,865,-11,24,23,-18,16},
  {49,81,-22,-11,943,19,38,-13,3},
  {-11,12,59,24,19,944,-3,-3,25},
  {-64,-80,21,23,38,-3,949,11,7},
  {43,76,1,-18,-13,-3,11,933,8},
  {-45,-44,-8,16,3,25,7,8,958}},
{{236,-147,-72,60,119,-2,-91,32,-15},
  {-147,316,53,136,-6,-25,2,91,-15},
  {-72,53,501,-16,24,19,34,-11,-1},
  {60,136,-16,830,-31,66,24,-23,-25},
  {119,-6,24,-31,922,-19,49,-4,10},
  {-2,-25,19,66,-19,913,-6,3,53},
  {-91,2,34,24,49,-6,935,5,-20},
  {32,91,-11,-23,-4,3,5,933,5},
  {-15,-15,-1,-25,10,53,-20,5,937}}};
using Action=std::array<double,5>; // a,b,c,d,e
// Every entry is an upper bound on one valid tuple in (6). The two
// lists implement the global estimate and the estimate for |y| <= U.
struct Bank {
  std::vector<Action> free;
  std::vector<std::vector<Action>> cap;
  std::vector<double> edges;
  Bank(){
    for(int h:{0,10,22,35,45,55,65,75,85}) for(int d:{0,6,20,55,120,270,600,1500,4000,16000,64000}){
      I p=rat_i(h,100),delta=rat_i(d,1000),e=d?sq(delta)/(p+delta):I(0);
      free.push_back({inv_pos(I(1)-p).h,inv_pos(I(1)-delta+e).h,
        inv_pos(I(1)+p+e).h,inv_pos(I(1)+delta).h,e.h});
    }
    for(double u=0x1p-22;u<16;u*=1.04) edges.push_back(u);
    cap.resize(edges.size());
    for(int ia:{12,22,35,45,55,65,75,85}) for(int ib:{8,22,38,55,72}) {
      I a=rat_i(ia,100),b=rat_i(ib,100);
      std::vector<double> v(edges.size(),0);
      for(int k=0;k<1024;k++){
        // On [r,s], evaluate 1/D on the left and -a(1-s)^2 on the right.
        I r=I(1)-sq(I((k+1)/1024.)), s=I(1)-sq(I(k/1024.));
        I t=inv_pos(I(1)+a*r/(I(1)+r)+b*sq(r)/(I(1)-sq(r)));
        I l=a*sq(I(1)-s);
        for(size_t j=0;j<v.size();j++)
          v[j]=std::max(v[j],sub_up(t.h,div_dn(l.l,edges[j])));
      }
      for(size_t j=0;j<v.size();j++)
        cap[j].push_back({inv_pos(I(1)-a).h,inv_pos(I(1)-b).h,v[j],1,0});
    }
  }
};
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

  Bank bank;
  std::vector<Bin> bins;
  I L[2][9][9]{}, invL[2][9][9]{};
  int count=0,panels=0;
  Proof(){
    require(q.spec.t_num==8400 && q.c0.l>rat_i(57,100).h &&
            (q.c1*q.a0-q.a2*q.c0).l>0 && (q.d2-rat_i(1,20)*q.a0).l>0, "row");
    for(int k=0;k<2;k++) for(int i=0;i<9;i++) for(int j=0;j<=i;j++){
      require(met[k][i][j]==met[k][j][i],"sym");
      I u=rat_i(met[k][i][j],1000);
      for(int l=0;l<j;l++)u=u-L[k][i][l]*L[k][j][l];
      L[k][i][j]=i==j?sqrti(u):u/L[k][j][j];
    }
    for(int k=0;k<2;k++) for(int i=0;i<9;i++) for(int j=0;j<=i;j++){
      I x(i==j?1:0);
      for(int l=0;l<i;l++)x=x-L[k][i][l]*invL[k][l][j];
      invL[k][i][j]=x/L[k][i][i];
    }
  }
  template<int D> struct Node {
    using J=Jet<D>;
    J mass,ea,den;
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
    n.den=t*norm;
    n.ea=(I(4)/q.pi_v)*(j*expneg_j(T)*sq_j(t)*sqrt_j(norm));
    J x2=T-I(2)*Y2, y2=I(2)*(X*Y), f=(T-J(I(2)))*q.inv_sqrt2;
    J l2=(sq_j(T)-I(4)*T+J(I(2)))*I(0.5);
    J f5=(sq_j(T)-I(6)*T+J(I(6)))*q.inv_sqrt12;
    auto put=[&](int i,const J& a,const J& b) {
      n.u[i]=U*a+V*b; n.v[i]=U*b-V*a;
    };
    put(0,X,Y); put(1,X,-Y); put(2,X*f,Y*f); put(3,X*f,-(Y*f));
    put(4,(X*x2-Y*y2)*q.inv_sqrt6,(Y*x2+X*y2)*q.inv_sqrt6);
    put(5,X*f5,Y*f5);
    J k1=(one-q.c11_k*f)*q.inv_norm_k1;
    J k3=(f-J(q.c0_xi)-q.c32_k*f5)*q.inv_norm_k3;
    put(6,X*k1,Y*k1); put(7,X*k1,-(Y*k1)); put(8,X*k3,Y*k3);
    I k=q.inv_sqrt_p2, k2=k*q.inv_sqrt2;
    put(9,J(k),J()); put(10,x2*k2,y2*k2); put(11,k*(T-one),J());
    J tmp=k*q.inv_sqrt6*(T-J(I(3)));
    put(12,x2*tmp,y2*tmp); put(13,x2*k2,-(y2*k2)); put(14,l2*k,J());
    return n;
  }

  // Norm bound on the D-th Taylor coefficient of every charged Gram block.
  template<int D> double deriv(const Box& b, int axis, double& ea) const {
    using J=Jet<D>;
    auto coord=[&](int i,I x) { return axis==i ? J::var(x) : J(x); };
    auto n=node(coord(0,I(b.r,b.R)),coord(1,I(b.t,b.T)),coord(2,I(b.w,b.W)),b.sign);
    ea=n.ea.c[D].abs_hi();
    double bound=0;
    for (int side=0;side<2;side++) {
      std::array<double,D+1> a{};
      for (int d=0;d<=D;d++) {
        double f=0;
        for (int i=(side?6:0);i<(side?N:6);i++) {
          double x=n.u[i].c[d].abs_hi(),y=n.v[i].c[d].abs_hi();
          f=add_up(f,add_up(mul_up(x,x),mul_up(y,y)));
        }
        a[d]=sqrti(I(f)).h;
      }
      double e=0;
      for (int i=0;i<=D;i++) for (int j=0;j<=D-i;j++)
        e=add_up(e,mul_up(mul_up(a[i],a[j]),n.mass.c[D-i-j].abs_hi()));
      bound=std::max(bound,e);
    }
    return bound;
  }


  // ||L_0^{-1} Re(F/W)||^2 + ||L_1^{-1} Im(F/W)||^2, J_k = L_k L_k^t.
  double ratio(const Box& b) const {
    if(!b.t) return 1e90; // sentinel disabling all capped actions here
    using J=Jet<0>;
    auto n=node(J(I(b.r,b.R)),J(I(b.t,b.T)),J(I(b.w,b.W)),b.sign);
    double sum=0;
    for(int k=0;k<2;k++){

      for(int i=0;i<9;i++){
        I v(0);
        for(int j=0;j<=i;j++)v=v+invL[k][i][j]*(k?n.v:n.u)[6+j].c[0];
        sum=add_up(sum,sq(v).h);
      }
    }
    return div_up(sum,sq(n.den.c[0]).l);
  }
  // Store radial, tangential and intercept integrals at four b nodes.
  // Entry offsets 0 and 21 start the plus and minus lower triangles.
  void eval(const Box& b,Bin& bin) const {
    I dt(b.T-b.t), dw(b.W-b.w), h(b.R-b.r);
    for (int z=0;z<4;z++) {
      I r=I(b.r)+h*I(z==0?0.0:(z==1?0.25:(z==2?0.75:1.0)));
      auto& g=bin.g[z];
      for(int l=0;l<4;l++) for(int m=0;m<4;m++) {
        I t=I(b.t)+dt*rule.v[l],w=I(b.w)+dw*rule.v[m];
        auto n=node(Jet<0>(r),Jet<0>(t),Jet<0>(w),b.sign);
        I area=dt*dw*rule.w[l]*rule.w[m],mass=area*n.mass.c[0];
        g.ea=g.ea+area*n.ea.c[0];
        int k=0;
        for(int i=0;i<N;i++) {
          I x=n.u[i].c[0]*mass,y=n.v[i].c[0]*mass;
          for(int j=i<6?0:6;j<=i;j++,k++) {
            g.u[k]=g.u[k]+x*n.u[j].c[0];
            g.v[k]=g.v[k]+y*n.v[j].c[0];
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

  void panel(Box b,Bin& out,double tol,int depth=0) {
    require(depth<24,"refinement depth");
    double ht=b.T-b.t,hw=b.W-b.w,hr=b.R-b.r,at,aw,ar;
    double er=gl(ht,deriv<8>(b,1,at)), ew=gl(hw,deriv<8>(b,2,aw));
    at=gl(ht,at);aw=gl(hw,aw);
    if (std::max({er,ew,at*16,aw*16})>tol) {
      Box z=b;
      if (std::max(er,at*16)>std::max(ew,aw*16)) { z.T=b.t=(b.t+b.T)/2; }
      else { z.W=b.w=(b.w+b.W)/2; }
      panel(z,out,tol,depth+1);
      panel(b,out,tol,depth+1);
      return;
    }
    double ep=div_up(mul_up(pow4(hr),deriv<4>(b,0,ar)),64);
    ar=div_up(mul_up(pow4(hr),ar),64);
    out.eg=add_up(out.eg,mul_up(ht*hw,add_up(ep,mul_up(5,add_up(er,ew)))));
    out.ee=add_up(out.ee,mul_up(ht*hw,add_up(ar,mul_up(5,add_up(at,aw)))));
    panels++;
    eval(b,out);
    int lim=b.t<2?4:1;
    for(int j=0;j<lim;j++)for(int k=0;k<lim;k++){
      Box v=b;v.t=b.t+ht*j/lim;v.T=b.t+ht*(j+1)/lim;v.w=b.w+hw*k/lim;v.W=b.w+hw*(k+1)/lim;
      out.cap=std::max(out.cap,ratio(v));
    }
  }
  void build(double r,double R,int fine){
    bins.clear();panels=0;
    double tol=fine?0x1p-16:0x1p-12;
    for(double t=0;t<int(R+8)+1;){
      double ht=t<.25?.03125:(t<2?.0625:(t<4?.125:.25));
      int ang=t<2?16:(t<4?8:4);
      if(fine>1 && t<2) {ht*=.5;ang*=2;}
      if(!fine) {ht*=2;ang/=2;}
      for(int sign:{1,-1})for(int k=0;k<ang;k++) {
        bins.emplace_back();
        panel(Box{r,R,t,t+ht,double(k)/ang,double(k+1)/ang,sign},bins.back(),tol);
      }
      t+=ht;
    }
  }
  static I bern(I a,I b,I c,I d,int k){
    if(k==0||k==3) return k==0?a:d;
    if(k==2) {std::swap(a,d);std::swap(b,c);}
    return (I(24)*b-I(8)*c-I(10)*a+I(3)*d)/I(9);
  }
  I price(int i,int j)const{
    if(i==j) {
      int m[6]={460,305,275,275,265,305};
      return i<6?q.p2-rat_i(m[i],100):I(1);
    }
    if(i==2&&j==0) return I(-1);
    if(i==3&&j==1) return rat_i(-6,5);
    if(i==5&&j==0) return rat_i(3,5);
    if(i==5&&j==2) return rat_i(-29,20);
    if(i==8&&j==6) return rat_i(9,200);
    return I();
  }
  // Weighted combinations of rigorously rounded action prices.
  using Prices=std::vector<Action>;
  bool proof(const Prices& avg,double tot,double tau2)const{
    std::array<Gram,4> re{},im{};
    double err[2]={0,0},ee=0;
    for(size_t h=0;h<bins.size();h++){
      const auto& g=bins[h]; Action a{};
      for(int j=0;j<5;j++) a[j]=div_up(avg[h][j],tot);
      if(a[4]>0){
        if(!tau2)return false;
        a[4]=div_up(a[4],tau2);
      }
      for(int side=0;side<2;side++)err[side]=add_up(err[side],mul_up(g.eg,std::max(a[2*side],a[2*side+1])));
      ee=add_up(ee,mul_up(g.ee,a[4]));
      for(int k=0;k<4;k++){
        re[k].ea=re[k].ea+I(a[4])*g.g[k].ea;
        for(int i=0;i<D;i++){
          int j=i<21?0:2;
          I x=g.g[k].u[i],y=g.g[k].v[i];
          re[k].u[i]=re[k].u[i]+I(a[j])*x+I(a[j+1])*y;
          im[k].u[i]=im[k].u[i]+I(a[j])*y+I(a[j+1])*x;
        }
      }
    }
    for(int k=0;k<4;k++){
      I c=bern(re[0].ea,re[1].ea,re[2].ea,re[3].ea,k)+I(ee);
      for(int m=0;m<2;m++)for(int s=0;s<2;s++){
        auto& g=m?im:re; int n=s?9:6,off=s?6:0,ix=s?21:0;
        I a[9][9]{};
        for(int i=0;i<n;i++)for(int j=0;j<=i;j++,ix++){
          I v=bern(g[0].u[ix],g[1].u[ix],g[2].u[ix],g[3].u[ix],k);
          I y=price(i+off,j+off)-v;
          if(s)y=y-c*rat_i(met[m][i][j],1000);
          if(i==j)y=y-I(err[s])-I(0x1p-28);
          a[i][j]=y;
        }
        for(int i=0;i<n;i++){
          if(!(a[i][i].l>0))return false;
          I v=inv_pos(a[i][i]);
          for(int j=i+1;j<n;j++)for(int h=i+1;h<=j;h++)
            a[j][h]=a[j][h]-a[j][i]*a[h][i]*v;
        }
      }
    }
    return true;
  }

  // The nominal matrices and numerical eigenvectors only guide the choice
  // of action. The bounds on each action and its admissibility, the weighted
  // sum, the interval matrices and the final positivity checks are rigorous.
  using Col=std::array<double,D>;
  struct Cell {Col u{},v{};double ea=0;};
  std::vector<Cell> nominal;
  void sample(){
    nominal.assign(bins.size(),{});
    for(size_t h=0;h<bins.size();h++){
      auto& c=nominal[h];
      for(int k:{1,2}){
        auto& g=bins[h].g[k];c.ea+=g.ea.h*.5;
        for(int i=0;i<D;i++){c.u[i]+=g.u[i].h*.5;c.v[i]+=g.v[i].h*.5;}
      }
    }
  }
  using M9=std::array<std::array<double,9>,9>;
  using V9=std::array<double,9>;
  int trials=0,steps=0;
  bool control=false;
  bool solve(double lo,double hi,int maxit){
    trials++;
    size_t n=bins.size();
    Prices avg(n),p(n);
    std::vector<int> idx(n);
    double t2=mul_dn(lo,lo);
    for(size_t h=0;h<n;h++){
      p[h]={0,0,nominal[h].u[21],nominal[h].v[21],.425};
      // hi < 0 is the infinite endpoint. No capped actions on that interval.
      idx[h]=int(bank.cap.size());
      if(hi>=0 && bins[h].cap<1e90){
        double upper=mul_up(mul_up(hi,hi),bins[h].cap);
        auto it=std::lower_bound(bank.edges.begin(),bank.edges.end(),upper);
        idx[h]=int(it-bank.edges.begin());
      }
    }
    // Nonnegative INTEGER weights 1,...,maxit have an exactly represented sum.
    double best=1e6,tot=0;
    for(int it=0;it<maxit;it++){
      steps++;
      double w=it+1;
      tot+=w;
      M9 mm[4]{};
      double ea=0;
      for(size_t h=0;h<n;h++){
        const Cell& c=nominal[h];auto& u=p[h];
        double cost=1e240;
        Action y=bank.free.front();
        double tax=t2?c.ea*u[4]/t2:1e60;
        auto scan=[&](const std::vector<Action>& actions){
          for(const auto& a:actions){
            double v=a[0]*u[0]+a[1]*u[1]+a[2]*u[2]+a[3]*u[3]+a[4]*tax;
            if(v<cost){cost=v;y=a;}
          }
        };
        scan(bank.free);
        if(idx[h]<int(bank.cap.size()))scan(bank.cap[idx[h]]);
        auto& a=avg[h];for(int i=0;i<5;i++)a[i]=add_up(a[i],mul_up(w,y[i]));
        ea+=a[4]*c.ea;
        for(int s=0;s<2;s++){
          int j=s?21:0;
          for(int k=0;k<(s?9:6);k++)for(int l=0;l<=k;l++,j++){
            mm[s*2][k][l]+=a[2*s]*c.u[j]+a[2*s+1]*c.v[j];
            mm[s*2+1][k][l]+=a[2*s]*c.v[j]+a[2*s+1]*c.u[j];
          }
        }
      }
      ea=t2?ea/(tot*t2):0;
      double maxv=-1e30;
      V9 vec{};
      int worst=0;
      for(int m=0;m<4;m++){
        auto& M=mm[m];int s=m/2;
        for(int i=0;i<9;i++)for(int j=0;j<=i;j++){
          double val=M[i][j]/tot-price(i+6*s,j+6*s).l;
          if(s)val+=ea*met[m%2][i][j]/1000;
          if(!s&&i>=6)val=i==j?-10:0;
          M[i][j]=M[j][i]=val;
        }
        double val; V9 v;
        jacobi_sym_eig<9>(M,val,v);
        if(val>maxv){maxv=val;vec=v;worst=m;}
      }
      if(maxv<best || it==maxit-1){
        best=maxv;
        if(best<-.0002 && (it%3==0 || it==maxit-1 || best<-.015) && proof(avg,tot,t2)){
          return true;
        }
      }
      int s=worst/2;
      Col H{};int ix=s?21:0;
      double c=0;
      for(int i=0;i<(s?9:6);i++)for(int j=0;j<=i;j++){
        H[ix]=(i==j?1:2)*vec[i]*vec[j];
        if(s)c+=H[ix]*met[worst%2][i][j]/1000;
        ix++;
      }
      double step=2./(it+3);
      for(size_t h=0;h<n;h++){
        auto& u=p[h];const auto& cell=nominal[h];double x=0,y=0;
        for(int i=s?21:0;i<(s?66:21);i++){x+=H[i]*cell.u[i];y+=H[i]*cell.v[i];}
        for(double& z:u)z*=1-step;
        u[worst]+=step*x;u[worst^1]+=step*y;u[4]+=step*c;
      }
    }
    return false;
  }
  bool split(double lo,double hi,int depth){
    if(solve(lo,hi,depth<1?75:(depth<2?110:180)))return true;
    if(depth>=3){std::cout << " tau failure " << lo << ".." << hi;return false;}
    double mid=(lo+hi)*.5;
    return split(lo,mid,depth+1)&&split(mid,hi,depth+1);
  }
  bool cover(double r,double R){
    if(solve(0,-1,22))return true;
    if((R<=.5625||r>=1.125) && solve(0,.0625,32) && solve(.0625,-1,40))return true;
    constexpr double edge[]={0,14,23,31,42,57,79,128,256};
    for(int k: {3,2,4,1,5,0,6,7})
      if(!split(edge[k]/1024,edge[k+1]/1024,0))return false;
    return solve(.25,-1,90);
  }
  void slab(double r,double R,int fine,int level=0){
    steps=trials=0;
    build(r,R,fine);sample();
    double err=0;
    for(const auto& b:bins)err+=b.eg;
    if(r==54./64 && level==0){
      I base;
      for(const auto& b:bins)
        base=base+b.g[0].u[21]+b.g[0].v[21]-I(b.eg);
      require(base.l>rat_i(53,50).h,"uncorrected first minus entry");
      control=true;
    }
    bool ok=cover(r,R);
    std::cout << " b " << r << ".." << R << " f" << fine << " panels " << panels << " err " << err << " trials " << trials << " steps " << steps << (ok?" pass":" refine") << std::endl;
    if(ok){count++;return;}
    require(level<6,"cannot verify slab");
    double c=(r+R)*.5;
    int f=std::max(fine,(R-r<=.015625&&r<1.375)?2:1);
    slab(r,c,f,level+1);
    slab(c,R,f,level+1);
  }
};
}
int main(){
  enforce_fe_upward();
  Proof p;
  int i=0, end=192;
  for(;i<end;){
    int n=(i>=38&&i<70)?1:((i>=28&&i<82)?2:4);
    n=std::min(n,end-i);
    p.slab(i/64.,(i+n)/64.,i>=28&&i<82?1:0);
    i+=n;
  }
  require(p.control,"missing radial control");
  std::cout << "Total " << p.count << " slabs." << std::endl;
}
