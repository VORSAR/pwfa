#!/usr/bin/env python3
"""Generate one four-word recall library and its corrupted-cue schedule.

The [replication rule](../docs/experiments/recall-with-queried-bit-hidden.md#frozen-protocol)
fixes the procedure: a 16-bit word, its complement and two more distinct words,
then four cues per word with two flips and two masks, shuffled before IDs are assigned.

    python3 scripts/generate-recall-library.py WORD_SEED CUE_SEED OUTPUT_DIRECTORY
"""
from pathlib import Path
from random import Random
import sys

BITS = 16


def draw_word(rng: Random) -> str:
    return format(rng.getrandbits(BITS), f"0{BITS}b")


def complement(word: str) -> str:
    return "".join("1" if c == "0" else "0" for c in word)


def main() -> None:
    word_seed, cue_seed, directory = int(sys.argv[1]), int(sys.argv[2]), Path(sys.argv[3])
    words_rng = Random(word_seed)
    first = draw_word(words_rng)
    words = [first, complement(first)]
    while len(words) < 4:
        candidate = draw_word(words_rng)
        if candidate not in words:  # redraw duplicates only
            words.append(candidate)

    cue_rng = Random(cue_seed)
    rows = []
    for word in words:
        for _ in range(4):
            positions = cue_rng.sample(range(BITS), 4)
            labels = ["."] * BITS
            for p in positions[:2]:
                labels[p] = "F"
            for p in positions[2:]:
                labels[p] = "M"
            rows.append((word, "".join(labels)))
    cue_rng.shuffle(rows)

    directory.mkdir(parents=True, exist_ok=True)
    (directory / "words.txt").write_text("\n".join(words) + "\n")
    schedule = "".join(f"{i + 1:03d}\t{word}\t{labels}\n" for i, (word, labels) in enumerate(rows))
    (directory / "schedule.tsv").write_text(schedule)


if __name__ == "__main__":
    main()
