// Conditional entropy envelopes, P14. Agent-ID: codex-4db8, #1273.
#define main h8gen_original_main
#include "../h8-general-g80-gemini-41f5/certify_h8_general.cpp"
#undef main
using namespace h8gen;
namespace packets {
I rat(int x) {return rat_i(x,1000);}
I sym(double a) { return I(-a,a); }
constexpr int D=8;
struct B {
  I c[D+1][D+1]{};
  B()=default;
  explicit B(I x) {c[0][0]=x;}
  I& val() {return c[0][0];}
};
#define EACH for(int i=0;i<=D;i++) for(int j=0;j<=D-i;j++)
#define TRI for(int n=0;n<=D;n++) for(int i=0;i<=n;i++) if(int j=n-i;true)
B operator+(const B&a,const B&b) {B z; EACH z.c[i][j]=a.c[i][j]+b.c[i][j];return z;}
B operator-(const B&a,const B&b) {B z; EACH z.c[i][j]=a.c[i][j]-b.c[i][j];return z;}
B operator*(I a,const B&b) {B z; EACH z.c[i][j]=a*b.c[i][j];return z;}
I prod(const B&a,const B&b,int i,int j) {
  I z; for(int x=0;x<=i;x++)for(int y=0;y<=j;y++) z=z+a.c[x][y]*b.c[i-x][j-y];return z;
}
B operator*(const B&a,const B&b){B z; EACH z.c[i][j]=prod(a,b,i,j);return z;}
B inv(B a) {
  B z; I f=inv_pos(a.val());a.val()=I(0);z.val()=f;
  TRI if(n)z.c[i][j]=-f*prod(a,z,i,j);
  return z;
}
B et(const B&a) {
  B z;z.val()=expneg(a.c[0][0]);
  B b; EACH b.c[i][j]=-I(i+j)*a.c[i][j];
  TRI if(n)z.c[i][j]=prod(b,z,i,j)/I(n);
  return z;
}
using Col=std::array<B,12>;
using J=Jet<4>;
using Raw=std::array<std::array<J,4>,12>;
using Vec=std::array<J,21>;
struct Core {
  RowCtx q{G80_ROWS[8]}; I d=q.a2-q.d2;
  I L[6][6]{}, scale[6], h0,h2, ML[2][2]{};
  // Each transform row contains the rate and 21 signed coefficients.
  std::array<I,33> tau;
  std::array<std::array<I,21>,33> coeff;
  Core() {
    std::ifstream f("transforms.txt");
    for(int i=0;i<33;i++) {
      int64_t n=0; f>>n; tau[i]=rat_i(n,100000000000LL);
      for(I& x:coeff[i]) {f>>n;x=rat_i(n,100000000000LL);}
      require(bool(f)&&tau[i].l>0,"transform data");
    }
    const I k(-1), l=rat(670), h=rat(600), j=rat(-1450);
    I m0=rat(4600),m1=rat(3050),m2=rat(2750),m4=rat(2650),m5=rat(3050);
    I a=q.p2-m0, c=q.p2+q.p1-m2, det=a*c-sq(k);
    h0=(k*j-c*h)/det; h2=(k*h-a*j)/det;
    I t2=m2-I(2)*k*l-(q.p1+q.p2-m0)*sq(l);
    I t3=m2+rat(2400)*l-(q.p1+q.p2-m1)*sq(l);
    I t5=m5-h0*h-h2*j;
    I price[6]={m0,m1,t2,t3,m4,t5},gamma[6]={I(1.5),I(.75),I(.75),I(.375),I(.375),I(.5)};
    I rho=rat(237),r0=sqrti(I(1)-sq(rho));
    I C[4][2]={{rat(917),rat(-4)},{rat(-217),rat(-720)},{rat(-156),rat(-640)},{rat(-268),rat(-221)}};
    I P[6][6]{},A[6][6]{};
    for(int u=0;u<6;u++) {
      scale[u]=sqrti(gamma[u]/price[u]);
      P[u][0]=I(u==0);P[u][1]=(I(u==5)-rho*P[u][0])/r0;
      for(int i=0;i<4;i++) P[u][2+i]=I(u==1+i)-C[i][0]*P[u][0]-C[i][1]*P[u][1];
    }
    I g[4];
    for(int i=0;i<4;i++)g[i]=I(1)-sq(C[i][0])-sq(C[i][1]);
    I o=-C[2][0]*C[3][0]-C[2][1]*C[3][1],dd=g[2]*g[3]-sq(o);
    require(dd.l>0&&g[2].l>0,"joint pivot");
    for(int u=0;u<6;u++)for(int v=0;v<=u;v++) {
      I m=P[u][0]*P[v][0]+P[u][1]*P[v][1];
      for(int i=0;i<2;i++)m=m+P[u][i+2]*P[v][i+2]/g[i];
      A[u][v]=m+(P[u][4]*P[v][4]*g[3]+P[u][5]*P[v][5]*g[2]-o*(P[u][4]*P[v][5]+P[u][5]*P[v][4]))/dd;
      for(int k=0;k<v;k++)A[u][v]=A[u][v]-L[u][k]*L[v][k];
      L[u][v]=u==v?sqrti(A[u][v]):A[u][v]/L[v][v];
    }
    ML[0][0]=sqrti(rat(206)); ML[1][0]=rat_i(1715,10000)/ML[0][0];
    ML[1][1]=sqrti(rat(287)-sq(ML[1][0]));
  }
  I solve(I v,I Y) const {
    auto range=[&](double x) {
      I g=q.g_eval(I(x)+Y), a=q.a0+I(x)*q.a2+q.d2*Y;
      return I(x)*sq(g)/(sq(a)+sq(d)*I(x)*Y);
    };
    double hi=1;
    while (range(hi).l<=v.h) hi*=2;
    double m=0,l=0,h=hi;
    for(int i=0;i<46;i++){m=(l+h)*.5;if(range(m).h<v.l)l=m;else h=m;}
    double lo=l;h=hi;
    for(int i=0;i<46;i++){m=(l+h)*.5;if(range(m).l>v.h)h=m;else l=m;}
    return I(lo,h);
  }
  // Taylor coefficients in (v,y). At total order n the unknown coefficient
  // of X enters X*g^2 - v*R linearly with multiplier fx.
  bool terms(I v,I y,Col& out) const {
    B Y(sq(y));Y.c[0][1]=I(2)*y;Y.c[0][2]=I(1);
    B X(solve(v,Y.val())),T=X+Y;
    B g(q.g_eval(T.val())),g2(sq(g.val())),a(q.a0+q.a2*X.val()+q.d2*Y.val());
    B R(sq(a.val())+sq(d)*X.val()*Y.val());
    I fx=g2.val()+I(2)*X.val()*g.val()*(q.c1+I(2)*q.c2*T.val())-v*(I(2)*q.a2*a.val()+sq(d)*Y.val());
    if(fx.l<=0)return false;
    auto layer=[&](int i,int j){
      T.c[i][j]=X.c[i][j]+Y.c[i][j];
      g.c[i][j]=q.c1*T.c[i][j]+q.c2*prod(T,T,i,j);
      g2.c[i][j]=prod(g,g,i,j);
      a.c[i][j]=q.a2*X.c[i][j]+q.d2*Y.c[i][j];
      R.c[i][j]=prod(a,a,i,j)+sq(d)*prod(X,Y,i,j);
    };
    TRI if(n) {
      layer(i,j);
      X.c[i][j]=(v*R.c[i][j]+(i?R.c[i-1][j]:I(0))-prod(X,g2,i,j))/fx;
      layer(i,j);
    }
    B P; EACH if(i+j<D)P.c[i][j]=I(i+1)*X.c[i+1][j];
    B m=a*a-sq(d)*(X*Y), Rinv=inv(R), C=(m+I(2)*d*(Y*a))*Rinv;
    B l=q.inv_sqrt2*(T-B(I(2))),l5=q.inv_sqrt12*(T*T-I(6)*T+B(I(6)));
    B last=q.inv_sqrt6*((X-I(3)*Y)*m+I(2)*d*(Y*(I(3)*X-Y)*a))*Rinv;
    B fa=a*g*Rinv,fb=((X-Y)*a+I(2)*d*(X*Y))*g*Rinv;
    B base=I(2)*(et(T)*P);
    out={base,base*C,base*l,base*(C*l),base*last,base*l5,base*g,
         base*fa*(T-B(I(1))),q.inv_sqrt2*(base*fb),base*fa,
         I(.5)*(base*fa*(T*T-I(4)*T+B(I(2)))),q.inv_sqrt6*(base*fb*(T-B(I(3))))};
    return true;
  }
  // Integrate the cubic Taylor terms about the midpoint exactly in y.
  // The coefficients of total degree four use the entire box for the remainder.
  bool integrate(I v,int n,Raw& raw)const {
    I ry(.5/n),weights[5]; I w(1);
    for(int k=0;k<=4;k++){weights[k]=w/I(k+1);w=w*ry;}
    for(int l=0;l<12*n;l++) {
      I y(double(l)/n,double(l+1)/n);
      Col mid,box;
      if(!terms(v,y,box)||!terms(I(v.mid()),I(y.mid()),mid)) return false;
      for(int k=0;k<12;k++)for(int j=0;j<=(k<7?2:3);j++) {
        for(int i=0;i<=4;i++) {
          I a;
          for(int b=0;b<=4-i;b++) {
            if(i+b==4) {
              I f=box[k].c[i+j][b];
              a=a+weights[b]*(b%2?sym(f.abs_hi()):f);
            } else if(b%2==0)a=a+weights[b]*mid[k].c[i+j][b];
          }
          for(int b=1;b<=j;b++)a=a*I(i+b);
          auto& f=raw[k][j].c[i]; f=f+a*I(1./n);
        }
      }
    }
    return true;
  }
  // Nine transformed profiles at each endpoint of u, then the three offsets.
  // For the two odd columns compare (2v d/dv + 3) on both sides.
  Vec forms(const Raw&R,I v)const {
    auto vmul=[&](J x) {
      J p=J::var(I(v.mid()))*x;
      p.c[4]=x.c[3]+v*x.c[4];
      return p;
    };
    Vec out;
    J D0=I(3)*R[0][1]+I(2)*vmul(R[0][2]);
    J D2=I(3)*R[2][1]+I(2)*vmul(R[2][2]);
    J D5=I(3)*R[5][1]+I(2)*vmul(R[5][2]);
    out[18]=rat(3)*D0;out[19]=rat_i(105,100000)*D2;out[20]=rat_i(9,10000)*D5;
    for(int t=0;t<=1;t++){
      int o=9*t;I u=rat_i(676*t,10000);
      out[o]=-R[6][1]+(rat(280)*u-rat(19))*D0+(rat_i(675,100000)-rat(140)*u)*D2+
                      (rat_i(84,10000)-rat(170)*u)*D5;
      J A[6];
      for(int i=0;i<6;i++)A[i]=R[i][0]+I(.5)*vmul(R[i][1])-I(.75)*u*R[i][1]-I(.5)*u*vmul(R[i][2]);
      A[5]=A[5]+h0*A[0]+h2*A[2];
      A[2]=A[2]+rat(670)*A[0];A[3]=A[3]+rat(670)*A[1];
      for(int j=0;j<6;j++)for(int i=j;i<6;i++)out[o+1+j]=out[o+1+j]+(L[i][j]*scale[i])*A[i];
      J Z[5];
      for(int i=0;i<5;i++){
        auto&r=R[7+i];
        Z[i]=I(4)*r[1]+I(2)*vmul(r[2])-I(3)*u*r[2]-I(2)*u*vmul(r[3]);
      }
      J p=Z[0]+rat(410)*Z[2]+rat(90)*Z[3]+rat(95)*Z[4];
      J z=Z[1]-rat(83)*Z[2]+rat(94)*Z[3]-rat(16)*Z[4];
      J f=inv_pos(ML[0][0])*p;
      out[o+7]=sqrti(I(.1875))*f;
      out[o+8]=(sqrti(I(.1875))/ML[1][1])*(z-ML[1][0]*f);
    }
    return out;
  }
  Vec fit(I v) const {
    Vec ans;
    for(int i=0;i<33;i++) {
      J e=expneg_j(tau[i]*J::var(I(v.mid()))),m=expneg_j(tau[i]*J::var(v));
      J p=(J(I(3))-I(2)*tau[i]*J::var(I(v.mid())))*e;
      p.c[4]=((J(I(3))-I(2)*tau[i]*J::var(v))*m).c[4];
      e.c[4]=m.c[4];
      for(int k=0;k<21;k++)ans[k]=ans[k]+coeff[i][k]*((k<18&&k%9>=7)?p:e);
    }
    return ans;
  }
  double bound(I v,int n,bool debug=false) const {
    Raw raw{};
    if(!integrate(v,n,raw))return 1e30;
    auto f=forms(raw,v),p=fit(v);
    I t=v-I(v.mid());double worst=0;
    for(int k=0;k<21;k++){
      J s=f[k]-p[k];I z;
      for(int j=4;j>=0;j--)z=z*t+s.c[j];
      bool odd=k<18&&k%9>=7;
      if(odd)z=z*sqrti(I(1)+v);
      double tol=odd?.0019:(k>=18?.000009:(k%9==0?.00006:.00025));
      worst=std::max(worst,z.abs_hi()/tol);
      if(debug)std::cerr<<"k "<<k<<" f0 "<<f[k].c[0].mid()<<" p0 "<<p[k].c[0].mid()
        <<" err "<<z.abs_hi()<<" factor "<<z.abs_hi()/tol<<"\n";
    }
    return worst;
  }
};
}
void verify_transforms() {
  packets::Core p;
  require(p.q.spec.t_num==8400,"row index");
  // For the omitted y tail, the Python check bounds each raw derivative
  // times (1+v)^2 by 10^-12. Both sqrt(1+v) and v sqrt(1+v) fit this weight.
  packets::Raw tail{};
  for(auto& row:tail)for(auto& x:row)x.c[0]=packets::sym(0x1p-39);
  auto err=p.forms(tail,I(1));
  for(auto& x:err)require(x.c[0].abs_hi()<0x1p-25,"integrated y tail");
  // The same estimate applies on the entire v tail. Each exponential
  // envelope (including its differentiated version) decreases from here.
  const I stop(65536);
  for(int k=0;k<21;k++) {
    I total;
    for(int i=0;i<33;i++) {
      I z=p.tau[i]*stop;
      require(z.l>3,"tail monotonicity");
      total=total+abs_iv(p.coeff[i][k])*expneg(z)*(I(3)+I(2)*z)*sqrti(I(1)+stop);
    }
    require(total.h<0x1p-25,"outer transform");
  }
  long long count=0; double worst=0;
  auto visit=[&](auto&self,I x,int n)->void {
    auto z=p.bound(x,n);
    if(z<.99){count++; worst=std::max(worst,z);return;}

    if(n>=128 && x.h-x.l<.0005*(1+x.l)) {
      p.bound(x,n,true);throw std::runtime_error("fit");
    }
    int next=(x.h-x.l)*n<0.7*(1+x.l)&&n<128?n*2:n;
    self(self,I(x.l,x.mid()),next);self(self,I(x.mid(),x.h),next);
  };
  for(int j=0;j<=16;j++){
    int grid=j==0?64:(j<=2?64:(j==3?48:(j==4?32:16)));
    int n=j<=3?32:(j<=5?16:8);
    double b=j==0?0:double(1<<(j-1)),h=((1<<j)-b)/grid;
    for(int k=0;k<grid;k++)visit(visit,I(b+h*k,k+1==grid?double(1<<j):b+h*(k+1)),n);
    std::cout<<"checked through "<<(1<<j)<<" cells "<<count<<" max "<<worst<<"\n"<<std::flush;
  }
}

#undef EACH
#undef TRI
namespace tilts {
using Box=std::array<I,4>;
using Vec=std::array<I,14>;
struct Data {Vec y{};std::array<Vec,4> dy{};};
I rat(int x){return rat_i(x,1000);}
I pos(I a){return I(std::max(0.,a.l),std::max(0.,a.h));}
I intersect(I a,I b){return I(std::max(a.l,b.l),std::min(a.h,b.h));}
struct Verify {
  I tau[33],c[33][14],diff[33][14];
  int bb[3][5]={{310,600,760,940,5000},{165,490,695,895,5000},{210,560,780,980,5000}};
  int mm[5]={31000,10000,4000,580,0};
  I maxu=rat_i(676,10000);
  long long calls=0,passed=0;
  Verify(){
    std::ifstream f("transforms.txt");
    for(int i=0;i<33;i++){
      long long n=0;I a[21];f>>n;tau[i]=rat_i(n,100000000000LL);
      for(I& x:a){ f>>n;x=rat_i(n,100000000000LL); }
      require(bool(f)&&tau[i].l>0,"transform data");
      for(int k=0;k<14;k++) {
        int j=k<7?k:(k<10?k+11:7+k%2);
        c[i][k]=a[j];diff[i][k]=j>=18?I(0):a[j+9]-a[j];
      }
    }
  }
  // Evaluate the tilted Gaussian means for x, u/u_max, r^3 and (Re L)^2/x.
  // Entries 0..6 are W and the six even profiles, 7..9 the offsets and
  // 10..13 the two pairs of coefficients of Re L and Im L.
  template<bool grad>
  Data eval(const Box& domain) const {
    auto [x,a,b,d]=domain;
    const I u=maxu*a,one(1);
    Data T;
    for(int i=0;i<33;i++){
      I t=tau[i],h=u*t*I(.5);
      I p=inv_pos(one+h*(one-b)),q=inv_pos(one+h*(one+b)),s=inv_pos(one+I(2)*h);
      I pd=p*q*I(2)*h*b,z=intersect(q+pd*d,p-pd*(one-d));
      I H=expneg(z*x*t)*sqrti(p*q*s);
      I vp[4],vq[4],vh[4];
      if constexpr(grad){
        vp[0]=vq[0]=vp[3]=vq[3]=I(0);
        vp[1]=-I(.5)*maxu*t*(one-b)*p;vq[1]=-I(.5)*maxu*t*(one+b)*q;
        vp[2]=h*p;vq[2]=-h*q;
        I P=I(.5)-t*x*d*p,Q=I(.5)-t*x*(one-d)*q;
        vh[0]=-t*z;vh[3]=-t*x*pd;
        vh[1]=vp[1]*P+vq[1]*Q-I(.5)*maxu*t*s;
        vh[2]=vp[2]*P+vq[2]*Q;
      }
      for(int k=0;k<14;k++){
        I f=k<10?H:(k<12?H*p:H*q);
        I g=f*(c[i][k]+a*diff[i][k]);
        T.y[k]=T.y[k]+g;
        if constexpr(grad){
          for(int j=0;j<4;j++)T.dy[j][k]=T.dy[j][k]+g*(k<10?vh[j]:vh[j]+(k<12?vp[j]:vq[j]));
          T.dy[1][k]=T.dy[1][k]+f*diff[i][k];
        }
      }
    }
    return T;
  }
  I normK(const Vec& v,I d)const {
    I P=sq(v[10])+sq(v[11]),Q=sq(v[12])+sq(v[13]);
    return intersect(d*P+(I(1)-d)*Q,Q+d*(P-Q));
  }
  // Enclose first the individual means and then the signed scalar slack
  // by the mean value theorem. The comparison errors are paid separately.
  void verify(int row,int line,Box box,int depth=0){
    ++calls;
    Box mid,rad;
    for(int j=0;j<4;j++){mid[j]=I(box[j].mid());rad[j]=box[j]-mid[j];}
    Data cen=eval<false>(mid),all=eval<true>(box);
    auto& p=cen.y; auto& v=all.y;
    for(int k=0;k<14;k++){
      I a=p[k];
      for(int j=0;j<4;j++)a=a+all.dy[j][k]*rad[j];
      v[k]=intersect(v[k],a);
    }
    I m=rat(mm[line]),b=rat(bb[row][line]),x=box[0],d=box[3];
    I price=b+m*x;
    I w=intersect(x/price,I((I(x.l)/(b+m*I(x.l))).l,(I(x.h)/(b+m*I(x.h))).h));
    I w0=mid[0]/(b+m*mid[0]),wk=normK(v,d);
    I lower=p[0]+rat_i(9,10000)-w0*normK(p,mid[3]);
    I err=rat_i(143,100000),eps=rat_i(26,100000);
    for(int i=1;i<=6;i++)lower=lower-sq(p[i])-eps*(I(2)*abs_iv(v[i])+eps);
    for(int i=7;i<=9;i++)lower=lower-abs_iv(v[i]);
    lower=lower-(I(2)*err*sqrti(pos(x*wk))+sq(err))/price;
    double best=-1;int who=0;
    for(int j=0;j<4;j++){
      auto& h=all.dy[j];
      I a=h[0];
      for(int k=1;k<=6;k++)a=a-I(2)*v[k]*h[k];
      I l=v[10]*h[10]+v[11]*h[11],r=v[12]*h[12]+v[13]*h[13];
      I dk=I(2)*(d*l+(I(1)-d)*r);
      if(j==3)dk=dk+sq(v[10])+sq(v[11])-sq(v[12])-sq(v[13]);
      a=a-w*dk;
      if(j==0)a=a-b*wk/sq(price);
      I delta=a*rad[j];
      lower=lower+delta;
      double score=delta.abs_hi()+.012*rad[j].abs_hi()/(1+(j==0?x.l:0))*std::min(1.,.04/(.01+x.l));
      if(score>best){best=score;who=j;}
    }
    if(lower.l>0){passed++;return;}
    if(depth>65||calls>1200000||!(box[who].l<mid[who].l&&mid[who].l<box[who].h)){
      std::cerr<<"inconclusive "<<row<<" "<<line<<" "<<depth<<" lower "<<lower.l<<" "<<lower.h<<" w "<<w.mid()<<"\n";
      for(auto z:box)std::cerr<<z.l<<".."<<z.h<<" ";
      std::cerr<<"\n";
      throw std::runtime_error("budget");
    }
    Box right=box;box[who].h=right[who].l=mid[who].l;
    verify(row,line,box,depth+1);verify(row,line,right,depth+1);
  }
  void run(int row,int line){
    I a=rat(40)/maxu;
    I b=rat(512);
    auto crossing=[&](int i){return rat_i(bb[row][i+1]-bb[row][i],mm[i]-mm[i+1]);};
    double l=line==0?0:crossing(line-1).l,h=line==4?2048:crossing(line).h;
    Box box{I(l,h),row==0?I(0,a.h):I(a.l,1),row==0?I(0,1):(row==1?I(0,b.h):I(b.l,1)),I(0,1)};
    auto old=passed;
    while(l<h){
      auto hi=std::min(h,l*1.25+.0125);
      box[0]=I(l,hi);
      verify(row,line,box);
      l=hi;
    }
    std::cout<<row<<" "<<line<<" boxes "<<passed-old<<" total "<<calls<<"\n"<<std::flush;
  }
};
}
int main(){
  enforce_fe_upward();
  tilts::Verify V;
  for(int row=0;row<3;row++)for(int line=0;line<5;line++)V.run(row,line);
  // For x >= 2048 bound every transform by absolute values. Both
  // exp(-lambda*x) and sqrt(x)*exp(-lambda*x) decrease on this range.
  I start(2048);
  for(int k=0;k<14;k++) {
    I cap;
    for(int i=0;i<33;i++) {
      I t=V.tau[i],r=t/(I(1)+V.maxu*t);
      require((r*start).l>1,"x tail monotonicity");
      cap=cap+expneg(start*r)*abs_iv(V.c[i][k]+I(0,1)*V.diff[i][k]);
    }
    if(k>=10)cap=cap*sqrti(start);
    require(cap.h<0x1p-14,"outer conditional mean");
  }
  I e(0x1p-14);
  require((rat_i(9,10000)-I(4)*e-I(6)*sq(e+rat_i(26,100000))-
           sq(I(2)*e+rat_i(143,100000))/I(5)).l>0,"outer conditional budget");
  verify_transforms();
}
