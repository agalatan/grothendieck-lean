// A correction for the positive radial part. Agent-ID: codex-4db8 (#1289).
// Run signs.py to supply the quadrature kernel and homogeneous price.
#include "core_gram.inc"

namespace support {
#include "core_price.inc"
#include "signs_fit.inc"

bool check5(Proof& pf,double lo,double hi,const vector<Choice>& opts,const Projection& P) {
  require(opts.size()==pf.bins.size(),"count");
  array<Tri,4> F;
  for(int i=0;i<5;i++){
    I diag,off;
    for(int l=1;l<D;l++) if(parity(l)!=max(i-1,0))
      require(P[i][l]==0,"row character");
    for(int j=0;j<5;j++){
      I t;
      for(int l=1;l<D;l++)t=t+I(P[i][l])*I(P[j][l]);
      if(i==j)diag=t; else off=off+I(t.abs_hi());
    }
    require((diag-off).l>rat_i(97,100).h && (diag+off).h<1,"map spectrum");
  }
  for(int k=0;k<4;k++){
    F[k]=tilted_price(pf.q,lo,hi,k,rat_i(3,4));
    F[k][0]=F[k][0]-I(0x1p-10);
    for(int i=1;i<D;i++){
      I& x=F[k][pairno(i,i)];
      x=x-I(0x1p-28)-I(0x1p-7);
      for(int j=1;j<=i;j++)for(const auto& row:P){
        I& y=F[k][pairno(i,j)];
        y=y+I(2)*I(row[i])*I(row[j]);
      }
    }
  }
  for(size_t h=0;h<opts.size();h++){
    const auto& g=pf.bins[h];const auto& o=opts[h];
    require(o.delta>=0&&is_finite_d(o.delta),"delta");
    for(int i=9;i<D;i++) require(is_finite_d(o.m[i]),"finite slope");
    // All four signed charges together are nonnegative. Replace q
    // only in the common denominator by its lower endpoint.
    I d(o.delta),r=I(4)/(I(1)+d*pf.q.psi_map(I(lo)));
    I t;
    for(int j=1;j<=3;j++){
      require(o.chosen[j]>=0&&o.chosen[j]<1,"fraction");
      t=t+I(o.chosen[j])/(I(1)-I(o.chosen[j]));
    }
    require(t.h<1,"total");
    I penalty=t/(I(1)-t);
    auto gram=[&](int i,int j,int k) {
      int p=pairno(i,j);
      return Proof::bern(g.sample[0][p],g.sample[1][p],g.sample[2][p],g.sample[3][p],k);
    };
    // Choose a single bound for the whole bin, across all four controls.
    // Where c stays positive, use the convex quadratic-over-linear
    // function. Otherwise use B^2/c <= A as a matrix inequality.
    bool direct=true;
    for(int k=0;k<4;k++)if(gram(0,0,k).l<=5*g.err)direct=false;
    for(int k=0;k<4;k++){
      I e(g.err),c=gram(0,0,k),u=c+e;
      array<I,D>B{};
      for(int i=1;i<D;i++)B[i]=gram(i,0,k);
      auto& H=F[k];
      H[0]=H[0]-r*(I(1)+penalty)*sq(d)*u;
      for(int i=1;i<=8;i++)H[pairno(i,0)]=H[pairno(i,0)]+
            r*(I(1)+penalty)*d*(direct?B[i]+I(-e.h,e.h):B[i]);
      for(int i=1;i<D;i++)for(int j=1;j<=i;j++)if(parity(i)==parity(j)){
        int z=parity(i);
        I a=gram(i,j,k);if(i==j)a=a+e;
        if(!z) {
          // A + penalty * B^2/c. In the direct case B has a separate
          // entrywise error allowance. Otherwise (1+penalty) multiplies
          // the full upper Gram, including the q terms above.
          if(direct) a=a+penalty*(B[i]+I(-e.h,e.h))*(B[j]+I(-e.h,e.h))/(c-e);
          else a=(I(1)+penalty)*a;
        }else{
          // Replace B^2/c from below by 2mB-cm^2. The charge is a
          // nonnegative combination of two upper Gram pullbacks.
          I m(o.m[i]),n(o.m[j]);
          a=a+I(o.chosen[z])*(m*n*u-B[i]*n-B[j]*m);
        }
        int p=pairno(i,j);H[p]=H[p]-r*a;
      }
    }
  }
  for(const auto& H:F) if(!positive(H))return false;
  return true;
}

void certify(int j,int step,int fine) {
  int K=24+4*fine,A=14+2*fine;
  double lo=j/64.,hi=(j+step)/64.;
  Proof pf;
  pf.build(lo,hi,K,A,0x1p-22);
  for(double scale:{.04,.05,.06,.03,.02,.07,.01,0.}){
    vector<Choice> opts;
    auto P=fit(pf,lo,hi,K,A,scale,opts);
    if(!check5(pf,lo,hi,opts,P))continue;
    printf("FIVE %d %d\n",j,j+step);
    for(const auto& row:P){
      for(int l=1;l<D;l++)printf("%a%c",row[l],l==D-1?'\n':' ');
    }
    fflush(stdout);
    return;
  }
  require(false,"no verified map on slab");
}
} // namespace support

int main(){
  using namespace support;
  enforce_fe_upward();
  for(int j=0;j<60;){
    bool narrow=38<=j && j<46;
    int step=narrow ? 1 : 2;
    certify(j,step,narrow ? 4 : 3);
    j+=step;
  }
}
