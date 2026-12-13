#!/usr/bin/env python3
"""Reviewer's tool for the three development word sets only.

Subcommands:
  cues WORDS OUT        write every cue with two omissions and two flips (43,680 rows:
                        ID, visible symbols) and, beside it, OUT.schedule in the
                        project scorer's schedule format (ID, target, labels).
  compare WORDS SCHEDULE PREDICTIONS [PREDICTIONS ...]
                        for each prediction file (ID, 40, symbols) print exact-word
                        counts and cue-by-cue agreement with nearest-word lookup, with
                        the Hopfield network on the present pair memory, and with the
                        stored word or mirror image of largest absolute overlap.
  ising WORDS           brute force over all 65,536 words: the lowest Ising energy
                        under the present pair memory, and where the stored words sit.
  sample SCHEDULE N SEED OUT   draw N cue rows at random (fixed seed) from a cue file.

Nearest-word lookup follows `nearest` in scripts/experiments/first-trained-recall.lean:
fewest disagreements on the visible positions, and a tie is unresolved. The Hopfield
network follows `settle (rowField present)` in scripts/experiments/memory-rule-reference.lean:
signed agreements summed over the four words, no self-coupling, sign updates in index
order until a sweep changes nothing, a zero field leaves the position as it is.
"""
import itertools
import random
import sys

BITS = 16


def read_words(path):
    words = [line.strip() for line in open(path) if line.strip()]
    assert len(words) == 4 and all(len(w) == BITS and set(w) <= {"0", "1"} for w in words)
    return words


def corrupt(word, m1, m2, f1, f2):
    out = []
    for i, c in enumerate(word):
        if i in (m1, m2):
            out.append("?")
        elif i in (f1, f2):
            out.append("1" if c == "0" else "0")
        else:
            out.append(c)
    return "".join(out)


def labels(m1, m2, f1, f2):
    return "".join("M" if i in (m1, m2) else "F" if i in (f1, f2) else "." for i in range(BITS))


def all_cases(words):
    for k, w in enumerate(words):
        for m1, m2 in itertools.combinations(range(BITS), 2):
            for f1, f2 in itertools.combinations(range(BITS), 2):
                if {f1, f2} & {m1, m2}:
                    continue
                yield f"w{k+1}-m{m1}-{m2}-f{f1}-{f2}", w, m1, m2, f1, f2


def nearest(words, cue):
    dist = [sum(1 for c, b in zip(cue, w) if c != "?" and c != b) for w in words]
    best = min(dist)
    hits = [w for w, d in zip(words, dist) if d == best]
    return hits[0] if len(hits) == 1 else "?" * BITS


def mirror(word):
    return "".join("1" if c == "0" else "0" for c in word)


def nearest_or_mirror(words, cue):
    """The stored word, or the mirror image of a stored word, with the largest absolute
    overlap on the visible positions. None when two different answers tie."""
    best, answers = -1, set()
    for w in words:
        o = sum((1 if c == b else -1) for c, b in zip(cue, w) if c != "?")
        if abs(o) > best:
            best, answers = abs(o), set()
        if abs(o) == best:
            answers.add(w if o > 0 else mirror(w) if o < 0 else None)
    return answers.pop() if len(answers) == 1 else None


def spins(s):
    return [1 if c == "1" else -1 if c == "0" else 0 for c in s]


def render(x):
    return "".join("1" if v > 0 else "0" if v < 0 else "?" for v in x)


def hopfield(words):
    pats = [spins(w) for w in words]
    m = [[sum(p[i] * p[j] for p in pats) for j in range(BITS)] for i in range(BITS)]

    def decode(cue):
        x = spins(cue)
        for _ in range(60):
            changed = False
            for j in range(BITS):
                h = sum(m[j][a] * x[a] for a in range(BITS) if a != j)
                s = 1 if h > 0 else -1 if h < 0 else x[j]
                if s != x[j]:
                    x[j] = s
                    changed = True
            if not changed:
                break
        return render(x)

    return decode


def read_predictions(path):
    rows = {}
    for line in open(path):
        if not line.strip():
            continue
        ident, endpoint, symbols = line.rstrip("\n").split("\t")
        assert endpoint == "40" and ident not in rows
        rows[ident] = symbols
    return rows


def read_schedule(path):
    rows = []
    for line in open(path):
        if not line.strip():
            continue
        ident, target, lab = line.rstrip("\n").split("\t")
        cue = "".join("?" if l == "M" else ("1" if c == "0" else "0") if l == "F" else c
                      for c, l in zip(target, lab))
        rows.append((ident, target, cue))
    return rows


def main(argv):
    if argv[1] == "cues":
        words = read_words(argv[2])
        with open(argv[3], "w") as cues, open(argv[3] + ".schedule", "w") as schedule:
            n = 0
            for ident, w, m1, m2, f1, f2 in all_cases(words):
                cues.write(f"{ident}\t{corrupt(w, m1, m2, f1, f2)}\n")
                schedule.write(f"{ident}\t{w}\t{labels(m1, m2, f1, f2)}\n")
                n += 1
        print(f"wrote {n} cues")
    elif argv[1] == "compare":
        words = read_words(argv[2])
        schedule = read_schedule(argv[3])
        wanted = set().union(*(read_predictions(path) for path in argv[4:])) if argv[4:] else None
        if wanted is not None:  # the references are computed only for the cues that were run
            schedule = [row for row in schedule if row[0] in wanted]
        hop = hopfield(words)
        look = {i: nearest(words, cue) for i, _, cue in schedule}
        absl = {i: nearest_or_mirror(words, cue) for i, _, cue in schedule}
        hopf = {i: hop(cue) for i, _, cue in schedule}
        n = len(schedule)
        print(f"cues: {n}")
        print(f"nearest-word lookup exact: {sum(look[i] == t for i, t, _ in schedule)}/{n}; "
              f"unresolved ties: {sum('?' in look[i] for i, _, _ in schedule)}")
        print(f"Hopfield on the present pair memory exact: {sum(hopf[i] == t for i, t, _ in schedule)}/{n}")
        for path in argv[4:]:
            pred = read_predictions(path)
            ids = [row for row in schedule if row[0] in pred]
            m = len(ids)
            exact = sum(pred[i] == t for i, t, _ in ids)
            same_look = sum(pred[i] == look[i] for i, _, _ in ids)
            same_hop = sum(pred[i] == hopf[i] for i, _, _ in ids)
            look_exact = sum(look[i] == t for i, t, _ in ids)
            hop_exact = sum(hopf[i] == t for i, t, _ in ids)
            right_where_look_wrong = sum(pred[i] == t and look[i] != t for i, t, _ in ids)
            wrong_where_look_right = sum(pred[i] != t and look[i] == t for i, t, _ in ids)
            stored = set(words)
            mirrors = {mirror(w) for w in words} - stored
            to_other = sum(pred[i] != t and pred[i] in stored for i, t, _ in ids)
            to_mirror = sum(pred[i] in mirrors for i, _, _ in ids)
            unresolved = sum("?" in pred[i] or pred[i] == "FAILED" for i, _, _ in ids)
            unique = [i for i, _, _ in ids if absl[i] is not None]
            same_abs = sum(pred[i] == absl[i] for i in unique)
            print(f"{path}: rows {m}; exact {exact}; lookup exact on these rows {look_exact}; "
                  f"Hopfield exact on these rows {hop_exact}; same answer as lookup {same_look}; "
                  f"same answer as Hopfield {same_hop}; exact where lookup is not {right_where_look_wrong}; "
                  f"not exact where lookup is {wrong_where_look_right}; another stored word {to_other}; "
                  f"mirror image of a stored word that is not stored {to_mirror}; unresolved {unresolved}; "
                  f"same answer as the largest absolute overlap where that is unique {same_abs}/{len(unique)}")
    elif argv[1] == "ising":
        words = read_words(argv[2])
        pats = [sum((1 if c == "1" else 0) << i for i, c in enumerate(w)) for w in words]
        full = (1 << BITS) - 1

        def score(x):  # sum of squared overlaps; a larger score is a lower Ising energy
            return sum((BITS - 2 * bin((x ^ p) & full).count("1")) ** 2 for p in pats)

        best = max(score(x) for x in range(1 << BITS))
        top = [x for x in range(1 << BITS) if score(x) == best]
        print("stored scores:", [score(p) for p in pats])
        print("largest score over all 65,536 words:", best, "reached by", len(top), "words;",
              "all of them stored:", all(x in pats for x in top))
        for k, p in enumerate(pats):
            lower = [b for b in range(BITS) if score(p ^ (1 << b)) > score(p)]
            level = [b for b in range(BITS) if score(p ^ (1 << b)) == score(p)]
            print(f"word-{k+1}: single flips that lower the energy {len(lower)}, that leave it level {len(level)}")
    elif argv[1] == "sample":
        rows = [line for line in open(argv[2]) if line.strip()]
        random.Random(int(argv[4])).shuffle(rows)
        with open(argv[5], "w") as out:
            out.writelines(sorted(rows[: int(argv[3])]))
        print(f"wrote {min(int(argv[3]), len(rows))} rows")
    else:
        raise SystemExit(__doc__)


if __name__ == "__main__":
    main(sys.argv)
