// tools/gen_matrix_phase.mjs
// Regenerate the Lean constants from the same integers as the independent replay.
import assert from "node:assert/strict";
import { readFileSync, writeFileSync } from "node:fs";

const source = new URL("../data/matrix-phase.json", import.meta.url);
const target = new URL("../Grothe/Phase/MatrixCertificate.lean", import.meta.url);
const [mode, ...rest] = process.argv.slice(2);
assert.ok((mode === undefined || mode === "--check") && rest.length === 0);
const { d, ts, ps, rs, uv } = JSON.parse(readFileSync(source, "utf8"));
assert.equal(d, 214);
assert.equal(ts.length, ps.length);
assert.equal(rs.length, uv.length + 1);
assert.equal(rs[0], 0);
assert.equal(rs.at(-1), 10000);
for (const n of [...ts, ...ps, ...rs, ...uv.flat()]) {
  assert.ok(Number.isSafeInteger(n));
}
assert.ok(ps.every(n => n >= 0));
for (const seq of [[42800, ...ts], rs]) {
  assert.ok(seq.every((x, i) => i === 0 || seq[i - 1] < x));
}

function format(rows, cols) {
  const lines = [];
  for (let i = 0; i < rows.length; i += cols) {
    lines.push("  " + rows.slice(i, i + cols).join(", "));
  }
  return lines.join(",\n") + "]";
}

const start = "-- Begin generated data (tools/gen_matrix_phase.mjs)";
const end = "-- End generated data";
const block = [
  start,
  "/-- The nonnegative truncated powers used in the potential. -/",
  "def knots : Knots := [",
  format(ts.map((t, i) => `(${t},${ps[i]})`), 4),
  "",
  "private def multipliers : List (ℤ × ℤ × ℤ) := [",
  format(uv.map(([u, v], i) => `(${rs[i + 1] * 10 ** 6},${u},${v})`), 2),
  end,
].join("\n");
const lean = readFileSync(target, "utf8");
const first = lean.indexOf(start);
const last = lean.indexOf(end);
assert.ok(0 <= first && first < last);
assert.equal(first, lean.lastIndexOf(start));
assert.equal(last, lean.lastIndexOf(end));
const result = lean.slice(0, first) + block + lean.slice(last + end.length);
if (mode === "--check") {
  assert.equal(lean, result, "Run node tools/gen_matrix_phase.mjs to update the Lean data");
} else if (lean !== result) {
  writeFileSync(target, result);
}
