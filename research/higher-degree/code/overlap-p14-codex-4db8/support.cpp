// Support in the seventeen visible modes. Agent-ID: codex-4db8 (#1273).
#define main original_h8gen_main
#include "../h8-general-g80-gemini-41f5/certify_h8_general.cpp"
#undef main
#include <cmath>
#include <random>
#include <ctime>

// For one dyadic slab in b, certify the quadratic forms in SUPPORT.md.
// Proof::build encloses the integration bins. Checked::charge bounds a
// complete weighted Gram. Solver proposes the weights and verifies them
// in the original coordinates before it accepts a coefficient box.
namespace support {
using namespace std;
using namespace h8gen;
// D includes the constant entry, L is only a numerical search parameter.
constexpr int D=35,L=4,S=D*(L+1),M=D*(D+1)/2;
using Vec=array<double,S>;
using Mat=array<double,D*D>;
using Row=array<double,D>;
using V=vector<double>;
using Tri=array<I,M>;
using Flat=array<double,M>;
constexpr int pairno(int i,int j){return i>=j?i*(i+1)/2+j:j*(j+1)/2+i;}
int parity(int i){return (i>8)+(i>16)+(i>25);}
struct Box{Row c{},r{};};
struct Panel {double r,R,t,T,w,W; int sign;};
struct Bin {array<Tri,4> sample{}; double err=0;};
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

  int panels=0;
  static constexpr int G[3][2]={{410,-83},{90,94},{95,-16}};
  Proof(){
    require(q.spec.t_num==8400 && q.c0.l>rat_i(57,100).h &&
            (q.c1*q.a0-q.a2*q.c0).l>0 && (q.d2-rat_i(1,20)*q.a0).l>0, "row");
  }
  template<int N> struct Node{
    using J=Jet<N>;
    J mass;
    array<J,D> u,v;
  };
  template<int N>
  Node<N> node(Jet<N> R, Jet<N> t, Jet<N> w, int sign) const {
    using J=Jet<N>;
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
    Node<N> n;
    // Each of the four reflection/sign images has this density.
    n.mass=(I(1)/q.pi_v)*(j*expneg_j(T)*sqrt_j(inv));
    J x2=T-I(2)*Y2, y2=I(2)*(X*Y), f=(T-J(I(2)))*q.inv_sqrt2;
    J l2=(sq_j(T)-I(4)*T+J(I(2)))*I(0.5);
    J f5=(sq_j(T)-I(6)*T+J(I(6)))*q.inv_sqrt12;
    auto put=[&](int i,const J& a,const J& b) {
      n.u[i]=a; n.v[i]=b;
      int h=(i<9?8:9);
      n.u[i+h]=-b; n.v[i+h]=a;
    };
    n.u[0]=t*U; n.v[0]=t*V;
    put(1,X,Y); put(2,X,-Y); put(3,X*f,Y*f); put(4,X*f,-(Y*f));
    put(5,(X*x2-Y*y2)*q.inv_sqrt6,(Y*x2+X*y2)*q.inv_sqrt6);
    put(6,X*f5,Y*f5);
    // Only the frequency-two part of a mixed feature conjugates its coefficient.
    for(int k=0;k<2;k++){
      J a=(k?J():T-one)+J(rat_i(G[0][k],1000))+rat_i(G[1][k],1000)*l2;
      J b=(k?J(q.inv_sqrt2):J())+rat_i(G[2][k],1000)*q.inv_sqrt6*(T-J(I(3)));
      n.u[7+k]=a+b*x2; n.v[7+k]=b*y2;
      n.u[15+k]=b*y2; n.v[15+k]=a-b*x2;
    }
    J k1=(one-q.c11_k*f)*q.inv_norm_k1;
    J k3=(f-J(q.c0_xi)-q.c32_k*f5)*q.inv_norm_k3;
    put(17,X*k1,Y*k1); put(18,X*k1,-(Y*k1)); put(19,X*k3,Y*k3);
    I k=q.inv_sqrt_p2, k2=k*q.inv_sqrt2;
    put(20,J(k),J()); put(21,x2*k2,y2*k2); put(22,k*(T-one),J());
    J tmp=k*q.inv_sqrt6*(T-J(I(3)));
    put(23,x2*tmp,y2*tmp); put(24,x2*k2,-(y2*k2)); put(25,l2*k,J());
    return n;
  }
  // Operator bound for the Taylor coefficient of the entire Gram integrand.
  template<int N> double deriv(const Panel& b, int axis) const {
    using J=Jet<N>;
    auto coord=[&](int i,I x) { return axis==i ? J::var(x) : J(x); };
    auto n=node(coord(0,I(b.r,b.R)),coord(1,I(b.t,b.T)),coord(2,I(b.w,b.W)),b.sign);
    array<double,N+1> a{};
    for(int d=0;d<=N;d++){
      double f=0;
      for(int i=0;i<D;i++){
        double x=n.u[i].c[d].abs_hi(),y=n.v[i].c[d].abs_hi();
        f=add_up(f,add_up(mul_up(x,x),mul_up(y,y)));
      }
      a[d]=sqrti(I(f)).h;
    }
    double e=0;
    for(int i=0;i<=N;i++)for(int j=0;j<=N-i;j++)
      e=add_up(e,mul_up(mul_up(a[i],a[j]),n.mass.c[N-i-j].abs_hi()));
    return e;
  }
  void eval(const Panel& b,Bin& bin) const {
    I dt(b.T-b.t), dw(b.W-b.w), h(b.R-b.r);
    for(int z=0;z<4;z++){
      I r=I(b.r)+h*I(z==0?0.0:(z==1?0.25:(z==2?0.75:1.0)));
      auto& g=bin.sample[z];
      for(int l=0;l<4;l++) for(int m=0;m<4;m++){
        I t=I(b.t)+dt*rule.v[l],w=I(b.w)+dw*rule.v[m];
        auto n=node(Jet<0>(r),Jet<0>(t),Jet<0>(w),b.sign);
        I mass=dt*dw*rule.w[l]*rule.w[m]*n.mass.c[0];
        int k=0;
        for(int i=0;i<D;i++){
          I x=n.u[i].c[0]*mass,y=n.v[i].c[0]*mass;
          for(int j=0;j<=i;j++,k++)
            g[k]=g[k]+(x*n.u[j].c[0]+y*n.v[j].c[0]);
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

  void panel(Panel b,Bin& out,double tol,int depth=0){
    require(depth<24,"refinement depth");
    double ht=b.T-b.t,hw=b.W-b.w,hr=b.R-b.r;
    double er=gl(ht,deriv<8>(b,1)),ew=gl(hw,deriv<8>(b,2));
    if(max(er,ew)>tol){
      Panel z=b;
      if(er>ew)z.T=b.t=(b.t+b.T)/2;
      else z.W=b.w=(b.w+b.W)/2;
      panel(z,out,tol,depth+1);
      panel(b,out,tol,depth+1);
      return;
    }
    double ep=div_up(mul_up(pow4(hr),deriv<4>(b,0)),64);
    out.err=add_up(out.err,mul_up(mul_up(ht,hw),add_up(ep,mul_up(5,add_up(er,ew)))));
    panels++;
    eval(b,out);
  }
  // Cubic interpolation at fractions 0, 1/4, 3/4, 1, in the Bernstein basis.
  static I bern(I a,I b,I c,I d,int k){
    if(k==0||k==3) return k==0?a:d;
    if(k==2) {std::swap(a,d);std::swap(b,c);}
    return (I(24)*b-I(8)*c-I(10)*a+I(3)*d)/I(9);
  }

  Tri price(double lo,double hi,int k)const {
    Tri a{};
    for(int i=1;i<D;i++){
      if(i<=16){
        int l=(i-1)%8;
        int ms[6]={460,305,275,275,265,305};
        a[pairno(i,i)]=(l<6?q.p2-rat_i(ms[l],100):q.p1);
        if(l==2)a[pairno(i,i-2)]=I(-1);
        if(l==3)a[pairno(i,i-2)]=rat_i(-6,5);
        if(l==5){
          a[pairno(i,i-5)]=rat_i(3,5);
          a[pairno(i,i-3)]=rat_i(-29,20);
        }
      }else{
        a[pairno(i,i)]=I(1);
        if(i==19||i==28)a[pairno(i,i-2)]=rat_i(9,200);
      }
    }
    int M0[2][2]={{2060,1715},{1715,2870}};
    int d[3][2]={{1790,4690},{2325,1210},{2440,-210}};
    int c[3]={4170,3590,2934},s[3]={48,60,80};
    // A chord of f^2, reduced by a uniform second derivative remainder.
    using J=Jet<2>;
    J r=J::var(I(lo,hi)),u=sq_j(r);
    J y=sq_j(r*(J(q.c0)+u*(J(q.c1)+u*q.c2))*inv_j(J(q.a0)+q.a2*u));
    I err=sq(I(hi)-I(lo))*I(y.c[2].abs_hi())*I(.25);
    for(int i=0;i<2;i++)for(int j=0;j<=i;j++){
      I cost=-rat_i(M0[i][j],10000);
      for(int v=0;v<3;v++){
        cost=cost-(v?q.p2:I(1))*rat_i(G[v][i]*G[v][j],1000000);
        auto cap=[&](double b){
          I x=(sq(q.psi_map(I(b)))-err)/rat_i(s[v],100);
          return I(min(x.l,1.0));
        };
        I clip=(I(3-k)*cap(lo)+I(k)*cap(hi))/I(3);
        cost=cost+(clip-rat_i(c[v],10000))*rat_i(d[v][i]*d[v][j],100000000);
      }
      for(int off:{7,15}){
        auto& e=a[pairno(i+off,j+off)];e=e+cost;
      }
    }
    return a;
  }
  vector<Bin> bins;
  void build(double lo,double hi,int K,int A,double tol){
    double t=0;
    for(int i=1;i<=K+4;i++){
      // The transcendental calls choose grid boundaries only. The coverage
      // checks below treat the returned dyadic numbers as exact inputs.
      auto grid=[](double x){return floor(x*65536+.5)/65536;};
      double T=i<=K?grid((hi+4.8)*pow(double(i)/K,1.65)):grid(hi+4.8+(i-K));
      require(T>t&&T<16,"radial partition");
      for(int sign:{1,-1}){
        double w=0;
        for(int j=1;j<=A;j++){
          double W=(j==A?1:grid(tan(.7853981633974483*(double(j)/A))));
          require(w<W&&W<=1,"angular partition");
          bins.emplace_back();
          panel({lo,hi,t,T,w,W,sign},bins.back(),tol);
          w=W;
        }
      }
      t=T;
    }
    require(t>=hi+8,"tail");
  }
};

double dot(const Vec&x,const Vec&y){double d=0;for(int i=0;i<S;i++)d+=x[i]*y[i];return d;}
void upd(Vec&x,double a,const Vec&y){for(int i=0;i<S;i++)x[i]+=a*y[i];}

// A floating rank factorization is used only to accelerate matrix-vector
// products. For the proof every row residual is bounded separately.
struct Part{
 int n=0,k=0,m=0;
 vector<int> idx;
 V A,B,buf,err;
 void factor(const vector<Flat>& moments,const int* tag,int c,bool verify){
  n=int(moments.size());
  for(int i=0;i<D;i++)for(int j=0;j<=i;j++)
   if((tag[i]^tag[j])==c)idx.push_back(D*i+j);
  m=int(idx.size());
  vector<V> R(m,V(n)),U(m);
  V scale(n,1);
  if(!verify)for(int a=0;a<n;a++)scale[a]=sqrt(max(1.e-30,moments[a][0]));
  for(int i=0;i<m;i++)for(int a=0;a<n;a++)
   R[i][a]=moments[a][pairno(idx[i]/D,idx[i]%D)]/scale[a];
  for(;k<60;k++){
   double best=1.e-27;int j=-1;
   for(int i=0;i<m;i++){
    double u=0;
    for(double x:R[i])u+=x*x;
    if(u>best){best=u;j=i;}
   }
   if(j<0)break;
   V base=R[j];
   double s=1/sqrt(best);
   for(int a=0;a<n;a++){base[a]*=s;B.push_back(base[a]*scale[a]);}
   for(int i=0;i<m;i++){
    double h=0;
    for(int a=0;a<n;a++)h+=base[a]*R[i][a];
    U[i].push_back(h);
    for(int a=0;a<n;a++)R[i][a]-=base[a]*h;
   }
  }
  for(const auto& row:U)A.insert(A.end(),row.begin(),row.end());
  buf.resize(k);err.resize(m);
  if(!verify)return;
  for(int i=0;i<m;i++){
   double e=0;
   int h=pairno(idx[i]/D,idx[i]%D);
   for(int a=0;a<n;a++){
    double l=moments[a][h],u=l;
    for(int p=0;p<k;p++){
     double x=A[i*k+p],y=B[p*n+a];
     l=sub_dn(l,mul_up(x,y));u=sub_up(u,mul_dn(x,y));
    }
    e=add_up(e,max(-l,u));
   }
   err[i]=e;
  }
 }
 void certified(const double*src,Tri& out)const{
  array<I,60> v{};
  double b=0;
  for(int a=0;a<n;a++)b=max(b,dabs(src[a]));
  for(int p=0;p<k;p++){
   double l=0,u=0;
   for(int a=0;a<n;a++){
    l=add_dn(l,mul_dn(B[n*p+a],src[a]));
    u=add_up(u,mul_up(B[n*p+a],src[a]));
   }
   v[p]=I(l,u);
  }
  for(int i=0;i<m;i++){
   double e=mul_up(b,err[i]);I x(-e,e);
   for(int p=0;p<k;p++)x=x+I(A[i*k+p])*v[p];
   out[pairno(idx[i]/D,idx[i]%D)]=x;
  }
 }
 void forward(const Mat&X,double* dst){
  fill(buf.begin(),buf.end(),0);
  for(int j=0;j<m;j++){double x=X[idx[j]];for(int p=0;p<k;p++)buf[p]+=x*A[j*k+p];}
  fill(dst,dst+n,0);
  for(int p=0;p<k;p++){double x=buf[p];const double*bp=&B[p*n];for(int j=0;j<n;j++)dst[j]+=x*bp[j];}
 }
 void back(const double*src,Mat&X){
  for(int p=0;p<k;p++){double x=0;const double*bp=&B[p*n];for(int j=0;j<n;j++)x+=src[j]*bp[j];buf[p]=x;}
  for(int j=0;j<m;j++){double x=0;for(int p=0;p<k;p++)x+=buf[p]*A[j*k+p];X[idx[j]]=x;}
 }
};
// Fast proposal filter. Only positive(Tri) below can prove positivity.
bool pd(Mat M){
 for(int i=D-1;i>=0;i--){
  double v=M[D*i+i];if(!(v>1e-14))return false;
  double a=1/v;
  for(int j=0;j<i;j++){
   double x=a*M[D*i+j];
   for(int k=0;k<=j;k++) M[D*j+k]-=x*M[D*i+k];
  }
 }
 return true;
}

bool positive(Tri x){
 for(int i=D-1;i>=0;i--){
  I t=x[pairno(i,i)];
  if(!(t.l>0 && is_finite_d(t.h)))return false;
  I r=inv_pos(t);
  for(int j=0;j<i;j++){
   I s=x[pairno(i,j)]*r;
   for(int k=0;k<=j;k++){
    I& z=x[pairno(j,k)];z=z-s*x[pairno(i,k)];
   }
  }
 }
 return true;
}
void walsh4(V& v,int n){
 for(int j=0;j<n;j++){
  double a=v[j],b=v[n+j],c=v[2*n+j],d=v[3*n+j];
  v[j]=(a+b)+(c+d);v[n+j]=(a-b)+(c-d);v[2*n+j]=(a+b)-(c+d);v[3*n+j]=(a-b)-(c-d);
 }
}
// k-th Bernstein coefficient for the common parameter slab.
struct Checked{
 Tri base{};
 Part part[4];
 V hw;
 void build(Proof& pf,double lo,double hi,int k){
  base=pf.price(lo,hi,k);
  int tags[D];for(int i=0;i<D;i++)tags[i]=parity(i);
  vector<Flat> data(pf.bins.size());
  for(size_t a=0;a<data.size();a++){
   auto& g=pf.bins[a];auto& row=data[a];
   Row er{};er.fill(g.err);
   for(int i=0;i<D;i++)for(int j=0;j<=i;j++){
    int p=pairno(i,j);
    I x=Proof::bern(g.sample[0][p],g.sample[1][p],g.sample[2][p],g.sample[3][p],k);
    row[p]=x.mid();
    double e=(x-I(row[p])).abs_hi();
    er[i]=add_up(er[i],e);if(i!=j)er[j]=add_up(er[j],e);
   }
   // Add the uncertainty to the diagonal in matrix order before
   // scaling by the AM-GM factor of a specific sign and bin.
   for(int i=0;i<D;i++){
    int p=pairno(i,i);row[p]=add_up(row[p],er[i]);
    require(is_finite_d(row[p]),"finite Gram");
   }
   hw.push_back(row[0]);
   for(int i=1;i<D;i++)for(int j=1;j<=i;j++)if(tags[i]==tags[j]){
    int h=pairno(i,j);base[h]=base[h]-I(4)*I(row[h]);
   }
  }
  for(int i=1;i<D;i++){
   int h=pairno(i,i);base[h]=base[h]-I(0x1p-28);
  }
  for(int i=0;i<4;i++)part[i].factor(data,tags,i,true);
 }
 Tri charge(const V& delta,const V& walsh,bool zero)const{
  Tri adj{},z=base;
  for(int i=0;i<4;i++)part[i].certified(&walsh[i*hw.size()],adj);
  I q;
  for(size_t i=0;i<delta.size();i++){
   I d(delta[i]);
   q=q+I(hw[i%hw.size()])*(sq(d)/(zero?I(1):I(1)+d));
  }
  z[0]=-q;
  for(int i=1;i<D;i++)for(int j=0;j<=(zero?0:i);j++){
   int k=pairno(i,j);z[k]=z[k]-adj[k];
  }
  return z;
 }
};

// Numerical choice of projection axes. Neither the eigenvalue estimates
// nor the change of coordinates is used by the interval matrix test.
struct Direction{
 double val;
 int tag;
 Row col{},proj{};
};
vector<Direction> directions(const Mat& P,const Mat& gram){
 vector<Direction> dirs;
 for(int s=0;s<4;s++){
  int o=1;while(parity(o)!=s)o++;
  int d=(s>=2?9:8);
  double H[9][9]{},J[9][9]{},A[9][9]{},U[9][9]{};
  for(int i=0;i<d;i++){
   U[i][i]=1;
   for(int j=0;j<=i;j++){
    double v=P[(o+i)*D+o+j];
    for(int h=0;h<j;h++)v-=H[i][h]*H[j][h];
    H[i][j]=(i==j?sqrt(v):v/H[j][j]);
   }
   for(int j=0;j<=i;j++){
    double x=(i==j?1.:0.);
    for(int h=0;h<i;h++)x-=H[i][h]*J[h][j];
    J[i][j]=x/H[i][i];
   }
  }
  for(int i=0;i<d;i++)for(int j=0;j<d;j++)
   for(int h=0;h<=i;h++)for(int l=0;l<=j;l++)
    A[i][j]+=J[i][h]*J[j][l]*gram[(o+h)*D+o+l];
  for(int step=0;step<500;step++){
   double e=1.e-14;int a=-1,b=-1;
   for(int i=0;i<d;i++)for(int j=0;j<i;j++)
    if(abs(A[i][j])>e){e=abs(A[i][j]);a=i;b=j;}
   if(a<0)break;
   double v=.5*atan2(2*A[a][b],A[a][a]-A[b][b]),c=cos(v),r=sin(v);
   auto rot=[&](double&x,double&y){double e=c*x+r*y;y=c*y-r*x;x=e;};
   for(int i=0;i<d;i++){rot(A[i][a],A[i][b]);rot(U[i][a],U[i][b]);}
   for(int i=0;i<d;i++)rot(A[a][i],A[b][i]);
  }
  for(int j=0;j<d;j++){
   Direction v{A[j][j],s};
   for(int i=0;i<d;i++)for(int h=0;h<d;h++){
    v.col[o+i]+=J[h][i]*U[h][j];
    v.proj[o+i]+=H[i][h]*U[h][j];
   }
   dirs.push_back(v);
  }
 }
 sort(dirs.begin(),dirs.end(),[](auto&x,auto&y){return x.val>y.val;});
 return dirs;
}

struct Solver{
 int n,m;int tag[D]{};
 Part B[4];V mass,wk,lam,tmp;
 Mat G{},Z{};
 Vec Y{},grad{}; Row t{};
 long it=0,total=0,pass=0,inner=0;
 mt19937 gen{82776};normal_distribution<double> gauss;
 void walsh(V&v){
  for(int j=0;j<n;j++){
   double a=v[j],b=v[n+j],c=v[2*n+j],d=v[3*n+j];
   v[j]=(a+b)+(c+d);v[n+j]=(a-b)+(c-d);v[2*n+j]=(a+b)-(c+d);v[3*n+j]=(a-b)-(c-d);
  }
 }
 Mat from(V&v){
  Mat u{};walsh(v);
  for(int i=0;i<4;i++)B[i].back(&v[n*i],u);
  for(int i=1;i<D;i++)for(int j=0;j<i;j++)u[j*D+i]=u[i*D+j];
  return u;
 }

 Checked test[4];
 Row proj[D]{};
 long tried=0,accepted=0;
 Solver(Proof& pf,double lo,double hi,double cut){
  n=int(pf.bins.size());
  for(int i=0;i<4;i++)test[i].build(pf,lo,hi,i);
  Mat P{},R{};
  vector<Flat> data(n);
  Tri price{};
  for(int k=0;k<4;k++){
   auto Q=pf.price(lo,hi,k);
   for(int a=0;a<M;a++)price[a]=price[a]+Q[a]*I((k==0||k==3)?.125:.375);
  }
  for(int j=0;j<D;j++)for(int l=0;l<D;l++)P[D*j+l]=price[pairno(j,l)].mid();
  for(int a=0;a<n;a++){
   auto& g=pf.bins[a];auto& row=data[a];
   for(int j=0;j<D;j++)for(int l=0;l<=j;l++){
    int p=pairno(j,l);
    double x=(4*(g.sample[1][p].mid()+g.sample[2][p].mid())-
                   (g.sample[0][p].mid()+g.sample[3][p].mid()))/6.;
    row[p]=x;
    if(parity(j)==parity(l)){
     R[D*j+l]+=4*x;R[D*l+j]=R[D*j+l];
    }
   }
  }
  auto dirs=directions(P,R);
  // Near zero include one direction in each symmetry class. The
  // numerical eigenvectors determine the boxes, never their validity.
  bool extra=(hi<=.25);
  if(extra){
   for(int a=0;a<4;a++){
    int j=a;
    while(j<D-1&&dirs[j].tag!=a)j++;
    require(j<D-1,"missing symmetry class");
    swap(dirs[a],dirs[j]);
   }
  }
  m=0;
  Row T[D]{};
  T[0][0]=1;
  for(int i=1;i<D;i++){
   auto &v=dirs[i-1];
   T[i]=v.col;proj[i]=v.proj;tag[i]=v.tag;
   if(extra?i<=4:v.val>cut)m++;
   I e;
   for(int j=1;j<D;j++){
    require((parity(j)==tag[i]||proj[i][j]==0) && is_finite_d(proj[i][j]),"pure projection");
    e=e+sq(I(proj[i][j]));
   }
   require(e.l>0&&e.h<=16,"short projection");
  }
  require(m>=0&&m<D,"projection count");
  for(int a=0;a<n;a++){
   double mat[D][D]{};
   for(int i=0;i<D;i++)for(int k=0;k<D;k++)if(T[i][k])
    for(int j=0;j<D;j++)mat[i][j]+=T[i][k]*data[a][pairno(k,j)];
   for(int i=0;i<D;i++)for(int j=0;j<=i;j++){
    double x=0;for(int k=0;k<D;k++)x+=mat[i][k]*T[j][k];
    data[a][pairno(i,j)]=x;
   }
   mass.push_back(max(data[a][0],1.e-50));
  }
  for(int i=0;i<4;i++)B[i].factor(data,tag,i,false);
  wk.resize(4*n,1);lam.resize(4*n);tmp.resize(4*n);G=from(wk);
  printf("b [%.8f,%.8f] bins %d panels %d m %d first",lo,hi,n,pf.panels,m);
  for(int i=0;i<6;i++)printf(" %.5f",dirs[i].val);
  printf(" init %.3f\n",double(clock())/CLOCKS_PER_SEC);
  fflush(stdout);
 }
 Mat dual(const V&reg,double a){
  // reg = delta. Integral endpoint a=0,1
  double q=0;
  for(int k=0;k<4;k++)for(int j=0;j<n;j++){
   int i=k*n+j;double x=reg[i];q+=mass[j]*x*x/(1+a*x);tmp[i]=x;
  }
  Mat z=from(tmp);
  z[0]=-q;
  for(int i=1;i<D;i++){
   z[D*i]=z[i]=-z[i];
   for(int j=1;j<D;j++)z[D*i+j]=(i==j)-G[D*i+j]-a*z[D*i+j];
  }
  return z;
 }
 void forward(const Vec&y){
  Mat X;
  for(int i=0;i<D;i++)for(int j=0;j<=i;j++){
   double x=0;for(int k=0;k<L;k++)x+=y[k*D+i]*y[k*D+j];
   X[D*i+j]=(i==j?1:2)*x;
  }
  for(int i=0;i<4;i++)B[i].forward(X,&wk[n*i]);
  walsh(wk);
  for(int k=0;k<4;k++)for(int j=0;j<n;j++){
   int i=k*n+j;lam[i]=sqrt(mass[j]/max(1e-36,wk[i]))-1;
  }
 }
 void gradient(const Mat&A,const Vec&Y,Vec&g){
  for(int k=0;k<L;k++)for(int i=0;i<D;i++){
   double a=0;for(int j=0;j<D;j++)a+=A[D*i+j]*Y[k*D+j];g[k*D+i]=a;
  }
 }
 // A trial mean and L-1 variation vectors. The last row is a slack
 // coordinate used to keep each projected row inside its own ball.
 double fn(const Box&box,const Vec&x,Vec&gr){
  ++it;Y=x;
  double penalty=0;Row norms{};
  for(int i=1;i<=m;i++){
   double u=0;for(int k=0;k<=L;k++)u+=x[D*k+i]*x[D*k+i];
   double r=box.r[i],s=max(1.e-16,sqrt(u));norms[i]=s;
   penalty+=.15*(s-r)*(s-r);
   for(int k=0;k<L;k++)Y[D*k+i]*=r/s;
   Y[i]+=box.c[i];
  }
  forward(Y);Z=dual(lam,1);gradient(Z,Y,grad);
  double obj=dot(Y,grad)+penalty;
  for(int j=0;j<S;j++)gr[j]=(j%D?2*grad[j]:0);
  for(int i=1;i<=m;i++){
   double s=norms[i],r=box.r[i],u=0;
   for(int k=0;k<L;k++)u+=gr[k*D+i]*x[k*D+i]/s;
   for(int k=0;k<=L;k++){int j=k*D+i;double z=x[j]/s;gr[j]=(gr[j]-u*z)*r/s+.3*z*(s-r);}
  }
  return obj;
 }
 // Limited-memory BFGS proposes multipliers. A failed trial just leads
 // to another trial or to subdivision, with no numerical acceptance.
 double fit(const Box&box,int mx=40){
  constexpr int J=8;
  Vec x{},g{},p{},y{},h{},ds[J]{},dg[J]{};
  double inv[J]{},al[J]{},sc=.65,r2=0;
  x[0]=1;
  for(int i=1;i<=m;i++){
   r2+=box.c[i]*box.c[i]+box.r[i]*box.r[i];
   for(int k=0;k<L;k++)x[k*D+i]=.30*gauss(gen)*min(.1,box.r[i]);
   x[(1+(i-1)%(L-1))*D+i]=min(.06,box.r[i]);
   x[L*D+i]=max(.13*box.r[i],box.r[i]-.06);
  }
  double f=fn(box,x,g);int nr=0;
  for(int it0=0;it0<mx;it0++){
   if(dot(g,g)<1e-12*r2 || (it0>=6&&f<0))break;
   if(it0>=4 && f>0 && it0%3==1){
    for(int i=1;i<=m;i++){
     double a=0;for(int k=0;k<L;k++)a+=grad[k*D+i]*(Y[k*D+i]-(k?0:box.c[i]));
     t[i]=max(0.,-a/(box.r[i]*box.r[i]));
    }
    if(endorse(Z,box,.006))break;
   }
   p=g;int lo=max(0,nr-J);
   for(int q=nr-1;q>=lo;q--){int i=q%J;al[i]=dot(ds[i],p)*inv[i];upd(p,-al[i],dg[i]);}
   for(double &a:p)a*=sc;
   for(int q=lo;q<nr;q++){int i=q%J;upd(p,al[i]-dot(dg[i],p)*inv[i],ds[i]);}
   double d=dot(p,g),step=1,fn1;
   while(true){
    y=x;upd(y,-step,p);fn1=fn(box,y,h);
    if(fn1<=f-1e-4*step*d||step<1e-6)break;
    step*=.5;
   }
   Vec dx=y,dg0=h;upd(dx,-1,x);upd(dg0,-1,g);
   double hess=dot(dx,dg0);
   if(hess>1e-18*r2){int j=nr%J;ds[j]=dx;dg[j]=dg0;inv[j]=1/hess;sc=clamp(hess/dot(dg0,dg0),.035,15.);nr++;}
   x=y;g=h;
   if(abs(f-fn1)<1e-13*r2){f=fn1;break;}f=fn1;
  }
  for(int i=1;i<=m;i++){
   double a=0;for(int k=0;k<L;k++)a+=grad[k*D+i]*(Y[k*D+i]-(k?0:box.c[i]));
   t[i]=max(0.,-a/(box.r[i]*box.r[i]));
  }
  return f;
 }
 bool endorse(const Mat&z,const Box&b,double inc){
  Mat a=z;
  for(int i=1;i<=m;i++){
   double u=t[i]+inc;
   a[D*i+i]+=u;a[D*i]-=u*b.c[i];a[0]+=u*(b.c[i]*b.c[i]-b.r[i]*b.r[i]);
  }
  return pd(a);
 }

 // Only these interval tests may certify a box. The numerical fit
 // proposes delta, nonnegative box multipliers and the split axis.
 bool boxes(const Tri& A,const Box& b,double inc)const{
  Tri z=A;
  for(int j=1;j<=m;j++){
   I s(t[j]+inc);if(!(s.l>=0&&is_finite_d(s.h)))return false;
   z[0]=z[0]+s*(sq(I(b.c[j]))-sq(I(b.r[j])));
   for(int i=1;i<D;i++)if(proj[j][i]){
    I h=s*I(proj[j][i]);
    z[pairno(i,0)]=z[pairno(i,0)]-h*I(b.c[j]);
    for(int l=1;l<=i;l++)if(proj[j][l]){
     int p=pairno(i,l);z[p]=z[p]+h*I(proj[j][l]);
    }
   }
  }
  return positive(z);
 }
 bool certify(const V& raw,const Box& b,bool origin){
  tried++;
  // Dyadic rounding makes the four-element character transform exact.
  V d(4*n);
  for(int i=0;i<4*n;i++){
   if(!is_finite_d(raw[i]))return false;
   d[i]=floor(clamp(raw[i],-.99995,127.)*0x1p24)*0x1p-24;
   if(!(d[i]>-1 && d[i]<=127))return false;
  }
  V w=d;walsh4(w,n);
  for(int k:{0,3,1,2})for(int a=1;a>=(origin?0:1);a--){
   Tri A=test[k].charge(d,w,a==0);
   bool ok=false;
   for(double inc:{0.,.00005,.0003,.001,.003,.006,.012,.02,.035,.06,.10,.20,.4}){
    if(boxes(A,b,inc)){ok=true;break;}
   }
   if(!ok)return false;
  }
  accepted++;
  return true;
 }
 // For ||v|| >= 16 subtract (||v||^2 - 256)/8 from the margin.
 bool outside(){
  V d(4*n,-.75),w=d;walsh4(w,n);
  for(auto& c:test){
   Tri z=c.charge(d,w,false);
   z[0]=z[0]+I(32);
   for(int i=1;i<D;i++)z[pairno(i,i)]=z[pairno(i,i)]-I(.125);
   if(!positive(z))return false;
  }
  return true;
 }
 bool check(const Box&b,bool origin){
  if(!origin){
   for(double f:{1.,.9999,.999,.995,.98,.94}){
    for(int i=0;i<4*n;i++)wk[i]=(1+lam[i])*f-1;
    auto d=dual(wk,1);
    for(double w:{0.,.0001,.001,.005,.02})if(endorse(d,b,w)){
     if(certify(wk,b,false))return true;
     break;
    }
   }
  }else{
   for(int i=0;i<4*n;i++)wk[i]=clamp(lam[i]*2,-.7,.9);
   for(double a:{0.,1.}){
    auto d=dual(wk,a);
    bool ok=false;
    for(double w:{0.,.001,.005,.012,.02,.035,.06,.10,.20})if(endorse(d,b,w)){ok=true;break;}
    if(!ok)return false;
   }
   return certify(wk,b,true);
  }
  return false;
 }
 bool solve(Box b,bool origin,int depth=0){
  total++;
  if(origin)inner++;
  Box a=b;
  if(origin)for(int i=1;i<=m;i++){a.c[i]*=.5;a.r[i]*=.5;}
  double f=fit(a,24);
  if(f>0 && check(b,origin)){pass++;return true;}
  if(f>0 && depth>8){
   f=fit(a,55);
   if(f>0 && check(b,origin)){pass++;return true;}
  }
  if(depth>64 || total>22000){
   printf("FAIL %d at %ld obj %.10g\n",depth,total,f);
   for(int j=1;j<=m;j++)printf(" (%g+-%g t%g)",b.c[j],b.r[j],t[j]);
   puts("");return false;
  }
  int j=1;double best=-1;
  for(int i=1;i<=m;i++){
   double q=0;for(int k=1;k<L;k++)q+=Y[k*D+i]*Y[k*D+i];
   q=t[i]*q+(origin?.01:.001)*b.r[i]*b.r[i];
   if(q>best){best=q;j=i;}
  }
  // Reject any split not exactly representable.
  I left=I(b.c[j])-I(b.r[j]) * I(.5), right=I(b.c[j])+I(b.r[j])*I(.5);
  if(left.l!=left.h||right.l!=right.h||!(b.r[j]>0x1p-80))return false;
  b.r[j]*=.5;b.c[j]=left.l;
  if(!solve(b,origin,depth+1))return false;
  b.c[j]=right.l;return solve(b,origin,depth+1);
 }
 bool trial(double R,double radius){
  if(!outside()){puts("outside failed");return false;}
  if(!m){
   for(auto& c:test){Tri z=c.base;z[0]=I(1);if(!positive(z))return false;}
   return true;
  }
  bool pos[D]{};int k=0;
  for(int j:{3,2,1})for(int i=1;i<=m;i++)if(tag[i]==j){if(k++<2)pos[i]=true;break;}
  // The small shell uses the two endpoint tests for radial segments.
  // In each shell select the first projection exceeding its lower radius.
  for(bool origin:{true,false}){
   double r=origin?radius:R,stop=origin?.5*radius:radius;Box b{};
   for(int i=1;i<=m;i++){b.r[i]=pos[i]?.5*r:r;b.c[i]=pos[i]?.5*r:0;}
   for(int i=1;i<=m;i++){
    Box a=b;a.r[i]=.5*(r-stop);a.c[i]=.5*(r+stop);
    if(!solve(a,origin))return false;
    if(!pos[i]){a.c[i]*=-1;if(!solve(a,origin))return false;}
    b.r[i]=pos[i]?.5*stop:stop;b.c[i]=pos[i]?.5*stop:0;
   }
   printf("stage %d totals %ld passed %ld iter %ld tries %ld time %.3f\n",origin,total,pass,it,tried,double(clock())/CLOCKS_PER_SEC);
   fflush(stdout);
  }
  return true;
 }
};

}
int main(int argc,char**argv){
 using namespace support;
 enforce_fe_upward();
 auto pf=make_unique<Proof>();
 if(argc!=4)return 2;
 int index=stoi(argv[1]),step=stoi(argv[2]),fine=stoi(argv[3]);
 require(index>=0&&index<12288&&step>0&&step<=12288-index&&fine>=0&&fine<=3,"slab");
 double lo=index/4096.,hi=(index+step)/4096.;
 pf->build(lo,hi,24+fine*4,14+fine*2,0x1p-22);
 auto s=make_unique<Solver>(*pf,lo,hi,.974);
 bool ok=s->trial(64.,.015625);
 if(ok)printf("CERT %d %d %d %ld %.2f\n",index,step,fine,s->pass,double(clock())/CLOCKS_PER_SEC);
 return ok?0:1;
}
