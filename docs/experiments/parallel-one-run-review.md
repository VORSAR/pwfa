# Review of the four parallel one-run branches

The four branches set up by the shared protocol have reported. This page puts their results side by side and records the review the owner asked for. One run can now correct wrong bits, given more effective time. Every variant of the present design then recovers the complementary pair and loses the other two words. [Shared protocol](parallel-one-run-branches.md) · [Owner directive and options](../research/one-run-correction-in-the-literature.md)

## Results side by side

Each branch selected one arm by the shared rule and ran the third library once with it. All figures are exact words out of 16 scheduled cues from one run.

| Branch | Selected arm | Third library | Original | Second | Clean words held on the third library | Integration steps per cue |
|---|---|---:|---:|---:|---:|---:|
| Longer effective time | Learned gain 2 | 8/16 | 8/16 | 8/16 | 3/4 | 6,400 |
| Second-harmonic term | Learned gain 4, no added term | 8/16 | 8/16 | 8/16 | 2/4 | 12,800 |
| Spatial coupling | Zero lag, strength ¼, learned gain 4 | 8/16 | 8/16 | 8/16 | 2/4 | 12,800 |
| Mirrored-network reference, a different model | Offset 0.05, omitted bits as ones | 10/16 | 8/16 | 14/16 | 3/4 | 2,696 on average |
| Present design, learned gain ¼ | Control | not run | 0/16 | 0/16 | not run | 800 |
| Hopfield network, static reference | | 10/16 | 9/16 | 12/16 | | |
| Nearest stored word, static reference | | 16/16 | 16/16 | 16/16 | | |

[Longer effective time](one-run-recall-with-longer-effective-time.md#results-at-t40) · [Second-harmonic term](one-run-recall-with-a-second-harmonic-term.md) · [Spatial coupling](one-run-recall-with-spatial-coupling.md) · [Mirrored-network reference](mirrored-network-reference.md)

## What the branches found

- **More effective time lets one run correct mistakes.** Recall rose from 0/16 to 8/16 on every library. At learned gain 1 one run corrected 22 and 17 of 32 flips on the two development libraries and lost no correct bit and no clean word. Lean shows that a larger gain and a later readout are the same thing when structural coupling is off.
- **Every success is the complementary pair.** From learned gain 2 the eight exact cues on each library are the eight cues of the two complementary words. The other two words drift onto the pair, and from gain 4 every cue of those words decodes as the first word.
- **The second-harmonic term changed no answer.** With the term at either strength and either gain, every decoded symbol of every corrupted cue equals the run without it. The term delayed the loss of the two other words and did not prevent it.
- **Spatial coupling did not help.** At full strength it erased the pattern with or without its lag. At quarter strength and zero lag its answers at learned gain 4 are identical to the run with no spatial coupling. Lean shows that at the recovered lag a site in phase with its surroundings turns at least nine times faster than a bit does.
- **The mirrored design behaves like the Hopfield network.** It recovered 8, 14 and 10 words against 9, 12 and 10. The paper's guarantee does not apply to these libraries, because a library with a complementary pair fails its condition.
- **The theory of memory in a spatial medium does not transfer directly.** It concerns an activity that grows from small size near a threshold, assumes nearly unrelated patterns, and multiplies the spatial kernel into the memory, which is the option not selected in ADR-128. [Reading note](../research/spatial-memory-theory.md)

## Review

**Process.** Every branch committed its frozen protocol and bounded review before its implementation, and its implementation before its results. No branch named more than six new arms, and each reported all of them. Each ran the third library once, with its selected arm.

**Independent checks made for this review.** The project scorer was run on every archived arm of every branch, and its counts equal those the branches reported. Three branches implemented the learned gain separately. Their runs at learned gain 4 are identical byte for byte on both development libraries, and so is the spatial arm at quarter strength. After the four branches were merged, the reruns named in the merge check were identical to their archives, and one further arm was rerun for this review with the same outcome.

**Points to keep in mind.**

- The selection rule chose learned gain 2 in the first branch because it scored more words. Learned gain 1 damaged nothing and has no figure on the third library.
- The second-harmonic branch tied across all its arms, and the tie-break selected the arm with no added term. Its headline is therefore a result of the gain alone.
- The spatial branch had no run at learned gain 4 without structure. The comparison across branches supplies it.
- Each branch's separate calculation was written by the same hand as its simulator. It guards against slips in the code and not against a shared misreading.
- The third library has since been used to compare storage rules and is no longer unseen.

**Conclusion.** The four branches changed how the memory is read and reached the same wall. The storage note shows in Lean that under the present pair memory one stored word is not a resting state on two of the three libraries, and that a different storage rule removes the wall in a static calculation. The next round therefore changes the storage rule. [Storage rules](../research/storage-rules-for-recall.md) · [Next round](parallel-storage-branches.md)
