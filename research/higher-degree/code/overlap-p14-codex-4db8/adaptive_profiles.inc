  // Agent-ID: codex-4db8 (#1289). The transformed profiles are affine in u.
  int n=0;
  void adjust(int K,int m0,int m1,int m2,int eo,int ee,std::ifstream& f) {
    I old0=sqrti(rat_i(2033,10000)),old1=rat_i(1744,10000)/old0;
    I old2=sqrti(rat_i(2947,10000)-sq(old1));
    I q0=sqrti(rat_i(m0,1000000)),q1=rat_i(m1,1000000)/q0;
    I q2=sqrti(rat_i(m2,1000000)-sq(q1));
    err=rat_i(eo,1000000);eps=rat_i(ee,1000000);
    int eta,loss;
    f>>eta>>loss;
    I sh[9];
    for(auto& x:sh){int t=0;f>>t;x=rat_i(t,100000);}
    require(bool(f)&&eta>loss&&loss>0,"offset row");
    budget=rat_i(eta-loss,1000000);
    for(int i=0;i<33;i++){
      for(int k=0;k<3;k++){
        require(diff[i][7+k].abs_hi()==0,"constant offsets");
        c[i][0]=c[i][0]+sh[k]*c[i][7+k];
        diff[i][0]=diff[i][0]+maxu*sh[k+3]*c[i][7+k];
        c[i][7+k]=sh[k+6]*c[i][7+k];
      }
      for(auto p:{c[i],diff[i]}){
        for(int j=1;j<=6;j++)p[j]=p[j]/sqrti(rat_i(K,100000));
        for(int j:{10,12}){
          I v=old0*p[j]/q0;
          p[j+1]=(old1*p[j]+old2*p[j+1]-q1*v)/q2;
          p[j]=v;
        }
      }
    }
  }
  void tail(I aa)const{
    I start(2048),u=maxu*aa;
    for(int k=0;k<14;k++){
      I cap;
      for(int i=0;i<33;i++){
        I t=tau[i],r=t/(I(1)+u*t);
        require((r*start).l>1,"tail monotonicity");
        cap=cap+expneg(start*r)*abs_iv(c[i][k]+aa*diff[i][k]);
      }
      if(k>=10)cap=cap*sqrti(start);
      require(cap.h<0x1p-14,"outer conditional mean");
    }
    I e(0x1p-14);
    require(bb[0][n-1]>=1000&&mm[n-1]==0,"outer line");
    require((budget-I(4)*e-I(6)*sq(e+eps)-sq(I(2)*e+err)).l>0,"tail slack");
  }
};
}
int main(){
  enforce_fe_upward();
  verify_transforms();
  std::ifstream f("angles_tab.txt"),g("prospect.txt");
  long long total=0;
  for(int j=0;j<11;j++){
    int lo,hi,scale,K,m0,m1,m2,eo,ee;
    f>>lo>>hi>>scale>>K>>m0>>m1>>m2>>eo>>ee;
    require(bool(f),"parameter row");
    tilts::Verify V[2];
    for(auto&v:V)v.adjust(K,m0,m1,m2,eo,ee,f);
    int a,b,l,d;
    g>>a>>b>>l;
    for(int k=0;k<4;k++)g>>d;
    require(bool(g)&&a==lo&&b==hi&&l==scale,"bands");
    int left=0;
    I aa(rat_i(lo*lo,100489).l,rat_i(hi*hi,100489).h);
    for(int k=0;k<9;k++){
      int r,n;
      g>>r>>n;
      require(bool(g)&&r>left&&r<=1000&&2<=n&&n<=18,"r range");
      I rr(rat_i(left*left*left,1000000000).l,rat_i(r*r*r,1000000000).h);
      left=r;
      for(int i=0;i<n;i++)g>>V[0].mm[i];
      for(int i=0;i<n;i++)g>>V[0].bb[0][i];
      require(bool(g),"envelopes");
      for(int i=0;i<n;i++){
        V[1].mm[i]=V[0].mm[i];
        V[1].bb[0][i]=V[0].bb[0][i];
      }
      for(auto&v:V){
        v.n=n;
        v.tail(aa);
        for(int i=0;i<n;i++)v.run(i,aa,rr);
      }
      std::cout<<hi<<" "<<r<<" "<<V[0].passed<<" "<<V[1].passed<<std::endl;
    }
    require(left==1000,"missing angular bin");
    total+=V[0].passed+V[1].passed;
  }
  std::cout<<"certified "<<total<<" boxes"<<std::endl;
}
