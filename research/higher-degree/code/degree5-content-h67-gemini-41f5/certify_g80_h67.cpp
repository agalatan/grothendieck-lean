// certify_g80_h67.cpp
// Clean-room zero-libm outward-rounded C++17 certifier for Subtask 5 (Refs #623, #453):
// Continuum 2D (u, chi) H7 law-program cover + H6 content bounds across all 26 covering pieces
// P03..P28 ([3/5, 886227/10^6] supset [3/5, sqrt(pi)/2]) and 23 rational rows of g80 = (1, -4/5, 341/2500)
// at target tau = 1000/1403.
//
// Strict floating-point & build discipline:
// - Compile with: c++ -O3 -std=c++17 -ffp-contract=off -frounding-math -Wall -Wextra -Werror -pthread certify_g80_h67.cpp -o certify_g80_h67
// - Rejects -DNDEBUG at compile time.
// - Zero calls to libm transcendentals (sin, cos, tan, asin, acos, atan, exp, log, pow, hypot, erf).
// - Zero strtod float parsing on certificate streams: all rational inputs are exact int64_t (num, den) pairs
//   with |num|, den < 2^53 enclosed via directed IEEE-754 division under FE_UPWARD.

#ifdef NDEBUG
#error "certify_g80_h67.cpp must not be compiled with -DNDEBUG"
#endif

#include <cfenv>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <algorithm>
#include <array>
#include <atomic>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <map>
#include <sstream>
#include <string>
#include <thread>
#include <vector>

#ifdef __clang__
#pragma STDC FENV_ACCESS ON
#endif

namespace {

// Self-contained FIPS 180-4 SHA-256 for cryptographic receipt binding.
static std::string sha256_bytes_hex(const uint8_t* data, size_t len) {
    static const uint32_t K[64] = {
        0x428a2f98u, 0x71374491u, 0xb5c0fbcfu, 0xe9b5dba5u, 0x3956c25bu, 0x59f111f1u, 0x923f82a4u, 0xab1c5ed5u,
        0xd807aa98u, 0x12835b01u, 0x243185beu, 0x550c7dc3u, 0x72be5d74u, 0x80deb1feu, 0x9bdc06a7u, 0xc19bf174u,
        0xe49b69c1u, 0xefbe4786u, 0x0fc19dc6u, 0x240ca1ccu, 0x2de92c6fu, 0x4a7484aau, 0x5cb0a9dcu, 0x76f988dau,
        0x983e5152u, 0xa831c66du, 0xb00327c8u, 0xbf597fc7u, 0xc6e00bf3u, 0xd5a79147u, 0x06ca6351u, 0x14292967u,
        0x27b70a85u, 0x2e1b2138u, 0x4d2c6dfcu, 0x53380d13u, 0x650a7354u, 0x766a0abbu, 0x81c2c92eu, 0x92722c85u,
        0xa2bfe8a1u, 0xa81a664bu, 0xc24b8b70u, 0xc76c51a3u, 0xd192e819u, 0xd6990624u, 0xf40e3585u, 0x106aa070u,
        0x19a4c116u, 0x1e376c08u, 0x2748774cu, 0x34b0bcb5u, 0x391c0cb3u, 0x4ed8aa4au, 0x5b9cca4fu, 0x682e6ff3u,
        0x748f82eeu, 0x78a5636fu, 0x84c87814u, 0x8cc70208u, 0x90befffau, 0xa4506cebu, 0xbef9a3f7u, 0xc67178f2u
    };
    auto rotr = [](uint32_t x, int n) -> uint32_t { return (x >> n) | (x << (32 - n)); };
    uint32_t h[8] = {
        0x6a09e667u, 0xbb67ae85u, 0x3c6ef372u, 0xa54ff53au,
        0x510e527fu, 0x9b05688cu, 0x1f83d9abu, 0x5be0cd19u
    };
    uint64_t bit_len = static_cast<uint64_t>(len) * 8ULL;
    size_t pad_len = ((len + 9 + 63) / 64) * 64;
    std::vector<uint8_t> msg(pad_len, 0);
    if (len > 0) std::memcpy(msg.data(), data, len);
    msg[len] = 0x80u;
    for (int i = 0; i < 8; ++i) msg[pad_len - 1 - i] = static_cast<uint8_t>((bit_len >> (8 * i)) & 0xffu);
    for (size_t off = 0; off < pad_len; off += 64) {
        uint32_t w[64];
        for (int i = 0; i < 16; ++i) {
            w[i] = (static_cast<uint32_t>(msg[off + 4 * i]) << 24)
                 | (static_cast<uint32_t>(msg[off + 4 * i + 1]) << 16)
                 | (static_cast<uint32_t>(msg[off + 4 * i + 2]) << 8)
                 | static_cast<uint32_t>(msg[off + 4 * i + 3]);
        }
        for (int i = 16; i < 64; ++i) {
            uint32_t s0 = rotr(w[i - 15], 7) ^ rotr(w[i - 15], 18) ^ (w[i - 15] >> 3);
            uint32_t s1 = rotr(w[i - 2], 17) ^ rotr(w[i - 2], 19) ^ (w[i - 2] >> 10);
            w[i] = w[i - 16] + s0 + w[i - 7] + s1;
        }
        uint32_t a = h[0], b = h[1], c = h[2], d = h[3], e = h[4], f = h[5], g = h[6], hh = h[7];
        for (int i = 0; i < 64; ++i) {
            uint32_t S1 = rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25);
            uint32_t ch = (e & f) ^ ((~e) & g);
            uint32_t t1 = hh + S1 + ch + K[i] + w[i];
            uint32_t S0 = rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22);
            uint32_t maj = (a & b) ^ (a & c) ^ (b & c);
            uint32_t t2 = S0 + maj;
            hh = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
        }
        h[0] += a; h[1] += b; h[2] += c; h[3] += d;
        h[4] += e; h[5] += f; h[6] += g; h[7] += hh;
    }
    char hex[65];
    for (int i = 0; i < 8; ++i) std::snprintf(hex + 8 * i, 9, "%08x", h[i]);
    hex[64] = '\0';
    return std::string(hex);
}

static std::string sha256_file_hex(const std::string& path) {
    std::ifstream in(path, std::ios::binary);
    if (!in) {
        std::fprintf(stderr, "FATAL: cannot open %s for SHA-256\n", path.c_str());
        std::exit(2);
    }
    std::vector<uint8_t> buf((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    return sha256_bytes_hex(buf.data(), buf.size());
}

static std::string hexfloat_str(double x) {
    char buf[64];
    std::snprintf(buf, sizeof(buf), "%a", x);
    return std::string(buf);
}

inline double keep(double x) {
    asm volatile("" : "+r"(x));
    return x;
}

inline double add_up(double a, double b) { return keep(keep(a) + keep(b)); }
inline double add_dn(double a, double b) { return -keep(keep(-a) + keep(-b)); }
inline double sub_up(double a, double b) { return keep(keep(a) - keep(b)); }
inline double sub_dn(double a, double b) { return -keep(keep(b) - keep(a)); }
inline double mul_up(double a, double b) { return keep(keep(a) * keep(b)); }
inline double mul_dn(double a, double b) { return -keep(keep(-a) * keep(b)); }
inline double div_up(double a, double b) { return keep(keep(a) / keep(b)); }
inline double div_dn(double a, double b) { return -keep(keep(-a) / keep(b)); }

inline double sqrt_up(double a) {
    if (a <= 0.0) return 0.0;
    return keep(std::sqrt(keep(a)));
}
inline double sqrt_dn(double a) {
    if (a <= 0.0) return 0.0;
    double r = std::sqrt(keep(a));
    if (mul_up(r, r) > a) r = std::nextafter(r, 0.0);
    return r;
}

struct Ival {
    double lo;
    double hi;

    static Ival pt(double v) { return {v, v}; }
    static Ival from_rat(int64_t num, int64_t den) {
        constexpr int64_t MAX_EXACT = (1LL << 53) - 1;
        if (den <= 0 || den > MAX_EXACT || num > MAX_EXACT || num < -MAX_EXACT) {
            std::fprintf(stderr, "FATAL: rational %lld / %lld outside exact binary64 integer range\n",
                         static_cast<long long>(num), static_cast<long long>(den));
            std::exit(2);
        }
        double n = static_cast<double>(num);
        double d = static_cast<double>(den);
        return {div_dn(n, d), div_up(n, d)};
    }
    double mid() const { return 0.5 * (lo + hi); }
    double width() const { return sub_up(hi, lo); }
    Ival len_ival() const { return {std::max(0.0, sub_dn(hi, lo)), std::max(0.0, sub_up(hi, lo))}; }
};

inline Ival operator+(const Ival& a, const Ival& b) { return {add_dn(a.lo, b.lo), add_up(a.hi, b.hi)}; }
inline Ival operator-(const Ival& a, const Ival& b) { return {sub_dn(a.lo, b.hi), sub_up(a.hi, b.lo)}; }
inline Ival operator-(const Ival& a) { return {-a.hi, -a.lo}; }
inline Ival operator*(const Ival& a, const Ival& b) {
    double l1 = mul_dn(a.lo, b.lo), u1 = mul_up(a.lo, b.lo);
    double l2 = mul_dn(a.lo, b.hi), u2 = mul_up(a.lo, b.hi);
    double l3 = mul_dn(a.hi, b.lo), u3 = mul_up(a.hi, b.lo);
    double l4 = mul_dn(a.hi, b.hi), u4 = mul_up(a.hi, b.hi);
    return {std::min({l1, l2, l3, l4}), std::max({u1, u2, u3, u4})};
}
inline Ival operator*(double c, const Ival& a) { return Ival::pt(c) * a; }
inline Ival operator/(const Ival& a, const Ival& b) {
    if (b.lo <= 0.0 && b.hi >= 0.0) {
        std::fprintf(stderr, "FATAL: division by interval [%g, %g] containing 0\n", b.lo, b.hi);
        std::exit(2);
    }
    double l1 = div_dn(a.lo, b.lo), u1 = div_up(a.lo, b.lo);
    double l2 = div_dn(a.lo, b.hi), u2 = div_up(a.lo, b.hi);
    double l3 = div_dn(a.hi, b.lo), u3 = div_up(a.hi, b.lo);
    double l4 = div_dn(a.hi, b.hi), u4 = div_up(a.hi, b.hi);
    return {std::min({l1, l2, l3, l4}), std::max({u1, u2, u3, u4})};
}
inline Ival ival_abs(const Ival& a) {
    if (a.lo >= 0.0) return a;
    if (a.hi <= 0.0) return {-a.hi, -a.lo};
    return {0.0, std::max(-a.lo, a.hi)};
}
inline Ival ival_sqr(const Ival& a) {
    Ival ab = ival_abs(a);
    return {mul_dn(ab.lo, ab.lo), mul_up(ab.hi, ab.hi)};
}
inline Ival ival_sqrt(const Ival& a) {
    return {sqrt_dn(std::max(0.0, a.lo)), sqrt_up(std::max(0.0, a.hi))};
}
inline Ival ival_min(const Ival& a, const Ival& b) { return {std::min(a.lo, b.lo), std::min(a.hi, b.hi)}; }
inline Ival ival_max(const Ival& a, const Ival& b) { return {std::max(a.lo, b.lo), std::max(a.hi, b.hi)}; }
inline Ival ival_join(const Ival& a, const Ival& b) { return {std::min(a.lo, b.lo), std::max(a.hi, b.hi)}; }

// Machin enclosure of pi = 16 atan(1/5) - 4 atan(1/239) in pure directed arithmetic (zero libm).
static Ival compute_pi_ival() {
    auto atan_inv = [](int q) -> Ival {
        Ival x = Ival::pt(1.0) / Ival::pt(static_cast<double>(q));
        Ival x2 = x * x;
        Ival term = x;
        Ival sum = x;
        for (int k = 1; k <= 12; ++k) {
            term = -(term * x2);
            sum = sum + term / Ival::pt(static_cast<double>(2 * k + 1));
        }
        double rem = (ival_abs(term * x2).hi) / 27.0;
        return {sub_dn(sum.lo, rem), add_up(sum.hi, rem)};
    };
    return Ival::pt(16.0) * atan_inv(5) - Ival::pt(4.0) * atan_inv(239);
}
static Ival PI_IVAL{3.141592653589793, 3.1415926535897936};

// Rigorous exp(x) on R without libm: range reduction by powers of 2 to |u| <= 1/8 + 18-term Taylor + remainder.
inline double exp_pt_bound(double x, bool upper) {
    if (x <= -745.0) return upper ? std::ldexp(1.0, -1074) : 0.0;
    if (x == 0.0) return 1.0;
    double ax = std::fabs(x);
    int k = 0;
    while (std::ldexp(ax, -k) > 0.125) ++k;
    Ival u = Ival::pt(std::ldexp(x, -k));
    Ival sum = Ival::pt(1.0);
    Ival term = Ival::pt(1.0);
    for (int j = 1; j <= 16; ++j) {
        term = (term * u) / Ival::pt(static_cast<double>(j));
        sum = sum + term;
    }
    // |e^u - sum_{j<=16} u^j/j!| <= e^{1/8} |u|^{17} / 17! < 2 * |u|^{17} / 17!
    double uabs = std::ldexp(ax, -k);
    double rem = 2.0;
    for (int j = 1; j <= 17; ++j) rem = mul_up(rem, div_up(uabs, static_cast<double>(j)));
    Ival eu{std::max(0.0, sub_dn(sum.lo, rem)), add_up(sum.hi, rem)};
    for (int s = 0; s < k; ++s) eu = ival_sqr(eu);
    return upper ? eu.hi : eu.lo;
}
inline Ival ival_exp(const Ival& x) {
    return {exp_pt_bound(x.lo, false), exp_pt_bound(x.hi, true)};
}

inline void sin_cos_reduced(const Ival& u, Ival& s_out, Ival& c_out) {
    Ival u2 = ival_sqr(u);
    double uh = ival_abs(u).hi;
    Ival c_sum = Ival::pt(1.0), c_term = Ival::pt(1.0);
    for (int k = 1; k <= 7; ++k) {
        c_term = -(c_term * u2) / Ival::pt(static_cast<double>((2 * k - 1) * (2 * k)));
        c_sum = c_sum + c_term;
    }
    double rem_c = 1.0;
    for (int m = 1; m <= 16; ++m) rem_c = mul_up(rem_c, div_up(uh, static_cast<double>(m)));
    c_out = {std::max(-1.0, sub_dn(c_sum.lo, rem_c)), std::min(1.0, add_up(c_sum.hi, rem_c))};

    Ival s_sum = u, s_term = u;
    for (int k = 1; k <= 7; ++k) {
        s_term = -(s_term * u2) / Ival::pt(static_cast<double>((2 * k) * (2 * k + 1)));
        s_sum = s_sum + s_term;
    }
    double rem_s = mul_up(rem_c, div_up(uh, 17.0));
    s_out = {std::max(-1.0, sub_dn(s_sum.lo, rem_s)), std::min(1.0, add_up(s_sum.hi, rem_s))};
}

inline void ival_sincos_0_pi(const Ival& th, Ival& sin_out, Ival& cos_out) {
    auto eval_pt = [](double t, Ival& sp, Ival& cp) {
        Ival pi2 = 0.5 * PI_IVAL;
        if (t <= 0.7853981633974483) {
            sin_cos_reduced(Ival::pt(t), sp, cp);
        } else if (t <= 1.5707963267948966) {
            sin_cos_reduced(pi2 - Ival::pt(t), cp, sp);
        } else if (t <= 2.356194490192345) {
            Ival su, cu;
            sin_cos_reduced(Ival::pt(t) - pi2, su, cu);
            sp = cu; cp = -su;
        } else {
            Ival su, cu;
            sin_cos_reduced(ival_max(Ival::pt(0.0), PI_IVAL - Ival::pt(t)), su, cu);
            sp = su; cp = -cu;
        }
    };
    Ival s_lo, c_lo, s_hi, c_hi;
    eval_pt(th.lo, s_lo, c_lo);
    eval_pt(th.hi, s_hi, c_hi);
    cos_out = {std::max(-1.0, c_hi.lo), std::min(1.0, c_lo.hi)};
    Ival pi2 = 0.5 * PI_IVAL;
    double slo = std::max(0.0, std::min(s_lo.lo, s_hi.lo));
    double shi = std::min(1.0, std::max(s_lo.hi, s_hi.hi));
    if (th.lo <= pi2.hi && th.hi >= pi2.lo) shi = 1.0;
    sin_out = {slo, shi};
}

inline double taylor_rad(const Ival& v, double m) {
    return std::max(sub_up(m, v.lo), sub_up(v.hi, m));
}
inline void param_mid_rad(double lo, double hi, double& m, double& h) {
    m = mul_up(0.5, add_up(lo, hi));
    h = std::max(sub_up(m, lo), sub_up(hi, m));
}
inline void sp_iv(const Ival& iv, double& m, double& r_acc) {
    m = iv.mid();
    r_acc = add_up(r_acc, std::max(sub_up(iv.hi, m), sub_up(m, iv.lo)));
}

// ==================== AFF3, AFF2, JET1D, POLY3Q ALGEBRA ====================
struct Aff3 {
    double c0, c1, c2, c3, rad;
    static Aff3 cst(const Ival& v) {
        double m = v.mid();
        return {m, 0.0, 0.0, 0.0, std::max(sub_up(v.hi, m), sub_up(m, v.lo))};
    }
    static Aff3 var1(const Ival& v) {
        double m_lo = mul_dn(0.5, add_dn(v.lo, v.hi)), m_hi = mul_up(0.5, add_up(v.lo, v.hi));
        double h_lo = mul_dn(0.5, sub_dn(v.hi, v.lo)), h_hi = mul_up(0.5, sub_up(v.hi, v.lo));
        return {m_hi, h_hi, 0.0, 0.0, std::max(0.0, add_up(sub_up(m_hi, m_lo), sub_up(h_hi, h_lo)))};
    }
    static Aff3 var2(const Ival& v) {
        double m_lo = mul_dn(0.5, add_dn(v.lo, v.hi)), m_hi = mul_up(0.5, add_up(v.lo, v.hi));
        double h_lo = mul_dn(0.5, sub_dn(v.hi, v.lo)), h_hi = mul_up(0.5, sub_up(v.hi, v.lo));
        return {m_hi, 0.0, h_hi, 0.0, std::max(0.0, add_up(sub_up(m_hi, m_lo), sub_up(h_hi, h_lo)))};
    }
    static Aff3 var3(const Ival& v) {
        double m, h; param_mid_rad(v.lo, v.hi, m, h);
        return {m, 0.0, 0.0, h, 0.0};
    }
    double l1_lin() const { return add_up(add_up(std::fabs(c1), std::fabs(c2)), std::fabs(c3)); }
    Ival bounds() const {
        double sp = add_up(l1_lin(), rad);
        return {sub_dn(c0, sp), add_up(c0, sp)};
    }
};

inline Aff3 aff_add(const Aff3& a, const Aff3& b) {
    Aff3 o{0, 0, 0, 0, add_up(a.rad, b.rad)};
    sp_iv(Ival::pt(a.c0) + Ival::pt(b.c0), o.c0, o.rad);
    sp_iv(Ival::pt(a.c1) + Ival::pt(b.c1), o.c1, o.rad);
    sp_iv(Ival::pt(a.c2) + Ival::pt(b.c2), o.c2, o.rad);
    sp_iv(Ival::pt(a.c3) + Ival::pt(b.c3), o.c3, o.rad);
    return o;
}
inline Aff3 aff_sub(const Aff3& a, const Aff3& b) { return aff_add(a, {-b.c0, -b.c1, -b.c2, -b.c3, b.rad}); }
inline Aff3 aff_scale(const Ival& k, const Aff3& a) {
    Aff3 o{0, 0, 0, 0, mul_up(ival_abs(k).hi, a.rad)};
    sp_iv(k * Ival::pt(a.c0), o.c0, o.rad);
    sp_iv(k * Ival::pt(a.c1), o.c1, o.rad);
    sp_iv(k * Ival::pt(a.c2), o.c2, o.rad);
    sp_iv(k * Ival::pt(a.c3), o.c3, o.rad);
    return o;
}
inline Aff3 aff_mul(const Aff3& a, const Aff3& b) {
    double la = a.l1_lin(), lb = b.l1_lin();
    double r = mul_up(add_up(la, a.rad), add_up(lb, b.rad));
    r = add_up(r, add_up(mul_up(std::fabs(a.c0), b.rad), mul_up(std::fabs(b.c0), a.rad)));
    Aff3 o{0, 0, 0, 0, r};
    sp_iv(Ival::pt(a.c0) * Ival::pt(b.c0), o.c0, o.rad);
    sp_iv(Ival::pt(a.c0) * Ival::pt(b.c1) + Ival::pt(a.c1) * Ival::pt(b.c0), o.c1, o.rad);
    sp_iv(Ival::pt(a.c0) * Ival::pt(b.c2) + Ival::pt(a.c2) * Ival::pt(b.c0), o.c2, o.rad);
    sp_iv(Ival::pt(a.c0) * Ival::pt(b.c3) + Ival::pt(a.c3) * Ival::pt(b.c0), o.c3, o.rad);
    return o;
}
inline Aff3 aff_sqrt(const Aff3& q, double q_lo) {
    if (q_lo <= 0.0 || q.c0 <= 0.0) { std::fprintf(stderr, "FATAL: aff_sqrt q_lo=%g\n", q_lo); std::exit(2); }
    Ival q0 = Ival::pt(q.c0), sq0 = ival_sqrt(q0), sl = Ival::pt(0.5) / sq0;
    Aff3 res = aff_add(Aff3::cst(sq0), aff_scale(sl, {0.0, q.c1, q.c2, q.c3, q.rad}));
    double dq_max = add_up(q.l1_lin(), q.rad);
    res.rad = add_up(res.rad, div_up(mul_up(dq_max, dq_max), mul_dn(8.0, mul_dn(q_lo, sqrt_dn(q_lo)))));
    return res;
}
inline Aff3 aff_inv(const Aff3& b, double b_lo) {
    if (b_lo <= 0.0 || b.c0 <= 0.0) { std::fprintf(stderr, "FATAL: aff_inv b_lo=%g\n", b_lo); std::exit(2); }
    Ival b0 = Ival::pt(b.c0), inv0 = Ival::pt(1.0) / b0, sl = -(inv0 * inv0);
    Aff3 res = aff_add(Aff3::cst(inv0), aff_scale(sl, {0.0, b.c1, b.c2, b.c3, b.rad}));
    double db_max = add_up(b.l1_lin(), b.rad);
    res.rad = add_up(res.rad, div_up(mul_up(db_max, db_max), mul_dn(b_lo, mul_dn(b_lo, b_lo))));
    return res;
}
inline void aff_sincos_theta(const Ival& th_iv, Aff3& sin_a, Aff3& cos_a) {
    double tm = th_iv.mid();
    Ival s0, c0;
    ival_sincos_0_pi(Ival::pt(tm), s0, c0);
    Aff3 dth = aff_sub(Aff3::var2(th_iv), Aff3::cst(Ival::pt(tm)));
    double hth = taylor_rad(th_iv, tm);
    double rem2 = mul_up(0.5, mul_up(hth, hth));
    sin_a = aff_add(Aff3::cst(s0), aff_scale(c0, dth));
    sin_a.rad = add_up(sin_a.rad, rem2);
    cos_a = aff_sub(Aff3::cst(c0), aff_scale(s0, dth));
    cos_a.rad = add_up(cos_a.rad, rem2);
}

inline Aff3 aff_bilinear_int_e1e2(const Aff3& w, const Aff3& f) {
    Ival w0 = Ival::pt(w.c0), w1 = Ival::pt(w.c1);
    Ival f0 = Ival::pt(f.c0), f1 = Ival::pt(f.c1), f3 = Ival::pt(f.c3);
    Ival p0 = w0 * f0 + (w1 * f1) / Ival::pt(3.0), p3 = w0 * f3;
    double m0 = p0.mid(), m3 = p3.mid();
    double Mw = add_up(std::fabs(w.c0), std::fabs(w.c1));
    double Mf = add_up(std::fabs(f.c0), f.l1_lin());
    double r = add_up(add_up(mul_up(Mw, f.rad), mul_up(Mf, w.rad)), mul_up(w.rad, f.rad));
    r = add_up(r, std::max(sub_up(p0.hi, m0), sub_up(m0, p0.lo)));
    r = add_up(r, std::max(sub_up(p3.hi, m3), sub_up(m3, p3.lo)));
    return {m0, 0.0, 0.0, m3, r};
}
inline Aff3 aff_trilinear_int_e1e2(const Aff3& w, const Aff3& t, const Aff3& f) {
    Ival w0 = Ival::pt(w.c0), w1 = Ival::pt(w.c1);
    Ival t0 = Ival::pt(t.c0), t2 = Ival::pt(t.c2);
    Ival f0 = Ival::pt(f.c0), f1 = Ival::pt(f.c1), f2 = Ival::pt(f.c2), f3 = Ival::pt(f.c3);
    Ival wt0 = w0 * t0;
    Ival p0 = wt0 * f0 + (w1 * t0 * f1 + w0 * t2 * f2) / Ival::pt(3.0);
    Ival p3 = wt0 * f3;
    double m0 = p0.mid(), m3 = p3.mid();
    double Mw = add_up(std::fabs(w.c0), std::fabs(w.c1));
    double Mt = add_up(std::fabs(t.c0), std::fabs(t.c2));
    double Mf = add_up(std::fabs(f.c0), f.l1_lin());
    double r_wt = add_up(add_up(mul_up(Mw, t.rad), mul_up(Mt, w.rad)), mul_up(w.rad, t.rad));
    double MwMt = mul_up(Mw, Mt);
    double r = add_up(add_up(mul_up(MwMt, f.rad), mul_up(Mf, r_wt)), mul_up(r_wt, f.rad));
    r = add_up(r, std::max(sub_up(p0.hi, m0), sub_up(m0, p0.lo)));
    r = add_up(r, std::max(sub_up(p3.hi, m3), sub_up(m3, p3.lo)));
    return {m0, 0.0, 0.0, m3, r};
}

struct Aff2 {
    double c0, c1, c2, rad;
    static Aff2 cst(const Ival& v) {
        double m = v.mid();
        return {m, 0.0, 0.0, std::max(sub_up(v.hi, m), sub_up(m, v.lo))};
    }
    static Aff2 var1(const Ival& v) {
        double m_lo = mul_dn(0.5, add_dn(v.lo, v.hi)), m_hi = mul_up(0.5, add_up(v.lo, v.hi));
        double h_lo = mul_dn(0.5, sub_dn(v.hi, v.lo)), h_hi = mul_up(0.5, sub_up(v.hi, v.lo));
        return {m_hi, h_hi, 0.0, std::max(0.0, add_up(sub_up(m_hi, m_lo), sub_up(h_hi, h_lo)))};
    }
    double l1() const { return add_up(std::fabs(c1), std::fabs(c2)); }
    double max_dev() const { return add_up(l1(), rad); }
    Ival bounds() const { double d = max_dev(); return {sub_dn(c0, d), add_up(c0, d)}; }
    Ival integral() const { return {sub_dn(c0, rad), add_up(c0, rad)}; }
};
inline Aff2 operator+(const Aff2& a, const Aff2& b) {
    Aff2 o{0, 0, 0, add_up(a.rad, b.rad)};
    sp_iv(Ival::pt(a.c0) + Ival::pt(b.c0), o.c0, o.rad);
    sp_iv(Ival::pt(a.c1) + Ival::pt(b.c1), o.c1, o.rad);
    sp_iv(Ival::pt(a.c2) + Ival::pt(b.c2), o.c2, o.rad);
    return o;
}
inline Aff2 operator-(const Aff2& a, const Aff2& b) { return a + Aff2{-b.c0, -b.c1, -b.c2, b.rad}; }
inline Aff2 operator-(const Aff2& a) { return {-a.c0, -a.c1, -a.c2, a.rad}; }
inline Aff2 operator*(const Aff2& a, const Aff2& b) {
    double da = a.max_dev(), db = b.max_dev();
    Aff2 o{0, 0, 0, add_up(mul_up(da, db), add_up(mul_up(std::fabs(a.c0), b.rad), mul_up(std::fabs(b.c0), a.rad)))};
    sp_iv(Ival::pt(a.c0) * Ival::pt(b.c0), o.c0, o.rad);
    sp_iv(Ival::pt(a.c0) * Ival::pt(b.c1) + Ival::pt(a.c1) * Ival::pt(b.c0), o.c1, o.rad);
    sp_iv(Ival::pt(a.c0) * Ival::pt(b.c2) + Ival::pt(a.c2) * Ival::pt(b.c0), o.c2, o.rad);
    return o;
}
inline Aff2 a2_inv(const Aff2& b, double b_lo_hint) {
    double dom_lo = std::min(std::max(b_lo_hint, b.bounds().lo), b.c0);
    if (dom_lo <= 0.0) { std::fprintf(stderr, "FATAL: a2_inv dom_lo=%g\n", dom_lo); std::exit(2); }
    Ival b0 = Ival::pt(b.c0), inv0 = Ival::pt(1.0) / b0, sl = -(inv0 * inv0);
    double d = b.max_dev(), rem = div_up(mul_up(d, d), mul_dn(dom_lo, mul_dn(dom_lo, dom_lo)));
    Aff2 o{0, 0, 0, add_up(mul_up(ival_abs(sl).hi, b.rad), rem)};
    sp_iv(inv0, o.c0, o.rad); sp_iv(sl * Ival::pt(b.c1), o.c1, o.rad); sp_iv(sl * Ival::pt(b.c2), o.c2, o.rad);
    return o;
}
inline Aff2 a2_sqrt(const Aff2& s, double s_lo_hint) {
    double dom_lo = std::min(std::max(s_lo_hint, s.bounds().lo), s.c0);
    if (dom_lo <= 0.0) { std::fprintf(stderr, "FATAL: a2_sqrt dom_lo=%g\n", dom_lo); std::exit(2); }
    Ival s0 = Ival::pt(s.c0), sq0 = ival_sqrt(s0), sl = Ival::pt(0.5) / sq0;
    double d = s.max_dev(), rem = div_up(mul_up(d, d), mul_dn(8.0, mul_dn(dom_lo, sqrt_dn(dom_lo))));
    Aff2 o{0, 0, 0, add_up(mul_up(ival_abs(sl).hi, s.rad), rem)};
    sp_iv(sq0, o.c0, o.rad); sp_iv(sl * Ival::pt(s.c1), o.c1, o.rad); sp_iv(sl * Ival::pt(s.c2), o.c2, o.rad);
    return o;
}
inline Aff2 a2_exp_neg(const Aff2& t, double t_lo_hint) {
    double dom_lo = std::min(std::max(t_lo_hint, t.bounds().lo), t.c0);
    Ival e0 = ival_exp(-Ival::pt(t.c0)), sl = -e0;
    double d = t.max_dev(), emax = ival_exp(-Ival::pt(dom_lo)).hi;
    Aff2 o{0, 0, 0, add_up(mul_up(ival_abs(sl).hi, t.rad), mul_up(0.5, mul_up(emax, mul_up(d, d))))};
    sp_iv(e0, o.c0, o.rad); sp_iv(sl * Ival::pt(t.c1), o.c1, o.rad); sp_iv(sl * Ival::pt(t.c2), o.c2, o.rad);
    return o;
}

template <typename S, int D>
struct Jet1D {
    std::array<S, D + 1> c{};
    static Jet1D cst(const S& v) { Jet1D o{}; o.c[0] = v; return o; }
    static Jet1D var(const S& v, const S& one) { Jet1D o{}; o.c[0] = v; o.c[1] = one; return o; }
};
template <typename S, int D>
inline Jet1D<S, D> operator+(const Jet1D<S, D>& a, const Jet1D<S, D>& b) {
    Jet1D<S, D> o{}; for (int k = 0; k <= D; ++k) o.c[k] = a.c[k] + b.c[k]; return o;
}
template <typename S, int D>
inline Jet1D<S, D> operator-(const Jet1D<S, D>& a, const Jet1D<S, D>& b) {
    Jet1D<S, D> o{}; for (int k = 0; k <= D; ++k) o.c[k] = a.c[k] - b.c[k]; return o;
}
template <typename S, int D>
inline Jet1D<S, D> operator*(const Jet1D<S, D>& a, const Jet1D<S, D>& b) {
    Jet1D<S, D> o{};
    for (int k = 0; k <= D; ++k) {
        S s = a.c[0] * b.c[k];
        for (int j = 1; j <= k; ++j) s = s + a.c[j] * b.c[k - j];
        o.c[k] = s;
    }
    return o;
}
inline Jet1D<Aff2, 3> j3a_inv(const Jet1D<Aff2, 3>& b, double blo) {
    Jet1D<Aff2, 3> o{}; o.c[0] = a2_inv(b.c[0], blo);
    for (int k = 1; k <= 3; ++k) {
        Aff2 s = b.c[1] * o.c[k - 1];
        for (int j = 2; j <= k; ++j) s = s + b.c[j] * o.c[k - j];
        o.c[k] = -(s * o.c[0]);
    }
    return o;
}
inline Jet1D<Aff2, 3> j3a_sqrt(const Jet1D<Aff2, 3>& a, double slo) {
    Jet1D<Aff2, 3> o{}; o.c[0] = a2_sqrt(a.c[0], slo);
    Aff2 inv2 = Aff2::cst(Ival::pt(0.5)) * a2_inv(o.c[0], sqrt_dn(slo));
    for (int k = 1; k <= 3; ++k) {
        Aff2 s = a.c[k];
        for (int j = 1; j < k; ++j) s = s - o.c[j] * o.c[k - j];
        o.c[k] = s * inv2;
    }
    return o;
}
inline Jet1D<Aff2, 3> j3a_exp_neg(const Jet1D<Aff2, 3>& a, double tlo) {
    Jet1D<Aff2, 3> o{}; o.c[0] = a2_exp_neg(a.c[0], tlo);
    for (int k = 1; k <= 3; ++k) {
        Aff2 s = a.c[1] * o.c[k - 1];
        for (int j = 2; j <= k; ++j) s = s + Aff2::cst(Ival::pt(static_cast<double>(j))) * a.c[j] * o.c[k - j];
        o.c[k] = -(s * Aff2::cst(Ival::pt(1.0) / Ival::pt(static_cast<double>(k))));
    }
    return o;
}
template<int D>
inline Jet1D<Ival, D> jdi_sqrt(const Jet1D<Ival, D>& a) {
    Jet1D<Ival, D> o{}; o.c[0] = ival_sqrt(a.c[0]);
    Ival inv2 = Ival::pt(0.5) / o.c[0];
    for (int k = 1; k <= D; ++k) {
        Ival s = a.c[k]; for (int j = 1; j < k; ++j) s = s - o.c[j] * o.c[k - j];
        o.c[k] = s * inv2;
    }
    return o;
}
template<int D>
inline Jet1D<Ival, D> jdi_exp_neg(const Jet1D<Ival, D>& a) {
    Jet1D<Ival, D> o{}; o.c[0] = ival_exp(-a.c[0]);
    for (int k = 1; k <= D; ++k) {
        Ival s{0, 0}; for (int j = 1; j <= k; ++j) s = s + Ival::pt(static_cast<double>(j)) * a.c[j] * o.c[k - j];
        o.c[k] = -(s / Ival::pt(static_cast<double>(k)));
    }
    return o;
}
inline Jet1D<Ival, 5> j5i_inv(const Jet1D<Ival, 5>& b) {
    Jet1D<Ival, 5> o{}; o.c[0] = Ival::pt(1.0) / b.c[0];
    for (int k = 1; k <= 5; ++k) {
        Ival s{0, 0}; for (int j = 1; j <= k; ++j) s = s + b.c[j] * o.c[k - j];
        o.c[k] = -(s * o.c[0]);
    }
    return o;
}
inline Jet1D<Ival, 5> j5i_sqrt(const Jet1D<Ival, 5>& a) { return jdi_sqrt<5>(a); }
inline Jet1D<Ival, 5> j5i_exp_neg(const Jet1D<Ival, 5>& a) { return jdi_exp_neg<5>(a); }

inline void sincos_j6_0_pi(const Ival& x, Jet1D<Ival, 6>& sj, Jet1D<Ival, 6>& cj) {
    ival_sincos_0_pi(x, sj.c[0], cj.c[0]);
    for (int k = 1; k <= 6; ++k) {
        Ival inv_k = Ival::pt(1.0) / Ival::pt(static_cast<double>(k));
        sj.c[k] = cj.c[k - 1] * inv_k;
        cj.c[k] = -(sj.c[k - 1] * inv_k);
    }
}

// 3x3 Polar Gauss-Legendre + Jet<6> Peano Remainder Engine for 10^{-9} scalar psi(s_m) enclosures:
struct GL3PsiEngine {
    static constexpr int BASE_R = 48, BASE_T = 24, MAX_D = 7;
    double R_max = 7.5;
    Ival four_over_pi, sqrt35, w_gl[3], c16_175;
    struct RNode {
        Ival rm, dr, dr7, rbox, rq[3], Tq[3], w_rad_q[3];
        Jet1D<Ival, 6> r_j6, r2_j6, w_j6;
    };
    struct TNode {
        Ival tm, dt, dt7, cbox, sbox, cq[3], sq_v[3];
        Jet1D<Ival, 6> c_j6, s_j6;
    };
    std::array<std::vector<RNode>, MAX_D + 1> rtree;
    std::array<std::vector<TNode>, MAX_D + 1> ttree;
    TNode t_strip;

    void init() {
        four_over_pi = Ival::pt(4.0) / PI_IVAL;
        sqrt35 = ival_sqrt(Ival::from_rat(3, 5));
        w_gl[0] = Ival::from_rat(5, 9); w_gl[1] = Ival::from_rat(8, 9); w_gl[2] = Ival::from_rat(5, 9);
        c16_175 = Ival::from_rat(16, 175);
        double pi_lo = PI_IVAL.lo;
        for (int d = 0; d <= MAX_D; ++d) {
            int nr = BASE_R << d;
            double hr = R_max / nr;
            rtree[d].resize(nr);
            for (int i = 0; i < nr; ++i) {
                auto& p = rtree[d][i];
                double r0 = i * hr, r1 = (i + 1) * hr;
                p.rm = Ival::pt(0.5) * (Ival::pt(r0) + Ival::pt(r1));
                p.dr = Ival::pt(0.5) * (Ival::pt(r1) - Ival::pt(r0));
                Ival dr2 = ival_sqr(p.dr);
                p.dr7 = p.dr * dr2 * ival_sqr(dr2);
                p.rbox = {r0, r1};
                p.rq[0] = p.rm - p.dr * sqrt35; p.rq[0].lo = std::max(0.0, p.rq[0].lo);
                p.rq[1] = p.rm;
                p.rq[2] = p.rm + p.dr * sqrt35;
                for (int q = 0; q < 3; ++q) {
                    p.Tq[q] = ival_sqr(p.rq[q]);
                    p.w_rad_q[q] = p.rq[q] * ival_exp(-p.Tq[q]);
                }
                p.r_j6 = Jet1D<Ival, 6>::var(p.rbox, {1.0, 1.0});
                p.r2_j6 = p.r_j6 * p.r_j6;
                p.w_j6 = p.r_j6 * jdi_exp_neg<6>(p.r2_j6);
            }
            int nt = BASE_T << d;
            double ht = pi_lo / nt;
            ttree[d].resize(nt);
            for (int j = 0; j < nt; ++j) {
                auto& p = ttree[d][j];
                double t0 = j * ht, t1 = (j == nt - 1) ? pi_lo : ((j + 1) * ht);
                p.tm = Ival::pt(0.5) * (Ival::pt(t0) + Ival::pt(t1));
                p.dt = Ival::pt(0.5) * (Ival::pt(t1) - Ival::pt(t0));
                p.dt.lo = std::max(0.0, p.dt.lo);
                Ival dt2 = ival_sqr(p.dt);
                p.dt7 = p.dt * dt2 * ival_sqr(dt2);
                sincos_j6_0_pi({t0, t1}, p.s_j6, p.c_j6);
                p.cbox = p.c_j6.c[0]; p.sbox = p.s_j6.c[0];
                Ival tq[3] = {p.tm - p.dt * sqrt35, p.tm, p.tm + p.dt * sqrt35};
                tq[0].lo = std::max(0.0, tq[0].lo);
                for (int q = 0; q < 3; ++q) ival_sincos_0_pi(tq[q], p.sq_v[q], p.cq[q]);
            }
        }
        double strip_dt_hi = std::max(0.0, mul_up(0.5, sub_up(PI_IVAL.hi, pi_lo)));
        t_strip.dt = {0.0, strip_dt_hi};
        ival_sincos_0_pi({pi_lo, PI_IVAL.hi}, t_strip.sbox, t_strip.cbox);
    }

    void eval_cell_batch(
        const Ival& c0, const Ival& c1, const Ival& c2, const Ival& a0, const Ival& a2C, const Ival& a2S,
        const Ival& s_iv, const double* s_pts, size_t n_pts, Ival* out_acc, int d, int ir, int jt, double tol_cell
    ) const {
        using J6 = Jet1D<Ival, 6>;
        const auto& rp = rtree[d][ir];
        const auto& tp = ttree[d][jt];
        Ival area4 = Ival::pt(4.0) * rp.dr * tp.dt;
        Ival Tbox = ival_sqr(rp.rbox);
        Ival Pbox = rp.rbox * (c0 + c1 * Tbox + c2 * ival_sqr(Tbox));
        Ival Up_b = a0 + a2C * Tbox, Um_b = a0 + a2S * Tbox;
        Ival Abox = s_iv * Up_b, Bbox = s_iv * Um_b;
        Ival Wbox = ival_sqr(Pbox + Abox * tp.cbox) + ival_sqr(Bbox * tp.sbox);

        bool ok_gl = false;
        Ival peano_rem{0.0, 0.0};
        if (Wbox.lo > 1e-4 * Wbox.hi && Wbox.lo > 1e-12) {
            J6 Pj = rp.r_j6 * (J6::cst(c0) + J6::cst(c1) * rp.r2_j6 + J6::cst(c2) * (rp.r2_j6 * rp.r2_j6));
            J6 Uj = Pj + J6::cst(s_iv * tp.cbox) * (J6::cst(a0) + J6::cst(a2C) * rp.r2_j6);
            J6 Vj = J6::cst(s_iv * tp.sbox) * (J6::cst(a0) + J6::cst(a2S) * rp.r2_j6);
            J6 Wr = Uj * Uj + Vj * Vj;
            J6 Ut = J6::cst(Pbox) + J6::cst(Abox) * tp.c_j6;
            J6 Vt = J6::cst(Bbox) * tp.s_j6;
            J6 Wt = Ut * Ut + Vt * Vt;
            if (Wr.c[0].lo > 0.0 && Wt.c[0].lo > 0.0) {
                J6 Fr = rp.w_j6 * jdi_sqrt<6>(Wr);
                J6 Ft = J6::cst(rp.w_j6.c[0]) * jdi_sqrt<6>(Wt);
                peano_rem = c16_175 * rp.dr7 * tp.dt * Fr.c[6] + c16_175 * rp.dr * tp.dt7 * Ft.c[6];
                if (peano_rem.width() <= tol_cell) ok_gl = true;
            }
        }
        if (!ok_gl && d < MAX_D && (area4 * rp.w_j6.c[0] * ival_sqrt(Wbox)).width() > tol_cell) {
            eval_cell_batch(c0, c1, c2, a0, a2C, a2S, s_iv, s_pts, n_pts, out_acc, d + 1, 2*ir,   2*jt,   tol_cell);
            eval_cell_batch(c0, c1, c2, a0, a2C, a2S, s_iv, s_pts, n_pts, out_acc, d + 1, 2*ir+1, 2*jt,   tol_cell);
            eval_cell_batch(c0, c1, c2, a0, a2C, a2S, s_iv, s_pts, n_pts, out_acc, d + 1, 2*ir,   2*jt+1, tol_cell);
            eval_cell_batch(c0, c1, c2, a0, a2C, a2S, s_iv, s_pts, n_pts, out_acc, d + 1, 2*ir+1, 2*jt+1, tol_cell);
            return;
        }
        if (ok_gl) {
            Ival P9[9], Ac9[9], Bs9[9], wt9[9];
            Ival area_scale = rp.dr * tp.dt;
            int idx9 = 0;
            for (int qr = 0; qr < 3; ++qr) {
                Ival Tq = rp.Tq[qr];
                Ival Pq = rp.rq[qr] * (c0 + c1 * Tq + c2 * ival_sqr(Tq));
                Ival Up_q = a0 + a2C * Tq, Um_q = a0 + a2S * Tq;
                Ival wr = area_scale * w_gl[qr] * rp.w_rad_q[qr];
                for (int qt = 0; qt < 3; ++qt) {
                    P9[idx9] = Pq; Ac9[idx9] = Up_q * tp.cq[qt]; Bs9[idx9] = Um_q * tp.sq_v[qt]; wt9[idx9] = wr * w_gl[qt];
                    ++idx9;
                }
            }
            for (size_t k = 0; k < n_pts; ++k) {
                Ival sk = Ival::pt(s_pts[k]), gl_k{0.0, 0.0};
                for (int m = 0; m < 9; ++m) gl_k = gl_k + wt9[m] * ival_sqrt(ival_sqr(P9[m] + sk * Ac9[m]) + ival_sqr(sk * Bs9[m]));
                out_acc[k] = out_acc[k] + (gl_k + peano_rem);
            }
        } else {
            Ival w_area = area4 * rp.w_j6.c[0];
            Ival Up_c = Up_b * tp.cbox, Um_s = Um_b * tp.sbox;
            for (size_t k = 0; k < n_pts; ++k) {
                Ival sk = Ival::pt(s_pts[k]);
                out_acc[k] = out_acc[k] + w_area * ival_sqrt(ival_sqr(Pbox + sk * Up_c) + ival_sqr(sk * Um_s));
            }
        }
    }

    void eval_psi_batch(
        const Ival& c0, const Ival& c1, const Ival& c2, const Ival& a0, const Ival& a2C, const Ival& a2S,
        const Ival& bA_iv, const Ival& bB_s2, const std::vector<double>& s_pts, size_t i_beg, size_t i_end,
        std::vector<Ival>& out, double tol_cell
    ) const {
        if (i_beg >= i_end) return;
        Ival s_iv{s_pts[i_beg], s_pts[i_end - 1]};
        size_t n_pts = i_end - i_beg;
        std::vector<Ival> acc(n_pts, {0.0, 0.0});
        for (int ir = 0; ir < BASE_R; ++ir) {
            const auto& rp = rtree[0][ir];
            Ival Tbox = ival_sqr(rp.rbox);
            Ival Pbox = rp.rbox * (c0 + c1 * Tbox + c2 * ival_sqr(Tbox));
            Ival Up_c = (a0 + a2C * Tbox) * t_strip.cbox, Um_s = (a0 + a2S * Tbox) * t_strip.sbox;
            Ival w_area_hi = Ival::pt(4.0) * rp.dr * t_strip.dt * rp.w_j6.c[0];
            for (size_t k = 0; k < n_pts; ++k) {
                Ival sk = Ival::pt(s_pts[i_beg + k]);
                Ival strip_val = w_area_hi * ival_sqrt(ival_sqr(Pbox + sk * Up_c) + ival_sqr(sk * Um_s));
                acc[k] = acc[k] + Ival{0.0, std::max(0.0, strip_val.hi)};
            }
            for (int jt = 0; jt < BASE_T; ++jt)
                eval_cell_batch(c0, c1, c2, a0, a2C, a2S, s_iv, &s_pts[i_beg], n_pts, acc.data(), 0, ir, jt, tol_cell);
        }
        Ival T0 = ival_sqr(Ival::pt(R_max)), eT0 = ival_exp(-T0);
        Ival g0{1.0, 1.0}, g1 = T0 + Ival::pt(1.0), g2 = ival_sqr(T0) + Ival::pt(2.0) * T0 + Ival::pt(2.0);
        Ival g3 = T0 * ival_sqr(T0) + Ival::pt(3.0) * ival_sqr(T0) + Ival::pt(6.0) * T0 + Ival::pt(6.0);
        Ival base_tail = ival_abs(c0) * g1 + ival_abs(c1) * g2 + ival_abs(c2) * g3;
        Ival s_tail_coef = ival_abs(a0) * g0 + (ival_abs(bA_iv) + ival_abs(bB_s2)) * g1;
        for (size_t k = 0; k < n_pts; ++k) {
            Ival tail_hi = Ival::pt(2.0) * eT0 * (base_tail + Ival::pt(s_pts[i_beg + k]) * s_tail_coef);
            out[i_beg + k] = four_over_pi * acc[k] + Ival{0.0, tail_hi.hi};
        }
    }
};
static GL3PsiEngine GL3_PSI;

struct Poly3Q {
    double c0, c1, c2, c3, c11, c12, c13, c22, c23, c33, rad;
    static Poly3Q cst(const Ival& v) {
        double m = v.mid();
        return {m, 0,0,0, 0,0,0,0,0,0, std::max(sub_up(v.hi, m), sub_up(m, v.lo))};
    }
    static Poly3Q var1(const Ival& v) {
        double m_lo = mul_dn(0.5, add_dn(v.lo, v.hi)), m_hi = mul_up(0.5, add_up(v.lo, v.hi));
        double h_lo = mul_dn(0.5, sub_dn(v.hi, v.lo)), h_hi = mul_up(0.5, sub_up(v.hi, v.lo));
        return {m_hi, h_hi,0,0, 0,0,0,0,0,0, std::max(0.0, add_up(sub_up(m_hi, m_lo), sub_up(h_hi, h_lo)))};
    }
    static Poly3Q var3(const Ival& v) {
        double m, h; param_mid_rad(v.lo, v.hi, m, h);
        return {m, 0,0,h, 0,0,0,0,0,0, 0.0};
    }
    double l1_lin() const { return add_up(add_up(std::fabs(c1), std::fabs(c2)), std::fabs(c3)); }
    double l1_quad() const {
        return add_up(add_up(add_up(std::fabs(c11), std::fabs(c12)), std::fabs(c13)),
                      add_up(add_up(std::fabs(c22), std::fabs(c23)), std::fabs(c33)));
    }
    double max_dev() const { return add_up(add_up(l1_lin(), l1_quad()), rad); }
};
inline Ival pt_add(double a, double b) { return {add_dn(a, b), add_up(a, b)}; }
inline Ival pt_mul(double a, double b) { return {mul_dn(a, b), mul_up(a, b)}; }
inline Poly3Q p3_add(const Poly3Q& a, const Poly3Q& b) {
    Poly3Q o{}; o.rad = add_up(a.rad, b.rad);
    sp_iv(pt_add(a.c0, b.c0), o.c0, o.rad); sp_iv(pt_add(a.c1, b.c1), o.c1, o.rad);
    sp_iv(pt_add(a.c2, b.c2), o.c2, o.rad); sp_iv(pt_add(a.c3, b.c3), o.c3, o.rad);
    sp_iv(pt_add(a.c11, b.c11), o.c11, o.rad); sp_iv(pt_add(a.c12, b.c12), o.c12, o.rad);
    sp_iv(pt_add(a.c13, b.c13), o.c13, o.rad); sp_iv(pt_add(a.c22, b.c22), o.c22, o.rad);
    sp_iv(pt_add(a.c23, b.c23), o.c23, o.rad); sp_iv(pt_add(a.c33, b.c33), o.c33, o.rad);
    return o;
}
inline Poly3Q p3_sub(const Poly3Q& a, const Poly3Q& b) {
    return p3_add(a, {-b.c0, -b.c1, -b.c2, -b.c3, -b.c11, -b.c12, -b.c13, -b.c22, -b.c23, -b.c33, b.rad});
}
inline Poly3Q p3_scale(const Ival& k, const Poly3Q& a) {
    Poly3Q o{}; o.rad = mul_up(ival_abs(k).hi, a.rad);
    auto ks = [&](double v) -> Ival {
        return (v >= 0.0) ? Ival{mul_dn(k.lo, v), mul_up(k.hi, v)} : Ival{mul_dn(k.hi, v), mul_up(k.lo, v)};
    };
    sp_iv(ks(a.c0), o.c0, o.rad); sp_iv(ks(a.c1), o.c1, o.rad); sp_iv(ks(a.c2), o.c2, o.rad); sp_iv(ks(a.c3), o.c3, o.rad);
    sp_iv(ks(a.c11), o.c11, o.rad); sp_iv(ks(a.c12), o.c12, o.rad); sp_iv(ks(a.c13), o.c13, o.rad);
    sp_iv(ks(a.c22), o.c22, o.rad); sp_iv(ks(a.c23), o.c23, o.rad); sp_iv(ks(a.c33), o.c33, o.rad);
    return o;
}
inline Poly3Q p3_mul(const Poly3Q& a, const Poly3Q& b) {
    double la = a.l1_lin(), qa = a.l1_quad(), lb = b.l1_lin(), qb = b.l1_quad();
    double rem = add_up(add_up(mul_up(la, qb), mul_up(qa, lb)), mul_up(qa, qb));
    rem = add_up(rem, mul_up(add_up(std::fabs(a.c0), add_up(la, qa)), b.rad));
    rem = add_up(rem, mul_up(add_up(std::fabs(b.c0), add_up(lb, qb)), a.rad));
    rem = add_up(rem, mul_up(a.rad, b.rad));
    Poly3Q o{}; o.rad = rem;
    sp_iv(pt_mul(a.c0, b.c0), o.c0, o.rad);
    sp_iv(pt_mul(a.c0, b.c1) + pt_mul(a.c1, b.c0), o.c1, o.rad);
    sp_iv(pt_mul(a.c0, b.c2) + pt_mul(a.c2, b.c0), o.c2, o.rad);
    sp_iv(pt_mul(a.c0, b.c3) + pt_mul(a.c3, b.c0), o.c3, o.rad);
    sp_iv(pt_mul(a.c0, b.c11) + pt_mul(a.c1, b.c1) + pt_mul(a.c11, b.c0), o.c11, o.rad);
    sp_iv(pt_mul(a.c0, b.c12) + pt_mul(a.c1, b.c2) + pt_mul(a.c2, b.c1) + pt_mul(a.c12, b.c0), o.c12, o.rad);
    sp_iv(pt_mul(a.c0, b.c13) + pt_mul(a.c1, b.c3) + pt_mul(a.c3, b.c1) + pt_mul(a.c13, b.c0), o.c13, o.rad);
    sp_iv(pt_mul(a.c0, b.c22) + pt_mul(a.c2, b.c2) + pt_mul(a.c22, b.c0), o.c22, o.rad);
    sp_iv(pt_mul(a.c0, b.c23) + pt_mul(a.c2, b.c3) + pt_mul(a.c3, b.c2) + pt_mul(a.c23, b.c0), o.c23, o.rad);
    sp_iv(pt_mul(a.c0, b.c33) + pt_mul(a.c3, b.c3) + pt_mul(a.c33, b.c0), o.c33, o.rad);
    return o;
}
inline Poly3Q p3_compose_quad(const Poly3Q& p, const Ival& f0, const Ival& s1, const Ival& s2, double lag3) {
    double lp = p.l1_lin(), qp = p.l1_quad(), q_r = add_up(qp, p.rad);
    double rem = add_up(mul_up(ival_abs(s1).hi, p.rad), mul_up(ival_abs(s2).hi, mul_up(add_up(mul_up(2.0, lp), q_r), q_r)));
    Poly3Q o{}; o.rad = add_up(rem, lag3);
    auto sc_iv = [](const Ival& k, double v) -> Ival {
        return (v >= 0.0) ? Ival{mul_dn(k.lo, v), mul_up(k.hi, v)} : Ival{mul_dn(k.hi, v), mul_up(k.lo, v)};
    };
    sp_iv(f0, o.c0, o.rad);
    sp_iv(sc_iv(s1, p.c1), o.c1, o.rad); sp_iv(sc_iv(s1, p.c2), o.c2, o.rad); sp_iv(sc_iv(s1, p.c3), o.c3, o.rad);
    sp_iv(sc_iv(s1, p.c11) + s2 * pt_mul(p.c1, p.c1), o.c11, o.rad);
    sp_iv(sc_iv(s1, p.c12) + s2 * pt_mul(2.0 * p.c1, p.c2), o.c12, o.rad);
    sp_iv(sc_iv(s1, p.c13) + s2 * pt_mul(2.0 * p.c1, p.c3), o.c13, o.rad);
    sp_iv(sc_iv(s1, p.c22) + s2 * pt_mul(p.c2, p.c2), o.c22, o.rad);
    sp_iv(sc_iv(s1, p.c23) + s2 * pt_mul(2.0 * p.c2, p.c3), o.c23, o.rad);
    sp_iv(sc_iv(s1, p.c33) + s2 * pt_mul(p.c3, p.c3), o.c33, o.rad);
    return o;
}
inline Poly3Q p3_inv(const Poly3Q& b, double b_lo) {
    double dom_lo = std::min(b_lo, b.c0);
    if (dom_lo <= 0.0) { std::fprintf(stderr, "FATAL: p3_inv dom_lo=%g\n", dom_lo); std::exit(2); }
    Ival b0 = Ival::pt(b.c0), inv0 = Ival::pt(1.0)/b0, inv2 = inv0*inv0, inv3 = inv2*inv0;
    double M = b.max_dev(), m3 = mul_up(M, mul_up(M, M)), b2 = mul_dn(dom_lo, dom_lo);
    return p3_compose_quad(b, inv0, -inv2, inv3, div_up(m3, mul_dn(b2, b2)));
}
inline Poly3Q p3_sqrt(const Poly3Q& s, double s_lo) {
    double dom_lo = std::min(s_lo, s.c0);
    if (dom_lo <= 0.0) { std::fprintf(stderr, "FATAL: p3_sqrt dom_lo=%g\n", dom_lo); std::exit(2); }
    Ival s0 = Ival::pt(s.c0), sq0 = ival_sqrt(s0);
    double M = s.max_dev(), m3 = mul_up(M, mul_up(M, M));
    double s52 = mul_dn(mul_dn(dom_lo, dom_lo), sqrt_dn(dom_lo));
    return p3_compose_quad(s, sq0, Ival::pt(0.5)/sq0, Ival::pt(-0.125)/(s0*sq0), div_up(m3, mul_dn(16.0, s52)));
}
inline Poly3Q p3_exp_neg(const Poly3Q& T, double T_lo) {
    double dom_lo = std::min(T_lo, T.c0);
    Ival e0 = ival_exp(-Ival::pt(T.c0));
    double M = T.max_dev(), m3 = mul_up(M, mul_up(M, M)), emax = ival_exp(-Ival::pt(dom_lo)).hi;
    return p3_compose_quad(T, e0, -e0, Ival::pt(0.5)*e0, div_up(mul_up(emax, m3), 6.0));
}
inline void p3_sincos_unit(double u_lo, double u_hi, Poly3Q& sin_p, Poly3Q& cos_p, Ival& sin_b, Ival& cos_b) {
    double u0_lo = mul_dn(0.5, add_dn(u_lo, u_hi)), u0 = mul_up(0.5, add_up(u_lo, u_hi));
    double hu_lo = mul_dn(0.5, sub_dn(u_hi, u_lo)), hu = mul_up(0.5, sub_up(u_hi, u_lo));
    double u_err = add_up(sub_up(u0, u0_lo), sub_up(hu, hu_lo));
    Ival th0 = PI_IVAL * Ival::pt(u0), eta = PI_IVAL * Ival::pt(hu);
    Ival eta2_half = Ival::pt(0.5) * ival_sqr(eta);
    double eh = mul_up(PI_IVAL.hi, taylor_rad({u_lo, u_hi}, u0));
    double rem3 = add_up(mul_up(PI_IVAL.hi, u_err), div_up(mul_up(eh, mul_up(eh, eh)), 6.0));
    Ival s0, c0; ival_sincos_0_pi(th0, s0, c0);
    sin_p = {}; sin_p.rad = rem3;
    sp_iv(s0, sin_p.c0, sin_p.rad); sp_iv(eta * c0, sin_p.c2, sin_p.rad); sp_iv(-(eta2_half * s0), sin_p.c22, sin_p.rad);
    cos_p = {}; cos_p.rad = rem3;
    sp_iv(c0, cos_p.c0, cos_p.rad); sp_iv(-(eta * s0), cos_p.c2, cos_p.rad); sp_iv(-(eta2_half * c0), cos_p.c22, cos_p.rad);
    ival_sincos_0_pi({mul_dn(PI_IVAL.lo, u_lo), mul_up(PI_IVAL.hi, u_hi)}, sin_b, cos_b);
}

struct Quad1D {
    double q0, q1, q2, rad;
    Ival eval_sub(const Ival& e3) const {
        Ival a = Ival::pt(e3.lo), b = Ival::pt(e3.hi);
        Ival Q0 = Ival::pt(q0), Q1 = Ival::pt(q1), Q2 = Ival::pt(q2);
        Ival rng = ival_join(Q0 + Q1 * a + Q2 * ival_sqr(a), Q0 + Q1 * b + Q2 * ival_sqr(b));
        if (q2 != 0.0) {
            Ival xv = -Q1 / (Ival::pt(2.0) * Q2);
            if (xv.hi >= e3.lo && xv.lo <= e3.hi) {
                rng = ival_join(rng, Q0 - ival_sqr(Q1) / (Ival::pt(4.0) * Q2));
            }
        }
        return {sub_dn(rng.lo, rad), add_up(rng.hi, rad)};
    }
};
inline Quad1D p3_int_e1e2(const Poly3Q& p, const Ival& sc) {
    Quad1D o{0,0,0, mul_up(ival_abs(sc).hi, p.rad)};
    Ival m0 = Ival::pt(p.c0) + (Ival::pt(p.c11) + Ival::pt(p.c22)) / Ival::pt(3.0);
    sp_iv(sc * m0, o.q0, o.rad);
    sp_iv(sc * Ival::pt(p.c3), o.q1, o.rad);
    sp_iv(sc * Ival::pt(p.c33), o.q2, o.rad);
    return o;
}
inline Quad1D q1_add(const Quad1D& a, const Quad1D& b) {
    Quad1D o{0,0,0, add_up(a.rad, b.rad)};
    sp_iv(Ival::pt(a.q0)+Ival::pt(b.q0), o.q0, o.rad);
    sp_iv(Ival::pt(a.q1)+Ival::pt(b.q1), o.q1, o.rad);
    sp_iv(Ival::pt(a.q2)+Ival::pt(b.q2), o.q2, o.rad);
    return o;
}

// ==================== 3-CHANNEL UNTILTED ROW ENCLOSURE ====================
// Channels: 0 = Gamma_A (e11), 1 = Gamma_B (conj(e20)), 2 = Gamma_0 (1).
struct RowSpecG80 {
    std::string tag;
    int64_t l_num, beta_num, bA_num, bB_num, nu5_num; // divided by 1,000,000
    Ival l_iv() const    { return Ival::from_rat(l_num, 1000000LL); }
    Ival beta_iv() const { return Ival::from_rat(beta_num, 1000000LL); }
    Ival bA_iv() const   { return Ival::from_rat(bA_num, 1000000LL); }
    Ival bB_iv() const   { return Ival::from_rat(bB_num, 1000000LL); }
    Ival nu5_iv() const  { return Ival::from_rat(nu5_num, 1000000LL); }
};

struct RowEnclosure3 {
    RowSpecG80 spec;
    double rs_cap, s_cap_lo, s1;
    std::array<Ival, 3> c1_0, c3_0, C5, h_zero_tube;
    std::vector<double> s_edges, eps_edges;
    std::array<std::vector<double>, 3> G_c0, G_cs, G_rad;
    std::array<std::vector<double>, 3> G_eps_c0, G_eps_cs, G_eps_rad;
    std::vector<double> rs_edges, s_rs_pt_lo, s_rs_pt_hi, s_rs_mid_lo, s_rs_mid_hi, ds_rs_lo, ds_rs_hi;
    std::array<std::vector<double>, 3> P_q0, P_q1, P_q2, P_rad;
    std::array<std::vector<double>, 3> P_eps_c0, P_eps_cs, P_eps_rad;
    std::vector<double> w_edges;
    std::array<std::vector<Ival>, 3> hp_pan;
    std::array<Ival, 3> G_inf, P_inf;

    // Scalar row potential psi(s), g_psi(v) = psi(sqrt(v)) - k_q v, S5_lo, and global channel caps:
    Ival psi0_iv, Ls_iv, kq_iv, nu5_sq_eta_iv, S5_lo_iv;
    double C_psi2_hi;
    std::vector<double> psi_s_nodes;
    std::vector<Ival> psi_vals; // 10^{-10} GL3+Jet6 enclosures of psi(s_m) at psi_s_nodes[m]
    std::array<double, 3> M_hp_hi, H_max_hi, A_max_hi, B_max_hi, M_G0_hi;
};

struct VortexCtx3 {
    Ival bA_iv, inv_s2, c0, c1, c2, a0, a2C, bB_s2;
    Ival rs_iv, Ts_b, Ps_b, Cs_b, s_b;
    Poly3Q rs, Ts, Ps, dPs, s_p, ds_p, s_over_ds;
};

void integrate_vortex_cell3(
    const VortexCtx3& ctx, const Ival& rho_iv, double u_lo, double u_hi,
    const Poly3Q& sin_p, const Poly3Q& cos_p, const Ival& sin_b, const Ival& cos_b,
    int depth, std::array<Quad1D, 3>& accP
) {
    Ival zxb = ctx.rs_iv + rho_iv * cos_b, zyb = rho_iv * sin_b;
    Ival Tb = ival_sqr(zxb) + ival_sqr(zyb);
    if (Tb.lo >= 45.5625) return;

    Poly3Q rho = Poly3Q::var1(rho_iv);
    const Poly3Q& gam = cos_p;
    const Poly3Q& sig = sin_p;
    Poly3Q zx = p3_add(ctx.rs, p3_mul(rho, gam));
    Poly3Q zy = p3_mul(rho, sig);
    Poly3Q T = p3_add(p3_mul(zx, zx), p3_mul(zy, zy));
    Poly3Q dT = p3_scale(Ival::pt(2.0), zx);
    Poly3Q Delta = p3_add(p3_scale(Ival::pt(2.0), p3_mul(ctx.rs, gam)), rho);
    Poly3Q dDelta = p3_scale(Ival::pt(2.0), gam);
    Poly3Q QL = p3_add(Poly3Q::cst(ctx.c1), p3_scale(ctx.c2, p3_add(p3_scale(Ival::pt(2.0), ctx.Ts), p3_mul(rho, Delta))));
    Poly3Q dQL = p3_scale(ctx.c2, p3_add(p3_scale(Ival::pt(4.0), ctx.rs), p3_mul(rho, dDelta)));

    Poly3Q zxr = p3_add(zx, ctx.rs);
    Poly3Q qx = p3_sub(p3_mul(zxr, gam), p3_mul(zy, sig));
    Poly3Q qy = p3_add(p3_mul(zxr, sig), p3_mul(zy, gam));
    Poly3Q dqx = p3_scale(Ival::pt(2.0), gam), dqy = p3_scale(Ival::pt(2.0), sig);

    Poly3Q d_QL = p3_mul(Delta, QL);
    Poly3Q dd_QL = p3_add(p3_mul(dDelta, QL), p3_mul(Delta, dQL));
    Poly3Q br_x = p3_add(p3_scale(ctx.bA_iv, Delta), p3_scale(ctx.bB_s2, qx));
    Poly3Q dbr_x = p3_add(p3_scale(ctx.bA_iv, dDelta), p3_scale(ctx.bB_s2, dqx));
    Poly3Q br_y = p3_scale(ctx.bB_s2, qy), dbr_y = p3_scale(ctx.bB_s2, dqy);

    Poly3Q Ax = p3_add(p3_mul(gam, ctx.Ps), p3_add(p3_mul(zx, d_QL), p3_mul(ctx.s_p, br_x)));
    Poly3Q Ay = p3_add(p3_mul(sig, ctx.Ps), p3_add(p3_mul(zy, d_QL), p3_mul(ctx.s_p, br_y)));
    Poly3Q A2 = p3_add(p3_mul(Ax, Ax), p3_mul(Ay, Ay));

    Ival Del_b = Ival::pt(2.0)*ctx.rs_iv*cos_b + rho_iv;
    Ival QLb = ctx.c1 + ctx.c2*(Ival::pt(2.0)*ctx.Ts_b + rho_iv*Del_b);
    Ival qxb = (zxb + ctx.rs_iv)*cos_b - zyb*sin_b, qyb = (zxb + ctx.rs_iv)*sin_b + zyb*cos_b;
    Ival Axb = ctx.Ps_b*cos_b + zxb*(Del_b*QLb) + ctx.s_b*(ctx.bA_iv*Del_b + ctx.bB_s2*qxb);
    Ival Ayb = ctx.Ps_b*sin_b + zyb*(Del_b*QLb) + ctx.s_b*(ctx.bB_s2*qyb);
    double A2_lo = std::max((ival_sqr(Axb) + ival_sqr(Ayb)).lo, sub_dn(A2.c0, A2.max_dev()));
    if (Tb.hi > 0.0 && rho_iv.hi > 0.0) {
        Ival PL_T = ctx.c0 + ctx.c1 * Tb + ctx.c2 * ival_sqr(Tb);
        Ival C_T = ctx.a0 + ctx.a2C * Tb;
        Ival a2S = -(ctx.bA_iv - ctx.bB_s2);
        Ival S_T = ctx.a0 + a2S * Tb;
        Ival pol_num = ival_sqr(Tb * PL_T - ctx.s_b * C_T * zxb) + ival_sqr(ctx.s_b * S_T * zyb);
        A2_lo = std::max(A2_lo, div_dn(pol_num.lo, mul_up(Tb.hi, mul_up(rho_iv.hi, rho_iv.hi))));
    }

    if (A2.c0 <= 0.0 || A2_lo <= 0.0 || (Tb.lo < 10.0 && A2_lo <= 0.05 * A2.c0)) {
        if (depth < 4) {
            double rm = 0.5 * (rho_iv.lo + rho_iv.hi), um = 0.5 * (u_lo + u_hi);
            Poly3Q sp1, cp1, sp2_u, cp2_u; Ival sb1, cb1, sb2, cb2;
            p3_sincos_unit(u_lo, um, sp1, cp1, sb1, cb1);
            p3_sincos_unit(um, u_hi, sp2_u, cp2_u, sb2, cb2);
            integrate_vortex_cell3(ctx, {rho_iv.lo, rm}, u_lo, um, sp1, cp1, sb1, cb1, depth + 1, accP);
            integrate_vortex_cell3(ctx, {rho_iv.lo, rm}, um, u_hi, sp2_u, cp2_u, sb2, cb2, depth + 1, accP);
            integrate_vortex_cell3(ctx, {rm, rho_iv.hi}, u_lo, um, sp1, cp1, sb1, cb1, depth + 1, accP);
            integrate_vortex_cell3(ctx, {rm, rho_iv.hi}, um, u_hi, sp2_u, cp2_u, sb2, cb2, depth + 1, accP);
            return;
        }
        if (A2_lo <= 0.0 || A2.c0 <= 0.0) {
            std::fprintf(stderr, "FATAL: vortex A2_lo=%g c0=%g at depth 4\n", A2_lo, A2.c0);
            std::exit(2);
        }
    }

    Poly3Q dAx = p3_add(p3_mul(gam, ctx.dPs), p3_add(p3_add(d_QL, p3_mul(zx, dd_QL)), p3_add(p3_mul(ctx.ds_p, br_x), p3_mul(ctx.s_p, dbr_x))));
    Poly3Q dAy = p3_add(p3_mul(sig, ctx.dPs), p3_add(p3_mul(zy, dd_QL), p3_add(p3_mul(ctx.ds_p, br_y), p3_mul(ctx.s_p, dbr_y))));
    Poly3Q invA = p3_inv(p3_sqrt(A2, A2_lo), sqrt_dn(A2_lo));
    Poly3Q invA3 = p3_mul(invA, p3_mul(invA, invA));
    Poly3Q cross = p3_sub(p3_mul(Ay, dAx), p3_mul(Ax, dAy));
    Poly3Q ph_x = p3_mul(Ax, invA), ph_y = p3_mul(Ay, invA);
    Poly3Q dph_x = p3_mul(p3_mul(Ay, cross), invA3);
    Poly3Q dph_y = p3_mul(p3_scale(Ival::pt(-1.0), p3_mul(Ax, cross)), invA3);
    Poly3Q wg = p3_mul(p3_exp_neg(T, Tb.lo), rho);

    // Channel 0: Gamma_A (wA = T - 1, dwA/dr* = dT)
    Poly3Q wA = p3_sub(T, Poly3Q::cst(Ival::pt(1.0)));
    Poly3Q ig_GA = p3_mul(wg, p3_mul(wA, ph_x));
    Poly3Q ig_DGA = p3_mul(wg, p3_add(p3_mul(dT, p3_mul(p3_sub(Poly3Q::cst(Ival::pt(1.0)), wA), ph_x)), p3_mul(wA, dph_x)));
    Poly3Q numA = p3_sub(p3_mul(ctx.s_over_ds, ig_DGA), ig_GA);

    // Channel 1: Gamma_B (sigB = 0)
    Poly3Q uB = p3_scale(ctx.inv_s2, p3_sub(p3_mul(zx, zx), p3_mul(zy, zy)));
    Poly3Q vB = p3_scale(Ival::pt(2.0) * ctx.inv_s2, p3_mul(zx, zy));
    Poly3Q Bre = p3_add(p3_mul(uB, ph_x), p3_mul(vB, ph_y));
    Poly3Q ig_GB = p3_mul(wg, Bre);
    Poly3Q duv_ph = p3_scale(Ival::pt(2.0) * ctx.inv_s2, p3_add(p3_mul(zx, ph_x), p3_mul(zy, ph_y)));
    Poly3Q ig_DGB = p3_mul(wg, p3_sub(p3_add(duv_ph, p3_add(p3_mul(uB, dph_x), p3_mul(vB, dph_y))), p3_mul(dT, Bre)));
    Poly3Q numB = p3_sub(p3_mul(ctx.s_over_ds, ig_DGB), ig_GB);

    // Channel 2: Gamma_0 (w0 = 1, dw0/dr* = 0)
    Poly3Q ig_G0 = p3_mul(wg, ph_x);
    Poly3Q ig_DG0 = p3_mul(wg, p3_sub(dph_x, p3_mul(dT, ph_x)));
    Poly3Q num0 = p3_sub(p3_mul(ctx.s_over_ds, ig_DG0), ig_G0);

    Ival sc = Ival::pt(-2.0 * (u_hi - u_lo)) * rho_iv.len_ival();
    accP[0] = q1_add(accP[0], p3_int_e1e2(numA, sc));
    accP[1] = q1_add(accP[1], p3_int_e1e2(numB, sc));
    accP[2] = q1_add(accP[2], p3_int_e1e2(num0, sc));
}

struct PrecompRad3 {
    Ival r_iv;
    Aff3 rPL_a, C_a, S_a, wA_rad, wBm_rad, w0_rad;
};
struct PrecompAng3 {
    Ival th_iv;
    Aff3 sin_a, cos_a;
};
struct PolarAccum3 {
    std::array<Aff3, 3> ch{{{0,0,0,0,0}, {0,0,0,0,0}, {0,0,0,0,0}}};
};

inline Aff3 make_rad_1d(const Ival& r_iv, const Ival& f0, const Ival& fp0, double fpp_bound) {
    double r0 = r_iv.mid();
    Aff3 dr = aff_sub(Aff3::var1(r_iv), Aff3::cst(Ival::pt(r0)));
    Aff3 lin = aff_add(Aff3::cst(f0), aff_scale(fp0, dr));
    double hr = taylor_rad(r_iv, r0);
    lin.rad = add_up(lin.rad, mul_up(0.5, mul_up(fpp_bound, mul_up(hr, hr))));
    return lin;
}

PrecompRad3 make_radial3(const RowSpecG80& row, const Ival& r_iv) {
    const Ival inv_sqrt2  = Ival::pt(1.0) / ival_sqrt(Ival::pt(2.0));
    const Ival inv_sqrt12 = Ival::pt(1.0) / ival_sqrt(Ival::pt(12.0));
    double r0 = r_iv.mid();
    Ival r0_iv = Ival::pt(r0), r0_2 = ival_sqr(r0_iv), r0_3 = r0_2 * r0_iv, r0_4 = ival_sqr(r0_2);
    double rb = r_iv.hi, rb3 = mul_up(rb, mul_up(rb, rb));

    Ival c2 = row.nu5_iv() * inv_sqrt12;
    Ival c1 = row.beta_iv() - Ival::pt(6.0) * c2;
    Ival c0 = row.l_iv() - Ival::pt(2.0) * row.beta_iv() + Ival::pt(6.0) * c2;
    Aff3 rPL_a = make_rad_1d(r_iv, c0 * r0_iv + c1 * r0_3 + c2 * (r0_4 * r0_iv),
                             c0 + Ival::pt(3.0) * c1 * r0_2 + Ival::pt(5.0) * c2 * r0_4,
                             add_up(mul_up(6.0, mul_up(ival_abs(c1).hi, rb)), mul_up(20.0, mul_up(ival_abs(c2).hi, rb3))));

    Ival a0_D = Ival::pt(1.0) + row.bA_iv();
    Ival a2_C = -(row.bA_iv() + row.bB_iv() * inv_sqrt2);
    Ival a2_S = -(row.bA_iv() - row.bB_iv() * inv_sqrt2);
    Aff3 C_a = make_rad_1d(r_iv, a0_D + a2_C * r0_2, Ival::pt(2.0) * a2_C * r0_iv, mul_up(2.0, ival_abs(a2_C).hi));
    Aff3 S_a = make_rad_1d(r_iv, a0_D + a2_S * r0_2, Ival::pt(2.0) * a2_S * r0_iv, mul_up(2.0, ival_abs(a2_S).hi));

    Ival e0 = ival_exp(-r0_2);
    double exp_ra = ival_exp(-Ival::pt(mul_dn(r_iv.lo, r_iv.lo))).hi;
    Ival r2_iv = ival_sqr(r_iv), r3_iv = r2_iv * r_iv, r5_iv = ival_sqr(r2_iv) * r_iv;
    double g1_pp = mul_up(ival_abs(Ival::pt(4.0) * r3_iv - Ival::pt(6.0) * r_iv).hi, exp_ra);
    double g3_pp = mul_up(ival_abs(Ival::pt(6.0) * r_iv - Ival::pt(14.0) * r3_iv + Ival::pt(4.0) * r5_iv).hi, exp_ra);

    // wA = (r^2 - 1) r e^{-r^2}, wBm = (1/sqrt(2)) r^3 e^{-r^2}, w0 = r e^{-r^2}
    Aff3 wA_rad = make_rad_1d(r_iv, (r0_3 - r0_iv) * e0,
                              (Ival::pt(-2.0) * r0_4 + Ival::pt(5.0) * r0_2 - Ival::pt(1.0)) * e0,
                              add_up(g3_pp, g1_pp));
    Aff3 wBm_rad = make_rad_1d(r_iv, inv_sqrt2 * r0_3 * e0,
                               inv_sqrt2 * (Ival::pt(3.0) * r0_2 - Ival::pt(2.0) * r0_4) * e0,
                               mul_up(inv_sqrt2.hi, g3_pp));
    Aff3 w0_rad = make_rad_1d(r_iv, r0_iv * e0, (Ival::pt(1.0) - Ival::pt(2.0) * r0_2) * e0, g1_pp);
    return {r_iv, rPL_a, C_a, S_a, wA_rad, wBm_rad, w0_rad};
}

PrecompAng3 make_angular3(const Ival& th_iv) {
    Aff3 s_a, c_a; aff_sincos_theta(th_iv, s_a, c_a);
    return {th_iv, s_a, c_a};
}

void integrate_hp_polar_cell3(
    const RowSpecG80& row, const PrecompRad3& pr, const PrecompAng3& pa, const Ival& p_iv,
    bool mode_eps, int depth, PolarAccum3& acc
) {
    const Ival inv_sqrt2  = Ival::pt(1.0) / ival_sqrt(Ival::pt(2.0));
    const Ival inv_sqrt12 = Ival::pt(1.0) / ival_sqrt(Ival::pt(12.0));
    const Ival& r_iv = pr.r_iv;
    const Ival& th_iv = pa.th_iv;

    Ival c2 = row.nu5_iv() * inv_sqrt12;
    Ival c1 = row.beta_iv() - Ival::pt(6.0) * c2;
    Ival c0 = row.l_iv() - Ival::pt(2.0) * row.beta_iv() + Ival::pt(6.0) * c2;
    Ival a0_D = Ival::pt(1.0) + row.bA_iv();
    Ival a2_C = -(row.bA_iv() + row.bB_iv() * inv_sqrt2);
    Ival a2_S = -(row.bA_iv() - row.bB_iv() * inv_sqrt2);

    Ival r2_b = ival_sqr(r_iv), r4_b = ival_sqr(r2_b);
    Ival a_b = r_iv * (c0 + c1 * r2_b + c2 * r4_b);
    Ival C_b = a0_D + a2_C * r2_b, S_b = a0_D + a2_S * r2_b;
    Ival sig_b, gam_b; ival_sincos_0_pi(th_iv, sig_b, gam_b);
    gam_b.lo = std::max(0.0, gam_b.lo); sig_b.lo = std::max(0.0, sig_b.lo);
    Ival b_b = C_b * gam_b, c_b = S_b * sig_b;
    Ival at_b = mode_eps ? (p_iv * a_b) : a_b;
    Ival st_b = mode_eps ? Ival::pt(1.0) : p_iv;
    Ival Up_b = at_b + st_b * b_b, Um_b = at_b - st_b * b_b, W_b = st_b * c_b;
    Ival Rp2_b = ival_sqr(Up_b) + ival_sqr(W_b), Rm2_b = ival_sqr(Um_b) + ival_sqr(W_b);
    Ival Rp_b = ival_sqrt(Rp2_b), Rm_b = ival_sqrt(Rm2_b);

    auto subdivide = [&]() {
        double rm = r_iv.mid(), tm = th_iv.mid();
        PrecompRad3 pr1 = make_radial3(row, {r_iv.lo, rm}), pr2 = make_radial3(row, {rm, r_iv.hi});
        PrecompAng3 pa1 = make_angular3({th_iv.lo, tm}), pa2 = make_angular3({tm, th_iv.hi});
        integrate_hp_polar_cell3(row, pr1, pa1, p_iv, mode_eps, depth + 1, acc);
        integrate_hp_polar_cell3(row, pr1, pa2, p_iv, mode_eps, depth + 1, acc);
        integrate_hp_polar_cell3(row, pr2, pa1, p_iv, mode_eps, depth + 1, acc);
        integrate_hp_polar_cell3(row, pr2, pa2, p_iv, mode_eps, depth + 1, acc);
    };

    bool um_ambig = (Um_b.lo < -0.5 * Rm_b.lo) && (Um_b.hi > 0.5 * Rm_b.lo);
    if (Rm_b.lo <= 0.0 || Rm_b.lo < 0.45 * Rm_b.hi || um_ambig) {
        if (depth < 6) { subdivide(); return; }
        Ival dUm_dr = (c0 + Ival::pt(3.0) * c1 * r2_b + Ival::pt(5.0) * c2 * r4_b) * (mode_eps ? p_iv : Ival::pt(1.0))
                    - st_b * (Ival::pt(2.0) * a2_C * r_iv) * gam_b;
        if (dUm_dr.lo <= 0.0 || Rp_b.lo <= 0.0 || S_b.lo <= 0.0 || st_b.lo <= 0.0 || (Up_b + Rp_b).lo <= 0.0) {
            std::fprintf(stderr, "FATAL: root fallback precondition failed on row %s\n", row.tag.c_str());
            std::exit(2);
        }
        double mr = dUm_dr.lo, dr_len = r_iv.width(), dt_len = th_iv.width(), area = mul_up(dr_len, dt_len);
        double w_rat = div_up(mul_up(st_b.hi, S_b.hi), mul_dn(st_b.lo, S_b.lo));
        double int_W2_Rm3 = mul_up(mul_up(w_rat, w_rat), div_up(mul_up(2.0, dt_len), mr));
        Ival Rsum_b = Rp_b + Rm_b, abs_b = ival_abs(b_b), abs_c = ival_abs(c_b);
        double rp_lo2 = mul_dn(Rp_b.lo, Rp_b.lo), rp_lo3 = mul_dn(rp_lo2, Rp_b.lo);
        double du_t1 = mul_up((Ival::pt(2.0) * st_b * ival_sqr(at_b) * abs_b * gam_b).hi,
                              add_up(div_up(int_W2_Rm3, rp_lo2), div_up(area, rp_lo3)));
        double du_t2 = mul_up(((st_b * abs_b * gam_b * ival_sqr(Rsum_b + Ival::pt(2.0) * at_b)) /
                               (Rp_b * Rsum_b * (Up_b + Rp_b))).hi, area);
        double dw_p1 = mul_up(((st_b * st_b * st_b * sig_b * abs_c * (ival_sqr(b_b) + ival_sqr(c_b))) /
                               (Ival::pt(2.0) * Rp_b * Rp_b * Rp_b)).hi, area);
        double dw_p2 = mul_up((Ival::pt(0.5) * st_b * sig_b * abs_c).hi, int_W2_Rm3);
        double dw_p3 = mul_up(((st_b * ival_sqr(b_b) * ((Ival::pt(2.0) * Rp_b + Rm_b) * Rp_b * Rsum_b + Ival::pt(4.0) * ival_sqr(at_b) * Rm_b)) /
                               (Ival::pt(2.0) * S_b * Rp_b * Rp_b * Rp_b * Rsum_b)).hi, area);
        double tot_ker = add_up(add_up(du_t1, du_t2), add_up(dw_p1, add_up(dw_p2, dw_p3)));
        Ival exp_b = ival_exp(-r2_b);
        double fac4pi = (Ival::pt(4.0) / PI_IVAL).hi;
        acc.ch[0].rad = add_up(acc.ch[0].rad, mul_up(fac4pi, mul_up((ival_abs(r2_b * r_iv - r_iv) * exp_b).hi, tot_ker)));
        acc.ch[1].rad = add_up(acc.ch[1].rad, mul_up(fac4pi, mul_up(((r2_b * r_iv) * inv_sqrt2 * exp_b).hi, tot_ker)));
        acc.ch[2].rad = add_up(acc.ch[2].rad, mul_up(fac4pi, mul_up((r_iv * exp_b).hi, tot_ker)));
        return;
    }

    Aff3 p_a = Aff3::var3(p_iv);
    Aff3 b_a = aff_mul(pr.C_a, pa.cos_a), c_a = aff_mul(pr.S_a, pa.sin_a);
    Aff3 at_a = mode_eps ? aff_mul(p_a, pr.rPL_a) : pr.rPL_a;
    Aff3 st_a = mode_eps ? Aff3::cst(Ival::pt(1.0)) : p_a;
    Aff3 st2_a = aff_mul(st_a, st_a), st3_a = aff_mul(st_a, st2_a);
    Aff3 sb_a = aff_mul(st_a, b_a);
    Aff3 Up = aff_add(at_a, sb_a), Um = aff_sub(at_a, sb_a), W = aff_mul(st_a, c_a);
    Aff3 Up2 = aff_mul(Up, Up), Um2 = aff_mul(Um, Um), W2 = aff_mul(W, W);
    Aff3 Rp2 = aff_add(Up2, W2), Rm2 = aff_add(Um2, W2);
    if (Rp2.c0 <= Rp2_b.lo * 0.5 || Rm2.c0 <= Rm2_b.lo * 0.5) {
        if (depth < 6) { subdivide(); return; }
    }
    Aff3 Rp = aff_sqrt(Rp2, Rp2_b.lo), Rm = aff_sqrt(Rm2, Rm2_b.lo);
    Aff3 Rp3 = aff_mul(Rp, Rp2), Rm3 = aff_mul(Rm, Rm2), Rsum = aff_add(Rp, Rm);
    Aff3 Rquad = aff_add(aff_add(Rp2, aff_mul(Rp, Rm)), Rm2);
    double rp3_lo = mul_dn(Rp_b.lo, Rp2_b.lo), rm3_lo = mul_dn(Rm_b.lo, Rm2_b.lo);
    double rsum_lo = add_dn(Rp_b.lo, Rm_b.lo), uprp_lo = add_dn(Up_b.lo, Rp_b.lo);
    Aff3 inv_Rp3 = aff_inv(Rp3, rp3_lo), inv_Rm3 = aff_inv(Rm3, rm3_lo), inv_Rsum = aff_inv(Rsum, rsum_lo);
    Aff3 inv_Rp3Rm3Rs = aff_mul(aff_mul(inv_Rp3, inv_Rm3), inv_Rsum);
    Aff3 b2_a = aff_mul(b_a, b_a), c2_a = aff_mul(c_a, c_a), at2_a = aff_mul(at_a, at_a), b_gam = aff_mul(b_a, pa.cos_a);
    Aff3 du_1 = aff_scale(Ival::pt(2.0), aff_mul(aff_mul(aff_mul(st3_a, at2_a), aff_mul(b_gam, c2_a)), aff_mul(Rquad, inv_Rp3Rm3Rs)));
    Aff3 Rs_2a = aff_add(Rsum, aff_scale(Ival::pt(2.0), at_a));
    Aff3 num_c = aff_mul(aff_mul(st_a, b_gam), aff_mul(Rs_2a, Rs_2a));
    Aff3 den_c = aff_scale(Ival::pt(2.0), aff_mul(aff_mul(Rp, Rm), aff_mul(Rsum, aff_add(Up, Rp))));
    double den_c_lo = mul_dn(2.0, mul_dn(mul_dn(Rp_b.lo, Rm_b.lo), mul_dn(rsum_lo, uprp_lo)));
    Aff3 du_2;
    if (Um_b.lo >= -0.5 * Rm_b.lo) {
        Aff3 umrm = aff_add(Um, Rm);
        if (umrm.c0 <= 0.25 * Rm_b.lo && depth < 6) { subdivide(); return; }
        du_2 = aff_mul(aff_mul(aff_mul(st2_a, c2_a), num_c), aff_mul(aff_inv(den_c, den_c_lo), aff_inv(umrm, mul_dn(0.5, Rm_b.lo))));
    } else {
        du_2 = aff_mul(aff_mul(num_c, aff_sub(Rm, Um)), aff_inv(den_c, den_c_lo));
    }
    Aff3 d_phi_u = aff_sub(du_1, du_2);
    Aff3 B_canc = aff_add(aff_mul(aff_sub(aff_add(aff_scale(Ival::pt(2.0), aff_mul(Up, Um)), Um2), W2), aff_mul(Rp, Rsum)),
                          aff_scale(Ival::pt(4.0), aff_mul(at2_a, Rm2)));
    Aff3 br_w = aff_add(aff_sub(aff_scale(Ival::pt(-0.5), aff_mul(aff_add(b2_a, c2_a), inv_Rp3)),
                                aff_scale(Ival::pt(0.5), aff_mul(c2_a, inv_Rm3))),
                        aff_scale(Ival::pt(0.5), aff_mul(aff_mul(b2_a, B_canc), inv_Rp3Rm3Rs)));
    Aff3 d_phi_w = aff_mul(aff_mul(st3_a, aff_mul(pa.sin_a, c_a)), br_w);
    Aff3 dp_plus = aff_add(d_phi_u, d_phi_w), dp_minus = aff_sub(d_phi_u, d_phi_w);

    Ival scale_box = (Ival::pt(4.0) / PI_IVAL) * r_iv.len_ival() * th_iv.len_ival();
    Aff3 cA = aff_scale(scale_box, aff_bilinear_int_e1e2(pr.wA_rad, dp_plus));
    Aff3 cB = aff_scale(scale_box, aff_bilinear_int_e1e2(pr.wBm_rad, dp_minus));
    Aff3 c0_ch = aff_scale(scale_box, aff_bilinear_int_e1e2(pr.w0_rad, dp_plus));
    if (depth < 6 && std::max({cA.rad, cB.rad, c0_ch.rad}) > 3.0e-5) { subdivide(); return; }
    acc.ch[0] = aff_add(acc.ch[0], cA);
    acc.ch[1] = aff_add(acc.ch[1], cB);
    acc.ch[2] = aff_add(acc.ch[2], c0_ch);
}

void integrate_polar_cell3(
    const RowSpecG80& row, const PrecompRad3& pr, const PrecompAng3& pa, const Ival& p_iv,
    bool mode_eps, int depth, PolarAccum3& acc
) {
    const Ival inv_sqrt2 = Ival::pt(1.0) / ival_sqrt(Ival::pt(2.0));
    Aff3 p_a = Aff3::var3(p_iv);
    Aff3 U_a = mode_eps ? aff_add(aff_mul(p_a, pr.rPL_a), aff_mul(pr.C_a, pa.cos_a))
                        : aff_add(pr.rPL_a, aff_mul(p_a, aff_mul(pr.C_a, pa.cos_a)));
    Aff3 W_a = mode_eps ? aff_mul(pr.S_a, pa.sin_a) : aff_mul(p_a, aff_mul(pr.S_a, pa.sin_a));
    Ival Ub = U_a.bounds(), Wb = W_a.bounds(), R2_iv = ival_sqr(Ub) + ival_sqr(Wb);

    auto subdivide = [&]() {
        double rm = pr.r_iv.mid(), tm = pa.th_iv.mid();
        PrecompRad3 pr1 = make_radial3(row, {pr.r_iv.lo, rm}), pr2 = make_radial3(row, {rm, pr.r_iv.hi});
        PrecompAng3 pa1 = make_angular3({pa.th_iv.lo, tm}), pa2 = make_angular3({tm, pa.th_iv.hi});
        integrate_polar_cell3(row, pr1, pa1, p_iv, mode_eps, depth + 1, acc);
        integrate_polar_cell3(row, pr1, pa2, p_iv, mode_eps, depth + 1, acc);
        integrate_polar_cell3(row, pr2, pa1, p_iv, mode_eps, depth + 1, acc);
        integrate_polar_cell3(row, pr2, pa2, p_iv, mode_eps, depth + 1, acc);
    };

    if (R2_iv.lo <= 0.0 || R2_iv.lo < 0.25 * R2_iv.hi) {
        if (depth < 6) { subdivide(); return; }
        double fb_mult = mode_eps ? 1.0 : 2.0;
        Ival wt = Ival::pt(fb_mult) * (Ival::pt(4.0) / PI_IVAL) * pr.r_iv * ival_exp(-(pr.r_iv * pr.r_iv))
                * pr.r_iv.len_ival() * pa.th_iv.len_ival();
        acc.ch[0].rad = add_up(acc.ch[0].rad, (wt * ival_abs(pr.r_iv * pr.r_iv - Ival::pt(1.0))).hi);
        acc.ch[1].rad = add_up(acc.ch[1].rad, (wt * ((pr.r_iv * pr.r_iv) * inv_sqrt2)).hi);
        acc.ch[2].rad = add_up(acc.ch[2].rad, wt.hi);
        return;
    }

    double U0 = U_a.c0, W0 = W_a.c0;
    Ival U0_iv = Ival::pt(U0), W0_iv = Ival::pt(W0);
    Ival R0_2 = ival_sqr(U0_iv) + ival_sqr(W0_iv), R0_iv = ival_sqrt(R0_2), R0_3 = R0_iv * R0_2;
    Aff3 dU{0.0, U_a.c1, U_a.c2, U_a.c3, U_a.rad}, dW{0.0, W_a.c1, W_a.c2, W_a.c3, W_a.rad};
    double dU_max = add_up(U_a.l1_lin(), U_a.rad), dW_max = add_up(W_a.l1_lin(), W_a.rad);
    double C_max = add_up(mul_up(std::fabs(W0), dU_max), mul_up(std::fabs(U0), dW_max));
    double Delta = sqrt_up(add_up(mul_up(dU_max, dU_max), mul_up(dW_max, dW_max)));
    double Rmin = sqrt_dn(R2_iv.lo), rem_uw = div_up(mul_up(C_max, Delta), mul_dn(Rmin, mul_dn(Rmin, Rmin)));

    Ival du_dU = ival_sqr(W0_iv) / R0_3, du_dW = -(U0_iv * W0_iv) / R0_3, dw_dW = ival_sqr(U0_iv) / R0_3;
    Ival u0_eff = !mode_eps ? ((U0 > 0.0) ? (-ival_sqr(W0_iv) / (R0_iv * (U0_iv + R0_iv))) : ((U0_iv / R0_iv) - Ival::pt(1.0)))
                            : (U0_iv / R0_iv);
    Aff3 u_eff = aff_add(Aff3::cst(u0_eff), aff_add(aff_scale(du_dU, dU), aff_scale(du_dW, dW)));
    u_eff.rad = add_up(u_eff.rad, rem_uw);
    Aff3 w_hat = aff_add(Aff3::cst(W0_iv / R0_iv), aff_add(aff_scale(du_dW, dU), aff_scale(dw_dW, dW)));
    w_hat.rad = add_up(w_hat.rad, rem_uw);

    Ival scale_box = (Ival::pt(4.0) / PI_IVAL) * pr.r_iv.len_ival() * pa.th_iv.len_ival();
    Aff3 cA = aff_scale(scale_box, aff_add(aff_trilinear_int_e1e2(pr.wA_rad, pa.cos_a, u_eff),
                                           aff_trilinear_int_e1e2(pr.wA_rad, pa.sin_a, w_hat)));
    Aff3 cB = aff_scale(scale_box, aff_sub(aff_trilinear_int_e1e2(pr.wBm_rad, pa.cos_a, u_eff),
                                           aff_trilinear_int_e1e2(pr.wBm_rad, pa.sin_a, w_hat)));
    Aff3 c0_ch = aff_scale(scale_box, aff_add(aff_trilinear_int_e1e2(pr.w0_rad, pa.cos_a, u_eff),
                                              aff_trilinear_int_e1e2(pr.w0_rad, pa.sin_a, w_hat)));
    double base_tol = (p_iv.hi < 0.35 && !mode_eps) ? 5.0e-6 : 3.5e-5;
    double rad_tol = mode_eps ? 3.5e-5 : mul_up(base_tol, std::min(1.0, p_iv.hi));
    if (depth < 5 && std::max({cA.rad, cB.rad, c0_ch.rad}) > rad_tol) { subdivide(); return; }
    acc.ch[0] = aff_add(acc.ch[0], cA);
    acc.ch[1] = aff_add(acc.ch[1], cB);
    acc.ch[2] = aff_add(acc.ch[2], c0_ch);
}

Ival eval_hp_chan_ival(const RowEnclosure3& enc, int ch, const Ival& v_iv) {
    Ival s_iv = ival_sqrt(v_iv), res{1e300, -1e300};
    auto merge = [&](const Ival& p) { res.lo = std::min(res.lo, p.lo); res.hi = std::max(res.hi, p.hi); };

    const Ival inv_sqrt2  = Ival::pt(1.0) / ival_sqrt(Ival::pt(2.0));
    const Ival inv_sqrt12 = Ival::pt(1.0) / ival_sqrt(Ival::pt(12.0));
    Ival c2 = enc.spec.nu5_iv() * inv_sqrt12;
    Ival c1 = enc.spec.beta_iv() - Ival::pt(6.0) * c2;
    Ival c0 = enc.spec.l_iv() - Ival::pt(2.0) * enc.spec.beta_iv() + Ival::pt(6.0) * c2;
    Ival a0_D = Ival::pt(1.0) + enc.spec.bA_iv();
    Ival a2_C = -(enc.spec.bA_iv() + enc.spec.bB_iv() * inv_sqrt2);

    auto eval_origin_cap = [&](const Ival& sub_s) -> Ival {
        Ival r_iv{0.0, enc.rs_cap};
        for (int it = 0; it < 4; ++it) {
            Ival Ts = ival_sqr(r_iv);
            Ival Q = (c0 + c1 * Ts + c2 * ival_sqr(Ts)) / (a0_D + a2_C * Ts);
            Ival rn = sub_s / Q;
            r_iv = {std::max(0.0, rn.lo), std::min(enc.rs_cap, rn.hi)};
        }
        Ival Ts = ival_sqr(r_iv), Ps = c0 + c1 * Ts + c2 * ival_sqr(Ts), Cs = a0_D + a2_C * Ts;
        Ival Q = Ps / Cs, Q3 = Q * ival_sqr(Q);
        Ival Qp = ((c1 + Ival::pt(2.0) * c2 * Ts) * Cs - Ps * a2_C) / ival_sqr(Cs);
        Ival sp = Q + Ival::pt(2.0) * Ts * Qp;
        const Ival& c10 = enc.c1_0[ch], &c30 = enc.c3_0[ch], &C5v = enc.C5[ch];
        Ival num = (c30 + Ival::pt(2.0) * C5v * Ts)
                 - (Qp / sp) * (c10 + Ival::pt(3.0) * c30 * Ts + Ival::pt(5.0) * C5v * ival_sqr(Ts));
        return num / Q3;
    };

    auto eval_vortex_slabs = [&](const Ival& sub_s) -> Ival {
        Ival out{1e300, -1e300};
        int NRS = static_cast<int>(enc.P_q0[ch].size());
        for (int m = 0; m < NRS; ++m) {
            if (enc.s_rs_pt_lo[m] > sub_s.hi) break;
            if (enc.s_rs_pt_hi[m + 1] < sub_s.lo) continue;
            double s_lo_eff = std::max(sub_s.lo, enc.s_rs_pt_lo[m]), s_hi_eff = std::min(sub_s.hi, enc.s_rs_pt_hi[m + 1]);
            if (s_hi_eff < s_lo_eff) continue;
            Ival s_eff{s_lo_eff, s_hi_eff};
            double rs_mid_u, rs_rad; param_mid_rad(enc.rs_edges[m], enc.rs_edges[m + 1], rs_mid_u, rs_rad);
            (void)rs_mid_u;
            Ival S_mid{enc.s_rs_mid_lo[m], enc.s_rs_mid_hi[m]}, ds_iv{enc.ds_rs_lo[m], enc.ds_rs_hi[m]};
            Ival e3_sub = (rs_rad > 0.0) ? ((s_eff - S_mid) / (ds_iv * Ival::pt(rs_rad))) : Ival{0.0, 0.0};
            e3_sub.lo = std::max(-1.0, e3_sub.lo); e3_sub.hi = std::min(1.0, e3_sub.hi);
            Quad1D q{enc.P_q0[ch][m], enc.P_q1[ch][m], enc.P_q2[ch][m], enc.P_rad[ch][m]};
            Ival piece = q.eval_sub(e3_sub) / (s_eff * ival_sqr(s_eff));
            out.lo = std::min(out.lo, piece.lo); out.hi = std::max(out.hi, piece.hi);
        }
        return out;
    };

    double s0_v = enc.s_rs_pt_hi.front(), s1_v = enc.s_cap_lo;
    if (s_iv.lo <= s0_v && (s_iv.lo < s0_v || s_iv.hi <= s0_v)) merge(eval_origin_cap({s_iv.lo, std::min(s_iv.hi, s0_v)}));
    if (s_iv.hi > s0_v && s_iv.lo <= s1_v) {
        Ival sub_ov{std::max(s_iv.lo, s0_v), std::min(s_iv.hi, s1_v)};
        Ival h_cap = eval_origin_cap(sub_ov), h_vor = eval_vortex_slabs(sub_ov);
        Ival inter{std::max(h_cap.lo, h_vor.lo), std::min(h_cap.hi, h_vor.hi)};
        if (inter.lo > inter.hi) {
            std::fprintf(stderr, "FATAL: origin/vortex overlap mismatch on %s ch=%d: cap=[%g,%g] vor=[%g,%g]\n",
                         enc.spec.tag.c_str(), ch, h_cap.lo, h_cap.hi, h_vor.lo, h_vor.hi);
            std::exit(2);
        }
        merge(inter);
    }
    if (s_iv.hi > s1_v && s_iv.lo <= 8.0 && (s_iv.lo < 8.0 || s_iv.hi <= 8.0)) {
        merge(eval_vortex_slabs({std::max(s_iv.lo, s1_v), std::min(s_iv.hi, 8.0)}));
    }
    if (s_iv.hi > 8.0) {
        double a = std::max(s_iv.lo, 8.0), eps_hi = div_up(1.0, a);
        double eps_lo = (s_iv.hi >= 1e150) ? 0.0 : div_dn(1.0, s_iv.hi);
        for (size_t m = 0; m + 1 < enc.eps_edges.size(); ++m) {
            double e0 = enc.eps_edges[m], e1 = enc.eps_edges[m + 1];
            if (e1 < eps_lo || e0 > eps_hi) continue;
            Ival sub_eps{std::max(eps_lo, e0), std::min(eps_hi, e1)};
            double emid, erad; param_mid_rad(e0, e1, emid, erad);
            Ival e3_sub = (erad > 0.0) ? ((sub_eps - Ival::pt(emid)) / Ival::pt(erad)) : Ival{0.0, 0.0};
            e3_sub.lo = std::max(-1.0, e3_sub.lo); e3_sub.hi = std::min(1.0, e3_sub.hi);
            Ival P_sub = Ival::pt(enc.P_eps_c0[ch][m]) + Ival::pt(enc.P_eps_cs[ch][m]) * e3_sub;
            P_sub = {sub_dn(P_sub.lo, enc.P_eps_rad[ch][m]), add_up(P_sub.hi, enc.P_eps_rad[ch][m])};
            merge(P_sub * (sub_eps * ival_sqr(sub_eps)));
        }
    }
    if (!(res.lo <= res.hi && std::isfinite(res.lo) && std::isfinite(res.hi))) {
        std::fprintf(stderr, "FATAL: eval_hp_chan_ival invalid on %s ch=%d\n", enc.spec.tag.c_str(), ch);
        std::exit(2);
    }
    return res;
}

Ival eval_origin_h_sub(const RowEnclosure3& enc, int ch, const Ival& sub_s) {
    const Ival inv_sqrt2  = Ival::pt(1.0) / ival_sqrt(Ival::pt(2.0));
    const Ival inv_sqrt12 = Ival::pt(1.0) / ival_sqrt(Ival::pt(12.0));
    Ival c2 = enc.spec.nu5_iv() * inv_sqrt12;
    Ival c1 = enc.spec.beta_iv() - Ival::pt(6.0) * c2;
    Ival c0 = enc.spec.l_iv() - Ival::pt(2.0) * enc.spec.beta_iv() + Ival::pt(6.0) * c2;
    Ival a0_D = Ival::pt(1.0) + enc.spec.bA_iv();
    Ival a2_C = -(enc.spec.bA_iv() + enc.spec.bB_iv() * inv_sqrt2);
    Ival r_iv{0.0, enc.rs_cap};
    for (int it = 0; it < 4; ++it) {
        Ival Ts = ival_sqr(r_iv);
        Ival Q = (c0 + c1 * Ts + c2 * ival_sqr(Ts)) / (a0_D + a2_C * Ts);
        Ival rn = sub_s / Q;
        r_iv = {std::max(0.0, rn.lo), std::min(enc.rs_cap, rn.hi)};
    }
    Ival Ts = ival_sqr(r_iv);
    Ival Qs = (c0 + c1 * Ts + c2 * ival_sqr(Ts)) / (a0_D + a2_C * Ts);
    return (enc.c1_0[ch] + enc.c3_0[ch] * Ts + enc.C5[ch] * ival_sqr(Ts)) / Qs;
}

Ival eval_h_chan_ival(const RowEnclosure3& enc, int ch, const Ival& v_iv) {
    Ival s_iv = ival_sqrt(v_iv), res{1e300, -1e300};
    auto merge = [&](const Ival& p) { res.lo = std::min(res.lo, p.lo); res.hi = std::max(res.hi, p.hi); };
    if (s_iv.lo <= enc.s1 && (s_iv.lo < enc.s1 || s_iv.hi <= enc.s1)) {
        merge(eval_origin_h_sub(enc, ch, {std::max(0.0, s_iv.lo), std::min(s_iv.hi, enc.s1)}));
    }
    if (s_iv.hi > enc.s1 && s_iv.lo <= 8.0 && (s_iv.lo < 8.0 || s_iv.hi <= 8.0)) {
        double a = std::max(s_iv.lo, enc.s1), b = std::min(s_iv.hi, 8.0);
        int m_start = static_cast<int>(std::lower_bound(enc.s_edges.begin(), enc.s_edges.end(), a) - enc.s_edges.begin()) - 1;
        m_start = std::max(0, std::min(m_start, static_cast<int>(enc.s_edges.size()) - 2));
        for (int m = m_start; m + 1 < static_cast<int>(enc.s_edges.size()); ++m) {
            double e0 = enc.s_edges[m], e1 = enc.s_edges[m + 1];
            if (e0 > b) break;
            if (e1 < a) continue;
            double sub_lo = std::max(a, e0), sub_hi = std::min(b, e1);
            if (sub_hi < sub_lo) continue;
            Ival sub_s{sub_lo, sub_hi};
            double smid, srad; param_mid_rad(e0, e1, smid, srad);
            Ival e3_sub = (srad > 0.0) ? ((sub_s - Ival::pt(smid)) / Ival::pt(srad)) : Ival{0.0, 0.0};
            e3_sub.lo = std::max(-1.0, e3_sub.lo); e3_sub.hi = std::min(1.0, e3_sub.hi);
            Ival G_sub = Ival::pt(enc.G_c0[ch][m]) + Ival::pt(enc.G_cs[ch][m]) * e3_sub;
            G_sub = {sub_dn(G_sub.lo, enc.G_rad[ch][m]), add_up(G_sub.hi, enc.G_rad[ch][m])};
            merge(G_sub / sub_s);
        }
    }
    if (s_iv.hi > 8.0) {
        double a = std::max(s_iv.lo, 8.0), eps_hi = div_up(1.0, a);
        double eps_lo = (s_iv.hi >= 1e150) ? 0.0 : div_dn(1.0, s_iv.hi);
        for (size_t m = 0; m + 1 < enc.eps_edges.size(); ++m) {
            double e0 = enc.eps_edges[m], e1 = enc.eps_edges[m + 1];
            if (e1 < eps_lo || e0 > eps_hi) continue;
            Ival sub_eps{std::max(eps_lo, e0), std::min(eps_hi, e1)};
            double emid, erad; param_mid_rad(e0, e1, emid, erad);
            Ival e3_sub = (erad > 0.0) ? ((sub_eps - Ival::pt(emid)) / Ival::pt(erad)) : Ival{0.0, 0.0};
            e3_sub.lo = std::max(-1.0, e3_sub.lo); e3_sub.hi = std::min(1.0, e3_sub.hi);
            Ival G_sub = Ival::pt(enc.G_eps_c0[ch][m]) + Ival::pt(enc.G_eps_cs[ch][m]) * e3_sub;
            G_sub = {sub_dn(G_sub.lo, enc.G_eps_rad[ch][m]), add_up(G_sub.hi, enc.G_eps_rad[ch][m])};
            merge(G_sub * sub_eps);
        }
    }
    if (!(res.lo <= res.hi && std::isfinite(res.lo) && std::isfinite(res.hi))) {
        std::fprintf(stderr, "FATAL: eval_h_chan_ival invalid on %s ch=%d\n", enc.spec.tag.c_str(), ch);
        std::exit(2);
    }
    return res;
}

// Enclose g_psi(v) = psi(sqrt(v)) - k_q v on any v_iv subset [0, inf), using exact convexity of psi(s)
// (psi''(s) >= 0, psi'(0) = 0) across 10^{-10}-accurate GL3+Jet6 scalar node enclosures psi_vals[m] on [0, 8].
Ival eval_gpsi_ival(const RowEnclosure3& enc, const Ival& v_iv) {
    Ival res{1e300, -1e300};
    auto merge = [&](const Ival& p) { res.lo = std::min(res.lo, p.lo); res.hi = std::max(res.hi, p.hi); };
    Ival bA = enc.spec.bA_iv(), bB = enc.spec.bB_iv();
    if (v_iv.lo <= 64.0 && (v_iv.lo < 64.0 || v_iv.hi <= 64.0)) {
        double sa = sqrt_dn(std::max(0.0, v_iv.lo));
        double sb = std::min(8.0, sqrt_up(std::min(64.0, v_iv.hi)));
        const auto& sn = enc.psi_s_nodes;
        int m0 = static_cast<int>(std::lower_bound(sn.begin(), sn.end(), sa) - sn.begin()) - 1;
        m0 = std::max(0, std::min(m0, static_cast<int>(sn.size()) - 2));
        for (int m = m0; m + 1 < static_cast<int>(sn.size()); ++m) {
            double e0 = sn[m], e1 = sn[m + 1];
            if (e0 > sb) break;
            if (e1 < sa) continue;
            double sub_lo = std::max(sa, e0), sub_hi = std::min(sb, e1);
            if (sub_hi < sub_lo) continue;
            Ival sub_s{sub_lo, sub_hi};
            double smid, srad; param_mid_rad(e0, e1, smid, srad);
            Ival e3_sub = (srad > 0.0) ? ((sub_s - Ival::pt(smid)) / Ival::pt(srad)) : Ival{0.0, 0.0};
            e3_sub.lo = std::max(-1.0, e3_sub.lo); e3_sub.hi = std::min(1.0, e3_sub.hi);

            Ival pm_hi = Ival::pt(enc.psi_vals[m].hi), pp_hi = Ival::pt(enc.psi_vals[m + 1].hi);
            Quad1D q_hi{0.0, 0.0, 0.0, 0.0};
            sp_iv(Ival::pt(0.5) * (pm_hi + pp_hi) - enc.kq_iv * ival_sqr(Ival::pt(smid)), q_hi.q0, q_hi.rad);
            sp_iv(Ival::pt(0.5) * (pp_hi - pm_hi) - Ival::pt(2.0) * enc.kq_iv * Ival::pt(smid) * Ival::pt(srad), q_hi.q1, q_hi.rad);
            sp_iv(-enc.kq_iv * ival_sqr(Ival::pt(srad)), q_hi.q2, q_hi.rad);

            Quad1D q_lo{0.0, 0.0, 0.0, 0.0};
            if (m == 0) {
                sp_iv(Ival::pt(enc.psi_vals[0].lo) - enc.kq_iv * ival_sqr(Ival::pt(smid)), q_lo.q0, q_lo.rad);
                sp_iv(-Ival::pt(2.0) * enc.kq_iv * Ival::pt(smid) * Ival::pt(srad), q_lo.q1, q_lo.rad);
                sp_iv(-enc.kq_iv * ival_sqr(Ival::pt(srad)), q_lo.q2, q_lo.rad);
            } else {
                Ival inv_prev = Ival::pt(1.0) / (Ival::pt(e0) - Ival::pt(sn[m - 1]));
                Ival d_prev = Ival::pt(enc.psi_vals[m].lo) - Ival::pt(enc.psi_vals[m - 1].hi);
                Ival slope_prev = d_prev * inv_prev;
                Ival c0_lin = Ival::pt(enc.psi_vals[m].lo) + slope_prev * (Ival::pt(smid) - Ival::pt(e0));
                Ival c1_lin = slope_prev * Ival::pt(srad);
                sp_iv(c0_lin - enc.kq_iv * ival_sqr(Ival::pt(smid)), q_lo.q0, q_lo.rad);
                sp_iv(c1_lin - Ival::pt(2.0) * enc.kq_iv * Ival::pt(smid) * Ival::pt(srad), q_lo.q1, q_lo.rad);
                sp_iv(-enc.kq_iv * ival_sqr(Ival::pt(srad)), q_lo.q2, q_lo.rad);
            }
            merge({q_lo.eval_sub(e3_sub).lo, q_hi.eval_sub(e3_sub).hi});
        }
    }
    if (v_iv.hi > 64.0) {
        Ival sub_v{std::max(64.0, v_iv.lo), v_iv.hi};
        Ival ds = ival_sqrt(sub_v) - Ival::pt(8.0);
        Ival psi8_iv = enc.psi_vals.back();
        Ival ps8_p = Ival::pt(8.0) * (eval_h_chan_ival(enc, 2, {64.0, 64.0})
                                    - bA * eval_h_chan_ival(enc, 0, {64.0, 64.0})
                                    - bB * eval_h_chan_ival(enc, 1, {64.0, 64.0}));
        Ival psi_ext{add_dn(psi8_iv.lo, mul_dn(std::max(0.0, ps8_p.lo), ds.lo)),
                     add_up(psi8_iv.hi, mul_up(enc.Ls_iv.hi, ds.hi))};
        merge(psi_ext - enc.kq_iv * sub_v);
    }
    return res;
}

RowEnclosure3 enclose_row_3chan(const RowSpecG80& row) {
    std::fesetround(FE_UPWARD);
    const Ival inv_sqrt2  = Ival::pt(1.0) / ival_sqrt(Ival::pt(2.0));
    const Ival inv_sqrt12 = Ival::pt(1.0) / ival_sqrt(Ival::pt(12.0));
    Ival c2 = row.nu5_iv() * inv_sqrt12;
    Ival c1 = row.beta_iv() - Ival::pt(6.0) * c2;
    Ival c0 = row.l_iv() - Ival::pt(2.0) * row.beta_iv() + Ival::pt(6.0) * c2;
    Ival a0_D = Ival::pt(1.0) + row.bA_iv();
    Ival a2_C = -(row.bA_iv() + row.bB_iv() * inv_sqrt2);
    Ival a2_S = -(row.bA_iv() - row.bB_iv() * inv_sqrt2);
    Ival bB_s2 = row.bB_iv() * inv_sqrt2;
    Ival min_PL = (c1.lo >= 0.0) ? c0 : ival_min(c0, c0 - ival_sqr(c1) / (Ival::pt(4.0) * c2));
    Ival L_out = Ival::pt(6.75) * (c0 + c1 * Ival::pt(45.5625) + c2 * Ival::pt(45.5625 * 45.5625));
    Ival D_out = (Ival::pt(1.0) + ival_abs(row.bA_iv()))
               + (ival_abs(row.bA_iv()) + ival_abs(row.bB_iv()) * inv_sqrt2) * Ival::pt(45.5625);
    if (min_PL.lo <= 0.45 || c0.lo <= 0.45 || c0.hi > 1.0 || c1.lo <= 0.0 || c1.hi > 0.3 || c2.lo <= 0.0 || c2.hi > 0.02 ||
        (c2 * Ival::pt(45.5625 * 45.5625) - c0).lo <= 0.0 ||
        row.bA_num >= 0 || a0_D.lo <= 0.9 || a2_C.lo <= 0.0 || a2_S.lo <= 0.0 ||
        (Ival::pt(1.0) + ival_abs(row.bA_iv())).hi > 1.2 ||
        (ival_abs(row.bA_iv()) + ival_abs(row.bB_iv()) * inv_sqrt2).hi > 0.3 ||
        L_out.lo <= mul_up(1.2, mul_up(8.6, D_out.hi))) {
        std::fprintf(stderr, "FATAL: row %s failed positivity/tail preconditions (min_PL.lo=%g)\n", row.tag.c_str(), min_PL.lo);
        std::exit(2);
    }

    RowEnclosure3 enc;
    enc.spec = row;
    enc.s1 = std::ldexp(3.0, -6); // 3/64 = 0.046875 (< s_cap_lo on all rows)

    // Zero-pow radial (NR=72 on [0, 7]: quadratic q^2) and angular (NT=60 on [0, pi_lo]) grids:
    const int NR = 72, NT = 60;
    std::vector<double> r_pol_ed(NR + 1), th_pol_ed(NT + 1);
    r_pol_ed[0] = 0.0; r_pol_ed[NR] = 7.0;
    for (int i = 1; i < NR; ++i) {
        double q = div_dn(static_cast<double>(i), static_cast<double>(NR));
        r_pol_ed[i] = mul_dn(7.0, mul_dn(q, q));
    }
    th_pol_ed[0] = 0.0;
    for (int j = 1; j <= NT; ++j) th_pol_ed[j] = mul_dn(PI_IVAL.lo, div_dn(static_cast<double>(j), static_cast<double>(NT)));
    std::vector<PrecompRad3> rad_grid(NR);
    std::vector<PrecompAng3> ang_grid(NT);
    for (int i = 0; i < NR; ++i) rad_grid[i] = make_radial3(row, {r_pol_ed[i], r_pol_ed[i + 1]});
    for (int j = 0; j < NT; ++j) ang_grid[j] = make_angular3({th_pol_ed[j], th_pol_ed[j + 1]});

    const double dpi_hi = sub_up(PI_IVAL.hi, PI_IVAL.lo);
    const double R7_G_TAIL = add_up((Ival::pt(204.0) * ival_exp(Ival::pt(-49.0))).hi,
                                    ((Ival::pt(8.0) / PI_IVAL) * Ival::pt(dpi_hi)).hi);
    const double R7_HP_TAIL = add_up(((Ival::pt(102.0) + Ival::pt(14700.0) * PI_IVAL) * ival_exp(Ival::pt(-49.0))).hi,
                                     ((Ival::pt(2.0) / PI_IVAL) * Ival::pt(dpi_hi)).hi);

    auto s_pt_ival = [&](double r) -> Ival {
        Ival rv = Ival::pt(r), t2 = ival_sqr(rv);
        return (rv * (c0 + c1 * t2 + c2 * ival_sqr(t2))) / (a0_D + a2_C * t2);
    };
    enc.rs_cap = 0.098;
    enc.s_cap_lo = s_pt_ival(enc.rs_cap).lo;
    if (enc.s1 >= enc.s_cap_lo) { std::fprintf(stderr, "FATAL: s1=%g >= s_cap_lo=%g\n", enc.s1, enc.s_cap_lo); std::exit(2); }

    // Origin jet collar [0, rs_cap] + Cauchy disk tail at Rmax0 = 8.5:
    {
        const double Rmax0 = 8.5;
        const Ival R_star = Ival::pt(enc.rs_cap) + Ival::pt(1.0) / Ival::pt(3.0);
        const Ival R_star2 = ival_sqr(R_star), R_star4 = ival_sqr(R_star2);
        const Ival C_min_star = a0_D - a2_C * R_star2;
        if (C_min_star.lo <= 0.5) { std::fprintf(stderr, "FATAL: C_min_star\n"); std::exit(2); }
        const Ival S_star = (R_star * (c0 + c1 * R_star2 + c2 * R_star4)) / C_min_star;
        const Ival R0_iv = Ival::pt(Rmax0), rat_R = R_star / R0_iv;
        const Ival one_p_rat2 = ival_sqr(Ival::pt(1.0) + rat_R);
        const Ival D_coef = (Ival::pt(1.0) + ival_abs(row.bA_iv()))
                          + (ival_abs(row.bA_iv()) + ival_abs(row.bB_iv()) * inv_sqrt2) * ival_sqr(R0_iv + R_star);
        const Ival PL_R0 = c0 + c1 * ival_sqr(R0_iv) + c2 * ival_sqr(ival_sqr(R0_iv));
        const double q_max = (rat_R * ival_sqr(one_p_rat2)
                            + (Ival::pt(2.0) * rat_R + ival_sqr(rat_R)) * (Ival::pt(1.0) + one_p_rat2)
                            + (S_star * D_coef) / (R0_iv * PL_R0)).hi;
        const double kappa_max = add_up(mul_up(2.0, q_max), mul_up(q_max, q_max));
        if (kappa_max >= 0.85) { std::fprintf(stderr, "FATAL: kappa_max=%g\n", kappa_max); std::exit(2); }
        const Ival sqrt2_iv = ival_sqrt(Ival::pt(2.0));
        const double M_ph = div_up(mul_up(sqrt2_iv.hi, add_up(1.0, q_max)), sqrt_dn(sub_dn(1.0, kappa_max)));
        const Ival u0_iv = R0_iv - R_star, u0_2 = ival_sqr(u0_iv);
        const Ival K_poly = sqrt2_iv * ((u0_iv + R_star) * ival_sqr(u0_iv + Ival::pt(2.0) * R_star)) / u0_2
                          + (u0_iv + R_star) / (u0_2 * u0_iv);
        const Ival cauchy_base = Ival::pt(4.0) * Ival::pt(M_ph) * ival_exp(Ival::pt(2.0) * R_star2)
                               * K_poly * (Ival::pt(0.5) * (u0_2 + Ival::pt(1.0)) * ival_exp(-u0_2));
        const double tail_j1 = mul_up(3.0, cauchy_base.hi);
        const double tail_j3 = mul_up(27.0, cauchy_base.hi);
        const double tail_j5 = mul_up(243.0, cauchy_base.hi);

        using J3A = Jet1D<Aff2, 3>;
        const int NR0_J = 1600, NP0_HALF = 8;
        J3A rs0 = J3A::var(Aff2::cst({0.0, 0.0}), Aff2::cst({1.0, 1.0})), Ts0 = rs0 * rs0;
        J3A Ps0 = J3A::cst(Aff2::cst(c0)) + J3A::cst(Aff2::cst(c1)) * Ts0;
        J3A Cs0 = J3A::cst(Aff2::cst(a0_D)) + J3A::cst(Aff2::cst(a2_C)) * Ts0;
        J3A s0_j = rs0 * (Ps0 * j3a_inv(Cs0, a0_D.lo));
        std::vector<Aff2> a_sin(NP0_HALF), a_cos(NP0_HALF);
        for (int j = 0; j < NP0_HALF; ++j) {
            Ival s_t, c_t;
            ival_sincos_0_pi(PI_IVAL * Ival::pt((2.0 * j + 1.0) / (4.0 * NP0_HALF)), s_t, c_t);
            a_sin[j] = Aff2::cst(s_t); a_cos[j] = Aff2::cst(c_t);
        }
        std::array<Ival, 3> acc1{{{0,0},{0,0},{0,0}}}, acc3{{{0,0},{0,0},{0,0}}};
        double pl2_min = mul_dn(min_PL.lo, min_PL.lo);
        for (int i = 0; i < NR0_J; ++i) {
            Ival rho_iv{Rmax0 * (static_cast<double>(i) / NR0_J), Rmax0 * (static_cast<double>(i + 1) / NR0_J)};
            double tlo_cell = mul_dn(rho_iv.lo, rho_iv.lo);
            J3A rho = J3A::cst(Aff2::var1(rho_iv)), rho2 = rho * rho;
            for (int j = 0; j < NP0_HALF; ++j) {
                J3A sA = J3A::cst({0,0,0,0}), sB = J3A::cst({0,0,0,0}), s0c = J3A::cst({0,0,0,0});
                for (int sgn : {+1, -1}) {
                    J3A gam = J3A::cst(sgn > 0 ? a_cos[j] : -a_cos[j]), sig = J3A::cst(a_sin[j]);
                    J3A zx = rs0 + rho * gam, zy = rho * sig;
                    J3A T = Ts0 + J3A::cst(Aff2::cst({2.0, 2.0})) * rs0 * rho * gam + rho2;
                    J3A Delta = J3A::cst(Aff2::cst({2.0, 2.0})) * rs0 * gam + rho;
                    J3A QL = J3A::cst(Aff2::cst(c1)) + J3A::cst(Aff2::cst(c2)) * (J3A::cst(Aff2::cst({2.0, 2.0})) * Ts0 + rho * Delta);
                    J3A Bx = Ps0 + (rho + rs0 * gam) * (Delta * QL)
                           + s0_j * (J3A::cst(Aff2::cst(row.bA_iv())) * Delta * gam
                                   + J3A::cst(Aff2::cst(bB_s2)) * (J3A::cst(Aff2::cst({2.0, 2.0})) * rs0 + rho * gam));
                    J3A By = (J3A::cst({0,0,0,0}) - rs0 * sig) * (Delta * QL)
                           + s0_j * (J3A::cst(Aff2::cst(-row.bA_iv())) * Delta * sig + J3A::cst(Aff2::cst(bB_s2)) * (rho * sig));
                    J3A invB = j3a_inv(j3a_sqrt(Bx * Bx + By * By, pl2_min), min_PL.lo);
                    J3A qhx = Bx * invB, qhy = By * invB;
                    J3A phx = gam * qhx - sig * qhy, phy = sig * qhx + gam * qhy;
                    J3A wg = j3a_exp_neg(T, tlo_cell) * rho;
                    J3A wA = T - J3A::cst(Aff2::cst({1.0, 1.0}));
                    J3A uB = (Ts0 + J3A::cst(Aff2::cst({2.0, 2.0})) * rs0 * rho * gam
                            + rho2 * (J3A::cst(Aff2::cst({2.0, 2.0})) * gam * gam - J3A::cst(Aff2::cst({1.0, 1.0}))))
                           * J3A::cst(Aff2::cst(inv_sqrt2));
                    J3A vB = J3A::cst(Aff2::cst(Ival::pt(2.0) * inv_sqrt2)) * zx * zy;
                    sA = sA + wg * wA * phx;
                    sB = sB + wg * (uB * phx + vB * phy);
                    s0c = s0c + wg * phx;
                }
                Ival sc = Ival::pt(-4.0 / (2.0 * NP0_HALF)) * rho_iv.len_ival();
                acc1[0] = acc1[0] + sc * sA.c[1].integral(); acc3[0] = acc3[0] + sc * sA.c[3].integral();
                acc1[1] = acc1[1] + sc * sB.c[1].integral(); acc3[1] = acc3[1] + sc * sB.c[3].integral();
                acc1[2] = acc1[2] + sc * s0c.c[1].integral(); acc3[2] = acc3[2] + sc * s0c.c[3].integral();
            }
        }
        for (int c = 0; c < 3; ++c) {
            enc.c1_0[c] = {sub_dn(acc1[c].lo, tail_j1), add_up(acc1[c].hi, tail_j1)};
            enc.c3_0[c] = {sub_dn(acc3[c].lo, tail_j3), add_up(acc3[c].hi, tail_j3)};
        }

        using J5I = Jet1D<Ival, 5>;
        const int NR5_J = 144, NP5_J = 36;
        J5I rs5 = J5I::var({0.0, enc.rs_cap}, {1.0, 1.0}), Ts5 = rs5 * rs5;
        J5I Ps5 = J5I::cst(c0) + J5I::cst(c1) * Ts5 + J5I::cst(c2) * (Ts5 * Ts5);
        J5I Cs5 = J5I::cst(a0_D) + J5I::cst(a2_C) * Ts5;
        J5I s5_j = rs5 * Ps5 * j5i_inv(Cs5);
        std::vector<double> rho5_ed(NR5_J + 1);
        rho5_ed[0] = 0.0; rho5_ed[NR5_J] = Rmax0;
        for (int i = 1; i < NR5_J; ++i) {
            double q = div_dn(static_cast<double>(i), static_cast<double>(NR5_J));
            rho5_ed[i] = mul_dn(Rmax0, mul_dn(q, sqrt_dn(q))); // q^{1.5}, zero pow!
        }
        std::array<Ival, 3> accC5{{{0,0},{0,0},{0,0}}};
        for (int i = 0; i < NR5_J; ++i) {
            Ival rho_iv{rho5_ed[i], rho5_ed[i + 1]};
            J5I rho = J5I::cst(rho_iv), rho2 = rho * rho;
            for (int j = 0; j < NP5_J; ++j) {
                Ival psi_iv{mul_dn(0.5, mul_dn(PI_IVAL.lo, static_cast<double>(j) / NP5_J)),
                            mul_up(0.5, mul_up(PI_IVAL.hi, static_cast<double>(j + 1) / NP5_J))}, sb, cb;
                ival_sincos_0_pi(psi_iv, sb, cb); cb.lo = std::max(0.0, cb.lo);
                J5I sA = J5I::cst({0,0}), sB = J5I::cst({0,0}), s0c = J5I::cst({0,0});
                for (int sgn : {+1, -1}) {
                    J5I gam = J5I::cst(sgn > 0 ? cb : -cb), sig = J5I::cst(sb);
                    J5I zx = rs5 + rho * gam, zy = rho * sig;
                    J5I T = Ts5 + J5I::cst({2.0, 2.0}) * rs5 * rho * gam + rho2;
                    J5I Delta = J5I::cst({2.0, 2.0}) * rs5 * gam + rho;
                    J5I QL = J5I::cst(c1) + J5I::cst(c2) * (J5I::cst({2.0, 2.0}) * Ts5 + rho * Delta);
                    J5I Bx = Ps5 + (rho + rs5 * gam) * (Delta * QL)
                           + s5_j * (J5I::cst(row.bA_iv()) * Delta * gam
                                   + J5I::cst(bB_s2) * (J5I::cst({2.0, 2.0}) * rs5 + rho * gam));
                    J5I By = (J5I::cst({0,0}) - rs5 * sig) * (Delta * QL)
                           + s5_j * (J5I::cst(-row.bA_iv()) * Delta * sig + J5I::cst(bB_s2) * (rho * sig));
                    J5I B2 = Bx * Bx + By * By;
                    if (B2.c[0].lo <= 0.0) { std::fprintf(stderr, "FATAL: J5I B2\n"); std::exit(2); }
                    J5I invB = j5i_inv(j5i_sqrt(B2));
                    J5I qhx = Bx * invB, qhy = By * invB;
                    J5I phx = gam * qhx - sig * qhy, phy = sig * qhx + gam * qhy;
                    J5I wg = j5i_exp_neg(T) * rho;
                    J5I wA = T - J5I::cst({1.0, 1.0});
                    J5I uB = (Ts5 + J5I::cst({2.0, 2.0}) * rs5 * rho * gam
                            + rho2 * (J5I::cst({2.0, 2.0}) * gam * gam - J5I::cst({1.0, 1.0}))) * J5I::cst(inv_sqrt2);
                    J5I vB = J5I::cst(Ival::pt(2.0) * inv_sqrt2) * zx * zy;
                    sA = sA + wg * wA * phx;
                    sB = sB + wg * (uB * phx + vB * phy);
                    s0c = s0c + wg * phx;
                }
                Ival sc = Ival::pt(-4.0 / (2.0 * NP5_J)) * rho_iv.len_ival();
                accC5[0] = accC5[0] + sc * sA.c[5];
                accC5[1] = accC5[1] + sc * sB.c[5];
                accC5[2] = accC5[2] + sc * s0c.c[5];
            }
        }
        for (int c = 0; c < 3; ++c) enc.C5[c] = {sub_dn(accC5[c].lo, tail_j5), add_up(accC5[c].hi, tail_j5)};

        Ival r_s1{0.0, enc.rs_cap};
        for (int it = 0; it < 4; ++it) {
            Ival Ts = ival_sqr(r_s1);
            Ival Q = (c0 + c1 * Ts + c2 * ival_sqr(Ts)) / (a0_D + a2_C * Ts);
            r_s1 = {0.0, std::min(enc.rs_cap, (Ival{0.0, enc.s1} / Q).hi)};
        }
        Ival Ts1 = ival_sqr(r_s1);
        Ival Qs1 = (c0 + c1 * Ts1 + c2 * ival_sqr(Ts1)) / (a0_D + a2_C * Ts1);
        for (int c = 0; c < 3; ++c) {
            enc.h_zero_tube[c] = (enc.c1_0[c] + enc.c3_0[c] * Ts1 + enc.C5[c] * ival_sqr(Ts1)) / Qs1;
        }
    }

    // Zero-pow dyadic s_edges on [s1, 8.0]:
    auto snap_s = [](double v) -> double { return std::ldexp(std::round(v * 65536.0), -16); };
    enc.s_edges.push_back(enc.s1);
    for (int k = -4; k <= -2; ++k) {
        double a = std::ldexp(1.0, k - 1), b = std::ldexp(1.0, k);
        int sub = (k >= -5) ? 8 : 4;
        for (int j = 1; j <= sub; ++j) {
            double sv = snap_s(a + (b - a) * (static_cast<double>(j) / sub));
            if (sv > enc.s_edges.back()) enc.s_edges.push_back(sv);
        }
    }
    const int NS2 = 96, NS3 = 48;
    for (int i = 1; i <= NS2; ++i) {
        double sv = snap_s(0.25 + (2.5 - 0.25) * (static_cast<double>(i) / NS2));
        if (sv > enc.s_edges.back()) enc.s_edges.push_back(sv);
    }
    for (int i = 1; i <= NS3; ++i) {
        double sv = snap_s(2.5 + (8.0 - 2.5) * (static_cast<double>(i) / NS3));
        if (sv > enc.s_edges.back()) enc.s_edges.push_back(sv);
    }
    int NS = static_cast<int>(enc.s_edges.size()) - 1;
    for (int c = 0; c < 3; ++c) {
        enc.G_c0[c].resize(NS); enc.G_cs[c].resize(NS); enc.G_rad[c].resize(NS);
    }
    for (int m = 0; m < NS; ++m) {
        Ival s_iv{enc.s_edges[m], enc.s_edges[m + 1]};
        PolarAccum3 acc;
        for (int i = 0; i < NR; ++i)
            for (int j = 0; j < NT; ++j) integrate_polar_cell3(row, rad_grid[i], ang_grid[j], s_iv, false, 0, acc);
        for (int c = 0; c < 3; ++c) {
            enc.G_c0[c][m] = acc.ch[c].c0; enc.G_cs[c][m] = acc.ch[c].c3; enc.G_rad[c][m] = add_up(acc.ch[c].rad, R7_G_TAIL);
        }
    }

    // Remove old Poly3Q dpsi block here (computed right after psi0_iv below)

    const int NE = 20, NT_HP = 48;
    std::vector<PrecompAng3> ang_hp_grid(NT_HP);
    for (int j = 0; j < NT_HP; ++j) {
        double ta = mul_dn(0.5, mul_dn(PI_IVAL.lo, div_dn(static_cast<double>(j), static_cast<double>(NT_HP))));
        double tb = mul_dn(0.5, mul_dn(PI_IVAL.lo, div_dn(static_cast<double>(j + 1), static_cast<double>(NT_HP))));
        ang_hp_grid[j] = make_angular3({ta, tb});
    }
    enc.eps_edges.resize(NE + 1);
    for (int m = 0; m <= NE; ++m) enc.eps_edges[m] = 0.125 * (static_cast<double>(m) / NE);
    for (int c = 0; c < 3; ++c) {
        enc.G_eps_c0[c].resize(NE); enc.G_eps_cs[c].resize(NE); enc.G_eps_rad[c].resize(NE);
        enc.P_eps_c0[c].resize(NE); enc.P_eps_cs[c].resize(NE); enc.P_eps_rad[c].resize(NE);
    }
    for (int m = 0; m < NE; ++m) {
        Ival eps_iv{enc.eps_edges[m], enc.eps_edges[m + 1]};
        PolarAccum3 accG, accP;
        for (int i = 0; i < NR; ++i) {
            for (int j = 0; j < NT; ++j) integrate_polar_cell3(row, rad_grid[i], ang_grid[j], eps_iv, true, 0, accG);
            for (int j = 0; j < NT_HP; ++j) integrate_hp_polar_cell3(row, rad_grid[i], ang_hp_grid[j], eps_iv, true, 0, accP);
        }
        for (int c = 0; c < 3; ++c) {
            enc.G_eps_c0[c][m] = accG.ch[c].c0; enc.G_eps_cs[c][m] = accG.ch[c].c3; enc.G_eps_rad[c][m] = add_up(accG.ch[c].rad, R7_G_TAIL);
            enc.P_eps_c0[c][m] = accP.ch[c].c0; enc.P_eps_cs[c][m] = accP.ch[c].c3; enc.P_eps_rad[c][m] = add_up(accP.ch[c].rad, R7_HP_TAIL);
        }
    }

    // Scalar row potential constants initialized before vortex loop:
    Ival rt_pi = ival_sqrt(PI_IVAL);
    enc.psi0_iv = rt_pi * (c0 + Ival::pt(1.5) * c1 + Ival::pt(3.75) * c2);
    enc.Ls_iv = Ival::pt(2.0) * ival_sqrt(Ival::pt(1.0) + ival_sqr(row.bA_iv()) + ival_sqr(row.bB_iv()));
    Ival p1_iv = Ival::from_rat(5, 4), eta_iv = Ival::from_rat(341, 2500);
    enc.kq_iv = p1_iv - (ival_sqr(row.bA_iv()) + ival_sqr(row.bB_iv())) / eta_iv;
    enc.nu5_sq_eta_iv = ival_sqr(row.nu5_iv()) / eta_iv;
    Ival al0 = Ival::pt(1.0) + ival_abs(row.bA_iv());
    Ival al2 = ival_abs(row.bA_iv()) + ival_abs(row.bB_iv()) * inv_sqrt2;
    enc.C_psi2_hi = ((rt_pi / Ival::pt(min_PL.lo)) * (ival_sqr(al0) + al0 * al2 + Ival::pt(0.75) * ival_sqr(al2))).hi;

    // Vortex Poly3Q slabs on r_* in [0.035, rs_max]:
    double rs_lo_b = 2.0, rs_hi_b = 10.0;
    for (int it = 0; it < 60; ++it) {
        double mid = 0.5 * (rs_lo_b + rs_hi_b);
        if (s_pt_ival(mid).lo >= 8.01) rs_hi_b = mid;
        else rs_lo_b = mid;
    }
    double rs_min_v = 0.035, rs_max_v = rs_hi_b;
    const int NRS = 104;
    enc.rs_edges.resize(NRS + 1); enc.s_rs_pt_lo.resize(NRS + 1); enc.s_rs_pt_hi.resize(NRS + 1);
    for (int m = 0; m <= NRS; ++m) {
        double q = div_dn(static_cast<double>(m), static_cast<double>(NRS));
        double w = mul_dn(q, sqrt_dn(mul_dn(q, sqrt_dn(q)))); // q^{1.75}, zero pow!
        enc.rs_edges[m] = (m == NRS) ? rs_max_v : (rs_min_v + (rs_max_v - rs_min_v) * w);
        Ival sp = s_pt_ival(enc.rs_edges[m]);
        enc.s_rs_pt_lo[m] = sp.lo; enc.s_rs_pt_hi[m] = sp.hi;
    }
    if (enc.s_rs_pt_hi.front() >= enc.s_cap_lo || enc.s_rs_pt_lo.back() < 8.0) {
        std::fprintf(stderr, "FATAL: vortex slab coverage failed on %s\n", row.tag.c_str());
        std::exit(2);
    }
    enc.s_rs_mid_lo.resize(NRS); enc.s_rs_mid_hi.resize(NRS);
    enc.ds_rs_lo.resize(NRS); enc.ds_rs_hi.resize(NRS);
    for (int c = 0; c < 3; ++c) {
        enc.P_q0[c].resize(NRS); enc.P_q1[c].resize(NRS); enc.P_q2[c].resize(NRS); enc.P_rad[c].resize(NRS);
    }

    const int NP_V_ULTRA = 176, NP_V_FINE = 112, NP_V_COARSE = 72;
    std::vector<Poly3Q> v_sin_u(NP_V_ULTRA), v_cos_u(NP_V_ULTRA), v_sin_f(NP_V_FINE), v_cos_f(NP_V_FINE), v_sin_c(NP_V_COARSE), v_cos_c(NP_V_COARSE);
    std::vector<Ival> v_sin_bu(NP_V_ULTRA), v_cos_bu(NP_V_ULTRA), v_sin_bf(NP_V_FINE), v_cos_bf(NP_V_FINE), v_sin_bc(NP_V_COARSE), v_cos_bc(NP_V_COARSE);
    for (int j = 0; j < NP_V_ULTRA; ++j)
        p3_sincos_unit(static_cast<double>(j) / NP_V_ULTRA, static_cast<double>(j + 1) / NP_V_ULTRA, v_sin_u[j], v_cos_u[j], v_sin_bu[j], v_cos_bu[j]);
    for (int j = 0; j < NP_V_FINE; ++j)
        p3_sincos_unit(static_cast<double>(j) / NP_V_FINE, static_cast<double>(j + 1) / NP_V_FINE, v_sin_f[j], v_cos_f[j], v_sin_bf[j], v_cos_bf[j]);
    for (int j = 0; j < NP_V_COARSE; ++j)
        p3_sincos_unit(static_cast<double>(j) / NP_V_COARSE, static_cast<double>(j + 1) / NP_V_COARSE, v_sin_c[j], v_cos_c[j], v_sin_bc[j], v_cos_bc[j]);
    const double exp_mT0_hi = ival_exp(Ival::pt(-45.5625)).hi;

    for (int m = 0; m < NRS; ++m) {
        Ival rs_iv{enc.rs_edges[m], enc.rs_edges[m + 1]};
        double r_mid, r_rad_u; param_mid_rad(rs_iv.lo, rs_iv.hi, r_mid, r_rad_u); (void)r_rad_u;
        Ival smid_iv = s_pt_ival(r_mid);
        enc.s_rs_mid_lo[m] = smid_iv.lo; enc.s_rs_mid_hi[m] = smid_iv.hi;

        Ival Ts_b = ival_sqr(rs_iv), Ps_b = c0 + c1 * Ts_b + c2 * ival_sqr(Ts_b), Cs_b = a0_D + a2_C * Ts_b;
        Ival dPs_b = Ival::pt(2.0) * rs_iv * (c1 + Ival::pt(2.0) * c2 * Ts_b), dCs_b = Ival::pt(2.0) * a2_C * rs_iv;
        Ival ds_b = ((Ps_b + rs_iv * dPs_b) * Cs_b - rs_iv * Ps_b * dCs_b) / ival_sqr(Cs_b);
        if (ds_b.lo <= 0.0) { std::fprintf(stderr, "FATAL: slab ds_b <= 0\n"); std::exit(2); }
        // Since s'(r) >= ds_b.lo > 0 across rs_iv, s(r) is strictly increasing on rs_iv:
        Ival s_b{enc.s_rs_pt_lo[m], enc.s_rs_pt_hi[m + 1]};
        if (s_b.hi > 8.6) { std::fprintf(stderr, "FATAL: slab s_b.hi=%g > 8.6\n", s_b.hi); std::exit(2); }
        enc.ds_rs_lo[m] = ds_b.lo; enc.ds_rs_hi[m] = ds_b.hi;
        double S_rat = div_up(s_b.hi, ds_b.lo), T0_v = 45.5625;
        double mom2 = add_up(mul_up(T0_v, T0_v), add_up(mul_up(4.0, T0_v), 4.0)), mom1 = add_up(T0_v, 2.0);
        double vortex_tail_hi = mul_up(add_up(mul_up(div_up(mul_up(2.0, S_rat), 6.75), mom2),
                                              mul_up(add_up(mul_up(6.4, S_rat), 6.0), mom1)), exp_mT0_hi);

        Poly3Q rs = Poly3Q::var3(rs_iv), Ts = p3_mul(rs, rs), Ts2 = p3_mul(Ts, Ts);
        Poly3Q Ps = p3_add(Poly3Q::cst(c0), p3_add(p3_scale(c1, Ts), p3_scale(c2, Ts2)));
        Poly3Q dPs = p3_mul(p3_scale(Ival::pt(2.0), rs), p3_add(Poly3Q::cst(c1), p3_scale(Ival::pt(2.0) * c2, Ts)));
        Poly3Q Cs = p3_add(Poly3Q::cst(a0_D), p3_scale(a2_C, Ts));
        Poly3Q dCs = p3_scale(Ival::pt(2.0) * a2_C, rs);
        Poly3Q invCs = p3_inv(Cs, Cs_b.lo);
        Poly3Q s_p = p3_mul(p3_mul(rs, Ps), invCs);
        Poly3Q ds_p = p3_mul(p3_sub(p3_mul(p3_add(Ps, p3_mul(rs, dPs)), Cs), p3_mul(p3_mul(rs, Ps), dCs)), p3_mul(invCs, invCs));
        Poly3Q s_over_ds = p3_mul(s_p, p3_inv(ds_p, ds_b.lo));

        VortexCtx3 ctx{row.bA_iv(), inv_sqrt2, c0, c1, c2, a0_D, a2_C, bB_s2,
                       rs_iv, Ts_b, Ps_b, Cs_b, s_b, rs, Ts, Ps, dPs, s_p, ds_p, s_over_ds};
        bool use_ultra = (rs_iv.hi <= 0.24);
        bool use_fine  = (!use_ultra && rs_iv.hi <= 1.20);
        int nr1 = use_ultra ? 208 : (use_fine ? 120 : 68);
        int nr2 = use_ultra ? 44  : (use_fine ? 36  : 26);
        int npv = use_ultra ? NP_V_ULTRA : (use_fine ? NP_V_FINE : NP_V_COARSE);
        const auto& vsin = use_ultra ? v_sin_u : (use_fine ? v_sin_f : v_sin_c);
        const auto& vcos = use_ultra ? v_cos_u : (use_fine ? v_cos_f : v_cos_c);
        const auto& vsin_b = use_ultra ? v_sin_bu : (use_fine ? v_sin_bf : v_sin_bc);
        const auto& vcos_b = use_ultra ? v_cos_bu : (use_fine ? v_cos_bf : v_cos_bc);

        double Rmid = rs_iv.hi + 3.25, Rmax = std::ceil((rs_iv.hi + 6.75) * 4.0) * 0.25;
        std::vector<double> rv_ed(nr1 + nr2 + 1);
        rv_ed[0] = 0.0; rv_ed[nr1] = Rmid; rv_ed[nr1 + nr2] = Rmax;
        for (int i = 1; i < nr1; ++i) rv_ed[i] = Rmid * (static_cast<double>(i) / nr1);
        for (int i = 1; i < nr2; ++i) rv_ed[nr1 + i] = Rmid + (Rmax - Rmid) * (static_cast<double>(i) / nr2);
        std::array<Quad1D, 3> accP{{{0,0,0,0}, {0,0,0,0}, {0,0,0,0}}};
        for (int i = 0; i < nr1 + nr2; ++i) {
            Ival rho_iv{rv_ed[i], rv_ed[i + 1]};
            for (int j = 0; j < npv; ++j) {
                integrate_vortex_cell3(ctx, rho_iv, static_cast<double>(j) / npv, static_cast<double>(j + 1) / npv,
                                       vsin[j], vcos[j], vsin_b[j], vcos_b[j], 0, accP);
            }
        }
        for (int c = 0; c < 3; ++c) {
            enc.P_q0[c][m] = accP[c].q0; enc.P_q1[c][m] = accP[c].q1; enc.P_q2[c][m] = accP[c].q2;
            enc.P_rad[c][m] = add_up(accP[c].rad, vortex_tail_hi);
        }
    }

    // Precompute w_edges on [0, 256] (zero pow!):
    const int NW0 = 32, NW1 = 160, NW2 = 128, NW3 = 64;
    enc.w_edges.push_back(0.0);
    for (int i = 1; i <= NW0; ++i) {
        double q = div_dn(static_cast<double>(i), static_cast<double>(NW0));
        enc.w_edges.push_back((1.0 / 256.0) * mul_dn(q, sqrt_dn(q)));
    }
    enc.w_edges.back() = 1.0 / 256.0;
    for (int i = 1; i <= NW1; ++i) {
        double q = div_dn(static_cast<double>(i), static_cast<double>(NW1));
        enc.w_edges.push_back(1.0 / 256.0 + (4.0 - 1.0 / 256.0) * mul_dn(q, sqrt_dn(q)));
    }
    enc.w_edges.back() = 4.0;
    for (int i = 1; i <= NW2; ++i) enc.w_edges.push_back(4.0 + (64.0 - 4.0) * (static_cast<double>(i) / NW2));
    for (int i = 1; i <= NW3; ++i) enc.w_edges.push_back(64.0 + (256.0 - 64.0) * (static_cast<double>(i) / NW3));

    int NW = static_cast<int>(enc.w_edges.size()) - 1;
    for (int c = 0; c < 3; ++c) {
        enc.hp_pan[c].resize(NW);
        enc.G_inf[c] = {1e300, -1e300};
        enc.P_inf[c] = {1e300, -1e300};
        for (int m = 0; m < NE; ++m) {
            double g_sp = add_up(std::fabs(enc.G_eps_cs[c][m]), enc.G_eps_rad[c][m]);
            double p_sp = add_up(std::fabs(enc.P_eps_cs[c][m]), enc.P_eps_rad[c][m]);
            enc.G_inf[c] = ival_join(enc.G_inf[c], {sub_dn(enc.G_eps_c0[c][m], g_sp), add_up(enc.G_eps_c0[c][m], g_sp)});
            enc.P_inf[c] = ival_join(enc.P_inf[c], {sub_dn(enc.P_eps_c0[c][m], p_sp), add_up(enc.P_eps_c0[c][m], p_sp)});
        }
        double mhp = div_up(ival_abs(enc.P_inf[c]).hi, 4096.0);
        for (int j = 0; j < NW; ++j) {
            enc.hp_pan[c][j] = eval_hp_chan_ival(enc, c, {enc.w_edges[j], enc.w_edges[j + 1]});
            mhp = std::max(mhp, ival_abs(enc.hp_pan[c][j]).hi);
        }
        enc.M_hp_hi[c] = mhp;
        // Global caps on |h_c(v)|, |a_c(v)| = |h_c + v h_c'|, |b_c(v)| = |2 v h_c'|, |G_c(s)| across ALL v >= 0:
        double hmax = div_up(ival_abs(enc.G_inf[c]).hi, 16.0);
        double bmax = div_up(mul_up(2.0, ival_abs(enc.P_inf[c]).hi), 16.0);
        double amax = add_up(hmax, mul_up(0.5, bmax));
        for (int j = 0; j < NW; ++j) {
            Ival wiv{enc.w_edges[j], enc.w_edges[j + 1]};
            Ival hj = eval_h_chan_ival(enc, c, wiv);
            Ival vhp = wiv * enc.hp_pan[c][j];
            hmax = std::max(hmax, ival_abs(hj).hi);
            amax = std::max(amax, ival_abs(hj + vhp).hi);
            bmax = std::max(bmax, mul_up(2.0, ival_abs(vhp).hi));
        }
        enc.H_max_hi[c] = hmax;
        enc.A_max_hi[c] = amax;
        enc.B_max_hi[c] = bmax;
        enc.M_G0_hi[c]  = (c == 0 || c == 1 || c == 2) ? 2.0 : 2.0; // |G_c(s)| <= 2 E|w_c(z)| <= 2 ||w_c||_2 = 2!
    }

    // 10^{-9}-accurate GL3 + Jet6 Peano scalar node enclosures of psi(s_m) on [0, 8]:
    enc.psi_s_nodes.push_back(0.0);
    for (int k = 1; k <= 500; ++k) enc.psi_s_nodes.push_back(0.003 * k);           // [0, 1.50], ds = 0.003
    for (int k = 1; k <= 65;  ++k) enc.psi_s_nodes.push_back(1.50 + 0.02 * k);     // (1.50, 2.80], ds = 0.02
    for (int k = 1; k <= 65;  ++k) enc.psi_s_nodes.push_back(2.80 + 0.08 * k);     // (2.80, 8.00], ds = 0.08
    enc.psi_s_nodes.back() = 8.0;
    enc.psi_vals.resize(enc.psi_s_nodes.size());
    enc.psi_vals[0] = enc.psi0_iv;
    for (size_t b0 = 1; b0 < enc.psi_s_nodes.size(); b0 += 25) {
        size_t b1 = std::min(enc.psi_s_nodes.size(), b0 + 25);
        GL3_PSI.eval_psi_batch(c0, c1, c2, a0_D, a2_C, a2_S, row.bA_iv(), bB_s2, enc.psi_s_nodes, b0, b1, enc.psi_vals, 8.0e-10);
    }

    // Rigorous S5_lo = max_{u_cand} [int_0^36 Psi_5(sqrt(u_cand T)) e^{-T} dT + Psi_5(0) e^{-36} - k_q u_cand - nu5^2/eta]:
    // Since Psi_5(s) is even and convex on R (hence monotone nondecreasing on [0, inf)) and sqrt(T) is concave:
    // On [t_k, t_{k+1}] (x = t_{k+1}-t_k > 0), the conditional mean E[T - t_k | T in [t_k, t_{k+1}]] = 1 - x/(e^x - 1)
    // satisfies delta_k >= (x/2 + x^2/6)/(1 + x/2 + x^2/6) (from e^x - 1 > x + x^2/2 + x^3/6), so by concavity of sqrt(T)
    // E[sqrt(T) | [t_k, t_{k+1}]] >= sqrt(t_k) + (sqrt(t_{k+1}) - sqrt(t_k)) * (delta_k / x) =: r_k_lo,
    // and by Jensen's inequality on convex nondecreasing Psi_5, int_{t_k}^{t_{k+1}} e^{-T} Psi_5(sqrt(u T)) dT >= wt_k * Psi_5(sqrt(u) * r_k_lo).
    double best_S5_lo = sub_dn(enc.psi0_iv.lo, enc.nu5_sq_eta_iv.hi);
    double best_u_c = 0.0;
    const int NT_S5 = 8192;
    std::vector<double> t_ed(NT_S5 + 1), wt_pan_lo(NT_S5), rk_pan_lo(NT_S5);
    for (int k = 0; k <= NT_S5; ++k) {
        double q = div_dn(static_cast<double>(k), static_cast<double>(NT_S5));
        t_ed[k] = (k == NT_S5) ? 36.0 : mul_dn(36.0, mul_dn(q, q));
    }
    for (int k = 0; k < NT_S5; ++k) {
        Ival w = ival_exp(-Ival::pt(t_ed[k])) - ival_exp(-Ival::pt(t_ed[k + 1]));
        wt_pan_lo[k] = std::max(0.0, w.lo);
        double x_lo = sub_dn(t_ed[k + 1], t_ed[k]);
        double x_hi = sub_up(t_ed[k + 1], t_ed[k]);
        double s_lo = sqrt_dn(t_ed[k]);
        if (x_lo > 0.0) {
            // f(x) = (x/2 + x^2/6)/(1 + x/2 + x^2/6) is increasing in x >= 0 -> evaluate at x_lo!
            double poly_lo = add_dn(mul_dn(0.5, x_lo), div_dn(mul_dn(x_lo, x_lo), 6.0));
            double poly_hi = add_up(mul_up(0.5, x_lo), div_up(mul_up(x_lo, x_lo), 6.0));
            double delta_lo = div_dn(poly_lo, add_up(1.0, poly_hi));
            double frac_lo = std::min(1.0, div_dn(delta_lo, x_hi));
            double ds_lo = std::max(0.0, sub_dn(sqrt_dn(t_ed[k + 1]), sqrt_up(t_ed[k])));
            rk_pan_lo[k] = add_dn(s_lo, mul_dn(ds_lo, frac_lo));
        } else {
            rk_pan_lo[k] = s_lo;
        }
    }
    Ival e36 = ival_exp(Ival::pt(-36.0));
    const auto& sn = enc.psi_s_nodes;
    const size_t n_sn = sn.size();
    auto eval_psi_pt_lo = [&](double s_dn) -> double {
        if (s_dn <= 0.0) return enc.psi_vals[0].lo;
        if (s_dn >= 8.0) return enc.psi_vals.back().lo;
        size_t m = static_cast<size_t>(std::upper_bound(sn.begin(), sn.end(), s_dn) - sn.begin());
        if (m == 0) return enc.psi_vals[0].lo;
        --m;
        if (m >= n_sn - 1) return enc.psi_vals.back().lo;
        if (m == 0) return enc.psi_vals[0].lo;
        double d_prev_lo = sub_dn(enc.psi_vals[m].lo, enc.psi_vals[m - 1].hi);
        if (d_prev_lo <= 0.0) return enc.psi_vals[m].lo;
        double slope_lo = div_dn(d_prev_lo, sub_up(sn[m], sn[m - 1]));
        return add_dn(enc.psi_vals[m].lo, mul_dn(slope_lo, std::max(0.0, sub_dn(s_dn, sn[m]))));
    };
    auto eval_S5_cand = [&](double u_c) {
        if (u_c <= 0.0) return;
        double rt_u_lo = sqrt_dn(u_c);
        double acc_lo = 0.0;
        for (int k = 0; k < NT_S5; ++k) {
            double s_dn = mul_dn(rt_u_lo, rk_pan_lo[k]);
            acc_lo = add_dn(acc_lo, mul_dn(eval_psi_pt_lo(s_dn), wt_pan_lo[k]));
        }
        double tail_lo = mul_dn(enc.psi0_iv.lo, e36.lo);
        double cand_lo = sub_dn(sub_dn(add_dn(acc_lo, tail_lo), mul_up(enc.kq_iv.hi, u_c)), enc.nu5_sq_eta_iv.hi);
        if (cand_lo > best_S5_lo) { best_S5_lo = cand_lo; best_u_c = u_c; }
    };
    for (int ui = 1; ui <= 56; ++ui) eval_S5_cand(0.005 * ui);
    if (best_u_c > 0.0) {
        double u_base = best_u_c;
        for (int dj = -9; dj <= 9; ++dj) {
            if (dj != 0) eval_S5_cand(u_base + 0.0005 * dj);
        }
    }
    enc.S5_lo_iv = {best_S5_lo, best_S5_lo};
    return enc;
}

// Blended tilted sector helper: X_w = Gamma_X + sig_X(w) * Gamma_0
struct TiltedSector {
    const RowEnclosure3* enc;
    int base_ch; // 0 for A, 1 for B
    Ival sig_iv;

    Ival eval_h(const Ival& v_iv) const {
        return eval_h_chan_ival(*enc, base_ch, v_iv) + sig_iv * eval_h_chan_ival(*enc, 2, v_iv);
    }
    Ival eval_hp(const Ival& v_iv) const {
        return eval_hp_chan_ival(*enc, base_ch, v_iv) + sig_iv * eval_hp_chan_ival(*enc, 2, v_iv);
    }
    Ival eval_G_pos(const Ival& s_iv) const {
        return s_iv * eval_h(ival_sqr(s_iv));
    }
    Ival P_inf() const {
        return enc->P_inf[base_ch] + sig_iv * enc->P_inf[2];
    }
    double M_G0_hi() const {
        return add_up(2.0, mul_up(ival_abs(sig_iv).hi, 2.0));
    }
    double M_hp_hi() const {
        return add_up(enc->M_hp_hi[base_ch], mul_up(ival_abs(sig_iv).hi, enc->M_hp_hi[2]));
    }
};

struct FastKTableW {
    TiltedSector sec;
    Ival u_iv;
    std::vector<Ival> KP_nodes;
    Ival P_inf_iv;
};

FastKTableW build_k_table_w(const TiltedSector& sec, const Ival& u_iv) {
    FastKTableW kt{sec, u_iv, {}, sec.P_inf()};
    int NW = static_cast<int>(sec.enc->w_edges.size()) - 1;
    kt.KP_nodes.resize(NW + 1, {0.0, 0.0});
    Ival e40 = ival_exp(Ival::pt(-40.0)), one_m_e40 = Ival::pt(1.0) - e40;
    double inv_rt_lo = div_dn(1.0, sqrt_up(add_up(256.0, mul_up(40.0, u_iv.hi))));
    double inv_rt3_lo = mul_dn(inv_rt_lo, mul_dn(inv_rt_lo, inv_rt_lo));
    Ival kp_top = kt.P_inf_iv * Ival{inv_rt3_lo, 1.0 / 4096.0} * one_m_e40;
    double tail40 = mul_up(div_up(ival_abs(kt.P_inf_iv).hi, 4096.0), e40.hi);
    kt.KP_nodes[NW] = {sub_dn(kp_top.lo, tail40), add_up(kp_top.hi, tail40)};

    for (int j = NW - 1; j >= 0; --j) {
        Ival dw = Ival::pt(sec.enc->w_edges[j + 1]) - Ival::pt(sec.enc->w_edges[j]);
        Ival r_j = ival_exp(-(dw / u_iv));
        double r_lo = std::max(0.0, r_j.lo), r_hi = std::min(1.0, r_j.hi);
        Ival h = sec.enc->hp_pan[sec.base_ch][j] + sec.sig_iv * sec.enc->hp_pan[2][j];
        const Ival& K = kt.KP_nodes[j + 1];
        double kp_lo = (K.lo >= h.lo) ? add_dn(h.lo, mul_dn(r_lo, sub_dn(K.lo, h.lo)))
                                      : add_dn(K.lo, mul_dn(std::max(0.0, sub_dn(1.0, r_hi)), sub_dn(h.lo, K.lo)));
        double kp_hi = (K.hi >= h.hi) ? add_up(h.hi, mul_up(r_hi, sub_up(K.hi, h.hi)))
                                      : add_up(K.hi, mul_up(sub_up(1.0, r_lo), sub_up(h.hi, K.hi)));
        kt.KP_nodes[j] = {kp_lo, kp_hi};
    }
    return kt;
}

Ival eval_kp_w_ival(const FastKTableW& kt, const Ival& v_iv) {
    Ival res{1e300, -1e300};
    const auto& w_edges = kt.sec.enc->w_edges;
    int NW = static_cast<int>(w_edges.size()) - 1;
    if (v_iv.lo <= 256.0 && (v_iv.lo < 256.0 || v_iv.hi <= 256.0)) {
        double a = std::max(0.0, v_iv.lo), b = std::min(v_iv.hi, 256.0);
        int j0 = std::max(0, std::min(NW - 1, static_cast<int>(std::lower_bound(w_edges.begin(), w_edges.end(), a) - w_edges.begin()) - 1));
        int j1 = std::max(j0, std::min(NW - 1, static_cast<int>(std::upper_bound(w_edges.begin(), w_edges.end(), b) - w_edges.begin()) - 1));
        for (int j = j0; j <= j1; ++j) res = ival_join(res, ival_join(kt.KP_nodes[j], kt.KP_nodes[j + 1]));
    }
    if (v_iv.hi > 256.0) {
        double bnd = div_up(ival_abs(kt.P_inf_iv).hi, 4096.0);
        res = ival_join(res, {-bnd, bnd});
    }
    return res;
}

// Rigorous upper bound on C_FY = lam * u_hi + int_0^inf sup_{s >= 0}(sqrt(T)|G(s) - k s| - lam s^2) e^{-T} dT:
double eval_fenchel_young_hi(const TiltedSector& sec, const Ival& lam_iv, const Ival& k_iv, double u_hi) {
    if (lam_iv.lo <= 0.0) { std::fprintf(stderr, "FATAL: FY lam <= 0\n"); std::exit(2); }
    // Precompute |G(s) - k s|.hi and s_lo^2 on fine s-panels covering [0, 8]:
    const int NS_FY = 256;
    std::vector<double> d_hi(NS_FY), s2_lo(NS_FY);
    for (int i = 0; i < NS_FY; ++i) {
        double sa = 8.0 * (static_cast<double>(i) / NS_FY), sb = 8.0 * (static_cast<double>(i + 1) / NS_FY);
        Ival siv{sa, sb};
        Ival Gv = sec.eval_G_pos(siv);
        d_hi[i] = ival_abs(Gv - k_iv * siv).hi;
        s2_lo[i] = mul_dn(sa, sa);
    }
    double MG0 = sec.M_G0_hi(), k_abs = ival_abs(k_iv).hi;
    // Integrate over T in [0, 24] on 240 panels using monotonicity in sqrt(T) (evaluated at T_b):
    const int NT_FY = 240;
    double integral_hi = 0.0;
    for (int j = 0; j < NT_FY; ++j) {
        double ta = 24.0 * (static_cast<double>(j) / NT_FY), tb = 24.0 * (static_cast<double>(j + 1) / NT_FY);
        double rt_hi = sqrt_up(tb);
        double sup_s = 0.0;
        for (int i = 0; i < NS_FY; ++i) {
            sup_s = std::max(sup_s, sub_up(mul_up(rt_hi, d_hi[i]), mul_dn(lam_iv.lo, s2_lo[i])));
        }
        // Exterior s >= 8: sqrt(T)*(MG0 + |k|*s) - lam*s^2 maximized at s* = max(8, sqrt(T)*|k|/(2*lam.lo))
        if (div_up(mul_up(rt_hi, k_abs), mul_dn(2.0, lam_iv.lo)) <= 8.0) {
            sup_s = std::max(sup_s, sub_up(mul_up(rt_hi, add_up(MG0, mul_up(k_abs, 8.0))), mul_dn(lam_iv.lo, 64.0)));
        } else {
            // Exact peak at unconstrained s*: rt_hi*MG0 + T*k_abs^2/(4*lam.lo)
            sup_s = std::max(sup_s, add_up(mul_up(rt_hi, MG0), div_up(mul_up(tb, mul_up(k_abs, k_abs)), mul_dn(4.0, lam_iv.lo))));
        }
        double wt_hi = std::max(0.0, (ival_exp(-Ival::pt(ta)) - ival_exp(-Ival::pt(tb))).hi);
        integral_hi = add_up(integral_hi, mul_up(sup_s, wt_hi));
    }
    // Tail T >= 24: sup_{s>=0}(sqrt(T)(MG0 + |k|s) - lam s^2) <= sqrt(T) MG0 + T k^2 / (4 lam.lo);
    // For T >= 24, sqrt(T) <= T/4, int_24^inf T e^{-T} dT = 25 e^{-24}!
    double e24_hi = ival_exp(Ival::pt(-24.0)).hi;
    double tail24 = mul_up(add_up(mul_up(6.25, MG0), div_up(mul_up(25.0, mul_up(k_abs, k_abs)), mul_dn(4.0, lam_iv.lo))), e24_hi);
    return add_up(mul_up(lam_iv.hi, u_hi), add_up(integral_hi, tail24));
}

// Exact Cone-K quadratic conjugate Psi_K(A, B; lam_S, mu_S):
double eval_psi_cone_K_hi(const Ival& A_iv, const Ival& B_iv, const Ival& lamS, const Ival& muS) {
    auto eval_corner = [&](double a, double b) -> double {
        Ival A = Ival::pt(a), B = Ival::pt(b), absB = Ival::pt(std::fabs(b));
        double v_int = ((A * A) / lamS + (B * B) / muS).hi;
        Ival num_bd = ival_max(Ival::pt(0.0), lamS - A + absB);
        double v_bd = (Ival::pt(2.0) * A - lamS + ival_sqr(num_bd) / (lamS + muS)).hi;
        // Check interior feasibility muS*(lamS - A) >= lamS*|B|:
        if (sub_dn(mul_dn(muS.lo, sub_dn(lamS.lo, a)), mul_up(lamS.hi, std::fabs(b))) >= 0.0) return v_int;
        if (sub_up(mul_up(muS.hi, sub_up(lamS.hi, a)), mul_dn(lamS.lo, std::fabs(b))) < 0.0) return v_bd;
        return std::max(v_int, v_bd);
    };
    return std::max({eval_corner(A_iv.lo, B_iv.lo), eval_corner(A_iv.lo, B_iv.hi),
                     eval_corner(A_iv.hi, B_iv.lo), eval_corner(A_iv.hi, B_iv.hi)});
}

// Low-energy u = 1/10^6 Wick-junta control (analogue of CONTCELL §4.1 on g80 e1 = 4/5):
struct JuntaControl {
    std::string row_tag;
    Ival ratio_A_T1, ratio_A_T2;
    double r1_lhs_lo;
};

JuntaControl eval_junta_control(const RowEnclosure3& enc) {
    Ival u_iv = Ival::from_rat(1, 1000000LL);
    auto eval_tilt = [&](int64_t sA_n, int64_t sA_d) -> Ival {
        TiltedSector sec{&enc, 0, Ival::from_rat(sA_n, sA_d)};
        Ival h0 = sec.eval_h({0.0, 0.0}), m0 = sec.eval_hp({0.0, 0.0});
        FastKTableW kt = build_k_table_w(sec, u_iv);
        // Fine cubic grid on [0, 0.10] (covers all V = u * p(T) for T <= 56, max V = 0.08165)
        // for tight FTC enclosure of h(V) - h(0) - m0*V and tight backward recurrence for K'(V):
        const int NF = 256;
        const double W_TOP = 0.10;
        std::vector<double> wf(NF + 1);
        wf[0] = 0.0; wf[NF] = W_TOP;
        for (int k = 1; k < NF; ++k) {
            double q = div_dn(static_cast<double>(k), static_cast<double>(NF));
            wf[k] = mul_dn(W_TOP, mul_dn(q, mul_dn(q, q)));
        }
        std::vector<Ival> hp_f(NF), dh_f(NF + 1, {0.0, 0.0}), kp_f(NF + 1, {0.0, 0.0});
        for (int k = 0; k < NF; ++k) {
            hp_f[k] = sec.eval_hp({wf[k], wf[k + 1]});
            dh_f[k + 1] = dh_f[k] + Ival{sub_dn(wf[k + 1], wf[k]), sub_up(wf[k + 1], wf[k])} * (hp_f[k] - m0);
        }
        kp_f[NF] = eval_kp_w_ival(kt, {W_TOP, W_TOP});
        for (int k = NF - 1; k >= 0; --k) {
            Ival dw = Ival::pt(wf[k + 1]) - Ival::pt(wf[k]);
            Ival r_k = ival_exp(-(dw / u_iv));
            double r_lo = std::max(0.0, r_k.lo), r_hi = std::min(1.0, r_k.hi);
            const Ival& h = hp_f[k];
            const Ival& K = kp_f[k + 1];
            double k_lo = (K.lo >= h.lo) ? add_dn(h.lo, mul_dn(r_lo, sub_dn(K.lo, h.lo)))
                                         : add_dn(K.lo, mul_dn(std::max(0.0, sub_dn(1.0, r_hi)), sub_dn(h.lo, K.lo)));
            double k_hi = (K.hi >= h.hi) ? add_up(h.hi, mul_up(r_hi, sub_up(K.hi, h.hi)))
                                         : add_up(K.hi, mul_up(sub_up(1.0, r_lo), sub_up(h.hi, K.hi)));
            kp_f[k] = {k_lo, k_hi};
        }
        auto eval_dh_rem = [&](const Ival& V) -> Ival {
            if (V.hi <= W_TOP) {
                double a = std::max(0.0, V.lo), b = std::min(W_TOP, V.hi);
                int j0 = std::max(0, std::min(NF - 1, static_cast<int>(std::lower_bound(wf.begin(), wf.end(), a) - wf.begin()) - 1));
                int j1 = std::max(j0, std::min(NF - 1, static_cast<int>(std::upper_bound(wf.begin(), wf.end(), b) - wf.begin()) - 1));
                Ival res{1e300, -1e300};
                for (int j = j0; j <= j1; ++j) {
                    double l_lo = std::max(0.0, sub_dn(a, wf[j]));
                    double l_hi = std::max(l_lo, std::min(sub_up(wf[j + 1], wf[j]), sub_up(b, wf[j])));
                    res = ival_join(res, dh_f[j] + Ival{l_lo, l_hi} * (hp_f[j] - m0));
                }
                return res;
            }
            return sec.eval_h(V) - h0 - m0 * V;
        };
        auto eval_kp_fine = [&](const Ival& V) -> Ival {
            if (V.hi <= W_TOP) {
                double a = std::max(0.0, V.lo), b = std::min(W_TOP, V.hi);
                int j0 = std::max(0, std::min(NF - 1, static_cast<int>(std::lower_bound(wf.begin(), wf.end(), a) - wf.begin()) - 1));
                int j1 = std::max(j0, std::min(NF - 1, static_cast<int>(std::upper_bound(wf.begin(), wf.end(), b) - wf.begin()) - 1));
                Ival res{1e300, -1e300};
                for (int j = j0; j <= j1; ++j) res = ival_join(res, ival_join(kp_f[j], kp_f[j + 1]));
                return res;
            }
            return eval_kp_w_ival(kt, V);
        };
        const int NPAN = 8192;
        Ival c_rem{0,0}, D1{0,0}, D2{0,0};
        const Ival inv_s2 = Ival::pt(1.0) / ival_sqrt(Ival::pt(2.0));
        for (int i = 0; i < NPAN; ++i) {
            double qa = static_cast<double>(i) / NPAN, qb = static_cast<double>(i + 1) / NPAN;
            double ta = 56.0 * mul_dn(qa, sqrt_dn(qa)), tb = (i + 1 == NPAN) ? 56.0 : 56.0 * mul_dn(qb, sqrt_dn(qb));
            auto do_sub = [&](double a, double b) {
                if (b <= a) return;
                Ival T{a, b}, wt = ival_exp(-Ival::pt(a)) - ival_exp(-Ival::pt(b));
                Ival Tm2 = T - Ival::pt(2.0), pT = Ival::pt(0.5) * T * ival_sqr(Tm2), V = u_iv * pT;
                Ival dhr = eval_dh_rem(V);
                Ival dkp = eval_kp_fine(V) - m0;
                c_rem = c_rem + wt * (T * Tm2 * inv_s2) * dhr;
                D1 = D1 + wt * V * dkp;
                D2 = D2 + wt * V * ival_sqr(dkp);
            };
            if (ta < 2.0 && tb > 2.0) { do_sub(ta, 2.0); do_sub(2.0, tb); }
            else do_sub(ta, tb);
        }
        double e56 = ival_exp(Ival::pt(-56.0)).hi, mom5 = mul_up(2.0, mul_up(56.0*56.0*56.0*56.0*56.0, e56));
        double dkp_max = add_up(sec.M_hp_hi(), ival_abs(m0).hi);
        double tc = mul_up(dkp_max, mul_up(u_iv.hi, mom5)), td2 = mul_up(mul_up(dkp_max, dkp_max), mul_up(u_iv.hi, mom5));
        c_rem = {sub_dn(c_rem.lo, tc), add_up(c_rem.hi, tc)};
        D1 = {sub_dn(D1.lo, tc), add_up(D1.hi, tc)};
        D2 = {std::max(0.0, sub_dn(D2.lo, td2)), add_up(D2.hi, td2)};
        // Factor out m0^2 * u algebraically (strictly nonzero on all rows) to eliminate m0 dependency cancellation:
        Ival r_c = c_rem / (m0 * u_iv);
        Ival r_1 = D1 / (m0 * u_iv);
        Ival r_2 = D2 / (ival_sqr(m0) * u_iv);
        Ival num_r = ival_sqr(Ival::pt(8.0) * ival_sqrt(Ival::pt(2.0)) + r_c) / Ival::pt(42.0);
        Ival den_r = Ival::pt(0.75) + Ival::pt(1.5) * r_1 + Ival::pt(1.5) * r_2 - Ival::pt(0.75) * ival_sqr(r_1);
        return num_r / den_r;
    };
    // Lower bound on inf_{lam>0}(E[rho(lam^2 u p(T))] - lam u / (4/5)) via rho(x) >= max(sqrt(pi)/2, sqrt(x)):
    // For any L0 > 0: on (0, L0], E[rho] - lam u / e1 >= sqrt(pi)/2 - L0 u / e1;
    // on [L0, inf), E[rho] - lam u / e1 >= lam * (sqrt(u) E[sqrt(p(T))] - u / e1) >= L0 * slope_lo (when slope_lo > 0).
    const int NP_SP = 8192;
    Ival sp_int{0,0};
    for (int i = 0; i < NP_SP; ++i) {
        double a = 40.0 * (static_cast<double>(i) / NP_SP), b = 40.0 * (static_cast<double>(i + 1) / NP_SP);
        auto ds = [&](double x0, double x1) {
            if (x1 <= x0) return;
            Ival T{x0, x1}, wt = ival_exp(-Ival::pt(x0)) - ival_exp(-Ival::pt(x1));
            sp_int = sp_int + wt * ival_sqrt(Ival::pt(0.5) * T * ival_sqr(T - Ival::pt(2.0)));
        };
        if (a < 2.0 && b > 2.0) { ds(a, 2.0); ds(2.0, b); } else ds(a, b);
    }
    Ival half_rt_pi = Ival::pt(0.5) * ival_sqrt(PI_IVAL), e1_iv = Ival::from_rat(4, 5);
    double slope_lo = (ival_sqrt(u_iv) * Ival::pt(sp_int.lo) - u_iv / e1_iv).lo;
    double r1_lo = -1e9;
    if (slope_lo > 0.0) {
        double L0 = div_up(half_rt_pi.hi, slope_lo);
        double lb1 = (half_rt_pi - (Ival::pt(L0) * u_iv) / e1_iv).lo;
        double lb2 = mul_dn(L0, slope_lo);
        r1_lo = std::min(lb1, lb2);
    }
    return {enc.spec.tag, eval_tilt(7, 20), eval_tilt(2, 5), r1_lo};
}

// ==================== PART 2: EXACT RATIONAL STREAM DUAL VERIFIER ====================
struct Rat {
    int64_t n, d;
    Ival iv() const { return Ival::from_rat(n, d); }
    bool is_zero() const { return n == 0; }
    bool is_neg() const { return n < 0; }
    bool is_pos() const { return n > 0; }
};
inline bool rat_le(const Rat& a, const Rat& b) {
    return static_cast<__int128>(a.n) * static_cast<__int128>(b.d)
        <= static_cast<__int128>(b.n) * static_cast<__int128>(a.d);
}
inline bool rat_lt(const Rat& a, const Rat& b) {
    return static_cast<__int128>(a.n) * static_cast<__int128>(b.d)
         < static_cast<__int128>(b.n) * static_cast<__int128>(a.d);
}
inline std::istream& operator>>(std::istream& in, Rat& r) {
    in >> r.n >> r.d;
    if (in && r.d <= 0) { std::fprintf(stderr, "FATAL: nonpositive Rat denominator %lld\n", static_cast<long long>(r.d)); std::exit(2); }
    return in;
}

// Exact rational Stein base term for f_m(U) = c_m / (c_m + U):
//   B_m(U) = U f_m(U) - (f_m(U) + U f_m'(U)) = c_m - c_m^2/(c_m + U) - c_m^2/(c_m + U)^2
// Strictly increasing on U >= 0 (B_m'(U) = c_m^2/(c_m+U)^2 + 2 c_m^2/(c_m+U)^3 > 0),
// so endpoint evaluation [B_m(Ua).lo, B_m(Ub).hi] is exact with zero dependency inflation.
inline Ival eval_stein_base_panel(const Ival& cm, double Ua, double Ub) {
    Ival cm2 = ival_sqr(cm);
    Ival ca = cm + Ival::pt(Ua), cb = cm + Ival::pt(Ub);
    double b_lo = (cm - (cm2 / ca) - (cm2 / ival_sqr(ca))).lo;
    double b_hi = (cm - (cm2 / cb) - (cm2 / ival_sqr(cb))).hi;
    return {b_lo, b_hi};
}

inline void verify_stein_exp1_zero_expectation(const std::vector<Rat>& c_rat) {
    // Runtime self-test: for U ~ Exp(1), E[B_m(U)] == 0 identically for every c_m > 0.
    const int NP = 4096;
    const double UMAX = 48.0;
    Ival e_top = ival_exp(Ival::pt(-UMAX));
    for (size_t m = 0; m < c_rat.size(); ++m) {
        Ival cm = c_rat[m].iv();
        Ival acc{0.0, 0.0};
        for (int i = 0; i < NP; ++i) {
            double qa = div_dn(static_cast<double>(i), static_cast<double>(NP));
            double qb = div_dn(static_cast<double>(i + 1), static_cast<double>(NP));
            double ua = mul_dn(UMAX, mul_dn(qa, qa));
            double ub = (i + 1 == NP) ? UMAX : mul_dn(UMAX, mul_dn(qb, qb));
            Ival wt = ival_exp(-Ival::pt(ua)) - ival_exp(-Ival::pt(ub));
            acc = acc + wt * eval_stein_base_panel(cm, ua, ub);
        }
        Ival tot{acc.lo, add_up(acc.hi, mul_up(cm.hi, e_top.hi))};
        if (!(tot.lo <= 0.0 && 0.0 <= tot.hi && sub_up(tot.hi, tot.lo) < 1.0e-2)) {
            std::fprintf(stderr, "FATAL: Exp(1) Stein zero-expectation self-test FAILED at c_m=%lld/%lld: [%.9g, %.9g]\n",
                         static_cast<long long>(c_rat[m].n), static_cast<long long>(c_rat[m].d), tot.lo, tot.hi);
            std::exit(2);
        }
    }
}

struct SectorDual {
    Rat w_FY, w_B, w_Lam, w_J, w_Om; // nonnegative, sum == 1 (or all 0 for INFEAS_R1 / LOW_U_DF)
    Rat lam_FY, k_FY, C_FY_cap;      // if w_FY > 0 (or T2 cap): (lam_FY*u_hi + I_FY) <= C_FY_cap
    Rat m_h;                         // for B_X
    Rat s_Lam, m_a;                  // for F_Lambda (0 < s_Lam < 1)
    // Optional JM1 Kantorovich parameters (active when w_J > 0, e.g. P24's 4 cells):
    Rat beta_J, gamma_J, lamK_J;
    std::vector<Rat> xs_J;
    // H7_ALLOW center c_Om (active when w_Om > 0):
    Rat c_Om;
};

struct RectCert {
    std::string cert_id;
    int piece_idx;
    std::string row_tag;
    std::string kind; // "LOW_U_DF", "INFEAS_R1", "KAEP_DF", "H7_ALLOW"
    Rat t_a, u_lo, u_hi, chi_lo, chi_hi;
    Rat eta_AB, kappa_AB;
    Rat w_blend; // in [0, 1]: (1-w)*T1 + w*T2
    Rat mu0_w, b_w, mug_w, x_cap, C_cap_sq, mu_eff;
    Rat theta_cert; // > 0 for H7_ALLOW, 0 otherwise
    SectorDual secA, secB;
    // Law-class dual multipliers:
    Rat c0, c1, a2_hi, a2_lo, a3, a_sq;
    Rat beta_v, beta_st, nu1, nu2, lam_S0, mu_S;
    std::vector<Rat> lam_gram;  // length K_gram
    std::vector<Rat> eta_stein; // length K_rat
    std::vector<Rat> gam_rice;  // length K_rice
};

struct StreamBundle {
    Rat U0_cut;
    Rat eps_K;
    std::vector<Rat> t_knots;
    std::vector<Rat> c_rat;
    std::vector<Rat> s_gram;
    std::vector<Rat> rho_a, rho_b;
    std::vector<Rat> lams_rice;
    std::vector<RowSpecG80> row_specs;
    std::vector<RectCert> certs;
};

StreamBundle load_stream(std::istream& in) {
    StreamBundle sb;
    auto rvec = [&](std::vector<Rat>& v) {
        size_t n = 0; in >> n; v.resize(n);
        for (size_t i = 0; i < n; ++i) in >> v[i];
    };
    in >> sb.U0_cut >> sb.eps_K;
    rvec(sb.t_knots); rvec(sb.c_rat); rvec(sb.s_gram);
    rvec(sb.rho_a); rvec(sb.rho_b); rvec(sb.lams_rice);
    size_t nrows = 0; in >> nrows; sb.row_specs.resize(nrows);
    for (size_t i = 0; i < nrows; ++i) {
        auto& rs = sb.row_specs[i];
        in >> rs.tag >> rs.l_num >> rs.beta_num >> rs.bA_num >> rs.bB_num >> rs.nu5_num;
    }
    size_t nc = 0; in >> nc; sb.certs.resize(nc);
    auto rsec = [&](SectorDual& sd) {
        in >> sd.w_FY >> sd.w_B >> sd.w_Lam >> sd.w_J >> sd.w_Om;
        in >> sd.lam_FY >> sd.k_FY >> sd.C_FY_cap >> sd.m_h >> sd.s_Lam >> sd.m_a;
        in >> sd.beta_J >> sd.gamma_J >> sd.lamK_J;
        rvec(sd.xs_J);
        in >> sd.c_Om;
    };
    for (size_t i = 0; i < nc; ++i) {
        auto& c = sb.certs[i];
        in >> c.cert_id >> c.piece_idx >> c.row_tag >> c.kind;
        in >> c.t_a >> c.u_lo >> c.u_hi >> c.chi_lo >> c.chi_hi;
        in >> c.eta_AB >> c.kappa_AB >> c.w_blend;
        in >> c.mu0_w >> c.b_w >> c.mug_w >> c.x_cap >> c.C_cap_sq >> c.mu_eff >> c.theta_cert;
        rsec(c.secA); rsec(c.secB);
        in >> c.c0 >> c.c1 >> c.a2_hi >> c.a2_lo >> c.a3 >> c.a_sq;
        in >> c.beta_v >> c.beta_st >> c.nu1 >> c.nu2 >> c.lam_S0 >> c.mu_S;
        rvec(c.lam_gram); rvec(c.eta_stein); rvec(c.gam_rice);
    }
    return sb;
}

Ival eval_M_lambda_g80(const Ival& c1, const Ival& c2, double u_hi, const Ival& chi_hi_iv) {
    double x1 = std::max(0.0, c1.hi), x2 = std::max(0.0, c2.hi);
    if (x1 <= 0.0 && x2 <= 0.0) return {0.0, 0.0};
    Ival u_iv = Ival::pt(u_hi), X1 = Ival::pt(x1), X2 = Ival::pt(x2);
    Ival R = ival_sqrt(Ival::pt(0.5) * chi_hi_iv * ival_sqr(u_iv));
    double box_top = (Ival::pt(2.0) * u_iv * X1 + u_iv * X2).hi;
    double disk_top = (R * ival_sqrt(ival_sqr(X1) + ival_sqr(X2))).hi;
    return {0.0, std::min(box_top, disk_top)};
}

// Verify one RectCert on ALL U in [0, inf); returns strict negative margin (<= -1e-9 means PASS!).
double verify_rect_cert(const StreamBundle& sb, const RowEnclosure3& enc, const RectCert& c) {
    std::fesetround(FE_UPWARD);
    Ival u_lo = c.u_lo.iv(), u_hi = c.u_hi.iv(), chi_lo = c.chi_lo.iv(), chi_hi = c.chi_hi.iv();
    Ival t_a = c.t_a.iv(), eta_AB = c.eta_AB.iv(), kap_AB = c.kappa_AB.iv();
    Ival c6_iv = Ival::from_rat(4045313, 100000);
    Ival M3_hi = Ival::pt(6.0) + Ival::pt(9.0) * chi_hi + c6_iv * chi_hi * ival_sqrt(chi_hi);

    // Mode 1: LOW_U_DF (0 <= u <= u_hi, pure analytical B_X <= M_hp^2 u_hi^3 M3_hi at T1 (7/20, 1/8)):
    if (c.kind == "LOW_U_DF") {
        if (c.w_blend.n != 0 || c.b_w.n != 0 || u_hi.hi <= 0.0) return +1.0;
        TiltedSector tA{&enc, 0, Ival::from_rat(7, 20)}, tB{&enc, 1, Ival::from_rat(1, 8)};
        double mhp2 = add_up(mul_up(tA.M_hp_hi(), tA.M_hp_hi()), mul_up(tB.M_hp_hi(), tB.M_hp_hi()));
        double u3_hi = mul_up(u_hi.hi, mul_up(u_hi.hi, u_hi.hi));
        double B_sum_hi = mul_up(mhp2, mul_up(u3_hi, M3_hi.hi));
        double slope_loss = std::max(0.0, sub_up(enc.C_psi2_hi, enc.kq_iv.lo));
        double X_lo = -mul_up(slope_loss, u_hi.hi);
        double bud_lo = add_dn(mul_dn(kap_AB.lo, X_lo), eta_AB.lo);
        if (bud_lo <= 0.0) return +1.0;
        return sub_up(B_sum_hi, mul_dn(4.0, mul_dn(c.mu_eff.iv().lo, bud_lo)));
    }

    if (!c.u_lo.is_pos() || !rat_le(c.u_lo, c.u_hi) || c.chi_lo.is_neg() ||
        !rat_le(c.chi_lo, c.chi_hi) || !rat_le(c.chi_hi, {42, 1})) return +1.0;
    if (c.a2_hi.is_neg() || c.a2_lo.is_neg() || !c.a3.is_pos() || c.a_sq.is_neg() ||
        c.nu1.is_neg() || c.nu2.is_neg() || c.lam_S0.is_neg() || !c.mu_S.is_pos()) return +1.0;
    for (const auto& lg : c.lam_gram) if (lg.is_neg()) return +1.0;
    for (const auto& gr : c.gam_rice) if (gr.is_neg()) return +1.0;

    Ival u_iv{u_lo.lo, u_hi.hi};
    if (c.w_blend.is_neg() || !rat_le(c.w_blend, {1, 1})) return +1.0;
    Ival w_iv = c.w_blend.iv(), one_m_w = Ival::pt(1.0) - w_iv;
    Ival sigA_w = one_m_w * Ival::from_rat(7, 20) + w_iv * Ival::from_rat(2, 5);
    Ival sigB_w = one_m_w * Ival::from_rat(1, 8)  + w_iv * Ival::from_rat(3, 20);
    TiltedSector secA{&enc, 0, sigA_w}, secB{&enc, 1, sigB_w};

    bool is_infeas = (c.kind == "INFEAS_R1");
    bool is_df     = (c.kind == "KAEP_DF");
    bool is_allow  = (c.kind == "H7_ALLOW");
    if (!is_infeas && !is_df && !is_allow) return +1.0;

    // Scalar dual offset (upper bound):
    Ival c0_iv = c.c0.iv(), c1_iv = c.c1.iv(), a2p = c.a2_hi.iv(), a2m = c.a2_lo.iv(), a3_iv = c.a3.iv(), asq_iv = c.a_sq.iv();
    Ival bv_iv = c.beta_v.iv(), bst_iv = c.beta_st.iv(), nu1_iv = c.nu1.iv(), nu2_iv = c.nu2.iv();
    Ival lamS = c.lam_S0.iv(), muS = c.mu_S.iv();
    for (const auto& lg : c.lam_gram) lamS = lamS + lg.iv();
    if (lamS.lo <= 0.0) return +1.0;

    Ival rho_star_hi = Ival::from_rat(886227, 1000000);
    Ival e1_iv = Ival::from_rat(4, 5);

    // Exact dual identity: for ANY law (U, v, r), obj(U) <= offset + M(U) pointwise, where:
    //   E[1] = 1:                      -c0 * 1  in M(U),  +c0 in offset
    //   E[U] = 1:                      -c1 * U  in M(U),  +c1 in offset
    //   E[U^2] <= 2 + chi_hi:          -a2p * U^2 in M(U), +a2p*(2 + chi_hi) in offset
    //   E[U^2] >= 2 + chi_lo:          +a2m * U^2 in M(U), -a2m*(2 + chi_lo) in offset
    //   E[U^3] <= M3_hi:               -a3 * U^3 in M(U), +a3*M3_hi in offset
    //   E[sqrt(U)] <= rho_star_hi:     -asq * sqrt(U) in M(U), +asq*rho_star_hi in offset
    //   (R1) E[rho(lam^2 u U)] >= t_a + lam u_lo / e1:
    //                                  +gam_k * rho_up(lam_k^2 u_hi U) in M(U), -gam_k*(t_a + lam_k u_lo / e1) in offset
    //   E[v] = 0:                      -bv * v in M(U)
    //   E[U^2 - 2 U v - U r] = 2:      -bst*(U^2 - 2 U v - U r) in M(U), +2*bst in offset
    //   E[U r - U^2/3] <= -2/3:        -nu1*(U r - U^2/3) in M(U), -(2/3)*nu1 in offset
    //   E[-U r] <= 0:                  +nu2 * U r in M(U)
    //   E[v^2 - (2/3) U v] <= 0:       -lam_S0*(v^2 - (2/3) U v) in M(U)
    //   E[r^2 - (2/3) U r] <= 0:       -mu_S*(r^2 - (2/3) U r) in M(U)
    //   Gram_g:                        -lam_g*(v^2 - ((s+5)/9) U v + ((s+0.5-3/s)/9) U r) in M(U)
    //   Stein_m:                       +eta_m*(U f_m - (1+v)(f_m + U f_m') - r U f_m') in M(U)
    // Take E[.]: E[obj] <= offset + E[M(U)] <= offset + sup_{U >= 0} M(U).
    double offset_hi = is_infeas ? 1.0 : 0.0;
    offset_hi = add_up(offset_hi, (c0_iv + c1_iv).hi);
    offset_hi = add_up(offset_hi, (a2p * (Ival::pt(2.0) + chi_hi) - a2m * (Ival::pt(2.0) + chi_lo)).hi);
    offset_hi = add_up(offset_hi, (a3_iv * M3_hi + asq_iv * rho_star_hi).hi);
    offset_hi = add_up(offset_hi, (Ival::pt(2.0) * bst_iv - (Ival::pt(2.0) / Ival::pt(3.0)) * nu1_iv).hi);
    for (size_t k = 0; k < c.gam_rice.size(); ++k) {
        if (c.gam_rice[k].is_zero()) continue;
        Ival gk = c.gam_rice[k].iv(), lk = sb.lams_rice[k].iv();
        offset_hi = sub_up(offset_hi, (gk * (t_a + (lk * u_lo) / e1_iv)).lo);
    }

    FastKTableW ktA, ktB;
    bool need_ktA = false, need_ktB = false;
    std::vector<Ival> K_pref_A, K_pref_B;
    Ival epsK_iv = sb.eps_K.iv();

    if (!is_infeas) {
        if (is_df && (!c.secA.w_Om.is_zero() || !c.secB.w_Om.is_zero() || c.theta_cert.n != 0)) return +1.0;
        if (is_allow && !c.theta_cert.is_pos()) return +1.0;

        // If b_w > 0, verify FY unconditional cap C_FY_A^2 + C_FY_B^2 <= C_cap_sq:
        if (c.b_w.is_pos()) {
            double cfyA = eval_fenchel_young_hi(secA, c.secA.lam_FY.iv(), c.secA.k_FY.iv(), u_hi.hi);
            double cfyB = eval_fenchel_young_hi(secB, c.secB.lam_FY.iv(), c.secB.k_FY.iv(), u_hi.hi);
            if (add_up(mul_up(cfyA, cfyA), mul_up(cfyB, cfyB)) > c.C_cap_sq.iv().lo) return +1.0;
        }

        auto prep_sector_offset = [&](const TiltedSector& sec, const SectorDual& sd, FastKTableW& kt_out,
                                      bool& need_kt, std::vector<Ival>& K_pref) -> bool {
            if (sd.w_FY.is_neg() || sd.w_B.is_neg() || sd.w_Lam.is_neg() || sd.w_J.is_neg() || sd.w_Om.is_neg()) return false;
            if (sd.w_FY.is_pos()) {
                double cfy = eval_fenchel_young_hi(sec, sd.lam_FY.iv(), sd.k_FY.iv(), u_hi.hi);
                if (cfy > sd.C_FY_cap.iv().lo) return false;
                offset_hi = add_up(offset_hi, (sd.w_FY.iv() * ival_sqr(sd.C_FY_cap.iv())).hi);
            }
            if (sd.w_Lam.is_pos()) {
                Ival sl = sd.s_Lam.iv();
                if (sl.lo <= 0.0 || sl.hi >= 1.0) return false;
            }
            if (sd.w_J.is_pos() || sd.w_Om.is_pos()) {
                kt_out = build_k_table_w(sec, u_iv);
                need_kt = true;
            }
            if (sd.w_J.is_pos()) {
                Ival bJ = sd.beta_J.iv(), gJ = sd.gamma_J.iv(), lJ = sd.lamK_J.iv();
                if (bJ.lo < 0.0 || gJ.lo <= 0.0 || sd.xs_J.size() + 1 != sb.t_knots.size()) return false;
                size_t M = sd.xs_J.size();
                K_pref.resize(M + 1, {0.0, 0.0});
                for (size_t m = 0; m < M; ++m) {
                    if (m > 0 && rat_lt(sd.xs_J[m], sd.xs_J[m - 1])) return false;
                    K_pref[m + 1] = K_pref[m] + (sb.t_knots[m + 1].iv() - sb.t_knots[m].iv()) * sd.xs_J[m].iv();
                }
                Ival kant_int{0.0, 0.0};
                for (size_t m = 0; m + 1 < M; ++m) {
                    kant_int = kant_int + sd.xs_J[m].iv() * (ival_exp(-sb.t_knots[m].iv()) - ival_exp(-sb.t_knots[m + 1].iv()));
                }
                Ival e_tM = ival_exp(-sb.t_knots[M].iv()), e_tMm1 = ival_exp(-sb.t_knots[M - 1].iv());
                kant_int = kant_int + sd.xs_J[M - 1].iv() * e_tMm1 + e_tM / epsK_iv;
                Ival c1_J = ival_sqr(bJ) / Ival::pt(3.0) + lJ;
                Ival c2_J = ival_sqr(bJ) / (Ival::pt(4.0) * gJ) + lJ;
                double lin_u_hi = std::max(mul_up(c1_J.hi, u_lo.lo), mul_up(c1_J.hi, u_hi.hi));
                Ival Mlam = eval_M_lambda_g80(c1_J, c2_J, u_hi.hi, chi_hi);
                Ival del_hi = chi_hi * ival_sqr(u_hi);
                offset_hi = add_up(offset_hi, (sd.w_J.iv() * del_hi * (Ival::pt(lin_u_hi) + Mlam + kant_int)).hi);
            }
            if (sd.w_Om.is_pos()) {
                Ival th = c.theta_cert.iv(), cOm = sd.c_Om.iv();
                Ival u3 = u_hi * ival_sqr(u_hi);
                offset_hi = add_up(offset_hi, (sd.w_Om.iv() * th * chi_hi * u3 * Ival::pt(0.375) * ival_sqr(cOm)).hi);
            }
            return true;
        };
        if (!prep_sector_offset(secA, c.secA, ktA, need_ktA, K_pref_A)) return +1.0;
        if (!prep_sector_offset(secB, c.secB, ktB, need_ktB, K_pref_B)) return +1.0;

        // Subtract 4 * mu_eff * (kap_AB * (S5_lo + nu5^2/eta) + eta_AB):
        Ival mu_eff = c.mu_eff.iv();
        if (mu_eff.lo <= 0.0) return +1.0;
        Ival S5_plus = enc.S5_lo_iv + enc.nu5_sq_eta_iv;
        offset_hi = sub_up(offset_hi, (Ival::pt(4.0) * mu_eff * (kap_AB * S5_plus + eta_AB)).lo);
    }

    // Precompute Gram linear coefficients for A(U), B(U) in Psi_K(A, B; lamS, muS):
    // Recall inside M(U):
    //   v * (-bv + 2*bst*U + (2/3)*lam_S0*U + sum_g lam_g*((s_g+5)/9)*U - sum_m eta_m*(f_m + U f_m'))
    //   r * (bst*U - nu1*U + nu2*U + (2/3)*mu_S*U - sum_g lam_g*((s_g+0.5-3/s_g)/9)*U - sum_m eta_m*(U f_m'))
    // Since Psi_K = sup (-2 A v - 2 B r - lamS v^2 - muS r^2), we set -2 A = coeff_v, -2 B = coeff_r!
    Ival cv_u = Ival::pt(2.0) * bst_iv + (Ival::pt(2.0) / Ival::pt(3.0)) * c.lam_S0.iv();
    Ival cr_u = bst_iv - nu1_iv + nu2_iv + (Ival::pt(2.0) / Ival::pt(3.0)) * muS;
    for (size_t g = 0; g < c.lam_gram.size(); ++g) {
        if (c.lam_gram[g].is_zero()) continue;
        Ival lg = c.lam_gram[g].iv(), sg = sb.s_gram[g].iv();
        cv_u = cv_u + lg * ((sg + Ival::pt(5.0)) / Ival::pt(9.0));
        cr_u = cr_u - lg * ((sg + Ival::pt(0.5) - Ival::pt(3.0) / sg) / Ival::pt(9.0));
    }

    double d1_hi = mul_up(u_hi.hi, std::min(2.0, sqrt_up(mul_up(0.5, chi_hi.hi))));
    double d2_hi = mul_up(u_hi.hi, std::min(1.0, sqrt_up(mul_up(0.5, chi_hi.hi))));
    Ival del_hi = chi_hi * ival_sqr(u_hi);
    Ival u3_hi_iv = u_hi * ival_sqr(u_hi);
    Ival four_mu_kap = is_infeas ? Ival{0.0, 0.0} : (Ival::pt(4.0) * c.mu_eff.iv() * kap_AB);

    auto eval_M_box = [&](double Ua, double Ub) -> double {
        Ival U{Ua, Ub};
        double m_hi = 0.0;
        // Polynomial & sqrt(U) terms: -c0 - c1*U + (-a2p + a2m - bst + nu1/3)*U^2 - a3*U^3 - asq*sqrt(U)
        Ival c_u2 = a2m - a2p - bst_iv + nu1_iv / Ival::pt(3.0);
        // Evaluate cubic polynomial (-c1*U + c_u2*U^2 - a3*U^3) tightly via endpoints + derivative check or centered form:
        double Um = 0.5 * (Ua + Ub);
        Ival dU = U - Ival::pt(Um), Um_iv = Ival::pt(Um);
        Ival poly = (-c0_iv - c1_iv * Um_iv + c_u2 * ival_sqr(Um_iv) - a3_iv * (ival_sqr(Um_iv) * Um_iv))
                  + (-c1_iv + Ival::pt(2.0) * c_u2 * Um_iv - Ival::pt(3.0) * a3_iv * ival_sqr(Um_iv)) * dU
                  + (c_u2 - Ival::pt(3.0) * a3_iv * Um_iv) * ival_sqr(dU)
                  - a3_iv * (ival_sqr(dU) * dU);
        m_hi = add_up(m_hi, sub_up(poly.hi, mul_dn(asq_iv.lo, sqrt_dn(Ua))));

        // Rice terms: +gam_k * min_m (rho_a[m] + rho_b[m] * lam_k^2 * u_hi * U)
        // Since each tangent is increasing in U, its max on [Ua, Ub] is at Ub!
        for (size_t k = 0; k < c.gam_rice.size(); ++k) {
            if (c.gam_rice[k].is_zero()) continue;
            Ival lk = sb.lams_rice[k].iv();
            double x_hi = (ival_sqr(lk) * u_hi * Ival::pt(Ub)).hi;
            double min_tan = 1e300;
            for (size_t m = 0; m < sb.rho_a.size(); ++m) {
                min_tan = std::min(min_tan, add_up(sb.rho_a[m].iv().hi, mul_up(sb.rho_b[m].iv().hi, x_hi)));
            }
            m_hi = add_up(m_hi, mul_up(c.gam_rice[k].iv().hi, min_tan));
        }

        // Stein + Cone-K terms:
        Ival st_base{0.0, 0.0}, st_v{0.0, 0.0}, st_r{0.0, 0.0};
        for (size_t m = 0; m < c.eta_stein.size(); ++m) {
            if (c.eta_stein[m].is_zero()) continue;
            Ival em = c.eta_stein[m].iv(), cm = sb.c_rat[m].iv();
            // f = c/(c+U), f + U f' = c^2/(c+U)^2, U f' = -c U / (c+U)^2,
            // U f - (f + U f') = c - c^2/(c+U) - c^2/(c+U)^2 (strictly increasing in U >= 0)
            Ival cpU = cm + U, cpU2 = ival_sqr(cpU);
            st_base = st_base + em * eval_stein_base_panel(cm, Ua, Ub);
            st_v    = st_v    - em * (ival_sqr(cm) / cpU2);
            st_r    = st_r    + em * ((cm * U) / cpU2);
        }
        Ival coeff_v = -bv_iv + cv_u * U + st_v;
        Ival coeff_r = cr_u * U + st_r;
        Ival A_iv = Ival::pt(-0.5) * coeff_v, B_iv = Ival::pt(-0.5) * coeff_r;
        m_hi = add_up(m_hi, add_up(st_base.hi, eval_psi_cone_K_hi(A_iv, B_iv, lamS, muS)));

        if (!is_infeas) {
            Ival v_iv{mul_dn(u_lo.lo, Ua), mul_up(u_hi.hi, Ub)};
            // + 4 * mu_eff * kap_AB * g_psi(v_iv).hi:
            m_hi = add_up(m_hi, mul_up(four_mu_kap.hi, eval_gpsi_ival(enc, v_iv).hi));

            auto add_sec_box = [&](const TiltedSector& sec, const SectorDual& sd, const FastKTableW& kt,
                                   const std::vector<Ival>& K_pref) {
                if (sd.w_B.is_pos()) {
                    Ival dh = sec.eval_h(v_iv) - sd.m_h.iv();
                    m_hi = add_up(m_hi, mul_up(sd.w_B.iv().hi, mul_up(mul_up(u_hi.hi, Ub), ival_sqr(dh).hi)));
                }
                if (sd.w_Lam.is_pos()) {
                    Ival hj = sec.eval_h(v_iv), vhp = v_iv * sec.eval_hp(v_iv);
                    Ival da = (hj + vhp) - sd.m_a.iv(), b_val = Ival::pt(2.0) * vhp;
                    Ival sl = sd.s_Lam.iv();
                    double fl1 = div_up(mul_up(d1_hi, ival_sqr(da).hi), sl.lo);
                    double fl2 = div_up(mul_up(d2_hi, ival_sqr(b_val).hi), mul_dn(4.0, sub_dn(1.0, sl.hi)));
                    m_hi = add_up(m_hi, mul_up(sd.w_Lam.iv().hi, add_up(fl1, fl2)));
                }
                if (sd.w_J.is_pos()) {
                    Ival kpv = eval_kp_w_ival(kt, v_iv);
                    Ival bJ = sd.beta_J.iv(), gJ = sd.gamma_J.iv(), lJ = sd.lamK_J.iv();
                    // H = v * ((1.5 + gJ)*kp^2 - bJ*kp - lJ): complete square in kp!
                    Ival A_q = Ival::pt(1.5) + gJ;
                    Ival kp0 = bJ / (Ival::pt(2.0) * A_q);
                    Ival q_iv = A_q * ival_sqr(kpv - kp0) - (ival_sqr(bJ) / (Ival::pt(4.0) * A_q) + lJ);
                    double x_top = (v_iv * q_iv).hi;
                    double kant_pl = 0.0; // m=0: t_0*x - K_0 = 0
                    for (size_t m = 1; m < K_pref.size(); ++m) {
                        kant_pl = std::max(kant_pl, sub_up(mul_up(sb.t_knots[m].iv().hi, x_top), K_pref[m].lo));
                    }
                    double dx_pos = std::max(0.0, sub_up(x_top, sd.xs_J.back().iv().lo));
                    double phi_kant = add_up(kant_pl, mul_up(0.5, mul_up(epsK_iv.hi, mul_up(dx_pos, dx_pos))));
                    m_hi = add_up(m_hi, mul_up((sd.w_J.iv() * del_hi).hi, phi_kant));
                }
                if (sd.w_Om.is_pos()) {
                    Ival kpv = eval_kp_w_ival(kt, v_iv);
                    Ival sq = ival_sqr(kpv - Ival::pt(0.5) * sd.c_Om.iv());
                    double term = mul_up(1.5, mul_up(Ub, sq.hi));
                    m_hi = add_up(m_hi, mul_up((sd.w_Om.iv() * c.theta_cert.iv() * chi_hi * u3_hi_iv).hi, term));
                }
            };
            add_sec_box(secA, c.secA, ktA, K_pref_A);
            add_sec_box(secB, c.secB, ktB, K_pref_B);
        }
        return add_up(offset_hi, m_hi);
    };

    // 1. Adaptive interval branch-and-bound on U in [0, U0_cut]:
    double U0 = sb.U0_cut.iv().lo;
    if (U0 < 64.0) return +1.0;
    struct Seg { double a, b; int depth; };
    std::vector<Seg> stack;
    const int N_INIT = 256;
    for (int i = N_INIT - 1; i >= 0; --i) {
        double qa = static_cast<double>(i) / N_INIT, qb = static_cast<double>(i + 1) / N_INIT;
        double ua = mul_dn(U0, mul_dn(qa, qa));
        double ub = (i + 1 == N_INIT) ? U0 : mul_up(U0, mul_up(qb, qb));
        stack.push_back({ua, ub, 0});
    }
    double worst_tot = -1e300;
    while (!stack.empty()) {
        Seg sg = stack.back(); stack.pop_back();
        double val = eval_M_box(sg.a, sg.b);
        if (val <= -1e-7) {
            worst_tot = std::max(worst_tot, val);
            continue;
        }
        if (sg.depth < 14 && sub_up(sg.b, sg.a) > 1e-8) {
            double mid = 0.5 * (sg.a + sg.b);
            stack.push_back({mid, sg.b, sg.depth + 1});
            stack.push_back({sg.a, mid, sg.depth + 1});
        } else {
            worst_tot = std::max(worst_tot, val);
            if (worst_tot >= -1e-9) return worst_tot;
        }
    }

    // 2. Rigorous analytical tail on U in [U0, inf):
    // Bound M(U) <= K0 + K1*U + K2*U^2 - a3.lo*U^3 on U >= U0!
    double K0 = (-c0_iv).hi, K1 = (-c1_iv).hi, K2 = (a2m - a2p - bst_iv + nu1_iv / Ival::pt(3.0)).hi;
    // -asq*sqrt(U) <= -asq.lo*sqrt(U0):
    K0 = sub_up(K0, mul_dn(asq_iv.lo, sqrt_dn(U0)));
    // Rice: use last (flattest) tangent m = rho_a.size()-1 on U >= U0:
    if (!sb.rho_a.empty()) {
        size_t ml = sb.rho_a.size() - 1;
        double ra = sb.rho_a[ml].iv().hi, rb = sb.rho_b[ml].iv().hi;
        for (size_t k = 0; k < c.gam_rice.size(); ++k) {
            if (c.gam_rice[k].is_zero()) continue;
            double gk = c.gam_rice[k].iv().hi, lk2_u = (ival_sqr(sb.lams_rice[k].iv()) * u_hi).hi;
            K0 = add_up(K0, mul_up(gk, ra));
            K1 = add_up(K1, mul_up(gk, mul_up(rb, lk2_u)));
        }
    }
    // Stein on U >= U0 >= 64: 0 < B_m(U) < c_m, f+U f' in [0, 1], |U f'| <= 0.25:
    double st_abs_c = 0.0, st_v_max = 0.0, st_r_max = 0.0;
    for (size_t m = 0; m < c.eta_stein.size(); ++m) {
        if (c.eta_stein[m].is_zero()) continue;
        double e_abs = ival_abs(c.eta_stein[m].iv()).hi, cm_hi = sb.c_rat[m].iv().hi;
        st_abs_c = add_up(st_abs_c, mul_up(e_abs, cm_hi));
        st_v_max = add_up(st_v_max, e_abs);
        st_r_max = add_up(st_r_max, mul_up(0.25, e_abs));
    }
    K0 = add_up(K0, st_abs_c);
    // Psi_K(A, B) <= A^2/lamS + B^2/muS, where |A| <= a0 + a1*U, |B| <= b0 + b1*U:
    double a0_c = mul_up(0.5, add_up(ival_abs(bv_iv).hi, st_v_max));
    double a1_c = mul_up(0.5, ival_abs(cv_u).hi);
    double b0_c = mul_up(0.5, st_r_max);
    double b1_c = mul_up(0.5, ival_abs(cr_u).hi);
    K0 = add_up(K0, add_up(div_up(mul_up(a0_c, a0_c), lamS.lo), div_up(mul_up(b0_c, b0_c), muS.lo)));
    K1 = add_up(K1, add_up(div_up(mul_up(2.0, mul_up(a0_c, a1_c)), lamS.lo), div_up(mul_up(2.0, mul_up(b0_c, b1_c)), muS.lo)));
    K2 = add_up(K2, add_up(div_up(mul_up(a1_c, a1_c), lamS.lo), div_up(mul_up(b1_c, b1_c), muS.lo)));

    if (!is_infeas) {
        // g_psi(u U) = psi(sqrt(u U)) - k_q u U <= psi0.hi + Ls.hi*(sqrt(u_hi*U0)/2 + sqrt(u_hi)/(2*sqrt(U0))*U) - kq.lo*u_lo*U:
        double rt_u_hi = sqrt_up(u_hi.hi), rt_U0_hi = sqrt_up(U0), rt_U0_lo = sqrt_dn(U0);
        K0 = add_up(K0, mul_up(four_mu_kap.hi, add_up(enc.psi0_iv.hi, mul_up(0.5, mul_up(enc.Ls_iv.hi, mul_up(rt_u_hi, rt_U0_hi))))));
        double gpsi_slope = sub_up(div_up(mul_up(enc.Ls_iv.hi, rt_u_hi), mul_dn(2.0, rt_U0_lo)), mul_dn(enc.kq_iv.lo, u_lo.lo));
        if (gpsi_slope >= 0.0) K1 = add_up(K1, mul_up(four_mu_kap.hi, gpsi_slope));
        else K1 = add_up(K1, mul_dn(four_mu_kap.lo, gpsi_slope));

        auto add_sec_tail = [&](int base_ch, const Ival& sig_iv, const SectorDual& sd, const std::vector<Ival>& K_pref) {
            double s_abs = ival_abs(sig_iv).hi;
            double Hmax = add_up(enc.H_max_hi[base_ch], mul_up(s_abs, enc.H_max_hi[2]));
            double Amax = add_up(enc.A_max_hi[base_ch], mul_up(s_abs, enc.A_max_hi[2]));
            double Bmax = add_up(enc.B_max_hi[base_ch], mul_up(s_abs, enc.B_max_hi[2]));
            double Mhp  = add_up(enc.M_hp_hi[base_ch],  mul_up(s_abs, enc.M_hp_hi[2]));
            if (sd.w_B.is_pos()) {
                double dh_m = add_up(Hmax, ival_abs(sd.m_h.iv()).hi);
                K1 = add_up(K1, mul_up(sd.w_B.iv().hi, mul_up(u_hi.hi, mul_up(dh_m, dh_m))));
            }
            if (sd.w_Lam.is_pos()) {
                double da_m = add_up(Amax, ival_abs(sd.m_a.iv()).hi);
                Ival sl = sd.s_Lam.iv();
                double fl = add_up(div_up(mul_up(d1_hi, mul_up(da_m, da_m)), sl.lo),
                                   div_up(mul_up(d2_hi, mul_up(Bmax, Bmax)), mul_dn(4.0, sub_dn(1.0, sl.hi))));
                K0 = add_up(K0, mul_up(sd.w_Lam.iv().hi, fl));
            }
            if (sd.w_J.is_pos()) {
                // |v kp(v)| <= 0.5*Bmax for all v >= 0! So H(v) = (1.5+gJ)*(v kp^2) - bJ*(v kp) - lJ*v
                // <= 0.5*bJ*Bmax + ((1.5+gJ)*Mhp^2 + (-lJ)_+)*u_hi*U =: h0 + h1*U!
                Ival bJ = sd.beta_J.iv(), gJ = sd.gamma_J.iv(), lJ = sd.lamK_J.iv();
                double h0 = mul_up(0.5, mul_up(bJ.hi, Bmax));
                double h1 = mul_up(u_hi.hi, add_up(mul_up(add_up(1.5, gJ.hi), mul_up(Mhp, Mhp)), std::max(0.0, (-lJ).hi)));
                double min_K = 0.0;
                for (size_t m = 1; m < K_pref.size(); ++m) min_K = std::min(min_K, K_pref[m].lo);
                double tM_hi = sb.t_knots.back().iv().hi;
                double dx0 = add_up(h0, std::max(0.0, (-sd.xs_J.back().iv()).hi));
                // Phi_Kant(h0 + h1 U) <= tM*(h0 + h1 U) + (-min_K)_+ + 0.5*epsK*(dx0 + h1 U)^2
                double wdel = (sd.w_J.iv() * del_hi).hi;
                K0 = add_up(K0, mul_up(wdel, add_up(add_up(mul_up(tM_hi, h0), std::max(0.0, -min_K)),
                                                    mul_up(0.5, mul_up(epsK_iv.hi, mul_up(dx0, dx0))))));
                K1 = add_up(K1, mul_up(wdel, add_up(mul_up(tM_hi, h1), mul_up(epsK_iv.hi, mul_up(dx0, h1)))));
                K2 = add_up(K2, mul_up(wdel, mul_up(0.5, mul_up(epsK_iv.hi, mul_up(h1, h1)))));
            }
            if (sd.w_Om.is_pos()) {
                double kp_c = add_up(Mhp, mul_up(0.5, ival_abs(sd.c_Om.iv()).hi));
                double mult = (sd.w_Om.iv() * c.theta_cert.iv() * chi_hi * u3_hi_iv).hi;
                K1 = add_up(K1, mul_up(mult, mul_up(1.5, mul_up(kp_c, kp_c))));
            }
        };
        add_sec_tail(0, sigA_w, c.secA, K_pref_A);
        add_sec_tail(1, sigB_w, c.secB, K_pref_B);
    }

    // Shift U = U0 + y (y >= 0): P_tail(U0 + y) = d0 + d1*y + d2*y^2 - a3_lo*y^3.
    // Exact rational upper bound for all y >= 0 (using y <= (1 + y^2)/2 and D2*y^2 - a3*y^3 <= 4*D2^3 / (27*a3^2)):
    Ival U0_iv = sb.U0_cut.iv(), U0_2 = ival_sqr(U0_iv), U0_3 = U0_2 * U0_iv;
    double a3_lo = a3_iv.lo;
    double d0 = (Ival::pt(offset_hi) + Ival::pt(K0) + Ival::pt(K1) * U0_iv + Ival::pt(K2) * U0_2 - Ival::pt(a3_lo) * U0_3).hi;
    double d1 = (Ival::pt(K1) + Ival::pt(2.0) * Ival::pt(K2) * U0_iv - Ival::pt(3.0) * Ival::pt(a3_lo) * U0_2).hi;
    double d2 = (Ival::pt(K2) - Ival::pt(3.0) * Ival::pt(a3_lo) * U0_iv).hi;
    double d1_pos = std::max(0.0, d1);
    double D2 = std::max(0.0, add_up(d2, mul_up(0.5, d1_pos)));
    double cubic_rem = div_up(mul_up(4.0, mul_up(D2, mul_up(D2, D2))), mul_dn(27.0, mul_dn(a3_lo, a3_lo)));
    double tail_sup = add_up(add_up(d0, mul_up(0.5, d1_pos)), cubic_rem);

    return std::max(worst_tot, tail_sup);
}

void verify_row_seams(const RowEnclosure3& enc) {
    std::fesetround(FE_UPWARD);
    auto chk = [&](double v) {
        Ival viv{v, v};
        for (int c = 0; c < 3; ++c) {
            Ival hp = eval_hp_chan_ival(enc, c, viv);
            Ival h  = eval_h_chan_ival(enc, c, viv);
            double hp_tol = (v == 0.0) ? 0.05 : ((v <= 0.04) ? 2.5 : 0.30);
            double h_tol  = (v <= 1.0) ? 0.18 : 0.10;
            if (!(hp.lo <= hp.hi && h.lo <= h.hi && std::isfinite(hp.lo) && std::isfinite(hp.hi) &&
                  std::isfinite(h.lo) && std::isfinite(h.hi) && hp.hi - hp.lo < hp_tol && h.hi - h.lo < h_tol)) {
                std::fprintf(stderr, "FATAL: seam check failed on row %s ch=%d v=%g hp=[%g,%g] h=[%g,%g]\n",
                             enc.spec.tag.c_str(), c, v, hp.lo, hp.hi, h.lo, h.hi);
                std::exit(2);
            }
        }
        Ival gp = eval_gpsi_ival(enc, viv);
        double gp_tol = (v <= 1.5) ? 0.03 : ((v <= 64.0) ? 1.5 : 30.0);
        if (!(gp.lo <= gp.hi && std::isfinite(gp.lo) && std::isfinite(gp.hi) && gp.hi - gp.lo < gp_tol)) {
            std::fprintf(stderr, "FATAL: gpsi seam check failed on row %s v=%g gp=[%g,%g]\n",
                         enc.spec.tag.c_str(), v, gp.lo, gp.hi);
            std::exit(2);
        }
    };
    chk(0.0);
    for (double se : enc.s_edges) chk(se * se);
    chk(64.0); chk(256.0); chk(512.0);
}

void self_test_fpu() {
    std::fesetround(FE_UPWARD);
    if (std::fegetround() != FE_UPWARD) {
        std::fprintf(stderr, "FATAL: FE_UPWARD rounding mode not active!\n");
        std::exit(2);
    }
    PI_IVAL = compute_pi_ival();
    if (!(PI_IVAL.lo > 3.14159265358978 && PI_IVAL.hi < 3.14159265358981 && PI_IVAL.lo < PI_IVAL.hi)) {
        std::fprintf(stderr, "FATAL: Machin PI_IVAL check failed: [%.17g, %.17g]\n", PI_IVAL.lo, PI_IVAL.hi);
        std::exit(2);
    }
    double one = 1.0, eps = 1e-30;
    if (!(add_up(one, eps) > 1.0 && sub_dn(one, eps) < 1.0)) {
        std::fprintf(stderr, "FATAL: directed rounding barrier check failed!\n");
        std::exit(2);
    }
    Ival e1 = ival_exp(Ival::pt(-1.0));
    if (!(e1.lo > 0.36787944117 && e1.hi < 0.36787944118 && e1.lo < e1.hi)) {
        std::fprintf(stderr, "FATAL: ival_exp(-1) check failed!\n");
        std::exit(2);
    }
    Ival s_p6, c_p6;
    ival_sincos_0_pi(PI_IVAL / Ival::pt(6.0), s_p6, c_p6);
    if (!(s_p6.lo <= 0.5 && s_p6.hi >= 0.5 && s_p6.hi - s_p6.lo < 1e-13)) {
        std::fprintf(stderr, "FATAL: ival_sincos(pi/6) check failed!\n");
        std::exit(2);
    }
}

// Convert double bound to conservatively rounded dyadic numerator over 2^30 = 1073741824:
int64_t to_dyadic30_lo(double v) {
    constexpr double SCALE = 1073741824.0;
    int64_t n = static_cast<int64_t>(std::floor(mul_dn(v, SCALE)));
    while (div_up(static_cast<double>(n), SCALE) > v) --n;
    return n;
}
int64_t to_dyadic30_hi(double v) {
    constexpr double SCALE = 1073741824.0;
    int64_t n = static_cast<int64_t>(std::ceil(mul_up(v, SCALE)));
    while (div_dn(static_cast<double>(n), SCALE) < v) ++n;
    return n;
}

void dump_rows_for_generator(const std::vector<RowEnclosure3>& rows, const std::string& out_path) {
    std::ofstream out(out_path);
    out << std::setprecision(17);
    out << "{\n  \"rows\": [\n";
    for (size_t idx = 0; idx < rows.size(); ++idx) {
        const auto& r = rows[idx];
        out << "    {\n      \"tag\": \"" << r.spec.tag << "\",\n";
        out << "      \"S5_lo\": " << r.S5_lo_iv.lo << ",\n";
        out << "      \"psi0_lo\": " << r.psi0_iv.lo << ", \"psi0_hi\": " << r.psi0_iv.hi << ",\n";
        out << "      \"Ls_hi\": " << r.Ls_iv.hi << ", \"C_psi2_hi\": " << r.C_psi2_hi << ",\n";
        out << "      \"kq_lo\": " << r.kq_iv.lo << ", \"kq_hi\": " << r.kq_iv.hi << ",\n";
        out << "      \"nu5_sq_eta_lo\": " << r.nu5_sq_eta_iv.lo << ", \"nu5_sq_eta_hi\": " << r.nu5_sq_eta_iv.hi << ",\n";
        out << "      \"M_hp_hi\": [" << r.M_hp_hi[0] << "," << r.M_hp_hi[1] << "," << r.M_hp_hi[2] << "],\n";
        out << "      \"H_max_hi\": [" << r.H_max_hi[0] << "," << r.H_max_hi[1] << "," << r.H_max_hi[2] << "],\n";
        out << "      \"A_max_hi\": [" << r.A_max_hi[0] << "," << r.A_max_hi[1] << "," << r.A_max_hi[2] << "],\n";
        out << "      \"B_max_hi\": [" << r.B_max_hi[0] << "," << r.B_max_hi[1] << "," << r.B_max_hi[2] << "],\n";
        out << "      \"P_inf_lo\": [" << r.P_inf[0].lo << "," << r.P_inf[1].lo << "," << r.P_inf[2].lo << "],\n";
        out << "      \"P_inf_hi\": [" << r.P_inf[0].hi << "," << r.P_inf[1].hi << "," << r.P_inf[2].hi << "],\n";
        auto wvec = [&](const char* nm, const std::vector<double>& v, bool comma) {
            out << "      \"" << nm << "\": [";
            for (size_t i = 0; i < v.size(); ++i) out << (i ? "," : "") << v[i];
            out << "]" << (comma ? "," : "") << "\n";
        };
        auto wivec = [&](const char* nlo, const char* nhi, const std::vector<Ival>& v, bool comma) {
            out << "      \"" << nlo << "\": [";
            for (size_t i = 0; i < v.size(); ++i) out << (i ? "," : "") << v[i].lo;
            out << "],\n      \"" << nhi << "\": [";
            for (size_t i = 0; i < v.size(); ++i) out << (i ? "," : "") << v[i].hi;
            out << "]" << (comma ? "," : "") << "\n";
        };
        wvec("w_edges", r.w_edges, true);
        int NW = static_cast<int>(r.w_edges.size()) - 1;
        std::array<std::vector<Ival>, 3> h_pan;
        std::vector<Ival> gpsi_pan(NW);
        for (int j = 0; j < NW; ++j) {
            Ival wiv{r.w_edges[j], r.w_edges[j + 1]};
            for (int c = 0; c < 3; ++c) h_pan[c].push_back(eval_h_chan_ival(r, c, wiv));
            gpsi_pan[j] = eval_gpsi_ival(r, wiv);
        }
        wivec("h0_lo", "h0_hi", h_pan[0], true);
        wivec("h1_lo", "h1_hi", h_pan[1], true);
        wivec("h2_lo", "h2_hi", h_pan[2], true);
        wivec("hp0_lo", "hp0_hi", r.hp_pan[0], true);
        wivec("hp1_lo", "hp1_hi", r.hp_pan[1], true);
        wivec("hp2_lo", "hp2_hi", r.hp_pan[2], true);
        wivec("gpsi_lo", "gpsi_hi", gpsi_pan, true);
        wvec("psi_s_nodes", r.psi_s_nodes, true);
        wivec("psi_vals_lo", "psi_vals_hi", r.psi_vals, true);

        // Also dump the 256 FY s-panels on [0, 8]:
        const int NS_FY = 256;
        std::array<std::vector<Ival>, 3> G_fy;
        for (int i = 0; i < NS_FY; ++i) {
            Ival siv{8.0 * (static_cast<double>(i) / NS_FY), 8.0 * (static_cast<double>(i + 1) / NS_FY)};
            for (int c = 0; c < 3; ++c) G_fy[c].push_back(siv * eval_h_chan_ival(r, c, ival_sqr(siv)));
        }
        wivec("Gfy0_lo", "Gfy0_hi", G_fy[0], true);
        wivec("Gfy1_lo", "Gfy1_hi", G_fy[1], true);
        wivec("Gfy2_lo", "Gfy2_hi", G_fy[2], false);
        out << "    }" << (idx + 1 < rows.size() ? "," : "") << "\n";
    }
    out << "  ]\n}\n";
}

} // namespace

int main(int argc, char** argv) {
    self_test_fpu();
    GL3_PSI.init();
    if (argc < 2) {
        std::fprintf(stderr, "Usage:\n  %s --dump-rows <rows_in.txt> <rows_out.json> [threads]\n"
                             "  %s --verify-stream <stream.txt> <result.json> <threads> <cpp_path> <spec_path> <manifest_path> [shards...]\n",
                     argv[0], argv[0]);
        return 2;
    }

    std::string mode = argv[1];
    if (mode == "--dump-rows") {
        if (argc < 4) return 2;
        std::ifstream in(argv[2]);
        if (!in) { std::fprintf(stderr, "FATAL: cannot open %s\n", argv[2]); return 2; }
        size_t nr = 0; in >> nr;
        std::vector<RowSpecG80> specs(nr);
        for (size_t i = 0; i < nr; ++i) {
            in >> specs[i].tag >> specs[i].l_num >> specs[i].beta_num >> specs[i].bA_num >> specs[i].bB_num >> specs[i].nu5_num;
        }
        int nthreads = (argc >= 5) ? std::max(1, std::atoi(argv[4])) : 4;
        std::vector<RowEnclosure3> rows(nr);
        std::atomic<size_t> next_idx{0};
        std::vector<std::thread> pool;
        for (int t = 0; t < nthreads; ++t) {
            pool.emplace_back([&]() {
                std::fesetround(FE_UPWARD);
                while (true) {
                    size_t i = next_idx.fetch_add(1);
                    if (i >= nr) break;
                    rows[i] = enclose_row_3chan(specs[i]);
                    verify_row_seams(rows[i]);
                }
                if (std::fegetround() != FE_UPWARD) std::exit(2);
            });
        }
        for (auto& th : pool) th.join();
        dump_rows_for_generator(rows, argv[3]);
        std::fprintf(stderr, "Dumped %zu outward-rounded 3-channel row enclosures to %s.\n", nr, argv[3]);
        return 0;
    }

    if (mode == "--verify-stream") {
        if (argc < 8) { std::fprintf(stderr, "FATAL: --verify-stream requires >= 8 args\n"); return 2; }
        std::ifstream in(argv[2]);
        if (!in) { std::fprintf(stderr, "FATAL: cannot open stream %s\n", argv[2]); return 2; }
        StreamBundle sb = load_stream(in);
        verify_stein_exp1_zero_expectation(sb.c_rat);
        std::string out_json = argv[3];
        int nthreads = std::max(1, std::atoi(argv[4]));
        std::string cpp_path = argv[5], spec_path = argv[6], manifest_path = argv[7];
        std::vector<std::string> shard_paths;
        for (int a = 8; a < argc; ++a) shard_paths.emplace_back(argv[a]);

        size_t nr = sb.row_specs.size();
        std::vector<RowEnclosure3> rows(nr);
        std::atomic<size_t> next_r{0};
        {
            std::vector<std::thread> pool;
            for (int t = 0; t < nthreads; ++t) {
                pool.emplace_back([&]() {
                    std::fesetround(FE_UPWARD);
                    while (true) {
                        size_t i = next_r.fetch_add(1);
                        if (i >= nr) break;
                        rows[i] = enclose_row_3chan(sb.row_specs[i]);
                        verify_row_seams(rows[i]);
                    }
                    if (std::fegetround() != FE_UPWARD) std::exit(2);
                });
            }
            for (auto& th : pool) th.join();
        }
        std::map<std::string, size_t> row_map;
        for (size_t i = 0; i < nr; ++i) row_map[rows[i].spec.tag] = i;

        size_t nc = sb.certs.size();
        std::vector<double> margins(nc, +1.0);
        std::atomic<size_t> next_c{0};
        std::atomic<int> failed{0};
        {
            std::vector<std::thread> pool;
            for (int t = 0; t < nthreads; ++t) {
                pool.emplace_back([&]() {
                    std::fesetround(FE_UPWARD);
                    while (true) {
                        size_t i = next_c.fetch_add(1);
                        if (i >= nc) break;
                        auto it = row_map.find(sb.certs[i].row_tag);
                        if (it == row_map.end()) { failed.fetch_add(1); continue; }
                        double m = verify_rect_cert(sb, rows[it->second], sb.certs[i]);
                        margins[i] = m;
                        if (!(m <= -1.0e-9 && std::isfinite(m))) {
                            std::fprintf(stderr, "CERT FAIL [%s] kind=%s margin=%.12g\n",
                                         sb.certs[i].cert_id.c_str(), sb.certs[i].kind.c_str(), m);
                            failed.fetch_add(1);
                        }
                    }
                    if (std::fegetround() != FE_UPWARD) std::exit(2);
                });
            }
            for (auto& th : pool) th.join();
        }
        if (failed.load() > 0) {
            std::fprintf(stderr, "FATAL: %d / %zu certificates FAILED verification!\n", failed.load(), nc);
            return 1;
        }

        // Low-energy u = 1/10^6 Wick-junta controls on 0.8000 and 0.8650 (if present in row_map):
        std::vector<JuntaControl> junta_ctrls;
        for (const char* rtag : {"0.8000", "0.8650"}) {
            auto it = row_map.find(rtag);
            if (it != row_map.end()) {
                JuntaControl jc = eval_junta_control(rows[it->second]);
                if (!(jc.ratio_A_T1.lo > 3.55 && jc.ratio_A_T1.hi < 4.59 &&
                      jc.ratio_A_T2.lo > 3.55 && jc.ratio_A_T2.hi < 4.59 && jc.r1_lhs_lo > 0.883)) {
                    std::fprintf(stderr,
                                 "FATAL: junta u=1e-6 control out of expected bracket on %s: "
                                 "T1=[%.9g, %.9g] T2=[%.9g, %.9g] r1_lhs_lo=%.9g\n",
                                 rtag, jc.ratio_A_T1.lo, jc.ratio_A_T1.hi,
                                 jc.ratio_A_T2.lo, jc.ratio_A_T2.hi, jc.r1_lhs_lo);
                    return 1;
                }
                junta_ctrls.push_back(jc);
            }
        }

        double worst_margin = -1e300;
        size_t n_low_u = 0, n_infeas = 0, n_df = 0, n_allow = 0;
        for (size_t i = 0; i < nc; ++i) {
            worst_margin = std::max(worst_margin, margins[i]);
            const auto& kd = sb.certs[i].kind;
            if (kd == "LOW_U_DF") ++n_low_u;
            else if (kd == "INFEAS_R1") ++n_infeas;
            else if (kd == "KAEP_DF") ++n_df;
            else if (kd == "H7_ALLOW") ++n_allow;
        }

        std::ofstream out(out_json);
        out << "{\n";
        out << "  \"schema\": \"g80_h67_cpp_receipt_v1\",\n";
        out << "  \"status\": \"PASS\",\n";
        out << "  \"cpp_source_sha256\": \"" << sha256_file_hex(cpp_path) << "\",\n";
        out << "  \"spec_sha256\": \"" << sha256_file_hex(spec_path) << "\",\n";
        out << "  \"manifest_sha256\": \"" << sha256_file_hex(manifest_path) << "\",\n";
        out << "  \"shard_sha256\": [\n";
        for (size_t i = 0; i < shard_paths.size(); ++i) {
            out << "    \"" << sha256_file_hex(shard_paths[i]) << "\"" << (i + 1 < shard_paths.size() ? "," : "") << "\n";
        }
        out << "  ],\n";
        out << "  \"total_certs\": " << nc << ",\n";
        out << "  \"counts_by_kind\": {\"LOW_U_DF\": " << n_low_u << ", \"INFEAS_R1\": " << n_infeas
            << ", \"KAEP_DF\": " << n_df << ", \"H7_ALLOW\": " << n_allow << "},\n";
        out << "  \"worst_margin_hex\": \"" << hexfloat_str(worst_margin) << "\",\n";
        out << "  \"dyadic_denom\": 1073741824,\n";
        out << "  \"row_summaries\": [\n";
        for (size_t i = 0; i < nr; ++i) {
            const auto& r = rows[i];
            Ival hp0_A = eval_hp_chan_ival(r, 0, {0.0, 0.0}) + Ival::from_rat(7, 20) * eval_hp_chan_ival(r, 2, {0.0, 0.0});
            Ival hp0_B = eval_hp_chan_ival(r, 1, {0.0, 0.0}) + Ival::from_rat(1, 8)  * eval_hp_chan_ival(r, 2, {0.0, 0.0});
            if (hp0_A.lo <= 0.0 && hp0_A.hi >= 0.0) { std::fprintf(stderr, "FATAL: hp0_A contains 0\n"); return 1; }
            if (hp0_B.lo <= 0.0 && hp0_B.hi >= 0.0) { std::fprintf(stderr, "FATAL: hp0_B contains 0\n"); return 1; }
            out << "    {\n";
            out << "      \"row_tag\": \"" << r.spec.tag << "\",\n";
            out << "      \"S5_lo_hex\": \"" << hexfloat_str(r.S5_lo_iv.lo) << "\",\n";
            out << "      \"S5_lo_num\": " << to_dyadic30_lo(r.S5_lo_iv.lo) << ",\n";
            out << "      \"psi0_hi_num\": " << to_dyadic30_hi(r.psi0_iv.hi) << ",\n";
            out << "      \"Ls_hi_num\": " << to_dyadic30_hi(r.Ls_iv.hi) << ",\n";
            out << "      \"C_psi2_hi_num\": " << to_dyadic30_hi(r.C_psi2_hi) << ",\n";
            out << "      \"kq_lo_num\": " << to_dyadic30_lo(r.kq_iv.lo) << ",\n";
            out << "      \"nu5_sq_eta_lo_num\": " << to_dyadic30_lo(r.nu5_sq_eta_iv.lo) << ",\n";
            out << "      \"M_hp_hi_num\": [" << to_dyadic30_hi(r.M_hp_hi[0]) << ", "
                << to_dyadic30_hi(r.M_hp_hi[1]) << ", " << to_dyadic30_hi(r.M_hp_hi[2]) << "],\n";
            out << "      \"H_max_hi_num\": [" << to_dyadic30_hi(r.H_max_hi[0]) << ", "
                << to_dyadic30_hi(r.H_max_hi[1]) << ", " << to_dyadic30_hi(r.H_max_hi[2]) << "],\n";
            out << "      \"A_max_hi_num\": [" << to_dyadic30_hi(r.A_max_hi[0]) << ", "
                << to_dyadic30_hi(r.A_max_hi[1]) << ", " << to_dyadic30_hi(r.A_max_hi[2]) << "],\n";
            out << "      \"B_max_hi_num\": [" << to_dyadic30_hi(r.B_max_hi[0]) << ", "
                << to_dyadic30_hi(r.B_max_hi[1]) << ", " << to_dyadic30_hi(r.B_max_hi[2]) << "],\n";
            out << "      \"hp0_T1_nonzero_certified\": true\n";
            out << "    }" << (i + 1 < nr ? "," : "") << "\n";
        }
        out << "  ],\n";
        out << "  \"junta_u1e6_controls\": [\n";
        for (size_t i = 0; i < junta_ctrls.size(); ++i) {
            const auto& jc = junta_ctrls[i];
            out << "    {\"row_tag\": \"" << jc.row_tag
                << "\", \"ratio_T1_lo_num\": " << to_dyadic30_lo(jc.ratio_A_T1.lo)
                << ", \"ratio_T1_hi_num\": " << to_dyadic30_hi(jc.ratio_A_T1.hi)
                << ", \"ratio_T2_lo_num\": " << to_dyadic30_lo(jc.ratio_A_T2.lo)
                << ", \"ratio_T2_hi_num\": " << to_dyadic30_hi(jc.ratio_A_T2.hi)
                << ", \"r1_lhs_lo_num\": " << to_dyadic30_lo(jc.r1_lhs_lo)
                << "}" << (i + 1 < junta_ctrls.size() ? "," : "") << "\n";
        }
        out << "  ]\n}\n";
        return 0;
    }

    std::fprintf(stderr, "FATAL: unknown mode %s\n", mode.c_str());
    return 2;
}
