// Cover [1,5/4] for the tilted inequality. Agent-ID: codex-4db8 (#1289).
// Compile through axes.py, which supplies the pinned kernels.
#include "axes_gram.inc"

namespace support {
int lower, upper;
#include "axes_price.inc"
#include "axes_solver.inc"

// For each box use only the first m projections. All other coordinates
// remain free in the augmented Gram test. Bounds and splits are dyadic.
bool cover(Solver& s, Box a, int m, int limit, int depth=0) {
  s.m=m;
  double f=s.fit(a,55);
  if (f>0 && s.check(a,false)) return true;
  if (f>0 && depth>5 && s.fit(a,110)>0 && s.check(a,false)) return true;
  if (depth>=41 || ++s.total>2400) return false;

  // Prefer splitting along a large variation of the numerical optimizer.
  // This heuristic only selects the next coordinate.
  int j=1;
  double best=-1;
  for (int i=1; i<=m+(m<limit); i++) {
    double sig=0;
    for (int k=1; k<L; k++) sig+=s.Y[k*D+i]*s.Y[k*D+i];
    double score=(i>m ? .20 : s.t[i]+.025)*sig;
    if (i<=m) score+=.015*min(.25,sq(I(a.r[i])).h);
    if (score>best) { best=score; j=i; }
  }
  auto child = [&](double lo, double hi) {
    require(lo<hi,"interval width");
    Box b=a;
    b.c[j]=(lo+hi)*.5;
    b.r[j]=(hi-lo)*.5;
    require(sub_up(b.c[j],b.r[j])<=lo && add_dn(b.c[j],b.r[j])>=hi,"coverage");
    return cover(s,b,max(m,j),limit,depth+1);
  };
  if (j>m) {
    if (j==2 || j==3) return child(0,.5) && child(.5,64);
    return child(-.5,0) && child(0,.5) && child(-64,-.5) && child(.5,64);
  }
  if (a.r[j]>=1) return false;
  return child(sub_dn(a.c[j],a.r[j]),a.c[j]) && child(a.c[j],add_up(a.c[j],a.r[j]));
}

long trial(Proof& pf, double lo, double hi, int limit, int l, int h) {
  lower=l;
  upper=h;
  require(0<=l && l<h && h<=1000,"knots");
  Solver s(pf,lo,hi);
  require(s.tag[1]==0 && s.tag[2]==1 && s.tag[3]==2, "independent signs");
  require(cover(s,Box{},0,limit),"tilted matrix");
  return s.accepted;
}
} // namespace support

int main() {
  using namespace support;
  enforce_fe_upward();
  for (int j=4096; j<5120; j+=64) {
    Proof pf;
    double lo=j/4096., hi=(j+64)/4096.;
    pf.build(lo,hi,40,22,0x1p-22);
    int limit=j==4096 ? 5 : 4;
    long low=trial(pf,lo,hi,limit,0,450);
    long high=trial(pf,lo,hi,limit,450,1000);
    printf("CERT %d %d %ld %ld\n",j,j+64,low,high);
    fflush(stdout);
  }
  return 0;
}
