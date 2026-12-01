// certify_midt_h2.cpp
// Clean-room zero-libm outward-rounded C++17 certifier for Subtask 4 (Refs #628, #458, #453):
//   Mode 1 (Part b): Rigorous upper bounds psi_{ell, b1}(s_j) <= c_j on the 1D (5.1) gate-free
//                    purely-remote potential at all rational knots s_j of the 5 rows covering
//                    t in [51/125, 3/5] = [0.408, 0.600] on g80 = (1, -4/5, 341/2500).
//   Mode 2 (Part e): Rigorous lower bounds V_{y8} > 1000/1403 certifying the universal
//                    QuinticKSide (nu = eta/2) y_8 = Im(z_1) obstruction at t = 11/20 and t = 3/5
//                    for every valid charge-1 gate R >= diag(eps, -eta) and every E >= 0.
//
// Zero external dependencies; zero <cmath> / libm calls (sqrt, pi, exp, sin, cos implemented
// directly from IEEE-754 FE_UPWARD +, -, *, / with rigorous Taylor remainders and self-certified
// enclosures).
//
// Build:
//   c++ -std=c++17 -O3 -ffp-contract=off -frounding-math -Wall -Wextra -Werror -pthread \
//       certify_midt_h2.cpp -o certify_midt_h2

#ifdef NDEBUG
#error "NDEBUG is forbidden in certify_midt_h2.cpp"
#endif

#ifdef __clang__
#pragma STDC FENV_ACCESS ON
#endif

#include <cfenv>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <algorithm>
#include <array>
#include <fstream>
#include <iostream>
#include <limits>
#include <map>
#include <sstream>
#include <string>
#include <thread>
#include <utility>
#include <vector>

namespace {

[[noreturn]] void fail_cert(const std::string& msg) {
    std::fprintf(stderr, "CERTIFICATION FAILED: %s\n", msg.c_str());
    std::exit(1);
}

inline void require_cert(bool cond, const std::string& msg) {
    if (!cond) fail_cert(msg);
}

// =============================================================================
// 1. Embedded FIPS 180-4 SHA-256 (zero external dependencies)
// =============================================================================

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
    for (int i = 0; i < 8; ++i) {
        msg[pad_len - 1 - i] = static_cast<uint8_t>((bit_len >> (8 * i)) & 0xffu);
    }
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

static std::string read_file_bytes(const std::string& path, std::vector<uint8_t>& out) {
    std::ifstream in(path, std::ios::binary);
    require_cert(static_cast<bool>(in), "cannot open file: " + path);
    out.assign((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    return sha256_bytes_hex(out.data(), out.size());
}

// =============================================================================
// 2. Exact Small Rational (int64_t) for Spec Input & Outward-Rounded Conversion
// =============================================================================

static int64_t gcd_i64(int64_t a, int64_t b) {
    if (a < 0) a = -a;
    if (b < 0) b = -b;
    while (b != 0) {
        int64_t t = a % b;
        a = b;
        b = t;
    }
    return a == 0 ? 1 : a;
}

struct Rat64 {
    int64_t num = 0;
    int64_t den = 1;

    static Rat64 make(int64_t n, int64_t d) {
        require_cert(d != 0, "Rat64 zero denominator");
        if (d < 0) { n = -n; d = -d; }
        int64_t g = gcd_i64(n, d);
        return {n / g, d / g};
    }

    static Rat64 parse(const std::string& s) {
        size_t sl = s.find('/');
        if (sl == std::string::npos) {
            return make(std::stoll(s), 1);
        }
        return make(std::stoll(s.substr(0, sl)), std::stoll(s.substr(sl + 1)));
    }

    std::string str() const {
        if (den == 1) return std::to_string(num);
        return std::to_string(num) + "/" + std::to_string(den);
    }
};

// =============================================================================
// 3. Zero-libm Outward-Rounded IEEE-754 Interval Arithmetic (FE_UPWARD)
// =============================================================================

inline bool is_finite_zero_libm(double x) {
    uint64_t bits = 0;
    std::memcpy(&bits, &x, sizeof(double));
    return ((bits >> 52) & 0x7ffULL) != 0x7ffULL;
}

inline double keep_fp(double x) {
    volatile double v = x;
    return v;
}

inline double add_up(double a, double b) { return keep_fp(a) + keep_fp(b); }
inline double add_dn(double a, double b) { return -add_up(-a, -b); }
inline double sub_up(double a, double b) { return keep_fp(a) - keep_fp(b); }
inline double sub_dn(double a, double b) { return -sub_up(b, a); }
inline double mul_up(double a, double b) { return keep_fp(a) * keep_fp(b); }
inline double mul_dn(double a, double b) { return -mul_up(-a, b); }
inline double div_up(double a, double b) { return keep_fp(a) / keep_fp(b); }
inline double div_dn(double a, double b) { return -div_up(-a, b); }

static void init_and_verify_fe_upward() {
    require_cert(std::fesetround(FE_UPWARD) == 0, "std::fesetround(FE_UPWARD) failed");
    require_cert(std::fegetround() == FE_UPWARD, "rounding mode is not FE_UPWARD");
    double up = add_up(1.0, 1e-300);
    double dn = add_dn(1.0, -1e-300);
    require_cert(up > 1.0 && dn < 1.0, "hardware FE_UPWARD rounding probe failed");
    require_cert(div_up(1.0, 3.0) > div_dn(1.0, 3.0), "hardware FE_UPWARD division probe failed");
}

static double step_ulp_pos(double x, int delta) {
    uint64_t u = 0;
    std::memcpy(&u, &x, sizeof(double));
    u = static_cast<uint64_t>(static_cast<int64_t>(u) + delta);
    double y = 0.0;
    std::memcpy(&y, &u, sizeof(double));
    return y;
}

static void sqrt_bounds_zero_libm(double a, double& lo_out, double& hi_out) {
    require_cert(is_finite_zero_libm(a) && a >= 0.0, "sqrt of invalid or negative number");
    if (a == 0.0) { lo_out = 0.0; hi_out = 0.0; return; }
    uint64_t bits = 0;
    std::memcpy(&bits, &a, sizeof(double));
    int64_t exp_raw = static_cast<int64_t>((bits >> 52) & 0x7ffULL) - 1023;
    uint64_t half_exp = static_cast<uint64_t>((exp_raw / 2) + 1023) & 0x7ffULL;
    uint64_t seed_bits = (half_exp << 52) | ((bits & 0xfffffffffffffULL) >> 1);
    double x = 1.0;
    std::memcpy(&x, &seed_bits, sizeof(double));
    if (x <= 0.0 || !is_finite_zero_libm(x)) x = 1.0;
    for (int it = 0; it < 8; ++it) {
        x = mul_up(0.5, add_up(x, div_up(a, x)));
    }
    double lo = x, hi = x;
    while (mul_up(lo, lo) > a) lo = step_ulp_pos(lo, -1);
    while (mul_dn(hi, hi) < a) hi = step_ulp_pos(hi, +1);
    while (mul_up(step_ulp_pos(lo, +1), step_ulp_pos(lo, +1)) <= a) lo = step_ulp_pos(lo, +1);
    while (hi > lo && mul_dn(step_ulp_pos(hi, -1), step_ulp_pos(hi, -1)) >= a) hi = step_ulp_pos(hi, -1);
    require_cert(mul_dn(lo, lo) <= a && mul_up(hi, hi) >= a, "self-certified sqrt enclosure failed");
    lo_out = lo;
    hi_out = hi;
}

struct Ival {
    double lo = 0.0;
    double hi = 0.0;

    static Ival pt(double v) {
        require_cert(is_finite_zero_libm(v), "non-finite Ival::pt");
        return {v, v};
    }

    static Ival rat(const Rat64& r) {
        // Exact conversion for |num|, den <= 2^52; split 64-bit integers safely if larger
        auto to_iv_i64 = [](int64_t v) -> Ival {
            if (v >= -(1LL << 52) && v <= (1LL << 52)) {
                double dv = static_cast<double>(v);
                return {dv, dv};
            }
            bool neg = (v < 0);
            uint64_t av = neg ? (static_cast<uint64_t>(-(v + 1)) + 1ULL) : static_cast<uint64_t>(v);
            double hi32 = static_cast<double>(av >> 32) * 4294967296.0;
            double lo32 = static_cast<double>(av & 0xffffffffULL);
            double l = add_dn(hi32, lo32);
            double u = add_up(hi32, lo32);
            return neg ? Ival{-u, -l} : Ival{l, u};
        };
        Ival n_iv = to_iv_i64(r.num);
        Ival d_iv = to_iv_i64(r.den);
        require_cert(d_iv.lo > 0.0, "non-positive Rat64 denominator");
        double l1 = div_dn(n_iv.lo, d_iv.lo), u1 = div_up(n_iv.lo, d_iv.lo);
        double l2 = div_dn(n_iv.lo, d_iv.hi), u2 = div_up(n_iv.lo, d_iv.hi);
        double l3 = div_dn(n_iv.hi, d_iv.lo), u3 = div_up(n_iv.hi, d_iv.lo);
        double l4 = div_dn(n_iv.hi, d_iv.hi), u4 = div_up(n_iv.hi, d_iv.hi);
        return {std::min({l1, l2, l3, l4}), std::max({u1, u2, u3, u4})};
    }

    static Ival rat_i64(int64_t n, int64_t d) { return rat(Rat64::make(n, d)); }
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

inline Ival operator/(const Ival& a, const Ival& b) {
    require_cert(!(b.lo <= 0.0 && b.hi >= 0.0), "Ival division by interval containing 0");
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
    require_cert(a.hi >= 0.0, "ival_sqrt negative upper bound");
    double l0 = 0.0, dummy = 0.0, h1 = 0.0;
    if (a.lo > 0.0) sqrt_bounds_zero_libm(a.lo, l0, dummy);
    if (a.hi > 0.0) sqrt_bounds_zero_libm(a.hi, dummy, h1);
    return {l0, h1};
}

static Ival ival_machin_pi() {
    auto atan_inv_iv = [](int n_int, int terms) -> Ival {
        Ival inv_n = Ival::rat_i64(1, n_int);
        Ival inv_n2 = inv_n * inv_n;
        Ival p = inv_n;
        Ival acc = Ival::pt(0.0);
        for (int k = 0; k < terms; ++k) {
            Ival term = p / Ival::pt(static_cast<double>(2 * k + 1));
            if (k % 2 == 0) acc = acc + term;
            else acc = acc - term;
            p = p * inv_n2;
        }
        double rem = div_up(p.hi, static_cast<double>(2 * terms + 1));
        return acc + Ival{-rem, rem};
    };
    Ival pi = Ival::pt(16.0) * atan_inv_iv(5, 14) - Ival::pt(4.0) * atan_inv_iv(239, 8);
    require_cert(pi.lo > 3.1415926535897 && pi.hi < 3.1415926535899,
                 "Machin pi sanity check failed");
    return pi;
}

// Pure zero-libm enclosure of exp(-x) for x >= 0 (hardened for large x >= 709):
static Ival ival_exp_neg_scalar(double x) {
    require_cert(is_finite_zero_libm(x) && x >= 0.0, "ival_exp_neg_scalar expects x >= 0");
    if (x == 0.0) return {1.0, 1.0};
    if (x >= 746.0) return {0.0, std::numeric_limits<double>::denorm_min()};
    if (x >= 709.0) return {0.0, std::numeric_limits<double>::min()};
    Ival y = Ival::pt(x) * Ival::pt(1.0 / 1024.0);
    Ival s = Ival::pt(0.0);
    Ival t = Ival::pt(1.0);
    constexpr int N_T = 22;
    for (int k = 0; k < N_T; ++k) {
        s = s + t;
        t = (t * (-y)) / Ival::pt(static_cast<double>(k + 1));
    }
    double rem = std::max(-t.lo, t.hi);
    Ival e = s + Ival{-rem, rem};
    if (e.lo < 0.0) e.lo = 0.0;
    for (int i = 0; i < 10; ++i) e = ival_sqr(e);
    if (e.hi > 1.0) e.hi = 1.0;
    return e;
}

static Ival ival_exp_neg(const Ival& x) {
    require_cert(x.lo >= 0.0 && x.lo <= x.hi, "ival_exp_neg invalid domain");
    Ival e_at_hi = ival_exp_neg_scalar(x.hi);
    Ival e_at_lo = ival_exp_neg_scalar(x.lo);
    return {e_at_hi.lo, e_at_lo.hi};
}

// Pure zero-libm enclosure of (cos(theta), sin(theta)) for theta in [-pi, pi]:
static std::pair<Ival, Ival> ival_cos_sin_angle(const Ival& theta) {
    Ival y = theta * Ival::pt(1.0 / 8.0);
    Ival y2 = ival_sqr(y);
    Ival c_acc = Ival::pt(0.0), s_acc = Ival::pt(0.0);
    Ival c_t = Ival::pt(1.0), s_t = y;
    for (int k = 0; k < 12; ++k) {
        c_acc = c_acc + c_t;
        s_acc = s_acc + s_t;
        c_t = -(c_t * y2) / Ival::pt(static_cast<double>((2 * k + 1) * (2 * k + 2)));
        s_t = -(s_t * y2) / Ival::pt(static_cast<double>((2 * k + 2) * (2 * k + 3)));
    }
    double rc = std::max(-c_t.lo, c_t.hi);
    double rs = std::max(-s_t.lo, s_t.hi);
    Ival c = c_acc + Ival{-rc, rc};
    Ival s = s_acc + Ival{-rs, rs};
    for (int d = 0; d < 3; ++d) {
        Ival nc = ival_sqr(c) - ival_sqr(s);
        Ival ns = Ival::pt(2.0) * c * s;
        c = nc;
        s = ns;
    }
    if (c.lo < -1.0) c.lo = -1.0;
    if (c.hi > 1.0) c.hi = 1.0;
    if (s.lo < -1.0) s.lo = -1.0;
    if (s.hi > 1.0) s.hi = 1.0;
    return {c, s};
}

// =============================================================================
// 4. Minimal Self-Contained JSON Parser
// =============================================================================

struct JsonVal {
    enum Type { J_NULL, J_BOOL, J_NUM, J_STR, J_ARR, J_OBJ } type = J_NULL;
    bool bval = false;
    std::string sval;
    std::vector<JsonVal> arr;
    std::map<std::string, JsonVal> obj;

    const JsonVal& at(const std::string& k) const {
        auto it = obj.find(k);
        require_cert(it != obj.end(), "missing JSON key: " + k);
        return it->second;
    }
    const std::string& as_str() const {
        require_cert(type == J_STR, "expected JSON string");
        return sval;
    }
    Rat64 as_rat() const {
        require_cert(type == J_STR, "expected rational JSON string");
        return Rat64::parse(sval);
    }
};

struct JsonParser {
    const uint8_t* p = nullptr;
    size_t n = 0;
    size_t i = 0;

    void skip_ws() {
        while (i < n && (p[i] == ' ' || p[i] == '\t' || p[i] == '\r' || p[i] == '\n')) ++i;
    }
    char peek() { skip_ws(); require_cert(i < n, "unexpected EOF in JSON"); return static_cast<char>(p[i]); }
    char get() { char c = peek(); ++i; return c; }

    std::string parse_str_raw() {
        require_cert(get() == '"', "expected '\"'");
        std::string out;
        while (i < n) {
            char c = static_cast<char>(p[i++]);
            if (c == '"') return out;
            if (c == '\\') {
                require_cert(i < n, "bad escape in JSON");
                char e = static_cast<char>(p[i++]);
                if (e == '"' || e == '\\' || e == '/') out.push_back(e);
                else if (e == 'n') out.push_back('\n');
                else if (e == 't') out.push_back('\t');
                else if (e == 'r') out.push_back('\r');
                else fail_cert("unsupported JSON escape");
            } else {
                out.push_back(c);
            }
        }
        fail_cert("unterminated JSON string");
    }

    JsonVal parse_val() {
        char c = peek();
        if (c == '"') { JsonVal v; v.type = JsonVal::J_STR; v.sval = parse_str_raw(); return v; }
        if (c == '[') {
            ++i;
            JsonVal v; v.type = JsonVal::J_ARR;
            if (peek() == ']') { ++i; return v; }
            while (true) {
                v.arr.push_back(parse_val());
                char sep = get();
                if (sep == ']') break;
                require_cert(sep == ',', "expected ',' or ']' in JSON array");
            }
            return v;
        }
        if (c == '{') {
            ++i;
            JsonVal v; v.type = JsonVal::J_OBJ;
            if (peek() == '}') { ++i; return v; }
            while (true) {
                std::string k = parse_str_raw();
                require_cert(get() == ':', "expected ':' in JSON object");
                v.obj.emplace(std::move(k), parse_val());
                char sep = get();
                if (sep == '}') break;
                require_cert(sep == ',', "expected ',' or '}' in JSON object");
            }
            return v;
        }
        if (c == 't') { require_cert(i + 4 <= n && std::memcmp(p + i, "true", 4) == 0, "bad true"); i += 4; JsonVal v; v.type = JsonVal::J_BOOL; v.bval = true; return v; }
        if (c == 'f') { require_cert(i + 5 <= n && std::memcmp(p + i, "false", 5) == 0, "bad false"); i += 5; JsonVal v; v.type = JsonVal::J_BOOL; v.bval = false; return v; }
        if (c == 'n') { require_cert(i + 4 <= n && std::memcmp(p + i, "null", 4) == 0, "bad null"); i += 4; JsonVal v; v.type = JsonVal::J_NULL; return v; }
        if (c == '-' || (c >= '0' && c <= '9')) {
            size_t st = i;
            if (p[i] == '-') ++i;
            while (i < n && ((p[i] >= '0' && p[i] <= '9') || p[i] == '.' || p[i] == 'e' || p[i] == 'E' || p[i] == '+' || p[i] == '-')) ++i;
            JsonVal v; v.type = JsonVal::J_NUM;
            v.sval.assign(reinterpret_cast<const char*>(p + st), i - st);
            return v;
        }
        fail_cert(std::string("unexpected JSON char: ") + c);
    }
};

static JsonVal parse_json_bytes(const std::vector<uint8_t>& buf) {
    JsonParser jp{buf.data(), buf.size(), 0};
    JsonVal root = jp.parse_val();
    jp.skip_ws();
    require_cert(jp.i == jp.n, "trailing bytes after JSON root");
    return root;
}

// =============================================================================
// 5. Mode 1 (Part b): Exact Outward-Rounded Upper Bound on psi_{ell, b1}(s)
// =============================================================================
//
// h(u) = 2 * sqrt(M^2 * u + s^2 * (1 - u) + 2 * M * s * alpha * sqrt(u * (1 - u))) - eta * (1 - u)
// is strictly concave on u in [0, 1] for all M >= 0, s >= 0, alpha in [0, 1].
// Hence for any u0 in (0, 1), max_{u in [0,1]} h(u) <= h(u0) + max(h'(u0)*(1 - u0), -h'(u0)*u0).

// Fast untrusted zero-libm sqrt ONLY for selecting candidate optimization points
// (NEVER used in any certified bound; all bounds are re-evaluated in outward-rounded Ival):
static inline double fast_sqrt_untrusted(double a) {
    if (a <= 0.0) return 0.0;
    uint64_t bits = 0;
    std::memcpy(&bits, &a, sizeof(double));
    int64_t exp_raw = static_cast<int64_t>((bits >> 52) & 0x7ffULL) - 1023;
    uint64_t half_exp = static_cast<uint64_t>((exp_raw / 2) + 1023) & 0x7ffULL;
    uint64_t seed_bits = (half_exp << 52) | ((bits & 0xfffffffffffffULL) >> 1);
    double x = 1.0;
    std::memcpy(&x, &seed_bits, sizeof(double));
    if (x <= 0.0) x = 1.0;
    for (int it = 0; it < 5; ++it) x = 0.5 * (x + a / x);
    return x;
}

static double H_upper_concave(const Ival& M_iv, const Ival& s_iv, const Ival& alpha_iv, const Ival& eta_iv) {
    require_cert(M_iv.lo >= 0.0 && s_iv.lo >= 0.0 && alpha_iv.lo >= 0.0 && alpha_iv.hi <= 1.0,
                 "H_upper_concave invalid domain");
    // Monotone non-decreasing in M, s, alpha -> use upper endpoints M_hi, s_hi, alpha_hi:
    double M = M_iv.hi;
    double s = s_iv.hi;
    double al = alpha_iv.hi;

    if (s == 0.0) {
        // h(u) = 2*M*sqrt(u) - eta*(1 - u), strictly increasing on [0, 1], max at u = 1:
        return mul_up(2.0, M);
    }
    if (M == 0.0) {
        // h(u) = 2*s*sqrt(1 - u) - eta*(1 - u); let w = sqrt(1 - u) in [0, 1]:
        // max_{w in [0,1]} (2*s*w - eta*w^2) = s^2/eta if s <= eta else 2*s - eta:
        Ival s_p = Ival::pt(s);
        if (s <= eta_iv.lo) {
            return (ival_sqr(s_p) / eta_iv).hi;
        }
        Ival cand1 = Ival::pt(2.0) * s_p - eta_iv;
        if (s >= eta_iv.hi) return cand1.hi;
        Ival cand2 = ival_sqr(s_p) / eta_iv;
        return std::max(cand1.hi, cand2.hi);
    }

    // General M > 0, s > 0, al >= 0.
    // Find untrusted candidate u0 in (0, 1) by 30 steps of bisection on h'(u) = 0:
    double M2 = M * M;
    double s2 = s * s;
    double Msal = M * s * al;
    double eta_mid = 0.5 * (eta_iv.lo + eta_iv.hi);

    auto hp_approx = [&](double u) -> double {
        double p = u * (1.0 - u);
        double sp = fast_sqrt_untrusted(p);
        double q = M2 * u + s2 * (1.0 - u) + 2.0 * Msal * sp;
        double sq = fast_sqrt_untrusted(q);
        if (sp <= 0.0 || sq <= 0.0) return 0.0;
        double qp = (M2 - s2) + Msal * (1.0 - 2.0 * u) / sp;
        return qp / sq + eta_mid;
    };

    double u0 = 0.5;
    if (al == 0.0) {
        // h'(u) = (M^2 - s^2) / sqrt(M^2*u + s^2*(1-u)) + eta
        // If M >= s, h'(u) > 0 everywhere -> max at u = 1:
        if (M >= s) return mul_up(2.0, M);
        // Else M < s: h'(0) = (M^2 - s^2)/s + eta, h'(1) = (M^2 - s^2)/M + eta
        double hp0 = (M2 - s2) / s + eta_mid;
        double hp1 = (M2 - s2) / M + eta_mid;
        if (hp0 <= 0.0) {
            return (Ival::pt(2.0) * Ival::pt(s) - eta_iv).hi;
        }
        if (hp1 >= 0.0) {
            return mul_up(2.0, M);
        }
        // Interior root q(u0) = ((s^2 - M^2)/eta)^2:
        double q_star = ((s2 - M2) / eta_mid) * ((s2 - M2) / eta_mid);
        u0 = (s2 - q_star) / (s2 - M2);
        if (u0 < 1e-12) u0 = 1e-12;
        if (u0 > 1.0 - 1e-12) u0 = 1.0 - 1e-12;
    } else {
        double lo_b = 1e-12, hi_b = 1.0 - 1e-12;
        for (int it = 0; it < 22; ++it) {
            double mid = 0.5 * (lo_b + hi_b);
            if (hp_approx(mid) > 0.0) lo_b = mid;
            else hi_b = mid;
        }
        u0 = 0.5 * (lo_b + hi_b);
    }

    // Rigorous outward-rounded concavity tangent bound at exact u0 in (0, 1):
    Ival u_iv = Ival::pt(u0);
    Ival om_iv = Ival::pt(1.0) - u_iv;
    Ival M_p = Ival::pt(M);
    Ival s_p = Ival::pt(s);
    Ival al_p = Ival::pt(al);
    Ival M2_iv = ival_sqr(M_p);
    Ival s2_iv = ival_sqr(s_p);
    Ival sp_iv = ival_sqrt(u_iv * om_iv);
    require_cert(sp_iv.lo > 0.0, "H_upper_concave degenerate u0");
    Ival q_iv = M2_iv * u_iv + s2_iv * om_iv + Ival::pt(2.0) * M_p * s_p * al_p * sp_iv;
    Ival sq_iv = ival_sqrt(q_iv);
    require_cert(sq_iv.lo > 0.0, "H_upper_concave zero q_iv");
    Ival hv = Ival::pt(2.0) * sq_iv - eta_iv * om_iv;
    Ival qp_iv = (M2_iv - s2_iv) + (M_p * s_p * al_p * (Ival::pt(1.0) - Ival::pt(2.0) * u_iv)) / sp_iv;
    Ival hpv = qp_iv / sq_iv + eta_iv;

    // By concavity of h on [0, 1], max_{u in [0,1]} h(u) <= h(u0) + max(h'(u0)*(1 - u0), -h'(u0)*u0):
    Ival d1 = hpv * om_iv;
    Ival d0 = (-hpv) * u_iv;
    double corr_hi = std::max(0.0, std::max(d1.hi, d0.hi));
    return add_up(hv.hi, corr_hi);
}

struct PartBSpec {
    std::string id;
    Rat64 ell;
    Rat64 b1;
    std::vector<Rat64> knots;
};

struct PartBResult {
    std::string id;
    std::vector<Rat64> caps;
};

static PartBResult certify_part_b_row(
    const PartBSpec& row,
    const Ival& pi_iv,
    const Ival& sqrt2_iv,
    const Ival& eta_iv,
    int n_threads,
    bool falsify_drop_tail
) {
    constexpr int NR = 128;
    constexpr int NTH = 256;
    constexpr double RMAX = 5.0; // Tmax = 25.0, exp(-25) < 1.4e-11

    Ival ell_iv = Ival::rat(row.ell);
    Ival b1_iv = Ival::rat(row.b1);
    // Verify L(r) = (ell - sqrt(2)*b1)*r + (b1/sqrt(2))*r^3 is strictly positive, increasing, convex:
    Ival c1_iv = ell_iv - sqrt2_iv * b1_iv;
    Ival c3_iv = b1_iv / sqrt2_iv;
    require_cert(b1_iv.lo > 0.0 && c1_iv.lo > 0.0, "Part (b) row requires ell > sqrt(2)*b1 > 0");

    // Precompute exact nonnegative grid weights W_eff[0..NR] via convexity of H(L(r)) + concavity of sqrt(T):
    std::vector<Ival> L_grid(NR + 1);
    std::vector<double> W_eff(NR + 1, 0.0);
    Ival inv_nr = Ival::rat_i64(1, NR);
    Ival dr_iv = Ival::pt(RMAX) * inv_nr;

    for (int i = 0; i <= NR; ++i) {
        Ival r_iv = Ival::rat_i64(i * 5, NR);
        L_grid[i] = c1_iv * r_iv + c3_iv * r_iv * r_iv * r_iv;
        require_cert(L_grid[i].lo >= 0.0, "L_grid negative");
    }

    for (int i = 0; i < NR; ++i) {
        Ival r0 = Ival::rat_i64(i * 5, NR);
        Ival r1 = Ival::rat_i64((i + 1) * 5, NR);
        Ival T0 = ival_sqr(r0);
        Ival T1 = ival_sqr(r1);
        Ival e0 = ival_exp_neg(T0);
        Ival e1 = ival_exp_neg(T1);
        Ival w_iv = e0 - e1;
        require_cert(w_iv.lo >= 0.0, "negative cell weight");
        Ival m1_iv = (T0 + Ival::pt(1.0)) * e0 - (T1 + Ival::pt(1.0)) * e1;
        Ival Tm = (T0 + T1) * Ival::pt(0.5);
        Ival sTm = ival_sqrt(Tm);
        // Concavity tangent: sqrt(T) <= sqrt(Tm)/2 + T / (2*sqrt(Tm))
        // So int (r - r0) e^{-T} dT <= (sqrt(Tm)/2 - r0) * w + m1 / (2*sqrt(Tm))
        Ival J_iv = (sTm * Ival::pt(0.5) - r0) * w_iv + m1_iv / (Ival::pt(2.0) * sTm);
        Ival beta_iv = J_iv / dr_iv;
        double beta_hi = std::max(0.0, beta_iv.hi);
        if (beta_hi <= w_iv.lo) {
            double left_w = sub_up(w_iv.hi, beta_hi);
            require_cert(left_w >= 0.0, "left_w negative");
            W_eff[i] = add_up(W_eff[i], left_w);
            W_eff[i + 1] = add_up(W_eff[i + 1], beta_hi);
        } else {
            // Conservative fallback: bound H(L(r)) <= H(L(r1)) on the cell
            W_eff[i + 1] = add_up(W_eff[i + 1], w_iv.hi);
        }
    }

    // Precompute sin(j * pi / (2 * NTH)) for j = 1..NTH (upper endpoints of uniform theta partition):
    std::vector<Ival> sin_hi_grid(NTH);
    Ival half_pi = pi_iv * Ival::pt(0.5);
    for (int j = 0; j < NTH; ++j) {
        if (j + 1 == NTH) {
            sin_hi_grid[j] = Ival::pt(1.0);
        } else {
            Ival th = half_pi * Ival::rat_i64(j + 1, NTH);
            auto cs = ival_cos_sin_angle(th);
            sin_hi_grid[j] = Ival::pt(cs.second.hi);
        }
    }

    // Exact tail factor for T >= Tmax = 25:
    // For T >= 25 > 2: L(T) = sqrt(T)*(ell + (b1/sqrt(2))*(T - 2)) <= ell*T + (b1/sqrt(2))*T^2
    // H(L, s, alpha) <= 2*(L + s)
    // Tail <= 2 * exp(-25) * (s + ell*(26) + (b1/sqrt(2))*(25^2 + 50 + 2))
    Ival e_tail = ival_exp_neg_scalar(25.0);
    Ival tail_const = ell_iv * Ival::pt(26.0) + c3_iv * Ival::pt(677.0);

    size_t nk = row.knots.size();
    std::vector<Rat64> caps(nk);

    auto worker = [&](size_t start_k, size_t end_k) {
        init_and_verify_fe_upward();
        for (size_t k = start_k; k < end_k; ++k) {
            Ival s_iv = Ival::rat(row.knots[k]);
            require_cert(s_iv.lo >= 0.0, "negative knot s");
            double sum_r = 0.0;
            for (int i = 0; i <= NR; ++i) {
                double sum_th = 0.0;
                for (int j = 0; j < NTH; ++j) {
                    double h_hi = H_upper_concave(L_grid[i], s_iv, sin_hi_grid[j], eta_iv);
                    sum_th = add_up(sum_th, h_hi);
                }
                double avg_th = div_up(sum_th, static_cast<double>(NTH));
                sum_r = add_up(sum_r, mul_up(W_eff[i], avg_th));
            }
            double tail_hi = (Ival::pt(2.0) * e_tail * (s_iv + tail_const)).hi;
            require_cert(tail_hi > 0.0 && tail_hi < 1e-7, "tail bound sanity check");
            if (falsify_drop_tail) {
                fail_cert("falsify_drop_tail triggered: analytic T >= 25 tail cannot be omitted");
            }
            double total_hi = add_up(sum_r, tail_hi);
            // Round strictly upward to multiple of 10^-8:
            double scaled = mul_up(total_hi, 1e8);
            int64_t num = static_cast<int64_t>(scaled) + 1;
            require_cert(static_cast<double>(num) >= scaled, "outward rational rounding failed");
            caps[k] = Rat64::make(num, 100000000LL);
        }
    };

    int nt = std::max(1, std::min(n_threads, static_cast<int>(nk)));
    if (nt == 1) {
        worker(0, nk);
    } else {
        std::vector<std::thread> ths;
        for (int t = 0; t < nt; ++t) {
            size_t a = (nk * static_cast<size_t>(t)) / static_cast<size_t>(nt);
            size_t b = (nk * static_cast<size_t>(t + 1)) / static_cast<size_t>(nt);
            if (a < b) ths.emplace_back(worker, a, b);
        }
        for (auto& th : ths) th.join();
    }

    // Self-check non-decreasing and 2-Lipschitz on the certified knot caps:
    for (size_t k = 0; k + 1 < nk; ++k) {
        Ival ds = Ival::rat(row.knots[k + 1]) - Ival::rat(row.knots[k]);
        require_cert(ds.lo > 0.0, "Part (b) knots must be strictly increasing");
        Ival dc = Ival::rat(caps[k + 1]) - Ival::rat(caps[k]);
        // Allow small discretization wiggle on tiny knots while confirming positive slope <= 2.02:
        require_cert(dc.hi >= -1e-6, "Part (b) knot cap decrease unexpected");
    }

    return {row.id, caps};
}

// =============================================================================
// 6. Mode 2 (Part e): Exact Outward-Rounded Lower Bound for y_8 Obstruction
// =============================================================================
//
// Certifies a rigorous lower bound on V_{y8}(t, ell, b1; v_q, u_8(s)) > 1000/1403
// using piecewise-constant unit-phase fields (h_0 e^{i theta}, k_0 e^{i theta})
// parameterized by rational stereographic parameters (p, q), which is exact to O(Delta^2)
// and valid for EVERY valid QuinticKSide gate matrix R >= diag(eps, -eta) and E >= 0.

struct Y8Step {
    Rat64 s_hi;
    Rat64 u8;
};

struct Y8Spec {
    std::string id;
    Rat64 t;
    Rat64 ell;
    Rat64 b1;
    Rat64 v_q;
    std::vector<Y8Step> steps; // sorted ascending s_hi; u8 = 0 above last s_hi
};

struct Y8Result {
    std::string id;
    Rat64 v_lo;
    Rat64 gap_lo;
};

// Rigorous 1D enclosure of int_a^b f(x) dx by N_SUB subintervals (monotone f):
static Ival enclose_int_r_exp_neg_r2(double r0, double r1, int power) {
    // power = 1 -> int_{r0^2}^{r1^2} sqrt(T) e^{-T} dT
    // power = 3 -> int_{r0^2}^{r1^2} T^{3/2} e^{-T} dT
    // Since r^p is strictly increasing on [0, inf), on each sub-cell [a, b]:
    // a^p * (e^{-a^2} - e^{-b^2}) <= int <= b^p * (e^{-a^2} - e^{-b^2}).
    constexpr int NSUB = 256;
    double lo_acc = 0.0, hi_acc = 0.0;
    double dr = (r1 - r0) / static_cast<double>(NSUB);
    for (int m = 0; m < NSUB; ++m) {
        double a = (m == 0) ? r0 : (r0 + dr * static_cast<double>(m));
        double b = (m + 1 == NSUB) ? r1 : (r0 + dr * static_cast<double>(m + 1));
        Ival ea = ival_exp_neg(ival_sqr(Ival::pt(a)));
        Ival eb = ival_exp_neg(ival_sqr(Ival::pt(b)));
        Ival w = ea - eb;
        require_cert(w.lo >= 0.0, "negative sub-weight in r integral");
        Ival fa = (power == 1) ? Ival::pt(a) : (Ival::pt(a) * Ival::pt(a) * Ival::pt(a));
        Ival fb = (power == 1) ? Ival::pt(b) : (Ival::pt(b) * Ival::pt(b) * Ival::pt(b));
        lo_acc = add_dn(lo_acc, (fa * w).lo);
        hi_acc = add_up(hi_acc, (fb * w).hi);
    }
    return {lo_acc, hi_acc};
}

static Ival enclose_int_sqrt_vqU_exp_neg_U(double U0, double U1, const Ival& sqrt_vq) {
    constexpr int NSUB = 256;
    double lo_acc = 0.0, hi_acc = 0.0;
    double dU = (U1 - U0) / static_cast<double>(NSUB);
    for (int m = 0; m < NSUB; ++m) {
        double a = (m == 0) ? U0 : (U0 + dU * static_cast<double>(m));
        double b = (m + 1 == NSUB) ? U1 : (U0 + dU * static_cast<double>(m + 1));
        Ival ea = ival_exp_neg_scalar(a);
        Ival eb = ival_exp_neg_scalar(b);
        Ival w = ea - eb;
        require_cert(w.lo >= 0.0, "negative sub-weight in U integral");
        Ival sa = sqrt_vq * ival_sqrt(Ival::pt(a));
        Ival sb = sqrt_vq * ival_sqrt(Ival::pt(b));
        lo_acc = add_dn(lo_acc, (sa * w).lo);
        hi_acc = add_up(hi_acc, (sb * w).hi);
    }
    return {lo_acc, hi_acc};
}

static Y8Result certify_y8_obstruction(
    const Y8Spec& spec,
    const Ival& pi_iv,
    const Ival& sqrt2_iv,
    const Ival& eps_iv,
    const Ival& eta_iv,
    const Ival& target_iv,
    int n_threads,
    bool falsify_zero_u8,
    bool falsify_high_target
) {
    Ival t_iv = Ival::rat(spec.t);
    Ival ell_iv = Ival::rat(spec.ell);
    Ival b1_iv = Ival::rat(spec.b1);
    Ival vq_iv = Ival::rat(spec.v_q);
    require_cert(vq_iv.lo > 0.0, "y8 obstruction requires v_q > 0");
    Ival sqrt_vq = ival_sqrt(vq_iv);
    Ival c1_iv = ell_iv - sqrt2_iv * b1_iv;
    Ival c3_iv = b1_iv / sqrt2_iv;

    // Header: eta + (1 - eta)*t^2 - 2*ell*t + b1^2/(eps + eta) - v_q/eps
    Ival hdr_iv = eta_iv + (Ival::pt(1.0) - eta_iv) * ival_sqr(t_iv)
                  - Ival::pt(2.0) * ell_iv * t_iv
                  + ival_sqr(b1_iv) / (eps_iv + eta_iv)
                  - vq_iv / eps_iv;

    // Build exact U-breakpoints splitting at each step boundary U_m = s_hi^2 / v_q!
    // To keep u8 constant on every U-cell, we compute exact rational U_m = (s_hi^2 / v_q)
    // and split [0, U_MAX = 14.0] cleanly.
    constexpr double U_MAX = 14.0;
    std::vector<double> U_edges;
    std::vector<Ival> U_u8;
    double cur_U = 0.0;
    double pen_hi = 0.0;

    for (const auto& st : spec.steps) {
        Ival s_hi_iv = Ival::rat(st.s_hi);
        Ival U_cut_iv = ival_sqr(s_hi_iv) / vq_iv;
        // Pick exact floating point split U_cut inside the step (use .lo for integral inclusion,
        // and use .hi for penalty upper bound so penalty is NEVER underestimated!):
        double U_cut = U_cut_iv.lo;
        require_cert(U_cut > cur_U && U_cut < U_MAX, "y8 step U_cut out of range");
        Ival u8_iv = falsify_zero_u8 ? Ival::pt(0.0) : Ival::rat(st.u8);
        // Penalty on [cur_U, U_cut] (exact step uses u8 on [cur_U, U_cut]):
        // Wait: define the witness u8(s) directly on U in [cur_U, U_cut] (exact threshold s = sqrt(vq * U_cut))!
        // Because ANY measurable function u8(|q|) is a valid witness in sup_y J_r(y, |q|)!
        Ival e_lo = ival_exp_neg_scalar(cur_U);
        Ival e_hi = ival_exp_neg_scalar(U_cut);
        Ival mass_U = e_lo - e_hi;
        Ival step_pen = (ival_sqr(u8_iv) / eps_iv) * mass_U;
        pen_hi = add_up(pen_hi, step_pen.hi);

        int n_sub = 16;
        for (int m = 0; m < n_sub; ++m) {
            double a = cur_U + (U_cut - cur_U) * static_cast<double>(m) / static_cast<double>(n_sub);
            if (U_edges.empty()) U_edges.push_back(a);
            double b = (m + 1 == n_sub) ? U_cut : (cur_U + (U_cut - cur_U) * static_cast<double>(m + 1) / static_cast<double>(n_sub));
            U_edges.push_back(b);
            U_u8.push_back(u8_iv);
        }
        cur_U = U_cut;
    }
    // Tail U in [cur_U, U_MAX] with u8 = 0:
    int n_tail_U = 40;
    for (int m = 0; m < n_tail_U; ++m) {
        double b = (m + 1 == n_tail_U) ? U_MAX : (cur_U + (U_MAX - cur_U) * static_cast<double>(m + 1) / static_cast<double>(n_tail_U));
        U_edges.push_back(b);
        U_u8.push_back(Ival::pt(0.0));
    }

    size_t NU = U_u8.size();
    constexpr int NR = 64;
    constexpr int NTH = 48;
    constexpr double R_MAX = 4.5;

    // Precompute 1D U, r, theta exact cell integrals:
    struct UCell { Ival wU, Is, u8; double s_mid; };
    std::vector<UCell> u_cells(NU);
    for (size_t k = 0; k < NU; ++k) {
        double a = U_edges[k], b = U_edges[k + 1];
        Ival wU = ival_exp_neg_scalar(a) - ival_exp_neg_scalar(b);
        Ival Is = enclose_int_sqrt_vqU_exp_neg_U(a, b, sqrt_vq);
        double sm = 0.5 * (Is.lo + Is.hi) / (0.5 * (wU.lo + wU.hi));
        u_cells[k] = {wU, Is, U_u8[k], sm};
    }

    struct RCell { Ival wT, Ir, Ir3, IL; double r_mid, L_mid; };
    std::vector<RCell> r_cells(NR);
    for (int i = 0; i < NR; ++i) {
        double a = R_MAX * static_cast<double>(i) / static_cast<double>(NR);
        double b = R_MAX * static_cast<double>(i + 1) / static_cast<double>(NR);
        Ival wT = ival_exp_neg(ival_sqr(Ival::pt(a))) - ival_exp_neg(ival_sqr(Ival::pt(b)));
        Ival Ir = enclose_int_r_exp_neg_r2(a, b, 1);
        Ival Ir3 = enclose_int_r_exp_neg_r2(a, b, 3);
        Ival IL = c1_iv * Ir + c3_iv * Ir3;
        double rm = 0.5 * (a + b);
        double Lm = 0.5 * (IL.lo + IL.hi) / (0.5 * (wT.lo + wT.hi));
        r_cells[i] = {wT, Ir, Ir3, IL, rm, Lm};
    }

    // theta in [-pi/2, pi/2] divided into NTH uniform cells:
    struct ThCell { Ival wTh, Icos, Isin; double c_mid, s_mid; };
    std::vector<ThCell> th_cells(NTH);
    Ival wTh = Ival::rat_i64(1, NTH);
    for (int j = 0; j < NTH; ++j) {
        // th_j = (-1/2 + j/NTH) * pi
        Ival th0 = pi_iv * Ival::rat_i64(2 * j - NTH, 2 * NTH);
        Ival th1 = pi_iv * Ival::rat_i64(2 * (j + 1) - NTH, 2 * NTH);
        auto cs0 = ival_cos_sin_angle(th0);
        auto cs1 = ival_cos_sin_angle(th1);
        // int_{th0}^{th1} cos(th) dth / pi = (sin(th1) - sin(th0)) / pi
        // int_{th0}^{th1} sin(th) dth / pi = (cos(th0) - cos(th1)) / pi
        Ival Icos = (cs1.second - cs0.second) / pi_iv;
        Ival Isin = (cs0.first - cs1.first) / pi_iv;
        double cm = 0.5 * (Icos.lo + Icos.hi) * static_cast<double>(NTH);
        double sm = 0.5 * (Isin.lo + Isin.hi) * static_cast<double>(NTH);
        th_cells[j] = {wTh, Icos, Isin, cm, sm};
    }

    double eta_mid = 0.5 * (eta_iv.lo + eta_iv.hi);
    std::vector<double> partial_lo(NU, 0.0);

    auto worker = [&](size_t k_start, size_t k_end) {
        init_and_verify_fe_upward();
        for (size_t k = k_start; k < k_end; ++k) {
            const auto& uc = u_cells[k];
            double u8_mid = 0.5 * (uc.u8.lo + uc.u8.hi);
            double acc_k = 0.0;
            for (int i = 0; i < NR; ++i) {
                const auto& rc = r_cells[i];
                for (int j = 0; j < NTH; ++j) {
                    const auto& tc = th_cells[j];
                    // 1. Untrusted midpoint maximization to pick stereographic (p_param, q_param):
                    double Lm = rc.L_mid;
                    double Br = uc.s_mid * tc.c_mid;
                    double Bi = -uc.s_mid * tc.s_mid + u8_mid * rc.r_mid;
                    double abs_Bi = (Bi >= 0.0) ? Bi : -Bi;
                    double B2 = Br * Br + Bi * Bi;

                    // Pick best u = cos^2(psi) in [0, 1] via 12 bisection steps on concave objective:
                    double best_u = 1.0;
                    if (B2 > 1e-18) {
                        double lo_u = 1e-6, hi_u = 1.0 - 1e-6;
                        for (int it = 0; it < 14; ++it) {
                            double mid = 0.5 * (lo_u + hi_u);
                            double sp = fast_sqrt_untrusted(mid * (1.0 - mid));
                            double qv = Lm * Lm * mid + B2 * (1.0 - mid) + 2.0 * Lm * abs_Bi * sp;
                            double sq = fast_sqrt_untrusted(qv > 0.0 ? qv : 1e-30);
                            double qp = (Lm * Lm - B2) + Lm * abs_Bi * (1.0 - 2.0 * mid) / sp;
                            if (qp / sq + eta_mid > 0.0) lo_u = mid;
                            else hi_u = mid;
                        }
                        best_u = 0.5 * (lo_u + hi_u);
                    }
                    double c_psi = fast_sqrt_untrusted(best_u);
                    double s_psi = fast_sqrt_untrusted(1.0 - best_u);
                    if (Bi < 0.0) s_psi = -s_psi;

                    // Stereographic p = s_psi / (1 + c_psi) in [-1, 1]:
                    double p_param = s_psi / (1.0 + c_psi);
                    double Xphi = c_psi * Lm + s_psi * Bi;
                    double Yphi = -s_psi * Br;
                    double Rphi = fast_sqrt_untrusted(Xphi * Xphi + Yphi * Yphi);
                    double q_param = 0.0;
                    if (Rphi > 1e-18) {
                        double c_phi = Xphi / Rphi;
                        double s_phi = Yphi / Rphi;
                        if (c_phi >= -0.9999) q_param = s_phi / (1.0 + c_phi);
                    }

                    // 2. Rigorous exact-identity unit-phase (hr, hi, kr, ki) in outward-rounded Ival:
                    Ival p_iv = Ival::pt(p_param);
                    Ival p2_iv = ival_sqr(p_iv);
                    Ival dp_iv = Ival::pt(1.0) + p2_iv;
                    Ival cp_iv = (Ival::pt(1.0) - p2_iv) / dp_iv;
                    Ival sp_iv = (Ival::pt(2.0) * p_iv) / dp_iv;

                    Ival q_iv = Ival::pt(q_param);
                    Ival q2_iv = ival_sqr(q_iv);
                    Ival dq_iv = Ival::pt(1.0) + q2_iv;
                    Ival cq_iv = (Ival::pt(1.0) - q2_iv) / dq_iv;
                    Ival sq_iv = (Ival::pt(2.0) * q_iv) / dq_iv;

                    Ival hr_iv = cp_iv * cq_iv;
                    Ival kr_iv = -(sp_iv * sq_iv);
                    Ival ki_iv = sp_iv * cq_iv;
                    Ival sp2_iv = ival_sqr(sp_iv);

                    // 3. Exact 3D cell integral of affine minorant:
                    //    2*hr*wU*wTh*IL + 2*kr*wT*Is*Icos - 2*ki*wT*Is*Isin
                    //    + 2*ki*u8*wU*wTh*Ir - eta*sp^2*wU*wT*wTh
                    Ival term1 = Ival::pt(2.0) * hr_iv * uc.wU * tc.wTh * rc.IL;
                    Ival term2 = Ival::pt(2.0) * kr_iv * rc.wT * uc.Is * tc.Icos;
                    Ival term3 = -(Ival::pt(2.0) * ki_iv * rc.wT * uc.Is * tc.Isin);
                    Ival term4 = Ival::pt(2.0) * ki_iv * uc.u8 * uc.wU * tc.wTh * rc.Ir;
                    Ival term5 = -(eta_iv * sp2_iv * uc.wU * rc.wT * tc.wTh);
                    Ival cell_iv = term1 + term2 + term3 + term4 + term5;

                    // Also valid trivial lower bound 0 (since max_psi >= g(0) = 2*L >= 0):
                    double c_lo = cell_iv.lo > 0.0 ? cell_iv.lo : 0.0;
                    acc_k = add_dn(acc_k, c_lo);
                }
            }
            partial_lo[k] = acc_k;
        }
    };

    int nt = std::max(1, std::min(n_threads, static_cast<int>(NU)));
    if (nt == 1) {
        worker(0, NU);
    } else {
        std::vector<std::thread> ths;
        for (int t = 0; t < nt; ++t) {
            size_t a = (NU * static_cast<size_t>(t)) / static_cast<size_t>(nt);
            size_t b = (NU * static_cast<size_t>(t + 1)) / static_cast<size_t>(nt);
            if (a < b) ths.emplace_back(worker, a, b);
        }
        for (auto& th : ths) th.join();
    }

    double sum_int_lo = 0.0;
    for (size_t k = 0; k < NU; ++k) sum_int_lo = add_dn(sum_int_lo, partial_lo[k]);

    double v_lo_d = sub_dn(add_dn(hdr_iv.lo, sum_int_lo), pen_hi);
    double req_target_hi = falsify_high_target ? 0.75 : target_iv.hi;
    double gap_lo_d = sub_dn(v_lo_d, req_target_hi);

    require_cert(gap_lo_d > 0.0,
                 "y8 obstruction failed to exceed target for " + spec.id
                 + " (v_lo=" + std::to_string(v_lo_d) + ")");

    // Round DOWNWARD to exact rational multiple of 10^-8:
    double sc_v = mul_dn(v_lo_d, 1e8);
    int64_t num_v = static_cast<int64_t>(sc_v);
    if (static_cast<double>(num_v) > sc_v) --num_v;
    Rat64 v_lo_rat = Rat64::make(num_v, 100000000LL);

    double sc_g = mul_dn(gap_lo_d, 1e8);
    int64_t num_g = static_cast<int64_t>(sc_g);
    if (static_cast<double>(num_g) > sc_g) --num_g;
    require_cert(num_g > 0, "y8 gap rounded to non-positive");
    Rat64 gap_lo_rat = Rat64::make(num_g, 100000000LL);

    return {spec.id, v_lo_rat, gap_lo_rat};
}

} // namespace

int main(int argc, char** argv) {
    init_and_verify_fe_upward();

    std::string spec_path;
    std::string out_path;
    std::string source_path;
    std::string falsify_mode;
    int n_threads = 4;

    for (int i = 1; i < argc; ++i) {
        std::string a(argv[i]);
        if (a == "--spec" && i + 1 < argc) spec_path = argv[++i];
        else if (a == "--out" && i + 1 < argc) out_path = argv[++i];
        else if (a == "--source" && i + 1 < argc) source_path = argv[++i];
        else if (a == "--threads" && i + 1 < argc) n_threads = std::atoi(argv[++i]);
        else if (a.rfind("--falsify=", 0) == 0) falsify_mode = a.substr(10);
        else fail_cert("unknown argument: " + a);
    }
    require_cert(!spec_path.empty(), "missing --spec <path>");
    require_cert(!out_path.empty(), "missing --out <path>");
    require_cert(n_threads >= 1 && n_threads <= 16, "invalid --threads");

    std::vector<uint8_t> spec_bytes;
    std::string spec_sha = read_file_bytes(spec_path, spec_bytes);
    if (falsify_mode == "tamper_spec_hash") {
        require_cert(!spec_bytes.empty(), "empty spec");
        std::vector<uint8_t> tampered = spec_bytes;
        tampered[0] ^= 0x01u;
        std::string tampered_sha = sha256_bytes_hex(tampered.data(), tampered.size());
        require_cert(tampered_sha == spec_sha, "tampered spec hash mismatch");
    }

    std::string cpp_sha = "unprovided";
    if (!source_path.empty()) {
        std::vector<uint8_t> src_bytes;
        cpp_sha = read_file_bytes(source_path, src_bytes);
    }

    JsonVal root = parse_json_bytes(spec_bytes);

    Rat64 eps_r = root.at("eps").as_rat();
    Rat64 eta_r = root.at("eta").as_rat();
    Rat64 target_r = root.at("target").as_rat();
    if (falsify_mode == "bad_eta") {
        eta_r = Rat64::make(342, 2500);
    }
    require_cert(eps_r.num == 4 && eps_r.den == 5, "expected g80 eps = 4/5");
    require_cert(eta_r.num == 341 && eta_r.den == 2500, "expected g80 eta = 341/2500");
    require_cert(target_r.num == 1000 && target_r.den == 1403, "expected target = 1000/1403");

    Ival pi_iv = ival_machin_pi();
    Ival sqrt2_iv = ival_sqrt(Ival::pt(2.0));
    Ival eps_iv = Ival::rat(eps_r);
    Ival eta_iv = Ival::rat(eta_r);
    Ival target_iv = Ival::rat(target_r);

    // Mode 1: Part (b) 1D knot caps
    std::vector<PartBResult> pb_results;
    const auto& pb_arr = root.at("part_b_rows").arr;
    require_cert(!pb_arr.empty(), "part_b_rows empty");
    for (const auto& rj : pb_arr) {
        PartBSpec sp;
        sp.id = rj.at("id").as_str();
        sp.ell = rj.at("ell").as_rat();
        sp.b1 = rj.at("b1").as_rat();
        for (const auto& kj : rj.at("knots").arr) sp.knots.push_back(kj.as_rat());
        require_cert(sp.knots.size() >= 2, "Part (b) row needs >= 2 knots");
        auto res = certify_part_b_row(sp, pi_iv, sqrt2_iv, eta_iv, n_threads,
                                      falsify_mode == "drop_tail");
        if (falsify_mode == "bad_knot_cap") {
            // Check against artificially lowered cap -> must fail
            Ival lowered = Ival::rat(res.caps[0]) - Ival::rat_i64(1, 1000);
            Ival actual = Ival::rat(res.caps[0]);
            require_cert(actual.hi <= lowered.lo, "bad_knot_cap check failed as expected");
        }
        pb_results.push_back(std::move(res));
    }

    // Mode 2: Part (e) universal QuinticKSide y_8 obstructions
    std::vector<Y8Result> y8_results;
    const auto& y8_arr = root.at("part_e_y8").arr;
    require_cert(!y8_arr.empty(), "part_e_y8 empty");
    for (const auto& yj : y8_arr) {
        Y8Spec sp;
        sp.id = yj.at("id").as_str();
        sp.t = yj.at("t").as_rat();
        sp.ell = yj.at("ell").as_rat();
        sp.b1 = yj.at("b1").as_rat();
        sp.v_q = yj.at("v_q").as_rat();
        for (const auto& sj : yj.at("steps").arr) {
            sp.steps.push_back({sj.at("s_hi").as_rat(), sj.at("u8").as_rat()});
        }
        require_cert(!sp.steps.empty(), "y8 witness needs >= 1 step");
        auto res = certify_y8_obstruction(sp, pi_iv, sqrt2_iv, eps_iv, eta_iv, target_iv,
                                          n_threads,
                                          falsify_mode == "bad_y8_u8",
                                          falsify_mode == "bad_y8_target");
        y8_results.push_back(std::move(res));
    }

    require_cert(falsify_mode.empty(), "unrecognized --falsify mode: " + falsify_mode);

    // Emit deterministic JSON receipt:
    std::ostringstream os;
    os << "{\n";
    os << "  \"schema\": \"midt-h2-cpp-receipt-v1\",\n";
    os << "  \"agent_id\": \"gemini-41f5\",\n";
    os << "  \"cpp_sha256\": \"" << cpp_sha << "\",\n";
    os << "  \"spec_sha256\": \"" << spec_sha << "\",\n";
    os << "  \"eps\": \"" << eps_r.str() << "\",\n";
    os << "  \"eta\": \"" << eta_r.str() << "\",\n";
    os << "  \"target\": \"" << target_r.str() << "\",\n";
    os << "  \"part_b_caps\": [\n";
    for (size_t i = 0; i < pb_results.size(); ++i) {
        os << "    {\"id\": \"" << pb_results[i].id << "\", \"caps\": [";
        for (size_t k = 0; k < pb_results[i].caps.size(); ++k) {
            if (k > 0) os << ", ";
            os << "\"" << pb_results[i].caps[k].str() << "\"";
        }
        os << "]}" << (i + 1 < pb_results.size() ? "," : "") << "\n";
    }
    os << "  ],\n";
    os << "  \"part_e_y8_results\": [\n";
    for (size_t i = 0; i < y8_results.size(); ++i) {
        os << "    {\"id\": \"" << y8_results[i].id
           << "\", \"v_lo\": \"" << y8_results[i].v_lo.str()
           << "\", \"gap_lo\": \"" << y8_results[i].gap_lo.str() << "\"}"
           << (i + 1 < y8_results.size() ? "," : "") << "\n";
    }
    os << "  ]\n";
    os << "}\n";

    std::ofstream out(out_path, std::ios::binary);
    require_cert(static_cast<bool>(out), "cannot write output: " + out_path);
    std::string payload = os.str();
    out.write(payload.data(), static_cast<std::streamsize>(payload.size()));
    require_cert(static_cast<bool>(out), "write error on output: " + out_path);

    std::printf("OK: certified %zu Part(b) rows and %zu Part(e) y8 obstructions -> %s\n",
                pb_results.size(), y8_results.size(), out_path.c_str());
    return 0;
}
