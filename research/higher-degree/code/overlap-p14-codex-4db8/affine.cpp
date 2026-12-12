// A ball in the eight fixed projections. Agent-ID: codex-4db8 (#1289).
// Run affine.py for the interval quadrature, homogeneous price and map.
#include "core_gram.inc"

namespace support {
#include "core_price.inc"
#include "core_map.inc"

using Full = array<I,D*D>;
using Slope = array<Tri,8>;

// Factor the eight outer diagonal blocks of the arrowhead matrix.
// All T have zero first row and column. The q row of xy can become
// nonzero during elimination, so only its q COLUMN can be skipped.
bool matrix_ball(const Tri& F, const Slope& T, I radius) {
  Tri out=F;
  for (const auto& t:T) {
    Tri a=F;
    Full xy{};
    for (int i=1; i<D; ++i) for (int j=1; j<D; ++j)
      xy[D*i+j]=radius*t[pairno(i,j)];
    for (int i=D-1; i>=0; --i) {
      I pivot=a[pairno(i,i)];
      if (!(pivot.l>0 && is_finite_d(pivot.h))) return false;
      I inv=inv_pos(pivot);
      for (int j=0; j<i; ++j) {
        I mult=a[pairno(i,j)]*inv;
        for (int k=0; k<=j; ++k)
          a[pairno(j,k)]=a[pairno(j,k)]-mult*a[pairno(i,k)];
        for (int k=1; k<D; ++k) xy[D*j+k]=xy[D*j+k]-mult*xy[D*i+k];
      }
      for (int j=1; j<D; ++j) {
        I mult=xy[D*i+j]*inv;
        for (int k=1; k<=j; ++k)
          out[pairno(j,k)]=out[pairno(j,k)]-mult*xy[D*i+k];
      }
    }
  }
  return positive(out);
}

// A trial row only. Its sign, size and effect on every coefficient
// are included in charge() using the exact returned binary numbers.
array<double,8> propose(const Bin& bin) {
  auto mid=[&](int i) {
    int p=pairno(i,0);
    return (4*(bin.sample[1][p].mid()+bin.sample[2][p].mid())-
              (bin.sample[0][p].mid()+bin.sample[3][p].mid()))/6.;
  };
  double c=max(mid(0),16*bin.err);
  array<double,8> y{};
  double norm=0;
  if (c>1e-100) for (int j=0; j<8; ++j) {
    for (int i=1; i<D; ++i) if (parity(i)==j/2)
      y[j]-=(QS[j][i-first(j)]/4096.)*mid(i)/c;
    norm+=y[j]*y[j];
  }
  double a=norm/10000.;
  double factor=min(.84/sqrt(max(1.e-50,a)),2/(1+sqrt(1+6*a)));
  for (double& x:y) x*=factor;
  return y;
}

void charge(const Bin& bin, I radius, array<Tri,4>& F, array<Slope,4>& T) {
  const auto y=propose(bin);
  I norm;
  array<I,D> m{};
  for (int j=0; j<8; ++j) {
    require(is_finite_d(y[j]), "finite slope");
    norm=norm+sq(I(y[j]));
    for (int i=1; i<D; ++i) m[i]=m[i]+I(y[j])*I(entry(i,j));
  }
  I den=I(1)-sq(radius)*norm;
  require(den.l>0, "positive denominator");
  for (int k=0; k<4; ++k) {
    auto gram=[&](int i, int j) {
      int p=pairno(i,j);
      I z=Proof::bern(bin.sample[0][p],bin.sample[1][p],
                      bin.sample[2][p],bin.sample[3][p],k);
      return I(4)*(i==j ? z+I(bin.err) : z);
    };
    // A control's leading entry need not be positive. Raise it
    // before applying the reciprocal inequality at each control.
    I C=I(max(gram(0,0).h,0.))/den;
    array<I,D> B{};
    for (int i=1; i<D; ++i) B[i]=gram(i,0);
    for (int i=1; i<D; ++i) for (int j=1; j<=i; ++j) {
      int p=pairno(i,j), tag=parity(i)^parity(j);
      I A=gram(i,j), u=C*m[i]*m[j];
      if (tag==0) F[k][p]=F[k][p]-A-u-m[i]*B[j]-m[j]*B[i];
      for (int l=2*tag; l<2*tag+2; ++l)
        T[k][l][p]=T[k][l][p]+I(y[l])*(u-A);
    }
  }
}

void certify(int left, int right, int fine) {
  double lo=left/64., hi=right/64.;
  Proof pf;
  require((pf.q.c0-rat_i(8,15)*pf.q.a0).l>0, "slope of f at zero");
  pf.build(lo,hi,24+4*fine,14+2*fine,0x1p-24);
  I radius=rat_i(1,100);
  array<Tri,4> F;
  array<Slope,4> T{};
  for (int k=0; k<4; ++k) {
    F[k]=tilted_price(pf.q,lo,hi,k,rat_i(1,20));
    F[k][0]=F[k][0]-I(0x1p-16);
    for (int i=1; i<D; ++i) {
      I& x=F[k][pairno(i,i)];
      x=x-I(0x1p-28)-I(0x1p-15);
    }
  }
  for (const auto& bin:pf.bins) charge(bin,radius,F,T);
  for (int k=0; k<4; ++k)
    require(matrix_ball(F[k],T[k],radius), "affine certificate");
  printf("BALL %d %d\n",left,right);
  fflush(stdout);
}
} // namespace support

int main() {
  using namespace support;
  enforce_fe_upward();
  check_map();
  for (int j=0; j<8; ++j) certify(j,j+1,j==0 ? 20 : 18);
  certify(8,10,14);
  certify(10,12,7);
}
