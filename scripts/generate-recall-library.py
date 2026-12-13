#!/usr/bin/env python3
"""Generate one four-word recall library and its corrupted-cue schedule, or a
further cue schedule for words that already exist.

The [replication rule](../docs/experiments/recall-with-queried-bit-hidden.md#frozen-protocol)
fixes the procedure: a 16-bit word, its complement and two more distinct words,
then four cues per word with flips and masks at positions sampled without
replacement, shuffled before IDs are assigned. The counts default to the
recovered two flips and two masks. The [damage decision](../docs/decisions/ADR-134.md)
measures the criterion at three and three, and the
[cue lists for that test](../docs/experiments/three-and-three-cue-lists.md) were
made with the second form below.

    python3 scripts/generate-recall-library.py WORD_SEED CUE_SEED OUTPUT_DIRECTORY [FLIPS MASKS]
    python3 scripts/generate-recall-library.py --cues WORDS_FILE CUE_SEED OUTPUT_FILE [FLIPS MASKS]
    python3 scripts/generate-recall-library.py --check
"""
from hashlib import sha256
from pathlib import Path
from random import Random
import sys

BITS = 16
CUES_PER_WORD = 4


def draw_word(rng: Random) -> str:
    return format(rng.getrandbits(BITS), f"0{BITS}b")


def complement(word: str) -> str:
    return "".join("1" if c == "0" else "0" for c in word)


def draw_words(word_seed: int) -> list[str]:
    words_rng = Random(word_seed)
    first = draw_word(words_rng)
    words = [first, complement(first)]
    while len(words) < 4:
        candidate = draw_word(words_rng)
        if candidate not in words:  # redraw duplicates only
            words.append(candidate)
    return words


def draw_schedule(words: list[str], cue_seed: int, flips: int = 2, masks: int = 2) -> str:
    """Four cues per word. The first sampled positions are flipped, the rest masked."""
    if flips < 0 or masks < 0 or flips + masks > BITS:
        raise ValueError("flips and masks must fit within the word without overlap")
    cue_rng = Random(cue_seed)
    rows = []
    for word in words:
        for _ in range(CUES_PER_WORD):
            positions = cue_rng.sample(range(BITS), flips + masks)
            labels = ["."] * BITS
            for p in positions[:flips]:
                labels[p] = "F"
            for p in positions[flips:]:
                labels[p] = "M"
            rows.append((word, "".join(labels)))
    cue_rng.shuffle(rows)
    return "".join(f"{i + 1:03d}\t{word}\t{labels}\n" for i, (word, labels) in enumerate(rows))


def read_words(path: Path) -> list[str]:
    words = [line.strip() for line in path.read_text().splitlines() if line.strip()]
    if not words or len(set(words)) != len(words):
        raise ValueError("expected distinct words, one per line")
    if any(len(w) != BITS or set(w) - {"0", "1"} for w in words):
        raise ValueError(f"expected {BITS}-bit words over 0 and 1")
    return words


def damage(args: list[str]) -> tuple[int, int]:
    if not args:
        return 2, 2
    if len(args) != 2:
        raise ValueError("give both FLIPS and MASKS, or neither")
    return int(args[0]), int(args[1])


def check() -> None:
    """Pin the procedure without reading any library from disk."""
    # The second development library, seeds 129044 and 129045, as first generated.
    words = draw_words(129044)
    recovered = draw_schedule(words, 129045)
    digest = sha256(("\n".join(words) + "\n" + recovered).encode()).hexdigest()
    assert digest == SECOND_LIBRARY_DIGEST, "default counts no longer reproduce the second library"
    assert draw_schedule(words, 129045, 2, 2) == recovered, "explicit two and two differs from the default"
    rows = [line.split("\t") for line in draw_schedule(words, 129055, 3, 3).splitlines()]
    assert [r[0] for r in rows] == [f"{i:03d}" for i in range(1, 17)], "cue IDs run from 001 to 016"
    assert all(r[2].count("F") == 3 and r[2].count("M") == 3 and len(r[2]) == BITS for r in rows)
    assert sorted(r[1] for r in rows) == sorted(words * CUES_PER_WORD), "four cues for each word"
    for flips, masks in ((-1, 2), (9, 8)):
        try:
            draw_schedule(words, 1, flips, masks)
        except ValueError:
            continue
        raise AssertionError("an impossible damage level was accepted")
    print("Cue generator checks passed")


SECOND_LIBRARY_DIGEST = "3330ca217edfe5305064b99118aa8ef072218f8ee53dc8229a45bc6f75aa08e1"


def main() -> None:
    args = sys.argv[1:]
    if args == ["--check"]:
        check()
    elif args[:1] == ["--cues"] and len(args) in (4, 6):
        flips, masks = damage(args[4:])
        output = Path(args[3])
        output.parent.mkdir(parents=True, exist_ok=True)
        output.write_text(draw_schedule(read_words(Path(args[1])), int(args[2]), flips, masks))
    elif len(args) in (3, 5) and not args[0].startswith("-"):
        flips, masks = damage(args[3:])
        words = draw_words(int(args[0]))
        directory = Path(args[2])
        directory.mkdir(parents=True, exist_ok=True)
        (directory / "words.txt").write_text("\n".join(words) + "\n")
        (directory / "schedule.tsv").write_text(draw_schedule(words, int(args[1]), flips, masks))
    else:
        sys.exit(__doc__)


if __name__ == "__main__":
    main()
