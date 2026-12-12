// A fixed map to R^8 and a local estimate. Agent-ID: codex-4db8 (#1289).
// Run core.py to supply the pinned bin integrator and homogeneous price.
#include "core_gram.inc"

namespace support {
#include "core_price.inc"

// Two rows per sign character. WE/256 gives the map Pi in CORE.md.
// QS/4096 is only a proposal for the bin weights. Pad the two size-8
// blocks on the right with zero when calculating row inner products.
constexpr int WE[8][9]={
 {-30,-12,0,0,-8,5,199,154},
 {-137,-58,9,11,-34,12,-139,146},
 {-6,-4,5,6,-1,-5,-239,-85},
 {-28,-19,24,29,-7,-21,85,-233},
 {-172,-162,37,70,25,-19,-27,25,1},
 {139,-158,10,-55,-25,-7,-76,12,-103},
 {-193,-143,16,66,30,-9,-24,24,-2},
 {124,-180,79,-56,-18,-6,-56,-20,-59},
};
constexpr int QS[8][9]={
 {-247,-74,-42,-10,-29,49,3128,2710},
 {-244,-77,-29,2,-33,27,-3106,3957},
 {-125,-23,23,41,-7,-24,-3887,-1391},
 {-171,-20,28,36,-13,-29,1412,-3953},
 {-2402,-3001,684,1443,241,-497,-4,267,668},
 {2049,-2766,-255,-1433,-453,41,-971,68,-1600},
 {-3794,-2013,1074,44,38,-21,-263,15,-198},
 {2276,-2787,2707,-141,-61,5,-357,-27,-360},
};

int first(int j) { return j<4 ? 1+(j/2)*8 : 17+(j/2-2)*9; }

double entry(int i, int j) {
  return parity(i)==j/2 ? WE[j][i-first(j)]/256. : 0.;
}

void check_map() {
  for (int j=0; j<8; ++j) {
    I diag, off;
    for (int i=1; i<D; ++i) {
      I x(entry(i,j));
      diag=diag+sq(x);
      off=off+x*I(entry(i,j^1));
    }
    require(sub_dn(diag.l,off.abs_hi())>rat_i(97,100).h &&
            add_up(diag.h,off.abs_hi())<1, "map spectrum");
  }
}

// All operations here are proposals. The chosen dyadics, including
// the effect of damping, go through the interval test below.
array<double,8> propose(const Bin& bin) {
  auto mid=[&](int i) {
    int p=pairno(i,0);
    return (4*(bin.sample[1][p].mid()+bin.sample[2][p].mid())-
              (bin.sample[0][p].mid()+bin.sample[3][p].mid()))/6.;
  };
  array<double,8> y{};
  double norm=0, c=max(mid(0),16*bin.err);
  if (c>1e-100) for (int j=0; j<8; ++j) {
    for (int i=1; i<D; ++i) if (parity(i)==j/2)
      y[j]+=(mid(i)/c)*(QS[j][i-first(j)]/4096.);
    norm+=y[j]*y[j];
  }
  double s=sqrt(norm)/1000.;
  for (double& x:y) x=s<.5 ? x*(1-s) : 0.;
  return y;
}

void charge(const Bin& bin, bool local, array<Tri,4>& controls) {
  array<I,D> m{};
  I norm;
  if (local) {
    auto y=propose(bin);
    for (int j=0; j<8; ++j) {
      require(is_finite_d(y[j]), "finite weight");
      norm=norm+sq(I(y[j]));
      for (int i=1; i<D; ++i) m[i]=m[i]+I(entry(i,j))*I(y[j]);
    }
  }
  I e=local ? sqrti(norm)*rat_i(1,1000) : I(0);
  require(e.h<1, "weight denominator");
  I scale=I(4)/(I(1)-I(e.h));
  for (int k=0; k<4; ++k) {
    auto gram=[&](int i, int j) {
      int p=pairno(i,j);
      I x=Proof::bern(bin.sample[0][p],bin.sample[1][p],
                      bin.sample[2][p],bin.sample[3][p],k);
      return i==j ? x+I(bin.err) : x;
    };
    // Pull back the upper Gram along v -> (-m v, v). The four
    // reflection/sign images cancel the cross-character terms.
    I c=gram(0,0);
    array<I,D> cross{};
    for (int i=1; i<D; ++i) cross[i]=gram(i,0);
    for (int i=1; i<D; ++i) for (int j=1; j<=i; ++j) {
      if (parity(i)!=parity(j)) continue;
      I a=gram(i,j)-m[i]*cross[j]-m[j]*cross[i]+c*m[i]*m[j];
      I& x=controls[k][pairno(i,j)];
      x=x-scale*a;
    }
  }
}

// At b=0 use the opposite Gram enclosure. T_0 is an upper bound
// for the actual price, from the tangent at omega squared = 0.
// The eight chosen coordinates force rank at least eight in the
// unweighted Gram comparison with margin 3/50.
void check_rank(const Proof& pf) {
  constexpr int coord[]={7,8,15,16,17,18,26,27};
  Tri price=tilted_price(pf.q,0,0,0,I(0)), lower{};
  for (int i=0; i<D; ++i) lower[pairno(i,i)]=I(1);
  for (int i:coord) for (int j:coord) if (j<=i) {
    int p=pairno(i,j);
    I x=I(i==j)*rat_i(3,50)-price[p];
    if (parity(i)==parity(j)) for (const auto& bin:pf.bins) {
      I g=bin.sample[0][p];
      x=x+I(4)*(i==j ? g-I(bin.err) : g);
    }
    lower[p]=x;
  }
  require(positive(lower), "eight-dimensional obstruction");
  printf("RANK 8\n");
}

void certify(int left, int right, bool local) {
  double lo=left/32., hi=right/32.;
  Proof pf;
  pf.build(lo,hi,local ? 48 : 36,local ? 26 : 20,0x1p-22);
  if (local) {
    require(left==0, "rank check at zero");
    check_rank(pf);
  }
  array<Tri,4> controls;
  for (int k=0; k<4; ++k) {
    auto& p=controls[k];
    p=tilted_price(pf.q,lo,hi,k,local ? rat_i(1,100) : rat_i(3,4));
    p[0]=p[0]-(local ? I(0x1p-12) : rat_i(12,1000));
    for (int i=1; i<D; ++i) {
      I& x=p[pairno(i,i)];
      x=x-I(0x1p-28)-(local ? I(0x1p-11) : rat_i(6,100));
      if (!local) for (int j=1; j<=i; ++j) for (int l=0; l<8; ++l) {
        I& z=p[pairno(i,j)];
        z=z+rat_i(6,5)*I(entry(i,l))*I(entry(j,l));
      }
    }
  }
  for (const auto& bin:pf.bins) charge(bin,local,controls);
  for (const auto& p:controls) require(positive(p), "price minus charge");
  printf("CERT %s %d %d\n",local ? "local" : "global",left,right);
  fflush(stdout);
}
} // namespace support

int main() {
  using namespace support;
  enforce_fe_upward();
  check_map();
  certify(0,1,true);
  for (int i=0; i<30; i+=2) certify(i,i+2,false);
}
