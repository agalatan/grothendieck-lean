// Agent-ID: codex-4db8 (#1289). Gaussian cell bounds for INTERACT.md.
#define main archived_h8gen_main
#include "../h8-general-g80-gemini-41f5/certify_h8_general.cpp"
#undef main
#include <cmath>

namespace interact {
using namespace h8gen;
using namespace std;
using Line = array<I,11>;
using Block = array<Line,24>;
using Grid = array<Block,11>;
using Axis = array<I,12>;
using Values = array<I,16>;

I read_iv() {
  double l,h;
  require(scanf("%la%la",&l,&h)==2 && is_finite_d(l) && is_finite_d(h),"input interval");
  return I(l,h);
}

vector<Axis> bins() {
  int n;
  require(scanf("%d",&n)==1 && n>0 && n<=20000,"bin count");
  vector<Axis> v(n);
  for (auto& row:v) {
    for (auto& a:row) a=read_iv();
    require(row[11].l>0,"bin mass");
  }
  return v;
}

struct Moments {
  I x,y,second;
  I sqnorm() const { return sq(x)+sq(y); }
  double variance() const {
    double v=(second-sqnorm()).h;
    require(v>=0,"variance");
    return v;
  }
};

I phase(const Moments& a,const Moments& w) {
  // Estimate E <A,ph W> by <E A,ph E W> with the variance error in §4.
  I full=sqrti(I(a.second.h));
  I coarse(-full.h,full.h);
  I e=w.sqnorm();
  if (e.l<=0) return coarse;
  I m=(a.x*w.x+a.y*w.y)/sqrti(e);
  I v=I(w.variance())/e;
  double cost=(I(2)*sqrti(I(a.variance())*v)+I(2.5)*full*v).h;
  return I(max(coarse.l,sub_dn(m.l,cost)),min(coarse.h,add_up(m.h,cost)));
}

I mean_norm(I x,I y,I v) {
  I c=sq(x)+sq(y);
  return sqrti(I(c.l,(c+v).h));
}

Values cell(const array<Moments,8>& field,Values& spread) {
  Values ans;
  for (int i=0;i<4;i++) {
    auto a=field[1+i];
    I fee=I(2)*phase(a,field[0]);
    for (int j=0;j<4;j++) {
      auto b=j==0 ? Moments{} : field[4+j];
      I z=I(a.variance())+I(b.variance());
      I v=I(2)*z;
      spread[4*i+j]=I(2)*sqrti(z);
      I u=mean_norm(a.x+b.x,a.y+b.y,v)+mean_norm(a.x-b.x,a.y-b.y,v)-fee;
      ans[4*i+j]=I(max(0.,u.l),u.h);
    }
  }
  return ans;
}

double best(const Values& f,I p,I q) {
  I a=p*(f[0]+f[5])+q*(f[11]+f[14]);
  I b=p*(f[1]+f[4])+q*(f[10]+f[15]);
  return max(a.l,b.l);
}

struct Residual {
  Values coeff{};
  I shift, absolute;

  void accumulate(const Values& vals,const Values& spread,I mass) {
    I mean,sigma;
    for (int k=0;k<16;k++) {
      if (coeff[k].l==0 && coeff[k].h==0) continue;
      mean=mean+coeff[k]*vals[k];
      sigma=sigma+abs_iv(coeff[k])*spread[k];
    }
    absolute=absolute+mass*sqrti(sq(mean-shift)+sq(sigma));
  }

  I charge(const Values& integrals,I tail) const {
    I mean,ext;
    for (int k=0;k<16;k++) {
      mean=mean+coeff[k]*integrals[k];
      ext=ext+abs_iv(coeff[k])*tail;
    }
    I bound=absolute+abs_iv(shift)*tail+ext+abs_iv(mean-shift)+ext;
    return I(0,(bound/I(2)).h);
  }
};

void check() {
  enforce_fe_upward();
  I p=read_iv(),q=read_iv();
  require(p.l>0 && q.l>0,"weights");
  Values costs,integrals{};
  for (auto& t:costs) t=read_iv();
  array<Residual,9> res{};
  for (auto& r:res) {
    for (auto& t:r.coeff) t=read_iv();
    r.shift=read_iv();
  }
  Grid C{};
  for (int k=0;k<24;k++) for (int u=0;u<=10;u++) for (int v=0;v<=10;v++)
    C[u][k][v]=read_iv();
  auto xs=bins(),ys=bins();
  require(xs.size()==4120 && ys.size()==2096 && getchar()=='\n' && getchar()==EOF,"grid size or trailing data");
  I total;
  double selected=0;
  for (const auto& x:xs) {
    Block m{};
    for (int k=0;k<24;k++) for (int u=0;u<=10;u++) for (int v=0;v<=10;v++)
      m[k][v]=m[k][v]+C[u][k][v]*x[u];
    for (const auto& y:ys) {
      auto dot=[&](int k) {
        I a;
        for (int v=0;v<=10;v++) a=a+m[k][v]*y[v];
        return a;
      };
      array<Moments,8> f;
      for (int j=0;j<8;j++) f[j]={dot(3*j),dot(3*j+1),dot(3*j+2)};
      Values spread;
      auto vals=cell(f,spread);
      I mass=I(2)*x[11]*y[11];
      total=total+mass;
      for (auto& r:res) r.accumulate(vals,spread,mass);
      selected=add_dn(selected,mul_dn(mass.l,best(vals,p,q)));
      for (int k=0;k<16;k++) integrals[k]=integrals[k]+mass*vals[k];
    }
  }
  require(total.l>rat_i(99999,100000).h && total.l<=1 && total.h<rat_i(100001,100000).l,"mass");
  I price=p*(costs[0]+costs[5])+q*(costs[10]+costs[15]);
  I loss=(I(selected)-price)/I(2);
  printf("grid %zu %zu, matching excess >= %s\n",xs.size(),ys.size(),
         fmt_outward_dec(loss.l,9,false).c_str());
  require(loss.l>rat_i(18,1000000).h,"no certified obstruction");
  I tail(0x1p-22);
  array<I,5> r;
  for (int k=0;k<5;k++) {
    r[k]=res[k].charge(integrals,tail);
    printf("charge %d <= %s\n",k,fmt_outward_dec(r[k].h,9,true).c_str());
  }
  for (int k=0;k<4;k++) {
    I a=I(2)*res[5+k].charge(integrals,tail);
    printf("gamma %d mean absolute <= %s\n",k,fmt_outward_dec(a.h,9,true).c_str());
    require(a.h < array<int,4>{2,3,3,8}[k],"interaction too large");
  }
  array<I,4> row{I(),rat_i(2,5)*r[0],r[1],r[3]/I(2)};
  array<I,4> col{I(),r[2],rat_i(3,5)*r[0]+r[3]/I(2),r[4]};
  for (int k=0;k<16;k++) {
    I margin=costs[k]-integrals[k]-tail;
    I slack=margin-row[k/4]-col[k%4];
    printf("pair %d%d fixed >= %s corrected >= %s\n",k/4,k%4,
           fmt_outward_dec(margin.l,9,false).c_str(),fmt_outward_dec(slack.l,9,false).c_str());
    require(margin.l>rat_i(7,10000).h,"fixed pair inconclusive");
    int target=(k==0)?8:20;
    require(slack.l>rat_i(target,10000).h,"four interactions inconclusive");
  }
}
}
int main() { interact::check(); }
