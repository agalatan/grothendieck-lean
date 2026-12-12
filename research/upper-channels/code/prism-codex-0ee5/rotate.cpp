// research/upper-channels/code/prism-codex-0ee5/rotate.cpp
// Signed dyadic matrix products. The only output is the sum of squares per bidegree.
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
using Row = std::vector<Z>;
constexpr int bins = 160;
constexpr Z B = Z{1} << 58;

static Row read_row(std::ifstream &in, int count) {
    Row v(count);
    in.read(reinterpret_cast<char *>(v.data()), count * sizeof(Z));
    assert(in.good());
    for (Z x : v) assert(-B <= x && x <= B);
    return v;
}

static Z round_fixed(Wide x) {
    // C++20 arithmetic shift. Saturation cannot increase error to a target in [-1,1].
    return std::clamp<Wide>((x + B/2) >> 58, -B, B);
}

static Z mul(Z a, Z b) { return round_fixed(Wide(a)*b); }

static Wide dot(const Z *a, const Z *b, int n) {
    Wide total = 0;
    for (int j = 0; j < n; ++j) total += Wide(a[j])*b[j];
    return total;
}

static Row mode(int m, const Row &cells, const std::vector<Row> &lag, int n, int offset = 0) {
    const Row &left = lag[std::abs(m)], &right = lag[offset + std::abs(1-m)];
    Row cols(bins*bins);
    for (int i = 0; i < bins; ++i)
        for (int j = 0; j < bins; ++j) cols[j*bins+i] = cells[i*bins+j];
    Row result(n*n);
    for (int i = 0; i < n; ++i) {
        Z temp[bins];
        for (int j = 0; j < bins; ++j)
            temp[j] = round_fixed(dot(&left[i*bins], &cols[j*bins], bins));
        for (int j = 0; j < n-i; ++j)
            result[i*n+j] = round_fixed(dot(temp, &right[j*bins], bins));
    }
    return result;
}

// Compress the previous rotation tensored with the one-particle matrix.
static void advance(int n, int i, const Row &roots, const Row &prev, Row &next, Z c, Z s) {
    Z a = mul(roots[n-i], -s), b = mul(roots[i], c);
    Z d = mul(roots[n-i], c), e = mul(roots[i], s);
    Z lo = 0, hi = 0;
    for (int j = 0; j <= n; ++j) {
        Wide v = Wide(hi)*roots[j];
        if (j < n) {
            Z x = i < n ? prev[i*n+j] : 0;
            Z y = i > 0 ? prev[(i-1)*n+j] : 0;
            lo = mul(a,x) + mul(b,y);
            hi = mul(d,x) + mul(e,y);
            v += Wide(lo)*roots[n-j];
        }
        next[i*(n+1)+j] = round_fixed(v);
    }
}

static void emit(std::ofstream &out, const std::vector<Wide> &energy) {
    for (Wide x : energy) {
        assert(x >= 0);
        uint64_t pair[2] = {uint64_t(x), uint64_t(x >> 64)};
        out.write(reinterpret_cast<char *>(pair), sizeof(pair));
    }
    assert(out.good());
}

using Polynomial = std::vector<Wide>;

// A scaled integer polynomial times x (r - (1-r)x)^2 modulo x^n.
// r is supplied in thousandths. Descending update permits aliasing.
static void shift(Polynomial &p, int n, int r) {
    Z s = r - 1000;
    for (int j = n-1; j > 0; --j) {
        Wide z = p[j-1]*r*r;
        if (j >= 2) z += p[j-2]*(2*r*s);
        if (j >= 3) z += p[j-3]*s*s;
        p[j] = z / 1000000;
    }
    p[0] = 0;
}

static Polynomial compose(const Polynomial &energy, int n, int a, int b, int parity) {
    // At fixed i, contract the second coordinate, summing over j.
    Polynomial rows(n*n);
    #pragma omp parallel for schedule(dynamic)
    for (int i = 0; i < n; ++i) {
        Polynomial p(n-i);
        for (int j = n-1-i; j >= 0; --j) {
            shift(p,n-i-j,b);
            p[0] = energy[i*n+j];
        }
        std::copy(p.begin(),p.end(),rows.begin()+i*n);
    }
    Polynomial p(n);
    for (int i = n-1; i >= 0; --i) {
        shift(p,n-i,a);
        for (int k = 0; k < n-i; ++k) p[k] += rows[i*n+k];
    }
    Z r = parity ? a : b;
    for (int k = n-1; k >= 0; --k)
        p[k] = (r*p[k]+(k ? (r-1000)*p[k-1] : 0))/1000;
    return p;
}

static void reflect(std::ifstream &in, const char *path, std::ofstream &out) {
    std::ifstream radial(path, std::ios::binary);
    auto h = read_row(in,3);
    assert(h[0] > 0 && h[0] <= 2500 && h[1] > 0 && h[1] <= 1000);
    assert(h[2] > 0 && h[2] <= 32);
    int n = h[0];
    Row rates = read_row(in,h[2]);
    std::vector<Row> lag, cells;
    for (int i = 0; i < 84; ++i) lag.push_back(read_row(radial,n*bins));
    for (int i = 0; i < 164; ++i) cells.push_back(read_row(in,bins*bins));
    assert(in.peek() == EOF && radial.peek() == EOF);
    Polynomial energy[2] = {Polynomial(n*n),Polynomial(n*n)};
    #pragma omp parallel for schedule(dynamic)
    for (int m = -40; m <= 41; ++m) {
        int a = std::abs(m), b = std::abs(1-m), offset = 2*(m+40);
        auto re = mode(m,cells[offset],lag,n,42);
        auto im = mode(m,cells[offset+1],lag,n,42);
        #pragma omp critical
        {
            for (int u = 0; u < n; ++u) {
                for (int v = 0; u+v+(a+b-1)/2 < n; ++v) {
                    Wide x = re[u*n+v], y = im[u*n+v];
                    // Squared energies are floored on the 2^-90 grid.
                    energy[a%2][(u+a/2)*n+v+b/2] += (x*x+y*y) >> 26;
                }
            }
        }
    }
    Wide mass = 0;
    for (auto &row : energy) for (Wide x : row) mass += x;
    assert(mass <= (Wide(2)<<90));
    for (Z rate : rates) {
        assert(rate > 0 && rate <= 1000);
        auto even = compose(energy[0],n,h[1],rate,0);
        auto odd = compose(energy[1],n,h[1],rate,1);
        for (int i = 0; i < n; ++i) {
            Wide x = even[i]-odd[i];
            uint64_t pair[2] = {uint64_t(x),uint64_t(x>>64)};
            out.write(reinterpret_cast<char *>(pair),sizeof(pair));
        }
        std::cerr << "Reflected rate " << rate << '\n';
    }
    out.close();
    assert(out.good());
}

int main(int argc, char **argv) {
    assert(argc == 3 || argc == 4);
    std::ifstream in(argv[1], std::ios::binary);
    std::ofstream out(argv[2], std::ios::binary);
    if (argc == 4) { reflect(in,argv[3],out); return 0; }
    Row head = read_row(in,4);
    assert(head[0] > 0 && head[0] <= 1600);
    int N = head[0];
    std::vector<Row> cells, root(1), lag, band(33);
    for (int j = 0; j < 33; ++j) cells.push_back(read_row(in,bins*bins));
    for (int n = 1; n <= N; ++n) root.push_back(read_row(in,n+1));
    for (int j = 0; j < 18; ++j) lag.push_back(read_row(in,N*bins));
    assert(in.peek() == EOF);
    #pragma omp parallel for schedule(dynamic)
    for (int m = -15; m <= 17; ++m)
        band[m+15] = mode(m, cells[m+15], lag, N);

    Row atten(2*N+1, B);
    for (int i = 1; i <= 2*N; ++i) atten[i] = mul(atten[i-1],head[3]);
    Row prev(1,B);
    for (int k = 0; k < N; ++k) {
        int n = k+1, width = std::min(N-k, n+1);
        int count = std::min(2*k+2,N-k);
        Row next((n+1)*(n+1)), wick(n*33);
        std::vector<Wide> squares(width*count);
        for (int j = 0; j < n; ++j) {
            for (int i = std::max(0,j-15); i <= std::min(n,j+17); ++i) {
                int m = i-j+15, p = std::min(i,j), q = std::min(n-i,n-1-j);
                wick[j*33+m] = mul(band[m][p*N+q],atten[2*k+1-i-j]);
            }
        }
        #pragma omp parallel
        {
            #pragma omp for
            for (int i = 0; i <= n; ++i)
                advance(n,i,root[n],prev,next,head[1],head[2]);
            Row temp(n);
            #pragma omp for schedule(dynamic,4)
            for (int i = 0; i < width; ++i) {
                for (int j = 0; j < n; ++j) {
                    int first = std::max(0,j-15), last = std::min(n,j+17);
                    temp[j] = round_fixed(dot(&wick[j*33+first-j+15],
                                              &next[i*(n+1)+first],last-first+1));
                }
                for (int j = 0; j < std::min(n,count-i); ++j) {
                    Z z = round_fixed(dot(temp.data(),&prev[j*n],n));
                    squares[i*count+i+j] = Wide(z)*z;
                }
            }
        }
        std::vector<Wide> energy(count);
        for (int i = 0; i < width; ++i)
            for (int v = 0; v < count; ++v) energy[v] += squares[i*count+v];
        emit(out, energy);
        prev.swap(next);
        if (k % 100 == 0) std::cerr << "Grade " << k << '\n';
    }
    out.close();
    assert(out.good());
}
