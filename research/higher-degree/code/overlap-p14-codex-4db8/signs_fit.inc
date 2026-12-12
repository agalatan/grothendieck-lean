// Proposal routine only. Agent-ID: codex-4db8 (#1289).
// Add 1.80 to each of the five selected eigenvalues when scoring the fit.
// The verification uses 2 times the row Gram.
// Only check5() in signs.cpp certifies anything.
using Four=array<double,4>;
constexpr int starts[5]={1,9,17,26,35};
struct Choice {
  double delta=0;
  Row d{},m{};
  Four grad{},f{},avg{},chosen{};
};
struct Eigen {
  double val=0;
  Row x{};
};
using Group=array<vector<Eigen>,4>;
Group eig(const Flat& a) {
  Group g;
  for(int z=0;z<4;z++){
    int o=starts[z],d=starts[z+1]-o;
    double A[9][9]{},U[9][9]{};
    for(int i=0;i<d;i++){
      U[i][i]=1;
      for(int j=0;j<d;j++)
        A[i][j]=a[pairno(o+i,o+j)]-a[pairno(o+i,0)]*a[pairno(o+j,0)]/a[0];
    }
    for(int step=0;step<500;step++){
      double e=1.e-14;int h=-1,b=-1;
      for(int i=0;i<d;i++)for(int j=0;j<i;j++)
        if(abs(A[i][j])>e){e=abs(A[i][j]);h=i;b=j;}
      if(h<0)break;
      double v=.5*atan2(2*A[h][b],A[h][h]-A[b][b]),c=cos(v),r=sin(v);
      auto rot=[&](double&x,double&y){double e=c*x+r*y;y=c*y-r*x;x=e;};
      for(int i=0;i<d;i++){rot(A[i][h],A[i][b]);rot(U[i][h],U[i][b]);}
      for(int i=0;i<d;i++)rot(A[h][i],A[b][i]);
    }
    for(int j=0;j<d;j++){
      Eigen v{A[j][j]};
      for(int i=0;i<d;i++)v.x[o+i]=U[i][j];
      for(int i=1;i<=8;i++)v.x[0]-=v.x[i]*a[pairno(i,0)]/a[0];
      g[z].push_back(v);
    }
    sort(g[z].begin(),g[z].end(),[](const auto&u,const auto&v){return u.val<v.val;});
  }
  return g;
}
// Allocate a larger fraction where the candidate small eigenvectors
// have larger radial inner products. Average the feasible proposals.
Four mix(Four c) {
  for(double& x:c)x=sqrt(max(x,1e-50));
  Four s=c;sort(s.begin()+1,s.end(),greater<double>());
  double w=s[0],x=w;
  for(int j=1;j<=3;j++){w+=s[j];x=max(x,w/(1+j));}
  double t=0;
  for(int j=1;j<=3;j++){c[j]=max(0.,c[j]/x-1);t+=c[j];}
  double k=min(1.,.8/(t+1.e-15));t*=k;
  c[0]=-t/(1-t);
  for(int j=1;j<=3;j++)c[j]=c[j]*k/(1+c[j]*k);
  return c;
}
Flat adjusted(Flat H,const vector<Choice>& opts,bool avg,double sm){
  for(const Choice& o:opts)for(int z=0;z<4;z++){
    double f=avg?o.avg[z]/sm:o.f[z];
    int l=z?starts[z]:0;
    for(int i=l;i<starts[z+1];i++){
      double u=f*o.d[i];
      for(int j=l;j<=i;j++)H[pairno(i,j)]+=u*o.d[j];
    }
  }
  return H;
}
using Projection=array<Row,5>;
Projection fit(Proof& pf,double lo,double hi,int K,int A,double scale,vector<Choice>& opts) {
  auto app=[](const Bin& g,int p){return (4*(g.sample[1][p].mid()+g.sample[2][p].mid())-
             g.sample[0][p].mid()-g.sample[3][p].mid())/6.;};
  double mass=0;
  opts.resize(pf.bins.size());
  for(size_t h=0;h<opts.size();h++){
    int i=h/(2*A);
    double r=(hi+4.8)*pow((i+.5)/K,1.65);
    auto& o=opts[h];
    o.delta=1/(.002+.32*r*r);
    mass+=4*o.delta*o.delta*max(0.,app(pf.bins[h],0));
  }
  double q=pf.q.psi_map(I(lo)).mid();
  auto t=tilted_price(pf.q,(lo+hi)/2,(lo+hi)/2,0,rat_i(3,4));
  Flat base{};
  for(int i=0;i<M;i++)base[i]=t[i].mid();
  for(size_t h=0;h<opts.size();h++){
    const auto& g=pf.bins[h];
    auto& o=opts[h];
    o.delta*=scale/sqrt(mass);
    double d=o.delta,r=4/(1+q*d),c=max(16*g.err,app(g,0));
    base[0]-=r*app(g,0)*d*d;
    o.d[0]=-d*sqrt(r*c);
    for(int i=1;i<D;i++){
      double b=app(g,pairno(i,0));
      if(c>1e-100)o.m[i]=b/c;
      o.d[i]=sqrt(r*c)*o.m[i];
      int z=parity(i);
      if(!z)base[pairno(i,0)]+=r*d*b;
      for(int j=starts[z];j<=i;j++)base[pairno(i,j)]-=r*app(g,pairno(i,j));
      o.grad[z]+=.03*o.d[i]*o.d[i];
    }
  }
  base[0]-=0x1p-10;
  auto penalize=[](Group &e){
    for(int z=0;z<4;z++)for(int k=0;k<(z?1:2);k++)e[z][k].val+=1.80;
  };
  double sm=0,best=-1e30;
  Projection proj{};
  for(int iter=0;iter<145;iter++){
    for(auto&o:opts)o.f=mix(o.grad);
    auto ev=eig(adjusted(base,opts,false,sm));
    penalize(ev);
    double minval=1e30;
    for(int z=0;z<4;z++)for(auto& u:ev[z])minval=min(minval,u.val);
    double a=min(.22,4./(iter+2));sm=(1-a)*sm+a;
    for(auto& o:opts)for(int z=0;z<4;z++){
      o.grad[z]*=1-a;
      o.avg[z]=(1-a)*o.avg[z]+a*o.f[z];
    }
    for(int z=0;z<4;z++)for(int k=0;k<int(ev[z].size());k++){
      auto& v=ev[z][k];
      double g=a*exp(-(10+min(2000,3*iter))*(v.val-minval));
      if(g<1e-15)continue;
      for(auto& o:opts){
        double u=0;
        for(int i=z?starts[z]:0;i<starts[z+1];i++)u+=o.d[i]*v.x[i];
        o.grad[z]+=g*u*u;
      }
    }
    if(iter%10==0||iter==144){
      auto vec=eig(adjusted(base,opts,true,sm));
      penalize(vec);
      double score=1e30;
      for(int z=0;z<4;z++)for(auto& u:vec[z])score=min(score,u.val);
      if(score>best){
        best=score;
        for(auto& o:opts)for(int j=1;j<=3;j++)o.chosen[j]=o.avg[j]/sm;
        int u=0;
        for(int z=0;z<4;z++)for(int k=0;k<(z?1:2);k++){
          Row x=vec[z][k].x;x[0]=0;
          for(double& p:x)p*=.99;
          proj[u++]=x;
        }
      }
    }
  }
  return proj;
}
