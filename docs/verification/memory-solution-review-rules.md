# Review rules for the memory-solution workstream

**Status:** fixed on 2026-12-13 with the owner's approval, before any result of the workstream had been read or reviewed. When this page was committed, the workstream's branch held three commits: its charter, one amendment to it, and the opening of its log, at `ec1c535`. The author of this page had not read that log. The owner directed that whatever the workstream produces be adversarially reviewed for truth and for alignment with the mission. This page says how. [Charter on the workstream's branch](https://github.com/VORSAR/pwfa/blob/research/memory-solution/docs/research/memory-solution-mission.md) · [Vision statement](../vision/vision-statement.md) · [Review policy](../decisions/ADR-109.md)

## Who reviews, and with what

- The reviewer is separate from the workstream and starts with no knowledge of its reasoning. It receives the branch at one pinned commit, this page and the vision statement. Nobody gives it an account of the results beforehand.
- The reviewer's job is to find what is wrong. It changes nothing on the branch. It reports each finding with a stable identifier, a severity and the command that shows it.
- The reviewer does not open the fourth word set or any held-out data. [Storage branches and the fourth word set](../experiments/parallel-storage-branches.md)
- The review is internal and role-separated. It is not independent Gate 1. [Reviewer identity](../decisions/ADR-132.md) · [Review gates](review-gates.md)

## Part one: is it true?

Each claim in the workstream's ledger is tested according to its kind.

| ID | Test | The claim fails when |
|---|---|---|
| T-01 | **Rebuild.** Build the branch at the pinned commit, locally and through CI. | A file does not compile with warnings treated as errors. An unproved gap or an added assumption is present. A cited theorem depends on more than the three standard foundations. A cited CI pass belongs to a different commit. |
| T-02 | **Statement against sentence.** For each theorem, read the Lean statement first and write in plain words what it says. Then compare with the note. | The sentence claims more than the statement. The assumptions cannot all hold at once. A definition makes the result true by construction. |
| T-03 | **Which system.** Record whether each result concerns sixteen abstract symbols, the 128-site grid, or the continuous torus. | A result about one system is presented as a result about another without a proved link. |
| T-04 | **Rerun.** Regenerate every figure from the committed files with the stated command. Recount archived predictions with the project scorer. | A figure differs. The present-design controls no longer match their archives byte for byte. The two step sizes disagree. |
| T-05 | **Leakage.** Check the history and the scripts. | The fourth word set or held-out data was read. Retrieval code can see targets or corruption labels. Settings were tried and not reported. |
| T-06 | **Sources.** Reopen each cited source. | The claim is not in the part recorded as read. A source is cited that was not opened. |
| T-07 | **Simpler explanations.** For any improvement, remove the new ingredient and rerun. Match overall strength and effective time to the control. | The improvement remains without the ingredient. More time, more strength, the readout or these particular words explain it. |
| T-08 | **Negative results.** Examine each statement that an approach cannot work. | The impossibility is shown for a narrower case than stated, or the approach was only not found to work. |

[Scorer](../experiments/benchmarks.md#score-a-recall-export) · [Earlier lessons on time and strength](../experiments/parallel-storage-branches.md#bounded-internal-review)

## Part two: does it serve the mission?

The vision statement asks whether wave dynamics are a useful computational primitive. It rules out a wave-based copy of an existing algorithm, a database with a different retrieval mechanism, and oscillator mathematics that is merely interesting. It requires a measurable advantage over established baselines. These tests place a candidate against that statement.

| ID | Test | What it shows |
|---|---|---|
| M-01 | **What the dynamics contribute.** Read the answer at time zero. Separately, replace the run by a static update of the same stored memory. Compare both with the full run, cue by cue. | Whether the run does anything that a static calculation does not. |
| M-02 | **Known methods.** Compare answers cue by cue with the Hopfield network on the same stored memory, with nearest-word lookup, and with any published method the candidate builds on. Check whether its mathematics reduces to one of them. | Whether the candidate is an established method in oscillator form. |
| M-03 | **The wave field.** Run with the spatial coupling on and off, and with the sites that carry no bit removed. | Whether the spatial medium takes part in recall. |
| M-04 | **Where the memory comes from.** Establish whether the system forms the stored memory from the presented words, or whether it is computed outside the system from all the words at once. | Whether learning arises from the dynamics. |
| M-05 | **Lookup in disguise.** Check every step of retrieval and readout for use of the stored words themselves. | Whether the candidate is a lookup table. |
| M-06 | **Advantage.** On the same cues, set exact words and cost beside the Hopfield network on the same memory and nearest-word lookup. Cost means integration steps per cue and the count of stored numbers. | Whether an advantage is shown, possible but not shown, or ruled out under the present benchmark. |
| M-07 | **Scope.** List what was tested: four words of sixteen bits on three development word sets. | Whether the note claims anything about capacity, other sizes or unseen words that is neither proved nor measured. |

Development figures are not benchmark results. [Mission criterion](../decisions/ADR-100.md) · [Comparator](../decisions/ADR-133.md)

## Verdict

The review reports three things. It decides nothing about adoption.

1. **Each claim:** confirmed, confirmed in a narrower form, not reproduced, or wrong.
2. **The candidate on truth:** stands, stands in part, or does not stand.
3. **Its place against the mission:** the first description below that applies.
   - **Lookup in disguise.** Retrieval or readout consults the stored words.
   - **Known method in oscillator form.** The answers and the mathematics match an established method.
   - **Oscillator memory without the field.** The dynamics do the recall and the spatial medium takes no part.
   - **Wave-field memory.** The dynamics do the recall and the field is needed for it.

The review states beside the placement whether the memory is learned by the system or computed outside it, and what it found on advantage. Under the vision statement the first three placements can serve as research tools. Only the last addresses the central hypothesis.

A report that no solution was found is reviewed in the same way and can stand.

## After the review

- Findings return to the workstream. Each is answered and closed, or the claim it affects is withdrawn. The reviewer looks again after the remedies.
- The owner receives the workstream's report and the review together and decides what follows. Confirmation on unseen words is a separate step that the owner starts.
- These rules change only by dated amendment. An amendment made after results are known says so.

## Limits

The assistant that briefed the workstream also wrote these rules, so they guard against a result being fitted to the review and not against a shared blind spot. They quote no figure and rest on common sense, so there was nothing for a Lean program to evaluate. [Standing rule](../decisions/ADR-131.md)

## Amendments

- **2026-12-13:** The owner directed that the three storage branches resume beside this workstream. They use the fourth word set for their own confirmation, so a fifth was generated and committed for one later confirmation of a candidate from this workstream. Its Python Random seeds are 129052 for words and 129053 for corruption and order. Nothing has been run on it and no reference figure has been computed from it. The workstream, the three storage branches and the reviewer do not open it. This amendment was made before any result of the workstream had been read. [Words](../experiments/fifth-library/words.txt) · [Schedule](../experiments/fifth-library/schedule.tsv) · [Generator](../../scripts/generate-recall-library.py) · [Storage branches](../experiments/parallel-storage-branches.md)
