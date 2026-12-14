"""Recall of spatially regular words by a shared kernel learned from few examples,
against a dense memory given the same examples. Exploratory, floating point."""
import itertools, math, sys
import numpy as np
from kernel_hold import *

rng = np.random.default_rng(11)
def word_from(fn): return ''.join('1' if fn(bit % 4, bit // 4) else '0' for bit in range(16))
ROWS = [word_from(lambda x, y, p=p: p[x]) for p in itertools.product([0, 1], repeat=4)]
P2 = [word_from(lambda x, y, p=p: p[(x % 2) + 2 * y]) for p in itertools.product([0, 1], repeat=8)]

def grid(z): return z.reshape(NY, NX)
def kernel_projector(examples, tol=1e-9):
    """Projector onto the span of every translate of the example fields: a Fourier mask."""
    power = sum(np.abs(np.fft.fft2(grid(field(w)))) ** 2 for w in examples)
    return (power > tol * power.max()).astype(float)
def apply_kernel(mask, z): return np.fft.ifft2(mask * np.fft.fft2(grid(z))).reshape(-1)
def dense_projector(examples):
    Z = np.stack([field(w) for w in examples], axis=1)
    Q, _ = np.linalg.qr(Z)
    return Q @ Q.conj().T

def flow(apply, cue, t_end=40.0, dt=0.05):
    theta = np.angle(field(cue))
    f = lambda th: (np.conj(np.exp(1j * th)) * apply(np.exp(1j * th))).imag
    for _ in range(int(round(t_end / dt))):
        k1 = f(theta); k2 = f(theta + dt / 2 * k1); k3 = f(theta + dt / 2 * k2); k4 = f(theta + dt * k3)
        theta = theta + dt / 6 * (k1 + 2 * k2 + 2 * k3 + k4)
    return theta
def decode(theta):
    out = []
    for cx, cy in CENTRES:
        s = math.sin(theta[site(cx, cy)] - theta[0])
        out.append('1' if s > 1e-6 else '0' if s < -1e-6 else '?')
    return ''.join(out)
def sign_updates(apply, cue, sweeps=20):
    """Binary comparator on the same coupling: each bit takes the sign its centre is pushed to."""
    w = list(cue)
    for _ in range(sweeps):
        changed = False
        for bit, (cx, cy) in enumerate(CENTRES):
            h = apply(field(''.join(w)))[site(cx, cy)].imag
            new = '1' if h > 1e-9 else '0' if h < -1e-9 else w[bit]
            if new != w[bit]: w[bit] = new; changed = True
        if not changed: break
    return ''.join(w)
def damage(word, flips, omissions):
    idx = rng.permutation(16)
    w = list(word)
    for t in idx[:flips]: w[t] = '1' if w[t] == '0' else '0'
    for t in idx[flips:flips + omissions]: w[t] = '?'
    return ''.join(w)
def nearest(cls, cue):
    def dist(w): return sum(1 for a, b in zip(w, cue) if b != '?' and a != b)
    d = sorted((dist(w), w) for w in cls)
    return d[0][1] if d[0][0] < d[1][0] else None

def trial(name, cls, examples, cues, flips, omissions):
    mask = kernel_projector(examples)
    Pd = dense_projector(examples)
    shared = lambda z: apply_kernel(mask, z)
    dense = lambda z: Pd @ z
    tally = dict(shared_flow=0, shared_signs=0, dense_flow=0, nearest=0)
    tests = [w for w in cls if w not in examples]
    for _ in range(cues):
        target = tests[rng.integers(len(tests))]
        cue = damage(target, flips, omissions)
        tally['shared_flow'] += decode(flow(shared, cue)) == target
        tally['shared_signs'] += sign_updates(shared, cue) == target
        tally['dense_flow'] += decode(flow(dense, cue)) == target
        tally['nearest'] += nearest(cls, cue) == target
    modes = int(mask.sum())
    print(f"{name}: examples={len(examples)} kernel modes kept={modes}/128 damage={flips}&{omissions} cues={cues} "
          + ' '.join(f"{k}={v}" for k, v in tally.items()))

if __name__ == "__main__":
    cues = int(sys.argv[1]) if len(sys.argv) > 1 else 100
    ex = [ROWS[6]]                      # one example: 0110 in every row
    trial("same in every row, one example", ROWS, ex, cues, 3, 3)
    trial("same in every row, one example", ROWS, ex, cues, 2, 2)
    ex5 = [ROWS[t] for t in (0, 1, 2, 4, 8)]
    trial("same in every row, five examples", ROWS, ex5, cues, 3, 3)
    exp = [P2[0b01101001]]
    trial("period two along rows, one example", P2, exp, cues, 3, 3)
    exp2 = [P2[t] for t in (0b01101001, 0b00110101, 0b11010010)]
    trial("period two along rows, three examples", P2, exp2, cues, 3, 3)
