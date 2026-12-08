// certify_h8_finite.cpp
// Self-contained zero-libm C++17 outward-rounded IEEE-754 interval certifier for
// global finite-amplitude odd + quintic H8 sector bounds on witness g80 = (1, -4/5, 341/2500)
// (Refs #453, #627; builds on landed G80LC row 4.59 & SH8G row 4.62):
//   1. Exact zero-core odd scalars Z_0 and retained-defender Z_ret(-3/40) across all 21
//      g80 rows (0.7400..0.8860), using SH8G Theorem 1 exact net quadratic budgets
//      p_1 - c_{11}^2 p_2 = 6595/5456 and p_1 - c_0^2 - c_{32}^2 p_2 = 137979/136400.
//   2. Global all-s >= 0, all-amplitude Plain-2 (Q, P), Retained-3 (Q, P, nu), and
//      Retained-9 (3 retained odd cubic-k + 6 even-z_1 quintic h, X = 0) closure via
//      conjugation-invariant BivJet12 binning + Sturm-certified PCOST Prop 5.1(3) rungs
//      + Sharp SOS Intercept Majorant (C_inf(gam) = (1-gam)^2/gam, alpha_inf = gam/(1+gam^2)):
//        - Plain-2: kappa < 1 (E_max == 0) on all 15 rows 0.8200..0.8860; E_max on 0.7400..0.8100.
//        - Ret-3 & Ret-9: kappa_9^ret < 1 (E_max == 0) on ALL 17 rows 0.8000..0.8860
//          (rescuing 0.8000 & 0.8100); explicit E_max^ret(s) profiles on 0.7400..0.7900.
//   3. Global all-s >= 0, all-amplitude ALL-15-SECTOR simultaneous quadratic coupling
//      (all 9 minus-swap + all 6 odd-z_1 quintic h-modes via Phi_{A(s)}) using
//      Weierstrass-Bernstein-certified coupled rungs + Sharp Coupled SOS Intercept Majorant:
//        - ALL-15: kappa_15^ret < 1, mu_{5,eff} > 0, E_{max,15} == 0 on ALL 13 peak/upper rows
//          0.8400..0.8860 (P15..P27); explicit E_{max,15}(s) profiles on 0.8000..0.8300.
//
// Zero external dependencies; zero calls to libm transcendental or sqrt/ldexp routines.
// Build:
//   c++ -std=c++17 -O3 -ffp-contract=off -frounding-math -pthread -Wall -Wextra -Werror certify_h8_finite.cpp -o certify_h8_finite
//
// Agent-ID: gemini-41f5

#ifdef NDEBUG
#error "NDEBUG is forbidden in certify_h8_finite.cpp"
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

namespace h8fin {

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
    double x_norm = x * 18014398509481984.0; // 2^54 exact
    uint64_t un; std::memcpy(&un, &x_norm, 8);
    uint64_t us = (un >> 1) + (0x3ff0000000000000ull >> 1);
    std::memcpy(&s, &us, 8);
    for (int i = 0; i < 6; ++i) s = 0.5 * (s + x_norm / s);
    return s * (1.0 / 134217728.0); // 2^-27 exact
  }
  uint64_t us = (u >> 1) + (0x3ff0000000000000ull >> 1);
  std::memcpy(&s, &us, 8);
  for (int i = 0; i < 6; ++i) s = 0.5 * (s + x / s);
  return s;
}

inline int eighth_octave_bin(double x) {
  if (!is_finite_d(x) || x >= 256.0) return 96;
  if (x <= 0.0625) return 0; // <= 2^-4
  uint64_t u; std::memcpy(&u, &x, 8);
  int exp2 = int((u >> 52) & 0x7ffu) - 1023;
  int q = int((u >> 49) & 7u); // 0..7 within binade (eighth-octave!)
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
};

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
  double lo = 0.0;
  if (a.l > 0.0) {
    lo = newton_sqrt_seed(a.l);
    if (lo <= 0.0 || !is_finite_d(lo)) lo = std::numeric_limits<double>::denorm_min();
    while (lo > 0.0 && mul_up(lo, lo) > a.l) lo = ulp_down_pos(lo);
    while (mul_up(ulp_up_pos(lo), ulp_up_pos(lo)) <= a.l) lo = ulp_up_pos(lo);
  }
  double hi = 0.0;
  if (a.h > 0.0) {
    hi = newton_sqrt_seed(a.h);
    if (hi <= 0.0 || !is_finite_d(hi)) hi = std::numeric_limits<double>::denorm_min();
    while (mul_dn(hi, hi) < a.h) hi = ulp_up_pos(hi);
    while (hi > lo && mul_dn(ulp_down_pos(hi), ulp_down_pos(hi)) >= a.h) hi = ulp_down_pos(hi);
  }
  require(lo == 0.0 || mul_up(lo, lo) <= a.l, "sqrti_lo_post");
  require(a.h == 0.0 ? (hi == 0.0) : (mul_dn(hi, hi) >= a.h), "sqrti_hi_post");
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
  BivJet12 del = u; del.c[0][0] = I(0.0); BivJet12 r(d[3]);
  for (int k = 2; k >= 0; --k) r = BivJet12(d[k]) + del * r;
  return r;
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

// ============================================================================
// 3. Matrix Eigenvalue Upper Bounds (Interval LDL^T + Weyl) & Midpoint Guidance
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
  // Exact finite-sum Cauchy-Schwarz / Collatz-Wielandt upper bound: for any u > 0 and ||v||_2 = 1,
  // |v^T (M - M0) v| <= sum_{i,j} |v_i| R_{ij} |v_j| <= max_i ((R u)_i / u_i):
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
// 4. Exact Rational Tables (21 g80 Rows + 240 Sturm Rungs + 2457 Bernstein Rungs across 14 A-Levels)
// ============================================================================
struct RowSpec {
  const char* tag;
  int64_t t_num;
  int64_t L6, B6, bA6, bB6, nu6;
};

static const std::array<RowSpec, 21> G80_ROWS = {{
  {"0.7400", 7400, 692094,  98761, -65846, -37758,  9488},
  {"0.7600", 7600, 719080, 107787, -69517, -39655, 11078},
  {"0.7800", 7800, 746877, 117329, -73289, -41602, 12857},
  {"0.7900", 7900, 761084, 122299, -75210, -42593, 13821},
  {"0.8000", 8000, 775503, 127400, -77163, -43602, 14840},
  {"0.8100", 8100, 790129, 132638, -79142, -44622, 15913},
  {"0.8200", 8200, 804967, 138013, -81155, -45661, 17043},
  {"0.8300", 8300, 820028, 143523, -83211, -46721, 18236},
  {"0.8400", 8400, 835281, 149179, -85281, -47798, 19487},
  {"0.8425", 8425, 839136, 150619, -85812, -48072, 19810},
  {"0.8450", 8450, 842992, 152059, -86344, -48346, 20138},
  {"0.8475", 8475, 846873, 153512, -86871, -48621, 20471},
  {"0.8500", 8500, 850748, 154978, -87396, -48897, 20804},
  {"0.8525", 8525, 854653, 156455, -87929, -49177, 21143},
  {"0.8550", 8550, 858557, 157933, -88462, -49456, 21487},
  {"0.8600", 8600, 866425, 160923, -89567, -50019, 22190},
  {"0.8650", 8650, 874335, 163953, -90649, -50589, 22909},
  {"0.8700", 8700, 882296, 167021, -91756, -51166, 23646},
  {"0.8750", 8750, 890308, 170127, -92864, -51748, 24401},
  {"0.8800", 8800, 898376, 173273, -93998, -52337, 25175},
  {"0.8860", 8860, 908023, 177340, -94778, -52697, 26172}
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

  LadderBank() {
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
  I e1, eta, p1, p2;
  I l, beta, bA, bB, nu5;
  I alp, gamB, a0, a2, d2, c0, c1, c2;
  I c11_k, c20_k, c0_xi, c32_k;
  I inv_sqrt_p1, inv_norm_k1, inv_norm_k2, inv_norm_k3, inv_sqrt_p2;
  I L2_tr2p, L2_tr3, L2_tr9;

  explicit RowCtx(const RowSpec& s) : spec(s) {
    pi_v = verified_pi();
    sqrt2 = sqrti(I(2.0)); sqrt3 = sqrti(I(3.0)); sqrt6 = sqrti(I(6.0));
    inv_sqrt2 = inv_pos(sqrt2); inv_sqrt6 = inv_pos(sqrt6); inv_sqrt12 = inv_pos(I(2.0) * sqrt3);
    e1 = rat_i(4, 5); eta = rat_i(341, 2500); p1 = rat_i(5, 4); p2 = rat_i(2500, 341);
    l = rat_i(s.L6, 1000000); beta = rat_i(s.B6, 1000000);
    bA = rat_i(s.bA6, 1000000); bB = rat_i(s.bB6, 1000000); nu5 = rat_i(s.nu6, 1000000);
    alp = -bA; gamB = (-bB) * inv_sqrt2;
    a0 = I(1.0) - alp; a2 = alp + gamB; d2 = alp - gamB;
    c0 = l - I(2.0) * beta + sqrt3 * nu5;
    c1 = beta - sqrt3 * nu5;
    c2 = nu5 * inv_sqrt12;
    require(alp.l > 0.0 && gamB.l > 0.0 && a0.l > 0.85 && d2.l > 0.015, "D(z) premises");
    require(c0.l > 0.40 && c1.l > 0.04 && c2.l > 0.0 && (I(3.0)*a0*c1 - a2*c0).l > 0.05, "g(T) premises");

    c11_k = rat_i(-3, 40); c20_k = rat_i(-3, 40); c0_xi = rat_i(-9, 20); c32_k = rat_i(-7, 100);
    I net_k1 = p1 - sq(c11_k) * p2;                // 6595 / 5456
    I net_k2 = p1 - sq(c20_k) * p2;                // 6595 / 5456
    I net_k3 = p1 - sq(c0_xi) - sq(c32_k) * p2;    // 137979 / 136400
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
  }

  inline I g_eval(I T) const { return c0 + T * (c1 + T * c2); }
  inline I psi_map(I r) const { I T = sq(r); return (r * g_eval(T)) / (a0 + a2 * T); }
  inline I psit_map(I r) const { I T = sq(r); return (r * g_eval(T)) / (a0 + d2 * T); }
};

inline void certify_Z_pair(const RowCtx& rw, I& Z0_out, I& Zret_out) {
  const int NP = 2048;
  const double h = 8.0 / double(NP);
  I acc0(0.0), acc_ret(0.0);
  const I c8_175 = rat_i(8, 175), sqrt35 = sqrti(rat_i(3, 5));
  const I w_gl[3] = {rat_i(5, 9), rat_i(8, 9), rat_i(5, 9)};
  for (int i = 0; i < NP; ++i) {
    double lo = i * h, hi = (i + 1) * h;
    I rm = I(0.5) * (I(lo) + I(hi)), dh = I(0.5) * (I(hi) - I(lo));
    I dh2 = sq(dh), dh7 = dh * dh2 * sq(dh2);
    Jet<6> rj = Jet<6>::var(I(lo, hi)), Tj = sq_j<6>(rj);
    Jet<6> gj = Jet<6>(rw.c0) + rw.c1 * Tj + rw.c2 * sq_j<6>(Tj);
    Jet<6> base_j = Tj * expneg_j<6>(Tj) * inv_j<6>(gj);
    Jet<6> mod_f = Jet<6>(I(1.0)) - (rw.c11_k * rw.inv_sqrt2) * (Tj - Jet<6>(I(2.0)));
    Jet<6> ret_j = base_j * sq_j<6>(mod_f);
    I gl0(0.0), glr(0.0);
    I rq[3] = {rm - dh * sqrt35, rm, rm + dh * sqrt35};
    rq[0].l = std::max(0.0, rq[0].l);
    for (int q = 0; q < 3; ++q) {
      I Tq = sq(rq[q]), bq = (Tq * expneg(Tq)) / rw.g_eval(Tq);
      I mf = I(1.0) - (rw.c11_k * rw.inv_sqrt2) * (Tq - I(2.0));
      gl0 = gl0 + w_gl[q] * bq;
      glr = glr + w_gl[q] * bq * sq(mf);
    }
    acc0 = acc0 + (dh * gl0 + c8_175 * dh7 * base_j.c[6]);
    acc_ret = acc_ret + (dh * glr + c8_175 * dh7 * ret_j.c[6]);
  }
  I tail0 = (I(65.0) * expneg(I(64.0))) / rw.g_eval(I(64.0));
  I tailr = (I(274822.0) * expneg(I(64.0))) / rw.g_eval(I(64.0));
  Z0_out   = rw.e1 * (I(2.0) * acc0 + I(0.0, tail0.h));
  Zret_out = (I(2.0) * acc_ret + I(0.0, tailr.h)) / (rw.p1 - sq(rw.c11_k) * rw.p2);
}

// ============================================================================
// 5. Conjugation-Invariant BivJet12 Binned Shifted-Polar Slab Integrator
// ============================================================================
static constexpr int N_BINS = 98; // 0..95 geometric eighth-octave, 96 root/overflow, 97 rho>=rho_max tail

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

  // Per-bin accumulators (only allocated when need_bins == true):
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
      else if (cur < 0.75 - 1e-12 || (cur >= r_lo - 4.8 - 1e-12 && cur < r_hi + 4.8 - 1e-12)) step = h_rho;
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

  auto eval_point_D = [&](const auto& rs, const auto& rho, const auto& c_phi, const auto& s_phi,
                          auto& u2p, auto& v2p, auto& u9, auto& v9, auto& od_norm2,
                          auto& weight_fac, I* abs_At_box_out) -> bool {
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
    J ph_re = At_re * inv_At;
    J ph_im = At_im * inv_At;
    weight_fac = expneg_j(T) * inv_At;

    J z2_re = sq_j(zx) - sq_j(zy), z2_im = I(2.0) * (zx * zy);
    J z3_re = zx * z2_re - zy * z2_im, z3_im = zx * z2_im + zy * z2_re;
    J Tm1 = T - J(I(1.0)), Tm2 = T - J(I(2.0)), Tm3 = T - J(I(3.0));
    J poly32 = (sq_j(T) - I(6.0) * T + J(I(6.0))) * rw.inv_sqrt12;
    J e21_fac = Tm2 * rw.inv_sqrt2;

    // Plain-2 modes: z/sqrt(p1), zbar/sqrt(p1)
    J p2_0_re = zx * rw.inv_sqrt_p1, p2_0_im = zy * rw.inv_sqrt_p1;
    u2p[0] = p2_0_re * ph_re + p2_0_im * ph_im;
    v2p[0] = p2_0_im * ph_re - p2_0_re * ph_im;
    u2p[1] = p2_0_re * ph_re - p2_0_im * ph_im;
    v2p[1] = -p2_0_im * ph_re - p2_0_re * ph_im;

    // Retained-9 modes:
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

      // Compute box-level cell metadata for binning + EA_tot_hi:
      std::array<Jet<0>, 2> u2b, v2b;
      std::array<Jet<0>, 9> u9b, v9b;
      std::array<Jet<0>, 12> odb;
      Jet<0> wfb;
      I abs_At_b(0.0);
      bool ok_box = eval_point_D(j0_rs_box, Jet<0>(rho_box), Jet<0>(c_box), Jet<0>(sv_b),
                                 u2b, v2b, u9b, v9b, odb, wfb, &abs_At_b);
      if (!ok_box) {
        if (cj.depth >= 5) return false;
        double rm_c = 0.5*(cj.rho0+cj.rho1), wm_c = 0.5*(cj.w0+cj.w1);
        cstack.push_back({rm_c, cj.rho1, wm_c, cj.w1, cj.sgn, cj.depth+1, -1});
        cstack.push_back({rm_c, cj.rho1, cj.w0, wm_c, cj.sgn, cj.depth+1, -1});
        cstack.push_back({cj.rho0, rm_c, wm_c, cj.w1, cj.sgn, cj.depth+1, -1});
        cstack.push_back({cj.rho0, rm_c, cj.w0, wm_c, cj.sgn, cj.depth+1, -1});
        continue;
      }

      // Outward cell metadata (committed ONLY once cell succeeds without subdivision):
      I abs_A_b = rho_box * abs_At_b;
      I expT_b = expneg(T_b);
      double EA_c_hi = (cell_vol * jac_b * expT_b * rho_box * abs_A_b).h;

      int b2 = 96, b3 = 96, b9 = 96;
      double r2_hi = std::numeric_limits<double>::infinity();
      double r3_hi = std::numeric_limits<double>::infinity();
      double r9_hi = std::numeric_limits<double>::infinity();
      double E2_2p_hi = 0.0, E2_3_hi = 0.0, E2_9_hi = 0.0;
      if (need_bins) {
        // Exact squared norms of E2p, E3, E9 as functions of T_b:
        I n2_2p = (I(2.0) * T_b) * rw.e1;
        I e21f = (T_b - I(2.0)) * rw.inv_sqrt2;
        I p32f = (sq(T_b) - I(6.0)*T_b + I(6.0)) * rw.inv_sqrt12;
        I n2_k1 = T_b * sq((I(1.0) - rw.c11_k * e21f) * rw.inv_norm_k1);
        I n2_k3 = T_b * sq((e21f - rw.c0_xi - rw.c32_k * p32f) * rw.inv_norm_k3);
        I n2_3 = I(2.0) * n2_k1 + n2_k3;
        // Even quintic sum of |e_{a,b}|^2 * eta:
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

      std::array<Jet<0>, 2> u2m_j, v2m_j; std::array<Jet<0>, 9> u9m_j, v9m_j; std::array<Jet<0>, 12> odm; Jet<0> wfm;
      std::array<Jet<1>, 2> u2d_j, v2d_j; std::array<Jet<1>, 9> u9d_j, v9d_j; std::array<Jet<1>, 12> odd; Jet<1> wfd;
      std::array<BivJet12, 2> u2r2, v2r2, u2w2, v2w2;
      std::array<BivJet12, 9> u9r2, v9r2, u9w2, v9w2;
      std::array<BivJet12, 12> odr2, odw2;
      BivJet12 wfr2, wfw2;

      BivJet12 b12_rho_var = BivJet12::from_aux2(Jet<2>::var(rho_box));
      BivJet12 b12_rho_const(rho_box);
      BivJet12 b12_c_var = I(cj.sgn) * cp_b12;

      bool ok =
          eval_point_D(j0_rm, Jet<0>(rho_m), Jet<0>(c_mid), Jet<0>(sv_m), u2m_j, v2m_j, u9m_j, v9m_j, odm, wfm, nullptr) &&
          eval_point_D(j1_rs, Jet<1>(rho_m), Jet<1>(c_mid), Jet<1>(sv_m), u2d_j, v2d_j, u9d_j, v9d_j, odd, wfd, nullptr) &&
          eval_point_D(b12_rs, b12_rho_var, BivJet12(c_mid), BivJet12(sv_m), u2r2, v2r2, u9r2, v9r2, odr2, wfr2, nullptr) &&
          eval_point_D(b12_rs, b12_rho_const, b12_c_var, sv_b12, u2w2, v2w2, u9w2, v9w2, odw2, wfw2, nullptr);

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
        cell_biv(wfm_j*(odm[i].c[0]*odm[j].c[0] + odm[i+6].c[0]*odm[j+6].c[0]),
                 (wfd_j*(odd[i]*odd[j] + odd[i+6]*odd[j+6])).c[1],
                 wfr2_j*(odr2[i]*odr2[j] + odr2[i+6]*odr2[j+6]),
                 wfw2_j*(odw2[i]*odw2[j] + odw2[i+6]*odw2[j+6]), dm, dd);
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

  // Exact conjugation-invariant rho >= rho_max tail (bin 97):
  I R_tail(rho_max - r_hi);
  require(R_tail.l >= 7.5 && R_tail.l >= r_hi + 1.5, "R_tail >= 7.5");
  I T0 = sq(R_tail);
  I A_lb = (rw.a0 + rw.a2 * T0) * (rw.psi_map(R_tail) - I(s_iv.h));
  require(A_lb.l > 0.5, "A_lb > 0.5");
  I T0_2 = sq(T0), T0_3 = T0_2 * T0, T0_4 = sq(T0_2), T0_5 = T0_4 * T0;
  I expT0 = expneg(T0);
  I tail_mag = ((T0_5 + I(5.0)*T0_4 + I(20.0)*T0_3 + I(60.0)*T0_2 + I(120.0)*T0 + I(120.0)) * expT0) / A_lb;
  // EA_tail <= E[1_{T>=T0} (sqrt(T)*g(T) + s_hi*(a0 + a2*T))] <= (c0 + c1 + c2 + s_hi*(a0 + a2)) * int_{T0}^inf T^3 e^{-T} dT
  I EA_tail = (rw.c0 + rw.c1 + rw.c2 + I(s_iv.h) * (rw.a0 + rw.a2)) * (T0_3 + I(3.0)*T0_2 + I(6.0)*T0 + I(6.0)) * expT0;
  out.EA_tot_hi = add_up(out.EA_tot_hi, EA_tail.h);

  I sym_tail(-tail_mag.h, tail_mag.h);
  I sym_dr(-dr.h, dr.h);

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
    // Tail bin 97 (ratio_hi = +inf -> always uses unconditional global (a_A, 1) or Sharp SOS!):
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
// 6. Interval-Certified Per-Bin Hybrid Evaluator (Sturm/Bernstein + Sharp SOS)
// ============================================================================
// Exact rational geometric tau-slabs on [0, 4]: 0, 2^-10, 137/128 outside [0.85, 2.65] & 65/64 inside (179 slabs).
inline std::vector<double> build_tau_edges() {
  std::vector<double> e;
  e.push_back(0.0);
  double t = 1.0 / 1024.0;
  while (t < 4.0) {
    e.push_back(t);
    // Exact binary-representable step: 65/64 = 1.015625 in peak band [0.85, 2.65], 137/128 outside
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
  // Large-tau triangle bound for all tau >= 4: 2 * sqrt(L2_tr) / 4 = 0.5 * sqrt(L2_tr) < 1!
  double large_tau_ratio = (I(0.5) * sqrti(L2_tr)).h;
  require(large_tau_ratio < 1.0, "large-tau >= 4 triangle cap < 1");

  // Fast global unconditional check: lam_max(a_coup*U + V) and lam_max(U + a_coup*V)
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

  // Hoist tau-independent global Sharp Coupled SOS eigenvalues & step-0 bin quadratic forms:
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

  for (size_t it = 0; it + 1 < tau_edges.size(); ++it) {
    double t0 = tau_edges[it], t1 = tau_edges[it + 1];
    double t0_sq_lo = mul_dn(t0, t0);
    double t1_sq_hi = mul_up(t1, t1);
    double best_r = g_uncond;
    double best_ex = (g_uncond <= 1.0) ? 0.0 : mul_up(sub_up(g_uncond, 1.0), t1_sq_hi);

    // Global Sharp Coupled SOS on full plane (B = C):
    for (const auto& gs : gsos_pre) {
      if (t0_sq_lo > 0.0) {
        double r_g = add_up(gs.lm, div_up(gs.C_tot, t0_sq_lo));
        if (r_g < best_r) best_r = r_g;
      }
      double ex_g = (gs.lm >= 1.0) ? add_up(gs.C_tot, mul_up(sub_up(gs.lm, 1.0), t1_sq_hi))
                                   : std::max(0.0, sub_up(gs.C_tot, mul_dn(sub_dn(1.0, gs.lm), t0_sq_lo)));
      if (ex_g < best_ex) best_ex = ex_g;
    }
    if (best_r < 0.9965 && best_ex == 0.0) {
      if (best_r > max_kappa) max_kappa = best_r;
      continue;
    }

    // Per-bin Sturm/Bernstein + Sharp SOS + triangle hybrid (with exact cross-bin r_*-derivative cancellation):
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

        if (best_r < 0.9965 && best_ex == 0.0) break;
        if (step == 0 && rv >= 1.025) break;
        vP = vp_new; vM = vm_new;
        w_m = (lm > lp) ? std::min(0.95, w_m + 0.22) : std::max(0.05, w_m - 0.22);
      }
      if (best_r < 0.9965 && best_ex == 0.0) break; // early exit when comfortably certified < 1!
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
// 7. Full Row Certifier (Tail r_* >= 9 + Adaptive Dyadic Slabs on [0, 9])
// ============================================================================
struct RowResult {
  RowSpec spec;
  I Z0, Z_ret;
  double s_tail_lo;
  double tail_2p_hi, tail_3_hi, tail_9_hi, tail_6_hi;
  double plain2_kappa_hi, plain2_emax_hi, plain2_s_zero_hi;
  double ret3_kappa_hi, ret3_emax_hi, ret3_s_zero_hi;
  double ret9_kappa_hi, ret9_emax_hi, ret9_s_zero_hi;
  bool all15_certified = false;
  double all15_kappa_hi, all15_emax_hi, all15_s_zero_hi;
  double all15_max_A_odd6_hi, all15_min_mu5_eff_lo;
  int n_slabs, n_binned_slabs;
};

RowResult certify_row(const RowCtx& rw, const LadderBank& bank, const std::vector<double>& tau_edges) {
  RowResult res{};
  res.spec = rw.spec;
  certify_Z_pair(rw, res.Z0, res.Z_ret);
  require(res.Z_ret.h < res.Z0.l, "Z_ret < Z0");
  if (rw.spec.t_num >= 8000) require(res.Z_ret.h < 1.0, std::string("Z_ret < 1 on ") + rw.spec.tag);

  // 1. Exact r_* >= 9.0 analytical Fubini tail (PCOST §7 / SH8G §4):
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

  I outer_ker = (expneg(I(18.75)) / rw.pi_v) *
                ((I(4.0)*rw.pi_v)/lb_out + (I(4.0)*sqrti(rw.pi_v))/ky + (I(4.0) + I(4.0)*rw.pi_v)/kx);
  I tr2p_tail = rw.L2_tr2p / M_in + P2p_25 * outer_ker;
  I tr3_tail  = rw.L2_tr3  / M_in + P3_25  * outer_ker;
  I tr9_tail  = rw.L2_tr9  / M_in + P9_25  * outer_ker;
  I tr6_tail  = L2_tr6     / M_in + P6_25  * outer_ker;

  res.s_tail_lo  = s_max.l;
  res.tail_2p_hi = tr2p_tail.h;
  res.tail_3_hi  = tr3_tail.h;
  res.tail_9_hi  = tr9_tail.h;
  res.tail_6_hi  = tr6_tail.h;
  // On r_* >= 9, for any a in (0, 1], a*U + V <= U + V and tr(U + V) = E[||E||^2/|A+|] <= tr_tail!
  // For A = 6 (a_6 = 6/11 <= 1), A * odd6_over_p2 <= 6 * tail_6_hi < 0.70 < 1.
  double tail_A_odd6 = mul_up(bank.A_vals[N_COUP_A - 1].h, res.tail_6_hi);
  require(res.tail_9_hi < 0.85 && tail_A_odd6 < 0.85, "r_* >= 9 tail < 0.85");

  res.plain2_kappa_hi = std::max(res.tail_2p_hi, (I(0.5) * sqrti(rw.L2_tr2p)).h);
  res.ret3_kappa_hi   = std::max(res.tail_3_hi,  (I(0.5) * sqrti(rw.L2_tr3)).h);
  res.ret9_kappa_hi   = std::max(res.tail_9_hi,  (I(0.5) * sqrti(rw.L2_tr9)).h);
  res.all15_certified = (rw.spec.t_num >= 8000);
  res.all15_kappa_hi  = res.all15_certified ? std::max(res.tail_9_hi, (I(0.5) * sqrti(rw.L2_tr9)).h) : 0.0;
  res.plain2_emax_hi = res.ret3_emax_hi = res.ret9_emax_hi = res.all15_emax_hi = 0.0;
  res.plain2_s_zero_hi = res.ret3_s_zero_hi = res.ret9_s_zero_hi = res.all15_s_zero_hi = 0.0;
  res.all15_max_A_odd6_hi = res.all15_certified ? tail_A_odd6 : 0.0;
  res.all15_min_mu5_eff_lo = res.all15_certified ? (rw.p2 * (I(1.0) - I(tail_A_odd6))).l : 0.0;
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
  bool want_all15_lt1  = (rw.spec.t_num >= 8400);

  while (!stack.empty()) {
    SlabJob jb = stack.back(); stack.pop_back();
    // Heap-allocate SlabData (~530 KB) so worker std::threads fit easily inside macOS 512 KB pthread stacks:
    auto sd_ptr = std::make_unique<SlabData>();
    SlabData& sd = *sd_ptr;
    // Single-pass binned evaluation on r_* < 2.25 (avoids double 2D BivJet12 quadrature!); unbinned on >= 2.25:
    bool pre_bin = (jb.a < 2.25);
    if (!eval_slab(rw, jb.a, jb.b, jb.nw, jb.hrho, pre_bin, sd)) {
      require(jb.b - jb.a > 1.0 / 2048.0, std::string("Atilde wrapping on ") + rw.spec.tag);
      double m = 0.5 * (jb.a + jb.b);
      stack.push_back({m, jb.b, std::min(128, jb.nw * 2), std::max(1.0 / 64.0, jb.hrho * 0.5)});
      stack.push_back({jb.a, m, std::min(128, jb.nw * 2), std::max(1.0 / 64.0, jb.hrho * 0.5)});
      continue;
    }

    // Pick largest rational A in COUP_A_LEVELS with A * odd6_over_p2 < 0.998:
    double odd6_p2_hi = (I(sym_interval_lam_max_hi<6>(sd.N6_odd)) * rw.eta).h;
    int best_ia = -1;
    for (int ia = N_COUP_A - 1; ia >= 0; --ia) {
      if (mul_up(bank.A_vals[size_t(ia)].h, odd6_p2_hi) < 0.998) { best_ia = ia; break; }
    }
    if (best_ia < 0) {
      // Subdivide slab to reduce wrapping on N6_odd!
      if (jb.b - jb.a > 1.0 / 512.0) {
        double m = 0.5 * (jb.a + jb.b);
        stack.push_back({m, jb.b, std::min(96, jb.nw + 16), std::max(0.03125, jb.hrho * 0.5)});
        stack.push_back({jb.a, m, std::min(96, jb.nw + 16), std::max(0.03125, jb.hrho * 0.5)});
        continue;
      }
      // On lower rows 0.7400..0.7900, A_min = 11/5 may exceed 1/odd6 on peak r_* ~ 0.80 -> only ALL-15 on >= 0.8000!
      require(rw.spec.t_num < 8000, std::string("No valid A in COUP_A_LEVELS on ") + rw.spec.tag);
    }

    // Fast unconditional global checks:
    auto uncond_lam = [](const auto& U, const auto& V, const I& a_c, int D_unused) -> double {
      (void)D_unused;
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

    double g2p = uncond_lam(sd.U2p, sd.V2p, I(0.5), 2);
    double g3  = uncond_lam(U3, V3, I(0.5), 3);
    double g9  = uncond_lam(sd.U9, sd.V9, I(0.5), 9);
    double g15 = (best_ia >= 0) ? uncond_lam(sd.U9, sd.V9, bank.a_coup_vals[size_t(best_ia)], 9) : 99.0;

    bool need_b_2p  = (g2p >= 1.0);
    bool need_b_3   = (g3  >= 1.0);
    bool need_b_9   = (g9  >= 1.0);
    bool need_b_15  = (rw.spec.t_num >= 8000 && g15 >= 1.0);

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
      bool can_sub_low = (jb.b - jb.a > ((jb.a < 0.75) ? (1.0 / 128.0) : (1.0 / 64.0)));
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
        bool sub15 = (want_all15_lt1 && can_sub);
        certify_slab_hybrid<9>(sdb.bins9, sdb.U9, sdb.V9, sdb.EA_tot_hi, rw.L2_tr9,
                               bank.a_coup_vals[size_t(best_ia)], bank.coup_lads[size_t(best_ia)],
                               bank.coup_sos[size_t(best_ia)], tau_edges, sub15, k15, e15);
        if (sub15 && k15 >= 1.0) { push_children(); continue; }
      }
      ++res.n_binned_slabs;
    }

    if (want_plain2_lt1) require(k2p < 1.0 && e2p == 0.0, std::string("plain2 >= 1 on ") + rw.spec.tag);
    if (want_ret9_lt1)   require(k3 < 1.0 && k9 < 1.0 && e3 == 0.0 && e9 == 0.0, std::string("ret9 >= 1 on ") + rw.spec.tag);
    if (want_all15_lt1)  require(k15 < 1.0 && e15 == 0.0, std::string("all15 >= 1 on ") + rw.spec.tag);

    double s_hi = rw.psi_map(I(jb.b)).h;
    res.plain2_kappa_hi = std::max(res.plain2_kappa_hi, k2p);
    res.plain2_emax_hi  = std::max(res.plain2_emax_hi,  e2p);
    if (e2p > 0.0) res.plain2_s_zero_hi = std::max(res.plain2_s_zero_hi, s_hi);

    res.ret3_kappa_hi = std::max(res.ret3_kappa_hi, k3);
    res.ret3_emax_hi  = std::max(res.ret3_emax_hi,  e3);
    if (e3 > 0.0) res.ret3_s_zero_hi = std::max(res.ret3_s_zero_hi, s_hi);

    res.ret9_kappa_hi = std::max(res.ret9_kappa_hi, k9);
    res.ret9_emax_hi  = std::max(res.ret9_emax_hi,  e9);
    if (e9 > 0.0) res.ret9_s_zero_hi = std::max(res.ret9_s_zero_hi, s_hi);

    if (rw.spec.t_num >= 8000) {
      double A_od6 = mul_up(bank.A_vals[size_t(best_ia)].h, odd6_p2_hi);
      double mu5_lo = (rw.p2 * (I(1.0) - I(A_od6))).l;
      res.all15_kappa_hi = std::max(res.all15_kappa_hi, k15);
      res.all15_emax_hi  = std::max(res.all15_emax_hi,  e15);
      if (e15 > 0.0) res.all15_s_zero_hi = std::max(res.all15_s_zero_hi, s_hi);
      res.all15_max_A_odd6_hi = std::max(res.all15_max_A_odd6_hi, A_od6);
      res.all15_min_mu5_eff_lo = std::min(res.all15_min_mu5_eff_lo, mu5_lo);
    }
    ++res.n_slabs;
  }
  return res;
}

} // namespace h8fin

int main(int argc, char** argv) {
  using namespace h8fin;
  enforce_fe_upward();
  auto t_start = std::chrono::steady_clock::now();

  bool export_banks_only = (argc >= 2 && std::string(argv[1]) == "--export-banks");
  std::string out_path = export_banks_only ? ((argc >= 3) ? argv[2] : "banks.json")
                                           : ((argc >= 2) ? argv[1] : "result.json");
  std::string src_path = export_banks_only ? ((argc >= 4) ? argv[3] : "certify_h8_finite.cpp")
                                           : ((argc >= 3) ? argv[2] : "certify_h8_finite.cpp");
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
  std::cout << "[certify_h8_finite] SHA-256 = " << src_sha << " | threads=" << n_threads << "\n" << std::flush;

  LadderBank bank;
  std::vector<double> tau_edges = build_tau_edges();
  std::vector<RowResult> out_rows;

  auto write_json_receipt = [&](const std::vector<RowResult>& rows_to_write, double elapsed_s) {
    std::ofstream out(out_path);
    require(bool(out), "cannot open output JSON: " + out_path);
    out << std::setprecision(17);
    I pi_v = verified_pi();
    out << "{\n  \"meta\": {\n"
        << "    \"certifier\": \"certify_h8_finite.cpp\",\n"
        << "    \"agent_id\": \"gemini-41f5\",\n"
        << "    \"source_sha256\": \"" << src_sha << "\",\n"
        << "    \"elapsed_seconds\": " << elapsed_s << ",\n"
        << "    \"witness\": {\"name\": \"g80\", \"eps1\": [4, 5], \"eta\": [341, 2500], "
        << "\"ret_k_coeffs\": {\"c11\": [-3, 40], \"c20\": [-3, 40], \"c0_xi\": [-9, 20], \"c32\": [-7, 100]}},\n"
        << "    \"pi_iv\": " << iv_json(pi_v) << ",\n"
        << "    \"tau_max\": 4,\n"
        << "    \"n_tau_slabs\": " << (tau_edges.size() - 1) << "\n  },\n";

    auto inf_l = get_inf_ladders();
    out << "  \"inf_ladders\": [\n";
    for (size_t i = 0; i < inf_l.size(); ++i) {
      out << "    {\"beta\":[" << inf_l[i].b_n << "," << inf_l[i].b_d << "],\"rungs\":[";
      for (size_t j = 0; j < inf_l[i].rungs.size(); ++j) {
        const auto& rg = inf_l[i].rungs[j];
        out << "[" << rg.a_n << "," << rg.a_d << "," << rg.u_n << "," << rg.u_d << "]"
            << (j + 1 < inf_l[i].rungs.size() ? "," : "");
      }
      out << "]}" << (i + 1 < inf_l.size() ? ",\n" : "\n");
    }
    out << "  ],\n";

    auto cp_l = get_coup_ladders();
    out << "  \"coup_ladders\": [\n";
    for (size_t i = 0; i < cp_l.size(); ++i) {
      out << "    {\"A\":[" << cp_l[i].A_n << "," << cp_l[i].A_d << "],\"beta\":[" << cp_l[i].b_n << "," << cp_l[i].b_d << "],\"rungs\":[";
      for (size_t j = 0; j < cp_l[i].rungs.size(); ++j) {
        const auto& rg = cp_l[i].rungs[j];
        out << "[" << rg.a_n << "," << rg.a_d << "," << rg.u_n << "," << rg.u_d << "]"
            << (j + 1 < cp_l[i].rungs.size() ? "," : "");
      }
      out << "]}" << (i + 1 < cp_l.size() ? ",\n" : "\n");
    }
    out << "  ],\n";

    out << "  \"rows\": [\n";
    for (size_t i = 0; i < rows_to_write.size(); ++i) {
      const auto& r = rows_to_write[i];
      out << "    {\"tag\":\"" << r.spec.tag << "\",\"t_num\":" << r.spec.t_num
          << ",\"ints\":[" << r.spec.L6 << "," << r.spec.B6 << "," << r.spec.bA6 << "," << r.spec.bB6 << "," << r.spec.nu6 << "]"
          << ",\"Z0\":" << iv_json(r.Z0) << ",\"Z_ret\":" << iv_json(r.Z_ret)
          << ",\"s_tail_lo_dy\":" << dyadic_json(r.s_tail_lo)
          << ",\"tail_2p_hi_dy\":" << dyadic_json(r.tail_2p_hi)
          << ",\"tail_3_hi_dy\":" << dyadic_json(r.tail_3_hi)
          << ",\"tail_9_hi_dy\":" << dyadic_json(r.tail_9_hi)
          << ",\"tail_6_hi_dy\":" << dyadic_json(r.tail_6_hi)
          << ",\"plain2_kappa_hi_dy\":" << dyadic_json(r.plain2_kappa_hi)
          << ",\"plain2_emax_hi_dy\":" << dyadic_json(r.plain2_emax_hi)
          << ",\"plain2_s_zero_hi_dy\":" << dyadic_json(r.plain2_s_zero_hi)
          << ",\"ret3_kappa_hi_dy\":" << dyadic_json(r.ret3_kappa_hi)
          << ",\"ret3_emax_hi_dy\":" << dyadic_json(r.ret3_emax_hi)
          << ",\"ret3_s_zero_hi_dy\":" << dyadic_json(r.ret3_s_zero_hi)
          << ",\"ret9_kappa_hi_dy\":" << dyadic_json(r.ret9_kappa_hi)
          << ",\"ret9_emax_hi_dy\":" << dyadic_json(r.ret9_emax_hi)
          << ",\"ret9_s_zero_hi_dy\":" << dyadic_json(r.ret9_s_zero_hi)
          << ",\"all15_certified\":" << (r.all15_certified ? "true" : "false")
          << ",\"all15_kappa_hi_dy\":" << dyadic_json(r.all15_kappa_hi)
          << ",\"all15_emax_hi_dy\":" << dyadic_json(r.all15_emax_hi)
          << ",\"all15_s_zero_hi_dy\":" << dyadic_json(r.all15_s_zero_hi)
          << ",\"all15_max_A_odd6_hi_dy\":" << dyadic_json(r.all15_max_A_odd6_hi)
          << ",\"all15_min_mu5_eff_lo_dy\":" << dyadic_json(r.all15_min_mu5_eff_lo)
          << ",\"n_slabs\":" << r.n_slabs << ",\"n_binned_slabs\":" << r.n_binned_slabs << "}"
          << (i + 1 < rows_to_write.size() ? ",\n" : "\n");
    }
    out << "  ]\n}\n";
    out.close();
  };

  if (export_banks_only) {
    double elapsed = std::chrono::duration<double>(std::chrono::steady_clock::now() - t_start).count();
    write_json_receipt(out_rows, elapsed);
    std::cout << "[certify_h8_finite] Exported compiled ladder banks -> " << out_path << "\n";
    return 0;
  }

  std::vector<RowResult> results(G80_ROWS.size());
  std::mutex io_mtx;

  if (single_idx >= 0) {
    RowCtx rw(G80_ROWS[size_t(single_idx)]);
    results[size_t(single_idx)] = certify_row(rw, bank, tau_edges);
    const auto& r = results[size_t(single_idx)];
    double elapsed = std::chrono::duration<double>(std::chrono::steady_clock::now() - t_start).count();
    std::cout << "  [" << r.spec.tag << "] Z0=" << std::fixed << std::setprecision(5) << r.Z0.h
              << " Zret=" << r.Z_ret.h
              << " | P2=" << r.plain2_kappa_hi << "(E=" << r.plain2_emax_hi << ")"
              << " | R3=" << r.ret3_kappa_hi << "(E=" << r.ret3_emax_hi << ")"
              << " | R9=" << r.ret9_kappa_hi << "(E=" << r.ret9_emax_hi << ")"
              << " | A15=" << r.all15_kappa_hi << "(E=" << r.all15_emax_hi << ",mu5>=" << r.all15_min_mu5_eff_lo << ")"
              << " slabs=" << r.n_slabs << "/" << r.n_binned_slabs << "\n";
    out_rows.push_back(r);
    write_json_receipt(out_rows, elapsed);
    return 0;
  }

  static const std::array<size_t, 21> SCHED_ORDER = {{
    8, 4, 3, 9, 5, 2, 10, 1, 6, 0, 11, 7, 12, 13, 14, 15, 16, 17, 18, 19, 20
  }};
  size_t next_q = 0;
  std::mutex q_mtx;
  std::string err_msg;
  auto worker = [&]() {
    enforce_fe_upward();
    while (true) {
      size_t idx = 0;
      {
        std::lock_guard<std::mutex> lk(q_mtx);
        if (!err_msg.empty() || next_q >= SCHED_ORDER.size()) return;
        idx = SCHED_ORDER[next_q++];
      }
      try {
        RowCtx rw(G80_ROWS[idx]);
        RowResult r = certify_row(rw, bank, tau_edges);
        results[idx] = r;
        std::lock_guard<std::mutex> lk(io_mtx);
        std::cout << "  [" << r.spec.tag << "] Z0=" << std::fixed << std::setprecision(5) << r.Z0.h
                  << " Zret=" << r.Z_ret.h
                  << " | P2=" << r.plain2_kappa_hi << "(E=" << r.plain2_emax_hi << ")"
                  << " | R3=" << r.ret3_kappa_hi << "(E=" << r.ret3_emax_hi << ")"
                  << " | R9=" << r.ret9_kappa_hi << "(E=" << r.ret9_emax_hi << ")"
                  << " | A15=" << r.all15_kappa_hi << "(E=" << r.all15_emax_hi << ",mu5>=" << r.all15_min_mu5_eff_lo << ")"
                  << " slabs=" << r.n_slabs << "/" << r.n_binned_slabs << "\n" << std::flush;
      } catch (const std::exception& ex) {
        std::lock_guard<std::mutex> lk(q_mtx);
        if (err_msg.empty()) err_msg = std::string("row ") + G80_ROWS[idx].tag + ": " + ex.what();
        return;
      }
    }
  };

  std::vector<std::thread> pool;
  for (int t = 0; t < n_threads; ++t) pool.emplace_back(worker);
  for (auto& th : pool) th.join();
  if (!err_msg.empty()) throw std::runtime_error(err_msg);

  auto t_end = std::chrono::steady_clock::now();
  double elapsed = std::chrono::duration<double>(t_end - t_start).count();
  write_json_receipt(results, elapsed);

  std::cout << "[certify_h8_finite] Completed all 21 rows in " << std::fixed << std::setprecision(2)
            << elapsed << " s -> " << out_path << "\n";
  return 0;
}
