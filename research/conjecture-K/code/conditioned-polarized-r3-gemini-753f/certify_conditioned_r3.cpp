// certify_conditioned_r3.cpp
// Self-contained zero-libm C++17 outward-rounded IEEE-754 interval certifier for:
//   1. Theorem 1 (R3 Conditioned Polarized Flow & Dimensionless Wick Weight):
//      4D continuum box enclosures over (u, a_3, r_v, theta) + self-certified c^2|W|^2 >= 16 far-tail
//      on PROOF.txt monotone radial kernels (with full y >= 40 analytic tails) across all 16 covering
//      bands on [0.7588, 0.8863], proving alpha_cond_hi < pi_max with zero clipping (plus unconditioned
//      obstruction > 0.20 on B01).
//   2. Theorem 2 (Closed-Form Algebraic Majorant Psi_nuh^alg & 16-Band Gaussian Benchmark Envelope):
//      Outward-rounded 2D (r_Z, theta_Z) + 1D (r_W) Mean-Value/Darboux enclosures of B_nuh^alg(v)
//      across all 16 covering bands on [0.7588, 0.8863] (> sqrt(pi)/2), certifying V_b^alg < 0.713090
//      (Gaussian benchmark reciprocal 1 / V_max^alg > 1.4023543925).
//   3. Theorem 3 (3-Term Gaussian-Basis Tail Majorant & Small-u Price-Gap Closure):
//      Outward-rounded certification of the 3-term Schlomilch Gaussian-basis majorant Phibar >= dPhi_alg
//      and full tail-augmented conditioned polarized flow (p_0 + p_tail > 0, P_c > 0, alpha_tail_hi < pi_max)
//      on low (.79, .135), mid (.82, .145), and peak (.845, .1543), certifying V_lo_hi < 0.713048 on
//      u in [0, 1/2500].
//
// Build:
//   c++ -std=c++17 -O3 -ffp-contract=off -frounding-math -pthread -Wall -Wextra -Werror certify_conditioned_r3.cpp -o certify_conditioned_r3
//
// Agent-ID: gemini-753f

#ifdef NDEBUG
#error "NDEBUG is forbidden in certify_conditioned_r3.cpp"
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

namespace cpolr3 {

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
inline double abs_d(double x) {
  return bits_dbl(dbl_bits(x) & 0x7fffffffffffffffull);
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
inline I intersect_i(I a, I b) {
  double lo = std::max(a.l, b.l), hi = std::min(a.h, b.h);
  require(lo <= hi, "disjoint interval intersection");
  return I(lo, hi);
}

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

// Compute sin(theta), cos(theta) for theta in [0, pi]
inline void sincos_0_pi(I th, I& s_out, I& c_out) {
  I pi = verified_pi();
  I hpi = pi * I(0.5);
  if (th.h <= hpi.l) {
    sincos_small_nonneg(th, s_out, c_out);
  } else if (th.l >= hpi.h) {
    I u = pi - th;
    if (u.l < 0.0) u = I(0.0, u.h);
    I su, cu;
    sincos_small_nonneg(u, su, cu);
    s_out = su;
    c_out = -cu;
  } else {
    I s1, c1, s2, c2;
    sincos_small_nonneg(I(th.l, hpi.h), s1, c1);
    I u2 = pi - I(hpi.l, th.h);
    if (u2.l < 0.0) u2 = I(0.0, u2.h);
    sincos_small_nonneg(u2, s2, c2);
    s_out = hull_i(s1, s2);
    c_out = hull_i(c1, -c2);
  }
}

// Rigorous outward enclosure of Gaussian CDF increment P(X in [a, b]) for X ~ N(0, 1)
// using monotone density phi(x) = exp(-x^2/2) / sqrt(2 pi) subdivided into 8 subintervals!
inline I norm_prob_iv(double a, double b) {
  require(a < b, "norm_prob_iv requires a < b");
  static const I inv_sqrt2pi = inv_pos(sqrti(I(2.0) * verified_pi()));
  const int NS = 8;
  I sum(0.0, 0.0);
  double h_step = (b - a) / double(NS);
  for (int i = 0; i < NS; ++i) {
    double xl = (i == 0) ? a : add_dn(a, mul_dn(double(i), h_step));
    double xh = (i == NS - 1) ? b : add_up(a, mul_up(double(i + 1), h_step));
    I x_iv(xl, xh);
    I dx = I(sub_dn(xh, xl), sub_up(xh, xl));
    I x2_half = sq(x_iv) * I(0.5);
    sum = sum + dx * expneg(x2_half);
  }
  return sum * inv_sqrt2pi;
}

// ============================================================================
// 3. Monotone Radial Table + Certified 16-Term Exponential Basis for Pure Kernels
// ============================================================================
struct RadialPoint {
  double s_lo, s_hi;   // t * (a + b*t)^2
  I t, R, d, th, m, f, j_ig, b_over_A, z_ab;
};

struct PureKernelTable {
  I a, b, rho;
  std::vector<RadialPoint> pts;
  std::vector<double> v_grid;
  struct VCell {
    I p, k1_0, k1_u, k2_0, k2_u;
  };
  std::vector<VCell> cells;
  double vmax;
  double eq5_v63_25_lo = 0.0;

  // Certified 16-term exponential decomposition on v >= 0 with 5-scale error envelope:
  //   |f(v) - sum_j c_j exp(-mu_j v)| <= e0*e^{-2.5v} + e1*e^{-0.8v} + e2*e^{-0.3v} + e3*e^{-0.03v} + e4
  static constexpr int NMU = 16;
  std::array<I, NMU> mus;
  I lam1, lam2, lam3, lam4;
  std::array<I, NMU> cp, ck1_0, ck1_u, ck2_0, ck2_u;
  double ep[5], ek10[5], ek1u[5], ek20[5], ek2u[5];
  double sv_ek10_far = 0.0, sv_ek1u_far = 0.0, sv_ek20_far = 0.0, sv_ek2u_far = 0.0;

  static std::array<double, NMU> fit_exp_ls(const std::vector<double>& vs,
                                            const std::vector<double>& ys,
                                            const std::array<double, NMU>& md,
                                            double lam0_d) {
    // Normal equations (A^T A + 1e-11 I) c = A^T b in standard double (then rigorously certified in FE_UPWARD!)
    double ATA[NMU][NMU] = {};
    double ATb[NMU] = {};
    for (int i = 0; i < NMU; ++i) ATA[i][i] = 1e-10;
    for (size_t k = 0; k < vs.size(); ++k) {
      double v = vs[k];
      double row[NMU];
      for (int i = 0; i < NMU; ++i) {
        // exp(-(mu_i - lam0)*v) using zero-libm expneg_scalar_hi!
        double arg = (md[i] - lam0_d) * v;
        row[i] = (arg <= 0.0) ? 1.0 : expneg_scalar_hi(arg);
      }
      // Note: weight w(v) = exp(+lam0 * v) cancels with exp(-mu_i * v) -> row[i] = exp(-(mu_i - lam0)*v),
      // and rhs = y_k * exp(+lam0 * v) = y_k / exp(-lam0 * v)!
      double inv_w = expneg_scalar_lo(lam0_d * v);
      if (inv_w < 1e-6) continue;
      double bk = ys[k] / inv_w;
      for (int i = 0; i < NMU; ++i) {
        ATb[i] += row[i] * bk;
        for (int j = 0; j < NMU; ++j) ATA[i][j] += row[i] * row[j];
      }
    }
    // Gauss-Jordan with partial pivoting
    for (int i = 0; i < NMU; ++i) {
      int piv = i;
      for (int r = i + 1; r < NMU; ++r)
        if (abs_d(ATA[r][i]) > abs_d(ATA[piv][i])) piv = r;
      if (piv != i) {
        for (int j = 0; j < NMU; ++j) std::swap(ATA[i][j], ATA[piv][j]);
        std::swap(ATb[i], ATb[piv]);
      }
      double d = ATA[i][i];
      for (int j = i; j < NMU; ++j) ATA[i][j] /= d;
      ATb[i] /= d;
      for (int r = 0; r < NMU; ++r) {
        if (r == i) continue;
        double f = ATA[r][i];
        for (int j = i; j < NMU; ++j) ATA[r][j] -= f * ATA[i][j];
        ATb[r] -= f * ATb[i];
      }
    }
    std::array<double, NMU> out;
    for (int i = 0; i < NMU; ++i) out[i] = ATb[i];
    return out;
  }

  void build(I a_, I b_, I rho_, double vmax_ = 60.0, int NV = 2800) {
    a = a_; b = b_; rho = rho_; vmax = vmax_;
    pts.clear();
    double t_cur = 0.0;
    while (t_cur <= 68.0) {
      I ti(t_cur, t_cur);
      I A = a + b * ti;
      I B = a + I(3.0) * b * ti;
      I d = inv_pos(A * B);
      I bA = b / A;
      I b3B = (I(3.0) * b) / B;
      I th = I(1.0) + bA + b3B;
      I m = th * (I(2.0) * th - I(1.0)) + sq(bA) + sq(b3B);
      I R = B / A;
      I z_ab = (a * b) / sq(A);
      I et = expneg(ti);
      I f = et * sq(d);
      I q_t;
      if (t_cur < 1e-4) {
        I t2 = sq(ti), t3 = t2 * ti;
        I base = I(0.5) - ti * rat_i(1, 3) + t2 * rat_i(1, 8);
        q_t = I(sub_dn(base.l, (t3 * rat_i(1, 30)).h), base.h);
      } else {
        q_t = (I(1.0) - (I(1.0) + ti) * et) / sq(ti);
      }
      I j_ig = (q_t + I(2.0) * b * et / B) / sq(sq(A));
      I s_iv = ti * sq(A);
      pts.push_back({s_iv.l, s_iv.h, ti, R, d, th, m, f, j_ig, bA, z_ab});
      if (t_cur >= 68.0) break;
      double step = std::max(0.00003, t_cur * 0.00015);
      t_cur = std::min(68.0, t_cur + step);
    }
    require(pts.back().s_lo > vmax + 1600.0, "radial table upper s too small");

    std::vector<double> ys, ys_fine;
    double y_cur = 0.0;
    while (y_cur < 40.0) {
      ys.push_back(y_cur);
      y_cur = std::min(40.0, y_cur + std::max(0.0005, y_cur * 0.0020));
    }
    ys.push_back(40.0);
    y_cur = 0.0;
    while (y_cur < 40.0) {
      ys_fine.push_back(y_cur);
      y_cur = std::min(40.0, y_cur + std::max(0.00005, y_cur * 0.00020));
    }
    ys_fine.push_back(40.0);

    // Split v_grid into 4800 quadratic cells on [0, 1] + 3200 quadratic cells on [1, vmax].
    const int NV1 = 4800, NV2 = 3200;
    NV = NV1 + NV2;
    v_grid.resize(NV + 1);
    for (int i = 0; i <= NV1; ++i) {
      double f = double(i) / double(NV1);
      v_grid[i] = (i == NV1) ? 1.0 : mul_dn(f, f);
    }
    for (int i = 1; i <= NV2; ++i) {
      double f = double(i) / double(NV2);
      v_grid[NV1 + i] = (i == NV2) ? vmax : add_dn(1.0, mul_dn(vmax - 1.0, mul_dn(f, f)));
    }
    cells.resize(NV);
    static const I inv_s2 = inv_pos(sqrti(I(2.0)));

    // Self-certified analytic y >= 40 tails for all 5 kernels and sqrt(v)-weighted far-tails:
    // On y >= 40 and any v >= 0, s = v + y^2 >= 1600 => t >= t(1600) > 30.
    // For all t > 0:
    //   0 < s^2 * f = t^2 * exp(-t) * (A / B)^2 <= t^2 * exp(-t),
    //   0 < s^2 * j = 1 - (1 + t)*exp(-t) + 2*b*t^2*exp(-t)/(a + 3*b*t) < 1 - (1 + t/3)*exp(-t) < 1.
    // On t >= t_40 > 30 (> 3), t^2*exp(-t) and t^3*exp(-t) are strictly decreasing, while
    //   int_{40}^inf s^{-2} dy <= int_{40}^inf y^{-4} dy = 1 / (3 * 40^3) = 1 / 192000,
    //   int_{40}^inf sqrt(v) * s^{-2} dy <= int_{40}^inf (1/2) y^{-3} dy = 1 / (4 * 40^2) = 1 / 6400
    // (since (v + y^2)^2 >= (2*sqrt(v)*y) * y^2 = 2*sqrt(v)*y^3 for all v >= 0, y > 0).
    size_t idx_y40 = 0;
    while (idx_y40 + 1 < pts.size() && pts[idx_y40 + 1].s_hi <= 1600.0) ++idx_y40;
    const auto& P40 = pts[idx_y40];
    require(P40.s_lo <= 1600.0 && P40.t.l > 30.0, "y >= 40 tail bracket requires s_lo <= 1600 and t > 30");
    require(P40.R.h <= 3.0 && P40.th.h <= 1.2 && P40.m.h <= 2.0 && P40.z_ab.h < 1.0,
            "y >= 40 monotone profile bounds out of range");
    const I t40_lo(P40.t.l, P40.t.l);
    const I et40 = expneg(t40_lo);
    const I E2(0.0, (sq(t40_lo) * et40).h);
    const I E3(0.0, (sq(t40_lo) * t40_lo * et40).h);
    const I R_all_y40(1.0, 3.0);
    const I d40(0.0, P40.d.h), th40(1.0, P40.th.h), m40(1.0, P40.m.h);
    const I bA40(0.0, P40.b_over_A.h), z40(0.0, P40.z_ab.h);
    const I w2_s2 = I(2.0) * E2, w2t_s2 = I(2.0) * E3, s2_j(0.0, 1.0);
    const I Iy40(0.0, rat_i(1, 192000).h);
    const I Isv_y40(0.0, rat_i(1, 6400).h);

    const I s2_p = w2_s2 * th40;
    const I s2_k10_nonj = w2_s2 * (I(1.0) + I(0.5) * th40 * (I(1.0) + R_all_y40) - z40) - w2t_s2 * th40;
    const I s2_k10 = s2_k10_nonj - I(0.5) * s2_j;
    const I s2_k1u = w2_s2 * d40 * (I(3.0) * th40 - I(1.0) + I(0.5) * m40) - w2t_s2 * d40 * m40;
    const I s2_k20_nonj = (w2_s2 * (I(1.0) + I(1.5) * R_all_y40) - w2t_s2 * th40) * inv_s2
                        - I(0.5) * rho * (w2_s2 * th40);
    const I s2_k20 = s2_k20_nonj - I(0.5) * rho * s2_j;
    const I s2_k2u = (w2_s2 * d40 * (I(3.0) * th40 - I(1.0) + (th40 + I(2.0) * bA40) * R_all_y40)
                   - w2t_s2 * d40 * m40) * inv_s2 - I(0.5) * rho * (w2_s2 * d40 * m40);

    const I p_tail   = s2_p   * Iy40;
    const I k10_tail = s2_k10 * Iy40;
    const I k1u_tail = s2_k1u * Iy40;
    const I k20_tail = s2_k20 * Iy40;
    const I k2u_tail = s2_k2u * Iy40;
    const I sv_k10_nonj_tail = s2_k10_nonj * Isv_y40;
    const I sv_k1u_tail      = s2_k1u      * Isv_y40;
    const I sv_k20_nonj_tail = s2_k20_nonj * Isv_y40;
    const I sv_k2u_tail      = s2_k2u      * Isv_y40;

    for (int iv = 0; iv < NV; ++iv) {
      double v0 = v_grid[iv], v1 = v_grid[iv + 1];
      const auto& yvec = (v1 <= 10.0) ? ys_fine : ys;
      I sum_p(0.0), sum_k1_0(0.0), sum_k1_u(0.0), sum_k2_0(0.0), sum_k2_u(0.0);
      size_t lo_idx = 0;
      for (size_t iy = 0; iy + 1 < yvec.size(); ++iy) {
        double y0 = yvec[iy], y1 = yvec[iy + 1];
        I dy(sub_dn(y1, y0), sub_up(y1, y0));
        double s_min = add_dn(v0, mul_dn(y0, y0));
        double s_max = add_up(v1, mul_up(y1, y1));
        while (lo_idx + 1 < pts.size() && pts[lo_idx + 1].s_hi <= s_min) ++lo_idx;
        size_t hi_idx = lo_idx;
        while (hi_idx + 1 < pts.size() && pts[hi_idx].s_lo < s_max) ++hi_idx;
        const auto& L = pts[lo_idx];
        const auto& H = pts[hi_idx];
        I t_iv(L.t.l, H.t.h);
        I R_iv(L.R.l, H.R.h);
        I d_iv(H.d.l, L.d.h);
        I th_iv(H.th.l, L.th.h);
        I m_iv(H.m.l, L.m.h);
        I f_iv(H.f.l, L.f.h);
        I j_iv(H.j_ig.l, L.j_ig.h);
        I bA_iv(H.b_over_A.l, L.b_over_A.h);
        I z_iv(H.z_ab.l, L.z_ab.h);

        I w2 = I(2.0) * dy * f_iv;
        sum_p = sum_p + w2 * th_iv;
        I a1_0 = I(1.0) + I(0.5) * th_iv * (I(1.0) + R_iv) - z_iv - t_iv * th_iv;
        I a1_1 = d_iv * (I(3.0) * th_iv - I(1.0) + I(0.5) * m_iv - t_iv * m_iv);
        I a2_0 = I(1.0) + I(1.5) * R_iv - t_iv * th_iv;
        I a2_1 = d_iv * (I(3.0) * th_iv - I(1.0) + (th_iv + I(2.0) * bA_iv) * R_iv - t_iv * m_iv);

        sum_k1_0 = sum_k1_0 + w2 * a1_0 - I(0.5) * dy * j_iv;
        sum_k1_u = sum_k1_u + w2 * a1_1;
        sum_k2_0 = sum_k2_0 + w2 * a2_0 * inv_s2 - I(0.5) * rho * (w2 * th_iv + dy * j_iv);
        sum_k2_u = sum_k2_u + w2 * a2_1 * inv_s2 - I(0.5) * rho * (w2 * d_iv * m_iv);
      }
      cells[iv] = {sum_p + p_tail, sum_k1_0 + k10_tail, sum_k1_u + k1u_tail,
                   sum_k2_0 + k20_tail, sum_k2_u + k2u_tail};
    }

    // Singleton enclosure of PROOF.txt eq. (5) weighted, shifted u = 0^+ ratio at witness v_* = 63/25:
    //   ((3/16) * v * (k_{1,0}(v)^2 + k_{2,0}(v)^2) / (19/20 + v/5) - (1/1000)*pi*(v - 73/25)) / p_0(v)
    {
      static const I pi = verified_pi();
      const I vw = rat_i(63, 25);
      I sp_w(0.0), sk10_w(0.0), sk20_w(0.0);
      size_t lo_idx = 0;
      for (size_t iy = 0; iy + 1 < ys_fine.size(); ++iy) {
        double y0 = ys_fine[iy], y1 = ys_fine[iy + 1];
        I dy(sub_dn(y1, y0), sub_up(y1, y0));
        double s_min = add_dn(vw.l, mul_dn(y0, y0));
        double s_max = add_up(vw.h, mul_up(y1, y1));
        while (lo_idx + 1 < pts.size() && pts[lo_idx + 1].s_hi <= s_min) ++lo_idx;
        size_t hi_idx = lo_idx;
        while (hi_idx + 1 < pts.size() && pts[hi_idx].s_lo < s_max) ++hi_idx;
        const auto& L = pts[lo_idx];
        const auto& H = pts[hi_idx];
        I t_iv(L.t.l, H.t.h), R_iv(L.R.l, H.R.h);
        I th_iv(H.th.l, L.th.h), f_iv(H.f.l, L.f.h), j_iv(H.j_ig.l, L.j_ig.h), z_iv(H.z_ab.l, L.z_ab.h);
        I w2 = I(2.0) * dy * f_iv;
        sp_w = sp_w + w2 * th_iv;
        I a1_0 = I(1.0) + I(0.5) * th_iv * (I(1.0) + R_iv) - z_iv - t_iv * th_iv;
        I a2_0 = I(1.0) + I(1.5) * R_iv - t_iv * th_iv;
        sk10_w = sk10_w + w2 * a1_0 - I(0.5) * dy * j_iv;
        sk20_w = sk20_w + w2 * a2_0 * inv_s2 - I(0.5) * rho * (w2 * th_iv + dy * j_iv);
      }
      I p0_w  = sp_w   + p_tail;
      I k10_w = sk10_w + k10_tail;
      I k20_w = sk20_w + k20_tail;
      require(p0_w.l > 0.0, "PROOF.txt eq. (5) witness p_0(63/25) lower bound <= 0");
      I w_eq5 = rat_i(19, 20) + vw * rat_i(1, 5);
      I shift_eq5 = rat_i(1, 1000) * pi * (vw - rat_i(73, 25));
      I eq5_iv = (rat_i(3, 16) * vw * (sq(k10_w) + sq(k20_w)) / w_eq5 - shift_eq5) / p0_w;
      eq5_v63_25_lo = std::max(0.0, eq5_iv.l);
    }

    // Fit 16-term exponential basis on midpoints of cells, then CERTIFY rigorous FE_UPWARD 5-scale
    // error |f(v) - sum c_j e^{-mu_j v}| <= e0*e^{-2.5v} + e1*e^{-0.8v} + e2*e^{-0.3v} + e3*e^{-0.05v} + e4 on ALL v >= 0!
    static const int mu_num[NMU] = {7, 12, 20, 33, 54, 88, 142, 230, 370, 600, 980, 1600, 2600, 4200, 6800, 11500};
    std::array<double, NMU> md;
    for (int j = 0; j < NMU; ++j) {
      mus[j] = rat_i(mu_num[j], 100);
      md[j] = double(mu_num[j]) / 100.0;
    }
    lam1 = rat_i(25, 10); // 2.50
    lam2 = rat_i(8, 10);  // 0.80
    lam3 = rat_i(3, 10);  // 0.30
    lam4 = rat_i(3, 100); // 0.03 (< mu_0 = 0.07)

    std::vector<double> vs_fit, yp, yk10, yk1u, yk20, yk2u;
    for (int iv = 0; iv < NV; iv += 2) {
      double vm = 0.5 * (v_grid[iv] + v_grid[iv + 1]);
      if (vm > 28.0) break;
      vs_fit.push_back(vm);
      yp.push_back(0.5 * (cells[iv].p.l + cells[iv].p.h));
      yk10.push_back(0.5 * (cells[iv].k1_0.l + cells[iv].k1_0.h));
      yk1u.push_back(0.5 * (cells[iv].k1_u.l + cells[iv].k1_u.h));
      yk20.push_back(0.5 * (cells[iv].k2_0.l + cells[iv].k2_0.h));
      yk2u.push_back(0.5 * (cells[iv].k2_u.l + cells[iv].k2_u.h));
    }
    auto fp = fit_exp_ls(vs_fit, yp, md, 0.035);
    auto fk10 = fit_exp_ls(vs_fit, yk10, md, 0.035);
    auto fk1u = fit_exp_ls(vs_fit, yk1u, md, 0.035);
    auto fk20 = fit_exp_ls(vs_fit, yk20, md, 0.035);
    auto fk2u = fit_exp_ls(vs_fit, yk2u, md, 0.035);
    for (int j = 0; j < NMU; ++j) {
      cp[j] = I(fp[j], fp[j]);
      ck1_0[j] = I(fk10[j], fk10[j]);
      ck1_u[j] = I(fk1u[j], fk1u[j]);
      ck2_0[j] = I(fk20[j], fk20[j]);
      ck2_u[j] = I(fk2u[j], fk2u[j]);
    }

    for (int s = 0; s < 5; ++s) ep[s] = ek10[s] = ek1u[s] = ek20[s] = ek2u[s] = 0.0;
    for (int iv = 0; iv < NV; ++iv) {
      double v0 = v_grid[iv], v1 = v_grid[iv + 1], vm = std::min(v1, std::max(v0, 0.5 * (v0 + v1)));
      I v_iv(v0, v1), vm_iv(vm, vm), dv_iv(sub_dn(v0, vm), sub_up(v1, vm));
      I sp_m(0.0), sk10_m(0.0), sk1u_m(0.0), sk20_m(0.0), sk2u_m(0.0);
      I dsp(0.0), dsk10(0.0), dsk1u(0.0), dsk20(0.0), dsk2u(0.0);
      for (int j = 0; j < NMU; ++j) {
        I em_m = expneg(mus[j] * vm_iv);
        I neg_mu_em = (-mus[j]) * expneg(mus[j] * v_iv);
        sp_m   = sp_m   + cp[j]    * em_m;  dsp   = dsp   + cp[j]    * neg_mu_em;
        sk10_m = sk10_m + ck1_0[j] * em_m;  dsk10 = dsk10 + ck1_0[j] * neg_mu_em;
        sk1u_m = sk1u_m + ck1_u[j] * em_m;  dsk1u = dsk1u + ck1_u[j] * neg_mu_em;
        sk20_m = sk20_m + ck2_0[j] * em_m;  dsk20 = dsk20 + ck2_0[j] * neg_mu_em;
        sk2u_m = sk2u_m + ck2_u[j] * em_m;  dsk2u = dsk2u + ck2_u[j] * neg_mu_em;
      }
      I sp = sp_m + dsp * dv_iv, sk10 = sk10_m + dsk10 * dv_iv, sk1u = sk1u_m + dsk1u * dv_iv;
      I sk20 = sk20_m + dsk20 * dv_iv, sk2u = sk2u_m + dsk2u * dv_iv;
      double dp = (cells[iv].p - sp).abs_hi();
      double dk10 = (cells[iv].k1_0 - sk10).abs_hi();
      double dk1u = (cells[iv].k1_u - sk1u).abs_hi();
      double dk20 = (cells[iv].k2_0 - sk20).abs_hi();
      double dk2u = (cells[iv].k2_u - sk2u).abs_hi();
      int bkt = (v_grid[iv + 1] <= 1.0) ? 0 : ((v_grid[iv + 1] <= 3.0) ? 1 : ((v_grid[iv + 1] <= 10.0) ? 2 : 3));
      I lam_b = (bkt == 0) ? lam1 : ((bkt == 1) ? lam2 : ((bkt == 2) ? lam3 : lam4));
      double w = inv_pos(expneg(lam_b * v_iv)).h;
      ep[bkt]   = std::max(ep[bkt],   mul_up(dp,   w));
      ek10[bkt] = std::max(ek10[bkt], mul_up(dk10, w));
      ek1u[bkt] = std::max(ek1u[bkt], mul_up(dk1u, w));
      ek20[bkt] = std::max(ek20[bkt], mul_up(dk20, w));
      ek2u[bkt] = std::max(ek2u[bkt], mul_up(dk2u, w));
    }
    // For v >= vmax = 60:
    // (a) Exponential basis tail sum_j |c_j| e^{-mu_j v} <= (sum_j |c_j| e^{-(mu_j - 0.06)*vmax}) * e^{-0.06 v}
    double tp = 0.0, tk10 = 0.0, tk1u = 0.0, tk20 = 0.0, tk2u = 0.0;
    for (int j = 0; j < NMU; ++j) {
      I dm = mus[j] - lam4;
      require(dm.l > 0.0, "mu_j <= lam4");
      double r_j = expneg(dm * I(vmax)).h;
      tp   = add_up(tp,   mul_up(cp[j].abs_hi(),    r_j));
      tk10 = add_up(tk10, mul_up(ck1_0[j].abs_hi(), r_j));
      tk1u = add_up(tk1u, mul_up(ck1_u[j].abs_hi(), r_j));
      tk20 = add_up(tk20, mul_up(ck2_0[j].abs_hi(), r_j));
      tk2u = add_up(tk2u, mul_up(ck2_u[j].abs_hi(), r_j));
    }
    ep[3]   = std::max(ep[3],   tp);
    ek10[3] = std::max(ek10[3], tk10);
    ek1u[3] = std::max(ek1u[3], tk1u);
    ek20[3] = std::max(ek20[3], tk20);
    ek2u[3] = std::max(ek2u[3], tk2u);

    // (b) True kernel tail on v >= vmax = 60 certified by monotonicity of e^{-t}, sqrt(t)*e^{-t},
    //     t*e^{-t}, t^{3/2}*e^{-t}, and j(t) for t > 1.5, plus exact int_0^inf sqrt(v)*j dy <= pi / (4*vmax).
    I far_p(0.0), far_k10(0.0), far_k1u(0.0), far_k20(0.0), far_k2u(0.0);
    I far_sv_k10_nonj(0.0), far_sv_k1u(0.0), far_sv_k20_nonj(0.0), far_sv_k2u(0.0);
    size_t lo_far = 0;
    for (size_t iy = 0; iy + 1 < ys.size(); ++iy) {
      double y0 = ys[iy], y1 = ys[iy + 1];
      I dy(sub_dn(y1, y0), sub_up(y1, y0));
      double s_min = add_dn(vmax, mul_dn(y0, y0));
      while (lo_far + 1 < pts.size() && pts[lo_far + 1].s_hi <= s_min) ++lo_far;
      const auto& L = pts[lo_far];
      require(L.s_lo <= s_min && L.t.l > 1.5, "far-tail t_min must exceed 1.5 for t^{3/2}*exp(-t) monotonicity");
      I R_all(1.0, 3.0);
      I d_hi(0.0, L.d.h), th_hi(1.0, L.th.h), m_hi(1.0, L.m.h);
      I f_hi(0.0, L.f.h), tf_hi(0.0, (L.t * L.f).h), j_hi(0.0, L.j_ig.h);
      // sqrt(v) <= sqrt(s) = sqrt(t) * (a + b*t): sqrt(t)*A*f = sqrt(t)*e^{-t} / (A * B^2), decreasing for t > 1.5
      I sv_fac = sqrti(L.t) * (a + b * L.t);
      I sv_f_hi(0.0, (sv_fac * L.f).h), sv_tf_hi(0.0, (sv_fac * L.t * L.f).h);
      I bA_hi(0.0, L.b_over_A.h), z_hi(0.0, L.z_ab.h);
      I w2_hi = I(2.0) * dy * f_hi;
      I w2t_hi = I(2.0) * dy * tf_hi;
      I sw2_hi = I(2.0) * dy * sv_f_hi;
      I sw2t_hi = I(2.0) * dy * sv_tf_hi;
      far_p = far_p + w2_hi * th_hi;
      far_k10 = far_k10 + w2_hi * (I(1.0) + I(0.5) * th_hi * (I(1.0) + R_all) - z_hi) - w2t_hi * th_hi - I(0.5) * dy * j_hi;
      far_k1u = far_k1u + w2_hi * d_hi * (I(3.0) * th_hi - I(1.0) + I(0.5) * m_hi) - w2t_hi * d_hi * m_hi;
      far_k20 = far_k20 + w2_hi * (I(1.0) + I(1.5) * R_all) * inv_s2 - w2t_hi * th_hi * inv_s2 - I(0.5) * rho * (w2_hi * th_hi + dy * j_hi);
      far_k2u = far_k2u + w2_hi * d_hi * (I(3.0) * th_hi - I(1.0) + (th_hi + I(2.0) * bA_hi) * R_all) * inv_s2
                        - w2t_hi * d_hi * m_hi * inv_s2 - I(0.5) * rho * (w2_hi * d_hi * m_hi);
      far_sv_k10_nonj = far_sv_k10_nonj + sw2_hi * (I(1.0) + I(0.5) * th_hi * (I(1.0) + R_all) - z_hi) - sw2t_hi * th_hi;
      far_sv_k1u = far_sv_k1u + sw2_hi * d_hi * (I(3.0) * th_hi - I(1.0) + I(0.5) * m_hi) - sw2t_hi * d_hi * m_hi;
      far_sv_k20_nonj = far_sv_k20_nonj + sw2_hi * (I(1.0) + I(1.5) * R_all) * inv_s2 - sw2t_hi * th_hi * inv_s2 - I(0.5) * rho * (sw2_hi * th_hi);
      far_sv_k2u = far_sv_k2u + sw2_hi * d_hi * (I(3.0) * th_hi - I(1.0) + (th_hi + I(2.0) * bA_hi) * R_all) * inv_s2
                              - sw2t_hi * d_hi * m_hi * inv_s2 - I(0.5) * rho * (sw2_hi * d_hi * m_hi);
    }
    ep[4]   = (far_p   + p_tail).abs_hi();
    ek10[4] = (far_k10 + k10_tail).abs_hi();
    ek1u[4] = (far_k1u + k1u_tail).abs_hi();
    ek20[4] = (far_k20 + k20_tail).abs_hi();
    ek2u[4] = (far_k2u + k2u_tail).abs_hi();
    // Since 0 < j < (v + y^2)^{-2} for all y >= 0, int_0^inf sqrt(v)*j dy <= pi / (4*v) <= pi / (4*vmax) on v >= vmax:
    const I sv_j_all(0.0, (verified_pi() / (I(4.0) * I(vmax))).h);
    sv_ek10_far = (far_sv_k10_nonj + sv_k10_nonj_tail - I(0.5) * sv_j_all).abs_hi();
    sv_ek1u_far = (far_sv_k1u      + sv_k1u_tail).abs_hi();
    sv_ek20_far = (far_sv_k20_nonj + sv_k20_nonj_tail - I(0.5) * rho * sv_j_all).abs_hi();
    sv_ek2u_far = (far_sv_k2u      + sv_k2u_tail).abs_hi();
  }
};

// ============================================================================
// 4. Theorem 1: Closed-Form Certified Exponential-Basis 4D R3 Flow Certifier
// ============================================================================
struct TailModel {
  bool enabled = false;
  std::vector<I> mus;
  std::vector<I> a_phi;
  std::vector<I> c1;
  std::vector<I> c2;
};

struct R3CertResult {
  double alpha_hi;
  double min_P_lo;
  double uncond_alpha_lo;
  int boxes_checked;
};

struct J4 {
  I f;
  std::array<I, 4> d;
  static J4 cst(I c) { return {c, {I(0.0), I(0.0), I(0.0), I(0.0)}}; }
  static J4 var(I v, int k) {
    J4 r = cst(v);
    r.d[k] = I(1.0);
    return r;
  }
  J4 operator+(const J4& o) const {
    return {f + o.f, {d[0] + o.d[0], d[1] + o.d[1], d[2] + o.d[2], d[3] + o.d[3]}};
  }
  J4 operator-(const J4& o) const {
    return {f - o.f, {d[0] - o.d[0], d[1] - o.d[1], d[2] - o.d[2], d[3] - o.d[3]}};
  }
  J4 operator*(const J4& o) const {
    return {f * o.f, {
      f * o.d[0] + d[0] * o.f, f * o.d[1] + d[1] * o.f,
      f * o.d[2] + d[2] * o.f, f * o.d[3] + d[3] * o.f
    }};
  }
};
inline J4 operator*(I c, const J4& a) {
  return {c * a.f, {c * a.d[0], c * a.d[1], c * a.d[2], c * a.d[3]}};
}
inline J4 sq_j4(const J4& a) {
  I two_f = I(2.0) * a.f;
  return {sq(a.f), {two_f * a.d[0], two_f * a.d[1], two_f * a.d[2], two_f * a.d[3]}};
}
inline J4 inv_j4(const J4& a) {
  I iv = inv_pos(a.f), m = -sq(iv);
  return {iv, {m * a.d[0], m * a.d[1], m * a.d[2], m * a.d[3]}};
}
inline J4 sqrt_j4(const J4& a) {
  I s = sqrti(a.f), fac = inv_pos(I(2.0) * s);
  return {s, {fac * a.d[0], fac * a.d[1], fac * a.d[2], fac * a.d[3]}};
}
inline J4 expneg_j4(const J4& a) {
  I e = expneg(a.f), m = -e;
  return {e, {m * a.d[0], m * a.d[1], m * a.d[2], m * a.d[3]}};
}

// Certify R3 Conditioned Polarized Flow on a profile across u in (0, U_max]
// using the exact closed-form 3D Gaussian convolution of the certified 16-term exponential basis
// enclosed via 4D forward-mode Mean-Value Theorem (J4) + closed-form Cauchy-Schwarz error envelope!
R3CertResult certify_r3_profile(const PureKernelTable& tbl,
                                double U_max, I beta_corr, double target_alpha,
                                const TailModel& tail) {
  static const I pi = verified_pi();
  const I gamma_w = rat_i(1, 25); // 0.04
  const I inv_w_denom = inv_pos(I(1.0) + rat_i(11, 2) * gamma_w); // 50/61

  // 1. Unconditioned PROOF.txt eq. (5) weighted, shifted lower bound at u = 0^+, witness v_* = 63/25
  double uncond_lo = tbl.eq5_v63_25_lo;

  // Exact closed-form 3D Gaussian convolution on a 4D box (u, a3, rv, th) — ZERO 3D loop!
  auto eval_box = [&](I u_iv, I a3_iv, I rv_iv, I th_iv, double& a_out, double& p_lo_out) {
    I c2_iv = u_iv * I(0.5);
    I a3_2 = sq(a3_iv);
    I b3_2 = I(1.0) - a3_2;
    if (b3_2.l < 0.0) b3_2 = I(0.0, b3_2.h);
    I r3_iv = I(1.0) - I(2.0) * a3_2;
    I sig_x2 = c2_iv * a3_2; // (c * a3)^2
    I sig_y2 = c2_iv * b3_2; // (c * b3)^2
    I vW_iv = sq(rv_iv);
    I w_lo_iv = (I(1.0) + gamma_w * (I(vW_iv.l) / I(c2_iv.h))) * inv_w_denom;
    double w_lo = w_lo_iv.l;

    I sth, cth;
    sincos_small_nonneg(th_iv, sth, cth);
    I vx_iv = rv_iv * cth;
    I vy_iv = rv_iv * sth;
    I vx2 = sq(vx_iv), vy2 = sq(vy_iv);

    // 4D Mean-Value Theorem evaluation around box midpoint (eliminates alternating-sum dependency blowup!)
    double um_d  = std::min(u_iv.h,  std::max(u_iv.l,  0.5 * (u_iv.l  + u_iv.h)));
    double a3m_d = std::min(a3_iv.h, std::max(a3_iv.l, 0.5 * (a3_iv.l + a3_iv.h)));
    double rvm_d = std::min(rv_iv.h, std::max(rv_iv.l, 0.5 * (rv_iv.l + rv_iv.h)));
    double thm_d = std::min(th_iv.h, std::max(th_iv.l, 0.5 * (th_iv.l + th_iv.h)));
    I du(sub_dn(u_iv.l, um_d), sub_up(u_iv.h, um_d));
    I da3(sub_dn(a3_iv.l, a3m_d), sub_up(a3_iv.h, a3m_d));
    I drv(sub_dn(rv_iv.l, rvm_d), sub_up(rv_iv.h, rvm_d));
    I dth(sub_dn(th_iv.l, thm_d), sub_up(th_iv.h, thm_d));

    I um(um_d), a3m(a3m_d), rvm(rvm_d), thm(thm_d);
    I c2m = um * I(0.5), a3m_2 = sq(a3m), b3m_2 = I(1.0) - a3m_2;
    I sx2m = c2m * a3m_2, sy2m = c2m * b3m_2;
    I sthm, cthm;
    sincos_small_nonneg(thm, sthm, cthm);
    I vxm = rvm * cthm, vym = rvm * sthm, vx2m = sq(vxm), vy2m = sq(vym);

    I P_m(0.0), S1x_m(0.0), S1y_m(0.0), S2x_m(0.0), S2y_m(0.0);
    for (int j = 0; j < PureKernelTable::NMU; ++j) {
      I mu = tbl.mus[j];
      I fx = I(1.0) + I(2.0) * mu * sx2m;
      I fy = I(1.0) + I(2.0) * mu * sy2m;
      I fn = I(1.0) + I(2.0) * mu * c2m;
      I ifx = inv_pos(fx), ify = inv_pos(fy);
      I gj = expneg(mu * (vx2m * ifx + vy2m * ify)) * inv_pos(sqrti(fx * fy * fn));
      I k1c = tbl.ck1_0[j] + um * tbl.ck1_u[j];
      I k2c = tbl.ck2_0[j] + um * tbl.ck2_u[j];
      P_m   = P_m   + tbl.cp[j] * gj;
      S1x_m = S1x_m + k1c * (ifx * gj);
      S1y_m = S1y_m + k1c * (ify * gj);
      S2x_m = S2x_m + k2c * (ifx * gj);
      S2y_m = S2y_m + k2c * (ify * gj);
    }
    I C1x_m = vxm * S1x_m, C1y_m = vym * S1y_m, C2x_m = vxm * S2x_m, C2y_m = vym * S2y_m;

    J4 u_j = J4::var(u_iv, 0), a3_j = J4::var(a3_iv, 1), rv_j = J4::var(rv_iv, 2);
    J4 sth_j = {sth, {I(0.0), I(0.0), I(0.0), cth}};
    J4 cth_j = {cth, {I(0.0), I(0.0), I(0.0), -sth}};
    J4 c2_j = I(0.5) * u_j, a3_2j = sq_j4(a3_j), b3_2j = J4::cst(I(1.0)) - a3_2j;
    J4 sx2_j = c2_j * a3_2j, sy2_j = c2_j * b3_2j;
    J4 vx_j = rv_j * cth_j, vy_j = rv_j * sth_j;
    J4 vx2_j = sq_j4(vx_j), vy2_j = sq_j4(vy_j);

    J4 P_j = J4::cst(I(0.0)), S1x_j = J4::cst(I(0.0)), S1y_j = J4::cst(I(0.0));
    J4 S2x_j = J4::cst(I(0.0)), S2y_j = J4::cst(I(0.0));
    for (int j = 0; j < PureKernelTable::NMU; ++j) {
      I mu = tbl.mus[j], two_mu = I(2.0) * mu;
      J4 fx = J4::cst(I(1.0)) + two_mu * sx2_j;
      J4 fy = J4::cst(I(1.0)) + two_mu * sy2_j;
      J4 fn = J4::cst(I(1.0)) + two_mu * c2_j;
      J4 ifx = inv_j4(fx), ify = inv_j4(fy);
      J4 gj = expneg_j4(mu * (vx2_j * ifx + vy2_j * ify)) * inv_j4(sqrt_j4(fx * fy * fn));
      J4 k1c = J4::cst(tbl.ck1_0[j]) + tbl.ck1_u[j] * u_j;
      J4 k2c = J4::cst(tbl.ck2_0[j]) + tbl.ck2_u[j] * u_j;
      P_j   = P_j   + tbl.cp[j] * gj;
      S1x_j = S1x_j + k1c * (ifx * gj);
      S1y_j = S1y_j + k1c * (ify * gj);
      S2x_j = S2x_j + k2c * (ifx * gj);
      S2y_j = S2y_j + k2c * (ify * gj);
    }
    J4 C1x_j = vx_j * S1x_j, C1y_j = vy_j * S1y_j, C2x_j = vx_j * S2x_j, C2y_j = vy_j * S2y_j;

    auto mvt_clamp = [&](I fm, const J4& jt) -> I {
      I mv = fm + jt.d[0] * du + jt.d[1] * da3 + jt.d[2] * drv + jt.d[3] * dth;
      return intersect_i(jt.f, mv);
    };
    I P_c    = mvt_clamp(P_m,   P_j);
    I cK1_re = mvt_clamp(C1x_m, C1x_j);
    I cK1_im = mvt_clamp(C1y_m, C1y_j);
    I cK2_re = mvt_clamp(C2x_m, C2x_j);
    I cK2_im = mvt_clamp(C2y_m, C2y_j);

    // Closed-form 4-scale Cauchy-Schwarz error envelope
    auto eval_env = [&](I lam, double& g_hi, double& gx_hi, double& gy_hi) {
      I fx0 = I(1.0) + I(2.0) * lam * sig_x2;
      I fy0 = I(1.0) + I(2.0) * lam * sig_y2;
      I fn0 = I(1.0) + I(2.0) * lam * c2_iv;
      I inv_fx0 = inv_pos(fx0), inv_fy0 = inv_pos(fy0);
      I g0 = expneg(lam * (vx2 * inv_fx0 + vy2 * inv_fy0)) * inv_pos(sqrti(fx0 * fy0 * fn0));
      I mx0 = sqrti(vx2 * sq(inv_fx0) + sig_x2 * inv_fx0);
      I my0 = sqrti(vy2 * sq(inv_fy0) + sig_y2 * inv_fy0);
      g_hi = g0.h;
      gx_hi = mul_up(g0.h, mx0.h);
      gy_hi = mul_up(g0.h, my0.h);
    };
    double gs[5], gsx[5], gsy[5];
    eval_env(tbl.lam1, gs[0], gsx[0], gsy[0]);
    eval_env(tbl.lam2, gs[1], gsx[1], gsy[1]);
    eval_env(tbl.lam3, gs[2], gsx[2], gsy[2]);
    eval_env(tbl.lam4, gs[3], gsx[3], gsy[3]);
    gs[4] = 1.0;
    gsx[4] = sqrti(vx2 + sig_x2).h;
    gsy[4] = sqrti(vy2 + sig_y2).h;
    double ep_hi = 0.0, ek1x = 0.0, ek1y = 0.0, ek2x = 0.0, ek2y = 0.0;
    for (int s = 0; s < 5; ++s) {
      ep_hi = add_up(ep_hi, mul_up(tbl.ep[s], gs[s]));
      double ek1 = add_up(tbl.ek10[s], mul_up(u_iv.h, tbl.ek1u[s]));
      double ek2 = add_up(tbl.ek20[s], mul_up(u_iv.h, tbl.ek2u[s]));
      ek1x = add_up(ek1x, mul_up(ek1, gsx[s]));
      ek1y = add_up(ek1y, mul_up(ek1, gsy[s]));
      ek2x = add_up(ek2x, mul_up(ek2, gsx[s]));
      ek2y = add_up(ek2y, mul_up(ek2, gsy[s]));
    }

    P_c    = P_c    + I(-ep_hi, ep_hi);
    cK1_re = cK1_re + I(-ek1x, ek1x);
    cK1_im = cK1_im + I(-ek1y, ek1y);
    cK2_re = cK2_re + I(-ek2x, ek2x);
    cK2_im = cK2_im + I(-ek2y, ek2y);

    // Optional closed-form analytic Gaussian-basis tail contribution (Theorem 3!)
    if (tail.enabled) {
      for (size_t m = 0; m < tail.mus.size(); ++m) {
        I mu = tail.mus[m];
        I bet = mu * c2_iv;
        I fx = I(1.0) + bet * (I(1.0) - r3_iv);
        I fy = I(1.0) + bet * (I(1.0) + r3_iv);
        I fn = I(1.0) + I(2.0) * bet;
        I inv_fx = inv_pos(fx), inv_fy = inv_pos(fy), inv_fn = inv_pos(fn);
        I ex_arg = mu * vx2 * inv_fx + mu * vy2 * inv_fy;
        I gt0 = expneg(ex_arg) * inv_pos(sqrti(fx * fy));
        I gt3 = gt0 * inv_pos(sqrti(fn));
        I term_p = bet * (I(1.0) - r3_iv) * inv_fx + bet * (I(1.0) + r3_iv) * inv_fy
                 + I(2.0) * bet * inv_fn + I(2.0) * mu * vx2 * sq(inv_fx) + I(2.0) * mu * vy2 * sq(inv_fy) - I(3.0);
        P_c = P_c + tail.a_phi[m] * sq(mu) * gt3 * term_p;
      }
    }

    p_lo_out = P_c.l;
    I k_sq = sq(cK1_re) + sq(cK1_im) + sq(cK2_re) + sq(cK2_im);
    I lhs = rat_i(3, 16) * k_sq / I(w_lo);
    I corr = beta_corr * pi * (vW_iv - rat_i(89, 2) * u_iv);
    I num_req = lhs - corr;
    if (num_req.h <= 0.0) {
      a_out = 0.0;
    } else if (P_c.l <= 0.0) {
      a_out = 1e30;
    } else {
      a_out = (I(num_req.h) / I(P_c.l)).h;
    }
  };

  struct Box4D { I u, a3, rv, th; int depth; };
  std::vector<Box4D> stack;
  std::vector<double> u_edges = {0.0, 0.002, 0.006, 0.014, 0.028, 0.050, 0.085, 0.140};
  std::vector<double> us;
  for (double ue : u_edges) if (ue < U_max - 1e-12) us.push_back(ue);
  us.push_back(U_max);

  const double a3_max = inv_pos(sqrti(I(2.0))).h;
  const int NA3 = 6;
  std::vector<double> a3_edges(NA3 + 1);
  for (int i = 0; i <= NA3; ++i) a3_edges[i] = (i == NA3) ? a3_max : div_dn(mul_dn(a3_max, double(i)), double(NA3));
  static const double rv_edges[16] = {
    0.0, 0.04, 0.10, 0.18, 0.28, 0.40, 0.55, 0.75, 0.98, 1.24, 1.54, 1.88, 2.28, 2.75, 3.32, 4.00
  };
  const int NTH = 4;
  I hpi = pi * I(0.5);

  for (size_t iu = 0; iu + 1 < us.size(); ++iu)
    for (int ia = 0; ia < NA3; ++ia)
      for (int irv = 0; irv < 15; ++irv)
        for (int ith = 0; ith < NTH; ++ith) {
          I th0 = hpi * rat_i(ith, NTH);
          I th1 = (ith + 1 == NTH) ? hpi : (hpi * rat_i(ith + 1, NTH));
          stack.push_back({I(us[iu], us[iu+1]), I(a3_edges[ia], a3_edges[ia+1]),
                           I(rv_edges[irv], rv_edges[irv+1]), I(th0.l, th1.h), 0});
        }

  double worst_alpha = 0.0;
  double min_P_lo = 1e30;
  int boxes_checked = 0;
  std::string worst_info;

  while (!stack.empty()) {
    Box4D bx = stack.back();
    stack.pop_back();
    double a_hi = 0.0, p_lo = 0.0;
    eval_box(bx.u, bx.a3, bx.rv, bx.th, a_hi, p_lo);
    ++boxes_checked;
    if ((a_hi == 0.0 || p_lo > 0.0) && a_hi < target_alpha) {
      if (a_hi > worst_alpha) worst_alpha = a_hi;
      if (a_hi > 0.0 && p_lo < min_P_lo) min_P_lo = p_lo;
      continue;
    }
    if (bx.depth >= 20) {
      if (a_hi > worst_alpha) {
        worst_alpha = a_hi;
        std::ostringstream oss;
        oss << "depth=" << bx.depth << " u=[" << bx.u.l << "," << bx.u.h << "] a3=[" << bx.a3.l << "," << bx.a3.h
            << "] rv=[" << bx.rv.l << "," << bx.rv.h << "] th=[" << bx.th.l << "," << bx.th.h << "] Pc.l=" << p_lo;
        worst_info = oss.str();
      }
      if (a_hi > 0.0 && p_lo < min_P_lo) min_P_lo = p_lo;
      continue;
    }
    double s_rv = bx.rv.width() * 0.60;
    double s_th = bx.th.width() * std::max(0.25, bx.rv.h) * 0.60;
    double s_u  = (bx.u.width() / std::max(0.005, U_max)) * 0.80;
    double s_a3 = bx.a3.width() * 0.80;
    if (s_rv >= s_th && s_rv >= s_u && s_rv >= s_a3) {
      double m = 0.5 * (bx.rv.l + bx.rv.h);
      stack.push_back({bx.u, bx.a3, I(bx.rv.l, m), bx.th, bx.depth + 1});
      stack.push_back({bx.u, bx.a3, I(m, bx.rv.h), bx.th, bx.depth + 1});
    } else if (s_th >= s_u && s_th >= s_a3) {
      double m = 0.5 * (bx.th.l + bx.th.h);
      stack.push_back({bx.u, bx.a3, bx.rv, I(bx.th.l, m), bx.depth + 1});
      stack.push_back({bx.u, bx.a3, bx.rv, I(m, bx.th.h), bx.depth + 1});
    } else if (s_u >= s_a3) {
      double m = 0.5 * (bx.u.l + bx.u.h);
      stack.push_back({I(bx.u.l, m), bx.a3, bx.rv, bx.th, bx.depth + 1});
      stack.push_back({I(m, bx.u.h), bx.a3, bx.rv, bx.th, bx.depth + 1});
    } else {
      double m = 0.5 * (bx.a3.l + bx.a3.h);
      stack.push_back({bx.u, I(bx.a3.l, m), bx.rv, bx.th, bx.depth + 1});
      stack.push_back({bx.u, I(m, bx.a3.h), bx.rv, bx.th, bx.depth + 1});
    }
  }

  // 2b. Certify strict global positivity P_c(u, a3, W) > 0 across all rv <= R_far = 4.0 directly from
  //     the non-negative 1D radial kernel table (zero alternating exponential-fit dependency):
  //     E[V] = vW + 2*c^2 <= 16 + U_max => P(V <= vmax) >= 1 - (16 + U_max)/vmax.
  const I U_hi(U_max, U_max);
  double min_p1d = 1e30;
  for (size_t iv = 0; iv < tbl.cells.size(); ++iv) {
    I v_iv(tbl.v_grid[iv], tbl.v_grid[iv + 1]);
    I pt = tbl.cells[iv].p;
    if (tail.enabled) {
      for (size_t m = 0; m < tail.mus.size(); ++m) {
        I mu = tail.mus[m], mv = mu * v_iv;
        pt = pt + tail.a_phi[m] * sq(mu) * (I(2.0) * mv - I(3.0)) * expneg(mv);
      }
    }
    if (pt.l < min_p1d) min_p1d = pt.l;
  }
  if (tail.enabled) {
    for (size_t m = 0; m < tail.mus.size(); ++m)
      require((I(2.0) * tail.mus[m] * I(tbl.vmax) - I(3.0)).l > 0.0, "tail p_tail sign on v >= vmax");
  }
  require(min_p1d > 0.0, "1D radial kernel min_p1d <= 0");
  I markov_prob_lo = I(1.0) - (I(16.0) + U_hi) / I(tbl.vmax);
  require(markov_prob_lo.l > 0.0, "Markov probability lower bound <= 0");
  double global_P_lo = mul_dn(markov_prob_lo.l, min_p1d);
  if (global_P_lo < min_P_lo) min_P_lo = global_P_lo;
  require(min_P_lo > 0.0, "certified min_P_lo <= 0");

  // 3. Self-certifying FE_UPWARD far-tail check for rv >= R_far = 4.0 (vW >= 16.0), directly from 1D table:
  //    Pointwise |(W_C + Sigma G_C) * k_i(V, u)| <= sqrt(V) * |k_i(V, u)|.
  //    Splitting at V_cut = 9.0 (sqrt(V_cut) = 3.0): when rv >= 4.0 and V < 9.0, |Sigma G_C| > 4.0 - 3.0 = 1.0,
  //    so P(V < 9.0) <= P(G_1^2 + G_2^2 > 1 / c_max^2) = exp(-1 / (2 * c_max^2))!
  require(rv_edges[15] == 4.0, "exact dyadic R_far = 4.0 join required");
  const I c2_max = U_hi * I(0.5);
  double S1_all = add_up(tbl.sv_ek10_far, mul_up(U_max, tbl.sv_ek1u_far));
  double S2_all = add_up(tbl.sv_ek20_far, mul_up(U_max, tbl.sv_ek2u_far));
  double S1_ge9 = S1_all, S2_ge9 = S2_all;
  for (size_t iv = 0; iv < tbl.cells.size(); ++iv) {
    double sv_hi = sqrti(I(tbl.v_grid[iv + 1])).h;
    double k1_hi = add_up(tbl.cells[iv].k1_0.abs_hi(), mul_up(U_max, tbl.cells[iv].k1_u.abs_hi()));
    double k2_hi = add_up(tbl.cells[iv].k2_0.abs_hi(), mul_up(U_max, tbl.cells[iv].k2_u.abs_hi()));
    double sv_k1 = mul_up(sv_hi, k1_hi), sv_k2 = mul_up(sv_hi, k2_hi);
    S1_all = std::max(S1_all, sv_k1);
    S2_all = std::max(S2_all, sv_k2);
    if (tbl.v_grid[iv + 1] > 9.0) {
      S1_ge9 = std::max(S1_ge9, sv_k1);
      S2_ge9 = std::max(S2_ge9, sv_k2);
    }
  }
  double rayleigh_tail_hi = expneg(inv_pos(I(2.0) * c2_max)).h;
  I K1_far_hi(add_up(S1_ge9, mul_up(S1_all, rayleigh_tail_hi)));
  I K2_far_hi(add_up(S2_ge9, mul_up(S2_all, rayleigh_tail_hi)));
  I w_far_lo = (I(1.0) + gamma_w * (I(16.0) / c2_max)) * inv_w_denom;
  I far_lhs_hi = rat_i(3, 16) * (sq(K1_far_hi) + sq(K2_far_hi)) / I(w_far_lo.l);
  I far_rhs_lo = beta_corr * pi * (I(16.0) - rat_i(89, 2) * U_hi);
  require(far_lhs_hi.h < far_rhs_lo.l, "self-certified far-tail vW >= 16.0 check failed");
  if (!worst_info.empty() && worst_alpha >= target_alpha) {
    std::cerr << "[R3_WORST] alpha=" << worst_alpha << " (boxes=" << boxes_checked << ") | " << worst_info << "\n";
  }
  return {worst_alpha, min_P_lo, uncond_lo, boxes_checked};
}

// ============================================================================
// 5. Theorem 2: Zero-libm Outward Enclosure of Psi_nuh^alg & B_nuh^alg(v)
// ============================================================================
struct ZPolarGrid {
  struct ZCell {
    I r, th, s_th, c_th, w;
    I rm, s_thm, c_thm, ex_r, pref_r, pref_dr, pref_mid;
    I dr, dth, dr_dth, half_drp2, half_drm2, half_dtp2, half_dtm2;
  };
  std::vector<ZCell> cells;
  I tail_r_lo; // 5.5

  void init() {
    // Delta_alg(L, R) is symmetric under theta -> pi - theta (swaps A and B),
    // so we integrate over theta in [0, pi/2] with exact gap-free subintervals.
    const int NR1 = 340, NR2 = 40, NTH = 280;
    I pi = verified_pi();
    I hpi = pi * I(0.5);
    I c4_pi = I(4.0) / pi;
    cells.clear();
    std::vector<double> r_ed;
    for (int i = 0; i <= NR1; ++i) {
      double f = double(i) / double(NR1);
      r_ed.push_back((i == NR1) ? 3.6 : mul_dn(3.6, mul_dn(f, f)));
    }
    for (int i = 1; i <= NR2; ++i) r_ed.push_back(add_dn(3.6, div_dn(mul_dn(1.9, double(i)), double(NR2))));
    r_ed.back() = 5.5;

    std::vector<double> t_pts(NTH);
    t_pts[0] = 0.0;
    for (int k = 1; k < NTH; ++k) t_pts[k] = mul_dn(hpi.l, div_dn(double(k), double(NTH)));

    for (size_t ir = 0; ir + 1 < r_ed.size(); ++ir) {
      double r0 = r_ed[ir], r1 = r_ed[ir + 1];
      double rm_d = std::min(r1, std::max(r0, 0.5 * (r0 + r1)));
      I r_iv(r0, r1), rm_iv(rm_d, rm_d);
      I dr_iv(sub_dn(r1, r0), sub_up(r1, r0));
      I drp(sub_dn(r1, rm_d), sub_up(r1, rm_d));
      I drm(sub_dn(rm_d, r0), sub_up(rm_d, r0));
      I hdrp2 = sq(drp) * I(0.5), hdrm2 = sq(drm) * I(0.5);
      I ex_r = expneg(sq(r_iv)), ex_rm = expneg(sq(rm_iv));
      I pref_r = c4_pi * r_iv * ex_r;
      I pref_dr = c4_pi * (I(1.0) - I(2.0) * sq(r_iv)) * ex_r;
      I pref_mid = c4_pi * rm_iv * ex_rm;
      I wr = expneg(sq(I(r0))) - expneg(sq(I(r1)));

      for (int k = 0; k < NTH; ++k) {
        double t0 = t_pts[k];
        bool last = (k + 1 == NTH);
        double t1_lo = last ? hpi.l : t_pts[k + 1];
        double t1_hi = last ? hpi.h : t_pts[k + 1];
        double tm_d = std::min(t1_lo, std::max(t0, 0.5 * (t0 + t1_lo)));
        I th_box(t0, t1_hi), tm_iv(tm_d, tm_d);
        I dth_iv(sub_dn(t1_lo, t0), sub_up(t1_hi, t0));
        I dtp(sub_dn(t1_lo, tm_d), sub_up(t1_hi, tm_d));
        I dtm(sub_dn(tm_d, t0), sub_up(tm_d, t0));
        I hdtp2 = sq(dtp) * I(0.5), hdtm2 = sq(dtm) * I(0.5);
        I s_th, c_th, s_thm, c_thm;
        sincos_small_nonneg(th_box, s_th, c_th);
        sincos_small_nonneg(tm_iv, s_thm, c_thm);
        I w_cell = wr * (dth_iv / hpi);
        cells.push_back({r_iv, th_box, s_th, c_th, w_cell,
                         rm_iv, s_thm, c_thm, ex_r, pref_r, pref_dr, pref_mid,
                         dr_iv, dth_iv, dr_iv * dth_iv, hdrp2, hdrm2, hdtp2, hdtm2});
      }
    }
    tail_r_lo = I(5.5);
  }
};

// Double-rationalized cos(theta)-free polar enclosure of Delta_alg(L, R):
//   P = |A||B| = sqrt((L^2 - R^2)^2 + 4 L^2 R^2 sin^2 th),
//   S0 = |A| + |B| = sqrt(2 (L^2 + R^2 + P)),
//   rad = sqrt(P^2 + nuh * S0 * (2 (L^2 - R^2) + nuh * S0)).
inline I delta_alg_polar_iv(I rad_L, I s_th, I /*c_th*/, I R_iv, I nuh) {
  I L2 = sq(rad_L);
  I R2 = sq(R_iv);
  I re_ab = L2 - R2;
  I im2 = I(4.0) * L2 * R2 * sq(s_th);
  I P2 = sq(re_ab) + im2;
  I P = sqrti(P2);
  I S0 = sqrti(I(2.0) * (L2 + R2 + P));
  if (S0.l <= 1e-8) return I(0.0, mul_up(2.0, nuh.h));
  I M = I(2.0) * re_ab + nuh * S0;
  I rad2 = P2 + nuh * S0 * M;
  if (rad2.l < 0.0) rad2 = I(0.0, rad2.h);
  I rad = sqrti(rad2);
  I denom = P + rad;
  if (denom.l <= 1e-12) return I(0.0, mul_up(2.0, nuh.h));

  I val;
  if (re_ab.l > 0.0) {
    I t1 = inv_pos(P + re_ab);
    I t2 = inv_pos(rad + re_ab + nuh * S0);
    val = I(2.0) * nuh - (nuh * im2 / denom) * (t1 + t2);
  } else {
    I D = -re_ab;
    I Dm = D - nuh * S0;
    if (Dm.l > 0.0) {
      I t1 = inv_pos(P + D);
      I t2 = inv_pos(rad + Dm);
      val = (nuh * im2 / denom) * (t1 + t2);
    } else {
      val = nuh * (I(1.0) + M / denom);
    }
  }
  return I(std::max(0.0, val.l), std::min(mul_up(2.0, nuh.h), val.h));
}

// Forward-mode interval autodiff types G2 (in r, theta) and G1 (in R)
struct G2 {
  I f, dr, dt;
  static G2 cst(I c) { return {c, I(0.0), I(0.0)}; }
  G2 operator+(const G2& o) const { return {f + o.f, dr + o.dr, dt + o.dt}; }
  G2 operator-(const G2& o) const { return {f - o.f, dr - o.dr, dt - o.dt}; }
  G2 operator-() const { return {-f, -dr, -dt}; }
  G2 operator*(const G2& o) const { return {f * o.f, f * o.dr + dr * o.f, f * o.dt + dt * o.f}; }
};
inline G2 operator*(I c, const G2& a) { return {c * a.f, c * a.dr, c * a.dt}; }
inline G2 sq_g(const G2& a) { return {sq(a.f), I(2.0) * a.f * a.dr, I(2.0) * a.f * a.dt}; }
inline G2 inv_g(const G2& a) {
  I iv = inv_pos(a.f), m = -sq(iv);
  return {iv, m * a.dr, m * a.dt};
}
inline G2 sqrt_g(const G2& a) {
  I s = sqrti(a.f), fac = inv_pos(I(2.0) * s);
  return {s, fac * a.dr, fac * a.dt};
}

struct G1 {
  I f, dR;
  static G1 cst(I c) { return {c, I(0.0)}; }
  G1 operator+(const G1& o) const { return {f + o.f, dR + o.dR}; }
  G1 operator-(const G1& o) const { return {f - o.f, dR - o.dR}; }
  G1 operator-() const { return {-f, -dR}; }
  G1 operator*(const G1& o) const { return {f * o.f, f * o.dR + dR * o.f}; }
};
inline G1 operator*(I c, const G1& a) { return {c * a.f, c * a.dR}; }
inline G1 sq_g(const G1& a) { return {sq(a.f), I(2.0) * a.f * a.dR}; }
inline G1 inv_g(const G1& a) {
  I iv = inv_pos(a.f);
  return {iv, (-sq(iv)) * a.dR};
}
inline G1 sqrt_g(const G1& a) {
  I s = sqrti(a.f);
  return {s, inv_pos(I(2.0) * s) * a.dR};
}

template <typename GT>
inline bool delta_alg_jet(const GT& rad_L, const GT& s_th, const GT& /*c_th*/, const GT& R_g, I nuh, GT& out) {
  GT L2 = sq_g(rad_L);
  GT R2 = sq_g(R_g);
  GT re_ab = L2 - R2;
  GT im2 = I(4.0) * (L2 * R2 * sq_g(s_th));
  GT P2 = sq_g(re_ab) + im2;
  if (P2.f.l <= 1e-16) return false;
  GT P = sqrt_g(P2);
  GT S0_2 = I(2.0) * (L2 + R2 + P);
  if (S0_2.f.l <= 1e-16) return false;
  GT S0 = sqrt_g(S0_2);
  GT M = I(2.0) * re_ab + nuh * S0;
  GT rad2 = P2 + nuh * (S0 * M);
  if (rad2.f.l <= 1e-20) return false;
  GT rad = sqrt_g(rad2);
  GT denom = P + rad;
  if (denom.f.l <= 1e-11) return false;

  if (re_ab.f.l > 0.0) {
    GT t1 = inv_g(P + re_ab);
    GT t2 = inv_g(rad + re_ab + nuh * S0);
    out = GT::cst(I(2.0) * nuh) - (nuh * im2 * inv_g(denom)) * (t1 + t2);
  } else {
    GT D = -re_ab;
    GT Dm = D - nuh * S0;
    if (Dm.f.l > 0.0) {
      GT t1 = inv_g(P + D);
      GT t2 = inv_g(rad + Dm);
      out = (nuh * im2 * inv_g(denom)) * (t1 + t2);
    } else {
      out = nuh * (GT::cst(I(1.0)) + M * inv_g(denom));
    }
  }
  return true;
}

struct DPhiBin {
  double Rm;
  I base;   // enclosure at R = Rm + 2D (r, th) Mean-Value remainder + non-smooth cell Darboux
  I slope;  // enclosure of d/dR sum_{B smooth} dr*dth*F(rm, thm, R) on R_iv
  I darb;   // pure 0th-order Darboux enclosure on R_iv
};

inline DPhiBin enclose_dPhi_bin(const ZPolarGrid& zg, I ell, I beta, I R_iv, I nuh) {
  I a_prof = ell - I(2.0) * beta;
  require(a_prof.l > 0.0, "enclose_dPhi_bin requires a = ell - 2*beta > 0");
  double Rm_d = std::min(R_iv.h, std::max(R_iv.l, 0.5 * (R_iv.l + R_iv.h)));
  I Rm_iv(Rm_d, Rm_d);

  I base_sum(0.0), slope_sum(0.0), darb_sum(0.0);
  for (const auto& c : zg.cells) {
    I rad_L_box = c.r * (a_prof + beta * sq(c.r));
    I val_darb = delta_alg_polar_iv(rad_L_box, c.s_th, c.c_th, R_iv, nuh);
    I cell_darb = c.w * val_darb;
    darb_sum = darb_sum + cell_darb;

    G2 r_g{c.r, I(1.0), I(0.0)};
    G2 s_g{c.s_th, I(0.0), c.c_th};
    G2 c_g{c.c_th, I(0.0), -c.s_th};
    G2 rad_g = r_g * (G2::cst(a_prof) + beta * sq_g(r_g));
    G2 d_g2;
    bool ok2 = delta_alg_jet(rad_g, s_g, c_g, G2::cst(R_iv), nuh, d_g2);

    I rad_Lm = c.rm * (a_prof + beta * sq(c.rm));
    G1 d_g1;
    bool ok1 = ok2 && delta_alg_jet(G1::cst(rad_Lm), G1::cst(c.s_thm), G1::cst(c.c_thm),
                                    G1{R_iv, I(1.0)}, nuh, d_g1);
    I dR_full(sub_dn(R_iv.l, Rm_d), sub_up(R_iv.h, Rm_d));
    if (ok1) {
      // Smooth on B x R_iv: F(r, th, R) = pref(r) * Delta_alg(L(r), th, R)
      I Gr = c.pref_dr * d_g2.f + c.pref_r * d_g2.dr;
      I Gt = c.pref_r * d_g2.dt;
      I rem_r = c.dth * (Gr * c.half_drp2 - Gr * c.half_drm2);
      I rem_t = c.dr  * (Gt * c.half_dtp2 - Gt * c.half_dtm2);
      I f_mid = c.pref_mid * delta_alg_polar_iv(rad_Lm, c.s_thm, c.c_thm, Rm_iv, nuh);
      I cell_base = c.dr_dth * f_mid + rem_r + rem_t;
      I cell_slope = c.dr_dth * (c.pref_mid * d_g1.dR);
      if ((cell_base + cell_slope * dR_full).width() < cell_darb.width()) {
        base_sum = base_sum + cell_base;
        slope_sum = slope_sum + cell_slope;
        continue;
      }
    }
    // Near the |L| = R, theta = 0 cone (< 0.2% of cells): refine 10x10 in Darboux on both .l and .h
    if (cell_darb.width() > 1e-7) {
      constexpr int NSUB = 10;
      I hpi = verified_pi() * I(0.5);
      double t_end_lo = std::min(c.th.h, hpi.l);
      double drs = (c.r.h - c.r.l) / double(NSUB), dts = (t_end_lo - c.th.l) / double(NSUB);
      double t_pts_s[NSUB + 1], r_pts_s[NSUB + 1];
      t_pts_s[0] = c.th.l; t_pts_s[NSUB] = t_end_lo;
      r_pts_s[0] = c.r.l;  r_pts_s[NSUB] = c.r.h;
      for (int q = 1; q < NSUB; ++q) {
        t_pts_s[q] = std::min(t_end_lo, std::max(c.th.l, c.th.l + double(q) * dts));
        r_pts_s[q] = std::min(c.r.h,    std::max(c.r.l,  c.r.l  + double(q) * drs));
      }
      I s_sub[NSUB], c_sub[NSUB], dth_sub[NSUB];
      for (int it = 0; it < NSUB; ++it) {
        double t0 = t_pts_s[it];
        double t1_lo = t_pts_s[it + 1];
        double t1_hi = (it + 1 == NSUB) ? c.th.h : t_pts_s[it + 1];
        dth_sub[it] = I(std::max(0.0, sub_dn(t1_lo, t0)), sub_up(t1_hi, t0));
        sincos_small_nonneg(I(t0, t1_hi), s_sub[it], c_sub[it]);
      }
      I sub_iv(0.0);
      for (int ir = 0; ir < NSUB; ++ir) {
        double r0 = r_pts_s[ir], r1 = r_pts_s[ir + 1];
        I wrs = expneg(sq(I(r0))) - expneg(sq(I(r1)));
        if (wrs.l < 0.0) wrs = I(0.0, wrs.h);
        I r_s(r0, r1);
        I rad_s = r_s * (a_prof + beta * sq(r_s));
        for (int it = 0; it < NSUB; ++it) {
          I w_s = wrs * (dth_sub[it] / hpi);
          sub_iv = sub_iv + w_s * delta_alg_polar_iv(rad_s, s_sub[it], c_sub[it], R_iv, nuh);
        }
      }
      base_sum = base_sum + intersect_i(cell_darb, sub_iv);
    } else {
      base_sum = base_sum + cell_darb;
    }
  }
  I tail_iv(0.0, (expneg(sq(zg.tail_r_lo)) * I(2.0) * nuh).h);
  base_sum = base_sum + tail_iv;
  darb_sum = darb_sum + tail_iv;
  return {Rm_d, base_sum, slope_sum, darb_sum};
}

inline I query_dPhi_bin(const DPhiBin& b, I R_q) {
  I dR(sub_dn(R_q.l, b.Rm), sub_up(R_q.h, b.Rm));
  I mv = b.base + b.slope * dR;
  return intersect_i(mv, b.darb);
}

inline I enclose_dPhi_alg(const ZPolarGrid& zg, I ell, I beta, I R_iv, I nuh) {
  return query_dPhi_bin(enclose_dPhi_bin(zg, ell, beta, R_iv, nuh), R_iv);
}

// Exact B0'(0) = int_0^inf exp(-r^2) / (a + beta*r^2) dr via 1D Mean-Value Quadrature (< 1e-9 width!)
inline I enclose_B0_prime0(I a, I beta) {
  const int NR = 2000;
  I sum(0.0);
  for (int i = 0; i < NR; ++i) {
    I r0 = rat_i(6 * i, NR), r1 = rat_i(6 * (i + 1), NR);
    I rm = rat_i(6 * (2 * i + 1), 2 * NR);
    I dr = rat_i(6, NR);
    I h2 = sq(rat_i(3, NR)) * I(0.5);
    I r_iv(r0.l, r1.h);
    I fm = expneg(sq(rm)) / (a + beta * sq(rm));
    I den = a + beta * sq(r_iv);
    I fp = (I(-2.0) * r_iv * expneg(sq(r_iv)) * (den + beta)) / sq(den);
    sum = sum + dr * fm + (fp * h2 - fp * h2);
  }
  I tail = expneg(I(36.0)) / (I(12.0) * a);
  return sum + I(0.0, tail.h);
}

// Outward-rounded enclosure of Gaussian-basis function Phi_mu(R) = (2/pi) int_0^{pi/2} exp(-mu R^2 cos^2 th) dth
// Strictly decreasing in R >= 0!
inline I phi_mu_iv(I mu, I R_iv) {
  static constexpr int NP = 256;
  struct PhiAngTab {
    I inv_hpi;
    std::array<I, NP> dth, cth2;
    PhiAngTab() {
      I hpi = verified_pi() * I(0.5);
      inv_hpi = inv_pos(hpi);
      for (int i = 0; i < NP; ++i) {
        I th0 = hpi * rat_i(i, NP);
        I th1 = (i + 1 == NP) ? hpi : (hpi * rat_i(i + 1, NP));
        I th(th0.l, th1.h);
        dth[i] = I(std::max(0.0, sub_dn(th1.l, th0.h)), sub_up(th1.h, th0.l));
        I sth, cth;
        sincos_small_nonneg(th, sth, cth);
        cth2[i] = sq(cth);
      }
    }
  };
  static const PhiAngTab tab;
  I mR2 = mu * sq(R_iv);
  I sum(0.0);
  for (int i = 0; i < NP; ++i) sum = sum + tab.dth[i] * expneg(mR2 * tab.cth2[i]);
  return sum * tab.inv_hpi;
}

// Exact B0'(v) = (sqrt(pi)/(2*sqrt(v))) * E_Z[Phi_{1/v}(|L(Z)|)] for v > 0 (monotone decreasing in r = |Z|!)
inline I enclose_B0_prime_v(I a, I beta, double v) {
  if (v <= 0.0) return enclose_B0_prime0(a, beta);
  I inv_v = inv_pos(I(v, v));
  I pref = sqrti(verified_pi()) * I(0.5) * inv_pos(sqrti(I(v, v)));
  const int NR = 640;
  I sum(0.0), f_prev(1.0, 1.0);
  double r_prev = 0.0;
  for (int i = 1; i <= NR; ++i) {
    double f = double(i) / double(NR);
    double r_cur = (i == NR) ? 5.5 : mul_dn(5.5, mul_dn(f, f));
    I wr = expneg(sq(I(r_prev))) - expneg(sq(I(r_cur)));
    I rc(r_cur, r_cur);
    I f_cur = phi_mu_iv(inv_v, rc * (a + beta * sq(rc)));
    sum = sum + wr * I(f_cur.l, f_prev.h);
    f_prev = f_cur;
    r_prev = r_cur;
  }
  I tail = expneg(sq(I(5.5)));
  return pref * (sum + I(0.0, tail.h));
}

// Strictly decreasing Rice excess kernel g(x) = exp(-x^2)/sqrt(pi) - x*erfc(x) and erfc(x) in [0, 1]
inline void g_and_erfc_scalar_exact(double x, I& g_out, I& erfc_out) {
  require(x >= 0.0, "g_and_erfc_scalar_exact expects x >= 0");
  static const I inv_sqrtpi = inv_pos(sqrti(verified_pi()));
  if (x == 0.0) {
    g_out = inv_sqrtpi;
    erfc_out = I(1.0, 1.0);
    return;
  }
  I xi(x, x);
  I x2 = sq(xi);
  I ex = expneg(x2);
  if (x >= 4.2) {
    I rem = (ex * inv_sqrtpi) / (I(2.0) * x2);
    g_out = I(0.0, rem.h);
    I erfc_hi = (ex * inv_sqrtpi) / xi;
    erfc_out = I(0.0, std::min(1.0, erfc_hi.h));
    return;
  }
  I two_x2 = I(2.0) * x2;
  I term = xi;
  I s = term;
  for (int k = 1; k <= 65; ++k) {
    term = (term * two_x2) / I(double(2 * k + 1));
    s = s + term;
  }
  I r = two_x2 / I(133.0);
  I tail_hi = (term * r) / (I(1.0) - r);
  I erf_iv = I(2.0) * inv_sqrtpi * ex * (s + I(0.0, tail_hi.h));
  if (erf_iv.h > 1.0) erf_iv = I(erf_iv.l, 1.0);
  erfc_out = I(std::max(0.0, sub_dn(1.0, erf_iv.h)), std::min(1.0, sub_up(1.0, erf_iv.l)));
  I g = ex * inv_sqrtpi - xi * erfc_out;
  g_out = I(std::max(0.0, g.l), std::min(inv_sqrtpi.h, g.h));
}

// Precomputed O(1) outward-rounded dyadic table on [0, 4.5] (step 2^-14, MVT via g'(t) = -erfc(t))
// For x >= 4.5, strict monotonicity gives 0 <= g(x) <= g(4.5) < 5e-11 and 0 <= erfc(x) <= erfc(4.5) < 3e-10 in O(1)!
inline void g_and_erfc_scalar(double x, I& g_out, I& erfc_out) {
  require(x >= 0.0, "g_and_erfc_scalar expects x >= 0");
  constexpr double SCALE = 16384.0;
  constexpr double INV_SCALE = 1.0 / 16384.0;
  constexpr int N_TAB = 73728; // 73728 * 2^-14 == 4.5 exact
  struct GErfcTable {
    std::vector<I> g_tab, e_tab;
    GErfcTable() : g_tab(N_TAB + 1), e_tab(N_TAB + 1) {
      for (int k = 0; k <= N_TAB; ++k) {
        g_and_erfc_scalar_exact(double(k) * INV_SCALE, g_tab[k], e_tab[k]);
      }
    }
  };
  static const GErfcTable tab;
  if (x >= 4.5) {
    g_out = I(0.0, tab.g_tab[N_TAB].h);
    erfc_out = I(0.0, tab.e_tab[N_TAB].h);
    return;
  }
  int k = int(x * SCALE);
  if (k < 0) k = 0;
  if (k >= N_TAB) k = N_TAB - 1;
  double xk = double(k) * INV_SCALE;
  double xk1 = double(k + 1) * INV_SCALE;
  while (k > 0 && x < xk) { --k; xk1 = xk; xk = double(k) * INV_SCALE; }
  while (k + 1 < N_TAB && x > xk1) { ++k; xk = xk1; xk1 = double(k + 1) * INV_SCALE; }
  require(xk <= x && x <= xk1, "GErfcTable bracket invariant");
  const I& gk = tab.g_tab[k];
  const I& gk1 = tab.g_tab[k + 1];
  const I& ek = tab.e_tab[k];
  const I& ek1 = tab.e_tab[k + 1];
  erfc_out = I(ek1.l, ek.h);
  double dx_lo = std::max(0.0, sub_dn(x, xk));
  double dx_hi = std::max(0.0, sub_up(x, xk));
  double g_lo = std::max(gk1.l, sub_dn(gk.l, mul_up(ek.h, dx_hi)));
  double g_hi = std::min(gk.h, sub_up(gk.h, mul_dn(ek1.l, dx_lo)));
  require(g_lo <= g_hi, "g_and_erfc_scalar empty MVT/monotone intersection");
  g_out = I(g_lo, g_hi);
}

// Hermite-Hadamard enclosure of h(mu, v) = E_W[|mu + sqrt(v) W|] - mu AND dh/dmu in [-1, 0] at scalar (mu, v)
inline void rice_excess_and_dmu(I mu_pt, double v, I& h_out, I& dh_out) {
  if (v == 0.0) {
    h_out = I(0.0);
    dh_out = I(-1.0, 0.0);
    return;
  }
  static constexpr int NP = 1024;
  struct RiceAngleTable {
    I dphi;
    double g0_hi;
    std::array<I, NP> sm, s1, s_box;
    RiceAngleTable() {
      I hpi = verified_pi() * I(0.5);
      dphi = hpi / I(double(NP));
      I g0, e0;
      g_and_erfc_scalar(0.0, g0, e0);
      g0_hi = g0.h;
      for (int i = 0; i < NP; ++i) {
        I phi0 = hpi * rat_i(i, NP);
        I phi_mid = hpi * rat_i(2 * i + 1, 2 * NP);
        I phi1 = (i + 1 == NP) ? hpi : (hpi * rat_i(i + 1, NP));
        I c0, cm, c1, s0_i;
        sincos_small_nonneg(phi0, s0_i, c0);
        sincos_small_nonneg(phi_mid, sm[i], cm);
        sincos_small_nonneg(phi1, s1[i], c1);
        s_box[i] = I(s0_i.l, s1[i].h);
      }
    }
  };
  static const RiceAngleTable ang;
  I sv = sqrti(I(v, v));
  I a_lo = I(mu_pt.h) / sv;
  I a_hi = I(mu_pt.l) / sv;
  double sum_lo = 0.0, sum_hi = 0.0;
  double dh_lo = 0.0, dh_hi = 0.0;
  double f_prev_hi = ang.g0_hi;
  double erfc_prev_hi = 1.0; // erfc(0) = 1
  for (int i = 0; i < NP; ++i) {
    I gm_lo, em_lo, g1_hi, e1_lo, g1_lo_unused, e1_hi;
    g_and_erfc_scalar((a_lo * ang.sm[i]).h, gm_lo, em_lo);
    g_and_erfc_scalar((a_hi * ang.s1[i]).l, g1_hi, e1_hi);
    g_and_erfc_scalar((a_lo * ang.s1[i]).h, g1_lo_unused, e1_lo);
    sum_lo = add_dn(sum_lo, mul_dn(ang.dphi.l, gm_lo.l));
    sum_hi = add_up(sum_hi, mul_up(mul_up(0.5, ang.dphi.h), add_up(f_prev_hi, g1_hi.h)));
    f_prev_hi = g1_hi.h;
    // erfc(a * sin(phi)) is decreasing in phi: on cell i, in [e1_lo.l, erfc_prev_hi]
    I erfc_cell(e1_lo.l, erfc_prev_hi);
    I prod = ang.s_box[i] * erfc_cell;
    dh_lo = add_dn(dh_lo, mul_dn(ang.dphi.l, prod.l));
    dh_hi = add_up(dh_hi, mul_up(ang.dphi.h, prod.h));
    erfc_prev_hi = e1_hi.h;
  }
  h_out = sv * I(sum_lo, sum_hi);
  dh_out = -I(std::max(0.0, dh_lo), std::min(1.0, dh_hi));
}

// Exact outward-rounded B0(v) = 2 * E_{Z, W}[|L(Z) + sqrt(v) W|] via 1D Mean-Value Quadrature in T (< 3e-6 width!)
inline I enclose_B0_scalar(I ell, I beta, double v) {
  I B0_zero = sqrti(verified_pi()) * I(0.5) * (I(2.0) * ell - beta);
  if (v == 0.0) return B0_zero;
  I a = ell - I(2.0) * beta;
  const double T_eps = 1e-7;
  I h0(sqrti(verified_pi() * I(v, v)).l * 0.5, mul_up(0.5, sqrti(verified_pi() * I(v, v)).h));
  I sum = (I(1.0) - expneg(I(T_eps))) * I(0.0, mul_up(2.0, h0.h));

  const int NT1 = 720, NT2 = 64;
  std::vector<double> T_ed;
  T_ed.reserve(NT1 + NT2 + 1);
  T_ed.push_back(T_eps);
  for (int i = 1; i <= NT1; ++i) {
    double f = double(i) / double(NT1);
    T_ed.push_back((i == NT1) ? 10.0 : add_dn(T_eps, mul_dn(10.0 - T_eps, mul_dn(f, f))));
  }
  for (int i = 1; i <= NT2; ++i) {
    T_ed.push_back((i == NT2) ? 18.0 : add_dn(10.0, div_dn(mul_dn(8.0, double(i)), double(NT2))));
  }

  I h_prev, dh_prev;
  rice_excess_and_dmu(sqrti(I(T_eps)) * (a + beta * I(T_eps)), v, h_prev, dh_prev);
  for (size_t i = 1; i < T_ed.size(); ++i) {
    double t0 = T_ed[i - 1], t1 = T_ed[i];
    double tm = std::min(t1, std::max(t0, 0.5 * (t0 + t1)));
    I t_iv(t0, t1), tm_iv(tm, tm);
    I dT(sub_dn(t1, t0), sub_up(t1, t0));
    I hdp2 = sq(I(sub_dn(t1, tm), sub_up(t1, tm))) * I(0.5);
    I hdm2 = sq(I(sub_dn(tm, t0), sub_up(tm, t0))) * I(0.5);

    I h_cur, dh_cur, h_mid, dh_mid;
    rice_excess_and_dmu(sqrti(I(t1)) * (a + beta * I(t1)), v, h_cur, dh_cur);
    rice_excess_and_dmu(sqrti(tm_iv) * (a + beta * tm_iv), v, h_mid, dh_mid);

    // Monotone Riemann enclosure on [t0, t1]
    I wT = expneg(I(t0)) - expneg(I(t1));
    I darb = wT * I(2.0) * I(h_cur.l, h_prev.h);

    // 1D Mean-Value Quadrature on F(T) = 2 * exp(-T) * h(mu(T), v):
    // h is decreasing and convex in mu => on [t0, t1], h in [h_cur.l, h_prev.h], dh/dmu in [dh_prev.l, dh_cur.h]!
    I h_box(h_cur.l, h_prev.h);
    I dh_box(dh_prev.l, dh_cur.h);
    I st_box = sqrti(t_iv);
    I dmu_dT = a / (I(2.0) * st_box) + rat_i(3, 2) * beta * st_box;
    I ex_box = expneg(t_iv);
    I F_prime = I(2.0) * ex_box * (dmu_dT * dh_box - h_box);
    I F_mid = I(2.0) * expneg(tm_iv) * h_mid;
    I mv = dT * F_mid + (F_prime * hdp2 - F_prime * hdm2);

    sum = sum + intersect_i(darb, mv);

    h_prev = h_cur;
    dh_prev = dh_cur;
  }
  I tail_B0 = sqrti(verified_pi() * I(v, v)) * expneg(I(18.0));
  return B0_zero + sum + I(0.0, tail_B0.h);
}

// Proved global concavity table of B0(v) on [0, U_top] over M nodes with two-sided B0'(v) tangents
struct B0ConcaveTable {
  int M, K;
  std::vector<double> v_ed;    // size M*K + 1
  std::vector<I> B0_node;      // size M + 1 (at macro nodes m*K)
  std::vector<I> slp_node;     // size M + 1: enclosure of B0'(v_{m*K}) via enclose_B0_prime_v

  void build(I ell, I beta, double U_top, int M_, int K_, unsigned n_sub = 1) {
    M = M_; K = K_;
    int NV = M * K;
    v_ed.resize(NV + 1);
    for (int iv = 0; iv <= NV; ++iv)
      v_ed[iv] = (iv == NV) ? U_top : mul_dn(U_top, div_dn(double(iv), double(NV)));
    B0_node.resize(M + 1);
    slp_node.resize(M + 1);
    I a = ell - I(2.0) * beta;
    if (n_sub <= 1) {
      for (int m = 0; m <= M; ++m) {
        B0_node[m] = enclose_B0_scalar(ell, beta, v_ed[m * K]);
        slp_node[m] = enclose_B0_prime_v(a, beta, v_ed[m * K]);
      }
    } else {
      std::mutex m_mtx;
      int next_m = 0;
      std::string sub_err;
      std::vector<std::thread> sub_th;
      for (unsigned st = 0; st < n_sub; ++st) {
        sub_th.emplace_back([&]() {
          enforce_fe_upward(false);
          while (true) {
            int my_m;
            {
              std::lock_guard<std::mutex> lk(m_mtx);
              if (!sub_err.empty() || next_m > M) return;
              my_m = next_m++;
            }
            try {
              B0_node[my_m] = enclose_B0_scalar(ell, beta, v_ed[my_m * K]);
              slp_node[my_m] = enclose_B0_prime_v(a, beta, v_ed[my_m * K]);
            } catch (const std::exception& e) {
              std::lock_guard<std::mutex> lk(m_mtx);
              if (sub_err.empty()) sub_err = e.what();
              return;
            }
          }
        });
      }
      for (auto& st : sub_th) st.join();
      if (!sub_err.empty()) throw std::runtime_error(sub_err);
    }
  }

  // Enclose B0(w) - p_eff * w across all w in [v_ed[i0], v_ed[i1]] subset [v_ed[m*K], v_ed[(m+1)*K]]
  // using concavity chord from below and intersection of left & right tangents from above!
  I enclose_lin_diff(int m, int i0, int i1, I p_eff) const {
    double vk0 = v_ed[m * K], vk1 = v_ed[(m + 1) * K];
    double w0 = v_ed[i0], w1 = v_ed[i1];
    double lo0 = (B0_node[m] - p_eff * I(vk0)).l;
    double lo1 = (B0_node[m + 1] - p_eff * I(vk1)).l;
    double lo = std::min(lo0, lo1);
    I dw0(std::max(0.0, sub_dn(w0, vk0)), std::max(0.0, sub_up(w1, vk0)));
    double s0_hi = sub_up(slp_node[m].h, p_eff.l);
    double hi_left = add_up((I(B0_node[m].h) - p_eff * I(vk0)).h, (I(s0_hi, s0_hi) * dw0).h);
    I dw1(std::max(0.0, sub_dn(vk1, w1)), std::max(0.0, sub_up(vk1, w0)));
    double neg_s1_hi = sub_up(p_eff.h, slp_node[m + 1].l);
    double hi_right = add_up((I(B0_node[m + 1].h) - p_eff * I(vk1)).h, (I(neg_s1_hi, neg_s1_hi) * dw1).h);
    double hi = std::min(hi_left, hi_right);
    require(lo <= hi, "B0ConcaveTable chord lower bound exceeded tangent upper bound");
    return I(lo, hi);
  }
};

// ============================================================================
// 6. Main Certification Driver & Dyadic JSON Receipt Emitter
// ============================================================================
struct BandSpec {
  const char* id;
  int tlo_4, thi_4, ell_4, beta_4, lam_4; // scaled by 10^4
  int pimax_4; // numerical Gate-3 reference upper bound from gate3_pimax.py (scaled by 10^4)
};

static const std::vector<BandSpec> BANDS_16 = {
  {"B01", 7588, 8050, 7900, 1350,    0, 1955},
  {"B02", 8050, 8300, 8200, 1450,    0, 2301},
  {"B03", 8300, 8400, 8317, 1499,   10, 2420},
  {"B04", 8400, 8450, 8390, 1524,   20, 2485},
  {"B05", 8450, 8475, 8450, 1543,    0, 2530},
  {"B06", 8475, 8490, 8478, 1553,    0, 2555},
  {"B07", 8490, 8503, 8496, 1560,    0, 2573},
  {"B08", 8503, 8516, 8510, 1566,    0, 2582},
  {"B09", 8516, 8532, 8526, 1573,    0, 2588},
  {"B10", 8532, 8555, 8548, 1589,    5, 2592},
  {"B11", 8555, 8595, 8576, 1605,    0, 2595},
  {"B12", 8595, 8650, 8614, 1635,    5, 2585},
  {"B13", 8650, 8730, 8645, 1678,   45, 2555},
  {"B14", 8730, 8805, 8620, 1730,  140, 2475},
  {"B15", 8805, 8845, 8480, 1768,  255, 2360},
  {"B16", 8845, 8863, 8250, 1785, 1045, 2240}
};

// Pre-fitted exact rational gentle concave Gaussian-basis tail models (Theorem 3: low, mid, peak)
// Basis: mus = {0.004, 0.016, 0.06, 0.22, 0.80, 2.60, 7.50} (exact rationals / 1000)
// Note: we fit coefficients in-process in standard arithmetic, round to exact rationals / 10^6,
// and then CERTIFY both the pointwise majorant and the 4D R3 flow purely in FE_UPWARD interval arithmetic!

} // namespace cpolr3

int main(int argc, char** argv) {
  using namespace cpolr3;
  try {
    bool falsify = false, diag = false;
    int only_band = -1;
    std::string out_path = "result.json";
    std::string self_path = __FILE__;
    for (int i = 1; i < argc; ++i) {
      std::string arg = argv[i];
      if (arg == "--falsify") falsify = true;
      else if (arg == "--diag") diag = true;
      else if (arg == "--band" && i + 1 < argc) only_band = std::stoi(argv[++i]);
      else if (arg == "--out" && i + 1 < argc) out_path = argv[++i];
      else if (arg == "--self" && i + 1 < argc) self_path = argv[++i];
    }

    enforce_fe_upward(false);
    {
      I g0, e0, h0, dh0;
      g_and_erfc_scalar(0.0, g0, e0);
      rice_excess_and_dmu(I(0.5), 0.1, h0, dh0);
      (void)phi_mu_iv(I(1.0), I(0.5));
    }
    I pi = verified_pi();
    I nu = rat_i(29, 1250);
    I one_m_nu = I(1.0) - nu;
    I epsh = rat_i(25, 31);
    I price = rat_i(31, 25);
    I nuh = rat_i(29, 1221);
    I rho = rat_i(5053, 10000);
    I cap_target = falsify ? rat_i(713000, 1000000) : rat_i(713090, 1000000);
    I t3_cap_target = falsify ? rat_i(710000, 1000000) : rat_i(713048, 1000000);

    ZPolarGrid zg;
    zg.init();

    // ------------------------------------------------------------------------
    // Theorem 1 & Theorem 2: Certify all 15 covering bands in parallel!
    // ------------------------------------------------------------------------
    struct BandOut {
      BandSpec sp;
      I U_max_hi;
      R3CertResult r3;
      I V_alg_hi;
      I J_max_hi;
    };
    std::vector<BandOut> band_outs(BANDS_16.size());
    std::mutex err_mtx;

    auto run_band = [&](size_t idx) {
      enforce_fe_upward(false);
      const auto& sp = BANDS_16[idx];
      I tlo = rat_i(sp.tlo_4, 10000);
      I thi = rat_i(sp.thi_4, 10000);
      I ell = rat_i(sp.ell_4, 10000);
      I beta = rat_i(sp.beta_4, 10000);
      I lam = rat_i(sp.lam_4, 10000);
      I a = ell - I(2.0) * beta;

      // Upper bound on remote energy U_max = epsh^2 * (pi/4 - tlo^2)
      I rem_sq = pi * I(0.25) - sq(tlo);
      require(rem_sq.h > 0.0, "band tlo below sqrt(pi)/2");
      I U_iv = sq(epsh) * I(std::max(0.0, rem_sq.l), rem_sq.h);
      double U_max = U_iv.h;

      // 1. Build monotone radial table + certified 10-term exponential basis and certify R3 Flow (Theorem 1)
      PureKernelTable tbl;
      tbl.build(a, beta, rho, 60.0, 2800);
      TailModel no_tail;
      I pimax_ref = rat_i(sp.pimax_4, 10000);
      R3CertResult r3 = certify_r3_profile(tbl, U_max, rat_i(3, 100000), pimax_ref.l, no_tail);
      if (!diag) require(r3.alpha_hi < pimax_ref.l, std::string("R3 alpha_hi >= pi_max on ") + sp.id);
      if (idx == 0) {
        // On low (.79, .135), certify unconditioned PROOF.txt eq. (5) at v = 63/25 strictly exceeds 0.201 > 0.1955!
        require(r3.uncond_alpha_lo > rat_i(201, 1000).h, "unconditioned eq. (5) obstruction check on B01 failed");
      }

      // 2. Certify Psi_nuh^alg Gaussian benchmark cap B_alg(v) - (price + lam)*v on [0, U_max] (Theorem 2)
      const int NR1 = 640, NR2 = 48;
      std::vector<double> R_ed;
      for (int i = 0; i <= NR1; ++i) {
        double f = double(i) / double(NR1);
        R_ed.push_back((i == NR1) ? 1.5 : mul_dn(1.5, mul_dn(f, f)));
      }
      for (int i = 1; i <= NR2; ++i) {
        R_ed.push_back((i == NR2) ? 6.0 : add_dn(1.5, div_dn(mul_dn(4.5, double(i)), double(NR2))));
      }
      std::vector<DPhiBin> dPhi_tab(R_ed.size() - 1);
      const unsigned hw_c = std::max<unsigned>(1, std::thread::hardware_concurrency());
      const unsigned n_sub = (only_band >= 0) ? std::min<unsigned>(16, hw_c) : std::max<unsigned>(1, hw_c / 16);
      if (n_sub <= 1) {
        for (size_t ir = 0; ir < dPhi_tab.size(); ++ir)
          dPhi_tab[ir] = enclose_dPhi_bin(zg, ell, beta, I(R_ed[ir], R_ed[ir + 1]), nuh);
      } else {
        std::mutex ir_mtx;
        size_t next_ir = 0;
        std::string sub_err;
        std::vector<std::thread> sub_th;
        for (unsigned st = 0; st < n_sub; ++st) {
          sub_th.emplace_back([&]() {
            enforce_fe_upward(false);
            while (true) {
              size_t my_ir;
              {
                std::lock_guard<std::mutex> lk(ir_mtx);
                if (!sub_err.empty() || next_ir >= dPhi_tab.size()) return;
                my_ir = next_ir++;
              }
              try {
                dPhi_tab[my_ir] = enclose_dPhi_bin(zg, ell, beta, I(R_ed[my_ir], R_ed[my_ir + 1]), nuh);
              } catch (const std::exception& e) {
                std::lock_guard<std::mutex> lk(ir_mtx);
                if (sub_err.empty()) sub_err = e.what();
                return;
              }
            }
          });
        }
        for (auto& st : sub_th) st.join();
        if (!sub_err.empty()) throw std::runtime_error(sub_err);
      }
      auto query_dPhi = [&](I R_iv) -> I {
        const I far_dphi(0.0, mul_up(2.0, nuh.h));
        if (R_iv.l >= 6.0) return far_dphi;
        auto it0 = std::upper_bound(R_ed.begin(), R_ed.end(), R_iv.l);
        size_t i0 = (it0 == R_ed.begin()) ? 0 : size_t((it0 - R_ed.begin()) - 1);
        if (i0 >= dPhi_tab.size()) i0 = dPhi_tab.size() - 1;
        double r0_l = std::max(R_iv.l, R_ed[i0]), r0_h = std::min(R_iv.h, R_ed[i0 + 1]);
        require(r0_l <= r0_h, "query_dPhi initial bin intersection empty");
        I acc = query_dPhi_bin(dPhi_tab[i0], I(r0_l, r0_h));
        size_t idx = i0 + 1;
        while (idx < dPhi_tab.size() && R_ed[idx] < R_iv.h) {
          double rl = std::max(R_iv.l, R_ed[idx]), rh = std::min(R_iv.h, R_ed[idx + 1]);
          require(rl <= rh, "query_dPhi bin intersection empty");
          acc = hull_i(acc, query_dPhi_bin(dPhi_tab[idx], I(rl, rh)));
          ++idx;
        }
        if (R_iv.h > 6.0) acc = hull_i(acc, far_dphi);
        return acc;
      };

      // Exact v-independent exponential weights in r = |W|^2 ~ Exp(1)
      const int NRW = 4096;
      std::vector<double> rw_ed(NRW + 1);
      std::vector<I> rw_w(NRW);
      for (int i = 0; i <= NRW; ++i) {
        double f = double(i) / double(NRW);
        rw_ed[i] = (i == NRW) ? 16.0 : mul_dn(16.0, mul_dn(f, f));
      }
      for (int i = 0; i < NRW; ++i) {
        rw_w[i] = expneg(I(rw_ed[i])) - expneg(I(rw_ed[i + 1]));
      }
      I rw_tail_w = expneg(I(16.0));

      // Cover [0, U_max] with 256*16 = 4096 fine v-slabs using exact 1D Mean-Value Rice B0 nodes + two-sided B0'(v) tangents
      const int M_MAC = 256, K_MIC = 16;
      B0ConcaveTable b0_tab;
      b0_tab.build(ell, beta, U_max, M_MAC, K_MIC, n_sub);

      auto eval_v_slab = [&](int m, int i0, int i1) -> I {
        I v_iv(b0_tab.v_ed[i0], b0_tab.v_ed[i1]);
        I B0_lin = b0_tab.enclose_lin_diff(m, i0, i1, price + lam);
        I dB(0.0);
        for (int i = 0; i < NRW; ++i) {
          I R_iv = sqrti(v_iv * I(rw_ed[i], rw_ed[i + 1]));
          dB = dB + rw_w[i] * query_dPhi(R_iv);
        }
        dB = dB + rw_tail_w * I(0.0, mul_up(2.0, nuh.h));
        return B0_lin - nuh + dB;
      };

      std::vector<I> mac_J(M_MAC);
      double best_lo = -1e30;
      for (int m = 0; m < M_MAC; ++m) {
        mac_J[m] = eval_v_slab(m, m * K_MIC, (m + 1) * K_MIC);
        if (mac_J[m].l > best_lo) best_lo = mac_J[m].l;
      }
      I J_max(-1e30, -1e30);
      for (int m = 0; m < M_MAC; ++m) {
        if (mac_J[m].h < best_lo) {
          if (mac_J[m].h > J_max.h) J_max = mac_J[m];
          continue;
        }
        for (int iv = m * K_MIC; iv < (m + 1) * K_MIC; ++iv) {
          I Jv = eval_v_slab(m, iv, iv + 1);
          if (Jv.l > best_lo) best_lo = Jv.l;
          if (Jv.h > J_max.h) J_max = Jv;
        }
      }

      // Evaluate convex/concave quadratic bound on [tlo, thi]:
      // Q(t) = (1 - lam * epsh^2) t^2 - 2*ell*t + 2*beta^2*price + J_max + lam*epsh^2*pi/4
      I qa = I(1.0) - lam * sq(epsh);
      I qb = I(-2.0) * ell;
      I qc = I(2.0) * sq(beta) * price + J_max + lam * sq(epsh) * pi * I(0.25);
      I q1 = qa * sq(tlo) + qb * tlo + qc;
      I q2 = qa * sq(thi) + qb * thi + qc;
      I qmax = I(std::max(q1.l, q2.l), std::max(q1.h, q2.h));
      if (qa.l < 0.0) {
        require(qa.h < 0.0, "qa sign indefinite");
        I tc = (-qb) / (I(2.0) * qa);
        if (tc.h > tlo.l && tc.l < thi.h) {
          I tc_cl(std::max(tlo.l, tc.l), std::min(thi.h, tc.h));
          I q3 = qa * sq(tc_cl) + qb * tc_cl + qc;
          qmax = I(std::max(qmax.l, q3.l), std::max(qmax.h, q3.h));
        }
      }
      if (diag && only_band >= 0) {
        int mm = std::min(M_MAC - 1, int(0.046 / U_max * M_MAC));
        I vm(b0_tab.v_ed[mm * K_MIC], b0_tab.v_ed[mm * K_MIC]);
        I dBm(0.0);
        for (int i = 0; i < NRW; ++i) dBm = dBm + rw_w[i] * query_dPhi(sqrti(vm * I(rw_ed[i], rw_ed[i + 1])));
        std::cerr << "[V_DIAG] v=" << vm.l << " B0=[" << b0_tab.B0_node[mm].l << "," << b0_tab.B0_node[mm].h
                  << "] w=" << b0_tab.B0_node[mm].width()
                  << " dB=[" << dBm.l << "," << dBm.h << "] w=" << dBm.width()
                  << " J_max=[" << J_max.l << "," << J_max.h << "] w=" << J_max.width() << "\n";
      }
      I V_hi = one_m_nu * qmax;
      if (diag) {
        std::lock_guard<std::mutex> lk(err_mtx);
        std::cout << sp.id << " [" << sp.tlo_4 << "," << sp.thi_4 << "] U=" << U_max
                  << " | alpha_hi=" << std::setprecision(5) << r3.alpha_hi
                  << " (pimax=" << (sp.pimax_4/10000.0) << ", uncond_lo=" << r3.uncond_alpha_lo
                  << ", minP=" << r3.min_P_lo << ") | V_alg_hi=" << std::setprecision(8) << V_hi.h << "\n";
      } else {
        require(V_hi.h < cap_target.l, std::string("V_alg_hi exceeded target cap on ") + sp.id);
      }
      band_outs[idx] = {sp, U_iv, r3, V_hi, J_max};
    };

    if (only_band >= 0) {
      run_band(size_t(only_band));
      return 0;
    }
    // Run 15 bands in parallel (up to 16 threads)
    std::vector<std::thread> threads;
    std::string first_err;
    size_t next_idx = 0;
    const unsigned nthr = std::min<unsigned>(16, std::max<unsigned>(1, std::thread::hardware_concurrency()));
    for (unsigned t = 0; t < nthr; ++t) {
      threads.emplace_back([&]() {
        while (true) {
          size_t my_idx;
          {
            std::lock_guard<std::mutex> lk(err_mtx);
            if (!first_err.empty() || next_idx >= BANDS_16.size()) return;
            my_idx = next_idx++;
          }
          try {
            run_band(my_idx);
          } catch (const std::exception& e) {
            std::lock_guard<std::mutex> lk(err_mtx);
            if (first_err.empty()) first_err = e.what();
            return;
          }
        }
      });
    }
    for (auto& th : threads) th.join();
    if (!first_err.empty()) throw std::runtime_error(first_err);

    // ------------------------------------------------------------------------
    // Theorem 3: Certify 3-term Schlömilch Gaussian-basis tail majorant + tail-augmented
    // R3 flow + small-u price-gap closure on low (B01), mid (B02), peak (B05)!
    // ------------------------------------------------------------------------
    struct TailProfOut {
      const char* label;
      const char* band_id;
      double min_maj_margin_lo;
      R3CertResult r3_tail;
      I V_lo_hi;
    };
    const std::array<std::pair<const char*, size_t>, 3> t3_specs = {{{"low", 0}, {"mid", 1}, {"peak", 4}}};
    std::vector<TailProfOut> t3_outs(3);
    // Exact rational gentle concave model: c0 = 1/1000, mus = {2/25, 9/20, 8/5}, a = {8/1000, 19/1000, 1958/100000}
    // (sum = 0.04758 > 2*nuh = 0.047502; p_tail(0) = -0.161, only 1.2% of p0(0) = 13.38!)
    const I t3_c0 = rat_i(1, 1000);
    TailModel t3_model;
    t3_model.enabled = true;
    t3_model.mus = {rat_i(2, 25), rat_i(9, 20), rat_i(8, 5)};
    t3_model.a_phi = {rat_i(8, 1000), rat_i(19, 1000), rat_i(1958, 100000)};

    std::vector<std::thread> t3_threads;
    for (size_t k = 0; k < 3; ++k) {
      t3_threads.emplace_back([&, k]() {
        try {
          enforce_fe_upward(false);
          const auto& sp = BANDS_16[t3_specs[k].second];
          I tlo = rat_i(sp.tlo_4, 10000), thi = rat_i(sp.thi_4, 10000);
          I ell = rat_i(sp.ell_4, 10000), beta = rat_i(sp.beta_4, 10000);
          I a = ell - I(2.0) * beta;
          I pimax_ref = rat_i(sp.pimax_4, 10000);

          // 1. Pointwise majorant Phibar(R) >= dPhi_alg(R) on [0, 12.0] + analytic R >= 12 tail
          const int NR_T3 = 96;
          double min_margin = 1e30;
          for (int ir = 0; ir < NR_T3; ++ir) {
            double f0 = double(ir) / double(NR_T3), f1 = double(ir + 1) / double(NR_T3);
            double R0 = mul_dn(12.0, mul_dn(f0, f0));
            double R1 = (ir + 1 == NR_T3) ? 12.0 : mul_up(12.0, mul_up(f1, f1));
            I R_iv(R0, R1);
            I dphi = enclose_dPhi_alg(zg, ell, beta, R_iv, nuh);
            I maj = t3_c0;
            for (size_t m = 0; m < t3_model.mus.size(); ++m)
              maj = maj + t3_model.a_phi[m] * phi_mu_iv(t3_model.mus[m], R_iv);
            double margin = sub_dn(maj.l, dphi.h);
            if (margin < min_margin) min_margin = margin;
          }
          // Analytic tail R >= 12: E|L|^2 = ell^2 + 2*beta^2, P(|L|>6) <= exp(-7.84) (since 2.8*(ell + beta*(7.84-2)) < 6)
          I r_cut = rat_i(28, 10);
          I L_at_cut = r_cut * (ell + beta * (sq(r_cut) - I(2.0)));
          require(L_at_cut.h < 6.0, "T3 analytic tail cut check");
          I EL2 = sq(ell) + I(2.0) * sq(beta);
          I tail_R12 = nuh * (I(4.0) * EL2 + I(72.0) * nuh) / (rat_i(95, 100) * I(144.0))
                     + I(2.0) * nuh * expneg(sq(r_cut));
          double tail_margin = sub_dn(t3_c0.l, tail_R12.h);
          if (tail_margin < min_margin) min_margin = tail_margin;
          if (!diag) require(min_margin > 0.0, std::string("T3 pointwise majorant failed on ") + t3_specs[k].first);

          // 2. Certify 1D pointwise positivity p_0(v) + p_tail(v) > 0:
          //    compact minimum min_p1d > 0 on [0, vmax], and strict positivity on v >= vmax
          //    (since p_0(v) > 0 and 2*mu*v - 3 >= 2*0.08*60 - 3 = 6.6 > 0 for all mu >= 0.08),
          //    plus full tail-augmented 4D R3 flow on u in (0, 1/2500] (keeping convolution min_P_lo distinct!).
          PureKernelTable tbl;
          tbl.build(a, beta, rho, 60.0, 3200);
          double min_p1d = 1e30;
          for (size_t iv = 0; iv < tbl.cells.size(); ++iv) {
            I v_iv(tbl.v_grid[iv], tbl.v_grid[iv + 1]);
            I pt = tbl.cells[iv].p;
            for (size_t m = 0; m < t3_model.mus.size(); ++m) {
              I mu = t3_model.mus[m];
              I mv = mu * v_iv;
              pt = pt + t3_model.a_phi[m] * sq(mu) * (I(2.0) * mv - I(3.0)) * expneg(mv);
            }
            if (pt.l < min_p1d) min_p1d = pt.l;
          }
          require(min_p1d > 0.0, std::string("T3 compact [0,60] 1D p0 + p_tail <= 0 on ") + t3_specs[k].first);
          for (size_t m = 0; m < t3_model.mus.size(); ++m)
            require((I(2.0) * t3_model.mus[m] * I(tbl.vmax) - I(3.0)).l > 0.0, "T3 exterior v >= vmax p_tail <= 0");
          double U_lo = rat_i(1, 2500).h;
          R3CertResult r3_t = certify_r3_profile(tbl, U_lo, rat_i(3, 100000), pimax_ref.l, t3_model);
          if (!diag) {
            require(r3_t.min_P_lo > 0.0, std::string("T3 tail convolution min_P_lo <= 0 on ") + t3_specs[k].first);
            require(r3_t.alpha_hi < pimax_ref.l, std::string("T3 tail alpha_hi >= pi_max on ") + t3_specs[k].first);
          }

          // 3. Small-u price-gap closure on v in [0, 1/2500] using exact B0ConcaveTable + B_tail(v) = c0 + sum a_m / sqrt(1 + mu_m v)
          B0ConcaveTable b0_lo;
          b0_lo.build(ell, beta, U_lo, 32, 4);
          I J_lo_max(-1e30, -1e30);
          for (int m = 0; m < 32; ++m) {
            for (int iv = m * 4; iv < (m + 1) * 4; ++iv) {
              I v_iv(b0_lo.v_ed[iv], b0_lo.v_ed[iv + 1]);
              I B0_lin = b0_lo.enclose_lin_diff(m, iv, iv + 1, price);
              I B_tail = t3_c0;
              for (size_t jm = 0; jm < t3_model.mus.size(); ++jm)
                B_tail = B_tail + t3_model.a_phi[jm] * inv_pos(sqrti(I(1.0) + t3_model.mus[jm] * v_iv));
              I Jv = B0_lin - nuh + B_tail;
              if (Jv.h > J_lo_max.h) J_lo_max = Jv;
            }
          }
          I qc = I(2.0) * sq(beta) * price + J_lo_max;
          I q1 = sq(tlo) - I(2.0) * ell * tlo + qc;
          I q2 = sq(thi) - I(2.0) * ell * thi + qc;
          I V_lo = one_m_nu * I(std::max(q1.l, q2.l), std::max(q1.h, q2.h));
          if (!diag) require(V_lo.h < t3_cap_target.l, std::string("T3 V_lo_hi exceeded cap on ") + t3_specs[k].first);
          if (diag) {
            std::lock_guard<std::mutex> lk(err_mtx);
            std::cout << "[T3] " << t3_specs[k].first << " (" << sp.id << ") | min_maj_margin=" << min_margin
                      << " | alpha_tail_hi=" << r3_t.alpha_hi << " (pimax=" << (sp.pimax_4/10000.0)
                      << ", minP=" << r3_t.min_P_lo << ") | V_lo_hi=" << std::setprecision(8) << V_lo.h << "\n";
          }
          t3_outs[k] = {t3_specs[k].first, sp.id, min_margin, r3_t, V_lo};
        } catch (const std::exception& e) {
          std::lock_guard<std::mutex> lk(err_mtx);
          if (first_err.empty()) first_err = e.what();
        }
      });
    }
    for (auto& th : t3_threads) th.join();
    if (!first_err.empty()) throw std::runtime_error(first_err);

    // ------------------------------------------------------------------------
    // Emit compact pure-dyadic JSON receipt (< 300 KB, zero floats!)
    // ------------------------------------------------------------------------
    double global_V_hi = 0.0;
    for (const auto& bo : band_outs) global_V_hi = std::max(global_V_hi, bo.V_alg_hi.h);
    std::string self_sha = sha256_file(self_path);

    std::ofstream out(out_path);
    require(bool(out), "cannot open output receipt: " + out_path);
    out << "{\n";
    out << "  \"schema\": \"conditioned-polarized-r3-v1\",\n";
    out << "  \"agent_id\": \"gemini-753f\",\n";
    out << "  \"cpp_source_sha256\": \"" << self_sha << "\",\n";
    out << "  \"pi_iv\": " << iv_json(pi) << ",\n";
    out << "  \"witness\": {\"eps_num\": 14813, \"eps_den\": 19375, \"nu_num\": 29, \"nu_den\": 1250, \"epsh_num\": 25, \"epsh_den\": 31, \"nuh_num\": 29, \"nuh_den\": 1221},\n";
    out << "  \"cap_target_num\": 713090, \"cap_target_den\": 1000000,\n";
    out << "  \"t3_cap_target_num\": 713048, \"t3_cap_target_den\": 1000000,\n";
    out << "  \"global_V_alg_hi_dy\": " << dy_json(global_V_hi) << ",\n";
    out << "  \"bands\": [\n";
    for (size_t i = 0; i < band_outs.size(); ++i) {
      const auto& bo = band_outs[i];
      out << "    {\"id\": \"" << bo.sp.id << "\", "
          << "\"tlo_4\": " << bo.sp.tlo_4 << ", \"thi_4\": " << bo.sp.thi_4 << ", "
          << "\"ell_4\": " << bo.sp.ell_4 << ", \"beta_4\": " << bo.sp.beta_4 << ", "
          << "\"lam_4\": " << bo.sp.lam_4 << ", \"pimax_4\": " << bo.sp.pimax_4 << ", "
          << "\"U_max_hi_dy\": " << dy_json(bo.U_max_hi.h) << ", "
          << "\"alpha_cond_hi_dy\": " << dy_json(bo.r3.alpha_hi) << ", "
          << "\"min_P_lo_dy\": " << dy_json(bo.r3.min_P_lo) << ", "
          << "\"uncond_alpha_lo_dy\": " << dy_json(bo.r3.uncond_alpha_lo) << ", "
          << "\"r3_boxes\": " << bo.r3.boxes_checked << ", "
          << "\"J_max_hi_dy\": " << dy_json(bo.J_max_hi.h) << ", "
          << "\"V_alg_hi_dy\": " << dy_json(bo.V_alg_hi.h) << "}"
          << (i + 1 < band_outs.size() ? "," : "") << "\n";
    }
    out << "  ],\n";
    out << "  \"theorem3_tail_profiles\": [\n";
    for (size_t k = 0; k < t3_outs.size(); ++k) {
      const auto& t3 = t3_outs[k];
      out << "    {\"label\": \"" << t3.label << "\", \"band_id\": \"" << t3.band_id << "\", "
          << "\"U_lo_num\": 1, \"U_lo_den\": 2500, "
          << "\"min_maj_margin_lo_dy\": " << dy_json(t3.min_maj_margin_lo) << ", "
          << "\"alpha_tail_hi_dy\": " << dy_json(t3.r3_tail.alpha_hi) << ", "
          << "\"min_P_tail_lo_dy\": " << dy_json(t3.r3_tail.min_P_lo) << ", "
          << "\"r3_tail_boxes\": " << t3.r3_tail.boxes_checked << ", "
          << "\"V_lo_hi_dy\": " << dy_json(t3.V_lo_hi.h) << "}"
          << (k + 1 < t3_outs.size() ? "," : "") << "\n";
    }
    out << "  ]\n";
    out << "}\n";
    out.close();

    std::cout << "[OK] certify_conditioned_r3 passed all " << band_outs.size()
              << " bands + 3 T3 profiles: global_V_alg_hi = " << std::setprecision(9) << global_V_hi
              << " < 0.713090 (benchmark 1/V_alg_hi > " << std::setprecision(10) << div_dn(1.0, global_V_hi) << ")\n";
    return 0;
  } catch (const std::exception& e) {
    std::cerr << e.what() << "\n";
    return 1;
  }
}
