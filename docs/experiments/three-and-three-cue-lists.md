# Cue lists for the main test: three flips and three omissions

On 2026-12-13 the owner selected three flips and three omissions as the damage level that carries the recall criterion, and then asked for the cue generator and the cue lists for that test. This page records how the lists for the three development word sets were made and checked. No oscillator has been run on them. [Decision](../decisions/ADR-134.md) · [Room study](../research/room-for-an-advantage.md) · [Benchmark](benchmarks.md)

## The lists

| Word set | Stored words | Cue list | Cue seed |
|---|---|---|---:|
| Original | [words](first-recall/words.txt) | [schedule](three-and-three-cues/original/schedule.tsv) | 129054 |
| Second | [words](queried-bit-recall/replication/words.txt) | [schedule](three-and-three-cues/second/schedule.tsv) | 129055 |
| Third | [words](third-library/words.txt) | [schedule](three-and-three-cues/third/schedule.tsv) | 129056 |

Each list has sixteen cues: four for each stored word, each with three flipped and three omitted positions that do not overlap. The stored words are unchanged and stay where they are. The earlier lists with two flips and two omissions are unchanged too, and they remain the second reported result.

## How they were made

The generator gained two things. It now takes the number of flips and omissions, with the recovered two and two as the default. It can also write a cue list for words that already exist, which the original word set needs because its words were not drawn from a seed. The procedure is otherwise the one fixed for the second word set: sample the damaged positions of each cue without replacement, flip the first of them and omit the rest, shuffle the rows, and number them from 001. [Generator](../../scripts/generate-recall-library.py) · [Procedure](recall-with-queried-bit-hidden.md#frozen-protocol)

```sh
gen=scripts/generate-recall-library.py
out=docs/experiments/three-and-three-cues
python3 "$gen" --cues docs/experiments/first-recall/words.txt 129054 "$out/original/schedule.tsv" 3 3
python3 "$gen" --cues docs/experiments/queried-bit-recall/replication/words.txt 129055 "$out/second/schedule.tsv" 3 3
python3 "$gen" --cues docs/experiments/third-library/words.txt 129056 "$out/third/schedule.tsv" 3 3
```

## Checks

The assistant made these checks on 2026-12-13 against `db71a80`. They are internal, and no outside reviewer has looked at them.

- **CL-01, earlier output unchanged.** With the default counts the generator reproduces the second and third word sets and their two-and-two cue lists byte for byte from their recorded seeds. Both forms of the command were compared.
- **CL-02, pinned procedure.** The generator's own check rebuilds the second word set in memory and compares it with a recorded digest. It also checks the shape of a three-and-three list and that an impossible damage level is refused. It passes under Python 3.9, 3.12 and 3.15, and it now runs with the research checks. [Research checks](../../scripts/check-lean-experiments.sh)
- **CL-03, shape.** Every new list has sixteen rows numbered 001 to 016, four cues for each stored word, and three flips and three omissions in every row. Its targets are exactly the stored words.
- **CL-04, accepted by the scorer.** The project scorer exports sixteen visible cues from each list, each with three omitted symbols. It finds sixteen distinct visible cues in each list and no cue shared between targets. [Scorer](benchmarks.md#score-a-recall-export)
- **CL-05, independence.** The cue seeds are new. The lists were committed before any oscillator was run on them, with only the static references below computed. The fourth and fifth word sets were not opened, and no three-and-three list exists for them.

## Static references on the scheduled cues

These were computed in Lean before any oscillator run on these cues. Each figure is exact words out of 16. [Lean executable](../../scripts/experiments/memory-rule-reference.lean) · [Comparator](../decisions/ADR-133.md)

| Row | Original | Second | Third |
|---|---:|---:|---:|
| Nearest stored word | 14 | 15 | 13 |
| Hopfield network, present rule | 9 | 9 | 9 |
| Hopfield network, decorrelating rule | 10 | 7 | 13 |

Sixteen cues are a small sample. Over every three-and-three corruption of the same words, nearest-word lookup recovers 83.40%, 89.83% and 86.20%. The present rule recovers 58.00%, 64.98% and 56.52%, and the decorrelating rule 74.81%, 75.12% and 75.21%. [Room study](../research/room-for-an-advantage.md#results-on-the-three-development-word-sets)

## Seeds fixed for the reserved word sets

The fourth and fifth word sets are reserved for confirmation runs. On 2026-12-13 the owner chose to fix the seeds of their three-and-three cue lists now and to make the lists later. When a list is needed, it is generated with the command below and with no other seed. Neither word set was opened to write this section, and no file was created for them. [Fourth word set](parallel-storage-branches.md) · [Fifth word set](../verification/memory-solution-review-rules.md#amendments)

| Word set | Cue seed | Future cue list |
|---|---:|---|
| Fourth | 129057 | `docs/experiments/three-and-three-cues/fourth/schedule.tsv` |
| Fifth | 129058 | `docs/experiments/three-and-three-cues/fifth/schedule.tsv` |

```sh
gen=scripts/generate-recall-library.py
out=docs/experiments/three-and-three-cues
python3 "$gen" --cues docs/experiments/fourth-library/words.txt 129057 "$out/fourth/schedule.tsv" 3 3
python3 "$gen" --cues docs/experiments/fifth-library/words.txt 129058 "$out/fifth/schedule.tsv" 3 3
```

## Limits

- These are development lists. The held-out benchmark of 100 libraries has not been generated.
- The fourth and fifth word sets have no three-and-three list yet. Only their seeds are fixed.
- Whether benchmark libraries contain a mirror pair is still undecided, and so are the comparator's budget and schedule and the statistical protocol. [Benchmark](benchmarks.md)

## Reproduce the checks

```sh
python3 scripts/generate-recall-library.py --check
for s in original second third; do
  lean --run scripts/experiments/recall-scoring.lean --cue-ambiguity "docs/experiments/three-and-three-cues/$s/schedule.tsv"
done
reference=scripts/experiments/memory-rule-reference.lean
out=docs/experiments/three-and-three-cues
lean --run "$reference" --roster docs/experiments/first-recall/words.txt "$out/original/schedule.tsv"
lean --run "$reference" --roster docs/experiments/queried-bit-recall/replication/words.txt "$out/second/schedule.tsv"
lean --run "$reference" --roster docs/experiments/third-library/words.txt "$out/third/schedule.tsv"
```
