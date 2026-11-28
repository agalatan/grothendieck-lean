// Agent-ID: gemini-c1de. Closes #918, Refs #826, #436, #177.
// Singularity-Free 1D Abel-Transform + Convex-Wedge Kernel Enclosures (j(v), k_A(v), k_B(v))
// across `peak` (STATUS.md §0), `row7` (8.13(ii) [0.831, 0.840]), and `row6` (8.13(ii) [0.822, 0.831]).
// Self-contained outward-rounded C++17 interval arithmetic (-O2 -ffp-contract=off -frounding-math -std=c++17 -pthread).

#ifdef NDEBUG
#error "certify_kernels_half_tilt.cpp requires assertions enabled; do not compile with -DNDEBUG"
#endif

#pragma STDC FP_CONTRACT OFF

#include <algorithm>
#include <array>
#include <cassert>
#include <cfenv>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <iostream>
#include <limits>
#include <map>
#include <sstream>
#include <string>
#include <thread>
#include <utility>
#include <vector>

static inline void set_fe_upward() {
  if (std::fesetround(FE_UPWARD) != 0 || std::fegetround() != FE_UPWARD) {
    std::fprintf(stderr, "FATAL: failed to enable FE_UPWARD rounding mode\n");
    std::abort();
  }
}
static inline void require_fe_upward() {
  if (std::fegetround() != FE_UPWARD) {
    std::fprintf(stderr, "FATAL: rounding mode is not FE_UPWARD\n");
    std::abort();
  }
}

struct I {
  double l, h;
  I() : l(0.0), h(0.0) {}
  explicit I(double x) : l(x), h(x) {}
  I(double lo, double hi) : l(lo), h(hi) { assert(lo <= hi); }
};

static inline double fp_b(double x) {
#if defined(__aarch64__)
  asm volatile("" : "+w"(x));
  return x;
#elif defined(__x86_64__)
  asm volatile("" : "+x"(x));
  return x;
#else
  volatile double v = x;
  return v;
#endif
}

static inline double add_up(double a, double b) { return fp_b(fp_b(a) + fp_b(b)); }
static inline double add_dn(double a, double b) { return -fp_b(fp_b(-a) + fp_b(-b)); }
static inline double sub_up(double a, double b) { return fp_b(fp_b(a) + fp_b(-b)); }
static inline double sub_dn(double a, double b) { return -fp_b(fp_b(-a) + fp_b(b)); }
static inline double mul_up(double a, double b) { return fp_b(fp_b(a) * fp_b(b)); }
static inline double mul_dn(double a, double b) { return -fp_b(fp_b(-a) * fp_b(b)); }
static inline double div_up(double a, double b) { return fp_b(fp_b(a) / fp_b(b)); }
static inline double div_dn(double a, double b) { return -fp_b(fp_b(-a) / fp_b(b)); }

static inline I operator+(I a, I b) { return I(add_dn(a.l, b.l), add_up(a.h, b.h)); }
static inline I operator-(I a, I b) { return I(sub_dn(a.l, b.h), sub_up(a.h, b.l)); }
static inline I operator-(I a) { return I(-a.h, -a.l); }

static inline I operator*(I a, I b) {
  double lo = std::min({mul_dn(a.l, b.l), mul_dn(a.l, b.h), mul_dn(a.h, b.l), mul_dn(a.h, b.h)});
  double hi = std::max({mul_up(a.l, b.l), mul_up(a.l, b.h), mul_up(a.h, b.l), mul_up(a.h, b.h)});
  return I(lo, hi);
}

static inline I sq(I a) {
  if (a.l <= 0.0 && a.h >= 0.0) {
    double m = std::max(-a.l, a.h);
    return I(0.0, mul_up(m, m));
  }
  double lo_m = std::min(std::fabs(a.l), std::fabs(a.h));
  double hi_m = std::max(std::fabs(a.l), std::fabs(a.h));
  return I(mul_dn(lo_m, lo_m), mul_up(hi_m, hi_m));
}

static inline I operator/(I a, I b) {
  assert(b.l > 0.0 || b.h < 0.0);
  double lo = std::min({div_dn(a.l, b.l), div_dn(a.l, b.h), div_dn(a.h, b.l), div_dn(a.h, b.h)});
  double hi = std::max({div_up(a.l, b.l), div_up(a.l, b.h), div_up(a.h, b.l), div_up(a.h, b.h)});
  return I(lo, hi);
}
static inline I operator/(I a, double c) { return a / I(c); }

static inline I rat(int64_t num, int64_t den) {
  assert(den > 0);
  double n = static_cast<double>(num);
  double d = static_cast<double>(den);
  assert(static_cast<int64_t>(n) == num && static_cast<int64_t>(d) == den);
  return I(div_dn(n, d), div_up(n, d));
}

static inline double sqrt_up_strict(double x) {
  assert(x >= 0.0);
  if (x == 0.0) return 0.0;
  double r = std::sqrt(x);
  while (mul_dn(r, r) < x) r = std::nextafter(r, std::numeric_limits<double>::infinity());
  return r;
}
static inline double sqrt_dn_strict(double x) {
  assert(x >= 0.0);
  if (x == 0.0) return 0.0;
  double r = std::sqrt(x);
  while (r > 0.0 && mul_up(r, r) > x) r = std::nextafter(r, 0.0);
  return r;
}
static inline I sqrt_iv(I a) {
  assert(a.h >= 0.0);
  double lo = a.l <= 0.0 ? 0.0 : sqrt_dn_strict(a.l);
  double hi = sqrt_up_strict(a.h);
  return I(lo, hi);
}
static inline double mag(I a) { return std::max(std::fabs(a.l), std::fabs(a.h)); }

static const I PI_IV(0x1.921fb54442d18p+1, 0x1.921fb54442d19p+1);
static const I HALF_PI_IV(0x1.921fb54442d18p+0, 0x1.921fb54442d19p+0);
static const I LN2_IV(0x1.62e42fefa39efp-1, 0x1.62e42fefa39f0p-1);

static double exp_pt(double x, bool upper) {
  if (x == 0.0) return 1.0;
  if (x < -700.0) return upper ? 1e-300 : 0.0;
  assert(x < 700.0);
  int k = static_cast<int>(std::floor(x / 0.6931471805599453 + 0.5));
  I r = I(x) - I(static_cast<double>(k)) * LN2_IV;
  I term(1.0), sum(1.0);
  for (int n = 1; n <= 16; ++n) {
    term = term * r / static_cast<double>(n);
    sum = sum + term;
  }
  double mr = mag(r);
  assert(mr < 0.5);
  double mr17 = 1.0;
  for (int i = 0; i < 17; ++i) mr17 = mul_up(mr17, mr);
  double rem = div_up(mul_up(2.0, mr17), 355687428096000.0);
  I er(std::max(0.0, sub_dn(sum.l, rem)), add_up(sum.h, rem));
  double scale = std::ldexp(1.0, k);
  return upper ? mul_up(er.h, scale) : mul_dn(er.l, scale);
}
static inline I expneg_iv(I x) {
  assert(x.l >= 0.0);
  return I(exp_pt(-x.h, false), exp_pt(-x.l, true));
}

static I sin_small_iv(I x) {
  I x2 = sq(x), term = x, sum = x;
  for (int k = 1; k <= 9; ++k) {
    term = (-term * x2) / static_cast<double>((2 * k) * (2 * k + 1));
    sum = sum + term;
  }
  double mx = mag(x);
  assert(mx < 1.6);
  double p21 = 1.0;
  for (int i = 0; i < 21; ++i) p21 = mul_up(p21, mx);
  double rem = div_up(p21, 51090942171709440000.0);
  return I(std::max(-1.0, sub_dn(sum.l, rem)), std::min(1.0, add_up(sum.h, rem)));
}
static I cos_small_iv(I x) {
  I x2 = sq(x), term(1.0), sum(1.0);
  for (int k = 1; k <= 9; ++k) {
    term = (-term * x2) / static_cast<double>((2 * k - 1) * (2 * k));
    sum = sum + term;
  }
  double mx = mag(x);
  assert(mx < 1.6);
  double p20 = 1.0;
  for (int i = 0; i < 20; ++i) p20 = mul_up(p20, mx);
  double rem = div_up(p20, 2432902008176640000.0);
  return I(std::max(-1.0, sub_dn(sum.l, rem)), std::min(1.0, add_up(sum.h, rem)));
}

struct Jet2 {
  I v0, v1, v2;
  Jet2() : v0(0.0), v1(0.0), v2(0.0) {}
  explicit Jet2(I c) : v0(c), v1(0.0), v2(0.0) {}
  Jet2(I a0, I a1, I a2) : v0(a0), v1(a1), v2(a2) {}
};
static inline Jet2 operator+(Jet2 a, Jet2 b) { return Jet2(a.v0 + b.v0, a.v1 + b.v1, a.v2 + b.v2); }
static inline Jet2 operator*(Jet2 a, Jet2 b) {
  return Jet2(a.v0 * b.v0, a.v0 * b.v1 + a.v1 * b.v0, a.v0 * b.v2 + a.v1 * b.v1 + a.v2 * b.v0);
}
static inline Jet2 operator*(I c, Jet2 a) { return Jet2(c * a.v0, c * a.v1, c * a.v2); }
static inline Jet2 inv_jet(Jet2 o) {
  assert(o.v0.l > 0.0 || o.v0.h < 0.0);
  I r0 = I(1.0) / o.v0;
  I r0_2 = sq(r0);
  I r1 = -(o.v1 * r0_2);
  I r2 = (sq(o.v1) * r0 - o.v2) * r0_2;
  return Jet2(r0, r1, r2);
}
static inline Jet2 operator/(Jet2 a, Jet2 b) { return a * inv_jet(b); }

// Fixed-iteration outward-verified bracketed bisection solving T*(a + b*T)^2 = H:
static inline double solve_T_lower(double Hl, double ah, double bh) {
  if (Hl <= 0.0) return 0.0;
  double hi = div_up(Hl, mul_dn(ah, ah));
  if (Hl > 1.0) {
    double c = std::cbrt(Hl / (bh * bh)) * 1.01;
    if (c < hi) {
      double ac = add_up(ah, mul_up(bh, c));
      if (mul_up(c, mul_up(ac, ac)) >= Hl) hi = c;
    }
  }
  double lo = 0.0;
  for (int it = 0; it < 48; ++it) {
    double mid = lo + 0.5 * (hi - lo);
    double am = ah + bh * mid;
    if (mid * am * am <= Hl) lo = mid;
    else hi = mid;
  }
  double blo = lo * 0.999999999999;
  double bhi = hi * 1.000000000001;
  double ablo = add_up(ah, mul_up(bh, blo));
  if (mul_up(blo, mul_up(ablo, ablo)) > Hl) blo = 0.0;
  double abhi = add_up(ah, mul_up(bh, bhi));
  if (mul_up(bhi, mul_up(abhi, abhi)) < Hl) bhi = div_up(Hl, mul_dn(ah, ah));
  for (int it = 0; it < 14; ++it) {
    double mid = blo + 0.5 * (bhi - blo);
    double am = add_up(ah, mul_up(bh, mid));
    if (mul_up(mid, mul_up(am, am)) <= Hl) blo = mid;
    else bhi = mid;
  }
  return blo;
}

static inline double solve_T_upper(double Hh, double al, double bl) {
  if (Hh <= 0.0) return 0.0;
  double hi = div_up(Hh, mul_dn(al, al));
  if (Hh > 1.0) {
    double c = std::cbrt(Hh / (bl * bl)) * 1.01;
    if (c < hi) {
      double ac = add_dn(al, mul_dn(bl, c));
      if (mul_dn(c, mul_dn(ac, ac)) >= Hh) hi = c;
    }
  }
  double lo = 0.0;
  for (int it = 0; it < 48; ++it) {
    double mid = lo + 0.5 * (hi - lo);
    double am = al + bl * mid;
    if (mid * am * am >= Hh) hi = mid;
    else lo = mid;
  }
  double blo = lo * 0.999999999999;
  double bhi = hi * 1.000000000001;
  double ablo = add_dn(al, mul_dn(bl, blo));
  if (mul_dn(blo, mul_dn(ablo, ablo)) > Hh) blo = 0.0;
  double abhi = add_dn(al, mul_dn(bl, bhi));
  if (mul_dn(bhi, mul_dn(abhi, abhi)) < Hh) bhi = div_up(Hh, mul_dn(al, al));
  for (int it = 0; it < 14; ++it) {
    double mid = blo + 0.5 * (bhi - blo);
    double am = add_dn(al, mul_dn(bl, mid));
    if (mul_dn(mid, mul_dn(am, am)) >= Hh) bhi = mid;
    else blo = mid;
  }
  return bhi;
}

static I solve_T_iv(I H, I a, I b) {
  assert(H.l >= 0.0 && a.l > 0.0 && b.l > 0.0);
  double t_lo = solve_T_lower(H.l, a.h, b.h);
  double t_hi = solve_T_upper(H.h, a.l, b.l);
  assert(t_lo <= t_hi);
  return I(t_lo, t_hi);
}

struct NodeEnc {
  double v;
  I j_iv;
  I kA_iv;
  I kB_iv;
};

// Independent 1D origin enclosure v = 0 via J_0(a, b) = 2 * int_0^inf exp(-s^2)/(a + b*s^2) ds:
static NodeEnc eval_node_zero_1d(I a, I b) {
  require_fe_upward();
  const int N = 2000;
  const I h = rat(7, 2 * N);
  const I two_h = I(2.0) * h;
  const I rem_w = sq(h) * two_h / 3.0;
  I acc(0.0);
  for (int k = 0; k < N; ++k) {
    I s_lo = rat(7 * k, N);
    I s_hi = rat(7 * (k + 1), N);
    I s_mid = rat(7 * (2 * k + 1), 2 * N);
    I mid_val = I(2.0) * expneg_iv(sq(s_mid)) / (a + b * sq(s_mid));

    I s_box(s_lo.l, s_hi.h);
    Jet2 S(s_box, I(1.0), I(0.0));
    Jet2 S2 = S * S;
    I E0 = expneg_iv(S2.v0);
    Jet2 E(E0, -(E0 * S2.v1), E0 * (I(0.5) * sq(S2.v1) - S2.v2));
    Jet2 Den = Jet2(a) + b * S2;
    Jet2 G = I(2.0) * (E / Den);
    acc = acc + two_h * mid_val + rem_w * I(-mag(G.v2), mag(G.v2));
  }
  I tail = expneg_iv(I(49.0)) / (I(7.0) * (a + I(49.0) * b));
  I J0_iv(acc.l, add_up(acc.h, tail.h));
  I sqrt_pi = sqrt_iv(PI_IV);
  I J1_iv = (sqrt_pi - a * J0_iv) / b;
  I inv_2s2 = I(1.0) / (I(2.0) * sqrt_iv(I(2.0)));

  NodeEnc out;
  out.v = 0.0;
  out.j_iv = J0_iv / 2.0;
  out.kA_iv = (J0_iv - J1_iv) / 2.0;
  out.kB_iv = J1_iv * inv_2s2;
  return out;
}

// ============================================================================
// Stage 1: 1D Completely Monotone Abel Transforms (U_D(x), U_A(x), V_B(x)) on x in [0, 25]
//   U_D(x) = 2 * int_0^inf f_D(x + s^2) ds
//   U_A(x) = 2 * int_0^inf f_A(x + s^2) ds
//   V_B(x) = 4 * int_0^inf s^2 * f_B(x + s^2) ds
// Since f_D, f_A, f_B are completely monotone (CONTENT_KERNELS.md §1 eq. (1), STATUS 2.7),
// U_D, U_A, V_B satisfy U > 0, U' <= 0, U'' >= 0 on [0, inf).
// ============================================================================
struct AbelKnot {
  double x;
  I uD, uA, vB;
};

struct AbelTable {
  std::vector<AbelKnot> knots;
  // Precomputed supporting-wedge slopes per cell [x_k, x_{k+1}] for convex lower bounds:
  struct CellBounds {
    double xl, xh, inv_dx;
    // Upper chord: U(x) <= u0_hi + (u1_hi - u0_hi) * tau, tau = (x - xl)/(xh - xl)
    // Lower wedge: U(x) >= max(u1_lo, u0_lo - d1 * tau, u1_lo + d2 * (1 - tau))
    double uD0_hi, uD1_hi, uD0_lo, uD1_lo, dD1, dD2;
    double uA0_hi, uA1_hi, uA0_lo, uA1_lo, dA1, dA2;
    double vB0_hi, vB1_hi, vB0_lo, vB1_lo, dB1, dB2;
  };
  std::vector<CellBounds> cells;

  // O(1) cell lookup for our exact 3-zone dyadic x-grid:
  //   Zone 0: [0, 1]   step 1/512 -> 512 cells (indices 0..511)
  //   Zone 1: [1, 4]   step 1/128 -> 384 cells (indices 512..895)
  //   Zone 2: [4, 25]  step 1/32  -> 672 cells (indices 896..1567)
  //   Plus sentinel [25, 25.25]   -> index 1568
  inline size_t find_cell(double x) const {
    if (x < 1.0) {
      int idx = static_cast<int>(x * 512.0);
      return static_cast<size_t>(std::clamp(idx, 0, 511));
    }
    if (x < 4.0) {
      int idx = 512 + static_cast<int>((x - 1.0) * 128.0);
      return static_cast<size_t>(std::clamp(idx, 512, 895));
    }
    int idx = 896 + static_cast<int>((x - 4.0) * 32.0);
    return static_cast<size_t>(std::clamp(idx, 896, static_cast<int>(cells.size()) - 1));
  }

  inline void eval_upper(double x, double& uD_hi, double& uA_hi, double& vB_hi) const {
    size_t k = find_cell(x);
    const auto& c = cells[k];
    double topD = std::max(c.uD0_hi, c.uD1_hi);
    double topA = std::max(c.uA0_hi, c.uA1_hi);
    double topB = std::max(c.vB0_hi, c.vB1_hi);
    if (x <= c.xl) {
      uD_hi = topD; uA_hi = topA; vB_hi = topB;
      return;
    }
    double tau_lo = std::min(1.0, mul_dn(sub_dn(x, c.xl), c.inv_dx));
    double omt_hi = sub_up(1.0, tau_lo);
    uD_hi = add_up(mul_up(omt_hi, topD), mul_up(tau_lo, c.uD1_hi));
    uA_hi = add_up(mul_up(omt_hi, topA), mul_up(tau_lo, c.uA1_hi));
    vB_hi = add_up(mul_up(omt_hi, topB), mul_up(tau_lo, c.vB1_hi));
  }

  inline void eval_lower(double x, double& uD_lo, double& uA_lo, double& vB_lo) const {
    size_t k = find_cell(x);
    const auto& c = cells[k];
    if (x >= c.xh) {
      uD_lo = c.uD1_lo; uA_lo = c.uA1_lo; vB_lo = c.vB1_lo;
      return;
    }
    double tau_hi = std::min(1.0, std::max(0.0, mul_up(sub_up(x, c.xl), c.inv_dx)));
    double omt_lo = std::max(0.0, sub_dn(1.0, tau_hi));
    if (k == 0) {
      uD_lo = add_dn(c.uD1_lo, mul_dn(c.dD2, omt_lo));
      uA_lo = add_dn(c.uA1_lo, mul_dn(c.dA2, omt_lo));
      vB_lo = add_dn(c.vB1_lo, mul_dn(c.dB2, omt_lo));
      return;
    }
    uD_lo = std::max({c.uD1_lo, sub_dn(c.uD0_lo, mul_up(c.dD1, tau_hi)), add_dn(c.uD1_lo, mul_dn(c.dD2, omt_lo))});
    uA_lo = std::max({c.uA1_lo, sub_dn(c.uA0_lo, mul_up(c.dA1, tau_hi)), add_dn(c.uA1_lo, mul_dn(c.dA2, omt_lo))});
    vB_lo = std::max({c.vB1_lo, sub_dn(c.vB0_lo, mul_up(c.dB1, tau_hi)), add_dn(c.vB1_lo, mul_dn(c.dB2, omt_lo))});
  }
};

static AbelKnot eval_abel_knot(double x, I a, I b, const std::vector<std::pair<double, double>>& s_cells) {
  require_fe_upward();
  const double T0 = 19.0;
  double H_T0_hi = mul_up(T0, mul_up(add_up(a.h, mul_up(T0, b.h)), add_up(a.h, mul_up(T0, b.h))));
  assert(H_T0_hi < 225.0);

  I x_iv(x);
  I acc_D(0.0), acc_A(0.0), acc_B(0.0);
  for (const auto& sc : s_cells) {
    double s_lo_d = sc.first, s_hi_d = sc.second;
    double s_m_d = 0.5 * (s_lo_d + s_hi_d);
    double ds_h_d = 0.5 * (s_hi_d - s_lo_d);
    I s_m(s_m_d);
    I sm2 = sq(s_m);
    I s_bx(s_lo_d, s_hi_d);
    I sb2 = sq(s_bx);
    I two_h(2.0 * ds_h_d);
    I rem_w = (sq(I(ds_h_d)) * two_h) / 3.0;

    // Point-interval midpoint:
    I H_pt = x_iv + sm2;
    I Tp = solve_T_iv(H_pt, a, b);
    I Ap = a + b * Tp, Jp = a + I(3.0) * b * Tp;
    I fDp = expneg_iv(Tp) / (Ap * Jp);
    I fAp = expneg_iv(Tp) / sq(Ap);
    I fBp = fDp / sq(Ap);

    // 1D s-Jet2 on s_bx:
    Jet2 S2(sb2, I(2.0) * s_bx, I(1.0));
    Jet2 H_s(x_iv + sb2, I(2.0) * s_bx, I(1.0));
    I T0_bx = solve_T_iv(H_s.v0, a, b);
    I A0 = a + b * T0_bx;
    I J0 = a + I(3.0) * b * T0_bx;
    I D0 = A0 * J0;
    I T1 = H_s.v1 / D0;
    I half_Dp = (I(2.0) * a + I(3.0) * b * T0_bx) * b;
    I T2 = (H_s.v2 - half_Dp * sq(T1)) / D0;
    Jet2 T_j(T0_bx, T1, T2);
    I E0 = expneg_iv(T0_bx);
    Jet2 E_j(E0, -(E0 * T1), E0 * (I(0.5) * sq(T1) - T2));
    Jet2 inv_A = inv_jet(Jet2(a) + b * T_j);
    Jet2 inv_J = inv_jet(Jet2(a) + (I(3.0) * b) * T_j);

    Jet2 fD_j = E_j * inv_A * inv_J;
    Jet2 fA_j = E_j * inv_A * inv_A;
    Jet2 s2_fB_j = S2 * (fD_j * inv_A * inv_A);

    double eD = mul_up(2.0, mul_up(rem_w.h, mag(fD_j.v2)));
    double eA = mul_up(2.0, mul_up(rem_w.h, mag(fA_j.v2)));
    double eB = mul_up(4.0, mul_up(rem_w.h, mag(s2_fB_j.v2)));

    acc_D = acc_D + two_h * (I(2.0) * fDp) + I(-eD, eD);
    acc_A = acc_A + two_h * (I(2.0) * fAp) + I(-eA, eA);
    acc_B = acc_B + two_h * (I(4.0) * sm2 * fBp) + I(-eB, eB);
  }

  // Nonnegative s >= 15 tails (s^2 >= 225 > H(19) => t >= 19):
  I eT = expneg_iv(I(T0));
  I sT = sqrt_iv(I(T0));
  I AT = a + I(T0) * b;
  double tD = (eT / (sT * AT)).h;
  double tA = ((I(3.0) * eT) / (sT * AT)).h;
  double tB = ((I(2.0) * (sT + I(1.0) / (I(2.0) * sT)) * eT) / AT).h;

  AbelKnot out;
  out.x = x;
  out.uD = I(std::max(0.0, acc_D.l), add_up(acc_D.h, tD));
  out.uA = I(std::max(0.0, acc_A.l), add_up(acc_A.h, tA));
  out.vB = I(std::max(0.0, acc_B.l), add_up(acc_B.h, tB));
  return out;
}

static AbelTable build_abel_table(I a, I b, unsigned nthreads) {
  set_fe_upward();
  std::vector<std::pair<double, double>> s_cells;
  auto add_s = [&](double sa, double sb, double st) {
    int n = static_cast<int>(std::round((sb - sa) / st));
    assert(n > 0 && sa + n * st == sb);
    for (int j = 0; j < n; ++j) s_cells.emplace_back(sa + j * st, sa + (j + 1) * st);
  };
  add_s(0.0, 2.0, 1.0 / 256.0);  // 512 cells
  add_s(2.0, 7.0, 1.0 / 64.0);   // 320 cells
  add_s(7.0, 15.0, 1.0 / 16.0);  // 128 cells -> 960 1D cells

  std::vector<double> xs;
  for (int k = 0; k < 512; ++k) xs.push_back(static_cast<double>(k) / 512.0);
  for (int k = 0; k < 384; ++k) xs.push_back(1.0 + static_cast<double>(k) / 128.0);
  for (int k = 0; k <= 672; ++k) xs.push_back(4.0 + static_cast<double>(k) / 32.0);
  xs.push_back(25.25);  // sentinel for right supporting slope at x = 25.0

  AbelTable tab;
  tab.knots.resize(xs.size());
  unsigned nt = std::min<unsigned>(nthreads, static_cast<unsigned>(xs.size()));
  std::vector<std::thread> pool;
  for (unsigned tid = 0; tid < nt; ++tid) {
    pool.emplace_back([&, tid]() {
      set_fe_upward();
      for (size_t idx = tid; idx < xs.size(); idx += nt) {
        tab.knots[idx] = eval_abel_knot(xs[idx], a, b, s_cells);
      }
    });
  }
  for (auto& th : pool) th.join();

  size_t K = xs.size() - 1;  // 1569 cells (last one [25.0, 25.25])
  tab.cells.resize(K);
  for (size_t k = 0; k < K; ++k) {
    auto& c = tab.cells[k];
    c.xl = tab.knots[k].x;
    c.xh = tab.knots[k + 1].x;
    double dx = c.xh - c.xl;
    assert(dx > 0.0 && div_dn(1.0, dx) == div_up(1.0, dx));  // exact power-of-2 dx!
    c.inv_dx = 1.0 / dx;

    c.uD0_lo = tab.knots[k].uD.l; c.uD0_hi = tab.knots[k].uD.h;
    c.uD1_lo = tab.knots[k + 1].uD.l; c.uD1_hi = tab.knots[k + 1].uD.h;
    c.uA0_lo = tab.knots[k].uA.l; c.uA0_hi = tab.knots[k].uA.h;
    c.uA1_lo = tab.knots[k + 1].uA.l; c.uA1_hi = tab.knots[k + 1].uA.h;
    c.vB0_lo = tab.knots[k].vB.l; c.vB0_hi = tab.knots[k].vB.h;
    c.vB1_lo = tab.knots[k + 1].vB.l; c.vB1_hi = tab.knots[k + 1].vB.h;

    if (k == 0) {
      c.dD1 = 0.0; c.dA1 = 0.0; c.dB1 = 0.0;  // left secant disabled at k=0 in both eval_lower and affine_mid_lo
    } else {
      double dx_prev = tab.knots[k].x - tab.knots[k - 1].x;
      c.dD1 = mul_up(dx, div_up(std::max(0.0, sub_up(tab.knots[k - 1].uD.h, c.uD0_lo)), dx_prev));
      c.dA1 = mul_up(dx, div_up(std::max(0.0, sub_up(tab.knots[k - 1].uA.h, c.uA0_lo)), dx_prev));
      c.dB1 = mul_up(dx, div_up(std::max(0.0, sub_up(tab.knots[k - 1].vB.h, c.vB0_lo)), dx_prev));
    }
    if (k + 2 >= tab.knots.size()) {
      c.dD2 = 0.0; c.dA2 = 0.0; c.dB2 = 0.0;
    } else {
      double dx_next = tab.knots[k + 2].x - tab.knots[k + 1].x;
      c.dD2 = std::max(0.0, mul_dn(dx, div_dn(sub_dn(c.uD1_lo, tab.knots[k + 2].uD.h), dx_next)));
      c.dA2 = std::max(0.0, mul_dn(dx, div_dn(sub_dn(c.uA1_lo, tab.knots[k + 2].uA.h), dx_next)));
      c.dB2 = std::max(0.0, mul_dn(dx, div_dn(sub_dn(c.vB1_lo, tab.knots[k + 2].vB.h), dx_next)));
    }
  }
  return tab;
}

// ============================================================================
// Stage 2: Precomputed Theta Partition on [0, pi/2] (N_TH = 32,768)
//   j(v)   = E_th[ sin^2(th) * U_D(v * cos^2(th)) ]
//   k_A(v) = (1/2) * E_th[ cos^2(th) * U_A(v * cos^2(th)) ]
//   k_B(v) = (1/(2*sqrt(2))) * E_th[ cos^2(th) * V_B(v * cos^2(th)) ]
// Smooth midpoint + (dth^2 / 24) curvature bound on single-knot cells, monotone fallback on knot crossings.
// ============================================================================
struct ThetaGrid {
  int n_th;
  double dth2_over_24;
  std::vector<double> c2_lo, c2_hi, s2_lo, s2_hi;
  std::vector<I> c2_mid, s2_mid;

  explicit ThetaGrid(int n = 32768)
      : n_th(n), c2_lo(n), c2_hi(n), s2_lo(n), s2_hi(n), c2_mid(n), s2_mid(n) {
    set_fe_upward();
    I dth = HALF_PI_IV / static_cast<double>(n);
    dth2_over_24 = (sq(dth) / 24.0).h;

    std::vector<I> c_nodes(n + 1), s_nodes(n + 1);
    c_nodes[0] = I(1.0);
    s_nodes[0] = I(0.0);
    for (int m = 1; m < n; ++m) {
      I th = HALF_PI_IV * rat(m, n);
      c_nodes[m] = cos_small_iv(th);
      s_nodes[m] = sin_small_iv(th);
    }
    c_nodes[n] = I(0.0);
    s_nodes[n] = I(1.0);
    for (int m = 0; m < n; ++m) {
      double cl = std::max(0.0, c_nodes[m + 1].l);
      double ch = std::min(1.0, c_nodes[m].h);
      double sl = std::max(0.0, s_nodes[m].l);
      double sh = std::min(1.0, s_nodes[m + 1].h);
      c2_lo[m] = mul_dn(cl, cl);
      c2_hi[m] = mul_up(ch, ch);
      s2_lo[m] = mul_dn(sl, sl);
      s2_hi[m] = mul_up(sh, sh);

      I th_m = HALF_PI_IV * rat(2 * m + 1, 2 * n);
      c2_mid[m] = sq(cos_small_iv(th_m));
      s2_mid[m] = sq(sin_small_iv(th_m));
    }
  }
};

static inline double affine_mid_hi(I w_m, I c2_m, double v, double xl, double inv_dx, double u0_hi, double u1_hi, double dth2_24) {
  double top0 = std::max(u0_hi, u1_hi);
  double slope = mul_dn(sub_dn(top0, u1_hi), inv_dx);
  double xm_lo = mul_dn(v, c2_m.l);
  double L_mid_hi = sub_up(top0, mul_dn(slope, std::max(0.0, sub_dn(xm_lo, xl))));
  double alpha_abs = add_up(top0, mul_up(slope, xl));
  double g2_hi = add_up(mul_up(2.0, alpha_abs), mul_up(4.0, mul_up(slope, v)));
  return add_up(mul_up(w_m.h, L_mid_hi), mul_up(dth2_24, g2_hi));
}

static inline double affine_mid_lo(I w_m, I c2_m, double v, size_t k, double xl, double inv_dx, double u0_lo, double u1_lo, double d1, double dth2_24) {
  // Smooth constant lower bound L_const(x) = u1_lo on [xl, xh]: |g''| <= 2 * u1_lo
  double rem_c = mul_up(dth2_24, mul_up(2.0, u1_lo));
  double const_lo = std::max(0.0, sub_dn(mul_dn(w_m.l, u1_lo), rem_c));
  if (k == 0) {
    return const_lo;
  }
  // Unclipped left supporting line on [xl, xh]: L_lo(x) = u0_lo - slope * (x - xl), slope = d1 * inv_dx >= 0
  double slope = mul_up(d1, inv_dx);
  double xm_hi = mul_up(v, c2_m.h);
  double L_mid_lo = sub_dn(u0_lo, mul_up(slope, std::max(0.0, sub_up(xm_hi, xl))));
  if (L_mid_lo <= 0.0) {
    return const_lo;
  }
  double alpha_abs = add_up(u0_lo, mul_up(slope, xl));
  double g2_hi = add_up(mul_up(2.0, alpha_abs), mul_up(4.0, mul_up(slope, v)));
  double line_lo = sub_dn(mul_dn(w_m.l, L_mid_lo), mul_up(dth2_24, g2_hi));
  return std::max(const_lo, line_lo);
}

static NodeEnc eval_node_from_table(double v, const AbelTable& tab, const ThetaGrid& tg, I inv_2s2) {
  require_fe_upward();
  assert(v >= 0.0 && v <= 25.0);
  double j_lo_s = 0.0, j_hi_s = 0.0;
  double a_lo_s = 0.0, a_hi_s = 0.0;
  double b_lo_s = 0.0, b_hi_s = 0.0;

  for (int m = 0; m < tg.n_th; ++m) {
    double x_lo = mul_dn(v, tg.c2_lo[m]);
    double x_hi = std::min(25.0, mul_up(v, tg.c2_hi[m]));
    size_t k_lo = tab.find_cell(x_lo);
    size_t k_hi = tab.find_cell(x_hi);
    if (k_lo == k_hi && x_lo >= tab.cells[k_lo].xl && x_hi <= tab.cells[k_lo].xh) {
      const auto& c = tab.cells[k_lo];
      const I& cm = tg.c2_mid[m];
      const I& sm = tg.s2_mid[m];
      j_hi_s = add_up(j_hi_s, affine_mid_hi(sm, cm, v, c.xl, c.inv_dx, c.uD0_hi, c.uD1_hi, tg.dth2_over_24));
      j_lo_s = add_dn(j_lo_s, affine_mid_lo(sm, cm, v, k_lo, c.xl, c.inv_dx, c.uD0_lo, c.uD1_lo, c.dD1, tg.dth2_over_24));
      a_hi_s = add_up(a_hi_s, affine_mid_hi(cm, cm, v, c.xl, c.inv_dx, c.uA0_hi, c.uA1_hi, tg.dth2_over_24));
      a_lo_s = add_dn(a_lo_s, affine_mid_lo(cm, cm, v, k_lo, c.xl, c.inv_dx, c.uA0_lo, c.uA1_lo, c.dA1, tg.dth2_over_24));
      b_hi_s = add_up(b_hi_s, affine_mid_hi(cm, cm, v, c.xl, c.inv_dx, c.vB0_hi, c.vB1_hi, tg.dth2_over_24));
      b_lo_s = add_dn(b_lo_s, affine_mid_lo(cm, cm, v, k_lo, c.xl, c.inv_dx, c.vB0_lo, c.vB1_lo, c.dB1, tg.dth2_over_24));
    } else {
      double uD_hi, uA_hi, vB_hi, uD_lo, uA_lo, vB_lo;
      tab.eval_upper(x_lo, uD_hi, uA_hi, vB_hi);
      tab.eval_lower(x_hi, uD_lo, uA_lo, vB_lo);
      j_lo_s = add_dn(j_lo_s, mul_dn(tg.s2_lo[m], uD_lo));
      j_hi_s = add_up(j_hi_s, mul_up(tg.s2_hi[m], uD_hi));
      a_lo_s = add_dn(a_lo_s, mul_dn(tg.c2_lo[m], uA_lo));
      a_hi_s = add_up(a_hi_s, mul_up(tg.c2_hi[m], uA_hi));
      b_lo_s = add_dn(b_lo_s, mul_dn(tg.c2_lo[m], vB_lo));
      b_hi_s = add_up(b_hi_s, mul_up(tg.c2_hi[m], vB_hi));
    }
  }

  double n_d = static_cast<double>(tg.n_th);
  NodeEnc out;
  out.v = v;
  out.j_iv = I(div_dn(j_lo_s, n_d), div_up(j_hi_s, n_d));
  out.kA_iv = I(div_dn(a_lo_s, 2.0 * n_d), div_up(a_hi_s, 2.0 * n_d));
  out.kB_iv = I(div_dn(b_lo_s, n_d), div_up(b_hi_s, n_d)) * inv_2s2;
  return out;
}

struct RowTarget {
  std::string name;
  int64_t a_num, a_den;
  int64_t b_num, b_den;
  int64_t rho_num, rho_den;
  double align_cap;
};

static std::string hex_d(double x) {
  char buf[64];
  std::snprintf(buf, sizeof(buf), "%a", x);
  return std::string(buf);
}

static double cell_wedge_align_hi(const std::vector<NodeEnc>& out, size_t i, I rho) {
  double dv = out[i + 1].v - out[i].v;
  assert(dv > 0.0);
  double B0 = out[i].kB_iv.h, B1 = out[i + 1].kB_iv.h;
  double mono_hi = sub_up(B0, mul_dn(rho.l, out[i + 1].kA_iv.l));
  if (i == 0 || i + 2 >= out.size()) return mono_hi;

  double dv_prev = out[i].v - out[i - 1].v;
  double dv_next = out[i + 2].v - out[i + 1].v;
  assert(dv_prev > 0.0 && dv_next > 0.0);
  double d1 = mul_up(dv, div_up(std::max(0.0, sub_up(out[i - 1].kA_iv.h, out[i].kA_iv.l)), dv_prev));
  double d2 = std::max(0.0, mul_dn(dv, div_dn(sub_dn(out[i + 1].kA_iv.l, out[i + 2].kA_iv.h), dv_next)));

  double q10 = sub_up(B0, mul_dn(rho.l, out[i].kA_iv.l));
  I L1_end(sub_dn(out[i].kA_iv.l, d1), sub_up(out[i].kA_iv.l, d1));
  double q11 = (I(B1) - rho * L1_end).h;
  double q20 = sub_up(B0, mul_dn(rho.l, add_dn(out[i + 1].kA_iv.l, d2)));
  double q21 = sub_up(B1, mul_dn(rho.l, out[i + 1].kA_iv.l));

  double end_max = std::max(std::min(q10, q20), std::min(q11, q21));
  I Q10(q10), Q11(q11), Q20(q20), Q21(q21);
  I D0 = Q10 - Q20, D1 = Q21 - Q11;
  if (D0.h > 0.0 && D1.h > 0.0 && add_dn(D0.l, D1.l) > 0.0) {
    I cross = (D1 * Q10 + D0 * Q11) / (D0 + D1);
    end_max = std::max(end_max, cross.h);
  }
  if (D0.l < 0.0 && D1.l < 0.0) {
    I M0 = -D0, M1 = -D1;
    if (add_dn(M0.l, M1.l) > 0.0) {
      I cross = (M1 * Q10 + M0 * Q11) / (M0 + M1);
      end_max = std::max(end_max, cross.h);
    }
  }
  return std::min(mono_hi, end_max);
}

static void run_self_tests() {
  set_fe_upward();
  assert(add_up(1.0, 1e-300) > 1.0);
  assert(add_dn(1.0, -1e-300) < 1.0);
  I tenth = rat(1, 10);
  assert(tenth.l < tenth.h && tenth.l < 0.1 && tenth.h >= 0.1);
  // Regression for unclipped convex-wedge extrapolation:
  // P(x) = max(1/2, 5/2 - x), N(x) = max(1/10, 3 - 2x) at nodes 0, 1, 2, 3 -> max on [1, 2] is 19/20 at x = 29/20.
  std::vector<NodeEnc> reg = {
      {0.0, I(1.0), I(3.0), I(2.5)},
      {1.0, I(1.0), I(1.0), I(1.5)},
      {2.0, I(1.0), tenth, I(0.5)},
      {3.0, I(1.0), tenth, I(0.5)},
  };
  double w_reg = cell_wedge_align_hi(reg, 1, I(1.0));
  assert(w_reg >= rat(19, 20).l && w_reg <= add_up(rat(19, 20).h, 1e-14));
}

static std::vector<NodeEnc> certify_row(const RowTarget& rt, const ThetaGrid& tg, unsigned nthreads) {
  set_fe_upward();
  I a = rat(rt.a_num, rt.a_den);
  I b = rat(rt.b_num, rt.b_den);
  I rho = rat(rt.rho_num, rt.rho_den);
  I inv_2s2 = I(1.0) / (I(2.0) * sqrt_iv(I(2.0)));

  AbelTable tab = build_abel_table(a, b, nthreads);
  // Cross-check Abel table at x = 0 against independent 1D J_0(a, b) formula:
  NodeEnc n0_1d = eval_node_zero_1d(a, b);
  NodeEnc n0_tab = eval_node_from_table(0.0, tab, tg, inv_2s2);
  assert(std::max(n0_1d.j_iv.l, n0_tab.j_iv.l) <= std::min(n0_1d.j_iv.h, n0_tab.j_iv.h));
  assert(std::max(n0_1d.kA_iv.l, n0_tab.kA_iv.l) <= std::min(n0_1d.kA_iv.h, n0_tab.kA_iv.h));
  assert(std::max(n0_1d.kB_iv.l, n0_tab.kB_iv.l) <= std::min(n0_1d.kB_iv.h, n0_tab.kB_iv.h));

  std::vector<double> vs;
  auto add_v_zone = [&](double va, double vb, double st) {
    int n = static_cast<int>(std::round((vb - va) / st));
    assert(n > 0 && va + n * st == vb);
    for (int j = 0; j <= n; ++j) vs.push_back(va + j * st);
  };
  add_v_zone(0.0, 0.125, 1.0 / 256.0);   // 32 cells near origin
  add_v_zone(0.125, 0.3125, 1.0 / 64.0); // 12 cells
  add_v_zone(0.3125, 0.6875, 1.0 / 256.0); // 96 cells across [5/16, 11/16] alignment dome
  add_v_zone(0.6875, 2.0, 1.0 / 64.0);   // 84 cells
  add_v_zone(2.0, 6.0, 1.0 / 16.0);      // 64 cells
  add_v_zone(6.0, 25.0, 0.5);            // 38 cells -> 327 nodes
  std::sort(vs.begin(), vs.end());
  vs.erase(std::unique(vs.begin(), vs.end()), vs.end());

  std::vector<NodeEnc> out(vs.size());
  out[0].v = 0.0;
  out[0].j_iv = I(std::max(n0_1d.j_iv.l, n0_tab.j_iv.l), std::min(n0_1d.j_iv.h, n0_tab.j_iv.h));
  out[0].kA_iv = I(std::max(n0_1d.kA_iv.l, n0_tab.kA_iv.l), std::min(n0_1d.kA_iv.h, n0_tab.kA_iv.h));
  out[0].kB_iv = I(std::max(n0_1d.kB_iv.l, n0_tab.kB_iv.l), std::min(n0_1d.kB_iv.h, n0_tab.kB_iv.h));

  unsigned nt = std::min<unsigned>(nthreads, static_cast<unsigned>(vs.size() - 1));
  std::vector<std::thread> pool;
  for (unsigned tid = 0; tid < nt; ++tid) {
    pool.emplace_back([&, tid]() {
      set_fe_upward();
      for (size_t idx = 1 + tid; idx < vs.size(); idx += nt) {
        out[idx] = eval_node_from_table(vs[idx], tab, tg, inv_2s2);
      }
    });
  }
  for (auto& th : pool) th.join();

  double max_wedge_align = 0.0;
  for (size_t i = 0; i + 1 < out.size(); ++i) {
    double whi = cell_wedge_align_hi(out, i, rho);
    max_wedge_align = std::max(max_wedge_align, whi);
    assert(whi < rt.align_cap);
  }
  assert(out.back().v == 25.0 && out.back().kB_iv.h < rt.align_cap);
  std::fprintf(stderr, "[%s] certified %zu exact dyadic v-nodes on [0, 25], max convex-wedge alignment = %.8f < %.8f\n",
               rt.name.c_str(), out.size(), max_wedge_align, rt.align_cap);
  return out;
}

int main(int argc, char** argv) {
  run_self_tests();

  std::string out_path = "cert_kernels.json";
  bool control_bad_rho = false;
  unsigned nthreads = std::max(1u, std::thread::hardware_concurrency());

  for (int i = 1; i < argc; ++i) {
    if (std::strcmp(argv[i], "--out") == 0 && i + 1 < argc) {
      out_path = argv[++i];
    } else if (std::strcmp(argv[i], "--threads") == 0 && i + 1 < argc) {
      nthreads = static_cast<unsigned>(std::atoi(argv[++i]));
    } else if (std::strcmp(argv[i], "--control-bad-rho") == 0) {
      control_bad_rho = true;
    } else {
      std::fprintf(stderr, "Unknown arg: %s\n", argv[i]);
      return 2;
    }
  }

  if (control_bad_rho) {
    I a = rat(679519, 1250000), b = rat(673221, 5000000), rho_bad = rat(52, 100);
    NodeEnc n0 = eval_node_zero_1d(a, b);
    double diff_hi = sub_up(n0.kB_iv.h, mul_dn(rho_bad.l, n0.kA_iv.l));
    if (!(diff_hi < -0.005)) {
      std::fprintf(stderr, "CONTROL FAILED: expected negative alignment at rho=0.52\n");
      return 1;
    }
    std::printf("CONTROL_PASS[bad_rho]: diff_hi = %.8f < 0\n", diff_hi);
    return 0;
  }

  ThetaGrid tg(32768);
  std::vector<RowTarget> targets = {
      {"peak", 699, 1250, 179, 1250, 5053, 10000, 0.0069995},
      {"row7", 5514887, 10000000, 1395547, 10000000, 5067, 10000, 0.0070350},
      {"row6", 679519, 1250000, 673221, 5000000, 1273, 2500, 0.0069950},
  };

  set_fe_upward();
  I tenth = rat(1, 10);
  I inv24 = rat(1, 24);
  std::ostringstream oss;
  oss << "{\"format\":\"abel-gaussian-kernels-v1\",\"self_tests_passed\":true,"
      << "\"rounding_controls\":{\"tenth\":[\"" << hex_d(tenth.l) << "\",\"" << hex_d(tenth.h) << "\"],"
      << "\"inv24\":[\"" << hex_d(inv24.l) << "\",\"" << hex_d(inv24.h) << "\"]},\"targets\":{";
  for (size_t ti = 0; ti < targets.size(); ++ti) {
    const auto& rt = targets[ti];
    auto nodes = certify_row(rt, tg, nthreads);
    if (ti > 0) oss << ",";
    oss << "\"" << rt.name << "\":{\"a\":\"" << rt.a_num << "/" << rt.a_den << "\","
        << "\"b\":\"" << rt.b_num << "/" << rt.b_den << "\","
        << "\"rho\":\"" << rt.rho_num << "/" << rt.rho_den << "\","
        << "\"nodes\":[";
    for (size_t ni = 0; ni < nodes.size(); ++ni) {
      const auto& nd = nodes[ni];
      if (ni > 0) oss << ",";
      oss << "[\"" << hex_d(nd.v) << "\","
          << "[\"" << hex_d(nd.j_iv.l) << "\",\"" << hex_d(nd.j_iv.h) << "\"],"
          << "[\"" << hex_d(nd.kA_iv.l) << "\",\"" << hex_d(nd.kA_iv.h) << "\"],"
          << "[\"" << hex_d(nd.kB_iv.l) << "\",\"" << hex_d(nd.kB_iv.h) << "\"]]";
    }
    oss << "]}";
  }
  oss << "}}\n";

  std::ofstream ofs(out_path, std::ios::binary);
  if (!ofs) {
    std::fprintf(stderr, "Failed to open %s\n", out_path.c_str());
    return 1;
  }
  ofs << oss.str();
  return 0;
}
