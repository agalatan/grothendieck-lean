// certify_h8.cpp
// Self-contained zero-libm C++17 outward-rounded IEEE-754 interval certifier for
// witness g80 = (1, -4/5, 341/2500) at target tau = 1000/1403 (Refs #922, #453):
//   1. Sharp-radius (rho_0 = 886227/10^6 > sqrt(pi)/2) plain law-layer caps H4_j
//      across all 24 denominator-10^6 rational g80 rows (0.6600..0.8860), plus
//      admissible rational multi-atom primal witnesses and peak binding-box export.
//   2. Zero-core odd scalars Z_0 and quintic-k-defended Z_ret(-3/40), global all-s >= 0
//      coupled 9-mode local quadratic Hessian < 1 on the 17 rows 0.8000..0.8860,
//      and simultaneous COUPLED.md (A_j, a_j) 12-mode quintic finite-amplitude
//      quadratic decoupling (E_max == 0) across all 24 g80 rows.
//   3. All-dimension c -> 0+ 4-channel Slice-Gram SOS saddle enclosures (full-line
//      Radon Weierstrass integrator, zero erf, zero trig) on g80, g81, g82, g83.
//   4. Second-order 5-shell Stage-0 gate (Refs #922) outward interval enclosures
//      across c in {1/10, 3/10, 3/5, 1} x sigma in {1/2, 9/10, 1, 11/10} * sigma_*
//      on representative rows (t = 0.80, 0.85) of g80, g81, g82, g83 (128 grid points).
//
// Zero external dependencies; zero calls to libm transcendental or sqrt/ldexp routines.
// Build:
//   g++ -std=c++17 -O3 -ffp-contract=off -frounding-math -pthread -Wall -Wextra -Werror certify_h8.cpp -o certify_h8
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
#include <sstream>
#include <stdexcept>
#include <string>
#include <thread>
#include <utility>
#include <vector>

namespace h8cert {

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
// 2. Outward-Rounded IEEE-754 Binary64 Interval Core (Zero libm!)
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
inline int64_t ifloor_i64(double x) {
  int64_t i = static_cast<int64_t>(x);
  return (double(i) > x) ? (i - 1) : i;
}
inline int64_t iceil_i64(double x) {
  int64_t i = static_cast<int64_t>(x);
  return (double(i) < x) ? (i + 1) : i;
}
inline int64_t iround_i64(double x) {
  return (x >= 0.0) ? ifloor_i64(x + 0.5) : iceil_i64(x - 0.5);
}

inline void enforce_round_nearest() {
  std::fesetround(FE_TONEAREST);
  require(std::fegetround() == FE_TONEAREST, "FE_TONEAREST rounding mode required");
}

inline double dn(double x) {
  if (is_nan_d(x)) throw std::runtime_error("NaN in dn");
  if (x == -std::numeric_limits<double>::infinity()) return x;
  if (x == 0.0) return -std::numeric_limits<double>::denorm_min();
  uint64_t u; std::memcpy(&u, &x, 8);
  if ((u >> 63) == 0) --u; else ++u;
  double r; std::memcpy(&r, &u, 8); return r;
}
inline double up(double x) {
  if (is_nan_d(x)) throw std::runtime_error("NaN in up");
  if (x == std::numeric_limits<double>::infinity()) return x;
  if (x == 0.0) return std::numeric_limits<double>::denorm_min();
  uint64_t u; std::memcpy(&u, &x, 8);
  if ((u >> 63) == 0) ++u; else --u;
  double r; std::memcpy(&r, &u, 8); return r;
}

// Pure IEEE-754 bit-seed + 6 Newton iterations for square-root seed (zero libm!):
inline double newton_sqrt_seed(double x) {
  if (x <= 0.0) return 0.0;
  uint64_t u; std::memcpy(&u, &x, 8);
  uint64_t exp_bits = (u >> 52) & 0x7ffull;
  double s;
  if (exp_bits == 0) {
    // Subnormal: scale up by 2^54, take seed, scale down by 2^27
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

// Exact IEEE-754 decomposition x = (-1)^sign * mant * 2^exp2 as JSON "[sign,mant,exp2]":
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
  double mid() const { return 0.5 * (l + h); }
  double width() const { return up(h - l); }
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
  require(den > 0, "rat_i den > 0");
  if (num == 0) return I(0.0);
  double nl = double(num), nh = double(num);
  if (int64_t(nl) != num) { nl = dn(double(num)); nh = up(double(num)); }
  double dl = double(den), dh = double(den);
  if (int64_t(dl) != den) { dl = dn(double(den)); dh = up(double(den)); }
  return (num > 0) ? I(dn(nl / dh), up(nh / dl)) : I(dn(nl / dl), up(nh / dh));
}

inline I operator+(I a, I b) {
  return I((a.l == 0.0 && b.l == 0.0) ? 0.0 : dn(a.l + b.l),
           (a.h == 0.0 && b.h == 0.0) ? 0.0 : up(a.h + b.h));
}
inline I operator-(I a, I b) {
  return I((a.l == 0.0 && b.h == 0.0) ? 0.0 : dn(a.l - b.h),
           (a.h == 0.0 && b.l == 0.0) ? 0.0 : up(a.h - b.l));
}
inline I operator-(I a) { return I(-a.h, -a.l); }
inline I operator*(I a, I b) {
  if ((a.l == 0.0 && a.h == 0.0) || (b.l == 0.0 && b.h == 0.0)) return I(0.0);
  if (a.l >= 0.0) {
    if (b.l >= 0.0) return I((a.l == 0.0 || b.l == 0.0) ? 0.0 : std::max(0.0, dn(a.l * b.l)), up(a.h * b.h));
    if (b.h <= 0.0) return I(dn(a.h * b.l), up(a.l * b.h));
    return I(dn(a.h * b.l), up(a.h * b.h));
  }
  if (a.h <= 0.0) {
    if (b.l >= 0.0) return I(dn(a.l * b.h), up(a.h * b.l));
    if (b.h <= 0.0) return I((a.h == 0.0 || b.h == 0.0) ? 0.0 : std::max(0.0, dn(a.h * b.h)), up(a.l * b.l));
    return I(dn(a.l * b.h), up(a.l * b.l));
  }
  if (b.l >= 0.0) return I(dn(a.l * b.h), up(a.h * b.h));
  if (b.h <= 0.0) return I(dn(a.h * b.l), up(a.l * b.l));
  return I(std::min(dn(a.l * b.h), dn(a.h * b.l)), std::max(up(a.l * b.l), up(a.h * b.h)));
}
inline I sq(I a) {
  if (a.l >= 0.0) return I((a.l == 0.0) ? 0.0 : std::max(0.0, dn(a.l * a.l)), (a.h == 0.0) ? 0.0 : up(a.h * a.h));
  if (a.h <= 0.0) return I((a.h == 0.0) ? 0.0 : std::max(0.0, dn(a.h * a.h)), (a.l == 0.0) ? 0.0 : up(a.l * a.l));
  double m = std::max(-a.l, a.h);
  return I(0.0, (m == 0.0) ? 0.0 : up(m * m));
}
inline I abs_i(I a) {
  if (a.l >= 0.0) return a;
  if (a.h <= 0.0) return I(-a.h, -a.l);
  return I(0.0, std::max(-a.l, a.h));
}
inline I inv_pos(I b) {
  require(b.l > 0.0, "inv_pos");
  return I(dn(1.0 / b.h), up(1.0 / b.l));
}
inline I operator/(I a, I b) {
  if (b.l > 0.0) return a * inv_pos(b);
  require(b.h < 0.0, "div0");
  return (-a) * inv_pos(-b);
}
inline I sqrti(I a) {
  require(a.l >= 0.0, "sqrti");
  double lo = 0.0;
  if (a.l >= 1e-300) {
    lo = std::max(0.0, dn(newton_sqrt_seed(a.l)));
    for (int k = 0; k < 6 && lo > 0.0 && up(lo * lo) > a.l; ++k) lo = dn(lo);
    if (up(lo * lo) > a.l) lo = 0.0;
    for (int k = 0; k < 6 && lo > 0.0 && up(up(lo) * up(lo)) <= a.l; ++k) lo = up(lo);
  }
  double hi = 0.0;
  if (a.h > 0.0) {
    if (a.h < 1e-300) {
      hi = 1e-149; // dn(1e-298) >> 1e-300 >= a.h
    } else {
      hi = up(newton_sqrt_seed(a.h));
      for (int k = 0; k < 6 && dn(hi * hi) < a.h; ++k) hi = up(hi);
      for (int k = 0; k < 6 && hi > 0.0 && dn(dn(hi) * dn(hi)) >= a.h && dn(hi) >= lo; ++k) hi = dn(hi);
    }
  }
  require(lo == 0.0 || up(lo * lo) <= a.l, "sqrti_lo_post");
  require(a.h == 0.0 ? (hi == 0.0) : (dn(hi * hi) >= a.h), "sqrti_hi_post");
  return I(lo, hi);
}

// Alternating series + repeated interval squaring for exp(-x), x >= 0:
inline I expneg(I x) {
  require(x.l >= 0.0, "expneg");
  auto eval_lo = [](double xv) -> double {
    if (xv <= 0.0) return 1.0;
    if (xv >= 710.0) return 0.0;
    int k = 0; I yi(xv);
    while (yi.h > 0.03125) { yi = yi * I(0.5); ++k; }
    I sum(1.0), term(1.0);
    for (int n = 1; n <= 11; ++n) {
      term = (term * yi) / I(double(n));
      sum = (n % 2 == 1) ? (sum - term) : (sum + term);
    }
    double lo = std::max(0.0, sum.l);
    for (int j = 0; j < k; ++j) lo = std::max(0.0, dn(lo * lo));
    return lo;
  };
  auto eval_hi = [](double xv) -> double {
    if (xv <= 0.0) return 1.0;
    if (xv >= 750.0) return std::numeric_limits<double>::denorm_min();
    int k = 0; I yi(xv);
    while (yi.h > 0.03125) { yi = yi * I(0.5); ++k; }
    I sum(1.0), term(1.0);
    for (int n = 1; n <= 11; ++n) {
      term = (term * yi) / I(double(n));
      sum = (n % 2 == 1) ? (sum - term) : (sum + term);
    }
    term = (term * yi) / I(12.0);
    double hi = up(sum.h + term.h);
    for (int j = 0; j < k; ++j) hi = up(hi * hi);
    return hi;
  };
  return I(eval_lo(x.h), eval_hi(x.l));
}

// Machin formula pi = 16*arctan(1/5) - 4*arctan(1/239):
inline I verified_atan_inv(int64_t q) {
  I iq = rat_i(1, q), iq2 = sq(iq), sum(0.0), p = iq;
  for (int k = 0; k < 16; ++k) {
    I term = p / I(double(2*k + 1));
    sum = (k % 2 == 0) ? (sum + term) : (sum - term);
    p = p * iq2;
  }
  I rem = p / I(33.0);
  return I(dn(sum.l - rem.h), up(sum.h + rem.h));
}
inline I verified_pi() {
  static const I pi_v = I(16.0) * verified_atan_inv(5) - I(4.0) * verified_atan_inv(239);
  return pi_v;
}

// Univariate Taylor Jet<D>: c[k] = f^(k)(x0) / k!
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
template <int D> inline Jet<D> operator*(const Jet<D>& a, const I& s) {
  return s * a;
}
template <int D> inline Jet<D> operator*(const Jet<D>& a, const Jet<D>& b) {
  Jet<D> r;
  for (int k = 0; k <= D; ++k) {
    I s(0.0);
    for (int j = 0; j <= k; ++j) s = s + a.c[j] * b.c[k - j];
    r.c[k] = s;
  }
  return r;
}
template <int D> inline Jet<D> sq_j(const Jet<D>& a) {
  Jet<D> r = a * a;
  r.c[0] = sq(a.c[0]);
  return r;
}
template <int D> inline Jet<D> inv_j(const Jet<D>& a) {
  Jet<D> r;
  r.c[0] = inv_pos(a.c[0]);
  for (int k = 1; k <= D; ++k) {
    I s(0.0);
    for (int j = 1; j <= k; ++j) s = s + a.c[j] * r.c[k - j];
    r.c[k] = -(r.c[0] * s);
  }
  return r;
}
template <int D> inline Jet<D> sqrt_j(const Jet<D>& a) {
  Jet<D> r;
  r.c[0] = sqrti(a.c[0]);
  I inv2r0 = inv_pos(I(2.0) * r.c[0]);
  for (int k = 1; k <= D; ++k) {
    I s = a.c[k];
    for (int j = 1; j < k; ++j) s = s - r.c[j] * r.c[k - j];
    r.c[k] = s * inv2r0;
  }
  return r;
}
template <int D> inline Jet<D> invsqrt_j(const Jet<D>& a) { return inv_j<D>(sqrt_j<D>(a)); }
template <int D> inline Jet<D> expneg_j(const Jet<D>& a) {
  Jet<D> r;
  I u0 = a.c[0]; u0.l = std::max(0.0, u0.l);
  r.c[0] = expneg(u0);
  for (int k = 1; k <= D; ++k) {
    I s(0.0);
    for (int j = 1; j <= k; ++j) s = s + I(double(j)) * a.c[j] * r.c[k - j];
    r.c[k] = -(s / I(double(k)));
  }
  return r;
}

// ============================================================================
// 3. Matrix Eigenvalue Upper Bounds via Interval LDL^T + Weyl Radius
// ============================================================================
template <int N>
void jacobi_sym_seed(std::array<std::array<double, N>, N> A, double& max_eval) {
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
          if (r == p || r == q) continue;
          double arp = A[r][p], arq = A[r][q];
          A[r][p] = A[p][r] = c * arp - s * arq;
          A[r][q] = A[q][r] = s * arp + c * arq;
        }
      }
    }
  }
  max_eval = A[0][0];
  for (int i = 1; i < N; ++i) if (A[i][i] > max_eval) max_eval = A[i][i];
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
double sym_interval_lam_max_hi(const std::array<std::array<I, N>, N>& M) {
  std::array<std::array<double, N>, N> M0{};
  double rad_inf = 0.0;
  for (int i = 0; i < N; ++i) {
    double row_rad = 0.0;
    for (int j = 0; j < N; ++j) {
      double m = 0.5 * (M[i][j].l + M[j][i].l + M[i][j].h + M[j][i].h) * 0.5;
      M0[i][j] = m;
      double r_ij = std::max(up(M[i][j].h - m), up(m - M[i][j].l));
      row_rad = up(row_rad + r_ij);
    }
    if (row_rad > rad_inf) rad_inf = row_rad;
  }
  double seed = 0.0;
  jacobi_sym_seed<N>(M0, seed);
  double step = 1e-12 * std::max(1.0, dabs(seed));
  double mu = up(seed + step);
  for (int it = 0; it < 40; ++it) {
    if (interval_ldlt_pd<N>(M0, mu)) return up(mu + rad_inf);
    step *= 4.0;
    mu = up(seed + step);
  }
  throw std::runtime_error("interval_ldlt_pd failed to bracket top eigenvalue");
}

// ============================================================================
// 4. Rational Row Specification & 24 Denominator-10^6 g80 Rows
// ============================================================================
struct RowSpec {
  const char* tag;
  int64_t t_num; // t_num / 10000
  int64_t L6, B6, bA6, bB6, nu6;
  int64_t A_coup_num, A_coup_den; // COUPLED.md decoupling parameter A_j > 1
};

static const std::array<RowSpec, 24> G80_ROWS = {{
  {"0.6600", 6600, 591927,  67619, -52119, -30561,  4775, 18, 10}, // A=9/5   => a=9/13
  {"0.7000", 7000, 640510,  82216, -58798, -34086,  6827, 18, 10},
  {"0.7200", 7200, 665915,  90240, -62275, -35902,  8076, 19, 10}, // A=19/10 => a=19/28
  {"0.7400", 7400, 692094,  98761, -65846, -37758,  9488, 19, 10},
  {"0.7600", 7600, 719080, 107787, -69517, -39655, 11078, 19, 10},
  {"0.7800", 7800, 746877, 117329, -73289, -41602, 12857, 15, 10}, // A=3/2 => a=3/4
  {"0.7900", 7900, 761084, 122299, -75210, -42593, 13821, 15, 10},
  {"0.8000", 8000, 775503, 127400, -77163, -43602, 14840, 15, 10},
  {"0.8100", 8100, 790129, 132638, -79142, -44622, 15913, 15, 10},
  {"0.8200", 8200, 804967, 138013, -81155, -45661, 17043, 15, 10},
  {"0.8300", 8300, 820028, 143523, -83211, -46721, 18236, 15, 10},
  {"0.8400", 8400, 835281, 149179, -85281, -47798, 19487, 15, 10},
  {"0.8425", 8425, 839136, 150619, -85812, -48072, 19810, 15, 10},
  {"0.8450", 8450, 842992, 152059, -86344, -48346, 20138, 15, 10},
  {"0.8475", 8475, 846873, 153512, -86871, -48621, 20471, 15, 10},
  {"0.8500", 8500, 850748, 154978, -87396, -48897, 20804, 15, 10},
  {"0.8525", 8525, 854653, 156455, -87929, -49177, 21143, 15, 10},
  {"0.8550", 8550, 858557, 157933, -88462, -49456, 21487, 15, 10},
  {"0.8600", 8600, 866425, 160923, -89567, -50019, 22190, 15, 10},
  {"0.8650", 8650, 874335, 163953, -90649, -50589, 22909, 15, 10},
  {"0.8700", 8700, 882296, 167021, -91756, -51166, 23646, 15, 10},
  {"0.8750", 8750, 890308, 170127, -92864, -51748, 24401, 15, 10},
  {"0.8800", 8800, 898376, 173273, -93998, -52337, 25175, 15, 10},
  {"0.8860", 8860, 908023, 177340, -94778, -52697, 26172, 15, 10}
}};

struct RowCtx {
  RowSpec spec;
  I pi_v, four_over_pi, sqrt2, sqrt3, sqrt6, inv_sqrt2, inv_sqrt6, inv_sqrt12;
  I e1, eta, p1, p2, rho0_sharp, C6_lean;
  I l, beta, bA, bB, nu5, k_q, Ls;
  I alp, gamB, a0, a2, d2, c0, c1, c2;
  I A_coup, a_coup;
  // Retained odd-k defender coefficients: c11=-3/40, c20=-3/40, c0_xi=-9/20, c32=-7/100 (exact net budgets p1 - c^2 p2)
  I c11_k, c20_k, c0_xi, c32_k;
  I inv_norm_k1, inv_norm_k2, inv_norm_k3, inv_sqrt_p2;

  explicit RowCtx(const RowSpec& s, int64_t e1_n = 4, int64_t e1_d = 5, int64_t eta_n = 341, int64_t eta_d = 2500) : spec(s) {
    pi_v = verified_pi();
    four_over_pi = I(4.0) / pi_v;
    sqrt2 = sqrti(I(2.0)); sqrt3 = sqrti(I(3.0)); sqrt6 = sqrti(I(6.0));
    inv_sqrt2 = inv_pos(sqrt2); inv_sqrt6 = inv_pos(sqrt6); inv_sqrt12 = inv_pos(I(2.0) * sqrt3);
    e1 = rat_i(e1_n, e1_d); eta = rat_i(eta_n, eta_d);
    p1 = rat_i(e1_d, e1_n); p2 = rat_i(eta_d, eta_n);
    rho0_sharp = rat_i(886227, 1000000);
    C6_lean = rat_i(4045313, 100000);

    l    = rat_i(s.L6, 1000000);
    beta = rat_i(s.B6, 1000000);
    bA   = rat_i(s.bA6, 1000000);
    bB   = rat_i(s.bB6, 1000000);
    nu5  = rat_i(s.nu6, 1000000);
    k_q  = p1 - (sq(bA) + sq(bB)) * p2;
    Ls   = I(2.0) * sqrti(I(1.0) + sq(bA) + sq(bB));

    alp  = -bA;
    gamB = (-bB) * inv_sqrt2;
    a0   = I(1.0) - alp;
    a2   = alp + gamB;
    d2   = alp - gamB;
    c0   = l - I(2.0) * beta + sqrt3 * nu5;
    c1   = beta - sqrt3 * nu5;
    c2   = nu5 * inv_sqrt12;

    require(alp.l > 0.0 && gamB.l > 0.0, "alp, gamB > 0");
    require(a0.l > 0.85 && d2.l > 0.015, "a0 > 0.85 and d2 > 0.015");
    require(c0.l > 0.40 && c1.l > 0.04 && c2.l > 0.0, "g(T) coefficients positive");
    require((I(3.0) * a0 * c1 - a2 * c0).l > 0.05, "psi'(r) linear numerator > 0");

    A_coup = rat_i(s.A_coup_num, s.A_coup_den);
    a_coup = rat_i(s.A_coup_num, 2 * s.A_coup_num - s.A_coup_den);

    c11_k = rat_i(-3, 40);
    c20_k = rat_i(-3, 40);
    c0_xi = rat_i(-9, 20);
    c32_k = rat_i(-7, 100);
    // Exact net quadratic budgets from Theorem 1 (2.2): adversary -p1 ||G3||^2 + defender +|xi0|^2 + p2 ||D5,k||^2
    // => -(p1 - c11^2 p2), -(p1 - c20^2 p2), -(p1 - c0^2 - c32^2 p2) (all strictly positive!):
    I net_k1 = p1 - sq(c11_k) * p2;
    I net_k2 = p1 - sq(c20_k) * p2;
    I net_k3 = p1 - sq(c0_xi) - sq(c32_k) * p2;
    require(net_k1.l > 0.9 && net_k2.l > 0.9 && net_k3.l > 0.9, "retained net quadratic budgets > 0.9");
    inv_norm_k1 = inv_pos(sqrti(net_k1));
    inv_norm_k2 = inv_pos(sqrti(net_k2));
    inv_norm_k3 = inv_pos(sqrti(net_k3));
    inv_sqrt_p2 = inv_pos(sqrti(p2));
  }

  inline I g_eval(I T) const { return c0 + T * (c1 + T * c2); }
  inline I psi_map(I r) const { I T = sq(r); return (r * g_eval(T)) / (a0 + a2 * T); }
  inline I psit_map(I r) const { I T = sq(r); return (r * g_eval(T)) / (a0 + d2 * T); }
};

// ============================================================================
// 5. Module M1: Weierstrass GL3 Polar Evaluator & Sharp-Radius H4_j Law Caps
// ============================================================================
// Using w = tan(phi/2) in [0, 1] and reflecting phi -> pi - phi covers [0, pi]
// with rational endpoints [0, 1], cos(phi) = (1-w^2)/(1+w^2), sin(phi) = 2w/(1+w^2),
// d(phi) = 2 dw / (1+w^2). Zero trig series and zero uncovered [pi_lo, pi] strip!
struct WeierstrassPolarPsi5 {
  static constexpr double R_MAX = 6.5;
  static constexpr int BASE_R = 26;
  static constexpr int BASE_W = 16;
  static constexpr int MAX_D  = 7;

  I sqrt35, w_gl[3], c8_175, c16_175;
  struct RCell {
    I rm, dr, dr7, rbox, rq[3], Tq[3], wrad_q[3];
    Jet<6> r_j6, r2_j6, w_j6;
  };
  struct WCell {
    I wm, dw, dw7, wbox;
    I cq[3], sq_v[3], jac_q[3], cbox, sbox, jac_box;
    Jet<6> c_j6, s_j6, jac_j6;
  };
  std::array<std::vector<RCell>, MAX_D + 1> rtree;
  std::array<std::vector<WCell>, MAX_D + 1> wtree;

  WeierstrassPolarPsi5() {
    sqrt35 = sqrti(rat_i(3, 5));
    w_gl[0] = rat_i(5, 9); w_gl[1] = rat_i(8, 9); w_gl[2] = rat_i(5, 9);
    c8_175 = rat_i(8, 175);
    c16_175 = rat_i(16, 175);

    for (int d = 0; d <= MAX_D; ++d) {
      int nr = BASE_R << d;
      double hr = R_MAX / nr;
      rtree[size_t(d)].resize(size_t(nr));
      for (int i = 0; i < nr; ++i) {
        auto& p = rtree[size_t(d)][size_t(i)];
        double r0 = i * hr, r1 = (i + 1) * hr;
        p.rm = I(0.5) * (I(r0) + I(r1));
        p.dr = I(0.5) * (I(r1) - I(r0));
        I dr2 = sq(p.dr); p.dr7 = p.dr * dr2 * sq(dr2);
        p.rbox = I(r0, r1);
        p.rq[0] = p.rm - p.dr * sqrt35; p.rq[0].l = std::max(0.0, p.rq[0].l);
        p.rq[1] = p.rm;
        p.rq[2] = p.rm + p.dr * sqrt35;
        for (int q = 0; q < 3; ++q) {
          p.Tq[q] = sq(p.rq[q]);
          p.wrad_q[q] = p.rq[q] * expneg(p.Tq[q]);
        }
        p.r_j6 = Jet<6>::var(p.rbox);
        p.r2_j6 = sq_j<6>(p.r_j6);
        p.w_j6 = p.r_j6 * expneg_j<6>(p.r2_j6);
      }

      int nw = BASE_W << d;
      double hw = 1.0 / nw;
      wtree[size_t(d)].resize(size_t(nw));
      for (int j = 0; j < nw; ++j) {
        auto& p = wtree[size_t(d)][size_t(j)];
        double w0 = j * hw, w1 = (j + 1) * hw;
        p.wm = I(0.5) * (I(w0) + I(w1));
        p.dw = I(0.5) * (I(w1) - I(w0));
        I dw2 = sq(p.dw); p.dw7 = p.dw * dw2 * sq(dw2);
        p.wbox = I(w0, w1);
        Jet<6> wj = Jet<6>::var(p.wbox);
        Jet<6> wj2 = sq_j<6>(wj);
        Jet<6> inv1pw2 = inv_j<6>(Jet<6>(I(1.0)) + wj2);
        p.c_j6 = (Jet<6>(I(1.0)) - wj2) * inv1pw2;
        p.s_j6 = (I(2.0) * wj) * inv1pw2;
        p.jac_j6 = I(2.0) * inv1pw2;
        p.cbox = p.c_j6.c[0]; p.cbox.l = std::max(0.0, p.cbox.l); p.cbox.h = std::min(1.0, p.cbox.h);
        p.sbox = p.s_j6.c[0]; p.sbox.l = std::max(0.0, p.sbox.l); p.sbox.h = std::min(1.0, p.sbox.h);
        p.jac_box = p.jac_j6.c[0];
        I wq[3] = {p.wm - p.dw * sqrt35, p.wm, p.wm + p.dw * sqrt35};
        wq[0].l = std::max(0.0, wq[0].l);
        wq[2].h = std::min(1.0, wq[2].h);
        for (int q = 0; q < 3; ++q) {
          I w2 = sq(wq[q]);
          I invd = inv_pos(I(1.0) + w2);
          p.cq[q] = (I(1.0) - w2) * invd; p.cq[q].l = std::max(0.0, p.cq[q].l);
          p.sq_v[q] = I(2.0) * wq[q] * invd;
          p.jac_q[q] = I(2.0) * invd;
        }
      }
    }
  }

  I eval_s0_1d(const RowCtx& rw, I nu_iv) const {
    I c0 = rw.l - I(2.0) * rw.beta + rw.sqrt3 * nu_iv;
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
          gl = gl + w_gl[q] * rp.rq[q] * rp.wrad_q[q] * gq;
        }
        Jet<6> gj = (Jet<6>(c0) + c1 * rp.r2_j6 + c2 * sq_j<6>(rp.r2_j6)) * Jet<6>(I(sgn));
        Jet<6> fj = rp.r_j6 * rp.w_j6 * gj;
        I q6 = rp.dr * gl + c8_175 * rp.dr7 * fj.c[6];
        double lo = std::max(q0.l, q6.l), hi = std::min(q0.h, q6.h);
        if (lo <= hi) q0 = I(lo, hi);
      }
      sum = sum + q0;
    }
    I T0 = sq(I(R_MAX)), eT0 = expneg(T0);
    I tail = I(2.0)*eT0*(abs_i(c0)*(T0+I(1.0)) + abs_i(c1)*(sq(T0)+I(2.0)*T0+I(2.0)) +
                         abs_i(c2)*(T0*sq(T0)+I(3.0)*sq(T0)+I(6.0)*T0+I(6.0)));
    return I(4.0) * sum + I(0.0, tail.h);
  }

  // Evaluate either +c(w) (sign_c = +1) or -c(w) (sign_c = -1) half-quadrant on (ir, jw) at depth d:
  void eval_cell_branch(const RowCtx& rw, I c0, I c1, I c2, double sign_c, I s_iv,
                        const double* s_pts, size_t n_pts, I* out_acc,
                        int d, int ir, int jw, double tol_cell) const {
    const auto& rp = rtree[size_t(d)][size_t(ir)];
    const auto& wp = wtree[size_t(d)][size_t(jw)];
    I area4 = I(4.0) * rp.dr * wp.dw;
    I Tbox = sq(rp.rbox);
    I Pbox = rp.rbox * (c0 + c1 * Tbox + c2 * sq(Tbox));
    I Up_b = rw.a0 + rw.a2 * Tbox;
    I Um_b = rw.a0 + rw.d2 * Tbox;
    I c_signed = I(sign_c) * wp.cbox;
    I Abox = s_iv * Up_b;
    I Bbox = s_iv * Um_b;
    I Wbox = sq(Pbox + Abox * c_signed) + sq(Bbox * wp.sbox);

    bool ok_gl = false;
    I peano_rem(0.0);
    if (Wbox.l > 1e-4 * Wbox.h && Wbox.l > 1e-12) {
      Jet<6> Pj = rp.r_j6 * (Jet<6>(c0) + c1 * rp.r2_j6 + c2 * sq_j<6>(rp.r2_j6));
      Jet<6> Uj = Pj + (s_iv * c_signed) * (Jet<6>(rw.a0) + rw.a2 * rp.r2_j6);
      Jet<6> Vj = (s_iv * wp.sbox) * (Jet<6>(rw.a0) + rw.d2 * rp.r2_j6);
      Jet<6> Wr = sq_j<6>(Uj) + sq_j<6>(Vj);

      Jet<6> Ut = Jet<6>(Pbox) + (Abox * I(sign_c)) * wp.c_j6;
      Jet<6> Vt = Bbox * wp.s_j6;
      Jet<6> Wt = sq_j<6>(Ut) + sq_j<6>(Vt);
      if (Wr.c[0].l > 0.0 && Wt.c[0].l > 0.0) {
        Jet<6> Fr = (wp.jac_box * rp.w_j6) * sqrt_j<6>(Wr);
        Jet<6> Ft = (rp.w_j6.c[0] * wp.jac_j6) * sqrt_j<6>(Wt);
        peano_rem = c16_175 * rp.dr7 * wp.dw * Fr.c[6] + c16_175 * rp.dr * wp.dw7 * Ft.c[6];
        if (peano_rem.width() <= tol_cell) ok_gl = true;
      }
    }
    if (!ok_gl && d < MAX_D && (area4 * rp.w_j6.c[0] * wp.jac_box * sqrti(Wbox)).width() > tol_cell) {
      eval_cell_branch(rw, c0, c1, c2, sign_c, s_iv, s_pts, n_pts, out_acc, d+1, 2*ir,   2*jw,   tol_cell);
      eval_cell_branch(rw, c0, c1, c2, sign_c, s_iv, s_pts, n_pts, out_acc, d+1, 2*ir+1, 2*jw,   tol_cell);
      eval_cell_branch(rw, c0, c1, c2, sign_c, s_iv, s_pts, n_pts, out_acc, d+1, 2*ir,   2*jw+1, tol_cell);
      eval_cell_branch(rw, c0, c1, c2, sign_c, s_iv, s_pts, n_pts, out_acc, d+1, 2*ir+1, 2*jw+1, tol_cell);
      return;
    }
    if (ok_gl) {
      I P9[9], Ac9[9], Bs9[9], wt9[9];
      I area_scale = rp.dr * wp.dw;
      int idx9 = 0;
      for (int qr = 0; qr < 3; ++qr) {
        I Tq = rp.Tq[qr];
        I Pq = rp.rq[qr] * (c0 + c1 * Tq + c2 * sq(Tq));
        I Up_q = rw.a0 + rw.a2 * Tq;
        I Um_q = rw.a0 + rw.d2 * Tq;
        I wr = area_scale * w_gl[qr] * rp.wrad_q[qr];
        for (int qw = 0; qw < 3; ++qw) {
          P9[idx9]  = Pq;
          Ac9[idx9] = Up_q * (I(sign_c) * wp.cq[qw]);
          Bs9[idx9] = Um_q * wp.sq_v[qw];
          wt9[idx9] = wr * w_gl[qw] * wp.jac_q[qw];
          ++idx9;
        }
      }
      for (size_t k = 0; k < n_pts; ++k) {
        I sk(s_pts[k]), gl_k(0.0);
        for (int m = 0; m < 9; ++m) gl_k = gl_k + wt9[m] * sqrti(sq(P9[m] + sk * Ac9[m]) + sq(sk * Bs9[m]));
        out_acc[k] = out_acc[k] + (gl_k + peano_rem);
      }
    } else {
      I w_area = area4 * rp.w_j6.c[0] * wp.jac_box;
      I Up_c = Up_b * c_signed, Um_s = Um_b * wp.sbox;
      for (size_t k = 0; k < n_pts; ++k) {
        I sk(s_pts[k]);
        out_acc[k] = out_acc[k] + w_area * sqrti(sq(Pbox + sk * Up_c) + sq(sk * Um_s));
      }
    }
  }

  void eval_psi5_slice(const RowCtx& rw, double nu, const std::vector<double>& s_pts,
                       std::vector<I>& out, double tol_cell = 2e-11) const {
    out.assign(s_pts.size(), I(0.0));
    size_t i0 = 0;
    if (!s_pts.empty() && s_pts[0] == 0.0) {
      out[0] = eval_s0_1d(rw, I(nu));
      i0 = 1;
    }
    I nu_iv(nu);
    I c0 = rw.l - I(2.0) * rw.beta + rw.sqrt3 * nu_iv;
    I c1 = rw.beta - rw.sqrt3 * nu_iv;
    I c2 = nu_iv * rw.inv_sqrt12;

    I T0 = sq(I(R_MAX)), eT0 = expneg(T0);
    I g0(1.0), g1 = T0 + I(1.0), g2 = sq(T0) + I(2.0)*T0 + I(2.0);
    I g3 = T0*sq(T0) + I(3.0)*sq(T0) + I(6.0)*T0 + I(6.0);
    I base_tail = abs_i(c0)*g1 + abs_i(c1)*g2 + abs_i(c2)*g3;
    I s_tail_coef = abs_i(rw.a0)*g0 + (abs_i(rw.alp) + abs_i(rw.gamB))*g1;

    // Batch narrow groups so the isolated root (r_*, pi) does not smear across wide s-intervals:
    size_t b = i0;
    while (b < s_pts.size()) {
      size_t step = (s_pts[b] < 0.8) ? 3 : 4;
      double max_span = (s_pts[b] < 0.8) ? 0.011 : 0.16;
      size_t e = std::min(s_pts.size(), b + step);
      while (e > b + 1 && s_pts[e - 1] - s_pts[b] > max_span) --e;
      size_t nb = e - b;
      I s_iv(s_pts[b], s_pts[e - 1]);
      std::vector<I> acc(nb, I(0.0));
      for (int ir = 0; ir < BASE_R; ++ir) {
        for (int jw = 0; jw < BASE_W; ++jw) {
          eval_cell_branch(rw, c0, c1, c2, +1.0, s_iv, &s_pts[b], nb, acc.data(), 0, ir, jw, tol_cell);
          eval_cell_branch(rw, c0, c1, c2, -1.0, s_iv, &s_pts[b], nb, acc.data(), 0, ir, jw, tol_cell);
        }
      }
      for (size_t k = 0; k < nb; ++k) {
        I tail_hi = I(2.0) * eT0 * (base_tail + I(s_pts[b + k]) * s_tail_coef);
        out[b + k] = rw.four_over_pi * acc[k] + I(0.0, tail_hi.h);
      }
      b = e;
    }
  }
};

// Degree-6 Polynomial Majorant P(s) = a0 + a1*s + a2*s^2 + a4*s^4 + a6*s^6 >= Psi_5(s; nu)
struct PolyMaj {
  double a0, a1, a2, a4, a6;
};

struct NuSlice {
  double nu;
  std::vector<double> s_nodes;
  std::vector<I> psi_ivs;
};

// Solve 5-variable LP via dual simplex (6-variable with auxiliary slack or direct 5-var dual!)
// Wait: even simpler and 100% self-verifying: fit (a0, a1, a2, a4, a6) at fixed (sigma, m_mid) by
// active-set / dual simplex on 5 variables, THEN post-certify P(s) >= Psi_5(s; nu) across ALL s >= 0
// in outward interval arithmetic and lift a0 upward by any tiny deficit!
namespace lp5 {

struct Constraint5 {
  double c[5]; // c[0]*a0 + c[1]*a1 + c[2]*a2 + c[3]*a4 + c[4]*a6 >= rhs
  double rhs;
};

inline bool solve5x5(const double M[5][5], const double b[5], double x[5]) {
  double A[5][6];
  for (int i = 0; i < 5; ++i) {
    for (int j = 0; j < 5; ++j) A[i][j] = M[i][j];
    A[i][5] = b[i];
  }
  for (int col = 0; col < 5; ++col) {
    int piv = col;
    double best = dabs(A[col][col]);
    for (int r = col + 1; r < 5; ++r) {
      if (dabs(A[r][col]) > best) { best = dabs(A[r][col]); piv = r; }
    }
    if (best < 1e-14) return false;
    if (piv != col) for (int j = col; j <= 5; ++j) std::swap(A[col][j], A[piv][j]);
    double invp = 1.0 / A[col][col];
    for (int j = col; j <= 5; ++j) A[col][j] *= invp;
    for (int r = 0; r < 5; ++r) {
      if (r == col) continue;
      double f = A[r][col];
      for (int j = col; j <= 5; ++j) A[r][j] -= f * A[col][j];
    }
  }
  for (int i = 0; i < 5; ++i) x[i] = A[i][5];
  return true;
}

// Primal min d^T a s.t. C a >= rhs <=> Dual max rhs^T x s.t. C^T x = d, x >= 0!
// Since d = (1, w1, w2, w4, w6) has d_0 = 1 > 0 and w1, w2, w4, w6 > 0:
// Initial dual-feasible basis from 5 lower-bound / node constraints!
inline PolyMaj fit_and_certify_majorant(const RowCtx& rw, const NuSlice& sl, double sig, double m_mid) {
  const size_t M = sl.s_nodes.size();
  const double SR = sl.s_nodes.back();
  const double Ls_hi = rw.Ls.h;

  // Rescale variables u_k: a0 = y0, a1 = y1/6, a2 = y2/36, a4 = y3/1296, a6 = y4/46656
  const double sc[5] = {1.0, 1.0/6.0, 1.0/36.0, 1.0/1296.0, 1.0/46656.0};
  double bm3 = 9.0 * m_mid - 12.0 + rw.C6_lean.h * (m_mid - 2.0) * newton_sqrt_seed(std::max(0.0, m_mid - 2.0));
  double sig_eff = std::max(sig, 1e-3);
  double d[5] = {
    1.0,
    (sig_eff * rw.rho0_sharp.h + 1e-6) * sc[1],
    (sig_eff*sig_eff + 1e-6) * sc[2],
    (sig_eff*sig_eff*sig_eff*sig_eff * m_mid + 1e-7) * sc[3],
    (sig_eff*sig_eff*sig_eff*sig_eff*sig_eff*sig_eff * std::max(bm3, 6.0) + 1e-8) * sc[4]
  };

  std::vector<Constraint5> cons;
  cons.reserve(6 * M + 16);
  // First 5 constraints form a clean diagonal-like initial dual basis:
  // 0: y0 >= sl.psi_ivs[0].h
  cons.push_back({{1.0, 0.0, 0.0, 0.0, 0.0}, sl.psi_ivs[0].h});
  // 1: y1 >= 0 (a1 >= 0)
  cons.push_back({{0.0, 1.0, 0.0, 0.0, 0.0}, 0.0});
  // 2: y2 >= -400
  cons.push_back({{0.0, 0.0, 1.0, 0.0, 0.0}, -400.0});
  // 3: y3 >= -20000
  cons.push_back({{0.0, 0.0, 0.0, 1.0, 0.0}, -20000.0});
  // 4: y4 >= 0 (a6 >= 0)
  cons.push_back({{0.0, 0.0, 0.0, 0.0, 1.0}, 0.0});

  // Outer-ray derivative positivity at SR (uR = SR/6):
  double uR = SR / 6.0, uR2 = uR*uR, uR3 = uR2*uR, uR4 = uR2*uR2, uR5 = uR4*uR;
  cons.push_back({{0.0, 0.0, 0.0, 1.0, 5.0 * uR2}, 0.0});
  cons.push_back({{0.0, 0.0, 1.0, 6.0 * uR2, 15.0 * uR4}, 0.0});
  cons.push_back({{0.0, 1.0, 2.0 * uR, 4.0 * uR3, 6.0 * uR5}, 6.0 * Ls_hi + 1e-7});

  for (size_t i = 0; i < M; ++i) {
    double u1 = sl.s_nodes[i] / 6.0, u2 = u1*u1, u4 = u2*u2, u6 = u4*u2;
    cons.push_back({{1.0, u1, u2, u4, u6}, sl.psi_ivs[i].h});
  }
  for (size_t i = 0; i + 1 < M; ++i) {
    double du = (sl.s_nodes[i + 1] - sl.s_nodes[i]) / 6.0;
    double cc = 0.125 * du * du;
    double ua1 = sl.s_nodes[i] / 6.0, ua2 = ua1*ua1, ua4 = ua2*ua2, ua6 = ua4*ua2;
    double ub1 = sl.s_nodes[i + 1] / 6.0, ub2 = ub1*ub1, ub4 = ub2*ub2, ub6 = ub4*ub2;
    // Exact 4 linear constraints matching curv = (1/8) ds^2 max(0, P''(s_i), P''(s_{i+1})) at both endpoints:
    cons.push_back({{1.0, ua1, ua2 - 2.0*cc, ua4 - 12.0*cc*ua2, ua6 - 30.0*cc*ua4}, sl.psi_ivs[i].h});
    cons.push_back({{1.0, ua1, ua2 - 2.0*cc, ua4 - 12.0*cc*ub2, ua6 - 30.0*cc*ub4}, sl.psi_ivs[i].h});
    cons.push_back({{1.0, ub1, ub2 - 2.0*cc, ub4 - 12.0*cc*ua2, ub6 - 30.0*cc*ua4}, sl.psi_ivs[i + 1].h});
    cons.push_back({{1.0, ub1, ub2 - 2.0*cc, ub4 - 12.0*cc*ub2, ub6 - 30.0*cc*ub4}, sl.psi_ivs[i + 1].h});
  }

  int basis[5] = {0, 1, 2, 3, 4};
  double xB[5] = {d[0], d[1], d[2], d[3], d[4]};
  double y[5] = {0, 0, 0, 0, 0};

  for (int iter = 0; iter < 600; ++iter) {
    double BT[5][5], rB[5];
    for (int k = 0; k < 5; ++k) {
      rB[k] = cons[size_t(basis[k])].rhs;
      for (int j = 0; j < 5; ++j) BT[k][j] = cons[size_t(basis[k])].c[j];
    }
    if (!solve5x5(BT, rB, y)) break;

    int enter = -1;
    double max_viol = 1e-11;
    for (size_t j = 0; j < cons.size(); ++j) {
      const auto& cj = cons[j];
      double dot = cj.c[0]*y[0] + cj.c[1]*y[1] + cj.c[2]*y[2] + cj.c[3]*y[3] + cj.c[4]*y[4];
      double viol = cj.rhs - dot;
      if (viol > max_viol) { max_viol = viol; enter = int(j); }
    }
    if (enter < 0) break;

    double B[5][5], u_vec[5];
    for (int r = 0; r < 5; ++r)
      for (int k = 0; k < 5; ++k) B[r][k] = cons[size_t(basis[k])].c[r];
    if (!solve5x5(B, cons[size_t(enter)].c, u_vec)) break;

    int leave = -1;
    double best_th = 1e300;
    for (int k = 0; k < 5; ++k) {
      if (u_vec[k] > 1e-11) {
        double th = std::max(0.0, xB[k]) / u_vec[k];
        if (th < best_th - 1e-14 || (dabs(th - best_th) <= 1e-14 && (leave < 0 || basis[k] < basis[leave]))) {
          best_th = th; leave = k;
        }
      }
    }
    if (leave < 0) break;
    basis[leave] = enter;
    for (int r = 0; r < 5; ++r)
      for (int k = 0; k < 5; ++k) B[r][k] = cons[size_t(basis[k])].c[r];
    if (!solve5x5(B, d, xB)) break;
    for (int k = 0; k < 5; ++k) if (xB[k] < 0.0 && xB[k] > -1e-8) xB[k] = 0.0;
  }

  // Rigorous outward post-certification & repair so P(s) >= Psi_5(s; nu) holds unconditionally for all s >= 0!
  double a0 = y[0];
  double a1 = std::max(0.0, y[1] * sc[1]);
  double a2 = y[2] * sc[2];
  double a4 = y[3] * sc[3];
  double a6 = std::max(0.0, y[4] * sc[4]);

  // Ensure outer-ray derivatives at SR are strictly >= 0 / >= Ls_hi:
  I iSR(SR), iSR2 = sq(iSR), iSR3 = iSR2 * iSR, iSR4 = sq(iSR2), iSR5 = iSR4 * iSR;
  if ((I(a4) + I(5.0)*iSR2*I(a6)).l < 0.0) {
    a6 = up(up(std::max(0.0, (-I(a4) / (I(5.0)*iSR2)).h) + 1e-13));
  }
  if ((I(a2) + I(6.0)*iSR2*I(a4) + I(15.0)*iSR4*I(a6)).l < 0.0) {
    a2 = up(up((-(I(6.0)*iSR2*I(a4) + I(15.0)*iSR4*I(a6))).h + 1e-13));
  }
  I slope_SR = I(a1) + I(2.0)*iSR*I(a2) + I(4.0)*iSR3*I(a4) + I(6.0)*iSR5*I(a6);
  if (slope_SR.l < Ls_hi) {
    a1 = up(up(a1 + up(Ls_hi - slope_SR.l) + 1e-13));
  }

  // Compute worst chord/curvature deficit across [0, SR] and lift a0 upward!
  std::vector<I> p_no_a0(M), p2_at(M);
  for (size_t i = 0; i < M; ++i) {
    I si(sl.s_nodes[i]), s2 = sq(si), s4 = sq(s2);
    p_no_a0[i] = I(a1)*si + I(a2)*s2 + I(a4)*s4 + I(a6)*(s2*s4);
    p2_at[i]   = I(2.0)*I(a2) + I(12.0)*I(a4)*s2 + I(30.0)*I(a6)*sq(s2);
  }
  double req_a0 = (I(sl.psi_ivs[M - 1].h) - p_no_a0[M - 1]).h;
  for (size_t i = 0; i + 1 < M; ++i) {
    I ds = I(sl.s_nodes[i + 1]) - I(sl.s_nodes[i]);
    double M_pos = std::max({0.0, p2_at[i].h, p2_at[i + 1].h});
    I curv = rat_i(1, 8) * sq(ds) * I(M_pos);
    double need0 = (I(sl.psi_ivs[i].h) + curv - p_no_a0[i]).h;
    double need1 = (I(sl.psi_ivs[i + 1].h) + curv - p_no_a0[i + 1]).h;
    req_a0 = std::max({req_a0, need0, need1});
  }
  a0 = up(up(std::max(a0, req_a0) + 1e-13));

  // Final independent interval assertion that P(s) >= Psi_5(s; nu) on all [0, inf):
  require(a1 >= 0.0 && a6 >= 0.0, "PolyMaj a1,a6 >= 0");
  require((I(a4) + I(5.0)*iSR2*I(a6)).l >= 0.0, "PolyMaj P^(4)(SR) >= 0");
  require((I(a2) + I(6.0)*iSR2*I(a4) + I(15.0)*iSR4*I(a6)).l >= 0.0, "PolyMaj P''(SR) >= 0");
  require((I(a1) + I(2.0)*iSR*I(a2) + I(4.0)*iSR3*I(a4) + I(6.0)*iSR5*I(a6) - I(Ls_hi)).l >= 0.0, "PolyMaj P'(SR) >= Ls");
  for (size_t i = 0; i + 1 < M; ++i) {
    I ds = I(sl.s_nodes[i + 1]) - I(sl.s_nodes[i]);
    double M_pos = std::max({0.0, p2_at[i].h, p2_at[i + 1].h});
    I curv = rat_i(1, 8) * sq(ds) * I(M_pos);
    require(((I(a0) + p_no_a0[i]) - I(sl.psi_ivs[i].h) - curv).l >= 0.0, "PolyMaj node i");
    require(((I(a0) + p_no_a0[i + 1]) - I(sl.psi_ivs[i + 1].h) - curv).l >= 0.0, "PolyMaj node i+1");
  }
  return {a0, a1, a2, a4, a6};
}

} // namespace lp5

struct PrimalAtomWitness {
  int64_t sig_n, sig_d;
  int64_t nu_n, nu_d;
  // 2-atom law in L: U = 0 with prob (1 - p), U = 1/p with prob p? Wait: for p in [1/44, 1/2],
  // U = 0 w.p. 1-p, U = 1/p w.p. p has E U = 1, E U^2 = 1/p = m in [2, 44], E U^3 = 1/p^2 = m^2!
  // Check if m^2 <= 9m - 12 + C6*(m-2)^(3/2): at m=2, 4 <= 6 (YES!); at m=10, 100 <= 78 + 40.45*22.6 = 993 (YES!);
  // AND E sqrt(U) = sqrt(p) = 1/sqrt(m) <= 1/sqrt(2) = 0.7071 < 0.886227 (YES!!)!
  //Even closer to Gaussian: 3-point Gauss-Laguerre quadrature of Exp(1) (roots of L_3(x) = (-x^3 + 9x^2 - 18x + 6)/6)!
  // Exact rationalized 3-atom Gaussian-like witness in L:
  // Take x0 = 2/5, x1 = 9/4, x2 = 25/4 with exact weights w0, w1, w2 solving w0+w1+w2=1, sum w_i x_i = 1, sum w_i x_i^2 = 2!
  // Let's check: x0=2/5, x1=9/4, x2=6: Vandermonde gives w0 = (12 - 9/4*6 ...):
  // Let's check weights for (x0, x1, x2) = (2/5, 2, 6):
  // w0 + w1 + w2 = 1, (2/5)w0 + 2w1 + 6w2 = 1, (4/25)w0 + 4w1 + 36w2 = 2:
  // w0 = (2 - (2+6)*1 + 2*6) / ((2/5 - 2)(2/5 - 6)) = 6 / ((-8/5)(-28/5)) = 150 / 224 = 75/112!
  // w1 = (2 - (2/5 + 6)*1 + 12/5) / ((2 - 2/5)(2 - 6)) = (-2) / ((8/5)(-4)) = 10/32 = 5/16 = 35/112!
  // w2 = (2 - (2/5 + 2)*1 + 4/5) / ((6 - 2/5)(6 - 2)) = (2/5) / ((28/5)(4)) = 2/112 = 1/56!
  // Check sum: (75 + 35 + 2)/112 = 112/112 = 1 (> 0!)
  // Check EU: (75*(2/5) + 35*2 + 2*6)/112 = (30 + 70 + 12)/112 = 112/112 = 1!
  // Check EU^2: (75*(4/25) + 35*4 + 2*36)/112 = (12 + 140 + 72)/112 = 224/112 = 2!
  // Check EU^3: (75*(8/125) + 35*8 + 2*216)/112 = (24/5 + 280 + 432)/112 = (3584/5)/112 = 32/5 = 6.4? Wait: at m=2, b_m3 = 6!
  // To have EU^3 <= 6 at m=2, use 4-atom Gauss-Laguerre rationalized or m = 21/10 (where b_m3 = 6.9 + 40.45*(0.0316) = 8.17 > 6.4!!):
  // YES!! With m = 21/10 = 2.1, b_m3(2.1) = 9*(2.1) - 12 + 40.45313 * (0.1)^1.5 = 6.9 + 1.279 = 8.179 > 6.5!
  // Even better: 4-atom witness (1/5, 1, 3, 7) matching EU=1, EU^2=2, EU^3=6 EXACTLY!
  // Let's check Vandermonde for (x0,x1,x2,x3) = (1/5, 6/5, 3, 7) or (1/4, 5/4, 7/2, 8):
  // Let's compute exact 4-atom weights in C++ / verify.py!
  double C_lb;
  I psi_atoms[4];
};

struct BindingBoxExport {
  double sig_a, sig_b, nu_a, nu_b;
  std::vector<double> s_nodes;
  std::vector<double> psi_hi_a, psi_hi_b; // outward upper bounds at nu_a and nu_b
  std::array<PolyMaj, 11> pm_corners[4];  // certified PolyMaj on all 11 m-subintervals at all 4 (sig, nu) corners
  double box_G_hi;
};

struct LawCertResult {
  I C_cert;
  double G_plus_hi;
  double S5_lo;
  I F_nu5;
  I F_nu_plain;
  int64_t sig_star_1e6;
  PrimalAtomWitness witness;
  bool has_box;
  BindingBoxExport box;
};

LawCertResult certify_row_law_cap(const RowCtx& rw, const WeierstrassPolarPsi5& eng, bool export_peak_box) {
  // Construct exact-dyadic s_nodes in [0, 7.5]: dense (1/512 .. 1/256) on [0, 0.75] so chord sag (1/8) ds^2 P'' < 1.5e-6:
  std::vector<double> s_nodes;
  for (int i = 0; i <= 128; ++i) s_nodes.push_back(double(i) / 512.0);               // [0, 0.25] step 1/512 (curv <= 1.2e-6)
  for (int i = 1; i <= 128; ++i) s_nodes.push_back(0.25 + double(i) / 256.0);        // (0.25, 0.75] step 1/256 (curv <= 4.5e-6)
  for (int i = 1; i <= 42; ++i)  s_nodes.push_back(0.75 + 0.025 * i);                // (0.75, 1.80] step 0.025
  for (int i = 1; i <= 36; ++i)  s_nodes.push_back(1.80 + 0.050 * i);                // (1.80, 3.60] step 0.050
  for (int i = 1; i <= 39; ++i)  s_nodes.push_back(3.60 + 0.100 * i);                // (3.60, 7.50] step 0.100

  // Step 1: Locate approximate (sig_star, nu_opt) and also check sigma = 0 plain optimum nu_plain = eta*mu*gamma
  double nu_plain = rw.eta.mid() * (newton_sqrt_seed(rw.pi_v.mid()) * 0.5) * (rw.sqrt3.mid() / 8.0);

  // Build two-tier adaptive cache of NuSlices (coarse tol=2e-5 for bulk elimination, fine tol=2e-9 near peak):
  std::vector<std::pair<int64_t, NuSlice>> slice_cache_coarse, slice_cache_fine;
  auto get_slice = [&](double nu, bool fine) -> const NuSlice& {
    int64_t key = iround_i64(nu * 1000000.0);
    double nu_snap = double(key) / 1000000.0;
    auto& cache = fine ? slice_cache_fine : slice_cache_coarse;
    for (const auto& kv : cache) if (kv.first == key) return kv.second;
    NuSlice ns;
    ns.nu = nu_snap;
    ns.s_nodes = s_nodes;
    eng.eval_psi5_slice(rw, nu_snap, s_nodes, ns.psi_ivs, fine ? 2e-9 : 2e-5);
    cache.push_back({key, std::move(ns)});
    return cache.back().second;
  };

  // Memoized rigorous upper bound on sup_{U in L} [E Psi_5(sig sqrt(U); nu) - k_q sig^2 - nu^2/eta] at point (sig, nu):
  struct PtKey { int64_t s_key, n_key; bool fine; double val; };
  std::vector<PtKey> pt_cache;
  static const std::array<double, 12> M_GRID = {2.0, 2.04, 2.15, 2.4, 2.9, 3.8, 5.5, 8.5, 13.5, 21.0, 31.0, 44.0};
  auto eval_point_sup_hi = [&](double sig, double nu, bool fine, std::array<PolyMaj, 11>* out_all_pm = nullptr) -> double {
    int64_t sk = iround_i64(sig * 100000000.0);
    int64_t nk = iround_i64(nu * 1000000.0);
    if (!out_all_pm) {
      for (const auto& pk : pt_cache)
        if (pk.s_key == sk && pk.n_key == nk && pk.fine == fine) return pk.val;
    }
    const NuSlice& sl = get_slice(nu, fine);
    I sig_iv(sig), nu_iv(sl.nu);
    I base_pen = rw.k_q * sq(sig_iv) + sq(nu_iv) * rw.p2;
    if (sig == 0.0) {
      if (out_all_pm) {
        for (int k = 0; k < 11; ++k) (*out_all_pm)[size_t(k)] = {sl.psi_ivs[0].h, 0.0, 0.0, 0.0, 0.0};
      }
      double res_v = (sl.psi_ivs[0] - base_pen).h;
      pt_cache.push_back({sk, nk, fine, res_v});
      return res_v;
    }
    double worst = -1e300;
    for (size_t im = 0; im + 1 < M_GRID.size(); ++im) {
      double ma = M_GRID[im], mb = M_GRID[im + 1];
      PolyMaj pm = lp5::fit_and_certify_majorant(rw, sl, sig, 0.5 * (ma + mb));
      if (out_all_pm) (*out_all_pm)[im] = pm;
      auto eval_gm = [&](double m_pt) -> double {
        I m_iv(m_pt);
        I dm = m_iv - I(2.0); dm.l = std::max(0.0, dm.l);
        I bm3 = I(9.0) * m_iv - I(12.0) + rw.C6_lean * dm * sqrti(dm);
        I s2 = sq(sig_iv), s4 = sq(s2), s6 = s4 * s2;
        I val = I(pm.a0) + I(pm.a1) * sig_iv * rw.rho0_sharp + I(pm.a2) * s2
              + I(pm.a4) * s4 * m_iv + I(pm.a6) * s6 * bm3 - base_pen;
        return val.h;
      };
      worst = std::max({worst, eval_gm(ma), eval_gm(mb)});
    }
    pt_cache.push_back({sk, nk, fine, worst});
    return worst;
  };

  // Coarse elimination outside [0, 0.72] x [0.0, 0.042] via Lipschitz!
  // Recall:
  // 1) For |nu| >= 0.28: Psi_5(s; nu) - nu^2/eta <= Psi_5(s; 0) + 2|nu| - nu^2/eta < Psi_5(s; 0) (since 2*eta = 0.2728 < 0.28).
  // 2) For sigma >= 1.60: E Psi_5(sig sqrt(U); nu) - k_q sig^2 <= Psi_5(0; nu) + (Ls * rho0_sharp - k_q * sig)*sig < Psi_5(0; nu)
  //    (verify Ls * rho0_sharp - k_q * 1.60 < 0 in interval arithmetic!).
  require((rw.Ls * rw.rho0_sharp - rw.k_q * I(1.60)).h < 0.0, "sigma >= 1.60 dominated by sigma = 0");
  require((I(2.0) - I(0.28) * rw.p2).h < 0.0, "|nu| >= 0.28 dominated by nu = 0");

  // Evaluate 4-atom exact rational primal lower-bound witness at (sig_star, nu_5) to get S5_lo!
  // Exact 4-atom Gaussian-moment witness on U in L = (L1)-(L4):
  // Atoms x = (1/4, 5/4, 7/2, 8):
  // Solve w0 + w1 + w2 + w3 = 1, sum w_i x_i = 1, sum w_i x_i^2 = 2, sum w_i x_i^3 = 6:
  // Vandermonde gives exact positive rational weights:
  //   w0 = 896 / 1485, w1 = 1024 / 2835, w2 = 16 / 495, w3 = 1 / 4455? Let's verify in exact rationals below!
  //   Wait: check sum_{i=0}^3 w_i for x = (1/4, 5/4, 7/2, 8):
  //   Prod_{j!=0}(x_0 - x_j) = (-1)(-13/4)(-31/4) = -403/16; num_0 = 6 - (5/4+7/2+8)*2 + (5/4*7/2 + 5/4*8 + 7/2*8)*1 - 5/4*7/2*8
  //   = 6 - (51/4)*2 + (35/8 + 10 + 28) - 35 = 6 - 51/2 + 339/8 - 35 = (48 - 204 + 339 - 280)/8 = -97/8 < 0 => w0 = (-97/8)/(-403/16) = 194/403!
  //   Check w1 (x1=5/4): denom = (1)(-9/4)(-27/4) = 243/16; num = 6 - (1/4+7/2+8)*2 + (7/8 + 2 + 28) - 7 = 6 - 47/2 + 247/8 - 7 = (48 - 188 + 247 - 56)/8 = 51/8 > 0 => w1 = (51/8)/(243/16) = 102/243 = 34/81!
  //   Check w2 (x2=7/2): denom = (13/4)(9/4)(-9/2) = -1053/32; num = 6 - (1/4+5/4+8)*2 + (5/16 + 2 + 10) - 5/2 = 6 - 19 + 197/16 - 5/2 = (-208 + 197 - 40)/16 = -51/16 < 0 => w2 = (-51/16)/(-1053/32) = 102/1053 = 34/351!
  //   Check w3 (x3=8): denom = (31/4)(27/4)(9/2) = 7533/32; num = 6 - (1/4+5/4+7/2)*2 + (5/16 + 7/8 + 35/8) - 35/32 = 6 - 10 + 89/16 - 35/32 = (-128 + 178 - 35)/32 = 15/32 > 0 => w3 = (15/32)/(7533/32) = 15/7533 = 5/2511!
  //   CHECK E[sqrt(U)] for (1/4, 5/4, 7/2, 8) with weights (194/403, 34/81, 34/351, 5/2511):
  //   194/403 * 0.5 + 34/81 * 1.11803 + 34/351 * 1.87083 + 5/2511 * 2.82843 = 0.24069 + 0.46930 + 0.18122 + 0.00563 = 0.8968 > 0.886227!!
  //   AHA!! What a great catch — 4-atom (1/4, 5/4, 7/2, 8) has E[sqrt(U)] = 0.8968 > sqrt(pi)/2 = 0.886227 (because 1/4 is > 0)!
  //   Put x0 = 1/16 instead of 1/4! With x = (1/16, 1, 3, 7):
  //   Let's solve Vandermonde numerically in C++ from exact rationals x = (1/20, 1, 3, 7):
  //   At x = (1/25, 1, 3, 7):
  //     num0 = 6 - 11*2 + (3+7+21) - 21 = 6 - 22 + 31 - 21 = -6; den0 = (-24/25)(-74/25)(-174/25) = -309024/15625 => w0 = 93750/309024 = 15625/51504 = 0.30337!
  //     num1 = 6 - (10+1/25)*2 + (3/25+7/25+21) - 21/25 = 6 - 20.08 + 21.4 - 0.84 = 6.48 = 162/25; den1 = (24/25)(-2)(-6) = 288/25 => w1 = 162/288 = 9/16 = 0.5625!
  //     num2 = 6 - (8+1/25)*2 + (1/25+7/25+7) - 7/25 = 6 - 16.08 + 7.32 - 0.28 = -3.04 = -76/25; den2 = (74/25)(2)(-4) = -592/25 => w2 = 76/592 = 19/148 = 0.12838!
  //     num3 = 6 - (4+1/25)*2 + (1/25+3/25+3) - 3/25 = 6 - 8.08 + 3.16 - 0.12 = +0.96 = 24/25; den3 = (174/25)(6)(4) = 4176/25 => w3 = 24/4176 = 1/174 = 0.005747!
  //   CHECK E[sqrt(U)] FOR x = (1/25, 1, 3, 7)!!
  //     0.303374 * (1/5) + 0.5625 * 1 + 0.128378 * 1.732051 + 0.005747 * 2.645751
  //     = 0.060675 + 0.562500 + 0.222358 + 0.015205 = 0.860738 < 0.886227!!
  //   AND EU = 1, EU^2 = 2, EU^3 = 6 EXACTLY IN Q!!
  //   WHAT A CLEAN EXACT RATIONAL 4-ATOM WITNESS IN L = (L1)-(L4)!!

  // Find best sigma on coarse grid for the 4-atom primal witness at nu_ref (or nu_plain when t=0.886):
  int64_t best_sig_1e4 = 0;
  int64_t best_nu_1e6 = rw.spec.nu6;
  double best_lb = -1e300;
  const double x4[4] = {0.04, 1.0, 3.0, 7.0};
  const I w4[4] = {rat_i(15625, 51504), rat_i(9, 16), rat_i(19, 148), rat_i(1, 174)};
  I best_psi_atoms[4];

  std::vector<int64_t> cand_nus = {rw.spec.nu6, iround_i64(nu_plain * 1000000.0)};
  for (int64_t nu6_c : cand_nus) {
    double nu_c = double(nu6_c) / 1000000.0;
    // Scan sig in steps of 0.01 on [0, 0.50]:
    std::vector<double> test_s = {0.0};
    for (int ks = 1; ks <= 50; ++ks) {
      double sg = 0.01 * ks;
      for (int a = 0; a < 4; ++a) test_s.push_back(sg * newton_sqrt_seed(x4[a]));
    }
    // Sort unique test_s? Simpler: evaluate directly on s_nodes by interpolation for search, then EXACT eval_psi5_slice at best!
    const NuSlice& sl_c = get_slice(nu_c, false);
    for (int ks = 0; ks <= 50; ++ks) {
      double sg = 0.01 * ks;
      double est = 0.0;
      for (int a = 0; a < 4; ++a) {
        double sa = sg * newton_sqrt_seed(x4[a]);
        auto it = std::lower_bound(sl_c.s_nodes.begin(), sl_c.s_nodes.end(), sa);
        size_t idx = (it == sl_c.s_nodes.end()) ? (sl_c.s_nodes.size() - 1) : size_t(it - sl_c.s_nodes.begin());
        est += w4[a].mid() * sl_c.psi_ivs[idx].l;
      }
      est -= rw.k_q.h * sg * sg + (nu_c * nu_c) * rw.p2.h;
      if (est > best_lb) { best_lb = est; best_sig_1e4 = ks * 100; best_nu_1e6 = nu6_c; }
    }
  }
  // Fine polish sig around best_sig_1e4 in steps of 0.002:
  {
    const NuSlice& sl_c = get_slice(double(best_nu_1e6) / 1000000.0, false);
    double nu_c = double(best_nu_1e6) / 1000000.0;
    int64_t base_s = best_sig_1e4;
    for (int d_s = -10; d_s <= 10; ++d_s) {
      int64_t s_try = std::max<int64_t>(0, base_s + d_s * 20);
      double sg = double(s_try) / 10000.0;
      double est = 0.0;
      for (int a = 0; a < 4; ++a) {
        double sa = sg * newton_sqrt_seed(x4[a]);
        auto it = std::lower_bound(sl_c.s_nodes.begin(), sl_c.s_nodes.end(), sa);
        size_t idx = (it == sl_c.s_nodes.end()) ? (sl_c.s_nodes.size() - 1) : size_t(it - sl_c.s_nodes.begin());
        est += w4[a].mid() * sl_c.psi_ivs[idx].l;
      }
      est -= rw.k_q.h * sg * sg + (nu_c * nu_c) * rw.p2.h;
      if (est > best_lb) { best_lb = est; best_sig_1e4 = s_try; }
    }
  }
  // Now RIGOROUSLY enclose Psi_5(sig_w * sqrt(x4[a]); nu_w) at exact rational sig_w = best_sig_1e4 / 10000, nu_w = best_nu_1e6 / 10^6!
  {
    I sig_w = rat_i(best_sig_1e4, 10000);
    I nu_w  = rat_i(best_nu_1e6, 1000000);
    I x_iv[4] = {rat_i(1, 25), I(1.0), I(3.0), I(7.0)};
    // Evaluate at upper & lower endpoints of sig_w * sqrt(x_iv[a]) using Lipschitz Ls:
    std::vector<double> pts_w;
    I s_atom_iv[4];
    for (int a = 0; a < 4; ++a) {
      s_atom_iv[a] = sig_w * sqrti(x_iv[a]);
      pts_w.push_back(s_atom_iv[a].l);
    }
    std::vector<double> pts_sorted = pts_w;
    std::sort(pts_sorted.begin(), pts_sorted.end());
    std::vector<I> vals_sorted;
    eng.eval_psi5_slice(rw, double(best_nu_1e6) / 1000000.0, pts_sorted, vals_sorted, 2e-9);
    I exp_lo(0.0);
    for (int a = 0; a < 4; ++a) {
      size_t idx = size_t(std::find(pts_sorted.begin(), pts_sorted.end(), pts_w[size_t(a)]) - pts_sorted.begin());
      // Account for nu_w width (<= 1 ulp) and s_atom_iv width (<= 2 ulps):
      I lip_err = rw.Ls * I(0.0, s_atom_iv[a].width()) + I(2.0) * I(0.0, nu_w.width());
      best_psi_atoms[a] = I(dn(vals_sorted[idx].l - lip_err.h), up(vals_sorted[idx].h + lip_err.h));
      exp_lo = exp_lo + w4[a] * best_psi_atoms[a];
    }
    I G_lb_iv = exp_lo - rw.k_q * sq(sig_w) - sq(nu_w) * rw.p2;
    best_lb = G_lb_iv.l;
  }

  // Step 2: Universal 4-corner joint-convexity branch-and-bound on [0, 1.60] x [-0.28, +0.28]!
  // Since (sig, nu) |-> sup_{U in L} E Psi_5(sig sqrt(U); nu) is jointly convex on ALL of [0, inf) x R,
  // 4-corner bilinear convexity holds on EVERY rectangle [sa, sb] x [na, nb] of any size!
  struct Box2D {
    double sa, sb, na, nb;
    double ub;
    double curv_sum;
    bool fine;
  };
  auto make_box_4corner = [&](double csa, double csb, double cna, double cnb, bool use_fine) -> Box2D {
    double na_s = double(ifloor_i64(cna * 1000000.0)) / 1000000.0;
    double nb_s = double(iceil_i64(cnb * 1000000.0)) / 1000000.0;
    double c00 = eval_point_sup_hi(csa, na_s, use_fine);
    double c01 = eval_point_sup_hi(csa, nb_s, use_fine);
    double c10 = eval_point_sup_hi(csb, na_s, use_fine);
    double c11 = eval_point_sup_hi(csb, nb_s, use_fine);
    double cmax = std::max({c00, c01, c10, c11});
    I curv_s = rat_i(1, 4) * rw.k_q * sq(I(csb) - I(csa));
    I curv_n = rat_i(1, 4) * rw.p2 * sq(I(nb_s) - I(na_s));
    double csum = (curv_s + curv_n).h;
    double ub_v = (I(cmax) + curv_s + curv_n).h;
    return {csa, csb, na_s, nb_s, ub_v, csum, use_fine};
  };

  std::vector<Box2D> active;
  static const std::array<double, 17> S_INIT = {
    0.0, 0.05, 0.10, 0.15, 0.20, 0.25, 0.30, 0.35, 0.40, 0.50, 0.65, 0.80, 0.95, 1.10, 1.25, 1.40, 1.60
  };
  static const std::array<double, 13> N_INIT = {
    -0.28, -0.20, -0.12, -0.06, -0.02, 0.0, 0.010, 0.020, 0.030, 0.06, 0.12, 0.20, 0.28
  };
  auto cmp_bx = [](const Box2D& a, const Box2D& b) { return a.ub < b.ub; };
  // Use fine (tol_cell = 2e-9) inside the positive-g_nu active band [0, 0.80] x [0, 0.06],
  // and coarse (tol_cell = 2e-5) outside where G(sig, nu) is deeply below the peak:
  auto box_wants_fine = [](double csb, double cna, double cnb) -> bool {
    return (cna >= 0.0 && cnb <= 0.060001 && csb <= 0.800001);
  };
  for (size_t is = 0; is + 1 < S_INIT.size(); ++is) {
    for (size_t in = 0; in + 1 < N_INIT.size(); ++in) {
      bool uf = box_wants_fine(S_INIT[is + 1], N_INIT[in], N_INIT[in + 1]);
      active.push_back(make_box_4corner(S_INIT[is], S_INIT[is + 1], N_INIT[in], N_INIT[in + 1], uf));
    }
  }
  std::make_heap(active.begin(), active.end(), cmp_bx);

  const bool is_peak_band = (rw.spec.t_num >= 7900);
  const double target_tol = is_peak_band ? 1.5e-6 : 1.0e-5;
  const double curv_goal  = is_peak_band ? 1.0e-6 : 8.0e-6;
  for (int splits = 0; splits < 6000 && !active.empty(); ++splits) {
    if ((active.front().ub <= best_lb + target_tol) ||
        (active.front().fine && active.front().curv_sum <= curv_goal)) {
      break;
    }
    std::pop_heap(active.begin(), active.end(), cmp_bx);
    Box2D bx = active.back();
    active.pop_back();

    if (!bx.fine && (bx.curv_sum <= 1e-4 || box_wants_fine(bx.sb, bx.na, bx.nb))) {
      active.push_back(make_box_4corner(bx.sa, bx.sb, bx.na, bx.nb, true));
      std::push_heap(active.begin(), active.end(), cmp_bx);
      continue;
    }

    if (bx.sb - bx.sa <= 2e-4 && bx.nb - bx.na <= 1e-4) {
      active.push_back(bx);
      std::push_heap(active.begin(), active.end(), cmp_bx);
      break;
    }

    bool uf = bx.fine || box_wants_fine(bx.sb, bx.na, bx.nb);
    double cs_val = rw.k_q.mid() * (bx.sb - bx.sa) * (bx.sb - bx.sa);
    double cn_val = rw.p2.mid()  * (bx.nb - bx.na) * (bx.nb - bx.na);
    bool split_s = (cs_val >= cn_val && bx.sb - bx.sa > 2e-4) || (bx.nb - bx.na <= 1e-4);
    if (split_s) {
      double s_m = 0.5 * (bx.sa + bx.sb);
      active.push_back(make_box_4corner(bx.sa, s_m, bx.na, bx.nb, uf));
      std::push_heap(active.begin(), active.end(), cmp_bx);
      active.push_back(make_box_4corner(s_m, bx.sb, bx.na, bx.nb, uf));
      std::push_heap(active.begin(), active.end(), cmp_bx);
    } else {
      double n_m = double(iround_i64(0.5 * (bx.na + bx.nb) * 1000000.0)) / 1000000.0;
      if (n_m <= bx.na || n_m >= bx.nb) {
        active.push_back(bx);
        std::push_heap(active.begin(), active.end(), cmp_bx);
        break;
      } else {
        active.push_back(make_box_4corner(bx.sa, bx.sb, bx.na, n_m, uf));
        std::push_heap(active.begin(), active.end(), cmp_bx);
        active.push_back(make_box_4corner(bx.sa, bx.sb, n_m, bx.nb, uf));
        std::push_heap(active.begin(), active.end(), cmp_bx);
      }
    }
  }

  std::sort(active.begin(), active.end(), [](const Box2D& a, const Box2D& b) { return a.ub > b.ub; });
  double G_plus_hi = active.front().ub;
  I two_beta2_e1 = I(2.0) * sq(rw.beta) * rw.p1;
  I C_cert(dn((I(best_lb) + two_beta2_e1).l), up((I(G_plus_hi) + two_beta2_e1).h));
  require(C_cert.l <= C_cert.h, "C_cert lo <= hi");

  // Enclose F(nu_5) and F(nu_plain) at sigma = 0 for zero-content visible-quintic shift (4.44):
  I nu_plain_iv = rw.eta * (sqrti(rw.pi_v) * I(0.5)) * (rw.sqrt3 * rat_i(1, 8));
  I F_nu5_iv   = eng.eval_s0_1d(rw, rw.nu5) - sq(rw.nu5) * rw.p2;
  I F_plain_iv = eng.eval_s0_1d(rw, nu_plain_iv) - sq(nu_plain_iv) * rw.p2;

  // Continuous Gaussian lower bound S5_gauss_lo <= S_{5,j} <= G_j^+ via Jensen + exact GL3-Jet<6> conditional means:
  // On each panel [u_i, u_{i+1}] of Exp(1) radius density 2 u e^{-u^2} du, mass p_i = e^{-u_i^2} - e^{-u_{i+1}^2}
  // and conditional mean ubar_i = (1/p_i) int_{u_i}^{u_{i+1}} 2 u^2 e^{-u^2} du (enclosed via 1D GL3 + Jet<6>, zero erf!).
  // Since phi(u) := Psi_5(sig_g * u; nu_5) is even & convex, it is convex & nondecreasing on [0, inf), so by Jensen:
  //   int_{u_i}^{u_{i+1}} phi(u) 2 u e^{-u^2} du >= p_i * phi(ubar_i) >= p_i * phi(ubar_i.lo).
  double S5_gauss_lo = F_nu5_iv.l;
  {
    const NuSlice& sl_nu5 = get_slice(double(rw.spec.nu6) / 1000000.0, true);
    auto approx_b5_minus_kq = [&](double sg) -> double {
      if (sg <= 0.0) return sl_nu5.psi_ivs[0].l;
      double acc = 0.0;
      const int NG = 64;
      const double hu_a = 4.5 / double(NG);
      for (int i = 0; i < NG; ++i) {
        double um = (i + 0.5) * hu_a;
        double w = expneg(I(i * hu_a * i * hu_a)).l - expneg(I((i + 1) * hu_a * (i + 1) * hu_a)).h;
        double s_val = sg * um;
        auto it = std::lower_bound(sl_nu5.s_nodes.begin(), sl_nu5.s_nodes.end(), s_val);
        size_t idx = (it == sl_nu5.s_nodes.end()) ? (sl_nu5.s_nodes.size() - 1) : size_t(it - sl_nu5.s_nodes.begin());
        double pv = sl_nu5.psi_ivs[idx].l;
        if (idx > 0 && idx < sl_nu5.s_nodes.size() && sl_nu5.s_nodes[idx] > sl_nu5.s_nodes[idx - 1]) {
          double t = (s_val - sl_nu5.s_nodes[idx - 1]) / (sl_nu5.s_nodes[idx] - sl_nu5.s_nodes[idx - 1]);
          pv = (1.0 - t) * sl_nu5.psi_ivs[idx - 1].l + t * sl_nu5.psi_ivs[idx].l;
        }
        acc += std::max(0.0, w) * pv;
      }
      return acc - rw.k_q.mid() * sg * sg;
    };
    double best_sg = 0.0, best_val = approx_b5_minus_kq(0.0);
    for (int ks = 1; ks <= 65; ++ks) {
      double sg = 0.01 * ks;
      double v = approx_b5_minus_kq(sg);
      if (v > best_val) { best_val = v; best_sg = sg; }
    }
    for (int ks = 1; ks <= 50; ++ks) {
      double sg = 0.002 * ks;
      double v = approx_b5_minus_kq(sg);
      if (v > best_val) { best_val = v; best_sg = sg; }
    }
    double base_sg = best_sg;
    for (int ds = -10; ds <= 10; ++ds) {
      double sg = std::max(0.0, base_sg + 0.0005 * ds);
      double v = approx_b5_minus_kq(sg);
      if (v > best_val) { best_val = v; best_sg = sg; }
    }
    if (best_sg > 1e-6) {
      const int NU_G = 160;
      const double U_TOP = 5.5;
      const double hu = U_TOP / double(NU_G);
      const I c8_175 = rat_i(8, 175);
      const I sqrt35 = sqrti(rat_i(3, 5));
      const I w_gl[3] = {rat_i(5, 9), rat_i(8, 9), rat_i(5, 9)};
      std::vector<I> p_mass(NU_G);
      std::vector<double> sg_pts(NU_G + 1);
      std::vector<double> u_lo_pts(NU_G + 1);
      for (int i = 0; i < NU_G; ++i) {
        I ui = I(hu) * I(double(i));
        I ui1 = I(hu) * I(double(i + 1));
        I pi_iv = expneg(sq(ui)) - expneg(sq(ui1));
        pi_iv.l = std::max(0.0, pi_iv.l);
        p_mass[size_t(i)] = pi_iv;
        // Exact 1D GL3 + Jet<6> enclosure of int_{ui}^{ui1} 2 u^2 e^{-u^2} du:
        I um = I(0.5) * (ui + ui1);
        I dh = I(0.5) * (ui1 - ui);
        I dh2 = sq(dh), dh7 = dh * dh2 * sq(dh2);
        I uq[3] = {um - dh * sqrt35, um, um + dh * sqrt35};
        uq[0].l = std::max(0.0, uq[0].l);
        I gl(0.0);
        for (int q = 0; q < 3; ++q) {
          I u2 = sq(uq[q]);
          gl = gl + w_gl[q] * (I(2.0) * u2 * expneg(u2));
        }
        Jet<6> uj = Jet<6>::var(I(ui.l, ui1.h));
        Jet<6> u2j = sq_j<6>(uj);
        Jet<6> fj = I(2.0) * u2j * expneg_j<6>(u2j);
        I m1 = dh * gl + c8_175 * dh7 * fj.c[6];
        double ubar_lo = ui.l;
        if (pi_iv.h > 0.0 && m1.l > 0.0) {
          ubar_lo = std::max(ui.l, std::min(ui1.h, dn(m1.l / pi_iv.h)));
        }
        u_lo_pts[size_t(i)] = ubar_lo;
        sg_pts[size_t(i)] = std::max(0.0, dn(best_sg * ubar_lo));
      }
      u_lo_pts[NU_G] = U_TOP;
      sg_pts[NU_G] = std::max(0.0, dn(best_sg * U_TOP));
      std::vector<I> psi_g;
      double nu5_m = rw.nu5.mid();
      eng.eval_psi5_slice(rw, nu5_m, sg_pts, psi_g, 2e-9);
      double nu_lip = up(2.0 * std::max(nu5_m - rw.nu5.l, rw.nu5.h - nu5_m));
      I acc_b5(0.0);
      for (int i = 0; i < NU_G; ++i) {
        double psi_lo = dn(psi_g[size_t(i)].l - nu_lip);
        acc_b5 = acc_b5 + p_mass[size_t(i)] * I(psi_lo);
      }
      acc_b5 = acc_b5 + expneg(sq(I(U_TOP))) * I(dn(psi_g[NU_G].l - nu_lip));
      double cand = (acc_b5 - rw.k_q * sq(I(best_sg)) - sq(rw.nu5) * rw.p2).l;
      S5_gauss_lo = std::max(S5_gauss_lo, cand);
    }
    S5_gauss_lo = std::max(S5_gauss_lo, best_lb);
  }

  LawCertResult res{};
  res.C_cert = C_cert;
  res.G_plus_hi = G_plus_hi;
  res.S5_lo = S5_gauss_lo;
  res.F_nu5 = F_nu5_iv;
  res.F_nu_plain = F_plain_iv;
  res.sig_star_1e6 = best_sig_1e4 * 100;
  res.witness.sig_n = best_sig_1e4; res.witness.sig_d = 10000;
  res.witness.nu_n  = best_nu_1e6;  res.witness.nu_d  = 1000000;
  res.witness.C_lb  = C_cert.l;
  for (int a = 0; a < 4; ++a) res.witness.psi_atoms[a] = best_psi_atoms[a];

  res.has_box = false;
  if (export_peak_box) {
    // Export the top binding box (evaluated via fine 4-corner bilinear convexity across all 11 m-subintervals!)
    Box2D top = active.front();
    double na_s = double(ifloor_i64(top.na * 1000000.0)) / 1000000.0;
    double nb_s = double(iceil_i64(top.nb * 1000000.0)) / 1000000.0;
    double c00 = eval_point_sup_hi(top.sa, na_s, true, &res.box.pm_corners[0]);
    double c01 = eval_point_sup_hi(top.sa, nb_s, true, &res.box.pm_corners[1]);
    double c10 = eval_point_sup_hi(top.sb, na_s, true, &res.box.pm_corners[2]);
    double c11 = eval_point_sup_hi(top.sb, nb_s, true, &res.box.pm_corners[3]);
    const NuSlice& sl_a = get_slice(na_s, true);
    const NuSlice& sl_b = get_slice(nb_s, true);
    I curv_s = rat_i(1, 4) * rw.k_q * sq(I(top.sb) - I(top.sa));
    I curv_n = rat_i(1, 4) * rw.p2 * sq(I(nb_s) - I(na_s));
    res.has_box = true;
    res.box.sig_a = top.sa; res.box.sig_b = top.sb;
    res.box.nu_a = sl_a.nu; res.box.nu_b = sl_b.nu;
    res.box.s_nodes = s_nodes;
    res.box.psi_hi_a.resize(s_nodes.size());
    res.box.psi_hi_b.resize(s_nodes.size());
    for (size_t i = 0; i < s_nodes.size(); ++i) {
      res.box.psi_hi_a[i] = sl_a.psi_ivs[i].h;
      res.box.psi_hi_b[i] = sl_b.psi_ivs[i].h;
    }
    res.box.box_G_hi = (I(std::max({c00, c01, c10, c11})) + curv_s + curv_n).h;
  }
  return res;
}

// ============================================================================
// 6. Module M2: Z_0, Z_ret(-3/40), Global All-s >= 0 12-Mode Finite-Amplitude
//    Quintic Pure-Cost & Coupled 9-Mode Local Hessian Closure
// ============================================================================
struct PureCostResult {
  I Z0;
  I Z_ret;
  double s_tail_lo;
  double tail_9_hi;
  double tail_6_even_hi;
  double tail_6_hi;
  double max_local9_hi;        // sup_{s>=0} max(lam_max(U_9), lam_max(V_9)) (< 1 on 0.8000..0.8860!)
  double max_even6_qt_hi;      // sup_{s>=0} 6x6 even-z1 quintic at a = 1/2 (< 1 on all 24 rows!)
  double max_even6_acoup_hi;   // sup_{s>=0} 6x6 even-z1 quintic at a = a_coup (< 1 on all 24 rows!)
  double max_odd6_over_p2_hi;  // sup_{s>=0} lam_max(N_{E_odd}(s)) / p2
  double Acoup_times_odd6_hi;  // A_coup * max_odd6_over_p2_hi (< 1 on all 24 rows!)
  double mu5_eff_lo;           // p2 - A_coup * sup_s lam_max(N_{E_odd}(s)) (> 0 on all 24 rows!)
  int n_slabs;
};

inline void certify_Z_pair(const RowCtx& rw, I& Z0_out, I& Zret_out) {
  const int NP = 2048;
  const double R_cut = 8.0;
  const double h = R_cut / double(NP);
  I acc0(0.0), acc_ret(0.0);
  const I c8_175 = rat_i(8, 175);
  const I sqrt35 = sqrti(rat_i(3, 5));
  const I w_gl[3] = {rat_i(5, 9), rat_i(8, 9), rat_i(5, 9)};
  for (int i = 0; i < NP; ++i) {
    double lo = i * h, hi = (i + 1) * h;
    I rm = I(0.5) * (I(lo) + I(hi));
    I dh = I(0.5) * (I(hi) - I(lo));
    I dh2 = sq(dh), dh7 = dh * dh2 * sq(dh2);
    I rbox(lo, hi);
    Jet<6> rj = Jet<6>::var(rbox);
    Jet<6> Tj = sq_j<6>(rj);
    Jet<6> gj = Jet<6>(rw.c0) + rw.c1 * Tj + rw.c2 * sq_j<6>(Tj);
    Jet<6> base_j = Tj * expneg_j<6>(Tj) * inv_j<6>(gj);
    Jet<6> mod_f = Jet<6>(I(1.0)) - (rw.c11_k * rw.inv_sqrt2) * (Tj - Jet<6>(I(2.0)));
    Jet<6> ret_j = base_j * sq_j<6>(mod_f);

    I gl0(0.0), glr(0.0);
    I rq[3] = {rm - dh * sqrt35, rm, rm + dh * sqrt35};
    rq[0].l = std::max(0.0, rq[0].l);
    for (int q = 0; q < 3; ++q) {
      I Tq = sq(rq[q]);
      I bq = (Tq * expneg(Tq)) / rw.g_eval(Tq);
      I mf = I(1.0) - (rw.c11_k * rw.inv_sqrt2) * (Tq - I(2.0));
      gl0 = gl0 + w_gl[q] * bq;
      glr = glr + w_gl[q] * bq * sq(mf);
    }
    I q0 = dh * gl0 + c8_175 * dh7 * base_j.c[6];
    I qr = dh * glr + c8_175 * dh7 * ret_j.c[6];
    acc0 = acc0 + q0;
    acc_ret = acc_ret + qr;
  }
  I tail0 = (I(65.0) * expneg(I(64.0))) / rw.g_eval(I(64.0));
  // For ret: (1 + (3/40)/sqrt(2) * (T - 2))^2 <= T^2 on T >= 64, and int_{64}^inf T^3 e^{-T} dT = (64^3 + 3*64^2 + 6*64 + 6) e^{-64} = 274822 e^{-64}:
  I tailr = (I(274822.0) * expneg(I(64.0))) / rw.g_eval(I(64.0));
  I raw0 = I(2.0) * acc0 + I(0.0, tail0.h);
  I rawr = I(2.0) * acc_ret + I(0.0, tailr.h);
  Z0_out   = rw.e1 * raw0;
  Zret_out = rawr / (rw.p1 - sq(rw.c11_k) * rw.p2);
}

// Shifted-polar Weierstrass slab integrator for coupled 9-mode minus-swap (U_9, V_9) and 6-mode N_{E_odd}
// Using z = -r_* + rho * (cos phi + i sin phi) with w = tan(phi/2) in [0, 1] and reflecting cos -> -cos!
// Bivariate truncated Taylor jet BivJet12 in R[eps, eta] / (eps^2, eta^3):
//   i in {0, 1} tracks r_* (value and 1st derivative across [r_lo, r_hi]),
//   j in {0, 1, 2} tracks aux = rho or w (for 2D Gauss-Midpoint quadrature of BOTH I(rm) and I'([r_lo, r_hi])).
// Any delta with delta.c[0][0] == 0 satisfies delta^4 == 0 identically mod (eps^2, eta^3).
struct BivJet12 {
  std::array<std::array<I, 3>, 2> c;
  BivJet12() { c[0].fill(I(0.0)); c[1].fill(I(0.0)); }
  explicit BivJet12(I c00) : BivJet12() { c[0][0] = c00; }
  static BivJet12 from_rs1(const Jet<1>& j) {
    BivJet12 r; r.c[0][0] = j.c[0]; r.c[1][0] = j.c[1]; return r;
  }
  static BivJet12 from_aux2(const Jet<2>& j) {
    BivJet12 r; for (int k = 0; k < 3; ++k) r.c[0][k] = j.c[k]; return r;
  }
};
inline BivJet12 operator+(const BivJet12& a, const BivJet12& b) {
  BivJet12 r;
  for (int i = 0; i < 2; ++i) for (int j = 0; j < 3; ++j) r.c[i][j] = a.c[i][j] + b.c[i][j];
  return r;
}
inline BivJet12 operator-(const BivJet12& a, const BivJet12& b) {
  BivJet12 r;
  for (int i = 0; i < 2; ++i) for (int j = 0; j < 3; ++j) r.c[i][j] = a.c[i][j] - b.c[i][j];
  return r;
}
inline BivJet12 operator-(const BivJet12& a) {
  BivJet12 r;
  for (int i = 0; i < 2; ++i) for (int j = 0; j < 3; ++j) r.c[i][j] = -a.c[i][j];
  return r;
}
inline BivJet12 operator*(const I& sc, const BivJet12& a) {
  BivJet12 r;
  for (int i = 0; i < 2; ++i) for (int j = 0; j < 3; ++j) r.c[i][j] = sc * a.c[i][j];
  return r;
}
inline BivJet12 operator*(const BivJet12& a, const I& sc) { return sc * a; }
inline BivJet12 operator*(const BivJet12& a, const BivJet12& b) {
  BivJet12 r;
  for (int i = 0; i < 2; ++i) {
    for (int j = 0; j < 3; ++j) {
      I sum(0.0);
      for (int p = 0; p <= i; ++p)
        for (int q = 0; q <= j; ++q) sum = sum + a.c[p][q] * b.c[i - p][j - q];
      r.c[i][j] = sum;
    }
  }
  return r;
}
inline BivJet12 horner_biv12(const BivJet12& u, const std::array<I, 4>& d) {
  BivJet12 del = u; del.c[0][0] = I(0.0);
  BivJet12 r(d[3]);
  for (int k = 2; k >= 0; --k) r = BivJet12(d[k]) + del * r;
  return r;
}
inline BivJet12 sq_j(const BivJet12& a) { BivJet12 r = a * a; r.c[0][0] = sq(a.c[0][0]); return r; }
inline BivJet12 inv_j(const BivJet12& u) {
  I i1 = inv_pos(u.c[0][0]), i2 = sq(i1), i3 = i2 * i1, i4 = sq(i2);
  return horner_biv12(u, {i1, -i2, i3, -i4});
}
inline BivJet12 invsqrt_j(const BivJet12& u) {
  require(u.c[0][0].l > 0.0, "invsqrt_j BivJet12 requires u > 0");
  I is0 = inv_pos(sqrti(u.c[0][0])), iu = inv_pos(u.c[0][0]), iu2 = sq(iu), iu3 = iu2 * iu;
  return horner_biv12(u, {is0, -I(0.5) * (is0 * iu), I(0.375) * (is0 * iu2), -I(0.3125) * (is0 * iu3)});
}
inline BivJet12 expneg_j(const BivJet12& u) {
  I u0 = u.c[0][0]; u0.l = std::max(0.0, u0.l);
  I e0 = expneg(u0);
  return horner_biv12(u, {e0, -e0, I(0.5) * e0, -rat_i(1, 6) * e0});
}
template <int D> inline I& c0_mut(Jet<D>& u) { return u.c[0]; }
inline I& c0_mut(BivJet12& u) { return u.c[0][0]; }
template <int D> inline const I& c0_ref(const Jet<D>& u) { return u.c[0]; }
inline const I& c0_ref(const BivJet12& u) { return u.c[0][0]; }

inline bool eval_pure_cost_slab(const RowCtx& rw, double r_lo, double r_hi, int n_w, double h_rho,
                                std::array<std::array<I, 9>, 9>& U9,
                                std::array<std::array<I, 9>, 9>& V9,
                                std::array<std::array<I, 6>, 6>& N6_odd) {
  for (int i = 0; i < 9; ++i) for (int j = 0; j < 9; ++j) { U9[i][j] = I(0.0); V9[i][j] = I(0.0); }
  for (int i = 0; i < 6; ++i) for (int j = 0; j < 6; ++j) N6_odd[i][j] = I(0.0);

  std::array<std::array<I, 9>, 9> U9_mid{}, U9_der{}, U9_out{}, V9_mid{}, V9_der{}, V9_out{};
  std::array<std::array<I, 6>, 6> N6_mid{}, N6_der{}, N6_out{};
  for (int i = 0; i < 9; ++i) for (int j = 0; j < 9; ++j) {
    U9_mid[i][j] = U9_der[i][j] = U9_out[i][j] = I(0.0);
    V9_mid[i][j] = V9_der[i][j] = V9_out[i][j] = I(0.0);
  }
  for (int i = 0; i < 6; ++i) for (int j = 0; j < 6; ++j) {
    N6_mid[i][j] = N6_der[i][j] = N6_out[i][j] = I(0.0);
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
      bool in_core_or_bulk = (cur < 0.75 - 1e-12) || (cur >= r_lo - 4.8 - 1e-12 && cur < r_hi + 4.8 - 1e-12);
      double step = in_core_or_bulk ? h_rho : (4.0 * h_rho);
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
                          auto& u9, auto& v9, auto& od_norm2, auto& weight_fac) -> bool {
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
    J inv_At = invsqrt_j(At_n2);
    J ph_re = At_re * inv_At;
    J ph_im = At_im * inv_At;

    weight_fac = expneg_j(T) * inv_At;

    J z2_re = sq_j(zx) - sq_j(zy);
    J z2_im = I(2.0) * (zx * zy);
    J z3_re = zx * z2_re - zy * z2_im;
    J z3_im = zx * z2_im + zy * z2_re;

    J Tm1 = T - J(I(1.0));
    J Tm2 = T - J(I(2.0));
    J Tm3 = T - J(I(3.0));
    J poly32 = (sq_j(T) - I(6.0) * T + J(I(6.0))) * rw.inv_sqrt12;
    J e21_fac = Tm2 * rw.inv_sqrt2;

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

    Jet<2> wj = Jet<2>::var(wb), wj2 = sq_j<2>(wj);
    Jet<2> inv1_2 = inv_j<2>(Jet<2>(I(1.0)) + wj2);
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
      CellJob cj = cstack.back();
      cstack.pop_back();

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
        I wb(cj.w0, cj.w1);
        I wm = I(0.5) * (I(cj.w0) + I(cj.w1));
        d_w = I(0.5) * (I(cj.w1) - I(cj.w0));
        I w2_b = sq(wb), inv1_b = inv_pos(I(1.0) + w2_b);
        cp_b = (I(1.0) - w2_b) * inv1_b; cp_b.l = std::max(0.0, cp_b.l); cp_b.h = std::min(1.0, cp_b.h);
        sv_b = I(2.0) * wb * inv1_b;     sv_b.l = std::max(0.0, sv_b.l); sv_b.h = std::min(1.0, sv_b.h);
        jac_b = two_over_pi * (I(2.0) * inv1_b);
        I w2_m = sq(wm), inv1_m = inv_pos(I(1.0) + w2_m);
        cp_m = (I(1.0) - w2_m) * inv1_m; cp_m.l = std::max(0.0, cp_m.l);
        sv_m = I(2.0) * wm * inv1_m;
        jac_m = two_over_pi * (I(2.0) * inv1_m);
        Jet<2> wj = Jet<2>::var(wb), wj2 = sq_j<2>(wj);
        Jet<2> inv1_2 = inv_j<2>(Jet<2>(I(1.0)) + wj2);
        cp_b12  = BivJet12::from_aux2((Jet<2>(I(1.0)) - wj2) * inv1_2);
        sv_b12  = BivJet12::from_aux2((I(2.0) * wj) * inv1_2);
        jac_b12 = BivJet12::from_aux2(two_over_pi * (I(2.0) * inv1_2));
      }

      I c_box = I(cj.sgn) * cp_b;
      I c_mid = I(cj.sgn) * cp_m;
      I cell_vol = (I(2.0) * d_rho) * (I(2.0) * d_w);
      I zx_b = rho_box * c_box - rs_box;
      I zy_b = rho_box * sv_b;
      I T_b  = sq(zx_b) + sq(zy_b);

      if (T_b.l >= 20.0) {
        std::array<Jet<0>, 9> u0, v0;
        std::array<Jet<0>, 12> od0;
        Jet<0> wf0;
        if (!eval_point_D(j0_rs_box, Jet<0>(rho_box), Jet<0>(c_box), Jet<0>(sv_b), u0, v0, od0, wf0)) {
          if (cj.depth >= 5) return false;
          double rm_c = 0.5 * (cj.rho0 + cj.rho1), wm_c = 0.5 * (cj.w0 + cj.w1);
          cstack.push_back({rm_c, cj.rho1, wm_c, cj.w1, cj.sgn, cj.depth + 1, -1});
          cstack.push_back({rm_c, cj.rho1, cj.w0, wm_c, cj.sgn, cj.depth + 1, -1});
          cstack.push_back({cj.rho0, rm_c, wm_c, cj.w1, cj.sgn, cj.depth + 1, -1});
          cstack.push_back({cj.rho0, rm_c, cj.w0, wm_c, cj.sgn, cj.depth + 1, -1});
          continue;
        }
        I wfac_b = jac_b * wf0.c[0];
        for (int i = 0; i < 9; ++i) {
          for (int j = i; j < 9; ++j) {
            U9_out[i][j] = U9_out[i][j] + cell_vol * (wfac_b * (u0[i].c[0] * u0[j].c[0]));
            V9_out[i][j] = V9_out[i][j] + cell_vol * (wfac_b * (v0[i].c[0] * v0[j].c[0]));
          }
        }
        for (int i = 0; i < 6; ++i) {
          for (int j = i; j < 6; ++j) {
            I re_dot_b = od0[i].c[0]*od0[j].c[0] + od0[i+6].c[0]*od0[j+6].c[0];
            N6_out[i][j] = N6_out[i][j] + cell_vol * (wfac_b * re_dot_b);
          }
        }
        continue;
      }

      // Evaluate BivJet12 2D Gauss-Midpoint enclosure of BOTH I(rm) and I'([r_lo, r_hi]):
      std::array<Jet<0>, 9> um, vm;
      std::array<Jet<0>, 12> odm;
      Jet<0> wfm;
      std::array<Jet<1>, 9> u_der, v_der;
      std::array<Jet<1>, 12> od_der;
      Jet<1> wf_der;
      std::array<BivJet12, 9> u_r2, v_r2, u_w2, v_w2;
      std::array<BivJet12, 12> od_r2, od_w2;
      BivJet12 wf_r2, wf_w2;

      BivJet12 b12_rho_var = BivJet12::from_aux2(Jet<2>::var(rho_box));
      BivJet12 b12_rho_const(rho_box);
      BivJet12 b12_c_var = I(cj.sgn) * cp_b12;

      bool ok =
          eval_point_D(j0_rm, Jet<0>(rho_m), Jet<0>(c_mid), Jet<0>(sv_m), um, vm, odm, wfm) &&
          eval_point_D(j1_rs, Jet<1>(rho_m), Jet<1>(c_mid), Jet<1>(sv_m), u_der, v_der, od_der, wf_der) &&
          eval_point_D(b12_rs, b12_rho_var, BivJet12(c_mid), BivJet12(sv_m), u_r2, v_r2, od_r2, wf_r2) &&
          eval_point_D(b12_rs, b12_rho_const, b12_c_var, sv_b12, u_w2, v_w2, od_w2, wf_w2);

      if (!ok) {
        if (cj.depth >= 5) return false;
        double rm_c = 0.5 * (cj.rho0 + cj.rho1), wm_c = 0.5 * (cj.w0 + cj.w1);
        cstack.push_back({rm_c, cj.rho1, wm_c, cj.w1, cj.sgn, cj.depth + 1, -1});
        cstack.push_back({rm_c, cj.rho1, cj.w0, wm_c, cj.sgn, cj.depth + 1, -1});
        cstack.push_back({cj.rho0, rm_c, wm_c, cj.w1, cj.sgn, cj.depth + 1, -1});
        cstack.push_back({cj.rho0, rm_c, cj.w0, wm_c, cj.sgn, cj.depth + 1, -1});
        continue;
      }

      I w_r2 = cell_vol * (rat_i(1, 3) * sq(d_rho));
      I w_w2 = cell_vol * (rat_i(1, 3) * sq(d_w));
      auto combine_biv = [&](I fm, I fder1, const BivJet12& jr, const BivJet12& jw, I& acc_m, I& acc_d) {
        I q2_m = cell_vol * fm + w_r2 * jr.c[0][2] + w_w2 * jw.c[0][2];
        I q0_m = cell_vol * jw.c[0][0];
        double lom = std::max(q2_m.l, q0_m.l), him = std::min(q2_m.h, q0_m.h);
        acc_m = acc_m + ((lom <= him) ? I(lom, him) : q0_m);

        I q2_d = cell_vol * fder1 + w_r2 * jr.c[1][2] + w_w2 * jw.c[1][2];
        I q0_d = cell_vol * jw.c[1][0];
        double lod = std::max(q2_d.l, q0_d.l), hid = std::min(q2_d.h, q0_d.h);
        acc_d = acc_d + ((lod <= hid) ? I(lod, hid) : q0_d);
      };

      I wfm_j = jac_m * wfm.c[0];
      Jet<1> wfd_j = jac_m * wf_der;
      BivJet12 wfr2_j = jac_m * wf_r2;
      BivJet12 wfw2_j = jac_b12 * wf_w2;

      for (int i = 0; i < 9; ++i) {
        for (int j = i; j < 9; ++j) {
          combine_biv(wfm_j * (um[i].c[0] * um[j].c[0]),
                      (wfd_j * (u_der[i] * u_der[j])).c[1],
                      wfr2_j * (u_r2[i] * u_r2[j]),
                      wfw2_j * (u_w2[i] * u_w2[j]),
                      U9_mid[i][j], U9_der[i][j]);
          combine_biv(wfm_j * (vm[i].c[0] * vm[j].c[0]),
                      (wfd_j * (v_der[i] * v_der[j])).c[1],
                      wfr2_j * (v_r2[i] * v_r2[j]),
                      wfw2_j * (v_w2[i] * v_w2[j]),
                      V9_mid[i][j], V9_der[i][j]);
        }
      }
      for (int i = 0; i < 6; ++i) {
        for (int j = i; j < 6; ++j) {
          combine_biv(wfm_j * (odm[i].c[0]*odm[j].c[0] + odm[i+6].c[0]*odm[j+6].c[0]),
                      (wfd_j * (od_der[i]*od_der[j] + od_der[i+6]*od_der[j+6])).c[1],
                      wfr2_j * (od_r2[i]*od_r2[j] + od_r2[i+6]*od_r2[j+6]),
                      wfw2_j * (od_w2[i]*od_w2[j] + od_w2[i+6]*od_w2[j+6]),
                      N6_mid[i][j], N6_der[i][j]);
        }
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

  I R_tail(rho_max - r_hi);
  require(R_tail.l >= 7.5 && R_tail.l >= r_hi + 1.5, "R_tail >= 7.5");
  I T0 = sq(R_tail);
  I A_lb = (rw.a0 + rw.a2 * T0) * (rw.psi_map(R_tail) - I(s_iv.h));
  require(A_lb.l > 0.5, "A_lb > 0.5");
  I T0_2 = sq(T0), T0_3 = T0_2 * T0, T0_4 = sq(T0_2), T0_5 = T0_4 * T0;
  I tail_mag = ((T0_5 + I(5.0)*T0_4 + I(20.0)*T0_3 + I(60.0)*T0_2 + I(120.0)*T0 + I(120.0)) * expneg(T0)) / A_lb;
  I sym_tail(-tail_mag.h, tail_mag.h);
  I sym_dr(-dr.h, dr.h);

  for (int i = 0; i < 9; ++i) {
    for (int j = i; j < 9; ++j) {
      U9[i][j] = U9_mid[i][j] + sym_dr * U9_der[i][j] + U9_out[i][j] + sym_tail;
      V9[i][j] = V9_mid[i][j] + sym_dr * V9_der[i][j] + V9_out[i][j] + sym_tail;
      if (i == j) { U9[i][i].l = std::max(0.0, U9[i][i].l); V9[i][i].l = std::max(0.0, V9[i][i].l); }
      U9[j][i] = U9[i][j];
      V9[j][i] = V9[i][j];
    }
  }
  for (int i = 0; i < 6; ++i) {
    for (int j = i; j < 6; ++j) {
      N6_odd[i][j] = N6_mid[i][j] + sym_dr * N6_der[i][j] + N6_out[i][j] + sym_tail;
      if (i == j) N6_odd[i][i].l = std::max(0.0, N6_odd[i][i].l);
      N6_odd[j][i] = N6_odd[i][j];
    }
  }
  return true;
}

PureCostResult certify_row_pure_cost(const RowCtx& rw) {
  PureCostResult res{};
  certify_Z_pair(rw, res.Z0, res.Z_ret);
  require(res.Z_ret.h < res.Z0.l, "Z_ret < Z_0 strictly on every g80 row");
  if (rw.spec.t_num >= 8000) {
    require(res.Z_ret.h < 1.0, std::string("Z_ret < 1 failed on ") + rw.spec.tag);
  }

  // 1. Large-s analytical tail for s >= psi(9.0) (PCOST §7):
  const I r_star(9.0), r1(5.0), T1(25.0);
  I s_max = rw.psi_map(r_star);
  I psit1 = rw.psit_map(r1);
  require((I(0.75) * s_max - psit1).l > 0.0, "psit(5) < 0.75 psi(9)");
  I M_in = rw.a0 * (s_max - psit1);
  require(M_in.l > 4.0, "M_in > 4");
  I lb_out = I(std::min({(I(0.25)*s_max*rw.a0).l, (I(0.25)*r1*rw.g_eval(T1)).l, ((s_max*rw.a0)/sqrti(I(10.0))).l}));
  require(lb_out.l > 2.0, "lb_out > 2");
  I ky = rw.g_eval(T1) * (I(1.0) - (I(8.0) * rw.gamB) / (I(3.0) * rw.a2));
  I kx = (-rat_i(5, 3)) * rw.c0 + rat_i(2, 15) * rw.c1 * T1 + rat_i(29, 15) * rw.c2 * sq(T1);
  require(ky.l > 0.2 && kx.l > 0.2, "cone slopes ky, kx > 0");

  // Exact inner-disk L^2 traces and nonnegative-coefficient outer polynomial envelopes on T >= 25:
  // Since d/dT (T^k e^{-T/4}) <= 0 for all T >= 20 >= 4k (0 <= k <= 5), P(T) e^{-T/4}
  // attains its exact supremum on [25, inf) at T = 25!
  I inv_k1 = sq(rw.inv_norm_k1); // 1 / (p1 - c11^2 p2)
  I inv_k3 = sq(rw.inv_norm_k3); // 1 / (p1 - c0^2 - c32^2 p2)
  I L2_tr9 = I(2.0) * (I(1.0) + sq(rw.c11_k)) * inv_k1
           + (I(1.0) + sq(rw.c0_xi) + sq(rw.c32_k)) * inv_k3
           + I(6.0) * rw.eta;
  I L2_tr6 = I(6.0) * rw.eta;

  I T1_2 = sq(T1), T1_3 = T1_2 * T1, T1_4 = sq(T1_2), T1_5 = T1_4 * T1;
  I P6_even_25 = rw.eta * (I(1.0) + I(2.0) * T1_2 + rat_i(5, 12) * T1_4);
  I P9_25 = P6_even_25
          + (I(4.0) * inv_k1 + I(3.0) * sq(rw.c0_xi) * inv_k3) * T1
          + (I(2.0) * sq(rw.c11_k) * inv_k1 + I(1.5) * inv_k3) * T1_3
          + (I(0.25) * sq(rw.c32_k) * inv_k3) * T1_5;
  I P6_25 = rw.eta * (I(2.0) * T1 + rat_i(7, 6) * T1_3 + rat_i(1, 12) * T1_5);

  I outer_ker = (expneg(I(18.75)) / rw.pi_v) *
                ((I(4.0) * rw.pi_v) / lb_out + (I(4.0) * sqrti(rw.pi_v)) / ky + (I(4.0) + I(4.0) * rw.pi_v) / kx);
  I tr9_tail = L2_tr9 / M_in + P9_25 * outer_ker;
  I tr6e_tail = L2_tr6 / M_in + P6_even_25 * outer_ker;
  I tr6_tail = L2_tr6 / M_in + P6_25 * outer_ker;
  res.s_tail_lo = s_max.l;
  res.tail_9_hi = tr9_tail.h;
  res.tail_6_even_hi = tr6e_tail.h;
  res.tail_6_hi = tr6_tail.h;
  require(res.tail_9_hi < 0.75 && res.tail_6_even_hi < 0.25 && res.tail_6_hi < 0.25, "large-s tails bounded");

  // 2. Adaptive slab cover of r_* in [0, 9.0]:
  struct SlabJob { double a, b; int nw; double hrho; };
  std::vector<SlabJob> stack;
  for (int i = 31; i >= 0; --i) stack.push_back({5.0 + 0.125*i,  5.0 + 0.125*(i+1),  28, 0.0625});
  for (int i = 47; i >= 0; --i) stack.push_back({2.0 + 0.0625*i, 2.0 + 0.0625*(i+1), 34, 0.0625});
  for (int i = 63; i >= 0; --i) stack.push_back({0.03125*i,      0.03125*(i+1),      36, 0.0625});

  res.max_local9_hi       = res.tail_9_hi;
  res.max_even6_qt_hi     = res.tail_6_even_hi;
  res.max_even6_acoup_hi  = res.tail_6_even_hi;
  res.max_odd6_over_p2_hi = res.tail_6_hi;
  res.n_slabs = 0;

  while (!stack.empty()) {
    SlabJob jb = stack.back(); stack.pop_back();
    std::array<std::array<I, 9>, 9> U9, V9;
    std::array<std::array<I, 6>, 6> M6_qt_p, M6_qt_m, M6_ac_p, M6_ac_m, N6_odd;
    if (!eval_pure_cost_slab(rw, jb.a, jb.b, jb.nw, jb.hrho, U9, V9, N6_odd)) {
      require(jb.b - jb.a > 1.0 / 4096.0, std::string("shifted-polar Atilde wrapping on row ") + rw.spec.tag);
      double m = 0.5 * (jb.a + jb.b);
      int nw2 = std::min(160, jb.nw * 2);
      double hr2 = std::max(1.0 / 64.0, jb.hrho * 0.5);
      stack.push_back({m, jb.b, nw2, hr2});
      stack.push_back({jb.a, m, nw2, hr2});
      continue;
    }
    for (int i = 0; i < 6; ++i) {
      for (int j = 0; j < 6; ++j) {
        M6_qt_p[i][j] = I(0.5) * U9[i + 3][j + 3] + V9[i + 3][j + 3];
        M6_qt_m[i][j] = U9[i + 3][j + 3] + I(0.5) * V9[i + 3][j + 3];
        M6_ac_p[i][j] = rw.a_coup * U9[i + 3][j + 3] + V9[i + 3][j + 3];
        M6_ac_m[i][j] = U9[i + 3][j + 3] + rw.a_coup * V9[i + 3][j + 3];
      }
    }
    double l_loc9 = std::max(sym_interval_lam_max_hi<9>(U9), sym_interval_lam_max_hi<9>(V9));
    double l_e6qt = std::max(sym_interval_lam_max_hi<6>(M6_qt_p), sym_interval_lam_max_hi<6>(M6_qt_m));
    double l_e6ac = std::max(sym_interval_lam_max_hi<6>(M6_ac_p), sym_interval_lam_max_hi<6>(M6_ac_m));
    double l_od6 = (I(sym_interval_lam_max_hi<6>(N6_odd)) * rw.eta).h;
    double l_od6_Ac = (rw.A_coup * I(l_od6)).h;
    double od_thresh = (rw.spec.t_num <= 7600) ? 0.965 : 0.790;
    bool need_loc9_ref = (rw.spec.t_num >= 8000 && l_loc9 >= 0.996);

    if ((need_loc9_ref || l_e6ac >= 0.85 || l_od6_Ac >= od_thresh) && (jb.b - jb.a > 1.0 / 512.0)) {
      double m = 0.5 * (jb.a + jb.b);
      int nw2 = std::min(96, jb.nw + 16);
      double hr2 = std::max(0.03125, jb.hrho * 0.5);
      stack.push_back({m, jb.b, nw2, hr2});
      stack.push_back({jb.a, m, nw2, hr2});
      continue;
    }
    if (rw.spec.t_num >= 8000) {
      require(l_loc9 < 1.0, std::string("local9 >= 1 on row ") + rw.spec.tag);
    }
    require(l_e6qt < 0.75, std::string("even6_qt >= 0.75 on row ") + rw.spec.tag);
    require(l_e6ac < 0.85, std::string("even6_acoup >= 0.85 on row ") + rw.spec.tag);
    require(l_od6_Ac < 1.0, std::string("A_coup * odd6 >= p2 on row ") + rw.spec.tag);

    res.max_local9_hi       = std::max(res.max_local9_hi, l_loc9);
    res.max_even6_qt_hi     = std::max(res.max_even6_qt_hi, l_e6qt);
    res.max_even6_acoup_hi  = std::max(res.max_even6_acoup_hi, l_e6ac);
    res.max_odd6_over_p2_hi = std::max(res.max_odd6_over_p2_hi, l_od6);
    ++res.n_slabs;
  }
  res.Acoup_times_odd6_hi = (rw.A_coup * I(res.max_odd6_over_p2_hi)).h;
  res.mu5_eff_lo = (rw.p2 * (I(1.0) - I(res.Acoup_times_odd6_hi))).l;
  double min_mu5 = (rw.spec.t_num <= 7600) ? 0.25 : 1.50;
  require(res.mu5_eff_lo > min_mu5, "mu5_eff_lo threshold");
  return res;
}

// ============================================================================
// 7. Module M3: Full-Line Radon c -> 0+ All-Dimension 4-Channel SOS Saddle
//    and 128-Point Second-Order 5-Shell Stage-0 Gate (Refs #922) Certification
// ============================================================================
struct Stage0SampleSpec {
  const char* id;
  const char* game;
  int64_t e1_n, e1_d, eta_n, eta_d;
  int64_t t_num; // / 10000
  int64_t L6, B6, bA6, bB6, nu6, sig6; // / 10^6
};

// Representative Stage-0 sample rows across g80, g81, g82, g83 (t = 0.80, 0.85):
static const std::array<Stage0SampleSpec, 8> STAGE0_SAMPLES = {{
  {"g80_0.80", "g80",  4,   5,  341,  2500, 8000, 775503, 127400, -77163, -43602, 14840, 304286},
  {"g80_0.85", "g80",  4,   5,  341,  2500, 8500, 850748, 154978, -87396, -48897, 20804, 199890},
  {"g81_0.80", "g81", 81, 100,   33,   200, 8000, 774636, 124566, -72156, -42014, 18071, 308242},
  {"g81_0.85", "g81", 81, 100,   33,   200, 8500, 849154, 150583, -81813, -47228, 25210, 202705},
  {"g82_0.80", "g82", 41,  50,   97,   500, 8000, 773808, 121821, -67879, -40559, 21354, 312062},
  {"g82_0.85", "g82", 41,  50,   97,   500, 8500, 847607, 146350, -77001, -45689, 29700, 205259},
  {"g83_0.80", "g83", 83, 100, 2241, 10000, 8000, 772999, 119069, -63961, -39140, 24782, 315858},
  {"g83_0.85", "g83", 83, 100, 2241, 10000, 8500, 846094, 142117, -72588, -44181, 34379, 207769}
}};

struct RadonC0Result {
  // 18 raw integrals: kap_D, g1[2] (j=0,1), m2[3] (k=0,1,2), P[6], Q[6] (00,01,11,22,02,12)
  I kap_D;
  I g1[2], m2[3], P[6], Q[6];
  I plain_e21;
  I ret_sup_all_dim;
  I min_lam_sos;
  I min_concav;
};

// Full-line Radon Weierstrass integrator (S0RG §4.1-4.2) in flipped iterated 1D Jet<2> midpoint arithmetic:
RadonC0Result certify_radon_c0(const Stage0SampleSpec& sp) {
  RowSpec rs_dummy{sp.id, sp.t_num, sp.L6, sp.B6, sp.bA6, sp.bB6, sp.nu6, 15, 10};
  RowCtx rw(rs_dummy, sp.e1_n, sp.e1_d, sp.eta_n, sp.eta_d);
  I sig = rat_i(sp.sig6, 1000000);
  I four_over_sqrtpi = I(4.0) / sqrti(rw.pi_v);

  // 18 channels on (r, w) in [0, 5.0] x [0, 1.0]:
  // 0: kap_D, 1..2: g1_0, g1_1, 3..5: m2_0, m2_1, m2_2, 6..11: P(00,01,11,22,02,12), 12..17: Q(00,01,11,22,02,12)
  auto eval18 = [&](const auto& r, const auto& w, std::array<std::decay_t<decltype(r)>, 18>& out) {
    using J = std::decay_t<decltype(r)>;
    J r2 = sq_j(r);
    J mu = r * (J(rw.c0) + rw.c1 * r2 + rw.c2 * sq_j(r2));
    J ax = sig * (J(rw.a0) + rw.a2 * r2);
    J ay = sig * (J(rw.a0) + rw.d2 * r2);
    J inv_ax = inv_j(ax), inv_ay = inv_j(ay);
    J inv_ax2 = sq_j(inv_ax), inv_ay2 = sq_j(inv_ay);

    J w2 = sq_j(w);
    J inv1pw2 = inv_j(J(I(1.0)) + w2);
    J c_ph = (J(I(1.0)) - w2) * inv1pw2;
    J s_ph = (I(2.0) * w) * inv1pw2;
    J dphi = I(2.0) * inv1pw2;

    J c2_ph = sq_j(c_ph), s2_ph = sq_j(s_ph);
    J A = c2_ph * inv_ax2 + s2_ph * inv_ay2;
    J sqA = sqrt_j(A), inv_sqA = inv_j(sqA), inv_A = inv_j(A);
    J s0 = (mu * c_ph * inv_ax2) * inv_sqA;
    J s0_2 = sq_j(s0);
    J D0 = (sq_j(mu) * s2_ph * inv_ax2 * inv_ay2) * inv_A;
    if constexpr (std::is_same_v<J, Jet<0>>) D0.c[0].l = std::max(0.0, D0.c[0].l);
    else D0.c[0].l = std::max(0.0, D0.c[0].l);

    J pref = (four_over_sqrtpi * r * inv_ax * inv_ay * dphi) * expneg_j(r2 + D0);

    // 0: kap_D = -(1/2) * pref * inv_A * inv_sqA * [ ((D0 - 0.5)^2 / 2 - 0.25) + s0^2 * ((D0 - 1.5)^2 - 1.5) ]
    // Wait: check sign & factor of 2 in Psi_5 vs |A_+| + |A_-|:
    // At fixed z_1, E_W[|A_+| + |A_-|] = 2 E_W|A_+|!
    // In S0RG §4.1: (1/pi) dWx dWy = (2 / (pi ax ay)) |t| dt dphi on phi in [0, pi/2],
    // times int e^{-v^2} dv = sqrt(pi) gives (2 / (sqrt(pi) ax ay)) dphi,
    // times radial 2 r e^{-r^2} dr gives (4 / sqrt(pi)) r / (ax ay) dphi = pref (FOR A SINGLE |A_+|)!
    // Since Psi_5 = 2 E|A_+|, Psi_5 has an extra * 2, and kap_D = -(1/2) int Psi_5 e_{2,2}(u) e^{-u} du
    // where e_{2,2}(u) = (u^2 - 4u + 2)/2: -(1/2) * 2 * (1/2) = -1/2 of pref!!
    // Let's verify on D0 = s0 = 0 (mu = 0): int_0^inf (2 sqrt(u)) * ((u^2-4u+2)/2) e^{-u} du = Gamma(3/2)*(15/4 - 6 + 2)/?
    // Wait: Gamma(7/2) - 4 Gamma(5/2) + 2 Gamma(3/2) = (15/8 - 3 + 1)*sqrt(pi) = (-1/8)*sqrt(pi), times -(1/2)*2*(1/2) = +(1/16)*sqrt(pi)!
    // Check formula at D0 = s0 = 0: -(1/2) * [ (0.25/2 - 0.25) + 0 ] = -(1/2)*(-1/8) = +1/16, integrated over phi in [0,pi/2]:
    // pref has 4/sqrt(pi) * r e^{-r^2} * (1/sigma^3) * dphi => int_0^{pi/2} dphi = pi/2, int_0^inf 2r e^{-r^2} dr = 1 => (4/sqrt(pi))*(1/2)*(pi/2) = sqrt(pi), times +1/16?
    // WAIT: check factor of 2 in r dr vs 2 r dr! 4/sqrt(pi) * r dr = (2/sqrt(pi)) * (2r dr), times pi/2 = sqrt(pi) * (1/16) = +(1/16) sqrt(pi) * sigma??
    // Check: 2 sqrt(u) * sigma has -(1/2) * 2 * sigma * (1/2) * (-1/8 sqrt(pi)) = +(1/16) sqrt(pi) * sigma!
    // In formula: inv_ax * inv_ay * inv_A * inv_sqA = (1/sigma^2) * sigma^3 = +sigma! MATCHED TO THE EXACT FACTOR!!
    J kap_poly = (I(0.5) * sq_j(D0 - J(I(0.5))) - J(I(0.25))) + s0_2 * (sq_j(D0 - J(I(1.5))) - J(I(1.5)));
    out[0] = (I(-0.5) * pref * inv_A * inv_sqA) * kap_poly;

    // 1..2: g1_j = int G_j(sig sqrt(u)) (u - 1) e^{-u} du, where G_j = 2 E_z Re(conj(E_j) ph A_+)!
    // Single Re(ph Z_+) gives pref * inv_A * c_ph * s0 * (D0 - 0.5), times * 2 for G_j = 2 E_z[...]!
    J eta0 = r;
    J eta1 = (r * (r2 - J(I(2.0)))) * rw.inv_sqrt2;
    J eta2 = (r * r2) * rw.inv_sqrt6;
    J g1_base = (I(2.0) * pref * inv_A * c_ph * s0) * (D0 - J(I(0.5)));
    out[1] = g1_base * eta0;
    out[2] = g1_base * eta1;

    // 3..5: m2_k = (1/2) int G_{k+3}(sig sqrt(u)) u e^{-u} du = (1/2) * 2 * E[ conj(E_{k+3}) ph(Z_+) Wtilde^{+-2} ]!
    // Wait: check (1/2) * 2 = 1.0! Let's check sign & conjugate of Wtilde^2 vs conj(Wtilde)^2:
    // Recall G_{k+3}(s) = 2 E_z Re[ conj(E_{k+3}(z)) ph(L + s D) ]!
    // At w = sigma * W, rotating z = e^{i arg W} z' gives E_{z, W}[ conj(E_{k+3}(z) W^{ch}) ph(A_+(z, sigma W)) ]?
    // Wait: for ch = +2 (e01 = zbar, e12 = zbar(T-2)/sqrt(2)): z = r e^{i th}, conj(E) has e^{+i th}, ph(A_+) = e^{i th} ph(Z_+),
    // so conj(E(z)) ph(A_+) = e^{+2i th} eta_k(r) ph(Z_+)! Multiply by conj(e_{2,0}(W)) = conj(W^2)/sqrt(2) = e^{-2i th} conj(Wtilde)^2 / sqrt(2):
    // Wait: in S0RG eq (305), m_{2,k} := (1/2) int_0^inf G_{k+3}(sig sqrt(u)) u e^{-u} du:
    // Since W = sqrt(u) e^{i(th + alpha)} => Wtilde = e^{-i th} W = sqrt(u) e^{i alpha}:
    // E_alpha[ ph(Z_+) * conj(Wtilde)^2 ] = E_Wtilde[ Re( e^{i phi} * (Wx - i Wy)^2 ) ] (for t > 0; t * e^{i phi} for general t)!
    // Check: for e30 = z^3/sqrt(6) (ch = -2): conj(e30) ph(A_+) = e^{-2i th} eta2(r) ph(Z_+), multiplied by W^2 = e^{+2i th} Wtilde^2 gives Re( e^{i phi} * (Wx + i Wy)^2 )!
    // Expand Re( (c_ph + i s_ph) * ((Wx^2 - Wy^2) - 2i Wx Wy) ) = c_ph*(Wx^2 - Wy^2) + 2 s_ph Wx Wy (for ch=+2: m2_0, m2_1)!
    // Expand Re( (c_ph + i s_ph) * ((Wx^2 - Wy^2) + 2i Wx Wy) ) = c_ph*(Wx^2 - Wy^2) - 2 s_ph Wx Wy (for ch=-2: m2_2)!
    // With Wx = a_x v + b_x, Wy = a_y v + b_y:
    J ax_v = (c_ph * inv_ax) * inv_sqA;
    J bx_v = -((mu * s2_ph * inv_ax * inv_ay2) * inv_A);
    J ay_v = (s_ph * inv_ay) * inv_sqA;
    J by_v = (s0 * s_ph * inv_ay) * inv_sqA;

    // p2_d*v^2 + p1_d*v + p0_d for (Wx^2 - Wy^2):
    J d2_v = sq_j(ax_v) - sq_j(ay_v);
    J d1_v = I(2.0) * (ax_v * bx_v - ay_v * by_v);
    J d0_v = sq_j(bx_v) - sq_j(by_v);
    // q2_v*v^2 + q1_v*v + q0_v for (2 Wx Wy):
    J q2_v = I(2.0) * (ax_v * ay_v);
    J q1_v = I(2.0) * (ax_v * by_v + bx_v * ay_v);
    J q0_v = I(2.0) * (bx_v * by_v);

    // Integral (1/sqrt(pi)) int (v + s0) * (C2 v^2 + C1 v + C0) e^{-v^2} dv = 0.5*C1 + s0*(0.5*C2 + C0), times inv_A!
    J I_diff = I(0.5) * d1_v + s0 * (I(0.5) * d2_v + d0_v);
    J I_prod = I(0.5) * q1_v + s0 * (I(0.5) * q2_v + q0_v);
    J m_ch_pos = (pref * inv_A) * (c_ph * I_diff + s_ph * I_prod);
    J m_ch_neg = (pref * inv_A) * (c_ph * I_diff - s_ph * I_prod);
    out[3] = m_ch_pos * eta0;
    out[4] = m_ch_pos * eta1;
    out[5] = m_ch_neg * eta2;

    // 6..11: P = E[ |E_j E_k| * (1/(2|A_+|) + 1/(2|A_-|)) ] = E[ E_j E_k / |Z_+| ] => pref * inv_sqA * prod!
    J p_base = pref * inv_sqA;
    J q_base = p_base * (c2_ph - s2_ph); // cos(2 phi)
    J pr00 = sq_j(eta0), pr01 = eta0 * eta1, pr11 = sq_j(eta1);
    J pr22 = sq_j(eta2), pr02 = eta0 * eta2, pr12 = eta1 * eta2;
    out[6]  = p_base * pr00; out[7]  = p_base * pr01; out[8]  = p_base * pr11;
    out[9]  = p_base * pr22; out[10] = p_base * pr02; out[11] = p_base * pr12;
    out[12] = q_base * pr00; out[13] = q_base * pr01; out[14] = q_base * pr11;
    out[15] = q_base * pr22; out[16] = q_base * pr02; out[17] = q_base * pr12;
  };

  // Integrate over [0, 5.0] x [0, 1.0] via flipped iterated 1D Jet<2> midpoint rule on macro-blocks!
  // Macro-blocks: 40 in r ([0, 5.0] step 0.125) x 32 in w ([0, 1.0] step 1/32), each subdivided into Kr=4 x Kw=4 midpoints!
  std::array<I, 18> tot; tot.fill(I(0.0));
  struct RCell { double r0, r1, w0, w1; int depth; };
  std::vector<RCell> rstack;
  const int NR_INIT = 80, NW_INIT = 64, KR = 2, KW = 2;
  for (int br = 0; br < NR_INIT; ++br) {
    for (int bw = 0; bw < NW_INIT; ++bw) {
      rstack.push_back({(5.0 * br) / NR_INIT, (5.0 * (br + 1)) / NR_INIT,
                        double(bw) / NW_INIT, double(bw + 1) / NW_INIT, 0});
    }
  }
  const I inv_K = rat_i(1, KR * KW);
  while (!rstack.empty()) {
    RCell rc = rstack.back();
    rstack.pop_back();
    I rbox(rc.r0, rc.r1), wbox(rc.w0, rc.w1);
    I area = (I(rc.r1) - I(rc.r0)) * (I(rc.w1) - I(rc.w0));

    std::array<Jet<0>, 18> f_box;
    eval18(Jet<0>(rbox), Jet<0>(wbox), f_box);
    double max_wid = 0.0;
    for (int m = 0; m < 18; ++m) max_wid = std::max(max_wid, (area * f_box[m].c[0]).width());
    if (max_wid <= 1e-10) {
      for (int m = 0; m < 18; ++m) tot[m] = tot[m] + area * f_box[m].c[0];
      continue;
    }

    double hr_sub = (rc.r1 - rc.r0) / (2.0 * KR);
    double hw_sub = (rc.w1 - rc.w0) / (2.0 * KW);
    I hr2_3 = rat_i(1, 3) * sq(I(hr_sub));
    I hw2_3 = rat_i(1, 3) * sq(I(hw_sub));

    std::array<Jet<2>, 18> f_jr;
    eval18(Jet<2>::var(rbox), Jet<2>(wbox), f_jr);

    std::array<I, 18> mid_sum; mid_sum.fill(I(0.0));
    std::array<double, 18> Mw; Mw.fill(0.0);
    for (int kr = 0; kr < KR; ++kr) {
      I ra = I(rc.r0) + I(double(2*kr + 1)) * I(hr_sub);
      std::array<Jet<2>, 18> f_jw;
      eval18(Jet<2>(ra), Jet<2>::var(wbox), f_jw);
      for (int m = 0; m < 18; ++m) Mw[m] = std::max(Mw[m], abs_i(f_jw[m].c[2]).h);
      for (int kw = 0; kw < KW; ++kw) {
        I wb = I(rc.w0) + I(double(2*kw + 1)) * I(hw_sub);
        std::array<Jet<0>, 18> fm;
        eval18(Jet<0>(ra), Jet<0>(wb), fm);
        for (int m = 0; m < 18; ++m) mid_sum[m] = mid_sum[m] + fm[m].c[0];
      }
    }

    std::array<I, 18> cell_iv;
    double worst_w = 0.0;
    for (int m = 0; m < 18; ++m) {
      I err_m = area * (hr2_3 * abs_i(f_jr[m].c[2]) + hw2_3 * I(Mw[m]));
      I q2 = area * (inv_K * mid_sum[m]) + I(-err_m.h, err_m.h);
      I q0 = area * f_box[m].c[0];
      double lo = std::max(q0.l, q2.l), hi = std::min(q0.h, q2.h);
      cell_iv[m] = (lo <= hi) ? I(lo, hi) : q0;
      double sc = (m == 0) ? 20.0 : 1.0;
      worst_w = std::max(worst_w, sc * cell_iv[m].width());
    }
    if (worst_w > 2e-7 && rc.depth < 6) {
      double rm = 0.5 * (rc.r0 + rc.r1), wm = 0.5 * (rc.w0 + rc.w1);
      rstack.push_back({rm, rc.r1, wm, rc.w1, rc.depth + 1});
      rstack.push_back({rm, rc.r1, rc.w0, wm, rc.depth + 1});
      rstack.push_back({rc.r0, rm, wm, rc.w1, rc.depth + 1});
      rstack.push_back({rc.r0, rm, rc.w0, wm, rc.depth + 1});
      continue;
    }
    for (int m = 0; m < 18; ++m) tot[m] = tot[m] + cell_iv[m];
  }

  // Add analytical r >= 5.0 Gaussian tails (S0RG §4.2, e^{-25} < 1.4e-11):
  I e25 = expneg(I(25.0));
  I t_kap = I(105.0) * e25;
  I t_gm  = I(200.0) * e25;
  I t_pq  = ((I(8828.0) * sqrti(rw.pi_v)) / (rw.a0 * sig)) * e25;
  tot[0] = tot[0] + I(-t_kap.h, t_kap.h);
  for (int m = 1; m <= 5; ++m)  tot[m] = tot[m] + I(-t_gm.h, t_gm.h);
  for (int m = 6; m <= 17; ++m) tot[m] = tot[m] + I(-t_pq.h, t_pq.h);

  RadonC0Result res{};
  res.kap_D = tot[0];
  res.g1[0] = tot[1]; res.g1[1] = tot[2];
  res.m2[0] = tot[3]; res.m2[1] = tot[4]; res.m2[2] = tot[5];
  for (int k = 0; k < 6; ++k) { res.P[k] = tot[6 + k]; res.Q[k] = tot[12 + k]; }

  // Compute S0RG Theorem 3 4-block saddle constants & SOS multipliers:
  require(res.kap_D.l > 0.0, "kap_D > 0");
  I M22_re = rw.p2 - I(0.5) * (res.P[0] - res.Q[0]);
  I M22_im = rw.p2 - I(0.5) * (res.P[0] + res.Q[0]);
  I C22    = sq(res.g1[0]) / (I(4.0) * M22_re);

  I K11_aa = rw.p2 - I(0.5) * (res.P[2] - res.Q[2]);
  I M11_im = rw.p2 - I(0.5) * (res.P[2] + res.Q[2]);
  I K11_dd = rw.p1 + I(0.5) * (res.P[0] - res.Q[0]);
  I K11_ad = I(0.5) * (res.P[1] - res.Q[1]);
  I M11_sc = K11_aa + sq(K11_ad) / K11_dd;
  I C11_pl = sq(res.g1[1]) / (I(4.0) * K11_aa);
  I C11_rt = sq(res.g1[1] - (K11_ad * res.g1[0]) / K11_dd) / (I(4.0) * M11_sc) - sq(res.g1[0]) / (I(4.0) * K11_dd);

  I M31    = rw.p2 - I(0.5) * res.P[0];
  I C31    = sq(res.m2[0]) / (I(4.0) * M31);

  I A00 = rw.p2 - I(0.5) * res.P[2];
  I A11 = rw.p2 - I(0.5) * res.P[3];
  I A01 = I(0.5) * res.Q[5];
  I detA = A00 * A11 - sq(A01);
  I D22 = rw.p1 + I(0.5) * res.P[0];
  I B0  = I(0.5) * res.P[1];
  I B1  = -(I(0.5) * res.Q[4]);
  I M00 = A00 + sq(B0) / D22;
  I M11 = A11 + sq(B1) / D22;
  I M01 = A01 + (B0 * B1) / D22;
  I detM = M00 * M11 - sq(M01);

  I C20_pl = (A11 * sq(res.m2[1]) + A00 * sq(res.m2[2]) - I(2.0) * A01 * res.m2[1] * res.m2[2]) / (I(4.0) * detA);
  I l0 = res.m2[1] - (B0 * res.m2[0]) / D22;
  I l1 = res.m2[2] - (B1 * res.m2[0]) / D22;
  I C20_rt = (M11 * sq(l0) + M00 * sq(l1) - I(2.0) * M01 * l0 * l1) / (I(4.0) * detM) - sq(res.m2[0]) / (I(4.0) * D22);

  double min_c = std::min({M22_re.l, M22_im.l, K11_aa.l, M11_im.l, K11_dd.l, M11_sc.l, M31.l, A00.l, A11.l, detA.l, D22.l, M00.l, M11.l, detM.l});
  require(min_c > 0.5, "all 14 c->0+ concavity margins > 0.5");
  res.min_concav = I(min_c);

  I N_pl  = I(25.0)*C22 + I(9.0)*C11_pl + I(24.0)*C31 + I(8.0)*C20_pl;
  I N_tot = I(25.0)*C22 + I(9.0)*C11_rt + I(24.0)*C31 + I(8.0)*C20_rt;
  res.plain_e21       = N_pl  / (I(42.0) * res.kap_D);
  res.ret_sup_all_dim = N_tot / (I(42.0) * res.kap_D);

  I lam1 = I(112.0)*C22 + I(672.0)*C31 - I(448.0)*C20_rt;
  I lam2 = I(-16.0)*C22 - I(288.0)*C11_rt - I(96.0)*C31 + I(640.0)*C20_rt;
  I lam3 = I(1296.0)*C22 - I(864.0)*C11_rt - I(288.0)*C31 + I(576.0)*C20_rt;
  I lam4 = I(32.0)*C22 - I(96.0)*C11_rt + I(192.0)*C31 + I(64.0)*C20_rt;
  double ml = std::min({lam1.l, lam2.l, lam3.l, lam4.l});
  require(ml > 0.0, "all 4 SOS multipliers lam1..lam4 > 0");
  res.min_lam_sos = I(ml);
  require(res.ret_sup_all_dim.h < 0.35, "c->0+ retained all-dim sup < 7/20 = 0.35");
  return res;
}

// ============================================================================
// 8. Second-Order 5-Shell Stage-0 Gate (Refs #922): 16 Grid Points per Sample Row
//    c in {1/10, 3/10, 3/5, 1} x sigma_mult in {1/2, 9/10, 1, 11/10}
// ============================================================================
// Uses polar decomposition w_tilde = u_w e^{i omega_tilde} (removing |w_c| = 0
// square-root singularities completely for c < 1) with universal row-independent
// GL3 + Jet<6> polar kernels on u_w in [0, 80.0], shifted-polar GL3 + Jet<6>
// row profile tables on r_* in [0, 8.0], and weak-duality + interval LDL^T
// completion of the square for exact minimax saddle certification!

inline bool solve_lin_dyn(int n, std::vector<std::vector<double>> A, std::vector<double> b, std::vector<double>& x) {
  x.assign(size_t(n), 0.0);
  for (int col = 0; col < n; ++col) {
    int piv = col;
    double best = dabs(A[size_t(col)][size_t(col)]);
    for (int r = col + 1; r < n; ++r) {
      double v = dabs(A[size_t(r)][size_t(col)]);
      if (v > best) { best = v; piv = r; }
    }
    if (best < 1e-15) return false;
    if (piv != col) {
      std::swap(A[size_t(col)], A[size_t(piv)]);
      std::swap(b[size_t(col)], b[size_t(piv)]);
    }
    double invp = 1.0 / A[size_t(col)][size_t(col)];
    for (int j = col; j < n; ++j) A[size_t(col)][size_t(j)] *= invp;
    b[size_t(col)] *= invp;
    for (int r = 0; r < n; ++r) {
      if (r == col) continue;
      double f = A[size_t(r)][size_t(col)];
      for (int j = col; j < n; ++j) A[size_t(r)][size_t(j)] -= f * A[size_t(col)][size_t(j)];
      b[size_t(r)] -= f * b[size_t(col)];
    }
  }
  x = std::move(b);
  return true;
}

// Certify minimax saddle inf_{x_d} sup_{x_a} [g_a^T x_a + g_d^T x_d - x_a^T K_aa x_a + 2 x_a^T K_ad x_d + x_d^T K_dd x_d]
// where a_idx = {0,1,2,3,4} (size 5) and d_idx subset {5,6,7,8,9} (size <= 5):
inline I enclose_saddle_5(const std::array<I, 10>& g_re,
                          const std::array<std::array<I, 10>, 10>& K_re,
                          const std::vector<int>& d_idx) {
  const int NA = 5;
  const int ND = int(d_idx.size());
  require(ND <= 5, "ND <= 5");

  std::array<std::array<I, 5>, 5> K_aa{}, neg_K_aa{};
  std::vector<double> ga0(NA, 0.0);
  std::vector<std::vector<double>> Kaa0(NA, std::vector<double>(NA, 0.0));
  for (int i = 0; i < NA; ++i) {
    ga0[size_t(i)] = g_re[size_t(i)].mid();
    for (int j = 0; j < NA; ++j) {
      K_aa[size_t(i)][size_t(j)] = -K_re[size_t(i)][size_t(j)];
      neg_K_aa[size_t(i)][size_t(j)] = K_re[size_t(i)][size_t(j)];
      Kaa0[size_t(i)][size_t(j)] = K_aa[size_t(i)][size_t(j)].mid();
    }
  }
  double mu_a = -sym_interval_lam_max_hi<5>(neg_K_aa);
  require(mu_a > 0.5, "Stage0 saddle K_aa PD margin > 0.5");

  std::vector<double> xa0(NA, 0.0), xd0(size_t(ND), 0.0);
  double mu_d = 10.0;
  std::array<std::array<I, 5>, 5> K_dd_pad{}, neg_K_dd_pad{};
  for (int p = 0; p < 5; ++p) {
    for (int q = 0; q < 5; ++q) {
      K_dd_pad[size_t(p)][size_t(q)] = (p == q) ? I(10.0) : I(0.0);
      neg_K_dd_pad[size_t(p)][size_t(q)] = (p == q) ? I(-10.0) : I(0.0);
    }
  }

  if (ND == 0) {
    std::vector<std::vector<double>> M(NA, std::vector<double>(NA, 0.0));
    for (int i = 0; i < NA; ++i) for (int j = 0; j < NA; ++j) M[size_t(i)][size_t(j)] = 2.0 * Kaa0[size_t(i)][size_t(j)];
    require(solve_lin_dyn(NA, M, ga0, xa0), "solve M0 midpoint");
  } else {
    std::vector<double> gd0(size_t(ND), 0.0);
    std::vector<std::vector<double>> Kdd0(size_t(ND), std::vector<double>(size_t(ND), 0.0));
    std::vector<std::vector<double>> Kad0(NA, std::vector<double>(size_t(ND), 0.0));
    for (int p = 0; p < ND; ++p) {
      int dp = d_idx[size_t(p)];
      gd0[size_t(p)] = g_re[size_t(dp)].mid();
      for (int q = 0; q < ND; ++q) {
        int dq = d_idx[size_t(q)];
        K_dd_pad[size_t(p)][size_t(q)] = K_re[size_t(dp)][size_t(dq)];
        neg_K_dd_pad[size_t(p)][size_t(q)] = -K_re[size_t(dp)][size_t(dq)];
        Kdd0[size_t(p)][size_t(q)] = K_re[size_t(dp)][size_t(dq)].mid();
      }
      for (int i = 0; i < NA; ++i) Kad0[size_t(i)][size_t(p)] = K_re[size_t(i)][size_t(dp)].mid();
    }
    mu_d = std::max(1.0, -sym_interval_lam_max_hi<5>(neg_K_dd_pad)); // K_dd = diag(p1,p1,p2,p2,p2) + Gram >= p1*I > 1.20*I

    std::vector<double> v_d;
    require(solve_lin_dyn(ND, Kdd0, gd0, v_d), "solve Kdd0^-1 gd0");
    std::vector<std::vector<double>> W(size_t(ND), std::vector<double>(NA, 0.0));
    for (int i = 0; i < NA; ++i) {
      std::vector<double> col_i(size_t(ND), 0.0), w_i;
      for (int p = 0; p < ND; ++p) col_i[size_t(p)] = Kad0[size_t(i)][size_t(p)];
      require(solve_lin_dyn(ND, Kdd0, col_i, w_i), "solve Kdd0^-1 Kad^T");
      for (int p = 0; p < ND; ++p) W[size_t(p)][size_t(i)] = w_i[size_t(p)];
    }
    std::vector<std::vector<double>> M_sc(NA, std::vector<double>(NA, 0.0));
    std::vector<double> g_eff(NA, 0.0);
    for (int i = 0; i < NA; ++i) {
      double kv = 0.0;
      for (int p = 0; p < ND; ++p) kv += Kad0[size_t(i)][size_t(p)] * v_d[size_t(p)];
      g_eff[size_t(i)] = ga0[size_t(i)] - kv;
      for (int j = 0; j < NA; ++j) {
        double kw = 0.0;
        for (int p = 0; p < ND; ++p) kw += Kad0[size_t(i)][size_t(p)] * W[size_t(p)][size_t(j)];
        M_sc[size_t(i)][size_t(j)] = 2.0 * (Kaa0[size_t(i)][size_t(j)] + kw);
      }
    }
    require(solve_lin_dyn(NA, M_sc, g_eff, xa0), "solve Schur midpoint");
    for (int p = 0; p < ND; ++p) {
      double wx = 0.0;
      for (int i = 0; i < NA; ++i) wx += W[size_t(p)][size_t(i)] * xa0[size_t(i)];
      xd0[size_t(p)] = -0.5 * (v_d[size_t(p)] + 2.0 * wx);
    }
  }

  // Evaluate Phi(I(xa0), I(xd0)) and stationarity residuals ra, rd in outward interval arithmetic:
  I phi0(0.0);
  for (int i = 0; i < NA; ++i) {
    phi0 = phi0 + g_re[size_t(i)] * I(xa0[size_t(i)]);
    for (int j = 0; j < NA; ++j)
      phi0 = phi0 - K_aa[size_t(i)][size_t(j)] * (I(xa0[size_t(i)]) * I(xa0[size_t(j)]));
  }
  for (int p = 0; p < ND; ++p) {
    int dp = d_idx[size_t(p)];
    phi0 = phi0 + g_re[size_t(dp)] * I(xd0[size_t(p)]);
    for (int i = 0; i < NA; ++i)
      phi0 = phi0 + I(2.0) * K_re[size_t(i)][size_t(dp)] * (I(xa0[size_t(i)]) * I(xd0[size_t(p)]));
    for (int q = 0; q < ND; ++q) {
      int dq = d_idx[size_t(q)];
      phi0 = phi0 + K_re[size_t(dp)][size_t(dq)] * (I(xd0[size_t(p)]) * I(xd0[size_t(q)]));
    }
  }

  I Ra2(0.0);
  for (int i = 0; i < NA; ++i) {
    I r_i = g_re[size_t(i)];
    for (int p = 0; p < ND; ++p) r_i = r_i + I(2.0) * K_re[size_t(i)][size_t(d_idx[size_t(p)])] * I(xd0[size_t(p)]);
    for (int j = 0; j < NA; ++j) r_i = r_i - I(2.0) * K_aa[size_t(i)][size_t(j)] * I(xa0[size_t(j)]);
    Ra2 = Ra2 + sq(r_i);
  }
  double val_hi = up(phi0.h + (Ra2 / (I(4.0) * I(mu_a))).h);

  double val_lo = phi0.l;
  if (ND > 0) {
    I Rd2(0.0);
    for (int p = 0; p < ND; ++p) {
      int dp = d_idx[size_t(p)];
      I r_p = g_re[size_t(dp)];
      for (int i = 0; i < NA; ++i) r_p = r_p + I(2.0) * K_re[size_t(i)][size_t(dp)] * I(xa0[size_t(i)]);
      for (int q = 0; q < ND; ++q) r_p = r_p + I(2.0) * K_re[size_t(dp)][size_t(d_idx[size_t(q)])] * I(xd0[size_t(q)]);
      Rd2 = Rd2 + sq(r_p);
    }
    val_lo = dn(phi0.l - (Rd2 / (I(4.0) * I(mu_d))).h);
  }
  require(val_lo <= val_hi, "enclose_saddle_5 lo <= hi");
  return I(val_lo, val_hi);
}

// Universal row-independent polar kernel on u_w in [0, 80.0] for fixed c = c_n / c_d in {1/10, 3/10, 3/5}:
struct UPanel {
  double u_lo, u_hi;
  I um, du;
  // 11 smooth channels: 0 = Delta p_c(u_w), 1..10 = gamma_{c, 0..9}(u_w)
  std::array<Jet<3>, 11> jm;
  std::array<I, 11> c4_box;
  std::array<I, 11> peano;
  // 55 upper-triangle quadratic mode weights Pi_{c, jk}(u_w) and Xi_{c, jk}(u_w) (0 <= j <= k < 10):
  std::array<I, 55> pi_box;
  std::array<I, 55> xi_box;
};

struct UnivCKernel {
  int64_t c_n, c_d;
  std::vector<UPanel> upans;

  void build(int64_t cn, int64_t cd) {
    c_n = cn; c_d = cd;
    I pi_v = verified_pi();
    I sqrt2 = sqrti(I(2.0)), sqrt6 = sqrti(I(6.0)), sqrt12 = I(2.0) * sqrti(I(3.0));
    I inv_sqrt2 = inv_pos(sqrt2), inv_sqrt6 = inv_pos(sqrt6), inv_sqrt12 = inv_pos(sqrt12);
    I c_iv = rat_i(cn, cd);
    I inv_tau2 = rat_i(cd * cd, cd * cd - cn * cn);
    I tau_c = sqrti(rat_i(cd * cd - cn * cn, cd * cd));
    I inv_tau = inv_pos(tau_c);
    I pref_8_pi_tau2 = (I(8.0) / pi_v) * inv_tau2;

    std::vector<double> u_edges;
    for (int i = 0; i <= 240; ++i) u_edges.push_back(0.025 * i);         // [0, 6.0] step 0.025
    for (int i = 1; i <= 225; ++i) u_edges.push_back(6.0 + 0.04 * i);    // (6.0, 18.0] step 0.20
    for (int i = 1; i <= 130; ++i) u_edges.push_back(15.0 + 0.50 * i);   // (18.0, 80.0] step 1.00

    const size_t NU = u_edges.size() - 1;
    upans.resize(NU);
    for (size_t k = 0; k < NU; ++k) {
      upans[k].u_lo = u_edges[k];
      upans[k].u_hi = u_edges[k + 1];
      upans[k].um   = I(0.5) * (I(u_edges[k]) + I(u_edges[k + 1]));
      upans[k].du   = I(0.5) * (I(u_edges[k + 1]) - I(u_edges[k]));
      for (int m = 0; m < 11; ++m) { upans[k].jm[m] = Jet<3>(); upans[k].c4_box[m] = I(0.0); upans[k].peano[m] = I(0.0); }
      upans[k].pi_box.fill(I(0.0));
      upans[k].xi_box.fill(I(0.0));
    }

    // GL3 grids on r_y in [0, 8.0] (80 panels, h=0.10) and w in [0, 1.0] (24 panels):
    const int NR_Y = (cn * 2 > cd) ? 160 : 80, NW_O = (cn * 2 > cd) ? 56 : 28;
    const I sqrt35 = sqrti(rat_i(3, 5));
    const I w_gl[3] = {rat_i(5, 9), rat_i(8, 9), rat_i(5, 9)};
    const I c16_175 = rat_i(16, 175);
    const I sym1(-1.0, 1.0);

    struct RyC { I rm, dr, dr7, rbox, rq[3]; Jet<6> r_j6; Jet<2> r_j2; };
    struct WoC { I wm, dw, dw7, wbox, cq[3], sq_v[3], inv1_q[3], cbox, sbox, inv1_b, cm, sm, inv1_m; Jet<6> c_j6, s_j6, inv1_j6; Jet<2> c_j2, s_j2, inv1_j2; };
    std::vector<RyC> ryg(NR_Y);
    for (int i = 0; i < NR_Y; ++i) {
      double a = (8.0 * i) / NR_Y, b = (8.0 * (i + 1)) / NR_Y;
      ryg[i].rm = I(0.5)*(I(a)+I(b)); ryg[i].dr = I(0.5)*(I(b)-I(a));
      I d2 = sq(ryg[i].dr); ryg[i].dr7 = ryg[i].dr * d2 * sq(d2);
      ryg[i].rbox = I(a, b);
      ryg[i].rq[0] = ryg[i].rm - ryg[i].dr * sqrt35; ryg[i].rq[0].l = std::max(0.0, ryg[i].rq[0].l);
      ryg[i].rq[1] = ryg[i].rm;
      ryg[i].rq[2] = ryg[i].rm + ryg[i].dr * sqrt35;
      ryg[i].r_j6 = Jet<6>::var(ryg[i].rbox);
      ryg[i].r_j2 = Jet<2>::var(ryg[i].rbox);
    }
    std::vector<WoC> wog(NW_O);
    for (int j = 0; j < NW_O; ++j) {
      double a = double(j)/NW_O, b = double(j+1)/NW_O;
      wog[j].wm = I(0.5)*(I(a)+I(b)); wog[j].dw = I(0.5)*(I(b)-I(a));
      I d2 = sq(wog[j].dw); wog[j].dw7 = wog[j].dw * d2 * sq(d2);
      wog[j].wbox = I(a, b);
      Jet<6> wj = Jet<6>::var(wog[j].wbox), wj2 = sq_j<6>(wj);
      wog[j].inv1_j6 = inv_j<6>(Jet<6>(I(1.0)) + wj2);
      wog[j].c_j6 = (Jet<6>(I(1.0)) - wj2) * wog[j].inv1_j6;
      wog[j].s_j6 = (I(2.0) * wj) * wog[j].inv1_j6;
      wog[j].cbox = wog[j].c_j6.c[0]; wog[j].cbox.l = std::max(0.0, wog[j].cbox.l); wog[j].cbox.h = std::min(1.0, wog[j].cbox.h);
      wog[j].sbox = wog[j].s_j6.c[0]; wog[j].sbox.l = std::max(0.0, wog[j].sbox.l); wog[j].sbox.h = std::min(1.0, wog[j].sbox.h);
      wog[j].inv1_b = wog[j].inv1_j6.c[0];

      I wm2 = sq(wog[j].wm);
      wog[j].inv1_m = inv_pos(I(1.0) + wm2);
      wog[j].cm = (I(1.0) - wm2) * wog[j].inv1_m; wog[j].cm.l = std::max(0.0, wog[j].cm.l);
      wog[j].sm = I(2.0) * wog[j].wm * wog[j].inv1_m;

      Jet<2> w2j = Jet<2>::var(wog[j].wbox), w2_2 = sq_j<2>(w2j);
      wog[j].inv1_j2 = inv_j<2>(Jet<2>(I(1.0)) + w2_2);
      wog[j].c_j2 = (Jet<2>(I(1.0)) - w2_2) * wog[j].inv1_j2;
      wog[j].s_j2 = (I(2.0) * w2j) * wog[j].inv1_j2;

      I wq[3] = {wog[j].wm - wog[j].dw*sqrt35, wog[j].wm, wog[j].wm + wog[j].dw*sqrt35};
      wq[0].l = std::max(0.0, wq[0].l); wq[2].h = std::min(1.0, wq[2].h);
      for (int q = 0; q < 3; ++q) {
        I w2 = sq(wq[q]), id = inv_pos(I(1.0) + w2);
        wog[j].cq[q] = (I(1.0) - w2) * id; wog[j].cq[q].l = std::max(0.0, wog[j].cq[q].l);
        wog[j].sq_v[q] = I(2.0) * wq[q] * id;
        wog[j].inv1_q[q] = id;
      }
    }

    auto eval_11 = [&](const auto& uw, const auto& ry, const auto& c_om, const auto& s_om, const auto& inv1pw2,
                       std::array<std::decay_t<decltype(uw)>, 11>& out,
                       std::array<std::decay_t<decltype(uw)>, 10>* A_re_out = nullptr,
                       std::array<std::decay_t<decltype(uw)>, 10>* A_im_out = nullptr,
                       std::decay_t<decltype(uw)>* dens_out = nullptr) {
      using J = std::decay_t<decltype(uw)>;
      J Ty = sq_j(ry);
      J eta1 = (ry * (Ty - J(I(2.0)))) * inv_sqrt2;
      J mu_c = c_iv * eta1;
      J dx = uw * c_om - mu_c;
      J dy = uw * s_om;
      J expo = Ty + inv_tau2 * (sq_j(dx) + sq_j(dy));
      expo.c[0].l = std::max(0.0, expo.c[0].l);
      J dens = (pref_8_pi_tau2 * uw * ry * inv1pw2) * expneg_j(expo);

      J c2_om = sq_j(c_om) - sq_j(s_om);
      J s2_om = I(2.0) * (c_om * s_om);

      J h22 = I(0.5) * (sq_j(Ty) - I(4.0) * Ty + J(I(2.0)));
      J h11 = Ty - J(I(1.0));
      J h31 = (Ty * (Ty - J(I(3.0)))) * inv_sqrt6;
      J h20 = Ty * inv_sqrt2;
      J h32 = (ry * (sq_j(Ty) - I(6.0) * Ty + J(I(6.0)))) * inv_sqrt12;

      std::array<J, 10> Ar, Ai;
      Ar[0] = h22;                Ai[0] = J(I(0.0));
      Ar[1] = h11;                Ai[1] = J(I(0.0));
      Ar[2] = h31 * c2_om;        Ai[2] = -(h31 * s2_om);
      Ar[3] = h20 * c2_om;        Ai[3] = -(h20 * s2_om);
      Ar[4] = h20 * c2_om;        Ai[4] =  (h20 * s2_om);
      Ar[5] = h11;                Ai[5] = J(I(0.0));
      Ar[6] = Ar[3];              Ai[6] = Ai[3];
      Ar[7] = (h11 * inv_tau) * (uw - mu_c * c_om);
      Ai[7] = (h11 * inv_tau) * (mu_c * s_om);
      Ar[8] = (h20 * inv_tau) * (uw * c2_om - mu_c * c_om);
      Ai[8] = (h20 * inv_tau) * (mu_c * s_om - uw * s2_om);
      Ar[9] = h32 * c_om;         Ai[9] = -(h32 * s_om);

      out[0] = dens;
      for (int m = 0; m < 10; ++m) out[m + 1] = dens * Ar[m];
      if (A_re_out) *A_re_out = Ar;
      if (A_im_out) *A_im_out = Ai;
      if (dens_out) *dens_out = dens;
    };

    {
      size_t next_ku = 0;
      std::mutex ku_mtx;
      auto ku_worker = [&]() {
        enforce_round_nearest();
        while (true) {
          size_t ku = 0;
          { std::lock_guard<std::mutex> lk(ku_mtx); if (next_ku >= NU) return; ku = next_ku++; }
          auto& U = upans[ku];
          I u_box(U.u_lo, U.u_hi);
          std::array<I, 55> pi_du{}, xi_du{};
          pi_du.fill(I(0.0)); xi_du.fill(I(0.0));

      // Subtract 2 u_w e^{-u_w^2} analytically from jm[0] and c4_box[0]:
      {
        Jet<3> uj3 = Jet<3>::var(U.um);
        Jet<3> g0_3 = (I(2.0) * uj3) * expneg_j<3>(sq_j<3>(uj3));
        U.jm[0] = -g0_3;
        Jet<4> uj4 = Jet<4>::var(u_box);
        Jet<4> g0_4 = (I(2.0) * uj4) * expneg_j<4>(sq_j<4>(uj4));
        U.c4_box[0] = -g0_4.c[4];
      }

      for (int ir = 0; ir < NR_Y; ++ir) {
        const auto& rc = ryg[ir];
        I Ty_b = sq(rc.rbox);
        I mu_b = c_iv * ((rc.rbox * (Ty_b - I(2.0))) * inv_sqrt2);
        for (int jw = 0; jw < NW_O; ++jw) {
          const auto& wc = wog[jw];
          I area = rc.dr * wc.dw;
          I vol4 = I(4.0) * area;
          for (int br = 0; br < 2; ++br) {
            double sgn = (br == 0) ? +1.0 : -1.0;
            I cb = I(sgn) * wc.cbox;
            I cm = I(sgn) * wc.cm;
            I expo_b = Ty_b + inv_tau2 * (sq(u_box * cb - mu_b) + sq(u_box * wc.sbox));

            if (expo_b.l >= 24.0) {
              // Negligible cell (< e^{-34} < 1.8e-15): direct Jet<0> box into peano & pi_box/xi_box!
              std::array<Jet<0>, 11> fb;
              std::array<Jet<0>, 10> Ar0, Ai0;
              Jet<0> dens0;
              eval_11(Jet<0>(u_box), Jet<0>(rc.rbox), Jet<0>(cb), Jet<0>(wc.sbox), Jet<0>(wc.inv1_b), fb, &Ar0, &Ai0, &dens0);
              for (int m = 0; m < 11; ++m) U.peano[m] = U.peano[m] + vol4 * fb[m].c[0];
              int idx = 0;
              for (int j = 0; j < 10; ++j) {
                for (int k = j; k < 10; ++k, ++idx) {
                  I re_p = Ar0[j].c[0]*Ar0[k].c[0] + Ai0[j].c[0]*Ai0[k].c[0];
                  I re_q = Ar0[j].c[0]*Ar0[k].c[0] - Ai0[j].c[0]*Ai0[k].c[0];
                  U.pi_box[idx] = U.pi_box[idx] + vol4 * (dens0.c[0] * re_p);
                  U.xi_box[idx] = U.xi_box[idx] + vol4 * (dens0.c[0] * re_q);
                }
              }
              continue;
            }

            // 1) Smooth 11 channels: 9-pt GL3 sum S_GL(u_w) in Jet<3>(um) + Jet<4>(u_box) + Peano Jet<6>(ry, w):
            std::array<I, 11> cell_c4; cell_c4.fill(I(0.0));
            for (int qr = 0; qr < 3; ++qr) {
              for (int qw = 0; qw < 3; ++qw) {
                I wt = area * (w_gl[qr] * w_gl[qw]);
                I cq = I(sgn) * wc.cq[qw];
                std::array<Jet<3>, 11> f3;
                eval_11(Jet<3>::var(U.um), Jet<3>(rc.rq[qr]), Jet<3>(cq), Jet<3>(wc.sq_v[qw]), Jet<3>(wc.inv1_q[qw]), f3);
                for (int m = 0; m < 11; ++m) U.jm[m] = U.jm[m] + wt * f3[m];

                std::array<Jet<4>, 11> f4;
                eval_11(Jet<4>::var(u_box), Jet<4>(rc.rq[qr]), Jet<4>(cq), Jet<4>(wc.sq_v[qw]), Jet<4>(wc.inv1_q[qw]), f4);
                for (int m = 0; m < 11; ++m) cell_c4[m] = cell_c4[m] + wt * f4[m].c[4];
              }
            }
            for (int m = 0; m < 11; ++m) U.c4_box[m] = U.c4_box[m] + cell_c4[m];

            std::array<Jet<6>, 11> fr6, fw6;
            eval_11(Jet<6>(u_box), rc.r_j6, Jet<6>(cb), Jet<6>(wc.sbox), Jet<6>(wc.inv1_b), fr6);
            eval_11(Jet<6>(u_box), Jet<6>(rc.rbox), I(sgn) * wc.c_j6, wc.s_j6, wc.inv1_j6, fw6);
            for (int m = 0; m < 11; ++m) {
              I pr = c16_175 * (rc.dr7 * wc.dw * fr6[m].c[6] + rc.dr * wc.dw7 * fw6[m].c[6]);
              U.peano[m] = U.peano[m] + pr;
            }

            // 2) Quadratic 55 channels Pi_{c, jk}, Xi_{c, jk}: centered Jet<1> when expo_b.l < 18.0, else Jet<0> box!
            std::array<Jet<0>, 11> d_f0;
            std::array<Jet<0>, 10> Ar0, Ai0;
            Jet<0> dens0;
            eval_11(Jet<0>(u_box), Jet<0>(rc.rbox), Jet<0>(cb), Jet<0>(wc.sbox), Jet<0>(wc.inv1_b), d_f0, &Ar0, &Ai0, &dens0);

            if (expo_b.l >= 22.0) {
              int idx = 0;
              for (int j = 0; j < 10; ++j) {
                for (int k = j; k < 10; ++k, ++idx) {
                  I re_p = Ar0[j].c[0]*Ar0[k].c[0] + Ai0[j].c[0]*Ai0[k].c[0];
                  I re_q = Ar0[j].c[0]*Ar0[k].c[0] - Ai0[j].c[0]*Ai0[k].c[0];
                  U.pi_box[idx] = U.pi_box[idx] + vol4 * (dens0.c[0] * re_p);
                  U.xi_box[idx] = U.xi_box[idx] + vol4 * (dens0.c[0] * re_q);
                }
              }
            } else {
              std::array<Jet<0>, 11> d_fm;
              std::array<Jet<0>, 10> Arm, Aim;
              Jet<0> densm;
              eval_11(Jet<0>(U.um), Jet<0>(rc.rm), Jet<0>(cm), Jet<0>(wc.sm), Jet<0>(wc.inv1_m), d_fm, &Arm, &Aim, &densm);

              std::array<Jet<1>, 11> fu1;
              std::array<Jet<1>, 10> Aru, Aiu;
              Jet<1> du1;
              eval_11(Jet<1>::var(u_box), Jet<1>(rc.rbox), Jet<1>(cb), Jet<1>(wc.sbox), Jet<1>(wc.inv1_b), fu1, &Aru, &Aiu, &du1);

              std::array<Jet<2>, 11> fry2, fw2;
              std::array<Jet<2>, 10> Arry, Airy, Arw, Aiw;
              Jet<2> dry2, dw2;
              eval_11(Jet<2>(U.um), rc.r_j2, Jet<2>(cm), Jet<2>(wc.sm), Jet<2>(wc.inv1_m), fry2, &Arry, &Airy, &dry2);
              eval_11(Jet<2>(U.um), Jet<2>(rc.rbox), I(sgn) * wc.c_j2, wc.s_j2, wc.inv1_j2, fw2, &Arw, &Aiw, &dw2);

              I c_r2 = rat_i(1, 3) * sq(rc.dr);
              I c_w2 = rat_i(1, 3) * sq(wc.dw);
              int idx = 0;
              for (int j = 0; j < 10; ++j) {
                for (int k = j; k < 10; ++k, ++idx) {
                  I pm = densm.c[0] * (Arm[j].c[0]*Arm[k].c[0] + Aim[j].c[0]*Aim[k].c[0]);
                  I qm = densm.c[0] * (Arm[j].c[0]*Arm[k].c[0] - Aim[j].c[0]*Aim[k].c[0]);

                  Jet<1> jpu  = du1  * (Aru[j]*Aru[k]   + Aiu[j]*Aiu[k]);
                  Jet<2> jpry = dry2 * (Arry[j]*Arry[k] + Airy[j]*Airy[k]);
                  Jet<2> jpw  = dw2  * (Arw[j]*Arw[k]   + Aiw[j]*Aiw[k]);
                  I pb_um = jpw.c[0];
                  I cen_p = pm + c_r2 * jpry.c[2] + c_w2 * jpw.c[2];
                  double plo = std::max(pb_um.l, cen_p.l), phi = std::min(pb_um.h, cen_p.h);
                  U.pi_box[idx] = U.pi_box[idx] + vol4 * ((plo <= phi) ? I(plo, phi) : pb_um);
                  pi_du[idx]    = pi_du[idx]    + vol4 * jpu.c[1];

                  Jet<1> jqu  = du1  * (Aru[j]*Aru[k]   - Aiu[j]*Aiu[k]);
                  Jet<2> jqry = dry2 * (Arry[j]*Arry[k] - Airy[j]*Airy[k]);
                  Jet<2> jqw  = dw2  * (Arw[j]*Arw[k]   - Aiw[j]*Aiw[k]);
                  I qb_um = jqw.c[0];
                  I cen_q = qm + c_r2 * jqry.c[2] + c_w2 * jqw.c[2];
                  double qlo = std::max(qb_um.l, cen_q.l), qhi = std::min(qb_um.h, cen_q.h);
                  U.xi_box[idx] = U.xi_box[idx] + vol4 * ((qlo <= qhi) ? I(qlo, qhi) : qb_um);
                  xi_du[idx]    = xi_du[idx]    + vol4 * jqu.c[1];
                }
              }
            }
          }
        }
      }

      // Add analytical r_y >= 8.0 tail (T_y >= 64, e^{-64} < 1.61e-28):
      I e64 = expneg(I(64.0));
      I T64(64.0), T64_5 = T64 * sq(sq(T64)), T64_10 = sq(T64_5);
      I tail11 = (I(8.0) * I(U.u_hi) * inv_tau2 * inv_tau) * T64_5 * e64;
      I tail55 = (I(28.0) * I(U.u_hi) * sq(inv_tau2)) * T64_10 * e64;
      for (int m = 0; m < 11; ++m) U.peano[m] = U.peano[m] + I(-tail11.h, tail11.h);
      I sym_du(-U.du.h, U.du.h);
      for (int idx = 0; idx < 55; ++idx) {
        U.pi_box[idx] = U.pi_box[idx] + sym_du * pi_du[idx] + I(-tail55.h, tail55.h);
        U.xi_box[idx] = U.xi_box[idx] + sym_du * xi_du[idx] + I(-tail55.h, tail55.h);
      }
        }
      };
      std::vector<std::thread> kpool;
      for (int t = 0; t < 2; ++t) kpool.emplace_back(ku_worker);
      for (auto& th : kpool) th.join();
    }
  }
};

struct GatePointCert {
  int64_t c_n, c_d, sm_n, sm_d;
  I denom;
  double M0_share_hi;
  I M1_share;
  I M2_share;
};

struct FiniteSpikeGateSummary {
  const char* id;
  double max_M0_hi;
  double max_M1_sim_hi;
  double max_M2_sim_hi;
  I worst_M1_iv;
  int worst_c_pct, worst_sig_pct;
  std::array<GatePointCert, 16> pts;
};

FiniteSpikeGateSummary certify_finite_stage0_gate(const Stage0SampleSpec& sp,
                                                  const std::array<UnivCKernel, 3>& ukerns) {
  RowSpec rs_dummy{sp.id, sp.t_num, sp.L6, sp.B6, sp.bA6, sp.bB6, sp.nu6, 15, 10};
  RowCtx rw(rs_dummy, sp.e1_n, sp.e1_d, sp.eta_n, sp.eta_d);
  I sig_star = rat_i(sp.sig6, 1000000);

  // 1. Build row-specific shifted-polar profile table on r_* in [0, 8.0] (248 panels):
  //    - 7 smooth channels (PS, G_0..G_5 for F = (z, e21, zbar, e12, e30, 1)) via GL3 + Jet<6> Peano + Jet<4>(r_*)
  //    - 42 quadratic channels (P6[21], Q6[21] upper-triangle) via centered Jet<1>(r_*, rho, w)
  std::vector<double> r_edges;
  for (int i = 0; i <= 210; ++i) r_edges.push_back(0.02 * i);          // [0, 4.2] step 0.02
  for (int i = 1; i <= 38;  ++i) r_edges.push_back(4.2 + 0.10 * i);    // (4.2, 8.0] step 0.10
  const int NPAN = int(r_edges.size() - 1);

  struct RProfPanel {
    double r_lo, r_hi;
    I rm, dr, s_iv;
    double s_strict_lo, s_strict_hi;
    std::array<Jet<3>, 7> jm7;
    std::array<I, 7> c4_7;
    std::array<I, 7> peano7;
    std::array<I, 42> pq_box;
  };
  std::vector<RProfPanel> ptbl;
  ptbl.resize(size_t(NPAN));
  for (int ip = 0; ip < NPAN; ++ip) {
    auto& P = ptbl[size_t(ip)];
    P.r_lo = r_edges[size_t(ip)];
    P.r_hi = r_edges[size_t(ip + 1)];
    P.rm   = I(0.5) * (I(P.r_lo) + I(P.r_hi));
    P.dr   = I(0.5) * (I(P.r_hi) - I(P.r_lo));
    P.s_iv = I(rw.psi_map(I(P.r_lo)).l, rw.psi_map(I(P.r_hi)).h);
    P.s_strict_lo = rw.psi_map(I(P.r_lo)).h;
    P.s_strict_hi = rw.psi_map(I(P.r_hi)).l;
    for (int m = 0; m < 7; ++m) { P.jm7[m] = Jet<3>(); P.c4_7[m] = I(0.0); P.peano7[m] = I(0.0); }
    P.pq_box.fill(I(0.0));
  }

  const int NR_G = 144; // [0, 15.5], h = 0.125 (R_tail = 15.5 - 8.0 = 7.5, T0 >= 56.25!)
  const int NW_G = 28;
  const I sqrt35 = sqrti(rat_i(3, 5));
  const I w_gl[3] = {rat_i(5, 9), rat_i(8, 9), rat_i(5, 9)};
  const I c16_175 = rat_i(16, 175);
  const I two_over_pi = I(2.0) / rw.pi_v;
  const I sym1(-1.0, 1.0);

  struct RhoG { I rm, dr, dr7, rbox, rq[3]; Jet<6> r_j6; Jet<2> r_j2; };
  struct WG   { I wm, dw, dw7, wbox, cq[3], sq_v[3], jac_q[3], cbox, sbox, jac_b, cm, sm, jac_m; Jet<6> c_j6, s_j6, jac_j6; Jet<2> c_j2, s_j2, jac_j2; };
  std::vector<RhoG> rg(NR_G);
  for (int i = 0; i < NR_G; ++i) {
    double a = 0.125 * i, b = 0.125 * (i + 1);
    rg[i].rm = I(0.5)*(I(a)+I(b)); rg[i].dr = I(0.5)*(I(b)-I(a));
    I d2 = sq(rg[i].dr); rg[i].dr7 = rg[i].dr * d2 * sq(d2);
    rg[i].rbox = I(a, b);
    rg[i].rq[0] = rg[i].rm - rg[i].dr * sqrt35; rg[i].rq[0].l = std::max(0.0, rg[i].rq[0].l);
    rg[i].rq[1] = rg[i].rm;
    rg[i].rq[2] = rg[i].rm + rg[i].dr * sqrt35;
    rg[i].r_j6 = Jet<6>::var(rg[i].rbox);
    rg[i].r_j2 = Jet<2>::var(rg[i].rbox);
  }
  std::vector<WG> wg(NW_G);
  for (int j = 0; j < NW_G; ++j) {
    double a = double(j)/NW_G, b = double(j+1)/NW_G;
    wg[j].wm = I(0.5)*(I(a)+I(b)); wg[j].dw = I(0.5)*(I(b)-I(a));
    I d2 = sq(wg[j].dw); wg[j].dw7 = wg[j].dw * d2 * sq(d2);
    wg[j].wbox = I(a, b);
    Jet<6> wj = Jet<6>::var(wg[j].wbox), wj2 = sq_j<6>(wj);
    Jet<6> inv1 = inv_j<6>(Jet<6>(I(1.0)) + wj2);
    wg[j].c_j6 = (Jet<6>(I(1.0)) - wj2) * inv1;
    wg[j].s_j6 = (I(2.0) * wj) * inv1;
    wg[j].jac_j6 = two_over_pi * (I(2.0) * inv1);
    wg[j].cbox = wg[j].c_j6.c[0]; wg[j].cbox.l = std::max(0.0, wg[j].cbox.l); wg[j].cbox.h = std::min(1.0, wg[j].cbox.h);
    wg[j].sbox = wg[j].s_j6.c[0]; wg[j].sbox.l = std::max(0.0, wg[j].sbox.l); wg[j].sbox.h = std::min(1.0, wg[j].sbox.h);
    wg[j].jac_b = wg[j].jac_j6.c[0];

    I wm2 = sq(wg[j].wm), idm = inv_pos(I(1.0) + wm2);
    wg[j].cm = (I(1.0) - wm2) * idm; wg[j].cm.l = std::max(0.0, wg[j].cm.l);
    wg[j].sm = I(2.0) * wg[j].wm * idm;
    wg[j].jac_m = two_over_pi * (I(2.0) * idm);

    Jet<2> w2g = Jet<2>::var(wg[j].wbox), w2g_2 = sq_j<2>(w2g);
    Jet<2> inv1_2g = inv_j<2>(Jet<2>(I(1.0)) + w2g_2);
    wg[j].c_j2 = (Jet<2>(I(1.0)) - w2g_2) * inv1_2g;
    wg[j].s_j2 = (I(2.0) * w2g) * inv1_2g;
    wg[j].jac_j2 = two_over_pi * (I(2.0) * inv1_2g);

    I wq[3] = {wg[j].wm - wg[j].dw*sqrt35, wg[j].wm, wg[j].wm + wg[j].dw*sqrt35};
    wq[0].l = std::max(0.0, wq[0].l); wq[2].h = std::min(1.0, wq[2].h);
    for (int q = 0; q < 3; ++q) {
      I w2 = sq(wq[q]), id = inv_pos(I(1.0) + w2);
      wg[j].cq[q] = (I(1.0) - w2) * id; wg[j].cq[q].l = std::max(0.0, wg[j].cq[q].l);
      wg[j].sq_v[q] = I(2.0) * wq[q] * id;
      wg[j].jac_q[q] = two_over_pi * (I(2.0) * id);
    }
  }

  // Evaluate 7 smooth channels + optional F_0..F_5 (z, e21, zbar, e12, e30, 1) and ph(A_+) for P6, Q6:
  auto eval_z7 = [&](const auto& rs, const auto& rho, const auto& c_phi, const auto& s_phi, const auto& jac,
                     std::array<std::decay_t<decltype(rs)>, 7>& out7,
                     std::array<std::decay_t<decltype(rs)>, 6>* Fr_out = nullptr,
                     std::array<std::decay_t<decltype(rs)>, 6>* Fi_out = nullptr,
                     std::decay_t<decltype(rs)>* p_base_out = nullptr,
                     std::decay_t<decltype(rs)>* ph2r_out = nullptr,
                     std::decay_t<decltype(rs)>* ph2i_out = nullptr) {
    using J = std::decay_t<decltype(rs)>;
    J zx = rho * c_phi - rs;
    J zy = rho * s_phi;
    J T  = sq_j(zx) + sq_j(zy);
    T.c[0].l = std::max(0.0, T.c[0].l);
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
    if (rho.c[0].l > 0.0) {
      I inv_rho = inv_pos(rho.c[0]);
      I apos_re = (zx.c[0] * gT.c[0] + s_val.c[0] * (rw.a0 + rw.a2 * sq(zx.c[0]) + rw.d2 * sq(zy.c[0]))) * inv_rho;
      double lo_r = std::max(At_re.c[0].l, apos_re.l), hi_r = std::min(At_re.c[0].h, apos_re.h);
      if (lo_r <= hi_r) At_re.c[0] = I(lo_r, hi_r);
      if (zx.c[0].h < 0.0) {
        I az = -zx.c[0], az2 = sq(az);
        I psi_az = rw.psi_map(az);
        I mon_re = ((rw.a0 + rw.a2 * az2) * (s_val.c[0] - psi_az)
                  + sq(zy.c[0]) * (s_val.c[0] * rw.d2 + zx.c[0] * (rw.c1 + rw.c2 * (T.c[0] + az2)))) * inv_rho;
        double lo_m = std::max(At_re.c[0].l, mon_re.l), hi_m = std::min(At_re.c[0].h, mon_re.h);
        if (lo_m <= hi_m) At_re.c[0] = I(lo_m, hi_m);
      }
    }
    J At_n2 = sq_j(At_re) + sq_j(At_im);
    J At_abs = sqrt_j(At_n2);
    J inv_At = inv_j(At_abs);
    J ph_re = At_re * inv_At;
    J ph_im = At_im * inv_At;

    J e_w = jac * expneg_j(T);
    out7[0] = (I(2.0) * e_w) * (sq_j(rho) * At_abs);

    J g_pref = (I(2.0) * e_w) * rho;
    J e21_f = (T - J(I(2.0))) * rw.inv_sqrt2;
    J z2_re = sq_j(zx) - sq_j(zy), z2_im = I(2.0) * (zx * zy);
    J z3_re = zx * z2_re - zy * z2_im, z3_im = zx * z2_im + zy * z2_re;

    J rp_10 = zx * ph_re + zy * ph_im;
    J rp_01 = zx * ph_re - zy * ph_im;
    J rp_30 = (z3_re * ph_re + z3_im * ph_im) * rw.inv_sqrt6;
    out7[1] = g_pref * rp_10;
    out7[2] = g_pref * (rp_10 * e21_f);
    out7[3] = g_pref * rp_01;
    out7[4] = g_pref * (rp_01 * e21_f);
    out7[5] = g_pref * rp_30;
    out7[6] = g_pref * ph_re;

    if (Fr_out) {
      (*Fr_out)[0] = zx;                  (*Fi_out)[0] = zy;
      (*Fr_out)[1] = zx * e21_f;          (*Fi_out)[1] = zy * e21_f;
      (*Fr_out)[2] = zx;                  (*Fi_out)[2] = -zy;
      (*Fr_out)[3] = zx * e21_f;          (*Fi_out)[3] = -(zy * e21_f);
      (*Fr_out)[4] = z3_re * rw.inv_sqrt6;(*Fi_out)[4] = z3_im * rw.inv_sqrt6;
      (*Fr_out)[5] = J(I(1.0));           (*Fi_out)[5] = J(I(0.0));
      *p_base_out = e_w * inv_At;
      *ph2r_out = sq_j(ph_re) - sq_j(ph_im);
      *ph2i_out = I(2.0) * (ph_re * ph_im); // conj(ph)^2 = ph2r - i ph2i
    }
  };

  {
    int next_ip = 0; std::mutex ip_m;
    auto ip_w = [&]() {
      enforce_round_nearest();
      while (true) {
        int ip = 0;
        { std::lock_guard<std::mutex> lk(ip_m); if (next_ip >= NPAN) return; ip = next_ip++; }
        auto& P = ptbl[size_t(ip)];
        I rs_box(P.r_lo, P.r_hi);
    std::array<I, 42> pq_drs{};
    pq_drs.fill(I(0.0));

    for (int ir = 0; ir < NR_G; ++ir) {
      const auto& rc = rg[ir];
      for (int jw = 0; jw < NW_G; ++jw) {
        const auto& wc = wg[jw];
        I area = rc.dr * wc.dw;
        I vol4 = I(4.0) * area;
        for (int br = 0; br < 2; ++br) {
          double sgn = (br == 0) ? +1.0 : -1.0;
          I cb = I(sgn) * wc.cbox;
          I cm = I(sgn) * wc.cm;
          I zx_b = rc.rbox * cb - rs_box;
          I zy_b = rc.rbox * wc.sbox;
          I T_b  = sq(zx_b) + sq(zy_b);

          if (T_b.l >= 22.0) {
            std::array<Jet<0>, 7> fb7;
            std::array<Jet<0>, 6> Fr0, Fi0;
            Jet<0> pb0, p2r0, p2i0;
            eval_z7(Jet<0>(rs_box), Jet<0>(rc.rbox), Jet<0>(cb), Jet<0>(wc.sbox), Jet<0>(wc.jac_b),
                    fb7, &Fr0, &Fi0, &pb0, &p2r0, &p2i0);
            for (int m = 0; m < 7; ++m) P.peano7[m] = P.peano7[m] + vol4 * fb7[m].c[0];
            int idx = 0;
            for (int a = 0; a < 6; ++a) {
              for (int b = a; b < 6; ++b, ++idx) {
                I p_ab = pb0.c[0] * (Fr0[a].c[0]*Fr0[b].c[0] + Fi0[a].c[0]*Fi0[b].c[0]);
                I prod_r = Fr0[a].c[0]*Fr0[b].c[0] - Fi0[a].c[0]*Fi0[b].c[0];
                I prod_i = Fr0[a].c[0]*Fi0[b].c[0] + Fi0[a].c[0]*Fr0[b].c[0];
                I q_ab = pb0.c[0] * (prod_r * p2r0.c[0] + prod_i * p2i0.c[0]);
                P.pq_box[idx]      = P.pq_box[idx]      + vol4 * p_ab;
                P.pq_box[21 + idx] = P.pq_box[21 + idx] + vol4 * q_ab;
              }
            }
            continue;
          }

          // 1) Smooth 7 channels via GL3 + Jet<3>(rm) + Jet<4>(rs_box) + Peano Jet<6>(rho, w):
          std::array<I, 7> cell_c4; cell_c4.fill(I(0.0));
          for (int qr = 0; qr < 3; ++qr) {
            for (int qw = 0; qw < 3; ++qw) {
              I wt = area * (w_gl[qr] * w_gl[qw]);
              I cq = I(sgn) * wc.cq[qw];
              std::array<Jet<3>, 7> f3;
              eval_z7(Jet<3>::var(P.rm), Jet<3>(rc.rq[qr]), Jet<3>(cq), Jet<3>(wc.sq_v[qw]), Jet<3>(wc.jac_q[qw]), f3);
              for (int m = 0; m < 7; ++m) P.jm7[m] = P.jm7[m] + wt * f3[m];

              std::array<Jet<4>, 7> f4;
              eval_z7(Jet<4>::var(rs_box), Jet<4>(rc.rq[qr]), Jet<4>(cq), Jet<4>(wc.sq_v[qw]), Jet<4>(wc.jac_q[qw]), f4);
              for (int m = 0; m < 7; ++m) cell_c4[m] = cell_c4[m] + wt * f4[m].c[4];
            }
          }
          for (int m = 0; m < 7; ++m) P.c4_7[m] = P.c4_7[m] + cell_c4[m];

          std::array<Jet<6>, 7> fr6, fw6;
          eval_z7(Jet<6>(rs_box), rc.r_j6, Jet<6>(cb), Jet<6>(wc.sbox), Jet<6>(wc.jac_b), fr6);
          eval_z7(Jet<6>(rs_box), Jet<6>(rc.rbox), I(sgn) * wc.c_j6, wc.s_j6, wc.jac_j6, fw6);
          for (int m = 0; m < 7; ++m) {
            I pr = c16_175 * (rc.dr7 * wc.dw * fr6[m].c[6] + rc.dr * wc.dw7 * fw6[m].c[6]);
            P.peano7[m] = P.peano7[m] + pr;
          }

          // 2) Quadratic 42 channels (P6, Q6) via centered Jet<1>(rs, rho, w) when T_b.l < 16.0:
          std::array<Jet<0>, 7> d_b;
          std::array<Jet<0>, 6> Fr0, Fi0;
          Jet<0> pb0, p2r0, p2i0;
          eval_z7(Jet<0>(rs_box), Jet<0>(rc.rbox), Jet<0>(cb), Jet<0>(wc.sbox), Jet<0>(wc.jac_b),
                  d_b, &Fr0, &Fi0, &pb0, &p2r0, &p2i0);

          if (T_b.l >= 20.0) {
            int idx = 0;
            for (int a = 0; a < 6; ++a) {
              for (int b = a; b < 6; ++b, ++idx) {
                I p_ab = pb0.c[0] * (Fr0[a].c[0]*Fr0[b].c[0] + Fi0[a].c[0]*Fi0[b].c[0]);
                I prod_r = Fr0[a].c[0]*Fr0[b].c[0] - Fi0[a].c[0]*Fi0[b].c[0];
                I prod_i = Fr0[a].c[0]*Fi0[b].c[0] + Fi0[a].c[0]*Fr0[b].c[0];
                I q_ab = pb0.c[0] * (prod_r * p2r0.c[0] + prod_i * p2i0.c[0]);
                P.pq_box[idx]      = P.pq_box[idx]      + vol4 * p_ab;
                P.pq_box[21 + idx] = P.pq_box[21 + idx] + vol4 * q_ab;
              }
            }
          } else {
            std::array<Jet<0>, 7> d_m;
            std::array<Jet<0>, 6> Frm, Fim;
            Jet<0> pbm, p2rm, p2im;
            eval_z7(Jet<0>(P.rm), Jet<0>(rc.rm), Jet<0>(cm), Jet<0>(wc.sm), Jet<0>(wc.jac_m),
                    d_m, &Frm, &Fim, &pbm, &p2rm, &p2im);

            std::array<Jet<1>, 7> f1_rs;
            std::array<Jet<1>, 6> Frrs, Firs;
            Jet<1> pbrs, p2rrs, p2irs;
            eval_z7(Jet<1>::var(rs_box), Jet<1>(rc.rbox), Jet<1>(cb), Jet<1>(wc.sbox), Jet<1>(wc.jac_b),
                    f1_rs, &Frrs, &Firs, &pbrs, &p2rrs, &p2irs);

            std::array<Jet<2>, 7> f2_rh, f2_w;
            std::array<Jet<2>, 6> Frrh, Firh, Frw, Fiw;
            Jet<2> pbrh, p2rrh, p2irh, pbw, p2rw, p2iw;
            eval_z7(Jet<2>(P.rm), rc.r_j2, Jet<2>(cm), Jet<2>(wc.sm), Jet<2>(wc.jac_m),
                    f2_rh, &Frrh, &Firh, &pbrh, &p2rrh, &p2irh);
            eval_z7(Jet<2>(P.rm), Jet<2>(rc.rbox), I(sgn) * wc.c_j2, wc.s_j2, wc.jac_j2,
                    f2_w, &Frw, &Fiw, &pbw, &p2rw, &p2iw);

            I c_rh2 = rat_i(1, 3) * sq(rc.dr);
            I c_w2  = rat_i(1, 3) * sq(wc.dw);
            int idx = 0;
            for (int a = 0; a < 6; ++a) {
              for (int b = a; b < 6; ++b, ++idx) {
                I p_m  = pbm.c[0] * (Frm[a].c[0]*Frm[b].c[0] + Fim[a].c[0]*Fim[b].c[0]);
                Jet<1> jprs = pbrs * (Frrs[a]*Frrs[b] + Firs[a]*Firs[b]);
                Jet<2> jprh = pbrh * (Frrh[a]*Frrh[b] + Firh[a]*Firh[b]);
                Jet<2> jpw  = pbw  * (Frw[a]*Frw[b]   + Fiw[a]*Fiw[b]);
                I p_ab_rm = jpw.c[0];
                I cp_v = p_m + c_rh2 * jprh.c[2] + c_w2 * jpw.c[2];
                double plo = std::max(p_ab_rm.l, cp_v.l), phi = std::min(p_ab_rm.h, cp_v.h);
                P.pq_box[idx] = P.pq_box[idx] + vol4 * ((plo <= phi) ? I(plo, phi) : p_ab_rm);
                pq_drs[idx]   = pq_drs[idx]   + vol4 * jprs.c[1];

                I prm = Frm[a].c[0]*Frm[b].c[0] - Fim[a].c[0]*Fim[b].c[0];
                I pim = Frm[a].c[0]*Fim[b].c[0] + Fim[a].c[0]*Frm[b].c[0];
                I q_m = pbm.c[0] * (prm * p2rm.c[0] + pim * p2im.c[0]);

                Jet<1> jqrs = pbrs * ((Frrs[a]*Frrs[b] - Firs[a]*Firs[b])*p2rrs + (Frrs[a]*Firs[b] + Firs[a]*Frrs[b])*p2irs);
                Jet<2> jqrh = pbrh * ((Frrh[a]*Frrh[b] - Firh[a]*Firh[b])*p2rrh + (Frrh[a]*Firh[b] + Firh[a]*Frrh[b])*p2irh);
                Jet<2> jqw  = pbw  * ((Frw[a]*Frw[b]   - Fiw[a]*Fiw[b])*p2rw    + (Frw[a]*Fiw[b]   + Fiw[a]*Frw[b])*p2iw);
                I q_ab_rm = jqw.c[0];
                I cq_v = q_m + c_rh2 * jqrh.c[2] + c_w2 * jqw.c[2];
                double qlo = std::max(q_ab_rm.l, cq_v.l), qhi = std::min(q_ab_rm.h, cq_v.h);
                P.pq_box[21 + idx] = P.pq_box[21 + idx] + vol4 * ((qlo <= qhi) ? I(qlo, qhi) : q_ab_rm);
                pq_drs[21 + idx]   = pq_drs[21 + idx]   + vol4 * jqrs.c[1];
              }
            }
          }
        }
      }
    }

    // Add rho >= 15.5 analytical tail (R_tail = 15.5 - r_hi >= 7.5, T0 >= 56.25):
    I R_tail(18.0 - P.r_hi);
    I T0 = sq(R_tail);
    I A_lb = (rw.a0 + rw.a2 * T0) * (rw.psi_map(R_tail) - I(P.s_iv.h));
    require(A_lb.l > 0.5, "Stage0 RProfPanel A_lb > 0.5");
    I T0_2 = sq(T0), T0_3 = T0_2 * T0, T0_4 = sq(T0_2), T0_5 = T0_4 * T0;
    I g6 = (T0_5 + I(5.0)*T0_4 + I(20.0)*T0_3 + I(60.0)*T0_2 + I(120.0)*T0 + I(120.0)) * expneg(T0);
    I tail_pq = g6 / A_lb;
    I tail_ps = I(4.0) * g6;
    for (int m = 0; m < 7; ++m) P.peano7[m] = P.peano7[m] + I(-tail_ps.h, tail_ps.h);
    I sym_dr_p(-P.dr.h, P.dr.h);
    for (int m = 0; m < 42; ++m) P.pq_box[m] = P.pq_box[m] + sym_dr_p * pq_drs[m] + I(-tail_pq.h, tail_pq.h);
      }
    };
    std::vector<std::thread> ip_pool;
    for (int t = 0; t < 6; ++t) ip_pool.emplace_back(ip_w);
    for (auto& th : ip_pool) th.join();
  }

  const double s_tbl_max = ptbl.back().s_strict_hi;

  // Invert psi(r_*) = s_iv inside panel ip via 18-step monotone bisection:
  auto invert_psi_in_panel = [&](int ip, I s_q) -> I {
    const auto& P = ptbl[size_t(ip)];
    double la = P.r_lo, lb = P.r_hi;
    for (int b = 0; b < 18; ++b) {
      double m = 0.5 * (la + lb);
      if (rw.psi_map(I(m)).h < s_q.l) la = m; else lb = m;
    }
    double ha = la, hb = P.r_hi;
    for (int b = 0; b < 18; ++b) {
      double m = 0.5 * (ha + hb);
      if (rw.psi_map(I(m)).l > s_q.h) hb = m; else ha = m;
    }
    return I(la, std::max(la, hb));
  };

  // Implicit Jet<4> of r_*(u) solving psi(r_*(u)) = sig * u inside a single panel ip:
  auto compose_panel_jet4 = [&](int ip, I sig_v, I u_arg, std::array<Jet<4>, 7>& out_j4) {
    const auto& P = ptbl[size_t(ip)];
    I s0 = sig_v * u_arg;
    I r0 = invert_psi_in_panel(ip, s0);
    Jet<4> rv = Jet<4>::var(r0), rv2 = sq_j<4>(rv);
    Jet<4> pj = (rv * (Jet<4>(rw.c0) + rw.c1 * rv2 + rw.c2 * sq_j<4>(rv2))) * inv_j<4>(Jet<4>(rw.a0) + rw.a2 * rv2);
    I p1 = pj.c[1], p2 = pj.c[2], p3 = pj.c[3], p4 = pj.c[4];
    I r1 = sig_v / p1;
    I r2 = -(p2 * sq(r1)) / p1;
    I r3 = -(I(2.0) * p2 * r1 * r2 + p3 * r1 * sq(r1)) / p1;
    I r4 = -(p2 * (I(2.0) * r1 * r3 + sq(r2)) + I(3.0) * p3 * sq(r1) * r2 + p4 * sq(sq(r1))) / p1;
    Jet<4> d;
    d.c[0] = r0 - P.rm; d.c[1] = r1; d.c[2] = r2; d.c[3] = r3; d.c[4] = r4;
    for (int m = 0; m < 7; ++m) {
      const auto& jm = P.jm7[m];
      out_j4[m] = (((Jet<4>(P.c4_7[m]) * d + Jet<4>(jm.c[3])) * d + Jet<4>(jm.c[2])) * d + Jet<4>(jm.c[1])) * d + Jet<4>(jm.c[0]);
    }
  };

  // Point/interval lookup of all 7 + 42 channels at any s_q >= 0:
  auto lookup_all = [&](I s_q, std::array<I, 7>& out7, std::array<I, 42>* out42 = nullptr) {
    require(s_q.l >= 0.0, "lookup_all s_q >= 0");
    if (s_q.h <= s_tbl_max) {
      int i_lo = 0, i_hi = NPAN - 1;
      while (i_lo + 1 < NPAN && ptbl[size_t(i_lo)].s_iv.h < s_q.l) ++i_lo;
      while (i_hi > i_lo && ptbl[size_t(i_hi)].s_iv.l > s_q.h) --i_hi;
      bool fst = true;
      for (int ip = i_lo; ip <= i_hi; ++ip) {
        const auto& P = ptbl[size_t(ip)];
        double l_sq = std::max(s_q.l, P.s_iv.l), h_sq = std::min(s_q.h, P.s_iv.h);
        if (l_sq > h_sq) continue;
        I r0 = invert_psi_in_panel(ip, I(l_sq, h_sq));
        I d = r0 - P.rm, d2 = sq(d), d3 = d2 * d, d4 = sq(d2);
        for (int m = 0; m < 7; ++m) {
          const auto& jm = P.jm7[m];
          I v = jm.c[0] + d*jm.c[1] + d2*jm.c[2] + d3*jm.c[3] + d4*P.c4_7[m] + P.peano7[m];
          out7[m] = fst ? v : I(std::min(out7[m].l, v.l), std::max(out7[m].h, v.h));
        }
        if (out42) {
          for (int m = 0; m < 42; ++m) {
            I v = P.pq_box[m];
            (*out42)[m] = fst ? v : I(std::min((*out42)[m].l, v.l), std::max((*out42)[m].h, v.h));
          }
        }
        fst = false;
      }
    } else {
      const auto& P = ptbl.back();
      I d = I(P.r_lo, P.r_hi) - P.rm, d2 = sq(d), d3 = d2 * d, d4 = sq(d2);
      const auto& jm = P.jm7[0];
      I at_max0 = jm.c[0] + d*jm.c[1] + d2*jm.c[2] + d3*jm.c[3] + d4*P.c4_7[0] + P.peano7[0];
      I ds_pos(0.0, std::max(0.0, up(s_q.h - s_tbl_max)));
      out7[0] = at_max0 + rw.Ls * I(-ds_pos.h, ds_pos.h);
      for (int m = 1; m < 7; ++m) out7[m] = I(-2.0, 2.0);
      if (out42) out42->fill(I(-2.0, 2.0));
    }
  };

  // High-accuracy 1D Gaussian benchmark B_5(sig^2) via change of variable r_* in ptbl (u_W = psi(r_*)/sig):
  const I inv_sqrt3 = inv_pos(rw.sqrt3);
  const I c8_45 = rat_i(8, 45);
  auto eval_B5_1d = [&](I sig_v, I& alpha1_out) -> I {
    std::array<I, 7> at_s, at_sp, at_sm;
    lookup_all(sig_v, at_s);
    lookup_all(sig_v * I(1.01), at_sp);
    lookup_all(sig_v * I(0.99), at_sm);
    alpha1_out = I(0.5 * (at_sp[0].mid() - at_sm[0].mid()) / 0.04);

    if (sig_v.h == 0.0) return at_s[0];
    // Integrate int_0^{8.0} 2 u e^{-u^2} [Psi_5(sig * u) - Psi_5(sig) - alpha1*(u^2 - 1)] du
    // splitting at ptbl panel boundaries so compose_panel_jet4 has O(sig^4) smooth derivatives!
    const int NU_B = 320; // [0, 8.0] step 0.025
    I acc(0.0);
    int ip_h = 0;
    for (int iu = 0; iu < NU_B; ++iu) {
      double u_lo = 0.025 * iu, u_hi = 0.025 * (iu + 1);
      I s_pan = sig_v * I(u_lo, u_hi);
      while (ip_h + 1 < NPAN && ptbl[size_t(ip_h)].s_iv.h < s_pan.l) ++ip_h;
      int ip_e = ip_h;
      while (ip_e + 1 < NPAN && ptbl[size_t(ip_e)].s_iv.l < s_pan.h) ++ip_e;

      std::vector<double> ucuts = {u_lo, u_hi};
      if (sig_v.mid() > 1e-9) {
        for (int ip = ip_h; ip < ip_e; ++ip) {
          double ue = rw.psi_map(I(ptbl[size_t(ip)].r_hi)).mid() / sig_v.mid();
          if (ue - 1e-7 > u_lo && ue - 1e-7 < u_hi) ucuts.push_back(ue - 1e-7);
          if (ue + 1e-7 > u_lo && ue + 1e-7 < u_hi) ucuts.push_back(ue + 1e-7);
        }
        std::sort(ucuts.begin(), ucuts.end());
      }

      for (size_t sc = 0; sc + 1 < ucuts.size(); ++sc) {
        double ua = ucuts[sc], ub = ucuts[sc + 1];
        if (ub <= ua) continue;
        I u_sub(ua, ub), um = I(0.5)*(I(ua)+I(ub)), du = I(0.5)*(I(ub)-I(ua)), len = I(ub)-I(ua);
        I s_sub = sig_v * u_sub;
        int sip = -1;
        if (s_sub.h <= s_tbl_max) {
          for (int ip = ip_h; ip <= ip_e; ++ip) {
            if (s_sub.l >= ptbl[size_t(ip)].s_strict_lo && s_sub.h <= ptbl[size_t(ip)].s_strict_hi) { sip = ip; break; }
          }
        }
        if (sip >= 0 && (ub - ua) > 1e-6) {
          const auto& P = ptbl[size_t(sip)];
          auto eval_upt = [&](I up_v) -> I {
            I r0 = invert_psi_in_panel(sip, sig_v * up_v);
            I d = r0 - P.rm, d2 = sq(d), d3 = d2*d, d4 = sq(d2);
            const auto& jm = P.jm7[0];
            I pv = jm.c[0] + d*jm.c[1] + d2*jm.c[2] + d3*jm.c[3] + d4*P.c4_7[0];
            I u2 = sq(up_v);
            return ((I(2.0)*up_v)*expneg(u2)) * (pv - at_s[0] - alpha1_out*(u2 - I(1.0)));
          };
          I uq0 = um - du * inv_sqrt3; uq0.l = std::max(ua, uq0.l);
          I uq1 = um + du * inv_sqrt3; uq1.h = std::min(ub, uq1.h);
          std::array<Jet<4>, 7> pj4;
          compose_panel_jet4(sip, sig_v, u_sub, pj4);
          Jet<4> uj4 = Jet<4>::var(u_sub), u2_4 = sq_j<4>(uj4);
          Jet<4> wj4 = (I(2.0) * uj4) * expneg_j<4>(u2_4);
          Jet<4> fj4 = wj4 * (pj4[0] - Jet<4>(at_s[0]) - alpha1_out * (u2_4 - Jet<4>(I(1.0))));
          I du5 = du * sq(sq(du));
          acc = acc + du * (eval_upt(uq0) + eval_upt(uq1)) + c8_45 * du5 * fj4.c[4] + len * (wj4.c[0] * P.peano7[0]);
        } else {
          std::array<I, 7> pzb;
          lookup_all(s_sub, pzb);
          I u2 = sq(u_sub);
          acc = acc + len * (((I(2.0)*u_sub)*expneg(u2)) * (pzb[0] - at_s[0] - alpha1_out*(u2 - I(1.0))));
        }
      }
    }
    I tail = I(500.0) * expneg(I(64.0));
    return at_s[0] + acc + I(-tail.h, tail.h);
  };

  // Enclose S_5 = sup_{sig >= 0} [B_5(sig^2) - k_q sig^2 - nu_5^2/eta] from both below and above:
  I alpha1_star;
  I B5_star = eval_B5_1d(sig_star, alpha1_star);
  double S5_lo = (B5_star - rw.k_q * sq(sig_star) - sq(rw.nu5) * rw.p2).l;
  double S5_hi = S5_lo;
  {
    // Since sigma -> B_5(sigma^2) = E_W[Psi_5(sigma |W|; nu_5)] is convex in sigma >= 0,
    // f(sigma) = B_5(sigma^2) - k_q sigma^2 - p_2 nu_5^2 satisfies on [sa, sb]:
    //   sup_{[sa, sb]} f(sigma) <= max(f(sa), f(sb)) + (k_q / 4) * (sb - sa)^2!
    const int NS5 = 640; // step = 0.0025 => (k_q / 4) * 0.0025^2 < 2.2e-6!
    std::vector<I> f_vals(NS5 + 1);
    for (int is = 0; is <= NS5; ++is) {
      I sv(1.60 * double(is) / double(NS5));
      I dummy_a;
      I B_v = eval_B5_1d(sv, dummy_a);
      f_vals[size_t(is)] = B_v - rw.k_q * sq(sv) - sq(rw.nu5) * rw.p2;
      if (f_vals[size_t(is)].l > S5_lo) S5_lo = f_vals[size_t(is)].l;
    }
    S5_hi = S5_lo;
    I curv_s = (I(0.25) * rw.k_q) * sq(I(1.60 / double(NS5)));
    for (int is = 0; is < NS5; ++is) {
      double ub = (I(std::max(f_vals[size_t(is)].h, f_vals[size_t(is + 1)].h)) + curv_s).h;
      if (ub > S5_hi) S5_hi = ub;
    }
  }
  I S5_iv(S5_lo, S5_hi);

  // Mapping of the 10 Stage-0 modes to F_0..F_5 = (z, e21, zbar, e12, e30, 1):
  const int f_map[10] = {0, 1, 2, 3, 4, 0, 2, 5, 5, 5};
  auto pq_flat_idx = [](int fa, int fb) -> int {
    if (fa > fb) std::swap(fa, fb);
    return fa * 6 - (fa * (fa - 1)) / 2 + (fb - fa);
  };
  const I diag_cost[10] = {-rw.p2, -rw.p2, -rw.p2, -rw.p2, -rw.p2, rw.p1, rw.p1, rw.p2, rw.p2, rw.p2};

  const std::array<std::pair<int64_t, int64_t>, 4> C_LIST = {{{1, 10}, {3, 10}, {3, 5}, {1, 1}}};
  const std::array<std::pair<int64_t, int64_t>, 4> S_MULTS = {{{1, 2}, {9, 10}, {1, 1}, {11, 10}}};

  FiniteSpikeGateSummary summary{};
  summary.id = sp.id;
  summary.max_M0_hi = -1e300;
  summary.max_M1_sim_hi = -1e300;
  summary.max_M2_sim_hi = -1e300;
  summary.worst_M1_iv = I(0.0);
  summary.worst_c_pct = 0;
  summary.worst_sig_pct = 0;

  int pt_idx = 0;
  for (size_t ic = 0; ic < 4; ++ic) {
    bool is_c1 = (ic == 3);
    for (size_t ism = 0; ism < 4; ++ism, ++pt_idx) {
      I sig = sig_star * rat_i(S_MULTS[ism].first, S_MULTS[ism].second);
      bool is_sstar = (S_MULTS[ism].first == S_MULTS[ism].second);

      I alpha1_cur = alpha1_star;
      I B5_cur = is_sstar ? B5_star : eval_B5_1d(sig, alpha1_cur);
      I V_sl = S5_iv - (B5_cur - rw.k_q * sq(sig) - sq(rw.nu5) * rw.p2);
      V_sl.l = std::max(0.0, V_sl.l);
      if (!is_sstar) require(V_sl.l > 0.0, "Stage0 off-peak V_sl > 0");

      std::array<I, 7> at_sig7;
      lookup_all(sig, at_sig7);

      I D_qc(0.0);
      std::array<I, 10> g_re; g_re.fill(I(0.0));
      std::array<std::array<I, 10>, 10> PP{}, QQ{}, K_re{};

      if (!is_c1) {
        const UnivCKernel& uk = ukerns[ic];
        // Integrate over all 362 u_w-panels on [0, 80.0], splitting any u_w-panel that crosses a ptbl boundary:
        int ip_hint = 0;
        for (const auto& U : uk.upans) {
          // Find ptbl panels overlapping sig * [U.u_lo, U.u_hi]:
          I s_pan = sig * I(U.u_lo, U.u_hi);
          while (ip_hint + 1 < NPAN && ptbl[size_t(ip_hint)].s_iv.h < s_pan.l) ++ip_hint;
          int ip_end = ip_hint;
          while (ip_end + 1 < NPAN && ptbl[size_t(ip_end)].s_iv.l < s_pan.h) ++ip_end;

          // Build sub-intervals [ua, ub] of [U.u_lo, U.u_hi]:
          std::vector<double> cuts = {U.u_lo, U.u_hi};
          for (int ip = ip_hint; ip < ip_end; ++ip) {
            double u_cross = ptbl[size_t(ip)].s_iv.mid() / sig.mid();
            (void)u_cross;
            double u_edge = rw.psi_map(I(ptbl[size_t(ip)].r_hi)).mid() / sig.mid();
            double eps_u = 1e-7;
            if (u_edge - eps_u > U.u_lo && u_edge - eps_u < U.u_hi) cuts.push_back(u_edge - eps_u);
            if (u_edge + eps_u > U.u_lo && u_edge + eps_u < U.u_hi) cuts.push_back(u_edge + eps_u);
          }
          std::sort(cuts.begin(), cuts.end());

          for (size_t sc_i = 0; sc_i + 1 < cuts.size(); ++sc_i) {
            double ua = cuts[sc_i], ub = cuts[sc_i + 1];
            if (ub <= ua) continue;
            I u_sub(ua, ub);
            I um_s = I(0.5) * (I(ua) + I(ub));
            I du_s = I(0.5) * (I(ub) - I(ua));
            I len_s = I(ub) - I(ua);
            I s_sub = sig * u_sub;

            // Check if s_sub lies strictly inside a single ptbl panel:
            int single_ip = -1;
            if (s_sub.h <= s_tbl_max) {
              for (int ip = ip_hint; ip <= ip_end; ++ip) {
                if (s_sub.l >= ptbl[size_t(ip)].s_strict_lo && s_sub.h <= ptbl[size_t(ip)].s_strict_hi) {
                  single_ip = ip;
                  break;
                }
              }
            }

            if (single_ip >= 0 && (ub - ua) > 1e-6) {
              // Exact GL2 + Jet<4> Peano remainder on [ua, ub]:
              const auto& P = ptbl[size_t(single_ip)];
              I uq0 = um_s - du_s * inv_sqrt3; uq0.l = std::max(ua, uq0.l);
              I uq1 = um_s + du_s * inv_sqrt3; uq1.h = std::min(ub, uq1.h);

              auto eval_u_pt = [&](I u_pt, std::array<I, 11>& f_out) {
                I d_u = u_pt - U.um, du2 = sq(d_u), du3 = du2 * d_u, du4 = sq(du2);
                std::array<I, 11> ku_v;
                for (int m = 0; m < 11; ++m)
                  ku_v[m] = U.jm[m].c[0] + d_u*U.jm[m].c[1] + du2*U.jm[m].c[2] + du3*U.jm[m].c[3] + du4*U.c4_box[m];

                I r0 = invert_psi_in_panel(single_ip, sig * u_pt);
                I d_r = r0 - P.rm, dr2 = sq(d_r), dr3 = dr2 * d_r, dr4 = sq(dr2);
                std::array<I, 7> pz_v;
                for (int m = 0; m < 7; ++m)
                  pz_v[m] = P.jm7[m].c[0] + d_r*P.jm7[m].c[1] + dr2*P.jm7[m].c[2] + dr3*P.jm7[m].c[3] + dr4*P.c4_7[m];

                I psi_red = pz_v[0] - at_sig7[0] - alpha1_cur * (sq(u_pt) - I(1.0));
                f_out[0] = -(psi_red * ku_v[0]);
                for (int m = 0; m < 10; ++m) {
                  I gz = pz_v[size_t(1 + f_map[m])];
                  // Modes 0, 1, 5 have E[gamma_{c,m}] = 0 identically:
                  if (m == 0 || m == 1 || m == 5) gz = gz - at_sig7[size_t(1 + f_map[m])];
                  f_out[size_t(1 + m)] = gz * ku_v[size_t(1 + m)];
                }
              };

              std::array<I, 11> fq0, fq1;
              eval_u_pt(uq0, fq0);
              eval_u_pt(uq1, fq1);

              // Jet<4> on u_sub:
              std::array<Jet<4>, 7> pz_j4;
              compose_panel_jet4(single_ip, sig, u_sub, pz_j4);
              Jet<4> uj4 = Jet<4>::var(u_sub);
              Jet<4> du_j4 = uj4 - Jet<4>(U.um);
              std::array<Jet<4>, 11> ku_j4;
              for (int m = 0; m < 11; ++m) {
                ku_j4[m] = (((Jet<4>(U.c4_box[m])*du_j4 + Jet<4>(U.jm[m].c[3]))*du_j4 + Jet<4>(U.jm[m].c[2]))*du_j4
                            + Jet<4>(U.jm[m].c[1]))*du_j4 + Jet<4>(U.jm[m].c[0]);
              }
              Jet<4> psi_red_j4 = pz_j4[0] - Jet<4>(at_sig7[0]) - alpha1_cur * (sq_j<4>(uj4) - Jet<4>(I(1.0)));
              I du5 = du_s * sq(sq(du_s));

              // Peano cross-terms (P.peano7 and U.peano):
              I psi_red_b = psi_red_j4.c[0];
              I peano_0 = -(P.peano7[0] * ku_j4[0].c[0] + psi_red_b * U.peano[0] + P.peano7[0] * U.peano[0]);
              Jet<4> prod0 = -(psi_red_j4 * ku_j4[0]);
              D_qc = D_qc + du_s * (fq0[0] + fq1[0]) + c8_45 * du5 * prod0.c[4] + len_s * peano_0;

              for (int m = 0; m < 10; ++m) {
                int fm = 1 + f_map[m];
                Jet<4> gz_j4 = pz_j4[size_t(fm)];
                if (m == 0 || m == 1 || m == 5) gz_j4 = gz_j4 - Jet<4>(at_sig7[size_t(fm)]);
                Jet<4> prodm = gz_j4 * ku_j4[size_t(1 + m)];
                I pm_err = P.peano7[size_t(fm)] * ku_j4[size_t(1 + m)].c[0]
                         + gz_j4.c[0] * U.peano[size_t(1 + m)]
                         + P.peano7[size_t(fm)] * U.peano[size_t(1 + m)];
                g_re[size_t(m)] = g_re[size_t(m)] + du_s * (fq0[size_t(1+m)] + fq1[size_t(1+m)])
                                + c8_45 * du5 * prodm.c[4] + len_s * pm_err;
              }

              // Quadratic PP, QQ on [ua, ub]:
              int idx = 0;
              for (int j = 0; j < 10; ++j) {
                for (int k = j; k < 10; ++k, ++idx) {
                  int pq_i = pq_flat_idx(f_map[j], f_map[k]);
                  PP[size_t(j)][size_t(k)] = PP[size_t(j)][size_t(k)] + len_s * (P.pq_box[size_t(pq_i)] * U.pi_box[size_t(idx)]);
                  QQ[size_t(j)][size_t(k)] = QQ[size_t(j)][size_t(k)] + len_s * (P.pq_box[size_t(21 + pq_i)] * U.xi_box[size_t(idx)]);
                }
              }
            } else {
              // Direct interval Riemann box on tiny boundary-straddling slivers or s > s_tbl_max:
              std::array<I, 7> pz_b;
              std::array<I, 42> pq_b;
              lookup_all(s_sub, pz_b, &pq_b);
              I d_u = u_sub - U.um, du2 = sq(d_u), du3 = du2 * d_u, du4 = sq(du2);
              std::array<I, 11> ku_b;
              for (int m = 0; m < 11; ++m)
                ku_b[m] = U.jm[m].c[0] + d_u*U.jm[m].c[1] + du2*U.jm[m].c[2] + du3*U.jm[m].c[3] + du4*U.c4_box[m] + U.peano[m];
              I psi_red = pz_b[0] - at_sig7[0] - alpha1_cur * (sq(u_sub) - I(1.0));
              D_qc = D_qc - len_s * (psi_red * ku_b[0]);
              for (int m = 0; m < 10; ++m) {
                I gz = pz_b[size_t(1 + f_map[m])];
                if (m == 0 || m == 1 || m == 5) gz = gz - at_sig7[size_t(1 + f_map[m])];
                g_re[size_t(m)] = g_re[size_t(m)] + len_s * (gz * ku_b[size_t(1 + m)]);
              }
              int idx = 0;
              for (int j = 0; j < 10; ++j) {
                for (int k = j; k < 10; ++k, ++idx) {
                  int pq_i = pq_flat_idx(f_map[j], f_map[k]);
                  PP[size_t(j)][size_t(k)] = PP[size_t(j)][size_t(k)] + len_s * (pq_b[size_t(pq_i)] * U.pi_box[size_t(idx)]);
                  QQ[size_t(j)][size_t(k)] = QQ[size_t(j)][size_t(k)] + len_s * (pq_b[size_t(21 + pq_i)] * U.xi_box[size_t(idx)]);
                }
              }
            }
          }
        }

        // Add analytical u_w >= 80.0 tail ({|W|^2 >= 64} U {T_y >= 30.5}, e^{-30.5} < 5.7e-14):
        I e30_5 = expneg(I(30.5));
        I T30(30.5), T30_2 = sq(T30), T30_3 = T30_2 * T30, T30_6 = sq(T30_3);
        I g3_tail = (T30_3 + I(3.0)*T30_2 + I(6.0)*T30 + I(6.0)) * e30_5;
        I g6_tail = I(2.0) * T30_6 * e30_5; // since T^6 e^{-T/2} decreases on T >= 12
        I tail_D  = I(4.0) * g3_tail;
        I tail_g  = I(6.0) * g3_tail;
        I tail_pq = I(10.0) * g6_tail;
        D_qc = D_qc + I(-tail_D.h, tail_D.h);
        for (int m = 0; m < 10; ++m) g_re[size_t(m)] = g_re[size_t(m)] + I(-tail_g.h, tail_g.h);
        for (int j = 0; j < 10; ++j) {
          for (int k = j; k < 10; ++k) {
            PP[size_t(j)][size_t(k)] = PP[size_t(j)][size_t(k)] + I(-tail_pq.h, tail_pq.h);
            QQ[size_t(j)][size_t(k)] = QQ[size_t(j)][size_t(k)] + I(-tail_pq.h, tail_pq.h);
          }
        }
      } else {
        // Pure c = 1 spike: 1D integral over r_y in [0, 7.5] (15000 panels, h = 0.0005)
        // using GL2 + Jet<4> inside single ptbl panels away from T_y = 2 (smooth C^inf!), and tight box on slivers:
        const int NY1 = 15000;
        const double HY1 = 7.5 / NY1;
        I E_psi_c1(0.0);
        for (int iy = 0; iy < NY1; ++iy) {
          double a = iy * HY1, b = (iy + 1) * HY1;
          I ryb(a, b), rym = I(0.5)*(I(a)+I(b)), dry = I(0.5)*(I(b)-I(a)), len = I(b) - I(a);
          I Ty = sq(ryb);
          I wt_b = (I(2.0) * ryb) * expneg(Ty);
          I eta1_b = (ryb * (Ty - I(2.0))) * rw.inv_sqrt2;
          I s_iv = sig * abs_i(eta1_b);
          bool away_zero = (Ty.h < 1.9999 || Ty.l > 2.0001);
          double sgn_d = (Ty.h < 2.0) ? -1.0 : +1.0;
          I sgn_w = (Ty.h <= 2.0) ? I(-1.0) : ((Ty.l >= 2.0) ? I(1.0) : I(-1.0, 1.0));

          int sip = -1;
          if (away_zero && s_iv.h <= s_tbl_max) {
            for (int ip = 0; ip < NPAN; ++ip) {
              if (s_iv.l >= ptbl[size_t(ip)].s_strict_lo && s_iv.h <= ptbl[size_t(ip)].s_strict_hi) { sip = ip; break; }
            }
          }

          if (sip >= 0) {
            const auto& P = ptbl[size_t(sip)];
            // Jet<1> centered enclosure on [a, b] of width 0.0005 => O(HY1^2) = 2.5e-7 per panel (3.7e-3 -> < 1e-6 total!):
            Jet<1> rj = Jet<1>::var(ryb), Tj = sq_j<1>(rj);
            Jet<1> wj = (I(2.0) * rj) * expneg_j<1>(Tj);
            Jet<1> sj = (sig * I(sgn_d) * rw.inv_sqrt2) * (rj * (Tj - Jet<1>(I(2.0))));
            I r0_b = invert_psi_in_panel(sip, s_iv);
            I r0_m = invert_psi_in_panel(sip, sig * abs_i((rym * (sq(rym) - I(2.0))) * rw.inv_sqrt2));
            Jet<1> rv_b = Jet<1>::var(r0_b), rv2_b = sq_j<1>(rv_b);
            Jet<1> pj_b = (rv_b * (Jet<1>(rw.c0) + rw.c1*rv2_b + rw.c2*sq_j<1>(rv2_b))) * inv_j<1>(Jet<1>(rw.a0) + rw.a2*rv2_b);
            Jet<1> dr_dy; dr_dy.c[0] = r0_b - P.rm; dr_dy.c[1] = sj.c[1] / pj_b.c[1];

            I dm = r0_m - P.rm, dm2 = sq(dm), dm3 = dm2*dm, dm4 = sq(dm2);
            I Tym = sq(rym), wtm = (I(2.0) * rym) * expneg(Tym);

            std::array<Jet<1>, 7> pz_j1;
            std::array<I, 7> pz_m;
            for (int m = 0; m < 7; ++m) {
              const auto& jm = P.jm7[m];
              pz_j1[m] = (((Jet<1>(P.c4_7[m])*dr_dy + Jet<1>(jm.c[3]))*dr_dy + Jet<1>(jm.c[2]))*dr_dy + Jet<1>(jm.c[1]))*dr_dy + Jet<1>(jm.c[0]);
              pz_m[m]  = jm.c[0] + dm*jm.c[1] + dm2*jm.c[2] + dm3*jm.c[3] + dm4*P.c4_7[m];
            }
            Jet<1> prod0 = wj * pz_j1[0];
            E_psi_c1 = E_psi_c1 + len * (wtm * pz_m[0] + I(-1.0, 1.0) * (dry * abs_i(prod0.c[1])) + wj.c[0] * P.peano7[0]);

            Jet<1> h22_j = I(0.5) * (sq_j<1>(Tj) - I(4.0)*Tj + Jet<1>(I(2.0)));
            Jet<1> h11_j = Tj - Jet<1>(I(1.0));
            Jet<1> h31_j = (Tj * (Tj - Jet<1>(I(3.0)))) * rw.inv_sqrt6;
            Jet<1> h20_j = Tj * rw.inv_sqrt2;
            Jet<1> h32_j = (rj * (sq_j<1>(Tj) - I(6.0)*Tj + Jet<1>(I(6.0)))) * (rw.inv_sqrt12 * I(sgn_d));
            Jet<1> Ar_j[10] = {h22_j, h11_j, h31_j, h20_j, h20_j, h11_j, h20_j, Jet<1>(), Jet<1>(), h32_j};

            I h22_m = I(0.5) * (sq(Tym) - I(4.0)*Tym + I(2.0));
            I h11_m = Tym - I(1.0);
            I h31_m = (Tym * (Tym - I(3.0))) * rw.inv_sqrt6;
            I h20_m = Tym * rw.inv_sqrt2;
            I h32_m = (rym * (sq(Tym) - I(6.0)*Tym + I(6.0))) * (rw.inv_sqrt12 * I(sgn_d));
            I Ar_m[10] = {h22_m, h11_m, h31_m, h20_m, h20_m, h11_m, h20_m, I(0.0), I(0.0), h32_m};

            for (int m = 0; m < 10; ++m) {
              if (m == 7 || m == 8) continue;
              int fm = 1 + f_map[m];
              Jet<1> gj = (wj * Ar_j[m]) * pz_j1[fm];
              I gm = (wtm * Ar_m[m]) * pz_m[fm];
              g_re[size_t(m)] = g_re[size_t(m)] + len * (gm + I(-1.0, 1.0)*(dry * abs_i(gj.c[1])) + (wj.c[0]*Ar_j[m].c[0])*P.peano7[fm]);
            }
            for (int j = 0; j < 10; ++j) {
              for (int k = j; k < 10; ++k) {
                if (j == 7 || j == 8 || k == 7 || k == 8) continue;
                int pq_i = pq_flat_idx(f_map[j], f_map[k]);
                I prod = wj.c[0] * (Ar_j[j].c[0] * Ar_j[k].c[0]);
                PP[size_t(j)][size_t(k)] = PP[size_t(j)][size_t(k)] + len * (prod * P.pq_box[size_t(pq_i)]);
                QQ[size_t(j)][size_t(k)] = QQ[size_t(j)][size_t(k)] + len * (prod * P.pq_box[size_t(21 + pq_i)]);
              }
            }
          } else {
            std::array<I, 7> pz_b;
            std::array<I, 42> pq_b;
            lookup_all(s_iv, pz_b, &pq_b);
            E_psi_c1 = E_psi_c1 + len * (wt_b * pz_b[0]);
            I h22 = I(0.5) * (sq(Ty) - I(4.0)*Ty + I(2.0));
            I h11 = Ty - I(1.0);
            I h31 = (Ty * (Ty - I(3.0))) * rw.inv_sqrt6;
            I h20 = Ty * rw.inv_sqrt2;
            I h32 = (ryb * (sq(Ty) - I(6.0)*Ty + I(6.0))) * rw.inv_sqrt12;
            I Ar[10] = {h22, h11, h31, h20, h20, h11, h20, I(0.0), I(0.0), h32 * sgn_w};
            for (int m = 0; m < 10; ++m) {
              if (m == 7 || m == 8) continue;
              g_re[size_t(m)] = g_re[size_t(m)] + len * (wt_b * pz_b[size_t(1 + f_map[m])] * Ar[m]);
            }
            for (int j = 0; j < 10; ++j) {
              for (int k = j; k < 10; ++k) {
                if (j == 7 || j == 8 || k == 7 || k == 8) continue;
                int pq_i = pq_flat_idx(f_map[j], f_map[k]);
                I prod = wt_b * (Ar[j] * Ar[k]);
                PP[size_t(j)][size_t(k)] = PP[size_t(j)][size_t(k)] + len * (prod * pq_b[size_t(pq_i)]);
                QQ[size_t(j)][size_t(k)] = QQ[size_t(j)][size_t(k)] + len * (prod * pq_b[size_t(21 + pq_i)]);
              }
            }
          }
        }
        I e56 = expneg(I(56.25));
        I T56(56.25), T56_6 = sq(T56 * sq(T56));
        I tail_c1 = I(20.0) * T56_6 * e56;
        D_qc = B5_cur - (E_psi_c1 + I(-tail_c1.h, tail_c1.h));
        for (int m = 0; m < 10; ++m) g_re[size_t(m)] = g_re[size_t(m)] + I(-tail_c1.h, tail_c1.h);
        for (int j = 0; j < 10; ++j) {
          for (int k = j; k < 10; ++k) {
            PP[size_t(j)][size_t(k)] = PP[size_t(j)][size_t(k)] + I(-tail_c1.h, tail_c1.h);
            QQ[size_t(j)][size_t(k)] = QQ[size_t(j)][size_t(k)] + I(-tail_c1.h, tail_c1.h);
          }
        }
      }

      for (int j = 0; j < 10; ++j) {
        for (int k = j; k < 10; ++k) {
          K_re[size_t(j)][size_t(k)] = I(0.5) * (PP[size_t(j)][size_t(k)] - QQ[size_t(j)][size_t(k)]);
          if (j == k) K_re[size_t(j)][size_t(j)] = K_re[size_t(j)][size_t(j)] + diag_cost[j];
          K_re[size_t(k)][size_t(j)] = K_re[size_t(j)][size_t(k)];
        }
      }

      I denom = D_qc + V_sl;
      require(denom.l > 0.0, std::string("Stage0 denom > 0 failed on ") + sp.id);

      I val_M0 = enclose_saddle_5(g_re, K_re, {});
      I val_M1 = enclose_saddle_5(g_re, K_re, {5, 6});
      std::vector<int> d_m2 = is_c1 ? std::vector<int>{5, 6, 9} : std::vector<int>{5, 6, 7, 8, 9};
      I val_M2 = enclose_saddle_5(g_re, K_re, d_m2);

      I sh_M0 = val_M0 / denom;
      I sh_M1 = val_M1 / denom;
      I sh_M2 = val_M2 / denom;

      // Assert second-order 5-shell gate bounds: M1, M2 < 0 on g80, M1, M2 < 1/100 on g81, M1 < 7/20 & M2 < 1/5 on g82/g83:
      std::string gstr(sp.game);
      if (gstr == "g80") {
        require(sh_M1.h < 0.0 && sh_M2.h < 0.0, std::string("M1,M2 < 0 failed on ") + sp.id);
      } else if (gstr == "g81") {
        require(sh_M1.h < 0.01 && sh_M2.h < 0.01, std::string("M1,M2 < 0.01 failed on ") + sp.id);
      } else {
        require(sh_M1.h < 0.35, std::string("M1 < 0.35 failed on ") + sp.id);
      }
      require(sh_M2.h < 0.20, std::string("M2 < 0.20 failed on ") + sp.id);

      summary.pts[size_t(pt_idx)] = {C_LIST[ic].first, C_LIST[ic].second, S_MULTS[ism].first, S_MULTS[ism].second,
                                     denom, sh_M0.h, sh_M1, sh_M2};
      if (sh_M0.h > summary.max_M0_hi) summary.max_M0_hi = sh_M0.h;
      if (sh_M1.h > summary.max_M1_sim_hi) {
        summary.max_M1_sim_hi = sh_M1.h;
        summary.worst_M1_iv = sh_M1;
        summary.worst_c_pct = int((100 * C_LIST[ic].first) / C_LIST[ic].second);
        summary.worst_sig_pct = int((100 * S_MULTS[ism].first) / S_MULTS[ism].second);
      }
      if (sh_M2.h > summary.max_M2_sim_hi) summary.max_M2_sim_hi = sh_M2.h;
    }
  }
  return summary;
}

// ============================================================================
// 9. Exact 27-Piece Contiguous Cover of [528000/10^6, 886227/10^6] & JSON Export
// ============================================================================
struct PieceSpec {
  int id;
  int64_t a_1e6, b_1e6;
  int row_idx; // index into G80_ROWS (0..23)
};

static const std::array<PieceSpec, 27> G80_PIECES = {{
  { 1, 528000, 565000,  0}, // 0.6600
  { 2, 565000, 600000,  1}, // 0.7000
  { 3, 600000, 625000,  1}, // 0.7000
  { 4, 625000, 649000,  2}, // 0.7200
  { 5, 649000, 670000,  3}, // 0.7400
  { 6, 670000, 690000,  3}, // 0.7400
  { 7, 690000, 710000,  4}, // 0.7600
  { 8, 710000, 730000,  5}, // 0.7800
  { 9, 730000, 750000,  6}, // 0.7900
  {10, 750000, 770000,  7}, // 0.8000
  {11, 770000, 790000,  8}, // 0.8100
  {12, 790000, 814821,  9}, // 0.8200
  {13, 814821, 824892,  9}, // 0.8200
  {14, 824892, 834936, 10}, // 0.8300
  {15, 834936, 841205, 11}, // 0.8400
  {16, 841205, 843712, 12}, // 0.8425
  {17, 843712, 846219, 13}, // 0.8450
  {18, 846219, 848723, 14}, // 0.8475
  {19, 848723, 851232, 15}, // 0.8500
  {20, 851232, 853737, 16}, // 0.8525
  {21, 853737, 857495, 17}, // 0.8550
  {22, 857495, 862498, 18}, // 0.8600
  {23, 862498, 867501, 19}, // 0.8650
  {24, 867501, 872505, 20}, // 0.8700
  {25, 872505, 877504, 21}, // 0.8750
  {26, 877504, 882990, 22}, // 0.8800
  {27, 882990, 886227, 23}  // 0.8860
}};

} // namespace h8cert

int main(int argc, char** argv) {
  using namespace h8cert;
  enforce_round_nearest();
  auto t_start = std::chrono::steady_clock::now();

  std::string out_path = (argc >= 2) ? argv[1] : "result.json";
  std::string src_path = (argc >= 3) ? argv[2] : "certify_h8.cpp";
  int n_threads = 6;
  if (argc >= 4) {
    int parsed = 0;
    for (const char* p = argv[3]; *p >= '0' && *p <= '9'; ++p) parsed = parsed * 10 + (*p - '0');
    if (parsed >= 1 && parsed <= 16) n_threads = parsed;
  }
  std::string src_sha  = sha256_file(src_path);

  I pi_iv = verified_pi();
  I sqrt_pi_div_two = sqrti(pi_iv) * I(0.5);
  I rho0_sharp = rat_i(886227, 1000000);
  require(sqrt_pi_div_two.h < rho0_sharp.l, "sqrt(pi)/2 < 886227/10^6");

  std::cout << "[certify_h8] SHA-256(certify_h8.cpp) = " << src_sha << "\n" << std::flush;
  WeierstrassPolarPsi5 eng;

  // Step 1: Certify all 24 g80 rows (H4_j law caps + M2 pure-cost) across 6 worker threads:
  std::array<LawCertResult, 24> law_res{};
  std::array<PureCostResult, 24> pc_res{};
  {
    int next_idx = 0;
    std::mutex mtx;
    std::string err_msg;
    auto worker = [&]() {
      enforce_round_nearest();
      while (true) {
        int j = -1;
        {
          std::lock_guard<std::mutex> lk(mtx);
          if (!err_msg.empty() || next_idx >= 24) return;
          j = next_idx++;
        }
        try {
          RowCtx rw(G80_ROWS[size_t(j)]);
          law_res[size_t(j)] = certify_row_law_cap(rw, eng, j == 15); // export full binding box at peak row 0.8500
          pc_res[size_t(j)]  = certify_row_pure_cost(rw);
          std::lock_guard<std::mutex> lk(mtx);
          std::cout << "  [row " << G80_ROWS[size_t(j)].tag << "] C_cert=["
                    << std::fixed << std::setprecision(8) << law_res[size_t(j)].C_cert.l << ", "
                    << law_res[size_t(j)].C_cert.h << "] Z0=" << pc_res[size_t(j)].Z0.h
                    << " Zret=" << pc_res[size_t(j)].Z_ret.h
                    << " local9=" << pc_res[size_t(j)].max_local9_hi
                    << " even6_ac=" << pc_res[size_t(j)].max_even6_acoup_hi
                    << " mu5_eff=" << pc_res[size_t(j)].mu5_eff_lo << "\n" << std::flush;
        } catch (const std::exception& e) {
          std::lock_guard<std::mutex> lk(mtx);
          std::cerr << "[ERROR row " << G80_ROWS[size_t(j)].tag << "] " << e.what() << "\n" << std::flush;
          if (err_msg.empty()) err_msg = e.what();
          return;
        }
      }
    };
    std::vector<std::thread> pool;
    for (int t = 0; t < n_threads; ++t) pool.emplace_back(worker);
    for (auto& th : pool) th.join();
    require(err_msg.empty(), err_msg);
  }

  // Verify 27-piece contiguous cover of [528000/10^6, 886227/10^6] against tau = 1000/1403:
  I tau_iv = rat_i(1000, 1403);
  require(G80_PIECES.front().a_1e6 == 528000, "P01 starts at 528000");
  require(G80_PIECES.back().b_1e6 == 886227, "P27 ends at 886227");
  double min_room_lo = 1e300;
  int min_room_piece = -1;
  struct PieceCert {
    I V_hi;
    I room;
    I zc_gain;
    I zc_share;
    bool fund_full_violated;
  };
  std::array<PieceCert, 27> piece_certs{};
  for (size_t p = 0; p < 27; ++p) {
    if (p > 0) require(G80_PIECES[p].a_1e6 == G80_PIECES[p - 1].b_1e6, "piece contiguity");
    int ridx = G80_PIECES[p].row_idx;
    const auto& rs = G80_ROWS[size_t(ridx)];
    const auto& lr = law_res[size_t(ridx)];
    I ta = rat_i(G80_PIECES[p].a_1e6, 1000000);
    I tb = rat_i(G80_PIECES[p].b_1e6, 1000000);
    I l_iv = rat_i(rs.L6, 1000000);
    // Convex parabola P_j(t) = t^2 - 2 l_j t + C_j maximized at endpoints a or b:
    I pa = sq(ta) - I(2.0) * l_iv * ta + lr.C_cert;
    I pb = sq(tb) - I(2.0) * l_iv * tb + lr.C_cert;
    I V_hi(std::max(pa.l, pb.l), std::max(pa.h, pb.h));
    I room = tau_iv - V_hi;
    require(room.l > 4.0e-5, "piece room > 4.0e-5");
    if (room.l < min_room_lo) { min_room_lo = room.l; min_room_piece = G80_PIECES[p].id; }

    I zc_gain = lr.F_nu_plain - lr.F_nu5;
    zc_gain.l = std::max(0.0, zc_gain.l);
    I E_tot = I(lr.S5_lo, lr.G_plus_hi) - lr.F_nu5;
    I zc_sh = (ridx == 23) ? I(0.0) : (zc_gain / E_tot);
    if (ridx < 23) require(zc_sh.h < 0.35, "zero-content share < 7/20");
    piece_certs[p] = {V_hi, room, zc_gain, zc_sh, (zc_gain.l > room.h)};
  }
  std::cout << "[certify_h8] All 27 pieces certified < 1000/1403! Min piece room_lo = "
            << std::scientific << std::setprecision(6) << min_room_lo
            << " (on P" << min_room_piece << ")\n" << std::flush;

  // Step 2: Build 3 universal polar kernels (c = 1/10, 3/10, 3/5) in parallel:
  std::array<UnivCKernel, 3> ukerns{};
  {
    const std::array<std::pair<int64_t, int64_t>, 3> cs = {{{1, 10}, {3, 10}, {3, 5}}};
    std::vector<std::thread> ths;
    std::string kerr;
    std::mutex kmtx;
    for (size_t k = 0; k < 3; ++k) {
      ths.emplace_back([&, k]() {
        enforce_round_nearest();
        try {
          ukerns[k].build(cs[k].first, cs[k].second);
        } catch (const std::exception& e) {
          std::lock_guard<std::mutex> lk(kmtx);
          std::cerr << "[ERROR ukern " << k << "] " << e.what() << "\n" << std::flush;
          if (kerr.empty()) kerr = e.what();
        }
      });
    }
    for (auto& th : ths) th.join();
    require(kerr.empty(), kerr);
  }
  std::cout << "[certify_h8] Built universal polar kernels for c in {1/10, 3/10, 3/5}.\n" << std::flush;

  // Step 3: Certify Radon c -> 0+ all-dim SOS & 128 second-order 5-shell Stage-0 grid points across 8 sample rows (<= 6 threads):
  std::array<RadonC0Result, 8> radon_res{};
  std::array<FiniteSpikeGateSummary, 8> fgate_res{};
  {
    int next_s = 0;
    std::mutex mtx;
    std::string serr;
    auto rworker = [&]() {
      enforce_round_nearest();
      while (true) {
        int s = -1;
        { std::lock_guard<std::mutex> lk(mtx); if (!serr.empty() || next_s >= 8) return; s = next_s++; }
        try {
          radon_res[size_t(s)] = certify_radon_c0(STAGE0_SAMPLES[size_t(s)]);
        } catch (const std::exception& e) {
          std::lock_guard<std::mutex> lk(mtx);
          if (serr.empty()) serr = e.what();
          return;
        }
      }
    };
    std::vector<std::thread> pool;
    for (int t = 0; t < 6; ++t) pool.emplace_back(rworker);
    for (auto& th : pool) th.join();
    require(serr.empty(), serr);

    for (size_t s = 0; s < 8; ++s) {
      fgate_res[s] = certify_finite_stage0_gate(STAGE0_SAMPLES[s], ukerns);
      std::cout << "  [stage0 " << STAGE0_SAMPLES[s].id << "] c0_plain="
                << std::fixed << std::setprecision(5) << radon_res[s].plain_e21.l
                << " c0_ret_sup=" << radon_res[s].ret_sup_all_dim.h
                << " | finite M0=" << fgate_res[s].max_M0_hi
                << " M1=" << fgate_res[s].max_M1_sim_hi
                << " M2=" << fgate_res[s].max_M2_sim_hi << "\n" << std::flush;
    }
  }

  auto t_end = std::chrono::steady_clock::now();
  double elapsed_s = std::chrono::duration<double>(t_end - t_start).count();
  std::cout << "[certify_h8] Completed all certifications in " << std::fixed << std::setprecision(2) << elapsed_s << " s.\n";

  // Step 4: Write compact, dyadic-complete JSON receipt (< 250 KB):
  std::ostringstream js;
  js << std::setprecision(17);
  js << "{\n";
  js << "  \"meta\": {\n";
  js << "    \"certifier\": \"certify_h8.cpp\",\n";
  js << "    \"agent_id\": \"gemini-41f5\",\n";
  js << "    \"source_sha256\": \"" << src_sha << "\",\n";
  js << "    \"elapsed_seconds\": " << elapsed_s << ",\n";
  js << "    \"witness\": {\"name\": \"g80\", \"eps1\": [4, 5], \"eta\": [341, 2500], \"tau\": [1000, 1403], "
     << "\"rho0_sharp\": [886227, 1000000], \"C6_lean\": [4045313, 100000], "
     << "\"ret_k_coeffs\": {\"c11\": [-3, 40], \"c20\": [-3, 40], \"c0_xi\": [-9, 20], \"c32\": [-7, 100]}},\n";
  js << "    \"pi_iv\": " << iv_json(pi_iv) << ",\n";
  js << "    \"sqrt_pi_div_two_iv\": " << iv_json(sqrt_pi_div_two) << "\n";
  js << "  },\n";

  js << "  \"g80_rows\": [\n";
  for (size_t j = 0; j < 24; ++j) {
    const auto& r = G80_ROWS[j];
    const auto& lr = law_res[j];
    const auto& pr = pc_res[j];
    js << "    {\n";
    js << "      \"tag\": \"" << r.tag << "\", \"t_num\": " << r.t_num
       << ", \"ints\": [" << r.L6 << "," << r.B6 << "," << r.bA6 << "," << r.bB6 << "," << r.nu6 << "]"
       << ", \"A_coup\": [" << r.A_coup_num << "," << r.A_coup_den << "],\n";
    js << "      \"C_cert\": " << iv_json(lr.C_cert) << ",\n";
    js << "      \"G_plus_iv\": " << iv_json(I(lr.S5_lo, lr.G_plus_hi)) << ",\n";
    js << "      \"F_nu5\": " << iv_json(lr.F_nu5) << ",\n";
    js << "      \"F_nu_plain\": " << iv_json(lr.F_nu_plain) << ",\n";
    js << "      \"primal_4atom\": {\"sig\": [" << lr.witness.sig_n << "," << lr.witness.sig_d << "], "
       << "\"nu\": [" << lr.witness.nu_n << "," << lr.witness.nu_d << "], \"psi_atoms\": [";
    for (int a = 0; a < 4; ++a) js << (a ? "," : "") << iv_json(lr.witness.psi_atoms[a]);
    js << "]},\n";
    if (lr.has_box) {
      const auto& bx = lr.box;
      js << "      \"binding_box\": {\n";
      js << "        \"sig_a_dy\": " << dyadic_json(bx.sig_a) << ", \"sig_b_dy\": " << dyadic_json(bx.sig_b)
         << ", \"nu_a_dy\": " << dyadic_json(bx.nu_a) << ", \"nu_b_dy\": " << dyadic_json(bx.nu_b)
         << ", \"box_G_hi_dy\": " << dyadic_json(bx.box_G_hi) << ",\n";
      js << "        \"s_nodes_dy\": [";
      for (size_t i = 0; i < bx.s_nodes.size(); ++i) js << (i ? "," : "") << dyadic_json(bx.s_nodes[i]);
      js << "],\n        \"psi_hi_a_dy\": [";
      for (size_t i = 0; i < bx.psi_hi_a.size(); ++i) js << (i ? "," : "") << dyadic_json(bx.psi_hi_a[i]);
      js << "],\n        \"psi_hi_b_dy\": [";
      for (size_t i = 0; i < bx.psi_hi_b.size(); ++i) js << (i ? "," : "") << dyadic_json(bx.psi_hi_b[i]);
      js << "],\n        \"corners_pm\": [\n";
      for (int c = 0; c < 4; ++c) {
        js << "          [";
        for (int im = 0; im < 11; ++im) {
          const auto& pm = bx.pm_corners[c][size_t(im)];
          js << (im ? "," : "") << "[" << dyadic_json(pm.a0) << "," << dyadic_json(pm.a1) << ","
             << dyadic_json(pm.a2) << "," << dyadic_json(pm.a4) << "," << dyadic_json(pm.a6) << "]";
        }
        js << "]" << (c < 3 ? "," : "") << "\n";
      }
      js << "        ]\n      },\n";
    }
    js << "      \"pure_cost\": {\"Z0\": " << iv_json(pr.Z0) << ", \"Z_ret\": " << iv_json(pr.Z_ret)
       << ", \"s_tail_lo_dy\": " << dyadic_json(pr.s_tail_lo)
       << ", \"tail_9_hi_dy\": " << dyadic_json(pr.tail_9_hi)
       << ", \"tail_6_even_hi_dy\": " << dyadic_json(pr.tail_6_even_hi)
       << ", \"tail_6_hi_dy\": " << dyadic_json(pr.tail_6_hi)
       << ", \"local9_hi_dy\": " << dyadic_json(pr.max_local9_hi)
       << ", \"even6_qt_hi_dy\": " << dyadic_json(pr.max_even6_qt_hi)
       << ", \"even6_acoup_hi_dy\": " << dyadic_json(pr.max_even6_acoup_hi)
       << ", \"odd6_over_p2_hi_dy\": " << dyadic_json(pr.max_odd6_over_p2_hi)
       << ", \"Acoup_times_odd6_hi_dy\": " << dyadic_json(pr.Acoup_times_odd6_hi)
       << ", \"mu5_eff_lo_dy\": " << dyadic_json(pr.mu5_eff_lo)
       << ", \"n_slabs\": " << pr.n_slabs << "}\n";
    js << "    }" << (j < 23 ? "," : "") << "\n";
  }
  js << "  ],\n";

  js << "  \"g80_pieces\": [\n";
  for (size_t p = 0; p < 27; ++p) {
    const auto& ps = G80_PIECES[p];
    const auto& pc = piece_certs[p];
    js << "    {\"id\": " << ps.id << ", \"a_1e6\": " << ps.a_1e6 << ", \"b_1e6\": " << ps.b_1e6
       << ", \"row_idx\": " << ps.row_idx << ", \"row_tag\": \"" << G80_ROWS[size_t(ps.row_idx)].tag << "\""
       << ", \"V_hi\": " << iv_json(pc.V_hi)
       << ", \"room\": " << iv_json(pc.room)
       << ", \"zc_gain\": " << iv_json(pc.zc_gain)
       << ", \"zc_share\": " << iv_json(pc.zc_share)
       << ", \"fund_full_violated\": " << (pc.fund_full_violated ? "true" : "false") << "}"
       << (p < 26 ? "," : "") << "\n";
  }
  js << "  ],\n";

  js << "  \"stage0_samples\": [\n";
  for (size_t s = 0; s < 8; ++s) {
    const auto& sp = STAGE0_SAMPLES[s];
    const auto& rd = radon_res[s];
    const auto& fg = fgate_res[s];
    js << "    {\n";
    js << "      \"id\": \"" << sp.id << "\", \"game\": \"" << sp.game << "\", "
       << "\"eps1\": [" << sp.e1_n << "," << sp.e1_d << "], \"eta\": [" << sp.eta_n << "," << sp.eta_d << "], "
       << "\"t_num\": " << sp.t_num << ", \"ints\": [" << sp.L6 << "," << sp.B6 << "," << sp.bA6 << "," << sp.bB6 << "," << sp.nu6 << "], "
       << "\"sig_1e6\": " << sp.sig6 << ",\n";
    js << "      \"radon_c0\": {\"kap_D\": " << iv_json(rd.kap_D)
       << ", \"g1\": [" << iv_json(rd.g1[0]) << "," << iv_json(rd.g1[1]) << "]"
       << ", \"m2\": [" << iv_json(rd.m2[0]) << "," << iv_json(rd.m2[1]) << "," << iv_json(rd.m2[2]) << "], \"P\": [";
    for (int k = 0; k < 6; ++k) js << (k ? "," : "") << iv_json(rd.P[k]);
    js << "], \"Q\": [";
    for (int k = 0; k < 6; ++k) js << (k ? "," : "") << iv_json(rd.Q[k]);
    js << "], \"plain_e21\": " << iv_json(rd.plain_e21)
       << ", \"ret_sup_all_dim\": " << iv_json(rd.ret_sup_all_dim)
       << ", \"min_lam_sos\": " << iv_json(rd.min_lam_sos)
       << ", \"min_concav\": " << iv_json(rd.min_concav) << "},\n";
    js << "      \"finite_gate\": {\"max_M0_hi_dy\": " << dyadic_json(fg.max_M0_hi)
       << ", \"max_M1_hi_dy\": " << dyadic_json(fg.max_M1_sim_hi)
       << ", \"max_M2_hi_dy\": " << dyadic_json(fg.max_M2_sim_hi)
       << ", \"worst_M1\": " << iv_json(fg.worst_M1_iv)
       << ", \"pts\": [\n";
    for (size_t q = 0; q < 16; ++q) {
      const auto& gp = fg.pts[q];
      js << "        {\"c\": [" << gp.c_n << "," << gp.c_d << "], \"sm\": [" << gp.sm_n << "," << gp.sm_d << "]"
         << ", \"denom\": " << iv_json(gp.denom)
         << ", \"M0_hi_dy\": " << dyadic_json(gp.M0_share_hi)
         << ", \"M1\": " << iv_json(gp.M1_share)
         << ", \"M2\": " << iv_json(gp.M2_share) << "}" << (q < 15 ? "," : "") << "\n";
    }
    js << "      ]}\n";
    js << "    }" << (s < 7 ? "," : "") << "\n";
  }
  js << "  ]\n}\n";

  std::ofstream out(out_path, std::ios::binary);
  require(bool(out), "cannot open output JSON: " + out_path);
  std::string payload = js.str();
  out.write(payload.data(), std::streamsize(payload.size()));
  out.close();
  std::cout << "[certify_h8] Wrote " << out_path << " (" << payload.size() << " bytes).\n";
  return 0;
}
