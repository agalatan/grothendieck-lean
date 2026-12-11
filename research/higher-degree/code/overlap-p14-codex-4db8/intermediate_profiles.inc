  // Remaining methods of tilts::Verify. Agent-ID: codex-4db8 (#1289).
  void run(int line, I aa, I rr) {
    auto crossing=[&](int i){return rat_i(bb[0][i+1]-bb[0][i],mm[i]-mm[i+1]);};
    double l=line==0?0:crossing(line-1).l,h=line==7?2048:crossing(line).h;
    require(l>=0 && l<h && h<=2048,"line domain");
    Box box{I(l,h),aa,rr,I(0,1)};
    while(l<h){
      auto hi=std::min(h,l*1.25+.0125);
      box[0]=I(l,hi);
      verify(0,line,box);
      l=hi;
    }
  }
  void set_offsets(int amp,int error) {
    I theta=rat_i(amp-790000,34892);
    I K=I(1)+rat_i(159*15,100000);
    I shift[3]={(-I(6900)+I(13440)*theta)/I(8600),
                (-I(970)+I(2630)*theta)/I(1900),
                (-I(1600)+I(1345)*theta)/I(2000)};
    I slopes[3]={rat_i(23000,8600),rat_i(2500,1900),rat_i(24000,2000)};
    I width[3]={rat_i(810,8600),rat_i(720,1900),rat_i(1000,2000)};
    I loss=rat_i(61,1000000);
    for(int k=0;k<3;k++){
      loss=loss+rat_i(91,10000000)*(abs_iv(shift[k]+I(0,1)*maxu*slopes[k])+width[k]);
    }
    require(loss.h<rat_i(13,100000).l,"scalar rounding");
    budget=rat_i(error,10000)-rat_i(13,100000);
    for(int i=0;i<33;i++){
      for(int k=0;k<3;k++){
        require(diff[i][7+k].abs_hi()==0,"offset profile");
        c[i][0]=c[i][0]+shift[k]*c[i][7+k];
        diff[i][0]=diff[i][0]+maxu*slopes[k]*c[i][7+k];
        c[i][7+k]=width[k]*c[i][7+k];
      }
      for(int j=1;j<=6;j++){
        c[i][j]=c[i][j]/sqrti(K);
        diff[i][j]=diff[i][j]/sqrti(K);
      }
    }
  }
  void tail() const {
    I start(2048);
    for(int k=0;k<14;k++) {
      I cap;
      for(int i=0;i<33;i++) {
        I t=tau[i],r=t/(I(1)+maxu*t);
        require((r*start).l>1,"x tail monotonicity");
        cap=cap+expneg(start*r)*abs_iv(c[i][k]+I(0,1)*diff[i][k]);
      }
      if(k>=10)cap=cap*sqrti(start);
      require(cap.h<0x1p-14,"outer conditional mean");
    }
    I e(0x1p-14);
    require(bb[0][7]>=1000 && mm[7]==0,"outer line");
    require((budget-I(4)*e-I(6)*sq(e+rat_i(26,100000))-
             sq(I(2)*e+rat_i(143,100000))).l>0,"outer conditional budget");
  }
};
}
int main() {
  enforce_fe_upward();
  verify_transforms();
  const int bands[6][4]={{0,200,824892,300},{200,250,824892,300},{250,270,824892,300},
                         {270,285,818000,300},{285,300,810000,300},{300,317,801000,250}};
  std::ifstream f("prices82.txt");
  long long count=0;
  for(const auto& band:bands) {
    auto [a,b,t,eps]=band;
    tilts::Verify V[2];
    V[0].set_offsets(790000,95);
    V[1].set_offsets(t,eps);
    I aa(rat_i(a*a,100489).l,rat_i(b*b,100489).h);
    int prior=0;
    for(int j=0;j<7;j++){
      int r=0,lambda=0,n=0;
      f>>r>>lambda>>n;
      require(bool(f)&&prior<r&&r<=1000&&lambda>0&&n==8,"angular row");
      I rr(rat_i(prior*prior*prior,1000000000).l,rat_i(r*r*r,1000000000).h);
      prior=r;
      for(int& i:V[0].mm)f>>i;
      for(int& i:V[0].bb[0])f>>i;
      require(bool(f),"envelopes");
      for(int i=0;i<n;i++) {
        V[1].mm[i]=V[0].mm[i];
        V[1].bb[0][i]=V[0].bb[0][i];
        require(V[0].bb[0][i]>0 && V[0].mm[i]>=0 &&
          (!i||V[0].mm[i-1]>V[0].mm[i]),"slope or intercept");
      }
      for(auto& v:V){
        v.tail();
        for(int i=0;i<n;i++)v.run(i,aa,rr);
      }
      std::cout<<"sigma "<<b<<" r "<<r<<" boxes "<<V[0].passed<<" "<<V[1].passed<<std::endl;
    }
    require(prior==1000,"missing angular endpoint");
    count+=V[0].passed+V[1].passed;
  }
  std::cout<<"All envelopes verified in "<<count<<" boxes.\n";
}
