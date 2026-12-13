#!/usr/bin/env python3
"""Tally one-run predictions of the error-driven experiment against a schedule.

The [experiment page](../docs/experiments/one-run-recall-with-error-driven-learning.md)
reports these counts beside those of the Lean scorer. This script is the separate tally:
it adds the initially correct bits retained, the clean probes and the comparison of the
two step sizes. It reads targets and corruption labels, so it belongs to the evaluation
side and is never given to retrieval.

    python3 scripts/tally-error-driven-recall.py LIBRARY_DIRECTORY ARCHIVE_DIRECTORY
"""
from pathlib import Path
import sys

ARMS = [
    ("present-gain-quarter", 20),
    ("present-gain-1", 80),
    ("present-gain-4", 320),
    ("margin-8-gain-1", 80),
    ("margin-8-gain-4", 320),
    ("margin-4096-gain-1", 80),
    ("margin-4096-gain-4", 320),
    ("margin-4096-reversed-gain-1", 80),
    ("margin-4096-reversed-gain-4", 320),
]
MEMORIES = ["present", "margin-8", "margin-8-reversed", "margin-4096", "margin-4096-reversed"]


def rows(path: Path) -> dict[str, str]:
    table = {}
    for line in path.read_text().splitlines():
        if line:
            cue, _, word = line.split("\t")
            table[cue] = word
    return table


def score(schedule: list[tuple[str, str, str]], predictions: dict[str, str]) -> dict:
    exact, complete, kept, flips, omitted, exact_ids = 0, 0, 0, 0, 0, []
    for cue, target, labels in schedule:
        word = predictions.get(cue, "")
        if len(word) != 16:
            continue
        if "?" not in word:
            complete += 1
        if word == target:
            exact += 1
            exact_ids.append(cue)
        for got, want, label in zip(word, target, labels):
            if got == want:
                if label == ".":
                    kept += 1
                elif label == "F":
                    flips += 1
                else:
                    omitted += 1
    return {"exact": exact, "complete": complete, "kept": kept, "flips": flips,
            "omitted": omitted, "ids": exact_ids}


def clean(words: list[str], predictions: dict[str, str]) -> tuple[int, list[str]]:
    lost = []
    for index, word in enumerate(words):
        got = predictions.get(f"word-{index + 1}", "")
        if got != word:
            changed = sum(a != b for a, b in zip(got, word)) if len(got) == 16 else 16
            same = [f"word {k + 1}" for k, other in enumerate(words) if other == got]
            name = f" (that is {same[0]})" if same else ""
            lost.append(f"word-{index + 1} decoded as {got}{name}, {changed} bits changed")
    return len(words) - len(lost), lost


def differing(a: dict[str, str], b: dict[str, str]) -> list[str]:
    out = []
    for cue in sorted(set(a) | set(b)):
        x, y = a.get(cue, ""), b.get(cue, "")
        if x != y:
            places = [str(i + 1) for i, (p, q) in enumerate(zip(x, y)) if p != q]
            out.append(f"{cue} at positions {','.join(places) or 'all'}")
    return out


def main() -> None:
    library, archive = Path(sys.argv[1]), Path(sys.argv[2])
    words = [w for w in (library / "words.txt").read_text().splitlines() if w]
    schedule = [tuple(line.split("\t")) for line in
                (library / "schedule.tsv").read_text().splitlines() if line]
    print("arm\tsteps\texact\tcoverage\tkept/192\tflips/32\tomitted/32\tclean/4\tweakest\texact cue IDs")
    for arm, primary in ARMS:
        base = archive / arm
        if not base.is_dir():
            continue
        first = base / f"steps-{primary}"
        second = base / f"steps-{2 * primary}"
        cues, probes = rows(first / "direct.tsv"), rows(first / "direct-clean.tsv")
        s = score(schedule, cues)
        held, lost = clean(words, probes)
        weakest = (first / "weakest-score.txt").read_text().strip()
        print(f"{arm}\t{primary}\t{s['exact']}/16\t{s['complete']}/16\t{s['kept']}\t{s['flips']}"
              f"\t{s['omitted']}\t{held}\t{weakest}\t{' '.join(s['ids']) or '-'}")
        for line in lost:
            print(f"  clean probe: {line}")
        if second.is_dir():
            changes = differing(cues, rows(second / "direct.tsv")) + \
                differing(probes, rows(second / "direct-clean.tsv"))
            refined = (second / "weakest-score.txt").read_text().strip()
            print(f"  refined step: {'every symbol repeats' if not changes else 'DIFFERS: ' + '; '.join(changes)}"
                  f"; weakest {refined}")
        else:
            print("  refined step: not present")
    print("\nstatic reading\texact\tcoverage\tkept/192\tflips/32\tomitted/32\tclean/4")
    for memory in MEMORIES:
        base = archive / "memory" / memory
        if not base.is_dir():
            continue
        s = score(schedule, rows(base / "static.tsv"))
        held, lost = clean(words, rows(base / "static-clean.tsv"))
        print(f"{memory}\t{s['exact']}/16\t{s['complete']}/16\t{s['kept']}\t{s['flips']}\t{s['omitted']}\t{held}")
    print("\neffect of training order at margin 4096")
    for gain, primary in (("gain-1", 80), ("gain-4", 320)):
        a = archive / f"margin-4096-{gain}" / f"steps-{primary}"
        b = archive / f"margin-4096-reversed-{gain}" / f"steps-{primary}"
        if a.is_dir() and b.is_dir():
            x, y = rows(a / "direct.tsv"), rows(b / "direct.tsv")
            symbols = sum(p != q for cue in x for p, q in zip(x[cue], y.get(cue, "?" * 16)))
            p, q = rows(a / "direct-clean.tsv"), rows(b / "direct-clean.tsv")
            probes = sum(u != v for cue in p for u, v in zip(p[cue], q.get(cue, "?" * 16)))
            print(f"{gain}: {score(schedule, x)['exact']}/16 in file order, {score(schedule, y)['exact']}/16 reversed; "
                  f"{symbols} of 256 cue symbols and {probes} of 64 clean symbols differ")


if __name__ == "__main__":
    main()
