// Agent-ID: gemini-41f5. Refs #624, #453.
// Clean-room global C^3 certification of the 2D Gaussian (A, B) secant inequality (ATK P2 / H5).
// Self-contained outward-rounded C++17 interval arithmetic (-O3 -ffp-contract=off -frounding-math, FE_UPWARD).
// Zero <cmath> / zero libm symbols (nm -u verified): inline hardware sqrtsd/fsqrt verified by outward squaring + polynomial Taylor brackets.
//
// Given a JSON suite of rows (game (eps1, eta), tilt (sigma_A, sigma_B), rational row (l, beta, b_A, b_B),
// rational quintic bracket [nu_lo, nu_hi], and target margin parameters (mu0_target, b_target, mu_glob_target)),
// certifies for ALL nu in [nu_lo, nu_hi] and ALL (w, rho_A, rho_B) in C^3:
//   m_nu(w, rho) := C(rho) - Rem_nu(w, rho) >= max(mu0_target - b_target * |rho|, mu_glob_target) * |rho|^2,
// or refutes false targets with an interval-certified counterexample (either at second order or finite amplitude).

#if defined(__clang__)
#pragma STDC FP_CONTRACT OFF
#endif

#ifdef NDEBUG
#error "certify_ab_secant.cpp must not be compiled with -DNDEBUG"
#endif

#include <algorithm>
#include <array>
#include <atomic>
#include <cctype>
#include <cfenv>
#ifdef __SSE2__
#include <emmintrin.h>
#endif
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <limits>
#include <map>
#include <unordered_map>
#include <mutex>
#include <sstream>
#include <string>
#include <thread>
#include <vector>

#if defined(__FMA__)
#warning "Compiling with FMA enabled; ensure -ffp-contract=off is passed."
#endif

static inline void check_true(bool cond, const char* msg) {
  if (!cond) {
    std::fprintf(stderr, "FATAL CHECK FAILED: %s\n", msg);
    std::abort();
  }
}

// Zero-<cmath> IEEE-754 binary64 bit primitives & strict integer parser:
static inline bool is_nan_d(double x) noexcept { return x != x; }

static inline bool is_finite_d(double x) noexcept {
  uint64_t b = 0;
  std::memcpy(&b, &x, sizeof(uint64_t));
  return (b & 0x7ff0000000000000ULL) != 0x7ff0000000000000ULL;
}

static inline double abs_d(double x) noexcept {
  uint64_t b = 0;
  std::memcpy(&b, &x, sizeof(uint64_t));
  b &= 0x7fffffffffffffffULL;
  double out = 0.0;
  std::memcpy(&out, &b, sizeof(uint64_t));
  return out;
}

static inline double nextafter_pos_up(double x) {
  check_true(x >= 0.0 && is_finite_d(x), "Invalid arg to nextafter_pos_up");
  if (x == 0.0) x = 0.0;
  uint64_t b = 0;
  std::memcpy(&b, &x, sizeof(uint64_t));
  ++b;
  double out = 0.0;
  std::memcpy(&out, &b, sizeof(uint64_t));
  return out;
}

static inline double nextafter_pos_dn(double x) {
  check_true(x > 0.0 && is_finite_d(x), "Invalid arg to nextafter_pos_dn");
  uint64_t b = 0;
  std::memcpy(&b, &x, sizeof(uint64_t));
  --b;
  double out = 0.0;
  std::memcpy(&out, &b, sizeof(uint64_t));
  return out;
}

static inline double hw_sqrt_approx(double x) noexcept {
  if (!(x > 0.0)) return 0.0;
#if defined(__x86_64__)
  double r = 0.0;
  asm("sqrtsd %1, %0" : "=x"(r) : "x"(x));
  return r;
#elif defined(__aarch64__)
  double r = 0.0;
  asm("fsqrt %d0, %d1" : "=w"(r) : "w"(x));
  return r;
#else
  uint64_t b = 0;
  std::memcpy(&b, &x, sizeof(uint64_t));
  b = (b >> 1) + 0x1ff8000000000000ULL;
  double r = 0.0;
  std::memcpy(&r, &b, sizeof(uint64_t));
  for (int i = 0; i < 6; ++i) r = 0.5 * (r + x / r);
  return r;
#endif
}

static int parse_pos_int_strict(const std::string& s) {
  check_true(!s.empty() && s.size() <= 9, "Invalid integer argument length");
  int val = 0;
  for (char c : s) {
    check_true(c >= '0' && c <= '9', "Non-digit in integer argument");
    val = val * 10 + (c - '0');
  }
  check_true(val > 0, "Expected positive integer argument");
  return val;
}

namespace sha256 {
static inline uint32_t rotr(uint32_t x, uint32_t n) noexcept { return (x >> n) | (x << (32u - n)); }

static std::string hash_bytes(const uint8_t* data, size_t len) {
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
  uint64_t bit_len = static_cast<uint64_t>(len) * 8ULL;
  std::vector<uint8_t> msg(data, data + len);
  msg.push_back(0x80u);
  while ((msg.size() % 64u) != 56u) msg.push_back(0x00u);
  for (int i = 7; i >= 0; --i) msg.push_back(static_cast<uint8_t>((bit_len >> (i * 8)) & 0xffu));

  for (size_t off = 0; off < msg.size(); off += 64u) {
    uint32_t W[64];
    for (int t = 0; t < 16; ++t) {
      W[t] = (static_cast<uint32_t>(msg[off + 4 * t]) << 24)
           | (static_cast<uint32_t>(msg[off + 4 * t + 1]) << 16)
           | (static_cast<uint32_t>(msg[off + 4 * t + 2]) << 8)
           | static_cast<uint32_t>(msg[off + 4 * t + 3]);
    }
    for (int t = 16; t < 64; ++t) {
      uint32_t s0 = rotr(W[t - 15], 7) ^ rotr(W[t - 15], 18) ^ (W[t - 15] >> 3);
      uint32_t s1 = rotr(W[t - 2], 17) ^ rotr(W[t - 2], 19) ^ (W[t - 2] >> 10);
      W[t] = W[t - 16] + s0 + W[t - 7] + s1;
    }
    uint32_t a = H[0], b = H[1], c = H[2], d = H[3], e = H[4], f = H[5], g = H[6], h = H[7];
    for (int t = 0; t < 64; ++t) {
      uint32_t S1 = rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25);
      uint32_t ch = (e & f) ^ ((~e) & g);
      uint32_t tmp1 = h + S1 + ch + K[t] + W[t];
      uint32_t S0 = rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22);
      uint32_t maj = (a & b) ^ (a & c) ^ (b & c);
      uint32_t tmp2 = S0 + maj;
      h = g; g = f; f = e; e = d + tmp1; d = c; c = b; b = a; a = tmp1 + tmp2;
    }
    H[0] += a; H[1] += b; H[2] += c; H[3] += d; H[4] += e; H[5] += f; H[6] += g; H[7] += h;
  }
  std::ostringstream oss;
  oss << std::hex << std::setfill('0');
  for (int i = 0; i < 8; ++i) oss << std::setw(8) << H[i];
  return oss.str();
}

static std::string hash_file_or_empty(const std::string& path) {
  std::ifstream ifs(path, std::ios::binary);
  if (!ifs) return "";
  std::string buf((std::istreambuf_iterator<char>(ifs)), std::istreambuf_iterator<char>());
  return hash_bytes(reinterpret_cast<const uint8_t*>(buf.data()), buf.size());
}
}  // namespace sha256

// ============================================================================
// 1. Outward-rounded IEEE-754 interval arithmetic (FE_UPWARD enforced per thread)
// ============================================================================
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

// Register barrier preventing compiler constant-folding / CSE across FE_UPWARD.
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

static inline double add_up(double a, double b) { return fp_b(a) + b; }
static inline double add_dn(double a, double b) { return -(fp_b(-a) + (-b)); }
static inline double sub_up(double a, double b) { return fp_b(a) - b; }
static inline double sub_dn(double a, double b) { return -(fp_b(-a) + b); }
static inline double mul_up(double a, double b) { return fp_b(a) * b; }
static inline double mul_dn(double a, double b) { return -(fp_b(-a) * b); }
static inline double div_up(double a, double b) { return fp_b(a) / b; }
static inline double div_dn(double a, double b) { return -(fp_b(-a) / b); }

struct I {
  double l, h;
  I() : l(0.0), h(0.0) {}
  explicit I(double x) : l(x), h(x) { check_true(!is_nan_d(x), "NaN in I(x)"); }
  I(double lo, double hi) : l(lo), h(hi) {
    check_true(!is_nan_d(lo) && !is_nan_d(hi) && lo <= hi, "Invalid interval bounds");
  }
};

static inline I operator+(I a, I b) { return I(add_dn(a.l, b.l), add_up(a.h, b.h)); }
static inline I operator-(I a, I b) { return I(sub_dn(a.l, b.h), sub_up(a.h, b.l)); }
static inline I operator-(I a) { return I(-a.h, -a.l); }

static inline I operator*(I a, I b) {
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
  return I(std::min(mul_dn(a.l, b.h), mul_dn(a.h, b.l)),
           std::max(mul_up(a.l, b.l), mul_up(a.h, b.h)));
}

static inline I sq(I a) {
  if (a.l >= 0.0) return I(mul_dn(a.l, a.l), mul_up(a.h, a.h));
  if (a.h <= 0.0) return I(mul_dn(a.h, a.h), mul_up(a.l, a.l));
  double m = std::max(-a.l, a.h);
  return I(0.0, mul_up(m, m));
}

static inline I operator/(I a, I b) {
  if (b.l > 0.0) {
    if (a.l >= 0.0) return I(div_dn(a.l, b.h), div_up(a.h, b.l));
    if (a.h <= 0.0) return I(div_dn(a.l, b.l), div_up(a.h, b.h));
    return I(div_dn(a.l, b.l), div_up(a.h, b.l));
  }
  check_true(b.h < 0.0, "Division by interval containing zero");
  I nb(-b.h, -b.l), na(-a.h, -a.l);
  if (na.l >= 0.0) return I(div_dn(na.l, nb.h), div_up(na.h, nb.l));
  if (na.h <= 0.0) return I(div_dn(na.l, nb.l), div_up(na.h, nb.h));
  return I(div_dn(na.l, nb.l), div_up(na.h, nb.l));
}
static inline I operator/(I a, double c) { return a / I(c); }
static inline double mag(I a) { return std::max(abs_d(a.l), abs_d(a.h)); }

static inline I rat_i64(int64_t num, int64_t den) {
  check_true(den > 0, "Non-positive denominator in rat_i64");
  constexpr int64_t MAX_EXACT = (1LL << 53);
  check_true(num > -MAX_EXACT && num < MAX_EXACT && den < MAX_EXACT, "Integer exceeds 2^53 in rat_i64");
  double n = static_cast<double>(num);
  double d = static_cast<double>(den);
  check_true(static_cast<int64_t>(n) == num && static_cast<int64_t>(d) == den, "Inexact int64 conversion");
  return I(div_dn(n, d), div_up(n, d));
}

// Arbitrary-size decimal rational string "p/q" or "p" -> outward interval I via base-10^9 limbs if > 2^53.
static I parse_rat_iv(const std::string& s_in) {
  std::string s;
  for (char ch : s_in) {
    if (!std::isspace(static_cast<unsigned char>(ch))) s.push_back(ch);
  }
  check_true(!s.empty(), "Empty rational string");
  bool neg = false;
  size_t pos = 0;
  if (s[0] == '-') {
    neg = true;
    pos = 1;
  } else if (s[0] == '+') {
    pos = 1;
  }
  size_t slash = s.find('/', pos);
  std::string ns = (slash == std::string::npos) ? s.substr(pos) : s.substr(pos, slash - pos);
  std::string ds = (slash == std::string::npos) ? "1" : s.substr(slash + 1);
  check_true(!ns.empty() && !ds.empty(), "Malformed rational string");

  auto parse_dec_iv = [](const std::string& dec) -> I {
    I acc(0.0);
    I ten(10.0);
    for (char c : dec) {
      check_true(c >= '0' && c <= '9', "Non-digit in rational string");
      acc = acc * ten + I(static_cast<double>(c - '0'));
    }
    return acc;
  };
  I niv = parse_dec_iv(ns);
  I div = parse_dec_iv(ds);
  check_true(div.l > 0.0, "Zero denominator in rational string");
  I q = niv / div;
  return neg ? (-q) : q;
}

static inline double sqrt_up_strict(double x) {
  check_true(x >= 0.0 && is_finite_d(x), "Non-finite or negative argument to sqrt_up_strict");
  if (x == 0.0) return 0.0;
  double r = hw_sqrt_approx(x);
  while (r > 0.0 && mul_dn(nextafter_pos_dn(r), nextafter_pos_dn(r)) >= x) r = nextafter_pos_dn(r);
  while (mul_dn(r, r) < x) r = nextafter_pos_up(r);
  return r;
}

static inline double sqrt_dn_strict(double x) {
  check_true(x >= 0.0 && is_finite_d(x), "Non-finite or negative argument to sqrt_dn_strict");
  if (x == 0.0) return 0.0;
  double r = hw_sqrt_approx(x);
  while (mul_up(nextafter_pos_up(r), nextafter_pos_up(r)) <= x) r = nextafter_pos_up(r);
  while (r > 0.0 && mul_up(r, r) > x) r = nextafter_pos_dn(r);
  return r;
}

static inline I sqrt_iv(I a) {
  check_true(a.h >= 0.0, "Negative upper bound in sqrt_iv");
  double lo = (a.l <= 0.0) ? 0.0 : sqrt_dn_strict(a.l);
  double hi = sqrt_up_strict(a.h);
  return I(lo, hi);
}

// Exact IEEE-754 power of 2 without std::ldexp (valid for e in [-1020, 1020]).
static inline double pow2_exact(int e) {
  check_true(e >= -1020 && e <= 1020, "Exponent out of normal range in pow2_exact");
  double res = 1.0;
  if (e > 0) {
    double step = 2.0;
    int n = e;
    while (n > 0) {
      if (n & 1) res *= step;
      step *= step;
      n >>= 1;
    }
  } else if (e < 0) {
    double step = 0.5;
    int n = -e;
    while (n > 0) {
      if (n & 1) res *= step;
      step *= step;
      n >>= 1;
    }
  }
  return res;
}

// Self-verified enclosures of pi and ln(2) (proved at startup in run_self_tests() from pure Taylor bounds):
static const double PI_LO_HEX = 0x1.921fb54442d00p+1;
static const double PI_HI_HEX = 0x1.921fb54442d30p+1;
static const double LN2_LO_HEX = 0x1.62e42fefa39c0p-1;
static const double LN2_HI_HEX = 0x1.62e42fefa3a20p-1;
static const I PI_IV(PI_LO_HEX, PI_HI_HEX);
static const I HALF_PI_IV(0x1.921fb54442d00p+0, 0x1.921fb54442d30p+0);
static const I TWO_PI_IV(0x1.921fb54442d00p+2, 0x1.921fb54442d30p+2);
static const I LN2_IV(LN2_LO_HEX, LN2_HI_HEX);

// Precomputed outward reciprocals 1/n for n = 1..18 (initialized under FE_UPWARD in run_self_tests()):
static I INV_INT_IV[19];

// Unreduced Taylor enclosure of exp(-r) for |r| <= 0.75 (zero external constants, zero divsd on hot path).
// - Fast branch |r| <= 0.38: degree-12 sum + |R_13(r)| <= e^{0.38}|r|^13 / 13! < 2 * |r|^13 / 6227020800 (13! < 2^33 exact).
// - Full branch |r| <= 0.75: degree-18 sum + |R_19(r)| <= e^{0.75}|r|^19 / 19! < 3 * |r|^19 / (18! * 19).
static I expneg_unreduced_iv(I r) {
  double mr = mag(r);
  check_true(mr <= 0.75, "Argument too large for expneg_unreduced_iv");
  I term(1.0), sum(1.0), nr = -r;
  if (mr <= 0.38) {
    for (int n = 1; n <= 12; ++n) {
      term = (term * nr) * INV_INT_IV[n];
      sum = sum + term;
    }
    double r2 = mul_up(mr, mr);
    double r4 = mul_up(r2, r2);
    double r13 = mul_up(mul_up(r4, r4), mul_up(r4, mr));
    double rem13 = mul_up(mul_up(2.0, r13), 0x1.b7cd6536a16bcp-33);  // > 1 / 6227020800.0
    return I(std::max(0.0, sub_dn(sum.l, rem13)), add_up(sum.h, rem13));
  }
  for (int n = 1; n <= 18; ++n) {
    term = (term * nr) * INV_INT_IV[n];
    sum = sum + term;
  }
  double p18 = 1.0;
  for (int i = 0; i < 18; ++i) p18 = mul_up(p18, mr);
  double rem19 = div_up(div_up(mul_up(3.0, mul_up(p18, mr)), 6402373705728000.0), 19.0);
  return I(std::max(0.0, sub_dn(sum.l, rem19)), add_up(sum.h, rem19));
}

static double expneg_pt(double x, bool upper) {
  check_true(x >= 0.0, "Negative x in expneg_pt");
  if (x == 0.0) return 1.0;
  if (x > 700.0) return upper ? 1e-300 : 0.0;
  int k = static_cast<int>(x * 1.4426950408889634 + 0.5);
  I r = I(x) - I(static_cast<double>(k)) * LN2_IV;
  I er = expneg_unreduced_iv(r);
  double scale = pow2_exact(-k);
  return upper ? mul_up(er.h, scale) : mul_dn(er.l, scale);
}

static inline I expneg_iv(I x) {
  check_true(x.l >= 0.0, "Negative lower bound in expneg_iv");
  if (x.h <= 700.0 && (x.h - x.l) <= 0.03) {
    double xm = 0.5 * (x.l + x.h);
    int k = static_cast<int>(xm * 1.4426950408889634 + 0.5);
    I r = x - I(static_cast<double>(k)) * LN2_IV;
    if (mag(r) <= 0.38) {
      I er = expneg_unreduced_iv(r);
      double scale = pow2_exact(-k);
      return I(mul_dn(er.l, scale), mul_up(er.h, scale));
    }
  }
  return I(expneg_pt(x.h, false), expneg_pt(x.l, true));
}

// Taylor enclosures of sin(x) and cos(x) on |x| <= 1.6 (18! = 6402373705728000 exact in binary64).
static I sin_small_iv(I x) {
  double mx = mag(x);
  check_true(mx < 1.6, "Argument out of range in sin_small_iv");
  I x2 = sq(x), term = x, sum = x;
  for (int k = 1; k <= 8; ++k) {
    double den = static_cast<double>((2 * k) * (2 * k + 1));
    term = (-term * x2) / den;
    sum = sum + term;
  }
  // Degree 17 sum; remainder <= |x|^19 / 19! = (|x|^19 / 18!) / 19
  double p19 = 1.0;
  for (int i = 0; i < 19; ++i) p19 = mul_up(p19, mx);
  double rem = div_up(div_up(p19, 6402373705728000.0), 19.0);
  return I(std::max(-1.0, sub_dn(sum.l, rem)), std::min(1.0, add_up(sum.h, rem)));
}

static I cos_small_iv(I x) {
  double mx = mag(x);
  check_true(mx < 1.6, "Argument out of range in cos_small_iv");
  I x2 = sq(x), term(1.0), sum(1.0);
  for (int k = 1; k <= 8; ++k) {
    double den = static_cast<double>((2 * k - 1) * (2 * k));
    term = (-term * x2) / den;
    sum = sum + term;
  }
  // Degree 16 sum; remainder <= |x|^18 / 18!
  double p18 = 1.0;
  for (int i = 0; i < 18; ++i) p18 = mul_up(p18, mx);
  double rem = div_up(p18, 6402373705728000.0);
  return I(std::max(-1.0, sub_dn(sum.l, rem)), std::min(1.0, add_up(sum.h, rem)));
}

static I cos_pt_iv(double x) {
  check_true(x >= -0.01 && x <= 3.16, "x out of [0, pi] in cos_pt_iv");
  if (x <= 1.5707963267948966) return cos_small_iv(I(x));
  return -cos_small_iv(PI_IV - I(x));
}

static I sin_pt_iv(double x) {
  check_true(x >= -0.01 && x <= 3.16, "x out of [0, pi] in sin_pt_iv");
  if (x <= 1.5707963267948966) return sin_small_iv(I(x));
  return sin_small_iv(PI_IV - I(x));
}

static inline I cos_on_0_pi(I th) {
  check_true(th.l >= 0.0 && th.h <= PI_IV.h, "th out of [0, pi] in cos_on_0_pi");
  return I(cos_pt_iv(th.h).l, cos_pt_iv(th.l).h);
}

static inline I sin_on_0_pi(I th) {
  check_true(th.l >= 0.0 && th.h <= PI_IV.h, "th out of [0, pi] in sin_on_0_pi");
  I s1 = sin_pt_iv(th.l), s2 = sin_pt_iv(th.h);
  double lo = std::min(s1.l, s2.l);
  double hi = std::max(s1.h, s2.h);
  if (th.l <= HALF_PI_IV.h && th.h >= HALF_PI_IV.l) hi = 1.0;
  return I(lo, hi);
}

// ============================================================================
// 2. First-order (Jet1) and Second-order (Jet2) Automatic Differentiation
// ============================================================================
struct Jet1 {
  I v, d;
  Jet1() : v(0.0), d(0.0) {}
  explicit Jet1(I val) : v(val), d(0.0) {}
  Jet1(I val, I der) : v(val), d(der) {}
};

static inline Jet1 operator+(const Jet1& x, const Jet1& y) { return {x.v + y.v, x.d + y.d}; }
static inline Jet1 operator-(const Jet1& x, const Jet1& y) { return {x.v - y.v, x.d - y.d}; }
static inline Jet1 operator-(const Jet1& x) { return {-x.v, -x.d}; }
static inline Jet1 operator+(const Jet1& x, I c) { return {x.v + c, x.d}; }
static inline Jet1 operator+(I c, const Jet1& x) { return {c + x.v, x.d}; }
static inline Jet1 operator-(const Jet1& x, I c) { return {x.v - c, x.d}; }
static inline Jet1 operator*(I c, const Jet1& x) { return {c * x.v, c * x.d}; }
static inline Jet1 operator*(const Jet1& x, const Jet1& y) { return {x.v * y.v, x.d * y.v + x.v * y.d}; }
static inline Jet1 sq_j1(const Jet1& x) { return {sq(x.v), I(2.0) * (x.v * x.d)}; }
static inline Jet1 inv_j1(const Jet1& x) {
  I u = I(1.0) / x.v;
  return {u, (-x.d) * sq(u)};
}
[[maybe_unused]] static inline Jet1 sqrt_j1(const Jet1& x) {
  check_true(x.v.l > 0.0, "Non-positive interval in sqrt_j1");
  I s = sqrt_iv(x.v);
  return {s, x.d / (I(2.0) * s)};
}
static inline Jet1 expneg_j1(const Jet1& x) {
  I e = expneg_iv(x.v);
  return {e, (-x.d) * e};
}

struct Jet2 {
  I v, d, d2;
  Jet2() : v(0.0), d(0.0), d2(0.0) {}
  explicit Jet2(I val) : v(val), d(0.0), d2(0.0) {}
  Jet2(I val, I der, I der2) : v(val), d(der), d2(der2) {}
};

static inline Jet2 operator+(const Jet2& x, const Jet2& y) { return {x.v + y.v, x.d + y.d, x.d2 + y.d2}; }
static inline Jet2 operator-(const Jet2& x, const Jet2& y) { return {x.v - y.v, x.d - y.d, x.d2 - y.d2}; }
static inline Jet2 operator-(const Jet2& x) { return {-x.v, -x.d, -x.d2}; }
static inline Jet2 operator+(const Jet2& x, I c) { return {x.v + c, x.d, x.d2}; }
static inline Jet2 operator-(const Jet2& x, I c) { return {x.v - c, x.d, x.d2}; }
static inline Jet2 operator*(I c, const Jet2& x) { return {c * x.v, c * x.d, c * x.d2}; }
static inline Jet2 operator*(const Jet2& x, const Jet2& y) {
  return {x.v * y.v, x.d * y.v + x.v * y.d, x.d2 * y.v + I(2.0) * (x.d * y.d) + x.v * y.d2};
}
static inline Jet2 sq_j2(const Jet2& x) {
  return {sq(x.v), I(2.0) * (x.v * x.d), I(2.0) * (sq(x.d) + x.v * x.d2)};
}
static inline Jet2 inv_j2(const Jet2& x) {
  I u = I(1.0) / x.v;
  I u2 = sq(u);
  return {u, (-x.d) * u2, (I(2.0) * sq(x.d) * u - x.d2) * u2};
}
static inline Jet2 sqrt_j2(const Jet2& x) {
  check_true(x.v.l > 0.0, "Non-positive interval in sqrt_j2");
  I s = sqrt_iv(x.v);
  I inv2s = I(1.0) / (I(2.0) * s);
  I d = x.d * inv2s;
  I d2 = (x.d2 - I(2.0) * sq(d)) * inv2s;
  return {s, d, d2};
}
static inline Jet2 expneg_j2(const Jet2& x) {
  I e = expneg_iv(x.v);
  return {e, (-x.d) * e, (sq(x.d) - x.d2) * e};
}
static inline Jet2 cos_j2(const Jet2& th) {
  I c = cos_on_0_pi(th.v), s = sin_on_0_pi(th.v);
  return {c, (-s) * th.d, (-c) * sq(th.d) - s * th.d2};
}
static inline Jet2 sin_j2(const Jet2& th) {
  I c = cos_on_0_pi(th.v), s = sin_on_0_pi(th.v);
  return {s, c * th.d, (-s) * sq(th.d) + c * th.d2};
}

// Mixed 1st-order (in u_* or nu) x 2nd-order (in r or theta) Jet for O(h^2) midpoint Gu/Gn quadrature.
struct Jet12 {
  Jet2 v, d;
  Jet12() : v(), d() {}
  explicit Jet12(const Jet2& val) : v(val), d() {}
  Jet12(const Jet2& val, const Jet2& der) : v(val), d(der) {}
};
static inline Jet12 operator+(const Jet12& x, const Jet12& y) { return {x.v + y.v, x.d + y.d}; }
static inline Jet12 operator-(const Jet12& x, const Jet12& y) { return {x.v - y.v, x.d - y.d}; }
static inline Jet12 operator-(const Jet12& x) { return {-x.v, -x.d}; }
static inline Jet12 operator+(const Jet12& x, I c) { return {x.v + c, x.d}; }
static inline Jet12 operator*(I c, const Jet12& x) { return {c * x.v, c * x.d}; }
static inline Jet12 operator*(const Jet12& x, const Jet12& y) { return {x.v * y.v, x.d * y.v + x.v * y.d}; }
static inline Jet12 sq_j12(const Jet12& x) { return {sq_j2(x.v), I(2.0) * (x.v * x.d)}; }
static inline Jet12 inv_sqrt_j12(const Jet12& x) {
  Jet2 u = inv_j2(sqrt_j2(x.v));
  return {u, I(-0.5) * (x.d * (u * sq_j2(u)))};
}
static inline Jet12 expneg_j12(const Jet12& x) {
  Jet2 e = expneg_j2(x.v);
  return {e, (-x.d) * e};
}

// ============================================================================
// 3. Minimal Self-Contained JSON Parser (supports objects, arrays, strings, numbers, bools)
// ============================================================================
struct JVal {
  enum Type { NUL, BOOL, STR, NUM, ARR, OBJ } type = NUL;
  bool b = false;
  std::string s;
  std::vector<JVal> arr;
  std::map<std::string, JVal> obj;

  const JVal& at(const std::string& k) const {
    auto it = obj.find(k);
    if (it == obj.end()) {
      std::fprintf(stderr, "Missing JSON key: %s\n", k.c_str());
      std::abort();
    }
    return it->second;
  }
  bool has(const std::string& k) const { return obj.find(k) != obj.end(); }
};

struct JParser {
  const std::string& src;
  size_t i = 0;
  void skip_ws() {
    while (i < src.size() && std::isspace(static_cast<unsigned char>(src[i]))) ++i;
  }
  char peek() {
    skip_ws();
    check_true(i < src.size(), "Unexpected EOF in JSON");
    return src[i];
  }
  std::string parse_str() {
    skip_ws();
    check_true(i < src.size() && src[i] == '"', "Expected '\"' in JSON");
    ++i;
    std::string out;
    while (i < src.size() && src[i] != '"') {
      if (src[i] == '\\') {
        ++i;
        check_true(i < src.size(), "Incomplete escape in JSON string");
        char e = src[i++];
        if (e == '"' || e == '\\' || e == '/') out.push_back(e);
        else if (e == 'n') out.push_back('\n');
        else if (e == 't') out.push_back('\t');
        else if (e == 'r') out.push_back('\r');
        else check_true(false, "Unsupported JSON escape");
      } else {
        out.push_back(src[i++]);
      }
    }
    check_true(i < src.size() && src[i] == '"', "Unterminated JSON string");
    ++i;
    return out;
  }
  JVal parse_val() {
    char c = peek();
    if (c == '"') {
      JVal v; v.type = JVal::STR; v.s = parse_str(); return v;
    }
    if (c == '[') {
      ++i;
      JVal v; v.type = JVal::ARR;
      if (peek() == ']') { ++i; return v; }
      while (true) {
        v.arr.push_back(parse_val());
        char nx = peek();
        if (nx == ']') { ++i; break; }
        check_true(nx == ',', "Expected ',' in JSON array");
        ++i;
      }
      return v;
    }
    if (c == '{') {
      ++i;
      JVal v; v.type = JVal::OBJ;
      if (peek() == '}') { ++i; return v; }
      while (true) {
        std::string k = parse_str();
        check_true(peek() == ':', "Expected ':' in JSON object");
        ++i;
        v.obj[k] = parse_val();
        char nx = peek();
        if (nx == '}') { ++i; break; }
        check_true(nx == ',', "Expected ',' in JSON object");
        ++i;
      }
      return v;
    }
    if (src.compare(i, 4, "true") == 0) { i += 4; JVal v; v.type = JVal::BOOL; v.b = true; return v; }
    if (src.compare(i, 5, "false") == 0) { i += 5; JVal v; v.type = JVal::BOOL; v.b = false; return v; }
    if (src.compare(i, 4, "null") == 0) { i += 4; JVal v; v.type = JVal::NUL; return v; }
    // Number token kept verbatim as string
    size_t st = i;
    while (i < src.size() && (std::isdigit(static_cast<unsigned char>(src[i])) ||
           src[i] == '-' || src[i] == '+' || src[i] == '.' || src[i] == 'e' || src[i] == 'E')) {
      ++i;
    }
    check_true(i > st, "Unexpected character in JSON");
    JVal v; v.type = JVal::NUM; v.s = src.substr(st, i - st);
    return v;
  }
};

static std::string hex_d(double x) {
  std::ostringstream oss;
  oss << std::hexfloat << x;
  return oss.str();
}

// ============================================================================
// 4. Row Specification, Startup Self-Tests, and Moving-Polar Kernel
// ============================================================================
struct RowSpec {
  std::string id;
  std::string eps1_s, eta_s, sA_s, sB_s;
  std::string l_s, beta_s, bA_s, bB_s, nu_lo_s, nu_hi_s;
  std::string mu0_s, b_s, mug_s;
  int nu_splits = 1;

  I eps1, eta, p1, sA, sB;
  I l, beta, bA, bB, nu_lo, nu_hi;
  I mu0_t, b_t, mug_t;
  I inv_sqrt2, sqrt3, inv_sqrt12;
  I aA, aB, a0, a2, d2;
  I C00, C01, C11;  // 2x2 block of C(rho)
  double mu0_tail_lo = 0.0;
};

static void init_row_spec(RowSpec& r) {
  require_fe_upward();
  r.eps1 = parse_rat_iv(r.eps1_s);
  r.eta = parse_rat_iv(r.eta_s);
  check_true(r.eps1.l > 0.0 && r.eta.l > 0.0, "eps1 and eta must be positive");
  r.p1 = I(1.0) / r.eps1;
  r.sA = parse_rat_iv(r.sA_s);
  r.sB = parse_rat_iv(r.sB_s);
  r.l = parse_rat_iv(r.l_s);
  r.beta = parse_rat_iv(r.beta_s);
  r.bA = parse_rat_iv(r.bA_s);
  r.bB = parse_rat_iv(r.bB_s);
  r.nu_lo = parse_rat_iv(r.nu_lo_s);
  r.nu_hi = parse_rat_iv(r.nu_hi_s);
  check_true(r.nu_lo.l > 0.0 && r.nu_lo.l <= r.nu_hi.h, "Invalid [nu_lo, nu_hi]");

  r.mu0_t = parse_rat_iv(r.mu0_s);
  r.b_t = parse_rat_iv(r.b_s);
  r.mug_t = parse_rat_iv(r.mug_s);
  check_true(r.b_t.l >= 0.0 && r.mug_t.l > 0.0 && r.mug_t.l <= r.mu0_t.h, "Invalid margin targets");
  check_true(r.b_t.l > 0.0 || (r.mu0_s == r.mug_s && r.mu0_t.l == r.mug_t.l && r.mu0_t.h == r.mug_t.h),
             "b_target == 0 requires mu0_target == mu_glob_target");

  r.inv_sqrt2 = I(1.0) / sqrt_iv(I(2.0));
  r.sqrt3 = sqrt_iv(I(3.0));
  r.inv_sqrt12 = I(1.0) / (I(2.0) * r.sqrt3);

  r.aA = -r.bA;
  r.aB = (-r.bB) * r.inv_sqrt2;
  r.a0 = I(1.0) - r.aA;
  r.a2 = r.aA + r.aB;
  I abs_aB(std::max(0.0, std::min(abs_d(r.aB.l), abs_d(r.aB.h))), mag(r.aB));
  if (r.aB.l <= 0.0 && r.aB.h >= 0.0) abs_aB.l = 0.0;
  r.d2 = r.aA - abs_aB;
  check_true(r.a0.l > 0.0 && r.a2.l > 0.0 && r.d2.l > 0.0, "Row fails 1 - a_A > 0 or a_A - |a_B| > 0");

  // Check g(T) coefficients and sextic numerator N_6 across [nu_lo, nu_hi]:
  I nu_iv(r.nu_lo.l, r.nu_hi.h);
  I c0 = r.l - I(2.0) * r.beta + r.sqrt3 * nu_iv;
  I c1 = r.beta - r.sqrt3 * nu_iv;
  I c2 = nu_iv * r.inv_sqrt12;
  check_true(c0.l > 0.0 && c1.l > 0.0 && c2.l > 0.0, "Row fails c0, c1, c2 > 0");
  I n6_0 = r.a0 * c0;
  I n6_1 = I(3.0) * r.a0 * c1 - r.a2 * c0;
  I n6_2 = I(5.0) * r.a0 * c2 + r.a2 * c1;
  I n6_3 = I(3.0) * r.a2 * c2;
  check_true(n6_0.l > 0.0 && n6_1.l > 0.0 && n6_2.l > 0.0 && n6_3.l > 0.0,
             "Row fails positivity of sextic numerator N_6");

  r.C00 = r.p1 - sq(r.sA);
  r.C01 = -(r.sA * r.sB);
  r.C11 = r.p1 - sq(r.sB);

  // Analytic large-shift exterior lower bound on mu_0 for u_* >= 10 (s >= s_tail = 24):
  I psi10 = (I(10.0) * (c0 + I(100.0) * c1 + I(10000.0) * c2)) / (r.a0 + I(100.0) * r.a2);
  check_true(psi10.l >= 24.0, "Row fails psi(10) >= 24");
  I g9 = c0 + I(9.0) * c1 + I(81.0) * c2;
  I Y_in = I(24.0) * r.a0 - I(3.0) * g9;
  check_true(Y_in.l > 0.0, "Row fails Zone 1 Y_in > 0");
  I P_z1 = (I(2.0) * (I(1.0) + sq(r.sA) + sq(r.sB))) / Y_in;
  I P_z2 = (I(410.0) * expneg_iv(I(9.0))) / (rat_i64(18, 5) * r.a0);
  I T_cone(30.0);
  I g_tc = c0 + T_cone * c1 + sq(T_cone) * c2;
  I rhs_cone = I(18.0) * (r.a0 + r.a2 * T_cone);
  check_true(mul_up(30.0, mul_up(g_tc.h, g_tc.h)) < mul_dn(rhs_cone.l, rhs_cone.l),
             "Row fails large-shift cone threshold at T=30");
  check_true(mul_dn(3.0, r.aA.l) > mul_up(5.0, abs_aB.h), "Row fails 3*a_A > 5*|a_B|");
  I kappa_y_cand = (I(3.0) * r.aA - I(5.0) * abs_aB) / (I(3.0) * r.a2);
  double ky_lo = std::min(1.0, kappa_y_cand.l);
  check_true(ky_lo > 0.0, "Row fails kappa_y > 0");
  double B0_lo = mul_dn(ky_lo, g_tc.l);
  double kx_lo = add_dn(add_dn(mul_dn(-div_up(5.0, 3.0), c0.h), mul_dn(4.0, c1.l)),
                        mul_dn(1740.0, c2.l));
  check_true(kx_lo > 0.0 && B0_lo > 0.0, "Row fails kappa_x > 0 or B0 > 0");
  I s2pi = sqrt_iv(I(2.0) * PI_IV);
  double fub_hi = add_up(mul_up(s2pi.h, add_up(div_up(2.0, kx_lo), s2pi.h)),
                         div_up(8.0, mul_dn(kx_lo, B0_lo)));
  double P_z3_hi = mul_up(div_up(2.0, PI_IV.l),
                          mul_up(1803.0, mul_up(expneg_iv(I(15.0)).h, fub_hi)));
  double P_tail_hi = add_up(add_up(P_z1.h, P_z2.h), P_z3_hi);
  double lmin_C_lo = (r.p1 - sq(r.sA) - sq(r.sB)).l;
  r.mu0_tail_lo = sub_dn(lmin_C_lo, P_tail_hi);
  check_true(r.mu0_tail_lo > r.mu0_t.h, "Row fails large-shift exterior P_tail < lmin(C) - mu0_target");
}

static inline void nu_coeffs_iv(const RowSpec& row, I nu, I& c0, I& c1, I& c2) {
  c0 = row.l - I(2.0) * row.beta + row.sqrt3 * nu;
  c1 = row.beta - row.sqrt3 * nu;
  c2 = nu * row.inv_sqrt12;
}

static inline I eval_psi_iv(const RowSpec& row, I u, I nu) {
  I c0, c1, c2;
  nu_coeffs_iv(row, nu, c0, c1, c2);
  I t = sq(u);
  I num = u * (c0 + c1 * t + c2 * sq(t));
  I den = row.a0 + row.a2 * t;
  return num / den;
}

struct Sym2 {
  I a00, a01, a11;
};

struct BlockPair {
  Sym2 re, im;
};

//Certified outer radial tail on r >= r_cut when u_* in [0, u_max] and nu in [nu_a, nu_b]:
// Requires W0 = r_cut - u_max >= 8 and psi_{nu_a}(W0) >= 2 * psi_{nu_b}(u_max).
// Then on r >= r_cut: T >= T0 = W0^2 >= 64, |Y| >= (1/2) sqrt(T0) g_{nu_a}(T0), |d|^2 <= 2 T^2 ||rho||^2,
// giving Rem_{r >= r_cut} <= 4 * (T0^2 + 2*T0 + 2) * exp(-T0) / (sqrt(T0) * g_{nu_a}(T0)) * ||rho||^2.
static double certified_radial_tail(const RowSpec& row, double u_max, I nu_a, I nu_b, double r_cut) {
  require_fe_upward();
  I nu_full(nu_a.l, nu_b.h);
  I w0 = I(r_cut) - I(u_max);
  check_true(w0.l >= 8.0, "W0 = r_cut - u_max < 8 in certified_radial_tail");
  I s_max = eval_psi_iv(row, I(u_max), nu_full);
  I psi_w0 = eval_psi_iv(row, w0, nu_full);
  check_true(psi_w0.l >= mul_up(2.0, s_max.h), "psi(W0) < 2*s_max in certified_radial_tail");
  // Check |sA| <= 1 and |sB| <= 1 so D(T)^2 <= 2 T^2 on T >= 64
  check_true(mag(row.sA) <= 1.0 && mag(row.sB) <= 1.0, "|sigma| > 1 in certified_radial_tail");
  I t0 = sq(w0);
  I c0, c1, c2;
  nu_coeffs_iv(row, nu_full, c0, c1, c2);
  I g_t0 = c0 + c1 * t0 + c2 * sq(t0);
  I num = I(4.0) * (sq(t0) + I(2.0) * t0 + I(2.0)) * expneg_iv(t0);
  I den = w0 * g_t0;
  return (num / den).h;
}

// ============================================================================
// 5. Point, Jet1 (in u_* or nu), and Jet2 (in r or theta) Integrand Evaluators
// ============================================================================
struct MPPointOut {
  I fA;       // (1/pi) r^2 |Ytilde| e^{-T}
  I fb[4];    // (1/pi) r e^{-T} (ca * pr + sa * pi)
  I fM[10];   // (1/pi) e^{-T} / |Ytilde| * (pr_i pr_j + pi_i pi_j)
  BlockPair P;  // (2/pi) e^{-T} / |Ytilde| * P_re/im
  BlockPair M;  // (2/pi) e^{-T} / |Ytilde| * M_re/im
};

[[maybe_unused]] static MPPointOut eval_mp_pt(const RowSpec& row, I u_st, I nu, I r, I th) {
  I c0, c1, c2;
  nu_coeffs_iv(row, nu, c0, c1, c2);
  I u2 = sq(u_st);
  I s = (u_st * (c0 + c1 * u2 + c2 * sq(u2))) / (row.a0 + row.a2 * u2);
  I ct = cos_on_0_pi(th), st = sin_on_0_pi(th);
  I zx = r * ct - u_st;
  I zy = r * st;
  I T = sq(zx) + sq(zy);
  I gT = c0 + c1 * T + c2 * sq(T);
  I u_lin = r - I(2.0) * u_st * ct;
  I c2t = sq(ct) - sq(st);
  I Yhr = ct * gT - u_st * u_lin * (c1 + c2 * (T + u2))
          + s * (row.aA * u_lin + row.aB * (r * c2t - I(2.0) * u_st * ct));
  if (r.l >= 0.25) {
    I Yr_d = (zx * gT + s * (row.a0 + row.aA * T + row.aB * (sq(zx) - sq(zy)))) / r;
    double il = std::max(Yhr.l, Yr_d.l), ih = std::min(Yhr.h, Yr_d.h);
    if (il <= ih) Yhr = I(il, ih);
  }
  I Yhi = st * (gT + I(2.0) * s * row.aB * zx);
  I Q = sq(Yhr) + sq(Yhi);
  if (T.l > 0.0) {
    I Q_lag = (sq(s) * sq(st) * sq(row.a0 + (row.aA - row.aB) * T)) / T;
    if (Q_lag.l > Q.l && Q_lag.l <= Q.h) Q.l = Q_lag.l;
  }
  check_true(Q.l > 0.0, "Ytilde touched zero in eval_mp_pt");
  I absYh = sqrt_iv(Q);
  I invYh = I(1.0) / absYh;
  I ca = Yhr * invYh, sa = Yhi * invYh;

  I inv_pi = I(1.0) / PI_IV;
  I eT_pi = expneg_iv(T) * inv_pi;
  I w_cell = eT_pi * invYh;     // (1/pi) e^{-T} / |Ytilde|
  I w_full = I(2.0) * w_cell;   // (2/pi) e^{-T} / |Ytilde|

  I tA = T - I(1.0) + row.sA;
  I z2r = (sq(zx) - sq(zy)) * row.inv_sqrt2;
  I z2i = (I(2.0) * zx * zy) * row.inv_sqrt2;
  I pr[4] = {tA, row.sB + z2r, I(0.0), z2i};
  I pi_v[4] = {I(0.0), z2i, tA, row.sB - z2r};

  MPPointOut o;
  I re_pi = r * eT_pi;
  o.fA = r * re_pi * absYh;
  for (int i = 0; i < 4; ++i) o.fb[i] = re_pi * (ca * pr[i] + sa * pi_v[i]);
  int k = 0;
  for (int i = 0; i < 4; ++i) {
    for (int j = i; j < 4; ++j) {
      I prod = (i == j) ? (sq(pr[i]) + sq(pi_v[i])) : (pr[i] * pr[j] + pi_v[i] * pi_v[j]);
      o.fM[k++] = w_cell * prod;
    }
  }
  o.P.re.a00 = w_full * sq(tA);
  o.P.re.a01 = w_full * tA * pr[1];
  o.P.re.a11 = w_full * (sq(pr[1]) + sq(z2i));
  o.P.im.a00 = o.P.re.a00;
  o.P.im.a01 = w_full * tA * pi_v[3];
  o.P.im.a11 = w_full * (sq(pi_v[3]) + sq(z2i));

  I qo0 = (-sa) * tA;
  I qo1 = ca * z2i - sa * pr[1];
  I qe0 = ca * tA;
  I qe1 = ca * pi_v[3] - sa * z2i;
  o.M.re.a00 = w_full * sq(qo0);
  o.M.re.a01 = w_full * qo0 * qo1;
  o.M.re.a11 = w_full * sq(qo1);
  o.M.im.a00 = w_full * sq(qe0);
  o.M.im.a01 = w_full * qe0 * qe1;
  o.M.im.a11 = w_full * sq(qe1);
  return o;
}

struct MPJet2Out {
  Jet2 fA;
  Jet2 fb[4];
  Jet2 fM[10];
  Jet2 Pr00, Pr01, Pr11, Pi01, Pi11;
  Jet2 Mr00, Mr01, Mr11, Mi00, Mi01, Mi11;
};

// Jet2 wrt (r, th) at fixed (u_st, nu)
[[maybe_unused]] static MPJet2Out eval_mp_jet2_rth(const RowSpec& row, I u_st, I nu, const Jet2& r, const Jet2& th) {
  I c0, c1, c2;
  nu_coeffs_iv(row, nu, c0, c1, c2);
  I u2 = sq(u_st);
  I s = (u_st * (c0 + c1 * u2 + c2 * sq(u2))) / (row.a0 + row.a2 * u2);
  Jet2 ct = cos_j2(th), st = sin_j2(th);
  Jet2 zx = r * ct - u_st;
  Jet2 zy = r * st;
  Jet2 T = sq_j2(zx) + sq_j2(zy);
  Jet2 gT = (c1 * T + c0) + c2 * sq_j2(T);
  Jet2 u_lin = r - (I(2.0) * u_st) * ct;
  Jet2 c2t = sq_j2(ct) - sq_j2(st);
  Jet2 Yhr = ct * gT - u_st * (u_lin * (c2 * (T + u2) + c1))
             + s * (row.aA * u_lin + row.aB * (r * c2t - (I(2.0) * u_st) * ct));
  Jet2 Yhi = st * (gT + (I(2.0) * s * row.aB) * zx);
  Jet2 Q = sq_j2(Yhr) + sq_j2(Yhi);
  if (T.v.l > 0.0) {
    I Q_lag = (sq(s) * sq(st.v) * sq(row.a0 + (row.aA - row.aB) * T.v)) / T.v;
    if (Q_lag.l > Q.v.l && Q_lag.l <= Q.v.h) Q.v.l = Q_lag.l;
  }
  Jet2 absYh = sqrt_j2(Q);
  Jet2 invYh = inv_j2(absYh);
  Jet2 ca = Yhr * invYh, sa = Yhi * invYh;

  I inv_pi = I(1.0) / PI_IV;
  Jet2 eT_pi = inv_pi * expneg_j2(T);
  Jet2 w_cell = eT_pi * invYh;
  Jet2 w_full = I(2.0) * w_cell;

  Jet2 tA = T + (row.sA - I(1.0));
  Jet2 z2r = row.inv_sqrt2 * (sq_j2(zx) - sq_j2(zy));
  Jet2 z2i = (I(2.0) * row.inv_sqrt2) * (zx * zy);
  Jet2 z0(I(0.0));
  Jet2 pr[4] = {tA, z2r + row.sB, z0, z2i};
  Jet2 pi_v[4] = {z0, z2i, tA, (-z2r) + row.sB};

  MPJet2Out o;
  Jet2 re_pi = r * eT_pi;
  o.fA = r * (re_pi * absYh);
  for (int i = 0; i < 4; ++i) o.fb[i] = re_pi * (ca * pr[i] + sa * pi_v[i]);
  int k = 0;
  for (int i = 0; i < 4; ++i) {
    for (int j = i; j < 4; ++j) {
      Jet2 prod = (i == j) ? (sq_j2(pr[i]) + sq_j2(pi_v[i])) : (pr[i] * pr[j] + pi_v[i] * pi_v[j]);
      o.fM[k++] = w_cell * prod;
    }
  }
  o.Pr00 = w_full * sq_j2(tA);
  o.Pr01 = w_full * (tA * pr[1]);
  o.Pr11 = w_full * (sq_j2(pr[1]) + sq_j2(z2i));
  o.Pi01 = w_full * (tA * pi_v[3]);
  o.Pi11 = w_full * (sq_j2(pi_v[3]) + sq_j2(z2i));

  Jet2 qo0 = (-sa) * tA;
  Jet2 qo1 = ca * z2i - sa * pr[1];
  Jet2 qe0 = ca * tA;
  Jet2 qe1 = ca * pi_v[3] - sa * z2i;
  o.Mr00 = w_full * sq_j2(qo0);
  o.Mr01 = w_full * (qo0 * qo1);
  o.Mr11 = w_full * sq_j2(qo1);
  o.Mi00 = w_full * sq_j2(qe0);
  o.Mi01 = w_full * (qe0 * qe1);
  o.Mi11 = w_full * sq_j2(qe1);
  return o;
}

struct MPJet1Out {
  Jet1 fA;
  Jet1 fb[4];
  Jet1 fM[10];
  Jet1 Pr00, Pr01, Pr11, Pi01, Pi11;
  Jet1 Mr00, Mr01, Mr11, Mi00, Mi01, Mi11;
};

// Jet1 wrt (u_st, nu) at interval box (r, th)
[[maybe_unused]] static MPJet1Out eval_mp_jet1_unu(const RowSpec& row, const Jet1& u_st, const Jet1& nu, I r, I th) {
  Jet1 c0 = row.sqrt3 * nu + (row.l - I(2.0) * row.beta);
  Jet1 c1 = (-row.sqrt3) * nu + row.beta;
  Jet1 c2 = row.inv_sqrt12 * nu;
  Jet1 u2 = sq_j1(u_st);
  Jet1 s = (u_st * (c0 + c1 * u2 + c2 * sq_j1(u2))) * inv_j1(row.a2 * u2 + row.a0);

  I ct = cos_on_0_pi(th), st = sin_on_0_pi(th);
  I c2t = sq(ct) - sq(st);
  Jet1 zx = (-u_st) + (r * ct);
  I zy = r * st;
  Jet1 T = sq_j1(zx) + sq(zy);
  Jet1 gT = c0 + c1 * T + c2 * sq_j1(T);
  Jet1 u_lin = (-(I(2.0) * ct)) * u_st + r;

  Jet1 Yhr = ct * gT - u_st * (u_lin * (c1 + c2 * (T + u2)))
             + s * (row.aA * u_lin + row.aB * ((-(I(2.0) * ct)) * u_st + (r * c2t)));
  if (r.l >= 0.25) {
    I inv_r = I(1.0) / r;
    Jet1 Yr_d = inv_r * (zx * gT + s * (row.aB * sq_j1(zx) + (row.aA * T + (row.a0 - row.aB * sq(zy)))));
    double vl = std::max(Yhr.v.l, Yr_d.v.l), vh = std::min(Yhr.v.h, Yr_d.v.h);
    if (vl <= vh) Yhr.v = I(vl, vh);
    double dl = std::max(Yhr.d.l, Yr_d.d.l), dh = std::min(Yhr.d.h, Yr_d.d.h);
    if (dl <= dh) Yhr.d = I(dl, dh);
  }
  Jet1 Yhi = st * (gT + (I(2.0) * row.aB) * (s * zx));
  Jet1 Q = sq_j1(Yhr) + sq_j1(Yhi);
  if (T.v.l > 0.0) {
    I Q_lag = (sq(s.v) * sq(st) * sq(row.a0 + (row.aA - row.aB) * T.v)) / T.v;
    if (Q_lag.l > Q.v.l && Q_lag.l <= Q.v.h) Q.v.l = Q_lag.l;
  }
  check_true(Q.v.l > 0.0, "Q.v <= 0 in eval_mp_jet1_unu");
  I absYh_v = sqrt_iv(Q.v);
  I invYh_v = I(1.0) / absYh_v;
  I invQ_v = I(1.0) / Q.v;
  Jet1 absYh(absYh_v, (Yhr.v * Yhr.d + Yhi.v * Yhi.d) * invYh_v);
  Jet1 invYh(invYh_v, (-absYh.d) * invQ_v);
  I cross_d = (Yhi.v * Yhr.d - Yhr.v * Yhi.d) * (invQ_v * invYh_v);
  Jet1 ca(Yhr.v * invYh_v, Yhi.v * cross_d);
  Jet1 sa(Yhi.v * invYh_v, (-Yhr.v) * cross_d);

  I inv_pi = I(1.0) / PI_IV;
  Jet1 eT_pi = inv_pi * expneg_j1(T);
  Jet1 w_cell = eT_pi * invYh;
  Jet1 w_full = I(2.0) * w_cell;

  Jet1 tA = T + (row.sA - I(1.0));
  Jet1 z2r = row.inv_sqrt2 * (sq_j1(zx) - sq(zy));
  Jet1 z2i = (I(2.0) * zy * row.inv_sqrt2) * zx;
  Jet1 z0(I(0.0));
  Jet1 pr[4] = {tA, z2r + row.sB, z0, z2i};
  Jet1 pi_v[4] = {z0, z2i, tA, (-z2r) + row.sB};

  MPJet1Out o;
  Jet1 re_pi = r * eT_pi;
  o.fA = r * (re_pi * absYh);
  for (int i = 0; i < 4; ++i) o.fb[i] = re_pi * (ca * pr[i] + sa * pi_v[i]);
  int k = 0;
  for (int i = 0; i < 4; ++i) {
    for (int j = i; j < 4; ++j) {
      Jet1 prod = (i == j) ? (sq_j1(pr[i]) + sq_j1(pi_v[i])) : (pr[i] * pr[j] + pi_v[i] * pi_v[j]);
      o.fM[k++] = w_cell * prod;
    }
  }
  o.Pr00 = w_full * sq_j1(tA);
  o.Pr01 = w_full * (tA * pr[1]);
  o.Pr11 = w_full * (sq_j1(pr[1]) + sq_j1(z2i));
  o.Pi01 = w_full * (tA * pi_v[3]);
  o.Pi11 = w_full * (sq_j1(pi_v[3]) + sq_j1(z2i));

  Jet1 qo0 = (-sa) * tA;
  Jet1 qo1 = ca * z2i - sa * pr[1];
  Jet1 qe0 = ca * tA;
  Jet1 qe1 = ca * pi_v[3] - sa * z2i;
  o.Mr00 = w_full * sq_j1(qo0);
  o.Mr01 = w_full * (qo0 * qo1);
  o.Mr11 = w_full * sq_j1(qo1);
  o.Mi00 = w_full * sq_j1(qe0);
  o.Mi01 = w_full * (qe0 * qe1);
  o.Mi11 = w_full * sq_j1(qe1);
  return o;
}

// Radial mesh generator using ONLY IEEE-754 arithmetic + sqrt_dn_strict (zero std::pow!).
static std::vector<double> make_r_mesh_ori(double r_cut, double r_mid_split, int n1, int n2) {
  std::vector<double> e;
  e.reserve(static_cast<size_t>(n1 + n2 + 1));
  for (int i = 0; i <= n1; ++i) {
    if (i == 0) e.push_back(0.0);
    else if (i == n1) e.push_back(r_mid_split);
    else {
      double t = static_cast<double>(i) / static_cast<double>(n1);
      e.push_back(r_mid_split * t * hw_sqrt_approx(t));
    }
  }
  for (int i = 1; i <= n2; ++i) {
    if (i == n2) e.push_back(r_cut);
    else {
      double t = static_cast<double>(i) / static_cast<double>(n2);
      e.push_back(r_mid_split + (r_cut - r_mid_split) * (t * t));
    }
  }
  return e;
}

static std::vector<double> make_r_mesh(double r_cut, double r_mid_split, int n1, int n2) {
  std::vector<double> e;
  e.reserve(static_cast<size_t>(n1 + n2 + 1));
  for (int i = 0; i <= n1; ++i) {
    if (i == 0) e.push_back(0.0);
    else if (i == n1) e.push_back(r_mid_split);
    else {
      double t = static_cast<double>(i) / static_cast<double>(n1);
      // t^{3/2} = t * sqrt(t)
      e.push_back(r_mid_split * (t * t));
    }
  }
  for (int i = 1; i <= n2; ++i) {
    if (i == n2) e.push_back(r_cut);
    else {
      double t = static_cast<double>(i) / static_cast<double>(n2);
      // t^2 grading on outer tail [r_mid_split, r_cut]
      e.push_back(r_mid_split + (r_cut - r_mid_split) * (t * t));
    }
  }
  for (size_t i = 0; i + 1 < e.size(); ++i) check_true(e[i] < e[i + 1], "Non-monotone radial mesh");
  return e;
}

// ============================================================================
// 6. Part B (Potential Slabs on [3, 10]) & Part C (Origin Cubic-Taylor Ball on [0, 3])
// ============================================================================
struct OriginSlabOut {
  double ul, uh;
  BlockPair M;
  double B_cub_hi;
  double s0_valid_lo;
  double s0;
  double mu0_lo, mu0_hi;
};

struct PotSlabOut {
  double ul, uh;
  BlockPair P;
};

static inline double sym2_lmin_lo(const RowSpec& row, const Sym2& A, double shift_sub) {
  // Lower bound on lambda_min((C2 - shift_sub * I2) - A)
  double d00 = sub_dn(sub_dn(row.C00.l, shift_sub), A.a00.h);
  double d11 = sub_dn(sub_dn(row.C11.l, shift_sub), A.a11.h);
  double off = std::max(abs_d(sub_dn(row.C01.l, A.a01.h)), abs_d(sub_up(row.C01.h, A.a01.l)));
  double tr_lo = add_dn(d00, d11);
  double diff_hi = std::max(abs_d(sub_up(d00, d11)), abs_d(sub_dn(d00, d11)));
  double disc_hi = add_up(mul_up(diff_hi, diff_hi), mul_up(4.0, mul_up(off, off)));
  return mul_dn(0.5, sub_dn(tr_lo, sqrt_up_strict(disc_hi)));
}

static inline double sym2_lmin_hi_point(const RowSpec& row, const Sym2& A) {
  // Certified UPPER bound on lambda_min(C2 - A) using A.l / A.h:
  // By Rayleigh quotient, lambda_min(C2 - A) <= min_{theta} v(theta)^T (C2 - A) v(theta);
  // even simpler: trace(C2 - A)/2 - sqrt(((d00 - d11)/2)^2 + d01^2) with outward upper bound!
  double d00_hi = sub_up(row.C00.h, A.a00.l);
  double d11_hi = sub_up(row.C11.h, A.a11.l);
  double off_lo = 0.0;
  I d01 = I(row.C01.l, row.C01.h) - A.a01;
  if (d01.l > 0.0) off_lo = d01.l;
  else if (d01.h < 0.0) off_lo = -d01.h;
  I diff = (I(row.C00.l, row.C00.h) - A.a00) - (I(row.C11.l, row.C11.h) - A.a11);
  double diff_lo = (diff.l <= 0.0 && diff.h >= 0.0) ? 0.0 : std::min(abs_d(diff.l), abs_d(diff.h));
  double disc_lo = add_dn(mul_dn(diff_lo, diff_lo), mul_dn(4.0, mul_dn(off_lo, off_lo)));
  return mul_up(0.5, sub_up(add_up(d00_hi, d11_hi), sqrt_dn_strict(disc_lo)));
}

static inline bool check_sym2_psd_strict(const RowSpec& row, const Sym2& A, double shift_sub) {
  double d00 = sub_dn(sub_dn(row.C00.l, shift_sub), A.a00.h);
  double d11 = sub_dn(sub_dn(row.C11.l, shift_sub), A.a11.h);
  if (d00 <= 0.0 || d11 <= 0.0) return false;
  double off = std::max(abs_d(sub_dn(row.C01.l, A.a01.h)), abs_d(sub_up(row.C01.h, A.a01.l)));
  double det = sub_dn(mul_dn(d00, d11), mul_up(off, off));
  return det > 0.0;
}

enum MPWantMask : int {
  MP_WANT_AMGM = 1,
  MP_WANT_P    = 2,
  MP_WANT_M    = 4,
  MP_WANT_GU   = 8
};

struct AngCell {
  I t_box, t_mid, dt, dt2;
  I ct_mid, st_mid, c2t_mid;
  I ct_box, st_box, c2t_box;
  Jet2 ct_j2_r, st_j2_r, c2t_j2_r;  // th = Jet2(t_box, 0, 0)
  Jet2 ct_j2_t, st_j2_t, c2t_j2_t;  // th = Jet2(t_box, 1, 0)
};

static AngCell make_ang_cell(I at, I bt) {
  AngCell a;
  a.t_box = I(std::max(0.0, at.l), std::min(PI_IV.h, bt.h));
  a.dt = bt - at;
  a.dt2 = sq(a.dt);
  a.t_mid = I(0.5) * (at + bt);
  a.ct_mid = cos_on_0_pi(a.t_mid);
  a.st_mid = sin_on_0_pi(a.t_mid);
  a.c2t_mid = sq(a.ct_mid) - sq(a.st_mid);
  a.ct_box = cos_on_0_pi(a.t_box);
  a.st_box = sin_on_0_pi(a.t_box);
  a.c2t_box = sq(a.ct_box) - sq(a.st_box);
  a.ct_j2_r = Jet2(a.ct_box);
  a.st_j2_r = Jet2(a.st_box);
  a.c2t_j2_r = Jet2(a.c2t_box);
  a.ct_j2_t = Jet2(a.ct_box, -a.st_box, -a.ct_box);
  a.st_j2_t = Jet2(a.st_box, a.ct_box, -a.st_box);
  a.c2t_j2_t = sq_j2(a.ct_j2_t) - sq_j2(a.st_j2_t);
  return a;
}

static std::vector<AngCell> build_uniform_ang_grid(int nt) {
  std::vector<AngCell> v;
  v.reserve(static_cast<size_t>(nt));
  for (int it = 0; it < nt; ++it) {
    v.push_back(make_ang_cell(PI_IV * rat_i64(it, nt), PI_IV * rat_i64(it + 1, nt)));
  }
  return v;
}

struct UPointPrep {
  I c0, c1, c2;
  I u_st, u2, s;
};

static UPointPrep make_upoint_prep(const RowSpec& row, I u_st, I nu) {
  UPointPrep p;
  nu_coeffs_iv(row, nu, p.c0, p.c1, p.c2);
  p.u_st = u_st;
  p.u2 = sq(u_st);
  p.s = (u_st * (p.c0 + p.c1 * p.u2 + p.c2 * sq(p.u2))) / (row.a0 + row.a2 * p.u2);
  return p;
}

static inline void split_nu_midpoint(I nu_a, I nu_b, I& nu_mid_out, double& dnu_half_out, I& nu_full_out) {
  nu_full_out = I(nu_a.l, nu_b.h);
  double raw_span = sub_up(nu_b.h, nu_a.l);
  if (raw_span <= 0.0) {
    nu_mid_out = nu_full_out;
    dnu_half_out = 0.0;
    return;
  }
  double nm = std::min(nu_b.h, std::max(nu_a.l, 0.5 * (nu_a.l + nu_b.h)));
  nu_mid_out = I(nm, nm);
  dnu_half_out = std::max(sub_up(nu_b.h, nm), sub_up(nm, nu_a.l));
}

template <int MASK>
static MPPointOut eval_mp_pt_fast(const RowSpec& row, const UPointPrep& up,
                                  I r, I ct, I st, I c2t, I inv_pi) {
  I zx = r * ct - up.u_st;
  I zy = r * st;
  I zx2 = sq(zx), zy2 = sq(zy);
  I T = zx2 + zy2;
  I gT = up.c0 + up.c1 * T + up.c2 * sq(T);
  I u_lin = r - I(2.0) * up.u_st * ct;
  I Yhr = ct * gT - up.u_st * u_lin * (up.c1 + up.c2 * (T + up.u2))
          + up.s * (row.aA * u_lin + row.aB * (r * c2t - I(2.0) * up.u_st * ct));
  if (r.l >= 0.25) {
    I Yr_d = (zx * gT + up.s * (row.a0 + row.aA * T + row.aB * (zx2 - zy2))) / r;
    double il = std::max(Yhr.l, Yr_d.l), ih = std::min(Yhr.h, Yr_d.h);
    if (il <= ih) Yhr = I(il, ih);
  }
  I Yhi = st * (gT + I(2.0) * up.s * row.aB * zx);
  I Q = sq(Yhr) + sq(Yhi);
  if (T.l > 0.0) {
    I Q_lag = (sq(up.s) * sq(st) * sq(row.a0 + (row.aA - row.aB) * T)) / T;
    if (Q_lag.l > Q.l && Q_lag.l <= Q.h) Q.l = Q_lag.l;
  }
  check_true(Q.l > 0.0, "Ytilde touched zero in eval_mp_pt_fast");
  I absYh = sqrt_iv(Q);
  I invYh = I(1.0) / absYh;
  I ca = Yhr * invYh, sa = Yhi * invYh;

  I eT_pi = expneg_iv(T) * inv_pi;
  I w_cell = eT_pi * invYh;
  I w_full = I(2.0) * w_cell;

  I tA = T - I(1.0) + row.sA;
  I z2r = (zx2 - zy2) * row.inv_sqrt2;
  I z2i = (I(2.0) * zx * zy) * row.inv_sqrt2;
  I pr1 = row.sB + z2r;
  I pi3 = row.sB - z2r;

  MPPointOut o;
  if constexpr ((MASK & MP_WANT_AMGM) != 0) {
    I pr[4] = {tA, pr1, I(0.0), z2i};
    I pi_v[4] = {I(0.0), z2i, tA, pi3};
    I re_pi = r * eT_pi;
    o.fA = r * re_pi * absYh;
    for (int i = 0; i < 4; ++i) o.fb[i] = re_pi * (ca * pr[i] + sa * pi_v[i]);
    int k = 0;
    for (int i = 0; i < 4; ++i) {
      for (int j = i; j < 4; ++j) {
        I prod = (i == j) ? (sq(pr[i]) + sq(pi_v[i])) : (pr[i] * pr[j] + pi_v[i] * pi_v[j]);
        o.fM[k++] = w_cell * prod;
      }
    }
  }
  if constexpr ((MASK & MP_WANT_P) != 0) {
    I z2i_sq = sq(z2i);
    o.P.re.a00 = w_full * sq(tA);
    o.P.re.a01 = w_full * tA * pr1;
    o.P.re.a11 = w_full * (sq(pr1) + z2i_sq);
    o.P.im.a00 = o.P.re.a00;
    o.P.im.a01 = w_full * tA * pi3;
    o.P.im.a11 = w_full * (sq(pi3) + z2i_sq);
  }
  if constexpr ((MASK & MP_WANT_M) != 0) {
    I qo0 = (-sa) * tA;
    I qo1 = ca * z2i - sa * pr1;
    I qe0 = ca * tA;
    I qe1 = ca * pi3 - sa * z2i;
    o.M.re.a00 = w_full * sq(qo0);
    o.M.re.a01 = w_full * qo0 * qo1;
    o.M.re.a11 = w_full * sq(qo1);
    o.M.im.a00 = w_full * sq(qe0);
    o.M.im.a01 = w_full * qe0 * qe1;
    o.M.im.a11 = w_full * sq(qe1);
  }
  return o;
}

template <int MASK>
static MPJet2Out eval_mp_jet2_fast(const RowSpec& row, const UPointPrep& up,
                                   const Jet2& r, const Jet2& ct, const Jet2& st, const Jet2& c2t, I inv_pi) {
  Jet2 zx = r * ct - up.u_st;
  Jet2 zy = r * st;
  Jet2 zx2 = sq_j2(zx), zy2 = sq_j2(zy);
  Jet2 T = zx2 + zy2;
  Jet2 gT = (up.c1 * T + up.c0) + up.c2 * sq_j2(T);
  Jet2 u_lin = r - (I(2.0) * up.u_st) * ct;
  Jet2 Yhr = ct * gT - up.u_st * (u_lin * (up.c2 * (T + up.u2) + up.c1))
             + up.s * (row.aA * u_lin + row.aB * (r * c2t - (I(2.0) * up.u_st) * ct));
  Jet2 Yhi = st * (gT + (I(2.0) * up.s * row.aB) * zx);
  Jet2 Q = sq_j2(Yhr) + sq_j2(Yhi);
  if (T.v.l > 0.0) {
    I Q_lag = (sq(up.s) * sq(st.v) * sq(row.a0 + (row.aA - row.aB) * T.v)) / T.v;
    if (Q_lag.l > Q.v.l && Q_lag.l <= Q.v.h) Q.v.l = Q_lag.l;
  }
  Jet2 absYh = sqrt_j2(Q);
  Jet2 invYh = inv_j2(absYh);
  Jet2 ca = Yhr * invYh, sa = Yhi * invYh;

  Jet2 eT_pi = inv_pi * expneg_j2(T);
  Jet2 w_cell = eT_pi * invYh;
  Jet2 w_full = I(2.0) * w_cell;

  Jet2 tA = T + (row.sA - I(1.0));
  Jet2 z2r = row.inv_sqrt2 * (zx2 - zy2);
  Jet2 z2i = (I(2.0) * row.inv_sqrt2) * (zx * zy);
  Jet2 pr1 = z2r + row.sB;
  Jet2 pi3 = (-z2r) + row.sB;

  MPJet2Out o;
  if constexpr ((MASK & MP_WANT_AMGM) != 0) {
    Jet2 z0(I(0.0));
    Jet2 pr[4] = {tA, pr1, z0, z2i};
    Jet2 pi_v[4] = {z0, z2i, tA, pi3};
    Jet2 re_pi = r * eT_pi;
    o.fA = r * (re_pi * absYh);
    for (int i = 0; i < 4; ++i) o.fb[i] = re_pi * (ca * pr[i] + sa * pi_v[i]);
    int k = 0;
    for (int i = 0; i < 4; ++i) {
      for (int j = i; j < 4; ++j) {
        Jet2 prod = (i == j) ? (sq_j2(pr[i]) + sq_j2(pi_v[i])) : (pr[i] * pr[j] + pi_v[i] * pi_v[j]);
        o.fM[k++] = w_cell * prod;
      }
    }
  }
  if constexpr ((MASK & MP_WANT_P) != 0) {
    Jet2 z2i_sq = sq_j2(z2i);
    o.Pr00 = w_full * sq_j2(tA);
    o.Pr01 = w_full * (tA * pr1);
    o.Pr11 = w_full * (sq_j2(pr1) + z2i_sq);
    o.Pi01 = w_full * (tA * pi3);
    o.Pi11 = w_full * (sq_j2(pi3) + z2i_sq);
  }
  if constexpr ((MASK & MP_WANT_M) != 0) {
    Jet2 qo0 = (-sa) * tA;
    Jet2 qo1 = ca * z2i - sa * pr1;
    Jet2 qe0 = ca * tA;
    Jet2 qe1 = ca * pi3 - sa * z2i;
    o.Mr00 = w_full * sq_j2(qo0);
    o.Mr01 = w_full * (qo0 * qo1);
    o.Mr11 = w_full * sq_j2(qo1);
    o.Mi00 = w_full * sq_j2(qe0);
    o.Mi01 = w_full * (qe0 * qe1);
    o.Mi11 = w_full * sq_j2(qe1);
  }
  return o;
}

template <int MASK>
static MPJet1Out eval_mp_jet1_fast(const RowSpec& row, const Jet1& u_st, const Jet1& nu,
                                   I r, I inv_r, bool has_inv_r, I ct, I st, I c2t, I inv_pi) {
  Jet1 c0 = row.sqrt3 * nu + (row.l - I(2.0) * row.beta);
  Jet1 c1 = (-row.sqrt3) * nu + row.beta;
  Jet1 c2 = row.inv_sqrt12 * nu;
  Jet1 u2 = sq_j1(u_st);
  Jet1 s = (u_st * (c0 + c1 * u2 + c2 * sq_j1(u2))) * inv_j1(row.a2 * u2 + row.a0);

  Jet1 zx = (-u_st) + (r * ct);
  I zy = r * st;
  I zy2 = sq(zy);
  Jet1 zx2 = sq_j1(zx);
  Jet1 T = zx2 + zy2;
  Jet1 gT = c0 + c1 * T + c2 * sq_j1(T);
  Jet1 u_lin = (-(I(2.0) * ct)) * u_st + r;

  Jet1 Yhr = ct * gT - u_st * (u_lin * (c1 + c2 * (T + u2)))
             + s * (row.aA * u_lin + row.aB * ((-(I(2.0) * ct)) * u_st + (r * c2t)));
  if (has_inv_r) {
    Jet1 Yr_d = inv_r * (zx * gT + s * (row.aB * zx2 + (row.aA * T + (row.a0 - row.aB * zy2))));
    double vl = std::max(Yhr.v.l, Yr_d.v.l), vh = std::min(Yhr.v.h, Yr_d.v.h);
    if (vl <= vh) Yhr.v = I(vl, vh);
    double dl = std::max(Yhr.d.l, Yr_d.d.l), dh = std::min(Yhr.d.h, Yr_d.d.h);
    if (dl <= dh) Yhr.d = I(dl, dh);
  }
  Jet1 Yhi = st * (gT + (I(2.0) * row.aB) * (s * zx));
  Jet1 Q = sq_j1(Yhr) + sq_j1(Yhi);
  if (T.v.l > 0.0) {
    I Q_lag = (sq(s.v) * sq(st) * sq(row.a0 + (row.aA - row.aB) * T.v)) / T.v;
    if (Q_lag.l > Q.v.l && Q_lag.l <= Q.v.h) Q.v.l = Q_lag.l;
  }
  check_true(Q.v.l > 0.0, "Q.v <= 0 in eval_mp_jet1_fast");
  I absYh_v = sqrt_iv(Q.v);
  I invYh_v = I(1.0) / absYh_v;
  I invQ_v = I(1.0) / Q.v;
  Jet1 absYh(absYh_v, (Yhr.v * Yhr.d + Yhi.v * Yhi.d) * invYh_v);
  Jet1 invYh(invYh_v, (-absYh.d) * invQ_v);

  Jet1 eT_pi = inv_pi * expneg_j1(T);
  Jet1 w_cell = eT_pi * invYh;
  Jet1 w_full = I(2.0) * w_cell;

  Jet1 tA = T + (row.sA - I(1.0));
  Jet1 z2r = row.inv_sqrt2 * (zx2 - zy2);
  Jet1 z2i = (I(2.0) * zy * row.inv_sqrt2) * zx;
  Jet1 pr1 = z2r + row.sB;
  Jet1 pi3 = (-z2r) + row.sB;

  MPJet1Out o;
  if constexpr ((MASK & MP_WANT_GU) != 0) {
    Jet1 tA2 = sq_j1(tA), z2i2 = sq_j1(z2i);
    o.fM[0] = w_cell * tA2;
    o.fM[1] = w_cell * (tA * pr1);
    o.fM[4] = w_cell * (sq_j1(pr1) + z2i2);
    o.fM[7] = o.fM[0];
    o.fM[8] = w_cell * (tA * pi3);
    o.fM[9] = w_cell * (sq_j1(pi3) + z2i2);
    return o;
  }
  Jet1 ca, sa;
  if constexpr ((MASK & (MP_WANT_AMGM | MP_WANT_M)) != 0) {
    I cross_d = (Yhi.v * Yhr.d - Yhr.v * Yhi.d) * (invQ_v * invYh_v);
    ca = Jet1(Yhr.v * invYh_v, Yhi.v * cross_d);
    sa = Jet1(Yhi.v * invYh_v, (-Yhr.v) * cross_d);
  }
  if constexpr ((MASK & MP_WANT_AMGM) != 0) {
    Jet1 z0(I(0.0));
    Jet1 pr[4] = {tA, pr1, z0, z2i};
    Jet1 pi_v[4] = {z0, z2i, tA, pi3};
    Jet1 re_pi = r * eT_pi;
    o.fA = r * (re_pi * absYh);
    for (int i = 0; i < 4; ++i) o.fb[i] = re_pi * (ca * pr[i] + sa * pi_v[i]);
    int k = 0;
    for (int i = 0; i < 4; ++i) {
      for (int j = i; j < 4; ++j) {
        Jet1 prod = (i == j) ? (sq_j1(pr[i]) + sq_j1(pi_v[i])) : (pr[i] * pr[j] + pi_v[i] * pi_v[j]);
        o.fM[k++] = w_cell * prod;
      }
    }
  }
  if constexpr ((MASK & MP_WANT_P) != 0) {
    Jet1 z2i_sq = sq_j1(z2i);
    o.Pr00 = w_full * sq_j1(tA);
    o.Pr01 = w_full * (tA * pr1);
    o.Pr11 = w_full * (sq_j1(pr1) + z2i_sq);
    o.Pi01 = w_full * (tA * pi3);
    o.Pi11 = w_full * (sq_j1(pi3) + z2i_sq);
  }
  if constexpr ((MASK & MP_WANT_M) != 0) {
    Jet1 qo0 = (-sa) * tA;
    Jet1 qo1 = ca * z2i - sa * pr1;
    Jet1 qe0 = ca * tA;
    Jet1 qe1 = ca * pi3 - sa * z2i;
    o.Mr00 = w_full * sq_j1(qo0);
    o.Mr01 = w_full * (qo0 * qo1);
    o.Mr11 = w_full * sq_j1(qo1);
    o.Mi00 = w_full * sq_j1(qe0);
    o.Mi01 = w_full * (qe0 * qe1);
    o.Mi11 = w_full * sq_j1(qe1);
  }
  return o;
}

static PotSlabOut eval_pot_slab(const RowSpec& row, double ul, double uh, I nu_a, I nu_b) {
  require_fe_upward();
  const double r_cut = 32.0;
  double tail = certified_radial_tail(row, 10.0, nu_a, nu_b, r_cut);
  std::vector<double> re;
  re.reserve(195);
  for (int i = 0; i <= 48; ++i) re.push_back(i * 0.03125);
  for (int i = 1; i <= 108; ++i) re.push_back(1.5 + i * 0.125);
  for (int i = 1; i <= 34; ++i) re.push_back(15.0 + i * 0.5);
  const int nr = static_cast<int>(re.size()) - 1;

  std::vector<AngCell> ang_fine;
  ang_fine.reserve(112);
  for (int j = 0; j < 64; ++j) ang_fine.push_back(make_ang_cell(PI_IV * rat_i64(j, 256), PI_IV * rat_i64(j + 1, 256)));
  for (int j = 0; j < 48; ++j) ang_fine.push_back(make_ang_cell(PI_IV * rat_i64(16 + j, 64), PI_IV * rat_i64(17 + j, 64)));
  std::vector<AngCell> ang_coarse = build_uniform_ang_grid(16);

  I inv_24 = rat_i64(1, 24);
  I inv_pi = I(1.0) / PI_IV;

  I u_iv(ul, uh);
  I u_mid = I(0.5) * (I(ul) + I(uh));
  double du = mul_up(0.5, sub_up(uh, ul));
  I du_sym(-du, du);
  I nu_mid, nu_full;
  double dnu_half = 0.0;
  split_nu_midpoint(nu_a, nu_b, nu_mid, dnu_half, nu_full);
  bool has_nu_width = (dnu_half > 0.0);
  I dnu_sym(-dnu_half, dnu_half);

  UPointPrep up_mid = make_upoint_prep(row, u_mid, nu_mid);

  BlockPair mid_P;
  I du_Pr00(0.0), du_Pr01(0.0), du_Pr11(0.0), du_Pi01(0.0), du_Pi11(0.0);
  I dn_Pr00(0.0), dn_Pr01(0.0), dn_Pr11(0.0), dn_Pi01(0.0), dn_Pi11(0.0);

  for (int ir = 0; ir < nr; ++ir) {
    I ar(re[ir]), br(re[ir + 1]);
    I r_box(ar.l, br.h), dr = br - ar, dr2 = sq(dr), r_mid = I(0.5) * (ar + br);
    bool has_inv_r = (r_box.l >= 0.25);
    I inv_r_box = has_inv_r ? (I(1.0) / r_box) : I(0.0);
    bool fine_r = (re[ir] < 15.0);
    const auto& angs = fine_r ? ang_fine : ang_coarse;
    for (const AngCell& ang : angs) {
      I area = dr * ang.dt;
      if (fine_r) {
        auto m0 = eval_mp_pt_fast<MP_WANT_P>(row, up_mid, r_mid, ang.ct_mid, ang.st_mid, ang.c2t_mid, inv_pi);
        auto jr = eval_mp_jet2_fast<MP_WANT_P>(row, up_mid, Jet2(r_box, I(1.0), I(0.0)), ang.ct_j2_r, ang.st_j2_r, ang.c2t_j2_r, inv_pi);
        auto jt = eval_mp_jet2_fast<MP_WANT_P>(row, up_mid, Jet2(r_mid, I(0.0), I(0.0)), ang.ct_j2_t, ang.st_j2_t, ang.c2t_j2_t, inv_pi);
        mid_P.re.a00 = mid_P.re.a00 + area * (m0.P.re.a00 + inv_24 * (dr2 * jr.Pr00.d2 + ang.dt2 * jt.Pr00.d2));
        mid_P.re.a01 = mid_P.re.a01 + area * (m0.P.re.a01 + inv_24 * (dr2 * jr.Pr01.d2 + ang.dt2 * jt.Pr01.d2));
        mid_P.re.a11 = mid_P.re.a11 + area * (m0.P.re.a11 + inv_24 * (dr2 * jr.Pr11.d2 + ang.dt2 * jt.Pr11.d2));
        mid_P.im.a01 = mid_P.im.a01 + area * (m0.P.im.a01 + inv_24 * (dr2 * jr.Pi01.d2 + ang.dt2 * jt.Pi01.d2));
        mid_P.im.a11 = mid_P.im.a11 + area * (m0.P.im.a11 + inv_24 * (dr2 * jr.Pi11.d2 + ang.dt2 * jt.Pi11.d2));
      } else {
        auto m_box = eval_mp_pt_fast<MP_WANT_P>(row, up_mid, r_box, ang.ct_box, ang.st_box, ang.c2t_box, inv_pi);
        mid_P.re.a00 = mid_P.re.a00 + area * m_box.P.re.a00;
        mid_P.re.a01 = mid_P.re.a01 + area * m_box.P.re.a01;
        mid_P.re.a11 = mid_P.re.a11 + area * m_box.P.re.a11;
        mid_P.im.a01 = mid_P.im.a01 + area * m_box.P.im.a01;
        mid_P.im.a11 = mid_P.im.a11 + area * m_box.P.im.a11;
      }
      if (du > 0.0) {
        auto ju = eval_mp_jet1_fast<MP_WANT_P>(row, Jet1(u_iv, I(1.0)), Jet1(nu_mid, I(0.0)),
                                               r_box, inv_r_box, has_inv_r, ang.ct_box, ang.st_box, ang.c2t_box, inv_pi);
        du_Pr00 = du_Pr00 + area * ju.Pr00.d;
        du_Pr01 = du_Pr01 + area * ju.Pr01.d;
        du_Pr11 = du_Pr11 + area * ju.Pr11.d;
        du_Pi01 = du_Pi01 + area * ju.Pi01.d;
        du_Pi11 = du_Pi11 + area * ju.Pi11.d;
      }
      if (has_nu_width) {
        auto jn = eval_mp_jet1_fast<MP_WANT_P>(row, Jet1(u_iv, I(0.0)), Jet1(nu_full, I(1.0)),
                                               r_box, inv_r_box, has_inv_r, ang.ct_box, ang.st_box, ang.c2t_box, inv_pi);
        dn_Pr00 = dn_Pr00 + area * jn.Pr00.d;
        dn_Pr01 = dn_Pr01 + area * jn.Pr01.d;
        dn_Pr11 = dn_Pr11 + area * jn.Pr11.d;
        dn_Pi01 = dn_Pi01 + area * jn.Pi01.d;
        dn_Pi11 = dn_Pi11 + area * jn.Pi11.d;
      }
    }
  }
  I tail_iv(0.0, tail);
  PotSlabOut out;
  out.ul = ul;
  out.uh = uh;
  out.P.re.a00 = mid_P.re.a00 + du_sym * du_Pr00 + dnu_sym * dn_Pr00 + tail_iv;
  out.P.re.a01 = mid_P.re.a01 + du_sym * du_Pr01 + dnu_sym * dn_Pr01;
  out.P.re.a11 = mid_P.re.a11 + du_sym * du_Pr11 + dnu_sym * dn_Pr11 + tail_iv;
  out.P.im.a00 = out.P.re.a00;
  out.P.im.a01 = mid_P.im.a01 + du_sym * du_Pi01 + dnu_sym * dn_Pi01;
  out.P.im.a11 = mid_P.im.a11 + du_sym * du_Pi11 + dnu_sym * dn_Pi11 + tail_iv;
  return out;
}

static OriginSlabOut eval_origin_slab(const RowSpec& row, double ul, double uh, I nu_a, I nu_b) {
  require_fe_upward();
  const double r_cut = 12.0;
  const double R1 = 0.0625;
  double tail = certified_radial_tail(row, 3.0, nu_a, nu_b, r_cut);
  double r_mid_ori = std::min(5.5, std::max(2.8, uh + 2.4));
  auto re = make_r_mesh_ori(r_cut, r_mid_ori, (uh <= 0.5) ? 200 : 100, 24);
  const int nr = static_cast<int>(re.size()) - 1;
  const int nt = (uh <= 0.5) ? 144 : 72;
  std::vector<AngCell> ang_main = build_uniform_ang_grid(nt);
  std::vector<AngCell> ang_24 = build_uniform_ang_grid(24);
  I inv_24 = rat_i64(1, 24);
  I inv_pi = I(1.0) / PI_IV;

  I u_iv(ul, uh);
  double du_full = mul_up(0.5, sub_up(uh, ul));
  int K_u = (du_full > 0.0) ? ((uh <= 0.5) ? 32 : 8) : 1;
  double du_sub = div_up(du_full, static_cast<double>(K_u));
  I du_sym(-du_sub, du_sub);

  I nu_mid, nu_full;
  double dnu_half = 0.0;
  split_nu_midpoint(nu_a, nu_b, nu_mid, dnu_half, nu_full);
  bool has_nu_width = (dnu_half > 0.0);
  I dnu_sym(-dnu_half, dnu_half);

  std::vector<UPointPrep> up_mids;
  up_mids.reserve(static_cast<size_t>(K_u));
  for (int m = 0; m < K_u; ++m) {
    I um = I(ul) + (I(uh) - I(ul)) * rat_i64(2 * m + 1, 2 * K_u);
    up_mids.push_back(make_upoint_prep(row, um, nu_mid));
  }
  UPointPrep up_iv = make_upoint_prep(row, u_iv, nu_mid);

  std::vector<BlockPair> pt_M(static_cast<size_t>(K_u));
  BlockPair rem_M;
  I du_Mr00(0.0), du_Mr01(0.0), du_Mr11(0.0), du_Mi00(0.0), du_Mi01(0.0), du_Mi11(0.0);
  I dn_Mr00(0.0), dn_Mr01(0.0), dn_Mr11(0.0), dn_Mi00(0.0), dn_Mi01(0.0), dn_Mi11(0.0);

  for (int ir = 0; ir < nr; ++ir) {
    I ar(re[ir]), br(re[ir + 1]);
    I r_box(ar.l, br.h), dr = br - ar, dr2 = sq(dr), r_mid = I(0.5) * (ar + br);
    bool has_inv_r = (r_box.l >= 0.25);
    I inv_r_box = has_inv_r ? (I(1.0) / r_box) : I(0.0);
    const auto& angs = (re[ir] < 6.5) ? ang_main : ang_24;
    const int nt_r = static_cast<int>(angs.size());
    for (int it = 0; it < nt_r; ++it) {
      const AngCell& ang = angs[static_cast<size_t>(it)];
      I area = dr * ang.dt;

      if (re[ir] < 8.0) {
        for (int m = 0; m < K_u; ++m) {
          auto m0 = eval_mp_pt_fast<MP_WANT_M>(row, up_mids[static_cast<size_t>(m)], r_mid,
                                               ang.ct_mid, ang.st_mid, ang.c2t_mid, inv_pi);
          auto& pm = pt_M[static_cast<size_t>(m)];
          pm.re.a00 = pm.re.a00 + area * m0.M.re.a00;
          pm.re.a01 = pm.re.a01 + area * m0.M.re.a01;
          pm.re.a11 = pm.re.a11 + area * m0.M.re.a11;
          pm.im.a00 = pm.im.a00 + area * m0.M.im.a00;
          pm.im.a01 = pm.im.a01 + area * m0.M.im.a01;
          pm.im.a11 = pm.im.a11 + area * m0.M.im.a11;
        }
        auto jr = eval_mp_jet2_fast<MP_WANT_M>(row, up_iv, Jet2(r_box, I(1.0), I(0.0)),
                                               ang.ct_j2_r, ang.st_j2_r, ang.c2t_j2_r, inv_pi);
        auto jt = eval_mp_jet2_fast<MP_WANT_M>(row, up_iv, Jet2(r_mid, I(0.0), I(0.0)),
                                               ang.ct_j2_t, ang.st_j2_t, ang.c2t_j2_t, inv_pi);
        rem_M.re.a00 = rem_M.re.a00 + area * inv_24 * (dr2 * jr.Mr00.d2 + ang.dt2 * jt.Mr00.d2);
        rem_M.re.a01 = rem_M.re.a01 + area * inv_24 * (dr2 * jr.Mr01.d2 + ang.dt2 * jt.Mr01.d2);
        rem_M.re.a11 = rem_M.re.a11 + area * inv_24 * (dr2 * jr.Mr11.d2 + ang.dt2 * jt.Mr11.d2);
        rem_M.im.a00 = rem_M.im.a00 + area * inv_24 * (dr2 * jr.Mi00.d2 + ang.dt2 * jt.Mi00.d2);
        rem_M.im.a01 = rem_M.im.a01 + area * inv_24 * (dr2 * jr.Mi01.d2 + ang.dt2 * jt.Mi01.d2);
        rem_M.im.a11 = rem_M.im.a11 + area * inv_24 * (dr2 * jr.Mi11.d2 + ang.dt2 * jt.Mi11.d2);
      } else {
        auto m_box = eval_mp_pt_fast<MP_WANT_M>(row, up_iv, r_box, ang.ct_box, ang.st_box, ang.c2t_box, inv_pi);
        rem_M.re.a00 = rem_M.re.a00 + area * m_box.M.re.a00;
        rem_M.re.a01 = rem_M.re.a01 + area * m_box.M.re.a01;
        rem_M.re.a11 = rem_M.re.a11 + area * m_box.M.re.a11;
        rem_M.im.a00 = rem_M.im.a00 + area * m_box.M.im.a00;
        rem_M.im.a01 = rem_M.im.a01 + area * m_box.M.im.a01;
        rem_M.im.a11 = rem_M.im.a11 + area * m_box.M.im.a11;
      }
      if (2 * it < nt_r) {
        const AngCell& ang2 = angs[static_cast<size_t>(nt_r - 1 - it)];
        if (du_full > 0.0) {
          auto ju1 = eval_mp_jet1_fast<MP_WANT_M>(row, Jet1(u_iv, I(1.0)), Jet1(nu_mid, I(0.0)),
                                                  r_box, inv_r_box, has_inv_r, ang.ct_box, ang.st_box, ang.c2t_box, inv_pi);
          auto ju2 = eval_mp_jet1_fast<MP_WANT_M>(row, Jet1(u_iv, I(1.0)), Jet1(nu_mid, I(0.0)),
                                                  r_box, inv_r_box, has_inv_r, ang2.ct_box, ang2.st_box, ang2.c2t_box, inv_pi);
          du_Mr00 = du_Mr00 + area * (ju1.Mr00.d + ju2.Mr00.d);
          du_Mr01 = du_Mr01 + area * (ju1.Mr01.d + ju2.Mr01.d);
          du_Mr11 = du_Mr11 + area * (ju1.Mr11.d + ju2.Mr11.d);
          du_Mi00 = du_Mi00 + area * (ju1.Mi00.d + ju2.Mi00.d);
          du_Mi01 = du_Mi01 + area * (ju1.Mi01.d + ju2.Mi01.d);
          du_Mi11 = du_Mi11 + area * (ju1.Mi11.d + ju2.Mi11.d);
        }
        if (has_nu_width) {
          auto jn1 = eval_mp_jet1_fast<MP_WANT_M>(row, Jet1(u_iv, I(0.0)), Jet1(nu_full, I(1.0)),
                                                  r_box, inv_r_box, has_inv_r, ang.ct_box, ang.st_box, ang.c2t_box, inv_pi);
          auto jn2 = eval_mp_jet1_fast<MP_WANT_M>(row, Jet1(u_iv, I(0.0)), Jet1(nu_full, I(1.0)),
                                                  r_box, inv_r_box, has_inv_r, ang2.ct_box, ang2.st_box, ang2.c2t_box, inv_pi);
          dn_Mr00 = dn_Mr00 + area * (jn1.Mr00.d + jn2.Mr00.d);
          dn_Mr01 = dn_Mr01 + area * (jn1.Mr01.d + jn2.Mr01.d);
          dn_Mr11 = dn_Mr11 + area * (jn1.Mr11.d + jn2.Mr11.d);
          dn_Mi00 = dn_Mi00 + area * (jn1.Mi00.d + jn2.Mi00.d);
          dn_Mi01 = dn_Mi01 + area * (jn1.Mi01.d + jn2.Mi01.d);
          dn_Mi11 = dn_Mi11 + area * (jn1.Mi11.d + jn2.Mi11.d);
        }
      }
    }
  }
  auto hull_sym2 = [&](bool is_re) -> Sym2 {
    Sym2 h = is_re ? pt_M[0].re : pt_M[0].im;
    for (int m = 1; m < K_u; ++m) {
      const Sym2& cur = is_re ? pt_M[static_cast<size_t>(m)].re : pt_M[static_cast<size_t>(m)].im;
      h.a00 = I(std::min(h.a00.l, cur.a00.l), std::max(h.a00.h, cur.a00.h));
      h.a01 = I(std::min(h.a01.l, cur.a01.l), std::max(h.a01.h, cur.a01.h));
      h.a11 = I(std::min(h.a11.l, cur.a11.l), std::max(h.a11.h, cur.a11.h));
    }
    const Sym2& rm = is_re ? rem_M.re : rem_M.im;
    h.a00 = h.a00 + rm.a00;
    h.a01 = h.a01 + rm.a01;
    h.a11 = h.a11 + rm.a11;
    return h;
  };
  BlockPair mid_M{hull_sym2(true), hull_sym2(false)};
  I tail_iv(0.0, tail);
  OriginSlabOut out;
  out.ul = ul;
  out.uh = uh;
  out.M.re.a00 = mid_M.re.a00 + du_sym * du_Mr00 + dnu_sym * dn_Mr00 + tail_iv;
  out.M.re.a01 = mid_M.re.a01 + du_sym * du_Mr01 + dnu_sym * dn_Mr01;
  out.M.re.a11 = mid_M.re.a11 + du_sym * du_Mr11 + dnu_sym * dn_Mr11 + tail_iv;
  out.M.im.a00 = mid_M.im.a00 + du_sym * du_Mi00 + dnu_sym * dn_Mi00 + tail_iv;
  out.M.im.a01 = mid_M.im.a01 + du_sym * du_Mi01 + dnu_sym * dn_Mi01;
  out.M.im.a11 = mid_M.im.a11 + du_sym * du_Mi11 + dnu_sym * dn_Mi11 + tail_iv;

  out.mu0_lo = std::min(sym2_lmin_lo(row, out.M.re, 0.0), sym2_lmin_lo(row, out.M.im, 0.0));
  double best_hi = std::numeric_limits<double>::infinity();
  for (int m = 0; m < K_u; ++m) {
    Sym2 mre{pt_M[static_cast<size_t>(m)].re.a00 + rem_M.re.a00 + dnu_sym * dn_Mr00 + tail_iv,
             pt_M[static_cast<size_t>(m)].re.a01 + rem_M.re.a01 + dnu_sym * dn_Mr01,
             pt_M[static_cast<size_t>(m)].re.a11 + rem_M.re.a11 + dnu_sym * dn_Mr11 + tail_iv};
    Sym2 mim{pt_M[static_cast<size_t>(m)].im.a00 + rem_M.im.a00 + dnu_sym * dn_Mi00 + tail_iv,
             pt_M[static_cast<size_t>(m)].im.a01 + rem_M.im.a01 + dnu_sym * dn_Mi01,
             pt_M[static_cast<size_t>(m)].im.a11 + rem_M.im.a11 + dnu_sym * dn_Mi11 + tail_iv};
    best_hi = std::min(best_hi, std::min(sym2_lmin_hi_point(row, mre), sym2_lmin_hi_point(row, mim)));
  }
  out.mu0_hi = best_hi;

  // Now enclose B_cub and s0_valid across (u_iv, nu_full):
  I c0, c1, c2;
  nu_coeffs_iv(row, nu_full, c0, c1, c2);
  I u2 = sq(u_iv);
  I s_iv = (u_iv * (c0 + c1 * u2 + c2 * sq(u2))) / (row.a0 + row.a2 * u2);
  I abs_sB(0.0, mag(row.sB));

  double Y_min = std::numeric_limits<double>::infinity();
  double D_max = 0.0;
  double E_max = 0.0;
  I anti_sum(0.0);
  const int nr_in = 16, nt_in = 32;
  std::vector<AngCell> ang_in = build_uniform_ang_grid(nt_in);
  I inv_pi_z = I(1.0) / PI_IV;
  I two_over_sqrt3 = I(2.0) / row.sqrt3;
  I two_over_3sqrt3 = two_over_sqrt3 / I(3.0);
  I sqrt6 = sqrt_iv(I(6.0));

  for (int ir = 0; ir < nr_in; ++ir) {
    I ar = I(R1) * rat_i64(ir, nr_in);
    I br = I(R1) * rat_i64(ir + 1, nr_in);
    I r_pos(ar.l, br.h);
    I r_sym(-br.h, br.h);
    I dr = br - ar;
    for (int it = 0; it < nt_in; ++it) {
      const AngCell& ang = ang_in[static_cast<size_t>(it)];
      I dt = ang.dt;
      I ct = ang.ct_box, st = ang.st_box, c2t = ang.c2t_box;

      I zx_p = r_pos * ct - u_iv, zy_p = r_pos * st;
      I T_p = sq(zx_p) + sq(zy_p);
      I gT_p = c0 + c1 * T_p + c2 * sq(T_p);
      I ulin_p = r_pos - I(2.0) * u_iv * ct;
      I Yhr_p = ct * gT_p - u_iv * ulin_p * (c1 + c2 * (T_p + u2))
                + s_iv * (row.aA * ulin_p + row.aB * (r_pos * c2t - I(2.0) * u_iv * ct));
      I Yhi_p = st * (gT_p + I(2.0) * s_iv * row.aB * zx_p);
      I Q_p = sq(Yhr_p) + sq(Yhi_p);
      check_true(Q_p.l > 0.0, "Q_p <= 0 in origin inner disk");
      Y_min = std::min(Y_min, sqrt_dn_strict(Q_p.l));
      I DT2_p = sq(T_p - I(1.0) + row.sA) + sq(T_p * row.inv_sqrt2 + abs_sB);
      D_max = std::max(D_max, sqrt_up_strict(DT2_p.h));
      E_max = std::max(E_max, expneg_iv(T_p).h);

      Jet1 rj(r_sym, I(1.0));
      Jet1 zx = ct * rj - u_iv;
      Jet1 zy = st * rj;
      Jet1 T = sq_j1(zx) + sq_j1(zy);
      Jet1 gT = c0 + c1 * T + c2 * sq_j1(T);
      Jet1 ulin = rj - (I(2.0) * u_iv * ct);
      Jet1 Yhr = ct * gT - u_iv * (ulin * (c1 + c2 * (T + u2)))
                 + s_iv * (row.aA * ulin + row.aB * (c2t * rj - (I(2.0) * u_iv * ct)));
      Jet1 Yhi = st * (gT + (I(2.0) * s_iv * row.aB) * zx);
      Jet1 Q = sq_j1(Yhr) + sq_j1(Yhi);
      check_true(Q.v.l > 0.0, "Q.v <= 0 on antipodal symmetric interval");
      I Q_sqrt = sqrt_iv(Q.v);
      I Q_3_2 = Q.v * Q_sqrt;
      I Q_2 = sq(Q.v);
      I DT2 = sq(T.v - I(1.0) + row.sA) + sq(T.v * row.inv_sqrt2 + abs_sB);
      I DT = sqrt_iv(DT2);
      I abs_dY = sqrt_iv(sq(Yhr.d) + sq(Yhi.d));
      I abs_Qr(0.0, mag(Q.d));
      I abs_Tr(0.0, mag(T.d));
      I term1 = (two_over_sqrt3 * DT2 * (sqrt6 * sqrt_iv(T.v) * Q_sqrt + DT * abs_dY)) / Q_3_2;
      I term2 = (two_over_3sqrt3 * (DT2 * DT) * (rat_i64(5, 2) * abs_Qr + Q.v * abs_Tr)) / Q_2;
      I H1 = (term1 + term2) * expneg_iv(T.v);
      anti_sum = anti_sum + (I(2.0) * inv_pi_z) * dr * dt * H1;
    }
  }

  double Q_out = 0.0;
  I z3_cub_sum(0.0), z3_qrt_sum(0.0);
  auto re_z3 = make_r_mesh(r_cut, 5.5, 64, 24);
  std::vector<AngCell> ang_z3_64 = build_uniform_ang_grid(64);
  std::vector<AngCell> ang_z3_16 = build_uniform_ang_grid(16);
  for (size_t ir = 0; ir + 1 < re_z3.size(); ++ir) {
    if (re_z3[ir + 1] <= R1) continue;
    double a_d = std::max(R1, re_z3[ir]);
    double b_d = re_z3[ir + 1];
    I r_box(a_d, b_d), dr(sub_dn(b_d, a_d), sub_up(b_d, a_d));
    bool pair_z3 = (b_d <= 5.5);
    const auto& angs_z3 = pair_z3 ? ang_z3_64 : ang_z3_16;
    for (const AngCell& ang : angs_z3) {
      I dt = ang.dt;
      I ct = ang.ct_box, st = ang.st_box, c2t = ang.c2t_box;

      I zx_p = r_box * ct - u_iv, zy_p = r_box * st;
      I T_p = sq(zx_p) + sq(zy_p);
      I gT_p = c0 + c1 * T_p + c2 * sq(T_p);
      I ulin_p = r_box - I(2.0) * u_iv * ct;
      I Yhr_p = ct * gT_p - u_iv * ulin_p * (c1 + c2 * (T_p + u2))
                + s_iv * (row.aA * ulin_p + row.aB * (r_box * c2t - I(2.0) * u_iv * ct));
      I Yhi_p = st * (gT_p + I(2.0) * s_iv * row.aB * zx_p);
      I Q_p = sq(Yhr_p) + sq(Yhi_p);
      check_true(Q_p.l > 0.0, "Q_p <= 0 in Zone III");
      I absYh_p = sqrt_iv(Q_p);
      I DT2_p = sq(T_p - I(1.0) + row.sA) + sq(T_p * row.inv_sqrt2 + abs_sB);
      I DT_p = sqrt_iv(DT2_p);
      Q_out = std::max(Q_out, (DT_p / (r_box * absYh_p)).h);

      if (pair_z3) {
        I zx_m = (-r_box) * ct - u_iv, zy_m = (-r_box) * st;
        I T_m = sq(zx_m) + sq(zy_m);
        I gT_m = c0 + c1 * T_m + c2 * sq(T_m);
        I ulin_m = r_box + I(2.0) * u_iv * ct;
        I Yhr_m = (-ct) * gT_m - u_iv * ulin_m * (c1 + c2 * (T_m + u2))
                  + s_iv * (row.aA * ulin_m + row.aB * (r_box * c2t + I(2.0) * u_iv * ct));
        I Yhi_m = (-st) * (gT_m + I(2.0) * s_iv * row.aB * zx_m);
        I Q_m = sq(Yhr_m) + sq(Yhi_m);
        check_true(Q_m.l > 0.0, "Q_m <= 0 in Zone III");
        I absYh_m = sqrt_iv(Q_m);
        I DT2_m = sq(T_m - I(1.0) + row.sA) + sq(T_m * row.inv_sqrt2 + abs_sB);
        I DT_m = sqrt_iv(DT2_m);
        Q_out = std::max(Q_out, (DT_m / (r_box * absYh_m)).h);

        I T_sum = I(2.0) * (sq(r_box) + u2);
        I ct2 = sq(ct);
        I Ysum_r = (I(-2.0) * u_iv * r_box) * (c1 * (I(1.0) + I(2.0) * ct2)
                   + c2 * (sq(r_box) + I(2.0) * u2 + I(4.0) * sq(r_box) * ct2 + I(8.0) * u2 * ct2))
                   + (I(2.0) * s_iv * r_box) * (row.aA + row.aB * c2t);
        I Ysum_i = (I(-4.0) * u_iv * r_box * (ct * st)) * (c1 + c2 * T_sum)
                   + (I(4.0) * s_iv * row.aB * r_box) * (ct * st);
        I S_Y = sqrt_iv(sq(Ysum_r) + sq(Ysum_i));
        I Delta_d = (I(2.0) * sqrt6) * u_iv * r_box;
        I M_sum = DT_p * S_Y + Delta_d * absYh_m;
        I E_p = expneg_iv(T_p) / (r_box * sq(Q_p) * absYh_p);
        I E_m = expneg_iv(T_m) / (r_box * sq(Q_m) * absYh_m);
        I abs_dE(0.0, mag(E_p - E_m));
        I cub_pair = M_sum * DT2_p * Q_p * E_p
                     + DT_m * absYh_m * M_sum * (DT_p * absYh_p + DT_m * absYh_m) * E_p
                     + (DT2_m * DT_m) * Q_m * absYh_m * abs_dE;
        I cub_unp = two_over_3sqrt3 * ((DT2_p * DT_p) * expneg_iv(T_p) / (r_box * Q_p)
                                     + (DT2_m * DT_m) * expneg_iv(T_m) / (r_box * Q_m));
        double cub_cell_hi = std::min(cub_pair.h, cub_unp.h);
        z3_cub_sum = z3_cub_sum + inv_pi_z * dr * dt * I(0.0, cub_cell_hi);

        I qrt_both = rat_i64(4, 7) * (sq(DT2_p) * expneg_iv(T_p) / (sq(r_box) * Q_p * absYh_p)
                                    + sq(DT2_m) * expneg_iv(T_m) / (sq(r_box) * Q_m * absYh_m));
        z3_qrt_sum = z3_qrt_sum + inv_pi_z * dr * dt * qrt_both;
      } else {
        I integrand = (I(2.0) * inv_pi_z) * (two_over_3sqrt3 + rat_i64(2, 7))
                      * (DT2_p * DT_p) / (r_box * Q_p) * expneg_iv(T_p);
        z3_cub_sum = z3_cub_sum + dr * dt * integrand;
      }
    }
  }

  // Validity cap on s0 across the full subinterval nu_full:
  double cap1 = div_dn(mul_dn(R1, Y_min), mul_up(2.0, D_max));
  double cap2 = div_dn(1.0, mul_up(2.0, Q_out));
  double cap3 = mul_dn(2.0, mul_dn(c1.l, row.inv_sqrt2.l));
  double raw_slk = std::max(1e-4, sub_up(out.mu0_lo, row.mu0_t.l));
  double cap4 = (row.b_t.l > 0.0) ? 0.0078125 : std::min(0.0078125, 0.5 * raw_slk);
  out.s0_valid_lo = std::min({cap1, cap2, cap3, cap4});

  // Zone IV (r >= r_cut): T0 = (12 - 3)^2 = 81
  I t0(81.0);
  I g_t0 = c0 + c1 * t0 + c2 * sq(t0);
  I z4_tail = (I(8.0) * sqrt_iv(I(2.0)) * (sq(t0) + I(2.0) * t0 + I(2.0)) * expneg_iv(t0)) / sq(g_t0);

  // Zone I (15/4) + Zone II quartic (4/7) = 121/28 * E_max * D_max^3 / Y_min^2:
  I z12 = rat_i64(121, 28) * I(E_max) * (I(D_max) * sq(I(D_max))) / sq(I(Y_min));
  I z3_tot = I(0.0, z3_cub_sum.h) + I(0.0, mul_up(out.s0_valid_lo, z3_qrt_sum.h));
  I B_cub_tot = z12 + I(0.0, anti_sum.h) + z3_tot + I(0.0, z4_tail.h);
  out.B_cub_hi = B_cub_tot.h;

  // Choose largest dyadic s0 = 2^{-k} (k = 4..18) <= s0_valid_lo that satisfies strict PSD and mu0' - b*s0 >= mu_glob:
  out.s0 = 0.0;
  for (int k = 4; k <= 18; ++k) {
    double cand = pow2_exact(-k);
    if (cand > out.s0_valid_lo) continue;
    if (row.b_t.h > 0.0 && sub_dn(row.mu0_t.l, mul_up(row.b_t.h, cand)) < row.mug_t.h) continue;
    double excess_b = std::max(0.0, sub_up(out.B_cub_hi, row.b_t.l));
    double shift = add_up(row.mu0_t.h, mul_up(excess_b, cand));
    if (check_sym2_psd_strict(row, out.M.re, shift) && check_sym2_psd_strict(row, out.M.im, shift)) {
      out.s0 = cand;
      break;
    }
  }
  return out;
}

// ============================================================================
// 7. Hierarchical AM-GM Cell Grids, Scalar FE_UPWARD Evaluator, & Counterexample Check
// ============================================================================
struct alignas(16) AmgmCell {
  double A0_lo[8];
  double A0_hi[8];
  double b0_nlo[4][8], b0_hi[4][8];
  double M0_nlo[10][8], M0_hi[10][8];
  double Au_lo, Au_hi;
  double bu_nlo[4], bu_hi[4];
  double Mu_nlo[10], Mu_hi[10];
  double An_lo, An_hi;
  double bn_nlo[4], bn_hi[4];
  double Mn_nlo[10], Mn_hi[10];
};

struct AmgmGrid {
  double ul, uh, du, dnu;
  int K_u = 1;
  bool has_nu = false;
  double tail_coeff = 0.0;
  double Gu_lo[10] = {};
  double Gu_hi[10] = {};
  double Gn_lo[10] = {};
  double Gn_hi[10] = {};
  std::vector<int> ring_nt;
  std::vector<AmgmCell> cells;
};

static AmgmCell merge_amgm_4(const AmgmCell& c0, const AmgmCell& c1,
                             const AmgmCell& c2, const AmgmCell& c3, int K_u) {
  AmgmCell out{};
  for (int m = 0; m < K_u; ++m) {
    out.A0_lo[m] = add_dn(add_dn(c0.A0_lo[m], c1.A0_lo[m]), add_dn(c2.A0_lo[m], c3.A0_lo[m]));
    out.A0_hi[m] = add_up(add_up(c0.A0_hi[m], c1.A0_hi[m]), add_up(c2.A0_hi[m], c3.A0_hi[m]));
    for (int i = 0; i < 4; ++i) {
      out.b0_nlo[i][m] = add_up(add_up(c0.b0_nlo[i][m], c1.b0_nlo[i][m]), add_up(c2.b0_nlo[i][m], c3.b0_nlo[i][m]));
      out.b0_hi[i][m] = add_up(add_up(c0.b0_hi[i][m], c1.b0_hi[i][m]), add_up(c2.b0_hi[i][m], c3.b0_hi[i][m]));
    }
    for (int k = 0; k < 10; ++k) {
      out.M0_nlo[k][m] = add_up(add_up(c0.M0_nlo[k][m], c1.M0_nlo[k][m]), add_up(c2.M0_nlo[k][m], c3.M0_nlo[k][m]));
      out.M0_hi[k][m] = add_up(add_up(c0.M0_hi[k][m], c1.M0_hi[k][m]), add_up(c2.M0_hi[k][m], c3.M0_hi[k][m]));
    }
  }
  out.Au_lo = add_dn(add_dn(c0.Au_lo, c1.Au_lo), add_dn(c2.Au_lo, c3.Au_lo));
  out.Au_hi = add_up(add_up(c0.Au_hi, c1.Au_hi), add_up(c2.Au_hi, c3.Au_hi));
  out.An_lo = add_dn(add_dn(c0.An_lo, c1.An_lo), add_dn(c2.An_lo, c3.An_lo));
  out.An_hi = add_up(add_up(c0.An_hi, c1.An_hi), add_up(c2.An_hi, c3.An_hi));
  for (int i = 0; i < 4; ++i) {
    out.bu_nlo[i] = add_up(add_up(c0.bu_nlo[i], c1.bu_nlo[i]), add_up(c2.bu_nlo[i], c3.bu_nlo[i]));
    out.bu_hi[i] = add_up(add_up(c0.bu_hi[i], c1.bu_hi[i]), add_up(c2.bu_hi[i], c3.bu_hi[i]));
    out.bn_nlo[i] = add_up(add_up(c0.bn_nlo[i], c1.bn_nlo[i]), add_up(c2.bn_nlo[i], c3.bn_nlo[i]));
    out.bn_hi[i] = add_up(add_up(c0.bn_hi[i], c1.bn_hi[i]), add_up(c2.bn_hi[i], c3.bn_hi[i]));
  }
  for (int k = 0; k < 10; ++k) {
    out.Mu_nlo[k] = add_up(add_up(c0.Mu_nlo[k], c1.Mu_nlo[k]), add_up(c2.Mu_nlo[k], c3.Mu_nlo[k]));
    out.Mu_hi[k] = add_up(add_up(c0.Mu_hi[k], c1.Mu_hi[k]), add_up(c2.Mu_hi[k], c3.Mu_hi[k]));
    out.Mn_nlo[k] = add_up(add_up(c0.Mn_nlo[k], c1.Mn_nlo[k]), add_up(c2.Mn_nlo[k], c3.Mn_nlo[k]));
    out.Mn_hi[k] = add_up(add_up(c0.Mn_hi[k], c1.Mn_hi[k]), add_up(c2.Mn_hi[k], c3.Mn_hi[k]));
  }
  return out;
}

static AmgmGrid coarsen_amgm_2x2(const AmgmGrid& fine, bool subsample_u = false) {
  require_fe_upward();
  AmgmGrid g;
  g.ul = fine.ul;
  g.uh = fine.uh;
  std::vector<int> keep_m;
  if (subsample_u && fine.K_u == 8) {
    keep_m = {1, 6};
    g.K_u = 2;
    g.du = mul_up(5.0, fine.du);
  } else if (subsample_u && fine.K_u == 4) {
    keep_m = {1, 2};
    g.K_u = 2;
    g.du = mul_up(3.0, fine.du);
  } else {
    for (int m = 0; m < fine.K_u; ++m) keep_m.push_back(m);
    g.K_u = fine.K_u;
    g.du = fine.du;
  }
  g.dnu = fine.dnu;
  g.has_nu = fine.has_nu;
  g.tail_coeff = fine.tail_coeff;
  for (int k = 0; k < 10; ++k) {
    g.Gu_lo[k] = fine.Gu_lo[k]; g.Gu_hi[k] = fine.Gu_hi[k];
    g.Gn_lo[k] = fine.Gn_lo[k]; g.Gn_hi[k] = fine.Gn_hi[k];
  }
  int nrings_f = static_cast<int>(fine.ring_nt.size());
  check_true((nrings_f % 2) == 0, "Odd ring count in coarsen_amgm_2x2");
  size_t off = 0;
  for (int ir = 0; ir < nrings_f; ir += 2) {
    int nt0 = fine.ring_nt[static_cast<size_t>(ir)];
    int nt1 = fine.ring_nt[static_cast<size_t>(ir + 1)];
    check_true(nt0 == nt1 && (nt0 % 2) == 0, "Mismatched or odd ring_nt in coarsen_amgm_2x2");
    int nt_c = nt0 / 2;
    g.ring_nt.push_back(nt_c);
    size_t row0 = off;
    size_t row1 = off + static_cast<size_t>(nt0);
    for (int it = 0; it < nt_c; ++it) {
      size_t j0 = static_cast<size_t>(2 * it);
      AmgmCell mc = merge_amgm_4(fine.cells[row0 + j0], fine.cells[row0 + j0 + 1],
                                 fine.cells[row1 + j0], fine.cells[row1 + j0 + 1], fine.K_u);
      if (static_cast<int>(keep_m.size()) == fine.K_u) {
        g.cells.push_back(mc);
      } else {
        AmgmCell sc{};
        for (size_t q = 0; q < keep_m.size(); ++q) {
          int fm = keep_m[q];
          sc.A0_lo[q] = mc.A0_lo[fm];
          sc.A0_hi[q] = mc.A0_hi[fm];
          for (int i = 0; i < 4; ++i) { sc.b0_nlo[i][q] = mc.b0_nlo[i][fm]; sc.b0_hi[i][q] = mc.b0_hi[i][fm]; }
          for (int k = 0; k < 10; ++k) { sc.M0_nlo[k][q] = mc.M0_nlo[k][fm]; sc.M0_hi[k][q] = mc.M0_hi[k][fm]; }
        }
        sc.Au_lo = mc.Au_lo; sc.Au_hi = mc.Au_hi; sc.An_lo = mc.An_lo; sc.An_hi = mc.An_hi;
        for (int i = 0; i < 4; ++i) { sc.bu_nlo[i] = mc.bu_nlo[i]; sc.bu_hi[i] = mc.bu_hi[i]; sc.bn_nlo[i] = mc.bn_nlo[i]; sc.bn_hi[i] = mc.bn_hi[i]; }
        for (int k = 0; k < 10; ++k) { sc.Mu_nlo[k] = mc.Mu_nlo[k]; sc.Mu_hi[k] = mc.Mu_hi[k]; sc.Mn_nlo[k] = mc.Mn_nlo[k]; sc.Mn_hi[k] = mc.Mn_hi[k]; }
        g.cells.push_back(sc);
      }
    }
    off += static_cast<size_t>(2 * nt0);
  }
  check_true(off == fine.cells.size(), "Cell offset mismatch in coarsen_amgm_2x2");
  return g;
}

static AmgmCell integrate_amgm_cell(const RowSpec& row, double r0, double r1,
                                    const AngCell* sub_angs, int nsub_r, int nsub_t,
                                    const std::vector<UPointPrep>& up_mids, const UPointPrep& up_iv,
                                    I u_iv, I nu_mid, I nu_full, bool has_du, bool has_nu, I inv_pi) {
  const int K_u = static_cast<int>(up_mids.size());
  std::vector<I> pt_A(static_cast<size_t>(K_u), I(0.0));
  std::vector<std::array<I, 4>> pt_b(static_cast<size_t>(K_u));
  std::vector<std::array<I, 10>> pt_M(static_cast<size_t>(K_u));
  I rem_A(0.0), sum_Au(0.0), sum_An(0.0);
  I rem_b[4], sum_bu[4], sum_bn[4];
  I rem_M[10], sum_Mu[10], sum_Mn[10];
  I inv_24 = rat_i64(1, 24);

  for (int ir = 0; ir < nsub_r; ++ir) {
    I ar = I(r0) + (I(r1) - I(r0)) * rat_i64(ir, nsub_r);
    I br = I(r0) + (I(r1) - I(r0)) * rat_i64(ir + 1, nsub_r);
    I r_box(ar.l, br.h), dr = br - ar, dr2 = sq(dr), r_mid = I(0.5) * (ar + br);
    bool has_inv_r = (r_box.l >= 0.25);
    I inv_r_box = has_inv_r ? (I(1.0) / r_box) : I(0.0);
    for (int it = 0; it < nsub_t; ++it) {
      const AngCell& ang = sub_angs[it];
      I area = dr * ang.dt;

      if (r0 < 7.0) {
        for (int m = 0; m < K_u; ++m) {
          auto m0 = eval_mp_pt_fast<MP_WANT_AMGM>(row, up_mids[static_cast<size_t>(m)], r_mid,
                                                  ang.ct_mid, ang.st_mid, ang.c2t_mid, inv_pi);
          pt_A[static_cast<size_t>(m)] = pt_A[static_cast<size_t>(m)] + area * m0.fA;
          for (int i = 0; i < 4; ++i) {
            pt_b[static_cast<size_t>(m)][static_cast<size_t>(i)] =
                pt_b[static_cast<size_t>(m)][static_cast<size_t>(i)] + area * m0.fb[i];
          }
          for (int k = 0; k < 10; ++k) {
            pt_M[static_cast<size_t>(m)][static_cast<size_t>(k)] =
                pt_M[static_cast<size_t>(m)][static_cast<size_t>(k)] + area * m0.fM[k];
          }
        }
        auto jr = eval_mp_jet2_fast<MP_WANT_AMGM>(row, up_iv, Jet2(r_box, I(1.0), I(0.0)),
                                                  ang.ct_j2_r, ang.st_j2_r, ang.c2t_j2_r, inv_pi);
        auto jt = eval_mp_jet2_fast<MP_WANT_AMGM>(row, up_iv, Jet2(r_mid, I(0.0), I(0.0)),
                                                  ang.ct_j2_t, ang.st_j2_t, ang.c2t_j2_t, inv_pi);
        rem_A = rem_A + area * inv_24 * (dr2 * jr.fA.d2 + ang.dt2 * jt.fA.d2);
        for (int i = 0; i < 4; ++i) {
          rem_b[i] = rem_b[i] + area * inv_24 * (dr2 * jr.fb[i].d2 + ang.dt2 * jt.fb[i].d2);
        }
        for (int k = 0; k < 10; ++k) {
          rem_M[k] = rem_M[k] + area * inv_24 * (dr2 * jr.fM[k].d2 + ang.dt2 * jt.fM[k].d2);
        }
      } else {
        auto mb = eval_mp_pt_fast<MP_WANT_AMGM>(row, up_iv, r_box, ang.ct_box, ang.st_box, ang.c2t_box, inv_pi);
        rem_A = rem_A + area * mb.fA;
        for (int i = 0; i < 4; ++i) rem_b[i] = rem_b[i] + area * mb.fb[i];
        for (int k = 0; k < 10; ++k) rem_M[k] = rem_M[k] + area * mb.fM[k];
      }

      if (has_du) {
        auto ju = eval_mp_jet1_fast<MP_WANT_AMGM>(row, Jet1(u_iv, I(1.0)), Jet1(nu_mid, I(0.0)),
                                                  r_box, inv_r_box, has_inv_r, ang.ct_box, ang.st_box, ang.c2t_box, inv_pi);
        sum_Au = sum_Au + area * ju.fA.d;
        for (int i = 0; i < 4; ++i) sum_bu[i] = sum_bu[i] + area * ju.fb[i].d;
        for (int k = 0; k < 10; ++k) sum_Mu[k] = sum_Mu[k] + area * ju.fM[k].d;
      }
      if (has_nu) {
        auto jn = eval_mp_jet1_fast<MP_WANT_AMGM>(row, Jet1(u_iv, I(0.0)), Jet1(nu_full, I(1.0)),
                                                  r_box, inv_r_box, has_inv_r, ang.ct_box, ang.st_box, ang.c2t_box, inv_pi);
        sum_An = sum_An + area * jn.fA.d;
        for (int i = 0; i < 4; ++i) sum_bn[i] = sum_bn[i] + area * jn.fb[i].d;
        for (int k = 0; k < 10; ++k) sum_Mn[k] = sum_Mn[k] + area * jn.fM[k].d;
      }
    }
  }
  AmgmCell cell{};
  for (int m = 0; m < K_u; ++m) {
    I sA = pt_A[static_cast<size_t>(m)] + rem_A;
    check_true(sA.h > 0.0, "Non-positive A0_hi in AmgmCell");
    cell.A0_lo[m] = sA.l;
    cell.A0_hi[m] = sA.h;
    for (int i = 0; i < 4; ++i) {
      I bi = pt_b[static_cast<size_t>(m)][static_cast<size_t>(i)] + rem_b[i];
      cell.b0_nlo[i][m] = -bi.l;
      cell.b0_hi[i][m] = bi.h;
    }
    for (int k = 0; k < 10; ++k) {
      I mk = pt_M[static_cast<size_t>(m)][static_cast<size_t>(k)] + rem_M[k];
      cell.M0_nlo[k][m] = -mk.l;
      cell.M0_hi[k][m] = mk.h;
    }
  }
  cell.Au_lo = sum_Au.l; cell.Au_hi = sum_Au.h;
  cell.An_lo = sum_An.l; cell.An_hi = sum_An.h;
  for (int i = 0; i < 4; ++i) {
    cell.bu_nlo[i] = -sum_bu[i].l; cell.bu_hi[i] = sum_bu[i].h;
    cell.bn_nlo[i] = -sum_bn[i].l; cell.bn_hi[i] = sum_bn[i].h;
  }
  for (int k = 0; k < 10; ++k) {
    cell.Mu_nlo[k] = -sum_Mu[k].l; cell.Mu_hi[k] = sum_Mu[k].h;
    cell.Mn_nlo[k] = -sum_Mn[k].l; cell.Mn_hi[k] = sum_Mn[k].h;
  }
  return cell;
}

static void build_amgm_hierarchy(const RowSpec& row, double ul, double uh, I nu_a, I nu_b,
                                 int grid_tier, std::array<AmgmGrid, 3>& out_grids) {
  require_fe_upward();
  const double r_cut = 12.0;
  double du_full = mul_up(0.5, sub_up(uh, ul));
  int K_u = (du_full > 0.0) ? 8 : 1;
  check_true(K_u <= 8, "K_u exceeds AmgmCell capacity");

  int n1 = (grid_tier >= 2) ? 104 : ((grid_tier == 1) ? 80 : 64);
  int n2 = 16;
  int nt_in = (grid_tier >= 2) ? 104 : ((grid_tier == 1) ? 80 : 64);
  int nt_out = 16;
  int sr_in = 2;
  int st_in = (grid_tier >= 2) ? 3 : 2;
  int sr_out = 2;
  int st_out = 2;

  I nu_mid, nu_full;
  double dnu_half = 0.0;
  split_nu_midpoint(nu_a, nu_b, nu_mid, dnu_half, nu_full);

  AmgmGrid g2;
  g2.ul = ul;
  g2.uh = uh;
  g2.K_u = K_u;
  g2.du = div_up(du_full, static_cast<double>(K_u));
  g2.dnu = dnu_half;
  g2.has_nu = (dnu_half > 0.0);
  g2.tail_coeff = certified_radial_tail(row, 3.0, nu_a, nu_b, r_cut);

  I u_iv(ul, uh);
  I inv_pi = I(1.0) / PI_IV;
  std::vector<UPointPrep> up_mids;
  up_mids.reserve(static_cast<size_t>(K_u));
  for (int m = 0; m < K_u; ++m) {
    I um = I(ul) + (I(uh) - I(ul)) * rat_i64(2 * m + 1, 2 * K_u);
    up_mids.push_back(make_upoint_prep(row, um, nu_mid));
  }
  UPointPrep up_iv = make_upoint_prep(row, u_iv, nu_mid);

  // Precompute angular subcell trig tables ONCE per bulk slab (nt_in * st_in + nt_out * st_out cells):
  std::vector<AngCell> ang_in_sub = build_uniform_ang_grid(nt_in * st_in);
  std::vector<AngCell> ang_out_sub = build_uniform_ang_grid(nt_out * st_out);

  double r_mid = std::min(6.0, std::max(3.2, uh + 2.5));
  auto re = make_r_mesh(r_cut, r_mid, n1, n2);
  int nrings = static_cast<int>(re.size()) - 1;
  g2.ring_nt.reserve(static_cast<size_t>(nrings));
  g2.cells.reserve(static_cast<size_t>(n1 * nt_in + n2 * nt_out));

  for (int ir = 0; ir < nrings; ++ir) {
    int ir_pair = ir & ~3;
    bool is_in = (ir_pair < n1);
    int nt_ring = is_in ? nt_in : nt_out;
    int sr = is_in ? sr_in : sr_out;
    int st = is_in ? st_in : st_out;
    const AngCell* base_angs = is_in ? ang_in_sub.data() : ang_out_sub.data();
    g2.ring_nt.push_back(nt_ring);
    for (int it = 0; it < nt_ring; ++it) {
      g2.cells.push_back(integrate_amgm_cell(row, re[ir], re[ir + 1], base_angs + it * st, sr, st,
                                             up_mids, up_iv, u_iv, nu_mid, nu_full,
                                             du_full > 0.0, g2.has_nu, inv_pi));
    }
  }

  if (du_full > 0.0 || g2.has_nu) {
    I Gn_acc[10];
    I inv_24 = rat_i64(1, 24);
    auto lift_j1 = [](const Jet1& j) -> Jet12 { return Jet12(Jet2(j.v), Jet2(j.d)); };
    auto eval_gu_j12_d2 = [&](const Jet12& u_j, const Jet12& c0_j, const Jet12& c1_j, const Jet12& c2_j,
                              const Jet12& u2_j, const Jet12& s_j,
                              const Jet2& r_j2, const Jet2& ct_j2, const Jet2& st_j2, const Jet2& c2t_j2,
                              I out_d2[10]) {
      Jet12 r_j(r_j2), ct_j(ct_j2), st_j(st_j2), c2t_j(c2t_j2);
      Jet12 zx = r_j * ct_j - u_j;
      Jet12 zy = r_j * st_j;
      Jet12 zx2 = sq_j12(zx), zy2 = sq_j12(zy);
      Jet12 T = zx2 + zy2;
      Jet12 gT = c0_j + c1_j * T + c2_j * sq_j12(T);
      Jet12 u_lin = r_j - I(2.0) * (u_j * ct_j);
      Jet12 Yhr = ct_j * gT - u_j * (u_lin * (c1_j + c2_j * (T + u2_j)))
                  + s_j * (row.aA * u_lin + row.aB * (r_j * c2t_j - I(2.0) * (u_j * ct_j)));
      Jet12 Yhi = st_j * (gT + (I(2.0) * row.aB) * (s_j * zx));
      Jet12 Q = sq_j12(Yhr) + sq_j12(Yhi);
      if (T.v.v.l > 0.0) {
        I Q_lag = (sq(s_j.v.v) * sq(st_j2.v) * sq(row.a0 + (row.aA - row.aB) * T.v.v)) / T.v.v;
        if (Q_lag.l > Q.v.v.l && Q_lag.l <= Q.v.v.h) Q.v.v.l = Q_lag.l;
      }
      Jet12 invYh = inv_sqrt_j12(Q);
      Jet12 w_cell = (inv_pi * expneg_j12(T)) * invYh;
      Jet12 tA = T + (row.sA - I(1.0));
      Jet12 z2r = row.inv_sqrt2 * (zx2 - zy2);
      Jet12 z2i = (I(2.0) * row.inv_sqrt2) * (zx * zy);
      Jet12 pr1 = z2r + row.sB;
      Jet12 pi3 = (-z2r) + row.sB;
      Jet12 tA2 = sq_j12(tA), z2i2 = sq_j12(z2i);
      out_d2[0] = (w_cell * tA2).d.d2;
      out_d2[1] = (w_cell * (tA * pr1)).d.d2;
      out_d2[4] = (w_cell * (sq_j12(pr1) + z2i2)).d.d2;
      out_d2[7] = out_d2[0];
      out_d2[8] = (w_cell * (tA * pi3)).d.d2;
      out_d2[9] = (w_cell * (sq_j12(pi3) + z2i2)).d.d2;
    };

    auto make_param_j12 = [&](Jet1 u_j1, Jet1 nu_j1, Jet12& u_j, Jet12& c0_j, Jet12& c1_j, Jet12& c2_j, Jet12& u2_j, Jet12& s_j) {
      Jet1 c0_1 = row.sqrt3 * nu_j1 + (row.l - I(2.0) * row.beta);
      Jet1 c1_1 = (-row.sqrt3) * nu_j1 + row.beta;
      Jet1 c2_1 = row.inv_sqrt12 * nu_j1;
      Jet1 u2_1 = sq_j1(u_j1);
      Jet1 s_1 = (u_j1 * (c0_1 + c1_1 * u2_1 + c2_1 * sq_j1(u2_1))) * inv_j1(row.a2 * u2_1 + row.a0);
      u_j = lift_j1(u_j1); c0_j = lift_j1(c0_1); c1_j = lift_j1(c1_1); c2_j = lift_j1(c2_1); u2_j = lift_j1(u2_1); s_j = lift_j1(s_1);
    };

    Jet12 uu_j, uc0_j, uc1_j, uc2_j, uu2_j, us_j;
    Jet12 nu_j, nc0_j, nc1_j, nc2_j, nu2_j, ns_j;
    int n_u_sub = (du_full > 0.0 && grid_tier >= 1) ? 4 : 1;
    I Gu_hull[10];
    bool gu_init = false;
    int nr_g = (grid_tier >= 2) ? 72 : 48;
    int nt_half = (grid_tier >= 2) ? 48 : 32;
    std::vector<AngCell> ang_gu_fine = build_uniform_ang_grid(2 * nt_half);
    std::vector<AngCell> ang_gu_16 = build_uniform_ang_grid(16);
    auto re_g = make_r_mesh(r_cut, r_mid, (3 * nr_g) / 4, nr_g / 4);
    for (int usub = 0; usub < n_u_sub; ++usub) {
      I u_sub_iv = (n_u_sub == 1) ? u_iv
                 : I(ul + ((uh - ul) * usub) / n_u_sub, ul + ((uh - ul) * (usub + 1)) / n_u_sub);
      if (usub == 0) u_sub_iv.l = ul;
      if (usub + 1 == n_u_sub) u_sub_iv.h = uh;
      I Gu_part[10];
      bool do_nu_now = (g2.has_nu && usub == 0);
      if (du_full > 0.0) make_param_j12(Jet1(u_sub_iv, I(1.0)), Jet1(nu_mid, I(0.0)), uu_j, uc0_j, uc1_j, uc2_j, uu2_j, us_j);
      if (do_nu_now) make_param_j12(Jet1(u_iv, I(0.0)), Jet1(nu_full, I(1.0)), nu_j, nc0_j, nc1_j, nc2_j, nu2_j, ns_j);

      for (size_t ir = 0; ir + 1 < re_g.size(); ++ir) {
        I ar(re_g[ir]), br(re_g[ir + 1]);
        I r_box(ar.l, br.h), dr = br - ar, dr2 = sq(dr), r_mid_g = I(0.5) * (ar + br);
        bool has_inv_r = (r_box.l >= 0.25);
        I inv_r_box = has_inv_r ? (I(1.0) / r_box) : I(0.0);
        I inv_r_mid = (r_mid_g.l >= 0.25) ? (I(1.0) / r_mid_g) : I(0.0);
        bool has_inv_rm = (r_mid_g.l >= 0.25);
        bool fine_gu = (re_g[ir] < r_mid + 1.0);
        const auto& ang_gu = fine_gu ? ang_gu_fine : ang_gu_16;
        int nth = fine_gu ? nt_half : 8;
        Jet2 r_j2_box(r_box, I(1.0), I(0.0));
        Jet2 r_j2_mid(r_mid_g, I(0.0), I(0.0));
        for (int j = 0; j < nth; ++j) {
          const AngCell& a1 = ang_gu[static_cast<size_t>(j)];
          const AngCell& a2 = ang_gu[static_cast<size_t>(2 * nth - 1 - j)];
          I area = dr * a1.dt;
          if (fine_gu) {
            if (du_full > 0.0) {
              auto m1 = eval_mp_jet1_fast<MP_WANT_GU>(row, Jet1(u_sub_iv, I(1.0)), Jet1(nu_mid, I(0.0)),
                                                      r_mid_g, inv_r_mid, has_inv_rm, a1.ct_mid, a1.st_mid, a1.c2t_mid, inv_pi);
              auto m2 = eval_mp_jet1_fast<MP_WANT_GU>(row, Jet1(u_sub_iv, I(1.0)), Jet1(nu_mid, I(0.0)),
                                                      r_mid_g, inv_r_mid, has_inv_rm, a2.ct_mid, a2.st_mid, a2.c2t_mid, inv_pi);
              I dr1[10], dr2v[10], dt1[10], dt2v[10];
              eval_gu_j12_d2(uu_j, uc0_j, uc1_j, uc2_j, uu2_j, us_j, r_j2_box, a1.ct_j2_r, a1.st_j2_r, a1.c2t_j2_r, dr1);
              eval_gu_j12_d2(uu_j, uc0_j, uc1_j, uc2_j, uu2_j, us_j, r_j2_box, a2.ct_j2_r, a2.st_j2_r, a2.c2t_j2_r, dr2v);
              eval_gu_j12_d2(uu_j, uc0_j, uc1_j, uc2_j, uu2_j, us_j, r_j2_mid, a1.ct_j2_t, a1.st_j2_t, a1.c2t_j2_t, dt1);
              eval_gu_j12_d2(uu_j, uc0_j, uc1_j, uc2_j, uu2_j, us_j, r_j2_mid, a2.ct_j2_t, a2.st_j2_t, a2.c2t_j2_t, dt2v);
              for (int idx : {0, 1, 4, 7, 8, 9}) {
                Gu_part[idx] = Gu_part[idx] + area * ((m1.fM[idx].d + m2.fM[idx].d)
                              + inv_24 * (dr2 * (dr1[idx] + dr2v[idx]) + a1.dt2 * (dt1[idx] + dt2v[idx])));
              }
            }
            if (do_nu_now) {
              auto n1 = eval_mp_jet1_fast<MP_WANT_GU>(row, Jet1(u_iv, I(0.0)), Jet1(nu_full, I(1.0)),
                                                      r_mid_g, inv_r_mid, has_inv_rm, a1.ct_mid, a1.st_mid, a1.c2t_mid, inv_pi);
              auto n2 = eval_mp_jet1_fast<MP_WANT_GU>(row, Jet1(u_iv, I(0.0)), Jet1(nu_full, I(1.0)),
                                                      r_mid_g, inv_r_mid, has_inv_rm, a2.ct_mid, a2.st_mid, a2.c2t_mid, inv_pi);
              I dr1[10], dr2v[10], dt1[10], dt2v[10];
              eval_gu_j12_d2(nu_j, nc0_j, nc1_j, nc2_j, nu2_j, ns_j, r_j2_box, a1.ct_j2_r, a1.st_j2_r, a1.c2t_j2_r, dr1);
              eval_gu_j12_d2(nu_j, nc0_j, nc1_j, nc2_j, nu2_j, ns_j, r_j2_box, a2.ct_j2_r, a2.st_j2_r, a2.c2t_j2_r, dr2v);
              eval_gu_j12_d2(nu_j, nc0_j, nc1_j, nc2_j, nu2_j, ns_j, r_j2_mid, a1.ct_j2_t, a1.st_j2_t, a1.c2t_j2_t, dt1);
              eval_gu_j12_d2(nu_j, nc0_j, nc1_j, nc2_j, nu2_j, ns_j, r_j2_mid, a2.ct_j2_t, a2.st_j2_t, a2.c2t_j2_t, dt2v);
              for (int idx : {0, 1, 4, 7, 8, 9}) {
                Gn_acc[idx] = Gn_acc[idx] + area * ((n1.fM[idx].d + n2.fM[idx].d)
                              + inv_24 * (dr2 * (dr1[idx] + dr2v[idx]) + a1.dt2 * (dt1[idx] + dt2v[idx])));
              }
            }
          } else {
            if (du_full > 0.0) {
              auto j1 = eval_mp_jet1_fast<MP_WANT_GU>(row, Jet1(u_sub_iv, I(1.0)), Jet1(nu_mid, I(0.0)),
                                                      r_box, inv_r_box, has_inv_r, a1.ct_box, a1.st_box, a1.c2t_box, inv_pi);
              auto j2 = eval_mp_jet1_fast<MP_WANT_GU>(row, Jet1(u_sub_iv, I(1.0)), Jet1(nu_mid, I(0.0)),
                                                      r_box, inv_r_box, has_inv_r, a2.ct_box, a2.st_box, a2.c2t_box, inv_pi);
              for (int idx : {0, 1, 4, 7, 8, 9}) Gu_part[idx] = Gu_part[idx] + area * (j1.fM[idx].d + j2.fM[idx].d);
            }
            if (do_nu_now) {
              auto n1 = eval_mp_jet1_fast<MP_WANT_GU>(row, Jet1(u_iv, I(0.0)), Jet1(nu_full, I(1.0)),
                                                      r_box, inv_r_box, has_inv_r, a1.ct_box, a1.st_box, a1.c2t_box, inv_pi);
              auto n2 = eval_mp_jet1_fast<MP_WANT_GU>(row, Jet1(u_iv, I(0.0)), Jet1(nu_full, I(1.0)),
                                                      r_box, inv_r_box, has_inv_r, a2.ct_box, a2.st_box, a2.c2t_box, inv_pi);
              for (int idx : {0, 1, 4, 7, 8, 9}) Gn_acc[idx] = Gn_acc[idx] + area * (n1.fM[idx].d + n2.fM[idx].d);
            }
          }
        }
      }
      if (du_full > 0.0) {
        for (int idx : {0, 1, 4, 7, 8, 9}) {
          if (!gu_init) Gu_hull[idx] = Gu_part[idx];
          else Gu_hull[idx] = I(std::min(Gu_hull[idx].l, Gu_part[idx].l), std::max(Gu_hull[idx].h, Gu_part[idx].h));
        }
        gu_init = true;
      }
    }
    if (du_full > 0.0) {
      for (int k = 0; k < 10; ++k) { g2.Gu_lo[k] = Gu_hull[k].l; g2.Gu_hi[k] = Gu_hull[k].h; }
    }
    if (g2.has_nu) {
      for (int k = 0; k < 10; ++k) { g2.Gn_lo[k] = Gn_acc[k].l; g2.Gn_hi[k] = Gn_acc[k].h; }
    }
  }
  AmgmGrid g1 = coarsen_amgm_2x2(g2);
  AmgmGrid g0 = coarsen_amgm_2x2(g1);
  out_grids[0] = std::move(g0);
  out_grids[1] = std::move(g1);
  out_grids[2] = std::move(g2);
}

// Under FE_UPWARD (-ffp-contract=off -frounding-math), accumulates outward bounds [-nlo_add, hi_add]
// for [a_l, a_h] * (+/- [u_lo, u_hi]) where 0 <= u_lo <= u_hi.
static inline void acc_signed_nonneg_up(double a_l, double a_h, bool pos, double u_lo, double u_hi,
                                        double& hi_add, double& nlo_add) {
  if (pos) {
    hi_add += a_h * (a_h >= 0.0 ? u_hi : u_lo);
    double nal = -a_l;
    nlo_add += nal * (nal >= 0.0 ? u_hi : u_lo);
  } else {
    double nal = -a_l;
    hi_add += nal * (nal >= 0.0 ? u_hi : u_lo);
    nlo_add += a_h * (a_h >= 0.0 ? u_hi : u_lo);
  }
}

// Certified upper bound on sup_{(u_*, nu) in [ul, uh] x [nu_a, nu_b]} Rem_nu(s(u_*, nu), w)
// at an exact binary64 point w in R^4 via cell-wise AM-GM + K_u-subpoint MVT on F_w(u_*, nu).
// Division-free outward enclosures of 1/lam, (1/lam - 1), and (lam - 1)^2 / lam under FE_UPWARD.
// For lam in [0.5, 1.5], d = lam - 1.0 is exact by Sterbenz's Lemma, and
// 1/(1+d) = (1 + d^2)*(1 - d) + d^4/(1 + d) with 0 <= d^4/(1 + d) <= 2*d^4.
static inline void fast_amgm_coeffs_up(double lam, double neg1,
                                       double& inv_lo, double& inv_hi,
                                       double& invm1_lo, double& invm1_hi,
                                       double& al_lo, double& al_hi) {
  if (lam >= 0.75 && lam <= 1.25) {
    // Exact Sterbenz d = lam - 1 in [-0.25, 0.25], and exact identity:
    // 1/(1+d) = (1 - d)*(1 + d^2)*(1 + d^4) + d^8/(1 + d), with 0 <= d^8/(1 + d) <= (4/3)*d^8 <= 2*d^8!
    double d = lam + neg1;
    double nd = -d;
    double ad = abs_d(d);
    double d2_hi = ad * ad;
    double d2_lo = -((neg1 * ad) * ad);
    double d4_hi = d2_hi * d2_hi;
    double d4_lo = -((neg1 * d2_lo) * d2_lo);
    double one_m_d_hi = (-neg1) + nd;
    double one_m_d_lo = -(neg1 + d);
    double one_p_d2_hi = (-neg1) + d2_hi;
    double one_p_d2_lo = -(neg1 + (-d2_lo));
    double one_p_d4_hi = (-neg1) + d4_hi;
    double one_p_d4_lo = -(neg1 + (-d4_lo));
    double q_hi = (one_p_d2_hi * one_p_d4_hi) * one_m_d_hi;
    double q_lo = -((neg1 * (-((neg1 * one_p_d2_lo) * one_p_d4_lo))) * one_m_d_lo);
    double rem8_hi = 2.0 * (d4_hi * d4_hi);
    inv_hi = q_hi + rem8_hi;
    inv_lo = q_lo;
    if (nd >= 0.0) {
      invm1_hi = nd * inv_hi;
      invm1_lo = -((neg1 * nd) * inv_lo);
    } else {
      invm1_hi = nd * inv_lo;
      invm1_lo = -(d * inv_hi);
    }
    al_hi = d2_hi * inv_hi;
    al_lo = -((neg1 * d2_lo) * inv_lo);
  } else {
    inv_hi = (-neg1) / lam;
    inv_lo = -(neg1 / lam);
    invm1_hi = inv_hi + neg1;
    invm1_lo = -((-neg1) + (-inv_lo));
    double dp_hi = lam + neg1, dp_lo = -((-neg1) + (-lam));
    double ad_hi = std::max(abs_d(dp_lo), abs_d(dp_hi));
    double ad_lo = (dp_lo <= 0.0 && dp_hi >= 0.0) ? 0.0 : std::min(abs_d(dp_lo), abs_d(dp_hi));
    al_hi = (ad_hi * ad_hi) * inv_hi;
    double sq_lo = -((neg1 * ad_lo) * ad_lo);
    al_lo = -((neg1 * sq_lo) * inv_lo);
  }
}

// Zero-sqrtsd, zero-division outward AM-GM coefficients parameterized directly by mu := 1/lam in [0.5, 1.5].
// By Sterbenz's Lemma (0.5 <= mu <= 2.0), d := 1.0 - mu in [-0.5, 0.5] is exact in IEEE-754 binary64, so 1/lam = mu and
// 1/lam - 1 = -d are exact single binary64 numbers, while (lam - 1)^2 / lam = d^2 / (1 - d) satisfies
// 1/(1 - d) = (1 + d)*(1 + d^2)*(1 + d^4)*(1 + d^8) + d^{16}/(1 - d) with 0 <= d^{16}/(1 - d) <= 2*d^{16}.
static inline void fast_inv_lam_coeffs_up(double mu, double neg1,
                                          double& inv_lo, double& inv_hi,
                                          double& invm1_lo, double& invm1_hi,
                                          double& al_lo, double& al_hi) {
  inv_lo = inv_hi = mu;
  double d = (-neg1) + (-mu);
  invm1_lo = invm1_hi = -d;
  double ad = abs_d(d);
  double d2_hi = ad * ad;
  double d2_lo = -((neg1 * ad) * ad);
  double d4_hi = d2_hi * d2_hi;
  double d4_lo = -((neg1 * d2_lo) * d2_lo);
  double d8_hi = d4_hi * d4_hi;
  double d8_lo = -((neg1 * d4_lo) * d4_lo);
  double opd_hi = (-neg1) + d;
  double opd_lo = -(neg1 + (-d));
  double opd2_hi = (-neg1) + d2_hi;
  double opd2_lo = -(neg1 + (-d2_lo));
  double opd4_hi = (-neg1) + d4_hi;
  double opd4_lo = -(neg1 + (-d4_lo));
  double opd8_hi = (-neg1) + d8_hi;
  double opd8_lo = -(neg1 + (-d8_lo));
  double q_hi = ((opd_hi * opd2_hi) * opd4_hi) * opd8_hi;
  double q_lo_a = -((neg1 * opd_lo) * opd2_lo);
  double q_lo_b = -((neg1 * opd4_lo) * opd8_lo);
  double q_lo = -((neg1 * q_lo_a) * q_lo_b);
  double rem16_hi = 2.0 * (d8_hi * d8_hi);
  al_hi = d2_hi * (q_hi + rem16_hi);
  al_lo = -((neg1 * d2_lo) * q_lo);
}

static inline double fast_rsqrt_clamped_mu(double arg) noexcept {
#ifdef __SSE2__
  float af = static_cast<float>(arg);
  float yf = _mm_cvtss_f32(_mm_rsqrt_ss(_mm_set_ss(af)));
  double y = static_cast<double>(yf);
  double mu = 0.5 * y * (3.0 - arg * (y * y));
#else
  double mu = 1.0 / hw_sqrt_approx(arg);
#endif
  if (!(mu >= 0.5 && is_finite_d(mu))) return 0.5;
  if (mu > 1.5) return 1.5;
  return mu;
}

static inline void acc_nlo_scalar_exact_up(double a_nlo, double a_h, bool pos, double u,
                                           double& hi_add, double& nlo_add) noexcept {
  double ch = pos ? a_h : a_nlo;
  double cl = pos ? a_nlo : a_h;
  hi_add += ch * u;
  nlo_add += cl * u;
}

static inline void acc_nlo_scalar_iv_up(double a_nlo, double a_h, bool pos, double u_lo, double u_hi,
                                        double& hi_add, double& nlo_add) noexcept {
  double ch = pos ? a_h : a_nlo;
  double cl = pos ? a_nlo : a_h;
  hi_add += std::max(ch * u_hi, ch * u_lo);
  nlo_add += std::max(cl * u_hi, cl * u_lo);
}

static inline void acc_nlo_vec_exact_up(const double* src_nlo, const double* src_hi, bool pos, double u,
                                        double* dst_hi, double* dst_nlo, int K_u) noexcept {
  const double* ph = pos ? src_hi : src_nlo;
  const double* pl = pos ? src_nlo : src_hi;
#ifdef __SSE2__
  if (K_u == 8) {
    __m128d vu = _mm_set1_pd(u);
    for (int m = 0; m < 8; m += 2) {
      _mm_storeu_pd(&dst_hi[m], _mm_add_pd(_mm_loadu_pd(&dst_hi[m]), _mm_mul_pd(_mm_loadu_pd(&ph[m]), vu)));
      _mm_storeu_pd(&dst_nlo[m], _mm_add_pd(_mm_loadu_pd(&dst_nlo[m]), _mm_mul_pd(_mm_loadu_pd(&pl[m]), vu)));
    }
    return;
  }
#endif
  for (int m = 0; m < K_u; ++m) {
    dst_hi[m] += ph[m] * u;
    dst_nlo[m] += pl[m] * u;
  }
}

static inline void acc_nlo_vec_iv_up(const double* src_nlo, const double* src_hi, bool pos,
                                     double u_lo, double u_hi,
                                     double* dst_hi, double* dst_nlo, int K_u) noexcept {
  const double* ph = pos ? src_hi : src_nlo;
  const double* pl = pos ? src_nlo : src_hi;
#ifdef __SSE2__
  if (K_u == 8) {
    __m128d vhi = _mm_set1_pd(u_hi), vlo = _mm_set1_pd(u_lo);
    for (int m = 0; m < 8; m += 2) {
      __m128d ch = _mm_loadu_pd(&ph[m]), cl = _mm_loadu_pd(&pl[m]);
      _mm_storeu_pd(&dst_hi[m], _mm_add_pd(_mm_loadu_pd(&dst_hi[m]), _mm_max_pd(_mm_mul_pd(ch, vhi), _mm_mul_pd(ch, vlo))));
      _mm_storeu_pd(&dst_nlo[m], _mm_add_pd(_mm_loadu_pd(&dst_nlo[m]), _mm_max_pd(_mm_mul_pd(cl, vhi), _mm_mul_pd(cl, vlo))));
    }
    return;
  }
#endif
  for (int m = 0; m < K_u; ++m) {
    dst_hi[m] += std::max(ph[m] * u_hi, ph[m] * u_lo);
    dst_nlo[m] += std::max(pl[m] * u_hi, pl[m] * u_lo);
  }
}

// Outward upper bound on [a_l, a_h] * [b_l, b_h] and -([a_l, a_h] * [b_l, b_h]) under FE_UPWARD
// where b = [-b_nlo, b_hi] (general signs, zero asm-volatile barriers!).
static inline void mul_iv_up(double a_l, double a_h, double b_nlo, double b_hi,
                             double& hi_add, double& nlo_add) {
  // prod in [a_l, a_h] * [-b_nlo, b_hi]:
  // max(prod): check a_h * (a_h>=0 ? b_hi : -b_nlo) and (-a_l) * ((-a_l)>=0 ? b_nlo : -b_hi)
  double p1 = a_h * (a_h >= 0.0 ? b_hi : (-b_nlo));
  double nal = -a_l;
  double p2 = nal * (nal >= 0.0 ? b_nlo : (-b_hi));
  hi_add += (p1 > p2 ? p1 : p2);
  // max(-prod) = max([-a_h, -a_l] * [-b_nlo, b_hi]): swap (a_l, a_h) -> (-a_h, -a_l)
  double q1 = nal * (nal >= 0.0 ? b_hi : (-b_nlo));
  double q2 = a_h * (a_h >= 0.0 ? b_nlo : (-b_hi));
  nlo_add += (q1 > q2 ? q1 : q2);
}

static double eval_point_amgm_ub(const AmgmGrid& g, const double w[4]) {
  require_fe_upward();
  if (w[0] == 0.0 && w[1] == 0.0 && w[2] == 0.0 && w[3] == 0.0) return 0.0;

  // One runtime volatile load prevents any cross-rounding constant folding across the entire call:
  volatile double v_neg1 = -1.0;
  const double neg1 = v_neg1;

  double ww[4] = {w[0], w[1], w[2], w[3]};
  double aw[4] = {abs_d(ww[0]), abs_d(ww[1]), abs_d(ww[2]), abs_d(ww[3])};
  bool w_pos[4] = {ww[0] >= 0.0, ww[1] >= 0.0, ww[2] >= 0.0, ww[3] >= 0.0};
  bool real_only = (ww[2] == 0.0 && ww[3] == 0.0);

  double aq_lo[10], aq_hi[10];
  bool q_pos[10];
  int k = 0;
  for (int i = 0; i < 4; ++i) {
    for (int j = i; j < 4; ++j) {
      if (i == j) {
        aq_lo[k] = mul_dn(aw[i], aw[i]);
        aq_hi[k] = mul_up(aw[i], aw[i]);
        q_pos[k] = true;
      } else {
        aq_lo[k] = mul_dn(mul_dn(2.0, aw[i]), aw[j]);
        aq_hi[k] = mul_up(mul_up(2.0, aw[i]), aw[j]);
        q_pos[k] = (w_pos[i] == w_pos[j]);
      }
      ++k;
    }
  }
  double norm2_hi = add_up(add_up(aq_hi[0], aq_hi[4]), add_up(aq_hi[7], aq_hi[9]));

  static constexpr int even_k[6] = {0, 1, 4, 7, 8, 9};
  static constexpr int even_re_k[3] = {0, 1, 4};
  static constexpr int odd_all_k[4] = {2, 3, 5, 6};

  const int K_u = g.K_u;
  const int m_cen = K_u / 2;
  double U0_hi[8] = {};
  double dU_du_hi = 0.0, dU_du_nlo = 0.0;
  double dU_dn_hi = 0.0, dU_dn_nlo = 0.0;

  const size_t ncells = g.cells.size();
  const AmgmCell* cells = g.cells.data();

  if (real_only) {
    for (size_t ci = 0; ci < ncells; ++ci) {
      const AmgmCell& cell = cells[ci];
      double bc_hi = 0.0, bc_nlo = 0.0;
      for (int i = 0; i < 2; ++i) {
        acc_signed_nonneg_up(-cell.b0_nlo[i][m_cen], cell.b0_hi[i][m_cen], w_pos[i], aw[i], aw[i], bc_hi, bc_nlo);
      }
      double Cc_hi = 0.0, Cc_nlo = 0.0;
      for (int idx : even_re_k) {
        acc_signed_nonneg_up(-cell.M0_nlo[idx][m_cen], cell.M0_hi[idx][m_cen], q_pos[idx], aq_lo[idx], aq_hi[idx], Cc_hi, Cc_nlo);
      }
      double A_est = std::max(1e-30, cell.A0_hi[m_cen]);
      double num = std::max(0.0, cell.A0_hi[m_cen] + 2.0 * bc_hi + Cc_hi);
      double lam = std::max(0.05, hw_sqrt_approx(num / A_est));
      if (!(lam >= 0.05 && is_finite_d(lam))) lam = 1.0;

      // Exact outward enclosures of 1/lam and 2*(lam - 1)^2 / lam under FE_UPWARD using neg1 = -1.0:
      double inv_l_hi = (-neg1) / lam;
      double inv_l_lo = -(neg1 / lam);
      double d_hi = lam + neg1;            // >= lam - 1
      double d_lo = -((neg1 * lam) + (-neg1));  // <= lam - 1
      double ad_hi = std::max(abs_d(d_lo), abs_d(d_hi));
      double ad_lo = (d_lo <= 0.0 && d_hi >= 0.0) ? 0.0 : std::min(abs_d(d_lo), abs_d(d_hi));
      double al_hi = (2.0 * (ad_hi * ad_hi)) * inv_l_hi;
      double al_lo = -((neg1 * (2.0 * (-((neg1 * ad_lo) * ad_lo)))) * inv_l_lo);
      if (al_lo < 0.0) al_lo = 0.0;

      double bet_ev_hi = 4.0 * (inv_l_hi + neg1);
      double bet_ev_lo = -((neg1 * 4.0) * (inv_l_lo + neg1));  // wait: use mul_dn? No: 4.0 is exact power of 2!
      // Multiplication by 2.0 and 4.0 is 100% EXACT in IEEE-754 (only exponent changes)!
      // For subtraction inv_l_lo - 1.0 rounded DOWN: -((1.0 - inv_l_lo) rounded UP) = -((-neg1) + (-inv_l_lo))!
      bet_ev_lo = -4.0 * ((-neg1) + (-inv_l_lo));
      double gam_ev_hi = 2.0 * inv_l_hi;
      double gam_ev_lo = 2.0 * inv_l_lo;
      double gam_rem_hi = gam_ev_hi + 2.0 * neg1;
      double gam_rem_lo = -(2.0 * (-neg1) + (-gam_ev_lo));

      for (int m = 0; m < K_u; ++m) {
        double bm_hi = bc_hi, bm_nlo = bc_nlo;
        double Cm_hi = Cc_hi, Cm_nlo = Cc_nlo;
        if (m != m_cen) {
          bm_hi = 0.0; bm_nlo = 0.0;
          for (int i = 0; i < 2; ++i) acc_signed_nonneg_up(-cell.b0_nlo[i][m], cell.b0_hi[i][m], w_pos[i], aw[i], aw[i], bm_hi, bm_nlo);
          Cm_hi = 0.0; Cm_nlo = 0.0;
          for (int idx : even_re_k) acc_signed_nonneg_up(-cell.M0_nlo[idx][m], cell.M0_hi[idx][m], q_pos[idx], aq_lo[idx], aq_hi[idx], Cm_hi, Cm_nlo);
        }
        double bx1 = bet_ev_hi * (bet_ev_hi >= 0.0 ? bm_hi : (-bm_nlo));
        double bx2 = bet_ev_lo * (bet_ev_lo >= 0.0 ? bm_hi : (-bm_nlo));
        double g1 = gam_ev_hi * (gam_ev_hi >= 0.0 ? Cm_hi : (-Cm_nlo));
        double g2 = gam_ev_lo * (gam_ev_lo >= 0.0 ? Cm_hi : (-Cm_nlo));
        U0_hi[m] += al_hi * cell.A0_hi[m] + (bx1 > bx2 ? bx1 : bx2) + (g1 > g2 ? g1 : g2);
      }

      if (g.du > 0.0) {
        double bu_hi = 0.0, bu_nlo = 0.0, Cu_hi = 0.0, Cu_nlo = 0.0;
        for (int i = 0; i < 2; ++i) acc_signed_nonneg_up(-cell.bu_nlo[i], cell.bu_hi[i], w_pos[i], aw[i], aw[i], bu_hi, bu_nlo);
        for (int idx : even_re_k) acc_signed_nonneg_up(-cell.Mu_nlo[idx], cell.Mu_hi[idx], q_pos[idx], aq_lo[idx], aq_hi[idx], Cu_hi, Cu_nlo);
        acc_signed_nonneg_up(cell.Au_lo, cell.Au_hi, true, al_lo, al_hi, dU_du_hi, dU_du_nlo);
        mul_iv_up(bet_ev_lo, bet_ev_hi, bu_nlo, bu_hi, dU_du_hi, dU_du_nlo);
        mul_iv_up(gam_rem_lo, gam_rem_hi, Cu_nlo, Cu_hi, dU_du_hi, dU_du_nlo);
      }
      if (g.has_nu) {
        double bn_hi = 0.0, bn_nlo = 0.0, Cn_hi = 0.0, Cn_nlo = 0.0;
        for (int i = 0; i < 2; ++i) acc_signed_nonneg_up(-cell.bn_nlo[i], cell.bn_hi[i], w_pos[i], aw[i], aw[i], bn_hi, bn_nlo);
        for (int idx : even_re_k) acc_signed_nonneg_up(-cell.Mn_nlo[idx], cell.Mn_hi[idx], q_pos[idx], aq_lo[idx], aq_hi[idx], Cn_hi, Cn_nlo);
        acc_signed_nonneg_up(cell.An_lo, cell.An_hi, true, al_lo, al_hi, dU_dn_hi, dU_dn_nlo);
        mul_iv_up(bet_ev_lo, bet_ev_hi, bn_nlo, bn_hi, dU_dn_hi, dU_dn_nlo);
        mul_iv_up(gam_rem_lo, gam_rem_hi, Cn_nlo, Cn_hi, dU_dn_hi, dU_dn_nlo);
      }
    }
  } else {
    for (size_t ci = 0; ci < ncells; ++ci) {
      const AmgmCell& cell = cells[ci];
      double ebc_hi = 0.0, ebc_nlo = 0.0, obc_hi = 0.0, obc_nlo = 0.0;
      for (int i = 0; i < 2; ++i) acc_signed_nonneg_up(-cell.b0_nlo[i][m_cen], cell.b0_hi[i][m_cen], w_pos[i], aw[i], aw[i], ebc_hi, ebc_nlo);
      for (int i = 2; i < 4; ++i) acc_signed_nonneg_up(-cell.b0_nlo[i][m_cen], cell.b0_hi[i][m_cen], w_pos[i], aw[i], aw[i], obc_hi, obc_nlo);

      double eCc_hi = 0.0, eCc_nlo = 0.0, oCc_hi = 0.0, oCc_nlo = 0.0;
      for (int idx : even_k) acc_signed_nonneg_up(-cell.M0_nlo[idx][m_cen], cell.M0_hi[idx][m_cen], q_pos[idx], aq_lo[idx], aq_hi[idx], eCc_hi, eCc_nlo);
      for (int idx : odd_all_k) acc_signed_nonneg_up(-cell.M0_nlo[idx][m_cen], cell.M0_hi[idx][m_cen], q_pos[idx], aq_lo[idx], aq_hi[idx], oCc_hi, oCc_nlo);

      double A_est = std::max(1e-30, cell.A0_hi[m_cen]);
      double num_p = std::max(0.0, cell.A0_hi[m_cen] + 2.0 * (ebc_hi + obc_hi) + (eCc_hi + oCc_hi));
      double num_m = std::max(0.0, cell.A0_hi[m_cen] + 2.0 * (ebc_hi + obc_nlo) + (eCc_hi + oCc_nlo));
      double lam_p = std::max(0.05, hw_sqrt_approx(num_p / A_est));
      double lam_m = std::max(0.05, hw_sqrt_approx(num_m / A_est));
      if (!(lam_p >= 0.05 && is_finite_d(lam_p))) lam_p = 1.0;
      if (!(lam_m >= 0.05 && is_finite_d(lam_m))) lam_m = 1.0;

      double inv_lp_hi = (-neg1) / lam_p;
      double inv_lp_lo = -(neg1 / lam_p);
      double inv_lm_hi = (-neg1) / lam_m;
      double inv_lm_lo = -(neg1 / lam_m);

      double dp_hi = lam_p + neg1, dp_lo = -((-neg1) + (-lam_p));
      double dm_hi = lam_m + neg1, dm_lo = -((-neg1) + (-lam_m));
      double adp_hi = std::max(abs_d(dp_lo), abs_d(dp_hi));
      double adp_lo = (dp_lo <= 0.0 && dp_hi >= 0.0) ? 0.0 : std::min(abs_d(dp_lo), abs_d(dp_hi));
      double adm_hi = std::max(abs_d(dm_lo), abs_d(dm_hi));
      double adm_lo = (dm_lo <= 0.0 && dm_hi >= 0.0) ? 0.0 : std::min(abs_d(dm_lo), abs_d(dm_hi));
      double al_hi = (adp_hi * adp_hi) * inv_lp_hi + (adm_hi * adm_hi) * inv_lm_hi;
      double sqp_lo = -((neg1 * adp_lo) * adp_lo), sqm_lo = -((neg1 * adm_lo) * adm_lo);
      double al_lo = -(((neg1 * sqp_lo) * inv_lp_lo) + ((neg1 * sqm_lo) * inv_lm_lo));
      if (al_lo < 0.0) al_lo = 0.0;

      double bp_hi = 2.0 * (inv_lp_hi + neg1), bp_lo = -2.0 * ((-neg1) + (-inv_lp_lo));
      double bm_hi = 2.0 * (inv_lm_hi + neg1), bm_lo = -2.0 * ((-neg1) + (-inv_lm_lo));
      double bet_ev_hi = bp_hi + bm_hi, bet_ev_lo = -((-bp_lo) + (-bm_lo));
      double bet_od_hi = bp_hi + (-bm_lo), bet_od_lo = -((-bp_lo) + bm_hi);
      double gam_ev_hi = inv_lp_hi + inv_lm_hi, gam_ev_lo = -((-inv_lp_lo) + (-inv_lm_lo));
      double gam_od_hi = inv_lp_hi + (-inv_lm_lo), gam_od_lo = -((-inv_lp_lo) + inv_lm_hi);
      double gam_rem_hi = gam_ev_hi + 2.0 * neg1, gam_rem_lo = -(2.0 * (-neg1) + (-gam_ev_lo));

      for (int m = 0; m < K_u; ++m) {
        double ebm_hi = ebc_hi, ebm_nlo = ebc_nlo, obm_hi = obc_hi, obm_nlo = obc_nlo;
        double eCm_hi = eCc_hi, eCm_nlo = eCc_nlo, oCm_hi = oCc_hi, oCm_nlo = oCc_nlo;
        if (m != m_cen) {
          ebm_hi = ebm_nlo = obm_hi = obm_nlo = 0.0;
          eCm_hi = eCm_nlo = oCm_hi = oCm_nlo = 0.0;
          for (int i = 0; i < 2; ++i) acc_signed_nonneg_up(-cell.b0_nlo[i][m], cell.b0_hi[i][m], w_pos[i], aw[i], aw[i], ebm_hi, ebm_nlo);
          for (int i = 2; i < 4; ++i) acc_signed_nonneg_up(-cell.b0_nlo[i][m], cell.b0_hi[i][m], w_pos[i], aw[i], aw[i], obm_hi, obm_nlo);
          for (int idx : even_k) acc_signed_nonneg_up(-cell.M0_nlo[idx][m], cell.M0_hi[idx][m], q_pos[idx], aq_lo[idx], aq_hi[idx], eCm_hi, eCm_nlo);
          for (int idx : odd_all_k) acc_signed_nonneg_up(-cell.M0_nlo[idx][m], cell.M0_hi[idx][m], q_pos[idx], aq_lo[idx], aq_hi[idx], oCm_hi, oCm_nlo);
        }
        double be1 = bet_ev_hi * (bet_ev_hi >= 0.0 ? ebm_hi : (-ebm_nlo));
        double be2 = bet_ev_lo * (bet_ev_lo >= 0.0 ? ebm_hi : (-ebm_nlo));
        double bo1 = bet_od_hi * (bet_od_hi >= 0.0 ? obm_hi : (-obm_nlo));
        double bo2 = bet_od_lo * (bet_od_lo >= 0.0 ? obm_hi : (-obm_nlo));
        double ge1 = gam_ev_hi * (gam_ev_hi >= 0.0 ? eCm_hi : (-eCm_nlo));
        double ge2 = gam_ev_lo * (gam_ev_lo >= 0.0 ? eCm_hi : (-eCm_nlo));
        double go1 = gam_od_hi * (gam_od_hi >= 0.0 ? oCm_hi : (-oCm_nlo));
        double go2 = gam_od_lo * (gam_od_lo >= 0.0 ? oCm_hi : (-oCm_nlo));
        U0_hi[m] += al_hi * cell.A0_hi[m] + (be1 > be2 ? be1 : be2) + (bo1 > bo2 ? bo1 : bo2)
                  + (ge1 > ge2 ? ge1 : ge2) + (go1 > go2 ? go1 : go2);
      }

      if (g.du > 0.0) {
        double ebu_hi = 0.0, ebu_nlo = 0.0, obu_hi = 0.0, obu_nlo = 0.0;
        double eCu_hi = 0.0, eCu_nlo = 0.0, oCu_hi = 0.0, oCu_nlo = 0.0;
        for (int i = 0; i < 2; ++i) acc_signed_nonneg_up(-cell.bu_nlo[i], cell.bu_hi[i], w_pos[i], aw[i], aw[i], ebu_hi, ebu_nlo);
        for (int i = 2; i < 4; ++i) acc_signed_nonneg_up(-cell.bu_nlo[i], cell.bu_hi[i], w_pos[i], aw[i], aw[i], obu_hi, obu_nlo);
        for (int idx : even_k) acc_signed_nonneg_up(-cell.Mu_nlo[idx], cell.Mu_hi[idx], q_pos[idx], aq_lo[idx], aq_hi[idx], eCu_hi, eCu_nlo);
        for (int idx : odd_all_k) acc_signed_nonneg_up(-cell.Mu_nlo[idx], cell.Mu_hi[idx], q_pos[idx], aq_lo[idx], aq_hi[idx], oCu_hi, oCu_nlo);
        acc_signed_nonneg_up(cell.Au_lo, cell.Au_hi, true, al_lo, al_hi, dU_du_hi, dU_du_nlo);
        mul_iv_up(bet_ev_lo, bet_ev_hi, ebu_nlo, ebu_hi, dU_du_hi, dU_du_nlo);
        mul_iv_up(bet_od_lo, bet_od_hi, obu_nlo, obu_hi, dU_du_hi, dU_du_nlo);
        mul_iv_up(gam_rem_lo, gam_rem_hi, eCu_nlo, eCu_hi, dU_du_hi, dU_du_nlo);
        mul_iv_up(gam_od_lo, gam_od_hi, oCu_nlo, oCu_hi, dU_du_hi, dU_du_nlo);
      }
      if (g.has_nu) {
        double ebn_hi = 0.0, ebn_nlo = 0.0, obn_hi = 0.0, obn_nlo = 0.0;
        double eCn_hi = 0.0, eCn_nlo = 0.0, oCn_hi = 0.0, oCn_nlo = 0.0;
        for (int i = 0; i < 2; ++i) acc_signed_nonneg_up(-cell.bn_nlo[i], cell.bn_hi[i], w_pos[i], aw[i], aw[i], ebn_hi, ebn_nlo);
        for (int i = 2; i < 4; ++i) acc_signed_nonneg_up(-cell.bn_nlo[i], cell.bn_hi[i], w_pos[i], aw[i], aw[i], obn_hi, obn_nlo);
        for (int idx : even_k) acc_signed_nonneg_up(-cell.Mn_nlo[idx], cell.Mn_hi[idx], q_pos[idx], aq_lo[idx], aq_hi[idx], eCn_hi, eCn_nlo);
        for (int idx : odd_all_k) acc_signed_nonneg_up(-cell.Mn_nlo[idx], cell.Mn_hi[idx], q_pos[idx], aq_lo[idx], aq_hi[idx], oCn_hi, oCn_nlo);
        acc_signed_nonneg_up(cell.An_lo, cell.An_hi, true, al_lo, al_hi, dU_dn_hi, dU_dn_nlo);
        mul_iv_up(bet_ev_lo, bet_ev_hi, ebn_nlo, ebn_hi, dU_dn_hi, dU_dn_nlo);
        mul_iv_up(bet_od_lo, bet_od_hi, obn_nlo, obn_hi, dU_dn_hi, dU_dn_nlo);
        mul_iv_up(gam_rem_lo, gam_rem_hi, eCn_nlo, eCn_hi, dU_dn_hi, dU_dn_nlo);
        mul_iv_up(gam_od_lo, gam_od_hi, oCn_nlo, oCn_hi, dU_dn_hi, dU_dn_nlo);
      }
    }
  }
  double max_U0 = U0_hi[0];
  for (int m = 1; m < K_u; ++m) max_U0 = std::max(max_U0, U0_hi[m]);
  double total_hi = add_up(max_U0, mul_up(g.tail_coeff, norm2_hi));
  if (g.du > 0.0) {
    double gu_hi = 0.0, gu_nlo = 0.0;
    if (real_only) {
      for (int idx : even_re_k) acc_signed_nonneg_up(g.Gu_lo[idx], g.Gu_hi[idx], q_pos[idx], aq_lo[idx], aq_hi[idx], gu_hi, gu_nlo);
    } else {
      for (int idx : even_k) acc_signed_nonneg_up(g.Gu_lo[idx], g.Gu_hi[idx], q_pos[idx], aq_lo[idx], aq_hi[idx], gu_hi, gu_nlo);
    }
    dU_du_hi = add_up(dU_du_hi, mul_up(2.0, gu_hi));
    dU_du_nlo = add_up(dU_du_nlo, mul_up(2.0, gu_nlo));
    double mag_du = std::max(abs_d(dU_du_hi), abs_d(dU_du_nlo));
    total_hi = add_up(total_hi, mul_up(g.du, mag_du));
  }
  if (g.has_nu) {
    double gn_hi = 0.0, gn_nlo = 0.0;
    if (real_only) {
      for (int idx : even_re_k) acc_signed_nonneg_up(g.Gn_lo[idx], g.Gn_hi[idx], q_pos[idx], aq_lo[idx], aq_hi[idx], gn_hi, gn_nlo);
    } else {
      for (int idx : even_k) acc_signed_nonneg_up(g.Gn_lo[idx], g.Gn_hi[idx], q_pos[idx], aq_lo[idx], aq_hi[idx], gn_hi, gn_nlo);
    }
    dU_dn_hi = add_up(dU_dn_hi, mul_up(2.0, gn_hi));
    dU_dn_nlo = add_up(dU_dn_nlo, mul_up(2.0, gn_nlo));
    double mag_dn = std::max(abs_d(dU_dn_hi), abs_d(dU_dn_nlo));
    total_hi = add_up(total_hi, mul_up(g.dnu, mag_dn));
  }
  return std::max(0.0, total_hi);
}

static inline double eval_Q_lo_point(const RowSpec& row, I alpha_iv, double mu_hi, const double w[4]) {
  I w0(w[0]), w1(w[1]), w2(w[2]), w3(w[3]);
  I Q_iv = alpha_iv * ((row.C00 - I(mu_hi)) * (sq(w0) + sq(w2))
                     + I(2.0) * row.C01 * (w0 * w1 + w2 * w3)
                     + (row.C11 - I(mu_hi)) * (sq(w1) + sq(w3)));
  return Q_iv.l;
}

static inline double eval_box_diag_pen(const RowSpec& row, I alpha_iv, double mu_hi,
                                       const double lo[4], const double hi[4]) {
  double D00_hi = std::max(0.0, (alpha_iv * (row.C00 - I(mu_hi))).h);
  double D11_hi = std::max(0.0, (alpha_iv * (row.C11 - I(mu_hi))).h);
  double h2[4];
  for (int j = 0; j < 4; ++j) {
    double hj = mul_up(0.5, sub_up(hi[j], lo[j]));
    h2[j] = mul_up(hj, hj);
  }
  return add_up(mul_up(D00_hi, add_up(h2[0], h2[2])),
                mul_up(D11_hi, add_up(h2[1], h2[3])));
}

struct BoxTargetBound {
  double smin = 0.0, smax = 0.0;
  double mu1 = 0.0, c1_shift = 0.0, dp1 = 0.0;
  double mu2 = 0.0, dp2 = 0.0;
  bool two_branch = false;

  inline double q2_pt(const RowSpec& row, I alpha_iv, const double w[4]) const {
    return eval_Q_lo_point(row, alpha_iv, mu2, w);
  }
  inline double q1_pt(const RowSpec& row, I alpha_iv, const double w[4]) const {
    return two_branch ? sub_dn(eval_Q_lo_point(row, alpha_iv, mu1, w), c1_shift)
                      : eval_Q_lo_point(row, alpha_iv, mu2, w);
  }
  inline double dp_max() const { return two_branch ? std::max(dp1, dp2) : dp2; }
  inline double mu_min() const { return two_branch ? std::min(mu1, mu2) : mu2; }
};

static inline BoxTargetBound make_box_target_bound(const RowSpec& row, I alpha_iv, I b_eff_iv,
                                                   const double lo[4], const double hi[4]) {
  BoxTargetBound tb;
  for (int j = 0; j < 4; ++j) {
    double lo_a = (lo[j] > 0.0) ? lo[j] : ((hi[j] < 0.0) ? -hi[j] : 0.0);
    double hi_a = std::max(abs_d(lo[j]), abs_d(hi[j]));
    tb.smin = add_dn(tb.smin, mul_dn(lo_a, lo_a));
    tb.smax = add_up(tb.smax, mul_up(hi_a, hi_a));
  }
  double rmin = sqrt_dn_strict(tb.smin);
  double rmax = sqrt_up_strict(tb.smax);
  tb.mu2 = row.mug_t.h;
  tb.dp2 = eval_box_diag_pen(row, alpha_iv, tb.mu2, lo, hi);
  double mu_lin_rmin = (row.mu0_t - b_eff_iv * I(rmin)).h;
  if (b_eff_iv.h > 0.0 && mu_lin_rmin > row.mug_t.h) {
    tb.two_branch = true;
    double r0 = (rmin > 0.0 && rmax > 0.0) ? ((2.0 * rmin * rmax) / (rmin + rmax)) : 0.0;
    if (!(r0 >= 0.0 && is_finite_d(r0))) r0 = 0.0;
    I r0_iv(r0);
    tb.mu1 = (row.mu0_t - I(1.5) * b_eff_iv * r0_iv).h;
    tb.c1_shift = (I(0.5) * alpha_iv * b_eff_iv * r0_iv * sq(r0_iv)).h;
    tb.dp1 = eval_box_diag_pen(row, alpha_iv, tb.mu1, lo, hi);
  } else {
    tb.two_branch = false;
    tb.mu1 = tb.mu2;
    tb.c1_shift = 0.0;
    tb.dp1 = tb.dp2;
  }
  return tb;
}

static inline double eval_Q_lo_exact_norm(const RowSpec& row, I alpha_iv, I b_eff_iv, const double w[4]) {
  double n2 = 0.0;
  for (int j = 0; j < 4; ++j) n2 = add_dn(n2, mul_dn(w[j], w[j]));
  double mu_w = std::max((row.mu0_t - b_eff_iv * I(sqrt_dn_strict(n2))).h, row.mug_t.h);
  return eval_Q_lo_point(row, alpha_iv, mu_w, w);
}

// Rigorous interval-certified point counterexample test:
// Computes an outward LOWER bound on Rem_nu(s, c) by summing Jet2 midpoint lower bounds over
// sub-boxes of [0.02, 7.0] x [0, pi] where |Y + d|_lo > 1e-4 (dropping all other regions since
// the integrand 2(|Y + d| - |Y| - Re(d conj(ph Y))) >= 0 everywhere on C!).
// Returns true iff m(s, c) < max(mu0_t - b_t * |c|, mug_t) * |c|^2 is RIGOROUSLY PROVED!
static bool check_certified_counterexample(const RowSpec& row, double u_pt, I nu_pt, const double v[4],
                                           double& margin_ratio_hi_out, double& target_ratio_lo_out) {
  require_fe_upward();
  I v0(v[0]), v1(v[1]), v2(v[2]), v3(v[3]);
  I S = sq(v0) + sq(v1) + sq(v2) + sq(v3);
  if (S.l <= 0.0) return false;
  I norm_v = sqrt_iv(S);

  I c0, c1, c2;
  nu_coeffs_iv(row, nu_pt, c0, c1, c2);
  I u_st(u_pt);
  I u2 = sq(u_st);
  I s = (u_st * (c0 + c1 * u2 + c2 * sq(u2))) / (row.a0 + row.a2 * u2);
  I inv_pi = I(1.0) / PI_IV;
  I inv_24 = rat_i64(1, 24);

  const int nr = 64, nt = 48;
  I rem_lo_acc(0.0);

  auto eval_rem_jet2 = [&](const Jet2& r, const Jet2& th, double sgn_im, bool& ok_out) -> Jet2 {
    Jet2 ct = cos_j2(th), st = sin_j2(th);
    Jet2 zx = r * ct - u_st, zy = r * st;
    Jet2 T = sq_j2(zx) + sq_j2(zy);
    Jet2 gT = (c1 * T + c0) + c2 * sq_j2(T);
    Jet2 ulin = r - (I(2.0) * u_st) * ct;
    Jet2 c2t = sq_j2(ct) - sq_j2(st);
    Jet2 Yhr = ct * gT - u_st * (ulin * (c2 * (T + u2) + c1))
               + s * (row.aA * ulin + row.aB * (r * c2t - (I(2.0) * u_st) * ct));
    Jet2 Yhi = st * (gT + (I(2.0) * s * row.aB) * zx);
    Jet2 QY = sq_j2(Yhr) + sq_j2(Yhi);
    if (QY.v.l <= 1e-10) { ok_out = false; return Jet2(I(0.0)); }
    Jet2 absYh = sqrt_j2(QY);
    Jet2 invYh = inv_j2(absYh);
    Jet2 ca = Yhr * invYh, sa = Yhi * invYh;
    Jet2 Yr = r * Yhr, Yi = r * Yhi, absY = r * absYh;

    Jet2 tA = T + (row.sA - I(1.0));
    Jet2 z2r = row.inv_sqrt2 * (sq_j2(zx) - sq_j2(zy));
    Jet2 z2i = (I(2.0) * row.inv_sqrt2) * (zx * zy);
    I ai(sgn_im * v[2]), bi(sgn_im * v[3]);
    Jet2 dr_p = v0 * tA + v1 * (z2r + row.sB) + bi * z2i;
    Jet2 di_p = v1 * z2i + ai * tA + bi * ((-z2r) + row.sB);

    Jet2 Ydr = Yr + dr_p, Ydi = Yi + di_p;
    Jet2 QYd = sq_j2(Ydr) + sq_j2(Ydi);
    if (QYd.v.l <= 1e-8) { ok_out = false; return Jet2(I(0.0)); }
    Jet2 absYd = sqrt_j2(QYd);
    Jet2 alpha = ca * dr_p + sa * di_p;
    ok_out = true;
    // Measure on [0, pi]: (1/pi) r e^{-T} dr dth * 2 * (|Y+d| - |Y| - alpha)
    return (I(2.0) * inv_pi) * (r * expneg_j2(T) * (absYd - absY - alpha));
  };

  for (int ir = 0; ir < nr; ++ir) {
    double a_d = 0.02 + (6.98 * ir) / nr;
    double b_d = 0.02 + (6.98 * (ir + 1)) / nr;
    I ar(a_d), br(b_d), r_box(a_d, b_d), dr = br - ar, dr2 = sq(dr), r_mid = I(0.5) * (ar + br);
    for (int it = 0; it < nt; ++it) {
      I at = PI_IV * rat_i64(it, nt), bt = PI_IV * rat_i64(it + 1, nt);
      I t_box(std::max(0.0, at.l), std::min(PI_IV.h, bt.h));
      I dt = bt - at, dt2 = sq(dt), t_mid = I(0.5) * (at + bt);
      I area = dr * dt;
      for (double sgn_im : {+1.0, -1.0}) {
        bool ok0 = false, okr = false, okt = false;
        auto jm = eval_rem_jet2(Jet2(r_mid), Jet2(t_mid), sgn_im, ok0);
        if (!ok0) continue;
        auto jr = eval_rem_jet2(Jet2(r_box, I(1.0), I(0.0)), Jet2(t_box, I(0.0), I(0.0)), sgn_im, okr);
        if (!okr) continue;
        auto jt = eval_rem_jet2(Jet2(r_mid, I(0.0), I(0.0)), Jet2(t_box, I(1.0), I(0.0)), sgn_im, okt);
        if (!okt) continue;
        I cell_val = area * (jm.v + inv_24 * (dr2 * jr.d2 + dt2 * jt.d2));
        if (cell_val.l > 0.0) rem_lo_acc = rem_lo_acc + I(cell_val.l, cell_val.l);
      }
    }
  }

  I cost_v = row.C00 * (sq(v0) + sq(v2)) + I(2.0) * row.C01 * (v0 * v1 + v2 * v3) + row.C11 * (sq(v1) + sq(v3));
  double m_hi = sub_up(cost_v.h, rem_lo_acc.l);
  double target_coef_lo = std::max((row.mu0_t - row.b_t * norm_v).l, row.mug_t.l);
  double target_lo = mul_dn(target_coef_lo, S.l);
  margin_ratio_hi_out = div_up(m_hi, S.l);
  target_ratio_lo_out = target_coef_lo;
  return (m_hi < target_lo);
}

// ============================================================================
// 8. Part D (3D Ray-Convexity Shells) & Part E (4D Adaptive AM-GM Bulk Cover)
// ============================================================================
struct RaySlabOut {
  double ul, uh;
  int64_t eta_num, eta_den;
  int64_t rho_num, rho_den;
  std::vector<double> radii;
  int total_boxes = 0;
  int open_boxes = 0;
  double worst_margin = -1.0;
};

struct BulkSlabOut {
  double ul, uh;
  double s_bulk;
  int closed_ext = 0;
  int closed_ori = 0;
  int closed_amgm[3] = {0, 0, 0};
  int total_boxes = 0;
  int open_boxes = 0;
  double worst_margin = -1.0;
};

struct NuSubCert {
  std::string nu_a_hex, nu_b_hex;
  double mu0_lo = 0.0, mu0_hi = 0.0;
  std::vector<PotSlabOut> pot_slabs;
  std::vector<OriginSlabOut> ori_slabs;
  std::vector<RaySlabOut> ray_slabs;
  std::vector<BulkSlabOut> bulk_slabs;
};

static inline I pick_admissible_nu_witness_iv(const RowSpec& row, I nu_a, I nu_b) {
  if (nu_a.l <= row.nu_lo.l && row.nu_lo.h <= nu_b.h) return row.nu_lo;
  if (nu_a.l <= row.nu_hi.l && row.nu_hi.h <= nu_b.h) return row.nu_hi;
  double lo_in = std::max(nu_a.l, row.nu_lo.h);
  double hi_in = std::min(nu_b.h, row.nu_hi.l);
  check_true(lo_in <= hi_in, "Subinterval [nu_a, nu_b] contains no provably admissible nu in [nu_lo, nu_hi]");
  double mid = std::min(hi_in, std::max(lo_in, 0.5 * (lo_in + hi_in)));
  return I(mid, mid);
}

static bool probe_false_target_fast(const RowSpec& row, I nu_pt, int num_threads, std::string& reason_out) {
  // 1. Instant second-order point probes at u_* in {0.0, 0.96, 1.08} using full admissible nu_pt interval:
  for (double u0 : {0.0, 0.96, 1.08}) {
    OriginSlabOut sl = eval_origin_slab(row, u0, u0, I(nu_pt.l, nu_pt.l), I(nu_pt.h, nu_pt.h));
    if (sl.mu0_hi < row.mu0_t.l) {
      std::ostringstream oss;
      oss << "REJECTED_SECOND_ORDER on row " << row.id << " at u*=" << u0
          << ": certified mu_0 <= " << sl.mu0_hi << " < target " << row.mu0_t.l;
      reason_out = oss.str();
      return true;
    }
  }

  // 2. Parallel finite-amplitude counterexample probes:
  const double u_probes[] = {0.90, 1.08, 1.25, 0.0};
  const double tau_probes[] = {0.50, 0.40, 0.28, 0.12};
  const double dirs[][4] = {
    {0.74, 0.67, 0.0, 0.0},
    {0.936, 0.351, 0.0, 0.0},
    {0.0, 0.0, 0.74, 0.67}
  };
  struct ProbePt { double u, tau; int di; };
  std::vector<ProbePt> pts;
  for (double u_p : u_probes) {
    for (double tau : tau_probes) {
      for (int di = 0; di < 3; ++di) pts.push_back({u_p, tau, di});
    }
  }
  std::atomic<size_t> nxt{0};
  std::atomic<bool> found{false};
  std::mutex mtx;
  int nw = std::max(1, std::min(num_threads, static_cast<int>(pts.size())));
  std::vector<std::thread> ths;
  for (int t = 0; t < nw; ++t) {
    ths.emplace_back([&]() {
      set_fe_upward();
      while (!found.load(std::memory_order_relaxed)) {
        size_t idx = nxt.fetch_add(1);
        if (idx >= pts.size()) break;
        const auto& p = pts[idx];
        const auto& d = dirs[p.di];
        double nrm = sqrt_up_strict(d[0]*d[0] + d[1]*d[1] + d[2]*d[2] + d[3]*d[3]);
        double v[4] = {p.tau * d[0] / nrm, p.tau * d[1] / nrm, p.tau * d[2] / nrm, p.tau * d[3] / nrm};
        double mr_hi = 0.0, tr_lo = 0.0;
        if (check_certified_counterexample(row, p.u, nu_pt, v, mr_hi, tr_lo)) {
          std::lock_guard<std::mutex> lk(mtx);
          if (!found.load()) {
            std::ostringstream oss;
            oss << "REFUTED_FINITE_AMPLITUDE on row " << row.id << " at u*=" << p.u
                << ", tau=" << p.tau << ": certified m/|rho|^2 <= " << mr_hi << " < target " << tr_lo;
            reason_out = oss.str();
            found.store(true);
          }
          return;
        }
      }
    });
  }
  for (auto& th : ths) th.join();
  return found.load();
}

// Truncate positive IEEE-754 double downward to at most 20 mantissa bits so exact dyadic bisections
// up to depth 32*3 have ZERO rounding error (r_sh * omega[j] == corner[j] bit-for-bit!).
static inline double trunc_mant20_dn(double x) {
  check_true(x > 0.0 && is_finite_d(x), "Non-positive x in trunc_mant20_dn");
  uint64_t bits = 0;
  std::memcpy(&bits, &x, sizeof(uint64_t));
  bits &= ~((1ULL << 32) - 1ULL);  // keep sign + exponent + top 20 of 52 mantissa bits (zero bottom 32 bits <= x!)
  double out = 0.0;
  std::memcpy(&out, &bits, sizeof(uint64_t));
  check_true(out > 0.0 && out <= x, "trunc_mant20_dn failed");
  return out;
}

// Outward FE_UPWARD Part C Hessian + cubic-Taylor upper bound (Lemma 5.1 & Lemma 5.3(3)):
// Valid for ALL v in R^4 with ||v||_2 <= s0_val_min!
static inline double eval_sym2_quad_ub(const Sym2& S, double x, double y) noexcept {
  double x2_hi = mul_up(x, x), x2_lo = mul_dn(x, x);
  double y2_hi = mul_up(y, y), y2_lo = mul_dn(y, y);
  double t0 = (S.a00.h >= 0.0) ? mul_up(S.a00.h, x2_hi) : mul_up(S.a00.h, x2_lo);
  double t1 = (S.a11.h >= 0.0) ? mul_up(S.a11.h, y2_hi) : mul_up(S.a11.h, y2_lo);
  double xy_lo = mul_dn(x, y), xy_hi = mul_up(x, y);
  double c_lo = mul_dn(2.0, S.a01.l), c_hi = mul_up(2.0, S.a01.h);
  double cross_hi = std::max({mul_up(c_lo, xy_lo), mul_up(c_lo, xy_hi),
                              mul_up(c_hi, xy_lo), mul_up(c_hi, xy_hi)});
  return add_up(add_up(t0, t1), cross_hi);
}

static inline bool try_eval_part_c_taylor_ub(const BlockPair& M_hull, double B_cub_max, double s0_val_min,
                                             const double w[4], double& out_ub) noexcept {
  double n2_hi = add_up(add_up(mul_up(w[0], w[0]), mul_up(w[1], w[1])),
                        add_up(mul_up(w[2], w[2]), mul_up(w[3], w[3])));
  double n1_hi = sqrt_up_strict(n2_hi);
  if (!(n1_hi <= s0_val_min)) return false;
  double q_re = eval_sym2_quad_ub(M_hull.re, w[0], w[1]);
  double q_im = eval_sym2_quad_ub(M_hull.im, w[2], w[3]);
  double cub = mul_up(B_cub_max, mul_up(n2_hi, n1_hi));
  out_ub = std::max(0.0, add_up(add_up(q_re, q_im), cub));
  return true;
}

// Stream g.cells ONCE from DRAM for a batch of B <= 128 points in R^4 using transposed SIMD AmgmCell.
static void eval_batch_amgm_ub(const AmgmGrid& g, const std::array<double, 4>* pts, size_t n_pts, double* out_ub) {
  require_fe_upward();
  if (n_pts == 0) return;
  volatile double v_neg1 = -1.0;
  const double neg1 = v_neg1;

  static constexpr size_t CHUNK = 128;
  static constexpr int even_k[6] = {0, 1, 4, 7, 8, 9};
  static constexpr int odd_all_k[4] = {2, 3, 5, 6};

  struct alignas(16) PtState {
    double U0_hi[8];
    double aw[4];
    bool w_pos[4];
    double aq_lo[10], aq_hi[10];
    bool q_pos[10];
    bool exact_q;
    double norm2_hi;
    bool is_zero;
    double dU_du_hi, dU_du_nlo;
    double dU_dn_hi, dU_dn_nlo;
  };

  const int K_u = g.K_u;
  const int m_cen = K_u / 2;
  const size_t ncells = g.cells.size();
  const AmgmCell* cells = g.cells.data();

  for (size_t base = 0; base < n_pts; base += CHUNK) {
    size_t B = std::min(CHUNK, n_pts - base);
    PtState st[CHUNK];
    for (size_t p = 0; p < B; ++p) {
      const auto& w = pts[base + p];
      PtState& s = st[p];
      s.is_zero = (w[0] == 0.0 && w[1] == 0.0 && w[2] == 0.0 && w[3] == 0.0);
      for (int m = 0; m < 8; ++m) s.U0_hi[m] = 0.0;
      s.dU_du_hi = s.dU_du_nlo = s.dU_dn_hi = s.dU_dn_nlo = 0.0;
      if (s.is_zero) { s.norm2_hi = 0.0; s.exact_q = true; continue; }
      for (int i = 0; i < 4; ++i) {
        s.aw[i] = abs_d(w[i]);
        s.w_pos[i] = (w[i] >= 0.0);
      }
      int k = 0;
      bool ex = true;
      for (int i = 0; i < 4; ++i) {
        for (int j = i; j < 4; ++j) {
          if (i == j) {
            s.aq_lo[k] = mul_dn(s.aw[i], s.aw[i]);
            s.aq_hi[k] = mul_up(s.aw[i], s.aw[i]);
            s.q_pos[k] = true;
          } else {
            s.aq_lo[k] = mul_dn(mul_dn(2.0, s.aw[i]), s.aw[j]);
            s.aq_hi[k] = mul_up(mul_up(2.0, s.aw[i]), s.aw[j]);
            s.q_pos[k] = (s.w_pos[i] == s.w_pos[j]);
          }
          if (s.aq_lo[k] != s.aq_hi[k]) ex = false;
          ++k;
        }
      }
      s.exact_q = ex;
      s.norm2_hi = add_up(add_up(s.aq_hi[0], s.aq_hi[4]), add_up(s.aq_hi[7], s.aq_hi[9]));
    }

    for (size_t ci = 0; ci < ncells; ++ci) {
      const AmgmCell& cell = cells[ci];
      const double inv_A = 1.0 / std::max(1e-30, cell.A0_hi[m_cen]);
      for (size_t p = 0; p < B; ++p) {
        PtState& s = st[p];
        if (s.is_zero) continue;

        alignas(16) double ebm_hi[8] = {}, ebm_nlo[8] = {}, obm_hi[8] = {}, obm_nlo[8] = {};
        alignas(16) double eCm_hi[8] = {}, eCm_nlo[8] = {}, oCm_hi[8] = {}, oCm_nlo[8] = {};
        for (int i = 0; i < 2; ++i) acc_nlo_vec_exact_up(cell.b0_nlo[i], cell.b0_hi[i], s.w_pos[i], s.aw[i], ebm_hi, ebm_nlo, K_u);
        for (int i = 2; i < 4; ++i) acc_nlo_vec_exact_up(cell.b0_nlo[i], cell.b0_hi[i], s.w_pos[i], s.aw[i], obm_hi, obm_nlo, K_u);
        if (s.exact_q) {
          for (int idx : even_k) acc_nlo_vec_exact_up(cell.M0_nlo[idx], cell.M0_hi[idx], s.q_pos[idx], s.aq_hi[idx], eCm_hi, eCm_nlo, K_u);
          for (int idx : odd_all_k) acc_nlo_vec_exact_up(cell.M0_nlo[idx], cell.M0_hi[idx], s.q_pos[idx], s.aq_hi[idx], oCm_hi, oCm_nlo, K_u);
        } else {
          for (int idx : even_k) acc_nlo_vec_iv_up(cell.M0_nlo[idx], cell.M0_hi[idx], s.q_pos[idx], s.aq_lo[idx], s.aq_hi[idx], eCm_hi, eCm_nlo, K_u);
          for (int idx : odd_all_k) acc_nlo_vec_iv_up(cell.M0_nlo[idx], cell.M0_hi[idx], s.q_pos[idx], s.aq_lo[idx], s.aq_hi[idx], oCm_hi, oCm_nlo, K_u);
        }

        double eb_mid = 0.5 * (ebm_hi[m_cen] - ebm_nlo[m_cen]);
        double ob_mid = 0.5 * (obm_hi[m_cen] - obm_nlo[m_cen]);
        double eC_mid = 0.5 * (eCm_hi[m_cen] - eCm_nlo[m_cen]);
        double oC_mid = 0.5 * (oCm_hi[m_cen] - oCm_nlo[m_cen]);
        double u1_p = (eb_mid + ob_mid) * inv_A;
        double u1_m = (eb_mid - ob_mid) * inv_A;
        double c2_p = (eC_mid + oC_mid) * inv_A;
        double c2_m = (eC_mid - oC_mid) * inv_A;

        double inv_lp_lo, inv_lp_hi, im1_p_lo, im1_p_hi, alp_lo, alp_hi;
        double inv_lm_lo, inv_lm_hi, im1_m_lo, im1_m_hi, alm_lo, alm_hi;
        if (abs_d(u1_p) <= 0.12 && abs_d(c2_p) <= 0.12 && is_finite_d(u1_p) && is_finite_d(c2_p)) {
          double mu_p = 1.0 - u1_p + 1.5 * (u1_p * u1_p) - 0.5 * c2_p;
          if (mu_p < 0.5) mu_p = 0.5;
          else if (mu_p > 1.5) mu_p = 1.5;
          fast_inv_lam_coeffs_up(mu_p, neg1, inv_lp_lo, inv_lp_hi, im1_p_lo, im1_p_hi, alp_lo, alp_hi);
        } else {
          double num_p = std::max(0.0, cell.A0_hi[m_cen] + 2.0 * (ebm_hi[m_cen] + obm_hi[m_cen]) + (eCm_hi[m_cen] + oCm_hi[m_cen]));
          double arg_p = num_p * inv_A;
          if (arg_p >= 0.45 && arg_p <= 4.0 && is_finite_d(arg_p)) {
            double mu_p = fast_rsqrt_clamped_mu(arg_p);
            fast_inv_lam_coeffs_up(mu_p, neg1, inv_lp_lo, inv_lp_hi, im1_p_lo, im1_p_hi, alp_lo, alp_hi);
          } else {
            double lam_p = std::max(0.05, hw_sqrt_approx(arg_p));
            if (!(lam_p >= 0.05 && is_finite_d(lam_p))) lam_p = 1.0;
            fast_amgm_coeffs_up(lam_p, neg1, inv_lp_lo, inv_lp_hi, im1_p_lo, im1_p_hi, alp_lo, alp_hi);
          }
        }
        if (abs_d(u1_m) <= 0.12 && abs_d(c2_m) <= 0.12 && is_finite_d(u1_m) && is_finite_d(c2_m)) {
          double mu_m = 1.0 - u1_m + 1.5 * (u1_m * u1_m) - 0.5 * c2_m;
          if (mu_m < 0.5) mu_m = 0.5;
          else if (mu_m > 1.5) mu_m = 1.5;
          fast_inv_lam_coeffs_up(mu_m, neg1, inv_lm_lo, inv_lm_hi, im1_m_lo, im1_m_hi, alm_lo, alm_hi);
        } else {
          double num_m = std::max(0.0, cell.A0_hi[m_cen] + 2.0 * (ebm_hi[m_cen] + obm_nlo[m_cen]) + (eCm_hi[m_cen] + oCm_nlo[m_cen]));
          double arg_m = num_m * inv_A;
          if (arg_m >= 0.45 && arg_m <= 4.0 && is_finite_d(arg_m)) {
            double mu_m = fast_rsqrt_clamped_mu(arg_m);
            fast_inv_lam_coeffs_up(mu_m, neg1, inv_lm_lo, inv_lm_hi, im1_m_lo, im1_m_hi, alm_lo, alm_hi);
          } else {
            double lam_m = std::max(0.05, hw_sqrt_approx(arg_m));
            if (!(lam_m >= 0.05 && is_finite_d(lam_m))) lam_m = 1.0;
            fast_amgm_coeffs_up(lam_m, neg1, inv_lm_lo, inv_lm_hi, im1_m_lo, im1_m_hi, alm_lo, alm_hi);
          }
        }

        double al_hi = alp_hi + alm_hi;
        double al_lo = -((-alp_lo) + (-alm_lo));
        if (al_lo < 0.0) al_lo = 0.0;
        double bp_hi = 2.0 * im1_p_hi, bp_lo = 2.0 * im1_p_lo;
        double bm_hi = 2.0 * im1_m_hi, bm_lo = 2.0 * im1_m_lo;
        double bet_ev_hi = bp_hi + bm_hi, bet_ev_lo = -((-bp_lo) + (-bm_lo));
        double bet_od_hi = bp_hi + (-bm_lo), bet_od_lo = -((-bp_lo) + bm_hi);
        double gam_ev_hi = inv_lp_hi + inv_lm_hi, gam_ev_lo = -((-inv_lp_lo) + (-inv_lm_lo));
        double gam_od_hi = inv_lp_hi + (-inv_lm_lo), gam_od_lo = -((-inv_lp_lo) + inv_lm_hi);
        double gam_rem_hi = gam_ev_hi + 2.0 * neg1, gam_rem_lo = -(2.0 * (-neg1) + (-gam_ev_lo));

        alignas(16) double ebm_lo[8], obm_lo[8], eCm_lo[8], oCm_lo[8];
        for (int m = 0; m < K_u; ++m) {
          ebm_lo[m] = -ebm_nlo[m];
          obm_lo[m] = -obm_nlo[m];
          eCm_lo[m] = -eCm_nlo[m];
          oCm_lo[m] = -oCm_nlo[m];
        }
        const double* eb1 = (bet_ev_hi >= 0.0) ? ebm_hi : ebm_lo;
        const double* eb2 = (bet_ev_lo >= 0.0) ? ebm_hi : ebm_lo;
        const double* ob1 = (bet_od_hi >= 0.0) ? obm_hi : obm_lo;
        const double* ob2 = (bet_od_lo >= 0.0) ? obm_hi : obm_lo;
        const double* ec1 = (gam_ev_hi >= 0.0) ? eCm_hi : eCm_lo;
        const double* ec2 = (gam_ev_lo >= 0.0) ? eCm_hi : eCm_lo;
        const double* oc1 = (gam_od_hi >= 0.0) ? oCm_hi : oCm_lo;
        const double* oc2 = (gam_od_lo >= 0.0) ? oCm_hi : oCm_lo;

#ifdef __SSE2__
        if (K_u == 8) {
          __m128d v_al = _mm_set1_pd(al_hi);
          __m128d v_beh = _mm_set1_pd(bet_ev_hi), v_bel = _mm_set1_pd(bet_ev_lo);
          __m128d v_boh = _mm_set1_pd(bet_od_hi), v_bol = _mm_set1_pd(bet_od_lo);
          __m128d v_geh = _mm_set1_pd(gam_ev_hi), v_gel = _mm_set1_pd(gam_ev_lo);
          __m128d v_goh = _mm_set1_pd(gam_od_hi), v_gol = _mm_set1_pd(gam_od_lo);
          for (int m = 0; m < 8; m += 2) {
            __m128d acc = _mm_loadu_pd(&s.U0_hi[m]);
            __m128d t0 = _mm_mul_pd(v_al, _mm_loadu_pd(&cell.A0_hi[m]));
            __m128d t1 = _mm_max_pd(_mm_mul_pd(v_beh, _mm_loadu_pd(&eb1[m])), _mm_mul_pd(v_bel, _mm_loadu_pd(&eb2[m])));
            __m128d t2 = _mm_max_pd(_mm_mul_pd(v_boh, _mm_loadu_pd(&ob1[m])), _mm_mul_pd(v_bol, _mm_loadu_pd(&ob2[m])));
            __m128d t3 = _mm_max_pd(_mm_mul_pd(v_geh, _mm_loadu_pd(&ec1[m])), _mm_mul_pd(v_gel, _mm_loadu_pd(&ec2[m])));
            __m128d t4 = _mm_max_pd(_mm_mul_pd(v_goh, _mm_loadu_pd(&oc1[m])), _mm_mul_pd(v_gol, _mm_loadu_pd(&oc2[m])));
            acc = _mm_add_pd(acc, _mm_add_pd(_mm_add_pd(t0, t1), _mm_add_pd(_mm_add_pd(t2, t3), t4)));
            _mm_storeu_pd(&s.U0_hi[m], acc);
          }
        } else
#endif
        {
          for (int m = 0; m < K_u; ++m) {
            s.U0_hi[m] += al_hi * cell.A0_hi[m]
                        + std::max(bet_ev_hi * eb1[m], bet_ev_lo * eb2[m])
                        + std::max(bet_od_hi * ob1[m], bet_od_lo * ob2[m])
                        + std::max(gam_ev_hi * ec1[m], gam_ev_lo * ec2[m])
                        + std::max(gam_od_hi * oc1[m], gam_od_lo * oc2[m]);
          }
        }

        if (g.du > 0.0) {
          double ebu_hi = 0.0, ebu_nlo = 0.0, obu_hi = 0.0, obu_nlo = 0.0;
          double eCu_hi = 0.0, eCu_nlo = 0.0, oCu_hi = 0.0, oCu_nlo = 0.0;
          for (int i = 0; i < 2; ++i) acc_nlo_scalar_exact_up(cell.bu_nlo[i], cell.bu_hi[i], s.w_pos[i], s.aw[i], ebu_hi, ebu_nlo);
          for (int i = 2; i < 4; ++i) acc_nlo_scalar_exact_up(cell.bu_nlo[i], cell.bu_hi[i], s.w_pos[i], s.aw[i], obu_hi, obu_nlo);
          if (s.exact_q) {
            for (int idx : even_k) acc_nlo_scalar_exact_up(cell.Mu_nlo[idx], cell.Mu_hi[idx], s.q_pos[idx], s.aq_hi[idx], eCu_hi, eCu_nlo);
            for (int idx : odd_all_k) acc_nlo_scalar_exact_up(cell.Mu_nlo[idx], cell.Mu_hi[idx], s.q_pos[idx], s.aq_hi[idx], oCu_hi, oCu_nlo);
          } else {
            for (int idx : even_k) acc_nlo_scalar_iv_up(cell.Mu_nlo[idx], cell.Mu_hi[idx], s.q_pos[idx], s.aq_lo[idx], s.aq_hi[idx], eCu_hi, eCu_nlo);
            for (int idx : odd_all_k) acc_nlo_scalar_iv_up(cell.Mu_nlo[idx], cell.Mu_hi[idx], s.q_pos[idx], s.aq_lo[idx], s.aq_hi[idx], oCu_hi, oCu_nlo);
          }
          acc_signed_nonneg_up(cell.Au_lo, cell.Au_hi, true, al_lo, al_hi, s.dU_du_hi, s.dU_du_nlo);
          mul_iv_up(bet_ev_lo, bet_ev_hi, ebu_nlo, ebu_hi, s.dU_du_hi, s.dU_du_nlo);
          mul_iv_up(bet_od_lo, bet_od_hi, obu_nlo, obu_hi, s.dU_du_hi, s.dU_du_nlo);
          mul_iv_up(gam_rem_lo, gam_rem_hi, eCu_nlo, eCu_hi, s.dU_du_hi, s.dU_du_nlo);
          mul_iv_up(gam_od_lo, gam_od_hi, oCu_nlo, oCu_hi, s.dU_du_hi, s.dU_du_nlo);
        }
        if (g.has_nu) {
          double ebn_hi = 0.0, ebn_nlo = 0.0, obn_hi = 0.0, obn_nlo = 0.0;
          double eCn_hi = 0.0, eCn_nlo = 0.0, oCn_hi = 0.0, oCn_nlo = 0.0;
          for (int i = 0; i < 2; ++i) acc_nlo_scalar_exact_up(cell.bn_nlo[i], cell.bn_hi[i], s.w_pos[i], s.aw[i], ebn_hi, ebn_nlo);
          for (int i = 2; i < 4; ++i) acc_nlo_scalar_exact_up(cell.bn_nlo[i], cell.bn_hi[i], s.w_pos[i], s.aw[i], obn_hi, obn_nlo);
          if (s.exact_q) {
            for (int idx : even_k) acc_nlo_scalar_exact_up(cell.Mn_nlo[idx], cell.Mn_hi[idx], s.q_pos[idx], s.aq_hi[idx], eCn_hi, eCn_nlo);
            for (int idx : odd_all_k) acc_nlo_scalar_exact_up(cell.Mn_nlo[idx], cell.Mn_hi[idx], s.q_pos[idx], s.aq_hi[idx], oCn_hi, oCn_nlo);
          } else {
            for (int idx : even_k) acc_nlo_scalar_iv_up(cell.Mn_nlo[idx], cell.Mn_hi[idx], s.q_pos[idx], s.aq_lo[idx], s.aq_hi[idx], eCn_hi, eCn_nlo);
            for (int idx : odd_all_k) acc_nlo_scalar_iv_up(cell.Mn_nlo[idx], cell.Mn_hi[idx], s.q_pos[idx], s.aq_lo[idx], s.aq_hi[idx], oCn_hi, oCn_nlo);
          }
          acc_signed_nonneg_up(cell.An_lo, cell.An_hi, true, al_lo, al_hi, s.dU_dn_hi, s.dU_dn_nlo);
          mul_iv_up(bet_ev_lo, bet_ev_hi, ebn_nlo, ebn_hi, s.dU_dn_hi, s.dU_dn_nlo);
          mul_iv_up(bet_od_lo, bet_od_hi, obn_nlo, obn_hi, s.dU_dn_hi, s.dU_dn_nlo);
          mul_iv_up(gam_rem_lo, gam_rem_hi, eCn_nlo, eCn_hi, s.dU_dn_hi, s.dU_dn_nlo);
          mul_iv_up(gam_od_lo, gam_od_hi, oCn_nlo, oCn_hi, s.dU_dn_hi, s.dU_dn_nlo);
        }
      }
    }

    for (size_t p = 0; p < B; ++p) {
      PtState& s = st[p];
      if (s.is_zero) { out_ub[base + p] = 0.0; continue; }
      double max_U0 = s.U0_hi[0];
      for (int m = 1; m < K_u; ++m) max_U0 = std::max(max_U0, s.U0_hi[m]);
      double total_hi = add_up(max_U0, mul_up(g.tail_coeff, s.norm2_hi));
      if (g.du > 0.0) {
        double gu_hi = 0.0, gu_nlo = 0.0;
        for (int idx : even_k) acc_signed_nonneg_up(g.Gu_lo[idx], g.Gu_hi[idx], s.q_pos[idx], s.aq_lo[idx], s.aq_hi[idx], gu_hi, gu_nlo);
        double du_h = add_up(s.dU_du_hi, mul_up(2.0, gu_hi));
        double du_nl = add_up(s.dU_du_nlo, mul_up(2.0, gu_nlo));
        total_hi = add_up(total_hi, mul_up(g.du, std::max(abs_d(du_h), abs_d(du_nl))));
      }
      if (g.has_nu) {
        double gn_hi = 0.0, gn_nlo = 0.0;
        for (int idx : even_k) acc_signed_nonneg_up(g.Gn_lo[idx], g.Gn_hi[idx], s.q_pos[idx], s.aq_lo[idx], s.aq_hi[idx], gn_hi, gn_nlo);
        double dn_h = add_up(s.dU_dn_hi, mul_up(2.0, gn_hi));
        double dn_nl = add_up(s.dU_dn_nlo, mul_up(2.0, gn_nlo));
        total_hi = add_up(total_hi, mul_up(g.dnu, std::max(abs_d(dn_h), abs_d(dn_nl))));
      }
      out_ub[base + p] = std::max(0.0, total_hi);
    }
  }
}

// Exact FE_UPWARD interval enclosure of degree-2/3/4 polynomial coefficients for fast AM-GM path
// (encloses a2 * u^2 first before multiplying by 3.0 so 3*a2*u^2 never rounds inward under FE_UPWARD!).
static inline void compute_fast_amgm_poly_coeffs(
    double u1_p, double u1_m, double a2_p, double a2_m, double rf, double neg1,
    double& s2_lo, double& s2_hi, double& s3_lo, double& s3_hi, double& s4_lo, double& s4_hi) noexcept {
  double au_p = abs_d(u1_p), au_m = abs_d(u1_m);
  double aa_p = abs_d(a2_p), aa_m = abs_d(a2_m);
  double Up = au_p + rf * aa_p;
  double Um = au_m + rf * aa_m;

  auto iv_add = [neg1](double al, double ah, double bl, double bh, double& ol, double& oh) noexcept {
    oh = ah + bh;
    ol = -(neg1 * al + neg1 * bl);
  };
  auto iv_sub = [neg1](double al, double ah, double bl, double bh, double& ol, double& oh) noexcept {
    oh = ah - bl;
    ol = -(bh + neg1 * al);
  };
  auto iv_sq_pt = [neg1](double x, double& ol, double& oh) noexcept {
    double ax = abs_d(x);
    oh = ax * ax;
    ol = -((neg1 * ax) * ax);
  };
  auto iv_sq_nn = [neg1](double xl, double xh, double& ol, double& oh) noexcept {
    oh = xh * xh;
    ol = -((neg1 * xl) * xl);
  };
  auto iv_mul_pt = [neg1](double x, double bl, double bh, double& ol, double& oh) noexcept {
    double hi_b = (x >= 0.0) ? bh : bl;
    double lo_b = (x >= 0.0) ? bl : bh;
    oh = x * hi_b;
    ol = -((neg1 * x) * lo_b);
  };

  double up2_l, up2_h, um2_l, um2_h;
  iv_sq_pt(u1_p, up2_l, up2_h);
  iv_sq_pt(u1_m, um2_l, um2_h);
  iv_add(up2_l, up2_h, um2_l, um2_h, s2_lo, s2_hi);

  double up3_l, up3_h, um3_l, um3_h, uap_l, uap_h, uam_l, uam_h, dua_p_l, dua_p_h, dua_m_l, dua_m_h;
  iv_mul_pt(u1_p, up2_l, up2_h, up3_l, up3_h);
  iv_mul_pt(u1_m, um2_l, um2_h, um3_l, um3_h);
  iv_mul_pt(u1_p, a2_p, a2_p, uap_l, uap_h);
  iv_mul_pt(2.0, uap_l, uap_h, dua_p_l, dua_p_h);
  iv_mul_pt(u1_m, a2_m, a2_m, uam_l, uam_h);
  iv_mul_pt(2.0, uam_l, uam_h, dua_m_l, dua_m_h);
  double s3p_l, s3p_h, s3m_l, s3m_h;
  iv_sub(up3_l, up3_h, dua_p_l, dua_p_h, s3p_l, s3p_h);
  iv_sub(um3_l, um3_h, dua_m_l, dua_m_h, s3m_l, s3m_h);
  iv_add(s3p_l, s3p_h, s3m_l, s3m_h, s3_lo, s3_hi);

  double ap2_l, ap2_h, am2_l, am2_h, up4_l, up4_h, um4_l, um4_h;
  iv_sq_pt(a2_p, ap2_l, ap2_h);
  iv_sq_pt(a2_m, am2_l, am2_h);
  iv_sq_nn(up2_l, up2_h, up4_l, up4_h);
  iv_sq_nn(um2_l, um2_h, um4_l, um4_h);
  double a2up2_l, a2up2_h, a2um2_l, a2um2_h, t3p_l, t3p_h, t3m_l, t3m_h;
  iv_mul_pt(a2_p, up2_l, up2_h, a2up2_l, a2up2_h);
  iv_mul_pt(3.0, a2up2_l, a2up2_h, t3p_l, t3p_h);
  iv_mul_pt(a2_m, um2_l, um2_h, a2um2_l, a2um2_h);
  iv_mul_pt(3.0, a2um2_l, a2um2_h, t3m_l, t3m_h);
  double q4p_l, q4p_h, q4m_l, q4m_h, s4p_l, s4p_h, s4m_l, s4m_h, s4_main_lo, s4_main_hi;
  iv_add(ap2_l, ap2_h, up4_l, up4_h, q4p_l, q4p_h);
  iv_sub(q4p_l, q4p_h, t3p_l, t3p_h, s4p_l, s4p_h);
  iv_add(am2_l, am2_h, um4_l, um4_h, q4m_l, q4m_h);
  iv_sub(q4m_l, q4m_h, t3m_l, t3m_h, s4m_l, s4m_h);
  iv_add(s4p_l, s4p_h, s4m_l, s4m_h, s4_main_lo, s4_main_hi);

  double Up2 = Up * Up, Um2 = Um * Um;
  double Up3 = Up2 * Up, Um3 = Um2 * Um;
  double rem_p = rf * (3.0 * au_p * (aa_p * aa_p) + rf * (aa_p * aa_p * aa_p) + 4.0 * aa_p * Up3 + 1.375 * (Up3 * Up2));
  double rem_m = rf * (3.0 * au_m * (aa_m * aa_m) + rf * (aa_m * aa_m * aa_m) + 4.0 * aa_m * Um3 + 1.375 * (Um3 * Um2));
  double rem_tot = rem_p + rem_m;
  s4_hi = s4_main_hi + rem_tot;
  s4_lo = -(rem_tot + neg1 * s4_main_lo);
}

// Stream g.cells ONCE for each chunk of D <= 32 unit directions omega_d, evaluating ALL n_sh radii at once
// via exact per-direction PolyBucket (zero cross-monomial interval dependency!).
static void eval_dirs_all_shells_ub(const AmgmGrid& g, const std::array<double, 4>* dirs, size_t n_dirs,
                                    const std::vector<double>& radii, size_t sh_begin,
                                    std::vector<double>& out_flat, double max_grp_ratio = 1.12) {
  require_fe_upward();
  size_t n_sh = radii.size() - sh_begin;
  out_flat.assign(n_dirs * n_sh, 0.0);
  if (n_dirs == 0 || n_sh == 0) return;

  volatile double v_neg1 = -1.0;
  const double neg1 = v_neg1;
  static constexpr size_t DCHUNK = 16;
  static constexpr int even_k[6] = {0, 1, 4, 7, 8, 9};
  static constexpr int odd_all_k[4] = {2, 3, 5, 6};

  std::vector<double> r_val(n_sh), r2_lo(n_sh), r2_hi(n_sh), r3_lo(n_sh), r3_hi(n_sh), r4_lo(n_sh), r4_hi(n_sh);
  std::vector<double> ws(n_sh), inv_ws_lo(n_sh), inv_ws_hi(n_sh);
  std::vector<double> rw_lo(n_sh), rw_hi(n_sh), r2w_lo(n_sh), r2w_hi(n_sh);
  for (size_t s = 0; s < n_sh; ++s) {
    double rv = radii[sh_begin + s];
    r_val[s] = rv;
    r2_lo[s] = mul_dn(rv, rv);
    r2_hi[s] = mul_up(rv, rv);
    r3_lo[s] = mul_dn(r2_lo[s], rv);
    r3_hi[s] = mul_up(r2_hi[s], rv);
    r4_lo[s] = mul_dn(r2_lo[s], r2_lo[s]);
    r4_hi[s] = mul_up(r2_hi[s], r2_hi[s]);
    ws[s] = r2_hi[s];
    inv_ws_lo[s] = div_dn(1.0, ws[s]);
    inv_ws_hi[s] = div_up(1.0, ws[s]);
    rw_lo[s] = mul_dn(rv, inv_ws_lo[s]);
    rw_hi[s] = mul_up(rv, inv_ws_hi[s]);
    r2w_lo[s] = mul_dn(r2_lo[s], inv_ws_lo[s]);
    r2w_hi[s] = mul_up(r2_hi[s], inv_ws_hi[s]);
  }

  struct OctBucket {
    size_t s_beg, s_end;
    double r_max;
    double r2w_min, r2w_max;
  };
  std::vector<OctBucket> octs;
  const double oct_ratio = (max_grp_ratio <= 1.06) ? 1.25 : 1.50;
  {
    size_t sb = 0;
    while (sb < n_sh) {
      size_t se = sb + 1;
      while (se < n_sh && r_val[se] <= oct_ratio * r_val[sb]) ++se;
      double r2w_mn = r2w_lo[sb], r2w_mx = r2w_hi[sb];
      for (size_t k = sb + 1; k < se; ++k) {
        if (r2w_lo[k] < r2w_mn) r2w_mn = r2w_lo[k];
        if (r2w_hi[k] > r2w_mx) r2w_mx = r2w_hi[k];
      }
      octs.push_back({sb, se, r_val[se - 1], r2w_mn, r2w_mx});
      sb = se;
    }
  }
  const size_t n_oct = octs.size();

  struct ShellGroup {
    size_t s_beg, s_end;
    double r_ref;
    double iwl_min, iwh_max;
    double rwl_min, rwh_max;
    double r2wl_min, r2wh_max;
  };
  std::vector<ShellGroup> grps;
  std::vector<size_t> oct_grp_beg(n_oct, 0), oct_grp_end(n_oct, 0);
  for (size_t oi = 0; oi < n_oct; ++oi) {
    oct_grp_beg[oi] = grps.size();
    const OctBucket& ob = octs[oi];
    for (size_t s_base = ob.s_beg; s_base < ob.s_end; ) {
      size_t s_end_p = s_base + 1;
      while (s_end_p < ob.s_end && r_val[s_end_p] <= max_grp_ratio * r_val[s_base]) ++s_end_p;
      ShellGroup sg;
      sg.s_beg = s_base;
      sg.s_end = s_end_p;
      sg.r_ref = 0.5 * (r_val[s_base] + r_val[s_end_p - 1]);
      sg.iwl_min = inv_ws_lo[s_base]; sg.iwh_max = inv_ws_hi[s_base];
      sg.rwl_min = rw_lo[s_base]; sg.rwh_max = rw_hi[s_base];
      sg.r2wl_min = r2w_lo[s_base]; sg.r2wh_max = r2w_hi[s_base];
      for (size_t s = s_base + 1; s < s_end_p; ++s) {
        if (inv_ws_lo[s] < sg.iwl_min) sg.iwl_min = inv_ws_lo[s];
        if (inv_ws_hi[s] > sg.iwh_max) sg.iwh_max = inv_ws_hi[s];
        if (rw_lo[s] < sg.rwl_min) sg.rwl_min = rw_lo[s];
        if (rw_hi[s] > sg.rwh_max) sg.rwh_max = rw_hi[s];
        if (r2w_lo[s] < sg.r2wl_min) sg.r2wl_min = r2w_lo[s];
        if (r2w_hi[s] > sg.r2wh_max) sg.r2wh_max = r2w_hi[s];
      }
      grps.push_back(sg);
      s_base = s_end_p;
    }
    oct_grp_end[oi] = grps.size();
  }
  const size_t n_grp = grps.size();

  const int K_u = g.K_u;
  const int m_cen = K_u / 2;
  const size_t ncells = g.cells.size();
  const AmgmCell* cells = g.cells.data();

  struct DirPrep {
    double aw[4];
    bool w_pos[4];
    double aq_lo[10], aq_hi[10];
    bool q_pos[10];
    bool exact_q;
    double norm2_hi;
    double gu_base_hi, gu_base_nlo;
    double gn_base_hi, gn_base_nlo;
  };
  struct OctDerivAcc {
    double du_w_hi = 0.0, du_w_nlo = 0.0;
    double dn_w_hi = 0.0, dn_w_nlo = 0.0;
  };
  struct alignas(16) PolyBucket {
    double P2_hi[8] = {};
    double P3_hi[8] = {};
    double P4_hi[8] = {};
    double du2_hi = 0.0, du2_nlo = 0.0;
    double du3_hi = 0.0, du3_nlo = 0.0;
    double du4_hi = 0.0, du4_nlo = 0.0;
    double dn2_hi = 0.0, dn2_nlo = 0.0;
    double dn3_hi = 0.0, dn3_nlo = 0.0;
    double dn4_hi = 0.0, dn4_nlo = 0.0;
  };
  struct alignas(16) GrpAcc {
    double G0[8] = {};
    double G1[8] = {};
    double G2[8] = {};
  };

  for (size_t dbase = 0; dbase < n_dirs; dbase += DCHUNK) {
    size_t D = std::min(DCHUNK, n_dirs - dbase);
    DirPrep dp[DCHUNK];
    std::vector<GrpAcc> grp_acc(D * n_grp);
    std::vector<OctDerivAcc> oct_acc(D * n_oct);
    std::vector<PolyBucket> poly_acc(D * n_oct);

    for (size_t d = 0; d < D; ++d) {
      const auto& om = dirs[dbase + d];
      for (int i = 0; i < 4; ++i) { dp[d].aw[i] = abs_d(om[i]); dp[d].w_pos[i] = (om[i] >= 0.0); }
      int k = 0;
      bool ex = true;
      for (int i = 0; i < 4; ++i) {
        for (int j = i; j < 4; ++j) {
          if (i == j) {
            dp[d].aq_lo[k] = mul_dn(dp[d].aw[i], dp[d].aw[i]);
            dp[d].aq_hi[k] = mul_up(dp[d].aw[i], dp[d].aw[i]);
            dp[d].q_pos[k] = true;
          } else {
            dp[d].aq_lo[k] = mul_dn(mul_dn(2.0, dp[d].aw[i]), dp[d].aw[j]);
            dp[d].aq_hi[k] = mul_up(mul_up(2.0, dp[d].aw[i]), dp[d].aw[j]);
            dp[d].q_pos[k] = (dp[d].w_pos[i] == dp[d].w_pos[j]);
          }
          if (dp[d].aq_lo[k] != dp[d].aq_hi[k]) ex = false;
          ++k;
        }
      }
      dp[d].exact_q = ex;
      dp[d].norm2_hi = add_up(add_up(dp[d].aq_hi[0], dp[d].aq_hi[4]), add_up(dp[d].aq_hi[7], dp[d].aq_hi[9]));
      dp[d].gu_base_hi = 0.0; dp[d].gu_base_nlo = 0.0;
      if (g.du > 0.0) {
        for (int idx : even_k) {
          acc_signed_nonneg_up(2.0 * g.Gu_lo[idx], 2.0 * g.Gu_hi[idx], dp[d].q_pos[idx],
                               dp[d].aq_lo[idx], dp[d].aq_hi[idx], dp[d].gu_base_hi, dp[d].gu_base_nlo);
        }
      }
      dp[d].gn_base_hi = 0.0; dp[d].gn_base_nlo = 0.0;
      if (g.has_nu) {
        for (int idx : even_k) {
          acc_signed_nonneg_up(2.0 * g.Gn_lo[idx], 2.0 * g.Gn_hi[idx], dp[d].q_pos[idx],
                               dp[d].aq_lo[idx], dp[d].aq_hi[idx], dp[d].gn_base_hi, dp[d].gn_base_nlo);
        }
      }
    }

    for (size_t ci = 0; ci < ncells; ++ci) {
      const AmgmCell& cell = cells[ci];
      const double inv_A = 1.0 / std::max(1e-30, cell.A0_hi[m_cen]);
      for (size_t d = 0; d < D; ++d) {
        const DirPrep& p = dp[d];
        alignas(16) double ebm_u_hi[8] = {}, ebm_u_nlo[8] = {}, obm_u_hi[8] = {}, obm_u_nlo[8] = {};
        alignas(16) double eCm_u_hi[8] = {}, eCm_u_nlo[8] = {}, oCm_u_hi[8] = {}, oCm_u_nlo[8] = {};
        for (int i = 0; i < 2; ++i) acc_nlo_vec_exact_up(cell.b0_nlo[i], cell.b0_hi[i], p.w_pos[i], p.aw[i], ebm_u_hi, ebm_u_nlo, K_u);
        for (int i = 2; i < 4; ++i) acc_nlo_vec_exact_up(cell.b0_nlo[i], cell.b0_hi[i], p.w_pos[i], p.aw[i], obm_u_hi, obm_u_nlo, K_u);
        if (p.exact_q) {
          for (int idx : even_k) acc_nlo_vec_exact_up(cell.M0_nlo[idx], cell.M0_hi[idx], p.q_pos[idx], p.aq_hi[idx], eCm_u_hi, eCm_u_nlo, K_u);
          for (int idx : odd_all_k) acc_nlo_vec_exact_up(cell.M0_nlo[idx], cell.M0_hi[idx], p.q_pos[idx], p.aq_hi[idx], oCm_u_hi, oCm_u_nlo, K_u);
        } else {
          for (int idx : even_k) acc_nlo_vec_iv_up(cell.M0_nlo[idx], cell.M0_hi[idx], p.q_pos[idx], p.aq_lo[idx], p.aq_hi[idx], eCm_u_hi, eCm_u_nlo, K_u);
          for (int idx : odd_all_k) acc_nlo_vec_iv_up(cell.M0_nlo[idx], cell.M0_hi[idx], p.q_pos[idx], p.aq_lo[idx], p.aq_hi[idx], oCm_u_hi, oCm_u_nlo, K_u);
        }

        double ebu_u_hi = 0.0, ebu_u_nlo = 0.0, obu_u_hi = 0.0, obu_u_nlo = 0.0;
        double eCu_u_hi = 0.0, eCu_u_nlo = 0.0, oCu_u_hi = 0.0, oCu_u_nlo = 0.0;
        if (g.du > 0.0) {
          for (int i = 0; i < 2; ++i) acc_nlo_scalar_exact_up(cell.bu_nlo[i], cell.bu_hi[i], p.w_pos[i], p.aw[i], ebu_u_hi, ebu_u_nlo);
          for (int i = 2; i < 4; ++i) acc_nlo_scalar_exact_up(cell.bu_nlo[i], cell.bu_hi[i], p.w_pos[i], p.aw[i], obu_u_hi, obu_u_nlo);
          if (p.exact_q) {
            for (int idx : even_k) acc_nlo_scalar_exact_up(cell.Mu_nlo[idx], cell.Mu_hi[idx], p.q_pos[idx], p.aq_hi[idx], eCu_u_hi, eCu_u_nlo);
            for (int idx : odd_all_k) acc_nlo_scalar_exact_up(cell.Mu_nlo[idx], cell.Mu_hi[idx], p.q_pos[idx], p.aq_hi[idx], oCu_u_hi, oCu_u_nlo);
          } else {
            for (int idx : even_k) acc_nlo_scalar_iv_up(cell.Mu_nlo[idx], cell.Mu_hi[idx], p.q_pos[idx], p.aq_lo[idx], p.aq_hi[idx], eCu_u_hi, eCu_u_nlo);
            for (int idx : odd_all_k) acc_nlo_scalar_iv_up(cell.Mu_nlo[idx], cell.Mu_hi[idx], p.q_pos[idx], p.aq_lo[idx], p.aq_hi[idx], oCu_u_hi, oCu_u_nlo);
          }
        }
        double ebn_u_hi = 0.0, ebn_u_nlo = 0.0, obn_u_hi = 0.0, obn_u_nlo = 0.0;
        double eCn_u_hi = 0.0, eCn_u_nlo = 0.0, oCn_u_hi = 0.0, oCn_u_nlo = 0.0;
        if (g.has_nu) {
          for (int i = 0; i < 2; ++i) acc_nlo_scalar_exact_up(cell.bn_nlo[i], cell.bn_hi[i], p.w_pos[i], p.aw[i], ebn_u_hi, ebn_u_nlo);
          for (int i = 2; i < 4; ++i) acc_nlo_scalar_exact_up(cell.bn_nlo[i], cell.bn_hi[i], p.w_pos[i], p.aw[i], obn_u_hi, obn_u_nlo);
          if (p.exact_q) {
            for (int idx : even_k) acc_nlo_scalar_exact_up(cell.Mn_nlo[idx], cell.Mn_hi[idx], p.q_pos[idx], p.aq_hi[idx], eCn_u_hi, eCn_u_nlo);
            for (int idx : odd_all_k) acc_nlo_scalar_exact_up(cell.Mn_nlo[idx], cell.Mn_hi[idx], p.q_pos[idx], p.aq_hi[idx], oCn_u_hi, oCn_u_nlo);
          } else {
            for (int idx : even_k) acc_nlo_scalar_iv_up(cell.Mn_nlo[idx], cell.Mn_hi[idx], p.q_pos[idx], p.aq_lo[idx], p.aq_hi[idx], eCn_u_hi, eCn_u_nlo);
            for (int idx : odd_all_k) acc_nlo_scalar_iv_up(cell.Mn_nlo[idx], cell.Mn_hi[idx], p.q_pos[idx], p.aq_lo[idx], p.aq_hi[idx], oCn_u_hi, oCn_u_nlo);
          }
        }

        double eb_u_mid = 0.5 * (ebm_u_hi[m_cen] - ebm_u_nlo[m_cen]);
        double ob_u_mid = 0.5 * (obm_u_hi[m_cen] - obm_u_nlo[m_cen]);
        double eC_u_mid = 0.5 * (eCm_u_hi[m_cen] - eCm_u_nlo[m_cen]);
        double oC_u_mid = 0.5 * (oCm_u_hi[m_cen] - oCm_u_nlo[m_cen]);
        double u1_p = (eb_u_mid + ob_u_mid) * inv_A;
        double u1_m = (eb_u_mid - ob_u_mid) * inv_A;
        double two_u1_p = 2.0 * u1_p;
        double two_u1_m = 2.0 * u1_m;
        double c2_p = (eC_u_mid + oC_u_mid) * inv_A;
        double c2_m = (eC_u_mid - oC_u_mid) * inv_A;

        alignas(16) double ebm_u_lo[8] = {}, obm_u_lo[8] = {}, eCm_u_lo[8] = {}, oCm_u_lo[8] = {};
        for (int m = 0; m < K_u; ++m) {
          ebm_u_lo[m] = -ebm_u_nlo[m];
          obm_u_lo[m] = -obm_u_nlo[m];
          eCm_u_lo[m] = -eCm_u_nlo[m];
          oCm_u_lo[m] = -oCm_u_nlo[m];
        }

        // Degree-2 reciprocal AM-GM parameter 1/lam_pm(r) = 1 - r*u1_pm + r^2*a2_pm with a2_pm = 1.5*u1_pm^2 - 0.5*c2_pm,
        // matching (1 + 2*r*u1_pm + r^2*c2_pm)^{-1/2} through O(r^2) (so majorant error is O(r^5)) across all octaves with delta_max <= 0.06!
        double a2_p = 1.5 * (u1_p * u1_p) - 0.5 * c2_p;
        double a2_m = 1.5 * (u1_m * u1_m) - 0.5 * c2_m;
        if (!is_finite_d(a2_p)) a2_p = 0.0;
        if (!is_finite_d(a2_m)) a2_m = 0.0;
        double au_p = abs_d(u1_p), au_m = abs_d(u1_m);
        double aa_p = abs_d(a2_p), aa_m = abs_d(a2_m);
        size_t oi_fast = 0;
        if (is_finite_d(au_p) && is_finite_d(au_m)) {
          while (oi_fast < n_oct) {
            double rm = octs[oi_fast].r_max;
            double dp_m = rm * (au_p + rm * aa_p);
            double dm_m = rm * (au_m + rm * aa_m);
            if (std::max(dp_m, dm_m) <= 0.06) ++oi_fast;
            else break;
          }
        }
        if (oi_fast > 0) {
          PolyBucket& pb = poly_acc[d * n_oct + (oi_fast - 1)];
          double rf = octs[oi_fast - 1].r_max;
          double s2_lo, s2_hi, s3_lo, s3_hi, s4_lo, s4_hi;
          compute_fast_amgm_poly_coeffs(u1_p, u1_m, a2_p, a2_m, rf, neg1,
                                        s2_lo, s2_hi, s3_lo, s3_hi, s4_lo, s4_hi);

          auto iv_add = [neg1](double al, double ah, double bl, double bh, double& ol, double& oh) noexcept {
            oh = ah + bh;
            ol = -(neg1 * al + neg1 * bl);
          };
          auto iv_sub = [neg1](double al, double ah, double bl, double bh, double& ol, double& oh) noexcept {
            oh = ah - bl;
            ol = -(bh + neg1 * al);
          };

          double cev_lo, cev_hi, cod_lo, cod_hi;
          iv_add(-u1_p, -u1_p, -u1_m, -u1_m, cev_lo, cev_hi);
          iv_sub(-u1_p, -u1_p, -u1_m, -u1_m, cod_lo, cod_hi);
          double bev_hi = 2.0 * cev_hi, bev_lo = 2.0 * cev_lo;
          double bod_hi = 2.0 * cod_hi, bod_lo = 2.0 * cod_lo;

          double cev4_lo, cev4_hi, cod4_lo, cod4_hi;
          iv_add(a2_p, a2_p, a2_m, a2_m, cev4_lo, cev4_hi);
          iv_sub(a2_p, a2_p, a2_m, a2_m, cod4_lo, cod4_hi);
          double bev3_hi = 2.0 * cev4_hi, bev3_lo = 2.0 * cev4_lo;
          double bod3_hi = 2.0 * cod4_hi, bod3_lo = 2.0 * cod4_lo;

          const double* eb1 = (bev_hi >= 0.0) ? ebm_u_hi : ebm_u_lo;
          const double* eb2 = (bev_lo >= 0.0) ? ebm_u_hi : ebm_u_lo;
          const double* ob1 = (bod_hi >= 0.0) ? obm_u_hi : obm_u_lo;
          const double* ob2 = (bod_lo >= 0.0) ? obm_u_hi : obm_u_lo;

          const double* eb3_1 = (bev3_hi >= 0.0) ? ebm_u_hi : ebm_u_lo;
          const double* eb3_2 = (bev3_lo >= 0.0) ? ebm_u_hi : ebm_u_lo;
          const double* ob3_1 = (bod3_hi >= 0.0) ? obm_u_hi : obm_u_lo;
          const double* ob3_2 = (bod3_lo >= 0.0) ? obm_u_hi : obm_u_lo;

          const double* ec1 = (cev_hi >= 0.0) ? eCm_u_hi : eCm_u_lo;
          const double* ec2 = (cev_lo >= 0.0) ? eCm_u_hi : eCm_u_lo;
          const double* oc1 = (cod_hi >= 0.0) ? oCm_u_hi : oCm_u_lo;
          const double* oc2 = (cod_lo >= 0.0) ? oCm_u_hi : oCm_u_lo;

          const double* ec4_1 = (cev4_hi >= 0.0) ? eCm_u_hi : eCm_u_lo;
          const double* ec4_2 = (cev4_lo >= 0.0) ? eCm_u_hi : eCm_u_lo;
          const double* oc4_1 = (cod4_hi >= 0.0) ? oCm_u_hi : oCm_u_lo;
          const double* oc4_2 = (cod4_lo >= 0.0) ? oCm_u_hi : oCm_u_lo;

          const double* a3_src = (s3_hi >= 0.0) ? cell.A0_hi : cell.A0_lo;
          const double* a4_src = (s4_hi >= 0.0) ? cell.A0_hi : cell.A0_lo;

          for (int m = 0; m < K_u; ++m) {
            pb.P2_hi[m] += s2_hi * cell.A0_hi[m]
                         + std::max(bev_hi * eb1[m], bev_lo * eb2[m])
                         + std::max(bod_hi * ob1[m], bod_lo * ob2[m])
                         + 2.0 * eCm_u_hi[m];
            pb.P3_hi[m] += s3_hi * a3_src[m]
                         + std::max(bev3_hi * eb3_1[m], bev3_lo * eb3_2[m])
                         + std::max(bod3_hi * ob3_1[m], bod3_lo * ob3_2[m])
                         + std::max(cev_hi * ec1[m], cev_lo * ec2[m])
                         + std::max(cod_hi * oc1[m], cod_lo * oc2[m]);
            pb.P4_hi[m] += s4_hi * a4_src[m]
                         + std::max(cev4_hi * ec4_1[m], cev4_lo * ec4_2[m])
                         + std::max(cod4_hi * oc4_1[m], cod4_lo * oc4_2[m]);
          }

          if (g.du > 0.0 || g.has_nu) {
            double s2_lo_nn = std::max(0.0, s2_lo);
            if (g.du > 0.0) {
              acc_signed_nonneg_up(cell.Au_lo, cell.Au_hi, true, s2_lo_nn, s2_hi, pb.du2_hi, pb.du2_nlo);
              mul_iv_up(bev_lo, bev_hi, ebu_u_nlo, ebu_u_hi, pb.du2_hi, pb.du2_nlo);
              mul_iv_up(bod_lo, bod_hi, obu_u_nlo, obu_u_hi, pb.du2_hi, pb.du2_nlo);

              mul_iv_up(s3_lo, s3_hi, -cell.Au_lo, cell.Au_hi, pb.du3_hi, pb.du3_nlo);
              mul_iv_up(bev3_lo, bev3_hi, ebu_u_nlo, ebu_u_hi, pb.du3_hi, pb.du3_nlo);
              mul_iv_up(bod3_lo, bod3_hi, obu_u_nlo, obu_u_hi, pb.du3_hi, pb.du3_nlo);
              mul_iv_up(cev_lo, cev_hi, eCu_u_nlo, eCu_u_hi, pb.du3_hi, pb.du3_nlo);
              mul_iv_up(cod_lo, cod_hi, oCu_u_nlo, oCu_u_hi, pb.du3_hi, pb.du3_nlo);

              mul_iv_up(s4_lo, s4_hi, -cell.Au_lo, cell.Au_hi, pb.du4_hi, pb.du4_nlo);
              mul_iv_up(cev4_lo, cev4_hi, eCu_u_nlo, eCu_u_hi, pb.du4_hi, pb.du4_nlo);
              mul_iv_up(cod4_lo, cod4_hi, oCu_u_nlo, oCu_u_hi, pb.du4_hi, pb.du4_nlo);
            }
            if (g.has_nu) {
              acc_signed_nonneg_up(cell.An_lo, cell.An_hi, true, s2_lo_nn, s2_hi, pb.dn2_hi, pb.dn2_nlo);
              mul_iv_up(bev_lo, bev_hi, ebn_u_nlo, ebn_u_hi, pb.dn2_hi, pb.dn2_nlo);
              mul_iv_up(bod_lo, bod_hi, obn_u_nlo, obn_u_hi, pb.dn2_hi, pb.dn2_nlo);

              mul_iv_up(s3_lo, s3_hi, -cell.An_lo, cell.An_hi, pb.dn3_hi, pb.dn3_nlo);
              mul_iv_up(bev3_lo, bev3_hi, ebn_u_nlo, ebn_u_hi, pb.dn3_hi, pb.dn3_nlo);
              mul_iv_up(bod3_lo, bod3_hi, obn_u_nlo, obn_u_hi, pb.dn3_hi, pb.dn3_nlo);
              mul_iv_up(cev_lo, cev_hi, eCn_u_nlo, eCn_u_hi, pb.dn3_hi, pb.dn3_nlo);
              mul_iv_up(cod_lo, cod_hi, oCn_u_nlo, oCn_u_hi, pb.dn3_hi, pb.dn3_nlo);

              mul_iv_up(s4_lo, s4_hi, -cell.An_lo, cell.An_hi, pb.dn4_hi, pb.dn4_nlo);
              mul_iv_up(cev4_lo, cev4_hi, eCn_u_nlo, eCn_u_hi, pb.dn4_hi, pb.dn4_nlo);
              mul_iv_up(cod4_lo, cod4_hi, oCn_u_nlo, oCn_u_hi, pb.dn4_hi, pb.dn4_nlo);
            }
          }
        }

        auto* d_grp = &grp_acc[d * n_grp];
        for (size_t oi = oi_fast; oi < n_oct; ++oi) {
          double oct_alw_lo = std::numeric_limits<double>::infinity(), oct_alw_hi = 0.0;
          double oct_bew_lo = std::numeric_limits<double>::infinity(), oct_bew_hi = -std::numeric_limits<double>::infinity();
          double oct_bow_lo = std::numeric_limits<double>::infinity(), oct_bow_hi = -std::numeric_limits<double>::infinity();
          double oct_grw_lo = std::numeric_limits<double>::infinity(), oct_grw_hi = -std::numeric_limits<double>::infinity();
          double oct_gow_lo = std::numeric_limits<double>::infinity(), oct_gow_hi = -std::numeric_limits<double>::infinity();

          const size_t g_beg = oct_grp_beg[oi], g_end = oct_grp_end[oi];
          for (size_t gi = g_beg; gi < g_end; ++gi) {
            const ShellGroup& sg = grps[gi];
            const double r_ref = sg.r_ref;
            double ru1p = r_ref * u1_p, ru1m = r_ref * u1_m;
            double rc2p = r_ref * (r_ref * c2_p), rc2m = r_ref * (r_ref * c2_m);

            double inv_lp_lo, inv_lp_hi, im1_p_lo, im1_p_hi, alp_lo, alp_hi;
            double inv_lm_lo, inv_lm_hi, im1_m_lo, im1_m_hi, alm_lo, alm_hi;
            if (abs_d(ru1p) <= 0.12 && abs_d(rc2p) <= 0.12 && is_finite_d(ru1p) && is_finite_d(rc2p)) {
              double mu_p = 1.0 - ru1p + 1.5 * (ru1p * ru1p) - 0.5 * rc2p;
              if (mu_p < 0.5) mu_p = 0.5; else if (mu_p > 1.5) mu_p = 1.5;
              fast_inv_lam_coeffs_up(mu_p, neg1, inv_lp_lo, inv_lp_hi, im1_p_lo, im1_p_hi, alp_lo, alp_hi);
            } else {
              double arg_p = 1.0 + r_ref * (two_u1_p + r_ref * c2_p);
              if (arg_p >= 0.45 && arg_p <= 4.0 && is_finite_d(arg_p)) {
                double mu_p = fast_rsqrt_clamped_mu(arg_p);
                fast_inv_lam_coeffs_up(mu_p, neg1, inv_lp_lo, inv_lp_hi, im1_p_lo, im1_p_hi, alp_lo, alp_hi);
              } else {
                double lam_p = (arg_p > 0.0025) ? hw_sqrt_approx(arg_p) : 0.05;
                if (!(lam_p >= 0.05 && is_finite_d(lam_p))) lam_p = 1.0;
                fast_amgm_coeffs_up(lam_p, neg1, inv_lp_lo, inv_lp_hi, im1_p_lo, im1_p_hi, alp_lo, alp_hi);
              }
            }
            if (abs_d(ru1m) <= 0.12 && abs_d(rc2m) <= 0.12 && is_finite_d(ru1m) && is_finite_d(rc2m)) {
              double mu_m = 1.0 - ru1m + 1.5 * (ru1m * ru1m) - 0.5 * rc2m;
              if (mu_m < 0.5) mu_m = 0.5; else if (mu_m > 1.5) mu_m = 1.5;
              fast_inv_lam_coeffs_up(mu_m, neg1, inv_lm_lo, inv_lm_hi, im1_m_lo, im1_m_hi, alm_lo, alm_hi);
            } else {
              double arg_m = 1.0 + r_ref * (two_u1_m + r_ref * c2_m);
              if (arg_m >= 0.45 && arg_m <= 4.0 && is_finite_d(arg_m)) {
                double mu_m = fast_rsqrt_clamped_mu(arg_m);
                fast_inv_lam_coeffs_up(mu_m, neg1, inv_lm_lo, inv_lm_hi, im1_m_lo, im1_m_hi, alm_lo, alm_hi);
              } else {
                double lam_m = (arg_m > 0.0025) ? hw_sqrt_approx(arg_m) : 0.05;
                if (!(lam_m >= 0.05 && is_finite_d(lam_m))) lam_m = 1.0;
                fast_amgm_coeffs_up(lam_m, neg1, inv_lm_lo, inv_lm_hi, im1_m_lo, im1_m_hi, alm_lo, alm_hi);
              }
            }

            double al_hi = alp_hi + alm_hi;
            double al_lo = std::max(0.0, -((-alp_lo) + (-alm_lo)));
            double be_hi = 2.0 * (im1_p_hi + im1_m_hi), be_lo = -2.0 * ((-im1_p_lo) + (-im1_m_lo));
            double bo_hi = 2.0 * (im1_p_hi + (-im1_m_lo)), bo_lo = -2.0 * ((-im1_p_lo) + im1_m_hi);
            double ge_hi = inv_lp_hi + inv_lm_hi, ge_lo = -((-inv_lp_lo) + (-inv_lm_lo));
            double go_hi = inv_lp_hi + (-inv_lm_lo), go_lo = -((-inv_lp_lo) + inv_lm_hi);

            const double* eb1 = (be_hi >= 0.0) ? ebm_u_hi : ebm_u_lo;
            const double* eb2 = (be_lo >= 0.0) ? ebm_u_hi : ebm_u_lo;
            const double* ob1 = (bo_hi >= 0.0) ? obm_u_hi : obm_u_lo;
            const double* ob2 = (bo_lo >= 0.0) ? obm_u_hi : obm_u_lo;
            const double* ec1 = (ge_hi >= 0.0) ? eCm_u_hi : eCm_u_lo;
            const double* ec2 = (ge_lo >= 0.0) ? eCm_u_hi : eCm_u_lo;
            const double* oc1 = (go_hi >= 0.0) ? oCm_u_hi : oCm_u_lo;
            const double* oc2 = (go_lo >= 0.0) ? oCm_u_hi : oCm_u_lo;

            GrpAcc& ga = d_grp[gi];
#ifdef __SSE2__
            if ((K_u & 1) == 0) {
              __m128d v_al = _mm_set1_pd(al_hi);
              __m128d v_beh = _mm_set1_pd(be_hi), v_bel = _mm_set1_pd(be_lo);
              __m128d v_boh = _mm_set1_pd(bo_hi), v_bol = _mm_set1_pd(bo_lo);
              __m128d v_geh = _mm_set1_pd(ge_hi), v_gel = _mm_set1_pd(ge_lo);
              __m128d v_goh = _mm_set1_pd(go_hi), v_gol = _mm_set1_pd(go_lo);
              for (int m = 0; m < K_u; m += 2) {
                _mm_storeu_pd(&ga.G0[m], _mm_add_pd(_mm_loadu_pd(&ga.G0[m]), _mm_mul_pd(v_al, _mm_loadu_pd(&cell.A0_hi[m]))));
                __m128d t1 = _mm_max_pd(_mm_mul_pd(v_beh, _mm_loadu_pd(&eb1[m])), _mm_mul_pd(v_bel, _mm_loadu_pd(&eb2[m])));
                __m128d t2 = _mm_max_pd(_mm_mul_pd(v_boh, _mm_loadu_pd(&ob1[m])), _mm_mul_pd(v_bol, _mm_loadu_pd(&ob2[m])));
                _mm_storeu_pd(&ga.G1[m], _mm_add_pd(_mm_loadu_pd(&ga.G1[m]), _mm_add_pd(t1, t2)));
                __m128d t3 = _mm_max_pd(_mm_mul_pd(v_geh, _mm_loadu_pd(&ec1[m])), _mm_mul_pd(v_gel, _mm_loadu_pd(&ec2[m])));
                __m128d t4 = _mm_max_pd(_mm_mul_pd(v_goh, _mm_loadu_pd(&oc1[m])), _mm_mul_pd(v_gol, _mm_loadu_pd(&oc2[m])));
                _mm_storeu_pd(&ga.G2[m], _mm_add_pd(_mm_loadu_pd(&ga.G2[m]), _mm_add_pd(t3, t4)));
              }
            } else
#endif
            {
              for (int m = 0; m < K_u; ++m) {
                ga.G0[m] += al_hi * cell.A0_hi[m];
                ga.G1[m] += std::max(be_hi * eb1[m], be_lo * eb2[m]) + std::max(bo_hi * ob1[m], bo_lo * ob2[m]);
                ga.G2[m] += std::max(ge_hi * ec1[m], ge_lo * ec2[m]) + std::max(go_hi * oc1[m], go_lo * oc2[m]);
              }
            }

            if (g.du > 0.0 || g.has_nu) {
              double alw_hi = al_hi * sg.iwh_max;
              double alw_lo = -((neg1 * al_lo) * sg.iwl_min);
              if (alw_lo < oct_alw_lo) oct_alw_lo = alw_lo;
              if (alw_hi > oct_alw_hi) oct_alw_hi = alw_hi;

              double bew_hi = be_hi * (be_hi >= 0.0 ? sg.rwh_max : sg.rwl_min);
              double nbe_lo = -be_lo;
              double bew_lo = -(nbe_lo * (nbe_lo >= 0.0 ? sg.rwh_max : sg.rwl_min));
              if (bew_lo < oct_bew_lo) oct_bew_lo = bew_lo;
              if (bew_hi > oct_bew_hi) oct_bew_hi = bew_hi;

              double bow_hi = bo_hi * (bo_hi >= 0.0 ? sg.rwh_max : sg.rwl_min);
              double nbo_lo = -bo_lo;
              double bow_lo = -(nbo_lo * (nbo_lo >= 0.0 ? sg.rwh_max : sg.rwl_min));
              if (bow_lo < oct_bow_lo) oct_bow_lo = bow_lo;
              if (bow_hi > oct_bow_hi) oct_bow_hi = bow_hi;

              double ngo_lo = -go_lo;
              double gow_hi = go_hi * (go_hi >= 0.0 ? sg.r2wh_max : sg.r2wl_min);
              double gow_lo = -(ngo_lo * (ngo_lo >= 0.0 ? sg.r2wh_max : sg.r2wl_min));
              if (gow_lo < oct_gow_lo) oct_gow_lo = gow_lo;
              if (gow_hi > oct_gow_hi) oct_gow_hi = gow_hi;

              double gr_hi = ge_hi + 2.0 * neg1, gr_lo = -(2.0 * (-neg1) + (-ge_lo));
              double grw_hi = gr_hi * (gr_hi >= 0.0 ? sg.r2wh_max : sg.r2wl_min);
              double ngr_lo = -gr_lo;
              double grw_lo = -(ngr_lo * (ngr_lo >= 0.0 ? sg.r2wh_max : sg.r2wl_min));
              if (grw_lo < oct_grw_lo) oct_grw_lo = grw_lo;
              if (grw_hi > oct_grw_hi) oct_grw_hi = grw_hi;
            }
          }

          OctDerivAcc& oa = oct_acc[d * n_oct + oi];
          if (g.du > 0.0) {
            acc_signed_nonneg_up(cell.Au_lo, cell.Au_hi, true, oct_alw_lo, oct_alw_hi, oa.du_w_hi, oa.du_w_nlo);
            mul_iv_up(oct_bew_lo, oct_bew_hi, ebu_u_nlo, ebu_u_hi, oa.du_w_hi, oa.du_w_nlo);
            mul_iv_up(oct_bow_lo, oct_bow_hi, obu_u_nlo, obu_u_hi, oa.du_w_hi, oa.du_w_nlo);
            mul_iv_up(oct_grw_lo, oct_grw_hi, eCu_u_nlo, eCu_u_hi, oa.du_w_hi, oa.du_w_nlo);
            mul_iv_up(oct_gow_lo, oct_gow_hi, oCu_u_nlo, oCu_u_hi, oa.du_w_hi, oa.du_w_nlo);
          }
          if (g.has_nu) {
            acc_signed_nonneg_up(cell.An_lo, cell.An_hi, true, oct_alw_lo, oct_alw_hi, oa.dn_w_hi, oa.dn_w_nlo);
            mul_iv_up(oct_bew_lo, oct_bew_hi, ebn_u_nlo, ebn_u_hi, oa.dn_w_hi, oa.dn_w_nlo);
            mul_iv_up(oct_bow_lo, oct_bow_hi, obn_u_nlo, obn_u_hi, oa.dn_w_hi, oa.dn_w_nlo);
            mul_iv_up(oct_grw_lo, oct_grw_hi, eCn_u_nlo, eCn_u_hi, oa.dn_w_hi, oa.dn_w_nlo);
            mul_iv_up(oct_gow_lo, oct_gow_hi, oCn_u_nlo, oCn_u_hi, oa.dn_w_hi, oa.dn_w_nlo);
          }
        }
      }
    }

    for (size_t d = 0; d < D; ++d) {
      const DirPrep& p = dp[d];
      for (size_t oi = n_oct; oi-- > 0; ) {
        if (oi + 1 < n_oct) {
          PolyBucket& dst = poly_acc[d * n_oct + oi];
          const PolyBucket& src = poly_acc[d * n_oct + oi + 1];
          for (int m = 0; m < K_u; ++m) {
            dst.P2_hi[m] += src.P2_hi[m];
            dst.P3_hi[m] += src.P3_hi[m];
            dst.P4_hi[m] += src.P4_hi[m];
          }
          dst.du2_hi += src.du2_hi; dst.du2_nlo += src.du2_nlo;
          dst.du3_hi += src.du3_hi; dst.du3_nlo += src.du3_nlo;
          dst.du4_hi += src.du4_hi; dst.du4_nlo += src.du4_nlo;
          dst.dn2_hi += src.dn2_hi; dst.dn2_nlo += src.dn2_nlo;
          dst.dn3_hi += src.dn3_hi; dst.dn3_nlo += src.dn3_nlo;
          dst.dn4_hi += src.dn4_hi; dst.dn4_nlo += src.dn4_nlo;
        }
      }

      for (size_t oi = 0; oi < n_oct; ++oi) {
        const OctDerivAcc& oa = oct_acc[d * n_oct + oi];
        const PolyBucket& pb = poly_acc[d * n_oct + oi];
        const size_t g_beg = oct_grp_beg[oi], g_end = oct_grp_end[oi];
        for (size_t gi = g_beg; gi < g_end; ++gi) {
          const ShellGroup& sg = grps[gi];
          const GrpAcc& ga = grp_acc[d * n_grp + gi];
          for (size_t s = sg.s_beg; s < sg.s_end; ++s) {
            double rv = r_val[s], r2h = r2_hi[s], r2l = r2_lo[s], r3h = r3_hi[s], r3l = r3_lo[s], r4h = r4_hi[s], r4l = r4_lo[s], w_s = ws[s];
            double max_U0 = 0.0;
            for (int m = 0; m < K_u; ++m) {
              double g2_term = (ga.G2[m] >= 0.0) ? (r2h * ga.G2[m]) : (r2l * ga.G2[m]);
              double u0_val = ga.G0[m] + rv * ga.G1[m] + g2_term;
              double p2_term = (pb.P2_hi[m] >= 0.0) ? (r2h * pb.P2_hi[m]) : (r2l * pb.P2_hi[m]);
              double p3_term = (pb.P3_hi[m] >= 0.0) ? (r3h * pb.P3_hi[m]) : (r3l * pb.P3_hi[m]);
              double p4_term = (pb.P4_hi[m] >= 0.0) ? (r4h * pb.P4_hi[m]) : (r4l * pb.P4_hi[m]);
              double val = u0_val + p2_term + p3_term + p4_term;
              if (val > max_U0) max_U0 = val;
            }
            double ub = max_U0 + g.tail_coeff * (r2h * p.norm2_hi);
            if (g.du > 0.0) {
              double d_du_hi = 0.0, d_du_nlo = 0.0;
              mul_iv_up(w_s, w_s, oa.du_w_nlo, oa.du_w_hi, d_du_hi, d_du_nlo);
              mul_iv_up(r2l, r2h, pb.du2_nlo, pb.du2_hi, d_du_hi, d_du_nlo);
              mul_iv_up(r3l, r3h, pb.du3_nlo, pb.du3_hi, d_du_hi, d_du_nlo);
              mul_iv_up(r4l, r4h, pb.du4_nlo, pb.du4_hi, d_du_hi, d_du_nlo);
              mul_iv_up(r2l, r2h, p.gu_base_nlo, p.gu_base_hi, d_du_hi, d_du_nlo);
              double tot_du = std::max(d_du_hi, d_du_nlo);
              ub += g.du * tot_du;
            }
            if (g.has_nu) {
              double d_dn_hi = 0.0, d_dn_nlo = 0.0;
              mul_iv_up(w_s, w_s, oa.dn_w_nlo, oa.dn_w_hi, d_dn_hi, d_dn_nlo);
              mul_iv_up(r2l, r2h, pb.dn2_nlo, pb.dn2_hi, d_dn_hi, d_dn_nlo);
              mul_iv_up(r3l, r3h, pb.dn3_nlo, pb.dn3_hi, d_dn_hi, d_dn_nlo);
              mul_iv_up(r4l, r4h, pb.dn4_nlo, pb.dn4_hi, d_dn_hi, d_dn_nlo);
              mul_iv_up(r2l, r2h, p.gn_base_nlo, p.gn_base_hi, d_dn_hi, d_dn_nlo);
              double tot_dn = std::max(d_dn_hi, d_dn_nlo);
              ub += g.dnu * tot_dn;
            }
            out_flat[(dbase + d) * n_sh + s] = ub;
          }
        }
      }
    }
  }
}

struct PtKey4 {
  uint64_t b[4];
  bool operator==(const PtKey4& o) const noexcept {
    return b[0] == o.b[0] && b[1] == o.b[1] && b[2] == o.b[2] && b[3] == o.b[3];
  }
};
struct PtKey4Hash {
  size_t operator()(const PtKey4& k) const noexcept {
    uint64_t h = k.b[0] * 0x9e3779b97f4a7c15ULL;
    h ^= k.b[1] + 0x9e3779b97f4a7c15ULL + (h << 6) + (h >> 2);
    h ^= k.b[2] + 0x9e3779b97f4a7c15ULL + (h << 6) + (h >> 2);
    h ^= k.b[3] + 0x9e3779b97f4a7c15ULL + (h << 6) + (h >> 2);
    return static_cast<size_t>(h);
  }
};
struct CachedRem {
  double ub[3] = {
    std::numeric_limits<double>::infinity(),
    std::numeric_limits<double>::infinity(),
    std::numeric_limits<double>::infinity()
  };
  uint8_t mask = 0;
};
static inline PtKey4 make_pt_key(const double w[4]) noexcept {
  PtKey4 k;
  for (int j = 0; j < 4; ++j) {
    double z = (w[j] == 0.0) ? 0.0 : w[j];
    std::memcpy(&k.b[j], &z, sizeof(uint64_t));
  }
  return k;
}

static void certify_bulk_and_ray_slab(const RowSpec& row, double ul, double uh, I nu_a, I nu_b,
                                      double s0_min, double s_bulk, double slab_slack,
                                      const std::vector<OriginSlabOut>& ori_slabs,
                                      RaySlabOut& ray_out, BulkSlabOut& bulk_out,
                                      std::atomic<bool>& refuted_flag, std::string& refute_msg, std::mutex& msg_mtx) {
  require_fe_upward();
  double slab_w = sub_up(uh, ul);
  double want_sub_w = (slab_slack < 0.0042 || (row.b_t.h > 0.20 && ul >= 0.625 && uh <= 1.625) || (row.mug_t.h < 0.08 && uh <= 1.625)) ? (1.0 / 64.0)
                    : ((slab_slack < 0.0075 || (row.b_t.h > 0.0 && ul >= 0.125 && uh <= 2.00) || row.mug_t.h < 0.18) ? (1.0 / 32.0)
                    : ((slab_slack < 0.020) ? (1.0 / 16.0) : 0.125));
  auto split_and_merge = [&]() {
    double um = 0.5 * (ul + uh);
    RaySlabOut r1, r2;
    BulkSlabOut b1, b2;
    certify_bulk_and_ray_slab(row, ul, um, nu_a, nu_b, s0_min, s_bulk, slab_slack,
                              ori_slabs, r1, b1, refuted_flag, refute_msg, msg_mtx);
    if (refuted_flag.load(std::memory_order_relaxed)) { ray_out = std::move(r1); bulk_out = std::move(b1); return; }
    certify_bulk_and_ray_slab(row, um, uh, nu_a, nu_b, s0_min, s_bulk, slab_slack,
                              ori_slabs, r2, b2, refuted_flag, refute_msg, msg_mtx);
    ray_out = std::move(r1);
    ray_out.ul = ul; ray_out.uh = uh;
    ray_out.total_boxes += r2.total_boxes;
    ray_out.open_boxes += r2.open_boxes;
    ray_out.worst_margin = std::max(ray_out.worst_margin, r2.worst_margin);
    bulk_out = std::move(b1);
    bulk_out.ul = ul; bulk_out.uh = uh;
    bulk_out.closed_ext += b2.closed_ext;
    bulk_out.closed_ori += b2.closed_ori;
    for (int li = 0; li < 3; ++li) bulk_out.closed_amgm[li] += b2.closed_amgm[li];
    bulk_out.total_boxes += b2.total_boxes;
    bulk_out.open_boxes += b2.open_boxes;
    bulk_out.worst_margin = std::max(bulk_out.worst_margin, b2.worst_margin);
  };
  if (slab_w > want_sub_w + 1e-12) {
    split_and_merge();
    return;
  }
  double s0_val_min = std::numeric_limits<double>::infinity();
  double B_cub_max = 0.0;
  BlockPair M_hull{};
  bool first_os = true;
  for (const auto& os : ori_slabs) {
    if (os.uh > ul && os.ul < uh) {
      s0_val_min = std::min(s0_val_min, os.s0_valid_lo);
      B_cub_max = std::max(B_cub_max, os.B_cub_hi);
      if (first_os) {
        M_hull = os.M;
        first_os = false;
      } else {
        auto hull_iv = [](I a, I b) { return I(std::min(a.l, b.l), std::max(a.h, b.h)); };
        M_hull.re.a00 = hull_iv(M_hull.re.a00, os.M.re.a00);
        M_hull.re.a01 = hull_iv(M_hull.re.a01, os.M.re.a01);
        M_hull.re.a11 = hull_iv(M_hull.re.a11, os.M.re.a11);
        M_hull.im.a00 = hull_iv(M_hull.im.a00, os.M.im.a00);
        M_hull.im.a01 = hull_iv(M_hull.im.a01, os.M.im.a01);
        M_hull.im.a11 = hull_iv(M_hull.im.a11, os.M.im.a11);
      }
    }
  }
  check_true(!first_os && s0_val_min < std::numeric_limits<double>::infinity(), "Missing ori_slab on sub-slab");
  int grid_tier = (slab_slack <= 0.0075 || (row.b_t.h > 0.0 && ul >= 0.375 && uh <= 1.75) || row.mug_t.h < 0.18) ? 2
                : ((slab_slack <= 0.035 || ul < 1.75 || row.mug_t.h < 0.25) ? 1 : 0);
  std::array<AmgmGrid, 3> grids;
  build_amgm_hierarchy(row, ul, uh, nu_a, nu_b, grid_tier, grids);

  auto ensure_batch_cached = [&](std::unordered_map<PtKey4, CachedRem, PtKey4Hash>& cache,
                                 int li, const std::vector<std::array<double, 4>>& cand_pts) {
    std::vector<std::array<double, 4>> miss_pts;
    std::vector<PtKey4> miss_keys;
    miss_pts.reserve(cand_pts.size());
    miss_keys.reserve(cand_pts.size());
    for (const auto& w : cand_pts) {
      PtKey4 k = make_pt_key(w.data());
      auto& ent = cache[k];
      uint8_t bit = static_cast<uint8_t>(1u << li);
      if ((ent.mask & bit) == 0) {
        ent.mask |= bit;
        miss_pts.push_back(w);
        miss_keys.push_back(k);
      }
    }
    if (!miss_pts.empty()) {
      std::vector<double> ubs(miss_pts.size());
      eval_batch_amgm_ub(grids[static_cast<size_t>(li)], miss_pts.data(), miss_pts.size(), ubs.data());
      for (size_t i = 0; i < miss_pts.size(); ++i) {
        cache[miss_keys[i]].ub[li] = ubs[i];
      }
    }
  };

  // --- Part D: 3D Ray-Convexity Cube Shells ---
  ray_out.ul = ul;
  ray_out.uh = uh;
  if (slab_slack > 0.024) {
    ray_out.eta_num = 1; ray_out.eta_den = 64; ray_out.rho_num = 5; ray_out.rho_den = 4;
  } else if (slab_slack > 0.0095) {
    ray_out.eta_num = 1; ray_out.eta_den = 256; ray_out.rho_num = 9; ray_out.rho_den = 8;
  } else if (slab_slack > 0.0052) {
    ray_out.eta_num = 1; ray_out.eta_den = 512; ray_out.rho_num = 12; ray_out.rho_den = 11;
  } else if (slab_slack > 0.0038) {
    ray_out.eta_num = 1; ray_out.eta_den = 1024; ray_out.rho_num = 17; ray_out.rho_den = 16;
  } else if (slab_slack > 0.0024) {
    ray_out.eta_num = 1; ray_out.eta_den = 2048; ray_out.rho_num = 24; ray_out.rho_den = 23;
  } else {
    ray_out.eta_num = 1; ray_out.eta_den = 4096; ray_out.rho_num = 33; ray_out.rho_den = 32;
  }
  I eta_iv = rat_i64(ray_out.eta_num, ray_out.eta_den);
  I one_minus_eta = I(1.0) - eta_iv;
  I rho_iv = rat_i64(ray_out.rho_num, ray_out.rho_den);
  I b_ray_iv = row.b_t / rho_iv;

  double r0 = 0.25 * s0_min;  // exact power of 2 == 0.25 * s0_min (leaves >=50% Part C Taylor slack on D1 corners!)
  check_true(mul_up(2.0, r0) <= s0_min, "2 * r0 > s0_min");
  ray_out.radii.clear();
  double rho_dn = div_dn(static_cast<double>(ray_out.rho_num), static_cast<double>(ray_out.rho_den));
  if (r0 < s_bulk) {
    double cur = r0;
    ray_out.radii.push_back(cur);
    while (cur < s_bulk) {
      double next_r = trunc_mant20_dn(mul_dn(cur, rho_dn));
      if (next_r >= s_bulk) next_r = s_bulk;
      check_true(next_r > cur, "Stalled ray shell radius");
      ray_out.radii.push_back(next_r);
      cur = next_r;
    }
  } else {
    ray_out.radii.push_back(s_bulk);
    double step_r = trunc_mant20_dn(mul_dn(s_bulk, rho_dn));
    check_true(step_r > s_bulk, "Stalled ray shell step_r");
    ray_out.radii.push_back(step_r);
  }

  ray_out.total_boxes = 0;
  ray_out.open_boxes = 0;
  ray_out.worst_margin = -std::numeric_limits<double>::infinity();

  struct Box3D {
    double lo[4], hi[4];
    int fx;
    int act[3];
    int depth;
  };
  struct ClosedLeaf3D {
    double unit_lo[4], unit_hi[4];
    int fx;
    int act[3];
    int closed_li;
    int corner_dir_id[8];
    size_t pass_prefix = 0;
  };

  // Step D1: Solve Shell 0 (unit cube [-1, 1]^4 scaled by r0 = 2^{-k}) using batched BFS/stack chunks of 64 boxes!
  std::unordered_map<PtKey4, CachedRem, PtKey4Hash> sh0_cache;
  sh0_cache.reserve(8192);
  std::vector<ClosedLeaf3D> unit_leaves;
  std::unordered_map<PtKey4, int, PtKey4Hash> dir_map[3];
  std::vector<std::array<double, 4>> unit_dirs[3];

  double inv_r0 = 1.0 / r0;  // exact power of 2!
  std::vector<Box3D> st3;
  for (int fx = 0; fx < 4; ++fx) {
    for (int sgn : {-1, +1}) {
      if (fx == 2 && sgn < 0) continue;
      Box3D b;
      b.fx = fx;
      int ai = 0;
      for (int j = 0; j < 4; ++j) {
        if (j != fx) b.act[ai++] = j;
        if (j == fx) b.lo[j] = b.hi[j] = sgn * r0;
        else if (j == 2) { b.lo[j] = 0.0; b.hi[j] = r0; }
        else { b.lo[j] = -r0; b.hi[j] = r0; }
      }
      b.depth = 0;
      st3.push_back(b);
    }
  }

  while (!st3.empty()) {
    if (refuted_flag.load(std::memory_order_relaxed)) return;
    size_t B = std::min<size_t>(256, st3.size());
    std::vector<Box3D> batch(st3.end() - static_cast<ptrdiff_t>(B), st3.end());
    st3.resize(st3.size() - B);

    struct BInfo3 {
      BoxTargetBound tb;
      std::array<std::array<double, 4>, 8> corners;
      double Q1_lo[8];
      double Q2_lo[8];
      bool impossible = false;
      bool skip_amgm = false;
      int min_li = 0;
      int max_li = 0;
      bool closed = false;
      int closed_li = 0;
      double box_m = 0.0;
    };
    std::vector<BInfo3> info(B);
    for (size_t bi = 0; bi < B; ++bi) {
      const Box3D& b = batch[bi];
      BInfo3& inf = info[bi];
      inf.tb = make_box_target_bound(row, one_minus_eta, b_ray_iv, b.lo, b.hi);
      double dp_m = inf.tb.dp_max();
      inf.max_li = (dp_m > mul_up(0.040, inf.tb.smax)) ? 0
                 : ((dp_m > mul_up(0.0040, inf.tb.smax)) ? 1 : 2);
      inf.min_li = (b.depth >= 6 && inf.max_li == 2 && slab_slack < 0.010) ? 2
                 : ((b.depth >= 6 && inf.max_li >= 1 && slab_slack < 0.025) ? 1 : 0);
      for (int mask = 0; mask < 8; ++mask) {
        inf.corners[mask][b.fx] = b.lo[b.fx];
        for (int a = 0; a < 3; ++a) {
          int j = b.act[a];
          inf.corners[mask][j] = ((mask >> a) & 1) ? b.hi[j] : b.lo[j];
        }
        inf.Q2_lo[mask] = inf.tb.q2_pt(row, one_minus_eta, inf.corners[mask].data());
        inf.Q1_lo[mask] = inf.tb.two_branch ? inf.tb.q1_pt(row, one_minus_eta, inf.corners[mask].data()) : inf.Q2_lo[mask];
        if (inf.Q2_lo[mask] <= inf.tb.dp2 || (inf.tb.two_branch && inf.Q1_lo[mask] <= inf.tb.dp1)) inf.impossible = true;
      }
      if (!inf.impossible) {
        double max_dl1 = -std::numeric_limits<double>::infinity();
        double max_dl2 = -std::numeric_limits<double>::infinity();
        bool ok_tc = true;
        for (int mask = 0; mask < 8; ++mask) {
          double ub_tc = 0.0;
          if (!try_eval_part_c_taylor_ub(M_hull, B_cub_max, s0_val_min, inf.corners[mask].data(), ub_tc)) {
            ok_tc = false; break;
          }
          double dl2 = sub_up(ub_tc, inf.Q2_lo[mask]);
          double dl1 = inf.tb.two_branch ? sub_up(ub_tc, inf.Q1_lo[mask]) : dl2;
          if (dl1 > max_dl1) max_dl1 = dl1;
          if (dl2 > max_dl2) max_dl2 = dl2;
          if (dl1 >= 0.0 || dl2 >= 0.0) { ok_tc = false; break; }
        }
        if (ok_tc) {
          double tot2 = add_up(max_dl2, inf.tb.dp2);
          double tot1 = inf.tb.two_branch ? add_up(max_dl1, inf.tb.dp1) : tot2;
          double tot = std::max(tot1, tot2);
          double tot_pad = std::max(add_up(max_dl2, mul_up(1.25, inf.tb.dp2)),
                                    inf.tb.two_branch ? add_up(max_dl1, mul_up(1.25, inf.tb.dp1)) : tot2);
          if (tot < 0.0 && (tot_pad < 0.0 || b.depth >= 15)) {
            inf.closed = true;
            double cm = -std::max(max_dl1, max_dl2);
            double li2_thr = (row.b_t.h > 0.0) ? 0.0013 : 0.0020;
            inf.closed_li = (cm > mul_up(0.007, inf.tb.smax)) ? 0 : ((cm > mul_up(li2_thr, inf.tb.smax)) ? 1 : 2);
            inf.box_m = tot;
          } else {
            inf.skip_amgm = true;
          }
        }
      }
    }

    for (int li = 0; li < 3; ++li) {
      std::vector<std::array<double, 4>> req;
      for (size_t bi = 0; bi < B; ++bi) {
        if (!info[bi].impossible && !info[bi].closed && !info[bi].skip_amgm && li >= info[bi].min_li && li <= info[bi].max_li) {
          for (int mask = 0; mask < 8; ++mask) req.push_back(info[bi].corners[mask]);
        }
      }
      if (req.empty()) continue;
      ensure_batch_cached(sh0_cache, li, req);
      for (size_t bi = 0; bi < B; ++bi) {
        BInfo3& inf = info[bi];
        if (inf.impossible || inf.closed || inf.skip_amgm || li < inf.min_li || li > inf.max_li) continue;
        double max_dl1 = -std::numeric_limits<double>::infinity();
        double max_dl2 = -std::numeric_limits<double>::infinity();
        bool raw_fail = false;
        for (int mask = 0; mask < 8; ++mask) {
          double rem_u = sh0_cache[make_pt_key(inf.corners[mask].data())].ub[li];
          double dl2 = sub_up(rem_u, inf.Q2_lo[mask]);
          double dl1 = inf.tb.two_branch ? sub_up(rem_u, inf.Q1_lo[mask]) : dl2;
          if (dl1 > max_dl1) max_dl1 = dl1;
          if (dl2 > max_dl2) max_dl2 = dl2;
          if (dl1 >= 0.0 || dl2 >= 0.0) { raw_fail = true; break; }
        }
        if (raw_fail) continue;
        double tot2 = add_up(max_dl2, inf.tb.dp2);
        double tot1 = inf.tb.two_branch ? add_up(max_dl1, inf.tb.dp1) : tot2;
        double tot = std::max(tot1, tot2);
        if (tot < 0.0) {
          inf.closed = true;
          inf.closed_li = li;
          inf.box_m = tot;
        } else if ((!inf.tb.two_branch || tot1 < 0.0 || max_dl1 < -0.5 * inf.tb.dp1) &&
                   (tot2 < 0.0 || max_dl2 < -0.5 * inf.tb.dp2)) {
          inf.max_li = li;  // stop escalating; split box!
        }
      }
    }

    for (size_t bi = 0; bi < B; ++bi) {
      const Box3D& b = batch[bi];
      const BInfo3& inf = info[bi];
      if (inf.closed) {
        ray_out.total_boxes += 1;
        if (inf.box_m > ray_out.worst_margin) ray_out.worst_margin = inf.box_m;
        ClosedLeaf3D lf;
        lf.fx = b.fx;
        for (int a = 0; a < 3; ++a) lf.act[a] = b.act[a];
        for (int j = 0; j < 4; ++j) { lf.unit_lo[j] = b.lo[j] * inv_r0; lf.unit_hi[j] = b.hi[j] * inv_r0; }
        lf.closed_li = inf.closed_li;
        for (int mask = 0; mask < 8; ++mask) {
          std::array<double, 4> udir;
          for (int j = 0; j < 4; ++j) udir[j] = inf.corners[mask][j] * inv_r0;
          PtKey4 uk = make_pt_key(udir.data());
          auto it = dir_map[inf.closed_li].find(uk);
          if (it == dir_map[inf.closed_li].end()) {
            int nid = static_cast<int>(unit_dirs[inf.closed_li].size());
            dir_map[inf.closed_li][uk] = nid;
            unit_dirs[inf.closed_li].push_back(udir);
            lf.corner_dir_id[mask] = nid;
          } else {
            lf.corner_dir_id[mask] = it->second;
          }
        }
        unit_leaves.push_back(lf);
        continue;
      }
      if (b.depth >= 22 && slab_w > (1.0 / 256.0) + 1e-12) {
        split_and_merge();
        return;
      }
      if (b.depth >= 30) {
        ray_out.open_boxes += 1;
        continue;
      }
      double mu_m = inf.tb.mu_min();
      double D00_hi = std::max(1e-12, (one_minus_eta * (row.C00 - I(mu_m))).h);
      double D11_hi = std::max(1e-12, (one_minus_eta * (row.C11 - I(mu_m))).h);
      int best_a = 0;
      double best_sc = -1.0;
      for (int a = 0; a < 3; ++a) {
        int j = b.act[a];
        double wj = sub_up(b.hi[j], b.lo[j]);
        double dj = ((j & 1) == 0) ? D00_hi : D11_hi;
        double sc = dj * wj * wj;
        if (sc > best_sc) { best_sc = sc; best_a = a; }
      }
      int sj = b.act[best_a];
      double mid = 0.5 * (b.lo[sj] + b.hi[sj]);
      if (!(b.lo[sj] < mid && mid < b.hi[sj])) { ray_out.open_boxes += 1; continue; }
      Box3D b1 = b, b2 = b;
      b1.hi[sj] = mid; b2.lo[sj] = mid;
      b1.depth = b2.depth = b.depth + 1;
      st3.push_back(b2);
      st3.push_back(b1);
    }
  }

  // Step D2: Evaluate ALL remaining shells sh = 1 .. M-1 in batched passes over g0, g1, g2,
  // escalating coarse leaves and bisecting any failing unit-cube leaves ONCE across all shells!
  size_t n_rem_sh = ray_out.radii.size() - 1;
  if (ray_out.open_boxes == 0 && n_rem_sh > 0) {
    // Advance pass_prefix on inner shells (||v||_2 <= s0_val_min) that close directly via Part C Taylor (Lemma 5.3(3)):
    auto advance_leaf_part_c = [&](ClosedLeaf3D& lf) {
      while (lf.pass_prefix < n_rem_sh) {
        double rm = ray_out.radii[1 + lf.pass_prefix];
        if (rm > s0_val_min) break;
        double lo[4], hi[4];
        for (int j = 0; j < 4; ++j) {
          lo[j] = lf.unit_lo[j] * rm;
          hi[j] = lf.unit_hi[j] * rm;
          check_true(mul_dn(lf.unit_lo[j], rm) == lo[j] && mul_dn(lf.unit_hi[j], rm) == hi[j],
                     "Non-exact unit_leaf * rm product in advance_leaf_part_c");
        }
        BoxTargetBound tb = make_box_target_bound(row, one_minus_eta, b_ray_iv, lo, hi);
        double max_dl1 = -std::numeric_limits<double>::infinity();
        double max_dl2 = -std::numeric_limits<double>::infinity();
        bool ok_tc = true;
        for (int mask = 0; mask < 8; ++mask) {
          double w[4]; w[lf.fx] = lo[lf.fx];
          for (int a = 0; a < 3; ++a) { int j = lf.act[a]; w[j] = ((mask >> a) & 1) ? hi[j] : lo[j]; }
          double ub_tc = 0.0;
          if (!try_eval_part_c_taylor_ub(M_hull, B_cub_max, s0_val_min, w, ub_tc)) { ok_tc = false; break; }
          double dl2 = sub_up(ub_tc, tb.q2_pt(row, one_minus_eta, w));
          double dl1 = tb.two_branch ? sub_up(ub_tc, tb.q1_pt(row, one_minus_eta, w)) : dl2;
          if (dl1 > max_dl1) max_dl1 = dl1;
          if (dl2 > max_dl2) max_dl2 = dl2;
          if (dl1 >= 0.0 || dl2 >= 0.0) { ok_tc = false; break; }
        }
        if (!ok_tc) break;
        double tot2 = add_up(max_dl2, tb.dp2);
        double tot1 = tb.two_branch ? add_up(max_dl1, tb.dp1) : tot2;
        double tot = std::max(tot1, tot2);
        if (!(tot < 0.0)) break;
        ray_out.total_boxes += 1;
        if (tot > ray_out.worst_margin) ray_out.worst_margin = tot;
        lf.pass_prefix += 1;
      }
    };
    size_t global_mp = n_rem_sh;
    for (auto& lf : unit_leaves) {
      advance_leaf_part_c(lf);
      if (lf.pass_prefix < global_mp) global_mp = lf.pass_prefix;
    }

    // 3ms pre-check on sampled tightest D1 directions (at inner & outer radii) before committing to eval_dirs_all_shells_ub:
    if (global_mp < n_rem_sh && slab_w > (1.0 / 256.0) + 1e-12) {
      const auto& pdirs = !unit_dirs[2].empty() ? unit_dirs[2]
                        : (!unit_dirs[1].empty() ? unit_dirs[1] : unit_dirs[0]);
      if (!pdirs.empty()) {
        double r_probes[2] = {
          std::min(s_bulk, std::max(ray_out.radii[1 + global_mp], mul_up(2.0, s0_val_min))),
          ray_out.radii.back()
        };
        size_t ndp = pdirs.size();
        size_t step = std::max<size_t>(1, ndp / 8);
        for (double r_probe : r_probes) {
          for (size_t di = 0; di < ndp; di += step) {
            double w[4];
            double n2 = 0.0;
            for (int j = 0; j < 4; ++j) { w[j] = pdirs[di][j] * r_probe; n2 = add_dn(n2, mul_dn(w[j], w[j])); }
            double mu_p = std::max((row.mu0_t - (row.b_t / rho_iv) * I(sqrt_dn_strict(n2))).h, row.mug_t.h);
            double ub_p = eval_point_amgm_ub(grids[2], w);
            double ub_tc = 0.0;
            if (try_eval_part_c_taylor_ub(M_hull, B_cub_max, s0_val_min, w, ub_tc) && ub_tc < ub_p) ub_p = ub_tc;
            if (ub_p >= eval_Q_lo_point(row, one_minus_eta, mu_p, w)) {
              split_and_merge();
              return;
            }
          }
        }
      }
    }

    std::vector<double> dir_ubs[3];
    std::vector<size_t> comp_from[3];
    for (int li = 0; li < 3; ++li) {
      size_t mp = global_mp;
      dir_ubs[li].assign(unit_dirs[li].size() * n_rem_sh, std::numeric_limits<double>::quiet_NaN());
      comp_from[li].assign(unit_dirs[li].size(), (mp < n_rem_sh) ? mp : n_rem_sh);
      if (!unit_dirs[li].empty() && mp < n_rem_sh) {
        std::vector<double> sub_ubs;
        eval_dirs_all_shells_ub(grids[static_cast<size_t>(li)], unit_dirs[li].data(), unit_dirs[li].size(),
                                ray_out.radii, 1 + mp, sub_ubs, (li == 2) ? 1.04 : 1.12);
        size_t sub_sh = n_rem_sh - mp;
        for (size_t di = 0; di < unit_dirs[li].size(); ++di) {
          for (size_t k = 0; k < sub_sh; ++k) {
            dir_ubs[li][di * n_rem_sh + mp + k] = sub_ubs[di * sub_sh + k];
          }
        }
      }
    }

    std::vector<uint8_t> g2_exact_done(dir_ubs[2].size(), 0);
    auto check_leaf_all_shells = [&](ClosedLeaf3D& lf, bool& raw_corner_fail, bool& want_escalate) -> bool {
      raw_corner_fail = false;
      want_escalate = false;
      for (size_t s = lf.pass_prefix; s < n_rem_sh; ++s) {
        double rm = ray_out.radii[1 + s];
        double lo[4], hi[4];
        for (int j = 0; j < 4; ++j) {
          lo[j] = lf.unit_lo[j] * rm;
          hi[j] = lf.unit_hi[j] * rm;
          check_true(mul_dn(lf.unit_lo[j], rm) == lo[j] && mul_dn(lf.unit_hi[j], rm) == hi[j],
                     "Non-exact unit_leaf * rm product in check_leaf_all_shells");
        }
        BoxTargetBound tb = make_box_target_bound(row, one_minus_eta, b_ray_iv, lo, hi);
        double max_dl1 = -std::numeric_limits<double>::infinity();
        double max_dl2 = -std::numeric_limits<double>::infinity();
        bool pt_corner_fail = false;
        for (int mask = 0; mask < 8; ++mask) {
          double w[4]; w[lf.fx] = lo[lf.fx];
          for (int a = 0; a < 3; ++a) { int j = lf.act[a]; w[j] = ((mask >> a) & 1) ? hi[j] : lo[j]; }
          double Q2_lo = tb.q2_pt(row, one_minus_eta, w);
          double Q1_lo = tb.two_branch ? tb.q1_pt(row, one_minus_eta, w) : Q2_lo;
          size_t slot = static_cast<size_t>(lf.corner_dir_id[mask]) * n_rem_sh + s;
          double rem_u = dir_ubs[lf.closed_li][slot];
          check_true(is_finite_d(rem_u), "Uncomputed rem_u slot accessed");
          double ub_tc = 0.0;
          if (try_eval_part_c_taylor_ub(M_hull, B_cub_max, s0_val_min, w, ub_tc) && ub_tc < rem_u) rem_u = ub_tc;
          double dl2 = sub_up(rem_u, Q2_lo);
          double dl1 = tb.two_branch ? sub_up(rem_u, Q1_lo) : dl2;
          if (dl1 >= 0.0 || dl2 >= 0.0) {
            double q_exact = (row.b_t.h > 0.0) ? eval_Q_lo_exact_norm(row, one_minus_eta, b_ray_iv, w) : Q2_lo;
            if (rem_u >= q_exact) {
              if (lf.closed_li == 2 && !g2_exact_done[slot]) {
                double pt_u = eval_point_amgm_ub(grids[2], w);
                if (pt_u < rem_u) {
                  rem_u = pt_u;
                  dir_ubs[2][slot] = pt_u;
                  dl2 = sub_up(rem_u, Q2_lo);
                  dl1 = tb.two_branch ? sub_up(rem_u, Q1_lo) : dl2;
                }
                g2_exact_done[slot] = 1;
              }
              if (rem_u >= q_exact) pt_corner_fail = true;
            }
          }
          if (dl1 > max_dl1) max_dl1 = dl1;
          if (dl2 > max_dl2) max_dl2 = dl2;
        }
        if (max_dl1 >= 0.0 || max_dl2 >= 0.0) {
          raw_corner_fail = pt_corner_fail;
          want_escalate = pt_corner_fail || (lf.closed_li < 2);
          return false;
        }
        double tot2 = add_up(max_dl2, tb.dp2);
        double tot1 = tb.two_branch ? add_up(max_dl1, tb.dp1) : tot2;
        double tot = std::max(tot1, tot2);
        if (!(tot < 0.0)) {
          return false;
        }
        ray_out.total_boxes += 1;
        if (tot > ray_out.worst_margin) ray_out.worst_margin = tot;
        lf.pass_prefix = s + 1;
      }
      return true;
    };

    auto register_leaf_li = [&](ClosedLeaf3D& lf, int target_li) {
      lf.closed_li = target_li;
      for (int mask = 0; mask < 8; ++mask) {
        std::array<double, 4> udir;
        udir[lf.fx] = lf.unit_lo[lf.fx];
        for (int a = 0; a < 3; ++a) { int j = lf.act[a]; udir[j] = ((mask >> a) & 1) ? lf.unit_hi[j] : lf.unit_lo[j]; }
        PtKey4 uk = make_pt_key(udir.data());
        auto it = dir_map[target_li].find(uk);
        if (it == dir_map[target_li].end()) {
          int nid = static_cast<int>(unit_dirs[target_li].size());
          dir_map[target_li][uk] = nid;
          unit_dirs[target_li].push_back(udir);
          comp_from[target_li].push_back(n_rem_sh);
          lf.corner_dir_id[mask] = nid;
        } else {
          lf.corner_dir_id[mask] = it->second;
        }
      }
    };

    std::vector<ClosedLeaf3D> active_leaves = std::move(unit_leaves);
    std::vector<ClosedLeaf3D> next_leaves;
    bool hit_g2_raw_cf = false;
    for (int round = 0; round < 7 && !active_leaves.empty(); ++round) {
      next_leaves.clear();
      for (auto& lf : active_leaves) {
        bool raw_cf = false;
        bool want_esc = false;
        if (check_leaf_all_shells(lf, raw_cf, want_esc)) {
          // All remaining shells already counted inside check_leaf_all_shells!
        } else if (raw_cf && lf.closed_li == 2) {
          hit_g2_raw_cf = true;
          next_leaves.push_back(lf);
        } else if (round < 6) {
          if (want_esc && lf.closed_li < 2) {
            int next_li = lf.closed_li + 1;
            register_leaf_li(lf, next_li);
            next_leaves.push_back(lf);
          } else {
            // Corner passed on lf.closed_li; bisect along widest active axis at the SAME grid level!
            int best_a = 0;
            double best_w = -1.0;
            for (int a = 0; a < 3; ++a) {
              double wj = sub_up(lf.unit_hi[lf.act[a]], lf.unit_lo[lf.act[a]]);
              if (wj > best_w) { best_w = wj; best_a = a; }
            }
            int sj = lf.act[best_a];
            double mid = 0.5 * (lf.unit_lo[sj] + lf.unit_hi[sj]);
            if (lf.unit_lo[sj] < mid && mid < lf.unit_hi[sj]) {
              ClosedLeaf3D c1 = lf, c2 = lf;
              c1.unit_hi[sj] = mid;
              c2.unit_lo[sj] = mid;
              int tli = lf.closed_li;
              register_leaf_li(c1, tli);
              register_leaf_li(c2, tli);
              next_leaves.push_back(c1);
              next_leaves.push_back(c2);
            } else {
              next_leaves.push_back(lf);
            }
          }
        } else {
          next_leaves.push_back(lf);
        }
      }
      active_leaves.swap(next_leaves);
      if (hit_g2_raw_cf && slab_w > (1.0 / 256.0) + 1e-12) {
        split_and_merge();
        return;
      }
      if (round < 6 && !active_leaves.empty()) {
        std::vector<size_t> need_s[3];
        for (int li = 0; li < 3; ++li) {
          if (dir_ubs[li].size() < unit_dirs[li].size() * n_rem_sh) {
            dir_ubs[li].resize(unit_dirs[li].size() * n_rem_sh, std::numeric_limits<double>::quiet_NaN());
            if (li == 2) g2_exact_done.resize(dir_ubs[2].size(), 0);
          }
          need_s[li].assign(unit_dirs[li].size(), n_rem_sh);
        }
        for (const auto& lf : active_leaves) {
          int li = lf.closed_li;
          for (int mask = 0; mask < 8; ++mask) {
            size_t cid = static_cast<size_t>(lf.corner_dir_id[mask]);
            if (lf.pass_prefix < comp_from[li][cid] && lf.pass_prefix < need_s[li][cid]) {
              need_s[li][cid] = lf.pass_prefix;
            }
          }
        }
        size_t cut_s = (3 * n_rem_sh) / 4;
        for (int li = 0; li < 3; ++li) {
          for (int pass = 0; pass < 2; ++pass) {
            std::vector<std::array<double, 4>> sub_dirs;
            std::vector<size_t> sub_cid;
            size_t min_s = n_rem_sh;
            for (size_t cid = 0; cid < unit_dirs[li].size(); ++cid) {
              size_t rs = need_s[li][cid];
              if (rs >= comp_from[li][cid] || rs >= n_rem_sh) continue;
              bool is_late = (rs >= cut_s);
              if ((pass == 0 && !is_late) || (pass == 1 && is_late)) {
                sub_dirs.push_back(unit_dirs[li][cid]);
                sub_cid.push_back(cid);
                if (rs < min_s) min_s = rs;
              }
            }
            if (sub_dirs.empty() || min_s >= n_rem_sh) continue;
            size_t sub_sh = n_rem_sh - min_s;
            std::vector<double> extra_ubs;
            eval_dirs_all_shells_ub(grids[static_cast<size_t>(li)], sub_dirs.data(), sub_dirs.size(),
                                    ray_out.radii, 1 + min_s, extra_ubs, (li == 2) ? 1.04 : 1.12);
            for (size_t k_di = 0; k_di < sub_dirs.size(); ++k_di) {
              size_t cid = sub_cid[k_di];
              size_t end_k = comp_from[li][cid] - min_s;
              for (size_t k = 0; k < end_k; ++k) {
                dir_ubs[li][cid * n_rem_sh + min_s + k] = extra_ubs[k_di * sub_sh + k];
              }
              comp_from[li][cid] = min_s;
            }
          }
        }
      }
    }

    // Any residual leaves (e.g. if b > 0 dips only on outermost shells) fall back to batched shell-by-shell g2:
    if (!active_leaves.empty()) {
      std::vector<Box3D> fallback_st;
      for (size_t s = 0; s < n_rem_sh; ++s) {
        double rm = ray_out.radii[1 + s];
        fallback_st.clear();
        for (const auto& lf : active_leaves) {
          if (s < lf.pass_prefix) continue;
          double lo[4], hi[4];
          for (int j = 0; j < 4; ++j) {
            lo[j] = lf.unit_lo[j] * rm;
            hi[j] = lf.unit_hi[j] * rm;
            check_true(mul_dn(lf.unit_lo[j], rm) == lo[j] && mul_dn(lf.unit_hi[j], rm) == hi[j],
                       "Non-exact unit_leaf * rm product in fallback_st");
          }
          BoxTargetBound tb = make_box_target_bound(row, one_minus_eta, b_ray_iv, lo, hi);
          double max_dl1 = -std::numeric_limits<double>::infinity();
          double max_dl2 = -std::numeric_limits<double>::infinity();
          for (int mask = 0; mask < 8; ++mask) {
            double w[4]; w[lf.fx] = lo[lf.fx];
            for (int a = 0; a < 3; ++a) { int j = lf.act[a]; w[j] = ((mask >> a) & 1) ? hi[j] : lo[j]; }
            double Q2_lo = tb.q2_pt(row, one_minus_eta, w);
            double Q1_lo = tb.two_branch ? tb.q1_pt(row, one_minus_eta, w) : Q2_lo;
            double rem_u = dir_ubs[lf.closed_li][static_cast<size_t>(lf.corner_dir_id[mask]) * n_rem_sh + s];
            check_true(is_finite_d(rem_u), "Uncomputed rem_u slot accessed in fallback_st");
            double ub_tc = 0.0;
            if (try_eval_part_c_taylor_ub(M_hull, B_cub_max, s0_val_min, w, ub_tc) && ub_tc < rem_u) rem_u = ub_tc;
            max_dl2 = std::max(max_dl2, sub_up(rem_u, Q2_lo));
            max_dl1 = std::max(max_dl1, tb.two_branch ? sub_up(rem_u, Q1_lo) : sub_up(rem_u, Q2_lo));
          }
          double tot2 = add_up(max_dl2, tb.dp2);
          double tot1 = tb.two_branch ? add_up(max_dl1, tb.dp1) : tot2;
          double tot = std::max(tot1, tot2);
          if (tot < 0.0) {
            ray_out.total_boxes += 1;
            if (tot > ray_out.worst_margin) ray_out.worst_margin = tot;
          } else {
            Box3D fb;
            for (int j = 0; j < 4; ++j) { fb.lo[j] = lo[j]; fb.hi[j] = hi[j]; }
            fb.fx = lf.fx;
            for (int a = 0; a < 3; ++a) fb.act[a] = lf.act[a];
            fb.depth = 16;
            fallback_st.push_back(fb);
          }
        }
        if (!fallback_st.empty()) {
          std::unordered_map<PtKey4, CachedRem, PtKey4Hash> fb_cache;
          while (!fallback_st.empty()) {
            size_t B = std::min<size_t>(64, fallback_st.size());
            std::vector<Box3D> batch(fallback_st.end() - static_cast<ptrdiff_t>(B), fallback_st.end());
            fallback_st.resize(fallback_st.size() - B);
            std::vector<std::array<double, 4>> all_cs;
            all_cs.reserve(B * 8);
            std::vector<std::array<std::array<double, 4>, 8>> b_cs(B);
            std::vector<std::array<double, 8>> b_Q1(B), b_Q2(B);
            std::vector<BoxTargetBound> b_tb(B);
            for (size_t bi = 0; bi < B; ++bi) {
              const auto& b = batch[bi];
              b_tb[bi] = make_box_target_bound(row, one_minus_eta, b_ray_iv, b.lo, b.hi);
              for (int mask = 0; mask < 8; ++mask) {
                b_cs[bi][mask][b.fx] = b.lo[b.fx];
                for (int a = 0; a < 3; ++a) { int j = b.act[a]; b_cs[bi][mask][j] = ((mask >> a) & 1) ? b.hi[j] : b.lo[j]; }
                b_Q2[bi][mask] = b_tb[bi].q2_pt(row, one_minus_eta, b_cs[bi][mask].data());
                b_Q1[bi][mask] = b_tb[bi].two_branch ? b_tb[bi].q1_pt(row, one_minus_eta, b_cs[bi][mask].data()) : b_Q2[bi][mask];
                all_cs.push_back(b_cs[bi][mask]);
              }
            }
            ensure_batch_cached(fb_cache, 2, all_cs);
            for (size_t bi = 0; bi < B; ++bi) {
              const auto& b = batch[bi];
              const auto& tb = b_tb[bi];
              double max_dl1 = -std::numeric_limits<double>::infinity();
              double max_dl2 = -std::numeric_limits<double>::infinity();
              for (int mask = 0; mask < 8; ++mask) {
                double rem_u = fb_cache[make_pt_key(b_cs[bi][mask].data())].ub[2];
                double ub_tc = 0.0;
                if (try_eval_part_c_taylor_ub(M_hull, B_cub_max, s0_val_min, b_cs[bi][mask].data(), ub_tc) && ub_tc < rem_u) rem_u = ub_tc;
                max_dl2 = std::max(max_dl2, sub_up(rem_u, b_Q2[bi][mask]));
                max_dl1 = std::max(max_dl1, tb.two_branch ? sub_up(rem_u, b_Q1[bi][mask]) : sub_up(rem_u, b_Q2[bi][mask]));
              }
              double tot2 = add_up(max_dl2, tb.dp2);
              double tot1 = tb.two_branch ? add_up(max_dl1, tb.dp1) : tot2;
              double tot = std::max(tot1, tot2);
              if (tot < 0.0) {
                ray_out.total_boxes += 1;
                if (tot > ray_out.worst_margin) ray_out.worst_margin = tot;
              } else if (b.depth >= 22 && slab_w > (1.0 / 256.0) + 1e-12) {
                split_and_merge();
                return;
              } else if (b.depth >= 30) {
                ray_out.open_boxes += 1;
              } else {
                int best_a = 0; double best_w = -1.0;
                for (int a = 0; a < 3; ++a) { double wj = sub_up(b.hi[b.act[a]], b.lo[b.act[a]]); if (wj > best_w) { best_w = wj; best_a = a; } }
                int sj = b.act[best_a]; double mid = 0.5 * (b.lo[sj] + b.hi[sj]);
                if (!(b.lo[sj] < mid && mid < b.hi[sj])) { ray_out.open_boxes += 1; continue; }
                Box3D b1 = b, b2 = b; b1.hi[sj] = mid; b2.lo[sj] = mid; b1.depth = b2.depth = b.depth + 1;
                fallback_st.push_back(b2); fallback_st.push_back(b1);
              }
            }
          }
        }
      }
    }
  }
  // --- Part E: Batched 4D Adaptive AM-GM Bulk Cover on [-8, 8]^3 x [0, 8] ---
  bulk_out.ul = ul;
  bulk_out.uh = uh;
  bulk_out.s_bulk = s_bulk;
  bulk_out.closed_ext = 0;
  bulk_out.closed_ori = 0;
  bulk_out.closed_amgm[0] = bulk_out.closed_amgm[1] = bulk_out.closed_amgm[2] = 0;
  bulk_out.total_boxes = 0;
  bulk_out.open_boxes = 0;
  bulk_out.worst_margin = -std::numeric_limits<double>::infinity();

  std::unordered_map<PtKey4, CachedRem, PtKey4Hash> bulk_cache;
  bulk_cache.reserve(16384);

  struct Box4D {
    double lo[4], hi[4];
    int depth;
  };
  std::vector<Box4D> st4;
  for (int s0_sgn : {-1, +1}) {
    for (int s1_sgn : {-1, +1}) {
      for (int s3_sgn : {-1, +1}) {
        Box4D b;
        b.lo[0] = (s0_sgn < 0) ? -8.0 : 0.0; b.hi[0] = (s0_sgn < 0) ? 0.0 : 8.0;
        b.lo[1] = (s1_sgn < 0) ? -8.0 : 0.0; b.hi[1] = (s1_sgn < 0) ? 0.0 : 8.0;
        b.lo[2] = 0.0;                       b.hi[2] = 8.0;
        b.lo[3] = (s3_sgn < 0) ? -8.0 : 0.0; b.hi[3] = (s3_sgn < 0) ? 0.0 : 8.0;
        b.depth = 0;
        st4.push_back(b);
      }
    }
  }
  double s_bulk_sq = mul_dn(s_bulk, s_bulk);

  while (!st4.empty()) {
    if (refuted_flag.load(std::memory_order_relaxed)) return;
    // First drain any trivial ext/ori/impossible boxes on top of st4 without batching overhead,
    // collecting up to 64 candidate boxes that actually satisfy Q_lo > diag_pen on all 16 corners!
    struct Cand4 {
      Box4D b;
      double mu1, c1_shift, diag_pen1;
      double mu2, diag_pen2;
      bool two_branch = false;
      double smax;
      std::array<std::array<double, 4>, 16> corners;
      double Q1_lo[16];
      double Q2_lo[16];
      int min_li = 0;
      int max_li = 0;
      bool closed = false;
      int closed_li = 0;
      double box_m = 0.0;
      bool tried_g2 = false;
    };
    std::vector<Cand4> cands;
    cands.reserve(128);

    while (!st4.empty() && cands.size() < 128) {
      Box4D b = st4.back();
      st4.pop_back();
      double smin = 0.0, smax = 0.0;
      for (int j = 0; j < 4; ++j) {
        double lo_a = (b.lo[j] > 0.0) ? b.lo[j] : ((b.hi[j] < 0.0) ? -b.hi[j] : 0.0);
        double hi_a = std::max(abs_d(b.lo[j]), abs_d(b.hi[j]));
        smin = add_dn(smin, mul_dn(lo_a, lo_a));
        smax = add_up(smax, mul_up(hi_a, hi_a));
      }
      if (smin >= 64.0) { bulk_out.closed_ext += 1; bulk_out.total_boxes += 1; continue; }
      (void)s_bulk_sq;
      bool in_ray_cube = true;
      for (int j = 0; j < 4; ++j) {
        if (std::max(abs_d(b.lo[j]), abs_d(b.hi[j])) > s_bulk) { in_ray_cube = false; break; }
      }
      if (in_ray_cube) { bulk_out.closed_ori += 1; bulk_out.total_boxes += 1; continue; }

      double rmin = sqrt_dn_strict(smin);
      double rmax = sqrt_up_strict(smax);
      double mu_lin_rmin = (row.mu0_t - row.b_t * I(rmin)).h;

      Cand4 c;
      c.b = b;
      c.smax = smax;
      c.mu2 = row.mug_t.h;
      c.diag_pen2 = eval_box_diag_pen(row, I(1.0), c.mu2, b.lo, b.hi);
      if (row.b_t.h > 0.0 && mu_lin_rmin > row.mug_t.h) {
        c.two_branch = true;
        double r0 = (rmin > 0.0 && rmax > 0.0) ? ((2.0 * rmin * rmax) / (rmin + rmax)) : 0.0;
        if (!(r0 >= 0.0 && is_finite_d(r0))) r0 = 0.0;
        I r0_iv(r0);
        c.mu1 = (row.mu0_t - I(1.5) * row.b_t * r0_iv).h;
        c.c1_shift = (I(0.5) * row.b_t * r0_iv * sq(r0_iv)).h;
        c.diag_pen1 = eval_box_diag_pen(row, I(1.0), c.mu1, b.lo, b.hi);
      } else {
        c.two_branch = false;
        c.mu1 = c.mu2;
        c.c1_shift = 0.0;
        c.diag_pen1 = c.diag_pen2;
      }

      bool impossible = false;
      for (int mask = 0; mask < 16; ++mask) {
        for (int j = 0; j < 4; ++j) c.corners[mask][j] = ((mask >> j) & 1) ? b.hi[j] : b.lo[j];
        c.Q2_lo[mask] = eval_Q_lo_point(row, I(1.0), c.mu2, c.corners[mask].data());
        if (c.Q2_lo[mask] <= c.diag_pen2) { impossible = true; break; }
        if (c.two_branch) {
          c.Q1_lo[mask] = sub_dn(eval_Q_lo_point(row, I(1.0), c.mu1, c.corners[mask].data()), c.c1_shift);
          if (c.Q1_lo[mask] <= c.diag_pen1) { impossible = true; break; }
        } else {
          c.Q1_lo[mask] = c.Q2_lo[mask];
        }
      }
      double dp_max = std::max(c.diag_pen1, c.diag_pen2);
      double mu_min = std::min(c.mu1, c.mu2);
      if (!impossible) {
        double max_dl1 = -std::numeric_limits<double>::infinity();
        double max_dl2 = -std::numeric_limits<double>::infinity();
        bool ok_tc = true;
        for (int mask = 0; mask < 16; ++mask) {
          double ub_tc = 0.0;
          if (!try_eval_part_c_taylor_ub(M_hull, B_cub_max, s0_val_min, c.corners[mask].data(), ub_tc)) {
            ok_tc = false; break;
          }
          double dl2 = sub_up(ub_tc, c.Q2_lo[mask]);
          double dl1 = c.two_branch ? sub_up(ub_tc, c.Q1_lo[mask]) : dl2;
          if (dl1 > max_dl1) max_dl1 = dl1;
          if (dl2 > max_dl2) max_dl2 = dl2;
          if (dl1 >= 0.0 || dl2 >= 0.0) { ok_tc = false; break; }
        }
        if (ok_tc) {
          double tot2 = add_up(max_dl2, c.diag_pen2);
          double tot1 = c.two_branch ? add_up(max_dl1, c.diag_pen1) : tot2;
          double tot = std::max(tot1, tot2);
          if (tot < 0.0) {
            bulk_out.closed_ori += 1;
            bulk_out.total_boxes += 1;
            if (tot > bulk_out.worst_margin) bulk_out.worst_margin = tot;
            continue;
          }
        }
      }
      if (impossible) {
        if (b.depth >= 120) { bulk_out.open_boxes += 1; continue; }
        double D00_hi = std::max(1e-12, (row.C00 - I(mu_min)).h);
        double D11_hi = std::max(1e-12, (row.C11 - I(mu_min)).h);
        int best_j = 0; double best_sc = -1.0;
        for (int j = 0; j < 4; ++j) {
          double wj = sub_up(b.hi[j], b.lo[j]);
          double sc = (((j & 1) == 0) ? D00_hi : D11_hi) * wj * wj;
          if (sc > best_sc) { best_sc = sc; best_j = j; }
        }
        double mid = 0.5 * (b.lo[best_j] + b.hi[best_j]);
        if (!(b.lo[best_j] < mid && mid < b.hi[best_j])) { bulk_out.open_boxes += 1; continue; }
        Box4D b1 = b, b2 = b; b1.hi[best_j] = mid; b2.lo[best_j] = mid; b1.depth = b2.depth = b.depth + 1;
        st4.push_back(b2); st4.push_back(b1);
        continue;
      }
      c.max_li = (dp_max > mul_up(0.045, smax)) ? 0 : ((dp_max > mul_up(0.0050, smax)) ? 1 : 2);
      c.min_li = (b.depth >= 12 && c.max_li == 2 && slab_slack < 0.010) ? 2
               : ((b.depth >= 10 && c.max_li >= 1 && slab_slack < 0.025) ? 1 : 0);
      cands.push_back(c);
    }

    if (cands.empty()) continue;

    for (int li = 0; li < 3; ++li) {
      std::vector<std::array<double, 4>> req;
      for (auto& c : cands) {
        if (!c.closed && li >= c.min_li && li <= c.max_li) {
          if (li == 2) c.tried_g2 = true;
          for (int mask = 0; mask < 16; ++mask) req.push_back(c.corners[mask]);
        }
      }
      if (req.empty()) continue;
      ensure_batch_cached(bulk_cache, li, req);
      for (auto& c : cands) {
        if (c.closed || li < c.min_li || li > c.max_li) continue;
        double max_dl1 = -std::numeric_limits<double>::infinity();
        double max_dl2 = -std::numeric_limits<double>::infinity();
        bool raw_fail = false;
        int fail_mask = 0;
        for (int mask = 0; mask < 16; ++mask) {
          double rem_u = bulk_cache[make_pt_key(c.corners[mask].data())].ub[li];
          double ub_tc = 0.0;
          if (try_eval_part_c_taylor_ub(M_hull, B_cub_max, s0_val_min, c.corners[mask].data(), ub_tc) && ub_tc < rem_u) {
            rem_u = ub_tc;
          }
          double dl2 = sub_up(rem_u, c.Q2_lo[mask]);
          if (dl2 > max_dl2) max_dl2 = dl2;
          double dl1 = c.two_branch ? sub_up(rem_u, c.Q1_lo[mask]) : dl2;
          if (dl1 > max_dl1) max_dl1 = dl1;
          if (dl1 >= 0.0 || dl2 >= 0.0) { raw_fail = true; fail_mask = mask; break; }
        }
        if (raw_fail) {
          if (li == 2 && slab_w > (1.0 / 256.0) + 1e-12) {
            const double* wf = c.corners[fail_mask].data();
            double n2_pt = 0.0;
            for (int j = 0; j < 4; ++j) n2_pt = add_dn(n2_pt, mul_dn(wf[j], wf[j]));
            double mu_pt = std::max((row.mu0_t - row.b_t * I(sqrt_dn_strict(n2_pt))).h, row.mug_t.h);
            double q_pt = eval_Q_lo_point(row, I(1.0), mu_pt, wf);
            double rem_wf = bulk_cache[make_pt_key(wf)].ub[2];
            if (rem_wf >= q_pt) {
              double mr_hi = 0.0, tr_lo = 0.0;
              I nu_wit = pick_admissible_nu_witness_iv(row, nu_a, nu_b);
              if (check_certified_counterexample(row, 0.5 * (ul + uh), nu_wit, wf, mr_hi, tr_lo)) {
                std::lock_guard<std::mutex> lk(msg_mtx);
                if (!refuted_flag.load()) {
                  std::ostringstream oss;
                  oss << "REFUTED_IN_4D_TREE on row " << row.id << " slab [" << ul << "," << uh
                      << "]: certified m/|rho|^2 <= " << mr_hi << " < target " << tr_lo;
                  refute_msg = oss.str();
                  refuted_flag.store(true);
                }
                return;
              }
              split_and_merge();
              return;
            }
          }
          continue;
        }
        double tot1 = add_up(max_dl1, c.diag_pen1);
        double tot2 = add_up(max_dl2, c.diag_pen2);
        double tot = c.two_branch ? std::max(tot1, tot2) : tot2;
        if (tot < 0.0) {
          c.closed = true; c.closed_li = li; c.box_m = tot;
        } else if ((!c.two_branch || tot1 < 0.0 || max_dl1 < -0.5 * c.diag_pen1) &&
                   (tot2 < 0.0 || max_dl2 < -0.5 * c.diag_pen2)) {
          c.max_li = li;
        }
      }
    }

    for (const auto& c : cands) {
      if (c.closed) {
        bulk_out.closed_amgm[c.closed_li] += 1;
        bulk_out.total_boxes += 1;
        if (c.box_m > bulk_out.worst_margin) bulk_out.worst_margin = c.box_m;
        continue;
      }
      const Box4D& b = c.b;
      if (c.tried_g2 && (b.depth % 4 == 0)) {
        double bc[4] = {0.5 * (b.lo[0] + b.hi[0]), 0.5 * (b.lo[1] + b.hi[1]),
                        0.5 * (b.lo[2] + b.hi[2]), 0.5 * (b.lo[3] + b.hi[3])};
        double mr_hi = 0.0, tr_lo = 0.0;
        I nu_wit = pick_admissible_nu_witness_iv(row, nu_a, nu_b);
        if (check_certified_counterexample(row, 0.5 * (ul + uh), nu_wit, bc, mr_hi, tr_lo)) {
          std::lock_guard<std::mutex> lk(msg_mtx);
          if (!refuted_flag.load()) {
            std::ostringstream oss;
            oss << "REFUTED_IN_4D_TREE on row " << row.id << " slab [" << ul << "," << uh
                << "]: certified m/|rho|^2 <= " << mr_hi << " < target " << tr_lo;
            refute_msg = oss.str();
            refuted_flag.store(true);
          }
          return;
        }
        if (b.depth >= 68 && slab_w > (1.0 / 256.0) + 1e-12) {
          split_and_merge();
          return;
        }
      }
      if (b.depth >= 120) { bulk_out.open_boxes += 1; continue; }
      double mu_min = std::min(c.mu1, c.mu2);
      double D00_hi = std::max(1e-12, (row.C00 - I(mu_min)).h);
      double D11_hi = std::max(1e-12, (row.C11 - I(mu_min)).h);
      int best_j = 0; double best_sc = -1.0;
      for (int j = 0; j < 4; ++j) {
        double wj = sub_up(b.hi[j], b.lo[j]);
        double sc = (((j & 1) == 0) ? D00_hi : D11_hi) * wj * wj;
        if (sc > best_sc) { best_sc = sc; best_j = j; }
      }
      double mid = 0.5 * (b.lo[best_j] + b.hi[best_j]);
      if (!(b.lo[best_j] < mid && mid < b.hi[best_j])) { bulk_out.open_boxes += 1; continue; }
      Box4D b1 = b, b2 = b; b1.hi[best_j] = mid; b2.lo[best_j] = mid; b1.depth = b2.depth = b.depth + 1;
      st4.push_back(b2); st4.push_back(b1);
    }
  }
}

// ============================================================================
// 9. Startup Self-Tests & Full Row Certification Driver
// ============================================================================
static void run_self_tests() {
  set_fe_upward();
  INV_INT_IV[0] = I(0.0);
  for (int n = 1; n <= 18; ++n) INV_INT_IV[n] = rat_i64(1, n);
  check_true(mul_dn(0x1.b7cd6536a16bcp-33, 6227020800.0) >= 1.0, "1/13! upper bound constant invalid");
  const I sign_boxes[5] = {I(-3.0, -1.0), I(-2.5, 0.0), I(-2.0, 3.0), I(0.0, 4.0), I(1.5, 5.0)};
  for (const I& a : sign_boxes) {
    for (const I& b : sign_boxes) {
      I p = a * b;
      double lo4 = std::min({mul_dn(a.l, b.l), mul_dn(a.l, b.h), mul_dn(a.h, b.l), mul_dn(a.h, b.h)});
      double hi4 = std::max({mul_up(a.l, b.l), mul_up(a.l, b.h), mul_up(a.h, b.l), mul_up(a.h, b.h)});
      check_true(p.l == lo4 && p.h == hi4, "9-branch operator* mismatch against 4-corner product");
      if (b.l > 0.0 || b.h < 0.0) {
        I q = a / b;
        double dlo4 = std::min({div_dn(a.l, b.l), div_dn(a.l, b.h), div_dn(a.h, b.l), div_dn(a.h, b.h)});
        double dhi4 = std::max({div_up(a.l, b.l), div_up(a.l, b.h), div_up(a.h, b.l), div_up(a.h, b.h)});
        check_true(q.l == dlo4 && q.h == dhi4, "Sign-specialized operator/ mismatch against 4-corner quotient");
      }
    }
  }
  // Self-test fast_inv_lam_coeffs_up across 129 points in [0.5, 1.5]:
  {
    volatile double vn1 = -1.0;
    for (int k = 0; k <= 128; ++k) {
      double mu = 0.5 + (1.0 * k) / 128.0;
      double il_lo, il_hi, im_lo, im_hi, al_lo, al_hi;
      fast_inv_lam_coeffs_up(mu, vn1, il_lo, il_hi, im_lo, im_hi, al_lo, al_hi);
      I mu_iv(mu);
      I lam_iv = I(1.0) / mu_iv;
      I al_true = sq(lam_iv - I(1.0)) / lam_iv;
      I im_true = mu_iv - I(1.0);
      check_true(il_lo <= mu && mu <= il_hi, "fast_inv_lam inv enclosure failed");
      check_true(im_lo <= im_true.l && im_hi >= im_true.h, "fast_inv_lam invm1 enclosure failed");
      check_true(al_lo <= al_true.h && al_hi >= al_true.l, "fast_inv_lam alpha enclosure failed");
    }
  }
  // 0. FIPS 180-4 SHA-256 NIST "abc" test vector:
  const uint8_t abc_bytes[3] = {'a', 'b', 'c'};
  check_true(sha256::hash_bytes(abc_bytes, 3) ==
             "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad",
             "SHA-256 NIST abc self-test failed");

  // 1. Outward rounding checks:
  check_true(add_up(1.0, 1e-300) > 1.0, "FE_UPWARD add_up failed");
  check_true(add_dn(1.0, -1e-300) < 1.0, "FE_UPWARD add_dn failed");
  double third_up = div_up(1.0, 3.0), third_dn = div_dn(1.0, 3.0);
  check_true(third_dn < third_up && mul_up(3.0, third_up) >= 1.0 && mul_dn(3.0, third_dn) <= 1.0,
             "Outward division failed");

  // 2. Self-proof of PI_IV = [PI_LO_HEX, PI_HI_HEX] using sin_small_iv(pi/6) = 1/2:
  check_true(PI_LO_HEX < PI_HI_HEX, "PI_LO >= PI_HI");
  I s_lo = sin_small_iv(I(PI_LO_HEX) / 6.0);
  I s_hi = sin_small_iv(I(PI_HI_HEX) / 6.0);
  check_true(s_lo.h < 0.5 && s_hi.l > 0.5, "Self-proof of PI_IV failed");

  // 3. Self-proof of LN2_IV = [LN2_LO_HEX, LN2_HI_HEX] using expneg_unreduced_iv(ln 2) = 1/2:
  check_true(LN2_LO_HEX < LN2_HI_HEX, "LN2_LO >= LN2_HI");
  I e_lo = expneg_unreduced_iv(I(LN2_LO_HEX));
  I e_hi = expneg_unreduced_iv(I(LN2_HI_HEX));
  check_true(e_lo.l > 0.5 && e_hi.h < 0.5, "Self-proof of LN2_IV failed");

  // 4. Trig & exp identities:
  for (int k = 0; k <= 16; ++k) {
    I th = PI_IV * rat_i64(k, 16);
    th = I(std::max(0.0, th.l), std::min(PI_IV.h, th.h));
    I sum_sq = sq(cos_on_0_pi(th)) + sq(sin_on_0_pi(th));
    check_true(sum_sq.l <= 1.0 && sum_sq.h >= 1.0, "sin^2 + cos^2 does not enclose 1");
  }
  I e1 = expneg_iv(I(1.0)), e2 = expneg_iv(I(2.0)), e3 = expneg_iv(I(3.0));
  I prod12 = e1 * e2;
  check_true(prod12.l <= e3.h && prod12.h >= e3.l, "expneg(1)*expneg(2) != expneg(3)");

  // 5. Algebraic cancellation identity r * Ytilde(u_*; r, th) == Y(-u_* + r e^{i th}; psi(u_*)):
  RowSpec test_r;
  test_r.id = "selftest";
  test_r.eps1_s = "39/50"; test_r.eta_s = "779/10000";
  test_r.sA_s = "2/5"; test_r.sB_s = "3/20";
  test_r.l_s = "339059/500000"; test_r.beta_s = "23849/250000";
  test_r.bA_s = "-39377/1000000"; test_r.bB_s = "-22177/1000000";
  test_r.nu_lo_s = "5246/1000000"; test_r.nu_hi_s = "5250/1000000";
  test_r.mu0_s = "1/5"; test_r.b_s = "0/1"; test_r.mug_s = "1/5";
  init_row_spec(test_r);

  for (double u_v : {0.0, 0.75, 2.25}) {
    I u_iv(u_v);
    I c0, c1, c2;
    nu_coeffs_iv(test_r, test_r.nu_lo, c0, c1, c2);
    I s = eval_psi_iv(test_r, u_iv, test_r.nu_lo);
    for (double rv : {0.1, 1.3}) {
      for (int it = 1; it <= 5; ++it) {
        I r_iv(rv);
        I th = PI_IV * rat_i64(it, 6);
        I ct = cos_on_0_pi(th), st = sin_on_0_pi(th);
        I zx = r_iv * ct - u_iv, zy = r_iv * st;
        I T = sq(zx) + sq(zy);
        I gT = c0 + c1 * T + c2 * sq(T);
        I Yr_dir = zx * gT + s * (test_r.a0 + test_r.aA * T + test_r.aB * (sq(zx) - sq(zy)));
        I Yi_dir = zy * gT + I(2.0) * s * test_r.aB * zx * zy;
        I ulin = r_iv - I(2.0) * u_iv * ct;
        I c2t = sq(ct) - sq(st);
        I Yhr = ct * gT - u_iv * ulin * (c1 + c2 * (T + sq(u_iv)))
                + s * (test_r.aA * ulin + test_r.aB * (r_iv * c2t - I(2.0) * u_iv * ct));
        I Yhi = st * (gT + I(2.0) * s * test_r.aB * zx);
        I Yr_red = r_iv * Yhr, Yi_red = r_iv * Yhi;
        check_true(Yr_dir.l <= Yr_red.h + 1e-12 && Yr_red.l <= Yr_dir.h + 1e-12, "Re(r*Ytilde) mismatch");
        check_true(Yi_dir.l <= Yi_red.h + 1e-12 && Yi_red.l <= Yi_dir.h + 1e-12, "Im(r*Ytilde) mismatch");
      }
    }
  }

  // 6. Scalar FE_UPWARD acc_signed_nonneg_up & AM-GM hierarchy monotonicity check:
  std::array<AmgmGrid, 3> t_grids;
  build_amgm_hierarchy(test_r, 0.25, 0.25, test_r.nu_lo, test_r.nu_hi, 0, t_grids);
  const double tw_re[4] = {-0.35, 0.45, 0.0, 0.0};
  const double tw_4d[4] = {-0.35, 0.45, 0.25, -0.30};
  double u2_re = eval_point_amgm_ub(t_grids[2], tw_re);
  double u1_re = eval_point_amgm_ub(t_grids[1], tw_re);
  double u0_re = eval_point_amgm_ub(t_grids[0], tw_re);
  double u2_4d = eval_point_amgm_ub(t_grids[2], tw_4d);
  double u0_4d = eval_point_amgm_ub(t_grids[0], tw_4d);
  check_true(u2_re > 0.0 && u2_re <= u1_re + 1e-10 && u1_re <= u0_re + 1e-10, "AM-GM real hierarchy broken");
  check_true(u2_4d > 0.0 && u2_4d <= u0_4d + 1e-10, "AM-GM 4D hierarchy broken");
  std::array<AmgmGrid, 3> t_slab_grids;
  build_amgm_hierarchy(test_r, 0.25, 0.3125, test_r.nu_lo, test_r.nu_hi, 0, t_slab_grids);
  double p_slab = eval_point_amgm_ub(t_slab_grids[2], tw_4d);
  std::array<double, 4> bw_arr[1] = {{-0.35, 0.45, 0.25, -0.30}};
  double b_slab = 0.0;
  eval_batch_amgm_ub(t_slab_grids[2], bw_arr, 1, &b_slab);
  check_true(abs_d(p_slab - b_slab) <= 1e-5 && b_slab >= p_slab * 0.99999, "Batched vs scalar AM-GM mismatch");
  for (double sc_r : {1.0 / 8192.0, 1.0 / 512.0, 1.0 / 32.0, 0.125}) {
    std::array<double, 4> sw_arr[1] = {{-0.5 * sc_r, 0.75 * sc_r, 0.25 * sc_r, -0.375 * sc_r}};
    double p_sc = eval_point_amgm_ub(t_slab_grids[2], sw_arr[0].data());
    double b_sc = 0.0;
    eval_batch_amgm_ub(t_slab_grids[2], sw_arr, 1, &b_sc);
    check_true(b_sc >= p_sc * 0.999 && b_sc <= p_sc * 1.002, "Batched small-r vs scalar AM-GM mismatch");
  }
  std::vector<double> t_rads = {0.0, 1.0 / 4096.0, 1.5 / 4096.0, 1.0 / 128.0, 1.0 / 32.0, 0.125};
  std::array<double, 4> t_udir[1] = {{-0.5, 0.75, 0.25, -0.375}};
  std::vector<double> t_dubs;
  eval_dirs_all_shells_ub(t_slab_grids[2], t_udir, 1, t_rads, 1, t_dubs);
  for (size_t s = 0; s < 5; ++s) {
    double rv = t_rads[1 + s];
    double sw[4] = {rv * t_udir[0][0], rv * t_udir[0][1], rv * t_udir[0][2], rv * t_udir[0][3]};
    double p_sh = eval_point_amgm_ub(t_slab_grids[2], sw);
    check_true(t_dubs[s] >= p_sh * 0.9998 && t_dubs[s] <= p_sh * 1.002,
               "eval_dirs_all_shells_ub vs scalar AM-GM mismatch");
  }
  // Check real_only path matches tiny-epsilon 4D path:
  const double tw_eps[4] = {-0.35, 0.45, 1e-150, 0.0};
  double u2_eps = eval_point_amgm_ub(t_grids[2], tw_eps);
  check_true(abs_d(u2_re - u2_eps) <= 1e-11, "real_only vs 4D AM-GM path mismatch");

  // 6. Exact regression for fast AM-GM quartic 3*a2*u^2 enclosure under FE_UPWARD (codex-8b2f):
  // eps = 2^-53, A = 1 - eps, u1 = u = 2^-50, c2 = (1 + 2*eps)*u^2, rf = 2^-10 => a2 = A*u^2 exact;
  // exact s4_main / (2*u^4) = A^2 + 1 - 3*A = -A + eps^2 > -A, so s4_hi from compute_fast_amgm_poly_coeffs
  // must strictly exceed -2*A*u^4 (and P_hi(rf) must strictly exceed 2 * D^2 / (1 - D))!
  {
    volatile double v_neg1 = -1.0;
    double eps53 = pow2_exact(-53);
    double A_val = sub_dn(1.0, eps53);
    double u_val = pow2_exact(-50);
    double u2_exact = pow2_exact(-100);
    double c2_val = mul_dn(add_dn(1.0, pow2_exact(-52)), u2_exact);
    double rf_val = pow2_exact(-10);
    double a2_val = 1.5 * (u_val * u_val) - 0.5 * c2_val;
    check_true(a2_val == mul_dn(A_val, u2_exact), "Regression setup a2 != A*u^2");
    double s2_l, s2_h, s3_l, s3_h, s4_l, s4_h;
    compute_fast_amgm_poly_coeffs(u_val, u_val, a2_val, a2_val, rf_val, v_neg1,
                                  s2_l, s2_h, s3_l, s3_h, s4_l, s4_h);
    double minus_2A_u4 = -mul_dn(2.0, mul_dn(A_val, pow2_exact(-200)));
    check_true(s4_h > minus_2A_u4, "Fast AM-GM quartic s4_hi inward-rounding regression failed");
  }

  // 7. Non-dyadic singleton-nu regression for upper witness and point refutation (codex-8b2f):
  {
    RowSpec sg_r;
    sg_r.id = "selftest_nondyadic_singleton";
    sg_r.eps1_s = "4/5"; sg_r.eta_s = "341/2500";
    sg_r.sA_s = "7/20"; sg_r.sB_s = "1/8";
    sg_r.l_s = "912859/1000000"; sg_r.beta_s = "169137/1000000";
    sg_r.bA_s = "-68403/1000000"; sg_r.bB_s = "-35557/1000000";
    sg_r.nu_lo_s = "6543/250000"; sg_r.nu_hi_s = "6543/250000";
    sg_r.mu0_s = "4509/10000"; sg_r.b_s = "0/1"; sg_r.mug_s = "4509/10000";
    init_row_spec(sg_r);
    check_true(sg_r.nu_lo.l < sg_r.nu_lo.h, "6543/250000 must span a strict 1-ULP binary64 interval");
    I wit_sg = pick_admissible_nu_witness_iv(sg_r, I(sg_r.nu_lo.l), I(sg_r.nu_hi.h));
    check_true(wit_sg.l == sg_r.nu_lo.l && wit_sg.h == sg_r.nu_lo.h,
               "Admissible witness for non-dyadic singleton must enclose exact rational");
    OriginSlabOut sl_sg = eval_origin_slab(sg_r, 0.0, 0.0, I(sg_r.nu_lo.l), I(sg_r.nu_hi.h));
    check_true(sl_sg.mu0_lo <= sl_sg.mu0_hi, "Origin slab mu0_lo > mu0_hi on non-dyadic singleton");
    std::string r_reason;
    check_true(!probe_false_target_fast(sg_r, wit_sg, 1, r_reason),
               "Valid non-dyadic singleton falsely refuted");
    RowSpec sg_false = sg_r;
    sg_false.mu0_s = "47/100"; sg_false.mug_s = "47/100";
    init_row_spec(sg_false);
    check_true(probe_false_target_fast(sg_false, wit_sg, 1, r_reason),
               "False target on non-dyadic singleton failed to refute");
  }
}

static bool certify_nu_subinterval(const RowSpec& row, I nu_a, I nu_b, int num_threads,
                                   NuSubCert& out, std::string& err_msg) {
  set_fe_upward();
  out.nu_a_hex = hex_d(nu_a.l);
  out.nu_b_hex = hex_d(nu_b.h);

  // Fast counterexample probe first (evaluated across admissible rational witness interval in [nu_lo, nu_hi]):
  I nu_adm_wit = pick_admissible_nu_witness_iv(row, nu_a, nu_b);
  if (probe_false_target_fast(row, nu_adm_wit, num_threads, err_msg)) return false;

  // 1. Part C: Origin & Hessian slabs on [0, 3] (parallelized over 48 initial dyadic slabs):
  std::vector<std::pair<double, double>> ori_init;
  for (int i = 0; i < 32; ++i) ori_init.push_back({i / 32.0, (i + 1) / 32.0});   // [0, 1.0]
  for (int i = 8; i < 24; ++i) ori_init.push_back({i / 8.0, (i + 1) / 8.0});     // [1.0, 3.0]

  std::vector<std::vector<OriginSlabOut>> ori_parts(ori_init.size());
  std::atomic<size_t> ori_idx{0};
  std::atomic<bool> ori_fail{false};
  std::string ori_err;
  std::mutex ori_mtx;
  {
    int nw = std::max(1, std::min(num_threads, static_cast<int>(ori_init.size())));
    std::vector<std::thread> ths;
    for (int t = 0; t < nw; ++t) {
      ths.emplace_back([&]() {
        set_fe_upward();
        while (!ori_fail.load(std::memory_order_relaxed)) {
          size_t si = ori_idx.fetch_add(1);
          if (si >= ori_init.size()) break;
          std::vector<std::pair<double, double>> queue = {ori_init[si]};
          size_t qi = 0;
          while (qi < queue.size() && !ori_fail.load(std::memory_order_relaxed)) {
            auto [ul, uh] = queue[qi++];
            OriginSlabOut sl = eval_origin_slab(row, ul, uh, nu_a, nu_b);
            if (sl.mu0_hi < row.mu0_t.l) {
              std::lock_guard<std::mutex> lk(ori_mtx);
              if (!ori_fail.load()) {
                std::ostringstream oss;
                oss << "REJECTED_SECOND_ORDER on row " << row.id << " slab [" << ul << "," << uh
                    << "]: certified mu_0 <= " << sl.mu0_hi << " < target " << row.mu0_t.l;
                ori_err = oss.str();
                ori_fail.store(true);
              }
              return;
            }
            double width = uh - ul;
            double sl_slack = sub_dn(sl.mu0_lo, row.mu0_t.h);
            double want_s0 = (sl_slack < 0.0040) ? pow2_exact(-13) : pow2_exact(-12);
            double max_ori_w = (sl_slack < 0.008 && uh <= 0.5) ? pow2_exact(-6)
                             : ((uh <= 1.0) ? pow2_exact(-5) : pow2_exact(-3));
            if (sl.s0 > 0.0 && ((sl.s0 >= want_s0 && width <= max_ori_w) || width <= pow2_exact(-8))) {
              ori_parts[si].push_back(sl);
            } else {
              if (width <= pow2_exact(-10)) {
                std::lock_guard<std::mutex> lk(ori_mtx);
                if (!ori_fail.load()) {
                  std::ostringstream oss;
                  oss << "ORIGIN_SLAB_FAILED on row " << row.id << " [" << ul << "," << uh
                      << "]: mu0_lo=" << sl.mu0_lo << " vs target=" << row.mu0_t.h;
                  ori_err = oss.str();
                  ori_fail.store(true);
                }
                return;
              }
              double um = 0.5 * (ul + uh);
              queue.insert(queue.begin() + static_cast<ptrdiff_t>(qi), {ul, um});
              queue.insert(queue.begin() + static_cast<ptrdiff_t>(qi + 1), {um, uh});
            }
          }
        }
      });
    }
    for (auto& th : ths) th.join();
  }
  if (ori_fail.load()) {
    err_msg = ori_err;
    return false;
  }
  out.ori_slabs.clear();
  double global_mu0_lo = std::numeric_limits<double>::infinity();
  double global_mu0_hi = std::numeric_limits<double>::infinity();
  for (const auto& part : ori_parts) {
    for (const auto& sl : part) {
      out.ori_slabs.push_back(sl);
      global_mu0_lo = std::min(global_mu0_lo, sl.mu0_lo);
      global_mu0_hi = std::min(global_mu0_hi, sl.mu0_hi);
    }
  }
  out.mu0_lo = global_mu0_lo;
  out.mu0_hi = global_mu0_hi;
  // 2. Part B: Potential exterior slabs on [3, 10] (parallelized over 28 initial dyadic slabs of width 1/4):
  std::vector<std::pair<double, double>> pot_init;
  for (int i = 12; i < 40; ++i) pot_init.push_back({i / 4.0, (i + 1) / 4.0});   // [3, 10]
  std::vector<std::vector<PotSlabOut>> pot_parts(pot_init.size());
  std::atomic<size_t> pot_idx{0};
  std::atomic<bool> pot_fail{false};
  {
    int nw = std::max(1, std::min(num_threads, static_cast<int>(pot_init.size())));
    std::vector<std::thread> ths;
    for (int t = 0; t < nw; ++t) {
      ths.emplace_back([&]() {
        set_fe_upward();
        while (!pot_fail.load(std::memory_order_relaxed)) {
          size_t si = pot_idx.fetch_add(1);
          if (si >= pot_init.size()) break;
          std::vector<std::pair<double, double>> queue = {pot_init[si]};
          size_t qi = 0;
          while (qi < queue.size() && !pot_fail.load(std::memory_order_relaxed)) {
            auto [ul, uh] = queue[qi++];
            PotSlabOut ps = eval_pot_slab(row, ul, uh, nu_a, nu_b);
            if (check_sym2_psd_strict(row, ps.P.re, row.mu0_t.h) &&
                check_sym2_psd_strict(row, ps.P.im, row.mu0_t.h)) {
              pot_parts[si].push_back(ps);
            } else {
              if (uh - ul <= pow2_exact(-8)) {
                pot_fail.store(true);
                return;
              }
              double um = 0.5 * (ul + uh);
              queue.insert(queue.begin() + static_cast<ptrdiff_t>(qi), {ul, um});
              queue.insert(queue.begin() + static_cast<ptrdiff_t>(qi + 1), {um, uh});
            }
          }
        }
      });
    }
    for (auto& th : ths) th.join();
  }
  if (pot_fail.load()) {
    err_msg = "POT_SLAB_FAILED on row " + row.id;
    return false;
  }
  out.pot_slabs.clear();
  for (const auto& part : pot_parts) {
    for (const auto& ps : part) {
      out.pot_slabs.push_back(ps);
      global_mu0_lo = std::min(global_mu0_lo, sym2_lmin_lo(row, ps.P.re, 0.0));
      global_mu0_lo = std::min(global_mu0_lo, sym2_lmin_lo(row, ps.P.im, 0.0));
    }
  }
  global_mu0_lo = std::min(global_mu0_lo, row.mu0_tail_lo);
  out.mu0_lo = global_mu0_lo;

  // 3. Part D & Part E: Dyadic bulk slabs covering [0, 3], with LPT-ordered parallel sub-slab fan-out:
  std::vector<std::pair<double, double>> bulk_segs;
  for (int i = 0; i < 24; ++i) bulk_segs.push_back({i / 16.0, (i + 1) / 16.0});    // [0, 1.50]
  for (int i = 12; i < 24; ++i) bulk_segs.push_back({i / 8.0, (i + 1) / 8.0});     // [1.50, 3.00]

  const size_t n_bulk = bulk_segs.size();
  out.ray_slabs.resize(n_bulk);
  out.bulk_slabs.resize(n_bulk);

  struct BulkSubTask {
    size_t parent_idx;
    double ul, uh;
    double s0_min, slab_slack, s_bulk;
    RaySlabOut ray_res;
    BulkSlabOut bulk_res;
  };
  std::vector<BulkSubTask> sub_tasks;
  sub_tasks.reserve(n_bulk * 2);
  for (size_t idx = 0; idx < n_bulk; ++idx) {
    double pul = bulk_segs[idx].first;
    double puh = bulk_segs[idx].second;
    double s0_min = std::numeric_limits<double>::infinity();
    double slab_mu0_lo = std::numeric_limits<double>::infinity();
    bool first_os = true;
    for (const auto& os : out.ori_slabs) {
      if (os.uh > pul && os.ul < puh) {
        s0_min = std::min(s0_min, os.s0);
        slab_mu0_lo = std::min(slab_mu0_lo, os.mu0_lo);
        first_os = false;
      }
    }
    check_true(!first_os && s0_min < std::numeric_limits<double>::infinity() && s0_min > 0.0, "Missing s0_min on bulk slab");
    double slab_slack = sub_dn(slab_mu0_lo, row.mu0_t.h);
    double s_bulk = (row.b_t.h > 0.0 || pul >= 0.5) ? 0.0625 : 0.125;
    double want_w = (slab_slack < 0.0042 || (row.b_t.h > 0.20 && pul >= 0.625 && puh <= 1.625) || (row.mug_t.h < 0.08 && puh <= 1.625)) ? (1.0 / 64.0)
                  : ((slab_slack < 0.0075 || (row.b_t.h > 0.0 && pul >= 0.125 && puh <= 2.00) || row.mug_t.h < 0.18) ? (1.0 / 32.0)
                  : ((slab_slack < 0.020) ? (1.0 / 16.0) : 0.125));
    double pw = sub_up(puh, pul);
    int n_sub = 1;
    while (pw / static_cast<double>(n_sub) > want_w + 1e-12 && n_sub < 8) n_sub *= 2;
    double step_u = (puh - pul) / static_cast<double>(n_sub);  // exact dyadic power of 2
    for (int k = 0; k < n_sub; ++k) {
      BulkSubTask st{};
      st.parent_idx = idx;
      st.ul = pul + static_cast<double>(k) * step_u;
      st.uh = (k + 1 == n_sub) ? puh : (pul + static_cast<double>(k + 1) * step_u);
      st.s0_min = s0_min;
      st.slab_slack = slab_slack;
      st.s_bulk = s_bulk;
      sub_tasks.push_back(std::move(st));
    }
  }
  // Schedule tightest-slack sub-tasks first (LPT) so stragglers never starve threads at the tail:
  std::vector<size_t> task_order(sub_tasks.size());
  for (size_t i = 0; i < sub_tasks.size(); ++i) task_order[i] = i;
  std::stable_sort(task_order.begin(), task_order.end(), [&](size_t a, size_t b) {
    return sub_tasks[a].slab_slack < sub_tasks[b].slab_slack;
  });

  std::atomic<size_t> next_idx{0};
  std::atomic<bool> refuted{false};
  std::string refute_reason;
  std::mutex mtx;

  int n_workers = std::max(1, std::min(num_threads, static_cast<int>(sub_tasks.size())));
  std::vector<std::thread> workers;
  workers.reserve(static_cast<size_t>(n_workers));
  for (int tid = 0; tid < n_workers; ++tid) {
    workers.emplace_back([&]() {
      set_fe_upward();
      while (!refuted.load(std::memory_order_relaxed)) {
        size_t pos = next_idx.fetch_add(1);
        if (pos >= task_order.size()) break;
        BulkSubTask& st = sub_tasks[task_order[pos]];
        certify_bulk_and_ray_slab(row, st.ul, st.uh, nu_a, nu_b, st.s0_min, st.s_bulk, st.slab_slack,
                                  out.ori_slabs,
                                  st.ray_res, st.bulk_res,
                                  refuted, refute_reason, mtx);
      }
    });
  }
  for (auto& th : workers) th.join();

  if (refuted.load()) {
    err_msg = refute_reason;
    return false;
  }
  std::vector<bool> merged_init(n_bulk, false);
  for (auto& st : sub_tasks) {
    size_t pid = st.parent_idx;
    if (!merged_init[pid]) {
      out.ray_slabs[pid] = std::move(st.ray_res);
      out.ray_slabs[pid].ul = bulk_segs[pid].first;
      out.ray_slabs[pid].uh = bulk_segs[pid].second;
      out.bulk_slabs[pid] = std::move(st.bulk_res);
      out.bulk_slabs[pid].ul = bulk_segs[pid].first;
      out.bulk_slabs[pid].uh = bulk_segs[pid].second;
      merged_init[pid] = true;
    } else {
      out.ray_slabs[pid].total_boxes += st.ray_res.total_boxes;
      out.ray_slabs[pid].open_boxes += st.ray_res.open_boxes;
      out.ray_slabs[pid].worst_margin = std::max(out.ray_slabs[pid].worst_margin, st.ray_res.worst_margin);
      out.bulk_slabs[pid].closed_ext += st.bulk_res.closed_ext;
      out.bulk_slabs[pid].closed_ori += st.bulk_res.closed_ori;
      for (int li = 0; li < 3; ++li) out.bulk_slabs[pid].closed_amgm[li] += st.bulk_res.closed_amgm[li];
      out.bulk_slabs[pid].total_boxes += st.bulk_res.total_boxes;
      out.bulk_slabs[pid].open_boxes += st.bulk_res.open_boxes;
      out.bulk_slabs[pid].worst_margin = std::max(out.bulk_slabs[pid].worst_margin, st.bulk_res.worst_margin);
    }
  }
  for (size_t idx = 0; idx < n_bulk; ++idx) {
    if (out.ray_slabs[idx].open_boxes > 0 || out.bulk_slabs[idx].open_boxes > 0) {
      std::ostringstream oss;
      oss << "OPEN_BOXES_REMAINING on row " << row.id << " slab [" << bulk_segs[idx].first
          << "," << bulk_segs[idx].second << "]";
      err_msg = oss.str();
      return false;
    }
  }
  return true;
}

// ============================================================================
// 10. Compact Exact Hexfloat JSON Serializer & CLI Main
// ============================================================================
static void write_sym2_compact(std::ostream& os, const Sym2& s) {
  os << "[\"" << hex_d(s.a00.l) << "\",\"" << hex_d(s.a00.h) << "\",\""
     << hex_d(s.a01.l) << "\",\"" << hex_d(s.a01.h) << "\",\""
     << hex_d(s.a11.l) << "\",\"" << hex_d(s.a11.h) << "\"]";
}

int main(int argc, char** argv) {
  set_fe_upward();
  run_self_tests();

  std::string input_path, output_path, cpp_source_path;
  int num_threads = 6;
  bool expect_reject = false;

  for (int i = 1; i < argc; ++i) {
    std::string arg = argv[i];
    if (arg == "--input" && i + 1 < argc) input_path = argv[++i];
    else if (arg == "--output" && i + 1 < argc) output_path = argv[++i];
    else if (arg == "--cpp-source" && i + 1 < argc) cpp_source_path = argv[++i];
    else if (arg == "--threads" && i + 1 < argc) num_threads = parse_pos_int_strict(argv[++i]);
    else if (arg == "--expect-reject") expect_reject = true;
    else {
      std::fprintf(stderr,
                   "Usage: %s --input <rows.json> [--output <result.json>] [--cpp-source <certify_ab_secant.cpp>] [--threads N] [--expect-reject]\n",
                   argv[0]);
      return 1;
    }
  }
  if (input_path.empty()) {
    std::fprintf(stderr, "Missing --input <rows.json>\n");
    return 1;
  }

  std::ifstream ifs(input_path);
  check_true(static_cast<bool>(ifs), "Failed to open --input JSON");
  std::string content((std::istreambuf_iterator<char>(ifs)), std::istreambuf_iterator<char>());
  JParser parser{content, 0};
  JVal root = parser.parse_val();
  std::string suite_id = root.at("suite_id").s;
  const auto& rows_arr = root.at("rows").arr;
  check_true(!rows_arr.empty(), "Empty rows array");

  struct RowCertOut {
    RowSpec spec;
    std::vector<NuSubCert> nu_certs;
    double mu0_lo = 0.0, mu0_hi = 0.0;
    int64_t tot_3d = 0, tot_4d = 0;
  };
  std::vector<RowCertOut> results;
  results.reserve(rows_arr.size());

  for (const auto& rj : rows_arr) {
    RowSpec spec;
    spec.id = rj.at("id").s;
    spec.eps1_s = rj.at("eps1").s;
    spec.eta_s = rj.at("eta").s;
    spec.sA_s = rj.at("sigma_A").s;
    spec.sB_s = rj.at("sigma_B").s;
    spec.l_s = rj.at("l").s;
    spec.beta_s = rj.at("beta").s;
    spec.bA_s = rj.at("b_A").s;
    spec.bB_s = rj.at("b_B").s;
    spec.nu_lo_s = rj.at("nu_lo").s;
    spec.nu_hi_s = rj.at("nu_hi").s;
    spec.mu0_s = rj.at("mu0_target").s;
    spec.b_s = rj.at("b_target").s;
    spec.mug_s = rj.at("mu_glob_target").s;
    if (rj.has("nu_splits")) spec.nu_splits = parse_pos_int_strict(rj.at("nu_splits").s);
    init_row_spec(spec);

    // Build contiguous binary64 bracket covering [spec.nu_lo.l, spec.nu_hi.h]:
    int nsp = std::max(1, spec.nu_splits);
    double nu_span = spec.nu_hi.h - spec.nu_lo.l;
    if (nu_span < 1e-6) nsp = 1;
    else if (nu_span > 0.0045) nsp = std::max(nsp, 4);
    else if (nu_span > 0.0030) nsp = std::max(nsp, 3);
    std::vector<double> nu_edges(static_cast<size_t>(nsp + 1));
    nu_edges[0] = spec.nu_lo.l;
    nu_edges[static_cast<size_t>(nsp)] = spec.nu_hi.h;
    for (int k = 1; k < nsp; ++k) {
      double frac = static_cast<double>(k) / static_cast<double>(nsp);
      double edge = spec.nu_lo.l + frac * (spec.nu_hi.h - spec.nu_lo.l);
      nu_edges[static_cast<size_t>(k)] = std::min(spec.nu_hi.h, std::max(spec.nu_lo.l, edge));
    }

    RowCertOut rc;
    rc.spec = spec;
    rc.mu0_lo = std::numeric_limits<double>::infinity();
    rc.mu0_hi = std::numeric_limits<double>::infinity();

    for (int k = 0; k < nsp; ++k) {
      I nua(nu_edges[static_cast<size_t>(k)], nu_edges[static_cast<size_t>(k)]);
      I nub(nu_edges[static_cast<size_t>(k + 1)], nu_edges[static_cast<size_t>(k + 1)]);
      NuSubCert sc;
      std::string err;
      if (!certify_nu_subinterval(spec, nua, nub, num_threads, sc, err)) {
        std::fprintf(stdout, "CERTIFIER_REJECT row=%s reason=%s\n", spec.id.c_str(), err.c_str());
        return expect_reject ? 0 : 2;
      }
      rc.mu0_lo = std::min(rc.mu0_lo, sc.mu0_lo);
      rc.mu0_hi = std::min(rc.mu0_hi, sc.mu0_hi);
      for (const auto& rs : sc.ray_slabs) rc.tot_3d += rs.total_boxes;
      for (const auto& bs : sc.bulk_slabs) rc.tot_4d += bs.total_boxes;
      rc.nu_certs.push_back(std::move(sc));
    }

    std::fprintf(stderr, "[PASS] Row %s: mu0 in [%.6f, %.6f], target=%s (b=%s, mug=%s), 3D=%lld, 4D=%lld\n",
                 spec.id.c_str(), rc.mu0_lo, rc.mu0_hi, spec.mu0_s.c_str(),
                 spec.b_s.c_str(), spec.mug_s.c_str(),
                 static_cast<long long>(rc.tot_3d), static_cast<long long>(rc.tot_4d));
    std::fflush(stderr);
    results.push_back(std::move(rc));
  }

  if (expect_reject) {
    std::fprintf(stderr, "ERROR: --expect-reject was set, but all rows PASSED!\n");
    return 3;
  }

  if (!output_path.empty()) {
    std::string input_sha = sha256::hash_bytes(reinterpret_cast<const uint8_t*>(content.data()), content.size());
    std::string cpp_sha;
    if (!cpp_source_path.empty()) {
      cpp_sha = sha256::hash_file_or_empty(cpp_source_path);
      check_true(!cpp_sha.empty(), "Failed to read --cpp-source for SHA-256");
    } else {
      size_t slash = input_path.find_last_of("/\\");
      std::string dir = (slash == std::string::npos) ? "." : input_path.substr(0, slash);
      cpp_sha = sha256::hash_file_or_empty(dir + "/certify_ab_secant.cpp");
      if (cpp_sha.empty()) cpp_sha = sha256::hash_file_or_empty("certify_ab_secant.cpp");
    }
    check_true(cpp_sha.size() == 64 && input_sha.size() == 64,
               "Could not locate certify_ab_secant.cpp for SHA-256 receipt binding (pass --cpp-source)");
    std::ofstream ofs(output_path);
    check_true(static_cast<bool>(ofs), "Failed to open --output file");
    ofs << "{\"format\":\"ab-secant-h5-v1\",\"agent_id\":\"gemini-41f5\",\"suite_id\":\"" << suite_id
        << "\",\"cpp_sha256\":\"" << cpp_sha << "\",\"input_sha256\":\"" << input_sha
        << "\",\"self_tests_passed\":true,\"u_pot_cutoff\":\"" << hex_d(3.0)
        << "\",\"u_tail_cutoff\":\"" << hex_d(10.0)
        << "\",\"s_tail_analytic\":\"" << hex_d(24.0)
        << "\",\"amp_exterior_radius\":\"" << hex_d(8.0)
        << "\",\"rows\":[";
    for (size_t ri = 0; ri < results.size(); ++ri) {
      if (ri > 0) ofs << ",";
      const auto& rc = results[ri];
      const auto& sp = rc.spec;
      ofs << "{\"id\":\"" << sp.id << "\",\"eps1\":\"" << sp.eps1_s << "\",\"eta\":\"" << sp.eta_s
          << "\",\"sigma_A\":\"" << sp.sA_s << "\",\"sigma_B\":\"" << sp.sB_s
          << "\",\"l\":\"" << sp.l_s << "\",\"beta\":\"" << sp.beta_s
          << "\",\"b_A\":\"" << sp.bA_s << "\",\"b_B\":\"" << sp.bB_s
          << "\",\"nu_lo\":\"" << sp.nu_lo_s << "\",\"nu_hi\":\"" << sp.nu_hi_s
          << "\",\"mu0_target\":\"" << sp.mu0_s << "\",\"b_target\":\"" << sp.b_s
          << "\",\"mu_glob_target\":\"" << sp.mug_s
          << "\",\"mu0_enclosure\":[\"" << hex_d(rc.mu0_lo) << "\",\"" << hex_d(rc.mu0_hi) << "\"]"
          << ",\"total_3d_boxes\":" << rc.tot_3d << ",\"total_4d_boxes\":" << rc.tot_4d
          << ",\"nu_subcerts\":[";
      for (size_t si = 0; si < rc.nu_certs.size(); ++si) {
        if (si > 0) ofs << ",";
        const auto& sc = rc.nu_certs[si];
        ofs << "{\"nu_a\":\"" << sc.nu_a_hex << "\",\"nu_b\":\"" << sc.nu_b_hex << "\",\"ori_slabs\":[";
        for (size_t oi = 0; oi < sc.ori_slabs.size(); ++oi) {
          if (oi > 0) ofs << ",";
          const auto& os = sc.ori_slabs[oi];
          // Compact tuple: [ul, uh, M_re(6), M_im(6), B_cub_hi, s0_valid_lo, s0]
          ofs << "[\"" << hex_d(os.ul) << "\",\"" << hex_d(os.uh) << "\",";
          write_sym2_compact(ofs, os.M.re);
          ofs << ",";
          write_sym2_compact(ofs, os.M.im);
          ofs << ",\"" << hex_d(os.B_cub_hi) << "\",\"" << hex_d(os.s0_valid_lo) << "\",\"" << hex_d(os.s0) << "\"]";
        }
        ofs << "],\"pot_slabs\":[";
        for (size_t pi = 0; pi < sc.pot_slabs.size(); ++pi) {
          if (pi > 0) ofs << ",";
          const auto& ps = sc.pot_slabs[pi];
          // Compact tuple: [ul, uh, P_re(6), P_im(6)]
          ofs << "[\"" << hex_d(ps.ul) << "\",\"" << hex_d(ps.uh) << "\",";
          write_sym2_compact(ofs, ps.P.re);
          ofs << ",";
          write_sym2_compact(ofs, ps.P.im);
          ofs << "]";
        }
        ofs << "],\"ray_slabs\":[";
        for (size_t di = 0; di < sc.ray_slabs.size(); ++di) {
          if (di > 0) ofs << ",";
          const auto& rs = sc.ray_slabs[di];
          // Compact tuple: [ul, uh, [eta_n, eta_d], [rho_n, rho_d], [radii...], total_boxes, open_boxes, worst_margin]
          ofs << "[\"" << hex_d(rs.ul) << "\",\"" << hex_d(rs.uh) << "\",[" << rs.eta_num << "," << rs.eta_den
              << "],[" << rs.rho_num << "," << rs.rho_den << "],[";
          for (size_t rri = 0; rri < rs.radii.size(); ++rri) {
            if (rri > 0) ofs << ",";
            ofs << "\"" << hex_d(rs.radii[rri]) << "\"";
          }
          ofs << "]," << rs.total_boxes << "," << rs.open_boxes << ",\"" << hex_d(rs.worst_margin) << "\"]";
        }
        ofs << "],\"bulk_slabs\":[";
        for (size_t bi = 0; bi < sc.bulk_slabs.size(); ++bi) {
          if (bi > 0) ofs << ",";
          const auto& bs = sc.bulk_slabs[bi];
          // Compact tuple: [ul, uh, s_bulk, closed_ext, closed_ori, [c0, c1, c2], total_boxes, open_boxes, worst_margin]
          ofs << "[\"" << hex_d(bs.ul) << "\",\"" << hex_d(bs.uh) << "\",\"" << hex_d(bs.s_bulk) << "\","
              << bs.closed_ext << "," << bs.closed_ori << ",[" << bs.closed_amgm[0] << ","
              << bs.closed_amgm[1] << "," << bs.closed_amgm[2] << "]," << bs.total_boxes << ","
              << bs.open_boxes << ",\"" << hex_d(bs.worst_margin) << "\"]";
        }
        ofs << "]}";
      }
      ofs << "]}";
    }
    ofs << "]}\n";
  }
  return 0;
}
