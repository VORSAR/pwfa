"""Follow-up checks for kernel_hold.py. Exploratory, floating point."""
import math, sys
from pathlib import Path
import numpy as np
from kernel_hold import *

root = Path(sys.argv[1])
libs = {"original": root/"first-recall/words.txt",
        "second": root/"queried-bit-recall/replication/words.txt",
        "third": root/"third-library/words.txt"}
rng = np.random.default_rng(7)

def kernel_space(fields):
    A = system(fields)
    rank, ns, s = nullspace(A)
    return ns[:, :2 * N], A.shape[1] - rank   # kernel part of each null vector

def residual(kvec, z):
    """Largest deviation of the site rates from their mean, for kernel vector (Re k, Im k)."""
    k = kvec[:N] + 1j * kvec[N:]
    v = np.array([(np.conj(z[i]) * (k[DISP[i]] * z).sum()).imag for i in range(N)])
    return np.abs(v - v.mean()).max()

print("== the three benchmark libraries")
all_words_space = None
for name, path in libs.items():
    words = path.read_text().split()
    ks, dim = kernel_space([field(w) for w in words])
    print(f"{name}: words={len(words)} kernels holding the library: dim={dim}")
    for count in (2, 3):
        _, d = kernel_space([field(w) for w in words[:count]])
        print(f"   first {count} words only: dim={d}")
    if all_words_space is None: all_words_space = ks

print("== do kernels that hold one library hold every word?")
fresh = [''.join(rng.choice(['0', '1'], 16)) for _ in range(2000)]
worst = 0.0
for kv in all_words_space:
    kv = kv / np.abs(kv).max()
    worst = max(worst, max(residual(kv, field(w)) for w in fresh[:200]))
print(f"largest rate spread over {len(all_words_space)} basis kernels x 200 fresh words: {worst:.2e}")
combo = (rng.standard_normal(len(all_words_space)) @ all_words_space)
combo /= np.abs(combo).max()
print(f"random kernel in that space, 2000 fresh words: {max(residual(combo, field(w)) for w in fresh):.2e}")
print(f"same kernel, an isolated mark: {residual(combo, field(one_mark(5, '1'))):.2e};"
      f" a word with one omission: {residual(combo, field('?' + fresh[0][1:])):.2e}")

print("== is the present structural kernel in that space?")
def bump(s): return math.exp(-s / (1 - s)) if s < 1 else 0.0
def dist2(d):
    x, y = xy(d); x = min(x, NX - x) / NX; y = min(y, NY - y) / NY
    return x * x + y * y
raw = np.array([bump(16 * dist2(d)) for d in range(N)]); raw /= raw.sum()
lag = math.pi / 2 - 0.1
struct = np.concatenate([raw * math.cos(lag), -raw * math.sin(lag)])
Q, _ = np.linalg.qr(all_words_space.T)
inside = Q @ (Q.T @ struct)
print(f"links in the structural kernel: {(raw > 0).sum()}; share of its norm inside the space: "
      f"{np.linalg.norm(inside) / np.linalg.norm(struct):.4f}")
w = libs["original"].read_text().split()[0]
print(f"rate spread of the structural kernel on a stored word: {residual(struct, field(w)):.4f} rad per time unit")

print("== random pairs of words: how much room beyond the all-words space?")
dims = []
for _ in range(200):
    a, b = (''.join(rng.choice(['0', '1'], 16)) for _ in range(2))
    dims.append(kernel_space([field(a), field(b)])[1])
vals, counts = np.unique(dims, return_counts=True)
print("dimension -> number of pairs:", dict(zip(vals.tolist(), counts.tolist())))
dims = []
for _ in range(200):
    ws = [''.join(rng.choice(['0', '1'], 16)) for _ in range(3)]
    dims.append(kernel_space([field(x) for x in ws])[1])
vals, counts = np.unique(dims, return_counts=True)
print("three random words, dimension -> count:", dict(zip(vals.tolist(), counts.tolist())))
dims = []
for _ in range(200):
    a = ''.join(rng.choice(['0', '1'], 16)); b = ''.join('1' if ch == '0' else '0' for ch in a)
    c = ''.join(rng.choice(['0', '1'], 16))
    dims.append((kernel_space([field(a), field(b)])[1], kernel_space([field(a), field(b), field(c)])[1]))
vals, counts = np.unique(np.array(dims), axis=0, return_counts=True)
print("(word + mirror, word + mirror + one more) -> count:", [(tuple(v), int(c)) for v, c in zip(vals.tolist(), counts.tolist())])

print("== spatially regular classes")
def word_from(fn): return ''.join('1' if fn(bit % 4, bit // 4) else '0' for bit in range(16))
import itertools
rows_equal = [word_from(lambda x, y, p=p: p[x]) for p in itertools.product([0, 1], repeat=4)]
cols_equal = [word_from(lambda x, y, p=p: p[y]) for p in itertools.product([0, 1], repeat=4)]
period2x = [word_from(lambda x, y, p=p: p[(x % 2) + 2 * y]) for p in itertools.product([0, 1], repeat=8)]
for name, cls in (("same in every row (16 words)", rows_equal), ("same in every column (16 words)", cols_equal),
                  ("period two along a row (256 words)", period2x)):
    ks, dim = kernel_space([field(w) for w in cls])
    # A generic kernel of the class: does it hold words outside the class?
    kv = rng.standard_normal(len(ks)) @ ks; kv /= np.abs(kv).max()
    inside_res = max(residual(kv, field(w)) for w in cls[:64])
    outside = [w for w in fresh[:300] if w not in cls]
    outside_res = min(residual(kv, field(w)) for w in outside)
    print(f"{name}: dim={dim}; rate spread inside {inside_res:.1e}; smallest spread on 300 other words {outside_res:.3f}")
