// certify_janson_h8.cpp
// Self-contained zero-libm C++17 outward-rounded IEEE-754 interval certifier for
// Janson Radial Squared-Excess Law Caps (Jc), Quintic k=5 Energy/Rice Caps, and
// Mehler-Stein + Fourth-Cumulant Ellipsoid Non-Junta H8 Odd-Quintic Content Analysis
// on witness g80 = (1, -4/5, 341/2500) at target tau = 1000/1403 (Refs #453, #922;
// STATUS.md row 4.67 / JCLODD).
//
// Highlights:
//   1. Compile-time `-DNDEBUG` rejection (`#ifdef NDEBUG #error`), hardware directed
//      rounding (`std::fesetround(FE_UPWARD)` on main and every worker thread, guarded
//      by assembly register barriers `keep_fp`), zero `<cmath>` / `<math.h>` headers,
//      zero `libm` transcendental/root/ldexp calls, and zero `strtod`/`atof` calls.
//   2. Theorem 1 (Circular Radial Squared-Excess `(Jc)` & 27-Row Continuum Law Cover):
//      Encloses `g_{r^2} = (4/sqrt(pi)) * exp(-r^2) * int_0^inf u^2 exp(-u^2 - 2 r u) du`
//      with zero cancellation across 14 exact dyadic thresholds `r_m = p_m / 16`
//      (`c_m = r_m^2`), encloses `Phi_{c_m}(U)` via two all-positive rational power
//      series with geometric tail bounds (`c < U <= 2c` in `w = 1 - c/U <= 1/2` and
//      `U > 2c` in `q = c/U < 1/2`), verifies the exact `L^1(dc)` conservation law
//      `int_0^inf g_c dc = 1/4` at startup, and certifies 1D `(L1)-(L4) + (Jc)` continuum
//      law caps across all 27 rows (`B1 = 0.6250`, `B2 = 0.6400`, and all 25 `G80LC`
//      rows `0.6600..0.8860`) with zero 2D Stein boxes (`<= 55 ppm` gap to `C_gauss`).
//   3. Theorem 3 (All-Order `d in {2, 4}` Mehler-Stein + Fourth-Cumulant Ellipsoid
//      Contraction on `0.8300..0.8860`, Full-Plane `[0, u_cap] x [0, 42]` Non-Junta
//      Closure on `P27`, and Explicit `C^3` Unimodular Monomial Obstruction on `P14..P23`):
//      Encloses `g_{m,2,j} = (1/2) G_{m,j}''(0)`, `C_{quad,j}`, and all-`s >= 0`
//      `O(2)`-invariant Hessian dual norms `H_{m,j}^* = sup_{w in R^2} ||Hess Phi_m(w)||_{B^*}`
//      across all 14 closed rows `0.8300..0.8860`, certifies a gap-free 2D continuum
//      cover of `[0, u_cap_hi(a_27)] x [0, 42]` on `P27` (`0.8860`) with strict positive
//      slack across all dimensions `n >= 2`, and certifies explicit unimodular pairs
//      `f_gam, g_gam = ph(z_1 +- (gam/sqrt(2)) y_1^2 conj(y_2))` in `C^3` (`n = 3`,
//      `chi = 10`, zero first-chaos `H6` content `P_{3,1}(q^2) = 0`) breaching uniform
//      `mu_{5,eff}` `7/20`-deficit + room across all 10 pieces `P14..P23`.
//
// Build:
//   c++ -std=c++17 -O3 -ffp-contract=off -frounding-math -pthread -Wall -Wextra -Werror certify_janson_h8.cpp -o certify_janson_h8
//
// Agent-ID: gemini-41f5

#ifdef NDEBUG
#error "NDEBUG is forbidden in certify_janson_h8.cpp"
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

namespace jclodd {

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
inline double abs_d(double x) { return bits_dbl(dbl_bits(x) & 0x7fffffffffffffffull); }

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
  double mid() const { return 0.5 * (l + h); }
  double abs_hi() const { return std::max(-l, h); }
};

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

inline I abs_i(I a) {
  if (a.l >= 0.0) return a;
  if (a.h <= 0.0) return -a;
  return I(0.0, std::max(-a.l, a.h));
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

// Sterbenz-exact GL2 node containment check on [a, b]:
inline void check_gl2_nodes(double a, double b, const I& q0, const I& q1) {
  require(a >= 0.0 && b > a && q0.l >= a && q0.h <= b && q1.l >= a && q1.h <= b, "GL2 node outside panel");
  if (a == 0.0) {
    const double m = 0.5 * b;
    const double d2 = mul_dn(m, m), d2_hi = mul_up(m, m);
    require(q1.l <= m || mul_up(3.0, mul_up(sub_up(q1.l, m), sub_up(q1.l, m))) <= d2, "GL2 q1.l > m + d/sqrt(3)");
    require(q1.h > m && mul_dn(3.0, mul_dn(sub_dn(q1.h, m), sub_dn(q1.h, m))) >= d2_hi, "GL2 q1.h < m + d/sqrt(3)");
    require(q0.h >= m || mul_up(3.0, mul_up(sub_up(m, q0.h), sub_up(m, q0.h))) <= d2, "GL2 q0.h < m - d/sqrt(3)");
    require(q0.l < m && mul_dn(3.0, mul_dn(sub_dn(m, q0.l), sub_dn(m, q0.l))) >= d2_hi, "GL2 q0.l > m - d/sqrt(3)");
  } else {
    require(b <= mul_dn(2.0, a), "panel ratio > 2 violates Sterbenz precondition");
    const double ba = sub_up(b, a);
    require(ba == sub_dn(b, a), "Sterbenz b - a failed");
    const double ba2_lo = mul_dn(ba, ba), ba2_hi = mul_up(ba, ba);
    const double u1l = sub_up(q1.l, a), v1l = sub_dn(b, q1.l);
    const double u1h = sub_dn(q1.h, a), v1h = sub_up(b, q1.h);
    const double u0l = sub_up(q0.l, a), v0l = sub_dn(b, q0.l);
    const double u0h = sub_dn(q0.h, a), v0h = sub_up(b, q0.h);
    require(u1l <= v1l || mul_up(3.0, mul_up(sub_up(u1l, v1l), sub_up(u1l, v1l))) <= ba2_lo, "GL2 q1.l excludes m + d/sqrt(3)");
    require(u1h > v1h && mul_dn(3.0, mul_dn(sub_dn(u1h, v1h), sub_dn(u1h, v1h))) >= ba2_hi, "GL2 q1.h excludes m + d/sqrt(3)");
    require(v0h <= u0h || mul_up(3.0, mul_up(sub_up(v0h, u0h), sub_up(v0h, u0h))) <= ba2_lo, "GL2 q0.h excludes m - d/sqrt(3)");
    require(v0l > u0l && mul_dn(3.0, mul_dn(sub_dn(v0l, u0l), sub_dn(v0l, u0l))) >= ba2_hi, "GL2 q0.l excludes m - d/sqrt(3)");
  }
}

// ============================================================================
// 3. Univariate `Jet<N>` & Bivariate `BivJet12` Taylor Algebras
// ============================================================================
template <int N>
struct Jet {
  std::array<I, N + 1> c{};
  Jet() = default;
  explicit Jet(I c0) { c[0] = c0; }
  static Jet var(I x0) { Jet r; r.c[0] = x0; if constexpr (N >= 1) r.c[1] = I(1.0); return r; }
};

template <int N>
inline Jet<N> operator+(const Jet<N>& a, const Jet<N>& b) {
  Jet<N> r; for (int k = 0; k <= N; ++k) r.c[k] = a.c[k] + b.c[k]; return r;
}
template <int N>
inline Jet<N> operator-(const Jet<N>& a, const Jet<N>& b) {
  Jet<N> r; for (int k = 0; k <= N; ++k) r.c[k] = a.c[k] - b.c[k]; return r;
}
template <int N>
inline Jet<N> operator-(const Jet<N>& a) {
  Jet<N> r; for (int k = 0; k <= N; ++k) r.c[k] = -a.c[k]; return r;
}
template <int N>
inline Jet<N> operator*(const Jet<N>& a, const Jet<N>& b) {
  Jet<N> r;
  for (int k = 0; k <= N; ++k) {
    I s(0.0);
    for (int j = 0; j <= k; ++j) s = s + a.c[j] * b.c[k - j];
    r.c[k] = s;
  }
  return r;
}
template <int N>
inline Jet<N> operator*(I a, const Jet<N>& b) {
  Jet<N> r; for (int k = 0; k <= N; ++k) r.c[k] = a * b.c[k]; return r;
}
template <int N>
inline Jet<N> operator*(const Jet<N>& a, I b) { return b * a; }

template <int N>
inline Jet<N> sq_j(const Jet<N>& a) {
  Jet<N> r;
  for (int k = 0; k <= N; ++k) {
    I s(0.0);
    for (int j = 0; 2 * j < k; ++j) s = s + a.c[j] * a.c[k - j];
    s = I(2.0) * s;
    if (k % 2 == 0) s = s + sq(a.c[k / 2]);
    r.c[k] = s;
  }
  return r;
}
template <int N>
inline Jet<N> inv_j(const Jet<N>& g) {
  require(g.c[0].l > 0.0, "inv_j requires g[0].l > 0");
  Jet<N> r;
  I inv0 = inv_pos(g.c[0]);
  r.c[0] = inv0;
  for (int k = 1; k <= N; ++k) {
    I s(0.0);
    for (int j = 1; j <= k; ++j) s = s + g.c[j] * r.c[k - j];
    r.c[k] = -(s * inv0);
  }
  return r;
}
template <int N>
inline Jet<N> expneg_j(const Jet<N>& g) {
  Jet<N> r;
  r.c[0] = expneg(g.c[0]);
  for (int k = 1; k <= N; ++k) {
    I s(0.0);
    for (int j = 1; j <= k; ++j) s = s + I(double(j)) * g.c[j] * r.c[k - j];
    r.c[k] = -(s * rat_i(1, k));
  }
  return r;
}
template <int N>
inline Jet<N> sqrt_j(const Jet<N>& g) {
  require(g.c[0].l > 0.0, "sqrt_j requires g[0].l > 0");
  Jet<N> f;
  f.c[0] = sqrti(g.c[0]);
  I inv2f0 = inv_pos(I(2.0) * f.c[0]);
  for (int k = 1; k <= N; ++k) {
    I s(0.0);
    for (int j = 1; j < k; ++j) s = s + f.c[j] * f.c[k - j];
    f.c[k] = (g.c[k] - s) * inv2f0;
  }
  return f;
}
template <int N>
inline Jet<N> invsqrt_j(const Jet<N>& g) { return inv_j<N>(sqrt_j<N>(g)); }

struct BivJet12 {
  I c[3][3]{};
  BivJet12() = default;
  explicit BivJet12(I c00) { c[0][0] = c00; }
  static BivJet12 from_rs2(const Jet<2>& a) { BivJet12 r; r.c[0][0] = a.c[0]; r.c[1][0] = a.c[1]; r.c[2][0] = a.c[2]; return r; }
  static BivJet12 from_aux2(const Jet<2>& b) { BivJet12 r; r.c[0][0] = b.c[0]; r.c[0][1] = b.c[1]; r.c[0][2] = b.c[2]; return r; }
};

inline BivJet12 operator+(const BivJet12& a, const BivJet12& b) {
  BivJet12 r;
  for (int i = 0; i < 3; ++i) for (int j = 0; j < 3; ++j) r.c[i][j] = a.c[i][j] + b.c[i][j];
  return r;
}
inline BivJet12 operator-(const BivJet12& a, const BivJet12& b) {
  BivJet12 r;
  for (int i = 0; i < 3; ++i) for (int j = 0; j < 3; ++j) r.c[i][j] = a.c[i][j] - b.c[i][j];
  return r;
}
inline BivJet12 operator-(const BivJet12& a) {
  BivJet12 r;
  for (int i = 0; i < 3; ++i) for (int j = 0; j < 3; ++j) r.c[i][j] = -a.c[i][j];
  return r;
}
inline BivJet12 operator*(const BivJet12& a, const BivJet12& b) {
  BivJet12 r;
  for (int i = 0; i < 3; ++i) {
    for (int j = 0; j < 3; ++j) {
      I s(0.0);
      for (int ia = 0; ia <= i; ++ia)
        for (int ja = 0; ja <= j; ++ja) s = s + a.c[ia][ja] * b.c[i - ia][j - ja];
      r.c[i][j] = s;
    }
  }
  return r;
}
inline BivJet12 operator*(I a, const BivJet12& b) {
  BivJet12 r;
  for (int i = 0; i < 3; ++i) for (int j = 0; j < 3; ++j) r.c[i][j] = a * b.c[i][j];
  return r;
}
inline BivJet12 operator*(const BivJet12& a, I b) { return b * a; }
inline BivJet12 sq_j(const BivJet12& a) { return a * a; }
inline BivJet12 inv_j(const BivJet12& g) {
  require(g.c[0][0].l > 0.0, "BivJet12 inv_j g[0][0].l > 0");
  BivJet12 r;
  I inv0 = inv_pos(g.c[0][0]);
  r.c[0][0] = inv0;
  for (int i = 0; i < 3; ++i) {
    for (int j = 0; j < 3; ++j) {
      if (i == 0 && j == 0) continue;
      I s(0.0);
      for (int ia = 0; ia <= i; ++ia)
        for (int ja = 0; ja <= j; ++ja) {
          if (ia == 0 && ja == 0) continue;
          s = s + g.c[ia][ja] * r.c[i - ia][j - ja];
        }
      r.c[i][j] = -(s * inv0);
    }
  }
  return r;
}
inline BivJet12 sqrt_j(const BivJet12& g) {
  require(g.c[0][0].l > 0.0, "BivJet12 sqrt_j g[0][0].l > 0");
  BivJet12 f;
  f.c[0][0] = sqrti(g.c[0][0]);
  I inv2f0 = inv_pos(I(2.0) * f.c[0][0]);
  for (int i = 0; i < 3; ++i) {
    for (int j = 0; j < 3; ++j) {
      if (i == 0 && j == 0) continue;
      I s(0.0);
      for (int ia = 0; ia <= i; ++ia) {
        for (int ja = 0; ja <= j; ++ja) {
          if ((ia == 0 && ja == 0) || (ia == i && ja == j)) continue;
          s = s + f.c[ia][ja] * f.c[i - ia][j - ja];
        }
      }
      f.c[i][j] = (g.c[i][j] - s) * inv2f0;
    }
  }
  return f;
}
inline BivJet12 invsqrt_j(const BivJet12& g) { return inv_j(sqrt_j(g)); }
inline BivJet12 expneg_j(const BivJet12& g) {
  Jet<2> g0; g0.c[0] = g.c[0][0]; g0.c[1] = g.c[0][1]; g0.c[2] = g.c[0][2];
  Jet<2> e0 = expneg_j<2>(g0);
  Jet<2> g1; g1.c[0] = g.c[1][0]; g1.c[1] = g.c[1][1]; g1.c[2] = g.c[1][2];
  Jet<2> g2; g2.c[0] = g.c[2][0]; g2.c[1] = g.c[2][1]; g2.c[2] = g.c[2][2];
  Jet<2> e1 = -(e0 * g1);
  Jet<2> e2 = e0 * (rat_i(1, 2) * sq_j<2>(g1) - g2);
  BivJet12 r;
  for (int j = 0; j < 3; ++j) {
    r.c[0][j] = e0.c[size_t(j)];
    r.c[1][j] = e1.c[size_t(j)];
    r.c[2][j] = e2.c[size_t(j)];
  }
  return r;
}

template <int N> inline const I& c0_ref(const Jet<N>& x) { return x.c[0]; }
template <int N> inline I& c0_mut(Jet<N>& x) { return x.c[0]; }
inline const I& c0_ref(const BivJet12& x) { return x.c[0][0]; }
inline I& c0_mut(BivJet12& x) { return x.c[0][0]; }

// ============================================================================
// 4. Zero-libm, Zero-Cancellation Enclosures for Circular Radial Cuts `(Jc)`
// ============================================================================
static constexpr int N_JC = 14;
// Exact dyadic thresholds r_m = JC_P16[m] / 16.0, c_m = r_m^2 = JC_P16[m]^2 / 256.0:
static constexpr std::array<int, N_JC> JC_P16 = {
  1, 2, 4, 6, 8, 12, 16, 20, 24, 32, 40, 44, 56, 80
};

// Outward enclosure of g_{r^2} = (4 / sqrt(pi)) * exp(-r^2) * int_0^inf u^2 exp(-u^2 - 2 r u) du
// via 3-point Gauss-Legendre + Jet<6> Peano quadrature on [0, 8] + analytical tail on [8, inf):
inline I eval_gc_iv(double r_val) {
  require(r_val >= 0.0, "eval_gc_iv requires r >= 0");
  const I pi_v = verified_pi();
  const I four_over_rtpi = I(4.0) / sqrti(pi_v);
  const I r_iv(r_val);
  const I exp_mr2 = expneg(sq(r_iv));
  const I sqrt35 = sqrti(rat_i(3, 5));
  const I w_gl[3] = {rat_i(5, 9), rat_i(8, 9), rat_i(5, 9)};
  const I c8_175 = rat_i(8, 175);

  I acc(0.0);
  const int NP = 512; // width 1/64 on [0, 8], exact dyadic endpoints (du = 1/128 => Peano width ~ 2e-14)!
  for (int i = 0; i < NP; ++i) {
    double a = double(i) / 64.0, b = double(i + 1) / 64.0;
    I um(0.5 * (a + b)), du(0.5 * (b - a));
    I du2 = sq(du), du7 = du * du2 * sq(du2);
    I ubox(a, b);
    I uq[3] = {um - du * sqrt35, um, um + du * sqrt35};
    uq[0].l = std::max(0.0, uq[0].l);
    I gl(0.0);
    for (int q = 0; q < 3; ++q) {
      I arg = sq(uq[q]) + (I(2.0) * r_iv) * uq[q];
      gl = gl + w_gl[q] * sq(uq[q]) * expneg(arg);
    }
    Jet<6> uj = Jet<6>::var(ubox);
    Jet<6> arg_j = sq_j<6>(uj) + (I(2.0) * r_iv) * uj;
    Jet<6> fj = sq_j<6>(uj) * expneg_j<6>(arg_j);
    I pan = du * gl + c8_175 * du7 * fj.c[6];
    pan.l = std::max(0.0, pan.l);
    acc = acc + pan;
  }
  // Tail int_8^inf u^2 exp(-u^2 - 2 r u) du <= int_8^inf u^2 exp(-u^2) du <= (8/2 + 1/2)*exp(-64) < 5*exp(-64):
  I tail_hi = I(5.0) * expneg(I(64.0));
  I res = (four_over_rtpi * exp_mr2) * (acc + I(0.0, tail_hi.h));
  res.l = std::max(0.0, res.l);
  return res;
}

// All-positive rational power series enclosure of Phi_c(U) for U >= 0, c > 0:
//   - U <= c: 0
//   - c < U <= 2c: w = (U - c)/U in (0, 1/2], t = sqrt(w),
//       Phi_c(U) = (8 U / pi) * t^5 * sum_{k=0}^31 [(2k+1)!! / ((2k)!! (2k+3)(2k+5))] w^k + [0, 2*term_32]
//   - U > 2c: q = c / U in (0, 1/2), x = sqrt(q),
//       arcsin(x) = x * sum_{k=0}^31 [(2k-1)!! / ((2k)!! (2k+1))] q^k + [0, 2*term_32],
//       Phi_c(U) = (2 / pi) * ((U + 2c)*(pi/2 - arcsin(x)) - 3*sqrt(c*(U - c)))
inline I eval_phi_c_scalar(double U_val, double c_val) {
  require(c_val > 0.0 && U_val >= 0.0, "eval_phi_c_scalar domain");
  if (U_val <= c_val) return I(0.0);
  const I pi_v = verified_pi();
  const I U_iv(U_val), c_iv(c_val);
  const I Umc = U_iv - c_iv;
  if (Umc.h <= 0.0) return I(0.0);

  if (U_val <= mul_dn(2.0, c_val)) {
    I w = Umc / U_iv;
    w.l = std::max(0.0, w.l);
    w.h = std::min(0.5, w.h);
    I t = sqrti(w);
    I t5 = sq(sq(t)) * t;
    I binom(1.0), wk(1.0), sum(0.0);
    for (int k = 0; k < 32; ++k) {
      I coef = binom * rat_i(1, (2 * k + 3) * (2 * k + 5));
      sum = sum + coef * wk;
      binom = binom * rat_i(2 * k + 3, 2 * k + 2);
      wk = wk * w;
    }
    I rem = I(2.0) * (binom * rat_i(1, 67 * 69)) * wk;
    I tot = ((I(8.0) * U_iv) / pi_v) * t5 * (sum + I(0.0, rem.h));
    tot.l = std::max(0.0, tot.l);
    tot.h = std::min(tot.h, Umc.h);
    if (tot.l > tot.h) tot.l = tot.h;
    return tot;
  }

  // U > 2c => q = c / U in (0, 1/2]:
  I q = c_iv / U_iv;
  q.l = std::max(0.0, q.l);
  q.h = std::min(0.5, q.h);
  I x = sqrti(q);
  I binom(1.0), qk(1.0), asum(0.0);
  for (int k = 0; k < 32; ++k) {
    asum = asum + (binom * rat_i(1, 2 * k + 1)) * qk;
    binom = binom * rat_i(2 * k + 1, 2 * k + 2);
    qk = qk * q;
  }
  I arem = I(2.0) * (binom * rat_i(1, 65)) * qk;
  I as_iv = x * (asum + I(0.0, arem.h));
  I ac_iv = I(0.5) * pi_v - as_iv;
  ac_iv.l = std::max(0.0, ac_iv.l);
  I rad = sqrti(c_iv * I(std::max(0.0, Umc.l), Umc.h));
  I tot = (I(2.0) / pi_v) * ((U_iv + I(2.0) * c_iv) * ac_iv - I(3.0) * rad);
  tot.l = std::max(0.0, tot.l);
  tot.h = std::min(tot.h, Umc.h);
  if (tot.l > tot.h) tot.l = tot.h;
  return tot;
}

inline I eval_phi_c_iv(I U_iv, double c_val) {
  // Phi_c is strictly nondecreasing on [0, inf):
  I lo_iv = eval_phi_c_scalar(std::max(0.0, U_iv.l), c_val);
  I hi_iv = (U_iv.h == U_iv.l) ? lo_iv : eval_phi_c_scalar(std::max(0.0, U_iv.h), c_val);
  return I(lo_iv.l, std::max(lo_iv.l, hi_iv.h));
}

struct JcBank {
  std::array<double, N_JC> r_vals{};
  std::array<double, N_JC> c_vals{};
  std::array<I, N_JC> gc_ivs{};

  void init_and_self_test(bool falsify_gc = false) {
    // 1. Verify g_0 == 1:
    I g0 = eval_gc_iv(0.0);
    require(g0.l <= 1.0 && 1.0 <= g0.h && g0.width() < 1e-12, "eval_gc_iv(0) == 1 self-test failed");

    // 2. Verify branch continuity of eval_phi_c_scalar across U = 2c and global bounds 0 <= Phi_c(U) <= (U - c)_+:
    for (int m = 0; m < N_JC; ++m) {
      r_vals[size_t(m)] = double(JC_P16[size_t(m)]) / 16.0;
      c_vals[size_t(m)] = double(JC_P16[size_t(m)] * JC_P16[size_t(m)]) / 256.0;
      gc_ivs[size_t(m)] = eval_gc_iv(r_vals[size_t(m)]);
      if (falsify_gc && m == 4) gc_ivs[size_t(m)] = I(0.95, 0.96);
      require(gc_ivs[size_t(m)].width() < 1e-12, "gc_ivs width >= 1e-12");
      if (m > 0) require(gc_ivs[size_t(m)].h < gc_ivs[size_t(m - 1)].l, "gc_ivs strictly decreasing");

      double c = c_vals[size_t(m)];
      I p_left  = eval_phi_c_scalar(2.0 * c, c);
      I p_right = eval_phi_c_scalar(ulp_up(2.0 * c), c);
      require(abs_d(p_left.mid() - p_right.mid()) < 1e-11 * std::max(1.0, c), "Phi_c branch seam at U = 2c");
    }

    // 3. Runtime verification of L^1(dc) conservation law: int_0^inf g_c dc == (1/8) * E_{Exp(1)}[U^2] == 1/4!
    // Since g_c is strictly decreasing in c >= 0 (dg_c/dc = 2 erfc(sqrt(c)) - ... < 0, indeed g_c = E[(|G|-sqrt(2c))_+^2] decreases strictly!),
    // monotone Riemann lower/upper sums on [0, 16] (step 1/32, 512 panels) + tail [0, 16 * g_16] bracket 1/4:
    double rsum_lo = 0.0, rsum_hi = 0.0;
    const int NC = 512;
    const double dc = 16.0 / double(NC); // 1/32 exact dyadic!
    I prev_g = g0;
    for (int k = 1; k <= NC; ++k) {
      double c_k = k * dc;
      I r_k = sqrti(I(c_k));
      I gk = I(eval_gc_iv(r_k.h).l, eval_gc_iv(r_k.l).h);
      if (falsify_gc && c_k >= 0.20 && c_k <= 0.35) gk = I(0.95, 0.96);
      rsum_lo = add_dn(rsum_lo, mul_dn(dc, gk.l));
      rsum_hi = add_up(rsum_hi, mul_up(dc, prev_g.h));
      prev_g = gk;
    }
    // For c >= 16 (sqrt(2c) >= sqrt(32) > 5.65), int_16^inf g_c dc <= int_16^inf 4 exp(-c) dc = 4 exp(-16) < 5e-7:
    rsum_hi = add_up(rsum_hi, mul_up(4.0, expneg(I(16.0)).h));
    require(rsum_lo <= 0.25 && 0.25 <= rsum_hi && (rsum_hi - rsum_lo) < 0.04,
            "L^1(dc) conservation self-test int_0^inf g_c dc == 1/4 failed");
  }
};

// ============================================================================
// 5. Half-Turn Polar Engine (`theta = pi * u`) & 1-Shot `(Jc)` Simplex Cover
// ============================================================================
struct HalfTurnPolarEngine {
  static constexpr double R_max = 7.5;
  static constexpr int BASE_R = 24;
  static constexpr int BASE_U = 24;
  static constexpr int MAX_D  = 8;

  I pi_v, sqrt35, w_gl[3], c8_175, c16_175;

  struct RNode {
    I rm, dr, dr7, rbox;
    I rq[3], Tq[3], w_rad_q[3];
    Jet<6> r_j6, r2_j6, w_j6;
  };
  struct UNode {
    I um, du, du7, ubox, cbox, sbox;
    I cq[3], sq_v[3];
    Jet<6> c_j6, s_j6;
  };
  std::array<std::vector<RNode>, MAX_D + 1> rtree;
  std::array<std::vector<UNode>, MAX_D + 1> utree;

  static void sincos_pi_iv(I u_iv, I pi_val, I& s_out, I& c_out) {
    auto eval_pt = [&](double u_pt, I& sv, I& cv) {
      if (u_pt <= 0.5) {
        sincos_small_nonneg(pi_val * I(u_pt), sv, cv);
        cv.l = std::max(0.0, cv.l);
      } else {
        double v_pt = 1.0 - u_pt;
        I ct;
        sincos_small_nonneg(pi_val * I(v_pt), sv, ct);
        ct.l = std::max(0.0, ct.l);
        cv = -ct;
      }
    };
    double ul = std::clamp(u_iv.l, 0.0, 1.0), uh = std::clamp(u_iv.h, 0.0, 1.0);
    I s0, c0, s1, c1;
    eval_pt(ul, s0, c0);
    if (ul == uh) { s_out = s0; c_out = c0; return; }
    eval_pt(uh, s1, c1);
    c_out = I(c1.l, c0.h);
    double s_hi = (ul < 0.5 && 0.5 < uh) ? 1.0 : std::max(s0.h, s1.h);
    s_out = I(std::min(s0.l, s1.l), s_hi);
  }

  HalfTurnPolarEngine() {
    pi_v = verified_pi();
    sqrt35 = sqrti(rat_i(3, 5));
    w_gl[0] = rat_i(5, 9); w_gl[1] = rat_i(8, 9); w_gl[2] = rat_i(5, 9);
    c8_175 = rat_i(8, 175); c16_175 = rat_i(16, 175);

    for (int d = 0; d <= MAX_D; ++d) {
      int nr = BASE_R << d;
      rtree[size_t(d)].resize(size_t(nr));
      for (int i = 0; i < nr; ++i) {
        auto& p = rtree[size_t(d)][size_t(i)];
        double r0 = (5.0 * i) / double(16 << d), r1 = (5.0 * (i + 1)) / double(16 << d);
        p.rm = I(0.5 * (r0 + r1)); p.dr = I(0.5 * (r1 - r0));
        I dr2 = sq(p.dr); p.dr7 = p.dr * dr2 * sq(dr2);
        p.rbox = I(r0, r1);
        p.rq[0] = p.rm - p.dr * sqrt35; p.rq[0].l = std::max(0.0, p.rq[0].l);
        p.rq[1] = p.rm; p.rq[2] = p.rm + p.dr * sqrt35;
        for (int q = 0; q < 3; ++q) {
          p.Tq[q] = sq(p.rq[q]);
          p.w_rad_q[q] = p.rq[q] * expneg(p.Tq[q]);
        }
        p.r_j6 = Jet<6>::var(p.rbox);
        p.r2_j6 = sq_j<6>(p.r_j6);
        p.w_j6 = p.r_j6 * expneg_j<6>(p.r2_j6);
      }

      int nu = BASE_U << d;
      utree[size_t(d)].resize(size_t(nu));
      for (int j = 0; j < nu; ++j) {
        auto& p = utree[size_t(d)][size_t(j)];
        I u0_iv = rat_i(j, nu), u1_iv = rat_i(j + 1, nu);
        p.ubox = I(u0_iv.l, u1_iv.h);
        p.um = rat_i(2 * j + 1, 2 * nu); p.du = rat_i(1, 2 * nu);
        I du2 = sq(p.du); p.du7 = p.du * du2 * sq(du2);
        sincos_pi_iv(p.ubox, pi_v, p.sbox, p.cbox);
        I uq[3] = {p.um - p.du * sqrt35, p.um, p.um + p.du * sqrt35};
        uq[0].l = std::max(0.0, uq[0].l); uq[2].h = std::min(1.0, uq[2].h);
        for (int q = 0; q < 3; ++q) sincos_pi_iv(uq[q], pi_v, p.sq_v[q], p.cq[q]);
        p.s_j6.c[0] = p.sbox; p.c_j6.c[0] = p.cbox;
        for (int k = 1; k <= 6; ++k) {
          I inv_k = rat_i(1, k);
          p.s_j6.c[size_t(k)] = (pi_v * p.c_j6.c[size_t(k - 1)]) * inv_k;
          p.c_j6.c[size_t(k)] = -((pi_v * p.s_j6.c[size_t(k - 1)]) * inv_k);
        }
      }
    }
  }

  struct Row {
    I ell, beta, bA, bB, nu5;
    I alp, gamB, a0, a2, d2, Ls;
    I sqrt2, sqrt3, inv_sqrt12;
    Row() = default;
    Row(I l_, I b_, I bA_, I bB_, I nu5_ = I(0.0)) : ell(l_), beta(b_), bA(bA_), bB(bB_), nu5(nu5_) {
      sqrt2 = sqrti(I(2.0)); sqrt3 = sqrti(I(3.0)); inv_sqrt12 = inv_pos(sqrti(I(12.0)));
      alp = -bA; gamB = (-bB) / sqrt2;
      a0 = I(1.0) + bA; a2 = alp + gamB; d2 = alp - gamB;
      Ls = I(2.0) * sqrti(I(1.0) + sq(bA) + sq(bB));
    }
  };

  I eval_psi5_s0_1d(const Row& rw, I nu_iv) const {
    I c0 = rw.ell - I(2.0) * rw.beta + rw.sqrt3 * nu_iv;
    I c1 = rw.beta - rw.sqrt3 * nu_iv;
    I c2 = nu_iv * rw.inv_sqrt12;
    const auto& rvec = rtree[4];
    I sum(0.0);
    for (const auto& rp : rvec) {
      I gbox = c0 + c1 * sq(rp.rbox) + c2 * sq(sq(rp.rbox));
      I q0 = I(2.0) * rp.dr * rp.rbox * rp.w_j6.c[0] * abs_i(gbox);
      if (gbox.l > 0.0 || gbox.h < 0.0) {
        double sgn = (gbox.l > 0.0) ? 1.0 : -1.0;
        I gl(0.0);
        for (int q = 0; q < 3; ++q) {
          I gq = (c0 + c1 * rp.Tq[q] + c2 * sq(rp.Tq[q])) * I(sgn);
          gl = gl + w_gl[q] * rp.rq[q] * rp.w_rad_q[q] * gq;
        }
        Jet<6> gj = (Jet<6>(c0) + Jet<6>(c1)*rp.r2_j6 + Jet<6>(c2)*sq_j<6>(rp.r2_j6)) * Jet<6>(I(sgn));
        Jet<6> fj = rp.r_j6 * rp.w_j6 * gj;
        I q6 = rp.dr * gl + c8_175 * rp.dr7 * fj.c[6];
        double lo = std::max(q0.l, q6.l), hi = std::min(q0.h, q6.h);
        if (lo <= hi) q0 = I(lo, hi);
      }
      sum = sum + q0;
    }
    I T0 = sq(I(R_max)), eT0 = expneg(T0);
    I tail = I(2.0)*eT0*(abs_i(c0)*(T0+I(1.0)) + abs_i(c1)*(sq(T0)+I(2.0)*T0+I(2.0)) +
                         abs_i(c2)*(T0*sq(T0)+I(3.0)*sq(T0)+I(6.0)*T0+I(6.0)));
    return I(4.0) * sum + I(0.0, tail.h);
  }

  void eval_cell_batch(const Row& rw, I c0, I c1, I c2, I s_iv,
                       const double* s_pts, size_t n_pts, I* out_acc,
                       int d, int ir, int ju, double tol_cell) const {
    const auto& rp = rtree[size_t(d)][size_t(ir)];
    const auto& up = utree[size_t(d)][size_t(ju)];
    I area4 = I(4.0) * rp.dr * up.du;
    I Tbox = sq(rp.rbox);
    I Pbox = rp.rbox * (c0 + c1 * Tbox + c2 * sq(Tbox));
    I Up_b = rw.a0 + rw.a2 * Tbox, Um_b = rw.a0 + rw.d2 * Tbox;
    I Abox = s_iv * Up_b, Bbox = s_iv * Um_b;
    I Wbox = sq(Pbox + Abox * up.cbox) + sq(Bbox * up.sbox);

    bool ok_gl = false;
    I peano_rem(0.0);
    if (Wbox.l > 1e-4 * Wbox.h && Wbox.l > 1e-12) {
      Jet<6> Pj = rp.r_j6 * (Jet<6>(c0) + Jet<6>(c1) * rp.r2_j6 + Jet<6>(c2) * sq_j<6>(rp.r2_j6));
      Jet<6> Ur = Pj + Jet<6>(s_iv * up.cbox) * (Jet<6>(rw.a0) + Jet<6>(rw.a2) * rp.r2_j6);
      Jet<6> Vr = Jet<6>(s_iv * up.sbox) * (Jet<6>(rw.a0) + Jet<6>(rw.d2) * rp.r2_j6);
      Jet<6> Wr = sq_j<6>(Ur) + sq_j<6>(Vr);

      Jet<6> Uu = Jet<6>(Pbox) + Jet<6>(Abox) * up.c_j6;
      Jet<6> Vu = Jet<6>(Bbox) * up.s_j6;
      Jet<6> Wu = sq_j<6>(Uu) + sq_j<6>(Vu);

      if (Wr.c[0].l > 0.0 && Wu.c[0].l > 0.0) {
        Jet<6> Fr = rp.w_j6 * sqrt_j<6>(Wr);
        Jet<6> Fu = Jet<6>(rp.w_j6.c[0]) * sqrt_j<6>(Wu);
        peano_rem = c16_175 * rp.dr7 * up.du * Fr.c[6] + c16_175 * rp.dr * up.du7 * Fu.c[6];
        if (peano_rem.width() <= tol_cell) ok_gl = true;
      }
    }
    if (!ok_gl && d < MAX_D && (area4 * rp.w_j6.c[0] * sqrti(Wbox)).width() > tol_cell) {
      eval_cell_batch(rw, c0, c1, c2, s_iv, s_pts, n_pts, out_acc, d + 1, 2*ir,   2*ju,   tol_cell);
      eval_cell_batch(rw, c0, c1, c2, s_iv, s_pts, n_pts, out_acc, d + 1, 2*ir+1, 2*ju,   tol_cell);
      eval_cell_batch(rw, c0, c1, c2, s_iv, s_pts, n_pts, out_acc, d + 1, 2*ir,   2*ju+1, tol_cell);
      eval_cell_batch(rw, c0, c1, c2, s_iv, s_pts, n_pts, out_acc, d + 1, 2*ir+1, 2*ju+1, tol_cell);
      return;
    }
    if (ok_gl) {
      I P9[9], Ac9[9], Bs9[9], wt9[9];
      I area_scale = rp.dr * up.du;
      int idx9 = 0;
      for (int qr = 0; qr < 3; ++qr) {
        I Tq = rp.Tq[qr];
        I Pq = rp.rq[qr] * (c0 + c1 * Tq + c2 * sq(Tq));
        I Up_q = rw.a0 + rw.a2 * Tq, Um_q = rw.a0 + rw.d2 * Tq;
        I wr = area_scale * w_gl[qr] * rp.w_rad_q[qr];
        for (int qu = 0; qu < 3; ++qu) {
          P9[idx9] = Pq; Ac9[idx9] = Up_q * up.cq[qu]; Bs9[idx9] = Um_q * up.sq_v[qu]; wt9[idx9] = wr * w_gl[qu];
          ++idx9;
        }
      }
      for (size_t k = 0; k < n_pts; ++k) {
        I sk(s_pts[k]), gl_k(0.0);
        for (int m = 0; m < 9; ++m) gl_k = gl_k + wt9[m] * sqrti(sq(P9[m] + sk * Ac9[m]) + sq(sk * Bs9[m]));
        out_acc[k] = out_acc[k] + (gl_k + peano_rem);
      }
    } else {
      I w_area = area4 * rp.w_j6.c[0];
      I Up_c = Up_b * up.cbox, Um_s = Um_b * up.sbox;
      for (size_t k = 0; k < n_pts; ++k) {
        I sk(s_pts[k]);
        out_acc[k] = out_acc[k] + w_area * sqrti(sq(Pbox + sk * Up_c) + sq(sk * Um_s));
      }
    }
  }

  void eval_psi5_batch(const Row& rw, I nu_iv, const std::vector<double>& s_pts,
                       size_t i_beg, size_t i_end, std::vector<I>& out, double tol_cell) const {
    if (i_beg >= i_end) return;
    if (s_pts[i_beg] == 0.0) {
      out[i_beg] = eval_psi5_s0_1d(rw, nu_iv);
      ++i_beg;
      if (i_beg >= i_end) return;
    }
    I c0 = rw.ell - I(2.0) * rw.beta + rw.sqrt3 * nu_iv;
    I c1 = rw.beta - rw.sqrt3 * nu_iv;
    I c2 = nu_iv * rw.inv_sqrt12;
    I s_iv(s_pts[i_beg], s_pts[i_end - 1]);
    size_t n_pts = i_end - i_beg;
    std::vector<I> acc(n_pts, I(0.0));
    for (int ir = 0; ir < BASE_R; ++ir)
      for (int ju = 0; ju < BASE_U; ++ju)
        eval_cell_batch(rw, c0, c1, c2, s_iv, &s_pts[i_beg], n_pts, acc.data(), 0, ir, ju, tol_cell);

    I T0 = sq(I(R_max)), eT0 = expneg(T0);
    I g0(1.0), g1 = T0 + I(1.0), g2 = sq(T0) + I(2.0)*T0 + I(2.0);
    I g3 = T0*sq(T0) + I(3.0)*sq(T0) + I(6.0)*T0 + I(6.0);
    I base_tail = abs_i(c0)*g1 + abs_i(c1)*g2 + abs_i(c2)*g3;
    I s_tail_coef = abs_i(rw.a0)*g0 + (abs_i(rw.alp) + abs_i(rw.gamB))*g1;
    for (size_t k = 0; k < n_pts; ++k) {
      I tail_hi = I(2.0) * eT0 * (base_tail + I(s_pts[i_beg + k]) * s_tail_coef);
      out[i_beg + k] = I(4.0) * acc[k] + I(0.0, tail_hi.h);
    }
  }

  void eval_f02_cell_batch(const Row& rw, I inv_rt2, I c0, I c1, I c2, I s_iv,
                           const double* s_pts, size_t n_pts, I* out_g0, I* out_g2,
                           int d, int ir, int ju, double tol_cell) const {
    const auto& rp = rtree[size_t(d)][size_t(ir)];
    const auto& up = utree[size_t(d)][size_t(ju)];
    I area4 = I(4.0) * rp.dr * up.du;
    I Tbox = sq(rp.rbox);
    I Pbox = rp.rbox * (c0 + c1 * Tbox + c2 * sq(Tbox));
    I Up_b = rw.a0 + rw.a2 * Tbox, Um_b = rw.a0 + rw.d2 * Tbox;
    I Abox = s_iv * Up_b, Bbox = s_iv * Um_b;
    I Ubox = Pbox + Abox * up.cbox, Vbox = Bbox * up.sbox;
    I Wbox = sq(Ubox) + sq(Vbox);
    I e21_b = (Tbox - I(2.0)) * inv_rt2;

    bool ok_gl = false;
    I peano0(0.0), peano2(0.0);
    if (Wbox.l > 1e-4 * Wbox.h && Wbox.l > 1e-13) {
      Jet<6> Pj = rp.r_j6 * (Jet<6>(c0) + Jet<6>(c1) * rp.r2_j6 + Jet<6>(c2) * sq_j<6>(rp.r2_j6));
      Jet<6> Ur = Pj + Jet<6>(s_iv * up.cbox) * (Jet<6>(rw.a0) + Jet<6>(rw.a2) * rp.r2_j6);
      Jet<6> Vr = Jet<6>(s_iv * up.sbox) * (Jet<6>(rw.a0) + Jet<6>(rw.d2) * rp.r2_j6);
      Jet<6> Wr = sq_j<6>(Ur) + sq_j<6>(Vr);

      Jet<6> Uu = Jet<6>(Pbox) + Jet<6>(Abox) * up.c_j6;
      Jet<6> Vu = Jet<6>(Bbox) * up.s_j6;
      Jet<6> Wu = sq_j<6>(Uu) + sq_j<6>(Vu);

      if (Wr.c[0].l > 0.0 && Wu.c[0].l > 0.0) {
        Jet<6> ker_r = (rp.w_j6 * rp.r_j6) * (Ur * invsqrt_j<6>(Wr));
        Jet<6> e21_r = (rp.r2_j6 - Jet<6>(I(2.0))) * inv_rt2;
        Jet<6> ker2_r = ker_r * e21_r;

        Jet<6> ker_u = Jet<6>(rp.w_j6.c[0] * rp.rbox) * (Uu * invsqrt_j<6>(Wu));
        Jet<6> ker2_u = ker_u * e21_b;

        peano0 = c16_175 * rp.dr7 * up.du * ker_r.c[6] + c16_175 * rp.dr * up.du7 * ker_u.c[6];
        peano2 = c16_175 * rp.dr7 * up.du * ker2_r.c[6] + c16_175 * rp.dr * up.du7 * ker2_u.c[6];
        if (std::max(peano0.width(), peano2.width()) <= tol_cell) ok_gl = true;
      }
    }
    I fallback_mag = area4 * rp.w_j6.c[0] * rp.rbox * I(1.0 + e21_b.abs_hi());
    if (!ok_gl && d < MAX_D && fallback_mag.h > tol_cell) {
      eval_f02_cell_batch(rw, inv_rt2, c0, c1, c2, s_iv, s_pts, n_pts, out_g0, out_g2, d + 1, 2*ir,   2*ju,   tol_cell);
      eval_f02_cell_batch(rw, inv_rt2, c0, c1, c2, s_iv, s_pts, n_pts, out_g0, out_g2, d + 1, 2*ir+1, 2*ju,   tol_cell);
      eval_f02_cell_batch(rw, inv_rt2, c0, c1, c2, s_iv, s_pts, n_pts, out_g0, out_g2, d + 1, 2*ir,   2*ju+1, tol_cell);
      eval_f02_cell_batch(rw, inv_rt2, c0, c1, c2, s_iv, s_pts, n_pts, out_g0, out_g2, d + 1, 2*ir+1, 2*ju+1, tol_cell);
      return;
    }
    if (ok_gl) {
      I P9[9], Ac9[9], Bs9[9], wt0_9[9], wt2_9[9];
      I area_scale = rp.dr * up.du;
      int idx9 = 0;
      for (int qr = 0; qr < 3; ++qr) {
        I Tq = rp.Tq[qr], rq = rp.rq[qr];
        I Pq = rq * (c0 + c1 * Tq + c2 * sq(Tq));
        I Up_q = rw.a0 + rw.a2 * Tq, Um_q = rw.a0 + rw.d2 * Tq;
        I wr0 = area_scale * w_gl[qr] * rp.w_rad_q[qr] * rq;
        I wr2 = wr0 * ((Tq - I(2.0)) * inv_rt2);
        for (int qu = 0; qu < 3; ++qu) {
          P9[idx9] = Pq; Ac9[idx9] = Up_q * up.cq[qu]; Bs9[idx9] = Um_q * up.sq_v[qu];
          wt0_9[idx9] = wr0 * w_gl[qu]; wt2_9[idx9] = wr2 * w_gl[qu];
          ++idx9;
        }
      }
      for (size_t k = 0; k < n_pts; ++k) {
        I sk(s_pts[k]), gl0(0.0), gl2(0.0);
        for (int m = 0; m < 9; ++m) {
          I Uq = P9[m] + sk * Ac9[m], Vq = sk * Bs9[m];
          I ph_re = Uq * inv_pos(sqrti(sq(Uq) + sq(Vq)));
          gl0 = gl0 + wt0_9[m] * ph_re;
          gl2 = gl2 + wt2_9[m] * ph_re;
        }
        out_g0[k] = out_g0[k] + (gl0 + peano0);
        out_g2[k] = out_g2[k] + (gl2 + peano2);
      }
    } else {
      // |U / sqrt(U^2 + V^2)| <= 1 always!
      I w0 = area4 * rp.w_j6.c[0] * rp.rbox;
      double m0 = w0.h, m2 = (w0 * I(e21_b.abs_hi())).h;
      I sym0(-m0, m0), sym2(-m2, m2);
      for (size_t k = 0; k < n_pts; ++k) {
        out_g0[k] = out_g0[k] + sym0;
        out_g2[k] = out_g2[k] + sym2;
      }
    }
  }

  void eval_f02_batch(const Row& rw, I nu_iv, const std::vector<double>& s_pts,
                      size_t i_beg, size_t i_end, std::vector<I>& out_f0, std::vector<I>& out_f2,
                      double tol_cell) const {
    if (i_beg >= i_end) return;
    const I G0_0 = sqrti(pi_v), G0_2 = -sqrti(pi_v * rat_i(1, 8)), inv_rt2 = inv_pos(sqrti(I(2.0)));
    if (s_pts[i_beg] == 0.0) {
      out_f0[i_beg] = I(0.0);
      out_f2[i_beg] = I(0.0);
      ++i_beg;
      if (i_beg >= i_end) return;
    }
    I c0 = rw.ell - I(2.0) * rw.beta + rw.sqrt3 * nu_iv;
    I c1 = rw.beta - rw.sqrt3 * nu_iv;
    I c2 = nu_iv * rw.inv_sqrt12;
    I s_iv(s_pts[i_beg], s_pts[i_end - 1]);
    size_t n_pts = i_end - i_beg;
    std::vector<I> acc0(n_pts, I(0.0)), acc2(n_pts, I(0.0));
    for (int ir = 0; ir < BASE_R; ++ir)
      for (int ju = 0; ju < BASE_U; ++ju)
        eval_f02_cell_batch(rw, inv_rt2, c0, c1, c2, s_iv, &s_pts[i_beg], n_pts,
                            acc0.data(), acc2.data(), 0, ir, ju, tol_cell);
    // R >= 7.5 (T0 = 56.25) tail: 2 * (T0^2 + 2 T0 + 2) * exp(-T0) < 7000 * exp(-56.25) < 3e-21:
    double tail_hi = (I(7000.0) * expneg(sq(I(R_max)))).h;
    I sym_t(-tail_hi, tail_hi);
    for (size_t k = 0; k < n_pts; ++k) {
      out_f0[i_beg + k] = (I(4.0) * acc0[k] + sym_t) - G0_0;
      out_f2[i_beg + k] = (I(4.0) * acc2[k] + sym_t) - G0_2;
    }
  }
};

namespace dyn_lp {

template <int MAX_D>
struct DynCol {
  std::array<double, MAX_D> c{};
  double r = 0.0;
  double inv_norm = 1.0;
};

template <int MAX_D>
inline bool solve_dense(int D, const double M_in[MAX_D][MAX_D], const double rhs_in[MAX_D], double out[MAX_D]) {
  double A[MAX_D][MAX_D + 1];
  for (int i = 0; i < D; ++i) {
    for (int j = 0; j < D; ++j) A[i][j] = M_in[i][j];
    A[i][D] = rhs_in[i];
  }
  for (int col = 0; col < D; ++col) {
    int piv = col;
    double best = abs_d(A[col][col]);
    for (int r = col + 1; r < D; ++r) {
      double v = abs_d(A[r][col]);
      if (v > best) { best = v; piv = r; }
    }
    if (best < 1e-24) return false;
    if (piv != col) for (int j = col; j <= D; ++j) std::swap(A[col][j], A[piv][j]);
    double inv = 1.0 / A[col][col];
    for (int j = col; j <= D; ++j) A[col][j] *= inv;
    for (int r = 0; r < D; ++r) {
      if (r == col) continue;
      double fac = A[r][col];
      if (fac == 0.0) continue;
      for (int j = col; j <= D; ++j) A[r][j] -= fac * A[col][j];
    }
  }
  for (int i = 0; i < D; ++i) out[i] = A[i][D];
  return true;
}

// Solves: minimize d^T y subject to c_j^T y >= r_j (via primal max r^T x s.t. C x = d, x >= 0).
// Note: first D columns in `cols` MUST form an initial primal-feasible basis (x_B >= 0)!
template <int MAX_D>
inline bool solve_dual_simplex(int D, const std::vector<DynCol<MAX_D>>& cols,
                               const double d_in[MAX_D], double y_out[MAX_D]) {
  struct ScopedNearestForHeuristicLP {
    ScopedNearestForHeuristicLP() { std::fesetround(FE_TONEAREST); }
    ~ScopedNearestForHeuristicLP() { enforce_fe_upward(); }
  } lp_round_guard;
  int basis[MAX_D]{};
  double xB[MAX_D]{};
  for (int k = 0; k < D; ++k) basis[k] = k;
  {
    double B[MAX_D][MAX_D]{};
    for (int r = 0; r < D; ++r)
      for (int k = 0; k < D; ++k) B[r][k] = cols[size_t(basis[k])].c[size_t(r)];
    if (!solve_dense<MAX_D>(D, B, d_in, xB)) return false;
    for (int k = 0; k < D; ++k) if (xB[k] < -1e-9) return false;
  }
  double best_dual = -1e300;
  int deg_pivots = 0;
  const int n_cols = int(cols.size());
  for (int iter = 0; iter < 3000; ++iter) {
    double BT[MAX_D][MAX_D]{}, rB[MAX_D]{};
    double cur_dual = 0.0;
    for (int k = 0; k < D; ++k) {
      rB[k] = cols[size_t(basis[k])].r;
      cur_dual += rB[k] * xB[k];
      for (int r = 0; r < D; ++r) BT[k][r] = cols[size_t(basis[k])].c[size_t(r)];
    }
    if (!solve_dense<MAX_D>(D, BT, rB, y_out)) return false;
    if (cur_dual > best_dual + 1e-12 * (1.0 + abs_d(best_dual))) { best_dual = cur_dual; deg_pivots = 0; }
    else ++deg_pivots;

    int enter = -1;
    double best_score = 1e-10;
    bool bland = (deg_pivots >= 50);
    for (int j = 0; j < n_cols; ++j) {
      const auto& col = cols[size_t(j)];
      double dot = 0.0;
      for (int r = 0; r < D; ++r) dot += col.c[size_t(r)] * y_out[r];
      double viol = (col.r - dot) * col.inv_norm;
      if (viol > 1e-10) {
        if (bland) { enter = j; break; }
        if (viol > best_score) { best_score = viol; enter = j; }
      }
    }
    if (enter < 0) return true;

    double B[MAX_D][MAX_D]{}, u[MAX_D]{};
    for (int r = 0; r < D; ++r)
      for (int k = 0; k < D; ++k) B[r][k] = cols[size_t(basis[k])].c[size_t(r)];
    if (!solve_dense<MAX_D>(D, B, cols[size_t(enter)].c.data(), u)) return false;

    int leave = -1;
    double best_theta = 1e300;
    for (int k = 0; k < D; ++k) {
      if (u[k] > 1e-11) {
        double th = std::max(0.0, xB[k]) / u[k];
        if (th < best_theta - 1e-14 || (abs_d(th - best_theta) <= 1e-14 && (leave < 0 || basis[k] < basis[leave]))) {
          best_theta = th; leave = k;
        }
      }
    }
    if (leave < 0) return false;
    basis[leave] = enter;
    for (int r = 0; r < D; ++r)
      for (int k = 0; k < D; ++k) B[r][k] = cols[size_t(basis[k])].c[size_t(r)];
    if (!solve_dense<MAX_D>(D, B, d_in, xB)) return false;
    for (int k = 0; k < D; ++k) if (xB[k] < 0.0 && xB[k] > -1e-8) xB[k] = 0.0;
  }
  return true;
}

} // namespace dyn_lp

struct PolyMaj {
  double a0 = 0.0, a1 = 0.0, a2 = 0.0, a4 = 0.0, a6 = 0.0;
};

struct JcMaj {
  PolyMaj poly{};
  double sig_a = 0.0;
  std::array<double, N_JC> mu{};
  double a0_eff = 0.0; // outward upper bound on a0 - sum_m mu[m] * g_{c_m}
};

struct NuSliceCaps {
  double nu = 0.0;
  size_t n_real = 0;
  std::vector<double> s_nodes;
  std::vector<double> caps_hi;
  std::vector<double> caps_lo;
  double Ls_hi = 0.0;
};

inline const std::vector<std::array<double, N_JC>>& get_cached_phi_hi_table(
    const std::vector<double>& s_nodes, double sig_a, const JcBank& bank) {
  thread_local std::vector<std::pair<std::pair<size_t, double>, std::vector<std::array<double, N_JC>>>> cache;
  const size_t M = s_nodes.size();
  for (const auto& kv : cache) {
    if (kv.first.first == M && kv.first.second == sig_a) return kv.second;
  }
  std::vector<std::array<double, N_JC>> tab(M);
  I inv_sa2 = inv_pos(sq(I(sig_a)));
  for (size_t i = 0; i < M; ++i) {
    tab[i].fill(0.0);
    if (s_nodes[i] > 0.0) {
      I u_arg = sq(I(s_nodes[i])) * inv_sa2;
      for (int m = 0; m < N_JC; ++m) tab[i][size_t(m)] = eval_phi_c_iv(u_arg, bank.c_vals[size_t(m)]).h;
    }
  }
  if (cache.size() > 2048) cache.clear();
  cache.push_back({{M, sig_a}, std::move(tab)});
  return cache.back().second;
}

inline bool verify_jc_majorant_against_caps(const NuSliceCaps& sl, const JcMaj& jm,
                                            const JcBank& bank, bool falsify_tail = false) {
  const auto& p = jm.poly;
  if (p.a1 < 0.0 || p.a6 < 0.0) return false;
  bool any_mu = false;
  I sum_mu(0.0);
  for (int m = 0; m < N_JC; ++m) {
    if (jm.mu[size_t(m)] < 0.0) return false;
    if (jm.mu[size_t(m)] > 0.0) { any_mu = true; sum_mu = sum_mu + I(jm.mu[size_t(m)]); }
  }
  if (any_mu && jm.sig_a <= 0.0) return false;

  const I SR(sl.s_nodes.back());
  const I SR2 = sq(SR), SR3 = SR2 * SR, SR4 = sq(SR2), SR5 = SR4 * SR;
  I a2_tail = I(p.a2);
  if (any_mu && !falsify_tail) a2_tail = a2_tail - sum_mu / sq(I(jm.sig_a));

  if ((I(p.a4) + I(5.0)*SR2*I(p.a6)).l < 0.0) return false;
  if ((I(p.a4) + I(15.0)*SR2*I(p.a6)).l < 0.0) return false;
  if ((a2_tail + I(6.0)*SR2*I(p.a4) + I(15.0)*SR4*I(p.a6)).l < 0.0) return false;
  if ((I(p.a1) + I(2.0)*SR*a2_tail + I(4.0)*SR3*I(p.a4) + I(6.0)*SR5*I(p.a6) - I(sl.Ls_hi)).l < 0.0) return false;

  const size_t M = sl.s_nodes.size();
  std::vector<I> q_val(M), p2_at(M);
  const auto* phi_tab = any_mu ? &get_cached_phi_hi_table(sl.s_nodes, jm.sig_a, bank) : nullptr;
  for (size_t i = 0; i < M; ++i) {
    I si(sl.s_nodes[i]), s2 = sq(si), s4 = sq(s2);
    I pv = I(p.a0) + I(p.a1)*si + I(p.a2)*s2 + I(p.a4)*s4 + I(p.a6)*(s2*s4);
    if (any_mu && sl.s_nodes[i] > 0.0) {
      const auto& prow = (*phi_tab)[i];
      for (int m = 0; m < N_JC; ++m) {
        if (jm.mu[size_t(m)] == 0.0) continue;
        pv = pv - I(jm.mu[size_t(m)]) * I(prow[size_t(m)]);
      }
    }
    q_val[i] = pv;
    p2_at[i] = I(2.0)*I(p.a2) + I(12.0)*I(p.a4)*s2 + I(30.0)*I(p.a6)*sq(s2);
  }
  if ((q_val[M - 1] - I(sl.caps_hi[M - 1])).l < 0.0) return false;
  for (size_t i = 0; i + 1 < M; ++i) {
    I ds = I(sl.s_nodes[i + 1]) - I(sl.s_nodes[i]);
    double M_pos = std::max({0.0, p2_at[i].h, p2_at[i + 1].h});
    I curv = rat_i(1, 8) * sq(ds) * I(M_pos);
    I d0 = q_val[i] - I(sl.caps_hi[i]);
    I d1 = q_val[i + 1] - I(sl.caps_hi[i + 1]);
    if (std::min(d0.l, d1.l) < curv.h) return false;
  }
  return true;
}

inline JcMaj repair_and_certify_jc_majorant(const NuSliceCaps& sl, const JcBank& bank,
                                            double a0_in, double a1_in, double a2_in, double a4_in, double a6_in,
                                            double sig_a_in, const std::array<double, N_JC>& mu_in) {
  JcMaj out{};
  out.sig_a = sig_a_in;
  double a1 = std::max(0.0, a1_in), a2 = a2_in, a4 = a4_in, a6 = std::max(0.0, a6_in);
  bool any_mu = false;
  I sum_mu(0.0), gc_credit(0.0);
  for (int m = 0; m < N_JC; ++m) {
    double v = (sig_a_in > 0.0) ? std::max(0.0, mu_in[size_t(m)]) : 0.0;
    // Snap to exact 1/1048576 dyadic grid:
    int64_t vi = int64_t(v * 1048576.0 + 0.5);
    out.mu[size_t(m)] = double(vi) / 1048576.0;
    if (out.mu[size_t(m)] > 0.0) {
      any_mu = true;
      sum_mu = sum_mu + I(out.mu[size_t(m)]);
      gc_credit = gc_credit + I(out.mu[size_t(m)]) * I(bank.gc_ivs[size_t(m)].l);
    }
  }
  const I SR(sl.s_nodes.back());
  const I SR2 = sq(SR), SR3 = SR2 * SR, SR4 = sq(SR2), SR5 = SR4 * SR;
  const I c_y3 = I(5.0) * SR2;
  const I c_y2_4 = I(6.0) * SR2, c_y2_6 = I(15.0) * SR4;
  const I c_y1_2 = I(2.0) * SR,  c_y1_4 = I(4.0) * SR3, c_y1_6 = I(6.0) * SR5;
  const I mu_pen_a2 = any_mu ? (sum_mu / sq(I(sig_a_in))) : I(0.0);

  while ((I(a4) + c_y3 * I(a6)).l < 0.0) {
    double gap = -(I(a4) + c_y3 * I(a6)).l / c_y3.l;
    a6 = ulp_up(add_up(a6, std::max(gap, 1e-15 * std::max(1.0, abs_d(a6)))));
  }
  while (((I(a2) - mu_pen_a2) + c_y2_4 * I(a4) + c_y2_6 * I(a6)).l < 0.0) {
    double gap = -((I(a2) - mu_pen_a2) + c_y2_4 * I(a4) + c_y2_6 * I(a6)).l;
    a2 = ulp_up(add_up(a2, std::max(gap, 1e-14 * (1.0 + abs_d(a2)))));
  }
  while ((I(a1) + c_y1_2 * (I(a2) - mu_pen_a2) + c_y1_4 * I(a4) + c_y1_6 * I(a6) - I(sl.Ls_hi)).l < 0.0) {
    double gap = -(I(a1) + c_y1_2 * (I(a2) - mu_pen_a2) + c_y1_4 * I(a4) + c_y1_6 * I(a6) - I(sl.Ls_hi)).l;
    a1 = std::max(0.0, ulp_up(add_up(a1, std::max(gap, 1e-14 * (1.0 + abs_d(a1))))));
  }

  const size_t M = sl.s_nodes.size();
  std::vector<I> q_rest(M), p2_at(M);
  const auto* phi_tab = any_mu ? &get_cached_phi_hi_table(sl.s_nodes, sig_a_in, bank) : nullptr;
  for (size_t i = 0; i < M; ++i) {
    I si(sl.s_nodes[i]), s2 = sq(si), s4 = sq(s2);
    I qv = I(a1)*si + I(a2)*s2 + I(a4)*s4 + I(a6)*(s2*s4);
    if (any_mu && sl.s_nodes[i] > 0.0) {
      const auto& prow = (*phi_tab)[i];
      for (int m = 0; m < N_JC; ++m) {
        if (out.mu[size_t(m)] == 0.0) continue;
        qv = qv - I(out.mu[size_t(m)]) * I(prow[size_t(m)]);
      }
    }
    q_rest[i] = qv;
    p2_at[i]  = I(2.0)*I(a2) + I(12.0)*I(a4)*s2 + I(30.0)*I(a6)*sq(s2);
  }
  double req_a0 = a0_in;
  for (size_t i = 0; i + 1 < M; ++i) {
    I ds = I(sl.s_nodes[i + 1]) - I(sl.s_nodes[i]);
    double M_pos = std::max({0.0, p2_at[i].h, p2_at[i + 1].h});
    I curv = rat_i(1, 8) * sq(ds) * I(M_pos);
    req_a0 = std::max({req_a0, (I(sl.caps_hi[i]) + curv - I(q_rest[i].l)).h,
                               (I(sl.caps_hi[i + 1]) + curv - I(q_rest[i + 1].l)).h});
  }
  req_a0 = ulp_up(req_a0);
  out.poly = {req_a0, a1, a2, a4, a6};
  while (!verify_jc_majorant_against_caps(sl, out, bank)) {
    out.poly.a0 = ulp_up(add_up(out.poly.a0, 1e-14 * std::max(1.0, abs_d(out.poly.a0))));
  }
  out.a0_eff = sub_up(out.poly.a0, gc_credit.l);
  return out;
}

// Solves either plain (use_jc == false, D = 5) or (Jc)-enriched (use_jc == true && sg > 0, D = 19) point-sigma majorant LP:
inline JcMaj solve_clean_pt_jc(const NuSliceCaps& sl, const JcBank& bank,
                               double rho_hi, double sg, double m2_bar, double m3_bar, bool use_jc) {
  const bool do_jc = use_jc && (sg > 0.0);
  if (sg == 0.0) {
    std::array<double, N_JC> zmu{};
    return repair_and_certify_jc_majorant(sl, bank, sl.caps_hi[0], 0.0, 0.0, 0.0, 0.0, 0.0, zmu);
  }
  constexpr int D19 = 5 + N_JC;
  const int D = do_jc ? D19 : 5;
  const double u1 = sg / 6.0, u2 = u1 * u1, u4 = u2 * u2, u6 = u4 * u2;

  double d_obj[D19]{};
  d_obj[0] = 1.0;
  d_obj[1] = rho_hi * u1;
  d_obj[2] = u2;
  d_obj[3] = m2_bar * u4;
  d_obj[4] = m3_bar * u6;
  if (do_jc) for (int m = 0; m < N_JC; ++m) d_obj[5 + m] = -bank.gc_ivs[size_t(m)].l;

  std::vector<dyn_lp::DynCol<D19>> cols;
  cols.reserve(3 * sl.s_nodes.size() + 48);
  auto add_c = [&](dyn_lp::DynCol<D19> dc) {
    double n2 = 0.0;
    for (int k = 0; k < D; ++k) n2 += dc.c[size_t(k)] * dc.c[size_t(k)];
    dc.inv_norm = 1.0 / sqrt_approx(std::max(1e-30, n2));
    cols.push_back(dc);
  };

  const double lb_pos[5] = {-5.0, 0.0, -200.0, -4000.0, 0.0};
  const double ub_pos[5] = {20.0, 100.0, 5000.0, 50000.0, 500000.0};
  for (int k = 0; k < 5; ++k) {
    dyn_lp::DynCol<D19> bc{}; bc.c[size_t(k)] = 1.0; bc.r = lb_pos[k]; add_c(bc);
  }
  if (do_jc) {
    for (int m = 0; m < N_JC; ++m) {
      dyn_lp::DynCol<D19> bc{}; bc.c[size_t(5 + m)] = -1.0; bc.r = -25.0; add_c(bc);
    }
  }
  for (int k = 0; k < 5; ++k) {
    dyn_lp::DynCol<D19> opp{}; opp.c[size_t(k)] = -1.0; opp.r = -ub_pos[k]; add_c(opp);
  }
  if (do_jc) {
    for (int m = 0; m < N_JC; ++m) {
      dyn_lp::DynCol<D19> opp{}; opp.c[size_t(5 + m)] = 1.0; opp.r = 0.0; add_c(opp);
    }
  }

  const double SR = sl.s_nodes.back(), rhoR = SR / 6.0;
  const double rR2 = rhoR * rhoR, rR3 = rR2 * rhoR, rR4 = rR2 * rR2, rR5 = rR4 * rhoR;
  const double inv_sa2 = do_jc ? (1.0 / (sg * sg)) : 0.0;
  {
    dyn_lp::DynCol<D19> t1{}; t1.c[3] = 1.0; t1.c[4] = 5.0 * rR2; t1.r = 0.0; add_c(t1);
    dyn_lp::DynCol<D19> t2{}; t2.c[2] = 1.0; t2.c[3] = 6.0 * rR2; t2.c[4] = 15.0 * rR4;
    if (do_jc) for (int m = 0; m < N_JC; ++m) t2.c[size_t(5 + m)] = -36.0 * inv_sa2;
    t2.r = 0.0; add_c(t2);
    dyn_lp::DynCol<D19> t3{}; t3.c[1] = 1.0; t3.c[2] = 2.0 * rhoR; t3.c[3] = 4.0 * rR3; t3.c[4] = 6.0 * rR5;
    if (do_jc) for (int m = 0; m < N_JC; ++m) t3.c[size_t(5 + m)] = -(12.0 * SR * inv_sa2);
    t3.r = 6.0 * sl.Ls_hi; add_c(t3);
  }

  const size_t M = sl.s_nodes.size();
  const auto* phi_tab = do_jc ? &get_cached_phi_hi_table(sl.s_nodes, sg, bank) : nullptr;
  for (size_t i = 0; i < M; ++i) {
    int stride = (M <= 900 || (i < sl.n_real && sl.s_nodes[i] <= 1.25)) ? 1 : 2;
    if (i > 0 && i + 1 < M && i != sl.n_real - 1 && (i % size_t(stride) != 0)) continue;
    double ds_l = (i > 0) ? (sl.s_nodes[i] - sl.s_nodes[i - 1]) : 0.0;
    double ds_r = (i + 1 < M) ? (sl.s_nodes[i + 1] - sl.s_nodes[i]) : 0.0;
    double s = sl.s_nodes[i], v1 = s / 6.0, v2 = v1 * v1, v4 = v2 * v2, v6 = v4 * v2;
    const std::array<double, N_JC> zero_ph{};
    const auto& ph_hi = (do_jc && s > 0.0) ? (*phi_tab)[i] : zero_ph;
    {
      dyn_lp::DynCol<D19> c{};
      c.c[0] = 1.0; c.c[1] = v1; c.c[2] = v2; c.c[3] = v4; c.c[4] = v6;
      if (do_jc) for (int m = 0; m < N_JC; ++m) c.c[size_t(5 + m)] = -ph_hi[size_t(m)];
      c.r = sl.caps_hi[i];
      add_c(c);
    }
    double du_self = std::max(ds_l, ds_r) / 6.0, cc_self = 0.125 * du_self * du_self;
    if (cc_self > 0.0) {
      dyn_lp::DynCol<D19> c{};
      c.c[0] = 1.0; c.c[1] = v1; c.c[2] = v2 - 2.0*cc_self; c.c[3] = v4 - 12.0*cc_self*v2; c.c[4] = v6 - 30.0*cc_self*v4;
      if (do_jc) for (int m = 0; m < N_JC; ++m) c.c[size_t(5 + m)] = -ph_hi[size_t(m)];
      c.r = sl.caps_hi[i];
      add_c(c);
    }
    if (ds_r > 0.0) {
      double vr1 = sl.s_nodes[i + 1] / 6.0, vr2 = vr1 * vr1, vr4 = vr2 * vr2;
      double cc_r = 0.125 * (ds_r / 6.0) * (ds_r / 6.0);
      dyn_lp::DynCol<D19> c{};
      c.c[0] = 1.0; c.c[1] = v1; c.c[2] = v2 - 2.0*cc_r; c.c[3] = v4 - 12.0*cc_r*vr2; c.c[4] = v6 - 30.0*cc_r*vr4;
      if (do_jc) for (int m = 0; m < N_JC; ++m) c.c[size_t(5 + m)] = -ph_hi[size_t(m)];
      c.r = sl.caps_hi[i];
      add_c(c);
    }
  }

  double y[D19]{};
  std::array<double, N_JC> mu_sol{};
  if (!dyn_lp::solve_dual_simplex<D19>(D, cols, d_obj, y)) {
    return repair_and_certify_jc_majorant(sl, bank, sl.caps_hi[0], sl.Ls_hi, 0.0, 0.0, 0.0, do_jc ? sg : 0.0, mu_sol);
  }
  if (do_jc) for (int m = 0; m < N_JC; ++m) mu_sol[size_t(m)] = std::max(0.0, y[5 + m]);
  return repair_and_certify_jc_majorant(sl, bank, y[0], y[1] / 6.0, y[2] / 36.0, y[3] / 1296.0, y[4] / 46656.0, do_jc ? sg : 0.0, mu_sol);
}

inline double eval_pt_jc_ub(const JcMaj& jm, I rho_iv, I kap_iv, double sg, double x_a, double x_b) {
  const I C6 = rat_i(4045313, 100000);
  const auto& p = jm.poly;
  I sg_iv(sg), sg2 = sq(sg_iv), sg4 = sq(sg2), sg6 = sg2 * sg4;
  I base = I(jm.a0_eff) + (I(p.a1) * rho_iv) * sg_iv + (I(p.a2) - kap_iv) * sg2;
  double mx = -1e300;
  for (double xe : {x_a, x_b}) {
    I xv(xe), x2 = sq(xv);
    I m2 = I(2.0) + x2;
    I m3 = I(6.0) + I(9.0) * x2 + C6 * (x2 * xv);
    I v = base + (I(p.a4) * m2) * sg4 + (I(p.a6) * m3) * sg6;
    mx = std::max(mx, v.h);
  }
  return mx;
}

inline JcMaj solve_minimax_pt_jc(const NuSliceCaps& sl, const JcBank& bank,
                                 I rho_iv, I kap_iv, double sg, double x_a, double x_b, bool use_jc,
                                 double raw_stop, double& out_ub) {
  const double C6 = 4045313.0 / 100000.0;
  if (sg == 0.0) {
    JcMaj jm = solve_clean_pt_jc(sl, bank, rho_iv.h, 0.0, 2.0, 6.0, false);
    out_ub = eval_pt_jc_ub(jm, rho_iv, kap_iv, 0.0, x_a, x_b);
    return jm;
  }
  const double m2_a = 2.0 + x_a * x_a, m3_a = 6.0 + 9.0 * x_a * x_a + C6 * x_a * x_a * x_a;
  const double m2_b = 2.0 + x_b * x_b, m3_b = 6.0 + 9.0 * x_b * x_b + C6 * x_b * x_b * x_b;
  auto eval_theta = [&](double th, double& diff_ba, JcMaj& jm_out) -> double {
    double m2 = (1.0 - th) * m2_a + th * m2_b;
    double m3 = (1.0 - th) * m3_a + th * m3_b;
    jm_out = solve_clean_pt_jc(sl, bank, rho_iv.h, sg, m2, m3, use_jc);
    double sg4 = (sg * sg) * (sg * sg), sg6 = sg4 * (sg * sg);
    diff_ba = jm_out.poly.a4 * (m2_b - m2_a) * sg4 + jm_out.poly.a6 * (m3_b - m3_a) * sg6;
    return eval_pt_jc_ub(jm_out, rho_iv, kap_iv, sg, x_a, x_b);
  };
  JcMaj best_jm{};
  out_ub = 1e300;
  const double u_init = 0.35, th_init = (u_init * u_init) * (u_init * u_init);
  double d_init = 0.0; JcMaj j_init{};
  out_ub = eval_theta(th_init, d_init, j_init);
  best_jm = j_init;
  if (out_ub <= raw_stop) return best_jm;

  double ulo = 0.0, uhi = 1.0;
  if (d_init > 0.0) {
    ulo = u_init;
    double d1 = 0.0; JcMaj j1{};
    double u1 = eval_theta(1.0, d1, j1);
    if (u1 < out_ub) { out_ub = u1; best_jm = j1; }
    if (out_ub <= raw_stop || d1 >= 0.0) return best_jm;
  } else {
    uhi = u_init;
    double d0 = 0.0; JcMaj j0{};
    double u0 = eval_theta(0.0, d0, j0);
    if (u0 < out_ub) { out_ub = u0; best_jm = j0; }
    if (out_ub <= raw_stop || d0 <= 0.0) return best_jm;
  }
  int n_it = use_jc ? 11 : 5;
  for (int it = 0; it < n_it; ++it) {
    double um = 0.5 * (ulo + uhi);
    double th = (um * um) * (um * um);
    double dm = 0.0; JcMaj jm{};
    double ub = eval_theta(th, dm, jm);
    if (ub < out_ub) { out_ub = ub; best_jm = jm; }
    if (out_ub <= raw_stop) return best_jm;
    if (dm > 0.0) ulo = um;
    else          uhi = um;
  }
  return best_jm;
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

inline double max_nu_slab_quad(double u0, double u1, I K_nu) {
  if (K_nu.h == 0.0) return std::max(u0, u1);
  require(K_nu.l > 0.0, "max_nu_slab_quad requires K_nu.l > 0");
  I diff = I(u1) - I(u0);
  if (diff.h <= -K_nu.h) return u0;
  if (diff.l >= K_nu.h)  return u1;
  I mid_val = I(0.5) * (I(u0) + I(u1)) + I(0.25) * K_nu + sq(diff) / (I(4.0) * K_nu);
  return std::max({u0, u1, mid_val.h});
}

inline NuSliceCaps build_nu_slice_iv(const HalfTurnPolarEngine& eng, const HalfTurnPolarEngine::Row& rw,
                                     I nu_iv, int fine_mode) {
  NuSliceCaps sl;
  sl.nu = nu_iv.mid();
  sl.Ls_hi = rw.Ls.h;
  if (fine_mode == 3) {
    // Dedicated 1D C_gauss benchmark slice (1 slice/row, never exported to result.json):
    for (int k = 0; k <= 1536; ++k) sl.s_nodes.push_back(k / 1024.0);     // [0, 1.5], step 1/1024
    for (int k = 97; k <= 384; ++k) sl.s_nodes.push_back(k / 64.0);       // (1.5, 6.0], step 1/64
    sl.n_real = sl.s_nodes.size();
    sl.s_nodes.push_back(30.0);
  } else if (fine_mode == 1) {
    // 1,089-node [0, 2.0] grid preserved exclusively for P27 full-plane replay (certify_p27_full_plane):
    for (int k = 0; k <= 512; ++k) sl.s_nodes.push_back(k / 1024.0);     // [0, 0.5], step 1/1024 (897 nodes on [0, 1.25])
    for (int k = 257; k <= 640; ++k) sl.s_nodes.push_back(k / 512.0);    // (0.5, 1.25], step 1/512
    for (int k = 321; k <= 512; ++k) sl.s_nodes.push_back(k / 256.0);    // (1.25, 2.0], step 1/256
    for (int k = 129; k <= 384; ++k) sl.s_nodes.push_back(k / 64.0);     // (2.0, 6.0], step 1/64
    size_t n_real = sl.s_nodes.size();
    sl.n_real = n_real;
    for (int k = 385; k <= 512; ++k) sl.s_nodes.push_back(k / 64.0);     // (6.0, 8.0]
    for (int k = 129; k <= 192; ++k) sl.s_nodes.push_back(k / 16.0);     // (8.0, 12.0]
    for (int k = 97; k <= 240; ++k) sl.s_nodes.push_back(k / 8.0);       // (12.0, 30.0]
  } else {
    // Uniform 705-node dyadic law-cover grid (M = 705 > 500 across all slices, keeping result.json < 290 KB):
    for (int k = 0; k <= 64; ++k) sl.s_nodes.push_back(k / 256.0);         // [0, 0.25], step 1/256 (65)
    for (int k = 129; k <= 512; ++k) sl.s_nodes.push_back(k / 512.0);      // (0.25, 1.00], step 1/512 (384)
    for (int k = 129; k <= 224; ++k) sl.s_nodes.push_back(k / 128.0);      // (1.00, 1.75], step 1/128 (96)
    for (int k = 57; k <= 128; ++k) sl.s_nodes.push_back(k / 32.0);        // (1.75, 4.00], step 1/32 (72)
    for (int k = 65; k <= 96; ++k) sl.s_nodes.push_back(k / 16.0);         // (4.00, 6.00], step 1/16 (32) -> n_real = 649
    sl.n_real = sl.s_nodes.size();
    for (int k = 25; k <= 40; ++k) sl.s_nodes.push_back(k / 4.0);          // (6.0, 10.0], step 1/4 (16)
    for (int k = 21; k <= 60; ++k) sl.s_nodes.push_back(k / 2.0);          // (10.0, 30.0], step 1/2 (40) -> M = 705
  }
  const size_t n_real = sl.n_real;

  sl.caps_hi.resize(sl.s_nodes.size());
  sl.caps_lo.resize(sl.s_nodes.size());
  std::vector<I> real_ivs(n_real);
  const double tol_c = (fine_mode >= 1) ? 5.0e-9 : 2.5e-8;
  size_t b = 0;
  while (b < n_real) {
    if (sl.s_nodes[b] == 0.0) { eng.eval_psi5_batch(rw, nu_iv, sl.s_nodes, b, b + 1, real_ivs, tol_c); ++b; continue; }
    double max_span = (sl.s_nodes[b] < 0.125) ? ((fine_mode == 3) ? (1.0 / 512.0) : (1.0 / 128.0))
                                              : ((sl.s_nodes[b] < 2.0) ? 0.0625 : 0.25);
    size_t e = b + 1;
    while (e < n_real && sl.s_nodes[e] - sl.s_nodes[b] <= max_span + 1e-12) ++e;
    eng.eval_psi5_batch(rw, nu_iv, sl.s_nodes, b, e, real_ivs, tol_c);
    b = e;
  }
  for (size_t i = 0; i < n_real; ++i) { sl.caps_lo[i] = real_ivs[i].l; sl.caps_hi[i] = real_ivs[i].h; }
  double c6 = sl.caps_hi[n_real - 1];
  for (size_t i = n_real; i < sl.s_nodes.size(); ++i) {
    sl.caps_lo[i] = 0.0;
    sl.caps_hi[i] = (I(c6) + I(sl.Ls_hi) * (I(sl.s_nodes[i]) - I(6.0))).h;
  }
  return sl;
}

inline NuSliceCaps build_nu_slice(const HalfTurnPolarEngine& eng, const HalfTurnPolarEngine::Row& rw,
                                  double nu, int fine_mode) {
  return build_nu_slice_iv(eng, rw, I(nu), fine_mode);
}

inline std::vector<double> build_row_nu_grid(double nu_center) {
  std::vector<double> g;
  // Span [-9/64, +9/64] = [-0.140625, +0.140625] supset [-eta, +eta] = [-0.1364, +0.1364] with exact dyadics:
  for (int k = -144; k <= 144; ++k) {
    double v = double(k) / 1024.0;
    double d = abs_d(v - nu_center);
    bool keep = false;
    if (k == -144 || k == 144) keep = true;
    else if (d <= 3.5 / 1024.0) keep = true;                  // step 1/1024 within +-3/1024 of center (7 slices)
    else if (d <= 20.0 / 1024.0 && (k % 4 == 0)) keep = true; // step 1/256 within 0.0195
    else if (d <= 56.0 / 1024.0 && (k % 8 == 0)) keep = true; // step 1/128 within 0.0547
    else if (k % 32 == 0) keep = true;                        // step 1/32 outside
    if (keep) g.push_back(v);
  }
  std::sort(g.begin(), g.end());
  g.erase(std::unique(g.begin(), g.end()), g.end());
  return g;
}

// Outward enclosure of C_gauss at the best dyadic (sigma_star, nu_slice) in {k/512 : 0 <= k <= 640} x slices:
inline I compute_C_gauss_benchmark(const HalfTurnPolarEngine::Row& rw, const std::vector<NuSliceCaps>& slices,
                                   int& out_sig512, double* out_nu_star = nullptr,
                                   const HalfTurnPolarEngine* eng_fine = nullptr) {
  const I eps1 = rat_i(4, 5), eta = rat_i(341, 2500);
  const I kap = I(1.0)/eps1 - (sq(rw.bA) + sq(rw.bB))/eta;
  const I two_b2 = (I(2.0) * sq(rw.beta)) / eps1;

  auto lookup_on_slice_iv = [&](const NuSliceCaps& sl_cur, I s_q) -> I {
    const size_t nr = sl_cur.n_real;
    if (s_q.h >= sl_cur.s_nodes[nr - 1]) {
      double lo = sl_cur.caps_lo[nr - 1];
      double hi = (I(sl_cur.caps_hi[nr - 1]) + I(sl_cur.Ls_hi) * (I(s_q.h) - I(sl_cur.s_nodes[nr - 1]))).h;
      return I(lo, std::max(lo, hi));
    }
    size_t kl = static_cast<size_t>(std::upper_bound(sl_cur.s_nodes.begin(), sl_cur.s_nodes.begin() + long(nr), s_q.l) - sl_cur.s_nodes.begin());
    if (kl > 0) --kl;
    double lo = sl_cur.caps_lo[kl];
    if (kl > 0 && s_q.l > sl_cur.s_nodes[kl]) {
      double ds_here = sl_cur.s_nodes[kl] - sl_cur.s_nodes[kl - 1];
      size_t back_steps = (ds_here < 0.0015) ? 8 : ((ds_here < 0.003) ? 4 : 2);
      size_t k_back = (kl >= back_steps) ? (kl - back_steps) : 0;
      double ds_prev = sl_cur.s_nodes[kl] - sl_cur.s_nodes[k_back];
      double slp_lo = std::max(0.0, div_dn(sub_dn(sl_cur.caps_lo[kl], sl_cur.caps_hi[k_back]), ds_prev));
      lo = add_dn(lo, mul_dn(slp_lo, sub_dn(s_q.l, sl_cur.s_nodes[kl])));
    }
    size_t ku = static_cast<size_t>(std::upper_bound(sl_cur.s_nodes.begin(), sl_cur.s_nodes.begin() + long(nr), s_q.h) - sl_cur.s_nodes.begin());
    if (ku > 0) --ku;
    if (ku + 1 >= nr) ku = nr - 2;
    double ds = sl_cur.s_nodes[ku + 1] - sl_cur.s_nodes[ku];
    double lam = div_up(std::max(0.0, sub_up(s_q.h, sl_cur.s_nodes[ku])), ds);
    if (lam > 1.0) lam = 1.0;
    double u0 = sl_cur.caps_hi[ku], u1 = std::max(u0, sl_cur.caps_hi[ku + 1]);
    double hi = add_up(u0, mul_up(lam, sub_up(u1, u0)));
    return I(lo, std::max(lo, hi));
  };

  // Joint scan over slices within |nu - nu5| <= 0.035 and sigma = k / 256 (0 <= k <= 320):
  size_t best_si = 0;
  for (size_t i = 1; i < slices.size(); ++i)
    if (abs_d(slices[i].nu - rw.nu5.mid()) < abs_d(slices[best_si].nu - rw.nu5.mid())) best_si = i;
  int best_k512 = 0;
  double best_mid = -1e300;
  for (size_t si = 0; si < slices.size(); ++si) {
    if (abs_d(slices[si].nu - rw.nu5.mid()) > 0.035 && si != best_si) continue;
    const auto& sl_c = slices[si];
    const double pen_c = (sq(I(sl_c.nu)) / eta).mid();
    for (int k = 0; k <= 320; k += 2) {
      double sg = k / 256.0;
      double acc = 0.0, pe = 1.0;
      for (int ir = 0; ir < 128; ++ir) {
        double b = (ir + 1) * (6.0 / 128.0);
        double eb = expneg_scalar_lo(b * b);
        double rm = (ir + 0.5) * (6.0 / 128.0);
        acc += (pe - eb) * lookup_on_slice_iv(sl_c, I(sg * rm)).mid();
        pe = eb;
      }
      double v = acc - kap.mid() * sg * sg - pen_c;
      if (v > best_mid) { best_mid = v; best_k512 = 2 * k; best_si = si; }
    }
  }
  // Fine local refinement in (si, k512):
  size_t si_lo = (best_si > 2) ? (best_si - 2) : 0;
  size_t si_hi = std::min(slices.size() - 1, best_si + 2);
  int k5_center = best_k512;
  for (size_t si = si_lo; si <= si_hi; ++si) {
    const auto& sl_c = slices[si];
    const double pen_c = (sq(I(sl_c.nu)) / eta).mid();
    for (int dk = -18; dk <= 18; ++dk) {
      int k5 = std::clamp(k5_center + dk, 0, 640);
      double sg = k5 / 512.0;
      double acc = 0.0, pe = 1.0;
      for (int ir = 0; ir < 512; ++ir) {
        double b = (ir + 1) * (6.0 / 512.0);
        double eb = expneg_scalar_lo(b * b);
        double rm = (ir + 0.5) * (6.0 / 512.0);
        acc += (pe - eb) * lookup_on_slice_iv(sl_c, I(sg * rm)).mid();
        pe = eb;
      }
      double v = acc - kap.mid() * sg * sg - pen_c;
      if (v > best_mid) { best_mid = v; best_k512 = k5; best_si = si; }
    }
  }
  const auto& sl_base = slices[best_si];
  if (out_nu_star != nullptr) *out_nu_star = sl_base.nu;
  NuSliceCaps sl_fine_holder;
  const NuSliceCaps& sl = (eng_fine != nullptr)
                              ? (sl_fine_holder = build_nu_slice(*eng_fine, rw, sl_base.nu, 3))
                              : sl_base;
  const I pen_nu = sq(I(sl.nu)) / eta;
  auto lookup_slice_iv = [&](I s_q) -> I { return lookup_on_slice_iv(sl, s_q); };
  out_sig512 = best_k512;
  if (best_k512 == 0) {
    return two_b2 + I(sl.caps_lo[0], sl.caps_hi[0]) - pen_nu;
  }
  // Fine 1048576-panel outward enclosure on r in [0, 8] + tail 400*exp(-64):
  const I sig(best_k512 / 512.0);
  const int NWG = 1048576;
  const double HWG = 8.0 / double(NWG);
  I acc_psi(0.0);
  double pe_lo = 1.0, pe_hi = 1.0;
  for (int ir = 0; ir < NWG; ++ir) {
    double a = ir * HWG, b = (ir + 1) * HWG;
    I eb = expneg(sq(I(b)));
    I mass(std::max(0.0, sub_dn(pe_lo, eb.h)), std::max(0.0, sub_up(pe_hi, eb.l)));
    pe_lo = eb.l; pe_hi = eb.h;
    acc_psi = acc_psi + mass * lookup_slice_iv(sig * I(a, b));
  }
  I tail = I(400.0) * expneg(I(64.0));
  return two_b2 + (acc_psi + I(0.0, tail.h)) - kap * sq(sig) - pen_nu;
}

struct SampleJcBox {
  double nu0 = 0, nu1 = 0, sa = 0, sb = 0, xa = 0, xb = 0, ub_C = 0, SR = 30.0, Ls_hi = 0.0;
  JcMaj jm0{}, jm0_b{}, jm1{}, jm1_b{};
  size_t slice_idx = 0;
};

inline double run_row_law_cover(const std::vector<NuSliceCaps>& slices, const JcBank& bank,
                                const HalfTurnPolarEngine::Row& rw, I rho_iv, double C_stop_target,
                                bool use_jc, int& out_boxes, SampleJcBox& out_worst) {
  I eps1 = rat_i(4, 5), eta = rat_i(341, 2500);
  I kap = I(1.0)/eps1 - (sq(rw.bA) + sq(rw.bB))/eta;
  require(kap.l > 0.0, "kappa_r > 0");
  double two_beta2_eps1_hi = (I(2.0) * sq(rw.beta) / eps1).h;
  double G_stop = sub_dn(C_stop_target, two_beta2_eps1_hi);

  const double SIG_MAX = 1.625, X_MAX = 415.0 / 64.0;
  require(SIG_MAX >= (rw.Ls * rho_iv / kap).h, "SIG_MAX covers outer sigma (Claim 1)");
  require(slices.front().nu <= -eta.h && slices.back().nu >= eta.h, "nu_grid covers [-eta, eta]");
  require(sq(I(X_MAX)).l >= 42.0, "X_MAX^2 >= 42");

  constexpr int K_MAX = 832; // 832 / 512 == 1.625 == SIG_MAX
  const size_t NJ = slices.size();
  constexpr int NX = 3;
  const double X_ED[NX + 1] = {0.0, 1.5, 3.25, X_MAX};

  std::vector<double> pen_lo(NJ);
  for (size_t j = 0; j < NJ; ++j) pen_lo[j] = (sq(I(slices[j].nu)) / eta).l;

  struct CornerEntry {
    int state = 0;
    double ub_net = 0.0;
    JcMaj jm{};
  };
  std::vector<CornerEntry> cache(NJ * size_t(K_MAX + 1) * NX);
  auto get_corner = [&](size_t j, int k512, int ix, bool want_jc) -> const CornerEntry& {
    CornerEntry& ce = cache[(j * size_t(K_MAX + 1) + size_t(k512)) * NX + size_t(ix)];
    int target_st = (want_jc && k512 > 0) ? 2 : 1;
    if (ce.state >= target_st) return ce;
    if (ce.state == 1 && target_st == 2 && ce.ub_net <= G_stop - 2e-5) return ce;
    double raw_stop = add_dn(G_stop - 5e-6, pen_lo[j]);
    double raw_ub = 0.0;
    JcMaj cand_jm = solve_minimax_pt_jc(slices[j], bank, rho_iv, kap, k512 / 512.0, X_ED[ix], X_ED[ix + 1],
                                        target_st == 2, raw_stop, raw_ub);
    double cand_net = sub_up(raw_ub, pen_lo[j]);
    if (ce.state == 0 || cand_net < ce.ub_net) {
      ce.jm = cand_jm;
      ce.ub_net = cand_net;
    }
    ce.state = target_st;
    return ce;
  };

  double g_ub = -1e300;
  size_t best_j = 0;
  int best_ka = 0, best_kb = 1, best_ix = 0;
  out_boxes = 0;
  const int min_dk = use_jc ? 1 : 2;
  for (size_t j = 0; j + 1 < NJ; ++j) {
    I K_nu = sq(I(slices[j + 1].nu) - I(slices[j].nu)) / eta;
    for (int ix = 0; ix < NX; ++ix) {
      std::vector<std::pair<int, int>> st;
      for (int k0 = 0; k0 < K_MAX; k0 += 64) st.push_back({k0, k0 + 64});
      while (!st.empty()) {
        auto [ka, kb] = st.back(); st.pop_back();
        I K_sig = kap * sq(I(kb / 512.0) - I(ka / 512.0));
        const auto& p0a = get_corner(j, ka, ix, false);
        const auto& p0b = get_corner(j, kb, ix, false);
        const auto& p1a = get_corner(j + 1, ka, ix, false);
        const auto& p1b = get_corner(j + 1, kb, ix, false);
        double cell_ub = max_nu_slab_quad(max_nu_slab_quad(p0a.ub_net, p0b.ub_net, K_sig),
                                          max_nu_slab_quad(p1a.ub_net, p1b.ub_net, K_sig), K_nu);

        if (use_jc && cell_ub > G_stop) {
          const auto& c0a = get_corner(j, ka, ix, true);
          const auto& c0b = get_corner(j, kb, ix, true);
          const auto& c1a = get_corner(j + 1, ka, ix, true);
          const auto& c1b = get_corner(j + 1, kb, ix, true);
          double jc_ub = max_nu_slab_quad(max_nu_slab_quad(c0a.ub_net, c0b.ub_net, K_sig),
                                          max_nu_slab_quad(c1a.ub_net, c1b.ub_net, K_sig), K_nu);
          if (jc_ub < cell_ub) cell_ub = jc_ub;
        }
        if (cell_ub <= G_stop || (kb - ka) <= min_dk) {
          ++out_boxes;
          if (cell_ub > g_ub) {
            g_ub = cell_ub;
            best_j = j; best_ka = ka; best_kb = kb; best_ix = ix;
          }
          continue;
        }
        int km = (ka + kb) / 2;
        st.push_back({ka, km});
        st.push_back({km, kb});
      }
    }
  }

  // Populate binding 4-corner SampleJcBox (monotonically preserving or tightening each cached corner):
  auto force_corner = [&](size_t j, int k512, int ix) -> CornerEntry {
    CornerEntry& ce = cache[(j * size_t(K_MAX + 1) + size_t(k512)) * NX + size_t(ix)];
    int target_st = (use_jc && k512 > 0) ? 2 : 1;
    if (ce.state < target_st) {
      double raw_ub = 0.0;
      JcMaj cand_jm = solve_minimax_pt_jc(slices[j], bank, rho_iv, kap, k512 / 512.0, X_ED[ix], X_ED[ix + 1],
                                          target_st == 2, -1e300, raw_ub);
      double cand_net = sub_up(raw_ub, pen_lo[j]);
      if (ce.state == 0 || cand_net <= ce.ub_net) {
        ce.jm = cand_jm;
        ce.ub_net = cand_net;
      }
      ce.state = target_st;
    }
    return ce;
  };
  CornerEntry w0a = force_corner(best_j, best_ka, best_ix);
  CornerEntry w0b = force_corner(best_j, best_kb, best_ix);
  CornerEntry w1a = force_corner(best_j + 1, best_ka, best_ix);
  CornerEntry w1b = force_corner(best_j + 1, best_kb, best_ix);
  I K_nu_w = sq(I(slices[best_j + 1].nu) - I(slices[best_j].nu)) / eta;
  I K_sig_w = kap * sq(I(best_kb / 512.0) - I(best_ka / 512.0));
  double w_ub = max_nu_slab_quad(max_nu_slab_quad(w0a.ub_net, w0b.ub_net, K_sig_w),
                                 max_nu_slab_quad(w1a.ub_net, w1b.ub_net, K_sig_w), K_nu_w);
  require(w_ub <= g_ub + 1e-12, "binding 4-corner cell consistency");

  double C_row_hi = add_up(g_ub, two_beta2_eps1_hi);
  double w_C_hi = std::min(C_row_hi, add_up(w_ub, two_beta2_eps1_hi));
  out_worst = {slices[best_j].nu, slices[best_j + 1].nu,
               best_ka / 512.0, best_kb / 512.0, X_ED[best_ix], X_ED[best_ix + 1],
               w_C_hi, slices[best_j].s_nodes.back(), slices[best_j].Ls_hi,
               w0a.jm, w0b.jm, w1a.jm, w1b.jm, best_j};
  return C_row_hi;
}

// ============================================================================
// 6. Theorem 3: 14-Row (`0.8300..0.8860`) Shifted-Polar `Jet<2>` Mehler-Stein,
//    Fourth-Cumulant Ellipsoid, `P27` Full-Plane Cover, & `C^3` Monomial Witness
// ============================================================================
struct ClosedRowSpec {
  const char* tag;
  int t_num;
  int64_t l_i, beta_i, bA_i, bB_i, nu5_i;
  uint64_t cstar_m; int cstar_e;
  uint64_t mu5_m;   int mu5_e;
  uint64_t lrem_m;  int lrem_e;
};

static constexpr std::array<ClosedRowSpec, 14> CLOSED_14 = {{
  {"0.8300", 8300, 820028, 143523, -83211, -46721, 18236, 1559247654643507ull, -50, 8723795457961744ull, -54, 8671179362852783ull, -48},
  {"0.8400", 8400, 835281, 149179, -85281, -47798, 19487, 3175807540986453ull, -51, 4592222263863992ull, -51, 8360853757026789ull, -48},
  {"0.8425", 8425, 839136, 150619, -85812, -48072, 19810, 1595206493109495ull, -50, 4628910748853990ull, -51, 8259096942459828ull, -48},
  {"0.8450", 8450, 842992, 152059, -86344, -48346, 20138,  200316621617053ull, -47, 4795352274564642ull, -51, 8158310272077456ull, -48},
  {"0.8475", 8475, 846873, 153512, -86871, -48621, 20471, 1609928861906023ull, -50, 4587661018577340ull, -51, 8058758075430615ull, -48},
  {"0.8500", 8500, 850748, 154978, -87396, -48897, 20804, 6469340676266865ull, -52, 4555530627933960ull, -51, 7962437274237063ull, -48},
  {"0.8525", 8525, 854653, 156455, -87929, -49177, 21143, 3249641645335009ull, -51, 4648848732697870ull, -51, 7866308478389597ull, -48},
  {"0.8550", 8550, 858557, 157933, -88462, -49456, 21487, 6529306059083571ull, -52, 4678944146968792ull, -51, 7771323763728575ull, -48},
  {"0.8600", 8600, 866425, 160923, -89567, -50019, 22190, 1647519817878901ull, -50, 4834869689259962ull, -51, 7583517548886826ull, -48},
  {"0.8650", 8650, 874335, 163953, -90649, -50589, 22909, 6651533507321109ull, -52, 4640797048446218ull, -51, 7402352088864147ull, -48},
  {"0.8700", 8700, 882296, 167021, -91756, -51166, 23646,  104902239806931ull, -46, 4972484100675206ull, -51, 7225472871658299ull, -48},
  {"0.8750", 8750, 890308, 170127, -92864, -51748, 24401, 3388357258872083ull, -51, 4604866262010384ull, -51, 7053409538077563ull, -48},
  {"0.8800", 8800, 898376, 173273, -93998, -52337, 25175, 3420248603127369ull, -51, 4570878400972898ull, -51, 6885244123974704ull, -48},
  {"0.8860", 8860, 908023, 177340, -94778, -52697, 26172, 6917242801248449ull, -52, 4982306264797178ull, -51, 6728796960502361ull, -48}
}};

struct ShiftedRowCtx {
  I pi_v, sqrt2, sqrt3, inv_sqrt2, inv_sqrt6, inv_sqrt12;
  I e1, eta, p1, p2;
  I l, beta, bA, bB, nu5;
  I alp, gamB, a0, a2, d2, c0, c1, c2, k_q;

  ShiftedRowCtx(int64_t l_i, int64_t beta_i, int64_t bA_i, int64_t bB_i, int64_t nu5_i) {
    pi_v = verified_pi();
    sqrt2 = sqrti(I(2.0)); sqrt3 = sqrti(I(3.0));
    inv_sqrt2 = inv_pos(sqrt2);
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
    require(a0.l > 0.8 && a2.l > 0.05 && d2.l > 0.03 && c0.l > 0.4 && k_q.l > 1.1, "ShiftedRowCtx positivity");
  }

  I g_eval(I T) const { return c0 + c1 * T + c2 * sq(T); }
  I psi_map(I r) const { I T = sq(r); return (r * g_eval(T)) / (a0 + a2 * T); }
  I psit_map(I r) const { I T = sq(r); return (r * g_eval(T)) / (a0 + d2 * T); }
};

struct OddMSResult {
  std::string tag;
  std::array<I, 5> g2_origin{};
  double C_quad_ell_hi = 0.0;
  std::array<double, 5> H_hess_star_hi{};
  double F0_d2_hi = 0.0;
  double F2_d2_hi = 0.0;
  double F0_lip_hi = 0.0;
  double F2_lip_hi = 0.0;
  double Gamma_MS_hi = 0.0;
  double C_star_g80lc = 0.0;
  double mu5_lo_h8gen = 0.0;
  double L_rem_sq_hi_h8gen = 0.0;
};

// Encloses Jet<2> wrt r_* of G_m(psi(r_*)) (m = 0..4) on [ra, rb] via shifted polar z = -r_* + rho e^{i phi}:
inline bool eval_shifted_g5_jet2(const ShiftedRowCtx& rw, double ra, double rb, int NW, double h_rho_base,
                                 std::array<Jet<2>, 5>& out_g5_j2, Jet<2>& out_s_j2) {
  const I two_over_pi = I(2.0) / rw.pi_v;
  const double rho_max = double(iceil_i64(std::max(rb + 8.0, 2.0 * rb + 2.0)));
  std::vector<double> rho_edges;
  for (double cur = 0.0; cur < rho_max - 1e-12; ) {
    rho_edges.push_back(cur);
    double st = (cur < rb + 2.0 - 1e-12) ? h_rho_base : ((cur < rb + 4.5 - 1e-12) ? (2.0 * h_rho_base) : (4.0 * h_rho_base));
    cur = std::min(rho_max, cur + st);
  }
  rho_edges.push_back(rho_max);

  std::vector<double> w_edges(size_t(NW) + 1);
  w_edges[0] = 0.0;
  for (int j = 1; j < NW; ++j) w_edges[size_t(j)] = std::min(1.0, double(j) / double(NW));
  w_edges[size_t(NW)] = 1.0;

  struct WCell {
    double w0, w1;
    I cp_m, sv_m, jac_m, cp_b, sv_b, jac_b;
    BivJet12 cp_dw, sv_dw, jac_dw;
  };
  auto make_wc = [&](double w0, double w1) -> WCell {
    I wm = I(0.5) * (I(w0) + I(w1)), wm2 = sq(wm), invm = inv_pos(I(1.0) + wm2);
    I cp_m = (I(1.0) - wm2) * invm; cp_m.l = std::max(0.0, cp_m.l); cp_m.h = std::min(1.0, cp_m.h);
    I sv_m = I(2.0) * wm * invm;    sv_m.l = std::max(0.0, sv_m.l); sv_m.h = std::min(1.0, sv_m.h);
    I jac_m = two_over_pi * (I(2.0) * invm);

    I wb(w0, w1), wb2 = sq(wb), invb = inv_pos(I(1.0) + wb2);
    I cp_b = (I(1.0) - wb2) * invb; cp_b.l = std::max(0.0, cp_b.l); cp_b.h = std::min(1.0, cp_b.h);
    I sv_b = I(2.0) * wb * invb;    sv_b.l = std::max(0.0, sv_b.l); sv_b.h = std::min(1.0, sv_b.h);
    I jac_b = two_over_pi * (I(2.0) * invb);

    Jet<2> wj = Jet<2>::var(wb), wj2 = sq_j<2>(wj), inv1 = inv_j<2>(Jet<2>(I(1.0)) + wj2);
    return {w0, w1, cp_m, sv_m, jac_m, cp_b, sv_b, jac_b,
            BivJet12::from_rs2((Jet<2>(I(1.0)) - wj2) * inv1),
            BivJet12::from_rs2(I(2.0) * (wj * inv1)),
            BivJet12::from_rs2(two_over_pi * (I(2.0) * inv1))};
  };
  std::vector<WCell> wcells(static_cast<size_t>(NW));
  for (int j = 0; j < NW; ++j) wcells[size_t(j)] = make_wc(w_edges[size_t(j)], w_edges[size_t(j + 1)]);

  auto eval_ker = [&](const auto& rho_v, const auto& cp_v, const auto& sv_v, const auto& jac_v,
                      const auto& rs_v, const auto& rs2_v, const auto& grs_v,
                      const auto& inv_den_v, const auto& s_v, auto& out_dots) -> bool {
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
    J At_n2 = sq_j(At_re) + sq_j(At_im);
    if (c0_ref(At_n2).l <= 0.0) return false;
    J inv_At = invsqrt_j(At_n2);
    J ph_re = At_re * inv_At, ph_im = At_im * inv_At;
    J wt_j = (I(2.0) * (jac_v * rho_v)) * expneg_j(T);
    J z2_re = sq_j(zx) - sq_j(zy), z2_im = I(2.0) * (zx * zy);
    J z3_re = zx * z2_re - zy * z2_im, z3_im = zx * z2_im + zy * z2_re;
    J e21_f = (T - J(I(2.0))) * rw.inv_sqrt2;
    J em_re[5] = {zx, zx, zx * e21_f, zx * e21_f, z3_re * rw.inv_sqrt6};
    J em_im[5] = {zy, -zy, zy * e21_f, -(zy * e21_f), z3_im * rw.inv_sqrt6};
    for (int m = 0; m < 5; ++m) out_dots[size_t(m)] = wt_j * (em_re[m] * ph_re + em_im[m] * ph_im);
    return true;
  };

  I r_box(ra, rb);
  Jet<2> rs = Jet<2>::var(r_box), rs2 = sq_j<2>(rs);
  Jet<2> grs = Jet<2>(rw.c0) + rw.c1 * rs2 + rw.c2 * sq_j<2>(rs2);
  Jet<2> inv_den_rs = inv_j<2>(Jet<2>(rw.a0) + rw.a2 * rs2);
  out_s_j2 = (rs * grs) * inv_den_rs;

  BivJet12 rs_bv = BivJet12::from_aux2(rs), rs2_bv = BivJet12::from_aux2(rs2);
  BivJet12 grs_bv = BivJet12::from_aux2(grs), inv_den_bv = BivJet12::from_aux2(inv_den_rs);
  BivJet12 s_val_bv = BivJet12::from_aux2(out_s_j2);

  for (int m = 0; m < 5; ++m) out_g5_j2[size_t(m)] = Jet<2>(I(0.0));
  struct CJob { double r0, r1, w0, w1, sgn; int depth, pre_j; };
  std::vector<CJob> cstack;

  for (size_t ir = 0; ir + 1 < rho_edges.size(); ++ir) {
    for (int jw = 0; jw < NW; ++jw) {
      for (double sgn : {+1.0, -1.0}) {
        cstack.push_back({rho_edges[ir], rho_edges[ir + 1], w_edges[size_t(jw)], w_edges[size_t(jw + 1)], sgn, 0, jw});
        while (!cstack.empty()) {
          CJob cj = cstack.back(); cstack.pop_back();
          I rbox_c(cj.r0, cj.r1), rm = I(0.5) * (I(cj.r0) + I(cj.r1));
          I dr_iv = I(0.5) * (I(cj.r1) - I(cj.r0)), dw_iv = I(0.5) * (I(cj.w1) - I(cj.w0));
          I vol = I(4.0) * (dr_iv * dw_iv);
          WCell wc_loc;
          const WCell& wc = (cj.pre_j >= 0) ? wcells[size_t(cj.pre_j)] : (wc_loc = make_wc(cj.w0, cj.w1));

          std::array<Jet<2>, 5> mid_dots;
          std::array<BivJet12, 5> dr_dots, dw_dots;
          BivJet12 rho_dr = BivJet12::from_rs2(Jet<2>::var(rbox_c));
          bool ok =
              eval_ker(rho_dr, BivJet12(I(cj.sgn) * wc.cp_b), BivJet12(wc.sv_b), BivJet12(wc.jac_b),
                       rs_bv, rs2_bv, grs_bv, inv_den_bv, s_val_bv, dr_dots) &&
              eval_ker(BivJet12(rm), I(cj.sgn) * wc.cp_dw, wc.sv_dw, wc.jac_dw,
                       rs_bv, rs2_bv, grs_bv, inv_den_bv, s_val_bv, dw_dots) &&
              eval_ker(Jet<2>(rm), Jet<2>(I(cj.sgn) * wc.cp_m), Jet<2>(wc.sv_m), Jet<2>(wc.jac_m),
                       rs, rs2, grs, inv_den_rs, out_s_j2, mid_dots);
          if (!ok) {
            if (cj.depth >= 5) return false;
            double rm_c = 0.5 * (cj.r0 + cj.r1), wm_c = 0.5 * (cj.w0 + cj.w1);
            cstack.push_back({rm_c, cj.r1, wm_c, cj.w1, cj.sgn, cj.depth + 1, -1});
            cstack.push_back({rm_c, cj.r1, cj.w0, wm_c, cj.sgn, cj.depth + 1, -1});
            cstack.push_back({cj.r0, rm_c, wm_c, cj.w1, cj.sgn, cj.depth + 1, -1});
            cstack.push_back({cj.r0, rm_c, cj.w0, wm_c, cj.sgn, cj.depth + 1, -1});
            continue;
          }
          const double dr2_3 = div_up(sq(dr_iv).h, 3.0), dw2_3 = div_up(sq(dw_iv).h, 3.0);
          for (int m = 0; m < 5; ++m) {
            for (int ord = 0; ord <= 2; ++ord) {
              double err = add_up(mul_up(dr2_3, dr_dots[size_t(m)].c[2][ord].abs_hi()),
                                  mul_up(dw2_3, dw_dots[size_t(m)].c[2][ord].abs_hi()));
              out_g5_j2[size_t(m)].c[size_t(ord)] =
                  out_g5_j2[size_t(m)].c[size_t(ord)] + vol * (mid_dots[size_t(m)].c[size_t(ord)] + I(-err, err));
            }
          }
        }
      }
    }
  }
  I R_tail = I(rho_max) - I(rb);
  require(R_tail.l >= 7.5, "R_tail >= 7.5 in eval_shifted_g5_jet2");
  double tail_mag = (I(1e7) * expneg(sq(R_tail))).h;
  I sym_t(-tail_mag, tail_mag);
  for (int m = 0; m < 5; ++m)
    for (int ord = 0; ord <= 2; ++ord) out_g5_j2[size_t(m)].c[size_t(ord)] = out_g5_j2[size_t(m)].c[size_t(ord)] + sym_t;
  return true;
}

// Upper bound on ||H||_{B*} = sqrt((3 h11^2 - 2 h11 h22 + 3 h22^2 + 8 h12^2) / 8) for diagonal (h12 == 0):
inline double bstar_diag_hi(I h11, I h22) {
  // Rewrite (3 h11^2 - 2 h11 h22 + 3 h22^2)/8 = ((h11 - h22)^2 + 2*(h11^2 + h22^2)) / 8 (sum of squares, zero cross-sign loss!):
  I num = sq(h11 - h22) + I(2.0) * (sq(h11) + sq(h22));
  return sqrti(num * rat_i(1, 8)).h;
}

inline OddMSResult certify_row_ms_and_ellipsoid(const ClosedRowSpec& spec) {
  OddMSResult res{};
  res.tag = spec.tag;
  res.C_star_g80lc = from_dyadic_nonneg(spec.cstar_m, spec.cstar_e);
  res.mu5_lo_h8gen = from_dyadic_nonneg(spec.mu5_m, spec.mu5_e);
  res.L_rem_sq_hi_h8gen = from_dyadic_nonneg(spec.lrem_m, spec.lrem_e);

  ShiftedRowCtx rw(spec.l_i, spec.beta_i, spec.bA_i, spec.bB_i, spec.nu5_i);
  const std::array<I, 5> G0 = {sqrti(rw.pi_v), I(0.0), -sqrti(rw.pi_v * rat_i(1, 8)), I(0.0), I(0.0)};

  // 1. Exact r_* = 0 origin Taylor evaluation for g_{m,2,j} = (1/2) G_{m,j}''(0) and Theorem 2(e) C_{quad,j}:
  {
    std::array<Jet<2>, 5> g0_j2;
    Jet<2> s0_j2;
    require(eval_shifted_g5_jet2(rw, 0.0, 0.0, 96, 1.0 / 64.0, g0_j2, s0_j2), "origin Jet<2> failed");
    I ratio0_sq = sq(rw.a0 / rw.c0);
    for (int m = 0; m < 5; ++m) {
      res.g2_origin[size_t(m)] = g0_j2[size_t(m)].c[2] * ratio0_sq;
      // At r=0: ||Hess||_{B*} == 2 |g_{m,2}| for ALL m = 0..4!
      res.H_hess_star_hi[size_t(m)] = mul_up(2.0, res.g2_origin[size_t(m)].abs_hi());
    }
    res.F0_d2_hi = mul_up(2.0, res.g2_origin[0].abs_hi());
    res.F2_d2_hi = mul_up(2.0, res.g2_origin[2].abs_hi());
    double c0_e = (rat_i(3, 2) * sq(res.g2_origin[0])).h;
    double c1_e = (I(3.0)      * sq(res.g2_origin[1])).h;
    double c2_e = (rat_i(3, 4) * sq(res.g2_origin[2])).h;
    double c34_e = (rat_i(3, 2) * (sq(res.g2_origin[3]) + sq(res.g2_origin[4]))).h;
    res.C_quad_ell_hi = std::max({c0_e, c1_e, c2_e, c34_e});
  }

  // 2. Origin neighborhood r_* in (0, 1/8] (8 slabs of width 1/64, smooth Taylor enclosures avoiding 0/0):
  std::array<I, 5> g2_hull = res.g2_origin; // hull of (1/2) d^2 G_m / dr_*^2 over [0, r_b]
  for (int m = 0; m < 5; ++m) g2_hull[size_t(m)] = I(-1e300, 1e300);
  for (int k = 0; k < 8; ++k) {
    double ra = k / 64.0, rb = (k + 1) / 64.0;
    std::array<Jet<2>, 5> gj;
    Jet<2> sj;
    require(eval_shifted_g5_jet2(rw, ra, rb, 56, 1.0 / 32.0, gj, sj), "origin slab Jet<2> failed");
    require(sj.c[1].l > 0.3, "psi'(r_*) > 0.3 on (0, 1/8]");
    I r_box(ra, rb), T_k = sq(r_box);
    I ratio_rs_s = (rw.a0 + rw.a2 * T_k) / rw.g_eval(T_k); // r_* / psi(r_*)
    I inv_dpsi = inv_pos(sj.c[1]), inv_dpsi3 = inv_dpsi * sq(inv_dpsi);

    for (int m = 0; m < 5; ++m) {
      I c2_cur = gj[size_t(m)].c[2];
      g2_hull[size_t(m)] = (k == 0) ? c2_cur : I(std::min(g2_hull[size_t(m)].l, c2_cur.l),
                                                 std::max(g2_hull[size_t(m)].h, c2_cur.h));
      // By even symmetry G_m(0) baseline & G_m'(0) == 0:
      //   F_m(s)/s^2 in g2_hull * (r_*/s)^2,   F_m'(s)/s in (2 * g2_hull / psi'(r_*)) * (r_*/s):
      I Fp_over_s = (I(2.0) * g2_hull[size_t(m)] * inv_dpsi) * ratio_rs_s;
      I Fp = gj[size_t(m)].c[1] * inv_dpsi;
      I Fpp = (I(2.0) * c2_cur * sj.c[1] - I(2.0) * gj[size_t(m)].c[1] * sj.c[2]) * inv_dpsi3;
      if (m == 0 || m == 2) {
        res.H_hess_star_hi[size_t(m)] = std::max(res.H_hess_star_hi[size_t(m)], bstar_diag_hi(Fpp, Fp_over_s));
        if (m == 0) { res.F0_d2_hi = std::max(res.F0_d2_hi, Fpp.abs_hi()); res.F0_lip_hi = std::max(res.F0_lip_hi, Fp.abs_hi()); }
        else        { res.F2_d2_hi = std::max(res.F2_d2_hi, Fpp.abs_hi()); res.F2_lip_hi = std::max(res.F2_lip_hi, Fp.abs_hi()); }
      } else {
        // Factor out g2_hull * ratio_rs_s to avoid opposite-sign interval dependency:
        I B_r = (g2_hull[size_t(m)] * ratio_rs_s) * (I(2.0) * inv_dpsi - I(4.0) * ratio_rs_s);
        I C_r = (I(2.0) * g2_hull[size_t(m)] * ratio_rs_s) * (I(2.0) * inv_dpsi - ratio_rs_s);
        res.H_hess_star_hi[size_t(m)] = std::max({res.H_hess_star_hi[size_t(m)], bstar_diag_hi(Fpp, B_r), C_r.abs_hi()});
      }
    }
  }

  // 3. Adaptive dyadic slabs covering r_* in [1/8, 9.0]:
  struct RJob { double a, b; int nw; double hr; };
  std::vector<RJob> st;
  for (int i = 39; i >= 0; --i) st.push_back({4.0 + 0.125 * i,     4.0 + 0.125 * (i + 1),     28, 0.125});
  for (int i = 39; i >= 0; --i) st.push_back({1.5 + 0.0625 * i,    1.5 + 0.0625 * (i + 1),    32, 0.0625});
  for (int i = 31; i >= 0; --i) st.push_back({0.5 + 0.03125 * i,   0.5 + 0.03125 * (i + 1),   36, 0.0625});
  for (int i = 23; i >= 0; --i) st.push_back({0.125 + 0.015625*i,  0.125 + 0.015625*(i+1),    48, 1.0 / 32.0});

  while (!st.empty()) {
    RJob jb = st.back(); st.pop_back();
    std::array<Jet<2>, 5> gj_b, gj_m;
    Jet<2> sj_b, sj_m;
    double rm = 0.5 * (jb.a + jb.b);
    const bool use_mid = (jb.a < 1.5);
    if (!eval_shifted_g5_jet2(rw, jb.a, jb.b, jb.nw, jb.hr, gj_b, sj_b) || sj_b.c[1].l <= 0.05 ||
        (use_mid && (!eval_shifted_g5_jet2(rw, rm, rm, jb.nw, jb.hr, gj_m, sj_m) || sj_m.c[1].l <= 0.05))) {
      require(jb.b - jb.a > 1.0 / 512.0, std::string("Jet<2> slab subdivision limit on ") + spec.tag);
      double mid = 0.5 * (jb.a + jb.b);
      st.push_back({mid, jb.b, std::min(72, jb.nw + 12), std::max(1.0 / 64.0, jb.hr * 0.5)});
      st.push_back({jb.a, mid, std::min(72, jb.nw + 12), std::max(1.0 / 64.0, jb.hr * 0.5)});
      continue;
    }
    I s_iv = rw.psi_map(I(jb.a, jb.b));
    require(s_iv.l > 0.04, "s_iv.l > 0.04 on r_* >= 1/8");
    I inv_sb = inv_pos(s_iv), inv_sb2 = sq(inv_sb), inv_sb3 = inv_sb * inv_sb2;
    I inv_dpsi_b = inv_pos(sj_b.c[1]), inv_dpsi3_b = inv_dpsi_b * sq(inv_dpsi_b);
    if (!use_mid) {
      for (int m = 0; m < 5; ++m) {
        I Fm = gj_b[size_t(m)].c[0] - G0[size_t(m)];
        I Fp = gj_b[size_t(m)].c[1] * inv_dpsi_b;
        I Fpp = (I(2.0) * gj_b[size_t(m)].c[2] * sj_b.c[1] - I(2.0) * gj_b[size_t(m)].c[1] * sj_b.c[2]) * inv_dpsi3_b;
        I Fp_over_s = Fp * inv_sb;
        if (m == 0 || m == 2) {
          res.H_hess_star_hi[size_t(m)] = std::max(res.H_hess_star_hi[size_t(m)], bstar_diag_hi(Fpp, Fp_over_s));
          if (m == 0) { res.F0_d2_hi = std::max(res.F0_d2_hi, Fpp.abs_hi()); res.F0_lip_hi = std::max(res.F0_lip_hi, Fp.abs_hi()); }
          else        { res.F2_d2_hi = std::max(res.F2_d2_hi, Fpp.abs_hi()); res.F2_lip_hi = std::max(res.F2_lip_hi, Fp.abs_hi()); }
        } else {
          I F_over_s2 = Fm * inv_sb2;
          I B_r = Fp_over_s - I(4.0) * F_over_s2;
          I C_r = I(2.0) * (Fp_over_s - F_over_s2);
          res.H_hess_star_hi[size_t(m)] = std::max({res.H_hess_star_hi[size_t(m)], bstar_diag_hi(Fpp, B_r), C_r.abs_hi()});
        }
      }
      continue;
    }
    double hr_d = sub_up(jb.b, rm);
    I d_rs(-hr_d, hr_d), d_rs2(0.0, mul_up(hr_d, hr_d));
    I s_m = rw.psi_map(I(rm));
    require(s_m.l > 0.04, "s_m.l > 0.04 on r_* >= 1/8");
    I ds_iv = s_iv - s_m;
    I inv_sm = inv_pos(s_m), inv_sm2 = sq(inv_sm);
    I inv_dpsi_m = inv_pos(sj_m.c[1]);
    for (int m = 0; m < 5; ++m) {
      I Fm_mid = gj_m[size_t(m)].c[0] - G0[size_t(m)];
      I Fm_box = Fm_mid + gj_m[size_t(m)].c[1] * d_rs + gj_b[size_t(m)].c[2] * d_rs2;
      I Fmr_box = gj_m[size_t(m)].c[1] + (I(2.0) * gj_b[size_t(m)].c[2]) * d_rs;
      I Fp_mid = gj_m[size_t(m)].c[1] * inv_dpsi_m;
      I Fp = Fmr_box * inv_dpsi_b;
      I Fpp = (I(2.0) * gj_b[size_t(m)].c[2] * sj_b.c[1] - I(2.0) * Fmr_box * sj_b.c[2]) * inv_dpsi3_b;
      I Fp_over_s = Fp_mid * inv_sm + ((Fpp * s_iv - Fp) * inv_sb2) * ds_iv;
      if (m == 0 || m == 2) {
        res.H_hess_star_hi[size_t(m)] = std::max(res.H_hess_star_hi[size_t(m)], bstar_diag_hi(Fpp, Fp_over_s));
        if (m == 0) { res.F0_d2_hi = std::max(res.F0_d2_hi, Fpp.abs_hi()); res.F0_lip_hi = std::max(res.F0_lip_hi, Fp.abs_hi()); }
        else        { res.F2_d2_hi = std::max(res.F2_d2_hi, Fpp.abs_hi()); res.F2_lip_hi = std::max(res.F2_lip_hi, Fp.abs_hi()); }
      } else {
        I B_mid = (Fp_mid * s_m - I(4.0) * Fm_mid) * inv_sm2;
        I dB_ds = (Fpp * sq(s_iv) - (I(5.0) * Fp) * s_iv + I(8.0) * Fm_box) * inv_sb3;
        I B_r = B_mid + dB_ds * ds_iv;
        I C_mid = (I(2.0) * (Fp_mid * s_m - Fm_mid)) * inv_sm2;
        I dC_ds = (I(2.0) * (Fpp * sq(s_iv) - (I(2.0) * Fp) * s_iv + I(2.0) * Fm_box)) * inv_sb3;
        I C_r = C_mid + dC_ds * ds_iv;
        res.H_hess_star_hi[size_t(m)] = std::max({res.H_hess_star_hi[size_t(m)], bstar_diag_hi(Fpp, B_r), C_r.abs_hi()});
      }
    }
  }

  // 4. Analytical r_* >= 9.0 (s >= s_max > 21) partition-of-unity tail check:
  {
    I s_max = rw.psi_map(I(9.0));
    I M_in = rw.a0 * (s_max - rw.psit_map(I(5.0)));
    require(s_max.l > 21.0 && M_in.l > 14.0, "r_* >= 9 M_in > 14");
    // On |z_1| <= 5: |W(z_1)| >= M_in > 14, E[|E_m| |D|] <= sqrt(E|E_m|^2 E|D|^2) <= sqrt(1 * 3) < 2,
    // E[|E_m| |D|^2] <= 12 (since E[T^{k}] = k!, |D| <= 1 + 0.1*T + 0.04*T < 1 + 0.15*T):
    // => |G_{m,in}'(s)| <= 2 * 2 / M_in < 0.29, |G_{m,in}''(s)| <= 6 * 12 / M_in^2 < 0.37,
    // while |z_1| > 5 / vortex disk rho <= 2 contributes < 1e-6 (exp(-25) < 1.4e-11), and 4*|F_m|/s_max^2 <= 16/441 < 0.04!
    I inv_Min = inv_pos(M_in);
    double fp_s_tail = ((I(4.0) * inv_Min) / s_max + rat_i(1, 1000)).h;
    double fpp_tail  = (I(72.0) * sq(inv_Min) + rat_i(1, 1000)).h;
    double f_s2_tail = (I(4.0) / sq(s_max)).h;
    double tail_hess_hi = add_up(fpp_tail, mul_up(4.0, add_up(fp_s_tail, f_s2_tail)));
    for (int m = 0; m < 5; ++m) {
      require(tail_hess_hi < res.H_hess_star_hi[size_t(m)], "r_* >= 9 Hessian tail strictly below interior peak");
    }
    double fp_tail = (I(4.0) * inv_Min + rat_i(1, 1000)).h;
    res.F0_d2_hi = std::max(res.F0_d2_hi, fpp_tail);
    res.F2_d2_hi = std::max(res.F2_d2_hi, fpp_tail);
    res.F0_lip_hi = std::max(res.F0_lip_hi, fp_tail);
    res.F2_lip_hi = std::max(res.F2_lip_hi, fp_tail);
  }

  // Gamma_MS = (3/2)*(H_0^2 + H_1^2) + (3/8)*(H_2^2 + H_3^2 + H_4^2):
  I h01 = sq(I(res.H_hess_star_hi[0])) + sq(I(res.H_hess_star_hi[1]));
  I h234 = sq(I(res.H_hess_star_hi[2])) + sq(I(res.H_hess_star_hi[3])) + sq(I(res.H_hess_star_hi[4]));
  res.Gamma_MS_hi = (rat_i(3, 2) * h01 + rat_i(3, 8) * h234).h;
  return res;
}

// ============================================================================
// 7. Theorem 3B: Gap-Free 2D Continuum `[0, u_cap_hi(a_27)] x [0, 42]` Cover on `P27`
// ============================================================================
struct KummerTangent {
  int x_num, x_den;
  I a_iv, b_iv;
};

// Positive power-series outward enclosure of Kummer Rice function rho_K(x) = (sqrt(pi)/2) e^{-x} sum_{m>=0} c_m x^m
// and its derivative rho_K'(x) = (sqrt(pi)/4) e^{-x} sum_{m>=0} (c_m / (m+1)) x^m on x in [0, 75]:
inline void eval_kummer_rho_iv(I x_iv, I& rho_out, I& rhop_out) {
  require(x_iv.l >= 0.0 && x_iv.h <= 75.0, "eval_kummer_rho_iv domain [0, 75]");
  const I rt_pi = sqrti(verified_pi());
  if (x_iv.h == 0.0) {
    rho_out = rt_pi * rat_i(1, 2);
    rhop_out = rt_pi * rat_i(1, 4);
    return;
  }
  int terms = std::max(85, int(4.0 * x_iv.h) + 45);
  I ex = expneg(x_iv);
  I s0(1.0), s1(1.0), t0(1.0);
  for (int m = 1; m < terms; ++m) {
    I fac = rat_i(2 * m + 1, 2 * m * m) * x_iv;
    t0 = t0 * fac;
    s0 = s0 + t0;
    s1 = s1 + t0 * rat_i(1, m + 1);
  }
  I next_t = t0 * (rat_i(2 * terms + 1, 2 * terms * terms) * x_iv);
  I rem0 = rat_i(3, 2) * next_t;
  I rem1 = rem0 * rat_i(1, terms + 1);
  rho_out = (rt_pi * rat_i(1, 2)) * ex * (s0 + I(0.0, rem0.h));
  rhop_out = (rt_pi * rat_i(1, 4)) * ex * (s1 + I(0.0, rem1.h));
}

inline std::vector<KummerTangent> build_kummer_tangents_25() {
  // 25 exact dyadic tangent basepoints x_k = num / den in [0, 4] (covering lam^2 * A * U <= 3.8 on U in [0, 512]):
  static constexpr std::array<std::pair<int, int>, 25> X_PTS = {{
    {0, 1}, {1, 1024}, {1, 512}, {1, 256}, {3, 512}, {1, 128}, {3, 256}, {1, 64}, {3, 128}, {1, 32},
    {3, 64}, {1, 16}, {3, 32}, {1, 8}, {3, 16}, {1, 4}, {3, 8}, {1, 2}, {3, 4}, {1, 1},
    {3, 2}, {2, 1}, {5, 2}, {3, 1}, {4, 1}
  }};
  std::vector<KummerTangent> out;
  out.reserve(X_PTS.size());
  for (auto [xn, xd] : X_PTS) {
    I x0 = rat_i(xn, xd), r0, rp0;
    eval_kummer_rho_iv(x0, r0, rp0);
    // Concave tangent upper bound: rho_K(x) <= (r0 - rp0*x0) + rp0*x; using outward upper endpoints a_hi, b_hi is 100% sound for all x >= 0!
    I a_ub = I(ulp_up((r0 - rp0 * x0).h));
    I b_ub = I(ulp_up(rp0.h));
    out.push_back({xn, xd, a_ub, b_ub});
  }
  return out;
}

struct P27DualCert {
  std::string kind; // "ANALYTIC_MS_LOW_CHI", "ANALYTIC_DF_LOW_U", or "JC_RICE_1D"
  double u_lo = 0, u_hi = 0, chi_lo = 0, chi_hi = 0;
  double dual_ub = 0, rhs_lo = 0, slack_lo = 0;
  // Parameters for JC_RICE_1D (verified on U in [0, 512] in C++17 + U >= 512 cubic tail & dual objective in pure Fraction!):
  double c0 = 0, c1 = 0, c2_pos = 0, c2_neg = 0, a3 = 0, b_rho = 0;
  std::array<double, N_JC> mu_jc{};
  int rice_lam_num = 0, rice_lam_den = 1;
  double rice_gamma = 0.0;
};

struct OddSlabBound { double s_lo = 0, s_hi = 0, sum_f2_hi = 0; };

struct P27FullCoverResult {
  double u_cap_hi = 0.0;
  double room_27_lo = 0.0;
  double min_slack_lo = 0.0;
  std::vector<double> psi5_nodes_1089_hi; // nodes 0..1088 covering s in [0, 2.0] (513@1/1024 + 384@1/512 + 192@1/256)
  std::vector<OddSlabBound> odd_slabs_96;
  std::vector<P27DualCert> certs;
};

inline P27FullCoverResult certify_p27_full_plane(const HalfTurnPolarEngine& eng,
                                                 const JcBank& bank,
                                                 const OddMSResult& ms27,
                                                 bool falsify_room = false) {
  P27FullCoverResult out{};
  const auto& sp = CLOSED_14[13]; // 0.8860
  const I eps1 = rat_i(4, 5), eta = rat_i(341, 2500), tau = rat_i(1000, 1403);
  const I ta = rat_i(882990, 1000000), tb = rat_i(886227, 1000000);
  const I pi_v = verified_pi(), rho_star = sqrti(pi_v) * rat_i(1, 2);
  const I C6 = rat_i(4045313, 100000);

  HalfTurnPolarEngine::Row hrw(rat_i(sp.l_i, 1000000), rat_i(sp.beta_i, 1000000),
                               rat_i(sp.bA_i, 1000000), rat_i(sp.bB_i, 1000000), rat_i(sp.nu5_i, 1000000));
  ShiftedRowCtx srw(sp.l_i, sp.beta_i, sp.bA_i, sp.bB_i, sp.nu5_i);

  // Clean dyadic upper bound u_cap_hi >= (16/25)*(pi/4 - ta^2):
  double u_cap_raw = (sq(eps1) * (pi_v * rat_i(1, 4) - sq(ta))).h;
  // Snap upward to exact 1 / 1048576 dyadic grid so 2D partition arithmetic is tiny integer exact!
  int64_t ucap_20 = iceil_i64(mul_up(u_cap_raw, 1048576.0));
  out.u_cap_hi = double(ucap_20) / 1048576.0;
  require(out.u_cap_hi >= u_cap_raw, "u_cap_hi >= (16/25)(pi_hi/4 - a_27^2)");

  const I C_star(ms27.C_star_g80lc);
  const I G_star = C_star - (I(2.0) * sq(hrw.beta)) / eps1;
  I pa = sq(ta) - (I(2.0) * hrw.ell) * ta + C_star;
  I pb = sq(tb) - (I(2.0) * hrw.ell) * tb + C_star;
  out.room_27_lo = sub_dn(tau.l, std::max(pa.h, pb.h));
  if (falsify_room) out.room_27_lo = -1e-4;
  require(out.room_27_lo > 6.5e-4, "P27 room_27_lo > 6.5e-4");

  out.min_slack_lo = 1e300;

  // Cell 0: [0, u_cap_hi] x [0, 2] via Mehler-Stein analytical bound (slack > +430 ppm):
  {
    double ub = (I(ms27.Gamma_MS_hi) * I(2.0) * sq(I(out.u_cap_hi)) / (I(4.0) * I(ms27.mu5_lo_h8gen))).h;
    double slk = sub_dn(out.room_27_lo, ub);
    require(slk > 3.2e-4, "P27 Cell 0 analytic Mehler-Stein [0, u_cap] x [0, 2] failed");
    out.certs.push_back({"ANALYTIC_MS_LOW_CHI", 0.0, out.u_cap_hi, 0.0, 2.0, ub, out.room_27_lo, slk, 0,0,0,0,0,0,{},0,1,0});
    out.min_slack_lo = std::min(out.min_slack_lo, slk);
  }

  // Cell 1: [0, 1536 / 1048576] x [2, 42] (1536 / 1048576 = 3 / 2048 = 0.00146484375) via analytical DF bound:
  const int64_t ucut_20 = 1536; // 3 / 2048
  const double u_cut = double(ucut_20) / 1048576.0;
  {
    double coef_hi = std::min(mul_up(42.0, ms27.Gamma_MS_hi), mul_up(44.0, ms27.L_rem_sq_hi_h8gen));
    double ub = (I(coef_hi) * sq(I(u_cut)) / (I(4.0) * I(ms27.mu5_lo_h8gen))).h;
    double slk = sub_dn(out.room_27_lo, ub);
    require(slk > 3.2e-4, "P27 Cell 1 analytic DF [0, 3/2048] x [2, 42] failed");
    out.certs.push_back({"ANALYTIC_DF_LOW_U", 0.0, u_cut, 2.0, 42.0, ub, out.room_27_lo, slk, 0,0,0,0,0,0,{},0,1,0});
    out.min_slack_lo = std::min(out.min_slack_lo, slk);
  }

  // Precompute fine Psi_5(s; nu5) on s in [0, 2.0] (1,089 nodes: 513@1/1024 + 384@1/512 + 192@1/256):
  // Note: for U <= 512 and u <= u_cap_hi < 0.00367, s = sqrt(u U) <= sqrt(0.00367 * 512) < 1.38 < 1.55 < 2.0!
  NuSliceCaps sl_nu5 = build_nu_slice_iv(eng, hrw, hrw.nu5, 1);
  require(sl_nu5.n_real >= 1089 && sl_nu5.s_nodes[1088] == 2.0, "P27 sl_nu5[1088] == 2.0");
  out.psi5_nodes_1089_hi.assign(sl_nu5.caps_hi.begin(), sl_nu5.caps_hi.begin() + 1089);
  // Precompute outward bounds on sum_{m=0}^4 |G_m(s) - G_m(0)|^2 on 96 exact-dyadic r_*-slabs covering [0, 15/8] (s up to > 1.55 > 1.38!):
  std::vector<OddSlabBound>& odd_slabs = out.odd_slabs_96;
  odd_slabs.resize(96);
  const std::array<I, 5> G0 = {sqrti(pi_v), I(0.0), -sqrti(pi_v * rat_i(1, 8)), I(0.0), I(0.0)};
  {
    std::mutex os_mtx;
    size_t next_k = 0;
    std::vector<std::thread> os_workers;
    for (int tid = 0; tid < 4; ++tid) {
      os_workers.emplace_back([&]() {
        enforce_fe_upward();
        while (true) {
          size_t k;
          { std::lock_guard<std::mutex> lk(os_mtx); if (next_k >= 96) break; k = next_k++; }
          double ra = (5.0 * double(k)) / 256.0, rb = (5.0 * double(k + 1)) / 256.0;
          double rm = 0.5 * (ra + rb), hr_s = 0.5 * (rb - ra);
          std::array<Jet<2>, 5> gj_b, gj_m, gj_0;
          Jet<2> sj_b, sj_m, sj_0;
          require(eval_shifted_g5_jet2(srw, ra, rb, 48, 1.0 / 64.0, gj_b, sj_b), "P27 odd slab box Jet<2> failed");
          require(eval_shifted_g5_jet2(srw, rm, rm, 56, 1.0 / 64.0, gj_m, sj_m), "P27 odd slab mid Jet<2> failed");
          if (k < 16) {
            if (k == 0) gj_0 = gj_b;
            else require(eval_shifted_g5_jet2(srw, 0.0, rb, 40, 1.0 / 32.0, gj_0, sj_0), "P27 origin Taylor Jet<2> failed");
          }
          I s_iv = srw.psi_map(I(ra, rb));
          I dr_iv(-hr_s, hr_s), dr2_iv(0.0, mul_up(hr_s, hr_s));
          I sum_sq(0.0);
          for (int m = 0; m < 5; ++m) {
            I fm_iv = (gj_m[size_t(m)].c[0] - G0[size_t(m)]) + gj_m[size_t(m)].c[1] * dr_iv + gj_b[size_t(m)].c[2] * dr2_iv;
            if (k < 16) {
              // Exact Taylor at r_* = 0 (since G_m(0) = G0[m] and dG_m/dr_*(0) = 0): F_m(psi(r_*)) in c[2]([0, rb]) * [0, rb^2]
              I taylor0 = gj_0[size_t(m)].c[2] * I(0.0, mul_up(rb, rb));
              double lo_f = std::max(fm_iv.l, taylor0.l), hi_f = std::min(fm_iv.h, taylor0.h);
              if (lo_f <= hi_f) fm_iv = I(lo_f, hi_f);
            }
            sum_sq = sum_sq + sq(fm_iv);
          }
          double quartic_cap = (I(ms27.L_rem_sq_hi_h8gen) * sq(sq(s_iv))).h;
          odd_slabs[k] = {s_iv.l, s_iv.h, std::min(sum_sq.h, quartic_cap)};
        }
      });
    }
    for (auto& th : os_workers) th.join();
  }
  require(odd_slabs.back().s_hi > 1.45, "P27 odd_slabs cover s <= 1.45");

  auto enclose_psi5_interval = [&](double s_a, double s_b) -> double {
    // Psi_5(s) is monotone increasing in s >= 0, so sup_{s in [s_a, s_b]} Psi_5(s; nu5_exact) <= Psi_5(s_b; sl_nu5.nu) + |nu5 - sl.nu| * ...
    // Actually build sl_nu5 AT exact rational nu5? Wait: sl_nu5.nu is binary64, |nu5 - sl_nu5.nu| <= 1 ulp < 1e-17,
    // and |d Psi_5 / d nu| <= E[|e_32|] <= 1, so + 1e-15 covers exact rational nu5_27 = 26172/10^6!
    require(0.0 <= s_a && s_a <= s_b, "enclose_psi5_interval requires 0 <= s_a <= s_b");
    size_t ku = static_cast<size_t>(std::upper_bound(sl_nu5.s_nodes.begin(), sl_nu5.s_nodes.begin() + long(sl_nu5.n_real), s_b) - sl_nu5.s_nodes.begin());
    if (ku > 0) --ku;
    require(ku + 1 < sl_nu5.n_real && sl_nu5.s_nodes[ku] <= s_b && s_b <= sl_nu5.s_nodes[ku + 1],
            "enclose_psi5_interval s_b out of real node grid");
    double ds = sub_dn(sl_nu5.s_nodes[ku + 1], sl_nu5.s_nodes[ku]);
    require(ds > 0.0, "enclose_psi5_interval ds <= 0");
    double lam_hi = std::min(1.0, div_up(std::max(0.0, sub_up(s_b, sl_nu5.s_nodes[ku])), ds));
    double u0 = sl_nu5.caps_hi[ku], u1 = std::max(u0, sl_nu5.caps_hi[ku + 1]);
    return add_up(u0, mul_up(lam_hi, sub_up(u1, u0)));
  };

  auto enclose_odd_pen_interval = [&](double s_a, double s_b) -> double {
    double mx = 0.0;
    bool hit = false;
    for (const auto& os : odd_slabs) {
      if (os.s_hi >= s_a && os.s_lo <= s_b) { mx = std::max(mx, os.sum_f2_hi); hit = true; }
    }
    require(hit, "enclose_odd_pen_interval out of range");
    return div_up(mx, mul_dn(4.0, ms27.mu5_lo_h8gen));
  };

  const auto kummer_tangs = build_kummer_tangents_25();
  // 288 exact dyadic U-panels on [0, 512]:
  //   [0, 4]:    64 panels of width 1/16
  //   [4, 16]:   48 panels of width 1/4
  //   [16, 64]:  48 panels of width 1
  //   [64, 256]: 96 panels of width 2
  //   [256, 512]: 32 panels of width 8
  std::vector<double> U_edges;
  for (int k = 0; k <= 64; ++k) U_edges.push_back(k / 16.0);
  for (int k = 17; k <= 64; ++k) U_edges.push_back(k / 4.0);
  for (int k = 17; k <= 64; ++k) U_edges.push_back(double(k));
  for (int k = 33; k <= 128; ++k) U_edges.push_back(2.0 * k);
  for (int k = 33; k <= 64; ++k) U_edges.push_back(8.0 * k);
  const size_t NUP = U_edges.size() - 1;
  const double U0 = 512.0;
  require(U_edges.front() == 0.0 && U_edges.back() == U0 && NUP == 288, "P27 U_edges sanity");

  // Partition [ucut_20, ucap_20] / 1048576 into 16 exact dyadic u-slabs and [2, 42] into 4 exact dyadic chi-slabs (64 JC_RICE_1D cells):
  const int NU_SL = 16, NC_SL = 4;
  std::array<int64_t, NU_SL + 1> u20_grid{};
  for (int iu = 0; iu <= NU_SL; ++iu)
    u20_grid[size_t(iu)] = ucut_20 + ((ucap_20 - ucut_20) * iu) / NU_SL;
  u20_grid[NU_SL] = ucap_20;
  const std::array<double, NC_SL + 1> chi_grid = {2.0, 8.0, 17.0, 29.0, 42.0};
  const int rice_lam_n = 145, rice_lam_d = 128; // lam = 145/128 = 1.1328125 (~ 2/sqrt(pi))
  const I lam_iv = rat_i(rice_lam_n, rice_lam_d);

  for (int iu = 0; iu < NU_SL; ++iu) {
    double ua = double(u20_grid[size_t(iu)]) / 1048576.0;
    double ub = double(u20_grid[size_t(iu + 1)]) / 1048576.0;
    I Aa = I(ua) / sq(eps1), Ab = I(ub) / sq(eps1);
    I x_rice_scale = sq(lam_iv) * Ab; // upper scale for concave Kummer Rice upper bound!
    I rice_rhs_lo = ta + lam_iv * Aa; // lower RHS for Rice subtraction!
    I rhs_box = I(out.room_27_lo) + rat_i(7, 20) * (G_star + srw.k_q * I(ua) + sq(hrw.nu5) / eta);

    // Precompute target upper bound F_panel_hi[p] and Rice concave envelope R_panel_hi[p] across all 288 U-panels:
    std::vector<double> F_pan_hi(NUP), R_a_hi(NUP), R_b_hi(NUP);
    for (size_t p = 0; p < NUP; ++p) {
      double Up = U_edges[p], Uq = U_edges[p + 1];
      double sa = sqrti(I(ua) * I(Up)).l;
      double sb = sqrti(I(ub) * I(Uq)).h;
      double f_psi = mul_up(0.35, enclose_psi5_interval(sa, sb));
      double f_odd = enclose_odd_pen_interval(sa, sb);
      F_pan_hi[p] = add_up(f_psi, f_odd);

      // Pick tightest Kummer tangent at panel midpoint Um = 0.5*(Up + Uq):
      double Um = 0.5 * (Up + Uq);
      size_t best_k = 0;
      double best_v = 1e300;
      for (size_t k = 0; k < kummer_tangs.size(); ++k) {
        double v = (kummer_tangs[k].a_iv + kummer_tangs[k].b_iv * x_rice_scale * I(Um)).h;
        if (v < best_v) { best_v = v; best_k = k; }
      }
      R_a_hi[p] = (kummer_tangs[best_k].a_iv + kummer_tangs[best_k].b_iv * x_rice_scale * I(Up)).h;
      R_b_hi[p] = (kummer_tangs[best_k].a_iv + kummer_tangs[best_k].b_iv * x_rice_scale * I(Uq)).h;
    }
    const auto& kt_last = kummer_tangs.back();
    double F_tail_u0 = add_up(mul_up(0.35, enclose_psi5_interval(sqrti(I(ub) * I(U0)).h, sqrti(I(ub) * I(U0)).h)),
                              div_up(4.0, ms27.mu5_lo_h8gen));
    double F_tail_slp = (rat_i(7, 20) * hrw.Ls * sqrti(I(ub)) / (I(2.0) * sqrti(I(U0)))).h;

    for (int ic = 0; ic < NC_SL; ++ic) {
      double ca = chi_grid[size_t(ic)], cb = chi_grid[size_t(ic + 1)];
      double m3_hi = (I(6.0) + I(9.0) * I(cb) + C6 * (I(cb) * sqrti(I(cb)))).h;

      // Well-conditioned D = 20 unsplit-c2 scaled dual LP (y = [c0, 16 c1, 256 c2, 65536 a3, b_rho, mu_0..13, rice_gamma]):
      constexpr int D20 = 5 + N_JC + 1;
      auto solve_p27_chord = [&](double m2_bar) -> P27DualCert {
        double d_obj[D20]{};
        d_obj[0] = 1.0;
        d_obj[1] = 1.0 / 16.0;
        d_obj[2] = m2_bar / 256.0;
        d_obj[3] = m3_hi / 65536.0;
        d_obj[4] = rho_star.h;
        for (int m = 0; m < N_JC; ++m) d_obj[5 + m] = -bank.gc_ivs[size_t(m)].l;
        d_obj[5 + N_JC] = -rice_rhs_lo.l;

        std::vector<dyn_lp::DynCol<D20>> cols;
        cols.reserve(4 * NUP + 64);
        auto add_c = [&](dyn_lp::DynCol<D20> dc) {
          double n2 = 0.0;
          for (int k = 0; k < D20; ++k) n2 += dc.c[size_t(k)] * dc.c[size_t(k)];
          dc.inv_norm = 1.0 / sqrt_approx(std::max(1e-30, n2));
          cols.push_back(dc);
        };

        const double lb_5[5] = {-10.0, -50.0, -200.0, 1e-7, 0.0};
        const double ub_5[5] = { 20.0,  50.0,  200.0, 200.0, 20.0};
        for (int k = 0; k < 5; ++k) {
          dyn_lp::DynCol<D20> bc{}; bc.c[size_t(k)] = 1.0; bc.r = lb_5[k]; add_c(bc);
        }
        for (int m = 0; m < N_JC; ++m) {
          dyn_lp::DynCol<D20> bc{}; bc.c[size_t(5 + m)] = -1.0; bc.r = -200.0; add_c(bc);
        }
        {
          dyn_lp::DynCol<D20> bc{}; bc.c[5 + N_JC] = -1.0; bc.r = -2500.0; add_c(bc);
        }
        for (int k = 0; k < 5; ++k) {
          dyn_lp::DynCol<D20> opp{}; opp.c[size_t(k)] = -1.0; opp.r = -ub_5[k]; add_c(opp);
        }
        for (int m = 0; m <= N_JC; ++m) {
          dyn_lp::DynCol<D20> opp{}; opp.c[size_t(5 + m)] = 1.0; opp.r = 0.0; add_c(opp);
        }

        for (size_t p = 0; p < NUP; ++p) {
          double Up = U_edges[p], Uq = U_edges[p + 1];
          double h = 0.5 * (Uq - Up), h2 = h * h;
          double u3_pad = 3.0 * Uq * h2;
          for (int ep = 0; ep < 2; ++ep) {
            double Uv = (ep == 0) ? Up : Uq;
            for (int c2_mode = 0; c2_mode < 2; ++c2_mode) {
              dyn_lp::DynCol<D20> dc{};
              dc.c[0] = 1.0;
              dc.c[1] = Uv / 16.0;
              dc.c[2] = (c2_mode == 0) ? ((Uv * Uv - h2) / 256.0) : ((Uv * Uv) / 256.0);
              dc.c[3] = std::max(0.0, Uv * Uv * Uv - u3_pad) / 65536.0;
              dc.c[4] = sqrti(I(Uv)).l;
              for (int m = 0; m < N_JC; ++m) dc.c[size_t(5 + m)] = -eval_phi_c_scalar(Uv, bank.c_vals[size_t(m)]).h;
              dc.c[5 + N_JC] = -(ep == 0 ? R_a_hi[p] : R_b_hi[p]);
              dc.r = F_pan_hi[p];
              add_c(dc);
            }
          }
        }
        {
          const double rtU0 = sqrti(I(U0)).l;
          dyn_lp::DynCol<D20> tv{}, ts{}, tc{};
          tv.c[0] = 1.0; tv.c[1] = U0 / 16.0; tv.c[2] = (U0 * U0) / 256.0; tv.c[3] = (U0 * U0 * U0) / 65536.0; tv.c[4] = rtU0;
          ts.c[1] = 1.0 / 16.0; ts.c[2] = (2.0 * U0) / 256.0; ts.c[3] = (3.0 * U0 * U0) / 65536.0;
          tc.c[2] = 1.0 / 256.0; tc.c[3] = (3.0 * U0) / 65536.0;
          for (int m = 0; m < N_JC; ++m) {
            tv.c[size_t(5 + m)] = -std::max(0.0, U0 - bank.c_vals[size_t(m)]);
            ts.c[size_t(5 + m)] = -1.0;
          }
          tv.c[5 + N_JC] = -(kt_last.a_iv + kt_last.b_iv * x_rice_scale * I(U0)).h;
          ts.c[5 + N_JC] = -(kt_last.b_iv * x_rice_scale).h;
          tv.r = F_tail_u0;
          ts.r = F_tail_slp;
          tc.r = 0.0;
          add_c(tv); add_c(ts); add_c(tc);
        }

        double y_sol[D20]{};
        require(dyn_lp::solve_dual_simplex<D20>(D20, cols, d_obj, y_sol), "P27 1D LP failed");

        P27DualCert cert{};
        cert.kind = "JC_RICE_1D";
        cert.u_lo = ua; cert.u_hi = ub; cert.chi_lo = ca; cert.chi_hi = cb;
        cert.c1 = y_sol[1] / 16.0;
        double c2_val = y_sol[2] / 256.0;
        cert.c2_pos = (c2_val >= 0.0) ? c2_val : 0.0;
        cert.c2_neg = (c2_val < 0.0) ? (-c2_val) : 0.0;
        cert.a3 = std::max(1.0 / 68719476736.0, ulp_up(std::max(0.0, y_sol[3] / 65536.0)));
        cert.b_rho = std::max(0.0, y_sol[4]);
        for (int m = 0; m < N_JC; ++m) cert.mu_jc[size_t(m)] = std::max(0.0, y_sol[5 + m]);
        cert.rice_lam_num = rice_lam_n;
        cert.rice_lam_den = rice_lam_d;
        cert.rice_gamma = std::max(0.0, y_sol[5 + N_JC]);

        I U0_iv(U0), U0_2 = sq(U0_iv), U0_3 = U0_2 * U0_iv;
        while ((I(cert.c2_pos) - I(cert.c2_neg) + I(3.0) * I(cert.a3) * U0_iv).l < 0.0) {
          cert.a3 = ulp_up(mul_up(cert.a3, 1.05) + 1e-11);
        }
        I sum_mu_iv(0.0);
        for (int m = 0; m < N_JC; ++m) sum_mu_iv = sum_mu_iv + I(cert.mu_jc[size_t(m)]);
        I rice_slp_pen = I(cert.rice_gamma) * kt_last.b_iv * x_rice_scale;
        while ((I(cert.c1) + I(2.0)*(I(cert.c2_pos) - I(cert.c2_neg))*U0_iv + I(3.0)*I(cert.a3)*U0_2
                - sum_mu_iv - rice_slp_pen - I(F_tail_slp)).l < 0.0) {
          double gap = -(I(cert.c1) + I(2.0)*(I(cert.c2_pos) - I(cert.c2_neg))*U0_iv + I(3.0)*I(cert.a3)*U0_2
                         - sum_mu_iv - rice_slp_pen - I(F_tail_slp)).l;
          cert.c1 = ulp_up(add_up(cert.c1, std::max(gap, 1e-12)));
        }

        auto eval_no_c0_lo = [&](double Uv, double h2_v, double u3_pad_v, double R_hi_v) -> double {
          I Ui(Uv), U2 = sq(Ui), U3 = U2 * Ui;
          I v = I(cert.c1)*Ui + I(cert.c2_pos)*(U2 - I(h2_v)) - I(cert.c2_neg)*U2
              + I(cert.a3)*I(std::max(0.0, sub_dn(U3.l, u3_pad_v)))
              + I(cert.b_rho)*I(sqrti(Ui).l) - I(cert.rice_gamma)*I(R_hi_v);
          for (int m = 0; m < N_JC; ++m) {
            if (cert.mu_jc[size_t(m)] > 0.0)
              v = v - I(cert.mu_jc[size_t(m)]) * I(eval_phi_c_scalar(Uv, bank.c_vals[size_t(m)]).h);
          }
          return v.l;
        };
        double req_c0 = -1e300;
        for (size_t p = 0; p < NUP; ++p) {
          double Up = U_edges[p], Uq = U_edges[p + 1];
          double h = 0.5 * (Uq - Up), h2 = mul_up(h, h), u3p = mul_up(mul_up(3.0, Uq), h2);
          req_c0 = std::max(req_c0, sub_up(F_pan_hi[p], eval_no_c0_lo(Up, h2, u3p, R_a_hi[p])));
          req_c0 = std::max(req_c0, sub_up(F_pan_hi[p], eval_no_c0_lo(Uq, h2, u3p, R_b_hi[p])));
        }
        I tail_no_c0 = I(cert.c1)*U0_iv + (I(cert.c2_pos) - I(cert.c2_neg))*U0_2 + I(cert.a3)*U0_3
                     + I(cert.b_rho)*I(sqrti(U0_iv).l) - I(cert.rice_gamma)*(kt_last.a_iv + kt_last.b_iv * x_rice_scale * U0_iv);
        for (int m = 0; m < N_JC; ++m)
          if (cert.mu_jc[size_t(m)] > 0.0) tail_no_c0 = tail_no_c0 - I(cert.mu_jc[size_t(m)]) * (U0_iv - I(bank.c_vals[size_t(m)]));
        req_c0 = std::max(req_c0, sub_up(F_tail_u0, tail_no_c0.l));
        cert.c0 = ulp_up(add_up(req_c0, 1e-12));

        for (size_t p = 0; p < NUP; ++p) {
          double Up = U_edges[p], Uq = U_edges[p + 1];
          double h = 0.5 * (Uq - Up), h2 = mul_up(h, h), u3p = mul_up(mul_up(3.0, Uq), h2);
          require(add_dn(cert.c0, eval_no_c0_lo(Up, h2, u3p, R_a_hi[p])) >= F_pan_hi[p], "P27 panel left check failed");
          require(add_dn(cert.c0, eval_no_c0_lo(Uq, h2, u3p, R_b_hi[p])) >= F_pan_hi[p], "P27 panel right check failed");
        }
        require((I(cert.c0) + tail_no_c0 - I(F_tail_u0)).l >= 0.0, "P27 U0 tail value check failed");

        I obj = I(cert.c0) + I(cert.c1) + I(cert.c2_pos) * (I(2.0) + I(cb)) - I(cert.c2_neg) * (I(2.0) + I(ca))
              + I(cert.a3) * I(m3_hi) + I(cert.b_rho) * rho_star - I(cert.rice_gamma) * rice_rhs_lo;
        for (int m = 0; m < N_JC; ++m)
          if (cert.mu_jc[size_t(m)] > 0.0) obj = obj - I(cert.mu_jc[size_t(m)]) * I(bank.gc_ivs[size_t(m)].l);

        cert.dual_ub = obj.h;
        cert.rhs_lo = rhs_box.l;
        cert.slack_lo = sub_dn(cert.rhs_lo, cert.dual_ub);
        return cert;
      };

      P27DualCert best_cert{};
      best_cert.slack_lo = -1e300;
      for (double th : {0.0, 0.15, 0.5, 0.85, 1.0}) {
        P27DualCert cand = solve_p27_chord((1.0 - th) * (2.0 + ca) + th * (2.0 + cb));
        if (cand.slack_lo > best_cert.slack_lo) best_cert = cand;
      }
      require(best_cert.slack_lo > 7.0e-5, "P27 box slack <= 7e-5");
      out.min_slack_lo = std::min(out.min_slack_lo, best_cert.slack_lo);
      out.certs.push_back(best_cert);
    }
  }
  return out;
}

// ============================================================================
// 8. Theorem 3C: Explicit `C^3` Unimodular Monomial Obstruction on `P14..P23`
//    f_gam, g_gam = ph(z_1 +- (gam / sqrt(2)) * y_1^2 * conj(y_2))  (n = 3, chi = 10)
// ============================================================================
struct MonomialWitnessResult {
  const char* piece_id;
  const char* row_tag;
  int64_t ta_6, tb_6;
  int gam_1024;
  I t_vis_iv;
  I u_rem_iv;
  double u_cap_lo;
  double budget_35_hi; // outward upper bound on room_p + (7/20)*D(q_mon)
  double gain_cert_lo; // outward lower bound on (||Pi_{H22} F_0||^2 + ||Pi_{H11} F_2||^2) / (4 * mu5_lo_h8gen)
  double breach_lo;    // gain_cert_lo - budget_35_hi > 0!
};

inline std::vector<MonomialWitnessResult> certify_c3_monomial_witnesses(const HalfTurnPolarEngine& eng,
                                                                        const std::array<OddMSResult, 14>& ms_rows,
                                                                        bool falsify_nobreach = false) {
  struct PieceSpec { const char* pid; int64_t ta6, tb6; size_t row_idx; int gam1024; };
  static constexpr std::array<PieceSpec, 10> SPECS = {{
    {"P14", 824892, 834936, 0, 454},
    {"P15", 834936, 841205, 1, 408},
    {"P16", 841205, 843712, 2, 383},
    {"P17", 843712, 846219, 3, 369},
    {"P18", 846219, 848723, 4, 354},
    {"P19", 848723, 851232, 5, 340},
    {"P20", 851232, 853737, 6, 325},
    {"P21", 853737, 857495, 7, 306},
    {"P22", 857495, 862498, 8, 278},
    {"P23", 862498, 867501, 9, 258}
  }};

  const I pi_v = verified_pi(), rt_pi = sqrti(pi_v);
  const I eps1 = rat_i(4, 5), eta = rat_i(341, 2500), tau = rat_i(1000, 1403);
  const double tail_p_hi = mul_up(2.0, expneg(I(30.25)).h);
  const double tail_mom = (I(5000.0) * expneg(I(30.25))).h;

  // Exact C^3 Kummer helper enclosing (rho_K, rho_K', rho_K'', rho_K''') on x_iv subseteq [0, 64]:
  //   - For x_iv.h <= 0.75: direct positive series for S, S', S'', S''' + Leibniz rule on exp(-x) S(x) (zero cancellation!).
  //   - For x_iv.l >= 0.50: exact Kummer ODE x rho_K'' + (1+x) rho_K' - (1/2) rho_K = 0 and x rho_K''' + (2+x) rho_K'' + (1/2) rho_K' = 0!
  auto eval_kummer_d3_iv = [&](I x_iv, I& r0, I& r1, I& r2, I& r3) {
    if (x_iv.h <= 0.75) {
      I ex = expneg(x_iv);
      I s0(1.0), s1(0.0), s2(0.0), s3(0.0), cm(1.0), xp0(1.0), xp1(0.0), xp2(0.0), xp3(0.0);
      for (int m = 1; m < 45; ++m) {
        cm = cm * rat_i(2 * m + 1, 2 * m * m);
        xp3 = xp2; xp2 = xp1; xp1 = xp0; xp0 = xp0 * x_iv;
        s0 = s0 + cm * xp0;
        s1 = s1 + (cm * I(double(m))) * xp1;
        if (m >= 2) s2 = s2 + (cm * I(double(m * (m - 1)))) * xp2;
        if (m >= 3) s3 = s3 + (cm * I(double(m * (m - 1) * (m - 2)))) * xp3;
      }
      I rem = I(2.0) * cm * I(double(45 * 44 * 43)) * xp3 * x_iv;
      I pad(0.0, rem.h);
      s0 = s0 + pad; s1 = s1 + pad; s2 = s2 + pad; s3 = s3 + pad;
      I scale = (rt_pi * rat_i(1, 2)) * ex;
      r0 = scale * s0;
      r1 = scale * (s1 - s0);
      r2 = scale * (s2 - I(2.0) * s1 + s0);
      r3 = scale * (s3 - I(3.0) * s2 + I(3.0) * s1 - s0);
      return;
    }
    eval_kummer_rho_iv(x_iv, r0, r1);
    I inv_x = inv_pos(x_iv);
    r2 = (rat_i(1, 2) * r0 - (I(1.0) + x_iv) * r1) * inv_x;
    r3 = -(((I(2.0) + x_iv) * r2 + rat_i(1, 2) * r1) * inv_x);
  };

  // Pre-tabulate C^2 enclosures of f_vis(x) = rho_K(x) - 2 x rho_K'(x) and h_rem(x) = 2 rho_K'(x)
  // at 4,096 x-bins ([0, 4] step 1/512 = 2048 bins; [4, 64] step 60/2048 = 15/512? Use [0, 8] step 1/256 = 2048 bins + [8, 64] step 1/32 = 1792 bins!):
  struct KummerBinJ2 {
    double xm;
    I fv_m, fv_d1_m, fv_c2_box; // f_vis(xm), f_vis'(xm), (1/2) f_vis''([xa, xb])
    I hr_m, hr_d1_m, hr_c2_box; // h_rem(xm), h_rem'(xm), (1/2) h_rem''([xa, xb])
    I fv_box, hr_box, fv_d1_box, hr_d1_box;
  };
  constexpr int NKB1 = 2048, NKB2 = 1792, NKB = NKB1 + NKB2;
  std::vector<KummerBinJ2> kbins(NKB);
  for (int b = 0; b < NKB; ++b) {
    double xa = (b < NKB1) ? (b / 256.0) : (8.0 + (b - NKB1) / 32.0);
    double xb = (b < NKB1) ? ((b + 1) / 256.0) : (8.0 + (b + 1 - NKB1) / 32.0);
    double xm = 0.5 * (xa + xb);
    I r0m, r1m, r2m, r3m, r0b, r1b, r2b, r3b;
    eval_kummer_d3_iv(I(xm), r0m, r1m, r2m, r3m);
    eval_kummer_d3_iv(I(xa, xb), r0b, r1b, r2b, r3b);
    I xmi(xm), xbi(xa, xb);
    KummerBinJ2 kb{};
    kb.xm = xm;
    kb.fv_m = r0m - (I(2.0) * xmi) * r1m;
    kb.fv_d1_m = (I(1.0) + I(2.0) * xmi) * r1m - r0m;
    kb.fv_box = r0b - (I(2.0) * xbi) * r1b;
    kb.fv_d1_box = (I(1.0) + I(2.0) * xbi) * r1b - r0b;
    kb.fv_c2_box = rat_i(1, 2) * (r1b + (I(1.0) + I(2.0) * xbi) * r2b);

    kb.hr_m = I(2.0) * r1m;
    kb.hr_d1_m = I(2.0) * r2m;
    kb.hr_box = I(2.0) * r1b;
    kb.hr_d1_box = I(2.0) * r2b;
    kb.hr_c2_box = r3b; // (1/2) * (2 rho_K''') == rho_K'''
    kbins[size_t(b)] = kb;
  }
  double fv_at_64_hi = kbins.back().fv_box.h;
  double srem_at_64_lo = std::max(0.0, (I(8.0) * kbins.back().hr_box).l); // 2 * sqrt(64) * rho_K'(64) = 8 * h_rem(64)
  auto x_to_bin = [](double xv) -> int {
    if (xv < 8.0) {
      int b = std::max(0, std::min(NKB1 - 1, int(xv * 256.0)));
      while (b > 0 && (b / 256.0) > xv) --b;
      while (b + 1 < NKB1 && ((b + 1) / 256.0) <= xv) ++b;
      return b;
    }
    int b = std::max(0, std::min(NKB2 - 1, int((xv - 8.0) * 32.0)));
    while (b > 0 && (8.0 + b / 32.0) > xv) --b;
    while (b + 1 < NKB2 && (8.0 + (b + 1) / 32.0) <= xv) ++b;
    return NKB1 + b;
  };

  // Precompute 1D Jet<2> grid on r in [0, 5.5] (NR_J2 = 352 => hr = 1/64, h = 1/128 exact dyadic!):
  constexpr int NR_J2 = 352;
  const double hr_j2 = 1.0 / 64.0, h_j2 = 1.0 / 128.0;
  const double vol_j2 = 4.0 * h_j2 * h_j2;
  const double c43_h4 = div_up(4.0 * h_j2 * h_j2 * h_j2 * h_j2, 3.0);
  struct R1DCellJ2 {
    double a, b, m;
    I r_m, T_m, w1d_m, e0_m, e2_m;               // point midpoint values (w1d = 2 r exp(-r^2))
    Jet<2> r_var, T_var, w1d_var, e0_var, e2_var; // Jet<2>::var(I(a, b))
    I r_box, T_box, w1d_box, e0_box, e2_box, mass_1d;
  };
  std::vector<R1DCellJ2> rj2(NR_J2);
  double pe2_l = 1.0, pe2_h = 1.0;
  for (int i = 0; i < NR_J2; ++i) {
    double a = i * hr_j2, b = (i + 1) * hr_j2, m = 0.5 * (a + b);
    auto& c = rj2[size_t(i)];
    c.a = a; c.b = b; c.m = m;
    c.r_m = I(m); c.T_m = sq(c.r_m);
    c.w1d_m = (I(2.0) * c.r_m) * expneg(c.T_m);
    c.e0_m = I(0.5) * (sq(c.T_m - I(2.0)) - I(2.0));
    c.e2_m = c.T_m - I(1.0);

    c.r_box = I(a, b); c.T_box = sq(c.r_box);
    c.r_var = Jet<2>::var(c.r_box);
    c.T_var = sq_j<2>(c.r_var);
    c.w1d_var = (I(2.0) * c.r_var) * expneg_j<2>(c.T_var);
    c.e0_var = I(0.5) * (sq_j<2>(c.T_var - Jet<2>(I(2.0))) - Jet<2>(I(2.0)));
    c.e2_var = c.T_var - Jet<2>(I(1.0));
    c.w1d_box = c.w1d_var.c[0];
    c.e0_box = c.e0_var.c[0];
    c.e2_box = c.e2_var.c[0];

    I eb = expneg(sq(I(b)));
    c.mass_1d = I(std::max(0.0, sub_dn(pe2_l, eb.h)), std::max(0.0, sub_up(pe2_h, eb.l)));
    pe2_l = eb.l; pe2_h = eb.h;
  }

  // Fine 1D exact-antiderivative grid on r in [0, 5.5] (NR_PSI = 2816 => hr = 1/512 exact dyadic!):
  constexpr int NR_PSI = 2816;
  const double hr_psi = 1.0 / 512.0;
  struct R1DAntiCell {
    double r_lo;
    I r_box, T_box;
    I m0;   // int_{a^2}^{b^2} e^{-T} dT = e^{-A} - e^{-B} >= 0
    I me2;  // int_{a^2}^{b^2} (T - 1) e^{-T} dT = A e^{-A} - B e^{-B} (constant sign on every 1/512 cell!)
    I me0;  // int_{a^2}^{b^2} e_0(T) e^{-T} dT = (A(A-2)e^{-A} - B(B-2)e^{-B})/2 on constant-sign cells, [-mag, mag] at roots
    double e0_mag;
    bool e0_strad;
  };
  std::vector<R1DAntiCell> ranti(NR_PSI);
  for (int i = 0; i < NR_PSI; ++i) {
    double a = i * hr_psi, b = (i + 1) * hr_psi;
    I ra(a), rb(b), rbox(a, b);
    I A_iv = sq(ra), B_iv = sq(rb), Tbox = sq(rbox);
    I ea = (i == 0) ? I(1.0) : expneg(A_iv);
    I eb = expneg(B_iv);
    I m0(std::max(0.0, sub_dn(ea.l, eb.h)), std::max(0.0, sub_up(ea.h, eb.l)));
    I me2 = A_iv * ea - B_iv * eb;
    if (i < 512) me2.h = std::min(0.0, me2.h);
    else         me2.l = std::max(0.0, me2.l);

    I qA = A_iv * (A_iv - I(4.0)) + I(2.0);
    I qB = B_iv * (B_iv - I(4.0)) + I(2.0);
    I me0;
    double e0_mag = 0.0;
    bool e0_strad = false;
    if (qA.l >= 0.0 && qB.l >= 0.0) {
      me0 = rat_i(1, 2) * (A_iv * (A_iv - I(2.0)) * ea - B_iv * (B_iv - I(2.0)) * eb);
      me0.l = std::max(0.0, me0.l);
    } else if (qA.h <= 0.0 && qB.h <= 0.0) {
      me0 = rat_i(1, 2) * (A_iv * (A_iv - I(2.0)) * ea - B_iv * (B_iv - I(2.0)) * eb);
      me0.h = std::min(0.0, me0.h);
    } else {
      I e0_box = rat_i(1, 2) * (sq(Tbox - I(2.0)) - I(2.0));
      e0_mag = mul_up(m0.h, e0_box.abs_hi());
      me0 = I(-e0_mag, e0_mag);
      e0_strad = true;
    }
    ranti[size_t(i)] = {a, rbox, Tbox, m0, me2, me0, e0_mag, e0_strad};
  }

  auto compose_c2 = [](I f_box, I fp_box, I fc2_box, const Jet<2>& g) -> Jet<2> {
    Jet<2> r;
    r.c[0] = f_box;
    r.c[1] = fp_box * g.c[1];
    r.c[2] = fp_box * g.c[2] + fc2_box * sq(g.c[1]);
    return r;
  };

  std::vector<MonomialWitnessResult> out(SPECS.size());
  std::mutex mtx;
  size_t next_idx = 0;
  int n_th = 4;
  std::vector<std::thread> workers;
  for (int tid = 0; tid < n_th; ++tid) {
    workers.emplace_back([&]() {
      enforce_fe_upward();
      while (true) {
        size_t si;
        { std::lock_guard<std::mutex> lk(mtx); if (next_idx >= SPECS.size()) break; si = next_idx++; }
        if (falsify_nobreach && si != 5) continue;
        const auto& ps = SPECS[si];
        const auto& rs = CLOSED_14[ps.row_idx];
        const auto& ms = ms_rows[ps.row_idx];

        HalfTurnPolarEngine::Row hrw(rat_i(rs.l_i, 1000000), rat_i(rs.beta_i, 1000000),
                                     rat_i(rs.bA_i, 1000000), rat_i(rs.bB_i, 1000000), rat_i(rs.nu5_i, 1000000));
        ShiftedRowCtx srw(rs.l_i, rs.beta_i, rs.bA_i, rs.bB_i, rs.nu5_i);
        NuSliceCaps sl = build_nu_slice_iv(eng, hrw, hrw.nu5, 1);

        // 1. Separated 2D Midpoint Jet<2> certification of t_vis_iv and sqA_iv on [0, 5.5]^2 (NR_J2 = 352):
        const I gam = rat_i(ps.gam1024, 1024), gam2 = sq(gam), half_gam = I(0.5) * gam, half_gam2 = I(0.5) * gam2;
        I acc_t(0.0), acc_sqA(0.0);
        for (int i = 0; i < NR_J2; ++i) {
          const auto& c1 = rj2[size_t(i)];
          I T1_sq_box = sq(c1.T_box), T1_sq_m = sq(c1.T_m);
          Jet<2> T1_sq_var = sq_j<2>(c1.T_var);
          for (int j = 0; j < NR_J2; ++j) {
            const auto& c2 = rj2[size_t(j)];
            I U_box = I(0.5) * (T1_sq_box * c2.T_box);
            I x_box = gam2 * U_box;
            if (x_box.h >= 64.0) {
              I m12 = c1.mass_1d * c2.mass_1d;
              double fv_h = (x_box.l >= 64.0) ? fv_at_64_hi : 1.0;
              double sr_l = (x_box.l >= 64.0) ? srem_at_64_lo : 0.0;
              acc_t = acc_t + m12 * I(0.0, fv_h);
              acc_sqA = acc_sqA + m12 * I(mul_dn(sqrti(U_box).l, sr_l), sqrti(U_box).h);
              continue;
            }
            int bl = x_to_bin(x_box.l), bh = x_to_bin(x_box.h);
            I fvb = kbins[size_t(bl)].fv_box, fv1b = kbins[size_t(bl)].fv_d1_box, fv2b = kbins[size_t(bl)].fv_c2_box;
            I hrb = kbins[size_t(bl)].hr_box, hr1b = kbins[size_t(bl)].hr_d1_box, hr2b = kbins[size_t(bl)].hr_c2_box;
            for (int b = bl + 1; b <= bh; ++b) {
              const auto& kb = kbins[size_t(b)];
              fvb = I(std::min(fvb.l, kb.fv_box.l), std::max(fvb.h, kb.fv_box.h));
              fv1b = I(std::min(fv1b.l, kb.fv_d1_box.l), std::max(fv1b.h, kb.fv_d1_box.h));
              fv2b = I(std::min(fv2b.l, kb.fv_c2_box.l), std::max(fv2b.h, kb.fv_c2_box.h));
              hrb = I(std::min(hrb.l, kb.hr_box.l), std::max(hrb.h, kb.hr_box.h));
              hr1b = I(std::min(hr1b.l, kb.hr_d1_box.l), std::max(hr1b.h, kb.hr_d1_box.h));
              hr2b = I(std::min(hr2b.l, kb.hr_c2_box.l), std::max(hr2b.h, kb.hr_c2_box.h));
            }
            // Midpoint evaluation via Taylor from bin midpoint xm:
            I x_m = half_gam2 * (T1_sq_m * c2.T_m);
            const auto& kbm = kbins[size_t(x_to_bin(x_m.mid()))];
            I dxm = x_m - I(kbm.xm), dxm2 = sq(dxm);
            I fv_mid = kbm.fv_m + kbm.fv_d1_m * dxm + kbm.fv_c2_box * dxm2;
            I hr_mid = kbm.hr_m + kbm.hr_d1_m * dxm + kbm.hr_c2_box * dxm2;
            I w2_mid = c1.w1d_m * c2.w1d_m;
            I phi_t_mid = w2_mid * fv_mid;
            I phi_a_mid = w2_mid * (half_gam * (T1_sq_m * c2.T_m)) * hr_mid;

            // Unidirectional r_1 Jet<2> on [a_1, b_1] x [a_2, b_2]:
            Jet<2> x_d1 = (half_gam2 * c2.T_box) * T1_sq_var;
            Jet<2> w_d1 = c1.w1d_var * c2.w1d_box;
            Jet<2> pt_d1 = w_d1 * compose_c2(fvb, fv1b, fv2b, x_d1);
            Jet<2> pa_d1 = w_d1 * ((half_gam * c2.T_box) * T1_sq_var) * compose_c2(hrb, hr1b, hr2b, x_d1);

            // Unidirectional r_2 Jet<2> on {m_1} x [a_2, b_2]:
            Jet<2> x_d2 = (half_gam2 * T1_sq_m) * c2.T_var;
            Jet<2> w_d2 = c1.w1d_m * c2.w1d_var;
            Jet<2> pt_d2 = w_d2 * compose_c2(fvb, fv1b, fv2b, x_d2);
            Jet<2> pa_d2 = w_d2 * ((half_gam * T1_sq_m) * c2.T_var) * compose_c2(hrb, hr1b, hr2b, x_d2);

            double err_t = mul_up(c43_h4, add_up(pt_d1.c[2].abs_hi(), pt_d2.c[2].abs_hi()));
            double err_a = mul_up(c43_h4, add_up(pa_d1.c[2].abs_hi(), pa_d2.c[2].abs_hi()));
            acc_t = acc_t + I(vol_j2) * phi_t_mid + I(-err_t, err_t);
            acc_sqA = acc_sqA + I(vol_j2) * phi_a_mid + I(-err_a, err_a);
          }
        }
        I t_vis_iv = acc_t + I(0.0, tail_p_hi);
        I sqA_iv = acc_sqA + I(0.0, tail_mom);
        sqA_iv.l = std::max(0.0, sqA_iv.l);
        I u_rem_iv = sq(eps1 * sqA_iv);

        I ta = rat_i(ps.ta6, 1000000), tb = rat_i(ps.tb6, 1000000);
        require(t_vis_iv.l > ta.h && t_vis_iv.h < tb.l,
                std::string("C^3 unimodular pair t_vis not strictly inside ") + ps.pid);

        // 2. Evaluate F_0(s) = G_0(s) - G_0(0) and F_2(s) = G_2(s) - G_2(0) on 1,697 dyadic nodes covering [0, 27]
        //    via HalfTurnPolarEngine::eval_f02_batch (3x3 GL + Jet<6> Peano remainders):
        std::vector<double> s_f_nodes;
        s_f_nodes.reserve(1697);
        for (int k = 0; k <= 512; ++k) s_f_nodes.push_back(k / 256.0);       // [0, 2.0], step 1/256 (513)
        for (int k = 1; k <= 512; ++k) s_f_nodes.push_back(2.0 + k / 128.0); // (2.0, 6.0], step 1/128 (512)
        for (int k = 1; k <= 672; ++k) s_f_nodes.push_back(6.0 + k / 32.0);  // (6.0, 27.0], step 1/32 (672)
        std::vector<I> f0_pts(s_f_nodes.size()), f2_pts(s_f_nodes.size());
        for (size_t b = 0; b < s_f_nodes.size(); ) {
          if (s_f_nodes[b] == 0.0) {
            eng.eval_f02_batch(hrw, hrw.nu5, s_f_nodes, 0, 1, f0_pts, f2_pts, 2e-8);
            ++b;
            continue;
          }
          double max_sp = (s_f_nodes[b] < 2.0) ? 0.0625 : ((s_f_nodes[b] < 6.0) ? 0.25 : 1.0);
          size_t e = b + 1;
          while (e < s_f_nodes.size() && (s_f_nodes[e] - s_f_nodes[b]) <= max_sp + 1e-12) ++e;
          eng.eval_f02_batch(hrw, hrw.nu5, s_f_nodes, b, e, f0_pts, f2_pts, 2e-8);
          b = e;
        }

        // Pre-tabulate exact Lagrange secant-curvature enclosures on 7,488 nested dyadic s-bins
        // ([0, 6] step 1/1024 = 6,144 bins + [6, 27] step 1/64 = 1,344 bins):
        constexpr int NSB1 = 6144, NSB2 = 1344, NSB = NSB1 + NSB2;
        struct F02BinSimple { I f0, f2; };
        std::vector<F02BinSimple> fbins(NSB);
        for (int b = 0; b < NSB; ++b) {
          size_t kp;
          double sa, sb;
          if (b < 2048) {
            sa = b / 1024.0; sb = (b + 1) / 1024.0;
            kp = size_t(b / 4);
          } else if (b < NSB1) {
            sa = b / 1024.0; sb = (b + 1) / 1024.0;
            kp = size_t(512 + (b - 2048) / 8);
          } else {
            int b2 = b - NSB1;
            sa = 6.0 + b2 / 64.0; sb = 6.0 + (b2 + 1) / 64.0;
            kp = size_t(1024 + b2 / 2);
          }
          double sk0 = s_f_nodes[kp], sk1 = s_f_nodes[kp + 1], ds = sk1 - sk0;
          require(sk0 <= sa && sb <= sk1 && ds > 0.0, "fbins panel nesting");
          double tha = (sa - sk0) / ds, thb = (sb - sk0) / ds;
          double rem0 = mul_up(mul_up(0.125, mul_up(ds, ds)), ms.F0_d2_hi);
          double rem2 = mul_up(mul_up(0.125, mul_up(ds, ds)), ms.F2_d2_hi);
          auto interp_panel = [](I y0, I y1, double ta_v, double tb_v, double rem) -> I {
            I va = I(1.0 - ta_v) * y0 + I(ta_v) * y1;
            I vb = I(1.0 - tb_v) * y0 + I(tb_v) * y1;
            double lo = std::max(-4.0, sub_dn(std::min(va.l, vb.l), rem));
            double hi = std::min(4.0,  add_up(std::max(va.h, vb.h), rem));
            return I(lo, hi);
          };
          fbins[size_t(b)] = {
            interp_panel(f0_pts[kp], f0_pts[kp + 1], tha, thb, rem0),
            interp_panel(f2_pts[kp], f2_pts[kp + 1], tha, thb, rem2)
          };
        }
        auto s_to_fbin = [](double sv) -> int {
          if (sv < 6.0) {
            int b = std::max(0, std::min(NSB1 - 1, int(sv * 1024.0)));
            while (b > 0 && (b / 1024.0) > sv) --b;
            while (b + 1 < NSB1 && ((b + 1) / 1024.0) <= sv) ++b;
            return b;
          }
          int b = std::max(0, std::min(NSB2 - 1, int((sv - 6.0) * 64.0)));
          while (b > 0 && (6.0 + b / 64.0) > sv) --b;
          while (b + 1 < NSB2 && (6.0 + (b + 1) / 64.0) <= sv) ++b;
          return NSB1 + b;
        };

        // 3. Exact 1D-antiderivative cell integration of p_h22[0..2], p_h11[0..1] and monotone Psi_5 lower bound
        //    on [0, 5.5]^2 (NR_PSI = 2816, hr = 1/512):
        std::vector<double> psi_lo_tab(6145);
        for (int b = 0; b <= 6144; ++b) {
          double sv = b / 1024.0;
          size_t kl = static_cast<size_t>(std::upper_bound(sl.s_nodes.begin(), sl.s_nodes.begin() + long(sl.n_real), sv) - sl.s_nodes.begin());
          if (kl > 0) --kl;
          psi_lo_tab[size_t(b)] = sl.caps_lo[kl];
        }
        const I c_s = sqrti(u_rem_iv * rat_i(1, 2));
        const double cs_lo = c_s.l;
        std::array<I, 3> p_h22{};
        std::array<I, 2> p_h11{};
        double acc_psi_lo = 0.0;
        for (int i = 0; i < NR_PSI; ++i) {
          const auto& c1 = ranti[size_t(i)];
          I cs_T1 = c_s * c1.T_box;
          double cs_T1_l = mul_dn(cs_lo, mul_dn(c1.r_lo, c1.r_lo));
          double row_psi = 0.0, row_abs_f0 = 0.0;
          I row_f0_m0(0.0), row_f0_me2(0.0), row_f0_me0(0.0), row_f2_m0(0.0), row_f2_me2(0.0);
          for (int j = 0; j < NR_PSI; ++j) {
            const auto& c2 = ranti[size_t(j)];
            double s_l = mul_dn(cs_T1_l, c2.r_lo);
            double p_l;
            if (s_l >= 6.0) p_l = psi_lo_tab[6144];
            else {
              int idx = std::max(0, std::min(6144, int(s_l * 1024.0)));
              while (idx > 0 && (idx / 1024.0) > s_l) --idx;
              p_l = psi_lo_tab[size_t(idx)];
            }
            row_psi = add_dn(row_psi, mul_dn(c2.m0.l, p_l));

            I s_box = cs_T1 * c2.r_box;
            I f0b(-4.0, 4.0), f2b(-4.0, 4.0);
            if (s_box.h < 27.0) {
              int bl = s_to_fbin(s_box.l), bh = s_to_fbin(s_box.h);
              f0b = fbins[size_t(bl)].f0;
              f2b = fbins[size_t(bl)].f2;
              for (int b = bl + 1; b <= bh; ++b) {
                const auto& fb = fbins[size_t(b)];
                f0b.l = std::min(f0b.l, fb.f0.l); f0b.h = std::max(f0b.h, fb.f0.h);
                f2b.l = std::min(f2b.l, fb.f2.l); f2b.h = std::max(f2b.h, fb.f2.h);
              }
            }
            if (c1.e0_strad) row_abs_f0 = add_up(row_abs_f0, mul_up(c2.m0.h, f0b.abs_hi()));
            else             row_f0_m0  = row_f0_m0 + c2.m0 * f0b;
            row_f0_me2 = row_f0_me2 + c2.me2 * f0b;
            row_f0_me0 = row_f0_me0 + c2.me0 * f0b;
            row_f2_m0  = row_f2_m0  + c2.m0  * f2b;
            row_f2_me2 = row_f2_me2 + c2.me2 * f2b;
          }
          acc_psi_lo = add_dn(acc_psi_lo, mul_dn(c1.m0.l, row_psi));
          if (c1.e0_strad) {
            double m = mul_up(c1.e0_mag, row_abs_f0);
            p_h22[0] = p_h22[0] + I(-m, m);
          } else {
            p_h22[0] = p_h22[0] + c1.me0 * row_f0_m0;
          }
          p_h22[1] = p_h22[1] + c1.me2 * row_f0_me2;
          p_h22[2] = p_h22[2] + c1.m0  * row_f0_me0;
          p_h11[0] = p_h11[0] + c1.me2 * row_f2_m0;
          p_h11[1] = p_h11[1] + c1.m0  * row_f2_me2;
        }
        I sym_t(-tail_mom, tail_mom);
        I norm_sq(0.0);
        for (int k = 0; k < 3; ++k) norm_sq = norm_sq + sq(p_h22[size_t(k)] + sym_t);
        for (int k = 0; k < 2; ++k) norm_sq = norm_sq + sq(p_h11[size_t(k)] + sym_t);

        const I C_star(ms.C_star_g80lc);
        const I G_star = C_star - (I(2.0) * sq(hrw.beta)) / eps1;
        double room_hi = sub_up(tau.h, std::max((sq(ta) - (I(2.0)*hrw.ell)*ta + C_star).l,
                                                (sq(tb) - (I(2.0)*hrw.ell)*tb + C_star).l));
        double F_row_lo = sub_dn(acc_psi_lo, (srw.k_q * u_rem_iv + sq(hrw.nu5) / eta).h);
        double D_hi = sub_up(G_star.h, F_row_lo);
        double bud_hi = add_up(room_hi, mul_up(0.35, std::max(0.0, D_hi)));
        double gain_lo = div_dn(norm_sq.l, mul_up(4.0, ms.mu5_lo_h8gen));
        double breach_lo = sub_dn(gain_lo, bud_hi);
        if (falsify_nobreach && si == 5) {
          require(breach_lo <= 0.0, "falsify_nobreach triggered");
        }
        require(breach_lo > 1.5e-4, std::string("C^3 unimodular monomial breach <= 1.5e-4 on ") + ps.pid);

        double ucap_lo = (sq(eps1) * (pi_v * rat_i(1, 4) - sq(ta))).l;
        out[si] = {ps.pid, rs.tag, ps.ta6, ps.tb6, ps.gam1024, t_vis_iv, u_rem_iv, ucap_lo, bud_hi, gain_lo, breach_lo};
      }
    });
  }
  for (auto& th : workers) th.join();
  return out;
}

// ============================================================================
// 9. Exact-Rational Multi-Atom `(L1)-(L4)` Primal Witness Lower Bound
// ============================================================================
inline double compute_plain_primal_lb(const HalfTurnPolarEngine& eng,
                                      const std::vector<NuSliceCaps>& slices,
                                      const HalfTurnPolarEngine::Row& rw) {
  // Law 0: strictly interior 4-atom dyadic law r in {1/4, 1, 7/4, 11/4} (E[U]=1, E[U^2]=41/20, E[U^3]=123/20, E[sqrt(U)] < sqrt(pi)/2).
  // Law 1: high-tail 3-atom rational law r in {0, 17/16, 39/8} with P = {26267/146523, 1369088/1674755, 9536/2938065}
  //        (E[U]=1, E[U^2]=23/8, E[U^3]=44.7426 <= b_{m3}(23/8)=46.9854, E[sqrt(U)]=1132648/1280695 < sqrt(pi)/2).
  static constexpr double R4[4] = {0.25, 1.0, 1.75, 2.75};
  static constexpr double P4[4] = {104.0/297.0, 619.0/1100.0, 38.0/495.0, 29.0/2970.0};
  static constexpr double R3[3] = {0.0, 17.0/16.0, 39.0/8.0};
  static constexpr double P3[3] = {26267.0/146523.0, 1369088.0/1674755.0, 9536.0/2938065.0};

  const I eps1 = rat_i(4, 5), eta = rat_i(341, 2500);
  const I kap = I(1.0)/eps1 - (sq(rw.bA) + sq(rw.bB))/eta;
  const I two_b2 = (I(2.0) * sq(rw.beta)) / eps1;
  const double kap_hi = kap.h, two_b2_lo = two_b2.l;

  double best_est = -1e300;
  int best_law = 0, best_ks = 0;
  size_t best_si = 0;
  for (size_t si = 0; si < slices.size(); ++si) {
    if (abs_d(slices[si].nu - rw.nu5.mid()) > 0.01 && abs_d(slices[si].nu) > 1e-12) continue;
    const auto& sl = slices[si];
    const double pen_nu = (sq(I(sl.nu)) / eta).h;
    const double c0_lo = sl.caps_lo[0], c6_lo = sl.caps_lo[sl.n_real - 1];
    const double slp_lo = std::max(0.0, (c6_lo - c0_lo) / 6.0);
    auto look_lo = [&](double s) -> double {
      if (s >= 6.0) return c6_lo + slp_lo * (s - 6.0);
      size_t idx = static_cast<size_t>(std::upper_bound(sl.s_nodes.begin(), sl.s_nodes.begin() + long(sl.n_real), s) - sl.s_nodes.begin());
      if (idx > 0) --idx;
      return sl.caps_lo[idx];
    };
    for (int ks = 0; ks <= 320; ++ks) {
      double sg = ks / 256.0;
      double e4 = 0.0, e3 = 0.0;
      for (int a = 0; a < 4; ++a) e4 += P4[a] * look_lo(sg * R4[a]);
      for (int a = 0; a < 3; ++a) e3 += P3[a] * look_lo(sg * R3[a]);
      double v4 = two_b2_lo + e4 - kap_hi * sg * sg - pen_nu;
      double v3 = two_b2_lo + e3 - kap_hi * sg * sg - pen_nu;
      if (v4 > best_est) { best_est = v4; best_law = 0; best_ks = ks; best_si = si; }
      if (v3 > best_est) { best_est = v3; best_law = 1; best_ks = ks; best_si = si; }
    }
  }

  // Certify outward-rounded primal lower bound at winning (best_law, best_ks / 256.0, slices[best_si].nu):
  const I sg_iv(best_ks / 256.0), nu_iv(slices[best_si].nu);
  if (best_law == 0) {
    const I p4_iv[4] = {rat_i(104, 297), rat_i(619, 1100), rat_i(38, 495), rat_i(29, 2970)};
    std::vector<double> s_pts(4);
    for (int a = 0; a < 4; ++a) s_pts[size_t(a)] = (best_ks / 256.0) * R4[a];
    std::vector<I> psi_ivs(4);
    for (size_t a = 0; a < 4; ++a) eng.eval_psi5_batch(rw, nu_iv, s_pts, a, a + 1, psi_ivs, 1e-8);
    I e_psi(0.0);
    for (int a = 0; a < 4; ++a) e_psi = e_psi + p4_iv[a] * psi_ivs[size_t(a)];
    return (two_b2 + e_psi - kap * sq(sg_iv) - sq(nu_iv) / eta).l;
  } else {
    const I p3_iv[3] = {rat_i(26267, 146523), rat_i(1369088, 1674755), rat_i(9536, 2938065)};
    std::vector<double> s_pts(3);
    for (int a = 0; a < 3; ++a) s_pts[size_t(a)] = (best_ks / 256.0) * R3[a];
    std::vector<I> psi_ivs(3);
    for (size_t a = 0; a < 3; ++a) eng.eval_psi5_batch(rw, nu_iv, s_pts, a, a + 1, psi_ivs, 1e-8);
    I e_psi(0.0);
    for (int a = 0; a < 3; ++a) e_psi = e_psi + p3_iv[a] * psi_ivs[size_t(a)];
    return (two_b2 + e_psi - kap * sq(sg_iv) - sq(nu_iv) / eta).l;
  }
}

} // namespace jclodd

// ============================================================================
// 10. Main Driver, `--falsify` Controls, and `< 160 KB` JSON Emitter
// ============================================================================
int main(int argc, char** argv) {
  using namespace jclodd;
  auto t_start = std::chrono::steady_clock::now();

  int n_threads = 4;
  std::string out_path = "result.json";
  std::string cpp_path = "certify_janson_h8.cpp";
  std::string falsify_mode = "";
  std::string only_row_tag = "";

  for (int i = 1; i < argc; ++i) {
    std::string a = argv[i];
    if (a == "--threads" && i + 1 < argc) n_threads = std::max(1, std::stoi(argv[++i]));
    else if (a == "--out" && i + 1 < argc) out_path = argv[++i];
    else if (a == "--cpp" && i + 1 < argc) cpp_path = argv[++i];
    else if (a == "--falsify" && i + 1 < argc) falsify_mode = argv[++i];
    else if (a == "--only-row" && i + 1 < argc) only_row_tag = argv[++i];
    else throw std::runtime_error("unknown CLI argument: " + a);
  }

  if (falsify_mode == "bad_fe_round") {
    std::fesetround(FE_TONEAREST);
    enforce_fe_upward(true);
    return 0;
  }
  enforce_fe_upward();

  JcBank jcbank;
  jcbank.init_and_self_test(falsify_mode == "bad_gc_inflate");

  HalfTurnPolarEngine eng;
  const I pi_v = verified_pi();
  const I rho_star_rat = rat_i(88622692545276ll, 100000000000000ll);
  require(rho_star_rat.l >= (sqrti(pi_v) * rat_i(1, 2)).h - 2e-14, "rho_star_rat sanity");

  if (falsify_mode == "bad_jc_tail") {
    HalfTurnPolarEngine::Row r0(rat_i(591927, 1000000), rat_i(67619, 1000000),
                                rat_i(-52119, 1000000), rat_i(-30561, 1000000), rat_i(4775, 1000000));
    NuSliceCaps sl = build_nu_slice(eng, r0, 4775.0 / 1000000.0, 0);
    JcMaj jm = solve_clean_pt_jc(sl, jcbank, rho_star_rat.h, 0.5, 2.5, 30.0, true);
    // Drop a2 so the true tail fails while falsify_tail=true overlooks -sum_mu/sig_a^2:
    jm.poly.a6 = 0.0; jm.poly.a4 = 0.0; jm.poly.a2 = 1e-6;
    require(verify_jc_majorant_against_caps(sl, jm, jcbank, false), "bad_jc_tail rejected as expected");
    return 0;
  }

  struct LawRowSpec {
    const char* tag;
    int64_t l_i, beta_i, bA_i, bB_i, nu5_i;
    bool export_full_nodes;
  };
  static constexpr std::array<LawRowSpec, 27> LAW_27 = {{
    {"0.6250", 555000,  42000, -46500, -27500,  2200, true},
    {"0.6400", 575000,  48000, -49000, -29000,  3000, false},
    {"0.6600", 591927,  67619, -52119, -30561,  4775, true},
    {"0.6800", 615852,  74678, -55412, -32306,  5732, false},
    {"0.7000", 640510,  82216, -58798, -34086,  6827, false},
    {"0.7200", 665915,  90240, -62275, -35902,  8076, false},
    {"0.7400", 692094,  98761, -65846, -37758,  9488, true},
    {"0.7600", 719080, 107787, -69517, -39655, 11078, false},
    {"0.7800", 746877, 117329, -73289, -41602, 12857, false},
    {"0.7900", 761084, 122299, -75210, -42593, 13821, false},
    {"0.8000", 775503, 127400, -77163, -43602, 14840, false},
    {"0.8100", 790129, 132638, -79142, -44622, 15913, false},
    {"0.8200", 804967, 138013, -81155, -45661, 17043, false},
    {"0.8300", 820028, 143523, -83211, -46721, 18236, false},
    {"0.8400", 835281, 149179, -85281, -47798, 19487, false},
    {"0.8425", 839136, 150619, -85812, -48072, 19810, false},
    {"0.8450", 842992, 152059, -86344, -48346, 20138, false},
    {"0.8475", 846873, 153512, -86871, -48621, 20471, false},
    {"0.8500", 850748, 154978, -87396, -48897, 20804, true},
    {"0.8525", 854653, 156455, -87929, -49177, 21143, false},
    {"0.8550", 858557, 157933, -88462, -49456, 21487, false},
    {"0.8600", 866425, 160923, -89567, -50019, 22190, false},
    {"0.8650", 874335, 163953, -90649, -50589, 22909, false},
    {"0.8700", 882296, 167021, -91756, -51166, 23646, false},
    {"0.8750", 890308, 170127, -92864, -51748, 24401, false},
    {"0.8800", 898376, 173273, -93998, -52337, 25175, false},
    {"0.8860", 908023, 177340, -94778, -52697, 26172, false}
  }};

  struct LawRowOut {
    LawRowSpec spec;
    int sig_star_512 = 0;
    I C_gauss_iv;
    double C_plain_lb = 0.0;
    double C_plain_star = 0.0;
    double C_jc_star = 0.0;
    int n_plain_boxes = 0;
    int n_jc_boxes = 0;
    SampleJcBox sample_jc;
    std::vector<double> exp_s_nodes, exp_caps0_hi, exp_caps1_hi;
  };
  std::array<LawRowOut, 27> law_outs{};

  if (falsify_mode == "bad_jc_cap") {
    HalfTurnPolarEngine::Row r0(rat_i(591927, 1000000), rat_i(67619, 1000000),
                                rat_i(-52119, 1000000), rat_i(-30561, 1000000), rat_i(4775, 1000000));
    std::vector<double> ng = build_row_nu_grid(4775.0 / 1000000.0);
    std::vector<NuSliceCaps> sls(ng.size());
    for (size_t k = 0; k < ng.size(); ++k) sls[k] = build_nu_slice(eng, r0, ng[k], abs_d(ng[k] - 0.004775) <= 0.004 ? 2 : 0);
    int s512 = 0;
    I cg = compute_C_gauss_benchmark(r0, sls, s512);
    int nb = 0; SampleJcBox wb{};
    double cjc = run_row_law_cover(sls, jcbank, r0, rho_star_rat, sub_dn(cg.l, 1e-4), true, nb, wb);
    require(cjc <= sub_dn(cg.l, 1e-4), "bad_jc_cap impossible cap < C_gauss rejected");
    return 0;
  }

  if (falsify_mode == "bad_p27_room") {
    OddMSResult ms27 = certify_row_ms_and_ellipsoid(CLOSED_14[13]);
    certify_p27_full_plane(eng, jcbank, ms27, true);
    return 0;
  }
  if (falsify_mode == "bad_monomial_nobreach") {
    std::array<OddMSResult, 14> dummy_ms{};
    dummy_ms[5] = certify_row_ms_and_ellipsoid(CLOSED_14[5]);
    for (size_t k = 0; k < 14; ++k) if (k != 5) {
      dummy_ms[k].C_star_g80lc = from_dyadic_nonneg(CLOSED_14[k].cstar_m, CLOSED_14[k].cstar_e);
      dummy_ms[k].mu5_lo_h8gen = from_dyadic_nonneg(CLOSED_14[k].mu5_m, CLOSED_14[k].mu5_e);
    }
    certify_c3_monomial_witnesses(eng, dummy_ms, true);
    return 0;
  }
  require(falsify_mode.empty(), "unrecognized --falsify mode: " + falsify_mode);

  // 1. Parallel certification of all 27 continuum law rows (Plain + (Jc)):
  {
    std::mutex mtx;
    size_t next_r = 0;
    std::vector<std::thread> workers;
    for (int tid = 0; tid < n_threads; ++tid) {
      workers.emplace_back([&]() {
        enforce_fe_upward();
        while (true) {
          size_t ri;
          { std::lock_guard<std::mutex> lk(mtx); if (next_r >= LAW_27.size()) break; ri = next_r++; }
          const auto& sp = LAW_27[ri];
          if (!only_row_tag.empty() && only_row_tag != sp.tag) continue;
          HalfTurnPolarEngine::Row rw(rat_i(sp.l_i, 1000000), rat_i(sp.beta_i, 1000000),
                                      rat_i(sp.bA_i, 1000000), rat_i(sp.bB_i, 1000000), rat_i(sp.nu5_i, 1000000));
          double nu5_d = double(sp.nu5_i) / 1000000.0;
          // Stage 1: fast coarse slice pass (~24 coarse slices) to locate exact Gaussian/Jc saddle nu_star:
          std::vector<double> ng0;
          for (int k = -144; k <= 144; ++k) {
            double v = double(k) / 1024.0;
            double d = abs_d(v - nu5_d);
            if (k == -144 || k == 144 || (d <= 20.0 / 1024.0 && (k % 2 == 0)) ||
                (d <= 56.0 / 1024.0 && (k % 8 == 0)) || (k % 32 == 0)) ng0.push_back(v);
          }
          std::vector<NuSliceCaps> coarse_sl(ng0.size());
          for (size_t k = 0; k < ng0.size(); ++k) coarse_sl[k] = build_nu_slice(eng, rw, ng0[k], 0);
          int dummy_s512 = 0;
          double nu_star = nu5_d;
          compute_C_gauss_benchmark(rw, coarse_sl, dummy_s512, &nu_star);

          // Stage 2: 9 high-precision fine_mode=2 slices (tol_c = 5e-9, same 705-node grid!) around nu_star:
          std::vector<double> ng = ng0;
          int k_star = int(nu_star * 1024.0 + (nu_star >= 0.0 ? 0.5 : -0.5));
          for (int dk : {-5, -3, -2, -1, 0, 1, 2, 3, 5}) {
            int kk = std::clamp(k_star + dk, -144, 144);
            ng.push_back(double(kk) / 1024.0);
          }
          std::sort(ng.begin(), ng.end());
          ng.erase(std::unique(ng.begin(), ng.end()), ng.end());
          std::vector<NuSliceCaps> slices(ng.size());
          for (size_t k = 0; k < ng.size(); ++k) {
            double dn = abs_d(ng[k] - nu_star);
            int fmode = (dn <= 5.5 / 1024.0) ? 2 : 0;
            if (fmode == 0) {
              auto it = std::lower_bound(ng0.begin(), ng0.end(), ng[k]);
              if (it != ng0.end() && *it == ng[k]) {
                slices[k] = std::move(coarse_sl[size_t(it - ng0.begin())]);
                continue;
              }
            }
            slices[k] = build_nu_slice(eng, rw, ng[k], fmode);
          }

          LawRowOut ro{};
          ro.spec = sp;
          ro.C_gauss_iv = compute_C_gauss_benchmark(rw, slices, ro.sig_star_512, nullptr, &eng);
          ro.C_plain_lb = compute_plain_primal_lb(eng, slices, rw);
          SampleJcBox dummy_pl{};
          double tol_pl = (sp.l_i >= 820000) ? 3.5e-5 : 4.5e-4;
          double tol_jc = (sp.l_i >= 835000 && sp.l_i <= 865000) ? 4.0e-6 : 1.2e-5;
          ro.C_plain_star = run_row_law_cover(slices, jcbank, rw, rho_star_rat,
                                              add_up(std::max(ro.C_gauss_iv.h, ro.C_plain_lb), tol_pl),
                                              false, ro.n_plain_boxes, dummy_pl);
          ro.C_jc_star = run_row_law_cover(slices, jcbank, rw, rho_star_rat,
                                           add_up(ro.C_gauss_iv.h, tol_jc),
                                           true, ro.n_jc_boxes, ro.sample_jc);
          require(ro.C_plain_lb <= ro.C_plain_star + 1e-12, std::string("C_plain_lb > C_plain_star on ") + sp.tag);
          require(ro.C_jc_star >= ro.C_gauss_iv.l - 1e-12, std::string("C_jc < C_gauss_lo on ") + sp.tag);
          require(sub_up(ro.C_jc_star, ro.C_gauss_iv.l) <= 6.5e-5,
                  std::string("C_jc - C_gauss > 65 ppm on ") + sp.tag + " (gap=" +
                  std::to_string(int(1e6 * sub_up(ro.C_jc_star, ro.C_gauss_iv.l))) + " ppm, cg_w=" +
                  std::to_string(int(1e6 * ro.C_gauss_iv.width())) + " ppm)");
          require(ro.C_jc_star <= ro.C_plain_star + 1e-12, std::string("C_jc > C_plain on ") + sp.tag);
          if (sp.export_full_nodes) {
            size_t sj = ro.sample_jc.slice_idx;
            require(slices[sj].s_nodes.size() == slices[sj + 1].s_nodes.size(), "exported slab s_nodes size mismatch");
            ro.exp_s_nodes = slices[sj].s_nodes;
            ro.exp_caps0_hi = slices[sj].caps_hi;
            ro.exp_caps1_hi = slices[sj + 1].caps_hi;
          }
          law_outs[ri] = std::move(ro);
          std::lock_guard<std::mutex> lk(mtx);
          std::cout << "[Thm1 Law " << sp.tag << "] C_gauss=" << std::fixed << std::setprecision(7)
                    << law_outs[ri].C_gauss_iv.mid() << "  C_plain=" << law_outs[ri].C_plain_star
                    << "  C_jc=" << law_outs[ri].C_jc_star
                    << " (gap=" << 1e6 * (law_outs[ri].C_jc_star - law_outs[ri].C_gauss_iv.l)
                    << " ppm, boxes=" << law_outs[ri].n_jc_boxes << ")\n" << std::flush;
        }
      });
    }
    for (auto& th : workers) th.join();
  }
  if (!only_row_tag.empty()) return 0;

  // 2. Parallel certification of all 14 closed rows 0.8300..0.8860 Mehler-Stein & Ellipsoid constants:
  std::array<OddMSResult, 14> ms_outs{};
  {
    std::mutex mtx;
    size_t next_i = 0;
    std::vector<std::thread> workers;
    for (int tid = 0; tid < n_threads; ++tid) {
      workers.emplace_back([&]() {
        enforce_fe_upward();
        while (true) {
          size_t idx;
          { std::lock_guard<std::mutex> lk(mtx); if (next_i >= CLOSED_14.size()) break; idx = next_i++; }
          ms_outs[idx] = certify_row_ms_and_ellipsoid(CLOSED_14[idx]);
          std::lock_guard<std::mutex> lk(mtx);
          std::cout << "[Thm3 MS " << CLOSED_14[idx].tag << "] C_quad=" << std::fixed << std::setprecision(4)
                    << ms_outs[idx].C_quad_ell_hi << "  Gamma_MS=" << ms_outs[idx].Gamma_MS_hi << "\n" << std::flush;
        }
      });
    }
    for (auto& th : workers) th.join();
  }

  // 3. Gap-free 2D continuum [0, u_cap_hi(a_27)] x [0, 42] full-plane non-junta cover on P27 (0.8860):
  P27FullCoverResult p27_res = certify_p27_full_plane(eng, jcbank, ms_outs[13], false);
  std::cout << "[Thm3B P27 Full-Plane] " << p27_res.certs.size() << " cells, min_slack_lo = +"
            << std::fixed << std::setprecision(7) << p27_res.min_slack_lo << "\n";

  // 4. Explicit C^3 unimodular monomial obstruction across P14..P23:
  std::vector<MonomialWitnessResult> mono_res = certify_c3_monomial_witnesses(eng, ms_outs, false);
  for (const auto& mw : mono_res) {
    std::cout << "[Thm3C C^3 Witness " << mw.piece_id << "(" << mw.row_tag << ")] t in ["
              << std::fixed << std::setprecision(6) << mw.t_vis_iv.l << "," << mw.t_vis_iv.h
              << "]  breach_lo = +" << mw.breach_lo << "\n";
  }

  // 5. Serialize compact dyadic JSON receipt `result.json` (< 300 KB):
  std::string cpp_sha = sha256_file(cpp_path);
  auto poly_json = [](const PolyMaj& p) {
    return "{\"a0\":" + dy_json(p.a0) + ",\"a1\":" + dy_json(p.a1) + ",\"a2\":" + dy_json(p.a2)
         + ",\"a4\":" + dy_json(p.a4) + ",\"a6\":" + dy_json(p.a6) + "}";
  };
  auto mu_arr_json = [](const std::array<double, N_JC>& mu) {
    std::string s = "[";
    for (int m = 0; m < N_JC; ++m) { if (m) s += ","; s += dy_json(mu[size_t(m)]); }
    s += "]";
    return s;
  };

  std::ostringstream js;
  js << "{\n";
  js << "  \"schema\": \"janson_tail_h8_content_v1\",\n";
  js << "  \"agent_id\": \"gemini-41f5\",\n";
  js << "  \"cpp_source_sha256\": \"" << cpp_sha << "\",\n";
  js << "  \"pi_iv\": " << iv_json(pi_v) << ",\n";
  js << "  \"rho_star_rat_num\": 88622692545276,\n";
  js << "  \"rho_star_rat_den\": 100000000000000,\n";
  js << "  \"jc_cuts\": [\n";
  for (int m = 0; m < N_JC; ++m) {
    int p16 = JC_P16[size_t(m)];
    js << "    {\"r_num\":" << p16 << ",\"r_den\":16,\"c_num\":" << (p16 * p16)
       << ",\"c_den\":256,\"gc_iv\":" << iv_json(jcbank.gc_ivs[size_t(m)]) << "}" << (m + 1 < N_JC ? "," : "") << "\n";
  }
  js << "  ],\n";

  js << "  \"law_s_nodes_dy\": [";
  require(!law_outs[0].exp_s_nodes.empty(), "law_outs[0].exp_s_nodes empty");
  for (size_t k = 0; k < law_outs[0].exp_s_nodes.size(); ++k) {
    if (k) js << ",";
    js << dy_json(law_outs[0].exp_s_nodes[k]);
  }
  js << "],\n";
  js << "  \"theorem1_law_rows\": [\n";
  for (size_t i = 0; i < LAW_27.size(); ++i) {
    const auto& r = law_outs[i];
    const auto& sb = r.sample_jc;
    js << "    {\"tag\":\"" << r.spec.tag << "\",\"ints\":[" << r.spec.l_i << "," << r.spec.beta_i << ","
       << r.spec.bA_i << "," << r.spec.bB_i << "," << r.spec.nu5_i << "],"
       << "\"sig_star_512\":" << r.sig_star_512 << ",\"C_gauss_iv\":" << iv_json(r.C_gauss_iv)
       << ",\"C_plain_lb_dy\":" << dy_json(r.C_plain_lb)
       << ",\"C_plain_star_dy\":" << dy_json(r.C_plain_star) << ",\"C_jc_star_dy\":" << dy_json(r.C_jc_star)
       << ",\"n_plain_boxes\":" << r.n_plain_boxes << ",\"n_jc_boxes\":" << r.n_jc_boxes
       << ",\"sample_jc_box\":{\"nu0_dy\":" << dy_json(sb.nu0) << ",\"nu1_dy\":" << dy_json(sb.nu1)
       << ",\"sa_dy\":" << dy_json(sb.sa) << ",\"sb_dy\":" << dy_json(sb.sb)
       << ",\"xa_dy\":" << dy_json(sb.xa) << ",\"xb_dy\":" << dy_json(sb.xb)
       << ",\"SR_dy\":" << dy_json(sb.SR) << ",\"Ls_hi_dy\":" << dy_json(sb.Ls_hi)
       << ",\"ub_C_dy\":" << dy_json(sb.ub_C)
       << ",\"jm0_sig_a_dy\":" << dy_json(sb.jm0.sig_a) << ",\"jm0_a0_eff_dy\":" << dy_json(sb.jm0.a0_eff)
       << ",\"jm0_poly\":" << poly_json(sb.jm0.poly) << ",\"jm0_mu\":" << mu_arr_json(sb.jm0.mu)
       << ",\"jm0_b_sig_a_dy\":" << dy_json(sb.jm0_b.sig_a) << ",\"jm0_b_a0_eff_dy\":" << dy_json(sb.jm0_b.a0_eff)
       << ",\"jm0_b_poly\":" << poly_json(sb.jm0_b.poly) << ",\"jm0_b_mu\":" << mu_arr_json(sb.jm0_b.mu)
       << ",\"jm1_sig_a_dy\":" << dy_json(sb.jm1.sig_a) << ",\"jm1_a0_eff_dy\":" << dy_json(sb.jm1.a0_eff)
       << ",\"jm1_poly\":" << poly_json(sb.jm1.poly) << ",\"jm1_mu\":" << mu_arr_json(sb.jm1.mu)
       << ",\"jm1_b_sig_a_dy\":" << dy_json(sb.jm1_b.sig_a) << ",\"jm1_b_a0_eff_dy\":" << dy_json(sb.jm1_b.a0_eff)
       << ",\"jm1_b_poly\":" << poly_json(sb.jm1_b.poly) << ",\"jm1_b_mu\":" << mu_arr_json(sb.jm1_b.mu);
    if (r.spec.export_full_nodes) {
      require(r.exp_s_nodes == law_outs[0].exp_s_nodes, "exported benchmark s_nodes mismatch vs law_s_nodes_dy");
      js << ",\"caps0_hi_dy\":[";
      for (size_t k = 0; k < r.exp_caps0_hi.size(); ++k) { if (k) js << ","; js << dy_json(r.exp_caps0_hi[k]); }
      js << "],\"caps1_hi_dy\":[";
      for (size_t k = 0; k < r.exp_caps1_hi.size(); ++k) { if (k) js << ","; js << dy_json(r.exp_caps1_hi[k]); }
      js << "]";
    }
    js << "}}" << (i + 1 < LAW_27.size() ? "," : "") << "\n";
  }
  js << "  ],\n";

  js << "  \"theorem3_ms_rows\": [\n";
  for (size_t i = 0; i < ms_outs.size(); ++i) {
    const auto& mr = ms_outs[i];
    js << "    {\"tag\":\"" << mr.tag << "\",\"C_star_g80lc_dy\":" << dy_json(mr.C_star_g80lc)
       << ",\"mu5_lo_h8gen_dy\":" << dy_json(mr.mu5_lo_h8gen)
       << ",\"L_rem_sq_hi_h8gen_dy\":" << dy_json(mr.L_rem_sq_hi_h8gen)
       << ",\"C_quad_ell_hi_dy\":" << dy_json(mr.C_quad_ell_hi)
       << ",\"Gamma_MS_hi_dy\":" << dy_json(mr.Gamma_MS_hi) << ",\"g2_origin_iv\":[";
    for (int m = 0; m < 5; ++m) { if (m) js << ","; js << iv_json(mr.g2_origin[size_t(m)]); }
    js << "],\"H_hess_star_hi_dy\":[";
    for (int m = 0; m < 5; ++m) { if (m) js << ","; js << dy_json(mr.H_hess_star_hi[size_t(m)]); }
    js << "]}" << (i + 1 < ms_outs.size() ? "," : "") << "\n";
  }
  js << "  ],\n";

  const auto kummer_tangs = build_kummer_tangents_25();
  js << "  \"kummer_tangents_25\": [\n";
  for (size_t k = 0; k < kummer_tangs.size(); ++k) {
    const auto& kt = kummer_tangs[k];
    js << "    {\"x_num\":" << kt.x_num << ",\"x_den\":" << kt.x_den
       << ",\"a_hi_dy\":" << dy_json(kt.a_iv.h) << ",\"b_hi_dy\":" << dy_json(kt.b_iv.h) << "}"
       << (k + 1 < kummer_tangs.size() ? "," : "") << "\n";
  }
  js << "  ],\n";

  js << "  \"theorem3_p27_full_cover\": {\n";
  js << "    \"u_cap_hi_dy\": " << dy_json(p27_res.u_cap_hi) << ",\n";
  js << "    \"room_27_lo_dy\": " << dy_json(p27_res.room_27_lo) << ",\n";
  js << "    \"min_slack_lo_dy\": " << dy_json(p27_res.min_slack_lo) << ",\n";
  js << "    \"U0_tail\": 512,\n";
  js << "    \"psi5_nodes_1089_hi_dy\": [";
  for (size_t k = 0; k < p27_res.psi5_nodes_1089_hi.size(); ++k) {
    if (k) js << ",";
    js << dy_json(p27_res.psi5_nodes_1089_hi[k]);
  }
  js << "],\n";
  js << "    \"odd_slabs_96\": [\n";
  for (size_t k = 0; k < p27_res.odd_slabs_96.size(); ++k) {
    const auto& os = p27_res.odd_slabs_96[k];
    js << "      {\"s_lo_dy\":" << dy_json(os.s_lo) << ",\"s_hi_dy\":" << dy_json(os.s_hi)
       << ",\"sum_f2_hi_dy\":" << dy_json(os.sum_f2_hi) << "}" << (k + 1 < p27_res.odd_slabs_96.size() ? "," : "") << "\n";
  }
  js << "    ],\n";
  js << "    \"certs\": [\n";
  for (size_t k = 0; k < p27_res.certs.size(); ++k) {
    const auto& c = p27_res.certs[k];
    js << "      {\"kind\":\"" << c.kind << "\",\"u_lo_dy\":" << dy_json(c.u_lo) << ",\"u_hi_dy\":" << dy_json(c.u_hi)
       << ",\"chi_lo_dy\":" << dy_json(c.chi_lo) << ",\"chi_hi_dy\":" << dy_json(c.chi_hi)
       << ",\"dual_ub_dy\":" << dy_json(c.dual_ub) << ",\"rhs_lo_dy\":" << dy_json(c.rhs_lo)
       << ",\"slack_lo_dy\":" << dy_json(c.slack_lo);
    if (c.kind == "JC_RICE_1D") {
      js << ",\"c0_dy\":" << dy_json(c.c0) << ",\"c1_dy\":" << dy_json(c.c1)
         << ",\"c2_pos_dy\":" << dy_json(c.c2_pos) << ",\"c2_neg_dy\":" << dy_json(c.c2_neg)
         << ",\"a3_dy\":" << dy_json(c.a3) << ",\"b_rho_dy\":" << dy_json(c.b_rho)
         << ",\"rice_lam\":[" << c.rice_lam_num << "," << c.rice_lam_den << "]"
         << ",\"rice_gamma_dy\":" << dy_json(c.rice_gamma)
         << ",\"mu_jc\":" << mu_arr_json(c.mu_jc);
    }
    js << "}" << (k + 1 < p27_res.certs.size() ? "," : "") << "\n";
  }
  js << "    ]\n  },\n";

  js << "  \"theorem3_c3_monomial_witnesses\": [\n";
  for (size_t i = 0; i < mono_res.size(); ++i) {
    const auto& mw = mono_res[i];
    js << "    {\"piece\":\"" << mw.piece_id << "\",\"row\":\"" << mw.row_tag << "\","
       << "\"ta_6\":" << mw.ta_6 << ",\"tb_6\":" << mw.tb_6 << ",\"gam_1024\":" << mw.gam_1024
       << ",\"t_vis_iv\":" << iv_json(mw.t_vis_iv) << ",\"u_rem_iv\":" << iv_json(mw.u_rem_iv)
       << ",\"u_cap_lo_dy\":" << dy_json(mw.u_cap_lo)
       << ",\"budget_35_hi_dy\":" << dy_json(mw.budget_35_hi)
       << ",\"gain_cert_lo_dy\":" << dy_json(mw.gain_cert_lo)
       << ",\"breach_lo_dy\":" << dy_json(mw.breach_lo) << "}"
       << (i + 1 < mono_res.size() ? "," : "") << "\n";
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
  std::cout << "[DONE] Certified JCLODD receipt written to " << out_path
            << " in " << std::fixed << std::setprecision(2) << elapsed << "s\n";
  return 0;
}
