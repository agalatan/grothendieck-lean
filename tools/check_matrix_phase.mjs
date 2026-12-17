// tools/check_matrix_phase.mjs
// Run with node tools/check_matrix_phase.mjs. See docs/MatrixPhase.tex.
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

const source = new URL("../data/matrix-phase.json", import.meta.url);
const table = JSON.parse(readFileSync(source, "utf8"));
const integer = (x) => {
  assert(Number.isSafeInteger(x));
  return BigInt(x);
};

// All rational inputs below use the common denominator D.
const D = 10n ** 10n;
const d = integer(table.d) * 10n ** 7n;
const B = 3754310000n;
const knots = table.ts.map((n) => integer(n) * 10n ** 5n);
const weights = table.ps.map(integer);
const rGrid = table.rs.map((n) => integer(n) * 10n ** 6n);
const endpoints = [0n, 2n * d, ...knots];

assert.equal(d, 2140000000n);
assert.equal(262000n * (B + d), 196477n * (D - d));
assert(4n * (B + d) < 3n * (D - d));
assert.equal(knots.length, weights.length);
assert.equal(rGrid.length, table.uv.length + 1);
assert.equal(rGrid[0], 0n);
assert.equal(rGrid.at(-1), D);
for (const list of [endpoints, rGrid]) {
  for (let i = 1; i < list.length; i++) assert(list[i - 1] < list[i]);
}
assert(weights.every((p) => p >= 0n));

// Margin as a + b y + c y^2 + e y^4 for the unscaled variable y.
// Multiply by 2 D^3, and additionally by the integer 2d on the first piece.
function margin(r, u, v, piece) {
  let a = 2n * D ** 2n * (B + 2n * d) - 2n * D * (u + v) * r;
  const b = 2n * D ** 2n * (v - 2n * D);
  let c = 2n * D ** 2n * (D + u);
  let e = 0n;
  for (let j = 0; j < knots.length; j++) {
    const p = weights[j];
    assert.equal(knots[j] ** 2n % D, 0n);
    const t = knots[j] ** 2n / D;
    // The j-th contribution to h(y^2) - r h'(y^2) is either
    // p t^2/2 or p (-r t + (t+r)y^2 - y^4/2).
    if (knots[j] <= endpoints[piece]) {
      a += p * t * t;
    } else {
      a -= 2n * p * r * t;
      c += 2n * D * p * (t + r);
      e -= D ** 2n * p;
    }
  }
  if (piece === 0) {
    // Replace 2d + (v-2)y by (v-1)y^2/(2d).
    return [
      (a - 4n * D ** 2n * d) * 2n * d,
      0n,
      c * 2n * d + 2n * D ** 3n * (v - D),
      e * 2n * d,
    ];
  }
  return [a, b, c, e];
}

// For y = (l + (h-l)x)/q with 0 <= x <= 1, multiply by q^4.
// Replace x^3 and x^4 by x^2 in terms with nonpositive coefficients.
function nonnegative([a, b, c, e], l, h, q) {
  assert(e <= 0n && 0n <= l && l < h && q > 0n);
  const s = h - l;
  const A = a * q ** 4n + b * l * q ** 3n + c * l ** 2n * q ** 2n + e * l ** 4n;
  const B = s * (b * q ** 3n + 2n * c * l * q ** 2n + 4n * e * l ** 3n);
  const C = s ** 2n * (c * q ** 2n + e * (6n * l ** 2n + 4n * l * s + s ** 2n));
  // Check endpoints, then the vertex if it can be an interior minimum.
  return A >= 0n && A + B + C >= 0n &&
    (B >= 0n || 2n * C + B <= 0n || 4n * C * A >= B ** 2n);
}

function checkTail([a, b, c, e], l) {
  assert(e === 0n && c > 0n);
  assert(4n * a * c >= b * b ||
    (b * D + 2n * c * l >= 0n && a * D ** 2n + b * D * l + c * l ** 2n >= 0n));
}

let finite = 0;
let splits = 0;
let tails = 0;
for (let i = 0; i < table.uv.length; i++) {
  assert.equal(table.uv[i].length, 2);
  const [u, v] = table.uv[i].map(integer);
  // Affine dependence on r makes both endpoints sufficient.
  for (const r of [rGrid[i], rGrid[i + 1]]) {
    for (let j = 0; j + 1 < endpoints.length; j++) {
      const coeff = margin(r, u, v, j);
      const l = endpoints[j];
      const h = endpoints[j + 1];
      finite++;
      if (nonnegative(coeff, l, h, D)) continue;
      assert(nonnegative(coeff, 2n * l, l + h, 2n * D));
      assert(nonnegative(coeff, l + h, 2n * h, 2n * D));
      splits++;
    }
    checkTail(margin(r, u, v, endpoints.length - 1), endpoints.at(-1));
    tails++;
  }
}
console.log(`Verified ${finite} finite intervals, ${splits} midpoint splits, ${tails} tails.`);
console.log("Certified (B+d)/(1-d) = 196477/262000 < 3/4.");

// The finite example uses n = 100^2 and a 1/500-net.
assert.equal(1n * 1000n / 200n + 1000n / 500n, 7n);
assert.equal(7n ** 2n * D * 786000n, 49n * (D - d) * 1000n ** 2n);
assert.equal(786000n * 196477n, 589431n * 262000n);
assert(3n * (786000n - 49n) > 4n * 589431n);

// Numerical consequence of the separate U/V and V/C bounds.
assert(71468503372n * 100000n > 71313546549n * 100217n);
