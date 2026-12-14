# Review of the three parallel storage branches

The three branches set up by the shared protocol have reported. This page puts their results side by side and records the review the owner asked for. Two of the three storage rules let one run recall the words outside the complementary pair, on an unseen word set as well. None shows an advantage over a classical method that starts from the same stored information, and in none does the wave coupling take part. [Shared protocol](parallel-storage-branches.md) · [Storage rules and Lean evaluation](../research/storage-rules-for-recall.md) · [Earlier round](parallel-one-run-review.md)

## Results side by side

Each branch selected one arm by the shared rule and ran the fourth library once with it, beside the present memory at the same gain. All figures are exact words out of 16 scheduled cues from one run, at two flips and two omissions. The shared protocol ranks by the fourth library and then by the sum over the three development libraries.

| Rank | Branch | Selected arm | Fourth library | Paired control on the fourth | Original, second, third | Clean words held on the fourth | Integration steps per cue |
|---:|---|---|---:|---:|---|---:|---:|
| 1 | Pattern competition | Power 5, learned gain 1 | 16/16 | 9/16 | 16, 16, 16 | 4/4 | 3,200 |
| 2 | Decorrelating memory | Whole-field memory, learned gain 4 | 16/16 | 8/16 | 16, 15, 15 | 4/4 | 12,800 |
| 3 | Error-driven learning | Margin 4,096, learned gain 4 | 11/16 | 8/16 | 11, 13, 0 | 3/4 | 12,800 |
| | Present memory, learned gain 4 | Control | 8/16 | | 8, 8, 8 | 2/4 | 12,800 |
| | Present memory, learned gain 1 | Control | 9/16 | | 7, 5, 5 | 3/4 | 3,200 |
| | Hopfield network on the present pair memory, static reference | | 15/16 | | 9, 12, 10 | | |
| | Nearest stored word, static reference | | 16/16 | | 16, 16, 16 | | |

Coverage was 16/16 in every run. Every symbol of every arm agreed between the two step sizes. [Pattern competition](one-run-recall-with-competing-patterns.md#confirmation-on-the-fourth-library) · [Decorrelating memory](one-run-recall-with-a-decorrelating-memory.md#confirmation-on-the-fourth-library) · [Error-driven learning](one-run-recall-with-error-driven-learning.md#confirmation-on-the-fourth-library)

## What the branches found

- **A different storage rule lets one run recall all four words.** This is the first time a run has recovered the two words outside the complementary pair. With the present memory every earlier variant recovered the pair only.
- **The decorrelating memory works when it covers the whole field.** The memory that returns every stored field exactly recovered 15, 15 and 15 words at learned gain 1 and 16, 15 and 15 at gain 4. It kept every clean word. Its two misses settle on another stored word and on the mirror image of an unpaired word. The direct lift of the static rule, which changes the word part alone, recovered 2, 0 and 1 words at gain 1 and lost clean words at gain 4.
- **Competing patterns work by choosing a word.** The oscillator's counts follow the static dense associative memory at the same power almost exactly: 12, 15 and 13 against 13, 15 and 14 at power 2, and the same counts at powers 3 and 5. At powers 3 and 5 the weights already pick the target's pattern at release in every cue. The match does the choosing, much as lookup would.
- **The error-driven memory did not carry over to the oscillator.** A static reading of the selected memory allows 14, 12, 15 and 16 scheduled cues and holds every clean word. One run reached 11, 13, 0 and 11 and lost clean words. On the third library every cue decoded as one word that was never stored. The branch has no explanation. Training order changed no decoded symbol at the selected margin.
- **A correct readout is not a resting state.** On the original library the error-driven arm returned 11 exact cues while three of its four clean words had moved. The memory-solution workstream proved on abstract symbols why a merged pair memory cannot hold two words apart, with the limits its review records. [Findings](../research/memory-solution.md) · [Review](../verification/memory-solution-review.md)
  *Correction, 2026-12-14.* That result does not carry over to the grid under the whole-field projection memory. There the shoulder sites add a constraint, and no phase displacement other than a common turn stays in the stored subspace. [Stored fields on the grid](../research/stored-fields-on-the-grid.md)
- **The oscillator stays below its own static reference with the present memory.** On the fourth library the Hopfield network on the present pair memory recovers 15 cues, and one run with that memory recovers 8 or 9.
- **The wave coupling took no part.** Every arm ran with structural strength zero, as the shared protocol fixes.

## Review

**Process.** Every branch committed its frozen protocol and bounded review before its implementation, its implementation before its development runs, and its selection before any output from the fourth library. In each branch the first file from the fourth library appears in the commit after the selection commit. No branch named more than six new arms, and each reported all of them. Each ran the fourth library with its selected arm and the paired control only. No branch changed the shared protocol, an accepted decision, the toolchain files, the workflows or the fourth word set.

**Independent checks made for this review.**

- The project scorer was built from main and run on every archived arm of every branch on every library, 34 arms in all. Every count equals the one the branch reported, for exact words and for clean words held.
- The two step sizes give identical prediction files for every arm.
- The present-memory controls at learned gain ¼, 1 and 4 are identical byte for byte across the three branches on all three development libraries. The fourth-library control at gain 4 is identical between the two branches that ran it.
- Each branch's simulator was rebuilt from its committed source in a private directory, and its headline run on the fourth library was regenerated. All three are identical to their archives byte for byte and recount as 16, 16 and 11.
- After the three branches were merged, the merged simulator passed its controls. One arm of each branch and one control were regenerated with it and are identical to their archives.

**Points to keep in mind.**

- **Shared build path.** Early builds of all three branches went to one shared scratch path and overwrote each other. Each branch then rebuilt in a private directory, reran everything that had touched the shared path and recorded that nothing changed. The fresh builds made for this review agree.
- **Readings of the shared protocol.** The selection rule does not say whether controls are candidates. All three branches selected among their six new arms. Under the other reading the error-driven branch's control would have tied and won. "Smaller departure" and "equal strength" were left to each branch: the decorrelating branch matched the trace, the pattern branch the sum of the weights with a control at four times the gain, and the error-driven branch the total learning weight. The measures differ, so strengths are matched within a branch and not across branches. All three read "run once" as one run at both step sizes.
- **What is stored changes in the first-ranked branch.** Pattern competition keeps one summary for each word where the accepted design keeps one merged memory. The matched comparator then no longer starts from the same stored information, and nearest-word lookup stops being an outside reference. Whether this stays within the vision statement is for the owner. [Comparator](../decisions/ADR-133.md) · [Vision statement](../vision/vision-statement.md)
- **The decorrelating memory is computed.** Its step needs what the memory already returns for the held word and one shared number, so it is not a purely local rule. Its learned-gain-1 arm recovered 45 of 48 development cues with a quarter of the steps and was not run on the fourth library. Its four whole-field arms are one family of trajectories read at four effective times.
- **Decisions still in force.** Every working arm departs from the equal episode weights or the single merged memory, and runs above the recovered gain of ¼. [Episode weights](../decisions/ADR-124.md) · [Gain law](../decisions/ADR-093.md)
- **Against the static references.** On the fourth library the selected arms of the first two branches reach the 16 that nearest-word lookup reaches, one cue more than the Hopfield network on the present memory. That is no advantage over a classical method. A classical network on each branch's own memory recovers the same cues.
- **The damage level.** Every figure here is at two flips and two omissions. The criterion is now measured at three and three, and no branch has run there. [Damage level](../decisions/ADR-134.md) · [Cue lists](three-and-three-cue-lists.md)
- **The fourth library is used.** A later confirmation needs another unseen word set. The fifth is reserved for the memory-solution workstream. [Reserved word set](../verification/memory-solution-review-rules.md#amendments)
- **One hand per branch.** Each branch's separate calculation was written by the same hand as its simulator. The checks above were made by a second party, the assistant acting as internal reviewer on 2026-12-13. They are internal, and independent Gate 1 remains open. [Review policy](../decisions/ADR-109.md) · [Reviewer identity](../decisions/ADR-132.md)

**Conclusion.** The storage rule was the limit on one-run recall at this test. Two rules now recover all four words on unseen cues. Neither result is an advantage over a classical method with the same information, and neither involves the wave field. The memory-solution workstream reached the same wall by theory, and its candidate was placed as lookup in disguise by its review. Selecting a storage rule is a separate owner decision, and the next measurement belongs on the three-and-three test against the matched comparator. [Mission criterion](../decisions/ADR-100.md) · [Roadmap](../roadmap.md)
