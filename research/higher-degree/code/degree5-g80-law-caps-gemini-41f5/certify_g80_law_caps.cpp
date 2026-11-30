// Clean-room zero-libm outward-rounded IEEE-754 interval certifier for the
// degree-5 witness g80 = (1, -4/5, 341/2500) law-layer caps (H4_j) and (E1)-(E3)
// envelope at target tau = 1000/1403 (Refs #453, #625).
//
// Highlights:
//   1. Hardware directed rounding (`std::fesetround(FE_UPWARD)` on main and every
//      worker thread, guarded by zero-instruction register barriers `opaque(x)`
//      so `-O3 -ffp-contract=off -frounding-math` never folds or reorders `-((-a)+(-b))`),
//      with zero standard math headers and zero `libm` calls (no `libm` transcendental
//      or root symbols appear anywhere in this file).
//   2. Half-turn unit-square polar quadrature (`theta = pi * u, u in [0, 1]`, cancelling
//      `4 / pi` against `dtheta = pi du` identically to `4 * int_0^1 int_0^inf ... dr du`)
//      for Psi_5(s; nu), using zero-libm Taylor enclosures of `sin(pi*u), cos(pi*u)` and
//      adaptive 3x3 Gauss-Legendre + 6th-order interval Taylor jet (`Jet<6>`) remainders.
//   3. Exact-rational multi-atom primal witnesses in L(sqrt(pi)/2) = (L1)-(L4) via the
//      strictly interior dyadic 4-atom law r in {1/4, 1, 7/4, 11/4} (`E[sqrt(U)] =
//      191743/222750 < sqrt(pi)/2`), bracketing G_j^+ from below to ~10^-6 before
//      certifying dual plain covers at both `rho_* = sqrt(pi)/2` (`88622692545276/10^14`)
//      and `rho_0 = 886227/10^6` across all 24 active g80 rows (+ auxiliary row 0.6800),
//      plus optional bracket-verified zero-libm `arcsin` Stein `(L1)-(L5)` covers on
//      the 5 low-t rows `0.6600..0.7400`.
//
// Build:
//   g++ -O3 -std=c++17 -ffp-contract=off -frounding-math -pthread -Wall -Wextra -Werror certify_g80_law_caps.cpp -o certify_g80_law_caps
//
// Agent-ID: gemini-41f5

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
#include <numeric>
#include <sstream>
#include <stdexcept>
#include <string>
#include <thread>
#include <tuple>
#include <utility>
#include <vector>

namespace g80law {

inline void require(bool cond, const std::string& msg) {
  if (!cond) throw std::runtime_error("CERTIFICATION FAILURE: " + msg);
}

// ============================================================================
// 1. Embedded FIPS 180-4 SHA-256
// ============================================================================
namespace sha256 {

inline uint32_t rotr(uint32_t x, uint32_t n) { return (x >> n) | (x << (32u - n)); }

inline std::string hash_bytes(const uint8_t* data, size_t len) {
  static const uint32_t K[64] = {
    0x428a2f98u,0x71374491u,0xb5c0fbcfu,0xe9b5dba5u,0x3956c25bu,0x59f111f1u,0x923f82a4u,0xab1c5ed5u,
    0xd807aa98u,0x12835b01u,0x243185beu,0x550c7dc3u,0x72be5d74u,0x80deb1feu,0x9bdc06a7u,0xc19bf174u,
    0xe49b69c1u,0xefbe4786u,0x0fc19dc6u,0x240ca1ccu,0x2de92c6fu,0x4a7484aau,0x5cb0a9dcu,0x76f988dau,
    0x983e5152u,0xa831c66du,0xb00327c8u,0xbf597fc7u,0xc6e00bf3u,0xd5a79147u,0x06ca6351u,0x14292967u,
    0x27b70a85u,0x2e1b2138u,0x4d2c6dfcu,0x53380d13u,0x650a7354u,0x766a0abbu,0x81c2c92eu,0x92722c85u,
    0xa2bfe8a1u,0xa81a664bu,0xc24b8b70u,0xc76c51a3u,0xd192e819u,0xd6990624u,0xf40e3585u,0x106aa070u,
    0x19a4c116u,0x1e376c08u,0x2748774cu,0x34b0bcb5u,0x391c0cb3u,0x4ed8aa4au,0x5b9cca4fu,0x682e6ff3u,
    0x748f82eeu,0x78a5636fu,0x84c87814u,0x8cc70208u,0x90befffau,0xa4506cebu,0xbef9a3f7u,0xc67178f2u
  };
  uint32_t H[8] = {
    0x6a09e667u,0xbb67ae85u,0x3c6ef372u,0xa54ff53au,
    0x510e527fu,0x9b05688cu,0x1f83d9abu,0x5be0cd19u
  };
  uint64_t bit_len = uint64_t(len) * 8ull;
  std::vector<uint8_t> msg(data, data + len);
  msg.push_back(0x80u);
  while ((msg.size() % 64u) != 56u) msg.push_back(0x00u);
  for (int i = 7; i >= 0; --i) msg.push_back(uint8_t((bit_len >> (i * 8)) & 0xffu));

  for (size_t off = 0; off < msg.size(); off += 64u) {
    uint32_t W[64];
    for (int t = 0; t < 16; ++t) {
      W[t] = (uint32_t(msg[off + 4*t]) << 24) | (uint32_t(msg[off + 4*t + 1]) << 16)
           | (uint32_t(msg[off + 4*t + 2]) << 8) | uint32_t(msg[off + 4*t + 3]);
    }
    for (int t = 16; t < 64; ++t) {
      uint32_t s0 = rotr(W[t-15], 7) ^ rotr(W[t-15], 18) ^ (W[t-15] >> 3);
      uint32_t s1 = rotr(W[t-2], 17) ^ rotr(W[t-2], 19) ^ (W[t-2] >> 10);
      W[t] = W[t-16] + s0 + W[t-7] + s1;
    }
    uint32_t a=H[0], b=H[1], c=H[2], d=H[3], e=H[4], f=H[5], g=H[6], h=H[7];
    for (int t = 0; t < 64; ++t) {
      uint32_t S1 = rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25);
      uint32_t ch = (e & f) ^ ((~e) & g);
      uint32_t tmp1 = h + S1 + ch + K[t] + W[t];
      uint32_t S0 = rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22);
      uint32_t maj = (a & b) ^ (a & c) ^ (b & c);
      uint32_t tmp2 = S0 + maj;
      h = g; g = f; f = e; e = d + tmp1; d = c; c = b; b = a; a = tmp1 + tmp2;
    }
    H[0]+=a; H[1]+=b; H[2]+=c; H[3]+=d; H[4]+=e; H[5]+=f; H[6]+=g; H[7]+=h;
  }
  std::ostringstream oss;
  oss << std::hex << std::setfill('0');
  for (int i = 0; i < 8; ++i) oss << std::setw(8) << H[i];
  return oss.str();
}

inline std::string hash_file(const std::string& path) {
  std::ifstream ifs(path, std::ios::binary);
  require(bool(ifs), "cannot open file for sha256: " + path);
  std::string buf((std::istreambuf_iterator<char>(ifs)), std::istreambuf_iterator<char>());
  return hash_bytes(reinterpret_cast<const uint8_t*>(buf.data()), buf.size());
}

} // namespace sha256

// ============================================================================
// 2. Zero-libm IEEE-754 FE_UPWARD Outward Interval & Elementary Core
// ============================================================================

inline uint64_t dbl_bits(double x) {
  uint64_t u;
  std::memcpy(&u, &x, sizeof(u));
  return u;
}

inline double bits_dbl(uint64_t u) {
  double x;
  std::memcpy(&x, &u, sizeof(x));
  return x;
}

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

// Compiler-opaque floating-point barrier preventing constant folding or algebraic
// simplification of `-((-a) op (-b))` under `FE_UPWARD`:
inline double opaque(double x) {
#if defined(__x86_64__) || defined(__i386__)
  asm volatile("" : "+x"(x));
#elif defined(__aarch64__)
  asm volatile("" : "+w"(x));
#else
  volatile double v = x;
  x = v;
#endif
  return x;
}

// 1-ulp bit stepping (used for postcondition repairs & strict outward safety):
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

// Hardware FE_UPWARD directed arithmetic:
inline double add_up(double a, double b) { return opaque(a) + opaque(b); }
inline double add_dn(double a, double b) { return -((-opaque(a)) + (-opaque(b))); }
inline double sub_up(double a, double b) { return opaque(a) - opaque(b); }
inline double sub_dn(double a, double b) { return -(opaque(b) - opaque(a)); }
inline double mul_up(double a, double b) { return opaque(a) * opaque(b); }
inline double mul_dn(double a, double b) { return -((-opaque(a)) * opaque(b)); }
inline double div_up(double a, double b) { return opaque(a) / opaque(b); }
inline double div_dn(double a, double b) { return -((-opaque(a)) / opaque(b)); }

inline void init_and_verify_fe_upward_thread() {
  require(std::fesetround(FE_UPWARD) == 0, "fesetround(FE_UPWARD) failed");
  require(std::fegetround() == FE_UPWARD, "fegetround() != FE_UPWARD");
  double tiny = std::numeric_limits<double>::denorm_min();
  require(add_up(1.0, tiny) > 1.0, "FE_UPWARD add_up self-test failed");
  require(add_dn(1.0, tiny) == 1.0, "FE_UPWARD add_dn self-test failed");
  require(sub_dn(1.0, tiny) < 1.0, "FE_UPWARD sub_dn self-test failed");
  require(sub_up(1.0, tiny) == 1.0, "FE_UPWARD sub_up self-test failed");
  double d_lo = div_dn(1.0, 3.0), d_hi = div_up(1.0, 3.0);
  require(d_lo < d_hi && mul_dn(3.0, d_lo) <= 1.0 && mul_up(3.0, d_hi) >= 1.0,
          "FE_UPWARD div/mul self-test failed");
}

// Exact dyadic decomposition x = (-1)^sign * mant * 2^exp2 (zero frexp/ldexp!):
struct Dyadic {
  int sign = 0;
  uint64_t mant = 0;
  int exp2 = 0;
};

inline Dyadic to_dyadic(double x) {
  require(is_finite_d(x), "non-finite double in to_dyadic");
  uint64_t u = dbl_bits(x);
  int sign = int(u >> 63);
  int bexp = int((u >> 52) & 0x7ffull);
  uint64_t frac = u & 0x000fffffffffffffull;
  if (bexp == 0 && frac == 0) return {0, 0, 0};
  uint64_t mant = (bexp == 0) ? frac : ((1ull << 52) | frac);
  int exp2 = (bexp == 0) ? (1 - 1023 - 52) : (bexp - 1023 - 52);
  while ((mant & 1ull) == 0ull) { mant >>= 1; ++exp2; }
  return {sign, mant, exp2};
}

inline std::string dy_json(double x) {
  Dyadic d = to_dyadic(x);
  return "[" + std::to_string(d.sign) + "," + std::to_string(d.mant) + "," + std::to_string(d.exp2) + "]";
}

inline double ldexp_exact_nonneg(uint64_t q53, int exp2) {
  if (q53 == 0) return 0.0;
  // q53 has bit 52 set (normalized 53-bit significand) and exp2 in [-1074, 971]:
  while ((q53 >> 53) != 0ull) { q53 >>= 1; ++exp2; }
  while ((q53 & (1ull << 52)) == 0ull && exp2 > -1074) { q53 <<= 1; --exp2; }
  int bexp = exp2 + 52 + 1023;
  require(bexp > 0 && bexp < 2047, "exponent out of normal range in ldexp_exact_nonneg");
  uint64_t u = (uint64_t(bexp) << 52) | (q53 & 0x000fffffffffffffull);
  return bits_dbl(u);
}

// Non-certified scalar sqrt approximation (division-free 4-step Goldschmidt/Newton
// reciprocal square root on exponent-normalized [1, 4), used ONLY as a seed for
// heuristic LP scaling and `sqrti`, which enforces exact squaring postconditions):
inline double sqrt_approx(double x) {
  if (x <= 0.0) return 0.0;
  uint64_t u = dbl_bits(x);
  int bexp = int((u >> 52) & 0x7ffull);
  if (bexp == 0) {
    double xs = x * 18014398509481984.0; // 2^54
    uint64_t us = dbl_bits(xs);
    int b2 = int((us >> 52) & 0x7ffull);
    int k2 = ((b2 - 1023) >> 1);
    uint64_t un = (us & 0x000fffffffffffffull) | (uint64_t(b2 - 2 * k2) << 52);
    double xn = bits_dbl(un);
    double r = bits_dbl(0x5fe6eb50c7b537a9ull - (un >> 1));
    double hx = 0.5 * xn;
    r = r * (1.5 - hx * r * r);
    r = r * (1.5 - hx * r * r);
    r = r * (1.5 - hx * r * r);
    r = r * (1.5 - hx * r * r);
    double yn = xn * r;
    uint64_t uy = dbl_bits(yn) + (uint64_t(int64_t(k2)) << 52);
    return bits_dbl(uy) * (1.0 / 134217728.0);
  }
  int k2 = ((bexp - 1023) >> 1);
  uint64_t un = (u & 0x000fffffffffffffull) | (uint64_t(bexp - 2 * k2) << 52);
  double xn = bits_dbl(un);
  double r = bits_dbl(0x5fe6eb50c7b537a9ull - (un >> 1));
  double hx = 0.5 * xn;
  r = r * (1.5 - hx * r * r);
  r = r * (1.5 - hx * r * r);
  r = r * (1.5 - hx * r * r);
  r = r * (1.5 - hx * r * r);
  double yn = xn * r;
  uint64_t uy = dbl_bits(yn) + (uint64_t(int64_t(k2)) << 52);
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

struct BigUInt {
  std::vector<uint32_t> d;
  void trim() { while (!d.empty() && d.back() == 0u) d.pop_back(); }
  bool is_zero() const { return d.empty(); }
  static BigUInt from_dec(const std::string& s) {
    BigUInt r;
    for (char c : s) {
      if (c == ' ' || c == '\t' || c == '+') continue;
      require(c >= '0' && c <= '9', "bad digit in BigUInt: " + s);
      uint64_t carry = uint64_t(c - '0');
      for (size_t i = 0; i < r.d.size(); ++i) {
        uint64_t cur = uint64_t(r.d[i]) * 10ull + carry;
        r.d[i] = uint32_t(cur & 0xffffffffull);
        carry = cur >> 32;
      }
      if (carry) r.d.push_back(uint32_t(carry));
    }
    r.trim();
    return r;
  }
  void shl1() {
    uint32_t carry = 0u;
    for (size_t i = 0; i < d.size(); ++i) {
      uint32_t nc = d[i] >> 31;
      d[i] = (d[i] << 1) | carry;
      carry = nc;
    }
    if (carry) d.push_back(carry);
  }
  static int cmp(const BigUInt& a, const BigUInt& b) {
    if (a.d.size() != b.d.size()) return (a.d.size() < b.d.size()) ? -1 : 1;
    for (size_t i = a.d.size(); i-- > 0; ) {
      if (a.d[i] != b.d[i]) return (a.d[i] < b.d[i]) ? -1 : 1;
    }
    return 0;
  }
  void sub_assign(const BigUInt& b) {
    uint64_t borrow = 0;
    for (size_t i = 0; i < d.size(); ++i) {
      uint64_t bi = (i < b.d.size()) ? b.d[i] : 0u;
      uint64_t need = bi + borrow;
      if (d[i] >= need) { d[i] = uint32_t(d[i] - need); borrow = 0; }
      else { d[i] = uint32_t((1ull << 32) + d[i] - need); borrow = 1; }
    }
    require(borrow == 0, "BigUInt underflow");
    trim();
  }
};

inline I rat_str_to_iv(const std::string& s_in) {
  std::string s = s_in;
  while (!s.empty() && (s.front() == ' ' || s.front() == '"')) s.erase(s.begin());
  while (!s.empty() && (s.back() == ' ' || s.back() == '"')) s.pop_back();
  bool neg = false;
  if (!s.empty() && s.front() == '-') { neg = true; s.erase(s.begin()); }
  auto pos = s.find('/');
  BigUInt num = BigUInt::from_dec(pos == std::string::npos ? s : s.substr(0, pos));
  BigUInt den = (pos == std::string::npos) ? BigUInt::from_dec("1") : BigUInt::from_dec(s.substr(pos + 1));
  require(!den.is_zero(), "zero denominator in rat_str_to_iv");
  if (num.is_zero()) return I(0.0, 0.0);

  int e = 0;
  BigUInt a = num, b = den;
  while (BigUInt::cmp(a, b) < 0) { a.shl1(); --e; }
  while (true) {
    BigUInt b2 = b; b2.shl1();
    if (BigUInt::cmp(a, b2) >= 0) { b = std::move(b2); ++e; }
    else break;
  }
  uint64_t q = 0;
  for (int bit = 52; bit >= 0; --bit) {
    if (BigUInt::cmp(a, b) >= 0) {
      a.sub_assign(b);
      q |= (1ull << bit);
    }
    if (bit > 0) a.shl1();
  }
  bool exact = a.is_zero();
  double mag_lo = ldexp_exact_nonneg(q, e - 52);
  double mag_hi = exact ? mag_lo : ulp_up(mag_lo);
  return neg ? I(-mag_hi, -mag_lo) : I(mag_lo, mag_hi);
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

// Zero-libm outward square root verified by exact IEEE-754 squaring postconditions:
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
    if (lo > 0.0) {
      // Fast path for tight point/near-point intervals (e.g. GL quadrature nodes):
      if (mul_dn(lo, lo) >= xh) {
        hi = lo;
      } else {
        double h1 = ulp_up(lo);
        if (mul_dn(h1, h1) >= xh) {
          hi = h1;
        } else {
          double h2 = ulp_up(h1);
          if (mul_dn(h2, h2) >= xh) {
            hi = h2;
          } else {
            hi = sqrt_approx(xh);
            if (hi <= 0.0) hi = std::numeric_limits<double>::denorm_min();
            while (mul_dn(hi, hi) < xh) hi = ulp_up(hi);
            while (hi > lo && mul_dn(ulp_dn(hi), ulp_dn(hi)) >= xh) hi = ulp_dn(hi);
          }
        }
      }
    } else {
      hi = sqrt_approx(xh);
      if (hi <= 0.0) hi = std::numeric_limits<double>::denorm_min();
      while (mul_dn(hi, hi) < xh) hi = ulp_up(hi);
      while (hi > lo && mul_dn(ulp_dn(hi), ulp_dn(hi)) >= xh) hi = ulp_dn(hi);
    }
  }
  require((xl == 0.0 || mul_up(lo, lo) <= xl) && mul_dn(hi, hi) >= xh && lo <= hi,
          "sqrti postcondition failed");
  return I(lo, hi);
}

inline I verified_pi() {
  auto atan_inv_int = [](int m) -> I {
    I inv_m = rat_i(1, m);
    I inv_m2 = sq(inv_m);
    I p = inv_m;
    I sum(0.0, 0.0);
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
  int k = 0;
  double y = x;
  while (y > 0.03125) { y *= 0.5; ++k; }
  I yi(y, y), p(1.0, 1.0), fact(1.0, 1.0), s(1.0, 1.0);
  for (int m = 1; m <= 11; ++m) {
    p = p * yi;
    fact = fact * I(double(m));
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
  int k = 0;
  double y = x;
  while (y > 0.03125) { y *= 0.5; ++k; }
  I yi(y, y), p(1.0, 1.0), fact(1.0, 1.0), s(1.0, 1.0);
  for (int m = 1; m <= 12; ++m) {
    p = p * yi;
    fact = fact * I(double(m));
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

// Zero-libm sin/cos on [0, 1.60] via alternating Taylor series (used ONLY for Stein (L5)):
inline void sincos_small_nonneg(I x, I& s_out, I& c_out) {
  require(x.l >= 0.0 && x.h <= 1.60, "sincos_small_nonneg range");
  I x2 = sq(x);
  I sp = x, sf(1.0), ssum = x;
  for (int k = 1; k <= 10; ++k) {
    sp = sp * x2;
    sf = sf * I(double(2 * k)) * I(double(2 * k + 1));
    I term = sp / sf;
    ssum = (k % 2 == 1) ? (ssum - term) : (ssum + term);
  }
  I srem = (sp * x2) / (sf * I(22.0) * I(23.0));
  s_out = I(std::max(0.0, sub_dn(ssum.l, srem.h)), std::min(1.0, add_up(ssum.h, srem.h)));

  I cp(1.0), cf(1.0), csum(1.0);
  for (int k = 1; k <= 10; ++k) {
    cp = cp * x2;
    cf = cf * I(double(2 * k - 1)) * I(double(2 * k));
    I term = cp / cf;
    csum = (k % 2 == 1) ? (csum - term) : (csum + term);
  }
  I crem = (cp * x2) / (cf * I(21.0) * I(22.0));
  c_out = I(std::max(-1.0, sub_dn(csum.l, crem.h)), std::min(1.0, add_up(csum.h, crem.h)));
}

inline I sqrt_one_minus_sq(I u) {
  require(u.l >= 0.0 && u.h <= 1.0, "sqrt_one_minus_sq domain");
  I one_m = I(1.0) - u;
  one_m.l = std::max(0.0, one_m.l);
  return sqrti(one_m * (I(1.0) + u));
}

inline double asin_seed_small(double u) {
  double u2 = u * u;
  double th = u * (1.0 + u2 * ((1.0/6.0) + u2 * ((3.0/40.0) + u2 * ((5.0/112.0) + u2 * (35.0/1152.0)))));
  for (int it = 0; it < 3; ++it) {
    I s_iv, c_iv;
    sincos_small_nonneg(I(std::clamp(th, 0.0, 1.0)), s_iv, c_iv);
    double s_m = 0.5 * (s_iv.l + s_iv.h);
    double c_m = std::max(0.5, 0.5 * (c_iv.l + c_iv.h));
    th = std::clamp(th - (s_m - u) / c_m, 0.0, 1.0);
  }
  return th;
}

inline double asin_scalar_lo_small(double u) {
  if (u <= 0.0) return 0.0;
  double th = std::max(0.0, asin_seed_small(u) - 4e-16);
  I s_iv, c_iv;
  for (int guard = 0; guard < 128; ++guard) {
    if (th <= 0.0) return 0.0;
    sincos_small_nonneg(I(th), s_iv, c_iv);
    if (s_iv.h <= u) break;
    double step = std::max((s_iv.h - u) / std::max(0.5, c_iv.l), 2e-16);
    th = std::max(0.0, ulp_dn(th - step));
  }
  for (int guard = 0; guard < 32 && th > 0.0; ++guard) {
    sincos_small_nonneg(I(th), s_iv, c_iv);
    if (s_iv.h <= u) break;
    th = ulp_dn(th);
  }
  if (th > 0.0) {
    sincos_small_nonneg(I(th), s_iv, c_iv);
    require(s_iv.h <= u, "asin_scalar_lo_small monotonicity check");
  }
  return th;
}

inline double asin_scalar_hi_small(double u) {
  if (u <= 0.0) return 0.0;
  double th = std::min(1.0, asin_seed_small(u) + 4e-16);
  I s_iv, c_iv;
  for (int guard = 0; guard < 128; ++guard) {
    sincos_small_nonneg(I(th), s_iv, c_iv);
    if (s_iv.l >= u) break;
    double step = std::max((u - s_iv.l) / std::max(0.5, c_iv.h), 2e-16);
    th = std::min(1.0, ulp_up(th + step));
  }
  for (int guard = 0; guard < 32; ++guard) {
    sincos_small_nonneg(I(th), s_iv, c_iv);
    if (s_iv.l >= u) break;
    th = ulp_up(th);
  }
  sincos_small_nonneg(I(th), s_iv, c_iv);
  require(s_iv.l >= u && th <= 1.0, "asin_scalar_hi_small monotonicity check");
  return th;
}

inline I verified_asin_0_1(I u) {
  double ul = std::clamp(u.l, 0.0, 1.0);
  double uh = std::clamp(u.h, 0.0, 1.0);
  require(ul <= uh, "verified_asin_0_1 inverted");
  const I half_pi = I(0.5) * verified_pi();
  auto scalar_lo = [&](double x) -> double {
    if (x <= 0.75) return asin_scalar_lo_small(x);
    if (x >= 1.0) return half_pi.l;
    I y = sqrt_one_minus_sq(I(x));
    return std::max(0.0, (half_pi - I(asin_scalar_hi_small(y.h))).l);
  };
  auto scalar_hi = [&](double x) -> double {
    if (x <= 0.75) return asin_scalar_hi_small(x);
    if (x >= 1.0) return half_pi.h;
    I y = sqrt_one_minus_sq(I(x));
    return (half_pi - I(asin_scalar_lo_small(y.l))).h;
  };
  double lo = scalar_lo(ul), hi = scalar_hi(uh);
  require(0.0 <= lo && lo <= hi && hi <= half_pi.h, "verified_asin_0_1 postcondition");
  return I(lo, hi);
}

inline I verified_acos_0_1(I u) {
  const I half_pi = I(0.5) * verified_pi();
  I as = verified_asin_0_1(u);
  I ac = half_pi - as;
  ac.l = std::max(0.0, ac.l);
  return ac;
}

// ============================================================================
// 3. Univariate Taylor Jets `Jet<N>` for Certified Quadrature Error Bounds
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
  Jet<N> r;
  for (int k = 0; k <= N; ++k) r.c[k] = a.c[k] + b.c[k];
  return r;
}
template <int N>
inline Jet<N> operator-(const Jet<N>& a, const Jet<N>& b) {
  Jet<N> r;
  for (int k = 0; k <= N; ++k) r.c[k] = a.c[k] - b.c[k];
  return r;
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
inline Jet<N> inv_pos_j(const Jet<N>& g) {
  require(g.c[0].l > 0.0, "inv_pos_j requires g[0].l > 0");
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

// ============================================================================
// 4. Clean-Room Half-Turn Polar Engine (`theta = pi * u, u in [0, 1]`) for Psi_5(s; nu)
// ============================================================================
// Substituting theta = pi * u (u in [0, 1], dtheta = pi * du) cancels 1 / pi in (4 / pi):
//   Psi_5(s; nu) = 4 * int_0^1 int_0^inf r * e^{-r^2} * sqrt(Q(r, pi * u; s, nu)) dr du,
// on the exact dyadic domain [0, R_max] x [0, 1] (zero boundary strip, zero libm calls,
// entire angular integrand with |[cos(pi*u)]_6| <= pi^6 / 720 ~ 1.335).
struct HalfTurnPolarEngine {
  static constexpr double R_max = 7.5;
  static constexpr int BASE_R = 24;
  static constexpr int BASE_U = 24;
  static constexpr int MAX_D  = 6;

  I pi_v, sqrt35, w_gl[3], c8_175, c16_175;

  struct RNode {
    I rm, dr, dr7, rbox;
    I rq[3], Tq[3], w_rad_q[3];
    Jet<6> r_j6, r2_j6, w_j6;
  };
  struct UNode {
    I um, du, du7, ubox;
    I cbox, sbox;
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
        double v_pt = 1.0 - u_pt; // exact by Sterbenz's lemma on (0.5, 1]!
        I ct;
        sincos_small_nonneg(pi_val * I(v_pt), sv, ct);
        ct.l = std::max(0.0, ct.l);
        cv = -ct;
      }
    };
    double ul = std::clamp(u_iv.l, 0.0, 1.0);
    double uh = std::clamp(u_iv.h, 0.0, 1.0);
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
    c8_175 = rat_i(8, 175);
    c16_175 = rat_i(16, 175);

    for (int d = 0; d <= MAX_D; ++d) {
      int nr = BASE_R << d;
      rtree[size_t(d)].resize(size_t(nr));
      for (int i = 0; i < nr; ++i) {
        auto& p = rtree[size_t(d)][size_t(i)];
        double r0 = (5.0 * i) / double(16 << d);
        double r1 = (5.0 * (i + 1)) / double(16 << d);
        p.rm = I(0.5 * (r0 + r1));
        p.dr = I(0.5 * (r1 - r0));
        I dr2 = sq(p.dr);
        p.dr7 = p.dr * dr2 * sq(dr2);
        p.rbox = I(r0, r1);
        p.rq[0] = p.rm - p.dr * sqrt35; p.rq[0].l = std::max(0.0, p.rq[0].l);
        p.rq[1] = p.rm;
        p.rq[2] = p.rm + p.dr * sqrt35;
        for (int q = 0; q < 3; ++q) {
          p.Tq[q] = sq(p.rq[q]);
          p.w_rad_q[q] = p.rq[q] * expneg(p.Tq[q]);
        }
        p.r_j6 = Jet<6>::var(p.rbox);
        p.r2_j6 = sq_j(p.r_j6);
        p.w_j6 = p.r_j6 * expneg_j(p.r2_j6);
      }

      int nu = BASE_U << d;
      utree[size_t(d)].resize(size_t(nu));
      for (int j = 0; j < nu; ++j) {
        auto& p = utree[size_t(d)][size_t(j)];
        I u0_iv = rat_i(j, nu);
        I u1_iv = rat_i(j + 1, nu);
        p.ubox = I(u0_iv.l, u1_iv.h);
        p.um = rat_i(2 * j + 1, 2 * nu);
        p.du = rat_i(1, 2 * nu);
        I du2 = sq(p.du);
        p.du7 = p.du * du2 * sq(du2);
        sincos_pi_iv(p.ubox, pi_v, p.sbox, p.cbox);

        I uq[3] = {p.um - p.du * sqrt35, p.um, p.um + p.du * sqrt35};
        uq[0].l = std::max(0.0, uq[0].l);
        uq[2].h = std::min(1.0, uq[2].h);
        for (int q = 0; q < 3; ++q) sincos_pi_iv(uq[q], pi_v, p.sq_v[q], p.cq[q]);

        p.s_j6.c[0] = p.sbox;
        p.c_j6.c[0] = p.cbox;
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

  // Startup self-test: 4 * int_0^1 int_0^inf r e^{-r^2} * (1 + 0.5 cos(pi*u)) dr du == 2:
  I eval_unit_const_test(int d) const {
    I sum_r(0.0);
    for (const auto& rp : rtree[size_t(d)]) {
      I gl_r(0.0);
      for (int q = 0; q < 3; ++q) gl_r = gl_r + w_gl[q] * rp.w_rad_q[q];
      sum_r = sum_r + rp.dr * gl_r + c8_175 * rp.dr7 * rp.w_j6.c[6];
    }
    sum_r = sum_r + I(0.0, expneg(sq(I(R_max))).h);
    I sum_u(0.0);
    for (const auto& up : utree[size_t(d)]) {
      I gl_u(0.0);
      for (int q = 0; q < 3; ++q) gl_u = gl_u + w_gl[q] * (I(1.0) + I(0.5) * up.cq[q]);
      sum_u = sum_u + up.du * gl_u + c8_175 * up.du7 * (I(0.5) * up.c_j6.c[6]);
    }
    return I(4.0) * sum_r * sum_u;
  }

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
        Jet<6> gj = (Jet<6>(c0) + Jet<6>(c1)*rp.r2_j6 + Jet<6>(c2)*sq_j(rp.r2_j6)) * Jet<6>(I(sgn));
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
    I Up_b = rw.a0 + rw.a2 * Tbox;
    I Um_b = rw.a0 + rw.d2 * Tbox;
    I Abox = s_iv * Up_b;
    I Bbox = s_iv * Um_b;
    I Wbox = sq(Pbox + Abox * up.cbox) + sq(Bbox * up.sbox);

    bool ok_gl = false;
    I peano_rem(0.0);
    if (Wbox.l > 1e-4 * Wbox.h && Wbox.l > 1e-12) {
      Jet<6> Pj = rp.r_j6 * (Jet<6>(c0) + Jet<6>(c1) * rp.r2_j6 + Jet<6>(c2) * sq_j(rp.r2_j6));
      Jet<6> Ur = Pj + Jet<6>(s_iv * up.cbox) * (Jet<6>(rw.a0) + Jet<6>(rw.a2) * rp.r2_j6);
      Jet<6> Vr = Jet<6>(s_iv * up.sbox) * (Jet<6>(rw.a0) + Jet<6>(rw.d2) * rp.r2_j6);
      Jet<6> Wr = sq_j(Ur) + sq_j(Vr);

      Jet<6> Uu = Jet<6>(Pbox) + Jet<6>(Abox) * up.c_j6;
      Jet<6> Vu = Jet<6>(Bbox) * up.s_j6;
      Jet<6> Wu = sq_j(Uu) + sq_j(Vu);

      if (Wr.c[0].l > 0.0 && Wu.c[0].l > 0.0) {
        Jet<6> Fr = rp.w_j6 * sqrt_j(Wr);
        Jet<6> Fu = Jet<6>(rp.w_j6.c[0]) * sqrt_j(Wu);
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
        I Up_q = rw.a0 + rw.a2 * Tq;
        I Um_q = rw.a0 + rw.d2 * Tq;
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
                       size_t i_beg, size_t i_end, std::vector<I>& out, double tol_cell, bool force_2d = false) const {
    if (i_beg >= i_end) return;
    if (!force_2d && s_pts[i_beg] == 0.0) {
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
};

// ============================================================================
// 5. Plain Polynomial Majorant Solver & Verifier (`(L1)-(L4)`)
// ============================================================================
struct PolyMaj {
  double a0 = 0.0, a1 = 0.0, a2 = 0.0, a4 = 0.0, a6 = 0.0;
};

namespace simplex6 {

struct Col6 {
  double c[6];
  double r;
  double inv_norm;
  int node_idx;
};

inline bool solve6x6(const double M_in[6][6], const double rhs_in[6], double out[6]) {
  double A[6][7];
  for (int i = 0; i < 6; ++i) {
    for (int j = 0; j < 6; ++j) A[i][j] = M_in[i][j];
    A[i][6] = rhs_in[i];
  }
  for (int col = 0; col < 6; ++col) {
    int piv = col;
    double best = abs_d(A[col][col]);
    for (int r = col + 1; r < 6; ++r) {
      double v = abs_d(A[r][col]);
      if (v > best) { best = v; piv = r; }
    }
    if (best < 1e-24) return false;
    if (piv != col) for (int j = col; j <= 6; ++j) std::swap(A[col][j], A[piv][j]);
    double inv = 1.0 / A[col][col];
    for (int j = col; j <= 6; ++j) A[col][j] *= inv;
    for (int r = 0; r < 6; ++r) {
      if (r == col) continue;
      double fac = A[r][col];
      if (fac == 0.0) continue;
      for (int j = col; j <= 6; ++j) A[r][j] -= fac * A[col][j];
    }
  }
  for (int i = 0; i < 6; ++i) out[i] = A[i][6];
  return true;
}

inline bool solve_dual_simplex6(const Col6* cols, int n_cols, double y_out[6],
                                int* basis_out = nullptr, double* xB_out = nullptr) {
  const double d[6] = {1.0, 1.0, 0.0, 0.0, 0.0, 0.0};
  int basis[6] = {0, 1, 2, 3, 4, 5};
  double xB[6];
  {
    double B[6][6];
    for (int r = 0; r < 6; ++r)
      for (int k = 0; k < 6; ++k) B[r][k] = cols[basis[k]].c[r];
    if (!solve6x6(B, d, xB)) return false;
  }
  double best_dual = -1e300;
  int deg_pivots = 0;
  for (int iter = 0; iter < 2000; ++iter) {
    double BT[6][6], rB[6];
    double cur_dual = 0.0;
    for (int k = 0; k < 6; ++k) {
      rB[k] = cols[basis[k]].r;
      cur_dual += rB[k] * xB[k];
      for (int r = 0; r < 6; ++r) BT[k][r] = cols[basis[k]].c[r];
    }
    if (!solve6x6(BT, rB, y_out)) return false;
    if (cur_dual > best_dual + 1e-12 * (1.0 + abs_d(best_dual))) { best_dual = cur_dual; deg_pivots = 0; }
    else ++deg_pivots;

    int enter = -1;
    double best_score = 1e-10;
    bool bland = (deg_pivots >= 18);
    for (int j = 0; j < n_cols; ++j) {
      const auto& col = cols[j];
      double dot = col.c[0]*y_out[0] + col.c[1]*y_out[1] + col.c[2]*y_out[2]
                 + col.c[3]*y_out[3] + col.c[4]*y_out[4] + col.c[5]*y_out[5];
      double viol = (col.r - dot) * col.inv_norm;
      if (viol > 1e-10) {
        if (bland) { enter = j; break; }
        if (viol > best_score) { best_score = viol; enter = j; }
      }
    }
    if (enter < 0) {
      if (basis_out) for (int k = 0; k < 6; ++k) basis_out[k] = basis[k];
      if (xB_out)    for (int k = 0; k < 6; ++k) xB_out[k] = xB[k];
      return true;
    }

    double B[6][6], u[6];
    for (int r = 0; r < 6; ++r)
      for (int k = 0; k < 6; ++k) B[r][k] = cols[basis[k]].c[r];
    if (!solve6x6(B, cols[enter].c, u)) return false;

    int leave = -1;
    double best_theta = 1e300;
    for (int k = 0; k < 6; ++k) {
      if (u[k] > 1e-11) {
        double th = std::max(0.0, xB[k]) / u[k];
        if (th < best_theta - 1e-14 || (abs_d(th - best_theta) <= 1e-14 && (leave < 0 || basis[k] < basis[leave]))) {
          best_theta = th; leave = k;
        }
      }
    }
    if (leave < 0) return false;
    basis[leave] = enter;

    for (int r = 0; r < 6; ++r)
      for (int k = 0; k < 6; ++k) B[r][k] = cols[basis[k]].c[r];
    if (!solve6x6(B, d, xB)) return false;
    for (int k = 0; k < 6; ++k) if (xB[k] < 0.0 && xB[k] > -1e-8) xB[k] = 0.0;
  }
  if (basis_out) for (int k = 0; k < 6; ++k) basis_out[k] = basis[k];
  if (xB_out)    for (int k = 0; k < 6; ++k) xB_out[k] = xB[k];
  return true;
}

inline Col6 make_col(double c0, double c1, double c2, double c3, double c4, double c5, double r, int node_idx = -1) {
  double n2 = c0*c0 + c1*c1 + c2*c2 + c3*c3 + c4*c4 + c5*c5;
  return {{c0, c1, c2, c3, c4, c5}, r, 1.0 / sqrt_approx(std::max(1e-30, n2)), node_idx};
}

} // namespace simplex6

struct NuSliceCaps {
  double nu = 0.0;
  size_t n_real = 0;
  std::vector<double> s_nodes;
  std::vector<double> caps_hi;
  std::vector<double> caps_lo;
  double Ls_hi = 0.0;
  std::vector<simplex6::Col6> base_cols;

  void precompute_maj_terms() {
    base_cols.clear();
    const size_t M = s_nodes.size();
    base_cols.reserve(2 * M + 12);

    const double rhoR = s_nodes.back() / 6.0;
    const double rR2 = rhoR * rhoR, rR3 = rR2 * rhoR, rR4 = rR2 * rR2, rR5 = rR4 * rhoR;
    base_cols.push_back(simplex6::make_col(0, 0, 0, 0, 1.0, 5.0 * rR2, 0.0));
    base_cols.push_back(simplex6::make_col(0, 0, 0, 1.0, 6.0 * rR2, 15.0 * rR4, 0.0));
    base_cols.push_back(simplex6::make_col(0, 0, 1.0, 2.0 * rhoR, 4.0 * rR3, 6.0 * rR5, 6.0 * Ls_hi));
    base_cols.push_back(simplex6::make_col(0, 0, -1.0, 0, 0, 0, -1000.0));
    base_cols.push_back(simplex6::make_col(0, 0, 0, -1.0, 0, 0, -1e6));
    base_cols.push_back(simplex6::make_col(0, 0, 0, 0, -1.0, 0, -1e8));
    base_cols.push_back(simplex6::make_col(0, 0, 0, 0, 0, -1.0, -1e8));

    for (size_t i = 0; i < M; ++i) {
      int stride = (i < n_real && s_nodes[i] <= 1.25) ? 1 : 2;
      if (i > 0 && i + 1 < M && i != n_real - 1 && (i % size_t(stride) != 0)) continue;
      double ds_l = (i > 0) ? (s_nodes[i] - s_nodes[i - 1]) : 0.0;
      double ds_r = (i + 1 < M) ? (s_nodes[i + 1] - s_nodes[i]) : 0.0;
      double du = std::max(ds_l, ds_r) / 6.0;
      double cc = 0.125 * du * du;
      double u1 = s_nodes[i] / 6.0, u2 = u1 * u1, u4 = u2 * u2, u6 = u4 * u2;
      if (i > 0) {
        base_cols.push_back(simplex6::make_col(1.0, 0.0, u1, u2, u4, u6, caps_hi[i], int(i)));
      }
      if (cc > 0.0) {
        base_cols.push_back(simplex6::make_col(1.0, 0.0, u1, u2 - 2.0*cc, u4 - 12.0*cc*u2, u6 - 30.0*cc*u4, caps_hi[i], int(i)));
      }
    }
  }
};

inline bool verify_plain_majorant_against_caps(const NuSliceCaps& sl, const PolyMaj& p) {
  if (p.a1 < 0.0 || p.a6 < 0.0) return false;
  const I SR(sl.s_nodes.back());
  const I SR2 = sq(SR), SR3 = SR2 * SR, SR4 = sq(SR2), SR5 = SR4 * SR;
  if ((I(p.a4) + I(5.0)*SR2*I(p.a6)).l < 0.0) return false;
  if ((I(p.a4) + I(15.0)*SR2*I(p.a6)).l < 0.0) return false;
  if ((I(p.a2) + I(6.0)*SR2*I(p.a4) + I(15.0)*SR4*I(p.a6)).l < 0.0) return false;
  if ((I(p.a1) + I(2.0)*SR*I(p.a2) + I(4.0)*SR3*I(p.a4) + I(6.0)*SR5*I(p.a6) - I(sl.Ls_hi)).l < 0.0) return false;

  const size_t M = sl.s_nodes.size();
  std::vector<I> p_val(M), p2_at(M);
  for (size_t i = 0; i < M; ++i) {
    I si(sl.s_nodes[i]), s2 = sq(si), s4 = sq(s2);
    p_val[i] = I(p.a0) + I(p.a1)*si + I(p.a2)*s2 + I(p.a4)*s4 + I(p.a6)*(s2*s4);
    p2_at[i] = I(2.0)*I(p.a2) + I(12.0)*I(p.a4)*s2 + I(30.0)*I(p.a6)*sq(s2);
  }
  if ((p_val[M - 1] - I(sl.caps_hi[M - 1])).l < 0.0) return false;
  for (size_t i = 0; i + 1 < M; ++i) {
    I ds = I(sl.s_nodes[i + 1]) - I(sl.s_nodes[i]);
    double M_pos = std::max({0.0, p2_at[i].h, p2_at[i + 1].h});
    I curv = rat_i(1, 8) * sq(ds) * I(M_pos);
    I d0 = p_val[i] - I(sl.caps_hi[i]);
    I d1 = p_val[i + 1] - I(sl.caps_hi[i + 1]);
    if (std::min(d0.l, d1.l) < curv.h) return false;
  }
  return true;
}

inline PolyMaj make_certified_majorant(const NuSliceCaps& sl, double a0_in, double a1_in, double a2_in, double a4_in, double a6_in) {
  double a1 = std::max(0.0, a1_in);
  double a6 = std::max(0.0, a6_in);
  double a2 = a2_in, a4 = a4_in;

  const I SR(sl.s_nodes.back());
  const I SR2 = sq(SR), SR3 = SR2 * SR, SR4 = sq(SR2), SR5 = SR4 * SR;
  const I c_y3 = I(5.0) * SR2;
  const I c_y2_4 = I(6.0) * SR2, c_y2_6 = I(15.0) * SR4;
  const I c_y1_2 = I(2.0) * SR,  c_y1_4 = I(4.0) * SR3, c_y1_6 = I(6.0) * SR5;

  while ((I(a4) + c_y3 * I(a6)).l < 0.0) {
    double gap = -(I(a4) + c_y3 * I(a6)).l / c_y3.l;
    a6 = ulp_up(add_up(a6, std::max(gap, 1e-15 * std::max(1.0, abs_d(a6)))));
  }
  while ((I(a2) + c_y2_4 * I(a4) + c_y2_6 * I(a6)).l < 0.0) {
    double gap = -(I(a2) + c_y2_4 * I(a4) + c_y2_6 * I(a6)).l;
    a2 = ulp_up(add_up(a2, std::max(gap, 1e-14 * (1.0 + c_y2_4.h * abs_d(a4) + c_y2_6.h * abs_d(a6)))));
  }
  while ((I(a1) + c_y1_2 * I(a2) + c_y1_4 * I(a4) + c_y1_6 * I(a6) - I(sl.Ls_hi)).l < 0.0) {
    double gap = -(I(a1) + c_y1_2 * I(a2) + c_y1_4 * I(a4) + c_y1_6 * I(a6) - I(sl.Ls_hi)).l;
    a1 = std::max(0.0, ulp_up(add_up(a1, std::max(gap, 1e-14 * (1.0 + c_y1_2.h * abs_d(a2) + c_y1_4.h * abs_d(a4) + c_y1_6.h * abs_d(a6))))));
  }

  auto eval_no_a0 = [&](I s) -> I {
    I s2 = sq(s), s4 = sq(s2);
    return I(a1)*s + I(a2)*s2 + I(a4)*s4 + I(a6)*(s2*s4);
  };
  auto eval_p2 = [&](I s) -> I {
    I s2 = sq(s);
    return I(2.0)*I(a2) + I(12.0)*I(a4)*s2 + I(30.0)*I(a6)*sq(s2);
  };

  double req_a0 = a0_in;
  const size_t M = sl.s_nodes.size();
  std::vector<I> p_rest(M), p2_at(M);
  for (size_t i = 0; i < M; ++i) {
    I si(sl.s_nodes[i]);
    p_rest[i] = eval_no_a0(si);
    p2_at[i]  = eval_p2(si);
  }
  for (size_t i = 0; i + 1 < M; ++i) {
    I ds = I(sl.s_nodes[i + 1]) - I(sl.s_nodes[i]);
    double M_pos = std::max({0.0, p2_at[i].h, p2_at[i + 1].h});
    I curv = rat_i(1, 8) * sq(ds) * I(M_pos);
    double need0 = (I(sl.caps_hi[i]) + curv - I(p_rest[i].l)).h;
    double need1 = (I(sl.caps_hi[i + 1]) + curv - I(p_rest[i + 1].l)).h;
    req_a0 = std::max({req_a0, need0, need1});
  }
  req_a0 = ulp_up(req_a0);

  for (size_t i = 0; i + 1 < M; ++i) {
    I ds = I(sl.s_nodes[i + 1]) - I(sl.s_nodes[i]);
    double M_pos = std::max({0.0, p2_at[i].h, p2_at[i + 1].h});
    I curv = rat_i(1, 8) * sq(ds) * I(M_pos);
    for (size_t idx : {i, i + 1}) {
      while ((I(req_a0) + p_rest[idx] - I(sl.caps_hi[idx])).l < curv.h) {
        double gap = sub_up(curv.h, (I(req_a0) + p_rest[idx] - I(sl.caps_hi[idx])).l);
        req_a0 = ulp_up(add_up(req_a0, std::max(gap, 1e-15 * std::max(1.0, abs_d(p_rest[idx].l)))));
      }
    }
  }
  while ((I(req_a0) + p_rest[M - 1] - I(sl.caps_hi[M - 1])).l < 0.0) {
    req_a0 = ulp_up(add_up(req_a0, 1e-14 * std::max(1.0, abs_d(p_rest[M - 1].l))));
  }

  PolyMaj out{req_a0, a1, a2, a4, a6};
  while (!verify_plain_majorant_against_caps(sl, out)) {
    out.a0 = ulp_up(add_up(out.a0, 1e-14 * std::max(1.0, abs_d(out.a0))));
  }
  require(verify_plain_majorant_against_caps(sl, out), "make_certified_majorant postcondition");
  return out;
}

inline PolyMaj solve_box_majorant(const NuSliceCaps& sl, double rho_hi, double kap_lo,
                                  double sig_a, double sig_b, double x_a, double x_b) {
  const double C6 = 4045313.0 / 100000.0;
  thread_local std::vector<simplex6::Col6> cols;
  cols.clear();
  cols.reserve(sl.base_cols.size() + 24);

  auto make_obj_col = [&](double sg, double xe) {
    double u1 = sg / 6.0, u2 = u1 * u1, u4 = u2 * u2, u6 = u4 * u2;
    double m2 = 2.0 + xe * xe;
    double m3 = 6.0 + 9.0 * xe * xe + C6 * xe * xe * xe;
    return simplex6::make_col(0.0, 1.0, -rho_hi * u1, -u2, -m2 * u4, -m3 * u6, -kap_lo * sg * sg, -1);
  };

  cols.push_back(simplex6::make_col(1.0, 0.0, 0.0, 0.0, 0.0, 0.0, sl.caps_hi[0], 0));
  cols.push_back(make_obj_col(sig_b, x_b));
  cols.push_back(simplex6::make_col(0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, -1));
  cols.push_back(simplex6::make_col(0.0, 0.0, 0.0, 1.0, 0.0, 0.0, -1e6, -1));
  cols.push_back(simplex6::make_col(0.0, 0.0, 0.0, 0.0, 1.0, 0.0, -1e8, -1));
  cols.push_back(simplex6::make_col(0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, -1));

  for (int ks = 0; ks <= 8; ++ks) {
    double sg = sig_a + (sig_b - sig_a) * (ks / 8.0);
    for (double xe : {x_a, x_b}) {
      if (ks == 8 && xe == x_b) continue;
      cols.push_back(make_obj_col(sg, xe));
    }
  }
  cols.insert(cols.end(), sl.base_cols.begin(), sl.base_cols.end());

  double y[6]{}, xB[6]{};
  int basis[6]{};
  bool ok = simplex6::solve_dual_simplex6(cols.data(), int(cols.size()), y, basis, xB);
  if (!ok) return make_certified_majorant(sl, sl.caps_hi[0], sl.Ls_hi, 0.0, 0.0, 0.0);
  return make_certified_majorant(sl, y[0], y[2] / 6.0, y[3] / 36.0, y[4] / 1296.0, y[5] / 46656.0);
}

struct BoxEval {
  double ub;
  double x_gap;
  double sig_osc;
};

inline double max_nu_slab_quad(double u0, double u1, I K_nu) {
  if (K_nu.h == 0.0) return std::max(u0, u1);
  require(K_nu.l > 0.0, "max_nu_slab_quad requires K_nu.l > 0");
  I diff = I(u1) - I(u0);
  if (diff.h <= -K_nu.h) return u0;
  if (diff.l >= K_nu.h)  return u1;
  I mid_val = I(0.5) * (I(u0) + I(u1)) + I(0.25) * K_nu + sq(diff) / (I(4.0) * K_nu);
  return std::max({u0, u1, mid_val.h});
}

inline BoxEval certify_box_bound_full(const PolyMaj& p0, const PolyMaj& p1, double nu0, double nu1,
                                      I rho_iv, I kap_iv, I eta_iv, double sig_a, double sig_b, double x_a, double x_b,
                                      double M0 = 0.0, double M1 = 0.0) {
  const I C6 = rat_i(4045313, 100000);
  const I K_nu = sq(I(nu1) - I(nu0)) / eta_iv;
  const I pen0 = sq(I(nu0)) / eta_iv;
  const I pen1 = sq(I(nu1)) / eta_iv;
  const I c24 = rat_i(1, 24);

  auto eval_sigma_sub = [&](double sa, double sb, double xe) -> double {
    I sig(sa, sb);
    double sm_d = (sa == sb) ? sa : (0.5 * (sa + sb));
    double rad_hi = (sa == sb) ? 0.0 : std::max(sub_up(sm_d, sa), sub_up(sb, sm_d));
    I sm(sm_d);
    I sym_d(-rad_hi, rad_hi);
    I x_iv(xe), x2 = sq(x_iv), x3 = x2 * x_iv;
    I m2 = I(2.0) + x2;
    I m3 = I(6.0) + I(9.0) * x2 + C6 * x3;
    I st0 = I(M0) * c24 * x2;
    I st1 = I(M1) * c24 * x2;

    auto eval_F_jet2 = [&](const PolyMaj& p, I pen, I st_c4) -> Jet<2> {
      Jet<2> sj = Jet<2>::var(sig);
      Jet<2> s2 = sq_j(sj), s4 = sq_j(s2), s6 = s2 * s4;
      return Jet<2>(I(p.a0) - pen) + Jet<2>(I(p.a1) * rho_iv) * sj
             + Jet<2>(I(p.a2) - kap_iv) * s2
             + Jet<2>(I(p.a4) * m2 + st_c4) * s4
             + Jet<2>(I(p.a6) * m3) * s6;
    };
    auto eval_pt = [&](const PolyMaj& p, I pen, I st_c4, I s_pt) -> std::pair<I, I> {
      Jet<1> sj = Jet<1>::var(s_pt);
      Jet<1> s2 = sq_j(sj), s4 = sq_j(s2), s6 = s2 * s4;
      Jet<1> r = Jet<1>(I(p.a0) - pen) + Jet<1>(I(p.a1) * rho_iv) * sj
                 + Jet<1>(I(p.a2) - kap_iv) * s2
                 + Jet<1>(I(p.a4) * m2 + st_c4) * s4
                 + Jet<1>(I(p.a6) * m3) * s6;
      return {r.c[0], r.c[1]};
    };
    Jet<2> j0_box = eval_F_jet2(p0, pen0, st0);
    auto [f0m, d0m] = eval_pt(p0, pen0, st0, sm);
    I U0_iv = f0m + sym_d * d0m + sq(sym_d) * j0_box.c[2];
    double u0 = std::min(j0_box.c[0].h, U0_iv.h);
    if (nu0 == nu1) return u0;

    Jet<2> j1_box = eval_F_jet2(p1, pen1, st1);
    auto [f1m, d1m] = eval_pt(p1, pen1, st1, sm);
    I U1_iv = f1m + sym_d * d1m + sq(sym_d) * j1_box.c[2];
    double u1 = std::min(j1_box.c[0].h, U1_iv.h);
    return max_nu_slab_quad(u0, u1, K_nu);
  };

  const int NS = 16;
  double hs = (sig_b - sig_a) / NS; // exact dyadic since sig_a, sig_b are dyadic!
  double ub_e[2] = {-1e300, -1e300};
  double sig_osc = 0.0;
  double xes[2] = {x_a, x_b};
  for (int ie = 0; ie < 2; ++ie) {
    double mn_s = 1e300, mx_s = -1e300;
    for (int k = 0; k < NS; ++k) {
      double s0 = sig_a + k * hs, s1 = (k == NS - 1) ? sig_b : (sig_a + (k + 1) * hs);
      double v = eval_sigma_sub(s0, s1, xes[ie]);
      mn_s = std::min(mn_s, v);
      mx_s = std::max(mx_s, v);
    }
    ub_e[ie] = mx_s;
    sig_osc = std::max(sig_osc, mx_s - mn_s);
  }
  return {std::max(ub_e[0], ub_e[1]), abs_d(ub_e[1] - ub_e[0]), sig_osc};
}

// ============================================================================
// 6. Zero-Libm-Arcsin Stein Majorant Verifier & Kelley-Simplex Solver (`(L1)-(L5)`)
// ============================================================================
struct SteinProfile {
  std::vector<double> y;
  std::vector<double> w;
  double M = 0.0;
  struct Piece { I alpha, beta, gamma; };
  std::vector<Piece> pcs;
  std::vector<I> V_at;

  void build() {
    size_t K = y.size() - 1;
    V_at.resize(K + 1);
    V_at[0] = I(0.0);
    for (size_t j = 0; j < K; ++j) {
      I dy = I(y[j + 1]) - I(y[j]);
      V_at[j + 1] = V_at[j] + I(0.5) * (I(w[j]) + I(w[j + 1])) * dy;
    }
    pcs.resize(K + 1);
    for (size_t j = 0; j < K; ++j) {
      I dy = I(y[j + 1]) - I(y[j]);
      I bet = (I(w[j + 1]) - I(w[j])) / dy;
      I alp = I(w[j]) - bet * I(y[j]);
      I gam = V_at[j] - alp * I(y[j]) - I(0.5) * bet * sq(I(y[j]));
      pcs[j] = {alp, bet, gam};
    }
    pcs[K] = {I(w[K]), I(0.0), V_at[K] - I(w[K]) * I(y[K])};
  }

  I eval_psi_stein(double s_val, double c_val) const {
    const I two_over_pi = I(2.0) / verified_pi();
    const I c_iv(c_val), M_iv(M), inv2M = inv_pos(I(2.0) * M_iv), invM = inv_pos(M_iv);
    if (s_val == 0.0) {
      I w0(w[0]);
      return -I(0.5) * c_iv * w0 - inv2M * sq(w0);
    }
    I s_iv(s_val), s2 = sq(s_iv), s3 = s2 * s_iv;
    size_t K = y.size() - 1;
    I total(0.0);
    auto eval_prim_pt = [](I u, I& as_u, I& R_u, I& I2_u, I& I3_u) {
      as_u = verified_asin_0_1(u);
      R_u = sqrt_one_minus_sq(u);
      I2_u = I(0.5) * (as_u - u * R_u);
      I2_u.l = std::max(0.0, I2_u.l);
      I u2 = sq(u);
      I3_u = (sq(u2) * (I(3.0) + u2)) / (I(3.0) * (I(2.0) + (I(2.0) + u2) * R_u));
      I3_u.l = std::max(0.0, I3_u.l);
    };
    I ua_iv(0.0), as_a(0.0), Ra(1.0), I2_a(0.0), I3_a(0.0);
    for (size_t j = 0; j <= K; ++j) {
      if (s_val <= y[j]) break;
      bool full_top = (j == K || s_val <= y[j + 1]);
      I ub_iv = full_top ? I(1.0) : (I(y[j + 1]) / s_iv);
      ub_iv.l = std::max(0.0, ub_iv.l); ub_iv.h = std::min(1.0, ub_iv.h);
      I as_b, Rb, I2_b, I3_b;
      if (full_top) {
        as_b = I(0.5) * verified_pi();
        Rb = I(0.0);
        I2_b = I(0.5) * as_b;
        I3_b = rat_i(2, 3);
      } else {
        eval_prim_pt(ub_iv, as_b, Rb, I2_b, I3_b);
      }

      I dI0 = as_b - as_a; dI0.l = std::max(0.0, dI0.l);
      I dI1 = Ra - Rb; dI1.l = std::max(0.0, dI1.l);
      if ((Ra + Rb).l > 0.0) {
        I dI1_rat = ((ub_iv - ua_iv) * (ub_iv + ua_iv)) / (Ra + Rb);
        double lo = std::max(dI1.l, dI1_rat.l), hi = std::min(dI1.h, dI1_rat.h);
        if (lo <= hi) dI1 = I(lo, hi);
      }
      I dI2 = I2_b - I2_a; dI2.l = std::max(0.0, dI2.l);
      I dI3 = I3_b - I3_a; dI3.l = std::max(0.0, dI3.l);

      const auto& pc = pcs[j];
      I h0 = -I(0.5) * c_iv * pc.alpha - inv2M * sq(pc.alpha);
      I h1 = pc.gamma - I(0.5) * c_iv * pc.beta - invM * pc.alpha * pc.beta;
      I h2 = pc.alpha - inv2M * sq(pc.beta);
      I h3 = I(0.5) * pc.beta;
      total = total + h0 * dI0 + (h1 * s_iv) * dI1 + (h2 * s2) * dI2 + (h3 * s3) * dI3;

      ua_iv = ub_iv; as_a = as_b; Ra = Rb; I2_a = I2_b; I3_a = I3_b;
    }
    return two_over_pi * total;
  }

  static void eval_hinge(double s_val, double yj, I two_over_pi, I& K_out, I& Kp_out) {
    if (s_val <= yj) { K_out = I(0.0); Kp_out = I(0.0); return; }
    I s_iv(s_val), y_iv(yj);
    I ratio = y_iv / s_iv; ratio.l = std::max(0.0, ratio.l); ratio.h = std::min(1.0, ratio.h);
    I ac = verified_acos_0_1(ratio);
    I rad = sqrti((s_iv - y_iv) * (s_iv + y_iv));
    I k = two_over_pi * (rad - y_iv * ac);
    k.l = std::max(0.0, k.l);
    K_out = k;
    Kp_out = two_over_pi * (rad / s_iv);
  }

  double min_Q_no_a0(double a1, double a2, double a4, double a6, double c_val,
                     const std::vector<double>& s_nodes, const std::vector<double>& caps_hi, double Ls_hi) const {
    if (a1 < 0.0 || a6 <= 0.0) return -1e100;
    const I pi_v = verified_pi(), two_over_pi = I(2.0) / pi_v;
    const I c_iv(c_val), M_iv(M), inv2M = inv_pos(I(2.0) * M_iv), invM = inv_pos(M_iv);
    size_t K = y.size() - 1;

    I hK0 = -I(0.5)*c_iv*pcs[K].alpha - inv2M*sq(pcs[K].alpha);
    I hK1 = pcs[K].gamma;
    I hK2 = pcs[K].alpha;
    I c1_eff = I(a1) + two_over_pi * hK1;
    I c2_eff = I(a2) + I(0.5) * hK2;
    I s30(30.0), s30_2 = sq(s30), s30_3 = s30_2*s30, s30_4 = sq(s30_2), s30_5 = s30_4*s30, s30_6 = sq(s30_3);
    I t1_c = (c1_eff - I(Ls_hi)) + I(2.0)*c2_eff*s30 + I(4.0)*I(a4)*s30_3 + I(6.0)*I(a6)*s30_5;
    I t2_c = c2_eff + I(6.0)*I(a4)*s30_2 + I(15.0)*I(a6)*s30_4;
    I t3_c = I(4.0)*I(a4)*s30 + I(20.0)*I(a6)*s30_3;
    I t4_c = I(a4) + I(15.0)*I(a6)*s30_2;
    if (t1_c.l < 0.0 || t2_c.l < 0.0 || t3_c.l < 0.0 || t4_c.l < 0.0) return -1e100;

    double D_max = 0.0;
    for (size_t j = 0; j < K; ++j) {
      const auto& pc = pcs[j];
      I dh0 = (-I(0.5)*c_iv*pc.alpha - inv2M*sq(pc.alpha)) - hK0;
      I dh1 = (pc.gamma - I(0.5)*c_iv*pc.beta - invM*pc.alpha*pc.beta) - hK1;
      I dh2 = (pc.alpha - inv2M*sq(pc.beta)) - hK2;
      I dh3 = I(0.5)*pc.beta;
      for (int sub = 0; sub < 16; ++sub) {
        double ya = y[j] + (y[j + 1] - y[j]) * (sub / 16.0);
        double yb = y[j] + (y[j + 1] - y[j]) * ((sub + 1) / 16.0);
        I yiv(ya, yb), y2 = sq(yiv);
        I diff = dh0 + dh1*yiv + dh2*y2 + dh3*(y2*yiv);
        D_max = std::max(D_max, abs_i(diff).h);
      }
    }
    I const_shift = hK0 - I(caps_hi.back()) - (I(D_max) * I(y[K])) / I(30.0);
    I t0_c = const_shift + c1_eff*s30 + c2_eff*s30_2 + I(a4)*s30_4 + I(a6)*s30_6;

    std::vector<I> J_jump(K + 1, I(0.0));
    for (size_t j = 1; j <= K; ++j)
      J_jump[j] = -(I(0.5) * c_iv + I(w[j]) * invM) * (pcs[j].beta - pcs[j - 1].beta);

    std::vector<double> h2_seg_max(K + 1, 0.0);
    for (size_t j = 0; j < K; ++j) {
      I e0 = I(2.0)*pcs[j].alpha - sq(pcs[j].beta)*invM + I(3.0)*pcs[j].beta*I(y[j]);
      I e1 = I(2.0)*pcs[j].alpha - sq(pcs[j].beta)*invM + I(3.0)*pcs[j].beta*I(y[j + 1]);
      h2_seg_max[j] = std::max({0.0, e0.h, e1.h});
    }
    h2_seg_max[K] = std::max(0.0, mul_up(2.0, w[K]));

    auto H2_plus = [&](double b) -> double {
      double mx = 0.0;
      for (size_t j = 0; j <= K; ++j) { if (y[j] >= b) break; mx = std::max(mx, h2_seg_max[j]); }
      return mx;
    };
    auto eval_prest = [&](double s) -> I {
      I si(s), s2 = sq(si), s4 = sq(s2);
      return I(a1)*si + I(a2)*s2 + I(a4)*s4 + I(a6)*(s2*s4);
    };
    auto eval_p2 = [&](double s) -> I {
      I si(s), s2 = sq(si);
      return I(2.0)*I(a2) + I(12.0)*I(a4)*s2 + I(30.0)*I(a6)*sq(s2);
    };

    std::vector<size_t> pos_j;
    for (size_t j = 1; j <= K; ++j) if (J_jump[j].h > 0.0) pos_j.push_back(j);
    const size_t NPJ = pos_j.size();
    struct PtEval {
      I Q;
      std::vector<I> K_v, Kp_v;
    };
    auto eval_pt_full = [&](double sv, double Uv) -> PtEval {
      PtEval pe;
      pe.Q = eval_prest(sv) + eval_psi_stein(sv, c_val) - I(Uv);
      pe.K_v.resize(NPJ); pe.Kp_v.resize(NPJ);
      for (size_t idx = 0; idx < NPJ; ++idx) {
        eval_hinge(sv, y[pos_j[idx]], two_over_pi, pe.K_v[idx], pe.Kp_v[idx]);
      }
      return pe;
    };

    std::vector<size_t> m_idx;
    for (size_t i = 0; i < s_nodes.size(); ++i) {
      double sv = s_nodes[i];
      if (i == 0 || i + 1 == s_nodes.size() || sv == 6.0) { m_idx.push_back(i); continue; }
      if (sv <= 0.65) { if (i % 2 == 0) m_idx.push_back(i); }
      else if (sv <= 2.0) { if (i % 4 == 0) m_idx.push_back(i); }
      else if (sv <= 8.0) { if (i % 2 == 0) m_idx.push_back(i); }
      else { m_idx.push_back(i); }
    }
    PtEval prev_P = eval_pt_full(s_nodes[m_idx[0]], caps_hi[m_idx[0]]);
    double best_min_ub = prev_P.Q.h;
    double global_min = t0_c.l;

    auto cell_lb = [&](auto& self, double sa, double sb, double Ua, double Ub, const PtEval& Pa, const PtEval& Pb, int depth) -> double {
      best_min_ub = std::min({best_min_ub, Pa.Q.h, Pb.Q.h});
      I width_iv = I(sb) - I(sa);
      I pos_hinge_err(0.0);
      for (size_t idx = 0; idx < NPJ; ++idx) {
        size_t j = pos_j[idx];
        if (sb <= y[j]) continue;
        I ej = Pb.K_v[idx] - Pa.K_v[idx] - Pa.Kp_v[idx] * width_iv;
        ej.l = std::max(0.0, ej.l);
        I Jpos(std::max(0.0, J_jump[j].l), J_jump[j].h);
        pos_hinge_err = pos_hinge_err + Jpos * ej;
      }
      double p2_max = std::max(eval_p2(sa).h, eval_p2(sb).h);
      double MR = std::max(0.0, (I(p2_max) + I(0.5) * I(H2_plus(sb))).h);
      I curv = rat_i(1, 8) * sq(width_iv) * I(MR);
      double lb = (I(std::min(Pa.Q.l, (Pb.Q - pos_hinge_err).l)) - curv).l;
      double osc = std::min(Pa.Q.l, Pb.Q.l) - lb;
      if (lb < best_min_ub - 8e-6 && osc > 8e-6 && depth < 9) {
        double sm = 0.5 * (sa + sb);
        double Um = (I(0.5) * (I(Ua) + I(Ub))).h;
        PtEval Pm = eval_pt_full(sm, Um);
        return std::min(self(self, sa, sm, Ua, Um, Pa, Pm, depth + 1),
                        self(self, sm, sb, Um, Ub, Pm, Pb, depth + 1));
      }
      return lb;
    };

    for (size_t q = 0; q + 1 < m_idx.size(); ++q) {
      size_t ia = m_idx[q], ib = m_idx[q + 1];
      double sa = s_nodes[ia], sb = s_nodes[ib];
      double Ua = caps_hi[ia], Ub = caps_hi[ib];
      PtEval next_P = eval_pt_full(sb, Ub);
      global_min = std::min(global_min, cell_lb(cell_lb, sa, sb, Ua, Ub, prev_P, next_P, 0));
      prev_P = std::move(next_P);
    }
    return global_min;
  }

  bool verify_at_c(double a0_base, double a1, double a2_rest, double d_a2, double a4, double a6,
                   double c_val, const NuSliceCaps& sl) const {
    double lb = min_Q_no_a0(a1, a2_rest, a4, a6, c_val, sl.s_nodes, sl.caps_hi, sl.Ls_hi);
    if (lb < -1e50) return false;
    I intercept = I(a0_base) + I(d_a2) * I(c_val);
    return (intercept + I(lb)).l >= 0.0;
  }
};

template <int NW>
struct CertifiedSteinMaj {
  PolyMaj poly{};
  double a0_base = 0.0, a2_rest = 0.0, d_a2 = 0.0;
  SteinProfile sp;
  std::array<double, NW> u_unit{};
  bool valid = false;
};

namespace stein_cg {

template <int MAX_D>
struct DynCol {
  std::array<double, MAX_D> c{};
  double r = 0.0;
  double inv_norm = 1.0;
  int kind = 0;
  int ic = 0;
  int meta = 0;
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

template <int MAX_D>
inline bool solve_dual_simplex_dyn(int D, const std::vector<DynCol<MAX_D>>& cols, double y_out[MAX_D],
                                   int basis_out[MAX_D], double xB_out[MAX_D]) {
  double d[MAX_D]{};
  d[0] = 1.0; d[1] = 1.0;
  for (int k = 0; k < D; ++k) basis_out[k] = k;
  {
    double B[MAX_D][MAX_D]{};
    for (int r = 0; r < D; ++r)
      for (int k = 0; k < D; ++k) B[r][k] = cols[size_t(basis_out[k])].c[size_t(r)];
    if (!solve_dense<MAX_D>(D, B, d, xB_out)) return false;
  }
  double best_dual = -1e300;
  int deg_pivots = 0;
  const int n_cols = int(cols.size());

  for (int iter = 0; iter < 3000; ++iter) {
    double BT[MAX_D][MAX_D]{}, rB[MAX_D]{};
    double cur_dual = 0.0;
    for (int k = 0; k < D; ++k) {
      rB[k] = cols[size_t(basis_out[k])].r;
      cur_dual += rB[k] * xB_out[k];
      for (int r = 0; r < D; ++r) BT[k][r] = cols[size_t(basis_out[k])].c[size_t(r)];
    }
    if (!solve_dense<MAX_D>(D, BT, rB, y_out)) return false;
    if (cur_dual > best_dual + 1e-12 * (1.0 + abs_d(best_dual))) {
      best_dual = cur_dual; deg_pivots = 0;
    } else ++deg_pivots;

    int enter = -1;
    double best_score = 1e-10;
    bool bland = (deg_pivots >= 20);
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
      for (int k = 0; k < D; ++k) B[r][k] = cols[size_t(basis_out[k])].c[size_t(r)];
    if (!solve_dense<MAX_D>(D, B, cols[size_t(enter)].c.data(), u)) return false;

    int leave = -1;
    double best_theta = 1e300;
    for (int k = 0; k < D; ++k) {
      if (u[k] > 1e-11) {
        double th = std::max(0.0, xB_out[k]) / u[k];
        if (th < best_theta - 1e-14 || (abs_d(th - best_theta) <= 1e-14 && (leave < 0 || basis_out[k] < basis_out[leave]))) {
          best_theta = th; leave = k;
        }
      }
    }
    if (leave < 0) return false;
    basis_out[leave] = enter;

    for (int r = 0; r < D; ++r)
      for (int k = 0; k < D; ++k) B[r][k] = cols[size_t(basis_out[k])].c[size_t(r)];
    if (!solve_dense<MAX_D>(D, B, d, xB_out)) return false;
    for (int k = 0; k < D; ++k) if (xB_out[k] < 0.0 && xB_out[k] > -1e-8) xB_out[k] = 0.0;
  }
  return true;
}

} // namespace stein_cg

template <int NW, int MAX_D>
CertifiedSteinMaj<NW> solve_stein_majorant_tpl(const std::array<double, NW>& KN, int NQ, int max_rounds,
                                               size_t compact_at, int s_stride_low, double gain_tol, double df_tol,
                                               const NuSliceCaps& sl, double rho_hi, double kap_lo,
                                               double sig_a, double sig_b, double x_a, double x_b,
                                               double stop_lp_val, const std::array<double, NW>* seed_u = nullptr) {
  // Snap sref to an exact 1/16 dyadic grid so yk[k] = sref * KN[k] is exact dyadic:
  int sref_i16 = std::clamp(int(0.5 * (sig_a + sig_b) * 16.0 + 0.5), 2, 32);
  double sref = double(sref_i16) / 16.0;
  std::vector<double> yk(NW);
  for (int k = 0; k < NW; ++k) yk[size_t(k)] = sref * KN[size_t(k)];

  std::array<double, NW> hK1_coef{};
  for (int j = 0; j < NW - 1; ++j) {
    double dy = yk[size_t(j + 1)] - yk[size_t(j)];
    hK1_coef[size_t(j)]     += 0.5 * dy;
    hK1_coef[size_t(j + 1)] += 0.5 * dy;
  }
  hK1_coef[NW - 1] -= yk[NW - 1];

  std::vector<size_t> s_idx;
  for (size_t i = 0; i < sl.s_nodes.size(); ++i) {
    double s = sl.s_nodes[i];
    int stride = (s < 1.25) ? s_stride_low : ((s < 2.0) ? std::min(2, s_stride_low) : 1);
    if (i == 0 || i == sl.n_real - 1 || i + 1 == sl.s_nodes.size() || (i % size_t(stride) == 0)) s_idx.push_back(i);
  }
  const size_t NS = s_idx.size();

  struct SPointTab {
    double s, cap_u, u1, u2, u4, u6;
    std::array<double, NW> L1{}, L0{}, Gd{}, Go{};
  };
  std::vector<SPointTab> tabs(NS);
  const double pi_d = 0.5 * (verified_pi().l + verified_pi().h);
  const double half_pi_d = 0.5 * pi_d;

  double pref_int[NW][NW]{};
  for (int j = 0; j < NW - 1; ++j) {
    double dy = yk[size_t(j + 1)] - yk[size_t(j)];
    for (int k = 0; k < NW; ++k) pref_int[j + 1][k] = pref_int[j][k];
    pref_int[j + 1][j]     += 0.5 * dy;
    pref_int[j + 1][j + 1] += 0.5 * dy;
  }
  for (size_t q = 0; q < NS; ++q) {
    auto& tb = tabs[q];
    tb.s = sl.s_nodes[s_idx[q]];
    double ds_l = (q > 0) ? (tb.s - sl.s_nodes[s_idx[q - 1]]) : 0.0;
    double ds_r = (q + 1 < NS) ? (sl.s_nodes[s_idx[q + 1]] - tb.s) : 0.0;
    double du = std::max(ds_l, ds_r) / 6.0, cc = 0.125 * du * du;
    double u1 = tb.s / 6.0, u2 = u1 * u1, u4 = u2 * u2, u6 = u4 * u2;
    tb.u1 = u1; tb.u2 = u2 - 2.0 * cc; tb.u4 = u4 - 12.0 * cc * u2; tb.u6 = u6 - 30.0 * cc * u4;
    double s2 = tb.s * tb.s;
    tb.cap_u = sl.caps_hi[s_idx[q]] + 4.0e-6 + 2e-7 * s2 + 5e-9 * s2 * s2;
    if (tb.s == 0.0) { tb.L0[0] = 1.0; tb.Gd[0] = 1.0; continue; }
    double th_a = 0.0;
    if (tb.s > yk[NW - 1]) {
      double ratio = std::clamp(yk[NW - 1] / tb.s, 0.0, 1.0);
      th_a = verified_acos_0_1(I(ratio)).l;
      double sin_a = sqrt_approx(std::max(0.0, 1.0 - ratio * ratio));
      double w0 = th_a / half_pi_d;
      double wy1 = (tb.s * sin_a) / half_pi_d;
      double wy2 = (0.5 * s2 * (th_a + sin_a * ratio)) / half_pi_d;
      for (int k = 0; k < NW; ++k) tb.L1[size_t(k)] += wy1 * pref_int[NW - 1][k];
      tb.L1[NW - 1] += wy2 - wy1 * yk[NW - 1];
      tb.L0[NW - 1] += w0;
      tb.Gd[NW - 1] += w0;
    }
    const double dth = (half_pi_d - th_a) / NQ;
    const double wt = dth / half_pi_d;
    if (wt > 0.0) {
      for (int r = 0; r < NQ; ++r) {
        double theta = th_a + (r + 0.5) * dth;
        I s_th, c_th;
        sincos_small_nonneg(I(std::clamp(theta, 0.0, half_pi_d)), s_th, c_th);
        double y = tb.s * std::max(0.0, 0.5 * (c_th.l + c_th.h));
        int j = int(std::upper_bound(yk.begin(), yk.end(), y) - yk.begin()) - 1;
        j = std::clamp(j, 0, NW - 2);
        double dy = yk[size_t(j + 1)] - yk[size_t(j)], t = std::clamp((y - yk[size_t(j)]) / dy, 0.0, 1.0);
        double p0 = 1.0 - t, p1 = t;
        for (int k = 0; k <= j + 1; ++k) tb.L1[size_t(k)] += wt * y * pref_int[j][k];
        tb.L1[size_t(j)]     += wt * y * dy * (t - 0.5 * t * t);
        tb.L1[size_t(j + 1)] += wt * y * dy * (0.5 * t * t);
        tb.L0[size_t(j)] += wt * p0; tb.L0[size_t(j + 1)] += wt * p1;
        tb.Gd[size_t(j)] += wt * p0 * p0; tb.Gd[size_t(j + 1)] += wt * p1 * p1;
        tb.Go[size_t(j)] += wt * p0 * p1;
      }
    }
  }

  const double c_ends[2] = {sig_a * sig_a, sig_b * sig_b};
  const double C6 = 4045313.0 / 100000.0;
  struct ObjPt { double sg, xe, st_pen; };
  std::vector<ObjPt> obj_pts;
  for (int ks = 0; ks <= 4; ++ks) {
    double sg = sig_a + (sig_b - sig_a) * (ks / 4.0);
    for (double xe : {x_a, x_b})
      obj_pts.push_back({sg, xe, (sg*sg*sg*sg) * (xe*xe) / 24.0});
  }

  std::array<double, NW> Gd_bg{}, Go_bg{};
  {
    double wsum = 0.0;
    std::vector<double> ws_bg(NS);
    for (size_t q = 0; q < NS; ++q) {
      double s = tabs[q].s, u = (s / sref) * (s / sref);
      double ds = (q + 1 < NS) ? (tabs[q + 1].s - s) : 0.1;
      ws_bg[q] = ((2.0 * s / (sref * sref)) * expneg_scalar_lo(u) + 0.03 / (1.0 + 0.1 * s * s)) * ds;
      wsum += ws_bg[q];
    }
    for (size_t q = 0; q < NS; ++q) {
      double wt = ws_bg[q] / wsum;
      const auto& tb = tabs[q];
      for (int j = 0; j < NW; ++j) {
        Gd_bg[size_t(j)] += wt * tb.Gd[size_t(j)];
        if (j + 1 < NW) Go_bg[size_t(j)] += wt * tb.Go[size_t(j)];
      }
    }
  }

  std::vector<std::array<double, NW>> u_profs;
  if (seed_u != nullptr) u_profs.push_back(*seed_u);
  bool have_best = false;
  double best_lp_val = 1e300;
  double best_y6[6]{};
  double best_M = 0.0;
  std::array<double, NW> best_W{};
  std::array<double, NW> Gd_avg{}, Go_avg{}, ell_avg{};
  bool has_avg = false;

  auto eval_u_psi = [&](const std::array<double, NW>& u, int ic, size_t q) -> double {
    const auto& tb = tabs[q];
    double c_val = c_ends[ic], lin = 0.0, quad = 0.0;
    for (int k = 0; k < NW; ++k) {
      double uk = u[size_t(k)];
      lin += (tb.L1[size_t(k)] - 0.5 * c_val * tb.L0[size_t(k)]) * uk;
      double guk = tb.Gd[size_t(k)] * uk;
      if (k > 0) guk += tb.Go[size_t(k - 1)] * u[size_t(k - 1)];
      if (k + 1 < NW) guk += tb.Go[size_t(k)] * u[size_t(k + 1)];
      quad += 0.5 * uk * guk;
    }
    return lin - quad;
  };

  for (int round = 0; round <= max_rounds; ++round) {
    const int R = int(u_profs.size());
    const int D_cur = 6 + R;
    if (D_cur >= MAX_D) break;
    std::vector<stein_cg::DynCol<MAX_D>> cols;
    cols.reserve(2 * NS + 32);

    auto finalize_col = [&](stein_cg::DynCol<MAX_D> dc) {
      double n2 = 0.0;
      for (int k = 0; k < D_cur; ++k) n2 += dc.c[size_t(k)] * dc.c[size_t(k)];
      dc.inv_norm = 1.0 / sqrt_approx(std::max(1e-30, n2));
      cols.push_back(dc);
    };
    auto make_obj = [&](size_t oi) -> stein_cg::DynCol<MAX_D> {
      const auto& op = obj_pts[oi];
      double u1 = op.sg / 6.0, u2 = u1*u1, u4 = u2*u2, u6 = u4*u2;
      double m2 = 2.0 + op.xe*op.xe, m3 = 6.0 + 9.0*op.xe*op.xe + C6*op.xe*op.xe*op.xe;
      stein_cg::DynCol<MAX_D> dc{};
      dc.c = {0.0, 1.0, -rho_hi * u1, -u2, -m2 * u4, -m3 * u6};
      for (int r = 0; r < R; ++r) dc.c[size_t(6 + r)] = -op.st_pen;
      dc.r = -kap_lo * op.sg * op.sg;
      dc.kind = 1; dc.meta = int(oi);
      return dc;
    };
    auto make_maj = [&](int ic, size_t q) -> stein_cg::DynCol<MAX_D> {
      const auto& tb = tabs[q];
      stein_cg::DynCol<MAX_D> dc{};
      dc.c = {1.0, 0.0, tb.u1, tb.u2, tb.u4, tb.u6};
      for (int r = 0; r < R; ++r) dc.c[size_t(6 + r)] = eval_u_psi(u_profs[size_t(r)], ic, q);
      dc.r = tb.cap_u;
      dc.kind = 0; dc.ic = ic; dc.meta = int(q);
      return dc;
    };

    {
      stein_cg::DynCol<MAX_D> c0{}; c0.c[0] = 1.0; c0.r = -1e4; c0.kind = 2; finalize_col(c0);
      finalize_col(make_obj(obj_pts.size() - 1));
      stein_cg::DynCol<MAX_D> c2{}; c2.c[2] = 1.0; c2.r = 0.0;  c2.kind = 2; finalize_col(c2);
      stein_cg::DynCol<MAX_D> c3{}; c3.c[3] = 1.0; c3.r = -1e6; c3.kind = 2; finalize_col(c3);
      stein_cg::DynCol<MAX_D> c4{}; c4.c[4] = 1.0; c4.r = -1e8; c4.kind = 2; finalize_col(c4);
      stein_cg::DynCol<MAX_D> c5{}; c5.c[5] = 1.0; c5.r = 0.0;  c5.kind = 2; finalize_col(c5);
      for (int r = 0; r < R; ++r) {
        stein_cg::DynCol<MAX_D> cr{}; cr.c[size_t(6 + r)] = 1.0; cr.r = 0.0; cr.kind = 2; finalize_col(cr);
      }
    }
    for (size_t oi = 0; oi + 1 < obj_pts.size(); ++oi) finalize_col(make_obj(oi));
    int n_ic = (sig_a == sig_b) ? 1 : 2;
    for (int ic = 0; ic < n_ic; ++ic)
      for (size_t q = 0; q < NS; ++q) finalize_col(make_maj(ic, q));

    {
      stein_cg::DynCol<MAX_D> r2{}; r2.c[4] = 1.0; r2.c[5] = 125.0; r2.r = 0.0; r2.kind = 2; finalize_col(r2);
      stein_cg::DynCol<MAX_D> r3{}; r3.c[3] = 1.0; r3.c[4] = 150.0; r3.c[5] = 9375.0;
      for (int r = 0; r < R; ++r) r3.c[size_t(6 + r)] = 18.0 * u_profs[size_t(r)][NW - 1];
      r3.r = 0.0; r3.kind = 3; finalize_col(r3);
      stein_cg::DynCol<MAX_D> r4{}; r4.c[2] = 1.0; r4.c[3] = 10.0; r4.c[4] = 500.0; r4.c[5] = 18750.0;
      for (int r = 0; r < R; ++r) {
        double h1u = 0.0;
        for (int k = 0; k < NW; ++k) h1u += hK1_coef[size_t(k)] * u_profs[size_t(r)][size_t(k)];
        r4.c[size_t(6 + r)] = (12.0 / pi_d) * h1u + 180.0 * u_profs[size_t(r)][NW - 1];
      }
      r4.r = 6.0 * sl.Ls_hi + 1e-4; r4.kind = 4; finalize_col(r4);
      for (int k : {0, 2, 3, 4, 5}) {
        stein_cg::DynCol<MAX_D> ub{}; ub.c[size_t(k)] = -1.0; ub.r = -1e8; ub.kind = 2; finalize_col(ub);
      }
      for (int r = 0; r < R; ++r) {
        stein_cg::DynCol<MAX_D> ub{}; ub.c[size_t(6 + r)] = -1.0; ub.r = -200.0; ub.kind = 2; finalize_col(ub);
      }
    }

    int basis[MAX_D]{};
    double xB[MAX_D]{};
    double y_cur[MAX_D]{};
    if (!stein_cg::solve_dual_simplex_dyn<MAX_D>(D_cur, cols, y_cur, basis, xB)) break;

    double M_cur = 0.0;
    std::array<double, NW> W_cur{};
    for (int r = 0; r < R; ++r) {
      double mr = std::max(0.0, y_cur[6 + r]);
      M_cur += mr;
      for (int k = 0; k < NW; ++k) W_cur[size_t(k)] += mr * u_profs[size_t(r)][size_t(k)];
    }
    double lp_val = y_cur[0] + y_cur[1];
    if (R >= 1 && M_cur > 1e-10 && lp_val < best_lp_val) {
      have_best = true;
      best_lp_val = lp_val;
      for (int k = 0; k < 6; ++k) best_y6[k] = y_cur[k];
      best_M = M_cur;
      best_W = W_cur;
    }
    if (have_best && (best_lp_val <= stop_lp_val || round == max_rounds)) break;

    std::array<double, NW> Gd_cur{}, Go_cur{}, ell_cur{};
    double mu_st_pen = 0.0;
    for (int k = 0; k < D_cur; ++k) {
      double wt = xB[k];
      if (wt <= 1e-13) continue;
      const auto& col = cols[size_t(basis[k])];
      if (col.kind == 0) {
        const auto& tb = tabs[size_t(col.meta)];
        double cv = c_ends[col.ic];
        for (int j = 0; j < NW; ++j) {
          ell_cur[size_t(j)] += wt * (tb.L1[size_t(j)] - 0.5 * cv * tb.L0[size_t(j)]);
          Gd_cur[size_t(j)]  += wt * tb.Gd[size_t(j)];
          if (j + 1 < NW) Go_cur[size_t(j)] += wt * tb.Go[size_t(j)];
        }
      } else if (col.kind == 1) {
        mu_st_pen += wt * obj_pts[size_t(col.meta)].st_pen;
      } else if (col.kind == 3) {
        ell_cur[NW - 1] += wt * 18.0;
      } else if (col.kind == 4) {
        for (int j = 0; j < NW; ++j) ell_cur[size_t(j)] += wt * (12.0 / pi_d) * hK1_coef[size_t(j)];
        ell_cur[NW - 1] += wt * 180.0;
      }
    }
    if (!has_avg) { Gd_avg = Gd_cur; Go_avg = Go_cur; ell_avg = ell_cur; has_avg = true; }
    else {
      double th = 2.0 / (round + 3.0);
      for (int j = 0; j < NW; ++j) {
        Gd_avg[size_t(j)]  = (1.0 - th) * Gd_avg[size_t(j)]  + th * Gd_cur[size_t(j)];
        Go_avg[size_t(j)]  = (1.0 - th) * Go_avg[size_t(j)]  + th * Go_cur[size_t(j)];
        ell_avg[size_t(j)] = (1.0 - th) * ell_avg[size_t(j)] + th * ell_cur[size_t(j)];
      }
    }
    double w_cur = (round % 2 == 0) ? 0.35 : 0.75;
    double w_bg  = 0.015 / (1.0 + 0.4 * round);
    double w_avg = 1.0 - w_cur - w_bg;
    std::array<double, NW> Gd_bar{}, Go_bar{}, ell_bar{};
    for (int j = 0; j < NW; ++j) {
      Gd_bar[size_t(j)]  = w_cur * Gd_cur[size_t(j)]  + w_avg * Gd_avg[size_t(j)]  + w_bg * Gd_bg[size_t(j)] + 1e-7;
      Go_bar[size_t(j)]  = w_cur * Go_cur[size_t(j)]  + w_avg * Go_avg[size_t(j)]  + w_bg * Go_bg[size_t(j)];
      ell_bar[size_t(j)] = w_cur * ell_cur[size_t(j)] + w_avg * ell_avg[size_t(j)];
    }
    for (int j = 0; j + 1 < NW; ++j) {
      double reg = 2e-6;
      Gd_bar[size_t(j)]     += reg;
      Gd_bar[size_t(j + 1)] += reg;
      Go_bar[size_t(j)]     -= reg;
    }
    std::array<double, NW> diag = Gd_bar, rhs = ell_bar, u_new{};
    for (int j = 1; j < NW; ++j) {
      double m = Go_bar[size_t(j - 1)] / diag[size_t(j - 1)];
      diag[size_t(j)] -= m * Go_bar[size_t(j - 1)];
      rhs[size_t(j)]  -= m * rhs[size_t(j - 1)];
    }
    u_new[NW - 1] = rhs[NW - 1] / diag[NW - 1];
    for (int j = NW - 2; j >= 0; --j)
      u_new[size_t(j)] = (rhs[size_t(j)] - Go_bar[size_t(j)] * u_new[size_t(j + 1)]) / diag[size_t(j)];

    double q_bar = 0.0;
    for (int j = 0; j < NW; ++j) {
      double gu = Gd_bar[size_t(j)] * u_new[size_t(j)];
      if (j > 0) gu += Go_bar[size_t(j - 1)] * u_new[size_t(j - 1)];
      if (j + 1 < NW) gu += Go_bar[size_t(j)] * u_new[size_t(j + 1)];
      q_bar += u_new[size_t(j)] * gu;
    }
    if (q_bar > 1e-12 && mu_st_pen > 1e-12) {
      double beta_opt = std::clamp(sqrt_approx(2.0 * mu_st_pen / q_bar), 0.2, 4.0);
      for (int j = 0; j < NW; ++j) u_new[size_t(j)] *= beta_opt;
    }

    double gain = 0.0;
    for (int j = 0; j < NW; ++j) {
      double gu = Gd_cur[size_t(j)] * u_new[size_t(j)];
      if (j > 0) gu += Go_cur[size_t(j - 1)] * u_new[size_t(j - 1)];
      if (j + 1 < NW) gu += Go_cur[size_t(j)] * u_new[size_t(j + 1)];
      gain += ell_cur[size_t(j)] * u_new[size_t(j)] - 0.5 * u_new[size_t(j)] * gu;
    }
    if (round >= 4 && gain <= mu_st_pen + gain_tol) break;

    double max_mag = 1e-12;
    for (int k = 0; k < NW; ++k) max_mag = std::max(max_mag, abs_d(u_new[size_t(k)]));
    bool too_close = false;
    for (const auto& upf : u_profs) {
      double df = 0.0;
      for (int k = 0; k < NW; ++k) df = std::max(df, abs_d(u_new[size_t(k)] - upf[size_t(k)]));
      if (df <= df_tol * max_mag) { too_close = true; break; }
    }
    if (too_close) break;
    if (u_profs.size() >= compact_at && M_cur > 1e-10) {
      std::array<double, NW> u_inc{};
      for (int k = 0; k < NW; ++k) u_inc[size_t(k)] = W_cur[size_t(k)] / M_cur;
      std::vector<std::array<double, NW>> kept;
      kept.push_back(u_inc);
      for (size_t idx = u_profs.size() - 6; idx < u_profs.size(); ++idx) kept.push_back(u_profs[idx]);
      u_profs = std::move(kept);
    }
    u_profs.push_back(u_new);
  }

  CertifiedSteinMaj<NW> out;
  if (!have_best || best_M <= 1e-10) return out;
  for (int k = 0; k < NW; ++k) out.u_unit[size_t(k)] = best_W[size_t(k)] / best_M;
  out.sp.y = yk;
  out.sp.w.resize(NW);
  for (int k = 0; k < NW; ++k) {
    // Snap w[k] to exact 1/1048576 dyadic grid using pure integer truncation:
    double scaled = best_W[size_t(k)] * 1048576.0;
    int64_t wi = (scaled >= 0.0) ? int64_t(scaled + 0.5) : -int64_t(-scaled + 0.5);
    out.sp.w[size_t(k)] = double(wi) / 1048576.0;
  }
  out.sp.M = best_M;
  out.sp.build();

  double a1 = std::max(0.0, best_y6[2] / 6.0);
  double a2 = best_y6[3] / 36.0;
  double a4 = best_y6[4] / 1296.0;
  double a6 = std::max(1e-15, best_y6[5] / 46656.0);
  {
    const I two_over_pi = I(2.0) / verified_pi();
    const size_t K = NW - 1;
    I c1_eff_w = two_over_pi * out.sp.pcs[K].gamma;
    I c2_eff_w = I(0.5) * out.sp.pcs[K].alpha;
    I s30(30.0), s30_2 = sq(s30), s30_3 = s30_2*s30, s30_4 = sq(s30_2), s30_5 = s30_4*s30;
    while ((I(4.0)*I(a4)*s30 + I(20.0)*I(a6)*s30_3).l < 0.0 || (I(a4) + I(15.0)*I(a6)*s30_2).l < 0.0) {
      double need = std::max(0.0, -(I(a4) / (I(5.0) * s30_2)).l);
      a6 = ulp_up(add_up(std::max(a6, need), 1e-16));
    }
    while ((I(a2) + c2_eff_w + I(6.0)*I(a4)*s30_2 + I(15.0)*I(a6)*s30_4).l < 0.0) {
      double gap = -(I(a2) + c2_eff_w + I(6.0)*I(a4)*s30_2 + I(15.0)*I(a6)*s30_4).l;
      a2 = ulp_up(add_up(a2, std::max(gap, 1e-14)));
    }
    while (((I(a1) + c1_eff_w - I(sl.Ls_hi)) + I(2.0)*(I(a2) + c2_eff_w)*s30 + I(4.0)*I(a4)*s30_3 + I(6.0)*I(a6)*s30_5).l < 0.0) {
      double gap = -((I(a1) + c1_eff_w - I(sl.Ls_hi)) + I(2.0)*(I(a2) + c2_eff_w)*s30 + I(4.0)*I(a4)*s30_3 + I(6.0)*I(a6)*s30_5).l;
      a1 = std::max(0.0, ulp_up(add_up(a1, std::max(gap, 1e-14))));
    }
  }
  double c_lo = (sig_a == 0.0) ? 0.0 : mul_dn(sig_a, sig_a);
  double c_hi = mul_up(sig_b, sig_b);
  double lb_a = out.sp.min_Q_no_a0(a1, a2, a4, a6, c_lo, sl.s_nodes, sl.caps_hi, sl.Ls_hi);
  double lb_b = (c_hi == c_lo) ? lb_a : out.sp.min_Q_no_a0(a1, a2, a4, a6, c_hi, sl.s_nodes, sl.caps_hi, sl.Ls_hi);
  if (lb_a < -1e50 || lb_b < -1e50) return out;
  double need_a = ulp_up(add_up(-lb_a, 1e-14)), need_b = ulp_up(add_up(-lb_b, 1e-14));
  if (c_hi > c_lo + 1e-12) {
    I slope = (I(need_b) - I(need_a)) / (I(c_hi) - I(c_lo));
    double d_a2 = 0.5 * (slope.l + slope.h);
    double a0_need_a = (I(need_a) - I(d_a2) * I(c_lo)).h;
    double a0_need_b = (I(need_b) - I(d_a2) * I(c_hi)).h;
    double a0_aff = ulp_up(std::max(a0_need_a, a0_need_b));
    double a2_aff = ulp_up(add_up(a2, d_a2));
    out.a0_base = a0_aff;
    out.a2_rest = a2;
    out.d_a2 = d_a2;
    out.poly = {a0_aff, a1, a2_aff, a4, a6};
    require(out.sp.verify_at_c(out.a0_base, a1, out.a2_rest, out.d_a2, a4, a6, c_lo, sl), "Stein verify c_lo");
    require(out.sp.verify_at_c(out.a0_base, a1, out.a2_rest, out.d_a2, a4, a6, c_hi, sl), "Stein verify c_hi");
  } else {
    double a0_pt = ulp_up(std::max(need_a, need_b));
    out.a0_base = a0_pt;
    out.a2_rest = a2;
    out.d_a2 = 0.0;
    out.poly = {a0_pt, a1, a2, a4, a6};
    require(out.sp.verify_at_c(out.a0_base, a1, out.a2_rest, 0.0, a4, a6, c_lo, sl), "Stein verify pt");
  }
  out.valid = true;
  return out;
}

inline CertifiedSteinMaj<32> solve_stein_row_box(const NuSliceCaps& sl, double rho_hi, double kap_lo,
                                                 double sig_a, double sig_b, double x_a, double x_b,
                                                 double stop_lp_val, const std::array<double, 32>* seed_u = nullptr) {
  static constexpr std::array<double, 32> KN32 = {
    0.0, 3/64.0, 6/64.0, 10/64.0, 14/64.0, 18/64.0, 22/64.0, 26/64.0,
    30/64.0, 35/64.0, 40/64.0, 46/64.0, 52/64.0, 58/64.0, 64/64.0, 72/64.0,
    80/64.0, 90/64.0, 100/64.0, 112/64.0, 128/64.0, 148/64.0, 168/64.0, 192/64.0,
    224/64.0, 256/64.0, 304/64.0, 352/64.0, 416/64.0, 480/64.0, 560/64.0, 640/64.0
  };
  return solve_stein_majorant_tpl<32, 80>(KN32, 128, 60, 48, 2, 1e-6, 2e-4,
                                          sl, rho_hi, kap_lo, sig_a, sig_b, x_a, x_b, stop_lp_val, seed_u);
}

// ============================================================================
// 7. Nu-Slice Builder, Parallel Plain & Stein Covers, and Primal Witness Builder
// ============================================================================
inline NuSliceCaps build_nu_slice(const HalfTurnPolarEngine& eng, const HalfTurnPolarEngine::Row& rw,
                                  double nu, bool fine, bool use_ray30, int sub_threads = 1,
                                  double tol_override = -1.0, bool ultra_fine = false) {
  NuSliceCaps sl;
  sl.nu = nu;
  sl.Ls_hi = rw.Ls.h;
  if (ultra_fine) {
    for (int k = 0; k <= 768; ++k) sl.s_nodes.push_back(k / 2048.0);     // [0, 0.375], step 1/2048
    for (int k = 385; k <= 640; ++k) sl.s_nodes.push_back(k / 1024.0);   // (0.375, 0.625], step 1/1024
    for (int k = 321; k <= 640; ++k) sl.s_nodes.push_back(k / 512.0);    // (0.625, 1.25], step 1/512
    for (int k = 321; k <= 512; ++k) sl.s_nodes.push_back(k / 256.0);    // (1.25, 2.0], step 1/256
    for (int k = 129; k <= 384; ++k) sl.s_nodes.push_back(k / 64.0);     // (2.0, 6.0], step 1/64
  } else if (fine) {
    for (int k = 0; k <= 512; ++k) sl.s_nodes.push_back(k / 1024.0);     // [0, 0.5], step 1/1024
    for (int k = 257; k <= 640; ++k) sl.s_nodes.push_back(k / 512.0);    // (0.5, 1.25], step 1/512
    for (int k = 321; k <= 512; ++k) sl.s_nodes.push_back(k / 256.0);    // (1.25, 2.0], step 1/256
    for (int k = 129; k <= 384; ++k) sl.s_nodes.push_back(k / 64.0);     // (2.0, 6.0], step 1/64
  } else {
    for (int k = 0; k <= 320; ++k) sl.s_nodes.push_back(k / 256.0);
    for (int k = 161; k <= 256; ++k) sl.s_nodes.push_back(k / 128.0);
    for (int k = 65; k <= 192; ++k) sl.s_nodes.push_back(k / 32.0);
  }
  size_t n_real = sl.s_nodes.size();
  sl.n_real = n_real;
  if (use_ray30) {
    for (int k = 385; k <= 512; ++k) sl.s_nodes.push_back(k / 64.0);
    for (int k = 129; k <= 192; ++k) sl.s_nodes.push_back(k / 16.0);
    for (int k = 97; k <= 240; ++k) sl.s_nodes.push_back(k / 8.0);
  }

  sl.caps_hi.resize(sl.s_nodes.size());
  sl.caps_lo.resize(sl.s_nodes.size());
  std::vector<I> real_ivs(n_real);
  std::vector<std::pair<size_t, size_t>> batches;
  {
    size_t b = 0;
    while (b < n_real) {
      if (sl.s_nodes[b] == 0.0) { batches.push_back({b, b + 1}); ++b; continue; }
      double max_span = (sl.s_nodes[b] < 2.0) ? 0.0625 : 0.25;
      size_t e = b + 1;
      while (e < n_real && sl.s_nodes[e] - sl.s_nodes[b] <= max_span + 1e-12) ++e;
      batches.push_back({b, e});
      b = e;
    }
  }
  const double tol_c = (tol_override > 0.0) ? tol_override : (fine ? 5e-10 : 5e-9);
  if (sub_threads <= 1) {
    for (auto [b, e] : batches) eng.eval_psi5_batch(rw, I(nu), sl.s_nodes, b, e, real_ivs, tol_c);
  } else {
    size_t next_b = 0;
    std::mutex mtx;
    std::vector<std::thread> workers;
    for (int tid = 0; tid < sub_threads; ++tid) {
      workers.emplace_back([&]() {
        init_and_verify_fe_upward_thread();
        while (true) {
          size_t bi;
          { std::lock_guard<std::mutex> lk(mtx); if (next_b >= batches.size()) break; bi = next_b++; }
          eng.eval_psi5_batch(rw, I(nu), sl.s_nodes, batches[bi].first, batches[bi].second, real_ivs, tol_c);
        }
      });
    }
    for (auto& th : workers) th.join();
  }
  for (size_t i = 0; i < n_real; ++i) { sl.caps_lo[i] = real_ivs[i].l; sl.caps_hi[i] = real_ivs[i].h; }
  double c6 = sl.caps_hi[n_real - 1];
  for (size_t i = n_real; i < sl.s_nodes.size(); ++i) {
    sl.caps_lo[i] = 0.0;
    sl.caps_hi[i] = (I(c6) + I(sl.Ls_hi) * (I(sl.s_nodes[i]) - I(6.0))).h;
  }
  sl.precompute_maj_terms();
  return sl;
}

inline std::vector<NuSliceCaps> build_nu_slices_parallel(const HalfTurnPolarEngine& eng,
                                                         const HalfTurnPolarEngine::Row& rw,
                                                         const std::vector<double>& nu_grid,
                                                         bool fine, bool use_ray30, int n_threads = 8) {
  std::vector<NuSliceCaps> out(nu_grid.size());
  size_t next_i = 0;
  std::mutex mtx;
  std::vector<std::thread> workers;
  for (int tid = 0; tid < n_threads; ++tid) {
    workers.emplace_back([&]() {
      init_and_verify_fe_upward_thread();
      while (true) {
        size_t idx;
        { std::lock_guard<std::mutex> lk(mtx); if (next_i >= nu_grid.size()) break; idx = next_i++; }
        bool near_nu5 = (abs_d(nu_grid[idx] - rw.nu5.l) <= 0.006);
        bool ufine = fine && (rw.ell.l >= 0.834) && (abs_d(nu_grid[idx] - rw.nu5.l) <= 0.0016);
        bool sl_fine = fine && near_nu5;
        double sl_tol = ufine ? 2e-10 : (sl_fine ? 4e-10 : (use_ray30 ? (near_nu5 ? 1e-9 : 1e-8) : 1.5e-8));
        out[idx] = build_nu_slice(eng, rw, nu_grid[idx], sl_fine, use_ray30, 1, sl_tol, ufine);
      }
    });
  }
  for (auto& th : workers) th.join();
  return out;
}

struct SamplePlainBox {
  double nu0 = 0, nu1 = 0, sa = 0, sb = 0, xa = 0, xb = 0, ub_C = 0, SR = 6.0, Ls_hi = 0.0;
  PolyMaj p0{}, p1{};
};

struct SampleSteinBox {
  double nu0 = 0, nu1 = 0, sa = 0, sb = 0, xa = 0, xb = 0, ub_C = 0;
  PolyMaj p0{}, p1{};
  double a0_base0 = 0, a2_rest0 = 0, d_a2_0 = 0;
  double a0_base1 = 0, a2_rest1 = 0, d_a2_1 = 0;
  double M0 = 0, M1 = 0;
  std::vector<double> y0, w0, y1, w1;
};

inline std::pair<double, int> cover_single_plain_slab(const NuSliceCaps& sl0, const NuSliceCaps& sl1,
                                                      I rho_iv, I kap, I eta, double G_stop,
                                                      double two_beta2_eps1_hi, SamplePlainBox* out_worst = nullptr,
                                                      bool fail_fast = false) {
  const double SIG_MAX = 1.625;
  const double X_MAX = 415.0 / 64.0;
  struct Box {
    double sa, sb, xa, xb;
    BoxEval ev;
    int depth, stall_hits;
    PolyMaj p0, p1;
  };
  std::vector<Box> st;
  for (int is = 0; is < 4; ++is) {
    double sa = SIG_MAX * (is / 4.0), sb = SIG_MAX * ((is + 1) / 4.0);
    for (int ix = 0; ix < 4; ++ix) {
      double xa = X_MAX * (ix / 4.0), xb = X_MAX * ((ix + 1) / 4.0);
      PolyMaj p0 = solve_box_majorant(sl0, rho_iv.h, kap.l, sa, sb, xa, xb);
      PolyMaj p1 = solve_box_majorant(sl1, rho_iv.h, kap.l, sa, sb, xa, xb);
      BoxEval ev = certify_box_bound_full(p0, p1, sl0.nu, sl1.nu, rho_iv, kap, eta, sa, sb, xa, xb);
      st.push_back({sa, sb, xa, xb, ev, 0, 0, p0, p1});
    }
  }
  if (fail_fast) {
    std::sort(st.begin(), st.end(), [](const Box& a, const Box& b) { return a.ev.ub < b.ev.ub; });
  }
  double loc_ub = -1e300;
  Box worst_b{};
  int loc_cnt = 0;
  while (!st.empty()) {
    Box b = st.back(); st.pop_back();
    if (b.ev.ub <= G_stop || b.stall_hits >= 5 || b.depth >= 12 || ((b.sb - b.sa) <= 1.0/1024.0 && (b.xb - b.xa) <= 1.0/256.0)) {
      if (b.ev.ub > loc_ub) { loc_ub = b.ev.ub; worst_b = b; }
      ++loc_cnt;
      if (fail_fast && b.ev.ub > G_stop) break;
      continue;
    }
    auto make_child = [&](double nsa, double nsb, double nxa, double nxb) -> Box {
      PolyMaj c0 = solve_box_majorant(sl0, rho_iv.h, kap.l, nsa, nsb, nxa, nxb);
      PolyMaj c1 = solve_box_majorant(sl1, rho_iv.h, kap.l, nsa, nsb, nxa, nxb);
      BoxEval ev_new = certify_box_bound_full(c0, c1, sl0.nu, sl1.nu, rho_iv, kap, eta, nsa, nsb, nxa, nxb);
      BoxEval ev_par = certify_box_bound_full(b.p0, b.p1, sl0.nu, sl1.nu, rho_iv, kap, eta, nsa, nsb, nxa, nxb);
      const PolyMaj& u0 = (ev_par.ub < ev_new.ub) ? b.p0 : c0;
      const PolyMaj& u1 = (ev_par.ub < ev_new.ub) ? b.p1 : c1;
      BoxEval ev_best = (ev_par.ub < ev_new.ub) ? ev_par : ev_new;
      int sh = (b.depth >= 6 && ev_best.ub >= b.ev.ub - 1e-8) ? (b.stall_hits + 1) : 0;
      return {nsa, nsb, nxa, nxb, ev_best, b.depth + 1, sh, u0, u1};
    };
    bool split_x = (b.xb - b.xa > 1.0 / 256.0) &&
                   ((b.sb - b.sa <= 1.0 / 1024.0) || (b.ev.x_gap >= 0.5 * b.ev.sig_osc) ||
                    (b.ev.x_gap > 1e-7 && (b.xb - b.xa) > 4.0 * (b.sb - b.sa)));
    Box c1, c2;
    if (split_x) {
      double xm = 0.5 * (b.xa + b.xb);
      c1 = make_child(b.sa, b.sb, b.xa, xm);
      c2 = make_child(b.sa, b.sb, xm, b.xb);
    } else {
      double sm = 0.5 * (b.sa + b.sb);
      c1 = make_child(b.sa, sm, b.xa, b.xb);
      c2 = make_child(sm, b.sb, b.xa, b.xb);
    }
    if (fail_fast && c1.ev.ub > c2.ev.ub) std::swap(c1, c2);
    st.push_back(std::move(c1));
    st.push_back(std::move(c2));
  }
  if (out_worst != nullptr) {
    *out_worst = {sl0.nu, sl1.nu, worst_b.sa, worst_b.sb, worst_b.xa, worst_b.xb,
                  add_up(loc_ub, two_beta2_eps1_hi), sl0.s_nodes.back(), sl0.Ls_hi, worst_b.p0, worst_b.p1};
  }
  return {loc_ub, loc_cnt};
}

inline double run_plain_cover(const HalfTurnPolarEngine& eng, std::vector<NuSliceCaps>& slices,
                              const HalfTurnPolarEngine::Row& rw, I rho_iv, double C_stop_target,
                              bool use_ray30, int& out_boxes, SamplePlainBox* out_worst_box = nullptr,
                              int max_nu_depth = 3, bool fail_fast = false, int n_threads = 8) {
  I eps1 = rat_i(4, 5), eta = rat_i(341, 2500);
  I kap = I(1.0)/eps1 - (sq(rw.bA) + sq(rw.bB))/eta;
  require(kap.l > 0.0, "kappa_r > 0");
  double two_beta2_eps1_hi = (I(2.0) * sq(rw.beta) / eps1).h;
  double G_stop = sub_dn(C_stop_target, two_beta2_eps1_hi);

  const double SIG_MAX = 1.625;
  const double X_MAX = 415.0 / 64.0;
  require(SIG_MAX >= (rw.Ls * rho_iv / kap).h, "SIG_MAX covers outer sigma");
  require(slices.front().nu <= -eta.h && slices.back().nu >= eta.h, "nu_grid covers [-eta, eta]");
  require(sq(I(X_MAX)).l >= 42.0, "X_MAX^2 >= 42");

  size_t n_slabs = slices.size() - 1;
  std::vector<size_t> slab_order(n_slabs);
  for (size_t j = 0; j < n_slabs; ++j) slab_order[j] = j;
  if (fail_fast) {
    std::sort(slab_order.begin(), slab_order.end(), [&](size_t a, size_t b) {
      return abs_d(slices[a].nu - rw.nu5.l) < abs_d(slices[b].nu - rw.nu5.l);
    });
  }
  std::vector<double> slab_ub(n_slabs, -1e300);
  std::vector<int> slab_boxes(n_slabs, 0);
  std::vector<SamplePlainBox> slab_worst(n_slabs);
  size_t next_idx = 0;
  bool found_exceed = false;
  std::mutex mtx;
  std::vector<std::thread> workers;
  for (int tid = 0; tid < n_threads; ++tid) {
    workers.emplace_back([&]() {
      init_and_verify_fe_upward_thread();
      while (true) {
        size_t j;
        {
          std::lock_guard<std::mutex> lk(mtx);
          if (next_idx >= n_slabs || (fail_fast && max_nu_depth == 0 && found_exceed)) break;
          j = slab_order[next_idx++];
        }
        auto [ub, cnt] = cover_single_plain_slab(slices[j], slices[j + 1], rho_iv, kap, eta, G_stop,
                                                 two_beta2_eps1_hi, &slab_worst[j], fail_fast);
        std::lock_guard<std::mutex> lk(mtx);
        slab_ub[j] = ub;
        slab_boxes[j] = cnt;
        if (ub > G_stop) found_exceed = true;
      }
    });
  }
  for (auto& th : workers) th.join();

  auto refine_slab = [&](auto& self, const NuSliceCaps& s0, const NuSliceCaps& s1,
                         double cur_ub, int cur_cnt, const SamplePlainBox& cur_w, int nu_depth)
      -> std::tuple<double, int, SamplePlainBox, std::vector<NuSliceCaps>> {
    if (cur_ub <= G_stop || nu_depth >= max_nu_depth) {
      return {cur_ub, cur_cnt, cur_w, {}};
    }
    double nu_mid = 0.5 * (s0.nu + s1.nu);
    NuSliceCaps smid = build_nu_slice(eng, rw, nu_mid, true, use_ray30, n_threads);
    SamplePlainBox wL{}, wR{};
    auto [ubL, cntL] = cover_single_plain_slab(s0, smid, rho_iv, kap, eta, G_stop, two_beta2_eps1_hi, &wL);
    auto [ubR, cntR] = cover_single_plain_slab(smid, s1, rho_iv, kap, eta, G_stop, two_beta2_eps1_hi, &wR);
    auto [fubL, fcntL, fwL, addL] = self(self, s0, smid, ubL, cntL, wL, nu_depth + 1);
    auto [fubR, fcntR, fwR, addR] = self(self, smid, s1, ubR, cntR, wR, nu_depth + 1);
    std::vector<NuSliceCaps> added = std::move(addL);
    added.push_back(std::move(smid));
    for (auto& x : addR) added.push_back(std::move(x));
    return {std::max(fubL, fubR), fcntL + fcntR, (fubL >= fubR) ? fwL : fwR, std::move(added)};
  };

  double g_ub = -1e300;
  out_boxes = 0;
  SamplePlainBox best_w{};
  std::vector<NuSliceCaps> new_slices;
  new_slices.reserve(slices.size() + 8);
  for (size_t j = 0; j < n_slabs; ++j) {
    new_slices.push_back(slices[j]);
    auto [fub, fcnt, fw, added] = refine_slab(refine_slab, slices[j], slices[j + 1],
                                              slab_ub[j], slab_boxes[j], slab_worst[j], 0);
    for (auto& x : added) new_slices.push_back(std::move(x));
    if (fub > g_ub) { g_ub = fub; best_w = fw; }
    out_boxes += fcnt;
  }
  new_slices.push_back(slices.back());
  if (new_slices.size() != slices.size()) slices = std::move(new_slices);
  if (out_worst_box) *out_worst_box = best_w;
  return add_up(g_ub, two_beta2_eps1_hi);
}

inline double run_stein_cover_fast(const std::vector<NuSliceCaps>& stein_slices,
                                   const HalfTurnPolarEngine::Row& rw, I rho_iv, double C_stop_target,
                                   int& out_boxes, int& out_stein_boxes,
                                   SampleSteinBox* out_sample_stein = nullptr, int n_threads = 8) {
  I eps1 = rat_i(4, 5), eta = rat_i(341, 2500);
  I kap = I(1.0)/eps1 - (sq(rw.bA) + sq(rw.bB))/eta;
  double two_beta2_eps1_hi = (I(2.0) * sq(rw.beta) / eps1).h;
  double G_stop = sub_dn(C_stop_target, two_beta2_eps1_hi);
  const double SIG_MAX = 1.625;
  const double X_MAX = 415.0 / 64.0;
  require(SIG_MAX >= (rw.Ls * rho_iv / kap).h, "SIG_MAX covers outer sigma (Stein)");
  require(stein_slices.front().nu <= -eta.h && stein_slices.back().nu >= eta.h, "stein nu_grid covers [-eta, eta]");
  require(sq(I(X_MAX)).l >= 42.0, "X_MAX^2 >= 42");

  const size_t n_slabs = stein_slices.size() - 1;
  struct TaskBox { size_t j; double sa, sb, xa, xb; };
  std::vector<TaskBox> init_tasks;
  for (size_t j = 0; j < n_slabs; ++j) {
    for (int is = 0; is < 4; ++is) {
      double sa = SIG_MAX * (is / 4.0), sb = SIG_MAX * ((is + 1) / 4.0);
      for (int ix = 0; ix < 4; ++ix) {
        double xa = X_MAX * (ix / 4.0), xb = X_MAX * ((ix + 1) / 4.0);
        init_tasks.push_back({j, sa, sb, xa, xb});
      }
    }
  }

  double global_ub = -1e300;
  int total_boxes = 0, total_stein = 0;
  SampleSteinBox best_st{};
  bool have_st_sample = false;
  size_t next_t = 0;
  std::mutex mtx;
  std::vector<std::thread> workers;
  for (int tid = 0; tid < n_threads; ++tid) {
    workers.emplace_back([&]() {
      init_and_verify_fe_upward_thread();
      double loc_ub = -1e300;
      int loc_cnt = 0, loc_st = 0;
      SampleSteinBox loc_sample{};
      bool loc_has_sample = false;
      while (true) {
        TaskBox tb;
        { std::lock_guard<std::mutex> lk(mtx); if (next_t >= init_tasks.size()) break; tb = init_tasks[next_t++]; }
        size_t j = tb.j;
        double nu0 = stein_slices[j].nu, nu1 = stein_slices[j + 1].nu;
        bool single_nu = (nu0 == nu1);
        double K_nu_hi = single_nu ? 0.0 : (sq(I(nu1) - I(nu0)) / eta).h;
        double stop0 = G_stop + (sq(I(nu0)) / eta).l - 0.25 * K_nu_hi - 3e-4;
        double stop1 = G_stop + (sq(I(nu1)) / eta).l - 0.25 * K_nu_hi - 3e-4;

        struct Box {
          double sa, sb, xa, xb;
          BoxEval ev;
          int depth, stall_hits;
          PolyMaj p0, p1;
          bool has_seed = false;
          std::array<double, 32> seed0{}, seed1{};
        };
        PolyMaj ip0 = solve_box_majorant(stein_slices[j], rho_iv.h, kap.l, tb.sa, tb.sb, tb.xa, tb.xb);
        PolyMaj ip1 = single_nu ? ip0 : solve_box_majorant(stein_slices[j + 1], rho_iv.h, kap.l, tb.sa, tb.sb, tb.xa, tb.xb);
        BoxEval iev = certify_box_bound_full(ip0, ip1, nu0, nu1, rho_iv, kap, eta, tb.sa, tb.sb, tb.xa, tb.xb);
        std::vector<Box> st;
        st.push_back({tb.sa, tb.sb, tb.xa, tb.xb, iev, 0, 0, ip0, ip1, false, {}, {}});

        while (!st.empty()) {
          Box b = st.back(); st.pop_back();
          if (b.ev.ub <= G_stop) {
            loc_ub = std::max(loc_ub, b.ev.ub);
            ++loc_cnt;
            continue;
          }
          bool try_stein = ((b.sb - b.sa) <= SIG_MAX / 32.0 + 1e-12 && (b.xb - b.xa) <= X_MAX / 16.0 + 1e-12 && b.sb >= 0.25);
          std::array<double, 32> next_s0 = b.seed0, next_s1 = b.seed1;
          bool next_has_seed = b.has_seed;
          if (try_stein) {
            double best_ub = b.ev.ub;
            bool used_stein = false;
            auto sm0 = solve_stein_row_box(stein_slices[j], rho_iv.h, kap.l, b.sa, b.sb, b.xa, b.xb, stop0, b.has_seed ? &b.seed0 : nullptr);
            auto sm1 = single_nu ? sm0 : solve_stein_row_box(stein_slices[j + 1], rho_iv.h, kap.l, b.sa, b.sb, b.xa, b.xb, stop1,
                                                             b.has_seed ? &b.seed1 : (sm0.valid ? &sm0.u_unit : nullptr));
            if (sm0.valid && sm1.valid) {
              next_s0 = sm0.u_unit; next_s1 = sm1.u_unit; next_has_seed = true;
              double ubs = certify_box_bound_full(sm0.poly, sm1.poly, nu0, nu1, rho_iv, kap, eta, b.sa, b.sb, b.xa, b.xb, sm0.sp.M, sm1.sp.M).ub;
              if (ubs < best_ub) {
                best_ub = ubs; used_stein = true;
                if (!loc_has_sample || ubs > loc_sample.ub_C - two_beta2_eps1_hi) {
                  loc_has_sample = true;
                  loc_sample = {nu0, nu1, b.sa, b.sb, b.xa, b.xb, add_up(ubs, two_beta2_eps1_hi),
                                sm0.poly, sm1.poly, sm0.a0_base, sm0.a2_rest, sm0.d_a2,
                                sm1.a0_base, sm1.a2_rest, sm1.d_a2,
                                sm0.sp.M, sm1.sp.M, sm0.sp.y, sm0.sp.w, sm1.sp.y, sm1.sp.w};
                }
              }
            }
            if (best_ub <= G_stop || b.depth >= 10 || ((b.sb - b.sa) <= SIG_MAX / 128.0 + 1e-12 && (b.xb - b.xa) <= X_MAX / 128.0 + 1e-12)) {
              loc_ub = std::max(loc_ub, best_ub);
              ++loc_cnt;
              if (used_stein) ++loc_st;
              continue;
            }
          }
          if ((b.sb < 0.25 && b.stall_hits >= 3) || b.depth >= 10) {
            loc_ub = std::max(loc_ub, b.ev.ub);
            ++loc_cnt;
            continue;
          }
          auto make_child = [&](double nsa, double nsb, double nxa, double nxb) -> Box {
            PolyMaj c0 = solve_box_majorant(stein_slices[j], rho_iv.h, kap.l, nsa, nsb, nxa, nxb);
            PolyMaj c1 = single_nu ? c0 : solve_box_majorant(stein_slices[j + 1], rho_iv.h, kap.l, nsa, nsb, nxa, nxb);
            BoxEval ev_new = certify_box_bound_full(c0, c1, nu0, nu1, rho_iv, kap, eta, nsa, nsb, nxa, nxb);
            BoxEval ev_par = certify_box_bound_full(b.p0, b.p1, nu0, nu1, rho_iv, kap, eta, nsa, nsb, nxa, nxb);
            const PolyMaj& u0 = (ev_par.ub < ev_new.ub) ? b.p0 : c0;
            const PolyMaj& u1 = (ev_par.ub < ev_new.ub) ? b.p1 : c1;
            BoxEval ev_best = (ev_par.ub < ev_new.ub) ? ev_par : ev_new;
            int sh = (b.depth >= 4 && ev_best.ub >= b.ev.ub - 1e-7) ? (b.stall_hits + 1) : 0;
            return {nsa, nsb, nxa, nxb, ev_best, b.depth + 1, sh, u0, u1, next_has_seed, next_s0, next_s1};
          };
          bool need_x = (b.xb - b.xa) > X_MAX / 16.0 + 1e-12;
          bool need_s = (b.sb - b.sa) > SIG_MAX / 32.0 + 1e-12;
          bool split_x = need_x && (!need_s || ((b.xb - b.xa) / (X_MAX / 16.0) >= (b.sb - b.sa) / (SIG_MAX / 32.0)));
          if (!need_x && !need_s) {
            split_x = ((b.xb - b.xa) / (X_MAX / 16.0) >= (b.sb - b.sa) / (SIG_MAX / 32.0));
          }
          if (split_x) {
            double xm = 0.5 * (b.xa + b.xb);
            st.push_back(make_child(b.sa, b.sb, b.xa, xm));
            st.push_back(make_child(b.sa, b.sb, xm, b.xb));
          } else {
            double sm = 0.5 * (b.sa + b.sb);
            st.push_back(make_child(b.sa, sm, b.xa, b.xb));
            st.push_back(make_child(sm, b.sb, b.xa, b.xb));
          }
        }
      }
      std::lock_guard<std::mutex> lk(mtx);
      global_ub = std::max(global_ub, loc_ub);
      total_boxes += loc_cnt;
      total_stein += loc_st;
      if (loc_has_sample && (!have_st_sample || loc_sample.ub_C > best_st.ub_C)) {
        have_st_sample = true;
        best_st = loc_sample;
      }
    });
  }
  for (auto& th : workers) th.join();
  out_boxes = total_boxes;
  out_stein_boxes = total_stein;
  if (out_sample_stein && have_st_sample) *out_sample_stein = best_st;
  return add_up(global_ub, two_beta2_eps1_hi);
}

// ============================================================================
// 8. Exact-Rational Multi-Atom Primal Witness Builder in L(sqrt(pi)/2)
// ============================================================================
struct PrimalWitness {
  int64_t sig_num = 0, sig_den = 1024;
  int64_t nu_num  = 0, nu_den  = 8192;
  struct Atom {
    int64_t r_num, r_den;
    std::string p_str;
    I psi_iv;
  };
  std::vector<Atom> atoms;
  double C_lb = 0.0;
};

inline std::string i128_to_str(__int128 v) {
  if (v == 0) return "0";
  bool neg = (v < 0);
  unsigned __int128 u = neg ? (unsigned __int128)(-v) : (unsigned __int128)(v);
  std::string s;
  while (u > 0) { s.push_back(char('0' + int(u % 10u))); u /= 10u; }
  if (neg) s.push_back('-');
  std::reverse(s.begin(), s.end());
  return s;
}

inline unsigned __int128 gcd_u128(unsigned __int128 a, unsigned __int128 b) {
  while (b != 0) { unsigned __int128 t = a % b; a = b; b = t; }
  return a;
}

inline std::string rat128_str(__int128 num, __int128 den) {
  require(den > 0, "rat128 den > 0");
  if (num == 0) return "0/1";
  unsigned __int128 un = (num < 0) ? (unsigned __int128)(-num) : (unsigned __int128)(num);
  unsigned __int128 g = gcd_u128(un, (unsigned __int128)den);
  __int128 sn = (num < 0) ? -__int128(un / g) : __int128(un / g);
  __int128 sd = __int128((unsigned __int128)den / g);
  return i128_to_str(sn) + "/" + i128_to_str(sd);
}

inline PrimalWitness build_primal_witness(const HalfTurnPolarEngine& eng,
                                          const HalfTurnPolarEngine::Row& rw,
                                          const std::vector<NuSliceCaps>& slices) {
  const I eps1 = rat_i(4, 5), eta = rat_i(341, 2500);
  const I kap = I(1.0)/eps1 - (sq(rw.bA) + sq(rw.bB))/eta;
  const double two_b2_lo = (I(2.0) * sq(rw.beta) / eps1).l;
  const I rho_star = I(0.5) * sqrti(verified_pi());
  const double rho_lo = rho_star.l;
  const double C6_val = 4045313.0 / 100000.0;

  std::vector<std::pair<int64_t, int64_t>> r_grid;
  for (int64_t m = 0; m <= 320; ++m) r_grid.push_back({m, 128});
  for (int64_t m = 81; m <= 212; ++m) r_grid.push_back({m, 32});
  for (int64_t m = 107; m <= 384; ++m) r_grid.push_back({m, 16});

  auto eval_lp_at = [&](size_t sl_idx, int64_t ks, double xe_raw,
                        double& out_val, std::vector<std::pair<size_t, double>>& out_act) -> bool {
    const auto& sl = slices[sl_idx];
    const double pen_nu = (sl.nu * sl.nu) / eta.l;
    const double sg = double(ks) / 1024.0;
    if (ks == 0) {
      out_val = sl.caps_lo[0] - pen_nu;
      out_act.clear();
      return true;
    }
    auto interp_psi_lo = [&](double sv) -> double {
      if (sv <= 0.0) return sl.caps_lo[0];
      if (sv >= sl.s_nodes[sl.n_real - 1]) {
        size_t n1 = sl.n_real - 1, n0 = sl.n_real - 2;
        double slope = (sl.caps_lo[n1] - sl.caps_hi[n0]) / (sl.s_nodes[n1] - sl.s_nodes[n0]);
        return sl.caps_lo[n1] + std::max(0.0, slope) * (sv - sl.s_nodes[n1]);
      }
      size_t hi = size_t(std::lower_bound(sl.s_nodes.begin(), sl.s_nodes.begin() + ptrdiff_t(sl.n_real), sv) - sl.s_nodes.begin());
      if (hi == 0) return sl.caps_lo[0];
      size_t lo = hi - 1;
      double t = (sv - sl.s_nodes[lo]) / (sl.s_nodes[hi] - sl.s_nodes[lo]);
      return (1.0 - t) * sl.caps_lo[lo] + t * sl.caps_lo[hi];
    };
    const double rho_in = rho_lo - 2e-6;
    double xe = std::clamp(xe_raw, 0.015, 6.4806);
    double m2_cap = 2.0 + xe * xe;
    double m3_cap = 6.0 + 9.0 * xe * xe + C6_val * xe * xe * xe - 1e-4;
    std::vector<simplex6::Col6> pcols;
    pcols.reserve(r_grid.size() + 10);
    pcols.push_back(simplex6::make_col(1.0, 0.0, 0.0, 0.0, 0.0, 0.0, sl.caps_lo[0] - pen_nu, 0));
    pcols.push_back(simplex6::make_col(0.0, 1.0, -rho_in / 4.0, -1.0 / 16.0, -m2_cap / 256.0, -m3_cap / 4096.0, -kap.h * sg * sg, -1));
    pcols.push_back(simplex6::make_col(0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, -1));
    pcols.push_back(simplex6::make_col(0.0, 0.0, 0.0, 1.0, 0.0, 0.0, -1e6, -1));
    pcols.push_back(simplex6::make_col(0.0, 0.0, 0.0, 0.0, 1.0, 0.0, -1e6, -1));
    pcols.push_back(simplex6::make_col(0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, -1));
    pcols.push_back(simplex6::make_col(0.0, 0.0, -1.0, 0.0, 0.0, 0.0, -1e5, -1));
    pcols.push_back(simplex6::make_col(0.0, 0.0, 0.0, -1.0, 0.0, 0.0, -1e6, -1));
    pcols.push_back(simplex6::make_col(0.0, 0.0, 0.0, 0.0, -1.0, 0.0, -1e6, -1));
    pcols.push_back(simplex6::make_col(0.0, 0.0, 0.0, 0.0, 0.0, -1.0, -1e6, -1));
    for (size_t ri = 1; ri < r_grid.size(); ++ri) {
      double rv = double(r_grid[ri].first) / double(r_grid[ri].second);
      double u1 = rv / 4.0, u2 = u1 * u1, u4 = u2 * u2, u6 = u4 * u2;
      pcols.push_back(simplex6::make_col(1.0, 0.0, u1, u2, u4, u6, interp_psi_lo(sg * rv) - pen_nu, int(ri)));
    }
    double y6[6]{}, xB6[6]{};
    int bas6[6]{};
    if (!simplex6::solve_dual_simplex6(pcols.data(), int(pcols.size()), y6, bas6, xB6)) return false;
    double wsum = 0.0;
    out_act.clear();
    for (int k = 0; k < 6; ++k) {
      int ri = pcols[size_t(bas6[k])].node_idx;
      if (ri >= 0 && xB6[k] > 1e-12) {
        out_act.push_back({size_t(ri), xB6[k]});
        wsum += xB6[k];
      }
    }
    if (abs_d(wsum - 1.0) > 1e-7 || out_act.empty()) return false;
    out_val = y6[0] + y6[1];
    return true;
  };

  size_t best_sl_idx = 0;
  int64_t best_ksig = 32;
  double best_dual_est = -1e30;
  struct ActR { int64_t rn, rd; double w; };
  std::vector<ActR> best_act;

  auto try_point = [&](size_t j, int64_t ks, double xe) {
    double val = -1e30;
    std::vector<std::pair<size_t, double>> act;
    if (eval_lp_at(j, ks, xe, val, act) && val > best_dual_est) {
      best_dual_est = val;
      best_sl_idx = j;
      best_ksig = ks;
      best_act.clear();
      for (auto [ri, w] : act) best_act.push_back({r_grid[ri].first, r_grid[ri].second, w});
    }
  };

  for (size_t j = 0; j < slices.size(); ++j) {
    if (slices[j].nu < -0.010 || slices[j].nu > 0.045) continue;
    for (int64_t ks = 0; ks <= 800; ks += 32) {
      for (double xe : {0.03, 1.2, 6.46}) try_point(j, ks, xe);
    }
    try_point(j, 32, 0.03);
  }
  size_t center_j = best_sl_idx;
  int64_t center_ks = best_ksig;
  for (int dj = -2; dj <= 2; ++dj) {
    int jj = int(center_j) + dj;
    if (jj < 0 || jj >= int(slices.size())) continue;
    for (int64_t dk = -32; dk <= 32; dk += 4) {
      int64_t ks = std::max<int64_t>(0, center_ks + dk);
      for (double xe : {0.02, 0.15, 0.6, 1.8, 4.0, 6.46}) try_point(size_t(jj), ks, xe);
    }
  }
  center_j = best_sl_idx;
  center_ks = best_ksig;
  for (int dj = -1; dj <= 1; ++dj) {
    int jj = int(center_j) + dj;
    if (jj < 0 || jj >= int(slices.size())) continue;
    for (int64_t dk = -4; dk <= 4; ++dk) {
      int64_t ks = std::max<int64_t>(0, center_ks + dk);
      for (double xe : {0.018, 0.05, 0.15, 0.4, 0.9, 1.6, 2.5, 4.5, 6.465}) try_point(size_t(jj), ks, xe);
    }
  }

  double nu_d = slices[best_sl_idx].nu;
  double nu_scaled = nu_d * 8192.0;
  int64_t nu_k = (nu_scaled >= 0.0) ? int64_t(nu_scaled + 0.5) : -int64_t(-nu_scaled + 0.5);
  require(double(nu_k) / 8192.0 == nu_d, "slice nu is exact k/8192");

  // Strictly interior dyadic 4-atom law r in {1/4, 1, 7/4, 11/4}:
  // E[U]=1, E[U^2]=41/20=2.05, E[U^3]=123/20=6.15 < 6.902, E[r]=191743/222750=0.860799... < sqrt(pi)/2!
  struct IntAtom { int64_t rn, rd; double w; };
  static const std::array<IntAtom, 4> INT4 = {{
    {1,  4, 1129.0   / 3375.0},
    {1,  1, 135523.0 / 259875.0},
    {7,  4, 125.0    / 891.0},
    {11, 4, 262.0    / 70875.0}
  }};

  struct RawAtom { int64_t rn, rd; double w; };
  std::vector<RawAtom> raw;
  auto add_raw = [&](int64_t rn, int64_t rd, double w) {
    int64_t g = std::gcd(rn, rd); rn /= g; rd /= g;
    for (auto& a : raw) {
      if (a.rn == rn && a.rd == rd) { a.w += w; return; }
    }
    raw.push_back({rn, rd, w});
  };
  double w_act_sum = 0.0;
  for (const auto& a : best_act) w_act_sum += a.w;
  const double eps_mix = 1e-6;
  if (w_act_sum > 1e-9) {
    for (const auto& a : best_act) add_raw(a.rn, a.rd, (1.0 - eps_mix) * (a.w / w_act_sum));
    for (const auto& ia : INT4) add_raw(ia.rn, ia.rd, eps_mix * ia.w);
  } else {
    for (const auto& ia : INT4) add_raw(ia.rn, ia.rd, ia.w);
  }
  std::sort(raw.begin(), raw.end(), [](const RawAtom& a, const RawAtom& b) {
    return double(a.rn) / a.rd < double(b.rn) / b.rd;
  });

  auto build_exact_weights = [&](double mix_interior, std::vector<RawAtom>& cur_out,
                                 std::vector<std::string>& p_strs_out) -> bool {
    std::vector<RawAtom> cur = raw;
    if (mix_interior > 0.0) {
      for (auto& a : cur) a.w *= (1.0 - mix_interior);
      auto add_c = [&](int64_t rn, int64_t rd, double w) {
        int64_t g = std::gcd(rn, rd); rn /= g; rd /= g;
        for (auto& a : cur) if (a.rn == rn && a.rd == rd) { a.w += w; return; }
        cur.push_back({rn, rd, w});
      };
      for (const auto& ia : INT4) add_c(ia.rn, ia.rd, mix_interior * ia.w);
      std::sort(cur.begin(), cur.end(), [](const RawAtom& a, const RawAtom& b) {
        return double(a.rn) / a.rd < double(b.rn) / b.rd;
      });
    }
    int i0 = -1, i1 = -1;
    for (int i = 0; i < int(cur.size()); ++i) {
      if (cur[size_t(i)].rn < cur[size_t(i)].rd && (i0 < 0 || cur[size_t(i)].w > cur[size_t(i0)].w)) i0 = i;
      if (cur[size_t(i)].rn > cur[size_t(i)].rd && (i1 < 0 || cur[size_t(i)].w > cur[size_t(i1)].w)) i1 = i;
    }
    if (i0 < 0 || i1 < 0) return false;

    const __int128 QDEN = 10000000000ll;
    __int128 L_u = 1;
    for (const auto& a : cur) {
      __int128 u_den = __int128(a.rd) * __int128(a.rd);
      unsigned __int128 g = gcd_u128((unsigned __int128)L_u, (unsigned __int128)u_den);
      if (L_u > (__int128(1) << 52)) return false;
      L_u = (L_u / __int128(g)) * u_den;
    }
    std::vector<__int128> u_int(cur.size());
    for (size_t k = 0; k < cur.size(); ++k) {
      __int128 u_den = __int128(cur[k].rd) * __int128(cur[k].rd);
      u_int[k] = (L_u / u_den) * (__int128(cur[k].rn) * __int128(cur[k].rn));
    }

    std::vector<__int128> q_int(cur.size(), 0);
    __int128 sum_q_other = 0;
    __int128 sum_qu_other = 0;
    for (int k = 0; k < int(cur.size()); ++k) {
      if (k == i0 || k == i1) continue;
      int64_t qk = std::max<int64_t>(0, int64_t(cur[size_t(k)].w * double(QDEN) + 0.5));
      q_int[size_t(k)] = qk;
      sum_q_other += qk;
      sum_qu_other += __int128(qk) * u_int[size_t(k)];
    }
    __int128 rem_q  = QDEN - sum_q_other;
    __int128 rem_qu = QDEN * L_u - sum_qu_other;
    __int128 u0 = u_int[size_t(i0)], u1 = u_int[size_t(i1)];
    if (u1 <= u0 || rem_q <= 0) return false;

    __int128 num_p1 = rem_qu - rem_q * u0;
    __int128 num_p0 = rem_q * u1 - rem_qu;
    __int128 den_piv = QDEN * (u1 - u0);
    if (num_p0 < 0 || num_p1 < 0) return false;

    p_strs_out.resize(cur.size());
    for (int k = 0; k < int(cur.size()); ++k) {
      if (k == i0) p_strs_out[size_t(k)] = rat128_str(num_p0, den_piv);
      else if (k == i1) p_strs_out[size_t(k)] = rat128_str(num_p1, den_piv);
      else p_strs_out[size_t(k)] = rat128_str(q_int[size_t(k)], QDEN);
    }

    I m2_iv(0.0), m3_iv(0.0), er_iv(0.0);
    for (size_t k = 0; k < cur.size(); ++k) {
      I pk = rat_str_to_iv(p_strs_out[k]);
      I rk = rat_i(cur[k].rn, cur[k].rd);
      I uk = sq(rk);
      er_iv = er_iv + pk * rk;
      m2_iv = m2_iv + pk * sq(uk);
      m3_iv = m3_iv + pk * (uk * sq(uk));
    }
    if (m2_iv.l < 2.0 || m2_iv.h > 44.0) return false;
    if (er_iv.h > rho_lo) return false; // strictly below sqrt(pi)/2!
    I s_ex = m2_iv - I(2.0); s_ex.l = std::max(0.0, s_ex.l);
    I rhs_l3 = I(9.0) * m2_iv - I(12.0) + rat_i(4045313, 100000) * s_ex * sqrti(s_ex);
    if (m3_iv.h > rhs_l3.l) return false;

    cur_out = std::move(cur);
    return true;
  };

  std::vector<RawAtom> final_atoms;
  std::vector<std::string> p_strs;
  bool ok_w = false;
  for (double mix : {0.0, 1e-6, 1e-5, 1e-4, 1e-3, 1e-2, 1e-1, 1.0}) {
    if (build_exact_weights(mix, final_atoms, p_strs)) { ok_w = true; break; }
  }
  require(ok_w, "failed to construct admissible exact rational primal witness in L(sqrt(pi)/2)");

  PrimalWitness pw;
  pw.sig_num = best_ksig; pw.sig_den = 1024;
  pw.nu_num  = nu_k;      pw.nu_den  = 8192;

  I nu_iv(double(nu_k) / 8192.0);
  I sig_iv(double(best_ksig) / 1024.0);
  I c0 = rw.ell - I(2.0) * rw.beta + rw.sqrt3 * nu_iv;
  I c1 = rw.beta - rw.sqrt3 * nu_iv;
  I c2 = nu_iv * rw.inv_sqrt12;
  I T0 = sq(I(HalfTurnPolarEngine::R_max)), eT0 = expneg(T0);
  I g0(1.0), g1 = T0 + I(1.0), g2 = sq(T0) + I(2.0)*T0 + I(2.0);
  I g3 = T0*sq(T0) + I(3.0)*sq(T0) + I(6.0)*T0 + I(6.0);
  I base_tail = abs_i(c0)*g1 + abs_i(c1)*g2 + abs_i(c2)*g3;
  I s_tail_coef = abs_i(rw.a0)*g0 + (abs_i(rw.alp) + abs_i(rw.gamB))*g1;

  I sum_psi(0.0);
  for (size_t k = 0; k < final_atoms.size(); ++k) {
    I pk_iv = rat_str_to_iv(p_strs[k]);
    if (pk_iv.h == 0.0) continue;
    I rk_iv = rat_i(final_atoms[k].rn, final_atoms[k].rd);
    I sk_iv = sig_iv * rk_iv;
    I psi_k;
    if (sk_iv.h == 0.0) {
      psi_k = eng.eval_psi5_s0_1d(rw, nu_iv);
    } else {
      I acc(0.0);
      double s_dummy = 0.5 * (sk_iv.l + sk_iv.h);
      if (sk_iv.l == sk_iv.h) {
        for (int ir = 0; ir < HalfTurnPolarEngine::BASE_R; ++ir)
          for (int ju = 0; ju < HalfTurnPolarEngine::BASE_U; ++ju)
            eng.eval_cell_batch(rw, c0, c1, c2, sk_iv, &s_dummy, 1, &acc, 0, ir, ju, 5e-11);
        I tail_hi = I(2.0) * eT0 * (base_tail + sk_iv * s_tail_coef);
        psi_k = I(4.0) * acc + I(0.0, tail_hi.h);
      } else {
        std::vector<I> acc_ends(2, I(0.0));
        double s_ends[2] = {sk_iv.l, sk_iv.h};
        for (int ir = 0; ir < HalfTurnPolarEngine::BASE_R; ++ir)
          for (int ju = 0; ju < HalfTurnPolarEngine::BASE_U; ++ju)
            eng.eval_cell_batch(rw, c0, c1, c2, sk_iv, s_ends, 2, acc_ends.data(), 0, ir, ju, 5e-11);
        I pL = I(4.0) * acc_ends[0];
        I pR = I(4.0) * acc_ends[1] + I(0.0, (I(2.0)*eT0*(base_tail + I(sk_iv.h)*s_tail_coef)).h);
        I wid = I(sk_iv.h) - I(sk_iv.l);
        psi_k = I(std::max(0.0, (pL - rw.Ls * wid).l), (pR + rw.Ls * wid).h);
      }
    }
    pw.atoms.push_back({final_atoms[k].rn, final_atoms[k].rd, p_strs[k], psi_k});
    sum_psi = sum_psi + pk_iv * psi_k;
  }
  I G_lb_iv = sum_psi - kap * sq(sig_iv) - sq(nu_iv) / eta;
  pw.C_lb = add_dn(G_lb_iv.l, two_b2_lo);
  return pw;
}

// ============================================================================
// 9. Diffuse Gaussian Benchmark S_{5,j} Enclosure on Every Row
// ============================================================================
struct GaussBench {
  I S5_iv;
  I C_gauss_iv;
  double sig_star_dy = 0.0;
};

inline GaussBench enclose_gaussian_benchmark(const HalfTurnPolarEngine& eng,
                                             const HalfTurnPolarEngine::Row& rw,
                                             double sig_star_est, int n_threads = 8) {
  const I eps1 = rat_i(4, 5), eta = rat_i(341, 2500);
  const I kap = I(1.0)/eps1 - (sq(rw.bA) + sq(rw.bB))/eta;
  const I two_b2 = I(2.0) * sq(rw.beta) / eps1;
  const I pen_nu5 = sq(rw.nu5) / eta;

  // Build fine s-grid at interval rw.nu5 in parallel across n_threads:
  std::vector<double> s_grid;
  for (int k = 0; k <= 512; ++k) s_grid.push_back(k / 1024.0);     // [0, 0.5], 1/1024
  for (int k = 257; k <= 512; ++k) s_grid.push_back(k / 512.0);    // (0.5, 1.0], 1/512
  for (int k = 257; k <= 512; ++k) s_grid.push_back(k / 256.0);    // (1.0, 2.0], 1/256
  for (int k = 129; k <= 384; ++k) s_grid.push_back(k / 64.0);     // (2.0, 6.0], 1/64
  std::vector<I> psi_ivs(s_grid.size());
  std::vector<std::pair<size_t, size_t>> batches;
  {
    size_t b = 0;
    while (b < s_grid.size()) {
      if (s_grid[b] == 0.0) { batches.push_back({b, b + 1}); ++b; continue; }
      double max_span = (s_grid[b] < 2.0) ? 0.0625 : 0.25;
      size_t e = b + 1;
      while (e < s_grid.size() && s_grid[e] - s_grid[b] <= max_span + 1e-12) ++e;
      batches.push_back({b, e});
      b = e;
    }
  }
  {
    size_t next_b = 0;
    std::mutex mtx;
    std::vector<std::thread> workers;
    for (int tid = 0; tid < n_threads; ++tid) {
      workers.emplace_back([&]() {
        init_and_verify_fe_upward_thread();
        while (true) {
          size_t bi;
          { std::lock_guard<std::mutex> lk(mtx); if (next_b >= batches.size()) break; bi = next_b++; }
          eng.eval_psi5_batch(rw, rw.nu5, s_grid, batches[bi].first, batches[bi].second, psi_ivs, 5e-10);
        }
      });
    }
    for (auto& th : workers) th.join();
  }

  // Evaluate E_{u ~ Rayleigh}[Psi_5(sigma * u; nu_5)] for any exact dyadic sigma >= 0:
  // On u in [u_a, u_b] (512 panels on [0, 8]), weight int_{u_a}^{u_b} 2 u e^{-u^2} du = e^{-u_a^2} - e^{-u_b^2}!
  // Since Psi_5(. ; nu_5) is monotonically increasing? Wait: Psi_5(s; nu) = E|X + sD| + E|X - sD| IS EVEN AND CONVEX in s,
  // hence NONDECREASING on s >= 0!!
  // PROOF: Psi_5(0; nu) <= (1 - s/s') Psi_5(0; nu) + (s/s') Psi_5(s'; nu) and Psi_5(-s; nu) = Psi_5(s; nu), so
  // convexity + evenness => Psi_5(s; nu) is nondecreasing for all s >= 0!!
  // That gives an EXACT monotone bracket on every panel [u_a, u_b]:
  //   Psi_5(sigma * u_a) <= Psi_5(sigma * u) <= Psi_5(sigma * u_b) for all u in [u_a, u_b]!!
  const int NU_COARSE = 2048;
  const int NU_MID    = 16384;
  const int NU_FINE   = 131072;
  auto make_u_grid = [](int nu_cnt, std::vector<double>& u_out, std::vector<I>& w_out) {
    u_out.resize(size_t(nu_cnt + 1));
    w_out.resize(size_t(nu_cnt));
    double scale = 8.0 / double(nu_cnt);
    for (int m = 0; m <= nu_cnt; ++m) u_out[size_t(m)] = double(m) * scale;
    for (int m = 0; m < nu_cnt; ++m) {
      I ea = expneg(sq(I(u_out[size_t(m)])));
      I eb = expneg(sq(I(u_out[size_t(m + 1)])));
      I wp = ea - eb; wp.l = std::max(0.0, wp.l);
      w_out[size_t(m)] = wp;
    }
  };
  std::vector<double> u_pts_c, u_pts_m, u_pts_f;
  std::vector<I> w_panel_c, w_panel_m, w_panel_f;
  make_u_grid(NU_COARSE, u_pts_c, w_panel_c);
  make_u_grid(NU_MID,    u_pts_m, w_panel_m);
  make_u_grid(NU_FINE,   u_pts_f, w_panel_f);
  I e_tail = expneg(sq(I(8.0))); // e^{-64} ~ 1.6e-28

  auto eval_psi_at_s = [&](double sv) -> I {
    if (sv <= 0.0) return psi_ivs[0];
    if (sv >= 6.0) {
      I up_v = I(psi_ivs.back().h) + rw.Ls * (I(sv) - I(6.0));
      return I(psi_ivs.back().l, up_v.h);
    }
    size_t hi = size_t(std::lower_bound(s_grid.begin(), s_grid.end(), sv) - s_grid.begin());
    if (hi == 0) return psi_ivs[0];
    if (s_grid[hi] == sv) return psi_ivs[hi];
    size_t lo = hi - 1;
    I t = (I(sv) - I(s_grid[lo])) / (I(s_grid[hi]) - I(s_grid[lo]));
    I ch_hi = (I(1.0) - t) * I(psi_ivs[lo].h) + t * I(psi_ivs[hi].h);
    double lb1 = psi_ivs[lo].l;
    double lb2 = (I(psi_ivs[hi].l) - rw.Ls * (I(s_grid[hi]) - I(sv))).l;
    return I(std::max(lb1, lb2), ch_hi.h);
  };

  auto eval_B5_grid = [&](double sig, const std::vector<double>& u_pts, const std::vector<I>& w_panel) -> I {
    I acc(0.0);
    const size_t n_m = w_panel.size();
    for (size_t m = 0; m < n_m; ++m) {
      I sa = I(sig) * I(u_pts[m]);
      I sb = I(sig) * I(u_pts[m + 1]);
      I pa = eval_psi_at_s(sa.l);
      I pb = eval_psi_at_s(sb.h);
      acc = acc + w_panel[m] * I(pa.l, pb.h);
    }
    I tail_hi = e_tail * (I(psi_ivs[0].h) + rw.Ls * I(sig) * I(9.0));
    return acc + I(0.0, tail_hi.h);
  };

  int k_star = std::clamp(int(sig_star_est * 4096.0 + 0.5), 0, 6656);
  double sig_star_dy = double(k_star) / 4096.0;
  I B_star = eval_B5_grid(sig_star_dy, u_pts_f, w_panel_f);
  double S5_lo = (B_star - kap * sq(I(sig_star_dy)) - pen_nu5).l;

  // Rigorous upper bound over all sigma >= 0 via exact dyadic grid on [0, 1.625]
  // (1/256 globally + 1/4096 window around sig_star_est) + convexity of B_5(sigma):
  std::vector<double> sig_nodes;
  for (int k = 0; k <= 416; ++k) sig_nodes.push_back(double(k) / 256.0);
  for (int d = -16; d <= 16; ++d) {
    int kk = std::clamp(k_star + d, 0, 6656);
    sig_nodes.push_back(double(kk) / 4096.0);
  }
  std::sort(sig_nodes.begin(), sig_nodes.end());
  sig_nodes.erase(std::unique(sig_nodes.begin(), sig_nodes.end()), sig_nodes.end());
  std::vector<I> B_nodes(sig_nodes.size());
  for (size_t i = 0; i < sig_nodes.size(); ++i) {
    double d_sig = abs_d(sig_nodes[i] - sig_star_est);
    B_nodes[i] = (d_sig <= 0.015) ? eval_B5_grid(sig_nodes[i], u_pts_f, w_panel_f)
               : ((d_sig <= 0.08) ? eval_B5_grid(sig_nodes[i], u_pts_m, w_panel_m)
                                  : eval_B5_grid(sig_nodes[i], u_pts_c, w_panel_c));
    double cand_lo = (B_nodes[i] - kap * sq(I(sig_nodes[i])) - pen_nu5).l;
    if (cand_lo > S5_lo) { S5_lo = cand_lo; sig_star_dy = sig_nodes[i]; }
  }
  double S5_hi = -1e300;
  for (size_t i = 0; i + 1 < sig_nodes.size(); ++i) {
    I s0(sig_nodes[i]), s1(sig_nodes[i + 1]);
    I f0(B_nodes[i].h), f1(B_nodes[i + 1].h);
    I m = (f1 - f0) / (s1 - s0);
    I s_opt = m / (I(2.0) * kap);
    double e0 = (f0 - kap * sq(s0) - pen_nu5).h;
    double e1 = (f1 - kap * sq(s1) - pen_nu5).h;
    double seg_hi = std::max(e0, e1);
    if (s_opt.h > s0.l && s_opt.l < s1.h) {
      I sc(std::max(s0.l, s_opt.l), std::min(s1.h, s_opt.h));
      I val = f0 + m * (sc - s0) - kap * sq(sc) - pen_nu5;
      seg_hi = std::max(seg_hi, val.h);
    }
    S5_hi = std::max(S5_hi, seg_hi);
  }
  // Outer sigma >= 1.625 is already <= sigma = 0 since SIG_MAX >= Ls * (sqrt(pi)/2) / kap!
  require(S5_lo <= S5_hi, "Gaussian benchmark S5_lo <= S5_hi");
  I S5_iv(S5_lo, S5_hi);
  return {S5_iv, S5_iv + two_b2, sig_star_dy};
}

// ============================================================================
// 10. Pinned 25 g80 Rows (24 Active Rows of #12 + Auxiliary Row 0.6800) & Main
// ============================================================================
struct RowSpec {
  const char* tag;
  int64_t l_i, beta_i, bA_i, bB_i, nu5_i;
  double sig_star_est;
  bool in_27_cover;
  bool run_stein;
};

static const std::array<RowSpec, 25> G80_ROWS = {{
  {"0.6600", 591927,  67619, -52119, -30561,  4775, 0.472654, true,  true},
  {"0.6800", 615852,  74678, -55412, -32306,  5732, 0.454122, false, true},
  {"0.7000", 640510,  82216, -58798, -34086,  6827, 0.434215, true,  true},
  {"0.7200", 665915,  90240, -62275, -35902,  8076, 0.412738, true,  true},
  {"0.7400", 692094,  98761, -65846, -37758,  9488, 0.389443, true,  true},
  {"0.7600", 719080, 107787, -69517, -39655, 11078, 0.363964, true,  false},
  {"0.7800", 746877, 117329, -73289, -41602, 12857, 0.335837, true,  false},
  {"0.7900", 761084, 122299, -75210, -42593, 13821, 0.320570, true,  false},
  {"0.8000", 775503, 127400, -77163, -43602, 14840, 0.304322, true,  false},
  {"0.8100", 790129, 132638, -79142, -44622, 15913, 0.286954, true,  false},
  {"0.8200", 804967, 138013, -81155, -45661, 17043, 0.268234, true,  false},
  {"0.8300", 820028, 143523, -83211, -46721, 18236, 0.247809, true,  false},
  {"0.8400", 835281, 149179, -85281, -47798, 19487, 0.225338, true,  false},
  {"0.8425", 839136, 150619, -85812, -48072, 19810, 0.219299, true,  false},
  {"0.8450", 842992, 152059, -86344, -48346, 20138, 0.213071, true,  false},
  {"0.8475", 846873, 153512, -86871, -48621, 20471, 0.206618, true,  false},
  {"0.8500", 850748, 154978, -87396, -48897, 20804, 0.200035, true,  false},
  {"0.8525", 854653, 156455, -87929, -49177, 21143, 0.193149, true,  false},
  {"0.8550", 858557, 157933, -88462, -49456, 21487, 0.185984, true,  false},
  {"0.8600", 866425, 160923, -89567, -50019, 22190, 0.170644, true,  false},
  {"0.8650", 874335, 163953, -90649, -50589, 22909, 0.153737, true,  false},
  {"0.8700", 882296, 167021, -91756, -51166, 23646, 0.134614, true,  false},
  {"0.8750", 890308, 170127, -92864, -51748, 24401, 0.112133, true,  false},
  {"0.8800", 898376, 173273, -93998, -52337, 25175, 0.083606, true,  false},
  {"0.8860", 908023, 177340, -94778, -52697, 26172, 0.031705, true,  false}
}};

inline void run_startup_self_tests(const HalfTurnPolarEngine& eng) {
  init_and_verify_fe_upward_thread();

  // 1. Verify pi enclosure & sharp radius brackets:
  I pi_v = verified_pi();
  require(pi_v.width() < 2.5e-14 && pi_v.l > 3.14159265358978 && pi_v.h < 3.14159265358981, "pi self-test");
  I rho_true = I(0.5) * sqrti(pi_v);
  I rho_star_rat = rat_str_to_iv("88622692545276/100000000000000");
  I rho_886227 = rat_i(886227, 1000000);
  require(rho_true.h <= rho_star_rat.l && rho_star_rat.h < rho_886227.l,
          "sharp radius bracket sqrt(pi)/2 < 88622692545276/10^14 < 886227/10^6");

  // 2. Verify zero-libm arcsin across 513 points in [0, 1]:
  double prev_lo = 0.0;
  for (int k = 0; k <= 512; ++k) {
    double u = double(k) / 512.0;
    I as = verified_asin_0_1(I(u));
    require(as.width() < 5e-14 && as.h >= prev_lo, "verified_asin_0_1 self-test");
    prev_lo = as.l;
  }

  // 3. Verify max_nu_slab_quad near-equality boundary test:
  {
    double u0 = 1.0, u1 = 1.0001;
    I K_nu(0.0001, ulp_up(0.0001));
    double mq = max_nu_slab_quad(u0, u1, K_nu);
    require(mq >= u1, "max_nu_slab_quad boundary self-test");
  }

  // 4. Verify HalfTurnPolarEngine constant unit test == 2 across depths 0..4:
  for (int d = 0; d <= 4; ++d) {
    I u2 = eng.eval_unit_const_test(d);
    require(u2.l <= 2.0 && 2.0 <= u2.h && (d < 4 || u2.width() < 1e-8), "HalfTurnPolarEngine unit integral == 2");
  }

  // 5. Verify Row 0.8500 closed form at s = 0, nu = 0 and s = 0, nu = nu_5:
  const auto& rs85 = G80_ROWS[16]; // 0.8500
  HalfTurnPolarEngine::Row rw85(rat_i(rs85.l_i, 1000000), rat_i(rs85.beta_i, 1000000),
                                   rat_i(rs85.bA_i, 1000000), rat_i(rs85.bB_i, 1000000),
                                   rat_i(rs85.nu5_i, 1000000));
  I exact0 = sqrti(pi_v) * (rw85.ell - I(0.5) * rw85.beta);
  I r1d_0  = eng.eval_psi5_s0_1d(rw85, I(0.0));
  std::vector<double> s0_vec = {0.0};
  std::vector<I> r2d_0(1);
  eng.eval_psi5_batch(rw85, I(0.0), s0_vec, 0, 1, r2d_0, 5e-11, true);
  require(std::max({exact0.l, r1d_0.l, r2d_0[0].l}) <= std::min({exact0.h, r1d_0.h, r2d_0[0].h}),
          "Row 0.8500 s=0, nu=0 closed-form/1D/2D overlap self-test");
}

} // namespace g80law

int main(int argc, char** argv) {
  using namespace g80law;
  auto t_start = std::chrono::steady_clock::now();
  init_and_verify_fe_upward_thread();

  std::string cpp_path = "research/higher-degree/code/degree5-g80-law-caps-gemini-41f5/certify_g80_law_caps.cpp";
  std::string out_path = "research/higher-degree/code/degree5-g80-law-caps-gemini-41f5/certificate.json";
  int n_threads = 8;
  int only_row = -1;
  for (int i = 1; i < argc; ++i) {
    std::string a = argv[i];
    if (a == "--cpp" && i + 1 < argc) cpp_path = argv[++i];
    else if (a == "--out" && i + 1 < argc) out_path = argv[++i];
    else if (a == "--threads" && i + 1 < argc) n_threads = std::max(1, std::stoi(argv[++i]));
    else if (a == "--only-row" && i + 1 < argc) only_row = std::stoi(argv[++i]);
  }

  std::string cpp_sha = sha256::hash_file(cpp_path);
  HalfTurnPolarEngine eng;
  run_startup_self_tests(eng);
  std::cerr << "[init] FE_UPWARD + HalfTurnPolarEngine + zero-libm arcsin self-tests PASSED (cpp_sha256="
            << cpp_sha.substr(0, 16) << "...)\n";

  const I rho_star_iv = rat_str_to_iv("88622692545276/100000000000000");
  const I rho_886227_iv = rat_i(886227, 1000000);
  const I eps1_iv = rat_i(4, 5);

  // Build exact dyadic nu grids:
  // Row-centered plain cover nu grid (~65 slices spanning [-144/1024, +144/1024] > [-eta, +eta],
  // with 1/4096 fine window around rw.nu5 so K_nu / 4 ~ 1.1e-7 << tol_stop upfront):
  auto make_nu_grid_plain = [](double nu5_approx) {
    std::vector<double> g;
    for (int k = -144; k <= -32; k += 16) g.push_back(double(k) / 1024.0);
    for (int k = -24; k <= -4; k += 4)    g.push_back(double(k) / 1024.0);
    g.push_back(-2.0 / 1024.0);
    for (int k = 0; k <= 36; k += 2)      g.push_back(double(k) / 1024.0);
    for (int k = 40; k <= 64; k += 4)     g.push_back(double(k) / 1024.0);
    for (int k = 80; k <= 144; k += 16)   g.push_back(double(k) / 1024.0);
    int kc = int(nu5_approx * 4096.0 + 0.5);
    for (int d = -10; d <= 6; ++d)        g.push_back(double(kc + d) / 4096.0);
    std::sort(g.begin(), g.end());
    g.erase(std::unique(g.begin(), g.end()), g.end());
    return g;
  };

  // Stein cover nu grid for low-t rows 0.6600..0.7400 (where nu* in [0.004, 0.012]):
  std::vector<double> nu_grid_stein;
  for (int k = -144; k <= -32; k += 16) nu_grid_stein.push_back(double(k) / 1024.0);
  for (int k = -24; k <= -4; k += 4)    nu_grid_stein.push_back(double(k) / 1024.0);
  for (int k = 0; k <= 20; k += 2)      nu_grid_stein.push_back(double(k) / 1024.0);
  for (int k = 24; k <= 48; k += 4)     nu_grid_stein.push_back(double(k) / 1024.0);
  for (int k = 64; k <= 144; k += 16)   nu_grid_stein.push_back(double(k) / 1024.0);

  struct CertRowResult {
    RowSpec spec;
    PrimalWitness pw;
    GaussBench gb;
    double C_cert_star = 0.0;
    double C_cert_886227 = 0.0;
    double G_cert_star = 0.0;
    double G_cert_886227 = 0.0;
    int boxes_star = 0;
    int boxes_886227 = 0;
    bool has_stein = false;
    double C_cert_stein = 0.0;
    double G_cert_stein = 0.0;
    int boxes_stein = 0;
    int stein_used_boxes = 0;
    SamplePlainBox worst_plain{};
    SampleSteinBox worst_stein{};
    // Live negative controls on selected rows:
    double stein_psi_s0_hi = 0.0;
    double stein_psi_s05_hi = 0.0;
    bool has_gauss_reject_ctrl = false;
    double C_gauss_reject_ub = 0.0;
    bool has_false_rad_ctrl = false;
    double C_false_rad_085 = 0.0;
    bool cap_corrupt_rejected = false;
    bool stein_a0_corrupt_rejected = false;
    bool stein_c_corrupt_rejected = false;
    bool stein_ray_corrupt_rejected = false;
  };

  std::vector<CertRowResult> results;
  for (size_t idx = 0; idx < G80_ROWS.size(); ++idx) {
    if (only_row >= 0 && int(idx) != only_row) continue;
    const auto& sp = G80_ROWS[idx];
    auto t0 = std::chrono::steady_clock::now();
    HalfTurnPolarEngine::Row rw(rat_i(sp.l_i, 1000000), rat_i(sp.beta_i, 1000000),
                                   rat_i(sp.bA_i, 1000000), rat_i(sp.bB_i, 1000000),
                                   rat_i(sp.nu5_i, 1000000));
    double two_b2_lo = (I(2.0) * sq(rw.beta) / eps1_iv).l;

    // 1. Build NuSliceCaps in parallel across 8 threads:
    bool use_ray30_plain = sp.run_stein;
    std::vector<double> nu_grid_plain = make_nu_grid_plain(double(sp.nu5_i) / 1000000.0);
    std::vector<NuSliceCaps> slices = build_nu_slices_parallel(eng, rw, nu_grid_plain, true, use_ray30_plain, n_threads);

    // 2. Build exact-rational primal witness in L(sqrt(pi)/2):
    PrimalWitness pw = build_primal_witness(eng, rw, slices);

    // 3. Certify plain covers at rho_star = 88622692545276/10^14 and rho_886227 = 886227/10^6:
    double tol_stop = (sp.l_i >= 835000) ? 3.0e-6 : ((sp.l_i >= 760000) ? 3.0e-5 : 1.5e-4);
    int boxes_star = 0, boxes_886 = 0;
    SamplePlainBox wb_star{};
    double C_star = run_plain_cover(eng, slices, rw, rho_star_iv, add_up(pw.C_lb, tol_stop),
                                    use_ray30_plain, boxes_star, &wb_star, 0, false, n_threads);
    double C_886 = run_plain_cover(eng, slices, rw, rho_886227_iv, add_up(C_star, 2.5e-6),
                                   use_ray30_plain, boxes_886, nullptr, 0, false, n_threads);
    C_star = std::min(C_star, C_886);
    require(pw.C_lb <= C_star && C_star <= C_886, "primal/dual ordering C_lb <= C_star <= C_886227");

    // 4. Enclose diffuse Gaussian benchmark S_{5,j}:
    GaussBench gb = enclose_gaussian_benchmark(eng, rw, sp.sig_star_est, n_threads);

    CertRowResult res;
    res.spec = sp;
    res.pw = std::move(pw);
    res.gb = gb;
    res.C_cert_star = C_star;
    res.C_cert_886227 = C_886;
    res.G_cert_star = sub_up(C_star, two_b2_lo);
    res.G_cert_886227 = sub_up(C_886, two_b2_lo);
    res.boxes_star = boxes_star;
    res.boxes_886227 = boxes_886;
    res.worst_plain = wb_star;

    // 5. Optional zero-libm-arcsin Stein (L1)-(L5) cover on 0.6600..0.7400:
    if (sp.run_stein) {
      std::vector<NuSliceCaps> st_slices = build_nu_slices_parallel(eng, rw, nu_grid_stein, false, true, n_threads);
      int b_st = 0, b_st_used = 0;
      SampleSteinBox wst{};
      double C_st_stop = 0.25 * gb.C_gauss_iv.h + 0.75 * res.pw.C_lb;
      double C_st = run_stein_cover_fast(st_slices, rw, rho_star_iv, C_st_stop,
                                         b_st, b_st_used, &wst, n_threads);
      res.has_stein = true;
      res.C_cert_stein = C_st;
      res.G_cert_stein = sub_up(C_st, two_b2_lo);
      res.boxes_stein = b_st;
      res.stein_used_boxes = b_st_used;
      res.worst_stein = wst;
      require(C_st < res.pw.C_lb, "Stein C_cert strictly beats plain primal witness on low-t row");

      // Stein corruption negative controls on row 0.6600:
      if (std::string(sp.tag) == "0.6600" && b_st_used > 0) {
        size_t sl_match = 0;
        for (size_t q = 0; q < st_slices.size(); ++q)
          if (abs_d(st_slices[q].nu - wst.nu0) < abs_d(st_slices[sl_match].nu - wst.nu0)) sl_match = q;
        res.stein_psi_s0_hi  = st_slices[sl_match].caps_hi[0];
        res.stein_psi_s05_hi = st_slices[sl_match].caps_hi[128]; // s_nodes[128] = 128/256 = 0.5 exact!
        require(st_slices[sl_match].s_nodes[128] == 0.5, "st_slices s_nodes[128] == 0.5");
        SteinProfile sp0; sp0.y = wst.y0; sp0.w = wst.w0; sp0.M = wst.M0; sp0.build();
        double c_lo = (wst.sa == 0.0) ? 0.0 : mul_dn(wst.sa, wst.sa);
        double c_hi = mul_up(wst.sb, wst.sb);
        require(sp0.verify_at_c(wst.a0_base0, wst.p0.a1, wst.a2_rest0, wst.d_a2_0, wst.p0.a4, wst.p0.a6, c_lo, st_slices[sl_match]),
                "Stein positive control at c_lo");
        res.stein_a0_corrupt_rejected = !sp0.verify_at_c(wst.a0_base0 - 1e-4, wst.p0.a1, wst.a2_rest0, wst.d_a2_0, wst.p0.a4, wst.p0.a6, c_lo, st_slices[sl_match]);
        res.stein_c_corrupt_rejected  = !sp0.verify_at_c(wst.a0_base0, wst.p0.a1, wst.a2_rest0, wst.d_a2_0, wst.p0.a4, wst.p0.a6, 1.5 * c_hi + 0.25, st_slices[sl_match]);
        res.stein_ray_corrupt_rejected = !sp0.verify_at_c(wst.a0_base0, wst.p0.a1, wst.a2_rest0, wst.d_a2_0, -1e-4, 0.0, c_lo, st_slices[sl_match]);
        require(res.stein_a0_corrupt_rejected && res.stein_c_corrupt_rejected && res.stein_ray_corrupt_rejected,
                "Stein corruption controls must all be rejected");
      }
    }

    // 6. Live C++ negative controls on benchmark rows 0.6600, 0.7400, 0.8000, 0.8500:
    std::string tag_s(sp.tag);
    if (tag_s == "0.6600" || tag_s == "0.7400" || tag_s == "0.8000" || tag_s == "0.8500") {
      // (a) Lowering target to Gaussian benchmark C_gauss_hi (zero law gap) on 0.6600, 0.7400, 0.8000:
      if (tag_s != "0.8500") {
        int dummy_b = 0;
        double ub_rej = run_plain_cover(eng, slices, rw, rho_star_iv, gb.C_gauss_iv.h,
                                        use_ray30_plain, dummy_b, nullptr, 0, true, n_threads);
        require(ub_rej > gb.C_gauss_iv.h && res.pw.C_lb > gb.C_gauss_iv.h,
                "Gaussian-benchmark target rejected by both cover and primal witness on " + tag_s);
        res.has_gauss_reject_ctrl = true;
        res.C_gauss_reject_ub = ub_rej;
      }
      // (b) False unproved radius rho = 17/20 = 0.85 on 0.6600 & 0.7400:
      if (tag_s == "0.6600" || tag_s == "0.7400") {
        int dummy_b = 0;
        double c_false = run_plain_cover(eng, slices, rw, rat_i(17, 20), sub_dn(res.pw.C_lb, 1e-3),
                                         use_ray30_plain, dummy_b, nullptr, 0, false, n_threads);
        require(c_false < res.pw.C_lb, "false radius 0.85 produces cap strictly below true L(sqrt(pi)/2) primal witness");
        res.has_false_rad_ctrl = true;
        res.C_false_rad_085 = c_false;
      }
      // (c) Corrupting node caps downward by 1e-6 on 0.8500:
      if (tag_s == "0.8500") {
        size_t sl_match = 0;
        for (size_t q = 0; q < slices.size(); ++q)
          if (abs_d(slices[q].nu - wb_star.nu0) < abs_d(slices[sl_match].nu - wb_star.nu0)) sl_match = q;
        NuSliceCaps bad_sl = slices[sl_match];
        for (double& ch : bad_sl.caps_hi) ch = sub_dn(ch, 1e-6);
        bad_sl.precompute_maj_terms();
        PolyMaj bad_p = solve_box_majorant(bad_sl, rho_star_iv.h, 1.1, wb_star.sa, wb_star.sb, wb_star.xa, wb_star.xb);
        res.cap_corrupt_rejected = !verify_plain_majorant_against_caps(slices[sl_match], bad_p);
        require(res.cap_corrupt_rejected, "corrupted node caps (-1e-6) must be rejected against true caps");
      }
    }

    auto t1 = std::chrono::steady_clock::now();
    double sec = std::chrono::duration<double>(t1 - t0).count();
    std::cerr << std::fixed << std::setprecision(8)
              << "[row " << sp.tag << "] C_lb=" << res.pw.C_lb
              << " C_star=" << res.C_cert_star
              << " (gap=" << std::scientific << std::setprecision(2) << sub_up(res.C_cert_star, res.pw.C_lb) << ")"
              << std::fixed << std::setprecision(8)
              << " C_886227=" << res.C_cert_886227
              << (res.has_stein ? (" C_stein=" + std::to_string(res.C_cert_stein)) : "")
              << " boxes=" << res.boxes_star << " (" << std::setprecision(2) << sec << "s)" << std::endl;
    results.push_back(std::move(res));
  }

  // Export Row 0.8500 s=0, nu=0 closed-form / 1D / 2D sanity intervals:
  const auto& rs85_san = G80_ROWS[16];
  HalfTurnPolarEngine::Row rw85_san(rat_i(rs85_san.l_i, 1000000), rat_i(rs85_san.beta_i, 1000000),
                                    rat_i(rs85_san.bA_i, 1000000), rat_i(rs85_san.bB_i, 1000000),
                                    rat_i(rs85_san.nu5_i, 1000000));
  I s0_cf_iv  = sqrti(verified_pi()) * (rw85_san.ell - I(0.5) * rw85_san.beta);
  I s0_1d_iv  = eng.eval_psi5_s0_1d(rw85_san, I(0.0));
  std::vector<double> s0_vec_san = {0.0};
  std::vector<I> s0_2d_vec(1);
  eng.eval_psi5_batch(rw85_san, I(0.0), s0_vec_san, 0, 1, s0_2d_vec, 5e-11, true);

  // Write compact zero-float-compatible JSON receipt (`dyadic [sign, mant, exp2]` + exact rational strings):
  std::ofstream ofs(out_path, std::ios::binary);
  require(bool(ofs), "cannot open output JSON: " + out_path);
  ofs << "{\n";
  ofs << "  \"schema\": \"degree5-g80-law-caps-v1\",\n";
  ofs << "  \"agent_id\": \"gemini-41f5\",\n";
  ofs << "  \"cpp_sha256\": \"" << cpp_sha << "\",\n";
  ofs << "  \"witness\": {\n";
  ofs << "    \"name\": \"g80\",\n";
  ofs << "    \"eps1\": \"4/5\",\n";
  ofs << "    \"eta\": \"341/2500\",\n";
  ofs << "    \"tau\": \"1000/1403\",\n";
  ofs << "    \"C6_lean\": \"4045313/100000\",\n";
  ofs << "    \"rho_star_rat\": \"88622692545276/100000000000000\",\n";
  ofs << "    \"rho_886227\": \"886227/1000000\"\n";
  ofs << "  },\n";
  ofs << "  \"sanity_s0_row085_nu0\": {\n";
  ofs << "    \"closed_form_iv\": " << iv_json(s0_cf_iv) << ",\n";
  ofs << "    \"psi5_1d_iv\": " << iv_json(s0_1d_iv) << ",\n";
  ofs << "    \"psi5_2d_iv\": " << iv_json(s0_2d_vec[0]) << "\n";
  ofs << "  },\n";
  ofs << "  \"rows\": [\n";
  for (size_t i = 0; i < results.size(); ++i) {
    const auto& r = results[i];
    ofs << "    {\n";
    ofs << "      \"tag\": \"" << r.spec.tag << "\",\n";
    ofs << "      \"in_27_cover\": " << (r.spec.in_27_cover ? "true" : "false") << ",\n";
    ofs << "      \"ints\": [" << r.spec.l_i << "," << r.spec.beta_i << ","
        << r.spec.bA_i << "," << r.spec.bB_i << "," << r.spec.nu5_i << "],\n";
    ofs << "      \"C_lb_dy\": " << dy_json(r.pw.C_lb) << ",\n";
    ofs << "      \"C_cert_star_dy\": " << dy_json(r.C_cert_star) << ",\n";
    ofs << "      \"C_cert_886227_dy\": " << dy_json(r.C_cert_886227) << ",\n";
    ofs << "      \"G_cert_star_dy\": " << dy_json(r.G_cert_star) << ",\n";
    ofs << "      \"G_cert_886227_dy\": " << dy_json(r.G_cert_886227) << ",\n";
    ofs << "      \"boxes_star\": " << r.boxes_star << ",\n";
    ofs << "      \"boxes_886227\": " << r.boxes_886227 << ",\n";
    ofs << "      \"S5_gauss_iv\": " << iv_json(r.gb.S5_iv) << ",\n";
    ofs << "      \"C_gauss_iv\": " << iv_json(r.gb.C_gauss_iv) << ",\n";
    ofs << "      \"sig_star_dy\": " << dy_json(r.gb.sig_star_dy) << ",\n";
    ofs << "      \"has_stein\": " << (r.has_stein ? "true" : "false") << ",\n";
    if (r.has_stein) {
      ofs << "      \"C_cert_stein_dy\": " << dy_json(r.C_cert_stein) << ",\n";
      ofs << "      \"G_cert_stein_dy\": " << dy_json(r.G_cert_stein) << ",\n";
      ofs << "      \"boxes_stein\": " << r.boxes_stein << ",\n";
      ofs << "      \"stein_used_boxes\": " << r.stein_used_boxes << ",\n";
    }
    ofs << "      \"primal_witness\": {\n";
    ofs << "        \"sig\": \"" << r.pw.sig_num << "/" << r.pw.sig_den << "\",\n";
    ofs << "        \"nu\": \"" << r.pw.nu_num << "/" << r.pw.nu_den << "\",\n";
    ofs << "        \"atoms\": [\n";
    for (size_t k = 0; k < r.pw.atoms.size(); ++k) {
      const auto& a = r.pw.atoms[k];
      ofs << "          {\"r\":\"" << a.r_num << "/" << a.r_den << "\",\"p\":\"" << a.p_str
          << "\",\"psi_iv\":" << iv_json(a.psi_iv) << "}" << (k + 1 < r.pw.atoms.size() ? "," : "") << "\n";
    }
    ofs << "        ]\n";
    ofs << "      }";

    std::string tag_s(r.spec.tag);
    if (tag_s == "0.6600" || tag_s == "0.8475" || tag_s == "0.8500") {
      const auto& wb = r.worst_plain;
      ofs << ",\n      \"sample_plain_box\": {\n";
      ofs << "        \"nu0_dy\": " << dy_json(wb.nu0) << ", \"nu1_dy\": " << dy_json(wb.nu1) << ",\n";
      ofs << "        \"sa_dy\": " << dy_json(wb.sa) << ", \"sb_dy\": " << dy_json(wb.sb) << ",\n";
      ofs << "        \"xa_dy\": " << dy_json(wb.xa) << ", \"xb_dy\": " << dy_json(wb.xb) << ",\n";
      ofs << "        \"SR_dy\": " << dy_json(wb.SR) << ", \"Ls_hi_dy\": " << dy_json(wb.Ls_hi) << ",\n";
      ofs << "        \"ub_C_dy\": " << dy_json(wb.ub_C) << ",\n";
      ofs << "        \"p0_dy\": [" << dy_json(wb.p0.a0) << "," << dy_json(wb.p0.a1) << ","
          << dy_json(wb.p0.a2) << "," << dy_json(wb.p0.a4) << "," << dy_json(wb.p0.a6) << "],\n";
      ofs << "        \"p1_dy\": [" << dy_json(wb.p1.a0) << "," << dy_json(wb.p1.a1) << ","
          << dy_json(wb.p1.a2) << "," << dy_json(wb.p1.a4) << "," << dy_json(wb.p1.a6) << "]\n";
      ofs << "      }";
    }
    if (tag_s == "0.6600" && r.has_stein && r.stein_used_boxes > 0) {
      const auto& ws = r.worst_stein;
      ofs << ",\n      \"sample_stein_box\": {\n";
      ofs << "        \"nu0_dy\": " << dy_json(ws.nu0) << ", \"nu1_dy\": " << dy_json(ws.nu1) << ",\n";
      ofs << "        \"sa_dy\": " << dy_json(ws.sa) << ", \"sb_dy\": " << dy_json(ws.sb) << ",\n";
      ofs << "        \"xa_dy\": " << dy_json(ws.xa) << ", \"xb_dy\": " << dy_json(ws.xb) << ",\n";
      ofs << "        \"ub_C_dy\": " << dy_json(ws.ub_C) << ",\n";
      ofs << "        \"M0_dy\": " << dy_json(ws.M0) << ", \"M1_dy\": " << dy_json(ws.M1) << ",\n";
      ofs << "        \"a0_base0_dy\": " << dy_json(ws.a0_base0) << ", \"a2_rest0_dy\": " << dy_json(ws.a2_rest0) << ", \"d_a2_0_dy\": " << dy_json(ws.d_a2_0) << ",\n";
      ofs << "        \"psi_s0_hi_dy\": " << dy_json(r.stein_psi_s0_hi) << ", \"psi_s05_hi_dy\": " << dy_json(r.stein_psi_s05_hi) << ",\n";
      ofs << "        \"y0_dy\": [";
      for (size_t k = 0; k < ws.y0.size(); ++k) ofs << dy_json(ws.y0[k]) << (k + 1 < ws.y0.size() ? "," : "");
      ofs << "],\n";
      ofs << "        \"w0_dy\": [";
      for (size_t k = 0; k < ws.w0.size(); ++k) ofs << dy_json(ws.w0[k]) << (k + 1 < ws.w0.size() ? "," : "");
      ofs << "],\n";
      ofs << "        \"p0_dy\": [" << dy_json(ws.p0.a0) << "," << dy_json(ws.p0.a1) << ","
          << dy_json(ws.p0.a2) << "," << dy_json(ws.p0.a4) << "," << dy_json(ws.p0.a6) << "],\n";
      ofs << "        \"p1_dy\": [" << dy_json(ws.p1.a0) << "," << dy_json(ws.p1.a1) << ","
          << dy_json(ws.p1.a2) << "," << dy_json(ws.p1.a4) << "," << dy_json(ws.p1.a6) << "]\n";
      ofs << "      }";
    }
    if (r.has_gauss_reject_ctrl || r.has_false_rad_ctrl || r.cap_corrupt_rejected || r.stein_a0_corrupt_rejected) {
      ofs << ",\n      \"cpp_controls\": {\n";
      bool first_c = true;
      auto comma = [&]() { if (!first_c) ofs << ",\n"; first_c = false; };
      if (r.has_gauss_reject_ctrl) { comma(); ofs << "        \"C_gauss_reject_ub_dy\": " << dy_json(r.C_gauss_reject_ub); }
      if (r.has_false_rad_ctrl)    { comma(); ofs << "        \"C_false_rad_085_dy\": " << dy_json(r.C_false_rad_085); }
      if (r.cap_corrupt_rejected)  { comma(); ofs << "        \"cap_corrupt_rejected\": true"; }
      if (r.stein_a0_corrupt_rejected) {
        comma();
        ofs << "        \"stein_a0_corrupt_rejected\": true,\n";
        ofs << "        \"stein_c_corrupt_rejected\": true,\n";
        ofs << "        \"stein_ray_corrupt_rejected\": true";
      }
      ofs << "\n      }";
    }
    ofs << "\n    }" << (i + 1 < results.size() ? "," : "") << "\n";
  }
  ofs << "  ]\n}\n";
  ofs.close();

  auto t_end = std::chrono::steady_clock::now();
  double tot_sec = std::chrono::duration<double>(t_end - t_start).count();
  std::cerr << "[done] Wrote " << out_path << " (" << results.size() << " rows certified in "
            << std::fixed << std::setprecision(2) << tot_sec << "s)\n";
  return 0;
}
