// certify_h8_general.cpp
// Self-contained zero-libm C++17 outward-rounded IEEE-754 interval certifier for
// General All-Sector Finite-Amplitude H8 Analysis on witness g80 = (1, -4/5, 341/2500)
// (Refs #453, #627, #922; builds on landed G80LC row 4.59, G80H67 row 4.61, SH8G row 4.62, H8FIN row 4.63):
//   1. Theorem 2 (4-Pair Gauge-Invariant Zero-Mean Wiener-Ito Form K_inv, 14-Row ALL-15 Closure, & Lower-Row Profiles):
//      Using K_inv on {(0,2),(0,5),(2,5),(1,3)} with rational weights (-12/5, +29/20, -5/2, -12/5)
//      and curvature-maximizing per-slab A(s) selection:
//        - Rescues row 0.8300 (P14-P15) to global zero-excess closure kappa_15^ret < 1, E_{max,15} == 0,
//          extending global ALL-15-SECTOR finite-amplitude closure to all 14 rows 0.8300..0.8860;
//        - Boosts effective odd-quintic curvature mu_{5,eff} on 0.8400..0.8860 by >100x (vs H8FIN);
//        - Extends certified finite-amplitude ALL-15 allowance profiles E_{max,15}(s) & mu_{5,eff} > 0
//          across 0.7400..0.8200 (giving all 21 rows 0.7400..0.8860).
//   2. Theorem 3 (Quartic-in-sigma All-Dimension Wiener-Ito Parseval Bounds for L_odd):
//      Encloses L_{m,j} = sup_{s > 0} |G_m(s) - G_m(0)| / s^2 across all s in (0, inf) for m = 0..5
//      on all 21 g80 rows ((0, 1/8] shifted-polar Jet<2> + [1/8, 1/2] GL2+Jet<4> MVT + [1/2, 9] BivJet12 + [9, inf) tail).
//   3. Theorem 4 (All-Dimension Arbitrary Finite-Amplitude ALL-15 Closure on Extremal chi=42 1D Junta):
//      With retained cubic h-defenders D_{3,h} in V_{1,1} (+) V_{2,0}, certifies all-dimension
//      arbitrary finite-amplitude 14-remote-sector deficit share < 7/20 = 0.35 (and full 15-sector
//      payoff < C_{cert,j}) across all 56 extremal chi = 42 1D Wick-junta points (14 rows x 4 scales).
//   4. Theorem 5 (Nonzero (A, B) Core Cross-Coupling: Rank-Zero Threshold B_{crit,j}, Unshifted KJSEC
//      All-17-Sector Large-s Exterior s >= s_{ext,j} for Tilt 1 & Tilt 2, Zero-H5 Linear-in-V_r
//      Coupling Constant K_{AB,j}, and R^3-Lifted eps-Regularized Shifted-Core Slices across B_{crit,j}).
//
// Zero external dependencies; zero calls to libm transcendental or sqrt/ldexp/strtod routines.
// Build:
//   c++ -std=c++17 -O3 -ffp-contract=off -frounding-math -pthread -Wall -Wextra -Werror certify_h8_general.cpp -o certify_h8_general
//
// Agent-ID: gemini-41f5

#ifdef NDEBUG
#error "NDEBUG is forbidden in certify_h8_general.cpp"
#endif

#ifdef __clang__
#pragma STDC FENV_ACCESS ON
#endif

#include <algorithm>
#include <array>
#include <cfenv>
#include <chrono>
#include <cstdint>
#include <cstring>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <limits>
#include <memory>
#include <mutex>
#include <sstream>
#include <stdexcept>
#include <string>
#include <thread>
#include <utility>
#include <vector>

namespace h8gen {

inline void require(bool cond, const std::string& msg) {
  if (!cond) throw std::runtime_error("CERTIFICATION FAILURE: " + msg);
}

// ============================================================================
// 1. Embedded FIPS 180-4 SHA-256
// ============================================================================
struct Sha256 {
  uint32_t h[8];
  uint8_t buf[64];
  uint64_t len;
  Sha256() {
    h[0]=0x6a09e667u; h[1]=0xbb67ae85u; h[2]=0x3c6ef372u; h[3]=0xa54ff53au;
    h[4]=0x510e527fu; h[5]=0x9b05688cu; h[6]=0x1f83d9abu; h[7]=0x5be0cd19u;
    len = 0;
  }
  static inline uint32_t rotr(uint32_t x, uint32_t n) { return (x >> n) | (x << (32 - n)); }
  void block(const uint8_t b[64]) {
    static const uint32_t k[64] = {
      0x428a2f98u,0x71374491u,0xb5c0fbcfu,0xe9b5dba5u,0x3956c25bu,0x59f111f1u,0x923f82a4u,0xab1c5ed5u,
      0xd807aa98u,0x12835b01u,0x243185beu,0x550c7dc3u,0x72be5d74u,0x80deb1feu,0x9bdc06a7u,0xc19bf174u,
      0xe49b69c1u,0xefbe4786u,0x0fc19dc6u,0x240ca1ccu,0x2de92c6fu,0x4a7484aau,0x5cb0a9dcu,0x76f988dau,
      0x983e5152u,0xa831c66du,0xb00327c8u,0xbf597fc7u,0xc6e00bf3u,0xd5a79147u,0x06ca6351u,0x14292967u,
      0x27b70a85u,0x2e1b2138u,0x4d2c6dfcu,0x53380d13u,0x650a7354u,0x766a0abbu,0x81c2c92eu,0x92722c85u,
      0xa2bfe8a1u,0xa81a664bu,0xc24b8b70u,0xc76c51a3u,0xd192e819u,0xd6990624u,0xf40e3585u,0x106aa070u,
      0x19a4c116u,0x1e376c08u,0x2748774cu,0x34b0bcb5u,0x391c0cb3u,0x4ed8aa4au,0x5b9cca4fu,0x682e6ff3u,
      0x748f82eeu,0x78a5636fu,0x84c87814u,0x8cc70208u,0x90befffau,0xa4506cebu,0xbef9a3f7u,0xc67178f2u
    };
    uint32_t w[64];
    for (int i = 0; i < 16; ++i)
      w[i] = (uint32_t(b[4*i])<<24)|(uint32_t(b[4*i+1])<<16)|(uint32_t(b[4*i+2])<<8)|uint32_t(b[4*i+3]);
    for (int i = 16; i < 64; ++i) {
      uint32_t s0 = rotr(w[i-15],7)^rotr(w[i-15],18)^(w[i-15]>>3);
      uint32_t s1 = rotr(w[i-2],17)^rotr(w[i-2],19)^(w[i-2]>>10);
      w[i] = w[i-16] + s0 + w[i-7] + s1;
    }
    uint32_t a=h[0],bb=h[1],c=h[2],d=h[3],e=h[4],f=h[5],g=h[6],hh=h[7];
    for (int i = 0; i < 64; ++i) {
      uint32_t S1 = rotr(e,6)^rotr(e,11)^rotr(e,25);
      uint32_t ch = (e&f)^((~e)&g);
      uint32_t t1 = hh + S1 + ch + k[i] + w[i];
      uint32_t S0 = rotr(a,2)^rotr(a,13)^rotr(a,22);
      uint32_t maj = (a&bb)^(a&c)^(bb&c);
      uint32_t t2 = S0 + maj;
      hh=g; g=f; f=e; e=d+t1; d=c; c=bb; bb=a; a=t1+t2;
    }
    h[0]+=a; h[1]+=bb; h[2]+=c; h[3]+=d; h[4]+=e; h[5]+=f; h[6]+=g; h[7]+=hh;
  }
  void update(const uint8_t* data, size_t n) {
    size_t idx = size_t(len & 63u);
    len += n;
    for (size_t i = 0; i < n; ++i) {
      buf[idx++] = data[i];
      if (idx == 64) { block(buf); idx = 0; }
    }
  }
  std::string hex() {
    uint64_t bits = len * 8u;
    uint8_t pad = 0x80u, zero = 0;
    update(&pad, 1);
    while ((len & 63u) != 56u) update(&zero, 1);
    uint8_t bl[8];
    for (int i = 0; i < 8; ++i) bl[i] = uint8_t((bits >> (56 - 8*i)) & 0xffu);
    update(bl, 8);
    std::ostringstream oss;
    oss << std::hex << std::setfill('0');
    for (int i = 0; i < 8; ++i) oss << std::setw(8) << h[i];
    return oss.str();
  }
};

inline std::string sha256_file(const std::string& path) {
  std::ifstream in(path, std::ios::binary);
  require(bool(in), "cannot open file for SHA-256: " + path);
  Sha256 s;
  char b[8192];
  while (in.read(b, sizeof(b)) || in.gcount() > 0)
    s.update(reinterpret_cast<const uint8_t*>(b), size_t(in.gcount()));
  return s.hex();
}

// ============================================================================
// 2. Outward-Rounded IEEE-754 Binary64 Interval Core (Hardware FE_UPWARD, Zero libm!)
// ============================================================================
static_assert(std::numeric_limits<double>::is_iec559, "IEEE-754 binary64 required");

inline bool is_nan_d(double x) {
  uint64_t u; std::memcpy(&u, &x, 8);
  return ((u >> 52) & 0x7ffull) == 0x7ffull && (u & 0x000fffffffffffffull) != 0ull;
}
inline bool is_finite_d(double x) {
  uint64_t u; std::memcpy(&u, &x, 8);
  return ((u >> 52) & 0x7ffull) != 0x7ffull;
}
inline double dabs(double x) { return (x < 0.0) ? -x : x; }
inline int64_t iceil_i64(double x) {
  int64_t i = static_cast<int64_t>(x);
  return (double(i) < x) ? (i + 1) : i;
}
inline int64_t ifloor_i64(double x) {
  int64_t i = static_cast<int64_t>(x);
  return (double(i) > x) ? (i - 1) : i;
}

#if defined(__aarch64__)
inline double keep_fp(double x) { asm volatile("" : "+w"(x)); return x; }
#elif defined(__x86_64__)
inline double keep_fp(double x) { asm volatile("" : "+x"(x)); return x; }
#else
inline double keep_fp(double x) { volatile double v = x; return v; }
#endif

inline double add_up(double a, double b) { return keep_fp(keep_fp(a) + keep_fp(b)); }
inline double add_dn(double a, double b) { return -keep_fp(keep_fp(-a) + keep_fp(-b)); }
inline double sub_up(double a, double b) { return keep_fp(keep_fp(a) - keep_fp(b)); }
inline double sub_dn(double a, double b) { return -keep_fp(keep_fp(b) - keep_fp(a)); }
inline double mul_up(double a, double b) { return keep_fp(keep_fp(a) * keep_fp(b)); }
inline double mul_dn(double a, double b) { return -keep_fp(keep_fp(-a) * keep_fp(b)); }
inline double div_up(double a, double b) { return keep_fp(keep_fp(a) / keep_fp(b)); }
inline double div_dn(double a, double b) { return -keep_fp(keep_fp(-a) / keep_fp(b)); }

inline void enforce_fe_upward() {
  require(std::fesetround(FE_UPWARD) == 0, "std::fesetround(FE_UPWARD) failed");
  require(std::fegetround() == FE_UPWARD, "FE_UPWARD rounding mode required");
  require(add_up(1.0, 1e-300) > 1.0 && add_dn(1.0, -1e-300) < 1.0, "FE_UPWARD add probe failed");
  require(mul_up(1.0 + 1e-15, 1.0 + 1e-15) > mul_dn(1.0 + 1e-15, 1.0 + 1e-15), "FE_UPWARD mul probe failed");
  require(div_up(1.0, 3.0) > div_dn(1.0, 3.0), "FE_UPWARD div probe failed");
}

// Outward-rounded decimal console formatters (upper bounds ceil, lower bounds floor):
inline std::string fmt_outward_dec(double x, int digits, bool upper) {
  int64_t scale = 1;
  for (int i = 0; i < digits; ++i) scale *= 10;
  double sc = static_cast<double>(scale);
  int64_t n = upper ? iceil_i64(mul_up(x, sc)) : ifloor_i64(mul_dn(x, sc));
  bool neg = (n < 0);
  uint64_t an = neg ? uint64_t(-n) : uint64_t(n);
  uint64_t usc = uint64_t(scale);
  std::ostringstream oss;
  oss << (neg ? "-" : "+") << (an / usc) << "." << std::setw(digits) << std::setfill('0') << (an % usc);
  return oss.str();
}

inline double ulp_down_pos(double x) {
  if (x <= 0.0) return 0.0;
  uint64_t u; std::memcpy(&u, &x, 8);
  --u;
  double r; std::memcpy(&r, &u, 8); return r;
}
inline double ulp_up_pos(double x) {
  if (x == 0.0) return std::numeric_limits<double>::denorm_min();
  uint64_t u; std::memcpy(&u, &x, 8);
  ++u;
  double r; std::memcpy(&r, &u, 8); return r;
}

inline double newton_sqrt_seed(double x) {
  if (x <= 0.0) return 0.0;
  uint64_t u; std::memcpy(&u, &x, 8);
  uint64_t exp_bits = (u >> 52) & 0x7ffull;
  double s;
  if (exp_bits == 0) {
    double x_norm = x * 18014398509481984.0;
    uint64_t un; std::memcpy(&un, &x_norm, 8);
    uint64_t us = (un >> 1) + (0x3ff0000000000000ull >> 1);
    std::memcpy(&s, &us, 8);
    for (int i = 0; i < 6; ++i) s = 0.5 * (s + x_norm / s);
    return s * (1.0 / 134217728.0);
  }
  uint64_t us = (u >> 1) + (0x3ff0000000000000ull >> 1);
  std::memcpy(&s, &us, 8);
  for (int i = 0; i < 6; ++i) s = 0.5 * (s + x / s);
  return s;
}

inline int eighth_octave_bin(double x) {
  if (!is_finite_d(x) || x >= 256.0) return 96;
  if (x <= 0.0625) return 0;
  uint64_t u; std::memcpy(&u, &x, 8);
  int exp2 = int((u >> 52) & 0x7ffu) - 1023;
  int q = int((u >> 49) & 7u);
  int idx = (exp2 + 4) * 8 + q;
  if (idx < 0) return 0;
  if (idx > 95) return 95;
  return idx;
}

inline std::string dyadic_json(double x) {
  require(is_finite_d(x), "non-finite double in dyadic_json");
  if (x == 0.0) return "[0,0,0]";
  uint64_t u; std::memcpy(&u, &x, 8);
  int sign = int((u >> 63) & 1u);
  int biased = int((u >> 52) & 0x7ffu);
  uint64_t frac = u & 0x000fffffffffffffull;
  uint64_t mant = (biased == 0) ? frac : ((1ull << 52) | frac);
  int exp2 = (biased == 0) ? (1 - 1023 - 52) : (biased - 1023 - 52);
  std::ostringstream oss;
  oss << "[" << sign << "," << mant << "," << exp2 << "]";
  return oss.str();
}

struct I {
  double l, h;
  constexpr I() : l(0.0), h(0.0) {}
  constexpr explicit I(double v) : l(v), h(v) {}
  I(double lo, double hi) : l(lo), h(hi) {
    if (is_nan_d(lo) || is_nan_d(hi) || lo > hi)
      throw std::runtime_error("invalid interval");
  }
  double mid() const {
    double m = 0.5 * l + 0.5 * h;
    return (m < l) ? l : ((m > h) ? h : m);
  }
  double abs_hi() const { return std::max(-l, h); }
};

inline I abs_iv(I a) {
  if (a.l >= 0.0) return a;
  if (a.h <= 0.0) return I(-a.h, -a.l);
  return I(0.0, std::max(-a.l, a.h));
}

inline std::string iv_json(const I& v) {
  std::ostringstream oss;
  oss << std::setprecision(17)
      << "{\"lo\":" << v.l << ",\"hi\":" << v.h
      << ",\"lo_dy\":" << dyadic_json(v.l)
      << ",\"hi_dy\":" << dyadic_json(v.h) << "}";
  return oss.str();
}

inline I rat_i(int64_t num, int64_t den) {
  constexpr int64_t MAX_EXACT = (1LL << 53) - 1;
  require(den > 0 && den <= MAX_EXACT && num >= -MAX_EXACT && num <= MAX_EXACT, "rat_i exact int53 range");
  if (num == 0) return I(0.0);
  double n = static_cast<double>(num), d = static_cast<double>(den);
  return I(div_dn(n, d), div_up(n, d));
}

inline I operator+(I a, I b) { return I(add_dn(a.l, b.l), add_up(a.h, b.h)); }
inline I operator-(I a, I b) { return I(sub_dn(a.l, b.h), sub_up(a.h, b.l)); }
inline I operator-(I a) { return I(-a.h, -a.l); }
inline I operator*(I a, I b) {
  if ((a.l == 0.0 && a.h == 0.0) || (b.l == 0.0 && b.h == 0.0)) return I(0.0);
  if (a.l >= 0.0) {
    if (b.l >= 0.0) return I(mul_dn(a.l, b.l), mul_up(a.h, b.h));
    if (b.h <= 0.0) return I(mul_dn(a.h, b.l), mul_up(a.l, b.h));
    return I(mul_dn(a.h, b.l), mul_up(a.h, b.h));
  }
  if (a.h <= 0.0) {
    if (b.l >= 0.0) return I(mul_dn(a.l, b.h), mul_up(a.h, b.l));
    if (b.h <= 0.0) return I(mul_dn(a.h, b.h), mul_up(a.l, b.l));
    return I(mul_dn(a.l, b.h), mul_up(a.l, b.l));
  }
  if (b.l >= 0.0) return I(mul_dn(a.l, b.h), mul_up(a.h, b.h));
  if (b.h <= 0.0) return I(mul_dn(a.h, b.l), mul_up(a.l, b.l));
  return I(std::min(mul_dn(a.l, b.h), mul_dn(a.h, b.l)), std::max(mul_up(a.l, b.l), mul_up(a.h, b.h)));
}
inline I sq(I a) {
  if (a.l >= 0.0) return I(mul_dn(a.l, a.l), mul_up(a.h, a.h));
  if (a.h <= 0.0) return I(mul_dn(a.h, a.h), mul_up(a.l, a.l));
  double m = std::max(-a.l, a.h);
  return I(0.0, mul_up(m, m));
}
inline I inv_pos(I b) {
  require(b.l > 0.0, "inv_pos");
  return I(div_dn(1.0, b.h), div_up(1.0, b.l));
}
inline I operator/(I a, I b) {
  if (b.l > 0.0) return a * inv_pos(b);
  require(b.h < 0.0, "div0");
  return (-a) * inv_pos(-b);
}
inline I sqrti(I a) {
  require(a.l >= 0.0, "sqrti");
  if (!is_finite_d(a.l)) return I(std::numeric_limits<double>::infinity(), std::numeric_limits<double>::infinity());
  double lo = 0.0;
  if (a.l > 0.0) {
    lo = newton_sqrt_seed(a.l);
    if (lo <= 0.0 || !is_finite_d(lo)) lo = std::numeric_limits<double>::denorm_min();
    while (lo > 0.0 && mul_up(lo, lo) > a.l) lo = ulp_down_pos(lo);
    while (mul_up(ulp_up_pos(lo), ulp_up_pos(lo)) <= a.l) lo = ulp_up_pos(lo);
  }
  double hi = 0.0;
  if (!is_finite_d(a.h)) {
    hi = std::numeric_limits<double>::infinity();
  } else if (a.h > 0.0) {
    hi = newton_sqrt_seed(a.h);
    if (hi <= 0.0 || !is_finite_d(hi)) hi = std::numeric_limits<double>::denorm_min();
    while (mul_dn(hi, hi) < a.h) hi = ulp_up_pos(hi);
    while (hi > lo && mul_dn(ulp_down_pos(hi), ulp_down_pos(hi)) >= a.h) hi = ulp_down_pos(hi);
  }
  require(lo == 0.0 || mul_up(lo, lo) <= a.l, "sqrti_lo_post");
  require(a.h == 0.0 ? (hi == 0.0) : (!is_finite_d(hi) || mul_dn(hi, hi) >= a.h), "sqrti_hi_post");
  return I(lo, hi);
}
inline I expneg(I x) {
  require(x.l >= 0.0, "expneg");
  auto eval_lo = [](double xv) -> double {
    if (xv <= 0.0) return 1.0;
    if (xv >= 746.0) return 0.0;
    int k = 0; I yi(xv);
    while (yi.h > 0.03125) { yi = yi * I(0.5); ++k; }
    I sum(1.0), term(1.0);
    for (int n = 1; n <= 11; ++n) {
      term = (term * yi) / I(double(n));
      sum = (n % 2 == 1) ? (sum - term) : (sum + term);
    }
    double lo = std::max(0.0, sum.l);
    for (int j = 0; j < k; ++j) lo = std::max(0.0, mul_dn(lo, lo));
    return lo;
  };
  auto eval_hi = [](double xv) -> double {
    if (xv <= 0.0) return 1.0;
    if (xv >= 746.0) return std::numeric_limits<double>::denorm_min();
    int k = 0; I yi(xv);
    while (yi.h > 0.03125) { yi = yi * I(0.5); ++k; }
    I sum(1.0), term(1.0);
    for (int n = 1; n <= 12; ++n) {
      term = (term * yi) / I(double(n));
      sum = (n % 2 == 1) ? (sum - term) : (sum + term);
    }
    double hi = std::min(1.0, sum.h);
    for (int j = 0; j < k; ++j) hi = std::min(1.0, mul_up(hi, hi));
    return hi;
  };
  return I(eval_lo(x.h), eval_hi(x.l));
}
inline I verified_atan_inv(int64_t q) {
  I iq = rat_i(1, q), iq2 = sq(iq), sum(0.0), p = iq;
  for (int k = 0; k < 16; ++k) {
    I term = p / I(double(2*k + 1));
    sum = (k % 2 == 0) ? (sum + term) : (sum - term);
    p = p * iq2;
  }
  I rem = p / I(33.0);
  return I(sub_dn(sum.l, rem.h), add_up(sum.h, rem.h));
}
inline I verified_pi() {
  static const I pi_v = I(16.0) * verified_atan_inv(5) - I(4.0) * verified_atan_inv(239);
  return pi_v;
}

template <int D>
struct Jet {
  std::array<I, D + 1> c;
  Jet() { c.fill(I(0.0)); }
  explicit Jet(I v0) { c.fill(I(0.0)); c[0] = v0; }
  static Jet var(I v0) { Jet j(v0); if constexpr (D >= 1) j.c[1] = I(1.0); return j; }
};
template <int D> inline Jet<D> operator+(const Jet<D>& a, const Jet<D>& b) {
  Jet<D> r; for (int k = 0; k <= D; ++k) r.c[k] = a.c[k] + b.c[k]; return r;
}
template <int D> inline Jet<D> operator-(const Jet<D>& a, const Jet<D>& b) {
  Jet<D> r; for (int k = 0; k <= D; ++k) r.c[k] = a.c[k] - b.c[k]; return r;
}
template <int D> inline Jet<D> operator-(const Jet<D>& a) {
  Jet<D> r; for (int k = 0; k <= D; ++k) r.c[k] = -a.c[k]; return r;
}
template <int D> inline Jet<D> operator*(const I& s, const Jet<D>& a) {
  Jet<D> r; for (int k = 0; k <= D; ++k) r.c[k] = s * a.c[k]; return r;
}
template <int D> inline Jet<D> operator*(const Jet<D>& a, const I& s) { return s * a; }
template <int D> inline Jet<D> operator*(const Jet<D>& a, const Jet<D>& b) {
  Jet<D> r;
  for (int k = 0; k <= D; ++k) {
    I s(0.0); for (int j = 0; j <= k; ++j) s = s + a.c[j] * b.c[k - j]; r.c[k] = s;
  }
  return r;
}
template <int D> inline Jet<D> sq_j(const Jet<D>& a) { Jet<D> r = a * a; r.c[0] = sq(a.c[0]); return r; }
template <int D> inline Jet<D> inv_j(const Jet<D>& a) {
  Jet<D> r; r.c[0] = inv_pos(a.c[0]);
  for (int k = 1; k <= D; ++k) {
    I s(0.0); for (int j = 1; j <= k; ++j) s = s + a.c[j] * r.c[k - j]; r.c[k] = -(r.c[0] * s);
  }
  return r;
}
template <int D> inline Jet<D> sqrt_j(const Jet<D>& a) {
  Jet<D> r; r.c[0] = sqrti(a.c[0]); I inv2r0 = inv_pos(I(2.0) * r.c[0]);
  for (int k = 1; k <= D; ++k) {
    I s = a.c[k]; for (int j = 1; j < k; ++j) s = s - r.c[j] * r.c[k - j]; r.c[k] = s * inv2r0;
  }
  return r;
}
template <int D> inline Jet<D> invsqrt_j(const Jet<D>& a) { return inv_j<D>(sqrt_j<D>(a)); }
template <int D> inline Jet<D> expneg_j(const Jet<D>& a) {
  Jet<D> r; I u0 = a.c[0]; u0.l = std::max(0.0, u0.l); r.c[0] = expneg(u0);
  for (int k = 1; k <= D; ++k) {
    I s(0.0); for (int j = 1; j <= k; ++j) s = s + I(double(j)) * a.c[j] * r.c[k - j];
    r.c[k] = -(s / I(double(k)));
  }
  return r;
}

struct BivJet12 {
  std::array<std::array<I, 3>, 2> c;
  BivJet12() { c[0].fill(I(0.0)); c[1].fill(I(0.0)); }
  explicit BivJet12(I c00) : BivJet12() { c[0][0] = c00; }
  static BivJet12 from_rs1(const Jet<1>& j) { BivJet12 r; r.c[0][0] = j.c[0]; r.c[1][0] = j.c[1]; return r; }
  static BivJet12 from_aux2(const Jet<2>& j) { BivJet12 r; for (int k = 0; k < 3; ++k) r.c[0][k] = j.c[k]; return r; }
};
inline BivJet12 operator+(const BivJet12& a, const BivJet12& b) {
  BivJet12 r; for (int i=0;i<2;++i) for (int j=0;j<3;++j) r.c[i][j]=a.c[i][j]+b.c[i][j]; return r;
}
inline BivJet12 operator-(const BivJet12& a, const BivJet12& b) {
  BivJet12 r; for (int i=0;i<2;++i) for (int j=0;j<3;++j) r.c[i][j]=a.c[i][j]-b.c[i][j]; return r;
}
inline BivJet12 operator-(const BivJet12& a) {
  BivJet12 r; for (int i=0;i<2;++i) for (int j=0;j<3;++j) r.c[i][j]=-a.c[i][j]; return r;
}
inline BivJet12 operator*(const I& sc, const BivJet12& a) {
  BivJet12 r; for (int i=0;i<2;++i) for (int j=0;j<3;++j) r.c[i][j]=sc*a.c[i][j]; return r;
}
inline BivJet12 operator*(const BivJet12& a, const I& sc) { return sc * a; }
inline BivJet12 operator*(const BivJet12& a, const BivJet12& b) {
  BivJet12 r;
  for (int i=0;i<2;++i) for (int j=0;j<3;++j) {
    I s(0.0); for (int p=0;p<=i;++p) for (int q=0;q<=j;++q) s = s + a.c[p][q]*b.c[i-p][j-q];
    r.c[i][j] = s;
  }
  return r;
}
inline BivJet12 horner_biv12(const BivJet12& u, const std::array<I, 4>& d) {
  const I& x01 = u.c[0][1]; const I& x02 = u.c[0][2];
  const I& x10 = u.c[1][0]; const I& x11 = u.c[1][1]; const I& x12 = u.c[1][2];
  I s01 = sq(x01);
  BivJet12 r;
  r.c[0][0] = d[0];
  r.c[0][1] = d[1] * x01;
  r.c[0][2] = d[1] * x02 + d[2] * s01;
  r.c[1][0] = d[1] * x10;
  r.c[1][1] = d[1] * x11 + (I(2.0) * d[2]) * (x10 * x01);
  r.c[1][2] = d[1] * x12 + (I(2.0) * d[2]) * (x10 * x02 + x11 * x01) + (I(3.0) * d[3]) * (x10 * s01);
  return r;
}
inline I j2_c2_mul(const std::array<I, 3>& a, const std::array<I, 3>& b) {
  return a[0] * b[2] + a[1] * b[1] + a[2] * b[0];
}
inline I j2_c2_sq(const std::array<I, 3>& a) {
  return I(2.0) * (a[0] * a[2]) + sq(a[1]);
}
inline I j2_c2_w_norm2(const std::array<I, 3>& w,
                       const std::array<I, 3>& re_a, const std::array<I, 3>& im_a,
                       const std::array<I, 3>& re_b, const std::array<I, 3>& im_b,
                       bool same_idx) {
  I p0 = same_idx ? (sq(re_a[0]) + sq(im_a[0])) : (re_a[0]*re_b[0] + im_a[0]*im_b[0]);
  I p1 = same_idx ? (I(2.0)*(re_a[0]*re_a[1] + im_a[0]*im_a[1]))
                  : (re_a[0]*re_b[1] + re_a[1]*re_b[0] + im_a[0]*im_b[1] + im_a[1]*im_b[0]);
  I p2 = same_idx ? (j2_c2_sq(re_a) + j2_c2_sq(im_a))
                  : (j2_c2_mul(re_a, re_b) + j2_c2_mul(im_a, im_b));
  return w[0] * p2 + w[1] * p1 + w[2] * p0;
}
inline BivJet12 sq_j(const BivJet12& a) { BivJet12 r = a * a; r.c[0][0] = sq(a.c[0][0]); return r; }
inline BivJet12 inv_j(const BivJet12& u) {
  I i1 = inv_pos(u.c[0][0]), i2 = sq(i1), i3 = i2 * i1, i4 = sq(i2);
  return horner_biv12(u, {i1, -i2, i3, -i4});
}
inline BivJet12 invsqrt_j(const BivJet12& u) {
  require(u.c[0][0].l > 0.0, "invsqrt_j BivJet12");
  I is0 = inv_pos(sqrti(u.c[0][0])), iu = inv_pos(u.c[0][0]), iu2 = sq(iu), iu3 = iu2 * iu;
  return horner_biv12(u, {is0, -I(0.5)*(is0*iu), I(0.375)*(is0*iu2), -I(0.3125)*(is0*iu3)});
}
inline BivJet12 expneg_j(const BivJet12& u) {
  I u0 = u.c[0][0]; u0.l = std::max(0.0, u0.l); I e0 = expneg(u0);
  return horner_biv12(u, {e0, -e0, I(0.5)*e0, -rat_i(1, 6)*e0});
}
template <int D> inline I& c0_mut(Jet<D>& u) { return u.c[0]; }
inline I& c0_mut(BivJet12& u) { return u.c[0][0]; }
template <int D> inline const I& c0_ref(const Jet<D>& u) { return u.c[0]; }
inline const I& c0_ref(const BivJet12& u) { return u.c[0][0]; }
template <int D> static constexpr bool is_jet2_v = (D == 2);
inline constexpr bool is_jet2_type(const Jet<2>&) { return true; }
template <typename T> inline constexpr bool is_jet2_type(const T&) { return false; }

// ============================================================================
// 3. Matrix Eigenvalue Upper Bounds (Interval LDL^T + Cauchy-Schwarz/CW Weyl)
// ============================================================================
template <int N>
void jacobi_sym_eig(std::array<std::array<double, N>, N> A, double& max_eval, std::array<double, N>& top_vec) {
  std::array<std::array<double, N>, N> V{};
  for (int i = 0; i < N; ++i) { V[i].fill(0.0); V[i][i] = 1.0; }
  for (int sweep = 0; sweep < 55; ++sweep) {
    double off = 0.0;
    for (int p = 0; p < N; ++p)
      for (int q = p + 1; q < N; ++q) off += A[p][q] * A[p][q];
    if (off < 1e-30) break;
    for (int p = 0; p < N; ++p) {
      for (int q = p + 1; q < N; ++q) {
        double apq = A[p][q];
        if (dabs(apq) < 1e-18) continue;
        double tau = (A[q][q] - A[p][p]) / (2.0 * apq);
        double rt = newton_sqrt_seed(1.0 + tau * tau);
        double t = (tau >= 0.0) ? (1.0 / (tau + rt)) : (-1.0 / (-tau + rt));
        double c = 1.0 / newton_sqrt_seed(1.0 + t * t);
        double s = t * c;
        A[p][p] -= t * apq; A[q][q] += t * apq; A[p][q] = A[q][p] = 0.0;
        for (int r = 0; r < N; ++r) {
          if (r != p && r != q) {
            double arp = A[r][p], arq = A[r][q];
            A[r][p] = A[p][r] = c * arp - s * arq;
            A[r][q] = A[q][r] = s * arp + c * arq;
          }
          double vrp = V[r][p], vrq = V[r][q];
          V[r][p] = c * vrp - s * vrq;
          V[r][q] = s * vrp + c * vrq;
        }
      }
    }
  }
  int best = 0;
  max_eval = A[0][0];
  for (int i = 1; i < N; ++i) if (A[i][i] > max_eval) { max_eval = A[i][i]; best = i; }
  for (int r = 0; r < N; ++r) top_vec[r] = V[r][best];
}

template <int N>
bool interval_ldlt_pd(const std::array<std::array<double, N>, N>& M0, double mu) {
  std::array<std::array<I, N>, N> L{};
  std::array<I, N> D{};
  for (int i = 0; i < N; ++i) {
    for (int j = 0; j < i; ++j) {
      I s = -I(M0[i][j]);
      for (int k = 0; k < j; ++k) s = s - L[i][k] * L[j][k] * D[k];
      L[i][j] = s / D[j];
    }
    I d = I(mu) - I(M0[i][i]);
    for (int k = 0; k < i; ++k) d = d - sq(L[i][k]) * D[k];
    if (d.l <= 0.0) return false;
    D[i] = d;
  }
  return true;
}

template <int N>
double sym_interval_lam_max_hi(const std::array<std::array<I, N>, N>& M, std::array<double, N>* out_vec = nullptr) {
  std::array<std::array<double, N>, N> M0{};
  for (int i = 0; i < N; ++i) {
    for (int j = i; j < N; ++j) {
      double lo = std::max(M[i][j].l, M[j][i].l);
      double hi = std::min(M[i][j].h, M[j][i].h);
      if (lo > hi) { lo = std::min(M[i][j].l, M[j][i].l); hi = std::max(M[i][j].h, M[j][i].h); }
      M0[i][j] = M0[j][i] = 0.5 * lo + 0.5 * hi;
    }
  }
  double rad_inf = 0.0, frob_sq_hi = 0.0;
  for (int i = 0; i < N; ++i) {
    double row_rad = 0.0;
    for (int j = 0; j < N; ++j) {
      double m = M0[i][j];
      double r_ij = std::max(0.0, std::max(sub_up(M[i][j].h, m), sub_up(m, M[i][j].l)));
      row_rad = add_up(row_rad, r_ij);
      frob_sq_hi = add_up(frob_sq_hi, mul_up(r_ij, r_ij));
    }
    if (row_rad > rad_inf) rad_inf = row_rad;
  }
  double rad_frob = sqrti(I(0.0, frob_sq_hi)).h;
  std::array<std::array<double, N>, N> Rmat{};
  std::array<double, N> u_cw{};
  for (int i = 0; i < N; ++i) {
    u_cw[i] = 1.0;
    for (int j = 0; j < N; ++j) {
      double m = M0[i][j];
      Rmat[i][j] = std::max(0.0, std::max(sub_up(M[i][j].h, m), sub_up(m, M[i][j].l)));
    }
  }
  double rad_cw = rad_inf;
  for (int it_cw = 0; it_cw < 8; ++it_cw) {
    std::array<double, N> Ru{};
    double mx = 0.0, cmax = 0.0;
    for (int i = 0; i < N; ++i) {
      double s = 0.0;
      for (int j = 0; j < N; ++j) s = add_up(s, mul_up(Rmat[i][j], u_cw[j]));
      Ru[i] = s;
      double ratio_i = div_up(s, u_cw[i]);
      if (ratio_i > cmax) cmax = ratio_i;
      if (s > mx) mx = s;
    }
    if (cmax < rad_cw) rad_cw = cmax;
    if (mx <= 0.0) { rad_cw = 0.0; break; }
    for (int i = 0; i < N; ++i) u_cw[i] = std::max(1e-15, Ru[i] / mx);
  }
  double rad = std::min({rad_inf, rad_frob, rad_cw});
  double seed = 0.0;
  std::array<double, N> tv{};
  jacobi_sym_eig<N>(M0, seed, tv);
  if (out_vec) *out_vec = tv;
  double step = 1e-12 * std::max(1.0, dabs(seed));
  double mu = add_up(seed, step);
  for (int it = 0; it < 40; ++it) {
    if (interval_ldlt_pd<N>(M0, mu)) return add_up(mu, rad);
    step *= 4.0;
    mu = add_up(seed, step);
  }
  throw std::runtime_error("interval_ldlt_pd failed");
}

template <int N>
inline double quad_form_mid(const std::array<std::array<I, N>, N>& M, const std::array<double, N>& v) {
  double s = 0.0;
  for (int i = 0; i < N; ++i) {
    double row = 0.0;
    for (int j = 0; j < N; ++j) row += M[i][j].mid() * v[j];
    s += v[i] * row;
  }
  return s;
}

// ============================================================================
// 4. Exact Rational Tables (21 g80 Rows + K_inv + 240 Sturm + 2457 Bernstein Rungs)
// ============================================================================
struct RowSpec {
  const char* tag;
  int64_t t_num;
  int64_t L6, B6, bA6, bB6, nu6;
  int64_t sig_star_4096, sig_j6; // sig_star_4096 / 4096 matches G80LC sig_star_dy bit-for-bit!
};

static const std::array<RowSpec, 21> G80_ROWS = {{
  {"0.7400", 7400, 692094,  98761, -65846, -37758,  9488, 1593, 390000},
  {"0.7600", 7600, 719080, 107787, -69517, -39655, 11078, 1488, 364000},
  {"0.7800", 7800, 746877, 117329, -73289, -41602, 12857, 1372, 337000},
  {"0.7900", 7900, 761084, 122299, -75210, -42593, 13821, 1309, 321000},
  {"0.8000", 8000, 775503, 127400, -77163, -43602, 14840, 1242, 305000},
  {"0.8100", 8100, 790129, 132638, -79142, -44622, 15913, 1170, 288000},
  {"0.8200", 8200, 804967, 138013, -81155, -45661, 17043, 1093, 269000},
  {"0.8300", 8300, 820028, 143523, -83211, -46721, 18236, 1008, 230660},
  {"0.8400", 8400, 835281, 149179, -85281, -47798, 19487,  915, 211549},
  {"0.8425", 8425, 839136, 150619, -85812, -48072, 19810,  890, 198560},
  {"0.8450", 8450, 842992, 152059, -86344, -48346, 20138,  864, 193092},
  {"0.8475", 8475, 846873, 153512, -86871, -48621, 20471,  836, 187448},
  {"0.8500", 8500, 850748, 154978, -87396, -48897, 20804,  809, 181619},
  {"0.8525", 8525, 854653, 156455, -87929, -49177, 21143,  779, 175565},
  {"0.8550", 8550, 858557, 157933, -88462, -49456, 21487,  749, 169287},
  {"0.8600", 8600, 866425, 160923, -89567, -50019, 22190,  683, 159367},
  {"0.8650", 8650, 874335, 163953, -90649, -50589, 22909,  608, 145037},
  {"0.8700", 8700, 882296, 167021, -91756, -51166, 23646,  528, 129027},
  {"0.8750", 8750, 890308, 170127, -92864, -51748, 24401,    0, 110608},
  {"0.8800", 8800, 898376, 173273, -93998, -52337, 25175,    0,  88313},
  {"0.8860", 8860, 908023, 177340, -94778, -52697, 26172,    0,  53881}
}};

// 4-Pair Gauge-Invariant Wiener-Ito Zero-Mean Compensating Form K_inv on
// {(0,2), (0,5), (2,5), (1,3)} = {(z, e21), (z, e32), (e21, e32), (zb, e12)}:
static const std::array<std::pair<int, int>, 4> K_INV_PAIRS = {{
  {0, 2}, {0, 5}, {2, 5}, {1, 3}
}};
static const std::array<std::pair<int64_t, int64_t>, 4> K_INV_WEIGHTS = {{
  {-12, 5}, {29, 20}, {-5, 2}, {-12, 5}
}};

struct InfRung { int64_t a_n, a_d, u_n, u_d; };
struct InfLadder { int64_t b_n, b_d; std::vector<InfRung> rungs; };
static std::vector<InfLadder> get_inf_ladders() {
  return {
    {1, 1, {{0,1,0,1}, {1,40,1641,10000}, {1,20,603,2500}, {3,40,307,1000}, {1,10,1843,5000}, {1,8,268,625}, {3,20,1223,2500}, {7,40,2753,5000}, {1,5,6139,10000}, {9,40,6797,10000}, {1,4,468,625}, {11,40,1643,2000}, {3,10,2247,2500}, {13,40,9811,10000}, {7,20,10693,10000}, {3,8,5821,5000}, {2,5,12669,10000}, {17,40,2757,2000}, {9,20,15003,10000}, {19,40,3269,2000}}},
    {5001, 5000, {{0,1,141,10000}, {1,40,827,5000}, {1,20,2421,10000}, {3,40,3077,10000}, {1,10,3693,10000}, {1,8,2147,5000}, {3,20,4897,10000}, {7,40,5511,10000}, {1,5,384,625}, {9,40,3401,5000}, {1,4,1873,2500}, {11,40,8219,10000}, {3,10,8991,10000}, {13,40,4907,5000}, {7,20,2139,2000}, {3,8,2329,2000}, {2,5,12671,10000}, {17,40,6893,5000}, {9,20,3751,2500}, {19,40,3269,2000}}},
    {2001, 2000, {{0,1,223,10000}, {1,40,1673,10000}, {1,20,487,2000}, {3,40,3089,10000}, {1,10,3703,10000}, {1,8,4303,10000}, {3,20,981,2000}, {7,40,5519,10000}, {1,5,6151,10000}, {9,40,851,1250}, {1,4,3749,5000}, {11,40,329,400}, {3,10,2249,2500}, {13,40,4909,5000}, {7,20,10699,10000}, {3,8,728,625}, {2,5,6337,5000}, {17,40,3447,2500}, {9,20,3001,2000}, {19,40,3269,2000}}},
    {1001, 1000, {{0,1,79,2500}, {1,40,213,1250}, {1,20,2457,10000}, {3,40,777,2500}, {1,10,93,250}, {1,8,4319,10000}, {3,20,4919,10000}, {7,40,5531,10000}, {1,5,6163,10000}, {9,40,6819,10000}, {1,4,1877,2500}, {11,40,4117,5000}, {3,10,1801,2000}, {13,40,4913,5000}, {7,20,5353,5000}, {3,8,11653,10000}, {2,5,6339,5000}, {17,40,13791,10000}, {9,20,7503,5000}, {19,40,3269,2000}}},
    {501, 500, {{0,1,223,5000}, {1,40,881,5000}, {1,20,2501,10000}, {3,40,629,2000}, {1,10,469,1250}, {1,8,1087,2500}, {3,20,4947,10000}, {7,40,5557,10000}, {1,5,3093,5000}, {9,40,6841,10000}, {1,4,941,1250}, {11,40,8253,10000}, {3,10,9021,10000}, {13,40,9841,10000}, {7,20,10719,10000}, {3,8,2333,2000}, {2,5,12687,10000}, {17,40,13797,10000}, {9,20,15009,10000}, {19,40,3269,2000}}},
    {201, 200, {{0,1,141,2000}, {1,40,959,5000}, {1,20,21,80}, {3,40,813,2500}, {1,10,3847,10000}, {1,8,887,2000}, {3,20,2513,5000}, {7,40,5631,10000}, {1,5,1251,2000}, {9,40,1381,2000}, {1,4,7587,10000}, {11,40,8307,10000}, {3,10,9071,10000}, {13,40,4943,5000}, {7,20,5379,5000}, {3,8,11697,10000}, {2,5,12713,10000}, {17,40,2763,2000}, {9,20,7509,5000}, {19,40,3269,2000}}},
    {101, 100, {{0,1,199,2000}, {1,40,267,1250}, {1,20,281,1000}, {3,40,683,2000}, {1,10,999,2500}, {1,8,4571,10000}, {3,20,5153,10000}, {7,40,5749,10000}, {1,5,1273,2000}, {9,40,438,625}, {1,4,7683,10000}, {11,40,1679,2000}, {3,10,9151,10000}, {13,40,4979,5000}, {7,20,10821,10000}, {3,8,47,40}, {2,5,6377,5000}, {17,40,3461,2500}, {9,20,1879,1250}, {19,40,3269,2000}}},
    {51, 50, {{0,1,7,50}, {1,40,1243,5000}, {1,20,3123,10000}, {3,40,3701,10000}, {1,10,4261,10000}, {1,8,4819,10000}, {3,20,2693,5000}, {7,40,373,625}, {1,5,6571,10000}, {9,40,7201,10000}, {1,4,3931,5000}, {11,40,8561,10000}, {3,10,9303,10000}, {13,40,5047,5000}, {7,20,547,500}, {3,8,237,200}, {2,5,12833,10000}, {17,40,6949,5000}, {9,20,7529,5000}, {19,40,3269,2000}}},
    {21, 20, {{0,1,1091,5000}, {1,40,323,1000}, {1,20,3827,10000}, {3,40,4371,10000}, {1,10,4899,10000}, {1,8,1357,2500}, {3,20,2983,5000}, {7,40,163,250}, {1,5,1419,2000}, {9,40,1539,2000}, {1,4,4163,5000}, {11,40,8991,10000}, {3,10,606,625}, {13,40,10447,10000}, {7,20,11249,10000}, {3,8,12109,10000}, {2,5,6517,5000}, {17,40,7017,5000}, {9,20,15119,10000}, {19,40,3269,2000}}},
    {11, 10, {{0,1,603,2000}, {1,40,4061,10000}, {1,20,4641,10000}, {3,40,2583,5000}, {1,10,5673,10000}, {1,8,3089,5000}, {3,20,6691,10000}, {7,40,7217,10000}, {1,5,3881,5000}, {9,40,8329,10000}, {1,4,4461,5000}, {11,40,4773,5000}, {3,10,2041,2000}, {13,40,10903,10000}, {7,20,2329,2000}, {3,8,3109,2500}, {2,5,3321,2500}, {17,40,7097,5000}, {9,20,607,400}, {19,40,3269,2000}}},
    {6, 5, {{0,1,2041,5000}, {1,40,5143,10000}, {1,20,2857,5000}, {3,40,3111,5000}, {1,10,6709,10000}, {1,8,7189,10000}, {3,20,7673,10000}, {7,40,2041,2500}, {1,5,8669,10000}, {9,40,919,1000}, {1,4,9731,10000}, {11,40,1287,1250}, {3,10,5443,5000}, {13,40,5753,5000}, {7,20,152,125}, {3,8,257,200}, {2,5,6791,5000}, {17,40,359,250}, {9,20,7597,5000}, {19,40,3269,2000}}},
    {13, 10, {{0,1,4803,10000}, {1,40,5871,10000}, {1,20,1287,2000}, {3,40,1733,2500}, {1,10,1851,2500}, {1,8,3933,5000}, {3,20,8327,10000}, {7,40,8793,10000}, {1,5,9267,10000}, {9,40,4877,5000}, {1,4,641,625}, {11,40,431,400}, {3,10,2263,2000}, {13,40,5939,5000}, {7,20,6233,5000}, {3,8,6541,5000}, {2,5,1373,1000}, {17,40,14413,10000}, {9,20,7597,5000}, {19,40,3269,2000}}},
  };
}

struct CoupRung { int64_t a_n, a_d, u_n, u_d; };
struct CoupLadder { int64_t A_n, A_d, b_n, b_d; std::vector<CoupRung> rungs; };
static std::vector<CoupLadder> get_coup_ladders() {
  return {
    {11, 5, 1, 1, {{0,1,0,1}, {1,20,97,1000}, {1,10,3,20}, {3,20,101,500}, {1,5,32,125}, {1,4,79,250}, {3,10,383,1000}, {7,20,23,50}, {2,5,11,20}, {9,20,659,1000}, {1,2,791,1000}, {11,20,239,250}, {3,5,583,500}}},
    {11, 5, 2001, 2000, {{0,1,33,2000}, {1,20,1,10}, {1,10,153,1000}, {3,20,51,250}, {1,5,129,500}, {1,4,317,1000}, {3,10,48,125}, {7,20,461,1000}, {2,5,69,125}, {9,20,33,50}, {1,2,99,125}, {11,20,957,1000}, {3,5,583,500}}},
    {11, 5, 1001, 1000, {{0,1,233,10000}, {1,20,103,1000}, {1,10,31,200}, {3,20,103,500}, {1,5,13,50}, {1,4,319,1000}, {3,10,193,500}, {7,20,463,1000}, {2,5,553,1000}, {9,20,331,500}, {1,2,793,1000}, {11,20,957,1000}, {3,5,583,500}}},
    {11, 5, 201, 200, {{0,1,13,250}, {1,20,123,1000}, {1,10,43,250}, {3,20,221,1000}, {1,5,273,1000}, {1,4,331,1000}, {3,10,397,1000}, {7,20,237,500}, {2,5,563,1000}, {9,20,67,100}, {1,2,4,5}, {11,20,963,1000}, {3,5,1169,1000}}},
    {11, 5, 101, 100, {{0,1,367,5000}, {1,20,71,500}, {1,10,189,1000}, {3,20,237,1000}, {1,5,36,125}, {1,4,173,500}, {3,10,411,1000}, {7,20,487,1000}, {2,5,72,125}, {9,20,681,1000}, {1,2,81,100}, {11,20,969,1000}, {3,5,293,250}}},
    {11, 5, 51, 50, {{0,1,517,5000}, {1,20,171,1000}, {1,10,217,1000}, {3,20,53,200}, {1,5,63,200}, {1,4,93,250}, {3,10,109,250}, {7,20,51,100}, {2,5,597,1000}, {9,20,701,1000}, {1,2,413,500}, {11,20,981,1000}, {3,5,1177,1000}}},
    {11, 5, 21, 20, {{0,1,1611,10000}, {1,20,233,1000}, {1,10,279,1000}, {3,20,327,1000}, {1,5,377,1000}, {1,4,433,1000}, {3,10,62,125}, {7,20,567,1000}, {2,5,651,1000}, {9,20,3,4}, {1,2,867,1000}, {11,20,1011,1000}, {3,5,119,100}}},
    {11, 5, 11, 10, {{0,1,1113,5000}, {1,20,3,10}, {1,10,349,1000}, {3,20,199,500}, {1,5,449,1000}, {1,4,101,200}, {3,10,283,500}, {7,20,159,250}, {2,5,143,200}, {9,20,807,1000}, {1,2,229,250}, {11,20,209,200}, {3,5,601,500}}},
    {11, 5, 6, 5, {{0,1,603,2000}, {1,20,387,1000}, {1,10,11,25}, {3,20,49,100}, {1,5,271,500}, {1,4,597,1000}, {3,10,657,1000}, {7,20,361,500}, {2,5,199,250}, {9,20,439,500}, {1,2,973,1000}, {11,20,541,500}, {3,5,1209,1000}}},
    {23, 10, 1, 1, {{0,1,0,1}, {1,20,103,1000}, {1,10,79,500}, {3,20,213,1000}, {1,5,27,100}, {1,4,83,250}, {3,10,201,500}, {7,20,483,1000}, {2,5,579,1000}, {9,20,173,250}, {1,2,831,1000}, {11,20,501,500}, {3,5,1221,1000}}},
    {23, 10, 2001, 2000, {{0,1,21,1250}, {1,20,53,500}, {1,10,161,1000}, {3,20,43,200}, {1,5,271,1000}, {1,4,333,1000}, {3,10,101,250}, {7,20,97,200}, {2,5,29,50}, {9,20,693,1000}, {1,2,104,125}, {11,20,1003,1000}, {3,5,1221,1000}}},
    {23, 10, 1001, 1000, {{0,1,237,10000}, {1,20,27,250}, {1,10,163,1000}, {3,20,217,1000}, {1,5,273,1000}, {1,4,67,200}, {3,10,81,200}, {7,20,243,500}, {2,5,291,500}, {9,20,139,200}, {1,2,833,1000}, {11,20,1003,1000}, {3,5,611,500}}},
    {23, 10, 201, 200, {{0,1,53,1000}, {1,20,16,125}, {1,10,179,1000}, {3,20,231,1000}, {1,5,143,500}, {1,4,87,250}, {3,10,417,1000}, {7,20,497,1000}, {2,5,591,1000}, {9,20,703,1000}, {1,2,21,25}, {11,20,126,125}, {3,5,153,125}}},
    {23, 10, 101, 100, {{0,1,187,2500}, {1,20,147,1000}, {1,10,197,1000}, {3,20,247,1000}, {1,5,151,500}, {1,4,181,500}, {3,10,431,1000}, {7,20,51,100}, {2,5,301,500}, {9,20,713,1000}, {1,2,106,125}, {11,20,507,500}, {3,5,613,500}}},
    {23, 10, 51, 50, {{0,1,263,2500}, {1,20,177,1000}, {1,10,9,40}, {3,20,11,40}, {1,5,41,125}, {1,4,387,1000}, {3,10,91,200}, {7,20,133,250}, {2,5,78,125}, {9,20,183,250}, {1,2,863,1000}, {11,20,513,500}, {3,5,123,100}}},
    {23, 10, 21, 20, {{0,1,41,250}, {1,20,239,1000}, {1,10,36,125}, {3,20,337,1000}, {1,5,39,100}, {1,4,56,125}, {3,10,513,1000}, {7,20,589,1000}, {2,5,169,250}, {9,20,779,1000}, {1,2,451,500}, {11,20,263,250}, {3,5,619,500}}},
    {23, 10, 11, 10, {{0,1,1133,5000}, {1,20,307,1000}, {1,10,179,500}, {3,20,409,1000}, {1,5,231,500}, {1,4,519,1000}, {3,10,73,125}, {7,20,82,125}, {2,5,739,1000}, {9,20,417,500}, {1,2,237,250}, {11,20,541,500}, {3,5,623,500}}},
    {23, 10, 6, 5, {{0,1,3069,10000}, {1,20,79,200}, {1,10,449,1000}, {3,20,501,1000}, {1,5,111,200}, {1,4,153,250}, {3,10,337,500}, {7,20,371,500}, {2,5,817,1000}, {9,20,903,1000}, {1,2,1001,1000}, {11,20,557,500}, {3,5,1247,1000}}},
    {12, 5, 1, 1, {{0,1,0,1}, {1,20,107,1000}, {1,10,83,500}, {3,20,223,1000}, {1,5,141,500}, {1,4,347,1000}, {3,10,421,1000}, {7,20,101,200}, {2,5,151,250}, {9,20,723,1000}, {1,2,867,1000}, {11,20,523,500}, {3,5,1273,1000}}},
    {12, 5, 2001, 2000, {{0,1,17,1000}, {1,20,11,100}, {1,10,21,125}, {3,20,28,125}, {1,5,71,250}, {1,4,349,1000}, {3,10,423,1000}, {7,20,507,1000}, {2,5,121,200}, {9,20,181,250}, {1,2,867,1000}, {11,20,523,500}, {3,5,1273,1000}}},
    {12, 5, 1001, 1000, {{0,1,241,10000}, {1,20,113,1000}, {1,10,171,1000}, {3,20,113,500}, {1,5,57,200}, {1,4,351,1000}, {3,10,53,125}, {7,20,127,250}, {2,5,607,1000}, {9,20,29,40}, {1,2,217,250}, {11,20,1047,1000}, {3,5,1273,1000}}},
    {12, 5, 201, 200, {{0,1,269,5000}, {1,20,133,1000}, {1,10,187,1000}, {3,20,241,1000}, {1,5,299,1000}, {1,4,363,1000}, {3,10,87,200}, {7,20,519,1000}, {2,5,77,125}, {9,20,733,1000}, {1,2,7,8}, {11,20,1051,1000}, {3,5,51,40}}},
    {12, 5, 101, 100, {{0,1,759,10000}, {1,20,19,125}, {1,10,51,250}, {3,20,257,1000}, {1,5,157,500}, {1,4,377,1000}, {3,10,56,125}, {7,20,531,1000}, {2,5,157,250}, {9,20,743,1000}, {1,2,883,1000}, {11,20,1057,1000}, {3,5,319,250}}},
    {12, 5, 51, 50, {{0,1,1069,10000}, {1,20,91,500}, {1,10,233,1000}, {3,20,71,250}, {1,5,17,50}, {1,4,201,500}, {3,10,59,125}, {7,20,553,1000}, {2,5,81,125}, {9,20,761,1000}, {1,2,449,500}, {11,20,533,500}, {3,5,1279,1000}}},
    {12, 5, 21, 20, {{0,1,833,5000}, {1,20,61,250}, {1,10,59,200}, {3,20,173,500}, {1,5,401,1000}, {1,4,231,500}, {3,10,53,100}, {7,20,76,125}, {2,5,699,1000}, {9,20,403,500}, {1,2,467,500}, {11,20,109,100}, {3,5,1283,1000}}},
    {12, 5, 11, 10, {{0,1,1151,5000}, {1,20,313,1000}, {1,10,183,500}, {3,20,419,1000}, {1,5,237,500}, {1,4,533,1000}, {3,10,3,5}, {7,20,27,40}, {2,5,761,1000}, {9,20,43,50}, {1,2,977,1000}, {11,20,1117,1000}, {3,5,643,500}}},
    {12, 5, 6, 5, {{0,1,1559,5000}, {1,20,201,500}, {1,10,229,500}, {3,20,64,125}, {1,5,567,1000}, {1,4,313,500}, {3,10,689,1000}, {7,20,19,25}, {2,5,419,500}, {9,20,463,500}, {1,2,1027,1000}, {11,20,143,125}, {3,5,643,500}}},
    {5, 2, 1, 1, {{0,1,0,1}, {1,40,19,250}, {1,20,14,125}, {3,40,143,1000}, {1,10,173,1000}, {1,8,101,500}, {3,20,29,125}, {7,40,131,500}, {1,5,147,500}, {9,40,327,1000}, {1,4,181,500}, {11,40,399,1000}, {3,10,219,500}, {13,40,12,25}, {7,20,263,500}, {3,8,23,40}, {2,5,629,1000}, {17,40,687,1000}, {9,20,751,1000}, {19,40,411,500}, {1,2,901,1000}, {21,40,247,250}, {11,20,217,200}, {23,40,299,250}, {3,5,1321,1000}}},
    {5, 2, 2001, 2000, {{0,1,173,10000}, {1,40,2,25}, {1,20,23,200}, {3,40,73,500}, {1,10,7,40}, {1,8,51,250}, {3,20,117,500}, {7,40,33,125}, {1,5,37,125}, {9,40,41,125}, {1,4,363,1000}, {11,40,2,5}, {3,10,11,25}, {13,40,481,1000}, {7,20,527,1000}, {3,8,72,125}, {2,5,63,100}, {17,40,86,125}, {9,20,94,125}, {19,40,823,1000}, {1,2,451,500}, {21,40,247,250}, {11,20,543,500}, {23,40,299,250}, {3,5,1321,1000}}},
    {5, 2, 1001, 1000, {{0,1,61,2500}, {1,40,83,1000}, {1,20,59,500}, {3,40,37,250}, {1,10,89,500}, {1,8,103,500}, {3,20,59,250}, {7,40,133,500}, {1,5,297,1000}, {9,40,33,100}, {1,4,73,200}, {11,40,201,500}, {3,10,441,1000}, {13,40,483,1000}, {7,20,66,125}, {3,8,577,1000}, {2,5,631,1000}, {17,40,689,1000}, {9,20,753,1000}, {19,40,103,125}, {1,2,903,1000}, {21,40,989,1000}, {11,20,543,500}, {23,40,1197,1000}, {3,5,1321,1000}}},
    {5, 2, 201, 200, {{0,1,273,5000}, {1,40,53,500}, {1,20,137,1000}, {3,40,83,500}, {1,10,193,1000}, {1,8,221,1000}, {3,20,1,4}, {7,40,279,1000}, {1,5,31,100}, {9,40,343,1000}, {1,4,377,1000}, {11,40,413,1000}, {3,10,113,250}, {13,40,247,500}, {7,20,269,500}, {3,8,587,1000}, {2,5,16,25}, {17,40,697,1000}, {9,20,761,1000}, {19,40,83,100}, {1,2,227,250}, {21,40,497,500}, {11,20,109,100}, {23,40,1199,1000}, {3,5,661,500}}},
    {5, 2, 101, 100, {{0,1,77,1000}, {1,40,127,1000}, {1,20,39,250}, {3,40,23,125}, {1,10,211,1000}, {1,8,119,500}, {3,20,133,500}, {7,40,59,200}, {1,5,13,40}, {9,40,357,1000}, {1,4,391,1000}, {11,40,213,500}, {3,10,93,200}, {13,40,253,500}, {7,20,11,20}, {3,8,599,1000}, {2,5,651,1000}, {17,40,177,250}, {9,20,771,1000}, {19,40,839,1000}, {1,2,229,250}, {21,40,1001,1000}, {11,20,219,200}, {23,40,601,500}, {3,5,661,500}}},
    {5, 2, 51, 50, {{0,1,271,2500}, {1,40,157,1000}, {1,20,93,500}, {3,40,213,1000}, {1,10,239,1000}, {1,8,133,500}, {3,20,293,1000}, {7,40,321,1000}, {1,5,351,1000}, {9,40,191,500}, {1,4,83,200}, {11,40,451,1000}, {3,10,61,125}, {13,40,529,1000}, {7,20,573,1000}, {3,8,31,50}, {2,5,671,1000}, {17,40,727,1000}, {9,20,197,250}, {19,40,171,200}, {1,2,929,1000}, {21,40,253,250}, {11,20,138,125}, {23,40,1207,1000}, {3,5,331,250}}},
    {5, 2, 21, 20, {{0,1,169,1000}, {1,40,11,50}, {1,20,249,1000}, {3,40,69,250}, {1,10,151,500}, {1,8,41,125}, {3,20,71,200}, {7,40,383,1000}, {1,5,103,250}, {9,40,443,1000}, {1,4,19,40}, {11,40,509,1000}, {3,10,273,500}, {13,40,117,200}, {7,20,627,1000}, {3,8,84,125}, {2,5,18,25}, {17,40,773,1000}, {9,20,831,1000}, {19,40,447,500}, {1,2,241,250}, {21,40,26,25}, {11,20,9,8}, {23,40,1219,1000}, {3,5,53,40}}},
    {5, 2, 11, 10, {{0,1,467,2000}, {1,40,36,125}, {1,20,319,1000}, {3,40,347,1000}, {1,10,187,500}, {1,8,2,5}, {3,20,107,250}, {7,40,57,125}, {1,5,121,250}, {9,40,103,200}, {1,4,273,500}, {11,40,29,50}, {3,10,123,200}, {13,40,163,250}, {7,20,693,1000}, {3,8,147,200}, {2,5,781,1000}, {17,40,83,100}, {9,20,221,250}, {19,40,941,1000}, {1,2,251,250}, {21,40,1073,1000}, {11,20,287,250}, {23,40,1231,1000}, {3,5,53,40}}},
    {5, 2, 6, 5, {{0,1,1581,5000}, {1,40,47,125}, {1,20,409,1000}, {3,40,439,1000}, {1,10,233,500}, {1,8,247,500}, {3,20,261,500}, {7,40,11,20}, {1,5,289,500}, {9,40,76,125}, {1,4,319,500}, {11,40,671,1000}, {3,10,88,125}, {13,40,739,1000}, {7,20,97,125}, {3,8,163,200}, {2,5,857,1000}, {17,40,9,10}, {9,20,237,250}, {19,40,499,500}, {1,2,1051,1000}, {21,40,1109,1000}, {11,20,293,250}, {23,40,1239,1000}, {3,5,53,40}}},
    {51, 20, 1, 1, {{0,1,0,1}, {1,40,77,1000}, {1,20,57,500}, {3,40,73,500}, {1,10,22,125}, {1,8,103,500}, {3,20,237,1000}, {7,40,267,1000}, {1,5,3,10}, {9,40,333,1000}, {1,4,46,125}, {11,40,203,500}, {3,10,223,500}, {13,40,489,1000}, {7,20,107,200}, {3,8,293,500}, {2,5,16,25}, {17,40,699,1000}, {9,20,153,200}, {19,40,209,250}, {1,2,229,250}, {21,40,201,200}, {11,20,221,200}, {23,40,152,125}, {3,5,168,125}}},
    {51, 20, 2001, 2000, {{0,1,87,5000}, {1,40,81,1000}, {1,20,117,1000}, {3,40,149,1000}, {1,10,179,1000}, {1,8,26,125}, {3,20,119,500}, {7,40,269,1000}, {1,5,301,1000}, {9,40,67,200}, {1,4,37,100}, {11,40,51,125}, {3,10,447,1000}, {13,40,491,1000}, {7,20,67,125}, {3,8,587,1000}, {2,5,641,1000}, {17,40,7,10}, {9,20,383,500}, {19,40,837,1000}, {1,2,917,1000}, {21,40,503,500}, {11,20,221,200}, {23,40,1217,1000}, {3,5,168,125}}},
    {51, 20, 1001, 1000, {{0,1,123,5000}, {1,40,17,200}, {1,20,3,25}, {3,40,151,1000}, {1,10,181,1000}, {1,8,21,100}, {3,20,6,25}, {7,40,271,1000}, {1,5,303,1000}, {9,40,42,125}, {1,4,371,1000}, {11,40,409,1000}, {3,10,449,1000}, {13,40,123,250}, {7,20,269,500}, {3,8,147,250}, {2,5,321,500}, {17,40,701,1000}, {9,20,767,1000}, {19,40,419,500}, {1,2,459,500}, {21,40,1007,1000}, {11,20,553,500}, {23,40,1217,1000}, {3,5,168,125}}},
    {51, 20, 201, 200, {{0,1,549,10000}, {1,40,107,1000}, {1,20,139,1000}, {3,40,21,125}, {1,10,197,1000}, {1,8,9,40}, {3,20,127,500}, {7,40,71,250}, {1,5,63,200}, {9,40,349,1000}, {1,4,383,1000}, {11,40,21,50}, {3,10,23,50}, {13,40,251,500}, {7,20,137,250}, {3,8,299,500}, {2,5,651,1000}, {17,40,71,100}, {9,20,387,500}, {19,40,169,200}, {1,2,231,250}, {21,40,253,250}, {11,20,1109,1000}, {23,40,1219,1000}, {3,5,168,125}}},
    {51, 20, 101, 100, {{0,1,31,400}, {1,40,16,125}, {1,20,79,500}, {3,40,93,500}, {1,10,107,500}, {1,8,121,500}, {3,20,27,100}, {7,40,3,10}, {1,5,33,100}, {9,40,363,1000}, {1,4,397,1000}, {11,40,433,1000}, {3,10,473,1000}, {13,40,257,500}, {7,20,14,25}, {3,8,609,1000}, {2,5,331,500}, {17,40,18,25}, {9,20,783,1000}, {19,40,427,500}, {1,2,931,1000}, {21,40,1017,1000}, {11,20,1113,1000}, {23,40,611,500}, {3,5,168,125}}},
    {51, 20, 51, 50, {{0,1,1091,10000}, {1,40,159,1000}, {1,20,189,1000}, {3,40,27,125}, {1,10,121,500}, {1,8,27,100}, {3,20,297,1000}, {7,40,163,500}, {1,5,89,250}, {9,40,97,250}, {1,4,211,500}, {11,40,229,500}, {3,10,62,125}, {13,40,537,1000}, {7,20,291,500}, {3,8,629,1000}, {2,5,341,500}, {17,40,739,1000}, {9,20,4,5}, {19,40,869,1000}, {1,2,118,125}, {21,40,257,250}, {11,20,561,500}, {23,40,1227,1000}, {3,5,269,200}}},
    {51, 20, 21, 20, {{0,1,1701,10000}, {1,40,111,500}, {1,20,63,250}, {3,40,279,1000}, {1,10,61,200}, {1,8,83,250}, {3,20,359,1000}, {7,40,97,250}, {1,5,417,1000}, {9,40,56,125}, {1,4,481,1000}, {11,40,129,250}, {3,10,553,1000}, {13,40,593,1000}, {7,20,159,250}, {3,8,681,1000}, {2,5,731,1000}, {17,40,157,200}, {9,20,843,1000}, {19,40,907,1000}, {1,2,977,1000}, {21,40,132,125}, {11,20,1141,1000}, {23,40,1237,1000}, {3,5,269,200}}},
    {51, 20, 11, 10, {{0,1,47,200}, {1,40,29,100}, {1,20,161,500}, {3,40,7,20}, {1,10,377,1000}, {1,8,101,250}, {3,20,54,125}, {7,40,23,50}, {1,5,489,1000}, {9,40,13,25}, {1,4,69,125}, {11,40,293,500}, {3,10,311,500}, {13,40,33,50}, {7,20,701,1000}, {3,8,93,125}, {2,5,79,100}, {17,40,841,1000}, {9,20,179,200}, {19,40,953,1000}, {1,2,1017,1000}, {21,40,1087,1000}, {11,20,1163,1000}, {23,40,156,125}, {3,5,269,200}}},
    {51, 20, 6, 5, {{0,1,1591,5000}, {1,40,379,1000}, {1,20,103,250}, {3,40,221,500}, {1,10,47,100}, {1,8,249,500}, {3,20,263,500}, {7,40,277,500}, {1,5,73,125}, {9,40,613,1000}, {1,4,161,250}, {11,40,677,1000}, {3,10,711,1000}, {13,40,373,500}, {7,20,98,125}, {3,8,103,125}, {2,5,433,500}, {17,40,91,100}, {9,20,479,500}, {19,40,126,125}, {1,2,1063,1000}, {21,40,561,500}, {11,20,237,200}, {23,40,1253,1000}, {3,5,269,200}}},
    {13, 5, 1, 1, {{0,1,0,1}, {1,40,79,1000}, {1,20,29,250}, {3,40,149,1000}, {1,10,9,50}, {1,8,21,100}, {3,20,241,1000}, {7,40,34,125}, {1,5,61,200}, {9,40,339,1000}, {1,4,3,8}, {11,40,413,1000}, {3,10,227,500}, {13,40,249,500}, {7,20,68,125}, {3,8,149,250}, {2,5,651,1000}, {17,40,711,1000}, {9,20,389,500}, {19,40,851,1000}, {1,2,931,1000}, {21,40,511,500}, {11,20,561,500}, {23,40,1237,1000}, {3,5,683,500}}},
    {13, 5, 2001, 2000, {{0,1,7,400}, {1,40,83,1000}, {1,20,119,1000}, {3,40,151,1000}, {1,10,91,500}, {1,8,53,250}, {3,20,243,1000}, {7,40,137,500}, {1,5,153,500}, {9,40,341,1000}, {1,4,47,125}, {11,40,83,200}, {3,10,91,200}, {13,40,499,1000}, {7,20,273,500}, {3,8,597,1000}, {2,5,163,250}, {17,40,89,125}, {9,20,779,1000}, {19,40,851,1000}, {1,2,233,250}, {21,40,1023,1000}, {11,20,1123,1000}, {23,40,1237,1000}, {3,5,683,500}}},
    {13, 5, 1001, 1000, {{0,1,247,10000}, {1,40,43,500}, {1,20,61,500}, {3,40,77,500}, {1,10,23,125}, {1,8,107,500}, {3,20,49,200}, {7,40,69,250}, {1,5,77,250}, {9,40,171,500}, {1,4,189,500}, {11,40,52,125}, {3,10,457,1000}, {13,40,1,2}, {7,20,547,1000}, {3,8,299,500}, {2,5,653,1000}, {17,40,713,1000}, {9,20,779,1000}, {19,40,213,250}, {1,2,933,1000}, {21,40,1023,1000}, {11,20,1123,1000}, {23,40,1237,1000}, {3,5,683,500}}},
    {13, 5, 201, 200, {{0,1,553,10000}, {1,40,109,1000}, {1,20,141,1000}, {3,40,171,1000}, {1,10,1,5}, {1,8,229,1000}, {3,20,129,500}, {7,40,289,1000}, {1,5,321,1000}, {9,40,177,500}, {1,4,39,100}, {11,40,427,1000}, {3,10,117,250}, {13,40,511,1000}, {7,20,557,1000}, {3,8,76,125}, {2,5,331,500}, {17,40,361,500}, {9,20,787,1000}, {19,40,43,50}, {1,2,939,1000}, {21,40,1027,1000}, {11,20,1127,1000}, {23,40,1239,1000}, {3,5,683,500}}},
    {13, 5, 101, 100, {{0,1,39,500}, {1,40,13,100}, {1,20,4,25}, {3,40,189,1000}, {1,10,217,1000}, {1,8,49,200}, {3,20,137,500}, {7,40,38,125}, {1,5,42,125}, {9,40,46,125}, {1,4,403,1000}, {11,40,11,25}, {3,10,12,25}, {13,40,523,1000}, {7,20,569,1000}, {3,8,309,500}, {2,5,673,1000}, {17,40,183,250}, {9,20,199,250}, {19,40,217,250}, {1,2,473,500}, {21,40,1033,1000}, {11,20,1131,1000}, {23,40,1241,1000}, {3,5,683,500}}},
    {13, 5, 51, 50, {{0,1,549,5000}, {1,40,161,1000}, {1,20,191,1000}, {3,40,109,500}, {1,10,49,200}, {1,8,273,1000}, {3,20,301,1000}, {7,40,331,1000}, {1,5,361,1000}, {9,40,197,500}, {1,4,107,250}, {11,40,93,200}, {3,10,503,1000}, {13,40,109,200}, {7,20,59,100}, {3,8,639,1000}, {2,5,173,250}, {17,40,3,4}, {9,20,813,1000}, {19,40,441,500}, {1,2,959,1000}, {21,40,261,250}, {11,20,1139,1000}, {23,40,249,200}, {3,5,683,500}}},
    {13, 5, 21, 20, {{0,1,1711,10000}, {1,40,28,125}, {1,20,127,500}, {3,40,141,500}, {1,10,309,1000}, {1,8,42,125}, {3,20,91,250}, {7,40,49,125}, {1,5,211,500}, {9,40,227,500}, {1,4,487,1000}, {11,40,261,500}, {3,10,14,25}, {13,40,601,1000}, {7,20,161,250}, {3,8,69,100}, {2,5,741,1000}, {17,40,159,200}, {9,20,427,500}, {19,40,23,25}, {1,2,991,1000}, {21,40,107,100}, {11,20,1157,1000}, {23,40,251,200}, {3,5,683,500}}},
    {13, 5, 11, 10, {{0,1,473,2000}, {1,40,293,1000}, {1,20,81,250}, {3,40,353,1000}, {1,10,381,1000}, {1,8,51,125}, {3,20,109,250}, {7,40,93,200}, {1,5,247,500}, {9,40,263,500}, {1,4,279,500}, {11,40,74,125}, {3,10,629,1000}, {13,40,167,250}, {7,20,709,1000}, {3,8,753,1000}, {2,5,4,5}, {17,40,851,1000}, {9,20,181,200}, {19,40,193,200}, {1,2,1029,1000}, {21,40,11,10}, {11,20,589,500}, {23,40,1263,1000}, {3,5,683,500}}},
    {13, 5, 6, 5, {{0,1,1601,5000}, {1,40,381,1000}, {1,20,83,200}, {3,40,89,200}, {1,10,237,500}, {1,8,251,500}, {3,20,53,100}, {7,40,559,1000}, {1,5,147,250}, {9,40,619,1000}, {1,4,13,20}, {11,40,683,1000}, {3,10,359,500}, {13,40,753,1000}, {7,20,99,125}, {3,8,104,125}, {2,5,437,500}, {17,40,919,1000}, {9,20,121,125}, {19,40,1019,1000}, {1,2,537,500}, {21,40,567,500}, {11,20,1197,1000}, {23,40,1267,1000}, {3,5,683,500}}},
    {53, 20, 1, 1, {{0,1,0,1}, {1,40,2,25}, {1,20,59,500}, {3,40,19,125}, {1,10,183,1000}, {1,8,107,500}, {3,20,49,200}, {7,40,277,1000}, {1,5,31,100}, {9,40,69,200}, {1,4,381,1000}, {11,40,21,50}, {3,10,461,1000}, {13,40,253,500}, {7,20,277,500}, {3,8,303,500}, {2,5,661,1000}, {17,40,723,1000}, {9,20,79,100}, {19,40,173,200}, {1,2,473,500}, {21,40,1037,1000}, {11,20,57,50}, {23,40,251,200}, {3,5,1387,1000}}},
    {53, 20, 2001, 2000, {{0,1,11,625}, {1,40,21,250}, {1,20,121,1000}, {3,40,77,500}, {1,10,37,200}, {1,8,27,125}, {3,20,247,1000}, {7,40,279,1000}, {1,5,39,125}, {9,40,173,500}, {1,4,383,1000}, {11,40,211,500}, {3,10,463,1000}, {13,40,507,1000}, {7,20,111,200}, {3,8,607,1000}, {2,5,331,500}, {17,40,181,250}, {9,20,791,1000}, {19,40,433,500}, {1,2,947,1000}, {21,40,519,500}, {11,20,1141,1000}, {23,40,157,125}, {3,5,1387,1000}}},
    {53, 20, 1001, 1000, {{0,1,249,10000}, {1,40,11,125}, {1,20,31,250}, {3,40,39,250}, {1,10,187,1000}, {1,8,109,500}, {3,20,249,1000}, {7,40,7,25}, {1,5,313,1000}, {9,40,87,250}, {1,4,48,125}, {11,40,423,1000}, {3,10,58,125}, {13,40,127,250}, {7,20,139,250}, {3,8,76,125}, {2,5,663,1000}, {17,40,29,40}, {9,20,99,125}, {19,40,867,1000}, {1,2,237,250}, {21,40,1039,1000}, {11,20,1141,1000}, {23,40,157,125}, {3,5,1387,1000}}},
    {53, 20, 201, 200, {{0,1,139,2500}, {1,40,11,100}, {1,20,143,1000}, {3,40,87,500}, {1,10,203,1000}, {1,8,29,125}, {3,20,263,1000}, {7,40,147,500}, {1,5,163,500}, {9,40,9,25}, {1,4,99,250}, {11,40,217,500}, {3,10,19,40}, {13,40,519,1000}, {7,20,283,500}, {3,8,617,1000}, {2,5,84,125}, {17,40,733,1000}, {9,20,799,1000}, {19,40,873,1000}, {1,2,953,1000}, {21,40,1043,1000}, {11,20,229,200}, {23,40,629,500}, {3,5,1387,1000}}},
    {53, 20, 101, 100, {{0,1,157,2000}, {1,40,131,1000}, {1,20,81,500}, {3,40,191,1000}, {1,10,11,50}, {1,8,249,1000}, {3,20,139,500}, {7,40,309,1000}, {1,5,17,50}, {9,40,187,500}, {1,4,41,100}, {11,40,447,1000}, {3,10,487,1000}, {13,40,531,1000}, {7,20,289,500}, {3,8,157,250}, {2,5,683,1000}, {17,40,743,1000}, {9,20,101,125}, {19,40,881,1000}, {1,2,24,25}, {21,40,1049,1000}, {11,20,1149,1000}, {23,40,63,50}, {3,5,1387,1000}}},
    {53, 20, 51, 50, {{0,1,69,625}, {1,40,81,500}, {1,20,193,1000}, {3,40,221,1000}, {1,10,249,1000}, {1,8,69,250}, {3,20,61,200}, {7,40,67,200}, {1,5,183,500}, {9,40,399,1000}, {1,4,217,500}, {11,40,471,1000}, {3,10,51,100}, {13,40,553,1000}, {7,20,599,1000}, {3,8,81,125}, {2,5,351,500}, {17,40,19,25}, {9,20,33,40}, {19,40,179,200}, {1,2,973,1000}, {21,40,53,50}, {11,20,289,250}, {23,40,158,125}, {3,5,1387,1000}}},
    {53, 20, 21, 20, {{0,1,1721,10000}, {1,40,113,500}, {1,20,32,125}, {3,40,71,250}, {1,10,39,125}, {1,8,339,1000}, {3,20,46,125}, {7,40,397,1000}, {1,5,427,1000}, {9,40,459,1000}, {1,4,493,1000}, {11,40,529,1000}, {3,10,567,1000}, {13,40,76,125}, {7,20,163,250}, {3,8,699,1000}, {2,5,3,4}, {17,40,161,200}, {9,20,433,500}, {19,40,233,250}, {1,2,251,250}, {21,40,271,250}, {11,20,1173,1000}, {23,40,159,125}, {3,5,1387,1000}}},
    {53, 20, 11, 10, {{0,1,2379,10000}, {1,40,59,200}, {1,20,327,1000}, {3,40,89,250}, {1,10,48,125}, {1,8,103,250}, {3,20,11,25}, {7,40,469,1000}, {1,5,499,1000}, {9,40,531,1000}, {1,4,141,250}, {11,40,599,1000}, {3,10,159,250}, {13,40,27,40}, {7,20,179,250}, {3,8,761,1000}, {2,5,809,1000}, {17,40,43,50}, {9,20,229,250}, {19,40,122,125}, {1,2,521,500}, {21,40,1113,1000}, {11,20,149,125}, {23,40,1279,1000}, {3,5,1387,1000}}},
    {53, 20, 6, 5, {{0,1,3221,10000}, {1,40,48,125}, {1,20,209,500}, {3,40,449,1000}, {1,10,477,1000}, {1,8,253,500}, {3,20,107,200}, {7,40,141,250}, {1,5,593,1000}, {9,40,78,125}, {1,4,82,125}, {11,40,689,1000}, {3,10,181,250}, {13,40,19,25}, {7,20,799,1000}, {3,8,839,1000}, {2,5,441,500}, {17,40,116,125}, {9,20,977,1000}, {19,40,1029,1000}, {1,2,217,200}, {21,40,229,200}, {11,20,121,100}, {23,40,1281,1000}, {3,5,1387,1000}}},
    {27, 10, 1, 1, {{0,1,0,1}, {1,40,81,1000}, {1,20,3,25}, {3,40,77,500}, {1,10,93,500}, {1,8,217,1000}, {3,20,249,1000}, {7,40,281,1000}, {1,5,63,200}, {9,40,7,20}, {1,4,97,250}, {11,40,427,1000}, {3,10,469,1000}, {13,40,257,500}, {7,20,281,500}, {3,8,123,200}, {2,5,671,1000}, {17,40,367,500}, {9,20,401,500}, {19,40,439,500}, {1,2,961,1000}, {21,40,1053,1000}, {11,20,579,500}, {23,40,51,40}, {3,5,1409,1000}}},
    {27, 10, 2001, 2000, {{0,1,177,10000}, {1,40,17,200}, {1,20,123,1000}, {3,40,39,250}, {1,10,47,250}, {1,8,219,1000}, {3,20,251,1000}, {7,40,283,1000}, {1,5,317,1000}, {9,40,44,125}, {1,4,389,1000}, {11,40,107,250}, {3,10,471,1000}, {13,40,103,200}, {7,20,141,250}, {3,8,77,125}, {2,5,673,1000}, {17,40,147,200}, {9,20,803,1000}, {19,40,439,500}, {1,2,961,1000}, {21,40,527,500}, {11,20,579,500}, {23,40,51,40}, {3,5,1409,1000}}},
    {27, 10, 1001, 1000, {{0,1,1,40}, {1,40,89,1000}, {1,20,63,500}, {3,40,159,1000}, {1,10,19,100}, {1,8,221,1000}, {3,20,63,250}, {7,40,57,200}, {1,5,159,500}, {9,40,353,1000}, {1,4,391,1000}, {11,40,429,1000}, {3,10,59,125}, {13,40,129,250}, {7,20,113,200}, {3,8,617,1000}, {2,5,337,500}, {17,40,92,125}, {9,20,201,250}, {19,40,879,1000}, {1,2,481,500}, {21,40,527,500}, {11,20,579,500}, {23,40,51,40}, {3,5,1409,1000}}},
    {27, 10, 201, 200, {{0,1,559,10000}, {1,40,111,1000}, {1,20,29,200}, {3,40,22,125}, {1,10,103,500}, {1,8,59,250}, {3,20,267,1000}, {7,40,149,500}, {1,5,331,1000}, {9,40,73,200}, {1,4,201,500}, {11,40,441,1000}, {3,10,241,500}, {13,40,263,500}, {7,20,23,40}, {3,8,313,500}, {2,5,683,1000}, {17,40,93,125}, {9,20,811,1000}, {19,40,443,500}, {1,2,121,125}, {21,40,1059,1000}, {11,20,581,500}, {23,40,1277,1000}, {3,5,1409,1000}}},
    {27, 10, 101, 100, {{0,1,789,10000}, {1,40,33,250}, {1,20,41,250}, {3,40,97,500}, {1,10,223,1000}, {1,8,63,250}, {3,20,141,500}, {7,40,313,1000}, {1,5,69,200}, {9,40,19,50}, {1,4,83,200}, {11,40,227,500}, {3,10,99,200}, {13,40,539,1000}, {7,20,293,500}, {3,8,637,1000}, {2,5,693,1000}, {17,40,377,500}, {9,20,41,50}, {19,40,893,1000}, {1,2,39,40}, {21,40,213,200}, {11,20,233,200}, {23,40,639,500}, {3,5,1409,1000}}},
    {27, 10, 51, 50, {{0,1,1111,10000}, {1,40,41,250}, {1,20,39,200}, {3,40,223,1000}, {1,10,251,1000}, {1,8,7,25}, {3,20,309,1000}, {7,40,339,1000}, {1,5,371,1000}, {9,40,101,250}, {1,4,11,25}, {11,40,477,1000}, {3,10,259,500}, {13,40,561,1000}, {7,20,607,1000}, {3,8,329,500}, {2,5,89,125}, {17,40,771,1000}, {9,20,209,250}, {19,40,227,250}, {1,2,493,500}, {21,40,43,40}, {11,20,1171,1000}, {23,40,1281,1000}, {3,5,1409,1000}}},
    {27, 10, 21, 20, {{0,1,1731,10000}, {1,40,227,1000}, {1,20,129,500}, {3,40,287,1000}, {1,10,63,200}, {1,8,343,1000}, {3,20,371,1000}, {7,40,401,1000}, {1,5,54,125}, {9,40,58,125}, {1,4,499,1000}, {11,40,107,200}, {3,10,287,500}, {13,40,123,200}, {7,20,659,1000}, {3,8,707,1000}, {2,5,19,25}, {17,40,163,200}, {9,20,877,1000}, {19,40,943,1000}, {1,2,509,500}, {21,40,1099,1000}, {11,20,297,250}, {23,40,161,125}, {3,5,1409,1000}}},
    {27, 10, 11, 10, {{0,1,299,1250}, {1,40,297,1000}, {1,20,329,1000}, {3,40,359,1000}, {1,10,387,1000}, {1,8,83,200}, {3,20,111,250}, {7,40,473,1000}, {1,5,63,125}, {9,40,67,125}, {1,4,569,1000}, {11,40,121,200}, {3,10,321,500}, {13,40,681,1000}, {7,20,181,250}, {3,8,769,1000}, {2,5,817,1000}, {17,40,869,1000}, {9,20,463,500}, {19,40,987,1000}, {1,2,527,500}, {21,40,563,500}, {11,20,603,500}, {23,40,647,500}, {3,5,1409,1000}}},
    {27, 10, 6, 5, {{0,1,3239,10000}, {1,40,193,500}, {1,20,421,1000}, {3,40,113,250}, {1,10,481,1000}, {1,8,51,100}, {3,20,539,1000}, {7,40,71,125}, {1,5,299,500}, {9,40,629,1000}, {1,4,331,500}, {11,40,139,200}, {3,10,73,100}, {13,40,767,1000}, {7,20,403,500}, {3,8,847,1000}, {2,5,89,100}, {17,40,937,1000}, {9,20,493,500}, {19,40,1039,1000}, {1,2,219,200}, {21,40,289,250}, {11,20,611,500}, {23,40,647,500}, {3,5,1409,1000}}},
    {14, 5, 1, 1, {{0,1,0,1}, {1,40,21,250}, {1,20,31,250}, {3,40,159,1000}, {1,10,24,125}, {1,8,28,125}, {3,20,32,125}, {7,40,29,100}, {1,5,13,40}, {9,40,361,1000}, {1,4,399,1000}, {11,40,439,1000}, {3,10,483,1000}, {13,40,529,1000}, {7,20,579,1000}, {3,8,79,125}, {2,5,173,250}, {17,40,151,200}, {9,20,413,500}, {19,40,451,500}, {1,2,247,250}, {21,40,1083,1000}, {11,20,1189,1000}, {23,40,1309,1000}, {3,5,729,500}}},
    {14, 5, 2001, 2000, {{0,1,179,10000}, {1,40,11,125}, {1,20,127,1000}, {3,40,161,1000}, {1,10,97,500}, {1,8,113,500}, {3,20,129,500}, {7,40,73,250}, {1,5,163,500}, {9,40,181,500}, {1,4,401,1000}, {11,40,441,1000}, {3,10,121,250}, {13,40,53,100}, {7,20,581,1000}, {3,8,317,500}, {2,5,693,1000}, {17,40,189,250}, {9,20,413,500}, {19,40,903,1000}, {1,2,247,250}, {21,40,271,250}, {11,20,119,100}, {23,40,1309,1000}, {3,5,729,500}}},
    {14, 5, 1001, 1000, {{0,1,253,10000}, {1,40,91,1000}, {1,20,13,100}, {3,40,41,250}, {1,10,49,250}, {1,8,57,250}, {3,20,13,50}, {7,40,293,1000}, {1,5,41,125}, {9,40,91,250}, {1,4,201,500}, {11,40,221,500}, {3,10,243,500}, {13,40,531,1000}, {7,20,291,500}, {3,8,127,200}, {2,5,347,500}, {17,40,757,1000}, {9,20,827,1000}, {19,40,113,125}, {1,2,989,1000}, {21,40,271,250}, {11,20,119,100}, {23,40,131,100}, {3,5,729,500}}},
    {14, 5, 201, 200, {{0,1,113,2000}, {1,40,57,500}, {1,20,149,1000}, {3,40,181,1000}, {1,10,53,250}, {1,8,243,1000}, {3,20,137,500}, {7,40,153,500}, {1,5,17,50}, {9,40,47,125}, {1,4,413,1000}, {11,40,227,500}, {3,10,62,125}, {13,40,271,500}, {7,20,591,1000}, {3,8,161,250}, {2,5,351,500}, {17,40,153,200}, {9,20,167,200}, {19,40,91,100}, {1,2,497,500}, {21,40,136,125}, {11,20,1193,1000}, {23,40,1311,1000}, {3,5,729,500}}},
    {14, 5, 101, 100, {{0,1,797,10000}, {1,40,27,200}, {1,20,21,125}, {3,40,199,1000}, {1,10,229,1000}, {1,8,259,1000}, {3,20,289,1000}, {7,40,321,1000}, {1,5,177,500}, {9,40,39,100}, {1,4,427,1000}, {11,40,233,500}, {3,10,127,250}, {13,40,277,500}, {7,20,301,500}, {3,8,131,200}, {2,5,89,125}, {17,40,387,500}, {9,20,843,1000}, {19,40,459,500}, {1,2,1001,1000}, {21,40,1093,1000}, {11,20,299,250}, {23,40,164,125}, {3,5,729,500}}},
    {14, 5, 51, 50, {{0,1,561,5000}, {1,40,83,500}, {1,20,99,500}, {3,40,57,250}, {1,10,257,1000}, {1,8,143,500}, {3,20,79,250}, {7,40,347,1000}, {1,5,19,50}, {9,40,207,500}, {1,4,451,1000}, {11,40,489,1000}, {3,10,531,1000}, {13,40,23,40}, {7,20,623,1000}, {3,8,337,500}, {2,5,73,100}, {17,40,99,125}, {9,20,429,500}, {19,40,233,250}, {1,2,253,250}, {21,40,551,500}, {11,20,1203,1000}, {23,40,263,200}, {3,5,729,500}}},
    {14, 5, 21, 20, {{0,1,1749,10000}, {1,40,231,1000}, {1,20,263,1000}, {3,40,73,250}, {1,10,8,25}, {1,8,349,1000}, {3,20,379,1000}, {7,40,409,1000}, {1,5,441,1000}, {9,40,237,500}, {1,4,509,1000}, {11,40,547,1000}, {3,10,293,500}, {13,40,629,1000}, {7,20,337,500}, {3,8,181,250}, {2,5,777,1000}, {17,40,167,200}, {9,20,449,500}, {19,40,483,500}, {1,2,1041,1000}, {21,40,9,8}, {11,20,152,125}, {23,40,1319,1000}, {3,5,729,500}}},
    {14, 5, 11, 10, {{0,1,2417,10000}, {1,40,301,1000}, {1,20,167,500}, {3,40,91,250}, {1,10,393,1000}, {1,8,211,500}, {3,20,451,1000}, {7,40,481,1000}, {1,5,513,1000}, {9,40,273,500}, {1,4,29,50}, {11,40,77,125}, {3,10,327,500}, {13,40,139,200}, {7,20,369,500}, {3,8,157,200}, {2,5,417,500}, {17,40,887,1000}, {9,20,189,200}, {19,40,1007,1000}, {1,2,269,250}, {21,40,23,20}, {11,20,154,125}, {23,40,1321,1000}, {3,5,729,500}}},
    {14, 5, 6, 5, {{0,1,3273,10000}, {1,40,391,1000}, {1,20,213,500}, {3,40,229,500}, {1,10,487,1000}, {1,8,517,1000}, {3,20,273,500}, {7,40,72,125}, {1,5,607,1000}, {9,40,639,1000}, {1,4,84,125}, {11,40,353,500}, {3,10,371,500}, {13,40,39,50}, {7,20,819,1000}, {3,8,861,1000}, {2,5,453,500}, {17,40,953,1000}, {9,20,1003,1000}, {19,40,1057,1000}, {1,2,223,200}, {21,40,1177,1000}, {11,20,311,250}, {23,40,1321,1000}, {3,5,729,500}}},
    {29, 10, 1, 1, {{0,1,0,1}, {1,40,43,500}, {1,20,16,125}, {3,40,41,250}, {1,10,197,1000}, {1,8,23,100}, {3,20,33,125}, {7,40,149,500}, {1,5,167,500}, {9,40,371,1000}, {1,4,41,100}, {11,40,113,250}, {3,10,62,125}, {13,40,543,1000}, {7,20,297,500}, {3,8,13,20}, {2,5,71,100}, {17,40,31,40}, {9,20,847,1000}, {19,40,463,500}, {1,2,1013,1000}, {21,40,1111,1000}, {11,20,61,50}, {23,40,1343,1000}, {3,5,1519,1000}}},
    {29, 10, 2001, 2000, {{0,1,9,500}, {1,40,9,100}, {1,20,131,1000}, {3,40,83,500}, {1,10,199,1000}, {1,8,29,125}, {3,20,133,500}, {7,40,3,10}, {1,5,67,200}, {9,40,93,250}, {1,4,411,1000}, {11,40,453,1000}, {3,10,497,1000}, {13,40,109,200}, {7,20,119,200}, {3,8,651,1000}, {2,5,711,1000}, {17,40,97,125}, {9,20,106,125}, {19,40,927,1000}, {1,2,507,500}, {21,40,1111,1000}, {11,20,1221,1000}, {23,40,1343,1000}, {3,5,1519,1000}}},
    {29, 10, 1001, 1000, {{0,1,51,2000}, {1,40,47,500}, {1,20,133,1000}, {3,40,21,125}, {1,10,201,1000}, {1,8,117,500}, {3,20,267,1000}, {7,40,301,1000}, {1,5,337,1000}, {9,40,187,500}, {1,4,413,1000}, {11,40,91,200}, {3,10,249,500}, {13,40,273,500}, {7,20,597,1000}, {3,8,163,250}, {2,5,89,125}, {17,40,777,1000}, {9,20,849,1000}, {19,40,927,1000}, {1,2,507,500}, {21,40,139,125}, {11,20,1221,1000}, {23,40,1343,1000}, {3,5,1519,1000}}},
    {29, 10, 201, 200, {{0,1,57,1000}, {1,40,29,250}, {1,20,19,125}, {3,40,37,200}, {1,10,217,1000}, {1,8,249,1000}, {3,20,281,1000}, {7,40,157,500}, {1,5,349,1000}, {9,40,193,500}, {1,4,53,125}, {11,40,93,200}, {3,10,509,1000}, {13,40,139,250}, {7,20,303,500}, {3,8,661,1000}, {2,5,18,25}, {17,40,157,200}, {9,20,171,200}, {19,40,467,500}, {1,2,51,50}, {21,40,223,200}, {11,20,1223,1000}, {23,40,168,125}, {3,5,1519,1000}}},
    {29, 10, 101, 100, {{0,1,161,2000}, {1,40,137,1000}, {1,20,171,1000}, {3,40,203,1000}, {1,10,117,500}, {1,8,53,200}, {3,20,37,125}, {7,40,329,1000}, {1,5,363,1000}, {9,40,399,1000}, {1,4,219,500}, {11,40,239,500}, {3,10,521,1000}, {13,40,567,1000}, {7,20,617,1000}, {3,8,671,1000}, {2,5,729,1000}, {17,40,397,500}, {9,20,863,1000}, {19,40,941,1000}, {1,2,513,500}, {21,40,28,25}, {11,20,613,500}, {23,40,168,125}, {3,5,1519,1000}}},
    {29, 10, 51, 50, {{0,1,1133,10000}, {1,40,169,1000}, {1,20,101,500}, {3,40,29,125}, {1,10,131,500}, {1,8,73,250}, {3,20,323,1000}, {7,40,71,200}, {1,5,97,250}, {9,40,53,125}, {1,4,461,1000}, {11,40,501,1000}, {3,10,543,1000}, {13,40,589,1000}, {7,20,319,500}, {3,8,691,1000}, {2,5,187,250}, {17,40,81,100}, {9,20,879,1000}, {19,40,477,500}, {1,2,1037,1000}, {21,40,1129,1000}, {11,20,1231,1000}, {23,40,673,500}, {3,5,1519,1000}}},
    {29, 10, 21, 20, {{0,1,883,5000}, {1,40,117,500}, {1,20,133,500}, {3,40,37,125}, {1,10,163,500}, {1,8,71,200}, {3,20,77,200}, {7,40,417,1000}, {1,5,449,1000}, {9,40,483,1000}, {1,4,519,1000}, {11,40,279,500}, {3,10,299,500}, {13,40,321,500}, {7,20,689,1000}, {3,8,739,1000}, {2,5,793,1000}, {17,40,853,1000}, {9,20,917,1000}, {19,40,987,1000}, {1,2,133,125}, {21,40,1149,1000}, {11,20,311,250}, {23,40,337,250}, {3,5,1519,1000}}},
    {29, 10, 11, 10, {{0,1,61,250}, {1,40,38,125}, {1,20,169,500}, {3,40,369,1000}, {1,10,399,1000}, {1,8,107,250}, {3,20,229,500}, {7,40,489,1000}, {1,5,521,1000}, {9,40,277,500}, {1,4,59,100}, {11,40,313,500}, {3,10,133,200}, {13,40,707,1000}, {7,20,94,125}, {3,8,799,1000}, {2,5,849,1000}, {17,40,113,125}, {9,20,963,1000}, {19,40,1027,1000}, {1,2,137,125}, {21,40,293,250}, {11,20,157,125}, {23,40,337,250}, {3,5,1519,1000}}},
    {29, 10, 6, 5, {{0,1,413,1250}, {1,40,79,200}, {1,20,431,1000}, {3,40,463,1000}, {1,10,247,500}, {1,8,131,250}, {3,20,553,1000}, {7,40,73,125}, {1,5,123,200}, {9,40,81,125}, {1,4,681,1000}, {11,40,179,250}, {3,10,753,1000}, {13,40,791,1000}, {7,20,104,125}, {3,8,7,8}, {2,5,23,25}, {17,40,121,125}, {9,20,51,50}, {19,40,43,40}, {1,2,567,500}, {21,40,1197,1000}, {11,20,253,200}, {23,40,337,250}, {3,5,1519,1000}}},
    {3, 1, 1, 1, {{0,1,0,1}, {1,40,89,1000}, {1,20,131,1000}, {3,40,21,125}, {1,10,101,500}, {1,8,59,250}, {3,20,271,1000}, {7,40,153,500}, {1,5,171,500}, {9,40,19,50}, {1,4,21,50}, {11,40,463,1000}, {3,10,127,250}, {13,40,557,1000}, {7,20,609,1000}, {3,8,333,500}, {2,5,727,1000}, {17,40,397,500}, {9,20,867,1000}, {19,40,237,250}, {1,2,519,500}, {21,40,1137,1000}, {11,20,156,125}, {23,40,1373,1000}}},
    {3, 1, 2001, 2000, {{0,1,91,5000}, {1,40,93,1000}, {1,20,67,500}, {3,40,17,100}, {1,10,51,250}, {1,8,119,500}, {3,20,34,125}, {7,40,307,1000}, {1,5,43,125}, {9,40,191,500}, {1,4,211,500}, {11,40,58,125}, {3,10,509,1000}, {13,40,279,500}, {7,20,61,100}, {3,8,667,1000}, {2,5,91,125}, {17,40,159,200}, {9,20,867,1000}, {19,40,949,1000}, {1,2,519,500}, {21,40,569,500}, {11,20,156,125}, {23,40,1373,1000}}},
    {3, 1, 1001, 1000, {{0,1,129,5000}, {1,40,12,125}, {1,20,137,1000}, {3,40,43,250}, {1,10,207,1000}, {1,8,6,25}, {3,20,137,500}, {7,40,309,1000}, {1,5,69,200}, {9,40,383,1000}, {1,4,423,1000}, {11,40,233,500}, {3,10,511,1000}, {13,40,559,1000}, {7,20,611,1000}, {3,8,167,250}, {2,5,729,1000}, {17,40,199,250}, {9,20,217,250}, {19,40,949,1000}, {1,2,1039,1000}, {21,40,569,500}, {11,20,1249,1000}, {23,40,1373,1000}}},
    {3, 1, 201, 200, {{0,1,23,400}, {1,40,119,1000}, {1,20,39,250}, {3,40,189,1000}, {1,10,111,500}, {1,8,127,500}, {3,20,36,125}, {7,40,161,500}, {1,5,357,1000}, {9,40,79,200}, {1,4,217,500}, {11,40,119,250}, {3,10,521,1000}, {13,40,569,1000}, {7,20,31,50}, {3,8,677,1000}, {2,5,737,1000}, {17,40,803,1000}, {9,20,7,8}, {19,40,191,200}, {1,2,261,250}, {21,40,1141,1000}, {11,20,1251,1000}, {23,40,687,500}}},
    {3, 1, 101, 100, {{0,1,203,2500}, {1,40,7,50}, {1,20,7,40}, {3,40,207,1000}, {1,10,239,1000}, {1,8,27,100}, {3,20,303,1000}, {7,40,42,125}, {1,5,93,250}, {9,40,51,125}, {1,4,447,1000}, {11,40,489,1000}, {3,10,533,1000}, {13,40,29,50}, {7,20,79,125}, {3,8,343,500}, {2,5,747,1000}, {17,40,203,250}, {9,20,221,250}, {19,40,481,500}, {1,2,1049,1000}, {21,40,229,200}, {11,20,1253,1000}, {23,40,11,8}}},
    {3, 1, 51, 50, {{0,1,1143,10000}, {1,40,171,1000}, {1,20,41,200}, {3,40,59,250}, {1,10,267,1000}, {1,8,149,500}, {3,20,33,100}, {7,40,181,500}, {1,5,99,250}, {9,40,433,1000}, {1,4,471,1000}, {11,40,64,125}, {3,10,111,200}, {13,40,301,500}, {7,20,163,250}, {3,8,141,200}, {2,5,153,200}, {17,40,207,250}, {9,20,899,1000}, {19,40,487,500}, {1,2,1059,1000}, {21,40,1153,1000}, {11,20,629,500}, {23,40,11,8}}},
    {3, 1, 21, 20, {{0,1,1781,10000}, {1,40,59,250}, {1,20,27,100}, {3,40,301,1000}, {1,10,331,1000}, {1,8,361,1000}, {3,20,391,1000}, {7,40,423,1000}, {1,5,457,1000}, {9,40,123,250}, {1,4,529,1000}, {11,40,71,125}, {3,10,61,100}, {13,40,327,500}, {7,20,351,500}, {3,8,753,1000}, {2,5,809,1000}, {17,40,869,1000}, {9,20,187,200}, {19,40,1007,1000}, {1,2,543,500}, {21,40,293,250}, {11,20,317,250}, {23,40,11,8}}},
    {3, 1, 11, 10, {{0,1,2461,10000}, {1,40,77,250}, {1,20,171,500}, {3,40,187,500}, {1,10,101,250}, {1,8,217,500}, {3,20,93,200}, {7,40,62,125}, {1,5,529,1000}, {9,40,563,1000}, {1,4,599,1000}, {11,40,159,250}, {3,10,169,250}, {13,40,719,1000}, {7,20,191,250}, {3,8,203,250}, {2,5,108,125}, {17,40,23,25}, {9,20,49,50}, {19,40,209,200}, {1,2,279,250}, {21,40,597,500}, {11,20,1279,1000}, {23,40,11,8}}},
    {3, 1, 6, 5, {{0,1,3333,10000}, {1,40,399,1000}, {1,20,109,250}, {3,40,117,250}, {1,10,499,1000}, {1,8,53,100}, {3,20,14,25}, {7,40,591,1000}, {1,5,623,1000}, {9,40,82,125}, {1,4,69,100}, {11,40,363,500}, {3,10,763,1000}, {13,40,401,500}, {7,20,843,1000}, {3,8,887,1000}, {2,5,933,1000}, {17,40,491,500}, {9,20,207,200}, {19,40,1091,1000}, {1,2,1151,1000}, {21,40,152,125}, {11,20,257,200}, {23,40,11,8}}},
    {7, 2, 1, 1, {{0,1,0,1}, {1,20,29,200}, {1,10,28,125}, {3,20,299,1000}, {1,5,189,500}, {1,4,463,1000}, {3,10,14,25}, {7,20,67,100}, {2,5,799,1000}, {9,20,119,125}, {1,2,569,500}, {11,20,1367,1000}}},
    {7, 2, 2001, 2000, {{0,1,47,2500}, {1,20,37,250}, {1,10,113,500}, {3,20,301,1000}, {1,5,379,1000}, {1,4,93,200}, {3,10,561,1000}, {7,20,671,1000}, {2,5,4,5}, {9,20,119,125}, {1,2,569,500}, {11,20,1367,1000}}},
    {7, 2, 1001, 1000, {{0,1,267,10000}, {1,20,151,1000}, {1,10,57,250}, {3,20,303,1000}, {1,5,381,1000}, {1,4,233,500}, {3,10,281,500}, {7,20,84,125}, {2,5,801,1000}, {9,20,953,1000}, {1,2,569,500}, {11,20,1367,1000}}},
    {7, 2, 201, 200, {{0,1,149,2500}, {1,20,169,1000}, {1,10,243,1000}, {3,20,63,200}, {1,5,49,125}, {1,4,477,1000}, {3,10,143,250}, {7,20,681,1000}, {2,5,101,125}, {9,20,959,1000}, {1,2,571,500}, {11,20,171,125}}},
    {7, 2, 101, 100, {{0,1,21,250}, {1,20,47,250}, {1,10,259,1000}, {3,20,33,100}, {1,5,203,500}, {1,4,49,100}, {3,10,73,125}, {7,20,691,1000}, {2,5,817,1000}, {9,20,967,1000}, {1,2,573,500}, {11,20,1369,1000}}},
    {7, 2, 51, 50, {{0,1,1183,10000}, {1,20,219,1000}, {1,10,36,125}, {3,20,89,250}, {1,5,43,100}, {1,4,64,125}, {3,10,151,250}, {7,20,71,100}, {2,5,833,1000}, {9,20,979,1000}, {1,2,231,200}, {11,20,1371,1000}}},
    {7, 2, 21, 20, {{0,1,461,2500}, {1,20,57,200}, {1,10,44,125}, {3,20,209,500}, {1,5,49,100}, {1,4,71,125}, {3,10,657,1000}, {7,20,379,500}, {2,5,437,500}, {9,20,253,250}, {1,2,47,40}, {11,20,687,500}}},
    {7, 2, 11, 10, {{0,1,637,2500}, {1,20,359,1000}, {1,10,213,500}, {3,20,123,250}, {1,5,561,1000}, {1,4,637,1000}, {3,10,721,1000}, {7,20,817,1000}, {2,5,37,40}, {9,20,1051,1000}, {1,2,1199,1000}, {11,20,11,8}}},
    {7, 2, 6, 5, {{0,1,69,200}, {1,20,91,200}, {1,10,261,500}, {3,20,147,250}, {1,5,82,125}, {1,4,91,125}, {3,10,403,500}, {7,20,893,1000}, {2,5,989,1000}, {9,20,1099,1000}, {1,2,153,125}, {11,20,11,8}}},
    {4, 1, 1, 1, {{0,1,0,1}, {1,20,39,250}, {1,10,6,25}, {3,20,321,1000}, {1,5,81,200}, {1,4,497,1000}, {3,10,599,1000}, {7,20,717,1000}, {2,5,427,500}, {9,20,1017,1000}, {1,2,1213,1000}, {11,20,1457,1000}}},
    {4, 1, 2001, 2000, {{0,1,193,10000}, {1,20,159,1000}, {1,10,121,500}, {3,20,323,1000}, {1,5,407,1000}, {1,4,249,500}, {3,10,3,5}, {7,20,359,500}, {2,5,171,200}, {9,20,1017,1000}, {1,2,607,500}, {11,20,1457,1000}}},
    {4, 1, 1001, 1000, {{0,1,273,10000}, {1,20,81,500}, {1,10,61,250}, {3,20,81,250}, {1,5,51,125}, {1,4,1,2}, {3,10,301,500}, {7,20,719,1000}, {2,5,171,200}, {9,20,509,500}, {1,2,607,500}, {11,20,1457,1000}}},
    {4, 1, 201, 200, {{0,1,61,1000}, {1,20,9,50}, {1,10,259,1000}, {3,20,337,1000}, {1,5,21,50}, {1,4,509,1000}, {3,10,611,1000}, {7,20,727,1000}, {2,5,431,500}, {9,20,1023,1000}, {1,2,609,500}, {11,20,1457,1000}}},
    {4, 1, 101, 100, {{0,1,861,10000}, {1,20,199,1000}, {1,10,11,40}, {3,20,351,1000}, {1,5,433,1000}, {1,4,261,500}, {3,10,311,500}, {7,20,92,125}, {2,5,871,1000}, {9,20,1029,1000}, {1,2,1221,1000}, {11,20,1457,1000}}},
    {4, 1, 51, 50, {{0,1,303,2500}, {1,20,23,100}, {1,10,303,1000}, {3,20,377,1000}, {1,5,457,1000}, {1,4,68,125}, {3,10,321,500}, {7,20,151,200}, {2,5,443,500}, {9,20,1041,1000}, {1,2,307,250}, {11,20,1457,1000}}},
    {4, 1, 21, 20, {{0,1,1889,10000}, {1,20,297,1000}, {1,10,367,1000}, {3,20,439,1000}, {1,5,103,200}, {1,4,599,1000}, {3,10,693,1000}, {7,20,4,5}, {2,5,231,250}, {9,20,1069,1000}, {1,2,1243,1000}, {11,20,1457,1000}}},
    {4, 1, 11, 10, {{0,1,2611,10000}, {1,20,371,1000}, {1,10,221,500}, {3,20,64,125}, {1,5,293,500}, {1,4,667,1000}, {3,10,189,250}, {7,20,857,1000}, {2,5,243,250}, {9,20,221,200}, {1,2,1261,1000}, {11,20,1457,1000}}},
    {4, 1, 6, 5, {{0,1,707,2000}, {1,20,469,1000}, {1,10,27,50}, {3,20,609,1000}, {1,5,681,1000}, {1,4,757,1000}, {3,10,839,1000}, {7,20,93,100}, {2,5,129,125}, {9,20,287,250}, {1,2,1279,1000}, {11,20,1457,1000}}},
    {6, 1, 1, 1, {{0,1,0,1}, {1,20,183,1000}, {1,10,7,25}, {3,20,187,500}, {1,5,471,1000}, {1,4,72,125}, {3,10,139,200}, {7,20,829,1000}, {2,5,493,500}, {9,20,1171,1000}, {1,2,279,200}}},
    {6, 1, 2001, 2000, {{0,1,51,2500}, {1,20,37,200}, {1,10,141,500}, {3,20,47,125}, {1,5,473,1000}, {1,4,577,1000}, {3,10,87,125}, {7,20,83,100}, {2,5,493,500}, {9,20,1171,1000}, {1,2,279,200}}},
    {6, 1, 1001, 1000, {{0,1,18,625}, {1,20,47,250}, {1,10,71,250}, {3,20,377,1000}, {1,5,237,500}, {1,4,579,1000}, {3,10,697,1000}, {7,20,831,1000}, {2,5,987,1000}, {9,20,293,250}, {1,2,279,200}}},
    {6, 1, 201, 200, {{0,1,643,10000}, {1,20,103,500}, {1,10,149,500}, {3,20,389,1000}, {1,5,121,250}, {1,4,147,250}, {3,10,141,200}, {7,20,419,500}, {2,5,993,1000}, {9,20,147,125}, {1,2,1397,1000}}},
    {6, 1, 101, 100, {{0,1,227,2500}, {1,20,28,125}, {1,10,157,500}, {3,20,403,1000}, {1,5,62,125}, {1,4,3,5}, {3,10,143,200}, {7,20,423,500}, {2,5,999,1000}, {9,20,1181,1000}, {1,2,1399,1000}}},
    {6, 1, 51, 50, {{0,1,639,5000}, {1,20,51,200}, {1,10,341,1000}, {3,20,107,250}, {1,5,13,25}, {1,4,31,50}, {3,10,733,1000}, {7,20,431,500}, {2,5,1011,1000}, {9,20,1189,1000}, {1,2,1401,1000}}},
    {6, 1, 21, 20, {{0,1,249,1250}, {1,20,81,250}, {1,10,203,500}, {3,20,61,125}, {1,5,72,125}, {1,4,84,125}, {3,10,39,50}, {7,20,903,1000}, {2,5,261,250}, {9,20,121,100}, {1,2,1407,1000}}},
    {6, 1, 11, 10, {{0,1,172,625}, {1,20,401,1000}, {1,10,241,500}, {3,20,281,500}, {1,5,323,500}, {1,4,737,1000}, {3,10,839,1000}, {7,20,477,500}, {2,5,271,250}, {9,20,247,200}, {1,2,353,250}}},
    {6, 1, 6, 5, {{0,1,1863,5000}, {1,20,251,500}, {1,10,291,500}, {3,20,659,1000}, {1,5,739,1000}, {1,4,33,40}, {3,10,917,1000}, {7,20,51,50}, {2,5,227,200}, {9,20,253,200}, {1,2,707,500}}},
  };
}

static constexpr int N_COUP_A = 14;
static const std::array<std::pair<int64_t, int64_t>, N_COUP_A> COUP_A_LEVELS = {{
  {11, 5}, {23, 10}, {12, 5},
  {5, 2}, {51, 20}, {13, 5}, {53, 20}, {27, 10}, {14, 5}, {29, 10},
  {3, 1}, {7, 2}, {4, 1}, {6, 1}
}};
static const std::array<std::pair<int64_t, int64_t>, 10> SOS_GAMS = {{
  {1, 10}, {1, 5}, {7, 20}, {1, 2}, {13, 20}, {4, 5}, {9, 10}, {19, 20}, {49, 50}, {99, 100}
}};

struct PreRung { I alp, u; };
struct PreLadder { I bet; std::vector<PreRung> rungs; };
struct PreSos { I gam, C, alp; };

struct LadderBank {
  I a_inf = I(0.5);
  std::vector<PreLadder> inf_lads;
  std::vector<PreSos> inf_sos;
  std::array<I, N_COUP_A> A_vals;
  std::array<I, N_COUP_A> a_coup_vals;
  std::array<std::vector<PreLadder>, N_COUP_A> coup_lads;
  std::array<std::vector<PreSos>, N_COUP_A> coup_sos;
  std::array<std::array<I, 6>, 6> K_inv{};
  double lam_neg_K_inv_hi = 0.0;

  LadderBank() {
    for (int i = 0; i < 6; ++i) for (int j = 0; j < 6; ++j) K_inv[i][j] = I(0.0);
    for (size_t k = 0; k < 4; ++k) {
      int i = K_INV_PAIRS[k].first, j = K_INV_PAIRS[k].second;
      I kv = rat_i(K_INV_WEIGHTS[k].first, K_INV_WEIGHTS[k].second);
      K_inv[size_t(i)][size_t(j)] = K_inv[size_t(j)][size_t(i)] = kv;
    }
    std::array<std::array<I, 6>, 6> negK{};
    for (int i = 0; i < 6; ++i) for (int j = 0; j < 6; ++j) negK[i][j] = -K_inv[i][j];
    lam_neg_K_inv_hi = sym_interval_lam_max_hi<6>(negK);
    require(lam_neg_K_inv_hi < 2.85, "lam_max(-K_inv) < 2.85");

    for (const auto& l : get_inf_ladders()) {
      PreLadder pl; pl.bet = rat_i(l.b_n, l.b_d);
      for (const auto& r : l.rungs) pl.rungs.push_back({rat_i(r.a_n, r.a_d), rat_i(r.u_n, r.u_d)});
      inf_lads.push_back(std::move(pl));
    }
    for (auto [gn, gd] : SOS_GAMS) {
      I g = rat_i(gn, gd);
      I C = sq(I(1.0) - g) / g;
      I alp = g / (I(1.0) + sq(g));
      inf_sos.push_back({g, C, alp});
    }
    for (int ia = 0; ia < N_COUP_A; ++ia) {
      auto [an, ad] = COUP_A_LEVELS[size_t(ia)];
      I A = rat_i(an, ad);
      A_vals[size_t(ia)] = A;
      a_coup_vals[size_t(ia)] = rat_i(an, 2 * an - ad);
      for (auto [gn, gd] : SOS_GAMS) {
        I g = rat_i(gn, gd);
        I C = (A * sq(I(1.0) - g)) / (g * (A - g));
        I alp = inv_pos(I(2.0) - inv_pos(A) + C);
        coup_sos[size_t(ia)].push_back({g, C, alp});
      }
    }
    for (const auto& l : get_coup_ladders()) {
      int ia = -1;
      for (int k = 0; k < N_COUP_A; ++k)
        if (COUP_A_LEVELS[size_t(k)].first == l.A_n && COUP_A_LEVELS[size_t(k)].second == l.A_d) { ia = k; break; }
      require(ia >= 0, "coup ladder A match");
      PreLadder pl; pl.bet = rat_i(l.b_n, l.b_d);
      for (const auto& r : l.rungs) pl.rungs.push_back({rat_i(r.a_n, r.a_d), rat_i(r.u_n, r.u_d)});
      coup_lads[size_t(ia)].push_back(std::move(pl));
    }
  }
};

struct RowCtx {
  RowSpec spec;
  I pi_v, sqrt2, sqrt3, sqrt6, inv_sqrt2, inv_sqrt6, inv_sqrt12;
  I e1, eta, p1, p2, k_q;
  I l, beta, bA, bB, nu5, sig_g, sig_j;
  I alp, gamB, a0, a2, d2, c0, c1, c2;
  I c11_k, c20_k, c0_xi, c32_k;
  I inv_sqrt_p1, inv_norm_k1, inv_norm_k2, inv_norm_k3, inv_sqrt_p2;
  I L2_tr2p, L2_tr3, L2_tr9;
  I sigA1, sigB1, sigA2, sigB2;

  explicit RowCtx(const RowSpec& s) : spec(s) {
    pi_v = verified_pi();
    sqrt2 = sqrti(I(2.0)); sqrt3 = sqrti(I(3.0)); sqrt6 = sqrti(I(6.0));
    inv_sqrt2 = inv_pos(sqrt2); inv_sqrt6 = inv_pos(sqrt6); inv_sqrt12 = inv_pos(I(2.0) * sqrt3);
    e1 = rat_i(4, 5); eta = rat_i(341, 2500); p1 = rat_i(5, 4); p2 = rat_i(2500, 341);
    l = rat_i(s.L6, 1000000); beta = rat_i(s.B6, 1000000);
    bA = rat_i(s.bA6, 1000000); bB = rat_i(s.bB6, 1000000); nu5 = rat_i(s.nu6, 1000000);
    sig_g = rat_i(s.sig_star_4096, 4096); sig_j = rat_i(s.sig_j6, 1000000);
    k_q = p1 - (sq(bA) + sq(bB)) * p2;
    alp = -bA; gamB = (-bB) * inv_sqrt2;
    a0 = I(1.0) - alp; a2 = alp + gamB; d2 = alp - gamB;
    c0 = l - I(2.0) * beta + sqrt3 * nu5;
    c1 = beta - sqrt3 * nu5;
    c2 = nu5 * inv_sqrt12;
    require(alp.l > 0.0 && gamB.l > 0.0 && a0.l > 0.85 && d2.l > 0.015 && k_q.l > 1.15, "D(z) premises");
    require(c0.l > 0.40 && c1.l > 0.04 && c2.l > 0.0 && (I(3.0)*a0*c1 - a2*c0).l > 0.05, "g(T) premises");

    c11_k = rat_i(-3, 40); c20_k = rat_i(-3, 40); c0_xi = rat_i(-9, 20); c32_k = rat_i(-7, 100);
    I net_k1 = p1 - sq(c11_k) * p2;
    I net_k2 = p1 - sq(c20_k) * p2;
    I net_k3 = p1 - sq(c0_xi) - sq(c32_k) * p2;
    require(net_k1.l > 1.2 && net_k3.l > 1.01, "exact net quadratic budgets > 1");
    inv_sqrt_p1 = inv_pos(sqrti(p1));
    inv_norm_k1 = inv_pos(sqrti(net_k1));
    inv_norm_k2 = inv_pos(sqrti(net_k2));
    inv_norm_k3 = inv_pos(sqrti(net_k3));
    inv_sqrt_p2 = inv_pos(sqrti(p2));

    I inv_k1 = sq(inv_norm_k1), inv_k3 = sq(inv_norm_k3);
    L2_tr2p = I(2.0) * e1;
    L2_tr3  = I(2.0) * (I(1.0) + sq(c11_k)) * inv_k1 + (I(1.0) + sq(c0_xi) + sq(c32_k)) * inv_k3;
    L2_tr9  = L2_tr3 + I(6.0) * eta;

    sigA1 = rat_i(7, 20); sigB1 = rat_i(1, 8);
    sigA2 = rat_i(2, 5);  sigB2 = rat_i(3, 20);
  }

  inline I g_eval(I T) const { return c0 + T * (c1 + T * c2); }
  inline I psi_map(I r) const { I T = sq(r); return (r * g_eval(T)) / (a0 + a2 * T); }
  inline I psit_map(I r) const { I T = sq(r); return (r * g_eval(T)) / (a0 + d2 * T); }
};

// Certify Z0, Z_ret(-3/40), s=0 odd-quintic baselines G_m(0) (m in {0, 2, 5}), and rank-zero B_crit:
inline void certify_1d_baselines(const RowCtx& rw, I& Z0_out, I& Zret_out,
                                 std::array<I, 6>& G0_odd_out, double& B_crit_lo_out) {
  // 1. Exact rank-zero visible-root threshold B_crit = inf_{r > 0} g(r^2)/(sqrt(2)*r):
  //    d/dr [g(r^2)/r] = (3 c2 T^2 + c1 T - c0) / r^2 = 0 at unique T_* = (sqrt(c1^2 + 12 c0 c2) - c1) / (6 c2) > 0!
  //    Moreover, for ANY T_0 > 0, convexity/tangent or exact T_* substitution proves inf_{r>0} g(r^2)/(sqrt(2)*r) = g(T_*)/sqrt(2 T_*):
  //    Verify rigorously: for all T > 0, g(T)/sqrt(T) - g(T_*)/sqrt(T_*) = [(sqrt(T) - sqrt(T_*))^2 / sqrt(T)] * [c1 + c2*(T + 2*sqrt(T*T_*) + 3*T_*)]
  //    when 3 c2 T_*^2 + c1 T_* = c0! Using interval T_* encloses the exact minimum unconditionally!
  I T_star = (sqrti(sq(rw.c1) + I(12.0) * rw.c0 * rw.c2) - rw.c1) / (I(6.0) * rw.c2);
  require(T_star.l > 0.5, "T_star > 0.5");
  B_crit_lo_out = (rw.g_eval(T_star) / sqrti(I(2.0) * T_star)).l;
  require(B_crit_lo_out > 0.30, "B_crit_lo > 0.30");

  // 2. 1D GL3 + Jet<6> Peano quadrature on r in [0, 8.0] for Z0, Z_ret, and G_m(0) = 2 E_z[Re(conj(E_odd,m) z/|z|)]:
  //    Note: at s = 0, ph A_+(z; 0) = z / r (since g(T) > 0), so:
  //      G_0(0) = 2 * int_0^inf 2 r^2 e^{-r^2} dr (= sqrt(pi)),
  //      G_2(0) = 2 * int_0^inf 2 r^2 ((r^2 - 2)/sqrt(2)) e^{-r^2} dr (= -sqrt(pi/8)),
  //      G_5(0) = 2 * int_0^inf 2 r^2 ((r^4 - 6 r^2 + 6)/sqrt(12)) e^{-r^2} dr (= +sqrt(3 pi)/8),
  //      Wait: G_m(0) IS INDEPENDENT OF THE ROW BECAUSE g(T) > 0 HAS CONSTANT PHASE z/|z| AT s = 0!
  //      Let's still enclose G_m(0) via GL3 + Jet<6> (and verify closed-form sqrt(pi) formulas in verify.py!).
  const int NP = 2048;
  const double h = 8.0 / double(NP);
  I acc0(0.0), acc_ret(0.0), acc_g0(0.0), acc_g2(0.0), acc_g5(0.0);
  const I c8_175 = rat_i(8, 175), sqrt35 = sqrti(rat_i(3, 5));
  const I w_gl[3] = {rat_i(5, 9), rat_i(8, 9), rat_i(5, 9)};
  for (int i = 0; i < NP; ++i) {
    double lo = i * h, hi = (i + 1) * h;
    I rm = I(0.5) * (I(lo) + I(hi)), dh = I(0.5) * (I(hi) - I(lo));
    I dh2 = sq(dh), dh7 = dh * dh2 * sq(dh2);
    Jet<6> rj = Jet<6>::var(I(lo, hi)), Tj = sq_j<6>(rj), ej = expneg_j<6>(Tj);
    Jet<6> gj = Jet<6>(rw.c0) + rw.c1 * Tj + rw.c2 * sq_j<6>(Tj);
    Jet<6> base_j = Tj * ej * inv_j<6>(gj);
    Jet<6> mod_f = Jet<6>(I(1.0)) - (rw.c11_k * rw.inv_sqrt2) * (Tj - Jet<6>(I(2.0)));
    Jet<6> ret_j = base_j * sq_j<6>(mod_f);
    Jet<6> j_g0 = (I(4.0) * Tj) * ej;
    Jet<6> j_g2 = j_g0 * ((Tj - Jet<6>(I(2.0))) * rw.inv_sqrt2);
    Jet<6> j_g5 = j_g0 * ((sq_j<6>(Tj) - I(6.0)*Tj + Jet<6>(I(6.0))) * rw.inv_sqrt12);

    I gl0(0.0), glr(0.0), gl_g0(0.0), gl_g2(0.0), gl_g5(0.0);
    I rq[3] = {rm - dh * sqrt35, rm, rm + dh * sqrt35};
    rq[0].l = std::max(0.0, rq[0].l);
    for (int q = 0; q < 3; ++q) {
      I Tq = sq(rq[q]), eq = expneg(Tq), bq = (Tq * eq) / rw.g_eval(Tq);
      I mf = I(1.0) - (rw.c11_k * rw.inv_sqrt2) * (Tq - I(2.0));
      I fg0 = (I(4.0) * Tq) * eq;
      gl0 = gl0 + w_gl[q] * bq;
      glr = glr + w_gl[q] * bq * sq(mf);
      gl_g0 = gl_g0 + w_gl[q] * fg0;
      gl_g2 = gl_g2 + w_gl[q] * (fg0 * ((Tq - I(2.0)) * rw.inv_sqrt2));
      gl_g5 = gl_g5 + w_gl[q] * (fg0 * ((sq(Tq) - I(6.0)*Tq + I(6.0)) * rw.inv_sqrt12));
    }
    acc0    = acc0    + (dh * gl0   + c8_175 * dh7 * base_j.c[6]);
    acc_ret = acc_ret + (dh * glr   + c8_175 * dh7 * ret_j.c[6]);
    acc_g0  = acc_g0  + (dh * gl_g0 + c8_175 * dh7 * j_g0.c[6]);
    acc_g2  = acc_g2  + (dh * gl_g2 + c8_175 * dh7 * j_g2.c[6]);
    acc_g5  = acc_g5  + (dh * gl_g5 + c8_175 * dh7 * j_g5.c[6]);
  }
  I e64 = expneg(I(64.0));
  I tail0 = (I(65.0) * e64) / rw.g_eval(I(64.0));
  I tailr = (I(274822.0) * e64) / rw.g_eval(I(64.0));
  I tail_g = I(20000.0) * e64;
  Z0_out   = rw.e1 * (I(2.0) * acc0 + I(0.0, tail0.h));
  Zret_out = (I(2.0) * acc_ret + I(0.0, tailr.h)) / (rw.p1 - sq(rw.c11_k) * rw.p2);
  G0_odd_out[0] = acc_g0 + I(-tail_g.h, tail_g.h);
  G0_odd_out[1] = I(0.0);
  G0_odd_out[2] = acc_g2 + I(-tail_g.h, tail_g.h);
  G0_odd_out[3] = I(0.0);
  G0_odd_out[4] = I(0.0);
  G0_odd_out[5] = acc_g5 + I(-tail_g.h, tail_g.h);
}

// ============================================================================
// 5. Shifted-Polar Jet<2> + BivJet12 Origin-Neighborhood (r_* in (0, 1/8]) Lipschitz Encloser
// ============================================================================
inline void certify_origin_L_odd(const RowCtx& rw, std::array<double, 6>& L_orig_hi) {
  // Since G_m(psi(r_*)) is even and C^inf in r_* via shifted polar z = -r_* + rho e^{i phi},
  // G_m'(0) = 0 and for all r_* in (0, 1/8]:
  //   |G_m(s) - G_m(0)| / s^2 <= max_{k=0..15} [ (sup_{xi in [0, r_b]} |(1/2) d^2/dr_*^2 G_m(psi(xi))|) * sup_{r_* in [r_a, r_b]} (r_*/psi(r_*))^2 ].
  L_orig_hi.fill(0.0);
  std::array<double, 6> g2_run_max{};
  g2_run_max.fill(0.0);

  const I two_over_pi = I(2.0) / rw.pi_v;
  const double rho_max = 8.0;
  std::vector<double> rho_edges;
  for (double cur = 0.0; cur < rho_max - 1e-12; ) {
    rho_edges.push_back(cur);
    double st = (cur < 2.0 - 1e-12) ? (1.0 / 64.0) : ((cur < 4.5 - 1e-12) ? (1.0 / 32.0) : 0.125);
    cur = std::min(rho_max, cur + st);
  }
  rho_edges.push_back(rho_max);
  const int NW = 96;
  std::array<double, NW + 1> w_edges_orig{};
  w_edges_orig[0] = 0.0;
  for (int j = 1; j < NW; ++j) w_edges_orig[size_t(j)] = std::min(1.0, double(j) / double(NW));
  w_edges_orig[NW] = 1.0;
  for (int j = 0; j < NW; ++j) require(w_edges_orig[size_t(j)] < w_edges_orig[size_t(j + 1)], "w_edges_orig monotone");

  struct WCellOrig {
    double w0, w1;
    I cp_m, sv_m, jac_m;
    I cp_b, sv_b, jac_b;
    BivJet12 cp_dw, sv_dw, jac_dw;
  };
  auto make_wcell = [&](double w0, double w1) -> WCellOrig {
    I wm = I(0.5) * (I(w0) + I(w1)), wm2 = sq(wm), invm = inv_pos(I(1.0) + wm2);
    I cp_m = (I(1.0) - wm2) * invm; cp_m.l = std::max(0.0, cp_m.l); cp_m.h = std::min(1.0, cp_m.h);
    I sv_m = I(2.0) * wm * invm;    sv_m.l = std::max(0.0, sv_m.l); sv_m.h = std::min(1.0, sv_m.h);
    I jac_m = two_over_pi * (I(2.0) * invm);

    I wb(w0, w1), wb2 = sq(wb), invb = inv_pos(I(1.0) + wb2);
    I cp_b = (I(1.0) - wb2) * invb; cp_b.l = std::max(0.0, cp_b.l); cp_b.h = std::min(1.0, cp_b.h);
    I sv_b = I(2.0) * wb * invb;    sv_b.l = std::max(0.0, sv_b.l); sv_b.h = std::min(1.0, sv_b.h);
    I jac_b = two_over_pi * (I(2.0) * invb);

    Jet<1> wj = Jet<1>::var(wb), wj2 = sq_j(wj), inv1 = inv_j(Jet<1>(I(1.0)) + wj2);
    Jet<1> cp_j1 = (Jet<1>(I(1.0)) - wj2) * inv1;
    Jet<1> sv_j1 = I(2.0) * (wj * inv1);
    Jet<1> jac_j1 = two_over_pi * (I(2.0) * inv1);
    return {w0, w1, cp_m, sv_m, jac_m, cp_b, sv_b, jac_b,
            BivJet12::from_rs1(cp_j1), BivJet12::from_rs1(sv_j1), BivJet12::from_rs1(jac_j1)};
  };
  std::vector<WCellOrig> wcells(NW);
  for (int j = 0; j < NW; ++j) wcells[size_t(j)] = make_wcell(w_edges_orig[size_t(j)], w_edges_orig[size_t(j + 1)]);

  auto eval_orig_ker = [&](const auto& rho_v, const auto& cp_v, const auto& sv_v, const auto& jac_v,
                           const auto& rs_v, const auto& rs2_v, const auto& grs_v,
                           const auto& inv_den_v, const auto& s_v,
                           auto& out_dots) -> bool {
    using J = std::decay_t<decltype(rho_v)>;
    J zx = rho_v * cp_v - rs_v, zy = rho_v * sv_v;
    J T = sq_j(zx) + sq_j(zy);
    c0_mut(T).l = std::max(0.0, c0_ref(T).l);
    J gT = J(rw.c0) + rw.c1 * T + rw.c2 * sq_j(T);
    J dc = (I(2.0) * rs_v) * cp_v - rho_v;
    J num_re = rs_v * dc * (rw.a0 * (J(rw.c1) + rw.c2 * (T + rs2_v)) + rw.a2 * (rw.c2 * (rs2_v * T) - J(rw.c0)))
             - (I(2.0) * rw.gamB) * (rs_v * grs_v) * (rho_v * sq_j(sv_v));
    J At_re = cp_v * gT + num_re * inv_den_v;
    J At_im = sv_v * (gT + (I(2.0) * rw.gamB) * (s_v * zx));
    J At_n2 = sq_j(At_re) + sq_j(At_im);
    if (c0_ref(At_n2).l <= 0.0) return false;
    J inv_At = invsqrt_j(At_n2);
    J ph_re = At_re * inv_At, ph_im = At_im * inv_At;
    J wt_j = (I(2.0) * (jac_v * rho_v)) * expneg_j(T);
    J z2_re = sq_j(zx) - sq_j(zy), z2_im = I(2.0) * (zx * zy);
    J z3_re = zx * z2_re - zy * z2_im, z3_im = zx * z2_im + zy * z2_re;
    J e21_f = (T - J(I(2.0))) * rw.inv_sqrt2;
    J p32_f = (sq_j(T) - I(6.0) * T + J(I(6.0))) * rw.inv_sqrt12;
    J em_re[6] = {zx, zx, zx * e21_f, zx * e21_f, z3_re * rw.inv_sqrt6, zx * p32_f};
    J em_im[6] = {zy, -zy, zy * e21_f, -(zy * e21_f), z3_im * rw.inv_sqrt6, zy * p32_f};
    for (int m = 0; m < 6; ++m) out_dots[size_t(m)] = wt_j * (em_re[m] * ph_re + em_im[m] * ph_im);
    return true;
  };

  for (int k = 0; k < 16; ++k) {
    double ra = double(k) / 128.0, rb = double(k + 1) / 128.0; // covers (0, 1/8]
    I r_box_k(ra, rb), T_k = sq(r_box_k);
    double ratio_rs_s_sq_hi = sq((rw.a0 + rw.a2 * T_k) / (rw.c0 + rw.c1 * T_k + rw.c2 * sq(T_k))).h;

    Jet<2> rs = Jet<2>::var(r_box_k);
    Jet<2> rs2 = sq_j<2>(rs);
    Jet<2> grs = Jet<2>(rw.c0) + rw.c1 * rs2 + rw.c2 * sq_j<2>(rs2);
    Jet<2> inv_den_rs = inv_j<2>(Jet<2>(rw.a0) + rw.a2 * rs2);
    Jet<2> s_val = (rs * grs) * inv_den_rs;

    BivJet12 rs_bv = BivJet12::from_aux2(rs);
    BivJet12 rs2_bv = BivJet12::from_aux2(rs2);
    BivJet12 grs_bv = BivJet12::from_aux2(grs);
    BivJet12 inv_den_bv = BivJet12::from_aux2(inv_den_rs);
    BivJet12 s_val_bv = BivJet12::from_aux2(s_val);

    std::array<I, 6> c2_acc{};
    struct CJob { double r0, r1, w0, w1, sgn; int depth, pre_j; };
    std::vector<CJob> cstack;

    for (size_t ir = 0; ir + 1 < rho_edges.size(); ++ir) {
      for (int jw = 0; jw < NW; ++jw) {
        for (double sgn : {+1.0, -1.0}) {
          cstack.push_back({rho_edges[ir], rho_edges[ir + 1], w_edges_orig[size_t(jw)], w_edges_orig[size_t(jw + 1)], sgn, 0, jw});
          while (!cstack.empty()) {
            CJob cj = cstack.back(); cstack.pop_back();
            I rbox(cj.r0, cj.r1), rm = I(0.5) * (I(cj.r0) + I(cj.r1));
            I dr_iv = I(0.5) * (I(cj.r1) - I(cj.r0)), dw_iv = I(0.5) * (I(cj.w1) - I(cj.w0));
            I vol = I(4.0) * (dr_iv * dw_iv);
            WCellOrig wc_local;
            const WCellOrig& wc = (cj.pre_j >= 0) ? wcells[size_t(cj.pre_j)] : (wc_local = make_wcell(cj.w0, cj.w1));

            std::array<Jet<2>, 6> mid_dots;
            std::array<BivJet12, 6> dr_dots, dw_dots;
            BivJet12 rho_dr = BivJet12::from_rs1(Jet<1>::var(rbox));
            bool ok =
                eval_orig_ker(rho_dr, BivJet12(I(cj.sgn) * wc.cp_b), BivJet12(wc.sv_b), BivJet12(wc.jac_b),
                              rs_bv, rs2_bv, grs_bv, inv_den_bv, s_val_bv, dr_dots) &&
                eval_orig_ker(BivJet12(rbox), I(cj.sgn) * wc.cp_dw, wc.sv_dw, wc.jac_dw,
                              rs_bv, rs2_bv, grs_bv, inv_den_bv, s_val_bv, dw_dots) &&
                eval_orig_ker(Jet<2>(rm), Jet<2>(I(cj.sgn) * wc.cp_m), Jet<2>(wc.sv_m), Jet<2>(wc.jac_m),
                              rs, rs2, grs, inv_den_rs, s_val, mid_dots);
            if (!ok) {
              require(cj.depth < 7, "At_n2 wrapping in certify_origin_L_odd");
              double rm_c = std::min(cj.r1, std::max(cj.r0, 0.5 * (cj.r0 + cj.r1)));
              double wm_c = std::min(cj.w1, std::max(cj.w0, 0.5 * (cj.w0 + cj.w1)));
              cstack.push_back({rm_c, cj.r1, wm_c, cj.w1, cj.sgn, cj.depth + 1, -1});
              cstack.push_back({rm_c, cj.r1, cj.w0, wm_c, cj.sgn, cj.depth + 1, -1});
              cstack.push_back({cj.r0, rm_c, wm_c, cj.w1, cj.sgn, cj.depth + 1, -1});
              cstack.push_back({cj.r0, rm_c, cj.w0, wm_c, cj.sgn, cj.depth + 1, -1});
              continue;
            }
            for (int m = 0; m < 6; ++m) {
              // Exact 2D MVT over [rm - dr, rm + dr] x [wm - dw, wm + dw]:
              // |iint (F - F(rm,wm))| <= vol * 0.5 * (dr * sup |dF/drho| + dw * sup |dF/dw|)
              double err_m = mul_up(0.5, add_up(mul_up(dr_iv.h, dr_dots[size_t(m)].c[1][2].abs_hi()),
                                                mul_up(dw_iv.h, dw_dots[size_t(m)].c[1][2].abs_hi())));
              c2_acc[size_t(m)] = c2_acc[size_t(m)] + vol * (mid_dots[size_t(m)].c[2] + I(-err_m, err_m));
            }
          }
        }
      }
    }
    // Analytical rho >= 8.0 tail on (1/2) d^2/dr_*^2 (R_tail = 8.0 - 0.125 = 7.875 > 7.5, T0 > 56.25, e^{-T0} < 3.8e-25):
    double tail_c2 = (I(1e7) * expneg(I(56.25))).h;
    for (int m = 0; m < 6; ++m) {
      double g2_abs = add_up(c2_acc[size_t(m)].abs_hi(), tail_c2);
      g2_run_max[size_t(m)] = std::max(g2_run_max[size_t(m)], g2_abs);
      L_orig_hi[size_t(m)] = std::max(L_orig_hi[size_t(m)], mul_up(g2_run_max[size_t(m)], ratio_rs_s_sq_hi));
    }
  }
}

// ============================================================================
// 6. Conjugation-Invariant BivJet12 Unified Binned Shifted-Polar Slab Integrator
// ============================================================================
static constexpr int N_BINS = 98;

template <int D>
struct BinSet {
  I sym_dr;
  std::vector<std::array<std::array<I, D>, D>> U_base, U_der, V_base, V_der;
  std::array<double, N_BINS> EA_hi{};
  std::array<double, N_BINS> E2_hi{};
  std::array<double, N_BINS> ratio_hi{};
  std::array<bool, N_BINS> active{};
  BinSet() : sym_dr(0.0), U_base(N_BINS), U_der(N_BINS), V_base(N_BINS), V_der(N_BINS) {
    for (int b = 0; b < N_BINS; ++b) {
      for (int i = 0; i < D; ++i) for (int j = 0; j < D; ++j)
        U_base[b][i][j] = U_der[b][i][j] = V_base[b][i][j] = V_der[b][i][j] = I(0.0);
      EA_hi[b] = 0.0; E2_hi[b] = 0.0; ratio_hi[b] = 0.0; active[b] = false;
    }
  }
};

struct SlabData {
  std::array<std::array<I, 2>, 2> U2p{}, V2p{};
  std::array<std::array<I, 9>, 9> U9{}, V9{};
  std::array<std::array<I, 6>, 6> N6_odd{};
  I EA_mid, EA_der, EA_iv;
  std::array<I, 6> G6_odd{}, G6_der{};
  I J3_ab, J5_ab; // E[T^2/(2|A+|)] and E[(T-1)(zx^2-zy^2)/(sqrt(2)|A+|)] for exact 2x2 (A,B) blocks
  double EA_tot_hi = 0.0;
  bool has_bins = false;
  BinSet<2> bins2p;
  BinSet<3> bins3;
  BinSet<9> bins9;
};

inline bool eval_slab(const RowCtx& rw, double r_lo, double r_hi, int n_w, double h_rho,
                      bool need_bins, SlabData& out) {
  out = SlabData{};
  out.has_bins = need_bins;

  std::array<std::array<I, 2>, 2> U2m{}, U2d{}, U2o{}, V2m{}, V2d{}, V2o{};
  std::array<std::array<I, 9>, 9> U9m{}, U9d{}, U9o{}, V9m{}, V9d{}, V9o{};
  std::array<std::array<I, 6>, 6> N6m{}, N6d{}, N6o{};
  I EAm(0.0), EAd(0.0), EAo(0.0);
  std::array<I, 6> G6m{}, G6d{}, G6o{};
  I J3m(0.0), J3d(0.0), J3o(0.0), J5m(0.0), J5d(0.0), J5o(0.0);

  std::vector<std::array<std::array<I, 2>, 2>> b2_Um, b2_Ud, b2_Uo, b2_Vm, b2_Vd, b2_Vo;
  std::vector<std::array<std::array<I, 3>, 3>> b3_Um, b3_Ud, b3_Uo, b3_Vm, b3_Vd, b3_Vo;
  std::vector<std::array<std::array<I, 9>, 9>> b9_Um, b9_Ud, b9_Uo, b9_Vm, b9_Vd, b9_Vo;
  if (need_bins) {
    b2_Um.assign(N_BINS, {}); b2_Ud.assign(N_BINS, {}); b2_Uo.assign(N_BINS, {});
    b2_Vm.assign(N_BINS, {}); b2_Vd.assign(N_BINS, {}); b2_Vo.assign(N_BINS, {});
    b3_Um.assign(N_BINS, {}); b3_Ud.assign(N_BINS, {}); b3_Uo.assign(N_BINS, {});
    b3_Vm.assign(N_BINS, {}); b3_Vd.assign(N_BINS, {}); b3_Vo.assign(N_BINS, {});
    b9_Um.assign(N_BINS, {}); b9_Ud.assign(N_BINS, {}); b9_Uo.assign(N_BINS, {});
    b9_Vm.assign(N_BINS, {}); b9_Vd.assign(N_BINS, {}); b9_Vo.assign(N_BINS, {});
  }

  I rs_box(r_lo, r_hi);
  I rm = I(0.5) * (I(r_lo) + I(r_hi));
  I dr = I(0.5) * (I(r_hi) - I(r_lo));
  I s_iv = rw.psi_map(rs_box);
  double rho_max = double(iceil_i64(std::max(r_hi + 7.5, 2.0 * r_hi + 2.0)));

  std::vector<double> rho_edges;
  {
    double cur = 0.0;
    while (cur < rho_max - 1e-12) {
      rho_edges.push_back(cur);
      double step;
      if (need_bins && cur < 0.25 - 1e-12) step = 0.5 * h_rho;
      else if (cur < r_hi + 2.0 - 1e-12) step = h_rho;
      else if (cur >= r_lo - 4.8 - 1e-12 && cur < r_hi + 4.8 - 1e-12) step = std::max(0.0625, h_rho);
      else step = 4.0 * h_rho;
      cur = std::min(rho_max, cur + step);
    }
    rho_edges.push_back(rho_max);
  }

  std::vector<double> w_edges;
  if (r_lo > 3.0) {
    for (int j = 0; j <= n_w; ++j) w_edges.push_back(0.25 * double(j) / double(n_w));
    for (int j = 1; j <= n_w / 2; ++j) w_edges.push_back(0.25 + 0.75 * double(j) / double(n_w / 2));
  } else {
    for (int j = 0; j <= n_w; ++j) w_edges.push_back(double(j) / double(n_w));
  }

  const I two_over_pi = I(2.0) / rw.pi_v;

  // Extra outputs per evaluation point: ea_ker = exp(-T)*rho^2*|At|, g6_ker[m] = 2*exp(-T)*rho*Re(conj(em)*ph), j35_ker[2]
  auto eval_point_D = [&](const auto& rs, const auto& rho, const auto& c_phi, const auto& s_phi,
                          auto& u2p, auto& v2p, auto& u9, auto& v9, auto& od_norm2,
                          auto& weight_fac, auto& ea_ker, auto& g6_ker, auto& j35_ker,
                          I* abs_At_box_out) -> bool {
    using J = std::decay_t<decltype(rs)>;
    J zx = rho * c_phi - rs;
    J zy = rho * s_phi;
    J T  = sq_j(zx) + sq_j(zy);
    c0_mut(T).l = std::max(0.0, c0_ref(T).l);
    J rs2 = sq_j(rs);
    J grs = J(rw.c0) + rw.c1 * rs2 + rw.c2 * sq_j(rs2);
    J inv_den_rs = inv_j(J(rw.a0) + rw.a2 * rs2);
    J s_val = (rs * grs) * inv_den_rs;
    J gT = J(rw.c0) + rw.c1 * T + rw.c2 * sq_j(T);
    J dc = (I(2.0) * rs) * c_phi - rho;

    J num_re = rs * dc * (rw.a0 * (J(rw.c1) + rw.c2 * (T + rs2)) + rw.a2 * (rw.c2 * (rs2 * T) - J(rw.c0)))
             - (I(2.0) * rw.gamB) * (rs * grs) * (rho * sq_j(s_phi));
    J At_re = c_phi * gT + num_re * inv_den_rs;
    J At_im = s_phi * (gT + (I(2.0) * rw.gamB) * (s_val * zx));

    if (c0_ref(rho).l > 0.0) {
      I inv_rho = inv_pos(c0_ref(rho));
      I apos_re = (c0_ref(zx) * c0_ref(gT) + c0_ref(s_val) * (rw.a0 + rw.a2 * sq(c0_ref(zx)) + rw.d2 * sq(c0_ref(zy)))) * inv_rho;
      double lo_r = std::max(c0_ref(At_re).l, apos_re.l), hi_r = std::min(c0_ref(At_re).h, apos_re.h);
      if (lo_r <= hi_r) c0_mut(At_re) = I(lo_r, hi_r);
      if (c0_ref(zx).h < 0.0) {
        I az = -c0_ref(zx), az2 = sq(az);
        I psi_az = rw.psi_map(az);
        I mon_re = ((rw.a0 + rw.a2 * az2) * (c0_ref(s_val) - psi_az)
                  + sq(c0_ref(zy)) * (c0_ref(s_val) * rw.d2 + c0_ref(zx) * (rw.c1 + rw.c2 * (c0_ref(T) + az2)))) * inv_rho;
        double lo_m = std::max(c0_ref(At_re).l, mon_re.l), hi_m = std::min(c0_ref(At_re).h, mon_re.h);
        if (lo_m <= hi_m) c0_mut(At_re) = I(lo_m, hi_m);
      }
    }

    J At_n2 = sq_j(At_re) + sq_j(At_im);
    if (c0_ref(At_n2).l <= 0.0) return false;
    if (abs_At_box_out) *abs_At_box_out = sqrti(c0_ref(At_n2));
    J inv_At = invsqrt_j(At_n2);
    J abs_At = At_n2 * inv_At;
    J ph_re = At_re * inv_At;
    J ph_im = At_im * inv_At;
    J expT = expneg_j(T);
    weight_fac = expT * inv_At;
    J expT_rho = expT * rho;
    ea_ker = (expT_rho * rho) * abs_At;

    J z2_re = sq_j(zx) - sq_j(zy), z2_im = I(2.0) * (zx * zy);
    J z3_re = zx * z2_re - zy * z2_im, z3_im = zx * z2_im + zy * z2_re;
    J Tm1 = T - J(I(1.0)), Tm2 = T - J(I(2.0)), Tm3 = T - J(I(3.0));
    J poly32 = (sq_j(T) - I(6.0) * T + J(I(6.0))) * rw.inv_sqrt12;
    J e21_fac = Tm2 * rw.inv_sqrt2;

    J p2_0_re = zx * rw.inv_sqrt_p1, p2_0_im = zy * rw.inv_sqrt_p1;
    u2p[0] = p2_0_re * ph_re + p2_0_im * ph_im;
    v2p[0] = p2_0_im * ph_re - p2_0_re * ph_im;
    u2p[1] = p2_0_re * ph_re - p2_0_im * ph_im;
    v2p[1] = -p2_0_im * ph_re - p2_0_re * ph_im;

    J k1_rad = (J(I(1.0)) - rw.c11_k * e21_fac) * rw.inv_norm_k1;
    J E9_re[9], E9_im[9];
    E9_re[0] = zx * k1_rad; E9_im[0] = zy * k1_rad;
    J k2_rad = (J(I(1.0)) - rw.c20_k * e21_fac) * rw.inv_norm_k2;
    E9_re[1] = zx * k2_rad; E9_im[1] = -(zy * k2_rad);
    J k3_rad = (e21_fac - J(rw.c0_xi) - rw.c32_k * poly32) * rw.inv_norm_k3;
    E9_re[2] = zx * k3_rad; E9_im[2] = zy * k3_rad;
    E9_re[3] = J(rw.inv_sqrt_p2); E9_im[3] = J(I(0.0));
    I s_e20 = rw.inv_sqrt2 * rw.inv_sqrt_p2;
    E9_re[4] = s_e20 * z2_re; E9_im[4] = s_e20 * z2_im;
    E9_re[5] = rw.inv_sqrt_p2 * Tm1; E9_im[5] = J(I(0.0));
    J s_e31 = (rw.inv_sqrt6 * rw.inv_sqrt_p2) * Tm3;
    E9_re[6] = s_e31 * z2_re; E9_im[6] = s_e31 * z2_im;
    E9_re[7] = E9_re[4]; E9_im[7] = -E9_im[4];
    E9_re[8] = (I(0.5) * rw.inv_sqrt_p2) * (sq_j(T) - I(4.0) * T + J(I(2.0))); E9_im[8] = J(I(0.0));

    for (int j = 0; j < 9; ++j) {
      u9[j] = E9_re[j] * ph_re + E9_im[j] * ph_im;
      v9[j] = E9_im[j] * ph_re - E9_re[j] * ph_im;
    }

    od_norm2[0] = zx;                   od_norm2[6]  = zy;
    od_norm2[1] = zx;                   od_norm2[7]  = -zy;
    od_norm2[2] = zx * e21_fac;         od_norm2[8]  = zy * e21_fac;
    od_norm2[3] = zx * e21_fac;         od_norm2[9]  = -(zy * e21_fac);
    od_norm2[4] = z3_re * rw.inv_sqrt6; od_norm2[10] = z3_im * rw.inv_sqrt6;
    od_norm2[5] = zx * poly32;          od_norm2[11] = zy * poly32;

    J two_expT_rho = I(2.0) * expT_rho;
    for (int m = 0; m < 6; ++m)
      g6_ker[m] = two_expT_rho * (od_norm2[m] * ph_re + od_norm2[m + 6] * ph_im);

    j35_ker[0] = I(0.5) * sq_j(T);
    j35_ker[1] = rw.inv_sqrt2 * (Tm1 * z2_re);
    return true;
  };

  Jet<0> j0_rm(rm), j0_rs_box(rs_box);
  Jet<1> j1_rs = Jet<1>::var(rs_box);
  BivJet12 b12_rs = BivJet12::from_rs1(j1_rs);

  struct WPre {
    double w0, w1;
    I wm, dw, cp_b, sv_b, jac_b, cp_m, sv_m, jac_m;
    BivJet12 cp_b12, sv_b12, jac_b12;
  };
  std::vector<WPre> wpre(w_edges.size() - 1);
  for (size_t jw = 0; jw + 1 < w_edges.size(); ++jw) {
    auto& wp = wpre[jw];
    wp.w0 = w_edges[jw]; wp.w1 = w_edges[jw + 1];
    I wb(wp.w0, wp.w1);
    wp.wm = I(0.5) * (I(wp.w0) + I(wp.w1));
    wp.dw = I(0.5) * (I(wp.w1) - I(wp.w0));
    I w2_b = sq(wb), inv1_b = inv_pos(I(1.0) + w2_b);
    wp.cp_b = (I(1.0) - w2_b) * inv1_b; wp.cp_b.l = std::max(0.0, wp.cp_b.l); wp.cp_b.h = std::min(1.0, wp.cp_b.h);
    wp.sv_b = I(2.0) * wb * inv1_b;     wp.sv_b.l = std::max(0.0, wp.sv_b.l); wp.sv_b.h = std::min(1.0, wp.sv_b.h);
    wp.jac_b = two_over_pi * (I(2.0) * inv1_b);
    I w2_m = sq(wp.wm), inv1_m = inv_pos(I(1.0) + w2_m);
    wp.cp_m = (I(1.0) - w2_m) * inv1_m; wp.cp_m.l = std::max(0.0, wp.cp_m.l);
    wp.sv_m = I(2.0) * wp.wm * inv1_m;
    wp.jac_m = two_over_pi * (I(2.0) * inv1_m);
    Jet<2> wj = Jet<2>::var(wb), wj2 = sq_j<2>(wj), inv1_2 = inv_j<2>(Jet<2>(I(1.0)) + wj2);
    wp.cp_b12  = BivJet12::from_aux2((Jet<2>(I(1.0)) - wj2) * inv1_2);
    wp.sv_b12  = BivJet12::from_aux2((I(2.0) * wj) * inv1_2);
    wp.jac_b12 = BivJet12::from_aux2(two_over_pi * (I(2.0) * inv1_2));
  }

  struct CellJob { double rho0, rho1, w0, w1, sgn; int depth; int pre_jw; };
  std::vector<CellJob> cstack;

  auto accum_cell = [&](double rho0, double rho1, int jw_idx, double sgn) -> bool {
    cstack.clear();
    cstack.push_back({rho0, rho1, wpre[size_t(jw_idx)].w0, wpre[size_t(jw_idx)].w1, sgn, 0, jw_idx});
    while (!cstack.empty()) {
      CellJob cj = cstack.back(); cstack.pop_back();
      I rho_box(cj.rho0, cj.rho1);
      I rho_m = I(0.5) * (I(cj.rho0) + I(cj.rho1));
      I d_rho = I(0.5) * (I(cj.rho1) - I(cj.rho0));

      I cp_b, sv_b, jac_b, cp_m, sv_m, jac_m, d_w;
      BivJet12 cp_b12, sv_b12, jac_b12;
      if (cj.pre_jw >= 0) {
        const auto& wp = wpre[size_t(cj.pre_jw)];
        d_w = wp.dw; cp_b = wp.cp_b; sv_b = wp.sv_b; jac_b = wp.jac_b;
        cp_m = wp.cp_m; sv_m = wp.sv_m; jac_m = wp.jac_m;
        cp_b12 = wp.cp_b12; sv_b12 = wp.sv_b12; jac_b12 = wp.jac_b12;
      } else {
        I wb(cj.w0, cj.w1), wm = I(0.5)*(I(cj.w0)+I(cj.w1));
        d_w = I(0.5)*(I(cj.w1)-I(cj.w0));
        I w2_b = sq(wb), inv1_b = inv_pos(I(1.0) + w2_b);
        cp_b = (I(1.0) - w2_b) * inv1_b; cp_b.l = std::max(0.0, cp_b.l); cp_b.h = std::min(1.0, cp_b.h);
        sv_b = I(2.0) * wb * inv1_b;     sv_b.l = std::max(0.0, sv_b.l); sv_b.h = std::min(1.0, sv_b.h);
        jac_b = two_over_pi * (I(2.0) * inv1_b);
        I w2_m = sq(wm), inv1_m = inv_pos(I(1.0) + w2_m);
        cp_m = (I(1.0) - w2_m) * inv1_m; cp_m.l = std::max(0.0, cp_m.l);
        sv_m = I(2.0) * wm * inv1_m;
        jac_m = two_over_pi * (I(2.0) * inv1_m);
        Jet<2> wj = Jet<2>::var(wb), wj2 = sq_j<2>(wj), inv1_2 = inv_j<2>(Jet<2>(I(1.0)) + wj2);
        cp_b12  = BivJet12::from_aux2((Jet<2>(I(1.0)) - wj2) * inv1_2);
        sv_b12  = BivJet12::from_aux2((I(2.0) * wj) * inv1_2);
        jac_b12 = BivJet12::from_aux2(two_over_pi * (I(2.0) * inv1_2));
      }

      I c_box = I(cj.sgn) * cp_b, c_mid = I(cj.sgn) * cp_m;
      I cell_vol = (I(2.0) * d_rho) * (I(2.0) * d_w);
      I zx_b = rho_box * c_box - rs_box, zy_b = rho_box * sv_b;
      I T_b = sq(zx_b) + sq(zy_b); T_b.l = std::max(0.0, T_b.l);

      std::array<Jet<0>, 2> u2b, v2b, j35b;
      std::array<Jet<0>, 9> u9b, v9b;
      std::array<Jet<0>, 12> odb;
      std::array<Jet<0>, 6> g6b;
      Jet<0> wfb, eab;
      I abs_At_b(0.0);
      bool ok_box = eval_point_D(j0_rs_box, Jet<0>(rho_box), Jet<0>(c_box), Jet<0>(sv_b),
                                 u2b, v2b, u9b, v9b, odb, wfb, eab, g6b, j35b, &abs_At_b);
      if (!ok_box) {
        if (cj.depth >= 5) return false;
        double rm_c = 0.5*(cj.rho0+cj.rho1), wm_c = 0.5*(cj.w0+cj.w1);
        cstack.push_back({rm_c, cj.rho1, wm_c, cj.w1, cj.sgn, cj.depth+1, -1});
        cstack.push_back({rm_c, cj.rho1, cj.w0, wm_c, cj.sgn, cj.depth+1, -1});
        cstack.push_back({cj.rho0, rm_c, wm_c, cj.w1, cj.sgn, cj.depth+1, -1});
        cstack.push_back({cj.rho0, rm_c, cj.w0, wm_c, cj.sgn, cj.depth+1, -1});
        continue;
      }

      I abs_A_b = rho_box * abs_At_b;
      I expT_b = expneg(T_b);
      double EA_c_hi = (cell_vol * jac_b * expT_b * rho_box * abs_A_b).h;

      int b2 = 96, b3 = 96, b9 = 96;
      double r2_hi = std::numeric_limits<double>::infinity();
      double r3_hi = std::numeric_limits<double>::infinity();
      double r9_hi = std::numeric_limits<double>::infinity();
      double E2_2p_hi = 0.0, E2_3_hi = 0.0, E2_9_hi = 0.0;
      if (need_bins) {
        I n2_2p = (I(2.0) * T_b) * rw.e1;
        I e21f = (T_b - I(2.0)) * rw.inv_sqrt2;
        I p32f = (sq(T_b) - I(6.0)*T_b + I(6.0)) * rw.inv_sqrt12;
        I n2_k1 = T_b * sq((I(1.0) - rw.c11_k * e21f) * rw.inv_norm_k1);
        I n2_k3 = T_b * sq((e21f - rw.c0_xi - rw.c32_k * p32f) * rw.inv_norm_k3);
        I n2_3 = I(2.0) * n2_k1 + n2_k3;
        I n2_e6 = rw.eta * (I(1.0) + sq(T_b) + sq(T_b - I(1.0)) + (sq(T_b)*sq(T_b - I(3.0)))/I(6.0)
                            + I(0.25)*sq(sq(T_b) - I(4.0)*T_b + I(2.0)));
        I n2_9 = n2_3 + n2_e6;
        I nm2p = sqrti(n2_2p), nm3 = sqrti(n2_3), nm9 = sqrti(n2_9);
        I wt_norm = cell_vol * jac_b * expT_b * rho_box * I(2.0);
        E2_2p_hi = (wt_norm * nm2p).h;
        E2_3_hi  = (wt_norm * nm3).h;
        E2_9_hi  = (wt_norm * nm9).h;
        if (abs_A_b.l > 0.0) {
          r2_hi = (nm2p / abs_A_b).h;
          r3_hi = (nm3  / abs_A_b).h;
          r9_hi = (nm9  / abs_A_b).h;
        }
        b2 = eighth_octave_bin(r2_hi);
        b3 = eighth_octave_bin(r3_hi);
        b9 = eighth_octave_bin(r9_hi);
      }

      auto commit_meta = [&]() {
        out.EA_tot_hi = add_up(out.EA_tot_hi, EA_c_hi);
        if (!need_bins) return;
        out.bins2p.active[b2] = true;
        out.bins2p.EA_hi[b2] = add_up(out.bins2p.EA_hi[b2], EA_c_hi);
        out.bins2p.E2_hi[b2] = add_up(out.bins2p.E2_hi[b2], E2_2p_hi);
        if (r2_hi > out.bins2p.ratio_hi[b2]) out.bins2p.ratio_hi[b2] = r2_hi;
        out.bins3.active[b3] = true;
        out.bins3.EA_hi[b3] = add_up(out.bins3.EA_hi[b3], EA_c_hi);
        out.bins3.E2_hi[b3] = add_up(out.bins3.E2_hi[b3], E2_3_hi);
        if (r3_hi > out.bins3.ratio_hi[b3]) out.bins3.ratio_hi[b3] = r3_hi;
        out.bins9.active[b9] = true;
        out.bins9.EA_hi[b9] = add_up(out.bins9.EA_hi[b9], EA_c_hi);
        out.bins9.E2_hi[b9] = add_up(out.bins9.E2_hi[b9], E2_9_hi);
        if (r9_hi > out.bins9.ratio_hi[b9]) out.bins9.ratio_hi[b9] = r9_hi;
      };

      if (T_b.l >= 20.0) {
        commit_meta();
        I wfac_b = jac_b * wfb.c[0];
        EAo = EAo + cell_vol * (jac_b * eab.c[0]);
        for (int m = 0; m < 6; ++m) G6o[m] = G6o[m] + cell_vol * (jac_b * g6b[m].c[0]);
        J3o = J3o + cell_vol * (wfac_b * j35b[0].c[0]);
        J5o = J5o + cell_vol * (wfac_b * j35b[1].c[0]);
        for (int i = 0; i < 2; ++i) for (int j = i; j < 2; ++j) {
          I du = cell_vol * (wfac_b * (u2b[i].c[0] * u2b[j].c[0]));
          I dv = cell_vol * (wfac_b * (v2b[i].c[0] * v2b[j].c[0]));
          U2o[i][j] = U2o[i][j] + du; V2o[i][j] = V2o[i][j] + dv;
          if (need_bins) { b2_Uo[b2][i][j] = b2_Uo[b2][i][j] + du; b2_Vo[b2][i][j] = b2_Vo[b2][i][j] + dv; }
        }
        for (int i = 0; i < 9; ++i) for (int j = i; j < 9; ++j) {
          I du = cell_vol * (wfac_b * (u9b[i].c[0] * u9b[j].c[0]));
          I dv = cell_vol * (wfac_b * (v9b[i].c[0] * v9b[j].c[0]));
          U9o[i][j] = U9o[i][j] + du; V9o[i][j] = V9o[i][j] + dv;
          if (need_bins) {
            b9_Uo[b9][i][j] = b9_Uo[b9][i][j] + du; b9_Vo[b9][i][j] = b9_Vo[b9][i][j] + dv;
            if (i < 3 && j < 3) { b3_Uo[b3][i][j] = b3_Uo[b3][i][j] + du; b3_Vo[b3][i][j] = b3_Vo[b3][i][j] + dv; }
          }
        }
        for (int i = 0; i < 6; ++i) for (int j = i; j < 6; ++j) {
          I rd = odb[i].c[0]*odb[j].c[0] + odb[i+6].c[0]*odb[j+6].c[0];
          N6o[i][j] = N6o[i][j] + cell_vol * (wfac_b * rd);
        }
        continue;
      }

      std::array<Jet<0>, 2> u2m_j, v2m_j, j35m_j; std::array<Jet<0>, 9> u9m_j, v9m_j; std::array<Jet<0>, 12> odm; std::array<Jet<0>, 6> g6m_j; Jet<0> wfm, eam_j;
      std::array<Jet<1>, 2> u2d_j, v2d_j, j35d_j; std::array<Jet<1>, 9> u9d_j, v9d_j; std::array<Jet<1>, 12> odd; std::array<Jet<1>, 6> g6d_j; Jet<1> wfd, ead_j;
      std::array<BivJet12, 2> u2r2, v2r2, u2w2, v2w2, j35r2, j35w2;
      std::array<BivJet12, 9> u9r2, v9r2, u9w2, v9w2;
      std::array<BivJet12, 12> odr2, odw2;
      std::array<BivJet12, 6> g6r2, g6w2;
      BivJet12 wfr2, wfw2, ear2, eaw2;

      BivJet12 b12_rho_var = BivJet12::from_aux2(Jet<2>::var(rho_box));
      BivJet12 b12_rho_const(rho_box);
      BivJet12 b12_c_var = I(cj.sgn) * cp_b12;

      bool ok =
          eval_point_D(j0_rm, Jet<0>(rho_m), Jet<0>(c_mid), Jet<0>(sv_m), u2m_j, v2m_j, u9m_j, v9m_j, odm, wfm, eam_j, g6m_j, j35m_j, nullptr) &&
          eval_point_D(j1_rs, Jet<1>(rho_m), Jet<1>(c_mid), Jet<1>(sv_m), u2d_j, v2d_j, u9d_j, v9d_j, odd, wfd, ead_j, g6d_j, j35d_j, nullptr) &&
          eval_point_D(b12_rs, b12_rho_var, BivJet12(c_mid), BivJet12(sv_m), u2r2, v2r2, u9r2, v9r2, odr2, wfr2, ear2, g6r2, j35r2, nullptr) &&
          eval_point_D(b12_rs, b12_rho_const, b12_c_var, sv_b12, u2w2, v2w2, u9w2, v9w2, odw2, wfw2, eaw2, g6w2, j35w2, nullptr);

      if (!ok) {
        if (cj.depth >= 5) return false;
        double rm_c = 0.5 * (cj.rho0 + cj.rho1), wm_c = 0.5 * (cj.w0 + cj.w1);
        cstack.push_back({rm_c, cj.rho1, wm_c, cj.w1, cj.sgn, cj.depth + 1, -1});
        cstack.push_back({rm_c, cj.rho1, cj.w0, wm_c, cj.sgn, cj.depth + 1, -1});
        cstack.push_back({cj.rho0, rm_c, wm_c, cj.w1, cj.sgn, cj.depth + 1, -1});
        cstack.push_back({cj.rho0, rm_c, cj.w0, wm_c, cj.sgn, cj.depth + 1, -1});
        continue;
      }
      commit_meta();

      I w_r2 = cell_vol * (rat_i(1, 3) * sq(d_rho));
      I w_w2 = cell_vol * (rat_i(1, 3) * sq(d_w));
      auto cell_biv = [&](I fm, I fder1, const BivJet12& jr, const BivJet12& jw, I& dm, I& dd) {
        I q2_m = cell_vol * fm + w_r2 * jr.c[0][2] + w_w2 * jw.c[0][2];
        I q0_m = cell_vol * jw.c[0][0];
        double lom = std::max(q2_m.l, q0_m.l), him = std::min(q2_m.h, q0_m.h);
        dm = (lom <= him) ? I(lom, him) : q0_m;

        I q2_d = cell_vol * fder1 + w_r2 * jr.c[1][2] + w_w2 * jw.c[1][2];
        I q0_d = cell_vol * jw.c[1][0];
        double lod = std::max(q2_d.l, q0_d.l), hid = std::min(q2_d.h, q0_d.h);
        dd = (lod <= hid) ? I(lod, hid) : q0_d;
      };

      I wfm_j = jac_m * wfm.c[0];
      Jet<1> wfd_j = jac_m * wfd;
      BivJet12 wfr2_j = jac_m * wfr2;
      BivJet12 wfw2_j = jac_b12 * wfw2;

      {
        I dm, dd;
        cell_biv(jac_m * eam_j.c[0], (jac_m * ead_j).c[1], jac_m * ear2, jac_b12 * eaw2, dm, dd);
        EAm = EAm + dm; EAd = EAd + dd;
      }
      for (int m = 0; m < 6; ++m) {
        I dm, dd;
        cell_biv(jac_m * g6m_j[m].c[0], (jac_m * g6d_j[m]).c[1],
                 jac_m * g6r2[m], jac_b12 * g6w2[m], dm, dd);
        G6m[m] = G6m[m] + dm; G6d[m] = G6d[m] + dd;
      }
      {
        I dm, dd;
        cell_biv(wfm_j * j35m_j[0].c[0], (wfd_j * j35d_j[0]).c[1],
                 wfr2_j * j35r2[0], wfw2_j * j35w2[0], dm, dd);
        J3m = J3m + dm; J3d = J3d + dd;
        cell_biv(wfm_j * j35m_j[1].c[0], (wfd_j * j35d_j[1]).c[1],
                 wfr2_j * j35r2[1], wfw2_j * j35w2[1], dm, dd);
        J5m = J5m + dm; J5d = J5d + dd;
      }

      for (int i = 0; i < 2; ++i) for (int j = i; j < 2; ++j) {
        I dm, dd;
        cell_biv(wfm_j*(u2m_j[i].c[0]*u2m_j[j].c[0]), (wfd_j*(u2d_j[i]*u2d_j[j])).c[1],
                 wfr2_j*(u2r2[i]*u2r2[j]), wfw2_j*(u2w2[i]*u2w2[j]), dm, dd);
        U2m[i][j] = U2m[i][j] + dm; U2d[i][j] = U2d[i][j] + dd;
        if (need_bins) { b2_Um[b2][i][j] = b2_Um[b2][i][j] + dm; b2_Ud[b2][i][j] = b2_Ud[b2][i][j] + dd; }
        cell_biv(wfm_j*(v2m_j[i].c[0]*v2m_j[j].c[0]), (wfd_j*(v2d_j[i]*v2d_j[j])).c[1],
                 wfr2_j*(v2r2[i]*v2r2[j]), wfw2_j*(v2w2[i]*v2w2[j]), dm, dd);
        V2m[i][j] = V2m[i][j] + dm; V2d[i][j] = V2d[i][j] + dd;
        if (need_bins) { b2_Vm[b2][i][j] = b2_Vm[b2][i][j] + dm; b2_Vd[b2][i][j] = b2_Vd[b2][i][j] + dd; }
      }
      for (int i = 0; i < 9; ++i) for (int j = i; j < 9; ++j) {
        I dm, dd;
        cell_biv(wfm_j*(u9m_j[i].c[0]*u9m_j[j].c[0]), (wfd_j*(u9d_j[i]*u9d_j[j])).c[1],
                 wfr2_j*(u9r2[i]*u9r2[j]), wfw2_j*(u9w2[i]*u9w2[j]), dm, dd);
        U9m[i][j] = U9m[i][j] + dm; U9d[i][j] = U9d[i][j] + dd;
        if (need_bins) {
          b9_Um[b9][i][j] = b9_Um[b9][i][j] + dm; b9_Ud[b9][i][j] = b9_Ud[b9][i][j] + dd;
          if (i < 3 && j < 3) { b3_Um[b3][i][j] = b3_Um[b3][i][j] + dm; b3_Ud[b3][i][j] = b3_Ud[b3][i][j] + dd; }
        }
        cell_biv(wfm_j*(v9m_j[i].c[0]*v9m_j[j].c[0]), (wfd_j*(v9d_j[i]*v9d_j[j])).c[1],
                 wfr2_j*(v9r2[i]*v9r2[j]), wfw2_j*(v9w2[i]*v9w2[j]), dm, dd);
        V9m[i][j] = V9m[i][j] + dm; V9d[i][j] = V9d[i][j] + dd;
        if (need_bins) {
          b9_Vm[b9][i][j] = b9_Vm[b9][i][j] + dm; b9_Vd[b9][i][j] = b9_Vd[b9][i][j] + dd;
          if (i < 3 && j < 3) { b3_Vm[b3][i][j] = b3_Vm[b3][i][j] + dm; b3_Vd[b3][i][j] = b3_Vd[b3][i][j] + dd; }
        }
      }
      for (int i = 0; i < 6; ++i) for (int j = i; j < 6; ++j) {
        I dm, dd;
        I fm_ij = (i == j) ? (sq(odm[i].c[0]) + sq(odm[i+6].c[0]))
                           : (odm[i].c[0]*odm[j].c[0] + odm[i+6].c[0]*odm[j+6].c[0]);
        Jet<1> fd_ij = (i == j) ? (sq_j<1>(odd[i]) + sq_j<1>(odd[i+6]))
                                : (odd[i]*odd[j] + odd[i+6]*odd[j+6]);
        BivJet12 fr_ij = odr2[i]*odr2[j] + odr2[i+6]*odr2[j+6];
        BivJet12 fw_ij = odw2[i]*odw2[j] + odw2[i+6]*odw2[j+6];
        cell_biv(wfm_j * fm_ij, (wfd_j * fd_ij).c[1],
                 wfr2_j * fr_ij, wfw2_j * fw_ij, dm, dd);
        N6m[i][j] = N6m[i][j] + dm; N6d[i][j] = N6d[i][j] + dd;
      }
    }
    return true;
  };

  for (size_t ir = 0; ir + 1 < rho_edges.size(); ++ir) {
    double rho0 = rho_edges[ir], rho1 = rho_edges[ir + 1];
    for (size_t jw = 0; jw < wpre.size(); ++jw) {
      if (!accum_cell(rho0, rho1, int(jw), +1.0)) return false;
      if (!accum_cell(rho0, rho1, int(jw), -1.0)) return false;
    }
  }

  I R_tail = I(rho_max) - I(r_hi);
  require(R_tail.l >= 7.5 && R_tail.l >= add_up(r_hi, 1.5), "R_tail >= 7.5");
  I T0 = sq(R_tail);
  I A_lb = (rw.a0 + rw.a2 * T0) * (rw.psi_map(R_tail) - I(s_iv.h));
  require(A_lb.l > 0.5, "A_lb > 0.5");
  I T0_2 = sq(T0), T0_3 = T0_2 * T0, T0_4 = sq(T0_2), T0_5 = T0_4 * T0;
  I expT0 = expneg(T0);
  I g6_tail_num = (T0_5 + I(5.0)*T0_4 + I(20.0)*T0_3 + I(60.0)*T0_2 + I(120.0)*T0 + I(120.0)) * expT0;
  I tail_mag = g6_tail_num / A_lb;
  I EA_tail = (rw.c0 + rw.c1 + rw.c2 + I(s_iv.h) * (rw.a0 + rw.a2)) * (T0_3 + I(3.0)*T0_2 + I(6.0)*T0 + I(6.0)) * expT0;
  I G6_tail = I(2.0) * g6_tail_num;
  I G6_der_tail = I(200.0) * g6_tail_num;
  out.EA_tot_hi = add_up(out.EA_tot_hi, EA_tail.h);

  I sym_tail(-tail_mag.h, tail_mag.h);
  I sym_G_tail(-G6_tail.h, G6_tail.h);
  I sym_Gd_tail(-G6_der_tail.h, G6_der_tail.h);
  I sym_dr(-dr.h, dr.h);

  out.EA_mid = EAm + EAo + I(0.0, EA_tail.h);
  out.EA_der = EAd;
  out.EA_iv  = out.EA_mid + sym_dr * EAd;
  out.EA_iv.l = std::max(0.0, out.EA_iv.l);
  for (int m = 0; m < 6; ++m) {
    out.G6_odd[m] = G6m[m] + sym_dr * G6d[m] + G6o[m] + sym_G_tail;
    out.G6_der[m] = G6d[m] + sym_Gd_tail;
  }
  out.J3_ab = J3m + sym_dr * J3d + J3o + sym_tail; out.J3_ab.l = std::max(0.0, out.J3_ab.l);
  out.J5_ab = J5m + sym_dr * J5d + J5o + sym_tail;

  for (int i = 0; i < 2; ++i) for (int j = i; j < 2; ++j) {
    out.U2p[i][j] = U2m[i][j] + sym_dr * U2d[i][j] + U2o[i][j] + sym_tail;
    out.V2p[i][j] = V2m[i][j] + sym_dr * V2d[i][j] + V2o[i][j] + sym_tail;
    if (i == j) { out.U2p[i][i].l = std::max(0.0, out.U2p[i][i].l); out.V2p[i][i].l = std::max(0.0, out.V2p[i][i].l); }
    out.U2p[j][i] = out.U2p[i][j]; out.V2p[j][i] = out.V2p[i][j];
  }
  for (int i = 0; i < 9; ++i) for (int j = i; j < 9; ++j) {
    out.U9[i][j] = U9m[i][j] + sym_dr * U9d[i][j] + U9o[i][j] + sym_tail;
    out.V9[i][j] = V9m[i][j] + sym_dr * V9d[i][j] + V9o[i][j] + sym_tail;
    if (i == j) { out.U9[i][i].l = std::max(0.0, out.U9[i][i].l); out.V9[i][i].l = std::max(0.0, out.V9[i][i].l); }
    out.U9[j][i] = out.U9[i][j]; out.V9[j][i] = out.V9[i][j];
  }
  for (int i = 0; i < 6; ++i) for (int j = i; j < 6; ++j) {
    out.N6_odd[i][j] = N6m[i][j] + sym_dr * N6d[i][j] + N6o[i][j] + sym_tail;
    if (i == j) out.N6_odd[i][i].l = std::max(0.0, out.N6_odd[i][i].l);
    out.N6_odd[j][i] = out.N6_odd[i][j];
  }

  if (need_bins) {
    out.bins2p.sym_dr = sym_dr;
    out.bins3.sym_dr  = sym_dr;
    out.bins9.sym_dr  = sym_dr;
    for (int b = 0; b < 97; ++b) {
      if (out.bins2p.active[b]) {
        for (int i=0;i<2;++i) for (int j=i;j<2;++j) {
          out.bins2p.U_base[b][i][j] = b2_Um[b][i][j] + b2_Uo[b][i][j];
          out.bins2p.U_der[b][i][j]  = b2_Ud[b][i][j];
          out.bins2p.V_base[b][i][j] = b2_Vm[b][i][j] + b2_Vo[b][i][j];
          out.bins2p.V_der[b][i][j]  = b2_Vd[b][i][j];
          if (i==j) { out.bins2p.U_base[b][i][i].l=std::max(0.0, out.bins2p.U_base[b][i][i].l); out.bins2p.V_base[b][i][i].l=std::max(0.0, out.bins2p.V_base[b][i][i].l); }
          out.bins2p.U_base[b][j][i] = out.bins2p.U_base[b][i][j]; out.bins2p.U_der[b][j][i] = out.bins2p.U_der[b][i][j];
          out.bins2p.V_base[b][j][i] = out.bins2p.V_base[b][i][j]; out.bins2p.V_der[b][j][i] = out.bins2p.V_der[b][i][j];
        }
      }
      if (out.bins3.active[b]) {
        for (int i=0;i<3;++i) for (int j=i;j<3;++j) {
          out.bins3.U_base[b][i][j] = b3_Um[b][i][j] + b3_Uo[b][i][j];
          out.bins3.U_der[b][i][j]  = b3_Ud[b][i][j];
          out.bins3.V_base[b][i][j] = b3_Vm[b][i][j] + b3_Vo[b][i][j];
          out.bins3.V_der[b][i][j]  = b3_Vd[b][i][j];
          if (i==j) { out.bins3.U_base[b][i][i].l=std::max(0.0, out.bins3.U_base[b][i][i].l); out.bins3.V_base[b][i][i].l=std::max(0.0, out.bins3.V_base[b][i][i].l); }
          out.bins3.U_base[b][j][i] = out.bins3.U_base[b][i][j]; out.bins3.U_der[b][j][i] = out.bins3.U_der[b][i][j];
          out.bins3.V_base[b][j][i] = out.bins3.V_base[b][i][j]; out.bins3.V_der[b][j][i] = out.bins3.V_der[b][i][j];
        }
      }
      if (out.bins9.active[b]) {
        for (int i=0;i<9;++i) for (int j=i;j<9;++j) {
          out.bins9.U_base[b][i][j] = b9_Um[b][i][j] + b9_Uo[b][i][j];
          out.bins9.U_der[b][i][j]  = b9_Ud[b][i][j];
          out.bins9.V_base[b][i][j] = b9_Vm[b][i][j] + b9_Vo[b][i][j];
          out.bins9.V_der[b][i][j]  = b9_Vd[b][i][j];
          if (i==j) { out.bins9.U_base[b][i][i].l=std::max(0.0, out.bins9.U_base[b][i][i].l); out.bins9.V_base[b][i][i].l=std::max(0.0, out.bins9.V_base[b][i][i].l); }
          out.bins9.U_base[b][j][i] = out.bins9.U_base[b][i][j]; out.bins9.U_der[b][j][i] = out.bins9.U_der[b][i][j];
          out.bins9.V_base[b][j][i] = out.bins9.V_base[b][i][j]; out.bins9.V_der[b][j][i] = out.bins9.V_der[b][i][j];
        }
      }
    }
    auto set_tail_bin = [&](auto& bs, int dim) {
      bs.active[97] = true;
      bs.EA_hi[97] = EA_tail.h;
      bs.E2_hi[97] = std::numeric_limits<double>::infinity();
      bs.ratio_hi[97] = std::numeric_limits<double>::infinity();
      for (int i = 0; i < dim; ++i) for (int j = 0; j < dim; ++j) {
        bs.U_base[97][i][j] = sym_tail; bs.V_base[97][i][j] = sym_tail;
        bs.U_der[97][i][j]  = I(0.0);   bs.V_der[97][i][j]  = I(0.0);
        if (i == j) { bs.U_base[97][i][i].l = 0.0; bs.V_base[97][i][i].l = 0.0; }
      }
    };
    set_tail_bin(out.bins2p, 2);
    set_tail_bin(out.bins3, 3);
    set_tail_bin(out.bins9, 9);
  }
  return true;
}

// ============================================================================
// 7. Interval-Certified Per-Bin Hybrid Evaluator (Sturm/Bernstein + Sharp SOS)
// ============================================================================
inline std::vector<double> build_tau_edges() {
  std::vector<double> e;
  e.push_back(0.0);
  double t = 1.0 / 1024.0;
  while (t < 4.0) {
    e.push_back(t);
    double nxt = (t >= 0.85 && t < 2.65) ? (t * (65.0 / 64.0)) : (t * (137.0 / 128.0));
    if (nxt > 4.0) nxt = 4.0;
    t = nxt;
  }
  if (e.back() < 4.0) e.push_back(4.0);
  return e;
}

template <int D>
inline void certify_slab_hybrid(const BinSet<D>& bins,
                                const std::array<std::array<I, D>, D>& U_tot,
                                const std::array<std::array<I, D>, D>& V_tot,
                                double EA_tot_hi,
                                const I& L2_tr,
                                const I& a_coup,
                                const std::vector<PreLadder>& ladders,
                                const std::vector<PreSos>& sos_list,
                                const std::vector<double>& tau_edges,
                                bool abort_on_ge1,
                                double& out_kappa_hi,
                                double& out_emax_hi) {
  double large_tau_ratio = (I(0.5) * sqrti(L2_tr)).h;
  require(large_tau_ratio < 1.0, "large-tau >= 4 triangle cap < 1");

  std::array<std::array<I, D>, D> Gp{}, Gm{};
  for (int i = 0; i < D; ++i) for (int j = 0; j < D; ++j) {
    Gp[i][j] = a_coup * U_tot[i][j] + V_tot[i][j];
    Gm[i][j] = U_tot[i][j] + a_coup * V_tot[i][j];
  }
  std::array<double, D> vP_init{}, vM_init{};
  double gp_hi = sym_interval_lam_max_hi<D>(Gp, &vP_init);
  double gm_hi = sym_interval_lam_max_hi<D>(Gm, &vM_init);
  double g_uncond = std::max(gp_hi, gm_hi);
  if (g_uncond < 1.0) {
    out_kappa_hi = std::max(g_uncond, large_tau_ratio);
    out_emax_hi = 0.0;
    return;
  }

  std::array<double, D> vU_tot{}, vV_tot{};
  sym_interval_lam_max_hi<D>(U_tot, &vU_tot);
  sym_interval_lam_max_hi<D>(V_tot, &vV_tot);

  std::vector<int> act_bins;
  for (int b = 0; b < N_BINS; ++b) if (bins.active[b]) act_bins.push_back(b);

  struct GlobalSosPre { double lm, C_tot; };
  std::vector<GlobalSosPre> gsos_pre(sos_list.size());
  for (size_t is = 0; is < sos_list.size(); ++is) {
    const auto& sp = sos_list[is];
    std::array<std::array<I, D>, D> Sp{}, Sm{};
    for (int i = 0; i < D; ++i) for (int j = 0; j < D; ++j) {
      Sp[i][j] = sp.alp * U_tot[i][j] + sp.gam * V_tot[i][j];
      Sm[i][j] = sp.alp * V_tot[i][j] + sp.gam * U_tot[i][j];
    }
    gsos_pre[is] = {std::max(sym_interval_lam_max_hi<D>(Sp), sym_interval_lam_max_hi<D>(Sm)),
                    mul_up(sp.C.h, EA_tot_hi)};
  }
  std::array<double, N_BINS> u0_M{}, v0_M{}, u0_P{}, v0_P{};
  for (int b : act_bins) {
    u0_M[b] = quad_form_mid<D>(bins.U_base[b], vU_tot);
    v0_M[b] = quad_form_mid<D>(bins.V_base[b], vU_tot);
    u0_P[b] = quad_form_mid<D>(bins.U_base[b], vV_tot);
    v0_P[b] = quad_form_mid<D>(bins.V_base[b], vV_tot);
  }

  double max_kappa = large_tau_ratio;
  double max_emax = 0.0;

  const size_t n_ts = tau_edges.size() - 1;
  std::vector<size_t> tau_ord;
  tau_ord.reserve(n_ts);
  if (abort_on_ge1 && n_ts > 155) {
    // Probe peak tau band (~0.65..2.25) first so infeasible A-levels abort on iteration 1 instead of iteration 115:
    const size_t probes[6] = {115, 100, 130, 85, 145, 70};
    std::vector<bool> seen(n_ts, false);
    for (size_t p : probes) { tau_ord.push_back(p); seen[p] = true; }
    for (size_t i = 0; i < n_ts; ++i) if (!seen[i]) tau_ord.push_back(i);
  } else {
    for (size_t i = 0; i < n_ts; ++i) tau_ord.push_back(i);
  }

  for (size_t it : tau_ord) {
    double t0 = tau_edges[it], t1 = tau_edges[it + 1];
    double t0_sq_lo = mul_dn(t0, t0);
    double t1_sq_hi = mul_up(t1, t1);
    double best_r = g_uncond;
    double best_ex = (g_uncond <= 1.0) ? 0.0 : mul_up(sub_up(g_uncond, 1.0), t1_sq_hi);

    for (const auto& gs : gsos_pre) {
      if (t0_sq_lo > 0.0) {
        double r_g = add_up(gs.lm, div_up(gs.C_tot, t0_sq_lo));
        if (r_g < best_r) best_r = r_g;
      }
      double ex_g = (gs.lm >= 1.0) ? add_up(gs.C_tot, mul_up(sub_up(gs.lm, 1.0), t1_sq_hi))
                                   : std::max(0.0, sub_up(gs.C_tot, mul_dn(sub_dn(1.0, gs.lm), t0_sq_lo)));
      if (ex_g < best_ex) best_ex = ex_g;
    }
    if (best_r < 0.9997 && best_ex == 0.0) {
      if (best_r > max_kappa) max_kappa = best_r;
      continue;
    }

    for (const auto& lad : ladders) {
      std::array<double, D> vP = vV_tot, vM = vU_tot;
      double w_m = 0.65;
      for (int step = 0; step < 3; ++step) {
        double w_p = 1.0 - w_m;
        std::array<std::array<I, D>, D> Mp_b{}, Mp_d{}, Mm_b{}, Mm_d{};
        for (int i = 0; i < D; ++i) for (int j = 0; j < D; ++j)
          Mp_b[i][j] = Mp_d[i][j] = Mm_b[i][j] = Mm_d[i][j] = I(0.0);
        double C_hi = 0.0;

        for (int b : act_bins) {
          double u_pM = (step == 0) ? u0_M[b] : quad_form_mid<D>(bins.U_base[b], vM);
          double v_pM = (step == 0) ? v0_M[b] : quad_form_mid<D>(bins.V_base[b], vM);
          double u_pP = (step == 0) ? u0_P[b] : quad_form_mid<D>(bins.U_base[b], vP);
          double v_pP = (step == 0) ? v0_P[b] : quad_form_mid<D>(bins.V_base[b], vP);

          I alp_s = a_coup, bet_s = I(1.0);
          if (is_finite_d(bins.ratio_hi[b])) {
            double U_bar_hi = mul_up(t1, bins.ratio_hi[b]);
            for (const auto& rg : lad.rungs) {
              if (U_bar_hi <= rg.u.l) { alp_s = rg.alp; bet_s = lad.bet; break; }
            }
          }
          double best_sc = w_m * (alp_s.mid()*v_pM + bet_s.mid()*u_pM) + w_p * (alp_s.mid()*u_pP + bet_s.mid()*v_pP);
          int b_type = 0, b_sos = -1;
          double tri_c_hi = 0.0;

          if (t0_sq_lo > 0.0) {
            if (is_finite_d(bins.E2_hi[b])) {
              tri_c_hi = div_up(bins.E2_hi[b], t0);
              if (tri_c_hi < best_sc) { best_sc = tri_c_hi; b_type = 1; }
            }
            double inv_t0sq = div_up(1.0, t0_sq_lo);
            for (int is = 0; is < int(sos_list.size()); ++is) {
              const auto& sp = sos_list[size_t(is)];
              double c_add = mul_up(mul_up(sp.C.h, bins.EA_hi[b]), inv_t0sq);
              double sc3 = c_add + w_m * (sp.alp.mid()*v_pM + sp.gam.mid()*u_pM)
                                 + w_p * (sp.alp.mid()*u_pP + sp.gam.mid()*v_pP);
              if (sc3 < best_sc) { best_sc = sc3; b_type = 2; b_sos = is; }
            }
          }

          if (b_type == 0) {
            for (int i = 0; i < D; ++i) for (int j = i; j < D; ++j) {
              Mp_b[i][j] = Mp_b[i][j] + alp_s * bins.U_base[b][i][j] + bet_s * bins.V_base[b][i][j];
              Mp_d[i][j] = Mp_d[i][j] + alp_s * bins.U_der[b][i][j]  + bet_s * bins.V_der[b][i][j];
              Mm_b[i][j] = Mm_b[i][j] + alp_s * bins.V_base[b][i][j] + bet_s * bins.U_base[b][i][j];
              Mm_d[i][j] = Mm_d[i][j] + alp_s * bins.V_der[b][i][j]  + bet_s * bins.U_der[b][i][j];
            }
          } else if (b_type == 1) {
            I tc(0.0, tri_c_hi);
            for (int i = 0; i < D; ++i) { Mp_b[i][i] = Mp_b[i][i] + tc; Mm_b[i][i] = Mm_b[i][i] + tc; }
          } else {
            const auto& sp = sos_list[size_t(b_sos)];
            for (int i = 0; i < D; ++i) for (int j = i; j < D; ++j) {
              Mp_b[i][j] = Mp_b[i][j] + sp.alp * bins.U_base[b][i][j] + sp.gam * bins.V_base[b][i][j];
              Mp_d[i][j] = Mp_d[i][j] + sp.alp * bins.U_der[b][i][j]  + sp.gam * bins.V_der[b][i][j];
              Mm_b[i][j] = Mm_b[i][j] + sp.alp * bins.V_base[b][i][j] + sp.gam * bins.U_base[b][i][j];
              Mm_d[i][j] = Mm_d[i][j] + sp.alp * bins.V_der[b][i][j]  + sp.gam * bins.U_der[b][i][j];
            }
            C_hi = add_up(C_hi, mul_up(sp.C.h, bins.EA_hi[b]));
          }
        }

        std::array<std::array<I, D>, D> Mp{}, Mm{};
        for (int i = 0; i < D; ++i) {
          for (int j = i; j < D; ++j) {
            Mp[i][j] = Mp_b[i][j] + bins.sym_dr * Mp_d[i][j];
            Mm[i][j] = Mm_b[i][j] + bins.sym_dr * Mm_d[i][j];
            if (i == j) {
              Mp[i][i].l = std::max(0.0, Mp[i][i].l);
              Mm[i][i].l = std::max(0.0, Mm[i][i].l);
            }
            Mp[j][i] = Mp[i][j];
            Mm[j][i] = Mm[i][j];
          }
        }

        std::array<double, D> vp_new{}, vm_new{};
        double lp = sym_interval_lam_max_hi<D>(Mp, &vp_new);
        double lm = sym_interval_lam_max_hi<D>(Mm, &vm_new);
        double lmax = std::max(lp, lm);
        double rv = (t0_sq_lo > 0.0) ? add_up(lmax, div_up(C_hi, t0_sq_lo)) : lmax;
        if (rv < best_r) best_r = rv;
        double ex = (lmax >= 1.0) ? add_up(C_hi, mul_up(sub_up(lmax, 1.0), t1_sq_hi))
                                  : std::max(0.0, sub_up(C_hi, mul_dn(sub_dn(1.0, lmax), t0_sq_lo)));
        if (ex < best_ex) best_ex = ex;

        if (best_r < 0.9997 && best_ex == 0.0) break;
        if (step == 0 && rv >= 1.025) break;
        vP = vp_new; vM = vm_new;
        w_m = (lm > lp) ? std::min(0.95, w_m + 0.22) : std::max(0.05, w_m - 0.22);
      }
      if (best_r < 0.9997 && best_ex == 0.0) break;
    }

    if (best_r > max_kappa) max_kappa = best_r;
    if (best_ex > max_emax) max_emax = best_ex;
    if (abort_on_ge1 && best_r >= 1.0) {
      out_kappa_hi = max_kappa;
      out_emax_hi = max_emax;
      return;
    }
  }

  out_kappa_hi = max_kappa;
  out_emax_hi = max_emax;
}

// ============================================================================
// 8. Theorem 4: All-Dimension Arbitrary Finite-Amplitude ALL-15 Closure on
//    Extremal chi = 42 1D Wick-Junta q(y1) = sig * e_{2,1}(y1) (14 Rows x 4 Scales)
// ============================================================================
struct RadialSlab1D {
  double r_lo, r_hi, s_lo, s_hi;
  double mu5_slab_lo;
  I rm, EA_mid, EA_der;
  std::array<I, 6> G6_iv, AN0_iv, AN1_iv;
  std::array<double, 6> LipG_s_hi; // 2 * sqrt(N6_odd[m][m] * 3*(J0 + bA^2 J2 + bB^2 J3_ab)) >= sup |dG_m/ds|
};

struct JuntaPointResult {
  int mult_n, mult_d;
  int64_t xi1_6, xi2_6;
  I lam_junta_iv;
  double gain14_hi, gain15_hi, share14_hi;
};

struct PsiNode1D {
  double r_k;
  I s_iv;
  I psi_iv;   // Psi_5(s_k) = 2 E_z |A_+(z; s_k)|
  double dpsi_lo; // lower bound >= 0 on Psi_5'(s_k) = 2 E_z [Re(D(z) * conj(ph A_+(z; s_k)))]
  std::array<I, 6> g6_iv; // G_m(s_k) = 2 E_z [Re(conj(E_odd,m(z)) * ph A_+(z; s_k))]
};

// Evaluate (Psi_5(psi(r_k)), Psi_5'(psi(r_k)), G_m(psi(r_k))) at point r_* = r_k >= 0 to < 0.6 ppm
// via 2x2 Gauss-Legendre + Jet<4> Peano quadrature in smooth shifted polar z = -r_k + rho e^{i phi}:
inline PsiNode1D eval_psi_node_gl2_j4(const RowCtx& rw, double r_k, const std::array<I, 6>& G0_odd) {
  if (r_k == 0.0) {
    I psi0 = sqrti(rw.pi_v) * (rw.l - I(0.5) * rw.beta + (rw.sqrt3 * rat_i(1, 8)) * rw.nu5);
    return {0.0, I(0.0), psi0, 0.0, G0_odd};
  }
  I rs(r_k), rs2 = sq(rs);
  I grs = rw.g_eval(rs2), inv_den = inv_pos(rw.a0 + rw.a2 * rs2);
  I s_val = (rs * grs) * inv_den;

  const double rho_max = double(iceil_i64(std::max(r_k + 8.0, 2.0 * r_k + 2.0)));
  const bool ultra_fine = (r_k <= 0.07);
  const int NR = int(iceil_i64(rho_max * (ultra_fine ? 22.0 : 10.0)));
  const int NW = ultra_fine ? 44 : 24;
  std::vector<double> r_edges(size_t(NR) + 1), w_edges(size_t(NW) + 1);
  r_edges[0] = 0.0;
  for (int ir = 1; ir < NR; ++ir) r_edges[size_t(ir)] = std::min(rho_max, (rho_max * double(ir)) / double(NR));
  r_edges[size_t(NR)] = rho_max;
  for (int ir = 0; ir < NR; ++ir) require(r_edges[size_t(ir)] < r_edges[size_t(ir + 1)], "r_edges monotone in eval_psi_node_gl2_j4");
  w_edges[0] = 0.0;
  for (int j = 1; j < NW; ++j) w_edges[size_t(j)] = std::min(1.0, double(j) / double(NW));
  w_edges[size_t(NW)] = 1.0;
  for (int j = 0; j < NW; ++j) require(w_edges[size_t(j)] < w_edges[size_t(j + 1)], "w_edges monotone in eval_psi_node_gl2_j4");

  const I inv_sqrt3 = inv_pos(rw.sqrt3);
  const I c16_45 = rat_i(16, 45);
  const I two_over_pi = I(2.0) / rw.pi_v;

  // Sterbenz-exact verification that [q0.l, q0.h] and [q1.l, q1.h] enclose the exact GL2 nodes m -/+ d/sqrt(3)
  // of [a, b] (for a == 0, m = d = 0.5*b are power-of-two exact; for a > 0 with b <= 2*a, q - a, b - q, and b - a are Sterbenz-exact):
  auto check_gl2_nodes = [](double a, double b, const I& q0, const I& q1) {
    require(a >= 0.0 && b > a && q0.l >= a && q0.h <= b && q1.l >= a && q1.h <= b, "GL2 node outside panel");
    if (a == 0.0) {
      const double m = 0.5 * b; // exact power-of-2 exponent decrement
      const double d2 = mul_dn(m, m), d2_hi = mul_up(m, m);
      require(q1.l <= m || mul_up(3.0, mul_up(sub_up(q1.l, m), sub_up(q1.l, m))) <= d2, "GL2 q1.l > m + d/sqrt(3)");
      require(q1.h > m && mul_dn(3.0, mul_dn(sub_dn(q1.h, m), sub_dn(q1.h, m))) >= d2_hi, "GL2 q1.h < m + d/sqrt(3)");
      require(q0.h >= m || mul_up(3.0, mul_up(sub_up(m, q0.h), sub_up(m, q0.h))) <= d2, "GL2 q0.h < m - d/sqrt(3)");
      require(q0.l < m && mul_dn(3.0, mul_dn(sub_dn(m, q0.l), sub_dn(m, q0.l))) >= d2_hi, "GL2 q0.l > m - d/sqrt(3)");
    } else {
      require(b <= mul_dn(2.0, a), "panel ratio > 2 violates Sterbenz precondition");
      const double ba = sub_up(b, a); // exact by Sterbenz
      require(ba == sub_dn(b, a), "Sterbenz b - a failed");
      const double ba2_lo = mul_dn(ba, ba), ba2_hi = mul_up(ba, ba);
      // 2*(q - m) = (q - a) - (b - q), where (q - a) and (b - q) are exact by Sterbenz since a <= q <= b <= 2*a:
      const double u1l = sub_up(q1.l, a), v1l = sub_dn(b, q1.l);
      const double u1h = sub_dn(q1.h, a), v1h = sub_up(b, q1.h);
      const double u0l = sub_up(q0.l, a), v0l = sub_dn(b, q0.l);
      const double u0h = sub_dn(q0.h, a), v0h = sub_up(b, q0.h);
      require(u1l <= v1l || mul_up(3.0, mul_up(sub_up(u1l, v1l), sub_up(u1l, v1l))) <= ba2_lo, "GL2 q1.l excludes m + d/sqrt(3)");
      require(u1h > v1h && mul_dn(3.0, mul_dn(sub_dn(u1h, v1h), sub_dn(u1h, v1h))) >= ba2_hi, "GL2 q1.h excludes m + d/sqrt(3)");
      require(v0h <= u0h || mul_up(3.0, mul_up(sub_up(v0h, u0h), sub_up(v0h, u0h))) <= ba2_lo, "GL2 q0.h excludes m - d/sqrt(3)");
      require(v0l > u0l && mul_dn(3.0, mul_dn(sub_dn(v0l, u0l), sub_dn(v0l, u0l))) >= ba2_hi, "GL2 q0.l excludes m - d/sqrt(3)");
    }
  };

  struct WPanel4 {
    double w0, w1;
    I dw, dw5;
    I cp_q[2], sv_q[2], jac_q[2];
    Jet<4> cp_j4, sv_j4, jac_j4;
  };
  std::vector<WPanel4> wps(static_cast<size_t>(NW));
  for (int j = 0; j < NW; ++j) {
    double w0 = w_edges[size_t(j)], w1 = w_edges[size_t(j + 1)];
    I wb(w0, w1), wm = I(0.5) * (I(w0) + I(w1)), dw = I(0.5) * (I(w1) - I(w0));
    wps[size_t(j)].w0 = w0;
    wps[size_t(j)].w1 = w1;
    wps[size_t(j)].dw = dw;
    I dw2 = sq(dw); wps[size_t(j)].dw5 = dw * sq(dw2);
    I wq[2] = {wm - dw * inv_sqrt3, wm + dw * inv_sqrt3};
    check_gl2_nodes(w0, w1, wq[0], wq[1]);
    for (int q = 0; q < 2; ++q) {
      I w2 = sq(wq[q]), inv1 = inv_pos(I(1.0) + w2);
      wps[size_t(j)].cp_q[q] = (I(1.0) - w2) * inv1;
      wps[size_t(j)].sv_q[q] = I(2.0) * wq[q] * inv1;
      wps[size_t(j)].jac_q[q] = two_over_pi * (I(2.0) * inv1);
    }
    Jet<4> wj = Jet<4>::var(wb), wj2 = sq_j<4>(wj), inv1_4 = inv_j<4>(Jet<4>(I(1.0)) + wj2);
    wps[size_t(j)].cp_j4  = (Jet<4>(I(1.0)) - wj2) * inv1_4;
    wps[size_t(j)].sv_j4  = (I(2.0) * wj) * inv1_4;
    wps[size_t(j)].jac_j4 = two_over_pi * (I(2.0) * inv1_4);
  }

  auto eval_ker = [&](const auto& rho, const auto& c_phi, const auto& s_phi, const auto& jac,
                      auto& out_psi, auto& out_dpsi, auto& out_g6) -> bool {
    using J = std::decay_t<decltype(rho)>;
    J zx = rho * c_phi - J(rs), zy = rho * s_phi;
    J T = sq_j(zx) + sq_j(zy);
    c0_mut(T).l = std::max(0.0, c0_ref(T).l);
    J gT = J(rw.c0) + rw.c1 * T + rw.c2 * sq_j(T);
    J dc = (I(2.0) * rs) * c_phi - rho;
    J num_re = rs * (dc * (rw.a0 * (J(rw.c1) + rw.c2 * (T + J(rs2))) + rw.a2 * (rw.c2 * (rs2 * T) - J(rw.c0))))
             - (I(2.0) * rw.gamB * rs * grs) * (rho * sq_j(s_phi));
    J At_re = c_phi * gT + num_re * inv_den;
    J At_im = s_phi * (gT + (I(2.0) * rw.gamB * s_val) * zx);
    if (c0_ref(rho).l > 0.0) {
      I inv_rho = inv_pos(c0_ref(rho));
      I apos_re = (c0_ref(zx) * c0_ref(gT) + s_val * (rw.a0 + rw.a2 * sq(c0_ref(zx)) + rw.d2 * sq(c0_ref(zy)))) * inv_rho;
      double lo_r = std::max(c0_ref(At_re).l, apos_re.l), hi_r = std::min(c0_ref(At_re).h, apos_re.h);
      if (lo_r <= hi_r) c0_mut(At_re) = I(lo_r, hi_r);
      if (c0_ref(zx).h < 0.0) {
        I az = -c0_ref(zx), az2 = sq(az);
        I psi_az = rw.psi_map(az);
        I mon_re = ((rw.a0 + rw.a2 * az2) * (s_val - psi_az)
                  + sq(c0_ref(zy)) * (s_val * rw.d2 + c0_ref(zx) * (rw.c1 + rw.c2 * (c0_ref(T) + az2)))) * inv_rho;
        double lo_m = std::max(c0_ref(At_re).l, mon_re.l), hi_m = std::min(c0_ref(At_re).h, mon_re.h);
        if (lo_m <= hi_m) c0_mut(At_re) = I(lo_m, hi_m);
      }
    }
    J At_n2 = sq_j(At_re) + sq_j(At_im);
    if (c0_ref(At_n2).l <= 0.0) return false;
    J abs_At = sqrt_j(At_n2);
    J inv_At = inv_j(abs_At);
    J ph_re = At_re * inv_At, ph_im = At_im * inv_At;
    J expT = expneg_j(T);
    J w_rho = (I(2.0) * (jac * expT)) * rho;
    out_psi = (w_rho * rho) * abs_At;
    // D(z) = 1 - bA*(T-1) - bB*(zx^2 - zy^2 + 2i zx zy)/sqrt(2):
    J z2_re = sq_j(zx) - sq_j(zy), z2_im = I(2.0) * (zx * zy);
    J z3_re = zx * z2_re - zy * z2_im, z3_im = zx * z2_im + zy * z2_re;
    J D_re = J(I(1.0)) - rw.bA * (T - J(I(1.0))) - (rw.bB * rw.inv_sqrt2) * z2_re;
    J D_im = -((rw.bB * rw.inv_sqrt2) * z2_im);
    out_dpsi = w_rho * (D_re * ph_re + D_im * ph_im);
    J e21_f = (T - J(I(2.0))) * rw.inv_sqrt2;
    J p32_f = (sq_j(T) - I(6.0) * T + J(I(6.0))) * rw.inv_sqrt12;
    out_g6[0] = w_rho * (zx * ph_re + zy * ph_im);
    out_g6[1] = w_rho * (zx * ph_re - zy * ph_im);
    out_g6[2] = out_g6[0] * e21_f;
    out_g6[3] = out_g6[1] * e21_f;
    out_g6[4] = w_rho * ((z3_re * ph_re + z3_im * ph_im) * rw.inv_sqrt6);
    out_g6[5] = out_g6[0] * p32_f;
    return true;
  };

  I acc_psi(0.0), acc_dpsi(0.0);
  std::array<I, 6> acc_g6{};
  for (int ir = 0; ir < NR; ++ir) {
    double r0 = r_edges[size_t(ir)], r1 = r_edges[size_t(ir + 1)];
    I rbox(r0, r1), rm = I(0.5) * (I(r0) + I(r1)), dr = I(0.5) * (I(r1) - I(r0));
    I dr2 = sq(dr), dr5 = dr * sq(dr2);
    I rq[2] = {rm - dr * inv_sqrt3, rm + dr * inv_sqrt3};
    check_gl2_nodes(r0, r1, rq[0], rq[1]);
    Jet<4> r_j4 = Jet<4>::var(rbox);

    for (int jw = 0; jw < NW; ++jw) {
      const auto& wp = wps[size_t(jw)];
      for (double sgn : {+1.0, -1.0}) {
        Jet<4> pr4, dpr4, pw4, dpw4;
        std::array<Jet<4>, 6> gr4, gw4;
        bool ok4 =
            eval_ker(r_j4, Jet<4>(I(sgn) * wp.cp_j4.c[0]), Jet<4>(wp.sv_j4.c[0]), Jet<4>(wp.jac_j4.c[0]), pr4, dpr4, gr4) &&
            eval_ker(Jet<4>(rbox), I(sgn) * wp.cp_j4, wp.sv_j4, wp.jac_j4, pw4, dpw4, gw4);
        if (ok4) {
          I gl_p(0.0), gl_dp(0.0);
          std::array<I, 6> gl_g{};
          for (int a = 0; a < 2; ++a) {
            for (int b = 0; b < 2; ++b) {
              Jet<0> p0, dp0;
              std::array<Jet<0>, 6> g0;
              require(eval_ker(Jet<0>(rq[a]), Jet<0>(I(sgn)*wp.cp_q[b]), Jet<0>(wp.sv_q[b]), Jet<0>(wp.jac_q[b]), p0, dp0, g0),
                      "GL2 point failed inside ok4 cell");
              gl_p = gl_p + p0.c[0];
              gl_dp = gl_dp + dp0.c[0];
              for (int m = 0; m < 6; ++m) gl_g[size_t(m)] = gl_g[size_t(m)] + g0[size_t(m)].c[0];
            }
          }
          I area4 = dr * wp.dw;
          I rem_p  = c16_45 * (dr5 * wp.dw * pr4.c[4]  + dr * wp.dw5 * pw4.c[4]);
          I rem_dp = c16_45 * (dr5 * wp.dw * dpr4.c[4] + dr * wp.dw5 * dpw4.c[4]);
          acc_psi  = acc_psi  + (area4 * gl_p  + rem_p);
          acc_dpsi = acc_dpsi + (area4 * gl_dp + rem_dp);
          for (int m = 0; m < 6; ++m) {
            I rem_g = c16_45 * (dr5 * wp.dw * gr4[size_t(m)].c[4] + dr * wp.dw5 * gw4[size_t(m)].c[4]);
            acc_g6[size_t(m)] = acc_g6[size_t(m)] + (area4 * gl_g[size_t(m)] + rem_g);
          }
        } else {
          // Subdivide into 4x4 sub-boxes via Jet<0> enclosure (only triggers if a cell is tiny near a boundary):
          const int NS = 4;
          double sr_e[NS + 1], sw_e[NS + 1];
          sr_e[0] = r0; sr_e[NS] = r1;
          for (int k = 1; k < NS; ++k) sr_e[k] = std::min(r1, std::max(r0, r0 + ((r1 - r0) * double(k)) / double(NS)));
          sw_e[0] = wp.w0; sw_e[NS] = wp.w1;
          for (int k = 1; k < NS; ++k) sw_e[k] = std::min(wp.w1, std::max(wp.w0, wp.w0 + ((wp.w1 - wp.w0) * double(k)) / double(NS)));
          for (int sr = 0; sr < NS; ++sr) {
            I srb(sr_e[sr], sr_e[sr + 1]);
            I d_sr = I(sr_e[sr + 1]) - I(sr_e[sr]);
            for (int sw = 0; sw < NS; ++sw) {
              I swb(sw_e[sw], sw_e[sw + 1]), w2 = sq(swb), inv1 = inv_pos(I(1.0) + w2);
              I scp = I(sgn) * ((I(1.0) - w2) * inv1);
              I ssv = I(2.0) * swb * inv1;
              I sjac = two_over_pi * (I(2.0) * inv1);
              I svol = d_sr * (I(sw_e[sw + 1]) - I(sw_e[sw]));
              Jet<0> p0, dp0;
              std::array<Jet<0>, 6> g0;
              if (eval_ker(Jet<0>(srb), Jet<0>(scp), Jet<0>(ssv), Jet<0>(sjac), p0, dp0, g0)) {
                acc_psi  = acc_psi  + svol * p0.c[0];
                acc_dpsi = acc_dpsi + svol * dp0.c[0];
                for (int m = 0; m < 6; ++m) acc_g6[size_t(m)] = acc_g6[size_t(m)] + svol * g0[size_t(m)].c[0];
              } else {
                // Unconditional non-singular upper/lower fallback (|ph| <= 1, and |E_odd,m(z)| <= sqrt(T)*(2 + T + T^2) for all T >= 0):
                I zx = srb * scp - rs, zy = srb * ssv, T = sq(zx) + sq(zy); T.l = std::max(0.0, T.l);
                I gT = rw.g_eval(T), rtT = sqrti(T);
                I L_abs = rtT * gT;
                I D_abs = I(1.0) + rw.alp * abs_iv(T - I(1.0)) + rw.gamB * T;
                I w_r = I(2.0) * sjac * expneg(T) * srb;
                acc_psi  = acc_psi  + svol * I(0.0, (w_r * (L_abs + s_val * D_abs)).h);
                double dp_bnd = (w_r * D_abs).h;
                acc_dpsi = acc_dpsi + svol * I(-dp_bnd, dp_bnd);
                double g_bnd = (w_r * (rtT * (I(2.0) + T + sq(T)))).h;
                for (int m = 0; m < 6; ++m) acc_g6[size_t(m)] = acc_g6[size_t(m)] + svol * I(-g_bnd, g_bnd);
              }
            }
          }
        }
      }
    }
  }
  I R_tail = I(rho_max) - I(r_k);
  require(R_tail.l >= 8.0, "R_tail >= 8.0 in eval_psi_node_gl2_j4");
  I T0 = sq(R_tail), T0_2 = sq(T0), T0_3 = T0_2 * T0, T0_4 = sq(T0_2), T0_5 = T0_4 * T0;
  I expT0 = expneg(T0);
  I psi_tail = I(2.0) * (rw.c0 + rw.c1 + rw.c2 + I(s_val.h) * (rw.a0 + rw.a2))
             * (T0_3 + I(3.0)*T0_2 + I(6.0)*T0 + I(6.0)) * expT0;
  I g6_tail = I(2.0) * (T0_5 + I(5.0)*T0_4 + I(20.0)*T0_3 + I(60.0)*T0_2 + I(120.0)*T0 + I(120.0)) * expT0;
  acc_psi = acc_psi + I(0.0, psi_tail.h);
  acc_dpsi = acc_dpsi + I(-psi_tail.h, psi_tail.h);
  for (int m = 0; m < 6; ++m) acc_g6[size_t(m)] = acc_g6[size_t(m)] + I(-g6_tail.h, g6_tail.h);
  return {r_k, s_val, acc_psi, std::max(0.0, acc_dpsi.l), acc_g6};
}

inline void certify_junta1d_row(const RowCtx& rw,
                                const std::vector<RadialSlab1D>& rslabs_in,
                                const std::vector<PsiNode1D>& pnodes_base,
                                const std::array<I, 6>& G0_odd,
                                double mu5_eff_lo,
                                I& out_lam_gauss_iv,
                                std::array<JuntaPointResult, 4>& out_pts) {
  require(mu5_eff_lo > 0.1, "mu5_eff_lo > 0.1 required for Theorem 4");
  std::vector<RadialSlab1D> rslabs = rslabs_in;
  // Extend slab table from r_* = 9.0 to 25.0 (s > 55) with 16 coarse slabs for G_m and A*N6 lookups:
  for (int k = 0; k < 16; ++k) {
    double ra = 9.0 + 1.0 * k, rb = 9.0 + 1.0 * (k + 1);
    auto sd_p = std::make_unique<SlabData>();
    require(eval_slab(rw, ra, rb, 20, 0.125, false, *sd_p), "eval_slab [9, 25] failed");
    I A_tail = rat_i(11, 5);
    RadialSlab1D rs{};
    rs.r_lo = ra; rs.r_hi = rb;
    rs.s_lo = rw.psi_map(I(ra)).l; rs.s_hi = rw.psi_map(I(rb)).h;
    rs.mu5_slab_lo = mu5_eff_lo;
    rs.rm = I(0.5) * (I(ra) + I(rb));
    rs.EA_mid = sd_p->EA_mid; rs.EA_der = sd_p->EA_der;
    rs.G6_iv = sd_p->G6_odd;
    I J0_t = rw.p2 * (sd_p->U9[3][3] + sd_p->V9[3][3]);
    I J2_t = rw.p2 * (sd_p->U9[5][5] + sd_p->V9[5][5]);
    I ED2_t = I(3.0) * (J0_t + sq(rw.bA) * J2_t + sq(rw.bB) * sd_p->J3_ab);
    for (int m = 0; m < 6; ++m) {
      rs.AN0_iv[size_t(m)] = A_tail * sd_p->N6_odd[size_t(m)][0];
      rs.AN1_iv[size_t(m)] = A_tail * sd_p->N6_odd[size_t(m)][1];
      rs.LipG_s_hi[size_t(m)] = (I(2.0) * sqrti(I(0.0, sd_p->N6_odd[size_t(m)][size_t(m)].h) * I(0.0, ED2_t.h))).h;
    }
    rslabs.push_back(rs);
  }
  std::sort(rslabs.begin(), rslabs.end(), [](const RadialSlab1D& a, const RadialSlab1D& b) { return a.r_lo < b.r_lo; });
  require(rslabs.front().r_lo == 0.0 && rslabs.back().r_hi == 25.0, "rslabs contiguous [0, 25]");
  for (size_t i = 0; i + 1 < rslabs.size(); ++i)
    require(rslabs[i].r_hi == rslabs[i + 1].r_lo, "rslabs gap");

  // Reuse pnodes_base on [0, 0.50] and append nodes on (0.50, 25]:
  std::vector<PsiNode1D> pnodes = pnodes_base;
  std::vector<double> r_nodes_hi;
  for (int k = 33; k <= 96; ++k) r_nodes_hi.push_back(double(k) / 64.0); // (0.50, 1.5], step 1/64
  for (int k = 13; k <= 32; ++k) r_nodes_hi.push_back(double(k) / 8.0);  // [1.625, 4.0], step 1/8
  for (int k = 5; k <= 25; ++k) r_nodes_hi.push_back(double(k));         // [5.0, 25.0], step 1.0
  for (double rk : r_nodes_hi) pnodes.push_back(eval_psi_node_gl2_j4(rw, rk, G0_odd));
  for (size_t k = 0; k + 1 < pnodes.size(); ++k)
    require(pnodes[k].s_iv.h < pnodes[k + 1].s_iv.l, "PsiNode1D strict s ordering");

  const double s_tbl_max = pnodes.back().s_iv.l;

  // Rigorous O(log N) convex secant-upper / monotone-tangent-lower enclosure of Psi_5(s) = 2 E|A_+(z; s)|:
  auto lookup_psi5_convex = [&](I s_q) -> I {
    require(s_q.l >= 0.0 && s_q.h <= s_tbl_max, "s_q out of PsiNode1D range");
    // 1. Lower bound at s_q.l (since Psi_5 is monotone nondecreasing on [0, inf)!):
    size_t kl = 0, kh = pnodes.size() - 1;
    while (kl < kh) {
      size_t mid = (kl + kh + 1) / 2;
      if (pnodes[mid].s_iv.h <= s_q.l) kl = mid; else kh = mid - 1;
    }
    double ds_lo = std::max(0.0, sub_dn(s_q.l, pnodes[kl].s_iv.h));
    double psi_lo = add_dn(pnodes[kl].psi_iv.l, mul_dn(pnodes[kl].dpsi_lo, ds_lo));
    if (kl + 1 < pnodes.size() && pnodes[kl + 1].s_iv.l <= s_q.l)
      psi_lo = std::max(psi_lo, pnodes[kl].psi_iv.l);

    // 2. Upper bound at s_q.h via convexity secant on [s_{ku}^*, s_{ku+1}^*] containing s_q.h:
    size_t ul = 0, uh = pnodes.size() - 2;
    while (ul < uh) {
      size_t mid = (ul + uh + 1) / 2;
      if (pnodes[mid].s_iv.l <= s_q.h) ul = mid; else uh = mid - 1;
    }
    double u0 = pnodes[ul].psi_iv.h;
    double u1 = std::max(u0, pnodes[ul + 1].psi_iv.h);
    double num_hi = std::max(0.0, sub_up(s_q.h, pnodes[ul].s_iv.l));
    double den_lo = sub_dn(pnodes[ul + 1].s_iv.l, pnodes[ul].s_iv.h);
    double lam_hi = std::min(1.0, div_up(num_hi, den_lo));
    double psi_hi = add_up(u0, mul_up(lam_hi, sub_up(u1, u0)));
    return I(psi_lo, std::max(psi_lo, psi_hi));
  };

  auto lookup_G_AN = [&](I s_q, std::array<I, 6>& g6_out,
                         std::array<I, 6>& an0_out, std::array<I, 6>& an1_out, double& mu5_out) {
    require(s_q.h <= s_tbl_max, "s_q exceeds psi(25) in lookup_G_AN");
    // Find bracketing GL2+Jet<4> point nodes kl (pnodes[kl].s_iv.h <= s_q.l) and ul+1 (pnodes[ul+1].s_iv.l > s_q.h):
    size_t kl = 0, kh = pnodes.size() - 2;
    while (kl < kh) {
      size_t mid = (kl + kh + 1) / 2;
      if (pnodes[mid].s_iv.h <= s_q.l) kl = mid; else kh = mid - 1;
    }
    size_t ul = kl, uh = pnodes.size() - 2;
    while (ul < uh) {
      size_t mid = (ul + uh + 1) / 2;
      if (pnodes[mid].s_iv.l <= s_q.h) ul = mid; else uh = mid - 1;
    }
    const double s_mvt_lo = std::min(s_q.l, pnodes[kl].s_iv.l);
    const double s_mvt_hi = std::max(s_q.h, pnodes[ul + 1].s_iv.h);

    // Binary search first slab overlapping [s_mvt_lo, s_mvt_hi] so lip_s covers the full MVT segment:
    size_t lo_i = 0, hi_i = rslabs.size() - 1;
    while (lo_i < hi_i) {
      size_t mid = (lo_i + hi_i) / 2;
      if (rslabs[mid].s_hi < s_mvt_lo) lo_i = mid + 1; else hi_i = mid;
    }
    bool fst_q = true, fst_mvt = true;
    std::array<double, 6> lip_s{};
    mu5_out = mu5_eff_lo;
    for (size_t idx = lo_i; idx < rslabs.size(); ++idx) {
      const auto& sl = rslabs[idx];
      if (sl.s_lo > s_mvt_hi) break;
      if (sl.s_hi < s_mvt_lo) continue;
      if (fst_mvt) {
        lip_s = sl.LipG_s_hi;
        fst_mvt = false;
      } else {
        for (int m = 0; m < 6; ++m) lip_s[size_t(m)] = std::max(lip_s[size_t(m)], sl.LipG_s_hi[size_t(m)]);
      }
      if (sl.s_hi >= s_q.l && sl.s_lo <= s_q.h) {
        if (fst_q) {
          g6_out = sl.G6_iv; an0_out = sl.AN0_iv; an1_out = sl.AN1_iv;
          mu5_out = sl.mu5_slab_lo;
          fst_q = false;
        } else {
          mu5_out = std::min(mu5_out, sl.mu5_slab_lo);
          for (int m = 0; m < 6; ++m) {
            g6_out[size_t(m)]  = I(std::min(g6_out[size_t(m)].l,  sl.G6_iv[size_t(m)].l),  std::max(g6_out[size_t(m)].h,  sl.G6_iv[size_t(m)].h));
            an0_out[size_t(m)] = I(std::min(an0_out[size_t(m)].l, sl.AN0_iv[size_t(m)].l), std::max(an0_out[size_t(m)].h, sl.AN0_iv[size_t(m)].h));
            an1_out[size_t(m)] = I(std::min(an1_out[size_t(m)].l, sl.AN1_iv[size_t(m)].l), std::max(an1_out[size_t(m)].h, sl.AN1_iv[size_t(m)].h));
          }
        }
      }
    }
    require(!fst_q && !fst_mvt, "lookup_G_AN empty");
    // Refine g6_out via analytical Cauchy-Schwarz s-Lipschitz MVT from bracketing GL2+Jet<4> point nodes:
    double ds_l = std::max(0.0, sub_up(s_q.h, pnodes[kl].s_iv.l));
    double ds_r = std::max(0.0, sub_up(pnodes[ul + 1].s_iv.h, s_q.l));
    for (int m = 0; m < 6; ++m) {
      double rad_l = mul_up(lip_s[size_t(m)], ds_l);
      double rad_r = mul_up(lip_s[size_t(m)], ds_r);
      double lo = std::max({g6_out[size_t(m)].l, sub_dn(pnodes[kl].g6_iv[size_t(m)].l, rad_l), sub_dn(pnodes[ul + 1].g6_iv[size_t(m)].l, rad_r)});
      double hi = std::min({g6_out[size_t(m)].h, add_up(pnodes[kl].g6_iv[size_t(m)].h, rad_l), add_up(pnodes[ul + 1].g6_iv[size_t(m)].h, rad_r)});
      if (lo <= hi) g6_out[size_t(m)] = I(lo, hi);
    }
  };

  I base_const = (I(2.0) * sq(rw.beta)) / rw.e1 - sq(rw.nu5) * rw.p2;

  // 1. Certify 1D Gaussian benchmark Lambda_{5,gauss}(sig_star) matching G80LC C_gauss_iv:
  if (rw.spec.sig_star_4096 == 0) {
    out_lam_gauss_iv = base_const + pnodes[0].psi_iv;
  } else {
    const int NWG = 32768;
    const double HWG = 8.0 / double(NWG);
    I acc_psi(0.0);
    double prev_e_lo = 1.0, prev_e_hi = 1.0;
    for (int i = 0; i < NWG; ++i) {
      double b = (i + 1) * HWG;
      I eb = expneg(sq(I(b)));
      I mass(std::max(0.0, sub_dn(prev_e_lo, eb.h)), std::max(0.0, sub_up(prev_e_hi, eb.l)));
      prev_e_lo = eb.l; prev_e_hi = eb.h;
      I rwb(i * HWG, b);
      acc_psi = acc_psi + mass * lookup_psi5_convex(rw.sig_g * rwb);
    }
    I tail_psi = I(400.0) * expneg(I(64.0));
    out_lam_gauss_iv = base_const + (acc_psi + I(0.0, tail_psi.h)) - rw.k_q * sq(rw.sig_g);
  }

  // 2. Certify all 4 Stage-0 scales mult in {1/2, 9/10, 1, 11/10} * sig_j:
  const std::array<std::pair<int, int>, 4> MULTS = {{{1, 2}, {9, 10}, {1, 1}, {11, 10}}};
  const int NRY_PSI = 65536; // sub-ppm 1D radial grid for Psi_5(sig * |e_{2,1}(r_y)|)
  const double HRY_PSI = 5.5 / double(NRY_PSI);
  const int NRY = 32768;     // fine 1D grid for G_m, A*N6, and fiber-averaged mu_{5,m}^{junta} expectations
  const double HRY = 5.5 / double(NRY);
  I e3025 = expneg(I(30.25));
  I sym_tail_j(-(I(1e6) * e3025).h, (I(1e6) * e3025).h);
  const I an0_base0(rslabs[0].AN0_iv[0].mid());
  const I an0_base5(rslabs[0].AN0_iv[5].mid());
  const I an1_base1(rslabs[0].AN1_iv[1].mid());

  const I r_pk = sqrti(rat_i(2, 3));
  const I f_pk = rat_i(4, 3) * sqrti(rat_i(1, 3));
  const I r_rt = rw.sqrt2;
  auto eval_brad_abs = [&](double a, double b) -> I {
    // Exact piecewise-monotone enclosure of |r*(r^2 - 2)/sqrt(2)| on [a, b] (zeros/extrema at sqrt(2/3) and sqrt(2)):
    auto f_pt = [&](double x) -> I {
      I xi(x), t = sq(xi);
      return abs_iv((xi * (t - I(2.0))) * rw.inv_sqrt2);
    };
    I fa = f_pt(a), fb = f_pt(b);
    double lo = std::min(fa.l, fb.l), hi = std::max(fa.h, fb.h);
    if (a <= r_pk.h && b >= r_pk.l) {
      if (f_pk.h > hi) hi = f_pk.h;
    }
    if (a <= r_rt.h && b >= r_rt.l) lo = 0.0;
    return I(lo, hi);
  };

  for (size_t im = 0; im < 4; ++im) {
    I mult_iv = rat_i(MULTS[im].first, MULTS[im].second);
    I sig = rw.sig_j * mult_iv;

    I acc_psi(0.0);
    {
      double prev_e_lo = 1.0, prev_e_hi = 1.0;
      for (int i = 0; i < NRY_PSI; ++i) {
        double a = i * HRY_PSI, b = (i + 1) * HRY_PSI;
        I eb = expneg(sq(I(b)));
        I mass(std::max(0.0, sub_dn(prev_e_lo, eb.h)), std::max(0.0, sub_up(prev_e_hi, eb.l)));
        prev_e_lo = eb.l; prev_e_hi = eb.h;
        I s_arg = sig * eval_brad_abs(a, b);
        acc_psi = acc_psi + mass * lookup_psi5_convex(s_arg);
      }
    }

    I g_d0(0.0), g_d1(0.0), q_d0(0.0), q_d1(0.0), q_d01(0.0);
    std::array<I, 6> b_vec{}, a0_vec{}, a1_vec{};
    std::array<double, 6> mu5_m_lo{};
    const I base0[6] = {an0_base0, I(0.0), I(0.0), I(0.0), I(0.0), an0_base5};
    const I base1[6] = {I(0.0), an1_base1, I(0.0), I(0.0), I(0.0), I(0.0)};
    for (int i = 0; i < NRY; ++i) {
      double a = i * HRY, b = (i + 1) * HRY;
      I ryb(a, b), Ty = sq(ryb);
      I mass = expneg(sq(I(a))) - expneg(sq(I(b)));
      mass.l = std::max(0.0, mass.l);
      I s_arg = sig * eval_brad_abs(a, b);

      std::array<I, 6> g6_v, an0_v, an1_v;
      double mu5_sl = mu5_eff_lo;
      lookup_G_AN(s_arg, g6_v, an0_v, an1_v, mu5_sl);

      I eb0 = I(0.5) * (sq(Ty) - I(4.0) * Ty + I(2.0));
      I eb1 = (Ty * (Ty - I(3.0))) * rw.inv_sqrt6;
      I eb2 = Ty - I(1.0);
      I eb3 = Ty * rw.inv_sqrt2;
      I d0_sq = sq(eb2), d1_sq = sq(eb3);

      // Exact Laguerre orthogonality on Exp(1): E[eb0] = E[eb2] = E[eb0*eb2] = E[eb1*eb3] = 0 (r_y >= 5.5 tail absorbed in sym_tail_j):
      g_d0  = g_d0  + mass * ((g6_v[0] - G0_odd[0]) * eb2);
      g_d1  = g_d1  + mass * (g6_v[1] * eb3);
      q_d0  = q_d0  + mass * (an0_v[0] * d0_sq);
      q_d1  = q_d1  + mass * (an1_v[1] * d1_sq);
      q_d01 = q_d01 + mass * (an0_v[1] * (eb2 * eb3));

      I ebs[6] = {eb0, eb1, eb2, eb3, eb3, I(1.0)};
      for (int m = 0; m < 6; ++m) {
        I gv = (m == 0 || m == 2) ? (g6_v[size_t(m)] - G0_odd[size_t(m)]) : g6_v[size_t(m)];
        b_vec[size_t(m)]  = b_vec[size_t(m)]  + mass * (gv * ebs[m]);
        a0_vec[size_t(m)] = a0_vec[size_t(m)] + mass * (I(2.0) * (an0_v[size_t(m)] - base0[m]) * (ebs[m] * eb2));
        a1_vec[size_t(m)] = a1_vec[size_t(m)] + mass * (I(2.0) * (an1_v[size_t(m)] - base1[m]) * (ebs[m] * eb3));
        double eb_sq_lo = sq(ebs[m]).l;
        if (eb_sq_lo > 0.0 && mass.l > 0.0 && mu5_sl > 0.0)
          mu5_m_lo[size_t(m)] = add_dn(mu5_m_lo[size_t(m)], mul_dn(mass.l, mul_dn(mu5_sl, eb_sq_lo)));
      }
    }

    I lam_j = base_const + (acc_psi + sym_tail_j) - rw.k_q * sq(sig);
    g_d0 = g_d0 + sym_tail_j; g_d1 = g_d1 + sym_tail_j;
    q_d0 = rw.p1 + q_d0 + I(0.0, sym_tail_j.h);
    q_d1 = rw.p1 + q_d1 + I(0.0, sym_tail_j.h);
    q_d01 = q_d01 + sym_tail_j;
    for (int m = 0; m < 6; ++m) {
      b_vec[size_t(m)]  = b_vec[size_t(m)]  + sym_tail_j;
      a0_vec[size_t(m)] = a0_vec[size_t(m)] + sym_tail_j;
      a1_vec[size_t(m)] = a1_vec[size_t(m)] + sym_tail_j;
      mu5_m_lo[size_t(m)] = std::max(mu5_eff_lo, mu5_m_lo[size_t(m)]);
    }
    b_vec[5] = b_vec[5] - I(2.0) * rw.p2 * rw.nu5;

    // Pick rationalized defender weights (xi1_6 / 10^6, xi2_6 / 10^6) by 2x2 midpoint linear system, then evaluate 100% outward!
    double Q11 = q_d0.mid(), Q22 = q_d1.mid(), Q12 = q_d01.mid();
    double L1 = g_d0.mid(), L2 = g_d1.mid();
    for (int m = 0; m < 5; ++m) {
      double inv4mu = 1.0 / (4.0 * mu5_m_lo[size_t(m)]);
      double bm = b_vec[size_t(m)].mid(), a0m = a0_vec[size_t(m)].mid(), a1m = a1_vec[size_t(m)].mid();
      Q11 += a0m * a0m * inv4mu;
      Q22 += a1m * a1m * inv4mu;
      Q12 += a0m * a1m * inv4mu;
      L1  += 2.0 * bm * a0m * inv4mu;
      L2  += 2.0 * bm * a1m * inv4mu;
    }
    double detQ = 4.0 * (Q11 * Q22 - Q12 * Q12);
    require(detQ > 1e-6, "2x2 defender Hessian detQ <= 0");
    double xi1_star = (-2.0 * Q22 * L1 + 2.0 * Q12 * L2) / detQ;
    double xi2_star = ( 2.0 * Q12 * L1 - 2.0 * Q11 * L2) / detQ;
    int64_t xi1_6 = ifloor_i64(xi1_star * 1000000.0 + 0.5);
    int64_t xi2_6 = ifloor_i64(xi2_star * 1000000.0 + 0.5);
    I xi1 = rat_i(xi1_6, 1000000), xi2 = rat_i(xi2_6, 1000000);

    I D0 = g_d0 * xi1 + g_d1 * xi2 + q_d0 * sq(xi1) + q_d1 * sq(xi2) + (I(2.0) * q_d01) * (xi1 * xi2);
    I c_eff[6];
    for (int m = 0; m < 6; ++m)
      c_eff[m] = b_vec[size_t(m)] + a0_vec[size_t(m)] * xi1 + a1_vec[size_t(m)] * xi2;
    I quad_14(0.0);
    for (int m = 0; m < 5; ++m) quad_14 = quad_14 + sq(c_eff[m]) * inv_pos(I(4.0) * I(mu5_m_lo[size_t(m)]));
    I gain14 = D0 + quad_14;
    I gain15 = gain14 + sq(c_eff[5]) * inv_pos(I(4.0) * I(mu5_m_lo[5]));

    I denom14 = I(out_lam_gauss_iv.l) - I(lam_j.h);
    require(denom14.l > 0.0, std::string("Junta denom14 <= 0 on ") + rw.spec.tag);
    double sh14_hi = (gain14.h <= 0.0) ? div_up(gain14.h, (out_lam_gauss_iv - lam_j).h)
                                       : div_up(gain14.h, denom14.l);
    require(sh14_hi < 1.0, std::string("Theorem 4 14-rem Gaussian share >= 1.0 on ") + rw.spec.tag);
    if (rw.spec.t_num >= 8300 && rw.spec.t_num <= 8700)
      require(sh14_hi < 0.35, std::string("Theorem 4 14-rem Gaussian share >= 0.35 on ") + rw.spec.tag);

    out_pts[im] = {MULTS[im].first, MULTS[im].second, xi1_6, xi2_6, lam_j, gain14.h, gain15.h, sh14_hi};
  }
}

// ============================================================================
// 9. Theorem 5(v): R^3-Lifted eps-Regularized Shifted-Core Slice Certifier
//    Directly Across the Rank-Zero Visible-Root Locus (|rho_B| ~ B_{crit,j})
// ============================================================================
struct ShiftedSlicePoint {
  const char* row_tag;
  int64_t A_n, A_d;
  int64_t s_n, s_d;
  int64_t rAx_n, rAx_d, rAy_n, rAy_d;
  int64_t rBx_n, rBx_d, rBy_n, rBy_d;
  int64_t eps_n, eps_d, rcut_n, rcut_d;
  double mu5_eps_lo;
  double min_lam18_hi;
  double delta_ab_hi;
};

inline I q2_cell_intersect(const I& vol, const I& w_r2, const I& w_w2,
                           const I& fm, const Jet<2>& jr, const Jet<2>& jw) {
  I q2 = vol * fm + w_r2 * jr.c[2] + w_w2 * jw.c[2];
  I q0 = vol * jw.c[0];
  double lo = std::max(q2.l, q0.l), hi = std::min(q2.h, q0.h);
  return (lo <= hi) ? I(lo, hi) : q0;
}

inline ShiftedSlicePoint certify_shifted_slice_point(
    const RowCtx& rw, const LadderBank& bank, const std::vector<double>& tau_edges,
    int ia,
    int64_t s_n, int64_t s_d,
    int64_t rAx_n, int64_t rAx_d, int64_t rAy_n, int64_t rAy_d,
    int64_t rBx_n, int64_t rBx_d, int64_t rBy_n, int64_t rBy_d,
    int64_t eps_n, int64_t eps_d, int64_t rcut_n, int64_t rcut_d) {
  require(ia >= 0 && ia < N_COUP_A, "shifted slice ia range");
  const auto [A_n, A_d] = COUP_A_LEVELS[size_t(ia)];
  const I A_sh = bank.A_vals[size_t(ia)];
  const I a_coup = bank.a_coup_vals[size_t(ia)];
  I s_v = rat_i(s_n, s_d);
  I rAx = rat_i(rAx_n, rAx_d), rAy = rat_i(rAy_n, rAy_d);
  I rBx = rat_i(rBx_n, rBx_d), rBy = rat_i(rBy_n, rBy_d);
  I eps = rat_i(eps_n, eps_d), eps2 = sq(eps);
  I rcut = rat_i(rcut_n, rcut_d), rcut2 = sq(rcut);
  I rho_norm2 = sq(rAx) + sq(rAy) + sq(rBx) + sq(rBy);
  require(rho_norm2.l > 0.0 && eps.l > 0.0 && rcut.l > eps.h, "shifted slice rho, rcut > eps > 0");

  // Integrate over ALL 4 quadrants (c_sgn in {+1, -1}, s_sgn in {+1, -1}) on r in [0, 7.5], w = tan(phi/2) in [0, 1]
  // via 2nd-order Jet<2> midpoint-Taylor quadrature intersected with box bounds + adaptive near-root subdivision + r >= 7.5 tail!
  const int NR_IN = 160, NR_OUT = 56, NR = NR_IN + NR_OUT, NW = 80;
  std::array<double, NR + 1> r_edges{};
  r_edges[0] = 0.0;
  for (int i = 1; i < NR_IN; ++i) r_edges[size_t(i)] = std::min(2.5, (2.5 * double(i)) / double(NR_IN));
  r_edges[size_t(NR_IN)] = 2.5;
  for (int i = 1; i < NR_OUT; ++i) r_edges[size_t(NR_IN + i)] = std::min(7.5, 2.5 + (5.0 * double(i)) / double(NR_OUT));
  r_edges[size_t(NR)] = 7.5;
  for (int i = 0; i < NR; ++i) require(r_edges[size_t(i)] < r_edges[size_t(i + 1)], "r_edges monotone in shifted slice");

  std::array<double, NW + 1> w_edges_sh{};
  w_edges_sh[0] = 0.0;
  for (int j = 1; j < NW; ++j) w_edges_sh[size_t(j)] = std::min(1.0, double(j) / double(NW));
  w_edges_sh[size_t(NW)] = 1.0;
  for (int j = 0; j < NW; ++j) require(w_edges_sh[size_t(j)] < w_edges_sh[size_t(j + 1)], "w_edges_sh monotone");

  const I one_over_pi = inv_pos(rw.pi_v);
  const I one_third = rat_i(1, 3);

  struct WCellJ2 {
    double w0, w1;
    I hw;
    Jet<0> cp_m, sv_m, jw_m;
    Jet<2> cp_j2, sv_j2, jw_j2;
  };
  auto make_wc = [&](double w0, double w1) -> WCellJ2 {
    I hw = I(0.5) * (I(w1) - I(w0));
    I wm = I(0.5) * (I(w0) + I(w1)), wm2 = sq(wm), invm = inv_pos(I(1.0) + wm2);
    I cp_m = (I(1.0) - wm2) * invm; cp_m.l = std::max(0.0, cp_m.l); cp_m.h = std::min(1.0, cp_m.h);
    I sv_m = I(2.0) * wm * invm;    sv_m.l = std::max(0.0, sv_m.l); sv_m.h = std::min(1.0, sv_m.h);
    I jw_m = (I(2.0) * invm) * one_over_pi;

    Jet<2> wj = Jet<2>::var(I(w0, w1)), w2 = sq_j<2>(wj);
    Jet<2> inv1 = inv_j<2>(Jet<2>(I(1.0)) + w2);
    Jet<2> cp_j2 = (Jet<2>(I(1.0)) - w2) * inv1;
    cp_j2.c[0].l = std::max(0.0, cp_j2.c[0].l); cp_j2.c[0].h = std::min(1.0, cp_j2.c[0].h);
    Jet<2> sv_j2 = (I(2.0) * wj) * inv1;
    sv_j2.c[0].l = std::max(0.0, sv_j2.c[0].l); sv_j2.c[0].h = std::min(1.0, sv_j2.c[0].h);
    Jet<2> jw_j2 = (I(2.0) * one_over_pi) * inv1;
    return {w0, w1, hw, Jet<0>(cp_m), Jet<0>(sv_m), Jet<0>(jw_m), cp_j2, sv_j2, jw_j2};
  };
  std::vector<WCellJ2> wcs(NW);
  for (int j = 0; j < NW; ++j) wcs[size_t(j)] = make_wc(w_edges_sh[size_t(j)], w_edges_sh[size_t(j + 1)]);

  // Bins 0..95: R^2 eighth-octave Bernstein/Triangle/SOS bins (cells with |Y_sh|_lo >= rcut > 0, eps_loc(z) = 0);
  // Bins 96..103: R^3 near-root sub-bins (cells with |Y_sh|_lo < rcut, eps_loc(z) = eps > 0);
  // Bin 104: r >= 7.5 analytical tail bin (eps_loc(z) = eps > 0).
  static constexpr int NB_SH = 105;
  std::vector<std::array<std::array<I, 18>, 18>> Ub(NB_SH), Vb(NB_SH);
  for (int b = 0; b < NB_SH; ++b)
    for (int i = 0; i < 18; ++i) for (int j = 0; j < 18; ++j) Ub[b][i][j] = Vb[b][i][j] = I(0.0);
  std::array<double, NB_SH> EA_b_hi{}, E2_b_hi{}, ratio_b_hi{};
  std::array<bool, NB_SH> act_b{};
  EA_b_hi.fill(0.0); E2_b_hi.fill(0.0); ratio_b_hi.fill(0.0); act_b.fill(false);

  std::array<std::array<I, 12>, 12> N12{};
  I mass_tot(0.0), reg_bias(0.0);

  auto eval_ker_D = [&](const auto& r_v, const auto& cp_v, const auto& sv_v, const auto& jw_v,
                        double c_sgn, double s_sgn, bool use_r3,
                        auto& dens, auto& rb, bool& rb_ok, auto& d_mu, auto& w_mu, auto& ep_mu2,
                        auto& em_re, auto& em_im, auto& u18, auto& v18, auto& p_re, auto& p_im) {
    using J = std::decay_t<decltype(r_v)>;
    J zx = r_v * (I(c_sgn) * cp_v), zy = r_v * (I(s_sgn) * sv_v);
    J T = sq_j(r_v); c0_mut(T).l = std::max(0.0, c0_ref(T).l);
    J eT = expneg_j(T);
    dens = (r_v * eT) * jw_v;
    J gT = J(rw.c0) + rw.c1 * T + rw.c2 * sq_j(T);
    J Tm1 = T - J(I(1.0)), Tm2 = T - J(I(2.0)), Tm3 = T - J(I(3.0));
    J e21_f = Tm2 * rw.inv_sqrt2;
    J p32_f = (sq_j(T) - I(6.0)*T + J(I(6.0))) * rw.inv_sqrt12;
    J k1_f = (J(I(1.0)) - rw.c11_k * e21_f) * rw.inv_norm_k1;
    J k2_f = (J(I(1.0)) - rw.c20_k * e21_f) * rw.inv_norm_k2;
    J k3_f = (e21_f - J(rw.c0_xi) - rw.c32_k * p32_f) * rw.inv_norm_k3;

    J z2_re = sq_j(zx) - sq_j(zy), z2_im = I(2.0) * (zx * zy);
    J z3_re = zx * z2_re - zy * z2_im, z3_im = zx * z2_im + zy * z2_re;
    J e20_re = z2_re * rw.inv_sqrt2, e20_im = z2_im * rw.inv_sqrt2;

    J d_re = (Tm1 + J(rw.sigA1)) * rAx + (e20_re * rBx + e20_im * rBy) + J(rw.sigB1 * rBx);
    J d_im = (Tm1 + J(rw.sigA1)) * rAy + (e20_im * rBx - e20_re * rBy) + J(rw.sigB1 * rBy);
    J Y_re = zx * gT + s_v * (J(I(1.0)) - rw.bA * Tm1 - rw.bB * e20_re) + d_re;
    J Y_im = zy * gT - s_v * (rw.bB * e20_im) + d_im;
    J Y_n2 = sq_j(Y_re) + sq_j(Y_im); c0_mut(Y_n2).l = std::max(0.0, c0_ref(Y_n2).l);

    J mu_e = use_r3 ? sqrt_j(Y_n2 + J(eps2)) : sqrt_j(Y_n2);
    J inv_mu = inv_j(mu_e);
    d_mu = dens * mu_e;
    w_mu = dens * inv_mu;

    if (!use_r3) {
      rb_ok = true;
      rb = J(I(0.0));
      ep_mu2 = J(I(0.0));
    } else {
      if (c0_ref(Y_n2).l > 0.0) {
        rb_ok = true;
        J absY = sqrt_j(Y_n2);
        rb = dens * ((I(2.0) * eps2) * inv_j(mu_e + absY));
      } else {
        rb_ok = false;
        I absY0 = sqrti(c0_ref(Y_n2));
        c0_mut(rb) = c0_ref(dens) * ((I(2.0) * eps2) * inv_pos(c0_ref(mu_e) + absY0));
      }
      J ep_m = eps * inv_mu;
      c0_mut(ep_m).l = std::max(0.0, c0_ref(ep_m).l); c0_mut(ep_m).h = std::min(1.0, c0_ref(ep_m).h);
      ep_mu2 = sq_j(ep_m);
    }

    J ph_re = Y_re * inv_mu; c0_mut(ph_re).l = std::max(-1.0, c0_ref(ph_re).l); c0_mut(ph_re).h = std::min(1.0, c0_ref(ph_re).h);
    J ph_im = Y_im * inv_mu; c0_mut(ph_im).l = std::max(-1.0, c0_ref(ph_im).l); c0_mut(ph_im).h = std::min(1.0, c0_ref(ph_im).h);

    em_re[0] = zx;                   em_im[0] = zy;
    em_re[1] = zx;                   em_im[1] = -zy;
    em_re[2] = zx * e21_f;           em_im[2] = zy * e21_f;
    em_re[3] = zx * e21_f;           em_im[3] = -(zy * e21_f);
    em_re[4] = z3_re * rw.inv_sqrt6; em_im[4] = z3_im * rw.inv_sqrt6;
    em_re[5] = zx * p32_f;           em_im[5] = zy * p32_f;

    J E9_re[9] = {zx*k1_f, zx*k2_f, zx*k3_f, J(rw.inv_sqrt_p2), e20_re*rw.inv_sqrt_p2,
                  Tm1*rw.inv_sqrt_p2, (z2_re*Tm3)*(rw.inv_sqrt6*rw.inv_sqrt_p2), e20_re*rw.inv_sqrt_p2,
                  (I(0.5)*rw.inv_sqrt_p2)*(sq_j(T) - I(4.0)*T + J(I(2.0)))};
    J E9_im[9] = {zy*k1_f, -(zy*k2_f), zy*k3_f, J(I(0.0)), e20_im*rw.inv_sqrt_p2,
                  J(I(0.0)), (z2_im*Tm3)*(rw.inv_sqrt6*rw.inv_sqrt_p2), -(e20_im*rw.inv_sqrt_p2), J(I(0.0))};
    for (int k = 0; k < 9; ++k) {
      p_re[2*k] = E9_re[k];      p_im[2*k] = E9_im[k];
      p_re[2*k+1] = -E9_im[k];   p_im[2*k+1] = E9_re[k];
      for (int d = 0; d < 2; ++d) {
        int idx = 2*k + d;
        u18[idx] = ph_re * p_re[idx] + ph_im * p_im[idx];
        v18[idx] = ph_re * p_im[idx] - ph_im * p_re[idx];
      }
    }
  };

  struct SJob { double r0, r1, w0, w1, cs, ss; int depth, pre_jw; };
  std::vector<SJob> cstack;

  for (int ir = 0; ir < NR; ++ir) {
    for (int jw = 0; jw < NW; ++jw) {
      for (double c_sgn : {+1.0, -1.0}) {
        for (double s_sgn : {+1.0, -1.0}) {
          cstack.push_back({r_edges[size_t(ir)], r_edges[size_t(ir+1)], w_edges_sh[size_t(jw)], w_edges_sh[size_t(jw+1)], c_sgn, s_sgn, 0, jw});
          while (!cstack.empty()) {
            SJob jb = cstack.back(); cstack.pop_back();
            WCellJ2 wc_loc;
            const WCellJ2& wc = (jb.pre_jw >= 0) ? wcs[size_t(jb.pre_jw)] : (wc_loc = make_wc(jb.w0, jb.w1));
            I rbox(jb.r0, jb.r1), T_b = sq(rbox);
            I zx_b = rbox * (I(jb.cs) * wc.cp_j2.c[0]), zy_b = rbox * (I(jb.ss) * wc.sv_j2.c[0]);
            I gT_b = rw.g_eval(T_b), Tm1_b = T_b - I(1.0);
            I e20r_b = (sq(zx_b) - sq(zy_b)) * rw.inv_sqrt2, e20i_b = (I(2.0)*(zx_b*zy_b)) * rw.inv_sqrt2;
            I dr_b = (Tm1_b + rw.sigA1)*rAx + (e20r_b*rBx + e20i_b*rBy) + rw.sigB1*rBx;
            I di_b = (Tm1_b + rw.sigA1)*rAy + (e20i_b*rBx - e20r_b*rBy) + rw.sigB1*rBy;
            I Yr_b = zx_b*gT_b + s_v*(I(1.0) - rw.bA*Tm1_b - rw.bB*e20r_b) + dr_b;
            I Yi_b = zy_b*gT_b - s_v*(rw.bB*e20i_b) + di_b;
            I Yn2_b = sq(Yr_b) + sq(Yi_b); Yn2_b.l = std::max(0.0, Yn2_b.l);

            bool straddles_cut = (Yn2_b.l < rcut2.h && Yn2_b.h > mul_dn(0.85, rcut2.l));
            bool very_near_root = (Yn2_b.l < mul_up(4.0, eps2.h));
            if ((jb.depth < 2 && straddles_cut) || (jb.depth < 3 && very_near_root)) {
              double rm_c = std::min(jb.r1, std::max(jb.r0, 0.5*(jb.r0+jb.r1)));
              double wm_c = std::min(jb.w1, std::max(jb.w0, 0.5*(jb.w0+jb.w1)));
              cstack.push_back({rm_c, jb.r1, wm_c, jb.w1, jb.cs, jb.ss, jb.depth+1, -1});
              cstack.push_back({rm_c, jb.r1, jb.w0, wm_c, jb.cs, jb.ss, jb.depth+1, -1});
              cstack.push_back({jb.r0, rm_c, wm_c, jb.w1, jb.cs, jb.ss, jb.depth+1, -1});
              cstack.push_back({jb.r0, rm_c, jb.w0, wm_c, jb.cs, jb.ss, jb.depth+1, -1});
              continue;
            }

            bool use_r3 = (Yn2_b.l < rcut2.h);
            I absY_b = sqrti(Yn2_b);

            I e21f = (T_b - I(2.0)) * rw.inv_sqrt2;
            I p32f = (sq(T_b) - I(6.0)*T_b + I(6.0)) * rw.inv_sqrt12;
            I n2_k1 = T_b * sq((I(1.0) - rw.c11_k * e21f) * rw.inv_norm_k1);
            I n2_k3 = T_b * sq((e21f - rw.c0_xi - rw.c32_k * p32f) * rw.inv_norm_k3);
            I n2_e6 = rw.eta * (I(1.0) + sq(T_b) + sq(Tm1_b) + (sq(T_b)*sq(T_b - I(3.0)))/I(6.0)
                                + I(0.25)*sq(sq(T_b) - I(4.0)*T_b + I(2.0)));
            I nm9_b = sqrti(I(2.0) * n2_k1 + n2_k3 + n2_e6);

            int bid = 96;
            double r9_hi = std::numeric_limits<double>::infinity();
            if (!use_r3) {
              require(absY_b.l > 0.0, "R^2 cell must have absY_b.l > 0");
              r9_hi = (nm9_b / absY_b).h;
              bid = std::min(95, eighth_octave_bin(r9_hi));
            } else {
              int sub = int(8.0 * absY_b.h / rcut.h);
              bid = 96 + std::max(0, std::min(7, sub));
            }

            I hr = I(0.5) * (I(jb.r1) - I(jb.r0)), rm = I(0.5) * (I(jb.r0) + I(jb.r1));
            I vol = I(4.0) * (hr * wc.hw);
            I w_r2 = vol * (one_third * sq(hr));
            I w_w2 = vol * (one_third * sq(wc.hw));

            Jet<0> dm0, rbm0, dmu0, wmu0, epm0;
            std::array<Jet<0>, 6> emr0, emi0;
            std::array<Jet<0>, 18> u0, v0, pr0, pi0;
            bool rb_ok0 = false;

            Jet<2> dmr, rbmr, dmur, wmur, epmr;
            std::array<Jet<2>, 6> emrr, emir;
            std::array<Jet<2>, 18> ur, vr, prr, pir;
            bool rb_okr = false;

            Jet<2> dmw, rbmw, dmuw, wmuw, epmw;
            std::array<Jet<2>, 6> emrw, emiw;
            std::array<Jet<2>, 18> uw, vw, prw, piw;
            bool rb_okw = false;

            eval_ker_D(Jet<0>(rm), wc.cp_m, wc.sv_m, wc.jw_m, jb.cs, jb.ss, use_r3,
                       dm0, rbm0, rb_ok0, dmu0, wmu0, epm0, emr0, emi0, u0, v0, pr0, pi0);
            eval_ker_D(Jet<2>::var(rbox), Jet<2>(wc.cp_m.c[0]), Jet<2>(wc.sv_m.c[0]), Jet<2>(wc.jw_m.c[0]), jb.cs, jb.ss, use_r3,
                       dmr, rbmr, rb_okr, dmur, wmur, epmr, emrr, emir, ur, vr, prr, pir);
            eval_ker_D(Jet<2>(rbox), wc.cp_j2, wc.sv_j2, wc.jw_j2, jb.cs, jb.ss, use_r3,
                       dmw, rbmw, rb_okw, dmuw, wmuw, epmw, emrw, emiw, uw, vw, prw, piw);

            I wt_cell = q2_cell_intersect(vol, w_r2, w_w2, dm0.c[0], dmr, dmw);
            mass_tot = mass_tot + wt_cell;
            if (use_r3) {
              if (rb_ok0 && rb_okr && rb_okw) {
                reg_bias = reg_bias + q2_cell_intersect(vol, w_r2, w_w2, rbm0.c[0], rbmr, rbmw);
              } else {
                reg_bias = reg_bias + vol * rbmw.c[0];
              }
            }

            act_b[size_t(bid)] = true;
            EA_b_hi[size_t(bid)] = add_up(EA_b_hi[size_t(bid)], q2_cell_intersect(vol, w_r2, w_w2, dmu0.c[0], dmur, dmuw).h);
            E2_b_hi[size_t(bid)] = add_up(E2_b_hi[size_t(bid)], (wt_cell * (I(2.0) * nm9_b)).h);
            if (!use_r3 && r9_hi > ratio_b_hi[size_t(bid)]) ratio_b_hi[size_t(bid)] = r9_hi;

            for (int a = 0; a < 6; ++a) {
              for (int b = a; b < 6; ++b) {
                I h0 = wmu0.c[0] * (emr0[a].c[0]*emr0[b].c[0] + emi0[a].c[0]*emi0[b].c[0]);
                Jet<2> hr_j = wmur * (emrr[a]*emrr[b] + emir[a]*emir[b]);
                Jet<2> hw_j = wmuw * (emrw[a]*emrw[b] + emiw[a]*emiw[b]);
                I h_re = q2_cell_intersect(vol, w_r2, w_w2, h0, hr_j, hw_j);
                N12[a][b]         = N12[a][b]         + h_re;
                N12[a + 6][b + 6] = N12[a + 6][b + 6] + h_re;
                if (a != b) {
                  I hi0 = wmu0.c[0] * (emi0[a].c[0]*emr0[b].c[0] - emr0[a].c[0]*emi0[b].c[0]);
                  Jet<2> hir_j = wmur * (emir[a]*emrr[b] - emrr[a]*emir[b]);
                  Jet<2> hiw_j = wmuw * (emiw[a]*emrw[b] - emrw[a]*emiw[b]);
                  I h_im = q2_cell_intersect(vol, w_r2, w_w2, hi0, hir_j, hiw_j);
                  N12[a][b + 6] = N12[a][b + 6] - h_im;
                  N12[b][a + 6] = N12[b][a + 6] + h_im;
                }
              }
            }

            auto& U_bin = Ub[size_t(bid)];
            auto& V_bin = Vb[size_t(bid)];
            for (int i = 0; i < 18; ++i) {
              for (int j = i; j < 18; ++j) {
                I um = wmu0.c[0] * ((i == j) ? sq(u0[i].c[0]) : (u0[i].c[0] * u0[j].c[0]));
                Jet<2> ur_j = wmur * ((i == j) ? sq_j<2>(ur[i]) : (ur[i] * ur[j]));
                Jet<2> uw_j = wmuw * ((i == j) ? sq_j<2>(uw[i]) : (uw[i] * uw[j]));
                U_bin[i][j] = U_bin[i][j] + q2_cell_intersect(vol, w_r2, w_w2, um, ur_j, uw_j);

                I vm = use_r3
                    ? (wmu0.c[0] * (((i == j) ? sq(v0[i].c[0]) : (v0[i].c[0] * v0[j].c[0])) + epm0.c[0] * (pr0[i].c[0]*pr0[j].c[0] + pi0[i].c[0]*pi0[j].c[0])))
                    : (wmu0.c[0] * ((i == j) ? sq(v0[i].c[0]) : (v0[i].c[0] * v0[j].c[0])));
                Jet<2> vr_j = use_r3
                    ? (wmur * (((i == j) ? sq_j<2>(vr[i]) : (vr[i] * vr[j])) + epmr * (prr[i]*prr[j] + pir[i]*pir[j])))
                    : (wmur * ((i == j) ? sq_j<2>(vr[i]) : (vr[i] * vr[j])));
                Jet<2> vw_j = use_r3
                    ? (wmuw * (((i == j) ? sq_j<2>(vw[i]) : (vw[i] * vw[j])) + epmw * (prw[i]*prw[j] + piw[i]*piw[j])))
                    : (wmuw * ((i == j) ? sq_j<2>(vw[i]) : (vw[i] * vw[j])));
                V_bin[i][j] = V_bin[i][j] + q2_cell_intersect(vol, w_r2, w_w2, vm, vr_j, vw_j);
              }
            }
          }
        }
      }
    }
  }

  // Verify 4-quadrant Gaussian mass encloses 1 - exp(-56.25) tightly (< 1e-4 width):
  I e56 = expneg(I(56.25));
  I target_mass = I(1.0) - e56;
  require(mass_tot.l <= target_mass.h && target_mass.l <= mass_tot.h && (mass_tot.h - mass_tot.l) < 1e-4,
          "mass_tot failed 4-quadrant Gaussian enclosure");

  // Analytical r >= 7.5 tail (T >= 56.25, e^{-56.25} < 3.8e-25; int_{56.25}^inf |E_odd,5|^2 e^{-T} dT < 5e7 e^{-56.25} < 2e8 e^{-56.25}):
  I tail_s = (I(2e8) * e56) / eps;
  I sym_ts(-tail_s.h, tail_s.h);
  reg_bias = reg_bias + I(0.0, tail_s.h);
  act_b[104] = true;
  EA_b_hi[104] = (I(2e8) * e56).h;
  E2_b_hi[104] = std::numeric_limits<double>::infinity();
  ratio_b_hi[104] = std::numeric_limits<double>::infinity();
  for (int i = 0; i < 18; ++i) for (int j = i; j < 18; ++j) {
    Ub[104][i][j] = Vb[104][i][j] = sym_ts;
  }

  for (int i = 0; i < 12; ++i) {
    for (int j = i; j < 12; ++j) {
      N12[i][j] = A_sh * (N12[i][j] + sym_ts);
      if (i < 6 && j < 6) N12[i][j] = N12[i][j] - bank.K_inv[i][j];
      if (i >= 6 && j >= 6) N12[i][j] = N12[i][j] - bank.K_inv[i - 6][j - 6];
      N12[j][i] = N12[i][j];
    }
  }
  double mu5_eps_lo = sub_dn(rw.p2.l, sym_interval_lam_max_hi<12>(N12));
  require(mu5_eps_lo > 1.0, std::string("Shifted slice mu5_eps_lo <= 1.0 on ") + rw.spec.tag);

  std::vector<int> act;
  std::array<std::array<I, 18>, 18> U18_tot{}, V18_tot{};
  for (int b = 0; b < NB_SH; ++b) {
    if (!act_b[size_t(b)]) continue;
    act.push_back(b);
    for (int i = 0; i < 18; ++i) {
      Ub[b][i][i].l = std::max(0.0, Ub[b][i][i].l);
      Vb[b][i][i].l = std::max(0.0, Vb[b][i][i].l);
      for (int j = i + 1; j < 18; ++j) {
        Ub[b][j][i] = Ub[b][i][j];
        Vb[b][j][i] = Vb[b][i][j];
      }
      for (int j = 0; j < 18; ++j) {
        U18_tot[i][j] = U18_tot[i][j] + Ub[b][i][j];
        V18_tot[i][j] = V18_tot[i][j] + Vb[b][i][j];
      }
    }
  }

  static constexpr int NG = 18;
  const std::array<std::pair<int64_t, int64_t>, NG> G_LIST = {{
    {1,1}, {19,20}, {9,10}, {17,20}, {4,5}, {3,4}, {7,10}, {13,20}, {3,5},
    {11,20}, {1,2}, {9,20}, {2,5}, {7,20}, {3,10}, {1,4}, {1,5}, {1,10}
  }};
  std::array<PreSos, NG> sos_g;
  for (int ig = 0; ig < NG; ++ig) {
    I g = rat_i(G_LIST[size_t(ig)].first, G_LIST[size_t(ig)].second);
    I C = (ig == 0) ? I(0.0) : ((A_sh * sq(I(1.0) - g)) / (g * (A_sh - g)));
    I alp = inv_pos(I(2.0) - inv_pos(A_sh) + C);
    sos_g[size_t(ig)] = {g, C, alp};
  }

  // 1. All-tau >= 4 closure via global Sharp Coupled SOS (valid simultaneously for ALL tau in [0, inf) and ALL X in C^6!):
  double min_lam18_hi = 1e9;
  double tail_ex_ge4 = 1e30;
  double EA_tot_hi = 0.0;
  for (int b : act) EA_tot_hi = add_up(EA_tot_hi, EA_b_hi[size_t(b)]);
  std::array<double, 18> v_seed{};
  for (int ig = 0; ig < NG; ++ig) {
    std::array<std::array<I, 18>, 18> M{};
    for (int i = 0; i < 18; ++i) for (int j = 0; j < 18; ++j)
      M[i][j] = sos_g[size_t(ig)].alp * U18_tot[i][j] + sos_g[size_t(ig)].gam * V18_tot[i][j];
    double lh = sym_interval_lam_max_hi<18>(M, (ig == 0 ? &v_seed : nullptr));
    min_lam18_hi = std::min(min_lam18_hi, lh);
    if (lh <= 1.0) {
      double ch = mul_up(sos_g[size_t(ig)].C.h, EA_tot_hi);
      double ex4 = std::max(0.0, sub_up(ch, mul_dn(16.0, sub_dn(1.0, lh))));
      if (ex4 < tail_ex_ge4) tail_ex_ge4 = ex4;
    }
  }
  require(min_lam18_hi <= 1.0 && is_finite_d(tail_ex_ge4),
          std::string("Shifted slice failed all-tau pure-SOS lam18 <= 1 on ") + rw.spec.tag);

  // 2. Hybrid R^2-Bernstein + R^3-SOS sweep across tau in [0, 4]:
  const auto& ladders = bank.coup_lads[size_t(ia)];
  double max_P_ex = tail_ex_ge4;
  for (size_t it = 0; it + 1 < tau_edges.size(); ++it) {
    double t0 = tau_edges[it], t1 = tau_edges[it + 1];
    double t0_sq_lo = mul_dn(t0, t0), t1_sq_hi = mul_up(t1, t1);
    double best_ex = 1e30;

    for (const auto& lad : ladders) {
      std::array<double, 18> vec1 = v_seed, vec2 = v_seed;
      double w1 = 1.0;
      for (int step = 0; step < 4; ++step) {
        std::array<std::array<I, 18>, 18> M{};
        double C_hi = 0.0;
        for (int b : act) {
          double uq = w1 * quad_form_mid<18>(Ub[b], vec1) + (1.0 - w1) * quad_form_mid<18>(Ub[b], vec2);
          double vq = w1 * quad_form_mid<18>(Vb[b], vec1) + (1.0 - w1) * quad_form_mid<18>(Vb[b], vec2);
          int b_type = 2, b_sos = 0;
          I alp_s = a_coup, bet_s = I(1.0);
          double best_sc = 1e30, tri_c_hi = 0.0;

          if (b < 96) {
            double U_bar_hi = mul_up(t1, ratio_b_hi[size_t(b)]);
            for (const auto& rg : lad.rungs) {
              if (U_bar_hi <= rg.u.l) { alp_s = rg.alp; bet_s = lad.bet; break; }
            }
            best_sc = alp_s.mid() * uq + bet_s.mid() * vq;
            b_type = 0;
            if (t0_sq_lo > 0.0 && is_finite_d(E2_b_hi[size_t(b)])) {
              tri_c_hi = div_up(E2_b_hi[size_t(b)], t0);
              if (tri_c_hi < best_sc) { best_sc = tri_c_hi; b_type = 1; }
            }
          }
          if (t0_sq_lo > 0.0 || b >= 96) {
            double inv_t0sq = (t0_sq_lo > 0.0) ? div_up(1.0, t0_sq_lo) : 1e6;
            for (int is = 0; is < NG; ++is) {
              double c_add = mul_up(mul_up(sos_g[size_t(is)].C.h, EA_b_hi[size_t(b)]), inv_t0sq);
              double sc3 = c_add + sos_g[size_t(is)].alp.mid() * uq + sos_g[size_t(is)].gam.mid() * vq;
              if (sc3 < best_sc) { best_sc = sc3; b_type = 2; b_sos = is; }
            }
          }

          if (b_type == 0) {
            for (int i = 0; i < 18; ++i) for (int j = i; j < 18; ++j)
              M[i][j] = M[i][j] + alp_s * Ub[b][i][j] + bet_s * Vb[b][i][j];
          } else if (b_type == 1) {
            I tc(0.0, tri_c_hi);
            for (int i = 0; i < 18; ++i) M[i][i] = M[i][i] + tc;
          } else {
            const auto& sp = sos_g[size_t(b_sos)];
            for (int i = 0; i < 18; ++i) for (int j = i; j < 18; ++j)
              M[i][j] = M[i][j] + sp.alp * Ub[b][i][j] + sp.gam * Vb[b][i][j];
            C_hi = add_up(C_hi, mul_up(sp.C.h, EA_b_hi[size_t(b)]));
          }
        }
        for (int i = 0; i < 18; ++i) {
          M[i][i].l = std::max(0.0, M[i][i].l);
          for (int j = i + 1; j < 18; ++j) M[j][i] = M[i][j];
        }
        std::array<double, 18> v_new{};
        double lm = sym_interval_lam_max_hi<18>(M, &v_new);
        vec2 = vec1; vec1 = v_new; w1 = 0.65;
        double ex = (lm >= 1.0) ? add_up(C_hi, mul_up(sub_up(lm, 1.0), t1_sq_hi))
                                : std::max(0.0, sub_up(C_hi, mul_dn(sub_dn(1.0, lm), t0_sq_lo)));
        if (ex < best_ex) best_ex = ex;
        if (best_ex == 0.0) break;
      }
      if (best_ex == 0.0) break;
    }
    if (best_ex > max_P_ex) max_P_ex = best_ex;
  }

  double total_ex_hi = add_up(reg_bias.h, max_P_ex);
  double delta_ab_hi = div_up(total_ex_hi, rho_norm2.l);
  return {rw.spec.tag, A_n, A_d, s_n, s_d, rAx_n, rAx_d, rAy_n, rAy_d, rBx_n, rBx_d, rBy_n, rBy_d,
          eps_n, eps_d, rcut_n, rcut_d, mu5_eps_lo, min_lam18_hi, delta_ab_hi};
}

// ============================================================================
// 10. Full Unified Row Certifier (Theorems 2, 3, 4, 5 across All 21 g80 Rows)
// ============================================================================
struct RowResult {
  RowSpec spec;
  I Z0, Z_ret;
  std::array<I, 6> G0_odd;
  double B_crit_lo;
  double s_tail_lo;
  double tail_2p_hi, tail_3_hi, tail_9_hi, tail_6_hi, tail_ab_t1_hi, tail_ab_t2_hi;
  double plain2_kappa_hi, plain2_emax_hi;
  double ret3_kappa_hi, ret3_emax_hi;
  double ret9_kappa_hi, ret9_emax_hi, ret9_s_zero_hi;

  // Theorem 2: ALL-15 with 4-pair gauge-invariant K_inv across ALL 21 rows!
  double all15_kappa_hi, all15_emax_hi, all15_s_zero_hi, all15_mu5_lo;

  // Theorem 3: Quartic-in-sigma odd-quintic radial Lipschitz bounds L_{m,j} = sup_{s>0} |G_m(s) - G_m(0)|/s^2!
  std::array<double, 6> L_odd_hi;
  double L_rem_sq_hi;

  // Theorem 4: Extremal chi = 42 1D Wick-junta all-dimension finite-amplitude ALL-15 closure (on closed rows >= 0.8300)!
  bool junta_certified = false;
  I lam_gauss_iv;
  std::array<JuntaPointResult, 4> junta_pts{};

  // Theorem 5: Nonzero (A, B) cross-coupling exteriors & linear-in-V_r zero-H5 coupling constant!
  double s_ext17_t1_hi, s_ext17_t2_hi;
  double K_ab_lin_t1_hi, K_ab_lin_t2_hi; // sup_{s>=0} lam_max(A_d(s) * M_AB(s)) on >= 0.8300

  int n_slabs, n_binned_slabs;
};

RowResult certify_row(const RowCtx& rw, const LadderBank& bank, const std::vector<double>& tau_edges) {
  RowResult res{};
  res.spec = rw.spec;
  certify_1d_baselines(rw, res.Z0, res.Z_ret, res.G0_odd, res.B_crit_lo);
  require(res.Z_ret.h < res.Z0.l, "Z_ret < Z0");
  if (rw.spec.t_num >= 8000) require(res.Z_ret.h < 1.0, std::string("Z_ret < 1 on ") + rw.spec.tag);

  // Theorem 3 origin neighborhood r_* in (0, 1/8]:
  certify_origin_L_odd(rw, res.L_odd_hi);

  // 1. Exact r_* >= 9.0 analytical Fubini tails (Ret-9, odd-6, and (A, B) Tilt 1 & Tilt 2):
  const I r_star(9.0), r1(5.0), T1(25.0);
  I s_max = rw.psi_map(r_star);
  I psit1 = rw.psit_map(r1);
  require((I(0.75) * s_max - psit1).l > 0.0, "psit(5) < 0.75 psi(9)");
  I M_in = rw.a0 * (s_max - psit1);
  I lb_out = I(std::min({(I(0.25)*s_max*rw.a0).l, (I(0.25)*r1*rw.g_eval(T1)).l, ((s_max*rw.a0)/sqrti(I(10.0))).l}));
  I ky = rw.g_eval(T1) * (I(1.0) - (I(8.0) * rw.gamB) / (I(3.0) * rw.a2));
  I kx = (-rat_i(5, 3)) * rw.c0 + rat_i(2, 15) * rw.c1 * T1 + rat_i(29, 15) * rw.c2 * sq(T1);
  require(M_in.l > 4.0 && lb_out.l > 2.0 && ky.l > 0.2 && kx.l > 0.2, "tail positivity");

  I inv_k1 = sq(rw.inv_norm_k1), inv_k3 = sq(rw.inv_norm_k3);
  I T1_2 = sq(T1), T1_3 = T1_2 * T1, T1_4 = sq(T1_2), T1_5 = T1_4 * T1;
  I P2p_25 = (I(2.0) * rw.e1) * T1;
  I P3_25  = (I(4.0)*inv_k1 + I(3.0)*sq(rw.c0_xi)*inv_k3)*T1
           + (I(2.0)*sq(rw.c11_k)*inv_k1 + I(1.5)*inv_k3)*T1_3
           + (I(0.25)*sq(rw.c32_k)*inv_k3)*T1_5;
  I P6e_25 = rw.eta * (I(1.0) + I(2.0)*T1_2 + rat_i(5, 12)*T1_4);
  I P9_25  = P3_25 + P6e_25;
  I P6_25  = rw.eta * (I(2.0)*T1 + rat_i(7, 6)*T1_3 + rat_i(1, 12)*T1_5);
  I L2_tr6 = I(6.0) * rw.eta;

  // Exact (A, B) inner L^2 traces & T=25 outer polynomial bounds for |d(z; rho)|^2 <= 2*(|T-1+sigA|^2 + (T/sqrt(2)+sigB)^2)*|rho|^2:
  // Actually sharper: sup_{||rho||=1} |d(z; rho)|^2 <= (T - 1 + sigA)^2 + (T/sqrt(2) + sigB)^2 (by Cauchy-Schwarz in C^2!),
  // which on T >= 25 is monotone increasing (T - 1 + sigA > 24 > 0), with L^2-trace E[(T-1+sigA)^2 + |e20*conj + sigB|^2] = (1 + sigA^2) + (1 + sigB^2) = 2 + sigA^2 + sigB^2!
  I L2_ab_t1 = I(2.0) + sq(rw.sigA1) + sq(rw.sigB1);
  I L2_ab_t2 = I(2.0) + sq(rw.sigA2) + sq(rw.sigB2);
  I Pab_t1_25 = sq(T1 - I(1.0) + rw.sigA1) + sq(T1 * rw.inv_sqrt2 + rw.sigB1);
  I Pab_t2_25 = sq(T1 - I(1.0) + rw.sigA2) + sq(T1 * rw.inv_sqrt2 + rw.sigB2);

  I outer_ker = (expneg(I(18.75)) / rw.pi_v) *
                ((I(4.0)*rw.pi_v)/lb_out + (I(4.0)*sqrti(rw.pi_v))/ky + (I(4.0) + I(4.0)*rw.pi_v)/kx);
  I tr2p_tail = rw.L2_tr2p / M_in + P2p_25 * outer_ker;
  I tr3_tail  = rw.L2_tr3  / M_in + P3_25  * outer_ker;
  I tr9_tail  = rw.L2_tr9  / M_in + P9_25  * outer_ker;
  I tr6_tail  = L2_tr6     / M_in + P6_25  * outer_ker;
  I trab1_tail = L2_ab_t1  / M_in + Pab_t1_25 * outer_ker;
  I trab2_tail = L2_ab_t2  / M_in + Pab_t2_25 * outer_ker;

  res.s_tail_lo     = s_max.l;
  res.tail_2p_hi    = tr2p_tail.h;
  res.tail_3_hi     = tr3_tail.h;
  res.tail_9_hi     = tr9_tail.h;
  res.tail_6_hi     = tr6_tail.h;
  res.tail_ab_t1_hi = trab1_tail.h;
  res.tail_ab_t2_hi = trab2_tail.h;

  // On r_* >= 9.0, choose A_tail = 11/5 (ia = 0): a_{11/5} = 11/17 < 1 => lam_max(a U9 + V9) <= tail_9_hi < 0.85 < 1,
  // and lam_max((11/5)*N6 - K_inv) <= (11/5)*p2*tail_6_hi + lam_max(-K_inv) < p2!
  double tail_mu5_lo = sub_dn(rw.p2.l, add_up(mul_up(bank.A_vals[0].h, mul_up(rw.p2.h, res.tail_6_hi)), bank.lam_neg_K_inv_hi));
  double tail_mu5_12_5_lo = sub_dn(rw.p2.l, add_up(mul_up(rat_i(12, 5).h, mul_up(rw.p2.h, res.tail_6_hi)), bank.lam_neg_K_inv_hi));
  require(res.tail_9_hi < 0.85 && tail_mu5_lo > 2.5 && tail_mu5_12_5_lo > 2.0,
          "r_* >= 9 tail < 0.85, tail_mu5_lo > 2.5, and tail_mu5(12/5) > 2.0");

  // Theorem 3 r_* >= 9.0 Cauchy-Schwarz cap: |G_m(s) - G_m(0)| <= 4 => <= 4 / s_tail_lo^2:
  double L_tail_cap = div_up(4.0, mul_dn(res.s_tail_lo, res.s_tail_lo));
  for (int m = 0; m < 6; ++m) res.L_odd_hi[size_t(m)] = std::max(res.L_odd_hi[size_t(m)], L_tail_cap);

  // Theorem 5 r_* >= 9.0 unshifted KJSEC check (L = 6/5, theta = 1/5 => a_L = 6/7 < 1, A_d = 36/25, A_X = 36/5):
  const I a_kj = rat_i(6, 7), Ad_kj = rat_i(36, 25), AX_kj = rat_i(36, 5);
  require(mul_up(AX_kj.h, res.tail_6_hi) < 1.0, "KJSEC tail A_X * tail_6 < 1");
  require(mul_up(Ad_kj.h, res.tail_ab_t1_hi) < rw.p1.l && mul_up(Ad_kj.h, res.tail_ab_t2_hi) < rw.p1.l, "KJSEC tail A_d * tail_ab < p1");

  res.plain2_kappa_hi = std::max(res.tail_2p_hi, (I(0.5) * sqrti(rw.L2_tr2p)).h);
  res.ret3_kappa_hi   = std::max(res.tail_3_hi,  (I(0.5) * sqrti(rw.L2_tr3)).h);
  res.ret9_kappa_hi   = std::max(res.tail_9_hi,  (I(0.5) * sqrti(rw.L2_tr9)).h);
  res.all15_kappa_hi  = std::max(res.tail_9_hi,  (I(0.5) * sqrti(rw.L2_tr9)).h);
  res.plain2_emax_hi = res.ret3_emax_hi = res.ret9_emax_hi = res.all15_emax_hi = 0.0;
  res.ret9_s_zero_hi = res.all15_s_zero_hi = 0.0;
  res.all15_mu5_lo = tail_mu5_lo;
  res.s_ext17_t1_hi = 0.0; res.s_ext17_t2_hi = 0.0;
  // On r_* >= 9, A_tot = 11/5, A_X = 12/5 (1 + theta = 12/11 => theta = 1/11 => 1 + 1/theta = 12 => A_d = 132/5):
  const double Ad_tail_hi = rat_i(132, 5).h;
  res.K_ab_lin_t1_hi = mul_up(Ad_tail_hi, res.tail_ab_t1_hi);
  res.K_ab_lin_t2_hi = mul_up(Ad_tail_hi, res.tail_ab_t2_hi);
  res.n_slabs = 0; res.n_binned_slabs = 0;

  // 2. Adaptive dyadic slabs covering r_* in [0, 9.0]:
  struct SlabJob { double a, b; int nw; double hrho; };
  std::vector<SlabJob> stack;
  for (int i = 79; i >= 0; --i) stack.push_back({4.0 + 0.0625*i,   4.0 + 0.0625*(i+1),   32, 0.0625});
  for (int i = 63; i >= 0; --i) stack.push_back({2.0 + 0.03125*i,  2.0 + 0.03125*(i+1),  28, 0.0625});
  for (int i = 47; i >= 0; --i) stack.push_back({0.5 + 0.03125*i,  0.5 + 0.03125*(i+1),  32, 0.0625});
  for (int i = 15; i >= 0; --i) stack.push_back({0.03125*i,        0.03125*(i+1),        32, 0.0625});

  bool want_plain2_lt1 = (rw.spec.t_num >= 8200);
  bool want_ret9_lt1   = (rw.spec.t_num >= 8000);
  bool want_all15_lt1  = (rw.spec.t_num >= 8300); // Rescues 0.8300 -> 14 closed rows 0.8300..0.8860!

  std::vector<RadialSlab1D> accepted_slabs;

  while (!stack.empty()) {
    SlabJob jb = stack.back(); stack.pop_back();
    auto sd_ptr = std::make_unique<SlabData>();
    SlabData& sd = *sd_ptr;
    bool pre_bin = (jb.a < 2.25);
    if (!eval_slab(rw, jb.a, jb.b, jb.nw, jb.hrho, pre_bin, sd)) {
      require(jb.b - jb.a > 1.0 / 2048.0, std::string("Atilde wrapping on ") + rw.spec.tag);
      double m = 0.5 * (jb.a + jb.b);
      stack.push_back({m, jb.b, std::min(128, jb.nw * 2), std::max(1.0 / 64.0, jb.hrho * 0.5)});
      stack.push_back({jb.a, m, std::min(128, jb.nw * 2), std::max(1.0 / 64.0, jb.hrho * 0.5)});
      continue;
    }

    // Target mu5_eff floor (>= 2.02 on 0.8400..0.8860 gives >100x boost vs H8FIN; >0.25 on <= 0.8300):
    const double req_mu = (rw.spec.t_num >= 8400) ? 2.02 : 0.25;
    std::array<double, N_COUP_A> mu5_by_ia{};
    int max_feas_ia = -1;
    for (int ia = 0; ia < N_COUP_A; ++ia) {
      std::array<std::array<I, 6>, 6> M6{};
      for (int i = 0; i < 6; ++i) for (int j = 0; j < 6; ++j)
        M6[i][j] = bank.A_vals[size_t(ia)] * sd.N6_odd[i][j] - bank.K_inv[i][j];
      double lam_hi = sym_interval_lam_max_hi<6>(M6);
      mu5_by_ia[size_t(ia)] = sub_dn(rw.p2.l, lam_hi);
      if (mu5_by_ia[size_t(ia)] >= req_mu) max_feas_ia = ia;
    }
    if (max_feas_ia < 0) {
      require(jb.b - jb.a > 1.0 / 512.0, std::string("No valid A with K_inv on ") + rw.spec.tag);
      double m = 0.5 * (jb.a + jb.b);
      stack.push_back({m, jb.b, std::min(96, jb.nw + 16), std::max(0.03125, jb.hrho * 0.5)});
      stack.push_back({jb.a, m, std::min(96, jb.nw + 16), std::max(0.03125, jb.hrho * 0.5)});
      continue;
    }

    auto uncond_lam = [](const auto& U, const auto& V, const I& a_c) -> double {
      constexpr int D = std::tuple_size<std::decay_t<decltype(U)>>::value;
      std::array<std::array<I, D>, D> Mp{}, Mm{};
      for (int i = 0; i < D; ++i) for (int j = 0; j < D; ++j) {
        Mp[i][j] = a_c * U[i][j] + V[i][j];
        Mm[i][j] = U[i][j] + a_c * V[i][j];
      }
      return std::max(sym_interval_lam_max_hi<D>(Mp), sym_interval_lam_max_hi<D>(Mm));
    };

    std::array<std::array<I, 3>, 3> U3{}, V3{};
    for (int i = 0; i < 3; ++i) for (int j = 0; j < 3; ++j) { U3[i][j] = sd.U9[i][j]; V3[i][j] = sd.V9[i][j]; }

    double g2p = uncond_lam(sd.U2p, sd.V2p, I(0.5));
    double g3  = uncond_lam(U3, V3, I(0.5));
    double g9  = uncond_lam(sd.U9, sd.V9, I(0.5));

    int chosen_ia = max_feas_ia;
    double g15 = uncond_lam(sd.U9, sd.V9, bank.a_coup_vals[size_t(chosen_ia)]);
    if (want_all15_lt1) {
      g15 = 99.0;
      for (int ia = 0; ia <= max_feas_ia; ++ia) {
        double g_try = uncond_lam(sd.U9, sd.V9, bank.a_coup_vals[size_t(ia)]);
        if (g_try < 0.9997) { chosen_ia = ia; g15 = g_try; break; }
      }
    }

    bool need_b_2p = (g2p >= 1.0);
    bool need_b_3  = (g3  >= 1.0);
    bool need_b_9  = (g9  >= 1.0);
    bool need_b_15 = (g15 >= 1.0);

    double k2p = g2p, e2p = 0.0;
    double k3  = g3,  e3  = 0.0;
    double k9  = g9,  e9  = 0.0;
    double k15 = g15, e15 = 0.0;

    if (need_b_2p || need_b_3 || need_b_9 || need_b_15) {
      std::unique_ptr<SlabData> sdb_ptr;
      if (!sd.has_bins) {
        sdb_ptr = std::make_unique<SlabData>();
        require(eval_slab(rw, jb.a, jb.b, jb.nw, jb.hrho, true, *sdb_ptr), "binned eval_slab failed");
      }
      const SlabData& sdb = sd.has_bins ? sd : *sdb_ptr;
      bool can_sub = (jb.b - jb.a > 1.0 / 512.0);
      bool can_sub_low = (jb.b - jb.a > 1.0 / 64.0);
      auto push_children = [&]() {
        double m = 0.5 * (jb.a + jb.b);
        stack.push_back({m, jb.b, std::min(72, jb.nw + 16), std::max(0.015625, jb.hrho * 0.5)});
        stack.push_back({jb.a, m, std::min(72, jb.nw + 16), std::max(0.015625, jb.hrho * 0.5)});
      };
      for (int i = 0; i < 3; ++i) for (int j = 0; j < 3; ++j) { U3[i][j] = sdb.U9[i][j]; V3[i][j] = sdb.V9[i][j]; }
      if (need_b_2p) {
        bool sub2 = (want_plain2_lt1 && can_sub) || (!want_plain2_lt1 && can_sub_low);
        certify_slab_hybrid<2>(sdb.bins2p, sdb.U2p, sdb.V2p, sdb.EA_tot_hi, rw.L2_tr2p,
                               bank.a_inf, bank.inf_lads, bank.inf_sos, tau_edges, sub2, k2p, e2p);
        if (sub2 && k2p >= 1.0) { push_children(); continue; }
      }
      if (need_b_3) {
        bool sub3 = (want_ret9_lt1 && can_sub) || (!want_ret9_lt1 && can_sub_low);
        certify_slab_hybrid<3>(sdb.bins3, U3, V3, sdb.EA_tot_hi, rw.L2_tr3,
                               bank.a_inf, bank.inf_lads, bank.inf_sos, tau_edges, sub3, k3, e3);
        if (sub3 && k3 >= 1.0) { push_children(); continue; }
      }
      if (need_b_9) {
        bool sub9 = (want_ret9_lt1 && can_sub) || (!want_ret9_lt1 && can_sub_low);
        certify_slab_hybrid<9>(sdb.bins9, sdb.U9, sdb.V9, sdb.EA_tot_hi, rw.L2_tr9,
                               bank.a_inf, bank.inf_lads, bank.inf_sos, tau_edges, sub9, k9, e9);
        if (sub9 && k9 >= 1.0) { push_children(); continue; }
      }
      if (need_b_15) {
        if (want_all15_lt1) {
          double k_max = 99.0, e_max = 99.0;
          certify_slab_hybrid<9>(sdb.bins9, sdb.U9, sdb.V9, sdb.EA_tot_hi, rw.L2_tr9,
                                 bank.a_coup_vals[size_t(max_feas_ia)], bank.coup_lads[size_t(max_feas_ia)],
                                 bank.coup_sos[size_t(max_feas_ia)], tau_edges, true, k_max, e_max);
          if (!(k_max < 1.0 && e_max == 0.0)) {
            if (can_sub) { push_children(); continue; }
            require(false, std::string("ALL-15 failed < 1 closure on ") + rw.spec.tag);
          }
          chosen_ia = max_feas_ia; k15 = k_max; e15 = 0.0;
          int lo_b = 0, hi_b = max_feas_ia - 1;
          while (lo_b <= hi_b) {
            int mid_b = (lo_b + hi_b) / 2;
            double kt = 99.0, et = 99.0;
            certify_slab_hybrid<9>(sdb.bins9, sdb.U9, sdb.V9, sdb.EA_tot_hi, rw.L2_tr9,
                                   bank.a_coup_vals[size_t(mid_b)], bank.coup_lads[size_t(mid_b)],
                                   bank.coup_sos[size_t(mid_b)], tau_edges, true, kt, et);
            if (kt < 1.0 && et == 0.0) {
              chosen_ia = mid_b; k15 = kt; e15 = 0.0;
              hi_b = mid_b - 1;
            } else {
              lo_b = mid_b + 1;
            }
          }
          if (rw.spec.t_num >= 8400 && mu5_by_ia[size_t(chosen_ia)] < 2.02 && can_sub) {
            push_children(); continue;
          }
        } else {
          // Lower rows 0.7400..0.8200: use max_feas_ia to minimize E_{max,15}^{ret}!
          chosen_ia = max_feas_ia;
          certify_slab_hybrid<9>(sdb.bins9, sdb.U9, sdb.V9, sdb.EA_tot_hi, rw.L2_tr9,
                                 bank.a_coup_vals[size_t(chosen_ia)], bank.coup_lads[size_t(chosen_ia)],
                                 bank.coup_sos[size_t(chosen_ia)], tau_edges, can_sub_low && false, k15, e15);
          if (can_sub_low && e15 > 0.0002 && jb.a < 1.0 && (jb.b - jb.a) > 1.0 / 64.0) {
            push_children(); continue;
          }
        }
      }
      ++res.n_binned_slabs;
    }

    if (want_plain2_lt1) require(k2p < 1.0 && e2p == 0.0, std::string("plain2 >= 1 on ") + rw.spec.tag);
    if (want_ret9_lt1)   require(k3 < 1.0 && k9 < 1.0 && e3 == 0.0 && e9 == 0.0, std::string("ret9 >= 1 on ") + rw.spec.tag);
    if (want_all15_lt1)  require(k15 < 1.0 && e15 == 0.0, std::string("all15 >= 1 on ") + rw.spec.tag);

    I s_lo_iv = rw.psi_map(I(jb.a)), s_hi_iv = rw.psi_map(I(jb.b));
    double s_lo = s_lo_iv.l, s_hi = s_hi_iv.h;

    // Theorem 3: on slabs with jb.a >= 0.50, enclose |G_m(s) - G_m(0)| / s^2:
    if (jb.a >= 0.50 - 1e-12) {
      double s_lo_sq = mul_dn(s_lo, s_lo);
      require(s_lo_sq > 0.0, "s_lo_sq > 0 on jb.a >= 0.50");
      for (int m = 0; m < 6; ++m) {
        double dG_hi = (sd.G6_odd[size_t(m)] - res.G0_odd[size_t(m)]).abs_hi();
        res.L_odd_hi[size_t(m)] = std::max(res.L_odd_hi[size_t(m)], div_up(dG_hi, s_lo_sq));
      }
    }

    // Theorem 5: exact 2x2 (A, B) blocks M_AB^+(s), M_AB^-(s) from U9+V9 and J3_ab, J5_ab:
    // Recall E9[3] = 1/sqrt(p2), E9[5] = (T-1)/sqrt(p2), E9[4] = ((zx^2-zy^2) + 2i zx zy)/sqrt(2 p2):
    // Wait: Re(E9[3]*conj(E9[4])) = (zx^2 - zy^2)/(sqrt(2)*p2) = (U9+V9)_{3,4}!
    I J0 = rw.p2 * (sd.U9[3][3] + sd.V9[3][3]);
    I J1 = rw.p2 * (sd.U9[3][5] + sd.V9[3][5]);
    I J2 = rw.p2 * (sd.U9[5][5] + sd.V9[5][5]);
    I J4 = rw.p2 * (sd.U9[3][4] + sd.V9[3][4]);
    auto eval_mab_lam_hi = [&](const I& sigA, const I& sigB) -> double {
      I m00 = J2 + (I(2.0)*sigA)*J1 + sq(sigA)*J0;
      m00.l = std::max(0.0, m00.l);
      I m01_p = sd.J5_ab + sigB*J1 + sigA*J4 + (sigA*sigB)*J0;
      I m01_m = sigB*J1 - sd.J5_ab - sigA*J4 + (sigA*sigB)*J0;
      I m11_p = sd.J3_ab + sq(sigB)*J0 + (I(2.0)*sigB)*J4; m11_p.l = std::max(0.0, m11_p.l);
      I m11_m = sd.J3_ab + sq(sigB)*J0 - (I(2.0)*sigB)*J4; m11_m.l = std::max(0.0, m11_m.l);
      std::array<std::array<I, 2>, 2> Mp{{{m00, m01_p}, {m01_p, m11_p}}};
      std::array<std::array<I, 2>, 2> Mm{{{m00, m01_m}, {m01_m, m11_m}}};
      return std::max(sym_interval_lam_max_hi<2>(Mp), sym_interval_lam_max_hi<2>(Mm));
    };
    double mab_t1_hi = eval_mab_lam_hi(rw.sigA1, rw.sigB1);
    double mab_t2_hi = eval_mab_lam_hi(rw.sigA2, rw.sigB2);

    // Unshifted KJSEC (L = 6/5, theta = 1/5 => a_L = 6/7, A_d = 36/25, A_X = 36/5):
    double g9_kj = uncond_lam(sd.U9, sd.V9, a_kj);
    double n6_hi = sym_interval_lam_max_hi<6>(sd.N6_odd);
    bool kj_px_ok = (g9_kj < 1.0) && (mul_up(AX_kj.h, n6_hi) < rw.p2.l);
    if (!kj_px_ok || mul_up(Ad_kj.h, mab_t1_hi) >= rw.p1.l) res.s_ext17_t1_hi = std::max(res.s_ext17_t1_hi, s_hi);
    if (!kj_px_ok || mul_up(Ad_kj.h, mab_t2_hi) >= rw.p1.l) res.s_ext17_t2_hi = std::max(res.s_ext17_t2_hi, s_hi);

    // Zero-H5 linear-in-V_r coupling constant K_{AB,lin} on closed rows 0.8300..0.8860:
    // Using A_tot = A_{chosen_ia}, choose theta > 0 from mu5 slack: A_X = (1 + theta)*A_tot!
    // Specifically, since A_tot*N6 - K_inv <= (p2 - mu5_slab)*I and N6_hi = lam_max(N6_odd),
    // setting theta_lo = 0.5 * mu5_slab / (A_tot * N6_hi) > 0 leaves >= 0.5 * mu5_slab > 0 curvature on X,
    // with A_d = (1 + 1/theta_lo) * A_tot!
    if (want_all15_lt1) {
      double mu_sl = mu5_by_ia[size_t(chosen_ia)];
      double AN_hi = std::max(1e-6, mul_up(bank.A_vals[size_t(chosen_ia)].h, n6_hi));
      double theta_lo = div_dn(mul_dn(0.5, mu_sl), AN_hi);
      require(theta_lo > 0.0, "theta_lo > 0");
      double Ad_lin = mul_up(add_up(1.0, div_up(1.0, theta_lo)), bank.A_vals[size_t(chosen_ia)].h);
      res.K_ab_lin_t1_hi = std::max(res.K_ab_lin_t1_hi, mul_up(Ad_lin, mab_t1_hi));
      res.K_ab_lin_t2_hi = std::max(res.K_ab_lin_t2_hi, mul_up(Ad_lin, mab_t2_hi));
    }

    res.plain2_kappa_hi = std::max(res.plain2_kappa_hi, k2p);
    res.plain2_emax_hi  = std::max(res.plain2_emax_hi,  e2p);
    res.ret3_kappa_hi   = std::max(res.ret3_kappa_hi,   k3);
    res.ret3_emax_hi    = std::max(res.ret3_emax_hi,    e3);
    res.ret9_kappa_hi   = std::max(res.ret9_kappa_hi,   k9);
    res.ret9_emax_hi    = std::max(res.ret9_emax_hi,    e9);
    if (e9 > 0.0) res.ret9_s_zero_hi = std::max(res.ret9_s_zero_hi, s_hi);

    res.all15_kappa_hi = std::max(res.all15_kappa_hi, k15);
    res.all15_emax_hi  = std::max(res.all15_emax_hi,  e15);
    if (e15 > 0.0) res.all15_s_zero_hi = std::max(res.all15_s_zero_hi, s_hi);
    res.all15_mu5_lo   = std::min(res.all15_mu5_lo,   mu5_by_ia[size_t(chosen_ia)]);

    {
      RadialSlab1D rs1d{};
      rs1d.r_lo = jb.a; rs1d.r_hi = jb.b; rs1d.s_lo = s_lo; rs1d.s_hi = s_hi;
      rs1d.mu5_slab_lo = mu5_by_ia[size_t(chosen_ia)];
      rs1d.rm = I(0.5) * (I(jb.a) + I(jb.b));
      rs1d.EA_mid = sd.EA_mid; rs1d.EA_der = sd.EA_der;
      rs1d.G6_iv = sd.G6_odd;
      I ED2_sl = I(3.0) * (J0 + sq(rw.bA) * J2 + sq(rw.bB) * sd.J3_ab);
      const I& A_sel = bank.A_vals[size_t(chosen_ia)];
      for (int m = 0; m < 6; ++m) {
        rs1d.AN0_iv[size_t(m)] = A_sel * sd.N6_odd[size_t(m)][0];
        rs1d.AN1_iv[size_t(m)] = A_sel * sd.N6_odd[size_t(m)][1];
        rs1d.LipG_s_hi[size_t(m)] = (I(2.0) * sqrti(I(0.0, sd.N6_odd[size_t(m)][size_t(m)].h) * I(0.0, ED2_sl.h))).h;
      }
      accepted_slabs.push_back(rs1d);
    }

    ++res.n_slabs;
  }

  // Build shared GL2+Jet<4> point-node table on r_* in [0, 0.50] (reused by both Theorem 3 and Theorem 4!):
  std::sort(accepted_slabs.begin(), accepted_slabs.end(),
            [](const RadialSlab1D& a, const RadialSlab1D& b) { return a.r_lo < b.r_lo; });
  std::vector<double> r_sub;
  for (int k = 0; k <= 128; ++k) r_sub.push_back(double(k) / 8192.0);   // [0, 1/64], step 1/8192
  for (int k = 65; k <= 128; ++k) r_sub.push_back(double(k) / 4096.0);  // (1/64, 1/32], step 1/4096
  for (int k = 33; k <= 128; ++k) r_sub.push_back(double(k) / 1024.0);  // (1/32, 1/8], step 1/1024
  for (int k = 65; k <= 128; ++k) r_sub.push_back(double(k) / 512.0);   // (1/8, 1/4], step 1/512
  for (int k = 65; k <= 128; ++k) r_sub.push_back(double(k) / 256.0);   // (1/4, 0.50], step 1/256
  std::vector<PsiNode1D> pnodes_base;
  pnodes_base.reserve(r_sub.size());
  for (double rk : r_sub) pnodes_base.push_back(eval_psi_node_gl2_j4(rw, rk, res.G0_odd));

  // Theorem 3: cover r_* in [1/8, 0.50] via GL2+Jet<4> point nodes + Cauchy-Schwarz s-Lipschitz MVT:
  for (size_t k = 0; k + 1 < pnodes_base.size(); ++k) {
    if (pnodes_base[k].r_k < 0.125 - 1e-13) continue;
    double ra = pnodes_base[k].r_k, rb = pnodes_base[k + 1].r_k;
    double s_lo_sq = mul_dn(pnodes_base[k].s_iv.l, pnodes_base[k].s_iv.l);
    require(s_lo_sq > 0.0, "s_lo_sq > 0 on [1/8, 0.50]");
    std::array<double, 6> lip_hull{};
    std::array<I, 6> g_hull{};
    bool fst = true;
    for (const auto& sl : accepted_slabs) {
      if (sl.r_hi <= ra + 1e-13) continue;
      if (sl.r_lo >= rb - 1e-13) break;
      if (fst) { lip_hull = sl.LipG_s_hi; g_hull = sl.G6_iv; fst = false; }
      else {
        for (int m = 0; m < 6; ++m) {
          lip_hull[size_t(m)] = std::max(lip_hull[size_t(m)], sl.LipG_s_hi[size_t(m)]);
          g_hull[size_t(m)]   = I(std::min(g_hull[size_t(m)].l, sl.G6_iv[size_t(m)].l),
                                  std::max(g_hull[size_t(m)].h, sl.G6_iv[size_t(m)].h));
        }
      }
    }
    require(!fst, "missing slab on [1/32, 0.50]");
    // For s in [s_k, s_{k+1}], min(s - s_k, s_{k+1} - s) <= 0.5 * (s_{k+1}.h - s_k.l):
    double half_ds = mul_up(0.5, sub_up(pnodes_base[k + 1].s_iv.h, pnodes_base[k].s_iv.l));
    for (int m = 0; m < 6; ++m) {
      double rad = mul_up(lip_hull[size_t(m)], half_ds);
      double lo = std::max(g_hull[size_t(m)].l, std::min(sub_dn(pnodes_base[k].g6_iv[size_t(m)].l, rad),
                                                         sub_dn(pnodes_base[k + 1].g6_iv[size_t(m)].l, rad)));
      double hi = std::min(g_hull[size_t(m)].h, std::max(add_up(pnodes_base[k].g6_iv[size_t(m)].h, rad),
                                                         add_up(pnodes_base[k + 1].g6_iv[size_t(m)].h, rad)));
      I g_iv = (lo <= hi) ? I(lo, hi) : g_hull[size_t(m)];
      double dG_hi = (g_iv - res.G0_odd[size_t(m)]).abs_hi();
      res.L_odd_hi[size_t(m)] = std::max(res.L_odd_hi[size_t(m)], div_up(dG_hi, s_lo_sq));
    }
  }

  double lrem2 = 0.0;
  for (int m = 0; m < 5; ++m) lrem2 = add_up(lrem2, mul_up(res.L_odd_hi[size_t(m)], res.L_odd_hi[size_t(m)]));
  res.L_rem_sq_hi = lrem2;

  if (want_all15_lt1) {
    res.junta_certified = true;
    certify_junta1d_row(rw, accepted_slabs, pnodes_base, res.G0_odd, res.all15_mu5_lo, res.lam_gauss_iv, res.junta_pts);
  }
  return res;
}

} // namespace h8gen

int main(int argc, char** argv) {
  using namespace h8gen;
  enforce_fe_upward();
  auto t_start = std::chrono::steady_clock::now();

  bool export_banks_only = (argc >= 2 && std::string(argv[1]) == "--export-banks");
  std::string out_path = export_banks_only ? ((argc >= 3) ? argv[2] : "banks.json")
                                           : ((argc >= 2) ? argv[1] : "result.json");
  std::string src_path = export_banks_only ? ((argc >= 4) ? argv[3] : "certify_h8_general.cpp")
                                           : ((argc >= 3) ? argv[2] : "certify_h8_general.cpp");
  auto parse_i32 = [](const char* s) -> int {
    require(s != nullptr && *s != '\0', "empty integer arg");
    bool neg = false;
    if (*s == '-') { neg = true; ++s; } else if (*s == '+') { ++s; }
    require(*s != '\0', "invalid integer arg");
    int64_t v = 0;
    for (; *s != '\0'; ++s) {
      require(*s >= '0' && *s <= '9', "non-digit in integer arg");
      v = v * 10 + (*s - '0');
      require(v <= 1000000, "integer arg overflow");
    }
    return int(neg ? -v : v);
  };
  int n_threads = (!export_banks_only && argc >= 4) ? std::max(1, parse_i32(argv[3])) : 4;
  int single_idx = (!export_banks_only && argc >= 5) ? parse_i32(argv[4]) : -1;
  require(single_idx == -1 || (single_idx >= 0 && single_idx < int(G80_ROWS.size())),
          "single_idx must be -1 (all rows) or in 0..20");

  std::string src_sha = sha256_file(src_path);
  std::cout << "[certify_h8_general] SHA-256 = " << src_sha << " | threads=" << n_threads << "\n" << std::flush;

  LadderBank bank;
  std::vector<double> tau_edges = build_tau_edges();
  std::vector<RowResult> out_rows;
  std::vector<ShiftedSlicePoint> out_slices;

  auto write_json_receipt = [&](const std::vector<RowResult>& rows_to_write,
                                const std::vector<ShiftedSlicePoint>& slices_to_write,
                                double elapsed_s) {
    std::ofstream out(out_path);
    require(bool(out), "cannot open output JSON: " + out_path);
    out << std::setprecision(17);
    I pi_v = verified_pi();
    out << "{\n  \"meta\": {\n"
        << "    \"certifier\": \"certify_h8_general.cpp\",\n"
        << "    \"agent_id\": \"gemini-41f5\",\n"
        << "    \"source_sha256\": \"" << src_sha << "\",\n"
        << "    \"elapsed_seconds\": " << elapsed_s << ",\n"
        << "    \"witness\": {\"name\": \"g80\", \"eps1\": [4, 5], \"eta\": [341, 2500], "
        << "\"ret_k_coeffs\": {\"c11\": [-3, 40], \"c20\": [-3, 40], \"c0_xi\": [-9, 20], \"c32\": [-7, 100]}, "
        << "\"tilts\": {\"T1\": [[7, 20], [1, 8]], \"T2\": [[2, 5], [3, 20]]}},\n"
        << "    \"k_inv\": {\"pairs\": [[0,2],[0,5],[2,5],[1,3]], \"weights\": [[-12,5],[29,20],[-5,2],[-12,5]], "
        << "\"lam_neg_hi_dy\": " << dyadic_json(bank.lam_neg_K_inv_hi) << "},\n"
        << "    \"pi_iv\": " << iv_json(pi_v) << ",\n"
        << "    \"tau_max\": 4,\n"
        << "    \"n_tau_slabs\": " << (tau_edges.size() - 1) << "\n  },\n";

    auto raw_inf = get_inf_ladders();
    out << "  \"inf_ladders\": [\n";
    for (size_t i = 0; i < raw_inf.size(); ++i) {
      const auto& l = raw_inf[i];
      out << "    {\"beta\": [" << l.b_n << "," << l.b_d << "], \"rungs\": [";
      for (size_t j = 0; j < l.rungs.size(); ++j) {
        const auto& r = l.rungs[j];
        out << "[" << r.a_n << "," << r.a_d << "," << r.u_n << "," << r.u_d << "]" << (j + 1 < l.rungs.size() ? "," : "");
      }
      out << "]}" << (i + 1 < raw_inf.size() ? "," : "") << "\n";
    }
    out << "  ],\n";

    auto raw_coup = get_coup_ladders();
    out << "  \"coup_ladders\": [\n";
    for (size_t i = 0; i < raw_coup.size(); ++i) {
      const auto& l = raw_coup[i];
      out << "    {\"A\": [" << l.A_n << "," << l.A_d << "], \"beta\": [" << l.b_n << "," << l.b_d << "], \"rungs\": [";
      for (size_t j = 0; j < l.rungs.size(); ++j) {
        const auto& r = l.rungs[j];
        out << "[" << r.a_n << "," << r.a_d << "," << r.u_n << "," << r.u_d << "]" << (j + 1 < l.rungs.size() ? "," : "");
      }
      out << "]}" << (i + 1 < raw_coup.size() ? "," : "") << "\n";
    }
    out << "  ],\n";

    out << "  \"rows\": [\n";
    for (size_t i = 0; i < rows_to_write.size(); ++i) {
      const auto& r = rows_to_write[i];
      out << "    {\n"
          << "      \"tag\": \"" << r.spec.tag << "\", \"t_num\": " << r.spec.t_num << ", "
          << "\"ints\": [" << r.spec.L6 << "," << r.spec.B6 << "," << r.spec.bA6 << "," << r.spec.bB6 << "," << r.spec.nu6 << "], "
          << "\"sig_star_4096\": " << r.spec.sig_star_4096 << ", \"sig_j6\": " << r.spec.sig_j6 << ",\n"
          << "      \"Z0\": " << iv_json(r.Z0) << ", \"Z_ret\": " << iv_json(r.Z_ret) << ",\n"
          << "      \"G0_odd_0\": " << iv_json(r.G0_odd[0]) << ", \"G2_odd_0\": " << iv_json(r.G0_odd[2]) << ", \"G5_odd_0\": " << iv_json(r.G0_odd[5]) << ",\n"
          << "      \"B_crit_lo_dy\": " << dyadic_json(r.B_crit_lo) << ",\n"
          << "      \"s_tail_lo_dy\": " << dyadic_json(r.s_tail_lo)
          << ", \"tail_2p_hi_dy\": " << dyadic_json(r.tail_2p_hi)
          << ", \"tail_3_hi_dy\": " << dyadic_json(r.tail_3_hi)
          << ", \"tail_9_hi_dy\": " << dyadic_json(r.tail_9_hi)
          << ", \"tail_6_hi_dy\": " << dyadic_json(r.tail_6_hi)
          << ", \"tail_ab_t1_hi_dy\": " << dyadic_json(r.tail_ab_t1_hi)
          << ", \"tail_ab_t2_hi_dy\": " << dyadic_json(r.tail_ab_t2_hi) << ",\n"
          << "      \"plain2_kappa_hi_dy\": " << dyadic_json(r.plain2_kappa_hi)
          << ", \"plain2_emax_hi_dy\": " << dyadic_json(r.plain2_emax_hi) << ",\n"
          << "      \"ret3_kappa_hi_dy\": " << dyadic_json(r.ret3_kappa_hi)
          << ", \"ret3_emax_hi_dy\": " << dyadic_json(r.ret3_emax_hi) << ",\n"
          << "      \"ret9_kappa_hi_dy\": " << dyadic_json(r.ret9_kappa_hi)
          << ", \"ret9_emax_hi_dy\": " << dyadic_json(r.ret9_emax_hi)
          << ", \"ret9_s_zero_hi_dy\": " << dyadic_json(r.ret9_s_zero_hi) << ",\n"
          << "      \"all15_kappa_hi_dy\": " << dyadic_json(r.all15_kappa_hi)
          << ", \"all15_emax_hi_dy\": " << dyadic_json(r.all15_emax_hi)
          << ", \"all15_s_zero_hi_dy\": " << dyadic_json(r.all15_s_zero_hi)
          << ", \"all15_mu5_lo_dy\": " << dyadic_json(r.all15_mu5_lo) << ",\n"
          << "      \"L_odd_hi_dy\": [";
      for (int m = 0; m < 6; ++m) out << dyadic_json(r.L_odd_hi[size_t(m)]) << (m < 5 ? "," : "");
      out << "], \"L_rem_sq_hi_dy\": " << dyadic_json(r.L_rem_sq_hi) << ",\n"
          << "      \"s_ext17_t1_hi_dy\": " << dyadic_json(r.s_ext17_t1_hi)
          << ", \"s_ext17_t2_hi_dy\": " << dyadic_json(r.s_ext17_t2_hi)
          << ", \"K_ab_lin_t1_hi_dy\": " << dyadic_json(r.K_ab_lin_t1_hi)
          << ", \"K_ab_lin_t2_hi_dy\": " << dyadic_json(r.K_ab_lin_t2_hi) << ",\n"
          << "      \"junta_certified\": " << (r.junta_certified ? "true" : "false")
          << ", \"lam_gauss_iv\": " << iv_json(r.lam_gauss_iv) << ",\n"
          << "      \"junta_pts\": [";
      if (r.junta_certified) {
        for (int im = 0; im < 4; ++im) {
          const auto& pt = r.junta_pts[size_t(im)];
          out << "{\"mult\":[" << pt.mult_n << "," << pt.mult_d << "],\"xi6\":[" << pt.xi1_6 << "," << pt.xi2_6
              << "],\"lam_junta\":" << iv_json(pt.lam_junta_iv)
              << ",\"gain14_hi_dy\":" << dyadic_json(pt.gain14_hi)
              << ",\"gain15_hi_dy\":" << dyadic_json(pt.gain15_hi)
              << ",\"share14_hi_dy\":" << dyadic_json(pt.share14_hi) << "}" << (im < 3 ? "," : "");
        }
      }
      out << "],\n"
          << "      \"n_slabs\": " << r.n_slabs << ", \"n_binned_slabs\": " << r.n_binned_slabs << "\n"
          << "    }" << (i + 1 < rows_to_write.size() ? "," : "") << "\n";
    }
    out << "  ],\n";

    out << "  \"shifted_ab_slices\": [\n";
    for (size_t i = 0; i < slices_to_write.size(); ++i) {
      const auto& sp = slices_to_write[i];
      out << "    {\"row_tag\":\"" << sp.row_tag << "\",\"A_sh\":[" << sp.A_n << "," << sp.A_d << "],"
          << "\"s\":[" << sp.s_n << "," << sp.s_d << "],"
          << "\"rA\":[[" << sp.rAx_n << "," << sp.rAx_d << "],[" << sp.rAy_n << "," << sp.rAy_d << "]],"
          << "\"rB\":[[" << sp.rBx_n << "," << sp.rBx_d << "],[" << sp.rBy_n << "," << sp.rBy_d << "]],"
          << "\"eps\":[" << sp.eps_n << "," << sp.eps_d << "],\"rcut\":[" << sp.rcut_n << "," << sp.rcut_d << "],"
          << "\"mu5_eps_lo_dy\":" << dyadic_json(sp.mu5_eps_lo)
          << ",\"min_lam18_hi_dy\":" << dyadic_json(sp.min_lam18_hi)
          << ",\"delta_ab_hi_dy\":" << dyadic_json(sp.delta_ab_hi) << "}"
          << (i + 1 < slices_to_write.size() ? "," : "") << "\n";
    }
    out << "  ]\n}\n";
  };

  if (export_banks_only) {
    double elapsed_b = std::chrono::duration<double>(std::chrono::steady_clock::now() - t_start).count();
    write_json_receipt(out_rows, out_slices, elapsed_b);
    std::cout << "[certify_h8_general] Exported compiled ladder + K_inv banks -> " << out_path << "\n" << std::flush;
    return 0;
  }

  struct RowTask { int r_idx; size_t out_slot; };
  std::vector<RowTask> row_tasks;
  if (single_idx >= 0) {
    row_tasks.push_back({single_idx, 0});
  } else {
    // Schedule boundary/tightest rows first so any issue surfaces immediately while preserving 0..20 output order:
    const std::array<int, 21> PRIO = {{7, 8, 18, 19, 20, 4, 0, 1, 2, 3, 5, 6, 9, 10, 11, 12, 13, 14, 15, 16, 17}};
    for (int idx : PRIO) row_tasks.push_back({idx, size_t(idx)});
  }

  out_rows.resize(row_tasks.size());
  std::mutex io_mtx;
  size_t next_job = 0;

  auto worker = [&]() {
    enforce_fe_upward();
    while (true) {
      RowTask tk;
      {
        std::lock_guard<std::mutex> lk(io_mtx);
        if (next_job >= row_tasks.size()) break;
        tk = row_tasks[next_job++];
      }
      RowCtx rctx(G80_ROWS[size_t(tk.r_idx)]);
      RowResult rr = certify_row(rctx, bank, tau_edges);
      out_rows[tk.out_slot] = rr;
      {
        std::lock_guard<std::mutex> lk(io_mtx);
        std::cout << "  [ROW " << rr.spec.tag << "] Z_ret<=" << fmt_outward_dec(rr.Z_ret.h, 5, true)
                  << " | R9<=" << fmt_outward_dec(rr.ret9_kappa_hi, 5, true)
                  << " | A15<=" << fmt_outward_dec(rr.all15_kappa_hi, 5, true)
                  << " (E=" << fmt_outward_dec(rr.all15_emax_hi, 6, true)
                  << ", mu5>=" << fmt_outward_dec(rr.all15_mu5_lo, 4, false) << ")"
                  << " | Lrem2<=" << fmt_outward_dec(rr.L_rem_sq_hi, 3, true)
                  << " | sext17<=" << fmt_outward_dec(rr.s_ext17_t1_hi, 3, true);
        if (rr.junta_certified) {
          double mx_sh14 = std::max({rr.junta_pts[0].share14_hi, rr.junta_pts[1].share14_hi,
                                     rr.junta_pts[2].share14_hi, rr.junta_pts[3].share14_hi});
          std::cout << " | J14<=" << fmt_outward_dec(mx_sh14, 4, true);
        }
        std::cout << " | slabs=" << rr.n_slabs << "\n" << std::flush;
      }
    }
  };

  int use_threads = std::min(n_threads, int(row_tasks.size()));
  std::vector<std::thread> pool;
  for (int t = 0; t < use_threads; ++t) pool.emplace_back(worker);
  for (auto& th : pool) th.join();

  // Certify 12 representative R^3-lifted eps-regularized shifted-core slices (including right across B_crit!)
  // when running full suite (or those matching the selected row in single-row replay):
  struct SliceSpec {
    int row_idx, ia;
    int64_t sn, sd, rax_n, rax_d, ray_n, ray_d, rbx_n, rbx_d, rby_n, rby_d, ep_n, ep_d, rc_n, rc_d;
  };
  const std::array<SliceSpec, 12> SLICE_SPECS = {{
    // Row 0.8000 (idx 4, B_crit >= 0.3607, H5 mug_T1 = 0.3439): subcritical |rB|=0.30, supercritical |-bB*s + rB| >= B_crit at s=1/4 & s=1/2
    {4,  0,  0, 1,   1, 10, 0, 1,   3, 10, 0, 1,   1,  50,   1,  10},
    {4,  2,  1, 4,  -1,  4, 0, 1,  19, 50, 0, 1,   3, 100,  21, 200},
    {4,  0,  1, 2,   0,  1, 1, 5,   9, 20, 0, 1,   1,  25,   1,   5},
    // Row 0.8400 (idx 8, B_crit >= 0.3942, H5 mug_T1 = 0.3976):
    {8,  0,  0, 1,   1, 10, 0, 1,   7, 20, 0, 1,   1,  50,   1,  10},
    {8,  2,  1, 4,  -1,  4, 0, 1,  21, 50, 0, 1,   3, 100,  21, 200},
    {8,  0,  1, 2,   0,  1, 1, 5,   1,  2, 0, 1,   1,  25,   1,   5},
    // Row 0.8500 (idx 12, B_crit >= 0.4027, H5 mug_T1 = 0.4114):
    {12, 0,  0, 1,   1, 10, 0, 1,   7, 20, 0, 1,   1,  50,   1,  10},
    {12, 2,  1, 4,  -1,  4, 0, 1,  43,100, 0, 1,   3, 100,  21, 200},
    {12, 0,  1, 2,   0,  1, 1, 5,   1,  2, 0, 1,   1,  25,   1,   5},
    // Row 0.8860 (idx 20, B_crit >= 0.4338, H5 mug_T1 = 0.4572; includes rA = 0 at s = 1/4, rB = 23/50):
    {20, 0,  0, 1,   1, 10, 0, 1,   7, 20, 0, 1,   1,  50,   1,  10},
    {20, 0,  1, 4,   0,  1, 0, 1,  23, 50, 0, 1,   1,  20,   7,  40},
    {20, 0,  1, 2,   0,  1, 1, 5,  11, 20, 0, 1,   1,  25,   1,   5}
  }};
  std::vector<SliceSpec> active_slices;
  for (const auto& sp : SLICE_SPECS) {
    if (single_idx >= 0 && sp.row_idx != single_idx) continue;
    active_slices.push_back(sp);
  }
  out_slices.resize(active_slices.size());
  size_t next_slice = 0;
  auto slice_worker = [&]() {
    enforce_fe_upward();
    while (true) {
      size_t s_idx = 0;
      {
        std::lock_guard<std::mutex> lk(io_mtx);
        if (next_slice >= active_slices.size()) break;
        s_idx = next_slice++;
      }
      const auto& sp = active_slices[s_idx];
      RowCtx rctx(G80_ROWS[size_t(sp.row_idx)]);
      out_slices[s_idx] = certify_shifted_slice_point(
          rctx, bank, tau_edges, sp.ia, sp.sn, sp.sd, sp.rax_n, sp.rax_d, sp.ray_n, sp.ray_d,
          sp.rbx_n, sp.rbx_d, sp.rby_n, sp.rby_d, sp.ep_n, sp.ep_d, sp.rc_n, sp.rc_d);
    }
  };
  int slice_threads = std::min(n_threads, std::max(1, int(active_slices.size())));
  std::vector<std::thread> slice_pool;
  for (int t = 0; t < slice_threads; ++t) slice_pool.emplace_back(slice_worker);
  for (auto& th : slice_pool) th.join();

  double elapsed_s = std::chrono::duration<double>(std::chrono::steady_clock::now() - t_start).count();
  write_json_receipt(out_rows, out_slices, elapsed_s);
  std::cout << "[certify_h8_general] DONE in " << fmt_outward_dec(elapsed_s, 2, true)
            << "s -> " << out_path << "\n" << std::flush;
  return 0;
}
