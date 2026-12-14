# Stored fields on the grid, and when the layout can matter

On 2026-12-13 and 2026-12-14 an outside mathematical review of the recall problem was received in two parts. The owner had asked for outside guidance before deciding which fixed design choice to change. The review is held outside the repository. This note records which of its claims have been checked here and how, proves its key finite step in Lean, corrects earlier pages where the review shows they said too little, and adds two short Lean statements about when the layout of the field can matter. [Decision that waited for guidance](../decisions/ADR-135.md) · [Storage branches](../experiments/parallel-storage-review.md) · [Three-and-three test](../experiments/three-and-three-storage-test.md)

## What the review says, and what has been checked here

An outside derivation counts as evidence here only where it has been checked. The right-hand column says how far each claim has been checked. Where it says a figure was reproduced by calculation or on the frozen cues, that calculation was made outside Lean on 2026-12-14 and is not yet a repository check.

| Claim of the review | Checked here |
|---|---|
| Under the whole-field projection memory every stored field is an isolated resting state on the grid. No decoded sign can change below an energy of $(b+c-1)^2/4=0.0277550$, where $b$ and $c$ are the sine and cosine of the shoulder angle. | The key finite step is proved in Lean, below. The barrier value and the list of binary words in the span of the first library were reproduced by calculation. The remaining steps are derivations that are not yet in Lean. |
| The present memory holds no clean encoded field. Every stored word moves somewhere on the grid. | The largest site speeds of the four clean words at gain 1 were reproduced by calculation: 0.231, 0.231, 0.257 and 0.273 radians per time unit. The Lean simulator reports the largest of them as 0.2735 on the original library, and a rate below $10^{-15}$ for the same words under the whole-field projection memory. The derivation is not yet in Lean. |
| No decoder that treats a cue and its mirror image alike can recall every unambiguous cue. At three flips and three omissions this affects 77.27% of random libraries with a mirror pair, and costs 0.81 points of accuracy. | The obstruction is proved in Lean for any decoder, below, together with its premise that mirroring every phase reverses every velocity. One instance in the second library is checked by evaluation. The review's two percentages were not recomputed. |
| The oscillator's lead over sign updates on the projection memory is real, and a discrete iteration on the same memory does better: 83.49% for the flow, 85.71% for forty project-and-renormalise steps, 72.87% for sign updates, on 100 new libraries. | On the 48 frozen development cues the discrete iteration recovers 43, the oscillator 42 and sign updates 30. The 43 is reproduced by the Lean simulator under a protocol frozen beforehand. The review's own panels were not rerun. [Graded-phase comparison](../experiments/graded-phase-comparison.md) |
| Structural coupling added nothing at strength 0.05 and destroyed recall at 0.25. | Not rerun. It agrees with the earlier spatial-coupling branch. |
| The error-driven memory fails on the third library because every lowest-energy state decodes as one of two words that were never stored. | All 20 archived outputs decode as those two words, and the training counts match. The review's certificate program was run and passed. Its argument was not checked line by line. The two words are the bitwise majority of stored words 2, 3 and 4 and its mirror image, checked in Lean below. |
| On random words a shuffled layout scores the same as the physical one on average, so that benchmark cannot show a spatial contribution. | The abstract form is proved in Lean, below. |

[Spatial-coupling branch](../experiments/one-run-recall-with-spatial-coupling.md) · [Error-driven branch](../experiments/one-run-recall-with-error-driven-learning.md)

## The finite step, proved

A memory that returns every stored field leaves a complex subspace $U$ unchanged. A stored field $z$ is held in place only if no small change of its phases stays in $U$, apart from turning every site together. Turning site $j$ at rate $v_j$ moves the field along $i z_j v_j$.

**Statement.** Let the sites be background sites, centres or shoulders, with one background anchor $r$, and let every centre have at least one shoulder. Let $b$ and $c$ be nonzero. Let $z$ be 1 on the background, $i\sigma_k$ at a centre with $\sigma_k\ne0$, and $c+ib\sigma_k$ at a shoulder of centre $k$. Let $U$ be any complex subspace that contains $z$, whose members are constant on the background and satisfy $u_s=c\,u_r+b\,u_k$ at every shoulder $s$ of $k$. Then $i z v$ lies in $U$ exactly when $v$ is the same at every site.

The proof expands the shoulder rule once. Its imaginary part ties the shoulder to the anchor and its real part ties the centre to the shoulder. It uses no independence of the stored words, no unit modulus and no trigonometry. A centre with no shoulder would be tied to nothing, which is why that hypothesis is needed. On the grid every centre has two. [Lean statement](../../scripts/experiments/stored-field-tangent.lean)

This is a statement about directions. It is not yet a statement about energy, stability or the flow.

## When the layout can matter

**A relabelled layout scores the same under two conditions.** Take any set of layouts, any finite set of data with weights, and any score. Suppose a relabelling of the data leaves the weights unchanged, and relabelling layout and data together leaves the score unchanged. Then the relabelled layout has exactly the same weighted total score. Nothing about phases or memories enters. So a test on random words, where every bit position is like every other, cannot show a contribution from the layout, whatever the design. One of the two conditions must fail on purpose: the data must have spatial structure, or something learned must be tied to position.

**A kernel shares across positions and a dense memory does not.** For a coupling whose weight and lag depend only on the displacement between two sites, shifting a field shifts its velocities with it. The translate of a resting field therefore rests. A dense coupling has no such property: a three-site example rests in one place and moves when shifted by one site. [Lean statements](../../scripts/experiments/layout-and-translation.lean)

These two statements say where an advantage of the field could come from. They do not show that a learned kernel stores anything useful, or that a task exists on which it recalls what a dense memory cannot.

## Majority words

The bitwise majority of three stored words takes, at each position, the symbol that at least two of them share. It is the classical mixture state of pair memories.

**Statement.** For any three words and any two positions, one of the three agrees with their majority word at both positions. So every ordered pair of symbols of the majority word occurs in a stored word. A memory that records only which ordered pairs occurred cannot tell a stored word from a majority of three.

Two instances are checked by direct evaluation. In the third library the majority of words 2, 3 and 4 is `0101011010101010`, the unstored word on which every run of the error-driven memory settled. In the original library the majority of words 1, 3 and 4 is two symbols away from word 1. [Lean statements](../../scripts/experiments/majority-word.lean)

This identifies the unexplained failure of the error-driven branch as a mixture state. It does not show why that memory prefers the mixture to the stored words.

## Mirror images and decoders

**Statement.** Under a real pair memory with no lag, mirroring every phase reverses every velocity. Take any decoder that answers a mirrored cue with the mirrored answer. If the right answer to a cue is $t$, the right answer to its mirror image is $u$, and $u$ is not the mirror image of $t$, then the decoder is wrong on one of the two cues.

One instance is checked by evaluation. In the second library, with three flips known, the cue `?0110?1?01011001` fits word 3 only and its mirror image fits word 4 only, and word 4 is not the mirror image of word 3. In a count outside Lean, 8,960 of the 640,640 cues of that library with three flips and three omissions belong to such a pair, and no cue of the original or third library does. [Lean statements](../../scripts/experiments/mirror-image-decoders.lean)

The first statement is about velocities. That the flow therefore carries a mirrored cue to the mirrored answer needs uniqueness of the trajectory, which is not formalised here.

## Corrections to earlier pages

- The memory-solution workstream proved that the energy between two words has no ridge. That result is about abstract symbols a quarter turn from a reference. It does not carry over to the grid under the whole-field projection memory, where the shoulder sites add a constraint. Pages that cite the result now say so. [Findings](memory-solution.md) · [Storage review](../experiments/parallel-storage-review.md)
- The decorrelating-memory page said that a held clean probe shows a resting state and rules out only fast instabilities. The finite step above is stronger: no phase displacement other than a common turn stays in the stored subspace. [Decorrelating memory](../experiments/one-run-recall-with-a-decorrelating-memory.md)
- The lead of the oscillator over sign updates at three flips and three omissions is not evidence of an advantage of the dynamics. A discrete iteration on the same memory recovers one more of the same 48 cues. [Three-and-three test](../experiments/three-and-three-storage-test.md) · [Graded-phase comparison](../experiments/graded-phase-comparison.md)

## Still to prove

In the order the review suggests: that the residual of the projection vanishes exactly on $U$ and the second variation of the energy; that the present memory holds no clean field; and that the lowest states of the projection energy are exactly the fields of binary words in the span, with the barrier above.

## Bounded internal review

On 2026-12-14, against `42fa758`, the assistant, acting as internal reviewer, closed the following findings for the two Lean files. The review is internal and role-separated. No outside reviewer checked it, and independent Gate 1 remains open. [Review policy](../decisions/ADR-109.md) · [Reviewer identity](../decisions/ADR-132.md)

- **GR-01, provenance.** A derivation received from outside is not evidence until it is checked. Give every claim of the review its own row with what was checked here and how, and say that the review is held outside the repository.
- **GR-02, hypotheses.** State every hypothesis of the finite statement. The formalisation showed that each centre needs at least one shoulder, and that the two shoulder numbers and the sign must be nonzero. Record what is not needed as well.
- **GR-03, scope of the finite step.** It concerns directions in the stored subspace. Do not write that stored fields are stable on its strength. List the steps still to prove.
- **GR-05, majority words.** Added the same day for a third file. State the pair statement for arbitrary words and positions, check the two library instances by evaluation and not by eye, and claim nothing about why a memory settles on a majority word.
- **GR-04, scope of the layout statements.** The first is abstract and its content lies in its two conditions. The second says that translates rest, not that a kernel memory stores or recalls anything. Say both.
- **GR-06, mirror images.** Added the same day for a fourth file. Prove the premise about velocities and do not write it as a statement about trajectories. Check the instance by evaluation, with the damage level stated, and mark the count over all cues as made outside Lean.

**Post-implementation check.** The four files compile with warnings treated as errors and contain no admitted proof. Their twelve statements depend only on the three standard axioms, and the library instances are checked when the third and fourth files are compiled.

## Reproduce

```sh
lake lean scripts/experiments/stored-field-tangent.lean -- -DwarningAsError=true
lake lean scripts/experiments/layout-and-translation.lean -- -DwarningAsError=true
lake lean scripts/experiments/majority-word.lean -- -DwarningAsError=true
lake lean scripts/experiments/mirror-image-decoders.lean -- -DwarningAsError=true
lake env lean --run scripts/experiments/first-trained-recall.lean --stored-strength docs/experiments/first-recall/words.txt
```
