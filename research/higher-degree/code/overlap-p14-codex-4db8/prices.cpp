// Direct quadratic prices for all six plus and nine minus factors. #1273, codex-4db8.
#define main h8gen_original_main
#include "../h8-general-g80-gemini-41f5/certify_h8_general.cpp"
#undef main
using namespace h8gen;
namespace {
int count=0;
void verify(const RowCtx& q,double l,double h,int level=0) {
  require(level<9,"price check failed");
  auto s=std::make_unique<SlabData>();
  int n=level>3?48:32;
  if (eval_slab(q,l,h,n,level>3?0.03125:0.0625,false,*s)) {
    int m[6]={460,305,275,275,265,305};
    auto A=s->N6_odd;
    auto B=s->U9;
    for (int i=0;i<6;i++) A[i][i]=A[i][i]+rat_i(m[i],100)-q.p2;
    A[0][2]=A[2][0]=A[0][2]+I(1);
    A[1][3]=A[3][1]=A[1][3]+rat_i(120,100);
    A[0][5]=A[5][0]=A[0][5]-rat_i(60,100);
    A[2][5]=A[5][2]=A[2][5]+rat_i(145,100);
    for (int i=0;i<9;i++) for (int j=0;j<9;j++)
      B[i][j]=B[i][j]+s->V9[i][j]-(i==j?(i<2?rat_i(9,5):I(1)):I());
    if (sym_interval_lam_max_hi<6>(A)<0 && sym_interval_lam_max_hi<9>(B)<0) {
      count++;
      return;
    }
  }
  double mid=0.5*(l+h);
  verify(q,l,mid,level+1);
  verify(q,mid,h,level+1);
}
}
int main() {
  enforce_fe_upward();
  RowCtx q(G80_ROWS[8]);
  require(q.spec.t_num==8400,"row index");
  // entropy.py covers the whole exterior b >= 3 by a Poisson kernel.
  for (int i=0;i<48;i++) {
    verify(q,i/16.,(i+1)/16.);
    if (i%16==15) std::cout << "Through " << (i+1)/16 << " in " << count << " slabs.\n" << std::flush;
  }
}
