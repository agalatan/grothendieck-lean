// certify_polarized_entropy_h8.cpp
// Self-contained zero-libm C++17 outward-rounded IEEE-754 interval certifier for:
//   1. Theorem 1: Polarized holomorphic entropy reduction of the 5-mode non-junta
//      odd-quintic H8 content constant across all 14 closed g80 rows 0.8300..0.8860
//      (P14..P27), grounded in Chaos.real_polarized_excess_even (janson-chaos/Chaos/Polarized.lean).
//   2. Theorem 2: Tilted degree-5 Psi_{5,j}(s; nu_{5,j}) exact (Jc) squared-excess
//      deficit representation and shifted-polar Jet<4> kernel positivity on A in [0, 0.50].
//   3. Theorem 3: 1-formula zero-LP, zero-C6, zero-Kummer-Rice Bathtub-Entropy full-plane
//      [0, u_cap_hi(a_27)] x [0, 42] non-junta odd-quintic closure on P27 (0.8860).
//   4. Theorem 4: Asymmetric visible-remote odd-sector (z_1 Q_{1,1}, conj(z_1) P_{2,0})
//      polarized entropy constants and direct D_L(q) deficit bounds across all three
//      Conjecture K rows (peak, flank, upper) on u in [0, 463/10000].
//
// Build:
//   c++ -std=c++17 -O3 -ffp-contract=off -frounding-math -pthread -Wall -Wextra -Werror certify_polarized_entropy_h8.cpp -o certify_polarized_entropy_h8
//
// Agent-ID: gemini-753f

#ifdef NDEBUG
#error "NDEBUG is forbidden in certify_polarized_entropy_h8.cpp"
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
#include <mutex>
#include <sstream>
#include <stdexcept>
#include <string>
#include <thread>
#include <tuple>
#include <utility>
#include <vector>

namespace pent {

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
  static inline uint32_t rotr(uint32_t x, uint32_t n) { return (x >> n) | (x << (32u - n)); }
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
// 2. Zero-libm Outward-Rounded IEEE-754 Binary64 Interval Core (`FE_UPWARD`)
// ============================================================================
static_assert(std::numeric_limits<double>::is_iec559, "IEEE-754 binary64 required");

inline uint64_t dbl_bits(double x) { uint64_t u; std::memcpy(&u, &x, 8); return u; }
inline double bits_dbl(uint64_t u) { double x; std::memcpy(&x, &u, 8); return x; }

inline bool is_nan_d(double x) {
  uint64_t u = dbl_bits(x) & 0x7fffffffffffffffull;
  return u > 0x7ff0000000000000ull;
}
inline bool is_finite_d(double x) {
  uint64_t u = dbl_bits(x) & 0x7fffffffffffffffull;
  return u < 0x7ff0000000000000ull;
}

inline int64_t iceil_i64(double x) {
  int64_t i = static_cast<int64_t>(x);
  return (double(i) < x) ? (i + 1) : i;
}

#if defined(__aarch64__)
inline double keep_fp(double x) { asm volatile("" : "+w"(x)); return x; }
#elif defined(__x86_64__) || defined(__i386__)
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

inline double ulp_dn(double x) {
  require(!is_nan_d(x), "NaN in ulp_dn");
  if (x == -std::numeric_limits<double>::infinity()) return x;
  if (x == 0.0) return -std::numeric_limits<double>::denorm_min();
  uint64_t u = dbl_bits(x);
  if ((u >> 63) == 0) --u; else ++u;
  return bits_dbl(u);
}
inline double ulp_up(double x) {
  require(!is_nan_d(x), "NaN in ulp_up");
  if (x == std::numeric_limits<double>::infinity()) return x;
  if (x == 0.0) return std::numeric_limits<double>::denorm_min();
  uint64_t u = dbl_bits(x);
  if ((u >> 63) == 0) ++u; else --u;
  return bits_dbl(u);
}

inline void enforce_fe_upward(bool skip_set = false) {
  if (!skip_set) require(std::fesetround(FE_UPWARD) == 0, "std::fesetround(FE_UPWARD) failed");
  require(std::fegetround() == FE_UPWARD, "FE_UPWARD rounding mode required");
  double tiny = std::numeric_limits<double>::denorm_min();
  require(add_up(1.0, tiny) > 1.0 && add_dn(1.0, tiny) == 1.0, "FE_UPWARD add self-test failed");
  require(sub_dn(1.0, tiny) < 1.0 && sub_up(1.0, tiny) == 1.0, "FE_UPWARD sub self-test failed");
  double dl = div_dn(1.0, 3.0), dh = div_up(1.0, 3.0);
  require(dl < dh && mul_dn(3.0, dl) <= 1.0 && mul_up(3.0, dh) >= 1.0, "FE_UPWARD mul/div self-test failed");
}

inline std::string dy_json(double x) {
  require(is_finite_d(x), "non-finite double in dy_json");
  uint64_t u = dbl_bits(x);
  int sign = int((u >> 63) & 1ull);
  int bexp = int((u >> 52) & 0x7ffull);
  uint64_t frac = u & 0x000fffffffffffffull;
  if (bexp == 0 && frac == 0) return "[0,0,0]";
  uint64_t mant = (bexp == 0) ? frac : ((1ull << 52) | frac);
  int exp2 = (bexp == 0) ? (1 - 1023 - 52) : (bexp - 1023 - 52);
  while ((mant & 1ull) == 0ull) { mant >>= 1; ++exp2; }
  return "[" + std::to_string(sign) + "," + std::to_string(mant) + "," + std::to_string(exp2) + "]";
}

inline double from_dyadic_nonneg(uint64_t mant, int exp2) {
  if (mant == 0) return 0.0;
  while ((mant >> 53) != 0ull) { mant >>= 1; ++exp2; }
  while ((mant & (1ull << 52)) == 0ull && exp2 > -1074) { mant <<= 1; --exp2; }
  int bexp = exp2 + 52 + 1023;
  require(bexp > 0 && bexp < 2047, "from_dyadic_nonneg exponent range");
  uint64_t u = (uint64_t(bexp) << 52) | (mant & 0x000fffffffffffffull);
  return bits_dbl(u);
}

inline double sqrt_approx(double x) {
  if (x <= 0.0) return 0.0;
  uint64_t u = dbl_bits(x);
  int bexp = int((u >> 52) & 0x7ffull);
  if (bexp == 0) {
    double xs = x * 18014398509481984.0;
    uint64_t us = dbl_bits(xs);
    int b2 = int((us >> 52) & 0x7ffull);
    int k2 = ((b2 - 1023) >> 1);
    uint64_t un = (us & 0x000fffffffffffffull) | (uint64_t(b2 - 2 * k2) << 52);
    double xn = bits_dbl(un);
    double r = bits_dbl(0x5fe6eb50c7b537a9ull - (un >> 1));
    double hx = 0.5 * xn;
    for (int i = 0; i < 4; ++i) r = r * (1.5 - hx * r * r);
    uint64_t uy = dbl_bits(xn * r) + (uint64_t(int64_t(k2)) << 52);
    return bits_dbl(uy) * (1.0 / 134217728.0);
  }
  int k2 = ((bexp - 1023) >> 1);
  uint64_t un = (u & 0x000fffffffffffffull) | (uint64_t(bexp - 2 * k2) << 52);
  double xn = bits_dbl(un);
  double r = bits_dbl(0x5fe6eb50c7b537a9ull - (un >> 1));
  double hx = 0.5 * xn;
  for (int i = 0; i < 4; ++i) r = r * (1.5 - hx * r * r);
  uint64_t uy = dbl_bits(xn * r) + (uint64_t(int64_t(k2)) << 52);
  return bits_dbl(uy);
}

struct I {
  double l, h;
  constexpr I() : l(0.0), h(0.0) {}
  constexpr explicit I(double v) : l(v), h(v) {}
  I(double lo, double hi) : l(lo), h(hi) {
    if (is_nan_d(lo) || is_nan_d(hi) || lo > hi)
      throw std::runtime_error("invalid interval");
  }
  double width() const { return sub_up(h, l); }
  double abs_hi() const { return std::max(-l, h); }
};

inline I hull_i(I a, I b) { return I(std::min(a.l, b.l), std::max(a.h, b.h)); }

inline std::string iv_json(I v) {
  return "{\"lo_dy\":" + dy_json(v.l) + ",\"hi_dy\":" + dy_json(v.h) + "}";
}

inline I rat_i(int64_t num, int64_t den) {
  require(den > 0, "rat_i den > 0");
  if (num == 0) return I(0.0, 0.0);
  double nl = double(num), nh = double(num);
  if (int64_t(nl) != num) { nl = ulp_dn(nl); nh = ulp_up(nh); }
  double dl = double(den), dh = double(den);
  if (int64_t(dl) != den) { dl = ulp_dn(dl); dh = ulp_up(dh); }
  if (num > 0) return I(div_dn(nl, dh), div_up(nh, dl));
  return I(div_dn(nl, dl), div_up(nh, dh));
}

inline I operator+(I a, I b) { return I(add_dn(a.l, b.l), add_up(a.h, b.h)); }
inline I operator-(I a, I b) { return I(sub_dn(a.l, b.h), sub_up(a.h, b.l)); }
inline I operator-(I a) { return I(-a.h, -a.l); }

inline I operator*(I a, I b) {
  if (a.l >= 0.0 && b.l >= 0.0) return I(mul_dn(a.l, b.l), mul_up(a.h, b.h));
  if (a.h <= 0.0 && b.h <= 0.0) return I(mul_dn(a.h, b.h), mul_up(a.l, b.l));
  if (a.l >= 0.0 && b.h <= 0.0) return I(mul_dn(a.h, b.l), mul_up(a.l, b.h));
  if (a.h <= 0.0 && b.l >= 0.0) return I(mul_dn(a.l, b.h), mul_up(a.h, b.l));
  double l1 = mul_dn(a.l, b.l), l2 = mul_dn(a.l, b.h), l3 = mul_dn(a.h, b.l), l4 = mul_dn(a.h, b.h);
  double h1 = mul_up(a.l, b.l), h2 = mul_up(a.l, b.h), h3 = mul_up(a.h, b.l), h4 = mul_up(a.h, b.h);
  return I(std::min({l1, l2, l3, l4}), std::max({h1, h2, h3, h4}));
}

inline I sq(I a) {
  if (a.l >= 0.0) return I(mul_dn(a.l, a.l), mul_up(a.h, a.h));
  if (a.h <= 0.0) return I(mul_dn(a.h, a.h), mul_up(a.l, a.l));
  double m = std::max(-a.l, a.h);
  return I(0.0, mul_up(m, m));
}

inline I inv_pos(I b) {
  require(b.l > 0.0, "inv_pos requires b.l > 0");
  return I(div_dn(1.0, b.h), div_up(1.0, b.l));
}

inline I operator/(I a, I b) {
  if (b.l > 0.0) return a * inv_pos(b);
  if (b.h < 0.0) return (-a) * inv_pos(-b);
  throw std::runtime_error("interval division by zero-containing interval");
}

inline I sqrti(I a) {
  require(a.h >= 0.0, "sqrti negative upper");
  double xl = (a.l <= 0.0) ? 0.0 : a.l;
  double xh = a.h;
  double lo = 0.0;
  if (xl > 0.0) {
    lo = sqrt_approx(xl);
    while (lo > 0.0 && mul_up(lo, lo) > xl) lo = ulp_dn(lo);
    while (mul_up(ulp_up(lo), ulp_up(lo)) <= xl) lo = ulp_up(lo);
  }
  double hi = 0.0;
  if (xh > 0.0) {
    if (lo > 0.0 && mul_dn(lo, lo) >= xh) {
      hi = lo;
    } else if (lo > 0.0 && mul_dn(ulp_up(lo), ulp_up(lo)) >= xh) {
      hi = ulp_up(lo);
    } else {
      hi = sqrt_approx(xh);
      if (hi <= 0.0) hi = std::numeric_limits<double>::denorm_min();
      while (mul_dn(hi, hi) < xh) hi = ulp_up(hi);
      while (hi > lo && mul_dn(ulp_dn(hi), ulp_dn(hi)) >= xh) hi = ulp_dn(hi);
    }
  }
  require((xl == 0.0 || mul_up(lo, lo) <= xl) && mul_dn(hi, hi) >= xh && lo <= hi, "sqrti postcondition failed");
  return I(lo, hi);
}

inline I verified_pi() {
  auto atan_inv_int = [](int m) -> I {
    I inv_m = rat_i(1, m), inv_m2 = sq(inv_m), p = inv_m, sum(0.0, 0.0);
    for (int k = 0; k < 16; ++k) {
      I term = p * rat_i(1, 2 * k + 1);
      sum = (k % 2 == 0) ? (sum + term) : (sum - term);
      p = p * inv_m2;
    }
    I rem = p * rat_i(1, 33);
    return I(sub_dn(sum.l, rem.h), add_up(sum.h, rem.h));
  };
  static const I pi_iv = I(16.0) * atan_inv_int(5) - I(4.0) * atan_inv_int(239);
  return pi_iv;
}

inline double expneg_scalar_lo(double x) {
  if (x <= 0.0) return 1.0;
  if (x >= 710.0) return 0.0;
  int k = 0; double y = x;
  while (y > 0.03125) { y *= 0.5; ++k; }
  I yi(y, y), p(1.0, 1.0), fact(1.0, 1.0), s(1.0, 1.0);
  for (int m = 1; m <= 11; ++m) {
    p = p * yi; fact = fact * I(double(m));
    I term = p / fact;
    s = (m % 2 == 1) ? (s - term) : (s + term);
  }
  double lo = std::max(0.0, s.l);
  for (int i = 0; i < k; ++i) lo = (lo == 0.0) ? 0.0 : mul_dn(lo, lo);
  return lo;
}

inline double expneg_scalar_hi(double x) {
  if (x <= 0.0) return 1.0;
  if (x >= 746.0) return std::numeric_limits<double>::denorm_min();
  if (x >= 709.0) return std::numeric_limits<double>::min();
  int k = 0; double y = x;
  while (y > 0.03125) { y *= 0.5; ++k; }
  I yi(y, y), p(1.0, 1.0), fact(1.0, 1.0), s(1.0, 1.0);
  for (int m = 1; m <= 12; ++m) {
    p = p * yi; fact = fact * I(double(m));
    I term = p / fact;
    s = (m % 2 == 1) ? (s - term) : (s + term);
  }
  double hi = std::min(1.0, s.h);
  for (int i = 0; i < k; ++i) hi = mul_up(hi, hi);
  return hi;
}

inline I expneg(I x) {
  require(x.h >= 0.0, "expneg expects nonnegative upper");
  double xl = std::max(0.0, x.l);
  return I(expneg_scalar_lo(x.h), expneg_scalar_hi(xl));
}

inline void sincos_small_nonneg(I x, I& s_out, I& c_out) {
  require(x.l >= 0.0 && x.h <= 1.60, "sincos_small_nonneg range");
  I x2 = sq(x), sp = x, sf(1.0), ssum = x;
  for (int k = 1; k <= 10; ++k) {
    sp = sp * x2; sf = sf * I(double(2 * k)) * I(double(2 * k + 1));
    I term = sp / sf;
    ssum = (k % 2 == 1) ? (ssum - term) : (ssum + term);
  }
  I srem = (sp * x2) / (sf * I(22.0) * I(23.0));
  s_out = I(std::max(0.0, sub_dn(ssum.l, srem.h)), std::min(1.0, add_up(ssum.h, srem.h)));

  I cp(1.0), cf(1.0), csum(1.0);
  for (int k = 1; k <= 10; ++k) {
    cp = cp * x2; cf = cf * I(double(2 * k - 1)) * I(double(2 * k));
    I term = cp / cf;
    csum = (k % 2 == 1) ? (csum - term) : (csum + term);
  }
  I crem = (cp * x2) / (cf * I(21.0) * I(22.0));
  c_out = I(std::max(-1.0, sub_dn(csum.l, crem.h)), std::min(1.0, add_up(csum.h, crem.h)));
}

// ============================================================================
// 3. Recursive Univariate & Bivariate `JetT<N, T>` Taylor Algebras (`Jet4`, `BivJet44`)
// ============================================================================
template <int N, typename T = I>
struct JetT {
  std::array<T, N + 1> c{};
  JetT() = default;
  explicit JetT(T c0) { c[0] = c0; }
  template <typename U = T, typename = std::enable_if_t<!std::is_same_v<U, I>>>
  explicit JetT(I scalar_c0) { c[0] = T(scalar_c0); }
};

using Jet4 = JetT<4, I>;
using Jet5 = JetT<5, I>;
using Jet6 = JetT<6, I>;
using BivJet44 = JetT<4, Jet4>;

inline const I& c0_ref(const I& x) { return x; }
template <int N, typename T> inline const I& c0_ref(const JetT<N, T>& x) { return c0_ref(x.c[0]); }
inline I& c0_mut(I& x) { return x; }
template <int N, typename T> inline I& c0_mut(JetT<N, T>& x) { return c0_mut(x.c[0]); }

template <int N>
inline JetT<N, I> jet_var(I x0) { JetT<N, I> r; r.c[0] = x0; if constexpr (N >= 1) r.c[1] = I(1.0); return r; }
inline Jet4 jet4_var(I x0) { return jet_var<4>(x0); }
inline Jet6 jet6_var(I x0) { return jet_var<6>(x0); }
// Lift a primary variable (order-4 in rho or w) into JetT<4, JetT<NR, I>> (constant wrt r_*):
template <int NR>
inline JetT<4, JetT<NR, I>> biv_from_prim_r(const Jet4& p) {
  JetT<4, JetT<NR, I>> r;
  for (int i = 0; i <= 4; ++i) r.c[size_t(i)] = JetT<NR, I>(p.c[size_t(i)]);
  return r;
}
// Lift an r_*-jet into JetT<4, JetT<NR, I>> (constant wrt primary variable rho or w):
template <int NR>
inline JetT<4, JetT<NR, I>> biv_from_rs_r(const JetT<NR, I>& a) {
  JetT<4, JetT<NR, I>> r;
  r.c[0] = a;
  return r;
}

template <int N, typename T>
inline JetT<N, T> operator+(const JetT<N, T>& a, const JetT<N, T>& b) {
  JetT<N, T> r; for (int k = 0; k <= N; ++k) r.c[size_t(k)] = a.c[size_t(k)] + b.c[size_t(k)]; return r;
}
template <int N, typename T>
inline JetT<N, T> operator-(const JetT<N, T>& a, const JetT<N, T>& b) {
  JetT<N, T> r; for (int k = 0; k <= N; ++k) r.c[size_t(k)] = a.c[size_t(k)] - b.c[size_t(k)]; return r;
}
template <int N, typename T>
inline JetT<N, T> operator-(const JetT<N, T>& a) {
  JetT<N, T> r; for (int k = 0; k <= N; ++k) r.c[size_t(k)] = -a.c[size_t(k)]; return r;
}
template <int N, typename T>
inline JetT<N, T> operator*(const JetT<N, T>& a, const JetT<N, T>& b) {
  JetT<N, T> r;
  for (int k = 0; k <= N; ++k) {
    T s{};
    for (int j = 0; j <= k; ++j) s = s + a.c[size_t(j)] * b.c[size_t(k - j)];
    r.c[size_t(k)] = s;
  }
  return r;
}
template <int N, typename T>
inline JetT<N, T> operator*(I a, const JetT<N, T>& b) {
  JetT<N, T> r; for (int k = 0; k <= N; ++k) r.c[size_t(k)] = a * b.c[size_t(k)]; return r;
}
template <int N, typename T>
inline JetT<N, T> operator*(const JetT<N, T>& a, I b) { return b * a; }

inline I sq_t(const I& a) { return sq(a); }
template <int N, typename T>
inline JetT<N, T> sq_t(const JetT<N, T>& a) {
  JetT<N, T> r;
  for (int k = 0; k <= N; ++k) {
    T s{};
    for (int j = 0; 2 * j < k; ++j) s = s + a.c[size_t(j)] * a.c[size_t(k - j)];
    s = I(2.0) * s;
    if (k % 2 == 0) s = s + sq_t(a.c[size_t(k / 2)]);
    r.c[size_t(k)] = s;
  }
  return r;
}

inline I inv_t(const I& b) { return inv_pos(b); }
template <int N, typename T>
inline JetT<N, T> inv_t(const JetT<N, T>& g) {
  require(c0_ref(g).l > 0.0, "inv_t requires c0.l > 0");
  JetT<N, T> r;
  T inv0 = inv_t(g.c[0]);
  r.c[0] = inv0;
  for (int k = 1; k <= N; ++k) {
    T s{};
    for (int j = 1; j <= k; ++j) s = s + g.c[size_t(j)] * r.c[size_t(k - j)];
    r.c[size_t(k)] = -(s * inv0);
  }
  return r;
}

inline I sqrt_t(const I& a) { return sqrti(a); }
template <int N, typename T>
inline JetT<N, T> sqrt_t(const JetT<N, T>& g) {
  require(c0_ref(g).l > 0.0, "sqrt_t requires c0.l > 0");
  JetT<N, T> f;
  f.c[0] = sqrt_t(g.c[0]);
  T inv2f0 = inv_t(I(2.0) * f.c[0]);
  for (int k = 1; k <= N; ++k) {
    T s{};
    for (int j = 1; j < k; ++j) s = s + f.c[size_t(j)] * f.c[size_t(k - j)];
    f.c[size_t(k)] = (g.c[size_t(k)] - s) * inv2f0;
  }
  return f;
}

template <int N, typename T>
inline JetT<N, T> invsqrt_t(const JetT<N, T>& g) { return inv_t(sqrt_t(g)); }

inline I expneg_t(const I& a) { return expneg(a); }
template <int N, typename T>
inline JetT<N, T> expneg_t(const JetT<N, T>& g) {
  JetT<N, T> r;
  r.c[0] = expneg_t(g.c[0]);
  for (int k = 1; k <= N; ++k) {
    T s{};
    for (int j = 1; j <= k; ++j) s = s + I(double(j)) * g.c[size_t(j)] * r.c[size_t(k - j)];
    r.c[size_t(k)] = -(s * rat_i(1, k));
  }
  return r;
}

// ============================================================================
// 4. Outward Enclosure of `g_c` (`c = r^2`) and Startup L^1(dc) Conservation Check
// ============================================================================
inline I eval_gc_from_c_iv(I c_iv) {
  require(c_iv.l >= 0.0, "eval_gc_from_c_iv requires c >= 0");
  const I pi_v = verified_pi();
  const I four_over_rtpi = I(4.0) / sqrti(pi_v);
  const I r_iv = sqrti(c_iv);
  const I exp_mc = expneg(c_iv);
  const I sqrt35 = sqrti(rat_i(3, 5));
  const I w_gl[3] = {rat_i(5, 9), rat_i(8, 9), rat_i(5, 9)};
  const I c8_175 = rat_i(8, 175);

  I acc(0.0);
  const int NP = 256; // width 1/32 on [0, 8]
  for (int i = 0; i < NP; ++i) {
    double a = double(i) / 32.0, b = double(i + 1) / 32.0;
    I um(0.5 * (a + b)), du(0.5 * (b - a));
    I du2 = sq(du), du7 = du * du2 * sq(du2);
    I ubox(a, b);
    I uq[3] = {um - du * sqrt35, um, um + du * sqrt35};
    uq[0].l = std::max(0.0, uq[0].l);
    I gl(0.0);
    for (int q = 0; q < 3; ++q) {
      I u2 = sq(uq[q]);
      gl = gl + w_gl[q] * (u2 * expneg(u2 + I(2.0) * r_iv * uq[q]));
    }
    Jet6 uj = jet6_var(ubox);
    Jet6 fj = sq_t(uj) * expneg_t(sq_t(uj) + (I(2.0) * r_iv) * uj);
    double rem = (c8_175 * du7 * I(fj.c[6].abs_hi())).h;
    acc = acc + du * gl + I(-rem, rem);
  }
  double tail_hi = (I(4.5) * expneg(I(64.0) + I(16.0) * r_iv)).h;
  acc = acc + I(0.0, tail_hi);
  I res = four_over_rtpi * exp_mc * acc;
  res.l = std::max(0.0, res.l);
  res.h = std::min(1.0, res.h);
  return res;
}

inline void verify_gc_l1_conservation() {
  // Verify int_0^infty g_c dc = 1/4 by midpoint + monotone bounds on [0, 14] + tail:
  I sum_lo(0.0), sum_hi(0.0);
  const int N = 896; // step 1/64 on [0, 14]
  I prev = eval_gc_from_c_iv(I(0.0));
  require(prev.l <= 1.0 && prev.h >= 1.0, "g_0 == 1 check");
  const I dc = rat_i(1, 64);
  for (int k = 1; k <= N; ++k) {
    I cur = eval_gc_from_c_iv(rat_i(k, 64));
    // g_c is strictly decreasing in c >= 0:
    sum_lo = sum_lo + dc * I(cur.l);
    sum_hi = sum_hi + dc * I(prev.h);
    prev = cur;
  }
  // For c >= 14: g_c <= (1 + 2c) e^{-c} => int_{14}^infty (1 + 2c) e^{-c} dc = 31 e^{-14} < 3e-5:
  I tail = I(31.0) * expneg(I(14.0));
  sum_hi = sum_hi + I(tail.h);
  require(sum_lo.l < 0.25 && sum_hi.h > 0.25 && (sum_hi.h - sum_lo.l) < 0.02,
          "L^1(dc) conservation int_0^inf g_c dc == 1/4 self-test failed");
}

// ============================================================================
// 5. Shifted-Polar `Jet<4>` + `2x2` Gauss-Legendre `BivJet44` Engine
// ============================================================================
struct ClosedRowSpec {
  const char* tag;
  const char* piece_id;
  int64_t ta_6, tb_6;
  int64_t l_i, beta_i, bA_i, bB_i, nu5_i;
  uint64_t cstar_m; int cstar_e;
  uint64_t mu5_m;   int mu5_e;
  uint64_t lrem_m;  int lrem_e;
  uint64_t gms_m;   int gms_e; // Landed JCLODD Gamma_MS_hi_dy for live cross-comparison
};

static constexpr std::array<ClosedRowSpec, 14> CLOSED_14 = {{
  {"0.8300", "P14", 824892, 834936, 820028, 143523, -83211, -46721, 18236, 1559247654643507ull, -50, 8723795457961744ull, -54, 8671179362852783ull, -48, 7328810173755021ull, -46},
  {"0.8400", "P15", 834936, 841205, 835281, 149179, -85281, -47798, 19487, 3175807540986453ull, -51, 4592222263863992ull, -51, 8360853757026789ull, -48, 3573711401503577ull, -45},
  {"0.8425", "P16", 841205, 843712, 839136, 150619, -85812, -48072, 19810, 1595206493109495ull, -50, 4628910748853990ull, -51, 8259096942459828ull, -48, 7105288218831671ull, -46},
  {"0.8450", "P17", 843712, 846219, 842992, 152059, -86344, -48346, 20138,  200316621617053ull, -47, 4795352274564642ull, -51, 8158310272077456ull, -48, 1766134873566873ull, -44},
  {"0.8475", "P18", 846219, 848723, 846873, 153512, -86871, -48621, 20471, 1609928861906023ull, -50, 4587661018577340ull, -51, 8058758075430615ull, -48,  877938007754347ull, -43},
  {"0.8500", "P19", 848723, 851232, 850748, 154978, -87396, -48897, 20804, 6469340676266865ull, -52, 4555530627933960ull, -51, 7962437274237063ull, -48, 6982843407304201ull, -46},
  {"0.8525", "P20", 851232, 853737, 854653, 156455, -87929, -49177, 21143, 3249641645335009ull, -51, 4648848732697870ull, -51, 7866308478389597ull, -48, 3471775646039825ull, -45},
  {"0.8550", "P21", 853737, 857495, 858557, 157933, -88462, -49456, 21487, 6529306059083571ull, -52, 4678944146968792ull, -51, 7771323763728575ull, -48, 6905398720191139ull, -46},
  {"0.8600", "P22", 857495, 862498, 866425, 160923, -89567, -50019, 22190, 1647519817878901ull, -50, 4834869689259962ull, -51, 7583517548886826ull, -48, 3417183735279855ull, -45},
  {"0.8650", "P23", 862498, 867501, 874335, 163953, -90649, -50589, 22909, 6651533507321109ull, -52, 4640797048446218ull, -51, 7402352088864147ull, -48, 6763566725781761ull, -46},
  {"0.8700", "P24", 867501, 872505, 882296, 167021, -91756, -51166, 23646,  104902239806931ull, -46, 4972484100675206ull, -51, 7225472871658299ull, -48, 6697712022343303ull, -46},
  {"0.8750", "P25", 872505, 877504, 890308, 170127, -92864, -51748, 24401, 3388357258872083ull, -51, 4604866262010384ull, -51, 7053409538077563ull, -48, 3317052283283879ull, -45},
  {"0.8800", "P26", 877504, 882990, 898376, 173273, -93998, -52337, 25175, 3420248603127369ull, -51, 4570878400972898ull, -51, 6885244123974704ull, -48,  410950424350717ull, -42},
  {"0.8860", "P27", 882990, 886227, 908023, 177340, -94778, -52697, 26172, 6917242801248449ull, -52, 4982306264797178ull, -51, 6728796960502361ull, -48, 6419528151892071ull, -46}
}};

struct ShiftedRowCtx {
  I pi_v, sqrt2, sqrt3, inv_sqrt2, inv_sqrt3, inv_sqrt6, inv_sqrt12;
  I e1, eta, p1, p2;
  I l, beta, bA, bB, nu5;
  I alp, gamB, a0, a2, d2, c0, c1, c2, k_q;
  bool is_conj_k;

  ShiftedRowCtx(int64_t l_i, int64_t beta_i, int64_t bA_i, int64_t bB_i, int64_t nu5_i, bool conj_k = false)
      : is_conj_k(conj_k) {
    pi_v = verified_pi();
    sqrt2 = sqrti(I(2.0)); sqrt3 = sqrti(I(3.0));
    inv_sqrt2 = inv_pos(sqrt2);
    inv_sqrt3 = inv_pos(sqrt3);
    inv_sqrt6 = inv_pos(sqrti(I(6.0)));
    inv_sqrt12 = inv_pos(sqrti(I(12.0)));
    e1 = rat_i(4, 5); eta = rat_i(341, 2500);
    p1 = rat_i(5, 4); p2 = rat_i(2500, 341);
    l = rat_i(l_i, 1000000); beta = rat_i(beta_i, 1000000);
    bA = rat_i(bA_i, 1000000); bB = rat_i(bB_i, 1000000); nu5 = rat_i(nu5_i, 1000000);
    alp = -bA; gamB = (-bB) * inv_sqrt2;
    a0 = I(1.0) + bA; a2 = alp + gamB; d2 = alp - gamB;
    c0 = l - I(2.0) * beta + sqrt3 * nu5;
    c1 = beta - sqrt3 * nu5;
    c2 = nu5 * inv_sqrt12;
    k_q = p1 - (sq(bA) + sq(bB)) * p2;
    if (is_conj_k) {
      require(a0.l == 1.0 && a2.h == 0.0 && d2.h == 0.0 && c0.l > 0.5 && c1.l > 0.1 && c2.h == 0.0,
              "Conjecture K ShiftedRowCtx check");
    } else {
      require(a0.l > 0.8 && a2.l > 0.05 && d2.l > 0.03 && c0.l > 0.4 && c1.l > 0.1 && c2.l > 0.0 && k_q.l > 1.1,
              "Degree-5 ShiftedRowCtx positivity");
    }
  }

  I g_eval(I T) const { return c0 + c1 * T + c2 * sq(T); }
  I psi_map(I r) const { I T = sq(r); return (r * g_eval(T)) / (a0 + a2 * T); }
  I psit_map(I r) const { I T = sq(r); return (r * g_eval(T)) / (a0 + d2 * T); }
};

// Encloses JetT<NR, I> wrt r_* of G_m(psi(r_*)) (m = 0..4) and Psi_5(psi(r_*)) (m = 5)
// on [ra, rb] via shifted polar z = -r_* + rho e^{i phi} with 2x2 Gauss-Legendre + JetT<4, JetT<NR, I>> Peano remainder:
template <int NR>
inline bool eval_shifted_g6_jet_ord(const ShiftedRowCtx& rw, double ra, double rb, int NW, double h_rho_base,
                                    std::array<JetT<NR, I>, 6>& out_g6_j, JetT<NR, I>& out_s_j) {
  using JetR = JetT<NR, I>;
  using BivR = JetT<4, JetR>;
  const I two_over_pi = I(2.0) / rw.pi_v;
  const double rho_max = double(iceil_i64(rb + 9.0));
  std::vector<double> rho_edges;
  for (double cur = 0.0; cur < rho_max - 1e-12; ) {
    rho_edges.push_back(cur);
    bool near_zero = (cur < 1.5 - 1e-12);
    bool near_orig = (cur > ra - 2.5 - 1e-12 && cur < rb + 2.5 - 1e-12);
    bool mid_orig  = (cur > ra - 4.5 - 1e-12 && cur < rb + 4.5 - 1e-12);
    double st = (near_zero || near_orig) ? h_rho_base
              : (mid_orig ? (2.0 * h_rho_base) : std::min(0.5, 4.0 * h_rho_base));
    cur = std::min(rho_max, cur + st);
  }
  rho_edges.push_back(rho_max);

  struct WCell {
    double w0, w1;
    I cp_q[2], sv_q[2], jac_q[2]; // at 2 GL nodes in w
    I cp_b, sv_b, jac_b;
    BivR cp_dw, sv_dw, jac_dw;
  };
  auto make_wc = [&](double w0, double w1) -> WCell {
    WCell wc{};
    wc.w0 = w0; wc.w1 = w1;
    I wm = I(0.5) * (I(w0) + I(w1)), dw = I(0.5) * (I(w1) - I(w0));
    I wq[2] = {wm - dw * rw.inv_sqrt3, wm + dw * rw.inv_sqrt3};
    wq[0].l = std::max(w0, wq[0].l); wq[0].h = std::min(w1, wq[0].h);
    wq[1].l = std::max(w0, wq[1].l); wq[1].h = std::min(w1, wq[1].h);
    for (int q = 0; q < 2; ++q) {
      I w2 = sq(wq[q]), inv1 = inv_pos(I(1.0) + w2);
      I cp = (I(1.0) - w2) * inv1; cp.l = std::max(0.0, cp.l); cp.h = std::min(1.0, cp.h);
      I sv = I(2.0) * wq[q] * inv1; sv.l = std::max(0.0, sv.l); sv.h = std::min(1.0, sv.h);
      wc.cp_q[q] = cp; wc.sv_q[q] = sv; wc.jac_q[q] = two_over_pi * (I(2.0) * inv1);
    }
    I wb(w0, w1), wb2 = sq(wb), invb = inv_pos(I(1.0) + wb2);
    wc.cp_b = (I(1.0) - wb2) * invb; wc.cp_b.l = std::max(0.0, wc.cp_b.l); wc.cp_b.h = std::min(1.0, wc.cp_b.h);
    wc.sv_b = I(2.0) * wb * invb;    wc.sv_b.l = std::max(0.0, wc.sv_b.l); wc.sv_b.h = std::min(1.0, wc.sv_b.h);
    wc.jac_b = two_over_pi * (I(2.0) * invb);

    Jet4 wj = jet4_var(wb), wj2 = sq_t(wj), invj = inv_t(Jet4(I(1.0)) + wj2);
    wc.cp_dw = biv_from_prim_r<NR>((Jet4(I(1.0)) - wj2) * invj);
    wc.sv_dw = biv_from_prim_r<NR>(I(2.0) * (wj * invj));
    wc.jac_dw = biv_from_prim_r<NR>(two_over_pi * (I(2.0) * invj));
    return wc;
  };

  std::vector<WCell> wcells(static_cast<size_t>(NW));
  for (int j = 0; j < NW; ++j) {
    double w0 = double(j) / double(NW), w1 = double(j + 1) / double(NW);
    wcells[size_t(j)] = make_wc(w0, w1);
  }

  auto eval_ker = [&](const auto& rho_v, const auto& cp_v, const auto& sv_v, const auto& jac_v,
                      const auto& rs_v, const auto& rs2_v, const auto& grs_v,
                      const auto& inv_den_v, const auto& s_v, auto& out_dots) -> bool {
    using J = std::decay_t<decltype(rho_v)>;
    J zx = rho_v * cp_v - rs_v, zy = rho_v * sv_v;
    J T = sq_t(zx) + sq_t(zy);
    c0_mut(T).l = std::max(0.0, c0_ref(T).l);
    J gT = J(rw.c0) + rw.c1 * T + rw.c2 * sq_t(T);
    J dc = (I(2.0) * rs_v) * cp_v - rho_v;
    J num_re = rs_v * dc * (rw.a0 * (J(rw.c1) + rw.c2 * (T + rs2_v)) + rw.a2 * (rw.c2 * (rs2_v * T) - J(rw.c0)))
             - (I(2.0) * rw.gamB) * (rs_v * grs_v) * (rho_v * sq_t(sv_v));
    J At_re = cp_v * gT + num_re * inv_den_v;
    J At_im = sv_v * (gT + (I(2.0) * rw.gamB) * (s_v * zx));
    if (c0_ref(rho_v).l > 0.0) {
      I inv_rho = inv_pos(c0_ref(rho_v));
      I apos_re = (c0_ref(zx) * c0_ref(gT) + c0_ref(s_v) * (rw.a0 + rw.a2 * sq(c0_ref(zx)) + rw.d2 * sq(c0_ref(zy)))) * inv_rho;
      double lo_r = std::max(c0_ref(At_re).l, apos_re.l), hi_r = std::min(c0_ref(At_re).h, apos_re.h);
      if (lo_r <= hi_r) c0_mut(At_re) = I(lo_r, hi_r);
      if (c0_ref(zx).h < 0.0) {
        I az = -c0_ref(zx), az2 = sq(az);
        I mon_re = ((rw.a0 + rw.a2 * az2) * (c0_ref(s_v) - rw.psi_map(az))
                  + sq(c0_ref(zy)) * (c0_ref(s_v) * rw.d2 + c0_ref(zx) * (rw.c1 + rw.c2 * (c0_ref(T) + az2)))) * inv_rho;
        double lo_m = std::max(c0_ref(At_re).l, mon_re.l), hi_m = std::min(c0_ref(At_re).h, mon_re.h);
        if (lo_m <= hi_m) c0_mut(At_re) = I(lo_m, hi_m);
      }
    }
    J At_n2 = sq_t(At_re) + sq_t(At_im);
    if (c0_ref(At_n2).l <= 0.0) return false;
    J abs_At = sqrt_t(At_n2);
    J inv_At = inv_t(abs_At);
    J ph_re = At_re * inv_At, ph_im = At_im * inv_At;
    J wt_j = (I(2.0) * (jac_v * rho_v)) * expneg_t(T);
    J z2_re = sq_t(zx) - sq_t(zy), z2_im = I(2.0) * (zx * zy);
    J z3_re = zx * z2_re - zy * z2_im, z3_im = zx * z2_im + zy * z2_re;
    J e21_f = (T - J(I(2.0))) * rw.inv_sqrt2;
    J em_re[5] = {zx, zx, zx * e21_f, zx * e21_f, z3_re * rw.inv_sqrt6};
    J em_im[5] = {zy, -zy, zy * e21_f, -(zy * e21_f), z3_im * rw.inv_sqrt6};
    for (int m = 0; m < 5; ++m) out_dots[size_t(m)] = wt_j * (em_re[m] * ph_re + em_im[m] * ph_im);
    out_dots[5] = wt_j * (rho_v * abs_At); // 2 E_{z_1}[|A_+(z_1; s)|]
    return true;
  };

  I r_box(ra, rb);
  JetR rs = jet_var<NR>(r_box), rs2 = sq_t(rs);
  JetR grs = JetR(rw.c0) + rw.c1 * rs2 + rw.c2 * sq_t(rs2);
  JetR inv_den_rs = inv_t(JetR(rw.a0) + rw.a2 * rs2);
  out_s_j = (rs * grs) * inv_den_rs;

  BivR rs_bv = biv_from_rs_r<NR>(rs), rs2_bv = biv_from_rs_r<NR>(rs2);
  BivR grs_bv = biv_from_rs_r<NR>(grs), inv_den_bv = biv_from_rs_r<NR>(inv_den_rs);
  BivR s_val_bv = biv_from_rs_r<NR>(out_s_j);

  for (int m = 0; m < 6; ++m) out_g6_j[size_t(m)] = JetR(I(0.0));
  struct CJob { double r0, r1, w0, w1, sgn; int depth, pre_j; };
  std::vector<CJob> cstack;
  const I c4_45 = rat_i(4, 45);

  for (size_t ir = 0; ir + 1 < rho_edges.size(); ++ir) {
    for (int jw = 0; jw < NW; ++jw) {
      for (double sgn : {+1.0, -1.0}) {
        cstack.push_back({rho_edges[ir], rho_edges[ir + 1], double(jw) / double(NW), double(jw + 1) / double(NW), sgn, 0, jw});
        while (!cstack.empty()) {
          CJob cj = cstack.back(); cstack.pop_back();
          I rbox_c(cj.r0, cj.r1), rm = I(0.5) * (I(cj.r0) + I(cj.r1));
          I dr_iv = I(0.5) * (I(cj.r1) - I(cj.r0)), dw_iv = I(0.5) * (I(cj.w1) - I(cj.w0));
          I rq[2] = {rm - dr_iv * rw.inv_sqrt3, rm + dr_iv * rw.inv_sqrt3};
          rq[0].l = std::max(cj.r0, rq[0].l); rq[0].h = std::min(cj.r1, rq[0].h);
          rq[1].l = std::max(cj.r0, rq[1].l); rq[1].h = std::min(cj.r1, rq[1].h);
          I quarter_vol = dr_iv * dw_iv;
          I vol = I(4.0) * quarter_vol;
          WCell wc_loc;
          const WCell& wc = (cj.pre_j >= 0) ? wcells[size_t(cj.pre_j)] : (wc_loc = make_wc(cj.w0, cj.w1));

          std::array<BivR, 6> dr_dots, dw_dots;
          BivR rho_dr = biv_from_prim_r<NR>(jet4_var(rbox_c));
          BivR rho_box_bv = BivR(rbox_c);
          bool ok =
              eval_ker(rho_dr, BivR(I(cj.sgn) * wc.cp_b), BivR(wc.sv_b), BivR(wc.jac_b),
                       rs_bv, rs2_bv, grs_bv, inv_den_bv, s_val_bv, dr_dots) &&
              eval_ker(rho_box_bv, I(cj.sgn) * wc.cp_dw, wc.sv_dw, wc.jac_dw,
                       rs_bv, rs2_bv, grs_bv, inv_den_bv, s_val_bv, dw_dots);
          std::array<JetR, 6> gl_sum{};
          if (ok) {
            for (int m = 0; m < 6; ++m) gl_sum[size_t(m)] = JetR(I(0.0));
            for (int qr = 0; qr < 2 && ok; ++qr) {
              for (int qw = 0; qw < 2 && ok; ++qw) {
                std::array<JetR, 6> nd;
                ok = eval_ker(JetR(rq[qr]), JetR(I(cj.sgn) * wc.cp_q[qw]), JetR(wc.sv_q[qw]), JetR(wc.jac_q[qw]),
                              rs, rs2, grs, inv_den_rs, out_s_j, nd);
                if (ok) {
                  for (int m = 0; m < 6; ++m) gl_sum[size_t(m)] = gl_sum[size_t(m)] + nd[size_t(m)];
                }
              }
            }
          }
          const double dr4_4_45 = (c4_45 * sq(sq(dr_iv))).h;
          const double dw4_4_45 = (c4_45 * sq(sq(dw_iv))).h;
          double errs[6][NR + 1];
          if (ok) {
            static constexpr double ORD_TOL[6] = {0.02, 0.05, 0.1, 0.25, 0.5, 2.0};
            for (int m = 0; m < 6 && ok; ++m) {
              for (int ord = 0; ord <= NR; ++ord) {
                double err = add_up(mul_up(dr4_4_45, dr_dots[size_t(m)].c[4].c[size_t(ord)].abs_hi()),
                                    mul_up(dw4_4_45, dw_dots[size_t(m)].c[4].c[size_t(ord)].abs_hi()));
                errs[m][ord] = err;
                if (mul_up(vol.h, err) > ORD_TOL[ord]) { ok = false; break; }
              }
            }
          }
          if (!ok) {
            if (cj.depth >= 6) return false;
            double rm_c = 0.5 * (cj.r0 + cj.r1), wm_c = 0.5 * (cj.w0 + cj.w1);
            cstack.push_back({rm_c, cj.r1, wm_c, cj.w1, cj.sgn, cj.depth + 1, -1});
            cstack.push_back({rm_c, cj.r1, cj.w0, wm_c, cj.sgn, cj.depth + 1, -1});
            cstack.push_back({cj.r0, rm_c, wm_c, cj.w1, cj.sgn, cj.depth + 1, -1});
            cstack.push_back({cj.r0, rm_c, cj.w0, wm_c, cj.sgn, cj.depth + 1, -1});
            continue;
          }
          for (int m = 0; m < 6; ++m) {
            for (int ord = 0; ord <= NR; ++ord) {
              double err = errs[m][ord];
              out_g6_j[size_t(m)].c[size_t(ord)] =
                  out_g6_j[size_t(m)].c[size_t(ord)] + quarter_vol * gl_sum[size_t(m)].c[size_t(ord)] + vol * I(-err, err);
            }
          }
        }
      }
    }
  }
  I R_tail = I(rho_max) - I(rb);
  require(R_tail.l >= 8.5, "R_tail >= 8.5 in eval_shifted_g6_jet_ord");
  double tail_mag = (I(1e17) * expneg(sq(R_tail)) * sq(sq(I(rho_max)))).h;
  I sym_t(-tail_mag, tail_mag);
  for (int m = 0; m < 6; ++m)
    for (int ord = 0; ord <= NR; ++ord) out_g6_j[size_t(m)].c[size_t(ord)] = out_g6_j[size_t(m)].c[size_t(ord)] + sym_t;
  return true;
}

// Midpoint Jet4 + Box Jet5 Lagrange-Taylor tightener for r_* in [ra, rb]:
//   g_k(r_m + tau) = sum_{j=0}^{4-k} binom(k+j, k) g_{k+j}(r_m) tau^j + binom(5, k) g_5(xi_k) tau^{5-k}.
inline Jet4 tighten_jet4_from_mid4_box5(double ra, double rb, double rm, const Jet4& mid4, const Jet5& box5) {
  double d = std::max(sub_up(rb, rm), sub_up(rm, ra));
  I h(-d, d), h2 = sq(h), h3 = h * h2, h4 = sq(h2), h5 = h * h4;
  I t[5];
  t[0] = mid4.c[0] + mid4.c[1] * h + mid4.c[2] * h2 + mid4.c[3] * h3 + mid4.c[4] * h4 + box5.c[5] * h5;
  t[1] = mid4.c[1] + I(2.0) * mid4.c[2] * h + I(3.0) * mid4.c[3] * h2 + I(4.0) * mid4.c[4] * h3 + I(5.0) * box5.c[5] * h4;
  t[2] = mid4.c[2] + I(3.0) * mid4.c[3] * h + I(6.0) * mid4.c[4] * h2 + I(10.0) * box5.c[5] * h3;
  t[3] = mid4.c[3] + I(4.0) * mid4.c[4] * h + I(10.0) * box5.c[5] * h2;
  t[4] = mid4.c[4] + I(5.0) * box5.c[5] * h;
  Jet4 out{};
  for (int k = 0; k <= 4; ++k) {
    double lo = std::max(t[k].l, box5.c[size_t(k)].l);
    double hi = std::min(t[k].h, box5.c[size_t(k)].h);
    require(lo <= hi, "midpoint-box Jet5 Taylor consistency check failed");
    out.c[size_t(k)] = I(lo, hi);
  }
  return out;
}

inline bool eval_shifted_g6_jet4(const ShiftedRowCtx& rw, double ra, double rb, int NW, double h_rho_base,
                                 std::array<Jet4, 6>& out_g6_j4, Jet4& out_s_j4) {
  if (ra == rb) {
    return eval_shifted_g6_jet_ord<4>(rw, ra, rb, NW, h_rho_base, out_g6_j4, out_s_j4);
  }
  double rm = 0.5 * (ra + rb);
  std::array<Jet4, 6> g_mid4;
  Jet4 s_mid4;
  if (!eval_shifted_g6_jet_ord<4>(rw, rm, rm, NW, h_rho_base, g_mid4, s_mid4)) return false;
  std::array<Jet5, 6> g_box5;
  Jet5 s_box5;
  int nw_box = (rb <= 0.5) ? NW : std::max(16, NW - 2);
  double hr_box = (rb <= 0.5) ? h_rho_base : std::min(0.125, 2.0 * h_rho_base);
  if (!eval_shifted_g6_jet_ord<5>(rw, ra, rb, nw_box, hr_box, g_box5, s_box5)) return false;
  for (int m = 0; m < 6; ++m) {
    out_g6_j4[size_t(m)] = tighten_jet4_from_mid4_box5(ra, rb, rm, g_mid4[size_t(m)], g_box5[size_t(m)]);
  }
  out_s_j4 = tighten_jet4_from_mid4_box5(ra, rb, rm, s_mid4, s_box5);
  return true;
}

// Convert r_*-jets (g_1..g_4, s_1..s_4) into s-derivatives (F', F'', F''', F'''') via 4th-order triangular series reversion:
inline void rs_jet4_to_s_derivs(const Jet4& gj, const Jet4& sj, I& F1, I& F2, I& F3, I& F4) {
  require(sj.c[1].l > 0.0, "psi'(r_*) > 0 required in rs_jet4_to_s_derivs");
  I inv_s1 = inv_pos(sj.c[1]), inv_s1_2 = sq(inv_s1), inv_s1_3 = inv_s1 * inv_s1_2, inv_s1_4 = sq(inv_s1_2);
  I f1 = gj.c[1] * inv_s1;
  I f2 = (gj.c[2] - f1 * sj.c[2]) * inv_s1_2;
  I f3 = (gj.c[3] - f1 * sj.c[3] - I(2.0) * f2 * sj.c[1] * sj.c[2]) * inv_s1_3;
  I f4 = (gj.c[4] - f1 * sj.c[4] - f2 * (I(2.0) * sj.c[1] * sj.c[3] + sq(sj.c[2])) - I(3.0) * f3 * sq(sj.c[1]) * sj.c[2]) * inv_s1_4;
  F1 = f1;
  F2 = I(2.0) * f2;
  F3 = I(6.0) * f3;
  F4 = I(24.0) * f4;
}

struct SSlab {
  double s_lo, s_hi;
  std::array<I, 5> Phi1{};
  std::array<I, 5> Phi3{};
  I Phi_Psi3{};
  I Psi5_d4{};
};

inline double bstar_diag_hi(I h11, I h22) {
  I num = sq(h11 - h22) + I(2.0) * (sq(h11) + sq(h22));
  return sqrti(num * rat_i(1, 8)).h;
}

struct RowProfileTable {
  double s_tail_lo = 0.0;
  std::array<I, 5> g2_origin{};
  std::array<I, 5> g4_origin{};
  I psi5_0{}, psi5_d2_0{}, psi5_d4_0{};
  double psi5_d4_pos_max_hi = 0.0;
  double C_quad_ell_hi = 0.0;
  double sum_quad_hi = 0.0;
  double ms_h0_hi = 0.0, ms_h1_hi = 0.0;
  std::array<double, 5> Phi1_tail_abs_hi{};
  std::array<double, 5> Phi3_tail_abs_hi{};
  double Phi_Psi3_tail_abs_hi = 0.0;
  std::vector<SSlab> slabs; // sorted by s_lo, contiguous covering [0, s_tail_lo]
};

inline RowProfileTable build_row_profile_table(const ShiftedRowCtx& rw, const std::string& label,
                                               int inner_threads = 1, bool fine_origin = false) {
  RowProfileTable tab{};
  // 1. Exact r_* = 0 origin Jet<4> evaluation (even symmetry enforces g_1 = g_3 = 0, s_0 = s_2 = s_4 = 0):
  {
    std::array<Jet4, 6> g0;
    Jet4 s0;
    require(eval_shifted_g6_jet4(rw, 0.0, 0.0, 64, 1.0 / 64.0, g0, s0), "origin Jet4 failed on " + label);
    for (int m = 0; m < 6; ++m) {
      // Self-test odd derivatives at r_* = 0 contain 0:
      require(g0[size_t(m)].c[1].l <= 1e-6 && g0[size_t(m)].c[1].h >= -1e-6, "origin g1 symmetry self-test");
      require(g0[size_t(m)].c[3].l <= 1e-5 && g0[size_t(m)].c[3].h >= -1e-5, "origin g3 symmetry self-test");
      g0[size_t(m)].c[1] = I(0.0);
      g0[size_t(m)].c[3] = I(0.0);
    }
    s0.c[0] = I(0.0); s0.c[2] = I(0.0); s0.c[4] = I(0.0);
    for (int m = 0; m < 5; ++m) {
      I F1, F2, F3, F4;
      rs_jet4_to_s_derivs(g0[size_t(m)], s0, F1, F2, F3, F4);
      tab.g2_origin[size_t(m)] = rat_i(1, 2) * F2;
      tab.g4_origin[size_t(m)] = rat_i(1, 24) * F4;
    }
    {
      I P1, P2, P3, P4;
      rs_jet4_to_s_derivs(g0[5], s0, P1, P2, P3, P4);
      tab.psi5_0 = g0[5].c[0];
      tab.psi5_d2_0 = P2;
      tab.psi5_d4_0 = P4;
      require(P4.h < 0.0, "Psi_5^{(4)}(0) < 0 required on " + label);
      tab.psi5_d4_pos_max_hi = std::max(0.0, P4.h);
    }
    I c0_e = rat_i(3, 2) * sq(tab.g2_origin[0]);
    I c1_e = I(3.0)      * sq(tab.g2_origin[1]);
    I c2_e = rat_i(3, 4) * sq(tab.g2_origin[2]);
    I c34_e = rat_i(3, 2) * (sq(tab.g2_origin[3]) + sq(tab.g2_origin[4]));
    tab.C_quad_ell_hi = std::max({c0_e.h, c1_e.h, c2_e.h, c34_e.h});
    tab.sum_quad_hi = (c0_e + c1_e + c2_e + c34_e).h;
    tab.ms_h0_hi = mul_up(2.0, tab.g2_origin[0].abs_hi());
    tab.ms_h1_hi = mul_up(2.0, tab.g2_origin[1].abs_hi());
  }

  // 2. Origin neighborhood r_* in [0, 1/4] (64 slabs of width 1/256 when fine_origin, else 16 slabs of width 1/64):
  std::array<I, 5> F2_hull{}, F4_hull{};
  for (int m = 0; m < 5; ++m) {
    F2_hull[size_t(m)] = I(2.0) * tab.g2_origin[size_t(m)];
    F4_hull[size_t(m)] = I(24.0) * tab.g4_origin[size_t(m)];
  }
  I P4_hull = tab.psi5_d4_0;

  const int n_orig = fine_origin ? 64 : 16;
  const double orig_den = fine_origin ? 256.0 : 64.0;
  const int orig_nw = fine_origin ? 40 : 24;
  const double orig_hr = fine_origin ? (1.0 / 32.0) : (1.0 / 16.0);
  std::vector<std::array<Jet4, 6>> orig_gj(static_cast<size_t>(n_orig));
  std::vector<Jet4> orig_sj(static_cast<size_t>(n_orig));
  {
    int nt = std::max(1, std::min(n_orig, inner_threads));
    if (nt == 1) {
      for (int k = 0; k < n_orig; ++k) {
        require(eval_shifted_g6_jet4(rw, double(k) / orig_den, double(k + 1) / orig_den, orig_nw, orig_hr,
                                     orig_gj[size_t(k)], orig_sj[size_t(k)]),
                "origin slab Jet4 failed on " + label);
      }
    } else {
      std::mutex om;
      int next_k = 0;
      std::exception_ptr oexc = nullptr;
      std::vector<std::thread> ow;
      for (int t = 0; t < nt; ++t) {
        ow.emplace_back([&]() {
          try {
            enforce_fe_upward();
            while (true) {
              int k = 0;
              { std::lock_guard<std::mutex> lk(om); if (oexc || next_k >= n_orig) return; k = next_k++; }
              require(eval_shifted_g6_jet4(rw, double(k) / orig_den, double(k + 1) / orig_den, orig_nw, orig_hr,
                                           orig_gj[size_t(k)], orig_sj[size_t(k)]),
                      "origin slab Jet4 failed on " + label);
            }
          } catch (...) {
            std::lock_guard<std::mutex> lk(om);
            if (!oexc) oexc = std::current_exception();
          }
        });
      }
      for (auto& th : ow) th.join();
      if (oexc) std::rethrow_exception(oexc);
    }
  }

  for (int k = 0; k < n_orig; ++k) {
    double ra = double(k) / orig_den, rb = double(k + 1) / orig_den;
    const auto& gj = orig_gj[size_t(k)];
    const auto& sj = orig_sj[size_t(k)];
    I sa = rw.psi_map(I(ra)), sb = rw.psi_map(I(rb));
    I s_iv(sa.l, sb.h);
    SSlab sl{};
    sl.s_lo = (k == 0) ? 0.0 : sa.l;
    sl.s_hi = sb.h;
    for (int m = 0; m < 5; ++m) {
      I F1, F2, F3, F4;
      rs_jet4_to_s_derivs(gj[size_t(m)], sj, F1, F2, F3, F4);
      F2_hull[size_t(m)] = hull_i(F2_hull[size_t(m)], F2);
      F4_hull[size_t(m)] = hull_i(F4_hull[size_t(m)], F4);
      I F1_over_s = F2_hull[size_t(m)];
      I F3_over_s = F4_hull[size_t(m)];
      if (s_iv.l > 0.06) {
        I d1 = F1 / s_iv, d3 = F3 / s_iv;
        if (std::max(F1_over_s.l, d1.l) <= std::min(F1_over_s.h, d1.h))
          F1_over_s = I(std::max(F1_over_s.l, d1.l), std::min(F1_over_s.h, d1.h));
        if (std::max(F3_over_s.l, d3.l) <= std::min(F3_over_s.h, d3.h))
          F3_over_s = I(std::max(F3_over_s.l, d3.l), std::min(F3_over_s.h, d3.h));
      }
      if (m == 0 || m == 2) {
        sl.Phi1[size_t(m)] = I(3.0) * F1_over_s + I(5.0) * F2 + s_iv * F3;
        sl.Phi3[size_t(m)] = I(3.0) * F3_over_s + F4;
      } else {
        sl.Phi1[size_t(m)] = I(9.0) * F1_over_s + I(7.0) * F2 + s_iv * F3;
        sl.Phi3[size_t(m)] = I(5.0) * F3_over_s + F4;
      }
      if (rw.is_conj_k && m == 0) {
        tab.ms_h0_hi = std::max(tab.ms_h0_hi, bstar_diag_hi(F2, F1_over_s));
      } else if (rw.is_conj_k && m == 1) {
        I s2_iv = sq(s_iv);
        I B_r = -(I(2.0) * tab.g2_origin[1]) + rat_i(1, 6) * (F4_hull[1] - F4_hull[1]) * s2_iv;
        I C_r = I(2.0) * tab.g2_origin[1] + (rat_i(1, 3) * F4_hull[1] - rat_i(1, 12) * F4_hull[1]) * s2_iv;
        tab.ms_h1_hi = std::max({tab.ms_h1_hi, bstar_diag_hi(F2, B_r), C_r.abs_hi()});
      }
    }
    {
      I P1, P2, P3, P4;
      rs_jet4_to_s_derivs(gj[5], sj, P1, P2, P3, P4);
      P4_hull = hull_i(P4_hull, P4);
      I P3_over_s = P4_hull;
      if (s_iv.l > 0.06) {
        I dp3 = P3 / s_iv;
        if (std::max(P3_over_s.l, dp3.l) <= std::min(P3_over_s.h, dp3.h))
          P3_over_s = I(std::max(P3_over_s.l, dp3.l), std::min(P3_over_s.h, dp3.h));
      }
      sl.Phi_Psi3 = -(I(3.0) * P3_over_s + P4);
      sl.Psi5_d4 = P4;
      tab.psi5_d4_pos_max_hi = std::max(tab.psi5_d4_pos_max_hi, P4.h);
    }
    tab.slabs.push_back(sl);
  }

  // 3. Adaptive dyadic slabs covering r_* in [0.25, 16.0]:
  struct RJob { double a, b; int nw; double hr; };
  std::vector<RJob> init_jobs;
  for (int i = 0; i < 40; ++i) init_jobs.push_back({0.25 + 0.03125 * i, 0.25 + 0.03125 * (i + 1), 22, 0.0625});
  for (int i = 0; i < 40; ++i) init_jobs.push_back({1.5 + 0.0625 * i,   1.5 + 0.0625 * (i + 1),   20, 0.0625});
  for (int i = 0; i < 32; ++i) init_jobs.push_back({4.0 + 0.125 * i,    4.0 + 0.125 * (i + 1),    18, 0.125});
  for (int i = 0; i < 64; ++i) init_jobs.push_back({8.0 + 0.125 * i,    8.0 + 0.125 * (i + 1),    18, 0.125});

  struct JobOut {
    std::vector<SSlab> slabs;
    double p4_max = 0.0, h0_max = 0.0, h1_max = 0.0;
  };
  std::vector<JobOut> job_outs(init_jobs.size());
  auto run_one_init_job = [&](size_t jidx) {
    JobOut jo{};
    std::vector<RJob> st = {init_jobs[jidx]};
    while (!st.empty()) {
      RJob jb = st.back(); st.pop_back();
      std::array<Jet4, 6> gj;
      Jet4 sj;
      if (!eval_shifted_g6_jet4(rw, jb.a, jb.b, jb.nw, jb.hr, gj, sj) || sj.c[1].l <= 0.05) {
        require(jb.b - jb.a > 1.0 / 512.0, "Jet4 slab subdivision limit on " + label);
        double mid = 0.5 * (jb.a + jb.b);
        st.push_back({mid, jb.b, std::min(40, jb.nw + 4), std::max(1.0 / 32.0, jb.hr * 0.5)});
        st.push_back({jb.a, mid, std::min(40, jb.nw + 4), std::max(1.0 / 32.0, jb.hr * 0.5)});
        continue;
      }
      I sa = rw.psi_map(I(jb.a)), sb = rw.psi_map(I(jb.b));
      require(sa.l > 0.08, "sa.l > 0.08 on r_* >= 0.25");
      I s_iv(sa.l, sb.h), inv_s = inv_pos(s_iv), inv_s2 = sq(inv_s);
      SSlab sl{};
      sl.s_lo = sa.l;
      sl.s_hi = sb.h;
      for (int m = 0; m < 5; ++m) {
        I F1, F2, F3, F4;
        rs_jet4_to_s_derivs(gj[size_t(m)], sj, F1, F2, F3, F4);
        if (m == 0 || m == 2) {
          sl.Phi1[size_t(m)] = I(3.0) * (F1 * inv_s) + I(5.0) * F2 + s_iv * F3;
          sl.Phi3[size_t(m)] = I(3.0) * (F3 * inv_s) + F4;
        } else {
          sl.Phi1[size_t(m)] = I(9.0) * (F1 * inv_s) + I(7.0) * F2 + s_iv * F3;
          sl.Phi3[size_t(m)] = I(5.0) * (F3 * inv_s) + F4;
        }
        if (rw.is_conj_k && m == 0) {
          jo.h0_max = std::max(jo.h0_max, bstar_diag_hi(F2, F1 * inv_s));
        } else if (rw.is_conj_k && m == 1) {
          I Fm = gj[1].c[0];
          I B_r = F1 * inv_s - I(4.0) * (Fm * inv_s2);
          I C_r = I(2.0) * (F1 * inv_s - Fm * inv_s2);
          jo.h1_max = std::max({jo.h1_max, bstar_diag_hi(F2, B_r), C_r.abs_hi()});
        }
      }
      {
        I P1, P2, P3, P4;
        rs_jet4_to_s_derivs(gj[5], sj, P1, P2, P3, P4);
        sl.Phi_Psi3 = -(I(3.0) * (P3 * inv_s) + P4);
        sl.Psi5_d4 = P4;
        jo.p4_max = std::max(jo.p4_max, P4.h);
      }
      jo.slabs.push_back(sl);
    }
    job_outs[jidx] = std::move(jo);
  };

  int nt_jobs = std::max(1, std::min(int(init_jobs.size()), inner_threads));
  if (nt_jobs == 1) {
    for (size_t jidx = 0; jidx < init_jobs.size(); ++jidx) run_one_init_job(jidx);
  } else {
    std::mutex jm;
    size_t next_j = 0;
    std::exception_ptr jexc = nullptr;
    std::vector<std::thread> jw;
    for (int t = 0; t < nt_jobs; ++t) {
      jw.emplace_back([&]() {
        try {
          enforce_fe_upward();
          while (true) {
            size_t jidx = 0;
            { std::lock_guard<std::mutex> lk(jm); if (jexc || next_j >= init_jobs.size()) return; jidx = next_j++; }
            run_one_init_job(jidx);
          }
        } catch (...) {
          std::lock_guard<std::mutex> lk(jm);
          if (!jexc) jexc = std::current_exception();
        }
      });
    }
    for (auto& th : jw) th.join();
    if (jexc) std::rethrow_exception(jexc);
  }

  for (auto& jo : job_outs) {
    tab.psi5_d4_pos_max_hi = std::max(tab.psi5_d4_pos_max_hi, jo.p4_max);
    tab.ms_h0_hi = std::max(tab.ms_h0_hi, jo.h0_max);
    tab.ms_h1_hi = std::max(tab.ms_h1_hi, jo.h1_max);
    for (const auto& sl : jo.slabs) tab.slabs.push_back(sl);
  }

  // Verify contiguous coverage of [0, s_tail_lo]:
  std::sort(tab.slabs.begin(), tab.slabs.end(), [](const SSlab& a, const SSlab& b) { return a.s_lo < b.s_lo; });
  require(!tab.slabs.empty() && tab.slabs.front().s_lo == 0.0, "slabs must start at s = 0");
  for (size_t i = 0; i + 1 < tab.slabs.size(); ++i) {
    require(tab.slabs[i + 1].s_lo <= tab.slabs[i].s_hi, "gap in s-slabs on " + label);
  }
  tab.s_tail_lo = rw.psi_map(I(16.0)).l;
  require(tab.slabs.back().s_hi >= tab.s_tail_lo && tab.s_tail_lo > 180.0, "s_tail_lo >= 180 coverage check");

  // 4. Analytical r_* >= 16.0 (s >= s_tail_lo) fixed-s0 bump tail caps:
  {
    // Verify (1/2) psi_j(r_0) - psit_j(r_0 / 2) > 0 for ALL r_0 >= 16.0 (T >= 256):
    if (rw.is_conj_k) {
      // psit(r_0/2) / psi(r_0) = (1/2)*(c0 + (1/4) c1 T) / (c0 + c1 T) <= 1/2:
      require(rw.c0.l > 0.0 && rw.c1.l > 0.0, "Conjecture K tail ratio <= 1/2");
    } else {
      I q3 = (rw.c2 * rat_i(1, 16)) * (I(4.0) * rw.d2 - rw.a2);
      I q2 = rat_i(15, 16) * rw.a0 * rw.c2 + rat_i(1, 4) * rw.c1 * (rw.d2 - rw.a2);
      I q1 = rat_i(3, 4) * rw.a0 * rw.c1 + rw.c0 * (rat_i(1, 4) * rw.d2 - rw.a2);
      require(q3.l > 0.0 && (q2 + I(256.0) * q3).l > 0.0 &&
              (q1 + I(256.0) * q2 + I(65536.0) * q3).l > 0.0,
              "r_0 >= 16 psit(r_0/2) <= (1/2) psi(r_0) polynomial positivity failed on " + label);
    }
    I s_t(tab.s_tail_lo);
    I M_t = rat_i(1, 2) * rw.a0 * s_t; // |A_+(z_1; s_0)| >= (1/2) a_0 s_0 on |z_1| <= r_0 / 2
    I inv_Mt = inv_pos(M_t), inv_st = inv_pos(s_t);
    // Exact moments E_{T~Exp(1)}[(3/2 + T + T^2) * (a0 + a2 T)^k] using E[T^p] = p!:
    auto mom_E_D = [&](int k) -> I {
      // Expand (a0 + a2 T)^k = sum_{j=0}^k binom(k, j) a0^{k-j} a2^j T^j
      static const int64_t fact[7] = {1, 1, 2, 6, 24, 120, 720};
      static const int64_t binom[5][5] = {{1,0,0,0,0},{1,1,0,0,0},{1,2,1,0,0},{1,3,3,1,0},{1,4,6,4,1}};
      I acc(0.0);
      for (int j = 0; j <= k; ++j) {
        I coef = I(double(binom[k][j]));
        for (int p = 0; p < k - j; ++p) coef = coef * rw.a0;
        for (int p = 0; p < j; ++p)     coef = coef * rw.a2;
        I m_j = rat_i(3, 2) * I(double(fact[j])) + I(double(fact[j + 1])) + I(double(fact[j + 2]));
        acc = acc + coef * m_j;
      }
      return acc;
    };
    I outer_eps = rat_i(1, 1000000); // conservative allowance >> 10^{-11} outer Gaussian tail e^{-60.75}
    I F1_t = I(2.0) * mom_E_D(1) * inv_Mt + outer_eps;
    I F2_t = I(6.0) * mom_E_D(2) * sq(inv_Mt) + outer_eps;
    I F3_t = I(34.0) * mom_E_D(3) * (inv_Mt * sq(inv_Mt)) + outer_eps;
    I F4_t = I(274.0) * mom_E_D(4) * sq(sq(inv_Mt)) + outer_eps;
    // Notice s_0 * |G_{m,in}'''(s_0)| <= 34 E[...] * s_0 / ((1/2) a0 s_0)^3, decreasing in s_0 >= s_t!
    I sF3_t = I(34.0) * mom_E_D(3) * (s_t * (inv_Mt * sq(inv_Mt))) + outer_eps;

    for (int m = 0; m < 5; ++m) {
      if (m == 0 || m == 2) {
        tab.Phi1_tail_abs_hi[size_t(m)] = (I(3.0) * (F1_t * inv_st) + I(5.0) * F2_t + sF3_t).h;
        tab.Phi3_tail_abs_hi[size_t(m)] = (I(3.0) * (F3_t * inv_st) + F4_t).h;
      } else {
        tab.Phi1_tail_abs_hi[size_t(m)] = (I(9.0) * (F1_t * inv_st) + I(7.0) * F2_t + sF3_t).h;
        tab.Phi3_tail_abs_hi[size_t(m)] = (I(5.0) * (F3_t * inv_st) + F4_t).h;
      }
    }
    // For Psi_5(s) = 2 E|A_+|: |Psi_5'''(s_0)| <= 6 E[|D|^3] / M^2, |Psi_5^{(4)}(s_0)| <= 34 E[|D|^4] / M^3:
    I P3_t = I(6.0) * mom_E_D(3) * sq(inv_Mt) + outer_eps;
    I P4_t = I(34.0) * mom_E_D(4) * (inv_Mt * sq(inv_Mt)) + outer_eps;
    tab.Phi_Psi3_tail_abs_hi = (I(3.0) * (P3_t * inv_st) + P4_t).h;
    tab.psi5_d4_pos_max_hi = std::max(tab.psi5_d4_pos_max_hi, P4_t.h);
  }
  return tab;
}

// Binary-search lookup of hull of Phi_{m,1}, Phi_{m,3}, Phi_{Psi,3} over s in [sa, sb]:
inline void lookup_s_hull(const RowProfileTable& tab, double sa, double sb,
                          std::array<I, 5>& out_p1, std::array<I, 5>& out_p3, I& out_ppsi3) {
  bool inited = false;
  auto merge = [&](const std::array<I, 5>& p1, const std::array<I, 5>& p3, I pp) {
    if (!inited) {
      out_p1 = p1; out_p3 = p3; out_ppsi3 = pp; inited = true;
    } else {
      for (int m = 0; m < 5; ++m) {
        out_p1[size_t(m)] = hull_i(out_p1[size_t(m)], p1[size_t(m)]);
        out_p3[size_t(m)] = hull_i(out_p3[size_t(m)], p3[size_t(m)]);
      }
      out_ppsi3 = hull_i(out_ppsi3, pp);
    }
  };
  if (sa <= tab.s_tail_lo) {
    // Find first slab with s_hi >= sa:
    size_t lo = 0, hi = tab.slabs.size();
    while (lo < hi) {
      size_t mid = lo + (hi - lo) / 2;
      if (tab.slabs[mid].s_hi < sa) lo = mid + 1;
      else hi = mid;
    }
    for (size_t idx = lo; idx < tab.slabs.size() && tab.slabs[idx].s_lo <= sb; ++idx) {
      merge(tab.slabs[idx].Phi1, tab.slabs[idx].Phi3, tab.slabs[idx].Phi_Psi3);
    }
  }
  if (sb >= tab.s_tail_lo) {
    std::array<I, 5> tp1{}, tp3{};
    for (int m = 0; m < 5; ++m) {
      double h1 = tab.Phi1_tail_abs_hi[size_t(m)], h3 = tab.Phi3_tail_abs_hi[size_t(m)];
      tp1[size_t(m)] = I(-h1, h1);
      tp3[size_t(m)] = I(-h3, h3);
    }
    double hp = tab.Phi_Psi3_tail_abs_hi;
    merge(tp1, tp3, I(-hp, hp));
  }
  require(inited, "lookup_s_hull empty range");
}

struct PsiPanelBank {
  static constexpr int N_PSI = 64;
  std::array<I, N_PSI> sin_iv{};
  std::array<I, N_PSI> w_sin1{}; // int_{\psi_q}^{\psi_{q+1}} \sin\psi d\psi = \cos\psi_q - \cos\psi_{q+1} >= 0
  std::array<I, N_PSI> w_sin3{}; // \sin^3(\psi) * \Delta\psi outward enclosure

  PsiPanelBank() {
    I half_pi = verified_pi() * rat_i(1, 2);
    I dpsi = half_pi * rat_i(1, N_PSI);
    std::array<I, N_PSI + 1> s_ed{}, c_ed{};
    for (int q = 0; q <= N_PSI; ++q) {
      if (q == 0) { s_ed[0] = I(0.0); c_ed[0] = I(1.0); }
      else if (q == N_PSI) { s_ed[N_PSI] = I(1.0); c_ed[N_PSI] = I(0.0); }
      else sincos_small_nonneg(half_pi * rat_i(q, N_PSI), s_ed[size_t(q)], c_ed[size_t(q)]);
    }
    for (int q = 0; q < N_PSI; ++q) {
      I si(s_ed[size_t(q)].l, s_ed[size_t(q + 1)].h);
      sin_iv[size_t(q)] = si;
      I w1 = c_ed[size_t(q)] - c_ed[size_t(q + 1)];
      w1.l = std::max(0.0, w1.l);
      w_sin1[size_t(q)] = w1;
      w_sin3[size_t(q)] = (si * sq(si)) * dpsi;
    }
  }
};

// Encloses I_{m,1}(A), I_{m,3}(A) (m=0..4) and J_Psi(A) = (1/8) int_0^{pi/2} sin^3(psi) Phi_{Psi,3}(A sin psi) dpsi
// across A in [Aa, Ab]:
inline void eval_A_slab(const RowProfileTable& tab, const PsiPanelBank& pbank, double Aa, double Ab,
                        std::array<I, 5>& out_I1, std::array<I, 5>& out_I3, I& out_JPsi) {
  for (int m = 0; m < 5; ++m) { out_I1[size_t(m)] = I(0.0); out_I3[size_t(m)] = I(0.0); }
  out_JPsi = I(0.0);
  I A_iv(Aa, Ab);
  for (int q = 0; q < PsiPanelBank::N_PSI; ++q) {
    I s_pan = A_iv * pbank.sin_iv[size_t(q)];
    std::array<I, 5> p1, p3;
    I ppsi3;
    lookup_s_hull(tab, s_pan.l, s_pan.h, p1, p3, ppsi3);
    for (int m = 0; m < 5; ++m) {
      out_I1[size_t(m)] = out_I1[size_t(m)] + pbank.w_sin1[size_t(q)] * p1[size_t(m)];
      out_I3[size_t(m)] = out_I3[size_t(m)] + pbank.w_sin3[size_t(q)] * p3[size_t(m)];
    }
    out_JPsi = out_JPsi + pbank.w_sin3[size_t(q)] * ppsi3;
  }
  for (int m = 0; m < 5; ++m) {
    out_I1[size_t(m)] = rat_i(1, 8) * out_I1[size_t(m)];
    out_I3[size_t(m)] = rat_i(1, 16) * out_I3[size_t(m)];
  }
  out_JPsi = rat_i(1, 8) * out_JPsi;
}

// ============================================================================
// 6. Theorem 1 & Theorem 2: 14-Row (`0.8300..0.8860`) Polarized Entropy Certification
// ============================================================================
struct RowEntropyResult {
  std::string tag, piece_id;
  int64_t ta_6 = 0, tb_6 = 0;
  double C_star_g80lc = 0.0;
  double mu5_lo_h8gen = 0.0;
  double L_rem_sq_hi_h8gen = 0.0;
  double Gamma_MS_hi_jclodd = 0.0;
  double u_cap_hi = 0.0;
  double room_lo = 0.0;
  std::array<I, 5> g2_origin{};
  double C_quad_ell_hi = 0.0;
  double sum_quad_hi = 0.0;
  double Gamma_ent_u0_hi = 0.0;
  double Gamma_ent_hi = 0.0;
  double J_psi_min_lo_050 = 0.0; // min_{A in [0, 0.50]} J_{Psi,j}(A) > 0 (Theorem 2)
  I psi5_0{}, psi5_d2_0{}, psi5_d4_0{};
  double psi5_d4_pos_max_hi = 0.0;
};

inline void certify_row_entropy(const ClosedRowSpec& sp, const PsiPanelBank& pbank,
                                RowEntropyResult& out, RowProfileTable* keep_tab = nullptr,
                                bool falsify_origin = false, bool falsify_deficit = false,
                                int inner_threads = 1) {
  out.tag = sp.tag; out.piece_id = sp.piece_id;
  out.ta_6 = sp.ta_6; out.tb_6 = sp.tb_6;
  out.C_star_g80lc = from_dyadic_nonneg(sp.cstar_m, sp.cstar_e);
  out.mu5_lo_h8gen = from_dyadic_nonneg(sp.mu5_m, sp.mu5_e);
  out.L_rem_sq_hi_h8gen = from_dyadic_nonneg(sp.lrem_m, sp.lrem_e);
  out.Gamma_MS_hi_jclodd = from_dyadic_nonneg(sp.gms_m, sp.gms_e);

  ShiftedRowCtx rw(sp.l_i, sp.beta_i, sp.bA_i, sp.bB_i, sp.nu5_i, false);
  const I tau = rat_i(1000, 1403);
  const I ta = rat_i(sp.ta_6, 1000000), tb = rat_i(sp.tb_6, 1000000);
  const I C_star(out.C_star_g80lc);
  I val_a = sq(ta) - I(2.0) * rw.l * ta + C_star;
  I val_b = sq(tb) - I(2.0) * rw.l * tb + C_star;
  out.room_lo = sub_dn(tau.l, std::max(val_a.h, val_b.h));
  require(out.room_lo > 0.0, std::string("room_lo > 0 failed on ") + sp.piece_id);

  double u_cap_raw = (sq(rw.e1) * (rw.pi_v * rat_i(1, 4) - sq(ta))).h;
  int64_t ucap_20 = iceil_i64(mul_up(u_cap_raw, 1048576.0));
  out.u_cap_hi = double(ucap_20) / 1048576.0;
  require(out.u_cap_hi >= u_cap_raw, "u_cap_hi >= (16/25)(pi/4 - ta^2)");

  RowProfileTable local_tab = build_row_profile_table(rw, sp.tag, inner_threads, keep_tab != nullptr);
  out.g2_origin = local_tab.g2_origin;
  out.C_quad_ell_hi = local_tab.C_quad_ell_hi;
  out.sum_quad_hi = local_tab.sum_quad_hi;
  out.psi5_0 = local_tab.psi5_0;
  out.psi5_d2_0 = local_tab.psi5_d2_0;
  out.psi5_d4_0 = local_tab.psi5_d4_0;
  out.psi5_d4_pos_max_hi = local_tab.psi5_d4_pos_max_hi;

  // Proved polarized entropy weights gamma_m from Chaos.real_polarized_excess_even:
  //   m=0 (H_{2,2}, charge 0): 3/2;  m=1 (H_{3,1}, charge +2): 3/4;
  //   m=2 (H_{1,1}, charge 0): 3/4;  m=3,4 (H_{2,0}, H_{0,2}, charge +-2): 3/8.
  const std::array<I, 5> gam = {rat_i(3, 2), rat_i(3, 4), rat_i(3, 4), rat_i(3, 8), rat_i(3, 8)};

  // Build A-slab grid covering [0, 4 * s_tail_hi]:
  double A_limit = double(iceil_i64(4.0 * local_tab.slabs.back().s_hi + 4.0));
  std::vector<double> A_edges;
  auto push_range = [&](double a0, double a1, double step) {
    for (double x = a0; x < a1 - 1e-12; x += step) A_edges.push_back(x);
  };
  push_range(0.0, 2.0, 1.0 / 128.0);
  push_range(2.0, 8.0, 1.0 / 32.0);
  push_range(8.0, 32.0, 0.25);
  push_range(32.0, 128.0, 1.0);
  push_range(128.0, A_limit, 8.0);
  A_edges.push_back(A_limit);

  double max_G_u0 = 0.0, max_G_all = 0.0;
  double min_J_psi_050 = 1e300;
  const I u_hi_iv(out.u_cap_hi);

  for (size_t i = 0; i + 1 < A_edges.size(); ++i) {
    double Aa = A_edges[i], Ab = A_edges[i + 1];
    std::array<I, 5> I1, I3;
    I JPsi;
    eval_A_slab(local_tab, pbank, Aa, Ab, I1, I3, JPsi);
    // Convexity in u in [0, u_cap_hi] of (I1 - u * I3)^2 => max at u = 0 or u = u_cap_hi:
    I sum_u0(0.0), sum_ub(0.0);
    for (int m = 0; m < 5; ++m) {
      I f_u0 = sq(I1[size_t(m)]);
      I f_ub = sq(I1[size_t(m)] - u_hi_iv * I3[size_t(m)]);
      sum_u0 = sum_u0 + gam[size_t(m)] * f_u0;
      sum_ub = sum_ub + gam[size_t(m)] * I(std::max(f_u0.h, f_ub.h));
    }
    max_G_u0 = std::max(max_G_u0, (rat_i(1, 4) * sum_u0).h);
    max_G_all = std::max(max_G_all, (rat_i(1, 4) * sum_ub).h);
    double J_check_lim = falsify_deficit ? 2.50 : 0.50;
    if (Ab <= J_check_lim + 1e-12) {
      min_J_psi_050 = std::min(min_J_psi_050, JPsi.l);
    }
  }

  // Analytical A >= A_limit (>= 2 * s_tail_lo > 400) bound via 3-zone split [0, 8], [8, s_tail_lo], [s_tail_lo, inf):
  //   Zone 1 (s <= 8): 1 - cos(arcsin(8 / A)) <= (8 / A_limit)^2, sin^3 integral <= 0.5 * (8 / A_limit)^4;
  //   Zone 2 (8 <= s <= s_tail_lo): sin integral <= (s_tail_lo / A_limit)^2 <= 0.25, sin^3 integral <= 0.02;
  //   Zone 3 (s >= s_tail_lo): analytical tail caps Phi1_tail_abs_hi, Phi3_tail_abs_hi.
  {
    std::array<I, 5> p1_z1, p3_z1, p1_z2, p3_z2;
    I pp_z1, pp_z2;
    lookup_s_hull(local_tab, 0.0, 8.0, p1_z1, p3_z1, pp_z1);
    lookup_s_hull(local_tab, 8.0, local_tab.s_tail_lo, p1_z2, p3_z2, pp_z2);
    double r1 = div_up(8.0, A_limit), r1_2 = mul_up(r1, r1), r1_4 = mul_up(r1_2, r1_2);
    double r2 = div_up(local_tab.s_tail_lo, A_limit), r2_2 = mul_up(r2, r2), r2_4 = mul_up(r2_2, r2_2);
    I sum_far(0.0);
    for (int m = 0; m < 5; ++m) {
      double i1_far = mul_up(0.125, add_up(add_up(mul_up(r1_2, p1_z1[size_t(m)].abs_hi()),
                                                  mul_up(r2_2, p1_z2[size_t(m)].abs_hi())),
                                           local_tab.Phi1_tail_abs_hi[size_t(m)]));
      double i3_far = mul_up(0.0625, add_up(add_up(mul_up(r1_4, p3_z1[size_t(m)].abs_hi()),
                                                   mul_up(r2_4, p3_z2[size_t(m)].abs_hi())),
                                            mul_up(0.67, local_tab.Phi3_tail_abs_hi[size_t(m)])));
      double f_far = add_up(i1_far, mul_up(out.u_cap_hi, i3_far));
      sum_far = sum_far + gam[size_t(m)] * sq(I(f_far));
    }
    double G_far = (rat_i(1, 4) * sum_far).h;
    require(G_far < max_G_u0, std::string("A >= A_limit entropy bound strictly below origin peak on ") + sp.tag);
    max_G_u0 = std::max(max_G_u0, G_far);
    max_G_all = std::max(max_G_all, G_far);
  }

  if (falsify_origin) max_G_all = mul_dn(0.5, out.C_quad_ell_hi);
  require(max_G_u0 >= out.C_quad_ell_hi && max_G_all >= max_G_u0,
          std::string("Gamma_ent >= C_quad origin consistency failed on ") + sp.tag);
  require(max_G_all < out.Gamma_MS_hi_jclodd,
          std::string("Gamma_ent strictly improves Gamma_MS on ") + sp.tag);
  require(min_J_psi_050 > 0.0,
          std::string("Theorem 2 J_{Psi,j}(A) > 0 on A in [0, 0.50] failed on ") + sp.tag);

  out.Gamma_ent_u0_hi = max_G_u0;
  out.Gamma_ent_hi = max_G_all;
  out.J_psi_min_lo_050 = min_J_psi_050;
  if (keep_tab != nullptr) *keep_tab = std::move(local_tab);
}

// ============================================================================
// 7. Theorem 3: `P27` 1-Formula Bathtub-Entropy Full-Plane `[0, u_cap_hi] x [0, 42]` Closure
// ============================================================================
struct P27BathtubSlab {
  std::string kind; // "ANALYTIC_ENTROPY_LOW_U" or "BATHTUB_ENTROPY_1D"
  double u_lo = 0.0, u_hi = 0.0;
  double lhs_ub = 0.0, rhs_lo = 0.0, slack_lo = 0.0;
  std::vector<double> K_mon_hi; // size N_C_PANELS on BATHTUB_ENTROPY_1D slabs
};

struct P27BathtubCover {
  static constexpr int C_STEP_INV = 64;   // dc = 1 / 64
  static constexpr int N_C_PANELS = 384;  // covers c in [0, 6.0], int_0^6 (1 - g_c) dc > 5.74 > 42/8 = 5.25
  double u_cap_hi = 0.0;
  double room_27_lo = 0.0;
  double G_star_27_lo = 0.0;
  double kap_q_27_lo = 0.0;
  double nu5_pen_27_lo = 0.0;
  double min_slack_lo = 0.0;
  int k_star_42 = 0;
  std::vector<I> gc_nodes; // size N_C_PANELS + 1 (c_k = k / 64)
  std::vector<P27BathtubSlab> slabs;
};

inline P27BathtubCover certify_p27_bathtub(const RowEntropyResult& r27, const RowProfileTable& tab27,
                                           const PsiPanelBank& pbank, bool falsify_room = false) {
  P27BathtubCover out{};
  const auto& sp = CLOSED_14[13];
  ShiftedRowCtx rw(sp.l_i, sp.beta_i, sp.bA_i, sp.bB_i, sp.nu5_i, false);
  out.u_cap_hi = r27.u_cap_hi;
  out.room_27_lo = falsify_room ? sub_dn(r27.room_lo, 60e-6) : r27.room_lo;

  const I C_star(r27.C_star_g80lc);
  I G_star = C_star - (I(2.0) * sq(rw.beta)) / rw.e1;
  I nu5_pen = sq(rw.nu5) / rw.eta;
  out.G_star_27_lo = G_star.l;
  out.kap_q_27_lo = rw.k_q.l;
  out.nu5_pen_27_lo = nu5_pen.l;

  // 1. Precompute outward enclosures of g_{c_k} at c_k = k / 64 (k = 0..384):
  out.gc_nodes.resize(P27BathtubCover::N_C_PANELS + 1);
  for (int k = 0; k <= P27BathtubCover::N_C_PANELS; ++k) {
    out.gc_nodes[size_t(k)] = eval_gc_from_c_iv(rat_i(k, P27BathtubCover::C_STEP_INV));
  }
  // Find exact k_star_42 such that lower Riemann sum sum_{k=0}^{k_star_42} (1 - g_{c_k}.h) * dc >= 42/8 = 5.25:
  const I dc = rat_i(1, P27BathtubCover::C_STEP_INV);
  I cum_mass_lo(0.0);
  out.k_star_42 = -1;
  for (int k = 0; k < P27BathtubCover::N_C_PANELS; ++k) {
    I m_lo = I(sub_dn(1.0, out.gc_nodes[size_t(k)].h));
    m_lo.l = std::max(0.0, m_lo.l);
    cum_mass_lo = cum_mass_lo + dc * I(m_lo.l);
    if (cum_mass_lo.l >= 5.25) { out.k_star_42 = k; break; }
  }
  require(out.k_star_42 > 0 && out.k_star_42 < P27BathtubCover::N_C_PANELS, "k_star_42 within [0, 6.0] c-grid");

  // 2. Slab 0: Analytic Polarized Entropy low-u slab u in [0, 55/16384] = [0, 3520 / 1048576], chi in [0, 42]:
  const double u_cut = 3520.0 / 1048576.0;
  require(u_cut < out.u_cap_hi, "u_cut < u_cap_hi on P27");
  {
    P27BathtubSlab s0{};
    s0.kind = "ANALYTIC_ENTROPY_LOW_U";
    s0.u_lo = 0.0; s0.u_hi = u_cut;
    I lhs = (I(42.0) * I(r27.Gamma_ent_hi) * sq(I(u_cut))) / (I(4.0) * I(r27.mu5_lo_h8gen));
    s0.lhs_ub = lhs.h;
    s0.rhs_lo = out.room_27_lo;
    s0.slack_lo = sub_dn(s0.rhs_lo, s0.lhs_ub);
    require(s0.slack_lo > 0.0, "P27 Slab 0 ANALYTIC_ENTROPY_LOW_U positive slack failed");
    out.min_slack_lo = s0.slack_lo;
    out.slabs.push_back(std::move(s0));
  }

  // 3. Slabs 1..8: Bathtub-Entropy slabs partitioning [3520 / 1048576, u_cap_hi]:
  int64_t ucap_20 = iceil_i64(out.u_cap_hi * 1048576.0);
  require(double(ucap_20) / 1048576.0 == out.u_cap_hi && ucap_20 > 3520, "exact 2^-20 u_cap_hi grid");
  const int N_B_SLABS = 8;
  const std::array<I, 5> gam = {rat_i(3, 2), rat_i(3, 4), rat_i(3, 4), rat_i(3, 8), rat_i(3, 8)};
  const I inv_4mu5 = inv_pos(I(4.0) * I(r27.mu5_lo_h8gen));
  const I c7_20 = rat_i(7, 20);
  double A_limit = double(iceil_i64(4.0 * tab27.slabs.back().s_hi + 4.0));

  // Precompute A' >= A_limit far-tail bracket coefficient (multiplies u^2):
  double K_far_coef_hi = 0.0;
  {
    std::array<I, 5> p1_z1, p3_z1, p1_z2, p3_z2;
    I pp_z1, pp_z2;
    lookup_s_hull(tab27, 0.0, 8.0, p1_z1, p3_z1, pp_z1);
    lookup_s_hull(tab27, 8.0, tab27.s_tail_lo, p1_z2, p3_z2, pp_z2);
    double r1 = div_up(8.0, A_limit), r1_2 = mul_up(r1, r1), r1_4 = mul_up(r1_2, r1_2);
    double r2 = div_up(tab27.s_tail_lo, A_limit), r2_2 = mul_up(r2, r2), r2_4 = mul_up(r2_2, r2_2);
    I raw_far(0.0);
    for (int m = 0; m < 5; ++m) {
      double i1_f = mul_up(0.125, add_up(add_up(mul_up(r1_2, p1_z1[size_t(m)].abs_hi()),
                                                mul_up(r2_2, p1_z2[size_t(m)].abs_hi())),
                                         tab27.Phi1_tail_abs_hi[size_t(m)]));
      double i3_f = mul_up(0.0625, add_up(add_up(mul_up(r1_4, p3_z1[size_t(m)].abs_hi()),
                                                 mul_up(r2_4, p3_z2[size_t(m)].abs_hi())),
                                          mul_up(0.67, tab27.Phi3_tail_abs_hi[size_t(m)])));
      raw_far = raw_far + gam[size_t(m)] * sq(I(add_up(i1_f, mul_up(out.u_cap_hi, i3_f))));
    }
    double jp_f = mul_up(0.125, add_up(add_up(mul_up(r1_4, pp_z1.abs_hi()), mul_up(r2_4, pp_z2.abs_hi())),
                                       mul_up(0.67, tab27.Phi_Psi3_tail_abs_hi)));
    K_far_coef_hi = ((I(2.0) * raw_far) * inv_4mu5 + c7_20 * I(jp_f)).h;
  }

  int64_t rem_ticks = ucap_20 - 3520;
  for (int sb = 0; sb < N_B_SLABS; ++sb) {
    int64_t t0 = 3520 + (rem_ticks * sb) / N_B_SLABS;
    int64_t t1 = 3520 + (rem_ticks * (sb + 1)) / N_B_SLABS;
    double ua = double(t0) / 1048576.0, ub = double(t1) / 1048576.0;
    I u_iv(ua, ub), u2_iv = sq(u_iv);

    // Certified per-slab tail upper bound on K_net,u^+(c') for c' >= 6.0 (u in [ua, ub]):
    double A_tail_start = sqrti(I(ua) * I(6.0)).l;
    double K_tail_after_6_hi = mul_up(u2_iv.h, K_far_coef_hi);
    {
      std::vector<double> Ae;
      for (double x = A_tail_start; x < 2.0; x += 1.0 / 64.0) Ae.push_back(x);
      for (double x = 2.0; x < 16.0; x += 0.125) Ae.push_back(x);
      for (double x = 16.0; x < 128.0; x += 1.0) Ae.push_back(x);
      for (double x = 128.0; x < A_limit; x += 8.0) Ae.push_back(x);
      Ae.push_back(A_limit);
      for (size_t i = 0; i + 1 < Ae.size(); ++i) {
        std::array<I, 5> I1, I3;
        I JPsi;
        eval_A_slab(tab27, pbank, Ae[i], Ae[i + 1], I1, I3, JPsi);
        I raw_sum(0.0);
        for (int m = 0; m < 5; ++m) raw_sum = raw_sum + gam[size_t(m)] * sq(I1[size_t(m)] - u_iv * I3[size_t(m)]);
        I K_val = u2_iv * ((I(2.0) * raw_sum) * inv_4mu5 - c7_20 * JPsi);
        K_tail_after_6_hi = std::max(K_tail_after_6_hi, std::max(0.0, K_val.h));
      }
    }

    std::vector<double> K_raw_panel(P27BathtubCover::N_C_PANELS, 0.0);
    for (int k = 0; k < P27BathtubCover::N_C_PANELS; ++k) {
      I c_iv(double(k) / double(P27BathtubCover::C_STEP_INV), double(k + 1) / double(P27BathtubCover::C_STEP_INV));
      I A_iv = sqrti(u_iv * c_iv); // since A = sqrt(u/2) * sqrt(2c) = sqrt(u * c)!
      std::array<I, 5> I1, I3;
      I JPsi;
      eval_A_slab(tab27, pbank, A_iv.l, A_iv.h, I1, I3, JPsi);
      I raw_sum(0.0);
      for (int m = 0; m < 5; ++m) raw_sum = raw_sum + gam[size_t(m)] * sq(I1[size_t(m)] - u_iv * I3[size_t(m)]);
      I K_val = u2_iv * ((I(2.0) * raw_sum) * inv_4mu5 - c7_20 * JPsi);
      K_raw_panel[size_t(k)] = std::max(0.0, K_val.h);
    }

    // Build non-increasing upper envelope K_mon_hi[k] = max(K_tail_after_6_hi, max_{j >= k} K_raw_panel[j]):
    std::vector<double> K_mon(P27BathtubCover::N_C_PANELS, 0.0);
    double run_max = K_tail_after_6_hi;
    for (int k = P27BathtubCover::N_C_PANELS - 1; k >= 0; --k) {
      run_max = std::max(run_max, K_raw_panel[size_t(k)]);
      K_mon[size_t(k)] = run_max;
    }

    // Outward upper Riemann sum of int_0^{c_*(42)} K_mon(c) (1 - g_c) dc:
    I bathtub_ub(0.0);
    for (int k = 0; k <= out.k_star_42; ++k) {
      // On [c_k, c_{k+1}], 1 - g_c <= 1 - g_{c_{k+1}}.l:
      I one_m_gc_hi(sub_up(1.0, out.gc_nodes[size_t(k + 1)].l));
      bathtub_ub = bathtub_ub + dc * (I(K_mon[size_t(k)]) * one_m_gc_hi);
    }

    // Certified lower bound on room_27 + (7/20) * (G_{*,27} - F_{gauss,27}(u)) via Taylor Lagrange remainder:
    //   F_{gauss,27}(u) <= Psi_5(0) - nu_5^2/eta + ((1/2) Psi_5''(0) - kap_q) * u + (M_4^+ / 12) * u^2:
    I Fg_ub = I(r27.psi5_0.h) - I(out.nu5_pen_27_lo)
            + (rat_i(1, 2) * I(r27.psi5_d2_0.h) - I(out.kap_q_27_lo)) * u_iv
            + (I(r27.psi5_d4_pos_max_hi) * rat_i(1, 12)) * u2_iv;
    double reserve_lo = std::max(0.0, sub_dn(out.G_star_27_lo, Fg_ub.h));
    double rhs_lo = add_dn(out.room_27_lo, (c7_20 * I(reserve_lo)).l);
    double slack_lo = sub_dn(rhs_lo, bathtub_ub.h);
    require(slack_lo > 0.0, "P27 Bathtub-Entropy positive slack failed on slab " + std::to_string(sb + 1));

    P27BathtubSlab bs{};
    bs.kind = "BATHTUB_ENTROPY_1D";
    bs.u_lo = ua; bs.u_hi = ub;
    bs.lhs_ub = bathtub_ub.h;
    bs.rhs_lo = rhs_lo;
    bs.slack_lo = slack_lo;
    bs.K_mon_hi = std::move(K_mon);
    out.min_slack_lo = std::min(out.min_slack_lo, slack_lo);
    out.slabs.push_back(std::move(bs));
  }
  return out;
}

// ============================================================================
// 8. Theorem 4: Conjecture K 3-Row (`peak`, `flank`, `upper`) Odd-Sector Bounds
// ============================================================================
struct ConjKRowSpec {
  const char* name;
  int64_t eps_num, eps_den;
  int64_t l_i, beta_i; // a = l - 2*beta, b = beta
};

static constexpr std::array<ConjKRowSpec, 3> CONJ_K_3 = {{
  {"peak",  1891, 2500, 845600, 143200},
  {"flank",  149,  200, 853400, 146700},
  {"upper", 1891, 2500, 877000, 152000}
}};

// Closed-form manifestly positive 1D Gaussian integral J_K(A) = (-beta_{K,u}'''(b)) / (2 b u^2)
// at A = b sqrt(u/2) >= 0 for L(z_1) = z_1 (a + b_prof |z_1|^2):
//   J_K(A) = int_0^inf e^{-y^2 - x(A,y)^2} * (1 / (a + b y^2 + b x^2)) * [ 1/(g_y'(x))^2 + 3 b / (g_y'(x))^3 ] dy,
// where x(A, y) >= 0 is the unique nonnegative root of x (a + b y^2 + b x^2) = A.
inline I eval_JK_1d_iv(I a_iv, I b_iv, I A_iv) {
  require(a_iv.l > 0.5 && b_iv.l > 0.1 && A_iv.l >= 0.0, "eval_JK_1d_iv preconditions");
  // Solve x(A, y) enclosure for interval (A_iv, y_iv):
  // Since x -> f(x) = x (C + b x^2) is strictly increasing for C = a + b y^2 > 0:
  auto solve_x_iv = [&](double A_val, I C_iv) -> std::pair<double, double> {
    if (A_val <= 0.0) return {0.0, 0.0};
    // Find guaranteed [x_lo, x_hi] via bisection/Newton with directed rounding checks:
    double cl = C_iv.l, ch = C_iv.h, bl = b_iv.l, bh = b_iv.h;
    // Lower bound solves x * (ch + bh * x^2) <= A_val; upper bound solves x * (cl + bl * x^2) >= A_val:
    double x_lo = 0.0, x_hi = div_up(A_val, cl);
    for (int it = 0; it < 45; ++it) {
      double xm = 0.5 * (x_lo + x_hi);
      double fm_hi = mul_up(xm, add_up(ch, mul_up(bh, mul_up(xm, xm))));
      if (fm_hi <= A_val) x_lo = xm; else x_hi = xm;
    }
    double lo_res = x_lo;
    x_lo = 0.0; x_hi = div_up(A_val, cl);
    for (int it = 0; it < 45; ++it) {
      double xm = 0.5 * (x_lo + x_hi);
      double fm_lo = mul_dn(xm, add_dn(cl, mul_dn(bl, mul_dn(xm, xm))));
      if (fm_lo >= A_val) x_hi = xm; else x_lo = xm;
    }
    double hi_res = x_hi;
    require(lo_res <= hi_res, "solve_x_iv enclosure ordering");
    return {lo_res, hi_res};
  };

  // Integrate over y in [0, 8] using 256 panels of width 1/32 (monotone decreasing in y on each panel!!):
  // WAIT: check monotonicity in y >= 0! As y >= 0 increases:
  //   C = a + b y^2 increases, while x(A, y) DECREASES? Wait: e^{-x^2} increases slightly if x decreases,
  //   so evaluate each panel [y0, y1] directly by interval arithmetic I y_box(y0, y1) (zero monotonicity in y assumed!):
  const int NY = 512; // width 1/64 on [0, 8] => interval width < 1e-4!
  const I dy = rat_i(1, 64);
  I acc(0.0);
  for (int j = 0; j < NY; ++j) {
    I y_box(double(j) / 64.0, double(j + 1) / 64.0);
    I C_box = a_iv + b_iv * sq(y_box);
    // x(A, y) is increasing in A and decreasing in C:
    auto [x_lo_a, _x_hi_a] = solve_x_iv(A_iv.l, I(C_box.h));
    auto [_x_lo_b, x_hi_b] = solve_x_iv(A_iv.h, I(C_box.l));
    I x_box(x_lo_a, std::max(x_lo_a, x_hi_b));
    I x2 = sq(x_box);
    I sec_den = inv_pos(C_box + b_iv * x2);
    I gp = C_box + I(3.0) * b_iv * x2;
    I inv_gp = inv_pos(gp), inv_gp2 = sq(inv_gp);
    I ker = expneg(sq(y_box) + x2) * sec_den * (inv_gp2 + I(3.0) * b_iv * (inv_gp * inv_gp2));
    acc = acc + dy * ker;
  }
  // Tail y >= 8: integrand <= e^{-y^2} * (1/a^3 + 3b/a^4) < 20 e^{-y^2} => int_8^inf <= 2 e^{-64} < 1e-27:
  I tail_hi = I(20.0) * expneg(I(64.0));
  return acc + I(0.0, tail_hi.h);
}

struct ConjKBandResult {
  double u_lo = 0.0, u_hi = 0.0;
  double Gamma_Q_ent_hi = 0.0, Gamma_P_ent_hi = 0.0;
  double kappa_Q_def_hi = 0.0, kappa_P_def_hi = 0.0;
  double eps_Q_tail_hi = 0.0,  eps_P_tail_hi = 0.0;
};

struct ConjKRowResult {
  std::string name;
  int64_t eps_num = 0, eps_den = 1;
  I g2_Q_origin{}, g2_P_origin{};
  double C_quad_Q_hi = 0.0, C_quad_P_hi = 0.0;
  double Gamma_Q_MS_hi = 0.0, Gamma_P_MS_hi = 0.0;
  I JK_origin_1d{}, JK_origin_jet4{};
  double A_cut = 6.0;
  std::vector<ConjKBandResult> bands; // u -> 0^+ (u=0) plus 4 bands covering [0, 0.0463]
};

inline ConjKRowResult certify_conj_k_row(const ConjKRowSpec& sp, const PsiPanelBank& pbank,
                                         bool falsify_tail = false, int inner_threads = 1) {
  ConjKRowResult out{};
  out.name = sp.name;
  out.eps_num = sp.eps_num; out.eps_den = sp.eps_den;
  out.A_cut = falsify_tail ? 0.25 : 6.0;

  ShiftedRowCtx rw(sp.l_i, sp.beta_i, 0, 0, 0, true);
  RowProfileTable tab = build_row_profile_table(rw, std::string("ConjK_") + sp.name, inner_threads);
  out.g2_Q_origin = tab.g2_origin[0];
  out.g2_P_origin = tab.g2_origin[1];
  // In Conjecture K, Q in H_{1,1} (d=2, charge 0 => gamma_Q = 3/4, ellipsoid (3/4) g_{Q,2}^2)
  // and P in H_{2,0} (d=2, charge +2 => gamma_P = 3/8, ellipsoid (3/2) g_{P,2}^2):
  out.C_quad_Q_hi = (rat_i(3, 4) * sq(out.g2_Q_origin)).h;
  out.C_quad_P_hi = (rat_i(3, 2) * sq(out.g2_P_origin)).h;

  // Cross-check J_K(0) between 1D Gaussian integral and -(1/3) Psi_K^{(4)}(0):
  out.JK_origin_1d = eval_JK_1d_iv(rw.c0, rw.c1, I(0.0));
  out.JK_origin_jet4 = -(rat_i(1, 3) * tab.psi5_d4_0);
  require(std::max(out.JK_origin_1d.l, out.JK_origin_jet4.l) <=
          std::min(out.JK_origin_1d.h, out.JK_origin_jet4.h) + 1e-3,
          std::string("J_K(0) 1D vs Jet4 cross-check failed on ") + sp.name);

  // O(2)-invariant Mehler-Stein Gamma_{Q,MS} = (3/8) H_*(Phi_Q)^2 and Gamma_{P,MS} = (3/8) H_*(Phi_P)^2
  // (already swept gap-free across r_* in [0, 16.0] inside build_row_profile_table; for s >= s_tail > 595,
  //  ||D^2 Phi||_{B*} < 0.05 << 2 |g2_origin|):
  {
    double hQ = std::max(tab.ms_h0_hi, tab.Phi1_tail_abs_hi[0]);
    double hP = std::max(tab.ms_h1_hi, add_up(tab.Phi1_tail_abs_hi[1], div_up(8.0, mul_dn(tab.s_tail_lo, tab.s_tail_lo))));
    out.Gamma_Q_MS_hi = (rat_i(3, 8) * sq(I(hQ))).h;
    out.Gamma_P_MS_hi = (rat_i(3, 8) * sq(I(hP))).h;
  }

  // Precompute A-slab table of (I_{0,1}, I_{0,3}, I_{1,1}, I_{1,3}, J_K) covering [0, A_limit]:
  struct AKSlab { double Aa, Ab; I I0_1, I0_3, I1_1, I1_3, JK; };
  std::vector<AKSlab> ak_slabs;
  double A_limit = double(iceil_i64(4.0 * tab.slabs.back().s_hi + 4.0));
  std::vector<double> Ae;
  for (double x = 0.0; x < 6.0; x += 1.0 / 64.0) Ae.push_back(x);
  for (double x = 6.0; x < 16.0; x += 0.25) Ae.push_back(x);
  for (double x = 16.0; x < 128.0; x += 2.0) Ae.push_back(x);
  for (double x = 128.0; x < A_limit; x += 16.0) Ae.push_back(x);
  Ae.push_back(A_limit);

  for (size_t i = 0; i + 1 < Ae.size(); ++i) {
    std::array<I, 5> I1, I3; I JPsi_unused;
    eval_A_slab(tab, pbank, Ae[i], Ae[i + 1], I1, I3, JPsi_unused);
    I jk(1.0); // only needed up to A_cut!
    if (Ae[i + 1] <= out.A_cut + 1e-12) {
      // Since J_K(A) is strictly decreasing in A >= 0, its minimum on [Aa, Ab] is J_K(Ab)!
      // Evaluating on I(Aa, Ab) gives an unconditional interval enclosure without even assuming monotonicity:
      jk = eval_JK_1d_iv(rw.c0, rw.c1, I(Ae[i], Ae[i + 1]));
      require(jk.l > 0.0, "J_K(A) > 0 failed on Conjecture K");
    }
    ak_slabs.push_back({Ae[i], Ae[i + 1], I1[0], I3[0], I1[1], I3[1], jk});
  }

  // Far-tail caps for A >= A_limit (3-zone split [0, 8], [8, s_tail_lo], [s_tail_lo, inf)):
  std::array<I, 5> p1_z1, p3_z1, p1_z2, p3_z2; I pp_z1, pp_z2;
  lookup_s_hull(tab, 0.0, 8.0, p1_z1, p3_z1, pp_z1);
  lookup_s_hull(tab, 8.0, tab.s_tail_lo, p1_z2, p3_z2, pp_z2);
  double r1 = div_up(8.0, A_limit), r1_2 = mul_up(r1, r1), r1_4 = mul_up(r1_2, r1_2);
  double r2 = div_up(tab.s_tail_lo, A_limit), r2_2 = mul_up(r2, r2), r2_4 = mul_up(r2_2, r2_2);
  double i0_1_far = mul_up(0.125, add_up(add_up(mul_up(r1_2, p1_z1[0].abs_hi()), mul_up(r2_2, p1_z2[0].abs_hi())), tab.Phi1_tail_abs_hi[0]));
  double i0_3_far = mul_up(0.0625, add_up(add_up(mul_up(r1_4, p3_z1[0].abs_hi()), mul_up(r2_4, p3_z2[0].abs_hi())), mul_up(0.67, tab.Phi3_tail_abs_hi[0])));
  double i1_1_far = mul_up(0.125, add_up(add_up(mul_up(r1_2, p1_z1[1].abs_hi()), mul_up(r2_2, p1_z2[1].abs_hi())), tab.Phi1_tail_abs_hi[1]));
  double i1_3_far = mul_up(0.0625, add_up(add_up(mul_up(r1_4, p3_z1[1].abs_hi()), mul_up(r2_4, p3_z2[1].abs_hi())), mul_up(0.67, tab.Phi3_tail_abs_hi[1])));

  const std::array<std::pair<double, double>, 5> U_BANDS = {{
    {0.0, 0.0},
    {0.0, 0.01},
    {0.01, 0.025},
    {0.025, 0.035},
    {0.035, 0.0463}
  }};
  const I gamQ = rat_i(3, 4), gamP = rat_i(3, 8);

  for (auto [ua, ub] : U_BANDS) {
    I u_iv = (ub == 0.0) ? I(0.0) : I(rat_i(int64_t(ua * 10000.0 + 0.5), 10000).l,
                                       rat_i(int64_t(ub * 10000.0 + 0.5), 10000).h);
    double gQ_hi = 0.0, gP_hi = 0.0, kQ_hi = 0.0, kP_hi = 0.0, eQ_hi = 0.0, eP_hi = 0.0;
    for (const auto& sl : ak_slabs) {
      I fQ2 = sq(sl.I0_1 - u_iv * sl.I0_3);
      I fP2 = sq(sl.I1_1 - u_iv * sl.I1_3);
      double q_ent = (rat_i(1, 4) * gamQ * fQ2).h;
      double p_ent = (rat_i(1, 4) * gamP * fP2).h;
      gQ_hi = std::max(gQ_hi, q_ent);
      gP_hi = std::max(gP_hi, p_ent);
      if (sl.Ab <= out.A_cut + 1e-12) {
        // Direct D_L(q) ratio: (2 b gamma_m f_m^2) / (b u^2 J_K(A)) = 2 * gamma_m * (f_m/u)^2 / J_K(A)!
        kQ_hi = std::max(kQ_hi, ((I(2.0) * gamQ * fQ2) / sl.JK).h);
        kP_hi = std::max(kP_hi, ((I(2.0) * gamP * fP2) / sl.JK).h);
      } else {
        eQ_hi = std::max(eQ_hi, q_ent);
        eP_hi = std::max(eP_hi, p_ent);
      }
    }
    double fQ_far = add_up(i0_1_far, mul_up(u_iv.h, i0_3_far));
    double fP_far = add_up(i1_1_far, mul_up(u_iv.h, i1_3_far));
    double q_far = (rat_i(1, 4) * gamQ * sq(I(fQ_far))).h;
    double p_far = (rat_i(1, 4) * gamP * sq(I(fP_far))).h;
    gQ_hi = std::max(gQ_hi, q_far); gP_hi = std::max(gP_hi, p_far);
    eQ_hi = std::max(eQ_hi, q_far); eP_hi = std::max(eP_hi, p_far);

    require(eQ_hi < 1e-4 && eP_hi < 1e-4, std::string("Conjecture K tail allowance < 1e-4 failed on ") + sp.name);
    require(gQ_hi < out.Gamma_Q_MS_hi && gP_hi < out.Gamma_P_MS_hi, "Conjecture K entropy < MS check");
    out.bands.push_back({ua, ub, gQ_hi, gP_hi, kQ_hi, kP_hi, eQ_hi, eP_hi});
  }
  return out;
}

} // namespace pent

int main(int argc, char** argv) {
  using namespace pent;
  auto t_start = std::chrono::steady_clock::now();
  enforce_fe_upward();

  std::string out_path = "result.json";
  std::string src_path = "certify_polarized_entropy_h8.cpp";
  std::string falsify_mode;
  int n_threads = int(std::min(16u, std::max(1u, std::thread::hardware_concurrency())));

  for (int i = 1; i < argc; ++i) {
    std::string arg = argv[i];
    if (arg == "--out" && i + 1 < argc) out_path = argv[++i];
    else if (arg == "--src" && i + 1 < argc) src_path = argv[++i];
    else if (arg == "--threads" && i + 1 < argc) n_threads = std::max(1, std::stoi(argv[++i]));
    else if (arg == "--falsify" && i + 1 < argc) falsify_mode = argv[++i];
    else require(false, "unknown CLI argument: " + arg);
  }

  verify_gc_l1_conservation();
  PsiPanelBank pbank;

  // Live --falsify negative control modes:
  if (!falsify_mode.empty()) {
    if (falsify_mode == "bad_origin_ellipsoid") {
      RowEntropyResult r;
      certify_row_entropy(CLOSED_14[13], pbank, r, nullptr, true, false, n_threads);
      return 0;
    }
    if (falsify_mode == "bad_psi5_deficit_sign") {
      RowEntropyResult r;
      certify_row_entropy(CLOSED_14[13], pbank, r, nullptr, false, true, n_threads);
      return 0;
    }
    if (falsify_mode == "bad_p27_room") {
      RowEntropyResult r27; RowProfileTable tab27;
      certify_row_entropy(CLOSED_14[13], pbank, r27, &tab27, false, false, n_threads);
      certify_p27_bathtub(r27, tab27, pbank, true);
      return 0;
    }
    if (falsify_mode == "bad_k_deficit_tail") {
      certify_conj_k_row(CONJ_K_3[0], pbank, true, n_threads);
      return 0;
    }
    require(false, "unrecognized --falsify mode: " + falsify_mode);
  }

  std::string cpp_sha = sha256_file(src_path);
  std::array<RowEntropyResult, 14> row_res{};
  RowProfileTable tab27;

  // 1. Parallel certification of all 14 closed g80 rows (P14..P27):
  {
    std::mutex mtx;
    size_t next_idx = 0;
    std::exception_ptr worker_exc = nullptr;
    std::vector<std::thread> workers;
    for (int tid = 0; tid < n_threads; ++tid) {
      workers.emplace_back([&]() {
        try {
          enforce_fe_upward();
          while (true) {
            size_t idx = 0;
            {
              std::lock_guard<std::mutex> lk(mtx);
              if (worker_exc || next_idx >= CLOSED_14.size()) return;
              idx = next_idx++;
            }
            certify_row_entropy(CLOSED_14[idx], pbank, row_res[idx], (idx == 13) ? &tab27 : nullptr);
          }
        } catch (...) {
          std::lock_guard<std::mutex> lk(mtx);
          if (!worker_exc) worker_exc = std::current_exception();
        }
      });
    }
    for (auto& th : workers) th.join();
    if (worker_exc) std::rethrow_exception(worker_exc);
  }

  // 2. Theorem 3: P27 1-Formula Bathtub-Entropy Full-Plane [0, u_cap_hi] x [0, 42] Closure:
  P27BathtubCover p27_cov = certify_p27_bathtub(row_res[13], tab27, pbank, false);

  // 3. Theorem 4: Conjecture K 3-Row (peak, flank, upper) Odd-Sector Certification:
  std::array<ConjKRowResult, 3> k_res{};
  {
    std::exception_ptr k_exc = nullptr;
    std::mutex kmtx;
    std::vector<std::thread> kw;
    for (size_t i = 0; i < 3; ++i) {
      kw.emplace_back([&, i]() {
        try {
          enforce_fe_upward();
          k_res[i] = certify_conj_k_row(CONJ_K_3[i], pbank, false, std::max(1, n_threads / 3));
        } catch (...) {
          std::lock_guard<std::mutex> lk(kmtx);
          if (!k_exc) k_exc = std::current_exception();
        }
      });
    }
    for (auto& th : kw) th.join();
    if (k_exc) std::rethrow_exception(k_exc);
  }

  // 4. Serialize dyadic JSON receipt (< 100 KB):
  const I pi_v = verified_pi();
  std::ostringstream js;
  js << "{\n";
  js << "  \"schema\": \"polarized-entropy-h8-v1\",\n";
  js << "  \"agent_id\": \"gemini-753f\",\n";
  js << "  \"cpp_source_sha256\": \"" << cpp_sha << "\",\n";
  js << "  \"pi_iv\": " << iv_json(pi_v) << ",\n";
  js << "  \"theorem1_2_rows\": [\n";
  for (size_t i = 0; i < row_res.size(); ++i) {
    const auto& r = row_res[i];
    js << "    {\"tag\":\"" << r.tag << "\",\"piece\":\"" << r.piece_id << "\","
       << "\"ta_6\":" << r.ta_6 << ",\"tb_6\":" << r.tb_6 << ","
       << "\"C_star_g80lc_dy\":" << dy_json(r.C_star_g80lc) << ","
       << "\"mu5_lo_h8gen_dy\":" << dy_json(r.mu5_lo_h8gen) << ","
       << "\"L_rem_sq_hi_h8gen_dy\":" << dy_json(r.L_rem_sq_hi_h8gen) << ","
       << "\"Gamma_MS_hi_jclodd_dy\":" << dy_json(r.Gamma_MS_hi_jclodd) << ","
       << "\"u_cap_hi_dy\":" << dy_json(r.u_cap_hi) << ","
       << "\"room_lo_dy\":" << dy_json(r.room_lo) << ","
       << "\"C_quad_ell_hi_dy\":" << dy_json(r.C_quad_ell_hi) << ","
       << "\"sum_quad_hi_dy\":" << dy_json(r.sum_quad_hi) << ","
       << "\"Gamma_ent_u0_hi_dy\":" << dy_json(r.Gamma_ent_u0_hi) << ","
       << "\"Gamma_ent_hi_dy\":" << dy_json(r.Gamma_ent_hi) << ","
       << "\"J_psi_min_lo_050_dy\":" << dy_json(r.J_psi_min_lo_050) << ","
       << "\"psi5_0_iv\":" << iv_json(r.psi5_0) << ","
       << "\"psi5_d2_0_iv\":" << iv_json(r.psi5_d2_0) << ","
       << "\"psi5_d4_0_iv\":" << iv_json(r.psi5_d4_0) << ","
       << "\"psi5_d4_pos_max_hi_dy\":" << dy_json(r.psi5_d4_pos_max_hi) << ","
       << "\"g2_origin_iv\":[";
    for (int m = 0; m < 5; ++m) { if (m) js << ","; js << iv_json(r.g2_origin[size_t(m)]); }
    js << "]}" << (i + 1 < row_res.size() ? "," : "") << "\n";
  }
  js << "  ],\n";

  js << "  \"theorem3_p27_bathtub\": {\n";
  js << "    \"c_step_inv\": " << P27BathtubCover::C_STEP_INV << ",\n";
  js << "    \"n_c_panels\": " << P27BathtubCover::N_C_PANELS << ",\n";
  js << "    \"k_star_42\": " << p27_cov.k_star_42 << ",\n";
  js << "    \"u_cap_hi_dy\": " << dy_json(p27_cov.u_cap_hi) << ",\n";
  js << "    \"room_27_lo_dy\": " << dy_json(p27_cov.room_27_lo) << ",\n";
  js << "    \"G_star_27_lo_dy\": " << dy_json(p27_cov.G_star_27_lo) << ",\n";
  js << "    \"kap_q_27_lo_dy\": " << dy_json(p27_cov.kap_q_27_lo) << ",\n";
  js << "    \"nu5_pen_27_lo_dy\": " << dy_json(p27_cov.nu5_pen_27_lo) << ",\n";
  js << "    \"min_slack_lo_dy\": " << dy_json(p27_cov.min_slack_lo) << ",\n";
  js << "    \"gc_nodes_iv\": [";
  for (size_t k = 0; k < p27_cov.gc_nodes.size(); ++k) {
    if (k) js << ",";
    js << iv_json(p27_cov.gc_nodes[k]);
  }
  js << "],\n";
  js << "    \"slabs\": [\n";
  for (size_t s = 0; s < p27_cov.slabs.size(); ++s) {
    const auto& sl = p27_cov.slabs[s];
    js << "      {\"kind\":\"" << sl.kind << "\",\"u_lo_dy\":" << dy_json(sl.u_lo)
       << ",\"u_hi_dy\":" << dy_json(sl.u_hi) << ",\"lhs_ub_dy\":" << dy_json(sl.lhs_ub)
       << ",\"rhs_lo_dy\":" << dy_json(sl.rhs_lo) << ",\"slack_lo_dy\":" << dy_json(sl.slack_lo);
    if (!sl.K_mon_hi.empty()) {
      js << ",\"K_mon_hi_dy\":[";
      for (size_t k = 0; k < sl.K_mon_hi.size(); ++k) {
        if (k) js << ",";
        js << dy_json(sl.K_mon_hi[k]);
      }
      js << "]";
    }
    js << "}" << (s + 1 < p27_cov.slabs.size() ? "," : "") << "\n";
  }
  js << "    ]\n  },\n";

  js << "  \"theorem4_conjecture_k\": [\n";
  for (size_t i = 0; i < k_res.size(); ++i) {
    const auto& kr = k_res[i];
    js << "    {\"name\":\"" << kr.name << "\",\"eps\":[" << kr.eps_num << "," << kr.eps_den << "],"
       << "\"A_cut_dy\":" << dy_json(kr.A_cut) << ","
       << "\"g2_Q_origin_iv\":" << iv_json(kr.g2_Q_origin) << ","
       << "\"g2_P_origin_iv\":" << iv_json(kr.g2_P_origin) << ","
       << "\"C_quad_Q_hi_dy\":" << dy_json(kr.C_quad_Q_hi) << ","
       << "\"C_quad_P_hi_dy\":" << dy_json(kr.C_quad_P_hi) << ","
       << "\"Gamma_Q_MS_hi_dy\":" << dy_json(kr.Gamma_Q_MS_hi) << ","
       << "\"Gamma_P_MS_hi_dy\":" << dy_json(kr.Gamma_P_MS_hi) << ","
       << "\"JK_origin_1d_iv\":" << iv_json(kr.JK_origin_1d) << ","
       << "\"JK_origin_jet4_iv\":" << iv_json(kr.JK_origin_jet4) << ","
       << "\"bands\":[\n";
    for (size_t b = 0; b < kr.bands.size(); ++b) {
      const auto& bd = kr.bands[b];
      js << "      {\"u_lo\":" << int64_t(bd.u_lo * 10000.0 + 0.5)
         << ",\"u_hi\":" << int64_t(bd.u_hi * 10000.0 + 0.5)
         << ",\"u_den\":10000"
         << ",\"Gamma_Q_ent_hi_dy\":" << dy_json(bd.Gamma_Q_ent_hi)
         << ",\"Gamma_P_ent_hi_dy\":" << dy_json(bd.Gamma_P_ent_hi)
         << ",\"kappa_Q_def_hi_dy\":" << dy_json(bd.kappa_Q_def_hi)
         << ",\"kappa_P_def_hi_dy\":" << dy_json(bd.kappa_P_def_hi)
         << ",\"eps_Q_tail_hi_dy\":" << dy_json(bd.eps_Q_tail_hi)
         << ",\"eps_P_tail_hi_dy\":" << dy_json(bd.eps_P_tail_hi) << "}"
         << (b + 1 < kr.bands.size() ? "," : "") << "\n";
    }
    js << "    ]}" << (i + 1 < k_res.size() ? "," : "") << "\n";
  }
  js << "  ]\n}\n";

  {
    std::ofstream ofs(out_path, std::ios::binary);
    require(bool(ofs), "cannot open output JSON: " + out_path);
    std::string payload = js.str();
    ofs.write(payload.data(), std::streamsize(payload.size()));
    require(bool(ofs), "failed writing output JSON: " + out_path);
  }

  double elapsed = std::chrono::duration<double>(std::chrono::steady_clock::now() - t_start).count();
  std::cout << "[DONE] Certified PENT receipt written to " << out_path
            << " in " << std::fixed << std::setprecision(2) << elapsed << "s"
            << " (P27 min_slack = " << std::setprecision(2) << (p27_cov.min_slack_lo * 1e6) << " ppm)\n";
  return 0;
}
