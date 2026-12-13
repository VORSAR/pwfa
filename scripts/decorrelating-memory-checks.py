#!/usr/bin/env python3
"""Separate checks for the decorrelating-memory experiment.

The [frozen protocol](../docs/experiments/one-run-recall-with-a-decorrelating-memory.md)
asks for a calculation written apart from the Lean simulator, and for tallies the
Lean scorer does not give. Three commands:

    factored ARM WORDS VISIBLE_CUES PREDICTIONS [SCORES]
        Repeat one arm at its primary step with complex phases and the patterns in
        factored form. The 128 by 128 matrix is never formed. Reads the training
        words and the visible cues only.

    agree FIRST SECOND
        Compare two prediction files symbol by symbol.

    tally SCHEDULE WORDS PREDICTIONS CLEAN_PREDICTIONS [SCORES]
        Evaluator side. Counts the retained, corrected and recovered bits, the clean
        probes, and where each missed cue went.
"""
from cmath import exp
from math import exp as real_exp, pi, sin
from pathlib import Path
import sys

NX, NY, BITS = 16, 8, 16
SITES = NX * NY
DEAD_BAND = 0.000001

# name -> (memory, learned gain). The primary step has 80 times the gain per time unit.
ARMS = {
    "present-gain-quarter": ("present", 0.25),
    "present-gain-1": ("present", 1.0),
    "present-gain-4": ("present", 4.0),
    "words-gain-1": ("words", 1.0),
    "words-gain-4": ("words", 4.0),
    "field-gain-1": ("field", 1.0),
    "field-gain-4": ("field", 4.0),
    "field-light-gain-1": ("field-light", 1.0),
    "field-light-gain-4": ("field-light", 4.0),
}


def center(bit: int) -> int:
    return (2 + 4 * (bit % 4)) + NX * (1 + 2 * (bit // 4))


def bump(s: float) -> float:
    return real_exp(-s / (1 - s)) if s < 1 else 0.0


def torus_gap(n: int, a: int, b: int) -> float:
    d = abs(a - b)
    return min(d, n - d) / n


def prepared_angles(symbols: str) -> list[float]:
    """Signed quarter turns under a peak-one bump of radius 1/8. A '?' adds nothing."""
    angles = [0.0] * SITES
    for bit, symbol in enumerate(symbols):
        if symbol == "?":
            continue
        sign = 1.0 if symbol == "1" else -1.0
        cx, cy = center(bit) % NX, center(bit) // NX
        for site in range(SITES):
            dx = torus_gap(NX, site % NX, cx)
            dy = torus_gap(NY, site // NX, cy)
            angles[site] += sign * (pi / 2) * bump(64 * (dx * dx + dy * dy))
    return angles


def inner(u: list[float], v: list[float]) -> float:
    return sum(x * y for x, y in zip(u, v))


def orthonormal(fields: list[list[float]]) -> list[list[float]]:
    """Gram-Schmidt with a second pass. A field already in the span is dropped."""
    basis: list[list[float]] = []
    for field in fields:
        rest = list(field)
        for _ in range(2):
            for q in basis:
                overlap = inner(q, rest)
                rest = [x - overlap * y for x, y in zip(rest, q)]
        size = inner(rest, rest)
        whole = inner(field, field)
        if size > 1e-6 * whole:
            norm = size ** 0.5
            basis.append([x / norm for x in rest])
        elif size > 1e-20 * whole:
            raise SystemExit("the stored patterns are nearly dependent")
    return basis


class Factors:
    """The patterns of one library and the learned field of each memory."""

    def __init__(self, words: list[str]) -> None:
        phases = [[exp(1j * t) for t in prepared_angles(w)] for w in words]
        self.cosines = [[z.real for z in field] for field in phases]
        self.sines = [[z.imag for z in field] for field in phases]
        self.weight = 1 / len(words)
        self.word_basis = orthonormal(self.sines)
        both = [f for pair in zip(self.cosines, self.sines) for f in pair]
        self.whole_basis = orthonormal(both)
        sine_trace = self.weight * sum(inner(b, b) for b in self.sines)
        cosine_trace = self.weight * sum(inner(a, a) for a in self.cosines)
        self.word_strength = sine_trace / len(self.word_basis)
        self.field_strength = (sine_trace + cosine_trace) / len(self.whole_basis)

    @staticmethod
    def spread(fields: list[list[float]], z: list[complex], scale: float) -> list[complex]:
        total = [0j] * SITES
        for f in fields:
            amount = scale * sum(x * y for x, y in zip(f, z))
            for i in range(SITES):
                total[i] += f[i] * amount
        return total

    def learned_field(self, memory: str, z: list[complex]) -> list[complex]:
        if memory == "field":
            return self.spread(self.whole_basis, z, self.field_strength)
        if memory == "field-light":
            return self.spread(self.whole_basis, z, self.word_strength)
        common = self.spread(self.cosines, z, self.weight)
        if memory == "words":
            words = self.spread(self.word_basis, z, self.word_strength)
        elif memory == "present":
            words = self.spread(self.sines, z, self.weight)
        else:
            raise SystemExit(f"unknown memory {memory}")
        return [c + w for c, w in zip(common, words)]


def velocity(factors: Factors, memory: str, gain: float, angles: list[float]) -> list[float]:
    z = [exp(1j * t) for t in angles]
    learned = factors.learned_field(memory, z)
    return [gain / SITES * (zi.conjugate() * li).imag for zi, li in zip(z, learned)]


def anchored_scores(factors: Factors, memory: str, gain: float, symbols: str) -> list[float]:
    """One trajectory to t=40 with the explicit midpoint step, read against the origin."""
    steps_per_unit = round(80 * gain)
    dt = 1 / steps_per_unit
    angles = prepared_angles(symbols)
    for _ in range(40 * steps_per_unit):
        first = velocity(factors, memory, gain, angles)
        middle = [t + dt / 2 * v for t, v in zip(angles, first)]
        second = velocity(factors, memory, gain, middle)
        angles = [t + dt * v for t, v in zip(angles, second)]
    return [sin(angles[center(bit)] - angles[0]) for bit in range(BITS)]


def decode(scores: list[float]) -> str:
    return "".join("1" if s > DEAD_BAND else "0" if s < -DEAD_BAND else "?" for s in scores)


def read_rows(path: str) -> list[list[str]]:
    return [line.split("\t") for line in Path(path).read_text().splitlines() if line]


def factored(arm: str, words_file: str, cues_file: str, output: str, scores_file: str | None) -> None:
    memory, gain = ARMS[arm]
    words = Path(words_file).read_text().split()
    factors = Factors(words)
    probes = [[f"word-{k + 1}", w] for k, w in enumerate(words)]
    rows, score_rows = [], []
    for cue_id, symbols in read_rows(cues_file) + probes:
        scores = anchored_scores(factors, memory, gain, symbols)
        rows.append(f"{cue_id}\t40\t{decode(scores)}")
        score_rows.append(cue_id + "\t" + "\t".join(f"{s:.9f}" for s in scores))
    Path(output).write_text("\n".join(rows) + "\n")
    if scores_file:
        Path(scores_file).write_text("\n".join(score_rows) + "\n")


def agree(first: str, second: str) -> int:
    a = {row[0]: row[2] for row in read_rows(first)}
    b = {row[0]: row[2] for row in read_rows(second)}
    differences = 0
    for cue_id in sorted(set(a) | set(b)):
        x, y = a.get(cue_id), b.get(cue_id)
        if x is None or y is None or len(x) != len(y):
            print(f"{cue_id}: present in one file only, or of different length")
            differences += 1
            continue
        for position, (p, q) in enumerate(zip(x, y)):
            if p != q:
                print(f"{cue_id}: position {position + 1} is {p} against {q}")
                differences += 1
    shared = sum(len(a[k]) for k in a if k in b)
    print(f"Symbols compared: {shared}; differences: {differences}")
    return 1 if differences else 0


def mirror(word: str) -> str:
    return "".join("1" if c == "0" else "0" for c in word)


def tally(schedule_file: str, words_file: str, predictions_file: str, clean_file: str,
          scores_file: str | None) -> None:
    words = Path(words_file).read_text().split()
    schedule = {row[0]: (row[1], row[2]) for row in read_rows(schedule_file)}
    predicted = {row[0]: row[2] for row in read_rows(predictions_file)}
    clean = {row[0]: row[2] for row in read_rows(clean_file)}
    kinds = {".": "correctly presented", "F": "flipped", "M": "omitted"}
    right = {k: 0 for k in kinds}
    total = {k: 0 for k in kinds}
    exact = answered = 0
    exact_ids, misses = [], []
    for cue_id in sorted(schedule):
        target, labels = schedule[cue_id]
        answer = predicted.get(cue_id, "FAILED")
        complete = len(answer) == BITS and "?" not in answer
        answered += complete
        for position, label in enumerate(labels):
            total[label] += 1
            right[label] += len(answer) == BITS and answer[position] == target[position]
        if answer == target:
            exact += 1
            exact_ids.append(cue_id)
            continue
        if len(answer) != BITS:
            misses.append(f"{cue_id}: {answer}")
            continue
        distance = sum(p != q for p, q in zip(answer, target))
        landed = "no stored word or mirror image"
        for k, w in enumerate(words):
            if answer == w:
                landed = f"word {k + 1}"
            elif answer == mirror(w) and mirror(w) not in words:
                landed = f"mirror image of word {k + 1}"
        misses.append(f"{cue_id}: target word {words.index(target) + 1}, {distance} bits from it, "
                      f"decoded as {landed}")
    held = [k + 1 for k, w in enumerate(words) if clean.get(f"word-{k + 1}") == w]
    print(f"Exact words: {exact}/{len(schedule)}")
    print(f"Coverage: {answered}/{len(schedule)}")
    print(f"Initially correct bits retained: {right['.']}/{total['.']}")
    print(f"Flips corrected: {right['F']}/{total['F']}")
    print(f"Omitted bits recovered: {right['M']}/{total['M']}")
    print(f"Exact clean probes: {len(held)}/{len(words)}")
    print(f"All clean words held: {'yes' if len(held) == len(words) else 'no'}")
    for k, w in enumerate(words):
        answer = clean.get(f"word-{k + 1}", "FAILED")
        if answer != w:
            changed = sum(p != q for p, q in zip(answer, w)) if len(answer) == BITS else BITS
            print(f"Clean probe word-{k + 1} decoded as {answer}, {changed} bits changed")
    print("Exact cue IDs: " + (", ".join(exact_ids) or "none"))
    for line in misses:
        print("Missed " + line)
    if scores_file:
        sums = {k: 0.0 for k in kinds}
        for row in read_rows(scores_file):
            if row[0] not in schedule:
                continue
            target, labels = schedule[row[0]]
            for position, label in enumerate(labels):
                sign = 1.0 if target[position] == "1" else -1.0
                sums[label] += sign * float(row[1 + position])
        for label, name in kinds.items():
            print(f"Mean anchored score toward the target, {name}: {sums[label] / total[label]:+.4f}")


def main() -> int:
    args = sys.argv[1:]
    if len(args) in (5, 6) and args[0] == "factored" and args[1] in ARMS:
        factored(args[1], args[2], args[3], args[4], args[5] if len(args) == 6 else None)
        return 0
    if len(args) == 3 and args[0] == "agree":
        return agree(args[1], args[2])
    if len(args) in (5, 6) and args[0] == "tally":
        tally(args[1], args[2], args[3], args[4], args[5] if len(args) == 6 else None)
        return 0
    print(__doc__, file=sys.stderr)
    return 2


if __name__ == "__main__":
    sys.exit(main())
