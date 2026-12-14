// Exploratory: a memory that stores, for every two positions, WHICH ordered sign
// pairs occurred in the library (four flags per pair), and charges one unit for
// every pair of a candidate word that never occurred. Exhaustive over every
// target, every omitted set and every flipped set.
import { readFileSync } from 'node:fs';
const repo = '/Users/ramith/code/pwfa/docs/experiments';
const libs = [['Original', `${repo}/first-recall/words.txt`], ['Second', `${repo}/queried-bit-recall/replication/words.txt`], ['Third', `${repo}/third-library/words.txt`]];
const N = 16;
const spin = (c) => (c === '1' ? 1 : -1);
const idx = (a) => (a > 0 ? 1 : 0);

function build(words) {
  const S = words.map((w) => [...w].map(spin));
  // seen[i][j][a][b] and count[i][j][a][b]
  const count = Array.from({ length: N }, () => Array.from({ length: N }, () => [[0, 0], [0, 0]]));
  for (const s of S) for (let i = 0; i < N; i++) for (let j = 0; j < N; j++) if (i !== j) count[i][j][idx(s[i])][idx(s[j])]++;
  return { S, count, P: S.length };
}
// cost of setting position j to sign s, given the other set positions
function costClipped(mem, x, j, s) { let c = 0; for (let a = 0; a < N; a++) if (a !== j && x[a] !== 0 && mem.count[j][a][idx(s)][idx(x[a])] === 0) c++; return c; }
function costLinear(mem, x, j, s) { let c = 0; for (let a = 0; a < N; a++) if (a !== j && x[a] !== 0) c += mem.P - mem.count[j][a][idx(s)][idx(x[a])]; return c; }
function settle(mem, cue, cost) {
  const x = cue.slice();
  for (let sweep = 0; sweep < 60; sweep++) {
    let changed = false;
    for (let j = 0; j < N; j++) {
      const cp = cost(mem, x, j, 1), cm = cost(mem, x, j, -1);
      const s = cp < cm ? 1 : cm < cp ? -1 : x[j];
      if (s !== x[j]) { x[j] = s; changed = true; }
    }
    if (!changed) break;
  }
  return x;
}
const energy = (mem, x) => { let e = 0; for (let i = 0; i < N; i++) for (let j = i + 1; j < N; j++) if (mem.count[i][j][idx(x[i])][idx(x[j])] === 0) e++; return e; };
const same = (x, s) => { for (let i = 0; i < N; i++) if (x[i] !== s[i]) return false; return true; };

function* combos(arr, k, start = 0, pre = []) { if (pre.length === k) { yield pre; return; } for (let i = start; i < arr.length; i++) yield* combos(arr, k, i + 1, [...pre, arr[i]]); }

for (const [label, path] of libs) {
  const words = readFileSync(path, 'utf8').split('\n').filter(Boolean);
  const mem = build(words);
  // how many of all 65,536 words cost nothing, and what do the mirror images cost?
  let zero = 0; const zeros = [];
  for (let v = 0; v < 65536; v++) { const x = Array.from({ length: N }, (_, i) => ((v >> (15 - i)) & 1 ? 1 : -1)); if (energy(mem, x) === 0) { zero++; zeros.push(v.toString(2).padStart(16, '0')); } }
  const mirrorCost = mem.S.map((s) => energy(mem, s.map((v) => -v)));
  console.log(`\n=== ${label}: words with zero cost among all 65,536: ${zero} (stored: 4)  ${zero > 4 ? 'extra: ' + zeros.filter((z) => !words.includes(z)).join(',') : ''}`);
  console.log(`    cost of each stored word's mirror image: ${mirrorCost.join(', ')}`);
  for (const [f, h] of [[2, 2], [3, 3]]) {
    let cases = 0; const hit = { clipped: [0, 0, 0, 0], linear: [0, 0, 0, 0] }; let unresolved = 0;
    mem.S.forEach((t, k) => {
      for (const hid of combos([...Array(N).keys()], h)) {
        const rest = [...Array(N).keys()].filter((p) => !hid.includes(p));
        for (const fl of combos(rest, f)) {
          const cue = t.slice(); for (const p of hid) cue[p] = 0; for (const p of fl) cue[p] = -cue[p];
          cases++;
          const a = settle(mem, cue, costClipped); if (same(a, t)) hit.clipped[k]++; else if (a.includes(0)) unresolved++;
          const b = settle(mem, cue, costLinear); if (same(b, t)) hit.linear[k]++;
        }
      }
    });
    const pct = (v) => (100 * v.reduce((p, q) => p + q, 0) / cases).toFixed(2) + '%';
    const per = (v) => v.map((q) => (100 * q / (cases / 4)).toFixed(0) + '%').join(' ');
    console.log(`  f=h=${f}: cases ${cases} | unseen-pair (four flags per pair), sign updates: ${pct(hit.clipped)} per word ${per(hit.clipped)} (unresolved ${unresolved}) | ordered counts used linearly: ${pct(hit.linear)} per word ${per(hit.linear)}`);
  }
}
