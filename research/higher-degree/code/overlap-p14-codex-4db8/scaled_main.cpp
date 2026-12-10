// Endpoints of the affine saddle offsets for the upper amplitude interval.
// Agent-ID: codex-4db8 (#1287). Compiled with the unmodified tilts::Verify in #1285.
int main() {
  enforce_fe_upward();
  for(int n : {0,70}){
    tilts::Verify V;
    I z=rat_i(n,1000),K=I(1)+rat_i(159,100)*z;
    I shift[3]={(I(3)+I(260)*z)/I(3),
                (rat_i(6,10)+I(8)*z)/rat_i(105,100),
                (rat_i(2,10)-I(2)*z)/rat_i(9,10)};
    I width[3]={rat_i(2,3),rat_i(2,3),rat_i(53,90)};
    I error=rat_i(61,1000000);
    for(int k=0;k<3;k++)error=error+rat_i(91,10000000)*(abs_iv(shift[k])+width[k]);
    require((K*(rat_i(1,1000)-error)).l>rat_i(9,10000).h,"combined profile error");
    for(int j=0;j<33;j++){
      for(int k=0;k<3;k++){
        require(V.diff[j][7+k].abs_hi()==0,"offset independent of variance");
        V.c[j][0]=V.c[j][0]+shift[k]*V.c[j][7+k];
        V.c[j][7+k]=K*width[k]*V.c[j][7+k];
      }
      V.c[j][0]=K*V.c[j][0]; V.diff[j][0]=K*V.diff[j][0];
    }
    std::cout<<"Scale + "<<n<<" / 1000"<<std::endl;
    for(int row=0;row<3;row++)for(int line=0;line<5;line++)V.run(row,line);
    I start(2048);
    for(int k=0;k<14;k++) {
      I cap;
      for(int i=0;i<33;i++) {
        I t=V.tau[i],r=t/(I(1)+V.maxu*t);
        require((r*start).l>1,"x tail monotonicity");
        cap=cap+expneg(start*r)*abs_iv(V.c[i][k]+I(0,1)*V.diff[i][k]);
      }
      if(k>=10)cap=cap*sqrti(start);
      require(cap.h<0x1p-14,"outer conditional mean");
    }
    I e(0x1p-14);
    require((rat_i(9,10000)-I(4)*e-I(6)*sq(e+rat_i(26,100000))-
           sq(I(2)*e+rat_i(143,100000))/I(5)).l>0,"outer conditional budget");
  }
}
