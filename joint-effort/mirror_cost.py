"""Exhaustive count: how much does admitting mirror images cost a nearest-word decoder?

For every target, every 3 omitted positions and every 3 flipped positions among the rest
(and the same at 2 and 2), compare the nearest word among the four stored words with the
nearest word among the stored words together with their mirror images.
"""
from itertools import combinations
from pathlib import Path
from fractions import Fraction
import sys

root = Path("/Users/ramith/code/pwfa/docs/experiments")
libs = {"original": root/"first-recall/words.txt", "second": root/"queried-bit-recall/replication/words.txt", "third": root/"third-library/words.txt"}
FULL = (1 << 16) - 1
pop = lambda x: bin(x).count("1")

for f, h in ((2, 2), (3, 3)):
    for lib, path in libs.items():
        words = [int(w, 2) for w in path.read_text().split()]
        closed = []
        for w in words:
            for x in (w, w ^ FULL):
                if x not in closed: closed.append(x)
        cases = 0
        plain_unique = closed_unique = 0
        plain_split = closed_split = Fraction(0)
        mirror_strictly_nearer = mirror_ties_target = 0
        for t in words:
            for hid in combinations(range(16), h):
                hm = sum(1 << p for p in hid); vis = FULL ^ hm
                rest = [p for p in range(16) if not (hm >> p) & 1]
                for fl in combinations(rest, f):
                    cue = t ^ sum(1 << p for p in fl)
                    cases += 1
                    dp = [pop((cue ^ w) & vis) for w in words]; bp = min(dp); np_ = dp.count(bp)
                    if dp[words.index(t)] == bp:
                        plain_split += Fraction(1, np_)
                        if np_ == 1: plain_unique += 1
                    dc = [pop((cue ^ w) & vis) for w in closed]; bc = min(dc); nc = dc.count(bc)
                    dt = dc[closed.index(t)]
                    if dt == bc:
                        closed_split += Fraction(1, nc)
                        if nc == 1: closed_unique += 1
                    # is an unstored mirror image at least as near as the target?
                    unstored = [d for x, d in zip(closed, dc) if x not in words]
                    if unstored and min(unstored) < dt: mirror_strictly_nearer += 1
                    elif unstored and min(unstored) == dt and dt == bc: mirror_ties_target += 1
        pct = lambda x: f"{100 * float(Fraction(x) / cases):6.2f}%"
        print(f"f=h={f} {lib:8s} cases {cases:7d} | nearest stored: unique {pct(plain_unique)}, ties split {pct(plain_split)}"
              f" | nearest among words+mirrors: unique {pct(closed_unique)}, ties split {pct(closed_split)}"
              f" | unstored mirror strictly nearer than target {pct(mirror_strictly_nearer)}, ties the target at the minimum {pct(mirror_ties_target)}")
