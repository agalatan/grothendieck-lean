// Directed proof for the subunit part of TILTED. Agent-ID: codex-4db8 (#1289).
// Run lift.py, which supplies the preceding proof's interval kernels.
#include "lift_gram.inc"

namespace support {
int lower, upper;
bool exterior;
#include "lift_price.inc"
#include "lift_solver.inc"

// Select a bisection or a new direction using the variation vectors of
// the numerical relaxation. Use power iteration on the unconstrained
// part, within a single symmetry class while a sign is still available.
int choose(Solver& s, const Box& a, bool pure) {
  int j=0, tag=-1;
  Row dir{};
  double best=-1;
  for (int i=1; i<=s.m; ++i) {
    double sig=0;
    for (int k=1; k<L; ++k) sig+=s.Y[k*D+i]*s.Y[k*D+i];
    double v=(min(1.0,s.t[i])+.025)*sig;
    if (a.r[i]<1) v+=.015*min(.25,sq(I(a.r[i])).h);
    if (v>best) { best=v; j=i; }
  }
  if (s.m<14) for (int t=pure?0:-1; t<=(pure?3:-1); ++t) {
    Vec w=s.Y;
    for (int k=0; k<L; ++k) for (int i=0; i<=s.m; ++i) w[k*D+i]=0;
    if (t>=0) {
      s.rotate_trial(w,true);
      for (int k=0; k<L; ++k) for (int i=1; i<D; ++i)
        if (s.tag[i]!=t) w[k*D+i]=0;
      s.rotate_trial(w,false);
    }
    double norm=0;
    int start=1;
    for (int k=1; k<L; ++k) {
      double d=0;
      for (int i=s.m+1; i<D; ++i) d+=w[D*k+i]*w[D*k+i];
      if (d>norm) { norm=d; start=k; }
    }
    if (norm<1.e-14) continue;
    Row p{};
    for (int i=s.m+1; i<D; ++i) p[i]=w[D*start+i]/sqrt(norm);
    double amp=0;
    for (int q=0; q<5; ++q) {
      Row r{};
      for (int k=1; k<L; ++k) {
        double c=0;
        for (int i=s.m+1; i<D; ++i) c+=w[D*k+i]*p[i];
        for (int i=s.m+1; i<D; ++i) r[i]+=c*w[D*k+i];
      }
      amp=0;
      for (int i=s.m+1; i<D; ++i) amp+=r[i]*r[i];
      amp=sqrt(amp);
      for (int i=s.m+1; i<D; ++i) p[i]=r[i]/amp;
    }
    double gain=amp*.15;
    if (gain>best) { best=gain; dir=p; j=s.m+1; tag=t; }
  }
  require(j>0,"direction");
  if (j>s.m) s.select(j,dir,tag);
  return j;
}

// A sign reduction requires an actual symmetry fixing every previous
// projection. For a mixed row (-1), keep both signs from then on.
bool flips(int g, int t) {
  return bool((g&t)&1) != bool((g&t)&2);
}
bool may_fold(const Solver& s, int j) {
  for (int g=1; g<=3; ++g) {
    if (s.sym[j]<0 || !flips(g,s.sym[j])) continue;
    bool ok=true;
    for (int i=1; i<j; ++i)
      if (s.sym[i]<0 || flips(g,s.sym[i])) ok=false;
    if (ok) return true;
  }
  return false;
}

bool cover(Solver& s, Box a, int m=0, int depth=0) {
  s.m=m;
  double f=s.fit(a,55);
  if (f>0 && s.check(a,false)) return true;
  if (f>0 && depth>5 && s.fit(a,110)>0 && s.check(a,false)) return true;
  if (depth>=64 || ++s.total>6000) return false;

  int mask=0;
  for (int i=1; i<=m; ++i) {
    if (s.sym[i]<0) mask=14;
    if (s.sym[i]>0) mask|=1<<s.sym[i];
  }
  int j=choose(s,a,!(mask&(mask-1)));
  auto child = [&](double lo, double hi) {
    require(lo<hi,"interval width");
    Box b=a;
    b.c[j]=(lo+hi)*.5;
    b.r[j]=(hi-lo)*.5;
    require(sub_up(b.c[j],b.r[j])<=lo && add_dn(b.c[j],b.r[j])>=hi,"coverage");
    return cover(s,b,max(m,j),depth+1);
  };
  if (j>m) {
    if (may_fold(s,j)) return child(0,.5) && child(.5,64);
    return child(-.5,0) && child(0,.5) && child(-64,-.5) && child(.5,64);
  }
  if (a.r[j]>=1) return false;
  return child(sub_dn(a.c[j],a.r[j]),a.c[j]) && child(a.c[j],add_up(a.c[j],a.r[j]));
}

long trial(Proof& pf, double lo, double hi, int l, int h, bool outer) {
  lower=l;
  upper=h;
  exterior=outer;
  require(0<=l && l<h && h<=1000,"knots");
  Solver s(pf,lo,hi);
  if (outer) {
    s.m=0;
    require(s.fit(Box{},100)>0 && s.check(Box{},false),"exterior matrix");
  } else {
    require(cover(s,Box{}),"tilted matrix");
  }
  return s.accepted;
}
} // namespace support

int main() {
  using namespace support;
  enforce_fe_upward();
  for (int j=0; j<4096;) {
    bool outer=j<3840;
    int step=outer ? 256 : 128;
    int knot=outer ? 750 : 400;
    double lo=j/4096., hi=(j+step)/4096.;
    Proof pf;
    pf.build(lo,hi,outer?32:40,outer?18:22,0x1p-22);
    long low=trial(pf,lo,hi,0,knot,outer);
    long high=trial(pf,lo,hi,knot,1000,outer);
    printf("CERT %d %d %d %ld %ld\n",j,j+step,knot,low,high);
    fflush(stdout);
    j+=step;
  }
  return 0;
}
