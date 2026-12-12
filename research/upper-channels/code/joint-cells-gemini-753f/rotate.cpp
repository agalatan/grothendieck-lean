// research/upper-channels/code/joint-cells-gemini-753f/rotate.cpp
// Signed dyadic matrix products with compact upper-triangular mode tables and pre-contracted fast coordinate.
#include <algorithm>
#include <cassert>
#include <cstdint>
#include <cstdlib>
#include <fstream>
#include <iostream>
#include <vector>

#ifdef NDEBUG
#error Enable assertions
#endif

using Z = int64_t;
using Wide = __int128;
using UWide = unsigned __int128;
using Row = std::vector<Z>;
constexpr int bins = 160;
constexpr Z B = Z{1} << 58;
constexpr Z R_DEN = 20000;
constexpr uint64_t R_DEN_U = 20000ULL;
constexpr uint64_t R_DEN2_U = R_DEN_U * R_DEN_U;

static void require_true(bool ok) {
    if (!ok) std::abort();
}

// Exact signed 128-bit integer truncation toward zero by a 31-bit compile-time constant,
// avoiding software __divti3 calls via three 64-bit divisions.
template <uint64_t D>
static inline Wide div_const(Wide z) {
    static_assert(D > 0 && D < (uint64_t{1} << 31));
    UWide u = z < 0 ? -static_cast<UWide>(z) : static_cast<UWide>(z);
    uint64_t hi = static_cast<uint64_t>(u >> 64);
    uint64_t lo = static_cast<uint64_t>(u);
    if (hi == 0) {
        Wide q = static_cast<Wide>(lo / D);
        return z < 0 ? -q : q;
    }
    uint64_t q_hi = hi / D;
    uint64_t r_hi = hi - q_hi * D;
    uint64_t mid = (r_hi << 32) | (lo >> 32);
    uint64_t q_mid = mid / D;
    uint64_t r_mid = mid - q_mid * D;
    uint64_t bot = (r_mid << 32) | (lo & 0xFFFFFFFFULL);
    uint64_t q_bot = bot / D;
    UWide q = (static_cast<UWide>(q_hi) << 64)
            | (static_cast<UWide>(q_mid) << 32)
            | q_bot;
    return z < 0 ? -static_cast<Wide>(q) : static_cast<Wide>(q);
}

static inline size_t tri_idx(int n, int i, int j) {
    return static_cast<size_t>(i) * n - static_cast<size_t>(i) * (i - 1) / 2 + static_cast<size_t>(j);
}

static Row read_row(std::ifstream &in, int count) {
    Row v(count);
    in.read(reinterpret_cast<char *>(v.data()), count * sizeof(Z));
    require_true(in.good());
    for (Z x : v) require_true(-B <= x && x <= B);
    return v;
}

static Z round_fixed(Wide x) {
    // C++20 arithmetic shift. Saturation cannot increase error to a target in [-1, 1].
    return std::clamp<Wide>((x + B / 2) >> 58, -B, B);
}

static Z mul(Z a, Z b) { return round_fixed(Wide(a) * b); }

static Wide dot(const Z *a, const Z *b, int n) {
    Wide total = 0;
    for (int j = 0; j < n; ++j) total += Wide(a[j]) * b[j];
    return total;
}

// Compact upper-triangular storage (0 <= i < n, 0 <= j < n - i) halves per-thread RAM at n = 10000.
static Row mode(int m, const Row &cells, const std::vector<Row> &lag, int n, int offset = 0) {
    const Row &left = lag[std::abs(m)], &right = lag[offset + std::abs(1 - m)];
    Row cols(bins * bins);
    for (int i = 0; i < bins; ++i)
        for (int j = 0; j < bins; ++j) cols[j * bins + i] = cells[i * bins + j];
    Row result(static_cast<size_t>(n) * (n + 1) / 2);
    for (int i = 0; i < n; ++i) {
        Z temp[bins];
        for (int j = 0; j < bins; ++j)
            temp[j] = round_fixed(dot(&left[i * bins], &cols[j * bins], bins));
        size_t base = tri_idx(n, i, 0);
        for (int j = 0; j < n - i; ++j)
            result[base + j] = round_fixed(dot(temp, &right[j * bins], bins));
    }
    return result;
}

static void advance(int n, int i, const Row &roots, const Row &prev, Row &next, Z c, Z s) {
    Z a = mul(roots[n - i], -s), b = mul(roots[i], c);
    Z d = mul(roots[n - i], c), e = mul(roots[i], s);
    Z lo = 0, hi = 0;
    for (int j = 0; j <= n; ++j) {
        Wide v = Wide(hi) * roots[j];
        if (j < n) {
            Z x = i < n ? prev[i * n + j] : 0;
            Z y = i > 0 ? prev[(i - 1) * n + j] : 0;
            lo = mul(a, x) + mul(b, y);
            hi = mul(d, x) + mul(e, y);
            v += Wide(lo) * roots[n - j];
        }
        next[i * (n + 1) + j] = round_fixed(v);
    }
}

static void emit(std::ofstream &out, const std::vector<Wide> &energy) {
    for (Wide x : energy) {
        require_true(x >= 0);
        uint64_t pair[2] = {uint64_t(x), uint64_t(x >> 64)};
        out.write(reinterpret_cast<char *>(pair), sizeof(pair));
    }
    require_true(out.good());
}

using Polynomial = std::vector<Wide>;

// Multiply a scaled integer polynomial by x (r/R_DEN - (1 - r/R_DEN) x)^2 modulo x^n.
static void shift(Polynomial &p, int n, Z r) {
    Z s = r - R_DEN;
    Wide rr = Wide(r) * r, two_rs = Wide(2) * r * s, ss = Wide(s) * s;
    for (int j = n - 1; j >= 3; --j) {
        Wide z = p[j - 1] * rr + p[j - 2] * two_rs + p[j - 3] * ss;
        p[j] = div_const<R_DEN2_U>(z);
    }
    if (n > 2) p[2] = div_const<R_DEN2_U>(p[1] * rr + p[0] * two_rs);
    if (n > 1) p[1] = div_const<R_DEN2_U>(p[0] * rr);
    if (n > 0) p[0] = 0;
}

// Contract the shared fast coordinate i once across all slow rates.
static Polynomial precontract(const Polynomial &energy, int n, Z a) {
    Polynomial cols(size_t(n) * n);
    #pragma omp parallel for schedule(dynamic)
    for (int j = 0; j < n; ++j) {
        Polynomial p(n - j);
        for (int i = n - 1 - j; i >= 0; --i) {
            shift(p, n - j - i, a);
            p[0] = energy[size_t(i) * n + j];
        }
        std::copy(p.begin(), p.end(), cols.begin() + size_t(j) * n);
    }
    return cols;
}

static Polynomial eval_slow(const Polynomial &cols, int n, Z a, Z b, int parity) {
    Polynomial p(n);
    for (int j = n - 1; j >= 0; --j) {
        shift(p, n - j, b);
        for (int k = 0; k < n - j; ++k) p[k] += cols[size_t(j) * n + k];
    }
    Z r = parity ? a : b;
    for (int k = n - 1; k >= 0; --k)
        p[k] = div_const<R_DEN_U>(Wide(r) * p[k] + (k ? Wide(r - R_DEN) * p[k - 1] : 0));
    return p;
}

static void reflect(std::ifstream &in, const char *path, std::ofstream &out) {
    std::ifstream radial(path, std::ios::binary);
    auto h = read_row(in, 3);
    require_true(h[0] > 0 && h[0] <= 10000 && h[1] > 0 && h[1] <= R_DEN);
    require_true(h[2] > 0 && h[2] <= 32);
    int n = h[0];
    Row rates = read_row(in, h[2]);
    std::vector<Row> lag, cells;
    for (int i = 0; i < 84; ++i) lag.push_back(read_row(radial, n * bins));
    for (int i = 0; i < 164; ++i) cells.push_back(read_row(in, bins * bins));
    require_true(in.peek() == EOF && radial.peek() == EOF);
    Polynomial energy[2] = {Polynomial(size_t(n) * n), Polynomial(size_t(n) * n)};
    #pragma omp parallel for schedule(dynamic)
    for (int m = -40; m <= 41; ++m) {
        int a = std::abs(m), b = std::abs(1 - m), offset = 2 * (m + 40);
        auto re = mode(m, cells[offset], lag, n, 42);
        auto im = mode(m, cells[offset + 1], lag, n, 42);
        #pragma omp critical
        {
            for (int u = 0; u < n; ++u) {
                size_t base = tri_idx(n, u, 0);
                for (int v = 0; u + v + (a + b - 1) / 2 < n; ++v) {
                    Wide x = re[base + v], y = im[base + v];
                    energy[a % 2][size_t(u + a / 2) * n + v + b / 2] += (x * x + y * y) >> 26;
                }
            }
        }
    }
    Wide mass = 0;
    for (auto &row : energy)
        for (Wide x : row) mass += x;
    require_true(mass <= (Wide(2) << 90));
    auto cols_even = precontract(energy[0], n, h[1]);
    energy[0].clear();
    energy[0].shrink_to_fit();
    auto cols_odd = precontract(energy[1], n, h[1]);
    energy[1].clear();
    energy[1].shrink_to_fit();
    for (Z rate : rates) {
        require_true(rate > 0 && rate <= R_DEN);
        auto even = eval_slow(cols_even, n, h[1], rate, 0);
        auto odd = eval_slow(cols_odd, n, h[1], rate, 1);
        for (int i = 0; i < n; ++i) {
            Wide x = even[i] - odd[i];
            uint64_t pair[2] = {uint64_t(x), uint64_t(x >> 64)};
            out.write(reinterpret_cast<char *>(pair), sizeof(pair));
        }
        std::cerr << "Reflected rate " << rate << '\n';
    }
    out.close();
    require_true(out.good());
}

int main(int argc, char **argv) {
    require_true(argc == 3 || argc == 4);
    for (Wide z : {Wide(0), Wide(1), Wide(-1), Wide(399999999), Wide(-399999999),
                   Wide(400000000), Wide(-400000000), (Wide(1) << 120) + 123456789,
                   -((Wide(1) << 120) + 987654321)}) {
        require_true(div_const<R_DEN2_U>(z) == z / Wide(R_DEN2_U));
        require_true(div_const<R_DEN_U>(z) == z / Wide(R_DEN_U));
    }
    std::ifstream in(argv[1], std::ios::binary);
    std::ofstream out(argv[2], std::ios::binary);
    if (argc == 4) {
        reflect(in, argv[3], out);
        return 0;
    }
    Row head = read_row(in, 4);
    require_true(head[0] > 0 && head[0] <= 1920);
    int N = head[0];
    std::vector<Row> cells, root(1), lag, band(33);
    for (int j = 0; j < 33; ++j) cells.push_back(read_row(in, bins * bins));
    for (int n = 1; n <= N; ++n) root.push_back(read_row(in, n + 1));
    for (int j = 0; j < 18; ++j) lag.push_back(read_row(in, N * bins));
    require_true(in.peek() == EOF);
    #pragma omp parallel for schedule(dynamic)
    for (int m = -15; m <= 17; ++m)
        band[m + 15] = mode(m, cells[m + 15], lag, N);

    Row atten(2 * N + 1, B);
    for (int i = 1; i <= 2 * N; ++i) atten[i] = mul(atten[i - 1], head[3]);
    Row prev(1, B);
    for (int k = 0; k < N; ++k) {
        int n = k + 1, width = std::min(N - k, n + 1);
        int count = std::min(2 * k + 2, N - k);
        Row next((n + 1) * (n + 1)), wick(n * 33);
        std::vector<Wide> squares(width * count);
        for (int j = 0; j < n; ++j) {
            for (int i = std::max(0, j - 15); i <= std::min(n, j + 17); ++i) {
                int m = i - j + 15, p = std::min(i, j), q = std::min(n - i, n - 1 - j);
                wick[j * 33 + m] = mul(band[m][tri_idx(N, p, q)], atten[2 * k + 1 - i - j]);
            }
        }
        #pragma omp parallel
        {
            #pragma omp for
            for (int i = 0; i <= n; ++i)
                advance(n, i, root[n], prev, next, head[1], head[2]);
            Row temp(n);
            #pragma omp for schedule(dynamic, 4)
            for (int i = 0; i < width; ++i) {
                for (int j = 0; j < n; ++j) {
                    int first = std::max(0, j - 15), last = std::min(n, j + 17);
                    temp[j] = round_fixed(dot(&wick[j * 33 + first - j + 15],
                                              &next[i * (n + 1) + first], last - first + 1));
                }
                for (int j = 0; j < std::min(n, count - i); ++j) {
                    Z z = round_fixed(dot(temp.data(), &prev[j * n], n));
                    squares[i * count + i + j] = Wide(z) * z;
                }
            }
        }
        std::vector<Wide> energy(count);
        for (int i = 0; i < width; ++i)
            for (int v = 0; v < count; ++v) energy[v] += squares[i * count + v];
        emit(out, energy);
        prev.swap(next);
        if (k % 200 == 0) std::cerr << "Grade " << k << '\n';
    }
    out.close();
    require_true(out.good());
}
