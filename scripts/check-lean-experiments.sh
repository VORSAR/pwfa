#!/usr/bin/env bash
# Run the standalone research checks described in
# [the research workflow](../CONTRIBUTING.md#lean-experiments-for-research-decisions).
set -eu
cd "$(dirname "$0")/.."
for experiment in scripts/experiments/*.lean; do
  echo "Checking $experiment"
  lake lean "$experiment" -- -DwarningAsError=true
done

# Exercise the same exact-arithmetic training and retrieval control a reviewer runs.
lake env lean --run scripts/experiments/four-word-memory.lean
# Exercise the grid encoder, structural sign, dense pair torque, and training
# statistic used by the first trained t=40 measurement on every Lean CI run.
lake env lean --run scripts/experiments/first-trained-recall.lean --check
# Check the coding-theory reference on the frozen word library.
lake env lean --run scripts/experiments/error-erasure-distance.lean docs/experiments/first-recall/words.txt
# Check the static pair-memory references and reproduce their exhaustive rates
# on the frozen word library.
lake env lean --run scripts/experiments/pair-memory-reference.lean --check
lake env lean --run scripts/experiments/pair-memory-reference.lean --enumerate docs/experiments/first-recall/words.txt
lake env lean --run scripts/experiments/pair-memory-reference.lean --roster docs/experiments/first-recall/words.txt docs/experiments/first-recall/schedule.tsv
# Check the storage-rule references and their scores on the frozen roster.
lake env lean --run scripts/experiments/memory-rule-reference.lean --check
lake env lean --run scripts/experiments/memory-rule-reference.lean --roster docs/experiments/first-recall/words.txt docs/experiments/first-recall/schedule.tsv
# Check the controls of the mirrored-network literature reference before any
# of its roster runs is trusted.
lake env lean --run scripts/experiments/mirrored-network-reference.lean --check
# Check the room-for-an-advantage calculation against the recorded references
# and its ceiling against a full count of distinct cues.
lake env lean --run scripts/experiments/recall-headroom.lean --check
# Check that the cue generator still reproduces the second word set and writes
# well-formed lists with three flips and three omissions.
python3 scripts/generate-recall-library.py --check
# Check the dense associative reference and the tallies of the competing-patterns
# experiment.
lake env lean --run scripts/experiments/competing-pattern-reference.lean --check
# Check the controls of the deepest-word diagnostic of the error-driven experiment.
lake env lean --run scripts/experiments/deepest-word-under-error-driven-memory.lean --check
# Check the controls of the match-weighted retrieval executable: the weights sum
# to one, sharpness zero is the present learned field, and the static counterpart
# and the well calculation behave on fixtures. Roster runs stay out of CI.
lake env lean --run scripts/experiments/match-weighted-recall.lean --check
# Check the controls of the shared-kernel counts: the encoder, the elimination, and
# that no kernel holds a single bit in both of its states. The full report stays out of CI.
lake env lean --run scripts/experiments/shared-kernel-grid.lean --check
