// Uniform tilted support on 5/4 <= b <= 53/16. Agent-ID: codex-4db8 (#1289).
// Run chords.py to assemble the pinned integrator and check the full cover.
#include "chords_gram.inc"

namespace support {

// Coordinate 0 is the constant 1. In order, the four blocks are
// Re(xi,w), Im(xi,w), Re(eta), Im(eta) with omega in position 26.
Tri tilted_price(const RowCtx& q, double lo, double hi, int k) {
  Tri a{};
  const I mu = rat_i(2,100), c = rat_i(104,100), tau = rat_i(19,1000);
  constexpr int ms[6] = {460,305,275,275,265,305};
  for (int j : {1,9}) {
    for (int i=0; i<6; i++) a[pairno(j+i,j+i)] = q.p2-rat_i(ms[i],100);
    a[pairno(j+2,j)]   = I(-1);
    a[pairno(j+3,j+1)] = rat_i(-6,5);
    a[pairno(j+5,j)]   = rat_i(3,5);
    a[pairno(j+5,j+2)] = rat_i(-29,20);
  }

  for (int i=17; i<D; i++) a[pairno(i,i)] = c;
  const I n1 = q.p1-sq(rat_i(5,100))*q.p2, n2 = q.p1-sq(rat_i(75,1000))*q.p2;
  a[pairno(17,17)] = c+mu/(rat_i(18,10)*n1);
  a[pairno(18,18)] = a[pairno(27,27)] = c+mu/(rat_i(14,10)*n2);
  a[pairno(19,17)] = rat_i(1237,10000);
  a[pairno(28,26)] = rat_i(527,10000);
  // A product without conjugation reverses sign in the imaginary block.
  constexpr int links[8][4] = {
    {3,5,318,1},{3,8,-907,1},{5,8,-1265,1},{4,6,-1800,1},
    {3,4,660,-1},{3,6,-278,-1},{5,6,-1793,-1},{4,8,-733,-1}
  };
  for (const auto& t : links) {
    a[pairno(17+t[0],17+t[1])] = rat_i(t[2],10000);
    a[pairno(26+t[0],26+t[1])] = rat_i(t[2]*t[3],10000);
  }
  // Rationalize the slope of D in omega^2 on [0,1].
  I slope = rat_i(4,1000);
  for (auto atom : {pair<int,int>{683,88802},{789,129406}}) {
    I b = rat_i(atom.first,1000);
    slope = slope+rat_i(atom.second,100000)/(b+sqrti(sq(b)+I(1)));
  }
  a[pairno(26,26)] = slope;

  // Degree-three Bernstein controls for f, its square, and both clipped terms.
  using J = Jet<2>;
  J r = J::var(I(lo,hi)), u = sq_j(r);
  J phi = r*(J(q.c0)+u*(J(q.c1)+u*q.c2))*inv_j(J(q.a0)+q.a2*u);
  I scale = sq(I(hi)-I(lo))*I(.25);
  I ferr = scale*I(phi.c[2].abs_hi()), err = scale*I(sq_j(phi).c[2].abs_hi());
  I aa = q.psi_map(I(lo)), bb = q.psi_map(I(hi)), diff = bb-aa;
  I t = aa+I(k)*diff/I(3)+I(-ferr.h,ferr.h);
  I sqt = sq(aa)+I(2*k)*aa*diff/I(3)+I(k*(k-1))*sq(diff)/I(6)-I(2)*bb*ferr;
  a[0] = tau*sqt;

  constexpr int J0[2][2] = {{286,151},{151,177}};
  constexpr int d[2][2] = {{1213,-3512},{787,-3221}};
  constexpr int s[2] = {28,135}, cc[2] = {8393,3362};
  const I rr[2] = {I(1),-q.sqrt2}, h[2] = {rat_i(826,10000),rat_i(970,10000)};
  for (int i=0; i<2; i++) {
    a[pairno(7+i,0)] = t*h[i]/I(2);
    for (int j=0; j<=i; j++) {
      I cost = I(i==j)*q.p1;
      for (int v=0; v<3; v++)
        cost = cost-(v?q.p2:I(1))*rat_i(Proof::G[v][i]*Proof::G[v][j],1000000);
      cost = c*cost-rat_i(J0[i][j],1000)+mu*rat_i(60,228)*rr[i]*rr[j];
      for (int v=0; v<2; v++) {
        auto cap = [&](I b) {
          I x = (sq(b)-err)/rat_i(s[v],100);
          return I(min(x.l,1.0));
        };
        I clip = (I(3-k)*cap(aa)+I(k)*cap(bb))/I(3);
        cost = cost+(clip-rat_i(cc[v],10000))*rat_i(d[v][i]*d[v][j],100000000);
      }
      a[pairno(i+15,j+15)] = a[pairno(i+7,j+7)] = cost;
    }
  }
  return a;
}

#include "chords_solver.inc"

// x has character 0, y has character 3. A zero upper endpoint for y
// denotes the unrestricted axis. Otherwise changing the sign of all
// eta coordinates allows the first subdivision to start at y=0.
bool boxes(Solver& s, int left, double l, double r, double m, double h, int depth=0) {
  auto covers = [](double c, double t, double p, double q) {
    return sub_up(c,t)<=p && add_dn(c,t)>=q;
  };
  require(l<r && m>=0 && ((m==0 && h==0) || m<h), "nonempty box");
  Box a{};
  a.c[1]=(l+r)*.5; a.r[1]=(r-l)*.5;
  a.c[2]=(m+h)*.5; a.r[2]=(h-m)*.5;
  require(covers(a.c[1],a.r[1],l,r) && covers(a.c[2],a.r[2],m,h), "covering box");
  s.m = (h==0 ? 1 : 2);
  if (s.fit(a,85)>0 && s.check(a,false)) return true;
  // Conjugation flips y alone. With sign reversal this also allows
  // a nonnegative tag-2 projection, independently of x and y.
  if (left<5248 && h>0 && h<=.25 && r-l<=.125) {
    s.m=3;
    auto third = [&](double u, double w) {
      a.c[3]=(u+w)*.5;
      a.r[3]=(w-u)*.5;
      require(covers(a.c[3],a.r[3],u,w), "third interval");
      return s.fit(a,85)>0 && s.check(a,false);
    };
    if ((third(0,.25) || (third(0,.125) && third(.125,.25))) && third(.25,64)) return true;
  }
  if (depth>=20 || r-l<.001) return false;
  if (h==0 && r-l<=.125) {
    double cut = left<6144 ? .5 : .25;
    return boxes(s,left,l,r,0,cut,depth+1) && boxes(s,left,l,r,cut,64,depth+1);
  }
  if (h>0 && h-m>(r-l)*1.6) {
    if (h>=1. && m>=.25) return false;
    double cut = h>=1. ? m+.25 : (m+h)*.5;
    return boxes(s,left,l,r,m,cut,depth+1) && boxes(s,left,l,r,cut,h,depth+1);
  }
  if (r-l>2) return false;
  double cut = (l+r)*.5;
  return boxes(s,left,l,cut,m,h,depth+1) && boxes(s,left,cut,r,m,h,depth+1);
}

bool slab(int left, int right, int fine) {
  require(5120<=left && left<right && right<=13568, "invalid slab");
  double lo = left/4096., hi = right/4096.;
  Proof pf;
  pf.build(lo,hi,24+fine*4,14+fine*2,0x1p-22);
  Solver s(pf,lo,hi);
  if (left>=8192) {
    s.m=0;
    Box a{};
    if (!(s.fit(a,200)>0 && s.check(a,false))) return false;
  } else {
    require(s.tag[1]==0 && s.tag[2]==3 && s.tag[3]==2, "projection symmetry");
    if (!boxes(s,left,-.5,0,0,0) || !boxes(s,left,-64,-.5,0,0) ||
        !boxes(s,left,0,.5,0,0) || !boxes(s,left,.5,64,0,0)) return false;
  }
  printf("CERT %d %d %ld\n",left,right,s.accepted);
  fflush(stdout);
  return true;
}
} // namespace support

int main() {
  h8gen::enforce_fe_upward();
  int left = 5120;
  while (left<13568) {
    int right = left + (left<8320 ? 64 : left<9216 ? 128 : 256);
    int fine = left<6144 ? 5 : left>=8192 ? 0 : (left<6528 || left>=7744 ? 3 :
                                (6912<=left && left<7552 ? 6 : 5));
    if (!support::slab(left,right,fine)) {
      fprintf(stderr,"failed on [%d,%d]/4096\n",left,right);
      return 1;
    }
    left = right;
  }
  return 0;
}
