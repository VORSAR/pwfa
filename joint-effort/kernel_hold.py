"""Which displacement kernels phase-lock given fields on the 16x8 torus?

velocity_i = Im( conj(z_i) * sum_j k(j - i) z_j ),  k complex (weight * exp(-i lag)).
A field is phase-locked when velocity_i is the same at every site.
The condition is linear in (Re k, Im k, common rate), so the kernels that hold a
set of fields form a linear space, found here by singular values.
Exploratory: floating point, not a repository check.
"""
import itertools, math, sys
import numpy as np

NX, NY = 16, 8
N = NX * NY
PSI = (math.pi / 2) * math.exp(-1.0 / 3.0)
B, C = math.sin(PSI), math.cos(PSI)

def site(x, y): return (x % NX) + NX * (y % NY)
def xy(i): return i % NX, i // NX
CENTRES = [(2 + 4 * (bit % 4), 1 + 2 * (bit // 4)) for bit in range(16)]

def field(symbols, shoulders=True):
    """symbols: 16 chars of '0','1','?'; returns complex field."""
    z = np.ones(N, dtype=complex)
    for ch, (cx, cy) in zip(symbols, CENTRES):
        if ch == '?': continue
        s = 1 if ch == '1' else -1
        z[site(cx, cy)] = 1j * s
        if shoulders:
            for dx in (-1, 1):
                z[site(cx + dx, cy)] = C + 1j * B * s
    return z

def disp(i, j):
    xi, yi = xy(i); xj, yj = xy(j)
    return site(xj - xi, yj - yi)

DISP = np.array([[disp(i, j) for j in range(N)] for i in range(N)])

def system(fields):
    """Rows: one per (field, site). Unknowns: Re k (N), Im k (N), one rate per field."""
    F = len(fields)
    A = np.zeros((F * N, 2 * N + F))
    for f, z in enumerate(fields):
        for i in range(N):
            r = f * N + i
            # Im(conj(z_i) k(d) z_j) = Re k * Im(conj(z_i) z_j) + Im k * Re(conj(z_i) z_j)
            w = np.conj(z[i]) * z
            np.add.at(A[r], DISP[i], w.imag)
            np.add.at(A[r], N + DISP[i], w.real)
            A[r, 2 * N + f] = -1.0
    return A

def nullspace(A, tol=1e-9):
    u, s, vt = np.linalg.svd(A, full_matrices=True)
    rank = int((s > tol * s[0]).sum())
    return rank, vt[rank:], s

def report(name, fields):
    A = system(fields)
    rank, ns, s = nullspace(A)
    dim = A.shape[1] - rank
    gap = s[rank - 1] / s[0], (s[rank] / s[0] if rank < len(s) else 0.0)
    print(f"{name}: fields={len(fields)} unknowns={A.shape[1]} equations={A.shape[0]} "
          f"rank={rank} kernels-holding (dim)={dim}  smallest kept sv={gap[0]:.2e} next={gap[1]:.2e}")
    return ns

blank = '?' * 16
def one_mark(bit, ch): return blank[:bit] + ch + blank[bit + 1:]

if __name__ == "__main__":
    print(f"b={B:.6f} c={C:.6f}")
    report("single-site mark, both signs", [field(one_mark(0, ch), shoulders=False) for ch in '01'])
    ns = report("isolated three-site mark, both signs", [field(one_mark(0, ch)) for ch in '01'])
    report("isolated three-site mark, one sign", [field(one_mark(0, '1'))])
    report("uniform word 1111.. and 0000..", [field('1' * 16), field('0' * 16)])
    rng = np.random.default_rng(1)
    words = [''.join(rng.choice(['0', '1'], 16)) for _ in range(40)]
    for count in (1, 2, 3, 4, 8, 16, 40):
        report(f"{count} random words", [field(w) for w in words[:count]])
