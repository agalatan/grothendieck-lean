// Numerical part of Solver. Agent-ID: codex-4db8 (#1289).
// Reflect the trial coordinates into the old eigenbasis before evaluating
// the objective. Apply the inverse to the gradient. Neither the rotations
// nor floating point orthogonality are assumptions of the proof.
Row original[D]{}, ref[D]{}, axis[D]{};
int sym[D]{};
double length[D]{};

void rotate_trial(Vec& y, bool forward) const {
  for (int a=1; a<=m; ++a) {
    int i=forward ? m-a+1 : a;
    for (int k=0; k<L; ++k) {
      double dot=0;
      for (int j=i; j<D; ++j) dot+=ref[i][j]*y[k*D+j];
      dot*=length[i];
      for (int j=i; j<D; ++j) y[k*D+j]-=ref[i][j]*dot;
    }
  }
}

void select(int j, Row dir, int tag0) {
  require(j==m+1 && j<D,"next axis");
  double z=0;
  for (int i=j; i<D; ++i) z+=dir[i]*dir[i];
  z=sqrt(z);
  require(z>0,"zero projection");
  for (int i=j; i<D; ++i) dir[i]/=z;
  if (dir[j]>0) for (int i=j; i<D; ++i) dir[i]*=-1;
  ref[j]=dir;
  ref[j][j]-=1;
  length[j]=1/(1-dir[j]);
  Vec v{};
  v[j]=1;
  ++m;
  rotate_trial(v,true);
  --m;

  // The actual projection used by boxes() is the row in the original
  // coefficient basis. Check it before any range or symmetry reduction.
  sym[j]=tag0;
  proj[j].fill(0);
  for (int i=1; i<D; ++i) {
    axis[j][i]=v[i];
    if (tag0>=0 && tag[i]!=tag0) continue;
    for (int k=1; k<D; ++k) proj[j][k]+=v[i]*original[i][k];
  }
  I norm;
  for (int k=1; k<D; ++k) {
    require(is_finite_d(proj[j][k]),"finite projection");
    require(tag0<0 || parity(k)==tag0 || proj[j][k]==0,"character");
    norm=norm+sq(I(proj[j][k]));
  }
  require(norm.l>0 && norm.h<=16,"short projection");
}

bool screen(const Mat& z, const Box& b, double inc) const {
  Mat a=z;
  for (int i=1; i<=m; ++i) {
    double u=t[i]+inc;
    a[0]+=u*(b.c[i]*b.c[i]-b.r[i]*b.r[i]);
    for (int k=1; k<D; ++k) if (axis[i][k]) {
      double h=u*axis[i][k];
      a[D*k]-=h*b.c[i];
      for (int l=1; l<=k; ++l) a[D*k+l]+=h*axis[i][l];
    }
  }
  return pd(a);
}
